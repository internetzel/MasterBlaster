'-----------------------------------------------------------------------------------------------
' Master Blaster

' Data-Package
'
'-----------------------------------------------------------------------------------------------


Const Wav_Music=0

Const Wav_MouseClick=1
Const Wav_MouseError=2
Const Wav_MouseStartGame=3
Const Wav_ShitBomb=4
Const Wav_ShrinkingStart=5
Const Wav_DrawnGame=6
Const Wav_KickBomb=7
Const Wav_RollingBomb=8
Const Wav_RollingBombBlocked=9
Const Wav_DropBomb=10
Const Wav_Yell3=11
Const Wav_Yell2=12
Const Wav_Yell1=13
Const Wav_YellGO=14
Const Wav_Shrinksound=15
Const Wav_Goodbye=16
Const Wav_GotCup=17
Const Wav_Winner=18
Const Wav_Alarm=19
Const Wav_SuperRound1=20
Const Wav_SuperRound2=21
Const Wav_Death3=22
Const Wav_Death4=23
Const Wav_Death5=24
Const Wav_Death6=25
Const Wav_Death7=26
Const Wav_Death8=27
Const Wav_Death9=28
Const Wav_Death10=29
Const Wav_Death11=30
Const Wav_Death12=31
Const Wav_Death13=32
Const Wav_Death14=33
Const Wav_Death15=34
Const Wav_Pause=35
Const Wav_PUp_Fire=36
Const Wav_PUp_Bomb=37
Const Wav_PUp_Speed=38
Const Wav_PUp_KickBomb=39
Const Wav_PUp_TimeBomb=40
Const Wav_PUp_ControlBomb=41
Const Wav_PUp_YinYang=42
Const Wav_PUp_Fist=43
Const Wav_PUp_Ghost=44
Const Wav_PUp_Stop=45
Const Wav_PUp_Superman=46
Const Wav_PUp_Coin=47
Const Wav_PUp_Ankh=48
Const Wav_PUp_Sword=49
Const Wav_PUp_Bag=50
Const Wav_PUp_Mine=51
Const Wav_PUp_Q_Darkness=52
Const Wav_PUp_Q_InputInverted=53
Const Wav_PUp_Q_SmallBomb=54
Const Wav_PUp_Q_WallBomb=55
Const Wav_PUp_Q_NoBomb=56
Const Wav_PUp_Q_Bombshit=57
Const Wav_PUp_Q_SlowDown=58
Const Wav_PUp_Q_FastIgnition=59
Const Wav_PUp_Q_FullBomb=60
Const Wav_PUp_Q_NukeBomb=61
Const Wav_PUpeee=62
Const Wav_PUpfff=63
Const Wav_SlidingWall=64
Const Wav_SlidingWallBlocked=65
Const Wav_HittingWall=66
Const Wav_WheelofFortune=67

Const Wav_BoomSheep=68
Const Wav_BoomSmall=69
Const Wav_Boom=70		' +++16
Const Wav_Danger=86

Const Wav_FireWorxStart=87
Const Wav_FireWorxBoom=88
Const Wav_Crowd=89
Const Wav_Fanfare=90

'--- Leveldata -----------
' 1=Iron, 2=spaceholder

#Leveldata
DefData "Normal_2"								' Levelname
DefData 18,18									' X,Y
DefData 150									' No. of bricks
DefData 2										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Normal_3"								' Levelname
DefData 18,18									' X,Y
DefData 147									' No. of bricks
DefData 3										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 9,9
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,9,9,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,9,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Normal_4"								' Levelname
DefData 18,18									' X,Y
DefData 144									' No. of bricks
DefData 4										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Normal_5"								' Levelname
DefData 18,18									' X,Y
DefData 141									' No. of bricks
DefData 5										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 9,9
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,9,9,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,9,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Normal_6"								' Levelname
DefData 18,18									' X,Y
DefData 138									' No. of bricks
DefData 6										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,9
DefData 17,9
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Normal_7"								' Levelname
DefData 18,18									' X,Y
DefData 135									' No. of bricks
DefData 7										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,9
DefData 17,9
DefData 9,9
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,9,9,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,9,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Normal_8"								' Levelname
DefData 18,18									' X,Y
DefData 132									' No. of bricks
DefData 8										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,9
DefData 17,9
DefData 9,1
DefData 9,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,9,9,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,9,1,0,1,0,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,0,1,0,1,9,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,9,9,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Normal_9"								' Levelname
DefData 18,18									' X,Y
DefData 129									' No. of bricks
DefData 9										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,9
DefData 17,9
DefData 9,1
DefData 9,17
DefData 9,9
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,9,9,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,9,1,0,1,0,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,9,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,9,9,9,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,0,1,0,1,9,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,0,1,0,1,9,1,0,1,0,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,9,9,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1


