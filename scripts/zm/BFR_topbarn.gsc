// BFR: the Top Barn room (Farm). Its own script, moved out of BFR.gsc (2026-12-04) as that was at the
// game's limit for text and names in one script. The code is as it was there. BFR.gsc's
// fr_register_challenges still registers the room and reaches tb_init with getfunction; this script
// calls BFR's shared functions by their full path (scripts\zm\bfr::...). No main() or init() here:
// everything runs from the room's init_func / main_func, as before.
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\gametypes_zm\_hud_util;

// ==================================================================
//  TOP BARN  (Farm)
// ==================================================================

tb_init()
{
    // ============================ TOP BARN SETTINGS ============================
    level.fr_solo_revive    = 1;          // 1 = free Quick Revive on spawn in solo
    level.fr_no_boss_rounds = 1;          // 1 = dog rounds never happen
    level.fr_no_permaperks  = 1;          // 1 = no permaperks at all during the run (and none earned mid-run)
    level.tb_remove_dt      = 0;          // 1 = take the Double Tap machine out of the barn (magic off
                                          //     already has no perk machines; magic on keeps it)
    level.tb_one_way_stairs = 1;          // 1 = players can't go down from the barn's second floor
    level.fr_powerups_on    = 0;          // no power-ups in Top Barn (the user, 2026-11-21)

    // ---- Paste the lines from setup mode here (undefined = automatic placement) ----
    level.tb_wall_origin   = ( 7871, -4807, 320 );
    level.tb_wall_yaw      = -90;
    // One spawn per player (each game shuffles who gets which). Unset ones stand next to the others;
    // none set = in front of the wall Double Tap stands against.
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.pc_spawn_origins[0] = ( 8181, -5358, 265 );  level.pc_spawn_yaws[0] = 89;
    level.pc_spawn_origins[1] = ( 8413, -5167, 265 );  level.pc_spawn_yaws[1] = 178;
    level.pc_spawn_origins[2] = ( 8482, -5025, 265 );  level.pc_spawn_yaws[2] = 180;
    level.pc_spawn_origins[3] = ( 8199, -4657, 265 );  level.pc_spawn_yaws[3] = 267;
    // Solid player walls: each is a straight wall between two floor points; zombies pass through, players can't.
    level.tb_barriers      = [];
    level.tb_barriers[0]   = array( ( 7932, -5057, 259 ), ( 7899, -5058, 258 ) );
    level.tb_barriers[1]   = array( ( 8453, -4952, 258 ), ( 8484, -4952, 258 ) );
    level.tb_barriers[2]   = array( ( 8173, -5183, 265 ), ( 8238, -5182, 258 ) );
    // Grenades wall-buy (undefined = none). Setup mode: Prone + ADS + Melee where you aim.
    // (Placed at x 8512 by the user, 2026-11-21; moved to 1 unit off the wall instead of 3.)
    level.pc_nade_origin   = ( 8514, -5044, 315 );
    level.pc_nade_yaw      = 90;
    // ===========================================================================

    level.fr_wall_origin = level.tb_wall_origin;
    level.fr_wall_yaw = level.tb_wall_yaw;

    // Setup mode saves this session's spawns in dvars: pc_spawn_tb, pc_spawn2_tb, ...
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;
    level.pc_dvar_suffix = "_tb";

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

    // (The first one set: the floor height falls back on it, and placing players uses it to know
    // there are spawns at all.)
    for ( i = level.pc_spawn_slots - 1; i >= 0; i-- )
    {
        if ( isdefined( level.pc_spawn_origins[i] ) )
        {
            level.fr_spawn_origin = level.pc_spawn_origins[i];
            level.fr_spawn_yaw = level.pc_spawn_yaws[i];
        }
    }

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( "tb_barriers" ) );

    if ( isdefined( captured_walls ) )
        level.tb_barriers = captured_walls;

    captured = scripts\zm\bfr::fr_parse_dvar( "tb_wall" );

    if ( isdefined( captured ) )
    {
        level.fr_wall_origin = captured.origin;
        level.fr_wall_yaw = captured.yaw;
    }

    // Grenades: the Corridor's wall-buy code (pc_nade_*, saved in dvar pc_nades_tb).
    level.pc_nade_weapon = "frag_grenade_zm";
    level.pc_nade_chalk  = "sticky_grenade_zm";
    level.pc_nade_reach  = 96;
    scripts\zm\bfr::fr_precache_wall_weapon( level.pc_nade_weapon );
    captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::pc_dvar( "pc_nades" ) );

    if ( isdefined( captured ) )
    {
        level.pc_nade_origin = captured.origin;
        level.pc_nade_yaw = captured.yaw;
    }

    level.fr_has_grenades = isdefined( level.pc_nade_origin );
    level thread scripts\zm\bfr::pc_spawn_nades();

    level.fr_barrier_dvar = "tb_barriers";
    level.fr_setup_mode = getdvar( "tb_setup" ) == "1";
    level.fr_spawn_func = ::tb_teleport_to_barn;
    level.fr_first_spawn_func = ::tb_loft_guard;
    level.fr_setup_func = ::tb_setup_think;

    precachemodel( "collision_player_32x32x128" );  // player-only blocker the map already uses

    flag_init( "tb_barn_ready" );
    level thread tb_barn_setup();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
}

