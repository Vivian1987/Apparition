PopulateServerModifications(menu)
{
    switch(menu)
    {
        case "Server Modifications":
            self addMenu(menu);
                //The most-used options lead, in the order they are usually reached for.
                //
                //Turn On Power also lives on each map's own Scripts page; it is repeated here because
                //it belongs with opening the map up, and it is the row to hit before Zombie Traps will
                //do anything -- the game does not attach a trap's use handler until power is on.
                //
                //Gated on the map actually having a power flag, read straight off level.flag rather
                //than through the flag system, so a map without power simply does not show the row
                //instead of asking the flag system about something it has never heard of.
                if(IsDefined(level.flag) && IsDefined(level.flag["power_on"]))
                    self addOptBool(level flag::get("power_on"), "Turn On Power", ::ActivatePower);

                self addOptBool(IsAllDoorsOpen(), "Open All Doors & Debris", ::OpenAllDoors); //Unchecking this closes them again
                self addOpt("Music Player", ::newMenu, "Music Player");

                if(!IsVerkoMap() && IsDefined(level.chests) && level.chests.size)
                    self addOpt("Mystery Box Options", ::newMenu, "Mystery Box Options");

                self addOptSlider("Zombie Barriers", ::SetZombieBarrierState, Array("Break All", "Repair All"));
                self addOpt("Zombie Traps", ::newMenu, "Zombie Traps");
                self addOpt("Set Round", ::newMenu, "Set Round");
                self addOpt("");
                //Alphabetical from here down to Change Map. The rows above stay in reach-for order,
                //and the tail below (Change Map, Restart Game, then the destructive pair) keeps its
                //position deliberately -- those are the ones you never want to hit by accident.
                self addOpt("Anti-Join", ::newMenu, "Anti-Join");
                self addOptBool(level.AntiQuit, "Anti-Quit", ::AntiQuit);
                self addOptBool(level.AutoRespawn, "Auto-Respawn", ::AutoRespawn);
                self addOptBool(level.AutoRevive, "Auto-Revive", ::AutoRevive);
                self addOpt("Broadcast Message", ::newMenu, "Broadcast Message");
                self addOpt("Lobby Timer Options", ::newMenu, "Lobby Timer Options");
                self addOptBool((GetDvarInt("bg_gravity") == 200), "Low Gravity", ::LowGravity);
                self addOptBool(level.bzm_worldPaused, "Pause World", ::ServerPauseWorld);
                self addOpt("Spawn Bot", ::SpawnBot);
                self addOptBool(level.SuperJump, "Super Jump", ::SuperJump);
                self addOptBool((GetDvarString("g_speed") == "500"), "Super Speed", ::SuperSpeed);
                self addOptIncSlider("Timescale", ::ServerSetTimeScale, 0.5, GetDvarInt("timescale"), 5, 0.5);

                //Craftables moved into each map's own Scripts menu -- they belong with the map

                self addOpt("Change Map", ::newMenu, "Change Map");
                self addOptSlider("Restart Game", ::ServerRestartGame, Array("Full", "Fast"));
                self addOpt("");
                self addOpt("Remove All Server Modifications", ::ResetServerModifications);
                self addOpt("End Game", ::ServerEndGame);
            break;
        
        case "Set Round":
            self addMenu(menu);
                self addOpt("Custom", ::NumberPad, ::SetRound);
                self addOpt("Next Round", ::SetRound, "Next");
                self addOpt("Previous Round", ::SetRound, "Previous");
            break;
        
        case "Anti-Join":
            if(!IsDefined(level.antiJoinPassword))
                level.antiJoinPassword = "";

            password = (level.antiJoinPassword == "") ? "^1Not Set" : level.antiJoinPassword;

            self addMenu(menu);
                self addOptBool(level.antiJoin, "Anti-Join", ::AntiJoin);
                self addOpt("Clan Tag Password: " + password, ::Keyboard, ::SetAntiJoinPassword);
                self addOpt("Clear Password", ::ClearAntiJoinPassword);
            break;
        
        //A page of its own rather than more rows on the general presets. These are the ones you fire
        //at a friend mid-game, and burying them among "Power Is On" would mean scrolling past the
        //whole lot every time you wanted to tell someone the zombies are the ones with their arms out.
        //
        //Deliberately aimed at nobody in particular -- second person or "somebody", never a name --
        //so they land whoever you are playing with.
        case "Banter Messages":
            self addMenu("Banter");
                self addOpt("Down Again", ::SendBroadcastPreset, "^7Somebody is down again. ^1Shocking.");
                self addOpt("Arms Out", ::SendBroadcastPreset, "^7The zombies are the ones with their ^1arms out");
                self addOpt("Whole Round", ::SendBroadcastPreset, "^2Great job ^7-- a whole round without going down");
                self addOpt("Wall Gun", ::SendBroadcastPreset, "^7Somebody found the wall gun. ^2We are all so proud.");
                self addOpt("Best Player", ::SendBroadcastPreset, "^7You are our ^2best ^7player. Do not fact check this.");
                self addOpt("In Your Defence", ::SendBroadcastPreset, "^7In your defence, ^1round 4 ^7is notoriously difficult");
                self addOpt("Never Downed", ::SendBroadcastPreset, "^7Never been downed. Also never ^1left spawn.");
                self addOpt("Carrying", ::SendBroadcastPreset, "^7Carrying this team since round 1 ^2<3");
                self addOpt("Doing Amazing", ::SendBroadcastPreset, "^7You are doing ^2amazing ^7sweetie");
                self addOpt("Backbone", ::SendBroadcastPreset, "^7You are the ^2backbone ^7of this team. The team has ^1no spine.");
                self addOpt("Points", ::SendBroadcastPreset, "^2400 points ^7and a dream");
                self addOpt("MVP", ::SendBroadcastPreset, "^2MVP ^7-- most valuable ^1prone");
                self addOpt("Entered The Chat", ::SendBroadcastPreset, "^5The carry ^7has entered the chat. ^1Everybody down.");
                self addOpt("Zombies Are Good", ::SendBroadcastPreset, "^6You ^7are not bad at zombies. Zombies are just ^2very good at you.");
                self addOpt("Warning", ::SendBroadcastPreset, "^3WARNING: ^7Somebody is holding a ^1Ray Gun");
                self addOpt("Eleven Times", ::SendBroadcastPreset, "^4Somebody ^7has been revived ^1eleven ^7times this round");
                self addOpt("Headshot", ::SendBroadcastPreset, "^2That was a headshot. ^5Screenshot it.");
                self addOpt("Buy Some Jug", ::SendBroadcastPreset, "^7Somebody buy ^2Juggernog ^7before this gets embarrassing");
                self addOpt("A Crawler", ::SendBroadcastPreset, "^1Down ^7to a ^3crawler");
                self addOpt("Team Maths", ::SendBroadcastPreset, "^5Team ^7= ^2everyone ^7- ^1whoever is down");
                self addOpt("Biggest Heart", ::SendBroadcastPreset, "^6Most downs ^7on the team and the ^2biggest heart");
                self addOpt("Speedrun", ::SendBroadcastPreset, "^3Somebody ^7is speedrunning ^1round 3");
                self addOpt("Do Not Follow", ::SendBroadcastPreset, "^4Do not follow me. ^7I do not know either.");
                self addOpt("Opened A Door", ::SendBroadcastPreset, "^2A door was opened! ^5Historic.");
                self addOpt("The Strategy", ::SendBroadcastPreset, "^7The strategy: ^1run in circles ^7and ^3hope");
                self addOpt("The Trap", ::SendBroadcastPreset, "^6We love this team. ^7We do not ^2trust ^7it near the trap.");
                self addOpt("Water Is Wet", ::SendBroadcastPreset, "^1Somebody is down. ^7In other news, water is ^5wet.");
                self addOpt("Got A Kill", ::SendBroadcastPreset, "^2A kill! ^3It was the trap, but still.");
                self addOpt("");

                self addOpt("Camping Spot", ::SendBroadcastPreset, "^7That is not a strategy, that is a ^1hiding place");
                self addOpt("Train Fell Apart", ::SendBroadcastPreset, "^3The train ^7lasted ^1four seconds");
                self addOpt("Behind You", ::SendBroadcastPreset, "^1Behind you. ^7No, the other behind you.");
                self addOpt("Bought The Wrong Door", ::SendBroadcastPreset, "^2Great door. ^7Wrong door, but great door.");
                self addOpt("Out Of Ammo", ::SendBroadcastPreset, "^1Out of ammo ^7on round ^33");
                self addOpt("Knifing It", ::SendBroadcastPreset, "^7Still knifing them on round ^120^7. ^2Bold.");
                self addOpt("Missed The Box", ::SendBroadcastPreset, "^5The box moved. ^7Nobody tell them.");
                self addOpt("Perk Poor", ::SendBroadcastPreset, "^1No perks, no plan, ^2full confidence");
                self addOpt("Saved By The Trap", ::SendBroadcastPreset, "^2Saved by the trap ^7again");
                self addOpt("Took The Ray Gun", ::SendBroadcastPreset, "^7Somebody took the ^1Ray Gun ^7and went ^3down ^7with it");
                self addOpt("Revive Me", ::SendBroadcastPreset, "^1I am down ^7and you are ^3sprinting away");
                self addOpt("Nice Of You", ::SendBroadcastPreset, "^2Nice of you to join us ^7on round ^58");
                self addOpt("");

                self addOpt("Good Round", ::SendBroadcastPreset, "^2Genuinely good round ^7from everyone");
                self addOpt("Carried Us", ::SendBroadcastPreset, "^2That carried us. ^7Well played.");
                self addOpt("Clutch", ::SendBroadcastPreset, "^5Absolute clutch");
                self addOpt("Proud Of You", ::SendBroadcastPreset, "^7Jokes aside, ^2proud of you");
                self addOpt("Love This Team", ::SendBroadcastPreset, "^7I ^1love ^7this team");
            break;

        //Replaces the old Message Menu, which had four presets across two pages and its own separate
        //display path. These go out through the same broadcast pipeline as a typed message, so they get
        //the same style, the same duration and the same typing effect.
        //
        //Picking one sets it AND sends it. A preset you have to then go and send is not a preset.
        case "Broadcast Presets":
            self addMenu("Preset Messages");
                self addOpt("Welcome", ::SendBroadcastPreset, "Welcome To " + GetMenuName());
                self addOpt("Modded Lobby", ::SendBroadcastPreset, "^2Modded Lobby ^7-- Sit Back And Enjoy");
                self addOpt("Hosted By", ::SendBroadcastPreset, "Hosted By ^2" + CleanName(self getName()));
                self addOpt("Good Luck", ::SendBroadcastPreset, "^2Good Luck ^7& ^2Have Fun");
                self addOpt("Ask First", ::SendBroadcastPreset, "^7Ask Before You Take");
                self addOpt("");

                self addOpt("Stay Together", ::SendBroadcastPreset, "^1Train Them ^7-- Don't Split Up");
                self addOpt("Power Is On", ::SendBroadcastPreset, "^2Power Is On");
                self addOpt("Someone Is Down", ::SendBroadcastPreset, "^1Someone Is Down ^7-- Go Revive");
                self addOpt("Box Is Moving", ::SendBroadcastPreset, "^2The Box Is Moving");
                self addOpt("Save Your Ammo", ::SendBroadcastPreset, "^1High Round Incoming ^7-- Save Your Ammo");
                self addOpt("Buy The Door", ::SendBroadcastPreset, "^7Buy A Door, Not A Wall Gun");
                self addOpt("Free Perks", ::SendBroadcastPreset, "^2Perks Are Free ^7This Round");
                self addOpt("Mind The Trap", ::SendBroadcastPreset, "^1Do Not Shoot The Trap");
                self addOpt("Max Ammo", ::SendBroadcastPreset, "^2Max Ammo ^7Coming Up");
                self addOpt("");

                self addOpt("Divinium", ::SendBroadcastPreset, "^BBUTTON_ZM_VIAL_ICON^ ^BBUTTON_ZM_VIAL_ICON^ ^BBUTTON_ZM_VIAL_ICON^");
                self addOpt("Who's Modding?", ::SendBroadcastPreset, "^1Who's Modding?");
                self addOpt("Nice Shot", ::SendBroadcastPreset, "^2Nice Shot");
                self addOpt("Deranked", ::SendBroadcastPreset, "^7You've Been ^1Deranked");
                self addOpt("Say Goodnight", ::SendBroadcastPreset, "^7Say Goodnight");
                self addOpt("GG", ::SendBroadcastPreset, "^2GG");
                self addOpt("");

                self addOpt("Stop Camping", ::SendBroadcastPreset, "^1Stop Camping");
                self addOpt("Last Warning", ::SendBroadcastPreset, "^1Last Warning");
                self addOpt("Round Restarting", ::SendBroadcastPreset, "^2Round Restarting");
            break;

        case "Broadcast Message":
            if(!IsDefined(level.BroadcastMessage))
                level.BroadcastMessage = "";

            self addMenu(menu);
                self addOpt("Type Message", ::Keyboard, ::SetBroadcastMessage);
                self addOpt("Read Message From Console", ::LoadBroadcastMessageFromConsole);
                self addOpt("Preset Messages", ::newMenu, "Broadcast Presets");
                self addOpt("Banter", ::newMenu, "Banter Messages");
                self addOpt("Message: " + ((level.BroadcastMessage == "") ? "^1Not Set" : "^2" + level.BroadcastMessage));
                self addOpt("");
                //BO3's own colour codes rather than a custom palette, so a broadcast looks like every
                //other piece of game text. The code is applied as a prefix, which means a preset with
                //its own codes inside it still overrides this partway through -- that is the format
                //working as intended, not a conflict.
                self addOptSlider("Text Colour", ::SetBroadcastColor, Array("White", "Red", "Green", "Yellow", "Blue", "Cyan", "Pink", "Grey", "Black", "Dark Grey"));
                self SetSliderStart(BroadcastColorName());
                self addOpt("");
                self addOpt("Send To All Players", ::BroadcastMessageToAll);
                self addOpt("Clear Message", ::ClearBroadcastMessage);
            break;

        case "Lobby Timer Options":
            if(!IsDefined(level.LobbyTime))
                level.LobbyTime = 10;
            
            self addMenu(menu);
                self addOptBool(level.LobbyTimer, "Lobby Timer", ::LobbyTimer);
                self addOptIncSlider("Set Lobby Timer", ::SetLobbyTimer, 1, 10, 30, 1);
            break;
        
        case "Mystery Box Options":
            //Reachable directly from a saved menu position, where the guard on the parent menu
            //doesn't apply, so the chest is checked here too rather than assumed
            activeChest = (IsDefined(level.chests) && IsDefined(level.chests[level.chest_index])) ? level.chests[level.chest_index] : undefined;

            self addMenu(menu);
                //Shortest label at the top, longest at the bottom. Equal-length labels are
                //alphabetical between themselves so the order is stable rather than arbitrary.
                self addOpt("Rotate", ::RotateMysteryBox);
                self addOptBool(level.DisableMysteryBox, "Disable", ::DisableMysteryBox);
                self addOpt("Weapons", ::newMenu, "Mystery Box Weapons");
                self addOptBool(AllBoxesActive(), "Show All", ::ShowAllChests);
                self addOpt("Force Joker", ::BoxForceJoker);
                self addOpt("Joker Model", ::newMenu, "Joker Model");
                self addOptBool((GetDvarString("magic_chest_movable") == "0"), "Never Moves", ::BoxNeverMoves);
                self addOptBool((IsDefined(activeChest) && IsDefined(activeChest.old_cost) && activeChest.old_cost != 950), "Custom Price", ::NumberPad, ::SetBoxPrice);
            break;
        
        case "Mystery Box Weapons":
            self addMenu("Weapons");
                self addOpt("Normal", ::newMenu, "Mystery Box Normal Weapons");
                self addOpt("Upgraded", ::newMenu, "Mystery Box Upgraded Weapons");
                self addOpt("Extra Weapons", ::newMenu, "Mystery Box Extra Weapons");
            break;

        //Weapons and equipment that exist on this map but aren't part of the box's normal pool -- the
        //Death Machine, equipment, and anything from the wider zombies weapon set the map happens to
        //have loaded. Every entry is tested against the running map first, so the list only ever shows
        //what is genuinely available here.
        case "Mystery Box Extra Weapons":
            extras = GetExtraBoxWeapons();

            self addMenu("Extra Weapons");

                if(IsDefined(extras) && extras.size)
                {
                    self addOptBool(IsAllExtraWeaponsInBox(), "Enable All", ::EnableAllExtraWeaponsInBox);
                    self addOpt("");

                    for(a = 0; a < extras.size; a++)
                        self addOptBool(IsWeaponInBox(extras[a]), BoxWeaponName(extras[a]), ::SetBoxWeaponState, extras[a]);
                }
                else
                {
                    self addOpt("None Available On This Map");
                }
            break;
        
        case "Mystery Box Normal Weapons":
        case "Mystery Box Upgraded Weapons":
            arr = [];

            if(menu == "Mystery Box Normal Weapons")
            {
                upgraded = false;
                titleString = "Normal Weapons";
                type = level.zombie_weapons;
            }
            else
            {
                upgraded = true;
                titleString = "Upgraded Weapons";
                type = level.zombie_weapons_upgraded;
            }

            weaps = GetArrayKeys(type);

            self addMenu(titleString);
                self addOptBool(IsAllWeaponsInBox(upgraded), "Enable All", ::EnableAllWeaponsInBox, upgraded);
                self addOpt("");

                //Pass 1 -- the standard weapon classes
                if(IsDefined(weaps) && weaps.size)
                {
                    for(a = 0; a < weaps.size; a++)
                    {
                        //Staffs are listed under Extra Weapons and must not appear here. This pass had no
                        //staff check at all -- only pass 2 did -- on the assumption written in pass 2's
                        //comment that specials never report a standard class. A staff that does report one
                        //landed here with nothing to stop it, which is why they kept showing up.
                        //
                        //IsHoldableBoxWeapon is here for the same reason: without it the shared blocked list
                        //never applied to this pass either, so the upgraded staffs and staff_revive could
                        //reach the page through it.
                        if(!IsBoxWeaponCandidate(weaps[a]) || !IsHoldableBoxWeapon(weaps[a]) || IsStaffWeapon(weaps[a]) || !IsStandardBoxClass(weaps[a]) || IsMenuBoxAlias(weaps[a]))
                            continue;

                        if(!upgraded && IsSubStr(weaps[a].name, "upgraded"))
                            continue;

                        strng = BoxWeaponName(weaps[a]);

                        if(!IsInArray(arr, strng))
                        {
                            arr[arr.size] = strng;
                            self addOptBool(IsWeaponInBox(weaps[a]), strng, ::SetBoxWeaponState, weaps[a]);
                        }
                    }
                }

                //Pass 2 -- everything else the map registered. Wonder weapons and map specials(the Wunderwaffe DG-2 on
                //The Giant, the Shadows Of Evil specials, staffs, bows, etc) don't report one of the standard classes,
                //which is the only reason they never showed up in this list before.
                specials = [];

                if(IsDefined(weaps) && weaps.size)
                {
                    for(a = 0; a < weaps.size; a++)
                    {
                        //Staffs are listed under Extra Weapons instead, so they are not repeated here
                        //IsHoldableBoxWeapon is in here now. The blocked list claimed to be the one place
                        //every list agreed on, but this one never asked it -- which is how staff_revive
                        //reached this page: IsStaffWeapon deliberately returns false for it so Extras
                        //skips it, and nothing else here was looking.
                        if(!IsBoxWeaponCandidate(weaps[a]) || !IsHoldableBoxWeapon(weaps[a]) || IsStandardBoxClass(weaps[a]) || IsMenuBoxAlias(weaps[a]) || IsStaffWeapon(weaps[a]))
                            continue;

                        if(!upgraded && IsSubStr(weaps[a].name, "upgraded"))
                            continue;

                        strng = BoxWeaponName(weaps[a]);

                        if(!IsInArray(arr, strng))
                        {
                            arr[arr.size] = strng;
                            specials[specials.size] = weaps[a];
                        }
                    }
                }

                //The Wunderwaffe is added by name as well, so it's guaranteed to be here on the maps that have it
                wunderwaffe = GetWeapon(upgraded ? "tesla_gun_upgraded" : "tesla_gun");

                if(IsDefined(wunderwaffe) && wunderwaffe != level.weaponnone && IsDefined(level.zombie_weapons[zm_weapons::get_base_weapon(wunderwaffe)]) && !IsInArray(arr, BoxWeaponName(wunderwaffe)))
                {
                    arr[arr.size] = BoxWeaponName(wunderwaffe);
                    specials[specials.size] = wunderwaffe;
                }

                if(specials.size)
                {
                    self addOpt("");

                    for(a = 0; a < specials.size; a++)
                        self addOptBool(IsWeaponInBox(specials[a]), BoxWeaponName(specials[a]), ::SetBoxWeaponState, specials[a]);
                }

                //The Death Machine and the equipment block that used to sit here are gone. Both are
                //extras rather than normal box weapons, and every one of them -- Death Machine,
                //G-Strike, the monkeys, frags -- is already listed under Extra Weapons, so this page
                //was showing the same things twice.
            break;
        
        case "Joker Model":
            self addMenu(menu);
                self addOptBool((level.chest_joker_model == level.saved_jokerModel), "Reset", ::SetBoxJokerModel, level.saved_jokerModel);
                self addOpt("");

                for(a = 0; a < level.menu_models.size; a++)
                    self addOptBool((level.chest_joker_model == level.menu_models[a]), CleanString(level.menu_models[a]), ::SetBoxJokerModel, level.menu_models[a]);
            break;
        
        case "Zombie Craftables":
            craftables = GetArrayKeys(level.zombie_include_craftables);

            self addMenu("Craftables");

                if(!IsAllCraftablesCollected())
                    self addOpt("Collect All", ::CollectAllCraftables);

                //Collect All gathers the parts and presses the bench. Build All finishes them through
                //the map's own completion path, which is what puts each one where it belongs.
                if(!IsAllCraftablesComplete())
                    self addOpt("Build All", ::BuildAllCraftables);

                self addOpt("Drop Held Parts", ::DropHeldCraftablePieces);
                self addOpt("");

                for(a = 0; a < craftables.size; a++)
                {
                    if(IsCraftableCollected(craftables[a]) || craftables[a] == "open_table" || IsSubStr(craftables[a], "ritual_") || IsSubStr(craftables[a], "wafflesniper"))
                        continue;
                    
                    self addOpt(CraftableName(craftables[a]), ::newMenu, craftables[a]);
                }
            break;
        
        case "Zombie Traps":
            self addMenu(menu);

                if(IsDefined(level.menu_traps) && level.menu_traps.size)
                {
                    self addOpt("Activate All Traps", ::ActivateAllZombieTraps);
                    self addOpt("Reset Trap Cooldowns", ::ResetZombieTrapCooldowns);
                    self addOptBool(level.NoTrapCooldown, "No Trap Cooldown", ::NoTrapCooldown);
                    self addOpt("");

                    for(a = 0; a < level.menu_traps.size; a++)
                    {
                        if(IsDefined(level.menu_traps[a]))
                            self addOpt(TrapDisplayName(level.menu_traps[a], a), ::ActivateZombieTrap, a);
                    }
                }
                else
                    self addOpt("^1No Traps Found On This Map");
            break;
        
        case "Change Map":
            mapNames = Array("zm_zod", "zm_factory", "zm_castle", "zm_island", "zm_stalingrad", "zm_genesis", "zm_prototype", "zm_asylum", "zm_sumpf", "zm_theater", "zm_cosmodrome", "zm_temple", "zm_moon", "zm_tomb");

            self addMenu(menu);

                for(a = 0; a < mapNames.size; a++)
                    self addOptBool((level.script == mapNames[a]), ReturnMapName(mapNames[a]), ::ServerChangeMap, mapNames[a]);
            break;
    }
}

