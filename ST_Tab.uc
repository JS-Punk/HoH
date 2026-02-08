class ST_Tab extends MidGamePanel DependsOn(ServerTools);

// Left Box
var automated GUISectionBackground Left_Back_Ground_Weapon_Image;
var automated GUISectionBackground Left_Back_Ground_Weapon_Propieties;
var automated GUIButton b_GetMaxMonstersOnce; // Nuevo botón agregado
var automated GUIButton b_GetTotalMonstersAlive; // Nuevo botón agregado
var automated GUIButton b_KillMonstersAlive; // Nuevo botón agregado

// Right Box
var automated GUISectionBackground Right_Back_Ground;
var automated GUISectionBackground Right_Back_Ground_Monster_Control;
var automated GUISectionBackground Right_Back_Ground_GameType_Control;
var automated GUIButton b_VoteSkipTrader;
var automated GUIButton b_VoteExtendTrader;
var automated GUIButton b_VoteChangeMaxMonstersOnce;
var automated GUIButton b_UpdateWeapon;

var automated moComboBox co_GameDifficulty;
var automated moComboBox co_WaveSpawnPeriod;
var automated GUIButton b_VoteSetGameDifficulty;
var automated GUIButton b_GetGameActuallySettings;
var automated moNumericEdit num_InventoryGroup;

//Crear Boton Para Enviar Valor de Inventory de combobox
var automated GUIButton b_SetInventoryGroup;
var automated GUIImage i_ItemImage;

var () int Index,IndexInventoryGroup,IndexWaveSpawn;
var KFWeapon W;
var string CurrentWeapon;

//Crear un boton que depende el index ejecute una funcion u otra
var ServerTools MutRef;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    local string Concat;
    local float WSP;
    local int GD;

    MutRef = class'ServerTools'.default.Mut;
    Concat = ")";

    // Left Box
    b_GetMaxMonstersOnce.Caption = "Monsters Alive(" $ String(MutRef.MaxMonstersReplication) $ Concat;
	
    Right_Back_Ground_Monster_Control.ManageComponent(b_GetMaxMonstersOnce); 
    Right_Back_Ground_Monster_Control.ManageComponent(b_GetTotalMonstersAlive); 
    Right_Back_Ground_Monster_Control.ManageComponent(b_KillMonstersAlive); 
    Right_Back_Ground_Monster_Control.ManageComponent(b_VoteChangeMaxMonstersOnce);
    // Right Box
    Right_Back_Ground.ManageComponent(b_VoteSkipTrader);
    Right_Back_Ground.ManageComponent(b_VoteExtendTrader);
    // Left Weapon Props
    Left_Back_Ground_Weapon_Propieties.ManageComponent(b_SetInventoryGroup);
    Left_Back_Ground_Weapon_Propieties.ManageComponent(num_InventoryGroup);
    Left_Back_Ground_Weapon_Propieties.ManageComponent(b_UpdateWeapon);
    // Right GameType controls
    Right_Back_Ground_GameType_Control.ManageComponent(b_VoteSetGameDifficulty);
    Right_Back_Ground_GameType_Control.ManageComponent(co_GameDifficulty);
    Right_Back_Ground_GameType_Control.ManageComponent(co_WaveSpawnPeriod);
    Right_Back_Ground_GameType_Control.ManageComponent(b_GetGameActuallySettings);

    Super.InitComponent(MyController, MyOwner);

    // Poblado de listas
    co_GameDifficulty.AddItem("[0]Lewis");	
    co_GameDifficulty.AddItem("[1]Normal");	
    co_GameDifficulty.AddItem("[2]Hard");
	co_GameDifficulty.AddItem("[3]Suicidal");
	co_GameDifficulty.AddItem("[4]HellonEarth");
	co_GameDifficulty.AddItem("[5]Apocalipsis");


    co_WaveSpawnPeriod.AddItem("Low");
    co_WaveSpawnPeriod.AddItem("Medium");
    co_WaveSpawnPeriod.AddItem("Fast");

    // PROTECCIÓN para evitar Accessed None 'KFGT'
    if (MutRef != None && MutRef.KFGT != None && MutRef.KFGT.KFLRules != None)
    {
        // WaveSpawnPeriod
        WSP = MutRef.KFGT.KFLRules.WaveSpawnPeriod;
        if (WSP >= 0.5)                     co_WaveSpawnPeriod.SetIndex(0);
        else if (WSP > 0.1 && WSP < 0.5)    co_WaveSpawnPeriod.SetIndex(1);
        else if (WSP <= 0.000001)           co_WaveSpawnPeriod.SetIndex(2);

        // GameDifficulty
        GD = MutRef.GameDifficulty;
        if      (GD == 8)                   co_GameDifficulty.SetIndex(5);
        else if (GD == 7)                   co_GameDifficulty.SetIndex(4);
        else if (GD == 5)                   co_GameDifficulty.SetIndex(3);
        else if (GD == 4)                   co_GameDifficulty.SetIndex(2);
        else if (GD == 2)                   co_GameDifficulty.SetIndex(1);		
        else if (GD < 2)                    co_GameDifficulty.SetIndex(0);
    }
}


