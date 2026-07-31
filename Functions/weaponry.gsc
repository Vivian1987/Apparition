PopulateWeaponry(menu, player)
{
    switch(menu)
    {
        case "Weaponry":
            weapons = Array("Assault Rifles", "Sub Machine Guns", "Light Machine Guns", "Sniper Rifles", "Shotguns", "Pistols", "Launchers", "Specials");

            self addMenu(menu);

                if(!IsVerkoMap())
                {
                    self addOpt("Options", ::newMenu, "Weapon Options");
                    self addOpt("Attachments", ::newMenu, "Weapon Attachments");
                    self addOpt("Loadout", ::newMenu, "Weapon Loadout");
                    self addOpt("Camo", ::newMenu, "Weapon Camo");
                    self addOpt("AAT", ::newMenu, "Weapon AAT");
                }
                else
                {
                    self addOpt("Take Current Weapon", ::TakeCurrentWeapon, player);
                    self addOpt("Take All Weapons", ::TakePlayerWeapons, player);
                    self addOptSlider("Drop Current Weapon", ::DropCurrentWeapon, Array("Take", "Don't Take"), player);
                    self addOptSlider("Pack 'a' Punch Current Weapon", ::VerkoPackCurrentWeapon, Array("None", "Upgrade", "Mastery"), player);
                }

                self addOpt("");
                self addOpt("Equipment", ::newMenu, "Equipment Menu");

                if(!IsVerkoMap())
                {
                    for(a = 0; a < weapons.size; a++)
                        self addOpt(weapons[a], ::newMenu, weapons[a]);
                }
                else
                {
                    for(a = 0; a < level.var_21b77150.size; a++)
                        self addOptBool(player HasWeapon1(GetWeapon(level.var_21b77150[a])), level.var_7df703ba[a], ::GivePlayerWeapon, GetWeapon(level.var_21b77150[a]), player);
                }
            break;
        
        case "Weapon Options":
            self addMenu("Options");
                self addOpt("Take Current Weapon", ::TakeCurrentWeapon, player);
                self addOpt("Take All Weapons", ::TakePlayerWeapons, player);
                self addOptSlider("Drop Current Weapon", ::DropCurrentWeapon, Array("Take", "Don't Take"), player);
                self addOptBool(player zm_weapons::is_weapon_upgraded(player GetCurrentWeapon()), "Pack 'a' Punch Current Weapon", ::PackCurrentWeapon, player);
            break;
        
        case "Weapon Loadout":
            self addMenu("Loadout");
                self addOpt("Save Primary Weapon", ::SaveCurrentLoadout, "Primary", player);
                self addOpt("Save Secondary Weapon", ::SaveCurrentLoadout, "Secondary", player);
                self addOpt("Save Primary Offhand", ::SaveCurrentLoadout, "Primary Offhand", player);
                self addOpt("Save Secondary Offhand", ::SaveCurrentLoadout, "Secondary Offhand", player);
                self addOpt("");
                self addOpt("Reset", ::ClearLoadout, player);
            break;
        
        case "Weapon Camo":
            self addMenu("Camo");
                self addOptBool(player.FlashingCamo, "Flashing Camo", ::FlashingCamo, player);
                self addOpt("");

                skip = Array(37, 72, 127, 128, 129, 130); //These are camos that aren't in the game anymore, so they will be skipped

                for(a = 0; a < 139; a++)
                {
                    if(isInArray(skip, a))
                        continue;
                    
                    self addOpt((ReturnCamoName((a + 45)) == "" || IsSubStr(ReturnCamoName((a + 45)), "PLACEHOLDER") || ReturnCamoName((a + 45)) == "MPUI_CAMO_LOOT_CONTRACT") ? CleanString(ReturnRawCamoName((a + 45))) : ReturnCamoName((a + 45)), ::SetPlayerCamo, a, player);
                }
            break;
        
        case "Weapon Attachments":
            weapon = player GetCurrentWeapon();
            
            self addMenu("Attachments");

                if(IsDefined(weapon.supportedAttachments) && weapon.supportedAttachments.size)
                {
                    foreach(attachment in weapon.supportedAttachments)
                    {
                        name = ReturnAttachmentName(attachment);

                        if(!IsDefined(name) || name == "" || attachment == "dw")
                            continue;
                        
                        if(attachment == "none")
                            self addOpt(name, ::GivePlayerAttachment, attachment, player);
                        else
                            self addOptBool((IsDefined(weapon.attachments) && isInArray(weapon.attachments, attachment)), name, ::GivePlayerAttachment, attachment, player);
                    }
                }
                else
                {
                    self addOpt("No Supported Attachments Found");
                }
            break;
        
        case "Weapon AAT":
            keys = GetArrayKeys(level.aat);
            
            self addMenu("AAT");
                
                if(IsDefined(keys) && keys.size)
                {
                    for(a = 0; a < keys.size; a++)
                    {
                        if(IsDefined(keys[a]) && level.aat[keys[a]].name != "none")
                            self addOptBool((IsDefined(player.aat[player aat::get_nonalternate_weapon(player GetCurrentWeapon())]) && player.aat[player aat::get_nonalternate_weapon(player GetCurrentWeapon())] == keys[a]), CleanString(level.aat[keys[a]].name), ::GiveWeaponAAT, keys[a], player);
                    }
                }
            break;
        
        case "Equipment Menu":
            if(IsDefined(level.zombie_include_equipment))
                include_equipment = GetArrayKeys(level.zombie_include_equipment);

            equipment = ArrayCombine(level.zombie_lethal_grenade_list, level.zombie_tactical_grenade_list, 0, 1);
            keys = GetArrayKeys(equipment);

            self addMenu("Equipment");

                if(IsDefined(keys) && keys.size || IsDefined(include_equipment) && include_equipment.size)
                {
                    foreach(index, weapon in GetArrayKeys(level.zombie_weapons))
                    {
                        if(isInArray(equipment, weapon))
                            self addOptBool(player HasWeapon(weapon), weapon.displayname, ::GivePlayerEquipment, weapon, player);
                    }

                    if(IsDefined(include_equipment) && include_equipment.size)
                    {
                        foreach(weapon in include_equipment)
                            self addOptBool(player HasWeapon(weapon), weapon.displayname, ::GivePlayerEquipment, weapon, player);
                    }
                }
            break;
    }
}

