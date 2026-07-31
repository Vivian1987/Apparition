PopulateZombieOptions(menu)
{
    switch(menu)
    {
        //Three blocks. The top one is the handful of rows that actually get used mid-game, so they
        //are reachable without scrolling. Everything else sits below the first divider, and Clear All
        //Corpses gets a divider of its own at the bottom because it is the one row here that is a
        //cleanup action rather than a zombie behaviour.
        //
        //Inside each block the rows run shortest label to longest, EXCEPT where that would separate
        //rows that belong together -- the three Teleport rows, Animations with Animation Speed, and
        //Death Effect with Damage Effect. Keeping those adjacent is worth the ragged edge.
        case "Zombie Options":
            self addMenu(menu);
                self addOptSlider("Kill", ::KillZombies, Array("Death", "Head Gib", "Flame", "Delete"));
                self addOpt("Spawner", ::newMenu, "AI Spawner");
                self addOptSlider("Teleport", ::TeleportZombies, Array("Crosshairs", "Self"));
                self addOptBool(level.ZombiesToCrosshairsLoop, "Teleport To Crosshairs", ::ZombiesToCrosshairsLoop);
                self addOptSlider("Crosshairs Mode", ::SetZombiesToCrosshairsMode, Array("Lock", "Follow"));
                self SetSliderStart(ZombiesToCrosshairsMode());
                self addOptBool(level.DisableZombiePush, "Disable Push", ::DisableZombiePush);
                self addOptBool(level.DisableNovaZombies, "Disable Nova 6 Crawlers", ::DisableNovaZombies);

                self addOpt(""); //Everything above is what gets used in a match; everything below is dressing

                self addOptSlider("Gib", ::ZombieGibBone, Array("Random", "Head", "Right Leg", "Left Leg", "Right Arm", "Left Arm"));

                //Push is only registered on SOE
                if(ReturnMapName() == "Shadows Of Evil")
                    self addOptSlider("Push", ::PushZombies, Array("Left", "Right"));

                self addOpt("Model", ::newMenu, "Zombie Model Manipulation");
                self addOptSlider("Health", ::SetZombieHealth, Array("Custom", "Reset"));
                self addOptBool((GetDvarString("g_ai") == "0"), "Freeze", ::FreezeZombies);
                self addOptSlider("Movement", ::SetZombieRunSpeed, Array("Walk", "Run", "Sprint", "Super Sprint"));

                //The only map Knockdown isn't registered on is The Giant
                if(ReturnMapName() != "The Giant")
                    self addOptSlider("Knockdown", ::KnockdownZombies, Array("Front", "Back"));

                self addOpt("Prioritize", ::newMenu, "Prioritize Players");
                self addOpt("Animations", ::newMenu, "Zombie Animations");
                self addOptIncSlider("Animation Speed", ::SetZombieAnimationSpeed, 1, 1, 2, 0.5);
                self addOptBool(level.RemoveZombieEyes, "Remove Eyes", ::RemoveZombieEyes);
                self addOptBool((GetDvarVector("phys_gravity_dir") == (0, 0, -1)), "Bodies Float", ::BodiesFloat);
                self addOpt("Detach Heads", ::DetachZombieHeads);
                self addOptBool(level.ZombiesInvisibility, "Invisibility", ::ZombiesInvisibility);
                self addOpt("Death Effect", ::newMenu, "Zombie Death Effect");
                self addOpt("Damage Effect", ::newMenu, "Zombie Damage Effect");
                self addOptBool(level.ZombieDeathSounds, "Death Sounds", ::ZombieDeathSounds);
                self addOpt("Make Crawlers", ::ForceZombieCrawlers);
                self addOptBool(level.StackZombies, "Stack Zombies", ::StackZombies);
                self addOptBool(level.ZombieProjectileVomiting, "Projectile Vomit", ::ZombieProjectileVomiting);
                self addOptBool(level.ExplodingZombies, "Exploding Zombies", ::ExplodingZombies);
                self addOptBool(level.ZombieRagdoll, "Ragdoll After Death", ::ZombieRagdoll);
                self addOptBool(level.DisappearingZombies, "Disappearing Zombies", ::DisappearingZombies);
                self addOptBool(level.DisableZombieCollision, "Disable Player Collision", ::DisableZombieCollision);

                self addOpt(""); //Cleanup, not a zombie behaviour -- kept off the end on its own

                self addOptBool(level.AutoClearCorpses, "Auto Clear Corpses", ::AutoClearCorpses);
                self addOpt("Clear All Corpses", ::ServerClearCorpses);
            break;
        
        case "AI Spawner":
            if(!IsDefined(self.AISpawnLocation))
                self.AISpawnLocation = "Crosshairs";
            
            map = ReturnMapName();
            
            self addMenu("Spawner");
                //Spawning being on or off belongs with the spawn controls, not buried in the toggles
                self addOptBool((GetDvarString("ai_disableSpawn") == "1"), "Disable Spawning", ::DisableZombieSpawning);
                self addOptSlider("Spawn Location", ::AISpawnLocation, Array("Crosshairs", "Random", "Self"));
                self addOptIncSlider("Zombie", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnZombie);

                if(map != "Unknown")
                {
                    maps = Array("Shi No Numa", "The Giant", "Moon", "Kino Der Toten", "Der Eisendrache");

                    if(isInArray(maps, map))
                        self addOptIncSlider("Hellhound", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnDog);
                    
                    maps = Array("Shadows Of Evil", "Revelations", "Gorod Krovi");

                    if(isInArray(maps, map))
                    {
                        if(map != "Gorod Krovi")
                        {
                            self addOptIncSlider("Wasp", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnWasp);
                            self addOptIncSlider("Margwa", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnMargwa);

                            if(map == "Shadows Of Evil")
                                self addOptIncSlider("Civil Protector", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnCivilProtector);
                        }
                        
                        if(map != "Revelations")
                            self addOptIncSlider("Raps", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnRaps);
                    }

                    maps = Array("Origins", "Der Eisendrache", "Revelations");

                    if(isInArray(maps, map))
                        self addOptIncSlider("Mechz", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnMechz);
                    
                    if(map == "Gorod Krovi")
                    {
                        self addOptIncSlider("Sentinel Drone", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnSentinelDrone);
                        self addOptIncSlider("Mangler", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnMangler);
                    }

                    if(map == "Zetsubou No Shima" || map == "Revelations")
                    {
                        if(map == "Zetsubou No Shima")
                            self addOptIncSlider("Thrasher", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnThrasher);
                        
                        self addOptIncSlider("Spider", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnSpider);
                    }

                    if(map == "Revelations")
                        self addOptIncSlider("Fury", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnFury);
                    
                    if(map == "Kino Der Toten")
                        self addOptIncSlider("Nova Zombie", ::ServerSpawnAI, 1, 1, 10, 1, ::ServerSpawnNovaZombie);
                }

                //Same level-wide toggle as the one in Zombie Options, repeated here because it is
                //what you reach for straight after spawning something
                self addOpt("");
                self addOptBool(level.ZombiesToCrosshairsLoop, "Teleport To Crosshairs", ::ZombiesToCrosshairsLoop);
                self addOptSlider("Crosshairs Mode", ::SetZombiesToCrosshairsMode, Array("Lock", "Follow"));
                self SetSliderStart(ZombiesToCrosshairsMode());
            break;
        
        case "Prioritize Players":
            self addMenu(menu);
            
                foreach(player in level.players)
                    self addOptBool(player.AIPrioritizePlayer, CleanName(player getName()), ::AIPrioritizePlayer, player);
            break;
        
        case "Zombie Death Effect":
            self addMenu("Death Effect");
                self addOptBool(!IsDefined(level.ZombiesDeathFX), "Disable", ::SetZombiesDeathEffect, "");
                self addOpt("");

                for(a = 0; a < level.menuFX.size; a++)
                    self addOptBool((IsDefined(level.ZombiesDeathFX) && level.ZombiesDeathFX == level.menuFX[a]), CleanString(level.menuFX[a]), ::SetZombiesDeathEffect, level.menuFX[a]);
            break;

        case "Zombie Damage Effect":
            self addMenu("Damage Effect");
                self addOptBool(!IsDefined(level.ZombiesDamageFX), "Disable", ::SetZombiesDamageEffect, "");
                self addOpt("");

                for(a = 0; a < level.menuFX.size; a++)
                    self addOptBool((IsDefined(level.ZombiesDamageFX) && level.ZombiesDamageFX == level.menuFX[a]), CleanString(level.menuFX[a]), ::SetZombiesDamageEffect, level.menuFX[a]);
            break;
        
        case "Zombie Animations":

            //These are base animations that will work on every map
            anims = Array("ai_zombie_base_ad_attack_v1", "ai_zombie_base_ad_attack_v2", "ai_zombie_base_ad_attack_v3", "ai_zombie_base_ad_attack_v4", "ai_zombie_taunts_4");
            notifies = Array("attack_anim", "attack_anim", "attack_anim", "attack_anim", "taunt_anim");

            //These are the animations that are map specific
            if(ReturnMapName() == "Origins")
            {
                add_anims = Array("ai_zombie_mech_ft_burn_player", "ai_zombie_mech_exit", "ai_zombie_mech_exit_hover", "ai_zombie_mech_arrive");
                add_notifies = Array("flamethrower_anim", "zm_fly_out", "zm_fly_hover_finished", "zm_fly_in");
            }
            
            if(IsDefined(add_anims) && add_anims.size)
            {
                anims = ArrayCombine(anims, add_anims, 0, 1);
                notifies = ArrayCombine(notifies, add_notifies, 0, 1);
            }

            self addMenu("Animations");

                for(a = 0; a < anims.size; a++)
                    self addOpt(CleanString(anims[a]), ::ZombieAnimScript, anims[a], notifies[a]);
            break;
        
        case "Zombie Model Manipulation":
            self addMenu("Model Manipulation");
                
                if(IsDefined(level.menu_models) && level.menu_models.size)
                {
                    self addOptBool(!IsDefined(level.ZombieModel), "Disable", ::DisableZombieModel);
                    self addOpt("");

                    for(a = 0; a < level.menu_models.size; a++)
                        self addOptBool((IsDefined(level.ZombieModel) && level.ZombieModel == level.menu_models[a]), CleanString(level.menu_models[a]), ::SetZombieModel, level.menu_models[a]);
                }
            break;
    }
}

