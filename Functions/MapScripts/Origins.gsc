PopulateOriginsScripts(menu)
{
    switch(menu)
    {
        case "Origins Scripts":
            self addMenu(menu);
                self addOpt("Craftables", ::newMenu, "Zombie Craftables"); //Craftables live with the map they belong to
                self addOptBool(IsMapEasterEggComplete(), "Complete Easter Egg", ::CompleteMapEasterEgg);
                self addOpt("Easter Egg Steps", ::newMenu, "Easter Egg Steps"); //Run one stage at a time instead of the whole quest
                self addOpt("");
                self addOptSlider("Weather", ::OriginsSetWeather, Array("None", "Rain", "Snow"));
                self addOpt("Generators", ::newMenu, "Origins Generators");
                self addOpt("Gateways", ::newMenu, "Origins Gateways");
                self addOpt("Give Shovel", ::newMenu, "Give Shovel Origins");
                self addOpt("Give Helmet", ::newMenu, "Give Helmet Origins");
                self addOpt("Soul Boxes", ::newMenu, "Soul Boxes");
                self addOpt("Challenges", ::newMenu, "Origins Challenges");
                self addOpt("Staff Puzzles", ::newMenu, "Origins Puzzles");
                self addOptBool(AllOriginsStaffsUpgraded(), "Upgrade All Staffs", ::ForceUpgradeAllStaffs);
                self addOpt("G-Strike Quest", ::newMenu, "Origins G-Strike Quest");
                self addOptBool(level flag::get("crypt_opened"), "Open Crypt", ::OpenOriginsCrypt);
                self addOptBool(level.DisableMudSlowdown, "Disable Mud Slowdown", ::DisableMudSlowdown);
                self addOptBool(level.DisableTankCooldown, "Disable Tank Cooldown", ::DisableTankCooldown);
                self addOptIncSlider("Tank Speed [Default = 8]", ::OriginsTankSpeed, 1, 8, 25, 1);
            break;

        case "Origins Generators":
            generators = struct::get_array("s_generator", "targetname");

            self addMenu("Generators");
                self addOptBool(AllOriginsGensActive(), "Enable All", ::EnableAllOriginsGens);
                self addOpt("");

                for(a = 0; a < generators.size; a++)
                {
                    foreach(index, generator in struct::get_array("s_generator", "targetname"))
                    {
                        if(generator.script_int != (a + 1)) //The goal is to put the generators in the correct order 1 - 6
                            continue;

                        self addOptBool(generator flag::get("player_controlled"), "Generator " + generator.script_int, ::SetGeneratorState, index);
                    }
                }
            break;

        case "Origins Gateways":
            gateways = struct::get_array("trigger_teleport_pad", "targetname");

            self addMenu("Gateways");
                self addOptBool(AreAllGateWaysOpen(), "Enable All", ::OpenAllGateways);
                self addOpt("");

                for(a = 0; a < gateways.size; a++)
                {
                    if(!IsDefined(gateways[a]))
                        continue;

                    name = ReturnGatewayName(gateways[a].target);

                    if(name == "Gateway" && IsDefined(gateways[a].script_int))
                        name = "Gateway " + gateways[a].script_int;

                    self addOptBool(GetGatewayState(gateways[a]), name, ::SetGatewayState, gateways[a]);
                }
            break;

        case "Give Shovel Origins":
            self addMenu("Give Shovel");

                foreach(player in level.players)
                    self addOptSlider(CleanName(player getName()), ::GivePlayerShovel, Array("Normal", "Golden"), player);
            break;

        case "Give Helmet Origins":
            self addMenu("Give Helmet");

                foreach(player in level.players)
                    self addOptBool(player.dig_vars["has_helmet"], CleanName(player getName()), ::GivePlayerHelmet, player);
            break;

        case "Soul Boxes":
            boxes = GetEntArray("foot_box", "script_noteworthy");

            self addMenu(menu);

                if(IsDefined(boxes) && boxes.size)
                {
                    self addOpt("Fill All", ::FillAllSoulBoxes);
                    self addOpt("");
                    
                    foreach(box in boxes)
                        self addOpt(ReturnSoulBoxName(box.script_int) + " Soul Box", ::FillSoulBox, box);
                }
            break;

        case "Origins Challenges":
            if(!IsDefined(self.originsPlayer))
                self.originsPlayer = (IsDefined(level.players) && level.players.size) ? level.players[0] : self;

            playerArray = [];

            foreach(player in level.players)
                playerArray[playerArray.size] = CleanName(player getName()) + " [" + player GetEntityNumber() + "]";

            self addMenu("Challenges");
                self addOptSlider("Player", ::SetOriginsPlayer, playerArray);
                self addOpt("");

                foreach(challenge in level._challenges.a_stats)
                    self addOptBool(get_stat(challenge.str_name, self.originsPlayer).b_medal_awarded, ReturnOriginsIString(challenge.str_name), ::CompleteOriginChallenge, challenge.str_name, self.originsPlayer);
            break;

        case "Origins Puzzles":
            self addMenu("Puzzles");
                self addOpt("Ice", ::newMenu, "Ice Puzzles");
                self addOpt("Wind", ::newMenu, "Wind Puzzles");
                self addOpt("Fire", ::newMenu, "Fire Puzzles");
                self addOpt("Lightning", ::newMenu, "Lightning Puzzles");
                self addOpt("");
                self addOptBool(AllOriginsStaffsUpgraded(), "Upgrade All Staffs", ::ForceUpgradeAllStaffs);
                self addOptSlider("115 Rings", ::Align115Rings, Array("Ice", "Lightning", "Fire", "Wind"));
            break;

        case "Ice Puzzles":
            self addMenu("Ice");
                self addOptBool(level flag::get("ice_puzzle_1_complete"), "Tiles", ::CompleteIceTiles);
                self addOptBool(level flag::get("ice_puzzle_2_complete"), "Tombstones", ::CompleteIceTombstones);
                self addOptBool(level flag::get("staff_water_upgrade_unlocked"), "Damage Orb", ::OriginsDamageOrb, "ice");
                self addOptBool(IsOriginsStaffUpgraded("staff_water"), "Upgrade Staff", ::ForceUpgradeOneStaff, "staff_water");
            break;

        case "Wind Puzzles":
            self addMenu("Wind");
                self addOptBool(level flag::get("air_puzzle_1_complete"), "Rings", ::CompleteWindRings);
                self addOptBool(level flag::get("air_puzzle_2_complete"), "Smoke", ::CompleteWindSmoke);
                self addOptBool(level flag::get("staff_air_upgrade_unlocked"), "Damage Orb", ::OriginsDamageOrb, "air");
                self addOptBool(IsOriginsStaffUpgraded("staff_air"), "Upgrade Staff", ::ForceUpgradeOneStaff, "staff_air");
            break;

        case "Fire Puzzles":
            self addMenu("Fire");
                self addOptBool(level flag::get("fire_puzzle_1_complete"), "Fill Cauldrons", ::ComepleteFireCauldrons);
                self addOptBool(level flag::get("fire_puzzle_2_complete"), "Light Torches", ::CompleteFireTorches);
                self addOptBool(level flag::get("staff_fire_upgrade_unlocked"), "Damage Orb", ::OriginsDamageOrb, "fire");
                self addOptBool(IsOriginsStaffUpgraded("staff_fire"), "Upgrade Staff", ::ForceUpgradeOneStaff, "staff_fire");
            break;

        case "Lightning Puzzles":
            self addMenu("Lightning");
                self addOptBool(level flag::get("electric_puzzle_1_complete"), "Song", ::CompleteLightningSong);
                self addOptBool(level flag::get("electric_puzzle_2_complete"), "Turn Dials", ::CompleteLightningDials);
                self addOptBool(level flag::get("staff_lightning_upgrade_unlocked"), "Damage Orb", ::OriginsDamageOrb, "lightning");
                self addOptBool(IsOriginsStaffUpgraded("staff_lightning"), "Upgrade Staff", ::ForceUpgradeOneStaff, "staff_lightning");
            break;
        
        case "Origins G-Strike Quest":
            self addMenu("G-Strike Quest");
                
                foreach(player in level.players)
                    self addOptBool((IsDefined(player.sq_one_inch_punch_stage) && player.sq_one_inch_punch_stage >= 6), CleanName(player getName()), ::OriginsGStrikeQuest, player);
            break;
    }
}