//allPlayers hands the picked weapon to everyone instead of one player. Same class filtering either
//way, so the two lists can never drift apart.
PopulateWeaponCategoryMenu(menu, index, player, allPlayers)
{
    if(!IsDefined(index) || index < 0)
        return;

    self addMenu(Is_True(allPlayers) ? (menu + " (All Players)") : menu);

    weaponClasses = Array("assault", "smg", "lmg", "sniper", "cqb", "pistol", "launcher", "special");
    weaponReclass = Array("ar", "smg", "lmg", "sniper", "shotgun", "pistol", "launcher", "special");

    //What the loop below actually put on the page. The named entries after it are fallbacks for
    //weapons the map doesn't register on its own -- but the box aliasing DOES register some of them
    //(the Death Machine arrives that way whenever the Startup Preset rebuilds the box, which is on
    //by default), and the fallback then listed the same gun a second time.
    listed = [];
    listedNames = [];

    foreach(weapon in GetArrayKeys(level.zombie_weapons))
    {
        if(!IsDefined(weapon) || weapon == level.weaponnone)
            continue;
        
        if(Is_True(weapon.isgrenadeweapon) || IsSubStr(weapon.name, "knife") || IsSubStr(weapon.name, "upgraded"))
            continue;
        
        zmClass = zm_utility::GetWeaponClassZM(weapon);
        newClass = undefined;

        if(zmClass == "weapon_pistol")
        {
            weapTok = StrTok(weapon.name, "_");
            newClass = weapTok[0];

            if(!isInArray(weaponReclass, newClass))
            {
                zmClass = "weapon_special";
            }
            else
            {
                for(a = 0; a < weaponReclass.size; a++)
                {
                    if(weaponReclass[a] == newClass)
                        zmClass = "weapon_" + weaponClasses[a];
                }
            }
        }

        if(zmClass != "weapon_" + weaponClasses[index])
            continue;

        //Shared with the box lists so a weapon reads the same everywhere, staff names included
        weaponName = BoxWeaponName(weapon);

        //Two different weapon entries can resolve to the SAME display name -- a base gun and a
        //build-kit variant, or a weapon the box aliasing registered a second time under its own key.
        //Both would draw as two identical rows. One row per name, first one wins.
        if(isInArray(listedNames, weaponName))
            continue;

        //No checkbox in all-players mode -- there's no single player whose inventory it could reflect
        if(Is_True(allPlayers))
            self addOpt(weaponName, ::GiveAllPlayersWeapon, weapon);
        else
            self addOptBool(player HasWeapon1(weapon), weaponName, ::GivePlayerWeapon, weapon, player);

        listed[listed.size] = weapon;
        listedNames[listedNames.size] = weaponName;
    }

    if(menu == "Specials")
    {
        minigun = GetWeapon("minigun");

        if(IsDefined(minigun) && minigun != level.weaponnone && !isInArray(listed, minigun))
        {
            if(Is_True(allPlayers))
                self addOpt(minigun.displayname, ::GiveAllPlayersWeapon, minigun);
            else
                self addOptBool(player HasWeapon1(minigun), minigun.displayname, ::GivePlayerWeapon, minigun, player);
        }

        //The upgraded monkey bomb. Registered under its internal name rather than a readable one,
        //so it never showed up in any weapon list despite being a working, givable weapon.
        monkey = GetWeapon("dubprime8");

        if(IsWeaponAvailable("dubprime8"))
        {
            if(Is_True(allPlayers))
                self addOpt("Upgraded Monkey Bomb", ::GiveAllPlayersEquipment, monkey);
            else
                self addOptBool(player HasWeapon(monkey), "Upgraded Monkey Bomb", ::GivePlayerEquipment, monkey, player);
        }

        if(ReturnMapName() == "Shadows Of Evil")
        {
            teslaGun = GetWeapon("tesla_gun");

            //Same fallback, same duplicate risk once the box has aliased it
            if(IsDefined(teslaGun) && teslaGun != level.weaponnone && !isInArray(listed, teslaGun))
            {
                if(Is_True(allPlayers))
                    self addOpt(teslaGun.displayname, ::GiveAllPlayersWeapon, teslaGun);
                else
                    self addOptBool(player HasWeapon1(teslaGun), teslaGun.displayname, ::GivePlayerWeapon, teslaGun, player);
            }
        }
    }
}


