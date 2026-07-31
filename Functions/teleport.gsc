PopulateTeleportMenu(menu, player)
{
    switch(menu)
    {
        case "Teleport Menu":

            mapStr = ReturnMapName();

            self addMenu(menu);
                //Alphabetical. The map's own Teleports page is named after the running map, so it
                //can't sort statically -- it stays grouped with the other Map rows.
                self addOptBool(player.DisableTeleportEffect, "Disable Teleport Effect", ::DisableTeleportEffect, player);
                self addOpt("Entity Teleports", ::newMenu, "Entity Teleports");
                self addOpt("Load Saved Location", ::LoadSavedLocation, player);

                //Perk machines everywhere, plus Origins soul boxes, generators and gateways
                self addOpt("Points of Interest", ::newMenu, "Points of Interest");

                if(mapStr != "Unknown")
                    self addOpt(mapStr + " Teleports", ::newMenu, mapStr + " Teleports");

                self addOptBool(!Is_True(player.DisableSafeTeleport), "Safe Teleporting", ::SafeTeleporting, player);
                self addOptBool(player.SaveAndLoad, "Save & Load Position", ::SaveAndLoad, player);
                self addOpt("Save Current Location", ::SaveCurrentLocation, player);
                self addOptSlider("Teleport", ::TeleportPlayer, Array("Crosshairs", "Sky", "Random Player"), player);
                self addOpt("Teleport Gun", ::newMenu, "Teleport Gun");

                if(player != self)
                {
                    self addOpt("Teleport To Self", ::TeleportPlayer, self, player);
                    self addOpt("Teleport To Player", ::TeleportPlayer, player, self);
                }
            break;

        case "Points of Interest":
            points = BuildPointsOfInterest();

            self addMenu(menu);

                if(IsDefined(points) && points.size)
                {
                    for(a = 0; a < points.size; a++)
                    {
                        if(IsDefined(points[a]) && IsDefined(points[a].menuName))
                            self addOpt(points[a].menuName, ::TeleportToSpawnPoint, a, player);
                    }
                }
                else
                {
                    self addOpt("Nothing Found On This Map");
                }
            break;

        case "Teleport Gun":
            weapons = player GetWeaponsList(true);

            self addMenu(menu);
                self addOptBool(player.TeleportGun, "Enable", ::TeleportGun, player);
                self addOptBool(!Is_True(player.TeleportGunHideIndicator), "Show Weapon Indicator", ::TeleportGunIndicator, player);
                self addOpt("");
                self addOpt("Selected Weapon: " + TeleportGunWeaponName(player));
                self addOpt("");

                if(IsDefined(weapons) && weapons.size)
                {
                    for(a = 0; a < weapons.size; a++)
                    {
                        if(!IsDefined(weapons[a]) || weapons[a] == level.weaponnone || IsSubStr(weapons[a].name, "_knife") || weapons[a].isgrenadeweapon)
                            continue;

                        self addOptBool((IsDefined(player.TeleportGunWeapon) && player.TeleportGunWeapon == weapons[a]), WeaponMenuName(weapons[a]), ::SetTeleportGunWeapon, weapons[a], player);
                    }
                }
            break;

        case "Entity Teleports":
            self addMenu(menu);

                if(IsDefined(GetPackAPunchOrigin()))
                    self addOpt("Pack 'a' Punch", ::TeleportToPackAPunch, player);

                if(IsDefined(level.chests) && IsDefined(level.chests[level.chest_index]))
                    self addOpt("Mystery Box", ::EntityTeleport, "Mystery Box", player);

                if(IsDefined(level.bgb_machines) && level.bgb_machines.size)
                    self addOptIncSlider("BGB Machine", ::EntityTeleport, 0, 0, (level.bgb_machines.size - 1), 1, player, "BGB Machine");

                tables = level.a_uts_craftables;

                if(IsDefined(tables) && tables.size)
                {
                    valid = [];

                    for(a = 0; a < tables.size; a++)
                    {
                        if(IsDefined(tables[a]) && IsDefined(tables[a].targetname))
                        {
                            if(tables[a].targetname != "open_craftable_trigger")
                                continue;

                            valid[valid.size] = a;
                        }
                    }

                    if(valid.size)
                        self addOptIncSlider("Crafting Table", ::EntityTeleport, 0, 0, (valid.size - 1), 1, player, "Table");
                }

                perks = GetEntArray("zombie_vending", "targetname");

                if(IsDefined(perks) && perks.size)
                {
                    foreach(perk in perks)
                    {
                        perkname = ReturnPerkName(CleanString(perk.script_noteworthy));

                        if(perkname == "Unknown Perk")
                            perkname = CleanString(perk.script_noteworthy);

                        self addOpt(perkname, ::EntityTeleport, perk.script_noteworthy, player);
                    }
                }
            break;
    }
}

DisableTeleportEffect(player)
{
    player.DisableTeleportEffect = BoolVar(player.DisableTeleportEffect);
}

