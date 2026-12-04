'-----------------------------------------------------------------------------------------------
' NetGame API - BRL.GNet Implementation
'
' This file provides wrapper functions that map the game's network API to BRL.GNet
' for proper network functionality
'
'-----------------------------------------------------------------------------------------------

'--- GNet Host and Objects ---
Global gnet_host:TGNetHost = Null
Global gnet_player:TGNetObject = Null                    ' This peer's player object
Global gnet_remote_players:TObjectList = Null           ' List of remote player objects (lazy init)

'--- NetGame Message Queue ---
Type T_NetMsg
	Field msgType
	Field msgData$
	Field msgFrom
	Field msgTo
	Field reliable
End Type

Type T_NetGameRemoteInfo
	Field assignedId
End Type

Global netmsg_queue:TObjectList = Null                   ' Lazy initialized
Global netmsg_current:T_NetMsg = Null
Global netmsg_last_sent:T_NetMsg = Null

'--- NetGame Session State ---
Global netgame_session_name$ = ""
Global netgame_is_host = False
Const NETGAME_HOST_ID = 1
Const NETGAME_SLOT_ID = 0
Const NETGAME_SLOT_RELIABLE = 4
Const NETGAME_SLOT_ASSIGN_ID = 5
Const NETGAME_SLOT_KIND = 31
Const NETGAME_KIND_PLAYER = 1
Const NETGAME_MSG_ASSIGN_ID = 10001
Const NETGAME_ASSIGN_TIMEOUT_MS = 5000

Global netgame_player_id = 0
Global netgame_next_host_id = NETGAME_HOST_ID + 1
Global netgame_active = False
Global netgame_listen_port = 5001
Global netgame_trace_verbose = False


'-----------------------------------------------------------------------------------------------
' Ensure the message queue and remote players list exist before use
'-----------------------------------------------------------------------------------------------
Function NetMsg_EnsureQueue()
	If netmsg_queue = Null Then
		netmsg_queue = New TObjectList
	EndIf
End Function

Function GNet_EnsureInitialized()
	If gnet_remote_players = Null Then
		gnet_remote_players = New TObjectList
	EndIf
End Function

Function NetGame_TraceVerbose(msg:T_NetMsg, prefix$="NetMsg", assign_id = 0)
	If Not netgame_trace_verbose Then Return
	Local data_len = Len(msg.msgData$)
	Local log$ = prefix$ + ": type=" + msg.msgType + " from=" + msg.msgFrom + " to=" + msg.msgTo + " reliable=" + msg.reliable + " len=" + data_len + " assign=" + assign_id
	DebugLog log$
End Function

Function NetGame_GetRemoteInfo:T_NetGameRemoteInfo(obj:TGNetObject)
	Return T_NetGameRemoteInfo(GetGNetTarget(obj))
End Function

Function NetGame_GetRemoteAssignedId(obj:TGNetObject)
	Local info:T_NetGameRemoteInfo = NetGame_GetRemoteInfo(obj)
	If info <> Null Then Return info.assignedId
	Return 0
End Function

Function NetGame_SetRemoteAssignedId(obj:TGNetObject, assignedId)
	Local info:T_NetGameRemoteInfo = NetGame_GetRemoteInfo(obj)
	If info = Null Then
		info = New T_NetGameRemoteInfo
		SetGNetTarget(obj, info)
	EndIf
	info.assignedId = assignedId
End Function

Function NetGame_DropRemote(remote_obj:TGNetObject, reason$)
	If remote_obj = Null Then Return
	DebugLog("AssignId: drop remote - " + reason$)
	If gnet_remote_players <> Null And gnet_remote_players.Contains(remote_obj) Then
		gnet_remote_players.Remove(remote_obj)
	EndIf
End Function

Function NetGame_HandleAssignMessage(net_msg:T_NetMsg, assign_id)
	If gnet_player = Null Then Return
	If net_msg.msgFrom <> NETGAME_HOST_ID Then
		DebugLog("AssignId: ignored non-host sender=" + net_msg.msgFrom)
		Return
	EndIf
	If assign_id <= 0 Then Return
	netgame_player_id = assign_id
	SetGNetInt(gnet_player, NETGAME_SLOT_ID, assign_id)
	DebugLog("AssignId: received id=" + assign_id + " from=" + net_msg.msgFrom)
