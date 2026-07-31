PopulateMenuCustomization(menu)
{
    switch(menu)
    {
        case "Menu Customization":
            self addMenu(menu);
                self addOpt("Menu Credits", ::MenuCredits);
                self addOpt("Open Controls", ::newMenu, "Open Controls");
                self addOpt("Width Editor", ::MenuWidthEditor);
                self addOpt("Length Editor", ::MenuLengthEditor);
                self addOpt("Reposition Menu", ::RepositionMenu);
                self addOpt("Reset Position & Size", ::ResetMenuPosition);
                self addOpt("Menu Instructions", ::newMenu, "Menu Instructions");
                self addOpt("Main Design Color", ::newMenu, "Main Design Color");
                self addOpt("Menu Preferences", ::newMenu, "Menu Preferences");
                self addOpt("Quick Menu Preferences", ::newMenu, "Quick Menu Preferences");
            break;

        //Everything Quick Menu related in one place instead of scattered through Menu Preferences
        case "Quick Menu Preferences":
            self addMenu(menu);
                self addOptBool(self.DisableQM, "Disable Quick Menu", ::DisableQuickMenu);
                self addOptBool(self.SolidQuickMenu, "Solid Background", ::SolidQuickMenu); //Off = clear view
                self addOpt("Reset Position", ::ResetQuickMenuPosition);
                self addOpt("");
                self addOpt("Reposition It From Inside The Quick Menu");
            break;
        
        case "Open Controls":
            if(!IsDefined(self.OpenControlIndex))
                self.OpenControlIndex = 1;
            
            if(!IsDefined(self.OpenControlType))
                self.OpenControlType = GetMenuName();
            
            buttons = Array("+actionslot 1", "+actionslot 2", "+actionslot 3", "+actionslot 4", "+melee", "+speed_throw", "+attack", "+breath_sprint", "+activate", "+frag", "+smoke", "+stance", "+gostand");
            type = GetControlsArray(self.OpenControlType);

            self addMenu(menu);
                self addOptSlider("Menu", ::OpenControlType, Array(GetMenuName(), "Quick Menu", "Lobby Menu"));
                self addOptIncSlider("Bind Slot", ::OpenControlIndex, 1, 1, 3, 1); //If you want to allow more buttons to be chosen, change the '3' to whatever number you want.
                self addOpt("");

                if(self.OpenControlIndex != 1)
                    self addOptBool(!IsDefined(type[(self.OpenControlIndex - 1)]), "None", ::SetOpenButtons, self.OpenControlType, "None");

                foreach(button in buttons)
                    self addOptBool((IsDefined(type[(self.OpenControlIndex - 1)]) && type[(self.OpenControlIndex - 1)] == button), "[" + ButtonName(button) + "]", ::SetOpenButtons, self.OpenControlType, button);
            break;
        
        case "Menu Instructions":
            self addMenu(menu);
                self addOptBool(self.DisableMenuInstructions, "Disable", ::DisableMenuInstructions);
                self addOptBool(self.AlternateInstructions, "Alternate Style", ::AlternateInstructions);
                self addOptBool(self.DisableInstructionsBackground, "Disable Background", ::DisableInstructionsBackground);
                self addOptBool(self.AdaptiveMenuInstructions, "Adaptive Position", ::AdaptiveMenuInstructions);
                self addOpt("Reposition", ::RepositionMenuInstructions);
                self addOpt("Reset Position", ::ResetMenuInstructions);
            break;
        
        case "Main Design Color":
            self addMenu(menu);
                
                for(a = 0; a < GetColorNames().size; a++)
                    self addOptBool((!Is_True(self.SmoothRainbowTheme) && self.MainTheme == GetColorValues()[a]), GetColorNames()[a], ::MenuTheme, GetColorValues()[a]);
                
                self addOptBool(self.SmoothRainbowTheme, "Smooth Rainbow", ::SmoothRainbowTheme);
            break;
        
        case "Menu Preferences":
            self addMenu(menu);
                self addOptSlider("Design", ::MenuDesign, Array(GetMenuName(), "Classic", "Native", "AIO", "Basic"));
                self addOptSlider("Bool Display", ::BoolDisplay, Array("Boxes", "Text", "Text Color"));
                self addOptSlider("Bool Box Location", ::BoolLocation, Array("Right", "Left"));
                self addOptSlider("Text Size", ::MenuTextSize, Array("Large", "Normal", "Small"));
                self addOptIncSlider("Scrolling Speed", ::ScrollAnimationTime, 1, Int(self.ScrollAnimationTime * 100), 25, 1); //Lower = Faster
                self addOptBool(self.QuickExit, "Quick Exit [ Hold Jump ]", ::QuickExit);
                self addOptBool(self.DisableLobbyMenu, "Disable Lobby Menu", ::DisableLobbyMenu);
                self addOptBool(self.AllowGameInputsInMenu, "Allow Game Inputs In Menu", ::AllowGameInputsInMenu); //On (default): controls untouched -- scroll with the gamepad for zero game input. Off = weapon lowered + inputs blocked
                self addOptBool(self.SpotlightCursor, "Spotlight Cursor", ::SpotlightCursor);
                self addOptBool(self.ColoredCursor, "Colored Cursor", ::ColoredCursor);
                self addOptBool(self.LargeCursor, "Large Cursor", ::LargeCursor);
                self addOptBool(self.OptionCounter, "Option Counter", ::OptionCounter);
                self addOptBool(self.StealthUI, "Stealth UI", ::StealthUI);
                self addOptBool(self.MenuNoTarget, "No Target While In Menu", ::MenuNoTarget);
            break;
    }
}

