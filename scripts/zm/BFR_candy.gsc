// BFR: the Candy Shop room (Buried). Its own script, moved out of BFR.gsc (2026-12-04) as that was at
// the game's limit for text and names in one script. The code is as it was there. BFR.gsc's
// fr_register_challenges still registers the room and reaches cs_init with getfunction; this script
// calls BFR's shared functions by their full path (scripts\zm\bfr::...). No main() or init() here:
// everything runs from the room's init_func / main_func, as before.
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\gametypes_zm\_hud_util;

cs_init()
{
    // ============================ CANDY SHOP SETTINGS ============================
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo
    level.fr_no_boss_rounds = 1;     // 1 = no boss rounds (Buried has none anyway)
    level.fr_no_permaperks  = 1;     // 1 = no permaperks at all during the run (and none earned mid-run)
    level.cs_candy_cost     = 1000;  // candy at the counter: buy as many as you like, one in hand at a time
    level.cs_buy_reach      = 96;    // claymores: size of the buy area (about 4 feet out from the wall)
    level.cs_ds_revive_reach = 150;  // Double Side: how far apart you can be to revive through the middle window
    level.cs_ds_wall_reach   = 80;   // Double Side: how close to the middle wall you both need to be
    level.cs_ds_near_reach   = 80;   // Double Side: how close you need to be to revive someone on your own side

    // ---- Paste the lines from setup mode here ----
    // The M14 wall-buy.
    level.cs_wall_origin = ( 427, -292, 66 );
    level.cs_wall_yaw    = -90;
    // The Olympia's wall-buy, in the other room.
    level.cs_olympia_origin = ( 491, -511, 67 );
    level.cs_olympia_yaw    = -90;
    // One spawn per player (each game shuffles who gets which). Unset ones stand next to the others.
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.pc_spawn_origins[0] = ( 705, 22, 9 );    level.pc_spawn_yaws[0] = 90;
    level.pc_spawn_origins[1] = ( 555, -667, 9 );  level.pc_spawn_yaws[1] = 47;
    level.pc_spawn_origins[2] = ( 536, -435, 9 );  level.pc_spawn_yaws[2] = 323;
    level.pc_spawn_origins[3] = ( 773, -226, 9 );  level.pc_spawn_yaws[3] = 178;
    // Solid player walls: each is a straight wall between two floor points; zombies pass through, players can't.
    level.tb_barriers = [];
    level.tb_barriers[0] = array( ( 426, -395, 166 ), ( 427, -380, 168 ) );
    level.tb_barriers[1] = array( ( 459, -376, 168 ), ( 457, -404, 162 ) );
    level.tb_barriers[2] = array( ( 496, -479, 162 ), ( 509, -793, 163 ) );
    level.tb_barriers[3] = array( ( 815, -244, 128 ), ( 816, -203, 128 ) );
    level.tb_barriers[4] = array( ( 840, -459, 17 ), ( 845, -419, 22 ) );    // the doorway with the copied door
    level.tb_barriers[5] = array( ( 839, -291, 8 ), ( 844, -337, 8 ) );
    // Zombie walls: walls from the list above that stop zombies too (Prone + ADS + Melee next to one in
    // setup mode). Zombies path around them.
    level.cs_zombie_walls = [];
    level.cs_zombie_walls[0] = array( ( 840, -459, 17 ), ( 845, -419, 22 ) );  // wall 4: the copied door's doorway
    // Moved objects: original spot, new spot, facing (then tilt: pitch, roll).
    level.pc_moves = [];
    // Copied objects: model, spot, facing (then tilt: pitch, roll). Just looks: put a wall across to block.
    level.pc_copies = [];
    level.pc_copies[0] = array( "p6_zm_bu_wood_door_bare", ( 828, -470, 5 ), -90, 0, 0 );  // in wall 4's doorway
    // Copies taken out: any copy whose model name has one of these words (also cleared from this
    // session's saved copies).
    level.pc_removed_copy_models = array( "door_blue" );  // the stray blue door
    // Walls taken out (also cleared from this session's saved walls).
    level.cs_removed_walls = [];
    level.cs_removed_walls[0] = array( ( 804, -579, 131 ), ( 804, -504, 128 ) );  // upstairs
    level.cs_removed_walls[1] = array( ( 806, -251, 130 ), ( 803, -197, 129 ) );  // upstairs

    // ---- Zones: picked in the menu (the top of Challenge). Each starts from the lines above. ----
    // All three have both floors open: they keep only the upstairs walls (0-2; Both Sides not even those,
    // its balcony is open), with no copied door or zombie wall, and have their own spawns (set in each
    // zone's setup mode).
    if ( level.fr_zone > 0 )
    {
        level.tb_barriers = array( level.tb_barriers[0], level.tb_barriers[1], level.tb_barriers[2] );
        level.cs_zombie_walls = [];
        level.pc_copies = [];
        level.pc_spawn_origins = [];
        level.pc_spawn_yaws = [];
    }

    // Zone B's player spawns and its middle line (no zombies spawn on the M14 side of it).
    zone_b_points = array( ( 563, -672, 9 ), ( 567, -675, 147 ), ( 1107, -556, 92 ), ( 577, -439, 9 ) );
    zone_b_line = array( ( 678, -362, 8 ), ( 789, -363, 8 ) );

    // Zone A: the M14 side, both floors. A wall and doors across the middle close off the Olympia side
    // (zombies can't get through either, and none spawn on that side).
    if ( level.fr_zone == 1 )
    {
        level.pc_spawn_origins[0] = ( 705, 23, 9 );     level.pc_spawn_yaws[0] = 90;
        level.pc_spawn_origins[1] = ( 470, -329, 153 ); level.pc_spawn_yaws[1] = 40;
        level.pc_spawn_origins[2] = ( 1004, -323, 13 ); level.pc_spawn_yaws[2] = 177;
        level.pc_spawn_origins[3] = ( 463, -4, 9 );     level.pc_spawn_yaws[3] = 318;
        level.tb_barriers[3] = array( ( 840, -459, 17 ), ( 845, -419, 22 ) );  // the doorway by the game's claymores
        level.tb_barriers[4] = array( ( 785, -400, 8 ), ( 678, -403, 8 ) );    // the middle
        level.cs_zombie_walls[0] = level.tb_barriers[3];
        level.cs_zombie_walls[1] = level.tb_barriers[4];
        level.pc_copies[0] = array( "p6_zm_bu_wood_door_bare", ( 676, -382, 7 ), -179, 0, 0 );  // the middle doors
        level.pc_copies[1] = array( "p6_zm_bu_wood_door_bare", ( 795, -381, 7 ), 0, 0, 0 );   // same height as the other
        // Claymores on this side (where the grenades first went); the game's own are on the Olympia side.
        level.cs_claymore_origin = ( 1089, -325, 63 );
        level.cs_claymore_yaw    = 90;
        level.cs_hide_game_claymores = 1;
        // Zombies come from this side's own downstairs and upstairs windows only: none from the far
        // side of this line (even upstairs, where they could walk round), and none over the toy store's
        // roof.
        level.cs_spawn_line = level.tb_barriers[4];
        level.cs_spawn_side_too = 1;
        level.cs_no_toy_roof = 1;
        // And from outside, only the street's ground spawns by the saloon (they jump up through the hole
        // in the wall upstairs): on the candy shop's side of the debris, none over by the courthouse.
        level.cs_outside_spawns = 1;
        level.cs_saloon_only = 1;
    }

    // Zones off: Zone A's middle wall and doors, and a stray door, were set up here first: they're
    // taken out of this session's saved spots too.
    if ( level.fr_zone == 0 )
    {
        level.cs_removed_walls[2] = array( ( 785, -400, 8 ), ( 678, -403, 8 ) );  // Zone A's middle wall
        level.cs_removed_copy_spots = array( ( 674, -382, 7 ), ( 793, -381, 1 ), ( 600, -112, 20 ) );  // its doors, the stray door
        // The door by the game's claymores was moved from here to make Zone A's doors: it's put back in
        // this session's saved copies too.
        level.cs_restored_copies = array( level.pc_copies[0] );
        // The open doorway with wall 5 (players can't cross, zombies can): a low railing across it shows
        // that (cs_doorway_railing).
        level.cs_doorway_rail_line = array( ( 839, -291, 8 ), ( 844, -337, 8 ) );
        // While everyone's on the M14 side of the middle (the Double Side window's wall), the Olympia
        // side's spawns come up a fifth as often (the game itself uses none of them until you cross).
        level.cs_m14_side_line = zone_b_line;
        level.cs_m14_side_weight = 5;
    }

    // Zone B: the Olympia side, both floors. The same doors across the middle, with the walls on the
    // M14 side of them (zombies can't get through either, and none spawn on that side).
    if ( level.fr_zone == 2 )
    {
        level.pc_spawn_origins[0] = zone_b_points[0];  level.pc_spawn_yaws[0] = 43;
        level.pc_spawn_origins[1] = zone_b_points[1];  level.pc_spawn_yaws[1] = 48;
        level.pc_spawn_origins[2] = zone_b_points[2];  level.pc_spawn_yaws[2] = 159;
        level.pc_spawn_origins[3] = zone_b_points[3];  level.pc_spawn_yaws[3] = 311;
        level.tb_barriers[3] = zone_b_line;                                    // the middle
        level.tb_barriers[4] = array( ( 869, -356, 8 ), ( 1065, -358, 14 ) ); // the back room, across
        level.cs_zombie_walls[0] = level.tb_barriers[3];
        level.cs_zombie_walls[1] = level.tb_barriers[4];
        level.pc_copies[0] = array( "p6_zm_bu_wood_door_bare", ( 676, -382, 7 ), -179, 0, 0 );  // the middle doors (Zone A's)
        level.pc_copies[1] = array( "p6_zm_bu_wood_door_bare", ( 795, -381, 7 ), 0, 0, 0 );
        // No zombies spawn on the M14 side of this line (the Olympia is on this zone's side), even
        // upstairs where they could walk round.
        level.cs_spawn_line = level.tb_barriers[3];
        level.cs_spawn_keep_point = level.cs_olympia_origin;
        level.cs_spawn_side_too = 1;
        // And from outside, like Zone A: only the street's ground spawns by the saloon.
        level.cs_outside_spawns = 1;
        level.cs_saloon_only = 1;
    }

    // Both Sides: the whole building, both floors, and the balcony upstairs.
    if ( level.fr_zone == 3 )
    {
        level.pc_spawn_origins[0] = ( 473, -2, 9 );      level.pc_spawn_yaws[0] = 326;
        level.pc_spawn_origins[1] = ( 550, -670, 9 );    level.pc_spawn_yaws[1] = 49;
        level.pc_spawn_origins[2] = ( 459, -335, 154 );  level.pc_spawn_yaws[2] = 44;
        level.pc_spawn_origins[3] = ( 553, -694, 151 );  level.pc_spawn_yaws[3] = 47;
        // The balcony is open: none of the upstairs walls (0-2) that kept players off it, and they're
        // taken out of this session's saved walls too.
        for ( i = 0; i < 3; i++ )
            level.cs_removed_walls[level.cs_removed_walls.size] = level.tb_barriers[i];

        level.tb_barriers = [];
        // The balcony's own walls.
        level.tb_barriers[0] = array( ( 375, -353, -23 ), ( 376, -885, -13 ) );
        level.tb_barriers[1] = array( ( 439, -273, 144 ), ( 343, -592, -30 ) );
        level.tb_barriers[2] = array( ( 410, -863, -4 ), ( 622, -869, -18 ) );
        level.tb_barriers[3] = array( ( 648, -846, -20 ), ( 653, -751, -23 ) );
        // They were set from the balcony by aiming down at the street: a wall with an end below the first
        // floor starts just under the balcony's floor instead, so it doesn't reach down past the first
        // floor (tb_build_barrier).
        level.tb_raise_below_z = 0;    // an end below this (the street; the first floor is about 8) ...
        level.tb_raise_to_z    = 136;  // ... and the wall starts here (the balcony's floor is about 144)
    }

    // Double Side: Zones A and B together, split between them: the middle doors with a thin wall right
    // in their line (cs_build_thin_walls: it doesn't stick out on either side), and Zone B's wall
    // across the back room (players only: zombies come through it). Co-op players spawn on both sides: two
    // and two, or two and one with three, or as picked in the menu's Player Sides (cs_double_side_order,
    // level.fr_side_names: the settings' values, by number). Teammates can revive each other
    // through the middle window (cs_double_side_revives). Claymores on both sides: Zone A's on the M14
    // side, the game's own on the Olympia side.
    if ( level.fr_zone == 4 )
    {
        // Slots 0 and 1: the M14 side. 2 and 3: the Olympia side.
        level.pc_spawn_origins[0] = ( 705, 23, 9 );    level.pc_spawn_yaws[0] = 90;
        level.pc_spawn_origins[1] = ( 463, -4, 9 );    level.pc_spawn_yaws[1] = 318;
        level.pc_spawn_origins[2] = zone_b_points[0];  level.pc_spawn_yaws[2] = 43;
        level.pc_spawn_origins[3] = zone_b_points[3];  level.pc_spawn_yaws[3] = 311;
        level.tb_barriers[3] = array( ( 869, -356, 8 ), ( 1065, -358, 14 ) );  // the back room, across (players only: zombies come through)
        // Built thin like the middle (cs_use_thin_walls), so you don't catch on it buying claymores, and
        // pushed this far toward the Olympia side so you get right up to its line on the M14 side.
        // Players only: zombies walk through it.
        level.cs_thin_wall_list = array( level.tb_barriers[3] );
        level.cs_thin_wall_push = 15;
        level.cs_thin_players_only = 1;
        // The middle: a window across the doorway (678 to 785), one of these (Prone + Use in setup mode
        // goes to the next; the one picked stays for the session). Each: its name, then its pieces:
        // model, spot, facing. Sized from the models themselves (width x height).
        level.cs_window_options = [];
        level.cs_window_options[0] = array( "one factory window (123 x 101)", array( array( "p6_zm_bu_factory_window", ( 674, -382, 8 ), 0 ) ) );
        level.cs_window_options[1] = array( "two courthouse windows (50 x 94)", array( array( "p6_zm_bu_window_court_01_trans", ( 706, -382, 8 ), 0 ), array( "p6_zm_bu_window_court_01_trans", ( 757, -382, 8 ), 0 ) ) );
        level.cs_window_options[2] = array( "two wooden house windows (58 x 86)", array( array( "p6_zm_bu_window_wood_01_trans", ( 702, -382, 14 ), 0 ), array( "p6_zm_bu_window_wood_01_trans", ( 761, -382, 14 ), 0 ) ) );
        level.cs_window_options[3] = array( "two half factory windows (64 x 101)", array( array( "p6_zm_bu_factory_window_half", ( 668, -382, 8 ), 0 ), array( "p6_zm_bu_factory_window_half", ( 732, -382, 8 ), 0 ) ) );
        level.cs_window_options[4] = array( "two manor windows (52 x 94)", array( array( "p6_zm_bu_window_manor_01_trans", ( 705, -382, 21 ), 0 ), array( "p6_zm_bu_window_manor_01_trans", ( 758, -382, 21 ), 0 ) ) );
        level.cs_window_option = 0;  // the one used (0 = the factory window)

        if ( getdvar( "cs_window_option" ) != "" )
            level.cs_window_option = int( getdvar( "cs_window_option" ) ) % level.cs_window_options.size;

        for ( i = 0; i < level.cs_window_options.size; i++ )
        {
            pieces = level.cs_window_options[i][1];

            for ( k = 0; k < pieces.size; k++ )
                precachemodel( pieces[k][0] );
        }

        level.cs_dt_func = ::cs_next_window;
        level.cs_controls = "Prone + Melee = M14 where you aim     Stand + Melee = Olympia where you aim     Crouch + Melee = spawn here (players 1-4)     Prone + Use = next middle window";
        // Zone A's doors and the windows and frames copied here before are taken out of this session's
        // saved copies (the window is put up by cs_window_up, not as a copy).
        level.pc_removed_copy_models = array( "door_blue", "door_bare", "candy_shop_window", "wood_window_frame", "factory_window", "window_court", "window_wood", "window_manor" );
        level.cs_removed_copy_spots = array( ( 731, -382, 8 ) );  // the single window that was here first
        // And a thin wall in its line, from one side of the doorway to the other (you see through it).
        level.cs_thin_walls = array( array( ( 678, -382, 8 ), ( 785, -382, 8 ) ) );
        // Everyone has perma Quick Revive (revives take half as long: fr_pers_revive_active).
        level.fr_perma_revive_all = 1;
        level.cs_claymore_origin = ( 1089, -325, 63 );
        level.cs_claymore_yaw    = 90;
        level.cs_double_side = 1;
        level.fr_side_names = array( "Random", "M14 Side", "Olympia Side" );
        // Zombies over the toy store's roof as Zone B has them: only ones coming in on the Olympia side
        // of Zone B's middle line (its top window), measured from Zone B's first spawn (cs_toy_roof_ok).
        level.cs_toy_roof_side = array( zone_b_line, zone_b_points[0] );
        level.cs_revive_line = level.cs_thin_walls[0];
    }

    // Both Sides (both floors), Double Side and zones off: both sides' windows, and from outside only the street's ground
    // spawns by the saloon (up through the hole upstairs), like Zones A and B. None over the toy store's
    // roof (Double Side: only the Olympia side's, level.cs_toy_roof_side).
    if ( level.fr_zone == 0 || level.fr_zone >= 3 )
    {
        if ( !isdefined( level.cs_toy_roof_side ) )
            level.cs_no_toy_roof = 1;

        level.cs_outside_spawns = 1;
        level.cs_saloon_only = 1;
    }
    // ==============================================================================

    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;

    // Setup mode saves this session's spots in dvars: pc_spawn_cs, cs_barriers, ... (a zone adds _z1,
    // _z2 or _z3, so each zone keeps its own).
    level.cs_zone_sfx = "";

    if ( level.fr_zone > 0 )
        level.cs_zone_sfx = "_z" + level.fr_zone;

    level.pc_dvar_suffix = "_cs" + level.cs_zone_sfx;
    level.fr_barrier_dvar = "cs_barriers" + level.cs_zone_sfx;
    level.cs_zombie_dvar = "cs_zombie_walls" + level.cs_zone_sfx;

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

    captured = scripts\zm\bfr::fr_parse_dvar( "cs_wall" );

    if ( isdefined( captured ) )
    {
        level.cs_wall_origin = captured.origin;
        level.cs_wall_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "cs_olympia" );

    // An Olympia moved by accident in setup mode (by the counter): ignored, and cleared from this session.
    if ( isdefined( captured ) && distance( captured.origin, ( 814, -387, 49 ) ) < 4 )
    {
        captured = undefined;
        setdvar( "cs_olympia", "" );
    }

    if ( isdefined( captured ) )
    {
        level.cs_olympia_origin = captured.origin;
        level.cs_olympia_yaw = captured.yaw;
    }

    // Default (no zone): no Olympia, just the M14 and the claymores (the start points go down with it).
    if ( level.fr_zone == 0 )
        level.cs_olympia_origin = undefined;

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.fr_barrier_dvar ) );

    if ( isdefined( captured_walls ) )
        level.tb_barriers = captured_walls;

    scripts\zm\bfr::cs_drop_removed_walls( isdefined( captured_walls ) );

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.cs_zombie_dvar ) );

    if ( isdefined( captured_walls ) )
        level.cs_zombie_walls = captured_walls;

    captured_copies = scripts\zm\bfr::pc_parse_copies( getdvar( scripts\zm\bfr::pc_dvar( "pc_copies" ) ) );

    if ( isdefined( captured_copies ) )
        level.pc_copies = captured_copies;

    scripts\zm\bfr::pc_drop_removed_copies( isdefined( captured_copies ) );
    scripts\zm\bfr::cs_drop_removed_copy_spots( isdefined( captured_copies ) );
    scripts\zm\bfr::cs_restore_copies( isdefined( captured_copies ) );

    for ( i = 0; i < level.pc_copies.size; i++ )
        precachemodel( level.pc_copies[i][0] );

    captured_moves = scripts\zm\bfr::pc_parse_moves( getdvar( scripts\zm\bfr::pc_dvar( "pc_moves" ) ) );

    if ( isdefined( captured_moves ) )
        level.pc_moves = captured_moves;

    // The M14 is the challenge's own wall-buy (the core script puts it up).
    level.fr_wall_origin = level.cs_wall_origin;
    level.fr_wall_yaw = level.cs_wall_yaw;
    level.fr_spawn_origin = level.pc_spawn_origins[0];
    level.fr_spawn_yaw = level.pc_spawn_yaws[0];

    // Claymores to buy: they count like grenades for the default start round (fr_auto_round), and
    // players start with 1500 points: a gun and the claymores (fr_starting_points).
    level.fr_has_grenades = 1;
    level.fr_has_claymores = 1;

    // Start points: the map's own buys in the room besides the wall-buys this mod puts up: the game's own
    // claymores unless the zone hides them (fr_room_points_setup counts one of each kind; the candy
    // doesn't count).
    level.fr_room_map_buys = [];

    if ( !is_true( level.cs_hide_game_claymores ) )
        level.fr_room_map_buys[level.fr_room_map_buys.size] = "claymore_zm";

    // The walls stand on the floor where you set them, nothing below it (a wall set on the stairs
    // would otherwise reach down into the first floor).
    level.tb_walls_from_floor = 1;

    // The zombie walls the corridor's code builds: the walls marked to stop zombies.
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();
    cs_use_thin_walls();

    // Setup mode until the M14 and player 1's spawn are set (or "set cs_setup 1"). A zone with no spawns
    // of its own yet starts in setup mode.
    level.fr_setup_mode = !isdefined( level.fr_wall_origin ) || !isdefined( level.fr_spawn_origin ) || getdvar( "cs_setup" ) == "1";
    level.fr_spawn_func = scripts\zm\bfr::cs_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );  // the collision perk machines use (stops zombies too)
    scripts\zm\bfr::fr_precache_wall_weapon( "rottweil72_zm" );

    if ( isdefined( level.cs_claymore_origin ) )
        scripts\zm\bfr::fr_precache_wall_weapon( "claymore_zm" );

    if ( is_true( level.cs_double_side ) )
    {
        level thread scripts\zm\bfr::cs_double_side_revives();
        level thread cs_ds_goal_on();
    }

    if ( isdefined( level.cs_window_options ) )
        level thread cs_window_up();

    if ( isdefined( level.cs_thin_walls ) )
    {
        precachemodel( "collision_wall_64x64x10_standard" );
        precachemodel( "collision_player_wall_64x64x10" );  // (a players-only one: level.cs_thin_players_only)
        level thread scripts\zm\bfr::cs_build_thin_walls();
    }

    if ( isdefined( level.cs_doorway_rail_line ) )
    {
        precachemodel( "p6_zm_bu_candy_store_railing_short" );
        precachemodel( "p6_zm_bu_candy_store_railing_long" );
        precachemodel( "p6_zm_bu_candy_store_railing_pole" );

        // Zombies vault the railing like the Yellow House's fence (the same settings).
        level.dw_middle = scripts\zm\bfr::dw_spawns_middle();  // (inside the store: the railing's "in" side)
        level.dw_open_walls = [];              // (the railing's line, once it's measured)
        level.dw_vault_from = 50;   // zombies start the vault this far out from the railing
        level.dw_vault_centre = 1;  // and walk to its middle first, vaulting only from there
        level.dw_vault_one = 1;     // and all with the one take that lands them furthest in
        level thread cs_doorway_railing();
        level thread scripts\zm\bfr::dw_vault_watch();
    }

    level thread cs_widen_claymores();
    level thread cs_spawn_claymores();
    level thread cs_spawn_filter();
    level thread scripts\zm\bfr::cs_spawn_olympia();
    level thread cs_candy_shop();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_moves();
    level thread scripts\zm\bfr::pc_open_moved_doors();
    level thread scripts\zm\bfr::pc_apply_copies();
    flag_set( "fr_challenge_ready" );
}