End Function

Function NetGame_SendAssignId(remote_obj:TGNetObject, assigned_id)
	If gnet_host = Null Or remote_obj = Null Then Return
	Local msg:TGNetObject = CreateGNetMessage(gnet_host)
	If msg = Null Then Return
	SetGNetInt(msg, 0, NETGAME_MSG_ASSIGN_ID)
	SetGNetString(msg, 1, "")
	SetGNetInt(msg, 2, NETGAME_HOST_ID)
	SetGNetInt(msg, 3, assigned_id)
	SetGNetInt(msg, NETGAME_SLOT_RELIABLE, 1)
	SetGNetInt(msg, NETGAME_SLOT_ASSIGN_ID, assigned_id)
	SendGNetMessage(msg, remote_obj)
	DebugLog("AssignId: sent id=" + assigned_id)
	Select GNetObjectState(msg)
		Case GNET_CREATED, GNET_MODIFIED, GNET_SYNCED
			CloseGNetObject(msg)
	EndSelect
End Function

Function NetGame_AssignRemoteIdIfNeeded(remote_obj:TGNetObject)
	If Not netgame_is_host Then Return
	If remote_obj = Null Then Return
	If GetGNetInt(remote_obj, NETGAME_SLOT_KIND) <> NETGAME_KIND_PLAYER Then Return

	Local remote_id = GetGNetInt(remote_obj, NETGAME_SLOT_ID)
	Local assigned_id = NetGame_GetRemoteAssignedId(remote_obj)
	If assigned_id = 0 Then
		If remote_id > 0 Then
			NetGame_DropRemote(remote_obj, "client-provided id=" + remote_id)
			Return
		EndIf
	EndIf

	If assigned_id = 0 Then
		assigned_id = netgame_next_host_id
		netgame_next_host_id = netgame_next_host_id + 1
		NetGame_SetRemoteAssignedId(remote_obj, assigned_id)
		DebugLog("AssignId: host assigned id=" + assigned_id)
	EndIf

	If remote_id > 0 And remote_id <> assigned_id Then
		NetGame_DropRemote(remote_obj, "id mismatch remote=" + remote_id + " assigned=" + assigned_id)
		Return
	EndIf

	If remote_id = assigned_id Then Return

	NetGame_SendAssignId(remote_obj, assigned_id)
End Function

Function NetGame_PollNetwork()
	NetMsg_EnsureQueue()
	If gnet_host = Null Then Return

	' Synchronize GNet state
	GNetSync(gnet_host)

	' Update remote player list
	GNet_UpdateRemotePlayers()

	' Process any incoming messages
	Local messages:TList = GNetMessages(gnet_host)
	For Local msg_obj:TGNetObject = EachIn messages
		' Extract message data from GNet object slots
		Local msg_type = GetGNetInt(msg_obj, 0)
		Local msg_data$ = GetGNetString(msg_obj, 1)
		Local msg_from = GetGNetInt(msg_obj, 2)
		Local msg_to = GetGNetInt(msg_obj, 3)
		Local msg_reliable = GetGNetInt(msg_obj, NETGAME_SLOT_RELIABLE)
		
		Local net_msg:T_NetMsg = New T_NetMsg
		net_msg.msgType = msg_type
		net_msg.msgData$ = msg_data$
		net_msg.msgFrom = msg_from
		net_msg.msgTo = msg_to
		net_msg.reliable = msg_reliable
		
		If msg_type = NETGAME_MSG_ASSIGN_ID Then
			Local assign_id = GetGNetInt(msg_obj, NETGAME_SLOT_ASSIGN_ID)
			NetGame_TraceVerbose(net_msg, "RecvNetMsg", assign_id)
			Local target:TGNetObject = GNetMessageObject(msg_obj)
			If target = gnet_player Then
				NetGame_HandleAssignMessage(net_msg, assign_id)
			EndIf
		Else
			NetGame_TraceVerbose(net_msg, "RecvNetMsg")
			netmsg_queue.AddLast(net_msg)
		EndIf
		
		' Clean up message object to prevent memory leak
		Select GNetObjectState(msg_obj)
			Case GNET_CREATED, GNET_MODIFIED, GNET_SYNCED
				CloseGNetObject(msg_obj)
		EndSelect
	Next