AIPrioritizePlayer(player)
{
    player endon("disconnect");
        
    player.AIPrioritizePlayer = BoolVar(player.AIPrioritizePlayer);
    
    if(Is_True(player.AIPrioritizePlayer))
    {
        if(Is_True(player.playerIgnoreMe))
            NoTarget(player);
        
        while(Is_True(player.AIPrioritizePlayer))
        {
            if(!Is_True(player.b_is_designated_target))
                player.b_is_designated_target = true;
            
            wait 0.1;
        }
    }
    else
    {
        player.b_is_designated_target = false;
    }
}

SetZombiesDeathEffect(effect)
{
    if(!IsDefined(effect) || !IsString(effect) || effect == "" || IsDefined(level.ZombiesDeathFX) && level.ZombiesDeathFX == effect)
        level.ZombiesDeathFX = undefined;
    else
        level.ZombiesDeathFX = effect;
}

SetZombiesDamageEffect(effect)
{
    if(!IsDefined(effect) || !IsString(effect) || effect == "" || IsDefined(level.ZombiesDamageFX) && level.ZombiesDamageFX == effect)
        level.ZombiesDamageFX = undefined;
    else
        level.ZombiesDamageFX = effect;
}

ZombieAnimScript(anm, ntfy)
{
    zombies = GetAITeamArray(level.zombie_team);

    for(a = 0; a < zombies.size; a++)
    {
        if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]))
            continue;
        
        zombies[a] StopAnimScripted(0);
        zombies[a] AnimScripted(ntfy, zombies[a].origin, zombies[a].angles, anm);
    }
}

