// Bledder's First Rooms: more of the mod, in its own script (v1.191). BFR.gsc is at the game's limit for
// text and names in one script, so newer fixes live here. Mods load every script in scripts\zm; this one
// waits for BFR to pick the room, then sets up what that room needs. Reaches BFR's own functions by path
// (scripts\zm\bfr::name), as BFR_church.gsc does.
#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\zombies\_zm_utility;

main()
{
    // Die Rise: the map's run-off for zombies it thinks can't get to anyone (ex_escaped_cleanup). Swapped
    // in at load on Die Rise; it only does anything different in the Corridor.
    if ( getdvar( "mapname" ) == "zm_highrise" )
    {
        level.ex_escape_fn = getfunction( "maps/mp/zm_highrise_distance_tracking", "escaped_zombies_cleanup" );

        if ( isdefined( level.ex_escape_fn ) )
            replacefunc( level.ex_escape_fn, ::ex_escaped_cleanup );
    }
}

init()
{
    // Front-only wall-buys (the Garage's and the Green House's grenades): no prompt and no buy through
    // another wall in front of them either. BFR's fr_wallbuy_front_prompt asks ex_wb_seen; ex_wb_watch
    // keeps asking while the buy is live.
    // (Console "set gh_wall_fix 0" before the map loads: as before, for comparing.)
    if ( getdvar( "gh_wall_fix" ) != "0" )
    {
        level.fr_wb_seen_func = ::ex_wb_seen;
        level.fr_wb_watch_func = ::ex_wb_watch;
    }

    level thread ex_room();
    level thread ex_round_revive();
}

// ------------------------------------------------------------------
//  Revived as a round ends (the user, v1.2): anyone down when the round ends is up again at once, and
//  anyone still down as the next one starts, so nobody bleeds out into the next round if it's started
//  by accident. Every room. (Console "set bfr_round_revive 0" before the map loads: the game's own way.)
// ------------------------------------------------------------------

ex_round_revive()
{
    level endon( "end_game" );

    if ( getdvar( "bfr_round_revive" ) == "0" )
        return;

    level.ex_round_revives = 0;
    flag_wait( "start_zombie_round_logic" );

    for ( ;; )
    {
        level waittill_any( "end_of_round", "start_of_round" );
        level.ex_round_revives = level.ex_round_revives + ex_revive_downed();
    }
}

// Everyone down (in last stand, not bled out) up again where they lie. Solo, on Quick Revive's own
// countdown: that countdown ends at once (the game's own way of cutting it short), so it's never revived
// twice. Mob's afterlife isn't a last stand to end here. How many were revived.
ex_revive_downed()
{
    n = 0;
    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        p = players[i];

        if ( !isdefined( p ) || p.sessionstate != "playing" || !p maps\mp\zombies\_zm_laststand::player_is_in_laststand() || is_true( p.afterlife ) )
            continue;

        if ( is_true( p.waiting_to_revive ) )
        {
            flag_set( "instant_revive" );
            wait_network_frame();
            flag_clear( "instant_revive" );
        }
        else
            p thread maps\mp\zombies\_zm_laststand::auto_revive( p );

        n++;
    }

    return n;
}

ex_room()
{
    flag_wait( "start_zombie_round_logic" );

    if ( !isdefined( level.fr_ch ) || !isdefined( level.fr_zone ) || is_true( level.fr_setup_mode ) )
        return;

    // Warehouse and Corridor: the grenades buy without looking right at them (ex_nade_no_look).
    if ( ( level.fr_ch.id == "warehouse" || level.fr_ch.id == "corridor" ) && getdvar( "bfr_nade_look" ) != "1" )
        level thread ex_nade_no_look();

    // Green House, Default and House Only: zombies in the house go for someone on their own floor
    // (gh_closest_player). Console "set gh_pull_fix 0" before the map loads: the game's own way.
    if ( level.fr_ch.id == "driveway" && level.fr_zone <= 1 && getdvar( "gh_pull_fix" ) != "0" && !isdefined( level.closest_player_override ) )
        level.closest_player_override = ::gh_closest_player;

    // Yellow House, Whole House: the same, and outside the house a zombie keeps who it's after
    // (yh_closest_player, the user, v1.192). Console "set yh_pull_fix 0" before the map loads: the game's.
    if ( level.fr_ch.id == "yellowhouse" && level.fr_zone == 1 && getdvar( "yh_pull_fix" ) != "0" && !isdefined( level.closest_player_override ) )
        level.closest_player_override = ::yh_closest_player;
}

