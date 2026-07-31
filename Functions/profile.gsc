PopulateProfileManagement(menu, player)
{
    switch(menu)
    {
        case "Profile Management":
            //Reachable from the Lobby Menu before the rank system has set the player up, so the stats are read safely
            plevel = GetPlayerPrestigeLevel(player);
            maxedPrestige = (IsDefined(level.maxprestige) && plevel == level.maxprestige);

            self addMenu(menu);
                self addOptSlider("Challenges", ::AllChallenges, Array("Unlock", "Lock"), player);
                self addOpt("Complete Daily Challenges", ::CompleteDailyChallenges, player);
                self addOpt("Custom Stats", ::newMenu, "Custom Stats");
                self addOpt("EE Stats", ::newMenu, "EE Stats");
                self addOpt("Liquid Divinium", ::newMenu, "Liquid Divinium");
                self addOpt("Max Rank & Prestige", ::MaxRankAndPrestige, player);
                self addOpt("Name Tag Options", ::newMenu, "Clan Tag Options");
                self addOptIncSlider("Prestige", ::SetPlayerPrestige, 0, plevel, 11, 1, player);
                self addOptIncSlider("Rank", ::SetPlayerRank, maxedPrestige ? 36 : 1, maxedPrestige ? 36 : 1, maxedPrestige ? 1000 : 35, 1, player);
                self addOpt("Unlock All Achievements", ::UnlockAchievements, player);
                self addOpt("Unlock EE Achievements", ::UnlockEasterEggAchievements, player);
                self addOptSlider("Weapon Ranks", ::PlayerWeaponRanks, Array("Max", "Reset"), player);
            break;

        //One row per player, each toggling that player's own divinium farm. "All Players" is
        //all-or-nothing; this is for starting it on someone specific and leaving the rest alone.
        //Each row shows that player's real state, and their timer is their own.
        case "Liquid Divinium Players":
            self addMenu("Individual Players");

                foreach(target in level.players)
                {
                    if(!IsDefined(target) || !IsPlayer(target) || target util::is_bot())
                        continue;

                    targetTimer = (IsDefined(target.LiquidsTimer) && target.LiquidsTimer > 0) ? target.LiquidsTimer : 180;
                    label = CleanName(target getName()) + " ^7[^2" + DiviniumTimerLabel(targetTimer) + "^7]";

                    self addOptBool(target.LiquidsLoop, label, ::LiquidsLoop, target);
                }
            break;

        case "Liquid Divinium":
            timer = (IsDefined(player.LiquidsTimer) && player.LiquidsTimer > 0) ? player.LiquidsTimer : 180;

            self addMenu(menu);
                self addOptBool(player.LiquidsLoop, "Liquid Divinium", ::LiquidsLoop, player);
                self addOptBool(AllClientsLiquidsCheck(), "All Players", ::AllClientsLiquids);
                self addOpt("Individual Players", ::newMenu, "Liquid Divinium Players");
                self addOpt("");
                //Live slider, and it opens on the value that is actually set. As an ordinary slider it
                //would only apply on Select, so moving it and ticking the box would run the old value.
                //Fifteen seconds to three minutes, and there is no unlimited setting -- a farm with
                //no end was the one thing this had no business offering.
                self addOptSlider("Timer", ::LiquidDiviniumTimer, DiviniumTimerValues(), player, undefined, undefined, undefined, true);
                self SetSliderStart(DiviniumTimerLabel(timer));
                self addOpt("Current Timer: ^2" + DiviniumTimerLabel(timer));
                self addOpt("Apply This Timer To All Players", ::AllPlayersLiquidDiviniumTimer);
                self addOpt("");
                self addOpt("Roll Random Gobblegum", ::RollRandomGobblegum, player);
                self addOptBool(player.AutoRollGobblegums, "Auto Roll Gobblegums", ::AutoRollGobblegums, player);
                //Live for the same reason as the divinium timer: it's a value that feeds a running
                //loop, so "I set it" has to mean it's set, not "press Select as well"
                self addOptSlider("Auto Roll Speed (Seconds)", ::SetAutoRollDelay, Array("1", "2", "3", "5", "10", "20"), player, undefined, undefined, undefined, true);
                self SetSliderStart("" + AutoRollDelay(player));
            break;

        case "Clan Tag Options":
            self addMenu("Name Tag Options");
                self addOpt("Reset", ::SetClanTag, "", player);
                self addOpt("Invisible Name", ::SetClanTag, "^Hä", player);
                self addOpt("@CF4", ::SetClanTag, "@CF4", player);
                self addOptSlider("Name Color", ::SetClanTag, Array("Black", "Red", "Green", "Yellow", "Blue", "Cyan", "Pink"), player);
                self addOpt("Custom", ::Keyboard, ::SetClanTag, player);
            break;
        
        case "Custom Stats":

            if(!IsDefined(player.CustomStatsValue))
                player.CustomStatsValue = 0;
            
            if(!IsDefined(player.CustomStatsArray))
                player.CustomStatsArray = [];
            
            self addMenu(menu);
                self addOpt("Clear Selected Stats", ::ClearCustomStats, player);
                self addOpt("Custom Value: " + Int(player.CustomStatsValue), ::NumberPad, ::CustomStatsValue, player);
                self addOpt("Send Selected Stats", ::SetCustomStats, player);
                self addOpt("");
                self addOpt("General", ::newMenu, "General Stats");
                self addOpt("Gobblegum Uses", ::newMenu, "Gobblegum Uses");
                self addOpt("Maps", ::newMenu, "Map Stats");
            break;
        
        case "General Stats":
            stats = Array("kills", "headshots", "downs", "total_downs", "deaths", "revives", "rounds", "total_rounds_survived", "total_points", "perks_drank", "bgbs_chewed", "grenade_kills", "doors_purchased", "use_magicbox", "use_pap", "power_turnedon", "buildables_built", "total_shots", "hits", "misses", "distance_traveled", "total_games_played", "time_played_total");

            self addMenu("General");
                
                for(a = 0; a < stats.size; a++)
                    self addOptBool(isInArray(player.CustomStatsArray, stats[a]), CleanString(stats[a]), ::AddToCustomStats, stats[a], player);
            break;
        
        case "Gobblegum Uses":
            MenuBGB = [];
            bgb = GetArrayKeys(level.bgb);

            for(a = 0; a < bgb.size; a++)
                array::add(MenuBGB, bgb[a], 0);

            //Alphabetical by the displayed name, same as the Gobblegum Menu
            bgbLabels = [];

            for(a = 0; a < MenuBGB.size; a++)
                bgbLabels[a] = GobblegumName(MenuBGB[a]);

            MenuBGB = SortKeysByLabel(MenuBGB, bgbLabels);

            self addMenu(menu);
                self addOptBool(player IsAllBGBStatsEnabled(), "Enable All", ::AllBGBStats, player);
                self addOpt("");

                if(IsDefined(MenuBGB) && MenuBGB.size)
                {
                    for(a = 0; a < MenuBGB.size; a++)
                        self addOptBool(isInArray(player.CustomStatsArray, MenuBGB[a]), GobblegumName(MenuBGB[a]), ::AddToCustomStats, MenuBGB[a], player);
                }
            break;
        
        case "Map Stats":
            mapNames = Array("zm_zod", "zm_factory", "zm_castle", "zm_island", "zm_stalingrad", "zm_genesis", "zm_prototype", "zm_asylum", "zm_sumpf", "zm_theater", "zm_cosmodrome", "zm_temple", "zm_moon", "zm_tomb");
            
            self addMenu(menu);

                for(a = 0; a < mapNames.size; a++)
                    self addOpt(ReturnMapName(mapNames[a]), ::newMenu, "Map Stats " + mapNames[a]);
            break;
        
        case "EE Stats":
            stats = Array("DARKOPS_ZOD_EE", "DARKOPS_FACTORY_EE", "DARKOPS_CASTLE_EE", "DARKOPS_ISLAND_EE", "DARKOPS_STALINGRAD_EE", "DARKOPS_GENESIS_EE", "DARKOPS_ZOD_SUPER_EE", "DARKOPS_FACTORY_SUPER_EE", "DARKOPS_CASTLE_SUPER_EE", "DARKOPS_ISLAND_SUPER_EE", "DARKOPS_STALINGRAD_SUPER_EE", "DARKOPS_GENESIS_SUPER_EE");

            self addMenu(menu);

            for(a = 0; a < stats.size; a++)
            {
                statTok = StrTok(stats[a], "_");
                map = ReturnMapName("zm_" + ToLower(statTok[1]));

                if(IsSubStr(ToLower(stats[a]), "super"))
                    map += " Super";

                self addOptBool(player GetDStat("PlayerStatsList", stats[a], "StatValue"), map + " EE", ::PlayerBoolStat, stats[a], player);
            }
            break;
    }
}

