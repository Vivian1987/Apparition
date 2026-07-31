//Gun Game
//
//Everyone starts on the same weapon. Every N kills you advance to the next weapon in a shared
//random chain; first player to finish the chain wins. Kills are counted in the actor-killed
//override, which is already the one place every zombie death passes through.
//
//Deliberately NOT built on ModeWeaponMonitor: that monitor forces a single level-wide weapon on
//everybody, which is what Sharpshooter wants. Gun Game needs each player on their own rung, so
//progress is per player.

initGunGame(type)
{
    if(Is_True(level.initGunGame) || Is_True(level.GameModeSelected))
        return;
    level.initGunGame = true;
    level.GameModeSelected = true;

    //A random track to open on. Disabled from Game Modes if it is not wanted.
    PlayRandomGameModeMusic();

    level endon("game_ended");
    level endon("EndGameMode");

    level.GunGameWeapons = BuildGunGameChain(type);

    if(!IsDefined(level.GunGameWeapons) || level.GunGameWeapons.size < 2)
    {
        level.initGunGame = undefined;
        level.GameModeSelected = undefined;

        return self iPrintlnBold("^1ERROR: ^7Not Enough Weapons On This Map For Gun Game");
    }

    //Kills per rung. Low on purpose -- a long chain at a high kill count outlasts anyone's patience.
    level.GunGameKillGoal = 5;

    //The round is deliberately left alone. This used to jump to round 10, which threw away whatever
    //progress the lobby already had just for starting a game mode.
    SetModeRoundIntermission(); //Snapshots the real gap first, so Stop Game Mode can hand it back

    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsPlayer(player) || player util::is_bot())
            continue;

        player thread StartGunGameForPlayer();
    }

    foreach(msg in Array("Game Mode: Gun Game\nby Noctura", "Every " + level.GunGameKillGoal + " Kills Advances Your Weapon\n" + level.GunGameWeapons.size + " Guns From " + level.GunGamePoolSize + " Available"))
        thread typeWriter(msg);
}

//Per player setup. Reviving and respawning are asynchronous, so the first weapon has to wait until
//the player is actually on their feet -- handing a gun to someone mid-revive gets it overwritten by
//the loadout the revive hands back, leaving them stuck on the starting pistol all match.
StartGunGameForPlayer()
{
    self endon("disconnect");
    level endon("EndGameMode");
    level endon("game_ended");

    if(self isDown())
        self thread PlayerRevive(self);

    if(self.sessionstate == "spectator")
        self thread ServerRespawnPlayer(self);

    if(self isInMenu(true))
        self thread closeMenu1();

    self.GunGameIndex = 0;
    self.GunGameKills = 0;

    //Bounded wait -- never block forever on a player who stays down
    for(a = 0; a < 40; a++)
    {
        if(Is_Alive(self) && !self isDown() && self.sessionstate != "spectator")
            break;

        wait 0.25;
    }

    self GiveGunGameWeapon();
    self thread GunGameHud();
}

//The chain every player climbs. Shared so it's a fair race, and randomised so it isn't the same
//run twice.
BuildGunGameChain(type)
{
    chain = [];

    //Verko-style custom maps keep their weapons in their own arrays, same as the sibling modes do
    if(!IsVerkoMap())
    {
        if(type == "Upgraded Weapons")
            source = GetArrayKeys(level.zombie_weapons_upgraded);
        else if(type == "Both")
            source = ArrayCombine(GetArrayKeys(level.zombie_weapons), GetArrayKeys(level.zombie_weapons_upgraded), 0, 1);
        else
            source = GetArrayKeys(level.zombie_weapons);
    }
    else
    {
        if(type == "Upgraded Weapons")
            source = level.var_2b893b73;
        else if(type == "Both")
            source = ArrayCombine(level.var_21b77150, level.var_2b893b73, 0, 1);
        else
            source = level.var_21b77150;
    }

    if(!IsDefined(source) || !source.size)
        return chain;

    for(a = 0; a < source.size; a++)
    {
        weapon = !IsVerkoMap() ? source[a] : GetWeapon(source[a]);

        if(!IsDefined(weapon) || !IsDefined(weapon.name) || weapon == level.weaponnone)
            continue;

        //The project's own vetted gate, not a hand-rolled filter. It is the one that knows about
        //shields, ballistic knives and the ability/deployable pseudo-weapons the give path isn't
        //built for -- exactly the class that has crashed this game before.
        if(!IsBoxWeaponCandidate(weapon) || !IsHoldableBoxWeapon(weapon))
            continue;

        if(type == "Base Weapons" && IsSubStr(weapon.name, "upgraded"))
            continue;

        chain[chain.size] = weapon;
    }

    //Proper Fisher-Yates rather than array::randomize. Stock swaps element i with a random j drawn
    //from the WHOLE range on every pass, which is the classic biased shuffle -- some orderings come
    //up far more often than others, and with a pool this size that reads as the same guns every
    //time. Drawing j from the REMAINING range instead makes every ordering equally likely.
    for(a = chain.size - 1; a > 0; a--)
    {
        b = RandomInt(a + 1);

        temp = chain[a];
        chain[a] = chain[b];
        chain[b] = temp;
    }

    //Kept so the start message can say how many the map actually offered. If the pool is barely
    //larger than the 15 rungs below, no shuffle will make the SET feel different -- only the order
    //changes -- and that is worth knowing rather than guessing at.
    level.GunGamePoolSize = chain.size;

    //Capped so a match is finishable. 15 rungs at 5 kills is 75 kills to win.
    if(chain.size > 15)
    {
        trimmed = [];

        for(a = 0; a < 15; a++)
            trimmed[a] = chain[a];

        chain = trimmed;
    }

    return chain;
}

