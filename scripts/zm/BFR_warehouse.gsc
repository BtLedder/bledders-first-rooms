// BFR: the Warehouse room (TranZit, the Power Station; v1.2's new map). Its own script, as BFR.gsc is at
// the game's limit for text and names in one script. BFR.gsc registers the room with wh_register
// (getfunction); this script calls BFR's shared functions by their full path (scripts\zm\bfr::...).
#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\zombies\_zm_utility;

// ------------------------------------------------------------------
//  WAREHOUSE  (TranZit, the Power Station)
//    The room right after the Power Station's power door (the electric door, flag OnPowDoorWH), with the
//    lava pit in the middle. The game's zone: zone_pow_warehouse. The power door stays shut (no power).
//    The M14 platform (west, -407, with the north strip and the west walkway up its stairs, -351) and the
//    Olympia side: the hanging catwalk (-534) under the platform's east edge, the floor below (-576, the
//    grenades), the stairs from the Olympia's floor (-487) down to the power door, and the walkway up from
//    the Olympia's floor round to the lava jump.
//    Zones (the user, 2026-11-30):
//      Default      - all of it. M14, Olympia, grenades. Players and zombies can make the lava jump.
//      M14 Side     - the M14 platform. A fence where its floor breaks off at the lava. 150 health.
//      Olympia Side - the rest. Olympia and grenades. The same fence stops the lava jump. 150 health.
//    Zombies (every zone): up the jump from outside by the M14, the game's window by the M14, the new
//    boarded window by the grenades, and (Default, M14 Side) rising under the lava jump.
//    Their routes (2026-12-01 rework): the game's own, plus the three ways the map doesn't have, taken
//    only when they're the quicker way to you: down off the M14 platform onto the catwalk, up the ledge by
//    the power door stairs, and the lava jump westwards (the game never picks it). See ROUTES.
//    Instant death barrier: down the lava pit, or out of the room (or, M14 Side, off the platform).
// ------------------------------------------------------------------

wh_register()
{
    ch = scripts\zm\bfr::fr_add_challenge( "warehouse", "Warehouse", "transit", "Diner", "zm_transit", "transit", "zclassic", "zclassic" );
    ch.defaults["round"] = -1;    // with grenades to buy: 10 for 1-2 players, 15 for 3-4
    ch.defaults["walkers"] = 0;
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // (the game's own: no perk machine or box in the room)
    ch.wall_weapon = "m14_zm";
    ch.main_func = ::wh_main;
    ch.init_func = ::wh_init;
    ch.splits_file = "warehouse/splits.txt";
    ch.best_prefix = "wh_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: all of it
    ch.zone_off_desc = "Both sides, with the lava jump.";
    ch.desc = "The Power Station room past the power door.";  // (the in-game Room page's line under its name)
    ch.zones = [];
    ch.zones[0] = scripts\zm\bfr::fr_add_zone( "M14 Side", "The M14 platform.", "warehouse/splits_zone_a.txt", "wh_a_best_" );
    ch.zones[1] = scripts\zm\bfr::fr_add_zone( "Olympia Side", "The catwalks and the floor below, with the Olympia.", "warehouse/splits_zone_b.txt", "wh_b_best_" );
    ch.zones[0].defaults["health"] = 100;  // two hits, as Default (the user, 2026-12-01; was three)
    ch.zones[1].defaults["health"] = 100;
    ch.zones[1].wall_weapon = "rottweil72_zm";  // the Olympia is this zone's own wall-buy

    // Double Side (the user, v1.2): the M14 Side and the Olympia Side at once, split co-op: 1 and 1, 1 and
    // 2, 2 and 2, never all on one side (Player Sides, as the Candy Shop's and the Church's). Half the
    // zombies come in on each side. Revives as normal, on your own side only (you can't reach the other).
    // Zombies go for their own side's players until those are all down, then cross by the catwalk.
    ch.zones[2] = scripts\zm\bfr::fr_add_zone( "Double Side", "Split co-op, one side each.", "warehouse/splits_zone_c.txt", "wh_c_best_" );
    ch.zones[2].with_default = 1;  // listed with Default, above the other zones
    ch.zones[2].min_players = 2;   // co-op only: greyed out in the menu solo, and no solo records
    ch.zones[2].defaults["health"] = 100;

    // (Player Sides: the side each player number starts on. 0 = random, 1 = the M14 side, 2 = the
    // Olympia side.)
    for ( i = 0; i < 4; i++ )
        ch.defaults["side" + i] = 0;
}