//The Lobby Menu can be open before the rank system has finished setting a player up, so this never returns undefined
GetPlayerPrestigeLevel(player)
{
    if(!IsDefined(player))
        return 0;

    if(IsDefined(player.pers) && IsDefined(player.pers["plevel"]))
        return Int(player.pers["plevel"]);

    stat = player GetDStat("PlayerStatsList", "plevel", "StatValue");

    if(!IsDefined(stat))
        return 0;

    return Int(stat);
}

LiquidsLoop(player)
{
    player endon("disconnect");

    player.LiquidsLoop = BoolVar(player.LiquidsLoop);

    //Kill any farm thread already running for this player, whether this call is switching the farm on
    //or off. Two threads sharing one countdown element ends with the older one tearing down the newer
    //one's HUD a second after it appeared. The old thread dies on the notify without running its own
    //teardown, so the countdown is cleared here instead of there.
    player notify("EndLiquidsFarm");
    player DestroyDiviniumCountdown();

    if(!Is_True(player.LiquidsLoop))
        return;

    player endon("EndLiquidsFarm");

    //LiquidsTimer is in SECONDS -- see DiviniumTimerSeconds for why it is not minutes any more.
    reports = 0;
    elapsed = 0;

    if(IsDefined(player.LiquidsTimer) && player.LiquidsTimer > 0)
        player thread ShowDiviniumStatus("Liquid Divinium ^2Started ^7-- " + DiviniumTimerLabel(player.LiquidsTimer));

    //Driven off this loop's own tick rather than a second thread. A separate countdown thread would
    //have to be told when the farm ended, and the thread that already knows is this one.
    player.DiviniumCountdown = player createText("default", 1.4, 8, "", "RIGHT", 636, 58, 1, (1, 1, 1));

    while(Is_True(player.LiquidsLoop))
    {
        //Read every tick rather than once up front, so moving the slider changes a farm that is
        //already running. Never zero: zero used to mean "run forever" and there is no unlimited
        //setting any more.
        seconds = (IsDefined(player.LiquidsTimer) && player.LiquidsTimer > 0) ? player.LiquidsTimer : 180;

        remaining = (seconds - elapsed);

        if(remaining < 0)
            remaining = 0;

        if(IsDefined(player.DiviniumCountdown))
            player.DiviniumCountdown SetTextString("^BBUTTON_ZM_VIAL_ICON^ ^2" + FormatDiviniumClock(remaining));

        player ReportLootReward("3", 200);
        reports += 200;

        if(reports % 1000 == 0)
            player thread ShowDiviniumMessage(reports + " ^BBUTTON_ZM_VIAL_ICON^ Liquid Divinium Received");

        wait 1;
        elapsed++;

        if(elapsed >= seconds)
        {
            player.LiquidsLoop = undefined;

            player DestroyDiviniumCountdown();
            player thread ShowDiviniumStatus("Liquid Divinium ^1Stopped ^7-- " + reports + " ^BBUTTON_ZM_VIAL_ICON^", 5);

            //Redraw, or the box keeps showing as ticked. A checkbox is only read when the page is
            //built, so clearing the flag on its own left it looking like the farm was still running
            //until the page happened to be reopened.
            RefreshLiquidDiviniumMenus();
            return;
        }
    }

    //Reached by unticking the box rather than by the timer running out. No status line for that --
    //you just turned it off yourself, so there is nothing to report.
    player DestroyDiviniumCountdown();
}