DefData "Empty_2"								' Levelname
DefData 18,18									' X,Y
DefData 200									' No. of bricks
DefData 2										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Empty_3"								' Levelname
DefData 18,18									' X,Y
DefData 197									' No. of bricks
DefData 3										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 9,9
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,9,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,9,9,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Empty_4"								' Levelname
DefData 18,18									' X,Y
DefData 194									' No. of bricks
DefData 4										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 1,17
DefData 17,1
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Empty_5"								' Levelname
DefData 18,18									' X,Y
DefData 191									' No. of bricks
DefData 5										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 1,17
DefData 9,9
DefData 17,1
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,9,9,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,9,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Empty_6"								' Levelname
DefData 18,18									' X,Y
DefData 188									' No. of bricks
DefData 6										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 1,9
DefData 1,17
DefData 17,1
DefData 17,9
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Empty_7"								' Levelname
DefData 18,18									' X,Y
DefData 185									' No. of bricks
DefData 7										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 1,9
DefData 1,17
DefData 9,9
DefData 17,1
DefData 17,9
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,9,0,0,0,0,0,9,9,0,0,0,0,0,0,9,9,1
DefData 1,0,0,0,0,0,0,0,0,9,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Empty_8"								' Levelname
DefData 18,18									' X,Y
DefData 182									' No. of bricks
DefData 8										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 1,9
DefData 1,17
DefData 17,1
DefData 17,9
DefData 17,17
DefData 9,1
DefData 9,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,9,9,0,0,0,0,0,9,9,1
DefData 1,9,0,0,0,0,0,0,0,9,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,9,0,0,0,0,0,0,0,9,1
DefData 1,9,9,0,0,0,0,0,9,9,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Empty_9"								' Levelname
DefData 18,18									' X,Y
DefData 179									' No. of bricks
DefData 9										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 1,9
DefData 1,17
DefData 17,1
DefData 17,9
DefData 17,17
DefData 9,9
DefData 9,1
DefData 9,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,9,9,0,0,0,0,0,0,9,9,1
DefData 1,9,0,0,0,0,0,0,0,9,0,0,0,0,0,0,0,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,1
DefData 1,9,9,0,0,0,0,0,0,9,9,0,0,0,0,0,9,9,1
DefData 1,9,0,0,0,0,0,0,0,9,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,0,0,0,0,0,0,0,9,0,0,0,0,0,0,0,9,1
DefData 1,9,9,0,0,0,0,0,9,9,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1



DefData "Maze_2"								' Levelname
DefData 18,18									' X,Y
DefData 150									' No. of bricks
DefData 2										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Maze_3"								' Levelname
DefData 18,18									' X,Y
DefData 147									' No. of bricks
DefData 3										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 9,9
DefData 17,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,9,9,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,9,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Maze_4"								' Levelname
DefData 18,18									' X,Y
DefData 144									' No. of bricks
DefData 4										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Maze_5"								' Levelname
DefData 18,18									' X,Y
DefData 141									' No. of bricks
DefData 5										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 9,9
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,9,9,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,9,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Maze_6"								' Levelname
DefData 18,18									' X,Y
DefData 138									' No. of bricks
DefData 6										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,9
DefData 17,9
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Maze_7"								' Levelname
DefData 18,18									' X,Y
DefData 135									' No. of bricks
DefData 7										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,9
DefData 17,9
DefData 9,9
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,1,1,0,1,9,1,0,1,1,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,9,9,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Maze_8"								' Levelname
DefData 18,18									' X,Y
DefData 132									' No. of bricks
DefData 8										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,9
DefData 17,9
DefData 9,1
DefData 9,17
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,9,9,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,1,1,0,1,9,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,0,0,0,0,0,0,0,0,9,9,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,9,1,0,1,1,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,9,9,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

