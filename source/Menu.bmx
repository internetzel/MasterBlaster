'-----------------------------------------------------------------------------------------------
' Master Blaster
'
' Menu-Parts
'
'-----------------------------------------------------------------------------------------------

Global Frame:T_Frame				' Frame To click on...
Global InfoText:T_InfoText	' Chatmessages
Global B_PlayerTeam
Global B_PlayerHero = 0
Global B_PlayerDevice
Global B_PlayerName$
Global Cursor_Counter				' Cursor blink...
Global Cursor_mode					' 0-chat, 1-playername


Type T_InfoText
	Field Txt$
	Field Counter
End Type

Type T_NetComp
	Field Nr
	Field Name$
	Field NetID
	Field IsHost
	Field Ready
End Type

Type T_Frame
	Field x1,y1
	Field x2,y2
	Field name$
	Field txt$
	Field cr,cg,cb
	Field kind
	Field locked
	Field TextOffset
End Type

Type T_NetPlayer
	Field name$
	Field Nr
	Field CompName$
	Field CompID
	Field Hero
	Field Team
	Field Device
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
End Type


'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'------------------------------------------------------------------------------------- Menu_Main
Function Menu_Main()
	
	MaxPlayer=0
	Net_Type=0
	Mouse_Click$=""
	Net_CompCount=1
	Net_MyNetID=1
	SetStatus(C___MAIN)
  B_PlayerName$ = "New-Player"

	SetMaskColor 0,0,0
	Im_Image=LoadImage("gfx/title.png")
	Im_Buttons=LoadAnimImage("gfx/title_buttons.png",290,50,0,12)

  SetRenderImage(Null)
	Playsong("music/other/east.ogg")
	
	SetImageFont Font_24
	SetColor 255,255,255	

	Menu_CreateFrame(1,3,51,34,"QUIT","",7)
	Menu_CreateFrame(1,300,92,335,"CREDITS","",7)
	Menu_CreateFrame(656,402,792,438,"HIGHSCORES","",7)
	If (REGVERSION) Then
		Menu_CreateFrame(  4,553,280,588,"JOINGAME","",7)
		Menu_CreateFrame(507,553,792,591,"STARTSERVER","",7)
		Menu_CreateFrame(568,  3,792, 35,"STARTLOCAL","",7)
	EndIf
	
	starfield_init()
	While (Left$(LSet$(Mouse_Click$,40),1)=" ") Or (Mouse_Click$="")

  	Cls
  	starfield_update()
  	
		SetColor 255,255,255
		DrawImage Im_Image,0,0

		Menu_DrawFrames()

		Menu_HandleMouse()

		WaitTimer(Timer)
		
		Flip 0

		
		
		If Mouse_Click$="STARTSERVER" Then
			Cls
			SetImageFont font_24
			SetColor 255,255,255
			DrawText "Please wait...",400-TextWidth("Please wait...")/2,300
			Flip
			If hostNetGame("MB"+VERSYEAR)<>2 Then
'				MsgWindow(100,100,100,100,"Error creating TCP/IP game !")
				PlayWav(WAV_MouseError,0,0)
				Mouse_Click$=""
			Else
				Net_MyName$="Comp 1"
				Net_Comp = New T_NetComp
				Net_Comp.Name$=Net_MyName$
				Net_Comp.NetId=CreateNetPlayer("MB"+VERSYEAR)
				Net_Comp.IsHost=True
				Net_CompCollection.AddLast(Net_Comp)
				Net_CompCount=1
				Net_MyNetID=Net_Comp.NetId
				Net_Type=2
				PlayWav(WAV_MouseClick,0,0)
			EndIf
		EndIf

		If Mouse_Click$="JOINGAME" Then
			Cursor_Mode=2
			SetImageFont Font_24
			Repeat
				Cls
				SetColor 255,255,255
				Menu_ReadKeyboard()
				Flip True
			Until Cursor_mode<>2
			
			If Cursor_mode=0 Then
				SetColor 255,255,255
				DrawText "Connecting...",400-TextWidth("Connecting...")/2,300
				Flip True
				If JoinNetGame("MB"+VERSYEAR,IPAddress$)<>1 Then
					StopNetGame
					PlayWav(WAV_MouseError,0,0)
					Mouse_Click$=""
				Else
					Net_MyName$="Comp 2"
					Net_Comp = New T_NetComp
					Net_Comp.Name$=Net_MyName$
					Net_Comp.NetID=CreateNetPlayer("MB"+VERSYEAR)
					Net_Comp.IsHost=False
					Net_CompCollection.AddLast(Net_Comp)
					Net_CompCount=1
					Net_MyNetID=Net_Comp.NetID
					Net_Type=1
					PlayWav(WAV_MouseClick,0,0)
				EndIf
			EndIf

			If Cursor_Mode=99 Then
				Repeat
				Until KeyDown(KEY_ESCAPE)=False
				Mouse_Click$=""
			EndIf

		EndIf

		If Mouse_Click$="STARTLOCAL" Then
			Net_MyName$="local"
			Net_Type=0
			PlayWav(WAV_MouseClick,0,0)
		EndIf


		If Mouse_Click$="CREDITS" Then
			
			Cls
			Flip
			Playsong("")
			CREDITS()
			Cls
			Flip
			Playsong("music/other/east.ogg")
			Mouse_Click$=""
		EndIf

		If Mouse_Click$="HIGHSCORES" Then
			Cls
			Flip
			Playsong("")
			ShowHighscores()
			Cls
			Flip
			Playsong("music/other/east.ogg")
		EndIf

		If KeyDown(KEY_ESCAPE) Then Mouse_Click$="QUIT"
		
	Wend
	
	Playsong("")
	
	starfield_destroy()
	
	If Mouse_Click$="QUIT" Then	PlayWav(WAV_MouseError,0,0)
		
	FrameCollection.Clear()							' remove frames
	Im_Image = Null
	Im_Buttons = Null
	Cls
	Flip
	
End Function


'---------------------------------------------------------------------------------- Menu_Network
Function Menu_Network()

	HandleConfig("LoadNames")
	SetStatus(C___NET)
	LoadMenuPlayerImages()
	Im_Image=LoadImage("gfx/menu_background.png")
  Im_Buttons=LoadAnimImage("gfx/menu_buttons.png",72,28,0,6)
	Menu_DrawBombs("init")
	
	Playsong("sfx/space.ogg")	
	
	SetImageFont Font_24
	SetColor 255,255,255
	SetRenderImage(Null)

	InfoTextCollection.Clear()
	Menu_InfoText("Welcome to MB"+VERSYEAR+"...")
	
	Menu_Create("Network")

	Cursor_Mode=0						' Chatmode
	Mouse_Click$=""

	While (Mouse_Click$<>"START") And (Mouse_Click$<>"ESCAPE") And (Mouse_Click$<>"QUIT") And (GameStatus=C___NET)

  	If GetJoy Then
  		Local port =100
  		Repeat
  			Cls
				DrawImage Im_Image,0,0 			'Background
				Menu_DrawBombs("update")		'Background
				Menu_DrawForeground()       'Foreground
				SetColor 255,255,255
				DrawRect 540,2,221,21
				SetColor 0,0,0
				DrawText "Press a Joy Button or ESC",650-TextWidth("Press a Joy Button or ESC")/2,10-TextHeight("Press a Joy Button or ESC")/2
				WaitTimer(Timer)
				Flip False
				For Local i=0 To 14
					For Local j=0 To 7
						If JoyDown(j,i) Then port = i
					Next
				Next				   		
  		Until KeyDown(KEY_ESCAPE) Or port <> 100
  		If port <=14
				B_PlayerDevice = port+1
				LoadDefaultInput(0)
				PlayWav(WAV_MouseClick,0,0)
			EndIf
  		MoveMouse xmouse,ymouse
  		GetJoy = False
  	EndIf
  	
		Cls
		
		DrawImage Im_Image,0,0 			'Background

		Menu_DrawBombs("update")		'Background
		
		Menu_DrawForeground()       'Foreground

		Menu_HandleMouse()

		Menu_ReadKeyboard()

		NET_Listen()

		Menu_SendToNetwork()
		
		SCREENSHOT()

		FlushKeys()
    WaitTimer(Timer)
		Flip False
		
		If (Mouse_Click$="START")  Then
			Local team = $FF
			If Game_Mode<>0
				Net_Player = T_NetPlayer(Net_PlayerCollection.First())
				team = Net_Player.Team
				For Net_Player=EachIn Net_PlayerCollection
					If Net_Player.Team<>team Then
						team = $FF
						Exit
					EndIf
				Next
			EndIf
			If (MaxPlayer<2) Or team<>$FF
				PlayWav(WAV_MouseError,0,0)
				Mouse_Click$=""
			EndIf
		EndIf

		If (Mouse_Click$="INP_CONFIG")  Then
			PlayWav(WAV_MouseClick,0,0)
			For Frame = EachIn FrameCollection
				If Frame.Name$="P_NAME" Then	B_PlayerName$ = Frame.Txt$
				FrameCollection.Remove(Frame,False,False)					' remove frames
			Next
			Menu_InputConfig()
			Menu_Create("Network")
		EndIf	
	Wend
  If  Net_Type=1 And GameStatus <> C___BEGINGAME And Mouse_Click$ <> "QUIT" Then Mouse_Click$ = "ESCAPE"



  If Mouse_Click$="QUIT" Then End
  
	If Mouse_Click$<>"ESCAPE"
		SetStatus(C___BEGINGAME)
		Menu_DrawBombs("update","explodeall")
		PlayWav(Wav_MouseStartGame,0,0)
		For Local x = 0 To 75
			Cls
			Menu_DrawBombs("update","explodeallupdate")
			WaitTimer(Timer)
			Flip
		Next
		Menu_DrawBombs("cleanup")
	Else
		PlayWav(WAV_MouseClick,0,0)
		Menu_DrawBombs("cleanup")
	EndIf
	
	Cls
	Flip

  Playsong("")
		
	Im_Image = Null

	Im_Buttons = Null

	Im_Player_Menu = Null
	For Frame = EachIn FrameCollection
		If Frame.Name$="P_NAME" Then	B_PlayerName$ = Frame.Txt$
		FrameCollection.Remove(Frame,False,False)					' remove frames
	Next
End Function



'---------------------------------------------------------------------------------- Menu_InputConfig
Function Menu_InputConfig()

	Menu_Create("InputConfig")
	Mouse_Click$=""
	
	For Local i=0 To C_MAX_INP_CODES-1
		InpDeviceCode[i,1] = InpDeviceCode[i,0]
	Next
	
	While Mouse_Click$<>"INPUT_OK" And Mouse_Click$<>"INPUT_CANCEL" And GameStatus=C___NET

  	If GetInput Then
  		Local code =300
  		Repeat
  			Cls
				DrawImage Im_Image,0,0 			'Background
				Menu_DrawBombs("update")		'Background
				Menu_DrawForeground("InputConfig")
				If B_PlayerDevice = 0
					SetColor 255,255,255
					DrawRect 5,203,350,21
					SetColor 0,0,0
					DrawText "Press a Key (ESC to cancel, DEL to delete)",10,200
					For Local i=2 To 250
						If KeyDown(i)
							code = i
							InpDeviceCode[GetInput-1,1]=code
						 EndIf
					Next					
				Else
					SetColor 255,255,255
				 	DrawRect 5,203,400,21
			  	SetColor 0,0,0
				 	DrawText "Press Joy Button (ESC to cancel, DEL to delete)",10,200
				 	For Local i=0 To 14
					 	If JoyDown(i,B_PlayerDevice-1)
							code = i
							InpDeviceCode[GetInput-1,1]=code+19
						EndIf						
					Next
					If Abs(JoyX(B_PlayerDevice-1)) > 0.1
							code = 0
							InpDeviceCode[GetInput-1,1] =1
					ElseIf Abs(JoyY(B_PlayerDevice-1)) > 0.1
							code = 0
							InpDeviceCode[GetInput-1,1] = 2	
					ElseIf Abs(JoyZ(B_PlayerDevice-1)) > 0.1
							code = 0
							InpDeviceCode[GetInput-1,1]=3
					ElseIf Abs(JoyRoll(B_PlayerDevice-1)) > 10
							code = 0
							InpDeviceCode[GetInput-1,1]=4	
					ElseIf JoyHat(B_PlayerDevice-1) = 90 Or JoyHat(B_PlayerDevice-1) = 270
							code = 0
							InpDeviceCode[GetInput-1,1]=5
					ElseIf JoyHat(B_PlayerDevice-1) = 180 Or JoyHat(B_PlayerDevice-1) = 0
							code = 0
							InpDeviceCode[GetInput-1,1]=6
					ElseIf KeyDown(KEY_DELETE)
							code = 0
							InpDeviceCode[GetInput-1,1]=0
					EndIf	
				EndIf
				WaitTimer(Timer)
				Flip False
						   		
  		Until KeyDown(KEY_ESCAPE) Or code <> 300
  		If code<>300 Then PlayWav(WAV_MouseClick,0,0)
  		MoveMouse xmouse,ymouse
  		GetInput = False
  	EndIf
  	
  	Cls
  	
  	DrawImage Im_Image,0,0 			'Background
		Menu_DrawBombs("update")		'Background

    Menu_DrawForeground("InputConfig")
    
		Menu_HandleMouse()

		NET_Listen()

		Menu_SendToNetwork()
		SCREENSHOT()

    FlushKeys()
    WaitTimer(Timer)
		Flip False
	
	Wend	

  PlayWav(WAV_MouseClick,0,0)
  
	If Mouse_Click$ = "INPUT_OK"
		For Local i=0 To C_MAX_INP_CODES-1
			InpDeviceCode[i,0] = InpDeviceCode[i,1]
		Next		
	EndIf
	
	FrameCollection.Clear()					' remove frames

