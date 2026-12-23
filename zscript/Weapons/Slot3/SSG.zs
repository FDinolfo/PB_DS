// Apply falloff once per hit, preserving penetration losses for subsequent hits.
mixin class PB_SSGFalloff
{
	override int Handle_MissileHit(Actor victim)
	{
		double savedDamage = trueDamage;
		vector3 travel = Level.Vec3Diff(startPos, pos);
		trueDamage = round(savedDamage / (1.0 + (travel dot travel) / (1024.0 * 1024.0)));
		int result = Super.Handle_MissileHit(victim);
		trueDamage = savedDamage;
		return result;
	}
}

// Single: 10 x 26. Double: 20 x 28 plus the centered 40 damage LP projectile.
class PB_SSGPellet : PB_10GAPellet
{
	mixin PB_SSGFalloff;
	Default { PB_Projectile.BaseDamage 26; }
}

class PB_SSGDoublePellet : PB_SSGPellet
{
	Default { PB_Projectile.BaseDamage 28; -PB_Projectile.SMALLIMPACT; }
}

class PB_SSGCenterPellet : PB_10GAPellet_LP
{
	mixin PB_SSGFalloff;
	Default { PB_Projectile.BaseDamage 40; }
}

class PBSSGHasUnloaded : Inventory { Default { Inventory.MaxAmount 1; } }
class RespectSSG : Inventory { Default { Inventory.MaxAmount 1; } }
class SSGBarrelHeat : Inventory { Default { Inventory.MaxAmount 200; } }

class SSGAmmoCounter : PB_WeaponAmmo
{
	Default
	{
		Inventory.MaxAmount 2;
		+INVENTORY.IGNORESKILL
		Inventory.Icon "SGN2A0";
	}
}

// PB_WeaponBase.HandlePickup checks both magazine types on upgrade.
// AttachToOwner creates this empty counter. No left-hand ammunition is issued.
class LeftSSGAmmo : PB_WeaponAmmo
{
	Default
	{
		Inventory.MaxAmount 2;
		+INVENTORY.IGNORESKILL
		Inventory.Icon "SGN2A0";
	}
}

class PB_SSG : PB_Weapon
{
	Default
	{
		//$Title Double Barreled Shotgun
		//$Category Project Brutality - Weapons
		//$Sprite SGN2A0
		Weapon.Kickback 50;
		Weapon.SelectionOrder 400;
		Weapon.AmmoUse1 0;
		Weapon.AmmoUse2 0;
		Weapon.AmmoGive1 2;
		Weapon.AmmoGive2 0;
		weapon.slotnumber 3;
		Weapon.AmmoType1 "PB_Shell";
		Weapon.AmmoType2 "SSGAmmoCounter";
		weapon.slotpriority 0.25;
		PB_WeaponBase.AmmoTypeLeft "LeftSSGAmmo";
		+FLOORCLIP
		+DONTGIB
		+WEAPON.NOAUTOAIM
		Tag "Sawed-Off Shotgun";
		+WEAPON.NOAUTOFIRE
		Inventory.MaxAmount 1;
		Inventory.PickupMessage "Sawed-Off Shotgun (Slot 3)";
		Obituary "%o was splattered by %k's SSG";
		Inventory.PickupSound "CLIPINQS";
		Scale 0.5;
		Inventory.AltHUDIcon "SGN2A0";
		PB_WeaponBase.respectItem "RespectSSG";
		PB_WeaponBase.TailPitch 1.0;
		FloatBobStrength 0.5;
// 		PB_WeaponBase.Upgrade "PB_QuadSG";
// 		PB_WeaponBase.UpgradeKeepCvar "PB_KeepSSG";
	}

	States
	{
	Steady:
		TNT1 A 1;
		Goto Ready;

	Spawn:
		VGN2 A 0 NoDelay;
		SGN2 A 10 A_PbvpFramework("VGN2");
		"####" "#" 0 A_PbvpInterpolate();
		LOOP;

	Deselect:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "PlaceBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "PlaceFlameBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "PlaceIceBarrel");
		TNT1 A 0 {
			A_WeaponOffset(0,32);
			A_SetRoll(0);
			PB_HandleCrosshair(92);
			A_SetInventory("PB_LockScreenTilt",0);
		}
		TNT1 A 0 A_SetInventory("Unloading",0);
		TNT1 A 0 A_SetInventory("SSGSelected",0);