//Hands one weapon to the whole lobby. Threaded per player by AllPlayersFunction, and the host is
//included -- "all players" that skips you isn't what anyone means by it here.
GiveAllPlayersWeapon(weapon)
{
    if(!IsDefined(weapon))
        return;

    self AllPlayersFunction(::GiveWeaponToPlayer, weapon, undefined, true);

    name = (IsDefined(weapon.displayname) && MakeLocalizedString(weapon.displayname) != "") ? MakeLocalizedString(weapon.displayname) : weapon.name;
    self iPrintlnBold("All Players Given ^2" + name);
}




//On-demand version of the empty spawn pistol: parks EVERY carried gun's clip AND reserve at 0 so
//the fire key can't shoot or start a reload while scrolling, whichever weapon happens to be raised.
//Unchecking hands each one its exact counts back. Both counts are needed per weapon -- with reserve
//left, an empty-clip trigger pull just starts a reload.
//
//Stored as three parallel arrays rather than one weapon, because emptying only the raised gun left
//the other one live and the fire key still discharged it after a weapon switch.
IsHeldWeaponEmptied(player)
{
    if(!IsDefined(player.EmptiedList) || !player.EmptiedList.size)
        return false;

    //An emptied weapon can leave the inventory without passing through here -- the weapon limit
    //takes it on the next buy. Forgetting it then matters: re-acquiring the same gun later would
    //otherwise show a ticked "Emptied" box on a full weapon, and unticking it would write the old
    //saved counts over the real ones. Only forget once NONE of them are still carried.
    for(a = 0; a < player.EmptiedList.size; a++)
    {
        if(IsDefined(player.EmptiedList[a]) && player HasWeapon(player.EmptiedList[a]))
            return true;
    }

    player.EmptiedList = undefined;
    player.EmptiedClips = undefined;
    player.EmptiedStocks = undefined;

    return false;
}

EmptyHeldWeapon(player)
{
    if(IsHeldWeaponEmptied(player))
    {
        for(a = 0; a < player.EmptiedList.size; a++)
        {
            weapon = player.EmptiedList[a];

            if(!IsDefined(weapon) || !player HasWeapon(weapon))
                continue;

            //A Max Ammo picked up while emptied beats the stored count -- never hand back less than
            //the player already has
            if(IsDefined(player.EmptiedClips[a]) && player.EmptiedClips[a] > player GetWeaponAmmoClip(weapon))
                player SetWeaponAmmoClip(weapon, player.EmptiedClips[a]);

            if(IsDefined(player.EmptiedStocks[a]) && player.EmptiedStocks[a] > player GetWeaponAmmoStock(weapon))
                player SetWeaponAmmoStock(weapon, player.EmptiedStocks[a]);
        }

        player.EmptiedList = undefined;
        player.EmptiedClips = undefined;
        player.EmptiedStocks = undefined;

        return self iPrintlnBold("Held Weapons ^2Refilled");
    }

    list = [];
    clips = [];
    stocks = [];

    foreach(weapon in player GetWeaponsListPrimaries())
    {
        if(!IsDefined(weapon) || IsDefined(level.weaponnone) && weapon == level.weaponnone)
            continue;

        //Melee has no ammo to park, and the knife check keeps the bare fists out of the record
        if(IsSubStr(weapon.name, "knife") || IsDefined(level.weaponbasemelee) && weapon == level.weaponbasemelee)
            continue;

        list[list.size] = weapon;
        clips[clips.size] = player GetWeaponAmmoClip(weapon);
        stocks[stocks.size] = player GetWeaponAmmoStock(weapon);

        player SetWeaponAmmoClip(weapon, 0);
        player SetWeaponAmmoStock(weapon, 0);
    }

    if(!list.size)
        return self iPrintlnBold("^1ERROR: ^7No Weapons To Empty");

    player.EmptiedList = list;
    player.EmptiedClips = clips;
    player.EmptiedStocks = stocks;

    self iPrintlnBold("Held Weapons ^1Emptied");
}