SetZombieModel(model)
{
    if(IsDefined(level.ZombieModel) && model != level.ZombieModel || !IsDefined(level.ZombieModel))
    {
        level.ZombieModel = model;
        zombies = GetAITeamArray(level.zombie_team);

        if(IsDefined(zombies) && zombies.size)
        {
            foreach(zombie in zombies)
            {
                if(IsDefined(zombie) && IsAlive(zombie) && zombie.model != level.ZombieModel)
                {
                    if(!IsDefined(zombie.savedModel))
                        zombie.savedModel = zombie.model;
                    
                    zombie SetModel(level.ZombieModel);
                }
            }
        }

        spawner::add_archetype_spawn_function("zombie", ::SetZombieSpawnModel);
    }
    else
    {
        DisableZombieModel();
    }
}

SetZombieSpawnModel()
{
    while(!IsAlive(self))
        wait 0.1;
    
    self.savedModel = self.model;

    if(IsDefined(level.ZombieModel))
        self SetModel(level.ZombieModel);
}

DisableZombieModel()
{
    level.ZombieModel = undefined;
    spawner::remove_global_spawn_function("zombie", ::SetZombieSpawnModel);
    zombies = GetAITeamArray(level.zombie_team);

    if(IsDefined(zombies) && zombies.size)
    {
        foreach(zombie in zombies)
        {
            if(IsDefined(zombie) && IsAlive(zombie) && IsDefined(zombie.savedModel))
                zombie SetModel(zombie.savedModel);
        }
    }
}

ZombieGibBone(bone)
{
    zombies = GetAITeamArray(level.zombie_team);

    for(a = 0; a < zombies.size; a++)
    {
        if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]))
            continue;
        
        switch(bone)
        {
            case "Random":
                switch(RandomInt(5))
                {
                    case 0:
                        zombies[a] thread zombie_utility::zombie_head_gib();
                        break;
                    
                    case 1:
                        thread gibserverutils::gibrightleg(zombies[a]);
                        break;
                    
                    case 2:
                        thread gibserverutils::gibleftleg(zombies[a]);
                        break;
                    
                    case 3:
                        thread gibserverutils::gibrightarm(zombies[a]);
                        break;
                    
                    case 4:
                        thread gibserverutils::gibleftarm(zombies[a]);
                        break;
                    
                    default:
                        zombies[a] thread zombie_utility::zombie_head_gib();
                        break;
                }
                break;
            
            case "Head":
                zombies[a] thread zombie_utility::zombie_head_gib();
                break;
            
            case "Right Leg":
                thread gibserverutils::gibrightleg(zombies[a]);
                break;
            
            case "Left Leg":
                thread gibserverutils::gibleftleg(zombies[a]);
                break;
            
            case "Right Arm":
                thread gibserverutils::gibrightarm(zombies[a]);
                break;
            
            case "Left Arm":
                thread gibserverutils::gibleftarm(zombies[a]);
                break;
            
            default:
                zombies[a] thread zombie_utility::zombie_head_gib();
                break;
        }
    }
}

KillZombies(type = "Death")
{
    zombies = GetAITeamArray(level.zombie_team);

    for(a = 0; a < zombies.size; a++)
    {
        if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]))
            continue;
        
        switch(type)
        {
            case "Death":
                zombies[a] DoDamage((zombies[a].health + 666), zombies[a].origin);
                break;
            
            case "Head Gib":
                zombies[a] thread ZombieHeadGib();
                break;
            
            case "Flame":
                zombies[a] thread zombie_death::flame_death_fx();

                if(IsDefined(zombies[a]) && IsAlive(zombies[a]))
                    zombies[a] DoDamage((zombies[a].health + 666), zombies[a].origin);
                break;
            
            case "Delete":
                zombies[a] Delete();
                break;
            
            default:
                break;
        }
    }
}

ZombieHeadGib()
{
    if(!IsDefined(self) || !IsAlive(self))
        return;

    self endon("death");

    self clientfield::set("zm_bgb_mind_ray_fx", 1);
    wait RandomFloatRange(0.65, 2.5);

    self clientfield::set("zm_bgb_mind_pop_fx", 1);
    self PlaySoundOnTag("zmb_bgb_mindblown_pop", "tag_eye");
    self zombie_utility::zombie_head_gib();
    wait 0.1;

    if(IsDefined(self) && IsAlive(self))
        self DoDamage((self.health + 666), self.origin);
}

SetZombieHealth(type)
{
    switch(type)
    {
        case "Custom":
            self thread NumberPad(::SetZombieSpawnHealth);
            break;
        
        case "Reset":
            spawner::remove_global_spawn_function("zombie", ::EditZombieHealth);
            level SetZombieHealth1(GetZombieHealthFromRound(level.round_number));
            break;
        
        default:
            break;
    }
}

SetZombieSpawnHealth(health)
{
    spawner::remove_global_spawn_function("zombie", ::EditZombieHealth);
    wait 0.1;

    zombies = GetAITeamArray(level.zombie_team);
    
    for(a = 0; a < zombies.size; a++)
    {
        if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]) || IsDefined(zombies[a].maxhealth) && zombies[a].maxhealth == health)
            continue;
        
        zombies[a] thread EditZombieHealth(health);
    }

    //This will only apply to zombies that haven't spawned yet. The code above, will set the health of zombies that have already been spawned
    spawner::add_archetype_spawn_function("zombie", ::EditZombieHealth, health);
}

