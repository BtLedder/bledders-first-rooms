// Bledder's First Rooms: the Shaft (Die Rise), in its own script (v1.192). BFR.gsc is at the game's limit
// for text and names in one script, so the rooms' own code is moving into scripts of their own (as
// BFR_church.gsc and BFR_garage.gsc). Moved word for word: BFR registers the room with getfunction(
// "scripts/zm/bfr_shaft", "shaft_main" / "shaft_init" ), and this script reaches BFR's functions by path
// (scripts\zm\bfr::name).
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\gametypes_zm\_hud_util;

// Runs from main() on Die Rise. The escape pod code lives in Die Rise's own scripts, which don't
// exist on other maps, so the functions are looked up by name instead of linked directly.
shaft_main()
{
    level.shaft_fn = [];
    names = array( "escape_pod", "insta_kill_player", "escapeelevatoruseanimtree", "escape_pod_walk_on_off", "escape_pod_linknodes", "escape_pod_unlinknodes", "escape_pod_state_run", "escape_pod_get_all_alive_players_inside", "escape_pod_are_all_alive_players_ready", "escape_pod_tell_fx", "escape_pod_shake", "escape_pod_move", "escape_pod_rotate", "impact_animate", "escape_pod_breaking_rotate", "reset_impact_animate", "is_player_killable", "blood_splat" );
    level.shaft_fn_ok = 1;

    foreach ( name in names )
    {
        level.shaft_fn[name] = getfunction( "maps/mp/zm_highrise_classic", name );

        if ( !isdefined( level.shaft_fn[name] ) )
            level.shaft_fn_ok = 0;
    }

    level.shaft_fn["escape_pod_host_migration_respawn_check"] = getfunction( "maps/mp/zm_highrise_elevators", "escape_pod_host_migration_respawn_check" );

    if ( !level.shaft_fn_ok )
        return;

    // Swap in a copy of the escape pod logic that can start the game with the pod at the bottom.
    replacefunc( level.shaft_fn["escape_pod"], ::shaft_escape_pod );

    // Solo falls with Quick Revive: come back in the fallen elevator instead of the spawn room.
    replacefunc( level.shaft_fn["insta_kill_player"], ::shaft_insta_kill_player );
}

shaft_init()
{
    // ============================ SHAFT SETTINGS ============================
    level.fr_solo_revive    = 1;     // 1 = free Quick Revive on spawn in solo
    level.fr_no_boss_rounds = 1;     // 1 = Jumping Jack rounds never happen
    level.fr_no_permaperks  = 1;     // 1 = no permaperks at all during the run (and none earned mid-run)
    level.shaft_pod_start_down = 1;  // 1 = spawn-room elevator starts at the bottom with everyone in it
    level.shaft_barrier     = 1;     // 1 = leaving the hallway kills you (riding the elevator up, the other building)
    level.shaft_barrier_delay = 3;   // seconds out of the hallway before it kills you (back in before then: nothing)
    level.shaft_pod_spread  = 20;    // co-op in the elevator: one player per corner, this far from its middle each way (a player is 30 wide)
    level.fr_fall_drop      = 80;    // co-op: zombies leave a player this far into a fall off the side for whoever's next (the hallway is flat: nothing else drops this far)

    // ---- Paste the lines from setup mode here ----
    level.shaft_wall_origin  = ( 1605, 1346, 1514 );
    level.shaft_wall_yaw     = 180;
    level.shaft_spawn_origin = undefined;  // optional; leave undefined to spawn inside the fallen elevator
    level.shaft_spawn_yaw    = 0;
    // ========================================================================

    level.fr_wall_origin = level.shaft_wall_origin;
    level.fr_wall_yaw = level.shaft_wall_yaw;
    level.fr_spawn_origin = level.shaft_spawn_origin;
    level.fr_spawn_yaw = level.shaft_spawn_yaw;

    // Spots captured earlier this session (kept across "Restart Level") override the lines above.
    captured = scripts\zm\bfr::fr_parse_dvar( "shaft_spawn" );

    if ( isdefined( captured ) )
    {
        level.fr_spawn_origin = captured.origin;
        level.fr_spawn_yaw = captured.yaw;
    }

    captured = scripts\zm\bfr::fr_parse_dvar( "shaft_wall" );

    if ( isdefined( captured ) )
    {
        level.fr_wall_origin = captured.origin;
        level.fr_wall_yaw = captured.yaw;
    }

    // The pod can only start at the bottom if Die Rise's pod functions were found.
    if ( !is_true( level.shaft_fn_ok ) )
        level.shaft_pod_start_down = 0;

    level.fr_setup_mode = !isdefined( level.fr_wall_origin ) || getdvar( "shaft_setup" ) == "1";
    level.fr_spawn_func = ::shaft_on_spawn;
    level.fr_setup_func = ::shaft_setup_think;

    // The game over heading (fr_game_over_hud): "Big Cheater, No GG", the world record's "No 24, No
    // GG", or before that's known, "No 25, No GG" (shaft_game_over_text).
    level.fr_game_over_goal_func = ::shaft_game_over_text;

    flag_init( "shaft_pod_down" );
    level thread shaft_pod_setup();
    level thread shaft_setup_keys();
    level thread shaft_spawn_filter();
    flag_set( "fr_challenge_ready" );
}

