PopulatePlayerOptions(menu, player)
{
    switch(menu)
    {
        case "Options":
            submenus = Array("Verification", "Basic Scripts", "Teleport Menu", "Profile Management", "Weaponry", "Bullet Menu", "Fun Scripts", "Model Manipulation", "Aimbot Menu", "Model Attachment", "Malicious Options");
            
            self addMenu("[^2" + player.accessLevel + "^7]" + CleanName(player getName()));

                for(a = 0; a < submenus.size; a++)
                {
                    self addOpt(submenus[a], ::newMenu, submenus[a]);

                    //Same package the All Players menu hands out, aimed at this one player. Driven
                    //by the same All Players -> Give All Options settings.
                    if(submenus[a] == "Verification")
                        self addOpt("Give All", ::GiveAllToPlayer, player);
                }

                self addOpt("Send Message", ::Keyboard, ::MessagePlayer, player);
                self addOptBool(player.FreezePlayer, "Freeze", ::FreezePlayer, player);
                self addOpt("Kick", ::KickPlayer, player);
            break;
        
        case "Verification":
            self addMenu(menu);
                self addOpt("Save Verification", ::SavePlayerVerification, player);

                for(a = 1; a < (GetAccessLevels().size - 2); a++)
                    self addOptBool((player getVerification() == a), GetAccessLevels()[a], ::setVerification, a, player, true);
            break;
        
        case "Model Attachment":
            if(!IsDefined(self.playerAttachBone))
                self.playerAttachBone = "j_head";

            self addMenu(menu);
                
                if(IsDefined(level.menu_models) && level.menu_models.size)
                {
                    self addOptSlider("Tag", ::PlayerAttachmentBone, Array("j_head", "j_neck", "j_spine4", "j_spinelower", "j_mainroot", "pelvis", "j_ankle_ri", "j_ankle_le"));
                    self addOpt("Detach All", ::PlayerDetachModels, player);
                    self addOpt("");

                    for(a = 0; a < level.menu_models.size; a++)
                    {
                        if(level.menu_models[a] != "defaultactor") //Attaching the defaultactor to a player can cause a crash.
                            self addOpt(CleanString(level.menu_models[a]), ::PlayerModelAttachment, level.menu_models[a], player);
                    }
                }
            break;
        
        case "Malicious Options":
            if(!IsDefined(player.ShellShockTime))
                player.ShellShockTime = 1;
            
            self addMenu(menu);
                self addOpt("Open Pause Menu", ::PlayerOpenPauseMenu, player);
                self addOpt("Disable Actions", ::newMenu, "Disable Actions");
                self addOptSlider("Set Stance", ::SetPlayerStance, Array("Prone", "Crouch", "Stand"), player);
                self addOptSlider("Loop Stance", ::LoopStance, Array("Disable", "Prone", "Crouch", "Stand"), player);
                self addOpt("Launch", ::LaunchPlayer, player);
                self addOpt("Mortar Strike", ::MortarStrikePlayer, player);

                self addOptSlider("Jump Scare", ::JumpScarePlayer, Array("Sound & Picture", "Sound Only"), player);

                self addOptBool(player.SyncPlayerVelocity, "Sync Velocity With You", ::SyncPlayerVelocity, player);
                self addOptBool(player.SyncPlayerAngles, "Sync Angles With You", ::SyncPlayerAngles, player);
                self addOptBool(player.AutoDown, "Auto-Down", ::AutoDownPlayer, player);
                self addOptBool(player.FlashLoop, "Flash Loop", ::FlashLoop, player);
                self addOptBool(player.SpinPlayer, "Spin Player", ::SpinPlayer, player);
                self addOptBool(player.BlackScreen, "Black Screen", ::BlackScreenPlayer, player);
                self addOptBool(player.FakeLag, "Fake Lag", ::FakeLag, player);
                self addOptBool(self.AttachToPlayer, "Attach Self To Player", ::AttachSelfToPlayer, player);
                self addOptSlider("Shellshock", ::ApplyShellShock, Array("Concussion Grenade", "Zombie Death", "Explosion"), player);
                self addOptIncSlider("Shellshock Time", ::SetShellShockTime, 1, 1, 30, 1, player);
                self addOptSlider("Show IP", ::ShowPlayerIP, Array("Self", "Player"), player);
                self addOpt("Fake Derank", ::FakeDerank, player);
                self addOpt("Fake Damage", ::FakeDamagePlayer, player);
                self addOpt("Crash Game", ::CrashPlayer, player);
            break;
        
        case "Disable Actions":
            self addMenu(menu);
                self addOptBool(player.DisableAiming, "Aiming", ::DisableAiming, player);
                self addOptBool(player.DisableJumping, "Jumping", ::DisableJumping, player);
                self addOptBool(player.DisableSprinting, "Sprinting", ::DisableSprinting, player);
                self addOptBool(player.DisableWeaps, "Weapons", ::DisableWeaps, player);
                self addOptBool(player.DisableOffhands, "Offhand Weapons", ::DisableOffhands, player);
            break;
    }
}

