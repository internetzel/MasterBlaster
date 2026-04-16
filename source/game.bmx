'-----------------------------------------------------------------------------------------------
' Master Blaster
'
' GAME
'
'-----------------------------------------------------------------------------------------------

'--- Types --------------

Type T_firework		'Generate Firework Type
	Field x#		'Firework X Position
	Field y#		'Firework Y Position
	Field xspeed#	'Firework X Speed
	Field yspeed#	'Firework Y Speed
	Field Farbe
	Field Kind
	Field Life#
	Field maxlife#
	Field Power
End Type

Type starskydata
	Field xpos
	Field ypos
	Field brightness
	Field dir
End Type

Type T_Item
	Field Anim
	Field x
	Field y
	Field AnimTimer
	Field Owner
	Field LifeForce
	Field Range
	Field xx
	Field yy
	Field Move
	Field MoveTimer
	Field MaxMoveTime
	Field Kind
	Field PUp
	Field Nr
	Field BombType
End Type

Type T_Map
	Field Ground
	Field Surface
	Field Item
	Field PUp
	Field AnimTimer
	Field Owner
End Type
	
Type T_PlayerAnim
	Field Frame
	Field AnimTime
	Field NextAnim
End Type

Type T_ItemAnim
	Field Frame
	Field Kind
	Field PUp
	Field AnimTime
	Field NextItem
End Type


Type T_Player
	Field Nr					' No.
	Field Drawn					' already drawn To screen ?
	Field Name$					' name
	Field Image					' No. of Image
	Field Wins
	
	Field Score					' Score
	
	Field x,y					' Position in PIXEL
	Field fx,fy					' Forces pushing Player
	Field tx,ty					' Movement-forces by Inputdevice
	Field xx,yy					' Sum

	Field Dies					' Counter For Death ?!?

	Field Bombs					' No. of bombs
	Field Fire					' range For detonation
	Field Speed#				' SPEED????
	Field SpeedCounter#
	Field Facing				' up-Right-down-Left = 1-2-4-8

	Field Disease				'
	Field DiseaseTimer			'
	Field BombKind				' 0=normal, 1=TimeBomb, 2=Rollerbomb
	Field BombTicks				' No. of ticks before detonation
	Field LastBomb				' No. of Item, which was last bomb And Player sits on it
	Field CanPushWalls			' Superman ?
	Field CanKickBombs			' Kickbomb ?
	Field StopTimer				' Stopped ?
	Field Coins					' No.of coins
	Field FistTimer   			' Can Fist Walls ?
	Field Mines					' No.of mines

	Field TimeBomb				' Timebomb Item

	Field Anim					' Animation
	Field AnimTimer				' Timer For anim.
	
	Field YinYang
	Field YinYangFrame
	Field YinYangAnimTimer

	Field Ghost
	Field GhostFrame

	Field ul,ur,dl,dr			' Temp
	Field c,cr,cl,cu,cd			'

	Field Team
	Field NetID

	Field InputDev				'
	Field DevCodeLeft1
	Field DevCodeLeft2
	Field DevCodeLeft3
	Field DevCodeLeft4
	Field DevCodeRight1
	Field DevCodeRight2
	Field DevCodeRight3
	Field DevCodeRight4
	Field DevCodeUp1
	Field DevCodeUp2
	Field DevCodeUp3
	Field DevCodeUp4
	Field DevCodeDown1
	Field DevCodeDown2
	Field DevCodeDown3
	Field DevCodeDown4
	Field DevCodeBomb1
	Field DevCodeBomb2
	Field DevCodeBomb3
	Field DevCodeBomb4
	Field DevCodePause1
	Field DevCodePause2
	Field DevCodePause3
	Field DevCodePause4
	Field Keys					' up-Right-down-Left-b1-b2 = 1-2-4-8-16-32
End Type


Type T_PlayerImage
	Field Name$
	Field Image:TImage
	Field DeathAnims
	Field DeathCry:TSound
	Field File$
End Type

Type pixeldata
	Field xpos#
	Field ypos#
	Field xspeed#
	Field yspeed#
	Field rgb
	Field r
	Field g
	Field b
	Field flashrgb
	Field brightness#
	Field brightnessdir#
	Field sinangle
	Field sinfreq#
	Field nr
End Type

Type swarmdata
	Field kind
	Field state
	Field counter
	Field maxbrightness#
	Field screenh
	Field screenw
End Type

Type logopixeldata
	Field xpos#
	Field ypos#
	Field rgb
End Type

Type star
	Field xpos#
	Field ypos#
	Field zpos#
End Type

Type shooting_star
	Field xpos#
	Field ypos#
	Field lifetime
	Field xspeed#
	Field yspeed#
	Field speed_angle#
End Type

Type glitterdata
	Field xpos
	Field ypos
	Field timeout
	Field speed
	Field alpha	
End Type



'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------


'---------------------------------------------------------------------------------- PLAYONEROUND
Function PLAYONEROUND()

If Shop_On Then
	'init_fire()
	If Wheel_On=False
  	Playsong("music/other/spring_jump.ogg")
	EndIf
	
	Repeat
		gTraded=False
		For Player=EachIn PlayerCollection				' SHOP !
			If Player.Coins>0 Then 
				If GameStatus<>C___SHOP Then SetStatus(C___SHOP)
				Shop_Shop()
			EndIf
		Next
	Until gTraded=False
	Playsong("")
	'destroy_fire()
EndIf
	
SetStatus(C___GAME)
	
InitRound()

If Net_Type=2 Then
	NET_Broadcast("PLAYERS")					' Host ?
EndIf

SetImageFont Font_24
SetRenderImage(Null)

RoundTime=0


ShrinkX=1
ShrinkY=1
ShrinkXX=17
ShrinkYY=0
ShrinkTimer=0
ShrinkStep=0
Darkness=0
Lightning=0
EndTime=0

Action$=""
Paused=0

Alive=MaxPlayer							' Awake all Players

FlushMouse
FlushJoy
FlushKeys

If Net_Type<>1 Then 					' GAMELOOP
	GAMELOOP_HOST()
	If Net_Type=2 Then
		'NET_Broadcast("KILLS")
		Sleep(250)
	EndIf
EndIf

GAME_CleanUp()

End Function


'-----------------------------------------------------------------------------------------------
Function GAME_CleanUp()

SetClsColor 0,0,0
For Player=EachIn PlayerCollection
	Player.Bombs=1
	Player.Fire=2
	Player.Speed=Player_StartSpeed
	Player.Facing=0
	Player.Disease=0
	Player.BombKind=0
	Player.LastBomb=0
	Player.CanPushWalls=0
	Player.CanKickBombs=0
	Player.BombTicks=BombTicks/1000*C_FPS
	Player.StopTimer=0
	Player.FistTimer=0
	Player.Mines=0
	Player.TimeBomb=0
	Player.Anim=A_P_StandDown
	Player.AnimTimer=0
	Player.YinYang=0
	Player.YinYangFrame=0
	Player.YinYangAnimTimer=0
	Player.Ghost=0
	Player.GhostFrame=0
	Player.Keys=0
	Player.tx=0
	Player.ty=0
	Player.xx=0
	Player.yy=0
	Player.fx=0
	Player.fy=0
Next

If Game_Mode=2 Then 						' Teamgame easy ?
	For Player=EachIn PlayerCollection
		If Player.Dies=0 Then
			For Local P:T_Player=EachIn PlayerCollection
				If Player.Team=P.Team Then P.Dies=0
			Next
			Exit
		EndIf
	Next
EndIf

StopAllSounds()


FlushKeys
FlushMouse
FlushJoy

If Wav[0]<>Null Then Wav[0]=Null			' unload music

End Function


'-----------------------------------------------------------------------------------------------


'------------------------------------------------------------------------------- GAMELOOP_JOINER
Function GAMELOOP_JOINER()

	HandleInput()							' get Local movement
	If (Test_terminal=False) Then

		If ((Darkness=0) Or (Lightning>0)) And (gGotPlayer) And (gGotMap) Then
		
			DrawMap()
			Local Z=(C_ScreenY * RoundTime)/MaxRoundTime
			DrawBlockRect Im_TimeRamp,750,z, 0,z, 5,600-z
			DrawBlockRect Im_TimeRamp,48,z, 0,z, 5,600-z
			DrawPlayers()
		EndIf

    If Paused=0 Then MusicTime=MusicTime + 1

	 	If musicvolume_changed
			musicvolume_changed =False
			SetChannelVolume wav_id[0],musicvolume
		EndIf

		If Paused<>0 Then
			If wav_id[0]<>Null And MusicPlays Then
				PauseChannel wav_id[0]
				PlayWav(Wav_Pause,0,0)
				MusicPlays = False
			EndIf
		ElseIf wav_id[0]<>Null And MusicPlays = False Then
			ResumeChannel(wav_id[0])
			MusicPlays = True
		EndIf
	
	  If (MusicTime=(MaxRoundTime/28)) And Pitch_on Then		' increase Musicpitch
			MusicTime=0
			MusicPitch=MusicPitch + 1
			If Wav[0]<>Null Then SetChannelRate wav_id[0], MusicPitch * (1 * WavPitch[0]) /100
		EndIf

		If Paused<>0 Then
			SetColor 0,0,0'50,50,255
			DrawText "PAUSE",400-TextWidth("PAUSE")/2,-TextHeight("PAUSE")/2
		EndIf
		
	EndIf
	Flip True'False
	WaitTimer(timer)
	
	
	Local x=0
	If Roundtime>=AlarmTime And Alarm_on Then				'Set alarm off ?
		x=RoundTime Mod 100
		If ChannelPlaying (wav_id[Wav_Alarm]) = 0 Then
			SetChannelVolume wav_id[Wav_Alarm],alarmvolume
			ResumeChannel(wav_id[Wav_Alarm])
		EndIf
		If x>50 Then x=100-x
		x=x*4
	EndIf
	
	SetClsColor x,0,0
	Cls											' Clear Screen

End Function


'--------------------------------------------------------------------------------- GAMELOOP_HOST
Function GAMELOOP_HOST()

For Player=EachIn PlayerCollection
		Player.Keys = 0
Next
	
