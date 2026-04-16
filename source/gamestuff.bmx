'-----------------------------------------------------------------------------------------------
' Master Blaster
'
' Game-Functions
'
'-----------------------------------------------------------------------------------------------


'------------------------------------------------------------------------------------- SetStatus
Function WaitTimer(vTimer:Object)
		Repeat
		Until (WaitEvent()=EVENT_TIMERTICK) And (EventSource()=vTimer)
End Function

'------------------------------------------------------------------------------------- SetStatus
Function SetStatus(NewStatus)
	GameStatus=NewStatus
	NET_SendStatus(0)
End Function


'------------------------------------------------------------------------------------ Screenshot
Function Screenshot()
If KeyDown(KEY_F1) Then							'F1 SCREENSHOT
	Local Image:TImage=CreateImage(800,600,1,1)
	GrabImage Image,0,0
	Local x=0
	Repeat
		x=x+1
	Until FileType("C:/"+"CAP"+X+".bmp")=0
	'SaveImage (Image,"C:/"+"CAP"+X+".bmp")
	Image = Null
	Print "SAVING......."
	Sleep(300)
EndIf
End Function

'--------------------------------------------------------------------------------------- NetSync
Function NET_SendStatus(ID)
	If Net_Type<>2 Then Return					' Not the Host ?

	Select GameStatus
		Case C___MAIN

		Case C___NET

		Case C___GAME
    	NET_Broadcast("GAMEDATA")
		Case C___WHEEL

		Case C___SHOP
			NET_Broadcast("SHOPDATA")

		Case C___WINS

		Case C___WINNER

		Case C___KILLS
			NET_Broadcast("KILLS")

	End Select

	Local dat$=LSet(GameStatus,2)+LSet(gSpecialRound,2)
	SendNetMsg(2,Dat$,Net_MyNetID,ID,True)			' Send Status

End Function


'----------------------------------------------------------------------------------- HandleInput
Function HandleInput()

	If Net_Type<>1 Then
	
		Local i = 0
		For Player = EachIn PlayerCollection
			Local x = GetDevice("")
			i = i | (x & (1 Shl 5))
		Next
		
		Select Paused										' Pause key ?
		Case 0 If i    Then Paused=1
		Case 1	If i=0 	Then Paused=2
		Case 2 If i 		Then Paused=3
		Case 3 If i=0 	Then Paused=0
		End Select
	EndIf
	
	'Music Volume
	If KeyDown(KEY_SLASH) And KeyDown(KEY_CLOSEBRACKET) = 0 And mv_oldtime + 100 < MilliSecs() Then
		mv_oldtime = MilliSecs()
		musicvolume_changed = True
	 	musicvolume = musicvolume-0.05
	 	If musicvolume < 0 Then musicvolume = 0
	EndIf
	
	If KeyDown(KEY_CLOSEBRACKET) And KeyDown(KEY_SLASH) = 0 And mv_oldtime + 100 < MilliSecs() Then
		mv_oldtime = MilliSecs()
		musicvolume_changed = True
	 	musicvolume = musicvolume+0.05
	 	If musicvolume > 1 Then musicvolume = 1
	EndIf
	 	


'	If IOTimer<3 Then
'		IOTimer=IOTimer + 1
'		'Return
'	EndIf
'	IOTimer=0


	Local dat$=""
	For Player = EachIn PlayerCollection
		If Player.NetID=Net_MyNetID Then 					' Local PLAYER ?
			If (Player.StopTimer<>0) Then
				Player.Keys=(Player.Keys & (1 Shl 4))			' Stoped ? Remember Button !
			Else
				If ((Player.c & Is_Ice)=0) Then
					If Player.Disease=1 Then				' Inverted ?
						Local y=0
						Local x=GetDevice("")						' get Input
						If (x & (1 Shl 0)) Then y=(y | (1 Shl 2))
						If (x & (1 Shl 1)) Then y=(y | (1 Shl 3))
						If (x & (1 Shl 2)) Then y=(y | (1 Shl 0))
						If (x & (1 Shl 3)) Then y=(y | (1 Shl 1))
						If (x & (1 Shl 4)) Then y=(y | (1 Shl 4))
						Player.Keys=y
					Else
						Player.Keys=GetDevice("")			' get Input
					EndIf
				EndIf
			EndIf
			dat$=dat$+LSet$(Player.Nr,2)					' build NetString
			dat$=dat$+LSet$(Player.Keys,3)
		EndIf
	Next
	
	If Net_Type=1 Then										' JOINER ?
		SendNetMsg(50,Dat$,Net_MyNetID,Net_HostID,False)	' Send Keycodes To HOST
	EndIf

End Function


'-------------------------------------------------------------------------------- HandleNetInput
Function NET_HandleNetwork(Sync)
	If Net_Type=0 Then Return					' No Multiplayer ?

	NET_Listen()								' Listen To Network...
	
	If (Net_Type=2) And (Sync) Then				' Send Data To network...
		If (Roundtime Mod 2)=0 Then
			NET_Broadcast("MAP")				' Send Map
		Else
			NET_Broadcast("ITEMS")  			' Send Items
			NET_Broadcast("PLAYERS")			' Send Players
			NET_Broadcast("TIMER")				' Send Timers,etc.
		EndIf
	EndIf	
End Function


'------------------------------------------------------------------------------------- GetDevice
Function GetDevice(Mode$)
	Local Keys
	
	If Player.InputDev = 0 Then 'KEYBOARD
	
		
		Keys = 0
		Keys = Keys | ( (KeyDown(Player.DevCodeUp1)    | KeyDown(Player.DevCodeUp2)    | KeyDown(Player.DevCodeUp3)    | KeyDown(Player.DevCodeUp4))    Shl 0) 'up
		Keys = Keys | ( (KeyDown(Player.DevCodeRight1) | KeyDown(Player.DevCodeRight2) | KeyDown(Player.DevCodeRight3) | KeyDown(Player.DevCodeRight4)) Shl 1)
		Keys = Keys | ( (KeyDown(Player.DevCodeDown1)  | KeyDown(Player.DevCodeDown2)  | KeyDown(Player.DevCodeDown3)  | KeyDown(Player.DevCodeDown4))  Shl 2)
		Keys = Keys | ( (KeyDown(Player.DevCodeLeft1)  | KeyDown(Player.DevCodeLeft2)  | KeyDown(Player.DevCodeLeft3)  | KeyDown(Player.DevCodeLeft4))  Shl 3)
		Keys = Keys | ( (KeyDown(Player.DevCodeBomb1)  | KeyDown(Player.DevCodeBomb2)  | KeyDown(Player.DevCodeBomb3)  | KeyDown(Player.DevCodeBomb4))  Shl 4)
		Keys = Keys | ( (KeyDown(Player.DevCodePause1) | KeyDown(Player.DevCodePause2) | KeyDown(Player.DevCodePause3) | KeyDown(Player.DevCodePause4)) Shl 5)

	Else 		 										'JOYSTICK
	
  	Local joy_number = Player.InputDev-1
  	
  	
		Local x = 0
		If (JoyGet(joy_number,Player.DevCodeLeft1) +JoyGet(joy_number,Player.DevCodeLeft2) +JoyGet(joy_number,Player.DevCodeLeft3) +JoyGet(joy_number,Player.DevCodeLeft4)) < 0
  		x = -1
  	EndIf
  	If (JoyGet(joy_number,Player.DevCodeRight1)+JoyGet(joy_number,Player.DevCodeRight2)+JoyGet(joy_number,Player.DevCodeRight3)+JoyGet(joy_number,Player.DevCodeRight4))> 0
      x = x+1
    EndIf
    
		Local y = 0
		If (JoyGet(joy_number,Player.DevCodeUp1)   +JoyGet(joy_number,Player.DevCodeUp2)   +JoyGet(joy_number,Player.DevCodeUp3)   +JoyGet(joy_number,Player.DevCodeUp4))   < 0
  		y = -1
  	EndIf
  	
  	If (JoyGet(joy_number,Player.DevCodeDown1) +JoyGet(joy_number,Player.DevCodeDown2) +JoyGet(joy_number,Player.DevCodeDown3) +JoyGet(joy_number,Player.DevCodeDown4)) > 0
      y = y+1
		EndIf
   		
		Local B1 = JoyGet(joy_number,Player.DevCodeBomb1) Or JoyGet(joy_number,Player.DevCodeBomb2) Or JoyGet(joy_number,Player.DevCodeBomb3) Or JoyGet(joy_number,Player.DevCodeBomb4)
		
		Local B2 = JoyGet(joy_number,Player.DevCodePause1) Or JoyGet(joy_number,Player.DevCodePause2) Or JoyGet(joy_number,Player.DevCodePause3) Or JoyGet(joy_number,Player.DevCodePause4)

		Keys = 0
		Keys = Keys | ((y=-1) Shl 0)
		Keys = Keys | ((x=1) Shl 1)
		Keys = Keys | ((y=1) Shl 2)
		Keys = Keys | ((x=-1) Shl 3)
		Keys = Keys | (B1 Shl 4)
		Keys = Keys | (B2 Shl 5)
		
	EndIf

	Return Keys
End Function




Function JoyGet(joy_number,devcode)

	Local i=0
	If devcode < 20
		Select devcode
		Case 1
			If JoyX(joy_number) > 0.1
				i = 1
			ElseIf JoyX(joy_number) < -0.1
				i = -1
			EndIf
		Case 2
			If JoyY(joy_number) > 0.1
				i = 1
			ElseIf JoyY(joy_number) < -0.1
				i = -1
			EndIf  	
		Case 3
			If JoyZ(joy_number) > 0.1
				i = 1
			ElseIf JoyZ(joy_number) < -0.1
				i = -1
			EndIf
		Case 4
			If JoyRoll(joy_number) > 10
				i = 1
			ElseIf JoyRoll(joy_number) < -10
				i = -1
			EndIf
		Case 5
			If JoyHat(joy_number) = 90
				i = 1
			ElseIf JoyHat(joy_number) = 270
				i = -1
			EndIf
		Case 6
			If JoyHat(joy_number) = 180
				i = 1
	 		ElseIf JoyHat(joy_number) = 0
	 			i = -1
	  	EndIf			
		Default
			i = 0
		End Select
	Else
		If JoyDown(devcode-19,joy_number) Then i = 1
	EndIf
				
	Return i

End Function


'------------------------------------------------------------------------------------------Sleep
Function Sleep(msec)
	Local xx=MilliSecs()
	While MilliSecs()<xx+msec
		If ((MilliSecs()-xx) Mod 50)=0 Then NET_Listen()
	Wend
End Function

'------------------------------------------------------------------------------------ NET_Listen
Function NET_Listen()
	If Net_Type=0 Then Return					' No Multiplayer ?


	Net_Timer=Net_Timer + 1
	If Net_Timer>=100 Then	'100
		Net_Timer=0
		If Net_Type=1 Then						' Joiner
			NET_Broadcast("JOINERSTATUS")
		EndIf
	EndIf


	Local Counter=0
	While (RecvNetMsg()) And (Counter<15)
		Counter=Counter+1
		Local ID=NetMsgFrom()
		Local Dat$=NetMsgData$()
		Select NetMsgType()

		Case 1										' Set Sender To HOST
			Local TempComp:T_NetComp=Menu_FindComp(ID)
			If TempComp<>Null
				TempComp.isHost=True
				Net_HostID=TempComp.NetID
			EndIf
			While dat$<>""
				Local X=Int(Left(dat$,10))
				TempComp:T_NetComp=Menu_FindComp(X)
				If TempComp<>Null Then
					TempComp.Name$=Trim$(Mid$(dat$,11,10))
				EndIf
				If x=Net_MyNetID Then Net_MyName$=Trim$(Mid$(dat$,11,10))
				dat$=Mid$(dat$,21)
			Wend
			

		Case 2										' Got Hoststatus
			Local HisStatus=Int(Left$(Dat$,2))
			gSpecialRound=Int(Right$(Dat$,2))'!
			If HisStatus<>GameStatus Then			' wrong condition ??

				Select HisStatus					' change Status...
				Case C___GAME
					Local P:T_Player=T_Player(PlayerCollection.First())		' If Players are up
					If P<>Null Then GameStatus=HisStatus
					
				Case C___SHOP
					If ShopPlayer<>0 Then GameStatus=HisStatus

				Case C___KILLS						' If Kills are up
					If Kills[0,0]=1 Then GameStatus=HisStatus

				Default
					GameStatus=HisStatus

				End Select
			EndIf
			

		Case 3										' Got a Joinerstatus
			Local HisStatus=Int(Left$(Dat$,1))
'			HisPlayer=Mid$(dat$,2,1)
			If HisStatus<>GameStatus Then			' wrong condition ??
				NET_SendStatus(ID)
'			Else
'				If (HisStatus=C___SHOP) And (HisPlayer<>ShopPlayer) Then
'					NET_Broadcast("SHOPDATA")
'				EndIf
			EndIf
			

		Case 10										' Add Player
			Local TempComp:T_NetComp=Menu_FindComp(Int(Left$(dat$,10)))	'NetMsgFrom() )
			TempComp.Name$=Trim$(Mid$(dat$,11,10))
			dat$=Mid$(dat$,21)
			Local a$=Trim$(Mid$(dat$,43,30))
			Local x=0
			For Local y=0 To MaxPlayerImage
				If Upper$(Im_Player[y].file$)=Upper$(a$) Then x=y
			Next
			Menu_AddPlayer(Left$(Dat$,40),TempComp.Name$,TempComp.NetID,Int(Mid$(Dat$,41,1)),x,Int(Mid$(Dat$,42,1)))


		Case 11										' Kill Player
			Local TempComp:T_NetComp=Menu_FindComp(Int(Left$(dat$,10)))'NetMsgFrom() )
			Local Temp$=Trim$(Mid$(dat$,11,10))
			dat$=Trim$(Mid$(dat$,21))
			For Local Net_Player:T_NetPlayer=EachIn Net_PlayerCollection
				If (Net_Player.Name$=dat$) Then
					Net_PlayerCollection.Remove(Net_Player,False,False)
					MaxPlayer=MaxPlayer-1
					Exit
				EndIf
			Next

		Case 31								' Shopdata
'			If (GameStatus=C___SHOP) Then	' only in shop
				If ShopPlayer<>Int(Dat$) Then
'DebugLog Shopplayer+"->"+dat$
					ShopPlayer=Int(Dat$)
				EndIf
				
'			EndIf
'				Player=Null
'				For Player=Each T_Player
'					If Player.Nr=ShopPlayer Then Exit
'				Next
'				If Player=Null Then RuntimeError "FUCKSHIT"
				
'					If Player.Nr<>Left$(Dat$,2) Then
'						For Player=Each T_Player
'							If Player.Nr=Left$(Dat$,2) Then Exit
'						Next
'					EndIf
'				EndIf
'				If (Player<>Null) Then
'					If (Player.Nr=ShopPlayer) Then
'						Player.X=Mid$(Dat$,3,3)
'						Player.Y=Mid$(Dat$,6,3)
'					EndIf
'				EndIf
'			EndIf

		Case 40								' GAMEDATA
			RandomSeed			=Int(Left(dat$,10))
			Game_Mode		=Int(Mid$(dat$,11,1))
			WinsNeeded		=Int(Mid$(dat$,12,2))
			Shop_On			=Int(Mid$(Dat$,14,1))
			Menu_Shrinking_On	=Int(Mid$(Dat$,15,1))
			Wheel_On		=Int(Mid$(Dat$,16,1))
			B_Time			=Int(Mid$(Dat$,17,2))
			Menu_Alarm_On			=Int(Mid$(Dat$,19,1))
			Video_On			=Int(Mid$(Dat$,20,1))
			Level			=Int(Mid$(Dat$,21,1))
			Special_On		=Int(Mid$(Dat$,22,1))

			For Local x=0 To 20
				MaxItems[x]=Int(Mid$(dat$,23+2*x,2))
			Next