//Hands the player whatever rung they're on and takes the previous one, so the chain is the only
//weapon in hand. If the give fails the player must NOT be left holding nothing -- that is the
//"weapons vanish" failure this project has already been burned by, so the old weapon goes back.
GiveGunGameWeapon()
{
    self endon("disconnect");

    if(!IsDefined(level.GunGameWeapons) || !IsDefined(self.GunGameIndex))
        return;

    if(self.GunGameIndex >= level.GunGameWeapons.size)
        return;

    weapon = level.GunGameWeapons[self.GunGameIndex];

    if(!IsDefined(weapon))
        return;

    if(self HasWeapon(weapon))
    {
        self GiveStartAmmo(weapon);
        self SwitchToWeapon(weapon);
        return;
    }

    //Remember what we're about to strip, so a failed give can be undone
    previous = undefined;

    foreach(held in self GetWeaponsListPrimaries())
    {
        if(!IsDefined(held) || held == weapon || IsSubStr(held.name, "knife"))
            continue;

        if(!IsDefined(previous))
            previous = held;

        self TakeWeapon(held);
    }

    given = self zm_weapons::weapon_give(weapon, false, false, false, true);

    if(IsDefined(given))
    {
        self GiveStartAmmo(given);
        self SwitchToWeapon(given);
        return;
    }

    //Give failed -- put the player back where they were rather than leaving them weaponless
    if(IsDefined(previous))
    {
        restored = self zm_weapons::weapon_give(previous, false, false, false, true);

        if(IsDefined(restored))
            self GiveStartAmmo(restored);
    }
}

GunGameAdvance()
{
    self endon("disconnect");

    if(!IsDefined(self.GunGameIndex) || !IsDefined(level.GunGameWeapons))
        return;

    self.GunGameIndex++;

    if(self.GunGameIndex >= level.GunGameWeapons.size)
    {
        level thread GunGameWin(self);
        return;
    }

    self GiveGunGameWeapon();
    self iPrintlnBold("Weapon ^2" + (self.GunGameIndex + 1) + " ^7Of ^2" + level.GunGameWeapons.size);
}