// ------------------------------------------------------------------
//  Barn: remove Double Tap, place the Olympia and the spawn, one-way stairs
// ------------------------------------------------------------------

// Runs from load. Waits for the perk machines to exist, takes Double Tap out of the map, then
// (only if they weren't set above) uses the wall it stood against for the Olympia and the spawn.
tb_barn_setup()
{
    machine = undefined;
    tries = 400;

    // With magic off there are no perk machines to wait for.
    if ( !is_true( level.enable_magic ) )
        tries = 0;

    for ( i = 0; i < tries && !isdefined( machine ); i++ )
    {
        machine = getent( "vending_doubletap", "targetname" );

        if ( !isdefined( machine ) )
            wait 0.05;
    }

    if ( isdefined( machine ) )
    {
        level.tb_dt_origin = machine.origin;
        level.tb_dt_angles = machine.angles;

        if ( level.tb_remove_dt )
            tb_remove_double_tap( machine );

        tb_find_barn_spots();
    }

    // No Double Tap to measure from: the floor height comes from the spawn and the wall points.
    if ( !isdefined( level.tb_loft_floor_z ) )
        level.tb_loft_floor_z = tb_fallback_floor_z();

    flag_set( "tb_barn_ready" );
    flag_set( "fr_challenge_ready" );
}

tb_fallback_floor_z()
{
    z = undefined;

    if ( isdefined( level.fr_spawn_origin ) )
    {
        ground = scripts\zm\bfr::fr_ground_at( level.fr_spawn_origin + ( 0, 0, 8 ) );
        z = ground[2];
    }

    for ( i = 0; i < level.tb_barriers.size; i++ )
    {
        for ( j = 0; j < 2; j++ )
        {
            pz = level.tb_barriers[i][j][2];

            if ( !isdefined( z ) || pz < z )
                z = pz;
        }
    }

    return z;
}

// Moves every piece of the Double Tap machine far under the map. The game's own perk code keeps
// running on them (so nothing errors), but there's nothing to see, touch or buy. The light
// effect is attached to the machine, so it goes with it.
tb_remove_double_tap( machine )
{
    away = ( 0, 0, -10000 );
    triggers = getentarray( "zombie_vending", "targetname" );

    for ( i = 0; i < triggers.size; i++ )
    {
        t = triggers[i];

        if ( !isdefined( t.script_noteworthy ) || ( t.script_noteworthy != "specialty_rof" && t.script_noteworthy != "specialty_rof_upgrade" ) )
            continue;

        if ( isdefined( t.clip ) )
            t.clip.origin = t.clip.origin + away;

        if ( isdefined( t.bump ) )
            t.bump.origin = t.bump.origin + away;

        t trigger_off();
    }

    machines = getentarray( "vending_doubletap", "targetname" );

    for ( i = 0; i < machines.size; i++ )
    {
        machines[i] hide();
        machines[i].origin = machines[i].origin + away;
    }
}

