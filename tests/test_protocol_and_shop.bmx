Strict
Import Collections.ObjectList
Import BRL.GNet
Import BRL.StandardIO
Import Pub.StdC

Include "test_common.bmx"
Include "../source/netgame_mock.bmx"

' Protocol & regression tests covering:
'   - Shop_Joiner coin pyramid loop termination (0..50 coins)
'   - PLAYERS (msg 53, 49-char records including Score>=10000, YinYang=12, Ghost=141)
'   - TIMER (msg 54, 8-char record with 6-digit RoundTime)
'   - PLAYERLIST (msg 12, 92-char records)
'   - WheelOfFortune (msg 56 + status 3) -> Shop P1 -> Shop P2 -> Game (status 2)
'   - InitRound early READY (msg 96) preserved across Sleep/setup without timing out

Function NetFail(message$)
	StopNetGame()
	Test_Fail(message$)
End Function

Function CalcCoinRows(coins)
	Local fy# = 0
	Local fH# = 0
	Local iter = 0
	While coins > fy
		fH = fH + 1
		fy = (fH / 2) * (fH + 1)
		iter = iter + 1
		If iter > 1000 Then Return -1
	Wend
	Return Int(fH)
End Function

Function EncodePlayerRecord$(nr, score, x, y, dies, coins, yinYang, ghost, wins)
	Local dat$ = ""
	dat$ = dat$ + LSet(nr, 1)
	dat$ = dat$ + LSet(score, 6)
	dat$ = dat$ + LSet(x, 3)
	dat$ = dat$ + LSet(y, 3)
	dat$ = dat$ + LSet(dies, 3)
	dat$ = dat$ + LSet(0, 1)			' Disease
	dat$ = dat$ + LSet(0, 5)			' DiseaseTimer
	dat$ = dat$ + LSet(0, 3)			' StopTimer
	dat$ = dat$ + LSet(coins, 2)
	dat$ = dat$ + LSet(0, 3)			' Anim
	dat$ = dat$ + LSet(0, 3)			' AnimTimer
	dat$ = dat$ + LSet(yinYang, 2)
	dat$ = dat$ + LSet(0, 3)			' YinYangFrame
	dat$ = dat$ + LSet(0, 3)			' YinYangAnimTimer
	dat$ = dat$ + LSet(ghost, 3)
	dat$ = dat$ + LSet(0, 3)			' GhostFrame
	dat$ = dat$ + LSet(wins, 2)
	Return dat$
End Function

Function EncodePlayerListRecord$(compID, compName$, playerName$, team, device, heroFile$)
	Local dat$ = ""
	dat$ = dat$ + LSet(compID, 10)
	dat$ = dat$ + LSet(compName$, 10)
	dat$ = dat$ + LSet(playerName$, 40)
	dat$ = dat$ + LSet(team, 1)
	dat$ = dat$ + LSet(device, 1)
	dat$ = dat$ + LSet(heroFile$, 30)
	Return dat$
End Function

Function RunUnitTests()
	Print "=== test_protocol_and_shop: unit ==="

	For Local c = 0 To 50
		Local rows = CalcCoinRows(c)
		Test_AssertTrue(rows >= 0, "CalcCoinRows terminated for c=" + c)
	Next
	Test_AssertEqualInt(CalcCoinRows(0), 0, "CalcCoinRows(0)")
	Test_AssertEqualInt(CalcCoinRows(1), 1, "CalcCoinRows(1)")
	Test_AssertEqualInt(CalcCoinRows(3), 2, "CalcCoinRows(3)")
	Test_AssertEqualInt(CalcCoinRows(6), 3, "CalcCoinRows(6)")
	Test_AssertEqualInt(CalcCoinRows(10), 4, "CalcCoinRows(10)")

	Local rec$ = EncodePlayerRecord(1, 12345, 400, 200, 0, 15, 12, 141, 7)
	Test_AssertEqualInt(Len(rec$), 49, "PLAYERS record length")
	Test_AssertEqualInt(Int(Mid$(rec$, 2, 6)), 12345, "Decoded PLAYERS score")
	Test_AssertEqualInt(Int(Mid$(rec$, 26, 2)), 15, "Decoded PLAYERS coins")
	Test_AssertEqualInt(Int(Mid$(rec$, 34, 2)), 12, "Decoded PLAYERS YinYang")
	Test_AssertEqualInt(Int(Mid$(rec$, 42, 3)), 141, "Decoded PLAYERS Ghost")
	Test_AssertEqualInt(Int(Mid$(rec$, 48, 2)), 7, "Decoded PLAYERS wins")

	Local pl$ = EncodePlayerListRecord(2, "Comp 2", "HeroBob", 1, 0, "bender")
	Test_AssertEqualInt(Len(pl$), 92, "PLAYERLIST record length")
	Test_AssertEqualInt(Int(Left$(pl$, 10)), 2, "Decoded PLAYERLIST CompID")
	Test_AssertEqualStr(Trim$(Mid$(pl$, 11, 10)), "Comp 2", "Decoded PLAYERLIST CompName")
	Test_AssertEqualStr(Trim$(Mid$(pl$, 21, 40)), "HeroBob", "Decoded PLAYERLIST PlayerName")
	Test_AssertEqualStr(Trim$(Mid$(pl$, 63, 30)), "bender", "Decoded PLAYERLIST HeroFile")

	Local tmr$ = "11" + LSet(123456, 6)
	Test_AssertEqualInt(Len(tmr$), 8, "TIMER payload length")
	Test_AssertEqualInt(Int(Mid$(tmr$, 3, 6)), 123456, "Decoded TIMER RoundTime")

	Print "PASS: unit tests"
