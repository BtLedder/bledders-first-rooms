// Bledder's First Rooms: the Corridor (Die Rise), in its own script (v1.192). BFR.gsc is at the game's
// limit for text and names in one script, so the rooms' own code is moving into scripts of their own (as
// BFR_church.gsc and BFR_garage.gsc). Moved word for word: BFR registers the room with getfunction(
// "scripts/zm/bfr_corridor", "pc_main" / "pc_init" ), and this script reaches BFR's functions by path
// (scripts\zm\bfr::name). The pc_ code other rooms use (spawn spots, zombie walls, moved and copied
// objects, the setup mode's pieces) stays in BFR.gsc.
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\gametypes_zm\_hud_util;

// Runs from main(), before Die Rise sets up its perk elevators.
pc_main()
{
    // ============================ POWER CORRIDOR (load-time) ============================
    // The perk elevator beside the hallway ("bldg" + this is its name). Set in setup mode.
    level.pc_elevator = "3c";
    level.pc_floor_z  = 1296;       // hallway floor height, to pick the elevator's hallway stop
    level.pc_up_height = 176;       // "one floor up": the building's floors are 176 apart here
    // =====================================================================================

    captured = getdvar( "pc_elevator" );

    if ( captured != "" )
    {
        t = strtok( captured, " " );

        if ( t.size >= 2 )
        {
            level.pc_elevator = t[0];
            level.pc_floor_z = float( t[1] );
        }
    }

    level.pc_fn = [];
    names = array( "init_elevator_perks", "elevator_enable_paths", "elevator_disable_paths", "elevator_move_sound", "squashed_death_alarm", "perkelevatordoor" );

    foreach ( name in names )
        level.pc_fn[name] = getfunction( "maps/mp/zm_highrise_elevators", name );

    // Double Tap goes on the hallway elevator (the game picks each elevator's perk at random).
    if ( isdefined( level.pc_fn["init_elevator_perks"] ) && isdefined( level.pc_elevator ) )
        replacefunc( level.pc_fn["init_elevator_perks"], ::pc_init_elevator_perks );

    // Falling down a shaft in solo with Quick Revive: back up at your spawn, not in the spawn room
    // at the top of the map.
    level.pc_kill_fn = [];
    names = array( "insta_kill_player", "is_player_killable", "blood_splat" );
    ok = 1;

    foreach ( name in names )
    {
        level.pc_kill_fn[name] = getfunction( "maps/mp/zm_highrise_classic", name );

        if ( !isdefined( level.pc_kill_fn[name] ) )
            ok = 0;
    }

    if ( ok )
        replacefunc( level.pc_kill_fn["insta_kill_player"], ::pc_insta_kill_player );
}

pc_init_elevator_perks()
{
    disabledetouronce( level.pc_fn["init_elevator_perks"] );
    [[ level.pc_fn["init_elevator_perks"] ]]();

    ours = undefined;
    dt = undefined;

    for ( i = 0; i < level.random_perk_structs.size; i++ )
    {
        s = level.random_perk_structs[i];

        if ( !isdefined( s ) )
            continue;

        if ( isdefined( s.script_parameters ) && s.script_parameters == "bldg" + level.pc_elevator )
            ours = s;

        if ( isdefined( s.script_noteworthy ) && s.script_noteworthy == "specialty_rof" )
            dt = s;
    }

    if ( !isdefined( ours ) || !isdefined( dt ) || ours == dt )
        return;

    // Swap what the two elevators carry.
    model = ours.model;
    noteworthy = ours.script_noteworthy;
    turn_on = ours.turn_on_notify;
    ours.model = dt.model;
    ours.script_noteworthy = dt.script_noteworthy;
    ours.turn_on_notify = dt.turn_on_notify;
    dt.model = model;
    dt.script_noteworthy = noteworthy;
    dt.turn_on_notify = turn_on;
}

