// BFR: Nuketown's rooms: the Yellow House and the Green House (id "driveway"). Its own script, moved
// out of BFR.gsc (2026-12-04) as that was at the game's limit for text and names in one script. The
// code is as it was there. BFR.gsc's fr_register_challenges still registers the room and reaches
// nk_init, nk_main and dw_init with getfunction; this script calls BFR's shared functions by their
// full path (scripts\zm\bfr::...). No main() or init() here: everything runs from the room's init_func
// / main_func, as before.
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\gametypes_zm\_hud_util;

// ==================================================================
//  YELLOW HOUSE  (Nuketown)
//    The yellow house (the game's "openhouse2"). No zone: downstairs only (the stairs stay blocked, as
//    the game has them), 1500 points. Whole House: downstairs and upstairs, the stairs open, 1750 points.
//    Upstairs, zombies only come in through the hop-over at the top of the stairs and the big window
//    by the M14: none from behind the door upstairs, and the door out to the deck stays shut. The front
//    and back doors stay shut. Player 1 starts by the Remington; the M16 wall-buy sells an M14 instead.
//    No perk machines, no Mystery Box. 100 health, power-ups on, free Quick Revive in solo. Uses the
//    Candy Shop's setup mode.
// ==================================================================

// Load-time, both Nuketown rooms: Nuketown's perk machines and Pack-a-Punch never come down
// (nk_no_perks). With the Magic setting on, Double Tap stands at the room's spot instead, on from the
// start. (The map's own functions are looked up by name: they only exist on this map.)
nk_main()
{
    // Double Tap (Magic) stands at one of Nuketown's perk spots (the props a perk lands in place of):
    // the one nearest each room's point, which goes when it comes. A line pasted here (Prone + Use in
    // setup mode: against the wall you aim at) puts it there instead.
    level.nk_dt_near = ( 573, 154, 138 );   // Yellow House: upstairs by the M14
    level.dw_dt_near = ( -608, 229, 0 );    // Driveway: the garage (its M14)
    level.nk_dt_reach = 600;                // a perk spot further than this from the point isn't used
    level.nk_dt_flush = 1;                  // Yellow House: Double Tap at its perk spot pushed back flush against the wall
    level.dw_dt_flush = 1;                  // Driveway: the same, in the garage

    // (Every climb through dn_dotraverse: the Green House's cut climbs and its garage hole; the Yellow
    // House's cut climbs onto the balcony by the M14, v1.192: level.dw_cut_climbs, dw_climb_cut.)
    if ( level.fr_ch.id == "driveway" || level.fr_ch.id == "yellowhouse" )
        replacefunc( getfunction( "maps/mp/animscripts/traverse/zm_shared", "dotraverse" ), scripts\zm\bfr::dn_dotraverse );
    // ---- Paste the Double Tap lines from setup mode here ----
    level.nk_dt_origin = undefined;  level.nk_dt_yaw = 0;  // Yellow House
    level.dw_dt_origin = ( -894, 44, -55 );  level.dw_dt_yaw = 160;  // Driveway: in the garage, facing out (set facing 70 before setup mode turned it right)
    level.dw_a_dt_origin = undefined;  level.dw_a_dt_yaw = 0;  // Driveway's Zone A (the green house): none until set
    // ===========================================================

    // Setup mode's spots from before the Driveway had its own lines (it was set up in the Yellow
    // House's setup mode) are cleared once, so each room starts from its own lines.
    nk_clear_old_session();

    // This room's Double Tap: its lines, or a spot set in setup mode this session.
    level.nk_dt_prefix = "nk";

    if ( level.fr_ch.id == "driveway" )
    {
        level.nk_dt_prefix = "dw";
        level.nk_room_dt_origin = level.dw_dt_origin;
        level.nk_room_dt_yaw = level.dw_dt_yaw;
        level.nk_room_dt_near = level.dw_dt_near;

        // (The zone isn't set yet this early: read as fr_init will.)
        zone = scripts\zm\bfr::fr_ch_value( level.fr_ch, "zone" );

        if ( getdvar( "fr_reset_zone" ) != "" )
            zone = int( getdvar( "fr_reset_zone" ) );

        // Zone A (the green house): its own spot, set in its setup mode (the garage's is out of reach),
        // and no perk spot of the map's (none is in the green house).
        if ( zone == 1 )
        {
            level.nk_dt_prefix = "dw_a";
            level.nk_room_dt_origin = level.dw_a_dt_origin;
            level.nk_room_dt_yaw = level.dw_a_dt_yaw;
            level.nk_room_dt_near = undefined;
        }
        level.gr_perk_back = 2;     // its back (its left side) goes against the wall behind it (gr_flush_dt), not the nearest one
        level.nk_dt_back_more = 5;  // and this much further back (nk_dt_flush_spot)

        // The spot as set in setup mode before it was turned (above): dropped from this session.
        captured = scripts\zm\bfr::fr_parse_dvar( "dw_dt" );

        if ( isdefined( captured ) && distance( captured.origin, ( -894, 44, -55 ) ) < 4 && captured.yaw == 70 )
            setdvar( "dw_dt", "" );
    }
    else
    {
        level.nk_room_dt_origin = level.nk_dt_origin;
        level.nk_room_dt_yaw = level.nk_dt_yaw;
        level.nk_room_dt_near = level.nk_dt_near;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( level.nk_dt_prefix + "_dt" );

    if ( isdefined( captured ) )
    {
        level.nk_room_dt_origin = captured.origin;
        level.nk_room_dt_yaw = captured.yaw;
    }


    level.nk_fn = [];
    level.nk_fn["perks_from_the_sky"] = getfunction( "maps/mp/zm_nuked_perks", "perks_from_the_sky" );
    level.nk_fn["turn_perks_on"] = getfunction( "maps/mp/zm_nuked_perks", "turn_perks_on" );

    if ( isdefined( level.nk_fn["perks_from_the_sky"] ) )
        replacefunc( level.nk_fn["perks_from_the_sky"], ::nk_no_perks );

    level.nk_fn["perk_spawn"] = maps\mp\zombies\_zm_perks::perk_machine_spawn_init;
    replacefunc( level.nk_fn["perk_spawn"], ::nk_perk_machine_spawn_init );

    // Mannequins Nuketown always keeps (it keeps 28 at random), and ones it never has: the one nearest
    // each of these spots (within 250). Driveway: none kept; the one by the road (where wall 2 was) gone.
    level.nk_kept_mannequins = [];
    level.nk_gone_mannequins = [];

    if ( level.fr_ch.id == "driveway" )
        level.nk_gone_mannequins = array( ( -172, -418, -62 ) );

    level.nk_fn["mannequin_init"] = getfunction( "maps/mp/zm_nuked", "nuked_mannequin_init" );

    if ( isdefined( level.nk_fn["mannequin_init"] ) && level.nk_kept_mannequins.size + level.nk_gone_mannequins.size > 0 )
        replacefunc( level.nk_fn["mannequin_init"], ::nk_mannequin_init );
}

// The mannequin nearest each spot (within 250).
nk_mannequins_near( mannequins, spots )
{
    list = [];

    for ( k = 0; k < spots.size; k++ )
    {
        best = undefined;
        best_d = 250;

        for ( i = 0; i < mannequins.size; i++ )
        {
            d = distance( mannequins[i].origin, spots[k] );

            if ( d < best_d )
            {
                best = mannequins[i];
                best_d = d;
            }
        }

        if ( isdefined( best ) && !isinarray( list, best ) )
            list[list.size] = best;
    }

    return list;
}

// Copy of Nuketown's nuked_mannequin_init() (keeps 28 of its mannequins at random, the rest taken out
// as the map loads). The only changes: the mannequins nearest level.nk_kept_mannequins are never among
// the ones taken out, and the ones nearest level.nk_gone_mannequins always are.
nk_mannequin_init()
{
    keep_count = 28;
    level.mannequin_count = 0;
    destructibles = getentarray( "destructible", "targetname" );
    mannequins = [];

    for ( i = 0; i < destructibles.size; i++ )
    {
        if ( isdefined( destructibles[i].destructibledef ) && issubstr( destructibles[i].destructibledef, "male" ) )
        {
            mannequins[mannequins.size] = destructibles[i];
            level.mannequin_count++;
        }
    }

    if ( mannequins.size <= 0 )
        return;

    remove_count = mannequins.size - keep_count;

    if ( remove_count < 0 )
        remove_count = 0;

    // The kept ones and the gone ones: the nearest each spot.
    kept = nk_mannequins_near( mannequins, level.nk_kept_mannequins );
    gone = nk_mannequins_near( mannequins, level.nk_gone_mannequins );

    for ( i = 0; i < gone.size; i++ )
    {
        if ( isdefined( gone[i].target ) )
        {
            collision = getent( gone[i].target, "targetname" );

            if ( isdefined( collision ) )
                collision delete();
        }

        gone[i] delete();
        level.mannequin_count--;
        remove_count--;
    }

    pool = [];

    for ( i = 0; i < mannequins.size; i++ )
    {
        if ( isdefined( mannequins[i] ) && !isinarray( kept, mannequins[i] ) && !isinarray( gone, mannequins[i] ) )
            pool[pool.size] = mannequins[i];
    }

    pool = array_randomize( pool );

    for ( i = 0; i < remove_count && i < pool.size; i++ )
    {
        if ( isdefined( pool[i].target ) )
        {
            collision = getent( pool[i].target, "targetname" );

            if ( isdefined( collision ) )
                collision delete();
        }

        pool[i] delete();
        level.mannequin_count--;
    }

    level waittill( "prematch_over" );
    level.mannequin_time = gettime();
}

// Once per game session: the setup-mode spots saved before this version (the Driveway was set up in
// the Yellow House's setup mode, so its spawns, M14 and walls were saved as the Yellow House's).
nk_clear_old_session()
{
    if ( getdvar( "nk_baked" ) == "1" )
        return;

    names = array( "nk_wall", "nk_olympia", "nk_dt", "nk_up_windows" );
    sfxs = array( "_z0", "_z1" );

    for ( z = 0; z < sfxs.size; z++ )
    {
        sfx = sfxs[z];
        more = array( "nk_barriers" + sfx, "nk_zombie_walls" + sfx, "pc_spawn_nk" + sfx, "pc_spawn2_nk" + sfx, "pc_spawn3_nk" + sfx, "pc_spawn4_nk" + sfx, "pc_copies_nk" + sfx, "pc_moves_nk" + sfx );

        for ( i = 0; i < more.size; i++ )
            names[names.size] = more[i];
    }

    for ( i = 0; i < names.size; i++ )
        setdvar( names[i], "" );

    setdvar( "nk_baked", "1" );
}

// In place of the game's perk_machine_spawn_init(), as the map loads: with Magic on (and not in a zone
// without it), Nuketown's Double Tap is built at this room's spot instead of the spot it would have
// dropped onto: the perk spot nearest the room's point, as a perk lands there (its prop goes:
// nk_dt_on), or a spot set in setup mode (on the floor, its back to the wall).
nk_perk_machine_spawn_init()
{
    disabledetouronce( level.nk_fn["perk_spawn"] );

    power = scripts\zm\bfr::fr_ch_value( level.fr_ch, "power" );
    zone = scripts\zm\bfr::fr_ch_value( level.fr_ch, "zone" );

    if ( scripts\zm\bfr::fr_zone_no_power( level.fr_ch, zone ) )
        power = 0;

    level.nk_dt_spot = nk_perk_spot_near( level.nk_room_dt_near );

    if ( !isdefined( level.nk_room_dt_origin ) && isdefined( level.nk_dt_spot ) )
    {
        level.nk_room_dt_origin = level.nk_dt_spot.origin;
        level.nk_room_dt_yaw = level.nk_dt_spot.angles[1];
        level.nk_dt_at_spot = 1;
    }

    if ( power && isdefined( level.nk_room_dt_origin ) )
    {
        name = "zm_perk_machine";

        if ( isdefined( level.override_perk_targetname ) )
            name = level.override_perk_targetname;

        structs = getstructarray( name, "targetname" );

        for ( i = 0; i < structs.size; i++ )
        {
            if ( !isdefined( structs[i].script_noteworthy ) || structs[i].script_noteworthy != "specialty_rof" )
                continue;

            if ( is_true( level.nk_dt_at_spot ) )
            {
                structs[i].origin = level.nk_dt_spot.origin;
                structs[i].angles = level.nk_dt_spot.angles;

                if ( ( level.fr_ch.id == "yellowhouse" && is_true( level.nk_dt_flush ) ) || ( level.fr_ch.id == "driveway" && is_true( level.dw_dt_flush ) ) )
                {
                    structs[i].origin = scripts\zm\bfr::gr_flush_dt( level.nk_dt_spot.origin, level.nk_dt_spot.angles[1], level.nk_dt_spot.blocker );
                    level.nk_room_dt_origin = structs[i].origin;
                }
            }
            else
            {
                structs[i].origin = nk_dt_flush_spot( level.nk_room_dt_origin, level.nk_room_dt_yaw );
                structs[i].angles = ( 0, level.nk_room_dt_yaw, 0 );
            }

            level.nk_dt_live = 1;
        }
    }

    [[ level.nk_fn["perk_spawn"] ]]();
}

// The Double Tap machine at a spot: on the floor, its back flat against the wall (gr_flush_dt), then
// level.nk_dt_back_more further back (as the game measures it, it reaches past what you see: Nuketown
// itself sets its Double Tap 20 further back when it lands). The machine faces out of its right side
// (its yaw less 90): its back is its left (level.gr_perk_back 2).
nk_dt_flush_spot( origin, yaw )
{
    spot = scripts\zm\bfr::gr_flush_dt( origin, yaw );

    if ( isdefined( level.nk_dt_back_more ) && isdefined( level.gr_perk_back ) && level.gr_perk_back == 2 )
        spot = spot - anglestoright( ( 0, yaw, 0 ) ) * level.nk_dt_back_more;

    return spot;
}

// In place of Nuketown's perks_from_the_sky(): the power comes on as usual, and every perk machine and
// Pack-a-Punch is lifted out of sight with its trigger off, the way the game starts them, but none is
// ever brought down. Double Tap with Magic on stays at the room's spot and comes on.
nk_no_perks()
{
    if ( isdefined( level.nk_fn["turn_perks_on"] ) )
        level thread [[ level.nk_fn["turn_perks_on"] ]]();

    names = array( "vending_revive", "vending_doubletap", "vending_sleight", "vending_jugg" );

    foreach ( name in names )
    {
        if ( name == "vending_doubletap" && is_true( level.nk_dt_live ) )
            level thread nk_dt_on( getent( name, "targetname" ) );
        else
            nk_perk_away( getent( name, "targetname" ), getent( name, "target" ) );
    }

    pap = getent( "specialty_weapupgrade", "script_noteworthy" );

    if ( isdefined( pap ) && isdefined( pap.target ) )
        nk_perk_away( getent( pap.target, "targetname" ), pap );
}

// Nuketown's perk spot (where a perk lands, a prop standing there until then) nearest a point, within
// level.nk_dt_reach: a struct with its spot, facing and prop (.blocker). Undefined if none is that close.
nk_perk_spot_near( pos )
{
    if ( !isdefined( pos ) )
        return undefined;

    marks = getstructarray( "zm_random_machine", "script_noteworthy" );
    solo = getstructarray( "solo_revive", "targetname" );

    for ( i = 0; i < solo.size; i++ )
        marks[marks.size] = solo[i];

    best = undefined;
    best_d = level.nk_dt_reach;

    for ( i = 0; i < marks.size; i++ )
    {
        if ( !isdefined( marks[i].target ) )
            continue;

        land = getstruct( marks[i].target, "targetname" );

        if ( !isdefined( land ) || !isdefined( land.origin ) )
            continue;

        d = distance( land.origin, pos );

        if ( d < best_d )
        {
            best = land;
            best_d = d;
        }
    }

    if ( !isdefined( best ) )
        return undefined;

    spot = spawnstruct();
    spot.origin = best.origin;
    spot.angles = ( 0, 0, 0 );

    if ( isdefined( best.angles ) )
        spot.angles = best.angles;

    if ( isdefined( best.target ) )
        spot.blocker = getent( best.target, "targetname" );

    return spot;
}

// Double Tap comes on, the way a perk that's landed does (its spot's prop goes, its light and jingle).
nk_dt_on( machine )
{
    scripts\zm\bfr::fr_wait_setup();
    wait 1;

    if ( !isdefined( machine ) )
        return;

    if ( is_true( level.nk_dt_at_spot ) && isdefined( level.nk_dt_spot.blocker ) )
        level.nk_dt_spot.blocker delete();

    if ( isdefined( machine.turn_on_notify ) )
        machine notify( machine.turn_on_notify );

    level notify( "doubletap_on" );
    machine maps\mp\zombies\_zm_perks::perk_fx( undefined, 1 );
    machine thread maps\mp\zombies\_zm_perks::perk_fx( "doubletap_light" );
}

// Setup mode, Prone + Use (both Nuketown rooms): Double Tap against the wall you aim at, shown where it
// will stand (restart with Magic on to use it). Again at the same spot: turned a quarter.
nk_capture_dt()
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
    into = vectortoangles( out * -1 );

    // Facing out of that wall: the machine faces out of its right side (its yaw less 90), its back (its
    // left) to the wall.
    yaw = int( angleclamp180( into[1] - 90 ) );
    spot = nk_dt_flush_spot( trace["position"] + out * 24, yaw );

    // The same spot again: a quarter turn from the last.
    if ( isdefined( level.nk_room_dt_origin ) && distance2d( spot, level.nk_room_dt_origin ) < 48 )
    {
        yaw = int( angleclamp180( level.nk_room_dt_yaw + 90 ) );
        spot = nk_dt_flush_spot( level.nk_room_dt_origin, yaw );
    }

    spot = ( int( spot[0] ), int( spot[1] ), int( spot[2] ) );
    level.nk_room_dt_origin = spot;
    level.nk_room_dt_yaw = yaw;
    level.nk_dt_at_spot = 0;
    setdvar( level.nk_dt_prefix + "_dt", spot[0] + " " + spot[1] + " " + spot[2] + " " + yaw );

    if ( isdefined( level.nk_dt_preview ) )
        level.nk_dt_preview delete();

    level.nk_dt_preview = spawn( "script_model", spot );
    level.nk_dt_preview.angles = ( 0, yaw, 0 );
    level.nk_dt_preview setmodel( "zombie_vending_doubletap2" );
    level.nk_dt_preview notsolid();
    self iprintlnbold( "Double Tap placed (again here to turn it): restart with Magic on to use it" );
}

// The Double Tap line for setup mode.
nk_dt_text()
{
    p = level.nk_dt_prefix;

    if ( !isdefined( level.nk_room_dt_origin ) )
        return "Double Tap: no perk spot near (Prone + Use to set one)";

    if ( is_true( level.nk_dt_at_spot ) )
        return "Double Tap: at the perk spot at " + scripts\zm\bfr::fr_vec_text( level.nk_room_dt_origin );

    return "level." + p + "_dt_origin = " + scripts\zm\bfr::fr_vec_text( level.nk_room_dt_origin ) + ";  level." + p + "_dt_yaw = " + int( level.nk_room_dt_yaw ) + ";";
}

nk_perk_away( machine, trig )
{
    if ( isdefined( machine ) )
    {
        machine.original_pos = machine.origin;
        machine.original_angles = machine.angles;
        machine moveto( machine.origin + ( 0, 0, 8000 ), 5, 0.001, 0.001 );
    }

    if ( isdefined( trig ) )
        trig trigger_off();
}

