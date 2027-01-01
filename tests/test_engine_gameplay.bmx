Strict
Import Collections.ObjectList
Import BRL.GNet
Import Image.GIF
Import BRL.StandardIO
Import Pub.StdC

Include "engine_harness.bmx"

' Direct headless tests exercising MasterBlaster's real gameplay, level,
' bomb/explosion, item/powerup, combat, shrinking, and config/highscore logic.

Function Test_LevelCreationAndMapHelpers()
	Print "--- Test_LevelCreationAndMapHelpers ---"
	EngineTest_ResetWorld()
	StillItems[0] = 4 ' bombs
	StillItems[1] = 4 ' fire
	StillItems[2] = 4 ' speed
	StillItems[11] = 4 ' coins

	CrumbleWalls = 0
	CreateLevel("Normal_2")
	Test_AssertEqualInt(Starts, 2, "Normal_2 has 2 startpoints")
	Test_AssertTrue((Map[0, 0].Ground & I_Iron) <> 0, "Top-left border is I_Iron")
	Test_AssertTrue((Map[18, 18].Ground & I_Iron) <> 0, "Bottom-right border is I_Iron")
	Test_AssertEqualInt(Map[1, 1].Ground, I_Free, "Spawn placeholder cleared to I_Free")
	Test_AssertEqualInt(GetMap(0, 0, Is_Free), Is_Iron, "GetMap detects I_Iron at border")
	Test_AssertEqualInt(GetMap(1, 1, 0), Is_Free, "GetMap reports free start tile")

	CrumbleWalls = 1
	CreateLevel("Empty_3")
	Test_AssertEqualInt(Starts, 3, "Empty_3 has 3 startpoints")

	CreateLevel("Maze_2")
	Test_AssertEqualInt(Starts, 2, "Maze_2 has 2 startpoints")

	' Verify BuildItem allocates slots 1..C_MaxItems-1 and wraps cleanly without OOB
	EngineTest_ClearArena()
	For Local s = 1 To C_MaxItems - 1
		Local idx = BuildItem(2, 2, I_Bomb, 1)
		Test_AssertEqualInt(idx, s, "Sequential BuildItem slot")
		Map[2, 2].Item = 0
	Next
	' Itemcounter should wrap cleanly back to 1; free slot 1 and allocate again
	Item[1] = Null
	Local wrappedIdx = BuildItem(3, 3, I_Bomb, 1)
	Test_AssertEqualInt(wrappedIdx, 1, "BuildItem wrapped to slot 1 cleanly")
	Print "PASS: Test_LevelCreationAndMapHelpers"
End Function