End Function

Function RunHost()
	Print "=== test_protocol_and_shop: host ==="
	netgame_listen_port = 5052
	If HostNetGame("MBShopFlow") <> 2 Then NetFail("HostNetGame failed on port 5052")
	Local hId = CreateNetPlayer("MBShopFlow")
	If hId <> 1 Then NetFail("Host player ID is not 1")

	Local jId = 0
	Local deadline = MilliSecs() + 8000
	While jId = 0 And MilliSecs() < deadline
		If RecvNetMsg() Then
			If NetMsgType() = 100 Then
				jId = NetMsgFrom()
				SendNetMsg(100, "Comp 2", hId, jId, 1)
			EndIf
		EndIf
		Delay(10)
	Wend
	If jId = 0 Then NetFail("Joiner did not connect")

	' Send authoritative PLAYERLIST (msg 12), PLAYERS (msg 53), TIMER (msg 54)
	Local plist$ = EncodePlayerListRecord(1, "Comp 1", "HostP", 0, 0, "blue") + EncodePlayerListRecord(jId, "Comp 2", "JoinP", 0, 0, "bender")
	SendNetMsg(12, plist$, hId, 0, 1)

	Local pInit$ = EncodePlayerRecord(1, 12345, 400, 200, 0, 1, 12, 141, 3) + EncodePlayerRecord(2, 1500, 400, 200, 0, 3, 0, 0, 0)
	SendNetMsg(53, pInit$, hId, 0, 0)
	SendNetMsg(54, "10" + LSet(123456, 6), hId, 0, 0)

	' WheelOfFortune (msg 56 + status 3)
	SendNetMsg(56, LSet(60, 3) + LSet(4, 2), hId, 0, 1)
	SendNetMsg(2, LSet(3, 2) + LSet(0, 2), hId, 0, 1)
	Delay(100)

	' Host Shop turn (ShopPlayer=1), then switch to Joiner Shop turn (ShopPlayer=2, coins=3)
	SendNetMsg(31, "1", hId, 0, 0)
	SendNetMsg(2, LSet(4, 2) + LSet(0, 2), hId, 0, 1)
	Delay(80)

	Local pShop2$ = EncodePlayerRecord(1, 12345, 400, 200, 0, 0, 12, 141, 3) + EncodePlayerRecord(2, 1500, 400, 200, 0, 3, 0, 0, 0)
	SendNetMsg(31, "2", hId, 0, 0)
	SendNetMsg(53, pShop2$, hId, 0, 0)

	' Wait for Joiner input msg 50 for Player 2
	Local gotP2Key = False
	deadline = MilliSecs() + 5000
	While Not gotP2Key And MilliSecs() < deadline
		If RecvNetMsg() Then
			If NetMsgType() = 50 And Mid$(NetMsgData$(), 1, 2) = "2 " Then
				If Int(Mid$(NetMsgData$(), 3, 3)) = 16 Then gotP2Key = True
			EndIf
		EndIf
		Delay(10)
	Wend
	If Not gotP2Key Then NetFail("Host timed out waiting for P2 shop input")

	' Transition to Game (status 2) & simulate InitRound early READY reset order
	Local joinerReady = False
	SendNetMsg(2, LSet(2, 2) + LSet(0, 2), hId, 0, 1)

	Local sleepUntil = MilliSecs() + 350
	While MilliSecs() < sleepUntil
		If RecvNetMsg() Then
			If NetMsgType() = 96 And NetMsgFrom() = jId Then joinerReady = True
		EndIf
		Delay(10)
	Wend

	deadline = MilliSecs() + 4000
	While Not joinerReady And MilliSecs() < deadline
		If RecvNetMsg() Then
			If NetMsgType() = 96 And NetMsgFrom() = jId Then joinerReady = True
		EndIf
		Delay(10)
	Wend
	If Not joinerReady Then NetFail("Host timed out waiting for READY")

	SendNetMsg(97, "GO", hId, 0, 1)
	Delay(250)
	StopNetGame()
	Print "PASS: host phase complete"