'		Case 42								' MOUSEDATA
'			xmouse_host			=Left(dat$,3)
'			ymouse_host 		=Mid$(dat$,4,3)
'			mouseclick_host =Mid$(dat$,7,1)
			
		Case 44
			For Local x=0 To 10							' Killermatrix
				For Local y=0 To 10
					Kills[x,y]=Int(Mid$(Dat$,1+(x*22)+(y*2),2))
				Next
			Next


		Case 50 									' Movement received
			If (GameStatus=C___SHOP) Or (GameStatus=C___GAME) Then ' only in game/shop
				While dat$<>""
					Local who=Int(Mid$(dat$,1,2))
					Local keys=Int(Mid$(dat$,3,3))
					dat$=Mid$(dat$,6)
					Local Ok=False
					For Local P:T_Player=EachIn PlayerCollection	' find Player
						If who=P.Nr Then
							P.Keys=Keys
							Ok=True
						EndIf
					Next
					If Ok=False Then
						RuntimeError "NETWORK ERROR"+Chr(13)+"Netplayer "+who+" not found !"
					EndIf
				Wend
			EndIf


		Case 51	
								' Map received
			For Local y=0 To Levely
				For Local x=0 To LevelX
					Map[x,y].Ground	=Int(Mid$(Dat$,1+(y*(Levelx+1)*9)+(x*9)  ,3))
					Map[x,y].Surface=Int(Mid$(Dat$,1+(y*(Levelx+1)*9)+(x*9)+3,3))
					Map[x,y].PUp	=Int(Mid$(Dat$,1+(y*(Levelx+1)*9)+(x*9)+6,3))
				Next
			Next
			gGotMap=True


		Case 52										' Items received
			ItemCollection.Clear()					' remove all Items
			For Local i=0 Until C_MaxItems
				Item[i]=Null
			Next
			ItemCounter=1
			Check=ItemCounter
			If (GameStatus=C___GAME) Then			' Only in game
				While dat$<>""
					While Item[ItemCounter]<>Null
						ItemCounter=ItemCounter + 1
						If ItemCounter>C_MaxItems Then ItemCounter=1
						If (ItemCounter=Check) Then	RuntimeError "NETWORK ERROR"+Chr(13)+"Item stack overflow !"
					Wend
					Item[ItemCounter]=New T_Item
					Item[ItemCounter].Anim=Int(Mid$(dat$,7,3))
					Item[ItemCounter].x=Int(Mid$(dat$,1,3))
					Item[ItemCounter].y=Int(Mid$(Dat$,4,3))
					Item[ItemCounter].Nr=ItemCounter
					ItemCollection.AddLast(Item[ItemCounter])
					ItemCounter=ItemCounter + 1
					If ItemCounter>C_MaxItems Then ItemCounter=1
					dat=Mid$(dat$,10)
				Wend
			EndIf
				

		Case 53										' Player received
			While dat$<>""
				Local who=Int(Mid$(dat$,1,1))
				Local Ok=False
				For Local P:T_Player=EachIn PlayerCollection		' find Player
					If who=P.Nr Then
						P.Score=Int(Mid$(dat$,2,4))
						P.x=Int(Mid$(dat$,6,3))
						P.y=Int(Mid$(dat$,9,3))
						P.Dies=Int(Mid$(dat$,12,3))
						P.Disease=Int(Mid$(dat$,15,1))
						P.DiseaseTimer=Int(Mid$(dat$,16,5))
						P.StopTimer=Int(Mid$(dat$,21,3))
						P.Coins=Int(Mid$(dat$,24,2))
						P.Anim=Int(Mid$(dat$,26,3))
						P.AnimTimer=Int(Mid$(dat$,29,3))
						P.YinYang=Int(Mid$(dat$,32,1))
						P.YinYangFrame=Int(Mid$(dat$,33,3))
						P.YinYangAnimTimer=Int(Mid$(dat$,36,3))
						P.Ghost=Int(Mid$(dat$,39,1))
						P.GhostFrame=Int(Mid$(dat$,40,3))
						P.wins=Int(Mid$(dat$,43,2))
						Exit
					EndIf
				Next
				dat$=Mid$(dat$,45)
			Wend
			gGotPlayer=True
				
	
		Case 54										' Time received
			Darkness =Int(Mid$(Dat$,1,1))
			Paused	 =Int(Mid$(Dat$,2,1))
			Roundtime=Int(Mid$(Dat$,3,5))
			
		Case 55										' Wave received
			Local x =	Int(Dat$)
			If (GameStatus = C___GAME Or GameStatus = C___SHOP) Then PlayWav(x,0,0)


		Case 56										' values For wheel of fortune
			Brake		 			=Int(Mid$(Dat$,1,3))
			Wheel_Value	 	=Int(Mid$(Dat$,4,2))
					
		Case 98										' Chat-message
			Local TempComp:T_NetComp=Menu_FindComp(ID)
			If TempComp<>Null
				Menu_InfoText(TempComP.Name$+": "+Dat$ )
			EndIf


'		Case 99										' ESC/End
'			Action$=Dat$


		Case 100									' New Computer joined
			Local name$
			If (Net_Type=2) Then 					' If HOST -> Get a free name...
				Local vX = 0
				Local vOk
				Repeat
					vX = vX + 1
					vOk = True
					name$="Comp "+vX
					For Local TestComp:T_NetComp = EachIn Net_CompCollection
						If TestComP.Name$=name$ Then vOk = False
					Next
				Until (vOk)
					
				For Net_Player=EachIn Net_PlayerCollection		' Send all Player To New computer
					dat$=LSet(Net_Player.CompID,10)
					dat$=dat$+LSet(Net_Player.CompName$,10)
					dat$=dat$+LSet(Net_Player.Name$,40)
					dat$=dat$+LSet(Net_Player.Team,1)
					dat$=dat$+LSet(Net_Player.Device,1)
					dat$=dat$+LSet(Im_Player[Net_Player.Hero].File$,30)
					SendNetMsg(10,Dat$,Net_MyNetID,ID,True)
				Next

			EndIf
			
			Local TempComp:T_NetComp=Net_Comp
			Net_Comp = New T_NetComp
			Net_ComP.NetID=0'NetMsgFrom()
			Net_ComP.Name$=name$
			Net_ComP.IsHost=False
			Net_CompCollection.AddLast(Net_Comp)
			Net_CompCount=Net_CompCount + 1
			If name$<>"" Then Menu_InfoText( Net_ComP.name$+" has joined the game." )
			Net_Comp=TempComp

		Case 101									' Computer Left the game
			Local TempComp:T_NetComp=Menu_FindComp( NetMsgFrom() )
			If TempComp<>Null
				For Net_Player=EachIn Net_PlayerCollection
					If Net_Player.CompID=TempComP.NetID Then
						Net_PlayerCollection.Remove(Net_Player,False,False)
						MaxPlayer=MaxPLayer-1
					EndIf
				Next
				Menu_InfoText( TempComP.name$+" has left the game. " )
				Net_CompCollection.Remove(TempComp,False,False)
				Net_CompCount=Net_CompCount - 1
			Else
				Menu_InfoText("!!! UNKNOWN COMPUTER LEFT THE GAME !!!")
			EndIf

		Case 102
			GameStatus=C___Main
			Return
			RuntimeError "NETWORK ERROR"+Chr$(13)+"Host is lost !"
			Local TempComp:T_NetComp=Menu_FindComp(Net_MyNetID)
			Net_Type=2
			TempComP.IsHost=True
			Menu_InfoText( "Host aborts the game..." )
			Mouse_Click$="ESCAPE"

		Case 200
			RuntimeError "NETWORK ERROR"+Chr$(13)+"The session has been lost!"
			End

		End Select
	Wend
	
End Function

'-------------------------------------------------------------------------------- NET_Breoatcast
Function NET_Broadcast(what$)
If Net_Type=0 Then Return						' No Multiplayer ?

Select what$


Case "HOSTDATA"
	Local dat$=""
	For Net_Comp = EachIn Net_CompCollection
		Dat$=dat$+LSet$(Net_ComP.NetID,10)
		Dat$=Dat$+LSet$(Net_ComP.Name$,10)
	Next
	SendNetMsg(1,Dat$,Net_MyNetID,0,True)


Case "JOINERSTATUS"
	Local Dat$=LSet$(GameStatus,1)'+LSet$(ShopPlayer,1)
	SendNetMsg(3,Dat$,Net_MyNetID,Net_HostID,False)
	

Case "SHOPDATA"
	Local Dat$=ShopPlayer
'DebugLog "SHOPDATA:"+Dat$
	SendNetMsg(31,dat$,Net_MyNetID,0,False)		' SEND THIS PLAYER


Case "MAP"
	Local dat$=""
	For Local y=0 To Levely
		For Local x=0 To LevelX
			Dat$=Dat$+LSet(Map[x,y].Ground,3)+LSet(Map[x,y].Surface,3)+LSet(Map[x,y].PUp,3)
		Next
	Next
	SendNetMsg(51,Dat$,Net_MyNetID,0,False)		' Broadcast


Case "ITEMS"
	Local dat$=""
	For Local Thing:T_Item = EachIn ItemCollection				' send Items
		dat$=dat$+LSet(Thing.x,3)
		dat$=dat$+LSet(Thing.y,3)
		dat$=dat$+LSet(Thing.Anim,3)
	Next
	SendNetMsg(52,Dat$,Net_MyNetID,0,False)		' Broadcast


Case "PLAYERS"
	Local dat$=""
	For Local P:T_Player=EachIn PlayerCollection				' Send Player
		dat$=dat$+LSet(P.Nr,1)
		dat$=Dat$+LSet(P.Score,4)
		dat$=Dat$+LSet(P.x,3)
		dat$=dat$+LSet(P.y,3)
		dat$=dat$+LSet(P.Dies,3)
		dat$=dat$+LSet(P.Disease,1)
		dat$=dat$+LSet(P.DiseaseTimer,5)
		dat$=dat$+LSet(P.StopTimer,3)
		dat$=dat$+LSet(P.Coins,2)
		dat$=dat$+LSet(P.Anim,3)
		dat$=dat$+LSet(P.AnimTimer,3)
		dat$=dat$+LSet(P.YinYang,1)
		dat$=dat$+LSet(P.YinYangFrame,3)
		dat$=dat$+LSet(P.YinYangAnimTimer,3)
		dat$=dat$+LSet(P.Ghost,1)
		dat$=dat$+LSet(P.GhostFrame,3)
		dat$=dat$+LSet(P.Wins,2)
	Next
	SendNetMsg(53,Dat$,Net_MyNetID,0,False)		' Broadcast


Case "TIMER"
    Local dat$
	If (Darkness=0) Or (Lightning>0) Then		' Send Timers
		dat$="0"
	Else
		dat$="1"
	EndIf
	If Paused=0 Then
		Dat$=Dat$+"0"
	Else
		Dat$=Dat$+"1"
	EndIf
	dat$=Dat$+LSet(RoundTime,6)
	SendNetMsg(54,Dat$,Net_MyNetID,0,False)		' Broadcast
	

Case "GAMEDATA"
	RandomSeed=MilliSecs()
	SeedRnd RandomSeed
	Local dat$
	dat$=LSet(RandomSeed,10)
	dat$=dat$+LSet(Game_mode,1)
	dat$=dat$+LSet(WinsNeeded,2)
	dat$=dat$+LSet(Shop_On,1)
	dat$=dat$+LSet(Menu_Shrinking_On,1)
	dat$=dat$+LSet(Wheel_On,1)
	dat$=dat$+LSet(B_Time,2)
	dat$=dat$+LSet(Menu_Alarm_On,1)
	dat$=dat$+LSet(Video_On,1)
	dat$=dat$+LSet(Level,1)
	dat$=dat$+LSet(Special_On,1)

	For Local x=0 To 20
		dat$=dat$+LSet(MaxItems[x],2)
	Next
	SendNetMsg(40,dat$,Net_MyNetID,0,True)		' SEND RANDOM-SEED,etc

'Case "MOUSEDATA"
'	dat$=LSet(xmouse,3)
'	dat$=dat$+LSet(ymouse,3)
'	If MouseHitx<>-1
'		dat$=dat$+"1"
'	Else
'	  dat$=dat$+"0"
'	EndIf
'	SendNetMsg(42,dat$,Net_MyNetID,0,True)
	
	

Case "KILLS"
	Local dat$=""
	For Local x=0 To 10
		For Local y=0 To 10
			dat$=dat$+LSet(Kills[x,y],2)
		Next
	Next
'	DebugLog dat$
	SendNetMsg(44,dat$,Net_MyNetID,0,False)		' Broadcast


'Case "READY"
'	SendNetMsg(96,"+",Net_MyNetID,Net_HostID,True)' READY from JOINER


'Case "GO"
'	SendNetMsg(97,"GO",Net_MyNetID,0,True)		' GO from SERVER


Case "CHAT"										' Chat-Messages
	SendNetMsg(98,Net_chat$,Net_MyNetID,0,True)


'Case "ESC"
'	SendNetMsg(99,"ESC",Net_MyNetID,0,True)		' ESC


'Case "END"
'	SendNetMsg(99,"END",Net_MyNetID,0,True)		' End


'Case "START"
'	SendNetMsg(99,"START",Net_MyNetID,0,True)	' START


Default
	RuntimeError "NETWORK ERROR"+Chr(13)+"Broadcasting '"+what$+"' failed !"
	
End Select

End Function


'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'--------------------------------------------------------------------------------- TryToDropBomb
Function TryToDropBomb()

	Local mx=(Player.x+16)/C_ItemX
	Local my=(Player.y+26)/C_ItemY

														' Controller ?
	If (Player.BombKind=2) Then
		If (Player.TimeBomb=0) And (Player.Bombs>0) Then ' enough bombs And space ??
	  		If ((Anim_Items[Map[mx,my].Ground].Kind & (~Is_Ice))=0) And (Anim_Items[Map[mx,my].Surface].Kind=0) Then
				If (Map[mx,my].Item=0) Then
					Local z
					If Player.Disease=2 Then			
						z = BuildItem(mx,my,I_Bomb3,Player.Nr)
					ElseIf Player.Disease=7 Then			' NUKEBOMB
						z = BuildItem(mx,my,I_Bomb2,Player.Nr)
					Else
						z = BuildItem(mx,my,I_Bomb,Player.Nr)
					EndIf
					Player.lastBomb=z					' remember this Bomb !
					Player.Bombs=Player.Bombs - 1
					Player.TimeBomb=z
					Item[z].LifeForce=0					' has no lifeforce
					If Player.Disease=2 Then			' Smallbomb ?
						Item[z].Range=1
					Else
						Item[z].Range=Player.Fire
					EndIf
					Item[z].xx=0
					Item[z].yy=0
					Item[z].MoveTimer=0
					If Player.Disease=7 Then
						Item[z].BombType=12
					ElseIf Player.Disease=2 Then
					  Item[z].BombType=22
					Else
						Item[z].BombType=2
					EndIf

					Player.BombKind=3
					Player.Ghost=0
					
					PlayWav(Wav_DropBomb,0,Player.x)	' Play Dropbomb
					
					
				EndIf
			EndIf
		EndIf

		Return

	EndIf


	
	If (Player.Bombs>0) Then							' enough bombs And space ??
		If ((Anim_Items[Map[mx,my].Ground].Kind & (~Is_Ice))=0) And (Anim_Items[Map[mx,my].Surface].Kind=0) Then
		If (Map[mx,my].Item=0) Then
			
			If Player.BombKind=0 Then							' drop a simple bomb
				Local z
      	If Player.Disease=2 Then			
					z = BuildItem(mx,my,I_Bomb3,Player.Nr)
				ElseIf Player.Disease=7 Then						' NUKEBOMB
					z = BuildItem(mx,my,I_Bomb2,Player.Nr)
				Else
					z = BuildItem(mx,my,I_Bomb,Player.Nr)
				EndIf
				Player.lastBomb=z								' remember this Bomb !
				Player.Bombs=Player.Bombs - 1
				Item[z].LifeForce=Player.BombTicks
				If Player.Disease=2 Then			' Smallbomb ?
					Item[z].Range=1
				Else
					Item[z].Range=Player.Fire
				EndIf
				Item[z].xx=0
				Item[z].yy=0
				Item[z].MoveTimer=0
					If Player.Disease=7 Then
						Item[z].BombType=10
					ElseIf Player.Disease=2 Then
					  Item[z].BombType=20
					Else
						Item[z].BombType=0
					EndIf

					If Player.Disease<>5 Then
						PlayWav(Wav_DropBomb,0,Player.x)	' Play Dropbomb
					Else
						PlayWav(Wav_ShitBomb,0,Player.x)	' Play Bombshit
					EndIf

				Player.Ghost=0
			EndIf

			If (Player.BombKind=1) And (Player.TimeBomb=0) Then	' drop a Timebomb
				Local z
				If Player.Disease=2 Then			
						z = BuildItem(mx,my,I_Bomb3,Player.Nr)
				ElseIf Player.Disease=7 Then						' NUKEBOMB
					z = BuildItem(mx,my,I_Bomb2,Player.Nr)
				Else
					z = BuildItem(mx,my,I_Bomb,Player.Nr)
				EndIf
				Player.lastBomb=z								' remember this Bomb !
				Player.Bombs=Player.Bombs - 1
				Player.TimeBomb=z
				Item[z].LifeForce=0								' has no lifeforce
				If Player.Disease=2 Then						' Smallbomb ?
					Item[z].Range=1
				Else
					Item[z].Range=Player.Fire
				EndIf
				Item[z].xx=0
				Item[z].yy=0
				Item[z].MoveTimer=0

				If Player.Disease=7 Then
						Item[z].BombType=11
					ElseIf Player.Disease=2 Then
					  Item[z].BombType=21
					Else
						Item[z].BombType=1
					EndIf

				PlayWav(Wav_DropBomb,0,Player.x)				' Play Dropbomb

				Player.Ghost=0
			EndIf
		EndIf
		EndIf
	EndIf
