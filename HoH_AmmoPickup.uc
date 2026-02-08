class HoH_AmmoPickup extends KFAmmoPickup;

#exec OBJ LOAD FILE="HoH_Weapons.ukx"

var() Material KFPickupImage;
var bool bSleeping;
var bool bShowPickup;
var Controller OtherPlayer;

event PostBeginPlay()
{
    if (KFGameType(Level.Game) != none)
    {
        KFGameType(Level.Game).AmmoPickups[KFGameType(Level.Game).AmmoPickups.Length] = self;
        GotoState('Pickup');  // <-- CAMBIÁ ESTO, no 'Sleeping'
    }
}
state Pickup
{
	function Touch(Actor Other)
	{
		local Inventory              CurInv;
		local bool                   bPickedUp;
		local int                    AmmoPickupAmount;
		local Boomstick              DBShotty;
		local bool                   bResuppliedBoomstick;
		local ZombieFallenSoldierOS  Monster;
		
		Monster = ZombieFallenSoldierOS(Other);
		
		if (Monster != none && Monster.bCanPickupAmmo)
		{
			if (Monster.CurrentAmmo < Monster.MaxAmmo)
			{
				Monster.CurrentAmmo = Monster.MaxAmmo;
				PlaySound(PickupSound, SLOT_Misc);
				GotoState('Sleeping', 'Begin');
				if (KFGameType(Level.Game) != none) KFGameType(Level.Game).AmmoPickedUp(self);
			}
			return;
		}
		
		if (Pawn(Other) != none && Pawn(Other).bCanPickupInventory && Pawn(Other).Controller != none && FastTrace(Other.Location, Location))
		{
			for (CurInv = Other.Inventory; CurInv != none; CurInv = CurInv.Inventory)
			{
				if (Boomstick(CurInv) != none) DBShotty = Boomstick(CurInv);
				if (KFAmmunition(CurInv) != none && KFAmmunition(CurInv).bAcceptsAmmoPickups)
				{
					if (KFAmmunition(CurInv).AmmoPickupAmount > 1)
					{
						if (KFAmmunition(CurInv).AmmoAmount < KFAmmunition(CurInv).MaxAmmo)
						{
							if (KFPlayerReplicationInfo(Pawn(Other).PlayerReplicationInfo) != none && KFPlayerReplicationInfo(Pawn(Other).PlayerReplicationInfo).ClientVeteranSkill != none) AmmoPickupAmount = float(KFAmmunition(CurInv).AmmoPickupAmount) * KFPlayerReplicationInfo(Pawn(Other).PlayerReplicationInfo).ClientVeteranSkill.static.GetAmmoPickupMod(KFPlayerReplicationInfo(Pawn(Other).PlayerReplicationInfo), KFAmmunition(CurInv));
							else AmmoPickupAmount = KFAmmunition(CurInv).AmmoPickupAmount;
							KFAmmunition(CurInv).AmmoAmount = Min(KFAmmunition(CurInv).MaxAmmo, KFAmmunition(CurInv).AmmoAmount + AmmoPickupAmount);
							
							if (DBShotgunAmmo(CurInv) != none) bResuppliedBoomstick = true;
							bPickedUp = true;
						}
					}
					else if (KFAmmunition(CurInv).AmmoAmount < KFAmmunition(CurInv).MaxAmmo)
					{
						bPickedUp = true;
						if (FRand() <= (1.0 / Level.Game.GameDifficulty)) KFAmmunition(CurInv).AmmoAmount++;
					}
				}
			}
			if (bPickedUp)
			{
				if (bResuppliedBoomstick && DBShotty != none) DBShotty.AmmoPickedUp();
				
				AnnouncePickup(Pawn(Other));
				GotoState('Sleeping', 'Begin');
				if (KFGameType(Level.Game) != none) KFGameType(Level.Game).AmmoPickedUp(self);
			}
		}
	}
}
defaultproperties
{
     InventoryType				= class'KFMod.BullpupAmmo'
     bOnlyReplicateHidden		= false
     PickupMessage				= "Found one AmmoBox!"
     PickupSound				= Sound'KF_InventorySnd.Ammo_GenericPickup'
     PickupForce				= "AssaultAmmoPickup"
     DrawType					= DT_StaticMesh
     StaticMesh					= StaticMesh'HoH_Weapons.BoxCrate_sm'
	 Skins(0)					= Texture'HoH_Weapons.Others.Ammocrate_T'
     bDynamicLight				= true
     Physics					= PHYS_Falling
     PrePivot					= (Y=21.000000,Z=12.000000)
     AmbientGlow				= 40
	 Drawscale					= 1.3
     UV2Texture					= FadeColor'PatchTex.Common.PickupOverlay'
     TransientSoundVolume		= 100.000000
     CollisionRadius			= 23.000000
     CollisionHeight			= 10.000000
     MessageClass				= class'UnrealGame.PickupMessagePlus'
}