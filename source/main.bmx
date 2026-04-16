' Master Blaster
'
' V2006 1.0
'
' (c) 2006 Alexander Ivanof
'
'-----------------------------------------------------------------------------------------------
Strict
Import Collections.ObjectList

Graphics 800,600
HideMouse()



'--- DEBUG -----------
Global Ausgabe$								' Global debug variable
Global Ausgabe2$							' Global debug variable
Global Test_Var=0
Const  Test_Debug			=	False
Global Test_Terminal	=	False
Global Debug_Fast			=	False
'Global debugfont = LoadFont( "font/ComicRelief-Regular.ttf",17,False )
'Global debugimage = LoadImage("debugimage.bmp")
'Global db1
'Global db2
'--- Const -----------

Const version$				=	"1.0"
Const VERSYEAR				=	2006
Const REGVERSION			=	1    	' set To True For all features

Const C_ScreenX				=	800 	'|
Const C_HalfScreenX   = C_ScreenX/2
Const C_ScreenY				=	600  	'|Screen Size
Const C_HalfScreenY   = C_ScreenY/2
Const C_ScreenDepth		=	24   	'|

Const C_OffX					=	105  	' horizontal start position of the game map in pixels
Const C_PlayerX				=	53		' horizontal size of a player frame in pixels
Const C_PlayerY				=	53		' vertical size of a player frame in pixels
Const C_ItemX					=	33   	' horizontal size of a item frame in pixels
Const C_ItemY					=	33   	' vertical size of a item frame in pixels
Const C_ItemCountX		=	11		' horizontal number of items in the item image
Const C_ItemCountY		=	13   	' vertical number of items in the item image
Global C_MaxItems			=	500
Const C_MaxPlayer     = 30
Const C_MaxPlVideos 	=	100
Const C_MaxConfigs		=	30
Const C_MaxConShown		=	5

Const C_FPS						=	60		' frames per second
Const C_MaxSounds			=	120

Const C_ScoreKill			=	50		' score For killing someone
Const C_ScoreKilled		=	25    ' subtracted from your score when killed
Const C_ScoreSuicide	=	75    ' subtracted from your score when killed yourself
Const C_ScoreQuestion	=	25    ' score For collecting a question mark item
Const C_ScoreWin			=	100   ' score For winning a Round
Const C_ScoreWinner		=	200   ' score For winning a complete Round
Const C_ScoreAnkh			=	25    ' score For reviving your team player
Const C_ScoreSurviver	=	20    ' score For surviving, when someone Else was killed

Const C___Main				=	0			'|							
Const C___Net					=	1			'|
Const C___Game				=	2			'|
Const C___Wheel				=	3			'|Game Status (For Network)
Const C___Shop				=	4			'|
Const C___Winner			=	5			'|
Const C___Wins				=	6			'|
Const C___Kills				=	7			'|
Const C___BEGINGAME		=	8
Const C___MENU				=	9

Const C_MAX_INP_CODES = 24

'--- Menu ------------

Global starfield_angle# = 0
Global logo_state
Global logo_angle#
Global logo_angle2#
Global logo_angle3

Global gBoomSpeed=11
Global gBoomSpeed2=12
Global gSubtract
Global gTraded
Global gSpecialRound

Global Game_Mode=0
Global Shop_On=False
Global Shrinking_On
Global Menu_Shrinking_On=True
Global Wheel_On=False
Global Music_On=True
Global Video_On=False
Global Pitch_On=False
Global Alarm_On
Global Menu_Alarm_On=True
Global Special_On=False
Global Level=0
Global WinsNeeded=5				' No. of wins needed To win match
Global MaxPlayerImage
Global B_Time=6
Global GetJoy=False
Global Getinput=False
Global ConfigEntryOffset=0
Global ConfigEntryChoosed=0
Global InpDeviceCode[C_MAX_INP_CODES,2]


