// BFR: the Church room (Buried). Its own script, as BFR.gsc is at the game's limit for text and names
// in one script (2026-11-21). BFR.gsc registers the room and finds ch_init here with getfunction;
// this script calls BFR's shared functions by their full path (scripts\zm\bfr::...).
#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\zombies\_zm_utility;

// ------------------------------------------------------------------
//  CHURCH  (Buried)
//    The church with Vulture Aid (not for sale: ch_no_vulture): both floors, an M14 and an Olympia;
//    zones M14 Side / Olympia Side split by a vaulted wall across the middle aisle (2026-11-21). M14 placed in setup
//    mode. Leroy's debris across its only doorway is taken out for a flat wall and double doors (the user,
//    2026-11-21); its zones are switched on by their flag (church_door1). The game's spawns, but none
//    from the graveyard outside, and the two barriers under the awning only while someone's upstairs
//    (the drop-down above them always). No buildable parts in it. The user, 2026-11-20.
// ------------------------------------------------------------------

// Buried turns the Semtex chalk off (disable_fx_zmb_wall_buy_semtex), but the effect is in common_zm.ff,
// which every map loads, so the Church's nades can have the usual grenade chalk. Loaded here, as the map
// starts loading: loaded later (in ch_init) the game crashed on fast_restart (the menu's Restart off the
// defaults; tested 2026-11-21). ch_init puts it in level._effect.
main()
{
    if ( getdvar( "mapname" ) == "zm_buried" )
        level.ch_semtex_fx = loadfx( "maps/zombie/fx_zmb_wall_buy_semtex" );

    // (v1.19: the CIA / CDC switch is off, the code kept below. Players felt zombies were more
    // aggressive after switching (the user, 2026-11-27). Without ch_char_setup nothing here runs: no
    // Graphics > Character row, no models precached, no player dressed. After v1.19 the models and
    // textures are out of the build too: to bring it back, put chars\chars.zone.txt's lines back in
    // mod.zone, ship chars\images again (bfr_char_images) and call it again.)
    // ch_char_setup();
}

// ------------------------------------------------------------------
//  Character: CIA or CDC (Graphics, each player's own; the user, v1.17)
//    Every map. Nuketown and the Farm (the survival maps) have both models themselves and give player
//    1 and 3 the CIA suit, 2 and 4 the CDC hazmat suit; the other maps get them from the mod (mod.ff, the
//    textures in mod.iwd: out of zm_nuked.ff) and dress everyone as the map's own four characters.
//    Default keeps the game's own. Saved per player (fr_gfx_char_<guid>) for this game session.
// ------------------------------------------------------------------

ch_char_setup()
{
    hands = "c_zom_hazmat_viewhands_light";

    // (The Farm has the plain hazmat arms of its own.)
    if ( getdvar( "mapname" ) == "zm_transit" && getdvar( "ui_zm_mapstartlocation" ) == "farm" )
        hands = "c_zom_hazmat_viewhands";

    // (Model, arms; 0 is Default, the game's own.)
    level.ch_char_models = [];
    level.ch_char_models[1] = array( "c_zom_player_cia_fb", "c_zom_suit_viewhands" );
    level.ch_char_models[2] = array( "c_zom_player_cdc_fb", hands );

    for ( i = 1; i < 3; i++ )
    {
        precachemodel( level.ch_char_models[i][0] );
        precachemodel( level.ch_char_models[i][1] );
    }

    level.ch_char_names = array( "Default", "CIA", "CDC" );
    level.ch_char_step = ::ch_char_step;
    level.ch_char_name = ::ch_char_name;
    level thread ch_char_connect();
}

ch_char_connect()
{
    for ( ;; )
    {
        level waittill( "connected", player );
        player thread ch_char_spawns();
    }
}

ch_char_pick()
{
    n = getdvarint( "fr_gfx_char_" + self getguid() );

    if ( n < 0 || n > 2 )
        n = 0;

    return n;
}

ch_char_name()
{
    return level.ch_char_names[self ch_char_pick()];
}

// The menu's left / right: the next one along. Default puts the game's own back at once.
ch_char_step( dir )
{
    n = ( self ch_char_pick() + dir + 3 ) % 3;
    setdvar( "fr_gfx_char_" + self getguid(), n );

    // (Default: dressed again by the game, as it does each spawn.)
    if ( n == 0 )
    {
        if ( isdefined( level.givecustomcharacters ) && isalive( self ) )
            self [[ level.givecustomcharacters ]]();

        return;
    }

    self ch_char_apply();
}

ch_char_apply()
{
    n = self ch_char_pick();

    if ( n == 0 || !isalive( self ) || self.sessionstate != "playing" )
        return;

    m = level.ch_char_models[n];
    self detachall();
    self setmodel( m[0] );
    self setviewmodel( m[1] );
}

// Each spawn (the first, and after a bleed-out), just after the game has dressed the player.
ch_char_spawns()
{
    self endon( "disconnect" );

    for ( ;; )
    {
        self waittill( "spawned_player" );
        wait 0.1;
        self ch_char_apply();
    }
}

// Vulture Aid stays where it stands but can't be bought: its buy and bump are taken away as soon as the
// game has put it up, under the opening black. (The machine stays: the map has its own invisible player
// clip built in round the spot, which a script can't take out, so with the machine gone you'd bump into
// nothing. Probed 2026-11-21.)
ch_no_vulture()
{
    for ( tries = 0; tries < 600; tries++ )
    {
        t = getentarray( "zombie_vending", "targetname" );

        for ( i = 0; i < t.size; i++ )
        {
            if ( !isdefined( t[i].script_noteworthy ) || t[i].script_noteworthy != "specialty_nomotionsensor" || !isdefined( t[i].machine ) )
                continue;

            scripts\zm\bfr::fr_move_away( t[i].bump, ( 0, 0, -10000 ) );
            t[i] trigger_off();
            return;
        }

        wait 0.05;
    }
}

// The room in BFR's room list (BFR.gsc's fr_register_challenges calls this). Zones (the user,
// 2026-11-21): Default, the whole church; M14 Side, the Vulture Aid end; Olympia Side, the doorway end
// and upstairs. The sides are split by a wall across the middle aisle that zombies vault.
ch_register()
{
    ch = scripts\zm\bfr::fr_add_challenge( "church", "Church", "buried", "Buried", "zm_buried", "processing", "zclassic", "zclassic" );
    ch.defaults["round"] = -1;    // 10 for 1-2 players, 15 for 3-4
    ch.defaults["walkers"] = 1;   // walkers in Default, none on the sides (the user, 2026-11-21)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // (Buried can't play with magic off: Vulture's client fields don't match and the game drops)
    ch.wall_weapon = "m14_zm";    // placed in setup mode
    ch.main_func = scripts\zm\bfr::cs_main;  // (BFR's own climbs and drops, for ch_drop_spot)
    ch.init_func = ::ch_init;
    ch.splits_file = "church/splits.txt";
    ch.best_prefix = "ch_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: the whole church
    ch.zone_off_desc = "Both sides and upstairs.";
    ch.desc = "The church where Vulture Aid was.";  // (the in-game Room page's line under its name)
    ch.zones = [];
    ch.zones[0] = scripts\zm\bfr::fr_add_zone( "M14 Side", "M14 side, by Vulture Aid.", "church/splits_zone_a.txt", "ch_a_best_" );
    ch.zones[1] = scripts\zm\bfr::fr_add_zone( "Olympia Side", "Olympia side and upstairs.", "church/splits_zone_b.txt", "ch_b_best_" );
    ch.zones[0].defaults["walkers"] = 0;
    ch.zones[1].defaults["walkers"] = 0;
    ch.zones[1].defaults["health"] = 150;  // three hits in solo (the user, 2026-11-21; was 250 Juggernog)
    ch.zones[1].coop_health = 100;         // solo only: none in co-op

    // Double Side (the user, v1.191, like the Candy Shop's): the M14 Side and the Olympia Side at once,
    // split co-op: 2 and 2, 2 and 1 or 1 and 1, never all on one side; the host picks who goes where
    // (Player Sides). Half the zombies come in on each side. Perma Quick Revive for everyone, no Jug,
    // revives through the middle fence (the railing). Co-op only.
    ch.zones[2] = scripts\zm\bfr::fr_add_zone( "Double Side", "Split co-op, revive through the fence.", "church/splits_zone_c.txt", "ch_c_best_" );
    ch.zones[2].with_default = 1;  // listed with Default, above the other zones
    ch.zones[2].min_players = 2;   // co-op only: greyed out in the menu solo, and no solo records
    ch.zones[2].defaults["walkers"] = 0;

    // (Player Sides: the side each player number starts on. 0 = random, 1 = the M14 side, 2 = the
    // Olympia side.)
    for ( i = 0; i < 4; i++ )
        ch.defaults["side" + i] = 0;
}