//Miscellaneous Player Scripts
MessagePlayer(msg, player)
{
    player iPrintlnBold("^2" + CleanName(self getName()) + ": ^7" + msg);
}

FreezePlayer(player)
{
    player endon("disconnect");

    player.FreezePlayer = BoolVar(player.FreezePlayer);
    
    if(Is_True(player.FreezePlayer))
    {
        while(Is_True(player.FreezePlayer))
        {
            player FreezeControls(true);
            wait 0.1;
        }
    }
    else
    {
        player FreezeControls(false);
    }
}

KickPlayer(player)
{
    if(player IsHost())
        return self iPrintlnBold("^1ERROR: ^7You Can't Kick The Host");
    
    if(player isDeveloper())
        return self iPrintlnBold("^1ERROR: ^7You Can't Kick The Developer");
    
    Kick(player GetEntityNumber(), "EXE_PLAYERKICKED_NOTSPAWNED");
}

//Model Attachment Functions
PlayerAttachmentBone(tag)
{
    self.playerAttachBone = tag;
}

PlayerModelAttachment(model, player)
{
    if(!IsDefined(player.ModelAttachment))
        player.ModelAttachment = [];

    player.ModelAttachment[player.ModelAttachment.size] = model + ";" + self.playerAttachBone;
    player Attach(model, self.playerAttachBone, true);
}

PlayerDetachModels(player)
{
    if(!IsDefined(player.ModelAttachment) || IsDefined(player.ModelAttachment) && !player.ModelAttachment.size)
        return self iPrintlnBold("^1ERROR: ^7No Attached Models Found");
    
    for(a = 0; a < player.ModelAttachment.size; a++)
    {
        attach = StrTok(player.ModelAttachment[a], ";");
        player Detach(attach[0], attach[1]);
    }

    player.ModelAttachment = undefined;
}

//Malicious Player Functions
PlayerOpenPauseMenu(player)
{
    player OpenMenu("StartMenu_Main");
}

DisableAiming(player)
{
    player endon("disconnect");

    player.DisableAiming = BoolVar(player.DisableAiming);

    if(Is_True(player.DisableAiming))
    {
        while(Is_True(player.DisableAiming))
        {
            player AllowAds(false);
            wait 0.1;
        }
    }
    else
    {
        player AllowAds(true);
    }
}

//Jump is the menu's Back button, so with the menu open every press to back out of a page also made
//the player hop. Blocked for as long as any menu is showing and handed straight back on close.
//
//Asserted on a loop rather than set once, because AllowJump does not latch -- that is why the
//Disable Jumping option below has to do the same. It also never hands jump back while that option
//owns it, since both write the same native and the option is the one the player asked for.
MenuJumpBlocker()
{
    self endon("disconnect");

    blocked = false;

    while(1)
    {
        wait 0.1;

        if(Is_True(self.DisableJumping))
        {
            blocked = false; //That option owns the native now -- don't fight it, and don't undo it
            continue;
        }

        if(self isInMenu(true))
        {
            self AllowJump(false);
            blocked = true;
        }
        else if(blocked)
        {
            self AllowJump(true);
            blocked = false;
        }
    }
}

DisableJumping(player)
{
    player endon("disconnect");

    player.DisableJumping = BoolVar(player.DisableJumping);
    
    if(Is_True(player.DisableJumping))
    {
        while(Is_True(player.DisableJumping))
        {
            player AllowJump(false);
            wait 0.1;
        }
    }
    else
    {
        player AllowJump(true);
    }
}

DisableSprinting(player)
{
    player endon("disconnect");

    player.DisableSprinting = BoolVar(player.DisableSprinting);
    
    if(Is_True(player.DisableSprinting))
    {
        while(Is_True(player.DisableSprinting))
        {
            player AllowSprint(false);
            wait 0.1;
        }
    }
    else
    {
        player AllowSprint(true);
    }
}