SuperJump()
{
    level.SuperJump = BoolVar(level.SuperJump);
    SetJumpHeight(Is_True(level.SuperJump) ? 1023 : 39);
}

LowGravity()
{
    SetDvar("bg_gravity", (GetDvarInt("bg_gravity") == level.BgGravity) ? 200 : level.BgGravity);
}

SuperSpeed()
{
    SetDvar("g_speed", (GetDvarString("g_speed") == level.GSpeed) ? "500" : level.GSpeed);
}

ServerSetTimeScale(timescale)
{
    if(GetDvarFloat("timescale") == timescale)
        return;
    
    SetDvar("timescale", timescale);
}

ChangeRoundValidation()
{
	if(!level flag::get("spawn_zombies"))
		return false;

	zombies = GetAITeamArray(level.zombie_team);

	if(!IsDefined(zombies) || zombies.size < 1)
		return false;

	if(IsDefined(level.var_35efa94c))
	{
		if(![[ level.var_35efa94c ]]())
			return false;
	}

	if(Is_True(level.var_dfd95560))
		return false;

	return true;
}

SetRound(round = 1)
{
    if(!ChangeRoundValidation())
        return self iPrintlnBold("^1ERROR: ^7You Can't Change The Round Right Now");
    
    if(Is_True(level.var_dfd95560))
        return self iPrintlnBold("^1ERROR: ^7The Round Is Already Being Changed");
    
    if(IsString(round))
    {
        if(round == "Previous")
            round = level.round_number - 1;
        else
            round = level.round_number + 1;
    }

    level.var_dfd95560 = true;
    round--;

    if(round >= 255 || round <= 0)
        round = (round >= 255) ? 254 : 0;
    
	level.zombie_total = 0;
	zombie_utility::ai_calculate_health(round);

	level.round_number = (round - 1);
    world.roundnumber = (round ^ 115);
    SetRoundsPlayed(round);

	level notify("kill_round");
	PlaySoundAtPosition("zmb_bgb_round_robbin", (0, 0, 0));
	wait 0.1;

	zombies = GetAITeamArray(level.zombie_team);
    
	if(IsDefined(zombies))
	{
		e_last = undefined;

		foreach(zombie in zombies)
		{
			if(IsDefined(zombie))
				e_last = zombie;
		}

		if(IsDefined(e_last))
		{
			level.last_ai_origin = e_last.origin;
			level notify("last_ai_down", e_last);
		}
	}

	util::wait_network_frame();

	if(IsDefined(zombies))
	{
		foreach(zombie in zombies)
		{
			if(!IsDefined(zombie))
				continue;

			zombie DoDamage(zombie.health + 666, zombie.origin);
		}
	}
    
	level.var_dfd95560 = undefined;
}

AntiJoin()
{
    level.antiJoin = BoolVar(level.antiJoin);

    value = Is_True(level.antiJoin) ? "1" : "0";
    SetDvar("antiJoin", "" + value);
}

SetAntiJoinPassword(password = "")
{
    if(password == level.antiJoinPassword)
        return;
    
    if(password.size > 4)
        return self iPrintlnBold("^1ERROR: ^7Password Can't Be Greater Than 4 Chars");
    
    level.antiJoinPassword = password;
    SetDvar("antiJoinPassword", password);
}

ClearAntiJoinPassword()
{
    level.antiJoinPassword = "";
    SetDvar("antiJoinPassword", "");
    self RefreshMenu(self getCurrent(), self getCursor());
}

AntiQuit()
{
    level.AntiQuit = BoolVar(level.AntiQuit);
    SetMatchFlag("disableIngameMenu", Is_True(level.AntiQuit));
}

AutoRevive()
{
    level endon("game_ended");

    level.AutoRevive = BoolVar(level.AutoRevive);

    while(Is_True(level.AutoRevive))
    {
        foreach(player in level.players)
        {
            if(IsDefined(player) && player isDown())
                player thread PlayerRevive(player);
        }

        wait 0.1;
    }
}

