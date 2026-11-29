// Bledder's First Rooms: the Garage (TranZit), in its own script (v1.192). BFR.gsc is at the game's limit
// for text and names in one script, so the rooms' own code is moving into scripts of their own, the way
// BFR_church.gsc started. Moved word for word: BFR registers the room with getfunction( "scripts/zm/bfr_garage",
// "gr_main" / "gr_init" ), and this script reaches BFR's functions by path (scripts\zm\bfr::name). The
// window barricades, doors and other gr_ code other rooms use stay in BFR.gsc.
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\gametypes_zm\_hud_util;

// Load-time: with the Power setting on, a Double Tap machine stands where it was placed in setup mode
// (the game puts it up with its other perk machines).
gr_main()
{
    // Every climb goes through dn_dotraverse (the Diner's copy of the game's): with the metal garage door
    // shut, no zombie crawls under it either way (gr_crawl_blocked; cutting the crawl's links doesn't take).
    level.dn_traverse_fn = getfunction( "maps/mp/animscripts/traverse/zm_shared", "dotraverse" );

    if ( isdefined( level.dn_traverse_fn ) )
        replacefunc( level.dn_traverse_fn, scripts\zm\bfr::dn_dotraverse );

    // ---- Paste the Double Tap line from setup mode here ----
    level.gr_dt_origin = ( -5436, -7738, -58 );  // lined up against the wall and on the floor as the map loads
    level.gr_dt_yaw    = 90;
    // ==========================================================

    // The lines pasted in this file replace what setup mode saved earlier this session, once for each
    // new set of lines (bump this number with each new set).
    level.gr_baked = "15";

    if ( getdvar( "gr_baked" ) != level.gr_baked )
    {
        setdvar( "gr_dt", "" );
        setdvar( "gr_doors", "" );
        prefixes = array( "gr", "gr_a", "gr_b" );
        sfxs = array( "", "_z1", "_z2" );

        for ( z = 0; z < prefixes.size; z++ )
        {
            names = array( prefixes[z] + "_wall", prefixes[z] + "_olympia", prefixes[z] + "_nades", "gr_barriers" + sfxs[z], "gr_zombie_walls" + sfxs[z], "pc_spawn_gr" + sfxs[z], "pc_spawn2_gr" + sfxs[z], "pc_spawn3_gr" + sfxs[z], "pc_spawn4_gr" + sfxs[z], "pc_copies_gr" + sfxs[z], "pc_moves_gr" + sfxs[z] );

            for ( i = 0; i < names.size; i++ )
                setdvar( names[i], "" );
        }

        setdvar( "gr_baked", level.gr_baked );
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "gr_dt" );

    if ( isdefined( captured ) )
    {
        level.gr_dt_origin = captured.origin;
        level.gr_dt_yaw = captured.yaw;
    }

    level.gr_perk_fn = maps\mp\zombies\_zm_perks::perk_machine_spawn_init;
    replacefunc( level.gr_perk_fn, ::gr_perk_machine_spawn_init );
}

gr_perk_machine_spawn_init()
{
    disabledetouronce( level.gr_perk_fn );

    // Which side of the game's perk machines stands against a wall, for lining one up.
    level.gr_perk_back = gr_perk_back_axis();

    if ( scripts\zm\bfr::fr_ch_value( level.fr_ch, "power" ) && isdefined( level.gr_dt_origin ) )
    {
        // A machine for this game (the game's own test, from perk_machine_spawn_init).
        location = level.scr_zm_map_start_location;

        if ( ( location == "default" || location == "" ) && isdefined( level.default_start_location ) )
            location = level.default_start_location;

        // On the floor, its back flat against the wall it was put by.
        level.gr_dt_origin = scripts\zm\bfr::gr_flush_dt( level.gr_dt_origin, level.gr_dt_yaw );

        s = spawnstruct();
        s.origin = level.gr_dt_origin;
        s.angles = ( 0, level.gr_dt_yaw, 0 );
        s.script_noteworthy = "specialty_rof";
        s.model = "zombie_vending_doubletap2";
        s.script_string = level.scr_zm_ui_gametype + "_perks_" + location;
        s.targetname = "zm_perk_machine";

        if ( !isdefined( level.struct_class_names["targetname"]["zm_perk_machine"] ) )
            level.struct_class_names["targetname"]["zm_perk_machine"] = [];

        n = level.struct_class_names["targetname"]["zm_perk_machine"].size;
        level.struct_class_names["targetname"]["zm_perk_machine"][n] = s;
        level.gr_dt_live = 1;
    }

    [[ level.gr_perk_fn ]]();
}

// The side of the game's perk machines that stands against a wall: 0 = their forward, 1 = back, 2 = left,
// 3 = right (worked out from the map's own machine spots, before any machine stands there). -1 if it
// can't tell.
gr_perk_back_axis()
{
    votes = array( 0, 0, 0, 0 );
    spots = getstructarray( "zm_perk_machine", "targetname" );

    for ( i = 0; i < spots.size; i++ )
    {
        if ( !isdefined( spots[i].origin ) || !isdefined( spots[i].angles ) )
            continue;

        f = anglestoforward( ( 0, spots[i].angles[1], 0 ) );
        r = anglestoright( ( 0, spots[i].angles[1], 0 ) );
        dirs = array( f, f * -1, r * -1, r );
        c = spots[i].origin + ( 0, 0, 40 );
        best = -1;
        best_d = 64;

        for ( k = 0; k < 4; k++ )
        {
            trace = bullettrace( c, c + dirs[k] * 64, 0, undefined );

            if ( trace["fraction"] < 1 && trace["fraction"] * 64 < best_d )
            {
                best = k;
                best_d = trace["fraction"] * 64;
            }
        }

        if ( best >= 0 )
            votes[best] = votes[best] + 1;
    }

    top = -1;
    top_n = 0;

    for ( k = 0; k < 4; k++ )
    {
        if ( votes[k] > top_n )
        {
            top = k;
            top_n = votes[k];
        }
    }

    return top;
}