End Function


'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------

'---------------------------------------------------------------------------------- ReadKeyboard
Function Menu_ReadKeyboard()
	
	If Cursor_Counter=0 Then
		Cursor_Counter=60
	Else
		Cursor_Counter=Cursor_Counter-1
	EndIf
	
	If Cursor_Mode=3 And ConfigEntryChoosed=0 Then Cursor_Mode=0			' Config-Name
  		
	Local key=GetChar()
 	If key Then
	
		If Cursor_Mode=0 Then			' Chat
			If key=13 Then
				If Net_chat$<>"" Then 
					Menu_InfoText(Net_MyName$+": "+Net_Chat$)
					If Net_Type<>0 Then
						NET_Broadcast("CHAT")
					EndIf
				EndIf
				Net_chat$=""
			EndIf
			If key=8 Then
				If Len(Net_chat$)>0 Then Net_chat$=Left$(Net_chat$,Len(Net_chat$)-1)
			EndIf
			If (key>=32) And (key<255) Then
				If TextWidth(Net_Chat$+Chr$(key))<190 Then Net_chat$=Net_chat$+Chr$(key)
			EndIf
		EndIf

		If Cursor_Mode=1 Then			' Playername
			Menu_FindFrame("P_NAME")
			Local name$=Frame.Txt$
			If key=13 Then 
				Cursor_Mode=0
				Return
			EndIf
			If key=8 Then
				If Len(name$)>0 Then name$=Left$(Name$,Len(Name$)-1)
			EndIf
			If (key>=32) And (key<255) Then
				If TextWidth(Name$+Chr$(key))<150 Then Name$=Name$+Chr$(key)
			EndIf
			Frame.Txt$=Name$
		EndIf

		If Cursor_Mode=2 Then			' IP-Address
			Local name$=IPAddress$
			If key=13 Then 				' Return
				Cursor_Mode=0
				Return
			EndIf
			If key=27 Then 				' Esc
				Cursor_Mode=99
				Return
			EndIf
			If key=8 Then
				If Len(name$)>0 Then name$=Left$(Name$,Len(Name$)-1)
			EndIf
			If ((key>=32) And (key<127)) Then
				If TextWidth(Name$+Chr$(key))<160 Then Name$=Name$+Chr$(key)
			EndIf
			IPAddress$=Name$
		EndIf

  	If Cursor_Mode=3 Then			' Config-Name
  		Menu_FindFrame("CONFIG-"+ConfigEntryChoosed)
			Local name$=Frame.Txt$
			If key=8 Then
				If Len(name$)>0 Then name$=Left$(Name$,Len(Name$)-1)
			EndIf
			If (key>=32) And (key<255) Then
				If TextWidth(Name$+Chr$(key))<200 Then Name$=Name$+Chr$(key)
			EndIf
			Frame.Txt$=name$
		EndIf
	EndIf
	

  SetColor 255,255,255
	If Cursor_mode=2 Then
		If Cursor_Counter<30 Then
			DrawText "Enter IP-Address : "+IPAddress$+"_",260,280-TextHeight("Enter IP-Address : "+IPAddress$+"_")
		Else
			DrawText "Enter IP-Address : "+IPAddress$,260,280-TextHeight("Enter IP-Address : "+IPAddress$)
		EndIf
	EndIf
	
End Function


'--------------------------------------------------------------------------------- SendToNetwork
Function Menu_SendtoNetwork()

	'If Net_Type=2 Then NET_Broadcast("MOUSEDATA")
	
	Net_Counter=Net_Counter + 1
	If Net_Counter<30 Then Return
	Net_Counter=0

	If Net_Type=2 Then
		NET_Broadcast("HOSTDATA")
		NET_Broadcast("GAMEDATA")
	EndIf

End Function


'-------------------------------------------------------------------------------------- FindComp
Function Menu_FindComp:T_NetComp( id )
	For Net_Comp:T_NetComp=EachIn Net_CompCollection
		If Net_Comp.NetID=Id Then Return Net_Comp
	Next
End Function


'-------------------------------------------------------------------------------------- InfoText
Function Menu_InfoText(txt$)
	InfoText:T_InfoText=New T_InfoText
	InfoText.Txt$=Txt$
	InfoText.Counter=1000
	InfoTextCollection.AddFirst(InfoText)
End Function


'------------------------------------------------------------------------------------- PrintInfo
Function Menu_PrintInfo()
	Local y=(TextHeight("ý")*20)+10 'TODO: TextHeight("ý") seems to be to large!
	Local r=6
	SetColor 255,255,255
	For InfoText:T_InfoText=EachIn InfoTextCollection
		If r>0
			DrawText InfoText.txt$,545,y
			y=y-TextHeight("ý") 'TODO: TextHeight("ý") seems to be to large!
			r=r-1
		Else
			InfoTextCollection.Remove(InfoText,False,False)
		EndIf
	Next
End Function


'----------------------------------------------------------------------------------- CreateFrame
Function Menu_CreateFrame(x1,y1,x2,y2,name$,txt$,kind=0,locked=0,TextOffset=0)
	Local Frame:T_Frame = New T_Frame
	Frame.x1=x1
	Frame.y1=y1
	Frame.x2=x2+1
	Frame.y2=y2+1
	Frame.Name$=Name$
	Frame.Txt$=Txt$
	Frame.kind=kind
	Frame.locked=locked
	Frame.TextOffset=TextOffset
	FrameCollection.AddFirst(Frame)
End Function


'------------------------------------------------------------------------------------ DrawForeground
Function Menu_DrawForeground(menu$="Network")
		
		
		If wobblescreen_cnt
		  SetOrigin wobblescreen_cnt*0.3*Rnd(-1,1),wobblescreen_cnt*0.3*Rnd(-1,1)
			'SetOrigin wobblescreen_cnt*0.1*Sin(60*wobblescreen_angle)+wobblescreen_cnt*0.05*Cos(50*wobblescreen_angle),wobblescreen_cnt*0.1*Sin(40*wobblescreen_angle)+wobblescreen_cnt*0.02*Cos(80*wobblescreen_angle)
			wobblescreen_angle = wobblescreen_angle+1
			wobblescreen_cnt = wobblescreen_cnt-1
		EndIf
		
		Select menu
		Case "Network"
			SetColor 202,15,43
			DrawText "Name",20,20
			DrawText "@",200,20
			DrawText "Team",267,20
			DrawText "Hero",333,20
			DrawText "Input",445,20
			DrawText "Configs",630,190
			SetColor 255,255,255
			DrawRect 190,270,1,330
			DrawRect 0,270,533,1
			DrawRect 533,0,1,600
			DrawRect 533,365,267,1
			DrawRect 533,189,267,1
			DrawRect 533,555,267,1
			Menu_PrintInfo()
		
		Case "InputConfig"
			SetColor 202,15,43
			DrawText "Action",35,250+0*30
			If B_PlayerDevice Then
				DrawText "Joy Input",175,250+0*30
			Else
				DrawText "Keyboard Input",150,250+0*30
			EndIf
			DrawText "Alternative Input 1",306,250+0*30
			DrawText "Alternative Input 2",472,250+0*30
			DrawText "Alternative Input 3",639,250+0*30
			DrawText "Move Left",10,250+1*30
			DrawText "Move Right",10,250+2*30
			DrawText "Move Up",10,250+3*30
			DrawText "Move Down",10,250+4*30
			DrawText "Drop Bomb",10,250+5*30
			DrawText "Pause Game",10,250+6*30
			SetColor 255,255,255
			DrawRect 0,248+0*30,800,1
			DrawRect 0,248+1*30,800,1
			DrawRect 0,248+2*30,800,1
			DrawRect 0,248+3*30,800,1
			DrawRect 0,248+4*30,800,1
			DrawRect 0,248+5*30,800,1
			DrawRect 0,248+6*30,800,1
			DrawRect 0,248+7*30,800,1
			
			DrawRect 0  ,248,1,210
			DrawRect 130,248,1,210
			DrawRect 298,248,1,210
			DrawRect 466,248,1,210
			DrawRect 633,248,1,210
			DrawRect 799,248,1,210
		End Select

		Menu_DrawFrames()
    SetOrigin 0,0
		
End Function



'------------------------------------------------------------------------------------ DrawFrames
Function Menu_DrawFrames()

	Local Frames:T_Frame[] = T_Frame[](FrameCollection.ToArray())
	For Local x=0 To Frames.Length - 1
		Frame = Frames[x]
		Local active
		If Frame.locked=1
			SetColor 202,15,43
			active = 0
		ElseIf (xmouse>=Frame.x1) And (xmouse<=Frame.x2) And (ymouse>=Frame.y1) And (ymouse<=Frame.y2) Then
			SetColor 122,44,252
			active = 1
		Else
			SetColor 255,255,255
			active = 0
		EndIf
		
		Select Frame.kind
		Case 1
			If Frame.name="SHOP" And Shop_On Then	
				DrawText "x",Frame.x1+2,Frame.y1-8
			ElseIf Frame.name="SHRINKING" And Menu_Shrinking_On	Then	
				DrawText "x",Frame.x1+2,Frame.y1-8
			ElseIf Frame.name="WHEEL"     And Wheel_On 			Then	
				DrawText "x",Frame.x1+2,Frame.y1-8
			ElseIf Frame.name="SPECIAL"   And Special_On 		Then	
				DrawText "x",Frame.x1+2,Frame.y1-8
			ElseIf Frame.name="MUSIC"     And Music_On 			Then	
				DrawText "x",Frame.x1+2,Frame.y1-8
			ElseIf Frame.name="PITCH"     And Pitch_On 			Then	
				DrawText "x",Frame.x1+2,Frame.y1-8
			ElseIf Frame.name="VIDEO"     And Video_On 			Then	
				DrawText "x",Frame.x1+2,Frame.y1-8
			ElseIf Frame.name="ALARM"     And Menu_Alarm_On Then	
				DrawText "x",Frame.x1+2,Frame.y1-8
			EndIf
			
			DrawRectFrame Frame.x1-1,Frame.y1-1,Frame.x2-Frame.x1+2,Frame.y2-Frame.y1+2
			DrawRectFrame Frame.x1,Frame.y1,Frame.x2-Frame.x1,Frame.y2-Frame.y1
			SetColor 202,15,43
			DrawText Frame.txt$,Frame.x1+Frame.TextOffset,Frame.y1-8
		Case 2
			Local mitte = (Frame.x2-Frame.x1)/2+Frame.x1
			
			DrawLine Frame.x1-1,Frame.y2,mitte,Frame.y1
			DrawLine Frame.x1,Frame.y2,mitte,Frame.y1+1
			DrawLine Frame.x2+1,Frame.y2,mitte,Frame.y1
			DrawLine Frame.x2,Frame.y2,mitte,Frame.y1+1
			DrawLine Frame.x1,Frame.y2,Frame.x2,Frame.y2
			DrawLine Frame.x1,Frame.y2-1,Frame.x2,Frame.y2-1