Repeat	'****************************************************************************** MAINLOOP
	If Paused=0 Then 
		RoundTime=RoundTime + 1					' Increase Timers
		MusicTime=MusicTime + 1
		If Darkness>0 Then Darkness=Darkness-1
		If Lightning>0 Then Lightning=Lightning-1
	EndIf

	If musicvolume_changed
		musicvolume_changed =False
		SetChannelVolume wav_id[0],musicvolume
	EndIf
	
	If Paused<>0 Then
		If wav_id[0]<>Null And MusicPlays Then
			PauseChannel wav_id[0]
			PlayWav(Wav_Pause,0,0)
			MusicPlays = False
		EndIf
	ElseIf wav_id[0]<>Null And MusicPlays = False Then
		ResumeChannel(wav_id[0])
		MusicPlays = True
	EndIf
	
	
	If (MusicTime=(MaxRoundTime/28)) And Pitch_on Then		' increase Musicpitch
		MusicTime=0
		MusicPitch=MusicPitch + 1
		If Wav[0]<>Null Then SetChannelRate wav_id[0], MusicPitch * (1 * WavPitch[0]) /100
	EndIf

	If Shrinking_On Then 	
		If RoundTime = ShrinkTime Then 			' Shrinking Start ?
			ShrinkStep=17
			PlayWav(Wav_ShrinkingStart,0,0)
		EndIf
		If (ShrinkStep<>0) And (Paused=0) Then	' Shrinking ?
			If ShrinkTimer=0 Then
				ShrinkLevel()
				ShrinkTimer=10
			EndIf
			ShrinkTimer=ShrinkTimer-1
		EndIf
	EndIf


	NET_HandleNetwork(False)					' check Network
	HandleInput()
	NET_HandleNetwork(False)					' check Network

	If (Test_Terminal=False) And ((Darkness=0) Or (Lightning>0)) Then
		DrawMap()
		Local Z=(C_ScreenY * RoundTime)/MaxRoundTime
		DrawBlockRect Im_TimeRamp,750,z, 0,z, 5,600-z
		DrawBlockRect Im_TimeRamp,48,z, 0,z, 5,600-z
	EndIf


	If Paused=0 Then HandleMap()
	NET_HandleNetwork(False)					' check Network

 	If Paused=0 Then AnimatePlayers()
	NET_HandleNetwork(True)						' check Network + SYNC

	If Paused=0 Then MovePlayer()

	If (Test_terminal=False) And ((Darkness=0) Or (Lightning>0)) Then
		DrawPlayers()
		If Paused<>0 Then
			SetColor 0,0,0'50,50,255
			DrawText "PAUSE",400-TextWidth("PAUSE")/2,-TextHeight("PAUSE")/2
			If Net_Type=2 Then NET_Broadcast("TIMER")
		EndIf
	EndIf


'If MouseDown(1) Then Delay(200)

	SCREENSHOT()

	WaitTimer(Timer)
	Flip True
	
	Local x=0
	If Roundtime>=AlarmTime And Alarm_on Then				'Set alarm off ?
		x=RoundTime Mod 100
		If ChannelPlaying (wav_id[Wav_Alarm]) = 0 Then
			SetChannelVolume wav_id[Wav_Alarm],alarmvolume
			ResumeChannel(wav_id[Wav_Alarm])
		EndIf
		If x>50 Then x=100-x
		x=x*4
	EndIf

	SetClsColor x,0,0

	Cls											' Clear Screen

	NET_HandleNetwork(False)					' check Network

	If (KeyDown(KEY_ESCAPE)) And (Net_Type<>1) Then Action$="ESC"

	If (Action="ESC") And (Net_Type=2) Then SendNetMsg(99,"ESC",Net_MyNetID)

	Local Ok=True
	If Game_Mode<>0 Then						' Teamgame ???
		Local z=999
		For Player=EachIn PlayerCollection
			If Player.Dies=0 Then
				If z=999 Then
					z=Player.Team
				Else
					If z<>Player.Team Then Ok=False
				EndIf
			EndIf
		Next
	Else										' single Player game ???
		If Alive>1 Then Ok=False
	EndIf

	If Ok=False Then							' Round Over ?
		EndTime=0
	Else
		If EndTime=0 Then EndTime=150
		If EndTime=1 Then Action$="END"
		If Paused=0 Then EndTime=EndTime-1
	EndIf

	If RoundTime>=MaxRoundTime Then Action$="END"


Until (Action$="ESC") Or (Action$="END")


End Function


'----------------------------------------------------------------------------------- ShrinkLevel
Function ShrinkLevel()

	If Shrinking_On=False Then Return

	Local x=(Map[ShrinkX,ShrinkY].Ground & I_Iron)
	While (x<>0) And (ShrinkStep>5)
		If ShrinkXX>0 Then 
			ShrinkXX=ShrinkXX-1
			ShrinkX=ShrinkX + 1
			If ShrinkXX=0 Then
				ShrinkYY=ShrinkStep
				ShrinkX=ShrinkX-1
			EndIf
		EndIf
		If ShrinkYY>0 Then 
			ShrinkYY=ShrinkYY-1
			ShrinkY=ShrinkY + 1
			If ShrinkYY=0 Then
				ShrinkXX=((-1) * ShrinkStep)
				ShrinkY=ShrinkY-1
			EndIf
		EndIf
		If ShrinkXX<0 Then 
			ShrinkXX=ShrinkXX+1
			ShrinkX=ShrinkX - 1
			If ShrinkXX=0 Then
				ShrinkYY=((-1) * ShrinkStep)+1
				ShrinkX=ShrinkX+1
			EndIf			
		EndIf
		If ShrinkYY<0 Then 
			ShrinkYY=ShrinkYY+1
			ShrinkY=ShrinkY - 1
			If ShrinkYY=0 Then 
				ShrinkStep=ShrinkStep - 2
				ShrinkXX=ShrinkStep
				ShrinkY=ShrinkY+1
				ShrinkX=ShrinkX+1
			EndIf
		EndIf
		x=(Map[ShrinkX,ShrinkY].Ground & I_Iron)
	Wend
	
	Local q=Map[ShrinkX,ShrinkY].Item
	If q<>0 Then
		If ((Item[q].Kind)=I_Bomb) Or ((Item[q].Kind)=I_Bomb2) Or ((Item[q].Kind)=I_Bomb3) Then
			IgniteBomb(q)
		Else
			Item[q].LifeForce=1
			Item[q].Move=0
		EndIf
	EndIf

	PutInMap(ShrinkX,ShrinkY,I_Shrinking,0)

	PlayWav(WAV_ShrinkSound,0,ShrinkX*C_ItemX)

	If ShrinkStep=1 Then ShrinkStep=0			' Stop shrinking

	If ShrinkXX>0 Then 
		ShrinkXX=ShrinkXX-1
		ShrinkX=ShrinkX + 1
		If ShrinkXX=0 Then
			ShrinkYY=ShrinkStep
			ShrinkX=ShrinkX-1
		EndIf
	EndIf
	If ShrinkYY>0 Then 
		ShrinkYY=ShrinkYY-1
		ShrinkY=ShrinkY + 1
		If ShrinkYY=0 Then
			ShrinkXX=((-1) * ShrinkStep)
			ShrinkY=ShrinkY-1
		EndIf
	EndIf
	If ShrinkXX<0 Then 
		ShrinkXX=ShrinkXX+1
		ShrinkX=ShrinkX - 1
		If ShrinkXX=0 Then
			ShrinkYY=((-1) * ShrinkStep)+1
			ShrinkX=ShrinkX+1
		EndIf			
	EndIf
	If ShrinkYY<0 Then 
		ShrinkYY=ShrinkYY+1
		ShrinkY=ShrinkY - 1
		If ShrinkYY=0 Then 
			ShrinkStep=ShrinkStep - 2
			ShrinkXX=ShrinkStep
			ShrinkY=ShrinkY+1
			ShrinkX=ShrinkX+1
			If ShrinkStep=5 Then PlayWav(Wav_Goodbye,0,0)	' say "good bye"
		EndIf
	EndIf

End Function


'-----------------------------------------------------------------------------------------------


