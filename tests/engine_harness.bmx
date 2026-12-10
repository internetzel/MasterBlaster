' Headless engine test harness that includes the real MasterBlaster modules
' without creating a GUI window or loading external image/audio assets.

Include "test_common.bmx"
Include "../source/game_globals.bmx"
Include "../source/netgame_mock.bmx"
Include "../source/Menu.bmx"
Include "../source/game.bmx"
Include "../source/reg.bmx"

Function EngineTest_ResetWorld()
	Test_Terminal = True
	Debug_Fast = True

	Array_Game$[0] = "Deathmatch"
	Array_Game$[1] = "Team Hard"
	Array_Game$[2] = "Team Easy"

	Array_Level$[0] = "Normal"
	Array_Level$[1] = "Empty"
	Array_Level$[2] = "Maze"

	RestoreData Anim_Items
	For Local x = 0 To I_Ammount - 1
		Anim_Items[x] = New T_ItemAnim
		ReadData Anim_Items[x].Frame
		ReadData Anim_Items[x].Frame
		ReadData Anim_Items[x].Kind
		ReadData Anim_Items[x].PUp
		ReadData Anim_Items[x].AnimTime
		ReadData Anim_Items[x].NextItem
	Next

	RestoreData Anim_Player
	For Local x = 0 To A_P_Ammount
		Anim_Player[x] = New T_PlayerAnim
		ReadData Anim_Player[x].Frame
		ReadData Anim_Player[x].Frame
		ReadData Anim_Player[x].AnimTime
		ReadData Anim_Player[x].NextAnim
	Next

	For Local x = 0 To 20
		For Local y = 0 To 20
			Map[x, y] = New T_Map
		Next
	Next

	For Local x = 0 To 20
		MaxItems[x] = 99
		StillItems[x] = 0
		ItemCount[x] = 0
	Next

	For Local i = 0 To C_MaxPlayer - 1
		Im_Player[i] = New T_PlayerImage
		Im_Player[i].file$ = "player" + i
		Im_Player[i].DeathCry = Null
	Next
	Im_Player[0].file$ = "blue"
	Im_Player[1].file$ = "bender"
	Im_Player[2].file$ = "devil"
	MaxPlayerImage = 2

	For Local i = 0 Until C_MaxSounds
		Wav[i] = Null
		wav_id[i] = Null
	Next

	For Local i = 0 Until C_MaxItems
		Item[i] = Null
	Next
	ItemCollection.Clear()
	Itemcounter = 1

	PlayerCollection.Clear()
	Net_PlayerCollection.Clear()
	Net_CompCollection.Clear()
	InfoTextCollection.Clear()
	FrameCollection.Clear()
	FireworkCollection.Clear()
	pixeldataCollection.Clear()
	glitterdataCollection.Clear()

	For Local x = 0 To 10
		Startpoints[x, 0] = 0
		Startpoints[x, 1] = 0
		For Local y = 0 To 10
			Kills[x, y] = 0
		Next
	Next

	For Local i = 0 To C_MAX_INP_CODES - 1
		InpDeviceCode[i, 0] = 0
		InpDeviceCode[i, 1] = 0
	Next

	For Local i = 0 To 9
		HSName$[i] = "CPU" + i
		HSScore[i] = 1000 - i * 100
		HSDate$[i] = "01.01.2006"
	Next

	Player = Null
	Net_Player = Null
	Net_Comp = Null
	Net_Type = 0
	GameStatus = C___Main
	Mouse_Click$ = ""
	Action$ = ""
	MaxPlayer = 0
	Alive = 0
	Paused = 0
	Game_Mode = 0
	Shop_On = False
	Wheel_On = False
	Special_On = False
	gSpecialRound = 0
	Menu_Shrinking_On = True
	Shrinking_On = True
	Menu_Alarm_On = True
	Alarm_On = True
	CrumbleWalls = 1
	Level = 0
	LevelX = 18
	LevelY = 18
	B_Time = 6
	MaxRoundTime = B_Time * 1800
	AlarmTime = MaxRoundTime - 3300
	ShrinkTime = AlarmTime + 500
	RoundTime = 0
	Darkness = 0
	Lightning = 0
	EndTime = 0
	ShrinkX = 1
	ShrinkY = 1
	ShrinkXX = 17
	ShrinkYY = 0
	ShrinkStep = 17
	ShrinkTimer = 0
	ShopPlayer = 0
	gGotMap = False
	gGotPlayer = False
	gTraded = False
	gSubtract = 0
	PlayerRandomPos = False
	Player_StartSpeed# = 2.5
	Player_IncSpeed# = 0.9
	Player_MaxSpeed# = 5.0
	SlideValue = 4
	CBombSpeed# = 3.0
	BombTicks = 2500
	SpecialGames = 0
	SpecialProbability = 15
	QuestionItems = 0

	Net_CompCount = 0
	Net_MyName$ = "Comp 1"
	Net_MyNetID = 1
	Net_HostID = 0
	Net_ReadyCounter = 0
	Net_GotGO = False
	Net_Timer = 0
	Net_Counter = 0
End Function

Function EngineTest_CreatePlayer:T_Player(nr, compId, team = 0, name$ = "")
	Local P:T_Player = New T_Player
	If name$ = "" Then name$ = "Player" + nr
	P.Name$ = name$
	P.Nr = nr
	P.NetID = compId
	P.Team = team
	P.Image = 0
	P.Speed = Player_StartSpeed
	P.Bombs = 1
	P.Fire = 2
	P.BombKind = 0
	P.BombTicks = BombTicks / 1000 * C_FPS
	P.Anim = A_P_StandDown
	P.Score = 1500
	P.Dies = 0
	PlayerCollection.AddLast(P)
	Return P
End Function

Function EngineTest_ClearArena()
	LevelX = 18
	LevelY = 18
	ItemCollection.Clear()
	For Local i = 0 Until C_MaxItems
		Item[i] = Null
	Next
	Itemcounter = 1
	For Local y = 0 To LevelY
		For Local x = 0 To LevelX
			If x = 0 Or y = 0 Or x = LevelX Or y = LevelY Then
				Map[x, y].Ground = I_Iron
			Else
				Map[x, y].Ground = I_Free
			EndIf
			Map[x, y].Surface = 0
			Map[x, y].Item = 0
			Map[x, y].AnimTimer = 0
			Map[x, y].PUp = 0
			Map[x, y].Owner = 0
		Next
	Next
End Function
