// Bledder's First Rooms: the Diner (TranZit), in its own script (v1.192). BFR.gsc is at the game's limit
// for text and names in one script, so the rooms' own code is moving into scripts of their own (as
// BFR_church.gsc and BFR_garage.gsc). Moved word for word: BFR registers the room with getfunction(
// "scripts/zm/bfr_diner", "dn_main" / "dn_init" ), and this script reaches BFR's functions by path
// (scripts\zm\bfr::name). The dn_ code other rooms use (the climbs' dn_dotraverse, the window and counter
// helpers) stays in BFR.gsc.
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\gametypes_zm\_hud_util;

// Load-time: the Diner's Speed Cola machine is gone; with the Power setting on, a Double Tap machine
// stands there instead (set before the game puts its perk machines up). And every climb a zombie
// starts goes through dn_dotraverse, which won't make one through a boarded window.
// The menu's choice as the Diner's own zone numbers (all its code goes by these): 1 inside (the
// menu's no zone), 2 the roof (its first zone), 0 downstairs and the roof (its second).
dn_zone_from_menu()
{
    // Default and Both Sides: four barriers, with boards on the front door and the door to the gas
    // station as well as the two windows (dn_four_barriers).
    level.dn_four = level.fr_zone != 1;

    if ( level.fr_zone == 1 )
        return 2;

    if ( level.fr_zone == 2 )
        return 0;

    return 1;
}

dn_main()
{
    level.dn_zone = dn_zone_from_menu();
    level.dn_perk_fn = maps\mp\zombies\_zm_perks::perk_machine_spawn_init;
    replacefunc( level.dn_perk_fn, ::dn_perk_machine_spawn_init );

    level.dn_traverse_fn = getfunction( "maps/mp/animscripts/traverse/zm_shared", "dotraverse" );

    if ( isdefined( level.dn_traverse_fn ) )
        replacefunc( level.dn_traverse_fn, scripts\zm\bfr::dn_dotraverse );
}

dn_perk_machine_spawn_init()
{
    disabledetouronce( level.dn_perk_fn );

    // The Diner: where its roof hatch is.
    diner = undefined;
    hatch = getent( "diner_hatch", "targetname" );

    if ( isdefined( hatch ) )
        diner = hatch.origin;

    // Only the machines this game puts up (the game's own test, from perk_machine_spawn_init).
    location = level.scr_zm_map_start_location;

    if ( ( location == "default" || location == "" ) && isdefined( level.default_start_location ) )
        location = level.default_start_location;

    match_string = level.scr_zm_ui_gametype + "_perks_" + location;

    if ( isdefined( diner ) )
    {
        best = undefined;
        best_d = 1500 * 1500;
        machines = getstructarray( "zm_perk_machine", "targetname" );

        for ( i = 0; i < machines.size; i++ )
        {
            m = machines[i];

            if ( !isdefined( m.script_noteworthy ) || m.script_noteworthy != "specialty_fastreload" )
                continue;

            if ( isdefined( m.script_string ) && !isinarray( strtok( m.script_string, " " ), match_string ) )
                continue;

            d = distancesquared( m.origin, diner );

            if ( d < best_d )
            {
                best = m;
                best_d = d;
            }
        }

        if ( isdefined( best ) )
        {
            level.dn_sc_model = best.model;
            level.dn_sc_found = 1;

            // Power on, and not a zone without the Power setting (Zone B: the roof).
            power = scripts\zm\bfr::fr_ch_value( level.fr_ch, "power" );
            zone = scripts\zm\bfr::fr_ch_value( level.fr_ch, "zone" );

            if ( scripts\zm\bfr::fr_zone_no_power( level.fr_ch, zone ) )
                power = 0;

            if ( power )
            {
                best.script_noteworthy = "specialty_rof";
                best.model = "zombie_vending_doubletap2";
                best.turn_on_notify = undefined;
                best.origin = dn_flush_spot( best.origin, best.angles, level.dn_sc_model, best.model );
                level.dn_dt_origin = best.origin;
            }
            else
                best.script_string = "fr_no_machine";  // matches no game: the game skips it
        }
    }

    [[ level.dn_perk_fn ]]();
}

// The Double Tap machine is a different shape from Speed Cola's: its spot is moved so its back is
// against the wall Speed Cola stood against. This happens before the game puts the machine up, so
// the machine, its collision and its triggers all go up there together (nothing is moved later).
dn_flush_spot( origin, angles, sc_model, dt_model )
{
    // Each model's reach from its origin out to each side (models' own axes): +X, -X, +Y, -Y.
    t = spawn( "script_model", origin - ( 0, 0, 10000 ) );
    t.angles = ( 0, 0, 0 );
    t setmodel( sc_model );
    sc_ext = scripts\zm\bfr::dn_model_reach( t getmins(), t getmaxs() );
    t setmodel( dt_model );
    dt_ext = scripts\zm\bfr::dn_model_reach( t getmins(), t getmaxs() );
    t delete();

    f = anglestoforward( ( 0, angles[1], 0 ) );
    r = anglestoright( ( 0, angles[1], 0 ) );
    dirs = array( f, f * -1, r * -1, r );

    // The wall: the side with a wall right at Speed Cola's back.
    center = origin + ( 0, 0, 40 );
    best = -1;
    best_err = 16;
    dist = 0;

    for ( i = 0; i < 4; i++ )
    {
        trace = bullettrace( center, center + dirs[i] * 128, 0, undefined );

        if ( trace["fraction"] >= 1 )
            continue;

        d = trace["fraction"] * 128;
        err = abs( d - sc_ext[i] );

        if ( err < best_err )
        {
            best = i;
            best_err = err;
            dist = d;
        }
    }

    if ( best < 0 )
        return origin;

    // Double Tap's back right against the wall (a hair into it, so no gap shows).
    shift = dist - dt_ext[best] + 1;

    if ( abs( shift ) > 48 )
        return origin;

    return origin + dirs[best] * shift;
}