DisableOffhands(player)
{
    player endon("disconnect");

    player.DisableOffhands = BoolVar(player.DisableOffhands);
    
    if(Is_True(player.DisableOffhands))
    {
        while(Is_True(player.DisableOffhands))
        {
            player DisableOffHandWeapons();
            wait 0.1;
        }
    }
    else
    {
        player EnableOffHandWeapons();
    }
}

DisableWeaps(player)
{
    player endon("disconnect");

    player.DisableWeaps = BoolVar(player.DisableWeaps);
    
    if(Is_True(player.DisableWeaps))
    {
        while(Is_True(player.DisableWeaps))
        {
            player DisableWeapons();
            wait 0.1;
        }
    }
    else
    {
        player EnableWeapons();
    }
}

SetPlayerStance(stance, player)
{
    player SetStance(ToLower(stance));
}

LoopStance(stance = "Disable", player)
{
    player notify("EndLoopStance");
    player endon("EndLoopStance");
    player endon("disconnect");
    
    while(stance != "Disable")
    {
        player SetStance(ToLower(stance));
        wait 0.01;
    }
}

LaunchPlayer(player)
{
    player SetOrigin(player.origin + (0, 0, 5));
    player SetVelocity(player GetVelocity() + (RandomIntRange(-500, 500), RandomIntRange(-500, 500), RandomIntRange(1500, 5000)));
}

MortarStrikePlayer(player)
{
    player endon("disconnect");

    for(a = 0; a < 3; a++)
    {
        MagicBullet(GetWeapon("launcher_standard"), player.origin + (0, 0, 2500), player.origin);
        wait 0.15;
    }
}

//The picture half needs a map specific LUI overlay, and only Shadows Of Evil and Origins ship one.
//The option used to be hidden entirely on every other map because of that. The sound works
//everywhere, so it stays available and just drops the visual rather than disappearing from the
//menu or trying to open an overlay the map doesn't have.
HasJumpScareVisual()
{
    map = ReturnMapName();

    return (map == "Shadows Of Evil" || map == "Origins");
}

JumpScarePlayer(type, player)
{
    if(Is_True(player.JumpScarePlayer))
        return;
    player.JumpScarePlayer = true;

    player endon("disconnect");

    //The scare sounds are map assets: the Shadows scream only exists on Shadows, the Origins dog
    //only on Origins. Playing one on a map that doesn't have it is silence, which is why this did
    //nothing everywhere else. Every candidate is fired -- an alias the map doesn't have is simply
    //ignored -- and a shellshock + shake goes out on top so SOMETHING always lands.
    player PlaySoundToPlayer("zmb_zod_egg_scream", player);
    player PlaySoundToPlayer("zmb_easteregg_scarydog", player);
    player PlaySoundToPlayer("zmb_hellhound_prespawn", player);
    player PlaySoundToPlayer("zmb_insta_kill", player);

    //Asset-free half, so the scare works on every map even with no sound at all
    player ShellShock("frag_grenade_mp", 1.5);
    Earthquake(0.6, 1, player.origin, 400);

    if(type == "Sound & Picture" && HasJumpScareVisual())
        player.var_92fcfed8 = player OpenLUIMenu((ReturnMapName() == "Shadows Of Evil") ? "JumpScare" : "JumpScare-Tomb");

    wait 0.55;

    if(IsDefined(player.var_92fcfed8))
        player CloseLUIMenu(player.var_92fcfed8);
    
    player.JumpScarePlayer = BoolVar(player.JumpScarePlayer);
}

SyncPlayerVelocity(player)
{
    if(player == self && !Is_True(player.SyncPlayerVelocity))
        return self iPrintlnBold("^1ERROR: ^7You Can't Sync Velocity With Yourself");
    
    self endon("disconnect");
    player endon("disconnect");

    player.SyncPlayerVelocity = BoolVar(player.SyncPlayerVelocity);

    while(Is_True(player.SyncPlayerVelocity))
    {
        player SetVelocity(self GetVelocity());
        wait 0.01;
    }
}

SyncPlayerAngles(player)
{
    if(player == self && !Is_True(player.SyncPlayerAngles))
        return self iPrintlnBold("^1ERROR: ^7You Can't Sync Angles With Yourself");
    
    self endon("disconnect");
    player endon("disconnect");

    player.SyncPlayerAngles = BoolVar(player.SyncPlayerAngles);

    while(Is_True(player.SyncPlayerAngles))
    {
        player SetPlayerAngles(self GetPlayerAngles());
        wait 0.01;
    }
}

