Strict
Import Collections.ObjectList
Import BRL.GNet
Import Image.GIF
Import BRL.StandardIO
Import Pub.StdC

Include "engine_harness.bmx"

' Tests exercising the ACTUAL Menu/gamestuff network handlers:
'   - Menu_AddPlayer, Menu_FindComp, SetupPlayers
'   - HandleInput() joiner empty suppression & non-empty msg 50 format
'   - NET_Broadcast("HOSTDATA", "PLAYERLIST", "MAP", "ITEMS", "PLAYERS", "TIMER", "KILLS", "SHOPDATA", "READY", "GO", "ESC")
'   - NET_Listen() cases 1, 2, 10, 12, 31, 44, 50, 51, 52, 53, 54, 96, 97, 99, 100, 101

Function NetFail(message$)
	StopNetGame()
	Test_Fail(message$)
End Function

Function RunUnitTests()
	Print "=== test_network_real_handlers: unit ==="
	EngineTest_ResetWorld()
	Net_Type = 1
	Net_MyNetID = 2
	Net_HostID = 1

	' HandleInput() with no local players must NOT emit an empty msg 50 packet
	Local remoteP:T_Player = EngineTest_CreatePlayer(1, 1) ' owned by host 1
	netmsg_last_sent = Null
	HandleInput()
	Test_AssertTrue(netmsg_last_sent = Null, "HandleInput suppresses empty msg 50 on joiner")

	' HandleInput() with local stopped player keeps Fire bit (1 Shl 4) and sends msg 50
	Local localP:T_Player = EngineTest_CreatePlayer(2, 2)
	localP.StopTimer = 10
	localP.Keys = (1 Shl 4) | (1 Shl 1)
	HandleInput()
	Test_AssertTrue(netmsg_last_sent <> Null, "HandleInput builds msg 50 for local player")
	Test_AssertEqualInt(netmsg_last_sent.msgType, 50, "msgType=50")
	Test_AssertEqualStr(netmsg_last_sent.msgData$, LSet$(2, 2) + LSet$(16, 3), "Stopped player only retains Fire bit 16")

	' Case 1: short payload (<20) must be ignored without corrupting collections
	NetMsg_QueueMessage(1, "SHORT", 1, 2, 1)
	NET_Listen()
	Test_AssertEqualInt(Net_HostID, 1, "HostID intact after short HOSTDATA")

	' Case 10: short payload (<92) must not add garbage player; existing CompName preserved
	Local c2:T_NetComp = New T_NetComp
	c2.NetID = 2
	c2.Name$ = "Comp 2"
	Net_CompCollection.AddLast(c2)
	Net_CompCount = 1

	NetMsg_QueueMessage(10, "TOO_SHORT", 1, 0, 1)
	NET_Listen()
	Test_AssertEqualInt(Net_PlayerCollection.Count(), 0, "Short msg 10 ignored")

	Local msg10$ = LSet(2, 10) + LSet("StaleComp", 10) + LSet("JoinerOne", 40) + LSet(0, 1) + LSet(0, 1) + LSet("bender", 30)
	NetMsg_QueueMessage(10, msg10$, 1, 0, 1)
	NET_Listen()
	Test_AssertEqualInt(Net_PlayerCollection.Count(), 1, "Valid msg 10 added player")
	Local np:T_NetPlayer = T_NetPlayer(Net_PlayerCollection.First())
	Test_AssertEqualStr(np.CompName$, "Comp 2", "Case 10 keeps non-empty CompName")
	Test_AssertEqualInt(np.Hero, 1, "Hero matched by filename 'bender'")
	np.DevCodeLeft1 = 777

	' Case 12: authoritative PLAYERLIST preserves local DevCodeLeft1 while ordering from Host
	Local plist$ = LSet(1, 10) + LSet("Comp 1", 10) + LSet("HostOne", 40) + LSet(0, 1) + LSet(0, 1) + LSet("blue", 30) + msg10$
	NetMsg_QueueMessage(12, plist$, 1, 0, 1)
	NET_Listen()
	Test_AssertEqualInt(Net_PlayerCollection.Count(), 2, "Case 12 rebuilt 2 players")
	Local np1:T_NetPlayer = T_NetPlayer(Net_PlayerCollection.First())
	Local np2:T_NetPlayer = T_NetPlayer(Net_PlayerCollection.Last())
	Test_AssertEqualStr(np1.Name$, "HostOne", "Host player ordered first")
	Test_AssertEqualStr(np2.Name$, "JoinerOne", "Joiner player ordered second")
	Test_AssertEqualInt(np2.DevCodeLeft1, 777, "Case 12 preserved DevCodeLeft1")
	Test_AssertEqualInt(MaxPlayer, 2, "MaxPlayer synced to 2")

	' Case 99 (ESC): when in C___NET, ESC must NOT overwrite Mouse_Click$ with ESCAPE
	GameStatus = C___Net
	Mouse_Click$ = ""
	NetMsg_QueueMessage(99, "ESC", 1, 0, 1)
	NET_Listen()
	Test_AssertEqualStr(Mouse_Click$, "", "Case 99 ignores ESC in C___NET")

	' Case 99 (ESC): when in C___GAME, drops back to C___NET
	GameStatus = C___Game
	NetMsg_QueueMessage(99, "ESC", 1, 0, 1)
	NET_Listen()
	Test_AssertEqualInt(GameStatus, C___Net, "Case 99 exits C___GAME to C___NET")

	' Case 101 mid-game: kills living player, decrements Alive, preserves MaxPlayer
	SetupPlayers()
	GameStatus = C___Game
	Alive = 2
	NetMsg_QueueMessage(101, "", 2, 0, 1)
	NET_Listen()
	Local killedP:T_Player = T_Player(PlayerCollection.Last())
	Test_AssertEqualInt(killedP.Dies, 1, "Case 101 marks remote player dead")
	Test_AssertEqualInt(Alive, 1, "Case 101 decrements Alive")
	Test_AssertEqualInt(MaxPlayer, 2, "Case 101 preserves MaxPlayer mid-game")
	Print "PASS: unit tests"
