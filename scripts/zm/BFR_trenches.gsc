// BFR: the Trenches room (Origins; v1.3's new map). Its own script, as BFR.gsc is at the game's limit for
// text and names in one script. BFR.gsc registers the room with tr_register (getfunction); this script
// calls BFR's shared functions by their full path (scripts\zm\bfr::...).
//
// FIRST VERSION (2026-12-04, written without the game to hand): the game's zone names and the wall-buy
// names below come from Origins' own scripts; nothing here has been measured in the game yet. The room
// starts in setup mode until its spawns are pasted in (see tr_init).
#include maps\mp\_utility;
#include common_scripts\utility;
#include maps\mp\zombies\_zm_utility;

// ------------------------------------------------------------------
//  TRENCHES  (Origins)
//    The two trenches off the spawn room (the user, 2026-12-04). Each is its own zone of the room:
//      Gen 2 (no zone)        - between the spawn room and the Gen 2 area. The game's Remington on the
//                               wall, claymores in the little dugout.
//      Gen 3                  - between the spawn room and the Gen 3 area, with the B23R. The fire tunnel
//                               (down to the Fire staff's stairs) is blocked off and has no zombies.
//    Origins' zones (zm_tomb.gsc, working_zone_init): the spawn room's two exits are zone_start_b ->
//    zone_bunker_2a -> zone_bunker_2 (Gen 2's side) and zone_start_a -> zone_bunker_1a -> zone_bunker_1
//    (Gen 3's side; zone_bunker_1a is the one joined to zone_fire_stairs, the fire tunnel). So the
//    trenches should be zone_bunker_2a and zone_bunker_1a. GUESSED from the scripts: setup mode prints the
//    game's zone where you stand, to check.
//    The doors stay shut (BFR locks every door). The trench is open into its generator's area (the same
//    door opens both in the game), so that end needs a player wall (setup mode), and anyone who still gets
//    into another of the game's zones is put back at their spawn (tr_leave_guard).
//    No Panzer Soldat (tr_no_mechz). No generator is ever captured, so no recapture rounds and no perks.
// ------------------------------------------------------------------

tr_register()
{
    ch = scripts\zm\bfr::fr_add_challenge( "trenches", "Trenches", "tomb", "Origins", "zm_tomb", "tomb", "zclassic", "zclassic" );
    ch.defaults["round"] = -1;    // with claymores to buy: 10 for 1-2 players, 15 for 3-4
    ch.defaults["walkers"] = 0;
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // (the game's own: no generator is captured, so no perks; no box)
    ch.wall_weapon = "870mcs_zm"; // (the game's own Remington: nothing is put up by the mod)
    ch.main_func = ::tr_main;
    ch.init_func = ::tr_init;
    ch.splits_file = "trenches/splits.txt";
    ch.best_prefix = "tr_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: the Gen 2 trench
    ch.zone_off_name = "Gen 2";   // (not "Default": "Trenches - Gen 2" and "Trenches - Gen 3", the user, 2026-12-04)
    ch.zone_off_desc = "The Gen 2 trench: Remington and claymores.";
    ch.desc = "The trenches off the spawn room.";  // (the in-game Room page's line under its name)
    ch.zones = [];
    ch.zones[0] = scripts\zm\bfr::fr_add_zone( "Gen 3", "The Gen 3 trench: B23R, fire tunnel shut.", "trenches/splits_zone_a.txt", "tr_a_best_" );
}

// Which trench this game is: 2 or 3. (Written so the room can be split into two rooms later, "gen2trench"
// and "gen3trench", without touching the rest.)
tr_side()
{
    if ( level.fr_ch.id == "gen3trench" )
        return 3;

    if ( level.fr_ch.id == "trenches" && level.fr_zone == 1 )
        return 3;

    return 2;
}

// As the map loads (main): no Panzer Soldat. Its round tracker is Origins' own script, which no other map
// has, so it's looked up by name.
tr_main()
{
    f = getfunction( "maps/mp/zombies/_zm_ai_mechz", "mechz_round_tracker" );

    if ( isdefined( f ) )
        replacefunc( f, ::tr_no_mechz );
}

tr_no_mechz()
{
}