dn_init()
{
    level.dn_zone = dn_zone_from_menu();

    // ============================ DINER SETTINGS ============================
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo
    level.fr_no_boss_rounds = 1;     // 1 = no boss rounds (TranZit has none anyway)
    level.fr_no_permaperks  = 1;     // 1 = no permaperks at all during the run (and none earned mid-run)

    // ---- Paste the lines from setup mode here ----
    // The M14: where the MP5 is, unless set here.
    level.dn_wall_origin    = undefined;
    level.dn_wall_yaw       = 0;
    // The Olympia (Stand + Melee in setup mode): on the roof, on the AC unit. (The Galvaknuckles
    // wall-buy sells frag grenades: dn_swap_wallbuys.)
    level.dn_olympia_origin = ( -6249, -7787, 269 );
    level.dn_olympia_yaw    = 0;
    level.dn_olympia_weapon = "m14_zm";  // what that spot sells: an M14 (it was the Olympia)
    level.dn_plank_chalk_off = 1;        // the wall-buys' chalk: this far off the planks under them (dn_on_planks)
    // One spawn per player (each game shuffles who gets which). Unset ones stand next to the others.
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.pc_spawn_origins[0] = ( -5520, -7655, 1 );    level.pc_spawn_yaws[0] = 178;
    level.pc_spawn_origins[1] = ( -6410, -7877, 5 );    level.pc_spawn_yaws[1] = 20;
    level.pc_spawn_origins[2] = ( -6337, -7659, 226 );  level.pc_spawn_yaws[2] = 336;  // on the roof
    level.pc_spawn_origins[3] = ( -5631, -7929, 225 );  level.pc_spawn_yaws[3] = 150;  // on the roof
    // Solid player walls: each is a straight wall between two floor points; zombies pass through, players can't.
    level.tb_barriers = [];
    level.tb_barriers[0] = array( ( -5920, -7395, 0 ), ( -5920, -7454, 0 ) );     // zombies come through (the front door's outside doorway)
    level.tb_barriers[1] = array( ( -5455, -7472, -63 ), ( -5424, -7904, -61 ) ); // the door
    level.tb_barriers[2] = array( ( -6049, -7482, 0 ), ( -6014, -7483, 0 ) );     // the front door's inside doorway: sandbags, zombies vault (dn_vault_wall)
    // Zombie walls: walls from the list above that stop zombies too.
    level.cs_zombie_walls = [];
    level.cs_zombie_walls[0] = level.tb_barriers[1];
    // Moved objects: original spot, new spot, facing (then tilt: pitch, roll).
    level.pc_moves = [];
    level.pc_moves[0] = array( ( -5453, -7634, 0 ), ( -5447, -7635, 0 ), 90, 0, 0 );  // the door, shut again
    // Copied objects: model, spot, facing (then tilt: pitch, roll). Just looks: put a wall across to block.
    level.pc_copies = [];
    level.cs_removed_walls = [];

    // Four barriers: the door to the gas station stays open for zombies, with boards on it
    // (dn_four_barriers). Players are still kept in by its wall.
    if ( is_true( level.dn_four ) )
    {
        level.pc_moves = [];
        level.cs_zombie_walls = [];
        precachemodel( "collision_wall_64x64x10_standard" );  // (dn_four_panel)
    }

    // ---- Zones: picked in the menu (the top of Challenge). Each starts from the lines above. ----
    // Zone A: downstairs only. The roof hatch is shut (as Zone B's): no zombies come down through it,
    // and none spawn on the roof. The two downstairs spawns above (players 3 and 4 stand next to them).
    // Zone B: the roof only (the hatch stays shut).
    // Zones off and Zone A: about this share of the zombies come in through the front door (the rest
    // through the windows and the roof). 1 = as the game has it.
    level.dn_door_share = 0.5;
    // Zones off and Zone A: the inside doorway of the open front door (from the Diner into the little
    // room before the outside door): a player wall across it (this one, from setup mode: ADS + Melee at
    // each end of the doorway), TranZit's sandbags in it, and zombies coming in vault them.
    level.dn_vault_wall = 2;
    level.dn_four_door = ( -5447, -7662, 0 );  // Four barriers: the middle of the door to the gas station

    zone_b_spawns = [];
    zone_b_spawns[0] = array( ( -5953, -7803, 228 ), 87 );
    zone_b_spawns[1] = array( ( -6323, -7711, 229 ), 358 );
    zone_b_spawns[2] = array( ( -5682, -7916, 230 ), 144 );
    zone_b_spawns[3] = array( ( -6340, -7941, 149 ), 359 );

    if ( level.dn_zone == 1 )
    {
        level.pc_spawn_origins = array( level.pc_spawn_origins[0], level.pc_spawn_origins[1] );
        level.pc_spawn_yaws = array( level.pc_spawn_yaws[0], level.pc_spawn_yaws[1] );
        // Start points: just the M14 downstairs (500); the grenades and the roof's M14 are out of reach.
        level.fr_buys_skip = array( "nades", "olympia" );
    }

    if ( level.dn_zone == 2 )
    {
        for ( i = 0; i < zone_b_spawns.size; i++ )
        {
            level.pc_spawn_origins[i] = zone_b_spawns[i][0];
            level.pc_spawn_yaws[i] = zone_b_spawns[i][1];
        }
    }
    // ==============================================================================

    // The Candy Shop's setup mode, with the Diner's names.
    level.cs_prefix = "dn";
    level.cs_setup_title = "DINER SETUP MODE";
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;

    // Setup mode saves this session's spots in dvars: pc_spawn_dn, dn_barriers, ... (a zone adds _z1
    // or _z2, so each zone keeps its own).
    sfx = "";

    if ( level.dn_zone > 0 )
        sfx = "_z" + level.dn_zone;

    level.pc_dvar_suffix = "_dn" + sfx;
    level.fr_barrier_dvar = "dn_barriers" + sfx;
    level.cs_zombie_dvar = "dn_zombie_walls" + sfx;

    // Spots set earlier this session (kept across restarts) override the lines above.
    for ( i = 0; i < level.pc_spawn_slots; i++ )
    {
        captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::pc_spawn_dvar( i ) );

        // Zone B's roof spawns were first set with zones off: they're not the Diner's own.
        if ( isdefined( captured ) && level.dn_zone == 0 )
        {
            for ( k = 0; k < zone_b_spawns.size; k++ )
            {
                if ( isdefined( captured ) && distance( captured.origin, zone_b_spawns[k][0] ) < 4 )
                {
                    captured = undefined;
                    setdvar( scripts\zm\bfr::pc_spawn_dvar( i ), "" );
                }
            }
        }

        if ( isdefined( captured ) )
        {
            level.pc_spawn_origins[i] = captured.origin;
            level.pc_spawn_yaws[i] = captured.yaw;
        }
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "dn_wall" );

    if ( isdefined( captured ) )
    {
        level.dn_wall_origin = captured.origin;
        level.dn_wall_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "dn_olympia" );

    // An Olympia moved by accident in setup mode: ignored, and cleared from this session.
    if ( isdefined( captured ) && distance( captured.origin, ( -6508, -7685, 45 ) ) < 4 )
    {
        captured = undefined;
        setdvar( "dn_olympia", "" );
    }

    if ( isdefined( captured ) )
    {
        level.dn_olympia_origin = captured.origin;
        level.dn_olympia_yaw = captured.yaw;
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

    // A spot set for the M14 or the Olympia: the core script / dn_swap_wallbuys put them there.
    level.fr_wall_origin = level.dn_wall_origin;
    level.fr_wall_yaw = level.dn_wall_yaw;
    level.cs_olympia_origin = level.dn_olympia_origin;
    level.cs_olympia_yaw = level.dn_olympia_yaw;

    // Zone B (the roof): the M14 hangs where the Olympia does, and there's no Olympia.
    if ( level.dn_zone == 2 && isdefined( level.dn_olympia_origin ) )
    {
        level.fr_wall_origin = level.dn_olympia_origin;
        level.fr_wall_yaw = level.dn_olympia_yaw;
        level.cs_olympia_origin = undefined;
    }

    level.fr_spawn_origin = level.pc_spawn_origins[0];
    level.fr_spawn_yaw = level.pc_spawn_yaws[0];

    // Frag grenades to buy (where the Galvaknuckles are): the default start round goes up with more
    // players (fr_auto_round), and players start with 750 points (fr_starting_points).
    level.fr_has_grenades = 1;
    scripts\zm\bfr::fr_precache_wall_weapon( "frag_grenade_zm" );
    level.cs_info_func = ::dn_info_rows;

    // The moved door is one panel of the Diner's door: the rest of that door stays put.
    level.pc_no_door_follow = 1;

    level.tb_walls_from_floor = 1;
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();

    // Setup mode until player 1's spawn is set (or "set dn_setup 1").
    level.fr_setup_mode = !isdefined( level.fr_spawn_origin ) || getdvar( "dn_setup" ) == "1";
    level.fr_spawn_func = scripts\zm\bfr::cs_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );
    precachemodel( "p6_anim_zm_barricade_board_bus_01" );  // (planks under the wall-buys: dn_on_planks)
    precachemodel( "p6_anim_zm_barricade_board_01" );
    scripts\zm\bfr::fr_precache_wall_weapon( "rottweil72_zm" );
    scripts\zm\bfr::fr_precache_wall_weapon( level.dn_olympia_weapon );

    // The inside doorway's sandbags and vault (as the Garage's Zone B front door: gr_front_door_barrier).
    if ( level.dn_zone <= 1 )
    {
        level.gr_barrier_model = "p_glo_sandbags_green_lego_mdl";  // about 64 wide, 43 high (always loaded on TranZit)
        precachemodel( level.gr_barrier_model );
        level.dw_middle = dn_diner_center();  // (the Diner: the sandbags' "in" side)
        level.dw_open_walls = [];   // (the doorway's line, once it's measured)
        level.dw_vault_from = 50;   // zombies start the vault this far out from the sandbags
        level.dw_vault_centre = 1;  // and walk to their middle first, vaulting only from there
        level.dw_vault_one = 1;     // and all with the one take that lands them furthest in
        level thread dn_doorway_vault();
    }

    level thread dn_swap_wallbuys();
    level thread scripts\zm\bfr::mb_no_box();               // no Mystery Box (or its light beam) anywhere, no Fire Sale
    level thread dn_open_doors();           // then the moved objects
    level thread dn_remove_hatch_prompt();
    level thread scripts\zm\bfr::pc_sliquifier_parts();     // no buildable parts (like the shield's) in or around the Diner

    if ( level.dn_zone == 0 )
    {
        level thread dn_open_roof_hatch();      // built, with its ladder
        level thread dn_hub_watch();            // and zombies cross floors through it
    }
    else if ( level.dn_zone == 1 )
        level thread dn_block_hatch();          // shut: none come down through it (and none spawn on the roof)
    else
    {
        level thread dn_block_hatch();          // shut: zombies can't jump through it either
        level thread dn_stuck_watch();          // and none left waiting under it
    }
    level thread dn_roof_spawns();
    level thread dn_window_blockers();      // zombies can't climb in through a boarded window
    level thread dn_window_guard();         // and any that starts to anyway is sent again, unseen
    level thread dn_hold_spawns();          // and no zombies come until both are on

    if ( level.dn_zone <= 1 )
        level thread dn_counter_vaults();   // the counter: round the end, or over at the inner vaults while you're between your two points

    level thread scripts\zm\bfr::dn_power();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_copies();
    flag_set( "fr_challenge_ready" );
}

dn_swap_wallbuys()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );
    flag_wait( "zones_initialized" );
    wait 0.1;  // after the core script has put up a wall-buy set in the lines above

    while ( !isdefined( level._spawned_wallbuys ) )
        wait 0.05;

    center = dn_diner_center();
    mp5 = scripts\zm\bfr::dn_closest_wallbuy( "mp5k_zm", center );
    galva = scripts\zm\bfr::dn_closest_wallbuy( "tazer_knuckles_zm", center );

    if ( isdefined( mp5 ) )
    {
        if ( isdefined( mp5.trigger_stub ) )
            maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( mp5.trigger_stub );

        // The M14, right where the MP5 was (the MP5's chalk taken off: BFR_look.csc).
        if ( !isdefined( level.fr_wall_origin ) )
        {
            spot = scripts\zm\bfr::dn_wallbuy_spot( mp5 );
            level.fr_wall_origin = scripts\zm\bfr::fr_swap_wallbuy( mp5, spot, level.fr_wall_weapon, "main", level.fr_wall_weapon );
            level.fr_wall_yaw = spot.yaw;
        }

        level.dn_m14_text = "M14: for the MP5 at " + scripts\zm\bfr::fr_vec_text( mp5.origin );
    }
    else
        level.dn_m14_text = "M14: no MP5 found";

    // The Galvaknuckles: frag grenades instead, right there.
    if ( isdefined( galva ) )
    {
        if ( isdefined( galva.trigger_stub ) )
            maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( galva.trigger_stub );

        spot = scripts\zm\bfr::dn_wallbuy_spot( galva );
        scripts\zm\bfr::fr_swap_wallbuy( galva, spot, "frag_grenade_zm", "nades", "sticky_grenade_zm", 1, 96 );
    }

    // The Olympia's spot (on the roof) sells an M14 instead (level.dn_olympia_weapon), on two flat
    // planks. (Zone B: the roof's M14 is the challenge's own, hung there: put back up on them.)
    roof = undefined;
    roof_slot = "olympia";

    if ( isdefined( level.cs_olympia_origin ) )
    {
        roof = spawnstruct();
        roof.origin = level.cs_olympia_origin;
        roof.yaw = level.cs_olympia_yaw;
    }
    else if ( level.dn_zone == 2 && isdefined( level.dn_olympia_origin ) )
    {
        roof = spawnstruct();
        roof.origin = level.dn_olympia_origin;
        roof.yaw = level.dn_olympia_yaw;
        roof_slot = "main";
    }

    if ( isdefined( roof ) )
    {
        at = dn_on_planks( roof, ( 0, 0, 0 ), 2, 1, level.dn_olympia_weapon, roof_slot, level.dn_olympia_weapon );

        if ( roof_slot == "main" )
            level.fr_wall_origin = at;

        level.dn_olympia_text = "roof M14: at " + scripts\zm\bfr::fr_vec_text( roof.origin );
    }
    else
        level.dn_olympia_text = "Olympia: not set";

    if ( !isdefined( galva ) )
        level.dn_olympia_text = level.dn_olympia_text + "  (no Galvaknuckles found)";

    scripts\zm\bfr::cs_setup_hud_update_all();
}