End Function



'----------------------------------------------------------------------------------- DrawPlayers
Function DrawPlayers()

	For Local x=1 To MaxPlayer					' SORT PLAYERS
		Local y=9999
		Local P:T_Player=Null
		For Player = EachIn PlayerCollection
			If (Player.y<y) And (Player.Drawn=False) Then
				y=Player.y
				P=Player
			EndIf
		Next
		If P<>Null Then DrawThisPlayer(P)
	Next

	For Player = EachIn PlayerCollection
		Player.Drawn=False
	Next
	
End Function


'-------------------------------------------------------------------------------- DrawThisPlayer
Function DrawThisPlayer(Player:T_Player)

		If Player.Dies<>1 Then								' only living Players
			
			If Player.Ghost Mod 4=0 Then					' normal Player

				If Player.Anim<>0 Then

'					DrawAlpha(Im_Player(Player.Image),Anim_Player(Player.Anim).Frame,150+Player.X, Player.y, 0.1)
					If Player.StopTimer<>0 Then
						Local q=Player.StopTimer Mod 20
						If q< 5 Then
							Player.Anim=A_P_StandUp
						Else
							If q<10 Then
								Player.Anim=A_P_StandRight
							Else
								If q<15 Then
									Player.Anim=A_P_StandDown
								Else
									Player.Anim=A_P_StandLeft
								EndIf
							EndIf
						EndIf
					EndIf
					DrawImage Im_Player[Player.Image].Image,C_OffX + Player.x,Player.y,Anim_Player[Player.Anim].Frame

					If Player.YinYang<>0 Then
						If (Player.YinYang Mod 2 )=1 Then		' YinYang ???
							SetMaskColor 43,108,3
							DrawImage Im_Other,C_OffX + Player.x -2,Player.y, Player.YinYangFrame
							SetMaskColor 0,0,0
						EndIf
					EndIf
					
					If Player.Disease<>0 Then					' DISEASE ???
						If Player.Disease=7 Then
							DrawImage(Im_Disease,C_OffX+Player.x,Player.y,10+(Player.DiseaseTimer Mod 20)/2)'Rand(10)-1)
						Else
							DrawImage(Im_Disease,C_OffX+Player.x,Player.y,(Player.DiseaseTimer Mod 20)/2)'Rand(10)-1)
						EndIf
					EndIf
					
				
				EndIf
			Else											' GHOST

'				DrawAlpha(Im_Ghost,Player.GhostFrame ,150+Player.X, Player.y, 0.4)
				Local z=Player.GhostFrame
				SetMaskColor 43,108,3
				If z<10 Then
					DrawImage Im_Other,C_OffX+Player.x,Player.y+4, 30+z
				Else
					DrawImage Im_Other,C_OffX+Player.x ,Player.y+4, 30+18-z
				EndIf
				SetMaskColor 0,0,0

				Player.GhostFrame=Player.GhostFrame+1
				If Player.GhostFrame>=18 Then Player.GhostFrame=0'12

			EndIf

		EndIf	' player is dead

		Player.Drawn=True
		
End Function


'-------------------------------------------------------------------------------- AnimatePlayers
Function AnimatePlayers()

	For Player = EachIn PlayerCollection

		If Player.YinYang>0 Then
			If Player.YinYangAnimTimer=0 Then
				Player.YinYangAnimTimer=2
				Player.YinYangFrame = Player.YinYangFrame + 1
				If Player.YinYangFrame=4 Then
					Player.YinYangFrame = 0
					If Player.YinYang>2 Then Player.yinYang=Player.YinYang - 1
					If Player.YinYang=2 Then Player.YinYang=0
				EndIf
			Else
				Player.YinYangAnimTimer=Player.YinYangAnimTimer - 1
			EndIf
		EndIf

		If (RoundTime>=AlarmTime) And (Player.Ghost>0) Then ' remove Ghosts If alarm
			Player.Ghost=Player.Ghost - 1
		EndIf

		If Player.StopTimer>0 Then Player.StopTimer=Player.StopTimer - 1
		If Player.FistTimer>0 Then Player.fistTimer=Player.Fisttimer - 1

		If Player.AnimTimer=0 Then
			Player.Anim=Anim_Player[Player.Anim].NextAnim

			If (Player.Dies<>0) And (Player.Anim-A_P_Death)>Im_Player[Player.Image].DeathAnims Then
				Player.Anim=0
			EndIf
			
			If Player.Dies=0 Then
				Player.AnimTimer=Anim_Player[Player.Anim].AnimTime + 5 - Player.Speed'3 - (2*Player.Speed)
			Else
				If (Player.Dies=94) And (Shop_On) Then
					Local mx=(Player.x+16)/C_ItemX
					Local my=(Player.y+26)/C_ItemY
					Local q=GetMap(mx,my,Is_Free | Is_Ice)
					If q=0 Then PutInMap(Mx,My,I_PUpCoin,0)
				EndIf
				If Player.Dies=2 Then
					Alive=Alive - 1
				EndIf
				If Player.Dies>1 Then Player.Dies=Player.Dies - 1
				Player.AnimTimer=Anim_Player[Player.Anim].AnimTime
			EndIf
		Else
			Player.AnimTimer=Player.AnimTimer - 1
		EndIf

		If Player.Disease<>0 Then
			If Player.DiseaseTimer>0 Then Player.DiseaseTimer=Player.DiseaseTimer-1
			If Player.DiseaseTimer=0 Then Player.Disease=0
		Else
			For Local P:T_Player =EachIn PlayerCollection		' Player-Player collision
				If (P.Disease<>0) And (P.Dies=0) Then
					If (P.x>Player.X-15) And (P.x<Player.X+15) And (P.y>Player.Y-20) And (P.y<Player.Y+20) Then
						Player.Disease=P.Disease
						Player.DiseaseTimer=1000
						If Player.Disease=6 Then
							Player.BombKind=0
							If Player.TimeBomb<>0 Then Item[Player.TimeBomb].LifeForce=1
						EndIf
					EndIf
				EndIf
			Next
		EndIf

	Next

End Function


'------------------------------------------------------------------------------------ IgniteBomb
Function IgniteBomb(z)

	Local x=(Item[z].x+16)/C_ItemX
	Local y=(Item[z].y+16)/C_ItemY
	
	If Darkness>0 Then Lightning=13				' Lightning If Darkness

	Local WallBomb=False
	For Local P:T_Player=EachIn PlayerCollection				' find owner
		If Item[z].Owner=P.Nr Then
			P.Bombs=P.Bombs + 1
			If P.Disease=3 Then WallBomb=True
			If P.TimeBomb=z Then				' was his Timebomb ?
				P.TimeBomb=0
			EndIf
			If P.BombKind=3 Then				' was his Controllerbomb ?
				P.BombKind=2
			EndIf
			If P.StopTimer<>0 Then P.Keys=0		' Release button If stopped
		EndIf
	Next
	Item[z].Anim=0								' Kill Bomb
	Map[x,y].Item=0

	If WallBomb=True Then						' Wallbomb ???
		PlayWav(Wav_BoomSheep,0,Item[z].x)		' Play Smallbomb
		PutInMap(x,y,I_Wall_Builds,Item[z].Owner)
		If Shop_On=True Then
			Map[x,y].PUp=I_PUpCoin
		Else
			Map[x,y].PUp=I_PUpUnknown
		EndIf
		If GetMap(x-1, y,0)=0 Then
			PutInMap(x-1,y,I_Wall_Builds,Item[z].Owner)
			Map[x-1,y].PUp=0
		EndIf
		If GetMap(x+1, y,0)=0 Then
			PutInMap(x+1,y,I_Wall_Builds,Item[z].Owner)
			Map[x+1,y].PUp=0
		EndIf
		If GetMap(x, y-1,0)=0 Then
			PutInMap(x,y-1,I_Wall_Builds,Item[z].Owner)
			Map[x,y-1].PUp=0
		EndIf
		If GetMap(x, y+1,0)=0 Then
			PutInMap(x,y+1,I_Wall_Builds,Item[z].Owner)
			Map[x,y+1].PUp=0
		EndIf
	Else
		If Item[z].Range<>1 Then
			PlayWav(Wav_Boom+Rand(0,15),0,Item[z].x)' Play a BOOM
		Else
			PlayWav(Wav_BoomSmall,0,Item[z].x)		' Play Smallbomb
		EndIf
												' Create Center-Explosion
		PutInMap(x,y,I_Explosion,Item[z].Owner)
												' Create Right-Explosion
		Local q = BuildItem(x,y,I_RootExplosion,Item[z].Owner)
		Item[q].LifeForce=Item[z].Range * C_ItemX / gBoomSpeed2
		Item[q].Move=Item[z].Range * C_ItemX / gBoomSpeed2
		Item[q].xx=gBoomSpeed
		Item[q].yy=0
		Item[q].MoveTimer=1						' MoveTimer
		Item[q].MaxMoveTime=Item[q].MoveTimer
		Item[q].Kind=I_Explosion
		If Item[z].BombType>=10 And Item[z].BombType<20 Then Item[q].BombType=99

												' Create Left-Explosion
		q = BuildItem(x,y,I_RootExplosion,Item[z].Owner)
		Item[q].LifeForce=Item[z].Range * C_ItemX / gBoomSpeed2
		Item[q].Move=Item[z].Range * C_ItemX / gBoomSpeed2
		Item[q].xx=-gBoomSpeed
		Item[q].yy=0
		Item[q].MoveTimer=1						' MoveTimer
		Item[q].MaxMoveTime=Item[q].MoveTimer
		Item[q].Kind=I_Explosion
		If Item[z].BombType>=10 And Item[z].BombType<20 Then Item[q].BombType=99
												' Create Up-Explosion
		q = BuildItem(x,y,I_RootExplosion,Item[z].Owner)
		Item[q].LifeForce=Item[z].Range * C_ItemX / gBoomSpeed2
		Item[q].Move=Item[z].Range * C_ItemX / gBoomSpeed2
		Item[q].xx=0
		Item[q].yy=-gBoomSpeed
		Item[q].MoveTimer=1						' MoveTimer
		Item[q].MaxMoveTime=Item[q].MoveTimer
		Item[q].Kind=I_Explosion
		If Item[z].BombType>=10 And Item[z].BombType<20 Then Item[q].BombType=99
												' Create Down-Explosion
		q = BuildItem(x,y,I_RootExplosion,Item[z].Owner)
		Item[q].LifeForce=Item[z].Range * C_ItemX / gBoomSpeed2
		Item[q].Move=Item[z].Range * C_ItemX / gBoomSpeed2
		Item[q].xx=0
		Item[q].yy=gBoomSpeed
		Item[q].MoveTimer=1						' MoveTimer
		Item[q].MaxMoveTime=Item[q].MoveTimer
		Item[q].Kind=I_Explosion
		If Item[z].BombType>=10 And Item[z].BombType<20 Then Item[q].BombType=99

	EndIf

	ItemCollection.Remove(Item[z],False,False)
	Item[z] = Null								' Delete bomb
	
End Function


'------------------------------------------------------------------------------------- SetupPlayers
Function SetupPlayers()

	Local x=1
	For Local NetPlayer:T_NetPlayer=EachIn Net_PlayerCollection
	
		NetPlayer.Nr=X
		x=x+1
		Player:T_Player = New T_Player			' generate standard player
		Player.Name$=NetPlayer.Name$
		Player.InputDev=NetPlayer.Device
		Player.DevCodeLeft1=NetPlayer.DevCodeLeft1
		Player.DevCodeLeft2=NetPlayer.DevCodeLeft2
		Player.DevCodeLeft3=NetPlayer.DevCodeLeft3
		Player.DevCodeLeft4=NetPlayer.DevCodeLeft4
		Player.DevCodeRight1=NetPlayer.DevCodeRight1
		Player.DevCodeRight2=NetPlayer.DevCodeRight2
		Player.DevCodeRight3=NetPlayer.DevCodeRight3
		Player.DevCodeRight4=NetPlayer.DevCodeRight4
		Player.DevCodeUp1=NetPlayer.DevCodeUp1
		Player.DevCodeUp2=NetPlayer.DevCodeUp2
		Player.DevCodeUp3=NetPlayer.DevCodeUp3
		Player.DevCodeUp4=NetPlayer.DevCodeUp4
		Player.DevCodeDown1=NetPlayer.DevCodeDown1
		Player.DevCodeDown2=NetPlayer.DevCodeDown2
		Player.DevCodeDown3=NetPlayer.DevCodeDown3
		Player.DevCodeDown4=NetPlayer.DevCodeDown4
		Player.DevCodeBomb1=NetPlayer.DevCodeBomb1
		Player.DevCodeBomb2=NetPlayer.DevCodeBomb2
		Player.DevCodeBomb3=NetPlayer.DevCodeBomb3
		Player.DevCodeBomb4=NetPlayer.DevCodeBomb4
		Player.DevCodePause1=NetPlayer.DevCodePause1
		Player.DevCodePause2=NetPlayer.DevCodePause2
		Player.DevCodePause3=NetPlayer.DevCodePause3
		Player.DevCodePause4=NetPlayer.DevCodePause4		
				
		Player.Team=NetPlayer.Team
		Player.NetID=NetPlayer.CompID
		Player.Image=NetPlayer.Hero
		Player.Nr=NetPlayer.Nr
		Player.Speed=Player_StartSpeed
		Player.Bombs=1
		Player.Fire=2
		Player.BombKind=0'2
		Player.CanPushWalls=0
		Player.CanKickBombs=0
		Player.BombTicks=BombTicks/1000*C_FPS
		Player.YinYang=0
		Player.Anim=A_P_StandDown
		Player.Ghost=0
		Player.Score=1500
		Player.Wins=0
		PlayerCollection.AddLast(Player)
		
'   DebugLog Player.Name$
' 	DebugLog Player.Team
'		DebugLog Player.NetID
'		DebugLog Player.Image
'		DebugLog Player.Nr
'		DebugLog " "
	Next
		
End Function