ch_init()
{
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo
    level.fr_no_boss_rounds = 1;
    level.fr_no_permaperks  = 1;

    // ---- Paste the lines from setup mode here ----
    level.ch_wall_origin = ( 1103, 2196, 97 );
    level.ch_wall_yaw    = -109;
    // The Olympia, downstairs by the doorway (the user moved it, 2026-11-21).
    level.ch_olympia_origin = ( 1455, 1405, 69 );
    level.ch_olympia_yaw    = 69;
    // Grenades where the Olympia was: the game's chalk spot upstairs ("?", taken out: ch_no_chalk).
    level.ch_nade_origin = ( 1611, 1458, 257 );
    level.ch_nade_yaw    = 69;
    // Player spawns: two each side; the whole church has all four.
    north = array( array( ( 1683, 2352, 41 ), 250 ), array( ( 1248, 2249, 30 ), 339 ) );
    south = array( array( ( 1366, 1458, 17 ), 70 ), array( ( 1248, 1748, 19 ), 12 ) );
    spawns = array( north[0], south[0], north[1], south[1] );

    if ( level.fr_zone == 1 )
        spawns = north;

    if ( level.fr_zone == 2 )
        spawns = south;

    // (Double Side: slots 0 and 1 are the M14 side's, 2 and 3 the Olympia side's, as BFR's
    // cs_double_side_order has them.)
    if ( level.fr_zone == 3 )
        spawns = array( north[0], north[1], south[0], south[1] );

    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];

    for ( i = 0; i < spawns.size; i++ )
    {
        level.pc_spawn_origins[i] = spawns[i][0];
        level.pc_spawn_yaws[i] = spawns[i][1];
    }
    // The front doorway, where Leroy's debris was (measured 2026-11-21: inside face (1270.6, 1396) to
    // (1386.8, 1353.7) on floor 16, 123 wide, top 104 up): the Candy Shop's middle doors (two of the
    // bare wooden door, 60 wide and 102 tall each, hinged at the sides), their inside faces flush with
    // the doorway's, and the wall right behind them, to players and zombies, so you can walk up to the
    // doors (the user, 2026-11-21). Out of the church = yaw 250.
    out = anglestoforward( ( 0, 250, 0 ) );
    level.tb_barriers      = [];
    level.tb_barriers[0]   = array( ( 1270.6, 1396, 16 ) + out * 25, ( 1386.8, 1353.7, 16 ) + out * 25 );
    level.cs_zombie_walls  = [];
    level.cs_zombie_walls[0] = level.tb_barriers[0];
    level.pc_flush_walls   = array( level.tb_barriers[0] );  // (the zombie wall's face lined up with the player wall's)

    // The sides: the path down the right side is shut, to players and zombies, at two spots, each with
    // a pile of Leroy's debris in it (ch_piles), so the middle aisle is the one way between the two
    // ends (the user's walls, 2026-11-21). Default isn't blocked off at all.
    if ( level.fr_zone > 0 )
    {
        level.tb_barriers[1] = array( ( 1657, 1741, 19 ), ( 1695, 1725, 15 ) );
        level.tb_barriers[2] = array( ( 1714, 1898, 15 ), ( 1753, 1907, 12 ) );
        level.cs_zombie_walls[1] = level.tb_barriers[1];
        level.cs_zombie_walls[2] = level.tb_barriers[2];
    }

    // The sides: a wall across the middle aisle, players only, with the Candy Shop's railing on it that
    // zombies vault (ch_railings; the Yellow House's vault, dw_vault_watch): on the M14 Side either
    // way, on the Olympia Side only in. The user's (1490, 1913)-(1545, 1891), 20 longer at each end so
    // it meets the pews (the user, 2026-11-21: the pew east of it starts 23 past its end).
    if ( level.fr_zone > 0 )
    {
        level.tb_barriers[3] = array( ( 1471.43, 1920.43, 18 ), ( 1563.57, 1883.57, 18 ) );
        level.ch_rail_line = level.tb_barriers[3];

        // (Its "inside": the side you play.)
        inside = ( 1500, 2150, 20 );

        if ( level.fr_zone == 2 )
            inside = ( 1450, 1650, 20 );

        level.dw_middle = inside;
        level.dw_open_walls = array( array( level.tb_barriers[3][0], level.tb_barriers[3][1], inside ) );
        level.dw_vault_from = 50;   // zombies start the vault this far out from the railing
        level.dw_vault_centre = 1;  // and walk to its middle first, vaulting only from there
        level.dw_vault_one = 1;     // and all with the one take that lands them furthest in

        if ( level.fr_zone == 2 )
            level.dw_no_vault_out = 1;

        // (Double Side: players on both halves, so zombies vault it either way, but only for someone
        // over on the other half: v1.191.)
        if ( level.fr_zone == 3 )
            level.dw_both_ways = 1;

        // And on across the pews either side, players only (the user jumped over them, 2026-11-21): west
        // to the church wall (measured with a trace along the railing's line: (1297, 1990)) and east to
        // wall 2. 50 toward the Olympia Side of that line (the user: on it, you got up on the pew backs
        // and stuck in the air over them), with short walls back to the railing's ends and to wall 2.
        // From 80 up, over the pews' tops (the pews still stop you below; the user: from the floor
        // they stuck out and were in the way). The west one stops where the left pews end (the user,
        // 2026-11-22: it shut off the little walkway past them; measured: pews end ~ (1341, 1919)).
        level.tb_barriers[4] = array( ( 1452.86, 1874, 80 ), ( 1340.8, 1918.7, 80 ) );
        level.tb_barriers[5] = array( ( 1545, 1837.14, 80 ), ( 1716.1, 1848, 80 ) );
        level.tb_barriers[6] = array( ( 1471.43, 1920.43, 80 ), ( 1452.86, 1874, 80 ) );
        level.tb_barriers[7] = array( ( 1563.57, 1883.57, 80 ), ( 1545, 1837.14, 80 ) );
        level.tb_barriers[8] = array( ( 1716.1, 1848, 80 ), ( 1714, 1898, 80 ) );

        // Along the right end of the right pews, from the floor, players only: the right side path
        // between the two piles (walls 1 and 2) is shut off at both ends, and a long jump off the pews
        // could drop you into it, stuck (the user, 2026-11-22). From wall 1's pew end to wall 2's.
        level.tb_barriers[9] = array( ( 1657, 1741, 15 ), ( 1714, 1898, 15 ) );
    }

    // (Off the upstairs: a low ceiling out past the railing, ch_loft_ceiling. It replaced the walls 56
    // out from the loft edge, which you hit jumping on the balcony; the user, 2026-11-22.)

    level.pc_moves         = [];
    level.pc_copies        = [];
    // (Each 2.5 in from its side so the two overlap a little in the middle, no slit of light (120 of
    // door in a 123 doorway); the second 1 further out so the overlap doesn't flicker.)
    along = anglestoforward( ( 0, 340, 0 ) );
    level.pc_copies[0] = array( "p6_zm_bu_wood_door_bare", ( 1270.6, 1396, 15 ) + out * 5 + along * 2.5, 160, 0, 0 );
    level.pc_copies[1] = array( "p6_zm_bu_wood_door_bare", ( 1386.8, 1353.7, 15 ) + out * 6 - along * 2.5, 340, 0, 0 );
    level.cs_removed_walls = [];

    // The Candy Shop's setup mode, with this room's names.
    level.cs_prefix = "ch";
    level.cs_setup_title = "CHURCH SETUP MODE";
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;
    sfx = "_z" + level.fr_zone;  // (setup mode keeps each zone's spots and walls apart)
    level.pc_dvar_suffix = "_ch" + sfx;
    level.fr_barrier_dvar = "ch_barriers" + sfx;
    level.cs_zombie_dvar = "ch_zombie_walls" + sfx;
    level.cs_info_rows = [];  // (none of the Candy Shop's claymore and candy lines)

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

    captured = scripts\zm\bfr::fr_parse_dvar( "ch_wall" );

    if ( isdefined( captured ) )
    {
        level.ch_wall_origin = captured.origin;
        level.ch_wall_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "ch_olympia" );

    if ( isdefined( captured ) )
    {
        level.ch_olympia_origin = captured.origin;
        level.ch_olympia_yaw = captured.yaw;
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

    // The core script puts the M14 up where it's set.
    level.fr_wall_origin = level.ch_wall_origin;
    level.fr_wall_yaw = level.ch_wall_yaw;
    level.fr_spawn_origin = level.pc_spawn_origins[0];
    level.fr_spawn_yaw = level.pc_spawn_yaws[0];
    level.tb_walls_from_floor = 1;
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();

    // The Olympia (BFR's cs_spawn_olympia puts it up), but not on the M14 Side: it's upstairs, past the
    // middle wall. Start points: only the side's own gun (fr_room_points_setup; the M14 stays on the wall
    // on the Olympia Side, out of reach).
    if ( level.fr_zone != 1 )
    {
        level.cs_olympia_origin = level.ch_olympia_origin;
        level.cs_olympia_yaw = level.ch_olympia_yaw;
    }

    if ( level.fr_zone == 2 )
        level.fr_buys_skip = array( "main" );

    // Grenades (frag, Semtex's outline as in the other rooms) where the Olympia was upstairs, on its
    // side: Default and the Olympia Side (the user, 2026-11-21).
    level.cs_nade_weapon = "frag_grenade_zm";
    level.cs_nade_chalk  = "sticky_grenade_zm";
    level.cs_nade_reach  = 96;

    if ( level.fr_zone != 1 )
    {
        level.cs_nade_origin = level.ch_nade_origin;
        level.cs_nade_yaw    = level.ch_nade_yaw;
        captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::cs_dv( "nades" ) );

        if ( isdefined( captured ) )
        {
            level.cs_nade_origin = captured.origin;
            level.cs_nade_yaw = captured.yaw;
        }
    }

    level.fr_has_grenades = isdefined( level.cs_nade_origin );

    // Double Side: the Candy Shop's split co-op (BFR's cs_double_side_order puts each player on their
    // side, cs_double_side_revives lets you revive through the middle fence), perma Quick Revive for
    // everyone, and half the zombies on each side (ch_ds_side_watch).
    if ( level.fr_zone == 3 )
    {
        level.cs_double_side = 1;
        level.fr_side_names = array( "Random", "M14 Side", "Olympia Side" );
        level.fr_perma_revive_all = 1;
        level.cs_revive_line = level.ch_rail_line;
        level.cs_ds_revive_reach = 150;  // how far apart you can be to revive through the fence
        level.cs_ds_wall_reach   = 80;   // how close to the fence you both need to be
        level.cs_ds_near_reach   = 80;   // how close to revive someone on your own side
        level thread scripts\zm\bfr::cs_double_side_revives();
        level thread ch_ds_side_watch();
    }

    // Setup mode until the M14 is set (or "set ch_setup 1").
    level.fr_setup_mode = !isdefined( level.fr_wall_origin ) || getdvar( "ch_setup" ) == "1";
    level.fr_spawn_func = scripts\zm\bfr::cs_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );
    precachemodel( "p6_zm_bu_candy_store_railing_short" );
    precachemodel( "p6_zm_bu_sloth_blocker_medium" );
    precachemodel( "p6_zm_bu_candy_store_railing_pole" );
    scripts\zm\bfr::fr_precache_wall_weapon( "rottweil72_zm" );  // (the Olympia's own model, not the M14's)
    scripts\zm\bfr::fr_precache_wall_weapon( "frag_grenade_zm" );
    // (The Semtex chalk for the nades, loaded in main.)
    if ( !isdefined( level._effect["sticky_grenade_zm_fx"] ) && isdefined( level.ch_semtex_fx ) )
        level._effect["sticky_grenade_zm_fx"] = level.ch_semtex_fx;

    ch_clear_debris();
    level thread ch_no_chalk();
    level thread ch_railings();
    level thread ch_piles();
    level thread ch_loft_ceiling();

    // The drop from upstairs by the Olympia lands further out (ch_drop_spot): Default and the Olympia
    // Side (the user, 2026-11-21). The rafters' drop onto the balcony too, every zone (2026-11-22).
    level.fr_drop_spot_func = ::ch_drop_spot;
    level thread scripts\zm\bfr::cs_spawn_olympia();
    level thread scripts\zm\bfr::dn_spawn_grenades();

    if ( isdefined( level.ch_rail_line ) )
        level thread scripts\zm\bfr::dw_vault_watch();

    level.custom_breadcrumb_store_func = ::ch_store_crumbs;
    level.ch_old_goal = level.enemy_location_override_func;
    level.enemy_location_override_func = ::ch_goal;

    // (Console "set ch_target_fix 0" before the map loads: the game's own way, for comparing.)
    if ( getdvar( "ch_target_fix" ) != "0" )
        level.closest_player_override = ::ch_closest_player;
    level thread ch_solo_exit();
    level thread ch_fallers_drop();
    level thread ch_no_parts();
    level thread ch_no_vulture();
    level thread ch_open_zones();
    level thread ch_spawn_filter();

    if ( level.fr_zone == 2 )
        level thread ch_keep_south();

    level thread ch_unstick();
    level thread ch_swing_gate();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_copies();
    flag_set( "fr_challenge_ready" );
}