// A low railing across an open doorway whose player wall zombies still come through
// (level.cs_doorway_rail_line, the wall's two points): the candy shop's own short railing (40 wide,
// 36 high) between two of its posts, so it shows you can't go through, and zombies vault it like the
// Yellow House's fence (dw_vault_watch: its line is level.dw_open_walls). The railing itself is just
// looks: the wall does the stopping. Squared to the doorway (the wall's line turned to the nearest
// quarter turn: the store's walls run along the map's axes) and centred in its frame, measured the
// way the Yellow House's front door is (nk_door_frame), the posts against the frame's sides. No frame
// found: on the wall's middle, the posts at its ends. Only while that wall is still one of the walls.
cs_doorway_railing()
{
    wait 0.05;

    wall = level.cs_doorway_rail_line;

    if ( scripts\zm\bfr::cs_wall_in_list( wall, level.tb_barriers ) < 0 )
        return;

    a = wall[0];
    b = wall[1];
    flat = ( b[0] - a[0], b[1] - a[1], 0 );
    half = length( flat ) / 2;

    if ( half < 4 )
        return;

    // Squared: along whichever of the map's axes the line mostly runs.
    if ( abs( flat[0] ) >= abs( flat[1] ) )
        dir = ( flat[0] / abs( flat[0] ), 0, 0 );
    else
        dir = ( 0, flat[1] / abs( flat[1] ), 0 );

    mid = ( ( a[0] + b[0] ) / 2, ( a[1] + b[1] ) / 2, ( a[2] + b[2] ) / 2 );

    // The floor right there.
    trace = bullettrace( mid + ( 0, 0, 24 ), mid - ( 0, 0, 48 ), 0, undefined );

    if ( trace["fraction"] < 1 )
        mid = trace["position"];

    // Centred in the frame.
    centre = mid;
    width = half * 2;
    f = scripts\zm\bfr::cs_doorway_frame( mid, dir );

    if ( isdefined( f ) )
    {
        centre = ( f.centre[0], f.centre[1], mid[2] );
        width = f.width;
        level.cs_rail_text = "doorway railing: frame " + int( width ) + " wide, " + int( f.depth ) + " from the wall's line";
    }
    else
        level.cs_rail_text = "doorway railing: frame NOT FOUND (on the wall's line)";

    scripts\zm\bfr::cs_setup_hud_update_all();

    // Zombies vault across the railing's line.
    level.dw_open_walls = array( array( centre - dir * ( width / 2 ), centre + dir * ( width / 2 ) ) );

    // Posts (7 wide) against each side of the frame.
    post_a = centre + dir * ( width / 2 - 3.6 );
    post_b = centre - dir * ( width / 2 - 3.6 );
    facing = vectortoangles( dir );
    angles = ( 0, facing[1], 0 );

    // Between them, rails that run into the posts (no gaps): the long railing (68 wide, 5 rods 12
    // apart, its rods' middle 2 off its own), set half a rod over so four rods stand evenly in the
    // middle (6 and 18 either side), its ends in a post and in the frame, the fifth rod in the frame.
    // That fits an opening 53 to 70 wide. Otherwise the short one (40 wide, 3 rods), in the middle.
    rail = "p6_zm_bu_candy_store_railing_short";
    rail_at = centre;

    if ( width >= 53 && width <= 70 )
    {
        rail = "p6_zm_bu_candy_store_railing_long";
        rail_at = centre + dir * 3.8;
        level.cs_rail_text = level.cs_rail_text + ", long railing (4 rods)";
    }
    else
        level.cs_rail_text = level.cs_rail_text + ", short railing";

    scripts\zm\bfr::cs_setup_hud_update_all();
    pieces = array( array( rail, rail_at ), array( "p6_zm_bu_candy_store_railing_pole", post_a ), array( "p6_zm_bu_candy_store_railing_pole", post_b ) );

    for ( i = 0; i < pieces.size; i++ )
    {
        piece = spawn( "script_model", pieces[i][1] );
        piece.angles = angles;
        piece setmodel( pieces[i][0] );
    }
}