// Finds the wall Double Tap stood against: the closest wall in any of the four directions
// around the machine (it sat right up against it). The Olympia goes flush on that wall at
// wall-buy height, and the spawn is out on the open floor in front of it, facing into the barn.
tb_find_barn_spots()
{
    base = level.tb_dt_origin;
    yaw = level.tb_dt_angles[1];
    start = base + ( 0, 0, 52 );
    dirs = array( anglestoforward( ( 0, yaw, 0 ) ), anglestoforward( ( 0, yaw + 90, 0 ) ), anglestoforward( ( 0, yaw + 180, 0 ) ), anglestoforward( ( 0, yaw + 270, 0 ) ) );
    best = undefined;
    best_frac = 2;

    for ( i = 0; i < dirs.size; i++ )
    {
        tr = bullettrace( start, start + dirs[i] * 96, 0, undefined );

        if ( tr["fraction"] < 1 && abs( tr["normal"][2] ) < 0.35 && tr["fraction"] < best_frac )
        {
            best = tr;
            best_frac = tr["fraction"];
        }
    }

    // The machine stood on the second floor, so its base height is the floor height up there.
    level.tb_loft_floor_z = base[2];

    if ( !isdefined( best ) )
        return;

    n = best["normal"];
    flat = vectornormalize( ( n[0], n[1], 0 ) );
    normal_angles = vectortoangles( flat );
    normal_yaw = normal_angles[1];

    if ( !isdefined( level.fr_wall_origin ) )
    {
        level.fr_wall_origin = best["position"] + flat * level.fr_wall_offset;
        level.fr_wall_yaw = angleclamp180( normal_yaw - 90 );
    }

    // Walk straight out from the wall until there's open floor at the machine's height
    // (so not on a crate or the box), and use that as the spawn.
    level.tb_barn_yaw = normal_yaw;
    wall_foot = ( best["position"][0], best["position"][1], base[2] ) + flat * 20 + ( 0, 0, 16 );

    for ( d = 50; d <= 160; d = d + 10 )
    {
        pos = playerphysicstrace( wall_foot, wall_foot + flat * d );

        if ( distance2d( pos, wall_foot ) < d - 4 )
            break;

        if ( tb_is_open_floor( pos ) )
        {
            level.tb_barn_spawn = scripts\zm\bfr::fr_ground_at( pos );
            return;
        }
    }
}

// True if there's floor right under pos at the second-floor height (not a crate or the box).
tb_is_open_floor( pos )
{
    trace = bullettrace( pos + ( 0, 0, 8 ), pos - ( 0, 0, 80 ), 0, undefined );

    if ( trace["fraction"] >= 1 )
        return 0;

    return abs( trace["position"][2] - level.tb_loft_floor_z ) <= 8;
}

tb_teleport_to_barn()
{
    self endon( "disconnect" );
    wait 0.05;

    n = self getentitynumber();

    // Each player at their own spawn (more players than spawns: the rest stand next to them).
    if ( isdefined( level.fr_spawn_origin ) )
        self scripts\zm\bfr::pc_place_at_spawn();
    else
    {
        flag_wait( "tb_barn_ready" );

        if ( !isdefined( level.tb_barn_spawn ) )
        {
            self.tb_placed = 1;
            return;
        }

        // Spread co-op players sideways, only onto open floor (never onto a crate or the box).
        yaw = level.tb_barn_yaw;
        side = anglestoright( ( 0, yaw, 0 ) );
        offsets = array( 0, 36, -36, 72, -72 );
        lift = level.tb_barn_spawn + ( 0, 0, 16 );
        want = offsets[n % offsets.size];
        spot = level.tb_barn_spawn;
        tries = array( want, want * -1 );

        for ( i = 0; i < tries.size; i++ )
        {
            pos = playerphysicstrace( lift, lift + side * tries[i] );

            if ( tb_is_open_floor( pos ) )
            {
                spot = scripts\zm\bfr::fr_ground_at( pos );
                break;
            }
        }

        self setorigin( spot + ( 0, 0, 1 ) );
        self setplayerangles( ( 0, yaw, 0 ) );
    }

    self.tb_placed = 1;

    flag_wait( "zones_initialized" );
    self scripts\zm\bfr::fr_enable_my_zone();
}

// One-way stairs: players have to stay on the barn's second floor. If a player drops below it
// (walking down the stairs, jumping off the edge), they're put straight back where they last
// stood on the floor. Zombies aren't affected, so the stairs are still their way up.
tb_loft_guard()
{
    self endon( "disconnect" );
    level endon( "end_game" );

    if ( !level.tb_one_way_stairs )
        return;

    flag_wait( "tb_barn_ready" );

    while ( !is_true( self.tb_placed ) )
        wait 0.05;

    if ( !isdefined( level.tb_loft_floor_z ) || !isdefined( level.zones["zone_brn"] ) )
        return;

    last_good = self.origin;

    for ( ;; )
    {
        wait 0.05;

        if ( self.sessionstate != "playing" )
            continue;

        on_loft = self.origin[2] >= level.tb_loft_floor_z - 6 && self maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_brn", 1 );

        if ( on_loft )
        {
            if ( self isonground() )
                last_good = self.origin;

            continue;
        }

        self setorigin( last_good );
        self setvelocity( ( 0, 0, 0 ) );
    }
}

// ------------------------------------------------------------------
//  Top Barn setup mode
//    PRONE + MELEE (aim at wall)          -> Olympia wall-buy where you aim
//    ADS + MELEE at one end, then the other -> solid wall between them
//    CROUCH + ADS + MELEE                 -> remove the last wall
//    CROUCH + MELEE                       -> spawn here
// ------------------------------------------------------------------

