class HoH_Gametype extends KFGameType config;

function PostBeginPlay()
{
    local HoH_AmmoPickup AP;
    
    Super.PostBeginPlay();
    
    AmmoPickups.Length = 0;
    
    foreach AllActors(class'HoH_AmmoPickup', AP)
    {
        AmmoPickups[AmmoPickups.Length] = AP;
    }
}

exec function ForceZEDTime(optional float Duration)
{
    local Controller PC;

    for(PC = Level.ControllerList; PC != none; PC = PC.NextController)
    {
        if (PC.PlayerReplicationInfo != none && PC.PlayerReplicationInfo.SteamStatsAndAchievements != none)
            PC.PlayerReplicationInfo.SteamStatsAndAchievements.bUsedCheats = true;
    }
    for(PC = Level.ControllerList; PC != none; PC = PC.NextController)
    {
        if (KFPlayerController(PC) != none)
            KFPlayerController(PC).ClientEnterZedTime();
    }
    bZEDTimeActive         = true;
    bSpeedingBackUp        = false;
    LastZedTimeEvent       = Level.TimeSeconds;

    if(Duration != 0.0)
        CurrentZEDTimeDuration = Duration;
    else
        CurrentZEDTimeDuration = ZEDTimeDuration;

    SetGameSpeed(ZedTimeSlomoScale);
}
function bool AddBot(optional string botName)
{
    return false;
}
State MatchInProgress
{
    function bool UpdateMonsterCount() 
    {
        local Controller 	C;
        local int 			i,j;

        for (C = Level.ControllerList; C != None; C = C.NextController )
        {
            if( C.Pawn!=None && C.Pawn.Health>0 )
            {
                if( Monster(C.Pawn)!=None )	i++;
                else j++;
            }
        }
        NumMonsters = i;
        
        if (!bWaveInProgress && !bWaveBossInProgress)	return true;
        
        return (j>0);
    }
    function bool BootShopPlayers()
    {
        return Super.BootShopPlayers();
    }
    function SelectShop()
    {
        Super.SelectShop();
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
        for(m = 0; m < WeaponPickups.Length ; m++)
        {
            WeaponPickups[m].DisableMe();
        }
        for(m = 0; m < AmmoPickups.Length ; m++)
        {
            AmmoPickups[m].GotoState('Sleeping', 'DelayedSpawn');
        }
        for(i = 0; i < NumWeaponPickups && j < 10000; i++)
        {
            Random = Rand(WeaponPickups.Length);

            if(!WeaponPickups[Random].bIsEnabledNow )
            {
                WeaponPickups[Random].EnableMe();
            }
            else i--;
            j++;
        }
        j = 0;
        for (i = 0; i < NumAmmoPickups && j < 10000; i++)
        {
            Random = Rand(AmmoPickups.Length);

            if (AmmoPickups[Random].bSleeping )
            {
                AmmoPickups[Random].GotoState('Pickup');
            }
            else i--;
            j++;
        }
    }
	function BeginState()
	{
		local HoH_AmmoPickup AP;
		
		AmmoPickups.Length = 0;
		
		foreach AllActors(class'HoH_AmmoPickup', AP)
		{
			AmmoPickups[AmmoPickups.Length] = AP;
		}
		
		Super.BeginState();
		SetupPickups();
	}
    function EndState()
    {
        Super.EndState();
    }
}
function AmmoPickedUp(KFAmmoPickup PickedUp) 
{
    local int 			i, 				Random;
    local array<int> 	ValidIndices;
    local float 		SpawnChance, 	DifficultyMod;
    
    for (i = 0; i < AmmoPickups.Length; i++)
    {
        if (AmmoPickups[i] != PickedUp && AmmoPickups[i].bSleeping)
        {
            ValidIndices[ValidIndices.Length] = i;
        }
    }    
    DifficultyMod 	= 0.65 - (GameDifficulty * 0.0625);
    SpawnChance 	= DifficultyMod / float(AmmoPickups.Length);
    
    if (FRand() <= SpawnChance)
    {
        if (ValidIndices.Length > 0)
        {
            Random 	= Rand(ValidIndices.Length);
            AmmoPickups[ValidIndices[Random]].GotoState('Sleeping', 'DelayedSpawn');
            return;
        }
        PickedUp.GotoState('Sleeping', 'DelayedSpawn');
    }
}
defaultproperties
{
    BotMode                   = 0
    MinPlayers                = 1
    MaxPlayers                = 10
    EndTimeDelay              = 5.0
    bPlayersVsBots            = false
    MaxLives                  = 0
    FriendlyFireScale         = 0.0
    PlayerControllerClass     = class'KFMod.KFPlayerController'
    PlayerControllerClassName = "KFmod.KFPlayerController"
    GameName                  = "Hall of Hell"
    GIPropsExtras(1)          = "0;Short;1;Medium;2;Long;3;Custom"
    KFGameLength              = GL_Normal
    ZEDTimeDuration           = 4.0
}