Global Net_Type						' 0 - none, 1 - Join, 2 - Host
Global GameStatus					' 0-Main,1-Net,2-Game,3-Wheel,4-Shop,5-Wins,6-Winner,7-Kills
Global Mouse_Click$					' framename clicked on
Global mouse_oldtime = MilliSecs()
Global mouse_time = 1000
Global first_click = False
Global click_lock  = False
Global xmouse
Global xmouse_host
Global ymouse
Global ymouse_host
Global mouseclick_host = 0
Global wobblescreen_cnt   = 0
Global wobblescreen_angle = 0

Global Array_Configs$[C_MaxConfigs]
Global Array_Team$[4]
Global Array_Device$[16]
Global Array_Time$[2]
Global Array_Game$[3]
Global Array_Level$[3]

Global Net_Player:T_NetPlayer
Global Net_PlayerCollection:TObjectList = new TObjectList
Global Net_Comp:T_NetComp
Global Net_CompCollection:TObjectList = new TObjectList
Global Net_CompCount				' No. of networkcomputer

Global Net_MyName$					' this computers-name
Global Net_MyNetID					' this computers-Network-ID
Global Net_HostID					' Host's Netowrk-ID
Global Net_Chat$					' chatmessage
Global Net_Counter
Global Net_Counter2

Global Net_ReadyCounter
Global Net_Timer
Global IPAddress$
Global IOTimer

Global HSName$[10]
Global HSScore[10]
Global HSDate$[10]

'---Background in Menu Network---
Const C_MaxMenuBombs     = 150
Type T_MenuBomb
	Field posx#
	Field posy#
	Field frame
	Field dist
	Field explode
End Type

Type T_MenuBlue
	Field posx#
	Field posy#
	Field frame
	Field Image:TImage
	Field Sound:TSound
	Field SoundID:TChannel
	Field timer
	Field explode
	Field want_explode
End Type

Type T_MenuRedBomb
	Field posx#
	Field posy#
	Field speedx#
	Field speedy#
	Field accx#
	Field accy#
	Field anim
	Field timer
	Field explode	
End Type

Global Im_MousePointer:TImage
Global Im_MenuBomb:TImage
Global    Im_MenuBombExplode:TImage[8]
Global Im_MenuRedBombExplode:TImage
Global MenuRedBomb:T_MenuRedBomb
Global MenuBlue:T_MenuBlue
Global    MenuBomb:T_MenuBomb[C_MaxMenuBombs]
Global bomb_frametimer= 0
Global BombSound:TSound
Global BombSoundRed:TSound
Global BombSoundID:TChannel
Global MouseHitx = -1
Global MouseHity = -1


'--- Sounds -------------
Global Wav:TSound[C_MaxSounds]
Global wav_id:TChannel[C_MaxSounds]
Global WavPitch[120]
Global MusicFile$[100]
Global backmusic:TSound = Null
Global backmusic_chn:TChannel

'--- Images -------------
Global Im_Image:TImage
Global Im_Image2:TImage
Global Im_Buttons:TImage
Global Im_Mouse:TImage
Global    Im_Player:T_PlayerImage[C_MaxPlayer]
Global    Im_Player_Exists[C_MaxPlayer]
Global Im_Player_Menu:TImage
Global Im_Items:TImage
Global Im_Other:TImage
Global Im_Ghost:TImage
Global Im_Disease:TImage
Global Im_TimeRamp:TImage
Global frontimage:TRenderImage = CreateRenderImage(C_ScreenX,C_ScreenY)

'--- Fonts --------------
Global Font_24:TImageFont

'--- Game ---------------
Global TIMER:TTimer
Global Action$
Global RandomSeed
Global Brake
Global Wheel_Value

Global Map:T_Map[50,50]				' 0=ground, 1=Top, 2= ->Item, 3=Extras, 4=AnimTimer
Global Anim_Items:T_ItemAnim[I_Ammount]
Global Anim_Player:T_PlayerAnim[100]
Global Item:T_Item[C_MaxItems]			' Anim,x,y,ATime,Owner,LifeForcer,FireRange,xx,yy,MoveTimer,MoveTimerMax,Type

