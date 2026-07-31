PopulateMapChallenges(menu)
{
    switch(menu)
    {
        case "Map Challenges":
            if(!IsDefined(self.mapChallengesPlayer))
                self.mapChallengesPlayer = (IsDefined(level.players) && level.players.size) ? level.players[0] : self;

            playerArray = [];

            foreach(player in level.players)
                playerArray[playerArray.size] = CleanName(player getName()) + " [" + player GetEntityNumber() + "]";

            self addMenu("Challenges");
                self addOptSlider("Player", ::SetMapChallengesPlayer, playerArray);
                self addOpt("");

                if(IsDefined(self.mapChallengesPlayer._challenges))
                    mapChallenge = Array(self.mapChallengesPlayer._challenges.challenge_1, self.mapChallengesPlayer._challenges.challenge_2, self.mapChallengesPlayer._challenges.challenge_3);
                else if(IsDefined(self.mapChallengesPlayer.s_challenges))
                    mapChallenge = Array(self.mapChallengesPlayer.s_challenges.a_challenge_1, self.mapChallengesPlayer.s_challenges.a_challenge_2, self.mapChallengesPlayer.s_challenges.a_challenge_3);


                if(IsDefined(mapChallenge) && mapChallenge.size)
                {
                    for(a = 0; a < mapChallenge.size; a++)
                        self addOptBool(self.mapChallengesPlayer flag::get("flag_player_completed_challenge_" + mapChallenge[a].n_index), ReturnMapChallengeIString(mapChallenge[a].str_notify), ::MapCompleteChallenge, mapChallenge[a], self.mapChallengesPlayer);
                }
                else
                {
                    self addOpt("Map Challenges Not Supported");
                }
            break;
    }
}

//Easter Egg completion
//This runs every easter egg step the menu already knows how to do for the current map, then marks the easter egg as
//completed on every player's profile -- the Dark Ops stat the game uses to decide whether the easter egg is done, plus
//that map's achievements(which is what actually unlocks the easter egg achievement).
//
//Worth knowing: the ending cutscene on the big DLC quests is played by the map's own scripted sequence. This gets the
//quest steps done and the profile credit awarded, but it can't force a cutscene that the map itself hasn't reached.

GetMapEEStat(super)
{
    switch(level.script)
    {
        case "zm_zod":
            return Is_True(super) ? "DARKOPS_ZOD_SUPER_EE" : "DARKOPS_ZOD_EE";

        case "zm_factory":
            return Is_True(super) ? "DARKOPS_FACTORY_SUPER_EE" : "DARKOPS_FACTORY_EE";

        case "zm_castle":
            return Is_True(super) ? "DARKOPS_CASTLE_SUPER_EE" : "DARKOPS_CASTLE_EE";

        case "zm_island":
            return Is_True(super) ? "DARKOPS_ISLAND_SUPER_EE" : "DARKOPS_ISLAND_EE";

        case "zm_stalingrad":
            return Is_True(super) ? "DARKOPS_STALINGRAD_SUPER_EE" : "DARKOPS_STALINGRAD_EE";

        case "zm_genesis":
            return Is_True(super) ? "DARKOPS_GENESIS_SUPER_EE" : "DARKOPS_GENESIS_EE";

        default:
            return undefined;
    }
}

//The token each of this map's achievements has in its name
GetMapAchievementToken()
{
    switch(level.script)
    {
        case "zm_zod":
            return "ZM_";

        case "zm_castle":
            return "ZM_CASTLE";

        case "zm_island":
            return "ZM_ISLAND";

        case "zm_stalingrad":
            return "ZM_STALINGRAD";

        case "zm_genesis":
            return "ZM_GENESIS";

        case "zm_prototype":
            return "ZM_PROTOTYPE";

        case "zm_asylum":
            return "ZM_ASYLUM";

        case "zm_theater":
            return "ZM_THEATER";

        case "zm_cosmodrome":
            return "DLC2_ZOM";

        case "zm_temple":
            return "DLC4_ZOM_TEMPLE";

        case "zm_moon":
            return "DLC5_ZOM";

        case "zm_tomb":
            return "ZM_DLC4";

        default:
            return undefined;
    }
}