'------------------------------------------------------------------------------------ MovePlayer
Function MovePlayer()

	For Player = EachIn PlayerCollection
		If Player.Disease=5 Then Player.Keys=(Player.Keys | (1 Shl 4))	' Bombshit
		If Player.Disease=4 Then Player.Keys=(Player.Keys & ((1 Shl 0) | (1 Shl 1) | (1 Shl 2) | (1 Shl 3)))	' No bomb

		
		If (Player.Keys & (1 Shl 0)) Or (Player.Keys & (1 Shl 1)) Or (Player.Keys & (1 Shl 2)) Or (Player.Keys & (1 Shl 3))

			If Player.Disease=6
				Player.SpeedCounter = Player.SpeedCounter+1.0
			Else
				Player.speedcounter = Player.speedcounter + Player.Speed
			EndIf
			Local x = Floor(Player.SpeedCounter)
			
			If (Player.Keys & (1 Shl 0)) Then Player.ty = Player.ty - x
			If (Player.Keys & (1 Shl 1)) Then Player.tx = Player.tx + x
			If (Player.Keys & (1 Shl 2)) Then Player.ty = Player.ty + x
			If (Player.Keys & (1 Shl 3)) Then Player.tx = Player.tx - x
			Player.speedcounter = Player.speedcounter - x
		Else
			Player.speedcounter = 0
		EndIf
		
		
	Next

	   For Player = EachIn PlayerCollection
	
       If Player.Dies=0 Then
           Player.xx = Player.fx + Player.tx
           Player.yy = Player.fy + Player.ty
           Player.tx = 0
           Player.ty = 0
           Local heading=0

           If (Player.BombKind=3) Then
               ControlBomb()
               Heading=16
           Else



               While ((Player.xx<>0) Or (Player.yy<>0)) And (Player.Dies=0)

                   Local oldx=Player.xx                                ' remember old location
                   Local oldy=Player.yy
                   Local movement = 0

                   If (Player.xx>0) Then                     ' Right ????

                       Player.xx = Player.xx - 1

                       Heading=2
                       
                       
                       ' freie Bahn?
                       If (Probe(+17, 0)=0) And (Probe(+17, -16)=0) And (Probe(+17, +16)=0) Then
                           Player.x  = Player.x  + 1
													 movement = 1
													 
                       ElseIf (Probe(+17,+SlideValue)=0) And (Probe(+17,+17)=0) And (Probe(0,+17)=0 And oldy=0) Then        ' slide down
                           If (Player.yy=0) Then Player.y=Player.y + 1
                           Heading=4
                           movement = 2
                           
                       ElseIf (Probe(+17,-SlideValue)=0) And (Probe(0,-17)=0 And oldy=0) Then        ' slide up
                           If (Player.yy=0) Then Player.y=Player.y - 1
                           Heading=1
                           movement = 3
                           
                       Else
                           TryToDoSomething(2)
                           movement = 4
                       EndIf
                       
                   ElseIf (Player.xx<0) Then                     ' Left ????

                       Player.xx = Player.xx + 1

											 Heading=8

											
                       ' freie Bahn?
                       If (Probe(-17,0)=0) And (Probe(-17,+16)=0) And (Probe(-17,-16)=0) Then
                           Player.x  = Player.x  - 1
                           movement = 5
                       ElseIf (Probe(-17,+SlideValue)=0) And (Probe(-17,+17)=0) And (Probe(0,+17)=0 And oldy=0) Then        ' slide down
                           If (Player.yy=0) Then Player.y=Player.y + 1
                           Heading=4
                           movement = 6
                       ElseIf (Probe(-17,-SlideValue)=0) And (Probe(0,-17)=0 And oldy=0 ) Then        ' slide up
                           If (Player.yy=0) Then Player.y=Player.y - 1
                           Heading=1
                           movement = 7
                       Else
                           TryToDoSomething(4)
                           movement = 8
                       EndIf
                       
                   EndIf




                   If (Player.yy<0) Then                     ' UP ????

                       Player.yy = Player.yy + 1


                       ' freie Bahn?
                       If (Probe(0,-17)=0) And (Probe(+16,-17)=0) And (Probe(-16,-17)=0) Then
                           Player.y  = Player.y  - 1
                           Heading=1
                       ElseIf (Probe(+SlideValue,-17)=0) And (Probe(+17,-17)=0) And (Probe(+17,0)=0 And oldx=0)Then        ' slide Right
                           If (Player.xx=0) Then Player.x=Player.x + 1
                           Heading=2
                       ElseIf (Probe(-SlideValue,-17)=0) And (Probe(-17,0)=0 And oldx=0) Then        ' slide Left
                           If (Player.xx=0) Then Player.x=Player.x - 1
                           Heading=8
                       Else
                           TryToDoSomething(1)
                           If (movement<>1 And movement<>5) Then Heading=1
                       EndIf


                   ElseIf (Player.yy>0) Then                     ' DOWN ????

                       Player.yy = Player.yy - 1


                       ' freie Bahn?
                       If (Probe(0,+17)=0) And (Probe(+16,+17)=0) And (Probe(-16,+17)=0)Then
                           Player.y  = Player.y  + 1
                           Heading=4
                       ElseIf (Probe(+SlideValue,+17)=0) And (Probe(+17,+17)=0) And (Probe(+17,0)=0 And oldx=0) Then        ' slide Right
                           If (Player.xx=0) Then Player.x=Player.x + 1
                           Heading=2
                       ElseIf (Probe(-SlideValue,+17)=0) And (Probe(-17,0)=0 And oldx=0) Then        ' slide Left
                           If (Player.xx=0) Then Player.x=Player.x - 1
                           Heading=8
                       Else
                           TryToDoSomething(3)
                           If (movement<>1 And movement<>5) Then Heading=4
                       EndIf

                   EndIf

               Wend

       EndIf ' Controller?



       Player.c =            Anim_Items[Map[(Player.x+16)/C_ItemX,(Player.y+26)/C_ItemY].Surface].Kind
       Player.c =Player.c | Anim_Items[Map[(Player.x+16)/C_ItemX,(Player.y+26)/C_ItemY].Ground].Kind
       Local z=Map[ (Player.x+16)/C_ItemX, (Player.y+26-0)/C_ItemY].Item
       Local Killer=Map[ (Player.x+16)/C_ItemX, (Player.y+26-0)/C_ItemY].Owner
       If (z<>0) And (z<>Player.LastBomb) Then
           If Item[z]<>Null Then
               Player.c=Player.c | Anim_Items[Item[z].Anim].Kind
               Killer=Item[z].Owner
           EndIf
       EndIf

       If (Player.Ghost=0) Then                             ' Visible ?
           If (Player.c & Is_PUp) Then CollectItem()        ' PowerUp touched ?
           If (Player.c & Is_Flame) Then                    ' Explosion touched ?
               PlayerShouldDie(Killer)
           EndIf
           If (Player.c & (Is_Wall | Is_Wall0 | Is_Wall1 | Is_Wall2)) Then
               PlayerShouldDie(Killer)                        ' stuck in Wall ?
           EndIf
           If (Player.c & Is_Iron) Then                    ' stuck in Iron ?
               PlayerShouldDie(Player.Nr)
           EndIf
       EndIf

       If Player.Dies=0 Then                                ' Still alive ?

           If (Player.Keys & (1 Shl 4)) Then                    ' Button Pressed ?
               TryToDropBomb()
           Else
               If Player.TimeBomb<>0 Then Item[Player.TimeBomb].LifeForce=1
           EndIf
           
           If (Heading<>Player.Facing) And (Heading<>0) Then     ' Direction changed?
               Player.Facing=Heading
               Select Heading
               Case 1 Player.Anim=A_P_Up
               Case 2 Player.Anim=A_P_Right
               Case 4 Player.Anim=A_P_Down
               Case 8 Player.Anim=A_P_Left
               Case 16 Player.Anim=A_P_Controling
               End Select
               Player.AnimTimer=1'Anim_Player(Player.Anim,1)
           Else
               If (Heading=0) Then
                   Select Player.Facing
                   Case 1 Player.Anim=A_P_StandUp
                   Case 2 Player.Anim=A_P_StandRight
                   Case 4 Player.Anim=A_P_StandDown
                   Case 8 Player.Anim=A_P_StandLeft
                   Case 16 Player.Anim=A_P_StandDown
                   End Select
                   Player.Facing=0
                   Player.AnimTimer=1'Anim_Player(Player.Anim,1)
               EndIf
           EndIf

       EndIf

                                   ' Player Left LastBombs'place
       z=Map[ (Player.x+16)/C_ItemX ,(Player.y+26)/C_ItemY].Item
       If (z<>Player.LastBomb) Then Player.LastBomb=0

     EndIf ' Dead

   Next ' Next Player
End Function



Function Probe(aX , aY)

   Local vX = aX + Player.x + 16
   Local vY = aY + Player.y + 26

   Local Filter = Is_PUp | Is_Flame | Is_Ice

   If Player.Ghost<>0 Then Filter=Filter | Is_wall | Is_Bomb | Is_wall0 | Is_wall1 | Is_wall2

   Local Erg=Anim_Items[Map[(vX)/C_ItemX,(vY)/C_ItemY].Ground].Kind
   Erg=Erg | Anim_Items[Map[(vX)/C_ItemX,(vY)/C_ItemY].Surface].Kind

                           ' Any Items there ?
   Local z=Map[(vX)/C_ItemX,(vY)/C_ItemY].Item
   Local z2=Map[(Player.x+16)/C_ItemX,(Player.y+26-0)/C_ItemY].Item
   If (z<>0) And (z<>z2) Then Erg=Erg | Anim_Items[Item[z].Anim].Kind

   Filter=~Filter

   Erg=Erg & Filter
     Return Erg

End Function



'----------------------------------------------------------------------------------- ControlBomb
Function ControlBomb()

	Local q=Player.TimeBomb
	If q=0 Then Return
	If (Item[q].move<>0) Then Return

	Local xx,yy
	If (Player.Keys & (1 Shl 0)) Then yy= -1
	If (Player.Keys & (1 Shl 1)) Then xx= +1
	If (Player.Keys & (1 Shl 2)) Then yy= +1
	If (Player.Keys & (1 Shl 3)) Then xx= -1
	
	Local mx=(Item[q].x+16)/C_ItemX
	Local my=(Item[q].y+16)/C_ItemY

	If (xx<>0) And (yy<>0) Then xx=0
	If (xx<>0) Or (yy<>0) Then TryToPushBomb(mx,my,xx,yy,1)
	
End Function


'----------------------------------------------------------------------------------- CollectItem
Function CollectItem()

	Local y=Anim_Items[Map[(Player.x+16)/C_ItemX,(Player.y+26)/C_ItemY].Surface].PUp

	If y=5 Then										' ????????

		Player.Score=Player.Score + C_ScoreQuestion
		Local ok,ok2,x
		Repeat										' Shop active ?
			ok=Shop_On
			x=Rand(1,20)
			If (x<18) Then ok=True
			If (x<=8)
				ok2 = QuestionItems
				ok2 = (ok2 & 2^(x-1))
			Else
				ok2 = True
			EndIf
		Until (ok>=1 And ok2>=1)
		
		Select x
			Case 1									' Darkness
			Darkness=1000
			PlayWav(Wav_PUp_Q_Darkness,0,Player.X)

			Case 2
			Player.Disease=1						' Input Inverted
			Player.DiseaseTimer=1000
			PlayWav(Wav_PUp_Q_InputInverted,0,Player.X)
			
			Case 3
			Player.Disease=2						' Small Bomb
			Player.DiseaseTimer=1000
			PlayWav(Wav_PUp_Q_SmallBomb,0,Player.X)

			Case 4
			Player.Disease=3						' WallBomb
			Player.DiseaseTimer=1000
			PlayWav(Wav_PUp_Q_WallBomb,0,Player.X)
				
			Case 5
			Player.Disease=4						' no Bomb
			Player.DiseaseTimer=1000
			PlayWav(Wav_PUp_Q_NoBomb,0,Player.X)

			Case 6
			Player.Disease=5						' Bombshit
			Player.DiseaseTimer=1000
			Player.BombKind=0
			If Player.TimeBomb<>0 Then Item[Player.TimeBomb].LifeForce=1
			PlayWav(Wav_PUp_Q_Bombshit,0,Player.X)

			Case 7
			Player.Disease=6						' Slow down
			Player.DiseaseTimer=1000
			PlayWav(Wav_PUp_Q_SlowDown,0,Player.X)

			Case 8
			PlayWav(Wav_PUp_Stop,0,Player.X)		' personal Stop
			Player.StopTimer=200
			
			Case 9,10 y=3							' Speed
			Case 11,12 y=8							' YinYang
			Case 13 y=12							' Stop
			Case 14,15								' Fullbomb
			PlayWav(Wav_PUp_Q_FullBomb,0,Player.X)
			Player.Fire=20

			Case 16,17								' Nukebomb
			PlayWav(Wav_PUp_Q_NukeBomb,0,Player.X)
			Player.Disease=7
			Player.DiseaseTimer=1500