Global Kills[11,11]					' Who killed who
Global Startpoints[11,2]

Global MaxPlayer					' No. of all players
Global Alive						' No. of players ALIVE
Global Paused
Global 	 video_name$[0]

'additional config variables
Global PlayerRandomPos    = True
Global Player_StartSpeed# = 2.5
Global Player_IncSpeed#	  = 0.9 	
Global Player_MaxSpeed#	  = 5
Global SlideValue				  = 4	
Global CBombSpeed#		    = 3
Global BombTicks				  =	2500
Global SpecialGames			  =	0
Global SpecialProbability	=	15
Global QuestionItems		  =	0
Global CrumbleWalls 		  =	1


Global MaxRoundTime					' Max. age of Round
Global RoundTime					' age of Round, If reaches Max Then drawn game
Global ShrinkTime					' age at which shrinking starts
Global AlarmTime					' age at which alarm is set off
Global Darkness
Global Lightning
Global EndTime

Global LevelX,LevelY,MaxWalls,Starts
Global Player:T_Player
Global Item_X,Item_Y,Item_Owner
Global Itemcounter=1
Global Check
Global MaxMusic
Global MusicTime
Global MusicPitch
Global MusicPlays
Global ShrinkX,ShrinkY
Global ShrinkXX,ShrinkYY
Global ShrinkStep
Global ShrinkTimer

Global ShopPlayer

Global MaxItems[21]					' Max No.of Items 0-none,1-one,....,99=Auto
Global StillItems[21]					' No.of Items still To set up
Global ItemCount[21]					' Temporary Items To set up


Global Snd1
Global Snd2
Global Channel
Global musicvolume# = 1
Global alarmvolume# = 1
Global mv_oldtime = 0
Global musicvolume_changed

Global Reg_File$
Global Reg_Name$
Global Reg_Code$

Const CMAXSWARMS = 20
Global swarm:swarmdata[CMAXSWARMS]

Global gamma_cnt


Const firex=0
Const firey=400
Const firew=800
Const fireh=100
Global 	fire[0,0]
Global fireimg



'-------------BLUR---------------------------------
Const MAX_BALL=400,BLUR_W=200,BLUR_H=150
'divide array Const
Const DIV_NUM=255*5
'ball X_pos,Y_pos,X-speed,Y_speed,Red,Green,Blue
Type ball
Field x#,y#,x_s#,y_s#,r,g,b
End Type
'blur array
Global in[BLUR_W,BLUR_H]
'divide array used To speed it up a bit
Global div[DIV_NUM]
'create an image To draw blur To
Global blurpage:TRenderImage
'--------------------------------------------------

'----- Joinerdata
Global gGotMap
Global gGotPlayer

'TEST
Global Sum1%,Sum2%

Global xval[20]
Global yval[20]

Global AIMap[30,30,3]

Global pixeldataCollection:TObjectList = new TObjectList
Global InfoTextCollection:TObjectList = new TObjectList
Global ItemCollection:TObjectList = new TObjectList
Global PlayerCollection:TObjectList = new TObjectList
Global FrameCollection:TObjectList = new TObjectList
Global FireworkCollection:TObjectList = new TObjectList
Global TwisterTxtCollection:TObjectList = new TObjectList
Global TxtCollection:TObjectList = new TObjectList
Global starCollection:TObjectList = new TObjectList
Global shooting_starCollection:TObjectList = new TObjectList
Global starskydataCollection:TObjectList = new TObjectList
Global logopixeldataCollection:TObjectList = new TObjectList
Global glitterdataCollection:TObjectList = new TObjectList
Global ballCollection:TObjectList = new TObjectList

'------------------------------------------------------------------------------------------ MAIN
'------------------------------------------------------------------------------------------ MAIN
'------------------------------------------------------------------------------------------ MAIN
'Reg_File$="REGISTER.DAT"
AppTitle ="Master Blaster "+VERSYEAR