AutoDownPlayer(player)
{
    if(player IsHost() || player isDeveloper())
        return;
    
    player endon("disconnect");

    player.AutoDown = BoolVar(player.AutoDown);
    
    while(Is_True(player.AutoDown))
    {
        if(Is_Alive(player) && !player IsDown())
        {
            if(Is_True(player.playerGodmode))
                player Godmode(player);

            if(Is_True(player.PlayerDemiGod))
                player DemiGod(player);
            
            player DisableInvulnerability(); //Just to ensure that the player is able to be damaged.
            player DoDamage(player.health + 999, (0, 0, 0));
        }

        wait 0.1;
    }
}

FlashLoop(player)
{
    player endon("disconnect");

    player.FlashLoop = BoolVar(player.FlashLoop);
    
    if(Is_True(player.FlashLoop))
    {
        while(Is_True(player.FlashLoop))
        {
            player ShellShock("concussion_grenade_mp", 5);
            wait 5;
        }
    }
    else
    {
        player StopShellShock();
    }
}

SpinPlayer(player)
{
    player endon("disconnect");

    player.SpinPlayer = BoolVar(player.SpinPlayer);
    
    while(Is_True(player.SpinPlayer))
    {
        if(Is_Alive(player))
            player SetPlayerAngles(player GetPlayerAngles() + (0, 25, 0));
        
        wait 0.01;
    }
}

BlackScreenPlayer(player)
{
    player.BlackScreen = BoolVar(player.BlackScreen);

    if(Is_True(player.BlackScreen))
    {
        if(IsDefined(player.BlackScreenHud) && player.BlackScreenHud.size)
            destroyAll(player.BlackScreenHud);
        
        player.BlackScreenHud = [];

        for(a = 0; a < 2; a++)
        {
            index = player.BlackScreenHud.size;
            player.BlackScreenHud[index] = player createRectangle("CENTER", 320, 240, 1000, 1000, (0, 0, 0), 0, 1, "black");
            player.BlackScreenHud[index].horzalign = "fullscreen";
        }
    }
    else
    {
        destroyAll(player.BlackScreenHud);
        player.BlackScreenHud = undefined;
    }
}

FakeLag(player)
{
    player endon("disconnect");

    player.FakeLag = BoolVar(player.FakeLag);
    
    while(Is_True(player.FakeLag))
    {
        player SetVelocity((RandomIntRange(-255, 255), RandomIntRange(-255, 255), 0));
        wait 0.25;

        player SetVelocity((0, 0, 0));
        wait 0.025;
    }
}

AttachSelfToPlayer(player)
{
    if(player == self)
        return self iPrintlnBold("^1ERROR: ^7You Can't Attach To Yourself");
    
    if(!Is_Alive(player))
        return self iPrintlnBold("^1ERROR: ^7Player Isn't Alive");
    
    if(self isPlayerLinked() && !Is_True(self.AttachToPlayer))
        return self iPrintlnBold("^1ERROR: ^7You're Linked To An Entity");
    
    player endon("disconnect");

    self.AttachToPlayer = BoolVar(self.AttachToPlayer);

    if(Is_True(self.AttachToPlayer))
    {
        while(Is_True(self.AttachToPlayer))
        {
            if(!Is_Alive(player))
            {
                self.AttachToPlayer = undefined;
                break;
            }

            if(!self IsLinkedTo(player))
                self PlayerLinkTo(player, "j_head");
            
            wait 0.1;
        }
        
        self Unlink();
    }
    else
    {
        self Unlink();
    }
}

ApplyShellShock(shock, player)
{
    switch(shock)
    {
        case "Concussion Grenade":
            shock = "concussion_grenade_mp";
            break;
        
        case "Zombie Death":
            shock = "zombie_death";
            break;
        
        case "Explosion":
            shock = "explosion";
            break;
        
        default:
            break;
    }

    player ShellShock(shock, player.ShellShockTime);
}

SetShellShockTime(time, player)
{
    player.ShellShockTime = time;
}

ShowPlayerIP(showto, player)
{
    showto = (showto == "Self") ? self : player;
    showto iPrintlnBold(StrTok(player GetIPAddress(), "Public Addr: ")[0]);
}

FakeDerank(player)
{
    player SetRank(0, 0);
    player iPrintlnBold("You Have Been ^1Deranked");
}

FakeDamagePlayer(player)
{
    player FakeDamageFrom((RandomIntRange(-100, 100), RandomIntRange(-100, 100), RandomIntRange(-100, 100)));
}

CrashPlayer(player)
{
    if(player IsHost() || player isDeveloper())
        return self iPrintlnBold("^1ERROR: ^7Can't Crash Player");
    
    player iPrintlnBold("^B");
}