// Elevator keys: only one key on the whole map. It spawns somewhere in the shaft hallway, never on
// the key spot right by the Olympia (and comes back to the hallway when it respawns).
// The keys are one shared buildable piece; it has to be changed before its keys are placed, which
// happens when "start_zombie_round_logic" is set.
shaft_setup_keys()
{
    piece = undefined;

    while ( !isdefined( piece ) )
    {
        if ( isdefined( level.zombie_include_buildables ) && isdefined( level.zombie_include_buildables["keys_zm"] ) )
        {
            b = level.zombie_include_buildables["keys_zm"];

            if ( isdefined( b.buildablepieces ) && b.buildablepieces.size > 0 )
                piece = b.buildablepieces[0];
        }

        if ( isdefined( piece ) )
            break;

        if ( flag( "start_zombie_round_logic" ) )
            return;

        wait 0.05;
    }

    if ( !isdefined( piece.spawns ) || piece.spawns.size == 0 || !isdefined( level.fr_wall_origin ) )
        return;

    pod = getent( "elevator_bldg1a_body", "targetname" );

    if ( !isdefined( pod ) || !isdefined( pod.target ) )
        return;

    landing = getstruct( pod.target, "targetname" );

    if ( !isdefined( landing ) )
        return;

    // Hallway floor height = where the pod lands. Look from in front of the Olympia down the hallway.
    floor_z = landing.origin[2];
    wall_normal = anglestoforward( ( 0, level.fr_wall_yaw + 90, 0 ) );
    front = level.fr_wall_origin + wall_normal * 40;
    eye = ( front[0], front[1], floor_z + 50 );
    hallway = [];
    others = [];

    for ( i = 0; i < piece.spawns.size; i++ )
    {
        s = piece.spawns[i];

        if ( distance( s.origin, level.fr_wall_origin ) < 96 )
            continue;  // the spot right at the Olympia

        others[others.size] = s;

        if ( abs( s.origin[2] - floor_z ) > 72 )
            continue;

        close = distance2d( s.origin, front ) < 400;
        seen = bullettracepassed( eye, s.origin + ( 0, 0, 16 ), 0, undefined );

        if ( close || seen )
            hallway[hallway.size] = s;
    }

    if ( hallway.size == 0 )
        hallway = others;

    if ( hallway.size == 0 )
        return;

    piece.spawns = hallway;
    piece.max_instances = 1;
}

shaft_on_spawn()
{
    if ( isdefined( level.fr_spawn_origin ) || is_true( level.shaft_pod_is_down ) )
        self thread shaft_teleport_to_shaft();

    // Back in after the death barrier killed them: that death didn't end the game.
    if ( isdefined( self.shaft_barrier_time ) && gettime() - self.shaft_barrier_time > 3000 )
        level.shaft_cheater = 0;

    // The most players there have been this game (for the game over text's round).
    n = get_players().size;

    if ( !isdefined( level.shaft_most_players ) || n > level.shaft_most_players )
        level.shaft_most_players = n;

    self thread shaft_barrier_guard();
    self thread shaft_cheater_clear();
}

// "Big Cheater, No GG" is only for a game the death barrier ended: anyone going down any other way
// after it (or the one it killed coming back in) and it's off again.
shaft_cheater_clear()
{
    self notify( "shaft_cheater_clear" );
    self endon( "shaft_cheater_clear" );
    self endon( "disconnect" );
    level endon( "end_game" );

    for ( ;; )
    {
        self waittill( "player_downed" );

        // (Not the barrier's own kill going through.)
        if ( isdefined( self.shaft_barrier_time ) && gettime() - self.shaft_barrier_time < 3000 )
            continue;

        level.shaft_cheater = 0;
    }
}