// Who a zombie goes for (level.closest_player_override). Buried picks by path length (calc_closest_
// player_using_paths) and drops anyone with no path to their exact spot unless within 36: so with you
// in the air off the balcony, or up on the pews, every zombie lost its target at once and stood where
// it was, swinging, some in mid-air (the user, 2026-11-21; found with a log of stuck zombies: no target as they
// jumped). Here a player with no path to their spot is measured to the floor under them, and failing
// that by straight distance (doubled), so a zombie always has someone to go for.
ch_closest_player( origin, players )
{
    // (Asked for by things that aren't zombies too: those get the nearest.)
    if ( !isdefined( self.animname ) || self.animname != "zombie" )
        return getclosest( origin, players );

    // Double Side: a zombie goes for the players on its own side while any of them is up (the list is
    // only players up and playing), and over the railing to the other side only once they're all down,
    // as in the Candy Shop (the user, v1.192: some pulled to the other side). Its side is where it
    // stands. (Console "set ch_ds_lock 0" before the map loads: as before, for comparing.)
    if ( level.fr_zone == 3 && players.size > 1 && getdvar( "ch_ds_lock" ) != "0" )
    {
        mine = [];
        side = ch_ds_side( self.origin );

        for ( i = 0; i < players.size; i++ )
        {
            if ( ch_ds_side( players[i].origin ) == side )
                mine[mine.size] = players[i];
        }

        if ( mine.size > 0 )
            players = mine;
    }

    best = undefined;
    best_len = 0;

    for ( i = 0; i < players.size; i++ )
    {
        p = players[i];
        len = self calcpathlength( p.origin );

        if ( len <= 0 )
        {
            t = bullettrace( p.origin + ( 0, 0, 8 ), p.origin - ( 0, 0, 300 ), 0, p );
            len = self calcpathlength( t["position"] );
        }

        if ( len <= 0 )
            len = distance( self.origin, p.origin ) * 2;

        if ( !isdefined( best ) || len < best_len )
        {
            best = p;
            best_len = len;
        }
    }

    return best;
}