function Inventory GetPawnInventory() 
{
	if (PlayerOwner().Pawn != None)
		return PlayerOwner().Pawn.Weapon;
	else
		return None;
}

function SetWeaponSettings() 
{
	//Cambia InventoryGroup del arma actualmente seleccionada
	if(W.InventoryGroup!=0)//Armas Inventory 0 no deben poder cambiarse
		W.InventoryGroup=num_InventoryGroup.GetValue();;	
		
}

function UpdateCurrentWeapon() 
{
	local Inventory PawnInv;
	local string Concat;
	
	Concat=")";
	
	PawnInv = GetPawnInventory();
	if (PawnInv != None) // Verificar si el inventario del jugador no es nulo
	{
		W = KFWeapon(PawnInv); // Obtener el arma actual del inventario del jugador
		if (W != None) 
		{
			CurrentWeapon = W.default.ItemName; // Asignar el nombre del arma actual a CurrentWeapon
		}
		else 
		{
			CurrentWeapon = ""; // Si el arma actual es nula, establecer CurrentWeapon en una cadena vacía
		}
	}
	else // Si el inventario del jugador es nulo, establecer CurrentWeapon en una cadena vacía
	{
		CurrentWeapon = "";
	}
		
		
	b_GetTotalMonstersAlive.Caption = "Total Monsters Alive (" $String(MutRef.TotalMonstersAlive)$Concat;				
		
	Left_Back_Ground_Weapon_Image.Caption = ""$CurrentWeapon;						
	i_ItemImage.Image = W.TraderInfoTexture;
	
	//Inicializa InventoryGroup con el valor default o actual del arma
	num_InventoryGroup.SetValue(W.InventoryGroup);	
}


