SetGameOverrides()
{
    level.player_out_of_playable_area_monitor = 0;
    level.player_out_of_playable_area_monitor_callback = ::player_out_of_playable_area_monitor;
    level.player_intersection_tracker_override = ::player_intersection_tracker;

    if(IsDefined(level.overrideplayerdamage))
        level.saved_overrideplayerdamage = level.overrideplayerdamage;

    level.overrideplayerdamage = ::override_player_damage;

    if(IsDefined(level.global_damage_func))
        level.saved_global_damage_func = level.global_damage_func;
    
    level.global_damage_func = ::override_zombie_damage;

    if(IsDefined(level.global_damage_func_ads))
        level.saved_global_damage_func_ads = level.global_damage_func_ads;
    
    level.global_damage_func_ads = ::override_zombie_damage_ads;

    if(IsDefined(level.callbackactorkilled))
        level.saved_callbackactorkilled = level.callbackactorkilled;
    
    level.callbackactorkilled = ::override_actor_killed;

    //The game over screen is deliberately left alone. The menu used to restyle it ("Thanks For
    //Playing" in RGB plus a hold-melee-to-restart prompt) and none of that is wanted -- the game's
    //own end screen shows instead.

    if(IsDefined(level.player_score_override))
        level.saved_player_score_override = level.player_score_override;
    
    level.player_score_override = ::override_player_points;
}

override_player_damage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, weapon, vPoint, vDir, sHitLoc, psOffsetTime)
{
    if(Is_True(self.playerGodmode) || Is_True(self.PlayerDemiGod) || Is_True(self.NoExplosiveDamage) && zm_utility::is_explosive_damage(sMeansOfDeath) || Is_True(self.ControllableZombie) || Is_True(self.AC130) || Is_True(self.lander))
    {
        if(Is_True(self.PlayerDemiGod))
            self FakeDamageFrom(vDir);
        
        return 0;
    }

    if(iDamage > self.health)
    {
        self.retained_perks = [];

        if(Is_True(self._retain_perks))
        {
            perks = GetArrayKeys(level._custom_perks);

            if(IsDefined(perks) && perks.size)
            {
                MenuPerks = [];
                
                for(a = 0; a < perks.size; a++)
                    array::add(MenuPerks, perks[a], 0);
                
                for(a = 0; a < MenuPerks.size; a++)
                {
                    if(self HasPerk(MenuPerks[a]))
                    {
                        self.retained_perks[self.retained_perks.size] = MenuPerks[a];
                    }
                }
            }
        }
    }

    if(IsDefined(level.saved_overrideplayerdamage))
        return [[ level.saved_overrideplayerdamage ]](eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, weapon, vPoint, vDir, sHitLoc, psOffsetTime);
    
    if(IsDefined(self.saved_playeroverrideplayerdamage))
        return [[ self.saved_playeroverrideplayerdamage ]](eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, weapon, vPoint, vDir, sHitLoc, psOffsetTime);
    
    return zm::player_damage_override(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, weapon, vPoint, vDir, sHitLoc, psOffsetTime);
}

override_zombie_damage(mod, hit_location, hit_origin, player, amount, team, weapon, direction_vec, tagname, modelname, partname, dflags, inflictor, chargelevel)
{
    if(zm_utility::is_magic_bullet_shield_enabled(self) || IsDefined(self.marked_for_death) || !IsDefined(player) || self zm_spawner::check_zombie_damage_callbacks(mod, hit_location, hit_origin, player, amount, weapon, direction_vec, tagname, modelname, partname, dflags, inflictor, chargelevel))
        return;
    
    self CommonDamageOverride(mod, hit_location, hit_origin, player, amount, team, weapon, direction_vec, tagname, modelname, partname, dflags, inflictor, chargelevel);

    if(IsDefined(level.saved_global_damage_func))
        self thread [[ level.saved_global_damage_func ]](mod, hit_location, hit_origin, player, amount, team, weapon, direction_vec, tagname, modelname, partname, dflags, inflictor, chargelevel);
}