// Walls in level.cs_thin_wall_list: built as thin walls (10 thick, they stop zombies too) instead of
// the 32-thick player blocks and the zombie collision (which reaches further out). Setup mode keeps
// the usual ones.
cs_use_thin_walls()
{
    if ( !isdefined( level.cs_thin_wall_list ) )
        return;

    if ( !isdefined( level.cs_thin_walls ) )
        level.cs_thin_walls = [];

    for ( i = 0; i < level.tb_barriers.size; i++ )
    {
        if ( scripts\zm\bfr::cs_wall_in_list( level.tb_barriers[i], level.cs_thin_wall_list ) >= 0 )
        {
            wall = level.tb_barriers[i];
            push = 0;

            if ( isdefined( level.cs_thin_wall_push ) )
                push = level.cs_thin_wall_push;

            level.cs_thin_walls[level.cs_thin_walls.size] = array( wall[0], wall[1], push, is_true( level.cs_thin_players_only ) );
        }
    }

    kept = [];

    for ( i = 0; i < level.pc_zombie_walls.size; i++ )
    {
        if ( scripts\zm\bfr::cs_wall_in_list( level.pc_zombie_walls[i], level.cs_thin_wall_list ) < 0 )
            kept[kept.size] = level.pc_zombie_walls[i];
    }

    level.pc_zombie_walls = kept;
}