shaft_teleport_to_shaft()
{
    self endon( "disconnect" );
    wait 0.05;

    n = self getentitynumber();

    if ( isdefined( level.fr_spawn_origin ) )
    {
        yaw = level.fr_spawn_yaw;
        // Extra players line up behind the first one, facing the same way.
        self setorigin( level.fr_spawn_origin + anglestoforward( ( 0, yaw, 0 ) ) * ( -40 * n ) );
        self setplayerangles( ( 0, yaw, 0 ) );
    }
    else
    {
        flag_wait( "shaft_pod_down" );

        // If someone already sent the pod back up with a key, the shaft is empty: stand in the
        // hallway right in front of the shaft instead.
        if ( shaft_pod_at_bottom() )
        {
            self shaft_place_in_pod( n );
            self thread shaft_pod_spawn_guard( n );
        }
        else if ( !self shaft_place_in_front_of_shaft( n ) )
            return;
        else
            self thread shaft_fall_guard( n );
    }

    // Make sure zombies spawn for the zone you're standing in, since you skipped the ride down.
    flag_wait( "zones_initialized" );
    self scripts\zm\bfr::fr_enable_my_zone();
}

shaft_pod_at_bottom()
{
    if ( !isdefined( level.shaft_pod_ent ) )
        return 0;

    return distancesquared( level.shaft_pod_ent.origin, level.shaft_pod_bottom ) < 64;
}

// Stand the player on the pod's actual floor, measured from where the pod is right now. Solo: in the
// middle. Co-op: one player per corner (level.shaft_pod_spread out from the middle, turned with the
// pod; players 1 and 2 in opposite corners), so nobody's on top of anyone, stopped by the pod walls
// so nobody ends up outside it.
shaft_place_in_pod( n )
{
    center = level.shaft_pod_ent.origin;
    yaw = level.shaft_pod_yaw + 180;  // face out of the pod, down the hallway

    floor_pos = playerphysicstrace( center + ( 0, 0, 16 ), center - ( 0, 0, 48 ) );
    offset = ( 0, 0, 0 );

    if ( get_players().size > 1 )
    {
        corners = array( ( 1, 1, 0 ), ( -1, -1, 0 ), ( 1, -1, 0 ), ( -1, 1, 0 ) );
        c = corners[n % corners.size];
        offset = anglestoforward( ( 0, yaw, 0 ) ) * ( c[0] * level.shaft_pod_spread ) + anglestoright( ( 0, yaw, 0 ) ) * ( c[1] * level.shaft_pod_spread );
    }

    start = floor_pos + ( 0, 0, 4 );
    spot = playerphysicstrace( start, start + offset );
    spot = playerphysicstrace( spot, spot - ( 0, 0, 32 ) );

    self setorigin( spot + ( 0, 0, 1 ) );
    self setplayerangles( ( 0, yaw, 0 ) );
    self.shaft_pod_floor_z = floor_pos[2];
}

// Stands the player in the hallway just outside the elevator shaft (used when the pod has been
// sent back up, so there's no floor in the shaft). Every candidate spot must have solid floor
// right under it at hallway height and be clear of the shaft's kill trigger.
//   1st choice: walk straight out of the shaft doorway (the way the pod faces).
//   2nd choice: the hallway floor in front of the Olympia wall-buy.
// Co-op players are spread sideways. Returns 0 if no safe spot was found.
shaft_place_in_front_of_shaft( n )
{
    if ( !isdefined( level.shaft_pod_bottom ) )
        return 0;

    yaw = level.shaft_pod_yaw + 180;  // out of the pod, down the hallway
    out_dir = anglestoforward( ( 0, yaw, 0 ) );
    floor_z = level.shaft_pod_bottom[2];  // the pod's floor sits level with the hallway floor
    spot = undefined;

    // 1st choice: straight out of the doorway, at hallway height (no downward trace into the empty shaft).
    start = level.shaft_pod_bottom + ( 0, 0, 16 );

    for ( d = 40; d <= 300; d = d + 20 )
    {
        pos = playerphysicstrace( start, start + out_dir * d );

        if ( distance2d( pos, start ) < d - 4 )
            break;

        candidate = pos + out_dir * 24;

        if ( shaft_is_safe_floor( candidate, floor_z ) )
        {
            spot = scripts\zm\bfr::fr_ground_at( candidate );
            break;
        }
    }

    // 2nd choice: in front of the Olympia wall-buy, which is on the hallway wall.
    if ( !isdefined( spot ) && isdefined( level.fr_wall_origin ) )
    {
        wall_normal = anglestoforward( ( 0, level.fr_wall_yaw + 90, 0 ) );
        candidate = level.fr_wall_origin + wall_normal * 48;
        candidate = ( candidate[0], candidate[1], floor_z + 16 );

        if ( shaft_is_safe_floor( candidate, floor_z ) )
            spot = scripts\zm\bfr::fr_ground_at( candidate );
    }

    if ( !isdefined( spot ) )
        return 0;

    // Spread co-op players sideways (40 apart: a player is 30 wide), only onto spots that are also safe.
    sides = array( 0, 40, -40, 80, -80 );
    side = sides[n % sides.size];

    if ( side != 0 )
    {
        side_dir = anglestoright( ( 0, yaw, 0 ) );
        lift = spot + ( 0, 0, 16 );
        moved = playerphysicstrace( lift, lift + side_dir * side );

        if ( shaft_is_safe_floor( moved, floor_z ) )
            spot = scripts\zm\bfr::fr_ground_at( moved );
    }

    self setorigin( spot + ( 0, 0, 1 ) );
    self setplayerangles( ( 0, yaw, 0 ) );
    self.shaft_pod_floor_z = floor_z;
    return 1;
}