End Function

Function NetGame_WaitForAssignedId(timeout_ms = NETGAME_ASSIGN_TIMEOUT_MS)
	Local start_ms = MilliSecs()
	While MilliSecs() - start_ms < timeout_ms
		NetGame_PollNetwork()
		If netgame_player_id > 0 Then
			NetGame_PollNetwork() ' sync assigned id back to host immediately
			Return True
		EndIf
		Delay(5)
	Wend
	DebugLog("AssignId: timeout waiting for id")
	Return False
End Function

Function GNet_FindRemotePlayerById:TGNetObject(target_id)
	If gnet_remote_players = Null Then Return Null
	For Local remote_player:TGNetObject = EachIn gnet_remote_players
		Local slot_id = GetGNetInt(remote_player, NETGAME_SLOT_ID)
		If slot_id = target_id Then
			Return remote_player
		EndIf
		Local info:T_NetGameRemoteInfo = NetGame_GetRemoteInfo(remote_player)
		If info <> Null And info.assignedId = target_id Then
			Return remote_player
		EndIf
	Next
	Return Null
End Function


'-----------------------------------------------------------------------------------------------
' SendNetMsg - Send a network message via GNet
'
' Parameters:
'   msgType   - Message type identifier (integer)
'   data$     - Message data (string)
'   senderID  - Sending computer's network ID
'   receiverID - Receiving computer's network ID (0 = broadcast, optional)
'   reliable  - Whether delivery is guaranteed (boolean/integer, optional)
'
' This implementation sends messages through BRL.GNet
'-----------------------------------------------------------------------------------------------
Function SendNetMsg(msgType, data$, senderID, receiverID = 0, reliable = 1)
	' Store for reference (even in single-player mode for debugging)
	Local actual_sender = senderID
	If gnet_player <> Null Then
		Local local_id = GetGNetInt(gnet_player, NETGAME_SLOT_ID)
		If local_id <> 0 Then actual_sender = local_id
	EndIf

	Local stored_msg:T_NetMsg = New T_NetMsg
	stored_msg.msgType = msgType
	stored_msg.msgData$ = data$
	stored_msg.msgFrom = actual_sender
	stored_msg.msgTo = receiverID
	stored_msg.reliable = reliable
	netmsg_last_sent = stored_msg
	NetGame_TraceVerbose(stored_msg, "SendNetMsg")
	
	If gnet_host = Null Or gnet_player = Null Then Return
	
	' Create a message object
	Local msg:TGNetObject = CreateGNetMessage(gnet_host)
	If msg = Null Then Return
	
	' Store message data in GNet object slots
	' Slot 0: message type
	' Slot 1: message data
	' Slot 2: sender ID
	' Slot 3: receiver ID
	SetGNetInt(msg, 0, msgType)
	SetGNetString(msg, 1, data$)
	SetGNetInt(msg, 2, actual_sender)
	SetGNetInt(msg, 3, receiverID)
	SetGNetInt(msg, NETGAME_SLOT_RELIABLE, reliable)
	
	' Ensure remote players list is initialized
	GNet_EnsureInitialized()
	
	' Send to target object (broadcast if receiverID = 0)
	If receiverID = 0 Then
		' Broadcast to all active remote player objects
		For Local remote_player:TGNetObject = EachIn gnet_remote_players
			Local state = GNetObjectState(remote_player)
			If state = GNET_CLOSED Or state = GNET_ZOMBIE Then Continue
			If GetGNetInt(remote_player, NETGAME_SLOT_KIND) <> NETGAME_KIND_PLAYER Then Continue
			SendGNetMessage(msg, remote_player)
		Next
	Else
		' Send to specific player by NetGame ID
		Local target:TGNetObject = GNet_FindRemotePlayerById(receiverID)
		If target <> Null Then
			Local state = GNetObjectState(target)
			If state <> GNET_CLOSED And state <> GNET_ZOMBIE Then
				SendGNetMessage(msg, target)
			EndIf
		EndIf
	EndIf
	
	' Clean up message object to prevent memory leak
	Select GNetObjectState(msg)
		Case GNET_CREATED, GNET_MODIFIED, GNET_SYNCED
			CloseGNetObject(msg)
	EndSelect

	' Flush queued message to network immediately
	NetGame_PollNetwork()