GetMapAchievements()
{
    token = GetMapAchievementToken();
    found = [];

    if(!IsDefined(token))
        return found;

    all = Array("ZM_COMPLETE_RITUALS", "ZM_SPOT_SHADOWMAN", "ZM_GOBBLE_GUM", "ZM_STORE_KILL", "ZM_ROCKET_SHIELD_KILL", "ZM_CIVIL_PROTECTOR", "ZM_WINE_GRENADE_KILL", "ZM_MARGWA_KILL", "ZM_PARASITE_KILL", "ZM_CASTLE_EE", "ZM_CASTLE_ALL_BOWS", "ZM_CASTLE_MINIGUN_MURDER", "ZM_CASTLE_UPGRADED_BOW", "ZM_CASTLE_MECH_TRAPPER", "ZM_CASTLE_SPIKE_REVIVE", "ZM_CASTLE_WALL_RUNNER", "ZM_CASTLE_ELECTROCUTIONER", "ZM_CASTLE_WUNDER_TOURIST", "ZM_CASTLE_WUNDER_SNIPER", "ZM_ISLAND_COMPLETE_EE", "ZM_ISLAND_DRINK_WINE", "ZM_ISLAND_CLONE_REVIVE", "ZM_ISLAND_OBTAIN_SKULL", "ZM_ISLAND_WONDER_KILL", "ZM_ISLAND_STAY_UNDERWATER", "ZM_ISLAND_THRASHER_RESCUE", "ZM_ISLAND_ELECTRIC_SHIELD", "ZM_ISLAND_DESTROY_WEBS", "ZM_ISLAND_EAT_FRUIT", "ZM_STALINGRAD_NIKOLAI", "ZM_STALINGRAD_WIELD_DRAGON", "ZM_STALINGRAD_TWENTY_ROUNDS", "ZM_STALINGRAD_RIDE_DRAGON", "ZM_STALINGRAD_LOCKDOWN", "ZM_STALINGRAD_SOLO_TRIALS", "ZM_STALINGRAD_BEAM_KILL", "ZM_STALINGRAD_STRIKE_DRAGON", "ZM_STALINGRAD_FAFNIR_KILL", "ZM_STALINGRAD_AIR_ZOMBIES", "ZM_GENESIS_EE", "ZM_GENESIS_SUPER_EE", "ZM_GENESIS_PACKECTOMY", "ZM_GENESIS_KEEPER_ASSIST", "ZM_GENESIS_DEATH_RAY", "ZM_GENESIS_GRAND_TOUR", "ZM_GENESIS_WARDROBE_CHANGE", "ZM_GENESIS_WONDERFUL", "ZM_GENESIS_CONTROLLED_CHAOS", "DLC2_ZOMBIE_ALL_TRAPS", "DLC2_ZOM_LUNARLANDERS", "DLC2_ZOM_FIREMONKEY", "DLC4_ZOM_TEMPLE_SIDEQUEST", "DLC4_ZOM_SMALL_CONSOLATION", "DLC5_ZOM_CRYOGENIC_PARTY", "DLC5_ZOM_GROUND_CONTROL", "ZM_DLC4_TOMB_SIDEQUEST", "ZM_DLC4_OVERACHIEVER", "ZM_PROTOTYPE_I_SAID_WERE_CLOSED", "ZM_ASYLUM_ACTED_ALONE", "ZM_THEATER_IVE_SEEN_SOME_THINGS");

    for(a = 0; a < all.size; a++)
    {
        //Shadows Of Evil is the odd one out -- its achievements have no map token, so they're picked by name
        if(level.script == "zm_zod")
        {
            zod = Array("ZM_COMPLETE_RITUALS", "ZM_SPOT_SHADOWMAN", "ZM_STORE_KILL", "ZM_ROCKET_SHIELD_KILL", "ZM_CIVIL_PROTECTOR", "ZM_WINE_GRENADE_KILL", "ZM_MARGWA_KILL", "ZM_PARASITE_KILL");

            if(isInArray(zod, all[a]))
                found[found.size] = all[a];

            continue;
        }

        if(IsSubStr(all[a], token))
            found[found.size] = all[a];
    }

    return found;
}