OriginsSetWeather(weather)
{
    level.last_snow_round = 0;
    level.last_rain_round = 0;

    switch(weather)
    {
        case "Rain":
            level.weather_snow = 0;
            level.weather_rain = RandomIntRange(1, 5);
            level.weather_vision = 1;
            break;

        case "Snow":
            level.weather_snow = RandomIntRange(1, 5);
            level.weather_rain = 0;
            level.weather_vision = 2;
            break;

        case "None":
            level.weather_snow = 0;
            level.weather_rain = 0;
            level.weather_vision = 3;
            break;

        default:
            break;
    }

    level clientfield::set("rain_level", level.weather_rain);
    level clientfield::set("snow_level", level.weather_snow);

    level util::set_lighting_state(weather == "Rain");

    foreach(player in level.players)
    {
        if(zombie_utility::is_player_valid(player, 0, 1))
            player clientfield::set_to_player("player_weather_visionset", level.weather_vision);
    }
}

EnableAllOriginsGens()
{
    allActive = AllOriginsGensActive();

    foreach(index, generator in struct::get_array("s_generator", "targetname"))
    {
        if(!allActive && !generator flag::get("player_controlled") || allActive && generator flag::get("player_controlled"))
            thread SetGeneratorState(index);
    }
}

AllOriginsGensActive()
{
    foreach(index, generator in struct::get_array("s_generator", "targetname"))
    {
        if(!generator flag::get("player_controlled"))
            return false;
    }

    return true;
}

SetGeneratorState(generator)
{
    generators = struct::get_array("s_generator", "targetname");
    struct = generators[generator];

    if(struct flag::get("zone_contested"))
        struct kill_all_capture_zombies();

    struct flag::clear("zone_contested");

    foreach(e_player in level.players)
        e_player thread zm_craftables::player_show_craftable_parts_ui(undefined, "zmInventory.capture_generator_wheel_widget", 0);

    if(!struct flag::get("player_controlled"))
    {
        level.zone_capture.last_zone_captured = struct;

        struct flag::set("player_controlled");
        struct flag::clear("attacked_by_recapture_zombies");

        level clientfield::set("zone_capture_hud_generator_" + struct.script_int, 1);
        level clientfield::set("zone_capture_monolith_crystal_" + struct.script_int, 0);

        if(!IsDefined(struct.perk_fx_func) || [[ struct.perk_fx_func ]]())
            level clientfield::set("zone_capture_perk_machine_smoke_fx_" + struct.script_int, 1);

        struct flag::set("player_controlled");

        struct enable_perk_machines_in_zone();
        struct enable_random_perk_machines_in_zone();
        struct enable_mystery_boxes_in_zone();
        struct function_c3b54f6d();

        level notify("zone_captured_by_player", struct.str_zone);
        PlayFX(level._effect["capture_complete"], struct.origin);

        struct reward_players_in_capture_zone();
    }
    else
    {
        struct flag::clear("player_controlled");
        level clientfield::set("zone_capture_hud_generator_" + struct.script_int, 2);
        level clientfield::set("zone_capture_monolith_crystal_" + struct.script_int, 1);
        level clientfield::set("zone_capture_perk_machine_smoke_fx_" + struct.script_int, 0);

        struct disable_perk_machines_in_zone();
        struct disable_random_perk_machines_in_zone();
        struct disable_mystery_boxes_in_zone();
        struct function_1138b343();
    }

    update_captured_zone_count();

    struct.n_current_progress = struct flag::get("player_controlled") ? 100 : 0;
    struct.n_last_progress = struct.n_current_progress;

    level clientfield::set("state_" + struct.script_noteworthy, struct flag::get("player_controlled") ? 2 : 4);
    level clientfield::set(struct.script_noteworthy, struct.n_current_progress / 100);

    play_pap_anim(struct flag::get("player_controlled"));
}

kill_all_capture_zombies()
{
    while(IsDefined(self.capture_zombies) && self.capture_zombies.size > 0)
    {
        foreach(zombie in self.capture_zombies)
        {
            if(IsDefined(zombie) && IsAlive(zombie))
            {
                PlayFX(level._effect["tesla_elec_kill"], zombie.origin);
                zombie DoDamage(zombie.health + 100, zombie.origin);
            }

            util::wait_network_frame();
        }

        self.capture_zombies = array::remove_dead(self.capture_zombies);
    }

    self.capture_zombies = [];
}

update_captured_zone_count()
{
    level.total_capture_zones = get_captured_zone_count();

    if(level.total_capture_zones == 6)
        level flag::set("all_zones_captured");
    else
        level flag::clear("all_zones_captured");
}

get_captured_zone_count()
{
    n_player_controlled_zones = 0;

    foreach(generator in level.zone_capture.zones)
    {
        if(generator flag::get("player_controlled"))
            n_player_controlled_zones++;
    }

    return n_player_controlled_zones;
}

enable_perk_machines_in_zone()
{
    if(IsDefined(self.perk_machines) && IsArray(self.perk_machines))
    {
        a_keys = GetArrayKeys(self.perk_machines);

        for(a = 0; a < a_keys.size; a++)
        {
            level notify(a_keys[a] + "_on");

            self.perk_machines[a_keys[a]].is_locked = 0;
            self.perk_machines[a_keys[a]] zm_perks::reset_vending_hint_string();
        }
    }
}

enable_random_perk_machines_in_zone()
{
    if(IsDefined(self.perk_machines_random) && IsArray(self.perk_machines_random))
    {
        foreach(random_perk_machine in self.perk_machines_random)
        {
            random_perk_machine.is_locked = 0;

            if(IsDefined(random_perk_machine.current_perk_random_machine) && random_perk_machine.current_perk_random_machine)
            {
                random_perk_machine set_perk_random_machine_state("idle");
                continue;
            }

            random_perk_machine set_perk_random_machine_state("away");
        }
    }
}

set_perk_random_machine_state(state)
{
    wait 0.1;

    for(i = 0; i < self GetNumZBarrierPieces(); i++)
        self HideZBarrierPiece(i);

    self notify("zbarrier_state_change");
    self [[ level.perk_random_machine_state_func ]](state);
}

enable_mystery_boxes_in_zone()
{
    foreach(mystery_box in self.mystery_boxes)
    {
        mystery_box.is_locked = 0;

        mystery_box.zbarrier [[ level.magic_box_zbarrier_state_func ]]("player_controlled"); 
        mystery_box.zbarrier clientfield::set("magicbox_runes", 1);
    }
}

function_c3b54f6d()
{
    level flag::set("power_on" + self.script_int);
}

disable_perk_machines_in_zone()
{
    if(IsDefined(self.perk_machines) && IsArray(self.perk_machines))
    {
        a_keys = GetArrayKeys(self.perk_machines);

        for(a = 0; a < a_keys.size; a++)
        {
            level notify(a_keys[a] + "_off");

            e_perk_trigger = self.perk_machines[a_keys[a]];
            e_perk_trigger.is_locked = 1;
            e_perk_trigger SetHintString(&"ZM_TOMB_ZC");
        }
    }
}

disable_random_perk_machines_in_zone()
{
    if(IsDefined(self.perk_machines_random) && IsArray(self.perk_machines_random))
    {
        foreach(random_perk_machine in self.perk_machines_random)
        {
            random_perk_machine.is_locked = 1;

            if(IsDefined(random_perk_machine.current_perk_random_machine) && random_perk_machine.current_perk_random_machine)
            {
                random_perk_machine set_perk_random_machine_state("initial");
                continue;
            }

            random_perk_machine set_perk_random_machine_state("power_off");
        }
    }
}

disable_mystery_boxes_in_zone()
{
    foreach(mystery_box in self.mystery_boxes)
    {
        mystery_box.is_locked = 1;

        mystery_box.zbarrier [[ level.magic_box_zbarrier_state_func ]]("zombie_controlled");
        mystery_box.zbarrier clientfield::set("magicbox_runes", 0);
    }
}

function_1138b343()
{
    level flag::clear("power_on" + self.script_int);
}