wh_init()
{
    // ============================ WAREHOUSE SETTINGS ============================
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo
    level.fr_no_boss_rounds = 1;     // (TranZit has none anyway)
    level.fr_no_permaperks  = 1;
    level.fr_wallbuy_front_only = 1; // wall-buys can't be bought through their wall
    level.fr_spawn_grating  = 1;     // spawns found on the grating floors (a player trace, not a bullet's)
    level.wh_barrier        = 1;     // 1 = instant death barrier
    level.wh_room_zone      = "zone_pow_warehouse";
    level.wh_hole_z         = -760;  // lower than this, outside the room's walls, is down the lava pit (the stairs by the power door are at -750)
    level.wh_pit_z          = -1500; // inside them: you fall to the bottom first (landing there, or this low if there's no floor)
    level.wh_split_x        = 11060; // the M14 platform: west of the lava jump's middle...
    level.wh_split_z        = -450;  // ...and above this (the hanging catwalk, -534, is the Olympia side's)
    level.wh_routes         = 1;     // 1 = the room's own routes (ROUTES); 0 = the game's alone
    level.wh_cat_carry      = 64;    // the catwalk's jump up carries zombies this much further onto the platform
    level.wh_flee_jumps     = 1;     // while you're down on the M14 platform (solo), some jump off it

    // ---- Paste the lines from setup mode here (each zone has its own, below) ----
    // Default (the user, 2026-11-30).
    level.wh_wall_origin    = ( 10896, 8147, -352 );
    level.wh_wall_yaw       = 0;
    level.wh_olympia_origin = ( 11449, 8222, -429 );
    level.wh_olympia_yaw    = 90;
    level.wh_nade_origin    = ( 11449, 8683, -520 );
    level.wh_nade_yaw       = 90;
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.pc_spawn_origins[0] = ( 11367, 8625, -414 );  level.pc_spawn_yaws[0] = 236;
    level.pc_spawn_origins[1] = ( 11250, 8236, -486 );  level.pc_spawn_yaws[1] = 40;
    level.pc_spawn_origins[2] = ( 10910, 8496, -406 );  level.pc_spawn_yaws[2] = 218;
    level.pc_spawn_origins[3] = ( 10632, 8188, -406 );  level.pc_spawn_yaws[3] = 41;

    // ---- Walls (players only) and fences (2026-12-01, measured with the room bare) ----
    // The lava fence (M14 Side): three chain-link panels end to end (142 each), from the railing's end
    // round past the lava jump to the north strip's edge, fitted a few units in from where the old wall's
    // face was (8 in to 2 out; the user: "a few units closer, not floating"; seen from above, 10 out let
    // the lava show under the middle one). The wall is the same three lines 16 behind the panels (pit
    // side): you stop 15 short of the fence, never through it. All three at one height (the floor there
    // slopes down to the broken edge, -351 to -375; raised a little, the user, 2026-12-01).
    level.wh_lava_panels = array( ( 10752, 8748, 0 ), ( 10893.9, 8754.2, 0 ), ( 11021.5, 8816.4, 0 ), ( 11038.8, 8957.4, 0 ) );
    level.wh_lava_z = -370;
    lava = array( ( 10752.7, 8732, -390 ), ( 10897.9, 8738.4, -390 ), ( 11036.3, 8805.9, -390 ), ( 11054.7, 8955.4, -390 ) );
    // Olympia Side's own (the user, 2026-12-01: "the same, on the Olympia side's platform", then "pushed
    // out to the edge like the M14 side's"): on the walkway at the lava jump. One panel across the
    // walkway's end at the jump's own start (x 11140, as the M14 side's stands at its, 11020), one along its
    // broken edge down to the ramp's railing (which closes the rest). Both on floor a player stands on
    // (scanned: out to x 11092 by the jump; the broken edge runs (11124, 8822) to (11252, 8754)). The wall
    // 16 behind them (the pit side), into the north wall.
    level.wh_oly_panels = array( ( 11140, 8966.7, 0 ), ( 11140, 8824.7, 0 ), ( 11262, 8752, 0 ) );
    level.wh_oly_z = -362;
    oly = array( ( 11124, 8984, -370 ), ( 11124, 8815.6, -370 ), ( 11253.8, 8738.3, -370 ) );
    // The platform's open edges to the outside (traced: the walls round them stop you at x 10583 / y 8159):
    // the south-west corner (open west to y 8205 and south to x 10640, then a big drum), the gap where
    // zombies jump up from outside (x 10705-10767, left open: no fence), and the narrow gap on the west
    // walkway (y 8597-8651). Each fence panel on the line of the walls' inner face, standing on the floor;
    // the player wall 16 behind it.
    level.wh_edge_panels = [];
    level.wh_edge_panels[0] = array( ( 10565, 8289, -408 ), ( 10565, 8147, -408 ) );
    level.wh_edge_panels[1] = array( ( 10565, 8147, -408 ), ( 10707, 8147, -408 ) );
    level.wh_edge_panels[2] = array( ( 10565, 8553, -352 ), ( 10565, 8695, -352 ) );
    edge_w = array( ( 10549, 8115, -415 ), ( 10549, 8215, -415 ) );
    edge_s = array( ( 10533, 8131, -415 ), ( 10790, 8131, -415 ) );
    edge_d = array( ( 10549, 8585, -360 ), ( 10549, 8665, -360 ) );
    // The top of the hanging catwalk's jump (M14 Side: no dropping down to it).
    cat_top = array( ( 10960, 8426, -415 ), ( 10960, 8480, -415 ) );
    // Across the inside of the new window (players never go through a window).
    win = array( ( 11606, 8714, -585 ), ( 11690, 8714, -585 ) );

    level.tb_barriers = array( edge_w, edge_s, edge_d, win );
    level.wh_fence = 0;

    // Fall in the lava pit: put down on the floor in front of the grenades (wh_barrier_kill).
    level.wh_pit_spot = ( 11446, 8615, -575.9 );
    level.wh_pit_yaw = 90;

    // Map jumps out of the zombies' routes (wh_cut_climbs): the map's begin node, its animscript. Every
    // zone: through the two windows (zombies come in by the window's own climb, after tearing), and the
    // drops out of the room by the M14 and off the west walkway.
    level.wh_cuts = [];
    wh_add_cut( ( 11648, 8759, -545 ), "zm_mantle_over_40" );
    wh_add_cut( ( 10629.7, 8981, -321 ), "zm_mantle_over_40" );
    wh_add_cut( ( 10609.5, 8170.9, -380 ), "zm_jump_down_127" );
    wh_add_cut( ( 10578.9, 8630.5, -319 ), "zm_jump_down_222" );

    // Zombie spawns, each kind the same share (the user, 2026-11-30; outside every zone and player count,
    // 2026-12-01):
    //   "outside" rises outside below the M14 and comes up the map's jump;
    //   "window"  the game's window by the M14 (power_baricade3);
    //   "newwin"  the new window by the grenades (it comes up the stairs outside it);
    //   "ground"  rises on the floor under the lava jump.
    level.wh_spawn_kinds = array( "outside", "window", "newwin", "ground" );
    level.wh_no_boards = "";    // a window that has no boards (out of the players' reach)
    level.wh_mantle = 1;        // the real mantle up the ledge by the power door stairs

    // M14 Side (the user, 2026-11-30): the M14 only. The new window (no boards) and the floor's zombies come
    // up the catwalk's jump.
    if ( level.fr_zone == 1 )
    {
        level.wh_olympia_origin = undefined;
        level.wh_nade_origin = undefined;
        level.pc_spawn_origins[0] = ( 10589, 8161, -406 );  level.pc_spawn_yaws[0] = 47;
        level.pc_spawn_origins[1] = ( 10601, 8490, -406 );  level.pc_spawn_yaws[1] = 313;
        level.pc_spawn_origins[2] = ( 10917, 8504, -406 );  level.pc_spawn_yaws[2] = 231;
        level.pc_spawn_origins[3] = ( 10878, 8214, -406 );  level.pc_spawn_yaws[3] = 133;
        level.tb_barriers = array( edge_w, edge_s, edge_d, cat_top );

        for ( i = 0; i < lava.size - 1; i++ )
            level.tb_barriers[level.tb_barriers.size] = array( lava[i], lava[i + 1] );

        level.wh_fence = 1;
        wh_add_cut( ( 11020, 8844, -326 ), "zm_jump_across_120" );
        wh_add_cut( ( 11140, 8896, -326 ), "zm_jump_across_120" );
        level.wh_no_boards = "newwin";
        level.wh_mantle = 0;
        level.wh_pit_spot = undefined;  // (no way down to the pit from the platform here)
    }

    // Olympia Side (the user, 2026-11-30): the Olympia (this zone's own wall-buy) and the grenades. The M14
    // platform's zombies (outside, the game's window: no boards) come down onto the catwalk.
    if ( level.fr_zone == 2 )
    {
        level.wh_wall_origin = level.wh_olympia_origin;
        level.wh_wall_yaw = level.wh_olympia_yaw;
        level.wh_olympia_origin = undefined;
        level.pc_spawn_origins[0] = ( 11238, 8219, -486 );  level.pc_spawn_yaws[0] = 43;
        level.pc_spawn_origins[1] = ( 11241, 8391, -486 );  level.pc_spawn_yaws[1] = 311;
        level.pc_spawn_origins[2] = ( 11729, 8602, -574 );  level.pc_spawn_yaws[2] = 179;
        level.pc_spawn_origins[3] = ( 11366, 8486, -576 );  level.pc_spawn_yaws[3] = 90;
        level.tb_barriers = array( win );

        for ( i = 0; i < oly.size - 1; i++ )
            level.tb_barriers[level.tb_barriers.size] = array( oly[i], oly[i + 1] );

        level.wh_lava_panels = level.wh_oly_panels;
        level.wh_lava_z = level.wh_oly_z;
        level.wh_fence = 1;
        wh_add_cut( ( 11020, 8844, -326 ), "zm_jump_across_120" );
        wh_add_cut( ( 11140, 8896, -326 ), "zm_jump_across_120" );
        wh_add_cut( ( 10977.9, 8445.5, -494.3 ), "zm_jump_up_127" );
        level.wh_spawn_kinds = array( "outside", "window", "newwin" );
        level.wh_no_boards = "window";
    }

    // Double Side (the user, v1.2): the M14 Side and the Olympia Side together. Each side: its own
    // spawns (slots 0 and 1 the M14 side's, 2 and 3 the Olympia side's, as BFR's cs_double_side_order
    // has them), both fences and both sides' walls, one boarded window and one zombie spawn of its own:
    // the M14 side the game's window up on the platform and outside by the M14, the Olympia side the
    // new window by the grenades and the ground under the lava jump. Zombies cross by the catwalk only.
    if ( level.fr_zone == 3 )
    {
        level.pc_spawn_origins[0] = ( 10589, 8161, -406 );  level.pc_spawn_yaws[0] = 47;
        level.pc_spawn_origins[1] = ( 10601, 8490, -406 );  level.pc_spawn_yaws[1] = 313;
        level.pc_spawn_origins[2] = ( 11238, 8219, -486 );  level.pc_spawn_yaws[2] = 43;
        level.pc_spawn_origins[3] = ( 11241, 8391, -486 );  level.pc_spawn_yaws[3] = 311;
        level.tb_barriers = array( edge_w, edge_s, edge_d, cat_top, win );

        for ( i = 0; i < lava.size - 1; i++ )
            level.tb_barriers[level.tb_barriers.size] = array( lava[i], lava[i + 1] );

        for ( i = 0; i < oly.size - 1; i++ )
            level.tb_barriers[level.tb_barriers.size] = array( oly[i], oly[i + 1] );

        level.wh_fence = 1;
        level.wh_oly_fence = 1;  // the Olympia side's fence too
        wh_add_cut( ( 11020, 8844, -326 ), "zm_jump_across_120" );
        wh_add_cut( ( 11140, 8896, -326 ), "zm_jump_across_120" );
        level.wh_ds = 1;
        level.cs_double_side = 1;
        level.fr_side_names = array( "Random", "M14 Side", "Olympia Side" );
    }

    // (Tests: "set wh_bare 1" before the map loads: none of the room's walls, cuts, fences or routes: the
    // map as it is.)
    if ( getdvar( "wh_bare" ) == "1" )
    {
        level.tb_barriers = [];
        level.wh_cuts = [];
        level.wh_fence = 0;
        level.wh_edge_panels = [];
        level.wh_routes = 0;
        level.wh_flee_jumps = 0;
    }

    if ( getdvar( "wh_routes" ) != "" )
        level.wh_routes = getdvarint( "wh_routes" );

    if ( getdvar( "wh_cat_carry" ) != "" )
        level.wh_cat_carry = getdvarint( "wh_cat_carry" );

    level.cs_zombie_walls = [];
    level.pc_moves = [];
    level.pc_copies = [];
    level.cs_removed_walls = [];
    // ==============================================================================

    // The Candy Shop's setup mode, with the warehouse's names (dvars wh_wall, wh_olympia, wh_nades,
    // wh_barriers, pc_spawn_wh, ...; each zone its own: _z1, _z2; its text file firstrooms\setup_wh_z<n>.txt).
    level.cs_prefix = "wh";
    level.cs_setup_title = "WAREHOUSE SETUP MODE";
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;
    sfx = "";

    if ( level.fr_zone > 0 )
        sfx = "_z" + level.fr_zone;

    level.cs_dv_sfx = sfx;
    level.pc_dvar_suffix = "_wh" + sfx;
    level.fr_barrier_dvar = "wh_barriers" + sfx;
    level.cs_zombie_dvar = "wh_zombie_walls" + sfx;

    // The lines pasted above replace what setup mode saved earlier this session, once for each new set.
    level.wh_baked = "4";

    if ( getdvar( "wh_baked" ) != level.wh_baked )
    {
        sfxs = array( "", "_z1", "_z2", "_z3" );

        for ( z = 0; z < sfxs.size; z++ )
        {
            names = array( "wh_wall" + sfxs[z], "wh_olympia" + sfxs[z], "wh_nades" + sfxs[z], "wh_barriers" + sfxs[z], "wh_zombie_walls" + sfxs[z], "pc_spawn_wh" + sfxs[z], "pc_spawn2_wh" + sfxs[z], "pc_spawn3_wh" + sfxs[z], "pc_spawn4_wh" + sfxs[z], "pc_copies_wh" + sfxs[z], "pc_moves_wh" + sfxs[z] );

            for ( i = 0; i < names.size; i++ )
                setdvar( names[i], "" );
        }

        setdvar( "wh_baked", level.wh_baked );
    }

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

    captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::cs_dv( "wall" ) );

    if ( isdefined( captured ) )
    {
        level.wh_wall_origin = captured.origin;
        level.wh_wall_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::cs_dv( "olympia" ) );

    if ( isdefined( captured ) )
    {
        level.wh_olympia_origin = captured.origin;
        level.wh_olympia_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::cs_dv( "nades" ) );

    if ( isdefined( captured ) )
    {
        level.wh_nade_origin = captured.origin;
        level.wh_nade_yaw = captured.yaw;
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

    // The zone's own wall-buy (the M14, or the Olympia on the Olympia Side) is the challenge's, which the
    // core script puts up; the Olympia (Default) and the grenades go up below.
    level.fr_wall_origin = level.wh_wall_origin;
    level.fr_wall_yaw = level.wh_wall_yaw;
    level.cs_olympia_origin = level.wh_olympia_origin;
    level.cs_olympia_yaw = level.wh_olympia_yaw;

    for ( i = level.pc_spawn_slots - 1; i >= 0; i-- )
    {
        if ( isdefined( level.pc_spawn_origins[i] ) )
        {
            level.fr_spawn_origin = level.pc_spawn_origins[i];
            level.fr_spawn_yaw = level.pc_spawn_yaws[i];
        }
    }

    // Grenades: frag grenades with Semtex's outline (as in the Garage). With them to buy, the default
    // start round goes up with more players (fr_auto_round).
    level.cs_nade_weapon = "frag_grenade_zm";
    level.cs_nade_chalk  = "sticky_grenade_zm";
    level.cs_nade_reach  = 96;
    level.cs_nade_origin = level.wh_nade_origin;
    level.cs_nade_yaw    = level.wh_nade_yaw;
    level.fr_has_grenades = isdefined( level.cs_nade_origin );
    level.cs_info_func = ::wh_info_rows;

    level.tb_walls_from_floor = 1;
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();

    // Setup mode only with "set wh_setup 1" (everything's pasted in above).
    level.fr_setup_mode = !isdefined( level.fr_wall_origin ) || getdvar( "wh_setup" ) == "1";
    level.fr_spawn_func = ::wh_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "p6_zm_quarantine_fence_01" );  // the fences' look (always loaded on TranZit)
    precachemodel( "zm_collision_perks1" );  // (the path cuts across the cut jumps)
    scripts\zm\bfr::fr_precache_wall_weapon( "rottweil72_zm" );
    scripts\zm\bfr::fr_precache_wall_weapon( level.cs_nade_weapon );

    for ( i = 1; i <= 6; i++ )
        precachemodel( "p6_anim_zm_barricade_board_0" + i );

    level thread scripts\zm\bfr::cs_spawn_olympia();
    level thread scripts\zm\bfr::dn_spawn_grenades();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_copies();
    level thread scripts\zm\bfr::pc_apply_moves();
    level thread scripts\zm\bfr::mb_no_box();               // no Mystery Box (or its light beam) anywhere
    level thread scripts\zm\bfr::pc_sliquifier_parts();     // no buildable parts in or near the room
    level thread wh_lava_fence();
    level thread wh_edge_fences();
    level thread wh_cut_climbs();
    level thread wh_new_window();
    level thread wh_spawns();
    level thread wh_no_parts();
    level thread wh_ledge_mantle();
    level thread wh_bench_wall();
    level.wh_cat_jumps = 0;
    level.wh_cat_moved = 0;
    level.wh_cat_quick = 0;

    // The room's own routes (ROUTES): the zombies' goal (the game's chase asks it, every repath) and who
    // they go for (co-op). Nothing else steers them.
    wh_graph_init();

    if ( is_true( level.wh_routes ) )
    {
        level.wh_old_goal = level.enemy_location_override_func;
        level.enemy_location_override_func = ::wh_goal;
        level.closest_player_override = ::wh_closest_player;
        level thread wh_route_tick();

        // Up on a railing or in the air: zombies go to the walkable spot nearest you (wh_reach_spot), and
        // your breadcrumbs are walkable spots too (v1.2.1). (Console "set wh_reach_fix 0" before the map
        // loads: the game's own way, for comparing.)
        if ( getdvar( "wh_reach_fix" ) != "0" )
        {
            level.wh_reach_fix = 1;
            level.custom_breadcrumb_store_func = ::wh_store_crumbs;
        }

        level thread wh_vj_watch();
    }

    if ( is_true( level.wh_flee_jumps ) )
        level.fr_exit_func = ::wh_exit;

    // Double Side: revives only on your own side, and half the zombies each side (wh_ds_side_watch).
    if ( is_true( level.wh_ds ) && !level.fr_setup_mode )
    {
        level thread wh_ds_revives();
        level thread wh_ds_side_watch();
    }

    // Not "out of the map" inside the room's walls (wh_oob_check; BFR's photo mode check wraps it later).
    level.wh_old_oob = level.player_out_of_playable_area_monitor_callback;
    level.player_out_of_playable_area_monitor_callback = ::wh_oob_check;

    // No swinging at nothing (wh_can_melee).
    if ( getdvar( "wh_lunge_fix" ) != "0" )
    {
        level.wh_old_can_melee = level.can_melee;
        level.can_melee = ::wh_can_melee;
    }

    flag_set( "fr_challenge_ready" );
}