GunGameWin(winner)
{
    if(Is_True(level.GunGameOver))
        return;
    level.GunGameOver = true;

    //DELIBERATELY NOT "EndGameMode". This function is what CAUSES that notify, by calling
    //StopGameMode below -- and a thread cannot survive its own endon firing. With that endon here,
    //the notify inside StopGameMode killed this thread mid-call, so every flag clear, the per-player
    //HUD teardown, the round-intermission restore and the confirmation print after it never ran.
    //That is why the mode never actually ended and the gun/kill counter stayed on screen.
    level endon("game_ended");

    name = (IsDefined(winner) && IsPlayer(winner)) ? CleanName(winner getName()) : "Someone";

    //Winner's prize. Every amount is a named value used for BOTH the payout and the announcement,
    //so the two can never disagree -- an earlier edit changed one and not the other.
    prize = 7500;
    divinium = 1000;

    gotMonkeys = false;
    gotPerks = false;

    if(IsDefined(winner) && IsPlayer(winner))
    {
        winner ModifyScore(prize, winner);

        //Paid in the same 200-at-a-time steps the divinium farm uses, one per second, rather than
        //as a single lump. One call for the whole 1000 landed nothing -- the farm's step is the only
        //shape of this call known to actually work, so the reward mirrors it exactly.
        winner thread GunGameGiveDivinium(divinium);

        gotPerks = winner GunGameGivePerks();

        //Upgraded monkey bombs, if this map has them at all. Given straight rather than threaded,
        //so it has landed before the mode tears down on the next line.
        monkey = IsWeaponAvailable("dubprime8") ? GetWeapon("dubprime8") : undefined;

        if(IsDefined(monkey) && (!IsDefined(level.weaponnone) || monkey != level.weaponnone))
        {
            gotMonkeys = true;
            winner GiveEquipmentToPlayer(monkey, winner);
        }
    }

    //Mode down FIRST, the moment the win is declared -- that is what clears the gun/kill counter and
    //stops the mode's own threads. The announcements below are ordinary level-wide prints and do not
    //need the mode still running, so nothing is lost by ending before them.
    if(IsDefined(winner) && IsPlayer(winner))
        winner StopGameMode();
    else
        StopGameMode();

    //typeWriter goes to the whole lobby, so everyone sees what the win was worth. Only claims what
    //was actually handed over.
    rewards = "^2+" + prize + " Points\n^2+" + divinium + " Liquid Divinium";

    if(gotPerks)
        rewards = rewards + "\n^2All Perks";

    if(gotMonkeys)
        rewards = rewards + "\n^2Upgraded Monkey Bombs";

    thread typeWriter("Gun Game Winner:\n" + name, 3);
    thread typeWriter(rewards, 5);
}

//Hands the divinium over in the exact steps the Liquid Divinium farm uses (Functions/profile.gsc),
//because that is the call shape known to work on this build. Threaded and endon'd only on
//disconnect, so it keeps paying out after the mode tears down a moment later.
GunGameGiveDivinium(total)
{
    self endon("disconnect");

    step = 200;
    given = 0;

    while(given < total)
    {
        self ReportLootReward("3", step);
        given += step;

        //Same running-total notification the farm shows, so the prize is visibly arriving instead of
        //landing silently and looking like it never paid
        self thread ShowDiviniumMessage(given + " ^BBUTTON_ZM_VIAL_ICON^ Liquid Divinium Received");

        wait 1;
    }
}

//Gives the winner every perk they are MISSING, one at a time. The old code called PlayerAllPerks,
//which is a toggle that STRIPS a fully-perked player, so it had to be guarded by skipping the reward
//entirely whenever the winner already had them all -- and since this menu hands out all perks
//freely, that was the normal case. The reward read as doing nothing because usually it did.
GunGameGivePerks()
{
    perks = GetMenuPerkList();

    if(!IsDefined(perks) || !perks.size)
        return false;

    for(a = 0; a < perks.size; a++)
    {
        if(self HasPerk(perks[a]) || self zm_perks::has_perk_paused(perks[a]))
            continue;

        self zm_perks::give_perk(perks[a], true);
    }

    return true; //The winner ends up holding every perk either way, which is what was promised
}

//Always-visible progress counter: which gun you're on, and how far into the current one. Sits above
//the ammo so it doesn't fight the points or the round number. Torn down when the mode ends, so it
//can't be left on screen -- that's why it's an owned HUD element rather than a fire-and-forget print.
GunGameHud()
{
    self endon("disconnect");

    if(IsDefined(self.GunGameCounter))
        return;

    //Right-aligned at 636 so it ends where the ammo count does, and y 355 to sit directly above the
    //ammo block (which occupies roughly 375-430 in this 480-tall space) rather than on top of it.
    self.GunGameCounter = self createText("default", 1.4, 8, "", "RIGHT", 636, 355, 1, (1, 1, 1));

    while(Is_True(level.initGunGame) && IsDefined(self.GunGameIndex) && IsDefined(level.GunGameWeapons))
    {
        if(self.GunGameIndex < level.GunGameWeapons.size)
            self.GunGameCounter SetTextString("Gun ^2" + (self.GunGameIndex + 1) + "^7/" + level.GunGameWeapons.size + "   Kills ^2" + self.GunGameKills + "^7/" + level.GunGameKillGoal);

        wait 0.25;
    }

    if(IsDefined(self.GunGameCounter))
    {
        self.GunGameCounter DestroyHud();
        self.GunGameCounter = undefined;
    }
}
