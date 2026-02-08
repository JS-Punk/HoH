class HoH_ApocalipsisGameType extends HoH_GameType
	config;
var() string EndGameBossClassI;
var() string EndGameBossClassII;
var() string EndGameBossClassIII;
var int bNumBoss;
var class<FDApocalipsisMonstersCollection> ApocalipsisMonsterCollection;

simulated function PrepareSpecialSquadsFromGameType()
{
    if(KFGameLength == GL_Short)
    {
        FinalWave = 6;
    }
}
simulated function PrepareSpecialSquadsFromCollection()
{
    if(KFGameLength == GL_Short)
    {
        FinalWave = 6;
    }
}
simulated function SetupWave()
{
	local int i,j;
	local float NewMaxMonsters;
	local float DifficultyMod, NumPlayersMod;
	local int UsedNumPlayers;

	if(WaveNum > 15)
	{
		SetupRandomWave();
		return;
	}
	TraderProblemLevel = 0;
	rewardFlag=false;
	ZombiesKilled=0;
	WaveMonsters = 0;
	WaveNumClasses = 0;
	NewMaxMonsters = Waves[WaveNum].WaveMaxMonsters;

    if(GameDifficulty >= 8.0)
    {
        DifficultyMod=2.3;
    }		
    else if(GameDifficulty >= 7.0)
    {
        DifficultyMod=2.0;
    }
    else if(GameDifficulty >= 5.0)
    {
        DifficultyMod=1.7;
    }
    else if(GameDifficulty >= 4.0)
    {
        DifficultyMod=1.5;
    }
    else if(GameDifficulty >= 2.0)
    {
        DifficultyMod=1.3;
    }
    else
    {
        DifficultyMod=1.0;
    }
    UsedNumPlayers = NumPlayers;

	switch(UsedNumPlayers)
	{
		case 1:
			NumPlayersMod=1;
			break;
		case 2:
			NumPlayersMod=2;
			break;
		case 3:
			NumPlayersMod=2.75;
			break;
		case 4:
			NumPlayersMod=3.5;
			break;
		case 5:
			NumPlayersMod=4;
			break;
		case 6:
			NumPlayersMod=4.5;
			break;
        default:
            NumPlayersMod=UsedNumPlayers*0.8;
	}
    NewMaxMonsters 		= NewMaxMonsters * DifficultyMod * NumPlayersMod;
    TotalMaxMonsters 	= Clamp(NewMaxMonsters,5,450);
	MaxMonsters 		= Clamp(TotalMaxMonsters,5,MaxZombiesOnce);

	KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters=TotalMaxMonsters;
	KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonstersOn=false;
	WaveEndTime 		= Level.TimeSeconds + Waves[WaveNum].WaveDuration;
	AdjustedDifficulty 	= GameDifficulty + Waves[WaveNum].WaveDifficulty;

	j = ZedSpawnList.Length;
	for(i=0; i<j; i++)
		ZedSpawnList[i].Reset();
	j = 1;
	SquadsToUse.Length = 0;

	for(i=0; i<InitSquads.Length; i++)
	{
		if((j & Waves[WaveNum].WaveMask) != 0)
		{
            SquadsToUse.Insert(0,1);
            SquadsToUse[0] = i;
		}
		j *= 2;
	}
    InitialSquadsToUseSize = SquadsToUse.Length;
    bUsedSpecialSquad=false;
    SpecialListCounter=1;
	BuildNextSquad();
}
State MatchInProgress
{
    function bool UpdateMonsterCount()
    {
        local Controller C;
        local int i,j;

        For(C=Level.ControllerList; C!=None; C=C.NextController)
        {
            if(C.Pawn!=None && C.Pawn.Health>0)
            {
                if(Monster(C.Pawn)!=None)
                     i++;
                else j++;
            }
        }
        NumMonsters = i;
        Return (j>0);
    }
    function bool BootShopPlayers()
    {
        local int i,j;
        local bool bRes;

        j = ShopList.Length;
        for(i=0; i<j; i++)
        {
            if(ShopList[i].BootPlayers())
                bRes = True;
        }
        Return bRes;
    }
    function OpenShops()
    {
        local int i;
        local Controller C;

        bTradingDoorsOpen = True;

        for(i=0; i<ShopList.Length; i++)
        {
            if(ShopList[i].bAlwaysClosed)
                continue;
            if(ShopList[i].bAlwaysEnabled)
            {
                ShopList[i].OpenShop();
            }
        }
        if(KFGameReplicationInfo(GameReplicationInfo).CurrentShop == none)
        {
            SelectShop();
        }
        KFGameReplicationInfo(GameReplicationInfo).CurrentShop.OpenShop();

        For(C=Level.ControllerList; C!=None; C=C.NextController)
        {
            if(C.Pawn!=None && C.Pawn.Health>0)
            {
                if(KFPlayerController(C) !=None)
                {
                    KFPlayerController(C).SetShowPathToTrader(true);

                    if(WaveNum < FinalWave)
                    {
                        KFPlayerController(C).ClientLocationalVoiceMessage(C.PlayerReplicationInfo, none, 'TRADER', 2);
                    }
                    else
                    {
                        KFPlayerController(C).ClientLocationalVoiceMessage(C.PlayerReplicationInfo, none, 'TRADER', 3);
                    }
                    KFPlayerController(C).CheckForHint(31);
                    HintTime_1 = Level.TimeSeconds + 11;
                }
            }
        }
    }
    function CloseShops()
    {
        local int i;
        local Controller C;

        bTradingDoorsOpen = False;
        for(i=0; i<ShopList.Length; i++)
        {
            if (ShopList[i].bCurrentlyOpen)
                ShopList[i].CloseShop();
        }
        SelectShop();

        for(C = Level.ControllerList; C != none; C = C.NextController)
        {
            if(C.Pawn != none && C.Pawn.Health > 0)
            {
                if(KFPlayerController(C) != none)
                {
                    KFPlayerController(C).SetShowPathToTrader(false);
                    KFPlayerController(C).ClientForceCollectGarbage();

                    if(WaveNum < FinalWave - 1)
                    {
                        KFPlayerController(C).ClientLocationalVoiceMessage(C.PlayerReplicationInfo, none, 'TRADER', 6);
                    }
                }
            }
        }
    }
    function Timer()
    {
        local Controller C;

        Global.Timer();

        if(Level.TimeSeconds > HintTime_1 && bTradingDoorsOpen && bShowHint_2)
        {
            for(C = Level.ControllerList; C != None; C = C.NextController)
            {
                if(C.Pawn != none && C.Pawn.Health > 0)
                {
                    KFPlayerController(C).CheckForHint(32);
                    HintTime_2 = Level.TimeSeconds + 11;
                }
            }
            bShowHint_2 = false;
        }
        if(Level.TimeSeconds > HintTime_2 && bTradingDoorsOpen && bShowHint_3)
        {
            for(C = Level.ControllerList; C != None; C = C.NextController)
            {
                if(C.Pawn != None && C.Pawn.Health > 0)
                {
                    KFPlayerController(C).CheckForHint(33);
                }
            }
            bShowHint_3 = false;
        }
        if(!bFinalStartup)
        {
            bFinalStartup = true;
            PlayStartupMessage();
        }
        ElapsedTime++;
        GameReplicationInfo.ElapsedTime = ElapsedTime;
        if(!UpdateMonsterCount())
        {
            EndGame(None,"TimeLimit");
            Return;
        }
        if(bUpdateViewTargs)
            UpdateViews();

        if(bWaveBossInProgress)
        {
            if(bTradingDoorsOpen)
            {
                CloseShops();
                TraderProblemLevel = 0;
            }
            if(TraderProblemLevel<4)
            {
                if(BootShopPlayers()) TraderProblemLevel = 0;
                else TraderProblemLevel++;
            }
            if(!bHasSetViewYet && TotalMaxMonsters<=0 && NumMonsters>0)
            {
                bHasSetViewYet = True;
                for(C = Level.ControllerList; C != None; C = C.NextController)
				{	
                    if(C.Pawn!=None && KFMonster(C.Pawn)!=None && KFMonster(C.Pawn).MakeGrandEntry())
                    {
                        ViewingBoss = KFMonster(C.Pawn);
                        Break;
                    }
				}	
                if(ViewingBoss!=None)
                {
                    ViewingBoss.bAlwaysRelevant = True;
                    for(C = Level.ControllerList; C != None; C = C.NextController)
                    {
                        if(PlayerController(C)!=None)
                        {
                            PlayerController(C).SetViewTarget(ViewingBoss);
                            PlayerController(C).ClientSetViewTarget(ViewingBoss);
                            PlayerController(C).bBehindView = True;
                            PlayerController(C).ClientSetBehindView(True);
                            PlayerController(C).ClientSetMusic(BossBattleSong[Rand(TotalBossBattleSong)],MTRAN_FastFade);
                        }
                        if(C.PlayerReplicationInfo!=None && bRespawnOnBoss)
                        {
                            C.PlayerReplicationInfo.bOutOfLives = false;
                            C.PlayerReplicationInfo.NumLives = 0;
                            if((C.Pawn == None) && !C.PlayerReplicationInfo.bOnlySpectator && PlayerController(C)!=None) C.GotoState('PlayerWaiting');
                        }
                    }
                }
            }
            else if(ViewingBoss!=None && !ViewingBoss.bShotAnim)
            {
                ViewingBoss = None;
                for(C = Level.ControllerList; C != None; C = C.NextController)
				{	
                    if(PlayerController(C)!=None)
                    {
                        if(C.Pawn==None && !C.PlayerReplicationInfo.bOnlySpectator && bRespawnOnBoss)
                            C.ServerReStartPlayer();
                        if(C.Pawn!=None)
                        {
                            PlayerController(C).SetViewTarget(C.Pawn);
                            PlayerController(C).ClientSetViewTarget(C.Pawn);
                        }
                        else
                        {
                            PlayerController(C).SetViewTarget(C);
                            PlayerController(C).ClientSetViewTarget(C);
                        }
                        PlayerController(C).bBehindView = False;
                        PlayerController(C).ClientSetBehindView(False);
                    }
			}	
            }
            if(TotalMaxMonsters<=0 || (Level.TimeSeconds>WaveEndTime))
            {
                if(NumMonsters <= 0) DoWaveEnd();
            }
            else AddBoss();
        }
        else if(bWaveInProgress)
        {		
            WaveTimeElapsed += 1.0;

            if(bTradingDoorsOpen)
            {
                CloseShops();
                TraderProblemLevel = 0;
            }
            if(TraderProblemLevel<4)
            {
                if(BootShopPlayers())
                    TraderProblemLevel = 0;
                else TraderProblemLevel++;
            }
            if(!MusicPlaying)
                StartGameMusic(True);

            if(TotalMaxMonsters<=0)
            {
                if(NumMonsters <= 5)
                {
                    for(C = Level.ControllerList; C != None; C = C.NextController)
                        if(KFMonsterController(C)!=None && KFMonsterController(C).CanKillMeYet())
                        {
                            C.Pawn.KilledBy(C.Pawn);
                            Break;
                        }
                }
                if(NumMonsters <= 0)
                {
                    DoWaveEnd();
                }
            }
            else if((Level.TimeSeconds > NextMonsterTime) && (NumMonsters+NextSpawnSquad.Length <= MaxMonsters))
            {
                WaveEndTime = Level.TimeSeconds+160;
                if(!bDisableZedSpawning)
                {
                    AddSquad();
                }

                if(nextSpawnSquad.length>0)
                {
                    NextMonsterTime = Level.TimeSeconds + 0.2;
                }
                else
                {
                    NextMonsterTime = Level.TimeSeconds + CalcNextSquadSpawnTime();
                }
            }
        }
        else if(NumMonsters <= 0)
        {
            if(WaveNum == FinalWave -2 && !bUseEndGameBoss)
            {
                EndGame(None,"TimeLimit");
                return;
            }
            else if(WaveNum == (FinalWave + 1) && bUseEndGameBoss)
            {
                EndGame(None,"TimeLimit");
                return;
            }
            WaveCountDown--;
            if(!CalmMusicPlaying)
            {
                InitMapWaveCfg();
                StartGameMusic(False);
            }
            if(WaveNum != InitialWave && !bTradingDoorsOpen)
            {
                OpenShops();
            }
            if(KFGameReplicationInfo(GameReplicationInfo).CurrentShop == none)
            {
                SelectShop();
            }
            KFGameReplicationInfo(GameReplicationInfo).TimeToNextWave = WaveCountDown;
            if(WaveCountDown == 30)
            {
                for(C = Level.ControllerList; C != None; C = C.NextController)
                {
                    if(KFPlayerController(C) != None)
                    {
                        KFPlayerController(C).ClientLocationalVoiceMessage(C.PlayerReplicationInfo, none, 'TRADER', 4);
                    }
                }
            }
            else if(WaveCountDown == 10)
            {
                for(C = Level.ControllerList; C != None; C = C.NextController)
                {
                    if(KFPlayerController(C) != None)
                    {
                        KFPlayerController(C).ClientLocationalVoiceMessage(C.PlayerReplicationInfo, none, 'TRADER', 5);
                    }
                }
            }
            else if(WaveCountDown == 5)
            {
                KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonstersOn=false;
                InvasionGameReplicationInfo(GameReplicationInfo).WaveNumber = WaveNum;
            }
            else if((WaveCountDown > 0) && (WaveCountDown < 5))
            {
                if(WaveNum == FinalWave -2 && bUseEndGameBoss)
                {
                    BroadcastLocalizedMessage(class'KFMod.WaitingMessage', 3);
                }
                else
                {
                    BroadcastLocalizedMessage(class'KFMod.WaitingMessage', 1);
                }
            }
            else if(WaveCountDown <= 1)
            {
                bWaveInProgress = true;
                KFGameReplicationInfo(GameReplicationInfo).bWaveInProgress = true;
                if(WaveNum > 0)
                {
                    SetupPickups();
                }
                if(WaveNum == FinalWave -2 && bUseEndGameBoss)
                {					
                    StartWaveBossA();
                }
				else if(WaveNum == FinalWave -1 && bUseEndGameBoss)
                {
                    StartWaveBossB();
                }
				else if(WaveNum == FinalWave && bUseEndGameBoss)
                {
                    StartWaveBossC();
                }				
                else
                {
                    SetupWave();

                    for(C = Level.ControllerList; C != none; C = C.NextController)
                    {
                        if (PlayerController(C) != none)
                        {
                            PlayerController(C).LastPlaySpeech = 0;
                            if (KFPlayerController(C) != none)
                            {
                                KFPlayerController(C).bHasHeardTraderWelcomeMessage = false;
                            }
                        }
                    }
                }
            }
        }
    }
    function float CalcNextSquadSpawnTime()
    {
        local float NextSpawnTime;
        local float SineMod;

        SineMod = 1.0 - Abs(sin(WaveTimeElapsed * SineWaveFreq));
        NextSpawnTime = KFLRules.WaveSpawnPeriod;

        if(KFGameLength != GL_Custom)
        {
            if(KFGameLength == GL_Short)
            {
                if(WaveNum < 2)
                {
                    if(NumPlayers      == 4)
                        NextSpawnTime  *= 0.85;
                    else if(NumPlayers == 5)
                        NextSpawnTime  *= 0.65;
                    else if(NumPlayers >= 6)
                        NextSpawnTime  *= 0.3;
                }
                else if(WaveNum >= 2)
                {
                    if(NumPlayers      <= 3)
                        NextSpawnTime  *= 1.1;
                    else if(NumPlayers == 4)
                        NextSpawnTime  *= 1.0;
                    else if(NumPlayers == 5)
                        NextSpawnTime  *= 0.75;
                    else if(NumPlayers >= 6)
                        NextSpawnTime  *= 0.60;
                }
            }
            else if(KFGameLength == GL_Normal)
            {
                if(WaveNum < 4)
                {
                    if(NumPlayers      == 4)
                        NextSpawnTime  *= 0.85;
                    else if(NumPlayers == 5)
                        NextSpawnTime  *= 0.65;
                    else if(NumPlayers >= 6)
                        NextSpawnTime  *= 0.3;
                }
                else if(WaveNum >= 4)
                {
                    if (NumPlayers     <= 3)
                        NextSpawnTime  *= 1.1;
                    else if(NumPlayers == 4)
                        NextSpawnTime  *= 1.0;
                    else if(NumPlayers == 5)
                        NextSpawnTime  *= 0.75;
                    else if(NumPlayers >= 6)
                        NextSpawnTime  *= 0.6;
                }
            }
            else if(KFGameLength == GL_Long)
            {
                if(WaveNum < 7)
                {
                    if (NumPlayers 	   == 4)
                        NextSpawnTime  *= 0.85;
                    else if(NumPlayers == 5)
                        NextSpawnTime  *= 0.65;
                    else if(NumPlayers >= 6)
                        NextSpawnTime  *= 0.3;
                }
                else if(WaveNum >= 7)
                {
                    if(NumPlayers 	   <= 3)
                        NextSpawnTime  *= 1.1;
                    else if(NumPlayers == 4)
                        NextSpawnTime  *= 1.0;
                    else if(NumPlayers == 5)
                        NextSpawnTime  *= 0.75;
                    else if(NumPlayers >= 6)
                        NextSpawnTime  *= 0.60;
                }
            }
        }
        else
        {
            if (NumPlayers 		== 4)
                NextSpawnTime 	*= 0.85;
            else if(NumPlayers	== 5)
                NextSpawnTime 	*= 0.65;
            else if(NumPlayers 	>= 6)
                NextSpawnTime 	*= 0.3;
        }
        if(GameDifficulty 		>= 4.0)
            NextSpawnTime 		*= 0.85;
        NextSpawnTime 			+= SineMod * (NextSpawnTime * 2);
        return NextSpawnTime;
    }
    function DoWaveEnd()
    {
        local Controller C;
        local KFDoorMover KFDM;
        local PlayerController Survivor;
        local int SurvivorCount;

        if(WaveNum < 1) WaveTimeElapsed = 0;

        if(!rewardFlag) RewardSurvivingPlayers();

        bDidTraderMovingMessage 									= false;
        bDidMoveTowardTraderMessage 								= false;
        bWaveInProgress 											= false;
        bWaveBossInProgress 										= false;
        bNotifiedLastManStanding 									= false;
        KFGameReplicationInfo(GameReplicationInfo).bWaveInProgress 	= false;

        WaveCountDown = Max(TimeBetweenWaves,1);
        KFGameReplicationInfo(GameReplicationInfo).TimeToNextWave 	= WaveCountDown;
        WaveNum++;

        for(C = Level.ControllerList; C != none; C = C.NextController)
        {
            if(C.PlayerReplicationInfo != none)
            {
                C.PlayerReplicationInfo.bOutOfLives = false;
                C.PlayerReplicationInfo.NumLives 	= 0;

                if(KFPlayerController(C) != none)
                {
                    if(KFPlayerReplicationInfo(C.PlayerReplicationInfo) != none)
                    {
                        KFPlayerController(C).bChangedVeterancyThisWave = false;

                        if(KFPlayerReplicationInfo(C.PlayerReplicationInfo).ClientVeteranSkill != KFPlayerController(C).SelectedVeterancy)
                        {
                            KFPlayerController(C).SendSelectedVeterancyToServer();
                        }
                    }
                }
                if(C.Pawn != none)
                {
                    if(PlayerController(C) != none)
                    {
                        Survivor = PlayerController(C);
                        SurvivorCount++;
                    }
                }
                else if(!C.PlayerReplicationInfo.bOnlySpectator)
                {
                    C.PlayerReplicationInfo.Score = Max(MinRespawnCash,int(C.PlayerReplicationInfo.Score));

                    if(PlayerController(C) != none)
                    {
                        PlayerController(C).GotoState('PlayerWaiting');
                        PlayerController(C).SetViewTarget(C);
                        PlayerController(C).ClientSetBehindView(false);
                        PlayerController(C).bBehindView = False;
                        PlayerController(C).ClientSetViewTarget(C.Pawn);
                    }
                    C.ServerReStartPlayer();
                }
                if(KFPlayerController(C) != none)
                {
                    if(WaveNum < FinalWave)
                    {
                        KFPlayerController(C).bSpawnedThisWave = false;
                        BroadcastLocalizedMessage(class'KFMod.WaitingMessage', 2);
                    }
                    else if(WaveNum == FinalWave - 3)
                    {
                        KFPlayerController(C).bSpawnedThisWave = false;
                    }
                    else
                    {
                        KFPlayerController(C).bSpawnedThisWave = true;
                    }
                }
            }
        }
        bUpdateViewTargs = True;

        foreach DynamicActors(class'KFDoorMover', KFDM)
            KFDM.RespawnDoor();
    }
    function InitMapWaveCfg()
    {
        local int i,l;
        local KFRandomSpawn RS;

        l = ZedSpawnList.Length;
        for(i=0; i<l; i++)
            ZedSpawnList[i].NotifyNewWave(WaveNum);
        foreach DynamicActors(Class'KFRandomSpawn',RS)
            RS.NotifyNewWave(WaveNum,FinalWave);
    }
	function StartWaveBoss(){}
	
    function StartWaveBossA()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for(i=0; i<l; i++)
            ZedSpawnList[i].Reset();
        bHasSetViewYet 			= False;
        WaveEndTime 			= Level.TimeSeconds+60;
        NextSpawnSquad.Length 	= 1;

        if(KFGameLength != GL_Custom)
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(ApocalipsisMonsterCollection.default.EndGameBossClassI,Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }
        else
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossClassI,Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if (NextSpawnSquad[0]==None)
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }
    function StartWaveBossB()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for(i=0; i<l; i++)
            ZedSpawnList[i].Reset();
        bHasSetViewYet			 = False;
        WaveEndTime 			= Level.TimeSeconds+60;
        NextSpawnSquad.Length 	= 1;

        if(KFGameLength != GL_Custom)
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(ApocalipsisMonsterCollection.default.EndGameBossClassII,Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }
        else
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossClassII,Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if (NextSpawnSquad[0]==None)
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }    
    function StartWaveBossC()
    {
        local int i,l;
        
        l = ZedSpawnList.Length;
        for(i=0; i<l; i++)
            ZedSpawnList[i].Reset();
        bHasSetViewYet 			= False;
        WaveEndTime 			= Level.TimeSeconds+60;
        NextSpawnSquad.Length 	= 1;

        if(KFGameLength != GL_Custom)
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(ApocalipsisMonsterCollection.default.EndGameBossClassIII,Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }
        else
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossClassIII,Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }        
        if (NextSpawnSquad[0]==None)
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }    
    function UpdateViews()
    {
        local Controller C;

        bUpdateViewTargs = False;
        for(C = Level.ControllerList; C != None; C = C.NextController)
        {
            if (PlayerController(C) != None && C.Pawn!=None )
                PlayerController(C).ClientSetViewTarget(C.Pawn);
        }
    }
    function SetupPickups()
    {
        local int NumWeaponPickups, NumAmmoPickups, Random, i, j;
        local int m;

        if(GameDifficulty >= 5.0)
        {
            NumWeaponPickups = WeaponPickups.Length * 0.1;
            NumAmmoPickups = AmmoPickups.Length * 0.1;
        }
        else if(GameDifficulty >= 4.0)
        {
            NumWeaponPickups = WeaponPickups.Length * 0.2;
            NumAmmoPickups = AmmoPickups.Length * 0.35;
        }
        else if(GameDifficulty >= 2.0)
        {
            NumWeaponPickups = WeaponPickups.Length * 0.3;
            NumAmmoPickups = AmmoPickups.Length * 0.5;
        }
        else
        {
            NumWeaponPickups = WeaponPickups.Length * 0.5;
            NumAmmoPickups = AmmoPickups.Length * 0.65;
        }
        for(m = 0; m < WeaponPickups.Length; m++)
        {
            WeaponPickups[m].DisableMe();
        }
        for(m = 0; m < AmmoPickups.Length; m++)
        {
            AmmoPickups[m].GotoState('Sleeping', 'Begin');
        }
        for(i = 0; i < NumWeaponPickups && j < 10000; i++)
        {
            Random = Rand(WeaponPickups.Length);

            if(!WeaponPickups[Random].bIsEnabledNow)
            {
                WeaponPickups[Random].EnableMe();
            } else {
                i--;
            }
            j++;
        }
        for(i = 0; i < NumAmmoPickups && j < 10000; i++)
        {
            Random = Rand(AmmoPickups.Length);

            if(AmmoPickups[Random].bSleeping)
            {
                AmmoPickups[Random].GotoState('Pickup');
            } else {
                i--;
            }
            j++;
        }
    }
    function BeginState()
    {
        Super.BeginState();

        WaveNum 		= InitialWave;
        InvasionGameReplicationInfo(GameReplicationInfo).WaveNumber = WaveNum;
        WaveCountDown 	= 10;

        SetupPickups();
    }
    function EndState()
    {
        local Controller C;
        Super.EndState();

        For(C=Level.ControllerList; C!=None; C=C.NextController)
        {
            if(C.Pawn!=None && C.Pawn.Health>0)
            {
                if(KFPlayerController(C)!=None)
                {
                    KFPlayerController(C).SetShowPathToTrader(false);
                }
            }
        }
    }
}
function bool AddBoss()
{
    local int ZombiesAtOnceLeft;
    local int numspawned;

    FinalSquadNum = 0;

    NextSpawnSquad.Length = 1;
    
    if(WaveNum == FinalWave -2 && bUseEndGameBoss)
    {
        if(KFGameLength != GL_Custom)
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(ApocalipsisMonsterCollection.default.EndGameBossClassI,Class'Class'));
        }
        else
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossClassI,Class'Class'));
        }                
    }
    if(WaveNum == FinalWave -1 && bUseEndGameBoss)
    {
        if(KFGameLength != GL_Custom)
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(ApocalipsisMonsterCollection.default.EndGameBossClassII,Class'Class'));
        }
        else
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossClassII,Class'Class'));
        }                
    }    
    if(WaveNum == FinalWave && bUseEndGameBoss)
    {
        if(KFGameLength != GL_Custom)
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(ApocalipsisMonsterCollection.default.EndGameBossClassIII,Class'Class'));
        }
        else
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossClassIII,Class'Class'));
        }                
    }    
    if(LastZVol==none)
    {
        LastZVol = FindSpawningVolume(false, true);
        if(LastZVol!=None) LastSpawningVolume = LastZVol;
    }
    if(LastZVol == None)
    {
        LastZVol = FindSpawningVolume(true, true);
        if(LastZVol!=None) LastSpawningVolume = LastZVol;

        if(LastZVol == none)
        {
            TryToSpawnInAnotherVolume(true);
            return false;
        }
    }
    ZombiesAtOnceLeft = MaxMonsters - NumMonsters;

    if(LastZVol.SpawnInHere(NextSpawnSquad,,numspawned,TotalMaxMonsters,32,,true))
    {
        NumMonsters+=numspawned;
        WaveMonsters+=numspawned;

        return true;
    }
    else
    {
        TryToSpawnInAnotherVolume(true);
        return false;
    }
}
defaultproperties
{
     EndGameBossClassI="KFChar.ZombieBossMMV_STANDARD"
     EndGameBossClassII="KFChar.ZombiePatriarch_STANDARD"
     EndGameBossClassIII="KFChar.ZombiePatriarchKF2_STANDARD"
     ApocalipsisMonsterCollection=Class'KFMod.FDApocalipsisMonstersCollection'
     ShortWaves(0)=(WaveMask=196611)
     ShortWaves(1)=(WaveMask=19662621,WaveMaxMonsters=32,WaveDifficulty=0.100000)
     ShortWaves(2)=(WaveMask=39337661,WaveMaxMonsters=35,WaveDifficulty=0.200000)
     ShortWaves(3)=(WaveMask=73378265,WaveMaxMonsters=42,WaveDifficulty=0.300000)
     TimeBetweenWavesSuicidal=45
     TimeBetweenWavesHell=30
     StandardMonsterSquads(0)="1J1K1A"
     StandardMonsterSquads(1)="1J1K1A1G1O"
     StandardMonsterSquads(2)="2B"
     StandardMonsterSquads(3)="4B"
     StandardMonsterSquads(4)="1J1K1A1G1O"
     StandardMonsterSquads(5)="1D1N"
     StandardMonsterSquads(6)="1J1K1A1C"
     StandardMonsterSquads(7)="2A2C"
     StandardMonsterSquads(8)="2A3B1C"
     StandardMonsterSquads(9)="1A3C"
     StandardMonsterSquads(10)="1J1K1A1C1H"
     StandardMonsterSquads(11)="1J1K1A1B1D1N1G1O1H"
     StandardMonsterSquads(12)="1J1K1A1E1M"
     StandardMonsterSquads(13)="2A1E1M"
     StandardMonsterSquads(14)="2A3C1E1M"
     StandardMonsterSquads(15)="2B3D1G2H"
     StandardMonsterSquads(16)="1J1K1A1C"
     StandardMonsterSquads(17)="1J1K1A"
     StandardMonsterSquads(18)="4D"
     StandardMonsterSquads(19)="4C"
     StandardMonsterSquads(20)="6B"
     StandardMonsterSquads(21)="2B2C1D1N1H"
     StandardMonsterSquads(22)="2A2B2C2H"
     StandardMonsterSquads(23)="1F1L"
     StandardMonsterSquads(24)="1I"
     StandardMonsterSquads(25)="2A1C1I"
     StandardMonsterSquads(26)="2I"
     StandardMaxZombiesOnce=80
     MonsterSquad(0)="1J1K1A"
     MonsterSquad(1)="1J1K1A1G1O"
     MonsterSquad(2)="2B"
     MonsterSquad(3)="4B"
     MonsterSquad(4)="1J1K1A1G1O"
     MonsterSquad(5)="1D1N"
     MonsterSquad(6)="1J1K1A1C"
     MonsterSquad(7)="2A2C"
     MonsterSquad(8)="2A3B1C"
     MonsterSquad(9)="1A3C"
     MonsterSquad(10)="1J1K1A1C1H"
     MonsterSquad(11)="1J1K1A1B1D1N1G1O1H"
     MonsterSquad(12)="1J1K1A1E1M"
     MonsterSquad(13)="2A1E1M"
     MonsterSquad(14)="2A3C1E1M"
     MonsterSquad(15)="2B3D1G2H"
     MonsterSquad(16)="1J1K1A1C"
     MonsterSquad(17)="1J1K1A"
     MonsterSquad(18)="4D"
     MonsterSquad(19)="4C"
     MonsterSquad(20)="6B"
     MonsterSquad(21)="2B2C1D1N1H"
     MonsterSquad(22)="2A2B2C2H"
     MonsterSquad(23)="1F1L"
     MonsterSquad(24)="1I"
     MonsterSquad(25)="2A1C1I"
     MonsterSquad(26)="2I"
     LobbyTimeout=20
     MaxZombiesOnce=80
     MonsterClasses(0)=(MClassName="KFChar.ApocalipsisZombieClotold")
     MonsterClasses(1)=(MClassName="KFChar.ApocalipsisZombieCrawlerold")
     MonsterClasses(2)=(MClassName="KFChar.ZombieGorefastMMV_STANDARD")
     MonsterClasses(3)=(MClassName="KFChar.ApocalipsisZombieStalkerold")
     MonsterClasses(4)=(MClassName="KFChar.ZombieScrakeMMV_STANDARD")
     MonsterClasses(5)=(MClassName="KFChar.ApocalipsisZombieFleshPoundold")
     MonsterClasses(6)=(MClassName="KFChar.ApocalipsisZombieBloatold")
     MonsterClasses(7)=(MClassName="KFChar.ApocalipsisZombieSirenold")
     MonsterClasses(8)=(MClassName="KFChar.ApocalipsisZombieShadeold")
     MonsterClasses(9)=(MClassName="KFChar.ApocalipsisZombieClotNightmare")
     MonsterClasses(10)=(MClassName="KFChar.ApocalipsisZombieClotVariantNightmare")
     MonsterClasses(11)=(MClassName="KFChar.ApocalipsisZombieFleshPoundNightmare")
     MonsterClasses(12)=(MClassName="KFChar.ApocalipsisZombieScrakeNightmare")
     MonsterClasses(13)=(MClassName="KFChar.ApocalipsisZombieStalkerNightmare")
     MonsterClasses(14)=(MClassName="KFChar.ApocalipsisZombieBloatNightmare")
     SpecialEventMonsterCollections(0)=Class'KFMod.FDApocalipsisMonstersCollection'
     SpecialEventMonsterCollections(1)=Class'KFMod.FDApocalipsisMonstersCollection'
     SpecialEventMonsterCollections(2)=Class'KFMod.FDApocalipsisMonstersCollection'
     SpecialEventMonsterCollections(3)=Class'KFMod.FDApocalipsisMonstersCollection'
     GameName="Killing Floor: The Mutation Begins"
     Description="Year 2005, The Mutation Begins"
}