// A zombie standing still (at the foot of a jump, waiting its turn, just landed) is in the game's combat
// script, which lunges at its player from anywhere up to 512 away in front of it (measured, 2026-12-01: at
// the foot of the catwalk's jump, swings at the player 350-450 away on the floor below; the user's "they
// try to hit nothing and stall the horde"). The game asks this only for a lunge from beyond hitting range
// (in range it always may): only at a player close by and on its level.
wh_can_melee()
{
    if ( isdefined( level.wh_old_can_melee ) && !self [[ level.wh_old_can_melee ]]() )
        return false;

    if ( !isdefined( self.enemy ) )
        return true;

    if ( is_true( self.wh_jumping ) || isdefined( self.wh_vj ) )
        return false;

    return distance( self.origin, self.enemy.origin ) < 140 && abs( self.enemy.origin[2] - self.origin[2] ) < 56;
}

// As the map loads: every zombie climb goes through BFR's copy of the game's (dn_dotraverse), which asks
// wh_traverse_gate first (the zone's cut jumps) and wh_drop_spot (the catwalk's jump up carries further).
wh_main()
{
    level.wh_traverse_fn = getfunction( "maps/mp/animscripts/traverse/zm_shared", "dotraverse" );

    if ( isdefined( level.wh_traverse_fn ) )
        replacefunc( level.wh_traverse_fn, scripts\zm\bfr::dn_dotraverse );

    // TranZit's fall into the lava pit (its transit_falling_death trigger): in solo it sent you to the power
    // control room's spawn and revived you there, where the death barrier then downed you again, game
    // over; in co-op you bled out at once. Ours: down on the floor by the grenades (wh_insta_kill).
    level.wh_insta_fn = getfunction( "maps/mp/zm_transit", "insta_kill_player" );
    level.wh_killable_fn = getfunction( "maps/mp/zm_transit", "is_player_killable" );

    if ( isdefined( level.wh_insta_fn ) )
        replacefunc( level.wh_insta_fn, ::wh_insta_kill );

    level.fr_traverse_gate = ::wh_traverse_gate;
    level.fr_drop_spot_func = ::wh_drop_spot;

    // No Tombstone: TranZit puts its machine on the M14 platform in co-op (solo the game leaves it out).
    level.wh_perk_fn = maps\mp\zombies\_zm_perks::perk_machine_spawn_init;
    replacefunc( level.wh_perk_fn, ::wh_perk_machine_spawn_init );
}

// In place of the game's perk_machine_spawn_init(), as the map loads: the Tombstone machine on the M14
// platform (10946, 8308) matches no game, so the game never puts it (or its collision) up (the user,
// 2026-12-02: "gone like how it is in solo").
wh_perk_machine_spawn_init()
{
    disabledetouronce( level.wh_perk_fn );
    machines = getstructarray( "zm_perk_machine", "targetname" );

    for ( i = 0; i < machines.size; i++ )
    {
        m = machines[i];

        if ( isdefined( m.script_noteworthy ) && m.script_noteworthy == "specialty_scavenger" && distance2d( m.origin, ( 10946, 8308, 0 ) ) < 600 )
            m.script_string = "fr_no_machine";
    }

    [[ level.wh_perk_fn ]]();
}

// A zombie starting one of the zone's cut jumps (level.wh_cut_nodes): it doesn't; it's sent again from a
// spawn (the round's count kept, no power-up), as the Green House does with its cut climbs. (They're out
// of the routes too, wh_cut_climbs: this is the backstop.)
wh_traverse_gate()
{
    if ( !isdefined( level.wh_cut_nodes ) )
        return 0;

    start = self scripts\zm\bfr::fr_neg_start();

    if ( !isdefined( start ) )
        return 0;

    for ( i = 0; i < level.wh_cut_nodes.size; i++ )
    {
        if ( distance( start.origin, level.wh_cut_nodes[i].origin ) < 4 )
        {
            if ( !isdefined( level.wh_gate_count ) )
                level.wh_gate_count = 0;

            level.wh_gate_count++;
            self scripts\zm\bfr::dn_send_again();
            return 1;
        }
    }

    return 0;
}

// The hanging catwalk's jump up onto the M14 platform: the map's own take lands only 40 in from the edge
// (measured: x 10930, the edge at 10955), in your way. While it's up in the air it's carried further on
// (level.wh_cat_carry, as the game itself nudges zombies mid-climb), so it lands well in from the edge and
// you can run round behind it (the user, 2026-11-30). (Moving it before the take, the old way, made no
// difference: measured.)
wh_drop_spot()
{
    start = self.traversestartnode;

    if ( !isdefined( start ) || !isdefined( start.animscript ) || start.animscript != "zm_jump_up_127" )
        return undefined;

    if ( distance2d( start.origin, ( 10977.9, 8445.5, 0 ) ) > 24 || level.wh_cat_carry <= 0 )
        return undefined;

    self thread wh_cat_carry();
    return undefined;
}

wh_cat_carry()
{
    self endon( "death" );
    self notify( "wh_cat_carry" );
    self endon( "wh_cat_carry" );
    level.wh_cat_jumps++;
    z0 = self.origin[2];
    t0 = gettime();

    // (Once it's well up off the catwalk: the take stands a moment first.)
    for ( t = 0; t < 60 && is_true( self.is_traversing ) && self.origin[2] < z0 + 60; t++ )
        wait 0.05;

    // Now and then the take goes up at once, without its crouch first, and that one lands 57 further in
    // by itself (measured: 10872 against 10930): no carry for it, or it ends up far past the rest (the
    // user, 2026-12-01: "very rarely one lands much further").
    carry = level.wh_cat_carry;

    if ( gettime() - t0 < 450 )
    {
        carry = 0;
        level.wh_cat_quick++;
    }

    moved = 0;

    for ( t = 0; t < 30 && moved < carry && is_true( self.is_traversing ); t++ )
    {
        self teleport( self.origin + ( -4, 0, 0 ) );
        moved = moved + 4;
        wait 0.05;
    }

    level.wh_cat_moved = moved;
}

wh_add_cut( pos, script )
{
    level.wh_cuts[level.wh_cuts.size] = array( pos, script );
}

// Setup mode's two info lines: the grenades line to paste, and where the death barrier is.
wh_info_rows()
{
    rows = [];

    if ( isdefined( level.cs_nade_origin ) )
        rows[0] = "level.wh_nade_origin = " + scripts\zm\bfr::fr_vec_text( level.cs_nade_origin ) + ";  level.wh_nade_yaw = " + int( level.cs_nade_yaw ) + ";";
    else
        rows[0] = "grenades: none here (Crouch + Use to set)";

    rows[1] = "Death barrier: walk around to see where it is";
    players = get_players();

    if ( players.size > 0 && isdefined( players[0].wh_where ) )
    {
        w = players[0].wh_where;

        if ( w == "in" )
            rows[1] = "Death barrier: in the room";
        else if ( w == "zone" && isdefined( players[0].wh_out_zone ) )
            rows[1] = "^1Death barrier: OUT here^7 (" + players[0].wh_out_zone + ")";
        else if ( w == "half" )
            rows[1] = "^1Death barrier: OUT here^7 (off the M14 platform)";
        else if ( w == "pit" )
            rows[1] = "^1Death barrier: OUT here^7 (the pit)";
        else
            rows[1] = "^1Death barrier: OUT here^7 (out of the room)";
    }

    return rows;
}

wh_on_spawn()
{
    if ( isdefined( level.fr_spawn_origin ) )
        self thread scripts\zm\bfr::pc_teleport();

    self thread wh_barrier_guard();
}

// The floor under a spot: player collision (the floors are grating, which bullets go through), from up
// above it down to down below it. Undefined if there's none.
wh_floor( p, up, down )
{
    if ( !isdefined( up ) )
        up = 40;

    if ( !isdefined( down ) )
        down = 120;

    start = p + ( 0, 0, up );
    pos = playerphysicstrace( start, p - ( 0, 0, down ) );

    if ( pos[2] > start[2] - 1 || pos[2] < p[2] - down + 1 )
        return undefined;

    return pos;
}

// The M14 platform (west of the lava jump's middle, above the hanging catwalk) or not.
wh_m14_side( p )
{
    return p[0] < level.wh_split_x && p[2] > level.wh_split_z;
}

// ------------------------------------------------------------------
//  Instant death barrier (the user, 2026-11-29)
//    Down the lava pit: downed at once. Out of the room (another zone, or no zone outside the room's
//    walls), or M14 Side off the M14 platform: downed once you stand there (never mid-jump). Inside the
//    room's walls a spot with no zone isn't out: the pit's edges have rubble the game left out of the
//    room's zone, and a jump across the lower floor brushed it and killed you mid-air (the user,
//    2026-11-30; measured: no-zone floor at -600 to -640 round x 11230-11300). The pit's own depth is the
//    height check. Only once you've been in the room (spawning is never a death). Solo with Quick Revive:
//    back at your spawn after the revive. In setup mode it doesn't kill: the setup text shows in / OUT.
// ------------------------------------------------------------------

wh_barrier_guard()
{
    self notify( "wh_barrier_guard" );
    self endon( "wh_barrier_guard" );
    self endon( "disconnect" );
    level endon( "end_game" );

    if ( !is_true( level.wh_barrier ) )
        return;

    flag_wait( "initial_blackscreen_passed" );
    flag_wait( "zones_initialized" );
    wait 1;  // (placed at the spawn first)
    armed = 0;
    last = "";

    for ( ;; )
    {
        wait 0.05;

        // (Downed at the bottom of the pit by the fall itself: out onto the floor by the grenades, where
        // the team can reach you. wh_barrier_kill doesn't hurt you again.)
        if ( self.sessionstate == "playing" && self maps\mp\zombies\_zm_laststand::player_is_in_laststand() && armed && !level.fr_setup_mode && isdefined( level.wh_pit_spot ) && !is_true( self.wh_pitting ) && self.origin[2] < level.wh_hole_z && wh_in_room_box( self.origin ) )
        {
            self wh_barrier_kill( "pit" );
            armed = 0;
            continue;
        }

        if ( self.sessionstate != "playing" || self maps\mp\zombies\_zm_laststand::player_is_in_laststand() || self scripts\zm\bfr::fr_photo_safe() || is_true( self.wh_climbing ) )
            continue;

        where = self wh_barrier_where();
        self.wh_where = where;

        if ( where == "in" )
            armed = 1;

        if ( level.fr_setup_mode )
        {
            // (The setup text again only when it changes.)
            if ( where != last )
                self scripts\zm\bfr::cs_setup_hud_update();

            last = where;
            continue;
        }

        if ( !armed || where == "in" || ( where != "pit" && !self isonground() ) )
            continue;

        self wh_barrier_kill( where );
        armed = 0;
    }
}

// "in": in the room (and on the zone's half). "pit": down the lava pit. "zone": in another zone (the
// yard outside...). "half": M14 Side, off the M14 platform. "out": no zone, outside the room's walls.
wh_barrier_where()
{
    self.wh_out_zone = undefined;

    // Down the pit: you fall right down the hole first (the user, 2026-12-02: it caught you at the top,
    // -660), and TranZit's own lava trigger (transit_falling_death, centred at -1045; wh_insta_kill) or
    // this, just above it, catches you. (Inside the room's walls nothing else is below -760; outside
    // them, -760 as before.)
    if ( self.origin[2] < level.wh_pit_z || ( self.origin[2] < level.wh_hole_z && ( !wh_in_room_box( self.origin ) || self isonground() ) ) )
        return "pit";

    if ( self maps\mp\zombies\_zm_zonemgr::entity_in_zone( level.wh_room_zone, 1 ) || wh_in_room_box( self.origin ) )
    {
        // M14 Side: off the platform, once you stand there. (Olympia Side: none; the lava fence stops
        // the jump across, and the pit below is the barrier. The user, 2026-11-30.)
        if ( level.fr_zone == 1 && !wh_m14_side( self.origin ) )
            return "half";

        // Double Side: off your own side (the fences and walls already stop it; this is the backstop).
        if ( is_true( level.wh_ds ) && wh_ds_side( self.origin ) != self wh_player_side() )
            return "half";

        if ( !self maps\mp\zombies\_zm_zonemgr::entity_in_zone( level.wh_room_zone, 1 ) && self wh_in_other_zone() )
            return "zone";

        return "in";
    }

    if ( self wh_in_other_zone() )
        return "zone";

    return "out";
}