// A wall-buy on planks over the old one's chalk (the Diner's: TranZit has no wall-buy board). The
// planks: count of them, side by side (upright: the bus's window planks, 8.6 wide and 48 tall) or one
// above another (flat: the windows' planks, 104 long and 8.6 high), all 2.6 thick and centred on their
// origins, centred on the old gun's chalk (old_mid: its middle from the spot, along it and up), their
// backs on the wall (behind the deeper of the spot and the wall's collision, half a unit in). Then the
// new wall-buy (weapon, slot, chalk, chalk_only, reach) centred on them: its chalk
// level.dn_plank_chalk_off off their face, its gun just clear of it (fr_model_out).
dn_on_planks( spot, old_mid, count, flat, weapon, slot, chalk, chalk_only, reach )
{
    along = anglestoforward( ( 0, spot.yaw, 0 ) );
    out = anglestoforward( ( 0, spot.yaw + 90, 0 ) );  // out of the wall (the buy's -right)
    up = ( 0, 0, 1 );

    back = 0;
    trace = bullettrace( spot.origin + out * 8, spot.origin - out * 24, 0, undefined );

    if ( trace["fraction"] < 1 )
    {
        d = vectordot( trace["position"] - spot.origin, out );

        if ( d < back )
            back = d;
    }

    back = back - 0.5;
    mid = spot.origin + along * old_mid[0] + up * old_mid[1] + out * back;
    // Upright: a little closer than their width (at 8.4 a sliver of wall showed between two of them),
    // every other one a hair further out so where they overlap doesn't flicker.
    model = "p6_anim_zm_barricade_board_bus_01";
    step = along * 7.9;
    stagger = 0.15;

    // Flat: the same way (at 8.4 apart a crack showed between the M14's two), the upper one a hair out.
    if ( is_true( flat ) )
    {
        model = "p6_anim_zm_barricade_board_01";
        step = up * 7.6;
        stagger = 0.15;
    }

    for ( i = 0; i < count; i++ )
    {
        plank = spawn( "script_model", mid + step * ( i - ( count - 1 ) / 2 ) + out * ( 1.3 + stagger * ( i % 2 ) ) );
        plank.angles = ( 0, spot.yaw, 0 );
        plank setmodel( model );
        plank.pc_no_move = 1;
    }

    if ( !isdefined( level.fr_model_out ) )
        level.fr_model_out = [];

    // The new gun's middle (and how far it reaches back), from its model.
    gun_mid = ( 0, 0, 0 );
    gun_back = 1.6;

    if ( weapon == "m14_zm" )
    {
        gun_mid = ( 0.2, -2.3, 0 );
        gun_back = 1.5;
    }

    level.fr_model_out[slot] = gun_back + 0.1 - level.dn_plank_chalk_off;
    at = mid + out * ( 2.6 + level.dn_plank_chalk_off ) - along * gun_mid[0] - up * gun_mid[1];
    scripts\zm\bfr::fr_spawn_wallbuy( at, spot.yaw, weapon, slot, chalk, chalk_only, reach );
    return at;
}

// The middle of the Diner (its game area), to pick the wall-buys nearest to it.
dn_diner_center()
{
    if ( isdefined( level.zones ) && isdefined( level.zones["zone_din"] ) && isdefined( level.zones["zone_din"].volumes ) && level.zones["zone_din"].volumes.size )
        return level.zones["zone_din"].volumes[0].origin;

    if ( isdefined( level.pc_spawn_origins[0] ) )
        return level.pc_spawn_origins[0];

    return ( 0, 0, 0 );
}

// The open front door's inside doorway (level.dn_vault_wall, its player wall): sandbags centred in its
// frame and zombies vaulting them, as the Garage's Zone B front door (gr_front_door_barrier). Until that
// wall is set in setup mode, nothing (setup mode's info says so).
dn_doorway_vault()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );
    wait 0.5;  // (the saved walls are up)

    line = level.tb_barriers[level.dn_vault_wall];

    if ( !isdefined( line ) )
    {
        level.gr_barrier_text = "Doorway sandbags: set wall " + level.dn_vault_wall + " across the inside doorway (ADS + Melee at each end)";
        return;
    }

    scripts\zm\bfr::fr_line_barrier( line );

    if ( is_true( level.dn_four ) )
        level thread dn_four_barriers();
}

// Four barriers: rebuildable boards on the front door's sandbags, and sandbags and boards in the door to
// the gas station. Zombies tear them from outside, then vault (dw_vault_watch; gr_bar_for: whichever's
// nearest). Rebuilt from inside.
dn_four_barriers()
{
    wait 0.05;

    if ( !isdefined( level.gr_sandbag_spot ) )
        return;

    front = level.gr_sandbag_spot;
    level.gr_bars = [];
    level.gr_bars[0] = dn_four_bar( front[0], front[1], front[2] );
    level.gr_front_bar = level.gr_bars[0];

    // The door to the gas station (its frame looked for, or as the door's panel measures).
    dir = ( 0, 1, 0 );
    mid = level.dn_four_door;
    down = bullettrace( mid + ( 0, 0, 40 ), mid - ( 0, 0, 80 ), 0, undefined );

    if ( down["fraction"] < 1 )
        mid = down["position"];

    width = 56;
    f = scripts\zm\bfr::cs_doorway_frame( mid, dir );

    if ( isdefined( f ) && distance2d( f.centre, mid ) < 40 && abs( f.width - width ) < 40 )
    {
        mid = ( f.centre[0], f.centre[1], mid[2] );
        width = f.width;
    }

    level.dw_open_walls[level.dw_open_walls.size] = array( mid - dir * ( width / 2 ), mid + dir * ( width / 2 ) );
    bags = spawn( "script_model", mid );
    facing = vectortoangles( dir );
    bags.angles = ( 0, facing[1] - 90, 0 );
    bags setmodel( level.gr_barrier_model );
    bags notsolid();
    level.gr_bars[1] = dn_four_bar( mid, width, dir );

    for ( i = 0; i < level.gr_bars.size; i++ )
        level thread scripts\zm\bfr::dn_four_panel( level.gr_bars[i] );

}

// Four barriers: one more ground spawn out in front, on the main entrance's side.
dn_four_spawn()
{
    if ( isdefined( level.dn_four_spot ) )
        return level.dn_four_spot;

    pos = ( -6080, -7100, 0 );
    down = bullettrace( pos, pos - ( 0, 0, 200 ), 0, undefined );

    if ( down["fraction"] < 1 )
        pos = down["position"];

    spot = spawnstruct();
    spot.origin = pos;
    spot.angles = ( 0, 270, 0 );
    spot.script_noteworthy = "riser_location";
    spot.script_string = "find_flesh";
    spot.is_enabled = 1;
    level.dn_four_spot = spot;
    return spot;
}

dn_open_doors()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;

    doors = getentarray( "zombie_door", "targetname" );

    for ( i = 0; i < doors.size; i++ )
    {
        trig = doors[i];

        if ( !isdefined( trig.script_flag ) || !issubstr( trig.script_flag, "OnGasDoorDin" ) || is_true( trig._door_open ) )
            continue;

        trig thread maps\mp\zombies\_zm_blockers::door_opened( 0 );
    }

    debris = getentarray( "zombie_debris", "targetname" );

    for ( i = 0; i < debris.size; i++ )
    {
        if ( isdefined( debris[i] ) && isdefined( debris[i].script_flag ) && issubstr( debris[i].script_flag, "OnGasDoorDin" ) )
            debris[i] scripts\zm\bfr::dn_clear_debris();
    }

    // Whatever opened, the Diner and its roof count as live game areas.
    flag_set( "OnGasDoorDin" );
    zones = array( "zone_din", "zone_diner_roof" );

    for ( i = 0; i < zones.size; i++ )
    {
        if ( isdefined( level.zones[zones[i]] ) )
            maps\mp\zombies\_zm_zonemgr::enable_zone( zones[i] );
    }

    // Moved objects (like the door's panel, set up after it opened): once the door has swung open.
    wait 2;
    scripts\zm\bfr::pc_apply_moves();

    // Four barriers: the door's panel and its collision gone (the map's name for that door's pieces):
    // just the boards and sandbags in the doorway.
    if ( is_true( level.dn_four ) )
    {
        pieces = getentarray( "auto2278", "targetname" );

        for ( i = 0; i < pieces.size; i++ )
        {
            pieces[i] hide();
            pieces[i] notsolid();
        }
    }
}

// The hatch up to the roof, built (normally it takes the bus's hatch, carried over from the bus).
// no_ladder (Zone A): just the hole, open. The hatch and its ladder stay hidden and the climb-up spot
// stays away, as the game has them before the hatch is built, so you can't get up.
dn_open_roof_hatch( no_ladder )
{
    flag_wait( "start_zombie_round_logic" );

    hatch = getent( "diner_hatch", "targetname" );
    col = getent( "diner_hatch_collision", "targetname" );
    mantle = getent( "diner_hatch_mantle", "targetname" );

    if ( !isdefined( hatch ) || !isdefined( col ) || !isdefined( mantle ) )
        return;

    // The game's hatch script moves the climb-up spot away while the hatch isn't built: wait for it.
    for ( i = 0; i < 100 && !isdefined( mantle.start_origin ); i++ )
        wait 0.05;

    col notsolid();
    col.origin = col.origin - ( 0, 0, 10000 );
    level.dn_hatch_open = 1;

    if ( is_true( no_ladder ) )
        return;

    hatch show();

    if ( isdefined( mantle.start_origin ) )
        mantle.origin = mantle.start_origin;
}

// The roof's zombies come whichever floor you're on (the game only spawns them up there while
// someone is on the roof). Right after the game rebuilds its list of spawn spots, the roof's are
// added.
dn_roof_spawns()
{
    flag_wait( "zones_initialized" );

    if ( !isdefined( level.create_spawner_list_func ) || !isdefined( level.zones["zone_diner_roof"] ) )
        return;

    level.dn_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::dn_create_spawner_list;
}