'			Player.BombKind=0
'			If Player.TimeBomb<>0 Then Item(Player.TimeBomb).LifeForce=1

			Case 18,19 y=14							' Coin
			Case 20    y=17							' Bag

		End Select
	EndIf


	Select y
		Case 1											' PowerUp - Bomb
			If Player.TimeBomb<>0 Then Item[Player.TimeBomb].LifeForce=1
			If Player.BombKind<>0 Then
				Player.BombKind=0
				Player.TimeBomb=0
			EndIf
			PlayWav(Wav_PUp_Bomb,0,Player.X)
			Player.Bombs = Player.Bombs + 1

		Case 2											' PowerUp - Fire
			PlayWav(Wav_PUp_Fire,0,Player.X)
			Player.Fire = Player.Fire + 1

		Case 3											' PowerUp - Speed
			If Player.Speed<Player_MaxSpeed Then
				PlayWav(Wav_PUp_Speed,0,Player.X)
				Player.Speed = Player.Speed + Player_IncSpeed
				If Player.Speed < 0 Then Player.Speed = 0
			EndIf

		Case 4											' PowerUp - KickBomb
			Player.CanKickBombs=(Player.CanKickBombs*19)+1
			PlayWav(Wav_PUp_KickBomb,0,Player.X)

		Case 6											' PowerUp - TimeBomb
			If Player.BombKind<>1 Then
				Player.BombKind=1
				Player.TimeBomb=0
			EndIf
			PlayWav(Wav_PUp_TimeBomb,0,Player.X)

		Case 7											' PowerUp - Death
			PlayerShouldDie(Player.Nr)

		Case 8											' PowerUp - YinYang
			Player.YinYang=1
			Player.YinYangAnimTimer=0
			Player.YinYangFrame=0
			PlayWav(Wav_PUp_YinYang,0,Player.X)

		Case 9											' PowerUp - Fist
			Player.FistTimer = Player.FistTimer + 200
			PlayWav(Wav_PUp_Fist,0,Player.X)

		Case 10											' PowerUp - Ghost
			If RoundTime<AlarmTime Then					' only If no Alarm
				Player.YinYang=0
				Player.YinYangAnimTimer=0
				Player.YinYanGFrame=0
				Player.Ghost=141
				Player.GhostFrame=0
				PlayWav(Wav_PUp_Ghost,0,Player.X)
			EndIf

		Case 11											' PowerUp - Controller
			If Player.TimeBomb<>0 Then Item[Player.TimeBomb].LifeForce=1
			Player.BombKind=2
			Player.TimeBomb=0
			PlayWav(Wav_PUp_ControlBomb,0,Player.X)

		Case 12											' PowerUp - Stop
			PlayWav(Wav_PUp_Stop,0,Player.X)
			For Local P:T_Player=EachIn PlayerCollection
				Local ok = True
				If P.Nr=Player.Nr Then ok=False
				If P.Dies<>0 Then ok=False
				If (Game_Mode>0) Then					' Teammode ?
					If P.Team=Player.Team Then Ok=False
				EndIf
				If Ok Then P.StopTimer=200
			Next

		Case 13											' PowerUp - Superman
			Player.CanPushWalls=(Player.CanPushWalls*20)+1
			PlayWav(Wav_PUp_Superman,0,Player.X)

		Case 14											' PowerUp - Coin
			Player.Coins=Player.Coins + 1
			PlayWav(Wav_PUp_Coin,0,Player.X)

		Case 15											' PowerUp - Ankh
			For Local P:T_Player=EachIn PlayerCollection
				If (P.Team=Player.Team) And (P.Dies=1) Then	' Ressurect
					Player.Score=Player.Score + C_ScoreAnkh
					P.Dies=0
					P.Speed=Player_StartSpeed
					P.Bombs=1
					P.Fire=2
					P.BombKind=0
					P.CanPushWalls=0
					P.CanKickBombs=0
					P.BombTicks=BombTicks/1000*C_FPS
					P.Anim=A_P_StandDown
					P.Ghost=0
					P.X=Player.X
					P.Y=Player.Y
					P.YinYang=10
					P.Disease=0
					P.DiseaseTimer=0
					Alive=Alive + 1
					PlayWav(Wav_PUp_Ankh,0,Player.X)
				EndIf
			Next

		Case 16											' PowerUp - Sword
			PlayWav(Wav_PUp_Sword,0,Player.X)

		Case 17											' PowerUp - Bag
			Player.Coins=Player.Coins + 3
			PlayWav(Wav_PUp_Bag,0,Player.X)

		Case 18											' PowerUp - Mine
			Player.Mines = Player.Mines + 3
			PlayWav(Wav_PUp_Mine,0,Player.X)

		Case 19											' PowerUp - 
			PlayWav(Wav_PUp_Stop,0,Player.X)

		Case 20											' PowerUp - 
			PlayWav(Wav_PUp_Stop,0,Player.X)

		Case 21											' PowerUp - 
			PlayWav(Wav_PUp_Stop,0,Player.X)

		Case 22											' PowerUp - 
			PlayWav(Wav_PUp_Stop,0,Player.X)

		Case 23											' PowerUp -
			PlayWav(Wav_PUp_Stop,0,Player.X)

	End Select

'	If Anim_Items(Map((Player.x+16)/C_ItemX,(Player.y+26)/C_ItemY).Surface).PUp<>7 Then
	If y<>7 Then										' Remove PowerUp
		Map[(Player.x+16)/C_ItemX,(Player.y+26)/C_ItemY].Surface=0
	EndIf
	
End Function


'------------------------------------------------------------------------------- PlayerShouldDie
Function PlayerShouldDie(Killer)

'Return

	If Player.YinYang=1 Then Player.YinYang=12

	If Player.YinYang<>0 Then Return

	Player.Dies=100
	Player.Anim=A_P_Death
	Player.AnimTimer=Anim_Player[A_P_Death].AnimTime
	Player.StopTimer=0

	If Player.Nr<>Killer Then
		Player.Score=Player.Score - C_ScoreKilled
		For Local P:T_Player = EachIn PlayerCollection
			If P.Nr=Killer Then P.Score=P.Score + C_ScoreKill
			If P.Dies=0 Then P.Score=P.Score + C_ScoreSurviver
		Next
	Else
		Player.Score=Player.Score - C_ScoreSuicide
	EndIf
	
	If Im_Player[Player.Image].DeathCry<>Null Then PlaySound(Im_Player[Player.Image].DeathCry)

	Kills[Player.Nr,Killer]=Kills[Player.Nr,Killer] + 1

End Function


'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------


'------------------------------------------------------------------------------ CheckPlayerColli
Function CheckPlayerColli(Filter)

If Player.Ghost<>0 Then Filter=Filter | Is_wall | Is_Bomb | Is_wall0 | Is_wall1 | Is_wall2

	Player.dl=0
	Player.dr=0
	Player.ul=0
	Player.ur=0
	Player.cl=0
	Player.cr=0
	Player.cu=0
	Player.cd=0
	
	Player.dl=Player.dl | Anim_Items[Map[(Player.x+00)/C_ItemX,(Player.y+26+16)/C_ItemY].Ground].Kind
	Player.dr=Player.dr | Anim_Items[Map[(Player.x+32)/C_ItemX,(Player.y+26+16)/C_ItemY].Ground].Kind
	Player.ul=Player.ul | Anim_Items[Map[(Player.x+00)/C_ItemX,(Player.y+26-16)/C_ItemY].Ground].Kind
	Player.ur=Player.ur | Anim_Items[Map[(Player.x+32)/C_ItemX,(Player.y+26-16)/C_ItemY].Ground].Kind

	Player.dl=Player.dl | Anim_Items[Map[(Player.x+00)/C_ItemX,(Player.y+26+16)/C_ItemY].Surface].Kind
	Player.dr=Player.dr | Anim_Items[Map[(Player.x+32)/C_ItemX,(Player.y+26+16)/C_ItemY].Surface].Kind
	Player.ul=Player.ul | Anim_Items[Map[(Player.x+00)/C_ItemX,(Player.y+26-16)/C_ItemY].Surface].Kind
	Player.ur=Player.ur | Anim_Items[Map[(Player.x+32)/C_ItemX,(Player.y+26-16)/C_ItemY].Surface].Kind



	Player.cr=Player.cr | Anim_Items[Map[(Player.x+32)/C_ItemX,(Player.y+26-0)/C_ItemY].Ground].Kind
	Player.cl=Player.cl | Anim_Items[Map[(Player.x+00)/C_ItemX,(Player.y+26-0)/C_ItemY].Ground].Kind
	Player.cd=Player.cd | Anim_Items[Map[(Player.x+16+0)/C_ItemX,(Player.y+26+16)/C_ItemY].Ground].Kind
	Player.cu=Player.cu | Anim_Items[Map[(Player.x+16+0)/C_ItemX,(Player.y+26-16)/C_ItemY].Ground].Kind

	Player.cr=Player.cr | Anim_Items[Map[(Player.x+32)/C_ItemX,(Player.y+26-0)/C_ItemY].Surface].Kind
	Player.cl=Player.cl | Anim_Items[Map[(Player.x+00)/C_ItemX,(Player.y+26-0)/C_ItemY].Surface].Kind
	Player.cd=Player.cd | Anim_Items[Map[(Player.x+16+0)/C_ItemX,(Player.y+26+16)/C_ItemY].Surface].Kind
	Player.cu=Player.cu | Anim_Items[Map[(Player.x+16+0)/C_ItemX,(Player.y+26-16)/C_ItemY].Surface].Kind


							' Any Items there ?
	Local z=Map[(Player.x+32)/C_ItemX,(Player.y+26-0)/C_ItemY].Item
	Local z2=Map[(Player.x+16)/C_ItemX,(Player.y+26-0)/C_ItemY].Item
	If (z<>0) And (z<>z2) Then Player.cr=Player.cr | Anim_Items[Item[z].Anim].Kind
'	If (z<>0) And (z<>Player.LastBomb) Then Player.cr=Player.cr | Anim_Items[Item(z).Anim].Kind
	z=Map[(Player.x+00)/C_ItemX,(Player.y+26-0)/C_ItemY].Item
	If (z<>0) And (z<>z2) Then Player.cl=Player.cl | Anim_Items[Item[z].Anim].Kind
'	If (z<>0) And (z<>Player.LastBomb) Then Player.cl=Player.cl | Anim_Items[Item(z).Anim].Kind
	z=Map[(Player.x+16)/C_ItemX,(Player.y+26+16)/C_ItemY].Item
	If (z<>0) And (z<>z2) Then Player.cd=Player.cd | Anim_Items[Item[z].Anim].Kind
'	If (z<>0) And (z<>Player.LastBomb) Then Player.cd=Player.cd | Anim_Items[Item(z).Anim].Kind
	z=Map[(Player.x+16)/C_ItemX,(Player.y+26-16)/C_ItemY].Item
	If (z<>0) And (z<>z2) Then Player.cu=Player.cu | Anim_Items[Item[z].Anim].Kind
'	If (z<>0) And (z<>Player.LastBomb) Then Player.cu=Player.cu | Anim_Items[Item(z).Anim].Kind


	Filter=~Filter

	Player.cr=Player.cr & Filter
	Player.cl=Player.cl & Filter
	Player.cu=Player.cu & Filter
	Player.cd=Player.cd & Filter

	Player.ul=Player.ul & Filter
	Player.ur=Player.ur & Filter
	Player.dl=Player.dl & Filter
	Player.dr=Player.dr & Filter

End Function


'---------------------------------------------------------------------------- TryToPushSomething
' Tries To Push,Kick,Fist etc. something in the given direction
Function TryToDoSomething(Heading)

	If (Player.Ghost<>0) Then Return					' Invisible ?

	Local x,y,xx,yy
	If Heading=1 Then
		x=(Player.x+16+00+0) / C_ItemX
		y=(Player.y+26-16-1) / C_ItemY
		xx=0
		yy=-1
	EndIf
	If Heading=2 Then
		x=(Player.x+16+16+1) / C_ItemX
		y=(Player.y+26-00-0) / C_ItemY
		xx=1
		yy=0
	EndIf
	If Heading=3 Then
		x=(Player.x+16+00+0) / C_ItemX
		y=(Player.y+26+16+1) / C_ItemY
		xx=0
		yy=1
	EndIf
	If Heading=4 Then
		x=(Player.x+16-16-1) / C_ItemX
		y=(Player.y+26+00+0) / C_ItemY
		xx=-1
		yy=0
	EndIf

	Local q=     Anim_Items[Map[x,y].Ground].Kind
	q=q | Anim_Items[Map[x,y].Surface].Kind
	Local w=GetMap(x,y,0)
	
	If (q & Is_Wall) Then						' Wall hit !
		If Player.FistTimer>0 Then 				' Can Player fist it ?
			PutInMap(x, y, I_Wall_Burns,0)
			Map[x,y].PUp=Map[x,y].PUp+100		' reveal PUp
			PlayWav(Wav_HittingWall,0,x)
		Else
			TryToPushWall( x,y,xx,yy, Player.Nr)
		EndIf
	EndIf

	If (Player.FistTimer>0) Then
		If (q & Is_Wall0) Then 
			PutInMap(x, y,  I_CrumbleWall1,0) 	' Wall0 hit !
			PlayWav(Wav_HittingWall,0,x)
		EndIf
		If (q & Is_Wall1) Then
			PutInMap(x, y,  I_CrumbleWall2,0)  	' Wall1 hit !
			Map[x,y].PUp=Map[x,y].PUp+100		' reveal PUp
			PlayWav(Wav_HittingWall,0,x)
		EndIf
		If (q & Is_Wall2) Then
			PutInMap(x, y,  I_Wall_Crumbles,0) 	' Wall2 hit !
			PlayWav(Wav_HittingWall,0,x)
		EndIf
	EndIf

	If (Player.CanKickBombs>0) Then
		If (w & Is_Bomb) Then					' Bomb hit !
			If TryToPushBomb(x,y,xx,yy,Player.CanKickBombs)=1 Then
				PlayWav(Wav_Kickbomb,0,x)
			EndIf
		EndIf
	EndIf
	
	
