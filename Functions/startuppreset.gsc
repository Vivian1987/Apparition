//Startup Preset
//
//Applies a saved set of match-start choices so the same options don't have to be re-clicked every
//game. It is opt-in and persisted per XUID under its own dvar, exactly like the menu's appearance
//settings, so it survives restarts.
//
//The mystery box half is the reason this exists: every normal weapon off, every upgraded weapon on,
//every extra weapon on, and the regular monkey bomb off. Doing that by hand is around sixty menu
//presses per match.

PopulateStartupPreset(menu)
{
    switch(menu)
    {
        case "Startup Preset":
            self addMenu(menu);
                self addOptBool(self.PresetEnabled, "Enable Startup Preset", ::TogglePresetEnabled);
                self addOpt("Apply Now", ::ApplyStartupPreset);
                self addOpt("");
                //Longest label to shortest below the divider. Enable and Apply Now stay on top --
                //they act on the preset itself rather than being part of it.
                //
                //One deliberate exception: the points amount and Give Points stay together rather
                //than each sitting at its own length -- the amount is that toggle's value, not a
                //setting in its own right, so splitting them apart reads as two unrelated rows.
                self addOptBool(self.PresetBoxWeapons, "Mystery Box: Upgraded + Extras Only", ::TogglePresetBoxWeapons);
                self addOptBool(self.PresetDropRate, "Increased Power-Up Drop Rate", ::TogglePresetDropRate);
                self addOptBool(self.PresetSkipIntro, "Skip Match Intro Cutscene", ::TogglePresetSkipIntro);
                self addOptBool(self.PresetFastRounds, "Fast Round Intermission", ::TogglePresetFastRounds);
                self addOptBool(self.PresetUnlimitedAmmo, "Unlimited Ammo", ::TogglePresetUnlimitedAmmo);
                self addOpt("Points: ^2" + PresetPointsAmount(self), ::NumberPad, ::SetPresetPoints);
                self addOptBool(self.PresetPoints, "Give Points", ::TogglePresetPoints);
                self addOptBool(self.PresetAllPerks, "All Perks", ::TogglePresetAllPerks);
                self addOptBool(self.PresetGodMode, "God Mode", ::TogglePresetGodMode);
            break;
    }
}

PresetPointsAmount(player)
{
    if(!IsDefined(player) || !IsDefined(player.PresetPointsAmount))
        return 100000;

    return player.PresetPointsAmount;
}

//Every toggle saves immediately -- a preset that forgets what you set is worse than no preset
TogglePresetEnabled()
{
    self.PresetEnabled = BoolVar(self.PresetEnabled);
    self SavePresetVars();
}

TogglePresetBoxWeapons()
{
    self.PresetBoxWeapons = BoolVar(self.PresetBoxWeapons);
    self SavePresetVars();
}

//These two are the only preset entries that control something ALREADY RUNNING rather than something
//applied once at spawn, so they drive the live setting as well as the saved one. Without that,
//unticking here only meant "don't turn it on next match" while it stayed on for the current one --
//and the same option in the Power-Up Menu still showed ticked, because that row reads the live state
//and this one reads the saved preference. The two looked like they disagreed because they did.
TogglePresetDropRate()
{
    self.PresetDropRate = BoolVar(self.PresetDropRate);
    self SavePresetVars();

    self SyncLiveToggle(Is_True(self.PresetDropRate), Is_True(level.IncreasedDropRate), ::IncreasedDropRate);
}

TogglePresetFastRounds()
{
    self.PresetFastRounds = BoolVar(self.PresetFastRounds);
    self SavePresetVars();

    self SyncLiveToggle(Is_True(self.PresetFastRounds), Is_True(level.FastRoundIntermission), ::FastRoundIntermission);
}

//Nudges a level-wide toggle into the state the preset now says it should be in, and only when the
//two actually differ -- these are toggles, so calling one that already agrees would flip it wrong.
//Threaded because some of them hold a loop for the rest of the match and would never return.
SyncLiveToggle(wanted, current, toggleFunc)
{
    if(!self IsHost() || !IsDefined(toggleFunc) || wanted == current)
        return;

    self thread [[ toggleFunc ]]();
}

TogglePresetGodMode()
{
    self.PresetGodMode = BoolVar(self.PresetGodMode);
    self SavePresetVars();
}

TogglePresetAllPerks()
{
    self.PresetAllPerks = BoolVar(self.PresetAllPerks);
    self SavePresetVars();
}

TogglePresetUnlimitedAmmo()
{
    self.PresetUnlimitedAmmo = BoolVar(self.PresetUnlimitedAmmo);
    self SavePresetVars();
}