//Top-right status line for the farm starting and stopping. Deliberately NOT ShowDiviniumMessage:
//that one sits low and centre specifically to clear the game's own Liquid Divinium popup, and it is
//already busy reporting the running total. These are the start and stop lines, which want to be out
//of the way rather than stacked under the counter.
ShowDiviniumStatus(text, duration)
{
    self endon("disconnect");

    self notify("EndDiviniumStatus");
    self endon("EndDiviniumStatus");

    //That notify just killed the previous status thread, so its own teardown never ran -- clear
    //whatever it left on screen before making a new one, or they stack up invisibly
    self DestroyDiviniumStatus();

    self.DiviniumStatus = self createText("default", 1.4, 8, text, "RIGHT", 636, 40, 1, (1, 1, 1));

    wait (IsDefined(duration) ? duration : 4);

    self DestroyDiviniumStatus();
}

DestroyDiviniumStatus()
{
    if(IsDefined(self.DiviniumStatus))
    {
        self.DiviniumStatus DestroyHud();
        self.DiviniumStatus = undefined;
    }
}

DestroyDiviniumCountdown()
{
    if(IsDefined(self.DiviniumCountdown))
    {
        self.DiviniumCountdown DestroyHud();
        self.DiviniumCountdown = undefined;
    }
}

//M:SS. Built by hand because there is no string formatter here, and a countdown reading "2:5"
//instead of "2:05" is exactly the sort of thing a countdown gets judged on.
FormatDiviniumClock(seconds)
{
    if(!IsDefined(seconds) || seconds < 0)
        seconds = 0;

    mins = Int(seconds / 60);
    secs = (seconds % 60);

    return (mins + ":" + ((secs < 10) ? "0" : "") + secs);
}

//The game puts its OWN Liquid Divinium popup in the middle of the screen, and an iPrintlnBold lands
//squarely on top of it. This sits below that instead -- clear of the game's popup above and the ammo
//counter below.
ShowDiviniumMessage(text)
{
    self endon("disconnect");

    self notify("EndDiviniumMessage");
    self endon("EndDiviniumMessage");

    //That notify just killed the previous message's thread, so its own teardown never ran -- clear
    //whatever it left on screen before making a new one, or they stack up invisibly
    if(IsDefined(self.DiviniumMessage))
    {
        self.DiviniumMessage DestroyHud();
        self.DiviniumMessage = undefined;
    }

    self.DiviniumMessage = self createText("default", 1.5, 8, text, "CENTER", 320, 300, 1, (1, 1, 1));

    wait 3;

    if(IsDefined(self.DiviniumMessage))
    {
        self.DiviniumMessage DestroyHud();
        self.DiviniumMessage = undefined;
    }
}

//Liquid divinium is spent rolling for gobblegums in the front end, which GSC can't reach into. What it can do is farm the
//divinium(above) and do the in game equivalent of a roll: hand the player a random gum right now.
//megaOnly restricts the roll to Mega gums -- everything except the fixed set of 15 classics.
RollRandomGobblegum(player, megaOnly)
{
    if(!Is_Alive(player))
        return self iPrintlnBold("^1ERROR: ^7Player Has To Be Alive To Roll A Gobblegum");

    if(!IsDefined(level.bgb))
        return self iPrintlnBold("^1ERROR: ^7No Gobblegums Found");

    MenuBGB = [];
    bgb = GetArrayKeys(level.bgb);

    for(a = 0; a < bgb.size; a++)
    {
        if(Is_True(megaOnly) && IsClassicGobblegum(bgb[a]))
            continue;

        //Perkaholic is pointless in a Give All that already hands out every perk
        if(Is_True(megaOnly) && IsSubStr(bgb[a], "perkaholic"))
            continue;

        array::add(MenuBGB, bgb[a], 0);
    }

    if(!MenuBGB.size)
        return self iPrintlnBold("^1ERROR: ^7No Gobblegums Found");

    name = MenuBGB[RandomInt(MenuBGB.size)];

    //GivePlayerGobblegum takes a gum back if the player already has that one, so reroll rather than remove it
    if(IsDefined(player.bgb) && player.bgb == name)
        name = MenuBGB[RandomInt(MenuBGB.size)];

    if(IsDefined(player.bgb) && player.bgb == name)
        return;

    self GivePlayerGobblegum(name, player);
    player iPrintlnBold("Rolled: ^2" + GobblegumName(name));
}