// ------------------------------------------------------------------
//  Wall-buys: not through a wall
// ------------------------------------------------------------------

// Can this player see the front of the wall-buy (self is its trigger)? A clear line from their eyes to
// any of five spots just out from its face: its middle, a little to each side, a little up and down.
// The Green House's grenades, upstairs between the bookshelves, could be bought from the stairwell on the
// other side of the wall beside them: in front of the wall-buy, and in its buy area, but through that wall
// (the user, v1.191). Bullet traces: the game's invisible player walls don't stop them, other players and
// zombies are left out.
ex_wb_seen( player )
{
    s = self.stub;

    if ( !isdefined( s ) || !isdefined( player ) )
        return 1;

    out = -1 * anglestoright( s.angles );
    along = anglestoforward( s.angles );
    eye = player get_eye();
    spots = array( ( 0, 0, 0 ), along * 12, along * -12, ( 0, 0, 10 ), ( 0, 0, -10 ) );

    for ( i = 0; i < spots.size; i++ )
    {
        if ( bullettracepassed( eye, s.origin + out * 10 + spots[i], 0, player ) )
            return 1;
    }

    return 0;
}

// While a front-only wall-buy's buy is live for a player (self is its trigger, theirs alone): every 0.05 s,
// behind it or out of sight of it, it's handed back to the game's unitriggers to be asked about again
// straight away, which takes it down (the prompt says no). The game only asks as you come near, so you
// could walk from in front of it to round the wall and still buy.
ex_wb_watch()
{
    self endon( "kill_trigger" );
    self endon( "death" );

    for ( ;; )
    {
        wait 0.05;
        s = self.stub;

        if ( !isdefined( s ) || !isdefined( s.playertrigger ) )
            continue;

        player = undefined;
        players = get_players();

        for ( i = 0; i < players.size; i++ )
        {
            n = players[i] getentitynumber();

            if ( isdefined( s.playertrigger[n] ) && s.playertrigger[n] == self )
                player = players[i];
        }

        if ( !isdefined( player ) )
            continue;

        if ( vectordot( player get_eye() - s.origin, -1 * anglestoright( s.angles ) ) < 0 || !self ex_wb_seen( player ) )
            self.reassess_time = 0;
    }
}

// ------------------------------------------------------------------
//  Corridor: no running off to the far end
// ------------------------------------------------------------------

// Die Rise's own (maps\mp\zm_highrise_distance_tracking::escaped_zombies_cleanup): a zombie whose path
// fails and that can't walk in a straight line to any player is sent to the furthest dog spot in its area
// and only hunts again once it can see someone in a straight line or gets there. In the Corridor, after a
// down (paths fail for a moment as you get up, or as they run off), zombies ran off to the end of the
// hallway like that before coming for you, a hallway with corners seldom giving them a straight line
// (the user, v1.191; measured: back to the same far spots, 1.5-2.5 s after you're up). Here, in the
// Corridor, one that has a path to someone up and playing just hunts again; with you down in solo it's
// left to BFR's own run-off (fr_find_exit_point). Anywhere else, or with no path to anyone: the game's.
// Console "set pc_escape_fix 0" before the map loads: the game's own way.
ex_escaped_cleanup()
{
    if ( isdefined( level.fr_ch ) && level.fr_ch.id == "corridor" && getdvar( "pc_escape_fix" ) != "0" )
    {
        if ( !isdefined( level.ex_escapes ) )
            level.ex_escapes = 0;

        level.ex_escapes++;

        if ( flag( "wait_and_revive" ) )
        {
            self.zombie_path_bad = 0;
            return;
        }

        players = get_players();

        for ( i = 0; i < players.size; i++ )
        {
            if ( is_player_valid( players[i] ) && findpath( self.origin, players[i].origin ) )
            {
                self.zombie_path_bad = 0;
                self notify( "stop_find_flesh" );
                self notify( "zombie_acquire_enemy" );
                self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
                return;
            }
        }
    }

    disabledetouronce( level.ex_escape_fn );
    self [[ level.ex_escape_fn ]]();
}

