createMenuHud()
{
    //EVERY Quick Menu screen uses this layout, not just the root. Submenus used to fall through to
    //the main design, which draws at the MAIN menu's position -- so repositioning the main menu
    //appeared to drag the Quick Menu around. They are fully independent now.
    if(self isInQuickMenu())
    {
        self QuickMenuHud();
        return;
    }

    switch(self.MenuDesign)
    {
        case "Classic":
            self ClassicHud();
            break;
        
        case "Native":
            self NativeHud();
            break;
        
        case "AIO":
            self AIOHud();
            break;
        
        case "Basic":
            self BasicHud();
            break;
        
        default:
            self ApparitionHud();
            break;
    }
}

ApparitionHud()
{
    //Layout, top to bottom: a dark header block, a thin accent rule under it, the option panel, and
    //a matching rule at the bottom. The full height stripe that used to run down the left is gone --
    //it was sized once at the panel's starting height and never resized, so it hung past the menu.
    //
    //The selected row is a soft tint of the theme colour rather than a grey slab, with a solid tab on
    //its left edge, which reads as a highlight instead of a block sitting on top of the text.
    rowH = self MenuRowHeight();
    headerH = 26;

    //A near-black panel so white text reads over any map, and a selected row drawn as a tint of
    //the accent with a bright tab on its left edge. The header is deliberately CLEAR -- dark glass
    //you can see the game through, with a solid accent rule where it meets the panel -- on every
    //menu page, not just the root.
    self.menuUI["background"] = self createRectangle("TOP_LEFT", self.menuX, self.menuY, self.MenuWidth, 300, (9, 10, 13), 3, 0.9, "white");
    self.menuUI["banner"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, (self.menuUI["background"].y - headerH), self.MenuWidth, headerH, (0, 0, 0), 2, 0.45, "white");
    self.menuUI["separator"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, (self.menuUI["background"].y - 2), self.MenuWidth, 2, self.MainTheme, 5, 1, "white");
    self.menuUI["bottomLine"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, (self.menuUI["background"].y + self.menuUI["background"].height), self.MenuWidth, 2, self.MainTheme, 5, 1, "white");
    self.menuUI["scroller"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, self.menuUI["background"].y, self.MenuWidth, rowH, self.MainTheme, 4, 0.3, "white");
    self.menuUI["scrollerAccent"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, self.menuUI["background"].y, 3, rowH, self.MainTheme, 5, 1, "white");

    self.menuUI["title"] = self createText("default", 1.3, 7, "", "LEFT", (self.menuUI["background"].x + 8), (self.menuUI["banner"].y + Int(headerH / 2)), 1, (255, 255, 255));

    if(Is_True(self.OptionCounter))
    {
        self.menuUI["counterSep"] = self createText("default", 1, 7, "/", "CENTER", (self.menuUI["background"].x + (self.menuUI["background"].width - 16)), (self.menuUI["title"].y + 8), 0.7, (255, 255, 255));
        self.menuUI["cursIndex"] = self createText("default", 1, 7, 0, "RIGHT", (self.menuUI["counterSep"].x - 3), self.menuUI["counterSep"].y, 0.7, (255, 255, 255));
        self.menuUI["optCount"] = self createText("default", 1, 7, 0, "LEFT", (self.menuUI["counterSep"].x + 3), self.menuUI["counterSep"].y, 0.7, (255, 255, 255));
    }
}

