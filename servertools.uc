class ServerTools extends Mutator Config(ServerTools_Config);

var() config bool bDebug, bAdminAndSelectPlayers, bInjectMenu, bApplyTraderBoost, bOnlyVoteTraderGUI;
var() config string sStringMaxMonstersOnceCmd;
var() config int iDefaultTraderTime, iDefaultMaxMonstersOnce, iVoteReset;

var bool Debug, AdminAndSelectPlayers, InjectMenu, bInjected, ApplyTraderBoost, OnlyVoteTraderGUI, isBoostActive, IsTimerActive;
var int DefaultTraderTime,DefaultMaxMonstersOnce, VoteReset;
var string StringMaxMonstersOnceCmd,VoteStringMaxMonstersOnceCmd,VoteSetGameDifficultyApocalipsisCmd,VoteSetGameDifficultyNormalCmd,VoteSkipTraderCmd,VoteKillMonstersAliveCmd,VoteSetGameDifficultyHellOnEarthCmd,VoteSetGameDifficultySuicidalCmd,VoteSetWaveSpawnPeriodFastCmd,VoteSetWaveSpawnPeriodMediumCmd,VoteSetWaveSpawnPeriodLowCmd,VoteSetGameDifficultyHardCmd,VoteExtendTraderCmd, VoteSetGameDifficultyLewisCmd;
var KFGameType KFGT;
var array<string> aPlayerIDs;
var array<string> aPlayerIDsChangeMaxMonstersOnce;
var array<string> aPlayerIDsKillMonstersAlive;
var array<string> aPlayerIDsExtendTrader;
var array<string> aPlayerIDsIncreaseGameDifficulty;
var array<string> aPlayerIDsDecreaseGameDifficulty;
var array<string> aPlayerIDsSetGameDifficultyLewis;
var array<string> aPlayerIDsSetGameDifficultyNormal;
var array<string> aPlayerIDsSetGameDifficultyHard;
var array<string> aPlayerIDsSetGameDifficultySuicidal;
var array<string> aPlayerIDsSetGameDifficultyHellOnEarth;
var array<string> aPlayerIDsSetGameDifficultyApocalipsis;
var array<string> aPlayerIDsWaveSpawnPeriod;

var ServerTools Mut;

var bool bAlreadyVotedSetDifficulty,bAlreadyVotedMonstersAlive,bDisableCount,bIsOnline,bAlreadyVotedKillMonstersAlive,bAlreadyVotedExtendTrader;
var bool bAlreadyVotedWaveSpawnPeriod;

var() int MaxMonstersReplication,TotalMonstersAlive,GameDifficulty;
var() float iWaveSpawnPeriod;

struct SP
{
  var config string PName;
  var config string SteamID;
};
var() config array<SP> aSpecialPlayers;
var array<SP> SpecialPlayers;

struct ColorRecord
{
  var config string ColorName;
  var config string ColorTag;
  var config Color Color;
};
var() config array<ColorRecord> ColorList;

// Añadir esta variable a tu clase de mutator
var byte ReplicatedDifficulty;

replication
{
  unreliable if (Role == ROLE_Authority)
                  Debug, AdminAndSelectPlayers, InjectMenu, ApplyTraderBoost, OnlyVoteTraderGUI,
                  DefaultTraderTime,DefaultMaxMonstersOnce, VoteReset,
                  StringMaxMonstersOnceCmd, VoteStringMaxMonstersOnceCmd,VoteSkipTraderCmd,VoteKillMonstersAliveCmd,VoteSetGameDifficultyApocalipsisCmd,
				  VoteSetGameDifficultyNormalCmd,VoteSetGameDifficultyHellOnEarthCmd,VoteSetGameDifficultySuicidalCmd,VoteSetGameDifficultyHardCmd,
				  VoteSetWaveSpawnPeriodLowCmd,VoteExtendTraderCmd,VoteSetWaveSpawnPeriodMediumCmd,VoteSetWaveSpawnPeriodFastCmd,VoteSetGameDifficultyLewisCmd, ReplicatedDifficulty;

	reliable if(bNetDirty && Role == ROLE_Authority)
		MaxMonstersReplication,TotalMonstersAlive,iWaveSpawnPeriod,bDisableCount,GameDifficulty;	
}

simulated function PostBeginPlay()
{
	local int i;
  
	Mut 								= self;
	default.Mut 						= self;
	class'ServerTools'.default.Mut 		= self;
  
	Debug 								= bDebug;
	AdminAndSelectPlayers 				= bAdminAndSelectPlayers;
	InjectMenu 							= bInjectMenu;
	ApplyTraderBoost 					= bApplyTraderBoost;
	OnlyVoteTraderGUI 					= bOnlyVoteTraderGUI;
	IsTimerActive 						= false;
	isBoostActive 						= false;
	StringMaxMonstersOnceCmd 			= sStringMaxMonstersOnceCmd;
 
	VoteSkipTraderCmd 					= "SkipTrader";
	VoteKillMonstersAliveCmd 			= "KillMonsters";  
	VoteStringMaxMonstersOnceCmd 		= "IncreaseMonsters";
	VoteExtendTraderCmd 				= "ExtendTrader";
	VoteSetGameDifficultyLewisCmd 		= "SetDifficultyLewis";  
	VoteSetGameDifficultyNormalCmd 		= "SetDifficultyNormal";  
	VoteSetGameDifficultyHardCmd 		= "SetDifficultyHard";
	VoteSetGameDifficultySuicidalCmd 	= "SetDifficultySuicidal";
	VoteSetGameDifficultyHellOnEarthCmd = "SetDifficultyHellOnEarth";
	VoteSetGameDifficultyApocalipsisCmd = "SetDifficultyApocalipsis";
	VoteSetWaveSpawnPeriodLowCmd 		= "SetSpawnRateLow";
	VoteSetWaveSpawnPeriodMediumCmd 	= "SetSpawnRateMedium";
	VoteSetWaveSpawnPeriodFastCmd 		= "SetSpawnRateFast";
  
	DefaultTraderTime 					= iDefaultTraderTime;
	DefaultMaxMonstersOnce 				= iDefaultMaxMonstersOnce;
	VoteReset 							= iVoteReset;
	KFGT 								= KFGameType(Level.Game);

	if(KFGT == none) MutLog("-----|| KFGameType not found! ||-----");

	for(i=0; i<aSpecialPlayers.Length; i=i++)
	{
		SpecialPlayers[i] = aSpecialPlayers[i];
	}
	Enable('Tick');
}