MenuTheme(color)
{
    self notify("EndSmoothRainbowTheme");

    if(Is_True(self.SmoothRainbowTheme))
        self.SmoothRainbowTheme = BoolVar(self.SmoothRainbowTheme);
    
    hud = Array("text", "BoolText", "subMenu", "IntSlider", "StringSlider");
    
    if(IsDefined(self.menuUI))
    {
        if(IsDefined(self.menuStructure) && self.menuStructure.size)
        {
            for(a = 0; a < self.menuStructure.size; a++)
            {
                boolVal = self GetOption(a, 6);
                boolOpt = self GetOption(a, OPT_BOOLOPT);
                selectedColor = !Is_True(self.ColoredCursor) ? (1, 1, 1) : color;

                if(IsDefined(self.menuUI["BoolOpt"]) && IsDefined(self.menuUI["BoolOpt"][a]) && Is_True(boolOpt) && Is_True(boolVal))
                    self.menuUI["BoolOpt"][a] hudFadeColor(color, 0.5);
                
                if(IsDefined(self.menuUI["invalidOption"]) && IsDefined(self.menuUI["invalidOption"][a]))
                    self.menuUI["invalidOption"][a] hudFadeColor(color, 0.5);
                
                for(b = 0; b < hud.size; b++)
                {
                    if(IsDefined(self.menuUI[hud[b]][a]))
                        self.menuUI[hud[b]][a] hudFadeColor((self.BoolDisplay == "Text Color" && Is_True(boolOpt) && Is_True(boolVal)) ? (0, 1, 0) : (a == self getCursor()) ? selectedColor : (1, 1, 1), 1);
                }
            }
        }

        if(IsDefined(self.menuUI["scroller"]) && self.MenuDesign != GetMenuName() && self.MenuDesign != "Basic")
            self.menuUI["scroller"] hudFadeColor(color, 0.5);

        if(self.MenuDesign == "Native" || self.MenuDesign == "Classic")
        {
            if(IsDefined(self.menuUI["banner"]))
                self.menuUI["banner"] hudFadeColor(color, 0.5);
        }
        else
        {
            if(IsDefined(self.menuUI["title"]) && self.MenuDesign != "AIO")
                self.menuUI["title"] hudFadeColor(color, 0.5);
            
            if(IsDefined(self.menuUI["separator"]))
                self.menuUI["separator"] hudFadeColor(color, 0.5);
            
            if(IsDefined(self.menuUI["bottomLine"]))
                self.menuUI["bottomLine"] hudFadeColor(color, 0.5);
        }
    }

    instructionsHud = (self.MenuDesign == "AIO") ? "background" : "outline";

    if(IsDefined(self.menuInstructionsUI) && IsDefined(self.menuInstructionsUI[instructionsHud]))
        self.menuInstructionsUI[instructionsHud] hudFadeColor(color, 0.5);
    
    infoHud = (self.MenuDesign == "AIO") ? "background" : "outline";
    
    if(IsDefined(self.playerInfoHud) && IsDefined(self.playerInfoHud[infoHud]))
        self.playerInfoHud[infoHud] hudFadeColor(color, 0.5);

    col = GetColorVec(color);
    
    if(Is_True(self.ZombieCounter) && IsDefined(self.ZombieCounterHud) && IsDefined(self.ZombieCounterHud[0]))
    {
        self SetLUIMenuData(self.ZombieCounterHud[0], "red", col[0]);
        self SetLUIMenuData(self.ZombieCounterHud[0], "green", col[1]);
        self SetLUIMenuData(self.ZombieCounterHud[0], "blue", col[2]);
    }

    if(Is_True(self.EntityCountDisplay) && IsDefined(self.EntityCountHud) && IsDefined(self.EntityCountHud[0]))
    {
        self SetLUIMenuData(self.EntityCountHud[0], "red", col[0]);
        self SetLUIMenuData(self.EntityCountHud[0], "green", col[1]);
        self SetLUIMenuData(self.EntityCountHud[0], "blue", col[2]);
    }

    if(Is_True(self.CustomCrosshairs) && IsDefined(self.CustomCrosshairsUI))
    {
        self SetLUIMenuData(self.CustomCrosshairsUI, "red", col[0]);
        self SetLUIMenuData(self.CustomCrosshairsUI, "green", col[1]);
        self SetLUIMenuData(self.CustomCrosshairsUI, "blue", col[2]);
    }
    
    self.MainTheme = color;
    self SaveMenuTheme();
}