		TNT1 A 0;
		SG1S ABCD 1;
		TNT1 AAAAAAAAAAAAAAAAAA 0 A_Lower;
		Wait;

	Select:
		TNT1 A 0 {
			A_WeaponOffset(0,32);
			A_SetRoll(0);
			PB_HandleCrosshair(92);
			A_SetInventory("PB_LockScreenTilt",0);
		}
		TNT1 A 0; // PB_SelectIfUpgrade("PB_QuadSG");
		TNT1 A 0 PB_ResetBarrelTokens;

		Goto SelectFirstPersonLegs;
	SelectContinue:
		TNT1 A 0; // PB_SelectIfUpgrade("PB_QuadSG");
		TNT1 A 0 PB_WeapTokenSwitch("SSGSelected");
		TNT1 AAAAAAAAAAAAAAAAAA 0 A_Raise;
		TNT1 AAAAAAAA 1 A_Raise;
		Wait;

	Ready:
		TNT1 A 1; // PB_SelectIfUpgrade("PB_QuadSG");
		TNT1 A 0 A_SetInventory("HasNotPickedUpSSG",0);
		TNT1 A 0 A_JumpIfInventory("GoFatality", 1, "Steady");
		TNT1 A 0 PB_RespectIfNeeded;
	WeaponRespect:
		TNT1 A 0 {
			A_SetInventory("PB_LockScreenTilt",1);
			A_StartSound("Ironsights", CHAN_AUTO);
			A_SetCrosshair(-1);
			}
		SG50 EFGHIJKLMNO 1 A_DoPBWeaponAction;
		TNT1 A 0 A_StartSound("weapons/ssg/inspect1", CHAN_AUTO);
		SG50 PQRSTUVWXYZ 1 A_DoPBWeaponAction;
		TNT1 A 0 A_StartSound("weapons/ssg/open", CHAN_AUTO);
		SG51 ABCDEFGHIJKLMNOPQRST 1 A_DoPBWeaponAction;
		TNT1 A 0 A_StartSound("weapons/ssg/inspect2", CHAN_AUTO);
		SG51 UVWXYZ 1 A_DoPBWeaponAction;
		SG52 ABCDEFGHIJK 1 A_DoPBWeaponAction;
		TNT1 A 0 A_StartSound("weapons/ssg/inspect2", CHAN_AUTO);
		SG52 LMNOPQRSTUVWXYZ 1 A_DoPBWeaponAction;
		SG53 ABCDE 1 A_DoPBWeaponAction;
		TNT1 A 0 A_StartSound("weapons/ssg/inspect3", CHAN_AUTO);
		SG53 FGHIJKLMNOPQRST 1 A_DoPBWeaponAction;
		Goto Ready3;
	SelectAnimation:
		TNT1 A 0 A_StartSound("weapons/ssg/inspect4", CHAN_AUTO);
		SG1S DCBA 1;
	Ready3:
		TNT1 A 0 {
			A_SetInventory("PB_LockScreenTilt",0);
			PB_HandleCrosshair(92);
			A_SetRoll(0);
			}
	RealReady:
		TNT1 A 0; // PB_SelectIfUpgrade("PB_QuadSG");
		SHT2 A 1 {
			PB_CoolDownBarrel(2, 0, 3);
			PB_CoolDownBarrel(-2, 0, 3);
			if (PressingFire() && CountInv("SSGAmmoCounter") > 0 ){
					return ResolveState("Fire");
			}
			return A_DoPBWeaponAction(WRF_ALLOWRELOAD,CheckUnloaded("PBSSGHasUnloaded"));
		}
		Loop;
	BarrelSmoke1:
		TNT1 A 1 {
			A_FireProjectile("GunBarrelSmoke", 0, 0, -0.8, 0, 0, 0);
			A_FireProjectile("GunBarrelSmoke", 0, 0, 0.8, 0, 0, 0);
			A_Takeinventory("SSGBarrelHeat",1);
		}
		Stop;