SafeTeleporting(player)
{
    player.DisableSafeTeleport = BoolVar(player.DisableSafeTeleport);
}




//Safe teleporting
//The map teleport lists are hand written origins. A few of them sit slightly under the map geometry, which used to drop the
//player into the void. Everything below snaps the destination down onto the first solid surface under it(the same idea that
//makes the perk machine/gobblegum teleports reliable -- those are built from a real entity that is already stood on the floor)
//and, as a last resort, drags the player back to where they came from if they end up falling anyway.

GetSafeTeleportOrigin(origin)
{
    if(!IsDefined(origin) || !IsVec(origin))
        return undefined;

    trace = BulletTrace((origin + (0, 0, 60)), (origin - (0, 0, 2500)), 0, undefined);

    if(!IsDefined(trace) || !IsDefined(trace["position"]))
        return undefined;

    //A fraction of 1 means the trace travelled the whole way without hitting anything, so there is no floor under this spot
    if(IsDefined(trace["fraction"]) && trace["fraction"] >= 1)
        return undefined;

    return (trace["position"] + (0, 0, 5));
}

//safe defaults to true. It's passed as false for the destinations that are meant to be off the map(Sky, Out Of The Map, etc)
SafeSetOrigin(origin, safe = true)
{
    if(!IsDefined(origin))
        return false;

    if(!safe || Is_True(self.DisableSafeTeleport))
    {
        self SetOrigin(origin);
        return true;
    }

    previous = self.origin;
    ground = GetSafeTeleportOrigin(origin);

    if(!IsDefined(ground))
    {
        //Nothing solid under the destination. Teleporting here is what used to leave players falling forever
        self iPrintlnBold("^1ERROR: ^7No Ground At That Location");
        return false;
    }

    self SetOrigin(ground);
    self thread TeleportFallSafety(previous, ground);

    return true;
}

TeleportFallSafety(previous, destination)
{
    self endon("disconnect");
    self notify("EndTeleportFallSafety");
    self endon("EndTeleportFallSafety");

    if(!IsDefined(previous) || !IsDefined(destination))
        return;

    //Watch for a few seconds. If the player is still falling well below where they landed, put them back where they were
    for(a = 0; a < 60; a++)
    {
        wait 0.1;

        if(!IsDefined(self) || !Is_Alive(self))
            return;

        if(self IsOnGround() || self isPlayerLinked() || Is_True(self.Noclip) || Is_True(self.UFOMode))
            return;

        if(self.origin[2] < (destination[2] - 2500))
        {
            self SetOrigin(previous);
            self SetVelocity((0, 0, 0));
            self iPrintlnBold("^1" + ToUpper(GetMenuName()) + ": ^7Bad Teleport Destination -- Moved You Back");
            return;
        }
    }
}




//Map spawn points
//These used to be a plain number slider, so there was no way to know where index 7 actually was. Each point now gets named
//after whatever landmark it's closest to(perk machines, the mystery box, the gobblegum machine, crafting tables and the
//hand written map locations), so the list reads like a location list instead of a guessing game.

BuildMapSpawnPoints()
{
    if(IsDefined(level.menu_spawnPoints))
        return level.menu_spawnPoints;

    level.menu_spawnPoints = [];
    points = ArrayCombine(struct::get_array("player_respawn_point_arena", "targetname"), struct::get_array("player_respawn_point", "targetname"), 0, 1);

    if(!IsDefined(points) || !points.size)
        return level.menu_spawnPoints;

    landmarks = BuildTeleportLandmarks();
    usedNames = [];

    for(a = 0; a < points.size; a++)
    {
        if(!IsDefined(points[a]) || !IsDefined(points[a].origin))
            continue;

        entry = SpawnStruct();

        entry.origin = points[a].origin;
        entry.angles = IsDefined(points[a].angles) ? points[a].angles : (0, 0, 0);

        //Prefer the map's own area name. If the map has no zones set up(some custom maps), fall back to the
        //closest thing worth naming -- a perk machine, the box, the gobblegum machine, a crafting table, etc.
        name = ClosestZoneName(points[a].origin);

        if(!IsDefined(name))
            name = ClosestLandmarkName(points[a].origin, landmarks);

        duplicates = 0;

        for(b = 0; b < usedNames.size; b++)
        {
            if(usedNames[b] == name)
                duplicates++;
        }

        usedNames[usedNames.size] = name;
        entry.menuName = duplicates ? (name + " " + (duplicates + 1)) : name;

        level.menu_spawnPoints[level.menu_spawnPoints.size] = entry;
    }

    return level.menu_spawnPoints;
}