// Zombies that lose you (you jump off the balcony and they can't path to you) stood in place swinging,
// some in mid-air (the user, 2026-11-21: "get rid of the standing in place and swinging"). One that's
// in the church, not in reach of a player (80, same floor), swinging or idle, and hasn't moved 12 in
// 0.75 s has its hunt restarted (ch_rehunt, 2026-11-22); still stuck at 6 s, it's taken out and sent
// again (not a kill).
// Not while you're down (they're leaving then) or in setup mode.
ch_unstick()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    for ( ;; )
    {
        wait 0.5;

        if ( level.fr_setup_mode || flag( "wait_and_revive" ) )
            continue;

        zombies = getaiarray( level.zombie_team );
        players = get_players();

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || !isalive( z ) || !scripts\zm\bfr::fr_is_normal_zombie( z ) || !is_true( z.completed_emerging_into_playable_area ) || is_true( z.in_the_ceiling ) || is_true( z.in_the_ground ) || is_true( z.dw_vaulting ) )
            {
                if ( isdefined( z ) )
                    z.ch_still_since = undefined;

                continue;
            }

            // (Near: really in reach, on the same floor: one right over you upstairs isn't.)
            near = 0;

            for ( p = 0; p < players.size; p++ )
            {
                if ( is_player_valid( players[p] ) && distance( z.origin, players[p].origin ) < 80 && abs( z.origin[2] - players[p].origin[2] ) < 48 )
                    near = 1;
            }

            // (A re-hunt is done once it's up to you, or after 3 s.)
            if ( is_true( z.ch_no_swing ) && ( near || gettime() - z.ch_rehunt_at > 3000 ) )
                z.ch_no_swing = undefined;

            // (A "floating" check, air under it, was taken out the same day: traces from zombies on the
            // church roof and in the map's own climbs go right through, so it broke their climbs and kept
            // sending them again, 156 times in 90 s: the user's "bugging out" and hitching.)

            // (Only one swinging or idle: one held up behind others is still trying to walk.)
            state = z getanimstatefromasd();
            stuck_state = ( issubstr( state, "melee" ) || issubstr( state, "attack" ) || issubstr( state, "idle" ) ) && !issubstr( state, "faller" );

            if ( near || !stuck_state || !isdefined( z.ch_still_at ) || distance( z.origin, z.ch_still_at ) > 12 )
            {
                z.ch_still_at = z.origin;
                z.ch_still_since = gettime();
                z.ch_kicked = undefined;
                continue;
            }

            if ( !isdefined( z.ch_still_since ) )
                z.ch_still_since = gettime();

            still = gettime() - z.ch_still_since;

            // Off the zombies' paths (up on a pew: z27 in the log, 2026-11-22, came off the drop by the
            // Olympia onto one at 55 up and stood there swinging, every path failing, even with you on
            // the floor next to it): put down on the nearest path node under it.
            if ( still >= 750 && !ch_on_paths( z ) )
            {
                spot = ch_node_below( z.origin );

                if ( isdefined( spot ) )
                {
                    z forceteleport( spot, z.angles );
                    z.ch_still_at = spot;
                    z.ch_still_since = gettime();
                    z.zombie_path_timer = 0;
                    continue;
                }
            }

            // Re-hunt at 0.75 s (and again every 1.5 s): ch_rehunt.
            if ( still >= 750 && ( !isdefined( z.ch_rehunt_at ) || gettime() - z.ch_rehunt_at > 1500 ) )
                z ch_rehunt( players );

            if ( still < 6000 )
                continue;


            level.zombie_total++;
            z.no_powerups = 1;
            z maps\mp\zombies\_zm_spawner::reset_attack_spot();
            z notify( "zombie_delete" );
            z dodamage( z.health + 666, z.origin, z );
        }
    }
}

// Why they freeze swinging (the game's animscripts, zm_combat / zm_melee): a zombie that thinks it's
// at its goal stops and goes into its attack loop, and keeps swinging at its target from anywhere in
// charge range, with no check that it can reach it. So jump down off the balcony and the zombies up at
// the edge, right over you, think they're there (you're inside their 32 goal circle, a floor down) and
// stand swinging at you through the floor; the same wherever you end up right under or over them
// (the M14 end by the awning). Restart its hunt (the user's idea, 2026-11-22): no swinging for a bit
// (cant_melee), its goal a path node on your floor near you that it has a path to (ch_goal hands it
// that while set), and the game's hunt loop told to pick its target again.
ch_rehunt( players )
{
    self.ch_rehunt_at = gettime();
    target = self.favoriteenemy;

    if ( !isdefined( target ) || !is_player_valid( target ) )
    {
        target = undefined;

        for ( i = 0; i < players.size; i++ )
        {
            if ( is_player_valid( players[i] ) && ( !isdefined( target ) || distancesquared( self.origin, players[i].origin ) < distancesquared( self.origin, target.origin ) ) )
                target = players[i];
        }
    }

    if ( !isdefined( target ) )
        return;

    // (Where you are now, or the walkable spot nearest you: ch_reach_spot, the same as ch_goal.)
    goal = ch_reach_spot( target );
    self.ch_no_swing = 1;
    self.favoriteenemy = target;

    // (Hanging in the air from a cut-off climb or drop: gravity back.)
    if ( is_true( self.is_traversing ) )
    {
        self traversemode( "gravity" );
        self.is_traversing = 0;
        self notify( "zombie_end_traverse" );
    }

    self setgoalpos( goal );
    self.zombie_path_timer = 0;  // (the hunt loop picks its target and path again)
}

// Zombies only swing at someone they can really hit (the user, 2026-11-22: zombies on the ground too
// would stand there swinging at them instead of chasing). The game's zombies, once stopped, swing at
// their target from anywhere in charge range (zm_combat::trymelee, up to 512, no reach check), so a
// stopped one swings at the air rather than walk up to you. Here, every 0.1 s: a zombie can swing
// (cant_melee 0) only with a player within 96 of it and within 48 up or down; otherwise not, so it
// walks on to you. (Not during a vault, climb or drop, which leave it be.)
ch_swing_gate()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    if ( getdvar( "ch_swing_gate" ) == "0" )
        return;

    for ( ;; )
    {
        wait 0.1;
        zombies = getaiarray( level.zombie_team );
        players = get_players();

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || !isalive( z ) || !scripts\zm\bfr::fr_is_normal_zombie( z ) || is_true( z.is_traversing ) || is_true( z.dw_vaulting ) )
                continue;

            reach = 0;

            for ( p = 0; p < players.size && !reach; p++ )
            {
                if ( !isalive( players[p] ) || players[p].sessionstate != "playing" )
                    continue;

                if ( abs( z.origin[2] - players[p].origin[2] ) < 48 && distancesquared( z.origin, players[p].origin ) < 9216 )
                    reach = 1;
            }

            if ( reach )
            {
                if ( is_true( z.ch_gated ) )
                {
                    z.cant_melee = 0;
                    z.ch_gated = undefined;
                }
            }
            else if ( !is_true( z.ch_gated ) )
            {
                z.cant_melee = 1;
                z.ch_gated = 1;
            }
        }
    }
}

// Olympia Side: zombies stay on it (the user, 2026-11-21). The railing is their one way across (the
// pews' walls stop them too) and they only vault it in (dw_no_vault_out); one that's still on the
// ground floor past the railing's line for 3 s is taken out and sent again (not a kill). Ones from
// the M14 end's windows (3 or 4 players) are left be until they've come over.
ch_keep_south()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );
    a = level.tb_barriers[3][0];
    b = level.tb_barriers[3][1];
    north = vectornormalize( ( a[1] - b[1], b[0] - a[0], 0 ) );

    // (Pointing at the M14 end.)
    if ( vectordot( ( 1500, 2150, 0 ) - ( a[0], a[1], 0 ), north ) < 0 )
        north = north * -1;

    for ( ;; )
    {
        wait 0.5;

        if ( level.fr_setup_mode )
            continue;

        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || !isalive( z ) || !scripts\zm\bfr::fr_is_normal_zombie( z ) || !is_true( z.completed_emerging_into_playable_area ) || is_true( z.is_traversing ) )
                continue;

            // (While you're down they run off to the M14 end, as they should: left be, and when you're up
            // again, until they've come back over.)
            if ( flag( "wait_and_revive" ) )
            {
                z.ch_from_north = 1;
                z.ch_north_time = undefined;
                continue;
            }

            if ( !isdefined( z.ch_from_north ) )
            {
                z.ch_from_north = 0;

                if ( isdefined( z.spawn_point ) && isdefined( z.spawn_point.script_string ) && ( z.spawn_point.script_string == "church1" || z.spawn_point.script_string == "church2" ) )
                    z.ch_from_north = 1;
            }

            past = z.origin[2] < 150 && vectordot( ( z.origin[0] - a[0], z.origin[1] - a[1], 0 ), north ) > 0;

            if ( !past )
            {
                z.ch_from_north = 0;
                z.ch_north_time = undefined;
                continue;
            }

            if ( z.ch_from_north )
                continue;

            if ( !isdefined( z.ch_north_time ) )
                z.ch_north_time = gettime();

            if ( gettime() - z.ch_north_time < 3000 )
                continue;

            level.zombie_total++;
            z.no_powerups = 1;
            z maps\mp\zombies\_zm_spawner::reset_attack_spot();
            z notify( "zombie_delete" );
            z dodamage( z.health + 666, z.origin, z );
        }
    }
}