gr_init()
{
    // The menu's choice as the garage's own side numbers (all below go by these): 1 the M14 side (the
    // menu's no zone), 2 the Olympia side (its first zone), 0 both sides (its second).
    level.gr_zone = 1;

    if ( level.fr_zone == 1 )
        level.gr_zone = 2;
    else if ( level.fr_zone == 2 )
        level.gr_zone = 0;

    // ============================ GARAGE SETTINGS ============================
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo
    level.fr_no_boss_rounds = 1;     // 1 = no boss rounds (TranZit has none anyway)
    level.fr_no_permaperks  = 1;     // 1 = no permaperks at all during the run (and none earned mid-run)
    level.gr_garage_door_gap = 32;   // how far the metal garage door stands off the floor (zombies crawl under)
    level.fr_wallbuy_front_only = 1; // the grenades can't be bought from the other side of their wall
    level.gr_drop_olympia_riser = 1; // no zombies from the ground spawn right by the Olympia (every zone)
    level.fr_jug_label_pos = array( 17.4, -82.7 );  // the health number on the Juggernog icon: its middle here (from a screenshot)

    // ---- Paste the lines from setup mode here ----
    // The M14 (Prone + Melee) and the Olympia (Stand + Melee) wall-buys.
    level.gr_wall_origin    = ( -4171, -7766, -4 );
    level.gr_wall_yaw       = 90;
    level.gr_olympia_origin = ( -5074, -7804, -6 );
    level.gr_olympia_yaw    = 0;
    // Grenades wall-buy (Crouch + Use).
    level.gr_nade_origin = ( -4578, -7750, 3 );
    level.gr_nade_yaw    = 90;
    // One spawn per player (each game shuffles who gets which). Unset ones stand next to the others.
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.pc_spawn_origins[0] = ( -4868, -7543, -60 );  level.pc_spawn_yaws[0] = 309;
    level.pc_spawn_origins[1] = ( -4631, -7898, -61 );  level.pc_spawn_yaws[1] = 116;
    level.pc_spawn_origins[2] = ( -4974, -7565, -61 );  level.pc_spawn_yaws[2] = 222;
    level.pc_spawn_origins[3] = ( -4515, -7915, -61 );  level.pc_spawn_yaws[3] = 49;
    // Solid player walls: each is a straight wall between two floor points; zombies pass through, players can't.
    level.tb_barriers = [];
    // The openings along the front are filled flush with the inside of the wall as the map loads
    // (gr_flush_doorways): each from one side to the other, roughly, on the wall's line. The car's
    // doorway stops zombies too.
    level.gr_flush_doorways = [];
    level.gr_flush_doorways[0] = array( ( -4500, -7492, -63 ), ( -4380, -7492, -63 ) );  // the metal garage door (no proning under it)
    // Zombie walls: walls from the list above that stop zombies too. (The front door has its own,
    // just across its doorway: zombies crawl in under the metal garage door.)
    level.cs_zombie_walls = [];
    // The front door: where its door stands shut (it goes back there, shut, after the doors open).
    level.gr_front_door = ( -4862, -7495, -63 );
    // Moved objects: original spot, new spot, facing (then tilt: pitch, roll).
    level.pc_moves = [];
    level.pc_moves[0] = array( ( -4656, -7373, 0 ), ( -4638, -7331, -3 ), 341, 0, 0 );
    level.pc_moves[1] = array( ( -4680, -7977, 6 ), ( -5000, -7474, -37 ), 90, 0, 0 );
    // Copied objects: model, spot, facing (then tilt: pitch, roll). Just looks: put a wall across to block.
    level.pc_copies = [];
    // The doorway next to the front door: one of TranZit's burned-out cars across it, pushed up against
    // it from outside (flush with the wall, centred on the doorway and on the ground as the map loads).
    // (The dumpster instead: "me_dumpster_close" with gr_dumpster_out -50, in the doorway itself. The
    // car is longer than the doorway, so it stays outside the wall.)
    level.pc_copies[0] = array( "veh_t6_civ_60s_coupe_dead", ( -4986.4, -7449.14, -64 ), 0, 0, 0 );  // (where gr_place_doorway_dumpster puts it: no slide)
    level.pc_copies_notsolid = 1;  // (just looks from the start: the doorway's walls do the blocking)

    // Testing: "set gr_no_car 1" in the console (then restart the map) leaves the car out.
    if ( getdvar( "gr_no_car" ) == "1" )
        level.pc_copies = [];
    level.gr_dumpster_out = 0;  // then this far out from the wall's outside face (minus: in toward the garage)
    // The car's doorway, from one side to the other (filled flush, players and zombies: gr_flush_doorways).
    level.gr_double_door_wall = array( ( -5051, -7508, -63 ), ( -4930, -7508, -63 ) );
    // The inside of the front wall there (its measuring is thrown off by the glass walls inside: this is
    // what it measures at the front door and the garage door, on the same wall).
    level.gr_double_door_face = -7496;
    level.gr_double_door_out = 17;  // its walls this far out from the inside of the wall, toward the car (sides closed off)
    // Zombies from the ground spawns outside on the Olympia's side of this line (through both
    // doorways between the sides) crawl in under the car, with the garage door's crawl, in every zone.
    level.gr_car_side_line = array( ( -4553, -7573, -62 ), ( -4553, -7877, -62 ) );
    // Where along the car (from its origin, toward its front) they crawl in: the one way clear through
    // both its sides, its door holes and windows from -12 to 16 (from its mesh), less half a zombie's
    // width each side, so they go over the seats and not through its panels.
    level.gr_car_window_span = array( -1, 5 );
    level.gr_car_crawl_after = 15;  // after the crawl, this much further in
    level.gr_car_crawl_after_speed = 40;  // at this speed (units a second: crawling pace)
    level.gr_car_crawl_getup = 0.5;  // how much of the crawl's getting up plays (0 none, 1 all: its end is an arm swing)
    level.gr_car_crawl_height = 15; // the crawl this far up off the ground (through the car, not under it)
    // The share of them that do (each zombie picked at random). The rest come in the other way:
    // Olympia Side, over the front door's sandbags; M14 Side, under the garage door; Both Sides, as
    // they find.
    level.gr_car_share = 0.45;
    // Solo: the ways in on the side the player's standing on (the M14 side or the alley side) spawn
    // this many times as many zombies as the others (all still spawn). (M14 Side: level.gr_side_share
    // instead, below.)
    level.gr_side_bias = 1.5;
    level.cs_removed_walls = [];
    // The back doorway (to the right of the grenades, between the Olympia side and the M14 side): a door
    // shut in it in every zone, centred in its frame as the map loads (model, rough spot, facing), with a
    // thin wall right at the door that stops players and zombies. The doorway: from one side to the other.
    level.gr_frame_door_model = "p_rus_door_white_plain_right";  // if the front door's own isn't found
    level.gr_frame_doors = [];
    // Each: rough spot, facing, the doorway from one side to the other. The back doorway, every zone:
    // (Its spot as centred in the frame on a run: baked in, so it doesn't slide there.)
    level.gr_frame_doors[0] = array( ( -4571.56, -7932.01, -62 ), 91, array( ( -4553, -7877, -62 ), ( -4541, -7929, -62 ) ) );

    // The bathroom's doorway from the garage (to find its door to the outside).
    level.gr_bath_inner = array( ( -4942, -7932, -62 ), ( -4947, -7877, -62 ) );

    // ---- Zones: picked in the menu (the top of Challenge). Each starts from the lines above. ----
    // Zone A (M14 Side): the bathroom open (its window's zombies too), its door to the outside (the
    // garage's own) shut, with a wall across it that stops zombies: they come into the bathroom only
    // through its window. No ground spawn right by the Olympia (no zone has it). Nobody crawls in under
    // the car (they'd get stuck in the alley). (Front door and garage door: the block below.)
    if ( level.gr_zone == 1 )
    {
        level.gr_bath_outside_shut = 1;
        level.gr_no_car_crawl = 1;
        // Solo: two halves, split by the line through the doorway left of the grenades: the bay (the
        // M14, the shed window and the bay's back window) and the lobby (the grenades and the bathroom:
        // the front door's sandbags and the bathroom window). The half the player's in gets this share
        // of the zombies, the other half the rest.
        level.gr_side_share = 0.75;  // (3 to 1: the user, v1.17; was 0.67)
        level.pc_spawn_origins[0] = ( -4868, -7543, -60 );  level.pc_spawn_yaws[0] = 309;
        level.pc_spawn_origins[1] = ( -4513, -7909, -61 );  level.pc_spawn_yaws[1] = 29;
        level.pc_spawn_origins[2] = ( -5133, -7902, -61 );  level.pc_spawn_yaws[2] = 359;
        level.pc_spawn_origins[3] = ( -4288, -7554, -60 );  level.pc_spawn_yaws[3] = 271;
    }

    // Both Sides and M14 Side: the front door open with sandbags, as in Olympia Side, and the metal
    // garage door shut right down (no crawling in under it).
    if ( level.gr_zone != 2 )
    {
        level.gr_garage_door_gap = 0;     // shut right down
        level.gr_garage_door_shut = 1;    // and zombies' crawls under it cut
        level.gr_front_door_open = 1;
        level.gr_front_door_barrier = 1;
        // The front doorway, from setup mode (a little out from it): only where the sandbags go, not a wall.
        level.gr_barrier_line = array( ( -4859, -7456, -64 ), ( -4803, -7456, -63 ) );
        level.gr_flush_doorways[1] = array( ( -4859, -7493, -63 ), ( -4803, -7493, -63 ) );  // (players only: zombies vault in)
        level.gr_barrier_model = "p_glo_sandbags_green_lego_mdl";
        level.dw_open_walls = [];
        level.dw_vault_from = 50;
        level.dw_vault_centre = 1;
        level.dw_vault_one = 1;
        level.dw_no_vault_out = 1;  // (zombies come in over the sandbags, never back out)
    }

    // Zone B: the Olympia side and the bathroom. The front doorway through to the M14 side shut with a
    // door like the back doorway's (that one is shut in every zone, above), stopping zombies too;
    // none spawn on that side, or run off there while you're down. The front door stands open (zombies
    // come through it too); the bathroom is open (its door went to the back doorway).
    if ( level.gr_zone == 2 )
    {
        // The front doorway (left of the grenades), through to the service bay: a window like the front
        // door's (the user, 2026-11-15; it was shut with a door like the back one's): sandbags and one
        // of the map's real windows on its bay side, rebuilt from the lobby (gr_lobby_doorway). Its
        // zombies come from the ground spawn outside by the metal garage door (level.gr_bay_spawn),
        // crawl in under that door with the game's own crawl (gr_bay_crawlers), then tear the boards
        // and vault in. The doorway from one side to the other, and the spawn.
        level.gr_lobby_doorway = array( ( -4553, -7573, -62 ), ( -4553, -7626, -62 ) );
        level.gr_bay_spawn = ( -4050, -7300, -62 );
        level.gr_front_door_open = 1;
        // Sandbags across the open front door, and zombies coming in vault them like the Candy Shop's
        // railing, with the same settings (gr_front_door_barrier).
        level.gr_front_door_barrier = 1;
        // The front doorway, from setup mode (a little out from it): only where the sandbags go, not a wall.
        level.gr_barrier_line = array( ( -4859, -7456, -64 ), ( -4803, -7456, -63 ) );
        // The open front door filled flush with the inside of the wall too (players only: zombies vault in).
        level.gr_flush_doorways[1] = array( ( -4859, -7493, -63 ), ( -4803, -7493, -63 ) );
        level.gr_barrier_model = "p_glo_sandbags_green_lego_mdl";  // about 64 wide, 43 high (always loaded on TranZit)
        level.dw_open_walls = [];   // (the doorway's line, once it's measured)
        level.dw_vault_from = 50;   // zombies start the vault this far out from the sandbags
        level.dw_vault_centre = 1;  // and walk to their middle first, vaulting only from there
        level.dw_vault_one = 1;     // and all with the one take that lands them furthest in
        level.dw_no_vault_out = 1;  // (in over the sandbags, never back out)
        // The line between the two sides (through both doorways): zombies only on the Olympia's side.
        level.gr_side_line = array( ( -4553, -7573, -62 ), ( -4553, -7877, -62 ) );
        // Nobody crawls in under the car (the user, 2026-11-08). Instead, one spawn behind the Diner (the
        // road side): its zombies climb onto the Diner's roof with the game's own climb, then jump down off
        // its east edge into the alley with the game's own jump (gr_roof_climbers).
        level.gr_no_car_crawl = 1;
        level.gr_roof_riser = ( -5718, -7272, -40 );          // the ground spawn (zone_roadside_west's)
        level.gr_roof_top = ( -5640, -7786, 243 );            // on the roof, by the jump down
        level.gr_roof_landing = ( -5398, -7786, -36 );        // where the jump lands, in the alley
        level.pc_spawn_origins[0] = ( -4868, -7543, -60 );  level.pc_spawn_yaws[0] = 309;
        level.pc_spawn_origins[1] = ( -4968, -7556, -61 );  level.pc_spawn_yaws[1] = 220;
        level.pc_spawn_origins[2] = ( -5379, -7884, -65 );  level.pc_spawn_yaws[2] = 36;
        level.pc_spawn_origins[3] = ( -4616, -7903, -61 );  level.pc_spawn_yaws[3] = 117;
    }

    // Both Sides: the same as Alley (the user, 2026-11-08): nobody crawls in under the car, and the
    // spawn behind the Diner sends its zombies over the Diner's roof and down into the alley.
    if ( level.gr_zone == 0 )
    {
        level.gr_no_car_crawl = 1;
        level.gr_roof_riser = ( -5718, -7272, -40 );
        level.gr_roof_top = ( -5640, -7786, 243 );
        level.gr_roof_landing = ( -5398, -7786, -36 );
    }

    // Ground spawns by the Olympia left out (spots from setup mode's second info line).
    level.gr_skip_spawns = [];
    // Spawns outside used though they're far from the Olympia. M14 Side and Both Sides: the one behind
    // the gas station's shed (zombies walk out from it). (Not the ground spawn by the shed's green
    // safety light, ( -4050, -7300 ), whose zombies went in under the garage door.)
    level.gr_add_spawns = [];

    if ( level.gr_zone != 2 )
        level.gr_add_spawns[0] = ( -3441, -7422, -62 );

    // Their zombies climb in through the M14 room's east window (its sheets made see-through by an
    // image in storage\t6\images): the window's middle on the inside of the wall, on the floor, and
    // which way it faces out. With the game's own window climb (scripted: the window is solid).
    level.gr_shed_window = array( ( -4171, -7590, -60 ), 0 );
    level.gr_shed_window_late = 25;  // the climb this much nearer the window (they vaulted early and landed short)
    // A boardable barricade in it: the game's six boards across the outside, which the shed's zombies
    // tear off (with the game's own tear) before climbing in, and players rebuild (hold Use; no points,
    // as with every barricade here). The opening's top-left and bottom-right corners
    // (looking out), from setup mode.
    level.gr_window_corners = array( ( -4171, -7562, 39 ), ( -4171, -7624, -23 ) );
    level.gr_window_boards_off = 1.5;  // the boards this far out from the wall's outside face (flush)
    // The same barricade over the front door's sandbags (wherever they're up): the doorway's middle on
    // its inside face, on the floor; which way is out; its width; where the boards' middle goes (the
    // lowest board just on top of the sandbags, 43 high). Zombies coming in over the sandbags tear its
    // boards off first, then vault.
    level.gr_front_bar_spot = array( ( -4832, -7496, -64 ), 90, 57, 3 );
    // Baked in from a run (raw\scriptdata\firstrooms\garage_bake_z<zone>.txt), so these are up in place
    // as the map loads instead of measured a few seconds in: the front doorway's sandbags (the middle
    // of its frame on the floor, its width, along it), and the walls' thickness at the two barricades.
    level.gr_sandbags_baked = array( ( -4832.11, -7493, -64.5116 ), 57.731, ( 1, 0, 0 ) );
    level.gr_front_bar_thick = 4.02539;
    level.gr_shed_bar_thick = 11.0244;
    // ==============================================================================

    // The Candy Shop's setup mode, with the garage's names.
    level.cs_prefix = "gr";
    level.cs_setup_title = "GARAGE SETUP MODE";
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;

    // Setup mode saves this session's spots in dvars: pc_spawn_gr, gr_barriers, gr_wall, ... (Zone A:
    // pc_spawn_gr_z1, gr_barriers_z1, gr_a_wall, ...; Zone B: _z2, gr_b_), so each zone keeps its own.
    sfx = "";

    if ( level.gr_zone > 0 )
    {
        sfx = "_z" + level.gr_zone;
        level.cs_prefix = "gr_a";

        if ( level.gr_zone == 2 )
            level.cs_prefix = "gr_b";
    }

    level.pc_dvar_suffix = "_gr" + sfx;
    level.fr_barrier_dvar = "gr_barriers" + sfx;
    level.cs_zombie_dvar = "gr_zombie_walls" + sfx;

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
        level.gr_wall_origin = captured.origin;
        level.gr_wall_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::cs_dv( "olympia" ) );

    if ( isdefined( captured ) )
    {
        level.gr_olympia_origin = captured.origin;
        level.gr_olympia_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( scripts\zm\bfr::cs_dv( "nades" ) );

    if ( isdefined( captured ) )
    {
        level.gr_nade_origin = captured.origin;
        level.gr_nade_yaw = captured.yaw;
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

    // The M14 is the challenge's own wall-buy (the core script puts it up); the Olympia and the
    // grenades go up below.
    level.fr_wall_origin = level.gr_wall_origin;
    level.fr_wall_yaw = level.gr_wall_yaw;
    level.cs_olympia_origin = level.gr_olympia_origin;
    level.cs_olympia_yaw = level.gr_olympia_yaw;
    level.fr_spawn_origin = level.pc_spawn_origins[0];
    level.fr_spawn_yaw = level.pc_spawn_yaws[0];

    // Grenades: frag grenades with Semtex's outline (as in the Diner). With them to buy, the default
    // start round goes up with more players (fr_auto_round).
    level.cs_nade_weapon = "frag_grenade_zm";
    level.cs_nade_chalk  = "sticky_grenade_zm";
    level.cs_nade_reach  = 96;
    level.cs_nade_origin = level.gr_nade_origin;
    level.cs_nade_yaw    = level.gr_nade_yaw;
    level.fr_has_grenades = isdefined( level.cs_nade_origin );
    level.cs_info_func = ::gr_info_rows;
    level.cs_dt_func = ::gr_capture_dt;

    // The garage's doors all count as one door in the game: a piece moved by hand doesn't drag the
    // others along.
    level.pc_no_door_follow = 1;

    level.tb_walls_from_floor = 1;
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();

    // Setup mode until the M14 and player 1's spawn are set (or "set gr_setup 1"). Until player 1's
    // spawn is set, everyone starts in the middle of the garage.
    level.fr_setup_mode = !isdefined( level.fr_wall_origin ) || !isdefined( level.fr_spawn_origin ) || getdvar( "gr_setup" ) == "1";
    level.fr_spawn_func = ::gr_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );
    precachemodel( "collision_wall_64x64x10_standard" );  // TranZit's own thin wall (the back door)

    // The window barricade's boards (the game's own, loaded on TranZit for its barricades).
    if ( isdefined( level.gr_window_corners ) || isdefined( level.gr_front_bar_spot ) )
    {
        for ( i = 1; i <= 6; i++ )
            precachemodel( "p6_anim_zm_barricade_board_0" + i );
    }

    // The doorways' doors are the same door as the front door's (the one with the window), when its
    // model is found; otherwise the plain door above.
    level.gr_frame_door_turn = 0;
    front_model = gr_front_door_model();

    if ( isdefined( front_model ) )
    {
        level.gr_frame_door_model = front_model;
        level.gr_frame_door_turn = 180;  // it faces the other way from the plain door
    }

    precachemodel( level.gr_frame_door_model );

    if ( is_true( level.gr_front_door_barrier ) )
    {
        precachemodel( level.gr_barrier_model );
        level.dw_middle = scripts\zm\bfr::dw_spawns_middle();  // (inside the garage: the sandbags' "in")
    }

    scripts\zm\bfr::fr_precache_wall_weapon( "rottweil72_zm" );
    scripts\zm\bfr::fr_precache_wall_weapon( level.cs_nade_weapon );

    flag_init( "gr_garage_ready" );
    flag_init( "gr_car_placed" );
    flag_init( "gr_car_door_measured" );
    level thread gr_garage_area();          // then the moved objects
    level thread gr_frame_doors();          // the doorways' doors (the back one in every zone)
    level thread gr_box();                  // the Mystery Box: off, or (Magic on) at its spot here for good
    level thread gr_spawn_filter();         // zombies from the garage's windows and the ground by the Olympia
    level thread scripts\zm\bfr::dn_power();                // Power on: the Double Tap machine is on from the start
    level thread scripts\zm\bfr::cs_spawn_olympia();
    level thread scripts\zm\bfr::dn_spawn_grenades();
    level thread scripts\zm\bfr::pc_sliquifier_parts();     // no buildable parts (like the shield's) in or around the garage
    level thread gr_no_nav_radio();         // and not the nav table's radio either
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_copies();
    level thread gr_place_doorway_dumpster(); // the copied car, up against the doorway
    level thread gr_flush_doorways();       // the front's openings filled flush with the wall
    level thread gr_cut_garage_door_crawls(); // M14 Side: no crawling under the shut garage door
    level thread gr_window_barricade();     // the boards in the M14 room's east window, and their rebuilding
    level thread gr_baked_sandbags();       // the front door's sandbags, up as the map loads
    level thread gr_lobby_doorway_window(); // Alley: the lobby doorway's sandbags and window
    flag_set( "fr_challenge_ready" );
}

gr_on_spawn()
{
    if ( isdefined( level.fr_spawn_origin ) )
    {
        self thread scripts\zm\bfr::pc_teleport();
        return;
    }

    // No spawns set yet (setup mode): straight into the garage.
    self thread gr_place_inside();
}

// A zombie crawling in under the metal garage door is low to the floor, but still blocks players as
// if it were standing. While one is crawling under and a player near it is in the air, it stops
// blocking players, so you can jump over it. It blocks again once no player is right on top of it.
gr_crawl_hop_watch()
{
    level endon( "end_game" );

    if ( level.gr_crawl_spots.size == 0 )
        return;

    for ( ;; )
    {
        wait 0.05;
        zombies = get_round_enemy_array();
        players = get_players();

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isalive( z ) )
                continue;

            crawling = is_true( z.is_traversing ) && gr_near_crawl_spot( z.origin );
            near = 999999;
            jumping = 0;

            for ( p = 0; p < players.size; p++ )
            {
                if ( players[p].sessionstate != "playing" )
                    continue;

                d = distance2d( players[p].origin, z.origin );

                if ( d < near )
                    near = d;

                if ( d < 72 && !players[p] isonground() )
                    jumping = 1;
            }

            if ( crawling && jumping && !is_true( z.gr_hop_off ) )
            {
                z setplayercollision( 0 );
                z.gr_hop_off = 1;
            }
            else if ( is_true( z.gr_hop_off ) && !( crawling && jumping ) && near > 40 )
            {
                z setplayercollision( 1 );
                z.gr_hop_off = 0;
            }
        }
    }
}

gr_near_crawl_spot( pos )
{
    for ( i = 0; i < level.gr_crawl_spots.size; i++ )
    {
        if ( distance2d( pos, level.gr_crawl_spots[i] ) < 160 )
            return 1;
    }

    return 0;
}