BuildTeleportLandmarks()
{
    landmarks = [];

    perks = GetEntArray("zombie_vending", "targetname");

    if(IsDefined(perks) && perks.size)
    {
        foreach(perk in perks)
        {
            if(!IsDefined(perk) || !IsDefined(perk.origin) || !IsDefined(perk.script_noteworthy))
                continue;

            perkname = ReturnPerkName(CleanString(perk.script_noteworthy));

            if(perkname == "Unknown Perk")
                perkname = CleanString(perk.script_noteworthy);

            landmarks = AddTeleportLandmark(landmarks, perkname, perk.origin);
        }
    }

    if(IsDefined(level.chests) && level.chests.size)
    {
        foreach(chest in level.chests)
        {
            if(IsDefined(chest) && IsDefined(chest.origin))
                landmarks = AddTeleportLandmark(landmarks, "Mystery Box", chest.origin);
        }
    }

    if(IsDefined(level.bgb_machines) && level.bgb_machines.size)
    {
        foreach(machine in level.bgb_machines)
        {
            if(IsDefined(machine) && IsDefined(machine.origin))
                landmarks = AddTeleportLandmark(landmarks, "Gobblegum Machine", machine.origin);
        }
    }

    if(IsDefined(level.a_uts_craftables) && level.a_uts_craftables.size)
    {
        foreach(table in level.a_uts_craftables)
        {
            if(IsDefined(table) && IsDefined(table.origin) && IsDefined(table.targetname) && table.targetname == "open_craftable_trigger")
                landmarks = AddTeleportLandmark(landmarks, "Crafting Table", table.origin);
        }
    }

    locations = GenerateMapTeleports();

    if(IsDefined(locations) && locations.size)
    {
        for(a = 0; a < locations.size; a += 2)
        {
            if(!IsDefined(locations[a]) || !IsDefined(locations[(a + 1)]))
                continue;

            //'Prison', 'Out Of The Map' and 'Under The Map' are deliberately off the playable space, so they make poor landmarks
            if(locations[a] == "Prison" || IsSubStr(locations[a], "The Map"))
                continue;

            landmarks = AddTeleportLandmark(landmarks, locations[a], locations[(a + 1)]);
        }
    }

    return landmarks;
}

AddTeleportLandmark(landmarks, name, origin)
{
    if(!IsDefined(landmarks) || !IsDefined(name) || !IsDefined(origin))
        return landmarks;

    landmark = SpawnStruct();

    landmark.name = name;
    landmark.origin = origin;

    landmarks[landmarks.size] = landmark;
    return landmarks;
}

ClosestLandmarkName(origin, landmarks)
{
    if(!IsDefined(origin) || !IsDefined(landmarks) || !landmarks.size)
        return "Spawn Point";

    closest = undefined;
    closestDist = undefined;

    for(a = 0; a < landmarks.size; a++)
    {
        if(!IsDefined(landmarks[a]) || !IsDefined(landmarks[a].origin))
            continue;

        dist = DistanceSquared(origin, landmarks[a].origin);

        if(!IsDefined(closestDist) || dist < closestDist)
        {
            closestDist = dist;
            closest = landmarks[a].name;
        }
    }

    //3000 units squared out, calling it 'near' anything stops being useful
    if(!IsDefined(closest) || !IsDefined(closestDist) || closestDist > (3000 * 3000))
        return "Spawn Point";

    return "Near " + closest;
}

//Map areas
//BO3 splits every map into named zones -- the same names the map uses for its own areas(Lobby, Alley, Dressing Room,
//Theater and so on). Reading them straight out of level.zones means the teleport list is labelled with the map's own
//area names instead of an index number, and it works on custom maps too because it isn't a hard coded list.

GetZoneLandmarks()
{
    if(IsDefined(level.menu_zoneLandmarks))
        return level.menu_zoneLandmarks;

    level.menu_zoneLandmarks = [];

    if(!IsDefined(level.zones))
        return level.menu_zoneLandmarks;

    keys = GetArrayKeys(level.zones);

    if(!IsDefined(keys) || !keys.size)
        return level.menu_zoneLandmarks;

    usedNames = [];

    for(a = 0; a < keys.size; a++)
    {
        if(!IsDefined(keys[a]) || !IsDefined(level.zones[keys[a]]) || !IsDefined(level.zones[keys[a]].volumes))
            continue;

        volumes = level.zones[keys[a]].volumes;

        if(!IsDefined(volumes) || !volumes.size)
            continue;

        total = (0, 0, 0);
        count = 0;

        for(b = 0; b < volumes.size; b++)
        {
            if(!IsDefined(volumes[b]) || !IsDefined(volumes[b].origin))
                continue;

            total = total + volumes[b].origin;
            count++;
        }

        if(!count)
            continue;

        name = ZoneDisplayName(keys[a]);
        duplicates = 0;

        for(b = 0; b < usedNames.size; b++)
        {
            if(usedNames[b] == name)
                duplicates++;
        }

        usedNames[usedNames.size] = name;

        landmark = SpawnStruct();

        landmark.name = duplicates ? (name + " " + (duplicates + 1)) : name;
        landmark.origin = (total[0] / count, total[1] / count, total[2] / count);

        level.menu_zoneLandmarks[level.menu_zoneLandmarks.size] = landmark;
    }

    return level.menu_zoneLandmarks;
}

