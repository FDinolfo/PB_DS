// Heavy DMR (slot 4), with its magazine, inventory tokens and pickups.
// Tokens shared with other weapons (Zoomed, Reloading, ...) are in zscript/Weapons/WeaponTokens.zsc.

class DMRAmmo : PB_WeaponAmmo
{
	Default
	{
		Inventory.Amount 0;
		Inventory.MaxAmount 31;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 30;
		Inventory.Icon "RIFLA0";
		+INVENTORY.IGNORESKILL
	}
}

class RespectDMR : Inventory { Default { Inventory.MaxAmount 1; } }
class UpgradeInspect : Inventory { Default { Inventory.MaxAmount 1; } }	// the pickup inspection has been played
class HasUnloadedDMR : Inventory { Default { Inventory.MaxAmount 1; } }
class DMRWasEmpty : Inventory { Default { Inventory.MaxAmount 1; } }	// also read in BaseWeapon_Functions.zsc
class PullPBRifleBolt : Inventory { Default { Inventory.MaxAmount 1; } }	// the next reload has to chamber a round
class SpareRifleBullets : Inventory { Default { Inventory.MaxAmount 2; } }	// rounds held back when switching to sniper mode
class SniperFiringCooldown : Inventory { Default { Inventory.MaxAmount 1; } }
class UnderBarrelGrenadeLoaded : Inventory { Default { Inventory.MaxAmount 1; } }
class FiringUnderBarrelGrenadeLauncher : Inventory { Default { Inventory.MaxAmount 1; } }
class HDMRSniperMode : Inventory { Default { Inventory.MaxAmount 1; } }
class HDMRGrenadeMode : Inventory { Default { Inventory.MaxAmount 1; } }	// alt fire launches a grenade instead of aiming
class SelectHDMRMode : Inventory { Default { Inventory.MaxAmount 1; } }	// given by the weapon wheel
class SelectHDMRGrenade : Inventory { Default { Inventory.MaxAmount 1; } }	// given by the weapon wheel

// Former-human rifle drops supply reserve ammo only.
class PB_DMR : PB_UpgradeItem
{
	Default
	{
		+FLOORCLIP
		-INVENTORY.ALWAYSPICKUP
		Scale 0.43;
		Inventory.PickupSound "CLIPIN";
		Inventory.PickupMessage "DMR ammunition";
	}
	States
	{
		Spawn:
			VIFL A 0 NoDelay;
			RIFL A 10 A_PBVPFramework("VIFL");
			"####" "#" 0 A_PbvpInterpolate();
			Loop;
		Pickup:
			TNT1 A 0 A_JumpIf(CountInv("PB_HighCalMag") >= GetAmmoCapacity("PB_HighCalMag"), "Full");
			TNT1 A 0 A_GiveInventory("PB_HighCalMag", 10);
			Stop;
		Full:
			TNT1 A 0;
			Fail;
	}
}

class PB_HDMRUpgrade : PB_UpgradeItem
{
	//$Title Heavy DMR Upgrade
	//$Category Project Brutality - Weapon Upgrades
	//$Sprite HIFLA0
	Default
	{
		Height 24;
		Scale 0.43;
		-INVENTORY.ALWAYSPICKUP
		-COUNTITEM
		Inventory.PickupSound "weapons/rifle/up";
		Inventory.PickupMessage "Heavy DMR (Slot 4)";
		Tag "Heavy DMR";
	}
	States
	{
		Spawn:
			VHFL A 0 NoDelay;
			HIFL A 10 A_PBVPFramework("VHFL");
			"####" "#" 0 A_PbvpInterpolate();
			Loop;
		Pickup:
			TNT1 A 0 A_JumpIf(!FindInventory("PB_HDMR") || CountInv("PB_HighCalMag") < GetAmmoCapacity("PB_HighCalMag"), 1);
			Fail;
			TNT1 A 0;
			TNT1 A 0 A_GiveInventory("PB_HDMR", 1);
			Stop;
	}
}

class PB_HDMR : PB_SingleWeapon
{
	//$Category Project Brutality - Weapons
	//$Sprite HIFLA0
	Default
	{
		Weapon.AmmoUse1 0;
		Weapon.AmmoGive1 10;
		Weapon.AmmoUse2 0;
		Weapon.AmmoGive2 0;
		Weapon.AmmoType1 "PB_HighCalMag";
		Weapon.AmmoType2 "DMRAmmo";
		Weapon.SlotPriority 0.5;
		Inventory.MaxAmount 1;
		Inventory.Amount 1;
		+FLOORCLIP
		+DONTGIB
		+WEAPON.WIMPY_WEAPON
		+WEAPON.NOAUTOAIM
		+WEAPON.NOALERT
		+WEAPON.NOAUTOFIRE
		Obituary "%o was shot down by %k's DMR.";
		AttackSound "None";
		Inventory.PickupSound "weapons/rifle/up";
		Inventory.PickupMessage "Heavy DMR (Slot 4)";
		Inventory.AltHUDIcon "HIFLA0";
		Scale 0.43;
		Tag "Heavy DMR";
		PB_WeaponBase.UnloaderToken "HasUnloadedDMR";
		PB_WeaponBase.RespectItem "RespectDMR";
		PB_WeaponBase.OffsetRecoilX 2.5;
		PB_WeaponBase.OffsetRecoilY 3;
		PB_WeaponBase.UsesWheel 1;
		PB_WeaponBase.WheelInfo "PB_RifleWheel";
		PB_WeaponBase.TailPitch 0.5;
	}

	override void AttachToOwner(Actor other)
	{
		Super.AttachToOwner(other);
		other.SetInventory("PlayerHasHDMRPermanent", 1);
		other.SetInventory("UnderBarrelGrenadeLoaded", 1);
	}

	States
	{
		Steady:
			TNT1 A 1;
			Goto Ready;

		InspectUpgrade:
			TNT1 A 0 {
				A_SetCrosshair(-1);
				A_GiveInventory("UpgradeInspect");
				A_GiveInventory("PB_LockScreenTilt", 1);
				A_StartSound("weapons/carbine/up", CHAN_AUTO);
			}
			R5F4 ABCDEFGHIJKL 1 A_DoPBWeaponAction();
		InspectUpgradeContinue:
			TNT1 A 0 {
				A_SetCrosshair(-1);
				A_GiveInventory("UpgradeInspect");
				A_GiveInventory("PB_LockScreenTilt", 1);
			}
			R5F4 MNOPQRSTUVWXYZ 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("IronSights", CHAN_AUTO);
			R5F5 ABCDEF 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("MP4DGG", CHAN_AUTO);
			R5F5 GHIJKLMNOPQRSTUVWXYZ 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("MP4DGT", CHAN_AUTO);
			R5F6 ABCDEF 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("MP4DG2", CHAN_AUTO);
			R5F6 GHIJKLMNOPQRSTU 1 A_DoPBWeaponAction();
			TNT1 A 0 {
				A_StartSound("IronSights", CHAN_AUTO);
				A_StartSound("weapons/rifle/up", CHAN_AUTO);
				A_StartSound("MP4DG2", CHAN_AUTO);
			}
			R5F6 VWXYZ 1 A_DoPBWeaponAction();
			R5F7 ABCDEFG 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("MP4DGT", CHAN_AUTO);
			R5F7 HIJKLMNOPQ 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("MP4DGG", CHAN_AUTO);
			R5F7 RSTUVWXYZ 1 A_DoPBWeaponAction();
			R5F8 ABCDE 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("MP4DG2", CHAN_AUTO);
			R5F8 FGHIJK 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("IronSights", CHAN_AUTO);
			R5F8 LMNOP 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("weapons/rifle/scopebig", CHAN_AUTO);
			R5F8 QRSTUVWXY 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("IronSights", CHAN_AUTO);
			R5F8 Z 1 A_DoPBWeaponAction();
			R5F9 ABCDE 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("IronSights", CHAN_AUTO);
			R5F9 FGHIJKLM 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("weapons/rifle/magin", CHAN_AUTO);
			R5F9 NOPQRSTUV 1 A_DoPBWeaponAction();
			TNT1 A 0 {
				A_StartSound("weapons/rifle/magslap", CHAN_AUTO);
				A_StartSound("weapons/riflemagslap", CHAN_AUTO);
			}
			R5F9 WXYZ 1 A_DoPBWeaponAction();
			R6F1 ABCDEF 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("IronSights", CHAN_AUTO);
			R6F1 GHIJK 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("Weapons/GrenadeOpen", CHAN_AUTO);
			R6F1 LMNOP 1 A_DoPBWeaponAction();
			TNT1 A 0 A_StartSound("Weapons/GrenadeLoad", CHAN_AUTO);
			R6F1 QRSTUVWXYZ 1 A_DoPBWeaponAction();
			R6F2 A 1 A_StartSound("LMGCLK", CHAN_AUTO);
			R6F2 BCDEFG 1;
			TNT1 A 0 A_StartSound("IronSights", CHAN_AUTO);
			R6F2 HIJKLMNOP 1 A_DoPBWeaponAction();
			Goto Ready3;

		Ready:
			H3F0 ABCDE 0; // Load the sniper sprites, which are only set by A_SetWeaponSprite
			TNT1 A 0 A_TakeInventory("SniperFiringCooldown", 1);
			TNT1 A 0 PB_WeapTokenSwitch("DMRSelected");
			TNT1 A 0 PB_RespectIfNeeded();
		WeaponRespect:
			TNT1 A 0 {
				A_SetCrosshair(-1);
				A_GiveInventory("RespectDMR");
				A_GiveInventory("PB_LockScreenTilt", 1);
				A_StartSound("weapons/carbine/up", CHAN_AUTO);
			}
			Goto InspectUpgrade;
		SelectAnimation:
			TNT1 A 0 A_TakeInventory("Zoomed", 1);
			TNT1 A 0 A_JumpIf(CountInv("UpgradeInspect") == 0, "InspectUpgrade");
			TNT1 A 0 A_StartSound("weapons/rifle/up", CHAN_AUTO);
			TNT1 A 0;
			H0F0 ABCD 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H3F0");}
			}
		Ready3:
			TNT1 A 0 {
				A_TakeInventory("PB_LockScreenTilt", 1);
				PB_HandleCrosshair(55);
			}
			TNT1 A 0 PB_SetUsableWheel(true);
			TNT1 A 0 A_JumpIf(CountInv("UpgradeInspect") == 0, "InspectUpgradeContinue");
			TNT1 A 0 A_JumpIfInventory("Zoomed", 1, "Ready2");
			TNT1 A 0;

