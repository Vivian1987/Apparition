//Round Wager
//
//At the start of each round every player is staked a wager. Survive the round without going down
//and it pays double; go down and you lose it. Results are announced to the whole lobby, which is
//the point -- it turns an ordinary round into something everyone is watching.
//
//Down is tracked via the laststand notify rather than by polling health, so a player who is
//revived still counts as having gone down that round. That is the honest reading of the bet.

initRoundWager(amount)
{
    if(Is_True(level.initRoundWager) || Is_True(level.GameModeSelected))
        return;
    level.initRoundWager = true;
    level.GameModeSelected = true;

    //A random track to open on. Disabled from Game Modes if it is not wanted.
    PlayRandomGameModeMusic();

    level endon("game_ended");
    level endon("EndGameMode");

    level.WagerAmount = Int(amount);

    if(!IsDefined(level.WagerAmount) || level.WagerAmount < 1)
        level.WagerAmount = 1000;

    foreach(msg in Array("Game Mode: Round Wager\nby Noctura", "Survive The Round Without Going Down\nWin " + level.WagerAmount + " -- Go Down And Lose It"))
        thread typeWriter(msg);

    while(Is_True(level.initRoundWager))
    {
        round = level.round_number;

        //Everyone alive is in for this round
        foreach(player in level.players)
        {
            if(!IsDefined(player) || !IsPlayer(player) || player util::is_bot())
                continue;

            //Someone already in last stand counts as DOWN for this round. Is_Alive is true for a
            //player bleeding out, and player_downed can't fire again while they're on the floor --
            //without this they get paid for "surviving" a round they spent entirely downed.
            player.WagerActive = Is_Alive(player);
            player.WagerLost = player isDown();

            if(Is_True(player.WagerActive) && !Is_True(player.WagerLost))
                player thread WatchWagerDown();
        }

        if(Is_True(level.initRoundWager))
            thread typeWriter("Round " + round + " Wager: ^2" + level.WagerAmount);

        //Wait out the round rather than a fixed timer, so the bet matches the actual round
        while(Is_True(level.initRoundWager) && level.round_number == round)
            wait 1;

        if(!Is_True(level.initRoundWager))
            return;

        level SettleWagers();
    }
}

WatchWagerDown()
{
    self endon("disconnect");
    self endon("WagerRoundOver");
    level endon("EndGameMode");
    level endon("game_ended");

    self waittill("player_downed");

    self.WagerLost = true;
}

SettleWagers()
{
    foreach(player in level.players)
    {
        if(!IsDefined(player) || !IsPlayer(player) || player util::is_bot())
            continue;

        player notify("WagerRoundOver");

        if(!Is_True(player.WagerActive))
            continue;

        name = CleanName(player getName());

        if(Is_True(player.WagerLost))
        {
            //Never push a player negative -- take what they have if the wager exceeds it
            loss = level.WagerAmount;

            if(IsDefined(player.score) && player.score < loss)
                loss = player.score;

            if(loss < 0) //Never announce a negative loss on a player already in the red
                loss = 0;

            if(loss > 0)
                player ModifyScore((loss * -1), player);

            thread typeWriter(name + " went down\n^1-" + loss);
        }
        else
        {
            player ModifyScore(level.WagerAmount, player);
            thread typeWriter(name + " survived\n^2+" + level.WagerAmount);
        }

        player.WagerActive = false;
        player.WagerLost = false;
    }
}