nk_init()
{
    // ============================ YELLOW HOUSE SETTINGS ============================
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo (there are no perk machines)
    level.fr_no_boss_rounds = 1;     // 1 = no boss rounds (Nuketown has none anyway)
    level.fr_no_permaperks  = 1;     // 1 = no permaperks at all during the run (and none earned mid-run)
    level.nk_upstairs_z     = 20;    // above this height is upstairs (the floors are at -57 and 80)
    level.nk_own_spawns     = 0;     // 0 = the game's own zombie spawns; 1 = only the spots picked here (nk_spawn_filter)
    level.nk_spawn_reach    = 500;   // zombies only rise this close to their window (so they get there quickly)...
    level.nk_spawn_min      = 2;     // ...but every window keeps at least its nearest this many spawn spots
    level.nk_box_near       = ( 800, 400, -55 );  // Magic: the Mystery Box at its spot nearest here (the house)

    // Start points (fr_room_points_setup: one of each kind): the game's own Remington downstairs, 1500.
    // Whole House (zone 1): one gun (the Remington's 1500 covers the M14) and grenades, 1750; Magic adds
    // Double Tap's 2000 and the box's 950 (fr_starting_points). No zone: downstairs only (no Magic), so
    // the M14 and the grenades upstairs are out of reach: 1500.
    level.nk_downstairs = level.fr_zone == 0;
    level.fr_room_map_buys = array( "870mcs_zm" );

    if ( level.nk_downstairs )
        level.fr_buys_skip = array( "main", "nades" );

    // ---- Paste the lines from setup mode here ----
    // The M14: where the M16 hangs (upstairs, by the big window).
    level.nk_wall_origin = ( 573, 154, 138 );  level.nk_wall_yaw = 285;
    // Grenades wall-buy (Crouch + Use in setup mode): upstairs.
    level.nk_nade_origin = ( 789, 403, 142 );  level.nk_nade_yaw = -165;
    // An Olympia (Stand + Melee in setup mode): none unless set here.
    level.nk_olympia_origin = undefined;
    level.nk_olympia_yaw    = 0;
    // One spawn per player. Player 1 always gets the one nearest the Remington (nk_remington_spawn); the
    // rest are shuffled each game. Unset ones stand next to the others.
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.pc_spawn_origins[0] = ( 682, 665, -55 );   level.pc_spawn_yaws[0] = 333;
    level.pc_spawn_origins[1] = ( 646, 283, -55 );   level.pc_spawn_yaws[1] = 333;
    level.pc_spawn_origins[2] = ( 1127, 187, -55 );  level.pc_spawn_yaws[2] = 140;
    level.pc_spawn_origins[3] = ( 1138, 162, 80 );   level.pc_spawn_yaws[3] = 194;  // upstairs
    // Solid player walls: each is a straight wall between two floor points; zombies pass through, players can't.
    level.tb_barriers = [];
    level.tb_barriers[0] = array( ( 592, 25, 110 ), ( 576, 84, 110 ) );     // the big window by the M14: no hopping out
    level.tb_barriers[1] = array( ( 1179, 216, 77 ), ( 1063, 507, -57 ) );  // the doorway with the moved door
    level.tb_barriers[2] = array( ( 584, 87, -58 ), ( 568, 141, -60 ) );    // the open front door: players stay in, zombies come through
    level.cs_zombie_walls  = [];
    // Moved objects: original spot, new spot, facing (then tilt: pitch, roll).
    level.pc_moves = [];
    level.pc_copies        = [];
    // The door upstairs: a copy of the door at the bottom of the stairs, as: that door's spot, the
    // copy's spot, its facing. Centered in its frame, and zombies can't pass it (nk_center_door).
    level.nk_door_copy = array( ( 1149, 233, -57 ), ( 1141, 275, 78 ), 15 );
    // The front door (by the Remington, from the cul-de-sac) opens, as if bought: zombies come in
    // through it too.
    level.nk_open_door_flag = "culdesac_2_openhouse2_f1";
    level.nk_open_door_gone = 1;  // and the door itself (and its collision) taken away once it's open
    // The M14 hangs on a board over the M16's chalk (as the Green House's do: dw_replace_wallbuy), its own
    // chalk this far off the board's face.
    level.nk_m14_on_board = 1;
    level.dw_board = array( "p6_zm_wallbuy_board_01", 0, 0 );
    level.dw_board_sink = 2;
    level.dw_chalk_off = 1;
    // A white picket fence across it (wall 2's line, the Driveway's fence code: dw_build_fences), and
    // zombies coming in vault it (dw_vault_watch).
    level.dw_fences = [];
    level.dw_fences[0] = array( level.tb_barriers[2], array( "p6_zm_white_fence_6_01", "p6_zm_white_fence_6_02" ), 0, 0, 0, 0, 0, 0, 0 );
    level.dw_open_walls = array( level.tb_barriers[2] );
    // Both are put in the doorway's frame as it's measured in the game (nk_front_door_fence): the fence
    // centred in it and lowered this far, and the invisible wall thin (players only) with its face flush
    // with the house's inside wall, so you never get into the doorway.
    level.nk_fence_lower = 20;
    level.dw_vault_from = 50;  // zombies start the vault this far out from the fence (the Driveway's: 30)
    level.dw_vault_centre = 1; // and walk to its middle first (dw_vault_goal), vaulting only from there
    level.dw_vault_one = 1;    // and all with the one take that lands them furthest in (dw_vault_take)
    level.cs_thin_wall_list = array( level.tb_barriers[2] );
    level.cs_removed_walls = [];
    // Mannequins taken out for good, by the spot each stands on (Prone + ADS + Use at one in setup
    // mode). Nuketown keeps 28 of its mannequins at random each game: these never show up.
    level.nk_removed_mannequins = [];
    level.nk_removed_mannequins[0] = ( 1058, 387, -57 );  // in front of the sink
    level.nk_removed_mannequins[1] = ( 1062, 390, 79 );   // upstairs, above it
    // Upstairs, zombies only come in through these windows (a spot by each). The hop-over at the top of
    // the stairs is added from the stairs (nk_stairs_window). Prone + Use at a window in setup mode
    // lets zombies in there or not (then these lines are replaced by the ones it shows).
    level.nk_upstairs_windows = [];
    level.nk_upstairs_windows[0] = ( 584, 54, 110 );  // the big window by the M14 (wall 0's middle)

    // ---- Zones: picked in the menu (the top of Challenge). Each starts from the lines above. ----
    // The house's game areas. No zone: downstairs only, the downstairs spawns. Whole House: both floors.
    level.nk_room_zones = array( "openhouse2_f1_zone", "openhouse2_f2_zone" );

    if ( level.nk_downstairs )
    {
        level.nk_room_zones = array( "openhouse2_f1_zone" );
        nk_keep_downstairs_spawns();
    }
    else
    {
        // Whole House: no zombies in from the balcony by the M14 (the user, v1.192). Its only ways up are
        // these two jumps from the ground (zm_jump_up_127, measured: from the north end and from beside
        // the window); a zombie that starts one is sent again from another spot (dw_climb_cut).
        level.dw_cut_climbs = array( ( 488, 312, -57 ), ( 472.91, 116.78, -57.99 ) );
    }
    // ==============================================================================

    // The Remington (in the room's areas): player 1 starts at the spawn nearest it, or in front of it
    // with no spawn set.
    remington = nk_remington_spawn( level.nk_room_zones );

    if ( isdefined( remington ) )
    {
        level.nk_remington_at = remington.wall;

        if ( !isdefined( level.pc_spawn_origins[0] ) )
        {
            level.pc_spawn_origins[0] = remington.origin;
            level.pc_spawn_yaws[0] = remington.yaw;
        }
    }

    // The Candy Shop's setup mode, with this room's names.
    level.cs_prefix = "nk";
    level.cs_setup_title = "YELLOW HOUSE SETUP MODE";
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;

    // Setup mode saves this session's spots in dvars (each zone keeps its own spawns and walls).
    sfx = "_z" + level.fr_zone;
    level.pc_dvar_suffix = "_nk" + sfx;
    level.fr_barrier_dvar = "nk_barriers" + sfx;
    level.cs_zombie_dvar = "nk_zombie_walls" + sfx;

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

    captured = scripts\zm\bfr::fr_parse_dvar( "nk_wall" );

    if ( isdefined( captured ) )
    {
        level.nk_wall_origin = captured.origin;
        level.nk_wall_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "nk_nades" );

    if ( isdefined( captured ) )
    {
        level.nk_nade_origin = captured.origin;
        level.nk_nade_yaw = captured.yaw;
    }

    // Grenades: the map's own frag grenades, with Semtex's outline (there's no frag outline), as in the
    // Green House. With them to buy, the default start round goes up with more players (fr_auto_round):
    // not downstairs only, where they're out of reach upstairs.
    level.cs_nade_weapon = "frag_grenade_zm";
    level.cs_nade_chalk  = "sticky_grenade_zm";
    level.cs_nade_reach  = 96;
    level.cs_nade_origin = level.nk_nade_origin;
    level.cs_nade_yaw    = level.nk_nade_yaw;
    level.fr_has_grenades = isdefined( level.cs_nade_origin ) && !level.nk_downstairs;
    scripts\zm\bfr::fr_precache_wall_weapon( level.cs_nade_weapon );

    // (An Olympia set in setup mode is ignored: it was only ever placed by accident. Cleared from this
    // session too.)
    setdvar( "nk_olympia", "" );

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.fr_barrier_dvar ) );

    if ( isdefined( captured_walls ) )
        level.tb_barriers = captured_walls;

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.cs_zombie_dvar ) );

    if ( isdefined( captured_walls ) )
        level.cs_zombie_walls = captured_walls;

    captured_copies = scripts\zm\bfr::pc_parse_copies( getdvar( scripts\zm\bfr::pc_dvar( "pc_copies" ) ) );

    if ( isdefined( captured_copies ) )
        level.pc_copies = captured_copies;

    nk_add_door_copy();

    for ( i = 0; i < level.pc_copies.size; i++ )
        precachemodel( level.pc_copies[i][0] );

    captured_moves = scripts\zm\bfr::pc_parse_moves( getdvar( scripts\zm\bfr::pc_dvar( "pc_moves" ) ) );

    if ( isdefined( captured_moves ) )
        level.pc_moves = captured_moves;

    // The door downstairs stays where it is: a move of it (made in setup mode by mistake) is dropped,
    // from this session's saved moves too.
    nk_drop_door_moves( isdefined( captured_moves ) );

    // Mannequins taken out in setup mode are saved with the First Rooms settings (not just this
    // session), so they stay out until they're put back there.
    level.nk_mannequin_key = "nk_mannequins";
    level.nk_pasted_mannequins = level.nk_removed_mannequins;
    level.nk_saved_mannequins = nk_parse_points( scripts\zm\bfr::fr_get( level.nk_mannequin_key ) );

    for ( i = 0; i < level.nk_saved_mannequins.size; i++ )
    {
        if ( scripts\zm\bfr::nk_spot_listed( level.nk_saved_mannequins[i], level.nk_removed_mannequins, 24 ) < 0 )
            level.nk_removed_mannequins[level.nk_removed_mannequins.size] = level.nk_saved_mannequins[i];
    }

    // Upstairs windows set this session (Prone + Use) replace the lines above, the stairs' one included.
    captured = getdvar( "nk_up_windows" );

    if ( captured != "" )
    {
        level.nk_upstairs_windows = nk_parse_points( captured );
        level.nk_windows_set = 1;
    }

    level.nk_entry_version = 0;  // goes up when the windows change (spawn spots are worked out again)
    level.nk_dbg_recycled = 0;   // zombies taken out outside the house (nk_outside_watch), for nk_debug

    // Player 1: the spawn nearest the Remington.
    if ( isdefined( remington ) )
        level.pc_spawn_first = nk_nearest_spawn( remington.origin );

    // A spot set for the M14 or an Olympia: the core script / nk_swap_wallbuy put them there.
    level.fr_wall_origin = level.nk_wall_origin;
    level.fr_wall_yaw = level.nk_wall_yaw;
    level.cs_olympia_origin = level.nk_olympia_origin;
    level.cs_olympia_yaw = level.nk_olympia_yaw;
    level.fr_spawn_origin = level.pc_spawn_origins[0];
    level.fr_spawn_yaw = level.pc_spawn_yaws[0];
    level.cs_info_func = ::nk_info_rows;

    level.tb_walls_from_floor = 1;
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();

    // Zombies come in through the house's windows (nk_spawn_filter); power-ups only from kills in the
    // house. Run-off spots (solo, downed): the spawns, the wall-buys and inside the windows.
    level.pc_zones = level.nk_room_zones;
    level.fr_drop_area_func = scripts\zm\bfr::nk_in_room;
    level.pc_flee_spots = [];

    // Setup mode until player 1's spawn is set (no Remington found in the house), or "set nk_setup 1".
    level.fr_setup_mode = !isdefined( level.fr_spawn_origin ) || getdvar( "nk_setup" ) == "1";
    level.fr_spawn_func = scripts\zm\bfr::cs_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;
    level.cs_door_func = ::nk_aim_mannequin;

    // Prone + Use: Double Tap where you aim (Magic); with the spots picked here, an upstairs window
    // instead (zombies in / out).
    level.cs_dt_func = ::nk_capture_dt;
    level.cs_controls = nk_keys_pre() + "Prone + Use = Double Tap where you aim     Prone + ADS + Use = take out a mannequin";

    if ( level.nk_own_spawns )
    {
        level.cs_dt_func = ::nk_toggle_window;
        level.cs_controls = nk_keys_pre() + "Prone + Use = upstairs window: zombies in / out     Prone + ADS + Use = take out a mannequin";
    }

    // The moved door's thin wall (nk_center_door adds it).
    level.cs_thin_walls = [];

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );
    precachemodel( "collision_wall_64x64x10_standard" );
    precachemodel( "collision_player_wall_64x64x10" );

    for ( i = 0; i < level.dw_fences.size; i++ )
    {
        for ( k = 0; k < level.dw_fences[i][1].size; k++ )
            precachemodel( level.dw_fences[i][1][k] );
    }
    scripts\zm\bfr::fr_precache_wall_weapon( "rottweil72_zm" );

    level thread nk_remove_mannequins();
    level thread nk_center_door();
    level thread scripts\zm\bfr::cs_build_thin_walls();     // not in setup mode
    dw_board_sizes();
    precachemodel( level.dw_board[0] );
    level thread nk_swap_wallbuy();
    level thread scripts\zm\bfr::cd_spawn_grenades();       // (once set: Crouch + Use in setup mode)
    level thread nk_open_house();
    level thread nk_open_bottom_door();
    level thread nk_spawn_filter();
    level thread nk_outside_watch();
    level thread nk_no_box();
    level.dw_middle = scripts\zm\bfr::dw_spawns_middle();   // (inside the house: the fence's and the vault's "in")
    level thread nk_front_door_fence();
    level thread scripts\zm\bfr::dw_vault_watch();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_moves();
    level thread scripts\zm\bfr::pc_apply_copies();
    flag_set( "fr_challenge_ready" );
}

// Player 1's spawn: on the floor a little out from the Remington wall-buy that hangs inside the house's
// areas (zones), facing it. With more than one, the nearest the middle of the house. Undefined if
// there's none. (Run while the map loads: from the map's own wall-buy spots.)
nk_remington_spawn( zones )
{
    vols = [];

    for ( z = 0; z < zones.size; z++ )
    {
        ents = getentarray( zones[z], "targetname" );

        for ( i = 0; i < ents.size; i++ )
        {
            if ( isdefined( ents[i].classname ) && ents[i].classname == "info_volume" )
                vols[vols.size] = ents[i];
        }
    }

    if ( vols.size == 0 )
        return undefined;

    middle = vols[0].origin;
    probe = spawn( "script_origin", middle );
    structs = getstructarray( "weapon_upgrade", "targetname" );
    best = undefined;
    best_d = 0;

    for ( i = 0; i < structs.size; i++ )
    {
        s = structs[i];

        if ( !isdefined( s.zombie_weapon_upgrade ) || s.zombie_weapon_upgrade != "870mcs_zm" )
            continue;

        wall = scripts\zm\bfr::dn_wallbuy_spot( s );

        // Out from the wall: the game's side first, then the other (a wall-buy on a wall inside the
        // house has the house on both).
        for ( side = 1; side >= -1; side = side - 2 )
        {
            p = wall.origin + anglestoforward( ( 0, wall.yaw + 90 * side, 0 ) ) * 44;
            probe.origin = p;

            if ( !nk_touching_any( probe, vols ) )
                continue;

            d = distancesquared( p, middle );

            if ( !isdefined( best ) || d < best_d )
            {
                down = bullettrace( p + ( 0, 0, 8 ), p - ( 0, 0, 200 ), 0, undefined );

                if ( down["fraction"] < 1 )
                    p = down["position"];

                best = spawnstruct();
                best.origin = ( int( p[0] ), int( p[1] ), int( p[2] ) + 1 );
                best.yaw = int( angleclamp180( wall.yaw - 90 * side ) );
                best.wall = wall.origin;
                best_d = d;
            }

            break;
        }
    }

    probe delete();
    return best;
}

nk_touching_any( ent, vols )
{
    for ( i = 0; i < vols.size; i++ )
    {
        if ( ent istouching( vols[i] ) )
            return 1;
    }

    return 0;
}

// The middle of the yellow house's downstairs (its game area), to find its M16.
nk_center()
{
    p = scripts\zm\bfr::cs_zone_point( "openhouse2_f1_zone" );

    if ( isdefined( p ) )
        return p;

    if ( isdefined( level.pc_spawn_origins[0] ) )
        return level.pc_spawn_origins[0];

    return ( 0, 0, 0 );
}

// The M16 wall-buy sells an M14 instead, the M14 hanging where the M16 does (its chalk stays on the
// wall: the game draws chalk on each player's own screen). An Olympia hangs where it's set, if it is.
nk_swap_wallbuy()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );
    flag_wait( "zones_initialized" );
    wait 0.1;  // after the core script has put up an M14 set in the lines above

    while ( !isdefined( level._spawned_wallbuys ) )
        wait 0.05;

    m16 = scripts\zm\bfr::dn_closest_wallbuy( "m16_zm", nk_center() );

    // The challenge's M14 straight in place of the M16 (and of one at the line above).
    if ( isdefined( m16 ) )
    {
        if ( is_true( level.nk_m14_on_board ) && !level.fr_setup_mode )
            scripts\zm\bfr::fr_remove_wallbuy( "main" );

        spot = scripts\zm\bfr::dn_wallbuy_spot( m16 );
        level.fr_wall_origin = scripts\zm\bfr::fr_swap_wallbuy( m16, spot, level.fr_wall_weapon, "main", level.fr_wall_weapon );
        level.fr_wall_yaw = spot.yaw;
        level.nk_m14_text = "M14: for the M16 at " + scripts\zm\bfr::fr_vec_text( m16.origin );
    }
    else
        level.nk_m14_text = "M14: no M16 found";

    if ( isdefined( level.cs_olympia_origin ) )
        scripts\zm\bfr::fr_spawn_wallbuy( level.cs_olympia_origin, level.cs_olympia_yaw, "rottweil72_zm", "olympia" );

    scripts\zm\bfr::cs_setup_hud_update_all();
}

// Opened doors taken away altogether: each one's pieces (the door you see and its collision) deleted
// once it's swung open (and the front door's frame has been measured for its fence: nk_front_door_fence,
// 2 after), so you can stand right up against the wall where it was.
nk_remove_doors( trigs )
{
    wait 3;
    gone = 0;

    for ( t = 0; t < trigs.size; t++ )
    {
        if ( !isdefined( trigs[t] ) || !isdefined( trigs[t].target ) )
            continue;

        pieces = getentarray( trigs[t].target, "targetname" );

        for ( i = 0; i < pieces.size; i++ )
        {
            if ( !isdefined( pieces[i] ) )
                continue;

            if ( pieces[i].classname == "script_brushmodel" )
                pieces[i] connectpaths();

            pieces[i] delete();
            gone++;
        }
    }

    level.nk_bottom_door_text = "front door: opened, " + gone + " pieces gone";
    scripts\zm\bfr::cs_setup_hud_update_all();
}

// The game's blockers (doors and debris) that open a connection, by its flag; not one that also opens
// the connection named in without (so opening the stairs can never open the deck door too).
nk_blockers( flag_name, without )
{
    list = [];
    names = array( "zombie_door", "zombie_debris", "zombie_airlock_buy" );

    foreach ( name in names )
    {
        trigs = getentarray( name, "targetname" );

        for ( i = 0; i < trigs.size; i++ )
        {
            if ( !isdefined( trigs[i].script_flag ) )
                continue;

            tokens = strtok( trigs[i].script_flag, "," );

            if ( isinarray( tokens, flag_name ) && !( isdefined( without ) && isinarray( tokens, without ) ) )
                list[list.size] = trigs[i];
        }
    }

    return list;
}

// Where a blocker stands: the middle of its door or debris models, else its trigger's own spot (a
// locked trigger is moved far below the map: its spot on the ground).
nk_blocker_spot( trigs )
{
    if ( trigs.size == 0 )
        return undefined;

    sum = ( 0, 0, 0 );
    n = 0;

    for ( t = 0; t < trigs.size; t++ )
    {
        if ( !isdefined( trigs[t].target ) )
            continue;

        ents = getentarray( trigs[t].target, "targetname" );

        for ( i = 0; i < ents.size; i++ )
        {
            if ( isdefined( ents[i] ) && isdefined( ents[i].classname ) && ents[i].classname == "script_model" )
            {
                sum = sum + ents[i].origin;
                n++;
            }
        }
    }

    if ( n > 0 )
        return ( sum[0] / n, sum[1] / n, sum[2] / n );

    if ( isdefined( trigs[0].realorigin ) )
        return trigs[0].realorigin;

    return trigs[0].origin;
}