AutoRespawn()
{
    level endon("game_ended");
    
    level.AutoRespawn = BoolVar(level.AutoRespawn);
    
    while(Is_True(level.AutoRespawn))
    {
        foreach(player in level.players)
        {
            if(IsDefined(player) && !Is_Alive(player))
                player thread ServerRespawnPlayer(player);
        }

        wait 0.1;
    }
}

ServerPauseWorld()
{
    if(!Is_True(level.bzm_worldPaused))
    {
        level.bzm_worldPaused = true;
        level flag::set("world_is_paused");
    }
    else
    {
        level.bzm_worldPaused = false;
        level flag::clear("world_is_paused");
    }

    SetPauseWorld(level.bzm_worldPaused);
}

//Broadcast Message
//Replaces the old scrolling Newsbar. Type a message and push it out to everyone in the lobby.
//The in-menu keyboard is there for controllers and quick edits. 'Read Message From Console' is the
//full-keyboard route: it reads the apparition_message dvar.
//
//Opening that console is NOT something this script can do. GSC is server-side and BO3 has no
//console-open or command-execution function at all -- the console is a client key bind, and script
//cannot press a key. The Companion's Broadcast Message window does it instead, because a Windows
//process can send keystrokes: it focuses the game, opens the console, pastes the set command and
//closes it again. Setting the dvar by hand still works exactly as before.


//BO3's text format is a caret followed by a digit, and the game renders it natively wherever text is
//drawn. Storing the NAME rather than the code keeps the slider able to reopen on the current value,
//since SetSliderStart matches by the exact string in the list.
BroadcastColorName()
{
    if(!IsDefined(level.BroadcastColorName))
        return "White";

    return level.BroadcastColorName;
}

BroadcastColorCode()
{
    switch(BroadcastColorName())
    {
        case "Red":    return "^1";
        case "Green":  return "^2";
        case "Yellow": return "^3";
        case "Blue":   return "^4";
        case "Cyan":   return "^5";
        case "Pink":   return "^6";
        case "Grey":   return "^8";
        case "Black":  return "^0";
        case "Dark Grey": return "^9";
    }

    return "^7";
}

SetBroadcastColor(name)
{
    if(!IsDefined(name))
        return;

    level.BroadcastColorName = name;
}
SetBroadcastMessage(message)
{
    if(!IsDefined(message))
        return;

    level.BroadcastMessage = message;
    self RefreshMenu(self getCurrent(), self getCursor(), true);
}

LoadBroadcastMessageFromConsole()
{
    message = GetDvarString("apparition_message");

    if(!IsDefined(message) || message == "")
        return self iPrintlnBold("^1ERROR: ^7Nothing Set. Use Broadcast Message In The Companion, Or ^2set apparition_message \"your text\"");

    level.BroadcastMessage = message;

    self iPrintlnBold("Message Loaded: ^2" + message);
    self RefreshMenu(self getCurrent(), self getCursor(), true);
}

ClearBroadcastMessage()
{
    level.BroadcastMessage = "";

    SetDvar("apparition_message", "");
    self RefreshMenu(self getCurrent(), self getCursor(), true);
}




//A preset sets the message and sends it in one press. A preset you then have to go and send
//separately is just a slower way of typing.
SendBroadcastPreset(message)
{
    if(!IsDefined(message) || message == "")
        return;

    level.BroadcastMessage = message;

    self BroadcastMessageToAll();
    self RefreshMenu(self getCurrent(), self getCursor(), true);
}
//Sent as a native BO3 notification now, the same iPrintlnBold the menu's own messages use, rather than
//a custom HUD element typed out a character at a time.
//
//That drops three things with it and each was only there to serve the old element: the typing effect,
//Display Style, and Display Time. A native notification has one look and one duration decided by the
//game -- which is the whole point of using it, since it then matches every other message on screen
//instead of approximating one.
BroadcastMessageToAll()
{
    if(!IsDefined(level.BroadcastMessage) || level.BroadcastMessage == "")
        return self iPrintlnBold("^1ERROR: ^7Type A Message First");

    //Prefixed with the chosen colour so plain text picks it up. Anything the message sets itself takes
    //over from that point on, which is how BO3 text format is meant to behave.
    message = BroadcastColorCode() + level.BroadcastMessage;

    foreach(player in level.players)
    {
        if(IsDefined(player) && IsPlayer(player))
            player iPrintlnBold(message);
    }
}


LobbyTimer()
{
    level.LobbyTimer = BoolVar(level.LobbyTimer);

    if(Is_True(level.LobbyTimer))
    {
        level endon("EndLobbyTimer");

        foreach(player in level.players)
        {
            player.LobbyTimer = player OpenLUIMenu("HudElementTimer", true);

            player SetLUIMenuData(player.LobbyTimer, "x", 25);
            player SetLUIMenuData(player.LobbyTimer, "y", 600);
            player SetLUIMenuData(player.LobbyTimer, "height", 28);
            player SetLUIMenuData(player.LobbyTimer, "time", (GetTime() + ((level.LobbyTime * 60) * 1000)));
        }

        wait (level.LobbyTime * 60);

        foreach(player in level.players)
        {
            if(IsDefined(player) && IsDefined(player.LobbyTimer))
                player CloseLUIMenu(player.LobbyTimer);
        }
        
        if(Is_True(level.AntiEndGame))
            level AntiEndGame();
        
        level thread globallogic::forceend();
    }
    else
    {
        foreach(player in level.players)
        {
            if(IsDefined(player.LobbyTimer))
                player CloseLUIMenu(player.LobbyTimer);
        }

        level notify("EndLobbyTimer");
    }
}

SetLobbyTimer(time)
{
    if(time <= 0)
        return self iPrintln("^1ERROR: ^7Lobby Timer Must Be Greater Than 0");

    level.LobbyTime = time;

    if(Is_True(level.LobbyTimer))
    {
        for(a = 0; a < 2; a++)
            LobbyTimer();
    }
}

DisableMysteryBox()
{
    level.DisableMysteryBox = BoolVar(level.DisableMysteryBox);

    foreach(chest in level.chests)
    {
        if(!IsDefined(chest) || !IsDefined(chest.unitrigger_stub))
            continue;
        
        if(Is_True(level.DisableMysteryBox))
        {
            if(IsDefined(chest.unitrigger_stub.prompt_and_visibility_func))
                chest.savedFunction = chest.unitrigger_stub.prompt_and_visibility_func;
            
            chest.unitrigger_stub.prompt_and_visibility_func = ::overrideChestFunction;
        }
        else
        {
            if(IsDefined(chest.savedFunction))
                chest.unitrigger_stub.prompt_and_visibility_func = chest.savedFunction;
        }
    }
}

overrideChestFunction(player)
{
    return false;
}

SetBoxPrice(price)
{
    foreach(chest in level.chests)
    {
        chest.old_cost = price;
        
        if(!Is_True(level.zombie_vars["zombie_powerup_fire_sale_on"]))
            chest.zombie_cost = price;
    }
}

BoxNeverMoves()
{
    if(AllBoxesActive())
        return self iPrintlnBold("^1ERROR: ^7You Can't Use This Option While All Mystery Boxes Are Active");
    
    SetDvar("magic_chest_movable", (GetDvarString("magic_chest_movable") == "1") ? "0" : "1");
}

ShowAllChests()
{
    if(Is_True(level.ShowAllChestsWaiting))
        return;
    level.ShowAllChestsWaiting = true;

    menu = self getCurrent();
    curs = self getCursor();

    if(!AllBoxesActive())
    {
        foreach(chest in level.chests)
        {
            if(chest.hidden)
                chest thread zm_magicbox::show_chest();
            
            chest thread TriggerFix();
            chest thread FirsaleFix();
        }
        
        SetDvar("magic_chest_movable", "0");

        while(!AllBoxesActive())
            wait 0.1;
        
        self RefreshMenu(menu, curs);

        if(Is_True(level.ShowAllChestsWaiting))
            level.ShowAllChestsWaiting = BoolVar(level.ShowAllChestsWaiting);
    }
    else
    {
        foreach(chest in level.chests)
        {
            if(!chest.hidden && chest != level.chests[level.chest_index])
            {
                chest.was_temp = true;
                chest zm_magicbox::hide_chest();
            }
            
            chest notify("EndBoxFixes");
        }
        
        SetDvar("magic_chest_movable", "1");

        while(AllBoxesActive())
            wait 0.1;
        
        self RefreshMenu(menu, curs);
        
        if(Is_True(level.ShowAllChestsWaiting))
            level.ShowAllChestsWaiting = BoolVar(level.ShowAllChestsWaiting);
    }
}

TriggerFix()
{
    self endon("EndBoxFixes");

    if(!IsDefined(self.zbarrier))
        return;
    
    while(IsDefined(self))
    {
        self.zbarrier waittill("closed");
        thread zm_unitrigger::register_static_unitrigger(self.unitrigger_stub, zm_magicbox::magicbox_unitrigger_think);
    }
}

FirsaleFix()
{
    self endon("EndBoxFixes");
    
    while(IsDefined(self))
    {
        level waittill("fire_sale_off");
        self.was_temp = undefined;
    }
}

AllBoxesActive()
{
    foreach(chest in level.chests)
    {
        if(Is_True(chest.hidden))
            return false;
    }
    
    return true;
}

BoxForceJoker()
{
    if(AllBoxesActive())
        return self iPrintlnBold("^1ERROR: ^7You Can't Use This Option While All Mystery Boxes Are Active");
    
    SetDvar("magic_chest_movable", "1");
    level.chest_accessed = 999;
    level.chest_moves = 0;

    self RefreshMenu(self getCurrent(), self getCursor()); //Needs to refresh the menu since 'magic_chest_movable' is a dvar used as a bool option
}

SetBoxJokerModel(model)
{
    level.chest_joker_model = model;
}

BoxWeaponName(weapon)
{
    if(!IsDefined(weapon))
        return "Unknown Weapon";

    //Overrides come first. The Origins staffs are named by ELEMENT internally, and two of those
    //names don't match what the game calls them: staff_water is the Ice Staff and staff_air is the
    //Wind Staff. With no display name on the asset the menu was falling through to the raw
    //internal name and showing "Staff Water" / "Staff Air".
    override = FriendlyWeaponName(weapon);

    if(IsDefined(override))
        return override;

    if(IsDefined(weapon.displayname) && MakeLocalizedString(weapon.displayname) != "")
        return weapon.displayname;

    return CleanString(weapon.name);
}

//Craftables are keyed by ELEMENT internally and two of those names aren't what the game calls the
//staff: elemental_staff_water is the Ice Staff and elemental_staff_air is the Wind Staff. Without
//this the menu shows the raw key cleaned up, i.e. "Elemental Staff Water".
CraftableName(craftable)
{
    if(!IsDefined(craftable) || !IsString(craftable))
        return CleanString(craftable);

    switch(craftable)
    {
        case "elemental_staff_water":     return "Staff Of Ice";
        case "elemental_staff_air":       return "Staff Of Wind";
        case "elemental_staff_fire":      return "Staff Of Fire";
        case "elemental_staff_lightning": return "Staff Of Lightning";
        case "elemental_staff_elec":      return "Staff Of Lightning";
    }

    return CleanString(craftable);
}

FriendlyWeaponName(weapon)
{
    if(!IsDefined(weapon) || !IsDefined(weapon.name))
        return undefined;

    switch(weapon.name)
    {
        case "dubprime8":                return "Upgraded Monkey Bomb";
        case "staff_water":              return "Staff Of Ice";
        case "staff_air":                return "Staff Of Wind";
        case "staff_fire":               return "Staff Of Fire";
        case "staff_lightning":          return "Staff Of Lightning";

        //Upgraded staffs have their own names in game rather than an "upgraded" suffix
        case "staff_water_upgraded":     return "Ull's Arrow";
        case "staff_air_upgraded":       return "Boreas' Fury";
        case "staff_fire_upgraded":      return "Kagutsuchi's Blood";
        case "staff_lightning_upgraded": return "Kimat's Bite";
    }

    return undefined;
}

//A real, givable weapon -- not a knife, a grenade, a viewmodel or the 'none' placeholder
IsBoxWeaponCandidate(weapon)
{
    if(!IsDefined(weapon) || !IsDefined(weapon.name) || weapon.name == "none")
        return false;

    if(IsDefined(level.weaponnone) && weapon == level.weaponnone)
        return false;

    if(Is_True(weapon.isgrenadeweapon) || IsSubStr(weapon.name, "knife") || IsSubStr(weapon.name, "flourish") || IsSubStr(weapon.name, "bgb_grab"))
        return false;

    return true;
}

IsStandardBoxClass(weapon)
{
    if(!IsDefined(weapon))
        return false;

    weaponsVar = Array("assault", "smg", "lmg", "sniper", "cqb", "pistol", "launcher", "special");
    base = zm_weapons::get_base_weapon(weapon);

    if(!IsDefined(base))
        base = weapon;

    return IsInArray(weaponsVar, ToLower(CleanString(zm_utility::GetWeaponClassZM(base))));
}