//The interval is adjustable and now defaults to 1 second instead of the flat 20 it used to be, which
//made auto rolling look like it had stopped. 1 second is the useful floor -- handing a gum over runs
//the game's own chew animation, so rolling faster than that just stacks up behind it.
AutoRollGobblegums(player)
{
    player endon("disconnect");

    player.AutoRollGobblegums = BoolVar(player.AutoRollGobblegums);

    while(Is_True(player.AutoRollGobblegums))
    {
        if(Is_Alive(player) && !Is_True(player.is_drinking))
            self RollRandomGobblegum(player);

        wait AutoRollDelay(player);
    }
}

//The 15 classic (non-consumable) gums; every other registered gum is a Mega
IsClassicGobblegum(name)
{
    classics = Array("zm_bgb_always_done_swiftly", "zm_bgb_arms_grace", "zm_bgb_coagulant", "zm_bgb_in_plain_sight", "zm_bgb_stock_option", "zm_bgb_sword_flay", "zm_bgb_anywhere_but_here", "zm_bgb_danger_closest", "zm_bgb_armamental_accomplishment", "zm_bgb_firing_on_all_cylinders", "zm_bgb_arsenal_accelerator", "zm_bgb_lucky_crit", "zm_bgb_now_you_see_me", "zm_bgb_alchemical_antithesis", "zm_bgb_burned_out");

    return isInArray(classics, name);
}

AutoRollDelay(player)
{
    if(!IsDefined(player) || !IsDefined(player.AutoRollDelay) || player.AutoRollDelay < 1)
        return 1;

    return player.AutoRollDelay;
}

SetAutoRollDelay(seconds, player)
{
    seconds = IsDefined(seconds) ? Int(seconds) : 1;

    if(seconds < 1)
        seconds = 1;

    player.AutoRollDelay = seconds;
}

//The three of these are the whole unit story. The timer used to be whole minutes, which is why it was
//stored as minutes; it now runs as short as fifteen seconds, so the stored value is SECONDS. Minutes
//cannot express the bottom of that range without fractions, and a fractional LiquidsTimer would break
//both the Int() the slider used to apply to it and the once-a-minute countdown in the farm loop.
//
//The slider carries readable labels rather than a bare number, because "15, 30, 1, 2, 3" spanning two
//units on one row is a puzzle rather than a setting.
DiviniumTimerValues()
{
    return Array("15 Seconds", "30 Seconds", "1 Minute", "2 Minutes", "3 Minutes");
}

//Label to seconds. Anything unrecognised lands on three minutes rather than zero -- zero used to mean
//"run forever" and there is deliberately no unlimited setting.
DiviniumTimerSeconds(label)
{
    if(!IsDefined(label))
        return 180;

    if(label == "15 Seconds")
        return 15;

    if(label == "30 Seconds")
        return 30;

    if(label == "1 Minute")
        return 60;

    if(label == "2 Minutes")
        return 120;

    return 180;
}

//Seconds back to a label, so the slider opens on the value that is actually set and every message says
//the same thing the slider says. Banded rather than exact, so a remaining-time of 90 still reads
//sensibly and a value left over from the old minutes-based build cannot print as raw seconds.
DiviniumTimerLabel(seconds)
{
    if(!IsDefined(seconds) || seconds > 120)
        return "3 Minutes";

    if(seconds <= 15)
        return "15 Seconds";

    if(seconds <= 30)
        return "30 Seconds";

    if(seconds <= 60)
        return "1 Minute";

    return "2 Minutes";
}

//Seconds, always bounded to the range the slider offers.
LiquidDiviniumTimer(value, player)
{
    seconds = IsString(value) ? DiviniumTimerSeconds(value) : value;

    if(!IsDefined(seconds) || seconds < 15)
        seconds = 15;

    if(seconds > 180)
        seconds = 180;

    player.LiquidsTimer = seconds;

    //No RefreshMenu here. This fires on every tick of the slider, and rebuilding the whole page
    //mid-scroll fights the slider you're holding. The slider itself shows the value.
}

AllPlayersLiquidDiviniumTimer(value)
{
    //Called with no argument by "Apply This Timer To All Players", which means "whatever I have set
    //right now" -- read live so it can't hand out a value captured when the page was drawn.
    if(!IsDefined(value))
        value = IsDefined(self.LiquidsTimer) ? self.LiquidsTimer : 180;

    seconds = IsString(value) ? DiviniumTimerSeconds(value) : value;

    if(!IsDefined(seconds) || seconds < 15)
        seconds = 15;

    if(seconds > 180)
        seconds = 180;

    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsPlayer(player) || player util::is_bot())
            continue;

        self thread LiquidDiviniumTimer(seconds, player);
    }

    //The old "Disabled" branch is gone with the unlimited setting -- seconds is never zero now, so
    //that half of the message could never be reached.
    self iPrintlnBold("All Players Liquid Divinium Timer Set To ^2" + DiviniumTimerLabel(seconds));
}