'------------------------------------------------------------------------------------- InitRound
Function InitRound()

	Sleep(300)
	If Net_Type<>1 Then 							' HOST ?

	Local HalfPlayer=Maxplayer / 2
	For Local x=0 To 20								' No of Items To hide
		If MaxItems[x]=99 Then					' Automatic
			Local z
			Select x
			Case 0 	z=3+(MaxPlayer * 2)			' Bomb
			Case 1 	z=5+(MaxPlayer * 2)			' Fire
			Case 2 	z=2+(MaxPlayer * 2)	 		' Speed
			Case 3 	z=0      					' ---
			Case 4 	z=MaxPlayer					' Unknown
			Case 5  z=1+(HalfPlayer*1)			' YinYang
			Case 6 	z=1+(HalfPlayer*1)			' Ghost
			Case 7 	z=1+(HalfPlayer*1)			' TimeBomb
			Case 8  z=1+(HalfPlayer*1)			' Controllbomb
			Case 9	z=1'0+(HalfPlayer*1)		' Stop
			Case 10	z=0+(MaxPlayer*1)			' Superman
			Case 11 z=1+(HalfPlayer*1)			' Coin
			Case 12 If Game_mode<>0 Then 		' Ankh ?
						z=MaxPlayer+HalfPlayer
					Else
						z=0
					EndIf
			Case 13 z=0							' Sword
			Case 14 z=1+(HalfPlayer*1)			' KickBomb
			Case 15	z=1+(HalfPlayer*1)			' Fist
			Case 16 z=1							' Bag
			Case 17 z=0							' Mine
			Case 18 z=0+(MaxPlayer *2)			' Death
			Case 19 z=0
			Case 20 z=0
			End Select

			StillItems[x]=z
		Else
			StillItems[x]=MaxItems[x]
		EndIf
		
		If Shop_On=False Then
			 StillItems[11]=0					' no Coins If no Shop !
			 StillItems[16]=0					' no Bag If no Shop !
		EndIf
	Next

	Select MaxPlayer
		Case 0,1,2	CreateLevel(Array_Level$[Level]+"_2")
		Case 3		CreateLevel(Array_Level$[Level]+"_3")
		Case 4		CreateLevel(Array_Level$[Level]+"_4")
		Case 5		CreateLevel(Array_Level$[Level]+"_5")
		Case 6		CreateLevel(Array_Level$[Level]+"_6")
		Case 7		CreateLevel(Array_Level$[Level]+"_7")
		Case 8		CreateLevel(Array_Level$[Level]+"_8")
		Case 9		CreateLevel(Array_Level$[Level]+"_9")
	End Select

	For Local z=1 To MaxPlayer	
		For Player=EachIn PlayerCollection					' Reset players
			If Player.Nr=z Then
				Local x=0
				While (Startpoints[x,0]=0) And (x<=10)
					x=x+1
				Wend
				Player.SpeedCounter=0
				Player.X=Startpoints[x,0]
				Player.Y=Startpoints[x,1]
				Player.Dies=0
				Player.Drawn=False
				Startpoints[x,0]=0
				Startpoints[x,1]=0
			EndIf
		Next
	Next
	
	EndIf	'HOST
	
	LevelX = 18
	LevelY = 18
	
	MusicPitch=100
	MusicTime=0
	MusicPlays = True
	
'maxmusic=0
	If (MaxMusic<>0) And (Music_On) Then
		Local z=Rand(MaxMusic)-1
'DebugLog "loading music :"+MusicFile$[z]
'		If(gSpecialRound)
'		  LoadSample(0,"music/other/Nils Feske-test.rns.wav",True)
'		Else
			LoadSample(0,"music/ingame/"+MusicFile$[z],True)
'		EndIf
		
		SetChannelVolume wav_id[0],musicvolume
	EndIf

  MaxRoundTime = B_Time * 1800
	AlarmTime		 = MaxRoundTime - 3300
	ShrinkTime	 = AlarmTime+500
	Alarm_On		 = Menu_Alarm_On
	Shrinking_On = Menu_Shrinking_On
	
	Local Font:TImageFont=LoadImageFont("font/Highlight LET.ttf",400,BOLDFONT | SMOOTHFONT )
	SetImageFont Font
	
	Cls
	SetColor 255,255,255
	DrawText "3",400-TextWidth("3")/2,300-TextHeight("3")/2
	PixelSwarmInit(0,C_ScreenX/2,300,5,$ffffffff,0,0.5)
	PixelSwarmInit(1,C_ScreenX/2,300,5,$ffffffff,1,0.5)
	Cls
	DrawText "2",400-TextWidth("2")/2,300-TextHeight("2")/2
	PixelSwarmInit(2,C_ScreenX/2,300,5,$ffffffff,0,0.5)
	PixelSwarmInit(3,C_ScreenX/2,300,5,$ffffffff,1,0.5)
	Cls
	DrawText "1",400-TextWidth("1")/2,300-TextHeight("1")/2
	PixelSwarmInit(4,C_ScreenX/2,300,5,$ffffffff,0,0.5)
	PixelSwarmInit(5,C_ScreenX/2,300,5,$ffffffff,1,0.5)
	Cls
	DrawText "GO!",400-TextWidth("GO!")/2,300-TextHeight("GO!")/2
	PixelSwarmInit(6,C_ScreenX/2,300,5,$ffffffff,0,0.5)
	PixelSwarmInit(7,C_ScreenX/2,300,5,$ffffffff,1,0.5)

			
  If gSpecialRound<>0 Then					' Random Spezial Round

  	Font=LoadImageFont( "font/Highlight LET.ttf",190,BOLDFONT | SMOOTHFONT )
  	SetImageFont Font
  	
 		Cls
		DrawText "SPECIAL",400-TextWidth("SPECIAL")/2,150-TextHeight("SPECIAL")/2
		PixelSwarmInit(8,C_ScreenX/2,100,10,0,0,0.5)
		PixelSwarmInit(9,C_ScreenX/2,100,10,0,1,0.5)
		
  	Cls
		Select gSpecialRound
		Case 1
			DrawText "HASTE",400-TextWidth("HASTE")/2,450-TextHeight("HASTE")/2
			PixelSwarmInit(10,C_ScreenX/2,500,10,$FF8888FF,0,0.5)
			PixelSwarmInit(11,C_ScreenX/2,500,10,$FF8888FF,1,0.5)
			
			For Player=EachIn PlayerCollection
				Player.Speed=5
				Player.BombTicks=30
			Next
		Case 2
			DrawText "BOOM",400-TextWidth("BOOM")/2,450-TextHeight("BOOM")/2
			PixelSwarmInit(10,C_ScreenX/2,500,10,$FF8888FF,0,0.5)
			PixelSwarmInit(11,C_ScreenX/2,500,10,$FF8888FF,1,0.5)
			For Player=EachIn PlayerCollection
				Player.Fire=20
				Player.Bombs=50
			Next
		Case 3
			DrawText "HAHA",400-TextWidth("HAHA")/2,450-TextHeight("HAHA")/2
			PixelSwarmInit(10,C_ScreenX/2,500,10,$FF8888FF,0,0.5)
			PixelSwarmInit(11,C_ScreenX/2,500,10,$FF8888FF,1,0.5)
			For Player=EachIn PlayerCollection
				Player.Disease=2
				Player.DiseaseTimer=29999
			Next
		Case 4
			DrawText "NUKE'EM",400-TextWidth("NUKE'EM")/2,450-TextHeight("NUKE'EM")/2
			PixelSwarmInit(10,C_ScreenX/2,500,10,$FF8888FF,0,0.5)
			PixelSwarmInit(11,C_ScreenX/2,500,10,$FF8888FF,1,0.5)
			For Player=EachIn PlayerCollection
				Player.Fire=1
				Player.Disease=7
				Player.DiseaseTimer=29999
				Player.YinYang=1
				Player.YinYangAnimTimer=0
				Player.YinYangFrame=0
				Player.Ghost=0
				Player.GhostFrame=0
			Next
		Case 5
			DrawText "SIMPLE",400-TextWidth("SIMPLE")/2,450-TextHeight("SIMPLE")/2
			PixelSwarmInit(10,C_ScreenX/2,500,10,$FF8888FF,0,0.5)
			PixelSwarmInit(11,C_ScreenX/2,500,10,$FF8888FF,1,0.5)
			For Player=EachIn PlayerCollection
				Player.Fire=2
				Player.Bombs=1
				Player.BombKind=00
				Player.CanPushWalls=99
				Player.CanKickBombs=99
				Player.Speed=Player_StartSpeed
				Player.YinYang=0
				Player.Ghost=0
			Next
			For Local x=0 To 20					' Remove Extras
				For Local y=0 To 20
					Map[x,y].PUp=0
				Next
			Next
		Case 6
			DrawText "ROCK'N'",400-TextWidth("ROCK'N'")/2,350-TextHeight("ROCK'N'")/2
			DrawText "ROLL",400-TextWidth("ROLL")/2,500-TextHeight("ROLL")/2
			PixelSwarmInit(10,C_ScreenX/2,500,5,$FF8888FF,0,0.5)
			PixelSwarmInit(11,C_ScreenX/2,500,5,$FF8888FF,1,0.5)
			For Player=EachIn PlayerCollection
				Player.Fire=5
				Player.Bombs=1
				Player.BombKind=2
				Player.CanKickBombs=1
				Player.Speed=3
				Player.YinYang=1
				Player.Ghost=0
			Next
			For Local x=0 To 20					' Remove Extras
				For Local y=0 To 20
					Map[x,y].PUp=0
					Map[x,y].Surface=0
				Next
			Next
			
			Case 7
			DrawText "RUNNING",400-TextWidth("RUNNING")/2,350-TextHeight("RUNNING")/2
			DrawText "MAN",400-TextWidth("MAN")/2,500-TextHeight("MAN")/2
			PixelSwarmInit(10,C_ScreenX/2,500,5,$FF8888FF,0,0.5)
			PixelSwarmInit(11,C_ScreenX/2,500,5,$FF8888FF,1,0.5)
			For Player=EachIn PlayerCollection
				Player.Fire=20
				Player.Bombs=1
				Player.BombKind=1
				Player.CanKickBombs=1
				Player.Speed=5
				Player.Ghost=0
			Next
			For Local x=0 To 20					' Remove Extras
				For Local y=0 To 20
					Map[x,y].PUp=0
				Next
			Next
			
			MaxRoundTime = 1000000
			AlarmTime		 = 0
			ShrinkTime	 = 800
			Alarm_On=1
			Shrinking_On=1
			
		End Select
	EndIf
	
	Font = Null
	
	PlayWav(Wav_Yell3,0,0)	
	PixelSwarmSetState(0)
	PixelSwarmSetState(1)	
	UpdateSwarms(700)
	PixelSwarmSetState(0,"explode")
	
	PlayWav(Wav_Yell2,0,0)
	PixelSwarmSetState(2)
	PixelSwarmSetState(3)	
	UpdateSwarms(700)
  PixelSwarmSetState(2,"explode")
  
	PlayWav(Wav_Yell1,0,0)
  PixelSwarmSetState(4)
	PixelSwarmSetState(5)	
	UpdateSwarms(700)
  PixelSwarmSetState(4,"explode")

  If gSpecialRound

  	If (MaxMusic<>0) And (Music_On)
			ResumeChannel(wav_id[0])
  	Else
			PlayWav(Wav_YellGo,0,0)
  	EndIf
			
		PixelSwarmSetState(8)
		PixelSwarmSetState(9)	
		
		PixelSwarmSetState(10)
		PixelSwarmSetState(11)	
		UpdateSwarms(2300)
		
  	PixelSwarmSetState(0,"destroyall")	

	Else
		
	  PlayWav(Wav_YellGo,0,0)
	  PixelSwarmSetState(6)
		PixelSwarmSetState(7)	
		UpdateSwarms(700)
	  PixelSwarmSetState(0,"destroyall")
	  
	  If (MaxMusic<>0) And (Music_On)  Then ResumeChannel(wav_id[0])
	EndIf



	

End Function


'------------------------------------------------------------------------------------- BuildItem
Function BuildItem(mx,my,Anim,Owner)								' Returns Itemnumber
	Local start=ItemCounter
'	While Item[ItemCounter].Anim<>0
	While Item[ItemCounter]<>Null
		ItemCounter=ItemCounter + 1
		If ItemCounter>C_MaxItems Then ItemCounter=1
		If (ItemCounter=start) Then	RuntimeError "GAMEENGINE : Item stack overflow !"
	Wend
	Local slot=ItemCounter
	Item[slot]=New T_Item
	Item[slot].Anim=Anim
	Item[slot].x=mx*C_ItemX
	Item[slot].y=my*C_ItemY
	Item[slot].AnimTimer=Anim_Items[Anim].AnimTime	' Set Timer
	Item[slot].Owner=Owner
	Item[slot].LifeForce=0
	Item[slot].Range=0
	Item[slot].xx=0
	Item[slot].yy=0
	Item[slot].Move=0
	Item[slot].MoveTimer=0
	Item[slot].MaxMoveTime=0
	Item[slot].Kind=Anim
	Item[slot].PUp=0
	Item[slot].Nr=slot
'	Item[slot].FireType=0
	ItemCollection.AddLast(Item[slot])
	Map[mx,my].Item=slot
	
	ItemCounter=slot + 1
	If ItemCounter>C_MaxItems Then ItemCounter=1

	Return slot
End Function


'-------------------------------------------------------------------------------------- PutInMap
Function PutInMap(mx,my,Anim,owner)
'If (anim<0) Or (anim>100) Then RuntimeError anim
	Map[mx,my].Surface=Anim
	Map[mx,my].AnimTimer=Anim_Items[Anim].AnimTime
	Map[mx,my].Owner=Owner
End Function


'---------------------------------------------------------------------------------------- GetMap
Function GetMap(mx,my,Filter)											' returns Type
	Local q=(Anim_Items[Map[mx,my].Ground].Kind) | (Anim_Items[Map[mx,my].Surface].Kind)
	If Map[mx,my].Item<>0 Then
'		If ITem[Map[mx,my].Item]=Null Then Stop
		q = q | (Anim_Items[Item[Map[mx,my].Item].Anim].Kind)
	EndIf
	q = q & (~Filter)
	Return q
End Function


'--------------------------------------------------------------------------------------- GetMap2
Function GetMap2(mx,my,Filter)											' returns Type
	Local q=(Anim_Items[Map[mx,my].Ground].Kind) | (Anim_Items[Map[mx,my].Surface].Kind)
	q = q & (~Filter)
	Return q
End Function


'----------------------------------------------------------------------------------- CreateLevel
Function CreateLevel(Levelname$)

	ItemCounter=1
	For Local x=0 To 10
		Startpoints[x,0]=0
		Startpoints[x,1]=0
	Next
	For Local x=0 To 20
		For Local y=0 To 20
			Map[x,y].Ground=0
			Map[x,y].Surface=0
			Map[x,y].Item=0
			Map[x,y].AnimTimer=0
			Map[x,y].PUp=0
		Next
	Next
	For Local x=0 To 20
		ItemCount[x]=Stillitems[x]
	Next

	ItemCollection.Clear()							' remove all Items
	For Local i=0 Until C_MaxItems
		Item[i]=Null
	Next

	RestoreData LevelData
	Local vA$
	Repeat
		ReadData vA$
		If vA$<>"END" Then
			ReadData LevelX
			ReadData LevelY
			ReadData MaxWalls
			ReadData Starts

			For Local z=1 To Starts					' Shuffle startpoints
				Local x,y
				ReadData x,y
				If vA$=LevelName$ Then
					If PlayerRandomPos
						Local q
						Repeat
							q=Rand(0,9)
						Until (StartPoints[q,0]=0) Or (KeyDown(KEY_ESCAPE))
						StartPoints[q,0]=(x*33)
						Startpoints[q,1]=(y*33)-10
					Else
						StartPoints[z-1,0]=(x*33)
						Startpoints[z-1,1]=(y*33)-10
					EndIf
				EndIf
			Next
			
			For Local y=0 To Levely					' read Leveldata To map
				For Local x=0 To Levelx
					Local z
					ReadData z
					If z=0 Then Map[x,y].Ground=I_Free
					If z=1 Then Map[x,y].Ground=I_Iron
					If z=9 Then Map[x,y].Ground=9
				Next
			Next
		EndIf
		
	Until (vA$=LevelName$) Or (vA$="END")

