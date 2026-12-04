// BFR: Mob of the Dead's rooms: the Cell Block (Mob - M14 Side) and C-D Street. Its own script, moved
// out of BFR.gsc (2026-12-04) as that was at the game's limit for text and names in one script. The
// code is as it was there. BFR.gsc's fr_register_challenges still registers the room and reaches
// mb_init, mb_main and cd_init with getfunction; this script calls BFR's shared functions by their
// full path (scripts\zm\bfr::...). No main() or init() here: everything runs from the room's init_func
// / main_func, as before.
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\gametypes_zm\_hud_util;

// ==================================================================
//  CELL BLOCK  (Mob of the Dead)
//    The start of the map's M14 side, the game's own wall-buy, with a wall across the library's
//    doorway that stops players and a barricade there that zombies from the library tear down
//    (mb_library_barricade). (Its old zones, the library and both sides, are kept as level.mb_zone 2
//    and 0, out of the menu.) Everyone starts alive (no ghost intro; the afterlife the intro
//    would have used is still used): with zones off at the game's own spawns, in a zone at its own.
//    No Mystery Box, no Double Points in the start cell, no lightning flashes; one afterlife to start
//    and Brutus on rounds 13, 16, 19... 100 health, power-ups on. Uses the Candy Shop's setup mode.
// ==================================================================

// Load-time: the game's start without the ghost intro, and the start cell without its Double Points.
// (The map's own functions are looked up by name: they only exist on this map.)
mb_main()
{
    level.mb_fn = [];
    names = array( "give_afterlife", "afterlife_powerups", "afterlife_intro_door", "cell_grab_check", "spawn_infinite_powerup_drop" );

    foreach ( name in names )
        level.mb_fn[name] = getfunction( "maps/mp/zm_alcatraz_classic", name );

    level.mb_fn["init_player"] = getfunction( "maps/mp/zombies/_zm_afterlife", "init_player" );

    if ( isdefined( level.mb_fn["give_afterlife"] ) && isdefined( level.mb_fn["init_player"] ) )
        replacefunc( level.mb_fn["give_afterlife"], ::mb_give_afterlife );

    if ( isdefined( level.mb_fn["afterlife_powerups"] ) && isdefined( level.mb_fn["cell_grab_check"] ) && isdefined( level.mb_fn["spawn_infinite_powerup_drop"] ) )
        replacefunc( level.mb_fn["afterlife_powerups"], ::mb_afterlife_powerups );

    if ( isdefined( level.mb_fn["afterlife_intro_door"] ) )
        replacefunc( level.mb_fn["afterlife_intro_door"], ::mb_afterlife_intro_door );

    // The afterlife machines can't be used (the game puts them back at the end of every round).
    level.mb_fn["reset_all_afterlife_unitriggers"] = getfunction( "maps/mp/zombies/_zm_afterlife", "reset_all_afterlife_unitriggers" );

    if ( isdefined( level.mb_fn["reset_all_afterlife_unitriggers"] ) )
        replacefunc( level.mb_fn["reset_all_afterlife_unitriggers"], ::mb_no_afterlife_machines );

    // No out-of-bounds kill except a fall (mb_out_of_bounds).
    level.mb_fn["player_out_of_playable_area"] = getfunction( "maps/mp/zombies/_zm_afterlife", "player_out_of_playable_area" );

    if ( isdefined( level.mb_fn["player_out_of_playable_area"] ) )
        replacefunc( level.mb_fn["player_out_of_playable_area"], ::mb_out_of_bounds );

    // Afterlife-shocked zombies are teleported to a path node somewhere around: only one in the
    // challenge's playable area (mb_in_area). With none, the game sends the zombie again from a
    // spawn (which are the challenge's own).
    level.mb_fn["is_valid_teleport_node"] = getfunction( "maps/mp/zombies/_zm_afterlife", "is_valid_teleport_node" );

    if ( isdefined( level.mb_fn["is_valid_teleport_node"] ) )
        replacefunc( level.mb_fn["is_valid_teleport_node"], ::mb_valid_teleport_node );

    // No lightning flashes (or their thunder): the game turns each player's on from here.
    level.mb_fn["player_lightning_manager"] = getfunction( "maps/mp/zm_alcatraz_utility", "player_lightning_manager" );

    if ( isdefined( level.mb_fn["player_lightning_manager"] ) )
        replacefunc( level.mb_fn["player_lightning_manager"], ::mb_no_lightning );

    // Brutus always gets a spawn spot (mb_brutus_spawn_pos).
    level.mb_fn["brutus_pos_val"] = getfunction( "maps/mp/zombies/_zm_ai_brutus", "get_brutus_spawn_pos_val" );
    level.mb_fn["get_best_brutus_spawn_pos"] = getfunction( "maps/mp/zombies/_zm_ai_brutus", "get_best_brutus_spawn_pos" );

    if ( isdefined( level.mb_fn["get_best_brutus_spawn_pos"] ) && isdefined( level.mb_fn["brutus_pos_val"] ) )
        replacefunc( level.mb_fn["get_best_brutus_spawn_pos"], ::mb_brutus_spawn_pos );
}

// Brutus comes on round 13 and every third round after (13, 16, 19...), on every Mob of the Dead
// challenge, the round the game starts on included if it's one of them (a 3-4 player game starts on
// 15: he first comes on 16).
// The mod sends him itself (mb_brutus_spawn): the game's own tracker waits 10 to 60 seconds into the
// round and gives up on that round if he doesn't make it (he never came on round 12 on the M14 side),
// so it's kept from ever sending him (its round pushed to 256).
// The game's tracker sends him at "between_round_over" once level.next_brutus_round has come (then
// picks a random next one); at the end of every round, before that, it's set to the next round in
// this list.
mb_brutus_rounds()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;  // after the game's tracker picks its own first one, and the start round is in
    level thread mb_brutus_watch();
    level.next_brutus_round = 256;
    next = mb_next_brutus_round( level.round_number );

    // The start round is a Brutus round (the game sends no "between_round_over" before it).
    if ( level.round_number == next )
    {
        level thread mb_brutus_spawn();
        next = mb_next_brutus_round( level.round_number + 1 );
    }

    for ( ;; )
    {
        level.next_brutus_round = 256;
        level waittill( "between_round_over" );  // (the new round's number is in by now)
        level.next_brutus_round = 256;

        if ( level.round_number >= next )
        {
            level thread mb_brutus_spawn();
            next = mb_next_brutus_round( level.round_number + 1 );
        }
    }
}

// The round Brutus last came in (the game's "brutus_spawned", sent once he's up and out of his
// spawn animation).
mb_brutus_watch()
{
    level endon( "end_game" );

    for ( ;; )
    {
        level waittill( "brutus_spawned" );
        level.mb_brutus_round = level.round_number;
    }
}

// A Brutus round: he comes 10 to 25 seconds in, the game's own way (its "spawn_brutus"); his spot is
// mb_brutus_spawn_pos. Not up 12 seconds later (his spawn takes about 6), he's sent again straight
// from here (the game's brutus_spawn_in_zone, in a thread of its own, so a failed spawn can't stop
// the game's Brutus thread), up to four more times. Not if one's already up, or the round is over.
mb_brutus_spawn()
{
    level endon( "end_game" );
    round = level.round_number;
    in_zone = getfunction( "maps/mp/zombies/_zm_ai_brutus", "brutus_spawn_in_zone" );
    wait randomfloatrange( 10, 25 );

    for ( attempt = 0; attempt < 5; attempt++ )
    {
        if ( level.round_number != round || ( isdefined( level.mb_brutus_round ) && level.mb_brutus_round == round ) )
            return;

        if ( isdefined( level.brutus_count ) && level.brutus_count > 0 )
            return;

        if ( attempt == 0 || !isdefined( in_zone ) )
            level notify( "spawn_brutus", 1 );
        else
            level thread mb_brutus_spawn_direct( in_zone );

        if ( attempt == 0 )
            level thread maps\mp\zombies\_zm_audio::change_zombie_music( "brutus_round_start" );

        wait 12;
    }
}

mb_brutus_spawn_direct( in_zone )
{
    [[ in_zone ]]( undefined, 0 );
}