// Zombies' goal (level.enemy_location_override_func, the one before passed on): always somewhere they
// can walk to (ch_reach_spot). Given a goal they can't reach (you in the air off the balcony, up on a
// pew or the railing), the game's zombies stop where they are and swing at you from there (zm_combat:
// it swings at anyone in charge range, reach or not), then fall back on your breadcrumbs and, failing
// those, your respawn spot. Found from the AI log, 2026-11-22.
ch_goal( zombie, player )
{
    goal = player.origin;

    if ( isdefined( level.ch_old_goal ) )
        goal = [[ level.ch_old_goal ]]( zombie, player );

    spot = ch_reach_spot( player );

    if ( distancesquared( spot, player.origin ) > 1 )
        return spot;

    return goal;
}

// Where zombies should run for a player: the player's own spot if they're standing on the zombies'
// paths (on the ground, a path node within 48 at their height), else the path node nearest the floor
// under them, on that floor (within 40 up or down) and, on the sides, on their side of the aisle
// railing (the zombies' paths go straight through it: the log, 2026-11-22, had two upstairs ones sent
// to breadcrumbs past it, out to the M14 end). Worked out at most every 0.2 s per player.
ch_reach_spot( player )
{
    if ( isdefined( player.ch_reach_time ) && gettime() - player.ch_reach_time < 200 && isdefined( player.ch_reach ) )
        return player.ch_reach;

    player.ch_reach_time = gettime();
    player.ch_reach = player.origin;

    // (Reached from the middle of the floor on the zombies' side: the log, 2026-11-22, had you at
    // (1668, 1674), the right side path by the pile, a spot their paths don't get to.)
    hub = ( 1450, 1650, 20 );

    // (Double Side: from the middle of the half you're on.)
    if ( level.fr_zone == 1 || level.fr_zone == 3 && player.origin[2] < 100 && !ch_same_side( player.origin, hub ) )
        hub = ( 1500, 2150, 20 );

    if ( player isonground() )
    {
        nodes = getanynodearray( player.origin, 48 );

        for ( i = 0; i < nodes.size; i++ )
        {
            if ( abs( nodes[i].origin[2] - player.origin[2] ) < 20 && findpath( hub, player.origin ) )
                return player.ch_reach;
        }

        // Standing on the floor itself (not up on a pew: bullets go through those, so a trace down from
        // one finds the floor well under you) but with no path node that close: your own spot, if they
        // have a path to it. In the corner by the build table and the doorway's doors (the lantern), the
        // nearest node is 60-odd away: sent there, zombies ran up to you and stopped just out of reach,
        // swinging at the air (the user, v1.191).
        // (Console "set ch_corner_fix 0": as before, for comparing.)
        if ( getdvar( "ch_corner_fix" ) != "0" && ch_on_floor( player ) && ch_walk_up( player ) && findpath( hub, player.origin ) )
            return player.ch_reach;
    }

    floor = ch_floor_under( player );
    nodes = ch_nodes_near( floor, 6 );

    // (Up on a bench back or the railing: the floor a little further down.)
    if ( nodes.size == 0 )
        nodes = ch_nodes_near( floor - ( 0, 0, 80 ), 6 );

    for ( i = 0; i < nodes.size; i++ )
    {
        if ( findpath( hub, nodes[i].origin ) )
        {
            player.ch_reach = nodes[i].origin;
            return player.ch_reach;
        }
    }

    // (None they can get to: where you are, as the game would.)
    return player.ch_reach;
}

// A body can walk straight up to you from a path node near you (within 128, on your floor): a player-sized
// trace from the node toward you gets within 56 of you, in a zombie's reach (64). (In the corner by the
// lantern the build table's corner and the doors stop a body 31-48 short, measured; there it was the node
// zombies were sent to that was out of reach.)
ch_walk_up( player )
{
    nodes = getanynodearray( player.origin, 128 );
    to = player.origin + ( 0, 0, 12 );

    for ( i = 0; i < nodes.size; i++ )
    {
        if ( abs( nodes[i].origin[2] - player.origin[2] ) >= 20 )
            continue;

        end = playerphysicstrace( nodes[i].origin + ( 0, 0, 12 ), to );

        if ( distancesquared( end, to ) < 3136 )
            return 1;
    }

    return 0;
}

// The floor right under you (within 4): bullets stop on it, so it isn't a pew.
ch_on_floor( player )
{
    t = bullettrace( player.origin + ( 0, 0, 8 ), player.origin - ( 0, 0, 40 ), 0, player );
    return t["fraction"] < 1 && player.origin[2] - t["position"][2] < 4;
}

ch_floor_under( player )
{
    t = bullettrace( player.origin + ( 0, 0, 8 ), player.origin - ( 0, 0, 400 ), 0, player );

    if ( t["fraction"] < 1 )
        return t["position"];

    return player.origin;
}

// The path nodes within 200 of a floor spot, on its floor and its side of the aisle railing, nearest
// first (up to most).
ch_nodes_near( floor, most )
{
    nodes = getanynodearray( floor, 200 );
    ok = [];

    for ( i = 0; i < nodes.size; i++ )
    {
        if ( abs( nodes[i].origin[2] - floor[2] ) <= 40 && ch_same_side( nodes[i].origin, floor ) )
            ok[ok.size] = nodes[i];
    }

    out = [];

    while ( out.size < most && ok.size > 0 )
    {
        best = 0;

        for ( i = 1; i < ok.size; i++ )
        {
            if ( distancesquared( ok[i].origin, floor ) < distancesquared( ok[best].origin, floor ) )
                best = i;
        }

        out[out.size] = ok[best];
        rest = [];

        for ( i = 0; i < ok.size; i++ )
        {
            if ( i != best )
                rest[rest.size] = ok[i];
        }

        ok = rest;
    }

    return out;
}

// Double Side: which side a spot is on: 0 the M14 side (the north end, the railing's (1500, 2150) side,
// on the ground floor), 1 the Olympia side (the south end, and all of upstairs: its stairs, the loft and
// the roof's drop down the scaffolding are that side's).
ch_ds_side( pos )
{
    if ( pos[2] > 100 || !ch_same_side( pos, ( 1500, 2150, 20 ) ) )
        return 1;

    return 0;
}

// Same side of the sides' aisle railing line (always, in Default, or upstairs).
ch_same_side( a, b )
{
    if ( !isdefined( level.ch_rail_line ) || b[2] > 100 )
        return 1;

    r0 = level.ch_rail_line[0];
    r1 = level.ch_rail_line[1];
    n = ( r0[1] - r1[1], r1[0] - r0[0], 0 );
    sa = vectordot( ( a[0] - r0[0], a[1] - r0[1], 0 ), n ) > 0;
    sb = vectordot( ( b[0] - r0[0], b[1] - r0[1], 0 ), n ) > 0;
    return sa == sb;
}

// On the zombies' paths: a path node within 96 at its height.
ch_on_paths( z )
{
    nodes = getanynodearray( z.origin, 96 );

    for ( i = 0; i < nodes.size; i++ )
    {
        if ( abs( nodes[i].origin[2] - z.origin[2] ) < 20 )
            return 1;
    }

    return 0;
}

// The path node nearest a spot that's level with it or up to 80 under it, within 120, or undefined.
ch_node_below( origin )
{
    nodes = getanynodearray( origin, 120 );
    best = undefined;

    for ( i = 0; i < nodes.size; i++ )
    {
        dz = origin[2] - nodes[i].origin[2];

        if ( dz < -20 || dz > 80 )
            continue;

        if ( !isdefined( best ) || distancesquared( nodes[i].origin, origin ) < distancesquared( best, origin ) )
            best = nodes[i].origin;
    }

    return best;
}