// Whole House: the stairs are opened, as if bought (the deck door stays shut, like every other door).
// No zone (downstairs only): they stay blocked. The house's areas are live game areas from the start.
nk_open_house()
{
    flag_wait( "zones_initialized" );
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;

    if ( !level.nk_downstairs )
    {
        trigs = nk_blockers( "openhouse2_f1_2_openhouse2_f2", "openhouse2_backyard_2_openhouse2_f2" );

        for ( i = 0; i < trigs.size; i++ )
            trigs[i] nk_open_blocker();

        level.nk_stairs_opened = trigs.size;
        flag_set( "openhouse2_f1_2_openhouse2_f2" );
    }

    for ( i = 0; i < level.nk_room_zones.size; i++ )
    {
        if ( isdefined( level.zones[level.nk_room_zones[i]] ) )
            maps\mp\zombies\_zm_zonemgr::enable_zone( level.nk_room_zones[i] );
    }

    scripts\zm\bfr::cs_setup_hud_update_all();
}

// A door swings open as if bought; debris is taken away like bought debris.
nk_open_blocker()
{
    if ( self.targetname == "zombie_door" )
    {
        if ( !is_true( self._door_open ) )
            self thread maps\mp\zombies\_zm_blockers::door_opened( 0 );

        return;
    }

    if ( isdefined( self.script_flag ) )
    {
        tokens = strtok( self.script_flag, "," );

        for ( i = 0; i < tokens.size; i++ )
            flag_set( tokens[i] );
    }

    self scripts\zm\bfr::dn_clear_debris();
}

// Zombies only come from spots whose zombies come in inside the house: downstairs through any of its
// windows, upstairs only through the windows in level.nk_upstairs_windows (the hop-over at the top of
// the stairs and the big window by the M14). None from the spots outside that would walk to a shut
// door. Every one of them all the time, wherever you are (the game itself only uses the ones by
// where you are).
nk_spawn_filter()
{
    flag_wait( "zones_initialized" );

    // The hop-over at the top of the stairs: the upstairs window nearest the stairs' blocker (looked for
    // before the stairs are opened, while it's still there).
    stairs = nk_blockers( "openhouse2_f1_2_openhouse2_f2", "openhouse2_backyard_2_openhouse2_f2" );
    level.nk_stairs_spot = nk_blocker_spot( stairs );

    if ( !is_true( level.nk_windows_set ) && !level.nk_downstairs )
    {
        w = nk_stairs_window();

        if ( isdefined( w ) )
            level.nk_upstairs_windows[level.nk_upstairs_windows.size] = w;
    }

    // The game's own spawns (level.nk_own_spawns 0): its list is left as it is.
    if ( !level.nk_own_spawns )
        level.nk_spawn_text = "zombie spots: the game's own";

    scripts\zm\bfr::cs_setup_hud_update_all();

    if ( !level.nk_own_spawns || !isdefined( level.create_spawner_list_func ) )
        return;

    level.nk_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::nk_create_spawner_list;
}

nk_create_spawner_list( zkeys )
{
    [[ level.nk_game_spawner_list ]]( zkeys );

    if ( !isdefined( level.nk_spot_list ) || level.nk_spot_list_version != level.nk_entry_version )
        nk_build_spot_list();

    kept = [];
    up = 0;

    for ( i = 0; i < level.nk_spot_list.size; i++ )
    {
        spot = level.nk_spot_list[i];

        if ( !is_true( spot.is_enabled ) || !spot.nk_in )
            continue;

        kept[kept.size] = spot;

        if ( spot.nk_up )
            up++;
    }

    if ( kept.size > 0 )
        level.zombie_spawn_locations = kept;

    // (Shown in setup mode.)
    text = "zombie spots: " + kept.size + " (" + ( kept.size - up ) + " down, " + up + " up, " + level.nk_spots_far + " far off left out)";

    if ( !isdefined( level.nk_spawn_text ) || level.nk_spawn_text != text )
    {
        level.nk_spawn_text = text;

        if ( level.fr_setup_mode )
            scripts\zm\bfr::cs_setup_hud_update_all();
    }
}

// The spots zombies come from (worked out once, and again when the windows change): of every spot
// whose zombies come in where they're let in (nk_spot_comes_in), only the ones close to their window
// (within level.nk_spawn_reach), so zombies get there quickly; a window with fewer than
// level.nk_spawn_min that close keeps its nearest ones. (Nuketown's zombies rise all over the yard
// and walk to a window: from far off they took a long time to arrive.) Spots where zombies walk
// straight in (inside) are all kept.
nk_build_spot_list()
{
    level.nk_spot_list_version = level.nk_entry_version;
    all = [];
    keys = getarraykeys( level.zones );

    for ( z = 0; z < keys.size; z++ )
    {
        spots = level.zones[keys[z]].spawn_locations;

        if ( !isdefined( spots ) )
            continue;

        for ( i = 0; i < spots.size; i++ )
        {
            if ( nk_spot_comes_in( spots[i] ) && !isinarray( all, spots[i] ) )
                all[all.size] = spots[i];
        }
    }

    list = [];
    windows = [];

    for ( i = 0; i < all.size; i++ )
    {
        if ( !isdefined( all[i].nk_window ) )
            list[list.size] = all[i];
        else if ( !isinarray( windows, all[i].nk_window ) )
            windows[windows.size] = all[i].nk_window;
    }

    // Each window: its spots nearest first, while they're close (or until it has its few).
    for ( w = 0; w < windows.size; w++ )
    {
        picked = [];

        for ( ;; )
        {
            best = undefined;

            for ( i = 0; i < all.size; i++ )
            {
                s = all[i];

                if ( !isdefined( s.nk_window ) || s.nk_window != windows[w] || isinarray( picked, s ) )
                    continue;

                if ( !isdefined( best ) || s.nk_reach < best.nk_reach )
                    best = s;
            }

            if ( !isdefined( best ) || picked.size >= level.nk_spawn_min && best.nk_reach > level.nk_spawn_reach )
                break;

            picked[picked.size] = best;
            list[list.size] = best;
        }
    }

    level.nk_spot_list = list;
    level.nk_spots_far = all.size - list.size;
}

// A spot whose zombies all come in where they're let in (nk_entry_ok). Worked out once per spot, and
// again when the windows change. Also its window (.nk_window: the first it may go to, none for walking
// in) and how far it has to go (.nk_reach: to the furthest window it may go to).
nk_spot_comes_in( spot )
{
    if ( !isdefined( spot.nk_ver ) || spot.nk_ver != level.nk_entry_version )
    {
        spot.nk_ver = level.nk_entry_version;
        entries = nk_spot_entries( spot );
        spot.nk_in = entries.size > 0;
        spot.nk_up = 0;
        spot.nk_window = undefined;
        spot.nk_reach = 0;

        for ( i = 0; i < entries.size; i++ )
        {
            if ( !nk_entry_ok( entries[i] ) )
                spot.nk_in = 0;

            if ( entries[i].pos[2] > level.nk_upstairs_z )
                spot.nk_up = 1;

            if ( !isdefined( entries[i].goal ) )
                continue;

            if ( !isdefined( spot.nk_window ) )
                spot.nk_window = entries[i].goal;

            d = distance2d( spot.origin, nk_window_spot( entries[i].goal ) );

            if ( d > spot.nk_reach )
                spot.nk_reach = d;
        }
    }

    return spot.nk_in;
}

// Where a spot's zombies come in, the way the game sends them once they've risen (zombie_think): with
// "find_flesh" they walk straight in from where they are; otherwise through a window: the one the
// spot names, else the one nearest what it targets, else one of the (up to) three nearest it. Each
// as a struct: .pos, just inside (on the floor), and .goal, the window (none for walking in).
nk_spot_entries( spot )
{
    list = [];
    goals = [];
    name = spot.script_string;

    if ( isdefined( name ) && name == "find_flesh" )
    {
        e = spawnstruct();
        e.pos = nk_floor_under( spot.origin );
        list[0] = e;
        return list;
    }

    if ( !isdefined( level.exterior_goals ) || level.exterior_goals.size == 0 )
        return list;

    if ( isdefined( name ) )
    {
        for ( i = 0; i < level.exterior_goals.size; i++ )
        {
            if ( isdefined( level.exterior_goals[i].script_string ) && level.exterior_goals[i].script_string == name )
            {
                goals[0] = level.exterior_goals[i];
                break;
            }
        }
    }
    else if ( isdefined( spot.target ) && spot.target != "" )
    {
        t = getent( spot.target, "targetname" );

        if ( !isdefined( t ) )
            t = getstruct( spot.target, "targetname" );

        if ( !isdefined( t ) )
            t = getnode( spot.target, "targetname" );

        if ( isdefined( t ) )
            goals[0] = getclosest( t.origin, level.exterior_goals );
    }
    else
        goals = nk_closest_goals( spot.origin );

    for ( i = 0; i < goals.size; i++ )
    {
        e = spawnstruct();
        e.goal = goals[i];
        e.pos = nk_window_inside( goals[i] );
        list[list.size] = e;
    }

    return list;
}

// The game's pick for a zombie with no window of its own: the three windows nearest, in turn each no
// more than 500 further than the one before.
nk_closest_goals( origin )
{
    picked = [];

    for ( k = 0; k < 3 && k < level.exterior_goals.size; k++ )
    {
        best = undefined;
        best_d = 0;

        for ( i = 0; i < level.exterior_goals.size; i++ )
        {
            g = level.exterior_goals[i];

            if ( isinarray( picked, g ) )
                continue;

            d = distancesquared( origin, g.origin );

            if ( !isdefined( best ) || d < best_d )
            {
                best = g;
                best_d = d;
            }
        }

        picked[k] = best;
    }

    kept = [];
    prev = undefined;

    for ( k = 0; k < picked.size; k++ )
    {
        d = distance( origin, picked[k].origin );

        if ( isdefined( prev ) && d - prev > 500 )
            break;

        kept[kept.size] = picked[k];
        prev = d;
    }

    return kept;
}

// Let in: inside the house's areas; downstairs anywhere, upstairs (Whole House only) only through the
// windows in level.nk_upstairs_windows.
nk_entry_ok( e )
{
    if ( !scripts\zm\bfr::nk_in_room( e.pos ) )
        return 0;

    if ( e.pos[2] <= level.nk_upstairs_z )
        return 1;

    if ( level.nk_downstairs || !isdefined( e.goal ) )
        return 0;

    return scripts\zm\bfr::nk_spot_listed( nk_window_spot( e.goal ), level.nk_upstairs_windows, 96 ) >= 0;
}

// A window's spot: its boards (else the window's own struct).
nk_window_spot( goal )
{
    if ( isdefined( goal.zbarrier ) )
        return goal.zbarrier.origin;

    return goal.origin;
}

// Just inside a window, on the floor: where the zombies' climb through it ends (its traversal's end
// node), else the side of its boards that's in the house's areas.
nk_window_inside( goal )
{
    if ( isdefined( goal.target ) )
    {
        nodes = getnodearray( goal.target, "targetname" );

        for ( i = 0; i < nodes.size; i++ )
        {
            if ( !isdefined( nodes[i].type ) || nodes[i].type != "Begin" || !isdefined( nodes[i].target ) )
                continue;

            ends = getnodearray( nodes[i].target, "targetname" );

            if ( ends.size > 0 )
                return ends[0].origin + ( 0, 0, 4 );
        }
    }

    if ( !isdefined( goal.zbarrier ) )
        return nk_floor_under( goal.origin );

    zb = goal.zbarrier;
    fwd = anglestoforward( ( 0, zb.angles[1], 0 ) );

    if ( distance2d( zb.origin, goal.origin ) > 8 && vectordot( ( goal.origin[0] - zb.origin[0], goal.origin[1] - zb.origin[1], 0 ), fwd ) > 0 )
        fwd = fwd * -1;

    if ( !scripts\zm\bfr::nk_in_room( zb.origin + fwd * 80 + ( 0, 0, 24 ) ) && scripts\zm\bfr::nk_in_room( zb.origin - fwd * 80 + ( 0, 0, 24 ) ) )
        fwd = fwd * -1;

    return nk_floor_under( zb.origin + fwd * 80 + ( 0, 0, 8 ) );
}

nk_floor_under( pos )
{
    down = bullettrace( pos + ( 0, 0, 32 ), pos - ( 0, 0, 400 ), 0, undefined );

    if ( down["fraction"] < 1 )
        return down["position"] + ( 0, 0, 4 );

    return pos;
}

// The hop-over at the top of the stairs: the upstairs window into the house nearest the stairs'
// blocker, that isn't one listed already. Undefined if there's none.
nk_stairs_window()
{
    if ( !isdefined( level.nk_stairs_spot ) || !isdefined( level.exterior_goals ) )
        return undefined;

    best = undefined;
    best_d = 0;

    for ( i = 0; i < level.exterior_goals.size; i++ )
    {
        g = level.exterior_goals[i];
        p = nk_window_spot( g );

        if ( p[2] <= level.nk_upstairs_z || scripts\zm\bfr::nk_spot_listed( p, level.nk_upstairs_windows, 96 ) >= 0 )
            continue;

        if ( !scripts\zm\bfr::nk_in_room( nk_window_inside( g ) ) )
            continue;

        d = distance2d( p, level.nk_stairs_spot );

        if ( !isdefined( best ) || d < best_d )
        {
            best = p;
            best_d = d;
        }
    }

    if ( !isdefined( best ) )
        return undefined;

    return ( int( best[0] ), int( best[1] ), int( best[2] ) );
}

// Setup mode, Prone + Use at an upstairs window: zombies come in there, or (again) don't. Kept for the
// session; the windows are shown to paste into nk_init.
nk_toggle_window()
{
    eye = self geteye();
    trace = bullettrace( eye, eye + anglestoforward( self getplayerangles() ) * 1500, 0, self );
    pos = trace["position"];
    best = undefined;
    best_d = 96;

    for ( i = 0; i < level.exterior_goals.size; i++ )
    {
        p = nk_window_spot( level.exterior_goals[i] );

        if ( abs( p[2] - pos[2] ) > 100 )
            continue;

        d = distance2d( p, pos );

        if ( d < best_d )
        {
            best = p;
            best_d = d;
        }
    }

    if ( !isdefined( best ) )
    {
        self iprintlnbold( "Aim at a window" );
        return;
    }

    if ( best[2] <= level.nk_upstairs_z )
    {
        self iprintlnbold( "Zombies come in every downstairs window" );
        return;
    }

    k = scripts\zm\bfr::nk_spot_listed( best, level.nk_upstairs_windows, 96 );

    if ( k >= 0 )
    {
        level.nk_upstairs_windows = nk_drop_index( level.nk_upstairs_windows, k );
        self iprintlnbold( "Zombies don't come in this window" );
    }
    else
    {
        level.nk_upstairs_windows[level.nk_upstairs_windows.size] = ( int( best[0] ), int( best[1] ), int( best[2] ) );
        self iprintlnbold( "Zombies come in this window" );
    }

    out = "";

    for ( i = 0; i < level.nk_upstairs_windows.size; i++ )
    {
        p = level.nk_upstairs_windows[i];

        if ( i > 0 )
            out = out + ";";

        out = out + int( p[0] ) + "," + int( p[1] ) + "," + int( p[2] );
    }

    if ( out == "" )
        out = "none";

    setdvar( "nk_up_windows", out );
    level.nk_windows_set = 1;
    level.nk_entry_version++;
    scripts\zm\bfr::cs_setup_hud_update_all();
}

// The door upstairs: the door downstairs (the model at level.nk_door_copy[0]) copied to the doorway
// upstairs, with the rest of that door if it's in more than one piece (the pieces of the door it
// belongs to), each keeping its place on it. Added to the copied objects, so pc_apply_copies puts it
// up. (Run while the map loads, so its models can be loaded.) A copy already in this session's
// saved copies (same model, close by) is used instead of a second one.
nk_add_door_copy()
{
    level.nk_door_parts = [];

    if ( !isdefined( level.nk_door_copy ) )
        return;

    from = level.nk_door_copy[0];
    to = level.nk_door_copy[1];
    lead = undefined;
    lead_d = 8;
    ents = getentarray( "script_model", "classname" );

    for ( i = 0; i < ents.size; i++ )
    {
        if ( !isdefined( ents[i].model ) || ents[i].model == "" || issubstr( tolower( ents[i].model ), "collision" ) )
            continue;

        d = distance( ents[i].origin, from );

        if ( d < lead_d )
        {
            lead = ents[i];
            lead_d = d;
        }
    }

    if ( !isdefined( lead ) )
    {
        level.nk_door_text = "door: nothing at " + scripts\zm\bfr::fr_vec_text( from ) + " to copy";
        return;
    }

    parts = array( lead );
    names = array( "zombie_door", "zombie_airlock_buy", "zombie_debris" );

    foreach ( name in names )
    {
        trigs = getentarray( name, "targetname" );

        for ( t = 0; t < trigs.size; t++ )
        {
            if ( !isdefined( trigs[t].target ) )
                continue;

            pieces = getentarray( trigs[t].target, "targetname" );

            if ( !isinarray( pieces, lead ) )
                continue;

            for ( k = 0; k < pieces.size; k++ )
            {
                e = pieces[k];

                if ( e != lead && e.classname == "script_model" && isdefined( e.model ) && e.model != "" && !issubstr( tolower( e.model ), "collision" ) && !isinarray( parts, e ) )
                    parts[parts.size] = e;
            }
        }
    }

    // Each piece turned the way the door is and kept in its place on it.
    turn = level.nk_door_copy[2] - lead.angles[1];
    c = cos( turn );
    sn = sin( turn );

    for ( i = 0; i < parts.size; i++ )
    {
        e = parts[i];
        off = e.origin - lead.origin;
        spot = to + ( off[0] * c - off[1] * sn, off[0] * sn + off[1] * c, off[2] );
        spot = ( int( spot[0] ), int( spot[1] ), int( spot[2] ) );
        yaw = int( angleclamp180( e.angles[1] + turn ) );
        pitch = int( e.angles[0] );
        roll = int( e.angles[2] );

        if ( e == lead )
        {
            yaw = level.nk_door_copy[2];
            pitch = 0;
            roll = 0;
        }

        k = nk_copy_near( e.model, spot );

        if ( k < 0 )
        {
            k = level.pc_copies.size;
            level.pc_copies[k] = array( e.model, spot, yaw, pitch, roll );
        }

        level.nk_door_parts[level.nk_door_parts.size] = k;
    }
}

// Which copied object is this model close to this spot (a saved copy of the door), or -1.
nk_copy_near( model, spot )
{
    for ( i = 0; i < level.pc_copies.size; i++ )
    {
        if ( level.pc_copies[i][0] == model && distance( level.pc_copies[i][1], spot ) < 64 )
            return i;
    }

    return -1;
}

// Moves of the door downstairs are dropped (from this session's saved moves too): it stays put.
nk_drop_door_moves( from_session )
{
    if ( !isdefined( level.nk_door_copy ) )
        return;

    kept = [];

    for ( i = 0; i < level.pc_moves.size; i++ )
    {
        if ( distance( level.pc_moves[i][0], level.nk_door_copy[0] ) >= 8 )
            kept[kept.size] = level.pc_moves[i];
    }

    if ( kept.size == level.pc_moves.size )
        return;

    level.pc_moves = kept;

    if ( from_session )
        scripts\zm\bfr::gr_write_moves_dvar();
}

// The front door's fence (level.dw_fences[0]) and invisible wall, in its frame: once the door has swung
// open, the frame is measured (nk_door_frame), the fence goes in the middle of it (zombies vault that
// line: level.dw_open_walls) and the wall's face is lined up with the house's inside wall. Until then
// (and if the frame isn't found) the wall stands on the line as set.
nk_front_door_fence()
{
    entry = level.dw_fences[0];
    line = entry[0];
    entry[4] = 0 - level.nk_fence_lower;
    level.dw_fences[0] = entry;
    flag_wait( "start_zombie_round_logic" );
    first = [];

    if ( !level.fr_setup_mode )
        first = scripts\zm\bfr::cs_build_one_thin_wall( array( line[0], line[1], 0, 1, 2 ) );

    while ( !isdefined( level.nk_bottom_door_text ) )
        wait 0.05;

    wait 2;  // (the door swings open)
    f = nk_door_frame( line );

    if ( !isdefined( f ) )
    {
        level.nk_frame_text = "front door frame: NOT FOUND";
        scripts\zm\bfr::cs_setup_hud_update_all();
        level thread dw_build_fences();
        return;
    }

    half = f.dir * ( f.width / 2 );
    fence = array( ( f.centre[0], f.centre[1], line[0][2] ) - half, ( f.centre[0], f.centre[1], line[1][2] ) + half );
    entry[0] = fence;
    level.dw_fences[0] = entry;
    level.dw_open_walls = array( fence );
    level thread dw_build_fences();
    level.nk_frame_text = "front door frame: " + int( f.width ) + " wide, " + int( f.outside - f.inside ) + " deep";
    scripts\zm\bfr::cs_setup_hud_update_all();

    if ( level.fr_setup_mode )
        return;

    for ( i = 0; i < first.size; i++ )
        first[i] delete();

    // (A 10-thick wall: its middle 5 out from the inside face.)
    c = f.centre + f.out * ( f.inside + 5 );
    scripts\zm\bfr::cs_build_one_thin_wall( array( ( c[0], c[1], line[0][2] ) - half, ( c[0], c[1], line[1][2] ) + half, 0, 1, 2 ) );  // (2 high: 128, under the upstairs floor)
}