dn_create_spawner_list( zkeys )
{
    [[ level.dn_game_spawner_list ]]( zkeys );

    if ( !isdefined( level.zombie_spawn_locations ) )
        return;

    roof = level.zones["zone_diner_roof"];

    if ( !isdefined( roof.spawn_locations ) )
        return;

    // Zone B (the roof only, hatch shut): nothing but the roof. (Zone A gets the roof's zombies, the same
    // as with zones off.)
    if ( level.dn_zone == 2 )
    {
        kept = [];

        for ( i = 0; i < level.zombie_spawn_locations.size; i++ )
        {
            spot = level.zombie_spawn_locations[i];
            on_roof = isinarray( roof.spawn_locations, spot );

            if ( on_roof == ( level.dn_zone == 2 ) )
                kept[kept.size] = spot;
        }

        if ( level.dn_zone == 2 )
        {
            for ( i = 0; i < roof.spawn_locations.size; i++ )
            {
                if ( is_true( roof.spawn_locations[i].is_enabled ) && !isinarray( kept, roof.spawn_locations[i] ) )
                    kept[kept.size] = roof.spawn_locations[i];
            }

            // The game's ground spawn behind the Diner (zone_roadside_west's riser at (-5718, -7272)):
            // its zombies climb up the back wall onto the roof by the sign.
            if ( isdefined( level.zones["zone_roadside_west"] ) && isdefined( level.zones["zone_roadside_west"].spawn_locations ) )
            {
                back = level.zones["zone_roadside_west"].spawn_locations;

                for ( i = 0; i < back.size; i++ )
                {
                    if ( distance2d( back[i].origin, ( -5718, -7272, 0 ) ) < 40 && !isinarray( kept, back[i] ) )
                    {
                        kept[kept.size] = back[i];
                        level.dn_back_spot = back[i];
                    }
                }
            }
            // Only ones whose zombies can get up onto the roof (with the hatch shut, the others went
            // into the Diner and waited under it).
            reach = [];

            for ( i = 0; i < kept.size; i++ )
            {
                if ( dn_spot_reaches_roof( kept[i] ) )
                    reach[reach.size] = kept[i];
            }

            kept = reach;

            // And their zombies don't go to a window first (the nearest are the Diner's: they'd climb in
            // and wait under the shut hatch): straight at you, over the roof.
            for ( i = 0; i < kept.size; i++ )
                kept[i].script_string = "find_flesh";

            // The back spawn gets about a sixth of the zombies: the game picks a spot from the list at
            // random, so each other spot goes in 5 times and the back one twice (2 in 12).
            if ( isdefined( level.dn_back_spot ) && isinarray( kept, level.dn_back_spot ) )
            {
                weighted = [];

                for ( i = 0; i < kept.size; i++ )
                {
                    copies = 5;

                    if ( kept[i] == level.dn_back_spot )
                        copies = 2;

                    for ( c = 0; c < copies; c++ )
                        weighted[weighted.size] = kept[i];
                }

                kept = weighted;
            }
        }

        if ( kept.size > 0 )
            level.zombie_spawn_locations = kept;

        return;
    }

    // Zone A (Inside, the hatch shut): none from the roof (they'd be stuck up there). Zones off: the
    // roof's too, whichever floor you're on.
    if ( level.dn_zone == 1 )
    {
        kept = [];

        for ( i = 0; i < level.zombie_spawn_locations.size; i++ )
        {
            if ( !isinarray( roof.spawn_locations, level.zombie_spawn_locations[i] ) )
                kept[kept.size] = level.zombie_spawn_locations[i];
        }

        if ( kept.size > 0 )
            level.zombie_spawn_locations = kept;

    }
    else
    {
        for ( i = 0; i < roof.spawn_locations.size; i++ )
        {
            spot = roof.spawn_locations[i];

            if ( is_true( spot.is_enabled ) && !isinarray( level.zombie_spawn_locations, spot ) )
                level.zombie_spawn_locations[level.zombie_spawn_locations.size] = spot;
        }
    }

    if ( is_true( level.dn_four ) )
        level.zombie_spawn_locations[level.zombie_spawn_locations.size] = dn_four_spawn();

    // Zones off and Zone A: fewer from the front door.
    if ( level.dn_zone <= 1 && isdefined( level.dn_door_share ) && level.dn_door_share < 1 )
        dn_thin_door_spots();
}

// Zone B: can a spot's zombies get up onto the roof (a path from it to player 1's spawn there, once the
// hatch is shut)? Worked out once per spot.
dn_spot_reaches_roof( spot )
{
    if ( !is_true( level.dn_hatch_shut ) || !isdefined( level.pc_spawn_origins[0] ) )
        return 1;

    if ( !isdefined( spot.dn_roof_ok ) )
        spot.dn_roof_ok = findpath( spot.origin, level.pc_spawn_origins[0] );

    return spot.dn_roof_ok;
}

// Zone B: a zombie that's ended up in the Diner (under the shut hatch), away from every player for a
// few seconds, is taken out and sent again (it doesn't count as a kill). Its spot stays in use.
dn_stuck_watch()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    if ( level.dn_zone != 2 || !isdefined( level.zones["zone_din"] ) )
        return;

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

            near = 0;

            for ( p = 0; p < players.size; p++ )
            {
                if ( distance( z.origin, players[p].origin ) < 250 )
                    near = 1;
            }

            if ( near || !z maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_din", 1 ) )
            {
                z.dn_stuck = undefined;
                continue;
            }

            if ( !isdefined( z.dn_stuck ) )
                z.dn_stuck = 0;

            z.dn_stuck++;

            if ( z.dn_stuck < 4 )
                continue;

            // (Its spawn stays in use: the roof has only its two front spawns, and banning one took that
            // spawn's jump up away for the rest of the game.)
            level.zombie_total++;
            z.no_powerups = 1;
            z maps\mp\zombies\_zm_spawner::reset_attack_spot();
            z notify( "zombie_delete" );
            z dodamage( z.health + 666, z.origin, z );
        }
    }
}

// Only some of the spots whose zombies come in through the front door stay in the list (a different
// few each time the game remakes it), so they're about level.dn_door_share of the zombies.
dn_thin_door_spots()
{
    doors = [];
    kept = [];
    windows = 0;
    hatch = 0;

    for ( i = 0; i < level.zombie_spawn_locations.size; i++ )
    {
        spot = level.zombie_spawn_locations[i];
        entry = scripts\zm\bfr::dn_spot_entry( spot );

        if ( entry == "door" )
        {
            doors[doors.size] = spot;
            continue;
        }

        kept[kept.size] = spot;

        if ( entry == "hatch" )
            hatch++;
        else
            windows++;
    }

    want = doors.size;

    if ( kept.size > 0 )
    {
        want = int( kept.size * level.dn_door_share / ( 1 - level.dn_door_share ) + 0.5 );

        if ( want < 1 )
            want = 1;

        if ( want > doors.size )
            want = doors.size;
    }


    if ( want >= doors.size )
        return;

    doors = array_randomize( doors );

    for ( i = 0; i < want; i++ )
        kept[kept.size] = doors[i];

    level.zombie_spawn_locations = kept;
}

// The hatch's "needs a part" prompt goes (it's built already).
dn_remove_hatch_prompt()
{
    flag_wait( "start_zombie_round_logic" );
    wait 1;

    if ( !isdefined( level.buildable_stubs ) )
        return;

    stub = maps\mp\zombies\_zm_buildables::find_buildable_stub( "dinerhatch" );

    if ( isdefined( stub ) )
        maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( stub );
}

// Setup mode's two lines for the Diner: the wall-buys and Double Tap.
dn_info_rows()
{
    rows = [];
    m14 = "M14: looking for the MP5...";
    olympia = "Olympia: looking for the Galvaknuckles...";

    if ( isdefined( level.dn_m14_text ) )
        m14 = level.dn_m14_text;

    if ( isdefined( level.dn_olympia_text ) )
        olympia = level.dn_olympia_text;

    rows[0] = m14 + "     " + olympia;

    rows[1] = "no grenades";

    if ( isdefined( level.dn_dt_origin ) )
        rows[1] = rows[1] + "     Double Tap: where Speed Cola was";
    else if ( is_true( level.dn_sc_found ) )
        rows[1] = rows[1] + "     Speed Cola: gone (Double Tap with Power on)";
    else
        rows[1] = rows[1] + "     Double Tap: no Speed Cola by the Diner";

    // The inside doorway's sandbags (dn_doorway_vault).
    if ( level.dn_zone <= 1 && isdefined( level.gr_barrier_text ) )
        rows[1] = rows[1] + "     " + level.gr_barrier_text;

    return rows;
}

// Zones (hatch shut): zombies can't jump up or down through the hatch either. A perk machine's
// collision lies on its side in the hole, its top just under the roof's surface (you walk over it),
// with the zombies' path through it cut (the same as a zombie wall).
dn_block_hatch()
{
    flag_wait( "start_zombie_round_logic" );
    hatch = getent( "diner_hatch", "targetname" );

    if ( !isdefined( hatch ) )
        return;

    // The roof's surface: where you'd stand on it round the hatch (traced a little way out on each side,
    // not through the hatch's hole), the highest.
    roof_z = undefined;
    f = anglestoforward( ( 0, hatch.angles[1], 0 ) );
    r = anglestoright( ( 0, hatch.angles[1], 0 ) );
    sides = array( f, f * -1, r, r * -1 );

    for ( i = 0; i < sides.size; i++ )
    {
        start = hatch.origin + sides[i] * 48 + ( 0, 0, 80 );
        end = hatch.origin + sides[i] * 48 - ( 0, 0, 120 );
        pos = playerphysicstrace( start, end );

        if ( pos[2] > end[2] + 1 && pos[2] < start[2] - 1 && abs( pos[2] - hatch.origin[2] ) < 40 && ( !isdefined( roof_z ) || pos[2] > roof_z ) )
            roof_z = pos[2];
    }

    if ( !isdefined( roof_z ) )
        roof_z = hatch.origin[2];

    block = spawn( "script_model", hatch.origin, 1 );
    block.angles = ( 90, hatch.angles[1], 0 );
    block setmodel( "zm_collision_perks1" );
    top = block getabsmaxs();
    block.origin = block.origin - ( 0, 0, top[2] - roof_z );  // (its top flush with the roof)
    block.script_noteworthy = "clip";
    block.pc_no_move = 1;
    block disconnectpaths();

    // That alone doesn't stop their climb up through the hatch (a climb is a jump between two spots,
    // not a walk). The climb itself is taken out of their routes, so they come up the spot next to it.
    level.dn_hatch_shut = 1;
    dn_unlink_hatch_climbs( hatch );

    // Any climb up through the hatch that was missed: taken out when a zombie starts it (that zombie
    // stops and finds another way).
    level.dn_game_ignore_traverse = level.ignore_traverse;
    level.ignore_traverse = ::dn_ignore_traverse;
}