tb_setup_think()
{
    self endon( "disconnect" );
    level endon( "end_game" );
    flag_wait( "initial_blackscreen_passed" );

    self tb_setup_hud();

    for ( ;; )
    {
        wait 0.05;

        if ( !self meleebuttonpressed() )
            continue;

        stance = self getstance();
        ads = self adsbuttonpressed();

        if ( ads && stance == "crouch" )
            self scripts\zm\bfr::tb_remove_last_barrier();
        else if ( ads && stance == "stand" )
            self scripts\zm\bfr::tb_capture_barrier_point();
        else if ( ads && stance == "prone" )
            self scripts\zm\bfr::pc_capture_nades();
        else if ( stance == "crouch" )
            self scripts\zm\bfr::pc_capture_spawn();  // player 1, 2, 3, 4 in turn
        else if ( stance == "prone" )
            self scripts\zm\bfr::fr_capture_wall( "tb_wall" );
        else
            continue;

        self tb_setup_hud_update();

        while ( self meleebuttonpressed() )
            wait 0.05;
    }
}

tb_setup_hud()
{
    // Rows 0-2 (title, buttons) are one element each. From row 3 on, two rows share one element (two
    // lines), like the other rooms' setup text.
    self.fr_setup_hud = [];

    for ( i = 0; i < 13; i++ )
    {
        if ( i >= 3 && i % 2 == 0 )
            continue;

        h = self createfontstring( "default", 1.1 );
        h.hidewhenindemo = 1;
        h setpoint( "TOP", "TOP", 0, 20 + i * 14 );
        h.hidewheninmenu = 1;
        h.sort = 20;
        self.fr_setup_hud[i] = h;
    }

    self.fr_setup_hud[0].color = ( 1, 0.8, 0.2 );
    self.fr_setup_hud[0] settext( "TOP BARN SETUP MODE" );
    self.fr_setup_hud[1] settext( "Prone + Melee = Olympia   Prone + ADS + Melee = grenades   Crouch + Melee = spawn (1-4 in turn)" );
    self.fr_setup_hud[2] settext( "ADS + Melee at one end of an opening, then at the other end = solid wall     Crouch + ADS + Melee = remove last wall" );
    self tb_setup_hud_update();
}

tb_setup_hud_update()
{
    if ( !isdefined( self.fr_setup_hud ) )
        return;

    // Rows 3-6: the spawns. 7: the Olympia. 8-11: the walls. 12: what to do with them.
    rows = [];

    for ( i = 3; i < 13; i++ )
        rows[i] = "";

    for ( i = 0; i < level.pc_spawn_slots; i++ )
    {
        marker = "";

        if ( i == level.pc_next_slot )
            marker = "   ^3<- next Crouch + Melee^7";

        if ( isdefined( level.pc_spawn_origins[i] ) )
            rows[3 + i] = "level.pc_spawn_origins[" + i + "] = " + scripts\zm\bfr::fr_vec_text( level.pc_spawn_origins[i] ) + ";  level.pc_spawn_yaws[" + i + "] = " + int( level.pc_spawn_yaws[i] ) + ";" + marker;
        else
            rows[3 + i] = "player " + ( i + 1 ) + " spawn: not set" + marker;
    }

    if ( isdefined( level.fr_wall_origin ) )
        rows[7] = "level.tb_wall_origin = " + scripts\zm\bfr::fr_vec_text( level.fr_wall_origin ) + ";  level.tb_wall_yaw = " + int( level.fr_wall_yaw ) + ";";
    else
        rows[7] = "wall-buy: not set yet";

    for ( i = 0; i < 4; i++ )
    {
        if ( i < level.tb_barriers.size )
            rows[8 + i] = "level.tb_barriers[" + i + "] = array( " + scripts\zm\bfr::fr_vec_text( level.tb_barriers[i][0] ) + ", " + scripts\zm\bfr::fr_vec_text( level.tb_barriers[i][1] ) + " );";
        else if ( i == level.tb_barriers.size )
            rows[8 + i] = "wall " + i + ": not set";
    }

    if ( isdefined( level.pc_nade_origin ) )
        rows[12] = "level.pc_nade_origin  = " + scripts\zm\bfr::fr_vec_text( level.pc_nade_origin ) + ";  level.pc_nade_yaw = " + int( level.pc_nade_yaw ) + ";";
    else
        rows[12] = "Paste the lines you set into tb_init(), then restart";

    // Two rows per element; a text too long to draw keeps just its first row.
    for ( i = 3; i < 13; i = i + 2 )
    {
        text = rows[i];
        both = text + "\n" + rows[i + 1];

        if ( both.size <= 250 )
            text = both;

        self.fr_setup_hud[i] settext( text );
    }
}