IsMapEasterEggComplete()
{
    stat = GetMapEEStat();

    if(!IsDefined(stat))
        return false;

    host = bot::get_host_player();

    if(!IsDefined(host))
        return false;

    return Is_True(Int(host GetDStat("PlayerStatsList", stat, "StatValue")));
}

CompleteMapEasterEgg()
{
    if(Is_True(level.CompletingEasterEgg))
        return self iPrintlnBold("^1ERROR: ^7The Easter Egg Is Already Being Completed");
    level.CompletingEasterEgg = true;

    self endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    self iPrintlnBold("Completing Easter Egg -- ^2Started");
    self iPrintlnBold("You'll Be Notified When It's Done");

    //Step 1 -- run every easter egg step this menu already has a script for on this map
    self RunMapEasterEggSteps();

    //Step 2 -- credit every player with the easter egg on their profile
    stat = GetMapEEStat();
    achievements = GetMapAchievements();

    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsPlayer(player) || player util::is_bot())
            continue;

        if(IsDefined(stat))
        {
            player SetDStat("PlayerStatsList", stat, "StatValue", 1);
            player SetDStat("PlayerStatsList", stat, "ChallengeValue", 1);
        }

        player thread GiveMapEEAchievements(achievements);
    }

    wait 1;

    foreach(player in level.players)
    {
        if(IsDefined(player) && IsPlayer(player) && !player util::is_bot())
            UploadStats(player);
    }

    level.CompletingEasterEgg = undefined;

    self RefreshMenu(menu, curs, true);
    self iPrintlnBold("Easter Egg -- ^2Complete");

    //Only worth flagging when the player got nothing at all -- maps like Origins have no separate
    //profile stat but DO award their achievements, so the old message was misleading there
    if(!IsDefined(stat) && (!IsDefined(achievements) || !achievements.size))
        self iPrintlnBold("^3Note: ^7This Map Has No Easter Egg Stat Or Achievement To Award");

    //Step 3 -- on maps whose quest ends in a real cutscene, play it and end the game the same way
    //the map's own quest code does
    self PlayMapOutroCutscene();
}

//The ending cutscenes, lifted VERBATIM from each map's own quest-complete code (movie names, DRM
//keys, fade timings and all) -- this is exactly what the game runs when the easter egg is finished
//legitimately, including Treyarch's own devgui skip on Origins, which sets the Samantha portal
//clientfield and calls the completion sequence directly. Maps whose endings are in-engine scenes
//rather than movies (Shadows, Der Eisendrache, Zetsubou) have nothing to play here.
PlayMapOutroCutscene()
{
    switch(level.script)
    {
        case "zm_tomb": //Origins
            level clientfield::set("ee_sam_portal", 2);
            level flag::set("ee_samantha_released");
            level lui::prime_movie("zm_outro_tomb", 0, "");
            level.sndgameovermusicoverride = "game_over_ee";
            OutroFreezePlayers(true);
            level flag::clear("spawn_zombies");
            PlaySoundAtPosition("zmb_squest_whiteout", (0, 0, 0));
            level lui::screen_fade_out(1, "white", "starting_ee_screen");
            level thread lui::play_movie("zm_outro_tomb", "fullscreen", 0, 0, "");
            level lui::screen_fade_out(0, "black", "starting_ee_screen");
            level waittill("movie_done");
            level notify("end_game");
            level thread lui::screen_fade_in(2, "black", "starting_ee_screen");
            wait 1.5;
            OutroFreezePlayers(false);
            return true;

        case "zm_genesis": //Revelations
            level lui::prime_movie("zm_genesis_outro", 0, "TDCIWGg1ckRAkdSa3Bip7lMzQhTp+sjnC8dDCTB0cSAAAAAAAAAAAA==");
            OutroFreezePlayers(true);
            level thread lui::screen_fade_out(1);
            wait 0.95;
            level flag::clear("spawn_zombies");
            level lui::play_movie("zm_genesis_outro", "fullscreen", 0, 0, "TDCIWGg1ckRAkdSa3Bip7lMzQhTp+sjnC8dDCTB0cSAAAAAAAAAAAA==");
            level clientfield::set("GenesisEndGameEEScreen", 1);
            level notify("end_game");
            level thread OutroDelayedFadeIn(1, 2);
            wait 3;
            OutroFreezePlayers(false);
            return true;

        case "zm_stalingrad": //Gorod Krovi
            level lui::prime_movie("zm_stalingrad", 0, "VIvR+pb5utWUBysldVJJQSj+DhzuxPYKm2r8qvF0IaIAAAAAAAAAAA==");
            OutroFreezePlayers(true);
            level lui::screen_fade_out(0.25);
            PlaySoundAtPosition("zmb_outro_tbc_start", (0, 0, 0));
            level lui::play_movie("zm_stalingrad", "fullscreen", 0, 0, "VIvR+pb5utWUBysldVJJQSj+DhzuxPYKm2r8qvF0IaIAAAAAAAAAAA==");
            level notify("end_game");
            level thread OutroDelayedFadeIn(1, 1);
            OutroFreezePlayers(false);
            return true;
    }

    return false;
}