// In place of the game's get_best_brutus_spawn_pos() (self is the new Brutus): the game only spawns him
// at a Brutus spot in a zone a player is standing in, and deletes him without a word if there's none.
// Here: the game's own pick (its score for each spot), one in the challenge's playable area first;
// with none, the Brutus spot nearest a player (any zone, in the area first); with no Brutus spot at
// all, the zombie spawn nearest a player.
mb_brutus_spawn_pos( zone_name )
{
    best = undefined;
    best_val = 0;
    best_in = undefined;
    best_in_val = 0;
    spots = level.zombie_brutus_locations;

    if ( isdefined( spots ) && isdefined( level.mb_fn["brutus_pos_val"] ) )
    {
        for ( i = 0; i < spots.size; i++ )
        {
            if ( isdefined( zone_name ) && spots[i].zone_name != zone_name )
                continue;

            val = self [[ level.mb_fn["brutus_pos_val"] ]]( spots[i] );

            if ( val <= 0 )
                continue;

            if ( val > best_val )
            {
                best_val = val;
                best = spots[i];
            }

            if ( val > best_in_val && mb_in_area( spots[i].origin ) )
            {
                best_in_val = val;
                best_in = spots[i];
            }
        }
    }

    if ( isdefined( best_in ) )
        return best_in;

    if ( isdefined( best ) )
        return best;

    all = [];
    keys = getarraykeys( level.zones );

    for ( z = 0; z < keys.size; z++ )
    {
        zone = level.zones[keys[z]];

        if ( isdefined( zone.brutus_locations ) )
        {
            for ( i = 0; i < zone.brutus_locations.size; i++ )
                all[all.size] = zone.brutus_locations[i];
        }
    }

    spot = mb_spot_nearest_player( all );

    if ( !isdefined( spot ) && isdefined( level.zombie_spawn_locations ) )
        spot = mb_spot_nearest_player( level.zombie_spawn_locations );

    return spot;
}

// The spot nearest a player (a valid one if any): one in the playable area before one out of it, an
// enabled one before one that isn't.
mb_spot_nearest_player( spots )
{
    players = [];
    all_players = getplayers();

    for ( i = 0; i < all_players.size; i++ )
    {
        if ( is_player_valid( all_players[i] ) )
            players[players.size] = all_players[i];
    }

    if ( players.size == 0 )
        players = all_players;

    best = undefined;
    best_score = undefined;

    for ( i = 0; i < spots.size; i++ )
    {
        if ( !isdefined( spots[i] ) || !isdefined( spots[i].origin ) )
            continue;

        d = undefined;

        for ( p = 0; p < players.size; p++ )
        {
            pd = distance( spots[i].origin, players[p].origin );

            if ( !isdefined( d ) || pd < d )
                d = pd;
        }

        if ( !isdefined( d ) )
            continue;

        score = d;

        if ( !mb_in_area( spots[i].origin ) )
            score = score + 1000000;

        if ( !is_true( spots[i].is_enabled ) )
            score = score + 10000000;

        if ( !isdefined( best_score ) || score < best_score )
        {
            best_score = score;
            best = spots[i];
        }
    }

    return best;
}

// The first Brutus round on or after this one: 13, 16, 19... (beta 1.0, the user: 13 and every 3
// rounds after; 3-4 players start on 15, so 16 is their first).
mb_next_brutus_round( from )
{
    if ( from <= 13 )
        return 13;

    return from + ( 3 - ( ( from - 13 ) % 3 ) ) % 3;
}

// Solo: an afterlife back at the end of each round, up to three (as the game's own solo). The game only
// does it in what it calls a solo game, which a one-player private match on Plutonium isn't (it gives
// one back up to one); this tops it up to one more than before the round ended, after the game's own.
// Co-op: never more than one. (The game counts a match a friend joined after it started as solo, and
// then gives everyone up to three.)
mb_solo_afterlives()
{
    level endon( "end_game" );
    add_fx = getfunction( "maps/mp/zombies/_zm_afterlife", "afterlife_add_fx" );
    flag_wait( "start_zombie_round_logic" );
    level thread mb_coop_one_afterlife();

    for ( ;; )
    {
        level waittill( "end_of_round" );
        players = getplayers();

        if ( players.size != 1 || !isdefined( players[0].lives ) )
            continue;

        p = players[0];
        before = p.lives;
        wait 2.5;  // (the game's own adds at 2)

        if ( !isdefined( p ) || !isdefined( p.lives ) || before >= 3 )
            continue;

        if ( p.lives < before + 1 )
        {
            p.lives = before + 1;

            if ( isdefined( add_fx ) )
                p thread [[ add_fx ]]();

            p playsoundtoplayer( "zmb_afterlife_add", p );
            p setclientfieldtoplayer( "player_lives", p.lives );
        }
    }
}

mb_coop_one_afterlife()
{
    level endon( "end_game" );

    for ( ;; )
    {
        wait 0.25;
        players = getplayers();

        if ( players.size < 2 )
            continue;

        foreach ( p in players )
        {
            if ( isdefined( p.lives ) && p.lives > 1 )
            {
                p.lives = 1;
                p setclientfieldtoplayer( "player_lives", 1 );
            }
        }
    }
}

// In place of the game's player_lightning_manager(): the player's lightning stays off.
mb_no_lightning()
{
    self.b_lightning = 0;
}

// The afterlife machines (hold to go into afterlife): taken out of use. Also in place of the game's
// reset_all_afterlife_unitriggers(), which puts them back at the end of each round.
mb_no_afterlife_machines()
{
    structs = getstructarray( "afterlife_trigger", "targetname" );

    foreach ( s in structs )
    {
        if ( isdefined( s.unitrigger_stub ) )
            maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( s.unitrigger_stub );
    }
}

mb_afterlife_machines_off()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.1;
    mb_no_afterlife_machines();
}

// In place of the game's player_out_of_playable_area() (its say on the out-of-bounds kill): only a
// kill brush (a fall) still kills. Standing anywhere the game doesn't count as an open area doesn't:
// the challenge's walls and locked doors keep everyone in, and a spawn can stand just outside the
// game's own areas, which killed you there on the spot (a game over in solo). The rest is the game's.
mb_out_of_bounds()
{
    if ( !self maps\mp\zombies\_zm::in_kill_brush() )
        return false;

    if ( isdefined( self.afterlife ) && self.afterlife )
        return false;

    if ( isdefined( self.on_a_plane ) && self.on_a_plane )
        return false;

    if ( isdefined( level.gondola_kill_brush_override ) && level.gondola_kill_brush_override && isdefined( level.gondola_docks_landing_killbrush ) )
    {
        if ( self istouching( level.gondola_docks_landing_killbrush ) )
            return false;
    }

    return true;
}

// Afterlife ghosts appear inside the challenge's area: the game's own pick (a spawn spot in the zone
// you went down in, well away from you) can be past a wall or a shut door.
mb_afterlife_spawns()
{
    flag_wait( "initial_blackscreen_passed" );

    if ( !isdefined( level.afterlife_get_spawnpoint ) || isdefined( level.mb_game_afterlife_spawnpoint ) )
        return;

    level.mb_game_afterlife_spawnpoint = level.afterlife_get_spawnpoint;
    level.afterlife_get_spawnpoint = ::mb_afterlife_spawnpoint;
}

// With spawns set for this room or zone: the one furthest from where you went down (so you still
// have a way to go back to your body). Without (the Cell Block with zones off): the game's own pick
// if it's in the playable area, else the furthest of the game's player spawns in the playable area's
// game areas, else where you went down.
mb_afterlife_spawnpoint()
{
    if ( !isdefined( level.pc_spawn_origins ) || level.pc_spawn_origins.size == 0 )
    {
        spot = self [[ level.mb_game_afterlife_spawnpoint ]]();

        if ( isdefined( spot ) && mb_in_area( spot.origin ) )
            return spot;

        spot = self mb_area_player_spawn();

        if ( isdefined( spot ) )
            return spot;

        spot = spawnstruct();
        spot.origin = self.origin + ( 0, 0, 16 );
        spot.angles = self.angles;
        return spot;
    }

    keys = getarraykeys( level.pc_spawn_origins );
    best = keys[0];
    best_d = -1;

    for ( i = 0; i < keys.size; i++ )
    {
        d = distancesquared( level.pc_spawn_origins[keys[i]], self.origin );

        if ( d > best_d )
        {
            best = keys[i];
            best_d = d;
        }
    }

    spot = spawnstruct();
    spot.origin = level.pc_spawn_origins[best] + ( 0, 0, 16 );
    spot.angles = ( 0, level.pc_spawn_yaws[best], 0 );
    return spot;
}