play_pap_anim(b_assemble)
{
    level clientfield::set("packapunch_anim", get_captured_zone_count());
}

AreAllGateWaysOpen()
{
    gateways = struct::get_array("trigger_teleport_pad", "targetname");

    foreach(gateway in gateways)
    {
        if(!IsDefined(gateway))
            continue;
        
        if(!GetGatewayState(gateway))
            return false;
    }

    return true;
}

OpenAllGateways()
{
    state = !AreAllGateWaysOpen();
    gateways = struct::get_array("trigger_teleport_pad", "targetname");

    foreach(gateway in gateways)
    {
        if(!IsDefined(gateway))
            continue;

        if(GetGatewayState(gateway) != state)
            SetGatewayState(gateway);
    }
}

//The gramophone position struct was being looked up by array index using the gateway's script_int. struct::get_array
//hands back the structs in spawn order, and script_int is the teleporter's id -- the two don't line up, so on most of
//the gateways it either grabbed the wrong gramophone spot or ran off the end of the array and got nothing at all.
//When that happened only the enable_teleporter flag got set and the gramophone side of the gateway stayed shut, which
//is why the pads didn't actually work. It's now matched on script_int, with a nearest-struct fallback.
GetGatewayGramophoneStruct(gateway)
{
    if(!IsDefined(gateway))
        return undefined;

    structs = struct::get_array("stargate_gramophone_pos", "targetname");

    if(!IsDefined(structs) || !structs.size)
        return undefined;

    if(IsDefined(gateway.script_int))
    {
        for(a = 0; a < structs.size; a++)
        {
            if(IsDefined(structs[a]) && IsDefined(structs[a].script_int) && structs[a].script_int == gateway.script_int)
                return structs[a];
        }
    }

    //No matching id, so fall back to whichever gramophone spot is physically closest to this pad
    if(!IsDefined(gateway.origin))
        return undefined;

    closest = undefined;
    closestDist = undefined;

    for(a = 0; a < structs.size; a++)
    {
        if(!IsDefined(structs[a]) || !IsDefined(structs[a].origin))
            continue;

        dist = DistanceSquared(gateway.origin, structs[a].origin);

        if(!IsDefined(closestDist) || dist < closestDist)
        {
            closestDist = dist;
            closest = structs[a];
        }
    }

    return closest;
}

SetGatewayState(gateway)
{
    if(!IsDefined(gateway) || !IsDefined(gateway.script_int))
        return self iPrintlnBold("^1ERROR: ^7Invalid Gateway");

    target = GetGatewayGramophoneStruct(gateway);

    if(!GetGatewayState(gateway))
    {
        level flag::set("enable_teleporter_" + gateway.script_int);

        if(IsDefined(target) && IsDefined(target.script_flag))
            level flag::set(target.script_flag);
    }
    else
    {
        level flag::clear("enable_teleporter_" + gateway.script_int);

        if(IsDefined(target) && IsDefined(target.script_flag))
            level flag::clear(target.script_flag);
    }

    self RefreshMenu(self getCurrent(), self getCursor(), true);
}

GetGatewayState(gateway)
{
    if(!IsDefined(gateway) || !IsDefined(gateway.script_int))
        return false;

    return level flag::get("enable_teleporter_" + gateway.script_int);
}

ReturnGatewayName(targetname)
{
    if(!IsDefined(targetname))
        return "Gateway";

    switch(targetname)
    {
        case "fire_teleport_player":
            return "Fire";

        case "air_teleport_player":
            return "Wind";

        case "water_teleport_player":
            return "Ice";

        case "electric_teleport_player":
            return "Lightning";

        default:
            return CleanString(targetname);
    }
}

GivePlayerShovel(type, player)
{
    if(!player.dig_vars["has_shovel"])
    {
        player.dig_vars["has_shovel"] = 1;
        level clientfield::set("player" + player GetEntityNumber() + "hasItem", 1);
        player PlaySound("zmb_craftable_pickup");

        wait 0.1;
    }

    if(type == "Normal")
        return;

    //Golden shovel
    player.dig_vars["has_upgraded_shovel"] = 1;
    level clientfield::set("player" + player GetEntityNumber() + "hasItem", 2);
    player PlaySoundToPlayer("zmb_squest_golden_anything", player);
}

GivePlayerHelmet(player)
{
    if(player.dig_vars["has_helmet"])
        return;

    player.dig_vars["has_helmet"] = 1;
    level clientfield::set("player" + player GetEntityNumber() + "wearableItem", 1);
    player PlaySoundToPlayer("zmb_squest_golden_anything", player);

    if(!IsDefined(player.var_8e065802))
        player.var_8e065802 = SpawnStruct();

    player.var_8e065802.model = "c_t7_zm_dlchd_origins_golden_helmet";
    player.var_8e065802.tag = "j_head";
    player.var_ae07e72c = "golden_helmet";
    player Attach(player.var_8e065802.model, player.var_8e065802.tag);

    if(player.characterindex == 1)
        player SetCharacterBodyStyle(2);
}

FillAllSoulBoxes()
{
    boxes = GetEntArray("foot_box", "script_noteworthy");

    if(!IsDefined(boxes) || !boxes.size)
        return;
    
    foreach(box in boxes)
    {
        if(!IsDefined(box) || Is_True(box.fillingBox) || box.n_souls_absorbed >= 30)
            continue;
        
        thread FillSoulBox(box);
    }
}

FillSoulBox(box)
{
    if(!IsDefined(box))
        return;

    if(Is_True(box.fillingBox) || box.n_souls_absorbed >= 30)
        return self iPrintlnBold("^1ERROR: ^7Soul Box Is Already Being Filled");

    box.fillingBox = BoolVar(box.fillingBox);

    curs = self getCursor();
    menu = self getCurrent();

    while(IsDefined(box))
    {
        if(IsDefined(box) && box.n_souls_absorbed < 30)
            box notify("soul_absorbed", self);

        wait 0.01;
    }

    self RefreshMenu(menu, curs, true);
}

ReturnSoulBoxName(index)
{
    switch(index)
    {
        case 0:
            return "Pack 'a' Punch";

        case 1:
            return "Generator 4";

        case 2:
            return "Church";

        case 3:
            return "Generator 5";
    }
}

SetOriginsPlayer(playerName)
{
    foreach(player in level.players)
    {
        if(CleanName(player getName()) + " [" + player GetEntityNumber() + "]" == playerName) //I included the players entity number for the case two players have the same name
            self.originsPlayer = player;
    }

    self RefreshMenu(self getCurrent(), self getCursor());
}

ReturnOriginsIString(stat)
{
    switch(stat)
    {
        case "zc_headshots":
            return "ZM_TOMB_CH1";

        case "zc_zone_captures":
            return "ZM_TOMB_CH2";

        case "zc_points_spent":
            return "ZM_TOMB_CH3";

        case "zc_boxes_filled":
            return "ZM_TOMB_CHT";

        default:
            return "Unknown";
    }
}

CompleteOriginChallenge(challenge, player)
{
    stat = get_stat(challenge, player);

    if(stat.b_medal_awarded)
        return;

    if(stat.n_value < stat.s_parent.n_goal)
    {
        diff = (stat.s_parent.n_goal - stat.n_value);
        player increment_stat(challenge, diff);
    }
}

reward_players_in_capture_zone()
{
    if(self flag::get("player_controlled"))
    {
        foreach(player in GetPlayers())
        {
            player notify("completed_zone_capture");

            if(challenge_exists("zc_zone_captures"))
                player increment_stat("zc_zone_captures");
        }
    }
}

challenge_exists(str_name)
{
    return IsDefined(level._challenges.a_stats[str_name]);
}

increment_stat(str_stat, n_increment = 1)
{
    s_stat = get_stat(str_stat, self);

    if(!s_stat.b_medal_awarded)
    {
        s_stat.n_value = s_stat.n_value + n_increment;
        check_stat_complete(s_stat);
    }
}

get_stat(str_stat, player)
{
    if(level._challenges.a_stats[str_stat].b_team)
        return level._challenges.s_team.a_stats[str_stat];

    return level._challenges.a_players[player.characterindex].a_stats[str_stat];
}