// True if there is solid floor directly under pos at roughly hallway height, and the spot is
// not inside the shaft's kill trigger.
shaft_is_safe_floor( pos, floor_z )
{
    trace = bullettrace( pos + ( 0, 0, 8 ), pos - ( 0, 0, 80 ), 0, undefined );

    if ( trace["fraction"] >= 1 )
        return 0;

    if ( abs( trace["position"][2] - floor_z ) > 24 )
        return 0;

    kill_trigger = getent( "instant_death_escape_pod_shaft", "targetname" );

    if ( isdefined( kill_trigger ) )
    {
        probe = spawn( "script_origin", trace["position"] + ( 0, 0, 30 ) );
        inside = probe istouching( kill_trigger );
        probe delete();

        if ( inside )
            return 0;
    }

    return 1;
}

// For a few seconds after a hallway placement: if the player drops below hallway height,
// put them back before they reach the bottom.
shaft_fall_guard( n )
{
    self endon( "disconnect" );

    for ( i = 0; i < 30; i++ )
    {
        wait 0.1;

        if ( isdefined( self.shaft_pod_floor_z ) && self.origin[2] < self.shaft_pod_floor_z - 40 )
            self shaft_place_in_front_of_shaft( n );
    }
}

// Safety net for the first seconds of the game: if a player isn't standing in the pod
// (outside it or below its floor), put them back before the shaft's kill trigger turns on.
shaft_pod_spawn_guard( n )
{
    self endon( "disconnect" );
    after_blackscreen = 0;

    // Runs through the whole intro black screen and 2 seconds past it (the kill trigger
    // comes back on 1.5 seconds after the black screen).
    while ( after_blackscreen < 2 )
    {
        wait 0.1;

        if ( flag( "initial_blackscreen_passed" ) )
            after_blackscreen = after_blackscreen + 0.1;

        if ( !shaft_pod_at_bottom() )
            return;

        center = level.shaft_pod_ent.origin;
        flat = distance2d( self.origin, center );
        below = isdefined( self.shaft_pod_floor_z ) && self.origin[2] < self.shaft_pod_floor_z - 12;

        // Once the black screen is gone players can walk out, so only catch someone below the floor.
        outside = flat > 48 && !flag( "initial_blackscreen_passed" );

        if ( outside || below )
            self shaft_place_in_pod( n );
    }
}

// Out of the hallway for level.shaft_barrier_delay seconds kills you, the same way the shaft's own
// kill trigger does (solo with Quick Revive: back in the elevator), and the game over says "Big
// Cheater, No GG". Out of the hallway is: riding the elevator back up, being in any other part of
// the map (the other building with the fridge and the bank, the spawn room), or standing on a spot
// no part of the map covers (a ledge outside). Back in the hallway before then: nothing. It only
// starts once you've been in the hallway, so spawning anywhere else isn't a death. In setup mode it
// doesn't kill; the setup text shows whether you're in or out instead.
shaft_barrier_guard()
{
    self notify( "shaft_barrier_guard" );
    self endon( "shaft_barrier_guard" );
    self endon( "disconnect" );
    level endon( "end_game" );

    if ( !is_true( level.shaft_barrier ) )
        return;

    flag_wait( "initial_blackscreen_passed" );
    flag_wait( "zones_initialized" );
    wait 2;  // the spawn guard keeps putting players back in the pod until 2 seconds past the black screen

    if ( !isdefined( level.shaft_pod_bottom ) )
        return;

    // Higher than this is out wherever you are: halfway up to where the elevator starts.
    floor_z = level.shaft_pod_bottom[2];
    level.shaft_barrier_top_z = floor_z + 200;

    if ( isdefined( level.shaft_pod_home ) )
        level.shaft_barrier_top_z = floor_z + max( 200, ( level.shaft_pod_home[2] - floor_z ) * 0.5 );

    armed = 0;
    out_time = 0;

    for ( ;; )
    {
        wait 0.1;

        if ( self.sessionstate != "playing" || is_true( self.insta_killed ) || self scripts\zm\bfr::fr_photo_safe() )
        {
            out_time = 0;
            continue;
        }

        where = self shaft_barrier_where();

        if ( where == "in" )
        {
            armed = 1;
            level.shaft_reached = 1;  // zombies only come from the hallway from now on (shaft_spawn_filter)
            out_time = 0;
        }
        else if ( where == "out" || self isonground() )
            out_time = out_time + 0.1;  // (a spot with no zone counts once you stand on it, not mid-jump)

        if ( level.fr_setup_mode )
        {
            self shaft_barrier_hud( where );
            continue;
        }

        if ( !armed || out_time < level.shaft_barrier_delay )
            continue;

        out_time = 0;
        level.shaft_cheater = 1;
        self.shaft_barrier_time = gettime();

        if ( is_true( level.shaft_fn_ok ) )
            self thread shaft_insta_kill_player( 1, 1 );
        else
            self dodamage( self.health + 1000, ( 0, 0, 0 ) );

        wait 1;
    }
}

