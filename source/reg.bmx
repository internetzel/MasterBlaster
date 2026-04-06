'-----------------------------------------------------------------------------------------------
' Master Blaster
'
' Registry-Functions
'
'-----------------------------------------------------------------------------------------------
Type T_TwisterTxt
	Field x#,y#
	Field sx#,sy#
	Field tx#,ty#
	Field Stp#
	Field Txt$
	Field Col1,col2,col3
End Type

Type T_Txt
	Field x,y
	Field gamma#
	Field Txt$
	Field Col1,col2,col3
End Type
	
'-------------------------------------------------------------------------
Function CREDITS()


	Font=LoadFont("Arial",120,1 )
	SetFont Font
	
	color 255,255,255
	Cls
	text 400,150,"PROGRAMMING",1,1
	PixelSwarmInit(0,C_ScreenX/2,20,20,$ffffffff,0,0.6)
	PixelSwarmInit(1,C_ScreenX/2,20,20,$ffffffff,1,0.6)
	
	Cls
	text 400,100,"GRAPHICS",1,1
	PixelSwarmInit(2,C_ScreenX/2,250,20,$ffffffff,0,0.6)
	PixelSwarmInit(3,C_ScreenX/2,250,20,$ffffffff,1,0.6)


  Cls
	text 400,400,"MUSIC",1,1
	PixelSwarmInit(18,500,200,20,$ffffffff,0,0.6)
	PixelSwarmInit(19,500,200,20,$ffffffff,1,0.6)
	
	
	Cls
	text 200,200,"SOUND",1,1
	PixelSwarmInit(4,500,200,20,$ffffffff,0,0.6)
	PixelSwarmInit(5,500,200,20,$ffffffff,1,0.6)
	
	Cls
	text 500,100,"ADDITIONAL",1,1
	text 500,200,"GRAPHICS",1,1
	PixelSwarmInit(6,300,300,20,$ffffffff,0,0.6)
	PixelSwarmInit(7,300,300,20,$ffffffff,1,0.6)	

	Cls
	text 450,400,"ALPHA-TEST",1,1
	text 450,500,"AND IDEAS",1,1
	PixelSwarmInit(8,150,200,20,$ffffffff,0,0.6)
	PixelSwarmInit(9,150,200,20,$ffffffff,1,0.6)
	
	Cls
	text 400,300,"BETA-TEST",1,1
	PixelSwarmInit(10,C_ScreenX/2,300,20,$ffffffff,0,0.6)
	PixelSwarmInit(11,C_ScreenX/2,300,20,$ffffffff,1,0.6)	
	
	Cls
	text 400,100,"SUPPORT",1,1
	text 400,500,"MANUAL",1,1
	PixelSwarmInit(12,C_ScreenX/2,300,20,$ffffffff,0,0.6)
	PixelSwarmInit(13,C_ScreenX/2,300,20,$ffffffff,1,0.6)			

	Cls
	text 400,100,"SPECIAL",1,1
	text 400,200,"THANKS TO",1,1
	PixelSwarmInit(14,C_ScreenX/2,250,20,$ffffffff,0,0.6)
	PixelSwarmInit(15,C_ScreenX/2,250,20,$ffffffff,1,0.6)
	
	Cls
	text 400,200,"MASTER",1,1
	text 400,300,"BLASTER",1,1
	text 400,400,VERSYEAR,1,1
	PixelSwarmInit(16,C_ScreenX/2,400,150,$ff9090ff,0,0.6)
	PixelSwarmInit(17,C_ScreenX/2,400,20,$ff9090ff,1,0.6)

	PixelSwarmSetState(0)
  PixelSwarmSetState(1)
	
	Font=LoadFont( "Comic Sans MS",50,False )

	SetFont Font
	SetBuffer BackBuffer()
	
	Cls
	Flip
	Cls
	Playsong("music\other\leave my ship.mp3")	
	
	CREDITS_Draw(60)
	'CreateTwisterTxt( 50,225,11,"Programming:",255,000,000)
	CreateTwisterTxt(300,325,15,"Alexander Ivanof",255,000,000)
	CreateTwisterTxt(300,400,15,"Meili",255,000,000)
	CREDITS_Draw(660)
  PixelSwarmSetState(0,"explode")
  
  PixelSwarmSetState(2)
  PixelSwarmSetState(3)
	'CreateTxt(300, 50,8,"Graphics:",000,000,255)
	CreateTwisterTxt(450,250,15,"Alexander Ivanof",000,000,255)
	CreateTwisterTxt(450,300,15,"Andreas Ivanof",000,000,255)
	CREDITS_Draw(725)
  PixelSwarmSetState(2,"explode")

  PixelSwarmSetState(6)
  PixelSwarmSetState(7)