function Timer()
{
	CriticalServerMessage("%wTrader Skip votes have been %greset%w. You can start a %bnew%w vote now!");

	aPlayerIDs.length = 0;
  
	IsTimerActive = false;
}
// Añadir esta función para reiniciar la dificultad en todos los clientes
function ResetDifficulty()
{
    local Controller C;
    local PlayerController PC;
    
    for(C = Level.ControllerList; C != none; C = C.nextController)
    {
        PC = PlayerController(C);
        if(PC != none)
        {
            // Enviar una notificación a los clientes para que actualicen su dificultad
            PC.ClientMessage("Difficulty has been changed", 'CriticalEvent');
        }
    }
}
// Modificar la función Tick para actualizar la dificultad en todos los clientes
simulated function Tick(float DeltaTime)
{
	if(Level.NetMode != NM_Standalone) bIsOnline=true;
	else bIsOnline=false;
	
	if(Level.NetMode!=NM_Client)
	{
		MaxMonstersReplication = KFGT.MaxZombiesOnce;	
		TotalMonstersAlive = KFGT.NumMonsters;	
		GameDifficulty = KFGT.GameDifficulty;
		iWaveSpawnPeriod = KFGT.KFLRules.WaveSpawnPeriod;		
	}

    if(InjectMenu && !bInjected) InjectNewMenu();

    if(Level.NetMode == NM_DedicatedServer || Level.NetMode == NM_ListenServer)
    {
        if(!KFGT.bWaveInProgress && !KFGT.IsInState('PendingMatch') && !KFGT.IsInState('GameEnded'))
        {
            if(ApplyTraderBoost)
            {
                if(!isBoostActive) GiveTraderBoost();
            }
        }
        else
        {
            if(ApplyTraderBoost) isBoostActive = false;

            Disable('Timer');

            aPlayerIDs.length = 0;
            
            IsTimerActive = false;
        }
    }
}

final function SplitStringToArray(out array<string> Parts, string Source, string Delim)
{
  Split(Source, Delim, Parts);
}

function ServerMessage(string Msg)
{
  local Controller C;
  local PlayerController PC;
  for(C = Level.ControllerList; C != none; C = C.nextController)
  {
    PC = PlayerController(C);
    if(PC != none)
    {
      SetColor(Msg);
      PC.ClientMessage(Msg);
    }
  }
}

function CriticalServerMessage(string Msg)
{
  local Controller C;
  local PlayerController PC;
  for(C = Level.ControllerList; C != none; C = C.nextController)
  {
    PC = PlayerController(C);
    if(PC != none)
    {
      SetColor(Msg);
      PC.ClientMessage(Msg, 'CriticalEvent');
    }
  }
}

function TraderBoostServerMessage(string Msg, Pawn P)
{
  if(P != none)
  {
    SetColor(Msg);
    P.ClientMessage(Msg);
  }
}

function TraderBoostCriticalServerMessage(string Msg, Pawn P)
{
  if(P != none)
  {
    SetColor(Msg);
    P.ClientMessage(Msg, 'CriticalEvent');
  }
}