End Function


'--------------------------------------------------------------------------------- TryToPushBomb
Function TryToPushBomb(mx,my,xx,yy,amount)
	Local q
	If Map[mx,my].Item<>0 Then 				' Bombitem found !
		q=Map[mx,my].Item
	Else
		Return 0
	EndIf

	If (Item[q].move<>0) Then Return 0		' still moving ? Then forget it


	Local w=GetMap2(mx+xx,my+yy,Is_Ice)			' what's next to me ?
	If (w & Is_Flame) Then				' Fire  Then explode Right now
		IgniteBomb(q)
		Return 0
	EndIf

	If w<>0 Then Return 0					' no space ? Forget it !

											' Controllerbomb move always ONE Field
	If (Item[q].BombType=2) Or (Item[q].BombType=12) Or (Item[q].BombType=22) Then amount=1

	If (Map[mx+xx,my+yy].Item=0) Then

		If Item[q].Bombtype<10 Then
			If xx>0 Then Item[q].Anim=I_BombRight
			If xx<0 Then Item[q].Anim=I_BombLeft
			If yy>0 Then Item[q].Anim=I_BombDown
			If yy<0 Then Item[q].Anim=I_BombUp
		ElseIf Item[q].Bombtype<20
			If xx>0 Then Item[q].Anim=I_Bomb2Right
			If xx<0 Then Item[q].Anim=I_Bomb2Left
			If yy>0 Then Item[q].Anim=I_Bomb2Down
			If yy<0 Then Item[q].Anim=I_Bomb2Up
		Else
			If xx>0 Then Item[q].Anim=I_Bomb3Right
			If xx<0 Then Item[q].Anim=I_Bomb3Left
			If yy>0 Then Item[q].Anim=I_Bomb3Down
			If yy<0 Then Item[q].Anim=I_Bomb3Up
		EndIf


		Item[q].xx=xx*2
		Item[q].yy=yy*2

		Item[q].Move=16 * amount
		Item[q].MoveTimer=1        			' MoveTimer

											' Controllerbomb move SLOW
		If (Item[q].BombType=2) Or (Item[q].BombType=12) Or (Item[q].BombType=22) Then
			Item[q].MoveTimer=2
'			For P:T_Player=EachIn PlayerCollection	' find owner
'				If Item(q).Owner=P.Nr Then
			If Player.Speed>CBombSpeed Then Item[q].MoveTimer=1
'					Exit
'				EndIf
'			Next
		EndIf

		Item[q].MaxMoveTime=Item[q].MoveTimer
		
		Return 1
	EndIf
End Function


'--------------------------------------------------------------------------------- TryToPushWall
Function TryToPushWall(mx,my,xx,yy,owner)

	If Player.CanPushWalls=0 Then Return
	
	If ((Anim_Items[Map[mx+xx,my+yy].Ground].Kind & (~Is_Ice))=0) And (Anim_Items[Map[mx+xx,my+yy].Surface].Kind=0) Then
		If (Map[mx+xx,my+yy].Item=0) Then
			Local q = BuildItem(mx, my, I_Wall, Player.Nr)
			Item[q].LifeForce=6.6*Player.CanPushWalls	' LifeForce
			Item[q].Move=6.6*Player.CanPushWalls
			Item[q].xx=xx*5
			Item[q].yy=yy*5
			Item[q].MoveTimer=1             			' MoveTimer
			Item[q].MaxMoveTime=Item[q].MoveTimer
			Item[q].Kind=I_Wall
			Item[q].PUp=Map[mx,my].PUp
			Item[q].Owner=Owner

			Map[mx,my].Surface=0
			Map[mx,my].AnimTimer=0
			Map[mx,my].PUp = 0

		EndIf
	EndIf
End Function


'--------------------------------------------------------------------------------------- DrawMap
Function DrawMap()
		
		
	For Local y=0 To Levely
		For Local x=0 To LevelX

											' Ground
			DrawBlock Im_Items,C_OffX + (x*C_ItemX),(y*C_ItemY),Anim_Items[Map[x,y].Ground].Frame

			If Map[x,y].PUp>100 Then 
				DrawImage Im_Items,C_OffX + (x*C_ItemX),(y*C_ItemY),Anim_Items[Map[x,y].PUp - 100 ].Frame
			EndIf

											' Surface
			If Map[x,y].Surface<>0 Then
				DrawImage Im_Items,C_OffX + (x*C_ItemX),(y*C_ItemY),Anim_Items[Map[x,y].Surface].Frame
			EndIf

		Next
	Next

	For Local Thing:T_Item = EachIn ItemCollection
		If Thing<>Null Then					' in use ?
			DrawImage Im_Items,C_OffX + Thing.x, Thing.y, Anim_Items[Thing.Anim].Frame
		EndIf
	Next

End Function



'------------------------------------------------------------------------------------- HandleMap
Function HandleMap()

	For Local y=0 To Levely
		For Local x=0 To LevelX

			If Map[x,y].Surface<>0 Then							' Surface
				If Map[x,y].AnimTimer>0 Then 					' Animated ?
					If Map[x,y].AnimTimer=1 Then				' Yes - New Frame ?
						If Anim_Items[Map[x,y].Surface].nextItem=0 Then 
							Local PUp=Map[x,y].PUp					' Reveals a PowerUP ???
							If (PUp<>0) And (PUp<>100) Then		' yes !
								If PUp>100 Then PUp=PUp-100
								PutInMap(x,y,PUp,0)

								If PUp=I_PUpStop Then PlayWav(Wav_Danger,0,0)

								Map[x,y].PUp=0
							Else				' No...
								Map[x,y].Surface=Anim_Items[Map[x,y].Surface].NextItem	' Set Frame
								Map[x,y].AnimTimer=Anim_Items[Map[x,y].Surface].AnimTime	' Set Timer
							EndIf
						Else					' Next Frame
							Map[x,y].Surface=Anim_Items[Map[x,y].Surface].nextItem		' Set Frame
							Map[x,y].AnimTimer=Anim_Items[Map[x,y].Surface].AnimTime	' Set Timer
						EndIf
					Else					' Yes - no New frame !
						Map[x,y].AnimTimer=Map[x,y].AnimTimer-1
					EndIf
				EndIf
			EndIf
		Next

'		HandleNetInput(False)

	Next


'	For z=1 To C_MaxItems							' Items
	For Local Thing:T_Item=EachIn ItemCollection

'	  If Thing<>Null Then 01.10.
		Local q=0
		If (Thing.AnimTimer=0) And (Thing.Move=0) And (Thing.Lifeforce=0) Then
			If Map[Thing.x/C_ItemX,Thing.y/C_ItemY].Item<>Thing.Nr Then q=1
		EndIf
		If q=1 Then
			ItemCollection.Remove(Thing,False,False)
		Else
'		If Item(z).Anim<>0 Then						' in use ?
			If Thing.AnimTimer>0 Then				' Animated ?
				If Thing.AnimTimer=1 Then 			' animated - New Frame ?	
					If Anim_Items[Thing.Anim].NextItem=0 Then	' Item must be removed
						Thing.Anim=0
						Map[Thing.x/C_ItemX,Thing.y/C_ItemY].Item=0
					Else
						Thing.Anim=Anim_Items[Thing.Anim].NextItem		' Set Frame
						Thing.AnimTimer=Anim_Items[Thing.Anim].AnimTime	' Set Timer
					EndIf
				Else								' animated - no New frame !
					Thing.AnimTimer=Thing.AnimTimer-1
				EndIf
			EndIf



			If Thing.move<>0 Then							' Mover Set ?

				If Thing.MoveTimer>1 Then					' wait For movetimer
					Thing.MoveTimer=Thing.MoveTimer - 1
				Else
					If Thing.MoveTimer=1 Then 				' Let's move...
						Thing.Move=Thing.Move - 1
						Local x=Thing.x
						Local y=Thing.y
						Select Thing.Kind					' Move what ?

						Case I_Bomb,I_Bomb2,I_Bomb3				' BOMB - MOVES
							If Map[(x+16)/C_ItemX,(y+16)/C_ItemY].Item=Thing.Nr Then
								Map[(x+16)/C_ItemX,(y+16)/C_ItemY].Item=0
							EndIf
							Thing.x=Thing.x + Thing.xx
							If Thing.x<0 Then Thing.x=0
							Thing.y=Thing.y + Thing.yy
							If Thing.y<0 Then Thing.y=0
							Thing.MoveTimer=Thing.MaxMoveTime	' Restart Mover
							Local xx,yy
							If Thing.xx>0 Then xx=16
							If Thing.xx<0 Then xx=-16
							If Thing.yy>0 Then yy=16
							If Thing.yy<0 Then yy=-16
							q=GetMap((Thing.x+16+xx)/C_ItemX,(Thing.y+16+yy)/C_ItemY, 0) & (~Is_Ice)
							If (q)<>0 Then
								If q & Is_Flame Then
									Thing.Anim=I_Wall_Burns
									q=q-1
								EndIf
								PlayWav(Wav_RollingBombBlocked,0,Thing.x)
								Thing.Move=0