EditZombieHealth(health)
{
    while(!IsDefined(self.maxhealth) && IsDefined(self) && IsAlive(self))
        wait 0.1;
    
    if(IsDefined(self) && IsAlive(self))
    {
        self.maxhealth = health;
        self.health = health;
    }
}

GetZombieHealthFromRound(round_number)
{
    zombie_health = level.zombie_vars["zombie_health_start"];

    for(a = 2; a <= round_number; a++)
    {
        if(a >= 10)
        {
            old_health = zombie_health;
            zombie_health = zombie_health + (Int(zombie_health * level.zombie_vars["zombie_health_increase_multiplier"]));

            if(zombie_health < old_health)
                return old_health;
        }
        else
        {
            zombie_health = Int(zombie_health + level.zombie_vars["zombie_health_increase"]);
        }
    }

    return zombie_health;
}

SetZombieHealth1(health)
{
    level.zombie_health = health;
    zombies = GetAITeamArray(level.zombie_team);
    
    for(a = 0; a < zombies.size; a++)
    {
        if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]) || IsDefined(zombies[a].maxhealth) && zombies[a].maxhealth == health)
            continue;
        
        zombies[a].maxhealth = health;
        zombies[a].health = zombies[a].maxhealth;
    }
}

SetZombieRunSpeed(speed)
{
    speed = ToLower(speed);

    if(speed == "super sprint")
        speed = "super_sprint";

    zombies = GetAITeamArray(level.zombie_team);

    for(a = 0; a < zombies.size; a++)
    {
        if(IsDefined(zombies[a]) && IsAlive(zombies[a]))
            zombies[a] zombie_utility::set_zombie_run_cycle(speed);
    }
}

KnockdownZombies(dir)
{
    switch(dir)
    {
        case "Back":
            knockDir = "front";
            upDir = "getup_back";
            break;
        
        case "Front":
            knockDir = "back";
            upDir = "getup_belly";
            break;
    }

    if(!IsDefined(knockDir) || !IsDefined(upDir))
        return;

    zombies = GetAITeamArray(level.zombie_team);
    
    foreach(zombie in zombies)
    {
        if(!IsDefined(zombie) || !IsAlive(zombie) || zombie.missinglegs || Is_True(zombie.knockdown))
            continue;
        
        zombie.knockdown = 1;
        zombie.knockdown_direction = knockDir;
        zombie.getup_direction = upDir;
        zombie.knockdown_type = "knockdown_shoved";

        BlackBoardAttribute(zombie, "_knockdown_direction", zombie.knockdown_direction);
        BlackBoardAttribute(zombie, "_knockdown_type", zombie.knockdown_type);
        BlackBoardAttribute(zombie, "_getup_direction", zombie.getup_direction);
    }
}

PushZombies(dir)
{
    zombies = GetAITeamArray(level.zombie_team);
    
    foreach(zombie in zombies)
    {
        if(!IsDefined(zombie) || !IsAlive(zombie) || zombie.missinglegs || Is_True(zombie.pushed))
            continue;
        
        zombie.pushed = 1;
        zombie.push_direction = ToLower(dir);

        BlackBoardAttribute(zombie, "_push_direction", zombie.push_direction);
    }
}

BlackBoardAttribute(entity, attributename, attributevalue)
{
    if(!IsDefined(entity) || !IsDefined(entity.__blackboard))
        return;
    
    if(IsDefined(entity.__blackboard[attributename]))
    {
        if(!IsDefined(attributevalue) && IsFunctionPtr(entity.__blackboard[attributename]))
            return;
    }

    entity.__blackboard[attributename] = attributevalue;
}

//The one place that decides whether a zombie is safe to touch. Four features were each carrying
//their own version of this -- one complete, one partial, two with none at all -- and the incomplete
//ones are the ones that showed up in crash dumps.
//
//IsAlive alone is not enough. A zombie that has been handed to a death path still reports alive for
//a frame or two while stock tears it down, and calling into it during that window is what produces
//a write to a freed actor. The extra terms below are the flags stock itself sets on the way out:
//
//  health <= 0            -- dying, IsAlive has simply not caught up yet
//  thundergun_death       -- _zm_weap_thundergun has claimed it and will ragdoll it itself
//  dont_die_on_me         -- something is mid-teardown and asked to be left alone
//  a.nodeath              -- the animscript is running a custom death
CanTouchZombie(zombie)
{
    if(!IsDefined(zombie) || !IsAlive(zombie) || !IsActor(zombie))
        return false;

    if(!IsDefined(zombie.health) || zombie.health <= 0)
        return false;

    if(Is_True(zombie.thundergun_death) || Is_True(zombie.dont_die_on_me))
        return false;

    if(IsDefined(zombie.a) && Is_True(zombie.a.nodeath))
        return false;

    //STILL IN THE SPAWN HANDOFF. This is the term the previous guards were missing, and it is the
    //one that matters most -- a zombie in this window passes every test above.
    //
    //Read _zm_utility.gsc move_zombie_spawn_location, which every zombie on every map goes through:
    //
    //    self.anchor = spawn("script_origin", self.origin);
    //    self linkto(self.anchor);                       <-- the ACTOR is now a linked CHILD
    //    self.anchor thread anchor_delete_failsafe(self);
    //    self ghost();
    //    self.anchor moveto(spot.origin, 0.05);
    //    self.anchor waittill("movedone");
    //    ... optional rotateto 0.05 + waittill "rotatedone"
    //    self unlink();
    //    self.anchor delete();
    //
    //For 0.05 to 0.10 seconds the zombie is alive, an actor, at full health, carrying none of the
    //death flags above -- and LINKED to a parent that is moving it. ForceTeleporting it in that
    //window drags the child out from under its parent, which is a state stock never produces:
    //stock's only move of a linked actor moves the ANCHOR, never the child.
    //
    //And anchor_delete_failsafe is:
    //
    //    ai_zombie endon("risen"); ai_zombie waittill("death"); self delete();
    //
    //so a zombie killed inside that window has its parent freed while the link still exists. A
    //Thundergun into a one-point pile kills the whole horde in a single frame, which at a high round
    //-- where the spawn cadence is at its floor and there is almost always someone mid-handoff --
    //is how you reliably catch one. That is a freed-parent dereference on the next entity-link
    //update, which fits the dumps: a WRITE to address zero at one fixed instruction, every time.
    //
    //Being straight about it: the mechanism above is read from stock and the defect is real, but it
    //is NOT proven to be the crash. Force-teleporting a linked, ghosted actor is wrong regardless.
    if(IsDefined(zombie.anchor))
        return false;

    //Same idea for the rise animation -- _zm_spawner.gsc holds in_the_ground across the whole
    //climb-out, and stock itself tests this flag before acting on a zombie.
    if(Is_True(zombie.in_the_ground))
        return false;

    return true;
}