//The magic box picks from level.zombie_weapons. Upgraded weapons live in level.zombie_weapons_upgraded instead, so when
//one was selected the box looked up a key that didn't exist and read a field off nothing -- that's the crash, and the
//reason the whole 'Upgraded' list never did anything. Pointing the upgraded key at the base weapon's entry gives the box
//something valid to read while still handing the player the upgraded gun.
AddBoxWeaponAlias(weapon)
{
    if(!IsDefined(weapon) || IsDefined(level.zombie_weapons[weapon]))
        return;

    //Prefer the weapon's own base entry(upgraded guns). The Death Machine and equipment have no base
    //registered at all, which is why selecting them did nothing -- the box had no entry to read, so
    //they were filtered straight back out. Any registered weapon's entry works as the stand-in: it
    //only supplies the cost/hint the box reads, and the weapon handed over is still the chosen one.
    donor = zm_weapons::get_base_weapon(weapon);

    if(!IsDefined(donor) || donor == weapon || !IsDefined(level.zombie_weapons[donor]))
    {
        donor = undefined;
        keys = GetArrayKeys(level.zombie_weapons);

        if(IsDefined(keys) && keys.size)
        {
            for(a = 0; a < keys.size; a++)
            {
                if(IsDefined(keys[a]) && IsDefined(level.zombie_weapons[keys[a]]) && Is_True(level.zombie_weapons[keys[a]].is_in_box))
                {
                    donor = keys[a];
                    break;
                }
            }
        }
    }

    if(!IsDefined(donor) || !IsDefined(level.zombie_weapons[donor]))
        return;

    if(!IsDefined(level.custom_boxAliases))
        level.custom_boxAliases = [];

    //A PRIVATE struct, not a reference to the donor's. Sharing the donor struct leaked in two ways:
    //the game's can-upgrade/get-upgrade path would hand out the DONOR's Pack-a-Punched gun for this
    //weapon, and an aliased weapon inherited the donor's is_in_box -- which, if the donor was a
    //wall-buy-only gun, made the box refuse this weapon forever and fall through to its
    //unvalidated keys[0] pick. Only the display/cost fields the box reads are copied.
    donorStruct = level.zombie_weapons[donor];
    struct = SpawnStruct();

    struct.weapon = weapon;
    struct.upgrade = undefined; //No upgrade mapping, so Pack-a-Punch declines instead of mis-giving
    struct.weapon_classname = donorStruct.weapon_classname;
    struct.hint = donorStruct.hint;
    struct.cost = donorStruct.cost;
    struct.ammo_cost = donorStruct.ammo_cost;
    struct.vox = donorStruct.vox;
    struct.vox_response = donorStruct.vox_response;
    struct.is_wonder_weapon = donorStruct.is_wonder_weapon;
    struct.force_attachments = [];
    struct.is_in_box = 1; //It's in the box because the menu put it there

    //An upgraded weapon normally finds its shared-ammo partner by being redirected to its BASE
    //entry, and that redirect only happens while it has no entry of its own. Aliasing gives it one,
    //so the partner has to be carried across -- otherwise a wall buy stops recognising the
    //Pack-a-Punched gun in your hands, charges full price and hands back the base wall version.
    if(IsDefined(level.zombie_weapons_upgraded) && IsDefined(level.zombie_weapons_upgraded[weapon]))
    {
        base = level.zombie_weapons_upgraded[weapon];

        if(IsDefined(base) && IsDefined(level.zombie_weapons[base]))
            struct.shared_ammo_weapon = level.zombie_weapons[base].shared_ammo_weapon;
    }

    level.zombie_weapons[weapon] = struct;
    level.custom_boxAliases[level.custom_boxAliases.size] = weapon;
}

//True for entries the MENU fabricated, not ones the map registered. Checked against the snapshot
//taken at level init rather than "is it aliased", because the Normal/Upgraded lists alias their
//own weapons too when you enable them -- keying off the alias list made every weapon vanish from
//those lists the moment Enable All ran. A weapon the map shipped is always allowed to be listed.
IsMenuBoxAlias(weapon)
{
    if(!IsDefined(weapon) || !IsDefined(level.custom_boxAliases))
        return false;

    if(!isInArray(level.custom_boxAliases, weapon))
        return false;

    //Aliased, but the map registered it -- it belongs in the Normal/Upgraded lists
    if(IsDefined(level.stock_boxWeapons) && isInArray(level.stock_boxWeapons, weapon))
        return false;

    //Upgraded weapons live in their own array and are aliased on enable; still map content
    if(IsDefined(level.zombie_weapons_upgraded) && IsDefined(level.zombie_weapons_upgraded[weapon]))
        return false;

    return true;
}

RemoveBoxWeaponAlias(weapon)
{
    if(!IsDefined(weapon) || !IsDefined(level.custom_boxAliases) || !isInArray(level.custom_boxAliases, weapon))
        return;

    level.zombie_weapons[weapon] = undefined;
    level.custom_boxAliases = ArrayRemove(level.custom_boxAliases, weapon);
}

//These used to write is_in_box straight onto the game's own weapon structs. That flag isn't private to
//the mystery box -- stock weapon code reads it too, and because an upgraded weapon aliases the base
//weapon's struct, setting it hit both. Weapons that were never meant to be box weapons started being
//treated as box weapons, which is the sort of thing that gets a gun reclaimed out of your hands.
//The box selection now works purely off the menu's own list and never edits the game's weapon data.
ForceWeaponInBox(weapon)
{
}

UnforceWeaponInBox(weapon)
{
}

//Gate for weapons discovered by enumerating the map's manifest. The manifest also contains ability
//and deployable pseudo-weapons -- beast lightning, the controllable spider, the hunter turret, the
//Shadows plunger -- which are not guns a player holds. Handing one of those to the box's stock
//display-and-give path is what crashed the game before, so anything discovered automatically has
//to clear this before it can be listed.
//The four Origins staffs and their upgraded forms. They belong in Extra Weapons, not in the Normal
//and Upgraded lists: the map registers them like ordinary weapons, so they were showing up in both
//places with a separate checkbox each. staff_revive is excluded -- it is the perk-style companion
//weapon that comes with an upgraded staff, not something the box should ever hand over.
IsStaffWeapon(weapon)
{
    if(!IsDefined(weapon) || !IsDefined(weapon.name))
        return false;

    if(weapon.name == "staff_revive")
        return false;

    return IsSubStr(weapon.name, "staff_");
}

//Never a box prize, no matter which list found it. Kept in one place so the Extra Weapons list, the
//Startup Preset and the Gun Game chain all agree, and matched on the weapon's INTERNAL name.
GetBlockedBoxEquipment()
{
    //ONE LINE, deliberately. Every other Array() in this project is written this way, and the
    //bundled compiler has form for mishandling anything more adventurous -- a multi-line call with
    //comments inside it is what emptied the whole mystery box list.
    //
    //Contents: Widow's Wine's own grenade, which the perk hands back by itself so a box roll on it
    //is a wasted roll; then the NX ShadowClaw in every form it ships in.
    return Array("sticky_grenade_widows_wine", "special_crossbow", "special_crossbow_dw", "special_crossbow_dw_upgraded", "special_crossbowlh", "special_crossbowlh_upgraded", "special_crossbow_for_diamond");
}


//The UPGRADED staffs cannot come out of the box, and the reason is not something the menu can reach.
//Stock hands a staff over through the quest's own pickup, and that does considerably more than give
//the weapon: it threads watch_staff_ammo_reload so Max Ammo keeps topping the staff up, records the
//prop's owner, and calls zm_tomb_craftables::set_player_staff so the map knows which staff the player
//is carrying. A box roll does none of it. On top of that the upgraded staff weapons are brought into
//being by the upgrade quest itself, which is why selecting one in the menu handed over nothing at all
//rather than handing over something half-working.
//
//The normal staffs stay available -- those do come out of the box, and are listed under Extra Weapons.
//
//staff_revive goes with the upgraded ones: it is the companion weapon that arrives attached to an
//upgraded staff, never a prize in its own right.
//
//Matched on the name pattern rather than a list of four, so a build that names them differently is
//still covered.
IsBlockedStaffWeapon(weapon)
{
    if(!IsDefined(weapon) || !IsDefined(weapon.name))
        return false;

    if(weapon.name == "staff_revive")
        return true;

    return (IsSubStr(weapon.name, "staff_") && IsSubStr(weapon.name, "upgraded"));
}
IsHoldableBoxWeapon(weapon)
{
    if(!IsDefined(weapon) || !IsDefined(weapon.name))
        return false;

    if(isInArray(GetBlockedBoxEquipment(), weapon.name))
        return false;

    if(IsBlockedStaffWeapon(weapon))
        return false;

    //Named pseudo-weapons that are known to break the box. "idgun" is the Shadows Of Evil damage
    //template, not the Apothicon Servant a player carries -- those are idgun_0 through idgun_3.
    blocked = Array("zombie_beast_lightning_dwl", "controllable_spider", "hunter_rocket_turret_player", "knife_plunger", "zombie_bgb_grab", "zombie_bgb_use", "zombie_builder", "zombie_fists", "idgun");

    if(isInArray(blocked, weapon.name))
        return false;

    //Pattern match for the same families on maps that name them differently
    if(IsSubStr(weapon.name, "turret") || IsSubStr(weapon.name, "spider") || IsSubStr(weapon.name, "beast_") || IsSubStr(weapon.name, "_dwl") || IsSubStr(weapon.name, "_dwr") || IsSubStr(weapon.name, "altbody") || IsSubStr(weapon.name, "_ability") || IsSubStr(weapon.name, "deployable"))
        return false;

    //Class checks, not just names. These are the branches the box's own give path takes -- a shield,
    //ballistic knife, mine, equipment or melee weapon goes somewhere the box's display-and-give
    //code isn't built for, whatever it happens to be called. Equipment still reaches the menu
    //through the explicit lethal/tactical pass below, so nothing user facing is lost here.
    if(Is_True(weapon.isriotshield) || Is_True(weapon.isballisticknife))
        return false;

    if(zm_utility::is_placeable_mine(weapon) || zm_equipment::is_equipment(weapon) || zm_utility::is_melee_weapon(weapon))
        return false;

    //A real weapon has a display name -- the pseudo-weapons above generally don't, and an entry
    //with no name would be an unlabelled row in the menu even if it somehow worked
    if(!IsDefined(weapon.displayname) || MakeLocalizedString(weapon.displayname) == "")
        return false;

    return true;
}

//True only when the weapon actually exists on the map that's running. GetWeapon on a name this map
//never loaded gives back the 'none' weapon, so this is what keeps the extra list honest.
IsWeaponAvailable(name)
{
    if(!IsDefined(name) || name == "")
        return false;

    weapon = GetWeapon(name);

    if(!IsDefined(weapon))
        return false;

    if(IsDefined(level.weaponnone) && weapon == level.weaponnone)
        return false;

    if(!IsDefined(weapon.name) || weapon.name == "none" || weapon.name == "")
        return false;

    return true;
}

//Every extra the box can be told to hand out on this map: the Death Machine, the starting pistol,
//all lethal and tactical equipment, and any wonder/special weapon the map has loaded.
GetExtraBoxWeapons()
{
    found = [];
    names = [];

    //Non-box weapons that exist on effectively every zombies map
    extraNames = Array("minigun", "ray_gun", "ray_gun_upgraded");

    //Map specials. Only the ones this map actually loaded will survive IsWeaponAvailable -- a name
    //that isn't loaded here resolves to the 'none' weapon and never shows, so listing a weapon from
    //another map costs nothing and can't crash. Restricted to weapons a player can actually hold:
    //ability/deployable pseudo-weapons (beast lightning, the controllable spider, the hunter
    //turret, the SoE plunger) went through the box's stock display-and-give path, which isn't
    //built for them -- that's a crash, not a weapon.
    specialNames = Array("tesla_gun", "tesla_gun_upgraded", "elemental_bow", "elemental_bow_storm", "elemental_bow_demongate", "elemental_bow_rune_prison", "elemental_bow_wolf_howl", "staff_fire", "staff_air", "staff_water", "staff_lightning", "staff_fire_upgraded", "staff_air_upgraded", "staff_water_upgraded", "staff_lightning_upgraded", "black_hole_bomb", "idgun_0", "idgun_1", "idgun_2", "idgun_3", "hero_mirg2000", "hero_mirg2000_upgraded", "hero_mirg2000_upgraded_2");

    //DLC-era guns. Some maps carry these loaded without putting them in the box; wherever that's
    //true they show up here, everywhere else they self-filter out. Melee weapons are deliberately
    //absent: they're awarded through zm_melee_weapon, not the box, and handing one to the box's
    //display-and-give path is the same weapon class that crashed with the Shadows plunger.
    dlcNames = Array("smg_ppsh", "smg_sten", "smg_mp40", "smg_m1927", "smg_nailgun", "ar_garand", "ar_famas", "ar_peacekeeper", "pistol_revolver38", "pistol_shotgun_dw", "shotgun_energy", "special_discgun");

    //Every dual-wield weapon that actually EXISTS in this game. Checked against the shipped weapon
    //names rather than guessed: these are the complete set. There is deliberately no dual-wield
    //Haymaker in here, because the game has no such asset -- only shotgun_fullauto and its upgraded
    //form exist, and GSC cannot invent a weapon. The Marshal below is the one dual-wield shotgun
    //that does exist, and the crossbow is the one with a real upgraded dual-wield form.
    //The crossbow pair that used to be here is gone -- that is the NX ShadowClaw, which is blocked
    //outright now, so listing it would only have been filtered back out anyway.
    dualWieldNames = Array("pistol_shotgun_dw", "pistol_burst_dw", "pistol_fullauto_dw", "pistol_standard_dw");

    allNames = ArrayCombine(ArrayCombine(ArrayCombine(extraNames, specialNames, 0, 0), dlcNames, 0, 0), dualWieldNames, 0, 0);

    //Deliberately NOT enumerating level.zombie_include_weapons. It looks like the map's manifest of
    //loaded weapons, but stock load_weapon_spec_from_table calls include_weapon(base),
    //include_weapon(upgrade) AND add_zombie_weapon for every row of a map's weapon table -- so every
    //key in it also has a level.zombie_weapons or level.zombie_weapons_upgraded entry, which the
    //Normal/Upgraded lists already show. The only stock weapon that is in the manifest and nowhere
    //else is the bare "idgun" template on Shadows Of Evil, which the game never gives to a player.
    //Enumerating it therefore adds nothing but crash surface. The named lists below are the feature.
    for(a = 0; a < allNames.size; a++)
    {
        if(!IsWeaponAvailable(allNames[a]))
            continue;

        weapon = GetWeapon(allNames[a]);

        //Same gate the pool uses at pick time -- no candidate reaches the box unvetted
        if(!IsDefined(weapon) || !IsBoxWeaponCandidate(weapon) || !IsHoldableBoxWeapon(weapon))
            continue;

        if(isInArray(found, weapon) || isInArray(names, BoxWeaponName(weapon)))
            continue;

        //Guns the map.s box already carries live in the Normal/Upgraded lists -- repeating them
        //here would just be clutter. Menu-made aliases dont count as "already in the box", or a
        //weapon would vanish from this list the moment it was enabled.
        //
        //Staffs are the exception. The map registers them as ordinary weapons, so this skip is what
        //used to keep them OUT of extras and leave them showing in Normal instead.
        if(!IsStaffWeapon(weapon) && IsDefined(level.zombie_weapons[weapon]) && (!IsDefined(level.custom_boxAliases) || !isInArray(level.custom_boxAliases, weapon)))
            continue;

        names[names.size] = BoxWeaponName(weapon);
        found[found.size] = weapon;
    }

    //Equipment the map registered(monkeys, semtex, spring pads and so on)
    equipment = ArrayCombine(level.zombie_lethal_grenade_list, level.zombie_tactical_grenade_list, 0, 1);

    if(IsDefined(equipment) && equipment.size)
    {
        for(a = 0; a < equipment.size; a++)
        {
            if(!IsDefined(equipment[a]) || isInArray(found, equipment[a]) || isInArray(names, BoxWeaponName(equipment[a])))
                continue;

            //Widow's Wine's grenade belongs to the perk, not the box -- the perk hands it back by
            //itself, so a box roll spent on it is a wasted roll
            if(IsDefined(equipment[a].name) && isInArray(GetBlockedBoxEquipment(), equipment[a].name))
                continue;

            names[names.size] = BoxWeaponName(equipment[a]);
            found[found.size] = equipment[a];
        }
    }

    return found;
}