End Function


'-----------------------------------------------------------------------------------------------
' RecvNetMsg - Check if there's a pending network message via GNet
'
' Returns: 1 (true) if a message is available, 0 (false) otherwise
'
' This implementation synchronizes GNet and retrieves messages from the queue
'-----------------------------------------------------------------------------------------------
Function RecvNetMsg()
	If netmsg_queue = Null Or netmsg_queue.Count() = 0 Then
		NetGame_PollNetwork()
	EndIf
	
	' Return first message from queue
	If netmsg_queue <> Null And netmsg_queue.Count() > 0 Then
		netmsg_current = T_NetMsg(netmsg_queue.First())
		netmsg_queue.RemoveFirst()
		Return 1
	Else
		netmsg_current = Null
		Return 0
	EndIf
End Function


'-----------------------------------------------------------------------------------------------
' NetMsgFrom - Get the sender ID of the current message via GNet
'
' Returns: The network ID of the computer that sent the current message
'-----------------------------------------------------------------------------------------------
Function NetMsgFrom()
	If netmsg_current <> Null Then
		Return netmsg_current.msgFrom
	Else
		Return 0
	EndIf
End Function


'-----------------------------------------------------------------------------------------------
' NetMsgData$ - Get the data of the current message via GNet
'
' Returns: The string data from the current message
'-----------------------------------------------------------------------------------------------
Function NetMsgData$()
	If netmsg_current <> Null Then
		Return netmsg_current.msgData$
	Else
		Return ""
	EndIf
End Function


'-----------------------------------------------------------------------------------------------
' NetMsgType - Get the type of the current message via GNet
'
' Returns: The message type identifier from the current message
'-----------------------------------------------------------------------------------------------
Function NetMsgType()
	If netmsg_current <> Null Then
		Return netmsg_current.msgType
	Else
		Return 0
	EndIf
End Function


'-----------------------------------------------------------------------------------------------
' NetMsg_QueueMessage - Add a message to the receive queue (for testing/debugging)
'
' Parameters:
'   msgType   - Message type identifier
'   data$     - Message data
'   senderID  - Sender's network ID
'   receiverID - Receiver's network ID
'   reliable  - Reliability flag
'
' This function is useful for unit testing and simulating received network messages
'-----------------------------------------------------------------------------------------------
Function NetMsg_QueueMessage(msgType, data$, senderID, receiverID = 0, reliable = 1)
	NetMsg_EnsureQueue()
	Local msg:T_NetMsg = New T_NetMsg
	msg.msgType = msgType
	msg.msgData$ = data$
	msg.msgFrom = senderID
	msg.msgTo = receiverID
	msg.reliable = reliable
	netmsg_queue.AddLast(msg)
End Function


'-----------------------------------------------------------------------------------------------
' NetMsg_GetLastSent - Retrieve the last sent message (for debugging/logging)
'
' Returns: The last T_NetMsg that was sent, or Null if nothing was sent
'-----------------------------------------------------------------------------------------------
Function NetMsg_GetLastSent:T_NetMsg()
	Return netmsg_last_sent
End Function


'-----------------------------------------------------------------------------------------------
' NetMsg_ClearQueue - Clear all pending messages from the queue
'-----------------------------------------------------------------------------------------------
Function NetMsg_ClearQueue()
	NetMsg_EnsureQueue()
	netmsg_queue.Clear()
	netmsg_current = Null
End Function


'-----------------------------------------------------------------------------------------------
' NetMsg_QueueSize - Get the number of messages in the queue
'
' Returns: Integer count of messages waiting to be received
'-----------------------------------------------------------------------------------------------
Function NetMsg_QueueSize()
	NetMsg_EnsureQueue()
	Return netmsg_queue.Count()
End Function


