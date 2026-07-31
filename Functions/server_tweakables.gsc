PopulateServerTweakables(menu)
{
    switch(menu)
    {
        case "Server Tweakables":
            MenuPerks = [];
            perks = GetArrayKeys(level._custom_perks);

            for(a = 0; a < perks.size; a++)
                array::add(MenuPerks, perks[a], 0);

            self addMenu(menu);
                //Alphabetical. Edit Power-Ups now lives in the Power-Up Menu, with the power-ups.
                self addOptIncSlider("Clip Size Multiplier", ::ServerSetClipSizeMultiplier, 1, 1, 10, 1);
                self addOpt("Edit Pack 'a' Punch", ::newMenu, "Edit Pack 'a' Punch");
                self addOptBool(level.FastRoundIntermission, "Fast Round Intermission", ::ToggleFastRoundIntermission);
                self addOptBool(level.headshots_only, "Headshots Only", ::headshots_only);
                self addOptIncSlider("Last Stand Bleedout Time", ::ServerSetLastandTime, 0, GetDvarInt("player_lastStandBleedoutTime"), 1000, 1);
                self addOptBool(level.ServerMaxAmmoClips, "Max Ammo Powerups Fill Clips", ::ServerMaxAmmoClips);
                self addOptIncSlider("Player Perk Limit", ::SetPlayerPerkLimit, 0, 0, MenuPerks.size, 1);
                self addOptIncSlider("Player Weapon Limit", ::SetPlayerWeaponLimit, 2, 2, 15, 1);
                self addOptIncSlider("Revive Trigger Radius", ::ServerSetReviveRadius, 0, GetDvarInt("revive_trigger_radius"), 1000, 25);
                self addOptBool(level.ShootToRevive, "Shoot To Revive", ::ShootToRevive);
                self addOptBool(level.UpgradeWeaponWallbuys, "Upgrade Weapon Wallbuys", ::ServerUpgradeWeaponWallbuys);
                self addOptBool(level.NoVisualRecoil, "Visual Recoil Off (Experimental)", ::VisualRecoil);

            break;
        
        case "Edit Power-Ups":
            powerups = GetArrayKeys(level.zombie_include_powerups);

            self addMenu(menu);
                self addOptBool(level.DisablePowerups, "Disable Power-Ups", ::DisablePowerups);
                self addOptBool(level.IncreasedDropRate, "Increased Power-Up Drop Rate", ::ToggleIncreasedDropRate);
                self addOptBool(level.PowerupsNeverLeave, "Power-Ups Never Leave", ::PowerupsNeverLeave);
                self addOpt("");

                for(a = 0; a < powerups.size; a++)
                {
                    if(!IsDefined(powerups[a]) || !IsDefined(level.zombie_powerups[powerups[a]].func_should_drop_with_regular_powerups) || !IsFunctionPtr(level.zombie_powerups[powerups[a]].func_should_drop_with_regular_powerups))
                        continue;
                    
                    self addOptBool([[ level.zombie_powerups[powerups[a]].func_should_drop_with_regular_powerups ]](), ReturnPowerupName(powerups[a]), ::SetPowerUpState, powerups[a]);
                }
            break;
        
        case "Edit Pack 'a' Punch":
            self addMenu(menu);
                self addOptIncSlider("Camo Index", ::SetPackCamoIndex, 0, level.pack_a_punch_camo_index, 138, 1);
                self addOpt("Pack 'a' Punch Price", ::NumberPad, ::EditPackAPunchPrice);
                self addOpt("Repack 'a' Punch Price", ::NumberPad, ::EditRepackAPunchPrice);
            break;
    }
}

