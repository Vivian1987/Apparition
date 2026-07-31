PopulatePowerupMenu(menu)
{
    switch(menu)
    {
        case "Power-Up Menu":
            if(!IsDefined(self.PowerUpSpawnLocation))
                self.PowerUpSpawnLocation = "Crosshairs";
            
            powerups = GetArrayKeys(level.zombie_include_powerups);
            
            self addMenu(menu);
                
                if(IsDefined(powerups) && powerups.size)
                {
                    self addOpt("Edit Power-Ups", ::newMenu, "Edit Power-Ups"); //Which ones drop, moved here from Server Tweakables
                    self addOptSlider("Spawn Location", ::PowerUpSpawnLocation, Array("Crosshairs", "Self"));
                    self addOptBool(level.IncreasedDropRate, "Increased Power-Up Drop Rate", ::ToggleIncreasedDropRate);
                    self addOptBool(level.NoFullPerkLaugh, "No Laugh When Fully Perked", ::NoFullPerkLaugh);
                    self addOptBool(level.RainingPowerUps, "Raining Power-Ups", ::RainingPowerUps);
                    //Moved here from Fun Scripts -- it belongs with the power-ups. Applies to whoever
                    //opened the menu; it was a per-player option before, and nothing else on this page is.
                    self addOptSlider("Shoot Power-Ups(All Players)", ::AllPlayersShootPowerUps, Array("Disable", "Drop", "Apply Physics"));
                    self addOpt("Reign Drops", zm_bgb_reign_drops::activation);
                    self addOpt("");

                    for(a = 0; a < powerups.size; a++)
                    {
                        if(IsDefined(powerups[a]))
                            self addOpt(ReturnPowerupName(powerups[a]), ::SpawnPowerUp, powerups[a]);
                    }
                }
            break;
    }
}

//Zombie cash on by default. The points drops are registered on most maps but set to never drop, so
//they never appear in normal play unless something switches them on. Everything here is a plain
//menu toggle underneath, so Edit Power-Ups can turn them straight back off.
EnableDefaultPowerUps()
{
    level flag::wait_till("initial_blackscreen_passed");

    if(!IsDefined(level.zombie_powerups))
        return;

    defaults = Array("bonus_points_player", "bonus_points_team");

    for(a = 0; a < defaults.size; a++)
    {
        //Kept out of a nested subscript on purpose -- the bundled compiler chokes on those
        name = defaults[a];

        if(!IsDefined(level.zombie_powerups[name]))
            continue;

        level.zombie_powerups[name].func_should_drop_with_regular_powerups = zm_powerups::func_should_always_drop;
    }

    //On by default. Waited for the blackscreen above, so the alias it snapshots is the real one.
    if(!IsDefined(level.NoFullPerkLaugh))
        level NoFullPerkLaugh();
}

//Picking up a Free Perk while you already have every perk does exactly one thing in this game: it
//plays a mocking laugh at you. There is no hook on that moment, but the laugh comes from a single
//level-wide sound alias, so pointing that alias at nothing silences it.
//
//Honest about the scope: that alias is the game's general zombie laugh, and it is used in one other
//place -- the sequence that confiscates weapons from a player holding more than the limit. Turning
//this on silences it there too. That is a rare punishment sound and a fair trade for not being
//laughed at every time a Free Perk drops in a fully-perked game, but it is a trade.
NoFullPerkLaugh()
{
    level.NoFullPerkLaugh = BoolVar(level.NoFullPerkLaugh);

    if(Is_True(level.NoFullPerkLaugh))
    {
        if(!IsDefined(level.saved_zmb_laugh_alias))
            level.saved_zmb_laugh_alias = level.zmb_laugh_alias;

        //A deliberately non-existent alias rather than an undefined value. An alias the game does
        //not know is a silent no-op -- proven the hard way by a sound in this project that failed to
        //play with no error at all -- whereas handing the sound call nothing is not worth gambling on.
        level.zmb_laugh_alias = "apparition_no_laugh";
    }
    else if(IsDefined(level.saved_zmb_laugh_alias))
        level.zmb_laugh_alias = level.saved_zmb_laugh_alias;
}

PowerUpSpawnLocation(location)
{
    self.PowerUpSpawnLocation = location;
}