// The game's climb up through the Diner's hatch (its own climb, "diner roof hatch up"), and any jump
// down through it (from by the top of that climb to by its bottom).
dn_unlink_hatch_climbs( hatch )
{
    nodes = getanynodearray( hatch.origin - ( 0, 0, 100 ), 700 );
    ups = [];
    level.dn_hatch_climbs = 0;

    for ( i = 0; i < nodes.size; i++ )
    {
        a = nodes[i];

        if ( !isdefined( a ) || !isdefined( a.animscript ) || a.animscript != "zm_traverse_diner_roof_hatch_up" || !isdefined( a.target ) )
            continue;

        b = getnode( a.target, "targetname" );

        if ( !isdefined( b ) )
            continue;

        maps\mp\zombies\_zm_utility::unlink_nodes( a, b );
        ups[ups.size] = array( a, b );
        level.dn_hatch_climbs++;
    }

    for ( i = 0; i < nodes.size; i++ )
    {
        a = nodes[i];

        if ( !isdefined( a ) || !isdefined( a.type ) || a.type != "Begin" || !isdefined( a.target ) )
            continue;

        if ( isdefined( a.animscript ) && a.animscript == "zm_traverse_diner_roof_hatch_up" )
            continue;

        b = getnode( a.target, "targetname" );

        if ( !isdefined( b ) || a.origin[2] - b.origin[2] < 100 )
            continue;

        for ( k = 0; k < ups.size; k++ )
        {
            if ( distance( a.origin, ups[k][1].origin ) < 96 && distance( b.origin, ups[k][0].origin ) < 96 )
            {
                maps\mp\zombies\_zm_utility::unlink_nodes( a, b );
                level.dn_hatch_climbs++;
                break;
            }
        }
    }
}

// The game's climbs at the Diner's hatch, listed (nothing changed): its climb up ("diner roof hatch
// up") in level.dn_hatch_ups and any jump down through it (from by the top of that climb to by its
// bottom) in level.dn_hatch_drops.
dn_list_hatch_climbs( hatch )
{
    nodes = getanynodearray( hatch.origin - ( 0, 0, 100 ), 700 );
    level.dn_hatch_ups = [];
    level.dn_hatch_drops = [];

    for ( i = 0; i < nodes.size; i++ )
    {
        a = nodes[i];

        if ( !isdefined( a ) || !isdefined( a.animscript ) || a.animscript != "zm_traverse_diner_roof_hatch_up" || !isdefined( a.target ) )
            continue;

        b = getnode( a.target, "targetname" );

        if ( isdefined( b ) )
            level.dn_hatch_ups[level.dn_hatch_ups.size] = array( a, b );
    }

    for ( i = 0; i < nodes.size; i++ )
    {
        a = nodes[i];

        if ( !isdefined( a ) || !isdefined( a.type ) || a.type != "Begin" || !isdefined( a.target ) )
            continue;

        if ( isdefined( a.animscript ) && a.animscript == "zm_traverse_diner_roof_hatch_up" )
            continue;

        b = getnode( a.target, "targetname" );

        if ( !isdefined( b ) || a.origin[2] - b.origin[2] < 100 )
            continue;

        for ( k = 0; k < level.dn_hatch_ups.size; k++ )
        {
            if ( distance( a.origin, level.dn_hatch_ups[k][1].origin ) < 96 && distance( b.origin, level.dn_hatch_ups[k][0].origin ) < 96 )
            {
                level.dn_hatch_drops[level.dn_hatch_drops.size] = array( a, b );
                break;
            }
        }
    }
}

dn_ignore_traverse()
{
    if ( isdefined( level.dn_game_ignore_traverse ) && self [[ level.dn_game_ignore_traverse ]]() )
        return true;

    if ( !is_true( level.dn_hatch_shut ) )
        return false;

    start = self getnegotiationstartnode();

    if ( !isdefined( start ) || !isdefined( start.animscript ) || start.animscript != "zm_traverse_diner_roof_hatch_up" )
        return false;

    if ( isdefined( start.target ) )
    {
        end = getnode( start.target, "targetname" );

        if ( isdefined( end ) )
            maps\mp\zombies\_zm_utility::unlink_nodes( start, end );
    }

    self setgoalpos( self.origin );
    return true;
}

dn_hub_watch()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );
    hatch = getent( "diner_hatch", "targetname" );

    if ( !isdefined( hatch ) )
        return;

    // The hole open first (dn_open_roof_hatch).
    for ( i = 0; i < 300 && !is_true( level.dn_hatch_open ); i++ )
        wait 0.05;

    dn_list_hatch_climbs( hatch );

    if ( level.dn_hatch_ups.size == 0 )
        return;

    level.dn_hatch_top = level.dn_hatch_ups[0][1];
    level.dn_hole = dn_find_hole( hatch );
    level.dn_hub = 1;

    for ( ;; )
    {
        wait 0.1;
        zs = getaiarray( level.zombie_team );

        for ( i = 0; i < zs.size; i++ )
        {
            z = zs[i];

            if ( !isalive( z ) || is_true( z.dn_hub_busy ) || !scripts\zm\bfr::fr_is_normal_zombie( z ) )
                continue;

            // (Just up through the hatch: it isn't sent straight back down.)
            if ( is_true( z.is_traversing ) )
            {
                if ( isdefined( z.traversestartnode ) && z.traversestartnode == level.dn_hatch_ups[0][0] )
                    z.dn_hub_time = gettime();

                continue;
            }

            if ( isdefined( z.favoriteenemy ) && isdefined( scripts\zm\bfr::dn_hub_goal( z, z.favoriteenemy ) ) && z.origin[2] > 100 && distance2d( z.origin, level.dn_hatch_top.origin ) < 40 )
                z thread dn_hub_drop();
        }
    }
}

dn_hub_drop()
{
    self endon( "death" );
    self.dn_hub_busy = 1;
    self dn_hatch_jump();
    self.dn_hub_time = gettime();
    self.dn_hub_busy = undefined;
}

// The hole in the roof: on a grid of spots around the hatch, those where a line straight down goes
// through the roof, joined to the one nearest the hatch. Its middle (at the roof's height) and the
// floor under it.
dn_find_hole( hatch )
{
    hole = spawnstruct();
    zs = [];
    roofs = [];

    for ( i = 0; i < 15; i++ )
    {
        for ( j = 0; j < 15; j++ )
        {
            x = hatch.origin[0] - 56 + i * 8;
            y = hatch.origin[1] - 56 + j * 8;
            tr = bullettrace( ( x, y, hatch.origin[2] + 80 ), ( x, y, hatch.origin[2] - 400 ), 0, hatch );

            if ( tr["fraction"] < 1 )
                zs[i * 15 + j] = tr["position"][2];

            if ( tr["fraction"] < 1 && tr["position"][2] > hatch.origin[2] - 120 )
                roofs[roofs.size] = tr["position"][2];
        }

        wait 0.05;
    }

    // The roof's height: where the game's climb up ends, or what the lines hit up there.
    roof_z = hatch.origin[2];

    if ( isdefined( level.dn_hatch_ups ) && level.dn_hatch_ups.size > 0 )
        roof_z = level.dn_hatch_ups[0][1].origin[2];
    else if ( roofs.size > 0 )
        roof_z = dn_middle_value( roofs );

    // Through the roof: nothing hit, or hit well below it.
    through = [];

    for ( key = 0; key < 225; key++ )
    {
        if ( !isdefined( zs[key] ) || zs[key] < roof_z - 60 )
            through[key] = 1;
    }

    first = -1;
    best = 0;

    for ( key = 0; key < 225; key++ )
    {
        if ( !isdefined( through[key] ) )
            continue;

        di = int( key / 15 ) - 7;
        dj = key % 15 - 7;

        if ( first < 0 || di * di + dj * dj < best )
        {
            first = key;
            best = di * di + dj * dj;
        }
    }

    joined = [];

    if ( first >= 0 )
    {
        joined[0] = first;
        seen = [];
        seen[first] = 1;

        for ( q = 0; q < joined.size; q++ )
        {
            i = int( joined[q] / 15 );
            j = joined[q] % 15;
            around = [];

            if ( i > 0 )
                around[around.size] = joined[q] - 15;

            if ( i < 14 )
                around[around.size] = joined[q] + 15;

            if ( j > 0 )
                around[around.size] = joined[q] - 1;

            if ( j < 14 )
                around[around.size] = joined[q] + 1;

            for ( k = 0; k < around.size; k++ )
            {
                if ( isdefined( through[around[k]] ) && !isdefined( seen[around[k]] ) )
                {
                    seen[around[k]] = 1;
                    joined[joined.size] = around[k];
                }
            }
        }
    }

    cx = hatch.origin[0];
    cy = hatch.origin[1];
    sx = 0;
    sy = 0;
    floors = [];

    for ( q = 0; q < joined.size; q++ )
    {
        sx = sx + hatch.origin[0] - 56 + int( joined[q] / 15 ) * 8;
        sy = sy + hatch.origin[1] - 56 + ( joined[q] % 15 ) * 8;

        if ( isdefined( zs[joined[q]] ) )
            floors[floors.size] = zs[joined[q]];
    }

    if ( joined.size > 0 )
    {
        cx = sx / joined.size;
        cy = sy / joined.size;
    }

    // The floor: the middle height of what was hit under the hole (a table under part of it doesn't
    // count), else the bottom of the game's climb up, else the usual height.
    if ( floors.size > 0 )
        hole.floor_z = dn_middle_value( floors );
    else if ( isdefined( level.dn_hatch_ups ) && level.dn_hatch_ups.size > 0 )
        hole.floor_z = level.dn_hatch_ups[0][0].origin[2];
    else
        hole.floor_z = roof_z - 222;

    hole.origin = ( cx, cy, roof_z );
    hole.spots = joined.size;
    return hole;
}

// The middle value of a list of numbers.
dn_middle_value( list )
{
    for ( i = 1; i < list.size; i++ )
    {
        for ( k = i; k > 0 && list[k] < list[k - 1]; k-- )
        {
            t = list[k];
            list[k] = list[k - 1];
            list[k - 1] = t;
        }
    }

    return list[int( list.size / 2 )];
}

// The jump down through the hole, from the roof by it. Returns how it went down (for the debug).
dn_hatch_jump()
{
    self endon( "death" );
    plan = self dn_hatch_plan( level.dn_hole );

    // A short slide to where the jump starts, facing the hole.
    mover = spawn( "script_origin", self.origin );
    mover.angles = self.angles;
    self linkto( mover );

    if ( isdefined( plan.jump_anim ) )
    {
        mover moveto( plan.start, 0.25 );
        mover rotateto( ( 0, plan.yaw, 0 ), 0.25 );
        mover waittill( "movedone" );
    }
    else
    {
        // No jump to play: straight down the middle.
        mover moveto( level.dn_hole.origin, 0.25 );
        mover waittill( "movedone" );
        mover moveto( ( level.dn_hole.origin[0], level.dn_hole.origin[1], level.dn_hole.floor_z ), 0.6, 0.5, 0 );
        mover waittill( "movedone" );
        self unlink();
        mover delete();
        return "straight down, no jump found";
    }

    self unlink();
    mover delete();

    // The jump goes through the hole's edges if it brushes them (as the game's own climbs do).
    self traversemode( "nogravity" );
    self traversemode( "noclip" );
    self thread dn_hatch_jump_end();
    self animscripted( plan.start, ( 0, plan.yaw, 0 ), plan.state, plan.index );
    self waittill_any_timeout( plan.length + 0.25, "dn_hatch_jumped" );
    self notify( "dn_hatch_jump_stop" );
    self traversemode( "gravity" );

    // Feet on the floor (the jump is a little shorter than the hole).
    if ( self.origin[2] > plan.floor_z + 1 && self.origin[2] < plan.floor_z + 48 )
        self teleport( ( self.origin[0], self.origin[1], plan.floor_z ) );

    return "scripted " + plan.alias;
}

