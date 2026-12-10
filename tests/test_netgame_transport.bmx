Strict
Import Collections.ObjectList
Import BRL.GNet
Import BRL.StandardIO
Import Pub.StdC

Include "test_common.bmx"
Include "../source/netgame_mock.bmx"

' Integration & unit tests for source/netgame_mock.bmx:
'   - Unit: empty host rejection, HostNetGame/CreateNetPlayer IDs, StopNetGame re-host cleanup
'   - Multi-peer loopback (host + client1 + client2):
'       * Peer ID assignment & sender identity
'       * Broadcast (receiverID=0) vs unicast (receiverID=c1Id) isolation
'       * Client disconnect notification (msg 101 on host)
'       * Host disconnect notification (msg 102 on client)
'       * Custom host:port parsing + reconnect after StopNetGame()

Function NetFail(message$)
	StopNetGame()
	Test_Fail(message$)
End Function

Function RunUnitTests()
	Print "=== test_netgame_transport: unit ==="

	' Empty/whitespace host must fail cleanly
	Test_AssertEqualInt(JoinNetGame("MBUnit", ""), 0, "JoinNetGame rejects empty host")
	Test_AssertEqualInt(JoinNetGame("MBUnit", "   "), 0, "JoinNetGame rejects whitespace host")
	Test_AssertEqualInt(NetGame_IsActive(), 0, "Session inactive after failed join")

	' Host setup and clean StopNetGame
	netgame_listen_port = 5050
	Test_AssertEqualInt(HostNetGame("MBUnit1"), 2, "HostNetGame returns 2")
	Test_AssertEqualInt(NetGame_IsActive(), 1, "Session active after HostNetGame")
	Test_AssertEqualInt(NetGame_IsHost(), 1, "Peer marked as host")
	Test_AssertEqualInt(CreateNetPlayer("MBUnit1"), 1, "Host player ID is 1")

	' Hosting again without manual StopNetGame must reset cleanly
	Test_AssertEqualInt(HostNetGame("MBUnit2"), 2, "Re-HostNetGame succeeds")
	Test_AssertEqualInt(CreateNetPlayer("MBUnit2"), 1, "Re-Host player ID is 1")

	StopNetGame()
	Test_AssertEqualInt(NetGame_IsActive(), 0, "Session inactive after StopNetGame")
	Print "PASS: unit tests"
End Function

Function RunHost()
	Print "=== test_netgame_transport: host ==="
	netgame_listen_port = 5051
	If HostNetGame("MBTransport") <> 2 Then NetFail("HostNetGame failed on port 5051")
	Local hId = CreateNetPlayer("MBTransport")
	If hId <> 1 Then NetFail("Host CreateNetPlayer returned " + hId)

	Local c1Id = 0
	Local c2Id = 0
	Local deadline = MilliSecs() + 8000
	While (c1Id = 0 Or c2Id = 0) And MilliSecs() < deadline
		If RecvNetMsg() Then
			If NetMsgType() = 100 Then
				Local who = NetMsgFrom()
				Local tag$ = NetMsgData$()
				If tag$ = "HELLO_C1" And c1Id = 0 Then
					c1Id = who
					SendNetMsg(100, "Comp 2", hId, c1Id, 1)
				ElseIf tag$ = "HELLO_C2" And c2Id = 0 Then
					c2Id = who
					SendNetMsg(100, "Comp 3", hId, c2Id, 1)
				EndIf
			EndIf
		EndIf
		Delay(10)
	Wend

	If c1Id <= 1 Or c2Id <= 1 Or c1Id = c2Id Then
		NetFail("Expected distinct client IDs > 1, got c1=" + c1Id + " c2=" + c2Id)
	EndIf

	' Broadcast to all, then unicast only to client1
	SendNetMsg(201, "BROADCAST", hId, 0, 1)
	SendNetMsg(202, "UNICAST_C1", hId, c1Id, 1)

	' Wait for client2 disconnect (msg 101)
	Local gotC2Left = False
	deadline = MilliSecs() + 6000
	While Not gotC2Left And MilliSecs() < deadline
		If RecvNetMsg() Then
			If NetMsgType() = 101 And NetMsgFrom() = c2Id Then
				gotC2Left = True
			EndIf
		EndIf
		Delay(10)
	Wend
	If Not gotC2Left Then NetFail("Host did not receive msg 101 when client2 stopped")
	Print "PASS: host detected client2 disconnect (101)"

	' Stop host so client1 receives 102
	Delay(100)
	StopNetGame()

	' Reconnect phase on custom port 5055
	netgame_listen_port = 5055
	If HostNetGame("MBReconnect") <> 2 Then NetFail("HostNetGame failed on port 5055")
	hId = CreateNetPlayer("MBReconnect")
	If hId <> 1 Then NetFail("Reconnect Host CreateNetPlayer returned " + hId)

	Local gotPing = False
	deadline = MilliSecs() + 8000
	While Not gotPing And MilliSecs() < deadline
		If RecvNetMsg() Then
			If NetMsgType() = 205 And NetMsgData$() = "PING" Then
				SendNetMsg(206, "PONG", hId, NetMsgFrom(), 1)
				gotPing = True
			EndIf
		EndIf
		Delay(10)
	Wend
	If Not gotPing Then NetFail("Host did not receive PING on reconnect port 5055")

	Delay(250)
	StopNetGame()
	Print "PASS: host phase complete"
