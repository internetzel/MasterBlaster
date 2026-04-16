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

Global netmsg_queue:TObjectList = Null                   ' Lazy initialized
Global netmsg_current:T_NetMsg = Null
Global netmsg_last_sent:T_NetMsg = Null

'--- NetGame Session State ---
Global netgame_session_name$ = ""
Global netgame_is_host = False
Global netgame_player_id = 1
Global netgame_active = False
Global netgame_listen_port = 5001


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
	Local stored_msg:T_NetMsg = New T_NetMsg
	stored_msg.msgType = msgType
	stored_msg.msgData$ = data$
	stored_msg.msgFrom = senderID
	stored_msg.msgTo = receiverID
	stored_msg.reliable = reliable
	netmsg_last_sent = stored_msg
	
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
	SetGNetInt(msg, 2, senderID)
	SetGNetInt(msg, 3, receiverID)
	
	' Ensure remote players list is initialized
	GNet_EnsureInitialized()
	
	' Send to target object (broadcast if receiverID = 0)
	If receiverID = 0 Then
		' Broadcast to all remote player objects
		For Local remote_player:TGNetObject = EachIn gnet_remote_players
			SendGNetMessage(msg, remote_player)
		Next
	Else
		' Send to specific player (simplified - would need player ID -> object mapping)
		If gnet_remote_players.Count() > 0 Then
			SendGNetMessage(msg, TGNetObject(gnet_remote_players.First()))
		EndIf
	EndIf
	
	' Clean up message object to prevent memory leak
	Select GNetObjectState(msg)
		Case GNET_CREATED, GNET_MODIFIED, GNET_SYNCED
			CloseGNetObject(msg)
	EndSelect
End Function


'-----------------------------------------------------------------------------------------------
' RecvNetMsg - Check if there's a pending network message via GNet
'
' Returns: 1 (true) if a message is available, 0 (false) otherwise
'
' This implementation synchronizes GNet and retrieves messages from the queue
'-----------------------------------------------------------------------------------------------
Function RecvNetMsg()
	NetMsg_EnsureQueue()
	
	If gnet_host <> Null Then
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
			
			' Create internal message and queue it
			Local net_msg:T_NetMsg = New T_NetMsg
			net_msg.msgType = msg_type
			net_msg.msgData$ = msg_data$
			net_msg.msgFrom = msg_from
			net_msg.msgTo = msg_to
			net_msg.reliable = 1
			
			netmsg_queue.AddLast(net_msg)
			
			' Clean up message object to prevent memory leak
			Select GNetObjectState(msg_obj)
				Case GNET_CREATED, GNET_MODIFIED, GNET_SYNCED
					CloseGNetObject(msg_obj)
			EndSelect
		Next
	EndIf
	
	' Return first message from queue
	If netmsg_queue.Count() > 0 Then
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
	netgame_session_name$ = sessionName$
	netgame_is_host = True
	
	' Create GNet host if not already created
	If gnet_host = Null Then
		gnet_host = CreateGNetHost()
		If gnet_host = Null Then
			Return 0
		EndIf
		
		' Start listening for connections
		If Not GNetListen(gnet_host, netgame_listen_port) Then
			CloseGNetHost(gnet_host)
			gnet_host = Null
			Return 0
		EndIf
	EndIf
	
	netgame_active = True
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
	netgame_session_name$ = sessionName$
	netgame_is_host = False
	
	' Create GNet host if not already created
	If gnet_host = Null Then
		gnet_host = CreateGNetHost()
		If gnet_host = Null Then
			Return 0
		EndIf
		
		' Connect to the remote host
		If Not GNetConnect(gnet_host, ipAddress$, netgame_listen_port, 10000) Then
			CloseGNetHost(gnet_host)
			gnet_host = Null
			Return 0
		EndIf
	EndIf
	
	netgame_active = True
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
			Return 0
		EndIf
		
		' Store this player object for reference
		netgame_player_id = netgame_player_id + 1
		SetGNetInt(gnet_player, 0, netgame_player_id)
	EndIf
	
	Return netgame_player_id
End Function


'-----------------------------------------------------------------------------------------------
' StopNetGame - Stop the network game session via GNet
'
' This implementation cleans up GNet resources
'-----------------------------------------------------------------------------------------------
Function StopNetGame()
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
	netgame_player_id = 1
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
			gnet_remote_players.AddLast(obj)
		EndIf
	Next
	
	' Check for closed objects and remove them
	Local closed_objects:TList = GNetObjects(gnet_host, GNET_CLOSED)
	For Local obj:TGNetObject = EachIn closed_objects
		If gnet_remote_players.Contains(obj) Then
			gnet_remote_players.Remove(obj)
		EndIf
	Next
End Function

'-----------------------------------------------------------------------------------------------