DefData "Maze_9"								' Levelname
DefData 18,18									' X,Y
DefData 129									' No. of bricks
DefData 9										' No. of Startpoints
DefData 1,1									' Startpoints
DefData 17,17
DefData 1,17
DefData 17,1
DefData 1,9
DefData 17,9
DefData 9,1
DefData 9,17
DefData 9,9
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
DefData 1,9,9,0,0,0,0,0,0,9,9,0,0,0,0,0,9,9,1
DefData 1,9,1,0,1,1,1,0,1,9,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,9,1,0,1,1,1,0,1,0,1
DefData 1,9,9,0,0,0,0,0,0,9,9,0,0,0,0,0,9,9,1
DefData 1,0,1,0,1,1,1,0,1,0,1,0,1,1,1,0,1,9,1
DefData 1,0,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1
DefData 1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
DefData 1,0,1,0,0,0,0,0,1,0,1,0,0,0,0,0,1,0,1
DefData 1,0,1,0,1,0,1,1,1,0,1,1,1,0,1,0,1,0,1
DefData 1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1
DefData 1,9,1,0,1,1,1,0,1,9,1,0,1,1,1,0,1,9,1
DefData 1,9,9,0,0,0,0,0,9,9,0,0,0,0,0,0,9,9,1
DefData 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1


DefData "END"

#Anim_Player
'--- Player-AnimTypes ----------

' Nr, Frame,Animation-Time,Next
DefData   0, 0,0,  0	'nothing

Const A_P_Down=1
DefData   1, 0, 8,  2	'down1
DefData   2, 1, 0,  3	'
DefData   3, 2, 8,  4	'down3
DefData   4, 1, 0,  5	'
DefData   5, 0, 8,  6	'down5
DefData   6, 3, 0,  7	'
DefData   7, 4, 8,  8	'down7
DefData   8, 3, 0,  1	'

Const A_P_Right=9
DefData   9, 5, 4, 10	'right1
DefData  10, 6, 4, 11	'
DefData  11, 7, 4, 12	'
DefData  12, 6, 4, 13	'
DefData  13, 5, 4, 14	'
DefData  14, 8, 4, 15	'
DefData  15, 9, 4, 16	'
DefData  16, 8, 4,  9	'

Const A_P_Left=17
DefData  17,10, 4, 18  'left1
DefData  18,11, 4, 19	'
DefData  19,12, 4, 20	'
DefData  20,11, 4, 21	'
DefData  21,10, 4, 22	'
DefData  22,13, 4, 23	'
DefData  23,14, 4, 24	'
DefData  24,13, 4, 17	'

Const A_P_Up=25
DefData  25,15, 4, 26	'Up1
DefData  26,16, 4, 27	'
DefData  27,17, 4, 28	'
DefData  28,16, 4, 29	'
DefData  29,15, 4, 30	'
DefData  30,18, 4, 31	'
DefData  31,19, 4, 32	'
DefData  32,18, 4, 25	'

Const A_P_StandRight=33
DefData  33, 5, 0, 33	'

Const A_P_StandDown=34
DefData  34, 0, 0, 34	'

Const A_P_StandLeft=35
DefData  35,10, 0, 35	'

Const A_P_StandUp=36
DefData  36,15, 0, 36	'

Const A_P_Death=37
DefData  37,20, 3,  38	' DEATH
DefData  38,21, 3,  39	'
DefData  39,22, 3,  40	'
DefData  40,23, 3,  41	'
DefData  41,24, 3,  42	'
DefData  42,25, 3,  43	'
DefData  43,26, 3,  44	'
DefData  44,27, 3,  45	'
DefData  45,28, 3,  46	'
DefData  46,29, 3,  47	'
DefData  47,30, 3,  48	'
DefData  48,31, 3,  49	'
DefData  49,32, 3,  50	' -
DefData  50,33, 3,  51	' -
DefData  51,34, 3,  52	' -
DefData  52,35, 3,  53	' -
DefData  53,36, 3,  54	' -
DefData  54,37, 3,  55	' -
DefData  55,38, 3,  56	' -
DefData  56,39, 3,  0	' -

