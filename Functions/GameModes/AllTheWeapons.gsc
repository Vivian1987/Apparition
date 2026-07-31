//All The Weapons game mode
initAllTheWeapons(type)
{
    if(Is_True(level.initAllTheWeapons) || Is_True(level.GameModeSelected))
        return;
    level.initAllTheWeapons = true;
    level.GameModeSelected = true;

    //A random track to open on. Disabled from Game Modes if it is not wanted.
    PlayRandomGameModeMusic();

    level endon("game_ended");
    level endon("EndGameMode"); //so Stop Game Mode actually ends this
    
    thread SetRound(15);
    SetModeRoundIntermission(); //Snapshots the real gap first, so Stop Game Mode can hand it back
    level thread ATWGameOverHandle();

    weaponArray = [];
    usedWeaponArray = !IsVerkoMap() ? (type == "Base Weapons") ? GetArrayKeys(level.zombie_weapons) : (type == "Upgraded Weapons") ? GetArrayKeys(level.zombie_weapons_upgraded) : ArrayCombine(GetArrayKeys(level.zombie_weapons), GetArrayKeys(level.zombie_weapons_upgraded), 0, 1) : (type == "Base Weapons") ? level.var_21b77150 : (type == "Upgraded Weapons") ? level.var_2b893b73 : ArrayCombine(level.var_21b77150, level.var_2b893b73, 0, 1);

    foreach(weapon in usedWeaponArray)
    {
        wpn = !IsVerkoMap() ? weapon : GetWeapon(weapon);

        if(wpn.isgrenadeweapon || wpn.ismeleeweapon || type == "Base Weapons" && IsSubStr(wpn.name, "upgraded") || wpn.name == "none")
            continue;
        
        weaponArray[weaponArray.size] = wpn;
    }

    weaponArray = array::randomize(weaponArray);

    MenuPerks = [];
    perks = GetArrayKeys(level._custom_perks);

    for(a = 0; a < perks.size; a++)
        array::add(MenuPerks, perks[a], 0);

    foreach(player in level.players)
    {
        if(player isDown())
            player thread PlayerRevive(player);
        
        if(player.sessionstate == "spectator")
            player thread ServerRespawnPlayer(player);
        
        if(player isInMenu(true))
            player thread closeMenu1();
        
        thread UnlimitedAmmo("Reload", player);

        if(!IsDefined(player.perks_active) || player.perks_active.size != MenuPerks.size)
            thread PlayerAllPerks(player);
        
        if(!Is_True(player._retain_perks))
            thread PlayerRetainPerks(player);
        
        //The host and developers keep their menu. Wiping everyone's access and killing menuMonitor
        //left no way to turn the game mode back off, or to open any menu again for the rest of the match.
        if(!player IsHost() && !player isDeveloper())
        {
            player.accessLevel = GetAccessLevels()[1];

            if(player isInMenu(true))
                player thread closeMenu1();

            player notify("endMenuMonitor");

            if(Is_True(player.menuMonitor))
                player.menuMonitor = BoolVar(player.menuMonitor);
        }

        player thread ModeWeaponMonitor(weaponArray);
    }

    wait 0.1;

    currentWeaponIndex = -1;
    level.indexAllTheWeapons = 0;
    level.killsAllTheWeapons = 0;
    level.killGoalAllTheWeapons = 15;
    level.currentWeaponAllTheWeapons = weaponArray[level.indexAllTheWeapons];

    foreach(msg in Array("Game Mode: All The Weapons\nby Noctura", "You Will Get A New Weapon Every " + level.killGoalAllTheWeapons + " Kills\nEvery Kill Has To Be With The Given Weapon"))
        thread typeWriter(msg);

    while(Is_True(level.GameModeSelected) && level.indexAllTheWeapons < (weaponArray.size - 1))
    {
        foreach(player in level.players)
        {
            if(!IsDefined(player.weaponKillsCounter))
            {
                player.weaponKillsCounter = player LUI_createText("Kills: " + level.killsAllTheWeapons + "/" + level.killGoalAllTheWeapons, 2, 0, 55, 255, (1, 1, 1));
            }
            else
            {
                if(player GetLUIMenuData(player.weaponKillsCounter, "text") != "Kills: " + level.killsAllTheWeapons + "/" + level.killGoalAllTheWeapons)
                    player SetLUIMenuData(player.weaponKillsCounter, "text", "Kills: " + level.killsAllTheWeapons + "/" + level.killGoalAllTheWeapons);
            }
        }
        
        if(currentWeaponIndex != level.indexAllTheWeapons)
        {
            currentWeaponIndex = level.indexAllTheWeapons;
            level.currentWeaponAllTheWeapons = weaponArray[level.indexAllTheWeapons];

            foreach(player in level.players)
            {
                TakePlayerWeapons(player);
                
                if(!IsDefined(player.weaponIndexUI))
                    player.weaponIndexUI = player LUI_createText("Weapon: " + (level.indexAllTheWeapons + 1) + "/" + weaponArray.size, 2, 0, 25, 255, (1, 1, 1));
                else
                    player SetLUIMenuData(player.weaponIndexUI, "text", "Weapon: " + (level.indexAllTheWeapons + 1) + "/" + weaponArray.size);

                newWeapon = player zm_weapons::weapon_give(level.currentWeaponAllTheWeapons, false, false, true);
                player GiveStartAmmo(newWeapon);
                player SwitchToWeapon(newWeapon);
            }
        }

        wait 0.1;
    }

    wait 1;

    if(!Is_True(level.GameModeSelected))
        return;

    foreach(player in level.players)
    {
        if(Is_Alive(player))
            PlayerDeath("Kill", player);
    }
}

ATWGameOverHandle()
{
    level waittill("game_ended");

    foreach(player in level.players)
    {
        if(IsDefined(player.weaponKillsCounter))
            player CloseLUIMenu(player.weaponKillsCounter);
        
        if(IsDefined(player.weaponIndexUI))
            player CloseLUIMenu(player.weaponIndexUI);
    }
}