ClassicHud()
{
    self.menuUI["background"] = self createRectangle("TOP_LEFT", self.menuX, self.menuY, self.MenuWidth, 300, (25, 25, 25), 3, 0.85, "white");
    self.menuUI["banner"] = self createRectangle("TOP_LEFT", (self.menuUI["background"].x - 1), (self.menuUI["background"].y - 13), (self.MenuWidth + 2), (self.menuUI["background"].height + 14), self.MainTheme, 2, 1, "white");
    self.menuUI["scroller"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, self.menuUI["background"].y, self.MenuWidth, 18, self.MainTheme, 4, 1, "white");

    self.menuUI["title"] = self createText("default", 1.2, 7, "", "LEFT", (self.menuUI["background"].x + 4), (self.menuUI["banner"].y + 6), 1, (255, 255, 255));

    if(Is_True(self.OptionCounter))
    {
        self.menuUI["counterSep"] = self createText("default", 1, 7, "/", "CENTER", (self.menuUI["background"].x + (self.menuUI["background"].width - 16)), self.menuUI["title"].y, 1, (255, 255, 255));
        self.menuUI["cursIndex"] = self createText("default", 1, 7, 0, "RIGHT", (self.menuUI["counterSep"].x - 3), self.menuUI["counterSep"].y, 1, (255, 255, 255));
        self.menuUI["optCount"] = self createText("default", 1, 7, 0, "LEFT", (self.menuUI["counterSep"].x + 3), self.menuUI["counterSep"].y, 1, (255, 255, 255));
    }
}

NativeHud()
{
    self.menuUI["background"] = self createRectangle("TOP_LEFT", self.menuX, self.menuY, self.MenuWidth, 300, (25, 25, 25), 3, 0.45, "white");
    self.menuUI["separator"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, (self.menuUI["background"].y - 17), self.MenuWidth, 17, (0, 0, 0), 5, 1, "white");
    self.menuUI["banner"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, (self.menuUI["separator"].y - 38), self.MenuWidth, 38, self.MainTheme, 2, 0.9, "white");
    self.menuUI["scroller"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, self.menuUI["background"].y, self.MenuWidth, 18, self.MainTheme, 4, 0.7, "white");

    self.menuUI["title"] = self createText("default", 1, 7, "", "LEFT", (self.menuUI["background"].x + 4), ((self.menuUI["separator"].y + (self.menuUI["separator"].height / 2)) - 1), 0.7, (255, 255, 255));
    self.menuUI["menuName"] = self createText("default", 1.6, 7, GetMenuName(), "CENTER", (self.menuUI["background"].x + (self.menuUI["background"].width / 2)), (self.menuUI["banner"].y + (self.menuUI["banner"].height / 2)), 1, (255, 255, 255));

    if(Is_True(self.OptionCounter))
    {
        self.menuUI["counterSep"] = self createText("default", 1, 7, "/", "CENTER", (self.menuUI["background"].x + (self.menuUI["background"].width - 16)), self.menuUI["title"].y, 0.7, (255, 255, 255));
        self.menuUI["cursIndex"] = self createText("default", 1, 7, 0, "RIGHT", (self.menuUI["counterSep"].x - 3), self.menuUI["counterSep"].y, 0.7, (255, 255, 255));
        self.menuUI["optCount"] = self createText("default", 1, 7, 0, "LEFT", (self.menuUI["counterSep"].x + 3), self.menuUI["counterSep"].y, 0.7, (255, 255, 255));
    }
}

AIOHud()
{
    self.menuUI["background"] = self createRectangle("TOP_LEFT", self.menuX, self.menuY, self.MenuWidth, 300, (0, 0, 0), 3, 0.45, "white");
    self.menuUI["separator"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, (self.menuUI["background"].y - 25), self.MenuWidth, 25, self.MainTheme, 5, 1, "white");
    self.menuUI["bottomLine"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, (self.menuUI["background"].y + self.menuUI["background"].height), self.MenuWidth, 25, self.MainTheme, 5, 1, "white");
    self.menuUI["backgroundouter"] = self createRectangle("TOP_LEFT", (self.menuUI["background"].x - 2), (self.menuUI["separator"].y - 2), (self.MenuWidth + 4), (4 + (self.menuUI["background"].height + self.menuUI["separator"].height + self.menuUI["bottomLine"].height)), (0, 0, 0), 1, 0.3, "white");
    self.menuUI["scroller"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, self.menuUI["background"].y, 2, 23, self.MainTheme, 4, 1, "white");

    self.menuUI["title"] = self createText("default", 1.4, 7, "", "LEFT", (self.menuUI["background"].x + 4), (self.menuUI["separator"].y + ((self.menuUI["separator"].height / 2) - 1)), 1, (255, 255, 255));
    self.menuUI["menuName"] = self createText("default", 1.4, 7, "Status: " + self.accessLevel, "LEFT", (self.menuUI["background"].x + 2), (self.menuUI["bottomLine"].y + ((self.menuUI["bottomLine"].height / 2) - 1)), 1, (255, 255, 255));
}