If (REGVERSION) Then
	Reg_Name$="Everyone"
	Reg_Code$="???"
EndIf'

Local Cmd$
For Cmd$=EachIn AppArgs
	If Instr(Cmd$,"/fast",1)<>0 Then Debug_Fast=True
	If Instr(Cmd$,"/terminal",1)<>0 Then Test_Terminal=True
Next

'z=CountGfxModes()
'x=0
'For a=1 To z
'	If (GfxModeWidth(a)=800) And (GfxModeHeight(a)=600) And (GfxModeDepth(a)=32) Then
'		x=32
'		Exit
'	EndIf
'	If (GfxModeWidth(a)=800) And (GfxModeHeight(a)=600) And (GfxModeDepth(a)=24) Then
'		x=24
'		Exit
'	EndIf
'Next
'If x=0 Then RuntimeError "You need a graphics card which supports 800x600-24/32 bit resolution !"


IPAddress$="85.178.236.190"

Graphics C_ScreenX,C_ScreenY,0',x',C_ScreenDepth
SetClsColor 0,0,0
SetBlend ALPHABLEND
Cls

SetRenderImage(frontimage)
Cls

Font_24=LoadImageFont( "font/ComicRelief-Regular.ttf",18,SMOOTHFONT )
SetImageFont Font_24


Local HACK$="Some of your Master Blaster files have been modified !"+Chr(13)+"This could be a virus or you tried to hack them."+Chr(13)+"Try reinstalling."

If FileType("data/highscore.dat")=1 Then
	Local File:TStream=OpenFile("data/Highscore.dat")
	For Local x=0 To 9
		HSName$[x]=ReadString$(File, ReadInt(File))
		HSScore[x]=ReadInt(File)
		HSDate$[x]=ReadString$(File, ReadInt(File))
	Next
	CloseFile(file)
Else
	HSName$[0]="Guinness"
	HSName$[1]="Warsteiner"
	HSName$[2]="Diebels"
	HSName$[3]="Heineken"
	HSName$[4]="Iserlohner"
	HSName$[5]="Budweiser"
	HSName$[6]="Becks"
	HSName$[7]="Schloesser"
	HSName$[8]="Kilkenny"
	HSName$[9]="Miller"
	For Local x=0 To 9
		HSScore[x]=VERSYEAR
		HSDate$[x]=CurrentDate$()
	Next
	HS_Save()
EndIf


DrawText ("(c) "+VERSYEAR+" - Alexander Ivanof",520,560)


SetColor 177,0,0
DrawRect (0,0,C_ScreenX,26)
SetColor 255,255,70


If (REGVERSION) Then
	DrawText "Registered Version !",0,560
EndIf
If (REGVERSION=0) Then
	DrawText "Freeware Version !",0,560
EndIf


#UnregText
DefData "UNREGISTERED VERSION"
DefData "You can test this program up to 30 days."
DefData "After this time you have either to delete it or get registered !"
DefData "Registration is easy and only costs 15 euro."
DefData "For more information visit our website @ WWW.DIAMOND-PRO.COM or read the manual."
DefData "All features are only available in the full version."
DefData "!END!"


SetColor 255,255,70
DrawText "Master Blaster "+VERSYEAR+" - V"+version$,250,0
SetColor 255,255,255
image_flip(frontimage,False)

Local title:TImage = LoadImage("gfx/title_load.png")
DrawImage(title,200,260)
	
LoadAllSounds()

LoadAllGraphics()

LoadAllPlayers()

LoadDefaultInput(0)

Array_Team$[0]="Alpha"						' Initialize all arrays
Array_Team$[1]="Beta"
Array_Team$[2]="Gamma"
Array_Team$[3]="Delta"

