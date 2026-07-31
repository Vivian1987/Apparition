#define OPT_NAME = 0;
#define OPT_FUNC = 1;
#define OPT_IN1 = 2;
#define OPT_IN2 = 3;
#define OPT_IN3 = 4;
#define OPT_IN4 = 5;
#define OPT_BOOL = 6;
#define OPT_BOOLOPT = 7;
#define OPT_SHADER = 8;
#define OPT_COLOR = 9;
#define OPT_INCSLIDER = 10;
#define OPT_MIN = 11;
#define OPT_MAX = 12;
#define OPT_START = 13;
#define OPT_INCREMENT = 14;
#define OPT_SLIDER = 15;
#define OPT_SLIDERVALUES = 16;
#define OPT_LIVESLIDER = 17;

menuMonitor()
{
    if(Is_True(self.menuMonitor))
        return;
    self.menuMonitor = true;

    self endon("endMenuMonitor");
    self endon("disconnect");

    while(1)
    {
        if(self hasMenu() && !Is_True(self.DisableMenuControls))
        {
            if(!self isInMenu(true))
            {
                self.menuUI = [];

                //The Lobby Menu is checked first and is deliberately not gated on being alive. It's the one menu that has to
                //open while waiting in a lobby, while dead or spectating, between rounds and during the loading blackscreen.
                if(!Is_True(self.DisableLobbyMenu) && IsDefined(self.LobbyControls) && self.LobbyControls.size && self AreButtonsPressed(self.LobbyControls))
                {
                    self openLobbyMenu();
                    wait 0.5;
                }
                else if(self AreButtonsPressed(self.OpenControls) && Is_Alive(self))
                {
                    self openMenu1();
                    wait 0.5;
                }
                else if(Is_Alive(self) && self AreButtonsPressed(self.QuickControls) || !Is_Alive(self) && self AdsButtonPressed() && self JumpButtonPressed())
                {
                    if(!Is_True(self.DisableQM))
                    {
                        self openQuickMenu1();
                        wait 0.5;
                    }
                }
            }
            else
            {
                if(self isInMenu(false) && !Is_Alive(self))
                    self closeMenu1();
                
                if(ReturnMapName() != "Origins")
                    self SetActionSlot(3, "");
                
                self SetActionSlot(1, "");

                if(Is_True(self.MenuNoTarget))
                    self.ignoreme = true;

                menu = self getCurrent();
                curs = self getCursor();

                //Scroll up is Aim and scroll down is Fire. Use Empty Held Weapons, or turn off Allow Game
                //Inputs In Menu, if firing while scrolling is a problem.
                if((self AdsButtonPressed() || self ActionSlotOneButtonPressed()) && !(self AttackButtonPressed() || self ActionSlotTwoButtonPressed()) || (self AttackButtonPressed() || self ActionSlotTwoButtonPressed()) && !(self AdsButtonPressed() || self ActionSlotOneButtonPressed()))
                {
                    dir = (self AdsButtonPressed() || self ActionSlotOneButtonPressed()) ? -1 : 1;

                    self setCursor(curs + dir);
                    self ScrollingSystem(dir, curs);

                    wait (self.ScrollAnimationTime + 0.005);
                }
                else if(self UseButtonPressed()) //Select is the reload/use key
                {
                    if(IsDefined(self.menuStructure) && IsDefined(self.menuStructure[curs]) && IsDefined(self GetOption(curs, OPT_FUNC)))
                    {
                        optSlider = self GetOption(curs, OPT_SLIDER);
                        optIncSlider = self GetOption(curs, OPT_INCSLIDER);
                        sliderValues = self GetOption(curs, OPT_SLIDERVALUES);

                        if(Is_True(optSlider) || Is_True(optIncSlider))
                        {
                            self ExeFunction(self GetOption(curs, OPT_FUNC), Is_True(optSlider) ? sliderValues[self.menuSlider[menu][curs]] : self.menuSlider[menu][curs], self GetOption(curs, OPT_IN1), self GetOption(curs, OPT_IN2), self GetOption(curs, OPT_IN3), self GetOption(curs, OPT_IN4));
                        }
                        else
                        {
                            self ExeFunction(self GetOption(curs, OPT_FUNC), self GetOption(curs, OPT_IN1), self GetOption(curs, OPT_IN2), self GetOption(curs, OPT_IN3), self GetOption(curs, OPT_IN4));
                            boolOpt = self GetOption(curs, OPT_BOOLOPT);

                            if(IsDefined(self.menuStructure) && IsDefined(self.menuStructure[curs]) && Is_True(boolOpt))
                            {
                                wait 0.18;
                                self RefreshMenu(menu, curs);
                            }
                        }

                        wait 0.2;
                    }
                }
                else if(self ActionslotThreeButtonPressed() && !self ActionSlotFourButtonPressed() || self ActionslotFourButtonPressed() && !self ActionSlotThreeButtonPressed())
                {
                    optSlider = self GetOption(curs, OPT_SLIDER);
                    optIncSlider = self GetOption(curs, OPT_INCSLIDER);
                    
                    if(IsDefined(self.menuStructure) && (Is_True(optSlider) || Is_True(optIncSlider))) 
                    {
                        dir = self ActionslotThreeButtonPressed() ? -1 : 1;

                        if(Is_True(optSlider))
                        {
                            self SetSlider(dir);

                            //Live sliders take effect as they move. Without this a slider is only
                            //a DISPLAY until you press Select on it -- which is why setting a
                            //value and then walking away silently kept the old one.
                            if(Is_True(self GetOption(curs, OPT_LIVESLIDER)))
                            {
                                sliderValues = self GetOption(curs, OPT_SLIDERVALUES);

                                if(IsDefined(sliderValues) && IsDefined(self.menuSlider[menu][curs]))
                                    self ExeFunction(self GetOption(curs, OPT_FUNC), sliderValues[self.menuSlider[menu][curs]], self GetOption(curs, OPT_IN1), self GetOption(curs, OPT_IN2), self GetOption(curs, OPT_IN3), self GetOption(curs, OPT_IN4));
                            }
                        }
                        else
                        {
                            self SetIncSlider(dir);
                        }

                        wait 0.13;
                    }
                }
                else if(self JumpButtonPressed()) //Back is Jump
                {
                    //"Lobby Menu" is only a root when it was opened by its own bind. Reached from the Main
                    //Menu or Quick Menu it's a submenu, so backing out returns there instead of closing.
                    atRoot = (menu == "Main" || menu == "Quick Menu" || (menu == "Lobby Menu" && self isInQuickMenu() && IsDefined(self.QuickMenuRoot) && self.QuickMenuRoot == "Lobby Menu"));

                    if(atRoot)
                    {
                        if(self isInQuickMenu())
                            self closeQuickMenu();
                        else
                            self closeMenu1();
                    }
                    else
                    {
                        if(Is_True(self.QuickExit))
                        {
                            goal = 10;
                            count = 0;

                            while(self JumpButtonPressed())
                            {
                                count++;

                                if(count >= goal)
                                    break;
                                
                                wait 0.01;
                            }

                            if(count >= goal)
                            {
                                if(self isInQuickMenu())
                                    self closeQuickMenu();
                                else
                                    self closeMenu1();
                            }
                            else
                            {
                                self newMenu();
                            }
                        }
                        else
                        {
                            self newMenu();
                        }
                    }

                    wait 0.2;
                }
            }
        }

        //Poll far more often while a menu is open. This loop's wait was the real floor on scroll
        //speed -- at 0.05 no Scrolling Speed setting below 5 could make any difference.
        wait (self isInMenu(true) ? 0.01 : 0.05);
    }
}