'	z=0											' ICE
'	While z>0
' 		x=Rnd(1,LevelX-1)
'		y=Rnd(1,LevelY-1)
'		If (map(x,y).Ground=I_Free) Then
'			Map(x,y).Ground=I_Ice
'			z = z - 1
'		EndIf
'	Wend
	
	Local z,zz=0
	For z=0 To 18								' Count ALL PUps To hide
		zz=zz + ItemCount[z]
	Next
	Local MaxCrumble=(MaxWalls / 5)
	MaxWalls  = MaxWalls - MaxCrumble
	Local MaxPUpCrumble=(zz / 5)
	Local MaxPUpWall=zz - MaxPUpCrumble

	z=MaxWalls									' set up the walls
	zz=MaxPUpWall
	While z>0
 		Local x=Rand(LevelX-1)
		Local y=Rand(LevelY-1)
		If (map[x,y].Ground=I_Free) And (Map[x,y].Surface=0) Then
			z=z-1
			map[x,y].Surface=I_Wall'I_PUpControl'I_PUpDeath'I_Wall
			If zz>0 Then
				Map[x,y].PUp=RandomPowerUp()
				zz=zz - 1
			EndIf
		EndIf
	Wend

	z=MaxCrumble								' set up the crumble-walls
	zz=MaxPUpCrumble
	While z>0
 		Local x=Rand(LevelX-1)
		Local y=Rand(LevelY-1)
		If (map[x,y].Ground=I_Free) And (Map[x,y].Surface=0) Then
			z=z-1
			If CrumbleWalls
				map[x,y].Surface=I_CrumbleWall0
			Else
				map[x,y].Surface=I_Wall'
			EndIf
			
			If zz>0 Then
				Map[x,y].PUp=RandomPowerUp()
				zz=zz - 1
			EndIf
		EndIf
	Wend

	For Local y=0 To LevelY								' remove spaceholders
		For Local x=0 To LevelX
			If Map[x,y].Ground=9 Then Map[x,y].Ground=I_Free
		Next
	Next

End Function


'--------------------------------------------------------------------------------- RandomPowerUp
Function RandomPowerUp()
	Local z
	Repeat
		z=Rand(0,18)
	Until ItemCount[z]>0

	ItemCount[z]=ItemCount[z] - 1
	
	Select z
		Case 0 	z=I_PUpBomb
		Case 1 	z=I_PUpFire
		Case 2 	z=I_PUpSpeed
		Case 3 	z=I_PUpTimeBomb
		Case 4 	z=I_PUpUnknown
		Case 5  z=I_PUpYinYang
		Case 6 	z=I_PUpGhost
		Case 7 	z=I_PUpTimeBomb
		Case 8  z=I_PUpControl
		Case 9	z=I_PUpStop
		Case 10	z=I_PUpSuperman
		Case 11 z=I_PUpCoin
		Case 12 z=I_PUpAnkh
		Case 13 z=I_PUpSword
		Case 14 z=I_PUpKickBomb
		Case 15	z=I_PUpFist
		Case 16 z=I_PUpBag
		Case 17 z=I_PUpMine
		Case 18 z=I_PUpDeath
	End Select

	Return z

End Function


'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------




'-------------------------------------------------------------------------------- LoadDefaultInput
Function LoadDefaultInput(tmp,nr=1)
	Local tmp_str$
	If B_PlayerDevice = 0
		tmp_str$ = "config/def_inp_keyboard"+nr+".cfg"
	Else
		tmp_str$ = "config/def_inp_joy"+nr+".cfg"
	EndIf
	
	If FileType(tmp_str$)=1 Then
		Local File:TStream=OpenFile(tmp_str$)
		
		For Local i = 0 Until C_MAX_INP_CODES
			InpDeviceCode[i,tmp] = ReadInt(File)
		Next
		
		CloseFile(File)
		Return True
		
	Else
		If B_PlayerDevice = 0
    	InpDeviceCode[0,tmp] = 	203
			InpDeviceCode[1,tmp] = 	205
			InpDeviceCode[2,tmp] = 	200
			InpDeviceCode[3,tmp] = 	208
			InpDeviceCode[4,tmp] = 	42
			InpDeviceCode[5,tmp] = 	25
	
			For Local i=6 To C_MAX_INP_CODES-1
				InpDeviceCode[i,tmp] = 0
			Next	
		Else
			InpDeviceCode[0,tmp] = 	1
			InpDeviceCode[1,tmp] = 	1
			InpDeviceCode[2,tmp] = 	2
			InpDeviceCode[3,tmp] = 	2
			InpDeviceCode[4,tmp] = 	20
	
			For Local i=5 To C_MAX_INP_CODES-1
				InpDeviceCode[i,tmp] = 0
			Next		
		EndIf
		
		Return 0
	EndIf
	
End Function


'-------------------------------------------------------------------------------- SaveDefaultInput
Function SaveDefaultInput(nr)
		Local tmp_str$
		If B_PlayerDevice = 0
			tmp_str$ = "config/def_inp_keyboard"+nr+".cfg"
		Else
			tmp_str$ = "config/def_inp_joy"+nr+".cfg"
		EndIf
		
		
		If FileType(tmp_str$)<>0 Then
			DeleteFile(tmp_str$)
		EndIf
		
		If FileType(tmp_str$)=0 Then
		
			Local File:TStream=WriteFile(tmp_str$)
			
			If File = Null Then Return 0
			
			For Local i = 0 Until C_MAX_INP_CODES
				WriteInt(File,InpDeviceCode[i,1])
			Next
			
			CloseFile(File)

			Return True		
		Else
			Return False
		EndIf
	
End Function





'-------------------------------------------------------------------------------- LoadAllPlayers
Function LoadAllPlayers()

	Local lp_x 						= 0
	Local lp_y 						= 200
	Local bar_offsetx			=	200
	Local bar_pixelx			=	10
	Local bar_pixely			=	20
	Local max_bars				=	40
	Local old_bar_count		=	0	
		
	imageText (lp_x,lp_y,"Loading players...",False,True,frontimage)
	
	For Local x=0 To max_bars-1
			DrawRect lp_x+bar_offsetx+x*bar_pixelx,lp_y,bar_pixelx-1,bar_pixely
	Next
	image_flip(frontimage,True)
	SetColor 100,255,100

	Local player_count=0
	Local dir:Byte Ptr=ReadDir("player/")
	Repeat
		Local name$=NextFile$(dir)
		If name$="" Then Exit
		name$=Lower$(name$)
		If (name$<>".") And (name$<>"..") And (Instr(name$,".png",1)<>0) Then
			player_count = player_count+1
		EndIf
	Until player_count >= 100	
	CloseDir(dir)

	Local divider#				=	max_bars / Float(player_count)	


	
	Local z=0
  dir=ReadDir("player/")
	Repeat
		Local name$=NextFile$(dir)
		If name$="" Then Exit
		name$=Lower$(name$)
		If (name$<>".") And (name$<>"..") And (Instr(name$,".png",1)<>0) Then
		
			Local bar_count = Floor((z+1) * divider +0.5)-1
			For Local x = old_bar_count To bar_count
			imagerect (lp_x+bar_offsetx+x*bar_pixelx,lp_y,bar_pixelx-1,bar_pixely,True,False,True,frontimage)
			Next
  		old_bar_count = bar_count+1
  
			Im_Player[z] = New T_PlayerImage
			Im_Player[z].File$=name$
			Name$=Upper$(Left$(name$,1))+Mid$(Name$,2,Len(name$)-5)
			Im_Player[z].Name=name$
			Im_Player[z].DeathAnims=20
			If FileType("player/"+Name$+".ogg")=1 Then
	 			Im_Player[z].DeathCry=LoadSound("player/"+name$+".ogg")
			Else
	 			Im_Player[z].DeathCry=LoadSound("player/tele.ogg")
			EndIf
			MaxPlayerImage=z
			z=z+1
		EndIf
	Until z=C_MaxPlayer-1
	CloseDir(dir)

	SetColor 255,255,255
End Function


'------------------------------------------------------------------------------- LoadAllGraphics
Function LoadAllGraphics()
AutoImageFlags MASKEDIMAGE | FILTEREDIMAGE

	
	Local lg_x 						= 0
	Local lg_y 						= 150
	Local bar_offsetx			=	200
	Local bar_pixelx			=	10
	Local bar_pixely			=	20
	Local max_bars				=	40
	Local nr_of_graphics	=	6
	Local graphics_count	=	0
	Local divider#				=	max_bars / Float(nr_of_graphics)
	Local old_bar_count		=	0	
	
	imageText (lg_x,lg_y,"Loading graphics...",False,True,frontimage)
	
	For Local x=0 To max_bars-1
			DrawRect lg_x+bar_offsetx+x*bar_pixelx,lg_y,bar_pixelx-1,bar_pixely
	Next
	image_flip(frontimage,True)
	SetColor 100,255,100

  Im_Mouse=LoadImage("gfx/mouse.png")			' Load Mousepointer
  graphics_count	=	 graphics_count+1
	Local bar_count = Floor(graphics_count * divider +0.5)-1
	For Local x = old_bar_count To bar_count
	imagerect (lg_x+bar_offsetx+x*bar_pixelx,lg_y,bar_pixelx-1,bar_pixely,True,False,True,frontimage)
	Next
  old_bar_count = bar_count+1

	Im_TimeRamp=LoadImage("gfx/TimeRamp.png")
	graphics_count	=	 graphics_count+1
	bar_count = Floor(graphics_count * divider +0.5)-1
	For Local x = old_bar_count To bar_count
	imagerect (lg_x+bar_offsetx+x*bar_pixelx,lg_y,bar_pixelx-1,bar_pixely,True,False,True,frontimage)
	Next
  old_bar_count = bar_count+1
	
	Im_Image=LoadImage("gfx/others.png")
	graphics_count	=	 graphics_count+1
	bar_count = Floor(graphics_count * divider +0.5)-1
	For Local x = old_bar_count To bar_count
	imagerect (lg_x+bar_offsetx+x*bar_pixelx,lg_y,bar_pixelx-1,bar_pixely,True,False,True,frontimage)
	Next
  old_bar_count = bar_count+1
	
	SetRenderImage(CreateRenderImage(UInt(ImageWidth(Im_Image)),UInt(ImageHeight(Im_Image))))						' cut the first line/row
	SetMaskColor 43,108,3
	SetClsColor 43,108,3
	Cls
	SetColor 255,255,255
	DrawImage(Im_Image,0,0)
	Im_Other=CreateImage(C_PlayerX,C_PlayerY,4*10,MASKEDIMAGE)
	For Local y=0 To 3
		For Local x=0 To 9
			GrabImage(Im_Other,1+(x*(C_PlayerX+1)),1+(y*(C_PlayerY+1)),x+(y*10))
		Next
	Next
	SetClsColor 0,0,0
	SetMaskColor 0,0,0
	SetColor 100,255,100
	SetRenderImage(frontimage)
	Im_Image = Null
	SetImageHandle Im_Other,26,26

	Im_Ghost=LoadAnimImage("gfx/pghost.bmp",11,11,0,4*4) ' Load Ghostimage
	graphics_count	=	 graphics_count+1
	bar_count = Floor(graphics_count * divider +0.5)-1
	For Local x = old_bar_count To bar_count
	imagerect (lg_x+bar_offsetx+x*bar_pixelx,lg_y,bar_pixelx-1,bar_pixely,True,False,True,frontimage)
	Next
  old_bar_count = bar_count+1


	Im_Image=LoadImage("gfx/disease.png")	   			' load Diseasegraphics
	graphics_count	=	 graphics_count+1
	bar_count = Floor(graphics_count * divider +0.5)-1
	For Local x = old_bar_count To bar_count
	imagerect (lg_x+bar_offsetx+x*bar_pixelx,lg_y,bar_pixelx-1,bar_pixely,True,False,True,frontimage)
	Next
  old_bar_count = bar_count+1
  
	SetRenderImage(CreateRenderImage(UInt(ImageWidth(Im_Image)),UInt(ImageHeight(Im_Image))))						' cut the first line/row
	SetMaskColor 43,108,3
	SetClsColor 43,108,3
	Cls
	SetColor 255,255,255
	DrawImage(Im_Image,0,0)
	Im_Disease=CreateImage(30,40,20,MASKEDIMAGE)
	For Local x=0 To 9
		GrabImage(Im_Disease,(x*31)+1,0,x)
		GrabImage(Im_Disease,(x*31)+1,41,10+x)
	Next
	SetClsColor 0,0,0
	SetMaskColor 0,0,0
	SetColor 100,255,100
	SetRenderImage(frontimage)
	Im_Image = Null
	SetImageHandle Im_Disease,16,16

	Im_Image=LoadImage("gfx/items.png")	   			' load Itemgraphics
	graphics_count	=	 graphics_count+1
	bar_count = Floor(graphics_count * divider +0.5)-1
	For Local x = old_bar_count To bar_count
	imagerect (lg_x+bar_offsetx+x*bar_pixelx,lg_y,bar_pixelx-1,bar_pixely,True,False,True,frontimage)
	Next
  old_bar_count = bar_count+1
  
	SetRenderImage(CreateRenderImage(UInt(ImageWidth(Im_Image)),UInt(ImageHeight(Im_Image))))						' cut the first line/row
'	SetMaskColor 19,55,51
	SetMaskColor 43,108,3
	Cls
	SetColor 255,255,255
	DrawImage(Im_Image,0,0)
	Im_Items=CreateImage(C_ItemX,C_ItemY,C_ItemCountX*C_ItemCountY,MASKEDIMAGE)
	For Local y=0 Until C_ItemCountY
		For Local x=0 Until C_ItemCountX
			GrabImage(Im_Items,x*(C_ItemX+1)+1,y*(C_ItemY+1)+1,x+(y*C_ItemCountX))
		Next
	Next
	SetClsColor 0,0,0
	SetMaskColor 0,0,0
	SetColor 100,255,100
	SetRenderImage(frontimage)
	Im_Image = Null
	SetImageHandle Im_Items,16,16

	SetColor 255,255,255

End Function

'---------------------------------------------------------------------------------------
Function RemovePlayerImages()
	For Local x = 0 Until C_MaxPlayer
		Im_Player_Exists[x] = True
	Next
	For Player = EachIn PlayerCollection
		If Im_Player_Exists[Player.Image] = True
		 	Im_Player[Player.Image].Image = Null
		 	Im_Player_Exists[Player.Image] = False
		EndIf
	Next
	
End Function

'---------------------------------------------------------------------------------------
Function LoadPlayerImages()

	For Local x = 0 Until C_MaxPlayer
		Im_Player_Exists[x] = False
	Next
	
	SetMaskColor 43,108,3
	SetClsColor 43,108,3
	SetColor 255,255,255
	For Player = EachIn PlayerCollection
		If Im_Player_Exists[Player.Image] = False
			Local TempImage:TImage = LoadImage("player/"+Im_Player[Player.Image].File$)
			SetRenderImage(CreateRenderImage(UInt(ImageWidth(TempImage)),UInt(ImageHeight(TempImage))))	
			Cls
			DrawImage(TempImage,0,0)
			If TempImage=Null Then
				RuntimeError  "Player file not found :"+Im_Player[Player.Image].File$
			EndIf
			
			Im_Player[Player.Image].Image=CreateImage(C_PlayerX,C_PlayerY,6*10,MASKEDIMAGE)
			For Local y=0 To 5
				For Local x=0 To 9
					GrabImage(Im_Player[Player.Image].Image,1+(x*(C_PlayerX+1)),1+(y*(C_PlayerY+1)),x+(y*10))
				Next
			Next
			SetImageHandle Im_player[Player.Image].Image,26,26			
	    Im_Player_Exists[Player.Image] = True
	    SetRenderImage(Null)
			TempImage = Null
		EndIf
	Next
	SetClsColor 0,0,0
	SetMaskColor 0,0,0
	
End Function

'---------------------------------------------------------------------------------------
Function LoadMenuPlayerImages()
	
	SetMaskColor(43,108,3)
	Im_Player_Menu=CreateImage(C_PlayerX,C_PlayerY,MaxPlayerImage+1,MASKEDIMAGE)
	SetClsColor 43,108,3
	SetColor 255,255,255
	Local x=0
	Repeat
		Local TempImage:TImage = LoadImage("player/"+Im_Player[x].File$)
		SetRenderImage(CreateRenderImage(UInt(ImageWidth(TempImage)),UInt(ImageHeight(TempImage))))
		Cls
		DrawImage(TempImage,0,0)
		If TempImage=Null Then
			RuntimeError  "Player file not found :"+Im_Player[x].File$
		EndIf
		GrabImage Im_Player_Menu,1,1,x
		SetRenderImage(Null)
		TempImage = Null
		x=x+1
	Until x > MaxPlayerImage
	SetImageHandle Im_Player_Menu,26,26	
	SetClsColor 0,0,0
	SetMaskColor 0,0,0
	
