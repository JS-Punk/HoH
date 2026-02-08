class HoH_EventGameType extends HoH_Gametype
    config;

var class<KFMonstersBossEventCollection> MonsterCollectionBossEvent;
var() string EndGameBossEventClass; 
// Spawn a helper squad for the patriarch when he runs off to heal
function AddBossBuddySquad()
{
    local int numspawned;
    local int TotalZombiesValue;
    local int i;
    local int TempMaxMonsters;
    local int TotalSpawned;
    local int TotalZeds;
    local int SpawnDiff;

    // Scale the number of helpers by the number of players
    if( NumPlayers == 1 ) {
        TotalZeds = 3;
    }
    else if( NumPlayers <= 3 ) {
        TotalZeds = 3;
    }
    else if( NumPlayers <= 5 ) {
        TotalZeds = 3;
    }
    else if( NumPlayers >= 6 ) {
        TotalZeds = 3;
    }
    else if( NumPlayers >= 7 ) {
        TotalZeds = 3;
    }
    else if( NumPlayers >= 8 ) {
        TotalZeds = 3;
    }
    else if( NumPlayers >= 9 ) {
        TotalZeds = 3;
    }	
    else if( NumPlayers >= 10 ) {
        TotalZeds = 3;
    }
    for ( i = 0; i < 10; i++ )
    {
        if( TotalSpawned >= TotalZeds )
        {
            FinalSquadNum++;
            return;
        }
        numspawned = 0;

        // Set up the squad for spawning
        NextSpawnSquad.length = 0;
        AddSpecialPatriarchSquad();

        LastZVol = FindSpawningVolume();
        if( LastZVol!=None )
            LastSpawningVolume = LastZVol;

        if(LastZVol == None)
        {
            LastZVol = FindSpawningVolume();
            if( LastZVol!=None )
                LastSpawningVolume = LastZVol;

            if( LastZVol == none )
            {
                log("Error!!! Couldn't find a place for the Patriarch squad after 2 tries!!!");
            }
        }
        // See if we've reached the limit
        if( (NextSpawnSquad.Length + TotalSpawned) > TotalZeds )
        {
            SpawnDiff = (NextSpawnSquad.Length + TotalSpawned) - TotalZeds;

            if( NextSpawnSquad.Length > SpawnDiff )
            {
                NextSpawnSquad.Remove(0, SpawnDiff);
            }
            else
            {
                FinalSquadNum++;
                return;
            }
            if( NextSpawnSquad.Length == 0 )
            {
                FinalSquadNum++;
                return;
            }
        }
        // Spawn the squad
        TempMaxMonsters =999;
        if( LastZVol.SpawnInHere(NextSpawnSquad,,numspawned,TempMaxMonsters,999,TotalZombiesValue) )
        {
            NumMonsters += numspawned;
            WaveMonsters+= numspawned;
            TotalSpawned += numspawned;

            NextSpawnSquad.Remove(0, numspawned);
        }
    }
    FinalSquadNum++;
}
function array<IMClassList> LoadUpMonsterListFromCollection()
{
    local array<IMClassList> InitMList;
    local int i,j;
    local Class<KFMonster> MC;

    for( i=0; i<MonsterCollectionBossEvent.default.MonsterClasses.Length; i++ )
    {
        if( MonsterCollectionBossEvent.default.MonsterClasses[i].MClassName=="" || MonsterCollectionBossEvent.default.MonsterClasses[i].MID=="" )
            Continue;
        MC = Class<KFMonster>(DynamicLoadObject(MonsterCollectionBossEvent.default.MonsterClasses[i].MClassName,Class'Class'));

        if( MC==None ) Continue;

        MC.static.PreCacheAssets(Level);

        InitMList.Length = j+1;
        InitMList[j].MClass = MC;
        InitMList[j].ID = MonsterCollectionBossEvent.default.MonsterClasses[i].MID;
        j++;
    }
    return InitMList;
}
event InitGame( string Options, out string Error )
{
    local KFLevelRules KFLRit;
    local ShopVolume SH;
    local ZombieVolume ZZ;

    Super.InitGame(Options, Error);

    MaxPlayers = Clamp(GetIntOption( Options, "MaxPlayers", MaxPlayers ),0,50);
    default.MaxPlayers = Clamp( default.MaxPlayers, 0, 50 );

    foreach DynamicActors(class'KFLevelRules',KFLRit)
    {
        if (KFLRules==none)
            KFLRules = KFLRit;
        else Warn("MULTIPLE KFLEVELRULES FOUND!!!!!");
    }
    foreach AllActors(class'ShopVolume',SH)
    {
        if(!SH.bObjectiveModeOnly || bUsingObjectiveMode )
        {
            ShopList[ShopList.Length] = SH;
        }
    }
    foreach DynamicActors(class'ZombieVolume',ZZ)
    {
        if(!ZZ.bObjectiveModeOnly || bUsingObjectiveMode)
        {
            ZedSpawnList[ZedSpawnList.Length] = ZZ;
        }
    }
    //provide default rules if mapper did not need custom one
    if (KFLRules==none)
        KFLRules = spawn(class'KFLevelRules');

    log("KFLRules = "$KFLRules);

    log("Game length = "$KFGameLength);

    if( KFGameLength != GL_Custom )
    {
        // Set up the default game type settings
        bUseEndGameBoss = true;
        bRespawnOnBoss = true;
        if( StandardMonsterClasses.Length > 0 )
        {
            MonsterClasses = StandardMonsterClasses;
        }
        MonsterSquad = StandardMonsterSquads;
        MaxZombiesOnce = StandardMaxZombiesOnce;
        bCustomGameLength = false;
        UpdateGameLength();

        // Set difficulty based values
        if ( GameDifficulty >= 7.0 ) // Hell on Earth
        {
            TimeBetweenWaves = TimeBetweenWavesHell;
            StartingCash = StartingCashHell;
            MinRespawnCash = MinRespawnCashHell;
        }
        else if ( GameDifficulty >= 5.0 ) // Suicidal
        {
            TimeBetweenWaves = TimeBetweenWavesSuicidal;
            StartingCash = StartingCashSuicidal;
            MinRespawnCash = MinRespawnCashSuicidal;
        }
        else if ( GameDifficulty >= 4.0 ) // Hard
        {
            TimeBetweenWaves = TimeBetweenWavesHard;
            StartingCash = StartingCashHard;
            MinRespawnCash = MinRespawnCashHard;
        }
        else if ( GameDifficulty >= 2.0 ) // Normal
        {
            TimeBetweenWaves = TimeBetweenWavesNormal;
            StartingCash = StartingCashNormal;
            MinRespawnCash = MinRespawnCashNormal;
        }
        else //if ( GameDifficulty == 1.0 ) // Beginner
        {
            TimeBetweenWaves = TimeBetweenWavesBeginner;
            StartingCash = StartingCashBeginner;
            MinRespawnCash = MinRespawnCashBeginner;
        }
        InitialWave = 0;
        PrepareSpecialSquads();
    }
    else
    {
        bCustomGameLength = true;
        UpdateGameLength();
    }
    LoadUpMonsterList();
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
        // Tell all players to stop showing the path to the trader
        for ( C = Level.ControllerList; C != none; C = C.NextController )
        {
            if ( C.Pawn != none && C.Pawn.Health > 0 )
            {
                // Restore pawn collision during trader time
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
                    if ( C.Pawn!=None && KFMonster(C.Pawn)!=None && KFMonster(C.Pawn).MakeGrandEntry() )
                    {
                        ViewingBoss = KFMonster(C.Pawn);
                        Break;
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
                            PlayerController(C).ClientSetMusic(BossBattleSong[Rand(3)],MTRAN_FastFade);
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
					{	
                        if ( KFMonsterController(C)!=None && KFMonsterController(C).CanKillMeYet() )
                        {
                            C.Pawn.KilledBy( C.Pawn );
                            Break;
                        }
					}	
                }
                // if everyone's spawned and they're all dead
                if ( NumMonsters <= 0 )
                {
                    DoWaveEnd();
                }
            } // all monsters spawned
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
            if ( !bTradingDoorsOpen )
            {
                OpenShops();
            }
            // Select a shop if one isn't open
            if (KFGameReplicationInfo(GameReplicationInfo).CurrentShop == none )
            {
                SelectShop();
            }
            KFGameReplicationInfo(GameReplicationInfo).TimeToNextWave = WaveCountDown;
            if ( WaveCountDown == 30 )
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
                if( WaveNum == FinalWave && bUseEndGameBoss )
                {
                    StartWaveBoss();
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
    // Use a sine wave to somewhat randomly increase/decrease the frequency (and
    // also the intensity) of zombie squad spawning. This will give "peaks and valleys"
    // the the intensity of the zombie attacks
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
        // Only reset this at the end of wave 0. That way the sine wave that scales the intensity up/down will be somewhat random per wave
        if( WaveNum < 1 )
        {
            WaveTimeElapsed = 0;
        }
        if ( !rewardFlag )
            RewardSurvivingPlayers();

        if( bDebugMoney )
        {
            log("$$$$$$$$$$$$$$$$ Wave "$WaveNum$" TotalPossibleWaveMoney = "$TotalPossibleWaveMoney,'Debug');
            log("$$$$$$$$$$$$$$$$ TotalPossibleMatchMoney = "$TotalPossibleMatchMoney,'Debug');
            TotalPossibleWaveMoney=0;
        }
        // Clear Trader Message status
        bDidTraderMovingMessage = false;
        bDidMoveTowardTraderMessage = false;

        bWaveInProgress = false;
        bWaveBossInProgress = false;
        bNotifiedLastManStanding = false;
        KFGameReplicationInfo(GameReplicationInfo).bWaveInProgress = false;

        WaveCountDown = Max(TimeBetweenWaves,1);
        KFGameReplicationInfo(GameReplicationInfo).TimeToNextWave = WaveCountDown;
        WaveNum++;

        for ( C = Level.ControllerList; C != none; C = C.NextController )
        {
            if ( C.PlayerReplicationInfo != none )
            {
                C.PlayerReplicationInfo.bOutOfLives = false;
                C.PlayerReplicationInfo.NumLives = 0;

                if ( KFPlayerController(C) != none )
                {
                    if ( KFPlayerReplicationInfo(C.PlayerReplicationInfo) != none )
                    {
                        KFPlayerController(C).bChangedVeterancyThisWave = false;

                        if ( KFPlayerReplicationInfo(C.PlayerReplicationInfo).ClientVeteranSkill != KFPlayerController(C).SelectedVeterancy )
                        {
                            KFPlayerController(C).SendSelectedVeterancyToServer();
                        }
                    }
                }
                if ( C.Pawn != none )
                {
                    if ( PlayerController(C) != none )
                    {
                        Survivor = PlayerController(C);
                        SurvivorCount++;
                    }
                }
                else if ( !C.PlayerReplicationInfo.bOnlySpectator )
                {
                    C.PlayerReplicationInfo.Score = Max(MinRespawnCash,int(C.PlayerReplicationInfo.Score));

                    if( PlayerController(C) != none )
                    {
                        PlayerController(C).GotoState('PlayerWaiting');
                        PlayerController(C).SetViewTarget(C);
                        PlayerController(C).ClientSetBehindView(false);
                        PlayerController(C).bBehindView = False;
                        PlayerController(C).ClientSetViewTarget(C.Pawn);
                    }
                    C.ServerReStartPlayer();
                }
            }
        }
        bUpdateViewTargs = True;
        //respawn doors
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
    function StartWaveBoss()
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
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionBossEvent.default.EndGameBossEventClass,Class'Class'));
            NextspawnSquad[0].static.PreCacheAssets(Level);
        }
        else
        {
            NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossEventClass,Class'Class'));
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
            if ( PlayerController(C) != None && C.Pawn!=None )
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
        // Ramdomly select which pickups to spawn
        for ( i = 0; i < NumWeaponPickups && j < 10000; i++ )
        {
            Random = Rand(WeaponPickups.Length);

            if ( !WeaponPickups[Random].bIsEnabledNow )
            {
                WeaponPickups[Random].EnableMe();
            } else {
                i--;
            }
            j++;
        }
        for ( i = 0; i < NumAmmoPickups && j < 10000; i++ )
        {
            Random = Rand(AmmoPickups.Length);

            if ( AmmoPickups[Random].bSleeping )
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

        WaveNum = InitialWave;
        InvasionGameReplicationInfo(GameReplicationInfo).WaveNumber = WaveNum;
        // Ten second initial countdown
        WaveCountDown = 90;// Modify this if we want to make it take long for zeds to spawn initially
        SetupPickups();
    }
    function EndState()
    {
        local Controller C;

        Super.EndState();
        // Tell all players to stop showing the path to the trader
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

    for( i=0; i<MonsterCollectionBossEvent.default.SpecialSquads[WaveNum].ZedClass.Length; i++ )
    {
        if( MonsterCollectionBossEvent.default.SpecialSquads[WaveNum].ZedClass[i]=="" )
        {
            Continue;
        }
        MC = Class<KFMonster>(DynamicLoadObject(MonsterCollectionBossEvent.default.SpecialSquads[WaveNum].ZedClass[i],Class'Class'));
        if( MC==None )
        {
            Continue;
        }
        for( j=0; j<MonsterCollectionBossEvent.default.SpecialSquads[WaveNum].NumZeds[i]; j++ )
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
        // Throw in the special squad if the time is right
        if( KFGameLength != GL_Custom && !bUsedSpecialSquad && (MonsterCollectionBossEvent.default.SpecialSquads.Length >= WaveNum || SpecialSquads.Length >= WaveNum) && MonsterCollectionBossEvent.default.SpecialSquads[WaveNum].ZedClass.Length > 0 && (SpecialListCounter%2 == 1))
        {
            AddSpecialSquad();
        }
        else
        {
            BuildNextSquad();
        }
        LastZVol = FindSpawningVolume();
        if( LastZVol!=None )
            LastSpawningVolume = LastZVol;
    }
    if(LastZVol == None)
    {
        NextSpawnSquad.length = 0;
        return false;
    }
    // How many zombies can we have left to spawn at once
    ZombiesAtOnceLeft = MaxMonsters - NumMonsters;

    if( LastZVol.SpawnInHere(NextSpawnSquad,,numspawned,TotalMaxMonsters,ZombiesAtOnceLeft,TotalZombiesValue) )
    {
        NumMonsters += numspawned; //NextSpawnSquad.Length;
        WaveMonsters+= numspawned; //NextSpawnSquad.Length;

        if( bDebugMoney )
        {
			if ( GameDifficulty >= 8.0 ) // Hell on Earth
			{
				TotalZombiesValue *= 0.4;
			}						
            else if ( GameDifficulty >= 7.0 ) // Hell on Earth
            {
                TotalZombiesValue *= 0.5;
            }
            else if ( GameDifficulty >= 5.0 ) // Suicidal
            {
                TotalZombiesValue *= 0.6;
            }
            else if ( GameDifficulty >= 4.0 ) // Hard
            {
                TotalZombiesValue *= 0.75;
            }
            else if ( GameDifficulty >= 2.0 ) // Normal
            {
                TotalZombiesValue *= 1.0;
            }
            else //if ( GameDifficulty == 1.0 ) // Beginner
            {
                TotalZombiesValue *= 2.0;
            }
            TotalPossibleWaveMoney += TotalZombiesValue;
            TotalPossibleMatchMoney += TotalZombiesValue;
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

    FinalSquadNum = 0;
    // Force this to the final boss class
    NextSpawnSquad.Length = 1;
	
    if( KFGameLength != GL_Custom)
    {
        NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionBossEvent.default.EndGameBossEventClass,Class'Class'));
    }
    else
    {
        NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossEventClass,Class'Class'));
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

    for( i=0; i<MonsterCollectionBossEvent.default.FinalSquads[FinalSquadNum].ZedClass.Length; i++ )
    {
        if( MonsterCollectionBossEvent.default.FinalSquads[FinalSquadNum].ZedClass[i]=="" )
        {
            Continue;
        }
        MC = Class<KFMonster>(DynamicLoadObject(MonsterCollectionBossEvent.default.FinalSquads[FinalSquadNum].ZedClass[i],Class'Class'));

        if( MC==None )
        {
            Continue;
        }

        for( j=0; j<MonsterCollectionBossEvent.default.FinalSquads[FinalSquadNum].NumZeds[i]; j++ )
        {
            TempSquads[TempSquads.Length] = MC;
        }
    }
    NextSpawnSquad = TempSquads;
}
simulated function PrepareSpecialSquadsFromGameType()
{
    local int i;

    if( KFGameLength == GL_Short )
    {
        FinalWave = 0;
        for( i=0; i<FinalWave; i++ )
        {
            Waves[i] = ShortWaves[i];
            SpecialSquads[i] = ShortSpecialSquads[i];
        }
    }
    else if( KFGameLength == GL_Normal )
    {
        FinalWave = 0;
        for( i=0; i<FinalWave; i++ )
        {
            Waves[i] = NormalWaves[i];
            SpecialSquads[i] = NormalSpecialSquads[i];
        }
    }
    else if( KFGameLength == GL_Long )
    {
        FinalWave = 0;
        for( i=0; i<FinalWave; i++ )
        {
            Waves[i] = LongWaves[i];
            SpecialSquads[i] = LongSpecialSquads[i];
        }
    }
}
simulated function PrepareSpecialSquadsFromCollection()
{
    local int i;
    if( KFGameLength == GL_Short )
    {
        FinalWave = 0;
        for( i=0; i<FinalWave; i++ )
        {
            Waves[i] = ShortWaves[i];
            MonsterCollectionBossEvent.default.SpecialSquads[i] = MonsterCollectionBossEvent.default.ShortSpecialSquads[i];
        }
    }
    else if( KFGameLength == GL_Normal )
    {
        FinalWave = 0;
        for( i=0; i<FinalWave; i++ )
        {
            Waves[i] = NormalWaves[i];
            MonsterCollectionBossEvent.default.SpecialSquads[i] = MonsterCollectionBossEvent.default.NormalSpecialSquads[i];
        }
    }
    else if( KFGameLength == GL_Long )
    {
        FinalWave = 0;
        for( i=0; i<FinalWave; i++ )
        {
            Waves[i] = LongWaves[i];
            MonsterCollectionBossEvent.default.SpecialSquads[i] = MonsterCollectionBossEvent.default.LongSpecialSquads[i];
        }
    }
}
static function FillPlayInfo(PlayInfo PlayInfo)
{
    Super(Info).FillPlayInfo(PlayInfo);  // Always begin with calling parent

    PlayInfo.AddSetting(default.GameGroup,"GameDifficulty", 			GetDisplayText("GameDifficulty"),   0, 0, "Select", default.GIPropsExtras[0], "Xb");
    PlayInfo.AddSetting(default.GameGroup,"KFGameLength",   			GetDisplayText("KFGameLength"),     0, 1, "Select", default.GIPropsExtras[1], "Xb", , true);
    PlayInfo.AddSetting(default.SandboxGroup,"FinalWave", 				GetDisplayText("Waves"),      50, 4, "Text", "10;0:15");
    PlayInfo.AddSetting(default.SandboxGroup,"WaveStartSpawnPeriod", 	GetDisplayText("WaveStartSpawnPeriod"),50,5,"Text","3;0.0:6.0");
    PlayInfo.AddSetting(default.SandboxGroup,"StartingCash", 			GetDisplayText("StartingCash"),0,0,"Text","200;0:3000");
    PlayInfo.AddSetting(default.SandboxGroup,"MinRespawnCash", 			GetDisplayText("MinRespawnCash"),0,1,"Text","200;0:3000");

    if( class'ROEngine.ROLevelInfo'.static.RODebugMode() )
    {
        PlayInfo.AddSetting(default.SandboxGroup,"TimeBetweenWaves", 	GetDisplayText("TimeBetweenWaves"),0,3,"Text","60;1:999");
    } else {
        PlayInfo.AddSetting(default.SandboxGroup,"TimeBetweenWaves", 	GetDisplayText("TimeBetweenWaves"),0,3,"Text","60;1:100");
    }
    if( class'ROEngine.ROLevelInfo'.static.RODebugMode() )
    {
       PlayInfo.AddSetting(default.SandboxGroup, "MaxZombiesOnce", 		GetDisplayText("MaxZombiesOnce"),70,2,"Text","4;1:600");
    } else {
       PlayInfo.AddSetting(default.SandboxGroup, "MaxZombiesOnce", 		GetDisplayText("MaxZombiesOnce"),70,2,"Text","4;6:600");
    }
    PlayInfo.AddSetting(default.SandboxGroup,"bUseEndGameBoss", 		GetDisplayText("bUseEndGameBoss"),0,9,"Check");

    PlayInfo.AddSetting(default.ServerGroup, "LobbyTimeOut",    		GetDisplayText("LobbyTimeOut"),     0, 1, "Text",   "3;0:120",  ,True,True);
    PlayInfo.AddSetting(default.ServerGroup, "bAdminCanPause",  		GetDisplayText("bAdminCanPause"),   1, 1, "Check",           ,  ,True,True);
    PlayInfo.AddSetting(default.ServerGroup, "MaxSpectators",   		GetDisplayText("MaxSpectators"),    1, 1, "Text",    "6;0:32",  ,True,True);
    PlayInfo.AddSetting(default.ServerGroup, "MaxPlayers",     		 	GetDisplayText("MaxPlayers"),       0, 1, "Text",     "50;1:50",  ,True);
    PlayInfo.AddSetting(default.ServerGroup, "MaxIdleTime",     		GetDisplayText("MaxIdleTime"),      0, 1, "Text",   "3;0:300",  ,True,True);

    PlayInfo.AddSetting(default.SandboxGroup,"TmpWavesInf", 			GetDisplayText("TmpWavesInf"),80,8,"Custom",";;KFGui.KFInvWaveConfig",,,);
    PlayInfo.AddSetting(default.SandboxGroup,"TmpSquadsInf",			GetDisplayText("TmpSquadsInf"),80,7,"Custom",";;KFGui.KFInvSquadConfig",,,);
    PlayInfo.AddSetting(default.SandboxGroup,"TmpMClassInf",			GetDisplayText("TmpMClassInf"),80,6,"Custom",";;KFGui.KFInvClassConfig",,,);
    // Add GRI's PIData
    if (default.GameReplicationInfoClass != None)
    {
        default.GameReplicationInfoClass.static.FillPlayInfo(PlayInfo);
        PlayInfo.PopClass();
    }
    if (default.VoiceReplicationInfoClass != None)
    {
        default.VoiceReplicationInfoClass.static.FillPlayInfo(PlayInfo);
        PlayInfo.PopClass();
    }
    if (default.BroadcastClass != None)
        default.BroadcastClass.static.FillPlayInfo(PlayInfo);
    else class'BroadcastHandler'.static.FillPlayInfo(PlayInfo);
    PlayInfo.PopClass();

    if (class'Engine.GameInfo'.default.VotingHandlerClass != None)
    {
        class'Engine.GameInfo'.default.VotingHandlerClass.static.FillPlayInfo(PlayInfo);
        PlayInfo.PopClass();
    }
    else
        log("GameInfo::FillPlayInfo class'Engine.GameInfo'.default.VotingHandlerClass = None");
}
defaultproperties
{
     MonsterCollectionBossEvent=Class'KFMod.KFMonstersBossEventCollection'
     EndGameBossEventClass="KFChar.ZombieKF2FleshpoundBossEvent_STANDARD"
     StartingCashBeginner=500000
     StartingCashNormal=500000
     StartingCashHard=500000
     StartingCashSuicidal=500000
     StartingCashHell=500000
     MinRespawnCashBeginner=0
     MinRespawnCashNormal=0
     MinRespawnCashHard=0
     MinRespawnCashSuicidal=0
     MinRespawnCashHell=0
     GameName="Floor Of Dead: Bosses Event"
     Description="A never before seen battle between the most lethal bosses of Floor Of Dead, you must be relentless and think your strategy to survive."
}