//Menu input blocking -- OFF by default.
//
//Game inputs stay live while the menu is open: scrolling with the gamepad causes no game input at
//all, and selecting with the mouse just triggers a reload, which is harmless. The old always-on
//block turned out to be more annoying than the inputs it was guarding against, so it's now an
//opt-in ("Allow Game Inputs In Menu" off): weapon lowered, melee/ADS actions suppressed, usability
//off. Movement and the camera are never touched either way.

MenuInputBlockStart()
{
    //NOTE: do NOT suspend weapon cycling here. It was added when scroll-up was the weapon switch
    //key, but the last thing zm_weapons::weapon_give does is switch to the new weapon -- with
    //cycling off that switch fails, so gives looked like they "appeared then vanished" and needed
    //re-selecting, and the gobblegum chew couldn't switch back, leaving players holding nothing.
    //Scrolling is Aim/Fire now, so nothing needs cycling suspended.

    if(Is_True(self.AllowGameInputsInMenu) || Is_True(self.MenuInputsBlocked))
        return;

    self.MenuInputsBlocked = true;

    //Melee is the Back key and ADS shares the scroll key, so both ACTIONS are suppressed for as
    //long as the block is on. The reads keep working -- stock zombies does exactly this while the
    //Zetsubou skull is held, and this menu's own AC130 reads buttons under frozen controls.
    self AllowMelee(false);

    if(!Is_True(self.DisableAiming))
        self AllowAds(false);

    //Left alone if something else already turned the weapon off, so this can't hand it back later
    if(!Is_True(self.Noclip) && !Is_True(self.UFOMode) && !Is_True(self.DisableWeaps) && !Is_True(self.AC130) && !Is_True(self.FlyableUFO))
    {
        self.MenuDisabledWeapons = true;

        self DisableWeapons();

        if(!Is_True(self.DisableOffhands))
            self DisableOffHandWeapons();
    }

    if(self util::isusabilityenabled())
    {
        self.MenuDisabledUsability = true;
        self util::_disableusability();
    }
}

MenuInputBlockStop()
{
    if(!Is_True(self.MenuInputsBlocked))
        return;

    self.MenuInputsBlocked = undefined;

    self AllowMelee(true);

    if(!Is_True(self.DisableAiming))
        self AllowAds(true);

    if(Is_True(self.MenuDisabledWeapons))
    {
        self.MenuDisabledWeapons = undefined;

        //Still checked on the way out, in case one of these was switched on while the menu was open
        if(!Is_True(self.Noclip) && !Is_True(self.UFOMode) && !Is_True(self.DisableWeaps) && !Is_True(self.AC130) && !Is_True(self.FlyableUFO))
        {
            self EnableWeapons();

            if(!Is_True(self.DisableOffhands))
                self EnableOffHandWeapons();
        }
    }

    if(Is_True(self.MenuDisabledUsability))
    {
        self.MenuDisabledUsability = undefined;
        self util::_enableusability();
    }
}

AllowGameInputsInMenu()
{
    self.AllowGameInputsInMenu = BoolVar(self.AllowGameInputsInMenu);

    if(Is_True(self.AllowGameInputsInMenu))
        self MenuInputBlockStop();
    else if(self isInMenu(true))
        self MenuInputBlockStart();

    self SaveMenuTheme();
}

ExeFunction(fnc, i1, i2, i3, i4, i5, i6)
{
    self endon("disconnect");

    if(!IsDefined(fnc))
        return;
    
    if(IsDefined(i6))
        return self thread [[ fnc ]](i1, i2, i3, i4, i5, i6);
    
    if(IsDefined(i5))
        return self thread [[ fnc ]](i1, i2, i3, i4, i5);
    
    if(IsDefined(i4))
        return self thread [[ fnc ]](i1, i2, i3, i4);
    
    if(IsDefined(i3))
        return self thread [[ fnc ]](i1, i2, i3);
    
    if(IsDefined(i2))
        return self thread [[ fnc ]](i1, i2);
    
    if(IsDefined(i1))
        return self thread [[ fnc ]](i1);

    return self thread [[ fnc ]]();
}

openMenu1(showAnim = true)
{
    self endon("disconnect");

    self.isInMenu = true;
    wait 0.05;

    if(!IsDefined(self.currentMenu) || self.currentMenu == "")
        self.currentMenu = "Main";
    
    if(!IsDefined(self.menu_parent))
        self.menu_parent = [];

    if(isInArray(self.menu_parent, "Players") && IsDefined(self.SavedSelectedPlayer))
        self.SelectedPlayer = self.SavedSelectedPlayer;

    self MenuInputBlockStart();
    self createMenuHud();
    self drawText(showAnim);

    if(self getCurrent() == "Players" && !Is_True(self.PlayerInfoHandler))
        self thread PlayerInfoHandler();
}

closeMenu1(showAnim = false)
{
    self endon("disconnect");

    if(self isInQuickMenu())
    {
        self closeQuickMenu();
        return;
    }

    if(!self isInMenu())
        return;
    
    self notify("menuClosed");
    self.CreditsPlaying = undefined;

    destroyAll(self.menuUI);
    self.menuUI = undefined;
    self.menuStructure = undefined;

    if(Is_True(self.isInMenu))
        self.isInMenu = BoolVar(self.isInMenu);

    self.DisableMenuControls = undefined;
    self MenuInputBlockStop();

    if(ReturnMapName() != "Origins")
        self SetActionSlot(3, "altMode");
    
    if(IsDefined(self.bgb) && self.bgb != "none")
        self SetActionSlot(1, "bgb");
    
    if(!Is_True(self.playerIgnoreMe) && Is_True(self.MenuNoTarget))
        self.ignoreme = false;
}

openQuickMenu1()
{
    self endon("disconnect");

    self.isInQuickMenu = true;
    self.SelectedPlayer = self;

    //Both the Quick Menu and the Lobby Menu run on the same state, so opening either one always starts at its own root
    self.menu_parentQM = [];
    self.currentMenuQM = "Quick Menu";
    self.QuickMenuRoot = "Quick Menu";

    self MenuInputBlockStart();
    self createMenuHud();
    self drawText(true);
}

//Opened with its own bind and, unlike every other menu here, without checking whether the player is alive.
//That's what makes it usable while sat waiting in a lobby, while dead/spectating and during the loading blackscreen.
openLobbyMenu()
{
    self endon("disconnect");

    self.isInQuickMenu = true;
    self.SelectedPlayer = self;

    self.menu_parentQM = [];
    self.currentMenuQM = "Lobby Menu";
    self.QuickMenuRoot = "Lobby Menu";

    self MenuInputBlockStart();
    self createMenuHud();
    self drawText(true);
}

closeQuickMenu()
{
    if(!self isInQuickMenu())
        return;
    
    self endon("disconnect");

    destroyAll(self.menuUI);
    self.menuUI = undefined;
    self.menuStructure = undefined;

    if(Is_True(self.isInQuickMenu))
        self.isInQuickMenu = BoolVar(self.isInQuickMenu);

    self.DisableMenuControls = undefined;
    self MenuInputBlockStop();

    if(ReturnMapName() != "Origins")
        self SetActionSlot(3, "altMode");
    
    if(IsDefined(self.bgb) && self.bgb != "none")
        self SetActionSlot(1, "bgb");
    
    if(!Is_True(self.playerIgnoreMe) && Is_True(self.MenuNoTarget))
        self.ignoreme = false;
}