OutroFreezePlayers(frozen)
{
    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsPlayer(player))
            continue;

        player FreezeControls(Is_True(frozen));

        if(Is_True(frozen))
            player EnableInvulnerability();
        else
            player DisableInvulnerability();
    }
}

OutroDelayedFadeIn(waitTime, fadeTime)
{
    wait waitTime;
    level lui::screen_fade_in(fadeTime);
}

GiveMapEEAchievements(achievements)
{
    self endon("disconnect");

    if(!IsDefined(achievements) || !achievements.size)
        return;

    for(a = 0; a < achievements.size; a++)
    {
        self GiveAchievement(achievements[a]);
        wait 1; //Spacing them out is needed, the game drops them if they're all fired at once
    }
}

//The same steps Complete Easter Egg chains, exposed one at a time so a single stage can be pushed
//without running the whole quest. Each carries the level flag that says whether it's already done,
//so the menu can show its real state rather than a toggle that forgets.
PopulateEasterEggSteps(menu)
{
    steps = GetMapEasterEggSteps();

    self addMenu("Easter Egg Steps");

        if(IsDefined(steps) && steps.size)
        {
            for(a = 0; a < steps.size; a++)
                self addOptBool(IsEEStepDone(steps[a]), steps[a].label, ::RunEasterEggStep, steps[a]);
        }
        else
        {
            self addOpt("No Individual Steps Scripted For This Map");
        }
}

MakeEEStep(label, flag, fnc)
{
    step = SpawnStruct();

    step.label = label;
    step.flag = flag;
    step.fnc = fnc;

    return step;
}