		ReallyReady:
			TNT1 A 0 A_JumpIf(CountInv("UpgradeInspect") == 0, "InspectUpgradeContinue");
			TNT1 A 0 A_JumpIfInventory("PullPBRifleBolt", 1, "LoadChamber2");
			H0F0 E 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H3F0");}
				PB_CoolDownBarrel(0, 0, 4.7);

				if (PressingFire() && CountInv("DMRAmmo") > 0 && CountInv("HDMRSniperMode") == 1 && !FindInventory("SniperFiringCooldown")){
					return ResolveState("Fire");
				}
				return A_DoPBWeaponAction(WRF_ALLOWRELOAD);
			}
			Loop;

			//Overlays for complex reticle.	Will add more for the sniper mode later

		Reticle3:
			M4GT A 1 BRIGHT Offset(162, 42);
			Stop;
		Reticle4:
			TNT1 A 0 A_JumpIfInventory("UnderBarrelGrenadeLoaded", 1, "LoadedGrenade");
		NotLoadedGrenade:
			LOAD G 1 BRIGHT Offset(137, 42);
			Stop;
		LoadedGrenade:
			LOAD D 1 BRIGHT Offset(140, 42);
			Stop;
		Reticle5:
			NUM0 A 0;
			NUM1 A 0;
			NUM2 A 0;
			NUM3 A 0;
			NUM4 A 0;
			NUM5 A 0;
			NUM6 A 0;
			NUM7 A 0;
			NUM8 A 0;
			NUM9 A 0;
			NUM0 A 1 BRIGHT Offset(175, 42)
			{
				if (CountInv("DMRAmmo") >=30) {A_SetOverlaySprite(-5, "NUM3");}
				else if (CountInv("DMRAmmo") >=20) {A_SetOverlaySprite(-5, "NUM2");}
				else if (CountInv("DMRAmmo") >=10) {A_SetOverlaySprite(-5, "NUM1");}
			}
			//RETC A 1 BRIGHT Offset(150,60)
			Stop;
		Reticle6:
			NUM0 A 0;
			NUM1 A 0;
			NUM2 A 0;
			NUM3 A 0;
			NUM4 A 0;
			NUM5 A 0;
			NUM6 A 0;
			NUM7 A 0;
			NUM8 A 0;
			NUM9 A 0;
			NUM0 A 1 BRIGHT Offset(179, 42)
			{
				if ((CountInv("DMRAmmo") == 39) || (CountInv("DMRAmmo") == 29) || (CountInv("DMRAmmo") == 19) || (CountInv("DMRAmmo") == 9)) {A_SetOverlaySprite(-6, "NUM9");}
				if ((CountInv("DMRAmmo") == 38) || (CountInv("DMRAmmo") == 28) || (CountInv("DMRAmmo") == 18) || (CountInv("DMRAmmo") == 8)) {A_SetOverlaySprite(-6, "NUM8");}
				if ((CountInv("DMRAmmo") == 37) || (CountInv("DMRAmmo") == 27) || (CountInv("DMRAmmo") == 17) || (CountInv("DMRAmmo") == 7)) {A_SetOverlaySprite(-6, "NUM7");}
				if ((CountInv("DMRAmmo") == 36) || (CountInv("DMRAmmo") == 26) || (CountInv("DMRAmmo") == 16) || (CountInv("DMRAmmo") == 6)) {A_SetOverlaySprite(-6, "NUM6");}
				if ((CountInv("DMRAmmo") == 35) || (CountInv("DMRAmmo") == 25) || (CountInv("DMRAmmo") == 15) || (CountInv("DMRAmmo") == 5)) {A_SetOverlaySprite(-6, "NUM5");}
				if ((CountInv("DMRAmmo") == 34) || (CountInv("DMRAmmo") == 24) || (CountInv("DMRAmmo") == 14) || (CountInv("DMRAmmo") == 4)) {A_SetOverlaySprite(-6, "NUM4");}
				if ((CountInv("DMRAmmo") == 33) || (CountInv("DMRAmmo") == 23) || (CountInv("DMRAmmo") == 13) || (CountInv("DMRAmmo") == 3)) {A_SetOverlaySprite(-6, "NUM3");}
				if ((CountInv("DMRAmmo") == 32) || (CountInv("DMRAmmo") == 22) || (CountInv("DMRAmmo") == 12) || (CountInv("DMRAmmo") == 2)) {A_SetOverlaySprite(-6, "NUM2");}
				if ((CountInv("DMRAmmo") == 31) || (CountInv("DMRAmmo") == 21) || (CountInv("DMRAmmo") == 11) || (CountInv("DMRAmmo") == 1)) {A_SetOverlaySprite(-6, "NUM1");}
			}
			Stop;

		Reticle7:
			//TNT1 A 0 A_JumpIf(GetCvar("ReticleStyle")==1,"Stop_Overlay") //For ACS reticle.	To enable (other than the ACS code obviously.	There are three lines in menudef and one in cvarinfo that need to be turned on.
			RETC C 1 BRIGHT Offset(135, 53);
			Stop;
		Ready2_Sniper:

			H4F6 G 1 BRIGHT {
				//Updated code for far superior smooth gameplay
				if (GetCVar("pb_toggle_aim_hold")) {
					if (!PressingAltfire() || JustReleased(BT_ALTATTACK)){
						return ResolveState("Zoomout_Sniper");
					}

					if (PressingFire() && PressingAltfire() && CountInv("DMRAmmo") > 0){
						return ResolveState("Fire2");
					}

					return A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOFIRE);
				}
				else {
					if (PressingFire() && CountInv("DMRAmmo") > 0){
						return ResolveState("Fire");
					}
					return A_DoPBWeaponAction(WRF_ALLOWRELOAD);
				}
				return ResolveState(null);
			}
			Loop;

		Ready2:
			TNT1 A 0 PB_CoolDownBarrel();
			H0F2 F 0 A_JumpIf(CountInv("HDMRSniperMode") == 1, "Ready2_Sniper");

			H0F2 F 1 {
				A_Overlay(-7, "Reticle7");
				A_Overlay(-3, "Reticle3");
				//A_Overlay(-4, "Reticle4");	//This is to show if the grenade launcher is loaded or not.	It looks like the GL is not running currently with ADS
				A_Overlay(-5, "Reticle5");
				A_Overlay(-6, "Reticle6");

				//Updated code for far superior smooth gameplay
				if (GetCVar("pb_toggle_aim_hold")) {
					if (!PressingAltfire() || JustReleased(BT_ALTATTACK)){
						return ResolveState("Zoomout");
					}

					if (PressingFire() && PressingAltfire() && CountInv("DMRAmmo") > 0){
						return ResolveState("Fire2");
					}

					return A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOFIRE);
				}
				else {
					if (PressingFire() && CountInv("DMRAmmo") > 0){
						return ResolveState("Fire");
					}
					return A_DoPBWeaponAction(WRF_ALLOWRELOAD);
				}
				return ResolveState(null);
			}
			Loop;

		Deselect:
			TNT1 A 0 A_JumpIfInventory("GrabbedBarrel", 1, "PlaceBarrel");
			TNT1 A 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "PlaceFlameBarrel");
			TNT1 A 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "PlaceIceBarrel");
			TNT1 A 0 {
				A_WeaponOffset(0, 32);
				A_SetRoll(0);
				PB_HandleCrosshair(55);
				A_TakeInventory("PB_LockScreenTilt", 1);
				A_ClearOverlays(10, 11);
				A_TakeInventory("SniperFiringCooldown", 1);
			}
			TNT1 A 0 {
				A_TakeInventory("Unloading", 1);
				A_TakeInventory("Zoomed", 1);
				A_TakeInventory("ADSmode", 1);
				A_ZoomFactor(1.0);
				A_StartSound("weapons/changing", CHAN_AUTO);
			}

			TNT1 A 0;
			H3F4 ABCD 0;
			H0F4 ABCD 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H3F4");}
			}
			TNT1 AAAAAAAAAAAAAAAAAA 0 A_Lower();
			Wait;
		WeaponSpecial:
			TNT1 A 0 A_JumpIfInventory("GrabbedBarrel", 1, "IdleBarrel");
			TNT1 A 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "IdleFlameBarrel");
			TNT1 A 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "IdleIceBarrel");
			TNT1 A 0 {
				A_TakeInventory("GoWeaponSpecialAbility", 1);
				A_TakeInventory("Zoomed", 1);
				A_TakeInventory("ADSmode", 1);
				A_GiveInventory("PB_LockScreenTilt", 1);
				PB_HandleCrosshair(55);
				A_ZoomFactor(1.0);
				A_ClearOverlays(10, 11);
				A_TakeInventory("SniperFiringCooldown", 1);
			}

			TNT1 A 0 A_JumpIfInventory("SelectHDMRMode", 1, "HandleHDMRMode");
			TNT1 A 0 A_JumpIfInventory("SelectHDMRGrenade", 1, "HandleRifleGrenade");
			Goto Ready3;

			// ToDo: Implement Mode Switch Animations
		HandleHDMRMode:
			TNT1 A 0 {
				A_TakeInventory("SelectHDMRMode", 1);
				A_TakeInventory("SelectHDMRGrenade", 1);
			}
			TNT1 A 0 A_JumpIf(CountInv("HDMRSniperMode") == 1, "HandleHDMRMode_StoN");
		HandleHDMRMode_NtoS:
			TNT1 A 0 {
				A_Print("$PB_HDMRSNP");
				A_StartSound("Ironsights", CHAN_AUTO);
				A_GiveInventory("HDMRSniperMode", 1);

				// If 30+1 round chamber, recover the extra round
				if (CountInv("DMRAmmo")%2 == 1) {
					A_TakeInventory("DMRAmmo", 1);
					A_GiveInventory("SpareRifleBullets", 1);
				}
			}
			TNT1 A 0 {
				PB_AmmoIntoMag("DMRAmmo", "PB_HighCalMag", 30, 1);
			}
			Goto Continue_NtoS;
		Continue_NtoS:

			H2F0 ABCDEF 1;

			H2F0 GHIJKLM 1;

			TNT1 A 0 A_StartSound("LIGHTON", CHAN_AUTO);
			H2F0 NOPQRSTUVWXYZ 1;
			H2F1 AB 1;

			TNT1 A 0 A_StartSound("weapons/rifle/magout", CHAN_AUTO);
			H2F1 CDEF 1;
			TNT1 A 0 A_StartSound("weapons/rifle/magchange", CHAN_AUTO);
			H2F1 GHIJKLM 1;
			TNT1 A 0 A_StartSound("weapons/rifle/magin", CHAN_AUTO);
			H2F1 NOPQRSTUV 1;
			TNT1 A 0 {
				A_StartSound("weapons/rifle/magslap", CHAN_AUTO);
				A_StartSound("weapons/riflemagslap", CHAN_AUTO);
			}
			H2F1 WXYZ 1;

			H2F2 ABCDE 1;
			TNT1 A 0 A_StartSound("Ironsights", CHAN_AUTO);
			H2F2 FG 1;
			TNT1 A 0 A_StartSound("weapons/rifle/scopesmall", CHAN_AUTO);

			H2F2 HIJKLM 1;
			H2F2 NOPQRSTUVWXYZ 1;
			TNT1 A 0 A_StartSound("weapons/rifle/scopebig", CHAN_AUTO);
			H2F3 ABCDEFGHIJKLMNOPQ 1;
			TNT1 A 0;

			H2F3 RSTUVWXYZ 1;
			H2F4 AB 1;
			Goto Ready3;
		HandleHDMRMode_StoN:
			TNT1 A 0 {
				A_Print("$PB_HDMRDMR");
				A_StartSound("Ironsights", CHAN_AUTO);
				A_TakeInventory("HDMRSniperMode", 1);
				if (CountInv("DMRAmmo") <= 30 && CountInv("SpareRifleBullets") > 0) {
					A_GiveInventory("DMRAmmo", 1);
					A_TakeInventory("SpareRifleBullets", 1);
				}
			}
		RefreshAmmo_StoN:
			TNT1 A 0 A_JumpIfInventory("DMRAmmo", 30, "Continue_StoN");
			TNT1 A 0 A_JumpIfInventory("PB_HighCalMag", 1, 1);
			Goto Continue_StoN;
			TNT1 A 0 {
				A_GiveInventory("DMRAmmo", 1);
				A_TakeInventory("PB_HighCalMag", 1);
			}
			Goto RefreshAmmo_StoN;
		Continue_StoN:

			H4F0 ABCDEF 1;

			H4F0 GHIJKLM 1;

			TNT1 A 0 A_StartSound("LIGHTON", CHAN_AUTO);
			H4F0 NOPQRSTUVWXYZ 1;
			H4F1 AB 1;

			TNT1 A 0 A_StartSound("weapons/rifle/magout", CHAN_AUTO);
			H4F1 CDEF 1;
			TNT1 A 0 A_StartSound("weapons/rifle/magchange", CHAN_AUTO);
			H4F1 GHIJKLM 1;
			TNT1 A 0 A_StartSound("weapons/rifle/magin", CHAN_AUTO);
			H4F1 NOPQRSTUV 1;
			TNT1 A 0 {
				A_StartSound("weapons/rifle/magslap", CHAN_AUTO);
				A_StartSound("weapons/riflemagslap", CHAN_AUTO);
			}
			H4F1 WXYZ 1;

			H4F2 ABCDE 1;
			TNT1 A 0 A_StartSound("Ironsights", CHAN_AUTO);
			H4F2 FG 1;
			TNT1 A 0 A_StartSound("weapons/rifle/scopebig", CHAN_AUTO);

			H4F2 HIJKLM 1;
			H4F2 NOPQRSTUVWXYZ 1;
			TNT1 A 0 A_StartSound("weapons/rifle/scopesmall", CHAN_AUTO);
			H4F3 ABCDEFGHIJKLMNOPQ 1;
			TNT1 A 0;
			H4F3 RSTUVWXYZ 1;
			Goto Ready3;
		HandleRifleGrenade:
			TNT1 A 0 {
				A_TakeInventory("SelectHDMRMode", 1);
				A_TakeInventory("SelectHDMRGrenade", 1);
			}
			TNT1 A 0 {
				A_StartSound("LIGHTON", CHAN_AUTO);
				if (CountInv("HDMRGrenadeMode") == 1) {
					A_Print("$PB_HDMRAIM");
					A_TakeInventory("HDMRGrenadeMode", 1);
					A_TakeInventory("FiringUnderBarrelGrenadeLauncher");
				}
				else {
					A_Print("$PB_HDMRGRN");
					A_GiveInventory("HDMRGrenadeMode", 1);
					A_Overlay(-80, "StopScopeOverlay");
				}
				return ResolveState(null);
			}
			Goto Ready3;

		Select:
			TNT1 A 0 {
				A_WeaponOffset(0, 32);
				A_SetRoll(0);
				PB_HandleCrosshair(55);
				A_TakeInventory("PB_LockScreenTilt", 1);
				A_ZoomFactor(1);
			}
			TNT1 A 0 A_TakeInventory("HasBarrel", 1);
			TNT1 A 0 A_TakeInventory("HasIceBarrel", 1);
			TNT1 A 0 A_TakeInventory("HasFlameBarrel", 1);
			TNT1 A 0 A_TakeInventory("GrabbedBarrel", 1);
			TNT1 A 0 A_TakeInventory("GrabbedIceBarrel", 1);
			TNT1 A 0 A_TakeInventory("GrabbedFlameBarrel", 1);
			Goto SelectFirstPersonLegs;
		SelectContinue:
			TNT1 A 1;
			TNT1 A 0 A_TakeInventory("SniperFiringCooldown", 1);
			TNT1 A 0 PB_WeapTokenSwitch("DMRSelected");
			TNT1 AAAAAAAAAAAAAAAAAA 0 A_Raise();
			TNT1 AAAAAAAA 1 A_Raise();
			Wait;

			//This code will be reworked since the new equipment system breaks it
		FireGrenade:

			H4F4 ABCDEFGHIJKLMNOPQRSTUVWXYZ 0;
			H4F5 ABCDEFGHIJKLMNOPQRSTUV 0;

			H0F0 E 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H4F4");}

				A_WeaponOffset(0, 32);
				A_SetRoll(0);
				A_TakeInventory("PB_LockScreenTilt", 1);
			}
			TNT1 A 0 A_JumpIfInventory("UnderBarrelGrenadeLoaded", 1, 1);
			Goto ReloadGrenadeLauncher;
			TNT1 A 0 {
				A_AlertMonsters();
				A_StartSound("RFGLLCH", CHAN_BODY);
				A_TakeInventory("UnderBarrelGrenadeLoaded", 1);
				if (GetCVar("pb_toggle_aim_hold")) {
					A_TakeInventory("FiringUnderBarrelGrenadeLauncher", 1);
				}
				A_Overlay(-40, "MuzzleFlash1");
				A_ZoomFactor(1.0);
				//A_FireCustomMissile("GunFireSmoke", 0, 0, 0, 0, 0, 0);
				//PB_GunSmoke(0,0,0); PB_MuzzleFlashEffects(0,0,0);
				A_FireProjectile("ShakeYourAss", 0, 0, 0, 0);
				A_FireProjectile("YellowFlareSpawn", 0, 0, 0, 0);
				A_FireProjectile("PB_FragGrenade", 0, 0, 0, 0);
				PB_GunSmoke_Launcher(0, 0, -3);
			}

			TNT1 AAAAAA 0 BRIGHT A_FireProjectile("ShotgunParticles", random(-16, 16), 0, -1, random(-9, 9));
			H1F3 AB 1 BRIGHT {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H4F4");}
			}
			TNT1 A 0 A_ZoomFactor(1.0);
			H1F3 CDEFG 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H4F4");}
			}
			Goto ReloadGrenadeLauncher;
		ReloadGrenadeLauncher:
			TNT1 A 0 A_JumpIfInventory("UnderBarrelGrenadeLoaded", 1, "Ready3");
			TNT1 A 0 A_JumpIfInventory("PB_RocketAmmo", 1, 3);
			TNT1 A 0 {
				if (GetCVar("pb_toggle_aim_hold")) {
					A_TakeInventory("FiringUnderBarrelGrenadeLauncher", 1);
				}
			}
			TNT1 A 0 A_StartSound("weapons/empty", CHAN_AUTO);
			Goto Ready3;
			H0F0 E 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H4F4");}

				A_ZoomFactor(1.0);
				A_TakeInventory("ADSmode", 1);
				A_TakeInventory("Zoomed", 1);
				A_TakeInventory("PB_RocketAmmo", 1);
				A_StartSound("Ironsights", CHAN_AUTO);
			}
			H1F3 HIJKLMNOPQ 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H4F4");}
			}
			TNT1 AAAA 0 A_FireProjectile("SmokeSpawner", 4, 0, 0, 2);
			TNT1 A 0 PB_SpawnCasing("EmptyGrenadeBrass", 28, -2, 38.25, frandom(-1, 0), 0, -1);
			TNT1 A 0 A_StartSound("Weapons/GrenadeOpen", CHAN_AUTO);
			H1F3 RSTUVWX 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H4F4");}
			}
			TNT1 A 0 {
				A_GiveInventory("UnderBarrelGrenadeLoaded", 1);
				A_StartSound("Weapons/GrenadeLoad", CHAN_AUTO);
			}

			H1F3 YZ 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H4F4");}
			}
			H1F4 ABCDE 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H4F5");}
			}
			TNT1 A 0 A_StartSound("LMGCLK", CHAN_AUTO);
			H1F4 FGHIJKLMNOPQRSTUV 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H4F5");}
			}
			TNT1 A 0 PB_ReFire("FireGrenade");
			Goto Ready3;

		MuzzleFlash1:
			TNT1 A 0 A_Jump(256, "MuzzleFlash1a", "MuzzleFlash1b");
		MuzzleFlash1a:
			MZ01 ABC 1 BRIGHT;
			Stop;
		MuzzleFlash1b:
			MZ01 DEF 1 BRIGHT;
			Stop;
		BiggerMuzzleFlash:
			TNT1 A 0 A_Jump(256, "BiggerMuzzleFlash1Start", "BiggerMuzzleFlash2Start");
		BiggerMuzzleFlash1Start:
			MZ00 A 1 BRIGHT;
			//This will jump to the end flash states, so less work is done.
			TNT1 A 0 A_Jump(256, "BiggerMuzzleFlashEnd1", "BiggerMuzzleFlashEnd2", "BiggerMuzzleFlashEnd3", "BiggerMuzzleFlashEnd4", "BiggerMuzzleFlashEnd5", "BiggerMuzzleFlashEnd6");
			Stop;
		BiggerMuzzleFlash2Start:
			MZ00 B 1 BRIGHT;
			//This will jump to the end flash states, so less work is done.
			TNT1 A 0 A_Jump(256, "BiggerMuzzleFlashEnd1", "BiggerMuzzleFlashEnd2", "BiggerMuzzleFlashEnd3", "BiggerMuzzleFlashEnd4", "BiggerMuzzleFlashEnd5", "BiggerMuzzleFlashEnd6");
			Stop;
		BiggerMuzzleFlashEnd1:
			MZ00 C 1 BRIGHT;
			Stop;
		BiggerMuzzleFlashEnd2:
			MZ00 D 1 BRIGHT;
			Stop;
		BiggerMuzzleFlashEnd3:
			MZ00 E 1 BRIGHT;
			Stop;
		BiggerMuzzleFlashEnd4:
			MZ00 F 1 BRIGHT;
			Stop;
		BiggerMuzzleFlashEnd5:
			MZ00 G 1 BRIGHT;
			Stop;
		BiggerMuzzleFlashEnd6:
			MZ00 H 1 BRIGHT;
			Stop;
		BiggestMuzzleFlash:
			TNT1 A 0 A_Jump(256, "BiggestMuzzleFlash1Start", "BiggestMuzzleFlash2Start", "BiggestMuzzleFlash3Start", "BiggestMuzzleFlash4Start", "BiggestMuzzleFlash5Start", "BiggestMuzzleFlash6Start");
		BiggestMuzzleFlashStart1:
			MZ00 C 1 BRIGHT;
			TNT1 A 0 A_Jump(256, "BiggestMuzzleFlashEnd1", "BiggestMuzzleFlashEnd2");
			Stop;
		BiggestMuzzleFlashStart2:
			MZ00 D 1 BRIGHT;
			TNT1 A 0 A_Jump(256, "BiggestMuzzleFlashEnd1", "BiggestMuzzleFlashEnd2");
			Stop;
		BiggestMuzzleFlashStart3:
			MZ00 E 1 BRIGHT;
			TNT1 A 0 A_Jump(256, "BiggestMuzzleFlashEnd1", "BiggestMuzzleFlashEnd2");
			Stop;
		BiggestMuzzleFlashStart4:
			MZ00 F 1 BRIGHT;
			TNT1 A 0 A_Jump(256, "BiggestMuzzleFlashEnd1", "BiggestMuzzleFlashEnd2");
			Stop;
		BiggestMuzzleFlashStart5:
			MZ00 G 1 BRIGHT;
			TNT1 A 0 A_Jump(256, "BiggestMuzzleFlashEnd1", "BiggestMuzzleFlashEnd2");
			Stop;
		BiggestMuzzleFlashStart6:
			MZ00 H 1 BRIGHT;
			TNT1 A 0 A_Jump(256, "BiggestMuzzleFlashEnd1", "BiggestMuzzleFlashEnd2");
			Stop;
		BiggestMuzzleFlashEnd1:
			MZ00 JK 1 BRIGHT;
			Stop;
		BiggestMuzzleFlashEnd2:
			MZ00 IL 1 BRIGHT;
			Stop;

		Fire:
			"####" "#" 0 A_JumpIfInventory("GrabbedBarrel", 1, "ThrowBarrel");
			"####" "#" 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "ThrowFlameBarrel");
			"####" "#" 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "ThrowIceBarrel");
			"####" "#" 0 A_JumpIfInventory("FiringUnderBarrelGrenadeLauncher", 1, "FireGrenade");
			"####" "#" 0 {
				A_WeaponOffset(0, 32);
				A_SetRoll(0);
				PB_HandleCrosshair(55);
				A_TakeInventory("PB_LockScreenTilt", 1);
			}
			"####" "#" 0;
			"####" "#" 0 A_JumpIfInventory("Zoomed", 1, "Fire2");
			"####" "#" 0 A_JumpIfInventory("HDMRSniperMode", 1, "Fire_Sniper");
			"####" "#" 0 A_JumpIfInventory("DMRAmmo", 1, 2);
			"####" "#" 0 A_StartSound("weapons/empty", CHAN_AUTO);
			Goto Reload;
			TNT1 A 0 PB_IncrementHeat();
			TNT1 A 0 PB_FireOffset();

			H0F1 A 1 BRIGHT {
				A_Overlay(-40, "BiggerMuzzleFlash");

				A_StartSound("weapons/hdmr/fire", CHAN_WEAPON, CHANF_DEFAULT, 1.0);
				PB_DynamicTail("lmg", "lmg");

				PB_SpawnCasing("LMGCasingStandard", 26, 2, 28, frandom(-2, -1), frandom(5, 8), frandom(3, 4));

				if (GetCVar("PB_alttracer") >=1) {
					A_RailAttack(0, 0, 0, -1, -1, RGF_SILENT|RGF_NOPIERCING|RGF_EXPLICITANGLE, 0, "none", 0.1, 0.1, 700, 0, 1, 1.0, "Tracer_Trail", -6, 0, 0);

					PB_FireBullets("PB_762x51mm", 1, 1, 0, 0, 1);
					PB_LowAmmoSoundWarning("hdmr");
					PB_GunSmoke_CompensatorHDMR(0, 0, 0); PB_MuzzleFlashEffects(0, 0, 0, "FF9D2E", true);
				}
				else {
					PB_FireBullets("PB_762x51mm", 1, 1, 0, 0, 1);
					PB_LowAmmoSoundWarning("hdmr");
					PB_GunSmoke_CompensatorHDMR(0, 0, 0); PB_MuzzleFlashEffects(0, 0, 0, "FF9D2E", true);
				}

				A_FireProjectile("YellowFlareSpawn", 0, 0, 0, 0);
				//A_FireCustomMissile("GunFireSmoke", 0, 0, 0, 0, FPF_NOAUTOAIM, 0);
				//A_FireCustomMissile("RifleCaseSpawn",5,0,8,-9);
				A_TakeInventory("DMRAmmo", 1);
				A_AlertMonsters();
				A_ZoomFactor(0.98);
				A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOPRIMARY|WRF_NOBOB);
				A_GunFlash();
				PB_WeaponRecoil(-0.36, -0.02);
			}
			H0F1 B 1 BRIGHT {
				A_ZoomFactor(0.99);
				A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOPRIMARY|WRF_NOBOB);
				PB_WeaponRecoil(-0.36, -0.02);
			}
			H0F1 C 1 {
				A_ZoomFactor(1.0);
				A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOPRIMARY|WRF_NOBOB);
			}
			H0F1 D 1 {
				A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOPRIMARY|WRF_NOBOB);
			}
			H0F1 E 1 {
				A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOPRIMARY|WRF_NOBOB);
			}
			TNT1 A 0 PB_ReFire();
			Goto Ready3;

		SniperFiringCooldown:
			TNT1 A 0 A_SetInventory("SniperFiringCooldown", 1);
			TNT1 A 21;
			TNT1 A 0 {
				A_TakeInventory("SniperFiringCooldown", 0);
				A_SetInventory("SniperFiringCooldown", 0);
			}
			Stop;

		Fire_Sniper:
			"####" "#" 0 A_JumpIfInventory("SniperFiringCooldown", 1, "Ready3");
			"####" "#" 0 A_JumpIfInventory("DMRAmmo", 2, 2);
			"####" "#" 0 A_StartSound("weapons/empty", CHAN_AUTO);
			Goto Reload;
			TNT1 A 0 PB_IncrementHeat();
			H4F8 A 1 BRIGHT {
				A_AlertMonsters();
				A_Overlay(-40, "BiggestMuzzleFlash");
				A_Overlay(-41, "SniperFiringCooldown");
				A_GiveInventory("SniperFiringCooldown", 1);
				A_StartSound("weapons/rifle/sniperfire", 11, CHANF_DEFAULT, 1.0);
				PB_DynamicTail("sniper", "sniper");

				if (GetCVar("PB_alttracer") >=1) {
					A_RailAttack(0, 0, 0, -1, -1, RGF_SILENT|RGF_NOPIERCING|RGF_EXPLICITANGLE, 0, "none", 0.1, 0.1, 700, 0, 1, 1.0, "Tracer_Trail", -6, 0, 0);

					A_FireProjectile("PB_762x51mmAP", frandom(-0.1, 0.1), 0, 0, 0, FPF_NOAUTOAIM, frandom(-0.1, 0.1));
				}
				else {
					A_FireProjectile("PB_762x51mmAP", frandom(-0.1, 0.1), 0, 0, 0, FPF_NOAUTOAIM, frandom(-0.1, 0.1));
				}
				PB_SpawnCasing("LMGCasingStandard", 26, 2, 28, frandom(-2, -1), frandom(5, 8), frandom(3, 4));
				PB_LowAmmoSoundWarning("sniper", "SuperMario64ForTheXboxOne", 2);
				A_TakeInventory("DMRAmmo", 2);
				//A_Giveinventory("SniperFiringCooldown",1);
				A_FireProjectile("ShakeYourAssQuad", 0, 0, 0, 0);
				//A_FireCustomMissile("GunFireSmoke", 0, 0, 0, 0, 0, 0);
				//A_FireCustomMissile("GunFireSmoke", 0, 0, 0, 0, 0, 0);
				//A_FireCustomMissile("GunFireSmoke", 0, 0, 0, 0, 0, 0);
				PB_GunSmoke_Sniper(0, 0, 0); PB_MuzzleFlashEffects(0, 0, 0, "FF9D2E", true);
				A_FireProjectile("YellowFlareSpawn", 0, 0, 0, 0);
				PB_WeaponRecoil(-15.65, -0.22);
			}
			H4F8 B 1 BRIGHT;
			H4F8 CEGIK 1 A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOPRIMARY|WRF_NOBOB);
			H4F8 K 1 Offset(0, 34);
			H4F8 K 2 Offset(0, 36);
			H4F8 K 3 Offset(0, 38);
			H4F8 K 1 Offset(0, 34);
			H4F8 JJIHGFED 1 A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOPRIMARY|WRF_NOBOB);
			Goto Ready3;
			//Fire_Cooldown:
			//"####" "#" 1
			//Goto Ready3

		Fire2_Sniper:
			TNT1 A 0 A_JumpIfInventory("SniperFiringCooldown", 1, "Fire2_Cooldown");
			TNT1 A 0 A_JumpIfInventory("DMRAmmo", 2, 2);
			TNT1 A 0 A_StartSound("weapons/empty", CHAN_AUTO);
			Goto Reload;
			H4F6 G 1 BRIGHT {
				A_AlertMonsters();
				//	A_Overlay(-40, "BigFlashHandler");
				A_Overlay(-41, "SniperFiringCooldown");
				A_StartSound("weapons/rifle/sniperfire", 11, CHANF_DEFAULT, 1.0);
				PB_DynamicTail("sniper", "sniper");

				if (GetCVar("PB_alttracer") >=1) {
					A_RailAttack(0, 0, 0, -1, -1, RGF_SILENT|RGF_NOPIERCING|RGF_EXPLICITANGLE, 0, "none", 0.1, 0.1, 700, 0, 1, 1.0, "Tracer_Trail", -6, 0, 0);
					A_FireProjectile("PB_762x51mmAP", frandom(-0.1, 0.1), 0, 0, 0, FPF_NOAUTOAIM, frandom(-0.1, 0.1));
				}
				else {
					// 				A_FireBullets (0, 0, -1, 0, "HitPuff", FBF_NORANDOM,8192,none, 0,0);
					A_FireProjectile("PB_762x51mmAP", frandom(-0.1, 0.1), 0, 0, 0, FPF_NOAUTOAIM, frandom(-0.1, 0.1));
				}
				PB_SpawnCasing("LMGCasingStandard", 26, 2, 28, frandom(-2, -1), frandom(5, 8), frandom(3, 4));
				PB_LowAmmoSoundWarning("sniper", "SuperMario64ForTheXboxOne", 2);
				A_TakeInventory("DMRAmmo", 2);
				A_GiveInventory("SniperFiringCooldown", 1);
				A_FireProjectile("ShakeYourAssQuad", 0, 0, 0, 0);
				//A_FireCustomMissile("GunFireSmoke", 0, 0, 0, 0, 0, 0);
				//A_FireCustomMissile("GunFireSmoke", 0, 0, 0, 0, 0, 0);
				//A_FireCustomMissile("GunFireSmoke", 0, 0, 0, 0, 0, 0);
			}
			H4F6 G 1 BRIGHT Offset(0, 34){
				PB_WeaponRecoil(-2.65, -0.22);
			}

			H4F6 G 1 BRIGHT Offset(0, 36);
			H4F6 G 1 BRIGHT Offset(0, 34);
			H4F6 G 1 BRIGHT Offset(0, 32);
			Goto Ready2;
		Fire2_Cooldown:
			H4F6 G 1 BRIGHT;
			Goto Ready2;

		Fire2:
			"####" "#" 0 {
				A_WeaponOffset(0, 32);
				A_SetCrosshair(-1);
			}
			"####" "#" 0 A_JumpIfInventory("HDMRSniperMode", 1, "Fire2_Sniper");
			"####" "#" 0 A_JumpIfInventory("DMRAmmo", 1, 3);
			"####" "#" 0 A_StartSound("weapons/empty", CHAN_AUTO);
			Goto Reload;
			TNT1 A 0 PB_FireOffset();
			H0F3 A 1 BRIGHT {
				PB_IncrementHeat();
				//A_WeaponReady(WRF_NOPRIMARY);
				//int chance = (random(1,256));
				A_Overlay(-7, "Reticle7");
				A_Overlay(-3, "Reticle3");
				//A_Overlay(-4, "Reticle4");	//This is to show if the grenade launcher is loaded or not.	It looks like the GL is not running currently with ADS
				A_Overlay(-5, "Reticle5");
				A_Overlay(-6, "Reticle6");
				A_StartSound("weapons/hdmr/fire", CHAN_WEAPON, CHANF_DEFAULT, 1.0);
				PB_DynamicTail("lmg", "lmg");
				PB_SpawnCasing("LMGCasingStandard", 26, 2, 28, frandom(-2, -1), frandom(5, 8), frandom(3, 4));
				PB_GunSmoke_CompensatorHDMR(0, 0, 0); PB_MuzzleFlashEffects(0, 0, 0, "FF9D2E", true);

				if (GetCVar("PB_alttracer") >=1)
				{
					A_RailAttack(0, 0, 0, -1, -1, RGF_SILENT|RGF_NOPIERCING|RGF_EXPLICITANGLE, 0, "none", 0.1, 0.1, 700, 0, 1, 1.0, "Tracer_Trail", -6, 0, 0);

					PB_FireBullets("PB_762x51mm", 1, 0.1, 0, 0, 0.1);
					PB_LowAmmoSoundWarning("hdmr");
				}
				else {
					PB_FireBullets("PB_762x51mm", 1, 0.1, 0, 0, 0.1);
					PB_LowAmmoSoundWarning("hdmr");
				}
				A_AlertMonsters();
				A_TakeInventory("DMRAmmo", 1);
				//A_FireCustomMissile("GunFireSmoke", 0, 0, 0, 3, 0, 0);
				A_FireProjectile("YellowFlareSpawn", 0, 0, 0, 0);
				A_ZoomFactor(2.485);
				PB_WeaponRecoil(-0.2, -0.02);
			}
			H0F3 B 1 BRIGHT {
				//int chance = (random(1,256));
				A_Overlay(-7, "Reticle7");
				A_Overlay(-3, "Reticle3");
				//A_Overlay(-4, "Reticle4");	//This is to show if the grenade launcher is loaded or not.	It looks like the GL is not running currently with ADS
				A_Overlay(-5, "Reticle5");
				A_Overlay(-6, "Reticle6");
				A_ZoomFactor(2.49);
				//A_WeaponReady(WRF_NOPRIMARY);
				PB_WeaponRecoil(-0.2, -0.02);
			}
			H0F3 C 1 {
				A_Overlay(-7, "Reticle7");

				A_Overlay(-3, "Reticle3");
				//A_Overlay(-4, "Reticle4");	//This is to show if the grenade launcher is loaded or not.	It looks like the GL is not running currently with ADS
				A_Overlay(-5, "Reticle5");
				A_Overlay(-6, "Reticle6");
				A_ZoomFactor(2.5);
				//A_WeaponReady(WRF_NOPRIMARY);
			}
			H0F3 D 1 {
				A_Overlay(-7, "Reticle7");
				A_Overlay(-3, "Reticle3");
				//A_Overlay(-4, "Reticle4");	//This is to show if the grenade launcher is loaded or not.	It looks like the GL is not running currently with ADS
				A_Overlay(-5, "Reticle5");
				A_Overlay(-6, "Reticle6");
			}
			H0F2 F 1 {
				A_Overlay(-7, "Reticle7");
				A_Overlay(-3, "Reticle3");
				//A_Overlay(-4, "Reticle4");	//This is to show if the grenade launcher is loaded or not.	It looks like the GL is not running currently with ADS
				A_Overlay(-5, "Reticle5");
				A_Overlay(-6, "Reticle6");
				if (GetCVar("pb_toggle_aim_hold")) {
					if (JustReleased(BT_ALTATTACK)){
						return ResolveState("Zoomout");
					}

					if (JustPressed(BT_ATTACK) && PressingAltfire()){
						return ResolveState("Fire2");
					}
				}
				else {
					if (PressingAltfire()){
						return ResolveState("Zoomout");
					}

					if (JustPressed(BT_ATTACK)){
						return ResolveState("Fire2");
					}
				}
				return ResolveState(null);
			}
			Goto Ready2;

		ZoomIn_Sniper:
			TNT1 A 0 A_StartSound("IronSights", 0);
			TNT1 A 0 A_JumpIfInventory("Zoomed", 1, "Zoomout_Sniper");
			TNT1 A 0 {
				A_ZoomFactor(5.0);
				A_GunFlash("LightDone", GFF_NOEXTCHANGE);
				A_WeaponOffset(0, 32);
				A_SetRoll(0);
				A_SetCrosshair(-1);
				A_TakeInventory("PB_LockScreenTilt", 1);
			}
			H4F6 ABCDEF 1;
			TNT1 A 0 {
				A_GiveInventory("Zoomed", 1);
				A_GiveInventory("ADSmode", 1);
				A_WeaponReady(WRF_NOSECONDARY);
				A_Overlay(-80, "ScopeOverlayPeriphery");
			}
			TNT1 A 0 A_WeaponReady(WRF_NOSECONDARY);
			Goto Ready2_Sniper;

		ScopeOverlayPeriphery:
			H4F6 Z 1;
			H4F6 Z 0 A_JumpIf(CountInv("Zoomed") < 1, 1);
			Loop;
			TNT1 A 0;
			Stop;
		StopScopeOverlay:
			TNT1 A 5;
			Stop;

		Zoomout_Sniper:
			TNT1 A 0 {
				A_GunFlash("LightDone", GFF_NOEXTCHANGE);
				A_TakeInventory("Zoomed", 1);
				A_TakeInventory("ADSmode", 1);
				A_ZoomFactor(1.0);
			}
			H4F7 ABCDEF 1;
			TNT1 A 0 PB_HandleCrosshair(55);
			Goto Ready3;

		AltFire:
			TNT1 A 0 A_JumpIfInventory("GrabbedBarrel", 1, "PlaceBarrel");
			TNT1 A 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "PlaceFlameBarrel");
			TNT1 A 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "PlaceIceBarrel");
			TNT1 A 0 {
				A_GunFlash("LightDone", GFF_NOEXTCHANGE);
				A_WeaponOffset(0, 32);
				A_SetRoll(0);
				A_SetCrosshair(-1);
				A_TakeInventory("PB_LockScreenTilt", 1);
			}
			TNT1 A 0 A_JumpIfInventory("HDMRGrenadeMode", 1, "FireGrenade");
			TNT1 A 0 A_JumpIfInventory("HDMRSniperMode", 1, "ZoomIn_Sniper");

			TNT1 A 0;
			TNT1 A 0 A_StartSound("IronSights", 0);
			TNT1 A 0 A_JumpIfInventory("Zoomed", 1, "Zoomout");
			TNT1 A 0 A_StartSound("RAIL_ZM", 0);
			TNT1 A 0 A_ZoomFactor(2.5);
			H0F2 ABCDE 1;
			TNT1 A 0 {
				A_GiveInventory("Zoomed", 1);
				A_GiveInventory("ADSmode", 1);
				if (FindInventory("SniperFiringCooldown")){A_WeaponReady(WRF_NOFIRE);}
				else{A_WeaponReady(WRF_NOSECONDARY);}
			}
			Goto Ready2;
		Zoomout:
			TNT1 A 0 A_StartSound("RAIL_UZ", 0);
			TNT1 A 0 {
				A_GunFlash("LightDone", GFF_NOEXTCHANGE);
				A_ClearOverlays(-7, -7);
				A_TakeInventory("Zoomed", 1);
				A_TakeInventory("ADSmode", 1);
				A_ZoomFactor(1.0);
			}
			H0F2 EDCBA 1;
			TNT1 A 0 {
				PB_HandleCrosshair(55);
				if (FindInventory("SniperFiringCooldown")){A_WeaponReady(WRF_NOFIRE);}
				else{A_WeaponReady(WRF_NOSECONDARY);}
			}
			Goto Ready3;

		NoAmmo:
			"####" "#" 1;
			Goto Ready3;

		BarrelSmoke3:
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, 0, 0);
			TNT1 B 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -1, 0);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 0);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 0);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 1);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 2);
			TNT1 A 0 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 2);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -3, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -3, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -3, 3);

			TNT1 AAAAAAA 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 3);

			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 3);

			TNT1 AAAAAAAAAAAA 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -3, 3);

			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -3, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -2, 3);
			TNT1 AAA 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -1, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -1, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -1, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -1, 3);
			TNT1 A 1 A_FireProjectile("GunBarrelSmoke", 0, 0, -1, 3);
			Stop;

		ReloadUnloaded:
			TNT1 A 0 A_JumpIfInventory("GrabbedBarrel", 1, "IdleBarrel");
			TNT1 A 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "IdleFlameBarrel");
			TNT1 A 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "IdleIceBarrel");
			H5F4 ABCDEFGHIJKLMNOPQRSTUVWXY 0;
			H0F9 ABCDEFGHIJKLM 1 {
				if (CountInv("HDMRSniperMode") == 1) {
					A_SetWeaponSprite("H5F4");
				}
			}
			TNT1 A 0 A_TakeInventory("HasUnloadedDMR", 1);
			H0F9 NO 1 {
				if (CountInv("HDMRSniperMode") == 1) {
					A_SetWeaponSprite("H5F4");
				}
			}
			H0F9 P 1 {
				if (CountInv("HDMRSniperMode") == 1) {
					A_SetWeaponSprite("H5F4");
				}
				A_StartSound("weapons/rifle/magin", CHAN_AUTO);
			}
			H0F9 QRSTUVWXY 1 {
				if (CountInv("HDMRSniperMode") == 1) {
					A_SetWeaponSprite("H5F4");
				}
			}
			Goto FinishingReload;

		Reload:
			"####" "#" 0 A_JumpIfInventory("GrabbedBarrel", 1, "IdleBarrel");
			"####" "#" 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "IdleFlameBarrel");
			"####" "#" 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "IdleIceBarrel");
			"####" "#" 0 {
				A_ZoomFactor(1.0);
				A_TakeInventory("ADSmode", 1);
				A_TakeInventory("Zoomed", 1);
			}
			"####" "#" 0;
			"####" "#" 0 A_JumpIfInventory("DMRAmmo", 31, "Ready3");
			"####" "#" 0 {
				// Check rifle mode and if mag is already full
				if (CountInv("HDMRSniperMode") == 1 && CountInv("DMRAmmo") >= 30) {
					return ResolveState("Ready3");
				}
				else if (CountInv("HDMRSniperMode") == 0 && CountInv("DMRAmmo") >= 31){
					return ResolveState("Ready3");
				}

				if (CountInv("HDMRSniperMode") == 1 && CountInv("PB_HighCalMag") >= 2) {
					return ResolveState("ContinueReloading");
				}
				else if (CountInv("HDMRSniperMode") == 0 && CountInv("PB_HighCalMag") >= 1){
					return ResolveState("ContinueReloading");
				}
				return ResolveState(null);
			}

			Goto NoAmmo;
		ContinueReloading:
			TNT1 A 0 {
				A_TakeInventory("Zoomed", 1);
				A_TakeInventory("ADSmode", 1);
				A_ZoomFactor(1.0);
				A_GiveInventory("PB_LockScreenTilt", 1);
				A_SetCrosshair(-1);
				A_StartSound("Ironsights", CHAN_AUTO);
				A_ClearOverlays(10, 11);
			}

			H5F0 ABCDEFGHIJKLMNOPQRSTUVWXYZ 0;
			H5F1 ABCDEFGHIJKLMNOPQRSTUVWXYZ 0;
			H5F2 ABCDEFGHIJKLMNOPQRSTUVWXYZ 0;
			H5F3 ABCDEFGHIJKLMNOPQRSTUVWXYZ 0;

			TNT1 A 0 A_JumpIfInventory("HasUnloadedDMR", 1, "ReloadUnloaded");
			H0F5 ABCDEFGHIJKLMNOPQR 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F0");}
			}
			H0F5 S 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F0");}
				A_StartSound("weapons/rifle/magout", CHAN_AUTO);
			}
			H0F5 TUV 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F0");}
			}
			H0F5 W 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F0");}
				A_StartSound("weapons/rifle/magchange", CHAN_AUTO);
			}
			TNT1 A 0 {
				if (CountInv("DMRAmmo") < 2 && CountInv("HDMRSniperMode") == 0) {
					PB_SpawnCasing("EmptyHDMRMag", 38, 26, 7, frandom(0, 3.5), frandom(-7.2, -3.3), frandom(3, 7));
				}
				else if (CountInv("DMRAmmo") < 3 && CountInv("HDMRSniperMode") == 1) {
					PB_SpawnCasing("EmptyHDMRMag_Sniper", 38, 18, 7, frandom(0, 3.5), frandom(-7.2, -3.3), frandom(3, 7));
				}
			}
			H0F5 XYZ 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F0");}
			}
			TNT1 A 0 A_StartSound("Ironsights", CHAN_AUTO);
		ResumeReload:
			TNT1 A 0 A_TakeInventory("HasUnloadedDMR", 1);
			H0F6 ABC 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F1");}
			}
			H0F6 D 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F1");}
				A_StartSound("weapons/rifle/magin", CHAN_AUTO);
			}

			H0F6 EFGHIJKL 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F1");}
			}
		FinishingReload:
			H0F6 M 1 {
				A_StartSound("weapons/rifle/magslap", CHAN_AUTO);
				if (CountInv("DMRAmmo") < 1){
					A_GiveInventory("PullPBRifleBolt", 1);
					if (FindInventory("HDMRSniperMode")){PB_AmmoIntoMag("DMRAmmo", "PB_HighCalMag", 28, 2, 2);}
					else{PB_AmmoIntoMag("DMRAmmo", "PB_HighCalMag", 30, 1);}
				} else{
					if (FindInventory("HDMRSniperMode")){PB_AmmoIntoMag("DMRAmmo", "PB_HighCalMag", 30, 2, 2);}
					else{PB_AmmoIntoMag("DMRAmmo", "PB_HighCalMag", 31, 1);}
				}
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F1");}
			}
			TNT1 A 0 A_StartSound("weapons/riflemagslap", CHAN_AUTO);
			H0F6 NOPQRS 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F1");}
			}
			H0F6 TUVWXYZ 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F1");}
			}
			//goto FinishInsertBullets
			TNT1 A 0 A_JumpIfInventory("PullPBRifleBolt", 1, "LoadChamber");
			TNT1 A 0 A_JumpIfInventory("DMRAmmo", 1, "NormalReload");
		LoadChamber:
			H0F8 A 1 { A_StartSound("Ironsights", CHAN_AUTO);
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F3");}
			}
		LoadChamber2:
			H0F8 BCD 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F3");}
			}
			TNT1 A 0 A_StartSound("RIFCL_CK", CHAN_AUTO);
			H0F8 EFGHIJKLMNOPQRSTUV 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F3");}
			}

			TNT1 A 0 {A_TakeInventory("DMRWasEmpty", 1);A_TakeInventory("HasUnloadedDMR", 1);A_TakeInventory("PullPBRifleBolt");}
			Goto Ready3;
			//TNT1 A 0 A_JumpIfInventory("HDMRSniperMode",1,"InsertBulletsSniper")
		NormalReload:
			TNT1 A 0 A_JumpIfInventory("PullPBRifleBolt", 1, "LoadChamber");
			H0F7 ABCDEFG 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H5F2");}
			}
			TNT1 A 0 {A_TakeInventory("DMRWasEmpty", 1);A_TakeInventory("HasUnloadedDMR", 1);A_TakeInventory("PullPBRifleBolt");}
			Goto Ready3;
			//TNT1 A 0 A_JumpIfInventory("HDMRSniperMode",1,"InsertBulletsSniper")
			//goto FinishInsertBullets
			//Goto Upgraded_InsertBullets4

		Unload:
			TNT1 A 0 A_TakeInventory("Unloading", 1);
			TNT1 A 0 A_JumpIfInventory("HasUnloadedDMR", 1, "Ready3");
			TNT1 A 0;
			TNT1 A 0 A_JumpIfInventory("DMRAmmo", 1, 1);
			Goto Ready3;
			TNT1 A 0 {
				A_TakeInventory("Zoomed", 1);
				A_TakeInventory("ADSmode", 1);
				A_TakeInventory("Unloading", 1);
				A_ZoomFactor(1.0);
				A_GiveInventory("PB_LockScreenTilt", 1);
				A_SetCrosshair(-1);
				A_StartSound("Ironsights", CHAN_AUTO);
			}
			H96F ABCDEFGHIJKLMNOPQRSTUVWXYZ 0;
			H97F ABCDEFGHIJKLMNOPQRSTUVWXYZ 0;

			H94F ABCDEFGHIJKLMNOP 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H96F");}
			}
			H94F Q 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H96F");}
				A_StartSound("weapons/rifle/magout", CHAN_AUTO);
			}
			H94F RSTUVWXYZ 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H96F");}
			}
			H95F ABCD 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H97F");}
			}
			TNT1 A 0 A_JumpIfInventory("DMRAmmo", 1, "UnloadWithAmmo");
			H95F ABCDEFGHIJKLMN 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H97F");}
			}
			Goto RemoveBullets;
		UnloadWithAmmo:
			H95F EFGH 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H97F");}
			}
			TNT1 A 0 A_StartSound("RIFCL_CK", CHAN_AUTO);
			H95F IJKLMNOPQRSTUVWXYZ 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H97F");}
			}

		RemoveBullets:
			TNT1 A 0 A_JumpIfInventory("DMRAmmo", 1, 1);
			Goto FinishUnload;
			TNT1 A 0
			{
				A_TakeInventory("DMRAmmo", 1);
				A_GiveInventory("PB_HighCalMag", 1);
			}
			Goto RemoveBullets;

		FInishUnload:
			TNT1 A 0 A_GiveInventory("HasUnloadedDMR", 1);
			TNT1 A 0 A_TakeInventory("Unloading", 1);
			Goto Ready3;

		Spawn:
			VHFL A 0 NoDelay;
			HIFL A 10 A_PBVPFramework("VHFL");
			"####" "#" 0 A_PbvpInterpolate();
			Loop;

		FlashKicking:
			TNT1 A 0 A_JumpIfInventory("GrabbedBarrel", 1, "FlashBarrelKicking");
			TNT1 A 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "FlashBarrelKicking");
			TNT1 A 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "FlashBarrelKicking");
			TNT1 A 0 A_ClearOverlays(10, 11);
			TNT1 A 0;
			H6F0 ABCDEFGGHIJKLM 0; // HDMR - Sniper Mode

			H1F0 ABCDEFGGHIJKLM 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H6F0");}

				return A_DoPBWeaponAction();
			}
			Goto Ready3;
		FlashAirKicking:
			TNT1 A 0 A_JumpIfInventory("GrabbedBarrel", 1, "FlashBarrelAirKicking");
			TNT1 A 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "FlashBarrelAirKicking");
			TNT1 A 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "FlashBarrelAirKicking");
			TNT1 A 0 A_ClearOverlays(10, 11);
			TNT1 A 0;
			H6F0 ABCDEFGGHIJKLM 0; // HDMR - Sniper Mode
			H1F0 ABCDEFGGGGHIJKLM 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H6F0");}
				return A_DoPBWeaponAction();
			}
			Goto Ready3;
		FlashSlideKicking:
			TNT1 A 0 A_JumpIfInventory("GrabbedBarrel", 1, "FlashBarrelSlideKicking");
			TNT1 A 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "FlashBarrelSlideKicking");
			TNT1 A 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "FlashBarrelSlideKicking");
			TNT1 A 0 A_ClearOverlays(10, 11);
			TNT1 A 0;
			H6F1 ABCDEFGHIJKLMNOPQRSTUVWX 0;

			H1F1 ABCDEFGHIJKLMNOPQRSTUVWX 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H6F1");}
				return A_DoPBWeaponAction();
			}
			Goto Ready3;
		FlashSlideKickingStop:
			TNT1 A 0 A_JumpIfInventory("GrabbedBarrel", 1, "FlashBarrelSlideKickingStop");
			TNT1 A 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "FlashBarrelSlideKickingStop");
			TNT1 A 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "FlashBarrelSlideKickingStop");
			TNT1 A 0 A_ClearOverlays(10, 11);
			TNT1 A 0;
			H1F1 RSTUVWX 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetWeaponSprite("H6F1");}
				return A_DoPBWeaponAction();
			}
			Goto Ready3;
		FlashPunching:
			TNT1 A 0 A_JumpIfInventory("GrabbedBarrel", 1, "FlashBarrelPunching");
			TNT1 A 0 A_JumpIfInventory("GrabbedFlameBarrel", 1, "FlashBarrelPunching");
			TNT1 A 0 A_JumpIfInventory("GrabbedIceBarrel", 1, "FlashBarrelPunching");
			TNT1 A 0 A_ClearOverlays(10, 11);
			TNT1 A 0;
			H6F2 ABCDEFGHIJKLMN 0;
			H1F2 ABCDEFGHIJKLMN 1 {
				if (CountInv("HDMRSniperMode") == 1) {A_SetFlashWeaponSprite("H6F2");}
			}
			Stop;
	}
}