// The frame of the doorway a line runs across: traced across the opening (at 40 up) at depths through
// it, from the line's middle: within the doorway both sides are close (70), in the room or outside not.
// A struct: centre (its middle, flat), dir (along the line), out (out of the house: away from
// level.dw_middle), width, and inside / outside (where its inside and outside faces are, along out from
// the centre). Undefined if the line isn't across a doorway.
nk_door_frame( line )
{
    a = ( line[0][0], line[0][1], 0 );
    b = ( line[1][0], line[1][1], 0 );

    if ( distance( a, b ) < 1 )
        return undefined;

    dir = vectornormalize( b - a );
    out = ( 0 - dir[1], dir[0], 0 );

    if ( vectordot( ( level.dw_middle[0], level.dw_middle[1], 0 ) - a, out ) > 0 )
        out = out * -1;

    mid = ( a + b ) * 0.5;
    z = line[0][2];

    if ( line[1][2] < z )
        z = line[1][2];

    base = ( mid[0], mid[1], z + 40 );

    // The depth nearest the line that's in the doorway, then as far either way as it still is.
    start = undefined;

    for ( d = 0; d <= 40 && !isdefined( start ); d = d + 2 )
    {
        if ( nk_in_doorway( base + out * d, dir ) )
            start = d;
        else if ( nk_in_doorway( base - out * d, dir ) )
            start = 0 - d;
    }

    if ( !isdefined( start ) )
        return undefined;

    lo = start;
    hi = start;

    while ( lo > -60 && nk_in_doorway( base + out * ( lo - 2 ), dir ) )
        lo = lo - 2;

    while ( hi < 60 && nk_in_doorway( base + out * ( hi + 2 ), dir ) )
        hi = hi + 2;

    depth = ( lo + hi ) / 2;
    pos = base + out * depth;
    t1 = bullettrace( pos, pos + dir * 70, 0, undefined );
    t2 = bullettrace( pos, pos - dir * 70, 0, undefined );
    one = vectordot( t1["position"] - pos, dir );
    two = vectordot( t2["position"] - pos, dir );
    centre = pos + dir * ( ( one + two ) / 2 );

    f = spawnstruct();
    f.centre = ( centre[0], centre[1], 0 );
    f.dir = dir;
    f.out = out;
    f.width = one - two;
    f.inside = lo - depth - 1;   // (the faces: half a step past the last depths in the doorway)
    f.outside = hi - depth + 1;
    return f;
}

// Is a spot in a doorway: something close on both sides of it along dir?
nk_in_doorway( pos, dir )
{
    t1 = bullettrace( pos, pos + dir * 70, 0, undefined );
    t2 = bullettrace( pos, pos - dir * 70, 0, undefined );
    return t1["fraction"] > 0 && t1["fraction"] < 1 && t2["fraction"] > 0 && t2["fraction"] < 1;
}

// The door's copy upstairs, centered in its doorframe once it's up (pc_apply_copies), with its other
// pieces, and a thin wall in its line so zombies can't come through. Its centered spot is what setup
// mode shows for it (the copied objects' lines).
nk_center_door()
{
    wait 0.25;  // after pc_apply_copies

    if ( !isdefined( level.nk_door_parts ) || level.nk_door_parts.size == 0 )
        return;

    door = undefined;
    others = [];
    ents = getentarray( "script_model", "classname" );

    for ( i = 0; i < ents.size; i++ )
    {
        e = ents[i];

        if ( !isdefined( e.pc_copy_index ) || !isinarray( level.nk_door_parts, e.pc_copy_index ) )
            continue;

        if ( e.pc_copy_index == level.nk_door_parts[0] )
            door = e;
        else
            others[others.size] = e;
    }

    if ( !isdefined( door ) )
    {
        level.nk_door_text = "door: copy not found";
        return;
    }

    // Its middle, as it stands now: the line the frame is looked for around.
    t = spawn( "script_model", door.origin - ( 0, 0, 10000 ) );
    t.angles = ( 0, 0, 0 );
    t setmodel( door.model );
    mins = t getmins();
    maxs = t getmaxs();
    t delete();

    u = anglestoforward( ( 0, door.angles[1], 0 ) );

    if ( maxs[1] - mins[1] > maxs[0] - mins[0] )
        u = anglestoright( ( 0, door.angles[1], 0 ) );

    u = vectornormalize( ( u[0], u[1], 0 ) );
    v = ( 0 - u[1], u[0], 0 );
    r = door scripts\zm\bfr::gr_door_span( u, v );
    mid = u * ( ( r[0] + r[1] ) / 2 ) + v * r[4];
    mid = ( mid[0], mid[1], door.origin[2] );

    old = door.origin;
    frame = scripts\zm\bfr::gr_center_door_in_frame( door, array( mid, mid ) );
    shift = door.origin - old;
    level.pc_copies[door.pc_copy_index][1] = ( int( door.origin[0] ), int( door.origin[1] ), int( door.origin[2] ) );

    for ( i = 0; i < others.size; i++ )
    {
        e = others[i];
        e.origin = e.origin + shift;
        level.pc_copies[e.pc_copy_index][1] = ( int( e.origin[0] ), int( e.origin[1] ), int( e.origin[2] ) );
    }

    // The thin wall: across the frame's width, in the door's line, from its floor.
    u = frame[0];
    v = frame[1];
    half = frame[4] / 2 - 32;

    if ( half < 1 )
        half = 1;

    a = u * ( frame[2] - half ) + v * frame[3];
    b = u * ( frame[2] + half ) + v * frame[3];
    level.cs_thin_walls[level.cs_thin_walls.size] = array( ( a[0], a[1], frame[5] ), ( b[0], b[1], frame[5] ) );

    level.nk_door_text = "door: copied, centered (moved " + int( length( shift ) ) + ")";
    scripts\zm\bfr::cs_setup_hud_update_all();
}

// A zombie that still turns up outside the house (from a spot that slipped through, or one that got
// round to a shut door): taken out and sent again from somewhere else (it doesn't count as a kill),
// and its spot isn't used again. Only once it's in the open, away from every player, and still outside
// a few seconds on.
nk_outside_watch()
{
    level endon( "end_game" );

    // (Only with the spots picked here: with the game's own spawns, zombies are left to do as they do.)
    if ( !level.nk_own_spawns )
        return;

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

            near = 0;

            for ( p = 0; p < players.size; p++ )
            {
                if ( distance( z.origin, players[p].origin ) < 300 )
                    near = 1;
            }

            if ( near || scripts\zm\bfr::nk_in_room( z.origin ) )
            {
                z.nk_out = undefined;
                continue;
            }

            if ( !isdefined( z.nk_out ) )
                z.nk_out = 0;

            z.nk_out++;

            if ( z.nk_out < 3 )
                continue;

            if ( isdefined( z.spawn_point ) )
                z.spawn_point.nk_in = 0;

            level.nk_dbg_recycled++;
            level.zombie_total++;
            z.no_powerups = 1;
            z maps\mp\zombies\_zm_spawner::reset_attack_spot();
            z notify( "zombie_delete" );
            z dodamage( z.health + 666, z.origin, z );
        }
    }
}

nk_dbg_timeouts()
{
    if ( isdefined( level.zombies_timeout_playspace ) )
        return level.zombies_timeout_playspace;

    return 0;
}

// No Mystery Box and no Fire Sale; with the Magic setting on, the box at its spot nearest the room
// (level.nk_box_near), never moving (gr_box_here). Nuketown only puts its boxes up once the game has
// started, so this waits for them first.
nk_no_box()
{
    scripts\zm\bfr::fr_wait_setup();

    for ( i = 0; i < 100; i++ )
    {
        if ( isdefined( level.chests ) && level.chests.size > 0 && isdefined( level.chests[0].unitrigger_stub ) )
            break;

        wait 0.05;
    }

    wait 1;  // the start box's own setup, done

    if ( level.fr_loaded_power && !level.fr_setup_mode && !is_true( level.nk_box_off ) )
    {
        scripts\zm\bfr::gr_box_here( level.nk_box_near );
        return;
    }

    scripts\zm\bfr::mb_no_box();
}

// Setup mode's two lines for the Yellow House: player 1, the stairs and the door; the zombie spots,
// the upstairs windows and the mannequins. (Kept short: both rows share one line of text, and a long
// pair only shows the first.)
nk_info_rows()
{
    rows = [];
    player1 = "player 1: no Remington in the house (Crouch + Melee to set a spawn)";

    if ( isdefined( level.nk_remington_at ) && isdefined( level.pc_spawn_first ) )
        player1 = "player 1: spawn " + ( level.pc_spawn_first + 1 ) + " (by the Remington)";

    stairs = "stairs: blocked (downstairs only)";

    if ( !level.nk_downstairs )
    {
        if ( !isdefined( level.nk_stairs_opened ) )
            stairs = "stairs: opening...";
        else if ( level.nk_stairs_opened > 0 )
            stairs = "stairs: opened";
        else
            stairs = "stairs: NOT FOUND";
    }

    door = "door: looking...";

    if ( isdefined( level.nk_door_text ) )
        door = level.nk_door_text;

    if ( isdefined( level.nk_frame_text ) )
        door = door + "     " + level.nk_frame_text;
    else if ( isdefined( level.nk_bottom_door_text ) )
        door = door + "     " + level.nk_bottom_door_text;

    rows[0] = player1 + "     " + stairs + "     " + door;

    // (Grenades set: their line to paste, in place of the stairs and doors, to keep it short.)
    if ( isdefined( level.cs_nade_origin ) )
        rows[0] = player1 + "     level.nk_nade_origin = " + scripts\zm\bfr::fr_vec_text( level.cs_nade_origin ) + ";  level.nk_nade_yaw = " + int( level.cs_nade_yaw ) + ";";

    rows[1] = "zombie spots: ...";

    if ( isdefined( level.nk_spawn_text ) )
        rows[1] = level.nk_spawn_text;

    w = level.nk_upstairs_windows;
    windows = "none";

    if ( w.size > 3 )
        windows = "" + w.size;
    else
    {
        for ( i = 0; i < w.size; i++ )
        {
            if ( i == 0 )
                windows = scripts\zm\bfr::fr_vec_text( w[i] );
            else
                windows = windows + ", " + scripts\zm\bfr::fr_vec_text( w[i] );
        }
    }

    if ( level.nk_own_spawns )
        rows[1] = rows[1] + "     upstairs windows: " + windows;
    else
        rows[1] = rows[1] + "     " + nk_dt_text();

    rows[1] = rows[1] + "     mannequins out: " + level.nk_removed_mannequins.size;

    // One taken out in setup mode that isn't in nk_init yet: its spot, to paste.
    out = level.nk_removed_mannequins;

    if ( out.size > 0 && scripts\zm\bfr::nk_spot_listed( out[out.size - 1], level.nk_pasted_mannequins, 24 ) < 0 )
        rows[1] = rows[1] + " (newest " + scripts\zm\bfr::fr_vec_text( out[out.size - 1] ) + ")";

    return rows;
}

// Downstairs only (no zone): only the spawns downstairs (the stairs are blocked).
nk_keep_downstairs_spawns()
{
    origins = [];
    yaws = [];

    for ( i = 0; i < 4; i++ )
    {
        if ( isdefined( level.pc_spawn_origins[i] ) && level.pc_spawn_origins[i][2] <= level.nk_upstairs_z )
        {
            yaws[origins.size] = level.pc_spawn_yaws[i];
            origins[origins.size] = level.pc_spawn_origins[i];
        }
    }

    level.pc_spawn_origins = origins;
    level.pc_spawn_yaws = yaws;
}

// The spawn (its slot) nearest a spot on the same floor, or undefined.
nk_nearest_spawn( pos )
{
    best = undefined;
    best_d = 0;

    for ( i = 0; i < 4; i++ )
    {
        o = level.pc_spawn_origins[i];

        if ( !isdefined( o ) || abs( o[2] - pos[2] ) > 100 )
            continue;

        d = distance2d( o, pos );

        if ( !isdefined( best ) || d < best_d )
        {
            best = i;
            best_d = d;
        }
    }

    return best;
}

// ------------------------------------------------------------------
//  Mannequins: Nuketown keeps 28 of them at random each game (the rest are taken out as the map
//  loads). The ones standing at the spots in level.nk_removed_mannequins are always taken out too.
// ------------------------------------------------------------------

// The map's mannequins still standing (its own test: a destructible whose kind has "male" in it).
nk_mannequins()
{
    list = [];
    ents = getentarray( "destructible", "targetname" );

    for ( i = 0; i < ents.size; i++ )
    {
        if ( isdefined( ents[i] ) && isdefined( ents[i].destructibledef ) && issubstr( ents[i].destructibledef, "male" ) )
            list[list.size] = ents[i];
    }

    return list;
}

// Once the map has made its own pick (it counts its mannequins first, then takes some out).
nk_remove_mannequins()
{
    for ( i = 0; i < 40 && !isdefined( level.mannequin_count ); i++ )
        wait 0.05;

    wait 0.05;
    mannequins = nk_mannequins();

    for ( i = 0; i < mannequins.size; i++ )
    {
        if ( scripts\zm\bfr::nk_spot_listed( mannequins[i].origin, level.nk_removed_mannequins, 24 ) >= 0 || level.fr_ch.id == "driveway" && scripts\zm\bfr::dw_in_house( mannequins[i].origin ) )
            mannequins[i] nk_delete_mannequin();
    }
}

// A mannequin and its collision, gone, the way the map takes out the ones it doesn't keep (and its
// count of them, for the destroy-every-mannequin song, goes down with it).
nk_delete_mannequin()
{
    if ( isdefined( self.target ) )
    {
        col = getent( self.target, "targetname" );

        if ( isdefined( col ) )
            col delete();
    }

    self delete();

    if ( isdefined( level.mannequin_count ) )
        level.mannequin_count--;
}

// Setup mode, Prone + ADS + Use: the mannequin you aim at is taken out, and stays out (saved with the
// First Rooms settings, under the room's own name: level.nk_mannequin_key). Aiming at the floor where one taken out this way stood: it's back on the
// next restart.
nk_aim_mannequin()
{
    eye = self geteye();
    trace = bullettrace( eye, eye + anglestoforward( self getplayerangles() ) * 1500, 1, self );
    pos = trace["position"];
    hit = trace["entity"];
    best = undefined;
    best_d = 48;
    mannequins = nk_mannequins();

    for ( i = 0; i < mannequins.size; i++ )
    {
        m = mannequins[i];

        // Hit it, or its collision.
        if ( isdefined( hit ) && ( hit == m || isdefined( m.target ) && isdefined( hit.targetname ) && hit.targetname == m.target ) )
        {
            best = m;
            break;
        }

        if ( abs( pos[2] - m.origin[2] ) > 90 )
            continue;

        d = distance2d( pos, m.origin );

        if ( d < best_d )
        {
            best = m;
            best_d = d;
        }
    }

    if ( isdefined( best ) )
    {
        spot = ( int( best.origin[0] ), int( best.origin[1] ), int( best.origin[2] ) );
        best nk_delete_mannequin();

        if ( scripts\zm\bfr::nk_spot_listed( spot, level.nk_removed_mannequins, 24 ) < 0 )
            level.nk_removed_mannequins[level.nk_removed_mannequins.size] = spot;

        if ( scripts\zm\bfr::nk_spot_listed( spot, level.nk_saved_mannequins, 24 ) < 0 )
            level.nk_saved_mannequins[level.nk_saved_mannequins.size] = spot;

        nk_save_mannequins();
        self iprintlnbold( "Mannequin taken out for good" );
        return;
    }

    k = scripts\zm\bfr::nk_spot_listed( pos, level.nk_saved_mannequins, 64 );

    if ( k < 0 )
    {
        if ( scripts\zm\bfr::nk_spot_listed( pos, level.nk_pasted_mannequins, 64 ) >= 0 )
            self iprintlnbold( "That one's taken out in nk_init: take its line out there" );
        else
            self iprintlnbold( "Aim at a mannequin" );

        return;
    }

    spot = level.nk_saved_mannequins[k];
    level.nk_saved_mannequins = nk_drop_index( level.nk_saved_mannequins, k );

    if ( scripts\zm\bfr::nk_spot_listed( spot, level.nk_pasted_mannequins, 24 ) < 0 )
    {
        j = scripts\zm\bfr::nk_spot_listed( spot, level.nk_removed_mannequins, 24 );

        if ( j >= 0 )
            level.nk_removed_mannequins = nk_drop_index( level.nk_removed_mannequins, j );
    }

    nk_save_mannequins();
    self iprintlnbold( "Mannequin back on the next restart" );
}

// Saved as "x,y,z;x,y,z" (the settings file splits on spaces).
nk_save_mannequins()
{
    out = "";

    for ( i = 0; i < level.nk_saved_mannequins.size; i++ )
    {
        p = level.nk_saved_mannequins[i];

        if ( i > 0 )
            out = out + ";";

        out = out + int( p[0] ) + "," + int( p[1] ) + "," + int( p[2] );
    }

    if ( out == "" )
        out = "none";

    scripts\zm\bfr::fr_set( level.nk_mannequin_key, out );
    scripts\zm\bfr::cs_setup_hud_update_all();
}

nk_parse_points( s )
{
    list = [];

    if ( !isdefined( s ) || s == "" || s == "none" )
        return list;

    items = strtok( s, ";" );

    for ( i = 0; i < items.size; i++ )
    {
        t = strtok( items[i], "," );

        if ( t.size >= 3 )
            list[list.size] = ( int( t[0] ), int( t[1] ), int( t[2] ) );
    }

    return list;
}

nk_drop_index( list, k )
{
    kept = [];

    for ( i = 0; i < list.size; i++ )
    {
        if ( i != k )
            kept[kept.size] = list[i];
    }

    return kept;
}

// ==================================================================
//  GREEN HOUSE  (Nuketown; its id and saved settings are still "driveway")
//    The green house and the driveway by its garage, set up in setup mode: its spawns, an M14 on the wall and walls that
//    stop zombies too, moved objects and copied doors. Zombies only from the green house, its backyard
//    and the cul-de-sac's green side close by (dw_spawn_setup). No perk machines and no Mystery Box; with the Magic setting on,
//    Double Tap in the garage (nk_main). 100 health, 750 points, power-ups on, free Quick Revive in
//    solo. Uses the Candy Shop's setup mode.
// ==================================================================