pc_init()
{
    // ============================ CORRIDOR SETTINGS ============================
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo
    level.fr_no_boss_rounds = 1;     // 1 = Jumping Jack rounds never happen
    level.fr_no_permaperks  = 1;     // 1 = no permaperks at all during the run (and none earned mid-run)

    // ---- Paste the lines from setup mode here ----
    level.pc_wall_origin  = ( 2026, -392, 1350 );
    level.pc_wall_yaw     = -30;
    // Grenades wall-buy (frag grenades, with Semtex's outline), in every zone.
    level.pc_nade_origin  = ( 2113, -209, 1343 );
    level.pc_nade_yaw     = -30;
    // A second gun: the Olympia in the elevator room (Zone B has it as its own wall-buy; Zone A can't
    // reach it).
    level.pc_olympia_origin = ( 1534, -606, 1346 );
    level.pc_olympia_yaw    = -30;
    // One spawn per player (player 1 = the host). Unset ones reuse the others with a small offset.
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.pc_spawn_origins[0] = ( 1405, -380, 1297 );  level.pc_spawn_yaws[0] = 330;
    level.pc_spawn_origins[1] = ( 1735, 183, 1297 );   level.pc_spawn_yaws[1] = 330;
    level.pc_spawn_origins[2] = ( 2400, -231, 1297 );  level.pc_spawn_yaws[2] = 240;
    level.pc_spawn_origins[3] = ( 2198, 139, 1297 );   level.pc_spawn_yaws[3] = 299;
    // Where the corridor is, for zombie spawning: only the game areas (zones) these points are in
    // spawn zombies. Kept apart from the player spawns so moving a spawn never opens up more areas.
    level.pc_zone_points = array( ( 2058, 7, 1297 ), ( 2403, -242, 1297 ), ( 1482, -418, 1297 ), ( 2095, -834, 1297 ) );
    // Solid player walls: each is a straight wall between two floor points; zombies pass through, players can't.
    level.tb_barriers     = [];
    level.tb_barriers[0]  = array( ( 2146, -695, 1245 ), ( 2211, -685, 1217 ) );  // by the couch (the sofa sits on it)
    level.tb_barriers[1]  = array( ( 2091, 138, 1296 ), ( 2141, 222, 1296 ) );    // the copied door
    // Zombie walls: between two floor points like the walls above, but zombies can't get through
    // either - they path around instead.
    level.pc_zombie_walls    = [];
    level.pc_zombie_walls[0] = array( ( 2146, -695, 1245 ), ( 2211, -685, 1217 ) );  // the sofa on the stairs (same spot as wall 0)
    // Moved objects: original spot, new spot, facing (then tilt: pitch, roll).
    level.pc_moves        = [];
    // Sofa: a little below the top of the stairs down to the Sliquifier, on the wall "by the couch"
    // (wall 0, its middle). Original spot and new spot only: it keeps the game's own facing and tilt.
    level.pc_moves[0]     = array( ( 2252, -557, 1129 ), ( 2178, -690, 1231 ) );  // sofa (at the wall's middle)
    level.pc_moves[1]     = array( ( 2135, -43, 1348 ), ( 2079, 199, 1348 ), 0, 0, 0 );          // the door's collision
    level.pc_moves[2]     = array( ( 2147, -15, 1296 ), ( 2132, 165, 1296 ), 59, 0, 0 );         // the door itself
    // Where a moved door's visible door goes: its collision's original spot (from the line above),
    // then the door's spot and facing. This one is copy 0 mirrored: same spot, facing the other way.
    level.pc_door_spots    = [];
    level.pc_door_spots[0] = array( ( 2135, -43, 1348 ), ( 2132, 165, 1296 ), 59 );
    // Copied objects: model, spot, facing (then tilt: pitch, roll).
    level.pc_copies       = [];
    level.pc_copies[0]    = array( "p6_zm_hr_shanty_door", ( 2132, 165, 1296 ), -121, 0, 0 );  // the other half of the doorway
    // Window barriers zombies never come in from (where each window's barrier is), and spots no
    // zombie spawns near (anything within 160 units). Set in setup mode with Crouch + Use.
    level.pc_no_spawn_barriers = [];
    level.pc_no_spawn_areas    = [];
    // A zone can instead list the only windows / spots zombies come from (level.pc_spawn_only).
    level.pc_only_barriers     = [];
    level.pc_only_areas        = [];
    // Copies taken out: any copy whose model name has one of these words (also cleared from this
    // session's saved copies). The moved sofa above isn't a copy, so it stays. Delete this line to be
    // able to copy couches again.
    level.pc_removed_copy_models = array( "couch", "sofa" );  // every copied couch
    // (the elevator line goes in pc_main() at the top of this section)

    // ---- Zones: smaller sections, picked in the menu (the top of Challenge). Each adds to the lines above. ----
    level.pc_base_wall_list = level.tb_barriers;
    // No zombies out of the hallway elevator's shaft, in any zone: the elevator is shut there on purpose
    // (the user, 2026-11-09).
    level.pc_no_spawn_elevator = 1;

    // Both Sides (no zone): zombies only come through the four windows.
    if ( level.fr_zone == 0 )
        level.pc_windows_only = 1;

    // No zombies from the drop-down by the M14 (Both Sides and M14 Side).
    if ( level.fr_zone == 0 || level.fr_zone == 1 )
        level.pc_no_drop_down = 1;

    // M14 Side / Olympia Side: the uncontrolled spawns they keep stay,
    // but each window spawn is this many times likelier than one of them (1 = the game's own odds).
    level.pc_window_weight = 1;

    if ( level.fr_zone > 0 )
        level.pc_window_weight = 3;

    // Zone A: the M14 side, walled off from the elevator room.
    if ( level.fr_zone == 1 )
    {
        // Across the hallway to the elevator room, flush with the doors: the wall's near face is 3 units
        // in front of them, so they look like what stops you. Runs wall to wall, parallel to the doors.
        level.tb_barriers[level.tb_barriers.size] = array( ( 1731, -450, 1296 ), ( 1852, -507, 1296 ) );
        // Zombies can't get through there either (not even running off while you're down): a zombie
        // wall just behind the doors, so it never sticks out in front of them.
        level.pc_zombie_walls[level.pc_zombie_walls.size] = array( ( 1726, -461, 1296 ), ( 1847, -518, 1296 ) );
        level.pc_copies[level.pc_copies.size] = array( "p6_zm_hr_shanty_door", ( 1729, -435, 1296 ), 155, 0, 0 );  // the doors across it
        level.pc_copies[level.pc_copies.size] = array( "p6_zm_hr_shanty_door", ( 1783, -460, 1296 ), 155, 0, 0 );
        level.pc_copies[level.pc_copies.size] = array( "p6_zm_hr_shanty_door", ( 1866, -499, 1296 ), -25, 0, 0 );
        level.pc_no_spawn_barriers[level.pc_no_spawn_barriers.size] = ( 1689, -693, 1323 );  // the elevator room's window
        level.pc_no_spawn_elevator = 1;  // and nothing out of the hallway elevator's shaft
        level.pc_spawn_origins[0] = ( 2026, -684, 1297 );  level.pc_spawn_yaws[0] = 58;  // player 1 (the others as above)
        level.pc_olympia_origin = undefined;
    }

    // Zone B: the whole Olympia side, shut off from the M14's side at its doorway. Olympia, grenades and
    // Double Tap (Power on or off). Zombies come from every spawn on this side, none from the M14's.
    if ( level.fr_zone == 2 )
    {
        level.pc_wall_origin = ( 1534, -606, 1346 );  level.pc_wall_yaw = -30;  // its Olympia
        level.pc_olympia_origin = undefined;  // the Olympia is this zone's own wall-buy (above)
        // One spawn: the others stand next to player 1.
        level.pc_spawn_origins = [];
        level.pc_spawn_yaws    = [];
        level.pc_spawn_origins[0] = ( 1405, -380, 1297 );  level.pc_spawn_yaws[0] = 330;
        // The M14 side's doorway: a wall across it, flush with the doors (its near face 3 units in front
        // of them). Zombies can't get through either: a zombie wall right in the doorway, from one side
        // of the frame to the other, its face lined up with the wall's.
        door_wall = array( ( 1967, -370, 1296 ), ( 2037, -236, 1296 ) );
        level.tb_barriers[level.tb_barriers.size] = door_wall;
        level.pc_zombie_walls[level.pc_zombie_walls.size] = door_wall;
        level.pc_flush_walls = array( door_wall );
        // Three doors across it, side by side on one line: your two at the ends, one between them
        // (a hair behind, where they overlap, so it doesn't flicker).
        level.pc_copies[level.pc_copies.size] = array( "p6_zm_hr_shanty_door", ( 1959, -357, 1296 ), -118, 0, 0 );
        level.pc_copies[level.pc_copies.size] = array( "p6_zm_hr_shanty_door", ( 1978, -324, 1296 ), -118, 0, 0 );
        level.pc_copies[level.pc_copies.size] = array( "p6_zm_hr_shanty_door", ( 2022, -237, 1296 ), 62, 0, 0 );
        // Where zombies run off to while you're down, besides the spawn: in front of the Olympia, and
        // the hallway outside the elevator room.
        level.pc_extra_flee_spots = array( ( 1558, -564, 1297 ), ( 1780, -503, 1297 ) );
        // No zombies from past the walls (the M14 side): a spawn whose zombies couldn't walk to player 1's
        // spawn isn't used. The hallway elevator's shaft always is.
        level.pc_cut_off = 1;
    }
    // ==================================================================================

    // Setup mode saves what you set this session per zone, so zones never mix.
    level.pc_dvar_suffix = "";

    if ( level.fr_zone > 0 )
        level.pc_dvar_suffix = "_z" + level.fr_zone;

    level.fr_wall_origin = level.pc_wall_origin;
    level.fr_wall_yaw = level.pc_wall_yaw;
    level.fr_barrier_dvar = scripts\zm\bfr::pc_dvar( "pc_barriers" );
    level.pc_spawn_slots = 4;

    // Spots captured earlier this session (kept across "Restart Level") override the lines above.
    for ( i = 0; i < level.pc_spawn_slots; i++ )
    {
        captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::pc_spawn_dvar( i ) );

        if ( isdefined( captured ) )
        {
            level.pc_spawn_origins[i] = captured.origin;
            level.pc_spawn_yaws[i] = captured.yaw;
        }
    }

    level.fr_spawn_origin = level.pc_spawn_origins[0];
    level.fr_spawn_yaw = level.pc_spawn_yaws[0];
    level.pc_next_slot = 0;

    captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::pc_dvar( "pc_wall" ) );

    if ( isdefined( captured ) )
    {
        level.fr_wall_origin = captured.origin;
        level.fr_wall_yaw = captured.yaw;
    }

    level.pc_nade_weapon = "frag_grenade_zm";
    level.pc_nade_chalk  = "sticky_grenade_zm";  // the game has no frag chalk: Semtex's blue outline is used
    level.pc_nade_reach  = 96;                   // size of the buy area (about 4 feet out from the wall)
    scripts\zm\bfr::fr_precache_wall_weapon( level.pc_nade_weapon );

    if ( isdefined( level.pc_olympia_origin ) )
        scripts\zm\bfr::fr_precache_wall_weapon( "rottweil72_zm" );
    captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::pc_dvar( "pc_nades" ) );

    if ( isdefined( captured ) )
    {
        level.pc_nade_origin = captured.origin;
        level.pc_nade_yaw = captured.yaw;
    }

    // Grenades to buy: the default start round goes up with more players (fr_auto_round).
    level.fr_has_grenades = isdefined( level.pc_nade_origin );

    captured_copies = scripts\zm\bfr::pc_parse_copies( getdvar( scripts\zm\bfr::pc_dvar( "pc_copies" ) ) );

    if ( isdefined( captured_copies ) )
        level.pc_copies = captured_copies;

    scripts\zm\bfr::pc_drop_removed_copies( isdefined( captured_copies ) );

    for ( i = 0; i < level.pc_copies.size; i++ )
        precachemodel( level.pc_copies[i][0] );

    captured_moves = scripts\zm\bfr::pc_parse_moves( getdvar( scripts\zm\bfr::pc_dvar( "pc_moves" ) ) );

    if ( isdefined( captured_moves ) )
        level.pc_moves = captured_moves;

    captured_no_spawn = pc_parse_points( getdvar( scripts\zm\bfr::pc_dvar( "pc_no_spawn" ) ) );

    if ( isdefined( captured_no_spawn ) )
        level.pc_no_spawn_barriers = captured_no_spawn;

    captured_no_spawn = pc_parse_points( getdvar( scripts\zm\bfr::pc_dvar( "pc_no_spawn_areas" ) ) );

    if ( isdefined( captured_no_spawn ) )
        level.pc_no_spawn_areas = captured_no_spawn;

    captured_no_spawn = pc_parse_points( getdvar( scripts\zm\bfr::pc_dvar( "pc_only_spawn" ) ) );

    if ( isdefined( captured_no_spawn ) )
        level.pc_only_barriers = captured_no_spawn;

    captured_no_spawn = pc_parse_points( getdvar( scripts\zm\bfr::pc_dvar( "pc_only_spawn_areas" ) ) );

    if ( isdefined( captured_no_spawn ) )
        level.pc_only_areas = captured_no_spawn;

    // The wall-buy's name for setup mode.
    level.pc_wall_name = "M14";

    if ( level.fr_wall_weapon == "rottweil72_zm" )
        level.pc_wall_name = "Olympia";

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( scripts\zm\bfr::pc_dvar( "pc_barriers" ) ) );

    if ( isdefined( captured_walls ) )
        level.tb_barriers = captured_walls;

    level.fr_setup_mode = !isdefined( level.fr_wall_origin ) || !isdefined( level.fr_spawn_origin ) || !isdefined( level.pc_elevator ) || getdvar( "pc_setup" ) == "1";
    level.fr_spawn_func = ::pc_on_spawn;
    level.fr_setup_func = ::pc_setup_think;

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );  // the collision perk machines use (stops zombies too)

    level thread pc_power();
    level thread pc_elevator_cycle();
    level thread scripts\zm\bfr::pc_sliquifier_parts();
    level thread scripts\zm\bfr::pc_apply_moves();
    level thread scripts\zm\bfr::pc_open_moved_doors();
    level thread pc_spawn_filter();
    level thread scripts\zm\bfr::pc_apply_copies();
    level thread scripts\zm\bfr::pc_spawn_nades();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();
    level thread pc_build_shaft_guard();
    level thread pc_cut_off_ready();
    flag_set( "fr_challenge_ready" );
}