Array_Device$[0]="Keyboard"
Array_Device$[1]="Joy 1"
Array_Device$[2]="Joy 2"
Array_Device$[3]="Joy 3"
Array_Device$[4]="Joy 4"
Array_Device$[5]="Joy 5"
Array_Device$[6]="Joy 6"
Array_Device$[7]="Joy 7"
Array_Device$[8]="Joy 8"
Array_Device$[9]="Joy 9"
Array_Device$[10]="Joy 10"
Array_Device$[11]="Joy 11"
Array_Device$[12]="Joy 12"
Array_Device$[13]="Joy 13"
Array_Device$[14]="Joy 14"
Array_Device$[15]="Joy 15"

'Array_Time$[0]="Short"
'Array_Time$[1]="Normal"
'Array_Time$[2]="Long"

Array_Game$[0]="Deathmatch"
Array_Game$[1]="Team Hard"
Array_Game$[2]="Team Easy"

Array_Level$[0]="Normal"
Array_Level$[1]="Empty"
Array_Level$[2]="Maze"


RestoreData Anim_Items
For Local x=0 To I_Ammount-1
	Anim_Items[x] = New T_ItemAnim
	ReadData Anim_Items[x].Frame				' forget about the number !
	ReadData Anim_Items[x].Frame
	ReadData Anim_Items[x].Kind
	ReadData Anim_Items[x].PUp
	ReadData Anim_Items[x].AnimTime
	ReadData Anim_Items[x].NextItem
Next

RestoreData Anim_Player
For Local x=0 To A_P_Ammount
	Anim_Player[x] = New T_PlayerAnim
	ReadData Anim_Player[x].Frame				' forget about the number !
	ReadData Anim_Player[x].Frame
	ReadData Anim_Player[x].AnimTime
	ReadData Anim_Player[x].NextAnim
Next

For Local x=0 To 20								' construct Map
	For Local y=0 To 20
		Map[x,y]=New T_Map
	Next
Next

For Local x=0 To 20								' Set all Items To AUTO
	MaxItems[x]=99
Next


TIMER=CreateTimer(C_FPS)					' TIMER <<<<<<<<<<<<<<<<<<<<

'Delay(3000+(Game_Mode*1000))
Delay(500)

Game_Mode=0


Repeat									' MAINLOOP <<<<<<<<<<<<<<<
	Mouse_Click$=""

	Net_CompCollection.Clear()
	Net_PlayerCollection.Clear()

	Menu_Main()							' MAINMENU <-

	If Mouse_Click$="QUIT" Then 
		HS_Save()
		Exit							' QUIT GAME ???
	EndIf
	
	If Net_Type=1 Then					' JOINER
		Mouse_Click$=""
		PlayAsJoiner()
	EndIf

	If Net_Type<>1 Then					' HOST
		Repeat
			Mouse_Click$=""
			Menu_Network()
			
			If (Mouse_Click$="START") And (Net_Type<>1) Then
			
				PlayAsServer()
			EndIf
		Until (Mouse_Click$="ESCAPE") Or (Net_Type=1)
	EndIf


	HS_Save()

	If Net_Type<>0 Then StopNetGame

Forever 							' MAINLOOP <<<<<<<<<<<<<<<<<<


End


'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------PlayAsServer
Function PlayAsServer()

	SetupPlayers()
	
	For Local x=0 To 10						' Setup gamedata
		For Local y=0 To 10
			Kills[x,y]=0
		Next
	Next
	Kills[0,0]=1
 	
	' Load Playergraphics
	LoadPlayerImages()

  	Local Winner
	Repeat								' GAMELOOP <<<<<<<<
		gSpecialRound=0
		If (Rand(1,100)<=SpecialProbability) And (Special_On) And SpecialGames>0 Then
			Local ok
			Repeat
				gSpecialRound=Rand(1,7)
				ok = SpecialGames
				ok = (ok & 2^(gSpecialRound-1))
			Until ok>0
		EndIf
	
	
		PLAYONEROUND()