// Double Side's middle window (level.cs_window_options[level.cs_window_option]), put up as the map loads.
cs_window_up()
{
    wait 0.05;

    if ( isdefined( level.cs_window_ents ) )
    {
        for ( i = 0; i < level.cs_window_ents.size; i++ )
            level.cs_window_ents[i] delete();
    }

    level.cs_window_ents = [];
    pieces = level.cs_window_options[level.cs_window_option][1];

    for ( i = 0; i < pieces.size; i++ )
    {
        e = spawn( "script_model", pieces[i][1] );
        e.angles = ( 0, pieces[i][2], 0 );
        e setmodel( pieces[i][0] );
        e.pc_no_move = 1;
        level.cs_window_ents[i] = e;
    }
}

// Setup mode, Prone + Use (Double Side): the next window option in the middle doorway (kept for the
// session: restarts use it too).
cs_next_window()
{
    level.cs_window_option = ( level.cs_window_option + 1 ) % level.cs_window_options.size;
    setdvar( "cs_window_option", "" + level.cs_window_option );
    level thread cs_window_up();
    self iprintlnbold( "Window " + ( level.cs_window_option + 1 ) + " of " + level.cs_window_options.size + ": " + level.cs_window_options[level.cs_window_option][0] );
}

// ------------------------------------------------------------------
//  Wall-buys
// ------------------------------------------------------------------