Const A_P_Controling=57
DefData  57,50, 1,  58	'
DefData  58,51, 1,  59 '
DefData  59,52, 1,  60	'
DefData  60,51, 1,  61	'
DefData  61,50, 1,  62	'
DefData  62,53, 1,  63	'
DefData  63,54, 1,  64	'
DefData  64,53, 1,  57	'

Const A_P_Ammount=64


' --- Properties For Items ------
Const Is_Free=0
Const Is_Iron=(1 Shl 0)
Const Is_Wall=(1 Shl 1)
Const Is_Bomb=(1 Shl 2)
Const Is_PUp=(1 Shl 3)
Const Is_Flame=(1 Shl 4)
Const Is_Wall0=(1 Shl 5)
Const Is_Wall1=(1 Shl 6)
Const Is_Wall2=(1 Shl 7)
Const Is_Else=(1 Shl 8)
Const Is_Ice=(1 Shl 9)

#Anim_Items
' --- Item-AnimTypes ------------

'Nr, Frame, Type ,PUp ,ATime ,Next

DefData   0,0	,0		,0	,0	,0		'RESERVED

Const I_Free=1
DefData   1,0	,0		,0	,0	,1		'Free

Const I_Iron=2
DefData   2,33	,1		,0	,0	,2		'Iron

Const I_Wall=3
DefData   3, 1	,2      ,0	,0	,3		'Wall

Const I_Bomb=4
DefData   4, 55,4   	,0	,4	,5		'Bomb
DefData   5, 56,4   	,0	,4	,6		'
DefData   6, 57,4   	,0	,4	,7		'
DefData   7, 56,4    	,0	,4	,8		'
DefData   8, 55,4     	,0	,4	,9		'
DefData   9, 58,4      ,0	,4	,10 	'
DefData  10, 59,4   	,0	,4	,11		'
DefData  11, 58,4   	,0	,4	,4 		'

Const I_BombLeft=12
DefData  12, 55,4   	,0	,2	,13		'
DefData  13,110,4   	,0	,2	,14		'
DefData  14,111,4   	,0	,2	,15 	'
DefData  15,112,4   	,0	,2	,16		'
DefData  16,113,4   	,0	,2	,17 	'
DefData  17,114,4   	,0	,2	,18		'
DefData  18,115,4   	,0	,2	,19		'
DefData  19,116,4   	,0	,2	,12		'


DefData  20,59	,4   	,0	,2	,21		' FREE
DefData  21,58	,4   	,0	,2	,22		' FREE
DefData  22,57	,4   	,0	,2	,23		' FREE
DefData  23,56 ,4   	,0	,2	,24		' FREE
DefData  24,55 ,4   	,0	,2	,4		' FREE


Const I_Explosion=25
DefData  25,77 ,16  	,0	,1  ,26		' Explosion
DefData  26,78 ,16     ,0	,1	,27		'
DefData  27,79 ,16  	,0	,1	,28		'
DefData  28,80 ,16  	,0	,1	,29		'
DefData  29,81 ,16  	,0	,1	,30		'
DefData  30,82 ,16  	,0	,1	,31		'
DefData  31,83 ,16  	,0	,1	,32		'
DefData  32,84 ,16  	,0	,1	,33		'
DefData  33,85 ,16     ,0	,1	,34		'
DefData  34,86 ,16 	,0	,1	,35		'
DefData  35,87 ,0 		,0	,1	,0 		'

Const I_RootExplosion=36
DefData  36,77 ,16		,0	,0	,36		' Explosion-Root

Const I_CrumbleWall1=37
DefData  37, 2	,64   	,0	,0	,37		' Crumble-Wall 1

Const I_CrumbleWall2=38
DefData  38,4	,128  	,0	,0	,38		' Crumble-Wall 2