//Rains random power-ups around every living player until it's switched back off.
//
//Paced deliberately: one drop per living player every couple of seconds, not a flood. Power-ups are
//entities and this map's spawn budget is finite -- dumping them as fast as the loop allows is how
//you hit the entity limit and take the game down, which is the whole reason Entity Limit Cleanup exists.
RainingPowerUps()
{
    level.RainingPowerUps = BoolVar(level.RainingPowerUps);

    if(!Is_True(level.RainingPowerUps))
        return level notify("EndRainingPowerUps");

    powerups = GetArrayKeys(level.zombie_include_powerups);

    if(!IsDefined(powerups) || !powerups.size)
    {
        level.RainingPowerUps = undefined;
        return self iPrintlnBold("^1ERROR: ^7This Map Has No Power-Ups");
    }

    self endon("disconnect");
    level endon("EndRainingPowerUps");
    level endon("end_game");

    self iPrintlnBold("Raining Power-Ups ^2Enabled");

    while(Is_True(level.RainingPowerUps))
    {
        foreach(player in level.players)
        {
            if(!Is_Alive(player))
                continue;

            powerup = powerups[RandomInt(powerups.size)];

            if(!IsDefined(powerup))
                continue;

            //Spawn where the game would normally put it, LEARN the height it rests at, then lift it
            //to the ceiling and let it fall back down. Power-ups have no physics of their own, so
            //the descent is driven -- and letting the game place it first is what makes the landing
            //height exact instead of a guess about model pivots.
            spot = (player.origin + (RandomIntRange(-100, 100), RandomIntRange(-100, 100), 0));
            drop = self SpawnPowerUp(powerup, spot);

            if(!IsDefined(drop))
                continue;

            floor = BulletTrace(drop.origin, (drop.origin - (0, 0, 700)), 0, undefined);
            restHeight = (IsDefined(floor) && IsDefined(floor["position"])) ? (drop.origin[2] - floor["position"][2]) : 0;

            ceiling = BulletTrace((drop.origin + (0, 0, 40)), (drop.origin + (0, 0, 400)), 0, undefined);
            top = (IsDefined(ceiling) && IsDefined(ceiling["position"])) ? (ceiling["position"] - (0, 0, 25)) : (drop.origin + (0, 0, 375));

            //Never lift below head height, or there's nothing to fall through
            if(top[2] < (drop.origin[2] + 70))
                top = (drop.origin + (0, 0, 70));

            drop.origin = top;
            drop thread DropPowerUpToGround(restHeight);
        }

        wait 2;
    }
}

SpawnPowerUp(powerup, origin)
{
    if(!IsDefined(origin))
    {
        if(IsDefined(self.PowerUpSpawnLocation) && IsString(self.PowerUpSpawnLocation) && self.PowerUpSpawnLocation == "Self")
        {
            origin = self.origin;
        }
        else
        {
            trace = BulletTrace(self GetEye(), self GetEye() + VectorScale(AnglesToForward(self GetPlayerAngles()), 1000000), 0, self);
            origin = trace["position"];
            surface = trace["surfacetype"];

            if(IsDefined(surface) && (surface == "none" || surface == "default"))
                return self iPrintlnBold("^1ERROR: ^7Invalid Surface");
        }
    }
    
    drop = level zm_powerups::specific_powerup_drop(powerup, origin);

    if(IsDefined(level.powerup_drop_count) && level.powerup_drop_count)
        level.powerup_drop_count--;

    return drop;
}

//A dropped power-up is a static prop, not a physics object -- spawning one in mid air just leaves
//it hanging there. This walks it down to the floor under it instead. MoveTo's acceleration window
//is the whole point: easing IN means it starts slow and speeds up, which reads as falling rather
//than gliding. Nothing is forced if it's already on the ground or gets grabbed on the way down.
DropPowerUpToGround(restHeight)
{
    if(!IsDefined(self))
        return;

    start = self.origin;
    ground = BulletTrace(start, (start - (0, 0, 700)), 0, undefined);

    if(!IsDefined(ground) || !IsDefined(ground["position"]))
        return;

    //Land at the height the power-up was ALREADY sitting at, not on the raw trace point. A trace
    //returns the surface itself, and these models hang below their own origin -- aiming at the
    //surface buries them in it. restHeight is where the game itself placed this power-up before it
    //was moved up, so it's the one height guaranteed to look right.
    floor = ground["position"];
    dest = (floor[0], floor[1], (floor[2] + restHeight));

    drop = (start[2] - dest[2]);

    if(drop < 8)
        return;

    time = (drop / 500); //Roughly gravity paced over the heights this spawns at

    if(time < 0.2)
        time = 0.2;

    //Accelerate for most of the fall, then a brief settle. Arriving at full speed made them
    //visibly punch into the floor before stopping.
    self MoveTo(dest, time, (time * 0.8), (time * 0.15));
}