drawText(showAnim = false)
{
    self endon("menuClosed");
    self endon("disconnect");

    self DestroyOpts();
    self RunMenuOptions(self getCurrent());
    self SetMenuTitle();

    if(!IsDefined(self.menuStructure) || !self.menuStructure.size)
        self addOpt("No Options Found");
    
    cursor = self getCursor();
    maxOptions = self GetMaxOptions();
    
    if(!IsDefined(cursor))
        self setCursor(0);
    
    if(self getCursor() >= self.menuStructure.size)
        self setCursor((self.menuStructure.size - 1));
    
    hud = Array("text", "subMenu", "BoolOpt", "BoolBack", "BoolText", "IntSlider", "StringSlider", "invalidOption", "optBack");
    numOpts = (self.menuStructure.size > maxOptions) ? maxOptions : self.menuStructure.size;
    start = self GetScrollStart(self getCursor());

    for(a = 0; a < hud.size; a++)
    {
        if(!IsDefined(self.menuUI[hud[a]]))
            self.menuUI[hud[a]] = [];
    }

    offset = (self.MenuDesign == "Classic") ? 11 : (self.MenuDesign == "AIO") ? 15 : (self.MenuDesign == "Basic") ? 30 : (Int(self MenuRowHeight() / 2) + 2);
    startY = (self.menuUI["background"].y + offset);

    for(a = 0; a < numOpts; a++)
    {
        self createOption((start + a), (startY + (a * self MenuRowHeight())), ((start + a) == self getCursor()), showAnim);

        if(Is_True(showAnim))
        {
            for(b = 0; b < hud.size; b++)
            {
                if(!IsDefined(self.menuUI[hud[b]]) || !self.menuUI[hud[b]].size || !IsDefined(self.menuUI[hud[b]][(start + a)]))
                    continue;
                
                self.menuUI[hud[b]][(start + a)] thread hudFade((Is_True(self.SpotlightCursor) && ((start + a) != self getCursor())) ? 0.78 : 1, (a * 0.1));
            }
        }
    }

    if(!IsDefined(self.menuUI["text"][self getCursor()]))
        self.menuCursor[self getCurrent()] = (self.menuStructure.size - 1);
    
    if(IsDefined(self.menuUI["scroller"]) && IsDefined(self.menuUI["text"][self getCursor()]))
    {
        scrollOffset = (self.MenuDesign == "AIO") ? 11 : Int(self MenuRowHeight() / 2);
        self.menuUI["scroller"].y = (self.menuUI["text"][self getCursor()].y - scrollOffset);

        if(IsDefined(self.menuUI["scrollerAccent"]))
            self.menuUI["scrollerAccent"].y = self.menuUI["scroller"].y;

        if(IsDefined(self.menuUI["cursIndex"]))
        {
            self.menuUI["cursIndex"] SetValue(self getCursor() + 1);
            self.menuUI["optCount"] SetValue(self.menuStructure.size);

            if(IsDefined(self.menuUI["cursIndex"]))
            {
                posOffset = (self.menuStructure.size >= 10) ? 16 : 12;

                self.menuUI["counterSep"].x = self.menuUI["background"].x + (self.menuUI["background"].width - posOffset);
                self.menuUI["cursIndex"].x = self.menuUI["counterSep"].x - 3;
                self.menuUI["optCount"].x = self.menuUI["counterSep"].x + 3;
            }
        }
    }

    if(IsDefined(self.menuUI) && IsDefined(self.menuUI["text"]) && self.menuUI["text"].size)
    {
        heightOffset = (self.MenuDesign == "Classic") ? 25 : (self.MenuDesign == "AIO") ? 31 : (self.MenuDesign == "Basic") ? 40 : (self MenuRowHeight() + 4);

        if(IsDefined(self.menuUI["background"]))
            self.menuUI["background"] SetShaderValues(undefined, undefined, (heightOffset + (self MenuRowHeight() * (self.menuUI["text"].size - 1))));

        //Classic draws its banner as a frame behind the whole panel, so it grows with it. The main design
        //uses a fixed height header bar -- stretching that one painted the accent colour over the entire menu.
        if(IsDefined(self.menuUI["banner"]) && self.MenuDesign == "Classic")
            self.menuUI["banner"] SetShaderValues(undefined, undefined, 14 + self.menuUI["background"].height);

        if(IsDefined(self.menuUI["bottomLine"]))
        {
            self.menuUI["bottomLine"].y = (self.menuUI["background"].y + self.menuUI["background"].height);

            if(IsDefined(self.menuUI["cursIndex"]))
            {
                self.menuUI["counterSep"].y = self.menuUI["bottomLine"].y + (self.menuUI["bottomLine"].height + 7);
                self.menuUI["cursIndex"].y = self.menuUI["bottomLine"].y + (self.menuUI["bottomLine"].height + 7);
                self.menuUI["optCount"].y = self.menuUI["bottomLine"].y + (self.menuUI["bottomLine"].height + 7);
            }

            if(self.MenuDesign == "AIO")
            {
                if(IsDefined(self.menuUI["menuName"]))
                    self.menuUI["menuName"].y = (self.menuUI["bottomLine"].y + ((self.menuUI["bottomLine"].height / 2) - 1));
                
                if(IsDefined(self.menuUI["backgroundouter"]))
                    self.menuUI["backgroundouter"] SetShaderValues(undefined, undefined, (4 + (self.menuUI["background"].height + self.menuUI["separator"].height + self.menuUI["bottomLine"].height)));
            }
        }
    }
}

createOption(index = 0, optY = 0, selected = false, fadeIn = false)
{
    boolVal = self GetOption(index, OPT_BOOL);
    boolOpt = self GetOption(index, OPT_BOOLOPT);
    optName = self GetOption(index, OPT_NAME);
    optFunc = self GetOption(index, OPT_FUNC);
    optSlider = self GetOption(index, OPT_SLIDER);
    optIncSlider = self GetOption(index, OPT_INCSLIDER);
    sliderValues = self GetOption(index, OPT_SLIDERVALUES);

    fontColor = (!selected || self.MenuDesign == "Native" || self.MenuDesign == "Classic" || !Is_True(self.ColoredCursor)) ? (1, 1, 1) : self.MainTheme;

    //Base size comes from the chosen text size, and Large Cursor scales up from there rather than
    //jumping to a fixed 1.2 that no longer matches the row
    baseScale = self MenuTextScale();
    fontScale = (Is_True(self.LargeCursor) && selected) ? (baseScale * 1.15) : baseScale;

    alpha = Is_True(fadeIn) ? 0 : (Is_True(self.SpotlightCursor) && !selected) ? 0.78 : 1;

    //Breathing room at the edges. 4px hugged the panel border and made the list feel cramped.
    pad = 6;
    optX = (self.menuUI["background"].x + pad);

    //Clear-view Quick Menu draws NO per-row plates -- fully clear, same as its submenus. The rows
    //used to carry small dark plates, but the plain floating-text look reads fine and was preferred.

    if(Is_True(boolOpt) && self.BoolDisplay != "Text Color")
    {
        if(self.BoolDisplay == "Boxes")
        {
            boxX = (self.BoolLocation == "Left") ? (self.menuUI["background"].x + (pad + 5)) : (self.menuUI["background"].x + (self.menuUI["background"].width - (pad + 4)));

            self.menuUI["BoolBack"][index] = self createRectangle("CENTER", boxX, optY, 10, 10, (0.25, 0.25, 0.25), 5, alpha, "white");
            self.menuUI["BoolOpt"][index] = self createRectangle("CENTER", boxX, optY, 8, 8, Is_True(boolVal) ? self.MainTheme : (0, 0, 0), 6, alpha, "white");
            
            if(self.BoolLocation == "Left")
                optX = ((self.menuUI["BoolBack"][index].x + (self.menuUI["BoolBack"][index].width / 2)) + 4);
        }
        else
        {
            self.menuUI["BoolText"][index] = self createText(self MenuFont(), fontScale, 5, Is_True(boolVal) ? "ON" : "OFF", "RIGHT", (self.menuUI["background"].x + (self.menuUI["background"].width - pad)), optY, alpha, fontColor);
        }
    }

    if(IsDefined(optFunc) && optFunc == ::newMenu)
        self.menuUI["subMenu"][index] = self createText(self MenuFont(), fontScale, 5, ">", "RIGHT", (self.menuUI["background"].x + (self.menuUI["background"].width - pad)), optY, alpha, fontColor);

    if(Is_True(optIncSlider))
        self.menuUI["IntSlider"][index] = self createText(self MenuFont(), fontScale, 5, self.menuSlider[self getCurrent()][index], "RIGHT", (self.menuUI["background"].x + (self.menuUI["background"].width - pad)), optY, alpha, fontColor);

    if(Is_True(optSlider))
        self.menuUI["StringSlider"][index] = self createText(self MenuFont(), fontScale, 5, "< " + sliderValues[self.menuSlider[self getCurrent()][index]] + " > [" + (self.menuSlider[self getCurrent()][index] + 1) + "/" + sliderValues.size + "]", "RIGHT", (self.menuUI["background"].x + (self.menuUI["background"].width - pad)), optY, alpha, fontColor);

    self.menuUI["text"][index] = self createText(self MenuFont(), fontScale, 5, optName, "LEFT", optX, optY, alpha, (self.BoolDisplay == "Text Color" && Is_True(boolOpt) && Is_True(boolVal)) ? (0, 1, 0) : fontColor);

    if(IsInvalidOption(optName))
        self.menuUI["invalidOption"][index] = self createRectangle("CENTER", (self.menuUI["background"].x + (self.menuUI["background"].width / 2)), optY, (self.MenuWidth - 60), 1, self.MainTheme, 5, 0.4, "white");
}