SmoothRainbowTheme()
{
    if(Is_True(self.SmoothRainbowTheme))
        return;
    self.SmoothRainbowTheme = true;
    
    self SaveMenuTheme();
    
    self endon("disconnect");
    self endon("EndSmoothRainbowTheme");

    hud = Array("text", "BoolText", "subMenu", "IntSlider", "StringSlider");
    
    while(Is_True(self.SmoothRainbowTheme))
    {
        color = level.RGBFadeColor;

        if(IsDefined(self.menuUI))
        {
            if(IsDefined(self.menuStructure) && self.menuStructure.size)
            {
                for(a = 0; a < self.menuStructure.size; a++)
                {
                    boolVal = self GetOption(a, 6);
                    boolOpt = self GetOption(a, OPT_BOOLOPT);
                    selectedColor = !Is_True(self.ColoredCursor) ? (1, 1, 1) : color;

                    if(IsDefined(self.menuUI["BoolOpt"]) && IsDefined(self.menuUI["BoolOpt"][a]) && Is_True(boolOpt) && Is_True(boolVal))
                        self.menuUI["BoolOpt"][a].color = color;
                    
                    if(IsDefined(self.menuUI["invalidOption"]) && IsDefined(self.menuUI["invalidOption"][a]))
                        self.menuUI["invalidOption"][a].color = color;
                    
                    for(b = 0; b < hud.size; b++)
                    {
                        if(IsDefined(self.menuUI[hud[b]][a]))
                            self.menuUI[hud[b]][a].color = (self.BoolDisplay == "Text Color" && Is_True(boolOpt) && Is_True(boolVal)) ? (0, 1, 0) : (a == self getCursor()) ? selectedColor : (1, 1, 1);
                    }
                }
            }

            if(IsDefined(self.menuUI["scroller"]) && (self.MenuDesign != GetMenuName() || IsDefined(self.menuUI["kbString"])))
                self.menuUI["scroller"].color = color;

            if(self.MenuDesign == "Native" || self.MenuDesign == "Classic")
            {
                if(IsDefined(self.menuUI["banner"]))
                    self.menuUI["banner"].color = color;
            }
            else
            {
                if(IsDefined(self.menuUI["title"]) && self.MenuDesign != "AIO")
                    self.menuUI["title"].color = color;

                if(IsDefined(self.menuUI["separator"]))
                    self.menuUI["separator"].color = color;
                
                if(IsDefined(self.menuUI["bottomLine"]))
                    self.menuUI["bottomLine"].color = color;
            }
        }

        instructionsHud = (self.MenuDesign == "AIO") ? "background" : "outline";

        if(IsDefined(self.menuInstructionsUI) && IsDefined(self.menuInstructionsUI[instructionsHud]))
            self.menuInstructionsUI[instructionsHud].color = color;
        
        infoHud = (self.MenuDesign == "AIO") ? "background" : "outline";
        
        if(IsDefined(self.playerInfoHud) && IsDefined(self.playerInfoHud[infoHud]))
            self.playerInfoHud[infoHud].color = color;
        
        if(Is_True(self.ZombieCounter) && IsDefined(self.ZombieCounterHud) && IsDefined(self.ZombieCounterHud[0]))
        {
            self SetLUIMenuData(self.ZombieCounterHud[0], "red", color[0]);
            self SetLUIMenuData(self.ZombieCounterHud[0], "green", color[1]);
            self SetLUIMenuData(self.ZombieCounterHud[0], "blue", color[2]);
        }

        if(Is_True(self.EntityCountDisplay) && IsDefined(self.EntityCountHud) && IsDefined(self.EntityCountHud[0]))
        {
            self SetLUIMenuData(self.EntityCountHud[0], "red", color[0]);
            self SetLUIMenuData(self.EntityCountHud[0], "green", color[1]);
            self SetLUIMenuData(self.EntityCountHud[0], "blue", color[2]);
        }

        if(Is_True(self.CustomCrosshairs) && IsDefined(self.CustomCrosshairsUI))
        {
            self SetLUIMenuData(self.CustomCrosshairsUI, "red", color[0]);
            self SetLUIMenuData(self.CustomCrosshairsUI, "green", color[1]);
            self SetLUIMenuData(self.CustomCrosshairsUI, "blue", color[2]);
        }
        
        self.MainTheme = color;
        wait 0.01;
    }
}

RepositionMenu()
{
    self endon("disconnect");
    
    self SoftLockMenu(122, true);
    self.menuUI["reposition"] = self createText("default", 1, 5, "[Action Slot 1] - Move Up\n[Action Slot 2] - Move Down\n[Action Slot 3] - Move Left\n[Action Slot 4] - Move Right\n[Grenade] - Increase Offset\n[Tactical] - Decrease Offset\n[Jump] - Exit", "LEFT", (self.menuX + 4), (self.menuUI["background"].y + 22), 1, (1, 1, 1));
    
    offset = 1;
    offsetY = (self.menuUI["reposition"].y + (CorrectNL_BGHeight(self.menuUI["reposition"].text)) - 10);
    self.menuUI["offset"] = self createText("default", 1, 5, "Offset Value: ", "LEFT", (self.menuX + 4), offsetY, 1, (1, 1, 1));
    self.menuUI["offsetValue"] = self createText("default", 1, 5, offset, "LEFT", (self.menuUI["offset"].x + (self.menuUI["offset"] GetTextWidth3arc(self, 4) - 7)), offsetY, 1, (0, 1, 0));
    
    held = 0;

    while(self isInMenu(true))
    {
        moving = false;

        //Both-keys guard, the same one base.gsc uses for these buttons on sliders. Without it a frame
        //where the game reports BOTH of a pair as pressed silently picked one direction, so a held
        //press could fight itself and crawl instead of moving.
        if(self ActionSlotOneButtonPressed() && !self ActionSlotTwoButtonPressed() || self ActionSlotTwoButtonPressed() && !self ActionSlotOneButtonPressed())
        {
            moving = true;
            held++;
            step = RepositionStep(offset, held);

            incValue = self ActionSlotTwoButtonPressed() ? step : (step * -1);
            
            foreach(key in GetArrayKeys(self.menuUI))
            {
                if(!IsDefined(self.menuUI[key]))
                    continue;
                
                if(IsArray(self.menuUI[key]))
                {
                    for(a = 0; a < self.menuUI[key].size; a++)
                    {
                        if(IsDefined(self.menuUI[key][a]))
                            self.menuUI[key][a] MoveHudElement(0, incValue);
                    }
                }
                else
                {
                    self.menuUI[key] MoveHudElement(0, incValue);
                }
            }
            
            //The Quick Menu keeps its OWN position. Sharing menuY is why moving the main menu
            //dragged the Quick Menu down with it.
            if(self isInQuickMenu())
                self.QuickMenuY += incValue;
            else
                self.menuY += incValue;
        }
        else if(self ActionSlotThreeButtonPressed() && !self ActionSlotFourButtonPressed() || self ActionSlotFourButtonPressed() && !self ActionSlotThreeButtonPressed())
        {
            moving = true;
            held++;
            step = RepositionStep(offset, held);

            incValue = self ActionSlotFourButtonPressed() ? step : (step * -1);
            
            foreach(key in GetArrayKeys(self.menuUI))
            {
                if(!IsDefined(self.menuUI[key]))
                    continue;
                
                if(IsArray(self.menuUI[key]))
                {
                    for(a = 0; a < self.menuUI[key].size; a++)
                    {
                        if(IsDefined(self.menuUI[key][a]))
                            self.menuUI[key][a] MoveHudElement(incValue, 0);
                    }
                }
                else
                {
                    self.menuUI[key] MoveHudElement(incValue, 0);
                }
            }
            
            if(self isInQuickMenu())
                self.QuickMenuX += incValue;
            else
                self.menuX += incValue;
        }
        else if(self SecondaryOffhandButtonPressed())
        {
            if(offset > 1)
                offset--;
            
            self.menuUI["offsetValue"] SetValue(offset);
            wait 0.1;
        }
        else if(self FragButtonPressed())
        {
            if(offset < 10)
                offset++;

            self.menuUI["offsetValue"] SetValue(offset);
            wait 0.1;
        }
        else if(self JumpButtonPressed())
        {
            break;
        }

        //Releasing the direction drops back to single steps, so a tap is always precise
        if(!moving)
            held = 0;

        wait 0.025;
    }

    self SoftUnlockMenu();
    self SaveMenuTheme();
}