End Function


'------------------------------------------------------------------------------------ LoadSample
Function LoadSample(Nr,Name$,Loop)
'DebugLog "loading sample "+nr+":"+Name$
	If Nr=0 Then
		Local File:TStream=ReadFile(name$)
		SeekStream(File,24+4)
		WavPitch[Nr]=ReadByte(File) + ( ReadByte(File) * 256)
		CloseFile File
	EndIf
'DebugLog "loading sample "+nr+":"+Name$+" @ "+WavPitch[Nr]
	Local flags = 0
	if Loop flags = SOUND_LOOP
	Wav[Nr]=LoadSound(name$,flags)
	if Wav[Nr]<>Null Then
		wav_id[Nr]=AllocChannel()
		CueSound(Wav[Nr], wav_id[Nr])
	EndIf
End Function


'--------------------------------------------------------------------------------------- PlayWav
Function PlayWav(Nr,Pitch,Pan#)
	If Wav[Nr]=Null Then Return
	
	If Net_Type=2 Then										' Host?
		Local dat$=Nr								' build NetString
		SendNetMsg(55,dat$,Net_MyNetID,0,True)
	EndIf   	
	
	If Pan<>0 Then Pan=(Pan-400+C_OffX)/400
	wav_id[Nr] = AllocChannel()
	CueSound(Wav[Nr], wav_id[Nr])
	If Pitch<>0 Then
		SetChannelRate(wav_id[Nr],Pitch * (2 * WavPitch[Nr]) /100)
	EndIf
	If Pan<>0 Then
		SetChannelPan(wav_id[Nr],Pan)
	EndIf
	ResumeChannel(wav_id[Nr])
End Function


'--------------------------------------------------------------------------------------- StopAllSounds
Function StopAllSounds()
	For Local x = 0 Until C_MaxSounds
		If wav_id[x]<>Null Then StopChannel wav_id[x]
	Next
End Function



'--------------------------------------------------------------------------------- LoadAllSounds
Function LoadAllSounds()

	imageText (0,50,"Loading music list...",False,True, frontimage)
	
	MaxMusic=0
'	File=ReadFile("music.txt")
'	SeekFile (file,0)
'	Repeat
'		name$=ReadLine$(File)
'		MusicFile$(maxmusic)=name$
'		maxmusic = maxmusic + 1
'	Until (Eof(File)) Or (maxmusic=100) Or (name$="!END!")
'	MusicFile$(maxmusic-1)=""
'	MaxMusic=MaxMusic - 1
'	CloseFile(File)

	Local dir:Byte Ptr=ReadDir("music/ingame/")
	Repeat
		Local name$=NextFile$(dir)
		If name$="" Then Exit
		name$=Lower$(name$)
		If (name$<>".") And (name$<>"..") And ( (Instr(name$,".wav",1)<>0) Or (Instr(name$,".ogg",1)<>0) )  Then
			'DebugLog name$
			MusicFile$[MaxMusic]=Name$
			MaxMusic=MaxMusic+1
		EndIf
	Until MaxMusic >= 100
	CloseDir(dir)

  SetColor 100,255,100
  Local outtext$
  If MaxMusic = 1
		outtext$ = " file"
  Else
		outtext$ = " files"
  EndIf
	imageText (200,50,MaxMusic + outtext$,False,True, frontimage)
	SetColor 255,255,255

	If test_Terminal Then Return
'Return



	Local ls_x 						= 0
	Local ls_y 						= 100
	Local bar_offsetx			=	200
	Local bar_pixelx			=	10
	Local bar_pixely			=	20
	Local max_bars				=	40
	Local nr_of_sounds		=	69
	Local bar_count				=	0
	Local sound_count			=	0
	Local divider#				=	max_bars / Float(nr_of_sounds)
	
	imageText (ls_x,ls_y,"Loading sounds...",False, True,frontimage)
	
	For Local x=0 To max_bars-1
			DrawRect ls_x+bar_offsetx+x*bar_pixelx,ls_y,bar_pixelx-1,bar_pixely
	Next
	image_flip(frontimage,True)
	SetColor 100,255,100

	Local File:TStream=ReadFile("data/Sound.txt")
		
	Local sound_nr=1
	SeekStream(file,0)
	Local name$=ReadLine$(File)
	Repeat
		name$=ReadLine$(File)
		If Left$(name$,1)<>";" Then
			LoadSample(sound_nr,"sfx/"+name$,False)
			name$=ReadLine$(File)
			sound_count = sound_count+1
			
			bar_count = Floor(sound_count * divider +0.5)-1
			imagerect (ls_x+bar_offsetx+bar_count*bar_pixelx,ls_y,bar_pixelx-1,bar_pixely,True,False,True,frontimage)
				
		EndIf
		sound_nr = sound_nr + 1		
	Until (Eof(File)) Or (sound_nr=100) Or (name$=";!END!")
	CloseFile(File)

	SetColor 255,255,255

End Function


'-----------------------------------------------------------------------------------------------
'Function DrawAlpha(image, frame, x, y, alpha#)
'	nalpha# = 1 - alpha#
'    LockBuffer BackBuffer()
'    LockBuffer ImageBuffer(image,frame)
'    For xx = 0 To 9
'    	For yy = 0 To 9
'        	rgb1% = ReadPixelFast(xx,yy,ImageBuffer(image,frame))
            'If (rgb1% <> 2845669.0) And (rbg1%<>2845443.0) Then
'			r1% = ((rgb1 & $FF000000) Shr 16)
'			g1% = ((rgb1 & $FF00) Shr 8)
'			b1% = (rgb1 & $FF)
'			If (g1%<>108) And (g1%<>107) Then
				'rgb2% = ReadPixelFast(xx + x-5, yy + y, BackBuffer())
				'r2% = ((rgb2 & $FF000000) Shr 16)
				'g2% = ((rgb2 & $FF00) Shr 8)
				'b2% = (rgb2 & $FF)
				'r3 = r1%*alpha# + r2%*nalpha#
				'g3 = g1%*alpha# + g2%*nalpha#
				'b3 = b1%*alpha# + b2%*nalpha#
'				r3=r1
'				g3=g1
'				b3=b1
'				WritePixelFast(xx + x-5, yy + y, ((r3 Shl 16) + (g3 Shl 8) + b3), BackBuffer())
'			EndIf
'		Next
'	Next
'	UnlockBuffer ImageBuffer(image,frame)
'	UnlockBuffer BackBuffer()
'End Function
'
'
'-----------------------------------------------------------------------------------------------
'Function TEST_ImageCrypt(ImgBuf,Key1,Key2,Key3)
'	h=ImageHeight(ImgBuf)
'	w=ImageWidth(ImgBuf)
'	SetBuffer ImageBuffer(ImgBuf)
'	LockBuffer
'	For y=0 To h-1
'		For x=0 To w-1
'			If x=0 And y=0
'				rgb=ReadPixelFast(0,y)
'				kr=rgb Shr 16
'				kg=(rgb Shr 8) & $ff
'				kb=rgb & $ff
'			Else
'				rgb=ReadPixelFast(x,y)
'				r=(rgb Shr 16) Xor ((x+kr) Mod 256)
'				g=((rgb Shr 8) & $ff) Xor kg
'				b=(rgb & $ff) Xor ((y+kb) Mod 256)
'				kr=(kr+key1) Mod 255
'				kg=(kg+key2) Mod 255
'				kb=(kb+key3) Mod 255
'				rgb=(r Shl 16) + (g Shl 8) + b
'				WritePixelFast x,y,rgb	
'			EndIf
'		Next
'	Next
'	UnlockBuffer
'	SetBuffer FrontBuffer()
'End Function


'-----------------------------------------------------------------------------------------------
'Function FillPoly(vcount)
'	Local   a,b,c,d,t
'    Local   x0,x1,g0,g1
'    Local   x,y,w,h
'    buffer=GraphicsBuffer()
'    width=GraphicsWidth()
'    height=GraphicsHeight()
'    b=vcount-1
'    y=yval(0)
'    ' find top point
'    While c<>b
'	    c=c+1
'        yy=yval(c)
'        If yy<y y=yy d=c
'    Wend
'    c=d
'    t=c
'    ' draw top To bottom
'    While y<height
'    ' get Left gradient
'	    If y=yval(c)
'		    While y=yval(c)
'    		    x0=xval(c) Shl 16
'	            c=c+1
'	            If c>b c=a
'	            If c=t Return
'	            If y>yval(c) Return
'	        Wend
'	        h=yval(c)-y
'	        g0=((xval(c) Shl 16)-x0)/h
'	    EndIf
'    ' get Right gradient
'	    If y=yval(d)
'		    While y=yval(d)
'		        x1=xval(d) Shl 16
'	            d=d-1
'	            If d<a d=b
'	            If y>yval(d) Return
'	        Wend
'	        h=yval(d)-y
'	        g1=((xval(d) Shl 16)-x1)/h
'	    EndIf
'    ' calc horizontal span
'	    x=x1 Sar 16
'	    w=((x0 Sar 16)-x)+1
'    ' draw down To Next vert
'	    If (w>0 And y>-1 And x<width And x+w>0)
'		    If x<0 w=w+x x=0        'crop Left
'		    If x+w>width w=width-x  'crop Right
'		    Rect x,y,w,1
'    'DebugLog "hlin:"+x+","+y+","+w
'		EndIf
'	' Next
'	    x0=x0+g0
'    	x1=x1+g1
'	    y=y+1
'    Wend
'End Function


'-----------------------------------------------------------------------------------------------
'Function CrunchImage(Im)
'	TEST_ImageCrypt(Im,212,93,147)
'End Function

'-----------------------------------------------------------------------------------------------
Function imagetext(xpos,ypos,outtext$,clearscreen,vsync,image:TRenderImage)

	SetRenderImage(image)
	
	If clearscreen Then Cls
	     	
	DrawText outtext$,xpos,ypos

	image_flip(image,vsync)
	
	SetRenderImage(image) 'setbuffer oldbuffer
	
End Function


'-----------------------------------------------------------------------------------------------
Function imagerect(xpos,ypos,width, hight,fill,clearscreen,vsync,image:TRenderImage)

	SetRenderImage(image)
	
	If clearscreen Then Cls
	
	If fill
		DrawRect xpos,ypos,width,hight
	Else
		DrawRectFrame xpos,ypos,width,hight
	EndIf

	image_flip(image,vsync)
	
	SetRenderImage(image) 'setbuffer oldbuffer
	
End Function

'-----------------------------------------------------------------------------------------------
Function image_flip(image:TRenderImage,vsync)

	SetRenderImage Null

	DrawBlock image,0,0
	
	Flip vsync
	
	SetRenderImage(image) 'setbuffer oldbuffer
	
End Function



'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
Function PixelSwarmInit(nr,xstart,ystart,startsteps#=25,flashrgb=$ffffffff,kind=0,brightness#=0.5,screenw=800,screenh=600,state=0)

	PixelSwarmSetState(nr,"destroy")
	swarm[nr] = New swarmdata
	swarm[nr].kind           = kind
	swarm[nr].state          = state
	swarm[nr].counter        = startsteps
	swarm[nr].maxbrightness# = brightness#
	swarm[nr].screenw        = screenw
	swarm[nr].screenh        = screenh
	
	Local screenPix:TPixmap = GrabPixmap(0, 0, GraphicsWidth(), GraphicsHeight())
	
	Local k=2
	If (kind <> 2) Then k=5
	Local i=0
	While (i < screenw)
		Local j=0
		While (j < screenh)
		
			Local rgb= screenPix.ReadPixel(i,j)
			If (rgb <> $ff000000) Then
				Local pixel:pixeldata = New pixeldata
				pixel.nr             = nr
				If (kind = 2)
					pixel.xpos           = i
					pixel.ypos           = j
				Else
					pixel.xpos           = xstart
					pixel.ypos           = ystart
				EndIf
				pixel.xspeed#        = (i - xstart)/startsteps#
				pixel.yspeed#        = (j - ystart)/startsteps#
				If flashrgb = 0
					pixel.flashrgb	   = Rand($ff000000,$ffffffff)
				Else
					pixel.flashrgb	   = flashrgb
				EndIf
				pixel.sinangle       = Rand (360)
				pixel.sinfreq#       = Rnd(3,15)
				pixel.brightness#    = Rnd(brightness#)
	      pixel.brightnessdir# = Rnd(0.03,0.05)*((-1)^Rand(1,2))
				pixel.r              = (rgb Shr 16) & $FF
				pixel.g              = (rgb Shr 8)  & $FF	
				pixel.b              =  rgb         & $FF
				pixeldataCollection.AddLast(pixel)
			EndIf
			j=j+k
		Wend
		i=i+k
 	Wend
		
End Function



'-----------------------------------------------------------------------------------------------
Function PixelSwarmUpdate()

	Local screenPix:TPixmap = GrabPixmap(0, 0, GraphicsWidth(), GraphicsHeight())
		
		Local nr =100
		For Local pixel:pixeldata = EachIn pixeldataCollection
			If swarm[pixel.nr].state<>0
				If swarm[pixel.nr].state=1 And swarm[pixel.nr].kind <> 2
			  	If pixel.nr<>nr
						swarm[pixel.nr].counter = swarm[pixel.nr].counter-1
						nr=pixel.nr
						If swarm[pixel.nr].counter = 0	
							swarm[pixel.nr].state=2
			  		EndIf
					EndIf
			 	EndIf
			 	
			  If swarm[pixel.nr].kind=1 Or swarm[pixel.nr].state=1
			  	pixel.xpos = pixel.xpos+pixel.xspeed
					pixel.ypos = pixel.ypos+pixel.yspeed
					If swarm[pixel.nr].kind=2
						pixel.yspeed = pixel.yspeed+0.1
					EndIf
				EndIf
				
				
				pixel.brightness#       = pixel.brightness#+pixel.brightnessdir#
				If pixel.brightness#    > swarm[pixel.nr].maxbrightness# Then
					pixel.brightness#     = swarm[pixel.nr].maxbrightness#
					pixel.brightnessdir#  = -Rnd(0.03,0.05)
				ElseIf (swarm[pixel.nr].kind = 2 And pixel.brightness#< 0.06) Or (pixel.brightness#< -0.06) Then
					pixel.brightnessdir#  = Rnd(0.03,0.05)
				EndIf
				
				Local BigStar=False	
				If pixel.brightness# <0
					If Rand(5)=3
						BigStar=True
						pixel.rgb = $ffffffff
					ElseIf pixel.rgb <>$ffffffff
						pixel.rgb = pixel.flashrgb
					EndIf
				Else
					pixel.rgb = $ff000000
					Local cl = pixel.r*pixel.brightness#
					cl = cl Shl 16
					pixel.rgb = pixel.rgb + cl
					cl = pixel.g*pixel.brightness#
					cl = cl Shl 8
					pixel.rgb = pixel.rgb + cl
					cl = pixel.b*pixel.brightness#
					pixel.rgb = pixel.rgb + cl
				EndIf
				
				pixel.sinangle=pixel.sinangle+1

				Local xpos = pixel.xpos
				Local ypos = pixel.ypos
        If (swarm[pixel.nr].kind <> 2)
        	xpos = xpos+3*Sin(pixel.sinfreq*pixel.sinangle)+Sin(pixel.sinfreq*2*pixel.sinangle)
          ypos = ypos+3*Sin(pixel.sinfreq*1.5*pixel.sinangle)+Sin(pixel.sinfreq*3*pixel.sinangle)
        EndIf

				If xpos>swarm[pixel.nr].screenw-4 Or xpos<3 Or ypos>swarm[pixel.nr].screenh-4 Or ypos<3
					pixeldataCollection.Remove(pixel,False,False)
				Else
				
					screenPix.WritePixel xpos+0,ypos+0,pixel.rgb
					screenPix.WritePixel xpos+1,ypos+0,pixel.rgb
					screenPix.WritePixel xpos-1,ypos+0,pixel.rgb
					If (swarm[pixel.nr].kind <> 2)
						screenPix.WritePixel xpos+0,ypos+1,pixel.rgb
						screenPix.WritePixel xpos+0,ypos-1,pixel.rgb
					EndIf
					If BigStar
						screenPix.WritePixel xpos-2,ypos+0,pixel.rgb
						screenPix.WritePixel xpos+2,ypos+0,pixel.rgb
						screenPix.WritePixel xpos+0,ypos+2,pixel.rgb
						screenPix.WritePixel xpos+0,ypos-2,pixel.rgb
						screenPix.WritePixel xpos+1,ypos+1,pixel.rgb
						screenPix.WritePixel xpos+1,ypos-1,pixel.rgb
						screenPix.WritePixel xpos-1,ypos+1,pixel.rgb
						screenPix.WritePixel xpos-1,ypos-1,pixel.rgb
						screenPix.WritePixel xpos-3,ypos+0,pixel.rgb
						screenPix.WritePixel xpos+3,ypos+0,pixel.rgb
						screenPix.WritePixel xpos+0,ypos+3,pixel.rgb
						screenPix.WritePixel xpos+0,ypos-3,pixel.rgb
					EndIf
				EndIf
			EndIf
		Next
				
		DrawPixmap(screenPix, 0, 0)

End Function





'-----------------------------------------------------------------------------------------------
Function PixelSwarmSetState(nr,Method_$="activate1")

'swarm löschen, wenn alle pixel außerhalb
	Select Method_$
		Case "destroy"
			For Local pixel:pixeldata = EachIn pixeldataCollection
				If pixel.nr = nr
					pixeldataCollection.Remove(pixel,False,False)
				EndIf
			Next
			swarm[nr] = Null
			
		Case "destroyall"
			pixeldataCollection.Clear()
			For Local i=0 Until CMAXSWARMS
				If swarm[i] <> Null Then	swarm[i] = Null
			Next
			
		Case "explode"
			swarm[nr].state = 1
			For Local pixel:pixeldata = EachIn pixeldataCollection
				If pixel.nr = nr
					If swarm[nr].kind <> 2
						If Abs(pixel.xspeed) < 0.1 And Abs(pixel.yspeed) < 0.1
							pixeldataCollection.Remove(pixel,False,False)
						EndIf
					Else
						pixel.xspeed = Rnd(-3,3)
						pixel.yspeed = Rnd(-5,1)
					EndIf
				EndIf
			Next
		
		Case "explodeall"
			For Local i=0 Until CMAXSWARMS
				If swarm[i] <> Null Then	swarm[i].kind = 1
			Next
			For Local pixel:pixeldata = EachIn pixeldataCollection
				If Abs(pixel.xspeed) < 0.1 And Abs(pixel.yspeed) < 0.1
					pixeldataCollection.Remove(pixel,False,False)
				EndIf
			Next
		
		Case "activate1"
			swarm[nr].state = 1
			
		Case "activate2"
			swarm[nr].state = 2
	End Select
	
End Function


'-----------------------------------------------------------------------------------------------
Function UpdateSwarms(time)
	Local x=MilliSecs()	
	Repeat
		Cls
		PixelSwarmUpdate()
		WaitTimer(timer)
		Flip
	Until x+time<MilliSecs()
  
End Function


'-----------------------------------------------------------------------------------------------
Function starfield_init()
	For Local i=0 To 10000
		Local starfield:star = New star
		starfield.xpos = Rnd(-10000,10000)
		starfield.ypos = Rnd(-10000,10000)
		starfield.zpos = Rnd(1,30)
		starCollection.AddLast(starfield)
	Next
End Function



'-----------------------------------------------------------------------------------------------
Function starfield_update()
	Local screenPix:TPixmap = GrabPixmap(0, 0, GraphicsWidth(), GraphicsHeight())
			
	For Local starfield:star = EachIn starCollection	
		Local col  = starfield_calc_color(320,starfield.zpos)
		Local col2 = starfield_calc_color(200,starfield.zpos)
		Local col3 = starfield_calc_color(150,starfield.zpos)
		Local col4 = starfield_calc_color(100,starfield.zpos)

		Local xpos = (starfield.xpos*Sin(starfield_angle)+starfield.ypos*Cos(starfield_angle))/starfield.zpos+C_HalfScreenX
		Local ypos = (starfield.ypos*Sin(starfield_angle)-starfield.xpos*Cos(starfield_angle))/starfield.zpos+C_HalfScreenY
		
		drawpixel(screenPix,xpos+0,ypos+0,col)
		drawpixel(screenPix,xpos+1,ypos+0,col2)
		drawpixel(screenPix,xpos-1,ypos+0,col2)
		drawpixel(screenPix,xpos+0,ypos+1,col2)
		drawpixel(screenPix,xpos+0,ypos-1,col2)
		drawpixel(screenPix,xpos+1,ypos-1,col3)
		drawpixel(screenPix,xpos+1,ypos+1,col3)
		drawpixel(screenPix,xpos-1,ypos-1,col3)
		drawpixel(screenPix,xpos-1,ypos+1,col3)
		drawpixel(screenPix,xpos+2,ypos+0,col4)
		drawpixel(screenPix,xpos-2,ypos+0,col4)
		drawpixel(screenPix,xpos+0,ypos+2,col4)
		drawpixel(screenPix,xpos+0,ypos-2,col4)
		
		
		starfield.zpos = starfield.zpos-0.05
		If starfield.zpos <= 0
			starfield.zpos = 30
			starfield.xpos = Rnd(-10000,10000)
			starfield.ypos = Rnd(-10000,10000)
		End If
	Next
  starfield_angle=starfield_angle+0.2
  
  If Rand(30)=10

  	Local star:shooting_star = New shooting_star
  	star.xpos=Rand(C_ScreenX)
  	star.ypos=Rand(C_ScreenY)
  	star.xspeed=Rnd(-5,5)
  	star.yspeed=Rnd(-5,5)
  	star.speed_angle=Rnd(-3,3)
  	star.lifetime = Rand(20,40)
	shooting_starCollection.AddLast(star)
	EndIf
	
	For Local star:shooting_star = EachIn shooting_starCollection
		star.lifetime = star.lifetime-1
		If star.lifetime = 0
			shooting_starCollection.Remove(star,False,False)
		Else
		  star.xpos=star.xpos+star.xspeed
		  star.ypos=star.ypos+star.yspeed
		  If star.xspeed>0
		  	star.xspeed=star.xspeed+0.2
		  Else
		  	star.xspeed=star.xspeed-0.2
		  EndIf
		  If star.yspeed>0
		  	star.yspeed=star.yspeed+0.2
		  Else
		  	star.yspeed=star.yspeed-0.2
		  EndIf
		  Local xspeed#=Cos(star.speed_angle)*star.xspeed+Sin(star.speed_angle)*star.yspeed
		  Local yspeed#=Cos(star.speed_angle)*star.yspeed-Sin(star.speed_angle)*star.xspeed

		  star.xspeed=xspeed
		  star.yspeed=yspeed
		
		  Local col  = starfield_calc_color(300,star.lifetime*0.6)
			Local col2 = starfield_calc_color(250,star.lifetime*0.6)
			Local col3 = starfield_calc_color(200,star.lifetime*0.6)
			Local col4 = starfield_calc_color(150,star.lifetime*0.6)
		
			drawpixel(screenPix,Int(star.xpos+0),Int(star.ypos+0),col)
			drawpixel(screenPix,Int(star.xpos+1),Int(star.ypos+0),col)
			drawpixel(screenPix,Int(star.xpos+2),Int(star.ypos+0),col3)
			drawpixel(screenPix,Int(star.xpos+3),Int(star.ypos+0),col4)
			drawpixel(screenPix,Int(star.xpos-1),Int(star.ypos+0),col)
			drawpixel(screenPix,Int(star.xpos-2),Int(star.ypos+0),col3)
			drawpixel(screenPix,Int(star.xpos-3),Int(star.ypos+0),col4)
			drawpixel(screenPix,Int(star.xpos+0),Int(star.ypos+1),col)
			drawpixel(screenPix,Int(star.xpos+1),Int(star.ypos+1),col2)
			drawpixel(screenPix,Int(star.xpos-1),Int(star.ypos+1),col2)
			drawpixel(screenPix,Int(star.xpos+0),Int(star.ypos-1),col)
			drawpixel(screenPix,Int(star.xpos+1),Int(star.ypos-1),col2)
			drawpixel(screenPix,Int(star.xpos-1),Int(star.ypos-1),col2)
      drawpixel(screenPix,Int(star.xpos+0),Int(star.ypos+2),col3)
      drawpixel(screenPix,Int(star.xpos+0),Int(star.ypos+3),col4)
      drawpixel(screenPix,Int(star.xpos+0),Int(star.ypos-2),col3)
      drawpixel(screenPix,Int(star.xpos+0),Int(star.ypos-3),col4)

		EndIf		
	Next
	
	DrawPixmap(screenPix, 0, 0)
End Function
	
	
	
'-----------------------------------------------------------------------------------------------	
Function starfield_destroy()
	starCollection.Clear()
	shooting_starCollection.Clear()
End Function	
	
	
	
	
'-----------------------------------------------------------------------------------------------	
Function drawpixel(screenPix:TPixmap,xpos,ypos,col)
	If xpos>=0 And xpos<C_ScreenX And ypos>=0 And ypos<C_ScreenY And col>$FF222222
		WritePixel screenPix,xpos,ypos,col
	End If
End Function



'-----------------------------------------------------------------------------------------------
Function starfield_calc_color(offset,zpos#)
	Local col  = -10*zpos+offset
	If col  > 255 Then
		col = 255
	ElseIf col < 0 Then
		col = 0
	EndIf
	col  = $FF000000+col *$10000+col *$100+col
	Return col
End Function




Function GetInputAscii$(Name$)

	Local i=0
If Right(Name$,5)="RIGHT"
	i=1
Else If Right(Name$,2)="UP"
	i=2
Else If Right(Name$,4)="DOWN"
	i=3
Else If Right(Name$,4)="BOMB"
	i=4
Else If Right(Name$,5)="PAUSE"
	i=5	
EndIf
			
Local j=Int(Mid(Name$,9,1))

Local tmp = InpDeviceCode[(j-1)*6+i,1]
Local txt$

'Keyboard
If B_PlayerDevice = 0
	Select tmp
	
	Case KEY_1
	txt$="1"
	Case KEY_2
	txt$="2"
	Case KEY_3
	txt$="3"
	Case KEY_4
	txt$="4"
	Case KEY_5
	txt$="5"
	Case KEY_6
	txt$="6"
	Case KEY_7
	txt$="7"
	Case KEY_8
	txt$="8"
	Case KEY_8
	txt$="9"	
	Case KEY_0
	txt$="0"	
	Case KEY_MINUS
	txt$="ß"	
	Case KEY_EQUALS
	txt$="´"
	Case KEY_BACKSPACE
	txt$="Backspace"
	Case KEY_TAB
	txt$="Tabulator"
	Case KEY_Q
	txt$="Q"
	Case KEY_W
	txt$="W"
	Case KEY_E
	txt$="E"
	Case KEY_R
	txt$="R"
	Case KEY_T
	txt$="T"
	Case KEY_Y
	txt$="Z"	
	Case KEY_U
	txt$="U"	
	Case KEY_I
	txt$="I"	
	Case KEY_O
	txt$="O"
	Case KEY_P
	txt$="P"
	Case KEY_OPENBRACKET
	txt$="Ü"
	Case KEY_CLOSEBRACKET
	txt$="+"
	Case KEY_RETURN
	txt$="Enter"
	Case KEY_LCONTROL
	txt$="CTRL LEFT"
	Case KEY_A
	txt$="A"
	Case KEY_S
	txt$="S"	
	Case KEY_D
	txt$="D"	
	Case KEY_F
	txt$="F"		
	Case KEY_G
	txt$="G"
	Case KEY_H
	txt$="H"
	Case KEY_J
	txt$="J"
	Case KEY_K
	txt$="K"
	Case KEY_L
	txt$="L"
	Case KEY_SEMICOLON
	txt$="Ö"
	Case KEY_QUOTES
	txt$="Ä"
'	Case 41
'	txt$="^"	
	Case KEY_LSHIFT
	txt$="Shift Left"	
'	Case 43
'	txt$="#"
	Case KEY_Z
	txt$="Y"
	Case KEY_X
	txt$="X"
	Case KEY_C
	txt$="C"
	Case KEY_V
	txt$="V"
	Case KEY_B
	txt$="B"
	Case KEY_N
	txt$="N"
	Case KEY_M
	txt$="M"
	Case KEY_COMMA
	txt$=","	
	Case KEY_PERIOD
	txt$="."	
	Case KEY_SLASH
	txt$="-"	
	Case KEY_RSHIFT
	txt$="Shift Right"
	Case KEY_NUMMULTIPLY
	txt$="Num *"
	Case KEY_LALT
	txt$="Alt Left"
	Case KEY_SPACE
	txt$="Space"
'	Case 58
'	txt$="Shift Lock"
	Case KEY_F1
	txt$="F1"
	Case KEY_F2
	txt$="F2"
	Case KEY_F3
	txt$="F3"	
	Case KEY_F4
	txt$="F4"	
	Case KEY_F5
	txt$="F5"
	Case KEY_F6
	txt$="F6"
	Case KEY_F7
	txt$="F7"
	Case KEY_F8
	txt$="F8"
	Case KEY_F9
	txt$="F9"
	Case KEY_F10
	txt$="F10"
'	Case KEY_NUMLOCK
'	txt$="Num Lock"
'	Case KEY_SCROLL
'	txt$="Roll"
	Case KEY_NUM7
	txt$="Num 7"	
	Case KEY_NUM8
	txt$="Num 8"	
	Case KEY_NUM9
	txt$="Num 9"
	Case KEY_NUMSUBTRACT
	txt$="Num -"
	Case KEY_NUM4
	txt$="Num 4"
	Case KEY_NUM5
	txt$="Num 5"
	Case KEY_NUM6
	txt$="Num 6"
	Case KEY_NUMADD
	txt$="Num +"
	Case KEY_NUM1
	txt$="Num 1"
	Case KEY_NUM2
	txt$="Num 2"
	Case KEY_NUM3
	txt$="Num 3"	
	Case KEY_NUM0
	txt$="Num 0"	
	Case KEY_NUMDECIMAL
	txt$="Num ,"		
'	Case 86
'	txt$="<>"
	Case KEY_F11
	txt$="F11"
	Case KEY_F12
	txt$="F12"
	Case KEY_ENTER
	txt$="Num Enter"
	Case KEY_RCONTROL
	txt$="Ctrl Right"
	Case KEY_NUMDIVIDE
	txt$="Num /"	
	Case KEY_PRINT
	txt$="Print"	
	Case KEY_RALT
	txt$="Alt Right"
'	Case KEY_PAUSE
'	txt$="Pause"	
	Case KEY_HOME
	txt$="Pos1"	
	Case KEY_UP
	txt$="Cursor Up"		
	Case KEY_PAGEUP
	txt$="Up"
	Case KEY_LEFT
	txt$="Cursor Left"
	Case KEY_RIGHT
	txt$="Cursor Right"
	Case KEY_END
	txt$="End"
	Case KEY_DOWN
	txt$="Cursor Down"
	Case KEY_PAGEDOWN
	txt$="Down"	
	Case KEY_INSERT
	txt$="Insert"	
	Case KEY_LSYS
	txt$="Windows Left"
	Case KEY_RSYS
	txt$="Windows Right"	
	Case KEY_DELETE
	txt$ = ""
	InpDeviceCode[(j-1)*6+i,1]=0
	Default
	txt$ = "#"+tmp
	'InpDeviceCode[(j-1)*6+i,1]=0
	End Select
	
'Joypad
Else

	If tmp < 7 And tmp > 0
		Select tmp	
		Case 1
		txt$="X-Axis 1"
		Case 2
		txt$="Y-Axis 1"
		Case 3
		txt$="X-Axis 2"
		Case 4
		txt$="Y-Axis 2"
		Case 5
		txt$="X-Axis 3"
		Case 6
		txt$="Y-Axis 3"
		Default
		End Select
	ElseIf tmp > 19
		txt$="Button "+(tmp-19)
	Else
		txt$=""
		InpDeviceCode[(j-1)*6+i,1]=0
	EndIf
	
EndIf

Return txt$

End Function


'-----------------------------------------------------------------------------------------------	
Function create_blurballs(direction=0)

blurpage = CreateRenderImage(BLUR_W,BLUR_H)',1,1)
'Create divide table
For Local t = 0 Until DIV_NUM
	div[t] = t / 5
Next
'give random values For speed, position etc
For Local c=0 To MAX_BALL
	Local b:ball 	 =		New ball
	b.x = 		Rnd(0,BLUR_W-1)
	b.y = 		Rnd(0,BLUR_H-1)
	If direction = 1 Then
		b.x_s = 	Rnd(0.5,1.5)
	Else
		b.x_s = 	Rnd(-1,1)
	EndIf
	b.y_s = 	Rnd(-1,1)
	ballCollection.AddLast(b)
	'pick a color For the pixel
	Local r = Rand(0,1)
	Select r
		Case 0
			b.r = 255
			b.g = Rand(30,100)
		Case 1 b.r = Rand(36,255)
	End Select
Next
End Function

'-----------------------------------------------------------------------------------------------	
Function destroy_blurballs()

blurpage = Null

ballCollection.Clear()

End Function

'-----------------------------------------------------------------------------------------------	


Function draw_blurballs()
	For Local b:ball = EachIn ballCollection
	'Move Pixels
	b.x = b.x + b.x_s
	b.y = b.y + b.y_s
	'Check position
	If b.x < 0 Then
		b.x = BLUR_W-1
	ElseIf b.x >= BLUR_W Then
		b.x = 0
	EndIf
	If b.y < 0 Then
		b.y = BLUR_H-1
	ElseIf b.y >= BLUR_H Then
		b.y = 0
	EndIf
	'add the pixels color val To the col values in the array
	Local cr = b.r + (in[b.x,b.y] Shr 16)
	If cr > 255 Then cr = 255
	Local cg = b.g + (in[b.x,b.y] & $FF00)Shr 8
	If cg > 255 Then cg = 255
	Local cb = b.b + (in[b.x,b.y] & $FF)
	If cb > 255 Then cb = 255
	in[b.x,b.y] = cr Shl 16 | cg Shl 8 | cb
	Next     	
	'set buffer To page Then lock the buffer
	SetRenderImage(blurpage)
	Local r%,g%,b%
	GetColor(r,g,b)
	'Start X loop
	For Local x = 0 Until BLUR_W
		Local xm = x - 1, xp = x + 1
		'Check we dont go outside X array bounderies
		If xm < 0 Then
			xm = BLUR_W-1
		ElseIf xp > BLUR_W-1 Then
			xp = 0
		EndIf
		'start y loop
		For Local y = 0 Until BLUR_H
			Local ym = y - 1, yp = y + 1
			'Check Y array bounds
			If ym < 0 Then
				ym = BLUR_H - 1
			ElseIf yp > BLUR_H - 1 Then
				yp = 0
			EndIf
			'Add together 5 pixel red values And divide by 5
			'For average
			Local cr = in[x,y] Shr 16
			cr = cr + (in[x,ym] Shr 16)
			cr = cr + (in[x,yp] Shr 16)
			cr = cr + (in[xm,y] Shr 16)
			cr = cr + (in[xp,y] Shr 16)
			cr = div[cr] - 1
			If(cr < 0)cr = 0
			Local cg = (in[x,y] & $FF00)Shr 8
			cg = cg + (in[x,ym] & $FF00)Shr 8
			cg = cg + (in[x,yp] & $FF00)Shr 8
			cg = cg + (in[xm,y] & $FF00)Shr 8
			cg = cg + (in[xp,y] & $FF00)Shr 8
			cg = div[cg] - 1
			If(cg < 0)cg = 0
			Local cb = (in[x,y] & $FF)
			cb = cb + (in[x,ym] & $FF)
			cb = cb + (in[x,yp] & $FF)
			cb = cb + (in[xm,y] & $FF)
			cb = cb + (in[xp,y] & $FF)
			cb = div[cb] - 1
			If(cb < 0)cb = 0
			'Write back values To IN array
			in[x,y] = cr Shl 16 | cg Shl 8 | cb
			SetColor(cr,cg,cb)
			Plot(x,y)
			'WritePixelFast x,y,in[x,y] TODO: maybe use pixmap?
		Next
	Next
	SetColor(r,g,b)
SetRenderImage(Null)
TileImage blurpage,0,0
End Function

'-----------------------------------------------------------------------------------------------	
Function updatealpha(alpha)

		If alpha < 0 Then alpha = 0
		If alpha > 255 Then alpha = 255
		Local previousBlend = GetBlend()
		Local r%,g%,b%
		GetColor(r,g,b)
		SetBlend(ALPHABLEND)
		SetColor 0,0,0
		SetAlpha Float(alpha) / 255.0
		DrawRect 0,0,C_ScreenX,C_ScreenY
		SetAlpha 1.0
		SetColor r,g,b
		SetBlend(previousBlend)

End Function


'-----------------------------------------------------------------------------------------------	
Function fadealpha(action$)

	Select action$
	Case "init"
	  gamma_cnt = 0
	  Return 1
	Case "darken"
		updatealpha(gamma_cnt)
		If gamma_cnt < 255
			gamma_cnt = gamma_cnt +8
			Return 0
		Else
			Return 1
		EndIf
	Case "lighten"
		updatealpha(255 + gamma_cnt)
		If gamma_cnt > -255
			gamma_cnt = gamma_cnt -8
			Return 0
		Else
			Return 1
		EndIf	
	End Select
End Function



'-----------------------------------------------------------------------------------------------
Function init_starsky()
	For Local i=0 To 350
	Local starsky:starskydata = New starskydata
	starsky.xpos = Rand (C_ScreenX - 1)
	starsky.ypos = Rand (C_ScreenY - 1)
	starsky.brightness = Rand(70,220)
	starsky.dir = Rand (3,6)
	starskydataCollection.AddLast(starsky)
	Next
End Function


'-----------------------------------------------------------------------------------------------


Function update_starsky()

	Local screenPix:TPixmap = GrabPixmap(0, 0, GraphicsWidth(), GraphicsHeight())
	
	For Local starsky:starskydata = EachIn starskydataCollection
		
			starsky.brightness = starsky.brightness-starsky.dir
			If (starsky.brightness < 70)
				starsky.brightness = 70
			  starsky.dir = Rand(-6,-3)
			ElseIf (starsky.brightness > 220)
				starsky.brightness = 220
			  starsky.dir = Rand(3,6)
			EndIf

		Local rgb = $ff000000+(starsky.brightness Shl 16) + (starsky.brightness Shl 8) + starsky.brightness
		screenPix.WritePixel starsky.xpos, starsky.ypos, rgb
	Next
	
	DrawPixmap(screenPix, 0, 0)
	
End Function

'-----------------------------------------------------------------------------------------------


Function destroy_starsky()
	starskydataCollection.Clear()
End Function


'-----------------------------------------------------------------------------------------------
'
'
'Function init_fire()
'
'	dim fire(firew,fireh)
'	fireimg=CreateImage(firew+1,fireh*2+2,1,MASKEDIMAGE)
'	For x=0 To firew
'  	fire(x,fireh)=70
'	Next
'  For i=0 To 30
'    For y=0 To fireh-1
'    	For x=0 To firew
'      	fire(x,y)=fire(x,y+1)-2
'			Next
'  	Next
'  	For x=0 To firew
'    	fire(x,fireh)=fire(x,fireh)+Rand(20)-10
'  	Next
'  	For x=1 To firew-1
'    	fire(x,fireh)=(fire(x-1,fireh)+fire(x,fireh)*3+fire(x+1,fireh))/5
'  	Next
'  	For x=0 To firew
'    	If fire(x,fireh)>127 Then fire(x,fireh)=127
'  	Next
'	Next
'End Function
'
'-----------------------------------------------------------------------------------------------
'
'Function update_fire()
'  Color 0,0,0
'	Rect firex,firey,firew+1,fireh*2+2,1
'  LockBuffer backbuffer()
'  For y=0 To fireh-1
'    For x=0 To firew
'      fire(x,y)=fire(x,y+1)-2
'      If fire(x,y)=>0 Then WritePixelFast firex+x,firey+y*2,fire(x,y)*$20000
'    Next
'  Next
'  For x=0 To firew
'    fire(x,fireh)=fire(x,fireh)+Rand(20)-10
'  Next
'  For x=1 To firew-1
'    fire(x,fireh)=(fire(x-1,fireh)+fire(x,fireh)*3+fire(x+1,fireh))/5
'  Next
'  For x=0 To firew
'    If fire(x,fireh)>127 Then fire(x,fireh)=127
'    If fire(x,fireh)>0 Then WritePixelFast firex+x,firey+fireh*2,fire(x,fireh)*$20100
'  Next
'  UnlockBuffer backbuffer()
'  GrabImage fireimg,firex,firey,0
'  DrawImage fireimg,firex,firey+1
'
'End Function
'
'
'-----------------------------------------------------------------------------------------------
'
'Function destroy_fire()
'	
'	Dim fire(0,0)
'	FreeImage fireimg
'	
'End Function
'




'-----------------------------------------------------------------------------------------------
Function GlitterInit(anzahl=100,xstart=0,xend=800,ystart=0,yend=600)

	Local k=anzahl
	Local screenPix:TPixmap = GrabPixmap(0, 0, GraphicsWidth(), GraphicsHeight())
	While k <> 0
		Local i=Rand(xstart,xend-1)
		Local j=Rand(ystart,yend-1)
		Local rgb= screenPix.ReadPixel (i,j)
		If (rgb <> $ff000000) Then
			Local glitter:glitterdata = New glitterdata
			glitter.xpos = i
			glitter.ypos = j
			glitter.timeout = Rand(500)
			glitter.alpha = 0
			glitter.speed = Rand(30,50)
			glitterdataCollection.AddLast(glitter)
			k=k-1
		EndIf
	Wend
		
End Function

'-----------------------------------------------------------------------------------------------


'-----------------------------------------------------------------------------------------------
Function GlitterUpdate()

	Local screenPix:TPixmap = GrabPixmap(0, 0, GraphicsWidth(), GraphicsHeight())
	For Local glitter:glitterdata = EachIn glitterdataCollection
		If glitter.timeout = 0 Then
			For Local i=-5 To 5
				DrawPixelAlpha(glitter.xpos+i, glitter.ypos, glitter.alpha-Abs(i)*30,screenPix)
				DrawPixelAlpha(glitter.xpos, glitter.ypos+i, glitter.alpha-Abs(i)*30,screenPix)
			Next			
			glitter.alpha = glitter.alpha + glitter.speed
			If glitter.alpha > 255 Then
				glitter.alpha = 255
				glitter.speed = glitter.speed * -1
			ElseIf glitter.alpha < 0 Then
				glitter.timeout = Rand(200,1000)
				glitter.alpha = 0
				glitter.speed = Rand(30,50)
			EndIf
		Else
			glitter.timeout = glitter.timeout-1
		EndIf
	Next
	DrawPixmap(screenPix, 0, 0)
End Function

'-----------------------------------------------------------------------------------------------



'-----------------------------------------------------------------------------------------------	
Function GlitterDestroy(xstart=0,xend=800,ystart=0,yend=600)

For Local glitter:glitterdata = EachIn glitterdataCollection
		If glitter.xpos >= xstart And glitter.xpos <= xend And glitter.ypos >= ystart And glitter.ypos <= yend
			glitterdataCollection.Remove(glitter,False,False)
		EndIf
Next

End Function



'-----------------------------------------------------------------------------------------------	
Function DrawPixelAlpha(xpos,ypos,alpha,screenPix:TPixmap)
  if xpos>=0 And xpos<screenPix.width And ypos>=0 And ypos<screenPix.height Then
	Local rgb2= screenPix.ReadPixel (xpos,ypos)
	Local r2  = ((rgb2 & $FF000000) Shr 16)
	Local g2  = ((rgb2 & $FF00) Shr 8)
	Local b2  = (rgb2 & $FF)
	
	Local nalpha
	If(alpha < 0) Then alpha = 0
	nalpha = 255-alpha
  Local r3  = (255*alpha + r2*nalpha) Shr 8
  Local g3  = (255*alpha + g2*nalpha) Shr 8
  Local b3  = (255*alpha + b2*nalpha) Shr 8

	screenPix.WritePixel xpos,ypos,((r3 Shl 16) + (g3 Shl 8) + b3)
  EndIf
End Function


			
'-----------------------------------------------------------------------------------------------

Function PlaySong(dir$)
  If backmusic
'  	x# = 1.0
'  	For i=0 To 100
'  		channelvolume backmusic_chn,x
'  		x = x-0.05
'  		WaitTimer(Timer)
'  	Next
		StopChannel(backmusic_chn)
		backmusic_chn = Null
		backmusic = Null
	EndIf
	If dir <> ""
		backmusic = LoadSound(dir, SOUND_LOOP)
		If backmusic
			backmusic_chn = PlaySound (backmusic)
		EndIf
	EndIf
End Function		



'-----------------------------------------------------------------------------------------------
Function Rotating_Logo_Init()
	
	logo_state = 0
	logo_angle = 0	
	logo_angle2= 0
	
	Local screenPix:TPixmap = GrabPixmap(0, 0, GraphicsWidth(), GraphicsHeight())
	Local i=0
	While (i < 800)
		Local j=0
		While (j < 600)
			Local rgb= screenPix.ReadPixel (i,j)
			If (rgb <> $ff000000) Then	
				Local logopixel:logopixeldata = New logopixeldata
				logopixel.xpos          = i-400
				logopixel.ypos          = j-300
				logopixel.rgb           = rgb
				logopixeldataCollection.AddLast(logopixel)
			EndIf
			j=j+1
 		Wend
 		i=i+1
 	Wend
End Function

'-----------------------------------------------------------------------------------------------
Function Rotating_Logo_Update(xoff=0,yoff=0)

	Local screenPix:TPixmap = GrabPixmap(0, 0, GraphicsWidth(), GraphicsHeight())
	
	For Local logopixel:logopixeldata = EachIn logopixeldataCollection

		Local xpos2 = logopixel.xpos*Sin(logo_angle2)
								
		Local xpos = (xpos2*Cos(logo_angle)+logopixel.ypos*Sin(logo_angle))/1.5+400+xoff
		Local ypos = (logopixel.ypos*Cos(logo_angle)-xpos2*Sin(logo_angle))/1.5+300+yoff
		
	  If (xpos < 800 And xpos > 0 And ypos <600 And ypos > 0) Then
			screenPix.WritePixel xpos,ypos,logopixel.rgb
		EndIf
	Next
							
	DrawPixmap(screenPix, 0, 0)
  logo_angle = 360*Cos (logo_angle2*0.15)
  logo_angle2=logo_angle2-5.75
End Function

'-----------------------------------------------------------------------------------------------
Function Rotating_Logo_destroy()

	logopixeldataCollection.Clear()
	
End Function


'-----------------------------------------------------------------------------------------------
Function DrawRectFrame(x#,y#,w#,h#)

	DrawLine x, y, x + w, y         ' Top
	DrawLine x, y + h, x + w, y + h ' Bottom
	DrawLine x, y, x, y + h         ' Left
	DrawLine x + w, y, x + w, y + h ' Right
	
End Function

Function DrawBlock(image: TImage, x#, y#, frame%=0)

	Local previousBlend = GetBlend()
	SetBlend(SOLIDBLEND)
	Local r%,g%,b%
	GetColor(r,g,b)
	SetColor 255,255,255
	DrawImage image,x,y,frame
	SetBlend(previousBlend)
	SetColor r,g,b

End Function

Function DrawBlockRect(image: TImage, x#, y#, rx#, ry#, w#, h#)

	Local previousBlend = GetBlend()
	SetBlend(SOLIDBLEND)
	Local r%,g%,b%
	GetColor(r,g,b)
	SetColor 255,255,255
	DrawSubImageRect image,x,y,w,h,rx,ry,w,h
	SetBlend(previousBlend)
	SetColor r,g,b

End Function
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------
'-----------------------------------------------------------------------------------------------


'Function debug(txt$)
'	Repeat
'		Cls
'		color 255,255,255
'  	setfont debugfont
'		text 20,20,availvidmem()+"/"+totalvidmem()
'		text 20,40,txt
'		WaitTimer(Timer)
'		Flip
'	Until KeyHit(KEY_ESCAPE)
'End Function