Function Test_SetupPlayersAndCleanUp()
	Print "--- Test_SetupPlayersAndCleanUp ---"
	EngineTest_ResetWorld()

	Test_AssertTrue(Menu_AddPlayer("Alice", "Comp 1", 1, 0, 0, 0), "Add Alice")
	Test_AssertTrue(Not Menu_AddPlayer("Alice", "Comp 1", 1, 0, 0, 0), "Duplicate player rejected")
	Test_AssertTrue(Menu_AddPlayer("Bob", "Comp 1", 1, 1, 1, 0), "Add Bob")
	Test_AssertEqualInt(MaxPlayer, 2, "MaxPlayer updated to 2")

	' Fill up to 9 players and confirm 10th is rejected
	For Local i = 3 To 9
		Test_AssertTrue(Menu_AddPlayer("P" + i, "Comp 1", 1, 0, 0, 0), "Add P" + i)
	Next
	Test_AssertEqualInt(MaxPlayer, 9, "MaxPlayer capped at 9")
	Test_AssertTrue(Not Menu_AddPlayer("P10", "Comp 1", 1, 0, 0, 0), "10th player rejected")

	EngineTest_ResetWorld()
	Menu_AddPlayer("Alice", "Comp 1", 1, 0, 0, 0)
	Menu_AddPlayer("Bob", "Comp 1", 1, 1, 1, 0)
	SetupPlayers()
	Test_AssertEqualInt(PlayerCollection.Count(), 2, "SetupPlayers creates 2 T_Players")

	Local p1:T_Player = T_Player(PlayerCollection.First())
	Local p2:T_Player = T_Player(PlayerCollection.Last())
	Test_AssertEqualInt(p1.Nr, 1, "First player Nr=1")
	Test_AssertEqualInt(p2.Nr, 2, "Second player Nr=2")
	Test_AssertEqualInt(p1.Score, 1500, "Initial score=1500")
	Test_AssertEqualInt(p1.Bombs, 1, "Initial bombs=1")
	Test_AssertEqualInt(p1.Fire, 2, "Initial fire=2")

	' Mutate round state and confirm GAME_CleanUp resets per-round powerups while preserving Score/Wins
	p1.Bombs = 6
	p1.Fire = 8
	p1.Speed = 5
	p1.YinYang = 1
	p1.Ghost = 141
	p1.Disease = 4
	p1.Keys = 16
	p1.Score = 2400
	p1.Wins = 3
	GAME_CleanUp()
	Test_AssertEqualInt(p1.Bombs, 1, "GAME_CleanUp resets Bombs")
	Test_AssertEqualInt(p1.Fire, 2, "GAME_CleanUp resets Fire")
	Test_AssertEqualInt(p1.YinYang, 0, "GAME_CleanUp resets YinYang")
	Test_AssertEqualInt(p1.Ghost, 0, "GAME_CleanUp resets Ghost")
	Test_AssertEqualInt(p1.Disease, 0, "GAME_CleanUp resets Disease")
	Test_AssertEqualInt(p1.Keys, 0, "GAME_CleanUp resets Keys")
	Test_AssertEqualInt(p1.Score, 2400, "GAME_CleanUp preserves Score")
	Test_AssertEqualInt(p1.Wins, 3, "GAME_CleanUp preserves Wins")
	Print "PASS: Test_SetupPlayersAndCleanUp"
End Function

Function Test_MovementAndCollision()
	Print "--- Test_MovementAndCollision ---"
	EngineTest_ResetWorld()
	EngineTest_ClearArena()
	MaxPlayer = 1
	Alive = 1
	Local p1:T_Player = EngineTest_CreatePlayer(1, 1)
	p1.x = 1 * C_ItemX
	p1.y = 1 * C_ItemY - 10

	' Move right on open corridor
	Local startX = p1.x
	p1.Keys = (1 Shl 1)
	For Local f = 1 To 4
		MovePlayer()
	Next
	Test_AssertTrue(p1.x > startX, "Player moved right on free ground")
	Test_AssertEqualInt(p1.Facing, 2, "Player Facing=2 (right)")
	Test_AssertEqualInt(p1.Anim, A_P_Right, "Player anim set to A_P_Right")

	' Move left into left iron wall at column 0; player must stop outside wall
	p1.Keys = (1 Shl 3)
	For Local f = 1 To 30
		MovePlayer()
	Next
	Local minAllowedX = 1 * C_ItemX
	Test_AssertTrue(p1.x >= minAllowedX - 2, "Player blocked by iron wall on left, x=" + p1.x)
	Test_AssertEqualInt(p1.Dies, 0, "Player still alive after wall bump")

	' Clear keys returns player to standing animation
	p1.Keys = 0
	MovePlayer()
	Test_AssertEqualInt(p1.Facing, 0, "Player Facing resets to 0 when idle")
	Test_AssertEqualInt(p1.Anim, A_P_StandLeft, "Standing animation preserves last direction")
	Print "PASS: Test_MovementAndCollision"
End Function