// "in": the hallway, or the elevator while it's down here. "out": riding the elevator up, high above
// the hallway, or in any other zone. "nowhere": no zone at all (in the air, or a spot outside).
shaft_barrier_where()
{
    floor_z = level.shaft_pod_bottom[2];
    self.shaft_barrier_zone = undefined;

    // The elevator's shaft: going up in it is out, down at the hallway it's the elevator itself.
    // (Falling down the empty shaft is left to the shaft's own kill trigger.)
    if ( distance2d( self.origin, level.shaft_pod_bottom ) < 64 )
    {
        if ( self.origin[2] > floor_z + 100 )
            return "out";

        return "in";
    }

    if ( self.origin[2] > level.shaft_barrier_top_z )
        return "out";

    in_other = 0;
    keys = getarraykeys( level.zones );

    for ( i = 0; i < keys.size; i++ )
    {
        if ( !self maps\mp\zombies\_zm_zonemgr::entity_in_zone( keys[i], 1 ) )
            continue;

        if ( keys[i] == "zone_green_escape_pod_ground" || keys[i] == "zone_green_escape_pod" )
            return "in";

        in_other = 1;
        self.shaft_barrier_zone = keys[i];
    }

    if ( in_other )
        return "out";

    return "nowhere";
}

// Setup mode: one line under the setup text saying whether this spot is in or out.
shaft_barrier_hud( where )
{
    if ( !isdefined( self.fr_setup_hud ) || !isdefined( self.fr_setup_hud[5] ) )
        return;

    secs = " - " + level.shaft_barrier_delay + " seconds here kills you";

    if ( where == "in" )
        text = "Death barrier: in the Shaft";
    else if ( isdefined( self.shaft_barrier_zone ) )
        text = "Death barrier: OUT here (" + self.shaft_barrier_zone + ")" + secs;
    else if ( where == "nowhere" )
        text = "Death barrier: OUT here (no zone)" + secs;
    else
        text = "Death barrier: OUT here (elevator going up / above the hallway)" + secs;

    if ( isdefined( self.shaft_barrier_text ) && self.shaft_barrier_text == text )
        return;

    self.shaft_barrier_text = text;
    self.fr_setup_hud[5] settext( text );
}

// Zombies only come from the hallway's own spawns, wherever the players are: someone across in the
// other building doesn't bring zombies there. (With everyone in the hallway the game uses just these
// anyway.) From the first time someone's been in the hallway, so a game that starts with the elevator
// up still has the spawn room's zombies until then.
shaft_spawn_filter()
{
    flag_wait( "zones_initialized" );

    if ( !is_true( level.shaft_barrier ) || !isdefined( level.create_spawner_list_func ) || !isdefined( level.zones["zone_green_escape_pod_ground"] ) )
        return;

    level.shaft_game_spawner_list = level.create_spawner_list_func;
    level.create_spawner_list_func = ::shaft_create_spawner_list;
}

shaft_create_spawner_list( zkeys )
{
    [[ level.shaft_game_spawner_list ]]( zkeys );

    if ( !is_true( level.shaft_reached ) )
        return;

    zone = level.zones["zone_green_escape_pod_ground"];

    if ( !isdefined( zone.spawn_locations ) )
        return;

    spots = [];

    for ( i = 0; i < zone.spawn_locations.size; i++ )
    {
        if ( is_true( zone.spawn_locations[i].is_enabled ) )
            spots[spots.size] = zone.spawn_locations[i];
    }

    if ( spots.size > 0 )
        level.zombie_spawn_locations = spots;
}