tr_init()
{
    // ============================ TRENCHES SETTINGS ============================
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo
    level.fr_no_boss_rounds = 1;     // (the Panzer: tr_no_mechz)
    level.fr_no_permaperks  = 1;
    level.fr_wallbuy_front_only = 1; // wall-buys can't be bought through their wall
    level.tr_guard          = 1;     // 1 = out of the trench into another of the game's zones: back to your spawn
    level.tr_side           = tr_side();

    // The game's zones that are the room (GUESSED from Origins' scripts: setup mode prints the zone you
    // stand in). "set tr_zones zone_a,zone_b" in the console before the map loads to try others.
    level.tr_zones = array( "zone_bunker_2a" );

    if ( level.tr_side == 3 )
        level.tr_zones = array( "zone_bunker_1a" );

    if ( getdvar( "tr_zones" ) != "" )
        level.tr_zones = strtok( getdvar( "tr_zones" ), "," );

    // Zombie spawns taken out: any of the game's spots within tr_cut_reach of these (the Gen 3 trench's fire
    // tunnel; setup mode prints the nearest spot as you walk: stand on it and paste it here).
    level.tr_cut_spawns = [];
    level.tr_cut_reach  = 100;

    // ---- Paste the lines from setup mode here (each trench has its own, below) ----
    // Gen 2 trench: nothing measured yet.
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.tb_barriers      = [];  // player walls: the end open to the Gen 2 area
    level.cs_zombie_walls  = [];

    // Gen 3 trench: nothing measured yet. Walls across the fire tunnel (players and zombies) and the end
    // open to the Gen 3 area (players).
    if ( level.tr_side == 3 )
    {
        level.pc_spawn_origins = [];
        level.pc_spawn_yaws    = [];
        level.tb_barriers      = [];
        level.cs_zombie_walls  = [];
        // level.tr_cut_spawns[0] = ( x, y, z );  // the fire tunnel's spawn
    }

    level.pc_moves = [];
    level.pc_copies = [];
    level.cs_removed_walls = [];
    // ==============================================================================

    // The Candy Shop's setup mode, with this room's names (dvars tr_barriers_z<n>, pc_spawn_tr_z<n>, ...;
    // its text file firstrooms\setup_tr_z<n>.txt).
    level.cs_prefix = "tr";
    level.cs_setup_title = "TRENCHES SETUP MODE";
    level.cs_controls = "Crouch + Melee = spawn here (players 1-4)     (the wall-buys are the game's own: nothing to place)";
    level.cs_info_rows = array( "Walk around: the game's zone and the nearest zombie spawn show at the left as they change.", "Room zones: " + tr_list_text( level.tr_zones ) );
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;
    sfx = "_z" + level.fr_zone;
    level.cs_dv_sfx = sfx;
    level.pc_dvar_suffix = "_tr" + sfx;
    level.fr_barrier_dvar = "tr_barriers" + sfx;
    level.cs_zombie_dvar = "tr_zombie_walls" + sfx;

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

    // The game's own wall-buys in the trench (the Remington and the claymores, or the B23R): the start
    // points count them (fr_room_points_setup), and with no spawn set yet you start in front of the gun.
    level.fr_room_map_buys = [];
    level.tr_auto_spot = tr_map_buys();

    for ( i = level.pc_spawn_slots - 1; i >= 0; i-- )
    {
        if ( isdefined( level.pc_spawn_origins[i] ) )
        {
            level.fr_spawn_origin = level.pc_spawn_origins[i];
            level.fr_spawn_yaw = level.pc_spawn_yaws[i];
        }
    }

    level.tb_walls_from_floor = 1;
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();

    // Setup mode until the trench's spawns are pasted in (or "set tr_setup 1").
    level.fr_setup_mode = level.pc_spawn_origins.size == 0 || getdvar( "tr_setup" ) == "1";
    level.fr_spawn_func = ::tr_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;

    // Power-ups only from kills in the trench.
    level.fr_drop_area_func = ::tr_in_room;

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );

    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_copies();
    level thread scripts\zm\bfr::pc_apply_moves();
    level thread scripts\zm\bfr::mb_no_box();               // no Mystery Box (or its light beam) anywhere
    level thread tr_open_zones();
    level thread tr_spawn_filter();

    if ( level.fr_setup_mode )
        level thread tr_setup_spawn_list();

    flag_set( "fr_challenge_ready" );
}

tr_list_text( list )
{
    text = "";

    for ( i = 0; i < list.size; i++ )
    {
        if ( i > 0 )
            text = text + ", ";

        text = text + list[i];
    }

    return text;
}

// The game's zone volumes of the room.
tr_volumes()
{
    vols = [];

    for ( z = 0; z < level.tr_zones.size; z++ )
    {
        ents = getentarray( level.tr_zones[z], "targetname" );

        for ( i = 0; i < ents.size; i++ )
        {
            if ( isdefined( ents[i].classname ) && ents[i].classname == "info_volume" )
                vols[vols.size] = ents[i];
        }
    }

    return vols;
}

tr_touching_any( ent, vols )
{
    for ( i = 0; i < vols.size; i++ )
    {
        if ( ent istouching( vols[i] ) )
            return 1;
    }

    return 0;
}