Const I_Wall_Crumbles=39
DefData  39, 4	,256  	,0	,4	,40		' Wall-Crumbles
DefData  40, 5	,256  	,0	,4	,41		'
DefData  41, 6	,256  	,0	,4	,42		'
DefData  42, 7	,256  	,0	,4	,43		'
DefData  43, 8	,256  	,0	,4	,44		'
DefData  44, 9	,256  	,0	,4	,45		'
DefData  45,10	,256  	,0	,4	,0		'
DefData  46, 0	,256  	,0	,4	,41		' -
DefData  47, 0	,256  	,0	,4	,41		' -
DefData  48, 0	,256  	,0	,4	,41		' -

Const I_Wall_Burns=49
DefData  49,12	,256 	,0	,2	,50		' Wall - Burns
DefData  50,13 ,256  	,0	,12	,51		'
DefData  51,14 ,256  	,0	,2	,52		'
DefData  52,15 ,256	,0	,2	,53		'
DefData  53,16 ,256	,0	,2	,54		'
DefData  54,17 ,256 	,0	,2	,55		'
DefData  55,18 ,256 	,0	,2	,56		'
DefData  56,19 ,256 	,0	,2	,0 		'
DefData  57,20 ,256 	,0	,2	,58		' -
DefData  58,21 ,256 	,0	,2	,0 		' -


Const I_CrumbleWall0=59
DefData  59, 1	,32   	,0	,0	,59		' Crumble-Wall 0



Const I_PUpBomb=60
DefData  60,88	,8      ,1	,0	,60		'PowerUp Bomb
Const I_PUpFire=61
DefData  61,89	,8      ,2	,0	,61		'PowerUp Fire
Const I_PUpSpeed=62
DefData  62,90	,8      ,3	,0	,62		'PowerUp Speed
Const I_PUpKickBomb=63
DefData  63,101,8      ,4	,0	,63		'PowerUp KickBomb
Const I_PUpUnknown=64
DefData  64,92	,8      ,5	,0	,64		'PowerUp ???
Const I_PUpTimeBomb=65
DefData  65,91 ,8      ,6	,0	,65		'PowerUp TimeBomb
Const I_PUpDeath=66
DefData  66,105,8      ,7	,0	,66		'PowerUp Death
Const I_PUpYinYang=67
DefData  67,93	,8      ,8	,0	,67		'PowerUp YinYang
Const I_PUpFist=68
DefData  68,102,8      ,9	,0	,68		'PowerUp Fist
Const I_PUpGhost=69
DefData  69,94	,8      ,10	,0	,69		'PowerUp Ghost
Const I_PUpControl=70
DefData  70,95	,8      ,11	,0	,70		'PowerUp Control
Const I_PUpStop=71
DefData  71,96	,8      ,12	,0	,71		'PowerUp Stop
Const I_PUpSuperman=72
DefData  72,97	,8      ,13	,0	,72		'PowerUp Superman
Const I_PUpCoin=73
DefData  73,98	,8      ,14	,0	,73		'PowerUp Coin
Const I_PUpAnkh=74
DefData  74,99	,8      ,15	,0	,74		'PowerUp Ankh
Const I_PUpSword=75
DefData  75,100,8      ,16	,0	,75		'PowerUp Sword
Const I_PUpBag=76
DefData  76,103,8      ,17	,0	,76		'PowerUp Bag
Const I_PUpMine=77
DefData  77,104,8      ,18	,0	,77		'PowerUp Mine

DefData  78,33	,8      ,19	,0	,78		'PowerUp ???-
DefData  79,33	,8      ,20	,0	,79		'PowerUp ???-
DefData  80,33	,8      ,21	,0	,80		'PowerUp ???-
DefData  81,33	,8      ,22	,0	,81		'PowerUp ???-
DefData  82,33	,8      ,23	,0	,82		'PowerUp ???-
DefData  83,33	,8      ,24	,0	,83		'PowerUp ???-
DefData  84,33	,8      ,25	,0	,84		'PowerUp ???-
DefData  85,33	,8      ,26	,0	,85		'PowerUp 
DefData  86,33	,8      ,27	,0	,86		'PowerUp 
DefData  87,33	,8      ,28	,0	,87		'PowerUp 
DefData  88,33	,8      ,29	,0	,88		'PowerUp 
DefData  89,33	,8      ,30	,0	,89		'PowerUp 