IsAllExtraWeaponsInBox()
{
    extras = GetExtraBoxWeapons();

    if(!IsDefined(extras) || !extras.size)
        return false;

    for(a = 0; a < extras.size; a++)
    {
        if(!IsWeaponInBox(extras[a]))
            return false;
    }

    return true;
}

EnableAllExtraWeaponsInBox()
{
    extras = GetExtraBoxWeapons();

    if(!IsDefined(extras) || !extras.size)
        return;

    enable = !IsAllExtraWeaponsInBox();

    for(a = 0; a < extras.size; a++)
    {
        if(enable != IsWeaponInBox(extras[a]))
            self SetBoxWeaponState(extras[a]);
    }
}

SetBoxWeaponState(weapon)
{
    if(!IsDefined(level.custom_boxWeapons) || !IsDefined(weapon))
        return;

    if(isInArray(level.custom_boxWeapons, weapon))
    {
        level.custom_boxWeapons = ArrayRemove(level.custom_boxWeapons, weapon);
        RemoveBoxWeaponAlias(weapon);
    }
    else
    {
        AddBoxWeaponAlias(weapon);
        level.custom_boxWeapons[level.custom_boxWeapons.size] = weapon;
    }

    level.CustomRandomWeaponWeights = ::CustomBoxWeight;
}

IsAllWeaponsInBox(upgraded = false)
{
    weaps = upgraded ? GetArrayKeys(level.zombie_weapons_upgraded) : GetArrayKeys(level.zombie_weapons);

    if(!IsDefined(weaps) || !weaps.size)
        return false;

    for(a = 0; a < weaps.size; a++)
    {
        //Excluded here too, or the Enable All checkbox counts weapons the page never offered and can
        //therefore never read as fully enabled.
        if(!IsBoxWeaponCandidate(weaps[a]) || !IsHoldableBoxWeapon(weaps[a]) || IsStaffWeapon(weaps[a]) || IsMenuBoxAlias(weaps[a]))
            continue;

        if(!upgraded && IsSubStr(weaps[a].name, "upgraded"))
            continue;

        if(!IsWeaponInBox(weaps[a]))
            return false;
    }

    if(!upgraded)
    {
        equipment = ArrayCombine(level.zombie_lethal_grenade_list, level.zombie_tactical_grenade_list, 0, 1);
        equipmentCombined = GetArrayKeys(equipment);

        if(!IsWeaponInBox(GetWeapon("minigun")))
            return false;

        if(IsDefined(equipmentCombined) && equipmentCombined.size)
        {
            for(a = 0; a < weaps.size; a++)
            {
                if(isInArray(equipment, weaps[a]) && !IsWeaponInBox(weaps[a]))
                    return false;
            }
        }
    }

    return true;
}

EnableAllWeaponsInBox(upgraded = false)
{
    weaps = upgraded ? GetArrayKeys(level.zombie_weapons_upgraded) : GetArrayKeys(level.zombie_weapons);

    if(!IsDefined(weaps) || !weaps.size)
        return;

    if(IsAllWeaponsInBox(upgraded))
    {
        extras = Array(GetWeapon("minigun"));

        for(a = 0; a < extras.size; a++)
        {
            if(IsDefined(extras[a]) && isInArray(level.custom_boxWeapons, extras[a]))
            {
                level.custom_boxWeapons = ArrayRemove(level.custom_boxWeapons, extras[a]);
                UnforceWeaponInBox(extras[a]);
            }
        }

        for(a = 0; a < weaps.size; a++)
        {
            if(isInArray(level.custom_boxWeapons, weaps[a]))
            {
                level.custom_boxWeapons = ArrayRemove(level.custom_boxWeapons, weaps[a]);

                UnforceWeaponInBox(weaps[a]);
                RemoveBoxWeaponAlias(weaps[a]);
            }
        }
    }
    else
    {
        for(a = 0; a < weaps.size; a++)
        {
            //Same exclusions the page itself uses. Without them Enable All put the staffs into the
            //box even though the page they belong to does not list them -- a third way in, after the
            //two passes above.
            if(!IsBoxWeaponCandidate(weaps[a]) || !IsHoldableBoxWeapon(weaps[a]) || IsStaffWeapon(weaps[a]) || IsMenuBoxAlias(weaps[a]) || IsWeaponInBox(weaps[a]))
                continue;

            if(!upgraded && IsSubStr(weaps[a].name, "upgraded"))
                continue;

            AddBoxWeaponAlias(weaps[a]);
            ForceWeaponInBox(weaps[a]);

            level.custom_boxWeapons[level.custom_boxWeapons.size] = weaps[a];
        }

        if(!upgraded)
        {
            equipment = ArrayCombine(level.zombie_lethal_grenade_list, level.zombie_tactical_grenade_list, 0, 1);
            keys = GetArrayKeys(equipment);
            extras = Array(GetWeapon("minigun"));

            for(a = 0; a < extras.size; a++)
            {
                if(IsDefined(extras[a]) && !IsWeaponInBox(extras[a]))
                {
                    //Needs the alias like every other entry -- without a weapon record the box
                    //filters it back out at pick time, so the checkbox claimed it was enabled and
                    //the box could never actually roll it
                    AddBoxWeaponAlias(extras[a]);
                    ForceWeaponInBox(extras[a]);

                    if(IsDefined(level.zombie_weapons[extras[a]]))
                        level.custom_boxWeapons[level.custom_boxWeapons.size] = extras[a];
                }
            }

            if(IsDefined(keys) && keys.size)
            {
                for(a = 0; a < weaps.size; a++)
                {
                    if(isInArray(equipment, weaps[a]) && !IsWeaponInBox(weaps[a]))
                        level.custom_boxWeapons[level.custom_boxWeapons.size] = weaps[a];
                }
            }
        }
    }

    level.CustomRandomWeaponWeights = ::CustomBoxWeight;
}

IsWeaponInBox(weapon)
{
    if(!IsDefined(level.custom_boxWeapons))
        return false;
    
    return isInArray(level.custom_boxWeapons, weapon);
}

CustomBoxWeight(keys)
{
    valid = [];

    if(IsDefined(level.custom_boxWeapons) && level.custom_boxWeapons.size)
    {
        for(a = 0; a < level.custom_boxWeapons.size; a++)
        {
            weapon = level.custom_boxWeapons[a];

            //This has to be a real gate, not a formality. When nothing in the list passes the
            //game's own can-receive check, stock treasure_chest_chooseweightedrandomweapon falls
            //back to keys[0] and hands it straight to the buildkit model spawn WITHOUT validating
            //it -- so whatever sits at the front of this list can reach the crash path. Checking
            //only for a zombie_weapons entry was worthless, since enabling a weapon is what creates
            //that entry. Every weapon now clears the same holdability gate the menu lists by.
            if(!IsDefined(weapon) || !IsDefined(weapon.name))
                continue;

            if(!IsBoxWeaponCandidate(weapon) || !IsHoldableBoxWeapon(weapon))
                continue;

            if(IsDefined(level.zombie_weapons[weapon]) && IsWeaponAvailable(weapon.name))
                valid[valid.size] = weapon;
        }
    }

    //Handing the box an empty list leaves it with nothing to give out, so fall back to the stock list
    if(!valid.size)
        return keys;

    return array::randomize(valid);
}

//Rotate -- moves the box to another one of the map's box locations. random picks any of them, otherwise it steps
//to the next one in order.
//The random branch below has no caller now that the Rotate To Random Location row is gone. Kept
//rather than stripped, because putting the row back is one line and rewriting the branch is not --
//but it is unreachable as it stands, so do not read it as a live code path.
RotateMysteryBox(random)
{
    if(!IsDefined(level.chests) || level.chests.size < 2)
        return self iPrintlnBold("^1ERROR: ^7This Map Only Has One Mystery Box Location");

    if(AllBoxesActive())
        return self iPrintlnBold("^1ERROR: ^7You Can't Move The Box While All Mystery Boxes Are Active");

    if(Is_True(level.RotatingBox))
        return;
    level.RotatingBox = true;

    self endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    current = level.chest_index;
    next = current;

    if(Is_True(random))
    {
        for(a = 0; a < 20; a++)
        {
            next = RandomInt(level.chests.size);

            if(next != current && IsDefined(level.chests[next]))
                break;
        }
    }
    else
    {
        for(a = 1; a <= level.chests.size; a++)
        {
            next = ((current + a) % level.chests.size);

            if(IsDefined(level.chests[next]) && next != current)
                break;
        }
    }

    if(next == current || !IsDefined(level.chests[next]))
    {
        level.RotatingBox = undefined;
        return self iPrintlnBold("^1ERROR: ^7Couldn't Find Another Box Location");
    }

    if(IsDefined(level.chests[current]) && !Is_True(level.chests[current].hidden))
        level.chests[current] thread zm_magicbox::hide_chest();

    wait 1;

    level.chest_index = next;
    level.chest_accessed = 0;

    if(IsDefined(level.chest_moves))
        level.chest_moves++;

    if(IsDefined(level.chests[level.chest_index]))
    {
        if(Is_True(level.chests[level.chest_index].hidden))
            level.chests[level.chest_index] thread zm_magicbox::show_chest();

        wait 1;

        if(IsDefined(level.chests[level.chest_index]))
            level.chests[level.chest_index].was_temp = undefined;
    }

    level.RotatingBox = undefined;

    self RefreshMenu(menu, curs, true);
    self iPrintlnBold("Mystery Box Moved To Location ^2" + (level.chest_index + 1) + " ^7Of ^2" + level.chests.size);
}

//Toggles now -- checking it opens everything, unchecking it puts it all back
OpenAllDoors()
{
    if(Is_True(level.DoorToggleRunning))
        return;
    level.DoorToggleRunning = true;

    self endon("disconnect");

    if(IsAllDoorsOpen())
        self CloseAllDoors();
    else
        self OpenAllDoorsAndDebris();

    level.DoorToggleRunning = undefined;
}

//BO3 has no 'close door' of its own, so this rebuilds the closed state by hand: the flags the door set are cleared, the
//trigger is switched back on and any door geometry is put back where it started with its pathing blocked again.
//It handles the stock maps, but a custom map that opens its doors in an unusual way may not come all the way back.
CloseAllDoors()
{
    self endon("disconnect");

    curs = self getCursor();
    menu = self getCurrent();

    SetDvar("zombie_unlock_all", 0);

    level.local_doors_stay_open = 0;
    level.power_local_doors_globally = 0;

    types = Array("zombie_door", "zombie_airlock_buy", "zombie_debris");

    for(a = 0; a < types.size; a++)
    {
        doors = GetEntArray(types[a], "targetname");

        if(!IsDefined(doors) || !doors.size)
            continue;

        for(b = 0; b < doors.size; b++)
        {
            door = doors[b];

            if(!IsDefined(door))
                continue;

            if(IsDefined(door.script_flag))
            {
                tokens = StrTok(door.script_flag, ",");

                for(c = 0; c < tokens.size; c++)
                {
                    if(level flag::get(tokens[c]))
                        level flag::clear(tokens[c]);
                }
            }

            door.has_been_opened = undefined;
            door.power_on = undefined;

            //Put the door pieces back and block the path through them again
            if(IsDefined(door.target))
            {
                parts = GetEntArray(door.target, "targetname");

                if(IsDefined(parts) && parts.size)
                {
                    for(c = 0; c < parts.size; c++)
                    {
                        if(!IsDefined(parts[c]))
                            continue;

                        if(IsDefined(parts[c].savedOrigin) && parts[c].origin != parts[c].savedOrigin)
                            parts[c] MoveTo(parts[c].savedOrigin, 0.4);

                        if(IsDefined(parts[c].savedAngles) && parts[c].angles != parts[c].savedAngles)
                            parts[c] RotateTo(parts[c].savedAngles, 0.4);

                        if(IsDefined(parts[c].classname) && parts[c].classname == "script_brushmodel")
                            parts[c] DisconnectPaths();
                    }
                }
            }

            door TriggerEnable(1);
        }

        wait 0.05;
    }

    level notify("close_sesame");

    wait 0.5;
    self RefreshMenu(menu, curs, true);
    self iPrintlnBold("Doors & Debris ^1Closed");
}