dw_init()
{
    // ============================ DRIVEWAY SETTINGS ============================
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo (there are no perk machines)
    level.fr_no_boss_rounds = 1;     // 1 = no boss rounds (Nuketown has none anyway)
    level.fr_no_permaperks  = 1;     // 1 = no permaperks at all during the run (and none earned mid-run)
    // (Start points: one of each kind of buy in the room, an M14 and grenades, 750: fr_room_points_setup.
    // Each zone leaves out the wall-buys it can't reach: below.)
    level.nk_box_near       = ( -480, 492, -43 );  // Magic: the Mystery Box at its spot nearest here (the green house's first floor), and it never leaves
    // Zombies only come from these game areas (the green house, its backyard and the side yard, the
    // cul-de-sac's green side), every spot in them all the time, but none further than
    // level.dw_spawn_reach from the middle of the player spawns (none from over by the Olympia). (The
    // green house's doors being shut doesn't stop them: zombies come in through windows.)
    level.dw_spawn_zones    = array( "openhouse1_f1_zone", "openhouse1_backyard_zone", "culdesac_green_zone" );
    level.dw_green_doors_open = 0;   // 1 = the green house's doors from the cul-de-sac open
    level.dw_hole_max_speed = 100;   // the garage hole: the fastest you come out the other side, sideways (walking is 190; -1 = walking speed, g_speed)
    level.dw_hole_speed     = 800;   // the garage hole: the slowest you go through it (800: about 0.1 seconds from the wall, two frames; was 350, a sprint jump's pace; -1 = walking speed, g_speed), quicker if your jump would land sooner
    level.dw_m14_right      = 0;     // the green house's upstairs M14 (for its MP5): this far right of the middle of its board
    level.dw_nades_right    = 0;     // the green house's grenades (for its B23R): this far right of the middle of their board
    level.dw_nades_in       = 1.5;   // the green house's grenades: this much further in toward their board (they stuck out; more = flatter)
    level.fr_wallbuy_front_only = 1; // the grenades (and M14s) can't be bought from the other side of their wall (user, 2026-11-22)
    level.dw_balcony_door_model = "p6_zm_door_brown";  // the door copied into the green house's upstairs balcony doorway
    dw_board_sizes();                // the guns' sizes for boards over map wall-buys (dw_replace_wallbuy)
    level.dw_board_sink = 2;         // a board over a map wall-buy: its back this far into the wall (less of it shows)
    level.dw_spawn_reach    = 900;

    // ---- Paste the lines from setup mode here ----
    // The M14 (on the bus).
    level.dw_wall_origin = ( -117, -170, 3 );  level.dw_wall_yaw = 104;
    // The green house's own M14, downstairs on its front wall (zones off and House Only: below).
    level.dw_green_m14_origin = ( -645, 258, 0 );  level.dw_green_m14_yaw = -20;
    // Grenades wall-buy in the garage (Crouch + Use in setup mode).
    level.dw_nade_origin = ( -950, 280, 2 );  level.dw_nade_yaw = -109;
    // The wooden board the M14 hangs on (Nuketown's wall-buy board), flat on the wall behind it: its
    // model, how far it's turned from the gun (if it's on its side) and moved up.
    level.dw_board = array( "p6_zm_wallbuy_board_01", 0, 0 );
    // The map's own wall-buys nearest the driveway that are covered with a board (and can't be bought):
    // none. The game's M14 and Olympia by the bus stay as they are; they're well across wall 0 (the
    // fence), out of the room's reach, so they don't count toward the start points either.
    level.dw_covered = [];
    // One spawn per player (each game shuffles who gets which). Unset ones stand next to the others.
    level.pc_spawn_origins = [];
    level.pc_spawn_yaws    = [];
    level.pc_spawn_origins[0] = ( -188, -355, -60 );  level.pc_spawn_yaws[0] = 96;
    level.pc_spawn_origins[1] = ( -888, -179, -51 );  level.pc_spawn_yaws[1] = 24;
    level.pc_spawn_origins[2] = ( -977, 92, -54 );    level.pc_spawn_yaws[2] = 32;
    level.pc_spawn_origins[3] = ( -472, -145, -49 );  level.pc_spawn_yaws[3] = 119;
    // Solid player walls: each is a straight wall between two floor points.
    level.tb_barriers = [];
    level.tb_barriers[0] = array( ( -475, 194, -49 ), ( 24, -243, -53 ) );
    level.tb_barriers[1] = array( ( 118, -559, -67 ), ( 115, -526, -67 ) );
    level.tb_barriers[2] = array( ( 13, -567, -66 ), ( -1, -529, -66 ) );    // the road block, by the moved car
    level.tb_barriers[3] = array( ( -519, 269, 110 ), ( -491, 325, 78 ) );   // the green house's upstairs front window
    // Zombie walls: walls from the list above that stop zombies too.
    level.cs_zombie_walls = [];
    level.cs_zombie_walls[0] = level.tb_barriers[0];
    level.cs_zombie_walls[1] = level.tb_barriers[1];
    // (Wall 2 is players only.)
    // Moved objects: original spot, new spot, facing (then tilt: pitch, roll).
    level.pc_moves = [];
    level.pc_moves[0] = array( ( 53, 339, -32 ), ( 1, -549, -62 ), 95, 353, 0 );  // across the road
    // Objects that stay where the map has them: moves of them are dropped (this session's too).
    level.dw_unmoved = array( ( -842, 63, -59 ), ( -844, 60, -61 ), ( -212, -420, -60 ) );  // the garage perk spot's prop and its collision; the couch (its spot is set below)
    // Copied objects: model, spot, facing (then tilt: pitch, roll).
    level.pc_copies = [];
    // (Wall 0 has a fence along it: dw_fences.) The doors, charred planks and wood piles
    // that were copied here are taken out of this session's saved copies (and a stray copy at wall 2).
    level.pc_removed_copy_models = array( "door_white", "burnt", "debris_wood_pile" );
    // The fences on the ground: Nuketown's white picket fence. The balcony's (zones off): Nuketown's
    // charred planks (burnt, with embers: the wall 0 fence's first pieces), boards 69 long and 19 high
    // on their edges, end to end along the wall and three high, about 57 (level.dw_fence_stacks: the
    // heights each board is put at). level.dw_fence_spans: a board's length, from the model, for if
    // the game can't measure it.
    level.dw_picket_models = array( "p6_zm_white_fence_6_01", "p6_zm_white_fence_6_02" );
    level.dw_balcony_fence_models = array( "p6_zm_wood_plank_burnt_64" );
    level.dw_fence_spans = [];
    level.dw_fence_spans["p6_zm_wood_plank_burnt_64"] = 69;
    level.dw_fence_stacks = [];
    level.dw_fence_stacks["p6_zm_wood_plank_burnt_64"] = array( 0, 19, 38 );
    // Fences along walls (just looks: the walls do the stopping), its sections end to end along the
    // wall. Each: the wall, the models used along it in turn, how many sections (0 = as many as cover the wall, squeezed to fit;
    // otherwise that many, spread evenly from one end of the wall to the other), how far it's shifted to the left (as seen
    // from the driveway), how far up or down, 1 to stop where it reaches rocks (or anything else
    // standing on the ground along the wall), how far each picket is turned (0: as the wall runs), how
    // many pickets more than fill the wall (the row stays centred on it), and 1 to close the gaps at
    // its ends: on the left (as seen from the driveway) more pickets angle off to the nearest thing
    // standing there (rocks), on the right they carry straight on until they reach something (a fence).
    // Optional last: the height each picket's floor is looked for from (it stands on what's under that).
    level.dw_fences = [];
    level.dw_fences[0] = array( level.tb_barriers[0], level.dw_picket_models, 0, 10, 0, 1, 0, 0, 0 );
    // Walls taken out (also from this session's saved walls): the old wall 2 across the road, with its
    // doors and fence (zombies vaulted it: too hard).
    level.cs_removed_walls = [];
    level.cs_removed_walls[0] = array( ( -257, -418, -59 ), ( -88, -418, -66 ) );
    level.cs_removed_copy_spots = array( ( -285, -414, -57 ), ( -167, -405, -59 ), ( -148, -418, -61 ) );
    // Walls zombies come through (they vault a fence along one: dw_vault_watch): none now.
    level.dw_open_walls = [];
    // Low debris could go here: model, spot (put on the ground), facing,
    // then tilt: pitch, roll.
    level.dw_debris = [];

    // ---- Zones: picked in the menu (the top of Challenge). Each starts from the lines above. ----
    // (Map wall-buys in level.dw_covered get a board: the ones nearest the driveway, whatever the zone.)
    level.dw_cover_near = scripts\zm\bfr::dw_spawns_middle();

    // Zone A: the green house only, both floors (the stairs door open, the balcony door shut). Players
    // start inside; the garage's hole doesn't take you through (dw_garage_hole: zones off only). None of
    // the driveway's walls: only the upstairs window's. Its zombies come from the same areas as ever
    // (the green house, its backyard, the cul-de-sac), within dw_spawn_reach of the green house. Double
    // Tap (Magic) where it's set in this zone's setup mode; the Mystery Box in the green house as above.
    if ( level.fr_zone == 1 )
    {
        level.pc_spawn_origins = [];
        level.pc_spawn_yaws    = [];
        level.pc_spawn_origins[0] = ( -640, 448, 0 );  level.pc_spawn_yaws[0] = 130;
        level.pc_spawn_origins[1] = ( -896, 448, 0 );  level.pc_spawn_yaws[1] = 20;
        level.pc_spawn_origins[2] = ( -520, 552, 0 );  level.pc_spawn_yaws[2] = 190;
        level.pc_spawn_origins[3] = ( -776, 664, 0 );  level.pc_spawn_yaws[3] = 298;
        level.tb_barriers = array( level.tb_barriers[3] );  // the upstairs front window
        level.cs_zombie_walls = [];
        level.dw_fences = [];
        level.cs_removed_walls = [];
        // The M14 downstairs on the front wall (on its board: dw_wall_board), as with zones off, in place
        // of the bus's; nothing on the upstairs MP5's board (dw_green_wallbuys).
        level.dw_wall_origin = level.dw_green_m14_origin;  level.dw_wall_yaw = level.dw_green_m14_yaw;
        level.fr_buys_skip = array( "nades" );  // (the garage's grenades: out of reach)
        // (Beta 1.1, the user: controlled spawns. The only ways in: the kitchen door's and the balcony door's
        // windows, and the garage's hole into the kitchen, boarded (its zombies come from the garage). The
        // map's climbs out through the garage's hole, in at the front balcony's window, the rock window at
        // the top of the stairs and the other upstairs window, and up onto the front balcony are cut (a
        // zombie that starts one is sent again from another spot: dw_climb_cut).)
        level.dw_cut_climbs = array( ( -859, 382, -49 ), ( -471, 290, 78 ), ( -407, 343, -51 ), ( -517, 661, 80 ), ( -885, 794, 80 ), ( -902, 309, 160 ) );
        // (Its zombies come from the spawn behind the garage (through the garage's hole) and one added in
        // the backyard (to the kitchen door, the balcony or the garage): none by the rock behind the house
        // or out on the cul-de-sac, beta 1.1, the user.)
        level.dw_skip_spots = array( ( -751, 1409, 0 ), ( -636, 1418, 0 ), ( 47, 965, 0 ) );
        level.dw_yard = 1;
    }

    // Zone B: the driveway and the garage, just as with zones off, but the garage's hole doesn't take you
    // through to the green house, and there's no Mystery Box even with Magic (its spot is in the green
    // house).
    if ( level.fr_zone == 2 )
    {
        level.nk_box_off = 1;
        level.fr_buys_skip = array( "green_nades", "green_m14" );  // (the green house's: out of reach)
        // The road block as with zones off: closer in, with the barbed wire barricade on it in place of
        // the armoire (which stays where the map has it). The old road block goes (this session's too).
        level.cs_removed_walls[level.cs_removed_walls.size] = level.tb_barriers[2];
        level.tb_barriers[2] = array( ( -41, -527, -65 ), ( -44, -567, -65 ) );
        level.dw_unmoved[level.dw_unmoved.size] = level.pc_moves[0][0];  // the armoire
        level.pc_moves = [];
        level.dw_fences[1] = array( level.tb_barriers[2], array( "mlv/p6_zm_nuked_barbwire_barricade" ), 1, 0, 0, 0, 0, 0, 0 );
    }

    // Zones off: the green house's own M14 downstairs on its front wall (on a board: dw_wall_board), the
    // bus's M14 still on the bus, and nothing on the upstairs MP5's board (dw_green_wallbuys). Two players
    // start in the green house, two in the driveway. The upstairs front window is open: you climb out
    // onto the balcony and jump down to the driveway; walls 3 and 4 close off the rest, with picket
    // fences up on the balcony along its north and east edges to show it. The armoire stays where the
    // map has it, and a fence stands on its wall across the road instead, moved in closer than wall 2 was.
    if ( level.fr_zone == 0 )
    {
        level.dw_bus_origin = level.dw_wall_origin;  level.dw_bus_yaw = level.dw_wall_yaw;  // the bus keeps its M14 too (dw_bus_m14)
        level.dw_wall_origin = level.dw_green_m14_origin;  level.dw_wall_yaw = level.dw_green_m14_yaw;
        level.pc_spawn_origins[0] = ( -961, 686, -54 );  level.pc_spawn_yaws[0] = 299;  // in the green house
        level.pc_spawn_origins[1] = ( -640, 448, 0 );    level.pc_spawn_yaws[1] = 130;  // in the green house (House Only's player 1)
        // (2 and 3: the driveway's, above.) Zombie spawns are still picked round the middle of the
        // driveway's spawns as they were (dw_spawns_middle), not pulled over to the green house.
        level.dw_middle_at = ( -631, -147, -54 );
        level.dw_cut_climbs = array( ( -885, 794, 80 ), ( -407, 343, -51 ) );  // (no rock window at the top of the stairs, beta 1.1; nor the climb up onto the front balcony: it lands in its zombie wall, dw_front_walls)
        // (2026-11-21, the user: the driveway's own spawns (as in Driveway) plus House Only's backyard spawn,
        // half and half (dw_create_spawner_list: level.dw_even_yard). None on the cul-de-sac (its zombies
        // jumped up onto the balcony), none by the rock, and not House Only's garage one (the garage's hole
        // is the players' jump through). The backyard's split evenly between the kitchen door and the back
        // balcony's door (dw_goal: dw_yard_way).)
        level.dw_skip_spots = array( ( -751, 1409, 0 ), ( -636, 1418, 0 ), ( 47, 965, 0 ) );
        level.dw_yard = 1;
        level.dw_even_yard = 1;
        // The old road block and the upstairs front window's wall go (this session's saved walls too).
        level.cs_removed_walls[level.cs_removed_walls.size] = level.tb_barriers[2];
        level.cs_removed_walls[level.cs_removed_walls.size] = level.tb_barriers[3];
        level.tb_barriers[2] = array( ( -41, -527, -65 ), ( -44, -567, -65 ) );   // the road block, closer: a fence in place of the armoire
        level.tb_barriers[3] = array( ( -456, 420, -57 ), ( -379, 389, -52 ) );   // under the balcony
        // Along the house under the balcony: set at ( -397, 362, -52 ) to ( -448, 212, -62 ), moved 25 in
        // toward the house, just behind the balcony's east fence (this session's saved one too).
        level.tb_barriers[4] = array( ( -421, 370, -55 ), ( -472, 220, -62 ) );
        level.dw_moved_walls = array( array( array( ( -397, 362, -52 ), ( -448, 212, -62 ) ), level.tb_barriers[4] ) );
        level.dw_unmoved[level.dw_unmoved.size] = level.pc_moves[0][0];       // the armoire
        level.dw_unmoved[level.dw_unmoved.size] = ( -502, 362, -57 );         // the white door (moved onto the balcony by accident)
        level.dw_unmoved[level.dw_unmoved.size] = ( -432, 340, 85 );          // something unseen by the balcony (moved with it)
        level.pc_moves = [];
        // Its fence: Nuketown's barbed wire barricade, one, centred on the wall (it's about 132 long, 48
        // high and 42 deep, so it reaches out past the wall's ends either side).
        level.dw_fences[1] = array( level.tb_barriers[2], array( "mlv/p6_zm_nuked_barbwire_barricade" ), 1, 0, 0, 0, 0, 0, 0 );
        boards = level.dw_balcony_fence_models;
        // The balcony's two, up on the balcony (its floor about 74), open to the south where you jump down.
        // Looked for from 120 down; a piece lower than 40 (down on the ground) or higher than 90 (the
        // house) is left out, or with nothing found under it stands level with the nearest one that
        // did (along the east side from about y 310 to 400 bullets go through the balcony), keeping the
        // row straight. Its east side: wall 4's line moved in 35 so it runs through where the white door
        // stood on the balcony (( -463, 277, 72 ), the door's own facing, along the house), from the
        // south end up to the corner. Its north side: from that corner square to it, back about 62 to
        // the house (the balcony's about 60 across; the house wall runs from about ( -476, 432 ) to
        // ( -516, 300 )).
        level.dw_fences[2] = array( array( ( -421, 400, -50 ), ( -480, 420, -50 ) ), boards, 0, 0, 0, 0, 0, 0, 0, 120, 40, 1 );
        level.dw_fences[3] = array( array( ( -421, 400, -50 ), ( -481, 223, -62 ) ), boards, 0, 0, 0, 0, 0, 0, 0, 120, 40, 1 );
    }
    // ==============================================================================

    // The Candy Shop's setup mode, with this room's names.
    level.cs_prefix = "dw";
    level.cs_setup_title = "GREEN HOUSE SETUP MODE";
    level.pc_spawn_slots = 4;
    level.pc_next_slot = 0;

    // Setup mode saves this session's spots in dvars (each zone its own: zones off keeps the names it had).
    sfx = "_z" + level.fr_zone;
    level.dw_zone_sfx = "";

    if ( level.fr_zone > 0 )
    {
        level.cs_setup_title = "GREEN HOUSE " + scripts\zm\bfr::fr_zone_name() + " SETUP MODE";
        level.dw_zone_sfx = sfx;
    }

    level.pc_dvar_suffix = "_dw" + sfx;
    level.cs_dv_sfx = level.dw_zone_sfx;
    level.fr_barrier_dvar = "dw_barriers" + sfx;
    level.cs_zombie_dvar = "dw_zombie_walls" + sfx;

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

    captured = scripts\zm\bfr::fr_parse_dvar( "dw_wall" + level.dw_zone_sfx );

    if ( isdefined( captured ) )
    {
        level.dw_wall_origin = captured.origin;
        level.dw_wall_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "dw_nades" + level.dw_zone_sfx );

    if ( isdefined( captured ) )
    {
        level.dw_nade_origin = captured.origin;
        level.dw_nade_yaw = captured.yaw;
    }

    // Grenades: the map's own frag grenades, with Semtex's outline (as on C-D Street; there's no frag
    // outline). With them to buy, the default start round goes up with more players (fr_auto_round).
    level.cs_nade_weapon = "frag_grenade_zm";
    level.cs_nade_chalk  = "sticky_grenade_zm";
    level.cs_nade_reach  = 96;
    level.cs_nade_origin = level.dw_nade_origin;
    level.cs_nade_yaw    = level.dw_nade_yaw;
    level.fr_has_grenades = isdefined( level.cs_nade_origin );
    scripts\zm\bfr::fr_precache_wall_weapon( level.cs_nade_weapon );
    precachemodel( level.dw_board[0] );

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.fr_barrier_dvar ) );

    if ( isdefined( captured_walls ) )
        level.tb_barriers = captured_walls;

    scripts\zm\bfr::cs_drop_removed_walls( isdefined( captured_walls ) );

    // Walls moved since they were set (level.dw_moved_walls: [ as set, moved to ]): this session's
    // saved ones too.
    if ( isdefined( level.dw_moved_walls ) )
    {
        moved = 0;

        for ( i = 0; i < level.dw_moved_walls.size; i++ )
        {
            k = scripts\zm\bfr::cs_wall_in_list( level.dw_moved_walls[i][0], level.tb_barriers );

            if ( k >= 0 )
            {
                level.tb_barriers[k] = level.dw_moved_walls[i][1];
                moved = 1;
            }
        }

        if ( moved && isdefined( captured_walls ) )
            scripts\zm\bfr::tb_save_barriers_dvar();
    }

    captured_walls = scripts\zm\bfr::tb_parse_barriers( getdvar( level.cs_zombie_dvar ) );

    if ( isdefined( captured_walls ) )
        level.cs_zombie_walls = captured_walls;

    dw_open_zombie_walls( isdefined( captured_walls ) );

    captured_copies = scripts\zm\bfr::pc_parse_copies( getdvar( scripts\zm\bfr::pc_dvar( "pc_copies" ) ) );

    if ( isdefined( captured_copies ) )
        level.pc_copies = captured_copies;

    scripts\zm\bfr::pc_drop_removed_copies( isdefined( captured_copies ) );
    scripts\zm\bfr::cs_drop_removed_copy_spots( isdefined( captured_copies ) );
    scripts\zm\bfr::cs_restore_copies( isdefined( captured_copies ) );

    for ( i = 0; i < level.pc_copies.size; i++ )
        precachemodel( level.pc_copies[i][0] );

    for ( i = 0; i < level.dw_debris.size; i++ )
        precachemodel( level.dw_debris[i][0] );

    for ( i = 0; i < level.dw_fences.size; i++ )
    {
        for ( k = 0; k < level.dw_fences[i][1].size; k++ )
            precachemodel( level.dw_fences[i][1][k] );
    }

    captured_moves = scripts\zm\bfr::pc_parse_moves( getdvar( scripts\zm\bfr::pc_dvar( "pc_moves" ) ) );

    if ( isdefined( captured_moves ) )
        level.pc_moves = captured_moves;

    // The M14 moved with Lethal in setup mode: the whole wall-buy goes there (its outline and buy area
    // too, not just the gun), and the move itself is dropped.
    for ( i = 0; i < level.pc_moves.size; i++ )
    {
        if ( isdefined( level.dw_wall_origin ) && distance( level.pc_moves[i][0], level.dw_wall_origin ) < 8 )
        {
            level.dw_wall_origin = level.pc_moves[i][1];
            level.dw_wall_yaw = level.pc_moves[i][2];
            setdvar( "dw_wall" + level.dw_zone_sfx, level.dw_wall_origin[0] + " " + level.dw_wall_origin[1] + " " + level.dw_wall_origin[2] + " " + level.dw_wall_yaw );
            level.dw_unmoved[level.dw_unmoved.size] = level.pc_moves[i][0];
        }
    }

    kept = [];

    for ( i = 0; i < level.pc_moves.size; i++ )
    {
        if ( scripts\zm\bfr::nk_spot_listed( level.pc_moves[i][0], level.dw_unmoved, 8 ) < 0 )
            kept[kept.size] = level.pc_moves[i];
    }

    if ( kept.size != level.pc_moves.size )
    {
        level.pc_moves = kept;

        if ( isdefined( captured_moves ) )
            scripts\zm\bfr::gr_write_moves_dvar();
    }

    level.fr_wall_origin = level.dw_wall_origin;
    level.fr_wall_yaw = level.dw_wall_yaw;

    // The M14 hangs on a board (dw_wall_board: its back 1.2 into the wall, its face 5.2 out): its chalk
    // on the board's face (0.2 off it), the gun just clear of it.
    if ( isdefined( level.dw_wall_origin ) )
    {
        m14_out = anglestoforward( ( 0, level.dw_wall_yaw + 90, 0 ) );
        level.fr_wall_origin = level.dw_wall_origin + m14_out * ( 5.4 - level.fr_wall_offset );
        level.fr_model_out["main"] = dw_model_back( "m14_zm" ) + 0.1 - 0.2;
    }

    level.fr_spawn_origin = level.pc_spawn_origins[0];
    level.fr_spawn_yaw = level.pc_spawn_yaws[0];
    level.cs_info_func = ::dw_info_rows;

    level.tb_walls_from_floor = 1;
    level.pc_zombie_walls = scripts\zm\bfr::cs_marked_zombie_walls();

    // Setup mode until player 1's spawn is set (or "set dw_setup 1").
    level.fr_setup_mode = !isdefined( level.fr_spawn_origin ) || getdvar( "dw_setup" ) == "1";
    level.fr_spawn_func = scripts\zm\bfr::cs_on_spawn;
    level.fr_setup_func = scripts\zm\bfr::cs_setup_think;
    level.cs_dt_func = ::nk_capture_dt;
    level.cs_controls = nk_keys_pre() + "Prone + Use = Double Tap where you aim     Prone + ADS + Use = take out a mannequin";

    // Mannequins taken out in setup mode (Prone + ADS + Use at one), saved with the First Rooms
    // settings as the Driveway's own: they never show up here (Yellow House keeps its own).
    level.cs_door_func = ::nk_aim_mannequin;
    level.nk_mannequin_key = "dw_mannequins";
    // (Beta 1.1: the house's three, set in setup mode, the one on the back balcony by its window and the
    // kitchen's.)
    level.nk_removed_mannequins = array( ( -991, 523, -57 ), ( -843, 668, -56 ), ( -499, 558, -56 ), ( -1184, 527, 77 ), ( -842, 310, -55 ), ( -720, 320, -53 ), ( -751, 337, -52 ) );
    level.nk_pasted_mannequins = level.nk_removed_mannequins;
    level.nk_saved_mannequins = nk_parse_points( scripts\zm\bfr::fr_get( level.nk_mannequin_key ) );

    for ( i = 0; i < level.nk_saved_mannequins.size; i++ )
    {
        if ( scripts\zm\bfr::nk_spot_listed( level.nk_saved_mannequins[i], level.nk_removed_mannequins, 24 ) < 0 )
            level.nk_removed_mannequins[level.nk_removed_mannequins.size] = level.nk_saved_mannequins[i];
    }

    precachemodel( "collision_player_32x32x128" );
    precachemodel( "zm_collision_perks1" );
    precachemodel( "collision_wall_64x64x10_standard" );  // (the green house's balcony door: dw_balcony_door)
    precachemodel( level.dw_balcony_door_model );

    level thread nk_no_box();
    level thread scripts\zm\bfr::cd_spawn_grenades();
    level thread dw_wall_board();
    level thread dw_bus_m14();
    level thread dw_cover_wallbuys();
    level thread dw_spawn_debris();
    level.dw_middle = scripts\zm\bfr::dw_spawns_middle();
    level thread dw_build_fences();

    if ( level.fr_zone == 0 )
    {
        level thread dw_garage_hole();          // through to the green house (zones off only)
        level thread dw_front_walls();
    }

    // (Beta 1.1, the user: windows at the balcony door and downstairs by the box, Default and House Only.
    // Nuketown has no barricades of its own: built ones, Nuketown's charred planks for boards.)
    if ( level.fr_zone < 2 )
    {
        level.dw_win = 1;
        level.gr_bars = [];
        level.dw_vault_centre = 1;  // (lined up on the doorway's middle, from 50 out, the furthest-in take)
        level.dw_vault_from = 50;
        level.dw_vault_one = 1;
        level.dw_no_vault_out = 1;
        precachemodel( "p6_zm_wood_plank_thick_ember_64" );
        precachemodel( level.dw_picket_models[0] );
        precachemodel( level.dw_picket_models[1] );
        precachemodel( "collision_wall_64x64x10_standard" );
        level thread dw_doors();
        level thread dw_clear_stairs();
    }

    level thread scripts\zm\bfr::dw_vault_watch();

    level thread dw_green_wallbuys();
    level thread dw_balcony_door();
    level thread nk_remove_mannequins();
    level thread dw_open_doors();
    level thread dw_spawn_setup();
    level thread scripts\zm\bfr::tb_build_saved_barriers();
    level thread scripts\zm\bfr::pc_build_zombie_walls();   // not in setup mode
    level thread scripts\zm\bfr::pc_apply_moves();
    level thread scripts\zm\bfr::pc_apply_copies();
    flag_set( "fr_challenge_ready" );
}