Const I_Shrinking=90
DefData  90,34	,1		,0	,2	,91		'Shrinking
DefData  91,35	,1		,0	,2	,92		'
DefData  92,36	,1		,0	,2	,93		'
DefData  93,37	,1		,0	,2	,94		'
DefData  94,38	,1		,0	,2	,95		'
DefData  95,39	,1		,0	,2	,96		'
DefData  96,40	,1		,0	,2	,97		'
DefData  97,41	,1		,0	,2	,98		'
DefData  98,42	,1		,0	,2	,99		'
DefData  99,33	,1		,0	,2	,2		'

Const I_Ice=100
DefData 100,22 ,512	,0	,0	,90		'Free-ICE


Const I_Wall_Builds=101
DefData 101,19	,256 	,0	,2	,102	' Wall - Builds
DefData 102,18 ,256  	,0	,2 	,103	'
DefData 103,17 ,256  	,0	,2	,104	'
DefData 104,16 ,256	,0	,2	,105	'
DefData 105,15 ,256	,0	,2	,106	'
DefData 106,14 ,256 	,0	,2	,107	'
DefData 107,13 ,256 	,0	,2	,108	'
DefData 108,12 ,256 	,0	,2	,3		'
DefData 109,13 ,256 	,0	,2	,58		' -
DefData 110,12 ,256 	,0	,2	,0 		' -

Const I_BombRight=111
DefData 111, 55,4   	,0	,2	,112	'
DefData 112,116,4   	,0	,2	,113	'
DefData 113,115,4   	,0	,2	,114	'
DefData 114,114,4   	,0	,2	,115	'
DefData 115,113,4   	,0	,2	,116	'
DefData 116,112,4   	,0	,2	,117	'
DefData 117,111,4   	,0	,2	,118	'
DefData 118,110,4   	,0	,2	,111    '

Const I_BombUp=119
DefData 119, 55,4   	,0	,2	,120	'
DefData 120, 65,4   	,0	,2	,121	'
DefData 121, 64,4   	,0	,2	,122	'
DefData 122,114,4   	,0	,2	,123	'
DefData 123, 63,4   	,0	,2	,124	'
DefData 124, 62,4   	,0	,2	,125	'
DefData 125, 61,4   	,0	,2	,126	'
DefData 126, 60,4   	,0	,2	,119    '

Const I_BombDown=127
DefData 127, 55,4   	,0	,2	,128	'
DefData 128, 60,4   	,0	,2	,129	'
DefData 129, 61,4   	,0	,2	,130	'
DefData 130, 62,4   	,0	,2	,131	'
DefData 131, 63,4   	,0	,2	,132	'
DefData 132,114,4   	,0	,2	,133	'
DefData 133, 64,4   	,0	,2	,134	'
DefData 134, 65,4   	,0	,2	,127    '

Const I_Bomb2=135
DefData 135, 44,4   	,0	,4	,136	'Bomb2
DefData 136, 45,4   	,0	,4	,137	'
DefData 137, 46,4   	,0	,4	,138	'
DefData 138, 45,4    	,0	,4	,139	'
DefData 139, 44,4     	,0	,4	,140	'
DefData 140, 47,4      ,0	,4	,141 	'
DefData 141, 48,4   	,0	,4	,142	'
DefData 142, 47,4   	,0	,4	,135	'

Const I_Bomb2Left=143
DefData 143, 44,4   	,0	,2	,144	'
DefData 144, 22,4   	,0	,2	,145	'
DefData 145, 23,4   	,0	,2	,146 	'
DefData 146, 24,4   	,0	,2	,147	'
DefData 147, 25,4   	,0	,2	,148 	'
DefData 148, 26,4   	,0	,2	,149	'
DefData 149, 27,4   	,0	,2	,150	'
DefData 150, 28,4   	,0	,2	,143	'