override_zombie_damage_ads(mod, hit_location, hit_origin, player, amount, team, weapon, direction_vec, tagname, modelname, partname, dflags, inflictor, chargelevel)
{
    if(zm_utility::is_magic_bullet_shield_enabled(self) || !IsDefined(player) || self zm_spawner::check_zombie_damage_callbacks(mod, hit_location, hit_origin, player, amount, weapon, direction_vec, tagname, modelname, partname, dflags, inflictor, chargelevel))
        return;
    
    self CommonDamageOverride(mod, hit_location, hit_origin, player, amount, team, weapon, direction_vec, tagname, modelname, partname, dflags, inflictor, chargelevel);

    if(IsDefined(level.saved_global_damage_func_ads))
        self thread [[ level.saved_global_damage_func_ads ]](mod, hit_location, hit_origin, player, amount, team, weapon, direction_vec, tagname, modelname, partname, dflags, inflictor, chargelevel);
}

CommonDamageOverride(mod, hit_location, hit_origin, player, amount, team, weapon, direction_vec, tagname, modelname, partname, dflags, inflictor, chargelevel)
{
    if(IsDefined(self))
    {
        if(IsDefined(level.ZombiesDamageFX))
            thread DisplayZombieEffect(level.ZombiesDamageFX, hit_origin);
        
        if(IsDefined(player) && IsPlayer(player))
        {
            if(Is_True(player.ExtraGore) && IsDefined(level._effect["bloodspurt"]))
            {
                fx = SpawnFX(level._effect["bloodspurt"], hit_origin, direction_vec);

                if(IsDefined(fx))
                {
                    TriggerFX(fx);

                    //SpawnFX hands back a PERSISTENT entity -- it is meant to be kept and re-fired,
                    //which is why everything else that uses it in this project stores the handle and
                    //deletes it. Dropping it on the floor leaked one entity per bullet AND one per
                    //kill, which over a long match is hundreds of orphans. (playfx is the one-shot
                    //call; SpawnFX is not.)
                    fx thread deleteAfter(1);
                }
            }
            
            if(IsDefined(player.hud_damagefeedback) && Is_True(player.ShowHitmarkers))
                player DamageFeedBack();
            
            if(amount == 696969 && self.health > amount)
            {
                self.maxhealth = 69;
                self.health = 69;
            }

            //Fire = anything that isn't a melee hit, Melee = knife only, Both = either. "All" is the
            //old name for Both and is still honoured so a saved setting doesn't silently stop working.
            instaMelee = IsDefined(mod) && mod == "MOD_MELEE";
            instaMode = IsDefined(player.PlayerInstaKill) ? player.PlayerInstaKill : "Disable";

            if(instaMode == "Both" || instaMode == "All" || (instaMode == "Melee" && instaMelee) || (instaMode == "Fire" && !instaMelee))
            {
                self.health = 1;
                self DoDamage((self.health + 666), self.origin, player, self, hit_location, zm_utility::remove_mod_from_methodofdeath(mod));
                player notify("zombie_killed");
            }
        }
    }
}