// Zone B: once the zombie walls are in (zombies' paths stop at them), spawns whose zombies can't walk
// to player 1's spawn are left out (checked once per spot, as they come up).
pc_cut_off_ready()
{
    if ( !is_true( level.pc_cut_off ) )
        return;

    level endon( "end_game" );

    while ( !is_true( level.pc_zombie_walls_done ) )
        wait 0.1;

    wait 0.2;
    from = level.pc_spawn_origins[0];

    // Only if path finding answers here at all: a path from the spawn to a spot in the same room
    // (in front of the Olympia) or the hallway outside it.
    spots = level.pc_extra_flee_spots;

    for ( i = 0; isdefined( spots ) && i < spots.size; i++ )
    {
        if ( findpath( from, spots[i] ) )
        {
            level.pc_cut_from = from;
            level.pc_paths_cut = 1;
            level thread pc_cut_off_watch();
            return;
        }
    }
}

// A zombie that still turns up on the cut-off side (one that dropped in from the ceiling, say) and
// can't walk to you: taken out and sent again from somewhere else (it doesn't count as a kill), and
// its spawn spot isn't used again.
pc_cut_off_watch()
{
    level endon( "end_game" );

    for ( ;; )
    {
        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || !isalive( z ) || !scripts\zm\bfr::fr_is_normal_zombie( z ) || !is_true( z.completed_emerging_into_playable_area ) || is_true( z.pc_cut_ok ) )
                continue;

            if ( pc_near_elevator( z.origin ) || findpath( z.origin, level.pc_cut_from ) )
            {
                z.pc_cut_ok = 1;
                z.pc_cut_misses = undefined;
                continue;
            }

            // Twice in a row (a second apart), so one caught mid-move isn't taken by mistake.
            if ( !isdefined( z.pc_cut_misses ) )
            {
                z.pc_cut_misses = 1;
                continue;
            }

            if ( isdefined( z.spawn_point ) )
                z.spawn_point.pc_cut = 1;

            level.zombie_total++;
            z.no_powerups = 1;
            z maps\mp\zombies\_zm_spawner::reset_attack_spot();
            z notify( "zombie_delete" );
            z dodamage( z.health + 666, z.origin, z );
        }

        wait 1;
    }
}

pc_near_elevator( pos )
{
    if ( !isdefined( level.pc_elevator ) || !isdefined( level.elevators ) )
        return 0;

    e = level.elevators["bldg" + level.pc_elevator];
    return isdefined( e ) && isdefined( e.body ) && distance2d( pos, e.body.origin ) < 160;
}

pc_spot_cut_off( spot )
{
    if ( !is_true( level.pc_paths_cut ) || pc_spot_by_elevator( spot ) )
        return 0;

    if ( !isdefined( spot.pc_cut ) )
        spot.pc_cut = !findpath( scripts\zm\bfr::pc_spot_entry( spot ), level.pc_cut_from );

    return spot.pc_cut;
}

// Power on: the switch is flipped for you at the start (perks and elevators come on as normal).
// Power off: the switch can't be used.
pc_power()
{
    flag_wait( "start_zombie_round_logic" );
    trig = getent( "use_elec_switch", "targetname" );

    if ( !isdefined( trig ) )
        return;

    if ( !level.fr_power_setting )
    {
        trig trigger_off();
        return;
    }

    scripts\zm\bfr::fr_wait_setup();
    wait 1;
    trig notify( "trigger", get_players()[0] );
}