ZoneDisplayName(zone)
{
    if(!IsDefined(zone) || !IsString(zone) || zone == "")
        return "Area";

    toks = StrTok(ToLower(zone), "_");

    //These tokens are just naming boilerplate on BO3 zone names and say nothing about the area itself
    junk = Array("zone", "zm", "zod", "zmb", "z");
    name = "";

    for(a = 0; a < toks.size; a++)
    {
        if(!IsDefined(toks[a]) || toks[a] == "" || isInArray(junk, toks[a]))
            continue;

        //Short forms the maps use that don't read well on their own
        if(toks[a] == "pap")
            word = "Pack A Punch";
        else if(toks[a] == "pha")
            word = "PHA";
        else
            word = ToUpper(toks[a][0]) + GetStringAfterFirstChar(toks[a]);

        name += (name == "") ? word : " " + word;
    }

    return (name == "") ? "Area" : name;
}

GetStringAfterFirstChar(str)
{
    if(!IsDefined(str) || !IsString(str) || str.size < 2)
        return "";

    out = "";

    for(a = 1; a < str.size; a++)
        out += str[a];

    return out;
}

ClosestZoneName(origin)
{
    zones = GetZoneLandmarks();

    if(!IsDefined(origin) || !IsDefined(zones) || !zones.size)
        return undefined;

    closest = undefined;
    closestDist = undefined;

    for(a = 0; a < zones.size; a++)
    {
        if(!IsDefined(zones[a]) || !IsDefined(zones[a].origin))
            continue;

        dist = DistanceSquared(origin, zones[a].origin);

        if(!IsDefined(closestDist) || dist < closestDist)
        {
            closestDist = dist;
            closest = zones[a].name;
        }
    }

    return closest;
}

TeleportToZone(index, player)
{
    zones = GetZoneLandmarks();

    if(!IsDefined(zones) || !IsDefined(zones[index]))
        return self iPrintlnBold("^1ERROR: ^7Area Not Found");

    if(!player SafeSetOrigin(zones[index].origin))
        return;

    player PlayTeleportEffect();
}

//Pack 'a' Punch
//Tries the real machine first so it lands the player right at it, and only falls back to the hand written map location
GetPackAPunchOrigin()
{
    names = Array("zombie_vending_upgrade", "specialty_weapupgrade");

    for(a = 0; a < names.size; a++)
    {
        ents = GetEntArray(names[a], "targetname");

        if(IsDefined(ents) && ents.size && IsDefined(ents[0]) && IsDefined(ents[0].origin))
            return ents[0].origin;

        ents = GetEntArray(names[a], "script_noteworthy");

        if(IsDefined(ents) && ents.size && IsDefined(ents[0]) && IsDefined(ents[0].origin))
            return ents[0].origin;
    }

    if(IsDefined(level.pack_a_punch_trigger) && IsDefined(level.pack_a_punch_trigger.origin))
        return level.pack_a_punch_trigger.origin;

    locations = GenerateMapTeleports();

    if(IsDefined(locations) && locations.size)
    {
        for(a = 0; a < locations.size; a += 2)
        {
            if(IsDefined(locations[a]) && IsString(locations[a]) && IsSubStr(locations[a], "Pack 'a' Punch"))
                return locations[(a + 1)];
        }
    }

    return undefined;
}

TeleportToPackAPunch(player)
{
    origin = GetPackAPunchOrigin();

    if(!IsDefined(origin))
        return self iPrintlnBold("^1ERROR: ^7Couldn't Find The Pack 'a' Punch On This Map");

    if(!player SafeSetOrigin(origin))
        return;

    player PlayTeleportEffect();
}

TeleportToSpawnPoint(index, player)
{
    points = BuildPointsOfInterest();

    if(!IsDefined(points) || !IsDefined(points[index]))
        return self iPrintlnBold("^1ERROR: ^7That Location Is Not Available");

    if(!player SafeSetOrigin(points[index].origin))
        return;

    if(IsDefined(points[index].angles))
        player SetPlayerAngles(points[index].angles);

    player PlayTeleportEffect();
}




TeleportPlayer(origin, player, angles, name)
{
    if(!IsDefined(origin))
        return;

    safe = true;

    if(IsPlayer(origin))
        newOrigin = origin.origin;

    if(IsString(origin))
    {
        switch(origin)
        {
            case "Crosshairs":
                newOrigin = self TraceBullet();
                break;

            case "Sky":
                newOrigin = player.origin + (0, 0, 35000);
                safe = false;
                break;

            case "Random Player":
                if(level.players.size < 2)
                    return self iPrintlnBold("^1ERROR: ^7Not Enough Players To Use This Option");

                index = RandomInt(level.players.size);

                while(level.players[index] == player || !IsDefined(level.players[index]) || !IsPlayer(level.players[index]))
                    index = RandomInt(level.players.size);

                newOrigin = level.players[index].origin;
                break;
        }
    }

    if(!IsDefined(newOrigin))
        newOrigin = origin;

    //These destinations are meant to be outside of the playable space, so they skip the ground check on purpose
    if(IsDefined(name) && (name == "Prison" || IsSubStr(name, "The Map") || IsSubStr(name, "Robot Head")))
        safe = false;

    if(IsDefined(name) && ReturnMapName() == "Origins" && IsSubStr(name, "Robot Head") && !IsDefined(player.teleport_initial_origin))
        player.teleport_initial_origin = player.origin;

    if(!player SafeSetOrigin(newOrigin, safe))
        return;

    if(IsDefined(angles))
        player SetPlayerAngles(angles);

    player PlayTeleportEffect();
}