override_actor_killed(einflictor, attacker, idamage, smeansofdeath, weapon, vdir, shitloc, psoffsettime)
{
    if(game["state"] == "postgame")
        return;
    
    //Straight call, not threaded -- the game decides whether this kill drops a power-up a moment
    //after this callback returns, so the roll has to have happened by then
    RollIncreasedDrop();

    if(IsDefined(level.ZombiesDeathFX))
        thread DisplayZombieEffect(level.ZombiesDeathFX, self.origin);
    
    if(IsDefined(attacker) && IsPlayer(attacker))
    {
        if(Is_True(attacker.ExtraGore) && IsDefined(level._effect["bloodspurt"]))
        {
            fx = SpawnFX(level._effect["bloodspurt"], self.origin, vdir);

            if(IsDefined(fx))
            {
                TriggerFX(fx);
                fx thread deleteAfter(1); //Persistent entity -- see the note on the damage-side copy
            }
        }

        if(IsDefined(attacker.hud_damagefeedback) && Is_True(attacker.ShowHitmarkers))
            attacker DamageFeedBack();
        
        //Gun Game counts kills per player rather than per level -- everyone climbs their own rung.
        //Late joiners are initialised here rather than only at mode start, or a player who joins
        //(or rejoins) mid-match is silently excluded from the mode for good.
        if(Is_True(level.initGunGame) && !Is_True(level.GunGameOver))
        {
            if(!IsDefined(attacker.GunGameKills))
                attacker thread StartGunGameForPlayer();
            else
            {
                attacker.GunGameKills++;

                //Reset HERE, synchronously, not inside the threaded advance. If the reset waits on
                //a thread that yields, two kills in one frame both see the goal and skip a rung.
                if(attacker.GunGameKills >= level.GunGameKillGoal)
                {
                    attacker.GunGameKills = 0;
                    attacker thread GunGameAdvance();
                }
            }
        }

        if(Is_True(level.initAllTheWeapons))
        {
            baseWeapon = !IsVerkoMap() ? zm_weapons::get_base_weapon(weapon) : weapon;

            if(baseWeapon == level.currentWeaponAllTheWeapons)
                level.killsAllTheWeapons++;
            
            if(level.killsAllTheWeapons >= level.killGoalAllTheWeapons)
            {
                level.indexAllTheWeapons++;
                level.killsAllTheWeapons = 0;
            }
        }
    }
    
    //Skipped entirely when the game has ALREADY ragdolled this zombie itself. The Thundergun's fling
    //path does dodamage, and then -- after this callback has run -- calls startragdoll and
    //launchragdoll on the same actor. Ragdolling it here as well means two ragdoll starts plus an
    //extra "death" notify fired from inside the death callback, on one actor, in one frame. With a
    //whole pile of zombies caught in a single blast that is the same corruption repeated twenty-odd
    //times at once, which is what the crash dumps look like: a null read, not an entity shortage.
    //deathpoints_already_given is the term that actually works. Stock sets thundergun_death at
    //_zm_weap_thundergun.gsc:381, AFTER the dodamage at :362 that runs this callback -- so on the
    //one path this guard exists for, it is still false when tested. deathpoints_already_given is
    //set at :361, one line BEFORE the damage, precisely so the death path can read it.
    ragdollAlready = Is_True(self.thundergun_death) || Is_True(self.dont_die_on_me) || Is_True(self.deathpoints_already_given);

    if(!ragdollAlready && (Is_True(self.explodingzombie) || Is_True(self.ZombieFling) || Is_True(level.ZombieRagdoll) || IsDefined(idamage) && IsInt(idamage) && idamage == 696969))
    {
        self thread zm_spawner::zombie_ragdoll_then_explode(VectorScale(vdir, 145), attacker);

        if(Is_True(self.explodingzombie) && !Is_True(self.nuked))
            self MagicGrenadeType(GetWeapon("frag_grenade"), self GetTagOrigin("j_mainroot"), (0, 0, 0), 0.01);
    }
    
    if(IsDefined(level.saved_callbackactorkilled))
        self thread [[ level.saved_callbackactorkilled ]](einflictor, attacker, idamage, smeansofdeath, weapon, vdir, shitloc, psoffsettime);
}

override_player_points(damage_weapon, player_points)
{
    if(IsDefined(level.saved_player_score_override)) //Der Eisendrache and some custom maps use this override as well
        player_points = self [[ level.saved_player_score_override ]](damage_weapon, player_points);
    
    if(IsDefined(self.DamagePointsMultiplier) || Is_True(self.DisableEarningPoints))
        player_points = (IsDefined(self.DamagePointsMultiplier) && !Is_True(self.DisableEarningPoints)) ? (player_points * self.DamagePointsMultiplier) : 0;
    
    return player_points;
}