check_stat_complete(s_stat)
{
    if(s_stat.b_medal_awarded)
        return 1;

    if(s_stat.n_value >= s_stat.s_parent.n_goal)
    {
        s_stat.b_medal_awarded = 1;

        if(s_stat.s_parent.b_team)
        {
            level._challenges.s_team.n_completed++;
            level._challenges.s_team.n_medals_held++;

            foreach(player in GetPlayers())
            {
                player clientfield::set_to_player(s_stat.s_parent.cf_complete, 1);
                player function_fbbc8608(s_stat.s_parent.str_hint, s_stat.s_parent.n_index);
                player PlaySound("evt_medal_acquired");

                util::wait_network_frame();
            }
        }
        else
        {
            s_player_stats = level._challenges.a_players[self.characterindex];
            s_player_stats.n_completed++;
            s_player_stats.n_medals_held++;

            self PlaySound("evt_medal_acquired");
            self clientfield::set_to_player(s_stat.s_parent.cf_complete, 1);
            self function_fbbc8608(s_stat.s_parent.str_hint, s_stat.s_parent.n_index);
        }

        foreach(m_board in level.a_m_challenge_boards)
            m_board ShowPart(s_stat.str_glow_tag);

        if(IsPlayer(self))
        {
            if(level._challenges.a_players[self.characterindex].n_completed + level._challenges.s_team.n_completed == level._challenges.a_stats.size)
                self notify("all_challenges_complete");
        }
        else
        {
            foreach(player in GetPlayers())
            {
                if(IsDefined(player.characterindex) && level._challenges.a_players[player.characterindex].n_completed + level._challenges.s_team.n_completed == level._challenges.a_stats.size)
                    player notify("all_challenges_complete");
            }
        }

        util::wait_network_frame();
    }
}

function_fbbc8608(str_hint, var_7ca2c2ae)
{
    self luinotifyevent(&"trial_complete", 3, &"ZM_TOMB_CHALLENGE_COMPLETED", str_hint, var_7ca2c2ae);
}











//Ice Staff
CompleteIceTiles()
{
    if(level flag::get("ice_puzzle_1_complete"))
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");

    if(Is_True(level.IceTilesInit))
        return self iPrintlnBold("^1ERROR: ^7This Step Is Currently Being Completed");

    level.IceTilesInit = true;

    curs = self getCursor();
    menu = self getCurrent();
    ice_gem = GetEnt("ice_chamber_gem", "targetname");

    while(!level flag::get("ice_puzzle_1_complete"))
    {
        if(IsDefined(level.unsolved_tiles) && level.unsolved_tiles.size)
        {
            if(!IsDefined(ice_gem))
                break;

            foreach(tile in level.unsolved_tiles)
            {
                if(!IsDefined(tile) || ice_gem.value != tile.value || !tile.showing_tile_side)
                    continue;

                tile notify("damage", 1, self, (0, 0, 0), tile.origin, undefined, undefined, undefined, undefined, GetWeapon("staff_water"));
            }
        }

        wait 0.01;
    }

    wait 0.1;
    self RefreshMenu(menu, curs);
}

CompleteIceTombstones()
{
    if(!level flag::get("ice_puzzle_1_complete"))
        return self iPrintlnBold("^1ERROR: ^7Tiles Must Be Completed Before Using This Option");

    if(level flag::get("ice_puzzle_2_complete"))
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");

    if(Is_True(level.IceTombstones))
        return self iPrintlnBold("^1ERROR: ^7This Step Is Currently Being Completed");

    level.IceTombstones = true;

    curs = self getCursor();
    menu = self getCurrent();
    tombstones = struct::get_array("puzzle_stone_water", "targetname");

    while(!level flag::get("ice_puzzle_2_complete"))
    {
        if(IsDefined(tombstones) && tombstones.size)
        {
            foreach(tombstone in tombstones)
            {
                if(!IsDefined(tombstone) || !IsDefined(tombstone.e_model))
                    continue;

                if(tombstone.e_model.model != "p7_zm_ori_note_rock_01_anim")
                {
                    tombstone.e_model notify("damage", 1, self, (0, 0, 0), tombstone.e_model.origin, undefined, undefined, undefined, undefined, GetWeapon("staff_water"));
                    wait 0.5;
                }

                tombstone.e_model notify("damage", 1, self, (0, 0, 0), tombstone.e_model.origin, "BULLET", undefined, undefined, undefined, level.start_weapon);
            }
        }

        wait 0.01;
    }

    wait 0.1;
    self RefreshMenu(menu, curs);
}








//Wind Staff
CompleteWindRings()
{
    if(level flag::get("air_puzzle_1_complete"))
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");

    if(Is_True(level.WindRings))
        return self iPrintlnBold("^1ERROR: ^7This Step Is Currently Being Completed");

    curs = self getCursor();
    menu = self getCurrent();
    level.WindRings = true;

    if(!IsDefined(level.a_ceiling_rings))
        level.a_ceiling_rings = GetEntArray("ceiling_ring", "script_noteworthy");

    while(!level flag::get("air_puzzle_1_complete"))
    {
        if(IsDefined(level.a_ceiling_rings) && level.a_ceiling_rings.size)
        {
            foreach(ring in level.a_ceiling_rings)
            {
                while(ring.position != ring.script_int)
                {
                    if(IsSubStr(ring.targetname, "01"))
                        point = ring.origin + (120, 0, 0);
                    else if(IsSubStr(ring.targetname, "02"))
                        point = ring.origin + (180, 0, 0);
                    else if(IsSubStr(ring.targetname, "03"))
                        point = ring.origin + (240, 0, 0);
                    else if(IsSubStr(ring.targetname, "04"))
                        point = ring.origin + (300, 0, 0);

                    ring notify("damage", 1, self, (0, 0, 0), point, undefined, undefined, undefined, undefined, GetWeapon("staff_air"));
                    wait 1;
                }

                wait 0.1;
            }
        }

        wait 0.01;
    }

    wait 0.1;
    self RefreshMenu(menu, curs);
}

CompleteWindSmoke()
{
    if(!level flag::get("air_puzzle_1_complete"))
        return self iPrintlnBold("^1ERROR: ^7Rings Must Be Completed Before Using This Option");

    if(level flag::get("air_puzzle_2_complete"))
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");

    if(Is_True(level.WindSmoke))
        return self iPrintlnBold("^1ERROR: ^7This Step Is Currently Being Completed");

    level.WindSmoke = true;

    curs = self getCursor();
    menu = self getCurrent();

    smokes = struct::get_array("puzzle_smoke_origin", "targetname");
    s_dest = struct::get("puzzle_smoke_dest", "targetname");

    foreach(smoke in smokes)
    {
        if(!IsDefined(smoke) || !IsDefined(smoke.detector_brush))
            continue;

        smoke.detector_brush notify("damage", 1, self, VectorNormalize(s_dest.origin - smoke.origin), undefined, undefined, undefined, undefined, undefined, GetWeapon("staff_air"));
    }

    while(!level flag::get("air_puzzle_2_complete"))
        wait 0.1;

    self RefreshMenu(menu, curs);
}









//Fire Staff
ComepleteFireCauldrons()
{
    if(level flag::get("fire_puzzle_1_complete"))
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");
    
    if(Is_True(level.FireCauldrons))
        return self iPrintlnBold("^1ERROR: ^7This Step Is Currently Being Completed");

    if(!is_chamber_occupied())
        return self iPrintlnBold("^1ERROR: ^7A Player Must Be In The Crazy Place To Complete This Step");

    level.FireCauldrons = true;
    curs = self getCursor();
    menu = self getCurrent();
    self iPrintlnBold("^1" + ToUpper(GetMenuName()) + ": ^7Completing This Step -- No Need To Stand In The Crazy Place");

    if(!IsDefined(level.sacrifice_volumes))
        level.sacrifice_volumes = GetEntArray("fire_sacrifice_volume", "targetname");

    if(IsDefined(level.sacrifice_volumes) && level.sacrifice_volumes.size)
    {
        foreach(vols in level.sacrifice_volumes)
        {
            if(!is_chamber_occupied())
            {
                level.FireCauldrons = undefined;
                return self iPrintlnBold("^1ERROR: ^7Fire Cauldrons Reset -- A Player Must Remain In The Crazy Place While The Step Is Being Completed");
            }

            if(vols.b_gods_pleased || vols.num_sacrifices_received >= 32)
                continue;

            self notify("projectile_impact", GetWeapon("staff_fire"), vols.origin, 100, GetWeapon("staff_fire"));

            for(a = 0; a < 33; a++)
            {
                level notify("vo_try_puzzle_fire1", self);
                vols.num_sacrifices_received++;
                vols.pct_sacrifices_received = (vols.num_sacrifices_received / 32);

                wait 0.1;
            }

            self notify("projectile_impact", GetWeapon("staff_fire"), vols.origin, 100, GetWeapon("staff_fire"));
            vols.b_gods_pleased = 1;

            wait 2;
        }
    }

    while(!level flag::get("fire_puzzle_1_complete"))
        wait 0.1;

    self RefreshMenu(menu, curs);
}

