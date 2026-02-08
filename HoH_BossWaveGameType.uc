class HoH_BossWaveGameType extends HoH_GameType
    config;

var class<FDWaveBossMonstersCollection> MonsterCollectionWaveBoss;
var() string EndGameBossWaveBossClass[8]; 

function array<IMClassList> LoadUpMonsterListFromCollection()
{
    local array<IMClassList> InitMList;
    local int i,j;
    local Class<KFMonster> MC;

    for( i=0; i<MonsterCollectionWaveBoss.default.MonsterClasses.Length; i++ )
    {
        if( MonsterCollectionWaveBoss.default.MonsterClasses[i].MClassName=="" || MonsterCollectionWaveBoss.default.MonsterClasses[i].MID=="" )
            Continue;
        MC = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.MonsterClasses[i].MClassName,Class'Class'));
        if( MC==None )
            Continue;
        MC.static.PreCacheAssets(Level);

        InitMList.Length = j+1;
        InitMList[j].MClass = MC;
        InitMList[j].ID = MonsterCollectionWaveBoss.default.MonsterClasses[i].MID;
        j++;
    }
    return InitMList;
}
State MatchInProgress
{
    function bool UpdateMonsterCount() // To avoid invasion errors.
    {
        local Controller C;
        local int i,j;

        For( C=Level.ControllerList; C!=None; C=C.NextController )
        {
            if( C.Pawn!=None && C.Pawn.Health>0 )
            {
                if( Monster(C.Pawn)!=None )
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
        for( i=0; i<j; i++ )
        {
            if( ShopList[i].BootPlayers() )
                bRes = True;
        }
        Return bRes;
    }

    function OpenShops()
    {
        local int i;
        local Controller C;

        bTradingDoorsOpen = True;
		KillZeds();

        for( i=0; i<ShopList.Length; i++ )
        {
            if( ShopList[i].bAlwaysClosed )
                continue;
            if( ShopList[i].bAlwaysEnabled )
            {
                ShopList[i].OpenShop();
            }
        }

        if ( KFGameReplicationInfo(GameReplicationInfo).CurrentShop == none )
        {
            SelectShop();
        }

        KFGameReplicationInfo(GameReplicationInfo).CurrentShop.OpenShop();

        // Tell all players to start showing the path to the trader
        For( C=Level.ControllerList; C!=None; C=C.NextController )
        {
            if( C.Pawn!=None && C.Pawn.Health>0 )
            {
                // Disable pawn collision during trader time
                //C.Pawn.bBlockActors = false;

                if( KFPlayerController(C) !=None )
                {
                    KFPlayerController(C).SetShowPathToTrader(true);

                    // Have Trader tell players that the Shop's Open
                    if ( WaveNum < FinalWave )
                    {
                        KFPlayerController(C).ClientLocationalVoiceMessage(C.PlayerReplicationInfo, none, 'TRADER', 2);
                    }
                    else
                    {
                        KFPlayerController(C).ClientLocationalVoiceMessage(C.PlayerReplicationInfo, none, 'TRADER', 3);
                    }

                    //Hints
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
        for( i=0; i<ShopList.Length; i++ )
        {
            if( ShopList[i].bCurrentlyOpen )
                ShopList[i].CloseShop();
        }

        SelectShop();
/*
        foreach AllActors(class'Pickup', Pickup)
        {
            if ( Pickup.bDropped )
            {
                Pickup.Destroy();
            }
        }
*/
        // Tell all players to stop showing the path to the trader
        for ( C = Level.ControllerList; C != none; C = C.NextController )
        {
            if ( C.Pawn != none && C.Pawn.Health > 0 )
            {
                // Restore pawn collision during trader time
                //C.Pawn.bBlockActors = C.Pawn.default.bBlockActors;

                if ( KFPlayerController(C) != none )
                {
                    KFPlayerController(C).SetShowPathToTrader(false);
                    KFPlayerController(C).ClientForceCollectGarbage();

                    if ( WaveNum < FinalWave - 1 )
                    {
                        // Have Trader tell players that the Shop's Closed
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

        if ( Level.TimeSeconds > HintTime_1 && bTradingDoorsOpen && bShowHint_2 )
        {
            for ( C = Level.ControllerList; C != None; C = C.NextController )
            {
                if( C.Pawn != none && C.Pawn.Health > 0 )
                {
                    KFPlayerController(C).CheckForHint(32);
                    HintTime_2 = Level.TimeSeconds + 11;
                }
            }
            bShowHint_2 = false;
        }
        if ( Level.TimeSeconds > HintTime_2 && bTradingDoorsOpen && bShowHint_3 )
        {
            for ( C = Level.ControllerList; C != None; C = C.NextController )
            {
                if( C.Pawn != None && C.Pawn.Health > 0 )
                {
                    KFPlayerController(C).CheckForHint(33);
                }
            }
            bShowHint_3 = false;
        }
        if ( !bFinalStartup )
        {
            bFinalStartup = true;
            PlayStartupMessage();
        }
        ElapsedTime++;
        GameReplicationInfo.ElapsedTime = ElapsedTime;
        if( !UpdateMonsterCount() )
        {
            EndGame(None,"TimeLimit");
            Return;
        }
        if( bUpdateViewTargs )
            UpdateViews();

        if( bWaveBossInProgress )
        {
            // Close Trader doors
            if( bTradingDoorsOpen )
            {
                CloseShops();
                TraderProblemLevel = 0;
            }
            if( TraderProblemLevel<4 )
            {
                if( BootShopPlayers() )
                    TraderProblemLevel = 0;
                else TraderProblemLevel++;
            }
            if( !bHasSetViewYet && TotalMaxMonsters<=0 && NumMonsters>0 )
            {
                bHasSetViewYet = True;
                for ( C = Level.ControllerList; C != None; C = C.NextController )
				{	
                    if ( C.Pawn!=None && KFMonster(C.Pawn)!=None && KFMonster(C.Pawn).MakeGrandEntry() )
                    {
                        ViewingBoss = KFMonster(C.Pawn);
                        Break;
                    }
				}	
                if( ViewingBoss!=None )
                {
                    ViewingBoss.bAlwaysRelevant = True;
                    for ( C = Level.ControllerList; C != None; C = C.NextController )
                    {
                        if( PlayerController(C)!=None )
                        {
                            PlayerController(C).SetViewTarget(ViewingBoss);
                            PlayerController(C).ClientSetViewTarget(ViewingBoss);
                            PlayerController(C).bBehindView = True;
                            PlayerController(C).ClientSetBehindView(True);
                            PlayerController(C).ClientSetMusic(BossBattleSong[Rand(TotalBossBattleSong)],MTRAN_FastFade);
                        }
                        if ( C.PlayerReplicationInfo!=None && bRespawnOnBoss )
                        {
                            C.PlayerReplicationInfo.bOutOfLives = false;
                            C.PlayerReplicationInfo.NumLives = 0;
                            if ( (C.Pawn == None) && !C.PlayerReplicationInfo.bOnlySpectator && PlayerController(C)!=None )
                                C.GotoState('PlayerWaiting');
                        }
                    }
                }
            }
            else if( ViewingBoss!=None && !ViewingBoss.bShotAnim )
            {
                ViewingBoss = None;
                for ( C = Level.ControllerList; C != None; C = C.NextController )
                    if( PlayerController(C)!=None )
                    {
                        if( C.Pawn==None && !C.PlayerReplicationInfo.bOnlySpectator && bRespawnOnBoss )
                            C.ServerReStartPlayer();
                        if( C.Pawn!=None )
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
            if( TotalMaxMonsters<=0 || (Level.TimeSeconds>WaveEndTime) )
            {
                // if everyone's spawned and they're all dead
                if ( NumMonsters <= 0 )
                    DoWaveEnd();
            }
            else AddBoss();
        }
		else if(bWaveInProgress)
        {
            WaveTimeElapsed += 1.0;

            // Close Trader doors
            if (bTradingDoorsOpen)
            {
                CloseShops();
                TraderProblemLevel = 0;
            }
            if( TraderProblemLevel<4 )
            {
                if( BootShopPlayers() )
                    TraderProblemLevel = 0;
                else TraderProblemLevel++;
            }
            if(!MusicPlaying)
                StartGameMusic(True);

            if( TotalMaxMonsters<=0 )
            {
                if ( NumMonsters <= 5 )
                {
                    for ( C = Level.ControllerList; C != None; C = C.NextController )
                        if ( KFMonsterController(C)!=None && KFMonsterController(C).CanKillMeYet() )
                        {
                            C.Pawn.KilledBy( C.Pawn );
                            Break;
                        }
                }
                // if everyone's spawned and they're all dead
                if ( NumMonsters <= 0 )
                {
                    DoWaveEnd();
                }
            }
            else if ( (Level.TimeSeconds > NextMonsterTime) && (NumMonsters+NextSpawnSquad.Length <= MaxMonsters) )
            {
                WaveEndTime = Level.TimeSeconds+160;
                if( !bDisableZedSpawning )
                {
                    AddSquad(); // Comment this out to prevent zed spawning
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
        else if ( NumMonsters <= 0 )
        {
            if ( WaveNum == FinalWave && !bUseEndGameBoss )
            {
                if( bDebugMoney )
                {
                    log("$$$$$$$$$$$$$$$$ Final TotalPossibleMatchMoney = "$TotalPossibleMatchMoney,'Debug');
                }

                EndGame(None,"TimeLimit");
                return;
            }
            else if( WaveNum == (FinalWave + 1) && bUseEndGameBoss )
            {
                if( bDebugMoney )
                {
                    log("$$$$$$$$$$$$$$$$ Final TotalPossibleMatchMoney = "$TotalPossibleMatchMoney,'Debug');
                }

                EndGame(None,"TimeLimit");
                return;
            }

            WaveCountDown--;
            if ( !CalmMusicPlaying )
            {
                InitMapWaveCfg();
                StartGameMusic(False);
            }

            // Open Trader doors
            if ( /*WaveNum != InitialWave && */!bTradingDoorsOpen )
            {
                OpenShops();
				CalmMusicPlaying = True;
				MusicPlaying = False;
            }

            // Select a shop if one isn't open
            if (KFGameReplicationInfo(GameReplicationInfo).CurrentShop == none )
            {
                SelectShop();
            }

            KFGameReplicationInfo(GameReplicationInfo).TimeToNextWave = WaveCountDown;
            if ( WaveCountDown == 60 )
            {
                for ( C = Level.ControllerList; C != None; C = C.NextController )
                {
                    if ( KFPlayerController(C) != None )
                    {
                        // Have Trader tell players that they've got 30 seconds
                        KFPlayerController(C).ClientLocationalVoiceMessage(C.PlayerReplicationInfo, none, 'TRADER', 4);
                    }
                }
            }
            else if ( WaveCountDown == 10 )
            {
                for ( C = Level.ControllerList; C != None; C = C.NextController )
                {
                    if ( KFPlayerController(C) != None )
                    {
                        // Have Trader tell players that they've got 10 seconds
                        KFPlayerController(C).ClientLocationalVoiceMessage(C.PlayerReplicationInfo, none, 'TRADER', 5);
                    }
                }
            }
            else if ( WaveCountDown == 5 )
            {
                KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonstersOn=false;
                InvasionGameReplicationInfo(GameReplicationInfo).WaveNumber = WaveNum;
            }
            else if ( (WaveCountDown > 0) && (WaveCountDown < 5) )
            {
                if( WaveNum == FinalWave && bUseEndGameBoss )
                {
                    BroadcastLocalizedMessage(class'KFMod.WaitingMessage', 3);
                }
                else
                {
                    BroadcastLocalizedMessage(class'KFMod.WaitingMessage', 1);
                }
            }
            else if ( WaveCountDown <= 1 )
            {
                bWaveInProgress = true;
                KFGameReplicationInfo(GameReplicationInfo).bWaveInProgress = true;

                // Randomize the ammo pickups again
                if( WaveNum > 0 )
                {
                    SetupPickups();
                }

                if( WaveNum == FinalWave && bUseEndGameBoss) 
				{
					StartWaveBossA();
				}
				else if ( WaveNum == FinalWave -1 && bUseEndGameBoss )
				{
					StartWaveBossB();
				}
				else if	( WaveNum == FinalWave -2 && bUseEndGameBoss )
				{
					StartWaveBossC();
				}
				else if ( WaveNum == FinalWave -3 && bUseEndGameBoss )
				{
					StartWaveBossD();
				}
				else if ( WaveNum == FinalWave -4 && bUseEndGameBoss )
				{
					StartWaveBossE();
				}
				else if ( WaveNum == FinalWave -5 && bUseEndGameBoss )
				{
					StartWaveBossF();
				}
				else if ( WaveNum == FinalWave -6 && bUseEndGameBoss )
				{
					StartWaveBossG();
				}
				else if ( WaveNum == FinalWave -7 && bUseEndGameBoss ) 
				{
					StartWaveBossH();
				}
                else
                {
                    SetupWave();

                    for ( C = Level.ControllerList; C != none; C = C.NextController )
                    {
                        if ( PlayerController(C) != none )
                        {
                            PlayerController(C).LastPlaySpeech = 0;

                            if ( KFPlayerController(C) != none )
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
        for( i=0; i<l; i++ )
            ZedSpawnList[i].NotifyNewWave(WaveNum);
        foreach DynamicActors(Class'KFRandomSpawn',RS)
            RS.NotifyNewWave(WaveNum,FinalWave-1);
    }
    function StartWaveBossA()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for( i=0; i<l; i++ )
            ZedSpawnList[i].Reset();
        bHasSetViewYet = False;
        WaveEndTime = Level.TimeSeconds+90;
        NextSpawnSquad.Length = 1;

        if( KFGameLength != GL_Custom )
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[0],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        } else {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[0],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if( NextSpawnSquad[0]==None )
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
		
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }    
    function StartWaveBossB()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for( i=0; i<l; i++ )
            ZedSpawnList[i].Reset();
        bHasSetViewYet = False;
        WaveEndTime = Level.TimeSeconds+90;
        NextSpawnSquad.Length = 1;

        if( KFGameLength != GL_Custom )
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[1],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        } else {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[1],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if( NextSpawnSquad[0]==None )
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
		
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }    
    function StartWaveBossC()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for( i=0; i<l; i++ )
            ZedSpawnList[i].Reset();
        bHasSetViewYet = False;
        WaveEndTime = Level.TimeSeconds+90;
        NextSpawnSquad.Length = 1;

        if( KFGameLength != GL_Custom )
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[2],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        } else {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[2],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if( NextSpawnSquad[0]==None )
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
		
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }    
    function StartWaveBossD()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for( i=0; i<l; i++ )
            ZedSpawnList[i].Reset();
        bHasSetViewYet = False;
        WaveEndTime = Level.TimeSeconds+90;
        NextSpawnSquad.Length = 1;

        if( KFGameLength != GL_Custom )
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[3],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        } else {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[3],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if( NextSpawnSquad[0]==None )
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
		
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }    
    function StartWaveBossE()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for( i=0; i<l; i++ )
            ZedSpawnList[i].Reset();
        bHasSetViewYet = False;
        WaveEndTime = Level.TimeSeconds+90;
        NextSpawnSquad.Length = 1;

        if( KFGameLength != GL_Custom )
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[4],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        } else {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[4],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if( NextSpawnSquad[0]==None )
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
		
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }    
    function StartWaveBossF()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for( i=0; i<l; i++ )
            ZedSpawnList[i].Reset();
        bHasSetViewYet = False;
        WaveEndTime = Level.TimeSeconds+60;
        NextSpawnSquad.Length = 1;

        if( KFGameLength != GL_Custom )
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[6],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        } else {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[5],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if( NextSpawnSquad[0]==None )
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
		
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }    
    function StartWaveBossG()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for( i=0; i<l; i++ )
            ZedSpawnList[i].Reset();
        bHasSetViewYet = False;
        WaveEndTime = Level.TimeSeconds+60;
        NextSpawnSquad.Length = 1;

        if( KFGameLength != GL_Custom )
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[6],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        } else {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[6],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if( NextSpawnSquad[0]==None )
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
		
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }    
    function StartWaveBossH()
    {
        local int i,l;
		
        l = ZedSpawnList.Length;
        for( i=0; i<l; i++ )
            ZedSpawnList[i].Reset();
        bHasSetViewYet = False;
        WaveEndTime = Level.TimeSeconds+60;
        NextSpawnSquad.Length = 1;

        if( KFGameLength != GL_Custom )
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[6],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        } else {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[7],Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }		
        if( NextSpawnSquad[0]==None )
            NextSpawnSquad[0] = Class<KFMonster>(FallbackMonster);
		
        KFGameReplicationInfo(Level.Game.GameReplicationInfo).MaxMonsters = 1;
        TotalMaxMonsters = 1;
        bWaveBossInProgress = True;
    }	
	function UpdateViews() // To fix camera stuck on ur spec target
    {
        local Controller C;

        bUpdateViewTargs = False;
        for ( C = Level.ControllerList; C != None; C = C.NextController )
        {
            if (PlayerController(C) != None && C.Pawn!=None )
                PlayerController(C).ClientSetViewTarget(C.Pawn);
        }
    }
    // Setup the random ammo pickups
    function SetupPickups()
    {
        local int NumWeaponPickups, NumAmmoPickups, Random, i, j;
        local int m;

        // Randomize Available Ammo Pickups
        if ( GameDifficulty >= 5.0 ) // Suicidal and Hell on Earth
        {
            NumWeaponPickups = WeaponPickups.Length * 0.1;
            NumAmmoPickups = AmmoPickups.Length * 0.1;
        }
        else if ( GameDifficulty >= 4.0 ) // Hard
        {
            NumWeaponPickups = WeaponPickups.Length * 0.2;
            NumAmmoPickups = AmmoPickups.Length * 0.35;
        }
        else if ( GameDifficulty >= 2.0 ) // Normal
        {
            NumWeaponPickups = WeaponPickups.Length * 0.3;
            NumAmmoPickups = AmmoPickups.Length * 0.5;
        }
        else // Beginner
        {
            NumWeaponPickups = WeaponPickups.Length * 0.5;
            NumAmmoPickups = AmmoPickups.Length * 0.65;
        }
        // reset all the of the pickups
		for ( m = 0; m < WeaponPickups.Length ; m++ )
		{
			WeaponPickups[m].DisableMe();
		}
		for ( m = 0; m < AmmoPickups.Length ; m++ )
		{
			AmmoPickups[m].GotoState('Sleeping', 'Begin');
		}
		for ( i = 0; i < NumWeaponPickups && j < 10000; i++ )
		{
			Random = Rand(WeaponPickups.Length);

			if ( !WeaponPickups[Random].bIsEnabledNow )
			{
				WeaponPickups[Random].EnableMe();
			}
			else i--;
			j++;
		}
		for ( i = 0; i < NumAmmoPickups && j < 10000; i++ )
		{
			Random = Rand(AmmoPickups.Length);

			if ( AmmoPickups[Random].bSleeping )
			{
				AmmoPickups[Random].GotoState('Pickup');
			}
			else i--;
			j++;
		}
    }
	function BeginState()
	{
		Super.BeginState();

		WaveNum 	  = InitialWave;
		InvasionGameReplicationInfo(GameReplicationInfo).WaveNumber = WaveNum;
		WaveCountDown = 3600;

		SetupPickups();
	}
	function EndState()
	{
		local Controller C;

		Super.EndState();

		For( C=Level.ControllerList; C!=None; C=C.NextController )
		{
			if( C.Pawn!=None && C.Pawn.Health>0 )
			{
				if( KFPlayerController(C) !=None )
				{
					KFPlayerController(C).SetShowPathToTrader(false);
				}
			}
		}
	}
}
function AddSpecialSquadFromCollection()
{
    local Class<KFMonster> MC;
    local array< class<KFMonster> > TempSquads;
    local int i,j;

    for( i=0; i<MonsterCollectionWaveBoss.default.SpecialSquads[WaveNum].ZedClass.Length; i++ )
    {
        if( MonsterCollectionWaveBoss.default.SpecialSquads[WaveNum].ZedClass[i]=="" )
        {
            Continue;
        }
        MC = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.SpecialSquads[WaveNum].ZedClass[i],Class'Class'));
        if( MC==None )
        {
            Continue;
        }
        for( j=0; j<MonsterCollectionWaveBoss.default.SpecialSquads[WaveNum].NumZeds[i]; j++ )
        {
            TempSquads[TempSquads.Length] = MC;
        }
    }
    bUsedSpecialSquad = true;
    NextSpawnSquad = TempSquads;
}
function bool AddSquad()
{
    local int numspawned;
    local int ZombiesAtOnceLeft;
    local int TotalZombiesValue;

    if(LastZVol==none || NextSpawnSquad.length==0)
    {
        if( KFGameLength != GL_Custom && !bUsedSpecialSquad && (MonsterCollectionWaveBoss.default.SpecialSquads.Length >= WaveNum || SpecialSquads.Length >= WaveNum) && MonsterCollectionWaveBoss.default.SpecialSquads[WaveNum].ZedClass.Length > 0 && (SpecialListCounter%2 == 1))
		{	
            AddSpecialSquad();
        } else {
            BuildNextSquad();
        }
        LastZVol = FindSpawningVolume();
        if( LastZVol!=None )
            LastSpawningVolume = LastZVol;
    }
    if (LastZVol == None) {
        NextSpawnSquad.length = 0;
        return false;
    }
    // How many zombies can we have left to spawn at once
    ZombiesAtOnceLeft = MaxMonsters - NumMonsters;

    if( LastZVol.SpawnInHere(NextSpawnSquad,,numspawned,TotalMaxMonsters,ZombiesAtOnceLeft,TotalZombiesValue) )
    {
        NumMonsters += numspawned;
        WaveMonsters+= numspawned;

        if( bDebugMoney )
        {
            if ( GameDifficulty 		>= 8.0 )
            {
                TotalZombiesValue 		*= 0.4;
            }
            else if ( GameDifficulty 	>= 7.0 )
            {
                TotalZombiesValue 		*= 0.5;
            }
            else if ( GameDifficulty 	>= 5.0 )
            {
                TotalZombiesValue 		*= 0.6;
            }
            else if ( GameDifficulty 	>= 4.0 )
            {
                TotalZombiesValue 		*= 0.75;
            }
            else if ( GameDifficulty 	>= 2.0 )
            {
                TotalZombiesValue 		*= 1.0;
            } else {
                TotalZombiesValue 		*= 2.0;
            }
            TotalPossibleWaveMoney  	+= TotalZombiesValue;
            TotalPossibleMatchMoney 	+= TotalZombiesValue;
        }
        NextSpawnSquad.Remove(0, numspawned);
        return true;
    }
    else
    {
        TryToSpawnInAnotherVolume();
        return false;
    }
}

function bool AddBoss()
{
    local int ZombiesAtOnceLeft;
    local int numspawned;

    FinalSquadNum 				= 0;
    // Force this to the final boss class
    NextSpawnSquad.Length 		= 1;

	if( WaveNum == FinalWave		  && bUseEndGameBoss) 
	{
		if( KFGameLength != GL_Custom)
		{
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[0],Class'Class'));
		} else {
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[0],Class'Class'));
		}
	}
	else if ( WaveNum == FinalWave -1 && bUseEndGameBoss )
	{
		if( KFGameLength != GL_Custom)
		{
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[1],Class'Class'));
		} else {
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[1],Class'Class'));
		}
	}
	else if	( WaveNum == FinalWave -2 && bUseEndGameBoss )
	{
		if( KFGameLength != GL_Custom)
		{
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[2],Class'Class'));
		} else {
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[2],Class'Class'));
		}
	}
	else if ( WaveNum == FinalWave -3 && bUseEndGameBoss )
	{
		if( KFGameLength != GL_Custom)
		{
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[3],Class'Class'));
		} else {
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[3],Class'Class'));
		}
	}
	else if ( WaveNum == FinalWave -4 && bUseEndGameBoss )
	{
		if( KFGameLength != GL_Custom)
		{
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[4],Class'Class'));
		} else {
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[4],Class'Class'));
		}
	}
	else if ( WaveNum == FinalWave -5 && bUseEndGameBoss )
	{
		if( KFGameLength != GL_Custom)
		{
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[5],Class'Class'));
		} else {
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[5],Class'Class'));
		}
	}
	else if ( WaveNum == FinalWave -6 && bUseEndGameBoss )
	{
		if( KFGameLength != GL_Custom)
		{
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[6],Class'Class'));
		} else {
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[6],Class'Class'));
		}
	}
	else if ( WaveNum == FinalWave -7 && bUseEndGameBoss ) 
	{
		if( KFGameLength != GL_Custom)
		{
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.EndGameBossWaveBossClass[7],Class'Class'));
		} else {
			NextSpawnSquad[0] 	= Class<KFMonster>(DynamicLoadObject(EndGameBossWaveBossClass[7],Class'Class'));
		}
	}
    if( LastZVol==none )
    {
        LastZVol = FindSpawningVolume(false, true);
        if (LastZVol!=None)
            LastSpawningVolume = LastZVol;
    }
    if(LastZVol == None)
    {
        LastZVol = FindSpawningVolume(true, true);
        if( LastZVol!=None )
            LastSpawningVolume = LastZVol;
        if( LastZVol == none )
        {
            TryToSpawnInAnotherVolume(true);
            return false;
        }
    }
    // How many zombies can we have left to spawn at once
    ZombiesAtOnceLeft = MaxMonsters - NumMonsters;
    if(LastZVol.SpawnInHere(NextSpawnSquad,,numspawned,TotalMaxMonsters,32/*ZombiesAtOnceLeft*/,,true))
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
function AddSpecialPatriarchSquadFromCollection()
{
    local Class<KFMonster> MC;
    local array< class<KFMonster> > TempSquads;
    local int i,j;

    for( i=0; i<MonsterCollectionWaveBoss.default.FinalSquads[FinalSquadNum].ZedClass.Length; i++ )
    {
        if( MonsterCollectionWaveBoss.default.FinalSquads[FinalSquadNum].ZedClass[i]=="" )
        {
            Continue;
        }
        MC = Class<KFMonster>(DynamicLoadObject(MonsterCollectionWaveBoss.default.FinalSquads[FinalSquadNum].ZedClass[i],Class'Class'));

        if( MC==None )
        {
            Continue;
        }
        for( j=0; j<MonsterCollectionWaveBoss.default.FinalSquads[FinalSquadNum].NumZeds[i]; j++ )
        {
            TempSquads[TempSquads.Length] = MC;
        }
    }
    NextSpawnSquad = TempSquads;
}
simulated function PrepareSpecialSquadsFromGameType()
{
    if( KFGameLength == GL_Short )
    {
        FinalWave = 7;
    }
    else if( KFGameLength == GL_Normal )
    {
        FinalWave = 7;
    }
    else if( KFGameLength == GL_Long )
    {
        FinalWave = 7;
    }
}
simulated function PrepareSpecialSquadsFromCollection()
{
    if( KFGameLength == GL_Short )
    {
        FinalWave = 7;
    }
    else if( KFGameLength == GL_Normal )
    {
        FinalWave = 7;
    }
    else if( KFGameLength == GL_Long )
    {
        FinalWave = 7;
    }
}
defaultproperties
{
     MonsterCollectionWaveBoss=Class'KFMod.FDWaveBossMonstersCollection'
     EndGameBossWaveBossClass(0)="KFChar.ZombieKF2FleshpoundBoss_STANDARD"
     EndGameBossWaveBossClass(1)="KFChar.ZombieVampireFire"
     EndGameBossWaveBossClass(2)="KFChar.ZombieKF2BossFleshpoundSilver_STANDARD"
     EndGameBossWaveBossClass(3)="KFChar.ZombieJasonVoorhees_X_STANDARD"
     EndGameBossWaveBossClass(4)="KFChar.ZombieTheNemesis_STANDARD"
     EndGameBossWaveBossClass(5)="KFChar.ZombieBossMMV_STANDARD"
     EndGameBossWaveBossClass(6)="KFChar.ZombiePatriarch_STANDARD"
     EndGameBossWaveBossClass(7)="KFChar.ZombiePatriarchKF2_STANDARD"
     StartingCashNormal=4000
     StartingCashHard=4000
     StartingCashSuicidal=4000
     StartingCashHell=4000
     MinRespawnCashBeginner=4000
     MinRespawnCashNormal=4000
     MinRespawnCashHard=4000
     MinRespawnCashSuicidal=4000
     MinRespawnCashHell=4000
     GameName="Floor Of Dead: Against Bosses"
     Description="Face all the Floor Of Dead bosses in each wave, study him and learn how to defeat him."
}