'-----------------------------------------------------------------------------------------------
' HostNetGame - Start hosting a network game session via GNet
'
' Parameters:
'   sessionName$ - Name/identifier of the game session
'
' Returns: 2 if successful, 0 if failed
'
' This implementation creates a GNet host and starts listening for connections
'-----------------------------------------------------------------------------------------------
Function HostNetGame(sessionName$)
	If gnet_host <> Null Then
		StopNetGame()
	EndIf

	netgame_session_name$ = sessionName$
	netgame_is_host = True
	netgame_next_host_id = NETGAME_HOST_ID + 1
	DebugLog("HostNetGame: session=" + sessionName$ + " port=" + netgame_listen_port)
	
	' Create GNet host if not already created
	If gnet_host = Null Then
		gnet_host = CreateGNetHost()
		If gnet_host = Null Then
			DebugLog("HostNetGame: CreateGNetHost failed")
			Return 0
		EndIf
		
		' Start listening for connections
		If Not GNetListen(gnet_host, netgame_listen_port) Then
			DebugLog("HostNetGame: GNetListen failed")
			CloseGNetHost(gnet_host)
			gnet_host = Null
			Return 0
		EndIf
	EndIf
	
	netgame_active = True
	DebugLog("HostNetGame: active")
	Return 2
End Function


'-----------------------------------------------------------------------------------------------
' JoinNetGame - Join an existing network game session via GNet
'
' Parameters:
'   sessionName$ - Name/identifier of the game session to join
'   ipAddress$   - IP address of the host computer
'
' Returns: 1 if successful, 0 if failed
'
' This implementation creates a GNet host and connects to the remote host
' Note: Connection happens immediately; use RetryCount to handle timeouts
'-----------------------------------------------------------------------------------------------
Function JoinNetGame(sessionName$, ipAddress$)
	If gnet_host <> Null Then
		StopNetGame()
	EndIf

	Local targetHost$ = Trim$(ipAddress$)
	Local targetPort = netgame_listen_port
	Local colonPos = Instr(targetHost$, ":")
	If colonPos > 0 Then
		Local portVal = Int(Mid$(targetHost$, colonPos + 1))
		targetHost$ = Trim$(Left$(targetHost$, colonPos - 1))
		If portVal > 0 Then targetPort = portVal
	EndIf
	If targetHost$ = "" Then
		DebugLog("JoinNetGame: empty host")
		Return 0
	EndIf

	netgame_session_name$ = sessionName$
	netgame_is_host = False
	DebugLog("JoinNetGame: session=" + sessionName$ + " host=" + targetHost$ + " port=" + targetPort)
	
	' Create GNet host if not already created
	If gnet_host = Null Then
		gnet_host = CreateGNetHost()
		If gnet_host = Null Then
			DebugLog("JoinNetGame: CreateGNetHost failed")
			Return 0
		EndIf
		
		' Connect to the remote host
		If Not GNetConnect(gnet_host, targetHost$, targetPort, 10000) Then
			DebugLog("JoinNetGame: GNetConnect failed")
			CloseGNetHost(gnet_host)
			gnet_host = Null
			Return 0
		EndIf
	EndIf
	
	netgame_active = True
	DebugLog("JoinNetGame: active")
	Return 1
End Function


'-----------------------------------------------------------------------------------------------
' CreateNetPlayer - Create a network player/peer in the session via GNet
'
' Parameters:
'   sessionName$ - Name/identifier of the game session
'
' Returns: A unique player ID (integer)
'
' This implementation creates a GNet object representing the local player
'-----------------------------------------------------------------------------------------------
Function CreateNetPlayer(sessionName$)
	If Not netgame_active Or gnet_host = Null Then
		Return 0
	EndIf
	
	' Create a local GNet object for this player
	If gnet_player = Null Then
		gnet_player = CreateGNetObject(gnet_host)
		If gnet_player = Null Then
			DebugLog("CreateNetPlayer: CreateGNetObject failed")
			Return 0
		EndIf
		
		' Store this player object for reference
		SetGNetInt(gnet_player, NETGAME_SLOT_KIND, NETGAME_KIND_PLAYER)
		If netgame_is_host Then
			netgame_player_id = NETGAME_HOST_ID
			SetGNetInt(gnet_player, NETGAME_SLOT_ID, netgame_player_id)
			DebugLog("CreateNetPlayer: host id=" + netgame_player_id)
		Else
			netgame_player_id = 0
			SetGNetInt(gnet_player, NETGAME_SLOT_ID, 0)
			If NetGame_WaitForAssignedId() Then
				DebugLog("CreateNetPlayer: assigned id=" + netgame_player_id)
			Else
				DebugLog("CreateNetPlayer: assigned id not received")
				Select GNetObjectState(gnet_player)
					Case GNET_CREATED, GNET_MODIFIED, GNET_SYNCED
						CloseGNetObject(gnet_player)
				EndSelect
				gnet_player = Null
				Return 0
			EndIf
		EndIf
	EndIf
	
	Return netgame_player_id