SetPowerUpState(powerup)
{
    if(!IsDefined(powerup) || !IsDefined(level.zombie_powerups[powerup].func_should_drop_with_regular_powerups) || !IsFunctionPtr(level.zombie_powerups[powerup].func_should_drop_with_regular_powerups))
        return;
    
    if(GetActivePowerUpCount() < 2 && Is_True([[ level.zombie_powerups[powerup].func_should_drop_with_regular_powerups ]]()))
        return self iPrintlnBold("^1ERROR: ^7At Least One Power-Up Must Be Enabled");
    
    level.zombie_powerups[powerup].func_should_drop_with_regular_powerups = Is_True([[ level.zombie_powerups[powerup].func_should_drop_with_regular_powerups ]]()) ? zm_powerups::func_should_never_drop : zm_powerups::func_should_always_drop;
}

GetActivePowerUpCount()
{
    index = 0;
    powerups = GetArrayKeys(level.zombie_include_powerups);

    for(a = 0; a < powerups.size; a++)
    {
        if(!IsDefined(powerups[a]))
            continue;
        
        if(Is_True([[ level.zombie_powerups[powerups[a]].func_should_drop_with_regular_powerups ]]()))
            index++;
    }

    return index;
}

SetPackCamoIndex(index)
{
    level.pack_a_punch_camo_index = index;
}

//The limit is read through an optional hook, and the LEVEL one is the right place for it -- it
//covers every player including ones who connect later. This used to write a PER-PLAYER hook, and
//only onto players that already had one, which on a stock map is nobody: the slider moved and
//nothing happened at all. Writing the per-player hook instead would be worse than useless, because
//the only players who ever have one are the ones a map script owns mid-effect (Shadows Of Evil's
//beast mode holds a whole beast loadout against a limit of 16) and overwriting theirs mid-effect
//puts them over the limit, which is the state stock confiscates everything for.
SetPlayerWeaponLimit(limit)
{
    level.CustomPlayerWeaponLimit = limit;
    level.additionalprimaryweapon_limit = limit;
    level.get_player_weapon_limit = ::GetPlayerWeaponLimit;
}

//Computed, not a stored number. A hook on the player REPLACES the game's whole limit calculation,
//Mule Kick's bonus included -- returning a flat value would quietly make that perk do nothing.
GetPlayerWeaponLimit(player)
{
    if(!IsDefined(player) || !IsPlayer(player))
        player = self;

    limit = IsDefined(level.CustomPlayerWeaponLimit) ? level.CustomPlayerWeaponLimit : 2;

    if(!IsDefined(player) || !IsPlayer(player))
        return limit;

    //Mule Kick and nothing else. There is deliberately NO extra slot for the emptied spawn pistol:
    //an earlier version granted one, and the result was players walking around with four guns.
    //The spawn loadout is what got fixed instead -- it no longer hands out a second weapon, so the
    //dead pistol sits in the throwaway slot exactly like the starting pistol does in a normal game.
    if(player HasPerk("specialty_additionalprimaryweapon"))
        limit++;

    return limit;
}

SetPlayerPerkLimit(limit)
{
    level.CustomPerkLimit = limit;
    level.perk_purchase_limit = limit;
    level.get_player_perk_purchase_limit = ::GetPlayerPerkLimit;
}

GetPlayerPerkLimit(player)
{
    return level.CustomPerkLimit;
}

ServerSetClipSizeMultiplier(multiplier)
{
    SetDvar("player_clipSizeMultiplier", multiplier);
}

ServerSetReviveRadius(radius)
{
    SetDvar("revive_trigger_radius", radius);
}

ServerSetLastandTime(time)
{
    SetDvar("player_lastStandBleedoutTime", time);
}

//This used to read level.zombie_vars unguarded and compare a float for exact equality, so the
//checkbox never reflected the real state. Worse, turning it back off wrote level.roundIntermissionTime
//straight in -- and if that was undefined(it's only set in DefineMenuArrays) the between-round timer
//became undefined, which breaks the round transition. It now tracks its own flag with a safe fallback.
//Menu wrapper, same deal as ToggleIncreasedDropRate: flips the live setting and writes the same
//answer into the Startup Preset, so the two rows can never disagree.
ToggleFastRoundIntermission()
{
    wanted = !Is_True(level.FastRoundIntermission);

    self FastRoundIntermission();

    self.PresetFastRounds = wanted;
    self SavePresetVars();
}