TakeCurrentWeapon(player)
{
    weapon = player GetCurrentWeapon();

    if(!IsDefined(weapon) || weapon == level.weaponnone || IsDefined(level.weaponbasemelee) && weapon == level.weaponbasemelee || IsSubStr(weapon.name, "_knife"))
        return;
    
    player TakeWeapon(weapon);
}

TakePlayerWeapons(player)
{
    foreach(weapon in player GetWeaponsList(1))
    {
        if(!IsDefined(weapon) || weapon == level.weaponnone || IsDefined(level.weaponbasemelee) && weapon == level.weaponbasemelee || IsSubStr(weapon.name, "_knife"))
            continue;
        
        player TakeWeapon(weapon);
    }
}

DropCurrentWeapon(type, player)
{
    weapon = player GetCurrentWeapon();
    clip = player GetWeaponAmmoClip(player GetCurrentWeapon());
    stock = player GetWeaponAmmoStock(player GetCurrentWeapon());

    if(IsDefined(player.aat[player aat::get_nonalternate_weapon(weapon)]))
        aat = player.aat[player aat::get_nonalternate_weapon(weapon)];

    player DropItem(weapon);

    if(type == "Don't Take")
    {
        newWeapon = player zm_weapons::weapon_give(weapon, false, false, true);
    
        if(!IsDefined(newWeapon))
            return;

        if(IsDefined(weapon.savedCamo))
            SetPlayerCamo(weapon.savedCamo, player);
        
        if(IsDefined(aat))
            player aat::acquire(weapon, aat);
        
        player SetWeaponAmmoClip(newWeapon, clip);
        player SetWeaponAmmoStock(newWeapon, stock);

        if(!IsSubStr(newWeapon.name, "_knife"))
            player SetSpawnWeapon(newWeapon, true);
    }
}

PackCurrentWeapon(player, buildKit = true)
{
    player endon("disconnect");

    originalWeapon = player GetCurrentWeapon();

    if(!IsDefined(originalWeapon) || !zm_weapons::can_upgrade_weapon(originalWeapon))
        return self iPrintlnBold("^1ERROR: ^7Invalid Weapon");

    newWeapon = !zm_weapons::is_weapon_upgraded(player GetCurrentWeapon()) ? zm_weapons::get_upgrade_weapon(player GetCurrentWeapon()) : zm_weapons::get_base_weapon(player GetCurrentWeapon());

    if(!IsDefined(newWeapon))
        return;

    base_weapon = newWeapon;
    upgraded = 0;

    if(zm_weapons::is_weapon_upgraded(newWeapon))
    {
        upgraded = 1;
        base_weapon = zm_weapons::get_base_weapon(newWeapon);
    }

    if(zm_weapons::is_weapon_included(base_weapon))
        force_attachments = zm_weapons::get_force_attachments(base_weapon.rootweapon);

    camo = (!upgraded && IsDefined(originalWeapon.savedCamo) && originalWeapon.savedCamo != level.pack_a_punch_camo_index) ? originalWeapon.savedCamo : upgraded ? level.pack_a_punch_camo_index : undefined;

    if(IsDefined(force_attachments) && force_attachments.size)
    {
        if(upgraded)
        {
            packed_attachments = [];

            packed_attachments[packed_attachments.size] = "extclip";
            packed_attachments[packed_attachments.size] = "fmj";

            force_attachments = ArrayCombine(force_attachments, packed_attachments, 0, 0);
        }

        acvi = 0;
        newWeapon = GetWeapon(newWeapon.rootweapon.name, force_attachments);
        weapon_options = player CalcWeaponOptions(camo, 0, 0);
    }
    else
    {
        if(buildKit)
        {
            newWeapon = player GetBuildKitWeapon(newWeapon, upgraded);
            weapon_options = player GetBuildKitWeaponOptions(newWeapon, camo);
            acvi = player GetBuildKitAttachmentCosmeticVariantIndexes(newWeapon, upgraded);
        }
        else
        {
            acvi = 0;
            weapon_options = player CalcWeaponOptions(camo, 0, 0);
        }
    }

    if(!IsDefined(newWeapon))
        return;

    newWeapon.savedCamo = camo;

    player TakeWeapon(player GetCurrentWeapon());
    player GiveWeapon(newWeapon, weapon_options, acvi);
    player GiveStartAmmo(newWeapon);
    player SetSpawnWeapon(newWeapon, true);
}