pc_elevator_cycle()
{
    if ( !isdefined( level.pc_elevator ) )
        return;

    flag_wait( "perks_ready" );
    wait 0.2;  // let the game's own elevator code set its starting floor first

    elevator = level.elevators["bldg" + level.pc_elevator];

    if ( !isdefined( elevator ) || !isdefined( elevator.body ) )
    {
        level.pc_dbg_elev = "elevator bldg" + level.pc_elevator + " NOT FOUND";
        return;
    }

    body = elevator.body;
    body.elevator_stop = 1;  // the game's own loop for this elevator waits forever from now on

    // Some elevators (3c included) have a forced starting floor, which makes the game's own loop skip
    // its wait - the one place it checks elevator_stop - on its first trip once the power is on, and
    // send the elevator straight to its next stop (3c: the top floor). Clearing it keeps the game's
    // loop parked for good; this script moves the elevator from here on.
    body.force_starting_floor = undefined;

    hall = pc_find_floor( elevator, level.pc_floor_z, 0 );

    if ( !isdefined( hall ) )
    {
        level.pc_dbg_elev = "elevator " + level.pc_elevator + ": no floors";
        return;
    }

    // "One floor up" is one floor of the building above the hallway, not the elevator's next stop
    // (3c's next stop is seven floors up). The elevator is moved there directly.
    hall_pos = pc_floor_pos( elevator, hall );
    up_pos = hall_pos + ( 0, 0, level.pc_up_height );

    // Debug (set pc_debug 1): every floor and its height, and which ones were picked.
    keys = getarraykeys( elevator.floors );
    floors = "";

    for ( i = 0; i < keys.size; i++ )
        floors = floors + keys[i] + "=" + int( pc_floor_pos( elevator, keys[i] )[2] ) + "  ";

    up_text = "z " + int( up_pos[2] );

    perk = "?";

    if ( isdefined( body.perk_type ) )
        perk = body.perk_type;

    level.pc_dbg_elev = "elevator " + level.pc_elevator + " (" + perk + ", start floor " + body.starting_floor + ")  floors: " + floors + " hallway=" + hall + "  up=" + up_text;

    // Both Sides and Olympia Side with Double Tap off (Power off): the elevator stays at the hallway with
    // its doors shut, filling the shaft for good. Given as a height, so zombies can't path onto it.
    // (Olympia Side with 3 or 4 players: parked a floor up, the shaft open, its zombies spawning, the user,
    // beta 1.1.)
    if ( ( level.fr_zone == 0 || level.fr_zone == 2 && scripts\zm\bfr::fr_player_count() < 3 ) && !level.fr_power_setting )
    {
        body.lock_doors = 1;  // (none of the doors' idle animations)
        elevator pc_elevator_set( hall, 1, hall_pos );

        if ( isdefined( level.pc_fn["perkelevatordoor"] ) )
            body thread [[ level.pc_fn["perkelevatordoor"] ]]( 0 );

        level.pc_dbg_parked = "shut at the hallway, z " + int( body.origin[2] );
        return;
    }

    // Parked one floor up: the shaft at the hallway is open.
    elevator pc_elevator_set( hall, 1, up_pos );
    level.pc_dbg_parked = "parked at z " + int( body.origin[2] );

    flag_wait( "power_on" );

    // Power on: it comes straight down to the hallway.
    pc_elevator_anim( body, 1 );
    elevator pc_elevator_set( hall, 0 );

    for ( ;; )
    {
        // At the hallway for exactly 15 seconds: time to buy Double Tap, then the doors bang for the
        // last 5 and it goes up a floor.
        wait 10;
        pc_elevator_anim( body, 0 );
        wait 5;
        pc_elevator_anim( body, 1 );
        elevator pc_elevator_set( hall, 0, up_pos );

        // Up there for 45 to 90 seconds, then back down to the hallway.
        wait randomintrange( 45, 91 );
        pc_elevator_anim( body, 1 );
        elevator pc_elevator_set( hall, 0 );
    }
}

pc_elevator_anim( body, index )
{
    if ( !isdefined( body.perk_type ) || !isdefined( level.perk_elevators_anims[body.perk_type] ) )
        return;

    if ( is_true( body.lock_doors ) )
        return;

    body setanim( level.perk_elevators_anims[body.perk_type][index] );
}

// Where the elevator sits at a floor (same rule as the game's own elevator code).
pc_floor_pos( elevator, key )
{
    f = elevator.floors[key];
    start_key = elevator.body.starting_floor;
    start_pos = elevator.floors[start_key].starting_position;

    if ( key == start_key || ( isdefined( f.starting_position ) && isdefined( start_pos ) && f.starting_position == start_pos ) )
        return start_pos;

    return f.origin;
}

// above = 0: the floor nearest height z.  above = 1: the lowest floor more than 32 above z.
pc_find_floor( elevator, z, above )
{
    keys = getarraykeys( elevator.floors );
    best = undefined;
    best_d = undefined;

    for ( i = 0; i < keys.size; i++ )
    {
        pos = pc_floor_pos( elevator, keys[i] );

        if ( !isdefined( pos ) )
            continue;

        if ( above )
        {
            if ( pos[2] <= z + 32 )
                continue;

            d = pos[2] - z;
        }
        else
            d = abs( pos[2] - z );

        if ( !isdefined( best_d ) || d < best_d )
        {
            best = keys[i];
            best_d = d;
        }
    }

    return best;
}

// Moves the elevator to a floor (instant = just put it there). With pos, it goes to that height
// instead (between the elevator's stops); zombies can't path onto it there.
pc_elevator_set( key, instant, pos )
{
    body = self.body;
    at_floor = !isdefined( pos );
    goal = pos;

    if ( at_floor )
        goal = pc_floor_pos( self, key );

    if ( isdefined( level.pc_fn["elevator_disable_paths"] ) )
        self [[ level.pc_fn["elevator_disable_paths"] ]]( body.current_level );

    body.current_level = key;
    self notify( "floor_changed" );
    dist = distance( body.origin, goal );

    if ( instant || dist < 1 )
        body.origin = goal;
    else
    {
        body.is_moving = 1;
        time = dist / 100;

        if ( body.origin[2] > goal[2] )
        {
            clientnotify( self.name + "_d" );

            if ( isdefined( level.pc_fn["squashed_death_alarm"] ) )
                body thread [[ level.pc_fn["squashed_death_alarm"] ]]();
        }
        else
            clientnotify( self.name + "_u" );

        body moveto( goal, time, time * 0.25, time * 0.25 );

        if ( isdefined( level.pc_fn["elevator_move_sound"] ) )
            body thread [[ level.pc_fn["elevator_move_sound"] ]]();

        body waittill( "movedone" );
        body.is_moving = 0;
    }

    if ( at_floor && isdefined( level.pc_fn["elevator_enable_paths"] ) )
        self [[ level.pc_fn["elevator_enable_paths"] ]]( key );
}

pc_on_spawn()
{
    if ( isdefined( level.fr_spawn_origin ) )
        self thread scripts\zm\bfr::pc_teleport();
}