// Shaft's own round to get, for the game over heading before the world record's known (or with none):
// "No 25, No GG" before round 25 in solo (22 with 2 players, 20 with 3 or 4; the most players there
// were this game).
shaft_game_over_text()
{
    n = get_players().size;

    if ( isdefined( level.shaft_most_players ) && level.shaft_most_players > n )
        n = level.shaft_most_players;

    goal = 25;

    if ( n == 2 )
        goal = 22;
    else if ( n >= 3 )
        goal = 20;

    if ( level.round_number < goal )
        return "No " + goal + ", No GG";

    return undefined;
}

// Runs during the black screen at the start: drops the pod to its landing spot with a real
// (very fast) move, the same way the game moves it, so everything attached to it comes along.
shaft_pod_setup()
{
    pod = getent( "elevator_bldg1a_body", "targetname" );

    if ( !isdefined( pod ) || !isdefined( pod.target ) )
        return;

    landing = getstruct( pod.target, "targetname" );

    if ( !isdefined( landing ) )
        return;

    level.shaft_pod_ent = pod;
    level.shaft_pod_home = pod.origin;
    level.shaft_pod_bottom = landing.origin;
    level.shaft_pod_yaw = pod.angles[1];

    if ( !level.shaft_pod_start_down )
        return;

    delta = landing.origin - pod.origin;
    door_clip = getent( "elevator_bldg1a_body_door_clip", "targetname" );

    if ( isdefined( door_clip ) )
    {
        door_clip unlink();
        door_clip.origin = door_clip.origin + delta;
    }

    // Keep the shaft's kill trigger off while the pod drops and players are placed;
    // shaft_escape_pod() turns it back on the same way a normal drop does.
    kill_trigger = getent( "instant_death_escape_pod_shaft", "targetname" );

    if ( isdefined( kill_trigger ) )
        kill_trigger trigger_off();

    level.shaft_pod_is_down = 1;
    wait 0.05;
    pod setmovingplatformenabled( 1 );
    pod moveto( landing.origin, 0.25 );
    pod waittill( "movedone" );
    flag_set( "shaft_pod_down" );
}