//Origins' staff puzzles normally want a player standing in the Crazy Place. Two things were wrong
//with gating on that here.
//
//First, it reported nobody there when somebody was. This copy of the test is byte-for-byte the same
//as the game's own, so the fault is in what it reads: the chamber struct and its radius are looked up
//lazily, and if the game's chamber script has not initialised them yet the radius comes back
//undefined -- every distance comparison against undefined is false, so the answer is always "empty".
//
//Second, the requirement is not ours to enforce. The menu completes these steps by simulating the
//staff hits on the cauldrons directly rather than by having someone stand there and shoot, so
//standing in the Crazy Place buys nothing.
//
//So it answers honestly when a player really is inside, and otherwise defers to the override below,
//which is on -- the steps complete from anywhere on the map.
is_chamber_occupied()
{
    foreach(e_player in GetPlayers())
    {
        if(is_point_in_chamber(e_player.origin))
            return 1;
    }

    return !Is_True(level.StaffPuzzleRequireChamber);
}

is_point_in_chamber(v_origin)
{
    if(!IsDefined(level.s_chamber_center))
        level.s_chamber_center = struct::get("chamber_center", "targetname");

    //Guarded, and this is the half that was reporting the Crazy Place empty. The old version wrote
    //the radius only on the tick it first looked the struct up -- so if the game's own chamber script
    //had already stored the struct WITHOUT a radius, that radius stayed undefined, and every distance
    //comparison against undefined is false. It also wrote into the struct before checking there was
    //one, which could take the calling thread down outright.
    if(!IsDefined(level.s_chamber_center) || !IsDefined(level.s_chamber_center.script_float))
        return false;

    if(!IsDefined(level.s_chamber_center.radius_sq))
        level.s_chamber_center.radius_sq = (level.s_chamber_center.script_float * level.s_chamber_center.script_float);

    return (Distance2DSquared(level.s_chamber_center.origin, v_origin) < level.s_chamber_center.radius_sq);
}

CompleteFireTorches()
{
    if(!level flag::get("fire_puzzle_1_complete"))
        return self iPrintlnBold("^1ERROR: ^7The Cauldrons Must Be Filled Before Using This Option");

    if(level flag::get("fire_puzzle_2_complete"))
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");

    if(Is_True(level.FireTorches))
        return self iPrintlnBold("^1ERROR: ^7This Step Is Currently Being Completed");

    level.FireTorches = true;
    curs = self getCursor();
    menu = self getCurrent();

    torches = GetEntArray("fire_torch_ternary", "script_noteworthy");

    if(IsDefined(torches) && torches.size)
    {
        foreach(torch in torches)
        {
            target = struct::get(torch.target, "targetname");

            if(!IsDefined(target) || !target.b_correct_torch)
                continue;

            self notify("projectile_impact", GetWeapon("staff_fire"), target.origin, 100, GetWeapon("staff_fire"));
            wait 0.5;
        }
    }

    while(!level flag::get("fire_puzzle_2_complete"))
        wait 0.1;

    self RefreshMenu(menu, curs);
}












//Lightning Staff
CompleteLightningSong()
{
    if(level flag::get("electric_puzzle_1_complete"))
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");
    
    if(Is_True(level.LightningSong))
        return self iPrintlnBold("^1ERROR: ^7This Step Is Currently Being Completed");

    if(!is_chamber_occupied())
        return self iPrintlnBold("^1ERROR: ^7A Player Must Be In The Crazy Place To Complete This Step");

    level.LightningSong = true;
    curs = self getCursor();
    menu = self getCurrent();
    self iPrintlnBold("^1" + ToUpper(GetMenuName()) + ": ^7Completing This Step -- No Need To Stand In The Crazy Place");

    order = Array(11, 7, 3, 7, 4, 2, 9, 5, 3); //The order is always the same

    level notify("piano_keys_stop");
	level.a_piano_keys_playing = [];
    wait 4;

    for(a = 0; a < 3; a++)
    {
        if(!is_chamber_occupied())
        {
            level.LightningSong = undefined;
            return self iPrintlnBold("^1ERROR: ^7Lightning Song Reset -- A Player Must Remain In The Crazy Place While The Step Is Being Completed");
        }

        for(b = (0 + (3 * a)); b < (3 + (3 * a)); b++)
        {
            self notify("projectile_impact", GetWeapon("staff_lightning"), struct::get_array("piano_key", "script_noteworthy")[order[b]].origin);
            wait 0.5;
        }

        wait 5;
    }

    while(!level flag::get("electric_puzzle_1_complete"))
        wait 0.1;

    self RefreshMenu(menu, curs);
}

CompleteLightningDials()
{
    if(!level flag::get("electric_puzzle_1_complete"))
        return self iPrintlnBold("^1ERROR: ^7The Song Must Be Completed Before Using This Option");

    if(level flag::get("electric_puzzle_2_complete"))
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");

    if(Is_True(level.turndials))
        return self iPrintlnBold("^1ERROR: ^7This Step Is Currently Being Completed");

    level.turndials = true;
    curs = self getCursor();
    menu = self getCurrent();

    foreach(relay in level.electric_relays)
    {
        if(relay.position == 2)
            continue;

        while(!IsDefined(relay.connections[relay.position]) || relay.connections[relay.position] == "")
        {
            relay.trigger_stub notify("trigger", self);
            wait 0.1;
        }

        wait 0.5;
    }

    while(!level flag::get("electric_puzzle_2_complete"))
        wait 0.1;

    self RefreshMenu(menu, curs);
}

//End Staff Puzzles


//This script was thrown together in the matter of a few minutes. So it is a little sloppy and not fully tested :P
// Suggested by: aesthet_ic
OriginsDamageOrb(type)
{
    fixType = (type == "ice") ? "water" : type;

    if(level flag::get("staff_" + fixType + "_upgrade_unlocked"))
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");
    
    menu = self getCurrent();
    curs = self getCursor();

    gems = GetEntArray("crypt_gem", "script_noteworthy");
    gemType = (type == "lightning") ? "elec" : type;

    foreach(gem in gems)
    {
        if(!IsDefined(gem) || gem.targetname != "crypt_gem_" + gemType)
            continue;
        
        targetGem = gem;
    }

    if(IsDefined(targetGem)) //based on the code, if the gem still exists, then we aren't ready for this step yet.
        return self iPrintlnBold("^1ERROR: ^7This Step Can't Be Completed Yet");

    if(!IsDefined(level.damageOrb))
        level.damageOrb = [];
    
    if(Is_True(level.damageOrb[type]))
        return self iPrintlnBold("^1ERROR: ^7This Step Is Currently Being Completed");
    
    level.damageOrb[type] = true;
    rings = Align115Rings((type == "air") ? "wind" : type);

    if(!Is_True(rings))
    {
        level.damageOrb[type] = undefined;
        return self iPrintlnBold("^1ERROR: ^7Couldn't Align Rings For Orb");
    }

    foreach(ent in GetEntArray("script_model", "classname"))
    {
        if(!IsDefined(ent) || ent.model != struct::get(type + "_orb_exit_path", "targetname").model)
            continue;
        
        ent notify("damage", 99, self, (0, 0, 0), ent.origin, undefined, undefined, undefined, undefined, GetWeapon("staff_" + fixType));
    }

    while(!level flag::get("staff_" + fixType + "_upgrade_unlocked"))
        wait 0.1;
    
    self RefreshMenu(menu, curs);
    level.damageOrb[type] = undefined;
}



