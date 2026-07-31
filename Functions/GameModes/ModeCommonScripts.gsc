//Game modes want rounds to flip almost instantly. The original gap has to be SNAPSHOTTED rather
//than assumed, because maps move it themselves -- Moon drops it to 2 inside No Man's Land and puts
//it back to 10 on the way out -- so restoring a hardcoded 10 would write over the map's own value.
//
//Without the restore below, stopping a mode left the gap at 0.1 for the rest of the match: no
//window between rounds to hit the box, buy off a wall, revive anyone or rebuild barriers, on every
//map, for every player, with nothing in the menu explaining why.
SetModeRoundIntermission()
{
    if(!IsDefined(level.zombie_vars))
        return;

    if(!IsDefined(level.ModeRoundTimeSaved))
        level.ModeRoundTimeSaved = level.zombie_vars["zombie_between_round_time"];

    level.zombie_vars["zombie_between_round_time"] = 0.1;
}

RestoreModeRoundIntermission()
{
    if(!IsDefined(level.zombie_vars) || !IsDefined(level.ModeRoundTimeSaved))
        return;

    level.zombie_vars["zombie_between_round_time"] = level.ModeRoundTimeSaved;
    level.ModeRoundTimeSaved = undefined;
}

//Keeps a player on the one weapon a game mode dictates. Sharpshooter and All The Weapons use this;
//Gun Game does not, because it needs each player on their own rung.
//
//THE ENDONS ARE LOAD BEARING. This used to end only on "game_ended", while StopGameMode notified
//"EndModeWeaponMonitor" -- a notify nothing was listening for. So stopping a mode left this thread
//alive for the rest of the match, and because it takes any weapon that isn't the mode's weapon,
//every gun bought from the box or a wall afterwards was confiscated the moment it was drawn. That
//is the "my gun disappears" bug, and it only ever showed up after a mode had been run and stopped.
ModeWeaponMonitor(weaponArray)
{
    if(Is_True(self.ModeWeaponMonitor))
        return;
    self.ModeWeaponMonitor = true;

    self endon("disconnect");
    self endon("EndModeWeaponMonitor"); //What StopGameMode actually sends
    level endon("EndGameMode");
    level endon("game_ended");

    self thread ClearModeWeaponMonitorFlag();

    while(1)
    {
        self waittill("weapon_change", newWeapon);
        wait 0.1; //this buffer should help avoid the death machine powerup icon from sticking

        //Second line of defence: with no mode running this thread has no business taking anything
        if(!Is_True(level.GameModeSelected))
            return;

        keepWeapon = Is_True(level.initSharpshooter) ? weaponArray[level.indexSharpshooter] : level.currentWeaponAllTheWeapons;

        //Without this, a cleared mode variable left keepWeapon undefined -- and "newWeapon is not
        //undefined" is always true, so it took the player's weapon and handed back nothing
        if(!IsDefined(keepWeapon) || keepWeapon == level.weaponnone)
            continue;

        if(newWeapon != keepWeapon)
        {
            self TakeWeapon(newWeapon);

            if(!self HasWeapon(keepWeapon))
            {
                given = self zm_weapons::weapon_give(keepWeapon, false, false, true);

                if(IsDefined(given))
                {
                    keepWeapon = given;
                    self GiveStartAmmo(keepWeapon);
                }
            }

            self SwitchToWeapon(keepWeapon);
        }
    }
}

//The guard flag has to be cleared when the monitor stops, or the same mode can never be started
//again in the match -- the early return at the top would refuse every future run.
//EndModeWeaponMonitor is sent per PLAYER by StopGameMode, so this waits on the player, not level.
//StopGameMode clears the flag itself as well -- this is the path for a mode ending some other way.
ClearModeWeaponMonitorFlag()
{
    self endon("disconnect");
    level endon("game_ended");

    self waittill("EndModeWeaponMonitor");

    self.ModeWeaponMonitor = undefined;
}