// Copy of maps\mp\zm_highrise_classic::escape_pod(). The only change: when the pod started the
// game at the bottom, the first pass skips the ride and goes straight to "fallen, waiting for
// the elevator key", so the key works exactly like it does after a normal drop.
shaft_escape_pod()
{
    fn = level.shaft_fn;
    escape_pod = getent( "elevator_bldg1a_body", "targetname" );
    escape_pod setmovingplatformenabled( 1 );
    escape_pod [[ fn["escapeelevatoruseanimtree"] ]]();
    escape_pod_trigger = getent( "escape_pod_trigger", "targetname" );
    escape_pod.is_elevator = 1;
    escape_pod._post_host_migration_thread = fn["escape_pod_host_migration_respawn_check"];

    if ( !isdefined( escape_pod_trigger ) )
        return;

    escape_pod.home_origin = escape_pod.origin;

    if ( isdefined( level.shaft_pod_home ) )
        escape_pod.home_origin = level.shaft_pod_home;

    escape_pod.link_start = [];
    escape_pod.link_end = [];
    escape_pod_blocker_door = getent( "elevator_bldg1a_body_door_clip", "targetname" );
    number_of_times_used = 0;
    used_at_least_once = 0;
    start_down = is_true( level.shaft_pod_is_down );
    escape_pod setanim( level.escape_elevator_1_state );
    escape_pod setclientfield( "clientfield_escape_pod_light_fx", 1 );
    escape_pod_trigger thread [[ fn["escape_pod_walk_on_off"] ]]( escape_pod );

    while ( true )
    {
        if ( start_down )
        {
            start_down = 0;
            number_of_times_used = 1;
            level.escape_elevator_idle = level.escape_elevator_damage_idle_state;
            level.escape_elevator_drop = level.escape_elevator_damage_drop_state;
            level.escape_elevator_impact = level.escape_elevator_damage_impact_state;
            escape_pod setanim( level.escape_elevator_idle );

            if ( isdefined( escape_pod_blocker_door ) )
            {
                escape_pod_blocker_door unlink();
                escape_pod_blocker_door trigger_off();
                escape_pod [[ fn["escape_pod_linknodes"] ]]( "escape_pod_door_l_node" );
                escape_pod [[ fn["escape_pod_linknodes"] ]]( "escape_pod_door_r_node" );
            }

            // Keep the shaft kill-trigger watcher in step (it starts right after this function),
            // and give the spawn guard time to confirm everyone is standing in the pod first.
            flag_wait( "shaft_pod_down" );
            wait 1.5;
            level notify( "escape_pod_falling_begin" );
            wait 0.05;
            level notify( "escape_pod_falling_complete" );
            flag_set( "escape_pod_needs_reset" );
        }
        else
        {
            escape_pod setanim( level.escape_elevator_idle );
            flag_clear( "escape_pod_needs_reset" );

            if ( isdefined( escape_pod_blocker_door ) )
            {
                escape_pod [[ fn["escape_pod_linknodes"] ]]( "escape_pod_door_l_node" );
                escape_pod [[ fn["escape_pod_linknodes"] ]]( "escape_pod_door_r_node" );
                escape_pod_blocker_door unlink();
                escape_pod_blocker_door thread trigger_off();
            }

            if ( is_true( used_at_least_once ) )
                wait 3;

            escape_pod thread [[ fn["escape_pod_state_run"] ]]();

            while ( true )
            {
                players_in_escape_pod = escape_pod_trigger [[ fn["escape_pod_get_all_alive_players_inside"] ]]();

                if ( players_in_escape_pod == 0 )
                {
                    escape_pod.escape_pod_state = 1;
                    wait 0.05;
                    continue;
                }

                all_players_touching = escape_pod_trigger [[ fn["escape_pod_are_all_alive_players_ready"] ]]();

                if ( players_in_escape_pod > 0 )
                    escape_pod.escape_pod_state = 2;

                if ( all_players_touching )
                {
                    escape_pod thread [[ fn["escape_pod_tell_fx"] ]]();
                    wait 3;
                    all_players_still_touching = escape_pod_trigger [[ fn["escape_pod_are_all_alive_players_ready"] ]]();

                    if ( all_players_still_touching )
                        break;
                }

                wait 0.05;
            }

            level notify( "escape_pod_falling_begin" );
            players = get_players();

            foreach ( player in players )
            {
                player.riding_escape_pod = 1;
                player allowjump( 0 );
            }

            if ( isdefined( escape_pod_blocker_door ) )
            {
                escape_pod_blocker_door trigger_on();
                escape_pod_blocker_door linkto( escape_pod );
                escape_pod [[ fn["escape_pod_unlinknodes"] ]]( "escape_pod_door_l_node" );
                escape_pod [[ fn["escape_pod_unlinknodes"] ]]( "escape_pod_door_r_node" );
            }

            escape_pod.escape_pod_state = 5;
            escape_pod thread [[ fn["escape_pod_shake"] ]]();
            wait( getanimlength( level.escape_elevator_5_state ) - 0.05 );
            escape_pod setanim( level.escape_elevator_drop );
            escape_pod setclientfield( "clientfield_escape_pod_light_fx", 0 );
            escape_pod setclientfield( "clientfield_escape_pod_sparks_fx", 1 );
            escape_pod thread [[ fn["escape_pod_move"] ]]();
            escape_pod thread [[ fn["escape_pod_rotate"] ]]();
            escape_pod waittill( "reached_destination" );
            number_of_times_used++;
            escape_pod thread [[ fn["impact_animate"] ]]();

            if ( number_of_times_used == 1 )
            {
                level.escape_elevator_idle = level.escape_elevator_damage_idle_state;
                level.escape_elevator_drop = level.escape_elevator_damage_drop_state;
                level.escape_elevator_impact = level.escape_elevator_damage_impact_state;
            }

            level notify( "escape_pod_falling_complete" );

            if ( isdefined( escape_pod_blocker_door ) )
            {
                escape_pod_blocker_door unlink();
                escape_pod_blocker_door trigger_off();
                escape_pod [[ fn["escape_pod_linknodes"] ]]( "escape_pod_door_l_node" );
                escape_pod [[ fn["escape_pod_linknodes"] ]]( "escape_pod_door_r_node" );
            }

            escape_pod setclientfield( "clientfield_escape_pod_sparks_fx", 0 );
            escape_pod setclientfield( "clientfield_escape_pod_impact_fx", 1 );
            escape_pod setclientfield( "clientfield_escape_pod_light_fx", 1 );
            flag_set( "escape_pod_needs_reset" );
        }

        // Fallen: wait for someone to use the elevator key, then go back up (unchanged from the game).
        level waittill( "reset_escape_pod" );
        flag_clear( "escape_pod_needs_reset" );
        escape_pod setclientfield( "clientfield_escape_pod_impact_fx", 0 );
        escape_pod thread [[ fn["escape_pod_breaking_rotate"] ]]();
        wait 6;
        escape_pod playsound( "zmb_elevator_run_start" );
        escape_pod playloopsound( "zmb_elevator_run", 1 );
        level notify( "escape_pod_moving_back_to_start_position" );

        if ( isdefined( escape_pod_blocker_door ) )
        {
            escape_pod_blocker_door trigger_on();
            escape_pod_blocker_door linkto( escape_pod );
            escape_pod [[ fn["escape_pod_unlinknodes"] ]]( "escape_pod_door_l_node" );
            escape_pod [[ fn["escape_pod_unlinknodes"] ]]( "escape_pod_door_r_node" );
        }

        escape_pod moveto( escape_pod.home_origin, 3, 0.1, 0.1 );
        escape_pod waittill( "movedone" );
        escape_pod stoploopsound( 1 );
        escape_pod playsound( "zmb_esc_pod_crash" );
        escape_pod playsound( "zmb_elevator_run_stop" );
        escape_pod playsound( "zmb_elevator_ding" );
        escape_pod thread [[ fn["reset_impact_animate"] ]]();
        used_at_least_once = 1;
    }
}