Align115Rings(type)
{
    type = ToLower(type);

    if(level flag::get("disc_rotation_active"))
        return self iPrintlnBold("^1ERROR: ^7Rings Are Currently Rotating");

    switch(type)
    {
        case "ice":
            num = 0;
            break;

        case "lightning":
            num = 1;
            break;

        case "fire":
            num = 2;
            break;

        case "wind":
            num = 3;
            break;

        default:
            num = 0;
            break;
    }

    level flag::set("disc_rotation_active");

    foreach(ring in GetEntArray("crypt_puzzle_disc", "script_noteworthy"))
    {
        if(ring.position == num || !IsDefined(ring.target))
            continue;

        ring.position = num;
        ring RotateTo((ring.angles[0], (ring.position * 90), ring.angles[2]), 1, 0, 0);
        ring PlaySound("zmb_crypt_disc_turn");

        wait 0.75;
        ring.n_bryce_cake = ((ring.n_bryce_cake + 1) % 2);

        if(IsDefined(ring.var_b1c02d8a))
            ring.var_b1c02d8a clientfield::set("bryce_cake", ring.n_bryce_cake);

        wait 0.25;
        ring.n_bryce_cake = ((ring.n_bryce_cake + 1) % 2);

        if(IsDefined(ring.var_b1c02d8a))
            ring.var_b1c02d8a clientfield::set("bryce_cake", ring.n_bryce_cake);

        ring PlaySound("zmb_crypt_disc_stop");
        rumble_nearby_players(ring.origin, 1000, 2);

        wait 1;
        level notify("crypt_disc_rotation");
    }

    level flag::clear("disc_rotation_active");
    return true;
}

rumble_nearby_players(v_center, n_range, n_rumble_enum)
{
    a_rumbled_players = [];

    foreach(e_player in GetPlayers())
    {
        if(DistanceSquared(v_center, e_player.origin) < (n_range * n_range))
        {
            e_player clientfield::set_to_player("player_rumble_and_shake", n_rumble_enum);
            a_rumbled_players[a_rumbled_players.size] = e_player;
        }
    }

    util::wait_network_frame();

    foreach(e_player in a_rumbled_players)
        e_player clientfield::set_to_player("player_rumble_and_shake", 0);
}

OpenOriginsCrypt()
{
    if(level flag::get("crypt_opened"))
        return;
    
    if(Is_True(level.OpeningCrypt))
        return self iPrintlnBold("^1ERROR: ^7The Crypt Is Already Being Opened");
    
    level.OpeningCrypt = true;
    menu = self getCurrent();
    curs = self getCursor();

    level notify("open_all_gramophone_doors");
    //Both of these were unguarded, and an undefined dereference does not warn -- it kills the thread
    //on the spot. From the menu that just meant Open Crypt quietly did nothing. Called inline from
    //Build All it killed the BUILD too, which is why only one staff ever got as far as a prompt.
    a_door_main = GetEntArray("chamber_entrance", "targetname");

    if(!IsDefined(a_door_main) || a_door_main.size < 2 || !IsDefined(a_door_main[1]) || !IsDefined(a_door_main[1].targetname))
    {
        level.OpeningCrypt = undefined;
        return self iPrintlnBold("^1ERROR: ^7Chamber Door Not Found On This Map");
    }

    trig_position = struct::get(a_door_main[1].targetname + "_position", "targetname");

    if(!IsDefined(trig_position))
    {
        level.OpeningCrypt = undefined;
        return self iPrintlnBold("^1ERROR: ^7Gramophone Table Not Found");
    }

    trig_position.has_vinyl = true;
    wait 0.5;

    if(IsDefined(trig_position.trigger))
        trig_position.trigger notify("trigger", self);
    
    wait 6;
    level.b_open_all_gramophone_doors = undefined;

    //Bounded -- the door entity is deleted when it finishes opening, and if it never does this would
    //wait forever.
    doorWait = 0;

    while(IsDefined(a_door_main[1]) && doorWait < 100)
    {
        doorWait++;
        wait 0.1;
    }

    //Wait for the crypt to actually be OPEN before asking for the gramophone back. This ordering is the
    //whole reason the pickup was not happening.
    //
    //run_gramophone_door is a single loop around waittill("trigger"). After the placement notify it goes
    //off into the placement branch -- spawning the model, opening the door, waiting on its own flags --
    //and it is not back at that waittill until all of that is done. A notify sent while it is busy has
    //nothing listening and is simply lost, which is what the old fixed wait of six seconds was gambling
    //on and losing.
    waited = 0;

    while(!level flag::get("crypt_opened") && waited < 150)
    {
        waited++;
        wait 0.1;
    }

    //Back at its waittill now, so the pickup lands. Retried rather than sent once: the thread returns to
    //the waittill a moment after the flag is set, not on the same frame, and one notify into that gap
    //would be lost the same way. Stops the moment gramophone_placed clears, which is the model actually
    //coming off the table.
    for(a = 0; a < 20; a++)
    {
        if(!level flag::get("gramophone_placed"))
            break;

        if(IsDefined(trig_position.trigger))
            trig_position.trigger notify("trigger", self);

        wait 0.25;
    }

    level.OpeningCrypt = undefined;
    self RefreshMenu(menu, curs);
}




//G-Strike Quest
OriginsGStrikeQuest(player)
{
    player endon("disconnect");

    if(!IsDefined(level.n_tablets_remaining) || level.n_tablets_remaining <= 0)
        return self iPrintlnBold("^1ERROR: ^7This Step Has Already Been Completed");

    if(!IsDefined(player.sq_one_inch_punch_stage))
        return self iPrintlnBold("^1ERROR: ^7This Quest Can't Be Completed");
    
    if(player.sq_one_inch_punch_stage >= 6)
        return self iPrintlnBold("^1ERROR: ^7This Quest Has Already Been Completed");

    if(Is_True(player.completingGStrike))
        return self iPrintlnBold("^1ERROR: ^7This Quest Is Currently Being Completed");

    player.completingGStrike = true;
    menu = self getCurrent();
    curs = self getCursor();

    t_bunker = GetEnt("trigger_oneinchpunch_bunker_table", "targetname");
    t_birdbath = GetEnt("trigger_oneinchpunch_church_birdbath", "targetname");

    if(player.sq_one_inch_punch_stage == 0)
    {
        if(IsDefined(t_bunker))
            t_bunker notify("trigger", player);
        
        wait 0.5;
    }

    if(player.sq_one_inch_punch_stage == 1)
    {
        if(IsDefined(t_birdbath))
            t_birdbath notify("trigger", player);
        
        wait 0.5;
    }

    if(player.sq_one_inch_punch_stage == 2)
        player GStrikeSacrificeStage(2, "oneinchpunch_church_volume");

    if(player.sq_one_inch_punch_stage == 3)
    {
        if(IsDefined(t_birdbath))
            t_birdbath notify("trigger", player);
        
        wait 0.5;
    }

    if(player.sq_one_inch_punch_stage == 4)
    {
        if(IsDefined(t_bunker))
            t_bunker notify("trigger", player);
        
        wait 0.5;
    }

    if(player.sq_one_inch_punch_stage == 5)
        player GStrikeSacrificeStage(5, "oneinchpunch_bunker_volume");

    if(player.sq_one_inch_punch_stage == 6)
    {
        while(!Is_True(player.beacon_ready))
            wait 0.1;
        
        if(IsDefined(t_bunker))
            t_bunker notify("trigger", player);
    }

    player.completingGStrike = BoolVar(player.completingGStrike);
    self RefreshMenu(menu, curs);
}

//The sacrifice stages used to spawn-and-kill zombies in a while loop with NO wait: the quest's own
//kill counter only advances on later server frames, so the loop condition never changed within the
//frame and it spawned unboundedly -- huge frame drops, then a G_Spawn crash. One zombie per tick
//now, with a hard cap as the backstop, and the loop leaves as soon as the stock quest moves on.
GStrikeSacrificeStage(stage, volumeName)
{
    self endon("disconnect");

    volume = GetEnt(volumeName, "targetname");

    if(!IsDefined(volume))
        return;

    for(a = 0; a < 40 && self.sq_one_inch_punch_stage == stage; a++)
    {
        zombie = SpawnSacrificedZombie(volume);

        if(IsDefined(zombie))
            zombie DoDamage(zombie.health + 666, zombie.origin, self, self, undefined, "MOD_MELEE");

        //The pause is the fix: the quest needs frames to register each sacrifice
        wait 0.25;
    }

    wait 0.5;
}