function InternalOnChange(GUIComponent Sender) 
{
	Index=co_GameDifficulty.GetIndex();
	IndexWaveSpawn=co_WaveSpawnPeriod.GetIndex();
}
function bool ClickOfAButton(GUIComponent Sender)
{
	local PlayerController PC;
	local string Concat;
	
	Concat=")";
	MutRef = class'ServerTools'.default.Mut;
	
	PC = PlayerOwner();
	
	if (Sender == b_UpdateWeapon) 
		UpdateCurrentWeapon();
	
	if (Sender == b_VoteChangeMaxMonstersOnce) 
	{			
		VoteChangeMaxMonstersMutate(PC);
		if(!MutRef.bDisableCount)//Cuando Sea 60 se desactiva
		{
			if(MutRef.bIsOnline)
				b_GetMaxMonstersOnce.Caption = "Monsters Alive(" $String(MutRef.MaxMonstersReplication+4)$Concat;						
			else
				b_GetMaxMonstersOnce.Caption = "Monsters Alive(" $String(MutRef.MaxMonstersReplication)$Concat;						
		}
	}
	
	if (Sender == b_GetGameActuallySettings) 
	{
		if(MutRef.KFGT.KFLRules.WaveSpawnPeriod>=0.5)//Low
			co_WaveSpawnPeriod.SetIndex(0);	
		else if(MutRef.KFGT.KFLRules.WaveSpawnPeriod<0.5 &&	MutRef.KFGT.KFLRules.WaveSpawnPeriod != 0.000001)//Medium
			co_WaveSpawnPeriod.SetIndex(1);
		else if(MutRef.KFGT.KFLRules.WaveSpawnPeriod<=0.000001)//Fast
			co_WaveSpawnPeriod.SetIndex(2);

		if(MutRef.GameDifficulty==8)
			co_GameDifficulty.SetIndex(5);
		else 
			if(MutRef.GameDifficulty==7)
				co_GameDifficulty.SetIndex(4);
		else 
			if(MutRef.GameDifficulty==5)
				co_GameDifficulty.SetIndex(3);
		else 
			if(MutRef.GameDifficulty==4)
				co_GameDifficulty.SetIndex(2);			
		else 
			if(MutRef.GameDifficulty==2)
				co_GameDifficulty.SetIndex(1);
		else 
			if(MutRef.GameDifficulty<2)
				co_GameDifficulty.SetIndex(0);		
	}
		
	//SetDifficulty
	if (Sender == b_VoteSetGameDifficulty) 
	{			
		if(IndexWaveSpawn==0)//Low
			VoteSetWaveSpawnPeriodLow(PC);
		else if(IndexWaveSpawn==1)//Medium
			VoteSetWaveSpawnPeriodMedium(PC);
		else if(IndexWaveSpawn==2)//Fast
			VoteSetWaveSpawnPeriodFast(PC);
			
		//Index == 0 && GameDifficulty <= Hard	
		if (Index == 0) 
		{
			VoteSetGameDifficultyLewis(PC);
		}
		else if (Index == 1) 
		{
			VoteSetGameDifficultyNormal(PC);
		}
		else if (Index == 2) 
		{
			VoteSetGameDifficultyHard(PC);
		}
		else if (Index == 3) 
		{
			VoteSetGameDifficultySuicidal(PC);
		}
		else if (Index == 4) 
		{
			VoteSetGameDifficultyHellOnEarth(PC);
		}
		else if (Index == 5) 
		{
			VoteSetGameDifficultyApocalipsis(PC);
		}		
	}	
	//SetInventoryGroup
	if (Sender == b_SetInventoryGroup) SetWeaponSettings();
	
	if (Sender == b_VoteSkipTrader) VoteSkipTraderMutate(PC);
	//ExtendTrader
	if (Sender == b_VoteExtendTrader) 
	{
		VoteExtendTraderMutate(PC);
	}

	if (Sender == b_GetMaxMonstersOnce) 
	{
		b_GetMaxMonstersOnce.Caption = "Monsters Alive(" $String(MutRef.MaxMonstersReplication)$Concat;				
	}
	
	if (Sender == b_GetTotalMonstersAlive) 
	{
		b_GetTotalMonstersAlive.Caption = "Total Monsters Alive (" $String(MutRef.TotalMonstersAlive)$Concat;				
	}
	//KillMonstersAlive
	if (Sender == b_KillMonstersAlive) VoteKillMonstersAlive(PC);
			
	return true;
}
//SetWaveSpawnPeriodFast
function VoteSetWaveSpawnPeriodFast(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSetWaveSpawnPeriodFastCmd;
  TmpPC.ServerMutate(cmd);
}
//SetWaveSpawnPeriodMedium
function VoteSetWaveSpawnPeriodMedium(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSetWaveSpawnPeriodMediumCmd;
  TmpPC.ServerMutate(cmd);
}
//SetWaveSpawnPeriodLow
function VoteSetWaveSpawnPeriodLow(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSetWaveSpawnPeriodLowCmd;
  TmpPC.ServerMutate(cmd);
}
//SetGameDifficulty Lewis
function VoteSetGameDifficultyLewis(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSetGameDifficultyLewisCmd;
  TmpPC.ServerMutate(cmd);
}
//SetGameDifficulty Normal
function VoteSetGameDifficultyNormal(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSetGameDifficultyNormalCmd;
  TmpPC.ServerMutate(cmd);
}
//SetGameDifficulty Hard
function VoteSetGameDifficultyHard(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSetGameDifficultyHardCmd;
  TmpPC.ServerMutate(cmd);
}
//SetGameDifficulty Suicidal
function VoteSetGameDifficultySuicidal(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSetGameDifficultySuicidalCmd;
  TmpPC.ServerMutate(cmd);
}
//SetGameDifficulty Hell On Earth
function VoteSetGameDifficultyHellOnEarth(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSetGameDifficultyHellOnEarthCmd;
  TmpPC.ServerMutate(cmd);
}
//SetGameDifficulty Apocalipsis
function VoteSetGameDifficultyApocalipsis(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSetGameDifficultyApocalipsisCmd;
  TmpPC.ServerMutate(cmd);
}

//ExtendTrader
function VoteExtendTraderMutate(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteExtendTraderCmd;
  TmpPC.ServerMutate(cmd);
}
//KillMonstersAlive
function VoteKillMonstersAlive(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteKillMonstersAliveCmd;
  TmpPC.ServerMutate(cmd);
}
function VoteSkipTraderMutate(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteSkipTraderCmd;
  TmpPC.ServerMutate(cmd);
}