//Snaps a destination onto the navmesh, and refuses it if there is none nearby.
//
//The crosshair trace returns a raw world surface -- a wall, a ceiling, a prop, the sky. Stock never
//puts an actor on a point it has not validated; where it has to move one it re-snaps with
//GetClosestPointOnNavMesh and checks the result is defined before using it. Teleporting a horde into
//geometry leaves actors that cannot path, which is its own bug even setting the crash aside.
SafeAIDestination(point)
{
    if(!IsDefined(point) || !IsVec(point))
        return undefined;

    if(IsPointOnNavMesh(point))
        return point;

    //256 units of search radius, 30 of height tolerance -- the same numbers the AI spawner here
    //already uses for exactly this.
    snapped = GetClosestPointOnNavMesh(point, 256, 30);

    if(!IsDefined(snapped) || !IsVec(snapped))
        return undefined;

    return snapped;
}

TeleportZombies(loc)
{
    origin = (IsString(loc) && loc == "Crosshairs") ? self TraceBullet() : self.origin;

    //Validated before anything is moved onto it -- see SafeAIDestination
    origin = SafeAIDestination(origin);

    if(!IsDefined(origin))
        return self iPrintlnBold("^1ERROR: ^7No Valid Ground There");

    zombies = GetAITeamArray(level.zombie_team);

    for(a = 0; a < zombies.size; a++)
    {
        if(!CanTouchZombie(zombies[a]))
            continue;

        zombies[a] StopAnimScripted(0);

        //Re-tested between the two calls. StopAnimScripted can retire a zombie that was fine a
        //moment ago, and ForceTeleport on that entity is the exact crash this guards.
        if(!CanTouchZombie(zombies[a]))
            continue;

        zombies[a] ForceTeleport(origin);
        zombies[a].find_flesh_struct_string = "find_flesh";
        zombies[a].ai_state = "find_flesh";
        zombies[a] notify("zombie_custom_think_done", "find_flesh");
    }
}

SetZombieAnimationSpeed(rate)
{
    spawner::remove_global_spawn_function("zombie", ::ZombieAnimationWait);
    zombies = GetAITeamArray(level.zombie_team);

    if(IsDefined(zombies) && zombies.size)
    {
        for(a = 0; a < zombies.size; a++)
        {
            if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]))
                continue;
            
            if(rate != 1)
                zombies[a] thread ZombieAnimationWait(rate);
            else
                zombies[a] ASMSetAnimationRate(rate);
        }
    }

    if(rate != 1)
        spawner::add_archetype_spawn_function("zombie", ::ZombieAnimationWait, rate);
}

ZombieAnimationWait(rate)
{
    while(!CanControl(self) && IsAlive(self))
        wait 0.1;
    
    if(IsDefined(self) && IsAlive(self))
        self ASMSetAnimationRate(rate);
}

ZombiesToCrosshairsLoop()
{
    level.ZombiesToCrosshairsLoop = BoolVar(level.ZombiesToCrosshairsLoop);

    if(Is_True(level.ZombiesToCrosshairsLoop))
    {
        self endon("disconnect");


        //Cleared here so each fresh enable re-traces. Reading an unassigned local is an error in
        //GSC, so this is required rather than tidiness.
        lockPoint = undefined;
        while(Is_True(level.ZombiesToCrosshairsLoop))
        {
            //This was missing entirely, and reading an unassigned local is a runtime error in GSC --
            //so "moved++" below killed the thread on the very first zombie it touched. The feature
            //therefore moved exactly one zombie and stopped, and the 24-per-tick cap it guards has
            //never once executed.
            //
            //Inside the loop, not at function entry: the cap is a per-tick budget, and a single init
            //would leave it stuck at 24 after the first busy tick and skip every zombie thereafter.
            moved = 0;

            //Lock holds them where they first landed; Follow drags them along as you look around.
            //
            //Lock traces ONCE, when the toggle goes on, and keeps using that point -- so zombies that
            //spawn later still get pulled to the same spot rather than to wherever you happen to be
            //looking, which is what makes it a pile rather than a leash.
            if(ZombiesToCrosshairsMode() == "Follow" || !IsDefined(lockPoint))
                lockPoint = self TraceBullet();

            origin = SafeAIDestination(lockPoint);

            //No navmesh under the crosshair this tick. Skip the tick rather than piling the horde
            //into geometry -- and clear the lock so the next trace can find somewhere real.
            if(!IsDefined(origin))
            {
                if(ZombiesToCrosshairsMode() != "Follow")
                    lockPoint = undefined;

                wait 0.05;
                continue;
            }

            zombies = GetAITeamArray(level.zombie_team);

            for(a = 0; a < zombies.size; a++)
            {
                //DO NOT TOUCH A ZOMBIE THAT IS ALREADY DYING. This is the crash guard, and it now
                //lives in CanTouchZombie so every feature that reaches into a zombie shares it.
                //
                //Why it matters most here: a pile of zombies sitting on one point means a single
                //Thundergun shot catches every one of them inside its fling radius, so the game hands
                //them all to its ragdoll path in the same frame. Force-teleporting and stopping the
                //animation of an actor whose physics has just been swapped to a ragdoll is writing to
                //something the engine is in the middle of tearing down -- and the dump for that is a
                //WRITE to address zero, not the clean out-of-entities error a leak gives.
                if(!CanTouchZombie(zombies[a]))
                    continue;

                zombies[a] StopAnimScripted(0);

                //Re-checked between the two calls, which is not paranoia. StopAnimScripted ends a
                //running animscript, and that can run notify handlers -- a death script among them --
                //so the actor can be gone by the time the next line executes even though nothing
                //waited in between.
                if(!CanTouchZombie(zombies[a]))
                    continue;

                zombies[a] ForceTeleport(origin);

                moved++;

                //Capped per tick. At round 49 a horde is well over a hundred actors, and moving every
                //one of them inside a single frame is a lot of physics to ask for at once -- which is
                //the state the crash reproduces in. The rest arrive on the next tick 0.05s later, so
                //it still looks instant.
                if(moved >= 24)
                    break;
            }

            wait 0.05;
        }
    }
}