GetMapEasterEggSteps()
{
    steps = [];

    switch(level.script)
    {
        case "zm_castle": //Der Eisendrache
            steps[steps.size] = MakeEEStep("Turn On Power", "power_on", ::ActivatePower);
            steps[steps.size] = MakeEEStep("Charge Soul Catchers", "soul_catchers_charged", ::FeedDragons);
            steps[steps.size] = MakeEEStep("Activate Pack-A-Punch", "pap_reform_available", ::CastleActivatePAP);
            steps[steps.size] = MakeEEStep("Enable Landing Pads", undefined, ::EnableAllLandingPads);
            steps[steps.size] = MakeEEStep("Disco Inferno", "ee_disco_inferno", ::DiscoInferno);
            steps[steps.size] = MakeEEStep("Claw Hat", "ee_claw_hat", ::ClawHat);
            break;

        case "zm_genesis": //Revelations
            steps[steps.size] = MakeEEStep("Turn On All Power", "all_power_on", ::RevelationsPowerOn);
            steps[steps.size] = MakeEEStep("Trap The Apothicon", "apothicon_trapped", ::TrapApothicon);
            steps[steps.size] = MakeEEStep("Free Pack-A-Punch", "apotho_pack_freed", ::RevelationsFreePackAPunch);
            steps[steps.size] = MakeEEStep("Damage Tombstones", "character_stones_done", ::DamageTombstones);
            break;

        case "zm_theater": //Kino Der Toten
            steps[steps.size] = MakeEEStep("Turn On Power", "power_on", ::ActivatePower);
            steps[steps.size] = MakeEEStep("Door Knocking Combination", "snd_zhdegg_activate", ::CompleteDoorKnockingCombination);
            steps[steps.size] = MakeEEStep("Samantha's Hide And Seek", "snd_zhdegg_completed", ::SamanthasHideAndSeekSong);
            steps[steps.size] = MakeEEStep("Meteor Song", "snd_song_completed", ::CompleteMeteorEE);
            break;

        case "zm_asylum": //Verruckt
            steps[steps.size] = MakeEEStep("Turn On Power", "power_on", ::ActivatePower);
            steps[steps.size] = MakeEEStep("Hide And Seek Song", "snd_zhdegg_completed", ::VerrucktHideAndSeekSong);
            steps[steps.size] = MakeEEStep("Lullaby For A Dead Man", undefined, ::VerrucktLullabyForADeadMan);
            break;

        case "zm_sumpf": //Shi No Numa
            steps[steps.size] = MakeEEStep("Hide And Seek", "snd_zhdegg_completed", ::ShinoHideAndSeek);
            steps[steps.size] = MakeEEStep("The One Song", undefined, ::ShinoTheOneSong);
            break;

        case "zm_prototype": //Nacht Der Untoten
            steps[steps.size] = MakeEEStep("Hide And Seek Song", "snd_zhdegg_completed", ::SamanthasHideAndSeekSong);
            steps[steps.size] = MakeEEStep("Undone Song", undefined, ::NachtUndoneSong);
            break;

        case "zm_tomb": //Origins -- the staff puzzles are the quest's gating work
            steps[steps.size] = MakeEEStep("Ice Tiles", "ice_puzzle_1_complete", ::CompleteIceTiles);
            steps[steps.size] = MakeEEStep("Ice Tombstones", "ice_puzzle_2_complete", ::CompleteIceTombstones);
            steps[steps.size] = MakeEEStep("Wind Rings", "air_puzzle_1_complete", ::CompleteWindRings);
            steps[steps.size] = MakeEEStep("Wind Smoke", "air_puzzle_2_complete", ::CompleteWindSmoke);
            steps[steps.size] = MakeEEStep("Fire Cauldrons", "fire_puzzle_1_complete", ::ComepleteFireCauldrons);
            steps[steps.size] = MakeEEStep("Fire Torches", "fire_puzzle_2_complete", ::CompleteFireTorches);
            steps[steps.size] = MakeEEStep("Lightning Song", "electric_puzzle_1_complete", ::CompleteLightningSong);
            steps[steps.size] = MakeEEStep("Lightning Dials", "electric_puzzle_2_complete", ::CompleteLightningDials);
            steps[steps.size] = MakeEEStep("Open Crypt", "crypt_opened", ::OpenOriginsCrypt);
            break;
    }

    return steps;
}

IsEEStepDone(step)
{
    if(!IsDefined(step) || !IsDefined(step.flag))
        return false;

    return Is_True(level flag::get(step.flag));
}

RunEasterEggStep(step)
{
    if(!IsDefined(step) || !IsDefined(step.fnc))
        return;

    if(IsEEStepDone(step))
        return self iPrintlnBold("^1ERROR: ^7That Step Is Already Complete");

    menu = self getCurrent();
    curs = self getCursor();

    self thread [[ step.fnc ]]();

    wait 1;
    self RefreshMenu(menu, curs, true);
}