EntityTeleport(entity, player, eEntity)
{
    if(IsString(entity))
    {
        if(entity == "Mystery Box")
        {
            if(!IsDefined(level.chests) || !level.chests.size || !IsDefined(level.chests[level.chest_index]))
                return;

            ent = level.chests[level.chest_index];
            entAngleDir = (AnglesToRight(ent.angles) * -1);
        }

        perks = GetEntArray("zombie_vending", "targetname");

        if(IsDefined(perks) && perks.size)
        {
            foreach(perk in perks)
            {
                if(IsDefined(perk) && IsString(entity) && entity == perk.script_noteworthy)
                {
                    ent = perk.machine;

                    if(IsDefined(ent))
                        entAngleDir = AnglesToRight(ent.angles);

                    break;
                }
            }
        }
    }
    else if(IsInt(entity) && IsDefined(eEntity) && eEntity == "BGB Machine")
    {
        if(!IsDefined(level.bgb_machines) || !level.bgb_machines.size)
            return;

        ent = level.bgb_machines[entity];

        if(!IsDefined(ent))
            return;

        entAngleDir = AnglesToRight(ent.angles);
    }
    else if(IsInt(entity) && IsDefined(eEntity) && eEntity == "Table")
    {
        tables = level.a_uts_craftables;

        if(!IsDefined(tables) || !tables.size)
            return;

        valid = [];

        for(a = 0; a < tables.size; a++)
        {
            if(IsDefined(tables[a]) && IsDefined(tables[a].targetname))
            {
                if(tables[a].targetname != "open_craftable_trigger")
                    continue;

                valid[valid.size] = a;
            }
        }

        ent = tables[valid[entity]];

        if(!IsDefined(ent))
            return;

        entAngleDir = AnglesToForward(ent.angles);
    }

    if(!IsDefined(ent) || !IsDefined(entAngleDir))
        return;

    if(!player SafeSetOrigin(ent.origin + (entAngleDir * 70)))
        return;

    player SetPlayerAngles(VectorToAngles((ent.origin + (0, 0, 55)) - player GetEye()));
    player PlayTeleportEffect();
}




//Teleport Gun
//This used to fire on every 'weapon_fired' notify, which meant every weapon the player was holding teleported them and none
//of them could be used to actually kill anything. It's now bound to one chosen weapon, with an on screen indicator so the
//player can tell at a glance which gun is the teleport gun.

WeaponMenuName(weapon)
{
    if(!IsDefined(weapon))
        return "None";

    if(IsDefined(weapon.displayname) && MakeLocalizedString(weapon.displayname) != "")
        return weapon.displayname;

    return CleanString(weapon.name);
}

TeleportGunWeaponName(player)
{
    if(!IsDefined(player.TeleportGunWeapon) || player.TeleportGunWeapon == level.weaponnone)
        return "^1None";

    return "^2" + WeaponMenuName(player.TeleportGunWeapon);
}

SetTeleportGunWeapon(weapon, player)
{
    menu = self getCurrent();
    curs = self getCursor();

    if(IsDefined(player.TeleportGunWeapon) && player.TeleportGunWeapon == weapon)
        player.TeleportGunWeapon = undefined;
    else
        player.TeleportGunWeapon = weapon;

    self RefreshMenu(menu, curs, true);
}

TeleportGunIndicator(player)
{
    player.TeleportGunHideIndicator = BoolVar(player.TeleportGunHideIndicator);

    if(Is_True(player.TeleportGunHideIndicator))
        player TeleportGunDestroyIndicator();
}