VerkoPackCurrentWeapon(type, player)
{
    currentWeapon = player GetCurrentWeapon();

    if(!IsDefined(currentWeapon) || currentWeapon == level.weaponnone)
        return self iPrintlnBold("^1ERROR: ^7Not A Valid Weapon");
    
    if(isInArray(level.var_21b77150, currentWeapon.name))
    {
        currentArray = level.var_21b77150;

        if(type == "None")
            return;
    }
    else if(isInArray(level.var_2b893b73, currentWeapon.name))
    {
        currentArray = level.var_2b893b73;

        if(type == "Upgrade")
            return;
    }
    else if(isInArray(level.var_23af580e, currentWeapon.name))
    {
        currentArray = level.var_23af580e;

        if(type == "Mastery")
            return;
    }
    else
    {
        return self iPrintlnBold("^1ERROR: Not A Valid Weapon");
    }
    
    weaponIndex = 0;

    for(a = 0; a < currentArray.size; a++)
    {
        if(currentArray[a] == currentWeapon.name)
            weaponIndex = a;
    }
    
    switch(type)
    {
        case "None":
            newWeapon = GetWeapon(level.var_21b77150[weaponIndex]);
            break;
        
        case "Upgrade":
            newWeapon = GetWeapon(level.var_2b893b73[weaponIndex]);
            break;
        
        case "Mastery":
            newWeapon = GetWeapon(level.var_23af580e[weaponIndex]);
            break;
    }
    
    player TakeWeapon(currentWeapon);
    player GiveWeapon(newWeapon);
    player GiveStartAmmo(newWeapon);
    player SetSpawnWeapon(newWeapon, true);
    wait 0.05;

    if(type == "Mastery")
    {
        aatName = VerkoGetAAT(level.var_fc480cef[weaponIndex]);

        if(aatName != "undefined")
            player thread aat::acquire(newWeapon, aatName);
    }
}

VerkoGetAAT(aat)
{
    switch(aat)
    {
        case "deadwire":
            return "zm_aat_dead_wire";
        
        case "blastfurnace":
            return "zm_aat_blast_furnace";
        
        case "thunderwall":
            return "zm_aat_thunder_wall";
        
        case "turned":
            return "zm_aat_turned";
        
        case "fireworks":
            return "zm_aat_fire_works";
        
        case "aethercollapse":
            return "zm_aat_aethercollapse";
        
        default:
            return "undefined";
    }
}

GivePlayerAttachment(attachment, player)
{
    player endon("disconnect");

    weapon = player GetCurrentWeapon();
    attachments = weapon.attachments;

    if(IsDefined(player.aat[player aat::get_nonalternate_weapon(weapon)]))
        aat = player.aat[player aat::get_nonalternate_weapon(weapon)];
    
    if(isInArray(attachments, attachment)) //If the weapon has the attachment, it will be removed
    {
        attachments = ArrayRemove(attachments, attachment);
    }
    else //If the weapon doesn't have the attachment, it will be added
    {
        if(!IsValidCombination(attachments, attachment))
        {
            invalid = GetInvalidAttachments(attachments, attachment);

            if(IsDefined(invalid) && invalid.size)
            {
                for(a = 0; a < invalid.size; a++)
                    attachments = ArrayRemove(attachments, invalid[a]);
            }
        }
        
        array::add(attachments, attachment, 0);

        if(attachments.size > 8)
            return self iPrintlnBold("^1ERROR: ^7Attachment Limit Reached");
    }

    newWeapon = GetWeapon(weapon.rootweapon.name, attachments);
    camo = IsDefined(weapon.savedCamo) ? weapon.savedCamo : 0;
    weapon_options = player CalcWeaponOptions(camo, 0, 0);
    newWeapon.savedCamo = camo;
    
    player TakeWeapon(weapon);
    player GiveWeapon(newWeapon, weapon_options);
    player SetSpawnWeapon(newWeapon, true);

    if(IsDefined(aat))
        player aat::acquire(newWeapon, aat);
}

IsValidCombination(attachments, attachment)
{
    valid = ReturnAttachmentCombinations(attachment);
    tokens = StrTok(valid, " ");

    for(a = 0; a < attachments.size; a++)
    {
        if(!isInArray(tokens, attachments[a]))
            return false;
    }
    
    return true;
}

GetInvalidAttachments(attachments, attachment)
{
    valid = ReturnAttachmentCombinations(attachment);
    tokens = StrTok(valid, " ");

    invalid = [];

    for(a = 0; a < attachments.size; a++)
    {
        if(!isInArray(tokens, attachments[a]))
            array::add(invalid, attachments[a], 0);
    }
    
    return invalid;
}