ScrollingSystem(dir, OldCurs)
{
    self endon("menuClosed");
    self endon("disconnect");

    curs = self getCursor();
    hud = Array("text", "BoolOpt", "BoolBack", "BoolText", "subMenu", "IntSlider", "StringSlider", "invalidOption", "optBack");
    size = self.menuStructure.size;
    maxOptions = self GetMaxOptions();
    time = self.ScrollAnimationTime;

    if(curs < 0 || curs > (size - 1))
    {
        self setCursor((curs < 0) ? (size - 1) : 0);

        curs = self getCursor();
        OldCurs = curs;

        if(size > maxOptions)
        {
            self RefreshMenu();
            return;
        }
    }
    else
    {
        oldStart = self GetScrollStart(OldCurs);
        newStart = self GetScrollStart(curs);

        if(size > maxOptions && oldStart != newStart)
        {
            diff = (newStart - oldStart);

            if(diff != 1 && diff != -1)
            {
                self RefreshMenu();
                return;
            }

            scrollDown = (newStart > oldStart);
            anchorRow = scrollDown ? ((oldStart + maxOptions) - 1) : oldStart;

            if(!IsDefined(self.menuUI["text"][anchorRow]))
            {
                self RefreshMenu();
                return;
            }

            remove = scrollDown ? oldStart : ((oldStart + maxOptions) - 1);
            create = scrollDown ? (oldStart + maxOptions) : (oldStart - 1);
            optsStart = scrollDown ? (oldStart + 1) : oldStart;
            optsEnd = scrollDown ? ((oldStart + maxOptions) - 1) : ((oldStart + maxOptions) - 2);
            optY = self.menuUI["text"][anchorRow].y;

            for(a = 0; a < hud.size; a++)
            {
                if(IsDefined(self.menuUI[hud[a]][remove]))
                {
                    if(time > 0)
                        self.menuUI[hud[a]][remove] thread hudFadeDestroy(0, time);
                    else
                        self.menuUI[hud[a]][remove] DestroyHud();

                    self.menuUI[hud[a]][remove] = undefined;
                }
            }

            for(a = optsStart; a <= optsEnd; a++)
            {
                for(b = 0; b < hud.size; b++)
                {
                    if(!IsDefined(self.menuUI[hud[b]][a]) || Is_True(self.menuUI[hud[b]][a].fadeDestroy))
                        continue;

                    newY = scrollDown ? (self.menuUI[hud[b]][a].y - self MenuRowHeight()) : (self.menuUI[hud[b]][a].y + self MenuRowHeight());

                    if(self.menuUI[hud[b]][a].y != newY)
                        self.menuUI[hud[b]][a] thread hudMoveY(newY, time);
                }
            }

            self createOption(create, optY, self getCursor() == create, true);
            self HudArchiveState(newStart, maxOptions, hud);

            for(a = 0; a < hud.size; a++)
            {
                if(IsDefined(self.menuUI[hud[a]][create]))
                    self.menuUI[hud[a]][create] thread hudFade((Is_True(self.SpotlightCursor) && create != curs || hud[a] == "invalidOption") ? 0.78 : 1, time);
            }
        }
    }

    if(IsDefined(self.menuStructure[curs]) && IsInvalidOption(self GetOption(curs, OPT_NAME)))
    {
        wait (time / 2);
        self setCursor(curs + dir);

        if(oldStart != newStart)
        {
            self RefreshMenu();
            return;
        }

        return self ScrollingSystem(dir, curs);
    }

    for(a = 0; a < size; a++)
    {
        for(b = 0; b < hud.size; b++)
        {
            if(!IsDefined(self.menuUI[hud[b]][a]) || hud[b] == "invalidOption" || Is_True(self.menuUI[hud[b]][a].fadeDestroy))
                continue;
            
            if(hud[b] != "BoolOpt" && hud[b] != "BoolBack" && hud[b] != "optBack")
            {
                boolVal = self GetOption(a, OPT_BOOL);
                boolOpt = self GetOption(a, OPT_BOOLOPT);

                self.menuUI[hud[b]][a] hudFadeColor((self.BoolDisplay == "Text Color" && Is_True(boolOpt) && Is_True(boolVal)) ? (0, 1, 0) : (curs != a || self.MenuDesign == "Native" || self.MenuDesign == "Classic" || !Is_True(self.ColoredCursor)) ? (1, 1, 1) : self.MainTheme, time);
                //Scale from the Text Size setting, not a hardcoded 1 -- the hardcode shrank every
                //row back to the smallest size the moment you scrolled
                self.menuUI[hud[b]][a] ChangeFontscaleOverTime1((Is_True(self.LargeCursor) && curs == a) ? (self MenuTextScale() * 1.15) : self MenuTextScale(), time);
            }

            self.menuUI[hud[b]][a] thread hudFade((Is_True(self.SpotlightCursor) && a != curs || hud[b] == "invalidOption") ? 0.78 : 1, time);
        }
    }
    
    scrollOffset = (self.MenuDesign == "AIO") ? 11 : Int(self MenuRowHeight() / 2);
    scrollPos = (self.menuUI["text"][curs].y - scrollOffset);

    if(IsDefined(self.menuUI["scroller"]) && IsDefined(self.menuUI["text"][curs]) && self.menuUI["scroller"].y != scrollPos)
        self.menuUI["scroller"] thread hudMoveY(scrollPos, time);

    if(IsDefined(self.menuUI["scrollerAccent"]) && self.menuUI["scrollerAccent"].y != scrollPos)
        self.menuUI["scrollerAccent"] thread hudMoveY(scrollPos, time);
    
    if(IsDefined(self.menuUI["cursIndex"]))
        self.menuUI["cursIndex"] SetValue(curs + 1);
}