	WeaponSpecial:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "IdleBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "IdleFlameBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "IdleIceBarrel");
		TNT1 A 0 A_SetInventory("GoWeaponSpecialAbility",0);
		Goto Ready3;

	Fire:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "ThrowBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "ThrowFlameBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "ThrowIceBarrel");
		TNT1 A 0 {
			A_WeaponOffset(0,32);
			A_SetRoll(0);
			PB_HandleCrosshair(92);
			A_SetInventory("PB_LockScreenTilt",0);
		}
		TNT1 A 0 A_JumpIfInventory("SSGAmmoCounter", 2, 2);
		TNT1 A 0 A_StartSound("weapons/empty", CHAN_WEAPON);
		Goto AltFire2;
		TNT1 A 0 PB_FireBullets("PB_SSGCenterPellet",1,0,0,0,0);
		SHO9 A 1 BRIGHT {
			PB_IncrementHeat(10);
			PB_IncrementHeat(10, true);
			PB_FireBullets("PB_SSGDoublePellet",20,3,0,0,2);
			A_GunFlash("DoubleFlash");
			// Relative visual impulse only. Zero damage radius and no thrust.
			A_QuakeEx(-3, 0, 0, 6, 0, 1, "", QF_RELATIVE | QF_WAVE | QF_SCALEDOWN, 2, 0, 0);
			PB_GunSmoke(-2,0,0); PB_GunSmoke(2,0,0);
			// Both barrels share one attached player light.
			PB_MuzzleFlashEffects(-2,0,0,0xFFF3BE,false,false);
			PB_MuzzleFlashEffects(2,0,0,0xFFF3BE,false,true,220,3);
			A_StartSound("pb_ssg/double", CHAN_Weapon, CHANF_DEFAULT, 1.0);
			PB_DynamicTail("sniper", "dbshotgun");
			A_ZoomFactor(0.95);
			A_TakeInventory("SSGAmmoCounter", 2);
			A_Giveinventory("SSGBarrelHeat",120);
			A_AlertMonsters();
			}
		SHO9 B 1 BRIGHT {


			PB_GunSmoke(2,0,0); PB_GunSmoke(-2,0,0);
			PB_GunSmoke(0,2,0);
			PB_MuzzleFlashEffects(2,0,0,0xFF942E,false,false);
			PB_MuzzleFlashEffects(-2,0,0,0xFF942E,false,true,220,2);
			A_FireProjectile("ShotgunWad",random(-2,2),0,3,-4,FPF_NOAUTOAIM,random(-2,2));
			A_FireProjectile("ShotgunWad",random(-2,2),0,-3,-4,FPF_NOAUTOAIM,random(-2,2));
			}
		SHO8 C 1 {
			A_ZoomFactor(0.975);
			PB_WeaponRecoil(-2.20,+0.40);
			}
		SHO8 D 1 {
			A_ZoomFactor(1.0);
			PB_WeaponRecoil(-2.20,+0.40);
			}
		SHO8 EFGHIJJKLM 1;
		TNT1 A 0 A_JumpIfInventory("PB_Shell", 1, "Reload");
		Goto Ready3;

	DoubleFlash:
		SDFT A 1 BRIGHT;
		Stop;

	AltFire:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "PlaceBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "PlaceFlameBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "PlaceIceBarrel");
		TNT1 A 0 {
			A_WeaponOffset(0,32);
			A_SetRoll(0);
			PB_HandleCrosshair(92);
			A_SetInventory("PB_LockScreenTilt",0);
		}
		TNT1 A 0 A_JumpIfInventory("SSGAmmoCounter", 2, 1);
		Goto AltFire2;
		SHTA A 1 BRIGHT {
			A_GunFlash();
			PB_IncrementHeat(10);

			PB_FireBullets("PB_SSGPellet",10,3,0,0,2);

			PB_GunSmoke(-2,0,0); PB_MuzzleFlashEffects(-2,0,0);
			A_StartSound("pb_ssg/single", CHAN_Weapon, CHANF_DEFAULT, 1.0);
		  PB_DynamicTail("shotgun", "shotgun");
			A_TakeInventory("SSGAmmoCounter", 1);
			A_ZoomFactor(0.98);
			}
		SHTA B 1 BRIGHT {
			A_ZoomFactor(0.99);

			PB_GunSmoke(-2,0,0); PB_MuzzleFlashEffects(-2,0,0);
			A_FireProjectile("ShotgunWad",random(-2,2),0,3,-4,FPF_NOAUTOAIM,random(-2,2));
			PB_WeaponRecoil(-1.50,+1.0);
		}
		SHO8 C 1 {
			A_ZoomFactor(1.0);

			PB_GunSmoke(-2,0,0); PB_MuzzleFlashEffects(-2,0,0);
			PB_WeaponRecoil(-1.50,+1.0);
		}
		SHO8 LCM 1;
		SHT2 A 2;
		TNT1 A 0 PB_ReFire("AltFire2");
		Goto Ready3;

	AltFire2:
		TNT1 A 0 A_JumpIfInventory("SSGAmmoCounter", 1, 1);
		Goto Reload;
		SHTA C 1 BRIGHT {
			A_GunFlash();
			PB_IncrementHeat(10, true);

			PB_FireBullets("PB_SSGPellet",10,3,0,0,2);

			PB_GunSmoke(2,0,0); PB_MuzzleFlashEffects(2,0,0);
			A_StartSound("pb_ssg/single", CHAN_Weapon, CHANF_DEFAULT, 1.0);
		  PB_DynamicTail("shotgun", "shotgun");
			A_TakeInventory("SSGAmmoCounter", 1);
			A_ZoomFactor(0.98);
			}
		SHTA D 1 BRIGHT {
			A_ZoomFactor(0.99);

			PB_GunSmoke(2,0,0); PB_MuzzleFlashEffects(2,0,0);
			A_FireProjectile("ShotgunWad",random(-2,2),0,-4,-4,FPF_NOAUTOAIM,random(-2,2));
			PB_WeaponRecoil(-1.50,-1.0);
		}
		SHO8 C 1 {
			A_ZoomFactor(1.0);

			PB_GunSmoke(2,0,0); PB_MuzzleFlashEffects(2,0,0);
			PB_WeaponRecoil(-1.50,-1.0);
		}
		SHO8 LCM 1;
		Goto Reload;

	Reload:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "IdleBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "IdleFlameBarrel");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "IdleIceBarrel");
		TNT1 A 0 A_JumpIfInventory("SSGAmmoCounter", 2, "Ready3");
		TNT1 A 0 A_JumpIfInventory("PB_Shell", 1, 2);
		TNT1 A 0 A_SetInventory("SSGAlt", 0);
		Goto Ready3;
		TNT1 A 0 {
			A_SetInventory("PB_LockScreenTilt",1);
			A_SetCrosshair(-1);
			}
		TNT1 A 0 A_DoPBWeaponAction(WRF_NOFIRE);
		SG10 ABCDEFG 1 A_SetRoll(roll+0.5);
		TNT1 A 0 A_StartSound("weapons/ssg/open", CHAN_AUTO);
		TNT1 A 0 A_JumpIfInventory("SSGAmmoCounter", 1, 1);
		Goto FullReload;
	HalfReload:
		TNT1 A 0 PB_SpawnCasing("ShotgunCasing",15,3,30,-1,4,4);
		SG12 AB 1 A_SetRoll(roll-1.0);
		SG12 CDEFGHIJ 1;
		TNT1 A 0 A_StartSound("weapons/ssg/inspect2", CHAN_AUTO);
		SG12 KL 1 A_SetRoll(roll+2.0);
		SG12 MNO 1 A_SetRoll(roll-1.0);
		TNT1 A 0 A_StartSound("weapons/ssg/inspect3", CHAN_AUTO);
		SG10 WXY 1 A_SetRoll(roll-1.0);
		SG10 Z 1;
		Goto InsertBullets;
	FullReload:
		TNT1 A 0 A_JumpIfInventory("PBSSGHasUnloaded",1,3);
		TNT1 A 0 PB_SpawnCasing("ShotgunCasing",15,3,30,-1,4,4);
		TNT1 A 0 PB_SpawnCasing("ShotgunCasing",14,3,30,-1,5,4);
		SG10 HI 1 A_SetRoll(roll-1.0);
		SG10 JKLMNOPQ 1;
		TNT1 A 0 A_StartSound("weapons/ssg/inspect2", CHAN_AUTO);
		SG10 RS 1 A_SetRoll(roll+2.0);
		SG10 TUV 1 A_SetRoll(roll-1.0);
		TNT1 A 0 A_StartSound("weapons/ssg/inspect3", CHAN_AUTO);
		SG10 WXY 1 A_SetRoll(roll-1.0);
		SG10 Z 1;
		Goto InsertBullets;

	InsertBullets:
		TNT1 A 0 A_JumpIfInventory("SSGAmmoCounter",2,"FinishReload");
		TNT1 A 0 A_JumpIfInventory("PB_Shell",1,1);
		Goto FinishReloadOneShell;
		TNT1 A 0 {
			A_Giveinventory("SSGAmmoCounter",1);
			A_Takeinventory("PB_Shell",1);
			}
		Loop;
	FinishReload:
		TNT1 A 0 A_SetInventory("PBSSGHasUnloaded",0);
		SG11 ABCDEFGHIJKLMNOPQRST 1;
		SHT2 A 1 PB_ReFire;
		Goto Ready3;
	FinishReloadOneShell:
		TNT1 A 0 A_SetInventory("PBSSGHasUnloaded",0);
		SG11 ABC 1;
		SG12 YZ 1;
		SG11 FGHIJKLMNOPQRST 1;
		SHT2 A 1 PB_ReFire;
		Goto Ready3;

	Unload:
		TNT1 A 0 A_SetInventory("Unloading",0);
		TNT1 A 0 A_JumpIfInventory("PBSSGHasUnloaded", 1, "Ready3");
		TNT1 A 0 A_JumpIfInventory("SSGAmmoCounter",1,1);
		Goto Ready3;
		SG10 A 1;
		SG10 B 1;
		SG10 C 1;
		SG10 DEF 1;
		TNT1 A 0 A_StartSound("weapons/ssg/open", 0);
		SG10 Y 1;
		SG10 X 1;
		SG10 W 1;
		SG10 V 1;
		TNT1 A 0 A_StartSound("weapons/ssg/inspect2", 0);
		TNT1 A 0 A_JumpIfInventory("SSGAmmoCounter",2,2);
		SG10 USRQPONMLK 1;
		SG10 J 5;
		SG10 I 1;
		TNT1 A 0 A_StartSound("weapons/ssg/inspect3", 0);
		SG10 HGFEA 1;
	RemoveBullets:
		TNT1 A 0 A_JumpIfInventory("SSGAmmoCounter",1,1);
		Goto FinishUnload;
		TNT1 A 0 {
			A_Takeinventory("SSGAmmoCounter",1);
			A_Giveinventory("PB_Shell",1);
		}
		Goto RemoveBullets;
	FInishUnload:
		TNT1 A 0 A_SetInventory("Unloading",0);
		TNT1 A 0 A_SetInventory("PBSSGHasUnloaded",1);
		Goto Ready3;

	FlashPunching:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "FlashBarrelPunching");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "FlashBarrelPunching");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "FlashBarrelPunching");
		SG21 ABCDEFGGGFEDCBA 1;
		Stop;
	FlashKicking:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "FlashBarrelKicking");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "FlashBarrelKicking");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "FlashBarrelKicking");
		SG20 ABCDEFGGGFEDCBA 1;
		Goto Ready3;
	FlashAirKicking:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "FlashBarrelAirKicking");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "FlashBarrelAirKicking");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "FlashBarrelAirKicking");
		SG20 ABCDEFGGGFEDCBA 1;
		SHT2 AAA 1;
		Goto Ready3;
	FlashSlideKicking:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "FlashBarrelSlideKicking");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "FlashBarrelSlideKicking");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "FlashBarrelSlideKicking");
		SG20 ABCDEFGGGGGGGGGGGGGFEDCBA 1;
		Goto Ready3;
	FlashSlideKickingStop:
		TNT1 A 0 A_JumpIfInventory ("GrabbedBarrel", 1, "FlashBarrelSlideKickingStop");
		TNT1 A 0 A_JumpIfInventory ("GrabbedFlameBarrel", 1, "FlashBarrelSlideKickingStop");
		TNT1 A 0 A_JumpIfInventory ("GrabbedIceBarrel", 1, "FlashBarrelSlideKickingStop");
		SG20 FEDCA 1;
		SHT2 AAA 1;
		Goto Ready3;
	}
}