// The game's player spawn spots in the playable area: the furthest from you that nobody stands on.
mb_area_player_spawn()
{
    groups = maps\mp\gametypes_zm\_zm_gametype::get_player_spawns_for_gametype();
    best = undefined;
    best_d = -1;

    for ( g = 0; isdefined( groups ) && g < groups.size; g++ )
    {
        if ( !isdefined( groups[g].script_noteworthy ) || !isinarray( level.mb_area_zones, groups[g].script_noteworthy ) || !isdefined( groups[g].target ) )
            continue;

        structs = getstructarray( groups[g].target, "targetname" );

        for ( i = 0; i < structs.size; i++ )
        {
            if ( positionwouldtelefrag( structs[i].origin ) || !mb_in_area( structs[i].origin ) )
                continue;

            d = distancesquared( structs[i].origin, self.origin );

            if ( d > best_d )
            {
                best = structs[i];
                best_d = d;
            }
        }
    }

    return best;
}

// In the challenge's playable area: in one of its game areas (level.mb_area_zones), and not past a
// wall that cuts part of one off (C-D Street's Zone B), nor right up against it (its gate stands a
// little in front of the line). Without areas set: anywhere.
mb_in_area( pos )
{
    if ( !isdefined( level.mb_area_zones ) )
        return 1;

    if ( cd_past_gate( pos, 64 ) )
        return 0;

    if ( !isdefined( level.mb_area_probe ) )
        level.mb_area_probe = spawn( "script_origin", pos );

    level.mb_area_probe.origin = pos + ( 0, 0, 16 );

    for ( i = 0; i < level.mb_area_zones.size; i++ )
    {
        if ( isdefined( level.zones[level.mb_area_zones[i]] ) && level.mb_area_probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( level.mb_area_zones[i], 1 ) )
            return 1;
    }

    return 0;
}

// Game areas outside the playable area that an afterlife-shocked zombie can also be sent to
// (level.mb_shock_zones: the library on Mob - M14 Side, from where it comes back through the
// doorway's barricade).
mb_in_shock_area( pos )
{
    if ( !isdefined( level.mb_shock_zones ) )
        return 0;

    if ( !isdefined( level.mb_area_probe ) )
        level.mb_area_probe = spawn( "script_origin", pos );

    level.mb_area_probe.origin = pos + ( 0, 0, 16 );

    for ( i = 0; i < level.mb_shock_zones.size; i++ )
    {
        if ( isdefined( level.zones[level.mb_shock_zones[i]] ) && level.mb_area_probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( level.mb_shock_zones[i], 1 ) )
            return 1;
    }

    return 0;
}

// In place of the game's is_valid_teleport_node() (where an afterlife-shocked zombie goes): the
// game's own checks, and in the challenge's playable area (or on C-D Street, the hall behind its
// vault: cd_in_back_hall).
mb_valid_teleport_node()
{
    if ( self.type != "Path" )
        return false;

    if ( isdefined( self.script_noteworthy ) && self.script_noteworthy == "no_teleport" )
        return false;

    if ( isdefined( self.no_teleport ) && self.no_teleport )
        return false;

    if ( !mb_in_area( self.origin ) && !cd_in_back_hall( self.origin ) && !mb_in_shock_area( self.origin ) )
        return false;

    // And a zombie there can walk to you (a wall a zombie can't get past stops its path), once the
    // zombie walls are in and path finding answers here. Worked out once per node.
    if ( !mb_paths_ok() )
        return true;

    if ( !isdefined( self.mb_reach ) )
        self.mb_reach = findpath( self.origin, level.pc_spawn_origins[0] );

    return self.mb_reach;
}

// Path finding can be used for the walk-to-you check: the zombie walls are in, and there's a path
// between two of the challenge's player spawns (checked once).
mb_paths_ok()
{
    if ( isdefined( level.mb_paths_ok ) )
        return level.mb_paths_ok;

    if ( !is_true( level.pc_zombie_walls_done ) || !isdefined( level.pc_spawn_origins ) || !isdefined( level.pc_spawn_origins[0] ) )
        return 0;

    level.mb_paths_ok = 0;
    keys = getarraykeys( level.pc_spawn_origins );

    for ( i = 0; i < keys.size; i++ )
    {
        if ( keys[i] != 0 && findpath( level.pc_spawn_origins[keys[i]], level.pc_spawn_origins[0] ) )
        {
            level.mb_paths_ok = 1;
            break;
        }
    }

    return level.mb_paths_ok;
}

// In place of the game's give_afterlife(): everyone's afterlife is set up as normal, but nobody starts
// as a ghost (they start alive at their spawn). Everyone starts with one afterlife to use, solo and
// co-op (in solo one comes back at the end of each round, up to three: mb_solo_afterlives).
mb_give_afterlife()
{
    onplayerconnect_callback( level.mb_fn["init_player"] );

    // Set once the game's own setup is all done (and everyone's counter is showing), so nothing
    // after it puts the count back.
    flag_wait( "initial_blackscreen_passed" );
    wait 0.5;
    players = getplayers();
    lives = 1;

    foreach ( player in players )
    {
        if ( isdefined( player.afterlife ) && !player.afterlife && isdefined( player.lives ) && player.lives != lives )
        {
            player.lives = lives;
            player setclientfieldtoplayer( "player_lives", lives );
        }
    }
}

// In place of the game's afterlife_powerups(): the same, without the start cell's never-ending Double
// Points (the two cells elsewhere on the map keep theirs).
mb_afterlife_powerups()
{
    level._powerup_grab_check = level.mb_fn["cell_grab_check"];
    s = getstruct( "powerup_cell_1", "targetname" );

    if ( isdefined( s ) )
    {
        if ( is_true( level.is_forever_solo_game ) )
            [[ level.mb_fn["spawn_infinite_powerup_drop"] ]]( s.origin, "double_points" );
        else
            [[ level.mb_fn["spawn_infinite_powerup_drop"] ]]( s.origin, "insta_kill" );
    }

    s = getstruct( "powerup_cell_2", "targetname" );

    if ( isdefined( s ) )
    {
        if ( is_true( level.is_forever_solo_game ) )
            [[ level.mb_fn["spawn_infinite_powerup_drop"] ]]( s.origin, "double_points" );
        else
            [[ level.mb_fn["spawn_infinite_powerup_drop"] ]]( s.origin, "full_ammo" );
    }
}

// In place of the game's afterlife_intro_door(): shocking its box still opens the start cell, but no
// power-up ever comes back in it.
mb_afterlife_intro_door()
{
    m_door = getent( "powerup_door", "targetname" );

    if ( !isdefined( m_door ) )
        return;

    level waittill( "intro_powerup_activate" );
    wait 1;
    array_delete( getentarray( "wires_cell_dblock", "script_noteworthy" ) );
    m_door.opened = 1;
    m_door movex( 34, 2, 1 );
    m_door playsound( "zmb_jail_door" );
}