OpenAllDoorsAndDebris()
{
    self endon("disconnect");

    curs = self getCursor();
    menu = self getCurrent();

    SetDvar("zombie_unlock_all", 1);
    types = Array("zombie_door", "zombie_airlock_buy", "zombie_debris");

    for(i = 0; i < 2; i++) //Runs twice to ensure all doors open
    {
        for(a = 0; a < types.size; a++)
        {
            doors = GetEntArray(types[a], "targetname");

            if(!IsDefined(doors))
                continue;

            for(b = 0; b < doors.size; b++)
            {
                if(!IsDefined(doors[b]) || types[a] == "zombie_door" && doors[b] IsDoorOpen(types[a]))
                    continue;
                
                if(types[a] == "zombie_debris")
                {
                    doors[b] notify("trigger", self, 1);
                }
                else
                {
                    doors[b] notify("trigger");

                    if(types[a] == "zombie_door")
                    {
                        if(doors[b].script_noteworthy == "electric_door" || doors[b].script_noteworthy == "electric_buyable_door" || doors[b].script_noteworthy == "local_electric_door")
                        {
                            if(doors[b].script_noteworthy == "local_electric_door")
                                doors[b] notify("local_power_on");
                            else
                                doors[b] notify("power_on");
                            
                            doors[b].power_on = true;
                        }
                    }
                }

                wait 0.05;
            }
        }

        if(IsAllDoorsOpen())
            break;

        wait 1;
    }

    level.local_doors_stay_open = 1;
    level.power_local_doors_globally = 1;
    wait 0.5;

    level notify("open_sesame");
    self RefreshMenu(menu, curs, true);

    wait 1;
    SetDvar("zombie_unlock_all", 0);
}

//Trap cooldowns
//The cooldown is _trap_in_use plus _trap_cooldown_time (_zm_traps.gsc:332, :370, :378). It is NOT
//script_flag_wait -- that is a one-time gate before the trap ever becomes usable, and it was already
//set long before any of this runs. The old version also notified "trap_cooldown_over" and cleared a
//.trap_active field; neither name exists anywhere in the game, so both were doing nothing at all.
ResetZombieTrapCooldowns()
{
    if(!IsDefined(level.menu_traps) || !level.menu_traps.size)
        return self iPrintlnBold("^1ERROR: ^7No Traps On This Map");

    count = 0;

    for(a = 0; a < level.menu_traps.size; a++)
    {
        trap = level.menu_traps[a];

        if(!IsDefined(trap) || !Is_True(trap._trap_in_use))
            continue;

        //The game's own way of cutting a running trap and its cooldown short, from trap_disable
        //(_zm_traps.gsc:1098-1103)
        trap._trap_cooldown_time = 0.05;
        trap notify("trap_deactivate");
        trap notify("trap_done");

        count++;
    }

    self iPrintlnBold("Reset ^2" + count + " ^7Trap Cooldown(s)");
}

NoTrapCooldown()
{
    level.NoTrapCooldown = BoolVar(level.NoTrapCooldown);

    if(!Is_True(level.NoTrapCooldown))
        return level notify("EndNoTrapCooldown");

    level endon("EndNoTrapCooldown");
    level endon("game_ended");

    //Re-applied on a poll rather than written once, because every trap rewrites its own cooldown to
    //60 seconds as the FIRST thing it does when it fires (_zm_traps.gsc:532, :557). A single write
    //would be overwritten by the next activation. The poll wins the race comfortably: the trap
    //writes 60 when it starts, and only reads the value back when it finishes ~40 seconds later.
    while(Is_True(level.NoTrapCooldown))
    {
        if(IsDefined(level.menu_traps) && level.menu_traps.size)
        {
            for(a = 0; a < level.menu_traps.size; a++)
            {
                if(IsDefined(level.menu_traps[a]))
                    level.menu_traps[a]._trap_cooldown_time = 0.05;
            }
        }

        wait 0.5;
    }
}

IsAllDoorsOpen()
{
    if(Is_True(level.MoonDoors))
        return true;
    
    types = Array("zombie_door", "zombie_airlock_buy", "zombie_debris");

    for(a = 0; a < types.size; a++)
    {
        doors = GetEntArray(types[a], "targetname");

        if(IsDefined(doors) && doors.size)
        {
            for(b = 0; b < doors.size; b++)
            {
                if(IsDefined(doors[b]))
                {
                    if(!doors[b] IsDoorOpen(types[a]))
                        return false;
                }
            }
        }
    }
    
    return true;
}

IsDoorOpen(type)
{
    if(type == "zombie_door")
    {
        if(!Is_True(self.has_been_opened))
            return false;
    }
    else
    {
        if(IsDefined(self.script_flag))
        {
            tokens = StrTok(self.script_flag, ",");

            for(a = 0; a < tokens.size; a++)
            {
                if(!level flag::get(tokens[a]))
                    return false;
            }
        }
    }

    return true;
}

SetZombieBarrierState(state)
{
    switch(state)
    {
        case "Repair All":
            windows = struct::get_array("exterior_goal", "targetname");

            for(a = 0; a < windows.size; a++)
            {
                if(zm_utility::all_chunks_intact(windows[a], windows[a].barrier_chunks))
                    continue;

                while(!zm_utility::all_chunks_intact(windows[a], windows[a].barrier_chunks))
                {
                    chunk = zm_utility::get_random_destroyed_chunk(windows[a], windows[a].barrier_chunks);

                    if(!IsDefined(chunk))
                        break;

                    windows[a] thread zm_blockers::replace_chunk(windows[a], chunk, undefined, zm_powerups::is_carpenter_boards_upgraded(), 1);

                    if(IsDefined(windows[a].clip))
                    {
                        windows[a].clip TriggerEnable(1);
                        windows[a].clip DisconnectPaths();
                    }
                    else
                    {
                        zm_blockers::blocker_disconnect_paths(windows[a].neg_start, windows[a].neg_end);
                    }
                }
            }
            break;
        
        case "Break All":
            zm_blockers::open_all_zbarriers();
            break;
        
        default:
            break;
    }
}

SpawnBot()
{
    bot = AddTestClient();

    if(!IsDefined(bot))
        return self iPrintlnBold("^1ERROR: ^7Couldn't Spawn Bot");

    bot.pers["isBot"] = 1;
    wait 0.5;
    
    if(bot.sessionstate == "spectator")
        ServerRespawnPlayer(bot);
}

//Craftables
//
//The game only lets a player carry one piece per inventory slot, and pieces from different craftables share those slots.
//The old version grabbed every piece of every craftable in one tight loop, so each pickup knocked the previous one back
//out of the player's hands(the game calls player_drop_piece when a slot is taken). The result was a player who looked
//like they'd collected everything but was actually holding almost nothing, and a quest that couldn't be finished --
//no crafting the staffs, no putting them in the robot heads.
//
//It now works the way a player does: take one craftable's pieces one at a time, build that craftable, and only then
//move on to the next one. Building goes through the craftable's own build trigger, so the game runs its normal crafting
//path and every bit of state it depends on afterwards is set properly.

CollectAllCraftables()
{
    if(Is_True(level.CollectingCraftables))
        return self iPrintlnBold("^1ERROR: ^7Already Collecting Craftables");
    level.CollectingCraftables = true;

    self endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    keys = GetArrayKeys(level.zombie_include_craftables);
    built = 0;

    foreach(key in keys)
    {
        if(!IsDefined(key) || key == "open_table" || IsSubStr(key, "ritual_") || IsSubStr(key, "wafflesniper"))
            continue;

        if(IsCraftableBuilt(key))
            continue;

        //One craftable start to finish before starting the next, so the slots are free again each time
        self CollectCraftableParts(key, true, false);

        if(IsCraftableBuilt(key))
            built++;
    }

    level.CollectingCraftables = undefined;

    self RefreshMenu(menu, curs, true);
    self iPrintlnBold("Craftables: ^2" + built + " ^7Built");
}

//Works from the craftable's own a_piecespawns rather than from a_piecestubs and each stub's
//pieceSpawn field, and that change is the reason the gems were never picked up.
//
//A piecestub is the DEFINITION of a piece. Its piecespawn field is written in generate_piece and holds
//whichever spawn was created last, so it is not a reliable handle on the instance belonging to this
//craftable -- and where it is not set at all, the old loop's IsDefined(part.pieceSpawn) guard skipped
//the piece silently. That is exactly what happened to the Origins gems: no pickup icon, no take, gem
//still sitting on its plinth in the Crazy Place.
//
//craftablespawn.a_piecespawns is the per-craftable list of actual spawns, and it is what stock's own
//player_craft iterates when it marks pieces crafted. Using the same list here means the pieces this
//collects are precisely the pieces the craft will consume.
CollectCraftableParts(craftable, autoBuild = true, refresh = true)
{
    self endon("disconnect");

    if(!IsDefined(craftable) || !IsDefined(level.zombie_include_craftables) || !IsDefined(level.zombie_include_craftables[craftable]))
        return;

    menu = self getCurrent();
    curs = self getCursor();

    pieces = GetCraftablePieceSpawns(craftable);

    if(IsDefined(pieces) && pieces.size)
    {
        for(a = 0; a < pieces.size; a++)
        {
            piece = pieces[a];

            if(!IsDefined(piece) || IsPieceSpawnCollected(piece))
                continue;

            //A piece with no world model has not spawned in yet, and there is nothing to take. The
            //gems are the case that matters -- they only spawn once the Crazy Place allows it.
            //piece_spawn_in returns immediately for a piece with no spawn points, so it is safe here.
            if(!IsDefined(piece.model) && IsDefined(piece.piecestub))
            {
                piece zm_craftables::piece_spawn_in(piece.piecestub);
                util::wait_network_frame();
            }

            self zm_craftables::player_take_piece(piece);

            //A frame between pickups. Without it the game has not finished putting the previous piece
            //in the player's hands before the next one tries to claim its slot.
            util::wait_network_frame();
            wait 0.05;
        }
    }

    if(Is_True(autoBuild))
        self BuildCraftable(craftable);

    if(Is_True(refresh))
    {
        wait 0.05;
        self RefreshMenu(menu, curs, true);
    }
}

//The craftable's live piece spawns, taken from the registered unitrigger entry. Falls back to the stub
//list only when there is no craftablespawn to read, which is the old behaviour and better than nothing.
GetCraftablePieceSpawns(craftable)
{
    found = [];

    if(IsDefined(level.a_uts_craftables))
    {
        for(a = 0; a < level.a_uts_craftables.size; a++)
        {
            uts = level.a_uts_craftables[a];

            if(!IsDefined(uts) || !IsDefined(uts.craftablestub) || !IsDefined(uts.craftablestub.name))
                continue;

            if(uts.craftablestub.name != craftable)
                continue;

            if(IsDefined(uts.craftablespawn) && IsDefined(uts.craftablespawn.a_piecespawns))
                return uts.craftablespawn.a_piecespawns;
        }
    }

    if(!IsDefined(level.zombie_include_craftables[craftable].a_piecestubs))
        return found;

    foreach(stub in level.zombie_include_craftables[craftable].a_piecestubs)
    {
        if(IsDefined(stub) && IsDefined(stub.pieceSpawn))
            found[found.size] = stub.pieceSpawn;
    }

    return found;
}

//Same three questions as IsPartCollected, asked of a spawn directly: crafted, in the shared inventory,
//or sitting in a player's own slot. Model presence is deliberately NOT one of them -- a piece that has
//not spawned yet has no model either, and treating that as collected is what hid the gems.
IsPieceSpawnCollected(piece)
{
    if(!IsDefined(piece))
        return true;

    if(Is_True(piece.crafted) || Is_True(piece.in_shared_inventory))
        return true;

    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsDefined(player.current_craftable_pieces))
            continue;

        keys = GetArrayKeys(player.current_craftable_pieces);

        for(a = 0; a < keys.size; a++)
        {
            if(IsDefined(player.current_craftable_pieces[keys[a]]) && player.current_craftable_pieces[keys[a]] == piece)
                return true;
        }
    }

    return false;
}

CollectCraftablePart(part)
{
    self endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    if(IsDefined(part) && IsDefined(part.pieceSpawn))
        self zm_craftables::player_take_piece(part.pieceSpawn);

    wait 0.05;
    self RefreshMenu(menu, curs, true);
}

//Runs the craftable's own build trigger rather than setting flags behind the game's back, so the craftable ends up in
//exactly the state it would be in if the player had walked up to the table and held use
BuildCraftable(craftable)
{
    self endon("disconnect");

    if(!IsDefined(craftable) || !IsDefined(level.a_uts_craftables) || !level.a_uts_craftables.size)
        return false;

    for(a = 0; a < level.a_uts_craftables.size; a++)
    {
        stub = level.a_uts_craftables[a];

        if(!IsDefined(stub) || !IsDefined(stub.craftableStub) || !IsDefined(stub.craftableStub.name))
            continue;

        if(stub.craftableStub.name != craftable)
            continue;

        //Each press applies one piece, so it's pressed once per piece plus a couple of spares
        pieces = (IsDefined(level.zombie_include_craftables[craftable].a_piecestubs)) ? level.zombie_include_craftables[craftable].a_piecestubs.size : 3;

        for(b = 0; b < (pieces + 2); b++)
        {
            stub notify("trigger", self);

            util::wait_network_frame();
            wait 0.1;

            if(IsCraftableBuilt(craftable))
                return true;
        }
    }

    return IsCraftableBuilt(craftable);
}

//A craftable is genuinely finished when the game has marked every one of its pieces as crafted
IsCraftableBuilt(craftable)
{
    if(!IsDefined(craftable) || !IsDefined(level.zombie_include_craftables) || !IsDefined(level.zombie_include_craftables[craftable]))
        return false;

    parts = level.zombie_include_craftables[craftable].a_piecestubs;

    if(!IsDefined(parts) || !parts.size)
        return false;

    foreach(part in parts)
    {
        if(!IsDefined(part) || !IsDefined(part.pieceSpawn))
            continue;

        if(!Is_True(part.pieceSpawn.crafted))
            return false;
    }

    return true;
}

