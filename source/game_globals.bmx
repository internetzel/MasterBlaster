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
Const C_ScreenDepth		=	32   	'|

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
Global Net_GotGO
Global Net_Timer
Global IPAddress$ = "127.0.0.1"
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
Global frontimage:TRenderImage = Null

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
Global blurpage:TImage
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