gr_garage_area()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;

    // The front door: its door at level.gr_front_door, and the rest of its pieces. Their shut spots are
    // kept, to go back after the doors open.
    front = [];
    doors = getentarray( "zombie_door", "targetname" );

    for ( i = 0; i < doors.size; i++ )
    {
        trig = doors[i];

        if ( !isdefined( trig.script_flag ) || !issubstr( trig.script_flag, "OnGasDoorGar" ) || !isdefined( trig.doors ) )
            continue;

        for ( d = 0; d < trig.doors.size; d++ )
        {
            part = trig.doors[d];

            if ( !isdefined( part ) || isinarray( front, part ) )
                continue;

            if ( isdefined( level.gr_front_door ) && !is_true( level.gr_front_door_open ) && distance( part.origin, level.gr_front_door ) < 8 )
                front[front.size] = part;
        }

        // The rest of that door's pieces (right next to it) go back with it.
        for ( d = 0; d < trig.doors.size; d++ )
        {
            part = trig.doors[d];

            if ( !isdefined( part ) || isinarray( front, part ) )
                continue;

            for ( f = 0; f < front.size; f++ )
            {
                if ( distance( gr_ent_middle( part ), gr_ent_middle( front[f] ) ) < 80 )
                {
                    front[front.size] = part;
                    break;
                }
            }
        }
    }

    door_parts = [];

    for ( f = 0; f < front.size; f++ )
    {
        door_parts[f] = front[f];
        front[f] gr_drop_moves_of();  // it goes back exactly: a rough move of it isn't needed
    }

    // The metal garage door: the pieces that roll up when it opens. They go back down after, a little
    // off the floor (level.gr_garage_door_gap), and zombies crawl in under it (the game's own way in).
    for ( i = 0; i < doors.size; i++ )
    {
        trig = doors[i];

        if ( !isdefined( trig.script_flag ) || !issubstr( trig.script_flag, "OnGasDoorGar" ) || !isdefined( trig.doors ) )
            continue;

        for ( d = 0; d < trig.doors.size; d++ )
        {
            part = trig.doors[d];

            if ( !isdefined( part ) || isinarray( front, part ) )
                continue;

            if ( isdefined( part.script_string ) && part.script_string == "move" && isdefined( part.script_vector ) && part.script_vector[2] > 32 )
            {
                front[front.size] = part;
                part.gr_raise = level.gr_garage_door_gap;  // raised a little off the floor, as normal
            }
        }
    }

    // Zone A: the bathroom's door to the outside goes back shut too (with a zombie wall across it).
    bath_min = undefined;
    bath_max = undefined;

    if ( is_true( level.gr_bath_outside_shut ) )
    {
        bath = gr_find_bath_outside_door( doors, front );
        level.gr_bath_door_text = "Bathroom's outside door: not found";

        if ( isdefined( bath ) )
        {
            for ( f = 0; f < bath.size; f++ )
            {
                bath[f] gr_drop_moves_of();
                front[front.size] = bath[f];
                amin = bath[f] getabsmins();
                amax = bath[f] getabsmaxs();

                if ( amax[0] - amin[0] > 200 || amax[1] - amin[1] > 200 )
                    continue;

                if ( !isdefined( bath_min ) )
                {
                    bath_min = amin;
                    bath_max = amax;
                    continue;
                }

                bath_min = gr_vec_min( bath_min, amin );
                bath_max = gr_vec_max( bath_max, amax );
            }

            if ( isdefined( bath_min ) )
                level.gr_bath_door_text = "Bathroom's outside door: kept shut at " + scripts\zm\bfr::fr_vec_text( ( bath_min + bath_max ) * 0.5 );
        }

        if ( level.fr_setup_mode )
            scripts\zm\bfr::cs_setup_hud_update_all();
    }

    shut = [];

    for ( f = 0; f < front.size; f++ )
        shut[f] = array( front[f].origin, front[f].angles );

    // Where the front door stands shut (for its zombie wall).
    door_min = undefined;
    door_max = undefined;

    for ( f = 0; f < door_parts.size; f++ )
    {
        amin = door_parts[f] getabsmins();
        amax = door_parts[f] getabsmaxs();

        if ( amax[0] - amin[0] > 200 || amax[1] - amin[1] > 200 )
            continue;

        if ( !isdefined( door_min ) )
        {
            door_min = amin;
            door_max = amax;
            continue;
        }

        door_min = gr_vec_min( door_min, amin );
        door_max = gr_vec_max( door_max, amax );
    }

    // Zone B: where the front door stands shut, though it's left open (for its sandbags:
    // gr_front_door_barrier).
    open_min = undefined;
    open_max = undefined;

    if ( is_true( level.gr_front_door_barrier ) && isdefined( level.gr_front_door ) )
    {
        for ( i = 0; i < doors.size; i++ )
        {
            trig = doors[i];

            if ( !isdefined( trig.script_flag ) || !issubstr( trig.script_flag, "OnGasDoorGar" ) || !isdefined( trig.doors ) )
                continue;

            for ( d = 0; d < trig.doors.size; d++ )
            {
                part = trig.doors[d];

                if ( !isdefined( part ) || distance( part.origin, level.gr_front_door ) >= 8 )
                    continue;

                amin = part getabsmins();
                amax = part getabsmaxs();

                if ( amax[0] - amin[0] > 200 || amax[1] - amin[1] > 200 )
                    continue;

                if ( !isdefined( open_min ) )
                {
                    open_min = amin;
                    open_max = amax;
                    continue;
                }

                open_min = gr_vec_min( open_min, amin );
                open_max = gr_vec_max( open_max, amax );
            }
        }
    }

    // Olympia Side: the front door's own door (and its collision) taken out of the open doorway, so
    // just the sandbags stand there. Taken off the buy first, so it never swings open (its collision
    // in the open spot stayed behind when it was deleted after opening).
    if ( is_true( level.gr_front_door_open ) && isdefined( level.gr_front_door ) )
        gr_remove_front_door( doors );

    // Every garage door open (the doors from both sides and any junk), as if bought. The pieces that
    // stay shut (the front door, the metal garage door, the bathroom's outside door) are left out of the
    // opening, so they never swing open and snap back: they stay where they are (the garage door
    // straight to its gap off the floor).
    for ( f = 0; f < front.size; f++ )
    {
        if ( isdefined( front[f].gr_raise ) )
            front[f].origin = shut[f][0] + ( 0, 0, front[f].gr_raise );
    }

    for ( i = 0; i < doors.size; i++ )
    {
        trig = doors[i];

        if ( isdefined( trig.script_flag ) && issubstr( trig.script_flag, "OnGasDoorGar" ) && !is_true( trig._door_open ) )
        {
            if ( isdefined( trig.doors ) )
            {
                kept = [];

                for ( d = 0; d < trig.doors.size; d++ )
                {
                    if ( !isinarray( front, trig.doors[d] ) )
                        kept[kept.size] = trig.doors[d];
                }

                trig.doors = kept;
            }

            trig thread maps\mp\zombies\_zm_blockers::door_opened( 0 );
        }
    }

    debris = getentarray( "zombie_debris", "targetname" );

    for ( i = 0; i < debris.size; i++ )
    {
        if ( isdefined( debris[i] ) && isdefined( debris[i].script_flag ) && issubstr( debris[i].script_flag, "OnGasDoorGar" ) )
            debris[i] scripts\zm\bfr::dn_clear_debris();
    }

    flag_set( "OnGasDoorGar" );

    if ( isdefined( level.zones["zone_gar"] ) )
        maps\mp\zombies\_zm_zonemgr::enable_zone( "zone_gar" );

    // Once the doors have finished opening: the front door back in its doorway and the metal garage
    // door back down, exactly where they stood shut. Their solid pieces block the way again, and
    // zombies know it (they go round instead of getting stuck on them).
    wait 3;

    for ( f = 0; f < front.size; f++ )
    {
        part = front[f];
        part.origin = shut[f][0];
        part.angles = shut[f][1];

        if ( isdefined( part.gr_raise ) )
            part.origin = part.origin + ( 0, 0, part.gr_raise );

        if ( part.classname == "script_brushmodel" )
        {
            part solid();
            part disconnectpaths();
        }
    }

    // Zombies crawling in under the metal garage door can be jumped over (gr_crawl_hop_watch).
    level.gr_crawl_spots = [];

    for ( f = 0; f < front.size; f++ )
    {
        if ( isdefined( front[f].gr_raise ) )
            level.gr_crawl_spots[level.gr_crawl_spots.size] = ( front[f] getabsmins() + front[f] getabsmaxs() ) * 0.5;
    }

    level thread gr_crawl_hop_watch();

    // Zombies can't come through the front door: a zombie wall right across its doorway (only there:
    // they crawl in under the metal garage door instead).
    if ( !is_true( level.gr_front_door_open ) )
        gr_front_door_zombie_wall( door_min, door_max );

    // Zone B: sandbags in the open front door instead, which zombies vault. On the doorway set by hand
    // in setup mode (level.gr_barrier_wall: a wall across it), else on the door's own box (which comes
    // out off to the side and too high: the door's measured size isn't right).
    if ( is_true( level.gr_front_door_barrier ) && !isdefined( level.gr_sandbags_baked ) )
    {
        if ( isdefined( level.gr_barrier_line ) )
            scripts\zm\bfr::fr_line_barrier( level.gr_barrier_line, 64 );  // (a little out from the doorway)
        else
            scripts\zm\bfr::gr_front_door_barrier( open_min, open_max, 48 );
    }

    // The same across the bathroom's outside door, when it's kept shut.
    if ( isdefined( bath_min ) && ( bath_max[0] - bath_min[0] > 16 || bath_max[1] - bath_min[1] > 16 ) )
        gr_front_door_zombie_wall( bath_min, bath_max );


    // Then the moved objects.
    scripts\zm\bfr::pc_apply_moves();
    flag_set( "gr_garage_ready" );
}

gr_baked_sandbags()
{
    if ( !is_true( level.gr_front_door_barrier ) || !isdefined( level.gr_sandbags_baked ) )
        return;

    wait 0.05;
    s = level.gr_sandbags_baked;
    level.gr_barrier_text = "Front door sandbags: baked in, " + int( s[1] ) + " wide at " + scripts\zm\bfr::fr_vec_text( s[0] );
    scripts\zm\bfr::gr_sandbags_at( s[0], s[1], s[2] );
}

gr_lobby_doorway_window()
{
    if ( !isdefined( level.gr_lobby_doorway ) || level.fr_setup_mode )
        return;

    // (After the front door's window and sandbags: this one is added to theirs.)
    for ( i = 0; i < 200 && ( !isdefined( level.gr_sandbag_spot ) || !isdefined( level.gr_front_real ) && !isdefined( level.gr_front_bar ) ); i++ )
        wait 0.05;

    a = level.gr_lobby_doorway[0];
    b = level.gr_lobby_doorway[1];
    mid = ( a + b ) * 0.5;
    width = distance2d( a, b );
    dir = vectornormalize( ( b[0] - a[0], b[1] - a[1], 0 ) );
    out = ( 0 - dir[1], dir[0], 0 );  // toward the bay: away from the Olympia's side

    if ( vectordot( level.cs_olympia_origin - mid, out ) > 0 )
        out = out * -1;

    // The wall's lobby face and bay face, from the doorway's line: traced through the wall beside the
    // doorway, each side of it in turn, from both directions.
    face_in = undefined;
    face_out = undefined;

    for ( s = -1; s <= 1 && !isdefined( face_in ); s += 2 )
    {
        p = mid + dir * ( s * ( width / 2 + 14 ) ) + ( 0, 0, 40 );
        t1 = bullettrace( p - out * 120, p + out * 120, 0, undefined );
        t2 = bullettrace( p + out * 120, p - out * 120, 0, undefined );

        if ( t1["fraction"] < 1 && t2["fraction"] < 1 )
        {
            d1 = vectordot( t1["position"] - mid, out );
            d2 = vectordot( t2["position"] - mid, out );

            if ( d2 - d1 > 2 && d2 - d1 < 40 && abs( d1 ) < 40 && abs( d2 ) < 40 )
            {
                face_in = d1;
                face_out = d2;
            }
        }
    }

    measured = isdefined( face_in );

    if ( !measured )
    {
        face_in = -4;
        face_out = 4;
    }

    thick = face_out - face_in;
    inside = mid + out * face_in;
    down = bullettrace( inside - out * 24 + ( 0, 0, 40 ), inside - out * 24 - ( 0, 0, 80 ), 0, undefined );

    if ( down["fraction"] < 1 && abs( down["position"][2] - mid[2] ) < 12 )
        inside = ( inside[0], inside[1], down["position"][2] );

    facing = vectortoangles( out );
    yaw = facing[1];

    // The window: one of the map's own, moved here; gr_make_barricade's boards if it has none to spare.
    bar = scripts\zm\bfr::gr_real_window( inside, yaw, inside[2] + 67, thick );

    if ( isdefined( bar ) )
        bar.gr_real_walk = 1;
    else
        bar = scripts\zm\bfr::gr_make_barricade( inside, yaw, width * 0.5, inside[2] + 67, inside[2], thick );

    bar.inside = inside;
    bar.out = out;
    bar.yaw = yaw;
    bar.thick = thick;
    level.gr_lobby_bar = bar;

    front = level.gr_front_real;

    if ( !isdefined( front ) )
        front = level.gr_front_bar;

    level.gr_bars = array( bar );

    if ( isdefined( front ) )
        level.gr_bars = array( front, bar );

    // Its sandbags, in the middle of the wall, and their vault (the front door's watch does both).
    centre = inside + out * ( thick * 0.5 );
    along = vectortoangles( dir );
    bags = spawn( "script_model", centre );
    bags.angles = ( 0, along[1] - 90, 0 );
    bags setmodel( level.gr_barrier_model );
    bags notsolid();
    level.dw_open_walls[level.dw_open_walls.size] = array( centre - dir * ( width / 2 ), centre + dir * ( width / 2 ) );
    level thread scripts\zm\bfr::dn_four_panel( bar );
}

// Alley: each new zombie from the spawn by the metal garage door (gr_pick_spawn_spots: gr_bay) goes
// in under that door with the game's own crawl, then hunts: its way to anyone on the alley side is
// the lobby doorway, where it tears the window's boards and vaults in.
gr_bay_crawlers()
{
    level endon( "end_game" );

    if ( !isdefined( level.gr_bay_spawn ) )
        return;

    flag_wait( "gr_garage_ready" );
    crawls = gr_garage_door_crawls();

    if ( crawls.size == 0 )
        return;

    for ( ;; )
    {
        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || isdefined( z.gr_bay_seen ) || !isdefined( z.spawn_point ) )
                continue;

            z.gr_bay_seen = 1;

            if ( is_true( z.spawn_point.gr_bay ) && scripts\zm\bfr::fr_is_normal_zombie( z ) )
            {
                z thread gr_crawl_under( crawls[randomint( crawls.size )], z.spawn_point );
            }
        }

        wait 0.1;
    }
}

// The garage's own door from the bathroom to the outside: of the garage's door pieces (not the front
// door's or the metal garage door's, taken, and nothing in the bathroom's doorway from the garage),
// the door (pieces right next to each other) nearest that doorway, within 300 units, that has the
// garage's area (or an outside area) on one side only.
gr_find_bath_outside_door( doors, taken )
{
    if ( !isdefined( level.gr_bath_inner ) || !isdefined( level.zones["zone_gar"] ) )
        return undefined;

    pieces = [];

    for ( i = 0; i < doors.size; i++ )
    {
        trig = doors[i];

        if ( !isdefined( trig.script_flag ) || !issubstr( trig.script_flag, "OnGasDoorGar" ) || !isdefined( trig.doors ) )
            continue;

        for ( d = 0; d < trig.doors.size; d++ )
        {
            part = trig.doors[d];

            if ( !isdefined( part ) || isinarray( taken, part ) || isinarray( pieces, part ) )
                continue;

            if ( isdefined( part.script_string ) && part.script_string == "move" && isdefined( part.script_vector ) && part.script_vector[2] > 32 )
                continue;

            // The bathroom's own door from the garage stays open.
            m = gr_ent_middle( part );
            p = pointonsegmentnearesttopoint( level.gr_bath_inner[0], level.gr_bath_inner[1], m );

            if ( distance2d( m, p ) < 40 )
                continue;

            pieces[pieces.size] = part;
        }
    }

    // Pieces right next to each other make one door.
    groups = [];
    used = [];

    for ( i = 0; i < pieces.size; i++ )
    {
        if ( isinarray( used, pieces[i] ) )
            continue;

        g = array( pieces[i] );
        used[used.size] = pieces[i];

        for ( k = 0; k < g.size; k++ )
        {
            for ( j = 0; j < pieces.size; j++ )
            {
                if ( !isinarray( used, pieces[j] ) && distance( gr_ent_middle( pieces[j] ), gr_ent_middle( g[k] ) ) < 60 )
                {
                    g[g.size] = pieces[j];
                    used[used.size] = pieces[j];
                }
            }
        }

        groups[groups.size] = g;
    }

    target = ( level.gr_bath_inner[0] + level.gr_bath_inner[1] ) * 0.5;
    best = undefined;
    best_d = 300;
    probe = spawn( "script_origin", ( 0, 0, 0 ) );

    for ( i = 0; i < groups.size; i++ )
    {
        g = groups[i];
        amin = undefined;
        amax = undefined;

        for ( k = 0; k < g.size; k++ )
        {
            pmin = g[k] getabsmins();
            pmax = g[k] getabsmaxs();

            if ( pmax[0] - pmin[0] > 200 || pmax[1] - pmin[1] > 200 )
                continue;

            if ( !isdefined( amin ) )
            {
                amin = pmin;
                amax = pmax;
                continue;
            }

            amin = gr_vec_min( amin, pmin );
            amax = gr_vec_max( amax, pmax );
        }

        if ( !isdefined( amin ) )
            continue;

        mid = ( amin + amax ) * 0.5;
        d = distance2d( mid, target );

        // Not the bathroom's doorway from the garage itself.
        if ( d >= best_d || d < 40 )
            continue;

        // To the outside: the garage's area, or an area outside it, on one side of it only.
        n = ( 1, 0, 0 );

        if ( amax[1] - amin[1] < amax[0] - amin[0] )
            n = ( 0, 1, 0 );

        z = amin[2] + 40;
        fa = gr_side_areas( probe, ( mid[0], mid[1], z ) + n * 40 );
        fb = gr_side_areas( probe, ( mid[0], mid[1], z ) - n * 40 );

        if ( fa[0] == fb[0] && fa[1] == fb[1] )
            continue;

        best = g;
        best_d = d;
    }

    probe delete();
    return best;
}

// Whether a spot is in the garage's area, and whether it's in any other area (outside it).
gr_side_areas( probe, pos )
{
    probe.origin = pos;
    in_gar = probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_gar", 1 );
    in_other = 0;
    keys = getarraykeys( level.zones );

    for ( k = 0; k < keys.size && !in_other; k++ )
    {
        if ( keys[k] != "zone_gar" && probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( keys[k], 1 ) )
            in_other = 1;
    }

    return array( in_gar, in_other );
}

// The front door's own door model (as the map loads, while it's shut): the model at the front door's
// spot, or the nearest door model within 80 units of it.
gr_front_door_model()
{
    if ( !isdefined( level.gr_front_door ) )
        return undefined;

    ents = getentarray( "script_model", "classname" );
    best = undefined;
    best_d = 80;

    for ( i = 0; i < ents.size; i++ )
    {
        e = ents[i];

        if ( !isdefined( e ) || !isdefined( e.model ) || e.model == "" )
            continue;

        name = tolower( e.model );

        if ( issubstr( name, "collision" ) )
            continue;

        d = distance( e.origin, level.gr_front_door );

        if ( d >= 8 && !issubstr( name, "door" ) )
            continue;

        if ( d < best_d )
        {
            best = e.model;
            best_d = d;
        }
    }

    return best;
}