'	CreateTxt(150,200,8,"Additional Graphics:",255,255,000)
	CreateTwisterTxt(100,300,15,"Simone Kaehler",255,255,000)
	CreateTwisterTxt(100,350,15,"Olaf Leppert",255,255,000)
	CreateTwisterTxt(100,400,15,"Holger Brensing",255,255,000)
	CreateTwisterTxt(100,450,15,"Suco-X",255,255,000)	
	CreateTwisterTxt(100,500,15,"Meili",255,255,000)
	CREDITS_Draw(725)
	PixelSwarmSetState(6,"explode")


  PixelSwarmSetState(18)
  PixelSwarmSetState(19)
'	CreateTxt(  1,350,8,"Sound:",255,000,255)
	CreateTwisterTxt(350,200,15,"Nils Feske (505)",105,79,174)
	CREDITS_Draw(725)
	PixelSwarmSetState(18,"explode")
	
	
	
  PixelSwarmSetState(4)
  PixelSwarmSetState(5)
'	CreateTxt(  1,350,8,"Sound:",255,000,255)
	CreateTwisterTxt(100,350,15,"Alexander Ivanof",255,000,255)
	CreateTwisterTxt(100,400,15,"Holger Brensing",255,000,255)
	CreateTwisterTxt(100,450,15,"free sounds from quite a few web sites",255,000,255)
	CREDITS_Draw(725)
	PixelSwarmSetState(4,"explode")
	
	
	
  PixelSwarmSetState(8)
  PixelSwarmSetState(9)
'	CreateTxt( 50,100,8,"Alpha-Testing/Ideas:",000,255,255)
	CreateTwisterTxt(500,100,7,"Markus Kaehler",000,255,255)
	CreateTwisterTxt(500,150,7,"Kai Hillebrand",000,255,255)
	CreateTwisterTxt(500,200,7,"Davut Guersoy",000,255,255)
	CREDITS_Draw(660)
	
  PixelSwarmSetState(8,"explode")
  clscolor 255,255,255
  Cls
  clscolor 0,0,0
  CREDITS_Draw(35)
  clscolor 255,255,255
  Cls
  clscolor 0,0,0
  CREDITS_Draw(35)
  clscolor 255,255,255
  Cls
  clscolor 0,0,0
  CREDITS_Draw(10)
  clscolor 255,255,255
  Cls
  clscolor 0,0,0
  CREDITS_Draw(5)
   clscolor 255,255,255
  Cls
  clscolor 0,0,0
  CREDITS_Draw(5)

  
	PixelSwarmSetState(10)
  PixelSwarmSetState(11)
'	CreateTxt( 50,300,8,"Beta-Testing:",000,255,255)
	CreateTwisterTxt(200,50,15,"Holger Brensing",000,255,255)
	CreateTwisterTxt(200,150,15,"Nils Feske",000,255,255)
	CreateTwisterTxt(200,550,15,"Alexander Ivanof",000,255,255)
	CreateTwisterTxt(200,100,15,"Olaf Leppert",000,255,255)
	CreateTwisterTxt(200,450,15,"Norman 'Death in slippers' Ruppert",000,255,255)
	CreateTwisterTxt(200,500,15,"Andreas Raddatz",000,255,255)
	CreateTwisterTxt(200,400,15,"Thomas Frenzel",000,255,255)
	CREDITS_Draw(720)
  PixelSwarmSetState(10,"explode")

	PixelSwarmSetState(12)
  PixelSwarmSetState(13)
'	CreateTxt(390,400,8,"Support/Manual:",200,000,055)
	CreateTwisterTxt(300,250,15,"Kai Hillebrand",200,000,055)
	CreateTwisterTxt(300,300,15,"Markus Kaehler",200,000,055)
	CREDITS_Draw(725)
	PixelSwarmSetState(12,"explode")

	PixelSwarmSetState(14)
  PixelSwarmSetState(15)	
