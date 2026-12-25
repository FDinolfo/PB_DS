Class PB_M1Plasma : PB_WeaponBase
{
	default
	{
		//$Category Project Brutality - Weapons
		//$Sprite PLASA0
		weapon.slotnumber 7;							
		weapon.ammotype1 "PB_Cell";	
		Weapon.AmmoGive1 60;		
		Weapon.AmmoUse1 1;
		Inventory.MaxAmount 1;
		PB_WeaponBase.UnloaderToken "";
		PB_WeaponBase.respectItem "RespectPlasmaGun";	
		inventory.pickupmessage "UAC-M1 Plasma Rifle (Slot 7)";
		Inventory.PickupSound "7LSPICK";
		Inventory.AltHUDIcon "PLASA0";
		Tag "UAC-M1 Plasma Rifle";
		Scale 0.51;
		FloatBobStrength 0.5;
		PB_WeaponBase.OffsetRecoilX 2.5;
		PB_WeaponBase.OffsetRecoilY 2.0;
		+WEAPON.NOAUTOAIM
	}
	
	const SeekCost = 2;

	override bool TryPickup(in out Actor toucher)
	{
		// The normal weapon pickup supplies AmmoGive1 for duplicates.
		if (toucher && toucher.FindInventory(GetClass()) &&
			toucher.CountInv(AmmoType1) >= toucher.GetAmmoCapacity(AmmoType1))
			return false;
		return Super.TryPickup(toucher);
	}

	override bool CheckAmmo(int fireMode, bool autoSwitch, bool requireAmmo, int ammoCount)
	{
		// Carried barrels are placed and thrown through the fire states, which must stay reachable without cells.
		if (Owner && (Owner.CountInv("GrabbedBarrel") || Owner.CountInv("GrabbedFlameBarrel") || Owner.CountInv("GrabbedIceBarrel")))
			return true;
		// Both modes use Ammo1. Don't switch away with one cell left.
		if (fireMode == Weapon.AltFire)
			return Ammo1 && Ammo1.Amount >= SeekCost;
		return Super.CheckAmmo(fireMode, autoSwitch, requireAmmo, ammoCount);
	}

	override bool DepleteAmmo(bool altFire, bool checkEnough, int ammouse, bool forceammouse)
	{
		// FireBolt takes its own cells. Shared barrel throws and executions must not cost any.
		return true;
	}

	states
	{
		Spawn:
			VLAS A 0 NoDelay;
			PLAS A 10 A_PbvpFramework("VLAS");
			"####" "#" 0 A_PbvpInterpolate();
			loop;
		
		WeaponRespect:
			TNT1 A 0 {
				A_SetCrosshair(-1);
				A_SetInventory("RespectPlasmaGun",1);
				A_Setinventory("PB_LockScreenTilt",1);
				A_StartSound("Ironsights", 22,CHANF_OVERLAP);
			}
			P0R0 ABCDEFGHIJKLMNOPQRSTUVWXYZ 1 A_DoPBWeaponAction();
			P0R1 ABCDEFGHIJKLMNOPQ 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("weapons/plasma/fancybutton", 20,CHANF_OVERLAP);
			P0R1 RSTUVWXYZ 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("weapons/plasma/cellin", 22,CHANF_OVERLAP);
			P0R2 ABCDEFGHIJKLMNOPQRSTUVWXYZ 1 A_DoPBWeaponAction();
			P0R3 ABCDEFGH 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("weapons/carbine/fancybutton", 32,CHANF_OVERLAP);
			P0R3 JKLLLL 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("Ironsights", 22,CHANF_OVERLAP);
			P0R3 MNOPQRSTUVWXYZ 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("weapons/plasma/startup", 16,CHANF_OVERLAP);
			P0R4 A 1{ 
				A_FireProjectile("SmokeSpawner",0,0,15,5);
				A_FireProjectile("PlasmaFlareSpawner",0,0,15,5);
				A_FireProjectile("BlueFlareSpawn",0,0,14,5);
				A_FireProjectile("BluePlasmaParticle",random(340,350),0,6,0,0,-random(7,18));
				A_SetRoll(roll-0.4, SPF_INTERPOLATE);		
				return A_DoPBWeaponAction();
				}
			P0R4 B 1{ 
				A_FireProjectile("SmokeSpawner",0,0,15,5);
				A_FireProjectile("PlasmaFlareSpawner",0,0,14,4);
				A_FireProjectile("BlueFlareSpawn",0,0,14,5);
				A_FireProjectile("BluePlasmaParticle",random(340,350),0,6,0,0,-random(7,18) );
				A_SetRoll(roll-0.4, SPF_INTERPOLATE);
				return A_DoPBWeaponAction();
				}
			P0R4 C 1{ 
				A_FireProjectile("SmokeSpawner",0,0,15,4);
				A_FireProjectile("PlasmaFlareSpawner",0,0,15,4);
				A_FireProjectile("BlueFlareSpawn",0,0,15,5);
				A_FireProjectile("BluePlasmaParticle",random(340,350),0,6,0,0,-random(7,18) );
				A_SetRoll(roll-0.4, SPF_INTERPOLATE);
				return A_DoPBWeaponAction();
				}
			P0R4 D 1{ 
				A_FireProjectile("SmokeSpawner",0,0,15,4);
				A_FireProjectile("PlasmaFlareSpawner",0,0,15,4);
				A_FireProjectile("BlueFlareSpawn",0,0,15,5);
				A_FireProjectile("BluePlasmaParticle",random(340,350),0,6,0,0,-random(7,18) );
				A_SetRoll(roll+0.4, SPF_INTERPOLATE);
				return A_DoPBWeaponAction();
				}
			P0R4 E 1{ 
				A_FireProjectile("SmokeSpawner",0,0,15,4);
				A_FireProjectile("PlasmaFlareSpawner",0,0,15,4);
				A_FireProjectile("BlueFlareSpawn",0,0,15,5);
				A_FireProjectile("BluePlasmaParticle",random(340,350),0,6,0,0,-random(7,18) );
				A_SetRoll(roll+0.4, SPF_INTERPOLATE);
				return A_DoPBWeaponAction();
				}
			P0R4 F 1{ 
				A_FireProjectile("SmokeSpawner",0,0,16,4);
				A_FireProjectile("PlasmaFlareSpawner",0,0,16,4);
				A_FireProjectile("BlueFlareSpawn",0,0,16,5);
				A_FireProjectile("BluePlasmaParticle",random(340,350),0,6,0,0,-random(7,18) );
				A_SetRoll(roll+0.4, SPF_INTERPOLATE);
				return A_DoPBWeaponAction();
				}
			P0R4 GHI 1 { 
				A_FireProjectile("SmokeSpawner",0,0,16,4);
				A_FireProjectile("BluePlasmaParticle",random(340,350),0,6,0,0,-random(7,18) );
				return A_DoPBWeaponAction();
				}
			P0R4 JKLMNOPQRST 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("PLREADY", 62,CHANF_OVERLAP);
			P0R4 UVWXYZ 1 A_DoPBWeaponAction();
			P0R5 ABCDEF 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("PLSDRAW", 42,CHANF_OVERLAP);
			Goto Ready3;
		
		
		Select:
			TNT1 A 0 PB_WeaponRaise("PLSDRAW");
			TNT1 A 0 PB_WeapTokenSwitch("PlasmaGunSelected");
			TNT1 A 0 A_Setinventory("HasPlasmaWeapon",1);
			TNT1 A 0 PB_RespectIfNeeded();
		SelectContinue:
			TNT1 A 0;
		SelectAnimation:
			PLSD ABCD 1;
			goto ready;
			
		
		Deselect:
			TNT1 A 0 PB_jumpIfHasBarrel("PlaceBarrel","PlaceFlameBarrel","PlaceIceBarrel");
			TNT1 A 0 A_ClearOverlays(10,65);
			TNT1 A 0 A_Setinventory("Unloading",0);
			TNT1 A 0 A_Setinventory("HasPlasmaWeapon",0);
			TNT1 A 0 A_SetInventory("PlasmaGunSelected",0);
			TNT1 A 0 A_Zoomfactor(1.0);
			TNT1 A 0 A_StopSound(6);
			TNT1 A 0 A_startsound("PLSOFF", 4);
			PLSD DCBA 1;
			TNT1 A 0 A_lower(120);
			wait;
		
		Ready:
		Ready3:
			TNT1 A 0 {
				A_Setinventory("PB_LockScreenTilt",0);
				PB_HandleCrosshair(76);
				}
			TNT1 A 0 A_startsound("PLSIDLE",6,CHANF_LOOPING);
		ReadyToFire:
			4LSG B 0 A_DoPBWeaponAction();
			4LSG BCDEFGHI 2 A_DoPBWeaponAction();
			Loop;
		
		////////////////////////////////////////////////////////////////////////
		// Main Attacks states
		////////////////////////////////////////////////////////////////////////
		
		// Consume PB's shared special request so it cannot block the ready loop.
		WeaponSpecial:
			TNT1 A 0 PB_jumpIfHasBarrel("IdleBarrel","IdleFlameBarrel","IdleIceBarrel");
			TNT1 A 0 A_TakeInventory("GoWeaponSpecialAbility", 1);
			Goto Ready3;

		FireRecoil:
			/*
			TNT1 A 1 {
				A_OverlayPivotAlign(PSP_WEAPON,PSPA_CENTER,PSPA_TOP);
				A_OverlayScale(PSP_WEAPON,1.20,1.0,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			TNT1 A 1 {
				A_OverlayPivotAlign(PSP_WEAPON,PSPA_CENTER,PSPA_TOP);
				A_OverlayScale(PSP_WEAPON,1.15,1.15,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			TNT1 A 1 {
				A_OverlayPivotAlign(PSP_WEAPON,PSPA_CENTER,PSPA_TOP);
				A_OverlayScale(PSP_WEAPON,1.10,1.10,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			*/
			TNT1 A 1 {
				A_OverlayPivotAlign(PSP_WEAPON,PSPA_CENTER,PSPA_TOP);
				A_OverlayScale(PSP_WEAPON,1.05,1.05,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			TNT1 A 1 {
				A_OverlayScale(PSP_WEAPON,1.00,1.00,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			stop;
		
		MuzzleFlashCenter:
			PLSF D 1 BRIGHT A_SetWeaponFrame(3 + random(0, 2));
			PLSF G 1 BRIGHT A_SetWeaponFrame(6 + random(0, 2));
			stop;
		
		AltFire:
			TNT1 A 0 PB_jumpIfHasBarrel("PlaceBarrel","PlaceFlameBarrel","PlaceIceBarrel");
			Goto FireBolt;
		DischargeN:
			M1DI A 1 Bright;
			Stop;
		DischargeH:
			M1DI B 1 Bright;
			Stop;

		Fire:
			TNT1 A 0 PB_jumpIfHasBarrel("ThrowBarrel","ThrowFlameBarrel","ThrowIceBarrel");
		FireBolt:
			TNT1 A 0 A_JumpIf(CountInv("PB_Cell") < (invoker.bAltFire ? SeekCost : 1), "Ready3");
			TNT1 A 0 {
				A_WeaponOffset(0,32);
				A_SetRoll(0);
				PB_HandleCrosshair(76);
				A_Setinventory("PB_LockScreenTilt",0);
			}
			PLSF A 1 BRIGHT {	
				A_Overlay(-5,"FireRecoil");
				PB_FireOffset();
				A_AlertMonsters();
				A_StartSound("PLSM9", CHAN_WEAPON, CHANF_OVERLAP);
				int cost = invoker.bAltFire ? SeekCost : 1;
				Actor missile, spawned;
				[missile, spawned] = A_FireProjectile(invoker.bAltFire ? "M1_SeekingPlasmaBall" : "Plasma_Ball", 0, false);
				if (missile || spawned)
				{
					if (invoker.bAltFire) A_Overlay(60, "DischargeH");
					else A_Overlay(60, "DischargeN");
				}
				PB_GunSmoke(0,0,0);
                PB_MuzzleFlashEffects(0, 0, 0, "1265ff");
				A_TakeInventory("PB_Cell", cost);
				A_ZoomFactor(.98);
				A_GunFlash();
				PB_WeaponRecoil(-0.24,+0.06);
				A_Overlay(-3,"MuzzleFlashCenter");
				}
			PLSF B 1 bright {
				A_ZoomFactor(.99);
				PB_FireOffset();
				PB_WeaponRecoil(-0.24,+0.06);
				}
			PLSF C 1 { 
				A_ZoomFactor(1.0);
				PB_FireOffset();
				PB_WeaponRecoil(-0.24,+0.06);
				}
			TNT1 A 0 A_ReFire();
			TNT1 A 0 A_JumpIf(pb_nocooldown, "Ready3");
			TNT1 A 0 A_StartSound("weapons/plasma/startup", 15,CHANF_OVERLAP);
			TNT1 A 0 A_Setinventory("PB_LockScreenTilt",1);
			TNT1 A 0 A_StartSound("PLSCOOL",CHAN_VOICE);
			PLSG BCDEEEEEEEEEEE 1 A_FireProjectile("SmokeSpawner",0,0,0,5);
			PLSG DCB 1 A_SetRoll(roll-0.5);
			TNT1 A 0 A_Setinventory("PB_LockScreenTilt",0);
			Goto Ready3;
		
		/* Retired charged heat wave. Its actors remain available to other callers.
		AltFireRecoil:
			TNT1 A 1 {
				A_OverlayPivotAlign(PSP_WEAPON,PSPA_CENTER,PSPA_TOP);
				A_OverlayScale(PSP_WEAPON,1.30,1.0,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			TNT1 A 1 {
				A_OverlayScale(PSP_WEAPON,1.225,1.0,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			TNT1 A 1 {
				A_OverlayScale(PSP_WEAPON,1.15,1.0,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			TNT1 A 1 {
				A_OverlayScale(PSP_WEAPON,1.075,1.0,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			TNT1 A 0 {
				A_OverlayScale(PSP_WEAPON,1.00,1.0,WOF_INTERPOLATE);
				A_OverlayOffset(PSP_WEAPON,0,32);
			}
			stop;
		AltFire:
			TNT1 A 0 PB_jumpIfHasBarrel("PlaceBarrel","PlaceFlameBarrel","PlaceIceBarrel");
			PLHE A 1 A_ClearOverlays(60, 65);
			TNT1 A 0 {
				A_WeaponOffset(0,32);
				A_SetRoll(0);
				PB_HandleCrosshair(76);
				A_Setinventory("PB_LockScreenTilt",0);
			}
			TNT1 A 0 PB_jumpIfNoAmmo("Reload",20);
			TNT1 A 0 {
				A_StopSound(6);
				A_AlertMonsters();
				A_StartSound("ULTCHAR", CHAN_AUTO, CHANF_OVERLAP);
			}
			
			PLHE ABCD 1;
			PLHE E 1 BRIGHT {
				A_FireProjectile("RailGunTrailSpark_Fast", random(-2,2), 0, random(-2,2), -15, 0, random(-2,2));
				A_StartSound("PLSC_1",CHAN_AUTO, CHANF_OVERLAP);
			}
			//TNT1 A 0 A_Takeinventory("PlasmaAmmo",5);
			TNT1 A 0 A_Overlay(60, "AmmoCounter");
			PLHE F 2 BRIGHT {
				A_FireProjectile("RailGunTrailSpark_Fast", random(-2,2), 0, random(-2,2), -15, 0, random(-2,2));
				A_StartSound("PLSC_2",CHAN_AUTO, CHANF_OVERLAP);
			}
			//TNT1 A 0 A_Takeinventory("PlasmaAmmo",5);
			PLHE G 3 BRIGHT {
				A_FireProjectile("RailGunTrailSpark_Fast", random(-2,2), 0, random(-2,2), -15, 0, random(-2,2));
				A_StartSound("PLSC_3",CHAN_AUTO, CHANF_OVERLAP);
			}
			//TNT1 A 0 A_Takeinventory("PlasmaAmmo",5);
			PLHE H 3 BRIGHT {
				A_FireProjectile("RailGunTrailSpark_Fast", random(-2,2), 0, random(-2,2), -15, 0, random(-2,2));
				A_StartSound("PLSC_4",CHAN_AUTO, CHANF_OVERLAP);
			}
			//TNT1 A 0 A_Takeinventory("PlasmaAmmo",5);
			PLHE IJK 1 BRIGHT A_FireProjectile("RailGunTrailSpark_Fast", random(-2,2), 0, random(-2,2), -15, 0, random(-2,2));
			TNT1 A 0 A_ClearOverlays(60, 65);
			PLSA ABCD 1 BRIGHT {
				A_FireProjectile("BlueFlareSpawn",0,0,0,0);
				A_FireProjectile("RailGunTrailSpark_Fast", random(-2,2), 0, random(-2,2), -15, 0, random(-2,2));
				if(JustPressed(BT_RELOAD))
					return resolvestate("DeCharge");
				return resolvestate(null);
				}
		AltHold:
			TNT1 A 0 A_StartSound("PLSFULL",1,CHANF_LOOPING);
			PLSA ABCD 1 BRIGHT {
				if(JustReleased(BT_ALTATTACK)){return resolvestate("AltBlast");}
				A_SpawnItem("PlasmaGauntlet", 0, 1, 0, 0);
				A_SpawnItem("PlasmaGauntlet", 0, 1, 0, 0);
				A_FireProjectile("ShakeYourAssMinor", 0, 0, 0, 0);
				A_FireProjectile("BlueFlareSpawn",0,0,0,0);
				PB_FireOffset();
				A_FireProjectile("RailGunTrailSpark_Fast", random(-2,2), 0, random(-5,5), -15, 0, random(-2,2));
				if(JustPressed(BT_RELOAD))
					return resolvestate("DeCharge");
				return resolvestate(null);
				}
		AltBlast:
			TNT1 A 0 A_ReFire();
			PLSG I 1 BRIGHT {
				A_Overlay(-5,"AltFireRecoil");
				A_StopSound(CHAN_6);
				A_StartSound("PLSULT", CHAN_WEAPON);
				A_SetBlend("Blue", 0.6, 12);
				EventHandler.SendInterfaceEvent(PlayerNumber(), "PB_HUDInterference", 20);
				A_ZoomFactor(0.85);
				A_FireProjectile("M1_HeatWave", 0, 0, 0, 0);
				A_SpawnItemEx("HeatBlastEffect3",0,0,16,0,0,0,0,SXF_NOCHECKPOSITION,0);
				
				A_FireProjectile("GunFireSmokeBig", 0, 0, 0, 0, 0, 0);
				A_FireProjectile("GunFireSmokeBig", 0, 0, 0, 0, 0, 0);
				A_FireProjectile("GunFireSmokeBig", 0, 0, 0, 0, 0, 0);
				A_FireProjectile("GunFireSmokeBig", 0, 0, 0, 0, 0, 0);
			}
			TNT1 AAAAAAAAAAAAAAAAAAAAAAAAAAAA 0 A_FireProjectile("RailGunTrailSpark_Fast", random(-32,32), 0, random(-35,35), 0, 0, random(-12,12));
			TNT1 A 0 A_GunFlash();
		CoolAfterAltFire:
			TNT1 A 0 PB_WeaponRecoilBasic(-1.15); //A_SetPitch(Pitch - 1.15)
			TNT1 A 0 A_Takeinventory("PlasmaAmmo",20);
			PLSG J 1 {
				A_ZoomFactor(0.90);
				PB_WeaponRecoil(-2.4,-1.6);
				}
			PLSG K 1 {
				A_ZoomFactor(0.95);
				PB_WeaponRecoil(-2.4,-1.6);
				}
			PLSG L 1 {
				A_ZoomFactor(0.975);
				PB_WeaponRecoil(-2.4,-1.6);
				}
			PLSG K 1 A_ZoomFactor(0.99);
			PLSG J 1 A_ZoomFactor(1.0);
			PLSU BCDE 1;
			TNT1 A 0 A_StartSound("PLSCOOL",CHAN_VOICE);
			PLSU FFFFFFFFF 2 A_FireProjectile("SmokeSpawner",0,0,0,5);
			PLSG DCB 1;
			TNT1 A 0 PB_jumpIfNoAmmo("Reload",1);
			TNT1 A 0 A_StartSound("BEPBEP");
			Goto Ready3;
		
		DeCharge:
			TNT1 A 0 {
				A_StopSound(1);
				A_StartSound("PLSDEARG",1);
				A_ZoomFactor(1.0);
				}
			PLSA A 1 BRIGHT A_FireProjectile("BlueFlareSpawn",0,0,0,0);
			PLSA B 1 BRIGHT A_FireProjectile("BlueFlareSpawn",0,0,0,0);
			PLSA C 1 BRIGHT A_FireProjectile("BlueFlareSpawn",0,0,0,0);
			PLSA D 1 BRIGHT A_FireProjectile("BlueFlareSpawn",0,0,0,0);
			PLSA C 1 BRIGHT A_FireProjectile("BlueFlareSpawn",0,0,0,0);
			PLHE I 2 BRIGHT;
			PLHE H 1 BRIGHT;
			PLHE G 2 BRIGHT;
			PLHE F 1 BRIGHT;
			PLHE E 2 BRIGHT;
			PLHE D 1 BRIGHT;
			PLHE C 2 BRIGHT;
			PLHE B 1 BRIGHT;
			PLHE A 2 BRIGHT;
			TNT1 A 0 A_StartSound("BEPBEP", 5);
			TNT1 A 0 A_ClearReFire();
			Goto Ready3;
		
		*/
		Flash:
			TNT1 A 4;
			Goto LightDone;
		
		////////////////////////////////////////////////////////////////////////
		//	kick flashes
		////////////////////////////////////////////////////////////////////////
		FlashKicking:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelKicking","FlashBarrelKicking","FlashBarrelKicking");
			TNT1 A 0 A_ClearOverlays(10,65);
			PLSG WXYZ 1;
			P1R2 CDEEDC 1;
			PLSG ZYXW 1;
			PLSG AA 1 ;
			Goto Ready3;
		FlashAirKicking:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelAirKicking","FlashBarrelAirKicking","FlashBarrelAirKicking");
			TNT1 A 0 A_ClearOverlays(10,65);
			PLSG WXYZ 1;
			P1R2 BCDEEDCB 1;
			PLSG ZYXW 1;
			PLSG AA 1 ;
			Goto Ready3;
		FlashSlideKicking:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelSlideKicking","FlashBarrelSlideKicking","FlashBarrelSlideKicking");
			TNT1 A 0 A_ClearOverlays(10,65);
			PLSG WXYZ 1;
			P1R2 ABCDEFGHHHIJKLMNEDCB 1;
			PLSG ZYXW 1;
			Goto Ready3;
		FlashSlideKickingStop:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelSlideKickingStop","FlashBarrelSlideKickingStop","FlashBarrelSlideKicking");
			TNT1 A 0 A_ClearOverlays(10,65);
			P1R2 DCB 1;
			PLSG ZYXW 1; 
			Goto Ready3;
		FlashPunching:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelPunching","FlashBarrelPunching","FlashBarrelPunching");
			TNT1 A 0 A_ClearOverlays(10,65);
			TNT1 A 0 A_ClearReFire();
			PLSG WXYZ 1;
			P1R2 CDEEDC 1;
			PLSG ZYXW 1;
			PLSG AA 1;
			Stop;
	}
	
}

// Legacy magazine and dual-wield inventory names remain for compatibility.
Class PlasmaAmmo : PB_WeaponAmmo
{
	default
	{
		Inventory.Amount 0;
		Inventory.MaxAmount 60;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 60;
		+INVENTORY.IGNORESKILL;
		Inventory.Icon "PLASA0";
	}
}

Class LeftPlasmaAmmo : PB_WeaponAmmo
{
	default
	{
		Inventory.Amount 0;
		Inventory.MaxAmount 60;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 60;
		+INVENTORY.IGNORESKILL;
		Inventory.Icon "PLASA0";
	}
}

Class HasPlasmaWeapon: Inventory
{
	default
	{
		inventory.maxamount 1;
	}
}

Class RespectPlasmaGun : Inventory
{
	default
	{
		inventory.maxamount 1;
	}
}

Class DualWieldingPlasma : Inventory
{
	default
	{
		inventory.maxamount 1;
	}
}
Class PlasmaRifleHasUnloaded : Inventory
{
	default
	{
		inventory.maxamount 1;
	}
}

//
//attacks ig
//

Class PlasmaGauntlet : Actor
{
	default
	{
		Projectile;
		Height 12;
		Radius 40;
		Speed 6;
		DamageFunction random(1,2);
		//Damage(random(1,2));
		DamageType "Plasma";
		+NOEXTREMEDEATH;
		-EXTREMEDEATH;
		Obituary "%o became an electrical conductor for %k";
	}
	States
	{
		Spawn:
			TNT1 A 1;
			Stop;
	}
}

Class Plasma_Ball : PB_ProjectileAlt Replaces PlasmaBall
{
	default
	{
		Radius 10;
		Height 2;
		Speed 60;
		Damage 8;
		DamageType "Plasma";
		Decal "SmallerScorch";
		Projectile;
		Gravity 0;
		+RANDOMIZE;
		+NOGRAVITY
		//+SHOOTABLE;
		//-NOBLOCKMAP;
		+NOBLOCKMAP;
		+NOBLOOD;
		+NORADIUSDMG;
		+THRUSPECIES;
		+MTHRUSPECIES;
		//Species "Marines";
		//damagefactor "Blood", 0.0; damagefactor "BlueBlood", 0.0; damagefactor "GreenBlood", 0.0; damagefactor "Taunt", 0.0; damagefactor "KillMe", 0.0; damagefactor "Shrapnel", 0.0;
		//Health 5;
		
		renderstyle "Add";
		Scale 0.19;
		DeathSound "weapons/plasmax";
		//SeeSound "PLSM9";
		SeeSound "None";
		Obituary "$OB_MPPLASMARIFLE";
	}
	States
	{
		Spawn:
			DB19 ABC 1 BRIGHT Light("PLASMABALLSMALL");
			Loop;

		Xdeath:
			TNT1 A 0 A_SpawnItem("Plasma_Puff", 0);
			TNT1 A 0 A_SpawnProjectile("BluePlasmaFire", 0, 0, random(0, 360), 2, random(0, 360));
			TNT1 AAAA 0 A_SpawnProjectile("RailGunTrailSpark", 0, 0, random(0, 360), 2, random(0, 360));
			TNT1 A 1 A_Explode(8,50,0);
			TNT1 A 4;
			TNT2 AAA 9 SpawnPlasmaSmoke();//A_SpawnProjectile("PlasmaSmoke", 1, 0, random(0, 360), 2, -random(0, 160));
			Stop;

		Death:
			TNT1 A 0 A_SpawnItem("Plasma_Puff", 0);
			TNT1 B 1; //A_Explode(6,50,1)
			TNT1 A 0 A_SpawnItemEx("DetectFloorCraterSmall",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
			TNT1 A 0 A_SpawnItemEx("DetectCeilCraterSmall",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
			TNT1 A 0 A_SpawnProjectile("BluePlasmaFire", 0, 0, random(0, 360), 2, random(0, 360));
			TNT1 AAA 0 A_SpawnProjectile("BluePlasmaParticle", 0, 0, random(0, 360), 2, random(0, 360));
			TNT1 B 4;
			TNT2 AAAAAA 9 SpawnPlasmaSmoke();//A_SpawnProjectile("PlasmaSmoke", 1, 0, random(0, 360), 2, -random(0, 160));
			Stop;
	}
	
	void SpawnPlasmaSmoke()
	{
		FSpawnParticleParams Plsmk;
		Plsmk.Texture = TexMan.CheckForTexture("X103"..String.Format("%c", 97 + random(0, 25)).."0");
		Plsmk.Style = STYLE_TRANSLUCENT;
		Plsmk.Color1 = "404040";
		vector3 vls =(frandom(-0.3,0.3),frandom(-0.3,0.3),frandom(0.2,0.4));
		if(pos.z >= ceilingz - 2)
			vls.z *= -1;
		Plsmk.vel = vls;
		//Plsmk.accel = -(vls * 0.02);
		Plsmk.Flags = SPF_ROLL;
		Plsmk.StartRoll = random(0,360);
		Plsmk.RollVel = random(-4,4);
		Plsmk.StartAlpha = 1.0;
		Plsmk.FadeStep = 0.080;
		Plsmk.Size = random(50,74);
		Plsmk.SizeStep = random(2,4);
		Plsmk.Lifetime = 12; 
		Plsmk.Pos = pos;
		Level.SpawnParticle(Plsmk);
	}
}

// Acquire once after launch, when the shooter and firing velocity are available.
// Keep guidance separate from the inherited missile hit and tracer bookkeeping.
class M1_SeekingPlasmaBall : Plasma_Ball
{
	default
	{
		Damage 12;
		PB_Projectile.BaseDamage 7.5;
	}

	const SeekRange = 1536;
	const HalfCone = 15.0;
	const TurnPerTic = 1.5;
	const TurnBudget = 18.0;

	private Actor lockTarget;
	private bool searched;
	private double turned;

	private bool Eligible(Actor other)
	{
		return other && other != target && target && other.health > 0 &&
			other.bShootable && !other.bNonShootable && !other.bDormant &&
			!other.bNeverTarget && !target.IsFriend(other) &&
			(other.player ? (deathmatch && !target.IsTeammate(other)) : (other.bIsMonster && !other.bFriendly)) &&
			CanSeek(other) && CheckSight(other);
	}

	private Vector3 AimDelta(Actor other)
	{
		return LevelLocals.Vec3Diff(pos, other.pos + (0, 0, other.height * 0.5));
	}

	private void Acquire(Vector3 forward)
	{
		searched = true;
		double best = cos(HalfCone);
		let it = BlockThingsIterator.Create(self, SeekRange);
		while (it.Next())
		{
			let other = it.thing;
			if (!other || !(other.bIsMonster || other.player)) continue;
			Vector3 delta = AimDelta(other);
			double dist = delta.length();
			if (dist <= 0 || dist > SeekRange) continue;
			double alignment = (forward dot delta) / dist;
			if (alignment >= best && Eligible(other))
			{
				best = alignment;
				lockTarget = other;
			}
		}
	}

	override void Tick()
	{
		if (bMissile && !IsFrozen() && vel.length() > 0 && turned < TurnBudget)
		{
			Vector3 forward = vel.unit();
			if (!searched) Acquire(forward);
			else if (lockTarget && !Eligible(lockTarget)) lockTarget = null;
			if (lockTarget)
			{
				Vector3 delta = AimDelta(lockTarget);
				if ((forward dot delta) <= 0)
					lockTarget = null;
				else
				{
					Vector3 desired = delta.unit();
					double error = acos(clamp(forward dot desired, -1.0, 1.0));
					// Rotate in the aim plane without changing the inherited bolt speed.
					double step = min(error, TurnPerTic, TurnBudget - turned);
					if (step > 0.001)
					{
						Vector3 side = (desired - forward * (forward dot desired)).unit();
						vel = (forward * cos(step) + side * sin(step)) * vel.length();
						angle = atan2(vel.y, vel.x);
						pitch = -asin(clamp(vel.z / vel.length(), -1.0, 1.0));
						turned += step;
					}
				}
			}
		}
		Super.Tick();
	}
}

Class M1_HeatWave : Actor
{
	default
	{
		Speed 25;
		Radius 12;
		Height 12;
		Damage 10;
		Decal "none";
		damagetype "Plasma";
		RenderStyle "Add";
		Alpha 0.4;
		Projectile;
		+RIPPER;
		-NOBOSSRIP;
		-CANNOTPUSH;
		-NODAMAGETHRUST;
		//+DontHurtSpecies;
		+RollSprite;
		+FORCEXYBILLBOARD;
		+SQUAREPIXELS;
		+NOGRAVITY;
		//Species "Marine";
		ReactionTime 7;
		Scale 0.3;
	}

	states
	{
		Spawn:
			TNT1 A 1 NoDelay A_RadiusThrust(5000, 150, 0, 100);
			Q05S BCDEF 1 BRIGHT Light("M1HeatWave") {
				A_Setroll(roll-0.5);
				A_SetScale(Scale.X+0.02, Scale.Y+0.02);
				A_Explode(60,180,0,0,150);
				A_SpawnItemEx("HeatBlastEffect2", 0, 0, 0, 0, 0, 0, 0, 128);
				A_SpawnItemEx("HeatBlastEffect2", 0, 0, 0, 0, 0, 0, 0, 128);
				A_SpawnProjectile("RailGunTrailSpark_Fast", 0, 0, random(0, 360), 2, random(0, 360));
				A_SpawnProjectile("RailGunTrailSpark_Fast", 0, 0, random(0, 360), 2, random(0, 360));
				A_SpawnProjectile("RailGunTrailSpark_Fast", 0, 0, random(0, 360), 2, random(0, 360));
				A_SpawnProjectile("RailGunTrailSpark_Fast", 0, 0, random(0, 360), 2, random(0, 360));
				A_SpawnProjectile("RailGunTrailSpark_Fast", 0, 0, random(0, 360), 2, random(0, 360));
			}
		Fly:
			TNT1 A 1 BRIGHT Light("M1HeatWave") {
				A_Setroll(roll-0.5);
				A_SetScale(Scale.X+0.02, Scale.Y+0.02);
				A_CountDown();
				A_Explode(60,180,0,0,150);
				A_SpawnItemEx("HeatBlastEffect1", 0, 0, 0, 0, 0, 0, 0, 128);
				A_SpawnItemEx("HeatBlastEffect2", 0, 0, 0, 0, 0, 0, 0, 128);
				A_SpawnProjectile("RailGunTrailSpark_Fast", 0, 0, random(0, 360), 2, random(0, 360));
				A_SpawnProjectile("RailGunTrailSpark_Fast", 0, 0, random(0, 360), 2, random(0, 360));
			}
			Loop;

	  
		Death:
			TNT1 A 1 BRIGHT Light("M1HeatWave") A_FadeOut(0.1);
			Loop;
	}
}

Class HeatBlastEffect1 : Actor
{ 
	default
	{
		 RenderStyle "add";
		 scale 0.03;
		 alpha 0.9;
		 +rollsprite;
		 +forcexybillboard;
		 +squarepixels;
		 +nointeraction;
		 Translation "0:255=%[0,0,0]:[0,0.6,1]";
	}
	states
	{
		Spawn:
			 X060 A 1 BRIGHT {
				A_FadeOut(0.04);
				A_SetRoll(roll-2);
				A_SetScale(self.Scale.X+0.08);
			 }
			 loop;
	}
}

Class HeatBlastEffect2 : HeatBlastEffect1
{ 
	default
	{
		Scale 0.01;
		Alpha 0.99;
	}
	
	states
	{
		Spawn:
			 X060 B 1 BRIGHT {
				A_FadeOut(0.04);
				A_SetRoll(roll-5);
				A_SetScale(self.Scale.X+0.04);
			 }
			 loop;
	}
}

Class HeatBlastEffect3 : HeatBlastEffect1
{ 
	default
	{
		XScale 0.025;
		YScale 0.03;
		alpha 0.99;
		+FLATSPRITE;
	}
	states
	{
		Spawn:
			 X060 A 1 BRIGHT {
				A_FadeOut(0.05);
				A_SetRoll(roll-2);
				A_SetScale(self.Scale.X+0.25,self.Scale.y+0.3);
			 }
			 loop;
	}
}

Class UltPlasma_Ball : Plasma_Ball
{
	states
	{
		Death:
			TNT1 A 0 A_SpawnItem("Plasma_Puff", 0);
			TNT1 B 1 A_Explode(4,50,0);
			TNT1 A 0 A_SpawnItemEx("DetectFloorCraterSmall",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
			TNT1 A 0 A_SpawnItemEx("DetectCeilCraterSmall",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
			TNT1 A 0 A_SpawnProjectile("BluePlasmaFire", 0, 0, random(0, 360), 2, random(0, 360));
			TNT1 AAA 0 A_SpawnProjectile("BluePlasmaParticle", 0, 0, random(0, 360), 2, random(0, 360));
			TNT1 B 4;
			TNT2 AAAAAA 9 A_SpawnProjectile("PlasmaSmoke", 1, 0, random(0, 360), 2, random(0, 160));
			Stop;
	}
}

//not sure if these are even used
Class PlasmaBall75 : Plasma_Ball
{
	default
	{
		SeeSound "PLSM9";
	}
}

Class PlasmaBall76: Plasma_Ball
{
	default
	{
		SeeSound "PLSULT";
	}
}
Class PlasmaBall65: Plasma_Ball
{
	default
	{
		SeeSound "PLSM4";
	}
}


Class EnemyPlasmaBall : PlasmaBall75
{
	default
	{
		DamageFunction random(10,15);
		//Damage(random(10,15));
		DamageType "Plasma";
		Speed 40;
		//Species "NotMarines";
		-THRUACTORS;
		-THRUSPECIES;
		-MTHRUSPECIES;
		+THRUGHOST;
	}
	States 
	{
		Spawn:
			DB19 ABC 2 BRIGHT Light("PLASMABALLSMALL");
			Loop;
	}
}


Class ZombiePlasma : EnemyPlasmaBall
{
	default
	{
		Radius 8;
		Height 2;
		DamageFunction random(5,7);
		//Damage(random(5,7));
		Scale 0.18;
	}
}


/*
Class PB_M1PlasmaPickup : PB_UpgradeItem
{
	default
	{
		Inventory.PickupSound "";
		Inventory.PickupMessage "UAC-M1 Plasma Rifle(Slot 7)";
		Inventory.MaxAmount 3;
		Tag "UAC-M1 Plasma Rifle";
		Scale 0.51;
		FloatBobStrength 0.5;
	}
	States
	{
	Spawn:
		VLAS A 0 NoDelay
		PLAS A 10 A_PbvpFramework("VLAS")
		"####" "#" 0 A_PbvpInterpolate()
		LOOP
// I'm sorry if this is a fucking hackjob, but it's the only way I can prevent
// the M1 Plasma pickup from happen if the ammo count is full.
	Pickup:
		TNT1 A 0 {
			if(CountInv("PB_Cell") == 300 && CountInv("PB_M1Plasma") >=3  ) {
				return state("FullAmmo");
				}
			else if(CountInv("PB_Cell") == 600 && CountInv("PB_M1Plasma") >=3  ) {
				return state("FullAmmo");
				}
			else if(CountInv("PB_Cell") == 800 && CountInv("PB_M1Plasma") >=3  ) {
				return state("FullAmmo");
				}
				return state("");
			}
		TNT1 A 0 {
			A_GiveInventory("PB_M1Plasma");
			if(GetCvar("nodoomguytalk") >= 1) {
				A_StartSound("7LSPICK",3,CHANF_NOPAUSE );
				}
			else {
				A_StartSound("PLSPICK",3,CHANF_NOPAUSE );
				}
		}
		Stop
	FullAmmo:
		TNT1 A 1
		TNT1 A 0
		Fail
	}
}
*/