End Function

Function RunHost()
	Print "=== test_network_real_handlers: host ==="
	EngineTest_ResetWorld()
	netgame_listen_port = 5053
	If HostNetGame("MBRealHandlers") <> 2 Then NetFail("HostNetGame failed on port 5053")

	Local hId = CreateNetPlayer("MBRealHandlers")
	If hId <> 1 Then NetFail("Host player ID not 1")

	Local hc:T_NetComp = New T_NetComp
	hc.Name$ = "Comp 1"
	hc.NetID = hId
	hc.IsHost = True
	Net_CompCollection.AddLast(hc)
	Net_CompCount = 1
	Net_MyNetID = hId
	Net_MyName$ = "Comp 1"
	Net_HostID = hId
	Net_Type = 2
	GameStatus = C___Net

	Menu_AddPlayer("HostHero", "Comp 1", hId, 0, 0, 0)

	' Wait for joiner Case 100 greeting and joiner's Case 10 player
	Local deadline = MilliSecs() + 8000
	While (Net_CompCollection.Count() < 2 Or Net_PlayerCollection.Count() < 2) And MilliSecs() < deadline
		NET_Listen()
		Delay(10)
	Wend
	If Net_CompCollection.Count() < 2 Or Net_PlayerCollection.Count() < 2 Then
		NetFail("Timeout waiting for joiner & player in lobby")
	EndIf

	' Broadcast authoritative PLAYERLIST then begin game so joiner creates PlayerCollection
	NET_Broadcast("PLAYERLIST")
	Delay(50)
	SetStatus(C___BEGINGAME)

	' Wait for joiner READY signal before entering C___GAME
	For Local c:T_NetComp = EachIn Net_CompCollection
		c.Ready = False
	Next
	Net_ReadyCounter = 0
	deadline = MilliSecs() + 6000
	While Net_ReadyCounter = 0 And MilliSecs() < deadline
		NET_Listen()
		Delay(10)
	Wend
	If Net_ReadyCounter = 0 Then NetFail("Host did not receive pre-game READY from joiner")

	SetupPlayers()
	EngineTest_ClearArena()
	MaxPlayer = Net_PlayerCollection.Count()
	Alive = MaxPlayer

	SetStatus(C___Game)
	Delay(50)

	' Populate rich state and broadcast via REAL NET_Broadcast calls
	Local p1:T_Player = T_Player(PlayerCollection.First())
	p1.Score = 12345
	p1.YinYang = 12
	p1.Ghost = 141
	p1.Coins = 5
	p1.Wins = 3
	RoundTime = 123456
	Darkness = 1
	Lightning = 0
	Paused = 1
	Kills[2, 1] = 4
	ShopPlayer = 2
	Map[3, 4].Ground = I_Iron
	Map[3, 4].Surface = I_Wall
	Map[3, 4].PUp = I_PUpFire
	BuildItem(5, 6, I_Bomb, 1)

	NET_Broadcast("MAP")
	NET_Broadcast("ITEMS")
	NET_Broadcast("PLAYERS")
	NET_Broadcast("TIMER")
	NET_Broadcast("KILLS")
	NET_Broadcast("SHOPDATA")

	' Wait for joiner READY & input msg 50
	For Local c:T_NetComp = EachIn Net_CompCollection
		c.Ready = False
	Next
	Net_ReadyCounter = 0
	Local p2:T_Player = T_Player(PlayerCollection.Last())
	p2.Keys = 0

	deadline = MilliSecs() + 6000
	While (Net_ReadyCounter = 0 Or p2.Keys <> 16) And MilliSecs() < deadline
		NET_Listen()
		Delay(10)
	Wend
	If Net_ReadyCounter = 0 Then NetFail("Host missed READY (Case 96)")
	If p2.Keys <> 16 Then NetFail("Host missed joiner HandleInput Keys=16 (Case 50), got " + p2.Keys)

	NET_Broadcast("GO")

	' Wait for joiner to StopNetGame -> Case 101 kills p2 and decrements Alive, preserving MaxPlayer=2
	deadline = MilliSecs() + 6000
	While Net_CompCollection.Count() > 1 And MilliSecs() < deadline
		NET_Listen()
		Delay(10)
	Wend
	If Net_CompCollection.Count() <> 1 Then NetFail("Host did not process joiner disconnect (Case 101)")
	If p2.Dies <> 1 Or Alive <> 1 Or MaxPlayer <> 2 Then
		NetFail("Case 101 post-disconnect mismatch: Dies=" + p2.Dies + " Alive=" + Alive + " MaxPlayer=" + MaxPlayer)
	EndIf

	StopNetGame()
	Print "PASS: host handler verification complete"