End Function


'-----------------------------------------------------------------------------------------------
' StopNetGame - Stop the network game session via GNet
'
' This implementation cleans up GNet resources
'-----------------------------------------------------------------------------------------------
Function StopNetGame()
	DebugLog("StopNetGame")
	' Close local player object
	If gnet_player <> Null Then
		Select GNetObjectState(gnet_player)
			Case GNET_CREATED, GNET_MODIFIED, GNET_SYNCED
				CloseGNetObject(gnet_player)
		EndSelect
		gnet_player = Null
	EndIf
	
	' Clear remote player list
	GNet_EnsureInitialized()
	gnet_remote_players.Clear()
	
	' Close GNet host
	If gnet_host <> Null Then
		CloseGNetHost(gnet_host)
		gnet_host = Null
	EndIf
	
	netgame_session_name$ = ""
	netgame_is_host = False
	netgame_active = False
	netgame_player_id = 0
	netgame_next_host_id = NETGAME_HOST_ID + 1
	NetMsg_ClearQueue()
End Function


'-----------------------------------------------------------------------------------------------
' CloseNetGame - Alias for StopNetGame
'
' Provided for compatibility with different naming conventions
'-----------------------------------------------------------------------------------------------
Function CloseNetGame()
	StopNetGame()
End Function


'-----------------------------------------------------------------------------------------------
' NetGame_IsActive - Check if a network game session is active
'
' Returns: 1 (true) if active, 0 (false) otherwise
'-----------------------------------------------------------------------------------------------
Function NetGame_IsActive()
	If netgame_active Then
		Return 1
	Else
		Return 0
	EndIf
End Function


'-----------------------------------------------------------------------------------------------
' NetGame_IsHost - Check if this computer is the host
'
' Returns: 1 (true) if host, 0 (false) if joiner
'-----------------------------------------------------------------------------------------------
Function NetGame_IsHost()
	If netgame_is_host Then
		Return 1
	Else
		Return 0
	EndIf
End Function

'-----------------------------------------------------------------------------------------------
' Internal GNet Helper Functions
'-----------------------------------------------------------------------------------------------

'-----------------------------------------------------------------------------------------------
' GNet_UpdateRemotePlayers - Update list of remote player objects
'
' This should be called after each GNetSync to track newly created remote objects
'-----------------------------------------------------------------------------------------------
Function GNet_UpdateRemotePlayers()
	If gnet_host = Null Then Return
	
	' Ensure remote players list is initialized
	GNet_EnsureInitialized()
	
	' Get newly created remote objects
	Local new_objects:TList = GNetObjects(gnet_host, GNET_CREATED)
	For Local obj:TGNetObject = EachIn new_objects
		' Only add remote objects (not our local player)
		If GNetObjectRemote(obj) Then
			If Not gnet_remote_players.Contains(obj) Then
				gnet_remote_players.AddLast(obj)
				DebugLog("Remote object created")
			EndIf
		EndIf
	Next
	
	' Check for closed objects and remove them
	Local closed_objects:TList = GNetObjects(gnet_host, GNET_CLOSED)
	For Local obj:TGNetObject = EachIn closed_objects
		If gnet_remote_players.Contains(obj) Then
			Local remote_id = GetGNetInt(obj, NETGAME_SLOT_ID)
			If remote_id <= 0 Then remote_id = NetGame_GetRemoteAssignedId(obj)
			gnet_remote_players.Remove(obj)
			DebugLog("Remote object closed: id=" + remote_id)
			If remote_id > 0 Then
				If remote_id = NETGAME_HOST_ID Then
					NetMsg_QueueMessage(102, "", remote_id, netgame_player_id, 1)
				Else
					NetMsg_QueueMessage(101, "", remote_id, 0, 1)
				EndIf
			EndIf
		EndIf
	Next

	If netgame_is_host Then
		For Local remote_player:TGNetObject = EachIn gnet_remote_players
			NetGame_AssignRemoteIdIfNeeded(remote_player)
		Next
	EndIf
End Function

'-----------------------------------------------------------------------------------------------