//Miscellaneous
DisableMudSlowdown()
{
    level.DisableMudSlowdown = BoolVar(level.DisableMudSlowdown);
    level.a_e_slow_areas = Is_True(level.DisableMudSlowdown) ? GetEntArray("trigger_out_of_bounds", "classname") : GetEntArray("player_slow_area", "targetname");
}

//The tank's cooldown is a wait() whose length is read ONCE, at the moment the wait starts. Writing
//n_cooldown_timer after the tank has already stopped therefore changes nothing at all, which is why
//this option appeared to do nothing.
//
//What matters is what the wait reads FROM. The tank's own script adds to n_cooldown_timer every
//0.05s for as long as the tank is moving, scaled by how many players are riding, and then clamps the
//result to a minimum of 2 when the cooldown begins. So holding that value at zero while the tank
//moves leaves the shortest cooldown the tank's script will allow.
//
//Two other things were wrong. The loop tested IsDefined on its own flag, and a flag that has been
//switched off is still defined -- so it never exited, and every press started another loop on top.
//And it wrote str_location_current to an empty string to break the accumulate loop early; that field
//is the tank's real position and other tank code reads it, so it is left alone now.
DisableTankCooldown()
{
    level.DisableTankCooldown = BoolVar(level.DisableTankCooldown);

    if(!Is_True(level.DisableTankCooldown))
        return level notify("EndTankCooldownOverride");

    level notify("EndTankCooldownOverride"); //Clear any earlier loop before starting this one
    level endon("EndTankCooldownOverride");
    level endon("game_ended");

    while(Is_True(level.DisableTankCooldown))
    {
        //Guarded. The tank does not exist until the map builds it, and a flag lookup or field write
        //on an undefined entity kills this thread outright with no message -- which on its own would
        //have been enough to make the option look dead.
        if(IsDefined(level.vh_tank))
            level.vh_tank.n_cooldown_timer = 0;

        wait 0.05; //Matches the rate the tank's own script accumulates at
    }
}

OriginsTankSpeed(speed)
{
    level notify("EndTankSpeed");
    level endon("EndTankSpeed");

    if(speed != 8)
    {
        while(1)
        {
            while(level.vh_tank flag::get("tank_moving"))
            {
                level.vh_tank SetSpeedImmediate(speed);
                wait 0.5;
            }

            level.vh_tank flag::wait_till("tank_moving");
        }
    }
    else
    {
        if(level.vh_tank flag::get("tank_moving"))
            level.vh_tank SetSpeedImmediate(8);
    }
}

//===================================================================================================
//Force Upgrade Staffs -- Origins
//
//There is no "upgrade the staff" function to call. The map already runs one watcher per staff that
//polls a single number -- charges_received -- and at 20 it does the whole upgrade itself: sets
//is_charged, bumps the upgraded-staff count, fires the flag the Easter Egg reads, hides the plain
//prop, puts the upgraded prop on the pedestal and arms its pickup trigger. That pickup is what
//actually hands over the weapon.
//
//So none of this gives anybody a staff. It walks the same chain the map walks and lets the map's own
//threads do every give and every counter, which is the only way the count that gates the Easter Egg
//stays honest. Setting is_charged by hand, or handing over the upgraded weapon directly, is exactly
//what would leave the quest half done.
//===================================================================================================

AllOriginsStaffsUpgraded()
{
    if(!IsDefined(level.a_elemental_staffs))
        return false;

    foreach(staff in level.a_elemental_staffs)
    {
        if(!IsDefined(staff) || !IsDefined(staff.charger) || !Is_True(staff.charger.is_charged))
            return false;
    }

    return true;
}

IsOriginsStaffUpgraded(weapname)
{
    if(!IsDefined(level.a_elemental_staffs) || !IsDefined(level.a_elemental_staffs[weapname]))
        return false;

    staff = level.a_elemental_staffs[weapname];

    return (IsDefined(staff.charger) && Is_True(staff.charger.is_charged));
}

//Who is actually carrying this element. The map records an owner, but the weapon in hand is the
//tiebreaker -- that owner field is only cleared by the map's own respawn tracker.
GetOriginsStaffHolder(staff)
{
    if(!IsDefined(staff) || !IsDefined(staff.w_weapon))
        return undefined;

    if(IsDefined(staff.e_owner) && IsPlayer(staff.e_owner) && staff.e_owner HasWeapon(staff.w_weapon))
        return staff.e_owner;

    foreach(player in level.players)
    {
        if(IsDefined(player) && IsPlayer(player) && player HasWeapon(staff.w_weapon))
            return player;
    }

    return undefined;
}

//Returns 1 upgraded, 0 already upgraded, -1 couldn't
ForceUpgradeOriginsStaff(staff)
{
    self endon("disconnect");

    if(!IsDefined(staff) || !IsDefined(staff.charger) || !IsDefined(staff.upgrade) || !IsDefined(staff.w_weapon))
        return -1;

    //Safe to run twice. is_charged is the map's one "this element is upgraded" bit, and the base staff
    //and its upgraded form share the same charger struct, so there is only ever one of it per element.
    if(Is_True(staff.charger.is_charged))
        return 0;

    //Step 1 -- the gate. Two of the map's own threads have been parked waiting on this flag since the
    //match started. Normally the crypt orb sets it, and Staff Puzzles -> Damage Orb does that properly
    //and is worth running first, but setting it here loses nothing the upgrade itself needs.
    if(IsDefined(staff.weapname) && !level flag::get(staff.weapname + "_upgrade_unlocked"))
        level flag::set(staff.weapname + "_upgrade_unlocked");

    //Step 2 -- wait for the charger trigger to exist. The thread that places the upgraded prop reads
    //that field on its first line, so charging before it exists kills that thread and leaves the
    //upgrade half done: no upgraded prop, no pickup, no ammo recharge. This is the one real race here.
    for(a = 0; a < 200 && !IsDefined(staff.charge_trigger); a++)
        wait 0.05;

    if(!IsDefined(staff.charge_trigger))
        return -1;

    holder = GetOriginsStaffHolder(staff);
    handBack = undefined;

    //A downed carrier still has to give the staff up, or the element ends up existing twice -- but
    //they must not be handed the upgrade mid-bleedout, so it waits on the pedestal for them.
    if(IsDefined(holder) && Is_Alive(holder) && !holder isDown())
        handBack = holder;

    //Step 3 -- the staff goes into the charger. ORDER MATTERS HERE: is_inserted has to be set BEFORE
    //the staff leaves anyone's hands. The map's respawn tracker reads it to decide whether a staff was
    //lost, and if it decides one was, it re-arms the crafting table -- handing out a second copy of the
    //very element that is about to be upgraded.
    staff.charger.is_inserted = 1;

    if(IsDefined(holder))
    {
        if(holder HasWeapon(staff.w_weapon))
            holder TakeWeapon(staff.w_weapon);

        //The revive staff only exists alongside an upgraded staff, so it goes when the staff goes. The
        //map hands it back itself on pickup.
        w_revive = GetWeapon("staff_revive");

        if(IsDefined(w_revive) && holder HasWeapon(w_revive))
        {
            holder SetActionSlot(3, "altmode");
            holder TakeWeapon(w_revive);
        }

        holder.staff_enum = 0;
    }

    staff.e_owner = undefined;

    //Step 4 -- the souls. The map's own watcher takes it from here and does everything that matters.
    if(!IsDefined(staff.charger.charges_received) || staff.charger.charges_received < 20)
        staff.charger.charges_received = 20;

    for(a = 0; a < 200 && !Is_True(staff.charger.is_charged); a++)
        wait 0.05;

    if(!Is_True(staff.charger.is_charged))
        return -1;

    //Step 5 -- hand the upgraded staff back through the map's OWN pickup trigger rather than by giving
    //the weapon. The player is the message payload, so this works for anyone, host or not, standing
    //anywhere on the map. Giving the weapon directly would skip the owner record, the revive staff and
    //the ammo-recharge thread, and would leave the map's placement thread waiting forever.
    if(IsDefined(handBack) && IsDefined(staff.upgrade.w_weapon))
    {
        //The trigger is assigned before the prop finishes moving onto the pedestal, and the wait that
        //consumes the message is not armed until after -- so retry rather than notify once. Repeats
        //are safe: the map latches the pickup, and strays land on nothing.
        for(a = 0; a < 60 && IsDefined(staff.upgrade.trigger) && !handBack HasWeapon(staff.upgrade.w_weapon); a++)
        {
            staff.upgrade.trigger notify("trigger", handBack);
            wait 0.25;
        }
    }

    return 1;
}