//Chains the map's own easter egg helpers so the quest itself is pushed as far forward as the menu can take it
RunMapEasterEggSteps()
{
    self endon("disconnect");

    switch(level.script)
    {
        case "zm_castle": //Der Eisendrache
            if(!level flag::get("power_on"))
                self ActivatePower();

            wait 1;

            if(!level flag::get("soul_catchers_charged"))
                self FeedDragons();

            wait 1;

            if(!level flag::get("pap_reform_available"))
                self CastleActivatePAP();

            wait 1;

            if(!AreLandingPadsEnabled())
                self EnableAllLandingPads();

            wait 1;

            if(!level flag::get("ee_disco_inferno"))
                self DiscoInferno();

            wait 1;

            if(!level flag::get("ee_claw_hat"))
                self ClawHat();
            break;

        case "zm_genesis": //Revelations
            if(!level flag::get("all_power_on"))
                self RevelationsPowerOn();

            wait 1;

            if(!level flag::get("apothicon_trapped"))
                self TrapApothicon();

            wait 1;

            if(!level flag::get("apotho_pack_freed"))
                self RevelationsFreePackAPunch();

            wait 1;

            if(!level flag::get("character_stones_done"))
                self DamageTombstones();
            break;

        case "zm_theater": //Kino Der Toten
            if(!level flag::get("power_on"))
                self ActivatePower();

            wait 1;

            if(!level flag::get("snd_zhdegg_activate"))
                self CompleteDoorKnockingCombination();

            wait 1;

            if(!level flag::get("snd_zhdegg_completed"))
                self SamanthasHideAndSeekSong();

            wait 1;

            if(!level flag::get("snd_song_completed"))
                self CompleteMeteorEE();
            break;

        case "zm_asylum": //Verruckt
            if(!level flag::get("power_on"))
                self ActivatePower();

            wait 1;

            if(!level flag::get("snd_zhdegg_completed"))
                self VerrucktHideAndSeekSong();

            wait 1;

            if(!Is_True(level.VerrucktLullaby))
                self VerrucktLullabyForADeadMan();
            break;

        case "zm_sumpf": //Shi No Numa
            if(!level flag::get("snd_zhdegg_completed"))
                self ShinoHideAndSeek();

            wait 1;

            if(!Is_True(level.ShinoTheOneSong))
                self ShinoTheOneSong();
            break;

        case "zm_prototype": //Nacht Der Untoten
            if(!level flag::get("snd_zhdegg_completed"))
                self SamanthasHideAndSeekSong();

            wait 1;

            if(!Is_True(level.NachtUndoneSong))
                self NachtUndoneSong();
            break;

        default:
            //Nothing scripted for this map -- the profile credit below still gets awarded
            break;
    }

    wait 1;
}

SetMapChallengesPlayer(playerName)
{
    foreach(player in level.players)
    {
        if(CleanName(player getName()) + " [" + player GetEntityNumber() + "]" == playerName) //I included the players entity number for the case two players have the same name
            self.mapChallengesPlayer = player;
    }

    self RefreshMenu(self getCurrent(), self getCursor());
}

MapCompleteChallenge(challenge, player)
{
    if(!IsDefined(challenge) || player flag::get("flag_player_completed_challenge_" + challenge.n_index))
        return;

    player endon("disconnect");

    curs = self getCursor();
    menu = self getCurrent();

    for(a = 0; a < challenge.n_count; a++)
    {
        player notify(challenge.str_notify);
        wait 0.01;
    }

    player flag::wait_till("flag_player_completed_challenge_" + challenge.n_index);
    self RefreshMenu(menu, curs);
}

ReturnMapChallengeIString(challenge)
{
    challengeTok = StrTok(challenge, "_");
    return ToUpper(level.script) + "_CHALLENGE_" + challengeTok[2] + "_" + challengeTok[3];
}

//A trap's .target is the name of its component group and is unique and readable per trap, so it is
//the best label available (_zm_traps.gsc:138 uses it to find the trap's parts). Its ._trap_type is
//the trap flavour -- "electric", "fire" -- and makes a reasonable fallback.
TrapDisplayName(trap, index)
{
    if(!IsDefined(trap))
        return "Trap " + (index + 1);

    if(IsDefined(trap.target) && trap.target != "")
        return CleanString(trap.target);

    if(IsDefined(trap._trap_type) && trap._trap_type != "")
        return CleanString(trap._trap_type) + " Trap " + (index + 1);

    return "Trap " + (index + 1);
}

