'-----------------------------------------------------------------------------------------------
' NetGame API Mock Implementation
'
' This file provides mock implementations of BlitzMax NetGame API functions
' for testing and development purposes without actual network functionality
'
'-----------------------------------------------------------------------------------------------

'--- NetGame Message Queue ---
Type T_NetMsg
	Field msgType
	Field msgData$
	Field msgFrom
	Field msgTo
	Field reliable
End Type

Global netmsg_queue:TObjectList = New TObjectList
Global netmsg_current:T_NetMsg = Null
Global netmsg_last_sent:T_NetMsg = Null

'--- NetGame Session State ---
Global netgame_session_name$ = ""
Global netgame_is_host = False
Global netgame_player_id = 1
Global netgame_active = False


'-----------------------------------------------------------------------------------------------
' Ensure the message queue exists before use
'-----------------------------------------------------------------------------------------------
Function NetMsg_EnsureQueue()
	If netmsg_queue = Null Then
		netmsg_queue = New TObjectList
	EndIf
End Function


'-----------------------------------------------------------------------------------------------
' SendNetMsg - Send a network message (mock version)
'
' Parameters:
'   msgType   - Message type identifier (integer)
'   data$     - Message data (string)
'   senderID  - Sending computer's network ID
'   receiverID - Receiving computer's network ID (0 = broadcast, optional)
'   reliable  - Whether delivery is guaranteed (boolean/integer, optional)
'
' This mock implementation stores the message for debugging/logging purposes
'-----------------------------------------------------------------------------------------------
Function SendNetMsg(msgType, data$, senderID, receiverID = 0, reliable = 1)
	Local msg:T_NetMsg = New T_NetMsg
	msg.msgType = msgType
	msg.msgData$ = data$
	msg.msgFrom = senderID
	msg.msgTo = receiverID
	msg.reliable = reliable
	
	netmsg_last_sent = msg
	
	' For mock purposes, if this is a local-only test, add to queue
	' Otherwise just log it
	If Net_Type <> 0 Then
		' In real scenario, this would be sent over network
		' For mock, we could add to queue for local echo testing
		' netmsg_queue.AddLast(msg)
	EndIf
End Function


'-----------------------------------------------------------------------------------------------
' RecvNetMsg - Check if there's a pending network message (mock version)
'
' Returns: 1 (true) if a message is available, 0 (false) otherwise
'
' This mock implementation retrieves the next message from the queue
'-----------------------------------------------------------------------------------------------
Function RecvNetMsg()
	NetMsg_EnsureQueue()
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
' NetMsgFrom - Get the sender ID of the current message (mock version)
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
' NetMsgData$ - Get the data of the current message (mock version)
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
' NetMsgType - Get the type of the current message (mock version)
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
' hostNetGame - Start hosting a network game session (mock version)
'
' Parameters:
'   sessionName$ - Name/identifier of the game session
'
' Returns: 2 if successful, 0 if failed
'
' This mock implementation simulates hosting a network game
'-----------------------------------------------------------------------------------------------
Function hostNetGame(sessionName$)
	netgame_session_name$ = sessionName$
	netgame_is_host = True
	netgame_active = True
	
	' Return success code (2)
	Return 2
End Function


'-----------------------------------------------------------------------------------------------
' joinNetGame - Join an existing network game session (mock version)
'
' Parameters:
'   sessionName$ - Name/identifier of the game session to join
'   ipAddress$   - IP address of the host computer
'
' Returns: 1 if successful, 0 if failed
'
' This mock implementation simulates joining a network game
'-----------------------------------------------------------------------------------------------
Function joinNetGame(sessionName$, ipAddress$)
	netgame_session_name$ = sessionName$
	netgame_is_host = False
	netgame_active = True
	
	' Return success code (1)
	Return 1
End Function


'-----------------------------------------------------------------------------------------------
' CreateNetPlayer - Create a network player/peer in the session (mock version)
'
' Parameters:
'   sessionName$ - Name/identifier of the game session
'
' Returns: A unique player ID (integer)
'
' This mock implementation returns a simulated player ID
'-----------------------------------------------------------------------------------------------
Function CreateNetPlayer(sessionName$)
	If netgame_active Then
		netgame_player_id = netgame_player_id + 1
		Return netgame_player_id
	Else
		Return 0
	EndIf
End Function


'-----------------------------------------------------------------------------------------------
' CloseNetGame - Close the network game session (mock version)
'
' This mock implementation cleans up the network session
'-----------------------------------------------------------------------------------------------
Function CloseNetGame()
	netgame_session_name$ = ""
	netgame_is_host = False
	netgame_active = False
	netgame_player_id = 1
	NetMsg_ClearQueue()
End Function


'-----------------------------------------------------------------------------------------------
' StopNetGame - Stop the network game session (mock version)
'
' Alias for CloseNetGame to match BlitzMax API
'-----------------------------------------------------------------------------------------------
Function StopNetGame()
	CloseNetGame()
End Function


'-----------------------------------------------------------------------------------------------
' NetGame_IsActive - Check if a network game session is active (mock helper)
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
' NetGame_IsHost - Check if this computer is the host (mock helper)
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