//One option, all four staffs. Deliberately sequential: the four watchers are independent, but charging
//them together stacks four lots of voice-over and races the "all four upgraded" count.
ForceUpgradeAllStaffs()
{
    if(!IsDefined(level.a_elemental_staffs))
        return self iPrintlnBold("^1ERROR: ^7The Staffs Are Not Set Up On This Map");

    if(Is_True(level.UpgradingStaffs))
        return self iPrintlnBold("^1ERROR: ^7The Staffs Are Already Being Upgraded");

    level.UpgradingStaffs = true;
    self endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    done = 0;
    already = 0;
    failed = 0;

    foreach(staff in level.a_elemental_staffs)
    {
        result = self ForceUpgradeOriginsStaff(staff);

        if(result == 1)
            done++;
        else if(result == 0)
            already++;
        else
            failed++;
    }

    //With all four charged, raise the crypt plinths so the staffs are visible resting in their
    //holders. The map only does this once someone is standing in the Crazy Place, which is exactly
    //what upgrading from the menu skips past.
    if(AllOriginsStaffsUpgraded())
        RaiseOriginsStaffPlinths();

    level.UpgradingStaffs = undefined;

    self RefreshMenu(menu, curs, true);
    self iPrintlnBold("Staffs -- ^2" + done + " ^7Upgraded, ^3" + already + " ^7Already Done, ^1" + failed + " ^7Failed");
}

ForceUpgradeOneStaff(weapname)
{
    if(!IsDefined(level.a_elemental_staffs) || !IsDefined(level.a_elemental_staffs[weapname]))
        return self iPrintlnBold("^1ERROR: ^7That Staff Is Not Set Up On This Map");

    if(Is_True(level.UpgradingStaffs))
        return self iPrintlnBold("^1ERROR: ^7A Staff Is Already Being Upgraded");

    level.UpgradingStaffs = true;
    self endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    result = self ForceUpgradeOriginsStaff(level.a_elemental_staffs[weapname]);

    //Only once every element is done -- the plinths are a set piece, not a per-staff step
    if(AllOriginsStaffsUpgraded())
        RaiseOriginsStaffPlinths();

    level.UpgradingStaffs = undefined;
    self RefreshMenu(menu, curs, true);

    if(result == 1)
        self iPrintlnBold("Staff ^2Upgraded");
    else if(result == 0)
        self iPrintlnBold("^3That Staff Is Already Upgraded");
    else
        self iPrintlnBold("^1ERROR: ^7Could Not Upgrade That Staff");
}

//Raises the four crypt plinths -- the holders where the gems normally rest -- so an upgraded staff can
//be seen sitting in each one.
//
//The map does raise these itself, but its plinth thread waits on a player physically standing in the
//Crazy Place before it moves anything, and that check is stock's own copy, not the menu's. Since the
//staffs can now be upgraded from anywhere on the map, the plinths would otherwise stay down with
//nothing visible in them.
//
//Destination is the plinth's own v_staff position where the map has already worked it out, and the
//same 110-unit lift the map applies where it has not. Moving one that is already up is a no-op, so
//this is safe to run more than once, and stock's thread moving it there later changes nothing.
RaiseOriginsStaffPlinths()
{
    raised = 0;

    //Element enums are 1-4: fire, air, lightning, water
    for(a = 1; a <= 4; a++)
    {
        plinth = GetEnt("crystal_plinth" + a, "targetname");

        if(!IsDefined(plinth) || !IsDefined(plinth.origin))
            continue;

        dest = IsDefined(plinth.v_staff) ? plinth.v_staff : (plinth.origin + (0, 0, 110));

        plinth MoveTo(dest, 3);
        plinth thread PlinthMoveSound();

        raised++;
    }

    return raised;
}

//The map plays a loop while a plinth travels and a thud when it lands. Both aliases are the game's own.
PlinthMoveSound()
{
    self endon("death");

    self PlayLoopSound("zmb_chamber_plinth_move", 0.25);

    wait 3;

    self StopLoopSound(0.25);
    self PlaySound("zmb_chamber_plinth_stop");
}

//Origins power is the six zone-capture generators, not a switch, which is why Turn On Power did
//nothing here: the switch scan in ActivatePower had nothing to find.
//
//This sets the state the map itself reads, and then lets the map's own thread turn the power on.
//
//It does NOT call into zm_tomb_capture_zones, and that is not a style choice. This menu is injected
//as scripts/shared/duplicaterender_mgr.gsc and can only reach namespaces declared in main.gsc's
//include list -- all of which are core (_zm*, shared/*). A map-specific script is not in that list
//and cannot be added to it: the include would be compiled in for EVERY map, and on the maps where
//that script does not exist every one of them would fail to link. Calling
//zm_tomb_capture_zones::set_player_controlled_area is exactly what produced "Unresolved external
//C46A59AE with 0 parameters" on load.
//
//The map's own force-capture hook is no good either -- debug_watch_for_zone_capture is inside a
///# #/ dev block, so in a retail build nothing is listening for force_zone_capture.
//
//What works, using only flag:: and clientfield:: from the shared scripts:
//
//  player_controlled per zone -- this is the real gate, not a cosmetic flag. The perk machines read
//  it at USE time in check_perk_machine_valid, so setting it is what makes a zone's perks buyable.
//  get_captured_zone_count counts these too, so any later recount agrees instead of undoing this.
//
//  power_onN per zone, which is all function_c3b54f6d does.
//
//  all_zones_captured last. The map's pack_a_punch_think is sitting on that flag in a live thread --
//  no dev block -- and responds by assembling Pack-a-Punch, running the power-on lighting and
//  setting power_on itself. So the power still comes from the map, not from us writing the flag.
CaptureAllOriginsGenerators()
{
    if(!IsDefined(level.zone_capture) || !IsDefined(level.zone_capture.zones) || !level.zone_capture.zones.size)
    {
        self iPrintlnBold("^1ERROR: ^7Generators Aren't Ready Yet");
        return false;
    }

    captured = 0;

    foreach(zone in level.zone_capture.zones)
    {
        //flag::exists first, the same way the Der Eisendrache circles are checked -- these are structs
        //and asking the flag system about a flag it never initialised is not worth risking
        if(!IsDefined(zone) || !zone flag::exists("player_controlled"))
            continue;

        //Already ours
        if(zone flag::get("player_controlled"))
            continue;

        zone flag::set("player_controlled");

        if(zone flag::exists("attacked_by_recapture_zombies"))
            zone flag::clear("attacked_by_recapture_zombies");

        //script_int is the generator's number, 1 through 6, and every one of these names is built
        //from it -- so no number, no state to set
        if(IsDefined(zone.script_int))
        {
            level flag::set("power_on" + zone.script_int);
            level clientfield::set("zone_capture_hud_generator_" + zone.script_int, 1);
            level clientfield::set("zone_capture_monolith_crystal_" + zone.script_int, 0);
        }

        captured++;

        //Spread over frames rather than firing six sets of clientfields at once
        wait 0.05;
    }

    if(!captured)
    {
        self iPrintlnBold("^1ERROR: ^7All Generators Are Already On");
        return false;
    }

    //Last, and only once every zone is marked -- this is the one the map is waiting on
    level flag::set("all_zones_captured");

    self iPrintlnBold("Generators Captured: ^2" + captured + " ^7-- Turning On Power");
    return true;
}