// The claymore wall-buy can be bought from further away: its buy area grows to level.cs_buy_reach.
cs_widen_claymores()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    while ( !isdefined( level._spawned_wallbuys ) )
        wait 0.05;

    found = 0;

    for ( i = 0; i < level._spawned_wallbuys.size; i++ )
    {
        w = level._spawned_wallbuys[i];

        if ( !isdefined( w.zombie_weapon_upgrade ) || w.zombie_weapon_upgrade != "claymore_zm" || !isdefined( w.trigger_stub ) )
            continue;

        stub = w.trigger_stub;
        maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( stub );
        found++;

        // A zone where they're on the closed-off side: gone (the zone has its own).
        if ( is_true( level.cs_hide_game_claymores ) )
            continue;

        stub.origin = w.origin;
        stub.script_length = max( stub.script_length, level.cs_buy_reach );
        stub.script_width = max( stub.script_width, level.cs_buy_reach );
        stub.script_height = max( stub.script_height, level.cs_buy_reach );
        stub.radius = undefined;
        maps\mp\zombies\_zm_unitrigger::register_static_unitrigger( stub, maps\mp\zombies\_zm_weap_claymore::buy_claymores );

        if ( found == 1 )
            level.cs_claymore_text = "claymores: bigger buy area at " + scripts\zm\bfr::fr_vec_text( w.origin );
    }

    if ( !found && !isdefined( level.cs_claymore_origin ) )
        level.cs_claymore_text = "claymores: no claymore wall-buy found";

    scripts\zm\bfr::cs_setup_hud_update_all();
}

// A zone's own claymores: a wall-buy like the game's (its chalk, its buy and prompt), with the same
// bigger buy area.
cs_spawn_claymores()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    if ( !isdefined( level.cs_claymore_origin ) )
        return;

    scripts\zm\bfr::fr_spawn_wallbuy( level.cs_claymore_origin, level.cs_claymore_yaw, "claymore_zm", "claymores", undefined, 1, level.cs_buy_reach );
    stub = level.fr_wallbuys["claymores"].stub;
    maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( stub );
    stub.targetname = "claymore_purchase";
    stub.prompt_and_visibility_func = maps\mp\zombies\_zm_weap_claymore::claymore_unitrigger_update_prompt;
    maps\mp\zombies\_zm_unitrigger::register_static_unitrigger( stub, maps\mp\zombies\_zm_weap_claymore::buy_claymores );
    level.cs_claymore_text = "claymores: this zone's at " + scripts\zm\bfr::fr_vec_text( level.cs_claymore_origin );
    scripts\zm\bfr::cs_setup_hud_update_all();
}