SaveCurrentLoadout(type, player)
{
    userID = player GetXUID();

    if(!IsSubStr(ToLower(type), "offhand"))
    {
        weapon = player GetCurrentWeapon();

        if(!IsDefined(weapon) || weapon == level.weaponnone || weapon == level.weaponbasemelee || IsSubStr(weapon.name, "_knife"))
            return self iPrintlnBold("^1ERROR: ^7Invalid Weapon");

        if(IsDefined(weapon.attachments) && weapon.attachments.size)
        {
            attachments = "";

            foreach(index, attachment in weapon.attachments)
                attachments += (index == (weapon.attachments.size - 1)) ? attachment : attachment + ";";
        }
        else
        {
            attachments = "none";
        }
        
        SetDvar("Loadout_" + type + "_" + userID, zm_weapons::get_base_weapon(weapon).name);
        SetDvar("Loadout_" + type + "_Attachments_" + userID, attachments);
        SetDvar("Loadout_" + type + "_Camo_" + userID, IsDefined(weapon.savedCamo) ? weapon.savedCamo : 0);
        SetDvar("Loadout_" + type + "_Upgraded_" + userID, zm_weapons::is_weapon_upgraded(weapon));
        SetDvar("Loadout_" + type + "_AAT_" + userID, IsDefined(player.aat[player aat::get_nonalternate_weapon(weapon)]) ? player.aat[player aat::get_nonalternate_weapon(weapon)] : "none");
    }
    else
    {
        saveType = (type == "Primary Offhand") ? "primary_offhand" : "secondary_offhand";
        weapon = (type == "Primary Offhand") ? player zm_utility::get_player_lethal_grenade() : player zm_utility::get_player_tactical_grenade();
        
        if(!IsDefined(weapon) || weapon == level.weaponnone)
            return self iPrintlnBold("^1ERROR: ^7Invalid Offhand");
        
        SetDvar("Loadout_" + saveType + "_" + userID, weapon.name);
    }
    
    SetDvar("Apparition_Loadout_" + userID, 1);
    self iPrintlnBold(type + " ^2Saved");
}

ClearLoadout(player)
{
    userID = player GetXUID();
    saved = GetDvarInt("Apparition_Loadout_" + userID);

    if(!IsDefined(saved) || !saved)
        return;
    
    types = Array("Primary", "Secondary");

    SetDvar("Apparition_Loadout_" + userID, 0);

    foreach(type in types)
    {
        SetDvar("Loadout_" + type + "_" + userID, "");
        SetDvar("Loadout_" + type + "_Attachments_" + userID, "");
        SetDvar("Loadout_" + type + "_Camo_" + userID, 0);
        SetDvar("Loadout_" + type + "_Upgraded_" + userID, 0);
        SetDvar("Loadout_" + type + "_AAT_" + userID, "");
    }

    types = Array("primary_offhand", "secondary_offhand");

    foreach(type in types)
        SetDvar("Loadout_" + type + "_" + userID, "");
    
    self iPrintlnBold("Loadout ^2Cleared");
}

GivePlayerLoadout()
{
    self endon("disconnect");

    userID = self GetXUID();
    
    if(GetDvarInt("Apparition_Loadout_" + userID))
    {
        types = Array("Secondary", "Primary");
        first = true;

        foreach(type in types)
        {
            weapon = GetDvarString("Loadout_" + type + "_" + userID);

            if(!IsDefined(weapon) || weapon == "" || !isInArrayKeys(level.zombie_weapons, GetWeapon(weapon)))
                continue;
            
            if(first)
            {
                foreach(primary in self GetWeaponsListPrimaries())
                {
                    if(!IsDefined(primary) || primary == level.weaponnone || primary == level.weaponbasemelee || IsSubStr(primary.name, "_knife"))
                        continue;
                    
                    self TakeWeapon(primary);
                }

                first = false;
            }

            newWeapon = GivePlayerWeapon(GetWeapon(weapon), self);

            if(IsDefined(newWeapon.attachments) && newWeapon.attachments.size) //Fix for build kit attachments conflicting saved attachments
            {
                attachments = [];
                baseWeapon = GetWeapon(newWeapon.rootweapon.name, attachments);

                self TakeWeapon(newWeapon);
                self GiveWeapon(baseWeapon);
                self SetSpawnWeapon(baseWeapon, true);
            }

            if(GetDvarInt("Loadout_" + type + "_Upgraded_" + userID))
                PackCurrentWeapon(self, false);
            
            weaponCamo = GetDvarInt("Loadout_" + type + "_Camo_" + userID);

            if(weaponCamo)
            {
                newWeapon.savedCamo = weaponCamo;
                SetPlayerCamo(weaponCamo, self);
            }

            weaponAAT = GetDvarString("Loadout_" + type + "_AAT_" + userID);

            if(IsDefined(weaponAAT) && weaponAAT != "" && weaponAAT != "none")
                GiveWeaponAAT(weaponAAT, self);
            
            weaponAttachments = GetDvarString("Loadout_" + type + "_Attachments_" + userID);

            if(IsDefined(weaponAttachments) && weaponAttachments != "" && weaponAttachments != "none")
            {
                attachments = StrTok(weaponAttachments, ";");

                for(a = 0; a < attachments.size; a++)
                    GivePlayerAttachment(attachments[a], self);
            }
        }

        level flag::wait_till("initial_blackscreen_passed");
        wait 4;

        types = Array("primary_offhand", "secondary_offhand");

        foreach(type in types)
        {
            weapon = GetDvarString("Loadout_" + type + "_" + userID);

            if(!IsDefined(weapon) || weapon == "" || weapon == level.weaponnone || !isInArrayKeys(level.zombie_weapons, GetWeapon(weapon)) && !isInArrayKeys(level.zombie_include_equipment, GetWeapon(weapon)))
                continue;
            
            if(self HasWeapon(GetWeapon(weapon)))
            {
                self GiveStartAmmo(GetWeapon(weapon));
                continue;
            }
            
            GivePlayerEquipment(GetWeapon(weapon), self);
            self GiveStartAmmo(GetWeapon(weapon));
        }
    }
}