TeleportGun(player)
{
    player notify("EndTeleportGun");
    player endon("disconnect");

    player.TeleportGun = BoolVar(player.TeleportGun);

    if(!Is_True(player.TeleportGun))
    {
        player TeleportGunDestroyIndicator();
        return;
    }

    if(!IsDefined(player.TeleportGunWeapon) || player.TeleportGunWeapon == level.weaponnone)
    {
        current = player GetCurrentWeapon();

        if(!IsDefined(current) || current == level.weaponnone)
        {
            player.TeleportGun = BoolVar(player.TeleportGun);
            return self iPrintlnBold("^1ERROR: ^7Pick A Weapon For The Teleport Gun First");
        }

        //Nothing picked yet, so it binds to whatever is being held right now
        player.TeleportGunWeapon = current;
        self iPrintlnBold("Teleport Gun Set To ^2" + WeaponMenuName(current));
    }

    player endon("EndTeleportGun");
    player thread TeleportGunIndicatorDisplay();

    while(Is_True(player.TeleportGun))
    {
        player waittill("weapon_fired", firedWeapon);

        if(!IsDefined(player.TeleportGunWeapon))
            continue;

        weapon = IsDefined(firedWeapon) ? firedWeapon : player GetCurrentWeapon();

        if(!IsDefined(weapon) || weapon != player.TeleportGunWeapon)
            continue;

        player SafeSetOrigin(player TraceBullet());
        player PlayTeleportEffect();
    }
}

TeleportGunIndicatorDisplay()
{
    self endon("disconnect");
    self endon("EndTeleportGun");

    while(Is_True(self.TeleportGun))
    {
        if(Is_True(self.TeleportGunHideIndicator) || !Is_Alive(self) || !IsDefined(self.TeleportGunWeapon))
        {
            self TeleportGunDestroyIndicator();
            wait 0.25;
            continue;
        }

        if(!IsDefined(self.TeleportGunUI))
            self.TeleportGunUI = self createText("default", 1.2, 3, "", "BOTTOM_RIGHT", -25, -68, 1, self.MainTheme);

        equipped = (self GetCurrentWeapon() == self.TeleportGunWeapon);
        str = equipped ? "[ TELEPORT GUN ]" : "TELEPORT GUN: " + WeaponMenuName(self.TeleportGunWeapon);

        if(IsDefined(self.TeleportGunUI) && self.TeleportGunUI.text != str)
        {
            self.TeleportGunUI SetTextString(str);
            self.TeleportGunUI.color = equipped ? GetColorVec(self.MainTheme) : (0.6, 0.6, 0.6);
        }

        wait 0.1;
    }

    self TeleportGunDestroyIndicator();
}

TeleportGunDestroyIndicator()
{
    if(IsDefined(self.TeleportGunUI))
    {
        self.TeleportGunUI DestroyHud();
        self.TeleportGunUI = undefined;
    }
}




SaveAndLoad(player)
{
    player endon("disconnect");

    player.SaveAndLoad = BoolVar(player.SaveAndLoad);

    if(Is_True(player.SaveAndLoad))
    {
        //One-shot prints, so they carry the default PC keys -- "Action Slot 3" alone names nothing a
        //keyboard player recognises, and this text is gone before they can experiment.
        player iPrintlnBold("Press [Action Slot 3 (Key 5)] To ^2Save Current Location");
        player iPrintlnBold("Press [Action Slot 2 (Key 2)] To ^2Load Saved Location");

        while(Is_True(player.SaveAndLoad))
        {
            if(!player isInMenu(true))
            {
                if(player ActionslotThreeButtonPressed())
                {
                    player SaveCurrentLocation(player);
                    wait 0.05;
                }

                if(player ActionslotTwoButtonPressed() && IsDefined(player.SavedOrigin))
                {
                    player LoadSavedLocation(player);
                    wait 0.05;
                }
            }

            wait 0.05;
        }
    }
}

SaveCurrentLocation(player)
{
    player.SavedOrigin = player.origin;
    player.SavedAngles = player.angles;
}

LoadSavedLocation(player)
{
    if(!IsDefined(player.SavedOrigin))
    {
        if(player != self)
            self iPrintlnBold("^1ERROR: ^7Player Doesn't Have A Location Saved");
        else
            self iPrintlnBold("^1ERROR: ^7You Have To Save A Location Before Using This Option");

        return;
    }

    //A saved location is somewhere the player was actually stood, so it doesn't need the ground check
    player SetOrigin(player.SavedOrigin);
    player SetPlayerAngles(player.SavedAngles);

    player PlayTeleportEffect();
}

PlayTeleportEffect()
{
    if(!Is_True(self.DisableTeleportEffect))
    {
        PlayFX(level._effect["teleport_splash"], self.origin);
        PlayFX(level._effect["teleport_aoe_kill"], self GetTagOrigin("j_spineupper"));

        self PlaySound("zmb_bgb_abh_teleport_in");
    }
}

