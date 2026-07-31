PopulateDerRieseScripts(menu)
{
    switch(menu)
    {
        case "Der Riese: Declassified Scripts":
            self addMenu(menu);
                self addOpt("Craftables", ::newMenu, "Zombie Craftables"); //Craftables live with the map they belong to
                self addOptBool(level flag::get("power_on"), "Turn On Power", ::ActivatePower);
            break;
    }
}