// A zone with level.cs_spawn_line: zombies only spawn on the player spawns' side of it. Right after the
// game rebuilds its list of spawn spots (every second), the ones on the far side are taken out.
// Zombies come from every spawn in the candy shop's areas (both floors, and the toy store's upstairs
// next door, where they come in over the roof), wherever you are. A zone closed off on one side
// (level.cs_spawn_line): only spawns whose zombies can walk to you, once the zombie walls are in
// (until then, only the ones on your side of the line).
cs_spawn_filter()
{
    flag_wait( "zones_initialized" );

    if ( !isdefined( level.create_spawner_list_func ) )
        return;

    if ( isdefined( level.cs_spawn_line ) )
    {
        keep = level.cs_spawn_keep_point;  // a point on the side to keep (default: player 1's spawn)

        if ( !isdefined( keep ) )
            keep = level.pc_spawn_origins[0];

        if ( !isdefined( keep ) )
            return;

        level.cs_keep_side = cs_line_side( keep );
        level thread cs_paths_ready();
    }

    // The playable area's game areas: the candy shop's two floors, the toy store's upstairs (zombies
    // come over the roof from there), and whatever areas the spawns and wall-buys are in.
    level.cs_area_zones = array( "zone_candy_store", "zone_candy_store_floor2", "zone_toy_store_floor2" );

    if ( is_true( level.cs_no_toy_roof ) )
        level.cs_area_zones = array( "zone_candy_store", "zone_candy_store_floor2" );

    points = [];

    // (A zone using another zone's spawns counts from that zone's player spawns.)
    spawn_points = level.pc_spawn_origins;

    if ( isdefined( level.cs_spawn_points ) )
        spawn_points = level.cs_spawn_points;

    keys = getarraykeys( spawn_points );

    if ( isdefined( spawn_points[0] ) )
        level.cs_spawn_center = spawn_points[0];

    for ( i = 0; i < keys.size; i++ )
        points[points.size] = spawn_points[keys[i]];

    if ( isdefined( level.cs_wall_origin ) )
        points[points.size] = scripts\zm\bfr::gr_buy_point( level.cs_wall_origin, level.cs_wall_yaw );

    if ( isdefined( level.cs_olympia_origin ) )
        points[points.size] = scripts\zm\bfr::gr_buy_point( level.cs_olympia_origin, level.cs_olympia_yaw );

    probe = spawn( "script_origin", ( 0, 0, 0 ) );
    zkeys = getarraykeys( level.zones );

    for ( p = 0; p < points.size; p++ )
    {
        probe.origin = points[p] + ( 0, 0, 16 );

        for ( z = 0; z < zkeys.size; z++ )
        {
            if ( !isinarray( level.cs_area_zones, zkeys[z] ) && probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( zkeys[z], 1 ) )
                level.cs_area_zones[level.cs_area_zones.size] = zkeys[z];
        }
    }

    probe delete();

    level.cs_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::cs_create_spawner_list;
}

// Every spawn in the playable area's game areas, all of them all the time (the game itself only uses
// the ones by where you are), so zombies come from everywhere evenly.
cs_create_spawner_list( zkeys )
{
    [[ level.cs_game_spawner_list ]]( zkeys );

    all = [];
    zones = level.cs_area_zones;

    for ( z = 0; z < zones.size; z++ )
    {
        if ( !isdefined( level.zones[zones[z]] ) || !isdefined( level.zones[zones[z]].spawn_locations ) )
            continue;

        spots = level.zones[zones[z]].spawn_locations;
        roof = zones[z] == "zone_toy_store_floor2" && isdefined( level.cs_toy_roof_side );

        // (Not ones far off down the street, if an area reaches out there.)
        for ( i = 0; i < spots.size; i++ )
        {
            if ( roof )
            {
                if ( cs_toy_roof_ok( spots[i] ) && !isinarray( all, spots[i] ) )
                    all[all.size] = spots[i];

                continue;
            }

            if ( is_true( spots[i].is_enabled ) && !isinarray( all, spots[i] ) && ( !isdefined( level.cs_spawn_center ) || distance2d( spots[i].origin, level.cs_spawn_center ) < 1500 ) )
                all[all.size] = spots[i];
        }
    }

    // The store's own: on our side of the line (if there is one).
    if ( isdefined( level.cs_spawn_line ) )
    {
        kept = [];

        for ( i = 0; i < all.size; i++ )
        {
            if ( cs_spot_on_our_side( all[i] ) )
                kept[kept.size] = all[i];
        }

        all = kept;
    }

    // Outside: the street's ground spawns within 1000 units of player 1's spawn (only by the saloon,
    // in a zone with level.cs_saloon_only).
    if ( is_true( level.cs_outside_spawns ) && isdefined( level.pc_spawn_origins[0] ) )
    {
        zones = array( "zone_street_lighteast", "zone_street_darkeast" );

        for ( z = 0; z < zones.size; z++ )
        {
            if ( !isdefined( level.zones[zones[z]] ) || !isdefined( level.zones[zones[z]].spawn_locations ) )
                continue;

            spots = level.zones[zones[z]].spawn_locations;

            for ( i = 0; i < spots.size; i++ )
            {
                if ( !is_true( spots[i].is_enabled ) || !scripts\zm\bfr::pc_spot_rises( spots[i] ) || isinarray( all, spots[i] ) )
                    continue;

                if ( distance2d( spots[i].origin, level.pc_spawn_origins[0] ) >= 1000 )
                    continue;

                if ( is_true( level.cs_saloon_only ) && !cs_spot_by_saloon( spots[i] ) )
                    continue;

                if ( is_true( level.cs_paths_ok ) && !cs_spot_reaches( spots[i] ) )
                    continue;

                all[all.size] = spots[i];
            }
        }
    }

    // (None found at all: the game's own.)
    if ( all.size == 0 )
        return;

    // Everyone on the M14 side (level.cs_m14_side_line): the game picks from this list at random, so each
    // spawn on that side goes in it level.cs_m14_side_weight times and the Olympia side's come up rarely.
    if ( isdefined( level.cs_m14_side_line ) && cs_all_on_m14_side() )
    {
        m14 = cs_line_side( level.cs_wall_origin, level.cs_m14_side_line );
        weighted = [];

        for ( i = 0; i < all.size; i++ )
        {
            weighted[weighted.size] = all[i];

            if ( cs_line_side( cs_spot_entry( all[i] ), level.cs_m14_side_line ) != m14 )
                continue;

            for ( w = 1; w < level.cs_m14_side_weight; w++ )
                weighted[weighted.size] = all[i];
        }

        all = weighted;
    }

    if ( is_true( level.cs_double_side ) )
        all = cs_ds_weighted( all );

    level.zombie_spawn_locations = all;
}