DisableZombieCollision()
{
    level.DisableZombieCollision = BoolVar(level.DisableZombieCollision);
    zombies = GetAITeamArray(level.zombie_team);

    if(Is_True(level.DisableZombieCollision))
        spawner::add_archetype_spawn_function("zombie", ::DisableZombieSpawnCollision);
    else
        spawner::remove_global_spawn_function("zombie", ::DisableZombieSpawnCollision);

    for(a = 0; a < zombies.size; a++)
    {
        if(IsDefined(zombies[a]) && IsAlive(zombies[a]))
            zombies[a] SetPlayerCollision(!Is_True(level.DisableZombieCollision));
    }
}

DisableZombieSpawnCollision()
{
    while(!IsAlive(self))
        wait 0.1;
    
    self SetPlayerCollision(0);
}

DisableZombieSpawning()
{
    SetDvar("ai_disableSpawn", (GetDvarString("ai_disableSpawn") == "0") ? "1" : "0");
    KillZombies("Head Gib");
}

DisableZombiePush()
{
    level.DisableZombiePush = BoolVar(level.DisableZombiePush);

    if(Is_True(level.DisableZombiePush))
    {
        while(Is_True(level.DisableZombiePush))
        {
            foreach(player in level.players)
                player SetClientPlayerPushAmount(0);

            wait 0.1;
        }
    }
    else
    {
        foreach(player in level.players)
            player SetClientPlayerPushAmount(1);
    }
}

//Nova 6 crawlers (quad zombies) can't be stopped at the source without reaching into each map's own
//round spawn tables, which differ per map and are picked from every round. They're culled as they
//appear instead -- KILLED, not deleted, so the round's own "all zombies down" count still decrements
//and the round can end normally. Deleting them would hang the round.
//
//QuadSetup (Functions/aispawner.gsc) is what stamps animname on these, so that is what identifies
//one. Zombies the menu spawns on purpose from Spawn AI are culled too, which is the honest reading
//of a switch labelled "disable".
DisableNovaZombies()
{
    level.DisableNovaZombies = BoolVar(level.DisableNovaZombies);

    if(Is_True(level.DisableNovaZombies))
        level thread NovaZombieCuller();
}

NovaZombieCuller()
{
    level endon("game_ended");

    while(Is_True(level.DisableNovaZombies))
    {
        zombies = GetAITeamArray(level.zombie_team);

        for(a = 0; a < zombies.size; a++)
        {
            if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]))
                continue;

            if(!IsDefined(zombies[a].animname) || zombies[a].animname != "quad_zombie")
                continue;

            zombies[a] DoDamage((zombies[a].health + 666), zombies[a].origin);
        }

        wait 0.5;
    }
}

ZombiesInvisibility()
{
    level.ZombiesInvisibility = BoolVar(level.ZombiesInvisibility);

    if(Is_True(level.ZombiesInvisibility))
    {
        while(Is_True(level.ZombiesInvisibility))
        {
            zombies = GetAITeamArray(level.zombie_team);

            for(a = 0; a < zombies.size; a++)
            {
                if(IsDefined(zombies[a]) && IsAlive(zombies[a]))
                    zombies[a] Hide();
            }

            wait 0.5;
        }
    }
    else
    {
        zombies = GetAITeamArray(level.zombie_team);

        for(a = 0; a < zombies.size; a++)
        {
            if(IsDefined(zombies[a]) && IsAlive(zombies[a]))
                zombies[a] Show();
        }
    }
}

FreezeZombies()
{
    SetDvar("g_ai", (GetDvarString("g_ai") == "1") ? "0" : "1");
}

ZombieDeathSounds()
{
    level.ZombieDeathSounds = BoolVar(level.ZombieDeathSounds);
    zombies = GetAITeamArray(level.zombie_team);

    if(Is_True(level.ZombieDeathSounds))
        spawner::add_archetype_spawn_function("zombie", ::ZombieDeathSound);
    else
        spawner::remove_global_spawn_function("zombie", ::ZombieDeathSound);
    
    for(a = 0; a < zombies.size; a++)
    {
        if(IsDefined(zombies[a]) && IsAlive(zombies[a]))
            zombies[a].bgb_tone_death = Is_True(level.ZombieDeathSounds) ? true : undefined;
    }
}

ZombieDeathSound()
{
    if(!IsDefined(self))
        return;
    
    self.bgb_tone_death = true;
}

ZombieProjectileVomiting()
{
    level.ZombieProjectileVomiting = BoolVar(level.ZombieProjectileVomiting);

    while(Is_True(level.ZombieProjectileVomiting))
    {
        zombies = GetAITeamArray(level.zombie_team);

        for(a = 0; a < zombies.size; a++)
        {
            if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]) || Is_True(zombies[a].ProjectileVomit))
                continue;
            
            zombies[a] thread ZombieProjectileVomit();
        }

        wait 0.1;
    }
}