'	CreateTxt(  0,300,7,"Thanks to:",000,255,000)
	CreateTwisterTxt(  100,300,15,"all Master Blaster I, II and 2001 fans",000,255,000)
	CreateTwisterTxt(  100,500,15,"Nils, for his great music",000,255,000)
	CreateTwisterTxt(  100,400,15,"Alex, for his great game",000,255,000)
	CREDITS_Draw(725)
'	CreateTxt(  0,300,7,"whole B.C.S.-team",000,255,000)
'	CREDITS_Draw(250)
'	CreateTxt(  0,300,7,"Peter Elzner (web support)",000,255,000)
'	CREDITS_Draw(250)
'	CreateTxt(  0,300,7,"Patrick Diesel (web support)",000,255,000)
'	CREDITS_Draw(250)
'	CreateTxt(  0,300,7,"Guildhall Leisure Service (Blitz Basic)",000,255,000)
'	CREDITS_Draw(250)
'	CreateTxt(  0,300,7,"U 2 (great new album)",000,255,000)
'	CREDITS_Draw(250)
'	CreateTxt(  0,300,7,"Schauburg (best pub around)",000,255,000)
'	CREDITS_Draw(250)
'	CreateTxt(  0,300,7,"Guinness brewery (best beer in the world)",000,255,000)
'	CREDITS_Draw(350)
'	CreateTxt(  0,300,7,"Warsteiner (beer in 'best pub around')",000,255,000)
'	CREDITS_Draw(250)
'	CreateTxt(  0,300,7,"Iserlohner (best beer for playing)",000,255,000)
'	CREDITS_Draw(250)
	PixelSwarmSetState(14,"explode")
	
	CreateTwisterTxt(  0,100,10,"and now go on and enjoy the new",255,255,125)
	CREDITS_Draw(500)
	'CreateTxt(  0,250,12,"M A S T E R",255,000,000)
	'CreateTxt(  0,300,12,"B L A S T E R",255,000,000)
	'CreateTxt(  0,350,12,"2 0 0 6",255,000,000)
	PixelSwarmSetState(16)
	PixelSwarmSetState(17)
	CREDITS_Draw(60000000)
  
	'CreateTxt(  0,300,6,"Guinness is good for you !",000,200,000)
	c#=1

	Cls
	SetFont Font_24
	FreeFont Font
	
	Delete Each T_TwisterTxt
	PixelSwarmSetState(0,"destroyall")
	
	click_lock = 30
	
End Function

'-------------------------------------------------------------------------
Function CREDITS_Draw(tim)
	While ((MouseDown(1)=0) And tim>0)
		
		PixelSwarmUpdate()
		tim=tim-1
		TwisterText_update()
		Flip 0
		WaitTimer(Timer)
		Cls
	Wend
End Function

'-------------------------------------------------------------------------
Function TwisterText_update()
	For Txt.T_TwisterTxt=EachIn T_TwisterTxt
			Color Txt.col1,Txt.Col2,Txt.Col3

			If Txt.x<>1 Then
				x=Txt.tx+(Sin(Txt.Stp*5)*Txt.Stp*5)
				y=Txt.ty-(Cos(Txt.Stp*5)*Txt.Stp*5)
			Else
				x=Txt.tx-(Cos(Txt.Stp*5)*Txt.Stp*5)
				y=Txt.ty+(Sin(Txt.Stp*5)*Txt.Stp*5)
			EndIf
			
			Text x,y,txt.txt$

			If Txt.Stp<>0 Then
'				Txt.x=Txt.x+Txt.sx
'				Txt.y=Txt.y+Txt.sy
				Txt.Stp=Txt.Stp-0.5
			Else
				If Txt.y=0 Then
					If Txt.Col1>0 Then Txt.Col1=Txt.Col1-2
					If Txt.Col2>0 Then Txt.Col2=Txt.Col2-2
					If Txt.Col3>0 Then Txt.Col3=Txt.Col3-2
					If Txt.col1<0 Then Txt.Col1=0
					If Txt.col2<0 Then Txt.Col2=0
					If Txt.col3<0 Then Txt.Col3=0
					If (Txt.Col1+Txt.Col2+Txt.Col3=0) Then Delete Txt
				Else
					Txt.y=Txt.y-1
				EndIf
			EndIf
		Next
End Function


Function text_update()
	For Txt.T_Txt=EachIn T_Txt
		If Txt.gamma > 0.01
			col1 = Txt.col1+(255-Txt.col1)*Txt.gamma
			col2 = Txt.col2+(255-Txt.col2)*Txt.gamma
			col3 = Txt.col3+(255-Txt.col3)*Txt.gamma
			Txt.gamma = Txt.gamma-0.05
			Color col1,col2,col3
		Else
		  Color Txt.col1,Txt.col2,Txt.col3
		EndIf	
    Text Txt.x,Txt.y,txt.txt$
	Next
