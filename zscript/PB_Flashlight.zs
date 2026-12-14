/* Flashlight++, an extended version of Flashlight+ with extra customizability.
Copyright (C) 2024  generic name guy

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU Lesser General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>. */

// Modified version of Flashlight++, available at https://forum.zdoom.org/viewtopic.php?t=75585
// Adapted for Project Brutality by generic name guy


// Light
class PB_FPP_Light : Spotlight
{
	Default 
	{
		+NOINTERACTION;
		// +DYNAMICLIGHT.ATTENUATE;
	}
	
	PlayerPawn toFollow;
	
	Vector3 offset;
	color baseColor;
	double baseInnerAngle, baseOuterAngle;
	
	// The light reaches intensity * 2 units, so reach in metres = intensity / 16 (32 units = 1 m).
	const spIntensity = 300.0;
	const spInnerAngle = 0.0;
	const spOuterAngle = 60.0;
	const beamSpillColor = 0x8086A3;
	
	const sp2Intensity = 584.0;
	const sp2InnerAngle = 10.0;
	const sp2OuterAngle = 30.0;
	const beamColor = 0xEBEBEB;
	
	
	//This is run whenever the flashlight is turned on.
	PB_FPP_Light Init(PlayerPawn p, bool second)
	{
		toFollow = p;
		
		if(second)
			baseColor = beamColor;
		else
			baseColor = beamSpillColor;
		
		args[0] = baseColor.r;
		args[1] = baseColor.g;
		args[2] = baseColor.b;
		args[3] = second ? sp2Intensity : spIntensity;
		
		baseInnerAngle = second ? sp2InnerAngle : spInnerAngle;
		baseOuterAngle = second ? sp2OuterAngle : spOuterAngle;
		SpotInnerAngle = baseInnerAngle;
		SpotOuterAngle = baseOuterAngle;
		
		// Your own light sits next to your eyes, so the walls already hide nearly everything it would shadow.
		// Skipping the shadows saves a test per lit pixel and per lit sprite. Other players' lights keep
		// them, or they would shine through walls. Differs per client, so only use this for rendering.
		bNoShadowmap = (p.player == players[consoleplayer]);
        
		offset = (-5, toFollow.radius -2, (toFollow.height / 10) - 5);
		
		return self;
	}
	
	// Scales are 0.0 - 1.0, noise is added equally to each color channel.
	void ApplyScale(double colorScale, double coneScale, double noise = 0.0)
	{
		args[0] = baseColor.r * colorScale + noise;
		args[1] = baseColor.g * colorScale + noise;
		args[2] = baseColor.b * colorScale + noise;
		
		// The cone narrows by up to 10 degrees. Don't go negative.
		double shrink = 10.0 * (1.0 - coneScale);
		SpotInnerAngle = max(baseInnerAngle - shrink, 0.0);
		SpotOuterAngle = max(baseOuterAngle - shrink, 0.0);
	}
	
	// DynamicLight.Tick is empty, so there is no need to call super.
	override void Tick() 
	{
		if(!toFollow)
		{
			Destroy();
			return;
		}
		
		// The pawn has no player while morphed, so wait instead of destroying the light.
		if(!toFollow.player)
			return;
		
		// No roll, the cone is round.
		angle = toFollow.angle - 1.5;
		pitch = toFollow.pitch;
		
		SetOrigin(toFollow.pos + (RotateVector((offset.x, offset.y * cos(toFollow.Pitch)), toFollow.angle - 90.0), toFollow.player.viewheight + offset.z + (offset.y * -sin(toFollow.Pitch))), true);
	}
}

// Holder
class PB_FPP_Holder : Inventory 
{
	PB_FPP_Light light1;
	PB_FPP_Light light2;
	bool on, flOutOfBatteryPenalty;
	
	double flashlightCharge;
	
	const flashlightChargeMax = 100.0;
	
	//100 / 0.8333 = 120 seconds, not exact but you can't tell
	const flashlightDrainTime = 0.8333 / float(ticrate); 
	
	//100 / 25.0 = 4 seconds
	const flashlightChargeTime = 25.0 / float(ticrate);
	
	//100 / 12.5 = 8 seconds
	const flashlightChargeTimeSlow = 12.5 / float(ticrate);
	