Function Test_BombsExplosionsKickAndPushWall()
	Print "--- Test_BombsExplosionsKickAndPushWall ---"
	EngineTest_ResetWorld()
	EngineTest_ClearArena()
	MaxPlayer = 1
	Alive = 1
	Local p1:T_Player = EngineTest_CreatePlayer(1, 1)
	p1.x = 2 * C_ItemX
	p1.y = 2 * C_ItemY - 10
	p1.Bombs = 2
	p1.Fire = 3
	p1.CanKickBombs = 1
	p1.CanPushWalls = 1

	' Drop normal bomb via MovePlayer (key bit 4)
	p1.Keys = (1 Shl 4)
	MovePlayer()
	Local bombSlot = Map[2, 2].Item
	Test_AssertTrue(bombSlot <> 0, "Bomb placed at Map[2,2].Item")
	Test_AssertEqualInt(p1.Bombs, 1, "Dropping bomb decrements Player.Bombs")
	Test_AssertEqualInt(p1.lastBomb, bombSlot, "lastBomb records dropped bomb")
	Test_AssertEqualInt(Item[bombSlot].Kind, I_Bomb, "Dropped item Kind is I_Bomb")
	Test_AssertEqualInt(Item[bombSlot].Range, 3, "Bomb range matches Player.Fire")

	' Walk right off bomb, then test TryToPushBomb sliding across free tiles
	p1.Keys = 0
	Test_AssertEqualInt(TryToPushBomb(2, 2, 1, 0, 1), 1, "TryToPushBomb starts sliding right")
	Test_AssertTrue(Item[bombSlot].Move > 0, "Kicked bomb has positive Move steps")
	For Local tick = 1 To 25
		HandleMap()
	Next
	Test_AssertEqualInt(Map[2, 2].Item, 0, "Origin tile cleared after kicked bomb moved")
	Test_AssertEqualInt(Map[3, 2].Item, bombSlot, "Bomb reached neighbor tile [3,2]")

	' Ignite bomb directly and verify bomb slot released & explosions spawned
	IgniteBomb(bombSlot)
	Test_AssertEqualInt(p1.Bombs, 2, "IgniteBomb restores Player.Bombs")
	Test_AssertEqualInt(Map[3, 2].Surface, I_Explosion, "IgniteBomb puts center explosion on Map[3,2]")
	Test_AssertTrue(Map[3, 2].Item <> bombSlot, "IgniteBomb replaces bomb slot on Map[3,2]")
	Test_AssertTrue(Item[bombSlot] = Null, "Bomb item slot freed")
	Test_AssertTrue(ItemCollection.Count() > 0, "Explosion rays spawned in ItemCollection")

	' Clear map and test Controller bomb -> IgniteBomb restores BombKind=2
	EngineTest_ClearArena()
	Player = p1
	p1.x = 5 * C_ItemX
	p1.y = 5 * C_ItemY - 10
	p1.BombKind = 2
	TryToDropBomb()
	Local ctrlSlot = Map[5, 5].Item
	Test_AssertTrue(ctrlSlot <> 0, "Controller bomb placed")
	Test_AssertEqualInt(p1.BombKind, 3, "Player entered controlling state (BombKind=3)")
	Test_AssertEqualInt(Item[ctrlSlot].LifeForce, 0, "Controller bomb has LifeForce=0")
	IgniteBomb(ctrlSlot)
	Test_AssertEqualInt(p1.BombKind, 2, "Igniting controller bomb restores BombKind=2")
	Test_AssertEqualInt(p1.TimeBomb, 0, "Igniting controller bomb clears TimeBomb")

	' Test TryToPushWall preserving hidden PowerUp onto destination tile
	EngineTest_ClearArena()
	PutInMap(7, 5, I_Wall, 0)
	Map[7, 5].PUp = I_PUpFire
	Player = p1
	TryToPushWall(7, 5, 1, 0, p1.Nr)
	Test_AssertEqualInt(Map[7, 5].Surface, 0, "Source wall tile cleared")
	Test_AssertTrue(Map[7, 5].Item <> 0, "Sliding wall item spawned")
	For Local tick = 1 To 15
		HandleMap()
	Next
	Test_AssertEqualInt(Map[8, 5].Surface, I_Wall, "Pushed wall landed at Map[8,5]")
	Test_AssertEqualInt(Map[8, 5].PUp, I_PUpFire, "Hidden PowerUp preserved on pushed wall")
	Print "PASS: Test_BombsExplosionsKickAndPushWall"
End Function