// The nav table's radio (the transceiver part of TranZit's nav table, which lies out by the garage):
// taken away as soon as it's placed, and again if it ever comes back.
gr_no_nav_radio()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    for ( ;; )
    {
        wait 1;
        pieces = scripts\zm\bfr::pc_all_pieces();

        if ( isdefined( level.sq_buildable ) && isdefined( level.sq_buildable.buildablezone ) && isdefined( level.sq_buildable.buildablezone.pieces ) )
        {
            for ( i = 0; i < level.sq_buildable.buildablezone.pieces.size; i++ )
                pieces = scripts\zm\bfr::pc_add_piece( pieces, level.sq_buildable.buildablezone.pieces[i] );
        }

        for ( i = 0; i < pieces.size; i++ )
        {
            piece = pieces[i];

            if ( isdefined( piece.model ) && isdefined( piece.modelname ) && issubstr( tolower( piece.modelname ), "sq_transceiver" ) )
                piece maps\mp\zombies\_zm_buildables::piece_unspawn();
        }
    }
}

// The middle of an entity (a brush piece's origin can be far from where it is).
// The front door's pieces, still shut: taken off the garage's buy (so they never swing open) and
// deleted, with zombies' paths through the doorway joined up again. The door at level.gr_front_door
// (its hinge) and the rest of its pieces right by it; not the metal garage door or the bathroom's
// door, which open with the same buy but stand well away.
gr_remove_front_door( doors )
{
    parts = [];

    for ( i = 0; i < doors.size; i++ )
    {
        trig = doors[i];

        if ( !isdefined( trig.script_flag ) || !issubstr( trig.script_flag, "OnGasDoorGar" ) || !isdefined( trig.doors ) )
            continue;

        kept = [];

        for ( d = 0; d < trig.doors.size; d++ )
        {
            part = trig.doors[d];

            if ( !isdefined( part ) )
                continue;

            if ( distance2d( part.origin, level.gr_front_door ) < 8 || distance2d( gr_ent_middle( part ), level.gr_front_door ) < 80 )
            {
                if ( !isinarray( parts, part ) )
                    parts[parts.size] = part;

                continue;
            }

            kept[kept.size] = part;
        }

        trig.doors = kept;
    }

    for ( p = 0; p < parts.size; p++ )
    {
        parts[p] notsolid();
        parts[p] connectpaths();
        parts[p] delete();
    }
}

gr_ent_middle( ent )
{
    amin = ent getabsmins();
    amax = ent getabsmaxs();

    if ( amax[0] - amin[0] > 0.5 && amax[0] - amin[0] < 4000 )
        return ( amin + amax ) * 0.5;

    return ent.origin;
}

// A move of this door piece set in setup mode (picked up where it stood shut, or where it slid to when
// open): dropped, also from this session's saved spots.
gr_drop_moves_of()
{
    spots = array( self.origin );

    if ( isdefined( self.script_vector ) )
        spots[spots.size] = self.origin + self.script_vector;

    kept = [];

    for ( m = 0; m < level.pc_moves.size; m++ )
    {
        hit = 0;

        for ( k = 0; k < spots.size; k++ )
        {
            if ( distance( level.pc_moves[m][0], spots[k] ) < 8 )
                hit = 1;
        }

        if ( !hit )
            kept[kept.size] = level.pc_moves[m];
    }

    if ( kept.size != level.pc_moves.size )
    {
        level.pc_moves = kept;
        scripts\zm\bfr::gr_write_moves_dvar();
    }
}

// Copies taken out by number: their models go, and the list (and this session's saved copies) close up.
gr_drop_copies( drop )
{
    ents = getentarray( "script_model", "classname" );
    remap = [];
    kept = [];

    for ( i = 0; i < level.pc_copies.size; i++ )
    {
        if ( isinarray( drop, i ) )
            continue;

        remap[i] = kept.size;
        kept[kept.size] = level.pc_copies[i];
    }

    for ( e = 0; e < ents.size; e++ )
    {
        if ( !isdefined( ents[e] ) || !isdefined( ents[e].pc_copy_index ) )
            continue;

        if ( isinarray( drop, ents[e].pc_copy_index ) )
            ents[e] delete();
        else if ( isdefined( remap[ents[e].pc_copy_index] ) )
            ents[e].pc_copy_index = remap[ents[e].pc_copy_index];
    }

    level.pc_copies = kept;
    scripts\zm\bfr::pc_write_copies_dvar();
}

gr_spawn_filter()
{
    flag_wait( "zones_initialized" );
    flag_wait( "fr_challenge_ready" );

    if ( !isdefined( level.create_spawner_list_func ) || !isdefined( level.zones["zone_gar"] ) )
        return;

    // Zone B: the side zombies stay on (the Olympia's).
    if ( isdefined( level.gr_side_line ) && isdefined( level.cs_olympia_origin ) )
        level.gr_keep_side = gr_line_side( level.cs_olympia_origin );

    points = [];
    keys = getarraykeys( level.pc_spawn_origins );

    for ( i = 0; i < keys.size; i++ )
        points[points.size] = level.pc_spawn_origins[keys[i]];

    if ( isdefined( level.fr_wall_origin ) )
        points[points.size] = scripts\zm\bfr::gr_buy_point( level.fr_wall_origin, level.fr_wall_yaw );

    if ( isdefined( level.cs_nade_origin ) )
        points[points.size] = scripts\zm\bfr::gr_buy_point( level.cs_nade_origin, level.cs_nade_yaw );

    if ( isdefined( level.cs_olympia_origin ) )
        points[points.size] = scripts\zm\bfr::gr_buy_point( level.cs_olympia_origin, level.cs_olympia_yaw );

    level.pc_flee_spots = [];

    for ( i = 0; i < points.size; i++ )
    {
        if ( gr_wrong_side( points[i] ) )
            continue;

        spot = spawnstruct();
        spot.origin = points[i];
        spot.angles = ( 0, 0, 0 );
        level.pc_flee_spots[level.pc_flee_spots.size] = spot;
    }

    // The spots zombies come from: worked out once, here (spread over a few frames).
    level.gr_spawn_spots = gr_pick_spawn_spots();

    if ( ( is_true( level.gr_garage_door_share ) || is_true( level.gr_garage_door_all ) ) && !level.fr_setup_mode )
        level thread gr_garage_door_crawlers();

    if ( !level.fr_setup_mode )
    {
        level thread gr_car_crawlers();
        level thread gr_window_climbers();  // (the shed's zombies, in through the M14 room's east window)
        level thread gr_roof_climbers();    // (Alley: over the Diner's roof)
        level thread gr_bay_crawlers();     // (Alley: under the garage door, for the lobby doorway's window)
    }

    level.gr_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::gr_create_spawner_list;

    if ( !level.fr_setup_mode )
        level thread gr_side_bias_watch();  // (solo: more from the ways in on the player's side)

    if ( level.fr_setup_mode )
        scripts\zm\bfr::cs_setup_hud_update_all();
}

// The spawn list by way in, not by spawn: the game picks a spawn at random from the list, so a way in
// with more spawns (the outside ones all going to the front door's sandbags; the shed's, listed twice
// by the map) got more zombies. Each way in gets the same number of places in the list, filled from
// its own spawns in turn. (The outside spawns count as two ways in where the car crawl is on: their
// zombies split between the car and the sandbags.)
gr_balance_spawns( spots )
{
    groups = [];
    keys = [];

    for ( i = 0; i < spots.size; i++ )
    {
        key = gr_spawn_entrance( spots[i] );

        if ( !isdefined( groups[key] ) )
        {
            groups[key] = [];
            keys[keys.size] = key;
        }

        groups[key][groups[key].size] = spots[i];
    }

    most = 0;

    for ( k = 0; k < keys.size; k++ )
    {
        if ( groups[keys[k]].size > most )
            most = groups[keys[k]].size;
    }

    here = gr_solo_side();
    bias = 1;

    if ( isdefined( here ) && isdefined( level.gr_side_bias ) )
        bias = level.gr_side_bias;

    // Each way in's places, the side it's on, and how many places each side's ways in have between them.
    places = [];
    sides = [];
    here_places = 0;
    other_places = 0;

    for ( k = 0; k < keys.size; k++ )
    {
        places[k] = most * 2;

        if ( keys[k] == "outside" && !is_true( level.gr_no_car_crawl ) && isdefined( level.gr_double_door_wall ) )
            places[k] = places[k] * 2;

        sides[k] = gr_entrance_side( keys[k], groups[keys[k]][0] );

        if ( isdefined( here ) && sides[k] == here )
            here_places += places[k];
        else
            other_places += places[k];
    }

    // Solo, with level.gr_side_share (M14 Side: the bay and the lobby): the ways in on the player's
    // side get that share of the zombies between them, the other side's the rest, however many ways in
    // each side has (out of about 100 places). Otherwise the ways in on the player's side (the M14 side
    // or the alley side) get level.gr_side_bias times the others' places (counted in halves, so 1.5
    // works out).
    share = undefined;

    if ( isdefined( here ) && isdefined( level.gr_side_share ) && here_places > 0 && other_places > 0 )
        share = level.gr_side_share;

    list = [];

    for ( k = 0; k < keys.size; k++ )
    {
        g = groups[keys[k]];
        n = places[k];

        if ( isdefined( share ) )
        {
            if ( sides[k] == here )
                n = 100 * share * places[k] / here_places;
            else
                n = 100 * ( 1 - share ) * places[k] / other_places;

            n = int( max( n, g.size ) + 0.5 );  // (each of its spawns still in)
        }
        else if ( bias != 1 && sides[k] == here )
            n = int( n * bias + 0.5 );

        for ( i = 0; i < n; i++ )
            list[list.size] = g[i % g.size];
    }

    level.gr_spawn_ways = keys.size;  // (how many ways in, for setup mode)
    level.gr_spawn_side = here;
    return list;
}

// Which side a way in is on (1 the M14 side, -1 the alley side; by the line through the two
// doorways between them): the shed's window the M14 side, the outside spawns (the front door's
// sandbags, the car) the alley side, each of the garage's own windows the side its window opens on.
gr_entrance_side( key, spot )
{
    if ( !isdefined( level.gr_car_side_line ) )
        return 0;

    m14 = 0 - gr_side_of( level.gr_car_side_line, level.cs_olympia_origin );

    if ( key == "shed" || key == "bay" )
        return m14;

    if ( key == "outside" || key == "roof" )
        return 0 - m14;

    if ( gr_side_of( level.gr_car_side_line, gr_spot_entry( spot ) ) == m14 )
        return m14;

    return 0 - m14;
}

// The side the only player is on (as gr_entrance_side counts them), or undefined: not solo, or no
// sides here.
gr_solo_side()
{
    if ( !isdefined( level.gr_car_side_line ) || !isdefined( level.cs_olympia_origin ) )
        return undefined;

    players = get_players();

    if ( players.size != 1 )
        return undefined;

    m14 = 0 - gr_side_of( level.gr_car_side_line, level.cs_olympia_origin );

    if ( gr_side_of( level.gr_car_side_line, players[0].origin ) == m14 )
        return m14;

    return 0 - m14;
}

// Solo: when the player crosses to the other side, the spawn list is rebuilt for it (the game only
// rebuilds it when its zones change).
gr_side_bias_watch()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    for ( ;; )
    {
        wait 1;

        if ( !isdefined( level.gr_kept_spawns ) || level.gr_kept_spawns.size == 0 )
            continue;

        here = gr_solo_side();
        was = level.gr_spawn_side;

        if ( isdefined( here ) != isdefined( was ) || isdefined( here ) && here != was )
            level.zombie_spawn_locations = gr_balance_spawns( level.gr_kept_spawns );
    }
}

// Which way in a spawn's zombies come: the shed's window, one of the garage's own windows (by its
// barricade), or outside (the front door's sandbags, and the car).
gr_spawn_entrance( spot )
{
    if ( gr_near_any( spot.origin, level.gr_add_spawns, 32 ) )
        return "shed";

    if ( is_true( spot.gr_roof ) )
        return "roof";

    if ( is_true( spot.gr_bay ) )
        return "bay";

    own = level.zones["zone_gar"].spawn_locations;

    if ( isdefined( own ) && isinarray( own, spot ) )
    {
        if ( isdefined( spot.script_string ) )
            return "window " + spot.script_string;

        return "window " + int( spot.origin[0] ) + " " + int( spot.origin[1] );
    }

    return "outside";
}

gr_create_spawner_list( zkeys )
{
    [[ level.gr_game_spawner_list ]]( zkeys );

    if ( !isdefined( level.gr_spawn_spots ) )
        return;

    kept = [];

    for ( i = 0; i < level.gr_spawn_spots.size; i++ )
    {
        // (A spot set in level.gr_add_spawns is used even when the game hasn't switched its area on.)
        if ( isdefined( level.gr_spawn_spots[i] ) && ( is_true( level.gr_spawn_spots[i].is_enabled ) || is_true( level.gr_spawn_spots[i].gr_roof ) || is_true( level.gr_spawn_spots[i].gr_bay ) || gr_near_any( level.gr_spawn_spots[i].origin, level.gr_add_spawns, 32 ) ) )
            kept[kept.size] = level.gr_spawn_spots[i];
    }

    if ( kept.size > 0 )
    {
        level.gr_kept_spawns = kept;  // (rebuilt from when a solo player changes sides: gr_side_bias_watch)
        level.zombie_spawn_locations = gr_balance_spawns( kept );
    }

    // Where zombies run off to while you're down: the game picks from these.
    if ( isdefined( level.pc_flee_spots ) )
        level.enemy_dog_locations = level.pc_flee_spots;
}