	double SimpleSpline(double value)
	{
		double valueSquared = value ** 2;
		
		// Nice little ease-in, ease-out spline-like curve
		return (3 * valueSquared - 2 * valueSquared * value);
	}
	
	override void DoEffect()
	{
		Super.DoEffect();
		
		if(!on)
		{
			if(flashlightCharge < flashlightChargeMax && owner.health > 0)
			{
				flashlightCharge = min(flashlightCharge + (flOutOfBatteryPenalty ? flashlightChargeTimeSlow : flashlightChargeTime), flashlightChargeMax);
				
				if(flashlightCharge >= flashlightChargeMax)
					flOutOfBatteryPenalty = false;
			}
			return;
		}
		
		flashlightCharge -= flashlightDrainTime;
		
		if(flashlightCharge <= 0)
		{
			Disable();
			flOutOfBatteryPenalty = true;
			
			owner.A_StartSound("PLSOFF", CHAN_AUTO);
			owner.A_StartSound("BEPBEP", CHAN_AUTO);
			owner.A_StartSound("weapons/plasma/fancybutton", CHAN_AUTO);
			return;
		}
		
		// Above this the lights stay at the full brightness set by their Init. Charge only
		// goes up while the lights are off, so they never have to be restored from here.
		if(flashlightCharge > 10.0 || !light1 || !light2)
			return;
		
		//adapted from half-life 2, available at https://github.com/ValveSoftware/source-sdk-2013/blob/0d8dceea4310fde5706b3ce1c70609d72a38efdf/sp/src/game/client/flashlighteffect.cpp#L273

		//Source SDK Copyright(c) Valve Corp.

		double flScale = (flashlightCharge <= 4.5) ? SimpleSpline(flashlightCharge / 4.5) : 1.0;
		double flColorScale = flScale;
		double flNoise = 0.0;
		
		if(flScale < 0.35)
		{
			// HL2 uses seconds and radians: cos(t * 6) * sin(t * 15)
			double flTime = gametic / double(TICRATE);
			double flFlicker = cos(flTime * 343.775) * sin(flTime * 859.437);
			
			if(flFlicker <= 0.25 || flFlicker >= 0.75)
				flColorScale = 0.0; // Off
		}
		else
		{
			flNoise = 1.5 * frandom(-1.0, 1.0);
		}
		
		light1.ApplyScale(flColorScale, flScale, flNoise);
		light2.ApplyScale(flColorScale, flScale, flNoise);
	}
	
	void Enable()
	{
		PlayerPawn pp = PlayerPawn(owner);
		if(pp)
		{
			if(light1)
				light1.destroy();
			
			light1 = PB_FPP_Light(owner.Spawn("PB_FPP_Light")).Init(pp, false);
			
			if(light2)
				light2.destroy();
			
			light2 = PB_FPP_Light(owner.Spawn("PB_FPP_Light")).Init(pp, true);
		}
		on = true;
	}
	
	void Disable()
	{
		if(light1) {
			light1.destroy();
			light1 = null;
		}
		
		if(light2) {
			light2.destroy();
			light2 = null;
		}
		
		on = false;
	}
	
	PB_FPP_Holder Init()
	{
		light1 = null;
		light2 = null;
		on = false;
		flashlightCharge = flashlightChargeMax;
		return self;
	}
	
	//ProydohaRupert code
    void PlayFlashlightToggleSound(bool toggleOn)
	{
		if(toggleOn) 
			owner.A_StartSound("PB/FlashlightOn", CHAN_AUTO);
		else 
			owner.A_StartSound("PB/FlashlightOff", CHAN_AUTO);
	}
	
	void ToggleFlashlight()
	{
		if(owner.health > 0)
		{
			if(on) {
				Disable();
				PlayFlashlightToggleSound(false);
			}
			else if(flashlightCharge > 0 && flOutOfBatteryPenalty == false) {
				Enable();
				PlayFlashlightToggleSound(true);
			}
		}
	}
	
	void FixState()
	{
		if(!owner)
			destroy();
		
		else
		{
			if(on)
				Enable();
			else
				Disable();
		}
	}
}

// Handler
extend class PB_EventHandler
{
	PB_FPP_Holder setupFlashlightHolder(PlayerPawn p)
	{
		PB_FPP_Holder holder = PB_FPP_Holder(p.GiveInventoryType("PB_FPP_Holder"));
		holder.Init();
		return holder;
	}
}