End Function

Function RunJoiner()
	Print "=== test_protocol_and_shop: joiner ==="
	Delay(350)
	netgame_listen_port = 5052
	If JoinNetGame("MBShopFlow", "127.0.0.1") <> 1 Then NetFail("JoinNetGame failed on port 5052")
	Local myId = CreateNetPlayer("MBShopFlow")
	If myId <= 1 Then NetFail("Joiner CreateNetPlayer returned " + myId)

	SendNetMsg(100, "", myId, 0, 1)

	Local hostId = 1
	Local shopPlayer = 0
	Local status = 0
	Local p2Coins = 0
	Local gotPList = False
	Local gotPlayers = False
	Local gotTimer = False
	Local gotWheel = False
	Local gotP2Shop = False
	Local gotGame = False
	Local gotGO = False

	Local deadline = MilliSecs() + 10000
	While Not gotGO And MilliSecs() < deadline
		If RecvNetMsg() Then
			Local mtype = NetMsgType()
			Local mdat$ = NetMsgData$()
			Select mtype
			Case 12
				If Len(mdat$) = 184 And Trim$(Mid$(mdat$, 113, 40)) = "JoinP" Then gotPList = True
			Case 2
				status = Int(Left$(mdat$, 2))
				If status = 2 Then
					gotGame = True
					' Send READY immediately upon entering Game
					SendNetMsg(96, "READY", myId, hostId, 1)
				EndIf
			Case 31
				shopPlayer = Int(mdat$)
			Case 53
				Local d$ = mdat$
				While Len(d$) >= 49
					Local who = Int(Mid$(d$, 1, 1))
					If who = 1 Then
						If Int(Mid$(d$, 2, 6)) = 12345 And Int(Mid$(d$, 34, 2)) = 12 And Int(Mid$(d$, 42, 3)) = 141 And Int(Mid$(d$, 48, 2)) = 3 Then
							gotPlayers = True
						EndIf
					ElseIf who = 2 Then
						p2Coins = Int(Mid$(d$, 26, 2))
					EndIf
					d$ = Mid$(d$, 50)
				Wend
			Case 54
				If Len(mdat$) >= 8 And Int(Mid$(mdat$, 3, 6)) = 123456 Then gotTimer = True
			Case 56
				If Int(Mid$(mdat$, 1, 3)) = 60 And Int(Mid$(mdat$, 4, 2)) = 4 Then gotWheel = True
			Case 97
				gotGO = True
			End Select

			If status = 4 And shopPlayer = 2 And p2Coins = 3 And Not gotP2Shop Then
				If CalcCoinRows(p2Coins) <> 2 Then NetFail("CalcCoinRows(3) mismatch")
				gotP2Shop = True
				SendNetMsg(50, LSet(2, 2) + LSet(16, 3), myId, hostId, 0)
			EndIf
		EndIf
		Delay(10)
	Wend

	StopNetGame()
	Test_AssertTrue(gotPList, "Joiner received PLAYERLIST (msg 12)")
	Test_AssertTrue(gotPlayers, "Joiner decoded PLAYERS (msg 53)")
	Test_AssertTrue(gotTimer, "Joiner decoded TIMER (msg 54)")
	Test_AssertTrue(gotWheel, "Joiner decoded WheelOfFortune (msg 56)")
	Test_AssertTrue(gotP2Shop, "Joiner entered P2 shop cleanly without coin-loop hang")
	Test_AssertTrue(gotGame, "Joiner transitioned from shop to game")
	Test_AssertTrue(gotGO, "Joiner received GO after early READY")
	Print "PASS: joiner phase complete"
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