HudArchiveState(start, maxOptions, hud)
{
    end = ((start + maxOptions) - 1);
    count = self.hud_count;

    for(a = start; a <= end; a++)
    {
        for(b = 0; b < hud.size; b++)
        {
            if(IsDefined(self.menuUI[hud[b]][a]) && !Is_True(self.menuUI[hud[b]][a].fadeDestroy))
                count--;
        }
    }

    if(count < 0)
        count = 0;

    newCount = count;

    for(a = start; a <= end; a++)
    {
        for(b = 0; b < hud.size; b++)
        {
            if(!IsDefined(self.menuUI[hud[b]][a]) || Is_True(self.menuUI[hud[b]][a].fadeDestroy))
                continue;

            self.menuUI[hud[b]][a].archived = self ShouldArchive(newCount);
            newCount++;
        }
    }
}

GetScrollStart(cursor)
{
    if(!IsDefined(self.menuStructure) || !self.menuStructure.size)
        return 0;

    size = self.menuStructure.size;
    maxOptions = self GetMaxOptions();

    if(size <= maxOptions)
        return 0;

    sub = Int((maxOptions - 1) / 2);
    add = Int((maxOptions + 1) / 2);

    if(cursor <= sub)
        return 0;

    if(cursor >= (size - add))
        return (size - maxOptions);

    return (cursor - sub);
}

//isInMenu(true), not isInMenu(). The no-argument overload only reports the MAIN menu -- in the Quick
//Menu it returns false, so this returned immediately and the soft lock never happened. "Reposition
//Quick Menu" therefore ran its whole drag loop with menu input still live: the option rows were never
//torn down and every Action Slot press was read twice, once to move the panel and once by the menu's
//own control loop, so dragging the Quick Menu scrolled and fired options underneath it.
SoftLockMenu(bgHeight = 100, hideScroller = false)
{
    if(!self hasMenu() || !self isInMenu(true))
        return;

    self endon("disconnect");

    self.DisableMenuControls = true;
    self DestroyOpts();

    destroyHud = Array("counterSep", "cursIndex", "optCount");

    for(a = 0; a < destroyHud.size; a++)
    {
        if(IsDefined(self.menuUI[destroyHud[a]]))
            self.menuUI[destroyHud[a]] DestroyHud();
    }

    if(IsDefined(self.menuUI["scroller"]) && hideScroller)
        self.menuUI["scroller"].alpha = 0;

    if(IsDefined(self.menuUI["scrollerAccent"]) && hideScroller)
        self.menuUI["scrollerAccent"].alpha = 0;

    if(IsDefined(self.menuUI["background"]))
        self.menuUI["background"] SetShaderValues(undefined, self.MenuWidth, bgHeight);
    
    //Classic draws its banner as a frame behind the whole panel, so it grows with it. The main design
    //uses a fixed height header bar -- stretching that one painted the accent colour over the entire menu.
    if(IsDefined(self.menuUI["banner"]) && self.MenuDesign == "Classic")
        self.menuUI["banner"] SetShaderValues(undefined, undefined, 14 + self.menuUI["background"].height);

    if(IsDefined(self.menuUI["bottomLine"]))
        self.menuUI["bottomLine"].y = self.menuUI["background"].y + (self.menuUI["background"].height - 1);

    if(self.MenuDesign == "AIO")
    {
        if(IsDefined(self.menuUI["menuName"]))
            self.menuUI["menuName"].y = self.menuUI["bottomLine"].y + ((self.menuUI["bottomLine"].height / 2) - 1);
        
        if(IsDefined(self.menuUI["backgroundouter"]))
            self.menuUI["backgroundouter"] SetShaderValues(undefined, undefined, (3 + (self.menuUI["background"].height + self.menuUI["separator"].height + self.menuUI["bottomLine"].height)));
    }
}

SoftUnlockMenu()
{
    if(!self hasMenu() || !self isInMenu(true))
        return;

    self endon("disconnect");

    self.CreditsPlaying = undefined;

    //The Quick Menu cannot go through closeMenu1 + openMenu1. closeMenu1 correctly hands off to
    //closeQuickMenu, but openMenu1 then unconditionally opens the MAIN menu -- so soft-unlocking
    //from the Quick Menu would have dumped the player somewhere they never asked to be. Worse for
    //the Lobby Menu, which shares isInQuickMenu: openQuickMenu1 resets currentMenuQM back to
    //"Quick Menu", so even the quick-menu opener is the wrong tool.
    //
    //Rebuild in place instead. The panel state is already correct; only the HUD needs redrawing,
    //and staying inside the menu means the input block correctly stays up throughout.
    if(self isInQuickMenu())
    {
        self.DisableMenuControls = true;

        destroyAll(self.menuUI);
        self.menuUI = undefined;
        self.menuStructure = undefined;

        self createMenuHud();
        self drawText(false);
        wait 0.1;

        self.DisableMenuControls = undefined;
        return;
    }

    self closeMenu1();
    self.DisableMenuControls = true;

    self openMenu1(false);
    wait 0.1;

    self.DisableMenuControls = undefined;
}

SetMenuTitle(title)
{
    self endon("disconnect");

    if(!IsDefined(self.menuUI["title"]))
        return;

    if(!IsDefined(title))
        title = self.menuTitle;

    self.menuUI["title"] SetTextString(title);
}

RefreshMenu(menu, curs, force)
{
    self endon("disconnect");

    if(IsDefined(menu) && !IsDefined(curs) || !IsDefined(menu) && IsDefined(curs))
        return;
    
    if(IsDefined(menu) && IsDefined(curs))
    {
        foreach(player in level.players)
        {
            if(!IsDefined(player) || !IsDefined(player.menuUI) || !player hasMenu() || !player isInMenu(true) || Is_True(player.DisableMenuControls))
                continue;
            
            if(player getCurrent() == menu || self != player && player PlayerHasOption(self, menu, curs))
            {
                if(IsDefined(player.menuUI["text"][curs]) || player == self && player getCurrent() == menu && IsDefined(player.menuUI["text"][curs]) || self != player && player PlayerHasOption(self, menu, curs) || IsDefined(force) && force)
                    player drawText();
            }
        }
    }
    else
    {
        if(IsDefined(self) && self hasMenu() && self isInMenu(true) && !Is_True(self.DisableMenuControls))
        {
            self drawText();
        }
    }
}

PlayerHasOption(source, menu, curs)
{
    option = source GetOption(curs, OPT_NAME);

    if(IsDefined(self.menuStructure) && self.menuStructure.size && IsDefined(option))
    {
        for(a = 0; a < self.menuStructure.size; a++)
        {
            if(option == self GetOption(a, OPT_NAME) && (source.SelectedPlayer == self || self.SelectedPlayer == self && source.SelectedPlayer == source && self getCurrent() == menu))
                return true;
        }
    }

    return false;
}

DestroyOpts()
{
    self endon("disconnect");
    
    hud = Array("text", "BoolOpt", "BoolBack", "BoolText", "subMenu", "IntSlider", "StringSlider", "invalidOption", "optBack");
    
    if(IsDefined(self.menuUI) && self.menuUI.size)
    {
        for(a = 0; a < hud.size; a++)
        {
            if(IsDefined(self.menuUI[hud[a]]) && self.menuUI[hud[a]].size)
            {
                destroyAll(self.menuUI[hud[a]]);
                self.menuUI[hud[a]] = undefined;
            }
        }
    }

    self.menuStructure = undefined;
}