//One option that takes a player all the way to Master Prestige and paragon level 1000, instead of having to work the
//Prestige slider first and then the Rank slider
MaxRankAndPrestige(player)
{
    if(Is_True(player.MaxRankRunning))
        return self iPrintlnBold("^1ERROR: ^7Already Setting This Player's Rank");
    player.MaxRankRunning = true;

    player endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    //Prestiging resets the rank xp, so the prestige has to be set before the rank
    if(player GetDStat("PlayerStatsList", "plevel", "StatValue") != 11)
    {
        SetPlayerPrestige(11, player);
        wait 0.5;
    }

    SetPlayerRank(1000, player);
    wait 0.5;

    player SetRank(player rank::getRankForXp(player rank::getRankXP()), player GetDStat("PlayerStatsList", "plevel", "StatValue"));

    wait 0.1;
    UploadStats(player);

    player.MaxRankRunning = undefined;
    self RefreshMenu(menu, curs, true);

    if(player != self)
        self iPrintlnBold("^2" + CleanName(player getName()) + ":^7 Set To ^2Level 1000 ^7& ^2Master Prestige");

    player iPrintlnBold("Set To ^2Level 1000 ^7& ^2Master Prestige");
}

AllChallenges(type = "Unlock", player)
{
    if(Is_True(player.AllChallenges))
        return;
    player.AllChallenges = true;

    player endon("disconnect");

    if(player != self)
    {
        self iPrintlnBold("^2" + CleanName(player getName()) + ":^7 " + type + " All Challenges ^2Started");
        self iPrintlnBold("You'll Be Notified When Complete");
    }
    
    player iPrintlnBold(type + " All Challenges ^2Started");
    player iPrintlnBold("You'll Be Notified When Complete");

    for(a = 512; a < 643; a++)
    {
        stat = SpawnStruct();
        stat.value = Int(TableLookup("gamedata/stats/zm/statsmilestones3.csv", 0, a, 2));
        stat.type = TableLookup("gamedata/stats/zm/statsmilestones3.csv", 0, a, 3);
        stat.name = TableLookup("gamedata/stats/zm/statsmilestones3.csv", 0, a, 4);
        stat.split = TableLookup("gamedata/stats/zm/statsmilestones3.csv", 0, a, 13);

        if(!IsDefined(stat.name) || stat.name == "lifetime_plevel" || !IsDefined(stat.value) || !IsDefined(stat.type))
            continue;

        switch(stat.type)
        {
            case "global":
                player SetDStat("PlayerStatsList", stat.name, "StatValue", (type == "Unlock") ? stat.value : 0);
                player SetDStat("PlayerStatsList", stat.name, "ChallengeValue", (type == "Unlock") ? stat.value : 0);
                break;

            case "attachment":
                if(IsDefined(stat.split) && stat.split.size)
                {
                    foreach(attachment in StrTok(stat.split, " "))
                    {
                        player SetDStat("attachments", attachment, "stats", stat.name, "StatValue", (type == "Unlock") ? stat.value : 0);
                        player SetDStat("attachments", attachment, "stats", stat.name, "ChallengeValue", (type == "Unlock") ? stat.value : 0);

                        for(b = 1; b < 7; b++)
                        {
                            player SetDStat("attachments", attachment, "stats", "challenge" + b, "StatValue", (type == "Unlock") ? stat.value : 0);
                            player SetDStat("attachments", attachment, "stats", "challenge" + b, "ChallengeValue", (type == "Unlock") ? stat.value : 0);
                        }
                    }
                }
                break;

            default:
                if(IsDefined(stat.split) && stat.split.size && type == "Unlock")
                {
                    toks = StrTok(stat.split, " ");

                    if(IsDefined(toks) && toks.size)
                    {
                        foreach(weapon in StrTok(stat.split, " "))
                            player AddWeaponStat(GetWeapon(weapon), stat.name, stat.value);
                    }
                }
                break;
        }

        wait 0.1;
    }

    player.AllChallenges = undefined;
    UploadStats(player);

    if(self != player)
        self iPrintlnBold("^2" + CleanName(player getName()) + ":^7 " + type + " All Challenges ^2Complete");
    
    player iPrintlnBold(type + " All Challenges ^2Completed");
}

PlayerWeaponRanks(type, player)
{
    if(Is_True(player.PlayerWeaponRanks))
        return;
    player.PlayerWeaponRanks = true;

    player endon("disconnect");

    for(a = 512; a < 548; a++)
    {
        foreach(weapon in StrTok(TableLookup("gamedata/stats/zm/statsmilestones3.csv", 0, a, 13), " "))
            player SetDStat("ItemStats", GetBaseWeaponItemIndex(GetWeapon(weapon)), "xp", (type == "Max") ? 665535 : 0);
    }

    wait 0.1;
    UploadStats(player);
    player.PlayerWeaponRanks = undefined;
}