//CanTakeCamo -- true only for the weapon classes that actually carry a camo material. Wonder and
//hero weapons (Thundergun, Ray Gun, staffs, bows...) are ported/bespoke assets with no camo blend
//layer, so no options integer will ever recolour them -- that is an ASSET limit, not something GSC
//can change. Equipment, mines, melee and powerup weapons are the same. Everything else is a normal
//gunsmith weapon that does take camo.
CanTakeCamo(weapon)
{
    if(!IsDefined(weapon) || weapon == level.weaponnone)
        return false;

    if(IsSubStr(weapon.name, "_knife") || IsDefined(level.weaponbasemelee) && weapon == level.weaponbasemelee)
        return false;

    if(zm_utility::is_hero_weapon(weapon) || zm_utility::is_melee_weapon(weapon) || zm_utility::is_placeable_mine(weapon) || zm_equipment::is_equipment(weapon))
        return false;

    base = weapon;

    if(zm_weapons::is_weapon_upgraded(base))
        base = zm_weapons::get_base_weapon(base);

    base = zm_weapons::get_nonalternate_weapon(base);

    //Wonder weapons are flagged on the registered struct. The base weapon is the one that carries it.
    if(IsDefined(level.zombie_weapons) && IsDefined(base.rootweapon) && IsDefined(level.zombie_weapons[base.rootweapon]) && Is_True(level.zombie_weapons[base.rootweapon].is_wonder_weapon))
        return false;

    return true;
}

//Restyles the held weapon in place with UpdateWeaponOptions -- the same native the game's own
//scripts use to recolour a weapon already in hand (the Revelations nesting dolls do exactly this).
//This replaced a take-weapon/give-weapon dance that quietly emptied the clip and dropped the AAT
//every time; keeping the weapon in hand means ammo, attachments and AAT are all left alone.
//CalcWeaponOptions(camo, 0, 0) is the canonical camo call and is what stock uses for it.
SetPlayerCamo(camo, player)
{
    weap = player GetCurrentWeapon();

    if(!IsDefined(weap) || weap == level.weaponnone)
        return;

    if(!CanTakeCamo(weap))
        return self iPrintlnBold("^1ERROR: ^7This Weapon Can't Be Recamo'd");

    player UpdateWeaponOptions(weap, player CalcWeaponOptions(camo, 0, 0));

    weap.savedCamo = camo;
}

FlashingCamo(player)
{
    player endon("disconnect");

    player.FlashingCamo = BoolVar(player.FlashingCamo);

    while(Is_True(player.FlashingCamo))
    {
        //CanTakeCamo covers the melee/mine/equipment/hero checks and the wonder-weapon case, so it
        //replaces the long class list that was here and won't spam the "can't recamo" print
        if(!player IsMeleeing() && !player IsSwitchingWeapons() && !player IsReloading() && !player IsSprinting() && !player IsUsingOffhand() && !player zm_utility::has_powerup_weapon() && !player zm_utility::in_revive_trigger() && !player.is_drinking && CanTakeCamo(player GetCurrentWeapon()))
            player UpdateWeaponOptions(player GetCurrentWeapon(), player CalcWeaponOptions(RandomInt(139), 0, 0));
        
        wait 0.25;
    }
}