// The player's breadcrumbs (where the game sends zombies that can't path to the player; when every
// one fails, they run to your respawn spot). The game's own are 24 spots right where you were, in mid-air
// or on a pew too. These are the walkable spot for you now and the 10 path nodes nearest the floor under
// you, on your floor and your side of the railing (ch_nodes_near), so they never send them off past it.
// (The game asks every 0.1 s whether to store one; this stores the list itself and returns 0.)
ch_store_crumbs( store )
{
    // (Returning 0 leaves the game's last crumb where it was, so it asks every 0.1 s: own check.)
    if ( !store || isdefined( self.ch_last_crumb ) && distancesquared( self.origin, self.ch_last_crumb ) < 576 )
        return 0;

    self.ch_last_crumb = self.origin;
    crumbs = [];
    crumbs[0] = ch_reach_spot( self );
    nodes = ch_nodes_near( ch_floor_under( self ), 10 );

    for ( i = 0; i < nodes.size; i++ )
        crumbs[crumbs.size] = nodes[i].origin;

    self.zombie_breadcrumbs = crumbs;
    return 0;
}

// The Candy Shop's short railing (40 wide, rails 4 to 40 up, centred on itself) with a post (7 wide,
// 44 tall) at each end, on the sides' middle aisle wall (wall 3, 59 wide: the posts just past the
// rail's ends), which zombies vault. (Walls 1 and 2 have piles instead: ch_piles.)
ch_railings()
{
    scripts\zm\bfr::fr_wait_setup();

    if ( isdefined( level.ch_rail_line ) )
        ch_railing( level.ch_rail_line );
}

// Every zone: a low ceiling, players only, hanging out past the upstairs railing over the ground floor,
// so you can't jump off the balcony (the user, 2026-11-22: "a low ceiling, but do not let it reach over
// into the playable area on the balcony"). Its underside at ch_ceil_z (260: 10-25 over the railing's
// top, too low to get your body over it); from ch_ceil_out (20) past the loft edge out to 148. Made of
// 32x32 blocks in rows along the edge (frame: origin (1260, 1684), U along the edge, V out); a block
// is left out wherever the floor under any part of it is higher than 120 (the balcony, the gallery
// along the east side, the railing), so none of it is ever over somewhere you stand upstairs.
// Console ch_ceil_z / ch_ceil_out, then map_restart, to change it.
ch_loft_ceiling()
{
    scripts\zm\bfr::fr_wait_setup();

    // (Off since 2026-11-22: the user, with the zombies' chasing fixed, doesn't need it. Console
    // "set ch_ceiling 1" before the map loads to have it.)
    if ( getdvar( "ch_ceiling" ) != "1" )
        return;

    if ( getdvar( "ch_ceil_z" ) == "" )
        setdvar( "ch_ceil_z", 260 );

    if ( getdvar( "ch_ceil_out" ) == "" )
        setdvar( "ch_ceil_out", 20 );

    ceil_z = getdvarfloat( "ch_ceil_z" );
    first = getdvarfloat( "ch_ceil_out" ) + 16;
    origin = ( 1260, 1684, 0 );
    u = ( 0.934, -0.356, 0 );
    v = ( 0.356, 0.934, 0 );
    corners = array( ( 0, 0, 0 ), u * 15, u * -15, v * 15, v * -15, ( u + v ) * 15, ( u - v ) * 15, ( v - u ) * 15, ( u + v ) * -15 );
    count = 0;

    for ( vy = first; vy <= 132; vy += 32 )
    {
        for ( ux = -140; ux <= 560; ux += 32 )
        {
            centre = origin + u * ux + v * vy;
            clear = 1;

            for ( c = 0; c < corners.size && clear; c++ )
            {
                p = centre + corners[c];
                trace = bullettrace( ( p[0], p[1], ceil_z - 4 ), ( p[0], p[1], -300 ), 0, undefined );

                if ( trace["fraction"] < 1 && trace["position"][2] > 120 )
                    clear = 0;
            }

            if ( !clear )
                continue;

            pos = ( centre[0], centre[1], ceil_z );
            piece = spawn( "script_model", pos );
            piece setmodel( "collision_player_32x32x128" );
            piece.angles = ( 0, -20.86, 0 );
            mins = piece getmins();
            piece.origin = pos - ( 0, 0, mins[2] );  // (its underside on ceil_z)
            piece ghost();
            piece.pc_no_move = 1;
            piece.targetname = "ch_ceiling";
            count++;
        }
    }

    level.ch_ceiling_count = count;
}

// A pile of Leroy's debris (the map's own, like the one taken out of the doorway) in the right side
// path on each of its walls (1 and 2), so it looks shut for good (the user, 2026-11-21: in place of the
// fences). Turned along the wall the way the doorway's lay along the doorway (yaw 162 on a 160 line).
// Console ch_pile_out / ch_pile_along (then map_restart) to shift them.
ch_piles()
{
    scripts\zm\bfr::fr_wait_setup();

    // (Default has no side walls: its wall 1 is the one over the upstairs.)
    if ( level.fr_zone == 0 )
        return;

    if ( getdvar( "ch_pile_out" ) == "" )
        setdvar( "ch_pile_out", 0 );

    if ( getdvar( "ch_pile_along" ) == "" )
        setdvar( "ch_pile_along", 0 );

    for ( w = 1; w <= 2 && w < level.tb_barriers.size; w++ )
    {
        a = level.tb_barriers[w][0];
        b = level.tb_barriers[w][1];
        mid = ( ( a[0] + b[0] ) / 2, ( a[1] + b[1] ) / 2, ( a[2] + b[2] ) / 2 );
        trace = bullettrace( mid + ( 0, 0, 24 ), mid - ( 0, 0, 48 ), 0, undefined );

        if ( trace["fraction"] < 1 )
            mid = trace["position"];

        line = vectortoangles( ( a[0] - b[0], a[1] - b[1], 0 ) );
        dir = anglestoforward( ( 0, line[1], 0 ) );
        out = anglestoforward( ( 0, line[1] + 90, 0 ) );
        pile = spawn( "script_model", mid + out * getdvarfloat( "ch_pile_out" ) + dir * getdvarfloat( "ch_pile_along" ) );
        yaw = line[1] + 2;

        // The one nearer the M14 end (wall 2) turned around: its flat side lies on the player wall
        // (the user, 2026-11-21: it stood on the far side of the wall).
        if ( w == 2 )
            yaw += 180;

        pile.angles = ( 0, yaw, 0 );
        pile setmodel( "p6_zm_bu_sloth_blocker_medium" );
        pile.targetname = "ch_pile";
    }
}

// The drop from upstairs by the Olympia to the ground floor (the game's zm_jump_down_176 from about
// (1541, 1567)): played from further along its way, so it lands that much further out, room to get
// behind (the user, 2026-11-21: 10 more, then 10 more again). The game lands 7 short of where it's played from (the Candy
// Shop's cs_drop_spot), so 27. Console: ch_drop_push <units>.
// The rafters' drop onto the balcony (zm_jump_down_127 from about (1431, 1636)): lands 15 further out
// so the zombies don't land in the way (the user, 2026-11-22). Push 22 (7 + 15). Console: ch_raft_push.
ch_drop_spot()
{
    start = self.traversestartnode;

    if ( !isdefined( start.animscript ) || !isdefined( start.target ) )
        return undefined;

    if ( start.animscript == "zm_jump_down_127" && distance2d( start.origin, ( 1431, 1636, 0 ) ) < 24 )
    {
        if ( getdvar( "ch_raft_push" ) == "" )
            setdvar( "ch_raft_push", 22 );

        return self ch_drop_push_spot( start, getdvarint( "ch_raft_push" ) );
    }

    if ( level.fr_zone == 1 || start.animscript != "zm_jump_down_176" || distance2d( start.origin, ( 1541, 1567, 0 ) ) > 24 )
        return undefined;

    if ( getdvar( "ch_drop_push" ) == "" )
        setdvar( "ch_drop_push", 27 );

    return self ch_drop_push_spot( start, getdvarint( "ch_drop_push" ) );
}

ch_drop_push_spot( start, push )
{
    end = getnode( start.target, "targetname" );

    if ( !isdefined( end ) )
        return undefined;

    way = vectornormalize( ( end.origin[0] - start.origin[0], end.origin[1] - start.origin[1], 0 ) );
    spot = start.origin + way * push;
    self thread ch_drop_cut_off();
    return ( spot[0], spot[1], self.origin[2] );
}