SetPlayerRank(rank, player)
{
    player endon("disconnect");
    player AddRankXPValue("win", (((rank > 35) ? Int(TableLookup("gamedata/tables/zm/zm_paragonranktable.csv", 13, rank, (rank == 35 || rank == 1000) ? 7 : 2)) : Int(TableLookup("gamedata/tables/zm/zm_ranktable.csv", 0, (rank - 1), (rank == 35 || rank == 1000) ? 7 : 2))) - player GetDStat("PlayerStatsList", (rank > 35) ? "paragon_rankxp" : "rankxp", "StatValue")));
    
    wait 0.1;
    UploadStats(player);
}

SetPlayerPrestige(prestige, player)
{
    player endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    if(player GetDStat("PlayerStatsList", "plevel", "StatValue") == prestige)
        return;

    if(prestige == 11)
        SetPlayerRank(35, player);

    player SetDStat("PlayerStatsList", "plevel", "StatValue", prestige);
    player SetRank(player rank::getRankForXp(player rank::getRankXP()), player GetDStat("PlayerStatsList", "plevel", "StatValue"));

    wait 0.1;
    RefreshMenu(menu, curs);
    UploadStats(player);
}

CompleteDailyChallenges(player)
{
    player endon("disconnect");
    
    for(a = 768; a < 809; a++)
        player AddPlayerStat(TableLookup("gamedata/stats/zm/statsmilestones4.csv", 0, a, 4), Int(TableLookup("gamedata/stats/zm/statsmilestones4.csv", 0, a, 2)));

    wait 0.1;
    UploadStats(player);
}

UnlockAchievements(player)
{
    if(player != self)
    {
        self iPrintlnBold("^2" + CleanName(player getName()) + ":^7 Unlock Achievements ^2Started");
        self iPrintlnBold("You'll Be Notified When Complete");
    }
    
    player iPrintlnBold("Unlock Achievements ^2Started");
    player iPrintlnBold("You'll Be Notified When Complete");

    achievements = Array("CP_COMPLETE_PROLOGUE", "CP_COMPLETE_NEWWORLD", "CP_COMPLETE_BLACKSTATION", "CP_COMPLETE_BIODOMES", "CP_COMPLETE_SGEN", "CP_COMPLETE_VENGEANCE", "CP_COMPLETE_RAMSES", "CP_COMPLETE_INFECTION", "CP_COMPLETE_AQUIFER", "CP_COMPLETE_LOTUS", "CP_HARD_COMPLETE", "CP_REALISTIC_COMPLETE", "CP_CAMPAIGN_COMPLETE", "CP_FIREFLIES_KILL", "CP_UNSTOPPABLE_KILL", "CP_FLYING_WASP_KILL", "CP_TIMED_KILL", "CP_ALL_COLLECTIBLES", "CP_DIFFERENT_GUN_KILL", "CP_ALL_DECORATIONS", "CP_ALL_WEAPON_CAMOS", "CP_CONTROL_QUAD", "CP_MISSION_COLLECTIBLES", "CP_DISTANCE_KILL", "CP_OBSTRUCTED_KILL", "CP_MELEE_COMBO_KILL", "CP_COMPLETE_WALL_RUN", "CP_TRAINING_GOLD", "CP_COMBAT_ROBOT_KILL", "CP_KILL_WASPS", "CP_CYBERCORE_UPGRADE", "CP_ALL_WEAPON_ATTACHMENTS", "CP_TIMED_STUNNED_KILL", "CP_UNLOCK_DOA", "ZM_COMPLETE_RITUALS", "ZM_SPOT_SHADOWMAN", "ZM_GOBBLE_GUM", "ZM_STORE_KILL", "ZM_ROCKET_SHIELD_KILL", "ZM_CIVIL_PROTECTOR", "ZM_WINE_GRENADE_KILL", "ZM_MARGWA_KILL", "ZM_PARASITE_KILL", "MP_REACH_SERGEANT", "MP_REACH_ARENA", "MP_SPECIALIST_MEDALS", "MP_MULTI_KILL_MEDALS", "ZM_CASTLE_EE", "ZM_CASTLE_ALL_BOWS", "ZM_CASTLE_MINIGUN_MURDER", "ZM_CASTLE_UPGRADED_BOW", "ZM_CASTLE_MECH_TRAPPER", "ZM_CASTLE_SPIKE_REVIVE", "ZM_CASTLE_WALL_RUNNER", "ZM_CASTLE_ELECTROCUTIONER", "ZM_CASTLE_WUNDER_TOURIST", "ZM_CASTLE_WUNDER_SNIPER", "ZM_ISLAND_COMPLETE_EE", "ZM_ISLAND_DRINK_WINE", "ZM_ISLAND_CLONE_REVIVE", "ZM_ISLAND_OBTAIN_SKULL", "ZM_ISLAND_WONDER_KILL", "ZM_ISLAND_STAY_UNDERWATER", "ZM_ISLAND_THRASHER_RESCUE", "ZM_ISLAND_ELECTRIC_SHIELD", "ZM_ISLAND_DESTROY_WEBS", "ZM_ISLAND_EAT_FRUIT", "ZM_STALINGRAD_NIKOLAI", "ZM_STALINGRAD_WIELD_DRAGON", "ZM_STALINGRAD_TWENTY_ROUNDS", "ZM_STALINGRAD_RIDE_DRAGON", "ZM_STALINGRAD_LOCKDOWN", "ZM_STALINGRAD_SOLO_TRIALS", "ZM_STALINGRAD_BEAM_KILL", "ZM_STALINGRAD_STRIKE_DRAGON", "ZM_STALINGRAD_FAFNIR_KILL", "ZM_STALINGRAD_AIR_ZOMBIES", "ZM_GENESIS_EE", "ZM_GENESIS_SUPER_EE", "ZM_GENESIS_PACKECTOMY", "ZM_GENESIS_KEEPER_ASSIST", "ZM_GENESIS_DEATH_RAY", "ZM_GENESIS_GRAND_TOUR", "ZM_GENESIS_WARDROBE_CHANGE", "ZM_GENESIS_WONDERFUL", "ZM_GENESIS_CONTROLLED_CHAOS", "DLC2_ZOMBIE_ALL_TRAPS", "DLC2_ZOM_LUNARLANDERS", "DLC2_ZOM_FIREMONKEY", "DLC4_ZOM_TEMPLE_SIDEQUEST", "DLC4_ZOM_SMALL_CONSOLATION", "DLC5_ZOM_CRYOGENIC_PARTY", "DLC5_ZOM_GROUND_CONTROL", "ZM_DLC4_TOMB_SIDEQUEST", "ZM_DLC4_OVERACHIEVER", "ZM_PROTOTYPE_I_SAID_WERE_CLOSED", "ZM_ASYLUM_ACTED_ALONE", "ZM_THEATER_IVE_SEEN_SOME_THINGS");
    
    for(a = 0; a < achievements.size; a++)
    {
        player GiveAchievement(achievements[a]);
        wait 1; //Needed for ps4 use
    }

    if(player != self)
        self iPrintlnBold("^2" + CleanName(player getName()) + ":^7 Unlock Achievements ^2Complete");
    
    player iPrintlnBold("Unlock Achievements ^2Complete");
}

