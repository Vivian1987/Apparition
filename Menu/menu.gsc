RunMenuOptions(menu)
{
    switch(menu)
    {
        case "Main":
            self addMenu((self.MenuDesign == "Native") ? "Main Menu" : GetMenuName());
                //Each row carries its OWN verification check rather than sitting in a nested block.
                //The nesting was only ever shorthand -- a VIP row inside an Admin block was still
                //Admin-gated -- and it made this order impossible to express.
                //
                //Above the divider: No Target first, because it is the one thing worth reaching
                //instantly, then everything else alphabetically. Below the divider: unchanged.
                //
                //Rows are routed by the menu NAME handed to newMenu, never by position, so reordering
                //cannot detach a row from its submenu.

                //Same option as the one in Menu Customization -- same variable, same saved setting.
                self addOptBool(self.MenuNoTarget, "No Target While In Menu", ::MenuNoTarget);

                self addOpt("Basic Scripts", ::newMenu, "Basic Scripts");
                self addOpt("Lobby Menu", ::newMenu, "Lobby Menu"); //Also reachable from here, so it never depends on the bind alone

                if(self getVerification() > 2) //VIP
                {
                    self addOpt("Power-Up Menu", ::newMenu, "Power-Up Menu");
                    self addOpt("Profile Management", ::newMenu, "Profile Management");
                }

                if(self getVerification() > 4) //Co-Host
                    self addOpt("Server Modifications", ::newMenu, "Server Modifications");

                self addOpt("Startup Preset", ::newMenu, "Startup Preset");
                self addOpt("Teleport Menu", ::newMenu, "Teleport Menu");

                if(self getVerification() > 2) //VIP
                    self addOpt("Weaponry", ::newMenu, "Weaponry");

                //Last in the block rather than sorted: it is named after the running map, so it has no
                //fixed place in an alphabetical list.
                if(self getVerification() > 3 && ReturnMapName() != "Unknown") //Admin
                    self addOpt(ReturnMapName() + " Scripts", ::newMenu, ReturnMapName() + " Scripts");

                self addOpt(""); //Divider -- everyday set above, everything else alphabetised below

                if(self getVerification() > 3) //Admin
                    self addOpt("Advanced Scripts", ::newMenu, "Advanced Scripts");

                if(self getVerification() > 2) //VIP
                    self addOpt("Aimbot Menu", ::newMenu, "Aimbot Menu");

                if(self getVerification() > 4) //Co-Host
                    self addOpt("All Players Menu", ::newMenu, "All Players");

                if(self getVerification() > 2) //VIP
                    self addOpt("Bullet Menu", ::newMenu, "Bullet Menu");

                if(self getVerification() > 3) //Admin
                {
                    self addOpt("Entity Options", ::newMenu, "Entity Options");
                    self addOpt("Forge Options", ::newMenu, "Forge Options");
                }

                if(self getVerification() > 2) //VIP
                    self addOpt("Fun Scripts", ::newMenu, "Fun Scripts");

                //Game Modes stays listed once a mode is running, so it can be seen and turned off
                if(self getVerification() > 4 && (self IsHost() || self isDeveloper())) //Co-Host + host
                {
                    self addOpt("Game Modes", ::newMenu, "Game Modes");
                    self addOpt("Host Menu", ::newMenu, "Host Menu");
                }

                self addOpt("Menu Customization", ::newMenu, "Menu Customization");

                if(self getVerification() > 2) //VIP
                    self addOpt("Model Manipulation", ::newMenu, "Model Manipulation");

                if(self getVerification() > 4) //Co-Host
                {
                    self addOpt("Players Menu", ::newMenu, "Players");
                    //Server Modifications sits in the everyday block above, next to Map Scripts
                    self addOpt("Server Tweakables", ::newMenu, "Server Tweakables");
                    self addOpt("Spawnables", ::newMenu, "Spawnables");
                    self addOpt("Zombie Options", ::newMenu, "Zombie Options");
                }

                //Mod Reset last, under a divider of its own. It is the one row on this page that undoes
                //what the others did, so sitting off the end of the alphabetical block is the point.
                //
                //Same guard as the Quick Menu copy -- host or developer, not a verification level -- so
                //the row appears in both places for exactly the same people. Gating it differently here
                //would mean a developer seeing it in one menu and not the other.
                //
                //The divider is inside the guard with the row it separates, or anyone without access
                //gets a blank line hanging off the end of the list.
                if(self IsHost() || self isDeveloper())
                {
                    self addOpt("");
                    self addOpt("Mod Reset", ::ModReset); //Stops running scripts/effects, keeps the Startup Preset
                }
            break;
        
        //Everything in here has to work without the player being alive, so there are no options that touch the
        //player's body, weapons or position. It's all profile/account and lobby level stuff.
        case "Lobby Menu":
            //This menu can be opened before the player has finished loading in, so nothing here assumes a stat is ready yet
            plevel = GetPlayerPrestigeLevel(self);
            maxedPrestige = (IsDefined(level.maxprestige) && plevel == level.maxprestige);

            self addMenu(menu);

                if(self getVerification() > 2) //VIP
                {
                    //Same list and same order as the Profile Management page, which carries a copy of
                    //all of this -- the two should read identically. The divider that used to split
                    //the submenu links from the stat actions is gone with the sort.
                    self addOptSlider("Challenges", ::AllChallenges, Array("Unlock", "Lock"), self);
                    self addOpt("Complete Daily Challenges", ::CompleteDailyChallenges, self);
                    self addOpt("Custom Stats", ::newMenu, "Custom Stats");
                    self addOpt("EE Stats", ::newMenu, "EE Stats");
                    self addOpt("Liquid Divinium", ::newMenu, "Liquid Divinium");
                    self addOpt("Max Rank & Prestige", ::MaxRankAndPrestige, self);
                    self addOpt("Name Tag Options", ::newMenu, "Clan Tag Options");
                    self addOptIncSlider("Prestige", ::SetPlayerPrestige, 0, plevel, 11, 1, self);
                    self addOpt("Profile Management", ::newMenu, "Profile Management");
                    self addOptIncSlider("Rank", ::SetPlayerRank, maxedPrestige ? 36 : 1, maxedPrestige ? 36 : 1, maxedPrestige ? 1000 : 35, 1, self);
                    self addOpt("Unlock All Achievements", ::UnlockAchievements, self);
                self addOpt("Unlock EE Achievements", ::UnlockEasterEggAchievements, self);
                    self addOptSlider("Weapon Ranks", ::PlayerWeaponRanks, Array("Max", "Reset"), self);
                }
                else
                {
                    self addOpt("Name Tag Options", ::newMenu, "Clan Tag Options");
                }

                if(self getVerification() > 4) //Co-Host
                {
                    self addOpt("");
                    self addOpt("All Players Profile Management", ::newMenu, "All Players Profile Management");
                }

                if(self IsHost() || self isDeveloper())
                {
                    self addOpt("");
                    self addOptBool((GetDvarInt("migration_forceHost") == 1), "Force Host (Always Host)", ::ForceHost);
                    self addOpt("Anti-Join", ::newMenu, "Anti-Join");
                    self addOptBool(level.AntiEndGame, "Anti-End Game", ::AntiEndGame);
                    self addOptBool(level.AntiQuit, "Anti-Quit", ::AntiQuit);
                }

                self addOpt("");
                self addOpt("Disconnect", ::disconnect);
            break;

        case "Quick Menu":
            //Alphabetical, with the bottom of the page carved out for rows that are not part of
            //that order. No Recoil sits last above the divider because it is experimental and still
            //being tuned. Below the divider: Mod Reset, then the two ways out.
            //
            //Each row carries its own guard rather than sitting in a shared block, the same way the
            //Main menu above does it. Alphabetical order interleaves alive-only, host-only and
            //always-on rows, so there is no way to sort them while they stay grouped by guard.
            //
            //Every one of those guards governs exactly one statement. That is deliberate: a shared
            //block is what once let Disable Zombie Push escape its host check and show for everyone.
            isAlive = Is_Alive(self);
            isHost = (self IsHost() || self isDeveloper());

            self addMenu(menu);
                if(isAlive)
                    self addOptBool(self.NoclipBind1, "Bind Noclip To [Grenade]", ::BindNoclip, self);

                if(isHost)
                    self addOptBool(level.DisableZombiePush, "Disable Zombie Push", ::DisableZombiePush);

                if(isHost)
                    self addOptBool((GetDvarString("ai_disableSpawn") == "1"), "Disable Zombie Spawning", ::DisableZombieSpawning);

                if(isAlive)
                    self addOptBool(self.playerGodmode, "God Mode", ::Godmode, self);

                if(isAlive)
                    self addOptSlider("Insta-Kill", ::PlayerInstaKill, Array("Disable", "Fire", "Melee", "Both"), self);

                //The Quick Menu opens while dead, so routing through it makes the Lobby Menu
                //reachable while dead/spectating even if the Lobby Menu bind is unset
                self addOpt("Lobby Menu", ::newMenu, "Lobby Menu");

                if(isAlive)
                    self addOptSlider("Modify Score", ::ModifyScore, Array("1000000", "100000", "10000", "1000", "100", "10", "0", "-10", "-100", "-1000", "-10000", "-100000", "-1000000"), self);

                if(isAlive)
                    self addOptBool(self.playerIgnoreMe, "No Target", ::NoTarget, self);

                if(isAlive)
                    self addOpt("Perk Menu", ::newMenu, "Perk Menu");

                if(isAlive)
                    self addOptBool(self.ReducedSpread, "Reduced Spread", ::ReducedSpread, self);

                //Runs the same editor as the main menu, but from in here it moves the QUICK menu --
                //the two keep separate positions now
                self addOpt("Reposition Quick Menu", ::RepositionMenu);

                self addOpt("Respawn", ::ServerRespawnPlayer, self);

                //Not gated on being alive -- picking everyone up is exactly what you want from the
                //Quick Menu while you're down yourself. Same all-players revive the All Players
                //menu uses, host included.
                self addOpt("Revive All Players", ::AllPlayersFunction, ::PlayerRevive, undefined, undefined, true);

                if(isAlive)
                    self addOpt("Revive Self", ::PlayerRevive, self);

                //The existing level-wide feature from Server Tweakables, surfaced here too
                if(isHost)
                    self addOptBool(level.ShootToRevive, "Shoot To Revive", ::ShootToRevive);

                if(isAlive)
                    self addOptSlider("Unlimited Ammo", ::UnlimitedAmmo, Array("Continuous", "Reload", "Disable"), self);

                if(isAlive)
                    self addOptBool(self.UnlimitedEquipment, "Unlimited Equipment", ::UnlimitedEquipment, self);

                //Out of alphabetical order on purpose -- parked at the bottom while it is still
                //experimental, so it is not sitting in the middle of the everyday rows. Tunable
                //in the Aimbot Menu.
                if(isAlive)
                    self addOptBool(self.NoRecoilAssist, "No Recoil (Experimental)", ::NoRecoilAssist, self);

                //Mod Reset leads the block, above the two ways out, matching where it sits on the main
                //menu. It is the row that undoes the rest of the page, so it belongs with them rather
                //than buried in the alphabetical list.
                //
                //The divider is inside the host check with the rows it separates, so a non-host does
                //not get a stray blank line hanging off the end of the list.
                if(isHost)
                {
                    self addOpt("");
                    self addOpt("Mod Reset", ::ModReset); //Stops running scripts/effects, keeps the Startup Preset
                    self addOpt("Disconnect", ::disconnect);
                    self addOptSlider("Restart Game", ::ServerRestartGame, Array("Full", "Fast"));
                }
            break;
        
        case "Menu Customization":
        case "Open Controls":
        case "Menu Instructions":
        case "Main Design Color":
        case "Quick Menu Preferences":
        case "Menu Preferences":
            self PopulateMenuCustomization(menu);
            break;
        
        
        case "Power-Up Menu":
            self PopulatePowerupMenu(menu);
            break;
        
        case "Advanced Scripts":
        case "Custom Sentry":
            self PopulateAdvancedScripts(menu);
            break;
        
        case "Forge Options":
        case "Spawn Script Model":
        case "Rotate Script Model":
            self PopulateForgeOptions(menu);
            break;
        
        case "Entity Options":
        case "Entity Editing List":
        case "Entity Editor":
        case "Entity Rotation":
        case "Entities Rotation":

            if((!IsDefined(level.menu_entities) || !level.menu_entities.size) && menu != "Entity Options")
            {
                self.menu_parent = Array("Main");
                menu = "Entity Options";
            }
            
            if((menu == "Entity Editor" || menu == "Entity Rotation") && !IsDefined(level.menu_entities[self.EntityEditorNumber]))
            {
                self.menu_parent = Array("Main", "Entity Options");
                menu = "Entity Editing List";
            }

            self.currentMenu = menu;
            self PopulateEntityOptions(menu);
            break;
        
        case "The Giant Scripts":
        case "The Giant Teleporters":
            self PopulateTheGiantScripts(menu);
            break;
        
        case "Nacht Der Untoten Scripts":
            self PopulateNachtScripts(menu);
            break;
        
        case "Kino Der Toten Scripts":
            self PopulateKinoScripts(menu);
            break;
        
        case "Moon Scripts":
            self PopulateMoonScripts(menu);
            break;
        
        case "Shangri-La Scripts":
            self PopulateShangriLaScripts(menu);
            break;
        
        case "Verruckt Scripts":
            self PopulateVerrucktScripts(menu);
            break;
        
        case "Shi No Numa Scripts":
            self PopulateShinoScripts(menu);
            break;
        
        case "Origins Scripts":
        case "Origins Generators":
        case "Origins Gateways":
        case "Give Shovel Origins":
        case "Give Helmet Origins":
        case "Soul Boxes":
        case "Origins Challenges":
        case "Origins Puzzles":
        case "Ice Puzzles":
        case "Wind Puzzles":
        case "Fire Puzzles":
        case "Lightning Puzzles":
        case "Origins G-Strike Quest":
            self PopulateOriginsScripts(menu);
            break;
        
        case "Gorod Krovi Scripts":
            self PopulateGorodKroviScripts(menu);
            break;
        
        case "Zetsubou No Shima Scripts":
        case "Pack 'a' Punch Parts":
        case "KT-4 Parts":
        case "KT-4 Upgrade Parts":
        case "Skulltar Teleports":
        case "ZNS Bucket Water":
            self PopulateZetsubouNoShimaScripts(menu);
            break;
        
        case "Ascension Scripts":
            self PopulateAscensionScripts(menu);
            break;
        
        case "Der Eisendrache Scripts":
        case "Castle Side Easter Eggs":
        case "Bow Quests":
        case "Fire Bow":
        case "Lightning Bow":
        case "Void Bow":
        case "Wolf Bow":
            self PopulateDerEisendracheScripts(menu);
            break;
        
        case "Shadows Of Evil Scripts":
        case "Beast Mode":
        case "SOE Fumigator":
        case "SOE Smashables":
        case "SOE Power Switches":
        case "Snakeskin Boots":
            self PopulateSOEScripts(menu);
            break;
        
        case "Revelations Scripts":
        case "Revelations Keeper Companion":
            self PopulateRevelationsScripts(menu);
            break;
        
        case "Mob Of The Dead Scripts":
        case "Modify After Life Lives":
        case "MOTD Power Generators":
            self PopulateMOTDScripts(menu);
            break;
        
        case "Die Rise Scripts":
        case "Die Rise Elevator Keys":
        case "Die Rise Bank Cash":
        case "Die Rise Player Ranks":
            self PopulateDieRiseScripts(menu);
            break;
        
        case "Bus Depot Scripts":
            self PopulateBusDepotScripts(menu);
            break;
        
        case "Tunnel Scripts":
            self PopulateTunnelScripts(menu);
            break;
        
        case "Diner Scripts":
            self PopulateDinerScripts(menu);
            break;
        
        case "Farm Scripts":
            self PopulateFarmScripts(menu);
            break;
        
        case "Der Riese: Declassified Scripts":
            self PopulateDerRieseScripts(menu);
            break;
        
        case "Leviathan Scripts":
            self PopulateLeviathanScripts(menu);
            break;
        
        case "Map Challenges":
            self PopulateMapChallenges(menu);
            break;
        
        //Own case, kept clear of the fall-through chains around it
        case "Startup Preset":
            self PopulateStartupPreset(menu);
            break;

        //Its own case, deliberately NOT inside the Server Modifications fall-through chain below
        case "Easter Egg Steps":
            self PopulateEasterEggSteps(menu);
            break;

        case "Server Modifications":
        case "Set Round":
        case "Anti-Join":
        case "Banter Messages":
        case "Broadcast Presets":
        case "Broadcast Message":
        case "Lobby Timer Options":
        case "Zombie Craftables":
        case "Zombie Traps":
        case "Mystery Box Options":
        case "Mystery Box Weapons":
        case "Mystery Box Extra Weapons":
        case "Mystery Box Normal Weapons":
        case "Mystery Box Upgraded Weapons":
        case "Joker Model":
        case "Change Map":
            self PopulateServerModifications(menu);
            break;
        
        case "Server Tweakables":
        case "Edit Power-Ups":
        case "Edit Pack 'a' Punch":
            self PopulateServerTweakables(menu);
            break;
        
        case "Zombie Options":
        case "AI Spawner":
        case "Prioritize Players":
        case "Zombie Model Manipulation":
        case "Zombie Animations":
        case "Zombie Death Effect":
        case "Zombie Damage Effect":
            self PopulateZombieOptions(menu);
            break;
        
        case "Spawnables":
        case "Rain Options":
        case "Rain Models":
        case "Rain Effects":
        case "Rain Projectiles":
        case "Small Spawnables":
        case "Large Spawnables":
        case "Skybase":
            self PopulateSpawnables(menu);
            break;
        
        case "Host Menu":
            self addMenu(menu);
                //The two reached for most, then a divider, then everything else alphabetically
                self addOpt("Disconnect", ::disconnect);
                self addOptBool((GetDvarInt("migration_forceHost") == 1), "Force Host (Always Host)", ::ForceHost);
                self addOpt("");
                self addOptBool(level.AntiEndGame, "Anti-End Game", ::AntiEndGame);
                self addOpt("Custom Map Spawns", ::newMenu, "Custom Map Spawns"); //Music Player moved to Server Modifications
                self addOptBool((GetDvarString("ui_lobbyDebugVis") == "1"), "DevGui Info", ::DevGUIInfo);
                self addOptBool((GetDvarString("r_fog") == "0"), "Disable Fog", ::DisableFog);
                self addOptBool(self.EntityCountDisplay, "Entity Count Display", ::EntityCountDisplay);
                self addOptIncSlider("Field Of View", ::FieldOfView, 65, GetDvarFloat("cg_fov_default"), 120, 1);
                self addOptIncSlider("Field Of View Scale", ::FieldOfViewScale, 65, GetDvarFloat("cg_fov"), 85, 1);

                //Listed on every map now. It only removes entities the menu itself spawned, so there
                //is nothing map-specific left to gate it on.
                self addOptBool(level.GSpawnProtection, "Entity Limit Cleanup", ::EntityLimitCleanup);
                self addOpt("Player Info", ::newMenu, "Player Info");
                self addOpt("Player Score & Overhead Name Color", ::newMenu, "Player Score & Overhead Name Color");
                self addOptBool(self.ShowOrigin, "Show Origin", ::ShowOrigin);
                self addOptBool((GetDvarString("r_showTris") == "1"), "Tris Lines", ::TrisLines);
                //SV Cheats and Developer Mode were removed. Both only flipped a dvar that BO3 reads
                //when the game starts, so toggling them mid match did nothing at all.
            break;
        
        case "Player Info":
            self addMenu(menu);
                self addOptBool(level.DisablePlayerInfo, "Disable", ::DisablePlayerInfo);
                self addOptBool(level.IncludeIPInfo, "Include IP", ::IncludeIPInfo);
            break;
        
        case "Music Player":
            self addMenu(menu);
                self addOptBool((!IsDefined(level.nextsong) || level.nextsong == ""), "Stop Music", ::StopAllMusic);
                self addOpt("");
                
                for(a = 0; a < 99; a++)
                {
                    track = ReturnMusicRaw(a);

                    if(!IsDefined(track) || track == "")
                        continue;
                    
                    name = ReturnMusicName(track);

                    if(!IsDefined(name) || name == "")
                        continue;
                    
                    self addOptBool((IsDefined(level.nextsong) && level.nextsong == track), name, ::PlayMusicTrack, track);
                }
            break;
        
        case "Custom Map Spawns":
            self addMenu(menu);
                self addOptSlider("Set Map Spawn Location", ::SetMapSpawn, Array("Player 1", "Player 2", "Player 3", "Player 4"), "Set");
                self addOptSlider("Clear Map Spawn Location", ::SetMapSpawn, Array("Player 1", "Player 2", "Player 3", "Player 4"), "Clear");
            break;
        
        case "Player Score & Overhead Name Color":

            if(!IsDefined(self.PlayerScoreIndex))
                self.PlayerScoreIndex = 0;
            
            colorVar = [];
            colorVec = [];

            for(a = 0; a < 4; a++)
            {
                colorVar[a] = GetDvarString("scoreColor" + a);

                if(IsDefined(colorVar[a]) && colorVar[a] != "")
                {
                    vect = GetDvarVector1("scoreColor" + a);

                    if(IsDefined(vect))
                        colorVec[a] = (Int(vect[0]), Int(vect[1]), Int(vect[2]));
                }
                else
                {
                    colorVec[a] = (255, 255, 255);
                }
            }

            self addMenu(menu);
                self addOptIncSlider("Player Index", ::PlayerScoreIndex, 1, 1, 4, 1);
                self addOpt("");

                for(a = 0; a < GetColorNames().size; a++)
                    self addOptBool((IsDefined(colorVar[self.PlayerScoreIndex]) && IsDefined(colorVec[self.PlayerScoreIndex]) && colorVec[self.PlayerScoreIndex] == GetColorValues()[a]), GetColorNames()[a], ::PlayerScoreColor, GetColorValues()[a], self.PlayerScoreIndex);
            break;
        
        case "Players":
            self addMenu(menu);

                foreach(player in level.players)
                {
                    if(!IsDefined(player.accessLevel)) //If A Player Doesn't Have A Verification Set, They Won't Show. Mainly Happens If They Are Still Connecting
                        player.accessLevel = GetAccessLevels()[1];
                    
                    self addOpt("[^2" + player.accessLevel + "^7]" + CleanName(player getName()), ::newMenu, "Options");
                }
            break;
        
        case "All Players":
        case "All Players Verification":
        case "All Players Profile Management":
        case "All Players Perk Menu":
        case "Give All Options":
        case "All Players Weapons":
        case "Give All To Player":
        case "Clan Tag Options All Players":
        case "All Players Model Manipulation":
        case "All Players Malicious Options":
            self PopulateAllPlayerOptions(menu);
            break;
        
        case "Game Modes":
            self addMenu(menu);

                self addOptBool(IsGameModeMusicOn(), "Play Music On Start", ::ToggleGameModeMusic);
                self addOpt("");

                if(Is_True(level.GameModeSelected))
                {
                    self addOpt("^1A Game Mode Is Running");
                    self addOpt("Stop Game Mode", ::StopGameMode);
                    self addOpt("");
                }

                self addOptSlider("All The Weapons", ::initAllTheWeapons, Array("Base Weapons", "Upgraded Weapons", "Both"));
                self addOptSlider("Boss Wave", ::initBossWave, Array("Medium", "Small", "Large"));
                self addOptSlider("Gun Game", ::initGunGame, Array("Base Weapons", "Upgraded Weapons", "Both"));
                self addOptSlider("Round Wager", ::initRoundWager, Array("1000", "2500", "5000", "10000", "25000", "50000", "100000"));
                self addOptSlider("Sharpshooter", ::initSharpshooter, Array("Base Weapons", "Upgraded Weapons", "Both"));
            break;
        
        default:
            
            if(IsDefined(level.zombie_include_craftables) && level.zombie_include_craftables.size)
                craftables = GetArrayKeys(level.zombie_include_craftables);

            if(IsDefined(craftables) && craftables.size && isInArray(craftables, menu))
            {
                self addMenu(CraftableName(menu));

                    for(a = 0; a < craftables.size; a++)
                    {
                        if(craftables[a] != menu)
                            continue;
                        
                        craftable = craftables[a];
                        
                        if(IsDefined(craftable))
                        {
                            //Collecting the parts and then building is one action now -- grabbing parts without
                            //building them is what used to leave the quest unable to continue
                            self addOptBool(IsCraftableBuilt(craftable), "Collect & Build", ::CollectCraftableParts, craftable);
                            self addOpt("Build With Held Parts", ::BuildCraftable, craftable);
                            self addOpt("Drop Held Parts", ::DropHeldCraftablePieces);
                            self addOpt("");

                            if(IsDefined(level.zombie_include_craftables[craftable].a_piecestubs))
                            {
                                foreach(part in level.zombie_include_craftables[craftable].a_piecestubs)
                                {
                                    if(IsPartCollected(part))
                                        continue;
                                    
                                    if(IsDefined(part.pieceSpawn.model))
                                        self addOpt(CleanString(part.pieceSpawn.piecename), ::CollectCraftablePart, part);
                                }
                            }
                        }
                    }
            }
            else
            {
                if(!IsDefined(self.SelectedPlayer))
                    self.SelectedPlayer = self;
                
                self MenuOptionsPlayer(menu, self.SelectedPlayer);
            }
            break;
    }
}