mb_init()
{
    // ============================ CELL BLOCK SETTINGS ============================
    level.fr_solo_revive    = 0;     // no Quick Revive on this map (solo has its afterlives)
    level.fr_no_boss_rounds = 0;     // Brutus on rounds 13, 16, 19... (mb_brutus_rounds)
    level.fr_no_permaperks  = 1;     // 1 = no permaperks at all during the run

    // The room's side: 1 the M14 side, the only one in the menu (0 both sides and 2 the library, the
    // Olympia side, kept from when they were zones). Everything below asks this, not level.fr_zone.
    level.mb_zone = 1;

    // ---- Paste the lines from setup mode here ----
    // Zones off: the game's own spawns (none set here).
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.tb_barriers      = [];
    level.cs_zombie_walls  = [];
    level.pc_moves         = [];
    level.pc_copies        = [];
    level.cs_removed_walls = [];

    // ---- Zones: picked in the menu (the top of Challenge). Each starts from the lines above. ----
    // The wall across the library's doorway: stops players, zombies come through. Each zone has its
    // own, flush with the doorway's far side from that zone (so nothing to get caught on).
    door_wall_a = array( ( 792, 10642, 1336 ), ( 794, 10606, 1336 ) );  // the library side
    door_wall_b = array( ( 817, 10606, 1336 ), ( 815, 10642, 1336 ) );  // the M14 side
    // Each zone's spawns, as:  zone_a_spawns[0] = array( ( x, y, z ), yaw );  With just one, the other
    // players stand beside it.
    zone_a_spawns = [];  // the M14 side
    zone_a_spawns[0] = array( ( 1989, 10506, 1338 ), 176 );
    zone_b_spawns = [];  // the library
    zone_b_spawns[0] = array( ( 693, 10421, 1339 ), 147 );

    if ( level.mb_zone == 1 )
        mb_use_spawns( zone_a_spawns );

    if ( level.mb_zone == 2 )
        mb_use_spawns( zone_b_spawns );

    if ( level.mb_zone == 1 )
        level.tb_barriers[0] = door_wall_a;

    // The M14 side: a barricade in the library's doorway (as the Garage's), boards on its library side,
    // just past the player wall. Zombies from the library tear them off, then come through.
    // Its middle on the M14 side's face of the doorway (door_wall_b's line), which way is out (to the
    // library), half its width, how high the boards' middle is, and how deep the doorway is (wall to
    // wall).
    if ( level.mb_zone == 1 )
        level.mb_library_bar_spot = array( ( 816, 10624, 1336 ), 180, 18, 1336 + 55, 23 );

    if ( level.mb_zone == 2 )
        level.tb_barriers[0] = door_wall_b;
    // ==============================================================================

    // The Candy Shop's setup mode, with this room's names.
    level.cs_prefix = "mb";
    level.cs_setup_title = "MOB FIRST ROOM SETUP MODE";
    level.cs_info_rows = array( "The M14 and the Olympia are the game's own: nothing to place for them.", "Zones A and B: ADS + Melee at each side of the library's doorway for that zone's wall." );

    // Start points: the game's own M14 (its side) and Olympia (the library), as the zone has them.
    level.fr_room_map_buys = array( "m14_zm", "rottweil72_zm" );

    if ( level.mb_zone == 1 )
        level.fr_room_map_buys = array( "m14_zm" );

    if ( level.mb_zone == 2 )
        level.fr_room_map_buys = array( "rottweil72_zm" );
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;

    // Setup mode saves this session's spots in dvars: pc_spawn_mb, mb_barriers, ... (a zone adds _z1
    // or _z2, so each zone keeps its own).
    sfx = "";

    if ( level.mb_zone > 0 )
        sfx = "_z" + level.mb_zone;

    level.pc_dvar_suffix = "_mb" + sfx;
    level.fr_barrier_dvar = "mb_barriers" + sfx;
    level.cs_zombie_dvar = "mb_zombie_walls" + sfx;

    // Spots set earlier this session (kept across restarts) override the lines above. Zones off keeps
    // the game's own spawns: any set there earlier are cleared.
    for ( i = 0; i < level.pc_spawn_slots; i++ )
    {
        if ( level.mb_zone == 0 )
        {
            setdvar( scripts\zm\bfr::pc_spawn_dvar( i ), "" );
            continue;
        }

        captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::pc_spawn_dvar( i ) );

        if ( isdefined( captured ) )
        {
            level.pc_spawn_origins[i] = captured.origin;
            level.pc_spawn_yaws[i] = captured.yaw;
        }
    }

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.fr_barrier_dvar ) );

    if ( isdefined( captured_walls ) )
        level.tb_barriers = captured_walls;

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.cs_zombie_dvar ) );

    if ( isdefined( captured_walls ) )
        level.cs_zombie_walls = captured_walls;

    captured_copies = scripts\zm\bfr::pc_parse_copies( getdvar( scripts\zm\bfr::pc_dvar( "pc_copies" ) ) );

    if ( isdefined( captured_copies ) )
        level.pc_copies = captured_copies;

    for ( i = 0; i < level.pc_copies.size; i++ )
        precachemodel( level.pc_copies[i][0] );

    captured_moves = scripts\zm\bfr::pc_parse_moves( getdvar( scripts\zm\bfr::pc_dvar( "pc_moves" ) ) );

    if ( isdefined( captured_moves ) )
        level.pc_moves = captured_moves;

    level.fr_spawn_origin = level.pc_spawn_origins[0];
    level.fr_spawn_yaw = level.pc_spawn_yaws[0];
    level.tb_walls_from_floor = 1;
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();

    // The playable area (afterlife ghosts and shocked zombies stay in it): the M14 side is the start's
    // game area, the library its own.
    level.mb_area_zones = array( "zone_start", "zone_library" );
    level.fr_drop_area_func = ::mb_in_area;  // power-ups only from kills in the playable area

    if ( level.mb_zone == 1 )
    {
        level.mb_area_zones = array( "zone_start" );
        level.mb_shock_zones = array( "zone_library" );  // zapped zombies come back in the library too (user, 2026-11-15)
    }

    if ( level.mb_zone == 2 )
        level.mb_area_zones = array( "zone_library" );

    // Setup mode in a zone without its spawn or its library wall (or "set mb_setup 1").
    level.fr_setup_mode = level.mb_zone > 0 && ( !isdefined( level.fr_spawn_origin ) || level.tb_barriers.size == 0 ) || getdvar( "mb_setup" ) == "1";
    level.fr_spawn_func = scripts\zm\bfr::cs_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );

    level thread scripts\zm\bfr::mb_no_box();
    level thread mb_afterlife_machines_off();
    level thread mb_afterlife_spawns();
    level thread mb_brutus_rounds();
    level thread mb_solo_afterlives();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_copies();

    if ( isdefined( level.mb_library_bar_spot ) )
    {
        for ( i = 1; i <= 6; i++ )
            precachemodel( "p6_anim_zm_barricade_board_0" + i );

        level thread mb_library_barricade();
        level thread mb_library_windows_open();
    }

    flag_set( "fr_challenge_ready" );
}

// The M14 side: the library's own windows have no boards, so its zombies come straight through to the
// doorway's barricade (mb_library_barricade), the same every round. Its windows are the ones the
// library's spawns send zombies to (by the spawn's name, else the window within 250 of it, on the
// library's side of the doorway). No one can get there to board them back up.
mb_library_windows_open()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );
    wait 1;

    if ( !isdefined( level.zones["zone_library"] ) || !isdefined( level.exterior_goals ) )
        return;

    spots = level.zones["zone_library"].spawn_locations;

    if ( !isdefined( spots ) )
        return;

    windows = [];

    for ( i = 0; i < spots.size; i++ )
    {
        goal = undefined;

        for ( g = 0; g < level.exterior_goals.size; g++ )
        {
            w = level.exterior_goals[g];

            if ( isdefined( spots[i].script_string ) && isdefined( w.script_string ) && w.script_string == spots[i].script_string )
                goal = w;
        }

        if ( !isdefined( goal ) )
        {
            goal = getclosest( spots[i].origin, level.exterior_goals );

            if ( isdefined( goal ) && distance( goal.origin, spots[i].origin ) > 250 )
                goal = undefined;
        }

        if ( isdefined( goal ) && isdefined( goal.zbarrier ) && goal.origin[0] < 800 && !isinarray( windows, goal ) )
            windows[windows.size] = goal;
    }

    for ( i = 0; i < windows.size; i++ )
    {
        zb = windows[i].zbarrier;
        count = zb getnumzbarrierpieces();

        for ( p = 0; p < count; p++ )
            zb setzbarrierpiecestate( p, "open" );
    }
}

// A zone's spawns in place of the zones-off ones.
mb_use_spawns( spawns )
{
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws = [];

    for ( i = 0; i < spawns.size; i++ )
    {
        level.pc_spawn_origins[i] = spawns[i][0];
        level.pc_spawn_yaws[i] = spawns[i][1];
    }
}

// The M14 side's barricade in the library's doorway (level.mb_library_bar_spot): the Garage's
// barricade (gr_make_barricade: six of the game's boards, torn off by up to three zombies at once,
// rebuilt from inside with Use), up as the map loads. Not in setup mode.
mb_library_barricade()
{
    wait 0.05;

    if ( level.fr_setup_mode )
        return;

    s = level.mb_library_bar_spot;

    // Six boards across the doorway, one over another, each slanted a little (the game's layout has two
    // standing up), and 5 closer to the doorway than the Garage's (into it). Each slot keeps its own
    // height order from the game's layout, so its pull and repair barely bend. Each board 2 nearer or
    // further than the ones above and below it, so where they overlap they don't flicker. As layout
    // (along, left, up; pitch (the slant), yaw, roll).
    opts = spawnstruct();
    opts.off = 1.5 - 5;
    opts.layout = [];
    opts.layout[0] = array( 33.8, 0.0, 51.5, 5.0, 90, 0 );
    opts.layout[1] = array( 31.8, 0.0, 26.0, -6.0, 90, 0 );
    opts.layout[2] = array( 33.8, 0.0, 17.5, 3.5, 90, 0 );
    opts.layout[3] = array( 31.8, 0.0, 43.0, -3.0, 90, 0 );
    opts.layout[4] = array( 33.8, 0.0, 34.5, 7.0, 90, 0 );
    opts.layout[5] = array( 31.8, 0.0, 9.0, -4.5, 90, 0 );
    // (Only the game's lying-down boards: the standing ones' models are made to stand.)
    opts.models = array( "01", "04", "05", "06", "04", "05" );
    level.mb_library_bar = scripts\zm\bfr::gr_make_barricade( s[0], s[1], s[2], s[3], s[0][2], s[4], opts );
    level thread mb_library_bar_watch();
}