// The hole in the garage's wall into the green house, by the grenades, that zombies hop through (the
// map's zm_mantle_over_40, one each way: where it starts, where it comes out). A player who jumps at
// it goes through (dw_hole_watch, dw_hop_through).
dw_garage_hole()
{
    level endon( "end_game" );
    scripts\zm\bfr::fr_wait_setup();

    // (By the grenades: the map's zm_mantle_over_40 through it, its bottom about 40 up.)
    level.dw_hole_sides = [];
    level.dw_hole_sides[0] = array( ( -924.02, 297.62, -26 ), ( -895.29, 376.55, -26 ) );  // garage -> green house
    level.dw_hole_sides[1] = array( ( -859.14, 382.46, -26 ), ( -887.87, 303.53, -26 ) );  // green house -> garage

    // Every player (ones who join later too) gets the jump watch.
    for ( ;; )
    {
        players = get_players();

        for ( p = 0; p < players.size; p++ )
        {
            if ( !is_true( players[p].dw_hole_watched ) )
            {
                players[p].dw_hole_watched = 1;
                players[p] thread dw_hole_watch();
            }
        }

        wait 0.5;
    }
}

// Every frame: jumping (the button held, or already in the air, so a quick tap still counts once
// you're off the ground) at the hole takes you through.
dw_hole_watch()
{
    self endon( "disconnect" );
    self thread dw_hole_hint();

    for ( ;; )
    {
        wait 0.05;

        if ( !is_player_valid( self ) || is_true( self.dw_through_hole ) )
            continue;

        if ( self isonground() && !self jumpbuttonpressed() )
            continue;

        s = self dw_hole_side();

        if ( isdefined( s ) )
            self thread dw_hop_through( level.dw_hole_sides[s][1], s );
    }
}

// A prompt like the game's own buy prompts, under the crosshair, "Jump through", while you're right where
// a jump takes you through the hole (dw_hole_side: up against the wall in front of it, looking through),
// from either side. Gone once the game's over.
dw_hole_hint()
{
    self endon( "disconnect" );

    hint = newclienthudelem( self );
    hint.hidewhenindemo = 1;  // (no BFR HUD in films, clips and renders: only the player's name, v1.17)
    hint.archived = 0;  // (the menu's element pool, like the start messages)
    hint.alignx = "center";
    hint.aligny = "middle";
    hint.horzalign = "center";
    hint.vertalign = "middle";
    hint.x = 0;
    hint.y = 70;
    hint.font = "default";
    hint.fontscale = 1.5;
    hint.color = ( 1, 1, 1 );
    hint.foreground = 1;
    hint.hidewheninmenu = 1;
    hint.alpha = 0;
    hint settext( "Jump through" );
    shown = 0;

    for ( ;; )
    {
        wait 0.1;

        if ( is_true( level.intermission ) )
        {
            hint destroy();
            return;
        }

        near = is_player_valid( self ) && !is_true( self.dw_through_hole ) && isdefined( self dw_hole_side() );

        if ( near == shown )
            continue;

        shown = near;
        hint fadeovertime( 0.2 );

        if ( near )
            hint.alpha = 1;
        else
            hint.alpha = 0;
    }
}

// Which side of the hole you're at, or undefined: in front of it anywhere across it (the map's two ways
// through are about 32 apart, one each way: within 28 to either side of either of them, and within 64
// of either's end on your side), right up against the wall there (moved 20 toward the hole, from your
// feet or from 18 up, you'd be stopped short) and looking through it.
dw_hole_side()
{
    for ( s = 0; s < level.dw_hole_sides.size; s++ )
    {
        from = level.dw_hole_sides[s][0];
        to = level.dw_hole_sides[s][1];
        other = level.dw_hole_sides[1 - s];  // (the other way through: its end is on this side)

        if ( abs( self.origin[2] - from[2] ) > 60 )
            continue;

        if ( distance2d( self.origin, from ) > 64 && distance2d( self.origin, other[1] ) > 64 )
            continue;

        way = vectornormalize( ( to[0] - from[0], to[1] - from[1], 0 ) );
        across = ( 0 - way[1], way[0], 0 );
        off = abs( vectordot( ( self.origin[0] - from[0], self.origin[1] - from[1], 0 ), across ) );
        off_other = abs( vectordot( ( self.origin[0] - other[1][0], self.origin[1] - other[1][1], 0 ), across ) );

        if ( off > 28 && off_other > 28 )
            continue;

        against = 0;
        lifts = array( 2, 18 );

        for ( i = 0; i < lifts.size && !against; i++ )
        {
            start = self.origin + ( 0, 0, lifts[i] );
            stop = playerphysicstrace( start, start + way * 20 );

            if ( distance2d( stop, start ) <= 19 )
                against = 1;
        }

        if ( !against )
            continue;

        view = self getplayerangles();

        if ( vectordot( anglestoforward( ( 0, view[1], 0 ) ), way ) < 0.3 )
            continue;

        return s;
    }

    return undefined;
}

// Inside the green house: its B23R sells grenades (like the garage's) and its MP5 (upstairs) an M14. Each
// game wall-buy's buy is taken off and the new one put on its spot (the map's chalk stays: it's drawn
// by the game's client).
dw_green_wallbuys()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );
    flag_wait( "zones_initialized" );
    wait 0.1;

    while ( !isdefined( level._spawned_wallbuys ) )
        wait 0.05;

    inside = ( -480, 492, -43 );  // (the green house's first floor)
    text = "";
    b23r = scripts\zm\bfr::dn_closest_wallbuy( "beretta93r_zm", inside );

    // (Default and House Only: the grenades on the wall between the two bookshelves upstairs (measured
    // in game), and the B23R's buy taken off, beta 1.1, the user.)
    if ( isdefined( b23r ) && level.fr_zone <= 1 )
    {
        scripts\zm\bfr::fr_wb_take_off( b23r );
        scripts\zm\bfr::fr_spawn_wallbuy( ( -690.6, 526, 138 ), 70, level.cs_nade_weapon, "green_nades", level.cs_nade_chalk, 1, level.cs_nade_reach );
        text = "B23R: off, grenades between the shelves";
    }
    else if ( isdefined( b23r ) )
    {
        scripts\zm\bfr::fr_swap_wallbuy( b23r, scripts\zm\bfr::dn_wallbuy_spot( b23r ), level.cs_nade_weapon, "green_nades", level.cs_nade_chalk, 1, level.cs_nade_reach );
        text = "B23R: grenades";
    }
    else
        text = "B23R: not found";

    mp5 = scripts\zm\bfr::dn_closest_wallbuy( "mp5k_zm", inside );

    // Zones off and House Only: the M14 is downstairs (the challenge's own), so the MP5's board stays up
    // there with nothing on it.
    if ( isdefined( mp5 ) && level.fr_zone <= 1 )
    {
        scripts\zm\bfr::fr_wb_take_off( mp5 );
        text = text + ", MP5: off";
    }
    else if ( isdefined( mp5 ) )
    {
        scripts\zm\bfr::fr_swap_wallbuy( mp5, scripts\zm\bfr::dn_wallbuy_spot( mp5 ), "m14_zm", "green_m14", "m14_zm", 1 );
        text = text + ", MP5: M14";
    }
    else
        text = text + ", MP5: not found";

    level.dw_b23r_text = text;
    scripts\zm\bfr::cs_setup_hud_update_all();
}

// The green house's upstairs doorway out onto its balcony (west side): shut with a thin wall that stops
// players and zombies (zombies jump up onto the balcony from the yards). Found in the game: from inside
// the upstairs, traces go straight out through the west wall (the house is turned: the wall runs at
// yaw 70) at every 4 along it; the doorway is the gap where they go much further than the wall, the
// one nearest the middle. A copy of a door (level.dw_balcony_door_model) is centred in its frame, and the
// thin wall stands flat in the door's line across the frame (the wall not in setup mode).
dw_balcony_door()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;

    along = anglestoforward( ( 0, 70, 0 ) );
    out = anglestoforward( ( 0, 160, 0 ) );
    base = ( -1000, 590, 100 );  // (upstairs, about 20 above its floor: under the windows' sills)
    reach = 220;
    dist = [];
    offs = [];

    for ( o = -200; o <= 200; o = o + 4 )
    {
        start = base + along * o;
        t = bullettrace( start, start + out * reach, 0, undefined );
        dist[dist.size] = t["fraction"] * reach;
        offs[offs.size] = o;
    }

    // The wall: where most of the traces stop (the middle value of them all).
    sorted = [];

    for ( i = 0; i < dist.size; i++ )
    {
        k = sorted.size;

        while ( k > 0 && sorted[k - 1] > dist[i] )
        {
            sorted[k] = sorted[k - 1];
            k--;
        }

        sorted[k] = dist[i];
    }

    wall = sorted[int( sorted.size / 2 )];

    // Gaps: runs of traces going 30 past the wall, 24 to 90 wide, walled at both ends. The nearest the
    // middle.
    best = undefined;
    best_lo = 0;
    best_hi = 0;
    i = 0;

    while ( i < dist.size )
    {
        if ( dist[i] <= wall + 30 )
        {
            i++;
            continue;
        }

        lo = i;

        while ( i < dist.size && dist[i] > wall + 30 )
            i++;

        hi = i - 1;
        width = offs[hi] - offs[lo] + 4;

        if ( lo == 0 || i >= dist.size || width < 24 || width > 90 )
            continue;

        mid = abs( ( offs[lo] + offs[hi] ) / 2 );

        if ( !isdefined( best ) || mid < best )
        {
            best = mid;
            best_lo = offs[lo] - 2;
            best_hi = offs[hi] + 2;
        }
    }

    if ( !isdefined( best ) )
    {
        level.dw_balcony_text = "balcony door: NOT FOUND";
        scripts\zm\bfr::cs_setup_hud_update_all();
        return;
    }

    // Its floor, just inside the doorway's middle.
    gap = base + along * ( ( best_lo + best_hi ) / 2 ) + out * ( wall + 4 );
    down = bullettrace( gap + ( 0, 0, 20 ), gap - ( 0, 0, 120 ), 0, undefined );
    floor_z = gap[2] - 20;

    if ( down["fraction"] < 1 )
        floor_z = down["position"][2];

    gap = ( gap[0], gap[1], floor_z );

    // (Beta 1.1: Default and House Only, a window in it. Zombies up on the balcony tear its boards and
    // climb in, as at the Diner's doors. A solid panel keeps players in.)
    if ( is_true( level.dw_win ) && !level.fr_setup_mode )
    {
        a = base + along * ( ( best_lo + best_hi ) / 2 ) + out * wall;
        a = ( a[0], a[1], floor_z );
        width = best_hi - best_lo;
        bar = scripts\zm\bfr::gr_make_barricade( a, 160, width / 2, floor_z + 63, floor_z );
        level.gr_bars[level.gr_bars.size] = bar;
        level.dw_balc_bar = bar;
        level.dw_open_walls[level.dw_open_walls.size] = array( a - along * ( width / 2 ), a + along * ( width / 2 ), a - bar.out * 60, 1 );
        level thread scripts\zm\bfr::dn_four_panel( bar );
        dw_pickets( a, along, width );
        return;
    }

    // A copy of the green house's brown door (the one at the top of its stairs), its width along the
    // wall, then centred in the frame it stands in (gr_center_door_in_frame, as the Yellow House's
    // copied door is).
    t = spawn( "script_model", gap - ( 0, 0, 10000 ) );
    t.angles = ( 0, 0, 0 );
    t setmodel( level.dw_balcony_door_model );
    mins = t getmins();
    maxs = t getmaxs();
    t delete();

    yaw = 70;

    if ( maxs[1] - mins[1] > maxs[0] - mins[0] )
        yaw = 160;  // (its width along its right side)

    door = spawn( "script_model", gap );
    door.angles = ( 0, yaw, 0 );
    door setmodel( level.dw_balcony_door_model );
    door.pc_no_move = 1;
    frame = scripts\zm\bfr::gr_center_door_in_frame( door, array( gap, gap ) );

    level.dw_balcony_text = "balcony door: " + int( frame[4] ) + " wide, shut";
    scripts\zm\bfr::cs_setup_hud_update_all();

    if ( level.fr_setup_mode )
        return;

    // The thin wall: across the frame's width, flat in the door's line, from its floor (it stops players
    // and zombies). Its pieces are 64 wide: their middles 32 in from each side.
    u = frame[0];
    v = frame[1];
    half = frame[4] / 2 - 32;

    if ( half < 1 )
        half = 1;

    a = u * ( frame[2] - half ) + v * frame[3];
    b = u * ( frame[2] + half ) + v * frame[3];
    scripts\zm\bfr::cs_build_one_thin_wall( array( ( a[0], a[1], frame[5] ), ( b[0], b[1], frame[5] ), 0, 0 ) );
}

// The green house's barriers built a moment after the round logic starts: its kitchen door to the
// backyard, open, with a window in it (boards outside, a low white picket fence zombies climb over, a
// solid panel for players: they tear in and climb in, as at the Diner's doors), and in House Only the
// garage's hole into the kitchen, boarded on the garage's side (its climb in is the map's own, played as
// a window's once the boards are off: dw_hole_in). (The front door stays shut, beta 1.1, the user.)
dw_doors()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;

    if ( level.fr_setup_mode )
        return;

    // (The kitchen door's middle and width measured in game, from inside the opening: measured as the
    // map loads, from the door's own spot on the jamb, it came out wrong at the front door, beta 1.1.)
    back = dw_door( "openhouse1_f1_2_openhouse1_backyard", ( -981.1, 698.7, -56 ), 163, 0, 59 );
    level.dw_back_bar = back;

    if ( level.fr_zone != 1 )
        return;

    level.dw_hole_bar = scripts\zm\bfr::gr_make_barricade( ( -884.2, 342.2, -56 ), 250, 33, 14, -56 );
    level.gr_bars[level.gr_bars.size] = level.dw_hole_bar;

    // House Only: where each zombie goes in (outside each way in), by floor (dw_spawn_mix).
    for ( i = 0; i < 50 && !isdefined( level.dw_balc_bar ); i++ )
        wait 0.1;

    if ( isdefined( level.dw_balc_bar ) )
    {
        level.dw_ways = array( back.inside + back.out * 70, level.dw_balc_bar.inside + level.dw_balc_bar.out * 70, ( -924, 298, -56 ) );
        level thread dw_spawn_mix();
        level.dw_balc_bar = undefined;
    }
}

// The couch the map leaves across the back stairs up to the balcony (and its clip), taken away as the
// game clears debris, so zombies run up the stairs instead of jumping up onto the balcony.
dw_clear_stairs()
{
    flag_wait( "start_zombie_round_logic" );
    junk = getentarray( "openhouse1_upstairs_blocker", "targetname" );

    for ( i = 0; i < junk.size; i++ )
    {
        junk[i] connectpaths();
        junk[i] delete();
    }
}