// The jump's end (its last note), if the game sends it before the time's up.
dn_hatch_jump_end()
{
    self endon( "death" );
    self endon( "dn_hatch_jump_stop" );

    for ( ;; )
    {
        self waittill( "traverse_anim", note );

        if ( isdefined( note ) && note == "end" )
            break;
    }

    self notify( "dn_hatch_jumped" );
}

// The game's jump down nearest the hole's height, started on the roof so the zombie's body goes down
// through the hole's middle and it lands on clear floor (worked out once each for zombies with and
// without legs).
dn_hatch_plan( hole )
{
    crawl = isdefined( self.has_legs ) && !self.has_legs;
    key = "walk";

    if ( crawl )
        key = "crawl";

    if ( !isdefined( level.dn_hatch_plans ) )
        level.dn_hatch_plans = [];

    if ( isdefined( level.dn_hatch_plans[key] ) )
        return level.dn_hatch_plans[key];

    plan = spawnstruct();
    plan.floor_z = hole.floor_z;
    plan.start = hole.origin;
    plan.yaw = 0;

    // Facing the hole from where zombies come up to it (the top of the game's climb up), else the
    // Diner's middle.
    toward = dn_diner_center() - hole.origin;

    if ( isdefined( level.dn_hatch_top ) && distance2d( level.dn_hatch_top.origin, hole.origin ) > 4 )
        toward = hole.origin - level.dn_hatch_top.origin;

    if ( length( ( toward[0], toward[1], 0 ) ) > 1 )
    {
        facing = vectortoangles( ( toward[0], toward[1], 0 ) );
        plan.yaw = facing[1];
    }

    h = hole.origin[2] - hole.floor_z;
    heights = array( 222, 190, 127, 96 );
    best = heights[0];

    for ( i = 1; i < heights.size; i++ )
    {
        if ( abs( heights[i] - h ) < abs( best - h ) )
            best = heights[i];
    }

    plan.state = "zm_traverse";
    plan.alias = "jump_down_" + best;

    if ( crawl )
    {
        plan.state = "zm_traverse_crawl";
        plan.alias = plan.alias + "_crawl";
    }

    plan.index = self getanimsubstatefromasd( plan.state, plan.alias );

    if ( isdefined( plan.index ) && plan.index >= 0 )
        plan.jump_anim = self getanimfromasd( plan.state, plan.index );

    if ( !isdefined( plan.jump_anim ) )
    {
        level.dn_hatch_plans[key] = plan;
        return plan;
    }

    plan.length = getanimlength( plan.jump_anim );
    end = getmovedelta( plan.jump_anim, 0, 1 );

    // Where the jump is as the body goes down through the roof: lined up on the hole's middle.
    mid = end;

    for ( i = 1; i <= 20; i++ )
    {
        d = getmovedelta( plan.jump_anim, 0, i * 0.05 );

        if ( d[2] <= -36 )
        {
            mid = d;
            break;
        }
    }

    // Started at the roof's height (or a little above, for a jump taller than the hole).
    z = hole.origin[2];

    if ( hole.floor_z - end[2] > z )
        z = hole.floor_z - end[2];

    // That way if it lands on clear floor, otherwise the nearest way round that does.
    turns = array( 0, 45, -45, 90, -90, 135, -135, 180 );
    chosen = undefined;

    for ( k = 0; k < turns.size; k++ )
    {
        yaw = plan.yaw + turns[k];
        f = anglestoforward( ( 0, yaw, 0 ) );
        l = ( 0 - f[1], f[0], 0 );
        s = ( hole.origin[0] - f[0] * mid[0] - l[0] * mid[1], hole.origin[1] - f[1] * mid[0] - l[1] * mid[1], z );
        land = ( s[0] + f[0] * end[0] + l[0] * end[1], s[1] + f[1] * end[0] + l[1] * end[1], hole.floor_z );

        if ( k == 0 )
        {
            plan.start = s;
            chosen = yaw;
        }

        if ( dn_clear_landing( hole, land ) )
        {
            plan.start = s;
            chosen = yaw;
            break;
        }
    }

    plan.yaw = chosen;
    level.dn_hatch_plans[key] = plan;
    return plan;
}

// Clear floor where the jump lands: room to get there from under the hole, and the floor there at the
// same height (not a table or the counter).
dn_clear_landing( hole, land )
{
    from = ( hole.origin[0], hole.origin[1], hole.floor_z + 40 );
    to = ( land[0], land[1], hole.floor_z + 40 );
    pos = playerphysicstrace( from, to );

    if ( distance( pos, to ) > 1 )
        return 0;

    tr = bullettrace( to, ( land[0], land[1], hole.floor_z - 24 ), 0, undefined );

    if ( tr["fraction"] >= 1 )
        return 0;

    return abs( tr["position"][2] - hole.floor_z ) <= 8;
}

dn_window_blockers()
{
    flag_wait( "start_zombie_round_logic" );
    wait 1;

    if ( !isdefined( level.exterior_goals ) )
    {
        // (No windows to watch: zombies can come as soon as the game sends them, dn_hold_spawns.)
        level.dn_windows = [];
        level.dn_windows_ready = 1;
        return;
    }

    center = dn_diner_center();
    windows = [];

    for ( i = 0; i < level.exterior_goals.size; i++ )
    {
        w = level.exterior_goals[i];

        if ( !isdefined( w ) )
            continue;

        spot = w.origin;

        if ( isdefined( w.zbarrier ) )
            spot = w.zbarrier.origin;

        if ( distance2d( spot, center ) > 1000 || isdefined( w.clip ) )
            continue;

        if ( w dn_window_blocker() )
            windows[windows.size] = w;
    }

    level.dn_closed_windows = windows.size;
    level.dn_windows = windows;
    dn_window_climbs( windows );
    level.dn_windows_ready = 1;

    // (Any climb through a boarded window still in a zombie's route, one missed here or one it was
    // already on when the boards went back up, is stopped as the zombie starts it: dn_dotraverse.)

    // Boarded at the start: their climbs out now.
    for ( i = 0; i < windows.size; i++ )
    {
        if ( is_true( windows[i].dn_closed ) )
            windows[i] dn_window_links( 1 );
    }

    while ( windows.size > 0 )
    {
        for ( i = 0; i < windows.size; i++ )
        {
            w = windows[i];
            torn = maps\mp\zombies\_zm_utility::all_chunks_destroyed( w, w.barrier_chunks );

            if ( torn && is_true( w.dn_closed ) )
                w dn_window_paths( 0 );
            else if ( !torn && !is_true( w.dn_closed ) )
                w dn_window_paths( 1 );
        }

        wait 0.05;
    }
}

// The last word on boarded windows (dn_window_blockers cuts the ways through; this catches any that
// slips past): a zombie that starts a climb across a window with any of its boards up, or walks
// across one, is hidden at once and sent again from another spot (it doesn't count as a kill, no
// power-up), and that climb is taken out. Climbing in once every board is down is the game's own.
dn_window_guard()
{
    level endon( "end_game" );

    while ( !is_true( level.dn_windows_ready ) )
        wait 0.5;

    windows = level.dn_windows;

    if ( windows.size == 0 )
        return;

    for ( ;; )
    {
        wait 0.05;

        if ( level.fr_setup_mode )
            continue;

        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || !isalive( z ) || is_true( z.dn_sent_again ) || is_true( z.barricade_enter ) )
                continue;

            // A climb starting across a boarded window.
            if ( is_true( z.is_traversing ) )
            {
                if ( is_true( z.dn_climb_checked ) )
                    continue;

                z.dn_climb_checked = 1;
                start = z.traversestartnode;  // (the game's own note of it, kept for the whole climb)

                if ( !isdefined( start ) )
                    start = z getnegotiationstartnode();

                if ( !isdefined( start ) || !isdefined( start.target ) )
                    continue;

                end = getnode( start.target, "targetname" );

                if ( !isdefined( end ) )
                    continue;

                w = scripts\zm\bfr::dn_climb_window( start.origin, end.origin );

                if ( !isdefined( w ) || maps\mp\zombies\_zm_utility::all_chunks_destroyed( w, w.barrier_chunks ) )
                    continue;

                if ( nodesarelinked( start, end ) )
                    unlinknodes( start, end );

                if ( !scripts\zm\bfr::dn_link_listed( start, end ) )
                    w.dn_links[w.dn_links.size] = array( start, end );

                z scripts\zm\bfr::dn_send_again();
                continue;
            }

            z.dn_climb_checked = undefined;

            // (Going for a window, the game's way: at its boards, it reaches and leans in as it tears them.)
            if ( isdefined( z.ai_state ) && z.ai_state == "zombie_goto_entrance" )
            {
                z.dn_guard_sides = undefined;
                continue;
            }

            // Walking across a boarded window (no climb): which side of each window it's on, near it.
            for ( k = 0; k < windows.size; k++ )
            {
                w = windows[k];

                if ( !isdefined( w.dn_mid ) || distance2d( z.origin, w.dn_mid ) > 40 || z.origin[2] < w.dn_low - 16 || z.origin[2] > w.dn_high )
                    continue;

                side = ( z.origin[0] - w.dn_mid[0] ) * w.dn_across[0] + ( z.origin[1] - w.dn_mid[1] ) * w.dn_across[1];
                key = "dn_g" + k;

                if ( !isdefined( z.dn_guard_sides ) )
                    z.dn_guard_sides = [];

                if ( isdefined( z.dn_guard_sides[key] ) && z.dn_guard_sides[key] * side < 0 && !maps\mp\zombies\_zm_utility::all_chunks_destroyed( w, w.barrier_chunks ) )
                {
                    z scripts\zm\bfr::dn_send_again();
                    break;
                }

                z.dn_guard_sides[key] = side;
            }
        }
    }
}