// A zombie coming up to the doorway from the library while boards are up: held there to tear them off
// (mb_library_tear), then on through. (Ones already past the boards are left be.)
mb_library_bar_watch()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );
    bar = level.mb_library_bar;
    door = bar.inside + bar.out * bar.thick;  // the middle of the doorway's library side

    for ( ;; )
    {
        wait 0.1;

        if ( scripts\zm\bfr::gr_bar_boards_up( bar ) == 0 )
            continue;

        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || !isalive( z ) || !scripts\zm\bfr::fr_is_normal_zombie( z ) || is_true( z.mb_tearing ) || is_true( z.is_traversing ) || is_true( z.in_the_ground ) )
                continue;

            if ( vectordot( z.origin - bar.inside, bar.out ) > bar.thick && distance2d( z.origin, door ) < 72 && abs( z.origin[2] - door[2] ) < 40 )
                z thread mb_library_tear( bar );
        }
    }
}

// Held where it is (its hunt stopped, so it doesn't walk in past the boards) while it waits for a spot
// and tears the boards off with the others, then it hunts on, in through the doorway (as the Garage's
// front door, gr_front_bar_tear, without the sandbags' vault).
mb_library_tear( bar )
{
    self endon( "death" );
    self.mb_tearing = 1;
    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    self setgoalpos( self.origin );

    old_ignoreall = self.ignoreall;
    self.ignoreall = 1;
    self scripts\zm\bfr::gr_tear_window_boards( bar );
    self.ignoreall = old_ignoreall;
    self.mb_tearing = undefined;
    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
}

// ==================================================================
//  C-D STREET  (Mob of the Dead)
//    The street between cell blocks C and D, next to the library. No zone: the street and the library
//    (its door open, for the Olympia) with the doorway from the library into D-Block shut to players
//    and zombies. Zone A, the M14 side: the street with the library's door shut. Zone B, the Olympia
//    side: no zone's area with the end of the street by the M14 and the hellhound walled off (set in
//    setup mode). With no zone and in Zone B, no zombies come from spawns outside the street (Zone B:
//    its part) and the library (they'd come in on the spawn room's M14 side and run the long way
//    round, past D-Block). The M14 hangs in place of the B23R;
//    a grenades wall-buy goes where it's put in setup mode. The rest is the Cell Block's: start
//    alive with one afterlife, no Mystery Box, Brutus on rounds 13, 16, 19..., no lightning, no
//    afterlife machines.
//    100 health, power-ups on. Uses the Candy Shop's setup mode.
// ==================================================================

cd_init()
{
    // ============================ C-D STREET SETTINGS ============================
    level.fr_solo_revive    = 0;     // no Quick Revive on this map (solo has its afterlives)
    level.fr_no_boss_rounds = 0;     // Brutus on rounds 13, 16, 19... (mb_brutus_rounds)
    level.fr_no_permaperks  = 1;     // 1 = no permaperks at all during the run

    // ---- Paste the lines from setup mode here ----
    // The M14: where the B23R hangs, unless set here.
    level.cd_wall_origin = undefined;
    level.cd_wall_yaw    = 0;
    // Grenades wall-buy (Crouch + Use in setup mode).
    level.cd_nade_origin = ( 862, 9924, 1391 );
    level.cd_nade_yaw    = -9;
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.tb_barriers      = [];
    level.cs_zombie_walls  = [];
    level.pc_moves         = [];
    level.pc_copies        = [];
    level.cs_removed_walls = [];

    // ---- Zones (the top of Challenge): Full (the old Zone C), A and B. ----
    // Each zone's spawns, as:  zone_a_spawns[0] = array( ( x, y, z ), yaw );  With just one, the other
    // players stand beside it.
    zone_a_spawns = [];  // C-D Street
    zone_a_spawns[0] = array( ( 380, 10217, 1337 ), 358 );
    zone_a_spawns[1] = array( ( 1136, 9754, 1441 ), 180 );
    zone_a_spawns[2] = array( ( 887, 10050, 1545 ), 90 );
    zone_a_spawns[3] = array( ( 883, 9991, 1345 ), 88 );
    zone_c_spawns = [];  // no zone, C-D Street and the library: Zone A's, with player 4 in the library
    zone_c_spawns[0] = zone_a_spawns[0];
    zone_c_spawns[1] = zone_a_spawns[1];
    zone_c_spawns[2] = zone_a_spawns[2];
    zone_c_spawns[3] = array( ( 693, 10421, 1339 ), 147 );
    zone_b_spawns = [];  // the library and the middle of the street: no zone's, but none past its wall
    zone_b_spawns[0] = zone_c_spawns[0];
    zone_b_spawns[1] = zone_c_spawns[2];
    zone_b_spawns[2] = zone_c_spawns[3];

    if ( level.fr_zone == 1 && zone_a_spawns.size > 0 )
        mb_use_spawns( zone_a_spawns );

    if ( level.fr_zone == 2 && zone_b_spawns.size > 0 )
        mb_use_spawns( zone_b_spawns );

    if ( level.fr_zone == 0 && zone_c_spawns.size > 0 )
        mb_use_spawns( zone_c_spawns );

    // No zone and Zone B: the doorway from the library into D-Block is shut, to players and zombies (the
    // Cell Block's Zone B wall, flush with the D-Block side). Zone B's wall across the street (by the
    // M14 and the hellhound) goes after it, as level.tb_barriers[1].
    if ( level.fr_zone != 1 )
    {
        level.tb_barriers[0] = array( ( 817, 10606, 1336 ), ( 815, 10642, 1336 ) );
        level.cs_zombie_walls[0] = level.tb_barriers[0];

        // And a door shut in it: a copy of the door by D-Block's M14, in the middle of the doorway.
        level.cd_door_line = level.tb_barriers[0];
    }

    // Zone B: the end of the street by the M14 and the hellhound is walled off, to players and
    // zombies, behind copies of the B23R's buyable gate doors across the whole wall. No zombies spawn
    // past it.
    if ( level.fr_zone == 2 )
    {
        level.tb_barriers[1] = array( ( 822, 9767, 1440 ), ( 954, 9764, 1440 ) );
        level.cs_zombie_walls[1] = level.tb_barriers[1];
        level.cd_gate_line = level.tb_barriers[1];
        level.cd_cut_off_side = ( 815, 9482, 1498 );  // the M14 (where the B23R hangs) is past it
        level.cd_gate_shift = 15;  // the gate copies this far off the wall line, toward you (under the ceiling's gate piece)
    }
    // ==============================================================================

    // The Candy Shop's setup mode, with this room's names.
    level.cs_prefix = "cd";
    level.cs_setup_title = "C-D STREET SETUP MODE";
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;

    // Setup mode saves this session's spots in dvars (each zone keeps its own spawns and walls).
    sfx = "_z" + level.fr_zone;
    level.pc_dvar_suffix = "_cd" + sfx;
    level.fr_barrier_dvar = "cd_barriers" + sfx;
    level.cs_zombie_dvar = "cd_zombie_walls" + sfx;

    // Spots set earlier this session (kept across restarts) override the lines above.
    for ( i = 0; i < level.pc_spawn_slots; i++ )
    {
        captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::pc_spawn_dvar( i ) );

        if ( isdefined( captured ) )
        {
            level.pc_spawn_origins[i] = captured.origin;
            level.pc_spawn_yaws[i] = captured.yaw;
        }
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "cd_wall" );

    if ( isdefined( captured ) )
    {
        level.cd_wall_origin = captured.origin;
        level.cd_wall_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "cd_nades" );

    if ( isdefined( captured ) )
    {
        level.cd_nade_origin = captured.origin;
        level.cd_nade_yaw = captured.yaw;
    }

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.fr_barrier_dvar ) );

    if ( isdefined( captured_walls ) )
        level.tb_barriers = captured_walls;

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.cs_zombie_dvar ) );

    if ( isdefined( captured_walls ) )
        level.cs_zombie_walls = captured_walls;

    captured_copies = scripts\zm\bfr::pc_parse_copies( getdvar( scripts\zm\bfr::pc_dvar( "pc_copies" ) ) );

    if ( isdefined( captured_copies ) )
        level.pc_copies = captured_copies;

    for ( i = 0; i < level.pc_copies.size; i++ )
        precachemodel( level.pc_copies[i][0] );

    captured_moves = scripts\zm\bfr::pc_parse_moves( getdvar( scripts\zm\bfr::pc_dvar( "pc_moves" ) ) );

    if ( isdefined( captured_moves ) )
        level.pc_moves = captured_moves;

    // A spot set for the M14: the core script puts it there (cd_swap_wallbuy otherwise).
    level.fr_wall_origin = level.cd_wall_origin;
    level.fr_wall_yaw = level.cd_wall_yaw;
    level.fr_spawn_origin = level.pc_spawn_origins[0];
    level.fr_spawn_yaw = level.pc_spawn_yaws[0];

    // Grenades: the map's own frag grenades, with Semtex's outline (as in the Diner; there's no frag
    // outline). With them to buy, the default start round goes up with more players (fr_auto_round).
    level.cs_nade_weapon = "frag_grenade_zm";
    level.cs_nade_chalk  = "sticky_grenade_zm";
    level.cs_nade_reach  = 96;
    level.cs_nade_origin = level.cd_nade_origin;
    level.cs_nade_yaw    = level.cd_nade_yaw;
    level.fr_has_grenades = isdefined( level.cs_nade_origin );
    level.cs_info_func = ::cd_info_rows;

    // Start points: the library's Olympia (the game's own) where the library's open (not Zone A), with
    // the M14 and grenades this mod puts up (fr_room_points_setup: one gun and the grenades, 750). Zone
    // B: the M14 is past its wall across the street.
    if ( level.fr_zone != 1 )
        level.fr_room_map_buys = array( "rottweil72_zm" );

    if ( level.fr_zone == 2 )
        level.fr_buys_skip = array( "main" );

    level.tb_walls_from_floor = 1;
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();

    // The playable area (afterlife ghosts and shocked zombies stay in it): the street, and the library
    // but in Zone A (its door shut). Zone B: not past its wall across the street (mb_in_area).
    level.mb_area_zones = array( "zone_cellblock_west", "zone_library" );
    level.fr_drop_area_func = ::mb_in_area;  // power-ups only from kills in the playable area

    if ( level.fr_zone == 1 )
        level.mb_area_zones = array( "zone_cellblock_west" );

    // Afterlife-shocked zombies can also be sent behind the street's vault (the map's zm_mantle_over_40
    // at about ( 1288, 10196 )), into the hall the hop-over's zombies come along: from the vault's far
    // side to where they climb down into it (cd_in_back_hall). More room to send them well away; they
    // vault back in from there.
    level.cd_back_hall = array( ( 1322, 10196, 1362 ), ( 1468, 10116, 1368 ) );

    // Setup mode until player 1's spawn is set in the zone, and in Zone B until its wall across the
    // street is (or "set cd_setup 1").
    level.fr_setup_mode = !isdefined( level.fr_spawn_origin ) || level.fr_zone == 2 && level.tb_barriers.size < 2 || getdvar( "cd_setup" ) == "1";
    level.fr_spawn_func = scripts\zm\bfr::cs_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );
    scripts\zm\bfr::fr_precache_wall_weapon( level.cs_nade_weapon );

    if ( isdefined( level.cd_gate_line ) )
    {
        level.cd_gate_leaves = cd_b23r_door_leaves( ( level.cd_gate_line[0] + level.cd_gate_line[1] ) * 0.5 );

        if ( level.cd_gate_leaves.size > 0 )
        {
            for ( i = 0; i < level.cd_gate_leaves.size; i++ )
                precachemodel( level.cd_gate_leaves[i].model );

            level thread cd_gate_wall();
        }
        else
            level.cd_gate_text = "gate: no buyable door found by the B23R";
    }

    if ( isdefined( level.cd_door_line ) )
    {
        level.cd_door_model = cd_m14_door_model( ( level.cd_door_line[0] + level.cd_door_line[1] ) * 0.5 );

        if ( isdefined( level.cd_door_model ) )
        {
            precachemodel( level.cd_door_model );
            level thread cd_shut_door();
        }
        else
            level.cd_door_text = "door: none found by the M14";
    }

    level thread cd_swap_wallbuy();
    level thread scripts\zm\bfr::cd_spawn_grenades();
    level thread cd_open_zones();
    level thread cd_spawn_filter();
    level thread scripts\zm\bfr::mb_no_box();
    level thread mb_afterlife_machines_off();
    level thread mb_afterlife_spawns();
    level thread mb_brutus_rounds();
    level thread mb_solo_afterlives();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_copies();
    flag_set( "fr_challenge_ready" );
}