DamageFeedBack()
{
    if(!IsDefined(self.hud_damagefeedback))
        return;
    
    if(IsDefined(self.HitMarkerColor))
    {
        if(IsString(self.HitMarkerColor) && self.HitMarkerColor == "Rainbow")
        {
            self.hud_damagefeedback thread HudRGBFade();
        }
        else
        {
            if(Is_True(self.hud_damagefeedback.RGBFade))
                self.hud_damagefeedback.RGBFade = BoolVar(self.hud_damagefeedback.RGBFade);
            
            self.hud_damagefeedback.color = GetColorVec(self.HitMarkerColor);
        }
    }
    
    self zombie_utility::show_hit_marker();

    if(IsDefined(self.HitmarkerFeedbackSound) && self.HitmarkerFeedbackSound != "None" && Is_True(self.hitsoundtracker))
        self PlaySoundToPlayer(self.HitmarkerFeedbackSound, self);
    
    if(IsDefined(self.HitmarkerFeedback))
        self.hud_damagefeedback SetShaderValues(self.HitmarkerFeedback, 24, 48);
}

DisplayZombieEffect(fx, origin)
{
    if(!IsDefined(fx) || !IsString(fx) || !IsDefined(origin) || !IsVec(origin) || !IsDefined(level._effect) || !IsDefined(level._effect[fx]))
        return;
    
    impactfx = SpawnScriptModel(origin, "tag_origin");

    if(IsDefined(impactfx))
    {
        PlayFXOnTag(level._effect[fx], impactfx, "tag_origin");
        //THREADED. deleteAfter is a plain function with a wait in it, so calling it directly parked
        //the caller here for half a second -- and the caller is the dying zombie's own thread.
        impactfx thread deleteAfter(0.5);
    }
}

player_out_of_playable_area_monitor()
{
    return 0;
}

player_intersection_tracker(player)
{
    return 1;
}

WatchForMaxAmmo()
{
    if(Is_True(level.WatchForMaxAmmo))
        return;
    level.WatchForMaxAmmo = true;

    level endon("EndMaxAmmoMonitor");

    while(Is_True(level.ServerMaxAmmoClips))
    {
        level waittill("zmb_max_ammo_level");
        
        if(!Is_True(level.ServerMaxAmmoClips))
            continue;
        
        foreach(player in level.players)
        {
            if(!IsDefined(player) || !Is_Alive(player))
                continue;
            
            foreach(weapon in player GetWeaponsList(1))
            {
                if(!IsDefined(weapon) || weapon == level.weaponnone)
                    continue;
                
                clipAmmo = player GetWeaponAmmoClip(weapon);
                clipSize = weapon.clipsize;

                if(!IsDefined(clipAmmo) || !IsDefined(clipSize))
                    continue;

                if(clipAmmo < clipSize)
                    player SetWeaponAmmoClip(weapon, clipSize);

                if(weapon.isdualwield && weapon.dualwieldweapon != level.weaponnone)
                    player SetWeaponAmmoClip(weapon.dualwieldweapon, clipSize);
            }
        }
    }
}

wallbuy_should_upgrade_weapon_override()
{
    return true;
}

onPlayerDisconnect()
{
    if(self IsHost())
        return;
    
    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsPlayer(player) || player == self || !player hasMenu())
            continue;
        
        //If a player is navigating another players options, and that player disconnects, it will kick them back to the player menu
        if(IsDefined(player.menu_parent) && isInArray(player.menu_parent, "Players") && player.SelectedPlayer == self)
        {
            openMenu = player isInMenu(false);

            if(openMenu)
                player closeMenu1();
            
            player.menu_parent = [];
            player.currentMenu = "Players";
            player.menu_parent[player.menu_parent.size] = "Main";

            if(openMenu)
            {
                player openMenu1();
                player iPrintlnBold("^1ERROR: ^7Player Has Disconnected");
            }
        }
        else if(player isInMenu() && player getCurrent() == "Players") //If a player is viewing the player menu when a player disconnects, it will refresh the player list
        {
            player RefreshMenu();
        }
    }
}