dn_counter_vaults()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    center = dn_diner_center();
    nodes = getanynodearray( ( center[0], center[1], level.pc_spawn_origins[0][2] ), 800 );
    links = [];


    // The game's vaults over the counter: zm_traverse_diner_counter (and _reverse, the other way).
    for ( i = 0; i < nodes.size; i++ )
    {
        a = nodes[i];

        if ( !isdefined( a ) || !isdefined( a.type ) || a.type != "Begin" || !isdefined( a.target ) )
            continue;

        if ( !isdefined( a.animscript ) || !issubstr( a.animscript, "zm_traverse_diner_counter" ) )
            continue;

        b = getnode( a.target, "targetname" );

        if ( isdefined( b ) )
            links[links.size] = array( a, b );
    }

    if ( links.size < 2 )
    {
        return;
    }

    // The counter's line: halfway between the vaults' ends. back: across it, away from the Diner's
    // middle (behind the counter). along: along it.
    sum = ( 0, 0, 0 );

    for ( i = 0; i < links.size; i++ )
        sum = sum + ( links[i][0].origin + links[i][1].origin ) * 0.5;

    mid = sum * ( 1.0 / links.size );
    a = links[0][0].origin;
    b = links[0][1].origin;
    back = vectornormalize( ( b[0] - a[0], b[1] - a[1], 0 ) );

    if ( vectordot( center - mid, back ) > 0 )
        back = back * -1;

    level.dn_ctr_mid = mid;
    level.dn_ctr_back = back;
    level.dn_ctr_along = ( 0 - back[1], back[0], 0 );
    level.dn_ctr_links = links;

    dn_counter_ends();
    dn_counter_faces();

    // The one place zombies go over: the game's vault nearest the counter's own middle (halfway between
    // its ends: the one in the blood by the till, x -5894), both ways. From each side, the game's vault
    // starting on that side nearest it is played there (slid along to it, facing its own way).
    middle = ( level.dn_ctr_end_lo + level.dn_ctr_end_hi ) * 0.5;
    spot = undefined;

    for ( i = 0; i < links.size; i++ )
    {
        d = vectordot( links[i][0].origin - mid, level.dn_ctr_along );

        if ( !isdefined( spot ) || abs( d - middle ) < abs( spot - middle ) )
            spot = d;
    }

    level.dn_ctr_spot = spot;
    level.dn_ctr_vault = [];

    for ( i = 0; i < links.size; i++ )
    {
        n = links[i][0];
        k = scripts\zm\bfr::dn_ctr_side_key( vectordot( n.origin - mid, back ) );
        d = vectordot( n.origin - mid, level.dn_ctr_along );
        old = level.dn_ctr_vault[k];

        if ( isdefined( old ) && abs( old.d - spot ) <= abs( d - spot ) )
            continue;

        v = spawnstruct();
        v.d = d;
        v.origin = n.origin + level.dn_ctr_along * ( spot - d );
        v.yaw = n.angles[1];
        v.alias = "traverse_diner_counter";

        if ( issubstr( n.animscript, "reverse" ) )
            v.alias = "traverse_diner_counter_reverse";

        level.dn_ctr_vault[k] = v;
    }

    if ( !isdefined( level.dn_ctr_vault["b"] ) || !isdefined( level.dn_ctr_vault["f"] ) )
    {
        level.dn_ctr_vault = undefined;
        return;
    }

    dn_counter_zone();


    level.dn_ctr_old_goal_func = level.enemy_location_override_func;
    level.enemy_location_override_func = ::dn_counter_goal;

    for ( ;; )
    {
        wait 0.05;

        // "set dn_ctr_mark 1" in the console: player 1's spot becomes the next of the two points.
        if ( getdvar( "dn_ctr_mark" ) == "1" )
        {
            setdvar( "dn_ctr_mark", "" );
            dn_counter_mark();
        }

        if ( level.fr_setup_mode )
            continue;

        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || !isalive( z ) || !scripts\zm\bfr::fr_is_normal_zombie( z ) || is_true( z.dn_ctr_vaulting ) || is_true( z.is_traversing ) || is_true( z.in_the_ground ) )
                continue;

            // (Its own goal radius back once it's not being sent to a vault.)
            if ( isdefined( z.dn_ctr_old_radius ) && ( !isdefined( z.dn_ctr_time ) || gettime() - z.dn_ctr_time > 1000 ) )
            {
                z.goalradius = z.dn_ctr_old_radius;
                z.dn_ctr_old_radius = undefined;
            }

            plan = scripts\zm\bfr::dn_counter_plan( z, z.favoriteenemy );

            if ( isdefined( plan ) && plan.vault && distance2d( z.origin, plan.spot ) < 16 )
                z thread dn_counter_vault( plan.side, plan.spot );
        }
    }
}

// The counter's two ends along its line (level.dn_ctr_end_lo / _hi): from the middle out each way, at
// waist height straight across the counter, the first place nothing's in the way.
dn_counter_ends()
{
    mid = level.dn_ctr_mid;
    back = level.dn_ctr_back;
    along = level.dn_ctr_along;
    ends = array( -1, 1 );

    for ( e = 0; e < 2; e++ )
    {
        found = undefined;
        hits = 0;

        for ( d = 0; d <= 480; d = d + 8 )
        {
            p = mid + along * ( d * ends[e] );
            from = ( p[0], p[1], mid[2] + 30 ) - back * 40;
            to = ( p[0], p[1], mid[2] + 30 ) + back * 40;
            trace = bullettrace( from, to, 0, undefined );

            if ( trace["fraction"] < 1 )
                hits++;
            else if ( hits > 0 )
            {
                found = d;
                break;
            }
        }

        if ( !isdefined( found ) )
            found = 250;  // (not found by tracing: taken as 250 from the middle)

        if ( ends[e] < 0 )
            level.dn_ctr_end_lo = 0 - found;
        else
            level.dn_ctr_end_hi = found;
    }
}

// The stretch along the counter where zombies may vault (your two points, dn_ctr_a and dn_ctr_b), as
// distances along its line from the middle: level.dn_ctr_lo / _hi. Unset: 100 either side of the vault.
dn_counter_zone()
{
    pa = dn_counter_point( "dn_ctr_a" );
    pb = dn_counter_point( "dn_ctr_b" );

    if ( !isdefined( pa ) || !isdefined( pb ) )
    {
        pa = level.dn_ctr_vault["b"].origin - level.dn_ctr_along * 100;
        pb = level.dn_ctr_vault["b"].origin + level.dn_ctr_along * 100;
    }

    a = vectordot( pa - level.dn_ctr_mid, level.dn_ctr_along );
    b = vectordot( pb - level.dn_ctr_mid, level.dn_ctr_along );
    level.dn_ctr_lo = a;
    level.dn_ctr_hi = b;

    if ( b < a )
    {
        level.dn_ctr_lo = b;
        level.dn_ctr_hi = a;
    }

}

// A point kept in a dvar as "x y z", or undefined.
dn_counter_point( name )
{
    parts = strtok( getdvar( name ), " " );

    if ( parts.size < 3 )
        return undefined;

    return ( float( parts[0] ), float( parts[1] ), float( parts[2] ) );
}

// "set dn_ctr_mark 1": player 1's spot becomes point A, then B, then A again...
dn_counter_mark()
{
    p = get_players()[0].origin;
    name = "dn_ctr_a";

    if ( getdvar( "dn_ctr_next" ) == "b" )
        name = "dn_ctr_b";

    setdvar( name, p[0] + " " + p[1] + " " + p[2] );

    if ( name == "dn_ctr_a" )
        setdvar( "dn_ctr_next", "b" );
    else
        setdvar( "dn_ctr_next", "a" );

    iprintlnbold( "Counter point " + getsubstr( name, 7 ) + " set: " + scripts\zm\bfr::fr_vec_text( p ) );

    if ( isdefined( dn_counter_point( "dn_ctr_a" ) ) && isdefined( dn_counter_point( "dn_ctr_b" ) ) )
        dn_counter_zone();
}

// How far the counter's face is from its line, near each end on each side, so zombies going round can
// hug it: level.dn_ctr_face[end + side key]. Measured by a trace in from the open floor at waist height
// (the stools count: they have to clear those too).
dn_counter_faces()
{
    level.dn_ctr_face = [];
    ends = array( "lo", "hi" );
    sides = array( 1, -1 );

    for ( e = 0; e < 2; e++ )
    {
        d = level.dn_ctr_end_lo + 24;

        if ( ends[e] == "hi" )
            d = level.dn_ctr_end_hi - 24;

        for ( s = 0; s < 2; s++ )
        {
            p = level.dn_ctr_mid + level.dn_ctr_along * d + ( 0, 0, 30 );
            from = p + level.dn_ctr_back * ( sides[s] * 130 );
            trace = bullettrace( from, p, 0, undefined );
            face = 52;  // (not found: where the game's vaults start, about)

            if ( trace["fraction"] < 1 )
            {
                found = abs( vectordot( trace["position"] - p, level.dn_ctr_back ) );

                if ( found >= 16 && found <= 100 )
                    face = found;
            }

            level.dn_ctr_face[ends[e] + scripts\zm\bfr::dn_ctr_side_key( sides[s] )] = face;
        }
    }
}

// Zombies' goal (level.enemy_location_override_func, the one before passed on): one across the counter
// from the player it's after goes where dn_counter_plan says.
dn_counter_goal( zombie, enemy )
{
    goal = enemy.origin;

    if ( isdefined( level.dn_ctr_old_goal_func ) )
        goal = zombie [[ level.dn_ctr_old_goal_func ]]( zombie, enemy );

    if ( !isdefined( zombie ) || is_true( zombie.dn_ctr_vaulting ) || !scripts\zm\bfr::fr_is_normal_zombie( zombie ) )
        return goal;

    plan = scripts\zm\bfr::dn_counter_plan( zombie, enemy );

    if ( !isdefined( plan ) )
    {
        // (Stopped at one of the game's vaults with no plan: round the end it was sent to, for up to 3 s.)
        if ( isdefined( zombie.dn_ctr_force ) && gettime() - zombie.dn_ctr_force_time < 3000 && distance2d( zombie.origin, zombie.dn_ctr_force ) > 24 )
            return zombie.dn_ctr_force;

        zombie.dn_ctr_force = undefined;
        return goal;
    }

    zombie.dn_ctr_force = undefined;

    if ( plan.vault )
    {
        if ( !isdefined( zombie.dn_ctr_old_radius ) )
            zombie.dn_ctr_old_radius = zombie.goalradius;

        zombie.goalradius = 8;
        zombie.dn_ctr_time = gettime();
    }

    return plan.spot;
}

