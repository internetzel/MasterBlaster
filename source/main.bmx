' Master Blaster
'
' V2006 1.0
'
' (c) 2006 Alexander Ivanof
'
'-----------------------------------------------------------------------------------------------
Strict
Import Collections.ObjectList
Import BRL.GNet
Import Image.GIF
Import BRL.FileSystem

' Inside a .app bundle the runtime sets the working directory to the
' bundle's parent folder. Switch to the bundle's Resources directory so
' relative resource paths (gfx/, font/, data/, ...) resolve correctly.
Local BundlePos% = Instr(Lower$(AppFile), ".app/")
If BundlePos% > 0 Then
	Local BundleLen% = BundlePos% + 3
	Local ResourcesDir$ = AppFile[..BundleLen%] + "/Contents/Resources"
	If FileType(ResourcesDir$)=2 Then ChangeDir ResourcesDir$
EndIf

Graphics 800,600
HideMouse()

Include "game_globals.bmx"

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
	If Left$(Lower$(Cmd$),4)="/ip=" Then IPAddress$=Mid$(Cmd$,5)
	If Left$(Lower$(Cmd$),6)="/port=" Then netgame_listen_port=Int(Mid$(Cmd$,7))
Next

Graphics C_ScreenX,C_ScreenY,C_ScreenDepth
SetClsColor 0,0,0
SetBlend ALPHABLEND
Cls

frontimage = CreateRenderImage(C_ScreenX,C_ScreenY)
SetRenderImage(frontimage)
Cls

Font_24=LoadImageFont( "font/ComicRelief-Regular.ttf",17,SMOOTHFONT )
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
	Net_HostID=0
	Net_ReadyCounter=0
	Net_GotGO=False
	Net_Chat$=""
	Action$=""
	ShopPlayer=0
	Shop_LastSentKeys=-1
	Shop_LastSentPlayer=0
	gGotMap=False
	gGotPlayer=False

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


	Local OldStatus=0

	Repeat								' GAMELOOP <<<<<<<<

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
				gGotMap=False
				gGotPlayer=False
				ItemCollection.Clear()
				For Local i=0 Until C_MaxItems
					Item[i]=Null
				Next
				InitRound()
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