FastRoundIntermission()
{
    if(!IsDefined(level.zombie_vars))
        return self iPrintlnBold("^1ERROR: ^7Round Timing Isn't Available On This Map");

    if(!IsDefined(level.roundIntermissionTime) || level.roundIntermissionTime <= 0.1)
        level.roundIntermissionTime = 10;

    level.FastRoundIntermission = BoolVar(level.FastRoundIntermission);
    level.zombie_vars["zombie_between_round_time"] = Is_True(level.FastRoundIntermission) ? 0.1 : level.roundIntermissionTime;
}

ServerUpgradeWeaponWallbuys()
{
    level.UpgradeWeaponWallbuys = BoolVar(level.UpgradeWeaponWallbuys);

    if(Is_True(level.UpgradeWeaponWallbuys))
    {
        if(IsDefined(level.wallbuy_should_upgrade_weapon_override))
            level.saved_wallbuy_should_upgrade_weapon_override = level.wallbuy_should_upgrade_weapon_override;
        
        level.wallbuy_should_upgrade_weapon_override = ::wallbuy_should_upgrade_weapon_override;
    }
    else
    {
        level.wallbuy_should_upgrade_weapon_override = IsDefined(level.saved_wallbuy_should_upgrade_weapon_override) ? level.saved_wallbuy_should_upgrade_weapon_override : undefined;
    }
}

ServerMaxAmmoClips()
{
    level.ServerMaxAmmoClips = BoolVar(level.ServerMaxAmmoClips);

    if(Is_True(level.ServerMaxAmmoClips))
    {
        level thread WatchForMaxAmmo();
    }
    else
    {
        level.WatchForMaxAmmo = undefined;
        level notify("EndMaxAmmoMonitor");
    }
}

//Menu wrapper for the live toggle. Flips it AND writes the same answer into the Startup Preset, so
//the row in the Power-Up Menu and the row in the Startup Preset can never end up disagreeing about
//whether this is on. Turning it off mid-match therefore also stops it coming back next match, which
//is what "off" ought to mean.
ToggleIncreasedDropRate()
{
    wanted = !Is_True(level.IncreasedDropRate);

    self thread IncreasedDropRate(); //Threaded: it holds a loop for as long as it is enabled

    self.PresetDropRate = wanted;
    self SavePresetVars();
}

IncreasedDropRate()
{
    if(Is_True(level.DisablePowerups) && !Is_True(level.IncreasedDropRate))
        level DisablePowerups();

    level.IncreasedDropRate = BoolVar(level.IncreasedDropRate);

    //There is no loop any more: the work happens once per kill in RollIncreasedDrop below, which is
    //what stops this being one power-up per zombie.
    //
    //On the way OFF, the armed ticket is cleared. An earlier version left it deliberately, on the
    //reasoning that the game would spend it on the next drop and that cancelling it would rob the
    //player of a drop they had earned. That was the wrong trade: it meant a power-up could still
    //land after the option had been switched off, which reads exactly like the option not working.
    //One forfeited drop is a much better outcome than the switch appearing to do nothing.
    if(!Is_True(level.IncreasedDropRate))
    {
        if(IsDefined(level.zombie_vars))
            level.zombie_vars["zombie_drop_item"] = 0;

        return;
    }

    //No notification either way. The checkbox already shows the state, and this one had a habit
    //of firing from the Startup Preset at match start where nobody asked for it.
}