'								Thing.LifeForce=1
								Thing.x=x
								Thing.y=y
							Else
								If ((Thing.x+16)/C_ItemX <> (X+16)/C_ItemX) Or ((Thing.y+16)/C_ItemY <> (Y+16)/C_ItemY) Then
									PlayWav(Wav_RollingBomb,0,Thing.x)
								EndIf
							EndIf
							Map[(Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY].Item=Thing.Nr
							If Thing.Move=0 Then					' Round x/y To fit in map
								Thing.x=(Thing.x+16)/C_ItemX
								Thing.y=(Thing.y+16)/C_ItemY
								Thing.x=Thing.x*C_ItemX
								Thing.y=Thing.y*C_ItemY
								If Thing.Bombtype>=20 Then
									Thing.Anim=I_Bomb3
								ElseIf Thing.Bombtype>=10 Then
									Thing.Anim=I_Bomb2
								Else
									Thing.Anim=I_Bomb
								EndIf
							EndIf

	
						Case I_Wall     					' WALL - MOVES
							If Map[(x+16)/C_ItemX,(y+16)/C_ItemY].Item=Thing.Nr Then
								Map[(x+16)/C_ItemX,(y+16)/C_ItemY].Item=0
							EndIf
							Thing.x=Thing.x + Thing.xx
							If Thing.x<0 Then Thing.x=0
							Thing.y=Thing.y + Thing.yy
							If Thing.y<0 Then Thing.y=0
							Thing.MoveTimer=Thing.MaxMoveTime	' Restart Mover
							Local xx,yy
							If Thing.xx>0 Then xx=16
							If Thing.xx<0 Then xx=-16
							If Thing.yy>0 Then yy=16
							If Thing.yy<0 Then yy=-16
							q=GetMap((Thing.x+16+xx)/C_ItemX,(Thing.y+16+yy)/C_ItemY, 0) & (~Is_Ice)
							If (q)<>0 Then
								If q & Is_Flame Then
									Thing.Anim=I_Wall_Burns
									q=q-1
								EndIf
								Thing.Move=0
								Thing.LifeForce=1
								Thing.x=x
								Thing.y=y
							Else
								If ((Thing.x+16)/C_ItemX <> (X+16)/C_ItemX) Or ((Thing.y+16)/C_ItemY <> (Y+16)/C_ItemY) Then
									PlayWav(Wav_SlidingWall,0,Thing.x)
								EndIf
							EndIf
							Map[(Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY].Item=Thing.Nr
	
	
	'						If ((Item(z,1)+16)/C_ItemX<>(x+16)/C_ItemX) Or ((Item(z,2)+16)/C_ItemY<>(y+16)/C_ItemY) Then
	'							PutInMap((Item(z,1)+16)/C_ItemX, (Item(z,2)+16)/C_ItemY, I_Explosion)
	'						EndIf
	
	
						
	
						Case I_Explosion					' EXPLOSION - SPREADS

							If Map[(x+16)/C_ItemX,(y+16)/C_ItemY].Item=Thing.Nr Then
								Map[(x+16)/C_ItemX,(y+16)/C_ItemY].Item=0
							EndIf

' DEBUG*********************
							If Thing.BombType=99 Then 
							If Thing.yy<>0 Then
								If (Thing.y Mod C_ItemY)=0 Then
									Local q = BuildItem((Thing.x+16)/C_ItemX,(Thing.y+16)/C_ItemY,I_RootExplosion,Thing.Owner)
									Item[q].LifeForce=1 * C_ItemX / gBoomSpeed2
									Item[q].Move=1 * C_ItemX / gBoomSpeed2
									Item[q].xx=gBoomSpeed
									Item[q].yy=0
									Item[q].MoveTimer=1
									Item[q].MaxMoveTime=Item[q].MoveTimer
									Item[q].Kind=I_Explosion
'									Item(q).BombType=99
									q = BuildItem((Thing.x+16)/C_ItemX,(Thing.y+16)/C_ItemY,I_RootExplosion,Thing.Owner)
									Item[q].LifeForce=1 * C_ItemX / gBoomSpeed2
									Item[q].Move=1 * C_ItemX / gBoomSpeed2
									Item[q].xx=-gBoomSpeed
									Item[q].yy=0
									Item[q].MoveTimer=1
									Item[q].MaxMoveTime=Item[q].MoveTimer
									Item[q].Kind=I_Explosion
'									Item(q).BombType=99
								EndIf
							EndIf
							If Thing.xx<>0 Then
								If (Thing.x Mod C_ItemX)=0 Then
									q = BuildItem((Thing.x+16)/C_ItemX,(Thing.y+16)/C_ItemY,I_RootExplosion,Thing.Owner)
									Item[q].LifeForce=1 * C_ItemX / gBoomSpeed2
									Item[q].Move=1 * C_ItemX / gBoomSpeed2
									Item[q].xx=0
									Item[q].yy=gBoomSpeed
									Item[q].MoveTimer=1
									Item[q].MaxMoveTime=Item[q].MoveTimer
									Item[q].Kind=I_Explosion
'									Item(q).BombType=99
									q = BuildItem((Thing.x+16)/C_ItemX,(Thing.y+16)/C_ItemY,I_RootExplosion,Thing.Owner)
									Item[q].LifeForce=1 * C_ItemX / gBoomSpeed2
									Item[q].Move=1 * C_ItemX / gBoomSpeed2
									Item[q].xx=0
									Item[q].yy=-gBoomSpeed
									Item[q].MoveTimer=1
									Item[q].MaxMoveTime=Item[q].MoveTimer
									Item[q].Kind=I_Explosion
'									Item(q).BombType=99
								EndIf
							EndIf
							EndIf

							Thing.x=Thing.x + Thing.xx
							If Thing.x<0 Then Thing.x=0
							Thing.y=Thing.y + Thing.yy
							If Thing.y<0 Then Thing.y=0
							Thing.MoveTimer=Thing.MaxMoveTime	' Restart Mover
							q=GetMap((Thing.x+16)/C_ItemX,(Thing.y+16)/C_ItemY, Is_PUp | Is_Flame) & (~Is_Ice)



							If (q)<>0 Then
								If (q & Is_Wall) Then		' Wall hit !
									PutInMap((Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY, I_Wall_Burns,0)
									Local PUp=Map[(Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY].PUp
									If PUp<>0 Then PUp=PUp+100
									Map[(Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY].PUp=PUp
								EndIf
	
								If (q & Is_Wall0) Then	' Crumblewall0 hit !
									PutInMap((Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY, I_CrumbleWall1,0)
								EndIf
	
								If (q & Is_Wall1) Then	' Crumblewall1 hit !
									PutInMap((Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY, I_CrumbleWall2,0)
									Map[(Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY].PUp=Map[(Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY].PUp+100
								EndIf
	
								If (q & Is_Wall2) Then	' Crumblewall2 hit !
									PutInMap((Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY, I_Wall_Crumbles,0)
								EndIf
	
								If (q & Is_Bomb) Then 	' Bomb hit !
									IgniteBomb(Map[(Thing.x+16)/C_ItemX,(Thing.y+16)/C_ItemY].Item)
								EndIf

								Thing.Move=0
								Thing.LifeForce=1
								Thing.x=x
								Thing.y=y
							EndIf
'							Map[(Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY].Item=z TODO: this can't do anything as z is undefined here; all other lines referring to z have been commented out, so this seems to have been an oversight!
							If ((Thing.x+16)/C_ItemX<>(x+16)/C_ItemX) Or ((Thing.y+16)/C_ItemY<>(y+16)/C_ItemY) Then
								PutInMap((Thing.x+16)/C_ItemX, (Thing.y+16)/C_ItemY, I_Explosion, Thing.Owner)
							EndIf
						End Select
					EndIf
				EndIf
			EndIf



			If Thing.LifeForce>1 Then 				' LifeForce set ?
				Thing.Lifeforce=Thing.LifeForce - 1
			Else
				If (Thing.LifeForce=1) And (Thing.MoveTimer=Thing.MaxMoveTime) Then	' LifeForce runs out
 					Local x=Thing.x
					Local y=Thing.y
					Select Thing.Kind					' of what ?

					Case I_Bomb,I_Bomb2,I_Bomb3					' BOMB - EXPLODES
						IgniteBomb(Thing.Nr)

					Case I_Explosion					' EXPLOSION - DIES
						Thing.Anim=0					' remove Flame
						Map[(x+16)/C_ItemX,(y+16)/C_ItemY].Item=0
						ItemCollection.Remove(Thing,False,False)

					Case I_Wall							' WALL - STOPS
						PutInMap((x+16)/C_ItemX, (y+16)/C_ItemY, Thing.Anim, Thing.Owner)
						Map[(x+16)/C_ItemX, (y+16)/C_ItemY].PUp = Thing.PUp
						Thing.Anim=0					' remove Wall
						Map[(x+16)/C_ItemX,(y+16)/C_ItemY].Item=0
						ItemCollection.Remove(Thing,False,False)

					End Select
				EndIf
			EndIf

'			If Thing.Anim=0 Then Delete Thing
		EndIf
	Next

End Function


'-------------------------------------------------------------------------------------- SHOWWINS
Function ShowWins()

	SetStatus(C___WINS)
 	create_blurballs()
  Local Font1:TImageFont=LoadImageFont( "font/ComicRelief-Regular.ttf",25,SMOOTHFONT )
  Local Font2:TImageFont=LoadImageFont( "font/ComicRelief-Regular.ttf",11,SMOOTHFONT )
  Local state = 0
  Local time = MilliSecs()
	fadealpha("init")
	
	'Glitter Cups
	SetClsColor 0,0,0
	Cls
	Local z=558 / MaxPlayer
	Local y=70
	For Player=EachIn PlayerCollection
		For Local x=1 To Player.Wins
			Local xx=75+(x*65)	
			SetColor 255,255,255
			DrawImage Im_Other,xx,y,12
			SetColor 0,0,0
			DrawRect xx-8,y-12,16,18
			GlitterInit(50,xx-30,xx+30,y-30,y+30)
		Next
		y=y + z
	Next

	'is there a winner?
	Local Winner=False
	For Player=EachIn PlayerCollection
		If Player.Dies=0 Then Winner=Winner+1
	Next
	If Winner=MaxPlayer Then Winner=False	
	
	'a little Joke
	Local Joke
	If Net_Type = 0 And Winner=False And Rand(1,100)=50
		Joke = True
		Local JokePlayer=Rand(1,MaxPlayer)
		Local i=1
		For Player=EachIn PlayerCollection
			If i=JokePlayer Then
				Player.Dies=0
			EndIf
			i=i+1
		Next
	EndIf	
		
	'PixelSwarm missing cups
	Cls
	z=558 / MaxPlayer
	y=70
	For Player=EachIn PlayerCollection
		Local k=1
		If Player.Dies=0 Then k=2
		For Local x=Player.Wins+k To WinsNeeded
			DrawImage Im_Other,75+(x*65),y,14
		Next
		y=y + z
	Next
	PixelSwarmInit(0,0,0,0,0,2,1,800,600,2)
	
	'PixelSwarm winning cup
	Cls
	z=558 / MaxPlayer
	y=70
	For Player=EachIn PlayerCollection
		If Player.Dies=0 Then
			DrawImage Im_Other,75+((Player.Wins+1)*65),y,14
		EndIf
		y=y + z
	Next
	PixelSwarmInit(1,0,0,0,0,2,1,800,600,2)
	If Joke Then PixelSwarmInit(2,0,0,0,0,2,1,800,600,0)

	DebugLog( "ShowWins entering repeat loop" )
	
	Local fadeDone
  Repeat
  	NET_Listen()
  	Cls	
		Local fadeAction$ = ""
		Select state
			Case 0
			fadeAction$ = "lighten"
			If fadeDone			
				PlayWav(WAV_Fanfare,0,0)
				fadeDone = False
				state = 10
			EndIf			
			Case 10			
			If (ChannelPlaying(wav_id[WAV_Fanfare]) = 0)
				If Winner Or Joke Then
					PlayWav(WAV_GotCup,0,0)
					
					PixelSwarmSetState(1,"explode")
					z=558 / MaxPlayer
					y=70
					For Player=EachIn PlayerCollection
						If Player.Dies=0 Then							
							If Winner Then Player.Score=Player.Score+C_ScoreWin 							
							Player.Wins=Player.Wins + 1
							Local xx=75+(Player.Wins*65)
							DrawImage Im_Other,xx,y,12
							SetColor 0,0,0
							DrawRect xx-8,y-12,16,18
							GlitterInit(50,xx-30,xx+30,y-30,y+30)
						EndIf
						y=y+z
					Next	
				Else
					PlayWav(WAV_DrawnGame,0,0)	
				EndIf
				state = 20
			EndIf
			
			Case 20
			For Player=EachIn PlayerCollection
				If Net_Type <> 1
					Player.Keys=GetDevice("")
			  	If Player.Keys & (1 Shl 4)
						If Joke
					  	state = 21
					  	time = MilliSecs()
							PlayWav(Wav_PUp_Q_InputInverted,0,0)		
						Else	
							state = 30
							fadealpha("init")
							SetStatus(C___BEGINGAME)
						EndIf			
					EndIf
				ElseIf GameStatus<>C___WINS
					state = 30
					fadealpha("init")
				EndIf
			Next

			Case 21
			If (time + 4000  < MilliSecs())
				state = 23
				time=MilliSecs()			
			EndIf

			Case 23
			z=558 / MaxPlayer
			y=70
			For Player=EachIn PlayerCollection
				If Player.Dies=0 Then							
					Player.Dies=1 							
					Player.Wins=Player.Wins-1
					PixelSwarmSetState(2,"activate2")
					PlayWav(WAV_DrawnGame,0,0)
					Local xx=75+((Player.Wins+1)*65)
					GlitterDestroy(xx-30,xx+30,y-30,y+30)
				EndIf
				y=y+z
			Next
			
			If (time + 2000  < MilliSecs()) 	
				state = 30
				fadealpha("init")	
			EndIf
												
			Case 30
			fadeAction$ = "darken"	
			If fadeDone
				fadeDone = False
				state = 500	
			EndIf
				
		End Select
		
		draw_blurballs()
		SetImageFont Font1
		SetColor 255,255,255
		DrawText "Standings",400-TextWidth("Standings")/2,5
		SetImageFont Font2
		
		z=558 / MaxPlayer
		y=70
		For Player=EachIn PlayerCollection
			DrawImage Im_Player[Player.Image].Image,48,y-10,0
			DrawText Player.Name$,48-TextWidth(Player.Name$)/2,y+12
			For Local x=1 To Player.Wins
				DrawImage Im_Other,75+(x*65),y,12
			Next
			y=y + z
		Next
		glitterupdate()
		PixelSwarmUpdate()
		If state = 21
			SetImageFont Font1
			SetColor 0,0,0
			DrawRect 150,275,500,50
			SetColor 255,255,255
			DrawRectFrame 150,275,500,50
			DrawText "Hey guys, it was only a joke, so cool down!!!",400-TextWidth("Hey guys, it was only a joke, so cool down!!!")/2,300-TextHeight("Hey guys, it was only a joke, so cool down!!!")/2
		EndIf
		
		If fadeAction$<>"" Then
			fadeDone = fadealpha(fadeAction$)
		EndIf
		
		WaitTimer(Timer)
  	Flip
  	
  	
  Until state > 400
 	
  destroy_blurballs()
  GlitterDestroy()
  PixelSwarmSetState(0,"destroyall")
  
  Font1 = Null
  Font2 = Null
	
  SetClsColor 0,0,0
  Cls
  Flip 0
	Cls
	
	fadealpha("init")
End Function


'------------------------------------------------------------------------------------- SHOWKILLS
Function ShowKills()

	SetStatus(C___KILLS)

  FlushMouse
  create_blurballs(1)
		
	Local Font1:TImageFont=LoadImageFont( "font/ComicRelief-Regular.ttf",25,SMOOTHFONT )
	Local Font2:TImageFont=LoadImageFont( "font/ComicRelief-Regular.ttf",11,SMOOTHFONT )
	
	SetColor 255,255,255
	Local state = 0	
	fadealpha("init")
	
	Repeat
		Cls
		draw_blurballs()
		SetImageFont Font1
		DrawText "Killboard",400-TextWidth("Killboard")/2,5
		For Local x=1 To MaxPlayer
			For Local y=1 To MaxPlayer
			DrawText Kills[x,y],77+(x*75)-TextWidth(Kills[x,y])/2,87+(y*52)
			Next
		Next
		
	  SetImageFont Font2
		DrawText "Victim",40+40,80
		DrawText "Killer",40,80+30
	
		Local y=150
		For Player=EachIn PlayerCollection
			DrawImage Im_Player[Player.Image].Image,100,y,0
			DrawText Player.Name$,50-TextWidth(Player.Name$)/2,y
			DrawText Player.Score,50-TextWidth(Player.Score)/2,y+15
			y=y + 52
		Next
	
		Local x=70
		For Player=EachIn PlayerCollection
			DrawImage Im_Player[Player.Image].Image,80+x,100,0
			DrawText Player.Name$,x+80-TextWidth(Player.Name$)/2,65
			x=x+75
		Next
		
		Select state
		Case 0
			If fadealpha("lighten") And (Net_Type<>1 And (MouseHit(1) Or KeyDown(KEY_ESCAPE)) Or (GameStatus<>C___KILLS))
				state = 10
				fadealpha("init")	
			EndIf
		Case 10
			If fadealpha("darken")	state = 500
		End Select		
		
		WaitTimer(Timer)
		Flip
			
		NET_Listen()

	Until state > 400	
	
  destroy_blurballs()
	Font1 = Null
	Font2 = Null

	SetClsColor 0,0,0
  Cls
  Flip
	Cls
	
	fadealpha("init")

	Action$=""	

End Function


'------------------------------------------------------------------------------------ ShowWinner
Function ShowWinner()

	Local video_name$[C_MaxPlVideos]
	
	SetStatus(C___WINNER)
	'PlayWav(Wav_Crowd,0,0)

	SetRenderImage(Null)
	SetColor 0,0,0
	Cls
	
	Local Font:TImageFont=LoadImageFont( "font/ComicRelief-Regular.ttf",11,SMOOTHFONT )


	Local z=0												' how much winner are there ?
	Local maxscore = 0
	Local movie = 0
	For Player=EachIn PlayerCollection
		If Player.Wins=WinsNeeded Then
			
			If Video_on
				If Player.Score > maxscore Then
					maxscore = Player.Score
					Local dir:Byte Ptr=ReadDir("video/")
					Local video_count = 0
					Repeat
						Local name$=NextFile$(dir)
						If name$="" Then Exit
						Local low_name$=Lower$(name$)
						If Instr(low_name$,Lower$(Player.name$),1)<>0
							video_name$[video_count] = name$
							video_count = video_count+1					
						EndIf
					Until video_count >=C_MaxPlVideos
				  CloseDir dir
				
				  If video_count > 0 Then
						Local video_nr = Rand(1,video_count)
					  'If movie <> 0 Then CLOSEMOVIE movie
						'movie=OPENMOVIE("video/"+video_name$(video_nr-1))
					EndIf
				EndIf
			EndIf
		  		
			z=z+1
			Player.X=400
			Player.Y=340
			Player.AnimTimer=10
			Player.Anim=A_P_Down
			Player.Speed=5
			Player.Score=Player.Score+C_ScoreWinner
		EndIf
		HS_Insert(Player.Name$,Player.Score,CurrentDate$())
	Next
	
	If movie <> 0 And Video_on Then
		FlushMouse
		Repeat
			'DRAWMOVIE movie,0,0,C_ScreenX,C_ScreenY
			Flip
			NET_Listen()
			Action$=""
			If (MouseHit(1)) Then Action$="ESC"
		'Until movieplaying (movie) = 0  Or (Action$="ESC") Or (GameStatus<>C___WINNER)
		Until True  Or (Action$="ESC") Or (GameStatus<>C___WINNER)
		'CLOSEMOVIE movie
		FlushMouse			
	EndIf

  Playsong("music/other/my_butterfly.ogg")	
  
  SetColor 255,255,255
	Local TempFont:TImageFont=LoadImageFont("font/Highlight LET.ttf",200, BOLDFONT | SMOOTHFONT )
	SetImageFont TempFont
	Cls
	DrawText "WINNER",400-TextWidth("WINNER")/2,200-TextHeight("WINNER")/2
	PixelSwarmInit(0,400,300,15,$ffffffff,0,0.5)
	PixelSwarmInit(1,400,300,15,$ffffffff,1,0.5)
	TempFont = Null
	Cls	
	PixelSwarmSetState(0)
	PixelSwarmSetState(1)
	
	init_starsky()
	PlayWav(Wav_Crowd,0,0)
	
	Local Rockets
	Repeat
		
		update_starsky()
		PixelSwarmUpdate()
		
		SetColor 255,255,255
		SetImageFont Font
		Local x=0
		For Player=EachIn PlayerCollection
			If Player.Wins=WinsNeeded Then
				Player.x=450-(Z*50)+(x*100)-C_OFFX
				DrawThisPlayer(Player)
				DrawText Player.Name,Player.X+C_OffX-TextWidth(Player.Name)/2,Player.Y+26
				Select Rand(100*Z)
				Case 1
					Player.Anim=A_P_UP
					Player.AnimTimer=0
				Case 2
					Player.Anim=A_P_Right
					Player.AnimTimer=0
				Case 3
					Player.Anim=A_P_Down
					Player.AnimTimer=0
				Case 4
					Player.Anim=A_P_Left
					Player.AnimTimer=0
				End Select
				x=x+1
			EndIf
		Next
		
		AnimatePlayers()

   	If Rockets<4 Then
			If Rand(0,10)=0 Then
				If Rand(0,2)=0 Then PlayWav(Wav_FireWorxStart,0,0)
				Rockets=Rockets+1
				Local i:T_firework=New T_firework		'Generate a New Firework
				i.x=150+(Rand(0,1)*500)
				i.y=600
				i.xspeed#=Rnd(-1.5,1.5)			'Give Random X Speed
				i.yspeed#=Rnd(-4,-6)			'Give Random Y Speed

				i.Farbe=Rand(0,8)
				i.Kind=1
				i.Life=255
				i.Power=Rnd(75,105)
				i.maxlife=i.life
				FireworkCollection.AddLast(i)
			EndIf
		EndIf

		For Local i:T_firework=EachIn FireworkCollection
			i.X#=i.X#+i.xspeed#				'Move X Position
			i.y#=i.y#+i.yspeed#				'Move Y Position
			If i.Power=0 Then
				i.Yspeed#=i.YSpeed#+0.1		'Add Gravity Acceleration
			Else
				i.Power=i.Power-1
			EndIf

			Local c=(220*(i.Life/i.MaxLife))+25
			Local s#=i.farbe
			If s=8 Then s=Rand(1,6)
			Select s
			Case 0,7	SetColor c,c,c
			Case 1		SetColor c,20,20
			Case 2		SetColor 20,c,20
			Case 3		SetColor 20,20,c
			Case 4		SetColor c,c,20
			Case 5		SetColor c,20,c
			Case 6		SetColor 20,c,c
			End Select

			Select i.Kind
			Case 1
				Plot i.x  ,i.y
				Plot i.x  ,i.y+1
				Plot i.x  ,i.y-1
				Plot i.x+1,i.y+1
				Plot i.x-1,i.y+1
				Local j:T_firework=New T_firework			'Generate a New Firework
				j.x=i.x
				j.y=i.y
				j.xspeed#=Rnd(-0.3,0.3)'(i.xspeed / 3)+Rnd(-0.4,0.4)
				j.yspeed#=-2+Rnd(-0.5,0.5)
				j.farbe=i.farbe
				j.Kind=2
				j.Power=0
				j.Life=Rnd(15,20)
				j.maxlife=j.life
				FireworkCollection.AddLast(j)

				If i.Power=0 Then				' EXPLODE
					PlayWav(Wav_FireWorxBoom,0,0)
					s#=Rnd(0.1,0.6)
					Local t#=Rnd(0,0.01)*50
					For Local zz#=0 To 359 Step 4
						Local si#=Sin(zz)*3
						Local co#=Cos(zz)*3
						j:T_firework=New T_firework			'Generate a New Firework
						j.x=i.x+(si*2)
						j.y=i.y+(co*2)
						j.xspeed#=(i.xspeed/2)+(si*t)+Rnd(-s,s)
						j.yspeed#=(i.yspeed/2)+(co*t)+Rnd(-s,s)
						j.farbe=i.farbe
						j.Kind=3
						j.Power=0
						j.Life=Rand(60,120)
						j.maxlife=j.life
						FireworkCollection.AddLast(j)
					
						Local Teil
						zz#=zz#+Teil 'TODO: what was this supposed to do?
					Next

					FireworkCollection.Remove(i,False,False)	'Delete firework
					rockets=rockets-1
				EndIf

			Case 2
				Plot i.x  ,i.y

				If (i.Life>0) And (i.y>0) Then
					i.Life=i.Life-1
				Else
					FireworkCollection.Remove(i,False,False)	'Delete firework
				EndIf

			Case 3
				If (i.Life>0) And (i.y<600) Then
					i.Life=i.Life-1
					If (i.life<30) And ((i.Farbe=0) Or (i.Farbe=7)) Then
						If Rand(Int(30+(i.Life*4)))=3 Then
							SetColor 255,255,255
							DrawLine i.x-3,i.y,i.x+3,i.y
							DrawLine i.x,i.y-3,i.x,i.y+3
							DrawLine i.x-3,i.y+1,i.x+3,i.y+1
							DrawLine i.x+1,i.y-3,i.x+1,i.y+3
							FireworkCollection.Remove(i,False,False)
						Else
							Plot i.x  ,i.y
							Plot i.x  ,i.y+1
							Plot i.x  ,i.y-1
							Plot i.x+1,i.y
							Plot i.x-1,i.y
						EndIf
					Else
						Plot i.x  ,i.y
						Plot i.x  ,i.y+1
						Plot i.x  ,i.y-1
						Plot i.x+1,i.y
						Plot i.x-1,i.y
					EndIf
				Else
					FireworkCollection.Remove(i,False,False)	'Delete firework
				EndIf
		
			End Select
		Next


		Flip False'False 'Net_Type=0
		If (Debug_Fast=False) Then WaitTimer(Timer)

		Cls
		
		NET_Listen()

		Action$=""
		If (Net_Type<>1) And (MouseHit(1)) Then Action$="ESC"

	Until (Action$="ESC") Or (GameStatus<>C___WINNER)
	
	destroy_starsky()
	PixelSwarmSetState(0,"destroyall")
	FireworkCollection.Clear()
	rockets = 0
	Font = Null
	
	Action$=""
	
	StopAllSounds()

End Function



'-------------------------------------------------------------------------------- ShowHighscores
Function ShowHighscores()

	
	Local Font:TImageFont=LoadImageFont("font/LiberationSans-Bold.ttf",100,SMOOTHFONT )
	SetImageFont Font
	
	sleep(500)

	Local state	= 0
	
	Cls
	Flip
	Cls
	
	SetColor 255,255,255
	DrawText "HIGHSCORES",400-TextWidth("HIGHSCORES")/2,80-TextHeight("HIGHSCORES")/2
	PixelSwarmInit(0,C_ScreenX/2,30,200,0,0,0.6)
	
	Cls
	Im_Image2 = LoadImage("gfx/blue.png")
	MidHandleImage Im_Image2
	SetScale 1.5,1.5
	DrawImage Im_Image2,400,300
	SetScale 1.0,1.0
	
	Rotating_Logo_Init()
	Im_Image2 = Null
	
	Font=LoadImageFont( "font/ComicRelief-Regular.ttf",25,SMOOTHFONT )
	SetImageFont Font
	

	PixelSwarmSetState(0)
	'PixelSwarmSetState(1)
	'PixelSwarmSetState(2)
	'UpdateSwarms(1000)

	Playsong("music/other/fehler.ogg")
	Local time 	= MilliSecs()
		
	Local t =MilliSecs()
	Local x = 1
	Repeat
		Cls
		Select state
			Case 0
	 			If time+4200<MilliSecs() Then state = 10
			Case 10
				If time+485<MilliSecs() Then
	 				time = MilliSecs()
	 				CreateTxt( 107,120+(x*40),x+".",255,25*x,25*x)
	 				CreateTxt( 160,120+(x*40),HSName$[x-1],15*x,15*x,255)
					CreateTxt( 415,120+(x*40),HSScore[x-1],15*x,255,15*x)
					CreateTxt( 545,120+(x*40),HSDate$[x-1],255,255,15*x)
					x=x+1
					If x > 10 Then state = 20
	 			EndIf
	 		Case 20
	 			If time+11500<MilliSecs() Then
				 	state = 30
					x			=400
				EndIf
	 		Case 30
	 			If(x>9) Then x=x-20
	 			Rotating_Logo_Update(Int(200*Sin(logo_angle2*0.1)+100*Sin(logo_angle2*0.2)+x),Int(100*Cos(logo_angle2*0.2+logo_angle/10)+100*Sin(logo_angle2*0.5)))
				logo_angle3 = logo_angle3 + Rand(5) 			
		End Select
		
		text_update()
		PixelSwarmUpdate()
    	
	 	WaitTimer(Timer)
	 	Flip 0
		 	 	
	 	NET_Listen()
	 	Action$=""
	 	If (Net_Type<>1) And (MouseHit(1)) And t+500<MilliSecs() Then Action$="ESC"
	 	
	Until (Action$="ESC")
	
	PixelSwarmSetState(0,"destroyall")
	text_destroy()
	Rotating_Logo_destroy()
	
	Font = Null
	SetImageFont Font_24
	
	Action$=""
	Mouse_Click$=""
	click_lock = 30
	
End Function


'-------------------------------------------------------------------------------- WheelofFortune

Function WheelOfFortune()

	If Wheel_On=False Then Return

  Playsong("music/other/spring_jump.ogg")
  
	If Net_Type <> 1 Then 'Not the joiner?
  	Brake=Rand(50,200)
  	Wheel_Value=Rand(MaxPlayer*4)
  	If Net_Type = 2 Then 'Host?
  		Local dat$=LSet(Brake,3)+LSet(Wheel_Value,2)
			'SendNetMsg(56,dat$,Net_MyNetID,0,True)			' Send Status
		EndIf
	EndIf
	SetStatus(C___WHEEL)
	
	SetRenderImage(Null)
	SetColor 0,0,0

  SetColor 255,255,255
	Local Font:TImageFont=LoadImageFont("font/LiberationSans-Bold.ttf",82,SMOOTHFONT )
	SetImageFont Font
	Cls
	DrawText "WHEEL",400-TextWidth("WHEEL")/2,200-TextHeight("WHEEL")/2
	DrawText "OF",400-TextWidth("OF")/2,300-TextHeight("OF")/2
	DrawText "FORTUNE",400-TextWidth("FORTUNE")/2,400-TextHeight("FORTUNE")/2
	PixelSwarmInit(0,400,300,50,$FF88FF88,0,0.5)
	'PixelSwarmInit(1,400,300,15,$FF88FF88,1,0.5)
	Font = Null
	Cls	
	PixelSwarmSetState(0)
	'PixelSwarmSetState(1)
	
	Font=LoadImageFont( "font/ComicRelief-Regular.ttf",11,SMOOTHFONT )
	SetImageFont Font
	
	SetColor 255,255,255

	
	Local Part=360/MaxPlayer

	Local Speed#=500
	Local Angle#=Part*Wheel_Value
	Local LastPing=0
	starfield_init()
	Local ready=0
	Local Winner
	Repeat
		Cls
		PixelSwarmUpdate()
		If Brake=0 Then
			If Speed>35 Then Speed=Speed - 2
		Else
			Brake=Brake - 1
		EndIf
		Angle=Angle + (Speed/50)
'		If Angle>360 Then Angle=Angle-360

		If (Angle-LastPing)>Part Then
			PlayWav(Wav_WheelofFortune,0,0)
			LastPing = Int(Angle/Part)*Part
		EndIf

		NET_Listen()

    starfield_update()
    
'		Cls
		For Player=EachIn PlayerCollection			' Draw Players
			Local z1= 250*Sin(Angle+(Player.Nr*Part))
			Local z2=-250*Cos(Angle+(Player.Nr*Part))
            z1=400+(z1)
            z2=300+(z2)
			DrawImage Im_Player[Player.Image].Image,z1,z2,0
			SetImageFont Font
			DrawText Player.Name$,z1-TextWidth(Player.Name$)/2,z2+27'+" "+Player.Coins
			If (Z1>=390) And (Z1<=400) And (Z2<55) And (Speed<50) Then
				speed=(400-Z1)*5
				Winner=Player.Nr
			EndIf
		Next

		DrawImage Im_Other,400,120,13

    If (ready>0) Then
			ready=ready+1
			DrawImage Im_Items,400,50,98
		EndIf
		
		
		If Net_Type=0 Then
			Flip True
		Else
			Flip False
			WaitTimer(Timer)
		EndIf
		
		If (speed=0 And ready=0)
			For Player=EachIn PlayerCollection
				If Player.Nr=Winner Then Player.Coins=Player.Coins+1
			Next
			PlayWav(Wav_PUp_Coin,0,0)
			ready = 1
		EndIf	
		
	Until (ready>100)

	Cls
	Flip 0
	
  starfield_destroy()
  PixelSwarmSetState(0,"destroyall")
	Font = Null
	
End Function


'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------

Include "gamestuff.bmx"

Include "mbdata.bmx"

'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