ZombieProjectileVomit()
{
    if(!IsDefined(self) || !IsAlive(self) || Is_True(self.ProjectileVomit))
        return;
    
    self endon("death");
    
    self.ProjectileVomit = true;
    self clientfield::increment("projectile_vomit", 1);
    wait 6;

    if(Is_True(self.ProjectileVomit))
        self.ProjectileVomit = BoolVar(self.ProjectileVomit);
}

DisappearingZombies()
{
    level.DisappearingZombies = BoolVar(level.DisappearingZombies);
    zombies = GetAITeamArray(level.zombie_team);

    if(Is_True(level.DisappearingZombies))
    {
        spawner::add_archetype_spawn_function("zombie", ::ZombieSpawnDisappearingZombie);
    }
    else
    {
        spawner::remove_global_spawn_function("zombie", ::ZombieSpawnDisappearingZombie);
        level notify("EndDisappearingZombies");
    }

    for(a = 0; a < zombies.size; a++)
    {
        if(IsDefined(zombies[a]) && IsAlive(zombies[a]))
        {
            if(Is_True(level.DisappearingZombies))
            {
                zombies[a] thread DisappearingZombie();
            }
            else
            {
                if(Is_True(zombies[a].disappearing))
                    zombies[a].disappearing = BoolVar(zombies[a].disappearing);

                if(!Is_True(level.ZombiesInvisibility))
                    zombies[a] Show();
                else
                    zombies[a] Hide();
            }
        }
    }
}

ZombieSpawnDisappearingZombie()
{
    while(!IsAlive(self))
        wait 0.1;
    
    self thread DisappearingZombie();
}

DisappearingZombie()
{
    if(Is_True(self.disappearing))
        return;
    self.disappearing = true;

    if(!IsDefined(self) || !IsAlive(self))
        return;
    
    level endon("EndDisappearingZombies");
    
    while(IsDefined(self) && IsAlive(self))
    {
        self Hide();
        wait RandomFloatRange(1, 5);

        if(IsDefined(self) && IsAlive(self))
            self Show();
        
        wait RandomFloatRange(1, 5);
    }
}

ExplodingZombies()
{
    level.ExplodingZombies = BoolVar(level.ExplodingZombies);

    if(Is_True(level.ExplodingZombies))
    {
        while(Is_True(level.ExplodingZombies))
        {
            zombies = GetAITeamArray(level.zombie_team);

            for(a = 0; a < zombies.size; a++)
            {
                if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]) || Is_True(zombies[a].explodingzombie))
                    continue;
                
                zombies[a].explodingzombie = true;
                zombies[a] clientfield::set("arch_actor_fire_fx", 1);
                zombies[a] thread ZombieBurnPlayers();
            }
            
            wait 0.01;
        }
    }
    else
    {
        zombies = GetAITeamArray(level.zombie_team);

        for(a = 0; a < zombies.size; a++)
        {
            if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]) || !Is_True(zombies[a].explodingzombie))
                continue;
            
            zombies[a] clientfield::set("arch_actor_fire_fx", 0);
            zombies[a].explodingzombie = BoolVar(zombies[a].explodingzombie);

            if(Is_True(zombies[a].burnplayers))
                zombies[a].burnplayers = BoolVar(zombies[a].burnplayers);
        }
    }
}

ZombieBurnPlayers()
{
    if(Is_True(self.burnplayers))
        return;
    self.burnplayers = true;

    self endon("death");

    while(IsAlive(self) && Is_True(level.ExplodingZombies))
    {
        foreach(player in GetPlayers())
        {
            if(DistanceSquared(player.origin, self.origin) <= 9216 && !Is_True(player.is_burning) && zombie_utility::is_player_valid(player, 0))
                player function_3389e2f3(self);
        }

        wait 0.1;
    }
}

ZombieRagdoll()
{
    level.ZombieRagdoll = BoolVar(level.ZombieRagdoll);
}

StackZombies()
{
    level endon("EndStackZombies");
    
    level.StackZombies = BoolVar(level.StackZombies);

    if(Is_True(level.StackZombies))
    {
        while(Is_True(level.StackZombies))
        {
            zombies = GetAITeamArray(level.zombie_team);

            for(a = 0; a < zombies.size; a++)
            {
                if(!CanControl(zombies[a]) || Is_True(zombies[a].stacked))
                    continue;
                
                tag = "tag_origin"; //Had to choose a tag that doesn't move/rotate
                tagCheck = zombies[a] GetTagOrigin(tag); //Gonna be used to make sure it's a valid tag for the ai
                offset = (0, 0, 70); //(x, y, z) offset for the given tag

                if(!IsDefined(tagCheck))
                {
                    tag = "tag_body"; //Backup tag for ai that don't have the default tag given
                    tagCheck = zombies[a] GetTagOrigin(tag);
                }

                if(!IsDefined(tagCheck)) //If the backup tag can't be used for the AI, then it will be skipped
                    continue;
                
                bottom = zombies[a];
                top = undefined;

                for(b = 0; b < zombies.size; b++)
                {
                    if(!CanControl(zombies[b]) || Is_True(zombies[b].stacked) || IsDefined(zombies[b]) && zombies[b] == bottom)
                        continue;
                    
                    top = zombies[b];
                    break;
                }

                if(IsDefined(bottom) && IsDefined(top))
                {
                    top LinkTo(bottom, tag, offset);
                    bottom thread StackedZombieWatcher(top);

                    top.stacked = true;
                    bottom.stacked = true;
                }
            }

            wait 1;
        }
    }
    else
    {
        zombies = GetAITeamArray(level.zombie_team);

        for(a = 0; a < zombies.size; a++)
        {
            if(!IsDefined(zombies[a]) || !IsAlive(zombies[a]) || !Is_True(zombies[a].stacked))
                continue;
            
            zombies[a] Unlink();

            if(Is_True(zombies[a].stacked))
                zombies[a].stacked = BoolVar(zombies[a].stacked);
        }

        level notify("EndStackZombies");
    }
}