End Function

Function RunJoiner()
	Print "=== test_network_real_handlers: joiner ==="
	EngineTest_ResetWorld()
	Delay(350)
	netgame_listen_port = 5053
	If JoinNetGame("MBRealHandlers", "127.0.0.1") <> 1 Then NetFail("JoinNetGame failed on port 5053")

	Local cId = CreateNetPlayer("MBRealHandlers")
	If cId <= 1 Then NetFail("Joiner CreateNetPlayer returned " + cId)

	Local jc:T_NetComp = New T_NetComp
	jc.Name$ = "Comp " + cId
	jc.NetID = cId
	jc.IsHost = False
	Net_CompCollection.AddLast(jc)
	Net_CompCount = 1
	Net_MyNetID = cId
	Net_MyName$ = jc.Name$
	Net_Type = 1
	GameStatus = C___Net

	' Greet host (Case 100) and announce local player with custom DevCodeLeft1=999
	SendNetMsg(100, "", cId, 0, 1)
	InpDeviceCode[0, 0] = 999
	Menu_AddPlayer("JoinHero", Net_MyName$, Net_MyNetID, 0, 1, 0)
	Local dat$ = LSet(Net_MyNetID, 10) + LSet(Net_MyName$, 10) + LSet("JoinHero", 40) + LSet(0, 1) + LSet(0, 1) + LSet(Im_Player[1].file$, 30)
	SendNetMsg(10, dat$, Net_MyNetID, 0, 1)

	' Wait for C___BEGINGAME and authoritative PLAYERLIST (2 players)
	Local deadline = MilliSecs() + 8000
	While (GameStatus <> C___BEGINGAME Or Net_PlayerCollection.Count() < 2) And MilliSecs() < deadline
		NET_Listen()
		Delay(10)
	Wend
	If GameStatus <> C___BEGINGAME Then NetFail("Joiner did not enter C___BEGINGAME")
	If Net_PlayerCollection.Count() <> 2 Then NetFail("Joiner expected 2 players from PLAYERLIST, got " + Net_PlayerCollection.Count())

	Local preservedJoiner:T_NetPlayer = T_NetPlayer(Net_PlayerCollection.Last())
	If preservedJoiner.DevCodeLeft1 <> 999 Then NetFail("Case 12 lost DevCodeLeft1=999")

	SetupPlayers()
	EngineTest_ClearArena()
	MaxPlayer = Net_PlayerCollection.Count()
	Alive = MaxPlayer

	' Signal ready for C___GAME
	NET_Broadcast("READY")

	' Wait for host MAP, ITEMS, PLAYERS, TIMER, KILLS, SHOPDATA under real NET_Listen
	deadline = MilliSecs() + 8000
	While (Not gGotMap Or Not gGotPlayer Or ItemCollection.Count() = 0 Or ShopPlayer <> 2 Or RoundTime <> 123456) And MilliSecs() < deadline
		NET_Listen()
		Delay(10)
	Wend
	If Not gGotMap Then NetFail("Joiner missed Case 51 MAP")
	If Not gGotPlayer Then NetFail("Joiner missed Case 53 PLAYERS")
	If ItemCollection.Count() <> 1 Then NetFail("Joiner missed Case 52 ITEMS, count=" + ItemCollection.Count())
	If ShopPlayer <> 2 Then NetFail("Joiner missed Case 31 SHOPDATA")
	If RoundTime <> 123456 Or Darkness <> 1 Or Paused <> 1 Then NetFail("Joiner missed Case 54 TIMER")
	If Kills[2, 1] <> 4 Then NetFail("Joiner missed Case 44 KILLS")
	If Map[3, 4].Surface <> I_Wall Or Map[3, 4].PUp <> I_PUpFire Then NetFail("Map tile [3,4] mismatch after Case 51")

	Local syncedP1:T_Player = T_Player(PlayerCollection.First())
	If syncedP1.Score <> 12345 Or syncedP1.YinYang <> 12 Or syncedP1.Ghost <> 141 Or syncedP1.Coins <> 5 Or syncedP1.Wins <> 3 Then
		NetFail("Case 53 decode mismatch: Score=" + syncedP1.Score + " YY=" + syncedP1.YinYang + " Ghost=" + syncedP1.Ghost)
	EndIf

	' Test HandleInput() sending remote key state (msg 50) & READY/GO handshake (96/97)
	Local localP2:T_Player = T_Player(PlayerCollection.Last())
	localP2.StopTimer = 5
	localP2.Keys = (1 Shl 4)
	HandleInput()

	Net_GotGO = False
	NET_Broadcast("READY")
	deadline = MilliSecs() + 6000
	While (Not Net_GotGO) And MilliSecs() < deadline
		NET_Listen()
		Delay(10)
	Wend
	If Not Net_GotGO Then NetFail("Joiner missed GO (Case 97)")

	StopNetGame()
	Print "PASS: joiner handler verification complete"
End Function

Local mode$ = "unit"
If AppArgs.Length > 1 Then mode$ = AppArgs[1]

Select mode$
Case "unit"
	RunUnitTests()
Case "host"
	RunHost()
Case "joiner"
	RunJoiner()
Default
	Test_Fail("Unknown mode: " + mode$)
End Select