//Just the easter egg achievements, rather than the full Unlock All Achievements list which also hands
//over every campaign and multiplayer one. Those are a different thing and unlocking them by accident
//when you wanted the quests is not a small side effect.
//
//The list is the main-quest and side-quest completions across the zombies maps: the ritual and
//Shadowman ones for Shadows Of Evil, the bow and Der Eisendrache quest, Zetsubou, the Gorod Krovi
//dragon fight, both Revelations endings, Origins including Overachiever, and the older T6 remasters.
//
//ONE LINE, deliberately, like every other Array() here -- the bundled compiler mishandles a multi-line
//call and empties the array silently, which is how the mystery box list vanished once.
UnlockEasterEggAchievements(player)
{
    if(!IsDefined(player))
        player = self;

    if(player != self)
        self iPrintlnBold("^2" + CleanName(player getName()) + ":^7 EE Achievements ^2Started");

    player iPrintlnBold("Easter Egg Achievements ^2Started ^7-- You'll Be Notified");

    achievements = Array("ZM_COMPLETE_RITUALS", "ZM_SPOT_SHADOWMAN", "ZM_CIVIL_PROTECTOR", "ZM_CASTLE_EE", "ZM_CASTLE_ALL_BOWS", "ZM_CASTLE_UPGRADED_BOW", "ZM_ISLAND_COMPLETE_EE", "ZM_ISLAND_OBTAIN_SKULL", "ZM_STALINGRAD_FAFNIR_KILL", "ZM_STALINGRAD_RIDE_DRAGON", "ZM_STALINGRAD_WIELD_DRAGON", "ZM_GENESIS_EE", "ZM_GENESIS_SUPER_EE", "ZM_GENESIS_PACKECTOMY", "ZM_DLC4_TOMB_SIDEQUEST", "ZM_DLC4_OVERACHIEVER", "DLC4_ZOM_TEMPLE_SIDEQUEST", "DLC5_ZOM_CRYOGENIC_PARTY", "DLC5_ZOM_GROUND_CONTROL", "DLC2_ZOM_LUNARLANDERS", "DLC2_ZOM_FIREMONKEY", "DLC2_ZOMBIE_ALL_TRAPS", "ZM_PROTOTYPE_I_SAID_WERE_CLOSED", "ZM_ASYLUM_ACTED_ALONE", "ZM_THEATER_IVE_SEEN_SOME_THINGS");

    for(a = 0; a < achievements.size; a++)
    {
        player GiveAchievement(achievements[a]);

        //One second apart, same as the full unlock. Firing them back to back is what the original
        //comment there flagged as a problem on console.
        wait 1;
    }

    if(player != self)
        self iPrintlnBold("^2" + CleanName(player getName()) + ":^7 EE Achievements ^2Complete");

    player iPrintlnBold("Easter Egg Achievements ^2Complete");
}

SetClanTag(tag, player)
{
    switch(tag)
    {
        case "Black":
            tag = "^0";
            break;
        
        case "Red":
            tag = "^1";
            break;
        
        case "Green":
            tag = "^2";
            break;
        
        case "Yellow":
            tag = "^3";
            break;
        
        case "Blue":
            tag = "^4";
            break;
        
        case "Cyan":
            tag = "^5";
            break;
        
        case "Pink":
            tag = "^6";
            break;
        
        default:
            break;
    }
    
    player SetDStat("clanTagStats", "clanName", tag);
}