TogglePresetPoints()
{
    self.PresetPoints = BoolVar(self.PresetPoints);
    self SavePresetVars();
}

SetPresetPoints(points)
{
    if(!IsDefined(points))
        return;

    self.PresetPointsAmount = Int(points);
    self SavePresetVars();
    self RefreshMenu(self getCurrent(), self getCursor(), true);
}

SavePresetVars()
{
    //Refuse to write an unloaded state over a real saved preset
    if(!IsDefined(self.PresetPointsAmount))
        return;

    userID = self GetXUID();

    SetDvar("Preset_On2_" + userID, Is_True(self.PresetEnabled) ? 1 : 0); //V2 key -- see LoadPresetVars
    SetDvar("Preset_Box_" + userID, Is_True(self.PresetBoxWeapons) ? 1 : 0);
    SetDvar("Preset_Drops_" + userID, Is_True(self.PresetDropRate) ? 1 : 0);
    SetDvar("Preset_FastRounds_" + userID, Is_True(self.PresetFastRounds) ? 1 : 0);
    SetDvar("Preset_SkipIntro_" + userID, Is_True(self.PresetSkipIntro) ? 1 : 0);
    SetDvar("Preset_God_" + userID, Is_True(self.PresetGodMode) ? 1 : 0);
    SetDvar("Preset_Perks2_" + userID, Is_True(self.PresetAllPerks) ? 1 : 0);
    SetDvar("Preset_Ammo_" + userID, Is_True(self.PresetUnlimitedAmmo) ? 1 : 0);
    SetDvar("Preset_Points_" + userID, Is_True(self.PresetPoints) ? 1 : 0);
    SetDvar("Preset_PointsAmt_" + userID, PresetPointsAmount(self));
}

//Reads a saved toggle, telling "never saved" apart from "deliberately turned off" -- so a default
//of ON can still be switched off and stay off.
PresetSavedBool(dvar, fallback)
{
    raw = GetDvarString(dvar);

    if(!IsDefined(raw) || raw == "")
        return fallback;

    return returnBool(Int(raw));
}

LoadPresetVars()
{
    userID = self GetXUID();

    //The preset itself is OFF by default, under a new save key. A feature that silently changes the
    //mystery box, the drop rate and the round timing at the start of every match is not something to
    //hand someone without them asking for it -- the first match on a fresh install should be the
    //game as the map ships it. The new key matters because the old one may hold a 1 written while
    //the default was on, and a saved value beats a changed default.
    //
    //Everything below stays as it was: those are the choices the preset makes ONCE IT IS ENABLED,
    //and having the box rebuild already ticked is what makes turning the preset on useful at all.
    self.PresetEnabled = PresetSavedBool("Preset_On2_" + userID, false);
    self.PresetBoxWeapons = PresetSavedBool("Preset_Box_" + userID, true);

    //Both default ON. Each still reads as its own saved value, so turning either off sticks.
    self.PresetDropRate = PresetSavedBool("Preset_Drops_" + userID, true);
    self.PresetFastRounds = PresetSavedBool("Preset_FastRounds_" + userID, true);
    self.PresetSkipIntro = PresetSavedBool("Preset_SkipIntro_" + userID, false);
    self.PresetGodMode = PresetSavedBool("Preset_God_" + userID, false);

    //Default ON, under a NEW save key. The old key may hold a 0 written back when the default was
    //off, and a saved 0 beats a changed default -- reusing it would keep handing back "off" to
    //anyone who had ever opened this page.
    self.PresetAllPerks = PresetSavedBool("Preset_Perks2_" + userID, true);
    self.PresetUnlimitedAmmo = PresetSavedBool("Preset_Ammo_" + userID, false);
    self.PresetPoints = PresetSavedBool("Preset_Points_" + userID, false);

    //Read as a string first so a deliberate 0 is distinguishable from "never set"
    raw = GetDvarString("Preset_PointsAmt_" + userID);
    self.PresetPointsAmount = (IsDefined(raw) && raw != "") ? Int(raw) : 100000;
}

//Runs once per match for a player whose preset is on. Waits out the blackscreen first so the map
//has finished registering its weapons -- the box pass reads them.
StartupPresetWatcher()
{
    self endon("disconnect");

    self LoadPresetVars();

    if(!Is_True(self.PresetEnabled))
        return;

    level flag::wait_till("initial_blackscreen_passed");
    wait 3;

    if(!IsDefined(self) || !IsPlayer(self))
        return;

    self ApplyStartupPreset(true);
}