// The spots zombies may come from (worked out once): the garage's window barriers (not its ground or
// ceiling spawns, and not zombies that walk straight in), and outside, the ground spawns by the
// Olympia that aren't inside the garage's own area.
gr_pick_spawn_spots()
{
    list = [];
    own = level.zones["zone_gar"].spawn_locations;
    level.gr_left_out = [];  // (shown in setup mode)

    // Zone A: the bathroom's window is behind the walled-off bathroom doorway.
    bath_window = undefined;

    if ( isdefined( level.gr_bath_doorway ) && isdefined( own ) )
        bath_window = gr_bath_window_spot( own );

    if ( isdefined( own ) )
    {
        for ( i = 0; i < own.size; i++ )
        {
            spot = own[i];

            if ( !gr_is_window_spot( spot ) )
                continue;

            if ( isdefined( bath_window ) && spot == bath_window || gr_near_any( spot.origin, level.gr_skip_spawns, 32 ) || gr_wrong_side( gr_spot_entry( spot ) ) )
            {
                level.gr_left_out[level.gr_left_out.size] = spot.origin;
                continue;
            }

            list[list.size] = spot;
        }

        // (No window spots at all: the garage's own, whatever they are.)
        if ( list.size == 0 )
            list = own;
    }

    if ( !isdefined( level.cs_olympia_origin ) )
        return list;

    wait 0.05;
    risers = [];
    nearest = undefined;
    probe = spawn( "script_origin", ( 0, 0, 0 ) );
    keys = getarraykeys( level.zones );

    for ( k = 0; k < keys.size; k++ )
    {
        if ( keys[k] == "zone_gar" || keys[k] == "zone_din" || keys[k] == "zone_diner_roof" )
            continue;

        spots = level.zones[keys[k]].spawn_locations;

        if ( !isdefined( spots ) )
            continue;

        for ( i = 0; i < spots.size; i++ )
        {
            spot = spots[i];

            // Ground spawns, and the spawns set in level.gr_add_spawns whatever they are (behind the
            // shed: zombies walk out from it).
            added = gr_near_any( spot.origin, level.gr_add_spawns, 32 );

            if ( isinarray( list, spot ) || isinarray( risers, spot ) || !added && ( !isdefined( spot.script_noteworthy ) || !issubstr( spot.script_noteworthy, "riser_location" ) ) )
                continue;

            if ( distance2d( spot.origin, level.cs_olympia_origin ) > 600 && !gr_near_any( spot.origin, level.gr_add_spawns, 32 ) )
                continue;

            // Not one inside the garage's area (by the Olympia, where you play).
            probe.origin = spot.origin + ( 0, 0, 16 );

            if ( probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_gar", 1 ) )
                continue;

            // Not one set to be left out (level.gr_skip_spawns), or (Zone B) on the M14 side.
            if ( gr_near_any( spot.origin, level.gr_skip_spawns, 32 ) || gr_wrong_side( spot.origin ) )
            {
                level.gr_left_out[level.gr_left_out.size] = spot.origin;
                continue;
            }

            risers[risers.size] = spot;
        }
    }

    probe delete();

    // The ground spawn right by the Olympia (the nearest one): left out when the bathroom's walled off
    // (it's behind it), or with level.gr_drop_olympia_riser (every zone now: its zombies got stuck).
    if ( ( isdefined( level.gr_bath_doorway ) || is_true( level.gr_drop_olympia_riser ) ) && risers.size > 0 )
    {
        nearest = getclosest( level.cs_olympia_origin, risers );

        if ( isdefined( nearest ) )
            level.gr_left_out[level.gr_left_out.size] = nearest.origin;
    }

    for ( i = 0; i < risers.size; i++ )
    {
        if ( isdefined( risers[i] ) && ( !isdefined( nearest ) || risers[i] != nearest ) )
            list[list.size] = risers[i];
    }

    // Alley: the spawn behind the Diner whose zombies come over its roof (gr_roof_climbers).
    if ( isdefined( level.gr_roof_riser ) )
    {
        for ( k = 0; k < keys.size; k++ )
        {
            spots = level.zones[keys[k]].spawn_locations;

            if ( !isdefined( spots ) )
                continue;

            for ( i = 0; i < spots.size; i++ )
            {
                if ( distance2d( spots[i].origin, level.gr_roof_riser ) < 32 && !isinarray( list, spots[i] ) )
                {
                    spots[i].gr_roof = 1;
                    list[list.size] = spots[i];
                }
            }
        }
    }

    // Alley: the ground spawn outside by the metal garage door (the nearest ground spawn to
    // level.gr_bay_spawn, within 250), whose zombies crawl in under it for the lobby doorway's window.
    if ( isdefined( level.gr_bay_spawn ) )
    {
        bay = undefined;
        bay_d = 250;

        for ( k = 0; k < keys.size; k++ )
        {
            if ( keys[k] == "zone_gar" )
                continue;

            spots = level.zones[keys[k]].spawn_locations;

            if ( !isdefined( spots ) )
                continue;

            for ( i = 0; i < spots.size; i++ )
            {
                d = distance2d( spots[i].origin, level.gr_bay_spawn );

                if ( d < bay_d && isdefined( spots[i].script_noteworthy ) && issubstr( spots[i].script_noteworthy, "riser_location" ) )
                {
                    bay = spots[i];
                    bay_d = d;
                }
            }
        }

        if ( isdefined( bay ) )
        {
            if ( isinarray( list, bay ) )
                arrayremovevalue( list, bay );

            bay.gr_bay = 1;
            list[list.size] = bay;
        }
    }

    return list;
}

gr_garage_door_crawlers()
{
    level endon( "end_game" );
    flag_wait( "gr_garage_ready" );  // the garage door down at its gap

    crawls = gr_garage_door_crawls();
    level.gr_crawl_count = crawls.size;
    level.gr_door_crawls = crawls;  // (also for the Olympia side's zombies that don't go under the car)

    if ( crawls.size == 0 || !isdefined( level.gr_spawn_spots ) )
        return;

    // The ground spawns outside, garage door side first.
    own = level.zones["zone_gar"].spawn_locations;
    outside = [];
    keys = [];
    door = crawls[0][0].origin;
    front = door;

    if ( isdefined( level.gr_front_door ) )
        front = level.gr_front_door;

    for ( i = 0; i < level.gr_spawn_spots.size; i++ )
    {
        spot = level.gr_spawn_spots[i];

        // (Not the Olympia side's: they crawl in under the car.)
        if ( !isdefined( spot ) || isdefined( own ) && isinarray( own, spot ) || gr_is_car_spot( spot ) )
            continue;

        outside[outside.size] = spot;
        keys[keys.size] = distance2d( spot.origin, door ) - distance2d( spot.origin, front );
    }

    // Sorted by how much nearer the garage door is than the front door.
    for ( i = 1; i < outside.size; i++ )
    {
        for ( k = i; k > 0 && keys[k] < keys[k - 1]; k-- )
        {
            t = keys[k];
            keys[k] = keys[k - 1];
            keys[k - 1] = t;
            t = outside[k];
            outside[k] = outside[k - 1];
            outside[k - 1] = t;
        }
    }

    n = int( ( outside.size + 1 ) / 2 );

    // Zone A: every one of them.
    if ( is_true( level.gr_garage_door_all ) )
        n = outside.size;

    for ( i = 0; i < n; i++ )
        outside[i].gr_garage_door = 1;

    level.gr_crawl_spot_count = n;  // (not gr_crawl_spots: that's the door's middles, for jumping over crawlers)

    // Each new zombie from one of them goes in under the garage door.
    for ( ;; )
    {
        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || isdefined( z.gr_seen ) || !isdefined( z.spawn_point ) )
                continue;

            z.gr_seen = 1;

            if ( is_true( z.spawn_point.gr_garage_door ) && scripts\zm\bfr::fr_is_normal_zombie( z ) )
                z thread gr_crawl_under( crawls[randomint( crawls.size )], z.spawn_point );
        }

        wait 0.1;
    }
}

// The game's crawls under the garage door, from outside in: each is its start (outside) and end (in
// the garage).
gr_garage_door_crawls()
{
    center = scripts\zm\bfr::gr_garage_center();

    list = [];

    if ( !isdefined( center ) )
        return list;

    // (Every node on the map: the crawl's nodes don't come back from a search around the garage.)
    nodes = getallnodes();
    probe = spawn( "script_origin", ( 0, 0, 0 ) );

    for ( i = 0; i < nodes.size; i++ )
    {
        a = nodes[i];

        if ( !isdefined( a ) || !isdefined( a.animscript ) || a.animscript != "zm_traverse_garage_door" || !isdefined( a.target ) )
            continue;

        if ( distance2d( a.origin, center ) > 2000 )
            continue;

        b = getnode( a.target, "targetname" );

        if ( !isdefined( b ) )
            continue;

        probe.origin = b.origin + ( 0, 0, 16 );
        b_in = probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_gar", 1 );
        probe.origin = a.origin + ( 0, 0, 16 );
        a_in = probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_gar", 1 );

        // Into the garage (or, if the garage's area doesn't say, ending nearer its middle).
        if ( b_in && !a_in || b_in == a_in && distance2d( b.origin, center ) < distance2d( a.origin, center ) )
            list[list.size] = array( a, b );
    }

    probe delete();
    return list;
}

// M14 Side: the metal garage door shut right down, so the game's crawls under it (both ways) are cut:
// zombies go round to another way in.
gr_cut_garage_door_crawls()
{
    if ( !is_true( level.gr_garage_door_shut ) )
        return;

    flag_wait( "gr_garage_ready" );
    center = scripts\zm\bfr::gr_garage_center();

    if ( !isdefined( center ) )
        return;

    // (Every node on the map: the crawl's nodes don't come back from a search around the garage.)
    nodes = getallnodes();
    probe = spawn( "script_origin", ( 0, 0, 0 ) );
    cut = 0;

    for ( i = 0; i < nodes.size; i++ )
    {
        a = nodes[i];

        if ( !isdefined( a ) || !isdefined( a.animscript ) || a.animscript != "zm_traverse_garage_door" || !isdefined( a.target ) )
            continue;

        if ( distance2d( a.origin, center ) > 2000 )
            continue;

        b = getnode( a.target, "targetname" );

        if ( !isdefined( b ) )
            continue;

        unlinknodes( a, b );
        unlinknodes( b, a );
        cut++;

        // And the crawl's start outside blocked off (its paths cut), so nothing paths to it at all.
        probe.origin = a.origin + ( 0, 0, 16 );

        if ( !( probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_gar", 1 ) ) )
        {
            block = spawn( "script_model", a.origin, 1 );
            block setmodel( "zm_collision_perks1" );
            block.script_noteworthy = "clip";
            block.pc_no_move = 1;
            block disconnectpaths();
        }
    }

    probe delete();
    level.gr_door_crawls_cut = cut;
}

gr_crawl_under( crawl, spot )
{
    self endon( "death" );
    level endon( "end_game" );

    // Up and hunting first (after it rises).
    for ( i = 0; i < 300 && ( !isdefined( self.ai_state ) || self.ai_state != "find_flesh" ); i++ )
        wait 0.1;

    if ( !isdefined( self.ai_state ) || self.ai_state != "find_flesh" )
        return;

    // Already in the garage (it came in some other way): left to hunt.
    if ( self maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_gar", 1 ) )
        return;

    // Off its hunt for now: to the start of the crawl, then under the door.
    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    self.gr_crawling = 1;
    self setgoalnode( crawl[0] );
    msg = self waittill_any_timeout( 30, "goal", "bad_path" );

    // It can't get to the garage door from there: no more zombies from that spot.
    if ( isdefined( msg ) && msg == "bad_path" && isdefined( spot ) )
        gr_drop_spawn_spot( spot );

    self setgoalnode( crawl[1] );
    self waittill_any_timeout( 10, "goal", "bad_path" );
    self.gr_crawling = undefined;
    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
}

// A spawn spot whose zombies crawl in under the car: outside, on the Olympia's side of the line.
gr_is_car_spot( spot )
{
    if ( !isdefined( spot ) || !isdefined( level.gr_car_side_line ) || !isdefined( level.cs_olympia_origin ) || !isdefined( level.gr_double_door_wall ) )
        return 0;

    own = level.zones["zone_gar"].spawn_locations;

    if ( isdefined( own ) && isinarray( own, spot ) )
        return 0;

    return gr_side_of( level.gr_car_side_line, spot.origin ) == gr_side_of( level.gr_car_side_line, level.cs_olympia_origin );
}

// Which side of a line (two points) a point is on (1 or -1).
gr_side_of( line, pos )
{
    a = line[0];
    b = line[1];
    s = ( b[0] - a[0] ) * ( pos[1] - a[1] ) - ( b[1] - a[1] ) * ( pos[0] - a[0] );

    if ( s < 0 )
        return -1;

    return 1;
}

gr_car_crawlers()
{
    level endon( "end_game" );
    flag_wait( "gr_car_placed" );
    flag_wait( "gr_car_door_measured" );

    // M14 Side: nobody under the car (they'd get stuck in the alley).
    if ( !isdefined( level.gr_spawn_spots ) || is_true( level.gr_no_car_crawl ) )
        return;

    n = 0;

    for ( i = 0; i < level.gr_spawn_spots.size; i++ )
    {
        if ( gr_is_car_spot( level.gr_spawn_spots[i] ) )
        {
            level.gr_spawn_spots[i].gr_car_crawl = 1;
            n++;
        }
    }

    level.gr_car_crawl_count = n;

    if ( n == 0 )
        return;

    // Each new zombie from one of them goes in under the car.
    for ( ;; )
    {
        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || isdefined( z.gr_car_seen ) || !isdefined( z.spawn_point ) )
                continue;

            z.gr_car_seen = 1;

            if ( !is_true( z.spawn_point.gr_car_crawl ) || !scripts\zm\bfr::fr_is_normal_zombie( z ) )
                continue;

            share = 1;

            if ( isdefined( level.gr_car_share ) )
                share = level.gr_car_share;

            if ( randomfloat( 1 ) < share )
                z thread gr_crawl_under_car();
            else if ( is_true( level.gr_garage_door_all ) && isdefined( level.gr_door_crawls ) && level.gr_door_crawls.size > 0 )
                z thread gr_crawl_under( level.gr_door_crawls[randomint( level.gr_door_crawls.size )], z.spawn_point );
        }

        wait 0.1;
    }
}

gr_roof_climbers()
{
    level endon( "end_game" );

    if ( !isdefined( level.gr_roof_riser ) || !isdefined( level.gr_spawn_spots ) )
        return;

    for ( ;; )
    {
        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || isdefined( z.gr_roof_seen ) || !isdefined( z.spawn_point ) )
                continue;

            z.gr_roof_seen = 1;

            if ( is_true( z.spawn_point.gr_roof ) && scripts\zm\bfr::fr_is_normal_zombie( z ) )
                z thread gr_over_the_roof();
        }

        wait 0.1;
    }
}

gr_over_the_roof()
{
    self endon( "death" );
    level endon( "end_game" );

    // Up and hunting first (after it rises).
    for ( i = 0; i < 300 && ( !isdefined( self.ai_state ) || self.ai_state != "find_flesh" ); i++ )
        wait 0.1;

    if ( !isdefined( self.ai_state ) || self.ai_state != "find_flesh" )
        return;

    // Off its hunt for now: up onto the roof, then down the jump into the alley.
    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    self.gr_crawling = 1;
    old_radius = self.goalradius;
    goals = array( level.gr_roof_top, level.gr_roof_landing );

    for ( g = 0; g < goals.size; g++ )
    {
        self.goalradius = 32;
        self setgoalpos( goals[g] );
        msg = self waittill_any_timeout( 20, "goal", "bad_path" );

        // It can't get there: left to hunt as normal from wherever it is.
        if ( msg != "goal" && distance( self.origin, goals[g] ) > 64 )
            break;
    }

    self.goalradius = old_radius;
    self.gr_crawling = undefined;
    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
}

gr_crawl_under_car()
{
    self endon( "death" );
    level endon( "end_game" );

    // Up and hunting first (after it rises).
    for ( i = 0; i < 300 && ( !isdefined( self.ai_state ) || self.ai_state != "find_flesh" ); i++ )
        wait 0.1;

    if ( !isdefined( self.ai_state ) || self.ai_state != "find_flesh" )
        return;

    // Already in the garage (it came in some other way): left to hunt.
    if ( self maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_gar", 1 ) )
        return;

    plan = self gr_car_crawl_plan();

    if ( !isdefined( plan ) )
        return;

    // Off its hunt for now: up to the car's far side.
    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    self.gr_crawling = 1;
    old_radius = self.goalradius;
    self.goalradius = 16;
    self setgoalpos( plan.approach );
    msg = self waittill_any_timeout( 30, "goal", "bad_path" );
    self.goalradius = old_radius;

    // It can't get there: left to hunt as normal.
    if ( msg != "goal" && distance2d( self.origin, plan.approach ) > 48 )
    {
        self.gr_crawling = undefined;
        self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
        return;
    }

    // A short slide to where the crawl starts, facing the doorway.
    mover = spawn( "script_origin", self.origin );
    mover.angles = self.angles;
    self linkto( mover );
    mover moveto( plan.start, 0.25 );
    mover rotateto( ( 0, plan.yaw, 0 ), 0.25 );
    mover waittill( "movedone" );
    self unlink();
    mover delete();

    // The crawl, through the car and the doorway's walls. No attacking until it's through (as in the
    // game's own crawls).
    old_ignoreall = self.ignoreall;
    self.ignoreall = 1;
    self.is_traversing = 1;
    self notify( "zombie_start_traverse" );
    self traversemode( "nogravity" );
    self traversemode( "noclip" );
    self animscripted( plan.start, ( 0, plan.yaw, 0 ), plan.state, plan.index );
    wait plan.cut;

    // The crawl over: its animation stopped there (its end, getting up, looks like a swing).
    self stopanimscripted();

    // Then a little further in (level.gr_car_crawl_after), off the end of the crawl.
    if ( plan.after > 0 )
    {
        mover = spawn( "script_origin", self.origin );
        mover.angles = self.angles;
        self linkto( mover );
        to = self.origin + plan.inward * plan.after;
        mover moveto( ( to[0], to[1], plan.floor_z ), plan.after / level.gr_car_crawl_after_speed );  // (and back down to the floor)
        mover waittill( "movedone" );
        self unlink();
        mover delete();
    }

    self traversemode( "gravity" );

    if ( self.origin[2] > plan.floor_z + 1 && self.origin[2] < plan.floor_z + 48 )
        self teleport( ( self.origin[0], self.origin[1], plan.floor_z ) );

    self.ignoreall = old_ignoreall;
    self.is_traversing = 0;
    self notify( "zombie_end_traverse" );
    self.gr_crawling = undefined;
    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
}

gr_window_climbers()
{
    level endon( "end_game" );

    if ( !isdefined( level.gr_shed_window ) || !isdefined( level.gr_add_spawns ) || level.gr_add_spawns.size == 0 )
        return;

    flag_wait( "gr_garage_ready" );

    for ( ;; )
    {
        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || isdefined( z.gr_win_seen ) || !isdefined( z.spawn_point ) )
                continue;

            z.gr_win_seen = 1;

            if ( scripts\zm\bfr::fr_is_normal_zombie( z ) && gr_near_any( z.spawn_point.origin, level.gr_add_spawns, 32 ) )
                z thread gr_climb_window();
        }

        wait 0.1;
    }
}