'			DrawRectFrame Frame.x1-1,Frame.y1-1,Frame.x2-Frame.x1+2,Frame.y2-Frame.y1+2
'			DrawRectFrame Frame.x1,Frame.y1,Frame.x2-Frame.x1,Frame.y2-Frame.y1
'			DrawLine Frame.x1,Frame.y2,mitte+1,Frame.y1
'			DrawLine Frame.x1-1,Frame.y2,mitte,Frame.y1
'			DrawLine Frame.x2-1,Frame.y2,mitte-2,Frame.y1
'			DrawLine Frame.x2,Frame.y2,mitte-1,Frame.y1
			If(Frame.locked = 0)
				if (x>0) Frame = Frames[x-1]
				If (xmouse>=Frame.x1) And (xmouse<=Frame.x2) And (ymouse>=Frame.y1) And (ymouse<=Frame.y2) Then SetColor 122,44,252
				Frame = Frames[x]
			EndIf
			
      If Frame.name = "P_HERO_UP"   Then
				DrawText Im_Player[B_PlayerHero].Name$,Frame.x1+20,Frame.y1-3
				DrawImage Im_Player_Menu,Frame.x1+154,Frame.y1+22,B_PlayerHero
			ElseIf Frame.name = "TIME_UP" Then
							Local f# =  B_Time
		Local sb:TStringBuilder = New TStringBuilder(8)
		sb.FormatFloat("%.1f", (f/2))
		sb.Append(" min")
      	If B_Time > 2 Then sb.Append("s")
				DrawText sb.ToString(),Frame.x1+20,Frame.y1-3
			ElseIf Frame.name = "P_TEAM_UP"   Then
				DrawText Array_Team$[B_PlayerTeam],Frame.x1+20,Frame.y1-3
      ElseIf Frame.name = "P_DEVICE_UP" Then
				DrawText Array_Device$[B_PlayerDevice],Frame.x1+20,Frame.y1-3
      ElseIf Frame.name = "GAME_UP"     Then
				DrawText Array_Game$[Game_Mode],Frame.x1+20,Frame.y1-3
			ElseIf Frame.name = "LEVEL_UP"		Then
				DrawText Array_Level$[Level],Frame.x1+20,Frame.y1-3
			ElseIf Frame.name = "LEVEL_UP"		Then
				DrawText Array_Level$[Level],Frame.x1+20,Frame.y1-3
			ElseIf Frame.name = "WINS_UP"		  Then
				DrawText WinsNeeded,Frame.x1+20,Frame.y1-3
				
			ElseIf Left$(Frame.name,1)="!" Then
				SetMaskColor 43,108,3
				DrawImage(Im_Items,Frame.x1-25,Frame.y1+8,Anim_Items[Frame.TextOffset].Frame)			
				SetMaskColor 0,0,0
				Local z%=Int(Mid$(Frame.name,2,2))
				Menu_PrintItem(Frame.x1+20,Frame.y1-3,z)
      EndIf

			If Left$(Frame.name,1)<>"!" Then	
				SetColor 202,15,43
				DrawText Frame.txt$,Frame.x1+Frame.TextOffset,Frame.y1-3
			EndIf
		Case 3
			Local mitte = (Frame.x2-Frame.x1)/2+Frame.x1
			DrawLine Frame.x1-1,Frame.y1,mitte,Frame.y2
			DrawLine Frame.x1,Frame.y1,mitte,Frame.y2-1
			DrawLine Frame.x2+1,Frame.y1,mitte,Frame.y2
			DrawLine Frame.x2,Frame.y1,mitte,Frame.y2-1
			DrawLine Frame.x1,Frame.y1,Frame.x2,Frame.y1
			DrawLine Frame.x1,Frame.y1+1,Frame.x2,Frame.y1+1