ApplyStartupPreset(silent)
{
    self endon("disconnect");

    //ORDER AND THREADING BOTH MATTER HERE.
    //
    //Increased Drop Rate does not return -- it holds a "while enabled" loop with a wait in it, for
    //the whole match. Calling it inline parked this function on that line forever, so everything
    //below it silently never ran: perks, god mode, unlimited ammo, points and the confirmation.
    //That is why All Perks did nothing however it was written, and why none of its own error
    //messages ever appeared -- it was never reached. It is threaded now.
    //
    //The player's own settings also go FIRST, so a level-wide toggle that misbehaves in future can
    //only cost the thing it belongs to rather than everything after it.
    if(Is_True(self.PresetAllPerks))
        self thread PresetGivePerks(silent);

    if(Is_True(self.PresetGodMode) && !Is_True(self.playerGodmode))
        self thread Godmode(self);

    if(Is_True(self.PresetUnlimitedAmmo))
        self thread UnlimitedAmmo("Reload", self);

    if(Is_True(self.PresetPoints))
        self ModifyScore(PresetPointsAmount(self), self);

    if(Is_True(self.PresetBoxWeapons) && self IsHost())
        self ApplyPresetBoxWeapons();

    //Both level-wide, and both TOGGLES, so they are only called when the setting is on AND the level
    //isn't already in that state -- otherwise applying the preset (or pressing Apply Now twice)
    //would switch off the very thing it had just switched on.
    if(Is_True(self.PresetFastRounds) && self IsHost() && !Is_True(level.FastRoundIntermission))
        self FastRoundIntermission();

    if(Is_True(self.PresetDropRate) && self IsHost() && !Is_True(level.IncreasedDropRate))
        self thread IncreasedDropRate();

    if(!Is_True(silent))
        self iPrintlnBold("Startup Preset ^2Applied");
}

//Gives each perk the player is missing, directly.
//
//This used to call PlayerAllPerks, which is a TOGGLE -- run against a fully-perked player it STRIPS
//them -- so it was guarded by a size comparison against GetMenuPerkList(). That guard is what broke
//it at match start: the map fills level._custom_perks during its own init, which can land AFTER the
//preset runs, so the perk list was still empty, the comparison passed, and the toggle then found
//nothing to hand out. Nothing was given and nothing was reported.
//
//Waiting for the list first and giving directly removes both failure modes: it cannot strip, and it
//cannot silently no-op.
//silent is passed straight through from ApplyStartupPreset: true for the automatic run at match
//start, false when the host pressed Apply Now. The preset is meant to be invisible when it applies
//itself, so nothing is printed there. Pressing Apply Now is a deliberate action and still reports,
//which is also what keeps this diagnosable if the perks ever stop landing again.
PresetGivePerks(silent)
{
    self endon("disconnect");

    //Bounded wait for the map to register its perks -- never block forever on a map that has none
    for(a = 0; a < 60; a++)
    {
        if(IsDefined(level._custom_perks) && GetMenuPerkList().size)
            break;

        wait 0.5;
    }

    perks = GetMenuPerkList();

    if(!IsDefined(perks) || !perks.size)
    {
        if(!Is_True(silent))
            self iPrintlnBold("^1Startup Preset: ^7No Perks Registered On This Map");

        return;
    }

    //Two passes. The player has to be fully alive before perks will stick, and a perk given while
    //they are still settling in can be dropped, so anything missing after the first pass is tried
    //again rather than assumed given.
    for(pass = 0; pass < 2; pass++)
    {
        for(a = 0; a < perks.size; a++)
        {
            if(!Is_Alive(self))
                break;

            if(self HasPerk(perks[a]) || self zm_perks::has_perk_paused(perks[a]))
                continue;

            self zm_perks::give_perk(perks[a], true);

            //One at a time -- a whole set handed over inside a single frame drops some of them
            wait 0.05;
        }

        wait 2;
    }

    if(Is_True(silent))
        return;

    //Only on Apply Now. Counts what actually landed, so a partial result is visible instead of
    //looking like nothing ran.
    given = 0;

    for(a = 0; a < perks.size; a++)
    {
        if(self HasPerk(perks[a]) || self zm_perks::has_perk_paused(perks[a]))
            given++;
    }

    if(given < perks.size)
        return self iPrintlnBold("^1Startup Preset: ^7Perks ^2" + given + "^7/" + perks.size);

    self iPrintlnBold("Startup Preset: ^2All Perks");
}