// Inside the warehouse's own walls (the outside under the M14 platform is south of 8118; the window
// closet is the new window's other side).
wh_in_room_box( p )
{
    if ( p[0] < 10520 || p[0] > 11950 || p[1] < 8118 || p[1] > 9000 || p[2] > -250 )
        return 0;

    return !( p[0] > 11600 && p[1] > 8765 );
}

// Over the lava pit (between the M14 platform, the catwalk and the floor under the lava jump).
wh_over_pit( p )
{
    return p[0] > 10900 && p[0] < 11320 && p[1] > 8500 && p[1] < 8900;
}

// The game's out-of-the-map check (level.player_out_of_playable_area_monitor_callback): not inside the
// room's walls. The air over the pit is in no zone, so a jump over it, or a fall in it, counted as out of
// the map: it took your Quick Revive and killed you (solo: game over). Leaving the room is the death
// barrier's to judge (wh_barrier_guard).
wh_oob_check()
{
    if ( isdefined( level.wh_old_oob ) && !self [[ level.wh_old_oob ]]() )
        return 0;

    return !wh_in_room_box( self.origin );
}

// In place of TranZit's insta_kill_player (its fall into the lava pit, transit_falling_death). Here: down on
// the floor by the grenades (wh_barrier_kill "pit"): solo, Quick Revive gets you up there; co-op, your team
// can revive you there, and bleeding out you're back next round at a spawn. Elsewhere on the map (no
// pit spot this zone): the game's own, as it was.
wh_insta_kill()
{
    self endon( "disconnect" );

    if ( is_true( self.insta_killed ) )
        return;

    self maps\mp\zombies\_zm_buildables::player_return_piece_to_original_spawn();

    if ( isdefined( level.wh_killable_fn ) && !self [[ level.wh_killable_fn ]]( self ) )
        return;

    self.insta_killed = 1;

    if ( isdefined( level.wh_pit_spot ) )
    {
        // (All the way down first: the lava trigger's top is well above the bottom, and it caught you
        // a moment into the fall. The user, 2026-12-02: "fall to the bottom of the lava pit".)
        for ( i = 0; i < 100 && isdefined( self ) && !self isonground() && self.origin[2] > level.wh_pit_z; i++ )
            wait 0.05;

        if ( !is_true( self.wh_pitting ) )
            self wh_barrier_kill( "pit" );

        self notify( "burned" );
        self.insta_killed = 0;
        return;
    }

    // (The game's own, as in zm_transit.gsc.)
    in_last_stand = self maps\mp\zombies\_zm_laststand::player_is_in_laststand();

    if ( getnumconnectedplayers() == 1 )
    {
        if ( isdefined( self.lives ) && self.lives > 0 )
        {
            self.waiting_to_revive = 1;
            points = getstruct( "zone_pcr", "script_noteworthy" );
            spawn_points = getstructarray( points.target, "targetname" );
            point = spawn_points[0];
            self dodamage( self.health + 1000, ( 0, 0, 0 ) );
            maps\mp\_visionset_mgr::vsmgr_activate( "overlay", "zm_transit_burn", self, 1, level.zm_transit_burn_max_duration );
            wait 0.5;
            self freezecontrols( 1 );
            wait 0.25;
            self setorigin( point.origin + ( 0, 0, 20 ) );
            self.angles = point.angles;

            if ( in_last_stand )
            {
                flag_set( "instant_revive" );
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
        {
            self dodamage( self.health + 1000, ( 0, 0, 0 ) );
            maps\mp\_visionset_mgr::vsmgr_activate( "overlay", "zm_transit_burn", self, 2, level.zm_transit_burn_max_duration );
        }
    }
    else
    {
        self dodamage( self.health + 1000, ( 0, 0, 0 ) );
        maps\mp\_visionset_mgr::vsmgr_activate( "overlay", "zm_transit_burn", self, 1, level.zm_transit_burn_max_duration );
        wait_network_frame();
        self.bleedout_time = 0;
    }

    self notify( "burned" );
    self.insta_killed = 0;
}

wh_in_other_zone()
{
    keys = getarraykeys( level.zones );

    for ( i = 0; i < keys.size; i++ )
    {
        if ( keys[i] != level.wh_room_zone && self maps\mp\zombies\_zm_zonemgr::entity_in_zone( keys[i], 1 ) )
        {
            self.wh_out_zone = keys[i];
            return 1;
        }
    }

    return 0;
}

wh_barrier_kill( where )
{
    // Down the lava pit: out of it first, onto the floor by the grenades, and down there (Default, Olympia
    // Side; the user, 2026-12-01). Left down in the pit, the game ends a solo game outright while you're
    // waiting on Quick Revive outside the map (its out-of-the-map check: you came back in the power room,
    // game over), and in co-op nobody could reach you to revive you.
    pit = isdefined( where ) && where == "pit" && isdefined( level.wh_pit_spot );

    if ( pit )
    {
        // (Once: TranZit's own trigger and the barrier can both catch the same fall.)
        if ( is_true( self.wh_pitting ) )
            return;

        self.wh_pitting = 1;
        self setorigin( level.wh_pit_spot );
        self setvelocity( ( 0, 0, 0 ) );
        self setplayerangles( ( 0, level.wh_pit_yaw, 0 ) );
        wait 0.05;
    }

    if ( !self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
        self dodamage( self.health + 1000, self.origin );
    wait 0.5;
    self.wh_pitting = undefined;

    // Solo with Quick Revive: once revived, back at the spawn (not left outside); from the pit, right
    // there by the grenades.
    if ( !pit && self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
    {
        self waittill_any( "player_revived", "death", "disconnect", "bled_out" );

        if ( isdefined( self ) && isalive( self ) && !self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
            self scripts\zm\bfr::pc_place_at_spawn();
    }
}

// ------------------------------------------------------------------
//  Fences (TranZit's chain-link panels: 142 wide, 97 high, always loaded; the room's own railings stream
//  in late as black stand-ins). Each panel exactly from one point to the next, end to end, no overlaps.
// ------------------------------------------------------------------

// The lava fence (M14 Side, Olympia Side): three panels round the lava jump, all at one height.
wh_lava_fence()
{
    if ( !is_true( level.wh_fence ) )
        return;

    wait 0.1;
    p = level.wh_lava_panels;

    for ( i = 0; i < p.size - 1; i++ )
        wh_panel( ( p[i][0], p[i][1], level.wh_lava_z ), ( p[i + 1][0], p[i + 1][1], level.wh_lava_z ) );

    level.wh_fence_text = "lava fence: " + ( p.size - 1 ) + " panels at " + level.wh_lava_z;

    // (Double Side: the Olympia side's own as well.)
    if ( is_true( level.wh_oly_fence ) )
    {
        p = level.wh_oly_panels;

        for ( i = 0; i < p.size - 1; i++ )
            wh_panel( ( p[i][0], p[i][1], level.wh_oly_z ), ( p[i + 1][0], p[i + 1][1], level.wh_oly_z ) );

        level.wh_fence_text = level.wh_fence_text + " + olympia " + ( p.size - 1 ) + " at " + level.wh_oly_z;
    }
}

// The M14 platform's edges to the outside (every zone): on the line of the walls' inner face, on the floor.
wh_edge_fences()
{
    wait 0.1;
    level.wh_edges_text = "edge fences: " + level.wh_edge_panels.size;

    for ( i = 0; i < level.wh_edge_panels.size; i++ )
        wh_panel( level.wh_edge_panels[i][0], level.wh_edge_panels[i][1] );
}

// One panel standing from a to b (its bottom at their height; it's centred on its origin).
wh_panel( a, b )
{
    mid = ( a + b ) * 0.5;
    panel = spawn( "script_model", mid );
    panel.angles = ( 0, vectortoangles( ( b[0] - a[0], b[1] - a[1], 0 ) )[1], 0 );
    panel setmodel( "p6_zm_quarantine_fence_01" );
    panel.pc_no_move = 1;
    return panel;
}

// The game's own invisible wall beside the crafting bench (a 128 collision wall TranZit puts up at
// (11216, 8188)): the user kept getting caught on it. Gone in this room.
wh_bench_wall()
{
    flag_wait( "start_zombie_round_logic" );
    level.wh_bench_text = "bench wall: none found";

    for ( t = 0; t < 20; t++ )
    {
        wait 0.5;
        models = getentarray( "script_model", "classname" );

        for ( i = 0; i < models.size; i++ )
        {
            m = models[i];

            if ( isdefined( m.model ) && m.model == "collision_wall_128x128x10_standard" && distance( m.origin, ( 11216.3, 8188, -432 ) ) < 40 )
            {
                level.wh_bench_text = "bench wall: removed at " + m.origin;
                m delete();
                return;
            }
        }
    }
}

// ------------------------------------------------------------------
//  Map jumps out of the zombies' routes (the zone's list, level.wh_cuts): a zombie wall that only cuts
//  paths (not solid) across the jump's middle takes it out of their routes (unlinking the nodes doesn't
//  take: measured, still linked after); wh_traverse_gate is the backstop. Set once, never switched.
// ------------------------------------------------------------------

wh_cut_climbs()
{
    flag_wait( "zones_initialized" );
    level.wh_cut_text = "";
    level.wh_cut_nodes = [];
    done = 0;

    for ( c = 0; c < level.wh_cuts.size; c++ )
    {
        start = wh_find_begin( level.wh_cuts[c][0], level.wh_cuts[c][1] );

        if ( !isdefined( start ) || !isdefined( start.target ) )
        {
            level.wh_cut_text = level.wh_cut_text + " MISSING " + level.wh_cuts[c][1] + " " + level.wh_cuts[c][0];
            continue;
        }

        ends = getnodearray( start.target, "targetname" );
        level.wh_cut_nodes[level.wh_cut_nodes.size] = start;
        done++;

        if ( ends.size > 0 )
        {
            a = start.origin;
            b = ends[0].origin;
            mid = ( a + b ) * 0.5;
            way = vectornormalize( ( b[0] - a[0], b[1] - a[1], 0 ) );
            across = ( 0 - way[1], way[0], 0 );
            low = a[2];

            if ( b[2] < low )
                low = b[2];

            base = ( mid[0], mid[1], low - 30 );
            scripts\zm\bfr::pc_spawn_zombie_wall( base - across * 20, base + across * 20, 1 );
        }
    }

    level.wh_cut_text = "cut " + done + " of " + level.wh_cuts.size + level.wh_cut_text;
}

wh_find_begin( pos, script )
{
    nodes = getanynodearray( pos, 24 );
    best = undefined;

    for ( i = 0; i < nodes.size; i++ )
    {
        if ( isdefined( nodes[i].animscript ) && nodes[i].animscript == script && isdefined( nodes[i].target ) )
        {
            if ( !isdefined( best ) || distance( nodes[i].origin, pos ) < distance( best.origin, pos ) )
                best = nodes[i];
        }
    }

    return best;
}

// ------------------------------------------------------------------
//  The new boarded window (the user, 2026-11-30): one of the map's own windows moved into the opening in
//  the corner by the grenades (it has the map's window climb, zm_mantle_over_40, like the game's own
//  windows: the window's barrier stands on that climb's begin node, as power_baricade3's does). Its
//  zombies spawn at the foot of the stairs outside it and are the game's own window zombies: up to it,
//  tear the boards, climb in, rebuilt from inside as any window.
// ------------------------------------------------------------------

wh_new_window()
{
    wait 0.05;
    pos = ( 11648, 8759, -545 );
    goal = scripts\zm\bfr::fr_zb_moved( pos, ( 0, 270, 0 ), pos );

    if ( !isdefined( goal ) )
    {
        level.wh_window_text = "new window: NO SPARE WINDOW";
        return;
    }

    // Its rebuild prompt as the game's windows have it: 44 in from the window, 8 down, 36 round, 64 high.
    loc = spawnstruct();
    loc.origin = pos + ( 0, -44, -8 );
    loc.angles = ( 0, 270, 0 );
    loc.radius = 36;
    loc.height = 64;
    goal.trigger_location = loc;
    goal.script_string = "wh_window";
    level.wh_window = goal;
    level.wh_window_text = "new window: moved " + goal.zbarrier.origin;
}

// ------------------------------------------------------------------
//  Zombie spawns: the zone's kinds (level.wh_spawn_kinds), each the same share of the game's list.
// ------------------------------------------------------------------

wh_spot( pos, kind, rise, yaw )
{
    fl = wh_floor( pos, 40, 160 );

    if ( isdefined( fl ) )
        pos = fl;

    spot = spawnstruct();
    spot.origin = pos;
    spot.angles = ( 0, yaw, 0 );
    spot.script_noteworthy = "spawn_location";
    spot.script_string = "find_flesh";

    if ( rise )
        spot.script_noteworthy = "riser_location";

    spot.is_enabled = 1;
    spot.wh_kind = kind;
    return spot;
}

wh_spawns()
{
    flag_wait( "zones_initialized" );
    flag_wait( "fr_challenge_ready" );

    while ( !isdefined( level.wh_window_text ) )
        wait 0.05;

    spots = [];

    for ( k = 0; k < level.wh_spawn_kinds.size; k++ )
    {
        kind = level.wh_spawn_kinds[k];
        spot = undefined;

        if ( kind == "outside" )
            spot = wh_spot( ( 10736, 8040, -520 ), kind, 1, 90 );
        else if ( kind == "ground" )
            spot = wh_spot( ( 11075, 8905, -560 ), kind, 1, 300 );
        else if ( kind == "newwin" && isdefined( level.wh_window ) )
        {
            // At the foot of the flight of stairs outside the window (they run down east from it, -575
            // to about -720; measured): the game's own window zombie (no rise), for it alone. It comes up
            // the stairs to the window (the user: not out of thin air right behind it, 2026-11-30).
            spot = wh_spot( ( 11915, 8780, -690 ), kind, 0, 180 );
            spot.script_string = "wh_window";
        }
        else if ( kind == "window" )
        {
            structs = getstructarray( "zone_pow_warehouse_spawners", "targetname" );

            for ( i = 0; i < structs.size; i++ )
            {
                if ( isdefined( structs[i].script_string ) && structs[i].script_string == "power_baricade3" )
                    spot = structs[i];
            }

            if ( isdefined( spot ) )
            {
                spot.is_enabled = 1;
                spot.wh_kind = kind;
            }
        }

        if ( isdefined( spot ) )
            spots[spots.size] = spot;
    }

    level.wh_spawn_list = spots;
    level.wh_spawn_text = "spawns:";

    // The window out of the players' reach this zone: no boards (zombies come straight through).
    if ( level.wh_no_boards == "newwin" && isdefined( level.wh_window ) )
        wh_open_window( level.wh_window );
    else if ( level.wh_no_boards == "window" )
    {
        for ( i = 0; i < level.exterior_goals.size; i++ )
        {
            if ( isdefined( level.exterior_goals[i].script_string ) && level.exterior_goals[i].script_string == "power_baricade3" )
                wh_open_window( level.exterior_goals[i] );
        }
    }

    for ( i = 0; i < spots.size; i++ )
        level.wh_spawn_text = level.wh_spawn_text + " " + spots[i].wh_kind + " " + spots[i].origin;

    // Where zombies run off to while you're down: the player spawns (inside, on the zone's half).
    level.pc_flee_spots = [];
    keys = getarraykeys( level.pc_spawn_origins );

    for ( i = 0; i < keys.size; i++ )
    {
        s = spawnstruct();
        s.origin = level.pc_spawn_origins[keys[i]];
        s.angles = ( 0, 0, 0 );
        level.pc_flee_spots[level.pc_flee_spots.size] = s;
    }

    if ( isdefined( level.create_spawner_list_func ) )
    {
        level.wh_game_spawner_list = level.create_spawner_list_func;
        level.create_spawner_list_func = ::wh_create_spawner_list;
    }

    if ( level.fr_setup_mode )
        scripts\zm\bfr::cs_setup_hud_update_all();
}

wh_open_window( goal )
{
    if ( !isdefined( goal ) || !isdefined( goal.zbarrier ) )
        return;

    count = goal.zbarrier getnumzbarrierpieces();

    for ( p = 0; p < count; p++ )
        goal.zbarrier setzbarrierpiecestate( p, "open" );

    level.wh_window_text = level.wh_window_text + " | no boards: " + goal.zbarrier.origin;
}

// The zone's spawns, in place of the game's list.
wh_create_spawner_list( zkeys )
{
    [[ level.wh_game_spawner_list ]]( zkeys );

    if ( isdefined( level.wh_spawn_list ) && level.wh_spawn_list.size > 0 )
    {
        level.zombie_spawn_locations = level.wh_spawn_list;

        // (Double Side: only the side that's due, wh_ds_list.)
        if ( is_true( level.wh_ds ) )
            level.zombie_spawn_locations = wh_ds_list();
    }

    if ( isdefined( level.pc_flee_spots ) && level.pc_flee_spots.size > 0 )
        level.enemy_dog_locations = level.pc_flee_spots;
}

// ------------------------------------------------------------------
//  ROUTES (2026-12-01, the user: "get to the root of it, not bandaids")
//    Measured with the room bare (a sprinting zombie walked between the room's spots): the game's own
//    routes are right everywhere but three places, where the map has no way, or one it won't use:
//      - down off the M14 platform onto the hanging catwalk: none. M14 platform to the grenades went up
//        the west stairs, along the north strip, over the lava jump, round the walkway and down: 16 s;
//      - up the ledge by the power door stairs: none (only the jump down). Ledge foot to the grenades went
//        up the stairs to the Olympia, onto the walkway and down onto the catwalk: 7.5 s;
//      - the lava jump westwards: the game only takes it when it's going just across (measured: from the
//        walkway's end to the platform it went round by the catwalk instead, 11 s).
//    And in a horde the game reroutes the ones behind round a busy jump (measured: zombies on the catwalk,
//    you on the stairs, the ledge's jump down busy: they went back up the catwalk's jump and round by the
//    lava jump), so a zombie that's in another part of the room from you can't be left to it either.
//    So the room is a small map of spots joined by walks and jumps (wh_graph_init), in parts (wh_region),
//    and for each player, five times a second, the quickest way from every spot to them (wh_route_tick).
//    A zombie in the same part of the room as its player: the game's own chase, unchanged. In another part:
//    its goal is the way out of its part on its quickest way to you, through the game's own chase
//    (level.enemy_location_override_func, asked every repath; it's never taken off its chase): the start
//    of the next jump and then just past it (the game's own jumps), the spot it jumps from (the room's
//    own: wh_vj_watch), or the next part's spot (a walk).
//    Co-op: each zombie goes for the player quickest to reach by those ways (not the nearest in a straight
//    line, which the pit makes wrong), and keeps them unless another is clearly quicker.
// ------------------------------------------------------------------

wh_graph_init()
{
    level.wh_gn = [];
    level.wh_ge = [];
    level.wh_in = [];
    level.wh_reg_nodes = [];
    level.wh_vjumps = 0;
    level.wh_vj_count = [];
    level.wh_stale_fixed = 0;

    // The spots (their region, wh_region).
    wh_node( ( 10800, 8340, -407 ), "P" );    //  0 the M14 platform
    wh_node( ( 10928, 8445, -407 ), "P" );    //  1 the top of the catwalk's jump
    wh_node( ( 10736, 8175, -407 ), "P" );    //  2 the top of the jump up from outside
    wh_node( ( 10660, 8470, -407 ), "P" );    //  3 the foot of the west stairs
    wh_node( ( 10660, 8630, -351 ), "PN" );   //  4 the top of the west stairs
    wh_node( ( 10680, 8800, -351 ), "PN" );   //  5 the north strip's west end
    wh_node( ( 11010, 8870, -357 ), "PN" );   //  6 the lava jump's M14 end
    wh_node( ( 10629, 8890, -351 ), "PN" );   //  7 inside the game's window
    wh_node( ( 11150, 8870, -357 ), "U" );    //  8 the lava jump's Olympia end
    wh_node( ( 11292, 8770, -350 ), "U" );    //  9 the walkway's corner
    wh_node( ( 11292, 8560, -415 ), "U" );    // 10 the drop onto the catwalk
    wh_node( ( 11330, 8360, -487 ), "UO" );   // 11 the Olympia's floor
    wh_node( ( 11475, 8315, -489 ), "S" );    // 12 the top of the stairs
    wh_node( ( 11725, 8388, -624 ), "S" );    // 13 the foot of the ledge
    wh_node( ( 11860, 8347, -745 ), "S" );    // 14 the power door
    wh_node( ( 10975, 8445, -534 ), "L" );    // 15 the foot of the catwalk's jump (the catwalk: the floor below's part)
    wh_node( ( 11200, 8495, -567 ), "L" );    // 16 where the drop lands
    wh_node( ( 11310, 8640, -578 ), "L" );    // 17 the floor below
    wh_node( ( 11446, 8613, -575 ), "L" );    // 18 the grenades
    wh_node( ( 11649, 8679, -575 ), "L" );    // 19 inside the new window
    wh_node( ( 11725, 8450, -576 ), "L" );    // 20 the top of the ledge
    wh_node( ( 11120, 8890, -575 ), "LG" );   // 21 under the lava jump
    wh_node( ( 10736, 8060, -553 ), "O" );    // 22 outside, below the M14
    wh_node( ( 11850, 8775, -670 ), "CL" );   // 23 outside the new window

    // Walks (both ways; their length, plus a little for stairs and corners). Not straight over the pit.
    wh_walks( array( 0, 1, 0, 2, 0, 3, 1, 2, 1, 3, 2, 3 ), 0 );
    wh_walks( array( 4, 5, 4, 7, 5, 6, 5, 7, 6, 7 ), 0 );
    wh_walks( array( 3, 4 ), 30 );
    wh_walks( array( 8, 9, 9, 10 ), 0 );
    wh_walks( array( 10, 11, 11, 12, 12, 13, 13, 14, 12, 14 ), 20 );
    wh_walks( array( 15, 16 ), 0 );
    wh_walks( array( 16, 17, 16, 18, 16, 19, 16, 20, 17, 18, 17, 19, 17, 20, 18, 19, 18, 20, 19, 20 ), 0 );
    wh_walks( array( 21, 17 ), 60 );

    // The map's own jumps and climbs (one way; their cost about how long the take is, as a walk at a
    // sprint: 135 a second; where the map's jump starts and ends). The zones they're on in (0 Default,
    // 1 M14 Side, 2 Olympia Side, 3 Double Side).
    wh_jump( wh_edge( 15, 1, 370, "map", array( 0, 1, 3 ) ), ( 10977.9, 8445.5, -534.9 ), ( 10909.2, 8445.4, -407.9 ) );     // the catwalk's jump up (2.75 s)
    wh_jump( wh_edge( 10, 16, 170, "map", array( 0, 1, 2, 3 ) ), ( 11291, 8530, -415.9 ), ( 11206, 8496, -568 ) );          // the drop off the walkway onto the catwalk
    wh_jump( wh_edge( 20, 13, 135, "map", array( 0, 1, 2, 3 ) ), ( 11725.5, 8440.9, -575.9 ), ( 11725.6, 8388.2, -624.2 ) ); // the ledge's jump down
    wh_jump( wh_edge( 22, 2, 240, "map", array( 0, 1, 2, 3 ) ), ( 10736.5, 8110.1, -541.9 ), ( 10736.4, 8178.8, -407.9 ) );  // up from outside
    wh_jump( wh_edge( 23, 19, 250, "map", array( 0, 1, 2, 3 ) ), ( 11648, 8759, -575.9 ), ( 11648, 8675, -575.9 ) );         // in through the new window
    // The room's own jumps: the spot it jumps from, facing, the takes (the first one this zombie has), where
    // it lands, and how far to either side of that line it may jump from (so a crowd jumps side by side,
    // several at once).
    e = wh_edge( 1, 15, 160, "virt", array( 0, 2, 3 ) );     // down off the platform onto the catwalk
    e.from = ( 10928, 8445, -407 );
    e.yaw = 0;
    e.takes = array( "jump_down_127", "jump_down_96" );
    e.to = ( 11000, 8445, -534 );
    e.lat = 8;    // (the catwalk below is only 36 wide where a zombie can stand)
    e.name = "down";
    level.wh_down_edge = e;
    // The lava jump, both ways (Default): the map's own (zm_jump_across_120), one zombie at a time, as the
    // fourth pass had it. (The fifth pass made it one of the room's own jumps, a crowd at once: the whole
    // horde followed you over. The user, 2026-12-02: undo it, they split about half and half again, over
    // the lava and round by the catwalk.) Then (the user, 2026-12-02, later: they ran in circles at the
    // Olympia side's end of it): no steering to it at all, the game's own chase. It stays in the spot map
    // only for the costs (who goes for whom, the other ways); a zombie whose way out is the lava jump is
    // left to the game (wh_route_goal, e.lava).
    e = wh_edge( 6, 8, 270, "map", array( 0 ) );
    e.lava = 1;
    wh_jump( e, ( 11020, 8844, -358 ), ( 11140, 8844, -358 ) );
    e.name = "lava east";
    e = wh_edge( 8, 6, 270, "lava", array( 0 ) );
    wh_jump( e, ( 11140, 8896, -358 ), ( 11020, 8896, -358 ) );
    e.lava = 1;
    e.name = "lava west";
    e = wh_edge( 13, 20, 200, "virt", array( 0, 2, 3 ) );    // up the ledge by the power door stairs
    e.from = ( 11725, 8386, -624 );
    e.yaw = 90;
    e.takes = array( "jump_up_48_grabbed", "jump_up_127" );
    e.to = ( 11725, 8445, -576 );
    e.lat = 10;
    e.name = "ledge";
    // (While you're down on the platform, solo: some off it to the outside, as well as down onto the catwalk.)
    e = spawnstruct();
    e.from = ( 10609, 8178, -407 );
    e.yaw = 270;
    e.takes = array( "jump_down_127", "jump_down_96" );
    e.to = ( 10609, 8085, -545 );
    e.name = "outside";
    level.wh_out_edge = e;
}

wh_node( pos, reg )
{
    n = spawnstruct();
    n.origin = pos;
    n.reg = reg;
    i = level.wh_gn.size;
    level.wh_gn[i] = n;
    level.wh_in[i] = [];

    if ( !isdefined( level.wh_reg_nodes[reg] ) )
        level.wh_reg_nodes[reg] = [];

    level.wh_reg_nodes[reg][level.wh_reg_nodes[reg].size] = i;
}

wh_walks( pairs, extra )
{
    for ( i = 0; i < pairs.size; i = i + 2 )
    {
        a = pairs[i];
        b = pairs[i + 1];
        cost = distance( level.wh_gn[a].origin, level.wh_gn[b].origin ) + extra;
        wh_edge( a, b, cost, "walk", undefined );
        wh_edge( b, a, cost, "walk", undefined );
    }
}

wh_jump( e, from, to )
{
    e.from = from;
    e.to = to;
}

wh_edge( a, b, cost, kind, zones )
{
    e = spawnstruct();
    e.a = a;
    e.b = b;
    e.cost = cost;
    e.kind = kind;
    e.special = kind == "lava" || kind == "virt";
    e.on = !isdefined( zones ) || isinarray( zones, level.fr_zone );
    k = level.wh_ge.size;
    e.id = k;
    level.wh_ge[k] = e;
    level.wh_in[b][level.wh_in[b].size] = k;
    return e;
}

// Which part of the room a spot is in (undefined: in the air over the pit, mid-jump, somewhere else).
wh_region( p )
{
    x = p[0];
    y = p[1];
    z = p[2];

    if ( z < -760 || z > -300 )
        return undefined;

    // Outside, below the M14 platform's south edge.
    if ( y < 8118 && x < 10900 )
    {
        if ( z < -470 )
            return "O";

        return undefined;
    }

    // Outside the new window (its stairs).
    if ( x > 11600 && y > 8765 )
        return "CL";

    // The stairs from the Olympia's floor down to the power door (the ledge's top, in the hole in the
    // wall, is the floor below's).
    if ( x > 11470 && y < 8440 && z < -480 )
    {
        // (The hole's floor, x 11680-11770, right to its lip at y 8405; the stairs there are at -620.)
        if ( x > 11680 && x < 11770 && y > 8396 && z > -600 )
            return "L";

        return "S";
    }

    // The Olympia's floor (out to its west edge at about 11170, measured: the Double Side's Olympia spawn
    // stands at 11238).
    if ( x > 11160 && x <= 11480 && y < 8440 && z > -500 && z < -460 )
        return "UO";

    // The walkway: up from the Olympia's floor and round to the lava jump's east end.
    if ( x > 11090 && y >= 8420 && z > -480 )
        return "U";

    // The M14 platform: the north strip and the west walkway (up its stairs), and the main floor.
    if ( x < 11090 && z > -425 )
    {
        if ( y > 8560 || ( x < 10720 && y > 8500 && z > -400 ) )
            return "PN";

        return "P";
    }

    // The hanging catwalk: one with the floor below it slopes down onto (a zombie on it chases you there
    // as anywhere on that floor).
    if ( x < 11180 && y > 8400 && y < 8530 && z < -500 && z > -575 )
        return "L";

    // The floor below; the far corner under the lava jump on its own (the pit's between).
    if ( y > 8400 && z < -540 && z > -610 )
    {
        if ( x < 11260 && y > 8760 )
            return "LG";

        return "L";
    }

    return undefined;
}

// For each player in the game, five times a second: the quickest way from every spot to them (wh_paths).
wh_route_tick()
{
    level endon( "end_game" );
    level.wh_tab = [];
    flag_wait( "initial_blackscreen_passed" );

    for ( ;; )
    {
        wait 0.2;
        players = get_players();

        for ( i = 0; i < players.size; i++ )
        {
            p = players[i];

            if ( p.sessionstate != "playing" )
                continue;

            reg = wh_region( p.origin );

            // (In the air, over the pit: where they last stood.)
            if ( isdefined( reg ) )
            {
                p.wh_reg = reg;
                p.wh_regpos = p.origin;
            }

            if ( !isdefined( p.wh_reg ) )
                continue;

            t = spawnstruct();
            t.reg = p.wh_reg;
            t.pos = p.wh_regpos;
            t.all = wh_paths( t.pos, t.reg, 1 );
            level.wh_tab[p getentitynumber()] = t;
        }
    }
}

// The quickest way from every spot to pos (in region reg): .dist[spot], and .nxt[spot] the way to take
// from it (-2: straight on to pos, -1: no way). With specials 0, without the room's own ways.
wh_paths( pos, reg, specials )
{
    n = level.wh_gn.size;
    dist = [];
    nxt = [];
    done = [];

    for ( i = 0; i < n; i++ )
    {
        dist[i] = 999999;
        nxt[i] = -1;
        done[i] = 0;
    }

    ids = level.wh_reg_nodes[reg];

    for ( k = 0; k < ids.size; k++ )
    {
        dist[ids[k]] = distance( pos, level.wh_gn[ids[k]].origin );
        nxt[ids[k]] = -2;
    }

    for ( it = 0; it < n; it++ )
    {
        best = -1;

        for ( i = 0; i < n; i++ )
        {
            if ( !done[i] && dist[i] < 999999 && ( best < 0 || dist[i] < dist[best] ) )
                best = i;
        }

        if ( best < 0 )
            break;

        done[best] = 1;
        ins = level.wh_in[best];

        for ( k = 0; k < ins.size; k++ )
        {
            e = level.wh_ge[ins[k]];

            if ( !e.on || ( e.special && !specials ) )
                continue;

            c = dist[best] + e.cost;

            if ( c < dist[e.a] )
            {
                dist[e.a] = c;
                nxt[e.a] = ins[k];
            }
        }
    }

    r = spawnstruct();
    r.dist = dist;
    r.nxt = nxt;
    return r;
}

// The zombies' goal, each repath (level.enemy_location_override_func): where the game would send it
// unless one of the room's own ways is its quickest to the player.
wh_goal( zombie, enemy )
{
    goal = enemy.origin;

    if ( isdefined( level.wh_old_goal ) )
        goal = [[ level.wh_old_goal ]]( zombie, enemy );

    if ( !is_true( level.wh_routes ) || !isplayer( enemy ) )
        return goal;

    g = zombie wh_route_goal( enemy );

    if ( isdefined( g ) )
        return g;

    // The game's chase: to where you are, unless that's off their paths (wh_reach_spot).
    if ( is_true( level.wh_reach_fix ) )
    {
        spot = wh_reach_spot( enemy );

        if ( distancesquared( spot, enemy.origin ) > 1 )
            return spot;
    }

    return goal;
}

// ------------------------------------------------------------------
//  Off the zombies' paths (v1.2.1; the user, 2026-12-04: on the first flight of stairs up from the
//  Olympia's floor, against the railing, zombies ran off down the power door stairs towards the ledge,
//  then came back). Given a goal they can't path to (you up against or on the railing, in the air), the
//  game's zombies give up on you (bad_path) and go to your breadcrumbs, which are right where you were,
//  just as unreachable, and then to your respawn spot, down the power door stairs; a moment later they
//  look for you again and come back. The Church's fix (ch_reach_spot): send them to the path node nearest
//  you, in your part of the room, instead.
// ------------------------------------------------------------------

// Where zombies should run for a player: the player's own spot if they're standing on the zombies' paths
// (on the ground, a path node within 48 at their height), else the path node nearest them that's level
// with them or below (not more than 120 down), in the part of the room they're in (wh_region: so never
// the floor under the stairs). Worked out at most every 0.2 s per player.
wh_reach_spot( player )
{
    if ( isdefined( player.wh_reach_time ) && gettime() - player.wh_reach_time < 200 && isdefined( player.wh_reach ) )
        return player.wh_reach;

    player.wh_reach_time = gettime();
    player.wh_reach = player.origin;

    if ( player isonground() )
    {
        nodes = getanynodearray( player.origin, 48 );

        for ( i = 0; i < nodes.size; i++ )
        {
            if ( abs( nodes[i].origin[2] - player.origin[2] ) < 20 )
                return player.wh_reach;
        }
    }

    nodes = wh_nodes_near( player, 1 );
    best = undefined;

    for ( i = 0; i < nodes.size; i++ )
    {
        if ( !isdefined( best ) || distancesquared( nodes[i].origin, player.origin ) < distancesquared( best.origin, player.origin ) )
            best = nodes[i];
    }

    if ( isdefined( best ) )
        player.wh_reach = best.origin;

    return player.wh_reach;
}

// The path nodes within 200 of a player, level with them or up to 120 under them, in the part of the room
// they're in (where they last stood, if they're in the air). With any 1: if none is in their part, any
// of them not more than 60 under them (a spot between two parts, the foot of the stairs).
wh_nodes_near( player, any )
{
    nodes = getanynodearray( player.origin, 200 );
    ok = [];
    near = [];

    for ( i = 0; i < nodes.size; i++ )
    {
        dz = player.origin[2] - nodes[i].origin[2];

        if ( dz < -20 || dz > 120 )
            continue;

        reg = wh_region( nodes[i].origin );

        if ( isdefined( player.wh_reg ) && isdefined( reg ) && reg == player.wh_reg )
            ok[ok.size] = nodes[i];
        else if ( dz <= 60 )
            near[near.size] = nodes[i];
    }

    if ( ok.size == 0 && is_true( any ) )
        return near;

    return ok;
}

// The player's breadcrumbs (where the game sends zombies that can't path to the player; when every one
// fails, they run to your respawn spot). The game's own are spots right where you were, up on the railing
// or in mid-air too. These are the walkable spot for you now and the path nodes nearest you in your part
// of the room. (The game asks every 0.1 s whether to store one; this stores the list itself and returns 0,
// as the Church's ch_store_crumbs.)
wh_store_crumbs( store )
{
    if ( !store || isdefined( self.wh_last_crumb ) && distancesquared( self.origin, self.wh_last_crumb ) < 576 )
        return 0;

    self.wh_last_crumb = self.origin;
    crumbs = [];
    crumbs[0] = wh_reach_spot( self );
    nodes = wh_nodes_near( self, 1 );

    for ( i = 0; i < nodes.size && crumbs.size < 10; i++ )
        crumbs[crumbs.size] = nodes[i].origin;

    self.zombie_breadcrumbs = crumbs;
    return 0;
}

wh_route_goal( enemy )
{
    if ( is_true( self.wh_jumping ) )
        return self.wh_goal_at;

    if ( !isdefined( level.wh_tab ) || !scripts\zm\bfr::fr_is_normal_zombie( self ) )
        return undefined;

    t = level.wh_tab[enemy getentitynumber()];

    if ( !isdefined( t ) )
        return undefined;

    reg = wh_region( self.origin );

    if ( !isdefined( reg ) )
    {
        // (Mid-climb, mid-jump: still where it was going.)
        if ( is_true( self.is_traversing ) && isdefined( self.wh_goal_at ) )
            return self.wh_goal_at;

        self wh_route_clear();
        return undefined;
    }

    // Same part of the room as the player: the game's chase.
    if ( reg == t.reg )
    {
        self wh_route_clear();
        return undefined;
    }

    // The way out of this part of the room on its quickest way to the player.
    ids = level.wh_reg_nodes[reg];
    best = undefined;
    bc = 999999;

    for ( k = 0; k < ids.size; k++ )
    {
        e = wh_first_exit( t, ids[k] );

        if ( !isdefined( e ) )
            continue;

        c = distance( self.origin, level.wh_gn[ids[k]].origin ) + t.all.dist[ids[k]];

        if ( c < bc )
        {
            bc = c;
            best = e;
        }
    }

    if ( !isdefined( best ) )
    {
        self wh_route_clear();
        return undefined;
    }

    // (It keeps the way it's on unless another is clearly quicker: no flicking between two much the same.
    // And for a moment once it's chosen, even if it strays into the next part over: at the stairs' top
    // two ways are much the same, down them and up the ledge or back over the walkway and down, and they
    // turned back and forth there, measured.)
    if ( isdefined( self.wh_special ) && self.wh_special != best.id && isdefined( self.wh_commit_t ) )
    {
        cur = level.wh_ge[self.wh_special];

        if ( cur.on && gettime() - self.wh_commit_t < 2500 && self.wh_commit_reg == t.reg && level.wh_gn[cur.b].reg != reg )
            best = cur;
        else if ( cur.on && level.wh_gn[cur.a].reg == reg && t.all.dist[cur.b] < 999999 )
        {
            if ( distance( self.origin, level.wh_gn[cur.a].origin ) + cur.cost + t.all.dist[cur.b] < bc + 80 )
                best = cur;
        }
    }

    // It picks its way out of this part of the room once and sticks to it while it's still in this part
    // (the user, 2026-12-02: "pick a path and stick to it"; some turned back and forth a couple of times
    // between the lava jump and the catwalk as you moved). Only a way far worse than the best now (by
    // more than 400, about three seconds at a sprint) is given up. The lava jump (the game's chase) counts.
    if ( isdefined( self.wh_pick ) && isdefined( self.wh_pick_reg ) && self.wh_pick_reg == reg && self.wh_pick != best.id )
    {
        cur = level.wh_ge[self.wh_pick];

        if ( cur.on && level.wh_gn[cur.a].reg == reg && t.all.dist[cur.b] < 999999 )
        {
            if ( distance( self.origin, level.wh_gn[cur.a].origin ) + cur.cost + t.all.dist[cur.b] < bc + 400 )
                best = cur;
        }
    }

    self.wh_pick = best.id;
    self.wh_pick_reg = reg;
    e = best;

    // A walk straight into the player's part: the game's chase (a spot of the way there is no goal when
    // they're just the other side of it). The lava jump: the game's chase too (no steering over it).
    if ( ( e.kind == "walk" && level.wh_gn[e.b].reg == t.reg ) || is_true( e.lava ) )
    {
        self wh_route_clear();
        return undefined;
    }

    if ( !isdefined( self.wh_special ) || self.wh_special != e.id )
    {
        self.wh_commit_t = gettime();
        self.wh_commit_reg = t.reg;
    }

    if ( e.kind == "virt" && isdefined( self.wh_vj_cool ) && gettime() < self.wh_vj_cool )
    {
        self wh_route_clear();
        return undefined;
    }

    if ( e.kind == "virt" )
    {
        // The room's own jump: to the spot it jumps from (its own place along the edge), right onto it
        // (wh_vj_watch).
        self.wh_vj = e.id;
        self.goalradius = 12;
        goal = wh_vj_spot( e, self.origin, e.from );
    }
    else
    {
        if ( isdefined( self.wh_vj ) )
            self.goalradius = 32;

        self.wh_vj = undefined;

        // A walk into the next part: to its spot. One of the map's jumps: to where it starts, then just
        // past it (the game takes the jump for a goal that close; from further off it would go round
        // another way if the jump's busy with others: measured).
        // (Near it once within 100, until back out past 160: a zombie jostled in the crowd round 100
        // had its goal flicking between the two and stood there, measured.)
        if ( e.kind == "walk" )
            goal = level.wh_gn[e.b].origin;
        else
        {
            d = distance2d( self.origin, e.from );

            if ( !isdefined( self.wh_near_jump ) || self.wh_near_jump != e.id )
            {
                if ( d < 100 )
                    self.wh_near_jump = e.id;
            }
            else if ( d > 160 )
                self.wh_near_jump = undefined;

            if ( isdefined( self.wh_near_jump ) && self.wh_near_jump == e.id )
                goal = e.to;
            else
                goal = e.from;
        }
    }

    self.wh_special = e.id;
    self.wh_goal_at = goal;
    return goal;
}

// From a spot, along the quickest way to the player: the first way into another part of the room.
wh_first_exit( t, i )
{
    for ( step = 0; step < 40; step++ )
    {
        k = t.all.nxt[i];

        if ( k < 0 )
            return undefined;

        e = level.wh_ge[k];

        if ( level.wh_gn[e.a].reg != level.wh_gn[e.b].reg )
            return e;

        i = e.b;
    }

    return undefined;
}

wh_route_clear()
{
    if ( isdefined( self.wh_vj ) )
        self.goalradius = 32;

    self.wh_vj = undefined;
    self.wh_special = undefined;
    self.wh_goal_at = undefined;
}

// Who a zombie goes for (level.closest_player_override; co-op): the player quickest to reach by the room's
// ways. It keeps the one it's after unless another is clearly quicker.
wh_closest_player( origin, players )
{
    // Double Side: a zombie goes for the players on its own side while any of them is up (the list is
    // only players up and playing), and to the other side only once they're all down (the user, v1.2).
    // Its side is where it stands.
    if ( is_true( level.wh_ds ) && players.size > 1 && isdefined( self.animname ) && self.animname == "zombie" )
    {
        mine = [];
        side = wh_ds_side( self.origin );

        for ( i = 0; i < players.size; i++ )
        {
            if ( wh_ds_side( players[i].origin ) == side )
                mine[mine.size] = players[i];
        }

        if ( mine.size > 0 )
            players = mine;

        if ( players.size == 1 )
            return players[0];
    }

    if ( !is_true( level.wh_routes ) || players.size < 2 || !isdefined( self.animname ) || self.animname != "zombie" || !isai( self ) || !isdefined( level.wh_tab ) )
        return getclosest( origin, players );

    reg = wh_region( self.origin );

    if ( !isdefined( reg ) )
    {
        if ( isdefined( self.favoriteenemy ) && isinarray( players, self.favoriteenemy ) )
            return self.favoriteenemy;

        return getclosest( origin, players );
    }

    best = undefined;
    bc = 0;
    cur = undefined;
    cc = 0;

    for ( i = 0; i < players.size; i++ )
    {
        p = players[i];
        c = self wh_cost_to( p, reg );

        if ( !isdefined( best ) || c < bc )
        {
            best = p;
            bc = c;
        }

        if ( isdefined( self.favoriteenemy ) && p == self.favoriteenemy )
        {
            cur = p;
            cc = c;
        }
    }

    if ( isdefined( cur ) && cc < bc * 1.25 + 150 )
        return cur;

    return best;
}

wh_cost_to( p, reg )
{
    t = level.wh_tab[p getentitynumber()];

    if ( !isdefined( t ) )
        return distance( self.origin, p.origin ) * 1.5;

    if ( reg == t.reg )
        return distance( self.origin, p.origin );

    ids = level.wh_reg_nodes[reg];
    c = 999999;

    for ( k = 0; k < ids.size; k++ )
    {
        d = distance( self.origin, level.wh_gn[ids[k]].origin ) + t.all.dist[ids[k]];

        if ( d < c )
            c = d;
    }

    return c;
}

// The room's own jumps: a zombie whose goal is a jump's spot (wh_vj) jumps once it's on it (or it's right
// by it and stopped: others crowd the spot).
wh_vj_watch()
{
    level endon( "end_game" );

    for ( ;; )
    {
        wait 0.05;
        zs = getaiarray( level.zombie_team );

        for ( i = 0; i < zs.size; i++ )
        {
            z = zs[i];

            if ( !isalive( z ) )
                continue;

            // A climb the game cut short (its script ended before its last lines) leaves a zombie marked
            // mid-climb, with no gravity and no collision, until its next climb (measured, 8 s and more;
            // one stood on the spot it jumps down from, never jumping). No climb takes 4 s: put right.
            if ( is_true( z.is_traversing ) && !is_true( z.wh_jumping ) )
            {
                if ( !isdefined( z.wh_trav_since ) )
                    z.wh_trav_since = gettime();
                else if ( gettime() - z.wh_trav_since > 4000 )
                {
                    z.is_traversing = 0;
                    z traversemode( "gravity" );
                    z.wh_trav_since = undefined;
                    level.wh_stale_fixed++;
                }
            }
            else
                z.wh_trav_since = undefined;

            // A zombie in the closet outside the new window that's chasing you (not on its way in through
            // the window) can never get in: the window's climb is out of the routes, so zombies tear the
            // boards first (the user, 2026-12-01: "stuck in the little room with the barrier, just trying to
            // run to me"). After a moment: in through the window, the game's own way.
            if ( isdefined( level.wh_window ) && wh_in_closet( z.origin ) && isdefined( z.ai_state ) && z.ai_state == "find_flesh" && !is_true( z.is_traversing ) )
            {
                if ( !isdefined( z.wh_closet_t ) )
                    z.wh_closet_t = gettime();
                else if ( gettime() - z.wh_closet_t > 1500 )
                {
                    z.wh_closet_t = undefined;
                    z thread wh_tear_in();
                }
            }
            else
                z.wh_closet_t = undefined;

            if ( !isdefined( z.wh_vj ) || is_true( z.wh_jumping ) || is_true( z.is_traversing ) )
                continue;

            e = level.wh_ge[z.wh_vj];
            d = distance2d( z.origin, wh_vj_spot( e, z.origin, e.from ) );

            if ( d > 48 || abs( z.origin[2] - e.from[2] ) > 40 )
            {
                z.wh_vj_best = undefined;
                continue;
            }

            // (Right by it and not getting any closer for 0.4 s: jumps from there. Waiting to stand still
            // left ones jostled in the crowd running on the spot, measured.)
            if ( !isdefined( z.wh_vj_best ) || d < z.wh_vj_best - 3 )
            {
                z.wh_vj_best = d;
                z.wh_vj_best_t = gettime();
            }

            if ( d < 16 || gettime() - z.wh_vj_best_t > 400 )
            {
                z.wh_vj_best = undefined;
                z thread wh_vjump( e );
            }
        }
    }
}

// The closet outside the new window (past its boards, y 8759; its stairs run down east).
wh_in_closet( p )
{
    return p[0] > 11600 && p[1] > 8765 && p[2] < -540 && p[2] > -760;
}

// In through the new window, the game's own way (its walk there, the boards, its climb in, then the chase).
wh_tear_in()
{
    self endon( "death" );
    w = level.wh_window;
    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    self notify( "stop_zombie_goto_entrance" );
    self maps\mp\zombies\_zm_spawner::reset_attack_spot();
    wait 0.05;
    self.first_node = w;
    self thread maps\mp\zombies\_zm_spawner::zombie_goto_entrance( w );

    if ( !isdefined( level.wh_tear_ins ) )
        level.wh_tear_ins = 0;

    level.wh_tear_ins++;
}

// A spot of one of the room's jumps (its start, or where it lands) moved to the side to where p is,
// up to the jump's width each way (e.lat): a crowd jumps side by side, not all from one point.
wh_vj_spot( e, p, spot )
{
    if ( !isdefined( e.lat ) || e.lat <= 0 )
        return spot;

    side = ( 0 - sin( e.yaw ), cos( e.yaw ), 0 );
    off = vectordot( ( p[0] - e.from[0], p[1] - e.from[1], 0 ), side );

    if ( off > e.lat )
        off = e.lat;
    else if ( off < 0 - e.lat )
        off = 0 - e.lat;

    return spot + side * off;
}

// One of the room's jumps: from its spot, facing its way, the game's own take; then on the floor where it
// lands, back to its chase (which never stopped).
wh_vjump( e )
{
    self endon( "death" );
    self.wh_jumping = 1;
    self.wh_vj = undefined;
    self.goalradius = 32;
    from = wh_vj_spot( e, self.origin, e.from );
    to = wh_vj_spot( e, self.origin, e.to );
    self forceteleport( ( from[0], from[1], self.origin[2] ), ( 0, e.yaw, 0 ) );
    self wh_play_jump( e.yaw, e.takes );

    // (On the floor where the take left it, if that's by its landing spot; or the landing spot itself.)
    land = wh_floor( ( self.origin[0], self.origin[1], to[2] + 20 ), 40, 60 );

    if ( !isdefined( land ) || distance2d( land, to ) > 40 || abs( land[2] - to[2] ) > 24 )
    {
        land = wh_floor( to + ( 0, 0, 20 ), 40, 60 );

        if ( !isdefined( land ) )
            land = to;
    }

    self forceteleport( land, ( 0, e.yaw, 0 ) );
    self traversemode( "gravity" );
    self.is_traversing = 0;
    self notify( "zombie_end_traverse" );
    self maps\mp\animscripts\zm_run::needsupdate();
    self.wh_jumping = undefined;
    self.wh_special = undefined;
    self.wh_goal_at = undefined;
    self.wh_vj_cool = gettime() + 1500;
    level.wh_vjumps++;

    // Its new goal straight away: still set on the jump's spot it went back up the catwalk's jump, which
    // starts right where this one lands (measured: 4 of 15 went straight back up).
    if ( isdefined( self.favoriteenemy ) && isplayer( self.favoriteenemy ) )
        self setgoalpos( wh_goal( self, self.favoriteenemy ) );

    if ( !isdefined( level.wh_vj_count[e.name] ) )
        level.wh_vj_count[e.name] = 0;

    level.wh_vj_count[e.name]++;
}

// One of the game's own traversal takes, played from where the zombie stands, facing yaw: the first of
// the aliases this zombie has (crawlers: their _crawl takes).
wh_play_jump( yaw, aliases )
{
    crawl = !is_true( self.has_legs );
    state = "zm_traverse";

    if ( crawl )
        state = "zm_traverse_crawl";

    idx = -1;

    for ( i = 0; i < aliases.size && !( isdefined( idx ) && idx >= 0 ); i++ )
    {
        alias = aliases[i];

        if ( crawl )
            alias = alias + "_crawl";

        idx = self getanimsubstatefromasd( state, alias );
    }

    self.is_traversing = 1;
    self notify( "zombie_start_traverse" );
    self traversemode( "nogravity" );
    self traversemode( "noclip" );
    self orientmode( "face angle", yaw );

    if ( isdefined( idx ) && idx >= 0 )
    {
        self animscripted( self.origin, ( 0, yaw, 0 ), state, idx );
        self maps\mp\animscripts\zm_shared::donotetracks( "traverse_anim" );
    }
}

// ------------------------------------------------------------------
//  While you're down on the M14 platform (solo, Quick Revive): of the zombies up there with you, one in
//  three jumps down onto the catwalk and runs off towards the grenades, one in three jumps down outside
//  (the user, 2026-11-30, M14 Side). The rest run off on the platform (BFR's own run-off). Once you're up
//  they come back by the catwalk's jump and the one from outside, as any zombie. (level.fr_exit_func:
//  BFR's run-off asks the room first.)
// ------------------------------------------------------------------

wh_exit()
{
    if ( level.fr_zone == 2 || is_true( level.wh_ds ) || !wh_m14_side( self.origin ) || !scripts\zm\bfr::fr_is_normal_zombie( self ) )
        return 0;

    player = get_players()[0];

    if ( !isdefined( player ) || !wh_m14_side( player.origin ) )
        return 0;

    if ( !isdefined( level.wh_flee_n ) )
        level.wh_flee_n = 0;

    level.wh_flee_n++;
    k = level.wh_flee_n % 3;

    if ( k == 0 )
        return 0;

    e = level.wh_out_edge;
    spot = ( 10700, 7990, -560 );

    if ( k == 1 )
    {
        e = level.wh_down_edge;
        spot = ( 11380, 8640, -576 );
    }

    self thread wh_flee( e, spot );
    return 1;
}

wh_flee( e, spot )
{
    self endon( "death" );
    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    self.goalradius = 12;
    self setgoalpos( e.from );

    for ( t = 0; t < 120 && flag( "wait_and_revive" ) && distance2d( self.origin, e.from ) > 20; t++ )
        wait 0.1;

    if ( flag( "wait_and_revive" ) && distance2d( self.origin, e.from ) < 48 )
    {
        self wh_vjump( e );
        fl = wh_floor( spot, 40, 80 );

        if ( isdefined( fl ) )
            spot = fl;

        self setgoalpos( spot );
    }

    self.goalradius = 32;

    while ( flag( "wait_and_revive" ) )
        wait 0.1;

    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
}

// ------------------------------------------------------------------
//  The real mantle up the ledge by the power door stairs (Default, Olympia Side; the user, 2026-11-30):
//  two of the map's mantle brushes (they only tell the game "you can mantle here"), each good for about
//  30 units along an edge, side by side on the ledge's top edge: the Diner roof hatch's and the bus roof
//  hatch's (neither is used in this room). Measured: a jump at the ledge anywhere along 11695-11749
//  mantles up like any of the map's own.
// ------------------------------------------------------------------

wh_ledge_mantle()
{
    level.wh_ledge_low = wh_floor( ( 11725, 8384, -600 ), 30, 80 );
    level.wh_ledge_top = wh_floor( ( 11725, 8440, -560 ), 30, 80 );

    if ( !is_true( level.wh_mantle ) )
        return;

    flag_wait( "start_zombie_round_logic" );
    diner = getent( "diner_hatch_mantle", "targetname" );

    // (The game's hatch script parks the Diner's away until its hatch is built: wait for that first.)
    for ( i = 0; i < 100 && isdefined( diner ) && !isdefined( diner.start_origin ); i++ )
        wait 0.05;

    wait 0.5;
    names = array( "diner_hatch_mantle", "hatch_mantle" );
    xs = array( 11713, 11741 );
    level.wh_mantle_text = "mantle:";

    for ( i = 0; i < names.size; i++ )
    {
        b = getent( names[i], "targetname" );

        if ( !isdefined( b ) )
        {
            level.wh_mantle_text = level.wh_mantle_text + " no " + names[i];
            continue;
        }

        b unlink();
        b.angles = ( 0, 0, 0 );
        b.origin = ( xs[i], 8421, -581 );
        level.wh_mantle_text = level.wh_mantle_text + " " + b.origin;
    }
}

// ------------------------------------------------------------------
//  No buildable parts in the room: the jet gun's wires lie on the lower floor under the lava jump, too
//  far below the spawns for the shared check (pc_sliquifier_parts). Anything in the warehouse goes.
// ------------------------------------------------------------------

wh_no_parts()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );
    level.wh_parts_removed = 0;

    for ( ;; )
    {
        wait 1;
        pieces = scripts\zm\bfr::pc_all_pieces();

        for ( k = 0; k < pieces.size; k++ )
        {
            if ( !isdefined( pieces[k].model ) )
                continue;

            o = pieces[k].model.origin;

            if ( o[0] > 10350 && o[0] < 12000 && o[1] > 7900 && o[1] < 9150 && o[2] > -800 && o[2] < -150 )
            {
                pieces[k] maps\mp\zombies\_zm_buildables::piece_unspawn();
                level.wh_parts_removed++;
            }
        }
    }
}

// ------------------------------------------------------------------
//  Double Side (the user, v1.2): the M14 Side and the Olympia Side at once, split co-op.
// ------------------------------------------------------------------

// Which side a spot is on: 0 the M14 side (the platform, its north strip and west walkway, and outside
// below it, where its zombies come up), 1 the Olympia side (everything else: the walkway, the Olympia's
// floor, the catwalk and the floor below, the stairs, and the new window's closet).
wh_ds_side( p )
{
    if ( wh_m14_side( p ) || ( p[1] < 8118 && p[0] < 10900 ) )
        return 0;

    return 1;
}

// The side a player plays on: their spawn's (slots 0 and 1 the M14 side's, 2 and 3 the Olympia side's).
wh_player_side()
{
    order = scripts\zm\bfr::pc_spawn_order();

    if ( order.size == 0 )
        return wh_ds_side( self.origin );

    if ( order[self getentitynumber() % order.size] < 2 )
        return 0;

    return 1;
}

// Revives as the game's own, only on your own side: the other side is out of reach (the user, v1.2).
wh_ds_revives()
{
    flag_wait( "initial_blackscreen_passed" );
    level.wh_ds_game_can_revive = level.can_revive;
    level.can_revive = ::wh_ds_can_revive;
}

// (self is the one reviving.)
wh_ds_can_revive( revivee )
{
    if ( isdefined( level.wh_ds_game_can_revive ) && !self [[ level.wh_ds_game_can_revive ]]( revivee ) )
        return false;

    return wh_ds_side( self.origin ) == wh_ds_side( revivee.origin );
}

// A spawn kind's side: outside below the M14 and the game's window on the platform are the M14 side's,
// the new window and the ground under the lava jump the Olympia side's.
wh_kind_side( kind )
{
    if ( isdefined( kind ) && ( kind == "outside" || kind == "window" ) )
        return 0;

    return 1;
}

// The spawn list: only the side that's due (level.wh_ds_next, the one with fewer zombies so far this
// round), its two spawns the same share; both sides while neither is due yet.
wh_ds_list()
{
    if ( !isdefined( level.wh_spawn_list ) )
        return level.zombie_spawn_locations;

    sides = [];
    sides[0] = [];
    sides[1] = [];

    for ( i = 0; i < level.wh_spawn_list.size; i++ )
    {
        s = wh_kind_side( level.wh_spawn_list[i].wh_kind );
        sides[s][sides[s].size] = level.wh_spawn_list[i];
    }

    if ( isdefined( level.wh_ds_next ) && sides[level.wh_ds_next].size > 0 )
        return sides[level.wh_ds_next];

    return level.wh_spawn_list;
}

// Half the zombies on each side (the user, v1.2: "pretty much even"). Every new zombie counts for its
// spawn's side, counted afresh each round; the side with fewer is next (a coin toss when they're even),
// and the list is cut to that side's spawns straight away.
wh_ds_side_watch()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    while ( !isdefined( level.wh_spawn_list ) )
        wait 0.05;

    count = array( 0, 0 );
    round = level.round_number;
    level.wh_ds_counts = count;

    for ( ;; )
    {
        wait 0.05;

        if ( level.round_number != round )
        {
            round = level.round_number;
            count = array( 0, 0 );
        }

        zs = getaiarray( level.zombie_team );
        changed = !isdefined( level.wh_ds_next );

        for ( i = 0; i < zs.size; i++ )
        {
            z = zs[i];

            if ( !isdefined( z ) || is_true( z.wh_ds_counted ) || !isdefined( z.spawn_point ) )
                continue;

            z.wh_ds_counted = 1;
            count[wh_kind_side( z.spawn_point.wh_kind )]++;
            changed = 1;
        }

        level.wh_ds_counts = count;

        if ( !changed )
            continue;

        if ( count[0] < count[1] )
            level.wh_ds_next = 0;
        else if ( count[1] < count[0] )
            level.wh_ds_next = 1;
        else
            level.wh_ds_next = randomint( 2 );

        level.zombie_spawn_locations = wh_ds_list();
    }
}