'			
'			DrawRectFrame Frame.x1-1,Frame.y1-1,Frame.x2-Frame.x1+2,Frame.y2-Frame.y1+2
'			DrawRectFrame Frame.x1,Frame.y1,Frame.x2-Frame.x1,Frame.y2-Frame.y1
'			DrawLine Frame.x1,Frame.y1-1,mitte+1,Frame.y2-1
'			DrawLine Frame.x1-1,Frame.y1-1,mitte,Frame.y2-1
'			DrawLine Frame.x2-1,Frame.y1-1,mitte-2,Frame.y2-1
'			DrawLine Frame.x2,Frame.y1-1,mitte-1,Frame.y2-1
		Case 4
			If Frame.name ="INP_CONFIG"
				If B_PlayerDevice=0 Then
					Frame.txt="KeyConfig"
				Else
				 	Frame.txt="JoyConfig"
				EndIf
			EndIf	
			DrawRectFrame Frame.x1-1,Frame.y1-1,Frame.x2-Frame.x1+2,Frame.y2-Frame.y1+2
			DrawRectFrame Frame.x1,Frame.y1,Frame.x2-Frame.x1,Frame.y2-Frame.y1
			DrawText Frame.txt$,Frame.x1+2,Frame.y1-2
		Case 5
		  DrawRectFrame Frame.x1-1,Frame.y1-1,Frame.x2-Frame.x1+2,Frame.y2-Frame.y1+2
			DrawRectFrame Frame.x1,Frame.y1,Frame.x2-Frame.x1,Frame.y2-Frame.y1
			Local vol#
			If Frame.name$ = "ALARMVOLUME" Then vol# = alarmvolume
			If Frame.name$ = "MUSICVOLUME" Then vol# = musicvolume
			DrawRect Frame.x1+1,Frame.y1+1,vol#*(Frame.x2-Frame.x1-2),Frame.y2-Frame.y1-2
		Case 6
			Local FrameLenght# = (Frame.y2-1)-(Frame.y1+1)
		  DrawRectFrame Frame.x1-1,Frame.y1-1,Frame.x2-Frame.x1+2,Frame.y2-Frame.y1+2
			DrawRectFrame Frame.x1,Frame.y1,Frame.x2-Frame.x1,Frame.y2-Frame.y1
			Local vol#,BarLenght#
			If Frame.name$ = "CONFIG_BAR"  Then
				BarLenght# = FrameLenght#/(C_MaxConfigs/Float(C_MaxConShown))
				vol# = ConfigEntryOffset/(C_MaxConfigs-Float(C_MaxConShown))
			EndIf 			     			
			DrawRect Frame.x1+1,Frame.y1+1+(FrameLenght#-BarLenght#)*vol,Frame.x2-Frame.x1-2,BarLenght#
		Case 7
			If Left$(Frame.name,6)="PLAYER" Then					
				Local z%=Int(Mid$(Frame.name,8,1))
				Menu_PrintPlayers(z-1,Frame.x1,Frame.y1)
			ElseIf Left$(Frame.name,6)="CONFIG" Then					
				Local z%=Int(Right$(Frame.name,1))
				If ConfigEntryChoosed=z Then
					SetColor 69,152,117
					If Cursor_Counter<30 Then	
						DrawText Frame.txt$+"|",Frame.x1+30,Frame.y1
					Else
						DrawText Frame.txt$,Frame.x1+30,Frame.y1
					EndIf
				Else
					DrawText Array_Configs[ConfigEntryOffset+z-1],Frame.x1+30,Frame.y1
				EndIf
				DrawText (ConfigEntryOffset+z),Frame.x1,Frame.y1
			ElseIf Frame.Name$="P_NAME"
				If (Cursor_Mode=1) Then SetColor 69,152,117
				If Cursor_Counter<30 And (Cursor_Mode=1) Then
					DrawText Frame.txt$+"|",Frame.x1+20,Frame.y1-2
				Else
					DrawText Frame.txt$,Frame.x1+20,Frame.y1-2		
				EndIf
				SetColor 202,15,43
				DrawText "Name",Frame.x1+Frame.TextOffset,Frame.y1-2
			ElseIf Frame.Name$="NETCHAT"
				If Cursor_Mode=0 Then
	      	SetColor 69,152,117	
					If Cursor_Counter<30 Then
						DrawText ">"+Net_chat$+"_",Frame.x1,Frame.y1
					Else
						DrawText ">"+Net_chat$,Frame.x1,Frame.y1
					EndIf
				Else
					DrawText ">"+Net_chat$,Frame.x1,Frame.y1
				EndIf
			ElseIf Frame.Name$="START" Or Frame.Name$="STARTLOCAL"
				SetColor 255,255,255
				DrawImage Im_Buttons,Frame.x1,Frame.y1,2+active
			ElseIf Frame.Name$="ESCAPE" Or Frame.Name$="CREDITS"
				SetColor 255,255,255
				DrawImage Im_Buttons,Frame.x1,Frame.y1,4+active	
			ElseIf Frame.Name$="QUIT"
				SetColor 255,255,255
				DrawImage Im_Buttons,Frame.x1,Frame.y1,0+active
			ElseIf Frame.Name$="HIGHSCORES"
				SetColor 255,255,255
				DrawImage Im_Buttons,Frame.x1,Frame.y1,6+active
			ElseIf Frame.Name$="STARTSERVER"
				SetColor 255,255,255
				DrawImage Im_Buttons,Frame.x1,Frame.y1,8+active
			ElseIf Frame.Name$="JOINGAME"
				SetColor 255,255,255
				DrawImage Im_Buttons,Frame.x1,Frame.y1,10+active
			EndIf
		
		Case 8
			DrawText GetInputAscii(Frame.Name$),Frame.x1+5,Frame.y1+2
		End Select
	Next
	
End Function


'------------------------------------------------------------------------------------- FindFrame
Function Menu_FindFrame( name$ )
	For Frame:T_Frame=EachIn FrameCollection
		If Frame.Name=name$ Then 
			Return True
		EndIf
	Next
	Return False
End Function


'----------------------------------------------------------------------------------- B_AddPlayer
Function Menu_AddPlayer(name$,Comp$,CompId,Team,Hero,Device)
	Name$=Trim$(Name$)

	If (MaxPlayer>=9) Then Return False
		
	For Net_Player=EachIn Net_PlayerCollection
		If Net_Player.Name$=Name$ Then Return False
	Next
	Net_Player=New T_NetPlayer
	Net_Player.Name$=name$
	Net_Player.CompName=Comp$
	Net_Player.CompID=CompId
	Net_Player.Hero=Hero
	Net_Player.Team=Team
	Net_Player.Device=Device
	
	Net_Player.DevCodeLeft1 = InpDeviceCode[0,0]
	Net_Player.DevCodeLeft2 = InpDeviceCode[6,0]
	Net_Player.DevCodeLeft3 = InpDeviceCode[12,0]
	Net_Player.DevCodeLeft4 = InpDeviceCode[18,0]
	
	Net_Player.DevCodeRight1 = InpDeviceCode[1,0]
	Net_Player.DevCodeRight2 = InpDeviceCode[7,0]
	Net_Player.DevCodeRight3 = InpDeviceCode[13,0]
	Net_Player.DevCodeRight4 = InpDeviceCode[19,0]
	
	Net_Player.DevCodeUp1 = InpDeviceCode[2,0]
	Net_Player.DevCodeUp2 = InpDeviceCode[8,0]
	Net_Player.DevCodeUp3 = InpDeviceCode[14,0]
	Net_Player.DevCodeUp4 = InpDeviceCode[20,0]
	
	Net_Player.DevCodeDown1 = InpDeviceCode[3,0]
	Net_Player.DevCodeDown2 = InpDeviceCode[9,0]
	Net_Player.DevCodeDown3 = InpDeviceCode[15,0]
	Net_Player.DevCodeDown4 = InpDeviceCode[21,0]

	Net_Player.DevCodeBomb1 = InpDeviceCode[4,0]
	Net_Player.DevCodeBomb2 = InpDeviceCode[10,0]
	Net_Player.DevCodeBomb3 = InpDeviceCode[16,0]
	Net_Player.DevCodeBomb4 = InpDeviceCode[22,0]

	Net_Player.DevCodePause1 = InpDeviceCode[5,0]
	Net_Player.DevCodePause2 = InpDeviceCode[11,0]
	Net_Player.DevCodePause3 = InpDeviceCode[17,0]
	Net_Player.DevCodePause4 = InpDeviceCode[23,0]

	Net_PlayerCollection.AddLast(Net_Player)
		
	MaxPlayer=MaxPlayer + 1
	
	Return True
End Function


'----------------------------------------------------------------------------------- HandleMouse
Function Menu_HandleMouse()
	xmouse=MouseX()
	ymouse=MouseY()
	
	Mouse_Click$=""


  
	If click_lock > 0
		click_lock = click_lock-1
	Else
		'If MouseHit(1) = 0
		'	first_click = True
	  	'ElseIf MouseHit(1) And ((MilliSecs()-mouse_oldtime) > mouse_time Or first_click) Then
	  	If MouseHit(1) Then
			For Frame = EachIn FrameCollection
				If (xmouse>=Frame.x1) And (xmouse<=Frame.x2) And (ymouse>=Frame.y1) And (ymouse<=Frame.y2)
					If (Frame.locked = 0) Then Mouse_Click$=Frame.Name$
				EndIf				
			Next		
			MouseHitx = xmouse
			MouseHity = ymouse
			'If first_click
			'	mouse_time = 700
			'	first_click = False
			'Else mouse_time = 80
		'EndIf  		
					
		'mouse_oldtime = MilliSecs()
		EndIf
	EndIf
	
	SetColor 255,255,255
	DrawImage Im_Mouse,xmouse,ymouse
	SetColor 100,100,100
	DrawLine 0,ymouse,800,ymouse
	DrawLine xmouse,0,xmouse,600
'	If Net_Type = 1
'		SetColor 202,15,43
'		DrawText "Host",xmouse_host+13,ymouse_host-TextHeight("Host")/2
'		DrawLine xmouse_host,ymouse_host,xmouse_host+10,ymouse_host
'		DrawLine xmouse_host,ymouse_host,xmouse_host+5,ymouse_host+3
'		DrawLine xmouse_host,ymouse_host,xmouse_host+5,ymouse_host-3
'		If(mouseclick_host)
'			mouseclick_host = False	
'			MouseHitx = xmouse_host
'			MouseHity = ymouse_host
'		EndIf
'	EndIf
	
	If Mouse_Click$<>"" Then Menu_HandleEvent(Mouse_Click$)
	
End Function


'------------------------------------------------------------------------------------ HandleEvent
Function Menu_HandleEvent(Event$)

	If Left$(Event,1)="!" Then					' Change MaxItems?
		Local z%=Int(Mid$(Event,2,2))
		If Right$(Event,2)="UP" Then
			If MaxItems[z]=99 Then
				MaxItems[z]=0
			ElseIf MaxItems[z]>=50 Then
				MaxItems[z]=99
			Else
				MaxItems[z]=MaxItems[z]+1
			EndIf
		Else
			If MaxItems[z]<=0 Then
				MaxItems[z]=99
			ElseIf MaxItems[z]>=99
				MaxItems[z]=50
			Else
				MaxItems[z]=MaxItems[z]-1
			EndIf
		EndIf
		PlayWav(WAV_MouseClick,0,0)
		
	ElseIf Left$(Event$,6)="PLAYER" Then			' Kill a Player?

		Local z%=Int(Right$(Event$,1))
		For Net_Player= EachIn Net_PlayerCollection
			If (z=1) And (Net_Player.CompID=Net_MyNetID) Then
'				If Net_Type=2 Then SendNetMsg(9,Event$,Net_MyNetID,0,0)
				If Net_Type<>0 Then
					Local dat$=LSet(Net_Player.CompID,10)
					dat$=dat$+LSet(Net_Player.CompName$,10)
					dat$=dat$+LSet(Net_Player.Name$,40)

					SendNetMsg(11,dat$,Net_MyNetID,0,True)

				EndIf
				PlayWav(WAV_MouseClick,0,0)
				menu_findframe("P_NAME")
				Frame.txt$     = Net_Player.name$
				B_PlayerTeam   = Net_Player.team
				B_PlayerHero   = Net_Player.hero
				B_PlayerDevice = Net_Player.device
				
				InpDeviceCode[0,0] = Net_Player.DevCodeLeft1
				InpDeviceCode[6,0] = Net_Player.DevCodeLeft2
				InpDeviceCode[12,0]= Net_Player.DevCodeLeft3
				InpDeviceCode[18,0]= Net_Player.DevCodeLeft4
	
				InpDeviceCode[1,0] = Net_Player.DevCodeRight1
				InpDeviceCode[7,0] = Net_Player.DevCodeRight2
				InpDeviceCode[13,0]= Net_Player.DevCodeRight3
				InpDeviceCode[19,0]= Net_Player.DevCodeRight4
	
				InpDeviceCode[2,0] = Net_Player.DevCodeUp1
				InpDeviceCode[8,0] = Net_Player.DevCodeUp2
				InpDeviceCode[14,0]= Net_Player.DevCodeUp3
				InpDeviceCode[20,0]= Net_Player.DevCodeUp4
	
				InpDeviceCode[3,0] = Net_Player.DevCodeDown1
				InpDeviceCode[9,0] = Net_Player.DevCodeDown2
				InpDeviceCode[15,0]= Net_Player.DevCodeDown3
				InpDeviceCode[21,0]= Net_Player.DevCodeDown4

				InpDeviceCode[4,0] = Net_Player.DevCodeBomb1
				InpDeviceCode[10,0]= Net_Player.DevCodeBomb2
				InpDeviceCode[16,0]= Net_Player.DevCodeBomb3
				InpDeviceCode[22,0]= Net_Player.DevCodeBomb4

				InpDeviceCode[5,0] = Net_Player.DevCodePause1
				InpDeviceCode[11,0]= Net_Player.DevCodePause2
				InpDeviceCode[17,0]= Net_Player.DevCodePause3
				InpDeviceCode[23,0]= Net_Player.DevCodePause4
				
				SetRenderImage(Null)
				Net_PlayerCollection.Remove(Net_Player,False,False)
				MaxPlayer=MaxPlayer-1
				z=99
				Exit
			EndIf
			z=z-1
		Next
	
	ElseIf Left$(Event,7)="INPCODE" Then					
		PlayWav(WAV_MouseClick,0,0)
		Local i=1
		If Right(Event,5)="RIGHT"
			i=2
		Else If Right(Event,2)="UP"
			i=3
		Else If Right(Event,4)="DOWN"
			i=4
		Else If Right(Event,4)="BOMB"
			i=5
		Else If Right(Event,5)="PAUSE"
			i=6	
		EndIf
			
		Local j=Int(Mid(Event,9,1))
		GetInput	=	(j-1)*6+i
		
	ElseIf Left$(Event,12)="INPUT_DEF_LD" Then					
		PlayWav(WAV_MouseClick,0,0)
		LoadDefaultInput(1,Int(Right(Event,1)))
	ElseIf Left$(Event,12)="INPUT_DEF_SV" Then					
		If SaveDefaultInput(Int(Right(Event,1)))
			PlayWav(WAV_MouseClick,0,0)
		Else
			PlayWav(WAV_MouseError,0,0)
		EndIf	
		
	Else	
		Select Event$
		
			Case "CONFIG_DELETE"
				If ConfigEntryChoosed<>0
					If HandleConfig("Delete")
						PlayWav(WAV_MouseClick,0,0)
					Else
						PlayWav(WAV_MouseError,0,0)
					EndIf
				Else
					PlayWav(WAV_MouseError,0,0)
				EndIf
				
			Case "CONFIG_SAVE"
				If ConfigEntryChoosed<>0
					If HandleConfig("Save")
						PlayWav(WAV_MouseClick,0,0)
					Else
						PlayWav(WAV_MouseError,0,0)
					EndIf
				Else
					PlayWav(WAV_MouseError,0,0)
				EndIf
				
			Case "CONFIG_LOAD"
				If ConfigEntryChoosed<>0
					If HandleConfig("Load")
						PlayWav(WAV_MouseClick,0,0)
					Else
						PlayWav(WAV_MouseError,0,0)
					EndIf
				Else
					PlayWav(WAV_MouseError,0,0)
				EndIf
				
			Case "RESET"
				For Local x=0 To 20				' Set all Items To AUTO
					MaxItems[x]=99
				Next
				PlayWav(WAV_MouseClick,0,0)
			
			Case "GAME_UP"
				Game_Mode=Game_Mode+1
				PlayWav(WAV_MouseClick,0,0)
				If Game_Mode=3 Then Game_Mode=0
	
			Case "GAME_DOWN"
				If Game_Mode=0 Then Game_Mode=3
				Game_Mode=Game_Mode-1
				PlayWav(WAV_MouseClick,0,0)
	
			Case "LEVEL_UP"
				Level=Level+1
				PlayWav(WAV_MouseClick,0,0)
				If Level=3 Then Level=0
	
			Case "LEVEL_DOWN"
				If Level=0 Then Level=3
				Level=Level-1
				PlayWav(WAV_MouseClick,0,0)
	
			Case "WINS_UP"
				WinsNeeded=WinsNeeded+1
				PlayWav(WAV_MouseClick,0,0)
				If WinsNeeded=11 Then WinsNeeded=2
	
			Case "WINS_DOWN"
				If WinsNeeded=2 Then WinsNeeded=11
				WinsNeeded=WinsNeeded-1
				PlayWav(WAV_MouseClick,0,0)
				
			Case "TIME_DOWN"
				If B_Time<=2 Then B_Time=16
				B_Time=B_Time - 1
				PlayWav(WAV_MouseClick,0,0)
	
			Case "TIME_UP"
				B_Time=B_Time + 1
				PlayWav(WAV_MouseClick,0,0)
				If B_Time=16 Then B_Time=2
				
			Case "SHOP"
				Shop_On=Not Shop_On
				PlayWav(WAV_MouseClick,0,0)
				If Wheel_On Then Wheel_On=False
				
			Case "SHRINKING"	
				PlayWav(WAV_MouseClick,0,0)
				Menu_Shrinking_On=Not Menu_Shrinking_On
	
			Case "MUSIC"	
				PlayWav(WAV_MouseClick,0,0)
				Music_On=Not Music_On
			
			Case "MUSICVOLUME"	
				PlayWav(WAV_MouseClick,0,0)
				Menu_FindFrame(event$)
				musicvolume = (Float(xmouse)-Frame.x1)/(Frame.x2-Frame.x1-2)
			
			Case "ALARMVOLUME"	
				PlayWav(WAV_MouseClick,0,0)
				Menu_FindFrame(event$)
				alarmvolume = (Float(xmouse)-Frame.x1)/(Frame.x2-Frame.x1-2)
					
	    Case "PITCH"	
				PlayWav(WAV_MouseClick,0,0)
				Pitch_On=Not Pitch_On
			
			Case "VIDEO"	
				PlayWav(WAV_MouseClick,0,0)
				Video_On=Not Video_On
				
			Case "ALARM"	
				PlayWav(WAV_MouseClick,0,0)
				Menu_Alarm_On=Not Menu_Alarm_On
				
			Case "SPECIAL"
				PlayWav(WAV_MouseClick,0,0)
				Special_On=Not Special_On
	
			Case "WHEEL"
				If Shop_On Then
					Wheel_On=Not Wheel_On
					PlayWav(WAV_MouseClick,0,0)
				Else
					PlayWav(WAV_MouseError,0,0)
				EndIf
			
			Case "ADD_PLAYER"
				Cursor_Mode=0
				Menu_FindFrame("P_NAME")
				If Menu_AddPlayer(Frame.Txt$,Net_MyName$,Net_MyNetId,B_PlayerTeam,B_PlayerHero,B_PlayerDevice) Then
					
					Local dat$=LSet(Net_Player.CompID,10)
					dat$=dat$+LSet(Net_Player.CompName$,10)
					dat$=dat$+LSet(Net_Player.Name$,40)
					dat$=dat$+LSet(Net_Player.Team,1)
					dat$=dat$+LSet(Net_Player.Device,1)
					dat$=dat$+LSet(Im_Player[Net_Player.Hero].File$,30)
					If Net_Type<>0 Then	SendNetMsg(10,Dat$,Net_MyNetID,0,True)
					
					Local nr 			=  Int(Right$(Frame.Txt$,1))
					Local lenght 	=  Len(Frame.Txt$)
					If nr>0 And nr<=9 Then
						If nr = 9 Then nr = 0
						lenght = lenght-1
					EndIf					
					Frame.Txt$=Left$(Frame.Txt$,lenght)+(nr+1)
					PlayWav(WAV_MouseClick,0,0)
					
				Else
					PlayWav(WAV_MouseError,0,0)
				EndIf
	
	    Case "GET_JOY"
				PlayWav(WAV_MouseClick,0,0)
				GetJoy=True
				
			Case "P_NAME"
				If Cursor_Mode<>1
					PlayWav(WAV_MouseClick,0,0)
					Cursor_Mode=1
				EndIf
				
			Case "P_TEAM_UP"
				PlayWav(WAV_MouseClick,0,0)
				B_PlayerTeam=B_PlayerTeam + 1
				If B_PlayerTeam=4 Then B_PlayerTeam=0
	
			Case "P_TEAM_DOWN"
				If B_PlayerTeam=0 Then B_PlayerTeam=4
				PlayWav(WAV_MouseClick,0,0)
				B_PlayerTeam=B_PlayerTeam - 1
	
			Case "P_HERO_UP"
				PlayWav(WAV_MouseClick,0,0)
				B_PlayerHero=B_PlayerHero + 1
				If B_PlayerHero>MaxPlayerImage Then B_PlayerHero=0
	
			Case "P_HERO_DOWN"
				PlayWav(WAV_MouseClick,0,0)
				If B_PlayerHero=0 Then B_PlayerHero=MaxPlayerImage+1
				B_PlayerHero=B_PlayerHero - 1
	
			Case "P_DEVICE_UP"
				PlayWav(WAV_MouseClick,0,0)
				B_PlayerDevice=B_PlayerDevice + 1
				If B_PlayerDevice = 1
					LoadDefaultInput(0)
				ElseIf B_PlayerDevice>=10
					B_PlayerDevice=0
					LoadDefaultInput(0)
				EndIf
	
			Case "P_DEVICE_DOWN"
				PlayWav(WAV_MouseClick,0,0)
				B_PlayerDevice=B_PlayerDevice - 1
				If B_PlayerDevice=0
					LoadDefaultInput(0)
				ElseIf B_PlayerDevice<0
					B_PlayerDevice=9
					LoadDefaultInput(0)
				EndIf
				
				
			Case "CONFIG_UP"
				If ConfigEntryOffset<=0 Then
					PlayWav(WAV_MouseError,0,0)
				Else
					ConfigEntryOffset = ConfigEntryOffset-1
					PlayWav(WAV_MouseClick,0,0)
				EndIf
				
			Case "CONFIG_DOWN"
				If ConfigEntryOffset>=C_MaxConfigs-C_MaxConShown Then
					PlayWav(WAV_MouseError,0,0)
				Else
					ConfigEntryOffset = ConfigEntryOffset+1
					PlayWav(WAV_MouseClick,0,0)
				EndIf
			
			Case "CONFIG_BAR"
				PlayWav(WAV_MouseClick,0,0)
	      Menu_FindFrame(event$)
				Local FrameLenght# = (Frame.y2-1)-(Frame.y1+1)
				Local BarLenght# = FrameLenght#/(C_MaxConfigs/Float(C_MaxConShown))
					
				ConfigEntryOffset = (ymouse-(Frame.y1+BarLenght#/2))/(FrameLenght#-BarLenght#)*(C_MaxConfigs-C_MaxConShown)
				If ConfigEntryOffset<0 Then
					ConfigEntryOffset=0
				ElseIf ConfigEntryOffset > (C_MaxConfigs-C_MaxConShown)
					ConfigEntryOffset=(C_MaxConfigs-C_MaxConShown)
				EndIf
				
			Case "NETCHAT"
				If Cursor_Mode<>0
					PlayWav(WAV_MouseClick,0,0)
					Cursor_Mode=0
				EndIf	
		End Select
	EndIf
	
	If Left$(Event$,7)="CONFIG-" Then
		If ConfigEntryChoosed <> Int(Right$(Event$,1))	
			ConfigEntryChoosed = Int(Right$(Event$,1))
			PlayWav(WAV_MouseClick,0,0)
			menu_findframe("CONFIG-"+ConfigEntryChoosed)
			Frame.txt$=Array_Configs$[ConfigEntryChoosed+ConfigEntryOffset-1]
			Cursor_Mode = 3
		EndIf
	Else
		ConfigEntryChoosed = 0	
	EndIf
	
	
	If Net_Type=2 Then NET_Broadcast("GAMEDATA")

End Function


'---------------------------------------------------------------------------------- PrintPlayers
Function Menu_PrintPlayers(nr,xpos,ypos)

	If nr >= Net_PlayerCollection.Count() Then Return
	Net_Player = T_NetPlayer(Net_PlayerCollection.ValueAtIndex(nr))
	If Net_Player <> Null
		If Net_Player.CompId=Net_MyNetID Then DrawText "*",xpos+2,ypos-3
		DrawText Net_Player.Name$,xpos+12,ypos-3
		DrawText Net_Player.CompName$,xpos+192,ypos-3
		DrawText Array_Team$[Net_Player.Team],xpos+259,ypos-3
		DrawText Im_Player[Net_Player.Hero].Name$,xpos+325,ypos-3
		DrawText Array_Device$[Net_Player.Device],xpos+437,ypos-3
	EndIf

End Function


'------------------------------------------------------------------------------------- PrintItem
Function Menu_PrintItem(x,y,z)
	If MaxItems[z]=99 Then
		DrawText "auto",x,y
	Else
		DrawText MaxItems[z],x,y
	EndIf
End Function

'------------------------------------------------------------------------------------- DrawBombs
Function Menu_DrawBombs(action$,action2$="")

	If action = "init" Then 'Create Bomb Data
	
		'Blue
		MenuBlue  = New T_MenuBlue
		MenuBlue.posx  = -20
		MenuBlue.posy  = Rand(C_ScreenY)
		MenuBlue.frame = 0
		MenuBlue.timer = MilliSecs()
		MenuBlue.explode  = 0
		MenuBlue.want_explode  = 0
		
		SetMaskColor 0,128,0
		MenuBlue.Image = LoadAnimImage("gfx/menu_blue.png",25, 25,0,8)
		MidHandleImage MenuBlue.Image
		SetMaskColor 0,0,0
		
		MenuBlue.Sound = LoadSound("Player.blue.ogg")
		
		'Red Bomb
		MenuRedBomb  = New T_MenuRedBomb
		MenuRedBomb.posx  = -30
		MenuRedBomb.posy  = Rand(C_ScreenY)
		MenuRedBomb.speedx= 2
		MenuRedBomb.speedy= 0
		MenuRedBomb.accx  = 0
		MenuRedBomb.accy  = 0
		MenuRedBomb.anim  = I_Bomb2Right
		MenuRedBomb.timer = MilliSecs()
		MenuRedBomb.explode  	= 0	
		
		Im_MenuRedBombExplode = LoadAnimImage("gfx/explosion 150x150x19.png",150,150,0,19)
	  MidHandleImage   Im_MenuRedBombExplode
	  
		'Bombs
		For Local x=0 To C_MaxMenuBombs-1
			MenuBomb[x] = New T_MenuBomb
			MenuBomb[x].posx  = Rand(C_ScreenX)
			MenuBomb[x].posy  = Rand(C_ScreenY)
			MenuBomb[x].frame = Rand(7)
			MenuBomb[x].dist  = ((6) * (1-1.04^-x))  +1
		Next
		
		SetMaskColor 0,128,0
		Im_MenuBomb = LoadAnimImage("gfx/menubombs.png",33,33,0,56)
		MidHandleImage Im_MenuBomb
		SetMaskColor 0,0,0
		
		Im_MenuBombExplode[0] = LoadAnimImage("gfx/explosion 150x150x19.png",150,150,0,19)
		Im_MenuBombExplode[1] = LoadAnimImage("gfx/explosion 120x120x19.png",120,120,0,19)
		Im_MenuBombExplode[2] = LoadAnimImage("gfx/explosion 90x90x19.png",   90, 90,0,19)
		Im_MenuBombExplode[3] = LoadAnimImage("gfx/explosion 60x60x19.png",   60, 60,0,19)
		Im_MenuBombExplode[4] = LoadAnimImage("gfx/explosion 45x45x19.png",   45, 45,0,19)
		Im_MenuBombExplode[5] = LoadAnimImage("gfx/explosion 30x30x19.png",   30, 30,0,19)
		Im_MenuBombExplode[6] = LoadAnimImage("gfx/explosion 15x15x19.png",   15, 15,0,19)
		
		For Local x=0 To 6
			MidHandleImage Im_MenuBombExplode[x]
		Next
		
		BombSound    = LoadSound("sfx/implosion.ogg")
		BombSoundRed = LoadSound("sfx/redexplode.ogg")
		
		'Mousepointer
		SetMaskColor(255,255,255)
		Im_MousePointer		    = CreateImage(1,1,1,MASKEDIMAGE)
		SetMaskColor(0,0,0)
		


	ElseIf action = "update"
	
			
		'Blue
		Local draw_blue = True
		For Local x = C_MaxMenuBombs-1 To 0 Step -1	
			
			If draw_blue = True And MenuBomb[x].dist = 3 And MenuBlue.timer +50000 < MilliSecs() Then
				draw_blue = False
				
				If MenuBlue.want_explode
					If ChannelPlaying (MenuBlue.SoundID) = False
						MenuBlue.frame    = 0
						MenuBlue.explode  = True
						MenuBlue.want_explode  = False
						MenuBlue.SoundID=PlaySound (BombSound)
					EndIf	
				EndIf
				
				If MenuBlue.explode
					DrawImage Im_MenuBombExplode[3],MenuBlue.posx,MenuBlue.posy,MenuBlue.frame
				Else
					DrawImage MenuBlue.Image, MenuBlue.posx,MenuBlue.posy,MenuBlue.frame
				EndIf
				
				If MenuBlue.posx > C_ScreenX + 20 Or MenuBlue.frame >= 18 Then
					MenuBlue.posx 		= -20
					MenuBlue.posy 		= Rand(C_ScreenY)
			    MenuBlue.frame		= 0
			    MenuBlue.timer    = MilliSecs()
			    MenuBlue.explode  = 0
			    MenuBlue.want_explode  = 0
				Else
					MenuBlue.posx  = MenuBlue.posx  + 1.7
				EndIf
								
			EndIf
		  
			If MenuBomb[x].explode
				DrawImage Im_MenuBombExplode[MenuBomb[x].dist-1],MenuBomb[x].posx,MenuBomb[x].posy,MenuBomb[x].frame
			Else
			  If action2<>"explodeallupdate" Then
				DrawImage Im_MenuBomb,MenuBomb[x].posx,MenuBomb[x].posy,MenuBomb[x].frame+(MenuBomb[x].dist-1)*8
			  EndIf
			EndIf
		  If MenuBomb[x].dist = 7 Then
				MenuBomb[x].posx = MenuBomb[x].posx + 0.15
			Else
				MenuBomb[x].posx = MenuBomb[x].posx + 2.0/MenuBomb[x].dist
			EndIf
      If MenuBomb[x].posx > C_ScreenX + 70 Or MenuBomb[x].frame >= 18 Then
				MenuBomb[x].posx 		= Rand(-40,-100)
				MenuBomb[x].posy 		= Rand(C_ScreenY)
		    MenuBomb[x].frame		= Rand(7)
		    MenuBomb[x].explode = False
			EndIf				
		Next

		'Red
		If MenuRedBomb.timer +40000 < MilliSecs()
			If MenuRedBomb.explode
				SetScale 2,2
				DrawImage Im_MenuRedBombExplode,MenuRedBomb.posx,MenuRedBomb.posy,MenuRedBomb.Anim
				SetScale 1,1
				MenuRedBomb.speedx=0
				MenuRedBomb.speedy=0
			Else
		  	If action2<>"explodeallupdate" Then
				SetMaskColor 43,108,3
				DrawImage Im_Items,MenuRedBomb.posx,MenuRedBomb.posy,Anim_Items[MenuRedBomb.anim].Frame
				SetMaskColor 0,0,0
			EndIf
			EndIf
			Local diffx# = xmouse - MenuRedBomb.posx
			Local diffy# = ymouse - MenuRedBomb.posy
			Local abstand# = Sqr(diffx^2 + diffy^2)
			If abstand < 50 And abstand <>0
				MenuRedBomb.accx = MenuRedBomb.accx - 0.005*(diffx/abstand*(50-abstand))
				MenuRedBomb.accy = MenuRedBomb.accy - 0.005*(diffy/abstand*(50-abstand))
			Else
				MenuRedBomb.accx = 0
				MenuRedBomb.accy = 0
			EndIf
			MenuRedBomb.speedx = MenuRedBomb.speedx + MenuRedBomb.accx
			MenuRedBomb.speedy = MenuRedBomb.speedy + MenuRedBomb.accy
			
			MenuRedBomb.posx = MenuRedBomb.posx + MenuRedBomb.speedx
			MenuRedBomb.posy = MenuRedBomb.posy + MenuRedBomb.speedy
			
	    If MenuRedBomb.posx > C_ScreenX + 100 Or MenuRedBomb.posx < -100 Or MenuRedBomb.posy > C_ScreenY + 100 Or MenuRedBomb.posy < -100 Or (MenuRedBomb.Anim >= 18 And MenuRedBomb.explode = True) Then
					MenuRedBomb.posx  = -30
					MenuRedBomb.posy  = Rand(C_ScreenY)
					MenuRedBomb.speedx= 2
					MenuRedBomb.speedy= 0
					MenuRedBomb.accx  = 0
					MenuRedBomb.accy  = 0
					MenuRedBomb.timer = MilliSecs()
					MenuRedBomb.explode  	= 0
					MenuRedBomb.anim  = I_Bomb2Right
			EndIf
		EndIf		
		

    If MouseHitx <> -1 Or action2="explodeall" Then
			For Local x = 0 To C_MaxMenuBombs-1
				If MenuBomb[x].explode = 0
					If (MouseHitx < MenuBomb[x].posx+15  And MouseHitx > MenuBomb[x].posx-15  And	MouseHity < MenuBomb[x].posy+15  And 	MouseHity > MenuBomb[x].posy-15) Or action2="explodeall" Then
				  	If ImagesCollide(Im_MenuBomb,Int(MenuBomb[x].posx),Int(MenuBomb[x].posy),Int(MenuBomb[x].frame+(MenuBomb[x].dist-1)*8),Im_MousePointer,Int(MouseHitx),Int(MouseHity),0)  Or action2="explodeall"
							MenuBomb[x].frame    = 0
	      			MenuBomb[x].explode  = True
							If action2<>"explodeall" Then
								BombSoundID=AllocChannel()
								CueSound(BombSound, BombSoundID)
			      				SetChannelVolume BombSoundID,1.0/(MenuBomb[x].dist)
								ResumeChannel(BombSoundID)
								Exit
							EndIf
						EndIf
					EndIf
				EndIf
			Next
			If MenuBlue.explode = 0 And MenuBlue.want_explode = 0
				If action2<>"explodeall"
					If ImagesCollide(MenuBlue.Image,Int(MenuBlue.posx),Int(MenuBlue.posy),Int(MenuBlue.frame),Im_MousePointer,Int(MouseHitx),Int(MouseHity),0)  Or action2="explodeall"
      			MenuBlue.want_explode  = True
						MenuBlue.SoundID=PlaySound (MenuBlue.Sound)
					EndIf
				Else
				 	MenuBlue.explode=True
				 	MenuBlue.frame    = 0
				EndIf
			EndIf
			If MenuRedBomb.explode = 0
				If Sqr((MenuRedBomb.posx -MouseHitx)^2 + (MenuRedBomb.posy -MouseHity)^2) < 15 Or action2="explodeall"
						MenuRedBomb.explode  = True
						MenuRedBomb.Anim		 = 0
						If action2<>"explodeall" Then
							PlaySound BombSoundRed
							wobblescreen_cnt = 120
						EndIf						
				EndIf
			EndIf			
		MouseHitx = -1
		EndIf	

		'Frames				
		If bomb_frametimer+60 < MilliSecs()
			bomb_frametimer = MilliSecs()
			'Bombs
			For Local x = 0 To C_MaxMenuBombs-1
				MenuBomb[x].frame = MenuBomb[x].frame +1
				If MenuBomb[x].frame >= 8 And MenuBomb[x].explode = False Then MenuBomb[x].frame = 0
			Next
			'Blue
			MenuBlue.frame = MenuBlue.frame+1
			If MenuBlue.frame >= 8 And MenuBlue.explode = False Then MenuBlue.frame = 0
			
			'Red Bomb
			If MenuRedBomb.explode
				If MenuRedBomb.anim < 18
					MenuRedBomb.anim = MenuRedBomb.anim+1
				EndIf
			Else
				MenuRedBomb.anim = Anim_Items[MenuRedBomb.anim].NextItem
			EndIf
		EndIf
		
	ElseIf action="cleanup"
		Im_MenuBomb = Null
		For Local x = 0 To 7
			Im_MenuBombExplode[x] = Null
		Next
		Im_MenuRedBombExplode = Null
		MenuBlue.Image = Null
		Im_MousePointer = Null
		BombSound = Null
		BombSoundRed = Null
		MenuBlue.Sound = Null
		For Local x=0 To C_MaxMenuBombs-1
			MenuBomb[x] = Null
		Next
		MenuBlue = Null
		MenuRedBomb = Null
	EndIf
End Function	
	
	
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
Function Shop_Shop()


	ShopPlayer=Player.Nr

	Player.X=400
	Player.Y=200
	Mouse_Click$=""
	gSubtract=0
	
	Im_Image=LoadImage("gfx/Shop2.png")
	SetImageFont Font_24
	SetColor 255,255,255
	SetRenderImage(Null)

	Menu_CreateFrame(650,20,710,80,"START","")

	Menu_CreateFrame(50,100,83,133,"FIRE","")
	Menu_CreateFrame(50,150,83,183,"FIST","")
	Menu_CreateFrame(50,200,83,233,"BOMB","")
	Menu_CreateFrame(50,250,83,283,"KICKIT","")
	Menu_CreateFrame(50,300,83,333,"SUPERMAN","")

	Menu_CreateFrame(666,100,700,133,"SPEED","")
	Menu_CreateFrame(666,150,700,183,"GHOST","")
	Menu_CreateFrame(666,200,700,233,"CONTROLLER","")
	Menu_CreateFrame(666,250,700,283,"TIMEBOMB","")
	Menu_CreateFrame(666,300,700,333,"YINYANG","")
	
	Menu_CreateFrame( 20,520, 60,570,"PLAYER1","")
	Menu_CreateFrame(110,520,150,570,"PLAYER2","")
	Menu_CreateFrame(200,520,240,570,"PLAYER3","")
	Menu_CreateFrame(290,520,330,570,"PLAYER4","")
	Menu_CreateFrame(380,520,420,570,"PLAYER5","")
	Menu_CreateFrame(470,520,510,570,"PLAYER6","")
	Menu_CreateFrame(560,520,600,570,"PLAYER7","")
	Menu_CreateFrame(650,520,690,570,"PLAYER8","")
	Menu_CreateFrame(740,520,780,570,"PLAYER9","")

	
	Local Font:TImageFont=LoadImageFont("font/ComicRelief-Regular.ttf",11,SMOOTHFONT)
	SetImageFont Font


  
	FlushKeys
	While (Mouse_Click$<>"START" Or (gSubtract>0)) And (Not KeyHit(KEY_ESCAPE))

  	SetColor 255,255,255
		DrawBlock Im_Image,0,0
    'update_fire()
    
		Menu_DrawFrames()
		
		For Local z=0 To MaxPlayer-1
			If z+1<>Player.Nr Then
				For Local P:T_Player=EachIn PlayerCollection
					If P.Nr=Z+1 Then 
						DrawImage Im_Player[P.Image].Image,40+(z*90),540,0
						DrawText P.Name$,40+(z*90)-TextWidth(P.Name$)/2,567
						DrawText P.Coins,40+(z*90)-TextWidth(P.Coins)/2,582
						Exit
					EndIf
				Next
			EndIf
		Next

		Local fy#=0								' Draw Coins !
		Local fH#=0
		While Player.Coins>fY
			fH#=fH+1
			fy#=(fH / 2)*(fH+1)
		Wend
		Local Z=fH'3

		fY#=0
		fH#=0
		Local q=Player.Coins
		SetMaskColor 43,108,3
		While fH<=Z
			Local F=Z-fH
			For Local x=1 To F
				If q>0 Then 
					DrawImage Im_Items,383-(F*(C_ItemX/2))+(x*C_ItemX),460-(fH*C_ItemY),98
					q=q-1
				EndIf
			Next
			fH#=fH+1
			fy#=(fH / 2)*(fH+1)
		Wend
		SetMaskColor 0,0,0
		
		DrawImage Im_Player[Player.Image].Image,400,100,0
		DrawText Player.Name$,400-TextWidth(Player.Name$)/2,50
					
		Shop_HandleCursor()

		Shop_HandleIO()
		SCREENSHOT()


		Flip True'Net_Type<>1

		If gSubtract>1 Then
			PlayWav(Wav_PUp_Coin,0,0)
			Player.Coins=Player.Coins-1
			If Net_Type=2 Then 
				NET_Broadcast("SHOPDATA")
				NET_Broadcast("PLAYERS")
			EndIf
		EndIf
		If gSubtract>0 Then
			gSubtract=gSubtract-1
			'Sleep(300)
		EndIf
		
'		If KeyDown(KEY_ESCAPE) Then 
'			Mouse_Click$="START"
'			If Net_Type<>0 Then	SendNetMsg(99,"START",Net_MyNetID)
'		EndIf
		
		If Player.Coins=0 Then Mouse_Click$="START"
		
	Wend

	PlayWav(WAV_MouseClick,0,0)
	

	
	FrameCollection.Clear()					' remove frames

	Im_Image = Null
	Font = Null

End Function

'------------------------------------------------------------------------------------------ Shop
Function Shop_Joiner()

	SetStatus(C___SHOP)
	If Wheel_On=False
  	Playsong("music/other/spring_jump.ogg")
	EndIf
	
	Mouse_Click$=""

	Im_Image=LoadImage("gfx/Shop2.png")
	SetImageFont Font_24
	SetColor 255,255,255
	SetRenderImage(Null)

	Local Font:TImageFont=LoadImageFont("font/ComicRelief-Regular.ttf",11,SMOOTHFONT)
	SetImageFont Font

	While (GameStatus=C___SHOP)

		DrawBlock Im_Image,0,0

		Menu_DrawFrames()

		Player=Null
		For Player=EachIn PlayerCollection
			If Player.Nr=ShopPlayer Then Exit
		Next

		If Player<>Null Then

			SetColor 255,255,255
			DrawImage Im_Player[Player.Image].Image,400,50,0
			DrawText Player.Name$,400-TextWidth(Player.Name$)/2,90

			For Local z=0 To MaxPlayer-1
				If z+1<>Player.Nr Then
					For Local P:T_Player=EachIn PlayerCollection
						If P.Nr=Z+1 Then 
							DrawImage Im_Player[P.Image].Image,40+(z*90),540,0
							DrawText P.Name$,40+(z*90)-TextWidth(P.Name$)/2,567
							DrawText P.Coins,40+(z*90)-TextWidth(P.Coins)/2,582
							Exit
						EndIf
					Next
				EndIf
			Next

			Local fy#=0								' Draw Coins !
			Local fH#=0
			While Player.Coins>fY
				Local fH#=fH+1
				Local fy#=(fH / 2)*(fH+1)
			Wend
			Local Z=fH'3
	
			fY#=0
			fH#=0
			Local q=Player.Coins
			SetMaskColor 43,108,3
			While fH<=Z
				Local F=Z-fH
				For Local x=1 To F
					If q>0 Then 
						DrawImage Im_Items,383-(F*(C_ItemX/2))+(x*C_ItemX),460-(fH*C_ItemY),98
						q=q-1
					EndIf
				Next
				fH#=fH+1
				fy#=(fH / 2)*(fH+1)
			Wend
			SetMaskColor 0,0,0
				
			Shop_HandleCursor()

		EndIf
		
		Shop_HandleIO()

		Flip False'Net_Type=0
		WaitTimer(Timer)

	Wend

	PlayWav(WAV_MouseClick,0,0)

	Playsong("")	
	
	FrameCollection.Clear()					' remove frames

	Im_Image = Null
	Font = Null

	ShopPlayer=0

End Function


'----------------------------------------------------------------------------------- HandleInput
Function Shop_HandleCursor()

	If gSubtract<>0 Then Return
	
	If Net_Type<>1 Then				' Host ?
		If (Player.Keys & (1 Shl 0)) Then 
			Player.y = Player.y - Player.yy
			If Player.yy<10 Then Player.yy=Player.yy + 1
		Else
			If (Player.Keys & (1 Shl 2)) Then 
				Player.y = Player.y + Player.yy
				If Player.yy<10 Then Player.yy=Player.yy + 1
			Else
				Player.yy=0
			EndIf
		EndIf

		If (Player.Keys & (1 Shl 1)) Then 
			Player.x = Player.x + Player.xx
			If Player.xx<10 Then Player.xx=Player.xx + 1
		Else
			If (Player.Keys & (1 Shl 3)) Then 
				Player.x = Player.x - Player.xx
				If Player.xx<10 Then Player.xx=Player.xx + 1
			Else
				Player.xx=0
			EndIf
		EndIf
	
		If Player.x>C_ScreenX Then Player.X=C_ScreenX
		If Player.x<0 Then Player.X=0
		If Player.y>C_ScreenY Then Player.Y=C_ScreenY
		If Player.y<0 Then Player.Y=0


		Local x=Player.X
		Local y=Player.Y
		Local B=Player.Keys & (1 Shl 4)
	
		If Mouse_Click$<>"" Then
			If Left$(Mouse_Click$,1)<>" " Then Mouse_Click$=""
		EndIf
	
		If B Then
			For Frame = EachIn FrameCollection
				If (x>=Frame.x1) And (x<=Frame.x2) And (y>=Frame.y1) And (y<=Frame.y2) Then Mouse_Click$=Frame.Name$
			Next
		EndIf

		SetColor 255,255,255
		DrawImage Im_Mouse,x,y
		SetColor 100,100,100
		DrawLine 0,y,800,y
		DrawLine x,0,x,600

		If Mouse_Click$<>"" Then Mouse_Click$=" "+Trim$(Mouse_Click$)
		If (B=0) And (Mouse_Click$<>"") Then
			Mouse_Click$=Trim$(Mouse_Click$)
		EndIf
	
		Select Mouse_Click$
			Case "BOMB"									' PowerUp - Bomb
				If Player.Coins>=2 Then
					gSubtract=2
					If Player.BombKind<>0 Then
						Player.BombKind=0
						Player.TimeBomb=0
					EndIf
					PlayWav(Wav_PUp_Bomb,0,Player.X)
					Player.Bombs = Player.Bombs + 1
				EndIf

			Case "FIRE"									' PowerUp - Fire
				If Player.Coins>=1 Then
					gSubtract=1
					PlayWav(Wav_PUp_Fire,0,Player.X)
					Player.Fire = Player.Fire + 1
				EndIf

			Case "SPEED"								' PowerUp - Speed
				If Player.Coins>=3 Then
					gSubtract=3
					If Player.Speed<Player_MaxSpeed Then
						PlayWav(Wav_PUp_Speed,0,Player.X)
						Player.Speed = Player.Speed + 1
					EndIf
				EndIf

			Case "KICKIT"								' PowerUp - KickBomb
				If Player.Coins>=2 Then
					gSubtract=2
					Player.CanKickBombs=(Player.CanKickBombs*19)+1
					PlayWav(Wav_PUp_KickBomb,0,Player.X)
				EndIf

			Case "TIMEBOMB"								' PowerUp - TimeBomb
				If Player.Coins>=4 Then
					gSubtract=4
				If Player.BombKind<>1 Then
					Player.BombKind=1
					Player.TimeBomb=0
				EndIf
				PlayWav(Wav_PUp_TimeBomb,0,Player.X)
			EndIf

			Case "YINYANG"								' PowerUp - YinYang
				If Player.Coins>=5 Then
					gSubtract=5
					Player.YinYang=1
					Player.YinYangAnimTimer=0
					Player.YinYangFrame=0
					PlayWav(Wav_PUp_YinYang,0,Player.X)
				EndIf

			Case "FIST"									' PowerUp - Fist
				If Player.Coins>=1 Then
					gSubtract=1
					If Player.Fisttimer=0 Then 
						Player.FistTimer = 200
					Else
						Player.FistTimer = Player.FistTimer + 100
					EndIf
					PlayWav(Wav_PUp_Fist,0,Player.X)
				EndIf

			Case "GHOST"								' PowerUp - Ghost
				If Player.Coins>=3 Then
					gSubtract=3
					Player.YinYang=0
					Player.YinYangAnimTimer=0
					Player.YinYanGFrame=0
					Player.Ghost=141
					Player.GhostFrame=0
					PlayWav(Wav_PUp_Ghost,0,Player.X)
				EndIf

			Case "CONTROLLER"							' PowerUp - Controller
				If Player.Coins>=4 Then
					gSubtract=4
					Player.BombKind=2
					Player.TimeBomb=0
					PlayWav(Wav_PUp_ControlBomb,0,Player.X)
				EndIf

			Case "SUPERMAN"								' PowerUp - Superman
				If Player.Coins>=2 Then
					gSubtract=2
					Player.CanPushWalls=(Player.CanPushWalls*20)+1
					PlayWav(Wav_PUp_Superman,0,Player.X)
				EndIf
		
			Default
				If Player.Coins>0 Then 
					If Left$(Mouse_Click$,6)="PLAYER" Then	' Trade Coins
						Local z%=Int(Right$(Mouse_Click$,1))
						If z<>Player.Nr Then
							For Local P:T_Player=EachIn PlayerCollection
								If P.Nr=z Then
									P.Coins=P.Coins+1
									Player.Coins=Player.Coins-1
									PlayWav(Wav_PUp_Coin,0,0)
									gTraded=True
								EndIf
							Next
						EndIf
					EndIf
				EndIf
		End Select
		If gSubtract<>0 Then gSubtract = gSubtract + 1

	EndIf

	If Net_Type=1 Then						' JOINER
		Local x=Player.X
		Local y=Player.Y
		Local B=Player.Keys & (1 Shl 4)
		SetColor 255,255,255
		DrawImage Im_Mouse,x,y
		SetColor 100,100,100
		DrawLine 0,y,800,y
		DrawLine x,0,x,600
	EndIf
	
End Function


'----------------------------------------------------------------------------------- HandleIO
Function Shop_HandleIO()

	NET_Listen()
	
	Net_Counter=Net_Counter + 1
	If Net_Counter<3 Then Return		'3
	Net_Counter=0

    If Player<>Null Then
		If Player.NetID=Net_MyNetID Then 			' Local PLAYER ?
			Player.Keys=GetDevice("SHOP")			' get Input
			If Net_Type=1 Then 						' JOINER
				Local dat$=LSet$(Player.Nr,2)				' build NetString
				dat$=dat$+LSet$(Player.Keys,3)
				SendNetMsg(50,Dat$,Net_MyNetID,Net_HostID,False) ' Send Keycodes To HOST
			EndIf
		EndIf
	EndIf

	If Net_Type=2 Then							' HOST ?
		NET_Broadcast("SHOPDATA")
		NET_Broadcast("PLAYERS")
	EndIf

End Function






'----------------------------------------------------------------------------------- Menu_Create
Function Menu_Create(menu$)
	Local x
	If Net_Type = 1
		x=1
	Else
		x=0
	EndIf
	Select menu
	Case "Network"
		Menu_CreateFrame(632,566,702,592,"ESCAPE","",7)
		Menu_CreateFrame(545,566,615,592,"QUIT","",7)
		Menu_CreateFrame(704,156,794,180,"ADD_PLAYER","Add Player",4)
		Menu_CreateFrame(538,156,603,180,"GET_JOY","GetJoy",4)
		Menu_CreateFrame(611,156,696,180,"INP_CONFIG","JoyConfig",4)
		Menu_CreateFrame(615,31,784,56,"P_NAME",B_PlayerName$,7,0,-52)
		Menu_CreateFrame(545,520,780,547,"NETCHAT","",7)
		Menu_CreateFrame(615,58      ,612+16,58+7    ,"P_HERO_UP","Hero",2,0,-52)
		Menu_CreateFrame(615,58+10+1 ,612+16,58+20-2 ,"P_HERO_DOWN","",3)
		Menu_CreateFrame(615,58+20+7 ,612+16,58+30+4 ,"P_TEAM_UP","Team",2,0,-52)
		Menu_CreateFrame(615,58+30+8 ,612+16,58+40+5 ,"P_TEAM_DOWN","",3)
		Menu_CreateFrame(615,58+40+14,612+16,58+50+11,"P_DEVICE_UP","Input",2,0,-52)
		Menu_CreateFrame(615,58+50+15,612+16,58+60+12,"P_DEVICE_DOWN","",3)
	
	  Menu_CreateFrame(784,194      ,797,201    ,"CONFIG_UP","",2)
	  Menu_CreateFrame(784,353      ,797,360    ,"CONFIG_DOWN","",3)
	  Menu_CreateFrame(784,207      ,797,347,"CONFIG_BAR","",6)
	  
	  Menu_CreateFrame(538,340,538+59,340+20,"CONFIG_DELETE","Delete",4)
	  Menu_CreateFrame(684,340,684+42,340+20,"CONFIG_LOAD","Load",4)
	  Menu_CreateFrame(734,340,734+42,340+20,"CONFIG_SAVE","Save",4)
	  Menu_CreateFrame(540,190+(24*1),760,210+(24*1),"CONFIG-1","",7)
	  Menu_CreateFrame(540,190+(24*2),760,210+(24*2),"CONFIG-2","",7)
	  Menu_CreateFrame(540,190+(24*3),760,210+(24*3),"CONFIG-3","",7)
	  Menu_CreateFrame(540,190+(24*4),760,210+(24*4),"CONFIG-4","",7)
	  Menu_CreateFrame(540,190+(24*5),760,210+(24*5),"CONFIG-5","",7)
	
		Menu_CreateFrame(8, 48+(24*0),530, 68+(24*0),"PLAYER_1","",7)
		Menu_CreateFrame(8, 48+(24*1),530, 68+(24*1),"PLAYER_2","",7)
		Menu_CreateFrame(8, 48+(24*2),530, 68+(24*2),"PLAYER_3","",7)
		Menu_CreateFrame(8, 48+(24*3),530, 68+(24*3),"PLAYER_4","",7)
		Menu_CreateFrame(8, 48+(24*4),530, 68+(24*4),"PLAYER_5","",7)
		Menu_CreateFrame(8, 48+(24*5),530, 68+(24*5),"PLAYER_6","",7)
		Menu_CreateFrame(8, 48+(24*6),530, 68+(24*6),"PLAYER_7","",7)
		Menu_CreateFrame(8, 48+(24*7),530, 68+(24*7),"PLAYER_8","",7)
		Menu_CreateFrame(8, 48+(24*8),530, 68+(24*8),"PLAYER_9","",7)
	
		Menu_CreateFrame(720,566,792,592,"START","",7,x)

		Menu_CreateFrame(157,396      ,169,408,"SHOP","Shop",1,x,-155)
		Menu_CreateFrame(157,423      ,169,435,"SHRINKING","Shrinking",1,x,-155)
		Menu_CreateFrame(157,450      ,169,462,"WHEEL","Wheel of Fortune",1,x,-155)
		Menu_CreateFrame(157,477      ,169,489,"SPECIAL","Special Rounds",1,x,-155)
		Menu_CreateFrame(157,504      ,169,516,"ALARM","Alarm",1,x,-155)
		Menu_CreateFrame(157,531      ,169,543,"MUSIC","Music",1,0,-155)
		Menu_CreateFrame(157,558      ,169,570,"PITCH","MusicPitch",1,0,-155)
		Menu_CreateFrame(157,585      ,169,597,"VIDEO","Video",1,x,-155)
		
		Menu_CreateFrame(70,507      ,135,513,"ALARMVOLUME","",5)
		Menu_CreateFrame(70,534      ,135,540,"MUSICVOLUME","",5)
										
		Menu_CreateFrame( 63,284      , 76,284+7      ,"GAME_UP","Game",2,x,-61)
		Menu_CreateFrame( 63,284+11   , 76,284+11+7   ,"GAME_DOWN","",3,x)
		Menu_CreateFrame( 63,284+54   , 76,284+54+7   ,"TIME_UP","Time",2,x,-61)
		Menu_CreateFrame( 63,284+54+11, 76,284+54+11+7,"TIME_DOWN","",3,x)
		Menu_CreateFrame( 63,284+81   , 76,284+81+7   ,"LEVEL_UP","Level",2,x,-61)
		Menu_CreateFrame( 63,284+81+11, 76,284+81+11+7,"LEVEL_DOWN","",3,x)


		If (REGVERSION) Then					' REGISTRATION

			Menu_CreateFrame(432,556      ,482,580,"RESET","Reset",4,x)

			Menu_CreateFrame( 63,284+27    , 76,284+27+7   ,"WINS_UP","Wins",2,x,-61)
			Menu_CreateFrame( 63,284+27+11 , 76,284+27+11+7,"WINS_DOWN","",3,x)
	
			Menu_CreateFrame(240+116*0  ,294+53*0    ,240+116*0+13  ,294+53*0+7     ,"!00_UP","",2,x,I_PUpBomb)
			Menu_CreateFrame(240+116*0  ,294+53*0+11 ,240+116*0+13  ,294+53*0+11+7  ,"!00_DO","",3,x)
			Menu_CreateFrame(240+116*1  ,294+53*0    ,240+116*1+13  ,294+53*0+7     ,"!10_UP","",2,x,I_PUpSuperman)
			Menu_CreateFrame(240+116*1  ,294+53*0+11 ,240+116*1+13  ,294+53*0+11+7  ,"!10_DO","",3,x)			
			Menu_CreateFrame(240+116*2  ,294+53*0    ,240+116*2+13  ,294+53*0+7     ,"!09_UP","",2,x,I_PUpStop)
			Menu_CreateFrame(240+116*2  ,294+53*0+11 ,240+116*2+13  ,294+53*0+11+7  ,"!09_DO","",3,x)

      Menu_CreateFrame(240+116*0  ,294+53*1    ,240+116*0+13  ,294+53*1+7     ,"!01_UP","",2,x,I_PUpFire)
			Menu_CreateFrame(240+116*0  ,294+53*1+11 ,240+116*0+13  ,294+53*1+11+7  ,"!01_DO","",3,x)
     	Menu_CreateFrame(240+116*1  ,294+53*1    ,240+116*1+13  ,294+53*1+7     ,"!14_UP","",2,x,I_PUpKickBomb)
			Menu_CreateFrame(240+116*1  ,294+53*1+11 ,240+116*1+13  ,294+53*1+11+7  ,"!14_DO","",3,x)			
			Menu_CreateFrame(240+116*2  ,294+53*1    ,240+116*2+13  ,294+53*1+7     ,"!15_UP","",2,x,I_PUpFist)
			Menu_CreateFrame(240+116*2  ,294+53*1+11 ,240+116*2+13  ,294+53*1+11+7  ,"!15_DO","",3,x)
			
      Menu_CreateFrame(240+116*0  ,294+53*2    ,240+116*0+13  ,294+53*2+7     ,"!02_UP","",2,x,I_PUpSpeed)
			Menu_CreateFrame(240+116*0  ,294+53*2+11 ,240+116*0+13  ,294+53*2+11+7  ,"!02_DO","",3,x)
     	Menu_CreateFrame(240+116*1  ,294+53*2    ,240+116*1+13  ,294+53*2+7     ,"!07_UP","",2,x,I_PUpTimeBomb)
			Menu_CreateFrame(240+116*1  ,294+53*2+11 ,240+116*1+13  ,294+53*2+11+7  ,"!07_DO","",3,x)			
			Menu_CreateFrame(240+116*2  ,294+53*2    ,240+116*2+13  ,294+53*2+7     ,"!08_UP","",2,x,I_PUpControl)
			Menu_CreateFrame(240+116*2  ,294+53*2+11 ,240+116*2+13  ,294+53*2+11+7  ,"!08_DO","",3,x)
						
			Menu_CreateFrame(240+116*0  ,294+53*3    ,240+116*0+13  ,294+53*3+7     ,"!05_UP","",2,x,I_PUpYinYang)
			Menu_CreateFrame(240+116*0  ,294+53*3+11 ,240+116*0+13  ,294+53*3+11+7  ,"!05_DO","",3,x)
     	Menu_CreateFrame(240+116*1  ,294+53*3    ,240+116*1+13  ,294+53*3+7     ,"!11_UP","",2,x,I_PUpCoin)
			Menu_CreateFrame(240+116*1  ,294+53*3+11 ,240+116*1+13  ,294+53*3+11+7  ,"!11_DO","",3,x)			
			Menu_CreateFrame(240+116*2  ,294+53*3    ,240+116*2+13  ,294+53*3+7     ,"!16_UP","",2,x,I_PUpBag)
			Menu_CreateFrame(240+116*2  ,294+53*3+11 ,240+116*2+13  ,294+53*3+11+7  ,"!16_DO","",3,x)
									
		  Menu_CreateFrame(240+116*0  ,294+53*4    ,240+116*0+13  ,294+53*4+7     ,"!06_UP","",2,x,I_PUpGhost)
			Menu_CreateFrame(240+116*0  ,294+53*4+11 ,240+116*0+13  ,294+53*4+11+7  ,"!06_DO","",3,x)
     	Menu_CreateFrame(240+116*1  ,294+53*4    ,240+116*1+13  ,294+53*4+7     ,"!12_UP","",2,x,I_PUpAnkh)
			Menu_CreateFrame(240+116*1  ,294+53*4+11 ,240+116*1+13  ,294+53*4+11+7  ,"!12_DO","",3,x)			
			Menu_CreateFrame(240+116*2  ,294+53*4    ,240+116*2+13  ,294+53*4+7     ,"!04_UP","",2,x,I_PUpUnknown)
			Menu_CreateFrame(240+116*2  ,294+53*4+11 ,240+116*2+13  ,294+53*4+11+7  ,"!04_DO","",3,x)
												
			Menu_CreateFrame(240+116*0  ,294+53*5    ,240+116*0+13  ,294+53*5+7     ,"!18_UP","",2,x,I_PUpDeath)
			Menu_CreateFrame(240+116*0  ,294+53*5+11 ,240+116*0+13  ,294+53*5+11+7  ,"!18_DO","",3,x)
				
		EndIf

		
	Case "InputConfig"
		Menu_CreateFrame(5,470,128,490,  "INPUT_DEF_LD1","Load Default 1",4)
		Menu_CreateFrame(136,470,260,490,"INPUT_DEF_LD2","Load Default 2",4)
		Menu_CreateFrame(268,470,392,490,"INPUT_DEF_LD3","Load Default 3",4)
		Menu_CreateFrame(400,470,524,490,"INPUT_DEF_LD4","Load Default 4",4)
		Menu_CreateFrame(5,500,128,520,  "INPUT_DEF_SV1","Save Default 1",4)
		Menu_CreateFrame(136,500,260,520,"INPUT_DEF_SV2","Save Default 2",4)
		Menu_CreateFrame(268,500,392,520,"INPUT_DEF_SV3","Save Default 3",4)
		Menu_CreateFrame(400,500,524,520,"INPUT_DEF_SV4","Save Default 4",4)
		
	  Menu_CreateFrame(701,470,756,490,"INPUT_CANCEL","Cancel",4)
		Menu_CreateFrame(764,470,792,490,"INPUT_OK","OK",4)
		
		Menu_CreateFrame(131,249+1*30,297,247+2*30,"INPCODE_1_LEFT","",8)
	  Menu_CreateFrame(131,249+2*30,297,247+3*30,"INPCODE_1_RIGHT","",8)
	  Menu_CreateFrame(131,249+3*30,297,247+4*30,"INPCODE_1_UP","",8)
	  Menu_CreateFrame(131,249+4*30,297,247+5*30,"INPCODE_1_DOWN","",8)
	  Menu_CreateFrame(131,249+5*30,297,247+6*30,"INPCODE_1_BOMB","",8)
	  Menu_CreateFrame(131,249+6*30,297,247+7*30,"INPCODE_1_PAUSE","",8)
	  
		Menu_CreateFrame(300,249+1*30,465,247+2*30,"INPCODE_2_LEFT","",8)
	  Menu_CreateFrame(300,249+2*30,465,247+3*30,"INPCODE_2_RIGHT","",8)
	  Menu_CreateFrame(300,249+3*30,465,247+4*30,"INPCODE_2_UP","",8)
	  Menu_CreateFrame(300,249+4*30,465,247+5*30,"INPCODE_2_DOWN","",8)
	  Menu_CreateFrame(300,249+5*30,465,247+6*30,"INPCODE_2_BOMB","",8)
	  Menu_CreateFrame(300,249+6*30,465,247+7*30,"INPCODE_2_PAUSE","",8)
		
		Menu_CreateFrame(467,249+1*30,632,247+2*30,"INPCODE_3_LEFT","",8)
	  Menu_CreateFrame(467,249+2*30,632,247+3*30,"INPCODE_3_RIGHT","",8)
	  Menu_CreateFrame(467,249+3*30,632,247+4*30,"INPCODE_3_UP","",8)
	  Menu_CreateFrame(467,249+4*30,632,247+5*30,"INPCODE_3_DOWN","",8)
	  Menu_CreateFrame(467,249+5*30,632,247+6*30,"INPCODE_3_BOMB","",8)
	  Menu_CreateFrame(467,249+6*30,632,247+7*30,"INPCODE_3_PAUSE","",8)

		Menu_CreateFrame(634,249+1*30,798,247+2*30,"INPCODE_4_LEFT","",8)
	  Menu_CreateFrame(634,249+2*30,798,247+3*30,"INPCODE_4_RIGHT","",8)
	  Menu_CreateFrame(634,249+3*30,798,247+4*30,"INPCODE_4_UP","",8)
	  Menu_CreateFrame(634,249+4*30,798,247+5*30,"INPCODE_4_DOWN","",8)
	  Menu_CreateFrame(634,249+5*30,798,247+6*30,"INPCODE_4_BOMB","",8)
	  Menu_CreateFrame(634,249+6*30,798,247+7*30,"INPCODE_4_PAUSE","",8)			
					
	End Select
End Function
	




'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------















	