//The box half: everything normal off, everything upgraded on, every extra on, monkey bomb off.
//Written as "make the box list equal exactly this set" rather than toggling each entry, because
//toggling depends on what the list happened to be already.
ApplyPresetBoxWeapons()
{
    if(!IsDefined(level.zombie_weapons))
        return;

    //Build the new pool FIRST and only commit if it's actually usable. Wiping and then discovering
    //the result is empty would leave the box with nothing and no way back -- the stock list is
    //rebuilt once at level init and never regenerated.
    wanted = [];

    if(IsDefined(level.zombie_weapons_upgraded))
    {
        upgraded = GetArrayKeys(level.zombie_weapons_upgraded);

        for(a = 0; a < upgraded.size; a++)
            wanted = AddPresetCandidate(wanted, upgraded[a]);
    }

    //Extras -- the Death Machine, wonder weapons and anything else the box doesn't normally carry
    extras = GetExtraBoxWeapons();

    if(IsDefined(extras) && extras.size)
    {
        for(a = 0; a < extras.size; a++)
            wanted = AddPresetCandidate(wanted, extras[a]);
    }

    if(!wanted.size)
        return self iPrintlnBold("^1ERROR: ^7No Upgraded Or Extra Weapons On This Map -- Box Left Alone");

    //Committing from here. Clear the old aliases, then register the new set.
    if(IsDefined(level.custom_boxWeapons) && level.custom_boxWeapons.size)
    {
        existing = level.custom_boxWeapons;

        for(a = 0; a < existing.size; a++)
        {
            if(IsDefined(existing[a]))
                RemoveBoxWeaponAlias(existing[a]);
        }
    }

    level.custom_boxWeapons = [];

    for(a = 0; a < wanted.size; a++)
    {
        weapon = wanted[a];

        AddBoxWeaponAlias(weapon);

        //Only count it if the alias actually took. An entry with no weapon record is filtered out
        //at pick time, so counting it would report a pool that is really empty.
        if(IsDefined(level.zombie_weapons[weapon]))
            level.custom_boxWeapons[level.custom_boxWeapons.size] = weapon;
    }

    level.CustomRandomWeaponWeights = ::CustomBoxWeight;

    if(!level.custom_boxWeapons.size)
        return self iPrintlnBold("^1ERROR: ^7Couldn't Register Any Weapons -- Box Reset");

    //Nothing printed on success -- this runs automatically at the start of every match, and a
    //confirmation for something that just works is noise. The two error paths above still report,
    //since those are cases where the box did NOT end up how it was asked to be.
}

//Filter for the preset's box pass, returning the list so nothing is committed until the whole set
//is known good.
//
//Note on monkey bombs: no explicit exclusion is needed. IsBoxWeaponCandidate rejects anything
//flagged as a grenade and IsHoldableBoxWeapon rejects equipment, and the regular cymbal monkey is
//both -- so it can't reach the box through this path regardless.
AddPresetCandidate(list, weapon)
{
    if(!IsDefined(weapon) || !IsDefined(weapon.name))
        return list;

    //Upgraded monkey bombs are the one piece of equipment that IS wanted in the box by default, so
    //they skip the holdable gate that (correctly) keeps every other grenade out. The plain cymbal
    //monkey is deliberately NOT here -- only the upgraded one.
    if(weapon.name == "dubprime8")
    {
        if(!isInArray(list, weapon))
            list[list.size] = weapon;

        return list;
    }

    if(!IsBoxWeaponCandidate(weapon) || !IsHoldableBoxWeapon(weapon))
        return list;

    if(isInArray(list, weapon))
        return list;

    list[list.size] = weapon;

    return list;
}

//Off by default, unlike most of the preset. The intro is the game's own presentation rather than
//something in the way, so skipping it should be a choice you made rather than one made for you.
TogglePresetSkipIntro()
{
    self.PresetSkipIntro = BoolVar(self.PresetSkipIntro);
    self SavePresetVars();

    //No SyncLiveToggle: there is nothing live to sync. The intro happens once, during level load,
    //long before this page can be opened, so the setting only ever takes effect on the NEXT match.
    self iPrintlnBold(Is_True(self.PresetSkipIntro) ? "Skip Match Intro ^2On ^7-- applies next match" : "Skip Match Intro ^1Off");
}

//Stock holds five seconds of black at match start, fades in over another second and a half, then waits
//1.6 more before revealing the HUD -- a little over eight seconds of sitting in the dark.
//
//This does not fight that thread, it just gets there first. Stock's own screen_fade_in still runs on
//schedule, over an already-visible screen, which is a no-op nobody can see.
//
//The 1.5 second wait is deliberate rather than zero. Stock holds black partly because it is waiting on
//aretexturesloaded, and fading in the instant the script runs would show a world that has not finished
//streaming. This still turns eight seconds into under two, which is the point.
SkipMatchIntro()
{
    self endon("disconnect");
    level endon("end_game");

    wait 1.5;

    lui::screen_fade_in(0.5, undefined);
}