//Hold-to-move acceleration. A tap moves one offset so fine positioning still works, and holding a
//direction ramps up -- at 0.025s a tick, dragging the menu across the screen at a flat one step
//per tick took the better part of a minute.
RepositionStep(offset, held)
{
    if(held < 10) //First quarter second unchanged, for nudging
        return offset;

    if(held < 25)
        return (offset * 3);

    if(held < 45)
        return (offset * 6);

    return (offset * 12);
}

//Length editor -- how many option rows fit before the list starts scrolling. Width has always had
//an editor; this is the other axis. Applied on exit rather than live, because changing the row
//count means rebuilding the whole page and doing that on every keypress fights the key being held.
MenuLengthEditor()
{
    self endon("disconnect");

    if(!IsDefined(self.MenuLength))
        self.MenuLength = 13;

    self SoftLockMenu(80, true);

    txtHud = Array("title", "menuName");

    for(a = 0; a < txtHud.size; a++)
    {
        if(IsDefined(self.menuUI[txtHud[a]]))
            self.menuUI[txtHud[a]] DestroyHud();
    }

    self.menuUI["editlength"] = self createText("default", 1, 5, "[Fire] - More Rows\n[Aim] - Fewer Rows\n[Jump] - Exit", "LEFT", (self.menuX + 4), (self.menuUI["background"].y + 25), 1, (1, 1, 1));

    valueY = (self.menuUI["editlength"].y + CorrectNL_BGHeight(self.menuUI["editlength"].text));
    self.menuUI["lengthLabel"] = self createText("default", 1, 5, "Rows: ", "LEFT", (self.menuX + 4), valueY, 1, (1, 1, 1));
    //Padded PAST the label, not pulled back into it. The Width Editor's "- 7" is calibrated for its
    //much longer "Offset Value: " label; on a short label like this the same maths lands the number
    //on top of the text. GetTextWidth3arc also under-measures ":" and spaces, so this pads forward.
    self.menuUI["lengthValue"] = self createText("default", 1, 5, self.MenuLength, "LEFT", (self.menuUI["lengthLabel"].x + self.menuUI["lengthLabel"] GetTextWidth3arc(self, 4) + 10), valueY, 1, (0, 1, 0));

    min = 5;
    max = 22; //Beyond this the list runs off the bottom of a 4:3 safe area

    while(self isInMenu(true))
    {
        if(self AttackButtonPressed())
        {
            if(self.MenuLength < max)
            {
                self.MenuLength++;
                self.menuUI["lengthValue"] SetValue(self.MenuLength);
            }

            wait 0.15;
        }
        else if(self AdsButtonPressed())
        {
            if(self.MenuLength > min)
            {
                self.MenuLength--;
                self.menuUI["lengthValue"] SetValue(self.MenuLength);
            }

            wait 0.15;
        }
        else if(self JumpButtonPressed())
        {
            break;
        }

        wait 0.025;
    }

    self SoftUnlockMenu();
    self SaveMenuTheme();

    //Row count only takes effect on a rebuild, so do one
    self RebuildMenu();
}

MenuWidthEditor()
{
    self endon("disconnect");
    
    self SoftLockMenu(120, true);
    txtHud = Array("title", "menuName");
    hud = Array("background", "banner", "separator", "bottomLine", "backgroundouter");

    for(a = 0; a < txtHud.size; a++)
    {
        if(IsDefined(self.menuUI[txtHud[a]]))
            self.menuUI[txtHud[a]] DestroyHud();
    }
    
    self.menuUI["editwidth"] = self createText("default", 1, 5, "[Fire] - Increase Width\n[Aim] - Decrease Width\n[Action Slot 4] - Increase Offset\n[Action Slot 3] - Decrease Offset\n[Jump] - Exit", "LEFT", self.menuX + 4, (self.menuUI["background"].y + 25), 1, (1, 1, 1));

    offset = 1;
    offsetY = (self.menuUI["editwidth"].y + CorrectNL_BGHeight(self.menuUI["editwidth"].text));
    self.menuUI["offset"] = self createText("default", 1, 5, "Offset Value: ", "LEFT", self.menuX + 4, offsetY, 1, (1, 1, 1));
    self.menuUI["offsetValue"] = self createText("default", 1, 5, offset, "LEFT", (self.menuUI["offset"].x + (self.menuUI["offset"] GetTextWidth3arc(self, 4) - 7)), offsetY, 1, (0, 1, 0));

    min = 200;
    max = 500;
    
    while(self isInMenu(true))
    {
        if(self AttackButtonPressed())
        {
            value = offset;

            if((self.MenuWidth + offset) > max)
                value = (max - self.MenuWidth);

            if(value)
            {
                for(a = 0; a < hud.size; a++)
                {
                    if(IsDefined(self.menuUI[hud[a]]))
                        self.menuUI[hud[a]] thread hudScaleOverTime(0.05, self.menuUI[hud[a]].width + value, self.menuUI[hud[a]].height);
                }

                self.MenuWidth += value;
            }

            wait 0.05;
        }
        else if(self AdsButtonPressed())
        {
            value = offset;

            if((self.MenuWidth - offset) < min)
                value = (self.MenuWidth - min);

            if(value)
            {
                for(a = 0; a < hud.size; a++)
                {
                    if(IsDefined(self.menuUI[hud[a]]))
                        self.menuUI[hud[a]] thread hudScaleOverTime(0.05, self.menuUI[hud[a]].width - value, self.menuUI[hud[a]].height);
                }

                self.MenuWidth -= value;
            }

            wait 0.05;
        }
        else if(self ActionSlotThreeButtonPressed())
        {
            if(offset > 1)
                offset--;
            
            self.menuUI["offsetValue"] SetValue(offset);
            wait 0.1;
        }
        else if(self ActionSlotFourButtonPressed())
        {
            if(offset < 10)
                offset++;
            
            self.menuUI["offsetValue"] SetValue(offset);
            wait 0.1;
        }
        else if(self JumpButtonPressed())
        {
            break;
        }
        
        wait 0.025;
    }
    
    self SoftUnlockMenu();
    self SaveMenuTheme();
}