//Rolled ONCE PER KILL rather than pinned on by a loop.
//
//The old version held the game's drop ticket permanently armed, and since the ticket is what turns
//roughly three kills in a hundred into a drop, holding it armed meant EVERY zombie dropped
//something. This rolls at the same odds the Power Vacuum gobblegum uses, so it reads as a steady
//bonus instead of a firehose.
//
//Called straight from the kill callback, not threaded: the game decides whether to drop a moment
//after that callback, so the ticket has to be armed before this function returns.
RollIncreasedDrop()
{
    if(!Is_True(level.IncreasedDropRate) || !IsDefined(level.zombie_vars))
        return;

    if(RandomInt(100) >= IncreasedDropChance())
        return;

    //Makes room under the round's cap for exactly one more drop, rather than zeroing the counter.
    //Zeroing it made the round read as completely unspent, which is both uncapped AND what used to
    //leave the cheat still running after it had been switched off.
    max = level.zombie_vars["zombie_powerup_drop_max_per_round"];

    if(IsDefined(max) && IsDefined(level.powerup_drop_count) && level.powerup_drop_count >= max)
        level.powerup_drop_count = (max - 1);

    level.zombie_vars["zombie_drop_item"] = 1;
}

//Percent chance per kill. 20 is what Power Vacuum uses. Kept as its own function so it is one edit
//to retune, or to hang a slider off later.
IncreasedDropChance()
{
    return 20;
}

PowerupsNeverLeave()
{
    level.PowerupsNeverLeave = BoolVar(level.PowerupsNeverLeave);
    level._powerup_timeout_override = Is_True(level.PowerupsNeverLeave) ? PowerUpTime() : undefined;
}

PowerUpTime()
{
    return 0;
}

DisablePowerups()
{
    if(Is_True(level.IncreasedDropRate) && !Is_True(level.DisablePowerups))
        level IncreasedDropRate();
    
    level.DisablePowerups = BoolVar(level.DisablePowerups);

    if(Is_True(level.DisablePowerups))
    {
        powerups = zm_powerups::get_powerups(self.origin, 46340); //active powerups array is being weird and not returning all of the active powerups? -- distancesquared(origin, powerup.origin) < (radius * radius) -- 46340.50 is sqrt of int max

        if(IsDefined(powerups) && powerups.size)
        {
            foreach(index, powerup in powerups)
            {
                powerup notify("powerup_timedout");
                powerup zm_powerups::powerup_delete();

                wait 0.01;
            }
        }
        
        while(Is_True(level.DisablePowerups))
        {
            level waittill("powerup_dropped", powerup);
            
            if(IsDefined(powerup))
            {
                powerup notify("powerup_timedout");
                powerup thread zm_powerups::powerup_delete();
            }
        }
    }
    else
    {
        level.powerup_drop_count = 0;
    }
}

ShootToRevive()
{
    level.ShootToRevive = BoolVar(level.ShootToRevive);

    if(Is_True(level.ShootToRevive))
    {
        foreach(player in level.players)
            player thread PlayerShootToRevive();
    }
    else
    {
        level notify("EndShootToRevive");
    }
}

PlayerShootToRevive()
{
    self endon("disconnect");
    level endon("EndShootToRevive");

    while(Is_True(level.ShootToRevive))
    {
        self waittill("weapon_fired");

        trace = BulletTrace(self GetEye(), self GetEye() + VectorScale(AnglesToForward(self GetPlayerAngles()), 1000000), true, self);
        traceEntity = trace["entity"];
        tracePosition = trace["position"];
        
        if(!IsDefined(traceEntity) || !IsPlayer(traceEntity))
        {
            foreach(player in level.players)
            {
                revive = false;

                if(player == self || !Is_Alive(player) || !player IsDown() || Distance(tracePosition, player.origin) > 50)
                    continue;
                
                tags = Array("j_helmet", "j_head", "j_neck", "j_spine4", "j_spinelower", "j_mainroot", "pelvis", "j_ankle_le", "j_ankle_ri");

                foreach(tag in tags)
                {
                    tagOrigin = player GetTagOrigin(tag);

                    if(IsDefined(tagOrigin) && IsVec(tagOrigin))
                    {
                        if(Distance(tracePosition, tagOrigin) <= 10)
                            revive = true;
                    }

                    if(revive)
                        break;
                }
                
                if(revive)
                    self thread PlayerShootRevive(player);
            }
        }
        else
        {
            if(!IsPlayer(traceEntity) || !Is_Alive(traceEntity) || !traceEntity IsDown())
                continue;
            
            self thread PlayerShootRevive(traceEntity);
        }
    }
}