// The game's own wall-buys in the room (a spot 44 out from the wall, in the room, is in one of its
// zones): each is added to the start points' buys (level.fr_room_map_buys). Returns a spot on the floor in
// front of the room's gun (not the claymores), facing it, or undefined.
tr_map_buys()
{
    vols = tr_volumes();

    if ( vols.size == 0 )
        return undefined;

    probe = spawn( "script_origin", vols[0].origin );
    structs = getstructarray( "weapon_upgrade", "targetname" );
    best = undefined;

    for ( i = 0; i < structs.size; i++ )
    {
        s = structs[i];

        if ( !isdefined( s.zombie_weapon_upgrade ) )
            continue;

        wall = scripts\zm\bfr::dn_wallbuy_spot( s );

        for ( side = 1; side >= -1; side = side - 2 )
        {
            p = wall.origin + anglestoforward( ( 0, wall.yaw + 90 * side, 0 ) ) * 44;
            probe.origin = p;

            if ( !tr_touching_any( probe, vols ) )
                continue;

            if ( !isinarray( level.fr_room_map_buys, s.zombie_weapon_upgrade ) )
                level.fr_room_map_buys[level.fr_room_map_buys.size] = s.zombie_weapon_upgrade;

            if ( !isdefined( best ) && s.zombie_weapon_upgrade != "claymore_zm" )
            {
                down = bullettrace( p + ( 0, 0, 8 ), p - ( 0, 0, 200 ), 0, undefined );

                if ( down["fraction"] < 1 )
                    p = down["position"];

                best = spawnstruct();
                best.origin = ( int( p[0] ), int( p[1] ), int( p[2] ) + 1 );
                best.yaw = int( angleclamp180( wall.yaw - 90 * side ) );
            }

            break;
        }
    }

    probe delete();
    return best;
}

tr_on_spawn()
{
    if ( isdefined( level.fr_spawn_origin ) )
        self thread scripts\zm\bfr::pc_teleport();
    else if ( isdefined( level.tr_auto_spot ) )
        self thread tr_to_auto_spot();

    if ( is_true( level.tr_guard ) )
        self thread tr_leave_guard();

    if ( level.fr_setup_mode )
        self thread tr_setup_watch();
}

// No spawn set yet (setup mode): in front of the room's gun, players side by side.
tr_to_auto_spot()
{
    self endon( "disconnect" );
    wait 0.05;
    n = self getentitynumber();
    spot = level.tr_auto_spot.origin + anglestoright( ( 0, level.tr_auto_spot.yaw, 0 ) ) * ( 36 * n );
    self setorigin( spot );
    self setplayerangles( ( 0, level.tr_auto_spot.yaw, 0 ) );
    flag_wait( "zones_initialized" );
    self scripts\zm\bfr::fr_enable_my_zone();
}

// The game's zone a spot or player is in (the first that has it), or undefined.
tr_zone_of( ent )
{
    if ( !isdefined( level.zones ) )
        return undefined;

    keys = getarraykeys( level.zones );

    for ( i = 0; i < keys.size; i++ )
    {
        if ( ent maps\mp\zombies\_zm_zonemgr::entity_in_zone( keys[i], 1 ) )
            return keys[i];
    }

    return undefined;
}

// Power-ups: from kills in the room's zones (level.fr_drop_area_func).
tr_in_room( pos )
{
    if ( !isdefined( level.tr_probe ) )
        level.tr_probe = spawn( "script_origin", pos );

    level.tr_probe.origin = pos + ( 0, 0, 16 );

    if ( !isdefined( level.tr_vols ) )
        level.tr_vols = tr_volumes();

    return tr_touching_any( level.tr_probe, level.tr_vols );
}

// Out of the trench into another of the game's zones (the generator's area, the spawn room, the fire
// tunnel): back at your spawn. Outside every zone (the trench's walls and lips): nothing. Never in setup
// mode, while down, or in photo mode.
tr_leave_guard()
{
    self endon( "disconnect" );
    self endon( "death" );
    level endon( "end_game" );
    flag_wait( "zones_initialized" );
    wait 1;
    out_for = 0;

    for ( ;; )
    {
        wait 0.25;

        if ( level.fr_setup_mode || self.sessionstate != "playing" || self maps\mp\zombies\_zm_laststand::player_is_in_laststand() || self scripts\zm\bfr::fr_photo_safe() )
        {
            out_for = 0;
            continue;
        }

        zone = tr_zone_of( self );

        if ( !isdefined( zone ) || isinarray( level.tr_zones, zone ) )
        {
            out_for = 0;
            continue;
        }

        out_for = out_for + 0.25;

        if ( out_for < 0.5 )
            continue;

        out_for = 0;

        if ( !self scripts\zm\bfr::pc_place_at_spawn() && isdefined( level.tr_auto_spot ) )
            self setorigin( level.tr_auto_spot.origin );
    }
}