// The middle of C-D Street (its game area), to find its B23R.
cd_center()
{
    if ( isdefined( level.zones ) && isdefined( level.zones["zone_cellblock_west"] ) && isdefined( level.zones["zone_cellblock_west"].volumes ) && level.zones["zone_cellblock_west"].volumes.size )
        return level.zones["zone_cellblock_west"].volumes[0].origin;

    if ( isdefined( level.pc_spawn_origins[0] ) )
        return level.pc_spawn_origins[0];

    return ( 0, 0, 0 );
}

// The B23R wall-buy sells an M14 instead, the M14 hanging where the B23R does. (Its chalk stays on the
// wall: the game draws chalk on each player's own screen.)
cd_swap_wallbuy()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );
    flag_wait( "zones_initialized" );
    wait 0.1;  // after the core script has put up an M14 set in the lines above

    while ( !isdefined( level._spawned_wallbuys ) )
        wait 0.05;

    b23r = scripts\zm\bfr::dn_closest_wallbuy( "beretta93r_zm", cd_center() );

    if ( isdefined( b23r ) )
    {
        if ( !isdefined( level.fr_wall_origin ) )
        {
            spot = scripts\zm\bfr::dn_wallbuy_spot( b23r );
            level.fr_wall_origin = scripts\zm\bfr::fr_swap_wallbuy( b23r, spot, level.fr_wall_weapon, "main", level.fr_wall_weapon );
            level.fr_wall_yaw = spot.yaw;
        }

        level.cd_m14_text = "M14: for the B23R at " + scripts\zm\bfr::fr_vec_text( b23r.origin );
    }
    else
        level.cd_m14_text = "M14: no B23R found";

    scripts\zm\bfr::cs_setup_hud_update_all();
}

// C-D Street is a live game area from the start (its doors stay shut). No zone and Zone B: the
// library's door into it is opened, as if bought.
cd_open_zones()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;
    level.cd_doors_opened = 0;

    if ( level.fr_zone != 1 )
    {
        doors = getentarray( "zombie_door", "targetname" );

        for ( i = 0; i < doors.size; i++ )
        {
            trig = doors[i];

            if ( !isdefined( trig.script_flag ) || !issubstr( trig.script_flag, "activate_cellblock_west" ) || is_true( trig._door_open ) )
                continue;

            trig thread maps\mp\zombies\_zm_blockers::door_opened( 0 );
            level.cd_doors_opened++;
        }

        flag_set( "activate_cellblock_west" );
    }

    if ( isdefined( level.zones["zone_cellblock_west"] ) )
        maps\mp\zombies\_zm_zonemgr::enable_zone( "zone_cellblock_west" );

    scripts\zm\bfr::cs_setup_hud_update_all();
}

// No zombies from D-Block (the start); in Zone A none from the library either. No zone and Zone B:
// only spots whose zombies come in inside the street (Zone B: its part) or the library (the library's
// windows, the street's middle window, the hop-over at the end of the street), never in the spawn
// room. With the doorway into D-Block shut, ones that came in on the spawn room's M14 side ran the
// long way round and came in through the middle of the street far too late.
cd_spawn_filter()
{
    flag_wait( "zones_initialized" );

    if ( !isdefined( level.create_spawner_list_func ) )
        return;

    // The playable area's game areas (pc_spot_entry and pc_in_corridor_zone go by these).
    level.pc_zones = array( "zone_cellblock_west", "zone_library" );
    level.cd_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::cd_create_spawner_list;

    if ( level.fr_zone != 1 )
        level thread cd_outside_watch();
}

