//Boss Wave
//
//A panic wave on demand: a burst of fast, tougher zombies around the players, screen shake for the
//duration, then calm. Repeats on a timer until stopped.
//
//Three things drive the design, all learned the hard way in this project:
//  - Spawns are paced and BUDGETED. A loop that only counts successes spins forever the moment
//    spawning fails (zombie cap reached, or the Quick Menu's own Disable Zombie Spawning toggle),
//    which would strand the screen shake on permanently and wedge the mode.
//  - It respects the map's live zombie cap instead of shoving actors past it.
//  - It reuses ServerSpawnZombie rather than spawning by hand, because that helper does the
//    post-spawn emerge fixup. A zombie teleported without it stays frozen in its spawn animation
//    and never chases -- a wave of statues that also stops the round from ever ending.

initBossWave(size)
{
    if(Is_True(level.initBossWave) || Is_True(level.GameModeSelected))
        return;
    level.initBossWave = true;
    level.GameModeSelected = true;

    //A random track to open on. Disabled from Game Modes if it is not wanted.
    PlayRandomGameModeMusic();

    level endon("game_ended");
    level endon("EndGameMode");

    level.BossWaveCount = (size == "Small") ? 8 : (size == "Large") ? 24 : 16;

    foreach(msg in Array("Game Mode: Boss Wave\nby Noctura", "A Wave Every 90 Seconds\nSurvive It"))
        thread typeWriter(msg);

    while(Is_True(level.initBossWave))
    {
        wait 90;

        if(!Is_True(level.initBossWave))
            return;

        level thread RunBossWave();
    }
}

RunBossWave()
{
    level endon("EndGameMode");
    level endon("game_ended");

    if(Is_True(level.BossWaveRunning))
        return;
    level.BossWaveRunning = true;

    foreach(msg in Array("^1BOSS WAVE INCOMING"))
        thread typeWriter(msg);

    level thread BossWaveWeather();

    spawned = 0;
    attempts = 0;

    //Budgeted on ATTEMPTS, not successes. Every path out of this loop reaches the cleanup below.
    maxAttempts = (level.BossWaveCount * 4);

    while(spawned < level.BossWaveCount && attempts < maxAttempts && Is_True(level.initBossWave))
    {
        attempts++;

        players = [];

        foreach(player in level.players)
        {
            if(Is_Alive(player) && !player isDown())
                players[players.size] = player;
        }

        if(!players.size)
            break;

        //Don't push past the map's live zombie cap -- the round spawner honours it and so must this
        if(IsDefined(level.zombie_ai_limit) && zombie_utility::get_current_zombie_count() >= level.zombie_ai_limit)
        {
            wait 1;
            continue;
        }

        target = players[RandomInt(players.size)];
        spot = (target.origin + (RandomIntRange(-250, 250), RandomIntRange(-250, 250), 0));

        zombie = ServerSpawnZombie(spot);

        if(IsDefined(zombie))
        {
            spawned++;
            zombie thread MakeBossZombie();
        }

        wait 0.35;
    }

    wait 5;

    //Always reached now -- an unreachable cleanup is what left the shake running forever
    level notify("EndBossWaveWeather");
    level.BossWaveRunning = undefined;
}

//Boss flavour applied after the spawn helper has finished placing the zombie, so it can't fight
//the emerge fixup. Tougher and faster, but not a sponge that stalls the round.
MakeBossZombie()
{
    if(!IsDefined(self))
        return;

    self endon("death");

    self zombie_utility::set_zombie_run_cycle("super_sprint");

    if(IsDefined(self.maxhealth))
    {
        self.maxhealth = (self.maxhealth * 3);
        self.health = self.maxhealth;
    }
}

BossWaveWeather()
{
    level endon("EndBossWaveWeather");
    level endon("EndGameMode");
    level endon("game_ended");

    while(1)
    {
        foreach(player in level.players)
        {
            if(Is_Alive(player))
                Earthquake(0.3, 0.6, player.origin, 900);
        }

        wait 0.7;
    }
}