Function Test_PowerUpsAndCombatRules()
	Print "--- Test_PowerUpsAndCombatRules ---"
	EngineTest_ResetWorld()
	EngineTest_ClearArena()
	MaxPlayer = 3
	Alive = 3
	Game_Mode = 1 ' Team Hard

	Local p1:T_Player = EngineTest_CreatePlayer(1, 1, 0, "A1")
	Local p2:T_Player = EngineTest_CreatePlayer(2, 1, 0, "A2") ' same team as A1
	Local p3:T_Player = EngineTest_CreatePlayer(3, 2, 1, "B1") ' opposing team

	p1.x = 4 * C_ItemX
	p1.y = 4 * C_ItemY - 10
	p2.x = 5 * C_ItemX
	p2.y = 5 * C_ItemY - 10
	p3.x = 6 * C_ItemX
	p3.y = 6 * C_ItemY - 10
	Player = p1

	' Collect Fire, Speed (clamped at MaxSpeed), Coin, Bag, Stop
	PutInMap(4, 4, I_PUpFire, 0)
	CollectItem()
	Test_AssertEqualInt(p1.Fire, 3, "Fire pickup increments Fire")
	Test_AssertEqualInt(Map[4, 4].Surface, 0, "Picked up powerup removed from map")

	p1.Speed = Player_MaxSpeed - 0.1
	PutInMap(4, 4, I_PUpSpeed, 0)
	CollectItem()
	Test_AssertTrue(p1.Speed > Player_MaxSpeed - 0.1, "Speed pickup increments when below MaxSpeed")
	Local maxed# = p1.Speed
	PutInMap(4, 4, I_PUpSpeed, 0)
	CollectItem()
	Test_AssertTrue(Abs(p1.Speed - maxed#) < 0.001, "Speed pickup stops incrementing at/above MaxSpeed")

	PutInMap(4, 4, I_PUpCoin, 0)
	CollectItem()
	PutInMap(4, 4, I_PUpBag, 0)
	CollectItem()
	Test_AssertEqualInt(p1.Coins, 4, "Coin (+1) and Bag (+3) grant 4 coins")

	' Ghost blocked during alarm, granted before alarm
	RoundTime = AlarmTime
	PutInMap(4, 4, I_PUpGhost, 0)
	CollectItem()
	Test_AssertEqualInt(p1.Ghost, 0, "Ghost blocked at/after AlarmTime")
	RoundTime = 0
	PutInMap(4, 4, I_PUpGhost, 0)
	CollectItem()
	Test_AssertEqualInt(p1.Ghost, 141, "Ghost granted before AlarmTime")
	p1.Ghost = 0

	' Stop powerup freezes opposing team (p3) but not teammate (p2) or self (p1)
	PutInMap(4, 4, I_PUpStop, 0)
	CollectItem()
	Test_AssertEqualInt(p1.StopTimer, 0, "Stop does not freeze collector")
	Test_AssertEqualInt(p2.StopTimer, 0, "Stop skips teammate in team mode")
	Test_AssertEqualInt(p3.StopTimer, 200, "Stop freezes living enemy")

	' YinYang armor blocks lethal hit once
	p3.YinYang = 1
	Player = p3
	PlayerShouldDie(p1.Nr)
	Test_AssertEqualInt(p3.Dies, 0, "YinYang absorbs lethal hit")
	Test_AssertEqualInt(p3.YinYang, 12, "YinYang transitions 1 -> 12")

	' Ghost prevents explosion death inside MovePlayer
	p3.YinYang = 0
	p3.Ghost = 141
	p3.x = 6 * C_ItemX
	p3.y = 6 * C_ItemY - 10
	PutInMap(6, 6, I_Explosion, p1.Nr)
	MovePlayer()
	Test_AssertEqualInt(p3.Dies, 0, "Ghost prevents explosion death")

	' Normal kill scoring & Kills matrix update
	p3.Ghost = 0
	Player = p3
	Local p1ScoreBefore = p1.Score
	Local p2ScoreBefore = p2.Score
	Local p3ScoreBefore = p3.Score
	PlayerShouldDie(p1.Nr)
	Test_AssertEqualInt(p3.Dies, 100, "Victim marked dying (Dies=100)")
	Test_AssertEqualInt(p3.Score, p3ScoreBefore - C_ScoreKilled, "Victim loses C_ScoreKilled")
	Test_AssertEqualInt(p1.Score, p1ScoreBefore + C_ScoreKill + C_ScoreSurviver, "Killer gains kill + survivor bonus")
	Test_AssertEqualInt(p2.Score, p2ScoreBefore + C_ScoreSurviver, "Living teammate gains survivor bonus")
	Test_AssertEqualInt(Kills[p3.Nr, p1.Nr], 1, "Kill matrix records p1 killing p3")

	' Suicide penalty
	Player = p2
	Local p2BeforeSuicide = p2.Score
	PlayerShouldDie(p2.Nr)
	Test_AssertEqualInt(p2.Score, p2BeforeSuicide - C_ScoreSuicide, "Suicide subtracts C_ScoreSuicide")
	Test_AssertEqualInt(Kills[p2.Nr, p2.Nr], 1, "Suicide recorded in Kills matrix")

	' Ankh revives dead teammate (Dies=1)
	p2.Dies = 1
	Alive = 1
	Player = p1
	PutInMap(4, 4, I_PUpAnkh, 0)
	CollectItem()
	Test_AssertEqualInt(p2.Dies, 0, "Ankh revives dead teammate")
	Test_AssertEqualInt(Alive, 2, "Alive incremented on Ankh revive")
	Print "PASS: Test_PowerUpsAndCombatRules"
End Function

Function Test_ShrinkLevel()
	Print "--- Test_ShrinkLevel ---"
	EngineTest_ResetWorld()
	EngineTest_ClearArena()
	Shrinking_On = True
	ShrinkX = 1
	ShrinkY = 1
	ShrinkXX = 17
	ShrinkYY = 0
	ShrinkStep = 17

	For Local stepIdx = 1 To 20
		ShrinkLevel()
	Next
	Test_AssertEqualInt(Map[1, 1].Surface, I_Shrinking, "Corner tile shrunk first")
	Test_AssertEqualInt(Map[17, 1].Surface, I_Shrinking, "Top edge reached [17,1]")
	Test_AssertEqualInt(Map[17, 4].Surface, I_Shrinking, "Shrinking turned down right edge")
	Print "PASS: Test_ShrinkLevel"
End Function

Function Test_ConfigAndHighscores()
	Print "--- Test_ConfigAndHighscores ---"
	EngineTest_ResetWorld()

	Test_AssertTrue(Abs(findvalue("val=3.5;comment", 1.0, 10.0) - 3.5) < 0.01, "findvalue parses float")
	Test_AssertTrue(Abs(findvalue("val=-5", 1.0, 10.0) - 1.0) < 0.01, "findvalue clamps min")
	Test_AssertTrue(Abs(findvalue("val=999", 1.0, 10.0) - 10.0) < 0.01, "findvalue clamps max")

	ParseAdditional("playerstartspeed=4.25")
	Test_AssertTrue(Abs(Player_StartSpeed - 4.25) < 0.01, "ParseAdditional updates Player_StartSpeed")
	ParseAdditional("bombticks=1800")
	Test_AssertEqualInt(BombTicks, 1800, "ParseAdditional updates BombTicks")
	ParseAdditional("crumblewalls=0")
	Test_AssertEqualInt(CrumbleWalls, 0, "ParseAdditional updates CrumbleWalls")
	ParseAdditional("specialhaste=1")
	ParseAdditional("specialnukem=1")
	Test_AssertEqualInt(SpecialGames, (1 Shl 0) | (1 Shl 3), "SpecialGames bitmask updated")
	ParseAdditional("???darkness=1")
	ParseAdditional("???wallbomb=1")
	Test_AssertEqualInt(QuestionItems, (1 Shl 0) | (1 Shl 3), "QuestionItems bitmask updated")

	HS_Insert("Low", 50, "10.12.2026")
	Test_AssertEqualInt(HSScore[9], 100, "Low score below 10th place ignored")
	HS_Insert("Champion", 5000, "10.12.2026")
	Test_AssertEqualStr(HSName$[0], "Champion", "Top score inserted at slot 0")
	Test_AssertEqualInt(HSScore[0], 5000, "Slot 0 score is 5000")
	Test_AssertEqualInt(HSScore[1], 1000, "Previous #1 shifted to #2")

	Test_AssertEqualStr(Reg_FormatString$("  a b-c "), "AB-C", "Reg_FormatString strips spaces and uppercases")
	Print "PASS: Test_ConfigAndHighscores"
End Function

Print "=== test_engine_gameplay ==="
Test_LevelCreationAndMapHelpers()
Test_SetupPlayersAndCleanUp()
Test_MovementAndCollision()
Test_BombsExplosionsKickAndPushWall()
Test_PowerUpsAndCombatRules()
Test_ShrinkLevel()
Test_ConfigAndHighscores()
Print "PASS: all engine gameplay tests"