cd_create_spawner_list( zkeys )
{
    [[ level.cd_game_spawner_list ]]( zkeys );

    if ( !isdefined( level.zombie_spawn_locations ) )
        return;

    kept = [];

    for ( i = 0; i < level.zombie_spawn_locations.size; i++ )
    {
        spot = level.zombie_spawn_locations[i];
        zone = spot.zone_name;

        if ( isdefined( zone ) && ( zone == "zone_start" || level.fr_zone == 1 && zone == "zone_library" ) )
            continue;

        if ( cd_past_gate( spot.origin ) || !cd_spot_comes_in( spot ) )
            continue;

        kept[kept.size] = spot;
    }

    // No zone and Zone B: every spawn in C-D Street and the library, wherever you are (the game only
    // uses the ones near you).
    if ( level.fr_zone != 1 )
    {
        zones = level.pc_zones;

        for ( z = 0; z < zones.size; z++ )
        {
            if ( !isdefined( level.zones[zones[z]] ) || !isdefined( level.zones[zones[z]].spawn_locations ) )
                continue;

            spots = level.zones[zones[z]].spawn_locations;

            for ( i = 0; i < spots.size; i++ )
            {
                if ( is_true( spots[i].is_enabled ) && !isinarray( kept, spots[i] ) && !cd_past_gate( spots[i].origin ) && cd_spot_comes_in( spots[i] ) )
                    kept[kept.size] = spots[i];
            }
        }
    }

    if ( kept.size > 0 )
        level.zombie_spawn_locations = kept;
}

// No zone and Zone B: a spot whose zombies come in inside the street or the library (through one of
// their windows, or rising or dropping in there) and not in the spawn room, or one of the street's
// own: its hop-over and its ground spawns (see cd_spot_hops_in). Worked out once per spot. Zone A:
// all of them.
cd_spot_comes_in( spot )
{
    if ( level.fr_zone == 1 )
        return 1;

    if ( !isdefined( spot.cd_in ) )
    {
        entry = scripts\zm\bfr::pc_spot_entry( spot ) + ( 0, 0, 16 );
        spot.cd_in = scripts\zm\bfr::pc_in_corridor_zone( entry ) && !cd_in_spawn_room( entry );

        if ( !spot.cd_in && cd_spot_hops_in( spot ) )
        {
            spot.cd_in = 1;
            spot.cd_hop = 1;
        }
    }

    return spot.cd_in;
}

// In the spawn room (D-Block, the start), shut off from the library.
cd_in_spawn_room( pos )
{
    if ( !isdefined( level.zones["zone_start"] ) )
        return 0;

    if ( !isdefined( level.pc_zone_probe ) )
        level.pc_zone_probe = spawn( "script_origin", pos );

    level.pc_zone_probe.origin = pos;
    return level.pc_zone_probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_start", 1 );
}

// In the hall behind C-D Street's vault (level.cd_back_hall: its line from the vault's far side to the
// climb down into it): past the vault, within 100 of the line, and on its floor.
cd_in_back_hall( pos )
{
    if ( !isdefined( level.cd_back_hall ) )
        return 0;

    a = level.cd_back_hall[0];
    b = level.cd_back_hall[1];

    // (The vault faces the street, toward lower x: its far side is the hall's.)
    if ( pos[0] < a[0] - 8 || abs( pos[2] - ( a[2] + b[2] ) / 2 ) > 48 )
        return 0;

    p = pointonsegmentnearesttopoint( ( a[0], a[1], 0 ), ( b[0], b[1], 0 ), ( pos[0], pos[1], 0 ) );
    return distance2d( p, pos ) <= 100;
}

// One of C-D Street's own spawns (not past Zone B's wall, checked before this) that comes in on the
// street: a ground spawn (the one at ( 1574, 10206, 1344 ) on this map), or the hop-over, which has no
// window of its own (no barrier right by it): its zombies drop and swing down from the open window
// down the hall from the grenades (the one at ( 1490, 10044, 1449 )).
cd_spot_hops_in( spot )
{
    if ( !isdefined( level.zones["zone_cellblock_west"] ) || !isdefined( level.zones["zone_cellblock_west"].spawn_locations ) )
        return 0;

    if ( !isinarray( level.zones["zone_cellblock_west"].spawn_locations, spot ) )
        return 0;

    if ( scripts\zm\bfr::pc_spot_rises( spot ) )
        return 1;

    goal = scripts\zm\bfr::pc_spot_goal( spot );
    return !isdefined( goal ) || distance2d( goal.origin, spot.origin ) >= 200;
}

// A zombie that still turns up outside the street and the library (from a spot that slipped through):
// taken out and sent again from somewhere else (it doesn't count as a kill), and its spot isn't used
// again. Only once it's out in the open, away from every player, and still outside a few seconds on.
cd_outside_watch()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    for ( ;; )
    {
        wait 1;

        if ( level.fr_setup_mode )
            continue;

        zombies = getaiarray( level.zombie_team );
        players = get_players();

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || !isalive( z ) || !scripts\zm\bfr::fr_is_normal_zombie( z ) || !is_true( z.completed_emerging_into_playable_area ) )
                continue;

            // (One from the street's own spawns: the hop-over's is outside until it climbs in.)
            if ( isdefined( z.spawn_point ) && is_true( z.spawn_point.cd_hop ) )
                continue;

            near = 0;

            for ( p = 0; p < players.size; p++ )
            {
                if ( distance( z.origin, players[p].origin ) < 300 )
                    near = 1;
            }

            // (Nor one in the hall behind the vault: shocked there, or coming along it to vault in.)
            if ( near || scripts\zm\bfr::pc_in_corridor_zone( z.origin + ( 0, 0, 16 ) ) || cd_in_back_hall( z.origin ) )
            {
                z.cd_out = undefined;
                continue;
            }

            if ( !isdefined( z.cd_out ) )
                z.cd_out = 0;

            z.cd_out++;

            if ( z.cd_out < 3 )
                continue;

            if ( isdefined( z.spawn_point ) )
                z.spawn_point.cd_in = 0;

            level.zombie_total++;
            z.no_powerups = 1;
            z maps\mp\zombies\_zm_spawner::reset_attack_spot();
            z notify( "zombie_delete" );
            z dodamage( z.health + 666, z.origin, z );
        }
    }
}

// Setup mode's two lines for C-D Street: the M14 and the library door, and the grenades.
cd_info_rows()
{
    rows = [];
    m14 = "M14: looking for the B23R...";

    if ( isdefined( level.cd_m14_text ) )
        m14 = level.cd_m14_text;

    door = "library door: shut (M14 Side)";

    if ( level.fr_zone != 1 )
    {
        if ( !isdefined( level.cd_doors_opened ) )
            door = "library door: opening...";
        else if ( level.cd_doors_opened > 0 )
            door = "library door: opened";
        else
            door = "library door: NOT FOUND";
    }

    rows[0] = m14 + "     " + door;

    if ( isdefined( level.cs_nade_origin ) )
        rows[1] = "level.cd_nade_origin = " + scripts\zm\bfr::fr_vec_text( level.cs_nade_origin ) + ";  level.cd_nade_yaw = " + int( level.cs_nade_yaw ) + ";";
    else
        rows[1] = "grenades: not set (Crouch + Use)";

    if ( isdefined( level.cd_door_text ) )
        rows[1] = rows[1] + "     " + level.cd_door_text;

    if ( isdefined( level.cd_gate_text ) )
        rows[0] = rows[0] + "     " + level.cd_gate_text;

    return rows;
}

// The door by D-Block's M14 wall-buy (the game's M14 nearest the doorway): the door model nearest it.
cd_m14_door_model( near )
{
    m14 = undefined;
    best_d = 0;
    structs = getstructarray( "weapon_upgrade", "targetname" );

    for ( i = 0; i < structs.size; i++ )
    {
        s = structs[i];

        if ( !isdefined( s.zombie_weapon_upgrade ) || s.zombie_weapon_upgrade != "m14_zm" )
            continue;

        d = distance( s.origin, near );

        if ( !isdefined( m14 ) || d < best_d )
        {
            m14 = s;
            best_d = d;
        }
    }

    if ( !isdefined( m14 ) )
        return undefined;

    ents = getentarray( "script_model", "classname" );
    best = undefined;
    best_d = 400;

    for ( i = 0; i < ents.size; i++ )
    {
        e = ents[i];

        if ( !isdefined( e ) || !isdefined( e.model ) || e.model == "" )
            continue;

        name = tolower( e.model );

        if ( !issubstr( name, "door" ) || issubstr( name, "collision" ) )
            continue;

        d = distance( e.origin, m14.origin );

        if ( d < best_d )
        {
            best = e;
            best_d = d;
        }
    }

    if ( !isdefined( best ) )
        return undefined;

    level.cd_door_found_at = best.origin;
    return best.model;
}

