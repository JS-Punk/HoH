class HoH_ExplorerGameType extends HoH_GameType
    config;

var class<KFMonstersBossEventCollection> MonsterCollectionExplorer;

function array<IMClassList> LoadUpMonsterListFromCollection()
{
    local array<IMClassList> InitMList;
    local int i,j;
    local Class<KFMonster> MC;

    for( i=0; i<MonsterCollectionExplorer.default.MonsterClasses.Length; i++ )
    {
        if( MonsterCollectionExplorer.default.MonsterClasses[i].MClassName=="" || MonsterCollectionExplorer.default.MonsterClasses[i].MID=="" )
            Continue;
        MC = Class<KFMonster>(DynamicLoadObject(MonsterCollectionExplorer.default.MonsterClasses[i].MClassName,Class'Class'));

        if( MC==None ) Continue;

        MC.static.PreCacheAssets(Level);

        InitMList.Length = j+1;
        InitMList[j].MClass = MC;
        InitMList[j].ID = MonsterCollectionExplorer.default.MonsterClasses[i].MID;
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
        if( KFLRules==none )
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
    if(KFLRules==none) KFLRules = spawn(class'KFLevelRules');

    log("KFLRules = "$KFLRules);

    log("Game length = "$KFGameLength);

    if( KFGameLength != GL_Custom )
    {
        bUseEndGameBoss 		= true;
        bRespawnOnBoss 			= true;
        if( StandardMonsterClasses.Length > 0 )
        {
            MonsterClasses 		= StandardMonsterClasses;
        }
        MonsterSquad 			= StandardMonsterSquads;
        MaxZombiesOnce 			= StandardMaxZombiesOnce;
        bCustomGameLength 		= false;
        UpdateGameLength();

        if ( GameDifficulty >= 7.0 ) // Hell on Earth
        {
            TimeBetweenWaves 	= TimeBetweenWavesHell;
            StartingCash 		= StartingCashHell;
            MinRespawnCash 		= MinRespawnCashHell;
        }
        else if ( GameDifficulty >= 5.0 ) // Suicidal
        {
            TimeBetweenWaves 	= TimeBetweenWavesSuicidal;
            StartingCash 		= StartingCashSuicidal;
            MinRespawnCash 		= MinRespawnCashSuicidal;
        }
        else if ( GameDifficulty >= 4.0 ) // Hard
        {
            TimeBetweenWaves 	= TimeBetweenWavesHard;
            StartingCash 		= StartingCashHard;
            MinRespawnCash 		= MinRespawnCashHard;
        }
        else if ( GameDifficulty >= 2.0 ) // Normal
        {
            TimeBetweenWaves 	= TimeBetweenWavesNormal;
            StartingCash 		= StartingCashNormal;
            MinRespawnCash 		= MinRespawnCashNormal;
        }
        else // Beginner
        {
            TimeBetweenWaves 	= TimeBetweenWavesBeginner;
            StartingCash 		= StartingCashBeginner;
            MinRespawnCash 		= MinRespawnCashBeginner;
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
    function bool UpdateMonsterCount() 
    {
        return Super.UpdateMonsterCount();
    }

    function bool BootShopPlayers()
    {
        return Super.BootShopPlayers();
    }

    function OpenShops()
    {
        Super.OpenShops();
        SetupPickups();
    }

    function CloseShops()
    {
        Super.CloseShops();
    }

    function Timer()
    {
        Super.Timer();
    }

    function float CalcNextSquadSpawnTime()
    {
        return Super.CalcNextSquadSpawnTime();
    }

    function DoWaveEnd()
    {
        Super.DoWaveEnd();
    }

    function InitMapWaveCfg()
    {
        Super.InitMapWaveCfg();
    }

    function StartWaveBoss()
    {
        Super.StartWaveBoss();
    }

    function UpdateViews() 
    {
        Super.UpdateViews();
    }

    function SetupPickups()
    {
        local int NumWeaponPickups, NumAmmoPickups, Random, i, j;
        local int m;

        if 	   (GameDifficulty >= 5.0 )
        {
            NumWeaponPickups 	= WeaponPickups.Length * 0.2;
            NumAmmoPickups 		= AmmoPickups.Length * 0.5;
        }
        else if(GameDifficulty >= 4.0 )
        {
            NumWeaponPickups 	= WeaponPickups.Length * 0.3;
            NumAmmoPickups 		= AmmoPickups.Length * 0.6;
        }
        else if(GameDifficulty >= 2.0 )
        {
            NumWeaponPickups 	= WeaponPickups.Length * 0.4;
            NumAmmoPickups 		= AmmoPickups.Length * 0.7;
        } else {
            NumWeaponPickups 	= WeaponPickups.Length * 0.5;
            NumAmmoPickups 		= AmmoPickups.Length * 0.8;
        }

        for ( m = 0; m < WeaponPickups.Length ; m++ )
        {
            WeaponPickups[m].DisableMe();
        }

        for ( m = 0; m < AmmoPickups.Length ; m++ )
        {
            AmmoPickups[m].GotoState('Sleeping', 'DelayedSpawn');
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

        j = 0;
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
        Super.EndState();
    }
}
// Sobrescribir CheckEndGame para evitar que el juego termine, punto.
function bool CheckEndGame(PlayerReplicationInfo Winner, string Reason)
{
    // Siempre devolver false para evitar que el juego termine
    // Excepto si es por TimeLimit y estamos en una ola activa
    if (Reason == "TimeLimit" && (bWaveInProgress || bWaveBossInProgress))
    {
        return Super.CheckEndGame(Winner, Reason);
    }    
    // En cualquier otro caso, no terminar el juego
    return false;
}
function AddSpecialSquadFromCollection()
{
    local Class<KFMonster> MC;
    local array< class<KFMonster> > TempSquads;
    local int i,j;

    for( i=0; i<MonsterCollectionExplorer.default.SpecialSquads[WaveNum].ZedClass.Length; i++ )
    {
        if( MonsterCollectionExplorer.default.SpecialSquads[WaveNum].ZedClass[i]=="" )
        {
            Continue;
        }
        MC = Class<KFMonster>(DynamicLoadObject(MonsterCollectionExplorer.default.SpecialSquads[WaveNum].ZedClass[i],Class'Class'));
        if( MC==None )
        {
            Continue;
        }
        for( j=0; j<MonsterCollectionExplorer.default.SpecialSquads[WaveNum].NumZeds[i]; j++ )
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
        if( KFGameLength != GL_Custom && !bUsedSpecialSquad && (MonsterCollectionExplorer.default.SpecialSquads.Length >= WaveNum || SpecialSquads.Length >= WaveNum) && MonsterCollectionExplorer.default.SpecialSquads[WaveNum].ZedClass.Length > 0 && (SpecialListCounter%2 == 1))
        {
            AddSpecialSquad();
        } else {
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

    FinalSquadNum 		  = 0;
    NextSpawnSquad.Length = 1;
    
    if( KFGameLength != GL_Custom)
    {
        NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(MonsterCollectionExplorer.default.EndGameBossClass,Class'Class'));
    } else {
        NextSpawnSquad[0] = Class<KFMonster>(DynamicLoadObject(EndGameBossClass,Class'Class'));
    }
    if( LastZVol==none )
    {
        LastZVol = FindSpawningVolume(false, true);
        if( LastZVol!=None )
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
function AddSpecialPatriarchSquadFromCollection()
{
    local Class<KFMonster> MC;
    local array< class<KFMonster> > TempSquads;
    local int i,j;

    for( i=0; i<MonsterCollectionExplorer.default.FinalSquads[FinalSquadNum].ZedClass.Length; i++ )
    {
        if( MonsterCollectionExplorer.default.FinalSquads[FinalSquadNum].ZedClass[i]=="" )
        {
            Continue;
        }

        MC = Class<KFMonster>(DynamicLoadObject(MonsterCollectionExplorer.default.FinalSquads[FinalSquadNum].ZedClass[i],Class'Class'));

        if( MC==None )
        {
            Continue;
        }

        for( j=0; j<MonsterCollectionExplorer.default.FinalSquads[FinalSquadNum].NumZeds[i]; j++ )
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
            MonsterCollectionExplorer.default.SpecialSquads[i] = MonsterCollectionExplorer.default.ShortSpecialSquads[i];
        }
    }
    else if( KFGameLength == GL_Normal )
    {
        FinalWave = 0;
        for( i=0; i<FinalWave; i++ )
        {
            Waves[i] = NormalWaves[i];
            MonsterCollectionExplorer.default.SpecialSquads[i] = MonsterCollectionExplorer.default.NormalSpecialSquads[i];
        }
    }
    else if( KFGameLength == GL_Long )
    {
        FinalWave = 0;
        for( i=0; i<FinalWave; i++ )
        {
            Waves[i] = LongWaves[i];
            MonsterCollectionExplorer.default.SpecialSquads[i] = MonsterCollectionExplorer.default.LongSpecialSquads[i];
        }
    }
}
// Sobrescribe la función PlayerKilled para manejar los suicidios durante Trader Time
function PlayerKilled(Controller Killer, Controller Killed)
{
   
    // Si estamos en Trader Time, asegurarnos que el jugador pueda respawnear
    if (!bWaveInProgress && !bWaveBossInProgress && Killed != None && Killed.PlayerReplicationInfo != None)
    {
        Killed.PlayerReplicationInfo.bOutOfLives = false;
        Killed.PlayerReplicationInfo.NumLives = 0;
        
        if (KFPlayerController(Killed) != None)
        {
            KFPlayerController(Killed).bSpawnedThisWave = false;
        }
    }
}
function AmmoPickedUp(KFAmmoPickup PickedUp) 
{
    local int i, Random;
    local array<int> ValidIndices;
    local float SpawnChance, DifficultyMod;
    
    for (i = 0; i < AmmoPickups.Length; i++)
    {
        if (AmmoPickups[i] != PickedUp && AmmoPickups[i].bSleeping)
        {
            ValidIndices[ValidIndices.Length] = i;
        }
    }
    
    DifficultyMod = 0.65 - (GameDifficulty * 0.0625);
    SpawnChance = DifficultyMod / float(AmmoPickups.Length);
    
    if (FRand() <= SpawnChance)
    {
        if (ValidIndices.Length > 0)
        {
            Random = Rand(ValidIndices.Length);
            AmmoPickups[ValidIndices[Random]].GotoState('Sleeping', 'DelayedSpawn');
            return;
        }
        
        PickedUp.GotoState('Sleeping', 'DelayedSpawn');
    }
}
defaultproperties
{
     MonsterCollectionExplorer=Class'KFMod.KFMonstersBossEventCollection'
     StartingCashBeginner=9000000
     StartingCashNormal=9000000
     StartingCashHard=9000000
     StartingCashSuicidal=9000000
     StartingCashHell=9000000
     MinRespawnCashBeginner=9000000
     MinRespawnCashNormal=9000000
     MinRespawnCashHard=9000000
     MinRespawnCashSuicidal=9000000
     MinRespawnCashHell=9000000
     EndGameBossClass="KFChar.ZombieKF2FleshpoundBossEvent_STANDARD"
     GameName="Floor Of Dead: Explorer"
     Description="A game mode destined for exploring maps, knowing the weapons and benefits available, all markets are open and you have unlimited money."
}