ClearCustomStats(player)
{
    player.CustomStatsArray = [];
}

CustomStatsValue(value, player)
{
    player.CustomStatsValue = value;
}

AddToCustomStats(stat, player)
{
    if(!IsDefined(player.CustomStatsArray))
        player.CustomStatsArray = [];
    
    if(isInArray(player.CustomStatsArray, stat))
        player.CustomStatsArray = ArrayRemove(player.CustomStatsArray, stat);
    else
        player.CustomStatsArray[player.CustomStatsArray.size] = stat;
}

SetCustomStats(player)
{
    if(!IsDefined(player.CustomStatsArray) || !player.CustomStatsArray.size)
        return self iPrintlnBold("^1ERROR: ^7No Stats Have Been Selected");
    
    player endon("disconnect");

    MenuBGB = [];
    bgb = GetArrayKeys(level.bgb);

    for(a = 0; a < bgb.size; a++)
        array::add(MenuBGB, bgb[a], 0);
    
    for(a = 0; a < player.CustomStatsArray.size; a++)
    {
        if(isInArray(MenuBGB, player.CustomStatsArray[a]))
            player SetDStat("ItemStats", level.bgb[player.CustomStatsArray[a]].item_index, "stats", "used", "StatValue", player.CustomStatsValue);
        else if(IsMapStat(player.CustomStatsArray[a], false))
            player SetDStat("PlayerStatsByMap", IsMapStat(player.CustomStatsArray[a], true), "stats", RemoveMapFromStat(player.CustomStatsArray[a]), "StatValue", player.CustomStatsValue);
        else
            player SetDStat("PlayerStatsList", player.CustomStatsArray[a], "StatValue", player.CustomStatsValue);
    }
    
    wait 0.1;
    UploadStats(player);
}

IsMapStat(stat, returnMap)
{
    mapNames = Array("zm_zod", "zm_factory", "zm_castle", "zm_island", "zm_stalingrad", "zm_genesis", "zm_prototype", "zm_asylum", "zm_sumpf", "zm_theater", "zm_cosmodrome", "zm_temple", "zm_moon", "zm_tomb");

    for(a = 0; a < mapNames.size; a++)
    {
        if(IsSubStr(stat, mapNames[a]))
            return returnMap ? mapNames[a] : true;
    }
    
    return returnMap ? undefined : false;
}

RemoveMapFromStat(stat)
{
    if(!IsMapStat(stat, false))
        return;
    
    mapStats = Array("score", "total_games_played", "total_rounds_survived", "highest_round_reached", "time_played_total", "total_downs");

    for(a = 0; a < mapStats.size; a++)
    {
        if(IsSubStr(stat, mapStats[a]) || mapStats[a] == stat)
            return mapStats[a];
    }

    return stat;
}

IsAllBGBStatsEnabled()
{
    MenuBGB = [];
    bgb = GetArrayKeys(level.bgb);

    for(a = 0; a < bgb.size; a++)
        array::add(MenuBGB, bgb[a], 0);
    
    if(IsDefined(MenuBGB) && MenuBGB.size)
    {
        for(a = 0; a < MenuBGB.size; a++)
        {
            if(!isInArray(self.CustomStatsArray, MenuBGB[a]))
                return false;
        }
    }
    
    return true;
}

AllBGBStats(player)
{
    MenuBGB = [];
    bgb = GetArrayKeys(level.bgb);

    for(a = 0; a < bgb.size; a++)
        array::add(MenuBGB, bgb[a], 0);
    
    if(IsDefined(MenuBGB) && MenuBGB.size)
    {
        if(!player IsAllBGBStatsEnabled())
        {
            for(a = 0; a < MenuBGB.size; a++)
            {
                if(!isInArray(player.CustomStatsArray, MenuBGB[a]))
                    self AddToCustomStats(MenuBGB[a], player);
            }
        }
        else
        {
            for(a = 0; a < MenuBGB.size; a++)
            {
                if(isInArray(player.CustomStatsArray, MenuBGB[a]))
                    self AddToCustomStats(MenuBGB[a], player);
            }
        }
    }
}

PlayerBoolStat(stat, player)
{
    player endon("disconnect");
    player SetDStat("PlayerStatsList", stat, "StatValue", !Int(player GetDStat("PlayerStatsList", stat, "StatValue")));

    wait 0.1;
    UploadStats(player);
}
//Redraws whichever page is showing a Liquid Divinium checkbox, so it unticks the moment the timer
//runs out instead of the next time the page happens to be opened. A checkbox is only read when the
//page is built, so clearing the flag on its own leaves it looking like the farm is still running.
//
//Every viewer is checked, not just the player being farmed for: the host can start this on somebody
//else, and it is the HOST's screen that has the stale tick on it.
RefreshLiquidDiviniumMenus()
{
    foreach(viewer in level.players)
    {
        if(!IsDefined(viewer) || !IsPlayer(viewer) || !viewer isInMenu(true))
            continue;

        menu = viewer getCurrent();

        if(!IsDefined(menu) || !IsString(menu))
            continue;

        if(menu == "Liquid Divinium" || menu == "Liquid Divinium Players" || menu == "All Players Profile Management")
            viewer RefreshMenu(menu, viewer getCursor(), true);
    }
}