function Mutate(string command, PlayerController Sender)
{
	local string PN, PID;            
	local array<string> SplitCMD;

	PN = Sender.PlayerReplicationInfo.PlayerName;
	PID = Sender.GetPlayerIDHash();

	if(Debug) MutLog("-----|| '" $command$ "' accessed by: " $PN$ " | PID: " $PID$ " ||-----");

	SplitStringToArray(SplitCMD, command, " ");

	if(command ~= VoteSkipTraderCmd)
	{
		StartSkipVote(Sender);
		return;
	}
	
	if(command ~= VoteKillMonstersAliveCmd)
	{
		StartVoteKillMonstersAlive(Sender);
		return;
	}	
	
	if(command ~= VoteExtendTraderCmd)
	{
		StartVoteExtendTrader(Sender);
		return;
	}	
	
	if(command ~= VoteSetWaveSpawnPeriodLowCmd)
	{
		StartVoteWaveSpawnPeriodLow(Sender);
		return;
	}	
	
	if(command ~= VoteSetWaveSpawnPeriodMediumCmd)
	{
		StartVoteWaveSpawnPeriodMedium(Sender);
		return;
	}	
	
	if(command ~= VoteSetWaveSpawnPeriodFastCmd)
	{
		StartVoteWaveSpawnPeriodFast(Sender);
		return;
	}
	
	if(command ~= VoteSetGameDifficultyLewisCmd)
	{
		StartVoteSetDifficultyLewis(Sender);
		return;
	}		
	
	if(command ~= VoteSetGameDifficultyNormalCmd)
	{
		StartVoteSetDifficultyNormal(Sender);
		return;
	}		
	
	if(command ~= VoteSetGameDifficultyHardCmd)
	{
		StartVoteSetDifficultyHard(Sender);
		return;
	}
	
	if(command ~= VoteSetGameDifficultySuicidalCmd)
	{
		StartVoteSetDifficultySuicidal(Sender);
		return;
	}
	
	if(command ~= VoteSetGameDifficultyHellOnEarthCmd)
	{
		StartVoteSetDifficultyHellOnEarth(Sender);
		return;
	}	
	
	if(command ~= VoteSetGameDifficultyApocalipsisCmd)
	{
		StartVoteSetDifficultyApocalipsis(Sender);
		return;
	}	
		
	if(command ~= VoteStringMaxMonstersOnceCmd)
	{
		if(KFGT.StandardMaxZombiesOnce < 64 || KFGT.MaxZombiesOnce < 64)
		{
			if(bIsOnline)
			{	
				if(KFGT.StandardMaxZombiesOnce >= 60 || KFGT.MaxZombiesOnce >= 60)
				{
					if(Level.NetMode!=NM_Client)
						bDisableCount=true;
				}
			}
			else
			{
				if(KFGT.StandardMaxZombiesOnce >= 64 || KFGT.MaxZombiesOnce >= 64)
				{
					if(Level.NetMode!=NM_Client)
						bDisableCount=true;
				}				
			}				
			StartChangeMaxMonstersOnce(Sender);
			return;
		}
	}	
	if(NextMutator != None) 
		NextMutator.Mutate(command, Sender);
}

