PopulateGorodKroviScripts(menu)
{
    switch(menu)
    {
        case "Gorod Krovi Scripts":
            self addMenu(menu);
                self addOpt("Craftables", ::newMenu, "Zombie Craftables"); //Craftables live with the map they belong to
                self addOptBool(IsMapEasterEggComplete(), "Complete Easter Egg", ::CompleteMapEasterEgg);
                self addOpt("Easter Egg Steps", ::newMenu, "Easter Egg Steps"); //Run one stage at a time instead of the whole quest
                self addOpt("");
                self addOptBool(level flag::get("power_on"), "Turn On Power", ::ActivatePower);
                self addOpt("Challenges", ::newMenu, "Map Challenges");
            break;
    }
}

TriggerSophia()
{
}