End Function

Function RunClient1()
	Print "=== test_netgame_transport: client1 ==="
	Delay(300)
	netgame_listen_port = 5051
	If JoinNetGame("MBTransport", "127.0.0.1") <> 1 Then NetFail("Client1 JoinNetGame failed")
	Local cId = CreateNetPlayer("MBTransport")
	If cId <= 1 Then NetFail("Client1 CreateNetPlayer returned " + cId)

	SendNetMsg(100, "HELLO_C1", cId, 0, 1)

	Local gotGreeting = False
	Local gotBroadcast = False
	Local gotUnicast = False
	Local gotHostLost = False

	Local deadline = MilliSecs() + 10000
	While Not gotHostLost And MilliSecs() < deadline
		If RecvNetMsg() Then
			Select NetMsgType()
			Case 100
				If NetMsgFrom() = 1 And NetMsgData$() = "Comp 2" Then gotGreeting = True
			Case 201
				If NetMsgFrom() = 1 And NetMsgData$() = "BROADCAST" Then gotBroadcast = True
			Case 202
				If NetMsgFrom() = 1 And NetMsgData$() = "UNICAST_C1" Then gotUnicast = True
			Case 102
				If NetMsgFrom() = 1 Then gotHostLost = True
			End Select
		EndIf
		Delay(10)
	Wend

	If Not gotGreeting Then NetFail("Client1 missed greeting")
	If Not gotBroadcast Then NetFail("Client1 missed broadcast 201")
	If Not gotUnicast Then NetFail("Client1 missed unicast 202")
	If Not gotHostLost Then NetFail("Client1 missed host disconnect 102")
	StopNetGame()
	Print "PASS: client1 phase 1 + host disconnect (102)"

	' Reconnect using explicit host:port syntax while default port differs
	Delay(300)
	netgame_listen_port = 5999
	If JoinNetGame("MBReconnect", "127.0.0.1:5055") <> 1 Then NetFail("Client1 JoinNetGame :5055 failed")
	cId = CreateNetPlayer("MBReconnect")
	If cId <= 1 Then NetFail("Client1 reconnect CreateNetPlayer returned " + cId)

	SendNetMsg(205, "PING", cId, 1, 1)
	Local gotPong = False
	deadline = MilliSecs() + 6000
	While Not gotPong And MilliSecs() < deadline
		If RecvNetMsg() Then
			If NetMsgType() = 206 And NetMsgData$() = "PONG" Then gotPong = True
		EndIf
		Delay(10)
	Wend
	If Not gotPong Then NetFail("Client1 missed PONG on reconnect port 5055")

	StopNetGame()
	Print "PASS: client1 custom :port reconnect complete"
End Function

Function RunClient2()
	Print "=== test_netgame_transport: client2 ==="
	Delay(500)
	netgame_listen_port = 5051
	If JoinNetGame("MBTransport", "127.0.0.1") <> 1 Then NetFail("Client2 JoinNetGame failed")
	Local cId = CreateNetPlayer("MBTransport")
	If cId <= 1 Then NetFail("Client2 CreateNetPlayer returned " + cId)

	SendNetMsg(100, "HELLO_C2", cId, 0, 1)

	Local gotGreeting = False
	Local gotBroadcast = False
	Local gotStrayUnicast = False
	Local deadline = MilliSecs() + 8000
	While (Not gotGreeting Or Not gotBroadcast) And MilliSecs() < deadline
		If RecvNetMsg() Then
			Select NetMsgType()
			Case 100
				If NetMsgFrom() = 1 And NetMsgData$() = "Comp 3" Then gotGreeting = True
			Case 201
				If NetMsgFrom() = 1 And NetMsgData$() = "BROADCAST" Then gotBroadcast = True
			Case 202
				gotStrayUnicast = True
			End Select
		EndIf
		Delay(10)
	Wend

	' Poll briefly to ensure unicast targeted at client1 never leaked here
	Local settleUntil = MilliSecs() + 250
	While MilliSecs() < settleUntil
		If RecvNetMsg() Then
			If NetMsgType() = 202 Then gotStrayUnicast = True
		EndIf
		Delay(10)
	Wend

	If Not gotGreeting Then NetFail("Client2 missed greeting")
	If Not gotBroadcast Then NetFail("Client2 missed broadcast 201")
	If gotStrayUnicast Then NetFail("Client2 received unicast intended only for client1")

	' Disconnect intentionally so host receives msg 101
	StopNetGame()
	Print "PASS: client2 phase complete"
End Function

Local mode$ = "unit"
If AppArgs.Length > 1 Then mode$ = AppArgs[1]

Select mode$
Case "unit"
	RunUnitTests()
Case "host"
	RunHost()
Case "client1"
	RunClient1()
Case "client2"
	RunClient2()
Default
	Test_Fail("Unknown mode: " + mode$)
End Select
