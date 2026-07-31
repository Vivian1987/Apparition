//Give All
//
//Replaces the old Mod Menu Lobby game mode. That one locked itself in for the rest of the match,
//stripped everyone's menu access with no way to hand it back, and removed Game Modes from the menu
//entirely. This is the useful half of it as a plain toggle in the All Players menu: perks, points,
//an upgraded Ray Gun and a random gobblegum for everyone, and it can be turned straight back off.
//
//Everything it hands out is adjustable on its own in All Players -> Give All Options.

GiveAllDefaults()
{
    if(!IsDefined(level.GiveAllPoints))
        level.GiveAllPoints = 75000;

    if(!IsDefined(level.GiveAllPerks))
        level.GiveAllPerks = true;

    if(!IsDefined(level.GiveAllWeapon))
        level.GiveAllWeapon = true;

    if(!IsDefined(level.GiveAllGobblegum))
        level.GiveAllGobblegum = true;
}

GiveAll()
{
    GiveAllDefaults();

    level.GiveAll = BoolVar(level.GiveAll);

    if(!Is_True(level.GiveAll))
        return self iPrintlnBold("Give All ^1Disabled");

    self endon("disconnect");

    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsPlayer(player) || player util::is_bot())
            continue;

        self thread GiveAllToPlayer(player);
    }

    self iPrintlnBold("Give All ^2Applied");
}

GiveAllToPlayer(player)
{
    player endon("disconnect");

    GiveAllDefaults();

    if(!Is_Alive(player))
        return;

    if(Is_True(level.GiveAllPerks))
    {
        MenuPerks = GetMenuPerkList();

        for(a = 0; a < MenuPerks.size; a++)
        {
            if(!player HasPerk(MenuPerks[a]) && !player zm_perks::has_perk_paused(MenuPerks[a]))
                player zm_perks::give_perk(MenuPerks[a], true);
        }

        if(!Is_True(player._retain_perks))
            self thread PlayerRetainPerks(player);
    }

    if(IsDefined(level.GiveAllPoints) && level.GiveAllPoints > 0)
        self ModifyScore(level.GiveAllPoints, player);

    if(Is_True(level.GiveAllWeapon))
    {
        wait 0.1;

        rayGun = GetWeapon("ray_gun_upgraded");

        if(IsDefined(rayGun) && rayGun != level.weaponnone && !player HasWeapon1(rayGun))
            self GivePlayerWeapon(rayGun, player);
    }

    if(Is_True(level.GiveAllGobblegum))
    {
        //The ray gun's raise animation has to finish first -- starting the gum chew mid-switch is
        //what stripped players down to no weapon at all
        wait 1.5;
        self thread RollRandomGobblegum(player, true); //Megas only for Give All
    }
}

SetGiveAllPoints(points)
{
    GiveAllDefaults();

    level.GiveAllPoints = points;
    self RefreshMenu(self getCurrent(), self getCursor(), true);
}

ToggleGiveAllPerks()
{
    GiveAllDefaults();
    level.GiveAllPerks = BoolVar(level.GiveAllPerks);
}

ToggleGiveAllWeapon()
{
    GiveAllDefaults();
    level.GiveAllWeapon = BoolVar(level.GiveAllWeapon);
}

ToggleGiveAllGobblegum()
{
    GiveAllDefaults();
    level.GiveAllGobblegum = BoolVar(level.GiveAllGobblegum);
}

//Lets a running game mode be switched back off instead of being stuck with it for the match
StopGameMode()
{
    if(!Is_True(level.GameModeSelected))
        return self iPrintlnBold("^1ERROR: ^7No Game Mode Is Running");

    level notify("EndGameMode");

    level.GameModeSelected = undefined;
    level.initSharpshooter = undefined;
    level.initAllTheWeapons = undefined;
    level.initGunGame = undefined;
    level.initBossWave = undefined;
    level.initRoundWager = undefined;
    level.GunGameOver = undefined;
    level.BossWaveRunning = undefined;

    level notify("EndBossWaveWeather");

    //Hands the between-round gap back. The modes shorten it to 0.1 and nothing used to undo that.
    RestoreModeRoundIntermission();

    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsPlayer(player) || player util::is_bot())
            continue;

        if(IsDefined(player.timerSharpshooter))
        {
            player CloseLUIMenu(player.timerSharpshooter);
            player.timerSharpshooter = undefined;
        }

        if(IsDefined(player.weaponIndexUI))
        {
            player CloseLUIMenu(player.weaponIndexUI);
            player.weaponIndexUI = undefined;
        }

        if(IsDefined(player.weaponKillsCounter))
        {
            player CloseLUIMenu(player.weaponKillsCounter);
            player.weaponKillsCounter = undefined;
        }

        //Belt and braces -- the counter's own loop tears it down when initGunGame clears, but a
        //leftover HUD element on screen after a mode ends is not something to leave to timing
        if(IsDefined(player.GunGameCounter))
        {
            player.GunGameCounter DestroyHud();
            player.GunGameCounter = undefined;
        }

        player notify("EndModeWeaponMonitor");
        player.ModeWeaponMonitor = undefined; //Cleared here too, so a mode can be started again
    }

    self RefreshMenu(self getCurrent(), self getCursor(), true);
    self iPrintlnBold("Game Mode ^1Stopped");
}

//Re-applies the current Give All settings without having to toggle it off and on
GiveAllApplyNow()
{
    GiveAllDefaults();

    self endon("disconnect");

    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsPlayer(player) || player util::is_bot())
            continue;

        self thread GiveAllToPlayer(player);
    }

    self iPrintlnBold("Give All ^2Applied");
}