gr_climb_window()
{
    self endon( "death" );
    level endon( "end_game" );

    // Given a moment to be up (it walks out from its spot), then straight to the window: left to the
    // game meanwhile, it hunts into the map.
    // (The shed's zombies are on the game's walk to a window instead, so they get the whole 2 seconds:
    // taken over on their spawn, the shortest way to the window was the hop over the barrels.)
    for ( i = 0; i < 20 && ( !isdefined( self.ai_state ) || self.ai_state != "find_flesh" ); i++ )
        wait 0.1;

    if ( self maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_gar", 1 ) )
        return;

    plan = self gr_window_plan();

    if ( !isdefined( plan ) )
        return;

    // Off its hunt for now (and off the game's walk to a window of its own, which took reaching our
    // spot as reaching its window and went off over the fence gap to tear at that one): up to the
    // outside of the window.
    self notify( "stop_find_flesh" );
    self notify( "stop_zombie_goto_entrance" );
    self notify( "zombie_acquire_enemy" );
    self.gr_crawling = 1;
    old_radius = self.goalradius;
    self.goalradius = 16;
    msg = "timeout";

    // Only ever to the window: it keeps going until it's there, sent back every 2 seconds (its hunting
    // stopped again, if the game restarted it, and whatever else sent it off, like running off while a
    // player's down) and a second after a bad path. Only one already in the garage some other way is
    // left to hunt.
    for ( ;; )
    {
        self notify( "stop_find_flesh" );
        self notify( "stop_zombie_goto_entrance" );
        self notify( "zombie_acquire_enemy" );
        self setgoalpos( plan.approach );

        for ( t = 0; t < 8; t++ )
        {
            msg = self waittill_any_timeout( 0.25, "goal", "bad_path" );

            if ( msg != "timeout" )
                break;

            if ( self maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_gar", 1 ) )
            {
                msg = "came in another way";
                break;
            }
        }

        // There: near it and on its level. (Not on "goal" alone: one left over from where the game was
        // sending it can come straight after ours is set, and it went for the boards from back by the
        // shed, over the barrels.)
        if ( msg == "came in another way" || distance2d( self.origin, plan.approach ) <= 48 && abs( self.origin[2] - plan.approach[2] ) < 30 )
            break;

        if ( msg == "bad_path" )
            wait 1;
    }

    self.goalradius = old_radius;

    if ( msg == "came in another way" && distance2d( self.origin, plan.approach ) > 48 )
    {
        self.gr_crawling = undefined;
        self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
        return;
    }

    // Boards up in the window: torn off first (no attacking meanwhile).

    if ( isdefined( level.gr_real_bar ) )
    {
        tear_ignoreall = self.ignoreall;
        self.ignoreall = 1;
        self.first_node = level.gr_real_bar;
        self maps\mp\zombies\_zm_spawner::tear_into_building();
        enter_spot = self.attacking_spot_index;
        self maps\mp\zombies\_zm_spawner::reset_attack_spot();
        self.ignoreall = tear_ignoreall;
    }
    else if ( isdefined( level.gr_shed_bar ) && scripts\zm\bfr::gr_bar_boards_up( level.gr_shed_bar ) > 0 )
    {
        tear_ignoreall = self.ignoreall;
        self.ignoreall = 1;
        self scripts\zm\bfr::gr_tear_window_boards( level.gr_shed_bar );
        self.ignoreall = tear_ignoreall;
    }

    // The real window: the game's own way in through it, from its spot.
    if ( isdefined( level.gr_real_bar ) && self gr_real_enter( enter_spot, plan.floor_z ) )
        return;

    // A short slide to where the climb starts, facing in.
    mover = spawn( "script_origin", self.origin );
    mover.angles = self.angles;
    self linkto( mover );
    mover moveto( plan.start, 0.25 );
    mover rotateto( ( 0, plan.yaw, 0 ), 0.25 );
    mover waittill( "movedone" );
    self unlink();
    mover delete();

    // The climb, through the window. No attacking until it's in.
    old_ignoreall = self.ignoreall;
    self.ignoreall = 1;
    self.is_traversing = 1;
    self notify( "zombie_start_traverse" );
    self traversemode( "nogravity" );
    self traversemode( "noclip" );
    self animscripted( plan.start, ( 0, plan.yaw, 0 ), plan.state, plan.index );
    wait plan.length;
    self stopanimscripted();


    self traversemode( "gravity" );

    if ( self.origin[2] > plan.floor_z + 1 && self.origin[2] < plan.floor_z + 48 )
        self teleport( ( self.origin[0], self.origin[1], plan.floor_z ) );

    self.ignoreall = old_ignoreall;
    self.is_traversing = 0;
    self notify( "zombie_end_traverse" );
    self.gr_crawling = undefined;
    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
}

gr_window_barricade()
{
    // Baked in (their wall thickness measured before): up as the map loads, not a few seconds in.
    if ( isdefined( level.gr_front_bar_thick ) && isdefined( level.gr_shed_bar_thick ) )
        wait 0.05;
    else
        flag_wait( "gr_garage_ready" );

    // The window (where the shed's zombies come in).
    if ( isdefined( level.gr_window_corners ) && isdefined( level.gr_shed_window ) && isdefined( level.gr_add_spawns ) && level.gr_add_spawns.size > 0 )
    {
        w = level.gr_shed_window;
        a = level.gr_window_corners[0];
        b = level.gr_window_corners[1];
        c = ( a + b ) * 0.5;
        level.gr_real_bar = scripts\zm\bfr::gr_real_window( ( c[0], c[1], w[0][2] ), w[1], c[2], level.gr_shed_bar_thick );

        if ( !isdefined( level.gr_real_bar ) )
            level.gr_shed_bar = scripts\zm\bfr::gr_make_barricade( ( c[0], c[1], w[0][2] ), w[1], distance2d( a, b ) * 0.5, c[2], w[0][2], level.gr_shed_bar_thick );
    }

    // The front door, over its sandbags: another of the map's real windows (the user, 2026-11-09), as the
    // M14 room's. Zombies walk up to it, tear with the game's own tear, then vault the sandbags as before.
    // gr_make_barricade's boards only if the map has no window to spare.
    if ( isdefined( level.gr_front_bar_spot ) && is_true( level.gr_front_door_barrier ) )
    {
        s = level.gr_front_bar_spot;
        level.gr_front_real = scripts\zm\bfr::gr_real_window( s[0], s[1], s[3], level.gr_front_bar_thick, getdvarfloat( "gr_front_lift" ) );

        if ( isdefined( level.gr_front_real ) )
        {
            level.gr_front_real.gr_real_walk = 1;
            level.gr_front_real.inside = s[0];
            level.gr_front_real.out = anglestoforward( ( 0, s[1], 0 ) );
            level.gr_front_real.yaw = s[1];
        }
        else
        {
            level.gr_front_bar = scripts\zm\bfr::gr_make_barricade( s[0], s[1], s[2] * 0.5, s[3], s[0][2], level.gr_front_bar_thick );
        }
    }
}

// The game's climb in (zombie_goto_entrance's), played from the window like its tears. Through the
// wall's own collision, as gr_climb_window's is. False if this zombie has no such take.
gr_real_enter( spot, floor_z )
{
    self endon( "death" );

    if ( !isdefined( spot ) )
        spot = 0;

    names = array( "m", "r", "l" );
    state = maps\mp\animscripts\zm_utility::append_missing_legs_suffix( "zm_barricade_enter" );
    substate = "barrier_" + self.zombie_move_speed + "_" + names[spot];
    index = self getanimsubstatefromasd( state, substate );

    if ( !isdefined( index ) || index < 0 )
    {
        return 0;
    }

    zb = level.gr_real_bar.zbarrier;
    old_ignoreall = self.ignoreall;
    self.ignoreall = 1;
    self.is_traversing = 1;
    self.barricade_enter = 1;
    self notify( "zombie_start_traverse" );
    self traversemode( "nogravity" );
    self traversemode( "noclip" );
    org = zb.origin;
    length = getanimlength( self getanimfromasd( state, index ) );

    // The sprint take that steps up on the sill and hops down (ai_zombie_barricade_enter_m_v7, 1.4 s; the
    // other's 1.13) stands past the middle of this wall: its hips end level with the room-side edge. So
    // it plays further out. The vaults don't stop on the sill, so they stay put.
    if ( substate == "barrier_sprint_m" && length > 1.3 )
    {
        org = org - anglestoforward( zb.angles ) * 5;
        substate = substate + " (sill step)";
    }

    self animscripted( org, zb.angles, state, index );
    maps\mp\animscripts\zm_shared::donotetracks( "barricade_enter_anim" );
    self stopanimscripted();
    self traversemode( "gravity" );

    if ( self.origin[2] > floor_z + 1 && self.origin[2] < floor_z + 48 )
        self teleport( ( self.origin[0], self.origin[1], floor_z ) );

    self.ignoreall = old_ignoreall;
    self.is_traversing = 0;
    self.barricade_enter = 0;
    self notify( "zombie_end_traverse" );
    self.gr_crawling = undefined;
    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
    return 1;
}

// The climb for this zombie: the game's window climb for its speed (or with no legs), facing in
// through the window and ending a little inside the room.
gr_window_plan()
{
    state = "zm_traverse_barrier";
    alias = "barrier_sprint";

    if ( isdefined( self.has_legs ) && !self.has_legs )
    {
        state = "zm_traverse_barrier_crawl";
        alias = "barrier_crawl";
    }
    else if ( isdefined( self.zombie_move_speed ) && self.zombie_move_speed == "walk" )
        alias = "barrier_walk";
    else if ( isdefined( self.zombie_move_speed ) && self.zombie_move_speed == "run" )
        alias = "barrier_run";

    if ( !isdefined( level.gr_window_anims ) )
        level.gr_window_anims = [];

    if ( !isdefined( level.gr_window_anims[alias] ) )
    {
        a = spawnstruct();
        a.index = self getanimsubstatefromasd( state, alias );

        if ( isdefined( a.index ) && a.index >= 0 )
            a.take = self getanimfromasd( state, a.index );

        if ( isdefined( a.take ) )
        {
            a.length = getanimlength( a.take );
            a.delta = getmovedelta( a.take, 0, 1 );
        }

        level.gr_window_anims[alias] = a;
    }

    a = level.gr_window_anims[alias];

    if ( !isdefined( a.take ) )
        return undefined;

    w = level.gr_shed_window;
    out = anglestoforward( ( 0, w[1], 0 ) );
    yaw = w[1] + 180;
    fw = anglestoforward( ( 0, yaw, 0 ) );
    l = ( 0 - fw[1], fw[0], 0 );
    along = fw * a.delta[0] + l * a.delta[1];

    // Ending 24 in from the inside of the wall (and level.gr_shed_window_late further); started the
    // climb's length back from there (outside).
    late = 0;

    if ( isdefined( level.gr_shed_window_late ) )
        late = level.gr_shed_window_late;

    floor_z = w[0][2];
    e = w[0] - out * ( 24 + late );
    s = e - along;

    // Where it walks up to first: well outside, 80 out from the inside of the wall, whatever the climb's
    // length (tied to the climb's start, a climb set further in put it in the wall, and the zombies went
    // round through the map to reach it). The climb starts on the ground there (never the sill).
    g = w[0] + out * 80;
    start_z = floor_z;
    down = bullettrace( ( g[0], g[1], floor_z + 48 ), ( g[0], g[1], floor_z - 64 ), 0, undefined );

    if ( down["fraction"] < 1 )
        start_z = down["position"][2];

    plan = spawnstruct();
    plan.state = state;
    plan.index = a.index;
    plan.length = a.length;
    plan.yaw = yaw;
    plan.floor_z = floor_z;
    plan.start = ( s[0], s[1], start_z );
    plan.approach = ( g[0], g[1], start_z );
    return plan;
}

// The crawl for this zombie (with or without legs): the game's garage door crawl, facing in through
// the car's doorway, started just outside the car's far side (or further out, for a crawl longer than
// the way in), somewhere along the car's side windows; then level.gr_car_crawl_after further in.
gr_car_crawl_plan()
{
    crawl = isdefined( self.has_legs ) && !self.has_legs;
    key = "walk";

    if ( crawl )
        key = "crawl";

    if ( !isdefined( level.gr_car_anims ) )
        level.gr_car_anims = [];

    if ( !isdefined( level.gr_car_anims[key] ) )
    {
        a = spawnstruct();
        a.state = "zm_traverse";
        a.alias = "traverse_garage_door";

        if ( crawl )
        {
            a.state = "zm_traverse_crawl";
            a.alias = a.alias + "_crawl";
        }

        a.index = self getanimsubstatefromasd( a.state, a.alias );

        if ( isdefined( a.index ) && a.index >= 0 )
            a.take = self getanimfromasd( a.state, a.index );

        if ( isdefined( a.take ) )
        {
            a.length = getanimlength( a.take );
            a.delta = getmovedelta( a.take, 0, 1 );

            // Where its crawl forward is done (95% of the way), and then some of what's left - getting
            // up - by level.gr_car_crawl_getup (its last part, an arm swing, is cut off).
            a.cut = a.length;

            for ( i = 1; i <= 40; i++ )
            {
                d = getmovedelta( a.take, 0, i / 40 );

                if ( a.delta[0] > 1 && d[0] >= a.delta[0] * 0.95 )
                {
                    a.cut = a.length * i / 40;
                    break;
                }
            }

            if ( isdefined( level.gr_car_crawl_getup ) )
                a.cut = a.cut + ( a.length - a.cut ) * level.gr_car_crawl_getup;

            a.delta = getmovedelta( a.take, 0, a.cut / a.length );
        }

        level.gr_car_anims[key] = a;
    }

    a = level.gr_car_anims[key];

    if ( !isdefined( a.take ) || !isdefined( level.gr_car_door ) || !isdefined( level.gr_car_far ) )
        return undefined;

    f = level.gr_car_door;
    u = f[0];
    v = f[1];  // out of the garage
    floor_z = f[5];

    facing = vectortoangles( v * -1 );
    yaw = facing[1];
    fw = anglestoforward( ( 0, yaw, 0 ) );
    l = ( 0 - fw[1], fw[0], 0 );
    along = fw * a.delta[0] + l * a.delta[1];
    in_by = vectordot( along, v * -1 );  // how far in the crawl goes

    // Somewhere along the car's side windows (level.gr_car_window_span), and inside the doorway's
    // sides.
    lo = f[2] + 20;
    hi = f[3] - 20;

    if ( isdefined( level.gr_car_window_span ) && isdefined( level.gr_car_origin_u ) )
    {
        w1 = level.gr_car_origin_u + level.gr_car_front_u * level.gr_car_window_span[0];
        w2 = level.gr_car_origin_u + level.gr_car_front_u * level.gr_car_window_span[1];

        if ( w1 > w2 )
        {
            t = w1;
            w1 = w2;
            w2 = t;
        }

        if ( w1 > lo )
            lo = w1;

        if ( w2 < hi )
            hi = w2;
    }

    if ( hi < lo )
    {
        lo = ( lo + hi ) * 0.5;
        hi = lo;
    }

    end_u = randomfloatrange( lo, hi + 0.01 );

    // Started just outside the car's far side, or further out for a crawl that would otherwise end
    // past just inside the garage (with the bit after it).
    after = 0;

    if ( isdefined( level.gr_car_crawl_after ) )
        after = level.gr_car_crawl_after;

    start_v = f[4] - 16 + after + in_by;

    if ( start_v < level.gr_car_far + 8 )
        start_v = level.gr_car_far + 8;

    start_u = end_u - vectordot( along, u );

    plan = spawnstruct();
    plan.state = a.state;
    plan.index = a.index;
    plan.length = a.length;
    plan.cut = a.cut;
    plan.yaw = yaw;
    plan.after = after;
    plan.inward = v * -1;
    plan.floor_z = floor_z;
    s = u * start_u + v * start_v;

    // The start on the ground outside.
    start_z = floor_z;
    down = bullettrace( ( s[0], s[1], floor_z + 48 ), ( s[0], s[1], floor_z - 64 ), 0, undefined );

    if ( down["fraction"] < 1 )
        start_z = down["position"][2];

    plan.approach = ( s[0], s[1], start_z ) + v * 24;

    // Up off the ground (level.gr_car_crawl_height): the crawl holds that height (no gravity in it).
    if ( isdefined( level.gr_car_crawl_height ) )
        start_z = start_z + level.gr_car_crawl_height;

    plan.start = ( s[0], s[1], start_z );
    return plan;
}

gr_drop_spawn_spot( spot )
{
    if ( !isdefined( level.gr_spawn_spots ) )
        return;

    kept = [];

    for ( i = 0; i < level.gr_spawn_spots.size; i++ )
    {
        if ( level.gr_spawn_spots[i] != spot )
            kept[kept.size] = level.gr_spawn_spots[i];
    }

    if ( kept.size > 0 )
        level.gr_spawn_spots = kept;

    if ( !isdefined( level.gr_left_out ) )
        level.gr_left_out = [];

    level.gr_left_out[level.gr_left_out.size] = spot.origin;
}

// A spot zombies come in through a window from (not a ground or ceiling spawn, and not one whose
// zombies walk straight in).
gr_is_window_spot( spot )
{
    if ( isdefined( spot.script_noteworthy ) && ( issubstr( spot.script_noteworthy, "riser_location" ) || issubstr( spot.script_noteworthy, "faller_location" ) ) )
        return 0;

    if ( isdefined( spot.script_string ) && spot.script_string == "find_flesh" )
        return 0;

    return 1;
}

// Zone B: which side of the line between the two sides a point is on (1 or -1).
gr_line_side( pos )
{
    a = level.gr_side_line[0];
    b = level.gr_side_line[1];
    s = ( b[0] - a[0] ) * ( pos[1] - a[1] ) - ( b[1] - a[1] ) * ( pos[0] - a[0] );

    if ( s < 0 )
        return -1;

    return 1;
}

// Zone B: on the M14's side of the doorways (0 when the garage isn't split).
gr_wrong_side( pos )
{
    if ( !isdefined( level.gr_side_line ) || !isdefined( level.gr_keep_side ) || !isdefined( pos ) )
        return 0;

    return gr_line_side( pos ) != level.gr_keep_side;
}

// Where a window spot's zombies come in: its window (or the spot itself without one near).
gr_spot_entry( spot )
{
    if ( !isdefined( level.exterior_goals ) || !level.exterior_goals.size )
        return spot.origin;

    w = gr_spot_window( spot );

    if ( !isdefined( w ) || distance2d( w, spot.origin ) > 500 )
        return spot.origin;

    return w;
}

// Zone A: the bathroom's window spawn: the window spot whose window is nearest the walled-off bathroom
// doorway on the far side of it from the garage (player 1's spawn), within 400 units.
gr_bath_window_spot( own )
{
    if ( !isdefined( level.pc_spawn_origins[0] ) || !isdefined( level.exterior_goals ) )
        return undefined;

    a = level.gr_bath_doorway[0];
    b = level.gr_bath_doorway[1];
    mid = ( a + b ) * 0.5;
    d = vectornormalize( ( b[0] - a[0], b[1] - a[1], 0 ) );
    n = ( 0 - d[1], d[0], 0 );
    p = level.pc_spawn_origins[0];
    garage_side = vectordot( ( p[0] - mid[0], p[1] - mid[1], 0 ), n );
    best = undefined;
    best_d = 400;

    for ( i = 0; i < own.size; i++ )
    {
        if ( !gr_is_window_spot( own[i] ) )
            continue;

        w = gr_spot_window( own[i] );

        if ( !isdefined( w ) )
            continue;

        if ( vectordot( ( w[0] - mid[0], w[1] - mid[1], 0 ), n ) * garage_side > 0 )
            continue;

        dist = distance2d( w, mid );

        if ( dist < best_d )
        {
            best = own[i];
            best_d = dist;
        }
    }

    return best;
}

// Where the window a window spot's zombies come in through is: the window whose climb starts at the
// spot's node, otherwise the window nearest the spot.
gr_spot_window( spot )
{
    goal = undefined;

    if ( isdefined( spot.target ) )
    {
        for ( i = 0; i < level.exterior_goals.size; i++ )
        {
            g = level.exterior_goals[i];

            if ( isdefined( g ) && isdefined( g.neg_start ) && isdefined( g.neg_start.targetname ) && g.neg_start.targetname == spot.target )
                goal = g;
        }
    }

    if ( !isdefined( goal ) )
        goal = getclosest( spot.origin, level.exterior_goals );

    if ( !isdefined( goal ) )
        return undefined;

    if ( isdefined( goal.zbarrier ) )
        return goal.zbarrier.origin;

    return goal.origin;
}

// A zombie wall across the front door's doorway, along the door's long side (a little past each end),
// standing on the floor, set back outside so it's flush with the door's inside face. Without the door's
// size: across the doorway at its spot.
gr_front_door_zombie_wall( door_min, door_max )
{
    if ( level.fr_setup_mode )
        return;

    face = 0;  // how far the door reaches from the wall's line into the garage

    if ( isdefined( door_min ) && ( door_max[0] - door_min[0] > 16 || door_max[1] - door_min[1] > 16 ) )
    {
        mid = ( door_min + door_max ) * 0.5;
        floor_z = door_min[2];

        if ( door_max[0] - door_min[0] >= door_max[1] - door_min[1] )
        {
            a = ( door_min[0] - 8, mid[1], floor_z );
            b = ( door_max[0] + 8, mid[1], floor_z );
            face = ( door_max[1] - door_min[1] ) / 2;
        }
        else
        {
            a = ( mid[0], door_min[1] - 8, floor_z );
            b = ( mid[0], door_max[1] + 8, floor_z );
            face = ( door_max[0] - door_min[0] ) / 2;
        }
    }
    else if ( isdefined( level.gr_front_door ) )
    {
        a = level.gr_front_door - ( 56, 0, 0 );
        b = level.gr_front_door + ( 56, 0, 0 );
    }
    else
        return;

    // Set back outward, so it doesn't reach into the garage past the door's inside face (you can walk
    // right up to the door).
    moved = scripts\zm\bfr::pc_flush_zombie_wall( a, b, level.pc_spawn_origins[0], face );
    a = moved[0];
    b = moved[1];

    dir = vectornormalize( ( b[0] - a[0], b[1] - a[1], 0 ) );
    length = distance( ( a[0], a[1], 0 ), ( b[0], b[1], 0 ) );
    along = vectortoangles( dir );
    t = 0;

    for ( ;; )
    {
        piece = spawn( "script_model", a + dir * t, 1 );
        piece.angles = ( 0, along[1], 0 );
        piece setmodel( "zm_collision_perks1" );
        piece.script_noteworthy = "clip";
        piece.pc_no_move = 1;
        piece disconnectpaths();

        if ( t >= length )
            break;

        t = t + 16;

        if ( t > length )
            t = length;
    }
}

gr_vec_min( a, b )
{
    x = a[0];
    y = a[1];
    z = a[2];

    if ( b[0] < x )
        x = b[0];

    if ( b[1] < y )
        y = b[1];

    if ( b[2] < z )
        z = b[2];

    return ( x, y, z );
}

gr_vec_max( a, b )
{
    x = a[0];
    y = a[1];
    z = a[2];

    if ( b[0] > x )
        x = b[0];

    if ( b[1] > y )
        y = b[1];

    if ( b[2] > z )
        z = b[2];

    return ( x, y, z );
}

gr_place_doorway_dumpster()
{
    if ( !isdefined( level.gr_double_door_wall ) )
        return;

    flag_wait( "gr_garage_ready" );  // the garage's own doors open, out of the traces' way
    prop = undefined;
    ents = getentarray( "script_model", "classname" );

    for ( i = 0; i < ents.size; i++ )
    {
        if ( isdefined( ents[i].pc_copy_index ) && ents[i].pc_copy_index == 0 )
            prop = ents[i];
    }

    line = level.gr_double_door_wall;
    mid = ( line[0] + line[1] ) * 0.5;

    if ( !isdefined( prop ) || distance2d( prop.origin, mid ) > 250 )
        return;

    // u: along the doorway; v: across it, out of the garage (away from player 1's spawn).
    u = vectornormalize( ( line[1][0] - line[0][0], line[1][1] - line[0][1], 0 ) );
    v = ( 0 - u[1], u[0], 0 );

    if ( vectordot( level.pc_spawn_origins[0] - mid, v ) > 0 )
        v = v * -1;

    // The model's own size; its longer side along the doorway.
    t = spawn( "script_model", prop.origin - ( 0, 0, 10000 ) );
    t.angles = ( 0, 0, 0 );
    t setmodel( prop.model );
    mins = t getmins();
    maxs = t getmaxs();
    t delete();

    yaw = vectortoangles( u );
    yaw = yaw[1];

    if ( maxs[1] - mins[1] > maxs[0] - mins[0] )
        yaw = yaw + 90;

    prop.angles = ( 0, yaw, 0 );

    // Its reach from its origin along the doorway (u) and across it (v).
    f = anglestoforward( ( 0, yaw, 0 ) );
    l = anglestoright( ( 0, yaw, 0 ) ) * -1;
    xs = array( mins[0], maxs[0] );
    ys = array( mins[1], maxs[1] );
    r = undefined;

    for ( i = 0; i < 2; i++ )
    {
        for ( j = 0; j < 2; j++ )
        {
            p = f * xs[i] + l * ys[j];
            pu = vectordot( p, u );
            pv = vectordot( p, v );

            if ( !isdefined( r ) )
            {
                r = array( pu, pu, pv, pv );
                continue;
            }

            if ( pu < r[0] )
                r[0] = pu;

            if ( pu > r[1] )
                r[1] = pu;

            if ( pv < r[2] )
                r[2] = pv;

            if ( pv > r[3] )
                r[3] = pv;
        }
    }

    // The wall's outside face, just past each end of the doorway (clear of its zombie wall's ends).
    line_v = vectordot( mid, v );
    face = undefined;
    half = distance2d( line[0], line[1] ) * 0.5;
    ends = array( half + 40, 0 - half - 40 );

    for ( k = 0; k < 2; k++ )
    {
        q = ( mid[0], mid[1], mid[2] + 40 ) + u * ends[k];
        tr = bullettrace( q + v * 64, q - v * 32, 0, prop );

        if ( tr["fraction"] <= 0.01 || tr["fraction"] >= 1 )
            continue;

        fv = vectordot( tr["position"], v );

        if ( abs( fv - line_v ) > 40 )
            continue;

        if ( !isdefined( face ) || fv > face )
            face = fv;
    }

    if ( !isdefined( face ) )
        face = line_v + 8;

    // Centred on the doorway, its back a unit off the wall.
    o = prop.origin;
    o = o + u * ( vectordot( mid, u ) - vectordot( o, u ) - ( r[0] + r[1] ) * 0.5 );
    o = o + v * ( face + 1 - vectordot( o, v ) - r[2] );

    // Then out from the wall, by level.gr_dumpster_out.
    if ( isdefined( level.gr_dumpster_out ) )
        o = o + v * level.gr_dumpster_out;

    // On the ground under its middle.
    c = o + u * ( ( r[0] + r[1] ) * 0.5 ) + v * ( ( r[2] + r[3] ) * 0.5 );
    down = bullettrace( ( c[0], c[1], mid[2] + 60 ), ( c[0], c[1], mid[2] - 100 ), 0, prop );
    z = mid[2];

    if ( down["fraction"] < 1 )
        z = down["position"][2];

    prop.origin = ( o[0], o[1], z );
    prop notsolid();  // just looks: the doorway's walls do the blocking

    // Where it ended up, as a copy line to paste over level.pc_copies[0] (then it spawns right there and
    // this changes nothing): raw\scriptdata\firstrooms\garage_car_spot.txt.
    f = fs_fopen( "firstrooms/garage_car_spot.txt", "write" );
    fs_write( f, "level.pc_copies[0] = array( \"" + prop.model + "\", ( " + prop.origin[0] + ", " + prop.origin[1] + ", " + prop.origin[2] + " ), " + prop.angles[1] + ", 0, 0 );\n" );
    fs_fclose( f );

    // For the crawl under it (gr_car_crawlers): how far out its far side is (along v).
    level.gr_car_far = vectordot( prop.origin, v ) + r[3];
    // And where it is along the doorway, and which way its front points along it (for its windows).
    level.gr_car_origin_u = vectordot( prop.origin, u );
    level.gr_car_front_u = vectordot( anglestoforward( prop.angles ), u );
    flag_set( "gr_car_placed" );

    // Players: smooth flat walls round its outline (its far side and its two ends, a few units in from
    // its box), so running along it there's nothing to catch on. (Players' walls: 32-thick blocks,
    // centred on their line.)
    pu = vectordot( prop.origin, u );
    pv = vectordot( prop.origin, v );
    u0 = pu + r[0] + 3;
    u1 = pu + r[1] - 3;
    v0 = pv + r[2];
    v1 = pv + r[3] - 3;
    car_walls = [];
    car_walls[0] = array( u0, v1 - 16, u1, v1 - 16 );
    car_walls[1] = array( u0 + 16, v0, u0 + 16, v1 - 16 );
    car_walls[2] = array( u1 - 16, v0, u1 - 16, v1 - 16 );

    for ( w = 0; w < car_walls.size; w++ )
    {
        a = u * car_walls[w][0] + v * car_walls[w][1];
        b = u * car_walls[w][2] + v * car_walls[w][3];
        scripts\zm\bfr::tb_build_barrier( ( a[0], a[1], z ), ( b[0], b[1], z ), 1 );
    }

    if ( level.fr_setup_mode )
        return;

    // Zombies: a zombie wall down its middle, so they go round it instead of through it (solid: just
    // paths didn't stop them; inside the players' walls above, so it's never run along).
    c = ( c[0], c[1], z );
    bounds = scripts\zm\bfr::pc_zombie_wall_bounds();
    run = ( r[1] - r[0] ) * 0.5 - bounds[1][0] - 24;

    if ( run < 0 )
        run = 0;

    scripts\zm\bfr::pc_spawn_zombie_wall( c - u * run, c + u * run );
}

gr_flush_doorways()
{
    flag_wait( "gr_garage_ready" );
    wait 0.1;

    lines = [];
    blocks_zombies = [];
    outs = [];
    thin = [];

    if ( isdefined( level.gr_flush_doorways ) )
    {
        keys = getarraykeys( level.gr_flush_doorways );

        for ( i = 0; i < keys.size; i++ )
        {
            lines[lines.size] = level.gr_flush_doorways[keys[i]];
            blocks_zombies[blocks_zombies.size] = 0;
            outs[outs.size] = 0;
            thin[thin.size] = keys[i] == 1 && is_true( level.gr_front_door_open );  // (the open front door)
        }
    }

    if ( isdefined( level.gr_double_door_wall ) )
    {
        lines[lines.size] = level.gr_double_door_wall;
        blocks_zombies[blocks_zombies.size] = 1;
        thin[thin.size] = 0;
        out = 0;

        if ( isdefined( level.gr_double_door_out ) )
            out = level.gr_double_door_out;

        outs[outs.size] = out;
    }

    for ( i = 0; i < lines.size; i++ )
    {
        f = gr_measure_opening( lines[i][0], lines[i][1], level.pc_spawn_origins[0] );

        // The car's doorway: the inside of the wall as set (level.gr_double_door_face, a y).
        if ( blocks_zombies[i] && isdefined( level.gr_double_door_face ) )
            f[4] = vectordot( ( 0, level.gr_double_door_face, 0 ), f[1] );

        u = f[0];
        v = f[1];  // out of the garage
        lo = f[2];
        hi = f[3];
        floor_z = f[5];
        out = outs[i];
        front = f[4] + out;  // the walls' inside face across the opening

        // The open front door: the thin panel in the middle of the wall (level.gr_front_bar_thick
        // thick there), no 32-thick block sticking out of it.
        if ( thin[i] )
        {
            thick = 4;

            if ( isdefined( level.gr_front_bar_thick ) )
                thick = level.gr_front_bar_thick;

            level thread gr_thin_doorway_wall( array( u, v, ( lo + hi ) * 0.5, f[4] + thick * 0.5, hi - lo, floor_z ) );
            continue;
        }

        // Pushed out past the wall (out > 0): the opening's sides carried on out to it, so it's a nook
        // you can walk into but not out of sideways.
        walls = [];
        zwalls = [];

        // The players' walls: 32-wide blocks centred on their line, so the line is 16 out from the face.
        if ( out > 0 )
        {
            // (Out past the opening's sides, so its recess is the doorway's full width with no step in its
            // corners. What sticks out past the wall's outside face is behind the car's own walls.)
            walls[walls.size] = array( lo - 32, front + 16, hi + 32, front + 16 );
            walls[walls.size] = array( lo - 16, f[4], lo - 16, front + 32 );
            walls[walls.size] = array( hi + 16, f[4], hi + 16, front + 32 );

            // The sides' zombie walls start out from the wall's inside face by their collision's reach
            // past the end of its line, so none of it pokes into the room.
            bounds = scripts\zm\bfr::pc_zombie_wall_bounds();
            side_in = f[4] + bounds[1][0];

            if ( side_in > front )
                side_in = front;

            // (Solid: under the car, inside its own player walls, where players can't reach them. Just the
            // one across: the sides' came out a single block each, in the corners of the recess where
            // players stand, and the gap they closed, between this one and the wall, is too narrow for a
            // zombie.)
            zwalls[zwalls.size] = array( lo, front, hi, front );
        }
        else
        {
            walls[walls.size] = array( lo, front + 16, hi, front + 16 );
            zwalls[zwalls.size] = array( lo, front, hi, front );
        }

        for ( w = 0; w < walls.size; w++ )
        {
            a = u * walls[w][0] + v * walls[w][1];
            b = u * walls[w][2] + v * walls[w][3];
            scripts\zm\bfr::tb_build_barrier( ( a[0], a[1], floor_z ), ( b[0], b[1], floor_z ), 1 );
        }

        if ( !blocks_zombies[i] )
            continue;

        // The car's doorway, for the crawl under the car (gr_car_crawlers).
        level.gr_car_door = f;
        flag_set( "gr_car_door_measured" );

        if ( level.fr_setup_mode )
            continue;

        // The zombie walls: each set back from its line until its collision's face on the players' side
        // is on it.
        inside = u * ( ( lo + hi ) * 0.5 ) + v * ( f[4] + out * 0.5 - 16 );
        inside = ( inside[0], inside[1], floor_z );

        for ( w = 0; w < zwalls.size; w++ )
        {
            a = u * zwalls[w][0] + v * zwalls[w][1];
            b = u * zwalls[w][2] + v * zwalls[w][3];
            // (8 behind the players' smooth walls: their bumpy collision never touches a player.)
            moved = scripts\zm\bfr::pc_flush_zombie_wall( ( a[0], a[1], floor_z ), ( b[0], b[1], floor_z ), inside, -8 );
            scripts\zm\bfr::pc_spawn_zombie_wall( moved[0], moved[1] );
        }
    }
}

// An opening in a wall, from (roughly) one side to the other on the wall's line: along it (u), out
// through it away from inside (v), its two sides along u (low, high), the wall's inside face across
// it (along v), and the floor. Where a trace doesn't find them, the rough line's own.
gr_measure_opening( a, b, inside )
{
    u = vectornormalize( ( b[0] - a[0], b[1] - a[1], 0 ) );
    v = ( 0 - u[1], u[0], 0 );
    mid = ( a + b ) * 0.5;

    if ( vectordot( inside - mid, v ) > 0 )
        v = v * -1;

    down = bullettrace( mid + ( 0, 0, 40 ), mid - ( 0, 0, 120 ), 0, undefined );
    floor_z = mid[2];

    if ( down["fraction"] < 1 )
        floor_z = down["position"][2];

    // Low down (under the metal garage door, which stands a little off the floor).
    base = ( mid[0], mid[1], floor_z + 16 );
    half = distance2d( a, b ) * 0.5;
    reach = half + 48;
    lo = vectordot( a, u );
    hi = vectordot( b, u );
    hit_hi = bullettrace( base, base + u * reach, 0, undefined );
    hit_lo = bullettrace( base, base - u * reach, 0, undefined );

    if ( hit_hi["fraction"] < 1 && hit_lo["fraction"] < 1 )
    {
        w = ( hit_hi["fraction"] + hit_lo["fraction"] ) * reach;

        if ( w > half && w < half * 2 + 64 )
        {
            hi = vectordot( hit_hi["position"], u );
            lo = vectordot( hit_lo["position"], u );
        }
    }

    // The wall's inside face: the opening's inside corners. Going in from the wall's line a unit at a
    // time (higher up, clear of anything on the floor), first both sides of the opening are right
    // there, then, past the corners, they aren't. (Measured off the opening itself, so nothing standing
    // against the wall inside throws it off; not from outside, where the car stands.)
    face = undefined;
    line_v = vectordot( mid, v );
    high = ( mid[0], mid[1], floor_z + 48 );
    to_hi = hi - vectordot( high, u ) + 8;
    to_lo = vectordot( high, u ) - lo + 8;
    inside_frame = 0;

    for ( d = 0; d <= 48; d++ )
    {
        p = high - v * d;
        t1 = bullettrace( p, p + u * to_hi, 0, undefined );
        t2 = bullettrace( p, p - u * to_lo, 0, undefined );
        both = t1["fraction"] < 1 && t2["fraction"] < 1;

        if ( both )
            inside_frame = 1;
        else if ( inside_frame )
        {
            face = line_v - d + 0.5;
            break;
        }
    }

    // Else: off the wall just past each side of the opening, the one nearest the opening's line.
    if ( !isdefined( face ) )
    {
        sides = array( lo - 8, hi + 8 );

        for ( k = 0; k < 2; k++ )
        {
            q = base + u * ( sides[k] - vectordot( base, u ) );
            tr = bullettrace( q - v * 32, q + v * 32, 0, undefined );

            if ( tr["fraction"] <= 0.01 || tr["fraction"] >= 1 )
                continue;

            fv = vectordot( tr["position"], v );

            if ( !isdefined( face ) || fv > face )
                face = fv;
        }
    }

    if ( !isdefined( face ) )
        face = line_v - 6;

    return array( u, v, lo, hi, face, floor_z );
}

gr_frame_doors()
{
    if ( !isdefined( level.gr_frame_doors ) || !level.gr_frame_doors.size )
        return;

    wait 0.05;
    doors = [];

    for ( i = 0; i < level.gr_frame_doors.size; i++ )
    {
        d = level.gr_frame_doors[i];
        door = spawn( "script_model", d[0] );
        door.angles = ( 0, d[1] + level.gr_frame_door_turn, 0 );
        door setmodel( level.gr_frame_door_model );
        door.pc_no_move = 1;
        doors[i] = door;
    }

    level.gr_frame_door_ents = doors;  // (for the bake log)
    flag_wait( "gr_garage_ready" );

    for ( i = 0; i < doors.size; i++ )
    {
        frame = scripts\zm\bfr::gr_center_door_in_frame( doors[i], level.gr_frame_doors[i][2] );
        gr_shut_doorway( frame );
    }
}

// A thin wall standing in the frame at the door (TranZit's own 64 x 64 x 10 collision: it stands
// upright, 64 wide along its forward side and 64 high, 10 thick, centred on its origin), two high and
// across the whole opening: players can't get past it, and zombies' paths through the doorway are cut.
gr_shut_doorway( frame )
{
    u = frame[0];
    v = frame[1];
    cu = frame[2];
    cv = frame[3];
    floor_z = frame[5];
    yaw = vectortoangles( u );
    yaw = yaw[1];
    pieces = gr_doorway_panels( frame, yaw );

    // Check it's thin across the doorway: a player-sized box moved in from one side stops a few units
    // from the middle. If it stops far out, the collision stands the other way round: turned a quarter.
    wait 0.05;
    c = u * cu + v * cv;
    c = ( c[0], c[1], floor_z + 40 );
    stop = playerphysicstrace( c + v * 64, c );
    check = int( abs( vectordot( stop, v ) - cv ) );

    if ( check > 30 )
    {
        for ( i = 0; i < pieces.size; i++ )
        {
            pieces[i] connectpaths();
            pieces[i] delete();
        }

        gr_doorway_panels( frame, yaw + 90 );
    }
}

// keep_paths: players only (zombies' paths through it are left: the front door, which they vault).
// The open front door's player wall: the thin panel (10 thick) in the middle of the wall's thickness
// (a 32-thick block flush with its inside stuck out the front past the car), its zombies' paths left
// (they vault in over the sandbags, through it). Turned a quarter if it comes out the wrong way round.
gr_thin_doorway_wall( frame )
{
    u = frame[0];
    v = frame[1];
    yaw = vectortoangles( u );
    yaw = yaw[1];
    pieces = gr_doorway_panels( frame, yaw, 1 );

    wait 0.05;
    c = u * frame[2] + v * frame[3];
    c = ( c[0], c[1], frame[5] + 40 );
    stop = playerphysicstrace( c + v * 64, c );

    if ( int( abs( vectordot( stop, v ) - frame[3] ) ) > 30 )
    {
        for ( i = 0; i < pieces.size; i++ )
            pieces[i] delete();

        gr_doorway_panels( frame, yaw + 90, 1 );
    }
}

gr_doorway_panels( frame, yaw, keep_paths )
{
    u = frame[0];
    v = frame[1];
    cu = frame[2];
    cv = frame[3];
    width = frame[4];
    floor_z = frame[5];
    size = 64;

    // Across the opening and a little into each side.
    cover = width + 8;
    count = int( ( cover + size - 1 ) / size );

    if ( count < 1 )
        count = 1;

    step = 0;

    if ( count > 1 )
        step = ( cover - size ) / ( count - 1 );

    pieces = [];

    for ( i = 0; i < count; i++ )
    {
        pos_u = cu;

        if ( count > 1 )
            pos_u = cu - cover / 2 + size / 2 + step * i;

        for ( row = 0; row < 2; row++ )
        {
            c = u * pos_u + v * cv;
            c = ( c[0], c[1], floor_z + size * row + size / 2 );
            piece = spawn( "script_model", c, 1 );
            piece.angles = ( 0, yaw, 0 );
            piece setmodel( "collision_wall_64x64x10_standard" );
            piece.pc_no_move = 1;
            piece ghost();

            if ( !is_true( keep_paths ) )
                piece disconnectpaths();

            pieces[pieces.size] = piece;
        }
    }

    return pieces;
}

gr_near_any( pos, spots, dist )
{
    if ( !isdefined( spots ) )
        return 0;

    for ( i = 0; i < spots.size; i++ )
    {
        if ( distance( pos, spots[i] ) < dist )
            return 1;
    }

    return 0;
}

// The Mystery Box, with the Magic setting (the Garage's name for its power setting). Off: every box spot
// is emptied, and Fire Sale drops are left out (they'd bring it back). On: the box is at its spot
// nearest the garage, and never flies away (no teddy bear; Fire Sales then never drop either, as the
// game only drops them once the box has moved).
gr_box()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.05;

    if ( level.fr_loaded_power && !level.fr_setup_mode )
    {
        scripts\zm\bfr::gr_box_here();
        return;
    }

    if ( isdefined( level.chests ) )
    {
        for ( i = 0; i < level.chests.size; i++ )
            level.chests[i] thread maps\mp\zombies\_zm_magicbox::hide_chest();
    }

    if ( !isdefined( level.zombie_powerup_array ) )
        return;

    kept = [];

    for ( i = 0; i < level.zombie_powerup_array.size; i++ )
    {
        if ( level.zombie_powerup_array[i] != "fire_sale" )
            kept[kept.size] = level.zombie_powerup_array[i];
    }

    level.zombie_powerup_array = kept;

    if ( !isdefined( level.zombie_powerup_index ) || level.zombie_powerup_index >= kept.size )
        level.zombie_powerup_index = 0;
}

gr_capture_dt()
{
    eye = self geteye();
    trace = bullettrace( eye, eye + anglestoforward( self getplayerangles() ) * 1500, 0, self );

    if ( trace["fraction"] >= 1 || abs( trace["normal"][2] ) > 0.35 )
    {
        self iprintlnbold( "Aim at the wall the Double Tap machine should stand against" );
        return;
    }

    n = trace["normal"];
    out = vectornormalize( ( n[0], n[1], 0 ) );

    // Its back side to the wall.
    back = 1;

    if ( isdefined( level.gr_perk_back ) && level.gr_perk_back >= 0 )
        back = level.gr_perk_back;

    axis = array( 0, 180, 90, 270 );
    into = vectortoangles( out * -1 );
    yaw = int( angleclamp180( into[1] - axis[back] ) );

    if ( isdefined( level.gr_dt_preview ) )
        level.gr_dt_preview delete();

    // On the floor, flat against that wall.
    spot = scripts\zm\bfr::gr_flush_dt( trace["position"] + out * 24, yaw );
    spot = ( int( spot[0] ), int( spot[1] ), int( spot[2] ) );

    level.gr_dt_origin = spot;
    level.gr_dt_yaw = yaw;
    setdvar( "gr_dt", spot[0] + " " + spot[1] + " " + spot[2] + " " + yaw );

    level.gr_dt_preview = spawn( "script_model", spot );
    level.gr_dt_preview.angles = ( 0, yaw, 0 );
    level.gr_dt_preview setmodel( "zombie_vending_doubletap2" );
    level.gr_dt_preview notsolid();
    self iprintlnbold( "Double Tap placed: restart with Power on to use it" );
}

gr_place_inside()
{
    self endon( "disconnect" );
    wait 0.05;
    flag_wait( "zones_initialized" );
    center = scripts\zm\bfr::gr_garage_center();

    if ( !isdefined( center ) )
        return;

    // The floor below the middle, or a step to the side if something's in the way there.
    offsets = array( ( 0, 0, 0 ), ( 64, 0, 0 ), ( -64, 0, 0 ), ( 0, 64, 0 ), ( 0, -64, 0 ), ( 128, 0, 0 ), ( -128, 0, 0 ), ( 0, 128, 0 ), ( 0, -128, 0 ) );

    for ( i = 0; i < offsets.size; i++ )
    {
        start = center + offsets[i];
        end = start - ( 0, 0, 600 );
        pos = playerphysicstrace( start, end );

        // Stuck in something at the start, or no floor below.
        if ( distance( pos, start ) < 1 || distance( pos, end ) < 1 )
            continue;

        self setorigin( pos + ( 0, 0, 1 ) );
        self scripts\zm\bfr::fr_enable_my_zone();
        return;
    }
}

// Setup mode's two lines for the garage: the grenades and the Double Tap machine.
gr_info_rows()
{
    rows = [];

    if ( isdefined( level.cs_nade_origin ) )
        rows[0] = "level." + scripts\zm\bfr::cs_dv( "nade_origin" ) + " = " + scripts\zm\bfr::fr_vec_text( level.cs_nade_origin ) + ";  level." + scripts\zm\bfr::cs_dv( "nade_yaw" ) + " = " + int( level.cs_nade_yaw ) + ";";
    else
        rows[0] = "grenades: not set (Crouch + Use)";

    // Zone A: whether the bathroom's door to the outside was found (and kept shut).
    if ( isdefined( level.gr_bath_door_text ) )
        rows[0] = rows[0] + "     " + level.gr_bath_door_text;

    // Zone B: where the front door's sandbags went.
    if ( isdefined( level.gr_barrier_text ) )
        rows[0] = rows[0] + "     " + level.gr_barrier_text;

    if ( isdefined( level.gr_dt_origin ) )
        rows[1] = "level.gr_dt_origin = " + scripts\zm\bfr::fr_vec_text( level.gr_dt_origin ) + ";  level.gr_dt_yaw = " + int( level.gr_dt_yaw ) + ";   ^3// goes in gr_main()^7";
    else
        rows[1] = "Double Tap: not set (Prone + Use)";

    // The ground spawns by the Olympia zombies come from (once worked out).
    if ( isdefined( level.gr_spawn_spots ) && isdefined( level.gr_left_out ) )
    {
        spots = level.gr_spawn_spots;
        own = level.zones["zone_gar"].spawn_locations;
        text = "";

        for ( i = 0; i < spots.size; i++ )
        {
            if ( isdefined( own ) && isinarray( own, spots[i] ) )
                continue;

            text = text + "  " + scripts\zm\bfr::fr_vec_text( spots[i].origin );
        }

        if ( text == "" )
            text = "  none";

        rows[1] = rows[1] + "     Ground spawns:" + text;

        if ( level.gr_left_out.size > 0 )
        {
            rows[1] = rows[1] + "     Left out:";

            for ( i = 0; i < level.gr_left_out.size; i++ )
                rows[1] = rows[1] + "  " + scripts\zm\bfr::fr_vec_text( level.gr_left_out[i] );
        }
    }

    if ( rows[1].size > 245 )
        rows[1] = getsubstr( rows[1], 0, 245 );

    return rows;
}