IsInvalidOption(text)
{
    if(!IsDefined(text))
        return true;
    
    if(!IsDefined(text.size)) //.size of localized string will be undefined -- Even if the string = "" the size should be 0
        return false;
    
    if(text == "")
        return true;
    
    for(a = 0; a < text.size; a++)
    {
        if(text[a] != " ")
            return false;
    }
    
    return true;
}

BackMenu()
{
    if(!self isInQuickMenu())
    {
        if(IsDefined(self.menu_parent) && self.menu_parent.size)
            return self.menu_parent[(self.menu_parent.size - 1)];
        
        return "Main";
    }

    if(IsDefined(self.menu_parentQM) && self.menu_parentQM.size)
        return self.menu_parentQM[(self.menu_parentQM.size - 1)];

    //QuickMenuRoot tells the two menus that share this state apart, so backing out of a Lobby Menu
    //submenu returns to the Lobby Menu instead of dropping into the Quick Menu
    return IsDefined(self.QuickMenuRoot) ? self.QuickMenuRoot : "Quick Menu";
}

isInMenu(iqm)
{
    return Is_True(self.isInMenu) || Is_True(iqm) && Is_True(self.isInQuickMenu);
}

isInQuickMenu()
{
    return Is_True(self.isInQuickMenu);
}

getCurrent()
{
    if(!self isInMenu(true))
        return;
    
    if(self isInQuickMenu())
        return self.currentMenuQM;

    return self.currentMenu;
}

getCursor()
{
    if(!IsDefined(self.menuCursor))
        return;
    
    if(!IsDefined(self.menuCursor[self getCurrent()]))
        self.menuCursor[self getCurrent()] = 0;
    
    return self.menuCursor[self getCurrent()];
}

setCursor(curs)
{
    if(!IsDefined(self.menuCursor))
        self.menuCursor = [];
    
    self.menuCursor[self getCurrent()] = curs;
}

//Points the slider that was just added at the value actually in effect, so opening the menu shows
//the real setting instead of snapping back to the first entry.
SetSliderStart(value)
{
    if(!IsDefined(value) || !IsDefined(self.menuStructure) || !self.menuStructure.size)
        return;

    index = (self.menuStructure.size - 1);
    values = self GetOption(index, OPT_SLIDERVALUES);
    menu = self isInQuickMenu() ? self.currentMenuQM : self.currentMenu;

    if(!IsDefined(values) || !values.size || !IsDefined(self.menuSlider) || !IsDefined(self.menuSlider[menu]))
        return;

    for(a = 0; a < values.size; a++)
    {
        if(values[a] == value)
        {
            self.menuSlider[menu][index] = a;
            return;
        }
    }
}

SetSlider(dir)
{
    menu = self getCurrent();
    curs = self getCursor();

    if(!IsDefined(self.menuSlider))
        self.menuSlider = [];
    
    if(!IsDefined(self.menuSlider[menu]))
        self.menuSlider[menu] = [];
    
    if(!IsDefined(self.menuSlider[menu][curs]))
        self.menuSlider[menu][curs] = 0;

    sliderValues = self GetOption(curs, OPT_SLIDERVALUES);

    if(!IsDefined(sliderValues) || !sliderValues.size)
        sliderValues = Array("invalid slider");

    max = (sliderValues.size - 1);

    self.menuSlider[menu][curs] += (!IsDefined(dir) || !IsInt(dir) || dir > 0) ? 1 : -1;
    
    if((self.menuSlider[menu][curs] > max) || (self.menuSlider[menu][curs] < 0))
        self.menuSlider[menu][curs] = (self.menuSlider[menu][curs] > max) ? 0 : max;
    
    if(IsDefined(self.menuUI) && IsDefined(self.menuUI["StringSlider"]) && IsDefined(self.menuUI["StringSlider"][curs]))
        self.menuUI["StringSlider"][curs] SetTextString("< " + sliderValues[self.menuSlider[menu][curs]] + " > [" + (self.menuSlider[menu][curs] + 1) + "/" + sliderValues.size + "]");
}

SetIncSlider(dir)
{
    menu = self getCurrent();
    curs = self getCursor();

    if(!IsDefined(self.menuSlider))
        self.menuSlider = [];
    
    if(!IsDefined(self.menuSlider[menu]))
        self.menuSlider[menu] = [];
    
    if(!IsDefined(self.menuSlider[menu][curs]))
        self.menuSlider[menu][curs] = 0;
    
    val = self GetOption(curs, OPT_INCREMENT);
    max = self GetOption(curs, OPT_MAX);
    min = self GetOption(curs, OPT_MIN);
    
    if(self.menuSlider[menu][curs] < max && (self.menuSlider[menu][curs] + val) > max || (self.menuSlider[menu][curs] > min) && (self.menuSlider[menu][curs] - val) < min)
        self.menuSlider[menu][curs] = (self.menuSlider[menu][curs] < max && (self.menuSlider[menu][curs] + val) > max) ? max : min;
    else
        self.menuSlider[menu][curs] += (!IsDefined(dir) || !IsInt(dir) || dir > 0) ? val : (val * -1);
    
    if((self.menuSlider[menu][curs] > max) || (self.menuSlider[menu][curs] < min))
        self.menuSlider[menu][curs] = (self.menuSlider[menu][curs] > max) ? min : max;
    
    if(IsDefined(self.menuUI) && IsDefined(self.menuUI["IntSlider"]) && IsDefined(self.menuUI["IntSlider"][curs]))
        self.menuUI["IntSlider"][curs] SetValue(self.menuSlider[menu][curs]);
}

newMenu(menu, dontSave, i1)
{
    self endon("disconnect");
    self notify("EndSwitchWeaponMonitor");
    self endon("menuClosed");

    if(!IsDefined(self.menu_parent))
        self.menu_parent = [];
    
    if(!IsDefined(self.menu_parentQM))
        self.menu_parentQM = [];

    if(self getCurrent() == "Players" && IsDefined(menu))
    {
        player = level.players[self getCursor()];

        //A player disconnecting while their row is highlighted left this undefined, and every call
        //below it then ran on nothing. That's a hard crash rather than a graceful error.
        if(!IsDefined(player) || !IsPlayer(player))
            return self iPrintlnBold("^1ERROR: ^7That Player Is No Longer In The Game");

        //This will make it so only the host developers can access the host's player options. Also, only the developers can access other developer's player options.
        if(player IsHost() && !self IsHost() && !self isDeveloper() || player isDeveloper() && !self isDeveloper())
            return self iPrintlnBold("^1ERROR: ^7Access Denied");

        self.SelectedPlayer = player;
        self.SavedSelectedPlayer = player; //Fix for force closing the menu while navigating a players options and opening the quick menu.
    }
    else if(self getCurrent() == "Players" && !IsDefined(menu))
    {
        self.SelectedPlayer = self;
    }
    else if(self isInMenu(false) && isInArray(self.menu_parent, "Players"))
    {
        self.SelectedPlayer = self.SavedSelectedPlayer;
    }
    
    if(!IsDefined(menu))
    {
        menu = self BackMenu();
        
        if(!self isInQuickMenu())
            self.menu_parent[(self.menu_parent.size - 1)] = undefined;
        else
            self.menu_parentQM[(self.menu_parentQM.size - 1)] = undefined;
    }
    else
    {
        if(!IsDefined(dontSave) || IsDefined(dontSave) && !dontSave)
        {
            if(!self isInQuickMenu())
                self.menu_parent[self.menu_parent.size] = self getCurrent();
            else
                self.menu_parentQM[self.menu_parentQM.size] = self getCurrent();
        }
    }

    for(a = 0; a < self.menuStructure.size; a++)
    {
        optIncSlider = self GetOption(a, OPT_INCSLIDER);

        if(!IsDefined(self.menuStructure[a]) || !Is_True(optIncSlider) || !IsDefined(self.menuSlider) || !IsDefined(self.menuSlider[menu]))
            continue;
        
        optStart = self GetOption(a, OPT_START);

        if(IsDefined(self.menuSlider[menu][a]) && IsDefined(optStart) && self.menuSlider[menu][a] == optStart)
            self.menuSlider[menu][a] = undefined;
    }
    
    if(!self isInQuickMenu())
        self.currentMenu = menu;
    else
        self.currentMenuQM = menu;

    refresh = IsVerkoMap() ? Array("Weaponry") : Array("Weapon Options", "Weapon Attachments", "Weapon AAT");

    if(isInArray(refresh, menu)) //Submenus that should be refreshed when player switches weapons
    {
        player = self.SelectedPlayer;

        if(IsDefined(player))
            player thread WatchMenuWeaponSwitch(menu, self);
    }

    if(menu == "Players" && !Is_True(self.PlayerInfoHandler))
        self thread PlayerInfoHandler();
    
    if(isDefined(i1))
    {
        self.EntityEditorNumber = i1;
    }
    
    self drawText();
}