MenuDesign(design)
{
    if(self.MenuDesign == design)
        return;
    
    self.MenuDesign = design;

    if((design == "Native" || design == "Classic") && Is_True(self.ColoredCursor))
        self.ColoredCursor = BoolVar(self.ColoredCursor);
    
    if((design == "AIO" || design == "Basic") && Is_True(self.OptionCounter))
        self.OptionCounter = BoolVar(self.OptionCounter);

    self closeMenu1();
    self openMenu1();
    self.InstructionsForceRefresh = true;

    if(Is_True(self.ZombieCounter))
        self.refreshZombieCounter = true;
    
    if(Is_True(self.EntityCountDisplay))
        self.refreshEntityCount = true;
    
    self SaveMenuTheme();
}

BoolDisplay(type)
{
    if(self.BoolDisplay == type)
        return;

    if(type == "Boxes" && Is_True(self.StealthUI))
        return self iPrintlnBold("^1ERROR: ^7Bool Display Can't Be Set To Boxes While Stealth UI Is Enabled");
    
    self.BoolDisplay = type;
    self SaveMenuTheme();
    self RefreshMenu();
}

BoolLocation(location)
{
    if(self.BoolLocation == location)
        return;
    
    self.BoolLocation = location;
    self SaveMenuTheme();
    self RefreshMenu();
}

ScrollAnimationTime(time)
{
    self.ScrollAnimationTime = (time * 0.01);
    self SaveMenuTheme();
}

QuickExit()
{
    self.QuickExit = BoolVar(self.QuickExit);
    self SaveMenuTheme();
}

DisableMenuInstructions()
{
    self.DisableMenuInstructions = BoolVar(self.DisableMenuInstructions);
    self SaveMenuTheme();
    self RefreshMenu(); //Instructions display will count towards the max options shown

    if(!Is_True(self.DisableMenuInstructions))
        self thread MenuInstructionsDisplay();
}

AlternateInstructions()
{
    if(Is_True(self.AdaptiveMenuInstructions))
        self.AdaptiveMenuInstructions = undefined;

    self.AlternateInstructions = BoolVar(self.AlternateInstructions);
    self.InstructionsForceRefresh = true;
    self ResetMenuInstructions();
}

DisableInstructionsBackground()
{
    self.DisableInstructionsBackground = BoolVar(self.DisableInstructionsBackground);
    self.InstructionsForceRefresh = true;
    self SaveMenuTheme();
}

AdaptiveMenuInstructions()
{
    if(Is_True(self.AlternateInstructions))
        return self iPrintlnBold("^1ERROR: ^7Adaptive Position Can't Be Used with Alternate Instructions Enabled");
    
    self.AdaptiveMenuInstructions = BoolVar(self.AdaptiveMenuInstructions);
    self SaveMenuTheme();
}

RepositionMenuInstructions()
{
    if(Is_True(self.DisableMenuInstructions))
        return self iPrintlnBold("^1ERROR: ^7You Can't Reposition Instructions While They're Disabled");

    self endon("disconnect");
    
    self SoftLockMenu(20, true);
    self SetMenuInstructions(Array("[Action Slot 1] - Move Up", "[Action Slot 2] - Move Down", "[Action Slot 3] - Move Left", "[Action Slot 4] - Move Right", "[Jump] - Exit"));

    wait 0.1;
    self.RepositionMenuInstructions = true;
    
    while(1)
    {
        if(self ActionSlotOneButtonPressed() || self ActionSlotTwoButtonPressed())
        {
            incValue = self ActionSlotTwoButtonPressed() ? 8 : -8;
            
            foreach(key in GetArrayKeys(self.menuInstructionsUI))
            {
                if(!IsDefined(self.menuInstructionsUI[key]))
                    continue;
                
                if(IsArray(self.menuInstructionsUI[key]))
                {
                    for(a = 0; a < self.menuInstructionsUI[key].size; a++)
                    {
                        if(IsDefined(self.menuInstructionsUI[key][a]))
                            self.menuInstructionsUI[key][a] MoveHudElement(0, incValue);
                    }
                }
                else
                {
                    self.menuInstructionsUI[key] MoveHudElement(0, incValue);
                }
            }
            
            self.instructionsY += incValue;
        }
        else if(self ActionSlotThreeButtonPressed() || self ActionSlotFourButtonPressed())
        {
            incValue = self ActionSlotFourButtonPressed() ? 8 : -8;
            
            foreach(key in GetArrayKeys(self.menuInstructionsUI))
            {
                if(!IsDefined(self.menuInstructionsUI[key]))
                    continue;
                
                if(IsArray(self.menuInstructionsUI[key]))
                {
                    for(a = 0; a < self.menuInstructionsUI[key].size; a++)
                    {
                        if(IsDefined(self.menuInstructionsUI[key][a]))
                            self.menuInstructionsUI[key][a] MoveHudElement(incValue, 0);
                    }
                }
                else
                {
                    self.menuInstructionsUI[key] MoveHudElement(incValue, 0);
                }
            }
            
            self.instructionsX += incValue;
        }
        else if(self JumpButtonPressed())
        {
            break;
        }
        
        wait 0.025;
    }
    
    wait 0.1;
    self.RepositionMenuInstructions = undefined;
    self SetMenuInstructions();
    self SoftUnlockMenu();
    self SaveMenuTheme();
}