'Action$="ESC"
		If Action$<>"ESC" Then
			SHOWWINS()
			Winner=False
			For Player=EachIn PlayerCollection	' check For winner !
				If Player.Wins>=WinsNeeded Then Winner=True
			Next
			If Winner Then 				' do we have winner ?
				SHOWWINNER()
				SHOWKILLS()
			Else
				If (Wheel_On) Then WheelOfFortune()
			EndIf
		EndIf
	Until (Action$="ESC") Or (Winner)	' GAMELOOP <<<<<<<<

	
  RemovePlayerImages()
	
	PlayerCollection.Clear() ' Destroy Players			
	Delay (100)

End Function


'-----------------------------------------------------------------------------------PlayAsJoiner
Function PlayAsJoiner()

'	SetupJoiner()

	SetStatus(C___NET)


	Repeat								' GAMELOOP <<<<<<<<
		Local OldStatus

		WaitTimer(Timer)
		
		NET_Listen()

		Select GameStatus
		
		Case C___MENU					' MAINMENU

		Case C___NET					' NETMENU
			OldStatus=GameStatus
			For Local x=0 To 10				' Clear Kills
				For Local y=0 To 10
					Kills[x,y]=0
				Next
			Next
			
			RemovePlayerImages()	
			PlayerCollection.Clear() ' Destroy Players
			
			Menu_Network()
			If (Mouse_Click$="ESCAPE") And (GameStatus<=C___NET) Then
				GameStatus=C___MENU
				StopNetGame
				Return
			EndIf
		
			SetupPlayers()
			LoadPlayerImages()

		Case C___GAME					' GAME
			If OldStatus<>GameStatus Then
				LoadPlayerImages()
				OldStatus=GameStatus
				InitRound()
				gGotMap=False
				gGotPlayer=False
				SetImageFont Font_24
				SetRenderImage(Null)
				Repeat
					NET_Listen()
					GameLoop_Joiner()
				Until (GameStatus<>C___GAME)
				GAME_CleanUp()
			EndIf


		Case C___WHEEL					' WHEEL
			If OldStatus<>GameStatus Then
				OldStatus=GameStatus
				WheelOfFortune()
			EndIf


		Case C___SHOP					' SHOP
			If (OldStatus<>GameStatus) Then
				OldStatus=GameStatus
				Shop_Joiner()
			EndIf


		Case C___WINS					' WINS
			If OldStatus<>GameStatus Then
				OldStatus=GameStatus
				ShowWins()
			EndIf


		Case C___WINNER					' WINNER
			If OldStatus<>GameStatus Then
				OldStatus=GameStatus
				ShowWinner()
			EndIf


		Case C___KILLS					' KILLS
			If OldStatus<>GameStatus Then
				OldStatus=GameStatus
				ShowKills()
			EndIf

		End Select

	Until (GameStatus<C___NET) Or (Net_Type<>1)

  RemovePlayerImages()	
	PlayerCollection.Clear() ' Destroy Players
	
End Function


'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------

Include "netgame_mock.bmx"

Include "Menu.bmx"

Include "game.bmx"

'Include "AI.bmx"

Include "reg.bmx"

'-----------------------------------------------------------------------------------------------

'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
' TODO :
' - Fist 		- 6.3
' - Ghost 		- 8.3
' - YinYang 	- 7.3
' - KickBomb 	- 8.3
' - ControlBomb - 7.9
' - Playersort 	- 24.3
' - Stop 		- 1.4
' - Pause 		- 26.4
' - Teamwin 	- 30.4
' - Transfer $	- 30.4
' - Diseases 	- 9.4
' - Infection 	- 9.4
' - Shop 		- 20.4
' - Scoring		- 2.9
' - LongDon		- 2.9
' - Battle		-
' - Mines		-
' - Ice			-
' - NukeBomb	- 2.9
' - Replay	    -
' - Credits		- 10.9
' - Wheel 		- 6.5
' - Wallbomb	- 5.5
' - Winner		- 10.7
' - Deathcries	- 26.4
' - Shrinking 	- 27.3
' - Registration- 30.8
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