//Fires a trap the way a player standing at it would: by notifying its USE TRIGGER, not the trap
//itself. _zm_traps.gsc:305 threads the use handler onto each _trap_use_trigs entry and :323 has that
//handler sitting on waittill("trigger", who). The trap entity's own "trigger" belongs to its damage
//volume and expects a touching zombie, so notifying the trap directly does nothing useful.
ActivateZombieTrap(index)
{
    if(!IsDefined(level.menu_traps) || !IsDefined(level.menu_traps[index]))
        return;

    trap = level.menu_traps[index];

    if(!IsDefined(trap._trap_use_trigs) || !trap._trap_use_trigs.size)
        return;

    //Skip the cooldown. _zm_traps.gsc:332 refuses the trigger while _trap_in_use is set, and during
    //that window the handler is not even parked on its waittill -- it is blocked waiting for the
    //trap to finish -- so a second press is not rejected, it is never received at all. This is the
    //game's OWN short-circuit, lifted from trap_disable (_zm_traps.gsc:1098-1103): drop the cooldown
    //to nothing, tell the trap it is done, and wait for it to report itself available again.
    //"trap_deactivate" goes first so the running trap tears itself down properly and clears its own
    //visuals, rather than leaving a stale timer that would cut the NEXT activation short.
    if(Is_True(trap._trap_in_use))
    {
        trap._trap_cooldown_time = 0.05;
        trap notify("trap_deactivate");
        trap notify("trap_done");

        trap util::waittill_any_timeout(3, "available");
    }

    //The use handler charges the player before it fires (_zm_traps.gsc:335), and a cost of 0 always
    //passes, so this is what makes the trap free from the menu
    savedCost = trap.zombie_cost;
    trap.zombie_cost = 0;

    //One trigger is enough -- they all drive the same trap, and the first press sets _trap_in_use so
    //the others would be refused anyway
    trap._trap_use_trigs[0] notify("trigger", self);

    wait 0.1;

    if(IsDefined(trap))
        trap.zombie_cost = savedCost;
}

ActivateAllZombieTraps()
{
    if(IsDefined(level.menu_traps) && level.menu_traps.size)
    {
        for(a = 0; a < level.menu_traps.size; a++)
            self thread ActivateZombieTrap(a);
    }

    //Sentry turrets count as traps for this purpose, and they are a separate system -- _zm_auto_turret
    //rather than _zm_traps -- so they are not in level.menu_traps and were being left behind. Ascension
    //and Revelations are the maps that have them; anywhere else this finds nothing and does nothing.
    self thread ActivateAllSentryTurrets();
}

//Driven the same way as a trap: by notifying the USE TRIGGER a player would walk up to, not the turret
//itself. Stock locates these by script_noteworthy rather than targetname, which is why a targetname
//sweep for "turret" finds the models and misses the thing that starts one.
//
//Two blockers in auto_turret_think that a plain notify walks straight into, and the first attempt at
//this hit both:
//
//COST. The handler refuses outright if can_player_purchase fails -- it plays the deny sound and
//continues, so the notify is received and thrown away. level.auto_turret_cost is zeroed around the
//notify for the same reason the trap code zeroes zombie_cost, and restored straight after.
//
//POWER. The think thread sits on flag::wait_till("power_on") BEFORE it ever reaches its trigger wait,
//so with the power off there is nothing listening at all and the notify vanishes. That is the same
//shape of bug as the staff bench and the gramophone, and there is no way around it -- the turret
//genuinely is not armed yet. Reported rather than failing quietly.
ActivateAllSentryTurrets()
{
    self endon("disconnect");

    //Stock's own array where it exists, since that is what the think threads were built from
    turrets = IsDefined(level.auto_turret_array) ? level.auto_turret_array : GetEntArray("auto_turret_trigger", "script_noteworthy");

    if(!IsDefined(turrets) || !turrets.size)
        return;

    if(IsDefined(level.flag) && IsDefined(level.flag["power_on"]) && !level flag::get("power_on"))
        return self iPrintlnBold("^1Turrets Need Power ^7-- turn the power on first");

    savedCost = level.auto_turret_cost;
    level.auto_turret_cost = 0;

    for(a = 0; a < turrets.size; a++)
    {
        if(!IsDefined(turrets[a]))
            continue;

        turrets[a] notify("trigger", self);

        //Spread out rather than fired in one frame, the same as the traps -- each one starts its own
        //think, spawns a sound origin and enables a vehicle.
        util::wait_network_frame();
        wait 0.15;
    }

    //Restored even if a turret refused, so a declined activation cannot leave them permanently free
    if(IsDefined(savedCost))
        level.auto_turret_cost = savedCost;
}

