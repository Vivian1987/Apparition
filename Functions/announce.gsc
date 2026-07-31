//Lobby-wide centre-screen announcements. These live here rather than in the old message.gsc because
//they never belonged to the Message Menu -- every Game Mode calls typeWriter to announce a round, a
//wager result or a winner, and deleting message.gsc along with that menu took these with it and left
//nine call sites pointing at nothing.
//
//An unresolved call compiles clean because identifiers are hashed, so this only surfaced as
//"Unresolved external 2B5D30A8 with 1 parameters" at load.

typeWriter(message, duration)
{
    if(!IsDefined(message) || !IsString(message) || message == "")
        return;

    if(!IsDefined(duration))
        duration = 4; //A standard bold print is roughly 3

    lines = IsSubStr(message, "\n") ? StrTok(message, "\n") : Array(message);

    foreach(player in level.players)
    {
        if(IsDefined(player) && IsPlayer(player))
            player thread ShowCenterAnnouncement(lines, duration);
    }
}

ShowCenterAnnouncement(lines, duration)
{
    self endon("disconnect");

    if(!IsDefined(lines) || !lines.size)
        return;

    //Shown one at a time. Several modes fire two announcements back to back, and centring both at
    //once would just stack them on top of each other. Bounded so a stuck flag can't mute the rest.
    for(a = 0; a < 40 && Is_True(self.CenterMessageActive); a++)
        wait 0.25;

    self.CenterMessageActive = true;

    elems = [];
    rowHeight = 26;

    //The whole block is centred, not just the first line
    startY = (240 - Int(((lines.size - 1) * rowHeight) / 2));

    for(a = 0; a < lines.size; a++)
    {
        if(!IsDefined(lines[a]) || lines[a] == "")
            continue;

        elems[elems.size] = self createText("default", 1.6, 9, lines[a], "CENTER", 320, (startY + (a * rowHeight)), 1, (1, 1, 1));
    }

    wait duration;

    for(a = 0; a < elems.size; a++)
    {
        if(IsDefined(elems[a]))
            elems[a] thread hudFade(0, 0.5);
    }

    wait 0.6;

    for(a = 0; a < elems.size; a++)
    {
        if(IsDefined(elems[a]))
            elems[a] DestroyHud();
    }

    self.CenterMessageActive = undefined;
}