// A drop cut off part way (the animscript killed: one that swings at you as you land under it) left
// the zombie with no gravity, hanging in the air out past the ledge swinging (the user's screenshot,
// 2026-11-21: they start the drop out over the edge). Gravity back on, so it falls.
ch_drop_cut_off()
{
    self endon( "death" );
    msg = self waittill_any_return( "killanimscript", "zombie_end_traverse" );

    if ( msg != "killanimscript" || !is_true( self.is_traversing ) )
        return;

    self traversemode( "gravity" );
    self.is_traversing = 0;
    self notify( "zombie_end_traverse" );
}

ch_railing( line )
{
    a = line[0];
    b = line[1];
    flat = ( b[0] - a[0], b[1] - a[1], 0 );
    width = length( flat );
    dir = vectornormalize( flat );
    mid = ( ( a[0] + b[0] ) / 2, ( a[1] + b[1] ) / 2, ( a[2] + b[2] ) / 2 );
    trace = bullettrace( mid + ( 0, 0, 24 ), mid - ( 0, 0, 48 ), 0, undefined );

    if ( trace["fraction"] < 1 )
        mid = trace["position"];

    // (The posts' middles: at the wall's ends, but no further out than just past the rail's ends.)
    post = width / 2 - 3.6;

    if ( post > 23.6 )
        post = 23.6;

    facing = vectortoangles( dir );
    angles = ( 0, facing[1], 0 );
    pieces = array( array( "p6_zm_bu_candy_store_railing_short", mid ), array( "p6_zm_bu_candy_store_railing_pole", mid + dir * post ), array( "p6_zm_bu_candy_store_railing_pole", mid - dir * post ) );

    // A wider wall (the aisle's, 99 since 2026-11-21): posts at its ends, two railings between them
    // meeting at a post in the middle.
    if ( width > 60 )
    {
        post = width / 2 - 3.6;
        rail = ( post - 3.5 ) / 2;
        pieces = array( array( "p6_zm_bu_candy_store_railing_short", mid + dir * rail ), array( "p6_zm_bu_candy_store_railing_short", mid - dir * rail ), array( "p6_zm_bu_candy_store_railing_pole", mid ), array( "p6_zm_bu_candy_store_railing_pole", mid + dir * post ), array( "p6_zm_bu_candy_store_railing_pole", mid - dir * post ) );
    }

    for ( i = 0; i < pieces.size; i++ )
    {
        piece = spawn( "script_model", pieces[i][1] );
        piece.angles = angles;
        piece setmodel( pieces[i][0] );
        piece.targetname = "ch_railing";
    }
}

// The game's chalk spot upstairs (its "?" and its buy, where the Olympia goes now) taken out: its
// marks (p6_zm_bu_chalk models) and the buildable's prompt there.
ch_no_chalk()
{
    scripts\zm\bfr::fr_wait_setup();
    wait 0.5;
    spot = ( 1612, 1457, 255 );

    // The "?" is an effect each player's own game plays at every chalk spot as they join (only a Buried
    // chalk gun drawn there replaces it, and the Olympia isn't one): taken off in each player's game the
    // way BFR takes off replaced wall-buys' chalks (BFR_look.csc deletes the effects named in bfr_wb_hide).
    if ( isdefined( level._spawned_wallbuys ) )
    {
        for ( i = 0; i < level._spawned_wallbuys.size; i++ )
        {
            w = level._spawned_wallbuys[i];

            if ( !isdefined( w ) || !isdefined( w.clientfieldname ) || !isdefined( w.zombie_weapon_upgrade ) || w.zombie_weapon_upgrade != "dynamic" || distance( w.origin, spot ) > 64 )
                continue;

            if ( !isdefined( level.fr_wb_hidden ) )
                level.fr_wb_hidden = "";

            level.fr_wb_hidden = level.fr_wb_hidden + w.clientfieldname + ";";
            players = get_players();

            for ( p = 0; p < players.size; p++ )
                players[p] scripts\zm\bfr::fr_gfx_dvar( "bfr_wb_hide", level.fr_wb_hidden );
        }
    }

    if ( !isdefined( level.buildable_stubs ) )
        return;

    for ( i = 0; i < level.buildable_stubs.size; i++ )
    {
        stub = level.buildable_stubs[i];

        if ( isdefined( stub ) && isdefined( stub.origin ) && distance( stub.origin, spot ) < 64 )
            maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( stub );
    }
}

// A zombie from the ceiling spot upstairs (the game's faller) waits up there, swiping, until a player
// comes near it: with everyone downstairs it hung there all round (the user, 2026-11-21). After 3 s
// in the ceiling it drops (the game's own faller code drops it once zombie_faller_should_drop is set).
ch_fallers_drop()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    for ( ;; )
    {
        zs = getaiarray( level.zombie_team );

        for ( i = 0; i < zs.size; i++ )
        {
            z = zs[i];

            if ( !is_true( z.in_the_ceiling ) )
                continue;

            if ( !isdefined( z.ch_ceiling_since ) )
                z.ch_ceiling_since = gettime();
            else if ( gettime() - z.ch_ceiling_since > 3000 )
                z.zombie_faller_should_drop = 1;
        }

        wait 0.5;
    }
}

// Solo downs: every zombie runs off to a spot in the church it can walk to (BFR's fr_find_exit_point),
// in place of Buried's own exit (its level.exit_level_func), which sends them to the map's spots outside:
// with the doorway walled up they can't get there, and stood shaking their heads by you.
ch_solo_exit()
{
    flag_wait( "start_zombie_round_logic" );
    wait 1;
    level.exit_level_func = ::ch_exit_level;
}

// (For as long as you're down: the zombies that spawn meanwhile too, once they're in.)
ch_exit_level()
{
    // (Olympia Side: they vault out over the middle railing as they go, not through it: its one way is
    // off while you're down, the user, 2026-11-21.)
    one_way = is_true( level.dw_no_vault_out );
    level.dw_no_vault_out = undefined;
    level thread ch_one_way_back( one_way );

    while ( flag( "wait_and_revive" ) )
    {
        zs = getaiarray( level.zombie_team );

        for ( i = 0; i < zs.size; i++ )
        {
            z = zs[i];

            if ( !is_true( z.ignore_solo_last_stand ) && !is_true( z.ch_exit ) && is_true( z.completed_emerging_into_playable_area ) )
            {
                z.ch_exit = 1;
                z thread ch_exit_zombie();
            }
        }

        wait 0.5;
    }
}

ch_one_way_back( one_way )
{
    while ( flag( "wait_and_revive" ) )
        wait 0.1;

    if ( one_way )
        level.dw_no_vault_out = 1;
}

ch_exit_zombie()
{
    self endon( "death" );
    self scripts\zm\bfr::fr_find_exit_point();
    self.ch_exit = undefined;
}

// Leroy's debris across the doorway out to the graveyard is taken out: its model and its clip (Leroy's
// trigger stays, with nothing left to break). The clip's block on the zombies' paths stays (deleted
// without connectpaths); the room's own flat wall and fence go across the doorway instead.
ch_clear_debris()
{
    trigs = getentarray( "sloth_barricade", "targetname" );

    for ( i = 0; i < trigs.size; i++ )
    {
        if ( !isdefined( trigs[i].script_flag ) || trigs[i].script_flag != "church_door1" || !isdefined( trigs[i].target ) )
            continue;

        pieces = getentarray( trigs[i].target, "targetname" );

        for ( p = 0; p < pieces.size; p++ )
            pieces[p] delete();
    }
}

// No buildable parts in the church: a part's spots in it are dropped before the game places them (when
// "start_zombie_round_logic" is set, as in shaft_setup_keys), or, with no spot left outside it (the
// quest's battery), moved under the map.
ch_no_parts()
{
    vols = array( getent( "zone_church_main", "targetname" ), getent( "zone_church_upstairs", "targetname" ) );
    probe = spawn( "script_origin", ( 0, 0, 0 ) );

    while ( !flag( "start_zombie_round_logic" ) )
    {
        keys = [];

        if ( isdefined( level.zombie_include_buildables ) )
            keys = getarraykeys( level.zombie_include_buildables );

        for ( k = 0; k < keys.size; k++ )
        {
            pieces = level.zombie_include_buildables[keys[k]].buildablepieces;

            for ( p = 0; isdefined( pieces ) && p < pieces.size; p++ )
            {
                spots = pieces[p].spawns;
                inside = [];
                kept = [];

                for ( s = 0; isdefined( spots ) && s < spots.size; s++ )
                {
                    probe.origin = spots[s].origin + ( 0, 0, 8 );

                    if ( isdefined( vols[0] ) && probe istouching( vols[0] ) || isdefined( vols[1] ) && probe istouching( vols[1] ) )
                        inside[inside.size] = spots[s];
                    else
                        kept[kept.size] = spots[s];
                }

                if ( inside.size == 0 )
                    continue;

                if ( kept.size > 0 )
                    pieces[p].spawns = kept;
                else
                {
                    for ( s = 0; s < inside.size; s++ )
                        inside[s].origin = inside[s].origin - ( 0, 0, 10000 );
                }
            }
        }

        wait 0.05;
    }

    probe delete();
}