GenerateMapTeleports()
{
    map = ReturnMapName();

    if(map != "Unknown") //Feel free to add your own custom teleport locations
    {
        //Teleport Name, Followed By The Origin
        //[< teleport location name >, < (x, y, z) origin >]

        switch(map)
        {
            case "Shadows Of Evil":
                locations = Array("Spawn", (1077.87, -5364.46, 124.719), "Pack 'a' Punch", (2614.68, -2348.33, -351.875), "Prison", (3007, -6542, 296.125));
                break;

            case "The Giant":
                locations = Array("Spawn", (-56.6293, 286.99, 98.125), "Power", (529.258, -1835.94, 61.6158), "Pack 'a' Punch", (-53.7356, 499.323, 101.125), "Prison", (-93.9053, -3268.56, -104.875));
                break;

            case "Der Eisendrache":
                locations = Array("Spawn", (421.786, 559.05, -47.875), "Power", (-27.8228, 2784.15, 848.125), "Pyramid", (-1476.97, 2253.83, 200.2), "Boss Fight Room", (-3182.63, 6962.58, -252.375), "Time Travel Room", (-278.407, 5001.93, 152.125), "Prison", (917.821, 912.26, 144.125));
                break;

            case "Zetsubou No Shima":
                locations = Array("Spawn", (393.455, -3181.32, -501.117), "Power", (-1475.2, 3456.67, -426.877), "Pack 'a' Punch", (246.815, 3818.53, -503.875), "Easter Egg Room", (-1974.675, 767.305, 276.125), "Prison", (2608, 1135, -175.875));
                break;

            case "Gorod Krovi":
                locations = Array("Spawn", (-144, -184, 0.125), "Power", (102, 4969, 144.125), "Pack 'a' Punch", (-2967, 21660, 0.125), "Prison", (-2152, 3644, 160.125));
                break;

            case "Revelations":
                locations = Array("Spawn", (-4812, 72, -451.2), "Pack 'a' Punch", (819, 145, -3301.9), "Origins", (-3006, 3470, 1066), "Nacht Der Untoten", (109, 448, -379.6), "Verruckt", (5027, -2366, 230), "Kino Der Toten", (-1393, -9218, -1663.5), "Shangri-La", (-2023, -4151, -1699.5), "Mob Of The Dead", (478, 3301, 1264.125), "Prison", (154, 474, -740.125));
                break;

            case "Nacht Der Untoten":
                locations = Array("Spawn", (53, 415, 5.25), "Prison", (-162, -396, 1.125));
                break;

            case "Verruckt":
                locations = Array("Spawn", (1097, 302, 64.125), "Power", (-357, -219, 226.125), "Prison", (1154, 791, 64.125));
                break;

            case "Shi No Numa":
                locations = Array("Spawn", (10267, 514, -528.875), "Out Of The Map", (12374, 4523, -664.875), "Under The Map", (11838, -1614, -1217.94), "Prison", (12500, -939, -644.875));
                break;

            case "Kino Der Toten":
                locations = Array("Spawn", (13.2366, -1262.8, 90.125), "Power", (-619.298, 1391.23, -15.875), "Pack 'a' Punch", (5.74551, -376.756, 320.125), "Air Force Room", (1154.75, 2650.46, -367.875), "Surgical Room", (1948.13, -2204.91, 136.125), "Samantha's Room", (-2636.31, 189.825, 52.125), "Samantha's Red Room", (-2620.55, -1106.91, 53.3851), "Prison", (-1590.36, -4760.5, -167.875));
                break;

            case "Ascension":
                locations = Array("Spawn", (-512, 3, -484.875), "Power", (-464, 1028, 220.125), "Pack 'a' Punch", (487, 389, -303.875), "Prison", (-228, 1306, -485.875));
                break;

            case "Shangri-La":
                locations = Array("Spawn", (-10, -740, 20.125), "Pack 'a' Punch", (-2, 381, 289.125), "Prison", (1052, 1275, -547.875));
                break;

            case "Moon":
                locations = Array("Earth Spawn", (22250, -38663, -679.875), "Moon Spawn", (-4, 32, -1.875), "Power", (42, 3100, -587.875), "Dome", (-162, 6893, 0.45), "Prison", (743, 966, -220.875));
                break;

            case "Origins":
                locations = Array("Spawn", (2698.43, 5290.48, -346.219), "Staff Chamber", (-2.4956, -2.693, -751.875), "The Crazy Place", (10334.5, -7891.93, -411.875), "Lightning Tunnel", (-3234, -372, -188), "Wind Tunnel", (3330, 1227, -343), "Fire Tunnel", (3064, 4395, -599), "Ice Tunnel", (1431, -1728, -121), "Robot Head: Odin", (-6759.17, -6541.72, 159.375), "Robot Head: Thor", (-6223.59, -6547.65, 159.375), "Robot Head: Freya", (-5699.83, -6540.03, 159.375), "Prison", (-3142.11, 1125.09, -63.875));
                break;

            case "Mob Of The Dead":
                locations = Array("Spawn", (-2185.649, 5548.136, 2688.125), "Pack 'a' Punch(Bridge)", (-10931.269, 31045.974, 3800.125), "Roof", (115.627, 4876.537, 3052.125), "Prison", (-2744.295, 3911.298, 2792.125));
                break;

            case "Die Rise":
                locations = Array("Spawn", (-880.691, 362.408, 1808.125), "Power", (460.962, -1024.275, -287.875), "Bank Showers", (0.08, -394.350, -287.875), "Prison", (-200.960, -1127.386, 944.125));
                break;

            case "Bus Depot":
                locations = Array("Spawn", (1444.05, 4467.5, 0.125), "Power", (1272.86, 4339.175, -151.625), "Pack 'a' Punch", (3121.84, 1892.9, 21.812), "Prison", (-484.175, 260.947, 0.125));
                break;

            case "Tunnel":
                locations = Array("Spawn", (1490.38, -2368.4, 275.8), "Power", (3952.9, -1431.5, 72.125), "Pack 'a' Punch", (1444.7, -449.98, 103.19), "Prison", (2175, -2836.6, 320.125));
                break;

            case "Diner":
                locations = Array("Spawn", (7583.19, -12471.09, -0.625), "Power", (10258.39, -12906.60, 95.125), "Pack 'a' Punch", (5171.02, -13046.58, 0.64), "Prison", (5516.14, -19922.40, -115.875));
                break;

            case "Farm":
                locations = Array("Spawn", (4924.46, -586.4, 80.92), "Power", (7154.933, 1721.47, -487.875), "Pack 'a' Punch", (6463.42, 1914.62, -487.875), "Prison", (5152.64, 2035.49, -247.875));
                break;

            case "Der Riese: Declassified":
                locations = Array("Spawn", (-51.78, 305.3, 98.375), "Power", (530.13, -1810.82, 61.125), "Pack 'a' Punch", (-55.18, 511, 101.125), "Prison", (5454.43, -20.8, -271.875), "Kino Der Toten", (28491.7, -1889, -323.16), "Nacht Der Untoten", (24360.625, -10584, -872.52), "Richtofen's Lab", (23457.99, 961.57, 57.21), "Samantha's Bedroom", (23346.86, -1918.75, 174.125), "Forest", (27320.9, -10309.79, -879.73), "Boss Fight", (41130, 37102.87, -1995.35));
                break;

            case "Leviathan":
                locations = Array("Spawn", (-789.95, -29.18, -484.875));
                break;
        }

        return locations;
    }
}