ResetMenuInstructions()
{
    self.instructionsX = Is_True(self.AlternateInstructions) ? 320 : 255;
    self.instructionsY = 472;
    self SaveMenuTheme();
}

DisableQuickMenu()
{
    self.DisableQM = BoolVar(self.DisableQM);
    self SaveMenuTheme();
}

DisableLobbyMenu()
{
    self.DisableLobbyMenu = BoolVar(self.DisableLobbyMenu);
    self SaveMenuTheme();
}

SpotlightCursor()
{
    self.SpotlightCursor = BoolVar(self.SpotlightCursor);
    self SaveMenuTheme();
}

ColoredCursor()
{
    if(self.MenuDesign == "Native" || self.MenuDesign == "Classic")
        return self iPrintlnBold("^1ERROR: ^7You Can't Use Colored Cursor With This Design");
    
    self.ColoredCursor = BoolVar(self.ColoredCursor);
    self SaveMenuTheme();
}

LargeCursor()
{
    self.LargeCursor = BoolVar(self.LargeCursor);
    self SaveMenuTheme();
}

OptionCounter()
{
    if(Is_True(self.StealthUI))
        return self iPrintlnBold("^1ERROR: ^7You Can't Use The Option Counter While Stealth UI Is Enabled");
    
    if(self.MenuDesign == "AIO" || self.MenuDesign == "Basic")
        return self iPrintlnBold("^1ERROR: ^7You Can't Use The Option Counter With This Design");
    
    self.OptionCounter = BoolVar(self.OptionCounter);
    self closeMenu1();
    self openMenu1();
    self SaveMenuTheme();
}

StealthUI()
{
    self.StealthUI = BoolVar(self.StealthUI);

    if(Is_True(self.StealthUI) && self.BoolDisplay == "Boxes")
        self.BoolDisplay = "Text";
    
    if(Is_True(self.OptionCounter))
    {
        self.OptionCounter = undefined;
        self closeMenu1();
        self openMenu1();
    }

    self SaveMenuTheme();
}

MenuNoTarget()
{
    self.MenuNoTarget = BoolVar(self.MenuNoTarget);

    if(!Is_True(self.MenuNoTarget) && !Is_True(self.playerIgnoreMe))
        self.ignoreme = false;
}

SaveMenuTheme()
{
    variables = Array("menuSaved", "menuX2", "menuY2", "QuickMenuX", "QuickMenuY", "MenuLength", "instructionsX", "instructionsY", "MenuWidthV2", "DisableInstructionsV2", "AlternateInstructions", "DisableInstructionsBackground", "AdaptiveMenuInstructions", "MainTheme", "MenuDesign", "OpenControlsV2", "QuickControls", "LobbyControlsV2", "QuickExit", "BoolDisplay", "BoolLocation", "MenuTextSizeV2", "ScrollSpeedV5", "DisableQM", "DisableLobbyMenu", "AllowGameInputsV2", "SolidQuickMenu", "SpotlightCursor", "ColoredCursor", "LargeCursor", "OptionCounter", "StealthUI", "MenuNoTargetV2");
    values    = Array(1, self.menuX, self.menuY, self.QuickMenuX, self.QuickMenuY, GetMaxOptions(), self.instructionsX, self.instructionsY, self.MenuWidth, self.DisableMenuInstructions, self.AlternateInstructions, self.DisableInstructionsBackground, self.AdaptiveMenuInstructions, self.MainTheme, self.MenuDesign, self.OpenControls, self.QuickControls, self.LobbyControls, self.QuickExit, self.BoolDisplay, self.BoolLocation, self.MenuTextSize, (self.ScrollAnimationTime * 100), self.DisableQM, self.DisableLobbyMenu, self.AllowGameInputsInMenu, self.SolidQuickMenu, self.SpotlightCursor, self.ColoredCursor, self.LargeCursor, self.OptionCounter, self.StealthUI, self.MenuNoTarget);

    foreach(index, variable in variables)
    {
        value = IsDefined(values[index]) ? values[index] : 0;

        //"OpenControlsV2", not "OpenControls". The saved key was versioned when the main menu's
        //default combo changed, and this branch was left testing the old name -- so the main menu
        //was the one bind of the three that never got comma-joined here. It fell through to the
        //plain write below, which stringifies an array rather than "+speed_throw,+activate", and
        //the loader then found no tokens and quietly restored the default. Rebinding the Apparition
        //menu looked like it worked and was gone by the next load.
        if(variable == "OpenControlsV2" || variable == "QuickControls" || variable == "LobbyControlsV2")
        {
            buttons = self GetControlsArray((variable == "OpenControlsV2") ? GetMenuName() : (variable == "QuickControls") ? "Quick Menu" : "Lobby Menu");
            str = "";

            if(IsDefined(buttons))
            {
                foreach(indx, btn in buttons)
                    str += (indx < (buttons.size - 1)) ? btn + "," : btn;
            }

            value = str;
        }

        self SetSavedVariable(variable, (variable == "MainTheme" && Is_True(self.SmoothRainbowTheme)) ? "Rainbow" : value);
    }
}