ActivatePower()
{
    if(level flag::get("power_on"))
        return self iPrintlnBold("^1ERROR: ^7Power Has Already Been Turned On");

    //Moved up from below the switch scan so it covers the Origins branch too -- that one waits on
    //a flag the map sets, and a wait with no endon outlives the player who started it.
    self endon("disconnect");

    curs = self getCursor();
    menu = self getCurrent();

    //Origins has no power switch to find. Power there IS the six zone-capture generators: the map
    //sets power_on only once all six are player-controlled, so the scan below matched nothing and
    //this option quietly did nothing on that map -- it did not even print an error, because the
    //no-switch path returns silently.
    if(ReturnMapName() == "Origins")
    {
        if(!self CaptureAllOriginsGenerators())
            return;

        //Set by the map's own pack_a_punch_think once the sixth generator lands, not by us
        level flag::wait_till("power_on");

        return self RefreshMenu(menu, curs);
    }

    foundSwitch = false;
    switches = Array("use_power_switch", "use_master_switch", "use_elec_switch", "power_trigger_left", "power_trigger_right", "use_power_switch_vk");

    for(a = 0; a < switches.size; a++)
    {
        rightSwitch = GetEnt(switches[a], "targetname");

        if(IsDefined(rightSwitch))
        {
            foundSwitch = true;
            rightSwitch notify("trigger", self);
        }
    }

    if(!foundSwitch)
        return;

    level flag::wait_till("power_on");

    if(ReturnMapName() == "Gorod Krovi")
    {
        self TriggerSophia();
        wait 1;
    }

    self RefreshMenu(menu, curs);
}

SamanthasHideAndSeekSong()
{
    if(level flag::get("snd_zhdegg_completed"))
        return self iPrintlnBold("^1ERROR: ^7Samantha's Hide & Seek Has Already Been Completed");

    if(ReturnMapName() == "Kino Der Toten" && !level flag::get("snd_zhdegg_activate"))
        return self iPrintlnBold("^1ERROR: ^7Samantha's Hide & Seek Can't Be Completed Until The Door Knocking Combination Has Been Completed");


    curs = self getCursor();
    menu = self getCurrent();

    if(!level flag::get("snd_zhdegg_activate"))
    {
        TriggerUniTrigger(struct::get_array("zhdaudio_button", "targetname"), "trigger_activated");
        wait 3;
    }

    trigger = struct::get("s_ballerina_start", "targetname");
    trigger notify("trigger_activated");

    wait 0.5;
    ballerinas = struct::get_array("s_ballerina_timed", "targetname");

    for(a = 0; a < ballerinas.size; a++)
    {
        foreach(index, ballerina in ballerinas)
        {
            if(IsDefined(ballerinas[index].var_ac086ffb))
                ballerinas[index].var_ac086ffb notify("damage", 100, self, (0, 0, 0), (0, 0, 0), "MOD_BULLET", "tag_origin", "", "", level.start_weapon);
        }

        wait 0.1;
    }

    wait 0.5;
    trigger = struct::get("s_ballerina_end", "targetname");
    trigger notify("trigger_activated");

    level flag::wait_till("snd_zhdegg_completed");

    if(Is_True(level.StartedSamanthaSong))
        level.StartedSamanthaSong = BoolVar(level.StartedSamanthaSong);
    
    self RefreshMenu(menu, curs);
}

SpawnSacrificedZombie(goalEnt)
{
    zombie = zombie_utility::spawn_zombie(level.zombie_spawners[0]);

    if(IsDefined(zombie))
    {
        //NO endon here -- see ServerSpawnZombie in aispawner.gsc for the full reasoning. A GSC call
        //makes no thread of its own, so this registered on the caller and killed it whenever the
        //zombie died. Guards below replace it.
        wait 0.1;

        if(!IsDefined(zombie))
            return zombie;

        zombie zombie_utility::makezombiecrawler(true);
        target = goalEnt.origin;

        if(!IsDefined(zombie))
            return zombie;

        linker = Spawn("script_origin", zombie.origin);
        linker.origin = zombie.origin;
        linker.angles = zombie.angles;

        zombie LinkTo(linker);
        linker MoveTo(target, 0.01);

        linker waittill("movedone");

        if(IsDefined(zombie))
            zombie Unlink();

        //Unconditional -- the linker must never outlive this function
        linker Delete();

        if(IsDefined(zombie))
        {
            zombie LinkTo(goalEnt);
            zombie.completed_emerging_into_playable_area = 1;
            zombie Hide();
        }
    }

    return zombie;
}