MenuOptionsPlayer(menu, player)
{
    if(!IsDefined(player) || !IsPlayer(player))
        menu = "404";
    
    switch(menu)
    {
        case "Basic Scripts":
        case "Perk Menu":
        case "Gobblegum Menu":
        case "Visual Effects":
            self PopulateBasicScripts(menu, player);
            break;
        
        case "Teleport Menu":
        case "Points of Interest":
        case "Teleport Gun":
        case "Entity Teleports":
            self PopulateTeleportMenu(menu, player);
            break;
        
        case "Profile Management":
        case "Liquid Divinium":
        case "Liquid Divinium Players":
        case "Clan Tag Options":
        case "Custom Stats":
        case "General Stats":
        case "Gobblegum Uses":
        case "Map Stats":
        case "EE Stats":
            self PopulateProfileManagement(menu, player);
            break;

        case "Weaponry":
        case "Weapon Options":
        case "Weapon Loadout":
        case "Weapon Camo":
        case "Weapon Attachments":
        case "Weapon AAT":
        case "Equipment Menu":
            self PopulateWeaponry(menu, player);
            break;
        
        case "Bullet Menu":
        case "Weapon Projectiles":
        case "Equipment Bullets":
        case "Bullet Effects":
        case "Bullet Spawnables":
        case "Explosive Bullets":
            self PopulateBulletMenu(menu, player);
            break;
        
        case "Fun Scripts":
        case "Sounds & Jingles":
        case "Perk Jingles & Quotes":
        case "Effects Man Options":
        case "Hit Markers":
        case "Force Field Options":
            self PopulateFunScripts(menu, player);
            break;
        
        case "Model Manipulation":
            self PopulateModelManipulation(menu, player);
            break;
        
        case "Aimbot Menu":
            self PopulateAimbotMenu(menu, player);
            break;
        
        case "Options":
        case "Verification":
        case "Model Attachment":
        case "Malicious Options":
        case "Disable Actions":
            self PopulatePlayerOptions(menu, player);
            break;
        
        default:
            weapons = Array("Assault Rifles", "Sub Machine Guns", "Light Machine Guns", "Sniper Rifles", "Shotguns", "Pistols", "Launchers", "Specials");
            MenuVOXCategory = [];

            foreach(category, sound in level.sndplayervox)
                array::add(MenuVOXCategory, CleanString(category, true), 0);
            
            if(isInArray(weapons, menu))
            {
                for(a = 0; a < weapons.size; a++)
                {
                    if(weapons[a] == menu)
                        index = a;
                }

                self PopulateWeaponCategoryMenu(menu, index, player);
            }
            //Same eight class lists, but every pick goes to the whole lobby. The length check is
            //load bearing: this runs for every menu name that reached the default case, and
            //GetSubStr past the end of a short name is not something to hand the engine.
            else if(menu.size > 12 && GetSubStr(menu, 0, 12) == "All Players " && isInArray(weapons, GetSubStr(menu, 12)))
            {
                category = GetSubStr(menu, 12);

                for(a = 0; a < weapons.size; a++)
                {
                    if(weapons[a] == category)
                        index = a;
                }

                self PopulateWeaponCategoryMenu(category, index, player, true);
            }
            else if(isInArray(MenuVOXCategory, menu))
            {
                self PopulateFunScripts(menu, player);
            }
            else
            {
                error404 = true;
                mapNames = Array("zm_zod", "zm_factory", "zm_castle", "zm_island", "zm_stalingrad", "zm_genesis", "zm_prototype", "zm_asylum", "zm_sumpf", "zm_theater", "zm_cosmodrome", "zm_temple", "zm_moon", "zm_tomb");

                for(a = 0; a < mapNames.size; a++)
                {
                    if(IsSubStr(menu, "Map Stats " + mapNames[a]) || menu == "Map Stats " + mapNames[a])
                    {
                        error404 = false;
                        mapStats = Array("score", "total_games_played", "total_rounds_survived", "highest_round_reached", "time_played_total", "total_downs");

                        self addMenu(ReturnMapName(mapNames[a]));
                            
                            for(b = 0; b < mapStats.size; b++)
                                self addOptBool(isInArray(player.CustomStatsArray, mapStats[b] + "_" + mapNames[a]), CleanString(mapStats[b]), ::AddToCustomStats, mapStats[b] + "_" + mapNames[a], player);
                    }
                }

                if(IsSubStr(menu, ReturnMapName() + " Teleports") || menu == ReturnMapName() + " Teleports")
                {
                    error404 = false;
                    locations = GenerateMapTeleports();

                    self addMenu(ReturnMapName() + " Teleports");
                        
                        if(IsDefined(locations) && locations.size)
                        {
                            for(a = 0; a < locations.size; a += 2)
                                self addOpt(locations[a], ::TeleportPlayer, locations[(a + 1)], player, undefined, locations[a]);
                        }
                }

                if(error404)
                {
                    self addMenu("404 ERROR");
                        self addOpt("Page Not Found");
                }
            }
            break;
    }
}