End Function

'-------------------------------------------------------------------------
Function text_destroy()
	For Txt.T_Txt=EachIn T_Txt
		Delete Txt
	Next
End Function


'-------------------------------------------------------------------------
Function CreateTwisterTxt(x,y,tim,Txt$,c1,c2,c3)
	If x=0 Then x=400-StringWidth(Txt$)/2
	For z=1 To Len(Txt$)
		Stp=Rand(160,210)'80-120
		T.T_TwisterTxt=New T_TwisterTxt
		T.Txt$=Mid$(Txt$,z,1)
		T.tX=x+StringWidth(Left$(Txt$,z-1))
		T.ty=y
		T.Stp=Stp
'		t.x=Rand(0,800)
		t.x=Rand(0,1)
		t.y=tim*15
't.x=400
't.y=300
		T.sx=(T.tx-T.x)/T.Stp
		T.sy=(T.ty-T.y)/T.Stp
		T.col1=c1
		T.col2=c2
		T.col3=c3
	Next
End Function


'-------------------------------------------------------------------------
Function CreateTxt(x,y,Txt$,c1,c2,c3)
		T.T_Txt	=	New T_Txt
		T.Txt$	=	Txt$
		T.x 		= x
		T.y 		= y
		T.col1	=	c1
		T.col2	=	c2
		T.col3	=	c3
		T.gamma = 1.0
End Function