WatchMenuWeaponSwitch(menu, player)
{
    self endon("disconnect");
    player endon("disconnect");
    player endon("menuClosed");
    player endon("EndSwitchWeaponMonitor");

    while(player getCurrent() == menu)
    {
        self waittill("weapon_change", newWeapon);

        if(player getCurrent() == menu)
            player RefreshMenu(player getCurrent(), player getCursor(), true);
    }
}

PlayerInfoHandler()
{
    if(Is_True(self.PlayerInfoHandler) || Is_True(level.DisablePlayerInfo))
        return;
    self.PlayerInfoHandler = true;

    self endon("disconnect");

    wait 0.1; //buffer (needed)
    bgTempX = 0;

    self.playerInfoHud = [];

    while(self isInMenu() && self getCurrent() == "Players" && !Is_True(level.DisablePlayerInfo))
    {
        player = level.players[self getCursor()];
        infoString = (IsDefined(player) && IsPlayer(player)) ? (player IsHost() || player isDeveloper()) ? "HIDDEN" : player BuildInfoString() : "^1PLAYER NOT FOUND";
        
        if(!IsDefined(self.menuUI["scroller"]) || !IsDefined(self.menuUI["background"]))
            break;
        
        bgAlpha = (self.MenuDesign == "Classic") ? 0.85 : 1;
        bgColor = (self.MenuDesign == "Classic") ? (25, 25, 25) : (self.MenuDesign == "Apparition") ? (42, 42, 42) : (0, 0, 0);

        if(!IsDefined(self.playerInfoHud["background"]))
            self.playerInfoHud["background"] = self createRectangle("TOP_LEFT", bgTempX, self.menuUI["scroller"].y, 0, 0, bgColor, 2, bgAlpha, "white");
        
        if(!IsDefined(self.playerInfoHud["outline"]))
            self.playerInfoHud["outline"] = self createRectangle("TOP_LEFT", (bgTempX - 1), (self.menuUI["scroller"].y - 1), 0, 0, self.MainTheme, 1, 1, "white");
        
        if(!IsDefined(self.playerInfoHud["string"]))
            self.playerInfoHud["string"] = self createText("default", 1.2, 3, "", "LEFT", (self.playerInfoHud["background"].x + 1), (self.playerInfoHud["background"].y + 6), 1, (1, 1, 1));

        if(self.playerInfoHud["string"].text != infoString)
            self.playerInfoHud["string"] SetTextString(infoString);
        
        width = self.playerInfoHud["string"] GetTextWidth3arc(self);
        bgTempX = (self.menuUI["background"].x > 97) ? (self.menuUI["background"].x - (width + 5)) : ((self.menuUI["background"].x + self.menuUI["background"].width) + 15);

        if(self.playerInfoHud["background"].y != self.menuUI["scroller"].y || self.playerInfoHud["background"].x != bgTempX)
        {
            self.playerInfoHud["background"].y = self.menuUI["scroller"].y;
            self.playerInfoHud["outline"].y = (self.menuUI["scroller"].y - 1);
            self.playerInfoHud["string"].y = self.playerInfoHud["background"].y + 6;

            self.playerInfoHud["background"].x = bgTempX;
            self.playerInfoHud["outline"].x = (bgTempX - 1);
            self.playerInfoHud["string"].x = (self.playerInfoHud["background"].x + 1);
        }
        
        if(self.playerInfoHud["background"].width != width || self.playerInfoHud["background"].height != CorrectNL_BGHeight(infoString))
        {
            height = CorrectNL_BGHeight(infoString);
            
            self.playerInfoHud["background"] SetShaderValues(undefined, width, height);
            self.playerInfoHud["outline"] SetShaderValues(undefined, (width + 2), (height + 2));
        }

        wait 0.01;
    }

    keys = GetArrayKeys(self.playerInfoHud);

    foreach(key in keys)
    {
        if(IsDefined(self.playerInfoHud[key]))
            self.playerInfoHud[key] DestroyHud();
    }

    self.PlayerInfoHandler = undefined;
    self.playerInfoHud = undefined;
}

BuildInfoString()
{
    strng = "";
    strng += "^1PLAYER INFO:";
    strng += "\n^7Name: ^2" + CleanName(self getName());
    strng += "\n^7Verification: ^2" + self.accessLevel;

    if(Is_True(level.IncludeIPInfo))
        strng += "\n^7IP: ^2" + StrTok(self GetIPAddress(), "Public Addr: ")[0];
    
    strng += "\n^7XUID: ^2" + self GetXUID();
    strng += "\n^7STEAM ID: ^2" + self GetXUID(1);
    strng += "\n^7Controller: ^2" + (self GamepadUsedLast() ? "Yes" : "No");

    weapon = self GetCurrentWeapon();
    weaponName = (IsDefined(weapon) && IsDefined(weapon.name) && weapon != level.weaponnone) ? weapon.name : "None";

    strng += "\n^7Weapon: ^2" + StrTok(weaponName, "+")[0]; //Can't use the displayname

    return strng;
}

AreButtonsPressed(btnArray)
{
    pressed = false;

    foreach(buttonString in btnArray)
    {
        switch(buttonString)
        {
            case "+actionslot 1":
                pressed = self ActionSlotOneButtonPressed();
                break;
            
            case "+actionslot 2":
                pressed = self ActionSlotTwoButtonPressed();
                break;
            
            case "+actionslot 3":
                pressed = self ActionSlotThreeButtonPressed();
                break;
            
            case "+actionslot 4":
                pressed = self ActionslotFourButtonPressed();
                break;
            
            case "+melee":
                pressed = self MeleeButtonPressed();
                break;
            
            case "+speed_throw":
                pressed = self AdsButtonPressed();
                break;
            
            case "+attack":
                pressed = self AttackButtonPressed();
                break;
            
            case "+breath_sprint":
                pressed = self SprintButtonPressed();
                break;
            
            case "+activate":
                pressed = self UseButtonPressed();
                break;
            
            case "+frag":
                pressed = self FragButtonPressed();
                break;
            
            case "+smoke":
                pressed = self SecondaryOffhandButtonPressed();
                break;
            
            case "+stance":
                pressed = self StanceButtonPressed();
                break;
            
            case "+gostand":
                pressed = self JumpButtonPressed();
                break;
            
            case "None":
                pressed = true;
                break;
            
            default:
                pressed = false;
                break;
        }

        if(!pressed) //After checking either button, if this variable is still false, then the player didn't press the opening bind(s)
            return false;
    }

    return true;
}