// Double Side: each way in gets the same share of the zombies, however many spawns feed it (the user,
// beta 1.1: each side has two barriers and a hole in the wall from the balcony, an even split). The ways:
// the M14 side's upstairs window, its downstairs one (fed from the street by the saloon), the Olympia
// side's downstairs window, its upstairs one (over the toy store's roof), and the two spawns on the street
// under the balcony (each zombie from there goes in by one side's hole or the other's: cs_ds_goal). Each
// spawn counts for the way it's nearest, and the game picks at random from the list.
cs_ds_weighted( all )
{
    ways = array( ( 963, -4, 164 ), ( 1150, -284, -95 ), ( 957, -775, 8 ), ( 975, -822, 172 ), ( 347, -584, -30 ), ( 480, -862, -22 ) );
    count = array( 0, 0, 0, 0, 0, 0 );
    group = [];

    for ( i = 0; i < all.size; i++ )
    {
        best = 0;

        for ( w = 1; w < ways.size; w++ )
        {
            if ( distance( all[i].origin, ways[w] ) < distance( all[i].origin, ways[best] ) )
                best = w;
        }

        group[i] = best;
        count[best]++;
    }

    out = [];

    for ( i = 0; i < all.size; i++ )
    {
        for ( k = 0; k < int( 12 / count[group[i]] ); k++ )
            out[out.size] = all[i];
    }

    return out;
}

// Double Side's zombies' goal (level.enemy_location_override_func, the one before passed on): one from the
// street under the balcony goes in by a side's hole in the wall, the next by the other side's, instead of
// all by whichever's nearer a player (most went to the Olympia side's, the user, beta 1.1).
cs_ds_goal( zombie, enemy )
{
    goal = enemy.origin;

    if ( isdefined( level.cs_ds_old_goal ) )
        goal = zombie [[ level.cs_ds_old_goal ]]( zombie, enemy );

    if ( !isdefined( zombie ) )
        return goal;

    if ( !isdefined( zombie.cs_hole ) )
    {
        zombie.cs_hole = 0;

        if ( distance2d( zombie.origin, ( 347, -584, 0 ) ) < 100 || distance2d( zombie.origin, ( 480, -862, 0 ) ) < 100 )
        {
            level.cs_hole_next = !is_true( level.cs_hole_next );
            zombie.cs_hole = 1 + level.cs_hole_next;  // (1: the M14 side's hole, 2: the Olympia side's)
        }
    }

    if ( zombie.cs_hole > 0 )
    {
        spot = ( 504, -312, 144 );

        if ( zombie.cs_hole == 2 )
            spot = ( 620, -606, 144 );

        if ( distance( zombie.origin, spot ) > 60 )
            return spot;

        zombie.cs_hole = 0;  // (in: its hunt as any other's)
    }

    return goal;
}

cs_ds_goal_on()
{
    flag_wait( "start_zombie_round_logic" );
    level.cs_ds_old_goal = level.enemy_location_override_func;
    level.enemy_location_override_func = ::cs_ds_goal;
}

// Every player still in the game is on the M14's side of level.cs_m14_side_line.
cs_all_on_m14_side()
{
    m14 = cs_line_side( level.cs_wall_origin, level.cs_m14_side_line );
    players = get_players();
    any = 0;

    for ( i = 0; i < players.size; i++ )
    {
        if ( players[i].sessionstate != "playing" )
            continue;

        any = 1;

        if ( cs_line_side( players[i].origin, level.cs_m14_side_line ) != m14 )
            return 0;
    }

    return any;
}

// A spawn over the toy store's roof in a zone with level.cs_toy_roof_side (a line, and a point on the
// side to keep): its zombies come in on that point's side of the line, and it's within 1500 of the
// point (as the store's own are of the first spawn).
cs_toy_roof_ok( spot )
{
    line = level.cs_toy_roof_side[0];
    keep = level.cs_toy_roof_side[1];

    if ( !is_true( spot.is_enabled ) || distance2d( spot.origin, keep ) >= 1500 )
        return 0;

    return cs_line_side( cs_spot_entry( spot ), line ) == cs_line_side( keep, line );
}

cs_spot_on_our_side( spot )
{
    // A zone using another zone's spawns: that zone's side of its line, and walkable to you from there.
    if ( is_true( level.cs_spawn_side_too ) && cs_line_side( cs_spot_entry( spot ) ) != level.cs_keep_side )
        return 0;

    if ( is_true( level.cs_paths_ok ) )
        return cs_spot_reaches( spot );

    return is_true( level.cs_spawn_side_too ) || cs_line_side( cs_spot_entry( spot ) ) == level.cs_keep_side;
}

cs_spot_reaches( spot )
{
    if ( !isdefined( spot.cs_reach ) )
        spot.cs_reach = findpath( scripts\zm\bfr::pc_spot_entry( spot ), level.cs_reach_to );

    return spot.cs_reach;
}

// An outside spot by the saloon: on the candy shop's side of the debris towards the courthouse, and
// closer to the saloon than to the courthouse. (Worked out once, from the game's areas and debris.)
cs_spot_by_saloon( spot )
{
    if ( !isdefined( level.cs_saloon_ready ) )
        cs_find_saloon();

    pos = spot.origin;

    if ( isdefined( level.cs_saloon_point ) && isdefined( level.cs_court_point ) && distance2d( pos, level.cs_saloon_point ) >= distance2d( pos, level.cs_court_point ) )
        return 0;

    if ( isdefined( level.cs_debris_point ) && isdefined( level.cs_store_point ) )
    {
        d = level.cs_debris_point;
        s = level.cs_store_point;

        if ( ( pos[0] - d[0] ) * ( s[0] - d[0] ) + ( pos[1] - d[1] ) * ( s[1] - d[1] ) <= 0 )
            return 0;
    }

    return 1;
}