// The copy, shut in the doorway: its width across the opening, then moved to the middle of the frame.
cd_shut_door()
{
    wait 0.05;
    line = level.cd_door_line;
    mid = ( line[0] + line[1] ) * 0.5;
    dir = line[1] - line[0];
    facing = vectortoangles( ( dir[0], dir[1], 0 ) );
    yaw = facing[1];

    // Its width along the opening: the model's longer side.
    t = spawn( "script_model", mid - ( 0, 0, 10000 ) );
    t.angles = ( 0, 0, 0 );
    t setmodel( level.cd_door_model );
    size = t getmaxs() - t getmins();
    t delete();

    if ( size[1] > size[0] )
        yaw = yaw - 90;

    door = spawn( "script_model", mid );
    door.angles = ( 0, yaw, 0 );
    door setmodel( level.cd_door_model );
    door.pc_no_move = 1;
    scripts\zm\bfr::gr_center_door_in_frame( door, line );
    level.cd_door_text = "door: " + level.cd_door_model + " (from " + scripts\zm\bfr::fr_vec_text( level.cd_door_found_at ) + ") at " + scripts\zm\bfr::fr_vec_text( door.origin );
    scripts\zm\bfr::cs_setup_hud_update_all();
}

// The buyable door by the B23R wall-buy (the one nearest the wall): its door models (the gate's
// leaves), shut as they are before it's bought.
cd_b23r_door_leaves( near )
{
    leaves = [];
    b23r = undefined;
    best_d = 0;
    structs = getstructarray( "weapon_upgrade", "targetname" );

    for ( i = 0; i < structs.size; i++ )
    {
        st = structs[i];

        if ( !isdefined( st.zombie_weapon_upgrade ) || st.zombie_weapon_upgrade != "beretta93r_zm" )
            continue;

        d = distance( st.origin, near );

        if ( !isdefined( b23r ) || d < best_d )
        {
            b23r = st;
            best_d = d;
        }
    }

    if ( !isdefined( b23r ) )
        return leaves;

    level.cd_b23r_spot = b23r.origin;
    names = array( "zombie_door", "zombie_airlock_buy", "zombie_debris" );
    best_d = 600;

    foreach ( name in names )
    {
        trigs = getentarray( name, "targetname" );

        for ( i = 0; i < trigs.size; i++ )
        {
            if ( !isdefined( trigs[i].target ) )
                continue;

            ents = getentarray( trigs[i].target, "targetname" );
            found = [];
            nearest = undefined;

            for ( k = 0; k < ents.size; k++ )
            {
                e = ents[k];

                if ( !isdefined( e ) || !isdefined( e.model ) || e.model == "" || !isdefined( e.classname ) || e.classname != "script_model" )
                    continue;

                if ( issubstr( tolower( e.model ), "collision" ) )
                    continue;

                found[found.size] = e;
                d = distance( e.origin, b23r.origin );

                if ( !isdefined( nearest ) || d < nearest )
                    nearest = d;
            }

            if ( found.size > 0 && nearest < best_d )
            {
                leaves = found;
                best_d = nearest;
            }
        }
    }

    return leaves;
}

// Zone B's wall across the street, covered: the B23R's gate (all its leaves, as they stand shut)
// copied onto the wall, turned to run along it, standing on the floor in the wall's own line. As many
// copies side by side as it takes to cover the wall end to end (overlapping a little if they don't
// divide it).
cd_gate_wall()
{
    wait 0.05;
    line = level.cd_gate_line;
    leaves = level.cd_gate_leaves;
    floor_z = line[0][2];

    if ( line[1][2] < floor_z )
        floor_z = line[1][2];

    a = ( line[0][0], line[0][1], 0 );
    b = ( line[1][0], line[1][1], 0 );
    length = distance( a, b );
    dir = vectornormalize( b - a );
    wall_facing = vectortoangles( dir );

    // Each leaf's own size, and the gate's direction: along the first leaf's longer side.
    lmins = [];
    lmaxs = [];

    for ( i = 0; i < leaves.size; i++ )
    {
        t = spawn( "script_model", leaves[i].origin - ( 0, 0, 10000 ) );
        t.angles = ( 0, 0, 0 );
        t setmodel( leaves[i].model );
        lmins[i] = t getmins();
        lmaxs[i] = t getmaxs();
        t delete();
    }

    gate_yaw = leaves[0].angles[1];

    if ( lmaxs[0][1] - lmins[0][1] > lmaxs[0][0] - lmins[0][0] )
        gate_yaw = gate_yaw + 90;

    u = anglestoforward( ( 0, gate_yaw, 0 ) );
    v = ( 0 - u[1], u[0], 0 );

    // The whole gate's footprint along and across its line, and its bottom.
    umin = undefined;
    umax = undefined;
    vmin = undefined;
    vmax = undefined;
    bottom = undefined;

    for ( i = 0; i < leaves.size; i++ )
    {
        f = anglestoforward( ( 0, leaves[i].angles[1], 0 ) );
        l = anglestoright( ( 0, leaves[i].angles[1], 0 ) ) * -1;
        xs = array( lmins[i][0], lmaxs[i][0] );
        ys = array( lmins[i][1], lmaxs[i][1] );

        for ( x = 0; x < 2; x++ )
        {
            for ( y = 0; y < 2; y++ )
            {
                p = leaves[i].origin + f * xs[x] + l * ys[y];
                pu = vectordot( p, u );
                pv = vectordot( p, v );

                if ( !isdefined( umin ) || pu < umin )
                    umin = pu;

                if ( !isdefined( umax ) || pu > umax )
                    umax = pu;

                if ( !isdefined( vmin ) || pv < vmin )
                    vmin = pv;

                if ( !isdefined( vmax ) || pv > vmax )
                    vmax = pv;
            }
        }

        z = leaves[i].origin[2] + lmins[i][2];

        if ( !isdefined( bottom ) || z < bottom )
            bottom = z;
    }

    width = umax - umin;
    centre = u * ( ( umin + umax ) / 2 ) + v * ( ( vmin + vmax ) / 2 );
    centre = ( centre[0], centre[1], 0 );

    n = 1;

    if ( width > 1 )
        n = int( ( length + width - 1 ) / width );

    if ( n < 1 )
        n = 1;

    // Moved off the wall line toward the open side (away from the cut-off end), by level.cd_gate_shift.
    shift = ( 0, 0, 0 );

    if ( isdefined( level.cd_gate_shift ) && isdefined( level.cd_cut_off_side ) )
    {
        out = ( 0 - dir[1], dir[0], 0 );
        side = level.cd_cut_off_side;

        if ( ( side[0] - a[0] ) * out[0] + ( side[1] - a[1] ) * out[1] > 0 )
            out = out * -1;

        shift = out * level.cd_gate_shift;
    }

    // Turned from the gate's line onto the wall's.
    turn = wall_facing[1] - gate_yaw;
    c = cos( turn );
    sn = sin( turn );

    for ( k = 0; k < n; k++ )
    {
        spot = a + dir * ( length * ( k + 0.5 ) / n ) + shift;

        for ( i = 0; i < leaves.size; i++ )
        {
            r = ( leaves[i].origin[0] - centre[0], leaves[i].origin[1] - centre[1], 0 );
            r = ( r[0] * c - r[1] * sn, r[0] * sn + r[1] * c, 0 );
            copy = spawn( "script_model", ( spot[0] + r[0], spot[1] + r[1], floor_z + leaves[i].origin[2] - bottom ) );
            copy.angles = ( leaves[i].angles[0], leaves[i].angles[1] + turn, leaves[i].angles[2] );
            copy setmodel( leaves[i].model );
            copy.pc_no_move = 1;
        }
    }

    level.cd_gate_text = "gate: " + n + " x the B23R's door (" + leaves.size + " part(s), " + int( width ) + " wide, " + leaves[0].model + ")";
    scripts\zm\bfr::cs_setup_hud_update_all();
}

// Zone B: a spot past its wall across the street (on the M14's side, at the street's height there).
// margin: also within this far of the line on our side.
cd_past_gate( pos, margin )
{
    if ( !isdefined( level.cd_gate_line ) || !isdefined( level.cd_cut_off_side ) )
        return 0;

    a = level.cd_gate_line[0];
    b = level.cd_gate_line[1];
    side = level.cd_cut_off_side;
    floor_z = a[2];
    m = ( a + b ) * 0.5;

    if ( abs( pos[2] - floor_z ) > 200 || distance2d( pos, m ) > 1200 )
        return 0;

    s1 = ( b[0] - a[0] ) * ( pos[1] - a[1] ) - ( b[1] - a[1] ) * ( pos[0] - a[0] );
    s2 = ( b[0] - a[0] ) * ( side[1] - a[1] ) - ( b[1] - a[1] ) * ( side[0] - a[0] );

    if ( s1 * s2 > 0 )
        return 1;

    // (s1 over the line's length is the distance from the line.)
    if ( isdefined( margin ) && abs( s1 ) < margin * distance2d( a, b ) )
        return 1;

    return 0;
}