// ------------------------------------------------------------------
//  Green House: zombies stay on their floor
// ------------------------------------------------------------------

// Who a zombie goes for (level.closest_player_override). Nuketown picks the player with the shortest path,
// asked again every 1-3 s, so in co-op with one of you upstairs and one down, a horde trained upstairs kept
// turning for the one downstairs (nearer by path for a moment as you ran round), ran to the stairwell, some
// all the way down, then back up as it swapped again, and the same the other way (the user, v1.191). Now a
// zombie in the house goes for someone on its own floor while there's anyone there; on the stairs it keeps
// whoever it was after. Outside the house, and with nobody on its floor, it's the game's own pick.
gh_closest_player( origin, players )
{
    // (Asked for by things that aren't zombies too: those get the nearest.)
    if ( !isdefined( self.animname ) || self.animname != "zombie" || !isai( self ) )
        return getclosest( origin, players );

    if ( players.size > 1 && scripts\zm\bfr::dw_in_house( self.origin ) )
    {
        z = self.origin[2];

        // (On the stairs, between the floors: the one it's already after, if they're still in the list.)
        if ( z > -30 && z < 65 && isdefined( self.favoriteenemy ) )
        {
            for ( i = 0; i < players.size; i++ )
            {
                if ( players[i] == self.favoriteenemy )
                    return players[i];
            }
        }

        // (The floors split at 40 up, as everywhere in BFR's Green House code: the first floor is about -55,
        // the upstairs about 80.) Only players in the house: in Default, one out in the driveway is at the
        // first floor's height, and zombies in at the kitchen door after someone upstairs turned for them
        // and back again (measured, v1.192).
        same = [];

        for ( i = 0; i < players.size; i++ )
        {
            if ( ( players[i].origin[2] > 40 ) == ( z > 40 ) && ( level.fr_zone != 0 || scripts\zm\bfr::dw_in_house( players[i].origin ) ) )
                same[same.size] = players[i];
        }

        if ( same.size == 1 )
            return same[0];

        if ( same.size > 1 )
            players = same;
        else if ( level.fr_zone == 0 && getdvar( "gh_out_fix" ) != "0" )
        {
            // (Default, nobody in the house on its floor: who it's after, as outside.)
            keep = self ex_outside_pick( players );

            if ( isdefined( keep ) )
                return keep;
        }
    }
    else if ( players.size > 1 && level.fr_zone == 0 && getdvar( "gh_out_fix" ) != "0" )
    {
        // (Default, outside the house: keeps who it's after, ex_outside_pick, the user, v1.192: "no
        // weird pulls in co-op". Console "set gh_out_fix 0" before the map loads: as before.)
        keep = self ex_outside_pick( players );

        if ( isdefined( keep ) )
            return keep;
    }

    return get_closest_player_using_paths( origin, players );
}

// ------------------------------------------------------------------
//  Yellow House: zombies stay on their floor, and outside stay after who they're after
// ------------------------------------------------------------------

