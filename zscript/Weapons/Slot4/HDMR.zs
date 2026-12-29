// Heavy DMR (slot 4), with its magazine and pickups.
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

// The rifle's own state is kept in variables on the weapon. These tokens are for code shared with other weapons.
class RespectDMR : Inventory { Default { Inventory.MaxAmount 1; } }	// PB_RespectIfNeeded
class HasUnloadedDMR : Inventory { Default { Inventory.MaxAmount 1; } }	// UnloaderToken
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

	const SNIPER_SHOT_DELAY = 21;	// tics between sniper shots

	bool sniperMode;		// Heavy Sniper instead of DMR, switched on the weapon wheel
	bool grenadeMode;		// alt fire launches a grenade instead of aiming, switched on the weapon wheel
	bool grenadeLoaded;
	bool needsChambering;	// the magazine was empty, so the bolt still has to be pulled
	bool spareRound;		// the odd round held back while in sniper mode, which fires two at a time
	bool inspected;			// the pickup inspection has been played
	int sniperReadyTime;	// level.totaltime at which the next sniper shot is allowed

	override void AttachToOwner(Actor other)
	{
		Super.AttachToOwner(other);
		other.SetInventory("PlayerHasHDMRPermanent", 1);
		grenadeLoaded = true;
	}

	bool SniperCoolingDown()
	{
		return level.totaltime < sniperReadyTime;
	}

	// Shows another sprite in place of the current one while in sniper mode. The frame letter stays the same.
	// Sprites used here have to be listed in the RegisterSprites state.
	action void HDMR_SniperSprite(string sniperSprite)
	{
		if (invoker.sniperMode) A_SetWeaponSpriteEx(sniperSprite);
	}

	action void HDMR_ResetView()
	{
		A_WeaponOffset(0, 32);
		A_SetRoll(0);
		PB_HandleCrosshair(55);
		A_TakeInventory("PB_LockScreenTilt", 1);
	}

	action void HDMR_StopAiming()
	{
		A_TakeInventory("Zoomed", 1);
		A_ZoomFactor(1.0);
	}

	// The DMR scope: frame, ammo counter and reticle. Each part lasts one tic.
	action void HDMR_ShowReticle()
	{
		A_Overlay(-7, "ReticleCross");
		A_Overlay(-3, "ReticleFrame");
		A_Overlay(-5, "ReticleTens");
		A_Overlay(-6, "ReticleOnes");
	}

	// Fire, stop aiming or do nothing, depending on the "hold to aim" setting.
	action state HDMR_AimAction(statelabel zoomOut)
	{
		bool fire = PressingFire() && CountInv("DMRAmmo") > 0;
		if (PB_GetAimMode())
		{
			if (!PressingAltfire()) return ResolveState(zoomOut);
			if (fire) return ResolveState("Fire2");
			return A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOFIRE);
		}
		if (fire) return ResolveState("Fire");
		return A_DoPBWeaponAction(WRF_ALLOWRELOAD);
	}

	// Allows aiming, reloading and so on during the end of a shot, but ignores the state it returns.
	action void HDMR_RecoverAction()
	{
		A_DoPBWeaponAction(WRF_ALLOWRELOAD|WRF_NOPRIMARY|WRF_NOBOB);
	}

	action state HDMR_KickAction(string sniperSprite)
	{
		HDMR_SniperSprite(sniperSprite);
		return A_DoPBWeaponAction();
	}

	action void HDMR_Tracer()
	{
		if (GetCVar("PB_alttracer") >= 1)
			A_RailAttack(0, 0, 0, -1, -1, RGF_SILENT|RGF_NOPIERCING|RGF_EXPLICITANGLE, 0, "none", 0.1, 0.1, 700, 0, 1, 1.0, "Tracer_Trail", -6, 0, 0);
	}

	action void HDMR_EjectCasing()
	{
		PB_SpawnCasing("LMGCasingStandard", 26, 2, 28, frandom(-2, -1), frandom(5, 8), frandom(3, 4));
	}

	action void HDMR_ShotSound()
	{
		A_StartSound("weapons/hdmr/fire", CHAN_WEAPON);
		PB_DynamicTail("lmg", "lmg");
	}

	action void HDMR_ShotSmoke()
	{
		PB_GunSmoke_CompensatorHDMR(0, 0, 0);
		PB_MuzzleFlashEffects(0, 0, 0, "FF9D2E", true);
	}

	action void HDMR_FireRound(double spread)
	{
		HDMR_Tracer();
		PB_FireBullets("PB_762x51mm", 1, spread, 0, 0, spread);
		PB_LowAmmoSoundWarning("hdmr");
		A_TakeInventory("DMRAmmo", 1);
		A_AlertMonsters();
	}

	action void HDMR_FireSniperRound()
	{
		invoker.sniperReadyTime = level.totaltime + SNIPER_SHOT_DELAY;
		A_AlertMonsters();
		A_StartSound("weapons/rifle/sniperfire", 11);
		PB_DynamicTail("sniper", "sniper");
		HDMR_Tracer();
		A_FireProjectile("PB_762x51mmAP", frandom(-0.1, 0.1), 0, 0, 0, FPF_NOAUTOAIM, frandom(-0.1, 0.1));
		HDMR_EjectCasing();
		PB_LowAmmoSoundWarning("sniper", ammoUse: 2);
		A_TakeInventory("DMRAmmo", 2);
		A_FireProjectile("ShakeYourAssQuad", 0, 0);
	}

	States
	{
		// Never played: loads the sprites that are only set from code.
		RegisterSprites:
			NUM1 A 0; NUM2 A 0; NUM3 A 0; NUM4 A 0; NUM5 A 0; NUM6 A 0; NUM7 A 0; NUM8 A 0; NUM9 A 0;
			H3F0 A 0; H3F4 A 0; H4F4 A 0; H4F5 A 0;
			H5F0 A 0; H5F1 A 0; H5F2 A 0; H5F3 A 0; H5F4 A 0;
			H6F0 A 0; H6F1 A 0; H6F2 A 0; H96F A 0; H97F A 0;
			Stop;

		Spawn:
			VHFL A 0 NoDelay;
			HIFL A 10 A_PBVPFramework("VHFL");
			"####" "#" 0 A_PbvpInterpolate();
			Loop;

		Steady:
			TNT1 A 1;
			Goto Ready;

		////////////////////////////////////////////////////////////////////////
		// Raising and lowering
		////////////////////////////////////////////////////////////////////////

		Select:
			TNT1 A 0 {
				HDMR_ResetView();
				A_ZoomFactor(1.0);
				A_TakeInventory("HasBarrel", 1);
				A_TakeInventory("HasIceBarrel", 1);
				A_TakeInventory("HasFlameBarrel", 1);
				A_TakeInventory("GrabbedBarrel", 1);
				A_TakeInventory("GrabbedIceBarrel", 1);
				A_TakeInventory("GrabbedFlameBarrel", 1);
			}
			Goto SelectFirstPersonLegs;
		SelectContinue:
			TNT1 A 1;
			TNT1 A 0 {
				invoker.sniperReadyTime = 0;
				PB_WeapTokenSwitch("DMRSelected");
			}
			TNT1 A 1 A_Raise(120);
			Wait;

		Ready:
			TNT1 A 0 {
				invoker.sniperReadyTime = 0;
				PB_WeapTokenSwitch("DMRSelected");
			}
			TNT1 A 0 PB_RespectIfNeeded();
			Goto SelectAnimation;
		SelectAnimation:
			TNT1 A 0 {
				A_TakeInventory("Zoomed", 1);
				if (!invoker.inspected) return ResolveState("Inspect");	// the helmet animation can skip WeaponRespect
				A_StartSound("weapons/rifle/up", CHAN_AUTO);
				return ResolveState(null);
			}
			H0F0 ABCD 1 HDMR_SniperSprite("H3F0");
		Ready3:
			TNT1 A 0 {
				A_TakeInventory("PB_LockScreenTilt", 1);
				PB_HandleCrosshair(55);
				if (!invoker.inspected) return ResolveState("InspectContinue");
				if (CountInv("Zoomed")) return ResolveState("Ready2");
				return ResolveState(null);
			}
		ReallyReady:
			TNT1 A 0 A_JumpIf(invoker.needsChambering, "PullBolt");
			H0F0 E 1 {
				HDMR_SniperSprite("H3F0");
				PB_CoolDownBarrel(0, 0, 4.7);
				// The weapon doesn't refire by itself, so holding fire is handled here.
				if (invoker.sniperMode && PressingFire() && CountInv("DMRAmmo") > 0 && !invoker.SniperCoolingDown())
					return ResolveState("Fire");
				return A_DoPBWeaponAction(WRF_ALLOWRELOAD);
			}
			Loop;

		Deselect:
			TNT1 A 0 PB_jumpIfHasBarrel("PlaceBarrel", "PlaceFlameBarrel", "PlaceIceBarrel");
			TNT1 A 0 {
				HDMR_ResetView();
				HDMR_StopAiming();
				A_TakeInventory("Unloading", 1);
				invoker.sniperReadyTime = 0;
				A_StartSound("weapons/changing", CHAN_AUTO);
			}
			H0F4 ABCD 1 HDMR_SniperSprite("H3F4");
			TNT1 A 1 A_Lower(120);
			Wait;

		////////////////////////////////////////////////////////////////////////
		// Pickup inspection
		////////////////////////////////////////////////////////////////////////

		WeaponRespect:
		Inspect:
			TNT1 A 0 {
				A_SetCrosshair(-1);
				invoker.inspected = true;
				A_GiveInventory("PB_LockScreenTilt", 1);
				A_StartSound("weapons/carbine/up", CHAN_AUTO);
			}
			R5F4 ABCDEFGHIJKL 1 A_DoPBWeaponAction();
		InspectContinue:
			TNT1 A 0 {
				A_SetCrosshair(-1);
				invoker.inspected = true;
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

		////////////////////////////////////////////////////////////////////////
		// Aiming
		////////////////////////////////////////////////////////////////////////

		AltFire:
			TNT1 A 0 PB_jumpIfHasBarrel("PlaceBarrel", "PlaceFlameBarrel", "PlaceIceBarrel");
			TNT1 A 0 {
				A_GunFlash("LightDone", GFF_NOEXTCHANGE);
				A_WeaponOffset(0, 32);
				A_SetRoll(0);
				A_SetCrosshair(-1);
				A_TakeInventory("PB_LockScreenTilt", 1);
				if (invoker.grenadeMode) return ResolveState("FireGrenade");
				A_StartSound("IronSights", CHAN_AUTO);
				if (invoker.sniperMode) return CountInv("Zoomed") ? ResolveState("Zoomout_Sniper") : ResolveState("ZoomIn_Sniper");
				if (CountInv("Zoomed")) return ResolveState("Zoomout");
				A_StartSound("RAIL_ZM", CHAN_AUTO);
				A_ZoomFactor(2.5);
				return ResolveState(null);
			}
			H0F2 ABCDE 1;
			TNT1 A 0 {
				A_GiveInventory("Zoomed", 1);
				A_WeaponReady(WRF_NOSECONDARY);
			}
			Goto Ready2;
		Ready2:
			TNT1 A 0 {
				PB_CoolDownBarrel();
				if (invoker.sniperMode) return ResolveState("Ready2_Sniper");
				return ResolveState(null);
			}
			H0F2 F 1 {
				HDMR_ShowReticle();
				return HDMR_AimAction("Zoomout");
			}
			Loop;
		Zoomout:
			TNT1 A 0 {
				A_StartSound("RAIL_UZ", CHAN_AUTO);
				A_GunFlash("LightDone", GFF_NOEXTCHANGE);
				A_ClearOverlays(-7, -7);
				HDMR_StopAiming();
			}
			H0F2 EDCBA 1;
			TNT1 A 0 {
				PB_HandleCrosshair(55);
				A_WeaponReady(WRF_NOSECONDARY);
			}
			Goto Ready3;

		ZoomIn_Sniper:
			TNT1 A 0 A_ZoomFactor(5.0);
			H4F6 ABCDEF 1;
			TNT1 A 0 {
				A_GiveInventory("Zoomed", 1);
				A_WeaponReady(WRF_NOSECONDARY);
				A_Overlay(-80, "ScopePeriphery");
			}
			Goto Ready2_Sniper;
		Ready2_Sniper:
			H4F6 G 1 BRIGHT HDMR_AimAction("Zoomout_Sniper");
			Loop;
		Zoomout_Sniper:
			TNT1 A 0 {
				A_GunFlash("LightDone", GFF_NOEXTCHANGE);
				HDMR_StopAiming();
			}
			H4F7 ABCDEF 1;
			TNT1 A 0 PB_HandleCrosshair(55);
			Goto Ready3;

		// Overlays
		ScopePeriphery:
			H4F6 Z 1;
			H4F6 Z 0 A_JumpIfInventory("Zoomed", 1, "ScopePeriphery");
			Stop;
		ReticleFrame:
			M4GT A 1 BRIGHT Offset(162, 42);
			Stop;
		ReticleTens:
			NUM0 A 1 BRIGHT Offset(175, 42) A_SetWeaponSpriteEx("NUM"..(CountInv("DMRAmmo") / 10));
			Stop;
		ReticleOnes:
			NUM0 A 1 BRIGHT Offset(179, 42) A_SetWeaponSpriteEx("NUM"..(CountInv("DMRAmmo") % 10));
			Stop;
		ReticleCross:
			RETC C 1 BRIGHT Offset(135, 53);
			Stop;

		////////////////////////////////////////////////////////////////////////
		// Firing
		////////////////////////////////////////////////////////////////////////

		Fire:
			"####" "#" 0 PB_jumpIfHasBarrel("ThrowBarrel", "ThrowFlameBarrel", "ThrowIceBarrel");
			"####" "#" 0 {
				HDMR_ResetView();
				if (CountInv("Zoomed")) return ResolveState("Fire2");
				if (invoker.sniperMode) return ResolveState("Fire_Sniper");
				return PB_jumpIfNoAmmo("DryFire");
			}
			TNT1 A 0 {
				PB_IncrementHeat();
				PB_FireOffset();
			}
			H0F1 A 1 BRIGHT {
				A_Overlay(-40, "BiggerMuzzleFlash");
				HDMR_ShotSound();
				HDMR_EjectCasing();
				HDMR_FireRound(1);
				HDMR_ShotSmoke();
				A_FireProjectile("YellowFlareSpawn", 0, 0);
				A_ZoomFactor(0.98);
				HDMR_RecoverAction();
				A_GunFlash();
				PB_WeaponRecoil(-0.36, -0.02);
			}
			H0F1 B 1 BRIGHT {
				A_ZoomFactor(0.99);
				HDMR_RecoverAction();
				PB_WeaponRecoil(-0.36, -0.02);
			}
			H0F1 C 1 {
				A_ZoomFactor(1.0);
				HDMR_RecoverAction();
			}
			H0F1 DE 1 HDMR_RecoverAction();
			TNT1 A 0 PB_ReFire();
			Goto Ready3;

		// While aiming
		Fire2:
			"####" "#" 0 {
				A_WeaponOffset(0, 32);
				A_SetCrosshair(-1);
				if (invoker.sniperMode) return ResolveState("Fire2_Sniper");
				return PB_jumpIfNoAmmo("DryFire");
			}
			TNT1 A 0 PB_FireOffset();
			H0F3 A 1 BRIGHT {
				PB_IncrementHeat();
				HDMR_ShowReticle();
				HDMR_ShotSound();
				HDMR_EjectCasing();
				HDMR_ShotSmoke();
				HDMR_FireRound(0.1);
				A_FireProjectile("YellowFlareSpawn", 0, 0);
				A_ZoomFactor(2.485);
				PB_WeaponRecoil(-0.2, -0.02);
			}
			H0F3 B 1 BRIGHT {
				HDMR_ShowReticle();
				A_ZoomFactor(2.49);
				PB_WeaponRecoil(-0.2, -0.02);
			}
			H0F3 C 1 {
				HDMR_ShowReticle();
				A_ZoomFactor(2.5);
			}
			H0F3 D 1 HDMR_ShowReticle();
			H0F2 F 1 {
				HDMR_ShowReticle();
				bool holdToAim = PB_GetAimMode();
				if (holdToAim ? JustReleased(BT_ALTATTACK) : PressingAltfire())
					return ResolveState("Zoomout");
				if (JustPressed(BT_ATTACK) && (!holdToAim || PressingAltfire()))
					return ResolveState("Fire2");
				return ResolveState(null);
			}
			Goto Ready2;

		Fire_Sniper:
			"####" "#" 0 A_JumpIf(invoker.SniperCoolingDown(), "Ready3");
			"####" "#" 0 PB_jumpIfNoAmmo("DryFire", 2);
			TNT1 A 0 PB_IncrementHeat();
			H4F8 A 1 BRIGHT {
				A_Overlay(-40, "BiggestMuzzleFlash");
				HDMR_FireSniperRound();
				PB_GunSmoke_Sniper(0, 0, 0);
				PB_MuzzleFlashEffects(0, 0, 0, "FF9D2E", true);
				A_FireProjectile("YellowFlareSpawn", 0, 0);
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

		// While aiming
		Fire2_Sniper:
			"####" "#" 0 A_JumpIf(invoker.SniperCoolingDown(), "Fire2_Cooldown");
			"####" "#" 0 PB_jumpIfNoAmmo("DryFire", 2);
			H4F6 G 1 BRIGHT HDMR_FireSniperRound();
			H4F6 G 1 BRIGHT Offset(0, 34) PB_WeaponRecoil(-2.65, -0.22);
			H4F6 G 1 BRIGHT Offset(0, 36);
			H4F6 G 1 BRIGHT Offset(0, 34);
			H4F6 G 1 BRIGHT Offset(0, 32);
			Goto Ready2;
		Fire2_Cooldown:
			H4F6 G 1 BRIGHT;
			Goto Ready2;

		DryFire:
			"####" "#" 0 A_StartSound("weapons/empty", CHAN_AUTO);
			Goto Reload;
		NoAmmo:
			"####" "#" 1;
			Goto Ready3;

		// Overlays. Every flash picks its frames at random.
		BiggerMuzzleFlash:
			MZ00 A 1 BRIGHT A_SetWeaponFrame(random[HDMRFlash](0, 1));	// A or B
			MZ00 C 1 BRIGHT A_SetWeaponFrame(random[HDMRFlash](2, 7));	// C to H
			Stop;
		BiggestMuzzleFlash:
			MZ00 C 1 BRIGHT A_SetWeaponFrame(random[HDMRFlash](2, 7));	// C to H
			TNT1 A 0 A_Jump(128, "BiggestMuzzleFlashAlt");
			MZ00 JK 1 BRIGHT;
			Stop;
		BiggestMuzzleFlashAlt:
			MZ00 IL 1 BRIGHT;
			Stop;
		GrenadeMuzzleFlash:
			TNT1 A 0 A_Jump(128, "GrenadeMuzzleFlashAlt");
			MZ01 ABC 1 BRIGHT;
			Stop;
		GrenadeMuzzleFlashAlt:
			MZ01 DEF 1 BRIGHT;
			Stop;

		////////////////////////////////////////////////////////////////////////
		// Under-barrel grenade launcher
		////////////////////////////////////////////////////////////////////////

		FireGrenade:
			H0F0 E 1 {
				HDMR_SniperSprite("H4F4");
				A_WeaponOffset(0, 32);
				A_SetRoll(0);
				A_TakeInventory("PB_LockScreenTilt", 1);
			}
			TNT1 A 0 {
				if (!invoker.grenadeLoaded) return ResolveState("ReloadGrenade");
				invoker.grenadeLoaded = false;
				A_AlertMonsters();
				A_StartSound("RFGLLCH", CHAN_BODY);
				A_Overlay(-40, "GrenadeMuzzleFlash");
				A_ZoomFactor(1.0);
				A_FireProjectile("ShakeYourAss", 0, 0);
				A_FireProjectile("YellowFlareSpawn", 0, 0);
				A_FireProjectile("PB_FragGrenade", 0, 0);
				PB_GunSmoke_Launcher(0, 0, -3);
				for (int i = 0; i < 6; i++)
					A_FireProjectile("ShotgunParticles", random(-16, 16), 0, -1, random(-9, 9));
				return ResolveState(null);
			}
			H1F3 AB 1 BRIGHT HDMR_SniperSprite("H4F4");
			H1F3 CDEFG 1 HDMR_SniperSprite("H4F4");
		ReloadGrenade:
			TNT1 A 0 A_JumpIfInventory("PB_RocketAmmo", 1, "InsertGrenade");
			TNT1 A 0 A_StartSound("weapons/empty", CHAN_AUTO);
			Goto Ready3;
		InsertGrenade:
			H0F0 E 1 {
				HDMR_SniperSprite("H4F4");
				HDMR_StopAiming();
				A_TakeInventory("PB_RocketAmmo", 1);
				A_StartSound("Ironsights", CHAN_AUTO);
			}
			H1F3 HIJKLMNOPQ 1 HDMR_SniperSprite("H4F4");
			TNT1 A 0 {
				for (int i = 0; i < 4; i++)
					A_FireProjectile("SmokeSpawner", 4, 0, 0, 2);
				PB_SpawnCasing("EmptyGrenadeBrass", 28, -2, 38.25, frandom(-1, 0), 0, -1);
				A_StartSound("Weapons/GrenadeOpen", CHAN_AUTO);
			}
			H1F3 RSTUVWX 1 HDMR_SniperSprite("H4F4");
			TNT1 A 0 {
				invoker.grenadeLoaded = true;
				A_StartSound("Weapons/GrenadeLoad", CHAN_AUTO);
			}
			H1F3 YZ 1 HDMR_SniperSprite("H4F4");
			H1F4 ABCDE 1 HDMR_SniperSprite("H4F5");
			TNT1 A 0 A_StartSound("LMGCLK", CHAN_AUTO);
			H1F4 FGHIJKLMNOPQRSTUV 1 HDMR_SniperSprite("H4F5");
			TNT1 A 0 PB_ReFire("FireGrenade");
			Goto Ready3;

		////////////////////////////////////////////////////////////////////////
		// Mode switching. The weapon wheel gives the Select... token of the chosen mode.
		////////////////////////////////////////////////////////////////////////

		WeaponSpecial:
			TNT1 A 0 PB_jumpIfHasBarrel("IdleBarrel", "IdleFlameBarrel", "IdleIceBarrel");
			TNT1 A 0 {
				bool switchMode = CountInv("SelectHDMRMode");
				bool switchGrenade = CountInv("SelectHDMRGrenade");
				A_TakeInventory("GoWeaponSpecialAbility", 1);
				A_TakeInventory("SelectHDMRMode", 1);
				A_TakeInventory("SelectHDMRGrenade", 1);
				A_GiveInventory("PB_LockScreenTilt", 1);
				PB_HandleCrosshair(55);
				HDMR_StopAiming();
				invoker.sniperReadyTime = 0;
				if (switchMode) return invoker.sniperMode ? ResolveState("SwitchToDMR") : ResolveState("SwitchToSniper");
				if (switchGrenade)
				{
					invoker.grenadeMode = !invoker.grenadeMode;
					A_Print(invoker.grenadeMode ? "$PB_HDMRGRN" : "$PB_HDMRAIM");
					A_StartSound("LIGHTON", CHAN_AUTO);
					A_ClearOverlays(-80, -80);
				}
				return ResolveState(null);
			}
			Goto Ready3;

		SwitchToSniper:
			TNT1 A 0 {
				A_Print("$PB_HDMRSNP");
				A_StartSound("Ironsights", CHAN_AUTO);
				invoker.sniperMode = true;
				if (CountInv("DMRAmmo") % 2 == 1)
				{
					A_TakeInventory("DMRAmmo", 1);
					invoker.spareRound = true;
				}
				PB_AmmoIntoMag("DMRAmmo", "PB_HighCalMag", 30, 1);
			}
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
			H2F3 RSTUVWXYZ 1;
			H2F4 AB 1;
			Goto Ready3;

		SwitchToDMR:
			TNT1 A 0 {
				A_Print("$PB_HDMRDMR");
				A_StartSound("Ironsights", CHAN_AUTO);
				invoker.sniperMode = false;
				if (invoker.spareRound)
				{
					A_GiveInventory("DMRAmmo", 1);
					invoker.spareRound = false;
				}
				PB_AmmoIntoMag("DMRAmmo", "PB_HighCalMag", 30, 1);
			}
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
			H4F3 RSTUVWXYZ 1;
			Goto Ready3;

		////////////////////////////////////////////////////////////////////////
		// Reloading
		////////////////////////////////////////////////////////////////////////

		Reload:
			"####" "#" 0 PB_jumpIfHasBarrel("IdleBarrel", "IdleFlameBarrel", "IdleIceBarrel");
			"####" "#" 0 {
				HDMR_StopAiming();
				if (CountInv("DMRAmmo") >= (invoker.sniperMode ? 30 : 31)) return ResolveState("Ready3");
				if (CountInv("PB_HighCalMag") < (invoker.sniperMode ? 2 : 1)) return ResolveState("NoAmmo");
				A_GiveInventory("PB_LockScreenTilt", 1);
				A_SetCrosshair(-1);
				A_StartSound("Ironsights", CHAN_AUTO);
				if (CountInv("HasUnloadedDMR")) return ResolveState("ReloadUnloaded");
				return ResolveState(null);
			}
			H0F5 ABCDEFGHIJKLMNOPQR 1 HDMR_SniperSprite("H5F0");
			H0F5 S 1 {
				HDMR_SniperSprite("H5F0");
				A_StartSound("weapons/rifle/magout", CHAN_AUTO);
			}
			H0F5 TUV 1 HDMR_SniperSprite("H5F0");
			H0F5 W 1 {
				HDMR_SniperSprite("H5F0");
				A_StartSound("weapons/rifle/magchange", CHAN_AUTO);
			}
			TNT1 A 0 {
				// Only an empty magazine is thrown away.
				if (!invoker.sniperMode && CountInv("DMRAmmo") < 2)
					PB_SpawnCasing("EmptyHDMRMag", 38, 26, 7, frandom(0, 3.5), frandom(-7.2, -3.3), frandom(3, 7));
				else if (invoker.sniperMode && CountInv("DMRAmmo") < 3)
					PB_SpawnCasing("EmptyHDMRMag_Sniper", 38, 18, 7, frandom(0, 3.5), frandom(-7.2, -3.3), frandom(3, 7));
			}
			H0F5 XYZ 1 HDMR_SniperSprite("H5F0");
			TNT1 A 0 A_StartSound("Ironsights", CHAN_AUTO);
			H0F6 ABC 1 HDMR_SniperSprite("H5F1");
			H0F6 D 1 {
				HDMR_SniperSprite("H5F1");
				A_StartSound("weapons/rifle/magin", CHAN_AUTO);
			}
			H0F6 EFGHIJKL 1 HDMR_SniperSprite("H5F1");
		FillMagazine:
			H0F6 M 1 {
				HDMR_SniperSprite("H5F1");
				A_StartSound("weapons/rifle/magslap", CHAN_AUTO);
				if (CountInv("DMRAmmo") < 1) invoker.needsChambering = true;

				// A round left in the chamber fits on top of a full magazine.
				bool empty = CountInv("DMRAmmo") < 1;
				if (invoker.sniperMode) PB_AmmoIntoMag("DMRAmmo", "PB_HighCalMag", empty ? 28 : 30, 2, 2);
				else PB_AmmoIntoMag("DMRAmmo", "PB_HighCalMag", empty ? 30 : 31, 1);
			}
			TNT1 A 0 A_StartSound("weapons/riflemagslap", CHAN_AUTO);
			H0F6 NOPQRSTUVWXYZ 1 HDMR_SniperSprite("H5F1");
			TNT1 A 0 A_JumpIf(invoker.needsChambering, "LoadChamber");
			H0F7 ABCDEFG 1 HDMR_SniperSprite("H5F2");
			Goto Ready3;

		LoadChamber:
			H0F8 A 1 {
				HDMR_SniperSprite("H5F3");
				A_StartSound("Ironsights", CHAN_AUTO);
			}
		PullBolt:
			H0F8 BCD 1 HDMR_SniperSprite("H5F3");
			TNT1 A 0 A_StartSound("RIFCL_CK", CHAN_AUTO);
			H0F8 EFGHIJKLMNOPQRSTUV 1 HDMR_SniperSprite("H5F3");
			TNT1 A 0 {
				invoker.needsChambering = false;
				A_TakeInventory("HasUnloadedDMR", 1);
			}
			Goto Ready3;

		ReloadUnloaded:
			H0F9 ABCDEFGHIJKLM 1 HDMR_SniperSprite("H5F4");
			TNT1 A 0 A_TakeInventory("HasUnloadedDMR", 1);
			H0F9 NO 1 HDMR_SniperSprite("H5F4");
			H0F9 P 1 {
				HDMR_SniperSprite("H5F4");
				A_StartSound("weapons/rifle/magin", CHAN_AUTO);
			}
			H0F9 QRSTUVWXY 1 HDMR_SniperSprite("H5F4");
			Goto FillMagazine;

		Unload:
			TNT1 A 0 {
				A_TakeInventory("Unloading", 1);
				if (CountInv("HasUnloadedDMR") || !CountInv("DMRAmmo")) return ResolveState("Ready3");
				HDMR_StopAiming();
				A_GiveInventory("PB_LockScreenTilt", 1);
				A_SetCrosshair(-1);
				A_StartSound("Ironsights", CHAN_AUTO);
				return ResolveState(null);
			}
			H94F ABCDEFGHIJKLMNOP 1 HDMR_SniperSprite("H96F");
			H94F Q 1 {
				HDMR_SniperSprite("H96F");
				A_StartSound("weapons/rifle/magout", CHAN_AUTO);
			}
			H94F RSTUVWXYZ 1 HDMR_SniperSprite("H96F");
			H95F ABCDEFGH 1 HDMR_SniperSprite("H97F");
			TNT1 A 0 A_StartSound("RIFCL_CK", CHAN_AUTO);
			H95F IJKLMNOPQRSTUVWXYZ 1 HDMR_SniperSprite("H97F");
			TNT1 A 0 {
				PB_UnloadMag("DMRAmmo", "PB_HighCalMag", 1);
				A_GiveInventory("HasUnloadedDMR", 1);
				A_TakeInventory("Unloading", 1);
			}
			Goto Ready3;

		////////////////////////////////////////////////////////////////////////
		// Kicks and melee
		////////////////////////////////////////////////////////////////////////

		FlashKicking:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelKicking", "FlashBarrelKicking", "FlashBarrelKicking");
			H1F0 ABCDEFGGHIJKLM 1 HDMR_KickAction("H6F0");
			Goto Ready3;
		FlashAirKicking:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelAirKicking", "FlashBarrelAirKicking", "FlashBarrelAirKicking");
			H1F0 ABCDEFGGGGHIJKLM 1 HDMR_KickAction("H6F0");
			Goto Ready3;
		FlashSlideKicking:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelSlideKicking", "FlashBarrelSlideKicking", "FlashBarrelSlideKicking");
			H1F1 ABCDEFGHIJKLMNOPQRSTUVWX 1 HDMR_KickAction("H6F1");
			Goto Ready3;
		FlashSlideKickingStop:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelSlideKickingStop", "FlashBarrelSlideKickingStop", "FlashBarrelSlideKickingStop");
			H1F1 RSTUVWX 1 HDMR_KickAction("H6F1");
			Goto Ready3;
		FlashPunching:
			TNT1 A 0 PB_jumpIfHasBarrel("FlashBarrelPunching", "FlashBarrelPunching", "FlashBarrelPunching");
			H1F2 ABCDEFGHIJKLMN 1 HDMR_SniperSprite("H6F2");
			Stop;
	}
}