//There are three menus with their own binds now, so the controls array is looked up by name instead of a true/false
GetControlsArray(type)
{
    if(IsDefined(type) && type == "Quick Menu")
        return self.QuickControls;

    if(IsDefined(type) && type == "Lobby Menu")
        return self.LobbyControls;

    return self.OpenControls;
}

SetControlsArray(type, arry)
{
    if(IsDefined(type) && type == "Quick Menu")
        self.QuickControls = arry;
    else if(IsDefined(type) && type == "Lobby Menu")
        self.LobbyControls = arry;
    else
        self.OpenControls = arry;
}

SetOpenButtons(type, buttonString)
{
    buttonIndex = (self.OpenControlIndex - 1);
    controlsArry = self GetControlsArray(type);

    if(!IsDefined(controlsArry))
        controlsArry = [];

    if(!buttonIndex && buttonString == "None")
        return self iPrintlnBold("^1ERROR: ^7Button 1 Can't Be Set To None");

    if(isInArray(controlsArry, buttonString) && buttonString != "None")
        return self iPrintlnBold("^1ERROR: ^7This Button Is Already Being Used");

    if(buttonIndex && !IsDefined(controlsArry[(buttonIndex - 1)])) //Makes sure the player has selected slots in the correct order
        return self iPrintlnBold("^1ERROR: ^7You Need To Fill Bind Slot " + buttonIndex + " First");

    if(buttonString == "None") //If the player clears a slot, then we want to clear the following slots as well
    {
        saved = [];

        for(a = 0; a < buttonIndex; a++)
            saved[saved.size] = controlsArry[a];

        self SetControlsArray(type, saved);
        self SaveMenuTheme();
        return;
    }

    if(isInArray(controlsArry, "+frag") && controlsArry[buttonIndex] != "+frag" && buttonString == "+smoke" || isInArray(controlsArry, "+smoke") && controlsArry[buttonIndex] != "+smoke" && buttonString == "+frag")
        return self iPrintlnBold("^1ERROR: ^7You Can't Have [Grenade] & [Tactical] Paired Together");

    controlsArry[buttonIndex] = buttonString;

    self SetControlsArray(type, controlsArry);
    self SaveMenuTheme();
}

OpenControlIndex(index)
{
    if(!IsDefined(index) || !IsInt(index) || index < 0)
        return;
    
    self.OpenControlIndex = index;
    self RefreshMenu(self getCurrent(), self getCursor());
}

OpenControlType(type)
{
    if(!IsDefined(type) || IsDefined(self.OpenControlType) && self.OpenControlType == type)
        return;
    
    self.OpenControlType = type;
    self RefreshMenu(self getCurrent(), self getCursor());
}





//option structures
addMenu(title)
{
    self.menuStructure = [];

    if(IsDefined(title))
        self.menuTitle = title;
}

addOpt(name, fnc = ::EmptyFunction, input1, input2, input3, input4)
{
    if(!IsDefined(self.menuStructure))
        self.menuStructure = [];

    option = [];
    option[OPT_NAME] = name;
    option[OPT_FUNC] = fnc;

    if(IsDefined(input1)) option[OPT_IN1] = input1;
    if(IsDefined(input2)) option[OPT_IN2] = input2;
    if(IsDefined(input3)) option[OPT_IN3] = input3;
    if(IsDefined(input4)) option[OPT_IN4] = input4;
    
    self.menuStructure[self.menuStructure.size] = option;
}

addOptBool(boolVar, name, fnc = ::EmptyFunction, input1, input2, input3, input4)
{
    if(!IsDefined(self.menuStructure))
        self.menuStructure = [];
    
    option = [];
    option[OPT_NAME] = name;
    option[OPT_FUNC] = fnc;

    if(IsDefined(input1)) option[OPT_IN1] = input1;
    if(IsDefined(input2)) option[OPT_IN2] = input2;
    if(IsDefined(input3)) option[OPT_IN3] = input3;
    if(IsDefined(input4)) option[OPT_IN4] = input4;

    option[OPT_BOOL] = Is_True(boolVar);
    option[OPT_BOOLOPT] = true;
    
    self.menuStructure[self.menuStructure.size] = option;
}

addOptIncSlider(name, fnc = ::EmptyFunction, min = 0, start = 0, max = 1, increment = 1, input1, input2, input3, input4)
{
    if(!IsDefined(self.menuStructure))
        self.menuStructure = [];
    
    if(!IsDefined(self.menuSlider))
        self.menuSlider = [];
    
    option = [];
    index = self.menuStructure.size;
    menu = self isInQuickMenu() ? self.currentMenuQM : self.currentMenu;

    if(!IsDefined(self.menuSlider[menu]))
        self.menuSlider[menu] = [];
    
    option[OPT_NAME] = name;
    option[OPT_FUNC] = fnc;
    
    if(IsDefined(input1)) option[OPT_IN1] = input1;
    if(IsDefined(input2)) option[OPT_IN2] = input2;
    if(IsDefined(input3)) option[OPT_IN3] = input3;
    if(IsDefined(input4)) option[OPT_IN4] = input4;

    option[OPT_INCSLIDER] = true;
    option[OPT_MIN] = min;
    option[OPT_MAX] = (max < min) ? min : max;

    option[OPT_START] = (start > max || start < min) ? (start > max) ? max : min : start;
    option[OPT_INCREMENT] = increment;
    
    if(!IsDefined(self.menuSlider[menu][index]))
    {
        self.menuSlider[menu][index] = option[OPT_START];
    }
    else
    {
        if(self.menuSlider[menu][index] > max || self.menuSlider[menu][index] < min)
            self.menuSlider[menu][index] = self.menuSlider[menu][index] < min ? min : max;
    }
    
    self.menuStructure[self.menuStructure.size] = option;
}

//live = apply the value the moment the slider moves, instead of waiting for Select. Opt-in on
//purpose: most sliders must NOT fire while scrolling through them (Change Map would load a map on
//every tick). Use it where the slider is a setting the player expects to just take effect.
addOptSlider(name, fnc = ::EmptyFunction, values, input1, input2, input3, input4, live)
{
    if(!IsDefined(self.menuStructure))
        self.menuStructure = [];
    
    if(!IsDefined(self.menuSlider))
        self.menuSlider = [];
    
    index = self.menuStructure.size;
    menu = self isInQuickMenu() ? self.currentMenuQM : self.currentMenu;

    if(!IsDefined(self.menuSlider[menu]))
        self.menuSlider[menu] = [];

    option = [];
    option[OPT_NAME] = name;
    option[OPT_FUNC] = fnc;
    
    if(IsDefined(input1)) option[OPT_IN1] = input1;
    if(IsDefined(input2)) option[OPT_IN2] = input2;
    if(IsDefined(input3)) option[OPT_IN3] = input3;
    if(IsDefined(input4)) option[OPT_IN4] = input4;

    if(!IsArray(values))
        values = Array("Invalid array values passed");

    option[OPT_SLIDER] = true;
    option[OPT_SLIDERVALUES] = values;

    if(Is_True(live))
        option[OPT_LIVESLIDER] = true;

    if(!IsDefined(self.menuSlider[menu][index]))
        self.menuSlider[menu][index] = 0;
    
    self.menuStructure[self.menuStructure.size] = option;
}

GetOption(index, data)
{
    if(!IsDefined(self.menuStructure) || !IsDefined(self.menuStructure[index]))
        return;
    
    value = self.menuStructure[index][data];

    if(!IsDefined(value))
        return;

    return value;
}

EmptyFunction(){}