// Copy of maps\mp\zm_highrise_classic::insta_kill_player(). The only change: when a solo player
// with Quick Revive falls and gets revived, they come back inside the fallen elevator (or at the
// custom spawn, if one is set) instead of at the spawn-room start point.
shaft_insta_kill_player( perks_can_respawn_player, kill_if_falling )
{
    self endon( "disconnect" );
    fn = level.shaft_fn;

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
                self shaft_fall_respawn( point );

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

// Where a revived solo player lands after a fall: custom spawn if set, otherwise the fallen
// elevator, otherwise (pod sent back up with a key) the hallway in front of the shaft.
shaft_fall_respawn( point )
{
    if ( isdefined( level.fr_spawn_origin ) )
    {
        self setorigin( level.fr_spawn_origin );
        self setplayerangles( ( 0, level.fr_spawn_yaw, 0 ) );
        return;
    }

    if ( is_true( level.shaft_pod_is_down ) && shaft_pod_at_bottom() )
    {
        self shaft_place_in_pod( 0 );
        return;
    }

    // Pod was sent back up with a key: stand in the hallway right in front of the shaft.
    if ( isdefined( level.shaft_pod_bottom ) && self shaft_place_in_front_of_shaft( 0 ) )
    {
        self thread shaft_fall_guard( 0 );
        return;
    }

    self setorigin( point.origin + ( 0, 0, 20 ) );
    self.angles = point.angles;
}

shaft_setup_think()
{
    self endon( "disconnect" );
    level endon( "end_game" );
    flag_wait( "initial_blackscreen_passed" );

    self shaft_setup_hud();

    for ( ;; )
    {
        wait 0.05;

        if ( !self meleebuttonpressed() )
            continue;

        stance = self getstance();

        if ( stance == "crouch" )
            self scripts\zm\bfr::fr_capture_spawn( "shaft_spawn" );
        else if ( stance == "prone" )
            self scripts\zm\bfr::fr_capture_wall( "shaft_wall" );
        else
            continue;

        self shaft_setup_hud_update();

        while ( self meleebuttonpressed() )
            wait 0.05;
    }
}

shaft_setup_hud()
{
    self.fr_setup_hud = [];

    // Line 5: the death barrier's in / out for where you're standing (shaft_barrier_hud).
    for ( i = 0; i < 6; i++ )
    {
        h = self createfontstring( "default", 1.1 );
        h.hidewhenindemo = 1;
        h setpoint( "TOP", "TOP", 0, 20 + i * 14 );
        h.hidewheninmenu = 1;
        h.sort = 20;
        self.fr_setup_hud[i] = h;
    }

    self.fr_setup_hud[0].color = ( 1, 0.8, 0.2 );
    self.fr_setup_hud[0] settext( "SHAFT SETUP MODE" );
    self.fr_setup_hud[1] settext( "Prone + Melee = place Olympia where you aim     Crouch + Melee = custom spawn here (optional)" );
    self.fr_setup_hud[4] settext( "Paste the wall line (and spawn line, if you set one) into shaft_init(), then restart" );
    self shaft_setup_hud_update();
}

shaft_setup_hud_update()
{
    if ( !isdefined( self.fr_setup_hud ) )
        return;

    if ( isdefined( level.fr_spawn_origin ) )
        self.fr_setup_hud[2] settext( "level.shaft_spawn_origin = " + scripts\zm\bfr::fr_vec_text( level.fr_spawn_origin ) + ";  level.shaft_spawn_yaw = " + int( level.fr_spawn_yaw ) + ";" );
    else
        self.fr_setup_hud[2] settext( "spawn: inside the fallen elevator (default)" );

    if ( isdefined( level.fr_wall_origin ) )
        self.fr_setup_hud[3] settext( "level.shaft_wall_origin = " + scripts\zm\bfr::fr_vec_text( level.fr_wall_origin ) + ";  level.shaft_wall_yaw = " + int( level.fr_wall_yaw ) + ";" );
    else
        self.fr_setup_hud[3] settext( "wall-buy: not set yet" );
}