dw_door( name, mid, yaw, way, width )
{
    trigs = nk_blockers( name );

    for ( i = 0; i < trigs.size; i++ )
        trigs[i] nk_open_blocker();

    flag_set( name );
    wait 1.5;  // (it swings open)
    parts = getentarray( "door_" + name, "targetname" );

    for ( i = 0; i < parts.size; i++ )
    {
        parts[i] hide();
        parts[i] notsolid();
    }

    out = anglestoforward( ( 0, yaw, 0 ) );
    dir = ( 0 - out[1], out[0], 0 );  // (along the wall)
    down = bullettrace( mid + ( 0, 0, 40 ), mid - ( 0, 0, 80 ), 0, undefined );

    // (The floor, if the trace found it near where it should be: at the front door it hit something of
    // the door's above it, and the boards, the fence and the doorway's measure all came out wrong.)
    if ( down["fraction"] < 1 && abs( down["position"][2] - mid[2] ) < 12 )
        mid = down["position"];

    bar = scripts\zm\bfr::gr_make_barricade( mid, yaw, width / 2, mid[2] + 63, mid[2] );
    level.gr_bars[level.gr_bars.size] = bar;
    level.dw_open_walls[level.dw_open_walls.size] = array( mid - dir * ( width / 2 ), mid + dir * ( width / 2 ), mid - bar.out * 60, way );
    level thread scripts\zm\bfr::dn_four_panel( bar );
    dw_pickets( mid, dir, width );
    return bar;
}

// A low white picket fence across a doorway (mid: its middle on the floor, dir: along it), sunk to about
// the height of the Diner's sandbags.
dw_pickets( mid, dir, width, first )
{
    facing = vectortoangles( dir );

    if ( !isdefined( first ) )
        first = 0;

    for ( k = first; k * 8 < width + 8; k++ )
    {
        p = mid + dir * ( k * 8 - width / 2 );
        picket = spawn( "script_model", ( p[0], p[1], mid[2] - 20 ) );
        picket.angles = ( 0, facing[1], 0 );
        picket setmodel( level.dw_picket_models[( k + 2 ) % 2] );
        picket notsolid();
    }
}

// House Only: the three ways in, each its own spawn's: the garage's to the garage's hole, the
// backyard's to the kitchen door or the balcony. The downstairs share is split evenly between the
// kitchen door and the garage's hole, so the garage's spawn is picked for half of it, all the time, as
// players move between floors (the game picks a spot from the list at random).
dw_spawn_mix()
{
    level endon( "end_game" );
    // (The garage's spawn inside the garage, by its hole, as the backyard's (dw_yard_spot): from the map's
    // own behind it, they went the long way over the roof and came late, the user, beta 1.1.)
    garage = dw_yard_spot( ( -955, 130, 0 ) );

    for ( ;; )
    {
        // (Solo: half from the garage always: to its hole downstairs, or over its roof upstairs, of 8.)
        n = 4;
        size = 8;

        // (Co-op: half from the garage too, the garage's hole and the roof's drop-in half each, against the
        // kitchen door and the balcony door: the four ways in even (the user, v1.192; 2026-11-22 had the
        // roof's at 0.7 of one, 17 in 37).)
        if ( get_players().size > 1 )
        {
            n = 1;
            size = 2;
        }

        list = [];

        for ( i = 0; i < size; i++ )
        {
            if ( i < n )
                list[i] = garage;
            else
                list[i] = dw_yard_spot();
        }

        level.zombie_spawn_locations = list;
        wait 0.05;  // (every frame: the game rebuilds its own list as zones change)
    }
}

// Default: zombie walls up on the front balcony along its east and north fences, at its floor (the
// ground's walls don't reach up there), their faces just inside the fences: none pushed off it,
// 2026-11-21, the user. Its south end stays open for the jump.
dw_front_walls()
{
    flag_wait( "start_zombie_round_logic" );

    if ( level.fr_setup_mode )
        return;

    scripts\zm\bfr::dw_front_spots();
    p = level.dw_front_land;
    e = scripts\zm\bfr::pc_flush_zombie_wall( ( -421, 400, p[2] ), ( -481, 223, p[2] ), p, 2 );
    scripts\zm\bfr::pc_spawn_zombie_wall( e[0], e[1] );
    e = scripts\zm\bfr::pc_flush_zombie_wall( ( -421, 400, p[2] ), ( -480, 420, p[2] ), p, 2 );
    scripts\zm\bfr::pc_spawn_zombie_wall( e[0], e[1] );
}

// A map wall-buy replaced: its buy taken off, a board over its chalk, and the new wall-buy
// (fr_spawn_wallbuy's weapon, slot, chalk, chalk_only, reach) in the middle of the board: its chalk on the
// board's face, its gun just in front. Then shifted right (as you face the wall) by right. upright: the
// board stood on end (its long side up and down, still flat on the wall).
// Its back sunk into the wall (level.dw_board_sink, behind the deeper of the old gun's spot and the
// wall's collision: either can stand out from the wall as you see it). Sizes from the models themselves:
// level.dw_model_mids (where each gun's middle is from its origin, along the gun and up: its chalk is
// drawn round it there), level.dw_model_backs (how far a gun reaches back from its origin) and the board
// (89 long, 19 high, 6.4 thick: from 2.2 behind its origin to 4.2 in front, its middle 1.3 back along its
// length).
dw_replace_wallbuy( w, weapon, slot, chalk, chalk_only, reach, right, upright )
{
    if ( isdefined( w.trigger_stub ) )
        maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( w.trigger_stub );

    spot = scripts\zm\bfr::dn_wallbuy_spot( w );
    yaw = spot.yaw;
    along = anglestoforward( ( 0, yaw, 0 ) );
    out = anglestoforward( ( 0, yaw + 90, 0 ) );  // out of the wall (the buy's -right)
    up = ( 0, 0, 1 );

    // The old gun's chalk: its middle.
    old_mid = dw_model_mid( w.zombie_weapon_upgrade );
    mid = spot.origin + along * old_mid[0] + up * old_mid[1];

    // Its back level.dw_board_sink into the wall: behind the deeper of the gun's spot and the wall's
    // collision (traced), so only part of its thickness shows.
    back = 0;
    trace = bullettrace( spot.origin + out * 8, spot.origin - out * 24, 0, undefined );

    if ( trace["fraction"] < 1 )
    {
        d = vectordot( trace["position"] - spot.origin, out );

        if ( d < back )
            back = d;
    }

    back = back - level.dw_board_sink;
    mid = mid + out * back;

    // The board, centred on it (its back 2.2 behind its origin).
    board_at = mid + along * 1.3 + out * 2.2;
    board_angles = ( 0, yaw + level.dw_board[1], 0 );

    if ( is_true( upright ) )
    {
        // (Pitched a quarter about its thickness: its length runs down from its origin's side.)
        board_at = mid - up * 1.3 + out * 2.2;
        board_angles = ( 90, yaw + level.dw_board[1], 0 );
    }

    board = spawn( "script_model", board_at + ( 0, 0, level.dw_board[2] ) );
    board.angles = board_angles;
    board setmodel( level.dw_board[0] );
    board.pc_no_move = 1;

    // No weapon: just the board over the old wall-buy, nothing to buy.
    if ( !isdefined( weapon ) )
        return;

    // The new wall-buy: its middle on the board's, its chalk level.dw_chalk_off (or 0.2) off the board's
    // face, its gun just clear of the face.
    if ( !isdefined( right ) )
        right = 0;

    chalk_off = 0.2;

    if ( isdefined( level.dw_chalk_off ) )
        chalk_off = level.dw_chalk_off;

    face = 6.4;
    gun_mid = dw_model_mid( weapon );
    at = mid - along * gun_mid[0] - up * gun_mid[1] + out * ( face + chalk_off ) - along * right;  // (your right, facing the wall, is -along)
    level.fr_model_out[slot] = dw_model_back( weapon ) + 0.1 - chalk_off;

    if ( slot == "green_nades" && isdefined( level.dw_nades_in ) )
        level.fr_model_out[slot] = level.fr_model_out[slot] - level.dw_nades_in;

    scripts\zm\bfr::fr_spawn_wallbuy( at, yaw, weapon, slot, chalk, chalk_only, reach );
}

// How far a wall-buy gun reaches back toward the wall from its origin (level.dw_model_backs); 1 for one
// not listed.
dw_model_back( weapon )
{
    if ( isdefined( weapon ) && isdefined( level.dw_model_backs[weapon] ) )
        return level.dw_model_backs[weapon];

    return 1;
}

// The sizes boards over map wall-buys go by (dw_replace_wallbuy), from the models themselves: each gun's
// middle from its origin (along it, up: its chalk is drawn round it there) and how far it reaches back
// toward the wall. Both Nuketown rooms.
dw_board_sizes()
{
    level.dw_model_mids = [];
    level.dw_model_mids["beretta93r_zm"]   = ( -7.4, -1.7, 0 );
    level.dw_model_mids["mp5k_zm"]         = ( -3.9, -1.4, 0 );
    level.dw_model_mids["m16_zm"]          = ( -3.3, -1.7, 0 );
    level.dw_model_mids["rottweil72_zm"]   = ( 0.3, -3.6, 0 );
    level.dw_model_mids["m14_zm"]          = ( 0.2, -2.3, 0 );
    level.dw_model_mids["frag_grenade_zm"] = ( 0, 0.7, 0 );
    level.dw_model_backs = [];
    level.dw_model_backs["m14_zm"]          = 1.5;
    level.dw_model_backs["rottweil72_zm"]   = 0.9;
    level.dw_model_backs["frag_grenade_zm"] = 1.6;

    if ( !isdefined( level.fr_model_out ) )
        level.fr_model_out = [];  // (set per wall-buy on a board: dw_replace_wallbuy)
}

// Where a wall-buy gun's middle is from its origin (along the gun, up), measured from its model
// (level.dw_model_mids); ( 0, 0 ) for one not listed.
dw_model_mid( weapon )
{
    if ( isdefined( weapon ) && isdefined( level.dw_model_mids[weapon] ) )
        return level.dw_model_mids[weapon];

    return ( 0, 0, 0 );
}

// Through the hole to the other side, carried on with your own jump: across at a steady speed (at least
// level.dw_hole_speed, a sprint jump's pace, or yours if faster), your height going just as your jump
// would (rising as fast as you were, gravity taking it), free to look round. Jumped at it from the floor:
// your jump starts there. It takes no longer than your jump has left before it brings you down to the
// floor on the far side, so a jump from further back (later in it when you reach the hole) goes through
// quicker. Then on with your momentum: the same way you were going, but no faster sideways than
// level.dw_hole_max_speed (100), so a late jump doesn't fling you out, and still rising or falling as
// your jump is. Never higher than your jump would take you.
dw_hop_through( to, side )
{
    self endon( "disconnect" );
    self.dw_through_hole = 1;

    v = self getvelocity();
    on_ground = self isonground();

    cap = level.dw_hole_max_speed;

    if ( cap < 0 )
        cap = dw_walk_speed();

    flat = ( v[0], v[1], 0 );
    speed = length( flat );

    if ( speed > cap )
        flat = flat * ( cap / speed );

    gravity = getdvarfloat( "bg_gravity" );

    if ( gravity <= 0 )
        gravity = 800;

    // Jump pressed on the floor: the game hasn't lifted you yet, so your jump starts here (the speed up
    // that tops out at jump_height, 39).
    up = v[2];

    if ( on_ground && up < 1 )
    {
        jump = getdvarfloat( "jump_height" );

        if ( jump <= 0 )
            jump = 39;

        up = sqrt( 2 * gravity * jump );
    }

    start = self.origin;
    dest = ( to[0], to[1], start[2] );

    // The floor on the far side, and how long your jump has before it brings you down to it.
    floor_z = playerphysicstrace( dest + ( 0, 0, 8 ), dest - ( 0, 0, 160 ) )[2];
    drop = start[2] - floor_z;

    if ( drop < 0 )
        drop = 0;

    air = ( up + sqrt( up * up + 2 * gravity * drop ) ) / gravity;

    // The way through: as long as crossing takes at your pace, or less if your jump would land sooner.
    pace = level.dw_hole_speed;

    if ( pace <= 0 )
        pace = dw_walk_speed();

    if ( speed > pace )
        pace = speed;

    t = distance2d( start, dest ) / pace;

    if ( t > air )
        t = air;

    // (A server frame at a time. Linked, nothing stops you on the way: the map's wall across the hole is
    // only shut to players.)
    frames = int( t / 0.05 + 0.5 );

    if ( frames < 1 )
        frames = 1;

    if ( frames > 8 )
        frames = 8;

    mover = spawn( "script_model", start );
    mover setmodel( "tag_origin" );
    mover.angles = ( 0, self.angles[1], 0 );
    self playerlinktodelta( mover, "tag_origin", 1, 180, 180, 60, 60 );
    landed = 0;

    pos = start;

    for ( k = 1; k <= frames; k++ )
    {
        f = k / ( frames * 1.0 );
        tk = k * 0.05;
        z = start[2] + up * tk - 0.5 * gravity * tk * tk;

        if ( z <= floor_z )
        {
            z = floor_z;
            landed = 1;
        }

        pos = ( start[0] + ( dest[0] - start[0] ) * f, start[1] + ( dest[1] - start[1] ) * f, z );
        mover moveto( pos, 0.05 );
        wait 0.05;
    }

    // Let go right where the last step ends: the mover can still be a frame behind, and with only two
    // steps that left you inside the wall, pushed back out on the side you jumped from.
    self unlink();
    self setorigin( pos );
    mover delete();

    // Still in your jump: rising or falling as it would be by now. Down already: on the floor.
    up = up - gravity * frames * 0.05;

    if ( landed )
        up = 0;

    self setvelocity( flat + ( 0, 0, up ) );

    wait 0.5;  // (clear of it before it can hop again)
    self.dw_through_hole = undefined;
}

// Walking speed (g_speed: 190 as the game has it).
dw_walk_speed()
{
    speed = getdvarfloat( "g_speed" );

    if ( speed <= 0 )
        speed = 190;

    return speed;
}

// The green house is part of the room (you can hop in through the garage's hole: dw_garage_hole), its
// doors from the cul-de-sac shut. With level.dw_green_doors_open, those doors open, as if bought
// (every other door stays shut).
dw_open_doors()
{
    flag_wait( "zones_initialized" );
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;  // after the doors are locked (fr_lock_doors)

    // The door at the top of the green house's stairs: open, as if bought, and upstairs is part of the room.
    stairs = nk_blockers( "openhouse1_f2_openhouse1_f1" );

    for ( i = 0; i < stairs.size; i++ )
        stairs[i] nk_open_blocker();

    flag_set( "openhouse1_f2_openhouse1_f1" );

    if ( isdefined( level.zones["openhouse1_f2_zone"] ) )
        maps\mp\zombies\_zm_zonemgr::enable_zone( "openhouse1_f2_zone" );

    level.dw_stairs_text = "stairs: " + stairs.size + " opened";

    if ( !is_true( level.dw_green_doors_open ) )
    {
        if ( isdefined( level.zones["openhouse1_f1_zone"] ) )
            maps\mp\zombies\_zm_zonemgr::enable_zone( "openhouse1_f1_zone" );

        level.dw_doors_text = "doors: shut, " + level.dw_stairs_text;
        level.dw_doors_done = 1;
        scripts\zm\bfr::cs_setup_hud_update_all();
        return;
    }

    trigs = nk_blockers( "culdesac_2_openhouse1_f1" );

    for ( i = 0; i < trigs.size; i++ )
        trigs[i] nk_open_blocker();

    flag_set( "culdesac_2_openhouse1_f1" );
    level.dw_doors_text = "doors: " + trigs.size + " open, " + level.dw_stairs_text;

    if ( trigs.size == 0 )
        level.dw_doors_text = "doors: NOT FOUND";

    wait 1.5;  // (the doors swing open)
    level.dw_doors_done = 1;
    scripts\zm\bfr::cs_setup_hud_update_all();
}

// Setup mode's two lines for the Driveway: Double Tap and the doors, and the zombie spots by game area.
dw_info_rows()
{
    rows = [];
    rows[0] = nk_dt_text() + "     grenades: not set (Crouch + Use)";

    if ( isdefined( level.cs_nade_origin ) )
        rows[0] = nk_dt_text() + "     level.dw_nade_origin = " + scripts\zm\bfr::fr_vec_text( level.cs_nade_origin ) + ";  level.dw_nade_yaw = " + int( level.cs_nade_yaw ) + ";";

    rows[1] = "zombie spots: ...";

    if ( isdefined( level.dw_spot_text ) )
        rows[1] = level.dw_spot_text;

    if ( isdefined( level.dw_doors_text ) )
        rows[1] = rows[1] + "     " + level.dw_doors_text;

    // (The balcony door in place of the fence's line: both rows share one line of text, kept short.)
    if ( isdefined( level.dw_balcony_text ) )
        rows[1] = rows[1] + "     " + level.dw_balcony_text;
    else if ( isdefined( level.dw_fence_text ) )
        rows[1] = rows[1] + "     " + level.dw_fence_text;

    return rows;
}

// ------------------------------------------------------------------
//  Zombie spawns: only from level.dw_spawn_zones (every spot in them, whether the game has the area
//  active or not), none further than level.dw_spawn_reach from the middle of the player spawns, and
//  none past a wall that stops zombies (dw_past_a_wall).
// ------------------------------------------------------------------

dw_spawn_setup()
{
    flag_wait( "zones_initialized" );
    level.dw_middle = scripts\zm\bfr::dw_spawns_middle();

    if ( !isdefined( level.create_spawner_list_func ) )
        return;

    level.dw_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::dw_create_spawner_list;
}

dw_create_spawner_list( zkeys )
{
    [[ level.dw_game_spawner_list ]]( zkeys );

    kept = [];
    text = "";

    for ( z = 0; z < level.dw_spawn_zones.size; z++ )
    {
        name = level.dw_spawn_zones[z];
        n = 0;

        if ( !isdefined( level.zones[name] ) || !isdefined( level.zones[name].spawn_locations ) )
            continue;

        spots = level.zones[name].spawn_locations;

        for ( i = 0; i < spots.size; i++ )
        {
            if ( is_true( spots[i].is_enabled ) && isdefined( level.dw_extra_spots ) && scripts\zm\bfr::nk_spot_listed( ( spots[i].origin[0], spots[i].origin[1], 0 ), level.dw_extra_spots, 40 ) >= 0 && !isinarray( kept, spots[i] ) )
            {
                kept[kept.size] = spots[i];
                n++;
                continue;
            }

            if ( !is_true( spots[i].is_enabled ) || distance2d( spots[i].origin, level.dw_middle ) > level.dw_spawn_reach || isinarray( kept, spots[i] ) )
                continue;

            if ( isdefined( level.dw_skip_spots ) && scripts\zm\bfr::nk_spot_listed( ( spots[i].origin[0], spots[i].origin[1], 0 ), level.dw_skip_spots, 40 ) >= 0 )
                continue;

            // Not past one of the walls that stop zombies (they'd run the long way round to get in).
            if ( !isdefined( spots[i].dw_beyond ) )
                spots[i].dw_beyond = dw_past_a_wall( spots[i].origin );

            if ( spots[i].dw_beyond )
                continue;

            kept[kept.size] = spots[i];
            n++;
        }

        text = text + "  " + getsubstr( name, 0, name.size - 5 ) + " " + n;
    }

    if ( is_true( level.dw_yard ) )
    {
        // (Green House Default: the backyard's as many times as the driveway's spots, so half come from each.)
        n = 1;

        if ( is_true( level.dw_even_yard ) && kept.size > 0 )
            n = kept.size;

        for ( i = 0; i < n; i++ )
            kept[kept.size] = dw_yard_spot();
    }

    if ( kept.size > 0 )
        level.zombie_spawn_locations = kept;

    // (Shown in setup mode.)
    text = "zombie spots: " + kept.size + " (" + text + " )";

    if ( !isdefined( level.dw_spot_text ) || level.dw_spot_text != text )
    {
        level.dw_spot_text = text;

        if ( level.fr_setup_mode )
            scripts\zm\bfr::cs_setup_hud_update_all();
    }
}

// The backyard's spawn (Nuketown has none there): a riser on the ground west of the house, under the
// balcony.
dw_yard_spot( pos )
{
    if ( !isdefined( pos ) && isdefined( level.dw_yard_spot ) )
        return level.dw_yard_spot;

    yard = !isdefined( pos );

    if ( yard )
        pos = ( -1250, 600, 0 );
    down = bullettrace( pos, pos - ( 0, 0, 200 ), 0, undefined );

    if ( down["fraction"] < 1 )
        pos = down["position"];

    spot = spawnstruct();
    spot.origin = pos;
    spot.angles = ( 0, 0, 0 );
    spot.script_noteworthy = "riser_location";
    spot.script_string = "find_flesh";
    spot.is_enabled = 1;

    if ( yard )
        level.dw_yard_spot = spot;

    return spot;
}