// Reemplazo para la función StartVoteSetDifficultyApocalipsis
function bool StartVoteSetDifficultyApocalipsis(PlayerController TmpPC)
{
	local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
	local int i;
	local InvasionGameReplicationInfo GRI;

	bAlreadyVotedSetDifficulty = false;

	TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
	PlayerID = TmpPC.GetPlayerIDHash();
	for(i=0;i<aPlayerIDsSetGameDifficultyApocalipsis.length;i++)
	{
		if(aPlayerIDsSetGameDifficultyApocalipsis[i] == PlayerID)
		{
			bAlreadyVotedSetDifficulty = true;
			AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
			SetColor(AlreadyVotedMSG);
			TmpPC.ClientMessage(AlreadyVotedMSG);
			return false;
		}
	}
	if(bAlreadyVotedSetDifficulty == false)
	{
		aPlayerIDsSetGameDifficultyApocalipsis.Insert(0,1);
		aPlayerIDsSetGameDifficultyApocalipsis[0] = PlayerID;

		ServerMessage("%t" $TmpPlayerName$ " %whas started a vote for set game difficulty in Apocalipsis");

		ServerMessage("%wType in your console %bmutate " $VoteSetGameDifficultyApocalipsisCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");

		if(IsTimerActive == false)
		{
			CriticalServerMessage("%wCollecting votes for %bset game difficulty in Apocalipsis%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
			SetTimer(VoteReset, false);
			IsTimerActive = true;
		}
	}
	if(aPlayerIDsSetGameDifficultyApocalipsis.length == GetActualPlayers())
	{
		if(Debug) MutLog("-----|| All votes have been collected for set game difficulty in Apocalipsis| Timer Disabled ||-----");

		// Cambio de dificultad corregido
		KFGT.GameDifficulty = 8;
		GRI = InvasionGameReplicationInfo(Level.Game.GameReplicationInfo);
		GRI.BaseDifficulty = 8;

		// Hacer que el cambio tome efecto
		KFGT.SaveConfig();
		
		// Notificar a todos los jugadores
		ServerMessage("%wGame difficulty has been set to %rApocalipsis%w!");
		
		// Limpiar los votos
		aPlayerIDsSetGameDifficultyApocalipsis.length = 0;
		
		// Desactivar el timer
		Disable('Timer');
		IsTimerActive = false;
		
		return true;
    }
    return false;
}

// Reemplazo para la función StartVoteSetDifficultyHellOnEarth
function bool StartVoteSetDifficultyHellOnEarth(PlayerController TmpPC)
{
	local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
	local int i;
	local InvasionGameReplicationInfo GRI;

	bAlreadyVotedSetDifficulty = false;

	TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
	PlayerID = TmpPC.GetPlayerIDHash();
	for(i=0;i<aPlayerIDsSetGameDifficultyHellOnEarth.length;i++)
	{
		if(aPlayerIDsSetGameDifficultyHellOnEarth[i] == PlayerID)
		{
			bAlreadyVotedSetDifficulty = true;
			AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
			SetColor(AlreadyVotedMSG);
			TmpPC.ClientMessage(AlreadyVotedMSG);
			return false;
		}
	}
	if(bAlreadyVotedSetDifficulty == false)
	{
		aPlayerIDsSetGameDifficultyHellOnEarth.Insert(0,1);
		aPlayerIDsSetGameDifficultyHellOnEarth[0] = PlayerID;
		
		ServerMessage("%t" $TmpPlayerName$ " %whas started a vote for set game difficulty in Hell On Earth");
		ServerMessage("%wType in your console %bmutate " $VoteSetGameDifficultyHellOnEarthCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");
		
		if(IsTimerActive == false)
		{
			CriticalServerMessage("%wCollecting votes for %bset game difficulty in Hell On Earth%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
			SetTimer(VoteReset, false);
			IsTimerActive = true;
		}
	}
	if(aPlayerIDsSetGameDifficultyHellOnEarth.length == GetActualPlayers())
	{
		if(Debug) MutLog("-----|| All votes have been collected for set game difficulty in Hell On Earth| Timer Disabled ||-----");

		// Cambio de dificultad corregido
		KFGT.GameDifficulty = 7;
		GRI = InvasionGameReplicationInfo(Level.Game.GameReplicationInfo);
		GRI.BaseDifficulty = 7;

		// Hacer que el cambio tome efecto
		KFGT.SaveConfig();
		
		// Notificar a todos los jugadores
		ServerMessage("%wGame difficulty has been set to %rHell On Earth%w!");
		
		// Limpiar los votos
		aPlayerIDsSetGameDifficultyHellOnEarth.length = 0;
		
		// Desactivar el timer
		Disable('Timer');
		IsTimerActive = false;
		
		return true;
    }
    return false;
}

// Reemplazo para la función StartVoteSetDifficultySuicidal
function bool StartVoteSetDifficultySuicidal(PlayerController TmpPC)
{
	local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
	local int i;
	local InvasionGameReplicationInfo GRI;

	bAlreadyVotedSetDifficulty = false;

	TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
	PlayerID = TmpPC.GetPlayerIDHash();
	for(i=0;i<aPlayerIDsSetGameDifficultySuicidal.length;i++)
	{
		if(aPlayerIDsSetGameDifficultySuicidal[i] == PlayerID)
		{
			bAlreadyVotedSetDifficulty = true;
			AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
			SetColor(AlreadyVotedMSG);
			TmpPC.ClientMessage(AlreadyVotedMSG);
			return false;
		}
	}
	if(bAlreadyVotedSetDifficulty == false)
	{
		aPlayerIDsSetGameDifficultySuicidal.Insert(0,1);
		aPlayerIDsSetGameDifficultySuicidal[0] = PlayerID;
		
		ServerMessage("%t" $TmpPlayerName$ " %whas started a vote for set game difficulty in suicidal");
		ServerMessage("%wType in your console %bmutate " $VoteSetGameDifficultySuicidalCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");
		
		if(IsTimerActive == false)
		{
			CriticalServerMessage("%wCollecting votes for %bset game difficulty in suicidal%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
			SetTimer(VoteReset, false);
			IsTimerActive = true;
		}
	}
	if(aPlayerIDsSetGameDifficultySuicidal.length == GetActualPlayers())
	{
		if(Debug) MutLog("-----|| All votes have been collected for set game difficulty in suicidal| Timer Disabled ||-----");

		// Cambio de dificultad corregido
		KFGT.GameDifficulty = 5;
		GRI = InvasionGameReplicationInfo(Level.Game.GameReplicationInfo);
		GRI.BaseDifficulty = 5;

		// Hacer que el cambio tome efecto
		KFGT.SaveConfig();
		
		// Notificar a todos los jugadores
		ServerMessage("%wGame difficulty has been set to %rSuicidal%w!");
		
		// Limpiar los votos
		aPlayerIDsSetGameDifficultySuicidal.length = 0;
		
		// Desactivar el timer
		Disable('Timer');
		IsTimerActive = false;
		
		return true;
    }
    return false;
}

// Reemplazo para la función StartVoteSetDifficultyHard
function bool StartVoteSetDifficultyHard(PlayerController TmpPC)
{
	local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
	local int i;
	local InvasionGameReplicationInfo GRI;

	bAlreadyVotedSetDifficulty = false;

	TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
	PlayerID = TmpPC.GetPlayerIDHash();
	for(i=0;i<aPlayerIDsSetGameDifficultyHard.length;i++)
	{
		if(aPlayerIDsSetGameDifficultyHard[i] == PlayerID)
		{
			bAlreadyVotedSetDifficulty = true;
			AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
			SetColor(AlreadyVotedMSG);
			TmpPC.ClientMessage(AlreadyVotedMSG);
			return false;
		}
	}
	if(bAlreadyVotedSetDifficulty == false)
	{
		aPlayerIDsSetGameDifficultyHard.Insert(0,1);
		aPlayerIDsSetGameDifficultyHard[0] = PlayerID;

		ServerMessage("%t" $TmpPlayerName$ " %whas started a vote for set game difficulty in hard");

		ServerMessage("%wType in your console %bmutate " $VoteSetGameDifficultyHardCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");

		if(IsTimerActive == false)
		{
			CriticalServerMessage("%wCollecting votes for %bset game difficulty in hard%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
			SetTimer(VoteReset, false);
			IsTimerActive = true;
		}
	}
	if(aPlayerIDsSetGameDifficultyHard.length == GetActualPlayers())
	{
		if(Debug) MutLog("-----|| All votes have been collected for set game difficulty in hard| Timer Disabled ||-----");

		// Cambio de dificultad corregido
		KFGT.GameDifficulty = 4;
		GRI = InvasionGameReplicationInfo(Level.Game.GameReplicationInfo);
		GRI.BaseDifficulty = 4;

		// Hacer que el cambio tome efecto
		KFGT.SaveConfig();
		
		// Notificar a todos los jugadores
		ServerMessage("%wGame difficulty has been set to %rHard%w!");
		
		// Limpiar los votos
		aPlayerIDsSetGameDifficultyHard.length = 0;
		
		// Desactivar el timer
		Disable('Timer');
		IsTimerActive = false;
		
		return true;
    }
    return false;
}

// Reemplazo para la función StartVoteSetDifficultyNormal
function bool StartVoteSetDifficultyNormal(PlayerController TmpPC)
{
	local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
	local int i;
	local InvasionGameReplicationInfo GRI;

	bAlreadyVotedSetDifficulty = false;

	TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
	PlayerID = TmpPC.GetPlayerIDHash();
	for(i=0;i<aPlayerIDsSetGameDifficultyNormal.length;i++)
	{
		if(aPlayerIDsSetGameDifficultyNormal[i] == PlayerID)
		{
			bAlreadyVotedSetDifficulty = true;
			AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
			SetColor(AlreadyVotedMSG);
			TmpPC.ClientMessage(AlreadyVotedMSG);
			return false;
		}
	}
	if(bAlreadyVotedSetDifficulty == false)
	{
		aPlayerIDsSetGameDifficultyNormal.Insert(0,1);
		aPlayerIDsSetGameDifficultyNormal[0] = PlayerID;

		ServerMessage("%t" $TmpPlayerName$ " %whas started a vote for set game difficulty in Normal");

		ServerMessage("%wType in your console %bmutate " $VoteSetGameDifficultyNormalCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");

		if(IsTimerActive == false)
		{
			CriticalServerMessage("%wCollecting votes for %bset game difficulty in Normal%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
			SetTimer(VoteReset, false);
			IsTimerActive = true;
		}
	}
	if(aPlayerIDsSetGameDifficultyNormal.length == GetActualPlayers())
	{
		if(Debug) MutLog("-----|| All votes have been collected for set game difficulty in Normal| Timer Disabled ||-----");

		// Cambio de dificultad corregido
		KFGT.GameDifficulty = 2;
		GRI = InvasionGameReplicationInfo(Level.Game.GameReplicationInfo);
		GRI.BaseDifficulty = 2;

		// Hacer que el cambio tome efecto
		KFGT.SaveConfig();
		
		// Notificar a todos los jugadores
		ServerMessage("%wGame difficulty has been set to %rNormal%w!");
		
		// Limpiar los votos
		aPlayerIDsSetGameDifficultyNormal.length = 0;
		
		// Desactivar el timer
		Disable('Timer');
		IsTimerActive = false;
		
		return true;
    }
    return false;
}

// Reemplazo para la función StartVoteSetDifficultyLewis
function bool StartVoteSetDifficultyLewis(PlayerController TmpPC)
{
	local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
	local int i;
	local InvasionGameReplicationInfo GRI;

	bAlreadyVotedSetDifficulty = false;

	TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
	PlayerID = TmpPC.GetPlayerIDHash();
	for(i=0;i<aPlayerIDsSetGameDifficultyLewis.length;i++)
	{
		if(aPlayerIDsSetGameDifficultyLewis[i] == PlayerID)
		{
			bAlreadyVotedSetDifficulty = true;
			AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
			SetColor(AlreadyVotedMSG);
			TmpPC.ClientMessage(AlreadyVotedMSG);
			return false;
		}
	}
	if(bAlreadyVotedSetDifficulty == false)
	{
		aPlayerIDsSetGameDifficultyLewis.Insert(0,1);
		aPlayerIDsSetGameDifficultyLewis[0] = PlayerID;

		ServerMessage("%t" $TmpPlayerName$ " %whas started a vote for set game difficulty in Lewis");
		ServerMessage("%wType in your console %bmutate " $VoteSetGameDifficultyLewisCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");

		if(IsTimerActive == false)
		{
			CriticalServerMessage("%wCollecting votes for %bset game difficulty in Lewis%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
			SetTimer(VoteReset, false);
			IsTimerActive = true;
		}
	}
	if(aPlayerIDsSetGameDifficultyLewis.length == GetActualPlayers())
	{
		if(Debug) MutLog("-----|| All votes have been collected for set game difficulty in Lewis| Timer Disabled ||-----");

		// Cambio de dificultad corregido
		KFGT.GameDifficulty = 1;
		GRI = InvasionGameReplicationInfo(Level.Game.GameReplicationInfo);
		GRI.BaseDifficulty = 1;

		// Hacer que el cambio tome efecto
		KFGT.SaveConfig();
		
		// Notificar a todos los jugadores
		ServerMessage("%wGame difficulty has been set to %rLewis%w!");
		
		// Limpiar los votos
		aPlayerIDsSetGameDifficultyLewis.length = 0;
		
		// Desactivar el timer
		Disable('Timer');
		IsTimerActive = false;
		
		return true;
    }
    return false;
}
function bool StartVoteExtendTrader(PlayerController TmpPC)
{
	local string  AlreadyVotedMSG, PlayerID, TmpPlayerName;
	local int i;

	bAlreadyVotedExtendTrader = false;

	TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
	PlayerID = TmpPC.GetPlayerIDHash();
	for(i=0;i<aPlayerIDsExtendTrader.length;i++)
	{
		if(aPlayerIDsExtendTrader[i] == PlayerID)
		{
			bAlreadyVotedExtendTrader = true;
			AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
			SetColor(AlreadyVotedMSG);
			TmpPC.ClientMessage(AlreadyVotedMSG);
			return false;
		}
	}
	if(bAlreadyVotedExtendTrader == false)
	{
		aPlayerIDsExtendTrader.Insert(0,1);
		aPlayerIDsExtendTrader[0] = PlayerID;
		
		ServerMessage("%t" $TmpPlayerName$ " %whas started a vote to extend trader");

		ServerMessage("%wType in your console %bmutate " $VoteExtendTraderCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");
		
		if(IsTimerActive == false)
		{
			CriticalServerMessage("%wCollecting votes to %bextend trader%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
			SetTimer(VoteReset, false);
			IsTimerActive = true;
		}
	}
	if(aPlayerIDsExtendTrader.length == GetActualPlayers())
	{
		if(Debug) MutLog("-----|| All votes have been collected to extend trader | Timer Disabled ||-----");

		KFGT.WaveCountDown=KFGT.WaveCountDown+60;	
		aPlayerIDsExtendTrader.length = 0;
		return true;
	}
}
function bool StartVoteKillMonstersAlive(PlayerController TmpPC)
{
	local string  AlreadyVotedMSG, PlayerID, TmpPlayerName;
	local int i;
	local KFMonster Monster;
	local Controller PC;

	bAlreadyVotedKillMonstersAlive = false;

	TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
	PlayerID = TmpPC.GetPlayerIDHash();
	
	for(i=0;i<aPlayerIDsKillMonstersAlive.length;i++)
	{
		if(aPlayerIDsKillMonstersAlive[i] == PlayerID)
		{
			bAlreadyVotedKillMonstersAlive = true;
			AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
			SetColor(AlreadyVotedMSG);
			TmpPC.ClientMessage(AlreadyVotedMSG);
			return false;
		}
	}
	if(bAlreadyVotedKillMonstersAlive == false)
	{
		aPlayerIDsKillMonstersAlive.Insert(0,1);
		aPlayerIDsKillMonstersAlive[0] = PlayerID;

		ServerMessage("%t" $TmpPlayerName$ " %whas started a vote to kill the specimens alive");
		ServerMessage("%wType in your console %bmutate " $VoteKillMonstersAliveCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");
		if(IsTimerActive == false)
		{
			CriticalServerMessage("%wCollecting votes to %bkill the specimens alive%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
			SetTimer( VoteReset, false);
			IsTimerActive = true;
		}
	}
	if(aPlayerIDsKillMonstersAlive.length == GetActualPlayers())
	{
		if(Debug) MutLog("-----|| All votes have been collected to kill the specimens alive | Timer Disabled ||-----");

		for ( PC = Level.ControllerList; PC != none; PC = PC.NextController )
		{
			if ( PC.PlayerReplicationInfo != none && PC.PlayerReplicationInfo.SteamStatsAndAchievements != none )
			{
				PC.PlayerReplicationInfo.SteamStatsAndAchievements.bUsedCheats = true;
			}
		}
		foreach DynamicActors(class 'KFMonster', Monster)
		{
			if(Monster.Health > 0 && !Monster.bDeleteMe)
			{
				Monster.Died(Level.GetLocalPlayerController(),class 'DamageType', Monster.Location);
			}
		}
		aPlayerIDsKillMonstersAlive.length = 0;
		return true;
	}
}

function bool StartSkipVote(PlayerController TmpPC)
{
    local string PendingMSG, EndedMSG, InProgressMSG, AlreadyVotedMSG, PlayerID, TmpPlayerName;
    local int i;
    local bool bAlreadyVoted;

    bAlreadyVoted = false;

    if(KFGT.IsInState('PendingMatch'))
    {
        PendingMSG = "%wThe game hasn't started yet!";
        SetColor(PendingMSG);
        TmpPC.ClientMessage(PendingMSG);
        return false;
    }

    if(KFGT.IsInState('GameEnded'))
    {
        EndedMSG = "%wThe game has ended!";
        SetColor(EndedMSG);
        TmpPC.ClientMessage(EndedMSG);
        return false;
    }

    if(KFGT.bWaveInProgress)
    {
        InProgressMSG = "%wYou cannot start a vote while a wave is in progress!";
        SetColor(InProgressMSG);
        TmpPC.ClientMessage(InProgressMSG);
        return false;
    }

    TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
    PlayerID = TmpPC.GetPlayerIDHash();
    for(i=0;i<aPlayerIDs.length;i++)
    {
        if(aPlayerIDs[i] == PlayerID)
        {
            bAlreadyVoted = true;
            AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
            SetColor(AlreadyVotedMSG);
            TmpPC.ClientMessage(AlreadyVotedMSG);
            return false;
        }
    }
    if(bAlreadyVoted == false)
    {
        aPlayerIDs.Insert(0,1);
        aPlayerIDs[0] = PlayerID;
        ServerMessage("%t" $TmpPlayerName$ " %wis ready to skip trader");
        ServerMessage("%wType in your console %bmutate " $VoteSkipTraderCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");
        if(IsTimerActive == false)
        {
            CriticalServerMessage("%wCollecting votes to %bSkip Trader%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
            SetTimer(VoteReset, false);
            IsTimerActive = true;
        }
    }
    if(aPlayerIDs.length == GetActualPlayers())
    {
        if(Debug) MutLog("-----|| All votes have been collected to skip trader | Timer Disabled ||-----");
        KFGT.WaveCountDown = 6;
        aPlayerIDs.length = 0;
        return true;
    }
}

function bool StartChangeMaxMonstersOnce(PlayerController TmpPC)
{
    local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
    local int i;

    bAlreadyVotedMonstersAlive = false;
    
    TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
    PlayerID = TmpPC.GetPlayerIDHash();
    for(i=0;i<aPlayerIDsChangeMaxMonstersOnce.length;i++)
    {
        if(aPlayerIDsChangeMaxMonstersOnce[i] == PlayerID)
        {
            bAlreadyVotedMonstersAlive = true;
            AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
            SetColor(AlreadyVotedMSG);
            TmpPC.ClientMessage(AlreadyVotedMSG);
            return false;
        }
    }
    if(bAlreadyVotedMonstersAlive == false)
    {
        aPlayerIDsChangeMaxMonstersOnce.Insert(0,1);
        aPlayerIDsChangeMaxMonstersOnce[0] = PlayerID;
        ServerMessage("%t" $TmpPlayerName$ " %whas started a vote to increase the maximum specimens alive to %t" $MaxMonstersReplication+4 $ "");
        ServerMessage("%wType in your console %bmutate " $VoteStringMaxMonstersOnceCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");
        if(IsTimerActive == false)
        {
            CriticalServerMessage("%wCollecting votes to %bincrease the maximum specimens alive%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
            SetTimer(VoteReset, false);
            IsTimerActive = true;
        }
    }
    if(aPlayerIDsChangeMaxMonstersOnce.length == GetActualPlayers())
    {
        if(Debug) MutLog("-----|| All votes have been collected to MaxMonstersOnce | Timer Disabled ||-----");
        KFGT.StandardMaxZombiesOnce+=4;
        KFGT.MaxZombiesOnce+=4;	
        
        if(Level.NetMode!=NM_Client)
        {
            MaxMonstersReplication = KFGT.MaxZombiesOnce;						
        }

        aPlayerIDsChangeMaxMonstersOnce.length = 0;
        return true;
    }
}

function bool StartVoteWaveSpawnPeriodLow(PlayerController TmpPC)
{
    local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
    local int i;

    bAlreadyVotedWaveSpawnPeriod = false;
    
    TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
    PlayerID = TmpPC.GetPlayerIDHash();
    for(i=0;i<aPlayerIDsWaveSpawnPeriod.length;i++)
    {
        if(aPlayerIDsWaveSpawnPeriod[i] == PlayerID)
        {
            bAlreadyVotedWaveSpawnPeriod = true;
            AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
            SetColor(AlreadyVotedMSG);
            TmpPC.ClientMessage(AlreadyVotedMSG);
            return false;
        }
    }
    if(bAlreadyVotedWaveSpawnPeriod == false)
    {
        aPlayerIDsWaveSpawnPeriod.Insert(0,1);
        aPlayerIDsWaveSpawnPeriod[0] = PlayerID;
        ServerMessage("%t" $TmpPlayerName$ " %whas started a vote to set spawn rate to low speed.");
        ServerMessage("%wType in your console %bmutate " $VoteSetWaveSpawnPeriodLowCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");
        if(IsTimerActive == false)
        {
            CriticalServerMessage("%wCollecting votes to %bfor started a vote to set spawn rate to low speed.%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
            SetTimer(VoteReset, false);
            IsTimerActive = true;
        }
    }
    if(aPlayerIDsWaveSpawnPeriod.length == GetActualPlayers())
    {
        if(Debug) MutLog("-----|| All votes have been collected for started a vote to set spawn rate to low speed. | Timer Disabled ||-----");
        KFGT.KFLRules.WaveSpawnPeriod=0.5;
        aPlayerIDsWaveSpawnPeriod.length = 0;
        return true;
    }
}

function bool StartVoteWaveSpawnPeriodMedium(PlayerController TmpPC)
{
    local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
    local int i;

    bAlreadyVotedWaveSpawnPeriod = false;
    
    TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
    PlayerID = TmpPC.GetPlayerIDHash();
    for(i=0;i<aPlayerIDsWaveSpawnPeriod.length;i++)
    {
        if(aPlayerIDsWaveSpawnPeriod[i] == PlayerID)
        {
            bAlreadyVotedWaveSpawnPeriod = true;
            AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
            SetColor(AlreadyVotedMSG);
            TmpPC.ClientMessage(AlreadyVotedMSG);
            return false;
        }
    }
    if(bAlreadyVotedWaveSpawnPeriod == false)
    {
        aPlayerIDsWaveSpawnPeriod.Insert(0,1);
        aPlayerIDsWaveSpawnPeriod[0] = PlayerID;
        ServerMessage("%t" $TmpPlayerName$ " %whas started a vote to set spawn rate to medium speed");
        ServerMessage("%wType in your console %bmutate " $VoteSetWaveSpawnPeriodMediumCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");
        if(IsTimerActive == false)
        {
            CriticalServerMessage("%wCollecting votes to %bfor started a vote to set spawn rate to medium speed.%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
            SetTimer(VoteReset, false);
            IsTimerActive = true;
        }
    }
    if(aPlayerIDsWaveSpawnPeriod.length == GetActualPlayers())
    {
        if(Debug) MutLog("-----|| All votes have been collected for started a vote to set spawn rate to medium speed. | Timer Disabled ||-----");
        KFGT.KFLRules.WaveSpawnPeriod=0.25;
        aPlayerIDsWaveSpawnPeriod.length = 0;
        return true;
    }
}

function bool StartVoteWaveSpawnPeriodFast(PlayerController TmpPC)
{
    local string AlreadyVotedMSG, PlayerID, TmpPlayerName;
    local int i;

    bAlreadyVotedWaveSpawnPeriod = false;
    
    TmpPlayerName = TmpPC.PlayerReplicationInfo.PlayerName;
    PlayerID = TmpPC.GetPlayerIDHash();
    for(i=0;i<aPlayerIDsWaveSpawnPeriod.length;i++)
    {
        if(aPlayerIDsWaveSpawnPeriod[i] == PlayerID)
        {
            bAlreadyVotedWaveSpawnPeriod = true;
            AlreadyVotedMSG = "%wYou cannot vote twice, your vote has already been registered!";
            SetColor(AlreadyVotedMSG);
            TmpPC.ClientMessage(AlreadyVotedMSG);
            return false;
        }
    }
    if(bAlreadyVotedWaveSpawnPeriod == false)
    {
        aPlayerIDsWaveSpawnPeriod.Insert(0,1);
        aPlayerIDsWaveSpawnPeriod[0] = PlayerID;
        ServerMessage("%t" $TmpPlayerName$ " %whas started a vote to set spawn rate to fast speed");
        ServerMessage("%wType in your console %bmutate " $VoteSetWaveSpawnPeriodFastCmd$ " %wif you're also ready, or %bvote%w from the ESC-Menu!");
        if(IsTimerActive == false)
        {
            CriticalServerMessage("%wCollecting votes to %bfor started a vote to set spawn rate to fast speed.%w - Votes collected will reset in %r" $VoteReset$ " %wseconds!");
            SetTimer(VoteReset, false);
            IsTimerActive = true;
        }
    }
    if(aPlayerIDsWaveSpawnPeriod.length == GetActualPlayers())
    {
        if(Debug) MutLog("-----|| All votes have been collected for started a vote to set spawn rate to fast speed. | Timer Disabled ||-----");
        KFGT.KFLRules.WaveSpawnPeriod=0.000001;
        aPlayerIDsWaveSpawnPeriod.length = 0;
        return true;
    }
}

final function bool FindSteamID(out int i, string ID)
{
    for(i=0; i<SpecialPlayers.Length; i++)
    {
        if(ID == SpecialPlayers[i].SteamID) return true;
    }
    return false;
}

simulated function InjectNewMenu()
{
    local PlayerController localController;

    bInjected = True;
    if(Debug) MutLog("-----|| Injecting ServerTools GUI Menu ||-----");

    localController= Level.GetLocalPlayerController();
  
    if(localController != none)
    {
        localController.Player.InteractionMaster.AddInteraction("HoH_Game.STInteraction", localController.Player);
    }
}

final function WhoTheFuckIsDead(PlayerController TmpPC)
{
    local Controller C;
    local string DeadPlayerMSG, DeadPlayerName, DeadPlayerID, DeadPlayerRevCode;

    for(C = Level.ControllerList; C != None; C = C.nextController)
    {
        if(C.IsA('PlayerController') && PlayerController(C).PlayerReplicationInfo.PlayerID != 0)
        {
            DeadPlayerName = C.PlayerReplicationInfo.PlayerName;
            DeadPlayerID = PlayerController(C).GetPlayerIDHash();
            DeadPlayerRevCode = Right(DeadPlayerID, 5);

            DeadPlayerMSG = "%t" $DeadPlayerName$ "%w | rev code: %t" $DeadPlayerRevCode;
            SetColor(DeadPlayerMSG);
            TmpPC.ClientMessage(DeadPlayerMSG);
        }
    }
}

function int GetActualPlayers()
{
    local Controller C;
    local PlayerReplicationInfo PRI;
    local int i;

    i = 0;
    for(C=Level.ControllerList; C!=None; C=C.NextController)
    {
        PRI = C.PlayerReplicationInfo;
        if((PRI != None) && !PRI.bBot && MessagingSpectator(C) == None && !PRI.bOnlySpectator && !PRI.bIsSpectator)
        {
            i++;
        }
    }
    if(Debug) MutLog("-----|| Actual Players Count: " $i$ " ||-----");
    return i;
}

function GiveTraderBoost()
{
    local Controller C;
    local PlayerController PC;

    MutLog("-----|| Trader Speed Boost Activated ||-----");

    isBoostActive = true;

    for(C = Level.ControllerList; C != none; C = C.nextController)
    {
        PC = PlayerController(C);
        if(PC != none && PC.Pawn != none) class'Boost'.Static.GiveBoost(PC.Pawn);
    }
}

function TimeStampLog(coerce string s)
{
    log("["$Level.TimeSeconds$"s]" @ s, 'ServerTools');
}

function MutLog(string s)
{
    log(s, 'ServerTools');
}

function SetColor(out string Msg)
{
    local int i;
    for(i=0; i<ColorList.Length; i++)
    {
        if(ColorList[i].ColorTag!="" && InStr(Msg, ColorList[i].ColorTag)!=-1)
        {
            ReplaceText(Msg, ColorList[i].ColorTag, FormatTagToColorCode(ColorList[i].ColorTag, ColorList[i].Color));
        }
    }
}

function string FormatTagToColorCode(string Tag, Color Clr)
{
    Tag=Class'GameInfo'.Static.MakeColorCode(Clr);
    Return Tag;
}

function string RemoveColor(string S)
{
    local int P;
    P=InStr(S,Chr(27));
    While(P>=0)
    {
        S=Left(S,P)$Mid(S,P+4);
        P=InStr(S,Chr(27));
    }
    Return S;
}

defaultproperties
{
    bAddToServerPackages=True
    GroupName="KF-ServerTools"
    FriendlyName="Server Tools - v1.5.2"
    Description="Collection of cool features to empower your server; Made by Vel-San.|Special thanks to P-Jay for testing!"
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
    bNetNotify=True
}