// The room's zones live from the start (their doors stay shut: the zones next door stay off).
tr_open_zones()
{
    flag_wait( "zones_initialized" );

    for ( i = 0; i < level.tr_zones.size; i++ )
    {
        if ( isdefined( level.zones[level.tr_zones[i]] ) )
            maps\mp\zombies\_zm_zonemgr::enable_zone( level.tr_zones[i] );
        else
            iprintln( "^1Trenches: Origins has no zone " + level.tr_zones[i] );
    }
}

tr_spawn_filter()
{
    flag_wait( "zones_initialized" );

    if ( !isdefined( level.create_spawner_list_func ) )
        return;

    level.tr_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::tr_create_spawner_list;
}

// The game's spawns in the room's zones only, less the cut ones (the fire tunnel's).
tr_create_spawner_list( zkeys )
{
    [[ level.tr_game_spawner_list ]]( zkeys );

    if ( !isdefined( level.zombie_spawn_locations ) )
        return;

    kept = [];

    for ( i = 0; i < level.zombie_spawn_locations.size; i++ )
    {
        spot = level.zombie_spawn_locations[i];

        if ( !isdefined( spot.zone_name ) || !isinarray( level.tr_zones, spot.zone_name ) )
            continue;

        if ( tr_cut_spot( spot.origin ) )
            continue;

        kept[kept.size] = spot;
    }

    if ( kept.size > 0 )
        level.zombie_spawn_locations = kept;
}

tr_cut_spot( pos )
{
    for ( i = 0; i < level.tr_cut_spawns.size; i++ )
    {
        if ( distance( pos, level.tr_cut_spawns[i] ) < level.tr_cut_reach )
            return 1;
    }

    return 0;
}

// ------------------------------------------------------------------
//  Setup mode's own help: the game's zone you're in and the nearest zombie spawn, printed (top left) as
//  they change, and every zombie spawn of the room's zones in firstrooms\setup_tr_spawns.txt.
// ------------------------------------------------------------------

tr_setup_watch()
{
    self endon( "disconnect" );
    level endon( "end_game" );
    flag_wait( "zones_initialized" );
    last_zone = "";
    last_spot = -1;

    for ( ;; )
    {
        wait 0.5;
        zone = tr_zone_of( self );

        if ( !isdefined( zone ) )
            zone = "no zone";

        if ( zone != last_zone )
        {
            tag = "^1not the room^7";

            if ( isinarray( level.tr_zones, zone ) )
                tag = "^2the room^7";

            self iprintln( "Game zone here: " + zone + " (" + tag + ")" );
            last_zone = zone;
        }

        spots = tr_room_spawn_spots();
        near = -1;
        near_d = 0;

        for ( i = 0; i < spots.size; i++ )
        {
            d = distance( self.origin, spots[i].origin );

            if ( near < 0 || d < near_d )
            {
                near = i;
                near_d = d;
            }
        }

        if ( near >= 0 && near != last_spot && near_d < 200 )
        {
            cut = "";

            if ( tr_cut_spot( spots[near].origin ) )
                cut = " ^3(cut)^7";

            self iprintln( "Zombie spawn " + near + " here: " + scripts\zm\bfr::fr_vec_text( spots[near].origin ) + cut );
            last_spot = near;
        }
    }
}

// Every zombie spawn spot of the room's zones (the game's lists, whatever is on).
tr_room_spawn_spots()
{
    spots = [];

    for ( z = 0; z < level.tr_zones.size; z++ )
    {
        zone = level.zones[level.tr_zones[z]];

        if ( !isdefined( zone ) || !isdefined( zone.spawn_locations ) )
            continue;

        for ( i = 0; i < zone.spawn_locations.size; i++ )
            spots[spots.size] = zone.spawn_locations[i];
    }

    return spots;
}

tr_setup_spawn_list()
{
    flag_wait( "zones_initialized" );

    if ( !scripts\zm\bfr::fr_io_available() )
        return;

    spots = tr_room_spawn_spots();
    f = fs_fopen( "firstrooms/setup_tr_spawns.txt", "write" );
    fs_write( f, "Trenches: the zombie spawns of " + tr_list_text( level.tr_zones ) + "\n" );

    for ( i = 0; i < spots.size; i++ )
    {
        kind = "";

        if ( isdefined( spots[i].script_noteworthy ) )
            kind = spots[i].script_noteworthy;

        fs_write( f, "" + i + ": " + scripts\zm\bfr::fr_vec_text( spots[i].origin ) + "  " + kind + "\n" );
    }

    fs_fclose( f );
}