function VoteChangeMaxMonstersMutate(PlayerController TmpPC)
{
  local string Cmd;
  cmd = class'ServerTools'.default.Mut.VoteStringMaxMonstersOnceCmd;  
  TmpPC.ServerMutate(cmd);
  
}

defaultproperties
{
     Begin Object Class=GUISectionBackground Name=Left_BG
         Caption="Weapon Name"
         WinTop=0.050000
         WinLeft=0.001500
         WinWidth=0.650000
         WinHeight=0.400000
         OnPreDraw=Left_BG.InternalPreDraw
     End Object
     Left_Back_Ground_Weapon_Image=GUISectionBackground'HoH_Game.ST_Tab.Left_BG'

     Begin Object Class=GUISectionBackground Name=Left_BG_Weap_Propieties
         Caption="Weapon Properties"
         WinTop=265.000000
         WinLeft=0.001500
         WinWidth=0.650000
         WinHeight=0.400000
         OnPreDraw=Left_BG_Weap_Propieties.InternalPreDraw
     End Object
     Left_Back_Ground_Weapon_Propieties=GUISectionBackground'HoH_Game.ST_Tab.Left_BG_Weap_Propieties'

     Begin Object Class=GUIButton Name=NewButton
         Caption="Monsters Alive()"
         Hint="Get the current number of monsters alive."
         TabOrder=4
         bBoundToParent=True
         bScaleToParent=True
         OnClick=ST_Tab.ClickOfAButton
         OnKeyEvent=NewButton.InternalOnKeyEvent
     End Object
     b_GetMaxMonstersOnce=GUIButton'HoH_Game.ST_Tab.NewButton'

     Begin Object Class=GUIButton Name=GetTotalMonstersAlive
         Caption="Total Monsters Alive ()"
         Hint="Get the total number of monsters alive."
         TabOrder=5
         bBoundToParent=True
         bScaleToParent=True
         OnClick=ST_Tab.ClickOfAButton
         OnKeyEvent=GetTotalMonstersAlive.InternalOnKeyEvent
     End Object
     b_GetTotalMonstersAlive=GUIButton'HoH_Game.ST_Tab.GetTotalMonstersAlive'

     Begin Object Class=GUIButton Name=KillMonstersAlive
         Caption="Kill Monsters Alive"
         Hint="Kill the total number of monsters alive."
         TabOrder=6
         bBoundToParent=True
         bScaleToParent=True
         OnClick=ST_Tab.ClickOfAButton
         OnKeyEvent=KillMonstersAlive.InternalOnKeyEvent
     End Object
     b_KillMonstersAlive=GUIButton'HoH_Game.ST_Tab.KillMonstersAlive'

     Begin Object Class=GUISectionBackground Name=Right_BG
         Caption="Trader Control"
         WinTop=0.050000
         WinLeft=0.650000
         WinWidth=0.350000
         WinHeight=0.202500
         OnPreDraw=Right_BG.InternalPreDraw
     End Object
     Right_Back_Ground=GUISectionBackground'HoH_Game.ST_Tab.Right_BG'

     Begin Object Class=GUISectionBackground Name=Right_BG_Monster_Control
         Caption="Monster Control"
         WinTop=150.000000
         WinLeft=0.650000
         WinWidth=0.350000
         WinHeight=0.320000
         OnPreDraw=Right_BG_Monster_Control.InternalPreDraw
     End Object
     Right_Back_Ground_Monster_Control=GUISectionBackground'HoH_Game.ST_Tab.Right_BG_Monster_Control'

     Begin Object Class=GUISectionBackground Name=Right_BG_GameType_Control
         Caption="Game Control"
         WinTop=340.049988
         WinLeft=0.650000
         WinWidth=0.350000
         WinHeight=0.275000
         OnPreDraw=Right_BG_GameType_Control.InternalPreDraw
     End Object
     Right_Back_Ground_GameType_Control=GUISectionBackground'HoH_Game.ST_Tab.Right_BG_GameType_Control'

     Begin Object Class=GUIButton Name=VoteSkipTrader
         Caption="Skip Trader Time"
         Hint="Start a vote to skip trader time."
         TabOrder=1
         bBoundToParent=True
         bScaleToParent=True
         OnClick=ST_Tab.ClickOfAButton
         OnKeyEvent=VoteSkipTrader.InternalOnKeyEvent
     End Object
     b_VoteSkipTrader=GUIButton'HoH_Game.ST_Tab.VoteSkipTrader'

     Begin Object Class=GUIButton Name=VoteExtendTrader
         Caption="Extend Trader Time"
         Hint="Start a vote to extend trader time."
         TabOrder=2
         bBoundToParent=True
         bScaleToParent=True
         OnClick=ST_Tab.ClickOfAButton
         OnKeyEvent=VoteExtendTrader.InternalOnKeyEvent
     End Object
     b_VoteExtendTrader=GUIButton'HoH_Game.ST_Tab.VoteExtendTrader'

     Begin Object Class=GUIButton Name=VoteChangeMaxMonsters
         Caption="Monsters Alive (+4)"
         Hint="Start a vote to increase the number of alive monsters."
         TabOrder=3
         bBoundToParent=True
         bScaleToParent=True
         OnClick=ST_Tab.ClickOfAButton
         OnKeyEvent=VoteChangeMaxMonsters.InternalOnKeyEvent
     End Object
     b_VoteChangeMaxMonstersOnce=GUIButton'HoH_Game.ST_Tab.VoteChangeMaxMonsters'

     Begin Object Class=GUIButton Name=GetActuallyWeaponButton
         Caption="Get Actually Weapon"
         Hint="Get actually weapon."
         TabOrder=17
         bBoundToParent=True
         bScaleToParent=True
         OnClick=ST_Tab.ClickOfAButton
         OnKeyEvent=GetActuallyWeaponButton.InternalOnKeyEvent
     End Object
     b_UpdateWeapon=GUIButton'HoH_Game.ST_Tab.GetActuallyWeaponButton'

     Begin Object Class=moComboBox Name=GameDifficultyComboBox
         bReadOnly=True
         Caption="Difficulty:"
         OnCreateComponent=GameDifficultyComboBox.InternalOnCreateComponent
         Hint="Select game difficulty."
         TabOrder=10
         OnChange=ST_Tab.InternalOnChange
     End Object
     co_GameDifficulty=moComboBox'HoH_Game.ST_Tab.GameDifficultyComboBox'

     Begin Object Class=moComboBox Name=GameWaveSpawnPeriod
         bReadOnly=True
         Caption="Spawn Period:"
         OnCreateComponent=GameWaveSpawnPeriod.InternalOnCreateComponent
         Hint="Select the speed at which squads are spawn."
         TabOrder=11
         OnChange=ST_Tab.InternalOnChange
     End Object
     co_WaveSpawnPeriod=moComboBox'HoH_Game.ST_Tab.GameWaveSpawnPeriod'

     Begin Object Class=GUIButton Name=VoteSetGameDifficulty
         Caption="Set Game Settings"
         Hint="Start a vote to set game settings."
         TabOrder=12
         bBoundToParent=True
         bScaleToParent=True
         OnClick=ST_Tab.ClickOfAButton
         OnKeyEvent=VoteSetGameDifficulty.InternalOnKeyEvent
     End Object
     b_VoteSetGameDifficulty=GUIButton'HoH_Game.ST_Tab.VoteSetGameDifficulty'

     Begin Object Class=moNumericEdit Name=inventorygroupnum
         MinValue=1
         MaxValue=5
         ComponentJustification=TXTA_Center
         CaptionWidth=0.100000
         ComponentWidth=0.300000
         Caption="Inventory Group:"
         OnCreateComponent=inventorygroupnum.InternalOnCreateComponent
         Hint="Select inventory group for the actually weapon"
         bBoundToParent=True
         bScaleToParent=True
         OnChange=ST_Tab.InternalOnChange
     End Object
     num_InventoryGroup=moNumericEdit'HoH_Game.ST_Tab.inventorygroupnum'

     Begin Object Class=GUIButton Name=SetInventoryGroupButton
         Caption="Set Inventory Group"
         Hint="Set inventory group weapon."
         TabOrder=18
         bBoundToParent=True
         bScaleToParent=True
         OnClick=ST_Tab.ClickOfAButton
         OnKeyEvent=SetInventoryGroupButton.InternalOnKeyEvent
     End Object
     b_SetInventoryGroup=GUIButton'HoH_Game.ST_Tab.SetInventoryGroupButton'

     Begin Object Class=GUIImage Name=ItemImage
         ImageStyle=ISTY_Scaled
         WinTop=0.100000
         WinLeft=0.030000
         WinWidth=256.000000
         WinHeight=256.000000
     End Object
     i_ItemImage=GUIImage'HoH_Game.ST_Tab.ItemImage'

}