// A spot past one of the walls that stop zombies: the straight line from it to the middle of the
// player spawns crosses the wall (zombies from there have to go the long way round).
dw_past_a_wall( pos )
{
    walls = scripts\zm\bfr::cs_marked_zombie_walls();
    p = level.dw_middle;

    for ( i = 0; i < walls.size; i++ )
    {
        a = walls[i][0];
        b = walls[i][1];
        d1 = ( b[0] - a[0] ) * ( pos[1] - a[1] ) - ( b[1] - a[1] ) * ( pos[0] - a[0] );
        d2 = ( b[0] - a[0] ) * ( p[1] - a[1] ) - ( b[1] - a[1] ) * ( p[0] - a[0] );
        d3 = ( p[0] - pos[0] ) * ( a[1] - pos[1] ) - ( p[1] - pos[1] ) * ( a[0] - pos[0] );
        d4 = ( p[0] - pos[0] ) * ( b[1] - pos[1] ) - ( p[1] - pos[1] ) * ( b[0] - pos[0] );

        if ( d1 * d2 < 0 && d3 * d4 < 0 )
            return 1;
    }

    return 0;
}

// The walls in level.dw_open_walls don't stop zombies (taken off the zombie walls, this session's
// saved ones too).
dw_open_zombie_walls( from_session )
{
    kept = [];

    for ( i = 0; i < level.cs_zombie_walls.size; i++ )
    {
        if ( scripts\zm\bfr::cs_wall_in_list( level.cs_zombie_walls[i], level.dw_open_walls ) < 0 )
            kept[kept.size] = level.cs_zombie_walls[i];
    }

    if ( kept.size == level.cs_zombie_walls.size )
        return;

    level.cs_zombie_walls = kept;

    if ( !from_session )
        return;

    out = "";

    for ( i = 0; i < kept.size; i++ )
    {
        a = kept[i][0];
        b = kept[i][1];

        if ( i > 0 )
            out = out + ";";

        out = out + a[0] + " " + a[1] + " " + a[2] + " " + b[0] + " " + b[1] + " " + b[2];
    }

    if ( out == "" )
        out = "none";

    setdvar( level.cs_zombie_dvar, out );
}

// The short debris (level.dw_debris), each on the ground at its spot. Not solid: zombies walk through
// it (the player wall there keeps players in).
dw_spawn_debris()
{
    wait 0.05;

    for ( i = 0; i < level.dw_debris.size; i++ )
    {
        d = level.dw_debris[i];
        spot = d[1];
        down = bullettrace( spot + ( 0, 0, 40 ), spot - ( 0, 0, 120 ), 0, undefined );

        if ( down["fraction"] < 1 )
            spot = down["position"];

        piece = spawn( "script_model", spot );
        piece.angles = ( 0, d[2], 0 );

        if ( d.size >= 5 )
            piece.angles = ( d[3], d[2], d[4] );
        piece setmodel( d[0] );
        piece notsolid();
    }
}

// The picket fences (level.dw_fences): sections end to end along each wall, turned along it, each on the
// ground under it. Not solid: the wall there does the stopping.
dw_build_fences()
{
    wait 0.05;  // (before the walls and zombie walls go up: they'd look like rocks)

    for ( f = 0; f < level.dw_fences.size; f++ )
    {
        fence = level.dw_fences[f];
        line = fence[0];
        models = fence[1];
        count = fence[2];
        left = fence[3];
        lift = fence[4];
        a = ( line[0][0], line[0][1], 0 );
        b = ( line[1][0], line[1][1], 0 );
        length = distance( a, b );

        if ( length < 1 || models.size == 0 )
            continue;

        dir = vectornormalize( b - a );
        facing = vectortoangles( dir );

        // Left, as seen from the driveway looking at the wall.
        out = ( 0 - dir[1], dir[0], 0 );

        if ( vectordot( ( level.dw_middle[0], level.dw_middle[1], 0 ) - a, out ) > 0 )
            out = out * -1;

        side = ( 0 - out[1], out[0], 0 ) * left;

        // A section's length along its own longer side, and where its middle sits from its origin.
        t = spawn( "script_model", ( 0, 0, -10000 ) );
        t.angles = ( 0, 0, 0 );
        t setmodel( models[0] );
        mins = t getmins();
        maxs = t getmaxs();
        t delete();

        width = maxs[0] - mins[0];
        yaw = facing[1];
        mid = ( ( mins[0] + maxs[0] ) / 2, ( mins[1] + maxs[1] ) / 2, 0 );

        if ( maxs[1] - mins[1] > width )
        {
            width = maxs[1] - mins[1];
            yaw = facing[1] - 90;
        }

        if ( width < 8 )
            width = 8;

        // A model the game can't measure (its bounds come back empty): its length from
        // level.dw_fence_spans (from the model itself), lying along its y from its origin, as
        // Nuketown's planks do.
        if ( width < 16 && isdefined( level.dw_fence_spans ) && isdefined( level.dw_fence_spans[models[0]] ) )
        {
            width = level.dw_fence_spans[models[0]];
            yaw = facing[1] - 90;
            mid = ( 0, width / 2, 0 );
        }

        // The heights each piece is put at (level.dw_fence_stacks: boards stacked up), or just the one.
        stack = array( 0 );

        if ( isdefined( level.dw_fence_stacks ) && isdefined( level.dw_fence_stacks[models[0]] ) )
            stack = level.dw_fence_stacks[models[0]];

        if ( isdefined( fence[6] ) )
            yaw = yaw + fence[6];

        offset = anglestoforward( ( 0, yaw, 0 ) ) * mid[0] + anglestoright( ( 0, yaw, 0 ) ) * ( 0 - mid[1] );

        // The stretch of wall it covers: all of it, or up to the rocks.
        start = 0;
        stop = length;

        if ( is_true( fence[5] ) )
        {
            run = dw_clear_run( line, length, dir );
            start = run[0];
            stop = run[1];
            level.dw_fence_text = "fence " + f + ": " + int( start ) + "-" + int( stop ) + " of " + int( length );
        }

        spots = [];

        if ( count > 0 )
        {
            for ( k = 0; k < count; k++ )
                spots[k] = start + ( stop - start ) * ( k + 0.5 ) / count;
        }
        else if ( stop - start > 1 )
        {
            n = int( ( stop - start + width - 1 ) / width );

            if ( n < 1 )
                n = 1;

            // (Extra pickets: as far apart as the others, the row kept centred on the wall.)
            step = ( stop - start ) / n;
            centre = ( start + stop ) / 2;

            if ( isdefined( fence[7] ) )
                n = n + fence[7];

            for ( k = 0; k < n; k++ )
                spots[k] = centre + step * ( k - ( n - 1 ) / 2 );
        }

        // Each picket: where it stands (on the line) and its facing.
        points = [];
        yaws = [];
        floor_z = [];

        for ( k = 0; k < spots.size; k++ )
        {
            points[k] = a + dir * spots[k] + side;
            yaws[k] = yaw;
            floor_z[k] = line[0][2] + ( line[1][2] - line[0][2] ) * spots[k] / length;
        }

        // The gaps at the ends closed.
        if ( is_true( fence[8] ) && spots.size > 1 )
        {
            step = abs( spots[1] - spots[0] );
            left_dir = ( 0 - out[1], out[0], 0 );
            first = 0;
            last = spots.size - 1;

            // (Which end is on the left.)
            if ( vectordot( points[last] - points[first], left_dir ) < 0 )
            {
                first = spots.size - 1;
                last = 0;
            }

            more = dw_fence_end( points[first], floor_z[first], left_dir, step, 1, out );
            more2 = dw_fence_end( points[last], floor_z[last], left_dir * -1, step, 0, out );
            level.dw_fence_text = "fence ends: " + more.size + " left, " + more2.size + " right";

            for ( m = 0; m < more.size; m++ )
            {
                points[points.size] = more[m][0];
                yaws[yaws.size] = yaw + more[m][1];
                floor_z[floor_z.size] = floor_z[first];
            }

            for ( m = 0; m < more2.size; m++ )
            {
                points[points.size] = more2[m][0];
                yaws[yaws.size] = yaw;
                floor_z[floor_z.size] = floor_z[last];
            }
        }

        // fence[10]: the lowest a picket may stand (a balcony's): one with nothing from there to 50 above
        // it under it (off the balcony, down on the ground; or the house) is left out. fence[11]: it
        // stands level with the nearest picket in the row that found the balcony instead (where bullets
        // go through the balcony, so nothing's found under it from above), keeping the row straight.
        low = fence[10];
        at = [];
        heights = "";

        for ( k = 0; k < points.size; k++ )
        {
            at[k] = dw_fence_floor( points[k], yaws[k], mid, floor_z[k], fence[9], isdefined( low ) );

            if ( isdefined( low ) && isdefined( at[k] ) && ( at[k][2] < low || at[k][2] > low + 50 ) )
                at[k] = undefined;

            if ( isdefined( at[k] ) )
                heights = heights + " " + int( at[k][2] );
            else
                heights = heights + " -";
        }

        if ( isdefined( low ) && is_true( fence[11] ) )
        {
            found = at;

            for ( k = 0; k < points.size; k++ )
            {
                if ( isdefined( found[k] ) )
                    continue;

                for ( d = 1; d < points.size && !isdefined( at[k] ); d++ )
                {
                    near = undefined;

                    if ( k - d >= 0 && isdefined( found[k - d] ) )
                        near = found[k - d];
                    else if ( k + d < points.size && isdefined( found[k + d] ) )
                        near = found[k + d];

                    if ( isdefined( near ) )
                    {
                        off = anglestoforward( ( 0, yaws[k], 0 ) ) * mid[0] + anglestoright( ( 0, yaws[k], 0 ) ) * ( 0 - mid[1] );
                        p = points[k] - off;
                        at[k] = ( p[0], p[1], near[2] );
                    }
                }
            }
        }

        kept = 0;

        for ( k = 0; k < points.size; k++ )
        {
            spot = at[k];

            if ( !isdefined( spot ) )
                continue;

            kept++;

            for ( h = 0; h < stack.size; h++ )
            {
                piece = spawn( "script_model", spot + ( 0, 0, lift + stack[h] ) );
                piece.angles = ( 0, yaws[k], 0 );
                piece setmodel( models[k % models.size] );
                piece.pc_no_move = 1;
                piece notsolid();
            }
        }

        // (In setup mode's file: cs_setup_write.)
        if ( isdefined( low ) )
            level.cs_setup_notes[level.cs_setup_notes.size] = "fence " + f + ": " + kept + " of " + points.size + " pickets up (the height found under each, first end to last, - for none:" + heights + ")";
    }
}

// Where a piece stands (its origin): its model's middle on the row's point, on what's under that middle
// (a long board whose origin is at one end would otherwise be looked for past the balcony's edge),
// looked for from 40 above the wall's floor or from top. strict: undefined when nothing's under it or
// the look starts inside something (otherwise it stays where the look started).
dw_fence_floor( point, yaw, mid, floor_z, top, strict )
{
    off = anglestoforward( ( 0, yaw, 0 ) ) * mid[0] + anglestoright( ( 0, yaw, 0 ) ) * ( 0 - mid[1] );
    spot = point - off;

    if ( !isdefined( top ) )
        top = floor_z + 40;

    spot = ( spot[0], spot[1], top );
    down = bullettrace( ( point[0], point[1], top ), ( point[0], point[1], floor_z - 120 ), 0, undefined );

    if ( down["fraction"] < 1 )
        spot = ( spot[0], spot[1], down["position"][2] );

    if ( is_true( strict ) && ( down["fraction"] <= 0 || down["fraction"] >= 1 ) )
        return undefined;

    return spot;
}

// More pickets past one end of a row, closing the gap there, each step apart. Straight on (angled 0)
// until they'd reach the nearest thing standing ahead (within 200, a little above the ground). angled:
// straight on as well, and only the last pickets, once the nearest thing anywhere ahead (up to 75
// degrees either side, never back behind the wall: behind is the way out of the driveway) is within
// two pickets, turn in to it. The last picket stands right up against it. Each: [ spot, how far it's
// turned from the row ].
dw_fence_end( from, floor_z, ahead, step, angled, behind )
{
    list = [];

    if ( step < 1 )
        return list;

    if ( !angled )
    {
        near = dw_fence_probe( from, floor_z, ahead, 0, behind );

        if ( !isdefined( near ) )
            return list;

        for ( k = 1; k * step < near[0] + 4; k++ )
            list[list.size] = array( from + ahead * ( k * step ), 0 );

        return list;
    }

    near = dw_fence_probe( from, floor_z, ahead, 1, behind );

    if ( !isdefined( near ) )
        return list;

    limit = near[0];
    pos = from;
    travelled = 0;

    for ( n = 0; n < 40; n++ )
    {
        near = dw_fence_probe( pos, floor_z, ahead, 1, behind );

        if ( !isdefined( near ) )
            break;

        // Close to it: the last pickets turn in to it.
        if ( near[0] <= step * 2 || travelled + step >= limit )
        {
            for ( k = 1; k * step < near[0] + 4; k++ )
                list[list.size] = array( pos + near[1] * ( k * step ), near[2] );

            break;
        }

        straight = dw_fence_probe( pos, floor_z, ahead, 0, behind );

        if ( isdefined( straight ) && straight[0] <= step + 2 )
            break;

        pos = pos + ahead * step;
        travelled = travelled + step;
        list[list.size] = array( pos, 0 );
    }

    return list;
}

// The nearest thing standing ahead of a spot, as a player would bump into it (a bullet goes between a
// fence's pickets), within 200, a little above the ground: [ distance, way to it, its angle from
// ahead ], or undefined. fan: up to 75 degrees either side (not toward behind); otherwise straight
// ahead only.
dw_fence_probe( pos, floor_z, ahead, fan, behind )
{
    eye = ( pos[0], pos[1], floor_z + 20 );
    tries = array( 0 );

    if ( fan )
        tries = array( 0, 15, -15, 30, -30, 45, -45, 60, -60, 75, -75 );

    best = undefined;

    for ( i = 0; i < tries.size; i++ )
    {
        c = cos( tries[i] );
        sn = sin( tries[i] );
        d = ( ahead[0] * c - ahead[1] * sn, ahead[0] * sn + ahead[1] * c, 0 );

        if ( isdefined( behind ) && vectordot( d, behind ) > 0.05 )
            continue;

        hit = playerphysicstrace( eye, eye + d * 200 );
        dist = distance2d( hit, eye );

        if ( dist > 199 )
            continue;

        dist = dist + 15;  // (the player's width short of it)

        if ( !isdefined( best ) || dist < best[0] )
            best = array( dist, d, tries[i] );
    }

    return best;
}

// The stretch of a wall with nothing standing on the ground along it (rocks): from the first clear
// spot, to just before the next spot where the ground under the line is 24 or more above it. (Along
// the line every 8.)
dw_clear_run( line, length, dir )
{
    a = ( line[0][0], line[0][1], 0 );
    start = undefined;

    for ( d = 0; d <= length; d = d + 8 )
    {
        p = a + dir * d;
        z = line[0][2] + ( line[1][2] - line[0][2] ) * d / length;
        down = bullettrace( ( p[0], p[1], z + 120 ), ( p[0], p[1], z - 60 ), 0, undefined );
        blocked = down["fraction"] < 1 && down["position"][2] > z + 24;

        if ( !isdefined( start ) )
        {
            if ( !blocked )
                start = d;

            continue;
        }

        if ( blocked )
            return array( start, d - 8 );
    }

    if ( !isdefined( start ) )
        return array( 0, 0 );

    return array( start, length );
}

// The board behind the M14 (level.dw_board): at the wall-buy, set back against the wall it hangs on.
dw_wall_board()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    if ( !isdefined( level.fr_wall_origin ) )
        return;

    // (Off where the M14 was put on the wall, not where it hangs now: in front of the board.)
    dw_board_on_wall( level.dw_wall_origin, level.dw_wall_yaw );
}

// A board (level.dw_board) set back against the wall a wall-buy was put on: origin and yaw as setup mode
// set it there (fr_aim_wall).
dw_board_on_wall( origin, yaw )
{
    out = anglestoforward( ( 0, yaw + 90, 0 ) );  // out of the wall (as fr_aim_wall sets the wall-buy)
    board = spawn( "script_model", origin - out * ( level.fr_wall_offset - 1 ) + ( 0, 0, level.dw_board[2] ) );
    board.angles = ( 0, yaw + level.dw_board[1], 0 );
    board setmodel( level.dw_board[0] );
    board.pc_no_move = 1;
}

// Zones off: the bus keeps its M14 (level.dw_bus_origin) besides the challenge's own in the green house,
// on its board, hung just like that one (dw_init: the gun in front of the board).
dw_bus_m14()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    if ( !isdefined( level.dw_bus_origin ) )
        return;

    yaw = level.dw_bus_yaw;
    out = anglestoforward( ( 0, yaw + 90, 0 ) );
    dw_board_on_wall( level.dw_bus_origin, yaw );
    level.fr_model_out["bus_m14"] = dw_model_back( "m14_zm" ) + 0.1 - 0.2;
    scripts\zm\bfr::fr_spawn_wallbuy( level.dw_bus_origin + out * ( 5.4 - level.fr_wall_offset ), yaw, "m14_zm", "bus_m14" );
}

// The map's own wall-buys in level.dw_covered (the one nearest the driveway of each): a board over its
// outline, and it can't be bought.
dw_cover_wallbuys()
{
    scripts\zm\bfr::fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    while ( !isdefined( level._spawned_wallbuys ) )
        wait 0.05;

    for ( i = 0; i < level.dw_covered.size; i++ )
    {
        w = scripts\zm\bfr::dn_closest_wallbuy( level.dw_covered[i], level.dw_cover_near );

        if ( !isdefined( w ) )
            continue;

        scripts\zm\bfr::fr_wb_take_off( w );
    }
}

// The door that opens level.nk_open_door_flag (the front door) opens, as if bought. Or one at
// level.nk_open_door_at: as if bought if it's one of the game's doors (its other pieces swing with
// it), otherwise it's taken away.
nk_open_bottom_door()
{
    flag_wait( "zones_initialized" );
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;  // after the doors are locked (fr_lock_doors)

    if ( isdefined( level.nk_open_door_flag ) )
    {
        trigs = nk_blockers( level.nk_open_door_flag );

        for ( i = 0; i < trigs.size; i++ )
            trigs[i] nk_open_blocker();

        flag_set( level.nk_open_door_flag );
        level.nk_bottom_door_text = "front door: " + trigs.size + " opened";

        if ( trigs.size == 0 )
            level.nk_bottom_door_text = "front door: NOT FOUND";

        scripts\zm\bfr::cs_setup_hud_update_all();

        if ( is_true( level.nk_open_door_gone ) )
            level thread nk_remove_doors( trigs );

        return;
    }

    if ( !isdefined( level.nk_open_door_at ) )
        return;

    names = array( "zombie_door", "zombie_airlock_buy", "zombie_debris" );

    foreach ( name in names )
    {
        trigs = getentarray( name, "targetname" );

        for ( t = 0; t < trigs.size; t++ )
        {
            if ( !isdefined( trigs[t].target ) )
                continue;

            pieces = getentarray( trigs[t].target, "targetname" );

            for ( i = 0; i < pieces.size; i++ )
            {
                if ( isdefined( pieces[i] ) && distance( pieces[i].origin, level.nk_open_door_at ) < 16 )
                {
                    trigs[t] nk_open_blocker();
                    level.nk_bottom_door_text = "bottom door: opened (the game's)";
                    scripts\zm\bfr::cs_setup_hud_update_all();
                    return;
                }
            }
        }
    }

    // Not one of the game's doors: taken away.
    ents = arraycombine( getentarray( "script_model", "classname" ), getentarray( "script_brushmodel", "classname" ), 1, 0 );

    for ( i = 0; i < ents.size; i++ )
    {
        if ( isdefined( ents[i] ) && distance( ents[i].origin, level.nk_open_door_at ) < 16 )
        {
            ents[i] connectpaths();
            ents[i] delete();
            level.nk_bottom_door_text = "bottom door: taken away";
        }
    }

    if ( !isdefined( level.nk_bottom_door_text ) )
        level.nk_bottom_door_text = "bottom door: NOT FOUND";

    scripts\zm\bfr::cs_setup_hud_update_all();
}

// Setup-mode keys shared by the Nuketown rooms (one string: the 64 KB string limit).
nk_keys_pre()
{
    return "Prone + Melee = M14 where you aim     Crouch + Melee = spawn here (players 1-4)     Crouch + Use = grenades where you aim     ";
}