GiveWeaponAAT(aat, player)
{
    player endon("disconnect");

    if(!IsDefined(player.aat))
        player.aat = [];
    
    if(!IsDefined(player.aat[player aat::get_nonalternate_weapon(player GetCurrentWeapon())]) || player.aat[player aat::get_nonalternate_weapon(player GetCurrentWeapon())] != aat)
    {
        player aat::acquire(player GetCurrentWeapon(), aat);
    }
    else
    {
        player aat::remove(player GetCurrentWeapon());
        player clientfield::set_to_player("aat_current", 0);
    }
}

//Equipment counterpart of GiveAllPlayersWeapon -- host included, same as the weapon version
GiveAllPlayersEquipment(equipment)
{
    if(!IsDefined(equipment))
        return;

    self AllPlayersFunction(::GiveEquipmentToPlayer, equipment, undefined, true);
    self iPrintlnBold("All Players Given ^2" + BoxWeaponName(equipment));
}

//Give-only wrappers for the all-players lists. GivePlayerWeapon and GivePlayerEquipment are
//TOGGLES -- run against someone who already holds that weapon they TAKE it. In the per-player menu
//that is fine and a ticked checkbox says so, but the all-players lists deliberately draw no
//checkbox and announce "given" either way, so anyone already carrying it quietly lost a gun.
GiveWeaponToPlayer(weapon, player)
{
    if(!IsDefined(weapon) || !IsDefined(player) || !IsPlayer(player))
        return;

    if(player HasWeapon1(weapon))
        return;

    GivePlayerWeapon(weapon, player);
}

GiveEquipmentToPlayer(equipment, player)
{
    if(!IsDefined(equipment) || !IsDefined(player) || !IsPlayer(player))
        return;

    if(player HasWeapon(equipment))
        return player GiveStartAmmo(equipment); //Already has it -- top it back up rather than removing it

    player zm_weapons::weapon_give(equipment, false, false, true);
}

GivePlayerEquipment(equipment, player)
{
    if(player HasWeapon(equipment))
        player TakeWeapon(equipment);
    else
        player zm_weapons::weapon_give(equipment, false, false, true);
}

GivePlayerWeapon(weapon, player)
{
    if(player HasWeapon1(weapon))
    {
        weapons = player GetWeaponsList(true);

        if(!IsVerkoMap())
        {
            for(a = 0; a < weapons.size; a++)
            {
                if(zm_weapons::get_base_weapon(weapons[a]) == zm_weapons::get_base_weapon(weapon))
                    weapon = weapons[a];
            }
        }
        else
        {
            for(a = 0; a < weapons.size; a++)
            {
                if(VerkoGetBaseWeapon(weapons[a]) == VerkoGetBaseWeapon(weapon))
                    weapon = weapons[a];
            }
        }

        player TakeWeapon(weapon);
        return;
    }
    
    //VERBATIM the original menu's give path. A "free a slot first" block used to live here -- it
    //took the current weapon, which forces the engine into its own weapon switch, and the give's
    //switch raced against it: weapons appeared for a moment then vanished. Stock weapon_give
    //already handles the weapon limit internally, so nothing needs to happen before it.
    newWeapon = player zm_weapons::weapon_give(weapon, false, false, true);
    player GiveStartAmmo(newWeapon);

    if(!IsSubStr(newWeapon.name, "_knife"))
        player SetSpawnWeapon(newWeapon, true);

    return newWeapon;
}

VerkoGetBaseWeapon(weapon)
{
    if(!isInArray(level.var_2b893b73, weapon.name) && !isInArray(level.var_23af580e, weapon.name))
        return weapon;
    
    if(isInArray(level.var_2b893b73, weapon.name))
        currentArray = level.var_2b893b73;
    else if(isInArray(level.var_23af580e, weapon.name))
        currentArray = level.var_23af580e;
    
    if(!IsDefined(currentArray))
        return weapon;
    
    for(a = 0; a < currentArray.size; a++)
    {
        if(currentArray[a] == weapon.name)
            return GetWeapon(level.var_21b77150[a]);
    }
}

HasWeapon1(weapon)
{
    if(!IsDefined(weapon))
        return false;
    
    weapons = self GetWeaponsList(true);

    if(!IsDefined(weapons) || !weapons.size)
        return false;

    if(!IsVerkoMap())
    {
        for(a = 0; a < weapons.size; a++)
        {
            if(zm_weapons::get_base_weapon(weapons[a]) == zm_weapons::get_base_weapon(weapon))
                return true;
        }
    }
    else
    {
        for(a = 0; a < weapons.size; a++)
        {
            if(VerkoGetBaseWeapon(weapons[a]) == VerkoGetBaseWeapon(weapon))
                return true;
        }
    }

    return false;
}