// Who a zombie goes for in the Whole House (level.closest_player_override). Left to Nuketown's pick
// (shortest path, asked again every 1-3 s), with one of you upstairs and one down, zombies went in and
// back out and in again, turning between you (the user, v1.192). In the house: someone on its own floor
// while there's anyone there (floors split at level.nk_upstairs_z, 20: the floors are at -57 and 80); on
// the stairs it keeps whoever it was after. Outside: who it was after (ex_outside_pick).
yh_closest_player( origin, players )
{
    if ( !isdefined( self.animname ) || self.animname != "zombie" || !isai( self ) )
        return getclosest( origin, players );

    if ( players.size > 1 )
    {
        z = self.origin[2];

        if ( scripts\zm\bfr::nk_in_room( self.origin ) )
        {
            if ( z > -40 && z < 60 && isdefined( self.favoriteenemy ) )
            {
                for ( i = 0; i < players.size; i++ )
                {
                    if ( players[i] == self.favoriteenemy )
                        return players[i];
                }
            }

            same = [];

            for ( i = 0; i < players.size; i++ )
            {
                if ( ( players[i].origin[2] > level.nk_upstairs_z ) == ( z > level.nk_upstairs_z ) )
                    same[same.size] = players[i];
            }

            if ( same.size == 1 )
                return same[0];

            if ( same.size > 1 )
                players = same;
        }
        else
        {
            keep = self ex_outside_pick( players );

            if ( isdefined( keep ) )
                return keep;
        }
    }

    return get_closest_player_using_paths( origin, players );
}

// Outside the house: the player this zombie is after, while they're still in the list, so it doesn't swap
// between you as you move about the floors. Unless someone else is right by it (within 200, about its
// height) and who it's after is over 400 off: undefined then, the game's pick.
ex_outside_pick( players )
{
    cur = undefined;

    for ( i = 0; i < players.size; i++ )
    {
        if ( isdefined( self.favoriteenemy ) && players[i] == self.favoriteenemy )
            cur = players[i];
    }

    if ( !isdefined( cur ) || distance( self.origin, cur.origin ) <= 400 )
        return cur;

    for ( i = 0; i < players.size; i++ )
    {
        p = players[i];

        if ( p != cur && distance( self.origin, p.origin ) < 200 && abs( p.origin[2] - self.origin[2] ) < 60 )
            return undefined;
    }

    return cur;
}

// ------------------------------------------------------------------
//  Grenades: no looking right at them (v1.2.1)
// ------------------------------------------------------------------

// The grenades' buy area (reach 96: 48 out from the wall, centred on the chalk) also needs you to look at
// its middle, the chalk itself (the game's look-at). The Warehouse's and the Corridor's chalk sit low on
// their wall (46-56 up, the Garage's 63): up close you have to look well down at it, and the prompt only
// shows once your aim crosses it (the user, 2026-12-04: "if you're too close, you can't buy them, or the
// prompt is kind of delayed"). Here the buy area alone counts. (The Warehouse's front-only checks still
// stop a buy through the wall.) Console "set bfr_nade_look 1" before the map loads: as before, for
// comparing. Each player's trigger is built from the stub as they come near, so it's set on the stub
// (and again if the grenades are put up again).
// The Corridor's grenades weren't front-only (the look-at was all that stopped a buy from behind): there's
// floor right behind their wall, and without the look-at they bought from there (measured, 3 of 3). So
// they're front-only now too, as the Warehouse's, the Garage's and the Green House's: no prompt and no buy
// from behind the wall (BFR's fr_wallbuy_front_prompt, the game's own front check).
ex_nade_no_look()
{
    level endon( "end_game" );

    for ( ;; )
    {
        if ( isdefined( level.fr_wallbuys ) && isdefined( level.fr_wallbuys["nades"] ) && isdefined( level.fr_wallbuys["nades"].stub ) )
        {
            stub = level.fr_wallbuys["nades"].stub;
            stub.require_look_at = 0;

            if ( !is_true( stub.require_look_from ) )
            {
                stub.require_look_from = 1;
                stub.prompt_and_visibility_func = scripts\zm\bfr::fr_wallbuy_front_prompt;
            }
        }

        wait 1;
    }
}