// Both church zones live from the start, as if Leroy had broken the debris.
ch_open_zones()
{
    flag_wait( "zones_initialized" );
    flag_set( "church_door1" );
    maps\mp\zombies\_zm_zonemgr::enable_zone( "zone_church_main" );
    maps\mp\zombies\_zm_zonemgr::enable_zone( "zone_church_upstairs" );
}

ch_spawn_filter()
{
    flag_wait( "zones_initialized" );

    if ( !isdefined( level.create_spawner_list_func ) )
        return;

    level.ch_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::ch_create_spawner_list;
}

// The game's spawns in the church only (none in the graveyard, past the doorway's wall). The two
// barriers under the awning (the game's church1 and church2) only while a player is upstairs; on the
// M14 Side both always, on the Olympia Side never (they're on the M14 half: the user, 2026-11-21).
ch_create_spawner_list( zkeys )
{
    [[ level.ch_game_spawner_list ]]( zkeys );

    if ( !isdefined( level.zombie_spawn_locations ) )
        return;

    up = 0;
    players = get_players();
    big = players.size >= 3;

    for ( i = 0; i < players.size; i++ )
    {
        if ( players[i] maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_church_upstairs", 1 ) )
            up = 1;
    }

    kept = [];

    for ( i = 0; i < level.zombie_spawn_locations.size; i++ )
    {
        spot = level.zombie_spawn_locations[i];

        if ( !isdefined( spot.zone_name ) || spot.zone_name != "zone_church_main" && spot.zone_name != "zone_church_upstairs" )
            continue;

        ss = "";

        if ( isdefined( spot.script_string ) )
            ss = spot.script_string;

        awning = ss == "church1" || ss == "church2";

        // (M14 Side: both always. Olympia Side: never, they're on the M14 half. Default: only while
        // someone's upstairs. With 3 or 4 players, always, in every zone: the user, 2026-11-21; on the
        // Olympia Side they come over the middle railing.)
        if ( !big && ( level.fr_zone == 2 && awning || level.fr_zone == 0 && !up && awning ) )
            continue;

        kept[kept.size] = spot;
    }

    // M14 Side: 75% through its two barriers, 25% from the Olympia side's spots (they come over the
    // middle railing; the user, 2026-11-21). The game picks from this list at random, so the barriers
    // go in it weighted: 3 times the others' share (each barrier x 3 x the other spots' count, each
    // other spot x 2: 2 barriers, 3 others = 18 : 6). With 3 or 4 players, half and half, so the
    // windows can't just be camped (the user, 2026-11-21).
    if ( level.fr_zone == 1 )
    {
        share = 3;

        if ( big )
            share = 1;

        bars = [];
        others = [];

        for ( i = 0; i < kept.size; i++ )
        {
            ss = "";

            if ( isdefined( kept[i].script_string ) )
                ss = kept[i].script_string;

            if ( ss == "church1" || ss == "church2" )
                bars[bars.size] = kept[i];
            else
                others[others.size] = kept[i];
        }

        if ( bars.size > 0 && others.size > 0 )
        {
            kept = [];

            for ( i = 0; i < bars.size; i++ )
            {
                for ( w = 0; w < share * others.size; w++ )
                    kept[kept.size] = bars[i];
            }

            for ( i = 0; i < others.size; i++ )
            {
                for ( w = 0; w < bars.size; w++ )
                    kept[kept.size] = others[i];
            }
        }
    }

    // Double Side: half from each side, the side that's had fewer this round next (ch_ds_list).
    if ( level.fr_zone == 3 && kept.size > 0 )
    {
        level.ch_ds_all = kept;
        kept = ch_ds_list( kept );
    }

    if ( kept.size > 0 )
        level.zombie_spawn_locations = kept;
}

// Double Side's spawns (the user, v1.191): half the zombies on each side. The M14 side's come through its
// two barriers under the awning (church1, church2), half each. The Olympia side's: half through its
// barrier on the ground floor (church3), the rest by the drop down the scaffolding from the roof, all but
// the few from the ceiling (the faller, a tenth of the side's). The game picks a spot at random from the
// list each time, so each spot goes in it as many times as its share (out of 10 a side): just the side
// that's due (level.ch_ds_next: the one with fewer so far this round), or both sides when neither is.
ch_ds_list( all )
{
    sides = [];
    sides[0] = [];
    sides[1] = [];

    for ( i = 0; i < all.size; i++ )
    {
        kind = ch_ds_kind( all[i] );
        side = 1;
        times = 1;

        if ( kind == "bar" )
        {
            side = 0;
            times = 5;
        }
        else if ( kind == "low" )
            times = 5;
        else if ( kind == "drop" )
            times = 4;
        else if ( kind == "other" && ch_same_side( all[i].origin, ( 1500, 2150, 20 ) ) )
            side = 0;

        for ( k = 0; k < times; k++ )
            sides[side][sides[side].size] = all[i];
    }

    if ( isdefined( level.ch_ds_next ) && sides[level.ch_ds_next].size > 0 && getdvar( "ch_ds_balance" ) != "0" )
        return sides[level.ch_ds_next];

    return arraycombine( sides[0], sides[1], 1, 0 );
}

// What a church spawn spot is: "bar" (the M14 side's barriers under the awning), "low" (the Olympia side's
// barrier), "ceiling" (the faller upstairs), "drop" (the roof's drop down the scaffolding) or "other".
ch_ds_kind( spot )
{
    ss = "";

    if ( isdefined( spot.script_string ) )
        ss = spot.script_string;

    if ( ss == "church1" || ss == "church2" )
        return "bar";

    if ( ss == "church3" )
        return "low";

    if ( isdefined( spot.script_noteworthy ) && issubstr( spot.script_noteworthy, "faller" ) || distance2d( spot.origin, ( 1544, 1503, 0 ) ) < 60 && spot.origin[2] > 300 )
        return "ceiling";

    if ( distance2d( spot.origin, ( 1590, 2087, 0 ) ) < 60 && spot.origin[2] > 400 )
        return "drop";

    return "other";
}

// Double Side: which side the next zombie comes in on. Every new zombie's spawn spot counts for its side
// (spots the same as ch_ds_list), counted afresh each round; the side with fewer is next (a coin toss when
// they're even), and the list is cut to that side's spots straight away.
ch_ds_side_watch()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );
    count = array( 0, 0 );
    round = level.round_number;
    level.ch_ds_counts = count;

    for ( ;; )
    {
        wait 0.05;

        if ( level.fr_setup_mode )
            continue;

        if ( level.round_number != round )
        {
            round = level.round_number;
            count = array( 0, 0 );
        }

        zs = getaiarray( level.zombie_team );
        changed = !isdefined( level.ch_ds_next );

        for ( i = 0; i < zs.size; i++ )
        {
            z = zs[i];

            if ( !isdefined( z ) || is_true( z.ch_ds_counted ) || !isdefined( z.spawn_point ) )
                continue;

            z.ch_ds_counted = 1;
            kind = ch_ds_kind( z.spawn_point );
            side = 1;

            if ( kind == "bar" || kind == "other" && ch_same_side( z.spawn_point.origin, ( 1500, 2150, 20 ) ) )
                side = 0;

            count[side]++;
            changed = 1;
        }

        level.ch_ds_counts = count;

        if ( !changed )
            continue;

        if ( count[0] < count[1] )
            level.ch_ds_next = 0;
        else if ( count[1] < count[0] )
            level.ch_ds_next = 1;
        else
            level.ch_ds_next = randomint( 2 );

        if ( isdefined( level.ch_ds_all ) )
        {
            list = ch_ds_list( level.ch_ds_all );

            if ( list.size > 0 )
                level.zombie_spawn_locations = list;
        }
    }
}