'-------------------------------------------------------------------------
Function HandleConfig(ToDo$)

	If ToDo="LoadNames" Then
		dir=ReadDir("config\")
		If dir<>0
			Repeat
				name$=NextFile$(dir)
				If name$="" Then Exit
				If (Left(name$,1)="C") And (Right(name$,4)=".cfg") Then
					pos = Instr(name$,"_")
					If pos = 0 Then Exit
					x=Mid(name$,2,pos-2)
					If x>0 And x<=C_MaxConfigs Then
						pos2=Len(name$)-4
					  Array_Configs$(x-1) = Mid(name$,pos+1,pos2-pos)
					EndIf
				EndIf
			Forever
			CloseDir(dir)	
		EndIf
		
		If FileType("config\additional.txt") <> 0 Then
			File=OpenFile("config\additional.txt")

			SeekFile(File,0)
			Repeat
				name$=ReadLine$(File)
				name$=Replace$(name$," ","") ' Trim does Not Function, don't kwow why
				If name$ <> "" Then ParseAdditional(name$)
			Until Eof(File)			
			CloseFile(File)
		EndIf
		
		Return True
	
	ElseIf ToDo="Save" Then
		x=ConfigEntryChoosed+ConfigEntryOffset
		If FileType("config\C"+x+"_"+Array_Configs(x-1)+".cfg")<>0 Then
			DeleteFile("config\C"+x+"_"+Array_Configs(x-1)+".cfg")
		EndIf
		If FileType("config\C"+x+"_"+Array_Configs(x-1)+".cfg")=0 Then
			Menu_FindFrame("CONFIG-"+ ConfigEntryChoosed)
			File=WriteFile("config\C"+x+"_"+frame.txt$+".cfg")
			
			If File = 0 Then Return 0
			 
			WriteString(File,RSet$(IPAddress$,20))
			For i=0 To 20
				WriteInt(File,MaxItems(i))
			Next
			WriteInt(File,B_Time)
			WriteInt(File,Game_mode)
			WriteInt(File,Level)
			WriteInt(File,WinsNeeded)
			WriteInt(File,Shop_On)
			WriteInt(File,Wheel_On)
			WriteInt(File,Menu_Shrinking_On)
			WriteInt(File,Special_On)
			WriteInt(File,Music_On)
			WriteInt(File,Video_On)
			WriteInt(File,Pitch_On)
			WriteInt(File,Menu_Alarm_On)
			WriteFloat(File,musicvolume)
			WriteFloat(File,alarmvolume)
			
			cnt=0
			For Net_Player=EachIn T_NetPlayer
				If Net_Player.CompID=Net_MyNetID Then cnt=cnt+1
			Next
		  WriteInt(File,cnt)
					
		  For Net_Player=EachIn T_NetPlayer
				If Net_Player.CompID=Net_MyNetID Then
					WriteString(File,Net_Player.Name$)
					WriteInt(File,Net_Player.Hero)
					WriteInt(File,Net_Player.Team)
					
					WriteInt(File,Net_Player.Device)
					WriteInt(File,Net_Player.DevCodeLeft1)
					WriteInt(File,Net_Player.DevCodeRight1)
					WriteInt(File,Net_Player.DevCodeUp1)
					WriteInt(File,Net_Player.DevCodeDown1)
					WriteInt(File,Net_Player.DevCodeBomb1)
					WriteInt(File,Net_Player.DevCodePause1)
					
					WriteInt(File,Net_Player.DevCodeLeft2)
					WriteInt(File,Net_Player.DevCodeRight2)
					WriteInt(File,Net_Player.DevCodeUp2)
					WriteInt(File,Net_Player.DevCodeDown2)
					WriteInt(File,Net_Player.DevCodeBomb2)
					WriteInt(File,Net_Player.DevCodePause2)
					
					WriteInt(File,Net_Player.DevCodeLeft3)
					WriteInt(File,Net_Player.DevCodeRight3)
					WriteInt(File,Net_Player.DevCodeUp3)
					WriteInt(File,Net_Player.DevCodeDown3)
					WriteInt(File,Net_Player.DevCodeBomb3)
					WriteInt(File,Net_Player.DevCodePause3)
					
					
					WriteInt(File,Net_Player.DevCodeLeft4)
					WriteInt(File,Net_Player.DevCodeRight4)
					WriteInt(File,Net_Player.DevCodeUp4)
					WriteInt(File,Net_Player.DevCodeDown4)
					WriteInt(File,Net_Player.DevCodeBomb4)
					WriteInt(File,Net_Player.DevCodePause4)	
				EndIf
			Next

			CloseFile(File)
			Array_Configs(x-1)=frame.txt$
			Return True		
		EndIf
			
	ElseIf ToDo="Load"
		x=ConfigEntryChoosed+ConfigEntryOffset
		If FileType("config\C"+x+"_"+Array_Configs(x-1)+".cfg")<>0 Then
			File=OpenFile("config\C"+x+"_"+Array_Configs(x-1)+".cfg")
			IPAddress$=Trim$(ReadString$(file))
			If(Net_Type = 1)			
				x=filepos(File)
				seekfile(file,x+132)
			Else
				For i=0 To 20
					MaxItems(i)=ReadInt(File)
				Next
				B_Time=ReadInt(File)
				Game_mode=ReadInt(File)
				Level=ReadInt(File)
				WinsNeeded=ReadInt(File)
				Shop_On=ReadInt(File)
				Wheel_On=ReadInt(File)
				Menu_Shrinking_On=ReadInt(File)
				Special_On=ReadInt(File)
				Music_On=ReadInt(File)
				Video_On=ReadInt(File)
				Pitch_On=ReadInt(File)
				Menu_Alarm_On=ReadInt(File)
			EndIf
			
						
			musicvolume=ReadFloat(File)
			alarmvolume=ReadFloat(File)
			
			x=ReadInt(File)
			For i=1 To x
				name$=ReadString(File)
				temp1=ReadInt(File)
				temp2=ReadInt(File)
				temp3=ReadInt(File)
				For j=0 To C_MAX_INP_CODES-1
					InpDeviceCode[j,0] = ReadInt(File)
				Next
				Menu_AddPlayer(name$,Net_MyName$,Net_MyNetId,temp2,temp1,temp3)
				
				dat$=LSet(Net_Player.CompID,10)
				dat$=dat$+LSet(Net_Player.CompName$,10)
				dat$=dat$+LSet(Net_Player.Name$,40)
				dat$=dat$+LSet(Net_Player.Team,1)
				dat$=dat$+LSet(Net_Player.Device,1)
				dat$=dat$+LSet(Im_Player(Net_Player.Hero).File$,30)
				If Net_Type<>0 Then	SendNetMsg(10,Dat$,Net_MyNetID,0,True)
				
				LoadDefaultInput(0)
			Next
			CloseFile(File)
			Return True
		EndIf
	
	ElseIf ToDo="Delete" Then
		x=ConfigEntryChoosed+ConfigEntryOffset
		If FileType("config\C"+x+"_"+Array_Configs(x-1)+".cfg")<>0 Then
			DeleteFile("config\C"+x+"_"+Array_Configs(x-1)+".cfg")
		EndIf
		If FileType("config\C"+x+"_"+Array_Configs(x-1)+".cfg")=0 Then
			Menu_FindFrame("CONFIG-"+ ConfigEntryChoosed)
			frame.txt$ = ""
			Array_Configs(x-1)=""
			Return True
		Else
		 	Return False		
		EndIf
	EndIf
	
	Return False
	
End Function

'-------------------------------------------------------------------------
Function ParseAdditional(name$)

	If Instr(name$,"playerstartspeed") <> 0 Then
		Player_StartSpeed = findvalue#(name$,1,20)
	Else If Instr(name$,"playerincrementspeed") <> 0 Then
		Player_IncSpeed = findvalue#(name$,-5,20)
	Else If Instr(name$,"playermaxspeed") <> 0 Then
		Player_MaxSpeed = findvalue#(name$,1,20)
	Else If Instr(name$,"cbombspeed") <> 0 Then
		CBombSpeed			= findvalue#(name$,0,20)
	Else If Instr(name$,"bombticks") <> 0 Then
		BombTicks 			= findvalue#(name$,500,10000)
	Else If Instr(name$,"playerrandomposition") <> 0 Then
		PlayerRandomPos	= findvalue#(name$,0,1)
	Else If Instr(name$,"playersliding") <> 0 Then
		SlideValue			= findvalue#(name$,0,17)
	Else If Instr(name$,"specialprobability") <> 0 Then
		SpecialProbability	= findvalue#(name$,1,100) 		
	Else If Instr(name$,"specialhaste") <> 0 Then	
		SpecialGames    = (SpecialGames Or Int(findvalue#(name$,0,1)) )
	Else If Instr(name$,"specialboom") <> 0 Then	
		SpecialGames    = (SpecialGames Or (Int(findvalue#(name$,0,1)))*2)
	Else If Instr(name$,"specialhaha") <> 0 Then	
		SpecialGames    = (SpecialGames Or (Int(findvalue#(name$,0,1)))*4)
	Else If Instr(name$,"specialnukem") <> 0 Then	
		SpecialGames    = (SpecialGames Or (Int(findvalue#(name$,0,1)))*8)
	Else If Instr(name$,"specialsimple") <> 0 Then	
		SpecialGames    = (SpecialGames Or (Int(findvalue#(name$,0,1)))*16)
	Else If Instr(name$,"specialrocknroll") <> 0 Then	
		SpecialGames    = (SpecialGames Or (Int(findvalue#(name$,0,1)))*32)
	Else If Instr(name$,"specialrunningman") <> 0 Then	
		SpecialGames    = (SpecialGames Or (Int(findvalue#(name$,0,1)))*64)
	Else If Instr(name$,"???darkness") <> 0 Then	
		QuestionItems   = (QuestionItems Or (Int(findvalue#(name$,0,1))))
	Else If Instr(name$,"???inverted") <> 0 Then	
		QuestionItems   = (QuestionItems Or (Int(findvalue#(name$,0,1)))*2)
	Else If Instr(name$,"???smallbomb") <> 0 Then	
		QuestionItems   = (QuestionItems Or (Int(findvalue#(name$,0,1)))*4)
	Else If Instr(name$,"???wallbomb") <> 0 Then	
		QuestionItems   = (QuestionItems Or (Int(findvalue#(name$,0,1)))*8)
	Else If Instr(name$,"???nobomb") <> 0 Then	
		QuestionItems   = (QuestionItems Or (Int(findvalue#(name$,0,1)))*16)
	Else If Instr(name$,"???bombshit") <> 0 Then	
		QuestionItems   = (QuestionItems Or (Int(findvalue#(name$,0,1)))*32)
	Else If Instr(name$,"???slowdown") <> 0 Then	
		QuestionItems   = (QuestionItems Or (Int(findvalue#(name$,0,1)))*64)
	Else If Instr(name$,"???personalstop") <> 0 Then	
		QuestionItems   = (QuestionItems Or (Int(findvalue#(name$,0,1)))*128)
	Else If Instr(name$,"crumblewalls") <> 0 Then
		CrumbleWalls		= findvalue#(name$,0,1)
	EndIf

End Function
'-------------------------------------------------------------------------


'-------------------------------------------------------------------------
Function findvalue#(name$,Min#,Max#)

	pos1 = Instr(name$,"=")+1
	pos2 = Instr(name$,"'")
	If pos2 = 0 Then pos2 = Len(name$)+1
	x#=Mid(name$,pos1,pos2-pos1)
	
	If x < Min Then
		Return Min
	ElseIf x > Max
		Return Max
	Else
		Return x#
	EndIf

End Function
'-------------------------------------------------------------------------



				
'-------------------------------------------------------------------------
'-------------------------------------------------------------------------
'-------------------------------------------------------------------------

'-------------------------------------------------------------------------
Function HS_Insert(Name$,Score,Date$)
	If Score<=HSScore(10) Then Return
	x=10
	While (HSScore(x)<Score) And (x>=1)
		x=x-1
	Wend
	x=x+1
	For y=10 To x Step -1
		HSName$(y)=HSName$(y-1)
		HSScore(y)=HSScore(y-1)
		HSDate$(y)=HSDate$(y-1)
	Next
	HSName$(x)=Name$
	HSScore(x)=Score
	HSDate$(x)=Date$
End Function


'-------------------------------------------------------------------------
Function HS_Save()
	Local File:TStream
	If FileType("data\confighighscore.dat")=1 Then
		File=OpenFile("data\Highscore.dat")
	Else
		File=WriteFile("data\Highscore.dat")
	EndIf
	For Local X=1 To 10 
		WriteString(File,HSName$[x])
		WriteInt(File,HSScore[x])
		WriteString(File,HSDate$[x])
	Next
	CloseFile(File)
End Function


'-------------------------------------------------------------------------
Function Reg_FormatString$(s$)
	s$=Upper$(s$)
	s$=Replace$(s$," ","")
	s$=Replace$(s$,".","")
	s$=Replace$(s$,",","")
	s$=Replace$(s$,"-","")
	s$=Replace$(s$,"_","")
	Return s$
End Function


'-------------------------------------------------------------------------
Function Reg_Shuffle$(s$)
	l=Len(s$)
	s2$=String$("_",l)

	y=9481+l
	For x=1 To l
		y=y+Asc(Mid$(s$,x,1))
	Next
	SeedRnd(y)
	
	For x=1 To l
		Repeat
			y=Rand(l)
		Until Mid$(s2$,y,1)="_"
		s2$=LSet$(s2$,y-1)+Mid$(s$,x,1)+Mid$(s2$,y+1)
	Next
	
	Return s2$
End Function



'-----------------------------------------------------------------------------------------------
Function aReg_FindPathTo$(Folder$,Match$,depth)

	dir=ReadDir(Folder$)
	Repeat
		file$=Upper$(NextFile$(dir))
'DebugLog "found "+Folder+"\"+file$
		If file$="" Then Exit
		If (FileType(folder$+"\"+file$)=1) And (match$=file$) Then Exit
	Forever

	CloseDir dir
	If match$=file$ Then
		Return Folder$
	EndIf

	If depth>0 Then 
		dir=ReadDir(Folder$)
		Repeat
			file$=Upper$(NextFile$(dir))
			If file$="" Then Exit
			If (file$<>".") And (file$<>"..") Then
				If FileType(folder$+"\"+file$)=2 Then
'Print "Scanning "+folder$+"\"+file$
					subdir$=aReg_FindPathTo$(folder$+"\"+file$,Match$,depth-1)
					If subdir$<>"" Then Exit
				EndIf
			EndIf
		Forever
		CloseDir dir
		Return subdir$
	Else
'Print "to deep"
		Return ""
	EndIf

End Function


'-----------------------------------------------------------------------------------------------
Function aReg_Date2Integer(a$)
	If Len(a$)<>11 Then Return
	i%=(Int(Right$(a$,4))-1900)*372
	i=i+Int(Left$(a$,2))
	Select Mid$(a$,4,3)
	Case "Jan" i=i+( 0*31)
	Case "Feb" i=i+( 1*31)
	Case "Mar" i=i+( 2*31)
	Case "Apr" i=i+( 3*31)
	Case "May" i=i+( 4*31)
	Case "Jun" i=i+( 5*31)
	Case "Jul" i=i+( 6*31)
	Case "Aug" i=i+( 7*31)
	Case "Sep" i=i+( 8*31)
	Case "Oct" i=i+( 9*31)
	Case "Nov" i=i+(10*31)
	Case "Dec" i=i+(11*31)
	End Select
	Return i
End Function


''	DeadLineFile$="\MSREG98.DLL"