PlayerShootRevive(player)
{
    if(!IsDefined(player) || !IsPlayer(player) || !Is_Alive(player) || !player isDown())
        return;
    
    if(IsDefined(self.hud_damagefeedback))
        self zombie_utility::show_hit_marker();

    self PlayerRevive(player);
}

headshots_only()
{
    level.headshots_only = BoolVar(level.headshots_only);
}

EditPackAPunchPrice(price)
{
    if(!IsDefined(level.pack_a_punch))
        return;
    
    vending_weapon_upgrade_trigger = level.pack_a_punch.triggers;

    if(IsDefined(vending_weapon_upgrade_trigger) && vending_weapon_upgrade_trigger.size >= 1)
    {
        foreach(index, trigger in vending_weapon_upgrade_trigger)
            trigger.cost = price;
    }
}

EditRepackAPunchPrice(price)
{
    if(!IsDefined(level.pack_a_punch))
        return;
    
    vending_weapon_upgrade_trigger = level.pack_a_punch.triggers;

    if(IsDefined(vending_weapon_upgrade_trigger) && vending_weapon_upgrade_trigger.size >= 1)
    {
        foreach(index, trigger in vending_weapon_upgrade_trigger)
            trigger.aat_cost = price;
    }
}
//Visual recoil - experimental, and deliberately transparent about it.
//
//The view kick you see is applied client side from the weapon asset, which a server script can't
//reach. What it CAN do is set engine dvars, and the perk_weap* family is real on this build --
//another menu already uses perk_weapRateMultiplier and perk_weapReloadMultiplier successfully.
//So this zeroes every plausible recoil/spread dvar in that family.
//
//Setting a dvar that doesn't exist is harmless: the engine just creates an unused one. To make the
//result honest rather than a guess, it reads each dvar BEFORE writing - a dvar that already had a
//value is a real one the engine knows about. It reports that count so you can see whether this had
//anything to act on at all. Every original value is stored and restored when you switch it back off.
VisualRecoil()
{
    candidates = Array("perk_weapRecoilMultiplier", "perk_weapRecoilScale", "perk_weapViewKickScale", "perk_weapKickMultiplier", "perk_weapSpreadMultiplier", "perk_weapSwayMultiplier");

    level.NoVisualRecoil = BoolVar(level.NoVisualRecoil);

    if(Is_True(level.NoVisualRecoil))
    {
        level.savedRecoilDvars = [];
        real = 0;

        for(a = 0; a < candidates.size; a++)
        {
            before = GetDvarString(candidates[a]);
            level.savedRecoilDvars[candidates[a]] = IsDefined(before) ? before : "";

            //A non empty value before we touched it means the engine already knew this dvar
            if(IsDefined(before) && before != "")
                real++;

            SetDvar(candidates[a], "0");
        }

        self iPrintlnBold("Visual Recoil ^2Off ^7-- " + real + " of " + candidates.size + " dvars were real");

        if(!real)
            self iPrintlnBold("^3None existed on this build, so expect no change");
    }
    else
    {
        if(IsDefined(level.savedRecoilDvars))
        {
            for(a = 0; a < candidates.size; a++)
            {
                if(IsDefined(level.savedRecoilDvars[candidates[a]]))
                    SetDvar(candidates[a], level.savedRecoilDvars[candidates[a]]);
            }

            level.savedRecoilDvars = undefined;
        }

        self iPrintlnBold("Visual Recoil ^1Restored");
    }
}