SetSavedVariable(variable, value)
{
    //Every value will be saved as a string. The data type can be converted after the value is grabbed.
    SetDvar(variable + self GetXUID(), "" + value);
}

GetSavedVariable(variable)
{
    //Every value will be grabbed as a string. Convert to the desired data type when you load it
    //i.e. Int(GetSavedVariable(< variable >))
    return GetDvarString(variable + self GetXUID());
}

LoadMenuVars()
{
    self.menuX = -95; //Left edge of the screen on 16:9. Menu Customization -> Reposition Menu moves it anywhere.
    self.menuY = 40; //Sits slightly higher than it used to(was 60)
    self.MenuLength = 13; //Rows shown at once. Overridden by a saved value if there is one.
    self.QuickMenuX = 220; //Quick Menu keeps its own position, centred by default
    self.QuickMenuY = 120;
    self.instructionsX = Is_True(self.AlternateInstructions) ? 320 : 255;
    self.instructionsY = 472;
    self.MenuWidth = 235; //Slightly narrower
    self.MainTheme = (57, 152, 254);
    self.MenuDesign = GetMenuName();
    self.BoolDisplay = "Boxes";
    self.BoolLocation = "Right";
    self.MenuTextSize = "Large";
    self.OpenControls = Array("+speed_throw", "+activate"); //Aim + Reload/Use opens the menu
    self.QuickControls = Array("+speed_throw", "+smoke");
    //Lobby Menu -- Melee + Jump.
    //Not Aim + Sprint: the game drops you out of ADS the moment you sprint, so that pair can't be held
    //together, and SprintButtonPressed is the one button check nothing else in the menu relies on.
    //Melee and Jump are both used all over the menu already, so they're known to read correctly.
    self.LobbyControls = Array("+melee", "+gostand");
    self.ScrollAnimationTime = 0.03; //Scrolling Speed 3
    self.ColoredCursor = true;
    self.SpotlightCursor = true;
    self.QuickExit = true; //Hold Back to close from any submenu
    //Game inputs stay live in the menu by default -- scrolling on the gamepad causes none, and a
    //stray reload from selecting is harmless. The block is still there as an opt-in.
    self.AllowGameInputsInMenu = true;
    //The on-screen instruction bar is off by default; Menu Instructions -> Disable turns it back on
    self.DisableMenuInstructions = true;
    //Zombies ignore you while a menu is open, on by default. Reading a menu is not a thing you can
    //do while being hit, and the alternative is being downed by something you never saw because the
    //panel was in front of it. Menu Customization -> Menu Preferences -> No Target While In Menu
    //turns it off. It is dropped again the moment the menu closes unless a separate ignoreme mod
    //(playerIgnoreMe) is holding it -- see MenuNoTarget(), which is careful not to clear that.
    self.MenuNoTarget = true;
    //Fire is the scroll-up key, so the held spawn pistol starts empty (full RK5 alongside it)
    saved = Int(self GetSavedVariable("menuSaved"));
    
    if(Is_True(saved))
    {
        self.menuX                         = Int(self GetSavedVariable("menuX2"));
        self.menuY                         = Int(self GetSavedVariable("menuY2"));
        self.QuickMenuX                    = Int(self GetSavedVariable("QuickMenuX"));
        self.QuickMenuY                    = Int(self GetSavedVariable("QuickMenuY"));

        savedLength = Int(self GetSavedVariable("MenuLength"));

        if(savedLength >= 5 && savedLength <= 22)
            self.MenuLength = savedLength;
        self.instructionsX                 = Int(self GetSavedVariable("instructionsX"));
        self.instructionsY                 = Int(self GetSavedVariable("instructionsY"));
        self.MenuWidth                     = Int(self GetSavedVariable("MenuWidthV2"));

        //Versioned: the default flipped to hidden, and older saves would silently force the bar back on
        savedInstructions = self GetSavedVariable("DisableInstructionsV2");

        if(IsDefined(savedInstructions) && savedInstructions != "")
            self.DisableMenuInstructions = returnBool(Int(savedInstructions));

        self.AlternateInstructions         = returnBool(Int(self GetSavedVariable("AlternateInstructions")));
        self.DisableInstructionsBackground = returnBool(Int(self GetSavedVariable("DisableInstructionsBackground")));
        self.AdaptiveMenuInstructions      = returnBool(Int(self GetSavedVariable("AdaptiveMenuInstructions")));
        self.MenuDesign                    = self GetSavedVariable("MenuDesign");
        self.BoolDisplay                   = self GetSavedVariable("BoolDisplay");
        self.BoolLocation                  = self GetSavedVariable("BoolLocation");
        //V2: the default moved to Large and old saves carried the broken "Small"
        savedSize = self GetSavedVariable("MenuTextSizeV2");

        if(IsDefined(savedSize) && savedSize != "")
            self.MenuTextSize = savedSize;

        savedScrollSpeed                   = Int(self GetSavedVariable("ScrollSpeedV5"));
        self.ScrollAnimationTime           = ((savedScrollSpeed < 1 || savedScrollSpeed > 25) ? 3 : savedScrollSpeed) * 0.01; //Guards against a missing/corrupt save leaving the scroll speed at 0
        self.QuickExit                     = returnBool(Int(self GetSavedVariable("QuickExit")));
        self.DisableQM                     = returnBool(Int(self GetSavedVariable("DisableQM")));
        self.DisableLobbyMenu              = returnBool(Int(self GetSavedVariable("DisableLobbyMenu")));
        //Versioned: the default flipped to allowed, and older saves would silently turn blocking back on
        savedAllowInputs = self GetSavedVariable("AllowGameInputsV2");

        if(IsDefined(savedAllowInputs) && savedAllowInputs != "")
            self.AllowGameInputsInMenu = returnBool(Int(savedAllowInputs));

        self.SolidQuickMenu                = returnBool(Int(self GetSavedVariable("SolidQuickMenu")));
        self.SpotlightCursor               = returnBool(Int(self GetSavedVariable("SpotlightCursor")));
        self.ColoredCursor                 = returnBool(Int(self GetSavedVariable("ColoredCursor")));
        self.LargeCursor                   = returnBool(Int(self GetSavedVariable("LargeCursor")));
        self.OptionCounter                 = returnBool(Int(self GetSavedVariable("OptionCounter")));
        self.StealthUI                     = returnBool(Int(self GetSavedVariable("StealthUI")));
        //Versioned, for the same reason the instruction bar above is: the default flipped to ON, and
        //an older save holds a 0 for this key simply because nobody ever turned it on. Reading that
        //0 back would force the new default off for every existing user and look like the setting
        //does not work. Only a V2 key -- written by a build that knew the new default -- overrides it.
        savedNoTarget = self GetSavedVariable("MenuNoTargetV2");

        if(IsDefined(savedNoTarget) && savedNoTarget != "")
            self.MenuNoTarget = returnBool(Int(savedNoTarget));

        //Versioned since the default combo changed to Aim + Reload, and only applied when the save
        //actually holds something. The array is deliberately NOT cleared first: AreButtonsPressed
        //returns TRUE for an empty array (no button fails its check), so an empty combo doesn't
        //lock the menu shut -- it makes it open every single frame.
        btnToks = StrTok(self GetSavedVariable("OpenControlsV2"), ",");

        if(IsDefined(btnToks) && btnToks.size)
        {
            self.OpenControls = [];

            foreach(btn in btnToks)
                self.OpenControls[self.OpenControls.size] = btn;
        }
        
        self.QuickControls = [];
        btnToks = StrTok(self GetSavedVariable("QuickControls"), ",");

        foreach(btn in btnToks)
            self.QuickControls[self.QuickControls.size] = btn;

        //Saves made before the Lobby Menu existed have nothing stored here, so it keeps the default bind.
        //The key is versioned so a save holding the old unusable Aim + Sprint bind can't override the new default.
        lobbyToks = StrTok(self GetSavedVariable("LobbyControlsV2"), ",");

        if(IsDefined(lobbyToks) && lobbyToks.size)
        {
            loaded = [];

            foreach(btn in lobbyToks)
            {
                if(IsDefined(btn) && btn != "")
                    loaded[loaded.size] = btn;
            }

            if(loaded.size)
                self.LobbyControls = loaded;
        }

        if(self GetSavedVariable("MainTheme") == "Rainbow")
            self thread SmoothRainbowTheme();
        else
            self.MainTheme = GetDvarVector1("MainTheme" + self GetXUID());
    }
    else
    {
        self SaveMenuTheme();
    }
}