Const I_Bomb2Right=151
DefData 151, 44,4   	,0	,2	,152	'
DefData 152, 28,4   	,0	,2	,153	'
DefData 153, 27,4   	,0	,2	,154	'
DefData 154, 26,4   	,0	,2	,155	'
DefData 155, 25,4   	,0	,2	,156	'
DefData 156, 24,4   	,0	,2	,157	'
DefData 157, 23,4   	,0	,2	,158	'
DefData 158, 22,4   	,0	,2	,151    '

Const I_Bomb2Down=159
DefData 159, 44,4   	,0	,2	,160	'
DefData 160, 49,4   	,0	,2	,161	'
DefData 161, 50,4   	,0	,2	,162	'
DefData 162, 51,4   	,0	,2	,163	'
DefData 163, 52,4   	,0	,2	,164	'
DefData 164, 26,4   	,0	,2	,165	'
DefData 165, 53,4   	,0	,2	,166	'
DefData 166, 54,4   	,0	,2	,159    '

Const I_Bomb2Up=167
DefData 167, 44,4   	,0	,2	,168	'
DefData 168, 54,4   	,0	,2	,169	'
DefData 169, 53,4   	,0	,2	,170	'
DefData 170, 26,4   	,0	,2	,171	'
DefData 171, 52,4   	,0	,2	,172	'
DefData 172, 51,4   	,0	,2	,173	'
DefData 173, 50,4   	,0	,2	,174	'
DefData 174, 49,4   	,0	,2	,167    '



Const I_Bomb3=175
DefData 175, 121,4   	,0	,4	,176	'Bomb3
DefData 176, 122,4   	,0	,4	,177	'
DefData 177, 123,4   	,0	,4	,178	'
DefData 178, 122,4     ,0	,4	,179	'
DefData 179, 121,4     ,0	,4	,180	'
DefData 180, 124,4     ,0	,4	,181 	'
DefData 181, 125,4   	,0	,4	,182	'
DefData 182, 124,4   	,0	,4	,175	'

Const I_Bomb3Left=183
DefData 183, 122,4   	,0	,2	,184	'
DefData 184, 132,4   	,0	,2	,185	'
DefData 185, 133,4   	,0	,2	,186 	'
DefData 186, 134,4   	,0	,2	,187	'
DefData 187, 135,4   	,0	,2	,188 	'
DefData 188, 136,4   	,0	,2	,189	'
DefData 189, 137,4   	,0	,2	,190	'
DefData 190, 138,4   	,0	,2	,183	'

Const I_Bomb3Right=191
DefData 191, 122,4   	,0	,2	,192	'
DefData 192, 138,4   	,0	,2	,193	'
DefData 193, 137,4   	,0	,2	,194	'
DefData 194, 136,4   	,0	,2	,195	'
DefData 195, 135,4   	,0	,2	,196	'
DefData 196, 134,4   	,0	,2	,197	'
DefData 197, 133,4   	,0	,2	,198	'
DefData 198, 132,4   	,0	,2	,191    '

Const I_Bomb3Down=199
DefData 199, 122,4   	,0	,2	,200	'
DefData 200, 126,4   	,0	,2	,201	'
DefData 201, 127,4   	,0	,2	,202	'
DefData 202, 128,4   	,0	,2	,203	'
DefData 203, 129,4   	,0	,2	,204	'
DefData 204, 136,4   	,0	,2	,205	'
DefData 205, 130,4   	,0	,2	,206	'
DefData 206, 131,4   	,0	,2	,199    '

Const I_Bomb3Up=207
DefData 207, 122,4   	,0	,2	,208	'
DefData 208, 131,4   	,0	,2	,209	'
DefData 209, 130,4   	,0	,2	,210	'
DefData 210, 136,4   	,0	,2	,211	'
DefData 211, 129,4   	,0	,2	,212	'
DefData 212, 128,4   	,0	,2	,213	'
DefData 213, 127,4   	,0	,2	,214	'
DefData 214, 126,4   	,0	,2	,207    '


DefData 175,22 ,0		,0	,0	,90		'Free-ICE
DefData 111,22 ,0		,0	,0	,90		'Free-ICE
DefData 111,22 ,0		,0	,0	,90		'Free-ICE
DefData 111,22 ,0		,0	,0	,90		'Free-ICE


Const I_Ammount=215					'End OF DATA