//"Built" has two possible answers here and they disagree, which matters. IsCraftableBuilt reads the
//per-PIECE crafted flags, which is what gets set when a craftable is assembled piece by piece at the
//bench. complete_craftable below does not touch those -- player_finish_craftable sets the craftable's
//own crafted flag and writes level.craftables_crafted[name] instead.
//
//So level.craftables_crafted is the record to trust: it is stock's own answer to "is this finished"
//and it is set on both paths. Without checking it first, a craftable built through Build All still
//reports as unbuilt, the row stays on the page, and the counter reads zero on a run that worked.
IsCraftableComplete(craftable)
{
    if(!IsDefined(craftable))
        return false;

    if(IsDefined(level.craftables_crafted) && Is_True(level.craftables_crafted[craftable]))
        return true;

    return IsCraftableBuilt(craftable);
}

IsAllCraftablesComplete()
{
    if(!IsDefined(level.zombie_include_craftables))
        return true;

    keys = GetArrayKeys(level.zombie_include_craftables);

    for(a = 0; a < keys.size; a++)
    {
        //No staff exclusion any more. It was there because a forced staff could not be picked up,
        //and the reason for that turned out to be the gem never being collected -- see the note in
        //IsPartCollected. With the gem collected the craftable completes properly.
        if(!IsDefined(keys[a]) || keys[a] == "open_table" || IsSubStr(keys[a], "ritual_") || IsSubStr(keys[a], "wafflesniper"))
            continue;

        if(!IsCraftableComplete(keys[a]))
            return false;
    }

    return true;
}


//This is complete_craftable minus one line, and that line is the whole problem.
//
//zm_craftables::complete_craftable finishes the craftable, runs onfullycrafted, and then calls
//unregister_unitrigger on it. For a dev checking quest state that is tidy. For a staff it is fatal:
//the staff gets placed on its stand and is visible, and the trigger you would use to take it has
//been deleted, so it can be looked at and never picked up. That is what was happening -- nothing to
//do with the gems.
//
//In the normal flow the trigger stays put after crafting. Origins' own validation callback,
//tomb_custom_craftable_validation, then reads level.craftables_crafted[name] and flips the prompt
//from "craft the staff" to "pick up the staff". Leaving the trigger alone is what lets that happen.
//
//So: finish it the same way stock does, run the same placement callback, and do not touch the
//trigger. player_finish_craftable is the function that sets the crafted flags and writes
//level.craftables_crafted, and onfullycrafted is stored on the stub as a pointer, so calling it
//needs no namespace at all.
//
//Credited to self rather than to getplayers()[0] the way complete_craftable does it -- the person who
//pressed the option is the better answer for whose quest progress this is.
FinishCraftableInPlace(craftable)
{
    if(!IsDefined(craftable) || !IsDefined(level.a_uts_craftables))
        return false;

    for(a = 0; a < level.a_uts_craftables.size; a++)
    {
        uts = level.a_uts_craftables[a];

        if(!IsDefined(uts) || !IsDefined(uts.craftablestub) || !IsDefined(uts.craftablestub.name))
            continue;

        if(uts.craftablestub.name != craftable)
            continue;

        //player_craft, NOT player_finish_craftable. That was the mistake behind every failed attempt at
        //this: player_finish_craftable only sets the crafted flags, whereas player_craft is the whole
        //craft the game itself runs when you hold the button at the bench. It marks each piece crafted
        //through craftable_set_piece_crafted, consumes the piece out of the player's slot, spawns the
        //craftable's model and attaches the pieces to their tags, and finishes with
        //player_finish_craftable at the end.
        //
        //It also takes the gem out of the player's inventory slot, which only works because the gem is
        //genuinely in there now -- see the spawn-then-take in CollectCraftableParts.
        if(IsDefined(uts.craftablespawn))
            self zm_craftables::player_craft(uts.craftablespawn);

        //The map's own placement step: the shield onto its rack, the staff onto its stand
        if(IsDefined(uts.craftablestub.onfullycrafted))
            uts [[uts.craftablestub.onfullycrafted]]();

        //Everything above finishes the craftable. This is what makes it PICKABLE, and its absence is
        //exactly why a built staff stood on its stand with no prompt.
        //
        //craftable_place_think is the trigger's own thread, and it looks like this:
        //
        //    while(!stub.crafted)
        //    {
        //        self waittill("trigger", player);
        //        ... player player_craft(...)
        //    }
        //    ... onfullycrafted, then the loop that hands the weapon over
        //
        //The loop condition is only ever re-tested after a waittill RETURNS. Crafting from out here
        //sets stub.crafted while that thread is parked mid-waittill, so it never re-tests, never
        //leaves the craft loop, and never reaches the pickup branch. The craftable is genuinely
        //built and the thread simply has not noticed.
        //
        //One notify is the whole fix: the waittill returns, the condition is now false, and the
        //thread falls straight through into the pickup path. Sent with the trigger's OWN
        //parent_player, because craftable_place_think discards a trigger from anybody else.
        //
        //This replaces an earlier attempt that cleared thread_running and notified kill_trigger to
        //restart the thread. That relied on the unitrigger system re-spawning it by proximity,
        //which is both fragile and unnecessary -- the thread does not need restarting, it needs
        //waking.

        //Not relying on anyone having stood near the bench. A craftable's trigger is created PER PLAYER
        //and only when that player comes close, so on a fresh match there is often no trigger to wake at
        //all -- which is exactly why this behaved differently at the bench than from across the map.
        //
        //The same idea as not having to be in the Crazy Place for the puzzle steps: build the state the
        //game would have built, rather than requiring someone to go and stand there.
        //
        //Both calls are Linked exports in zm_unitrigger, which is in main.gsc's include list.
        //check_and_build_trigger_from_unitrigger_stub creates the per-player trigger if it is missing
        //and is idempotent if it is not, and assess_and_apply_visibility is what actually starts the
        //trigger_thread that runs craftable_place_think. Between them they manufacture precisely the
        //state proximity would have produced.
        foreach(player in GetPlayers())
        {
            if(!IsDefined(player) || !IsPlayer(player) || player util::is_bot())
                continue;

            trig = zm_unitrigger::check_and_build_trigger_from_unitrigger_stub(uts, player);

            if(!IsDefined(trig))
                continue;

            zm_unitrigger::assess_and_apply_visibility(trig, uts, player, 1);

            //A frame for that thread to actually reach its waittill. Notify it any sooner and the
            //notify lands before anything is listening, leaving the loop parked exactly as before.
            util::wait_network_frame();
            wait 0.05;

            trig notify("trigger", player);
        }

        return true;
    }

    return false;
}

//Collecting the parts and pressing the bench trigger is not the same thing as the craftable being
//finished and put where it belongs, which is why a built shield never appeared on its rack.
//
//Each one is finished through FinishCraftableInPlace above, which runs the map's own placement
//callback and deliberately leaves the bench trigger registered -- see the note there for why removing
//it left the Origins staffs visible on their stands and impossible to pick up.

//Craftables that unlock OTHER craftables, moved to the front of the build order.
//
//Only the Origins gramophone so far, and it earns its place: building and placing it is what opens the
//staff chamber, and a staff cannot be built until that chamber is open no matter which pieces are in
//hand. It also gates the elemental gateways. Build a staff before it and the craft simply refuses,
//which looked for a long time like a broken pickup rather than a locked room.
//
//Matched on the name so it needs no map check -- a map without a gramophone just has nothing to move.
OrderCraftablesByDependency(keys)
{
    ordered = [];

    if(!IsDefined(keys))
        return ordered;

    for(a = 0; a < keys.size; a++)
    {
        if(IsDefined(keys[a]) && IsSubStr(keys[a], "gramophone"))
            ordered[ordered.size] = keys[a];
    }

    for(a = 0; a < keys.size; a++)
    {
        if(IsDefined(keys[a]) && !IsSubStr(keys[a], "gramophone"))
            ordered[ordered.size] = keys[a];
    }

    return ordered;
}

BuildAllCraftables()
{
    if(Is_True(level.CollectingCraftables))
        return self iPrintlnBold("^1ERROR: ^7Already Working On Craftables");
    level.CollectingCraftables = true;

    self endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    if(!IsDefined(level.zombie_include_craftables) || !IsDefined(level.a_uts_craftables))
    {
        level.CollectingCraftables = undefined;
        return self iPrintlnBold("^1ERROR: ^7This Map Has No Craftables");
    }

    //Ordered rather than just iterated, and on Origins that is the difference between this working
    //and not. The gramophone is what OPENS THE STAFF CHAMBER: until it is built and placed, no staff
    //can be built at all -- forcing the pieces into a player's hands does not help, because the
    //chamber itself is shut. It gates the gateways too. Leaving that to whatever order GetArrayKeys
    //happens to return was the last thing standing in the way.
    keys = OrderCraftablesByDependency(GetArrayKeys(level.zombie_include_craftables));
    built = 0;

    foreach(key in keys)
    {
        //Staffs are built again. Two real bugs were in the way, both mine: Collect All skipped any
        //piece that had not spawned into the world yet, which is exactly what the Crypt gems are
        //until that area allows them, and separately these two loops had lost their if() to a bad
        //edit and were skipping every craftable outright.
        //
        //Still unproven in game. If a forced staff remains unpickable with the gem genuinely
        //collected, the next thing to look at is the trigger restart in FinishCraftableInPlace,
        //which has never actually run because of the second bug above.
        if(!IsDefined(key) || key == "open_table" || IsSubStr(key, "ritual_") || IsSubStr(key, "wafflesniper"))
            continue;

        if(IsCraftableComplete(key))
            continue;

        //Parts first. complete_craftable does not require the player to be holding them, but leaving
        //the pieces lying around the map afterwards looks exactly like it half worked.
        //One craftable start to finish before the next one is touched: collect its pieces, craft it,
        //let it settle. That ordering is not cosmetic for the Origins staffs. A gem is a non-shared
        //piece and there is exactly ONE non-shared slot, so taking a second gem while the first is
        //still held makes player_take_piece drop the first one on the floor. Crafting between the two
        //consumes each gem out of that slot before the next arrives, which is the only way all four
        //staffs can be built in a single pass.
        self CollectCraftableParts(key, false, false);

        util::wait_network_frame();
        wait 0.1;

        self FinishCraftableInPlace(key);

        //Longer than the old 0.15. player_craft spawns a model and attaches every piece to its tag,
        //and the craft trigger's think thread has to notice the craftable is finished before the next
        //one starts competing for the same inventory slot.
        util::wait_network_frame();
        wait 0.4;

        //The gramophone gets considerably longer, because what follows it depends on it. Placing it
        //opens the staff chamber, and that is a door moving in the world rather than a flag flipping --
        //starting a staff craft before the room is actually open is the failure this whole ordering
        //exists to avoid.
        if(IsSubStr(key, "gramophone"))
        {
            //The staffs need the chamber OPEN, and OpenOriginsCrypt already does that correctly -- it has
            //been on the Origins page all along. It finds chamber_entrance, derives the "_position"
            //struct from it, records the vinyl and notifies trig_position.trigger, which stock stores on
            //that struct so there is a direct handle to it.
            //
            //Four attempts of mine went at this by hunting the trigger from scratch, all wrong in
            //different ways, while working code sat one function away. It also blocks until crypt_opened,
            //which is exactly the ordering the staffs need.
            if(!level flag::get("crypt_opened"))
                self OpenOriginsCrypt();

            wait 2.5;
        }

        if(IsCraftableComplete(key))
            built++;
    }

    //Taken back off its table now that everything is built. Placing it opened the chamber, the
    //chamber stays open once opened, and the gramophone is one object that can only be in one
    //place -- leaving it sat there means nobody can carry it to a gateway. This has to come AFTER
    //the staffs, because they cannot be built while the chamber is shut.
    level.CollectingCraftables = undefined;

    self RefreshMenu(menu, curs, true);
    self iPrintlnBold("Craftables: ^2" + built + " ^7Built & Placed");
}

//Recovery option. If a player ends up holding pieces they don't want(or the wrong ones for the table they're stood at)
//this hands them back so the normal pickup prompts start working again.
DropHeldCraftablePieces(player)
{
    if(!IsDefined(player))
        player = self;

    if(!IsDefined(player.current_craftable_pieces) || !player.current_craftable_pieces.size)
        return self iPrintlnBold("^1ERROR: ^7No Craftable Parts Being Held");

    player endon("disconnect");

    dropped = 0;
    slots = GetArrayKeys(player.current_craftable_pieces);

    foreach(slot in slots)
    {
        if(!IsDefined(slot) || !IsDefined(player.current_craftable_pieces[slot]))
            continue;

        player zm_craftables::player_drop_piece(player.current_craftable_pieces[slot], slot);
        dropped++;

        util::wait_network_frame();
    }

    self iPrintlnBold("Dropped ^2" + dropped + " ^7Held Part(s)");
}

//"Has this part been collected" used to mean "does its world model not exist", and that is wrong in a
//way that quietly broke the Origins staffs. A piece that has not SPAWNED yet also has no model -- the
//gems sit on the Crypt plinths and only spawn in once that area allows it -- so an uncollected gem
//looked identical to a collected one and Collect All skipped it every time. The staff then could not
//complete, which is why forcing it produced something visible on its stand that could never be taken.
//
//This asks the three questions that actually describe the state, all of them fields stock maintains:
//crafted, in_shared_inventory for the shared pieces, and a player's own slot for the non-shared ones.
IsPartCollected(part)
{
    if(!IsDefined(part) || !IsDefined(part.pieceSpawn))
        return true;

    piece = part.pieceSpawn;

    if(Is_True(piece.crafted) || Is_True(piece.in_shared_inventory))
        return true;

    //Non-shared pieces (the gems) live in one player's inventory slot rather than a level-wide flag
    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsDefined(player.current_craftable_pieces))
            continue;

        keys = GetArrayKeys(player.current_craftable_pieces);

        for(a = 0; a < keys.size; a++)
        {
            if(IsDefined(player.current_craftable_pieces[keys[a]]) && player.current_craftable_pieces[keys[a]] == piece)
                return true;
        }
    }

    return false;
}