// Copy of maps\mp\zm_highrise_classic::insta_kill_player(). The only change: a solo player with
// Quick Revive who falls and gets revived comes back at their spawn point instead of the spawn room
// at the top of the map. (In co-op a fall is a bleed-out, and respawning puts you at your spawn.)
pc_insta_kill_player( perks_can_respawn_player, kill_if_falling )
{
    self endon( "disconnect" );
    fn = level.pc_kill_fn;

    if ( self scripts\zm\bfr::fr_photo_safe() )
        return;

    if ( isdefined( perks_can_respawn_player ) && perks_can_respawn_player == 0 )
    {
        if ( self hasperk( "specialty_quickrevive" ) )
            self unsetperk( "specialty_quickrevive" );

        if ( self hasperk( "specialty_finalstand" ) )
            self unsetperk( "specialty_finalstand" );
    }

    self maps\mp\zombies\_zm_buildables::player_return_piece_to_original_spawn();

    if ( isdefined( self.insta_killed ) && self.insta_killed )
        return;

    if ( isdefined( self.ignore_insta_kill ) )
    {
        self.disable_chugabud_corpse = 1;
        return;
    }

    if ( self hasperk( "specialty_finalstand" ) )
    {
        self.ignore_insta_kill = 1;
        self.disable_chugabud_corpse = 1;
        self dodamage( self.health + 1000, ( 0, 0, 0 ) );
        return;
    }

    if ( !isdefined( kill_if_falling ) || kill_if_falling == 0 )
    {
        if ( !self isonground() )
            return;
    }

    if ( [[ fn["is_player_killable"] ]]( self ) )
    {
        self.insta_killed = 1;
        in_last_stand = 0;
        self notify( "chugabud_effects_cleanup" );

        if ( self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
            in_last_stand = 1;

        self thread [[ fn["blood_splat"] ]]();

        if ( getnumconnectedplayers() == 1 )
        {
            if ( isdefined( self.lives ) && self.lives > 0 )
            {
                self.waiting_to_revive = 1;
                points = getstruct( "zone_green_start", "script_noteworthy" );
                spawn_points = getstructarray( points.target, "targetname" );
                point = spawn_points[0];

                if ( in_last_stand == 0 )
                    self dodamage( self.health + 1000, ( 0, 0, 0 ) );

                wait 0.5;
                self freezecontrols( 1 );
                wait 0.25;

                if ( !self scripts\zm\bfr::pc_place_at_spawn() )
                {
                    self setorigin( point.origin + ( 0, 0, 20 ) );
                    self.angles = point.angles;
                }

                if ( in_last_stand )
                {
                    flag_set( "instant_revive" );
                    self.stopflashingbadlytime = gettime() + 1000;
                    wait_network_frame();
                    flag_clear( "instant_revive" );
                }
                else
                {
                    self thread maps\mp\zombies\_zm_laststand::auto_revive( self );
                    self.waiting_to_revive = 0;
                    self.solo_respawn = 0;
                    self.lives = 0;
                }

                self freezecontrols( 0 );
                self.insta_killed = 0;
            }
            else
                self dodamage( self.health + 1000, ( 0, 0, 0 ) );
        }
        else
        {
            self dodamage( self.health + 1000, ( 0, 0, 0 ) );
            scripts\zm\bfr::fr_zombies_retarget( self );  // (the zombies after them go straight for whoever's next)
            wait_network_frame();
            self.bleedout_time = 0;
        }

        self.insta_killed = 0;
    }
}

// A low player-only wall all the way round the shaft one floor below the hallway, so dropping into
// the open shaft can't be turned into mantling into the doorway on the floor below. Each side is
// flush with the shaft's own wall (measured here), so there's no ledge to land on or climb, and it sits
// below the hallway floor, so the shaft can still be fallen into from the hallway. Zombies aren't
// affected.
pc_build_shaft_guard()
{
    if ( !isdefined( level.pc_elevator ) )
        return;

    flag_wait( "perks_ready" );
    wait 0.5;

    elevator = level.elevators["bldg" + level.pc_elevator];

    if ( !isdefined( elevator ) || !isdefined( elevator.body ) )
        return;

    hall = pc_find_floor( elevator, level.pc_floor_z, 0 );

    if ( !isdefined( hall ) )
        return;

    c = elevator.body.origin;
    floor_z = pc_floor_pos( elevator, hall )[2] - level.pc_up_height;
    yaw = elevator.body.angles[1];
    f = anglestoforward( ( 0, yaw, 0 ) );
    r = anglestoright( ( 0, yaw, 0 ) );
    dirs = array( f, r, ( 0 - f[0], 0 - f[1], 0 ), ( 0 - r[0], 0 - r[1], 0 ) );
    walls = [];

    // How far the shaft's wall is on each side: the nearest hit at doorway height and just above the
    // doorway (where the doorway side is solid too).
    for ( i = 0; i < 4; i++ )
    {
        d = undefined;
        heights = array( 64, 150 );

        for ( h = 0; h < heights.size; h++ )
        {
            start = ( c[0], c[1], floor_z + heights[h] );
            trace = bullettrace( start, start + dirs[i] * 200, 0, elevator.body );

            if ( trace["fraction"] < 1 )
            {
                hit = distance2d( start, trace["position"] );

                if ( !isdefined( d ) || hit < d )
                    d = hit;
            }
        }

        if ( !isdefined( d ) )
            d = 64;

        // The blocks are 32 deep: centred 17 out, their inside face is 1 unit behind the shaft's wall.
        walls[i] = d + 17;
    }

    base = ( c[0], c[1], floor_z );
    corners = [];
    corners[0] = base + f * walls[0] + r * walls[1];
    corners[1] = base + f * walls[0] - r * walls[3];
    corners[2] = base - f * walls[2] - r * walls[3];
    corners[3] = base - f * walls[2] + r * walls[1];
    level.pc_dbg_shaft = "shaft walls " + int( walls[0] - 17 ) + " / " + int( walls[1] - 17 ) + " / " + int( walls[2] - 17 ) + " / " + int( walls[3] - 17 );

    for ( i = 0; i < 4; i++ )
    {
        a = corners[i];
        b = corners[( i + 1 ) % 4];
        dir = vectornormalize( b - a );
        length = distance( a, b );
        along = vectortoangles( dir );

        // One row of 128-tall blocks (the doorway's height), every 28 units.
        for ( t = 0; t <= length; t = t + 28 )
        {
            piece = spawn( "script_model", a + dir * t );
            piece setmodel( "collision_player_32x32x128" );
            piece.angles = ( 0, along[1], 0 );
            piece ghost();
        }
    }
}

pc_setup_think()
{
    self endon( "disconnect" );
    level endon( "end_game" );
    flag_wait( "initial_blackscreen_passed" );

    self pc_setup_hud();
    self disableoffhandweapons();  // Lethal picks things up here instead of throwing

    for ( ;; )
    {
        wait 0.05;

        // Crouch + Use at a window: no zombies come in through its barrier (again to undo).
        if ( self usebuttonpressed() && self getstance() == "crouch" )
        {
            self pc_toggle_no_spawn_barrier();
            self pc_setup_hud_update();

            while ( self usebuttonpressed() )
                wait 0.05;

            continue;
        }

        // Lethal: pick up the object you aim at / put it down where you aim. Crouch + Lethal: turn it.
        if ( self fragbuttonpressed() )
        {
            stance = self getstance();

            if ( stance == "crouch" && self adsbuttonpressed() )
                self scripts\zm\bfr::pc_turn_moved( 5 );
            else if ( stance == "crouch" )
                self scripts\zm\bfr::pc_turn_moved( 90 );
            else if ( stance == "prone" && self adsbuttonpressed() )
                self scripts\zm\bfr::pc_level_moved();
            else if ( stance == "prone" )
                self scripts\zm\bfr::pc_copy_aimed();
            else
                self scripts\zm\bfr::pc_grab_or_place();

            self pc_setup_hud_update();

            while ( self fragbuttonpressed() )
                wait 0.05;

            continue;
        }

        if ( !self meleebuttonpressed() )
            continue;

        stance = self getstance();
        ads = self adsbuttonpressed();

        if ( ads && stance == "crouch" )
            self scripts\zm\bfr::tb_remove_last_barrier();
        else if ( ads && stance == "prone" )
            self scripts\zm\bfr::pc_capture_nades();
        else if ( ads && stance == "stand" )
            self scripts\zm\bfr::tb_capture_barrier_point();
        else if ( stance == "crouch" )
            self scripts\zm\bfr::pc_capture_spawn();
        else if ( stance == "prone" )
            self scripts\zm\bfr::fr_capture_wall( scripts\zm\bfr::pc_dvar( "pc_wall" ) );
        else if ( stance == "stand" )
            self pc_capture_elevator();
        else
            continue;

        self pc_setup_hud_update();

        while ( self meleebuttonpressed() )
            wait 0.05;
    }
}

// Zombies only ever spawn in the corridor: the areas (zones) the corridor points are in. The
// game rebuilds its list of spawn spots every second from the areas players are near; right after
// it does, the list is replaced with the corridor's own spots.
pc_spawn_filter()
{
    flag_wait( "zones_initialized" );

    level.pc_zones = [];
    probe = spawn( "script_origin", ( 0, 0, 0 ) );
    zkeys = getarraykeys( level.zones );
    points = level.pc_zone_points;

    for ( s = 0; s < points.size; s++ )
    {
        probe.origin = points[s] + ( 0, 0, 16 );

        for ( z = 0; z < zkeys.size; z++ )
        {
            if ( isinarray( level.pc_zones, zkeys[z] ) )
                continue;

            if ( probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( zkeys[z], 1 ) )
                level.pc_zones[level.pc_zones.size] = zkeys[z];
        }
    }

    probe delete();

    if ( level.pc_zones.size == 0 || !isdefined( level.create_spawner_list_func ) )
        return;

    for ( i = 0; i < level.pc_zones.size; i++ )
        maps\mp\zombies\_zm_zonemgr::enable_zone( level.pc_zones[i] );

    // Run-off spots: the player spawns (inside the corridor, or the zone), plus a zone's extra ones.
    points = [];
    keys = getarraykeys( level.pc_spawn_origins );

    for ( i = 0; i < keys.size; i++ )
        points[points.size] = level.pc_spawn_origins[keys[i]];

    if ( isdefined( level.pc_extra_flee_spots ) )
    {
        for ( i = 0; i < level.pc_extra_flee_spots.size; i++ )
            points[points.size] = level.pc_extra_flee_spots[i];
    }

    level.pc_flee_spots = [];

    for ( i = 0; i < points.size; i++ )
    {
        spot = spawnstruct();
        spot.origin = points[i];
        spot.angles = ( 0, 0, 0 );
        level.pc_flee_spots[level.pc_flee_spots.size] = spot;
    }

    level.pc_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::pc_create_spawner_list;

    zones = "";

    for ( i = 0; i < level.pc_zones.size; i++ )
        zones = zones + level.pc_zones[i] + " ";

    level.pc_dbg_zones = zones;
}

pc_create_spawner_list( zkeys )
{
    [[ level.pc_game_spawner_list ]]( zkeys );

    spots = [];
    inert = [];

    for ( i = 0; i < level.pc_zones.size; i++ )
    {
        zone = level.zones[level.pc_zones[i]];

        if ( isdefined( zone.spawn_locations ) )
        {
            for ( k = 0; k < zone.spawn_locations.size; k++ )
            {
                // (Each place once: the game has two spots in the elevator shaft at the same place, and it
                // came up twice as often.)
                dup = 0;

                for ( q = 0; q < spots.size; q++ )
                {
                    if ( distance( spots[q].origin, zone.spawn_locations[k].origin ) < 8 )
                        dup = 1;
                }

                if ( !dup && is_true( zone.spawn_locations[k].is_enabled ) && !pc_spot_blocked( zone.spawn_locations[k] ) )
                {
                    spots[spots.size] = zone.spawn_locations[k];

                    // The game picks from this list at random: a window spot goes in it
                    // level.pc_window_weight times, so the uncontrolled ones come up less often. (With 3
                    // or 4 players, M14 Side's drop-down and Olympia Side's elevator shaft as often as a
                    // window, the user, beta 1.1.)
                    sp = zone.spawn_locations[k];

                    if ( pc_spot_window( sp ) || scripts\zm\bfr::fr_player_count() > 2 && ( level.fr_zone == 1 && pc_spot_drop_down( sp ) || level.fr_zone == 2 && pc_spot_by_elevator( sp ) ) )
                    {
                        for ( w = 1; w < level.pc_window_weight; w++ )
                            spots[spots.size] = zone.spawn_locations[k];
                    }
                }
            }
        }

        if ( isdefined( zone.inert_locations ) )
        {
            for ( k = 0; k < zone.inert_locations.size; k++ )
            {
                if ( is_true( zone.inert_locations[k].is_enabled ) )
                    inert[inert.size] = zone.inert_locations[k];
            }
        }
    }

    if ( spots.size > 0 )
        level.zombie_spawn_locations = spots;

    level.inert_locations = inert;

    // Zombies that run off while you're down (solo, Quick Revive) go to spots they can always reach.
    // They pick from these "dog spots" (Die Rise has no dogs); the game's own ones can be somewhere
    // they can't get to from where they are (behind a zombie wall, or from the grenades room), and
    // then they just stand there shaking their heads.
    if ( isdefined( level.pc_flee_spots ) )
        level.enemy_dog_locations = level.pc_flee_spots;
}

// A spawn spot whose zombies come in through a window barrier listed in level.pc_no_spawn_barriers.
// The window is the one the game sends them to: the barrier with the spot's name, else the closest.
// Zombies that rise from the ground or drop from the ceiling never use a window, so they're kept.
pc_spot_blocked( spot )
{
    // A zone listing the only places zombies come from: everything else is out.
    if ( is_true( level.pc_spawn_only ) )
        return !pc_spot_allowed( spot );

    // A zone shut off from part of the corridor: nothing from past its walls.
    if ( is_true( level.pc_cut_off ) && pc_spot_cut_off( spot ) )
        return 1;

    // (M14 Side with 3 or 4 players: the drop-down by the M14 too, as before. Olympia Side with 3 or 4:
    // the elevator's shaft. The user, beta 1.1.)
    big = scripts\zm\bfr::fr_player_count() > 2;

    if ( is_true( level.pc_no_drop_down ) && pc_spot_drop_down( spot ) && !( level.fr_zone == 1 && big ) )
        return 1;

    // Windows only (Both Sides): nothing from the ground or from above, or walking straight in (the
    // drop-down by the M14) or out of the elevator's shaft.
    if ( is_true( level.pc_windows_only ) && !pc_spot_window( spot ) )
        return 1;

    // Spots near a no-zombie spot, or in the hallway elevator's shaft: every kind of spawn.
    for ( i = 0; i < level.pc_no_spawn_areas.size; i++ )
    {
        if ( pc_spot_near( spot, level.pc_no_spawn_areas[i] ) )
            return 1;
    }

    if ( is_true( level.pc_no_spawn_elevator ) && pc_spot_by_elevator( spot ) && !( level.fr_zone == 2 && big ) )
        return 1;

    if ( !level.pc_no_spawn_barriers.size || scripts\zm\bfr::pc_spot_rises( spot ) )
        return 0;

    goal = scripts\zm\bfr::pc_spot_goal( spot );

    if ( !isdefined( goal ) )
        return 0;

    for ( i = 0; i < level.pc_no_spawn_barriers.size; i++ )
    {
        if ( distance( goal.origin, level.pc_no_spawn_barriers[i] ) < 16 )
            return 1;
    }

    return 0;
}

// For a zone listing where zombies come from: its windows, its spots, the elevator's shaft.
pc_spot_allowed( spot )
{
    if ( is_true( level.pc_only_elevator ) && pc_spot_by_elevator( spot ) )
        return 1;

    for ( i = 0; i < level.pc_only_areas.size; i++ )
    {
        if ( pc_spot_near( spot, level.pc_only_areas[i] ) )
            return 1;
    }

    if ( scripts\zm\bfr::pc_spot_rises( spot ) )
        return 0;

    goal = scripts\zm\bfr::pc_spot_goal( spot );

    if ( !isdefined( goal ) )
        return 0;

    for ( i = 0; i < level.pc_only_barriers.size; i++ )
    {
        if ( distance( goal.origin, level.pc_only_barriers[i] ) < 16 )
            return 1;
    }

    return 0;
}

pc_spot_near( spot, a )
{
    return distance2d( spot.origin, a ) < 160 && abs( spot.origin[2] - a[2] ) < 400;
}

pc_spot_by_elevator( spot )
{
    if ( !isdefined( level.pc_elevator ) || !isdefined( level.elevators ) )
        return 0;

    e = level.elevators["bldg" + level.pc_elevator];
    return isdefined( e ) && isdefined( e.body ) && distance2d( spot.origin, e.body.origin ) < 160;
}

// The drop-down by the M14: zombies walking straight in ("find_flesh"), not rising, dropping or out of
// the elevator's shaft.
pc_spot_drop_down( spot )
{
    if ( pc_spot_by_elevator( spot ) || scripts\zm\bfr::pc_spot_rises( spot ) )
        return 0;

    return isdefined( spot.script_string ) && spot.script_string == "find_flesh";
}

// A spot whose zombies climb in through a window: not the elevator's shaft, not rising or dropping,
// not a walk-in ("find_flesh": straight at you, like the drop-down by the M14), and its window close by.
pc_spot_window( spot )
{
    if ( pc_spot_by_elevator( spot ) || scripts\zm\bfr::pc_spot_rises( spot ) )
        return 0;

    if ( isdefined( spot.script_string ) && spot.script_string == "find_flesh" )
        return 0;

    goal = scripts\zm\bfr::pc_spot_goal( spot );

    if ( !isdefined( goal ) || !isdefined( goal.zbarrier ) )
        return 0;

    // Its window by name (however far it spawns from it), else the closest one, close by.
    if ( isdefined( spot.script_string ) && isdefined( goal.script_string ) && goal.script_string == spot.script_string )
        return 1;

    return distance2d( spot.origin, goal.origin ) < 400;
}

// Setup mode, Crouch + Use. At a window (its barrier within 100 units): no zombies come in through
// it. Anywhere else: no zombies spawn within 160 units of where you are (the elevator, a hole in the
// ceiling). Again at the same window or spot: they do again.
pc_toggle_no_spawn_barrier()
{
    only = is_true( level.pc_spawn_only );
    goal = undefined;

    if ( isdefined( level.exterior_goals ) && level.exterior_goals.size )
        goal = scripts\zm\bfr::pc_closest_barrier( self.origin );

    if ( isdefined( goal ) && distance( self.origin, goal.origin ) <= 100 )
    {
        spot = ( int( goal.origin[0] ), int( goal.origin[1] ), int( goal.origin[2] ) );

        if ( only )
        {
            level.pc_only_barriers = pc_toggle_point( level.pc_only_barriers, spot, 16 );
            setdvar( scripts\zm\bfr::pc_dvar( "pc_only_spawn" ), pc_points_text( level.pc_only_barriers ) );
            on = !is_true( level.pc_toggled_on );  // on = no zombies from it
        }
        else
        {
            level.pc_no_spawn_barriers = pc_toggle_point( level.pc_no_spawn_barriers, spot, 16 );
            setdvar( scripts\zm\bfr::pc_dvar( "pc_no_spawn" ), pc_points_text( level.pc_no_spawn_barriers ) );
            on = is_true( level.pc_toggled_on );
        }

        if ( on )
            self iprintlnbold( "No zombies from that window" );
        else
            self iprintlnbold( "Zombies come in from that window" );

        return;
    }

    spot = ( int( self.origin[0] ), int( self.origin[1] ), int( self.origin[2] ) );

    if ( only )
    {
        level.pc_only_areas = pc_toggle_point( level.pc_only_areas, spot, 64 );
        setdvar( scripts\zm\bfr::pc_dvar( "pc_only_spawn_areas" ), pc_points_text( level.pc_only_areas ) );
        on = !is_true( level.pc_toggled_on );
    }
    else
    {
        level.pc_no_spawn_areas = pc_toggle_point( level.pc_no_spawn_areas, spot, 64 );
        setdvar( scripts\zm\bfr::pc_dvar( "pc_no_spawn_areas" ), pc_points_text( level.pc_no_spawn_areas ) );
        on = is_true( level.pc_toggled_on );
    }

    if ( on )
        self iprintlnbold( "No zombies spawn around here" );
    else
        self iprintlnbold( "Zombies spawn around here" );
}

// Adds the point, or takes out the one already within near of it (level.pc_toggled_on says which).
pc_toggle_point( list, spot, near )
{
    kept = [];

    for ( i = 0; i < list.size; i++ )
    {
        if ( distance( list[i], spot ) >= near )
            kept[kept.size] = list[i];
    }

    level.pc_toggled_on = kept.size == list.size;

    if ( level.pc_toggled_on )
        kept[kept.size] = spot;

    return kept;
}

pc_points_text( list )
{
    out = "";

    for ( i = 0; i < list.size; i++ )
    {
        if ( i > 0 )
            out = out + ";";

        out = out + int( list[i][0] ) + " " + int( list[i][1] ) + " " + int( list[i][2] );
    }

    return out;
}

// "x y z;x y z" -> points, or undefined when empty.
pc_parse_points( s )
{
    if ( !isdefined( s ) || s == "" )
        return undefined;

    list = [];
    items = strtok( s, ";" );

    for ( i = 0; i < items.size; i++ )
    {
        t = strtok( items[i], " " );

        if ( t.size >= 3 )
            list[list.size] = ( int( t[0] ), int( t[1] ), int( t[2] ) );
    }

    return list;
}

// The perk elevator nearest to you (sideways distance) becomes the hallway elevator; your height is
// the hallway floor. Takes effect after a restart (the perks are placed while the map loads).
pc_capture_elevator()
{
    if ( !isdefined( level.elevators ) )
        return;

    keys = getarraykeys( level.elevators );
    best = undefined;
    best_d = undefined;

    for ( i = 0; i < keys.size; i++ )
    {
        e = level.elevators[keys[i]];

        if ( !isdefined( e.body ) || e.name == "1a" )
            continue;

        d = distance2d( self.origin, e.body.origin );

        if ( !isdefined( best_d ) || d < best_d )
        {
            best = e;
            best_d = d;
        }
    }

    if ( !isdefined( best ) )
    {
        self iprintlnbold( "No perk elevator found" );
        return;
    }

    level.pc_elevator = best.name;
    level.pc_floor_z = int( self.origin[2] );
    setdvar( "pc_elevator", best.name + " " + level.pc_floor_z );
    self iprintlnbold( "Hallway elevator: " + best.name + " (" + int( best_d ) + " units away) - restart to use it" );
}

pc_setup_hud()
{
    // Rows 0-3 (title, buttons) are one element each. From row 4 on, two rows share one element
    // (two lines), because a player only sees so many elements at once and the last ones don't draw.
    self.fr_setup_hud = [];

    for ( i = 0; i < 28; i++ )
    {
        if ( i >= 4 && i % 2 == 1 )
            continue;

        h = self createfontstring( "default", 1.1 );
        h.hidewhenindemo = 1;
        h.archived = 0;  // the menu's element pool (the menu is off in setup mode); the HUD's is full
        h setpoint( "TOP", "TOP", 0, 20 + i * 14 );
        h.hidewheninmenu = 1;
        h.sort = 20;
        self.fr_setup_hud[i] = h;
    }

    self.fr_setup_hud[0].color = ( 1, 0.8, 0.2 );
    title = "POWER CORRIDOR SETUP MODE";

    if ( level.fr_zone > 0 )
        title = "POWER CORRIDOR SETUP MODE  -  " + level.fr_ch.zones[level.fr_zone - 1].name;

    self.fr_setup_hud[0] settext( title );
    // One row each: a single text over ~255 characters doesn't show at all.
    self.fr_setup_hud[1] settext( "Prone + Melee = " + level.pc_wall_name + " where you aim     Prone + ADS + Melee = grenades where you aim     Crouch + Melee = spawn here (player 1, 2, 3, 4 in turn)     Stand + Melee by the elevator = hallway elevator" );
    self.fr_setup_hud[2] settext( "ADS + Melee at one end of an opening, then at the other end = solid wall     Crouch + ADS + Melee = remove last wall     Crouch + Use = zombies from this window / spot on / off" );
    self.fr_setup_hud[3] settext( "Lethal = pick up / put down     Prone + Lethal = copy     Prone + ADS + Lethal = level it     Crouch + Lethal = turn 90     Crouch + ADS + Lethal = turn 5" );
    self pc_setup_hud_update();
}

pc_points_hud( list )
{
    text = "";

    for ( i = 0; i < list.size; i++ )
    {
        if ( i > 0 )
            text = text + ", ";

        text = text + scripts\zm\bfr::fr_vec_text( list[i] );
    }

    return text;
}

pc_setup_hud_update()
{
    if ( !isdefined( self.fr_setup_hud ) )
        return;

    rows = [];

    for ( i = 4; i < 28; i++ )
        rows[i] = "";

    if ( isdefined( level.pc_elevator ) )
        rows[4] = "level.pc_elevator = \"" + level.pc_elevator + "\";  level.pc_floor_z = " + int( level.pc_floor_z ) + ";";
    else
        rows[4] = "hallway elevator: not set yet";

    for ( i = 0; i < level.pc_spawn_slots; i++ )
    {
        marker = "";

        if ( i == level.pc_next_slot )
            marker = "   ^3<- next Crouch + Melee^7";

        if ( isdefined( level.pc_spawn_origins[i] ) )
            rows[5 + i] = "level.pc_spawn_origins[" + i + "] = " + scripts\zm\bfr::fr_vec_text( level.pc_spawn_origins[i] ) + ";  level.pc_spawn_yaws[" + i + "] = " + int( level.pc_spawn_yaws[i] ) + ";" + marker;
        else
            rows[5 + i] = "player " + ( i + 1 ) + " spawn: not set" + marker;
    }

    if ( isdefined( level.fr_wall_origin ) )
        rows[9] = "level.pc_wall_origin = " + scripts\zm\bfr::fr_vec_text( level.fr_wall_origin ) + ";  level.pc_wall_yaw = " + int( level.fr_wall_yaw ) + ";";
    else
        rows[9] = level.pc_wall_name + ": not set yet";

    if ( isdefined( level.pc_nade_origin ) )
        rows[10] = "level.pc_nade_origin  = " + scripts\zm\bfr::fr_vec_text( level.pc_nade_origin ) + ";  level.pc_nade_yaw = " + int( level.pc_nade_yaw ) + ";";
    else
        rows[10] = "grenades: not set (optional)";

    for ( i = 0; i < 4; i++ )
    {
        if ( i < level.tb_barriers.size )
            rows[11 + i] = "level.tb_barriers[" + i + "] = array( " + scripts\zm\bfr::fr_vec_text( level.tb_barriers[i][0] ) + ", " + scripts\zm\bfr::fr_vec_text( level.tb_barriers[i][1] ) + " );";
        else if ( i == level.tb_barriers.size )
            rows[11 + i] = "wall " + i + ": not set";
    }

    for ( i = 0; i < 4; i++ )
    {
        if ( i < level.pc_moves.size )
        {
            m = level.pc_moves[i];
            rows[15 + i] = "level.pc_moves[" + i + "] = array( " + scripts\zm\bfr::fr_vec_text( m[0] ) + ", " + scripts\zm\bfr::fr_vec_text( m[1] ) + ", " + m[2] + scripts\zm\bfr::pc_tilt_text( m, 3 ) + " );";
        }
        else if ( i == level.pc_moves.size )
            rows[15 + i] = "moved object " + i + ": none";
    }

    for ( i = 0; i < 6; i++ )
    {
        if ( i < level.pc_copies.size )
        {
            c = level.pc_copies[i];
            rows[19 + i] = "level.pc_copies[" + i + "] = array( \"" + c[0] + "\", " + scripts\zm\bfr::fr_vec_text( c[1] ) + ", " + c[2] + scripts\zm\bfr::pc_tilt_text( c, 3 ) + " );";
        }
        else if ( i == level.pc_copies.size )
            rows[19 + i] = "copy " + i + ": none";
    }

    if ( is_true( level.pc_spawn_only ) )
    {
        // This zone lists the only windows / spots zombies come from (and the elevator's shaft).
        rows[25] = "level.pc_only_barriers = array( " + pc_points_hud( level.pc_only_barriers ) + " );   // zombie windows";

        if ( level.pc_only_areas.size )
            rows[26] = "level.pc_only_areas = array( " + pc_points_hud( level.pc_only_areas ) + " );   // zombie spots";
        else
            rows[26] = "zombie spots: only the elevator (Crouch + Use to add one)";
    }
    else
    {
        if ( level.pc_no_spawn_barriers.size )
            rows[25] = "level.pc_no_spawn_barriers = array( " + pc_points_hud( level.pc_no_spawn_barriers ) + " );";
        else
            rows[25] = "no-zombie windows: none (Crouch + Use at a window)";

        if ( level.pc_no_spawn_areas.size )
            rows[26] = "level.pc_no_spawn_areas = array( " + pc_points_hud( level.pc_no_spawn_areas ) + " );";
        else
            rows[26] = "no-zombie spots: none (Crouch + Use anywhere else)";
    }

    rows[27] = "Paste the lines into pc_init() / pc_main(), then restart";

    // Two rows per element; a text too long to draw keeps just its first row.
    for ( i = 4; i < 28; i = i + 2 )
    {
        text = rows[i];

        if ( i + 1 < 28 )
        {
            both = text + "\n" + rows[i + 1];

            if ( both.size <= 250 )
                text = both;
        }

        self.fr_setup_hud[i] settext( text );
    }
}