returnBool(boolVar)
{
    return Is_True(boolVar) ? true : undefined;
}

//Puts the Quick Menu back where it started without touching the main menu's position
ResetQuickMenuPosition()
{
    self.QuickMenuX = 220; //Centred: 320 - (200 / 2)
    self.QuickMenuY = 120;

    self SaveMenuTheme();
    self iPrintlnBold("Quick Menu Position ^2Reset");
}

GetMaxOptions()
{
    if(Is_True(self.StealthUI))
        return 5;

    if(IsDefined(self.MaxOptionsOverride))
        return self.MaxOptionsOverride;

    //Set by the Length Editor. Taken as-is, since the whole point is choosing the row count.
    if(IsDefined(self.MenuLength))
        return self.MenuLength;

    MaxOptions = 13; //Longer menu -- more options visible at once

    if(Is_True(self.DisableMenuInstructions))
        MaxOptions++;
    
    if(self.BoolDisplay != "Boxes")
    {
        MaxOptions += 2;

        if(Is_True(self.DisableMenuInstructions))
            MaxOptions++;
    }

    if(Is_True(self.OptionCounter))
        MaxOptions -= 2;
    
    return MaxOptions;
}

SolidQuickMenu()
{
    self.SolidQuickMenu = BoolVar(self.SolidQuickMenu);
    self SaveMenuTheme();

    //Rebuild the Quick Menu straight away so the change is visible
    if(self isInQuickMenu())
    {
        self closeQuickMenu();
        self openQuickMenu1();
    }
}

//Puts the menu back to the shipped left-hand position and size
ResetMenuPosition()
{
    //Main menu only. The Quick Menu has its own Reset Position under Quick Menu Preferences --
    //resetting one shouldn't move the other, which is the coupling this whole change removes.
    self.menuX = -95;
    self.menuY = 40;
    self.MenuWidth = 235;

    self SaveMenuTheme();

    if(self isInMenu(true))
    {
        self closeMenu1();
        self openMenu1();
    }

    self iPrintlnBold("Menu Position ^2Reset");
}

//Text size is exposed rather than fixed, because how a HUD face lands on screen is not something
//that can be judged from the source. Changing it rebuilds the menu so the new row spacing applies
//straight away.
MenuTextSize(size)
{
    if(IsDefined(self.MenuTextSize) && self.MenuTextSize == size)
        return;

    self.MenuTextSize = size;
    self SaveMenuTheme();
    self RebuildMenu();
}

RebuildMenu()
{
    if(!self isInMenu(true))
        return;

    if(self isInQuickMenu())
    {
        self closeQuickMenu();
        self openQuickMenu1();
    }
    else
    {
        self closeMenu1();
        self openMenu1();
    }
}