StackedZombieWatcher(top)
{
    if(!IsDefined(self) || !IsAlive(self) || !IsDefined(top) || !IsAlive(top))
        return;
    
    level endon("EndStackZombies");
    top endon("death");

    self waittill("death");

    if(IsDefined(top) && IsAlive(top))
    {
        top Unlink();

        if(Is_True(top.stacked))
            top.stacked = BoolVar(top.stacked);
    }
}

RemoveZombieEyes()
{
    level.RemoveZombieEyes = BoolVar(level.RemoveZombieEyes);
    zombies = GetAITeamArray(level.zombie_team);

    if(Is_True(level.RemoveZombieEyes))
    {
        spawner::add_archetype_spawn_function("zombie", ::ZombieSpawnNoEyes);

        foreach(zombie in zombies)
        {
            if(!IsDefined(zombie) || !IsAlive(zombie) || Is_True(zombie.no_eye_glow))
                continue;
            
            zombie clientfield::set("zombie_has_eyes", 0);
            zombie.no_eye_glow = true;
        }
    }
    else
    {
        spawner::remove_global_spawn_function("zombie", ::ZombieSpawnNoEyes);

        foreach(zombie in zombies)
        {
            if(!IsDefined(zombie) || !IsAlive(zombie) || !Is_True(zombie.no_eye_glow))
                continue;
            
            zombie clientfield::set("zombie_has_eyes", 1);
            zombie.no_eye_glow = false;
        }
    }
}

ZombieSpawnNoEyes()
{
    if(Is_True(self.no_eye_glow))
        return;
    
    self clientfield::set("zombie_has_eyes", 0);
    self.no_eye_glow = true;
}

BodiesFloat()
{
    SetDvar("phys_gravity_dir", ((GetDvarVector("phys_gravity_dir") == (0, 0, -1)) ? (0, 0, 1) : (0, 0, -1)));
}

ForceZombieCrawlers()
{
    zombies = GetAITeamArray(level.zombie_team);

    for(a = 0; a < zombies.size; a++)
    {
        if(IsDefined(zombies[a]) && IsAlive(zombies[a]))
            zombies[a] zombie_utility::makezombiecrawler(true);
    }
}

DetachZombieHeads()
{
    zombies = GetAITeamArray(level.zombie_team);
    
    for(a = 0; a < zombies.size; a++)
    {
        if(IsDefined(zombies[a]) && IsAlive(zombies[a]))
            zombies[a] DetachAll();
    }
}

ServerClearCorpses()
{
    corpse_array = GetCorpseArray();

    if(IsDefined(corpse_array) && corpse_array.size)
    {
        for(a = 0; a < corpse_array.size; a++)
        {
            if(IsDefined(corpse_array[a]))
                corpse_array[a] Delete();
        }
    }
}

//Sweeps corpses continuously instead of waiting to be asked.
//
//What it is for: corpses are real entities and they count against the engine's entity budget. Stock
//keeps a rolling number of them and retires the oldest, which is fine at round 20 and much less fine
//at round 130 when a single Thundergun shot can retire thirty at once. Clearing them as they appear
//keeps that number near zero, which buys headroom for everything else the map wants to spawn.
//
//What it is NOT: this is not a fix for a specific crash, and it should not be sold as one. It lowers
//how close the entity count runs to its ceiling. If a crash has some other cause, this will not stop
//it. It is worth having on its own terms.
//
//Cost, stated plainly: you lose the bodies. No corpse piles, and any mod that acts on a corpse after
//death -- ragdolls settling, Bodies Float, Detach Heads on an already-dead zombie -- has nothing left
//to act on. That is the trade, which is why it is a toggle and not a default.
AutoClearCorpses()
{
    level.AutoClearCorpses = BoolVar(level.AutoClearCorpses);

    if(!Is_True(level.AutoClearCorpses))
        return self iPrintlnBold("Auto Clear Corpses: ^1Off");

    self iPrintlnBold("Auto Clear Corpses: ^2On");
    level thread AutoClearCorpsesLoop();
}

AutoClearCorpsesLoop()
{
    level endon("game_ended");
    level notify("EndAutoClearCorpsesLoop");
    level endon("EndAutoClearCorpsesLoop");

    while(Is_True(level.AutoClearCorpses))
    {
        corpses = GetCorpseArray();

        if(IsDefined(corpses) && corpses.size)
        {
            for(a = 0; a < corpses.size; a++)
            {
                if(IsDefined(corpses[a]))
                    corpses[a] Delete();
            }
        }

        //Every frame rather than on a timer. A corpse that exists for one frame is a corpse that was
        //never in the way, and GetCorpseArray on an empty list is close to free -- which is what this
        //call is almost every tick once the backlog is gone.
        wait 0.05;
    }
}
//Lock by default, because that is what this option did originally and what it is actually useful for --
//gathering a horde into one place. Follow was an accident of re-tracing every tick to fix a different
//complaint, and it turns the option into a leash instead of a magnet.
ZombiesToCrosshairsMode()
{
    if(!IsDefined(level.ZombiesToCrosshairsMode))
        return "Lock";

    return level.ZombiesToCrosshairsMode;
}

SetZombiesToCrosshairsMode(mode)
{
    if(!IsDefined(mode))
        return;

    level.ZombiesToCrosshairsMode = mode;

    //Cleared so a mode change re-traces immediately rather than waiting for the toggle to be cycled.
    //Switching to Lock while it is running should pin them where you are looking NOW.
    level notify("ZombiesToCrosshairsModeChanged");
}
