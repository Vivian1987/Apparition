PopulateNachtScripts(menu)
{
    switch(menu)
    {
        case "Nacht Der Untoten Scripts":
            self addMenu(menu);
                self addOpt("Craftables", ::newMenu, "Zombie Craftables"); //Craftables live with the map they belong to
                self addOptBool(IsMapEasterEggComplete(), "Complete Easter Egg", ::CompleteMapEasterEgg);
                self addOpt("Easter Egg Steps", ::newMenu, "Easter Egg Steps"); //Run one stage at a time instead of the whole quest
                self addOpt("");
                self addOptBool(level flag::get("snd_zhdegg_completed"), "Samantha's Hide & Seek", ::SamanthasHideAndSeekSong);
                self addOptBool(level.NachtUndoneSong, "Undone Song", ::NachtUndoneSong);
            break;
    }
}

NachtUndoneSong()
{
    if(Is_True(level.NachtUndoneSong))
        return self iPrintlnBold("^1ERROR: ^7Undone Song Already Activated");

    level.NachtUndoneSong = true;
    arry = ArrayCombine(GetEntArray("explodable_barrel", "targetname"), GetEntArray("explodable_barrel", "script_noteworthy"), 0, 1);

    foreach(index, barrel in arry)
        barrel DoDamage(barrel.health + 666, barrel.origin, self);
}