BasicHud()
{
    self.menuUI["background"] = self createRectangle("TOP_LEFT", self.menuX, self.menuY, self.MenuWidth, 300, (0, 0, 0), 3, 0.45, "white");
    self.menuUI["banner"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, self.menuUI["background"].y, self.MenuWidth, 20, (0, 0, 0), 4, 1, "white");
    self.menuUI["scroller"] = self createRectangle("TOP_LEFT", self.menuUI["background"].x, self.menuUI["background"].y, self.MenuWidth, 18, (0, 0, 0), 4, 1, "white");
    self.menuUI["title"] = self createText("default", 1.4, 7, "", "CENTER", (self.menuUI["background"].x + (self.menuUI["background"].width / 2)), (self.menuUI["background"].y + ((self.menuUI["banner"].height / 2) - 1)), 1, self.MainTheme);
}
//Centred Quick Menu. Clear mode: a fully transparent panel that still gives the layout code the
//geometry it expects, with option rows supplying their own backing plates. Solid mode: the same
//panel drawn for real, and no per-row plates.
QuickMenuHud()
{
    width = 200;

    //Its own position, independent of the main menu. Repositionable from inside the Quick Menu.
    x = IsDefined(self.QuickMenuX) ? self.QuickMenuX : (320 - (width / 2));
    y = IsDefined(self.QuickMenuY) ? self.QuickMenuY : 120;

    self.menuUI["background"] = self createRectangle("TOP_LEFT", x, y, width, 300, (9, 10, 13), 3, (Is_True(self.SolidQuickMenu) ? 0.85 : 0), "white");
    self.menuUI["scroller"] = self createRectangle("TOP_LEFT", x, y, width, self MenuRowHeight(), self.MainTheme, 4, 0.35, "white");
    self.menuUI["scrollerAccent"] = self createRectangle("TOP_LEFT", x, y, 3, self MenuRowHeight(), self.MainTheme, 5, 1, "white");

    self.menuUI["titleBack"] = self createRectangle("TOP_LEFT", x, (y - 22), width, 18, (0, 0, 0), 2, 0.3, "white");
    self.menuUI["separator"] = self createRectangle("TOP_LEFT", x, (y - 4), width, 2, self.MainTheme, 5, 1, "white");
    self.menuUI["title"] = self createText("default", 1.25, 7, "", "CENTER", (x + (width / 2)), (y - 13), 1, self.MainTheme);
}

//Option rows always use "default".
//
//BO3 ships default, objective, bigfixed and Normal. "objective" is the clean modern face, but it is a
//large display font meant for objective markers -- in a list it renders several times the row height
//and the entries pile straight on top of each other. It is unusable for rows at any scale, so it is
//kept for the single line title only, where there is room for it.
MenuFont()
{
    return "default";
}

UsesModernFont()
{
    return false;
}

//Font scales NEVER go below 1: the engine can't render sub-1 fontscale on HUD text -- it comes
//out corrupt and enormous, which is exactly what the old Small (0.9) did. So Small is the original
//scale-1 look and the other sizes scale UP from it.
MenuTextScale()
{
    size = IsDefined(self.MenuTextSize) ? self.MenuTextSize : "Large";

    if(size == "Small")
        return 1;

    if(size == "Normal")
        return 1.1;

    return 1.2;
}

//Row pitch follows the text size or the lines sit on top of each other.
//18 is the pitch the menu was originally built around, so Small (scale 1) keeps exactly that.
MenuRowHeight()
{
    size = IsDefined(self.MenuTextSize) ? self.MenuTextSize : "Large";

    if(size == "Small")
        return 18;

    if(size == "Normal")
        return 20;

    return 22;
}