cs_find_saloon()
{
    level.cs_saloon_ready = 1;
    level.cs_saloon_point = scripts\zm\bfr::cs_zone_point( "zone_underground_bar" );
    level.cs_court_point = scripts\zm\bfr::cs_zone_point( "zone_underground_courthouse" );
    level.cs_store_point = scripts\zm\bfr::cs_zone_point( "zone_candy_store" );

    if ( !isdefined( level.cs_store_point ) )
        level.cs_store_point = level.cs_wall_origin;

    if ( !isdefined( level.cs_store_point ) || !isdefined( level.cs_court_point ) )
        return;

    // The debris between the candy shop and the courthouse: the one most in the way between them.
    debris = getentarray( "zombie_debris", "targetname" );
    best = undefined;
    best_d = 0;

    for ( i = 0; i < debris.size; i++ )
    {
        if ( !isdefined( debris[i] ) )
            continue;

        // (Locked debris triggers are moved far below the map: only their spot on the ground counts.)
        o = debris[i].origin;

        if ( isdefined( debris[i].realorigin ) )
            o = debris[i].realorigin;

        d = distance2d( level.cs_store_point, o ) + distance2d( o, level.cs_court_point );

        if ( !isdefined( best ) || d < best_d )
        {
            best = o;
            best_d = d;
        }
    }

    level.cs_debris_point = best;
}

// Once the zombie walls are in: the walk-to-you check, if path finding answers here (a path between
// two of the zone's player spawns).
cs_paths_ready()
{
    level endon( "end_game" );

    while ( !is_true( level.pc_zombie_walls_done ) )
        wait 0.1;

    wait 0.2;
    to = level.pc_spawn_origins[0];

    for ( i = 1; i < level.pc_spawn_slots; i++ )
    {
        if ( isdefined( level.pc_spawn_origins[i] ) && findpath( level.pc_spawn_origins[i], to ) )
        {
            level.cs_reach_to = to;
            level.cs_paths_ok = 1;
            return;
        }
    }
}

// Where a spot's zombies come in: its window, or the spot itself (rising out of the ground, dropping
// down, or no window near it).
cs_spot_entry( spot )
{
    if ( scripts\zm\bfr::pc_spot_rises( spot ) )
        return spot.origin;

    goal = scripts\zm\bfr::pc_spot_goal( spot );

    if ( isdefined( goal ) && distance2d( goal.origin, spot.origin ) < 500 )
        return goal.origin;

    return spot.origin;
}

// Which side of level.cs_spawn_line (or another line) a point is on (1 or -1).
cs_line_side( pos, line )
{
    if ( !isdefined( line ) )
        line = level.cs_spawn_line;

    a = line[0];
    b = line[1];
    s = ( b[0] - a[0] ) * ( pos[1] - a[1] ) - ( b[1] - a[1] ) * ( pos[0] - a[0] );

    if ( s < 0 )
        return -1;

    return 1;
}

// ------------------------------------------------------------------
//  Candy
//    The game's own candy counter (where it normally sells a candy only after Leroy has eaten one)
//    sells candy all the time, as many as you like. Each player can carry one; buying puts it in
//    your hand. The game's free candy still turns up like normal.
// ------------------------------------------------------------------

cs_candy_shop()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    if ( !isdefined( level.candy_piece ) || !isdefined( level.piece_makers ) || !isdefined( level.piece_makers["candy"] ) )
    {
        level.cs_candy_text = "Candy: no candy counter on this map";
        scripts\zm\bfr::cs_setup_hud_update_all();
        return;
    }

    // The game's counter only sells now and then: take it down and put up one that always sells,
    // in the same spot.
    old = level.piece_makers["candy"];
    maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( old );

    stub = spawnstruct();
    stub.origin = old.origin;
    stub.angles = old.angles;
    stub.script_angles = old.script_angles;
    // A bit harder to buy than the game's: a smaller area (you can look anywhere, register included).
    stub.script_length = old.script_length * 0.75;
    stub.script_width = old.script_width * 0.75;
    stub.script_height = old.script_height;
    stub.script_unitrigger_type = old.script_unitrigger_type;
    stub.cursor_hint = "HINT_NOICON";
    stub.targetname = "fr_candy_counter";
    stub.buy_prompt = old.buy_prompt;
    stub.prompt_and_visibility_func = ::cs_candy_prompt;
    maps\mp\zombies\_zm_unitrigger::unitrigger_force_per_player_triggers( stub, 1 );
    maps\mp\zombies\_zm_unitrigger::register_static_unitrigger( stub, ::cs_candy_think );
    level.cs_candy_stub = stub;

    level.cs_candy_text = "Candy: " + level.cs_candy_cost + " at the counter at " + scripts\zm\bfr::fr_vec_text( old.origin );
    scripts\zm\bfr::cs_setup_hud_update_all();
}

cs_candy_prompt( player )
{
    if ( player cs_has_candy() )
    {
        self sethintstring( "" );
        return false;
    }

    self sethintstring( self.stub.buy_prompt, level.cs_candy_cost );
    return true;
}

cs_candy_think()
{
    self endon( "kill_trigger" );

    for ( ;; )
    {
        self waittill( "trigger", player );

        if ( !is_player_valid( player ) || player cs_has_candy() )
            continue;

        if ( player.score < level.cs_candy_cost )
        {
            self playsound( "evt_perk_deny" );
            continue;
        }

        player.score = player.score - level.cs_candy_cost;
        player cs_give_candy();
    }
}

cs_has_candy()
{
    piece = self maps\mp\zombies\_zm_buildables::player_get_buildable_piece( 1 );
    return isdefined( piece ) && isdefined( piece.buildablename ) && piece.buildablename == "candy";
}

// A new candy of its own, so every player can carry one (the game only ever has the one). Built like
// the game builds its candy (_zm_buildables::piece_spawn_in), minus putting it down somewhere first.
cs_give_candy()
{
    ps = level.candy_piece;
    spawndef = ps.spawns[0];

    piece = spawnstruct();
    piece.spawns = ps.spawns;
    piece.current_spawn = 0;
    piece.script_noteworthy = spawndef.script_noteworthy;
    piece.script_parameters = spawndef.script_parameters;
    piece.start_origin = spawndef.origin;
    piece.start_angles = spawndef.angles;
    piece.buildable_slot = ps.buildable_slot;
    piece.radius = ps.radius;
    piece.height = ps.height;
    piece.buildablename = ps.buildablename;
    piece.modelname = ps.modelname;
    piece.hud_icon = ps.hud_icon;
    piece.part_name = ps.part_name;
    piece.drop_offset = ps.drop_offset;
    piece.client_field_state = ps.client_field_state;
    piece.hint_grab = ps.hint_grab;
    piece.hint_swap = ps.hint_swap;
    piece.piecespawn = ps;
    piece.onspawn = ps.onspawn;
    piece.onunspawn = ps.onunspawn;
    piece.onpickup = ps.onpickup;
    piece.ondrop = ps.ondrop;
    piece.ondestroy = ::cs_candy_eaten;  // a bought candy is gone once Leroy eats it (the free one comes back as usual)

    self maps\mp\zombies\_zm_buildables::player_take_piece( piece );
}

cs_candy_eaten()
{
    self.built = 0;
    self.building = 0;
}