//Shares IsPartCollected rather than repeating the old model test, so the menu row and the collector
//agree about what "collected" means. They did not before: a row could disappear from the list while
//its parts were still lying around unspawned.
IsCraftableCollected(craftable)
{
    if(craftable == "open_table" || IsSubStr(craftable, "ritual_") || IsSubStr(craftable, "wafflesniper"))
        return true;

    if(!IsDefined(level.zombie_include_craftables) || !IsDefined(level.zombie_include_craftables[craftable]))
        return true;

    foreach(part in level.zombie_include_craftables[craftable].a_piecestubs)
    {
        if(!IsPartCollected(part))
            return false;
    }

    return true;
}

IsAllCraftablesCollected()
{
    craftables = GetArrayKeys(level.zombie_include_craftables);

    for(a = 0; a < craftables.size; a++)
    {
        if(IsDefined(craftables[a]) && !IsSubStr(craftables[a], "ritual_") && !IsSubStr(craftables[a], "wafflesniper") && craftables[a] != "open_table" && !IsCraftableCollected(craftables[a]))
            return false;
    }
    
    return true;
}

ServerChangeMap(map)
{
    if(!MapExists(map))
        return self iPrintlnBold("Map Doesn't Exist");
    
    if(level.script == map)
        return;
    
    StopAllMusic();
    Map(map);
}

ServerRestartGame(type = "Full")
{
    StopAllMusic();

    if(type == "Full")
    {
        mapNames = Array("zm_zod", "zm_factory", "zm_castle", "zm_island", "zm_stalingrad", "zm_genesis", "zm_prototype", "zm_asylum", "zm_sumpf", "zm_theater", "zm_cosmodrome", "zm_temple", "zm_moon", "zm_tomb");

        if(isInArray(mapNames, level.script))
            Map(level.script);
        else
            MissionFailed();
    }
    else
    {
        Map_Restart(false);
    }
}

ServerEndGame()
{
    if(Is_True(level.AntiEndGame))
        level AntiEndGame();
    
    StopAllMusic();
    level thread globallogic::forceend();
}
//Puts every Server Modifications toggle back to how the match started, in one press.
//Anything that toggles is only called when it's actually on, since those functions flip state.
//Quick Menu "Mod Reset". Puts the match back to something normal -- stops whatever the menu has
//running (tornado, raining power-ups, gravity, timescale, world pause, broadcasts and the rest) and
//ends any game mode -- WITHOUT touching the Startup Preset's work. The mystery box pool is left
//exactly as the preset built it.
ModReset()
{
    self endon("disconnect");

    if(Is_True(level.GameModeSelected))
        self StopGameMode();

    self ResetServerModifications(true); //Keep the box pool

    //...and then every player's own mods, which is what "reset" was missing. The level-wide
    //toggles above only ever covered half of what the menu can switch on.
    foreach(player in GetPlayers())
        self ResetPlayerModifications(player);

    self iPrintlnBold("Modifications ^1Reset");
}

//keepBoxWeapons leaves the mystery box pool alone. The Quick Menu's Mod Reset passes it, because
//rebuilding the crate is the Startup Preset's entire job and wiping it there would silently undo
//the preset every time. The Server Modifications entry passes nothing and still clears everything.
ResetServerModifications(keepBoxWeapons)
{
    if(Is_True(level.ResettingServerMods))
        return;
    level.ResettingServerMods = true;

    self endon("disconnect");

    menu = self getCurrent();
    curs = self getCursor();

    if(Is_True(level.SuperJump))
        self SuperJump();

    //It spawns entities on a loop, so it's exactly the kind of thing this button should stop
    if(Is_True(level.RainingPowerUps))
        self RainingPowerUps();

    if(GetDvarInt("bg_gravity") != level.BgGravity)
        self LowGravity();

    if(GetDvarString("g_speed") != level.GSpeed)
        self SuperSpeed();

    if(GetDvarFloat("timescale") != 1)
        SetDvar("timescale", 1);

    if(Is_True(level.antiJoin))
        self AntiJoin();

    if(Is_True(level.AntiQuit))
        self AntiQuit();

    if(Is_True(level.AutoRevive))
        self AutoRevive();

    if(Is_True(level.AutoRespawn))
        self AutoRespawn();

    if(Is_True(level.bzm_worldPaused))
        self ServerPauseWorld();

    if(Is_True(level.LobbyTimer))
        self LobbyTimer();

    if(Is_True(level.NoTrapCooldown))
        self thread NoTrapCooldown(); //Threaded: it holds a loop while enabled, and a reset must never park on one

    if(Is_True(level.DisableMysteryBox))
        self DisableMysteryBox();

    //Hand the mystery box back to the stock weapon pool
    if(!Is_True(keepBoxWeapons) && IsDefined(level.custom_boxWeapons) && level.custom_boxWeapons.size)
    {
        for(a = 0; a < level.custom_boxWeapons.size; a++)
        {
            UnforceWeaponInBox(level.custom_boxWeapons[a]);
            RemoveBoxWeaponAlias(level.custom_boxWeapons[a]);
        }

        level.custom_boxWeapons = [];
        level.CustomRandomWeaponWeights = undefined;
    }

    if(IsDefined(level.saved_jokerModel))
        level.chest_joker_model = level.saved_jokerModel;

    //Just the stored text now. There is no broadcast element left to tear down -- a native
    //notification belongs to the game and expires on its own schedule.
    level.BroadcastMessage = "";

    SetDvar("zombie_unlock_all", 0);

    wait 0.1;

    level.ResettingServerMods = undefined;
    self RefreshMenu(menu, curs, true);
    self iPrintlnBold("Server Modifications ^1Reset");
}

//Everything the menu can switch on for a single player, switched back off. Mod Reset used to only
//reverse the level-wide Server Modifications, so a player's own Fun Scripts -- jetpack, ice skating,
//rocket riding, a mounted camera, whatever else was stacked on -- survived a "reset" untouched.
//
//Every row here was read off the menu's own option rows rather than written from memory, so this
//covers what the menu can actually turn on instead of what it seemed likely to. Each toggle is only
//called when its flag says it is currently on, because these functions FLIP state: calling one
//blindly would switch the mod on for anything that was already off.
//
//The sliders below have no on/off flag, so they are set to their neutral value instead, which is a
//no-op when they were already there.
//
//Perks and unlocks are deliberately left alone -- the Startup Preset owns those.
ResetPlayerModifications(player)
{
    self endon("disconnect");

    if(!IsDefined(player) || !IsPlayer(player))
        return;

    if(Is_True(player.Aimbot))
        self thread Aimbot(player);

    if(Is_True(player.AutoDown))
        self thread AutoDownPlayer(player);

    if(Is_True(player.AutoRollGobblegums))
        self thread AutoRollGobblegums(player);

    if(Is_True(player.BlackScreen))
        self thread BlackScreenPlayer(player);

    if(Is_True(player.ClusterGrenades))
        self thread ClusterGrenades(player);

    if(Is_True(player.CodJumper))
        self thread CodJumper(player);

    if(Is_True(player.DeadOpsView))
        self thread DeadOpsView(player);

    if(Is_True(player.DeleteGun))
        self thread DeleteGun(player);

    if(Is_True(player.DisableAiming))
        self thread DisableAiming(player);

    if(Is_True(player.DisableEarningPoints))
        self thread DisableEarningPoints(player);

    if(Is_True(player.DisableJumping))
        self thread DisableJumping(player);

    if(Is_True(player.DisableOffhands))
        self thread DisableOffhands(player);

    if(Is_True(player.DisablePlayerHUD))
        self thread DisablePlayerHUD(player);

    if(Is_True(player.DisableSprinting))
        self thread DisableSprinting(player);

    if(Is_True(player.DisableWeaps))
        self thread DisableWeaps(player);

    if(Is_True(player.DropCamera))
        self thread PlayerDropCamera(player);

    if(Is_True(player.ElectricFireCherry))
        self thread ElectricFireCherry(player);

    if(Is_True(player.ExplosiveBulletEffect))
        self thread ExplosiveBulletEffect(player);

    if(Is_True(player.ExplosiveBullets))
        self thread ExplosiveBullets(player);

    if(Is_True(player.ExtraGore))
        self thread ExtraGore(player);

    if(Is_True(player.FakeLag))
        self thread FakeLag(player);

    if(Is_True(player.FlashLoop))
        self thread FlashLoop(player);

    if(Is_True(player.FlashingCamo))
        self thread FlashingCamo(player);

    if(Is_True(player.ForceField))
        self thread ForceField(player);

    if(Is_True(player.ForgeMode))
        self thread ForgeMode(player);

    if(Is_True(player.FreezePlayer))
        self thread FreezePlayer(player);

    if(Is_True(player.FrogJump))
        self thread FrogJump(player);

    if(Is_True(player.GrapplingGun))
        self thread GrapplingGun(player);

    if(Is_True(player.GravityGun))
        self thread GravityGun(player);

    if(Is_True(player.HealthBar))
        self thread HealthBar(player);

    if(Is_True(player.HumanCentipede))
        self thread HumanCentipede(player);

    if(Is_True(player.IceSkating))
        self thread IceSkating(player);

    if(Is_True(player.Invisibility))
        self thread Invisibility(player);

    if(Is_True(player.Jetpack))
        self thread Jetpack(player);

    if(Is_True(player.LightProtector))
        self thread LightProtector(player);

    if(Is_True(player.LiquidsLoop))
        self thread LiquidsLoop(player);

    if(Is_True(player.LoopCharacterModelIndex))
        self thread LoopCharacterModelIndex(player);

    if(Is_True(player.MultiJump))
        self thread MultiJump(player);

    if(Is_True(player.NoExplosiveDamage))
        self thread NoExplosiveDamage(player);

    if(Is_True(player.NoRecoil))
        self thread NoRecoil(player);

    if(Is_True(player.NoRecoilAssist))
        self thread NoRecoilAssist(player);

    if(Is_True(player.Noclip))
        self thread Noclip1(player);

    if(Is_True(player.NoclipBind1))
        self thread BindNoclip(player);

    if(Is_True(player.NukeNades))
        self thread NukeNades(player);

    if(Is_True(player.PlayerDemiGod))
        self thread DemiGod(player);

    if(Is_True(player.PowerUpMagnet))
        self thread PowerUpMagnet(player);

    if(Is_True(player.RapidFire))
        self thread RapidFire(player);

    if(Is_True(player.ReducedSpread))
        self thread ReducedSpread(player);

    if(Is_True(player.RocketRiding))
        self thread RocketRiding(player);

    if(Is_True(player.ShowHitmarkers))
        self thread ShowHitmarkers(player);

    if(Is_True(player.SpecNade))
        self thread SpecNade(player);

    if(Is_True(player.SpecialMovements))
        self thread SpecialMovements(player);

    if(Is_True(player.SpinPlayer))
        self thread SpinPlayer(player);

    if(Is_True(player.SyncPlayerAngles))
        self thread SyncPlayerAngles(player);

    if(Is_True(player.SyncPlayerVelocity))
        self thread SyncPlayerVelocity(player);

    if(Is_True(player.TeleportGun))
        self thread TeleportGun(player);

    if(Is_True(player.ThirdPerson))
        self thread ThirdPerson(player);

    if(Is_True(player.UFOMode))
        self thread UFOMode(player);

    if(Is_True(player.UnlimitedEquipment))
        self thread UnlimitedEquipment(player);

    if(Is_True(player.UnlimitedSpecial))
        self thread UnlimitedSpecial(player);

    if(Is_True(player.ZombieCounter))
        self thread ZombieCounter(player);

    if(Is_True(player._retain_perks))
        self thread PlayerRetainPerks(player);

    if(Is_True(player.playerGodmode))
        self thread Godmode(player);

    if(Is_True(player.playerIgnoreMe))
        self thread NoTarget(player);

    //Not stored as a plain flag -- these read their state off the player instead
    if(player GetPlayerGravity() == 136)
        self thread MoonGravity(player);

    if(player HasPerk("specialty_sprintfire"))
        self thread ShootWhileSprinting(player);

    if(player HasPerk("specialty_unlimitedsprint"))
        self thread UnlimitedSprint(player);

    if(player HasPerk("specialty_locdamagecountsasheadshot"))
        self thread HeadDrama(player);

    if(IsDefined(player.EffectMan))
        self thread DisableEffectMan(player);

    //Cleared rather than toggled. This one is a flag on the menu user, not on the player being
    //reset, so a four-player loop would flip it four times and leave it ON -- and it errors out
    //when it reaches the menu user themselves. The attach loop watches this flag and unlinks on
    //its own the moment it goes false, so clearing it is the whole detach.
    self.AttachToPlayer = undefined;

    //Sliders: no flag to test, so these are just set back to neutral
    self thread UnlimitedAmmo("Disable", player);
    self thread PlayerInstaKill("Disable", player);
    self thread ShootPowerUps("Disable", player);
    //Guarded on its own flag, unlike the rest: with the camera already off, this function reports
    //an error if Spec-Nade, Drop Camera or Dead Ops View is on, so calling it blindly turns a
    //reset into a screenful of errors about options the player never touched.
    if(Is_True(player.PlayerMountCamera))
        self thread PlayerMountCamera("Disable", player);

    self thread PlayerSetVision("Default", player);
    self thread ZombieCharms("None", player);
    self thread CustomCrosshairs("Disable", player);
    self thread SetMovementSpeed(1, player);
    self thread DamagePointsMultiplier(1, player);
    self thread SpawnDeathSkull("Delete All", player);
}