//Points of Interest -- the places actually worth teleporting to, instead of every player spawn point
//on the map. Perk machines on every map, plus Origins' soul boxes, generators and gateways.
//
//Every source below is one the menu already reads successfully somewhere else -- the perk machines
//from the teleport landmark builder, the other three from the Origins page -- so none of these entity
//names is a guess. Anything a map does not have simply yields nothing.
BuildPointsOfInterest()
{
    if(IsDefined(level.menu_pointsOfInterest))
        return level.menu_pointsOfInterest;

    level.menu_pointsOfInterest = [];

    perks = GetEntArray("zombie_vending", "targetname");

    if(IsDefined(perks) && perks.size)
    {
        for(a = 0; a < perks.size; a++)
        {
            if(!IsDefined(perks[a]) || !IsDefined(perks[a].origin) || !IsDefined(perks[a].script_noteworthy))
                continue;

            name = ReturnPerkName(CleanString(perks[a].script_noteworthy));

            if(!IsDefined(name) || name == "Unknown Perk")
                name = CleanString(perks[a].script_noteworthy);

            level.menu_pointsOfInterest = AddPointOfInterest(level.menu_pointsOfInterest, name, perks[a].origin);
        }
    }

    boxes = GetEntArray("foot_box", "script_noteworthy");

    if(IsDefined(boxes) && boxes.size)
    {
        for(a = 0; a < boxes.size; a++)
        {
            if(IsDefined(boxes[a]) && IsDefined(boxes[a].origin) && IsDefined(boxes[a].script_int))
                level.menu_pointsOfInterest = AddPointOfInterest(level.menu_pointsOfInterest, ReturnSoulBoxName(boxes[a].script_int) + " Soul Box", boxes[a].origin);
        }
    }

    gens = struct::get_array("s_generator", "targetname");

    if(IsDefined(gens) && gens.size)
    {
        for(a = 0; a < gens.size; a++)
        {
            if(IsDefined(gens[a]) && IsDefined(gens[a].origin) && IsDefined(gens[a].script_int))
                level.menu_pointsOfInterest = AddPointOfInterest(level.menu_pointsOfInterest, "Generator " + gens[a].script_int, gens[a].origin);
        }
    }

    pads = struct::get_array("trigger_teleport_pad", "targetname");

    if(IsDefined(pads) && pads.size)
    {
        for(a = 0; a < pads.size; a++)
        {
            if(IsDefined(pads[a]) && IsDefined(pads[a].origin))
                level.menu_pointsOfInterest = AddPointOfInterest(level.menu_pointsOfInterest, "Gateway " + (a + 1), pads[a].origin);
        }
    }

    return level.menu_pointsOfInterest;
}

AddPointOfInterest(list, name, origin)
{
    if(!IsDefined(name) || !IsDefined(origin))
        return list;

    entry = SpawnStruct();

    entry.origin = origin;
    entry.angles = (0, 0, 0);
    entry.menuName = name;

    list[list.size] = entry;

    return list;
}