// The game's own counter vault, played at the inner vault's spot on side k.
dn_counter_vault( k, from )
{
    self endon( "death" );
    v = level.dn_ctr_vault[k];
    origin = v.origin;

    // (From where along the counter it stands: dn_counter_vault_origin.)
    if ( isdefined( from ) )
        origin = ( from[0], from[1], v.origin[2] );

    self.dn_ctr_vaulting = 1;
    state = "zm_traverse";
    alias = v.alias;

    if ( !is_true( self.has_legs ) )
    {
        state = "zm_traverse_crawl";
        alias = alias + "_crawl";
    }

    self.is_traversing = 1;
    self notify( "zombie_start_traverse" );
    self traversemode( "nogravity" );
    self traversemode( "noclip" );
    self animscripted( origin, ( 0, v.yaw, 0 ), state, alias );
    self maps\mp\animscripts\zm_shared::donotetracks( "traverse_anim" );
    self traversemode( "gravity" );
    self.is_traversing = 0;
    self notify( "zombie_end_traverse" );
    self maps\mp\animscripts\zm_run::needsupdate();

    wait 1;  // (clear of the counter before it can vault again)
    self.dn_ctr_vaulting = 0;
}

// No zombies until the boarded windows are being watched (dn_window_blockers: a second after the round
// logic starts, then a moment to look the windows over). Until then nothing stops a climb through the
// boards, and the first zombies of the game came through boarded windows in that gap. The game's own
// pause on spawning (as setup mode uses) is held until then; then they come as usual.
dn_hold_spawns()
{
    level endon( "end_game" );

    while ( !isdefined( level.flag ) || !isdefined( level.flag["spawn_zombies"] ) )
        wait 0.05;

    held = 0;

    while ( !is_true( level.dn_windows_ready ) )
    {
        if ( flag( "spawn_zombies" ) )
        {
            flag_clear( "spawn_zombies" );
            held = 1;
        }

        wait 0.05;
    }

    // (The climbs through boarded windows are cut the moment they're ready: dn_window_blockers.)
    wait 0.05;

    if ( held && !level.fr_setup_mode )
        flag_set( "spawn_zombies" );
}

// Each window's climbs (a start spot and an end spot), from either side: every climb the window itself
// names (the game keeps only the last of them, as its neg_start), and every other climb close by that
// goes through it (dn_climb_window), whatever its animation: the window's climb-in is a "mantle", but a
// jump down off the sill is a climb through it too.
dn_window_climbs( windows )
{
    for ( i = 0; i < windows.size; i++ )
    {
        w = windows[i];
        w.dn_links = [];

        if ( isdefined( w.neg_start ) && isdefined( w.neg_end ) )
            w.dn_links[0] = array( w.neg_start, w.neg_end );

        if ( !isdefined( w.target ) )
            continue;

        own = getnodearray( w.target, "targetname" );

        for ( j = 0; j < own.size; j++ )
        {
            a = own[j];

            if ( !isdefined( a.type ) || a.type != "Begin" || !isdefined( a.target ) )
                continue;

            b = getnode( a.target, "targetname" );

            if ( isdefined( b ) && !scripts\zm\bfr::dn_link_listed( a, b ) )
                w.dn_links[w.dn_links.size] = array( a, b );
        }
    }

    level.dn_window_links = 0;

    for ( i = 0; i < windows.size; i++ )
    {
        w = windows[i];

        if ( !isdefined( w.dn_mid ) )
            continue;

        nodes = getanynodearray( w.dn_mid, 200 );

        for ( j = 0; j < nodes.size; j++ )
        {
            a = nodes[j];

            if ( !isdefined( a ) || !isdefined( a.type ) || a.type != "Begin" || !isdefined( a.target ) )
                continue;

            b = getnode( a.target, "targetname" );

            // (Listed already: a window's own, or found from a window next to it.)
            if ( !isdefined( b ) || scripts\zm\bfr::dn_link_listed( a, b ) )
                continue;

            best = scripts\zm\bfr::dn_climb_window( a.origin, b.origin );

            if ( isdefined( best ) )
            {
                best.dn_links[best.dn_links.size] = array( a, b );
                level.dn_window_links++;
            }
        }

        wait 0.05;
    }
}

// Boards up: the window's climbs out. All torn down: back in.
dn_window_links( closed )
{
    if ( !isdefined( self.dn_links ) )
        return;

    for ( i = 0; i < self.dn_links.size; i++ )
    {
        a = self.dn_links[i][0];
        b = self.dn_links[i][1];

        if ( closed && nodesarelinked( a, b ) )
            unlinknodes( a, b );
        else if ( !closed && !nodesarelinked( a, b ) )
            linknodes( a, b );
    }
}

// An invisible perk-machine collision standing in the window's wall (thin side across it), from the
// ground outside to above the window. It only cuts the zombies' way through: it's not solid, so you
// never bump into it and bullets go through.
dn_window_blocker()
{
    a = undefined;
    b = undefined;

    if ( isdefined( self.neg_start ) && isdefined( self.neg_end ) )
    {
        a = self.neg_start.origin;
        b = self.neg_end.origin;
    }

    if ( isdefined( self.zbarrier ) )
        mid = self.zbarrier.origin;
    else if ( isdefined( a ) )
        mid = ( a + b ) * 0.5;
    else
        return 0;

    across = undefined;

    if ( isdefined( a ) )
    {
        d = ( b[0] - a[0], b[1] - a[1], 0 );
        len = length( d );

        if ( len > 1 )
        {
            // Through the window: the zombies' climb, from outside to in. The blocker sits on it,
            // where it passes the boards.
            across = vectornormalize( d );
            t = vectordot( ( mid[0] - a[0], mid[1] - a[1], 0 ), across );

            if ( t < 0 )
                t = 0;

            if ( t > len )
                t = len;

            mid = ( a[0] + across[0] * t, a[1] + across[1] * t, mid[2] );
        }
    }

    if ( !isdefined( across ) )
    {
        if ( !isdefined( self.zbarrier ) )
            return 0;

        across = anglestoforward( ( 0, self.zbarrier.angles[1], 0 ) );
    }

    // From the lowest ground (outside) to well above the window.
    zs = array( mid[2], self.origin[2] );

    if ( isdefined( a ) )
    {
        zs[zs.size] = a[2];
        zs[zs.size] = b[2];
    }

    low = zs[0];
    high = zs[0];

    for ( i = 1; i < zs.size; i++ )
    {
        if ( zs[i] < low )
            low = zs[i];

        if ( zs[i] > high )
            high = zs[i];
    }

    low = low - 4;
    high = high + 80;
    self.dn_mid = mid;
    self.dn_across = across;
    self.dn_low = low;
    self.dn_high = high;

    // The collision's thinnest side goes across the wall.
    facing = vectortoangles( across );
    yaw = facing[1];
    size = dn_collision_size();
    ang = ( 0, yaw, 0 );

    if ( size[1] < size[0] && size[1] <= size[2] )
        ang = ( 0, yaw + 90, 0 );
    else if ( size[2] < size[0] && size[2] < size[1] )
        ang = ( 90, yaw, 0 );

    self.dn_blockers = [];
    z = low;

    for ( n = 0; n < 4 && z < high; n++ )
    {
        piece = spawn( "script_model", ( mid[0], mid[1], z ), 1 );
        piece.angles = ang;
        piece setmodel( "zm_collision_perks1" );
        amin = piece getabsmins();
        amax = piece getabsmaxs();
        piece.origin = piece.origin + ( mid[0] - ( amin[0] + amax[0] ) * 0.5, mid[1] - ( amin[1] + amax[1] ) * 0.5, z - amin[2] );
        piece.script_noteworthy = "clip";
        piece.pc_no_move = 1;
        piece disconnectpaths();
        piece notsolid();
        self.dn_blockers[self.dn_blockers.size] = piece;

        tall = amax[2] - amin[2];

        if ( tall < 8 )
            break;

        z = z + tall - 2;
    }

    self.dn_closed = 1;
    return self.dn_blockers.size > 0;
}

// Boards up: the way through is cut. All torn down: open again.
dn_window_paths( closed )
{
    for ( i = 0; i < self.dn_blockers.size; i++ )
    {
        piece = self.dn_blockers[i];

        if ( closed )
        {
            piece solid();
            piece disconnectpaths();
            piece notsolid();
        }
        else
            piece connectpaths();
    }

    self dn_window_links( closed );
    self.dn_closed = closed;
}

// zm_collision_perks1's own size (x, y, z).
dn_collision_size()
{
    if ( !isdefined( level.dn_col_size ) )
    {
        t = spawn( "script_model", ( 0, 0, -10000 ) );
        t.angles = ( 0, 0, 0 );
        t setmodel( "zm_collision_perks1" );
        level.dn_col_size = t getmaxs() - t getmins();
        t delete();
    }

    return level.dn_col_size;
}

// (Moved here from BFR.gsc, 2026-12-04.)
dn_four_bar( centre, width, dir )
{
    out = ( 0 - dir[1], dir[0], 0 );

    if ( vectordot( ( level.dw_middle[0], level.dw_middle[1], centre[2] ) - centre, out ) > 0 )
        out = out * -1;

    angles = vectortoangles( out );

    // (2026-11-17, the user: real barriers.) One of the map's own windows in the doorway, as the
    // Garage's front door has: the game's own boards, tear and rebuild. The wall's thickness traced in
    // from outside beside the doorway, as gr_make_barricade does. Its boards only if none is spare.
    side = anglestoright( angles );
    c = centre + ( 0, 0, 40 );
    thick = undefined;

    for ( k = -1; k <= 1; k += 2 )
    {
        p = c + side * ( k * ( width * 0.5 + 12 ) );
        tr = bullettrace( p + out * 64, p - out * 4, 0, undefined );
        d = vectordot( tr["position"] - centre, out );

        if ( tr["fraction"] > 0.01 && tr["fraction"] < 1 && d >= 1 && d <= 40 && ( !isdefined( thick ) || d < thick ) )
            thick = d;
    }

    if ( !isdefined( thick ) )
        thick = 8;

    real = scripts\zm\bfr::gr_real_window( centre, angles[1], centre[2] + 63, thick );

    if ( isdefined( real ) )
    {
        real.gr_real_walk = 1;
        real.inside = centre;
        real.out = out;
        real.yaw = angles[1];
        real.thick = thick;
        return real;
    }

    // (The boards' middle, up from the floor: 55 sat too low in the doorway, the user said.)
    return scripts\zm\bfr::gr_make_barricade( centre, angles[1], width * 0.5, centre[2] + 63, centre[2] );
}
