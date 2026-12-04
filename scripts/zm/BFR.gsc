/*
    ==========================================================================
      FIRST ROOMS  -  first-room challenge mod (Plutonium T6 Zombies)
    ==========================================================================

    CHALLENGES
      SHAFT           (Die Rise)  the long hallway at the bottom of the spawn-room elevator
      TOP BARN        (Farm)      the barn's second floor
      POWER CORRIDOR  (Die Rise)  the hallway by the power room, above the stairs from the Sliquifier
      CANDY SHOP     (Buried)    the candy shop's first floor
      DINER           (TranZit)   the Diner and its roof
      GARAGE          (TranZit)   the garage next to the Diner
      MOB - M14 SIDE  (Mob of the Dead)  the start's M14 side, the library door boarded up
      C-D STREET      (Mob of the Dead)  the B23R's street by the library
      YELLOW HOUSE    (Nuketown)  the yellow house's downstairs (Whole House: both floors)
      GREEN HOUSE     (Nuketown)  the green house, the driveway and the garage

      In the menu (Challenge, under Main Rooms): Shaft, Top Barn, Diner, Garage, Corridor, Candy
      Store, C-D Street, Yellow House, Green House. Under them, All Rooms: every room, by map
      (Mob - M14 Side is only in there).

    INSTALL
      Part of the zm_bfr mod (storage\t6\mods\zm_bfr): install.bat puts it there; load it from
      Plutonium's Mods menu. Its source is storage\t6\BFR mod source (this file is
      scripts\zm\BFR.gsc there): build.bat for a release, test.bat for a test build (this file loose
      in the mod folder, so "test.bat scripts" and a map_restart load a change).

      Load Die Rise or Farm and the challenge you last played on that map starts by itself.
      From any zombies map you can pick a challenge in the menu and it loads that map for you.

    FIRST ROOMS MENU (every player: the host also gets the challenge and game settings)
      Open:   the TACTICAL GRENADE button (standing or downed), or type .m in chat. On a controller,
              D-pad left (v1.192, bfr_keybinds.cfg; L1 is Use in a match, R1 still the lethal grenade).
              It stands you up and holds you still until you close it.
      Controller: d-pad up / down scroll, left / right change, X select, O back / close
                  (L2 / R2 also scroll up / down, R1 selects, L1 steps back - these work while downed)
      Keyboard:   right click / left click scroll up / down, Space (or lethal) selects and
                  steps a setting to its next value, tactical steps it back, melee back / close.
                  All of it works while downed.
      (Every button works on every device; the footer shows the set you used last.)

      Host: challenge (this map's, then the other maps), zone / start round, player health, walkers, zombie speed,
      magic (Top Barn only: perk machines and the Mystery Box), power (Corridor) /
      HUD, Graphics / Reset to Challenge Defaults. Restart: the Use button (F, Square / X) on any page.
      Everyone else: HUD (the same toggles as the chat commands) and Graphics.
      Graphics: Highest Quality and the player shadow (each player's own, on until turned off), Muzzle
      Flash (the opposite of the player shadow: the game draws no flash while it's on), and
      for the host, Look (for everyone, on restart: Vanilla, Neutral (the default; bfr_clean.vision) or
      Night (bfr_night.vision and a moonlit sun)) and Vanilla Look (the game's own look instead of the mod's map look; paused, see fr_look_ready).
      Loading the map and map_restart start on the challenge's defaults. fast_restart and the
      menu's Restart keep the settings you applied; Reset to Challenge Defaults restarts on the defaults.
      The menu's Restart and the game over restart: a fast_restart when the next game won't count for
      records (settings off their defaults, cheats, photo mode), a map_restart when it will. Reset to
      Challenge Defaults (and picking a zone) is always a map_restart.
      The challenge you last played on each map is saved to storage\t6\scriptdata\firstrooms\
      when scr_allowFileIo is 1 (B2FR turns it on), otherwise for as long as the game is open.

    HUD
      Per player, in the menu's HUD tab. The chat commands still work too:
      .t timer  .s SPH  .sp splits  .z zombies  .v velocity  .hp health bar  .hud everything
      .ch the game's crosshair, .fps the game's FPS counter (on their own: .hud doesn't change them)

    RULES (every challenge)
      Round 10 start (menu), no boss rounds, no permaperks, no doors can be opened, backpedal
      and side-step at full speed, free Quick Revive in solo, a wall-buy in the room (buying ammo
      fills the clip too, as in Black Ops 1). Start points: one of each kind of buy in the room (one
      gun, the dearest there, plus grenades and claymores if it has them, each counted once), 2000
      more with Double Tap and 950 more with the Mystery Box in the room. Zombie speed and
      spawn rate are what a normal
      game has on the start round. Power-up drops work like the game's own start-round setting;
      the power-up cycle is the game's own minus Carpenter. Nukes don't flash the screen white.
      Shaft:    Juggernog (250 health), no walkers, the elevator starts at the bottom
                with everyone in it (the elevator key still sends it back up), solo falls with
                Quick Revive put you back in the elevator. Out of the hallway for 3 seconds is death
                (riding the elevator back up, jumping across to the building with the fridge and the
                bank), and zombies keep coming from the hallway while you're out. Game over says "Big
                Cheater, No GG" when a death-barrier death ended the game, else the world record's
                "No 24, No GG" (every room), or with none known, "No 25, No GG" before round 25 in
                solo (No 22 with 2 players, No 20 with 3 or 4).
      Top Barn: 100 health, power-ups on (beta 1.1), magic off (no perk machines, no Mystery Box; the solo Quick Revive is
                still given),
                no walkers (v1.18), players can't leave the second floor (zombies still
                come up the stairs).
      Corridor: 100 health (M14 Side: Juggernog), M14 wall-buy, no walkers, power
                off. The perk elevator by the hallway carries Double Tap. Power off: shut at the
                hallway (Both Sides, Olympia Side) or parked a floor up (M14 Side). Power on: it
                comes down to the hallway, goes back up a floor, and repeats.
      Mob of the Dead (Mob - M14 Side, C-D Street): everyone starts with one afterlife, solo and
                co-op; solo earns one back each round, up to three. Brutus comes on round 13 and every
                third round after (15, 18...), the start round included (3-4 players start on 15).
      Yellow House: 100 health, walkers from round 15, player 1 starts at the Remington, no perk
                machines, no Mystery Box. Downstairs only (the stairs stay blocked), 1500 points.
                Whole House: both floors, 1750 points: the stairs are open, the M16 wall-buy upstairs
                sells an M14, grenades upstairs; upstairs, zombies only come in at the top of the stairs
                and the big window by the M14 (the door out to the deck stays shut). Magic (Whole House only,
                off by default): Double Tap upstairs by the M14 and the Mystery Box nearest the house.
      Driveway: 100 health, 750 points, walkers from round 15, no perk machines, no Mystery Box,
                walls (with debris behind them) that stop zombies too. Magic (off by default): Double
                Tap in the garage and the Mystery Box nearest it.

    SETUP MODE (moving the wall-buy, spawn, walls or the Corridor elevator)
      Type  set shaft_setup 1,  set tb_setup 1,  set wh_setup 1  or  set pc_setup 1  in the console and restart.
      The on-screen text explains the buttons and shows the lines to paste into shaft_init() /
      tb_init() / pc_init() / pc_main(). Corridor starts in setup mode until it's set up.
      The menu is off while setup mode is on.
    ==========================================================================
*/

#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\gametypes_zm\_hud_util;

main()
{
    fr_register_challenges();
    level.fr_mapkey = fr_detect_mapkey();

    if ( !isdefined( level.fr_mapkey ) )
        return;

    // Mob of the Dead: game over plays the bad ending's music (what the Easter egg's bad ending sets).
    if ( level.fr_mapkey == "prison" )
        level.sndgameovermusicoverride = "game_over_final_bad";

    fr_load_settings();

    // The B2FR patch (ZWR) doesn't run in BFR games, so players can keep it in scripts\zm: its init
    // (timers, prints, watermarks, its speed checks) is swapped for an empty one. Its main only has
    // two engine fixes and still runs. Its release builds have no internal script name, so Plutonium
    // has them under "" (the log: "incorrect internal script name ''"); a build with one is under
    // its path. Only swapped when it has B2FR's own main loop.
    names = array( "", "scripts/zm/b2fr", "scripts/zm/b2fr_hud", "scripts/zm/b2fr_nohud" );

    for ( i = 0; i < names.size; i++ )
    {
        f = getfunction( names[i], "init" );

        if ( isdefined( f ) && isdefined( getfunction( names[i], "b2fr_main_loop" ) ) )
            replacefunc( f, ::fr_b2fr_off );
    }

    fr_decide_keep();
    level.fr_ch = fr_pick_challenge( level.fr_mapkey );
    level.fr_magic_setting = fr_ch_value( level.fr_ch, "magic" );

    // Magic off: the game decides perks, the Mystery Box and power-ups from its "magic" setting
    // while the map loads. This sets it the same way the game's own no-magic mode does, right
    // after the game reads the setting and before any of those are set up.
    if ( !level.fr_magic_setting )
        replacefunc( maps\mp\zombies\_zm::init_shellshocks, ::fr_init_shellshocks );

    // Power-ups only drop from zombies killed in the challenge's room (fr_powerup_drop), and the points
    // between drops are where a game played from round 1 would have them (fr_watch_for_drop).
    replacefunc( maps\mp\zombies\_zm_powerups::powerup_drop, ::fr_powerup_drop );
    replacefunc( maps\mp\zombies\_zm_powerups::watch_for_drop, ::fr_watch_for_drop );

    // Nukes don't flash the screen white (fr_nuke_flash): the sound only.
    replacefunc( maps\mp\zombies\_zm_powerups::nuke_flash, ::fr_nuke_flash );

    // Rebuilding a window starts on a press of use, not a held one (fr_blocker_repair_preamble).
    replacefunc( maps\mp\zombies\_zm_blockers::player_fails_blocker_repair_trigger_preamble, ::fr_blocker_repair_preamble );

    // Buying ammo at a wall-buy fills the clip too, as in Black Ops 1 (fr_ammo_give).
    replacefunc( maps\mp\zombies\_zm_weapons::ammo_give, ::fr_ammo_give );

    // While you're down in solo, zombies run as far from you as they can get (fr_find_exit_point).
    replacefunc( maps\mp\zombies\_zm::default_find_exit_point, ::fr_find_exit_point );

    // Perma Quick Revive with Super Sprint zombies (also where the game's permaperks don't run).
    replacefunc( maps\mp\zombies\_zm_pers_upgrades_functions::pers_revive_active, ::fr_pers_revive_active );

    // No "how to equip" message on buying claymores (fr_claymore_hint).
    replacefunc( maps\mp\zombies\_zm_weap_claymore::show_claymore_hint, ::fr_claymore_hint );
    level thread fr_photo_watch();

    if ( isdefined( level.fr_ch.main_func ) )
        [[ level.fr_ch.main_func ]]();
}

// The host's name, kept for the LAN shortcut (bfr_lan.ps1, in the mod's folder): a LAN game has no
// Plutonium login, so the shortcut gives the game this name. Not from a game the shortcut started
// (bfr_lan 1), so a name typed there never replaces the Plutonium one. (The user, 2026-11-17.)
fr_keep_pluto_name()
{
    if ( getdvar( "bfr_lan" ) == "1" )
        return;

    for ( ;; )
    {
        level waittill( "connected", player );

        if ( player ishost() && isdefined( player.name ) && player.name != "" )
        {
            f = fs_fopen( "firstrooms/pluto_name.txt", "write" );
            fs_write( f, player.name );
            fs_fclose( f );
            return;
        }
    }
}

init()
{
    fr_register_challenges();
    precacheshader( "white" );
    level.fr_version = "BETA v1.2.1";  // the menu's corner label, and sent with each run

    if ( isdefined( level.fr_mapkey ) && level.fr_mapkey == "prison" )
        level thread fr_mob_bad_ending();

    level thread fr_keep_pluto_name();

    // A revive radius left raised by the Candy Shop's Double Side (cs_double_side_revives) goes back
    // to the game's 40, on any map, before anyone can go down.
    if ( getdvar( "fr_revive_radius_set" ) == "1" )
    {
        setdvar( "revive_trigger_radius", "40" );
        setdvar( "fr_revive_radius_set", "0" );
    }

    // Zombie speed choices. Sprint is the game's super sprint as most maps have it (Nuketown, Die Rise,
    // ...: a swaying run at about a player's pace). TranZit's maps (level.fr_fast_sprint_maps) have their
    // own, faster copy of that animation: there Sprint is it slowed toward the others' pace
    // (level.fr_sprint_rate). Super Sprint is TranZit's bus chasers' run ("chase_bus": only TranZit's
    // maps have it, so other maps have no Super Sprint); with it on, players get unlimited sprint and
    // perma Quick Revive (fr_sprint_check).
    level.fr_speed_names = array( "Normal", "Walk", "Jog", "Run", "Sprint", "Super Sprint" );
    level.fr_speed_moves = array( "", "walk", "run", "sprint", "nuked_sprint", "chase_bus" );
    level.fr_speed_marks = array( "Normal speed", "Walking", "Jogging", "Running", "Sprinting", "Super sprinting" );  // watermark
    level.fr_speed_count = 6;
    level.fr_sprint_rate = 0.8;  // Sprint on TranZit's maps: how fast its super sprint plays (1 = as the map has it)
    level.fr_fast_sprint_maps = array( "transit", "farm" );  // maps with the fast super sprint
    level.fr_fall_drop = 150;    // Die Rise co-op: this far below where you last stood, falling, zombies drop you (fr_fall_watch)

    level.fr_health_options = array( 50, 100, 150, 200, 250, 340 );
    level.fr_points_per_zombie = 110;  // power-up pace on a start round: points a zombie is worth on the way there
    fr_hud_menu_register();  // HUD toggles for the menu
    level.fr_round_options = array( 1, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100 );

    // ============================ HUD SETTINGS ============================
    // Starting state of each HUD element (players switch them in the menu's HUD tab or in chat)
    level.fr_hud_timer     = 1;                // game + round timer, top-left                    (chat: .t)
    level.fr_hud_sph       = 0;                // seconds per horde, under the round time        (chat: .s)
    level.fr_hud_splits    = 0;                // split time vs your best at milestone rounds    (chat: .sp)
    level.fr_hud_zombies   = 0;                // "n Zombies Remaining", top-right               (chat: .z)
    level.fr_hud_velocity  = 0;                // movement speed, bottom of the screen           (chat: .v)
    level.fr_hud_health    = 0;                // health bar under the ammo counter              (chat: .hp)
    level.fr_split_rounds  = array( 20, 30, 40, 50, 60, 70, 80, 90, 100 );
    level.fr_zc_text_width = 58;               // rough width of "Zombies Remaining"; lower = further right
    level.fr_zc_scale      = 1.15;             // its text size
    level.fr_zc_lift       = 3;                // how far above the top HUD row it sits
    level.fr_hud_top       = 12;               // top HUD row height, just under the Plutonium watermark
    // ======================================================================

    level thread fr_on_player_connect();
    level thread fr_menu_chat();

    if ( !isdefined( level.fr_mapkey ) )
        level.fr_mapkey = fr_detect_mapkey();

    // Super Sprint only on TranZit's maps (the bus chasers' run is theirs).
    if ( !fr_has_fast_sprint() )
        level.fr_speed_count = 5;

    // Not a challenge map: only the menu runs here (to pick a challenge and load its map).
    if ( !isdefined( level.fr_mapkey ) )
        return;

    fr_load_settings();

    if ( !isdefined( level.fr_ch ) )
        level.fr_ch = fr_pick_challenge( level.fr_mapkey );

    ch = level.fr_ch;
    fr_set( "last_" + level.fr_mapkey, ch.id );  // this is now the challenge this map starts with

    // A game the mod (or its main menu's lobby) didn't start: fast_restart or map_restart from the
    // console or a key bound to one. It's restarted the menu's way (fr_bad_start_fix).
    level.fr_bad_start = getdvar( "fr_ok_start" ) != "1";
    setdvar( "fr_ok_start", "0" );

    if ( level.fr_bad_start )
        level thread fr_bad_start_fix();
    else
        setdvar( "fr_fixing_start", "0" );

    // Loading the map and map_restart start on the challenge's defaults; fast_restart and the menu's
    // Restart keep the settings you applied.
    fr_decide_keep();

    if ( !level.fr_keep )
        fr_reset_settings( ch );

    level thread fr_keep_settings_used();

    level.fr_start_round = fr_ch_value( ch, "round" );

    // A start round below 0 is the "by player count" default (fr_auto_round), worked out once everyone
    // is in. Until then it shows as 10.
    level.fr_round_auto = level.fr_start_round < 0;

    if ( level.fr_round_auto )
        level.fr_start_round = 10;

    level.fr_walkers_on = fr_ch_value( ch, "walkers" );
    level.fr_speed = fr_ch_value( ch, "speed" );
    level.fr_health = fr_ch_value( ch, "health" );
    level.fr_powerups_on = 1;  // power-ups are always on (no setting)

    if ( level.fr_speed < 0 || level.fr_speed >= level.fr_speed_count )
        level.fr_speed = 0;

    // Zombie Speed as set in the menu: on the next restart, like every game setting but Back Speed
    // (the user, 2026-11-20). level.fr_speed is this game's.
    level.fr_speed_setting = level.fr_speed;

    if ( !isdefined( level.fr_magic_setting ) )
        level.fr_magic_setting = fr_ch_value( ch, "magic" );

    // Power switch (only challenges with a Power setting; applies on restart).
    level.fr_power_setting = 0;

    if ( is_true( ch.power_setting ) )
        level.fr_power_setting = fr_ch_value( ch, "power" );

    // Player Sides (only challenges with side defaults: the side each player number starts on, 0 =
    // random; applies on restart).
    level.fr_player_colors = array( "White", "Blue", "Yellow", "Green" );
    level.fr_sides = [];

    for ( i = 0; i < 4; i++ )
    {
        level.fr_sides[i] = 0;

        if ( isdefined( ch.defaults["side" + i] ) )
            level.fr_sides[i] = fr_ch_value( ch, "side" + i );
    }

    // What this game actually started with (the menu shows when a restart is needed).
    level.fr_loaded_round = level.fr_start_round;
    level.fr_loaded_magic = level.fr_magic_setting;
    level.fr_loaded_power = level.fr_power_setting;
    level.fr_loaded_sides = fr_sides_text();

    // Zone: a smaller section of the challenge (0 = the whole thing). Picked in the menu's Zone, which
    // restarts into it.
    level.fr_zone = 0;
    reset_zone = getdvar( "fr_reset_zone" );  // Reset to Challenge Defaults (back to the zone it was pressed in) or a zone picked
    setdvar( "fr_reset_zone", "" );

    if ( isdefined( ch.zones ) )
    {
        level.fr_zone = fr_ch_value( ch, "zone" );

        if ( reset_zone != "" )
        {
            level.fr_zone = int( reset_zone );
            fr_ch_set( ch, "zone", level.fr_zone );
        }

        if ( level.fr_zone < 0 || level.fr_zone > ch.zones.size )
            level.fr_zone = 0;

        // A challenge that's only its zones: no zone means its first.
        if ( level.fr_zone == 0 && is_true( ch.no_zone_off ) )
            level.fr_zone = 1;
    }

    level.fr_zone_set = 1;  // (fr_ch_value's "zone" is this game's from here)
    level thread fr_note_film( ch );

    // On the defaults, a zone with its own default health uses it (Juggernog in Corridor's M14 Side). It's
    // saved as the setting too, so a restart keeps it. A restart with no health saved this session (the
    // game was just opened) takes the zone's default too, not the challenge's.
    if ( !level.fr_keep || getdvar( "fr_" + ch.id + "_health" ) == "" )
    {
        level.fr_health = fr_zone_default( ch, level.fr_zone, "health" );
        fr_ch_set( ch, "health", level.fr_health );
    }

    // Walkers: always the zone's own default (no setting for them). On (from round 15, as the game)
    // everywhere but Shaft, Top Barn, Diner Roof, Garage Alley, Candy Shop M14 / Olympia / Double Side,
    // Corridor and Church M14 / Olympia Side, Green House House Only and Yellow House (the user, v1.18).
    level.fr_walkers_on = fr_zone_default( ch, level.fr_zone, "walkers" );
    fr_ch_set( ch, "walkers", level.fr_walkers_on );

    // Health as set in the menu: it takes effect on the next restart (level.fr_health is this game's).
    level.fr_health_setting = level.fr_health;
    level thread fr_coop_health_watch();

    // A zone that can't reach the Double Tap elevator plays with the power off.
    if ( fr_zone_no_power( ch, level.fr_zone ) )
    {
        level.fr_power_setting = 0;
        level.fr_loaded_power = 0;
    }

    // Back Speed (Game Settings, on by default): backpedalling and side-stepping as fast as walking
    // forward. Off is the game's own 70% and 80% (what B2FR sets). Set by the script: typed in the
    // console they don't take.
    level thread fr_back_speed();

    level.fr_wall_weapon = "rottweil72_zm";  // Olympia (a challenge can set its own)

    if ( isdefined( ch.wall_weapon ) )
        level.fr_wall_weapon = ch.wall_weapon;

    if ( level.fr_zone > 0 && isdefined( ch.zones[level.fr_zone - 1].wall_weapon ) )
        level.fr_wall_weapon = ch.zones[level.fr_zone - 1].wall_weapon;

    level.fr_wall_offset = 3;                // how far the wall-buy sits off the wall surface
    level.fr_wall_model = fr_find_wall_model( level.fr_wall_weapon );
    precachemodel( level.fr_wall_model );

    level.fr_splits_file = ch.splits_file;
    level.fr_best_prefix = ch.best_prefix;

    // A zone keeps its own splits and best times.
    if ( level.fr_zone > 0 )
    {
        level.fr_splits_file = ch.zones[level.fr_zone - 1].splits_file;
        level.fr_best_prefix = ch.zones[level.fr_zone - 1].best_prefix;
    }
    level.fr_setup_mode = 0;

    flag_init( "fr_challenge_ready" );
    flag_init( "fr_room_points_ready" );
    level.fr_buys_skip = [];        // (a room's wall-buy slots out of reach in its zone: fr_room_points_setup)
    level.fr_room_map_buys = [];    // (the map's own buys left in a room: fr_room_points_setup)
    level.cs_setup_notes = [];      // (lines for setup mode's file: cs_setup_write)
    [[ ch.init_func ]]();
    level thread fr_room_points_setup();

    // Setup mode: no zombies, so spots can be set in peace.
    if ( level.fr_setup_mode )
        level thread fr_setup_no_zombies();

    // Magic off, but the game read its setting before this script could change it: take perks,
    // the Mystery Box and power-ups out by hand instead.
    if ( !level.fr_magic_setting && !is_true( level.fr_magic_hooked ) )
        level thread fr_script_no_magic();

    level thread fr_disable_permaperks();
    level thread fr_no_boss_rounds();
    level thread fr_lock_doors();
    level thread fr_start_round();
    level thread fr_round_clock();
    level thread fr_default_watch();
    level thread fr_drop_area_setup();
    level thread fr_hud_chat();
    level thread fr_spawn_saved_wallbuy();
    level thread fr_no_box_tacticals();
    level thread fr_press_prompts();
    level thread fr_regen_delay();
    level thread fr_wr_end_game();
    level thread fr_wr_start();
    level thread fr_pb_end_game();
    level thread fr_pb_watch();

    level thread fr_cheats_watch();
    level thread fr_players_watch();
    level thread fr_room_cover_watch();
    level.fr_wr_orange = ( 1, 0.5, 0 );  // the menu's orange
    level.fr_pb_teal = ( 0.45, 0.9, 0.8 );  // a personal best's teal
    level.custom_game_over_hud_elem = ::fr_game_over_hud;  // "No 24, No GG" in place of GAME OVER
    // The game takes its own two game over lines down when the scoreboard comes up, about 5 seconds in.
    // So it's told not to make them, and the mod makes both itself (fr_game_over_lines): they stay up,
    // above the scoreboard, for the whole game over.
    level._supress_survived_screen = 1;
    level thread fr_game_over_lines();
}

// The game over's two lines, for every player: the heading (fr_game_over_hud: "GAME OVER", "No 24, No GG"
// and so on) and, under it, the game's own "You Survived N Rounds". Made by the mod so that they stay
// when the scoreboard comes up (the game removes the ones it makes).
fr_game_over_lines()
{
    level waittill( "end_game" );
    wait 0.1;
    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        player = players[i];

        if ( !isdefined( player ) )
            continue;

        player.fr_game_over_heading = fr_game_over_hud( player );

        s = newclienthudelem( player );
        s.hidewhenindemo = 1;
        s.alignx = "center";
        s.aligny = "middle";
        s.horzalign = "center";
        s.vertalign = "middle";
        s.y = -100;
        s.foreground = 1;
        s.fontscale = 2;
        s.alpha = 0;
        s.color = ( 1, 1, 1 );
        s.hidewheninmenu = 1;

        if ( player issplitscreen() )
        {
            s.fontscale = 1.5;
            s.y = s.y + 40;
        }

        if ( level.round_number < 2 )
            s settext( &"ZOMBIE_SURVIVED_ROUND" );
        else
            s settext( &"ZOMBIE_SURVIVED_ROUNDS", level.round_number );

        s fadeovertime( 1 );
        s.alpha = 1;
        player.fr_game_over_survived = s;
    }
}

// The game's own "GAME OVER" line (the "You survived" line under it stays the game's), in every room:
//   "NEW WORLD RECORD SET"  this run is the world record now (in orange, and it stays: fr_game_over_set)
//   "No 24, No GG"          the world record is round 23 (one past it: a tie goes to whoever got it first)
//   "Big Cheater, No GG"    Shaft: the death barrier was the last death of the game
//   Shaft's "No 25, No GG"  Shaft, before the world record's known (or with none): its own round to get
// The record comes from the records helper a few seconds into the game over: GAME OVER (or Shaft's
// line) shows until then. Otherwise GAME OVER.
fr_game_over_hud( player )
{
    elem = newclienthudelem( player );
    elem.hidewhenindemo = 1;
    elem.alignx = "center";
    elem.aligny = "middle";
    elem.horzalign = "center";
    elem.vertalign = "middle";
    elem.y = elem.y - 130;
    elem.foreground = 1;
    elem.fontscale = 3;
    elem.alpha = 0;
    elem.color = ( 1, 1, 1 );
    elem.hidewheninmenu = 1;

    if ( player issplitscreen() )
    {
        elem.fontscale = 2;
        elem.y = elem.y + 40;
    }

    elem.fr_player = player;
    elem fr_game_over_set( fr_game_over_text() );
    elem fadeovertime( 1 );
    elem.alpha = 1;
    elem thread fr_game_over_wait_wr();
    return elem;
}

// The heading's text on the game's own line, but "NEW WORLD RECORD SET" on a line of the mod's own in the
// same place (the game's left empty): the game takes its own down about 5 seconds in, when the
// scoreboard comes up, and a world record's stays for the whole game over (made as the game time is,
// which stays).
fr_game_over_set( text )
{
    player = self.fr_player;

    // (A world record in the menu's orange, a personal best in the start message's teal.)
    color = undefined;

    if ( isdefined( text ) && text == "NEW WORLD RECORD SET" )
        color = level.fr_wr_orange;
    else if ( isdefined( text ) && text == "NEW PERSONAL BEST" )
        color = level.fr_pb_teal;

    if ( isdefined( color ) )
    {
        self settext( "" );

        if ( isdefined( player.fr_record_heading ) )
        {
            player.fr_record_heading.color = color;
            player.fr_record_heading settext( text );
        }
        else
        {
            h = newclienthudelem( player );
            h.hidewhenindemo = 1;
            h.alignx = "center";
            h.aligny = "middle";
            h.horzalign = "center";
            h.vertalign = "middle";
            h.x = 0;
            h.y = self.y;
            h.font = "default";
            h.fontscale = self.fontscale;
            h.color = color;
            h.foreground = 1;
            h.hidewheninmenu = 1;
            h.alpha = 0;
            h settext( text );
            h fadeovertime( 1 );
            h.alpha = 1;
            player.fr_record_heading = h;
        }

        return;
    }

    // (Not a record after all, the sheet says: back on the game's line.)
    if ( isdefined( player.fr_record_heading ) )
    {
        player.fr_record_heading destroy();
        player.fr_record_heading = undefined;
    }

    if ( isdefined( text ) )
        self settext( text );
    else
        self settext( &"ZOMBIE_GAME_OVER" );
}

// The heading once the world record's known (up to 30 seconds).
fr_game_over_wait_wr()
{
    for ( i = 0; i < 300 && !is_true( level.fr_wr_known ); i++ )
        wait 0.1;

    if ( isdefined( self ) && is_true( level.fr_wr_known ) )
        self fr_game_over_set( fr_game_over_text() );
}

fr_game_over_text()
{
    if ( is_true( level.shaft_cheater ) )
        return "Big Cheater, No GG";

    if ( is_true( level.fr_wr_known ) )
    {
        if ( is_true( level.fr_wr_mine ) )
            return "NEW WORLD RECORD SET";

        // (A personal best that isn't the record: it comes before the record's "No 24, No GG".)
        if ( is_true( level.fr_pb_new ) && level.round_number > fr_record_floor() )
            return "NEW PERSONAL BEST";

        if ( level.fr_wr_round > 0 && level.round_number <= level.fr_wr_round )
            return "No " + ( level.fr_wr_round + 1 ) + ", No GG";
    }
    else if ( is_true( level.fr_wr_beaten ) )
        return "NEW WORLD RECORD SET";  // (beaten during the game: until the sheet's answer)
    else if ( is_true( level.fr_pb_new ) && level.round_number > fr_record_floor() )
        return "NEW PERSONAL BEST";
    else if ( isdefined( level.fr_wr_goal ) && level.fr_wr_goal > 0 && level.round_number <= level.fr_wr_goal )
        return "No " + ( level.fr_wr_goal + 1 ) + ", No GG";  // (the record asked for at the start: no wait)

    if ( isdefined( level.fr_game_over_goal_func ) )
        return [[ level.fr_game_over_goal_func ]]();

    return undefined;
}

// ------------------------------------------------------------------
//  World records. Scripts can't reach the internet, so the records helper (BFR_records_helper.ps1,
//  set up by install.bat, running next to the game) does it through two files in
//  scriptdata\firstrooms: at game over the run goes in wr_request.txt; the helper sends it to the
//  records sheet (saved there only if it was on the room's defaults all game) and writes the world
//  record for this room, zone and player count to wr_reply.txt, which shows on the game over screen
//  (fr_game_over_hud: "No 24, No GG"). Without the helper no reply comes and the heading stays.
// ------------------------------------------------------------------

fr_wr_end_game()
{
    level waittill( "end_game" );

    if ( !fr_io_available() || !isdefined( level.fr_ch ) || level.fr_setup_mode )
        return;

    ms = 0;

    if ( isdefined( level.fr_game_start ) )
        ms = gettime() - level.fr_game_start;

    // (After fr_pb_end_game, which runs on the same "end_game": whether this run is a new personal best,
    // level.fr_pb_new, goes to the helper too, which keeps its film for My Records.)
    wait 0.05;

    // Saved only if every setting was the room's default all game (fr_default_watch), and past the start
    // round (a round 10 is no record, nor a round 15 for 3-4 players: fr_record_floor).
    on_defaults = isdefined( level.fr_game_start ) && !is_true( level.fr_off_default ) && fr_nondefault_text() == "";
    on_defaults = on_defaults && level.round_number > fr_record_floor();

    // (Solo on a co-op only zone, Double Side: no record.)
    if ( fr_zone_needs_more( level.fr_zone, fr_player_count() ) )
        on_defaults = 0;

    r = fr_wr_ask( on_defaults, level.round_number, ms );
    level.fr_wr_round = 0;  // none yet

    if ( !isdefined( r ) )
        return;

    level.fr_wr_round = r[0];
    level.fr_wr_mine = r[1];
    level.fr_wr_known = 1;
}

// Asks the helper for this room, zone and player count's world record (sending this run to be saved if
// save): writes the request and waits for its reply (up to 25 seconds). Returns array( round (0 with
// none yet), whether this run is it, its names ), or undefined with no reply.
fr_wr_ask( save, round, ms )
{
    // (Everyone who's been in this game, not only who's left: fr_players_watch.)
    count = fr_player_count();
    names = "";

    for ( i = 0; i < level.fr_names.size; i++ )
    {
        if ( i > 0 )
            names = names + ", ";

        names = names + level.fr_names[i];
    }

    // (The id ties the helper's reply to this request, not an older one.)
    id = "" + gettime() + randomint( 1000000 );
    out = "id=" + id + "\n";
    out = out + "room=" + level.fr_ch.id + "\n";
    out = out + "roomname=" + level.fr_ch.name + "\n";
    out = out + "map=" + level.fr_ch.mapname + "\n";
    out = out + "zone=" + fr_zone_name() + "\n";
    out = out + "players=" + count + "\n";
    out = out + "names=" + names + "\n";
    out = out + "round=" + round + "\n";
    out = out + "ms=" + ms + "\n";
    out = out + "save=" + save + "\n";
    out = out + "pb=" + is_true( level.fr_pb_new ) + "\n";
    out = out + "start=" + level.fr_loaded_round + "\n";
    out = out + "version=" + level.fr_version + "\n";

    // A run worth keeping (one for the sheet, or a new personal best) also goes in a file of its own,
    // which the helper keeps until the sheet has it: the request below only lasts until the next game
    // writes its own, so with the helper off, or no internet, the run would be gone.
    if ( save || is_true( level.fr_pb_new ) )
    {
        f = fs_fopen( "firstrooms/run_" + id + ".txt", "write" );
        fs_write( f, out );
        fs_fclose( f );
    }

    f = fs_fopen( "firstrooms/wr_request.txt", "write" );
    fs_write( f, out );
    fs_fclose( f );

    // The reply: "<id>|BFR|none" (no record yet), or "<id>|BFR|<1 if this run is the record>|<names>|
    // <round>|<game time in ms>".
    for ( i = 0; i < 50; i++ )
    {
        wait 0.5;

        if ( !fs_testfile( "firstrooms/wr_reply.txt" ) )
            continue;

        f = fs_fopen( "firstrooms/wr_reply.txt", "read" );
        reply = fs_read( f );
        fs_fclose( f );

        if ( !isdefined( reply ) || !issubstr( reply, id + "|BFR|" ) )
            continue;

        parts = strtok( reply, "|\r\n" );

        if ( parts.size < 6 )
            return array( 0, 0, "" );

        return array( int( parts[4] ), parts[2] == "1", parts[3] );
    }

    return undefined;
}

// The world record to beat, asked for once the game's started (level.fr_wr_goal: its round, 0 with none
// yet; level.fr_wr_goal_names), and again when the number of players changes (a record is per player
// count). Then the moment each round ends: the record's round done, "NEW WORLD RECORD SET"
// (fr_wr_check_beaten).
fr_wr_start()
{
    level endon( "end_game" );

    if ( !fr_io_available() || !isdefined( level.fr_ch ) || level.fr_setup_mode )
        return;

    level thread fr_round_playing_watch();
    // (From load, so the menu's dot knows the helper is there within a few seconds, not only once the
    // record's answer comes back.)
    level thread fr_wr_offline_watch();
    flag_wait( "initial_blackscreen_passed" );
    wait 2;
    fr_wr_lookup();

    for ( ;; )
    {
        level waittill( "end_of_round" );

        // (A different number of players: their record first, which takes a moment.)
        if ( !isdefined( level.fr_wr_goal_players ) || fr_player_count() != level.fr_wr_goal_players )
            fr_wr_lookup();

        fr_wr_check_beaten();
    }
}

// The same at the top of the screen for a personal best, in its teal: the moment the round that passes
// this PC's best (for this room, zone and player count) is done, once a game, on the room's defaults. Not
// in a game that's already past the world record (its own line says more), and not on the round that
// passes both: the world record's line shows then. With no best yet, past round 10, as a record is.
fr_pb_watch()
{
    level endon( "end_game" );

    if ( !isdefined( level.fr_ch ) || level.fr_setup_mode )
        return;

    // (fr_wr_start keeps the round being played; without file access it doesn't run.)
    if ( !fr_io_available() )
        level thread fr_round_playing_watch();

    flag_wait( "initial_blackscreen_passed" );

    for ( ;; )
    {
        level waittill( "end_of_round" );
        wait 0.1;  // (after the world record's check, on the same notify)

        if ( !isdefined( level.fr_round_playing ) )
            continue;

        if ( !isdefined( level.fr_game_start ) || is_true( level.fr_off_default ) || fr_nondefault_text() != "" )
            continue;

        if ( fr_zone_needs_more( level.fr_zone, fr_player_count() ) )
            continue;

        best = fr_pb_get();

        if ( !isdefined( best ) || best < fr_record_floor() )
            best = fr_record_floor();

        // (The round after the one just done is the one a game over now would save.)
        if ( level.fr_round_playing < best )
            continue;

        if ( !is_true( level.fr_wr_beaten ) )
        {
            players = get_players();

            for ( i = 0; i < players.size; i++ )
                players[i] thread fr_wr_banner( "NEW PERSONAL BEST", level.fr_pb_teal, 4, 1 );
        }

        return;
    }
}

// Whether the records helper is there, all game. Two signs: its answer to the look at the records at the
// start (level.fr_wr_goal), and its heartbeat, firstrooms/helper_alive.txt, which it rewrites every few
// seconds (a helper from before 2026-11-16 writes none: then only the first sign). No sign of it 30
// seconds in, or a heartbeat that stops for a minute: "Records are offline" at the top of the screen in
// red, as nothing else shows it. (30 seconds and a minute, as the helper does one thing at a time:
// sending a record's film takes it 25 s or so, and the user saw "offline" with everything working.)
// Back after that: "Records are back online" in green, and the record to beat is asked for if it never
// came. (A run is written to its own file either way, and sent once the helper is back.)
fr_wr_offline_watch()
{
    level endon( "end_game" );
    start = gettime();
    level.fr_wr_watch_start = start;
    beat = undefined;
    beat_time = gettime();
    said_off = 0;

    for ( ;; )
    {
        // (Every second until the helper's first beat is seen, it writes one every 3 s; then every 3.)
        if ( isdefined( level.fr_helper_alive ) )
            wait 3;
        else
            wait 1;

        if ( fs_testfile( "firstrooms/helper_alive.txt" ) )
        {
            f = fs_fopen( "firstrooms/helper_alive.txt", "read" );
            text = fs_read( f );
            fs_fclose( f );

            if ( !isdefined( text ) )
                text = "";

            // (The first one read may be an old one, from a helper that's gone: only a change counts.)
            if ( !isdefined( beat ) )
            {
                beat = text;
                beat_time = gettime();
            }
            else if ( text != beat )
            {
                beat = text;
                beat_time = gettime();
                level.fr_helper_alive = 1;
            }
            else if ( gettime() - beat_time > 60000 )
                level.fr_helper_alive = 0;
        }

        on = fr_helper_on();

        if ( !on && !said_off && gettime() - start > 30000 )
        {
            said_off = 1;
            fr_wr_banner_all( "Records are offline", ( 1, 0.25, 0.2 ), 6 );
        }
        else if ( on && said_off )
        {
            said_off = 0;
            fr_wr_banner_all( "Records are back online", ( 0.3, 0.9, 0.4 ), 6 );

            if ( !isdefined( level.fr_wr_goal ) )
                level thread fr_wr_lookup();
        }
    }
}

fr_wr_banner_all( text, color, seconds )
{
    players = get_players();

    for ( i = 0; i < players.size; i++ )
        players[i] thread fr_wr_banner( text, color, seconds );
}

// The records helper is there, as far as the game can tell (fr_wr_offline_watch).
fr_helper_on()
{
    if ( isdefined( level.fr_helper_alive ) )
        return level.fr_helper_alive;

    return isdefined( level.fr_wr_goal );
}

// Why this game's records aren't being kept, or "" while they are (the mod menu's dot, bottom left:
// green "Records On", or red "Records Off" with the reason).
fr_records_off_why()
{
    why = "";

    if ( !fr_io_available() )
        why = "saving is off";
    else if ( is_true( level.fr_off_default ) || fr_nondefault_text() != "" )
        why = "custom settings";
    else if ( isdefined( level.fr_game_start ) && fr_zone_needs_more( level.fr_zone, fr_player_count() ) )
        why = "co-op only zone";  // (only once the game's started: until then not everyone's counted in)
    else if ( !fr_helper_on() )
    {
        // (Not yet heard from in the watch's first half minute isn't off: the offline banner says
        // so then.)
        if ( isdefined( level.fr_helper_alive ) || !isdefined( level.fr_wr_watch_start ) || gettime() - level.fr_wr_watch_start > 30000 )
            why = "helper not running";
    }

    return why;
}

// The round being played (level.fr_round_playing), set as each one starts: at "end_of_round" the game
// has already moved level.round_number on to the next one.
fr_round_playing_watch()
{
    level endon( "end_game" );

    for ( ;; )
    {
        level waittill( "start_of_round" );
        level.fr_round_playing = level.round_number;
    }
}

fr_wr_lookup()
{
    n = fr_player_count();
    r = fr_wr_ask( 0, 1, 0 );

    if ( !isdefined( r ) )
        return;

    level.fr_wr_goal = r[0];
    level.fr_wr_goal_names = r[2];
    level.fr_wr_goal_players = n;
    level notify( "fr_wr_goal" );
}

// Called as a round ends: is the round just done the record's (or past it)? Then a game over from now
// on is a world record (a record has to be past round 10), if it's on the room's defaults all game,
// with the players the record was asked for.
fr_wr_check_beaten()
{
    if ( is_true( level.fr_wr_beaten ) || !isdefined( level.fr_wr_goal ) )
        return;

    goal = level.fr_wr_goal;

    if ( goal < fr_record_floor() )
        goal = fr_record_floor();

    players = get_players();
    count = fr_player_count();
    done = level.round_number;  // (the round just done: fr_round_playing_watch)

    if ( isdefined( level.fr_round_playing ) )
        done = level.fr_round_playing;

    if ( done < goal || count != level.fr_wr_goal_players )
        return;

    if ( !isdefined( level.fr_game_start ) || is_true( level.fr_off_default ) || fr_nondefault_text() != "" )
        return;

    if ( fr_zone_needs_more( level.fr_zone, count ) )
        return;

    level.fr_wr_beaten = 1;

    for ( i = 0; i < players.size; i++ )
        players[i] thread fr_wr_banner( "NEW WORLD RECORD SET", level.fr_wr_orange, 4, 1 );
}

// A line for a few seconds at the top in the middle, level with the game timer (top left, fr_hud_elem):
// "NEW WORLD RECORD SET" in the menu's orange, with the cash sound, or "Records are offline" in red.
fr_wr_banner( text, color, seconds, sound )
{
    self endon( "disconnect" );
    t = newclienthudelem( self );
    t.hidewhenindemo = 1;
    t.archived = 0;
    t.alignx = "center";
    t.aligny = "top";
    t.horzalign = "center";
    t.vertalign = "fullscreen";
    t.x = 0;
    t.y = 2;
    t.font = "default";
    t.fontscale = 1.4;
    t.color = color;
    t.foreground = 1;
    t.hidewheninmenu = 1;
    t.alpha = 0;
    t settext( text );
    t fadeovertime( 0.4 );
    t.alpha = 1;

    if ( is_true( sound ) )
        self playlocalsound( "zmb_cha_ching" );

    level waittill_any_or_timeout( seconds, "end_game" );
    t fadeovertime( 1 );
    t.alpha = 0;
    wait 1;
    t destroy();
}

// ------------------------------------------------------------------
//  Personal bests: the highest round this PC has reached in a challenge and zone, for each player
//  count, kept with the split bests (fr_get_best: "1p_pb_round"). Like world records, only a game on the
//  room's defaults all game counts, and a tie on the round keeps the first one.
// ------------------------------------------------------------------

fr_pb_end_game()
{
    level waittill( "end_game" );

    if ( !isdefined( level.fr_ch ) || level.fr_setup_mode )
        return;

    round = level.round_number;
    best = fr_pb_get();
    on_defaults = isdefined( level.fr_game_start ) && !is_true( level.fr_off_default ) && fr_nondefault_text() == "";

    // (Solo on a co-op only zone, Double Side: no personal best either.)
    if ( fr_zone_needs_more( level.fr_zone, fr_player_count() ) )
        on_defaults = 0;

    // (Kept, not shown at game over: the start message shows it. Only past the start round.)
    if ( on_defaults && round > fr_record_floor() && ( !isdefined( best ) || round > best ) )
    {
        fr_set_best( fr_player_count() + "p_pb_round", round );
        level.fr_pb_new = 1;
    }
}

// The round a record or personal best has to be past: the start round, at least 10 (3 and 4 players
// start on 15, and a game over on round 15 then is no record).
fr_record_floor()
{
    if ( isdefined( level.fr_loaded_round ) && level.fr_loaded_round > 10 )
        return level.fr_loaded_round;

    return 10;
}

// This challenge and zone's personal best round for the players in the game now, or undefined.
fr_pb_get()
{
    return fr_get_best( fr_player_count() + "p_pb_round" );
}

// ------------------------------------------------------------------
//  The room, in place before you see it. The game's opening black screen holds for 5 seconds and
//  fades over the next 1.5; the mod's own pieces (wall-buys, barricades, sandbags, moved doors and
//  machines) go up from "start_zombie_round_logic", 3 seconds in, under that black (fr_wait_setup;
//  they used to wait for the black screen to have gone, so they popped in a second after you could
//  see). A black screen of the mod's own (fr_room_cover) stays over each player until they've had time
//  to settle, then fades about when the game's does: nothing moves once the room shows.
// ------------------------------------------------------------------

// When a room's pieces can go up: the game's own are in place, and the screen's still black.
fr_wait_setup()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;
}

// level.fr_room_shown: the room's set up. 2.6 seconds after the game's pieces are in and the challenge
// is ready (the pieces' own waits add up to about 2); a challenge slow to be ready gets up to 4 seconds
// more, no longer, so nobody's left in the dark.
fr_room_cover_watch()
{
    flag_wait( "start_zombie_round_logic" );

    for ( i = 0; i < 80 && !flag( "fr_challenge_ready" ); i++ )
        wait 0.05;

    wait 2.6;
    level.fr_room_shown = 1;
}

fr_room_cover()
{
    self endon( "disconnect" );

    if ( !isdefined( level.fr_ch ) || is_true( level.fr_room_shown ) || is_true( level.fr_setup_mode ) )
        return;

    cover = newclienthudelem( self );
    cover.horzalign = "fullscreen";
    cover.vertalign = "fullscreen";
    cover.x = 0;
    cover.y = 0;
    cover.sort = 900;
    cover.foreground = 1;
    cover.alpha = 1;
    cover setshader( "black", 640, 480 );

    while ( !is_true( level.fr_room_shown ) )
        wait 0.05;

    cover fadeovertime( 0.4 );
    cover.alpha = 0;
    wait 0.5;
    cover destroy();
}
// Everyone who's been in this game (level.fr_names, in the order they came). A record or personal best
// is filed under all of them, not only whoever is left at game over: a friend can't carry a game and
// leave so that it counts as a solo record.
fr_players_watch()
{
    level endon( "end_game" );

    for ( ;; )
    {
        fr_players_note();
        wait 1;
    }
}

fr_players_note()
{
    if ( !isdefined( level.fr_names ) )
        level.fr_names = [];

    // (Not a late joiner on their way out: fr_late_join.)
    all = get_players();
    players = [];

    for ( i = 0; i < all.size; i++ )
    {
        if ( !is_true( all[i].fr_late ) )
            players[players.size] = all[i];
    }

    // Someone left: the next restart goes back to the defaults (fr_restart_game), for the players left.
    if ( isdefined( level.fr_most_players ) && players.size < level.fr_most_players )
        level.fr_player_left = 1;

    if ( !isdefined( level.fr_most_players ) || players.size > level.fr_most_players )
        level.fr_most_players = players.size;

    for ( i = 0; i < players.size; i++ )
    {
        seen = 0;

        for ( j = 0; j < level.fr_names.size; j++ )
        {
            if ( level.fr_names[j] == players[i].name )
                seen = 1;
        }

        if ( !seen )
            level.fr_names[level.fr_names.size] = players[i].name;
    }
}

// The player count this game is filed under: everyone who's been in it.
fr_player_count()
{
    fr_players_note();
    return level.fr_names.size;
}

// Someone new joining a game that counts for records once its start round is over: they can't (the user,
// v1.192: two players to round 21, a third joins, and it's a 3-player record for less). Kicked straight
// away, before they're counted. Someone who was in the game already (back after a disconnect) can, and
// anyone can in a game that won't count (settings off their defaults), or during the start round.
fr_late_join()
{
    if ( !isdefined( level.fr_ch ) || level.fr_setup_mode || !isdefined( level.fr_game_start ) || self ishost() )
        return 0;

    if ( level.round_number <= fr_record_floor() || is_true( level.fr_off_default ) || fr_nondefault_text() != "" )
        return 0;

    if ( isdefined( level.fr_names ) )
    {
        for ( j = 0; j < level.fr_names.size; j++ )
        {
            if ( level.fr_names[j] == self.name )
                return 0;
        }
    }

    return 1;
}

fr_late_kick()
{
    iprintln( self.name + " can't join: past the start round of a record game." );
    kick( self getentitynumber() );
}

// "Personal Best: Round 12", or "Personal Best: None yet" (always shown, the user, 2026-11-17).
fr_pb_line()
{
    best = fr_pb_get();

    if ( !isdefined( best ) )
        return "Personal Best: None yet";

    return "Personal Best: Round " + best;
}

// The map's window furthest from the player, with all it needs brought along.
fr_zb_moved( pos, angles, from )
{
    goal = undefined;
    best = -1;

    for ( i = 0; i < level.exterior_goals.size; i++ )
    {
        g = level.exterior_goals[i];

        if ( isdefined( g.zbarrier ) && distancesquared( g.origin, from ) > best )
        {
            goal = g;
            best = distancesquared( g.origin, from );
        }
    }

    if ( !isdefined( goal ) )
    {
        return undefined;
    }

    zb = goal.zbarrier;
    zb.origin = pos;
    zb.angles = angles;
    goal.origin = pos;
    goal.angles = angles;

    if ( isdefined( goal.trigger_location ) )
    {
        goal.trigger_location.origin = pos;
        goal.trigger_location.angles = angles;
    }

    goal.unitrigger_stub = undefined;
    goal maps\mp\zombies\_zm_blockers::blocker_attack_spots();
    return goal;
}

fr_regen_delay()
{
    flag_wait( "initial_blackscreen_passed" );
    level.playerhealth_regularregendelay = 2300;
}

// "Press" in place of "Hold" on the Mystery Box's and Double Tap's prompts (a quick press does it:
// fr_use_assist).
fr_press_prompts()
{
    level endon( "end_game" );
    level thread fr_dt_on_watch();
    flag_wait( "initial_blackscreen_passed" );

    // The box: its prompt run as the game's, then the words swapped.
    if ( isdefined( level.chests ) )
    {
        for ( i = 0; i < level.chests.size; i++ )
        {
            stub = level.chests[i].unitrigger_stub;

            if ( isdefined( stub ) && isdefined( stub.prompt_and_visibility_func ) && !isdefined( stub.fr_old_prompt ) )
            {
                stub.fr_old_prompt = stub.prompt_and_visibility_func;
                stub.prompt_and_visibility_func = ::fr_box_press_prompt;
            }
        }
    }

    // Double Tap: its machine's prompt (the game sets it once, and again when the power comes on).
    for ( ;; )
    {
        machines = getentarray( "zombie_vending", "targetname" );

        for ( i = 0; i < machines.size; i++ )
        {
            m = machines[i];

            // (Only once it's on: before that the game's "power" prompt stays.)
            if ( is_true( level.fr_dt_on ) && isdefined( m ) && isdefined( m.script_noteworthy ) && m.script_noteworthy == "specialty_rof" )
                m sethintstring( "Press ^3[{+activate}]^7 for Double Tap Root Beer [Cost: 2000]" );
        }

        wait 0.5;
    }
}

fr_dt_on_watch()
{
    level waittill( "doubletap_on" );
    wait 0.5;  // (after the game's own prompt for it)
    level.fr_dt_on = 1;
}

fr_box_press_prompt( player )
{
    can_use = self [[ self.stub.fr_old_prompt ]]( player );

    if ( !is_true( can_use ) )
        return can_use;

    target = self.stub.trigger_target;

    if ( isdefined( target ) && is_true( target.grab_weapon_hint ) )
        self sethintstring( "Press ^3[{+activate}]^7 to trade weapons" );
    else if ( isdefined( target ) && isdefined( target.zombie_cost ) )
        self sethintstring( "Press ^3[{+activate}]^7 for Random Weapon [Cost: " + target.zombie_cost + "]" );

    return can_use;
}

// No tactical grenades (EMPs, Monkey Bombs, the Time Bomb...) from the Mystery Box: the tactical button
// opens the menu, so one in your hands would fight it. They're taken off the box's list once the
// game has built it.
fr_no_box_tacticals()
{
    flag_wait( "initial_blackscreen_passed" );

    if ( !isdefined( level.zombie_weapons ) )
        return;

    keys = getarraykeys( level.zombie_weapons );

    for ( i = 0; i < keys.size; i++ )
    {
        if ( is_tactical_grenade( keys[i] ) )
            level.zombie_weapons[keys[i]].is_in_box = 0;
    }
}

// ------------------------------------------------------------------
//  Challenges
// ------------------------------------------------------------------

fr_register_challenges()
{
    if ( isdefined( level.fr_challenges ) )
        return;

    level.fr_challenges = [];

    // The main rooms: the Challenge menu's page, in this order, with their maps. Every room (these and
    // the rest, like Mob - M14 Side, "cellblock") is in the All Rooms folder under them, by map.
    level.fr_main_rooms = array( "shaft", "topbarn", "diner", "garage", "warehouse", "corridor", "candy", "cdstreet", "cellblock", "yellowhouse", "driveway", "church" );

    // Each challenge's default settings: used when the map loads and on map_restart. Settings
    // changed in the menu carry over through fast_restart and the menu's Restart.
    ch = fr_add_challenge( "shaft", "Shaft", "dierise", "Die Rise", "zm_highrise", "rooftop", "zclassic", "zclassic" );
    ch.defaults["round"] = 10;
    ch.defaults["walkers"] = 0;   // no walkers (only the bigger rooms and zones have them)
    ch.defaults["speed"] = 0;     // 0 Normal, 1 Walk, 2 Jog, 3 Run, 4 Sprint, 5 Super Sprint
    ch.defaults["health"] = 250;  // 250 = Juggernog (with its icon), 340 = Juggernog + perma Jug (+90); 50 / 100 / 150 / 200 without (200: the Juggernog icon with your health written across it)
    ch.defaults["magic"] = 1;
    ch.main_func = getfunction( "scripts/zm/bfr_shaft", "shaft_main" );
    ch.init_func = getfunction( "scripts/zm/bfr_shaft", "shaft_init" );
    ch.splits_file = "shaft/splits.txt";
    ch.best_prefix = "shaft_best_";

    ch = fr_add_challenge( "topbarn", "Top Barn", "farm", "Farm", "zm_transit", "farm", "zsurvival", "zstandard" );
    ch.defaults["round"] = -1;    // 10 for 1-2 players, 15 for 3-4
    ch.dt_with_magic = 1;         // magic on brings the Double Tap machine
    ch.defaults["walkers"] = 0;   // no walkers (the user, v1.18)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;
    ch.defaults["magic"] = 0;     // no perk machines (so no Double Tap), no Mystery Box
    ch.magic_setting = 1;         // Magic shows in the menu (Shaft leaves magic on and hides it)
    ch.init_func = getfunction( "scripts/zm/bfr_topbarn", "tb_init" );
    ch.splits_file = "topbarn/splits.txt";
    ch.best_prefix = "tb_best_";

    ch = fr_add_challenge( "corridor", "Corridor", "dierise", "Die Rise", "zm_highrise", "rooftop", "zclassic", "zclassic" );
    ch.defaults["round"] = -1;    // with grenades to buy or Double Tap: 10 for 1-2 players, 15 for 3-4 (otherwise 10)
    ch.dt_with_power = 1;         // power on brings the Double Tap elevator
    ch.defaults["walkers"] = 1;   // walkers on in the bigger rooms and zones (the user, 2026-11-20)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // the hallway elevator's Double Tap
    ch.defaults["power"] = 0;     // power off: the elevator stays parked a floor up, no Double Tap
    ch.power_setting = 1;         // Power shows in the menu
    ch.wall_weapon = "m14_zm";
    ch.main_func = getfunction( "scripts/zm/bfr_corridor", "pc_main" );
    ch.init_func = getfunction( "scripts/zm/bfr_corridor", "pc_init" );
    ch.splits_file = "corridor/splits.txt";
    ch.best_prefix = "pc_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: the whole corridor
    ch.zones = [];
    ch.zones[0] = fr_add_zone( "M14 Side", "M14 side - the hallway.", "corridor/splits_zone_a.txt", "pc_a_best_" );
    ch.zones[0].defaults["walkers"] = 0;
    ch.zones[0].no_power = 1;     // the Double Tap elevator is on the other side: no Power setting
    ch.zones[1] = fr_add_zone( "Olympia Side", "Olympia side - the elevator room.", "corridor/splits_zone_b.txt", "pc_b_best_" );
    ch.zones[1].defaults["walkers"] = 0;
    ch.zones[0].defaults["health"] = 250;  // M14 Side: Juggernog on by default
    ch.zones[1].defaults["health"] = 150;  // Olympia Side: three hits solo (the user, v1.17)
    ch.zones[1].coop_health = 100;         // solo only: two hits in co-op (the user, v1.191)
    ch.zones[1].wall_weapon = "rottweil72_zm";  // Olympia instead of the M14

    ch = fr_add_challenge( "candy", "Candy Shop", "buried", "Buried", "zm_buried", "processing", "zclassic", "zclassic" );
    ch.defaults["round"] = -1;    // with claymores to buy (they count like grenades): 10 for 1-2 players, 15 for 3-4
    ch.defaults["walkers"] = 1;   // walkers in Default and Both Sides, none in M14 / Olympia / Double Side (the user, v1.18)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // the game's own perks and Mystery Box (none in the room to reach)
    ch.wall_weapon = "m14_zm";    // placed in setup mode
    ch.init_func = getfunction( "scripts/zm/bfr_candy", "cs_init" );
    ch.main_func = ::cs_main;
    ch.splits_file = "candy/splits.txt";
    ch.best_prefix = "cs_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: both rooms, first floor only
    ch.zone_off_desc = "Both sides, downstairs only.";
    ch.zones = [];
    ch.zones[0] = fr_add_zone( "M14 Side", "M14 side.", "candy/splits_zone_a.txt", "cs_a_best_" );
    ch.zones[1] = fr_add_zone( "Olympia Side", "Olympia side.", "candy/splits_zone_b.txt", "cs_b_best_" );
    ch.zones[0].defaults["health"] = 150;  // M14 Side: three hits solo (user, 2026-11-22)
    ch.zones[0].coop_health = 100;
    ch.zones[1].defaults["health"] = 150;  // Olympia Side: three hits solo (user, 2026-11-22)
    ch.zones[1].coop_health = 100;
    ch.zones[2] = fr_add_zone( "Both Sides", "Both floors and the balcony.", "candy/splits_zone_c.txt", "cs_c_best_" );
    ch.zones[0].defaults["walkers"] = 0;
    ch.zones[1].defaults["walkers"] = 0;
    ch.zones[3] = fr_add_zone( "Double Side", "Split co-op, revive through the window.", "candy/splits_zone_d.txt", "cs_d_best_" );
    ch.zones[3].with_default = 1;  // listed with Default, above the other zones
    ch.zones[3].min_players = 2;   // co-op only: greyed out in the menu solo, and no solo records
    ch.zones[3].defaults["walkers"] = 0;

    // Double Side's Player Sides (in the menu): the side each player starts on, by player number (white,
    // blue, yellow, green). 0 = random, 1 = the M14 side, 2 = the Olympia side.
    for ( i = 0; i < 4; i++ )
        ch.defaults["side" + i] = 0;

    // The Church (Buried): registered in its own script, BFR_church.gsc (ch_register), as BFR.gsc is at
    // the game's limit for text and names in one script.
    f = getfunction( "scripts/zm/bfr_church", "ch_register" );

    if ( isdefined( f ) )
        [[ f ]]();

    // The Warehouse (TranZit's Power Station, v1.2): registered in its own script, BFR_warehouse.gsc.
    f = getfunction( "scripts/zm/bfr_warehouse", "wh_register" );

    if ( isdefined( f ) )
        [[ f ]]();

    ch = fr_add_challenge( "diner", "Diner", "transit", "Diner", "zm_transit", "transit", "zclassic", "zclassic" );
    ch.defaults["round"] = -1;    // with Double Tap: 10 for 1-2 players, 15 for 3-4 (otherwise 10)
    ch.dt_with_power = 1;         // power on turns on Double Tap (where Speed Cola was)
    ch.defaults["power"] = 0;
    ch.power_setting = 1;         // Power shows in the menu
    ch.power_desc = "Double Tap where Speed Cola was.";
    ch.defaults["walkers"] = 1;   // walkers in Default and Both Sides, none on the Roof (the user, v1.18)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // the game's own perks and Mystery Box (none in the Diner to use)
    ch.wall_weapon = "m14_zm";    // in place of the MP5 wall-buy
    ch.main_func = getfunction( "scripts/zm/bfr_diner", "dn_main" );
    ch.init_func = getfunction( "scripts/zm/bfr_diner", "dn_init" );
    // No zone ("Default"): inside the Diner; its zones "Roof" and "Both Sides" (downstairs and the
    // roof). dn_init turns the menu's choice into the Diner's own zone numbers (level.dn_zone). Each
    // keeps its records.
    ch.splits_file = "diner/barriers_zone_a.txt";  // (fresh with four barriers: was splits_zone_a.txt)
    ch.best_prefix = "dn_a2_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: inside the Diner
    ch.zone_off_desc = "Inside the Diner, with the M14.";
    ch.zones = [];
    ch.zones[0] = fr_add_zone( "Roof", "The roof, with the M14.", "diner/splits_zone_b.txt", "dn_b_best_" );
    ch.zones[0].no_power = 1;     // Double Tap is downstairs: no Power setting
    ch.zones[0].defaults["walkers"] = 0;
    ch.zones[1] = fr_add_zone( "Both Sides", "Downstairs and the roof.", "diner/barriers_both.txt", "dn2_best_" );  // (fresh with four barriers: was splits.txt)
    ch.zones[1].defaults["walkers"] = 1;

    ch = fr_add_challenge( "garage", "Garage", "transit", "Diner", "zm_transit", "transit", "zclassic", "zclassic" );
    ch.defaults["round"] = -1;    // with grenades to buy or Double Tap: 10 for 1-2 players, 15 for 3-4 (otherwise 10)
    ch.dt_with_power = 1;         // power on brings the Double Tap machine (placed in setup mode)
    ch.defaults["power"] = 0;
    ch.power_setting = 1;         // Power shows in the menu
    ch.power_label = "Magic";     // here it's perks and the box: the Double Tap machine and the Mystery Box
    ch.power_desc = "Double Tap and the Mystery Box.";
    ch.box_with_power = 1;        // its Magic (power) setting brings the Mystery Box to the garage (start points)
    ch.defaults["walkers"] = 1;   // walkers in Default and Both Sides, none in the Alley (the user, v1.18)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // the game's own perks (the Mystery Box is taken out)
    ch.wall_weapon = "m14_zm";    // placed in setup mode
    ch.main_func = getfunction( "scripts/zm/bfr_garage", "gr_main" );
    ch.init_func = getfunction( "scripts/zm/bfr_garage", "gr_init" );
    // No zone ("Default"): the M14 side; its zones "Alley" (the Olympia side) and "Both Sides" (both
    // sides). gr_init turns the menu's choice into the garage's own side numbers (level.gr_zone). Each
    // keeps its records.
    ch.splits_file = "garage/splits_zone_a.txt";
    ch.best_prefix = "gr_a_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: the M14 side
    ch.zone_off_desc = "The service bay, with the M14.";
    ch.zones = [];
    ch.zone_off_name = "Default";
    ch.zones[0] = fr_add_zone( "Alley", "The alley side, with the Olympia.", "garage/splits_zone_b.txt", "gr_b_best_" );
    ch.zones[0].defaults["walkers"] = 0;
    ch.zones[1] = fr_add_zone( "Both Sides", "The whole garage and alley.", "garage/splits.txt", "gr_best_" );
    ch.zones[1].defaults["walkers"] = 1;
    ch.zones[0].defaults["health"] = 150;  // Alley: 150 solo by default (user, 2026-11-21; was 250, Juggernog)
    ch.zones[0].coop_health = 100;         // solo only: none in co-op (user, 2026-11-15)

    ch = fr_add_challenge( "cellblock", "Mob - M14 Side", "prison", "Mob of the Dead", "zm_prison", "prison", "zclassic", "zclassic" );
    ch.defaults["round"] = -1;    // 10 for 1-2 players, 15 for 3-4 (was 10 for everyone before beta 1.0)
    ch.defaults["walkers"] = 1;   // walkers on in the bigger rooms and zones (the user, 2026-11-20)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // the game's own perks (the Mystery Box is taken out)
    ch.main_func = getfunction( "scripts/zm/bfr_mob", "mb_main" );
    ch.init_func = getfunction( "scripts/zm/bfr_mob", "mb_init" );
    // Just the M14 side (the old Zone A: its splits and records), with a barricade in the library's
    // doorway. (Both Sides and Olympia Side aren't in the menu any more: mb_init still has them, as
    // level.mb_zone 0 and 2.)
    ch.splits_file = "cellblock/splits_zone_a.txt";
    ch.best_prefix = "mb_a_best_";

    ch = fr_add_challenge( "cdstreet", "C-D Street", "prison", "Mob of the Dead", "zm_prison", "prison", "zclassic", "zclassic" );
    ch.defaults["round"] = -1;    // with grenades to buy: 10 for 1-2 players, 15 for 3-4
    ch.defaults["walkers"] = 1;   // walkers in every zone (the user, v1.18)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // the game's own perks (the Mystery Box is taken out)
    ch.wall_weapon = "m14_zm";    // in place of the B23R wall-buy
    ch.main_func = getfunction( "scripts/zm/bfr_mob", "mb_main" );     // the same load-time changes as the Cell Block
    ch.init_func = getfunction( "scripts/zm/bfr_mob", "cd_init" );
    ch.splits_file = "cdstreet/splits_zone_c.txt";  // the old Zone C's splits and best times
    ch.best_prefix = "cd_c_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: C-D Street and the library
    ch.zone_off_desc = "C-D Street and the library.";
    ch.zones = [];
    ch.zones[0] = fr_add_zone( "M14 Side", "M14 side - C-D Street.", "cdstreet/splits_zone_a.txt", "cd_a_best_" );
    ch.zones[1] = fr_add_zone( "Olympia Side", "Olympia side - the library.", "cdstreet/splits_zone_b.txt", "cd_b_best_" );

    ch = fr_add_challenge( "yellowhouse", "Yellow House", "nuked", "Nuketown", "zm_nuked", "nuked", "zsurvival", "zstandard" );
    ch.defaults["round"] = -1;    // with Double Tap: 10 for 1-2 players, 15 for 3-4 (otherwise 10)
    ch.dt_with_power = 1;         // its Magic (power) setting brings Double Tap (placed in setup mode)
    ch.defaults["power"] = 0;
    ch.power_setting = 1;
    ch.power_label = "Magic";     // no perk machines come down; Magic on brings Double Tap alone
    ch.power_desc = "Double Tap and the Mystery Box.";
    ch.box_with_power = 1;        // and the Mystery Box (start points: the room's buys + 2000 + 950)
    ch.defaults["walkers"] = 0;   // no walkers in either zone (the user, v1.17)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 150;  // three hits (the user, v1.17)
    ch.defaults["magic"] = 1;     // (no perk machines come down, and the Mystery Box is taken out)
    ch.wall_weapon = "m14_zm";    // in place of the M16 wall-buy
    ch.main_func = getfunction( "scripts/zm/bfr_nuketown", "nk_main" );
    ch.init_func = getfunction( "scripts/zm/bfr_nuketown", "nk_init" );
    ch.splits_file = "yellowhouse/splits.txt";
    ch.best_prefix = "nk_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: downstairs only
    ch.zone_off_desc = "Downstairs only.";
    ch.zone_off_no_power = 1;     // Double Tap is upstairs: no Magic setting
    ch.zones = [];
    ch.zones[0] = fr_add_zone( "Whole House", "The whole house, with the M14 and grenades.", "yellowhouse/splits_zone_a.txt", "nk_a_best_" );

    ch = fr_add_challenge( "driveway", "Green House", "nuked", "Nuketown", "zm_nuked", "nuked", "zsurvival", "zstandard" );
    ch.defaults["round"] = -1;    // with Double Tap: 10 for 1-2 players, 15 for 3-4 (otherwise 10)
    ch.dt_with_power = 1;         // its Magic (power) setting brings Double Tap (placed in setup mode)
    ch.defaults["power"] = 0;
    ch.power_setting = 1;
    ch.power_label = "Magic";
    ch.power_desc = "Double Tap and the Mystery Box.";
    ch.box_with_power = 1;        // and the Mystery Box (start points)
    ch.defaults["walkers"] = 1;   // walkers on in the bigger rooms and zones (the user, 2026-11-20)
    ch.defaults["speed"] = 0;
    ch.defaults["health"] = 100;  // no Juggernog: two hits
    ch.defaults["magic"] = 1;     // (no perk machines come down, and the Mystery Box is taken out)
    ch.wall_weapon = "m14_zm";    // placed in setup mode
    ch.main_func = getfunction( "scripts/zm/bfr_nuketown", "nk_main" );     // Nuketown's load-time changes (the perks)
    ch.init_func = getfunction( "scripts/zm/bfr_nuketown", "dw_init" );
    ch.splits_file = "driveway/splits.txt";
    ch.best_prefix = "dw_best_";
    ch.defaults["zone"] = 0;      // 0 = no zone: the driveway and the green house, through the garage's hole
    ch.zone_off_desc = "The driveway and the green house.";
    ch.zones = [];
    ch.zones[0] = fr_add_zone( "House Only", "The green house only.", "driveway/splits_zone_a.txt", "dw_a_best_" );
    ch.zones[0].defaults["walkers"] = 0;
    ch.zones[0].defaults["health"] = 150;  // (House Only: three hits, the user, beta 1.1)
    ch.zones[1] = fr_add_zone( "Driveway", "The driveway and the garage.", "driveway/splits_zone_b.txt", "dw_b_best_" );
}

// A zone: a smaller section of a challenge, with its own splits and best times.
fr_add_zone( name, desc, splits_file, best_prefix )
{
    z = spawnstruct();
    z.name = name;
    z.desc = desc;
    z.splits_file = splits_file;
    z.best_prefix = best_prefix;
    z.defaults = [];  // its own defaults, in place of the challenge's (fr_zone_default)
    return z;
}

// A zone of the challenge being played that needs more players than count (its min_players: Double
// Side is co-op only). 0 for no zone.
fr_zone_needs_more( zone, count )
{
    if ( !isdefined( level.fr_ch ) || !isdefined( level.fr_ch.zones ) || !isdefined( zone ) || zone < 1 )
        return 0;

    z = level.fr_ch.zones[zone - 1];

    if ( !isdefined( z.min_players ) )
        return 0;

    return count < z.min_players;
}

// A setting's default in a zone: the zone's own if it has one, otherwise the challenge's.
fr_zone_default( ch, zone, key )
{
    if ( isdefined( zone ) && zone > 0 && isdefined( ch.zones ) && zone <= ch.zones.size && isdefined( ch.zones[zone - 1].defaults[key] ) )
    {
        // (A default health for solo only, the Garage's Alley: with more players, its co-op one.)
        if ( key == "health" && isdefined( ch.zones[zone - 1].coop_health ) && fr_player_count() > 1 )
            return ch.zones[zone - 1].coop_health;

        return ch.zones[zone - 1].defaults[key];
    }

    return ch.defaults[key];
}

// A zone whose default health is one thing solo and another in co-op (the Garage's Alley: Juggernog
// solo, none in co-op): a game on the default follows the number of players, from the start and if
// someone joins later. The saved setting stays the solo default, so the next solo game has it again.
// (So in co-op there, picking the solo default by hand gives the co-op one.)
fr_coop_health_watch()
{
    level endon( "end_game" );
    ch = level.fr_ch;

    if ( !isdefined( ch ) || !isdefined( ch.zones ) || level.fr_zone <= 0 || level.fr_zone > ch.zones.size )
        return;

    z = ch.zones[level.fr_zone - 1];

    if ( !isdefined( z.coop_health ) || !isdefined( z.defaults["health"] ) )
        return;

    was = z.defaults["health"];

    for ( ;; )
    {
        now = fr_zone_default( ch, level.fr_zone, "health" );

        if ( now != was )
        {
            if ( level.fr_health == was )
                level.fr_health = now;

            if ( level.fr_health_setting == was )
                level.fr_health_setting = now;

            was = now;
            level notify( "fr_settings_changed" );
        }

        wait 0.5;
    }
}

// Whether a zone (0 = no zone) plays without the Power / Magic setting, out of reach of the Double Tap:
// the challenge's zone_off_no_power for no zone, the zone's own no_power for a zone.
fr_zone_no_power( ch, zone )
{
    if ( !isdefined( zone ) || zone <= 0 )
        return is_true( ch.zone_off_no_power );

    return isdefined( ch.zones ) && zone <= ch.zones.size && is_true( ch.zones[zone - 1].no_power );
}

// "Corridor", or "Corridor - M14 Side" when a zone is on.
fr_challenge_title()
{
    if ( isdefined( level.fr_zone ) && level.fr_zone > 0 )
        return level.fr_ch.name + " - " + level.fr_ch.zones[level.fr_zone - 1].name;

    return level.fr_ch.name;
}

fr_add_challenge( id, name, mapkey, mapname, map, loc, group, gametype )
{
    ch = spawnstruct();
    ch.id = id;
    ch.name = name;
    ch.mapkey = mapkey;
    ch.mapname = mapname;
    ch.map = map;
    ch.loc = loc;
    ch.group = group;
    ch.gametype = gametype;
    ch.defaults = [];
    level.fr_challenges[level.fr_challenges.size] = ch;
    return ch;
}

// Which challenge map this is ("dierise", "farm"), or undefined.
fr_detect_mapkey()
{
    mapname = getdvar( "mapname" );
    loc = getdvar( "ui_zm_mapstartlocation" );

    if ( isdefined( level.scr_zm_map_start_location ) )
        loc = level.scr_zm_map_start_location;

    if ( mapname == "zm_highrise" )
        return "dierise";

    if ( mapname == "zm_transit" && loc == "farm" )
        return "farm";

    // TranZit's normal game (not Farm, Town or the Bus Depot on their own).
    if ( mapname == "zm_transit" && ( loc == "transit" || loc == "" || loc == "default" ) )
        return "transit";

    // Buried's normal game (not Grief or Turned on the street).
    if ( mapname == "zm_buried" && ( loc == "processing" || loc == "" || loc == "default" ) )
        return "buried";

    // Mob of the Dead's normal game (not Grief in the cell block).
    if ( mapname == "zm_prison" && ( loc == "prison" || loc == "" || loc == "default" ) )
        return "prison";

    // Nuketown (it only has the one mode).
    if ( mapname == "zm_nuked" )
        return "nuked";

    return undefined;
}

// The challenge last played on this map, or the map's first challenge.
fr_pick_challenge( mapkey )
{
    last = fr_get( "last_" + mapkey );
    first = undefined;

    for ( i = 0; i < level.fr_challenges.size; i++ )
    {
        ch = level.fr_challenges[i];

        if ( ch.mapkey != mapkey )
            continue;

        if ( isdefined( last ) && ch.id == last )
            return ch;

        if ( !isdefined( first ) )
            first = ch;
    }

    return first;
}

// ------------------------------------------------------------------
//  Saved settings
//    "fr_<key>" dvars last while the game is open; the file keeps them between sessions.
// ------------------------------------------------------------------

fr_io_available()
{
    return getdvar( "scr_allowFileIo" ) == "1";
}

fr_load_settings()
{
    if ( isdefined( level.fr_saved ) )
        return;

    level.fr_saved = [];

    if ( !fr_io_available() || !fs_testfile( "firstrooms/settings.txt" ) )
        return;

    f = fs_fopen( "firstrooms/settings.txt", "read" );
    contents = fs_read( f );
    fs_fclose( f );

    if ( !isdefined( contents ) )
        return;

    lines = strtok( contents, "\n" );

    for ( i = 0; i < lines.size; i++ )
    {
        parts = strtok( lines[i], " " );

        if ( parts.size >= 2 )
            level.fr_saved[parts[0]] = parts[1];
    }
}

fr_get( key )
{
    d = getdvar( "fr_" + key );

    if ( d != "" )
        return d;

    fr_load_settings();

    if ( isdefined( level.fr_saved[key] ) )
        return level.fr_saved[key];

    return undefined;
}

fr_set( key, value )
{
    fr_load_settings();
    level.fr_saved[key] = "" + value;
    setdvar( "fr_" + key, "" + value );

    if ( !fr_io_available() )
        return;

    out = "";
    keys = getarraykeys( level.fr_saved );

    for ( i = 0; i < keys.size; i++ )
        out = out + keys[i] + " " + level.fr_saved[keys[i]] + "\n";

    f = fs_fopen( "firstrooms/settings.txt", "write" );
    fs_write( f, out );
    fs_fclose( f );
}

// Menu settings live in "fr_<challenge>_<setting>" dvars for as long as the game is open. They're
// only read after the menu's Restart; otherwise the challenge's defaults are used.
fr_ch_value( ch, key )
{
    // The zone: this game's (a zone picked, or Reset to Challenge Defaults, restarts on the defaults
    // into a zone: fr_reset_zone until fr_init has read it, then level.fr_zone).
    if ( key == "zone" && isdefined( level.fr_ch ) && ch == level.fr_ch )
    {
        if ( is_true( level.fr_zone_set ) )
            return level.fr_zone;

        if ( getdvar( "fr_reset_zone" ) != "" )
            return int( getdvar( "fr_reset_zone" ) );
    }

    if ( is_true( level.fr_keep ) )
    {
        v = getdvar( "fr_" + ch.id + "_" + key );

        if ( v != "" )
            return int( v );
    }

    return ch.defaults[key];
}

fr_ch_set( ch, key, value )
{
    setdvar( "fr_" + ch.id + "_" + key, "" + value );
}

fr_reset_settings( ch )
{
    keys = getarraykeys( ch.defaults );

    for ( i = 0; i < keys.size; i++ )
        fr_ch_set( ch, keys[i], ch.defaults[keys[i]] );
}

// Keep the applied settings or go back to the defaults?
//   Menu: Restart keeps them, Reset to Challenge Defaults / picking a challenge doesn't (marks set just
//   before the restart).
//   Console: fast_restart restarts the running map, so the game clock keeps counting from where it
//   was; loading the map or map_restart starts a fresh server with the clock back near zero.
fr_decide_keep()
{
    if ( isdefined( level.fr_keep ) )
        return;

    if ( getdvar( "fr_force_default" ) == "1" )
        level.fr_keep = 0;
    else if ( getdvar( "fr_keep_settings" ) == "1" )
        level.fr_keep = 1;
    else
        level.fr_keep = gettime() > 3000;

    setdvar( "fr_force_default", "0" );
}

// Theater: which room and zone this game is, for the records helper, which ties it to the film being
// recorded (the Theater list then shows the room's picture). Written once the game starts; a film that
// holds several games gets the last one's.
fr_note_film( ch )
{
    level waittill( "start_of_round" );

    if ( !fr_io_available() )
        return;

    f = fs_fopen( "firstrooms/film.txt", "write" );
    fs_write( f, "room " + ch.id + "\nzone " + level.fr_zone + "\ndemo " + getdvar( "demo_currentDemo" ) + "\n" );
    fs_fclose( f );
}

// Photo mode: the game's out-of-bounds kill (the laugh, then death, for standing outside the open
// zones) leaves you alone. It asks level.player_out_of_playable_area_monitor_callback before killing;
// the map's own (if it has one, set while the map loads) is kept and asked as before otherwise.
fr_photo_oob_hook()
{
    flag_wait( "initial_blackscreen_passed" );
    wait 1;
    level.fr_oob_callback = level.player_out_of_playable_area_monitor_callback;
    level.player_out_of_playable_area_monitor_callback = ::fr_photo_oob_callback;
}

fr_photo_oob_callback()
{
    if ( self fr_photo_safe() )
        return 0;

    if ( isdefined( level.fr_oob_callback ) )
        return self [[ level.fr_oob_callback ]]();

    return 1;
}

// Photo mode (fr_photo_watch): death barriers and falls leave this player alone.
fr_photo_safe()
{
    return is_true( self.fr_photo_on ) || getdvar( "fr_photo" ) == "1";
}

// The menu's "keep my settings" mark is used up once the game actually starts. (Restarts before
// round 1 - like B2FR's permaperk restart - still keep them.)
fr_keep_settings_used()
{
    level waittill( "start_of_round" );
    setdvar( "fr_keep_settings", "0" );
}

// ------------------------------------------------------------------
//  Magic
// ------------------------------------------------------------------

// Mob of the Dead's game over plays the Easter egg's bad ending music (set in main() too, and again once
// the game's under way in case the map's set-up cleared it). Nothing else of the ending: no white flash.
fr_mob_bad_ending()
{
    flag_wait( "start_zombie_round_logic" );
    level.sndgameovermusicoverride = "game_over_final_bad";

    level waittill( "end_game" );
    level.sndgameovermusicoverride = "game_over_final_bad";
}

// Copy of maps\mp\zombies\_zm::init_shellshocks(), which the game runs right after reading its
// "magic" setting. Only used when magic is set to off: turns it off exactly like the game's own
// no-magic mode (no perk machines, no Mystery Box, no power-ups).
fr_init_shellshocks()
{
    level.player_killed_shellshock = "zombie_death";
    precacheshellshock( level.player_killed_shellshock );
    precacheshellshock( "pain" );
    precacheshellshock( "explosion" );

    level.enable_magic = 0;
    level.fr_magic_hooked = 1;
}

// Backup for when the setting couldn't be changed in time: removes every perk machine (and
// Pack-a-Punch), hides the Mystery Box and stops power-ups.
fr_script_no_magic()
{
    flag_wait( "fr_challenge_ready" );
    flag_wait( "start_zombie_round_logic" );
    wait 0.05;

    level.enable_magic = 0;
    away = ( 0, 0, -10000 );
    triggers = getentarray( "zombie_vending", "targetname" );
    packs = getentarray( "zombie_vending_upgrade", "targetname" );

    for ( i = 0; i < packs.size; i++ )
        triggers[triggers.size] = packs[i];

    for ( i = 0; i < triggers.size; i++ )
    {
        t = triggers[i];
        fr_move_away( t.machine, away );
        fr_move_away( t.clip, away );
        fr_move_away( t.bump, away );
        t trigger_off();
    }

    if ( isdefined( level.chests ) )
    {
        for ( i = 0; i < level.chests.size; i++ )
            level.chests[i] thread maps\mp\zombies\_zm_magicbox::hide_chest();
    }

    fr_apply_powerups();
}

// The game's cap on board points, kept at nothing: the game sets it afresh at the start of every round
// (50 a round, up to 500), just before "start_of_round", so it's set back each time after that.
fr_no_board_points()
{
    level endon( "end_game" );

    for ( ;; )
    {
        if ( isdefined( level.zombie_vars ) )
            level.zombie_vars["rebuild_barrier_cap_per_round"] = 0;

        level waittill( "start_of_round" );
    }
}

fr_move_away( ent, away )
{
    if ( !isdefined( ent ) )
        return;

    ent unlink();
    ent hide();
    ent.origin = ent.origin + away;
}

// ------------------------------------------------------------------
//  Round start, walkers, zombie speed, power-ups
// ------------------------------------------------------------------

fr_start_round()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    // Walkers come from the game's speed-change system (both maps set speed_change_round = 15).
    // Remember the map's own value so the menu can switch it on and off.
    level.fr_walker_round = level.speed_change_round;

    if ( !isdefined( level.fr_walker_round ) )
        level.fr_walker_round = 15;

    level thread fr_keep_walkers();
    fr_apply_powerups();
    fr_hook_zombie_speed();

    fr_remove_carpenter();

    // No points for rebuilding barricades, the game's own or this mod's: the game pays a board only
    // while the player's boards this round are under its cap, and the cap is now nothing.
    level thread fr_no_board_points();

    // The default start round, now that everyone's in.
    if ( level.fr_round_auto )
    {
        level.fr_start_round = fr_auto_round();
        level.fr_loaded_round = level.fr_start_round;
        level notify( "fr_settings_changed" );
    }

    r = level.fr_start_round;

    if ( r <= 1 )
        return;

    // Power-up drops as if the game had been played from round 1 (fr_drop_head_start). Must be set
    // before "begin_spawning", which comes ~2s after this flag.
    fr_drop_head_start( r );

    // Zombie speed and spawn rate exactly as a normal game has them on this round. The game
    // updates both at the end of each round, before the round number goes up, so round r plays
    // with speed (r - 1) x 8 and a spawn delay that has been cut by 5% (r - 1) times.
    // Zombie health and the zombie count come from level.round_number when the round starts.
    level.start_round = r;
    level.round_number = r;

    if ( level.gamedifficulty == 0 )
        level.zombie_move_speed = ( r - 1 ) * level.zombie_vars["zombie_move_speed_multiplier_easy"];
    else
        level.zombie_move_speed = ( r - 1 ) * level.zombie_vars["zombie_move_speed_multiplier"];

    for ( i = 1; i < r; i++ )
    {
        timer = level.zombie_vars["zombie_spawn_delay"];

        if ( timer > 0.08 )
            level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;
        else
            level.zombie_vars["zombie_spawn_delay"] = 0.08;
    }
}

// The default start round for a challenge that has one by player count: 10 for one or two players, 15
// for three or four (rounds a team that size gets through anyway, so it just saves time).
fr_auto_round()
{
    // (Beta 1.0, the user: every room with a start round by player count starts 3 and 4 players on 15,
    // whatever it has to buy. Shaft keeps its own 10.)
    if ( get_players().size >= 3 )
        return 15;

    return 10;
}

// ------------------------------------------------------------------
//  The use button
// ------------------------------------------------------------------

// In place of the game's player_fails_blocker_repair_trigger_preamble(): the same checks, but
// rebuilding a window starts as soon as use is pressed (the game waited for it to be held a quarter
// of a second first), so a quick press while walking past puts a board back, and once started it
// keeps going, a board a second, for as long as you stay at the window, with use let go: you can
// shoot while boarding (on a controller, holding use with a gun that isn't full reloads). Leaving the
// window, or a pause of more than a board's time, ends it: the next window needs a press again.
fr_blocker_repair_preamble( player, players, trigger, hold_required )
{
    if ( !isdefined( trigger ) )
        return true;

    if ( !is_player_valid( player ) )
        return true;

    if ( players.size == 1 && isdefined( players[0].intermission ) && players[0].intermission == 1 )
        return true;

    if ( player in_revive_trigger() )
        return true;

    if ( player usebuttonpressed() )
    {
        player.fr_board_trigger = trigger;
        player.fr_board_time = gettime();
        return false;
    }

    // Still boarding this window: standing at it, the last board not long ago.
    if ( isdefined( player.fr_board_trigger ) && player.fr_board_trigger == trigger && gettime() - player.fr_board_time < 1600 && player istouching( trigger ) )
    {
        player.fr_board_time = gettime();
        return false;
    }

    player.fr_board_trigger = undefined;
    return true;
}

// On a controller, use and reload share a button, and with a gun that isn't full a quick press
// reloads: the game only buys from a wall-buy once the button has been held. Here a quick press at a
// wall-buy, claymores too (standing in its buy area, facing it), buys straight away, like the
// keyboard's use key.
// (If the game buys too, the second buy finds the gun or its ammo already full and costs nothing.)
fr_use_assist()
{
    self endon( "disconnect" );
    level endon( "end_game" );
    was_down = 0;

    for ( ;; )
    {
        wait 0.05;
        down = self usebuttonpressed();

        if ( down && !was_down && self gamepadusedlast() )
            self fr_use_assist_press();

        was_down = down;
    }
}

fr_use_assist_press()
{
    if ( !isdefined( level._unitriggers ) || !isdefined( level._unitriggers.trigger_pool ) )
        return;

    if ( self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
        return;

    // A perk machine (Double Tap): its own trigger, not one of the pooled ones.
    if ( self fr_use_assist_perk() )
        return;

    trig = level._unitriggers.trigger_pool[self getentitynumber()];

    if ( !isdefined( trig ) || !isdefined( trig.stub ) )
        return;

    // The Mystery Box (its stub passes the press on to the box) and the Garage's barricades (rebuilt
    // from inside: no facing needed, as with the game's windows).
    if ( isdefined( trig.stub.gr_bar ) || ( isdefined( trig.stub.trigger_target ) && isdefined( trig.stub.trigger_target.zbarrier ) ) )
    {
        if ( self istouching( trig ) )
            trig notify( "trigger", self );

        return;
    }

    // Gun, grenade and claymore wall-buys (the game's and the challenges' own: "weapon_upgrade",
    // and "claymore_purchase").
    if ( !isdefined( trig.stub.targetname ) )
        return;

    if ( trig.stub.targetname != "weapon_upgrade" && trig.stub.targetname != "claymore_purchase" )
        return;

    // Claymores already bought: the game hides that prompt, so a quick press there is just a reload
    // (not its "already have them" hint).
    if ( trig.stub.targetname == "claymore_purchase" && self is_player_placeable_mine( "claymore_zm" ) )
        return;

    if ( !self istouching( trig ) || self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
        return;

    // Facing it, roughly (the game asks you to look at a wall-buy).
    to = trig.stub.origin - self geteye();
    fwd = anglestoforward( self getplayerangles() );

    if ( vectordot( vectornormalize( to ), fwd ) < 0.5 )
        return;

    trig notify( "trigger", self );
}

// A quick press at a perk machine (standing in its buy area): bought straight away. (If the game buys
// too, the second finds the perk already had and costs nothing.) Whether there was one.
fr_use_assist_perk()
{
    machines = getentarray( "zombie_vending", "targetname" );

    for ( i = 0; i < machines.size; i++ )
    {
        if ( isdefined( machines[i] ) && self istouching( machines[i] ) )
        {
            machines[i] notify( "trigger", self );
            return 1;
        }
    }

    return 0;
}

// ------------------------------------------------------------------
//  Buying ammo
// ------------------------------------------------------------------

// In place of the game's ammo_give(): buying ammo at a wall-buy fills the clip as well as the stock,
// like Black Ops 1 (the game only filled the stock, so you still had to reload). Ammo is for sale
// when the game sells it, while the stock isn't full, and costs the same; grenades are the game's.
fr_ammo_give( weapon )
{
    give_ammo = 0;

    if ( !is_offhand_weapon( weapon ) )
    {
        weapon = maps\mp\zombies\_zm_weapons::get_weapon_with_attachments( weapon );

        if ( isdefined( weapon ) )
        {
            clipcount = self getweaponammoclip( weapon );
            currstock = self getammocount( weapon );

            if ( currstock - clipcount < weaponstartammo( weapon ) )
                give_ammo = 1;
        }
    }
    else if ( self maps\mp\zombies\_zm_weapons::has_weapon_or_upgrade( weapon ) )
    {
        if ( self getammocount( weapon ) < weaponmaxammo( weapon ) )
            give_ammo = 1;
    }

    if ( !give_ammo )
        return false;

    self play_sound_on_ent( "purchase" );
    self givemaxammo( weapon );
    alt_weap = weaponaltweaponname( weapon );

    if ( "none" != alt_weap )
        self givemaxammo( alt_weap );

    if ( is_offhand_weapon( weapon ) )
        return true;

    // The clips: the gun's, the left hand's on a dual-wield, and an attachment's (a grenade launcher).
    self setweaponammoclip( weapon, weaponclipsize( weapon ) );
    dw_weap = weapondualwieldweaponname( weapon );

    if ( "none" != dw_weap )
        self setweaponammoclip( dw_weap, weaponclipsize( dw_weap ) );

    if ( "none" != alt_weap )
        self setweaponammoclip( alt_weap, weaponclipsize( alt_weap ) );

    return true;
}

// ------------------------------------------------------------------
//  Running off while you're down (solo, Quick Revive)
// ------------------------------------------------------------------

// In place of the game's default_find_exit_point(): where each zombie runs while you're down in solo.
// The game sends it to a random run-off spot that's nearer a point 600 away from you than you are,
// or, with none like that (the usual case in one room), to any random one: often the spot you're
// lying on, or one it can't get to, so it stands next to you. Here it goes to a spot well away from
// you that it can walk to, the one fewest other zombies are already heading for (so they spread out
// round the room), and if it stops moving before getting there, to the next one. Only with nowhere
// further to go does it stay close.
fr_find_exit_point()
{
    self endon( "death" );

    // (A room's own run-off first: the Warehouse's jumps off the M14 platform.)
    if ( isdefined( level.fr_exit_func ) && self [[ level.fr_exit_func ]]() )
        return;

    player = get_players()[0];
    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    tried = [];
    goal = self fr_runoff_pick( player, tried );

    self.fr_runoff_goal = goal;

    if ( isdefined( goal ) )
        self setgoalpos( goal );

    last = self.origin;
    ticks = 0;

    while ( true )
    {
        b_passed_override = 1;

        if ( isdefined( level.default_find_exit_position_override ) )
            b_passed_override = [[ level.default_find_exit_position_override ]]();

        if ( !flag( "wait_and_revive" ) && b_passed_override )
            break;

        wait 0.1;
        ticks++;

        // Its way there was a crawl that isn't allowed (gr_crawl_blocked): the next spot, now.
        if ( is_true( self.fr_runoff_redo ) && isdefined( goal ) )
        {
            self.fr_runoff_redo = undefined;
            tried[tried.size] = goal;
            next = self fr_runoff_pick( player, tried );

            if ( isdefined( next ) )
            {
                goal = next;
                self.fr_runoff_goal = goal;
            }

            self setgoalpos( goal );
            last = self.origin;
            continue;
        }

        // Every 1.5 seconds: stuck short of its spot (blocked, or shaking its head): the next one.
        if ( ticks % 15 != 0 || !isdefined( goal ) )
            continue;

        if ( distancesquared( self.origin, last ) < 32 * 32 && distancesquared( self.origin, goal ) > 96 * 96 )
        {
            tried[tried.size] = goal;
            next = self fr_runoff_pick( player, tried );

            if ( isdefined( next ) )
            {
                goal = next;
                self.fr_runoff_goal = goal;
                self setgoalpos( goal );
            }
        }

        last = self.origin;
    }

    self.fr_runoff_goal = undefined;
    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
}

// The run-off spot for this zombie. The spots well away from the downed player (at least half as far
// as the furthest it can reach, or over 250 out) that it can walk to, and of those the one the fewest other zombies
// are heading for (the furthest of those). None it can walk to: the furthest of them all. Spots in
// tried (ones it got stuck going to) are skipped.
fr_runoff_pick( player, tried )
{
    spots = fr_runoff_spots();
    dists = [];
    left = [];

    for ( i = 0; i < spots.size; i++ )
    {
        skip = 0;

        for ( t = 0; t < tried.size; t++ )
        {
            if ( distancesquared( spots[i], tried[t] ) < 16 * 16 )
                skip = 1;
        }

        // (The Diner's Both Sides: only spots on the zombie's own floor.)
        if ( skip || is_true( level.dn_hub ) && ( spots[i][2] > 100 ) != ( self.origin[2] > 100 ) )
            continue;

        left[left.size] = spots[i];
        dists[dists.size] = distance( spots[i], player.origin );
    }

    if ( left.size == 0 )
        return undefined;

    // Furthest first.
    for ( i = 0; i < left.size; i++ )
    {
        for ( k = i + 1; k < left.size; k++ )
        {
            if ( dists[k] > dists[i] )
            {
                t = dists[i];
                dists[i] = dists[k];
                dists[k] = t;
                t = left[i];
                left[i] = left[k];
                left[k] = t;
            }
        }
    }

    // How many other zombies are already heading for each spot.
    zombies = getaiarray( level.zombie_team );
    best = undefined;
    best_claims = 0;
    far = undefined;
    checked = 0;

    for ( i = 0; i < left.size && checked < 8; i++ )
    {
        if ( isdefined( far ) && dists[i] < far * 0.5 && dists[i] < 250 )
            break;

        checked++;

        if ( !findpath( self.origin, left[i] ) )
            continue;

        if ( !isdefined( far ) )
            far = dists[i];

        claims = 0;

        for ( z = 0; z < zombies.size; z++ )
        {
            if ( zombies[z] != self && isdefined( zombies[z].fr_runoff_goal ) && distancesquared( zombies[z].fr_runoff_goal, left[i] ) < 64 * 64 )
                claims++;
        }

        if ( !isdefined( best ) || claims < best_claims )
        {
            best = left[i];
            best_claims = claims;
        }
    }

    if ( !isdefined( best ) )
        return left[0];

    return best;
}

// Where zombies can run off to: the challenge's own run-off spots (or the game's), the player spawns,
// in front of the wall-buys, and just inside the room's windows (the ones zombies come in by, in the
// challenge's room). Worked out at most every 5 seconds.
fr_runoff_spots()
{
    if ( isdefined( level.fr_runoff_cache ) && gettime() - level.fr_runoff_cache_time < 5000 )
        return level.fr_runoff_cache;

    spots = [];

    // (The Garage with its metal door shut: only its own spots inside, level.pc_flee_spots. Spawns'
    // ways in by that door led zombies out under it.)
    // (Green House with its windows: only its own spots inside, as the Diner's below. Zombies inside
    // ran at the boarded front door for spots out on the lawn, beta 1.1.)
    if ( isdefined( level.zombie_spawn_locations ) && !is_true( level.gr_garage_door_shut ) && !is_true( level.dw_win ) )
    {
        for ( i = 0; i < level.zombie_spawn_locations.size; i++ )
        {
            if ( pc_spot_rises( level.zombie_spawn_locations[i] ) )
                continue;

            p = pc_spot_entry( level.zombie_spawn_locations[i] );

            if ( fr_drop_in_area( p ) )
                spots[spots.size] = p;
        }
    }

    if ( isdefined( level.pc_flee_spots ) )
    {
        for ( i = 0; i < level.pc_flee_spots.size; i++ )
            spots[spots.size] = level.pc_flee_spots[i].origin;
    }
    else if ( isdefined( level.enemy_dog_locations ) && !is_true( level.dw_win ) )
    {
        for ( i = 0; i < level.enemy_dog_locations.size; i++ )
            spots[spots.size] = level.enemy_dog_locations[i].origin;
    }

    if ( isdefined( level.pc_spawn_origins ) )
    {
        keys = getarraykeys( level.pc_spawn_origins );

        for ( i = 0; i < keys.size; i++ )
            spots[spots.size] = level.pc_spawn_origins[keys[i]];
    }

    if ( isdefined( level.fr_wall_origin ) && isdefined( level.fr_wall_yaw ) )
        spots[spots.size] = gr_buy_point( level.fr_wall_origin, level.fr_wall_yaw );

    if ( isdefined( level.cs_olympia_origin ) && isdefined( level.cs_olympia_yaw ) )
        spots[spots.size] = gr_buy_point( level.cs_olympia_origin, level.cs_olympia_yaw );

    if ( isdefined( level.cs_nade_origin ) && isdefined( level.cs_nade_yaw ) )
        spots[spots.size] = gr_buy_point( level.cs_nade_origin, level.cs_nade_yaw );

    if ( isdefined( level.pc_nade_origin ) && isdefined( level.pc_nade_yaw ) )
        spots[spots.size] = gr_buy_point( level.pc_nade_origin, level.pc_nade_yaw );

    // (The Diner with its four barriers: only spots inside. The map's dog spots are outside, so they
    // vaulted out through the boarded doors to get there, 2026-11-17.)
    if ( is_true( level.dn_four ) || is_true( level.dw_win ) )
    {
        inside = [];

        for ( i = 0; i < spots.size; i++ )
        {
            if ( fr_drop_in_area( spots[i] ) )
                inside[inside.size] = spots[i];
        }

        if ( inside.size > 0 )
            spots = inside;
    }

    level.fr_runoff_cache = spots;
    level.fr_runoff_cache_time = gettime();
    return spots;
}

// Power-ups only from zombies killed in the challenge's room: the game areas (zones) the player spawns
// are in (worked out once), or the challenge's own check (level.fr_drop_area_func: Mob of the Dead's
// playable area); on Top Barn only up on the second floor. A kill anywhere else (a zombie at a window,
// or out by the Garage on the Diner) drops nothing, and a drop it would have given is still owed to
// the next kill in the room. With no spawns set (zones off on the Cell Block): the game's own.
fr_drop_area_setup()
{
    flag_wait( "zones_initialized" );
    flag_wait( "fr_challenge_ready" );

    if ( isdefined( level.fr_drop_area_func ) || !isdefined( level.pc_spawn_origins ) )
        return;

    zones = [];
    probe = spawn( "script_origin", ( 0, 0, 0 ) );
    zkeys = getarraykeys( level.zones );
    skeys = getarraykeys( level.pc_spawn_origins );

    for ( p = 0; p < skeys.size; p++ )
    {
        probe.origin = level.pc_spawn_origins[skeys[p]] + ( 0, 0, 16 );

        for ( z = 0; z < zkeys.size; z++ )
        {
            if ( !isinarray( zones, zkeys[z] ) && probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( zkeys[z], 1 ) )
                zones[zones.size] = zkeys[z];
        }
    }

    probe delete();

    if ( zones.size > 0 )
        level.fr_drop_zones = zones;
}

fr_drop_in_area( pos )
{
    if ( isdefined( level.fr_drop_area_func ) )
        return [[ level.fr_drop_area_func ]]( pos );

    // (Garage, Alley: none from past the lobby doorway's window, in the service bay: zombies shot there at
    // the window dropped them where nobody could get them, the user, beta 1.1.)
    if ( isdefined( level.gr_lobby_bar ) && vectordot( ( pos[0], pos[1], 0 ) - ( level.gr_lobby_bar.inside[0], level.gr_lobby_bar.inside[1], 0 ), level.gr_lobby_bar.out ) > 0 )
        return 0;

    if ( !isdefined( level.fr_drop_zones ) )
        return 1;

    if ( isdefined( level.tb_loft_floor_z ) && pos[2] < level.tb_loft_floor_z - 40 )
        return 0;

    if ( !isdefined( level.fr_drop_probe ) )
        level.fr_drop_probe = spawn( "script_origin", pos );

    level.fr_drop_probe.origin = pos + ( 0, 0, 16 );

    for ( i = 0; i < level.fr_drop_zones.size; i++ )
    {
        if ( level.fr_drop_probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( level.fr_drop_zones[i], 1 ) )
            return 1;
    }

    return 0;
}

// Copy of maps\mp\zombies\_zm_powerups::powerup_drop(). The changes: nothing happens for a kill
// outside the challenge's room (fr_drop_in_area), so a drop owed by points isn't used up there; and a
// drop owed by points is taken by the first kill that claims it, straight away (the game only clears
// it once the power-up has spawned, so several kills at once - a grenade, the Olympia - each dropped
// one). It's handed back if that drop doesn't work out.
fr_powerup_drop( drop_point )
{
    if ( level.powerup_drop_count >= level.zombie_vars["zombie_powerup_drop_max_per_round"] )
        return;

    if ( !isdefined( level.zombie_include_powerups ) || level.zombie_include_powerups.size == 0 )
        return;

    if ( !fr_drop_in_area( drop_point ) )
        return;

    rand_drop = randomint( 100 );
    from_points = 0;

    if ( rand_drop > 2 )
    {
        if ( !level.zombie_vars["zombie_drop_item"] )
            return;

        from_points = 1;
        level.zombie_vars["zombie_drop_item"] = 0;
    }

    playable_area = getentarray( "player_volume", "script_noteworthy" );
    level.powerup_drop_count++;
    powerup = maps\mp\zombies\_zm_net::network_safe_spawn( "powerup", 1, "script_model", drop_point + ( 0, 0, 40 ) );
    valid_drop = 0;

    for ( i = 0; i < playable_area.size; i++ )
    {
        if ( powerup istouching( playable_area[i] ) )
            valid_drop = 1;
    }

    if ( valid_drop && level.rare_powerups_active )
    {
        pos = ( drop_point[0], drop_point[1], drop_point[2] + 42 );

        if ( maps\mp\zombies\_zm_powerups::check_for_rare_drop_override( pos ) )
        {
            level.zombie_vars["zombie_drop_item"] = 0;
            valid_drop = 0;
            from_points = 0;  // a rare drop came instead: it's used
        }
    }

    if ( !valid_drop )
    {
        level.powerup_drop_count--;
        powerup delete();

        if ( from_points )
            level.zombie_vars["zombie_drop_item"] = 1;

        return;
    }

    powerup maps\mp\zombies\_zm_powerups::powerup_setup();
    powerup thread maps\mp\zombies\_zm_powerups::powerup_timeout();
    powerup thread maps\mp\zombies\_zm_powerups::powerup_wobble();
    powerup thread maps\mp\zombies\_zm_powerups::powerup_grab();
    powerup thread maps\mp\zombies\_zm_powerups::powerup_move();
    powerup thread maps\mp\zombies\_zm_powerups::powerup_emp();
    level.zombie_vars["zombie_drop_item"] = 0;
    level notify( "powerup_dropped", powerup );
}

// Copy of maps\mp\zombies\_zm_powerups::nuke_flash(), without the screen going white: just the
// nuke's sound. (The game fades in a full-screen white at 80% for half a second, then fades it out.)
fr_nuke_flash( team )
{
    if ( isdefined( team ) )
        get_players()[0] playsoundtoteam( "evt_nuke_flash", team );
    else
        get_players()[0] playsound( "evt_nuke_flash" );
}

// Power-up drops on a start round past 1, as if the game had been played from round 1. The game
// drops one each time everyone's points earned pass a target, and every drop makes the next step
// 14% bigger (2000 to start). Here the points the rounds before would have earned are added up from
// the game's own zombie count for each round (and the player count) at level.fr_points_per_zombie
// each, plus the teammates' kill bonus in co-op, and run through the same steps: the step reached
// becomes this game's, and the first drop comes after the points still to go to the next target.
// (Round 10 solo: a step of about 4400 points, on top of the game's 3% chance per kill.)
fr_drop_head_start( r )
{
    level.fr_drop_first_step = undefined;

    if ( r <= 1 || !isdefined( level.zombie_vars ) )
        return;

    n = get_players().size;

    if ( n < 1 )
        n = 1;

    per_zombie = level.fr_points_per_zombie;
    team = level.zombie_vars["zombie_score_kill_" + n + "p_team"];

    if ( n > 1 && isdefined( team ) )
        per_zombie = per_zombie + ( n - 1 ) * team;

    earned = 0;

    for ( k = 1; k < r; k++ )
        earned = earned + fr_round_zombie_count( k, n ) * per_zombie;

    step = level.zombie_vars["zombie_powerup_drop_increment"];
    total = 500 * n + earned;
    target = 500 * n + step;

    while ( total > target )
    {
        step = step * 1.14;
        target = target + step;
    }

    level.zombie_vars["zombie_powerup_drop_increment"] = step;
    level.fr_drop_first_step = target - total;
}

// The game's zombie count for round k with n players (round_spawning and default_max_zombie_func).
fr_round_zombie_count( k, n )
{
    max = level.zombie_vars["zombie_max_ai"];
    multiplier = k / 5;

    if ( multiplier < 1 )
        multiplier = 1;

    if ( k >= 10 )
        multiplier = multiplier * k * 0.15;

    if ( n == 1 )
        max = max + int( 0.5 * level.zombie_vars["zombie_ai_per_player"] * multiplier );
    else
        max = max + int( ( n - 1 ) * level.zombie_vars["zombie_ai_per_player"] * multiplier );

    if ( k < 2 )
        return int( max * 0.25 );

    if ( k < 3 )
        return int( max * 0.3 );

    if ( k < 4 )
        return int( max * 0.5 );

    if ( k < 5 )
        return int( max * 0.7 );

    if ( k < 6 )
        return int( max * 0.9 );

    return max;
}

// Copy of maps\mp\zombies\_zm_powerups::watch_for_drop(). The only change: on a start round past 1
// the first target is the points still to go from fr_drop_head_start, not a fresh game's.
fr_watch_for_drop()
{
    flag_wait( "start_zombie_round_logic" );
    flag_wait( "begin_spawning" );
    players = get_players();
    score_to_drop = players.size * level.zombie_vars["zombie_score_start_" + players.size + "p"] + level.zombie_vars["zombie_powerup_drop_increment"];

    if ( isdefined( level.fr_drop_first_step ) )
    {
        start_total = 0;

        for ( i = 0; i < players.size; i++ )
        {
            if ( isdefined( players[i].score_total ) )
                start_total = start_total + players[i].score_total;
        }

        score_to_drop = start_total + level.fr_drop_first_step;
    }

    while ( true )
    {
        flag_wait( "zombie_drop_powerups" );
        players = get_players();
        curr_total_score = 0;

        for ( i = 0; i < players.size; i++ )
        {
            if ( isdefined( players[i].score_total ) )
                curr_total_score = curr_total_score + players[i].score_total;
        }

        if ( curr_total_score > score_to_drop )
        {
            level.zombie_vars["zombie_powerup_drop_increment"] = level.zombie_vars["zombie_powerup_drop_increment"] * 1.14;
            score_to_drop = curr_total_score + level.zombie_vars["zombie_powerup_drop_increment"];
            level.zombie_vars["zombie_drop_item"] = 1;
        }

        wait 0.5;
    }
}

// Carpenter out of the power-up cycle (no barriers or doors matter in a one-room challenge). The
// rest of the cycle keeps the game's own shuffled order and reshuffles as usual.
fr_remove_carpenter()
{
    if ( !isdefined( level.zombie_powerup_array ) )
        return;

    kept = [];

    for ( i = 0; i < level.zombie_powerup_array.size; i++ )
    {
        if ( level.zombie_powerup_array[i] != "carpenter" )
            kept[kept.size] = level.zombie_powerup_array[i];
    }

    level.zombie_powerup_array = kept;

    if ( !isdefined( level.zombie_powerup_index ) || level.zombie_powerup_index >= kept.size )
        level.zombie_powerup_index = 0;
}

// No door or debris can be bought or opened (power doors included).
// Setup mode: zombie spawning is switched off (the game's own pause), and any that still show up
// are removed.
fr_setup_no_zombies()
{
    level endon( "end_game" );

    while ( !isdefined( level.flag ) || !isdefined( level.flag["spawn_zombies"] ) )
        wait 0.05;

    for ( ;; )
    {
        if ( flag( "spawn_zombies" ) )
            flag_clear( "spawn_zombies" );

        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            if ( isdefined( zombies[i] ) && isalive( zombies[i] ) )
                zombies[i] delete();
        }

        wait 0.25;
    }
}

fr_lock_doors()
{
    flag_wait( "start_zombie_round_logic" );
    names = array( "zombie_door", "zombie_airlock_buy", "zombie_debris" );

    foreach ( name in names )
    {
        triggers = getentarray( name, "targetname" );

        for ( i = 0; i < triggers.size; i++ )
        {
            triggers[i] notify( "kill_door_think" );
            triggers[i] trigger_off();
        }
    }
}

// From speed_change_round on, a few zombies each round are slowed to a walk. Clearing it means
// every zombie keeps the round's normal speed.
fr_apply_walkers()
{
    if ( !isdefined( level.fr_walker_round ) )
        return;

    level.speed_change_round = undefined;

    if ( level.fr_walkers_on )
        level.speed_change_round = level.fr_walker_round;
}

// Set again and again for the first 5 seconds, then as each round starts: TranZit's own script sets
// speed_change_round = 15 just after the round logic starts (at the same moment as fr_start_round),
// which put walkers back in rooms that have them off (measured in the Diner, v1.17).
fr_keep_walkers()
{
    level endon( "end_game" );

    for ( i = 0; ; i++ )
    {
        fr_apply_walkers();

        if ( i < 100 )
            wait 0.05;
        else
            level waittill( "start_of_round" );
    }
}

// Power-ups on: the game's own drops (score thresholds, 3% per kill, 4 per round cap) and its own
// power-up cycle (minus Carpenter). Off: the same switches the game uses in no-magic mode.
fr_apply_powerups()
{
    if ( !isdefined( level.zombie_vars ) )
        return;

    // Power-ups are their own setting, separate from magic. The game's no-magic mode skips its
    // point-milestone drop tracker, so with magic off the same stock tracker is started here.
    if ( level.fr_powerups_on )
    {
        if ( is_true( level.fr_magic_hooked ) && !is_true( level.fr_drop_watch_started ) )
        {
            level.fr_drop_watch_started = 1;
            level thread maps\mp\zombies\_zm_powerups::watch_for_drop();
        }

        level.zombie_vars["zombie_powerup_drop_max_per_round"] = 4;
        flag_set( "zombie_drop_powerups" );
    }
    else
    {
        level.zombie_vars["zombie_powerup_drop_max_per_round"] = 0;
        flag_clear( "zombie_drop_powerups" );
    }
}

// Zombie speed: runs after every zombie finishes spawning (after the game has picked its speed).
fr_hook_zombie_speed()
{
    if ( is_true( level.fr_speed_hooked ) )
        return;

    level.fr_speed_hooked = 1;
    level.fr_prev_zombie_init_done = level.zombie_init_done;
    level.zombie_init_done = ::fr_zombie_init_done;
    level.fr_prev_zombie_speed_up = level.zombie_speed_up;
    level.zombie_speed_up = ::fr_zombie_speed_up;
}

// The game "speeds up" a round's last zombie to its sprint (level.zombie_speed_up: TranZit's own, or the
// game's when a map has none). With Sprint or Super Sprint picked that's a slow-down (and Sprint's slowed
// rate stayed on it), so the last zombie keeps the speed picked. Other speeds speed up as normal.
fr_zombie_speed_up()
{
    if ( level.fr_speed > 0 && fr_is_normal_zombie( self ) && fr_is_super_move( level.fr_speed_moves[level.fr_speed] ) )
        return;

    if ( isdefined( level.fr_prev_zombie_speed_up ) )
    {
        self [[ level.fr_prev_zombie_speed_up ]]();
        return;
    }

    if ( self.zombie_move_speed != "sprint" )
    {
        self fr_set_run_cycle( "sprint" );
        self.zombie_move_speed_original = self.zombie_move_speed;
    }
}

fr_zombie_init_done()
{
    if ( isdefined( level.fr_prev_zombie_init_done ) )
        self [[ level.fr_prev_zombie_init_done ]]();

    if ( level.fr_speed > 0 && fr_is_normal_zombie( self ) )
        self fr_set_zombie_speed();

    // Shorter zombies (42 tall instead of the game's 48 or 72): a running jump goes over their
    // shoulder. Crawlers still drop to the game's 24 when they lose their legs.
    if ( fr_is_normal_zombie( self ) && is_true( self.has_legs ) )
        self setphysparams( 15, 0, 42 );
}

fr_set_zombie_speed()
{
    move = level.fr_speed_moves[level.fr_speed];

    // Sprinters and super sprinters sprint normally until they're in through their window (the climb
    // in is the sprint's), then switch to it.
    if ( fr_is_super_move( move ) && !is_true( self.completed_emerging_into_playable_area ) )
    {
        self fr_set_run_cycle( "sprint" );
        self thread fr_chase_once_inside();
        return;
    }

    self fr_set_run_cycle( move );
}

fr_chase_once_inside()
{
    self endon( "death" );
    self notify( "fr_chase_once_inside" );
    self endon( "fr_chase_once_inside" );
    self waittill( "completed_emerging_into_playable_area" );

    move = level.fr_speed_moves[level.fr_speed];

    if ( fr_is_super_move( move ) )
        self fr_set_run_cycle( move );
}

// Sprint ("nuked_sprint": the game's super sprint) and Super Sprint ("chase_bus": the bus chasers' run).
// Neither has a climb in through a window.
fr_is_super_move( move )
{
    return move == "chase_bus" || move == "nuked_sprint";
}

// A map with the fast super sprint (TranZit's).
fr_has_fast_sprint()
{
    return isdefined( level.fr_mapkey ) && isinarray( level.fr_fast_sprint_maps, level.fr_mapkey );
}

// The game's run cycle for a speed setting. Sprint on a map with the fast super sprint plays it slowed
// to level.fr_sprint_rate; every other speed plays at the map's own rate.
fr_set_run_cycle( move )
{
    rate = 1;

    if ( move == "nuked_sprint" )
    {
        move = "super_sprint";

        if ( fr_has_fast_sprint() )
            rate = level.fr_sprint_rate;
    }

    // The bus chasers' run has no crawl: one with no legs crawls at the sprint's (and one that loses
    // them later switches to it then: fr_crawl_after_chase).
    if ( move == "chase_bus" )
    {
        self.crawl_anim_override = ::fr_crawl_after_chase;

        if ( !is_true( self.has_legs ) )
            move = "sprint";
    }

    if ( move == "" )
        self set_zombie_run_cycle();
    else
        self set_zombie_run_cycle( move );

    if ( rate != 1 || is_true( self.fr_anim_slowed ) )
    {
        self setentityanimrate( rate );
        self.fr_anim_slowed = rate != 1;
    }
}

// (A bus chaser losing its legs: the game calls this then. Crawls at the sprint's, while it's still
// running the bus chasers' run.)
fr_crawl_after_chase()
{
    if ( self.zombie_move_speed == "chase_bus" )
        self fr_set_run_cycle( "sprint" );
}

fr_is_normal_zombie( ai )
{
    return isdefined( ai.animname ) && ai.animname == "zombie";
}

// ------------------------------------------------------------------
//  No boss rounds, no permaperks
// ------------------------------------------------------------------

// Die Rise's boss round is the Jumping Jack round, Farm's is the dog round, Mob of the Dead's is Brutus.
// Each tracker starts one when its next round comes up at "between_round_over"; rounds cap at 255, so
// pushing the target to 256 before every check means it never comes.
fr_no_boss_rounds()
{
    level endon( "end_game" );

    if ( !level.fr_no_boss_rounds )
        return;

    level.next_leaper_round = 256;
    level.next_dog_round = 256;
    flag_wait( "start_zombie_round_logic" );

    for ( ;; )
    {
        level.next_leaper_round = 256;
        level.next_dog_round = 256;
        level.next_brutus_round = 256;
        level waittill( "end_of_round" );
    }
}

// In place of the game's pers_revive_active() (perma Quick Revive: revives take half as long): on for
// a player given it here (Super Sprint zombies), otherwise the game's own.
fr_pers_revive_active()
{
    if ( is_true( self.fr_perma_revive ) )
        return true;

    if ( maps\mp\zombies\_zm_pers_upgrades::is_pers_system_active() && isdefined( self.pers_upgrades_awarded ) && is_true( self.pers_upgrades_awarded["revive"] ) )
        return true;

    return false;
}

// The game's permaperk monitor only ever works through level.pers_upgrades_keys. Emptying it
// means no permaperk is applied and none can be earned mid-run. Saved stats are not touched,
// so normal games afterwards are unaffected.
fr_disable_permaperks()
{
    if ( !level.fr_no_permaperks )
        return;

    while ( !isdefined( level.pers_upgrades_keys ) )
        wait 0.05;

    level.pers_upgrades_keys = [];

    // (Beta 1.1: the "nube" one isn't in that list at a wall-buy. A low rank, as the mod's lobby shows
    // everyone, made the Olympia a Ray Gun on Die Rise's Shaft. The wall-buy checks this switch.)
    level.pers_upgrade_nube = 0;
}

// Clears anything already flagged on the player (every permaperk effect checks these). This also
// covers permaperks another script (e.g. B2FR) hands out at the start of the game.
fr_strip_permaperks()
{
    if ( !isdefined( self.pers_upgrades_awarded ) )
        return;

    keys = getarraykeys( self.pers_upgrades_awarded );

    for ( i = 0; i < keys.size; i++ )
    {
        if ( is_true( self.pers_upgrades_awarded[keys[i]] ) )
            self.pers_upgrades_awarded[keys[i]] = 0;
    }
}

// ------------------------------------------------------------------
//  Players
// ------------------------------------------------------------------

fr_on_player_connect()
{
    for ( ;; )
    {
        level waittill( "connected", player );

        // (A new player past a record game's start round: fr_late_join. Marked while it's asked, so the
        // checks it makes, which note who's in the game, don't count them.)
        player.fr_late = 1;

        if ( player fr_late_join() )
        {
            player fr_late_kick();
            continue;
        }

        player.fr_late = undefined;
        player thread fr_player_think();
        player thread fr_room_cover();
    }
}

fr_player_think()
{
    self endon( "disconnect" );
    first_spawn = 1;

    for ( ;; )
    {
        self waittill( "spawned_player" );
        self.fr_jug_icon_dim = undefined;  // 200 health's Juggernog icon is put up again (fr_health_watch)

        if ( isdefined( level.fr_ch ) && isdefined( level.fr_spawn_func ) )
            self thread [[ level.fr_spawn_func ]]();

        if ( !first_spawn )
            continue;

        first_spawn = 0;
        self thread fr_menu_watch();
        self thread fr_gfx_apply_saved();

        if ( !isdefined( level.fr_ch ) )
        {
            self setclientdvar( "bfr_sb_room", "" );
            self thread fr_other_map_hint();
            continue;
        }

        self thread fr_first_spawn();
        self fr_move_speed_dvars();
        // (The room's world records under the scoreboard: bfrfilmseek.lua S.AddRecords.)
        self setclientdvar( "bfr_sb_room", level.fr_ch.id + "|" + fr_zone_name() );
        self thread fr_health_watch();

        // Die Rise: zombies drop a player falling off the map for whoever's next (fr_fall_watch).
        if ( level.fr_mapkey == "dierise" )
            self thread fr_fall_watch();

        self thread fr_hud();
        self thread fr_use_assist();  // a quick press of use buys from a wall-buy on a controller

        if ( isdefined( level.fr_first_spawn_func ) )
            self thread [[ level.fr_first_spawn_func ]]();

        if ( level.fr_setup_mode && self == get_players()[0] )
            self thread [[ level.fr_setup_func ]]();
    }
}

// Die Rise, co-op: a player falling off the map (level.fr_fall_drop below where they last stood, and
// dropping fast) is left alone by zombies from the moment they go (ignoreme), and the zombies after
// them go straight for whoever's next instead of running to where they fell first. Back to normal once
// they're standing again.
fr_fall_watch()
{
    self endon( "disconnect" );
    level endon( "end_game" );
    ground_z = self.origin[2];

    for ( ;; )
    {
        wait 0.05;

        if ( self isonground() || self.sessionstate != "playing" )
        {
            ground_z = self.origin[2];

            if ( is_true( self.fr_fall_ignored ) )
            {
                self.ignoreme = self fr_photo_safe();  // (photo mode keeps zombies off)
                self.fr_fall_ignored = 0;
            }

            continue;
        }

        if ( is_true( self.fr_fall_ignored ) || get_players().size < 2 )
            continue;

        v = self getvelocity();

        if ( self.origin[2] < ground_z - level.fr_fall_drop && v[2] < -300 )
        {
            self.fr_fall_ignored = 1;
            self.ignoreme = 1;
            fr_zombies_retarget( self );
        }
    }
}

// The zombies after this player pick who to chase again now (the game's chase loop otherwise only
// picks again every 1 to 3 seconds, and they head for where the player was until then). They pick
// whoever's closest that they can chase, so the player should already be down or left alone.
fr_zombies_retarget( player )
{
    zombies = getaiarray( level.zombie_team );

    for ( i = 0; i < zombies.size; i++ )
    {
        z = zombies[i];

        if ( isdefined( z ) && isalive( z ) && isdefined( z.favoriteenemy ) && z.favoriteenemy == player )
        {
            z.zombie_path_timer = 0;

            // Turned toward whoever's next this frame (the chase loop then picks them itself a moment
            // later): otherwise they keep running to where the player went over the edge until it does.
            if ( is_true( z.completed_emerging_into_playable_area ) && isdefined( z.ai_state ) && z.ai_state == "find_flesh" && !is_true( z.is_traversing ) )
            {
                next = fr_next_target( z, player );

                if ( isdefined( next ) )
                {
                    z.favoriteenemy = next;
                    z setgoalpos( next.origin );
                }
            }
        }
    }
}

// The closest player a zombie can chase, other than this one.
fr_next_target( z, not_player )
{
    players = get_players();
    best = undefined;
    best_d = 0;

    for ( i = 0; i < players.size; i++ )
    {
        p = players[i];

        if ( p == not_player || !is_player_valid( p, 1 ) )
            continue;

        d = distancesquared( p.origin, z.origin );

        if ( !isdefined( best ) || d < best_d )
        {
            best = p;
            best_d = d;
        }
    }

    return best;
}

fr_other_map_hint()
{
    self endon( "disconnect" );
    flag_wait( "initial_blackscreen_passed" );
    wait 2;

    if ( self fr_is_host() )
        self iprintln( "First Rooms: press ^3[{+smoke}]^7 (or type ^3.m^7) to pick a challenge" );
}

fr_is_host()
{
    if ( self ishost() )
        return 1;

    players = get_players();
    return players.size > 0 && self == players[0];
}

fr_b2fr_off()
{
}

// Keeps the Back Speed setting's speeds for the whole game (set again whenever something else, like
// a B2FR copy under another name, changes them).
fr_back_speed()
{
    for ( ;; )
    {
        back = "0.7";
        side = "0.8";

        if ( fr_menu_bool_value( "backspeed" ) )
        {
            back = "1";
            side = "1";
        }

        if ( getdvar( "player_backSpeedScale" ) != back || getdvar( "player_strafeSpeedScale" ) != side )
        {
            setdvar( "player_backSpeedScale", back );
            setdvar( "player_strafeSpeedScale", side );
            array_thread( get_players(), ::fr_move_speed_dvars );
        }

        wait 0.5;
    }
}

// Each player's own game moves them too (it predicts their movement), so it gets the same speeds.
fr_move_speed_dvars()
{
    self setclientdvar( "player_backSpeedScale", getdvar( "player_backSpeedScale" ) );
    self setclientdvar( "player_strafeSpeedScale", getdvar( "player_strafeSpeedScale" ) );

    // B2FR's on-screen extras, which stay saved in the game's config after it's gone: the script
    // checksum list in the middle and the session ID line along the top.
    self setclientdvar( "cg_flashScriptHashes", "0" );
    self setclientdvar( "cg_drawChecksums", "0" );
    self setclientdvar( "cg_drawIdentifier", "0" );
}

fr_first_spawn()
{
    self endon( "disconnect" );
    self fr_starting_points();

    // The room's points are added up under the black screen (fr_room_points_setup): set as soon as they
    // are, so the score is already right when the room shows (no "+250" a moment after).
    while ( !flag( "fr_room_points_ready" ) && !flag( "initial_blackscreen_passed" ) )
        wait 0.05;

    self fr_starting_points();
    flag_wait( "initial_blackscreen_passed" );
    self fr_starting_points();  // again, in case the game set its own 500 after spawning

    // A room whose points are its buys added up as they stand (fr_room_points_setup): once they're up.
    if ( !flag( "fr_room_points_ready" ) )
    {
        flag_wait( "fr_room_points_ready" );
        self fr_starting_points();
    }

    wait 0.5;

    // Given with magic off too. The game skips setting up its perk tables then, so an empty one
    // is made for the perk code to look in.
    if ( level.fr_solo_revive && get_players().size == 1 && !self hasperk( "specialty_quickrevive" ) )
    {
        if ( !isdefined( level._custom_perks ) )
            level._custom_perks = [];

        // Tells the perk code this one is free, so it doesn't count toward the 3 solo buys.
        level.solo_game_free_player_quickrevive = 1;
        self maps\mp\zombies\_zm_perks::give_perk( "specialty_quickrevive", 0 );
    }
}

// Starting points: one of each kind of buy in the room (level.fr_room_points: fr_room_points_setup);
// 2000 more with Double Tap (from power or magic, when there is one), and 950 more with the Mystery Box
// in the room. Only as the game loaded (power and magic apply on restart).
// During the black screen (nobody can buy yet) the score is just set, if it's the game's standard 500.
// Once it lifts, whatever's still owed is added on top of what the player has, so buying something
// before the room's points are worked out (or before the game's 500 is topped up) doesn't lose them.
fr_starting_points()
{
    ch = level.fr_ch;
    points = level.fr_room_points;

    if ( isdefined( points ) )
    {
        // Double Tap: only where there is one (a Nuketown room's spot can be still to set).
        double_tap = ( is_true( ch.dt_with_power ) && is_true( level.fr_loaded_power ) ) || ( is_true( ch.dt_with_magic ) && is_true( level.fr_loaded_magic ) );

        if ( double_tap && ( level.fr_mapkey != "nuked" || is_true( level.nk_dt_live ) ) )
            points = points + 2000;

        // The box: only in a room it's in.
        if ( ( ( is_true( ch.box_with_power ) && is_true( level.fr_loaded_power ) ) || ( is_true( ch.box_with_magic ) && is_true( level.fr_loaded_magic ) ) ) && !is_true( level.nk_box_off ) )
            points = points + 950;
    }

    if ( !flag( "initial_blackscreen_passed" ) )
    {
        if ( isdefined( points ) && self.score == 500 )
            self.score = points;

        return;
    }

    // What the player's start has come to so far: the game's 500, or the room's points if they were
    // set during the black screen (and the game didn't put its 500 back after).
    if ( !isdefined( self.fr_start_credited ) )
    {
        self.fr_start_credited = 500;

        if ( isdefined( points ) && self.score == points )
            self.fr_start_credited = points;
    }

    // (Not added up yet: fr_first_spawn calls again once it is.)
    if ( !isdefined( points ) || points <= self.fr_start_credited )
        return;

    self.score = self.score + points - self.fr_start_credited;
    self.fr_start_credited = points;
}

// The room's start points, worked out once its buys are all up: one of each kind of buy in it, however
// many of that kind there are (fr_buys_points). The buys: every wall-buy this mod put up (they're all
// in the room; level.fr_buys_skip: slots out of reach in this zone), and the map's own buys left in the
// room (level.fr_room_map_buys).
fr_room_points_setup()
{
    fr_wait_setup();
    flag_wait( "fr_challenge_ready" );
    wait 1.5;  // (the swapped and moved wall-buys go up just after the challenge is ready)

    names = [];

    if ( isdefined( level.fr_wallbuys ) )
    {
        keys = getarraykeys( level.fr_wallbuys );

        for ( i = 0; i < keys.size; i++ )
        {
            w = level.fr_wallbuys[keys[i]];

            if ( isinarray( level.fr_buys_skip, keys[i] ) || !isdefined( w ) || !isdefined( w.stub ) || !isdefined( w.stub.zombie_weapon_upgrade ) )
                continue;

            names[names.size] = w.stub.zombie_weapon_upgrade;
        }
    }

    for ( i = 0; i < level.fr_room_map_buys.size; i++ )
        names[names.size] = level.fr_room_map_buys[i];

    total = fr_buys_points( names );

    if ( total <= 0 )
        total = 500;

    level.fr_room_points = total;
    flag_set( "fr_room_points_ready" );
}

// One of each kind of buy, added up: one gun (the dearest of the room's guns, so any of them can be
// bought: the Remington and the M14 count as 1500), grenades once (frags or Semtex) and claymores once.
fr_buys_points( names )
{
    dearest = [];  // each kind's price

    for ( i = 0; i < names.size; i++ )
    {
        kind = fr_buy_kind( names[i] );
        cost = fr_buy_cost( names[i] );

        if ( !isdefined( dearest[kind] ) || cost > dearest[kind] )
            dearest[kind] = cost;
    }

    total = 0;
    kinds = getarraykeys( dearest );

    for ( i = 0; i < kinds.size; i++ )
        total = total + dearest[kinds[i]];

    return total;
}

// What kind of buy it is: grenades, claymores, the Candy Shop's candy, or a gun.
fr_buy_kind( name )
{
    switch ( name )
    {
        case "frag_grenade_zm":
        case "sticky_grenade_zm":
            return "grenades";
        case "claymore_zm":
            return "claymores";
        case "candy":
            return "candy";
    }

    return "gun";
}

// What a buy costs: a wall-buy's weapon at the game's price; claymores 1000; the Candy Shop's candy.
fr_buy_cost( name )
{
    if ( name == "claymore_zm" )
        return 1000;

    if ( name == "candy" )
    {
        if ( isdefined( level.cs_candy_cost ) )
            return level.cs_candy_cost;

        return 1000;
    }

    if ( isdefined( level.zombie_weapons ) && isdefined( level.zombie_weapons[name] ) )
        return maps\mp\zombies\_zm_weapons::get_weapon_cost( name );

    return 0;
}

// Super Sprint zombies: players get unlimited sprint to keep up, and perma Quick Revive (faster
// revives: fr_pers_revive_active). Follows the zombie speed setting live, and is put back after being
// downed or respawning.
fr_sprint_check()
{
    on = level.fr_speed_moves[level.fr_speed] == "chase_bus";
    self.fr_perma_revive = on || is_true( level.fr_perma_revive_all );  // (a room can give it to everyone)

    if ( on )
    {
        if ( getdvar( "player_sprintUnlimited" ) != "1" )
            setdvar( "player_sprintUnlimited", "1" );

        if ( !self hasperk( "specialty_unlimitedsprint" ) )
            self setperk( "specialty_unlimitedsprint" );

        self.fr_sprint_given = 1;
        return;
    }

    if ( is_true( self.fr_sprint_given ) )
    {
        setdvar( "player_sprintUnlimited", "0" );
        self unsetperk( "specialty_unlimitedsprint" );
        self.fr_sprint_given = 0;
    }
}

fr_health_watch()
{
    self endon( "disconnect" );
    level endon( "end_game" );
    flag_wait( "initial_blackscreen_passed" );

    for ( ;; )
    {
        wait 0.25;

        if ( level.fr_no_permaperks )
            self fr_strip_permaperks();

        if ( self.sessionstate != "playing" )
            continue;

        self fr_sprint_check();

        if ( self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
            continue;

        // Player health setting: 250 is Juggernog (the perk and its icon, magic on or off), 340 is
        // Juggernog plus perma Jug's +90 (the most the game allows; zombies hit for 60, so 6 hits); anything lower is just that much
        // health, without the perk. 150, 200 (perma Jug's) and 340 show the Juggernog icon with your
        // health written across it (340's is the perk's own icon; 150 and 200 put it up without the perk).
        if ( level.fr_health >= 250 )
        {
            if ( !self hasperk( "specialty_armorvest" ) )
                self fr_give_jugg();

            if ( level.fr_health == 340 )
                self fr_jug_label_show();
            else if ( isdefined( self.fr_jug_label ) )
                self fr_jug_label_hide();
        }
        else if ( self hasperk( "specialty_armorvest" ) )
            self notify( "specialty_armorvest_stop" );  // the game's own way of taking the perk
        else
            self fr_jug_icon_off( level.fr_health == 150 || level.fr_health == 200 );  // (once the perk's gone: taking it clears the icon)

        if ( self.maxhealth != level.fr_health && ( level.fr_health < 250 || self hasperk( "specialty_armorvest" ) ) )
            self setmaxhealth( level.fr_health );
    }
}

fr_give_jugg()
{
    // With magic off the game skips setting up its perk tables; make what the perk code looks in.
    if ( !isdefined( level._custom_perks ) )
        level._custom_perks = [];

    if ( !isdefined( level.zombie_vars["zombie_perk_juggernaut_health"] ) )
        level.zombie_vars["zombie_perk_juggernaut_health"] = 250;

    self.fr_jug_icon_dim = 0;  // the perk puts its full icon up
    self fr_jug_label_hide();  // (and it's not perma Jug's any more)
    self maps\mp\zombies\_zm_perks::give_perk( "specialty_armorvest", 0 );
    self thread fr_jug_to_front( 1 );
}

// Juggernog's icon first in the perk row, on the left (where its number goes). The game lines the
// icons up in the order they go up, so if other perks' icons are already showing, they come down and
// go back up after Juggernog's. jug_state: Juggernog's icon (1 shown).
fr_jug_to_front( jug_state )
{
    self endon( "disconnect" );
    others = [];

    if ( isdefined( self.perks_active ) )
    {
        for ( i = 0; i < self.perks_active.size; i++ )
        {
            if ( self.perks_active[i] != "specialty_armorvest" )
                others[others.size] = self.perks_active[i];
        }
    }

    if ( others.size == 0 )
        return;

    for ( i = 0; i < others.size; i++ )
        self maps\mp\zombies\_zm_perks::set_perk_clientfield( others[i], 0 );

    self setclientfieldtoplayer( "perk_juggernaut", 0 );
    wait 0.1;
    self setclientfieldtoplayer( "perk_juggernaut", jug_state );
    wait 0.1;

    // (Each one the player still has, in the order they had them.)
    for ( i = 0; i < others.size; i++ )
    {
        if ( isdefined( self.perks_active ) && isinarray( self.perks_active, others[i] ) )
            self maps\mp\zombies\_zm_perks::set_perk_clientfield( others[i], 1 );
    }
}

// Perma Jug's icon without the perk: the game's own Juggernog icon in the perk row (first in line, so
// your perks line up after it), with your health written across it on a small see-through dark box. Or
// taken down again.
fr_jug_icon_off( on )
{
    if ( is_true( self.fr_jug_icon_dim ) == on )
    {
        // (Already up: just its number, in case the health setting went from one with it to another.)
        if ( on )
            self fr_jug_label_show();

        return;
    }

    self.fr_jug_icon_dim = on;

    if ( on )
    {
        self setclientfieldtoplayer( "perk_juggernaut", 1 );
        self fr_jug_label_show();
        self thread fr_jug_to_front( 1 );
    }
    else
    {
        self setclientfieldtoplayer( "perk_juggernaut", 0 );
        self fr_jug_label_hide();
    }
}

// The label: centred on the first perk icon. It's placed in the screen's 640x480 layout from the
// bottom left of the safe area, the same way the game lays out its perk row, so it stays on the icon
// at any resolution or aspect ratio. Its spot can be nudged live from the console: fr_jug_label_x /
// fr_jug_label_y (and its size, fr_jug_label_scale). The dark box behind it follows it: its size and
// how dark it is are fr_jug_box_w / fr_jug_box_h and fr_jug_box_alpha.
fr_jug_label_show()
{
    // (Not while the menu's open on a page with no room for it: it goes up on a page with room, or when
    // the menu closes. fr_menu_jug_fit)
    if ( is_true( self.fr_menu_open ) && !is_true( self.fr_menu_jug_room ) )
    {
        self.fr_jug_label_wanted = 1;
        return;
    }

    if ( !isdefined( self.fr_jug_label ) )
    {
        // The box: see-through, just behind the number.
        b = newclienthudelem( self );
        b.hidewhenindemo = 1;
        b.archived = 0;
        b.alignx = "center";
        b.aligny = "middle";
        b.horzalign = "user_left";
        b.vertalign = "user_bottom";
        b.color = ( 0, 0, 0 );
        b.sort = 9;
        b.foreground = 1;
        b.hidewheninmenu = 1;
        b.alpha = 0;
        b.fr_size = 0;
        self.fr_jug_box = b;

        t = newclienthudelem( self );
        t.hidewhenindemo = 1;
        t.archived = 0;
        t.alignx = "center";
        t.aligny = "middle";
        t.horzalign = "user_left";
        t.vertalign = "user_bottom";
        t.font = "objective";
        t.fontscale = 1.1;
        t.color = ( 1, 1, 1 );
        t.glowcolor = ( 0, 0, 0 );
        t.glowalpha = 1;
        t.sort = 10;
        t.foreground = 1;
        t.hidewheninmenu = 1;
        t.alpha = 0;
        self.fr_jug_label = t;
        self thread fr_jug_label_think();
    }

    // (Only when it changes: this is called again every quarter second with 340.)
    if ( !isdefined( self.fr_jug_label.fr_health ) || self.fr_jug_label.fr_health != level.fr_health )
    {
        self.fr_jug_label.fr_health = level.fr_health;
        self.fr_jug_label settext( fr_hits( level.fr_health ) );
    }
}

// Health as the hits it takes to go down in a row (a zombie hits for 60): 150 is "3 HIT" (the user's
// wording, 2026-11-22).
fr_hits( h )
{
    return int( ( h + 59 ) / 60 ) + " HIT";
}

fr_jug_label_hide()
{
    self notify( "fr_jug_label_gone" );

    if ( isdefined( self.fr_jug_label ) )
        self.fr_jug_label destroy();

    if ( isdefined( self.fr_jug_box ) )
        self.fr_jug_box destroy();

    self.fr_jug_label = undefined;
    self.fr_jug_box = undefined;
}

fr_jug_label_think()
{
    self endon( "disconnect" );
    self endon( "fr_jug_label_gone" );

    for ( ;; )
    {
        t = self.fr_jug_label;

        if ( !isdefined( t ) )
            return;

        // Centred on the first perk icon (lined up in game). The perk row is at the same height on every
        // map: the game's only different one, Buried's, is lowered by the mod's
        // ui_mp\t6\zombie\hudperkszombie.lua.
        x = 18;
        y = -83;

        // A room whose perk row sits elsewhere sets its own spot (the Garage's sits as low as the
        // survival maps').
        if ( isdefined( level.fr_jug_label_pos ) )
        {
            x = level.fr_jug_label_pos[0];
            y = level.fr_jug_label_pos[1];
        }

        scale = 1.1;

        if ( getdvar( "fr_jug_label_x" ) != "" )
            x = getdvarfloat( "fr_jug_label_x" );

        if ( getdvar( "fr_jug_label_y" ) != "" )
            y = getdvarfloat( "fr_jug_label_y" );

        if ( getdvar( "fr_jug_label_scale" ) != "" && getdvarfloat( "fr_jug_label_scale" ) > 0 )
            scale = getdvarfloat( "fr_jug_label_scale" );

        // Across the top of the icon (the user, 2026-11-22), so the Juggernog bottle still shows under it.
        x = x + 0.9;  // (centred on the icon, measured at 1440p, 2026-11-22; was + 0.7)
        jug_narrow = level.script == "zm_buried" || level.script == "zm_prison";  // (their Juggernog icon is narrower: 3 px in from the right)

        if ( jug_narrow )
            x = x - 1;
        y = y - 4.85;
        t.x = x;
        t.y = y;
        t.fontscale = scale;

        // The box: the icon's full width, from its top edge (measured on a 1280x720 screenshot: the icon
        // is 36 px wide; a unit is 1.39 px across, 1.5 down), so it lines up with the icon's edges.
        b = self.fr_jug_box;
        w = 24;

        if ( jug_narrow )
            w = 23;

        h = 11;
        dark = 0.8;

        if ( getdvar( "fr_jug_box_w" ) != "" && getdvarfloat( "fr_jug_box_w" ) > 0 )
            w = getdvarfloat( "fr_jug_box_w" );

        if ( getdvar( "fr_jug_box_h" ) != "" && getdvarfloat( "fr_jug_box_h" ) > 0 )
            h = getdvarfloat( "fr_jug_box_h" );

        if ( getdvar( "fr_jug_box_alpha" ) != "" )
            dark = getdvarfloat( "fr_jug_box_alpha" );

        // (Left of the words' middle: lined up pixel by pixel on screenshots with the user, 2026-11-22.)
        b.x = x + 0.25;  // (the icon's edges, measured at 1440p on every map: 2026-11-22)
        b.y = y - 0.35;
        size = int( w + 0.5 ) * 1000 + int( h + 0.5 );

        if ( b.fr_size != size )
        {
            b.fr_size = size;
            b setshader( "white", int( w + 0.5 ), int( h + 0.5 ) );
        }

        // Only while you're up and playing (not dead or spectating).
        if ( self.sessionstate == "playing" )
        {
            t.alpha = 1;
            b.alpha = dark;
        }
        else
        {
            t.alpha = 0;
            b.alpha = 0;
        }

        wait 0.25;
    }
}

fr_enable_my_zone()
{
    keys = getarraykeys( level.zones );

    for ( i = 0; i < keys.size; i++ )
    {
        if ( self maps\mp\zombies\_zm_zonemgr::entity_in_zone( keys[i], 1 ) )
            maps\mp\zombies\_zm_zonemgr::enable_zone( keys[i] );
    }
}

fr_ground_at( pos )
{
    trace = bullettrace( pos + ( 0, 0, 8 ), pos - ( 0, 0, 80 ), 0, undefined );
    return trace["position"];
}

// ------------------------------------------------------------------
//  Olympia wall-buy
// ------------------------------------------------------------------

fr_find_wall_model( weapon )
{
    if ( !isdefined( level.struct_class_names ) )
        return getweaponmodel( weapon );

    structs = getstructarray( "weapon_upgrade", "targetname" );

    for ( i = 0; i < structs.size; i++ )
    {
        s = structs[i];

        if ( isdefined( s.zombie_weapon_upgrade ) && s.zombie_weapon_upgrade == weapon && isdefined( s.target ) )
        {
            t = getstruct( s.target, "targetname" );

            if ( isdefined( t ) && isdefined( t.model ) )
                return t.model;
        }
    }

    return getweaponmodel( weapon );
}

fr_spawn_saved_wallbuy()
{
    fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    if ( isdefined( level.fr_wall_origin ) )
        fr_spawn_wallbuy( level.fr_wall_origin, level.fr_wall_yaw );
    else if ( level.fr_ch.id == "topbarn" )
        iprintln( "Top Barn: no Olympia spot - ^3set tb_setup 1^7 and restart" );
}

// The added wall-buys' chalks to every player (bfr_wb_show).
fr_wb_show_send()
{
    level.fr_wb_shown = "";
    keys = getarraykeys( level.fr_wallbuys );

    for ( i = 0; i < keys.size; i++ )
    {
        if ( isdefined( level.fr_wallbuys[keys[i]].fr_chalk ) )
            level.fr_wb_shown = level.fr_wb_shown + level.fr_wallbuys[keys[i]].fr_chalk + ";";
    }

    players = get_players();

    for ( i = 0; i < players.size; i++ )
        players[i] fr_gfx_dvar( "bfr_wb_show", level.fr_wb_shown );
}

// slot: "main" is the challenge's wall-buy; others (like Power Corridor's grenades) are extra ones.
fr_remove_wallbuy( slot )
{
    if ( !isdefined( slot ) )
        slot = "main";

    if ( !isdefined( level.fr_wallbuys ) || !isdefined( level.fr_wallbuys[slot] ) )
        return;

    w = level.fr_wallbuys[slot];

    if ( isdefined( w.stub ) )
        maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( w.stub );

    if ( isdefined( w.ent ) )
        w.ent delete();

    if ( isdefined( w.fx ) )
        w.fx delete();

    level.fr_wallbuys[slot] = undefined;
    fr_wb_show_send();

    if ( slot == "main" )
        level.fr_wall_ent = undefined;
}

// A wall-buy's model has to be loaded while the map loads, so extra weapons are registered then.
fr_precache_wall_weapon( weapon )
{
    if ( !isdefined( level.fr_wall_models ) )
        level.fr_wall_models = [];

    if ( isdefined( level.fr_wall_models[weapon] ) )
        return;

    level.fr_wall_models[weapon] = fr_find_wall_model( weapon );
    precachemodel( level.fr_wall_models[weapon] );
}

// A front-only wall-buy's prompt: none for a player behind its wall (eyes behind the wall-buy, as the
// game's own front check measures), the game's own prompt otherwise. (v1.191: none either through
// another wall in front of it, the Green House's stairwell: BFR_extra.gsc's fr_wb_seen_func.)
fr_wallbuy_front_prompt( player )
{
    out = -1 * anglestoright( self.stub.angles );

    if ( vectordot( player get_eye() - self.stub.origin, out ) < 0 || isdefined( level.fr_wb_seen_func ) && !self [[ level.fr_wb_seen_func ]]( player ) )
    {
        self sethintstring( "" );
        self setcursorhint( "HINT_NOICON" );  // (left as the weapon's, it showed a "pick up" prompt)
        return false;
    }

    if ( isdefined( self.stub.fr_buy_hint ) )
        return self fr_grenade_prompt( player );

    return self maps\mp\zombies\_zm_weapons::wall_weapon_update_prompt( player );
}

// Grenades' prompt: always the buy, bought already or not (a buy, not ammo; a refill costs the same).
fr_grenade_prompt( player )
{
    if ( is_true( level.monolingustic_prompt_format ) )
        self sethintstring( self.stub.fr_buy_hint, self.stub.hint_parm1, self.stub.hint_parm2 );
    else
        self sethintstring( self.stub.fr_buy_hint, self.stub.cost );

    self setcursorhint( "HINT_NOICON" );
    return true;
}

// A wall-buy with its own prompt: the game's buy, and the prompt put back after each buy (the game's
// buy sets its own prompt, the ammo one, straight after).
fr_wallbuy_think()
{
    self thread fr_wallbuy_prompt_keep();

    // (Front-only: checked again while it's live, as the game only looks once you come near it.)
    if ( is_true( self.stub.require_look_from ) && isdefined( level.fr_wb_watch_func ) )
        self thread [[ level.fr_wb_watch_func ]]();

    self maps\mp\zombies\_zm_weapons::weapon_spawn_think();
}

fr_wallbuy_prompt_keep()
{
    self endon( "kill_trigger" );

    for ( ;; )
    {
        self waittill( "trigger", player );
        wait 0.1;

        if ( isdefined( self ) && isdefined( player ) && isdefined( self.stub ) )
            self [[ self.stub.prompt_and_visibility_func ]]( player );
    }
}

// Same construction the game uses for its own wall-buys (_zm_weapons::init_spawnable_weapon_upgrade).
// chalk: whose chalk drawing to show (default: the weapon's own). chalk_only: hide the 3D model so
// only the chalk outline shows (used when there's a chalk to show). reach: make the buy area at
// least this big (it's normally sized to the weapon model, which is small for a grenade).
fr_spawn_wallbuy( origin, yaw, weapon, slot, chalk, chalk_only, reach )
{
    if ( !isdefined( slot ) )
        slot = "main";

    if ( !isdefined( weapon ) )
        weapon = level.fr_wall_weapon;

    fr_remove_wallbuy( slot );

    model_name = level.fr_wall_model;

    if ( isdefined( level.fr_wall_models ) && isdefined( level.fr_wall_models[weapon] ) )
        model_name = level.fr_wall_models[weapon];

    angles = ( 0, yaw, 0 );

    model = spawn( "script_model", origin );
    model.angles = angles;

    model setmodel( model_name );

    // A slot in level.fr_model_out: the gun this much further out of the wall than its chalk (so a gun
    // on a board doesn't sink into it while its chalk lies on the board's face).
    if ( isdefined( level.fr_model_out ) && isdefined( level.fr_model_out[slot] ) )
        model.origin = origin - anglestoright( angles ) * level.fr_model_out[slot];

    // Claymores lie flat on the wall: the model (thin front to back, standing up) is turned a quarter
    // from the buy, as the maps' own are, facing out of the wall the chalk is on (whichever of the
    // two ways has the wall behind it). When bought it slides out of the wall, like theirs
    // (weapon_show slides it along its facing less script_int, turned a quarter).
    if ( weapon == "claymore_zm" )
    {
        out_yaw = yaw + 90;
        back = bullettrace( origin, origin - anglestoforward( ( 0, out_yaw, 0 ) ) * 40, 0, model );
        front = bullettrace( origin, origin + anglestoforward( ( 0, out_yaw, 0 ) ) * 40, 0, model );

        if ( front["fraction"] < back["fraction"] )
            out_yaw = yaw - 90;

        model.angles = ( 90, out_yaw, 180 );  // tipped flat against the wall, right way up (the slide only uses the yaw)
        model.origin = origin + ( 0, 0, 4 );  // tipped, it sits a little low: up to the middle of the chalk
        model.script_int = 90;
    }

    model useweaponhidetags( weapon );
    model.targetname = "fr_wallbuy_model_" + slot;

    bounds = model getabsmaxs() - model getabsmins();

    stub = spawnstruct();
    stub.origin = origin;
    stub.angles = angles;
    stub.script_length = bounds[0] * 0.25;
    stub.script_width = bounds[1];
    stub.script_height = bounds[2];
    stub.origin = stub.origin - anglestoright( stub.angles ) * ( stub.script_length * 0.4 );

    // A bigger buy area, reach across, centred on the wall-buy. With level.fr_wallbuy_front_only (the
    // Garage, whose grenades hang on a thin wall): the game's own front-only check, measured from the
    // wall-buy itself (the trigger stays centred on it), so it can't be bought from the other side of
    // the wall but can right up against it. (Centred out from the wall, both that check and the
    // look-at failed with your face to the wall: the trigger's middle was in front of your eyes.)
    // (The Black Ops 1 reach tried in beta 1.0 was taken out 2026-11-17: the user wants the default.)
    if ( isdefined( reach ) )
    {
        stub.origin = origin;
        stub.script_length = max( stub.script_length, reach );
        stub.script_width = max( stub.script_width, reach );
        stub.script_height = max( stub.script_height, reach );

        if ( is_true( level.fr_wallbuy_front_only ) )
            stub.require_look_from = 1;
    }
    stub.target = "fr_wallbuy_model_" + slot;
    stub.targetname = "weapon_upgrade";
    stub.cursor_hint = "HINT_NOICON";
    stub.cost = maps\mp\zombies\_zm_weapons::get_weapon_cost( weapon );

    if ( !( isdefined( level.monolingustic_prompt_format ) && level.monolingustic_prompt_format ) )
    {
        stub.hint_string = maps\mp\zombies\_zm_weapons::get_weapon_hint( weapon );
        stub.hint_parm1 = stub.cost;
    }
    else
    {
        stub.hint_parm1 = maps\mp\zombies\_zm_weapons::get_weapon_display_name( weapon );
        stub.hint_parm2 = stub.cost;
        stub.hint_string = &"ZOMBIE_WEAPONCOSTONLY";
    }

    stub.weapon_upgrade = weapon;
    stub.zombie_weapon_upgrade = weapon;
    stub.clientfieldname = "fr_wallbuy";  // only compared against, never set; the model above is used instead
    stub.script_unitrigger_type = "unitrigger_box_use";
    stub.require_look_at = 1;
    stub.prompt_and_visibility_func = maps\mp\zombies\_zm_weapons::wall_weapon_update_prompt;
    think = maps\mp\zombies\_zm_weapons::weapon_spawn_think;

    // Grenades: a buy, not ammo. Always their buy prompt, and a refill costs the full price.
    if ( is_lethal_grenade( weapon ) )
    {
        stub.fr_buy_hint = stub.hint_string;
        stub.prompt_and_visibility_func = ::fr_grenade_prompt;
        think = ::fr_wallbuy_think;

        if ( isdefined( level.zombie_weapons[weapon] ) )
            level.zombie_weapons[weapon].ammo_cost = stub.cost;
    }

    // Front only: no prompt either from behind the wall (the game's own check only stops the buy).
    if ( is_true( stub.require_look_from ) )
    {
        stub.prompt_and_visibility_func = ::fr_wallbuy_front_prompt;
        think = ::fr_wallbuy_think;
    }

    maps\mp\zombies\_zm_unitrigger::unitrigger_force_per_player_triggers( stub, 1 );
    maps\mp\zombies\_zm_unitrigger::register_static_unitrigger( stub, think );

    fx = undefined;

    if ( !isdefined( chalk ) )
        chalk = weapon;

    if ( isdefined( level._effect[chalk + "_fx"] ) )
    {
        fx = spawnfx( level._effect[chalk + "_fx"], origin, anglestoforward( angles ), anglestoup( angles ) );
        triggerfx( fx );

        if ( is_true( chalk_only ) )
            model hide();
    }

    if ( !isdefined( level.fr_wallbuys ) )
        level.fr_wallbuys = [];

    w = spawnstruct();
    w.stub = stub;
    w.ent = model;
    w.fx = fx;
    level.fr_wallbuys[slot] = w;

    // (Its chalk drawn again in each player's own game, as the game draws its own (BFR_look.csc, from
    // bfr_wb_show): drawn by the server alone it had no blue glow, beta 1.1, the user. The server's stays
    // for Theater, which shows only that.)
    if ( isdefined( fx ) )
        w.fr_chalk = chalk + "_fx," + origin[0] + "," + origin[1] + "," + origin[2] + "," + yaw;

    fr_wb_show_send();

    if ( slot == "main" )
        level.fr_wall_ent = model;
}

// Setup mode, shared: aim at a wall to put the challenge's wall-buy there.
fr_capture_wall( dvar )
{
    spot = self fr_aim_wall();

    if ( !isdefined( spot ) )
        return 0;

    level.fr_wall_origin = spot.origin;
    level.fr_wall_yaw = spot.yaw;
    setdvar( dvar, spot.origin[0] + " " + spot.origin[1] + " " + spot.origin[2] + " " + spot.yaw );

    fr_spawn_wallbuy( level.fr_wall_origin, level.fr_wall_yaw );
    self iprintlnbold( "Wall-buy placed" );
    return 1;
}

// The wall spot you're aiming at, set just off the wall and facing out of it (undefined if you're
// not aiming at a wall).
fr_aim_wall()
{
    angles = self getplayerangles();
    eye = self geteye();
    trace = bullettrace( eye, eye + anglestoforward( angles ) * 1500, 0, self );

    if ( trace["fraction"] >= 1 )
    {
        self iprintlnbold( "Aim at the wall where the wall-buy should go" );
        return undefined;
    }

    n = trace["normal"];

    if ( abs( n[2] ) > 0.35 )
    {
        self iprintlnbold( "That's a floor or ceiling - aim at the wall" );
        return undefined;
    }

    flat = vectornormalize( ( n[0], n[1], 0 ) );
    pos = trace["position"] + flat * level.fr_wall_offset;
    x = int( pos[0] );
    y = int( pos[1] );
    z = int( pos[2] );
    normal_angles = vectortoangles( flat );

    spot = spawnstruct();
    spot.origin = ( x, y, z );
    spot.yaw = int( angleclamp180( normal_angles[1] - 90 ) );
    return spot;
}

// Setup mode, shared: spawn where you stand, facing where you look.
fr_capture_spawn( dvar )
{
    o = self.origin;
    x = int( o[0] );
    y = int( o[1] );
    z = int( o[2] ) + 1;
    view = self getplayerangles();
    yaw = int( view[1] );

    level.fr_spawn_origin = ( x, y, z );
    level.fr_spawn_yaw = yaw;
    setdvar( dvar, x + " " + y + " " + z + " " + yaw );
    self iprintlnbold( "Spawn point saved" );
}

fr_parse_dvar( name )
{
    s = getdvar( name );

    if ( !isdefined( s ) || s == "" )
        return undefined;

    t = strtok( s, " " );

    if ( t.size < 4 )
        return undefined;

    r = spawnstruct();
    r.origin = ( float( t[0] ), float( t[1] ), float( t[2] ) );
    r.yaw = float( t[3] );
    return r;
}

fr_vec_text( v )
{
    return "( " + int( v[0] ) + ", " + int( v[1] ) + ", " + int( v[2] ) + " )";
}

// ==================================================================
//  SHAFT  (Die Rise): all of it in BFR_shaft.gsc since v1.192 (the death barrier, the game over
//  text, the escape pod at the bottom, falling off the map, its setup mode).
// ==================================================================


// ------------------------------------------------------------------
//  Solid player walls (tops of both staircases, the drop-down spot), built from the player-only
//  collision blocks Tranzit itself uses. Players can't walk or jump past them; zombies go straight
//  through, so the stairs are still their way up. Each wall runs exactly between its two points.
// ------------------------------------------------------------------

tb_build_saved_barriers()
{
    fr_wait_setup();
    tb_rebuild_barriers();
}

tb_rebuild_barriers()
{
    if ( isdefined( level.tb_barrier_pieces ) )
    {
        for ( i = 0; i < level.tb_barrier_pieces.size; i++ )
            level.tb_barrier_pieces[i] delete();
    }

    level.tb_barrier_pieces = [];

    for ( i = 0; i < level.tb_barriers.size; i++ )
    {
        // (One built as a thin wall instead: cs_use_thin_walls.)
        if ( isdefined( level.cs_thin_wall_list ) && !level.fr_setup_mode && cs_wall_in_list( level.tb_barriers[i], level.cs_thin_wall_list ) >= 0 )
            continue;

        tb_build_barrier( level.tb_barriers[i][0], level.tb_barriers[i][1] );
    }
}

tb_build_barrier( a, b, own )
{
    flat_a = ( a[0], a[1], 0 );
    flat_b = ( b[0], b[1], 0 );
    length = distance( flat_a, flat_b );
    floor_z = a[2];

    if ( b[2] < floor_z )
        floor_z = b[2];

    // Candy Shop Both Sides: a wall set from the balcony by aiming down at the street starts at the
    // balcony's floor instead (level.tb_raise_below_z / tb_raise_to_z).
    if ( isdefined( level.tb_raise_below_z ) && floor_z < level.tb_raise_below_z )
        floor_z = level.tb_raise_to_z;

    if ( length < 1 )
        dir = ( 1, 0, 0 );
    else
        dir = vectornormalize( flat_b - flat_a );

    along = vectortoangles( dir );
    yaw = along[1];

    // Blocks are 32 wide: inset by half a block so the wall stops right at each point.
    offsets = [];

    if ( length <= 32 )
        offsets[0] = length / 2;
    else
    {
        for ( t = 16; t < length - 16; t = t + 28 )
            offsets[offsets.size] = t;

        offsets[offsets.size] = length - 16;
    }

    // Two rows of 128-tall blocks so it's too tall to jump over.
    for ( i = 0; i < offsets.size; i++ )
    {
        for ( row = 0; row < 2; row++ )
        {
            pos = ( a[0], a[1], floor_z ) + dir * offsets[i] + ( 0, 0, 128 * row );
            piece = spawn( "script_model", pos );
            piece setmodel( "collision_player_32x32x128" );
            piece.angles = ( 0, yaw, 0 );

            // Candy Shop: the block's bottom on the floor point (the block is centred on its origin,
            // so it otherwise reaches half a block below the floor).
            if ( is_true( level.tb_walls_from_floor ) )
            {
                mins = piece getmins();

                if ( mins[2] < 0 )
                    piece.origin = pos - ( 0, 0, mins[2] );
            }

            piece ghost();
            piece.pc_no_move = 1;  // setup mode's Lethal grabs what's behind it, not the wall

            // (own: a wall the script builds itself, which setup mode's rebuilds leave standing.)
            if ( !is_true( own ) )
                level.tb_barrier_pieces[level.tb_barrier_pieces.size] = piece;
        }
    }
}

// ADS + Melee: first press marks one end, second press marks the other end and builds the wall.
tb_capture_barrier_point()
{
    o = self.origin;
    p = ( int( o[0] ), int( o[1] ), int( o[2] ) );

    if ( !isdefined( self.tb_barrier_start ) )
    {
        self.tb_barrier_start = p;
        self iprintlnbold( "Wall start set - now ADS + Melee at the other end" );
        return;
    }

    level.tb_barriers[level.tb_barriers.size] = array( self.tb_barrier_start, p );
    self.tb_barrier_start = undefined;
    tb_rebuild_barriers();
    tb_save_barriers_dvar();
    self iprintlnbold( "Wall " + level.tb_barriers.size + " placed" );
}

// Crouch + ADS + Melee: remove the last wall.
tb_remove_last_barrier()
{
    self.tb_barrier_start = undefined;

    if ( level.tb_barriers.size == 0 )
        return;

    new_list = [];

    for ( i = 0; i < level.tb_barriers.size - 1; i++ )
        new_list[i] = level.tb_barriers[i];

    level.tb_barriers = new_list;
    tb_rebuild_barriers();
    tb_save_barriers_dvar();
    self iprintlnbold( "Last wall removed" );
}

// Session copy so "Restart Level" keeps them: "x y z x y z;x y z x y z"
tb_save_barriers_dvar()
{
    out = "";

    for ( i = 0; i < level.tb_barriers.size; i++ )
    {
        a = level.tb_barriers[i][0];
        b = level.tb_barriers[i][1];

        if ( i > 0 )
            out = out + ";";

        out = out + a[0] + " " + a[1] + " " + a[2] + " " + b[0] + " " + b[1] + " " + b[2];
    }

    if ( out == "" )
        out = "none";

    setdvar( level.fr_barrier_dvar, out );
}

tb_parse_barriers( s )
{
    if ( !isdefined( s ) || s == "" )
        return undefined;

    list = [];

    if ( s == "none" )
        return list;

    walls = strtok( s, ";" );

    for ( i = 0; i < walls.size; i++ )
    {
        t = strtok( walls[i], " " );

        if ( t.size < 6 )
            continue;

        list[list.size] = array( ( float( t[0] ), float( t[1] ), float( t[2] ) ), ( float( t[3] ), float( t[4] ), float( t[5] ) ) );
    }

    return list;
}
// ------------------------------------------------------------------
//  HUD
//    top-left:   game time, round time, SPH (live, every second), split (at milestone rounds)
//    top-right:  n Zombies Remaining
//    bottom:     velocity (red = walking, orange = sprinting, green = faster than sprint)
//    bottom-right: health bar under the ammo counter
//  Chat (per player):  .t timer  .s SPH  .sp splits  .z zombies  .v velocity  .hp health
//                       .hud everything on/off  (all of them are in the menu's HUD tab too)
// ------------------------------------------------------------------

// Level-wide round bookkeeping so every player's HUD shows the same numbers.
fr_round_clock()
{
    level endon( "end_game" );

    // Listens from load, so the first round (which can start around the end of the intro) is caught.
    for ( ;; )
    {
        level waittill( "start_of_round" );
        level.fr_round_start = gettime();

        // The game clock starts with the first round, so both timers begin together.
        first_round = !isdefined( level.fr_game_start );

        if ( first_round )
            level.fr_game_start = level.fr_round_start;

        // Snap the round's start back to the game timer's last tick, so both timers flip their
        // seconds at exactly the same moment.
        since_game_start = level.fr_round_start - level.fr_game_start;

        if ( since_game_start < 0 )
            since_game_start = 0;

        level.fr_round_anchor = level.fr_round_start - ( since_game_start % 1000 );
        level.fr_round_live = 1;
        level.fr_round_zombies = undefined;
        level notify( "fr_round_begin" );

        // No split on the first round: the game clock starts there, so it'd always be 0:00 (and a start
        // round of 20 or more would save that as the best).
        if ( !first_round )
            level thread fr_check_split( level.round_number, since_game_start );

        // round_spawning() has already set the round's zombie count by the time "start_of_round"
        // arrives, and nothing has spawned yet, so the full count is read right here.
        special_round = ( isdefined( level.flag["leaper_round"] ) && flag( "leaper_round" ) ) || ( isdefined( level.flag["dog_round"] ) && flag( "dog_round" ) );

        if ( !special_round )
            level.fr_round_zombies = level.zombie_total + get_current_zombie_count();

        level waittill( "end_of_round" );
        fr_round_finished();
    }
}

fr_round_finished()
{
    now = gettime();
    level.fr_round_live = 0;
    level.fr_last_round_secs = ( now - level.fr_round_anchor ) / 1000;  // matches what the round timer showed
    level.fr_last_round_sph = undefined;

    // SPH = seconds per horde of 24 zombies.
    if ( isdefined( level.fr_round_zombies ) && level.fr_round_zombies > 0 )
    {
        secs = ( now - level.fr_round_start ) / 1000;
        hordes = level.fr_round_zombies / 24.0;
        level.fr_last_round_sph = int( ( secs / hordes ) * 10 + 0.5 ) / 10.0;
    }

    level notify( "fr_round_done" );
}

// ------------------------------------------------------------------
//  Splits: game time when each round starts (after the first), compared with your best
// ------------------------------------------------------------------

fr_check_split( round, ms )
{
    // (Every round is a split: first rooms start on round 10 and most games end by 25, so a split only
    // every ten rounds showed once or twice a game. The user, 2026-11-15.)
    level.fr_split_round = round;
    level.fr_split_ms = ms;
    level.fr_split_delta = undefined;

    // Off the challenge's defaults at any point this game (fr_default_watch): the split still shows,
    // but isn't compared with the best or saved as one.
    if ( !is_true( level.fr_off_default ) && fr_nondefault_text() == "" )
    {
        key = get_players().size + "p_r" + round;  // bests are kept separately for solo, 2p, 3p, 4p
        best = fr_get_best( key );

        if ( isdefined( best ) )
            level.fr_split_delta = ms - best;

        if ( !isdefined( best ) || ms < best )
            fr_set_best( key, ms );
    }

    level notify( "fr_split" );
}

// Cheats turned on from the console at any point this game: it stops counting for records.
fr_cheats_watch()
{
    level endon( "end_game" );

    while ( !is_true( level.fr_cheats_used ) )
    {
        if ( getdvar( "sv_cheats" ) == "1" )
        {
            level.fr_cheats_used = 1;
            level notify( "fr_settings_changed" );
        }

        wait 1;
    }
}

// Whether this game has been off the challenge's defaults at any point since its first round (health,
// walkers and zombie speed can be changed mid-game, and changed back). Only a game that never was
// saves split bests.
fr_default_watch()
{
    level endon( "end_game" );
    level.fr_off_default = 0;
    level waittill( "start_of_round" );

    while ( fr_nondefault_text() == "" )
        level waittill( "fr_settings_changed" );

    level.fr_off_default = 1;
}

// Bests are saved to the mod's scriptdata\<challenge>\splits.txt when Plutonium allows script file
// access (scr_allowFileIo 1, which B2FR also uses). Otherwise they last for this game session.
fr_load_bests()
{
    if ( isdefined( level.fr_bests ) )
        return;

    level.fr_bests = [];

    if ( !fr_io_available() || !fs_testfile( level.fr_splits_file ) )
        return;

    f = fs_fopen( level.fr_splits_file, "read" );
    contents = fs_read( f );
    fs_fclose( f );

    if ( !isdefined( contents ) )
        return;

    lines = strtok( contents, "\n" );

    for ( i = 0; i < lines.size; i++ )
    {
        parts = strtok( lines[i], " " );

        if ( parts.size >= 2 )
            level.fr_bests[parts[0]] = int( parts[1] );
    }
}

fr_get_best( key )
{
    fr_load_bests();

    if ( isdefined( level.fr_bests[key] ) )
        return level.fr_bests[key];

    d = getdvar( level.fr_best_prefix + key );

    if ( d != "" )
        return int( d );

    return undefined;
}

fr_set_best( key, ms )
{
    fr_load_bests();
    level.fr_bests[key] = ms;
    setdvar( level.fr_best_prefix + key, "" + ms );

    if ( !fr_io_available() )
        return;

    out = "";
    keys = getarraykeys( level.fr_bests );

    for ( i = 0; i < keys.size; i++ )
        out = out + keys[i] + " " + level.fr_bests[keys[i]] + "\n";

    f = fs_fopen( level.fr_splits_file, "write" );
    fs_write( f, out );
    fs_fclose( f );
}

// ------------------------------------------------------------------
//  Player HUD
// ------------------------------------------------------------------

fr_hud()
{
    self endon( "disconnect" );
    flag_wait( "initial_blackscreen_passed" );

    self.fr_show_timer = self fr_hud_pref( "fr_hud_timer", level.fr_hud_timer );
    self.fr_show_sph = self fr_hud_pref( "fr_hud_sph", level.fr_hud_sph );
    self.fr_show_splits = self fr_hud_pref( "fr_hud_splits", level.fr_hud_splits );
    self.fr_show_zombies = self fr_hud_pref( "fr_hud_zombies", level.fr_hud_zombies );
    self.fr_show_velocity = self fr_hud_pref( "fr_hud_velocity", level.fr_hud_velocity );
    self.fr_show_health = self fr_hud_pref( "fr_hud_health", level.fr_hud_health );
    self.fr_hud_all = self fr_hud_pref( "fr_hud_all", 1 );  // .hud hides / shows everything at once
    self.fr_show_crosshair = self fr_hud_pref( "fr_hud_crosshair", 1 );  // the game's own crosshair (.ch)
    self fr_apply_crosshair();
    self thread fr_crosshair_back_at_end();
    // The game's own FPS counter (.fps): only set once it's been switched in the menu or by chat (so a
    // counter turned on in your own config is left alone); until then the switch shows the host's own.
    pref = getdvar( self fr_hud_dvar( "fr_hud_fps" ) );
    self.fr_show_fps = 0;

    if ( pref == "1" || pref == "0" )
    {
        self.fr_show_fps = pref == "1";
        self fr_apply_fps();
    }
    else if ( self fr_is_host() )
    {
        own = tolower( getdvar( "cg_drawFPS" ) );
        self.fr_show_fps = own != "" && own != "0" && own != "off";
    }
    self.fr_sph_visible = 0;
    self.fr_split_visible = 0;

    // Top-left: game time, round time (slightly smaller), then SPH and split lines when relevant.
    self.fr_time_val = self fr_hud_elem( "left", 4, 1.4 );
    self.fr_time_val.foreground = 1;  // drawn over the red damage screen, so it doesn't flash with it
    self.fr_round_val = self fr_hud_elem( "left", 4, 1.2 );
    self.fr_time_val settext( "0:00" );
    self.fr_round_val settext( "0:00" );
    self.fr_game_timer_running = 0;

    self.fr_sph_val = self fr_hud_elem( "left", 4, 1.2 );
    self.fr_sph_val.color = ( 0.8, 0.82, 0.85 );
    self.fr_sph_val.label = &"SPH ";
    self.fr_sph_val setvalue( 0 );

    self.fr_split_val = self fr_hud_elem( "left", 4, 1.2 );

    // Top-right: "n Zombies Remaining", the number in red and the words in white, a little above the
    // game timer's line. The number's right edge and the words' left edge meet at the same point, so
    // they always sit right next to each other.
    red = ( 1, 0.3, 0.28 );
    zc_x = 636 - level.fr_zc_text_width;
    self.fr_zc_num = self fr_hud_elem( "right", zc_x, level.fr_zc_scale );
    self.fr_zc_num.color = red;
    self.fr_zc_num setvalue( 0 );
    self.fr_zc_text = self fr_hud_elem( "left", zc_x + 3, level.fr_zc_scale );
    self.fr_zc_text settext( "Zombies Remaining" );

    // Bottom: velocity.
    self.fr_vel = newclienthudelem( self );
    self.fr_vel.hidewhenindemo = 1;
    self.fr_vel.alignx = "center";
    self.fr_vel.aligny = "bottom";
    self.fr_vel.horzalign = "center";
    self.fr_vel.vertalign = "user_bottom";
    self.fr_vel.x = 0;
    self.fr_vel.y = -4;
    self.fr_vel.font = "default";
    self.fr_vel.fontscale = 1.3;
    self.fr_vel.alpha = 0;
    self.fr_vel.hidewheninmenu = 1;
    self.fr_vel setvalue( 0 );

    // Bottom-right, under the ammo counter: health bar (dark track + coloured fill).
    self.fr_hp_w = 70;
    self.fr_hp_h = 4;
    self.fr_hp_bg = self fr_hud_bar( 0 );
    self.fr_hp_bg.color = ( 0, 0, 0 );
    self.fr_hp_bg setshader( "white", self.fr_hp_w + 2, self.fr_hp_h + 2 );
    self.fr_hp_fill = self fr_hud_bar( 1 );
    self.fr_hp_fill.x = self.fr_hp_bg.x + 1;
    self.fr_hp_fill.y = self.fr_hp_bg.y - 1;
    self.fr_hp_fill setshader( "white", self.fr_hp_w, self.fr_hp_h );
    self.fr_hp_disp = 1;
    self.fr_hp_width = -1;
    self.fr_hp_down = 0;

    // Top-left corner, above the timer: shows whenever a game setting isn't the challenge's default,
    // so a screenshot or recording shows at a glance whether the run is on the standard rules.
    // Always visible (the .hud switch doesn't hide it).
    self.fr_mark = self fr_hud_elem( "left", 4, 1.0 );
    self.fr_mark.y = 1;
    self.fr_mark.color = ( 1, 0.42, 0.35 );
    self.fr_mark.hidewheninmenu = 0;
    self thread fr_watermark_watch();

    self thread fr_game_over_restart();
    self fr_hud_layout();
    self thread fr_hud_round_events();
    self thread fr_hud_sph_live();
    self thread fr_hud_split_events();
    self thread fr_hud_tick();

    // Both timers sit at 0:00 until the first round starts (joining mid-game picks them up).
    if ( isdefined( level.fr_game_start ) )
    {
        self.fr_game_timer_running = 1;
        self thread fr_hud_start_timer( self.fr_time_val, level.fr_game_start );
    }

    if ( is_true( level.fr_round_live ) )
        self thread fr_hud_start_timer( self.fr_round_val, level.fr_round_anchor );

    wait 2;
    self thread fr_start_messages();

    level waittill( "end_game" );

    // Game over: only the final game time stays on screen, whatever the HUD settings were, as a third
    // line under the game's own "GAME OVER" (y -130) and "You Survived N Rounds" (y -100), in the
    // scoreboard map name's size, so it sits right above the scoreboard. The rest of the mod's HUD goes.
    secs = 0;

    if ( isdefined( level.fr_game_start ) )
        secs = ( gettime() - level.fr_game_start ) / 1000;

    hide = array( self.fr_round_val, self.fr_sph_val, self.fr_split_val, self.fr_zc_text, self.fr_zc_num, self.fr_vel, self.fr_hp_bg, self.fr_hp_fill, self.fr_mark );

    for ( i = 0; i < hide.size; i++ )
    {
        if ( isdefined( hide[i] ) )
            hide[i].alpha = 0;
    }

    // Hidden first and moved a frame later, so it fades in from nothing along with "GAME OVER"
    // instead of jumping there at full brightness.
    t = self.fr_time_val;
    t.alpha = 0;
    wait 0.05;
    t.alignx = "center";
    t.aligny = "middle";
    t.horzalign = "center";
    t.vertalign = "middle";
    t.x = 0;
    t.y = -70;
    t.font = "default";
    t.fontscale = 1.35;  // the size of the map name on the scoreboard
    t.color = ( 1, 1, 1 );
    t.foreground = 1;
    t.hidewheninmenu = 1;
    t settext( "Game Time: " + fr_format_time( secs ) );
    t fadeovertime( 1 );
    t.alpha = 1;
}

// The start messages: drawn as the mod's own text (the game's messages fade after a fixed 5 seconds)
// at the lower left, where the game's messages show: the challenge and the menu, just above the perk
// icons. Along the bottom of the screen, in the middle, a little smaller and faintly tinted and only on
// the room's defaults: the personal best ("PB: Round 21", fading in 3.5 seconds after) to the left and
// the world record ("WR: Round 23 (names)", a second after that, or once the helper's answered) to the
// right. Held for 9 seconds, then faded out together. Each line is its own text (a text of two lines is
// placed by its first, so its second hangs below where it's put).
fr_start_messages()
{
    self endon( "disconnect" );

    // The records only on the room's defaults (the only games they count for).
    // (Only the world record, in the middle whatever its length: the personal best isn't shown here.)
    pb = "";
    wr_coming = 0;

    if ( !is_true( level.fr_off_default ) && fr_nondefault_text() == "" )
        wr_coming = fr_io_available();

    // Just clear of the perk icons.
    y = -98;
    press = self fr_start_line( self fr_menu_press_text(), y, 1.3, ( 1, 1, 1 ), 0.3 );
    self thread fr_menu_press_watch( press );
    title = self fr_start_line( "^3" + fr_challenge_title(), y - 15, 1.3, ( 1, 1, 1 ), 0.3 );
    lines = array( title, press );
    shown = gettime();

    level waittill_any_or_timeout( 3.5, "end_game" );

    if ( pb != "" )
    {
        // (On its own, in the middle.)
        pb_align = "center";
        pb_x = 0;

        if ( wr_coming )
        {
            pb_align = "right";
            pb_x = -14;
        }

        lines[lines.size] = self fr_start_record( pb, pb_x, pb_align, ( 0.72, 0.9, 0.76 ) );
        level waittill_any_or_timeout( 1, "end_game" );
    }

    if ( wr_coming )
    {
        if ( !isdefined( level.fr_wr_goal ) )
            level waittill_any_or_timeout( 4.5, "fr_wr_goal", "end_game" );

        if ( isdefined( level.fr_wr_goal ) )
        {
            wr_align = "center";
            wr_x = 0;

            if ( pb != "" )
            {
                wr_align = "left";
                wr_x = 14;
            }

            lines[lines.size] = self fr_start_record( fr_wr_line_short(), wr_x, wr_align, ( 1, 0.78, 0.5 ) );
        }
    }

    left = 9 - ( gettime() - shown ) / 1000;

    if ( left > 0.5 )
        level waittill_any_or_timeout( left, "end_game" );

    for ( i = 0; i < lines.size; i++ )
    {
        lines[i] fadeovertime( 1 );
        lines[i].alpha = 0;
    }

    wait 1;

    for ( i = 0; i < lines.size; i++ )
        lines[i] destroy();
}

// The start message's menu button. On a controller the D-pad button that opens the menu runs a vstr
// (bfr_dpad_menu_<way>), not "+smoke", so "[{+smoke}]" read UNBOUND (the user, v1.192): that button is
// named in words, as the downed footer does. The button is worked out as mainlobby.lua's
// CoD.BFR.PadButtons does, from the host's bfr_keybinds.cfg (joiners on its defaults match it).
fr_menu_press_text()
{
    smoke = "Press ^3[{+smoke}]^7 for the First Rooms menu";

    if ( !self gamepadusedlast() )
        return smoke;

    menu = toupper( getdvar( "bfr_menu_button" ) );
    use = toupper( getdvar( "bfr_use_button" ) );

    if ( menu == "" && use != "DPAD_LEFT" )
        menu = "DPAD_LEFT";

    names = [];
    names["DPAD_LEFT"] = "L";
    names["DPAD_RIGHT"] = "R";
    names["DPAD_UP"] = "U";
    names["DPAD_DOWN"] = "D";

    if ( !isdefined( names[menu] ) )
        return smoke;

    // (The game's own D-pad icon, a font icon: ^BBUTTON_LUI_DPAD_<way>^, the user wanted the icon.)
    return "Press ^BBUTTON_LUI_DPAD_" + names[menu] + "^ for the First Rooms menu";
}

// Swaps the line over if the player changes between keyboard and controller while it shows.
fr_menu_press_watch( press )
{
    self endon( "disconnect" );
    last = self fr_menu_press_text();

    for ( i = 0; i < 40; i++ )
    {
        wait 0.25;

        if ( !isdefined( press ) )
            return;

        text = self fr_menu_press_text();

        if ( text != last )
        {
            press settext( text );
            last = text;
        }
    }
}

// One of the start messages' lines, at the lower left (y its bottom edge), fading in.
fr_start_line( text, y, scale, color, fade )
{
    t = newclienthudelem( self );
    t.hidewhenindemo = 1;
    t.archived = 0;  // the menu's pool (the HUD's pool is the fuller one)
    t.alignx = "left";
    t.aligny = "bottom";
    t.horzalign = "user_left";
    t.vertalign = "user_bottom";
    t.x = 6;
    t.y = y;
    t.font = "default";
    t.fontscale = scale;
    t.color = color;
    t.sort = 20;
    t.foreground = 1;
    t.hidewheninmenu = 1;
    t.alpha = 0;
    t settext( text );
    t fadeovertime( fade );
    t.alpha = 1;
    return t;
}

// A record on the start messages' row along the bottom: x from the screen's middle.
fr_start_record( text, x, align, color )
{
    t = self fr_start_line( text, -8, 1.15, color, 0.6 );
    t.alignx = align;
    t.horzalign = "user_center";
    t.x = x;
    return t;
}

// "PB: Round 21", or "" with none yet.
fr_pb_line_short()
{
    best = fr_pb_get();

    if ( !isdefined( best ) )
        return "";

    return "PB: Round " + best;
}

// "WR: Round 23 (Lskiaa, Bledder)", or "WR: none yet".
fr_wr_line_short()
{
    if ( level.fr_wr_goal > 0 )
        return "WR: Round " + level.fr_wr_goal + " (" + level.fr_wr_goal_names + ")";

    return "WR: none yet";
}

// Game over: a small prompt at the bottom of the screen. The host presses Jump (X / Space) to restart
// straight away, keeping the settings applied in the menu (same as the menu's Restart).
fr_game_over_restart()
{
    self endon( "disconnect" );
    level waittill( "end_game" );

    // The menu's panel and rows stay loaded after it's first opened and fill the HUD element pool the
    // prompt uses, so they're removed first (the menu can't be opened after game over anyway).
    wait 0.2;
    self fr_menu_destroy();
    self setblur( 0, 0 );  // (the menu's blur, if the game ended with it open: it would stay on, and show in the film)
    wait 0.3;

    if ( !self fr_is_host() )
    {
        wait_text = self fr_restart_elem( 1.3 );
        wait_text settext( "Waiting for the host to restart" );
        wait_text fadeovertime( 0.5 );
        wait_text.alpha = 0.7;
        return;
    }

    // A button: orange outline, dark fill, the Use button (F / Square) and "Restart" on it.
    w = 150;
    h = 28;
    border = self fr_restart_box( w + 4, h + 4, ( 1, 0.5, 0 ), 98 );
    fill = self fr_restart_box( w, h, ( 0.06, 0.06, 0.07 ), 99 );
    fill.y = border.y - 2;              // inside the 2-unit outline
    label = self fr_restart_elem( 1.4 );
    label.aligny = "middle";
    label.y = fill.y - h / 2;           // centred on the button
    // [{+activate}] is the Use button on any device: F on keyboard, Square / X on controller (the
    // game's own "Hold ... to buy" prompts use it the same way).
    label settext( "[{+activate}] to Restart" );

    border fadeovertime( 0.4 );
    border.alpha = 1;
    fill fadeovertime( 0.4 );
    fill.alpha = 0.85;
    label fadeovertime( 0.4 );
    label.alpha = 1;
    wait 0.4;

    // A fresh press (a button held from before game over doesn't count). The outline pulses gently
    // while it waits.
    while ( self usebuttonpressed() )
        wait 0.05;

    t = 0;

    while ( !self usebuttonpressed() )
    {
        wait 0.05;
        t++;

        if ( t % 16 == 0 )
        {
            border fadeovertime( 0.4 );
            border.alpha = 0.55;
        }
        else if ( t % 16 == 8 )
        {
            border fadeovertime( 0.4 );
            border.alpha = 1;
        }
    }

    // Pressed: the button fills orange.
    border.alpha = 1;
    fill.color = ( 1, 0.5, 0 );
    fill.alpha = 1;
    label settext( "Restarting..." );
    self playlocalsound( "cac_grid_equip_item" );
    setdvar( "fr_keep_settings", "1" );
    setdvar( "fr_force_default", "0" );
    wait 0.2;
    fr_restart_after_game_over();
}

// A game over ends the Theater film, and a map_restart after it leaves the next film almost empty
// (tested), which crashes Theater when it's opened. So this loads the map again instead: about 6 s
// slower, with a clean film. Solo and co-op alike (the user, 2026-11-09: a co-op record needs its film
// too). If the load doesn't happen, it falls back to map_restart.
// A game that won't count for records just fast_restarts (no record, so no film to keep). That leaves
// the film being recorded an empty one, so it's noted (fr_film_stub): the next restart into a game that
// does count loads the map again first (fr_restart_game), or its record would have no film.
// (2026-11-22, tried and taken out at the user's ask: putting everyone in intermission first, which
// saves the film, then a map_restart: whole films, but only ~2 s quicker. A fast_restart after it broke
// every following film.)
fr_restart_after_game_over()
{
    fr_players_note();

    // (Someone left: back to the defaults, in the same zone.)
    if ( is_true( level.fr_player_left ) )
    {
        setdvar( "fr_keep_settings", "0" );
        setdvar( "fr_force_default", "1" );
        setdvar( "fr_reset_zone", "" + fr_zone_for_players() );
    }
    else if ( !fr_next_game_records() )
    {
        setdvar( "fr_film_stub", "1" );
        fr_do_restart( "fast_restart" );
        return;
    }

    fr_reload_map( level.fr_ch );
}

// Loads the challenge's map again (a new Theater film starts). If the load doesn't happen, map_restart.
fr_reload_map( ch )
{
    if ( !isdefined( ch ) )
    {
        fr_do_restart( "map_restart" );
        return;
    }

    setdvar( "fr_film_stub", "0" );
    setdvar( "fr_ok_start", "1" );
    cmdexec( "set g_gametype " + ch.gametype + "; set ui_zm_mapstartlocation " + ch.loc + "; set ui_zm_gamemodegroup " + ch.group + "; map " + ch.map );
    wait 8;
    map_restart( 0 );
}

// Game over prompt pieces: centred, near the bottom of the screen, in the menu's element pool.
fr_restart_box( w, h, color, sort )
{
    e = newclienthudelem( self );
    e.archived = 0;
    e.alignx = "center";
    e.aligny = "bottom";
    e.horzalign = "center";
    e.vertalign = "user_bottom";
    e.x = 0;
    e.y = -44;
    e.color = color;
    e.sort = sort;
    e.foreground = 1;
    e.hidewheninmenu = 0;
    e.hidewhenindemo = 1;  // (not in Theater: it sat over the film's controls at the end)
    e.alpha = 0;
    e setshader( "white", w, h );
    return e;
}

fr_restart_elem( scale )
{
    e = newclienthudelem( self );
    e.archived = 0;
    e.alignx = "center";
    e.aligny = "bottom";
    e.horzalign = "center";
    e.vertalign = "user_bottom";
    e.x = 0;
    e.y = -48;
    e.font = "default";
    e.fontscale = scale;
    e.color = ( 1, 1, 1 );
    e.sort = 100;
    e.foreground = 1;
    e.hidewheninmenu = 0;
    e.hidewhenindemo = 1;  // (not in Theater, as the button's boxes)
    e.alpha = 0;
    return e;
}

fr_watermark_watch()
{
    self endon( "disconnect" );
    level endon( "end_game" );

    for ( ;; )
    {
        text = fr_nondefault_text();

        if ( text == "" )
            self.fr_mark.alpha = 0;
        else
        {
            self.fr_mark settext( text );
            self.fr_mark.alpha = 0.85;
        }

        level waittill( "fr_settings_changed" );
    }
}

// The settings in effect right now that differ from the challenge's defaults ("" if none). Start
// round and magic are what this game started with; walkers, speed and power-ups are live.
fr_nondefault_text()
{
    ch = level.fr_ch;
    d = ch.defaults;
    parts = [];

    default_round = d["round"];

    if ( default_round < 0 )
        default_round = fr_auto_round();

    if ( is_true( level.fr_bad_start_kept ) )
        parts[parts.size] = "Console restart";

    // (A start round by player count is the default it was worked out to be, even after someone leaves.)
    if ( level.fr_loaded_round != default_round && !level.fr_round_auto )
        parts[parts.size] = "Round " + level.fr_loaded_round;

    if ( level.fr_walkers_on != fr_zone_default( ch, level.fr_zone, "walkers" ) )
        parts[parts.size] = "Walkers " + fr_on_off( level.fr_walkers_on );

    if ( level.fr_health != fr_zone_default( ch, level.fr_zone, "health" ) )
        parts[parts.size] = fr_hits( level.fr_health );

    if ( level.fr_speed != d["speed"] )
        parts[parts.size] = level.fr_speed_marks[level.fr_speed];

    if ( level.fr_loaded_magic != d["magic"] )
        parts[parts.size] = "Magic " + fr_on_off( level.fr_loaded_magic );

    // Cheats on at any point this game (sv_cheats, from the console): no records.
    if ( getdvar( "sv_cheats" ) == "1" )
        level.fr_cheats_used = 1;

    if ( is_true( level.fr_cheats_used ) )
        parts[parts.size] = "Cheats";

    if ( isdefined( d["power"] ) && level.fr_loaded_power != d["power"] )
    {
        label = "Power";

        if ( isdefined( ch.power_label ) )
            label = ch.power_label;

        parts[parts.size] = label + " " + fr_on_off( level.fr_loaded_power );
    }

    text = "";

    for ( i = 0; i < parts.size; i++ )
    {
        if ( i > 0 )
            text = text + ", ";

        text = text + parts[i];
    }

    return text;
}

fr_on_off( on )
{
    if ( on )
        return "ON";

    return "OFF";
}

// Stacks the visible top-left lines from the very top, so nothing leaves a gap.
fr_hud_layout()
{
    if ( !isdefined( self.fr_time_val ) )
        return;

    y = level.fr_hud_top;
    fr_hud_show( self.fr_time_val, self fr_on( self.fr_show_timer ), y );
    fr_hud_show( self.fr_round_val, self fr_on( self.fr_show_timer ), y + 14 );

    if ( self fr_on( self.fr_show_timer ) )
        y = y + 28;

    sph_on = self fr_on( self.fr_show_sph ) && self.fr_sph_visible;
    fr_hud_show( self.fr_sph_val, sph_on, y );

    if ( sph_on )
        y = y + 13;

    fr_hud_show( self.fr_split_val, self fr_on( self.fr_show_splits ) && self.fr_split_visible, y );

    fr_hud_show( self.fr_zc_text, self fr_on( self.fr_show_zombies ), level.fr_hud_top - level.fr_zc_lift );
    fr_hud_show( self.fr_zc_num, self fr_on( self.fr_show_zombies ), level.fr_hud_top - level.fr_zc_lift );

    if ( self fr_on( self.fr_show_velocity ) )
        self.fr_vel.alpha = 0.9;
    else
        self.fr_vel.alpha = 0;

    if ( self fr_on( self.fr_show_health ) )
    {
        self.fr_hp_bg.alpha = 0.55;
        self.fr_hp_fill.alpha = 0.95;
    }
    else
    {
        self.fr_hp_bg.alpha = 0;
        self.fr_hp_fill.alpha = 0;
    }
}

fr_hud_show( elem, on, y )
{
    elem.y = y;

    if ( on )
        elem.alpha = 1;
    else
        elem.alpha = 0;
}

// SPH, live: once a second during a round, the round's time so far over the hordes (24 zombies) killed
// so far, from a quarter of a horde (6) on; before that, and between rounds, the last round's final
// SPH (fr_hud_round_events). Not in rounds without a zombie count (dogs, leapers).
fr_hud_sph_live()
{
    self endon( "disconnect" );
    level endon( "end_game" );

    for ( ;; )
    {
        wait 1;

        if ( !is_true( level.fr_round_live ) || !isdefined( level.fr_round_zombies ) || level.fr_round_zombies <= 0 )
            continue;

        killed = level.fr_round_zombies - ( level.zombie_total + get_current_zombie_count() );

        if ( killed < 6 )
            continue;

        secs = ( gettime() - level.fr_round_start ) / 1000;
        sph = int( ( secs / ( killed / 24.0 ) ) * 10 + 0.5 ) / 10.0;
        self.fr_sph_val setvalue( sph );

        if ( !self.fr_sph_visible )
        {
            self.fr_sph_visible = 1;
            self fr_hud_layout();
        }
    }
}

// Round timer restarts each round (in step with the game timer), stops on the round's final
// time and flashes when the round ends; the round's final SPH shows under it.
fr_hud_round_events()
{
    self endon( "disconnect" );
    level endon( "end_game" );

    for ( ;; )
    {
        msg = level waittill_any_return( "fr_round_begin", "fr_round_done" );

        if ( msg == "fr_round_begin" )
        {
            if ( !self.fr_game_timer_running )
            {
                self.fr_game_timer_running = 1;
                self thread fr_hud_start_timer( self.fr_time_val, level.fr_game_start );
            }

            // (SPH stays on the last round's until this round's is live: fr_hud_sph_live.)
            self fr_hud_layout();
            self fr_hud_start_timer( self.fr_round_val, level.fr_round_anchor );
        }
        else
        {
            self.fr_round_val settext( fr_format_time( level.fr_last_round_secs ) );
            self thread fr_hud_flash_round();

            if ( isdefined( level.fr_last_round_sph ) )
            {
                self.fr_sph_val setvalue( level.fr_last_round_sph );
                self.fr_sph_visible = 1;
            }

            self fr_hud_layout();
        }
    }
}

// Split line: "R30  1:02:13  -0:12", green when faster than your best, red when slower (just the time
// off the challenge's defaults).
fr_hud_split_events()
{
    self endon( "disconnect" );
    level endon( "end_game" );

    for ( ;; )
    {
        level waittill( "fr_split" );
        self notify( "fr_split_shown" );

        text = "R" + level.fr_split_round + "  " + fr_format_time( level.fr_split_ms / 1000 );
        color = ( 1, 1, 1 );

        if ( isdefined( level.fr_split_delta ) )
        {
            delta = level.fr_split_delta;

            if ( delta < 0 )
            {
                text = text + "  -" + fr_format_time( ( 0 - delta ) / 1000 );
                color = ( 0.35, 0.9, 0.45 );
            }
            else if ( delta > 0 )
            {
                text = text + "  +" + fr_format_time( delta / 1000 );
                color = ( 1, 0.35, 0.3 );
            }
            else
                text = text + "  +0:00";
        }

        self.fr_split_val settext( text );
        self.fr_split_val.color = color;
        self.fr_split_visible = 1;
        self fr_hud_layout();
        self thread fr_hud_split_hide();
    }
}

fr_hud_split_hide()
{
    self endon( "disconnect" );
    self endon( "fr_split_shown" );

    wait 12;
    self.fr_split_val fadeovertime( 1 );
    self.fr_split_val.alpha = 0;
    wait 1;
    self.fr_split_visible = 0;
    self fr_hud_layout();
}

// When a round ends the round time slowly pulses gold for about 7 seconds, then settles to white.
fr_hud_flash_round()
{
    self endon( "disconnect" );
    self notify( "fr_flash_round" );
    self endon( "fr_flash_round" );

    elem = self.fr_round_val;
    gold = ( 1, 0.78, 0.3 );
    white = ( 1, 1, 1 );

    // Let the frozen time draw first so the fade isn't swallowed by the text change.
    wait 0.1;

    for ( i = 0; i < 5; i++ )
    {
        if ( !self fr_on( self.fr_show_timer ) )
            break;

        elem fadeovertime( 0.6 );
        elem.color = gold;
        elem.alpha = 0.3;
        wait 0.6;

        if ( !self fr_on( self.fr_show_timer ) )
            break;

        elem fadeovertime( 0.6 );
        elem.color = gold;
        elem.alpha = 1;
        wait 0.8;
    }

    elem fadeovertime( 0.6 );
    elem.color = white;

    if ( self fr_on( self.fr_show_timer ) )
        elem.alpha = 1;
    else
        elem.alpha = 0;
}

// Starts a counting timer that shows whole seconds since anchor_ms and flips its seconds at
// exactly the same moment as every other timer using the same clock. HUD timers drop fractions
// of a second, so instead of passing a fraction we hold the current value until the next whole
// second and start the timer right on it. (Server frames are 50 ms, so this lands exactly.)
fr_hud_start_timer( elem, anchor_ms )
{
    self endon( "disconnect" );
    level endon( "end_game" );

    elapsed = gettime() - anchor_ms;

    if ( elapsed < 0 )
        elapsed = 0;

    remainder = elapsed % 1000;

    if ( remainder != 0 )
    {
        elem settext( fr_format_time( int( elapsed / 1000 ) ) );
        wait ( 1000 - remainder ) / 1000;
        elapsed = gettime() - anchor_ms;
    }

    elem settimerup( int( ( elapsed + 500 ) / 1000 ) );
}

// Live numbers. setvalue() doesn't use up string slots, so updating it often is safe.
fr_hud_tick()
{
    self endon( "disconnect" );
    level endon( "end_game" );

    speed_band = -1;

    for ( i = 0; ; i++ )
    {
        if ( self fr_on( self.fr_show_velocity ) )
        {
            v = self getvelocity();
            speed = int( length( ( v[0], v[1], 0 ) ) );
            self.fr_vel setvalue( speed );

            // Walk speed is g_speed; sprint is walk x player_sprintSpeedScale.
            walk = getdvarfloat( "g_speed" );
            sprint_scale = getdvarfloat( "player_sprintSpeedScale" );

            if ( walk <= 0 )
                walk = 190;

            if ( sprint_scale <= 1 )
                sprint_scale = 1.5;

            band = 0;

            if ( speed > walk + 10 )
                band = 1;

            if ( speed > walk * sprint_scale + 10 )
                band = 2;

            if ( band != speed_band )
            {
                speed_band = band;

                if ( band == 0 )
                    self.fr_vel.color = ( 1, 0.35, 0.3 );    // walking: red
                else if ( band == 1 )
                    self.fr_vel.color = ( 1, 0.62, 0.2 );    // sprinting: orange
                else
                    self.fr_vel.color = ( 0.35, 0.9, 0.45 ); // faster than sprint: green
            }
        }

        if ( self fr_on( self.fr_show_zombies ) && i % 2 == 0 )
            self.fr_zc_num setvalue( get_current_zombie_count() + level.zombie_total );

        if ( self fr_on( self.fr_show_health ) )
            self fr_hud_health_update();

        wait 0.05;
    }
}

// Health bar colour = how many more zombie hits it takes to go down (a zombie hit is 50):
//   red = 1 (red-screen), orange = 2, yellow = 3, green = 4 or more.
// Damage drops the bar instantly; regeneration fills it smoothly. When downed the bar turns
// full red and drains with the bleed-out timer.
fr_hud_health_update()
{
    down = self maps\mp\zombies\_zm_laststand::player_is_in_laststand();

    if ( down )
    {
        if ( !self.fr_hp_down )
        {
            self.fr_hp_down = 1;
            self.fr_hp_disp = 1;
            self.fr_hp_fill.color = ( 1, 0.25, 0.22 );
        }

        total = getdvarfloat( "player_lastStandBleedoutTime" );

        if ( total <= 0 )
            total = 45;

        target = 1;

        if ( isdefined( self.bleedout_time ) )
            target = self.bleedout_time / total;

        // The game counts bleed-out down once a second; ease between the steps.
        self.fr_hp_disp = self.fr_hp_disp + ( target - self.fr_hp_disp ) * 0.06;
    }
    else
    {
        self.fr_hp_down = 0;
        hp = self.health;

        if ( self.sessionstate != "playing" )
            hp = 0;

        max_hp = self.maxhealth;

        if ( !isdefined( max_hp ) || max_hp <= 0 )
            max_hp = 100;

        target = hp / max_hp;

        if ( target > 1 )
            target = 1;

        if ( target < self.fr_hp_disp )
            self.fr_hp_disp = target;  // damage: drop straight away
        else
        {
            self.fr_hp_disp = self.fr_hp_disp + ( target - self.fr_hp_disp ) * 0.25;

            if ( target - self.fr_hp_disp < 0.01 )
                self.fr_hp_disp = target;
        }

        hits = int( ( hp + 49 ) / 50 );

        if ( hits <= 1 )
            self.fr_hp_fill.color = ( 1, 0.25, 0.22 );   // red
        else if ( hits == 2 )
            self.fr_hp_fill.color = ( 1, 0.58, 0.18 );   // orange
        else if ( hits == 3 )
            self.fr_hp_fill.color = ( 1, 0.88, 0.25 );   // yellow
        else
            self.fr_hp_fill.color = ( 0.35, 0.9, 0.45 ); // green
    }

    width = int( self.fr_hp_w * self.fr_hp_disp + 0.5 );

    if ( width < 1 )
        width = 1;

    if ( width != self.fr_hp_width )
    {
        self.fr_hp_width = width;
        self.fr_hp_fill setshader( "white", width, self.fr_hp_h );
    }
}

// Health bar pieces, anchored to the bottom-right (same safe area as the ammo counter).
fr_hud_bar( sort )
{
    h = newclienthudelem( self );
    h.hidewhenindemo = 1;
    h.alignx = "left";
    h.aligny = "bottom";
    h.horzalign = "user_right";
    h.vertalign = "user_bottom";
    // Under the ammo count, centred on it, above where the grenade icons go.
    h.x = -140;
    h.y = -25;
    h.alpha = 0;
    h.sort = sort;
    h.foreground = 1;
    h.hidewheninmenu = 1;
    return h;
}

// ------------------------------------------------------------------
//  Chat commands
// ------------------------------------------------------------------

fr_hud_chat()
{
    level endon( "end_game" );

    for ( ;; )
    {
        level waittill( "say", message, player );

        if ( !isdefined( player ) || !isplayer( player ) || !isdefined( player.fr_time_val ) || !isdefined( message ) )
            continue;

        cmd = fr_chat_command( message );

        if ( !isdefined( cmd ) )
            continue;

        switch ( cmd )
        {
            case "t":
            case "timer":
                player.fr_show_timer = !player.fr_show_timer;
                player fr_hud_toggled( "fr_hud_timer", "Timer", player.fr_show_timer );
                break;
            case "s":
            case "sph":
                player.fr_show_sph = !player.fr_show_sph;
                player fr_hud_toggled( "fr_hud_sph", "SPH", player.fr_show_sph );
                break;
            case "sp":
            case "split":
            case "splits":
                player.fr_show_splits = !player.fr_show_splits;
                player fr_hud_toggled( "fr_hud_splits", "Round Splits", player.fr_show_splits );
                break;
            case "z":
            case "zm":
            case "zombies":
                player.fr_show_zombies = !player.fr_show_zombies;
                player fr_hud_toggled( "fr_hud_zombies", "Zombies remaining", player.fr_show_zombies );
                break;
            case "v":
            case "vel":
            case "velocity":
                player.fr_show_velocity = !player.fr_show_velocity;
                player fr_hud_toggled( "fr_hud_velocity", "Velocity", player.fr_show_velocity );
                break;
            case "hp":
            case "health":
                player.fr_show_health = !player.fr_show_health;
                player fr_hud_toggled( "fr_hud_health", "Health bar", player.fr_show_health );
                break;
            case "hud":
                player.fr_hud_all = !player.fr_hud_all;
                player fr_hud_toggled( "fr_hud_all", "HUD", player.fr_hud_all );
                break;
            case "ch":
            case "xh":
            case "crosshair":
                player.fr_show_crosshair = !player.fr_show_crosshair;
                player fr_apply_crosshair();
                player fr_hud_toggled( "fr_hud_crosshair", "Crosshair", player.fr_show_crosshair );
                break;
            case "fps":
                player.fr_show_fps = !player.fr_show_fps;
                player fr_apply_fps();
                player fr_hud_toggled( "fr_hud_fps", "FPS counter", player.fr_show_fps );
                break;
            default:
                break;
        }
    }
}

// ------------------------------------------------------------------
//  HUD toggles in the menu (the same switches as the chat commands)
// ------------------------------------------------------------------

fr_hud_menu_register()
{
    level.fr_hud_items = [];
    level.fr_hud_keys = [];
    fr_hud_menu_add( "hud_timer", "Timer", "Game and round time, top-left.", "fr_hud_timer" );
    fr_hud_menu_add( "hud_zombies", "Zombies Left", "Zombies remaining, top-right.", "fr_hud_zombies" );
    fr_hud_menu_add( "hud_velocity", "Velocity", "Movement speed, bottom of the screen.", "fr_hud_velocity" );
    fr_hud_menu_add( "hud_health", "Health Bar", "Health bar under the ammo counter.", "fr_hud_health" );
    fr_hud_menu_add( "hud_sph", "SPH", "Seconds per horde of 24, live.", "fr_hud_sph" );
    fr_hud_menu_add( "hud_splits", "Round Splits", "Your time vs your best as each round starts.", "fr_hud_splits" );
    fr_hud_menu_add( "hud_all", "Enable HUD", "Shows or hides all of the above at once.", "fr_hud_all" );
    fr_hud_menu_add( "hud_crosshair", "Crosshair", "The game's own crosshair.", "fr_hud_crosshair" );
    fr_hud_menu_add( "hud_fps", "FPS Counter", "The game's own FPS counter.", "fr_hud_fps" );
}

fr_hud_menu_add( key, label, desc, dvar )
{
    h = spawnstruct();
    h.key = key;
    h.label = label;
    h.desc = desc;
    h.dvar = dvar;
    level.fr_hud_items[key] = h;
    level.fr_hud_keys[level.fr_hud_keys.size] = key;
}

fr_hud_menu_value( key )
{
    switch ( key )
    {
        case "hud_timer":
            return is_true( self.fr_show_timer );
        case "hud_sph":
            return is_true( self.fr_show_sph );
        case "hud_splits":
            return is_true( self.fr_show_splits );
        case "hud_zombies":
            return is_true( self.fr_show_zombies );
        case "hud_velocity":
            return is_true( self.fr_show_velocity );
        case "hud_health":
            return is_true( self.fr_show_health );
        case "hud_crosshair":
            return is_true( self.fr_show_crosshair );
        case "hud_fps":
            return is_true( self.fr_show_fps );
        default:
            return is_true( self.fr_hud_all );
    }
}

fr_hud_menu_toggle( key )
{
    if ( !isdefined( self.fr_time_val ) )
        return;

    on = !self fr_hud_menu_value( key );

    switch ( key )
    {
        case "hud_timer":
            self.fr_show_timer = on;
            break;
        case "hud_sph":
            self.fr_show_sph = on;
            break;
        case "hud_splits":
            self.fr_show_splits = on;
            break;
        case "hud_zombies":
            self.fr_show_zombies = on;
            break;
        case "hud_velocity":
            self.fr_show_velocity = on;
            break;
        case "hud_health":
            self.fr_show_health = on;
            break;
        case "hud_crosshair":
            self.fr_show_crosshair = on;
            self fr_apply_crosshair();
            break;
        case "hud_fps":
            self.fr_show_fps = on;
            self fr_apply_fps();
            break;
        default:
            self.fr_hud_all = on;
            break;
    }

    self fr_hud_apply( level.fr_hud_items[key].dvar, on );
}

// The game's own FPS counter, on or off for this player (cg_drawFPS, sent the same way as the crosshair).
fr_apply_fps()
{
    value = "0";

    if ( is_true( self.fr_show_fps ) )
        value = "1";

    self setclientdvar( "cg_drawFPS", value );

    if ( self fr_is_host() )
        setdvar( "cg_drawFPS", value );
}

// The game's own crosshair, on or off for this player. cg_drawCrosshair is sent to the player's game
// by the server (as cg_fov is), which doesn't need cheats on; the host's is set directly too.
fr_apply_crosshair()
{
    value = "0";

    if ( !isdefined( self.fr_show_crosshair ) || self.fr_show_crosshair )
        value = "1";

    self setclientdvar( "cg_drawCrosshair", value );

    if ( self fr_is_host() )
        setdvar( "cg_drawCrosshair", value );
}

// The crosshair comes back when the game ends, so it isn't left off in other games.
fr_crosshair_back_at_end()
{
    self endon( "disconnect" );
    level waittill( "end_game" );
    self setclientdvar( "cg_drawCrosshair", "1" );

    if ( self fr_is_host() )
        setdvar( "cg_drawCrosshair", "1" );
}

// ".t" -> "t". Commands start with "." ("/" is accepted too, in case it ever gets through).
fr_chat_command( message )
{
    if ( !isdefined( message ) )
        return undefined;

    words = strtok( tolower( message ), " " );

    if ( words.size == 0 )
        return undefined;

    word = words[0];

    if ( word.size < 2 )
        return undefined;

    first = getsubstr( word, 0, 1 );

    if ( first != "/" && first != "." )
        return undefined;

    return getsubstr( word, 1 );
}

// Applies a toggle, confirms it, and (for the host) remembers it through fast restarts this session.
fr_hud_toggled( dvar, name, on )
{
    self fr_hud_apply( dvar, on );

    if ( on )
        self iprintln( name + " ^2ON" );
    else
        self iprintln( name + " ^1OFF" );
}

fr_hud_apply( dvar, on )
{
    self fr_hud_layout();

    if ( on )
        setdvar( self fr_hud_dvar( dvar ), "1" );
    else
        setdvar( self fr_hud_dvar( dvar ), "0" );
}

// Where a player's HUD switch is kept: the host's in its own name (as before), everyone else's by their
// id, so one player's switches never turn up on another's screen after a restart (beta 1.1).
fr_hud_dvar( dvar )
{
    if ( self fr_is_host() )
        return dvar;

    return dvar + "_" + self getguid();
}

// A HUD element shows only when its own toggle and the .hud master switch are both on.
fr_on( on_flag )
{
    return self.fr_hud_all && on_flag;
}

fr_hud_pref( dvar, default_value )
{
    d = getdvar( self fr_hud_dvar( dvar ) );

    if ( d == "1" )
        return 1;

    if ( d == "0" )
        return 0;

    return default_value;
}

// side "left" or "right": text is anchored by that edge at x (0-640 across the whole screen).
fr_hud_elem( side, x, scale )
{
    h = newclienthudelem( self );
    h.hidewhenindemo = 1;
    h.alignx = side;
    h.aligny = "top";
    // "fullscreen" ignores the safe-area margin, so text sits right at the screen edges.
    h.horzalign = "fullscreen";
    h.vertalign = "fullscreen";
    h.x = x;
    h.y = 2;
    h.font = "default";
    h.fontscale = scale;
    h.color = ( 1, 1, 1 );
    h.alpha = 0;
    h.hidewheninmenu = 1;
    return h;
}

// 75 -> "1:15", 3725 -> "1:02:05"
fr_format_time( secs )
{
    secs = int( secs );
    h = int( secs / 3600 );
    m = int( ( secs % 3600 ) / 60 );
    s = secs % 60;
    str = "";

    if ( h > 0 )
    {
        str = h + ":";

        if ( m < 10 )
            str = str + "0";
    }

    str = str + m + ":";

    if ( s < 10 )
        str = str + "0";

    return str + s;
}

// ==================================================================
//  FIRST ROOMS MENU (every player)
//    The host gets the challenge and game settings; every player gets HUD.
//    Open: the tactical grenade button (standing or downed), or type .menu / .m in chat.
//    Controller: d-pad up / down scroll, left / right change, X (Jump) select, O (Stance) back.
//    Keyboard:   right / left click scroll up / down, Space (or lethal) selects / next value,
//                tactical steps a setting back, melee goes back. All of it works while downed.
//    (Movement keys and the left stick both work; the footer shows whichever you used last.)
// ==================================================================

fr_menu_watch()
{
    self endon( "disconnect" );
    level endon( "end_game" );
    flag_wait( "initial_blackscreen_passed" );

    // The tactical grenade button opens it (first-room challenges never use a tactical), and on a
    // controller the D-pad button set for it (fr_menu_dpad_set: the tactical's command while it's shut).
    // Works standing, crouched, prone or downed.
    self fr_menu_dpad_set( 0 );
    was_down = 1;

    for ( ;; )
    {
        wait 0.05;

        down = self secondaryoffhandbuttonpressed();
        pressed = down && !was_down;
        was_down = down;

        if ( !pressed || is_true( self.fr_menu_open ) )
            continue;

        if ( is_true( level.fr_setup_mode ) || self.sessionstate != "playing" )
            continue;

        self fr_menu_open();

        while ( is_true( self.fr_menu_open ) )
            wait 0.05;

        was_down = 1;
    }
}

// ".menu" (or ".m") in chat opens the menu, standing or downed, on any map.
fr_menu_chat()
{
    level endon( "end_game" );

    for ( ;; )
    {
        level waittill( "say", message, player );

        if ( !isdefined( player ) || !isplayer( player ) )
            continue;

        cmd = fr_chat_command( message );

        if ( !isdefined( cmd ) || ( cmd != "menu" && cmd != "m" ) )
            continue;

        if ( is_true( player.fr_menu_open ) || is_true( level.fr_setup_mode ) || player.sessionstate != "playing" )
            continue;

        if ( !flag( "initial_blackscreen_passed" ) )
            continue;

        player thread fr_menu_open();
    }
}

fr_menu_open()
{
    self.fr_menu_open = 1;
    self fr_menu_dpad_set( is_true( self.fr_dpad_on ) );  // (the menu's D-pad button is its own way in here)

    // (The number on the Juggernog icon stays up unless the page needs its room: fr_menu_jug_fit.)
    self fr_menu_create();
    self.fr_menu_stack = [];
    self fr_menu_lock( 1 );
    self playlocalsound( "cac_enter_cac" );
    self fr_menu_show( "main", 0, 1 );
    self fr_menu_keys_hook();
    self.fr_wheel_pending = [];
    self.fr_dpad_taps = [];
    self thread fr_menu_input();
    self thread fr_menu_end_watch();
}

// Everything is done before the notify: the notify ends the thread that called this.
fr_menu_close()
{
    if ( !is_true( self.fr_menu_open ) )
        return;

    self.fr_menu_open = 0;
    self fr_menu_dpad_set( 0 );
    elems = self fr_menu_all_elems();

    for ( i = 0; i < elems.size; i++ )
    {
        elems[i] fadeovertime( 0.1 );
        elems[i].alpha = 0;
    }

    self fr_menu_lock( 0 );
    self playlocalsound( "uin_main_exit" );

    // Closing with a game settings change that isn't in use yet (and not restarting now).
    if ( self fr_is_host() && fr_restart_pending() && !is_true( self.fr_menu_leaving ) )
        self iprintln( "Restart the game to use the new settings" );

    self.fr_menu_leaving = 0;

    self fr_jug_label_restore();
    self notify( "fr_menu_closed" );
}

// The Juggernog number back up, if a menu page with no room for it took it down (and the health set
// still has it).
fr_jug_label_restore()
{
    if ( !is_true( self.fr_jug_label_wanted ) )
        return;

    self.fr_jug_label_wanted = undefined;

    if ( level.fr_health == 150 || level.fr_health == 200 || level.fr_health == 340 )
        self fr_jug_label_show();
}

fr_menu_end_watch()
{
    self endon( "disconnect" );
    self endon( "fr_menu_closed" );
    level waittill( "end_game" );
    self fr_menu_close();
}

// While the menu is up you stay where you are (you can still look around) and can't shoot,
// throw or jump, so the menu buttons only do menu things.
fr_menu_lock( on )
{
    if ( on )
    {
        downed = self maps\mp\zombies\_zm_laststand::player_is_in_laststand();

        // Stand up out of prone (not possible while downed), then no crouching or going prone
        // from the menu buttons. While downed the game handles stance itself.
        // Not on Mob of the Dead: dying there goes to afterlife, whose script takes standing away
        // itself for a moment (the fake death, then the ghost can only stand). With crouch and prone
        // switched off here as well, in either order, no stance is left and the game stops with "All
        // stances disallowed for player". So on Mob the menu leaves stance alone (the back button may
        // crouch you).
        self.fr_menu_stance_locked = !downed && !( isdefined( level.fr_mapkey ) && level.fr_mapkey == "prison" );

        if ( self.fr_menu_stance_locked )
        {
            self setstance( "stand" );
            self allowcrouch( 0 );
            self allowprone( 0 );
        }

        // Held in place (movement speed 0), no jumping, sprinting, shooting or throwing.
        self setmovespeedscale( 0 );
        self allowjump( 0 );
        self allowsprint( 0 );
        self disableweapons();
        self disableoffhandweapons();
        self setblur( 4, 0.2 );
        self setclientuivisibilityflag( "hud_visible", 0 );
        return;
    }

    if ( is_true( self.fr_menu_stance_locked ) )
    {
        self allowcrouch( 1 );
        self allowprone( 1 );
    }

    self.fr_menu_stance_locked = 0;
    self setmovespeedscale( 1 );
    self allowsprint( 1 );

    // While downed the game keeps jumping off itself (and turns it back on after the revive).
    if ( !self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
        self allowjump( 1 );

    self enableweapons();
    self enableoffhandweapons();
    self setblur( 0, 0.2 );
    self setclientuivisibilityflag( "hud_visible", 1 );
}

// ------------------------------------------------------------------
//  Input
// ------------------------------------------------------------------

fr_menu_input()
{
    self endon( "disconnect" );
    self endon( "fr_menu_closed" );

    // Anything already held when the menu opened (like the melee that opened it) waits for a release.
    self.fr_btn_t = [];
    b = self fr_menu_buttons();
    names = getarraykeys( b );

    for ( i = 0; i < names.size; i++ )
    {
        if ( b[names[i]] )
            self.fr_btn_t[names[i]] = gettime() + 100000;
    }

    restart_armed = !b["restart"];
    restart_since = undefined;

    for ( ;; )
    {
        wait 0.05;

        // Stays open while downed; closes if you bleed out or die.
        if ( self.sessionstate != "playing" )
        {
            self fr_menu_close();
            return;
        }

        // Went down with the menu open: give stance back to the game (it puts you prone).
        if ( is_true( self.fr_menu_stance_locked ) && self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
        {
            self allowcrouch( 1 );
            self allowprone( 1 );
            self.fr_menu_stance_locked = 0;
        }

        self fr_menu_footer();
        self fr_menu_dpad_update();
        b = self fr_menu_buttons();

        // The scroll wheel's turns since the last look.
        turns = self.fr_wheel_pending;
        self.fr_wheel_pending = [];

        for ( i = 0; i < turns.size; i++ )
            self fr_menu_scroll( turns[i] );

        // The D-pad's presses while downed (fr_menu_dpad_set).
        taps = self.fr_dpad_taps;
        self.fr_dpad_taps = [];

        for ( i = 0; i < taps.size; i++ )
        {
            switch ( taps[i] )
            {
                case "+forward":
                    self fr_menu_scroll( -1 );
                    break;
                case "+back":
                    self fr_menu_scroll( 1 );
                    break;
                case "+moveleft":
                    self fr_menu_adjust( -1 );
                    break;
                case "+moveright":
                    self fr_menu_adjust( 1 );
                    break;
            }
        }

        if ( self fr_btn( "up", b["up"], 1 ) )
            self fr_menu_scroll( -1 );
        else if ( self fr_btn( "down", b["down"], 1 ) )
            self fr_menu_scroll( 1 );

        if ( self fr_btn( "left", b["left"], 1 ) )
            self fr_menu_adjust( -1 );
        else if ( self fr_btn( "right", b["right"], 1 ) )
            self fr_menu_adjust( 1 );

        if ( self fr_btn( "select", b["select"], 0 ) )
            self fr_menu_select();
        else if ( self fr_btn( "back", b["back"], 0 ) )
            self fr_menu_back();

        // Restart: Use held for half a second, so a stray press doesn't restart the game. The line
        // turns orange while it's held. A Use already down when the menu opened waits for a release.
        if ( !b["restart"] )
        {
            restart_armed = 1;

            if ( isdefined( restart_since ) )
                self.fr_menu_restart.color = ( 1, 1, 1 );

            restart_since = undefined;
        }
        else if ( restart_armed && self fr_menu_can_restart() )
        {
            if ( !isdefined( restart_since ) )
            {
                restart_since = gettime();
                self.fr_menu_restart.color = ( 1, 0.5, 0 );
            }
            else if ( gettime() - restart_since >= 500 )
            {
                self fr_menu_action( "restart" );
                return;
            }
        }
    }
}

// The host restarts from any page with Use (the footer says so): no Restart row, so the main menu
// stays inside the HUD element pool (fr_menu_create).
fr_menu_can_restart()
{
    return self fr_is_host() && isdefined( level.fr_ch );
}

// Photo mode, for screenshots: "set fr_photo 1" in the console. A straight picture: the game's HUD off
// (hud_visible, as the menu does: cg_draw2D doesn't reach the zombies HUD), the mod's own lines off (its
// master switch), no crosshair, and the gun lowered out of sight. Zombies ignore you (the game's own
// ignoreme: "notarget" doesn't reach zombie scripts) and nothing hurts you. With sv_cheats and noclip
// you can fly round them. No records that game. "set fr_photo 0" puts it all back.
fr_photo_watch()
{
    level endon( "end_game" );
    level thread fr_photo_oob_hook();

    for ( ;; )
    {
        wait 0.5;
        want = getdvar( "fr_photo" ) == "1";

        if ( want )
            level.fr_off_default = 1;

        // Each player as they're there (it can be on from before a restart, ahead of anyone loading in).
        players = get_players();

        for ( i = 0; i < players.size; i++ )
        {
            p = players[i];

            if ( p.sessionstate != "playing" )
                continue;

            // (Again every time: the game turns its HUD back on now and then.)
            if ( want && !is_true( p.fr_menu_open ) )
                p setclientuivisibilityflag( "hud_visible", 0 );

            // Zombies ignoring you and nothing hurting you, again every time too: after a restart the
            // game's own start (its invulnerable black screen) turns both off once you're already in.
            if ( want && is_true( p.fr_photo_on ) )
            {
                p enableinvulnerability();

                if ( !is_true( p.ignoreme ) )
                {
                    p.ignoreme = 1;
                    fr_zombies_retarget( p );
                }
            }

            if ( is_true( p.fr_photo_on ) == want )
                continue;

            p.fr_photo_on = want;
            p.ignoreme = want;
            p setclientdvar( "cg_drawCrosshair", "" + !want );

            if ( want )
            {
                p enableinvulnerability();
                fr_zombies_retarget( p );
                p disableweapons();
                p.fr_photo_hud = p.fr_hud_all;
                p.fr_hud_all = 0;
            }
            else
            {
                p disableinvulnerability();
                p enableweapons();
                p setclientuivisibilityflag( "hud_visible", 1 );

                if ( isdefined( p.fr_photo_hud ) )
                    p.fr_hud_all = p.fr_photo_hud;

                p fr_apply_crosshair();
            }

            if ( isdefined( p.fr_time_val ) )
                p fr_hud_layout();
        }
    }
}

// The game's message on buying claymores says how to equip them: not needed (the HUD shows the button),
// and it reads UNBOUND with the mod's D-pad binds (fr_menu_dpad_set). "Already have them" stays.
fr_claymore_hint( string )
{
    self endon( "death" );
    self endon( "disconnect" );

    if ( string == "claymore_purchased" )
        return;

    maps\mp\zombies\_zm_equipment::show_equipment_hint_text( &"ZOMBIE_CLAYMORE_ALREADY_PURCHASED" );
}

fr_menu_buttons()
{
    // The standard mod-menu layout, using buttons every player has bound. All of them work at all
    // times, whatever you're playing on, and the keyboard set also works while downed (the game
    // blocks jumping and stance then, but fire, aim, grenades and melee still come through):
    //   scroll:   the d-pad, W / S, the mouse wheel, or on a controller Aim (up) / Fire (down) - L2 / R2
    //   change:   A / D, or d-pad left / right
    //   (the d-pad while downed comes through fr_menu_dpad_set)
    //   select:   left click, Jump (Space, X), or Lethal grenade; on a setting it steps to the next value
    //   previous: Tactical grenade steps a setting back (d-pad left / right on controller)
    //   back:     right click, Melee, or O (Stance)
    //   restart:  Use (F, Square / X), the host only
    b = [];
    // (Fire and Aim are the triggers on a controller, the mouse's buttons on a keyboard.)
    pad = self gamepadusedlast();
    // (On a controller the extra Use button, bfr_use_button (L1 unless set otherwise, v1.192), sends
    // +activate, not Square's +usereload: in here it selects, as R1 does. Not on a keyboard: F is
    // +activate there, and it's Restart.)
    b["restart"] = self usebuttonpressed() && !( pad && is_true( self.fr_act ) );
    b["up"] = self actionslotonebuttonpressed() || ( pad && self adsbuttonpressed() ) || self fr_menu_key( "+forward" );
    b["down"] = self actionslottwobuttonpressed() || ( pad && self attackbuttonpressed() ) || self fr_menu_key( "+back" );

    // (Not the tactical on a controller: a D-pad button can be the menu's own, bfr_keybinds.cfg, and
    // while the menu's shut it's the tactical's command. In here it's its own way: D-pad left steps back.)
    b["left"] = self actionslotthreebuttonpressed() || ( !pad && self secondaryoffhandbuttonpressed() ) || self fr_menu_key( "+moveleft" );
    b["right"] = self actionslotfourbuttonpressed() || self fr_menu_key( "+moveright" );
    b["select"] = self jumpbuttonpressed() || self fragbuttonpressed() || ( !pad && self attackbuttonpressed() ) || ( pad && is_true( self.fr_act ) );
    b["back"] = self meleebuttonpressed() || self stancebuttonpressed() || ( !pad && self adsbuttonpressed() );
    return b;
}

// WASD and the mouse wheel: scripts have no "is it pressed" for these, but the game tells us when each
// command comes in, standing or downed (tested in game). Hooked once per player per game, the first
// time they open the menu.
fr_menu_keys_hook()
{
    if ( !isdefined( level.fr_keys_game ) )
        level.fr_keys_game = randomint( 1000000000 );

    if ( isdefined( self.fr_keys_game ) && self.fr_keys_game == level.fr_keys_game )
        return;

    self.fr_keys_game = level.fr_keys_game;
    self.fr_keys = [];
    self.fr_dpad_taps = [];
    cmds = array( "forward", "back", "moveleft", "moveright" );

    for ( i = 0; i < cmds.size; i++ )
    {
        self thread fr_menu_key_watch( "+" + cmds[i], "+" + cmds[i], 1 );
        self thread fr_menu_key_watch( "-" + cmds[i], "+" + cmds[i], 0 );
    }

    self thread fr_menu_wheel_watch();
    self thread fr_menu_act_watch();
}

// Held or not: the extra Use button (+activate, bfr_keybinds.cfg's bfr_use_button).
fr_menu_act_watch()
{
    self endon( "disconnect" );
    self notifyonplayercommand( "fr_act_on", "+activate" );
    self notifyonplayercommand( "fr_act_off", "-activate" );

    for ( ;; )
    {
        self waittill( "fr_act_on" );
        self.fr_act = 1;
        self waittill( "fr_act_off" );
        self.fr_act = 0;
    }
}

fr_menu_key_watch( cmd, key, state )
{
    self endon( "disconnect" );
    self notifyonplayercommand( "fr_cmd_" + cmd, cmd );

    for ( ;; )
    {
        self waittill( "fr_cmd_" + cmd );

        // A D-pad press pretending to be this key (fr_menu_dpad_set), press and release together.
        if ( is_true( self.fr_dpad_on ) )
        {
            if ( state )
                self.fr_dpad_taps[self.fr_dpad_taps.size] = key;

            continue;
        }

        self.fr_keys[key] = state;
    }
}

// The D-pad while downed. The game drops its action-slot presses then, before any script could see
// them. So the mod's main menu binds the D-pad to "vstr bfr_dpad_<way>" (CoD.BFR.DpadBinds, in BFR's own
// bindings only). Those dvars normally hold a short press of the D-pad's own action slot. On a controller,
// downed, with the menu open, each is a short press of a movement key instead, which does get through
// (you can't move with the menu open). What this costs: the game's pause menu can't scroll with the
// D-pad, and "[{+actionslot N}]" in text shows UNBOUND, so the footer says D-Pad in words. Tried and
// dropped: a second bind for "+actionslot N" (works on keyboard keys, doesn't fire from a real D-pad);
// a second bind for the vstr (a second bind can't run vstr). Without the binds this does nothing.
fr_menu_dpad_update()
{
    on = 0;

    if ( self gamepadusedlast() && self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
        on = 1;

    if ( on != is_true( self.fr_dpad_on ) )
        self fr_menu_dpad_set( on );
}

fr_menu_dpad_set( on )
{
    self.fr_dpad_on = on;
    self.fr_keys = [];
    ways = array( "up", "down", "left", "right" );
    keys = array( "forward", "back", "moveleft", "moveright" );

    for ( i = 0; i < ways.size; i++ )
    {
        press = "actionslot " + ( i + 1 );

        if ( on )
            press = keys[i];

        self setclientdvar( "bfr_dpad_" + ways[i], "+" + press + ";wait 6;-" + press );

        // (The D-pad button that opens the BFR menu (D-pad left on a controller unless bfr_keybinds.cfg
        // says otherwise) runs "bfr_dpad_menu_<way>" in a match: the tactical's command, which opens it,
        // while it's shut, and its own way once it's open, so in the menu it's left like any D-pad left,
        // the user, v1.192. The main menu picks which way, so this sets all four.)
        if ( !is_true( self.fr_menu_open ) )
            press = "smoke";

        self setclientdvar( "bfr_dpad_menu_" + ways[i], "+" + press + ";wait 6;-" + press );
    }
}

fr_menu_key( key )
{
    return isdefined( self.fr_keys ) && is_true( self.fr_keys[key] );
}

// Either way the wheel turns, the game sends "weapnext". Turning it up (the default bind) also presses
// Change Seat for that frame, and that's the only way to tell which way it went.
fr_menu_wheel_watch()
{
    self endon( "disconnect" );
    self notifyonplayercommand( "fr_cmd_wheel", "weapnext" );

    for ( ;; )
    {
        self waittill( "fr_cmd_wheel" );
        up = self changeseatbuttonpressed();

        if ( !up )
        {
            wait 0.05;
            up = self changeseatbuttonpressed();
        }

        if ( !is_true( self.fr_menu_open ) || !isdefined( self.fr_wheel_pending ) )
            continue;

        dir = 1;

        if ( up )
            dir = -1;

        self.fr_wheel_pending[self.fr_wheel_pending.size] = dir;
    }
}

// True on a new press; scroll and change buttons also repeat while held.
fr_btn( name, down, repeat )
{
    if ( !down )
    {
        self.fr_btn_t[name] = undefined;
        return 0;
    }

    now = gettime();

    if ( !isdefined( self.fr_btn_t[name] ) )
    {
        self.fr_btn_t[name] = now + 380;
        return 1;
    }

    if ( repeat && now >= self.fr_btn_t[name] )
    {
        self.fr_btn_t[name] = now + 110;
        return 1;
    }

    return 0;
}

fr_menu_scroll( dir )
{
    n = self.fr_menu_items.size;

    if ( n < 2 )
        return;

    // (Headings and Leaderboard records can't be picked: skipped over.)
    for ( k = 0; k < n; k++ )
    {
        self.fr_menu_sel = ( self.fr_menu_sel + dir + n ) % n;

        if ( self.fr_menu_items[self.fr_menu_sel].type != "heading" && self.fr_menu_items[self.fr_menu_sel].type != "lb" )
            break;
    }

    self playlocalsound( "cac_grid_nav" );
    self fr_menu_refresh( 1 );
}

fr_menu_select()
{
    item = self.fr_menu_items[self.fr_menu_sel];

    switch ( item.type )
    {
        case "sub":
            entry = spawnstruct();
            entry.id = self.fr_menu_id;
            entry.sel = self.fr_menu_sel;
            self.fr_menu_stack[self.fr_menu_stack.size] = entry;
            self playlocalsound( "cac_grid_equip_item" );
            self fr_menu_show( item.key, self fr_menu_start_sel( item.key ), 0 );
            break;
        case "bool":
        case "list":
            self fr_menu_adjust( 1 );
            break;
        case "action":
            self fr_menu_action( item.key );
            break;
        case "challenge":
            // A room with zones: its zones first (rzones_<id>), then it loads into the one picked.
            if ( isdefined( item.ch.zones ) )
            {
                entry = spawnstruct();
                entry.id = self.fr_menu_id;
                entry.sel = self.fr_menu_sel;
                self.fr_menu_stack[self.fr_menu_stack.size] = entry;
                self playlocalsound( "cac_grid_equip_item" );
                key = "rzones_" + item.ch.id;
                self fr_menu_show( key, self fr_menu_start_sel( key ), 0 );
                break;
            }

            self fr_menu_pick_challenge( item.ch );
            break;
        case "zone":
            if ( isdefined( item.ch ) && ( !isdefined( level.fr_ch ) || item.ch.id != level.fr_ch.id ) )
                self fr_menu_pick_challenge( item.ch, item.zone );
            else
                self fr_menu_pick_zone( item.zone );
            break;
        default:
            break;
    }
}

fr_menu_back()
{
    if ( self.fr_menu_stack.size == 0 )
    {
        self fr_menu_close();
        return;
    }

    last = self.fr_menu_stack.size - 1;
    prev = self.fr_menu_stack[last];
    self.fr_menu_stack[last] = undefined;
    self playlocalsound( "cac_grid_nav" );
    self fr_menu_show( prev.id, prev.sel, 0 );
}

// The challenge lists open on the one being played (or the folder it's in), the zone list on the zone
// being played.
fr_menu_start_sel( menu )
{
    // (Another room's zones: on Default; the room being played: on its zone.)
    if ( issubstr( menu, "rzones_" ) )
    {
        if ( !isdefined( level.fr_ch ) || menu != "rzones_" + level.fr_ch.id )
            return 0;

        items = self fr_menu_items( menu );

        for ( i = 0; i < items.size; i++ )
        {
            if ( items[i].zone == level.fr_zone )
                return i;
        }

        return 0;
    }

    if ( ( menu != "challenges" && menu != "all_rooms" && menu != "zones" && !issubstr( menu, "map_" ) ) || !isdefined( level.fr_ch ) )
        return 0;

    items = self fr_menu_items( menu );

    for ( i = 0; i < items.size; i++ )
    {
        if ( items[i].type == "zone" && isdefined( level.fr_zone ) && items[i].zone == level.fr_zone )
            return i;
    }

    for ( i = 0; i < items.size; i++ )
    {
        if ( items[i].type == "challenge" && items[i].ch.id == level.fr_ch.id )
            return i;
    }

    // Not on the page: the All Rooms folder, or the room's map folder in there.
    folder = "map_" + fr_menu_group( level.fr_ch.mapkey );

    for ( i = 0; i < items.size; i++ )
    {
        if ( items[i].type == "sub" && ( items[i].key == folder || items[i].key == "all_rooms" ) )
            return i;
    }

    return 0;
}

// ------------------------------------------------------------------
//  Settings
// ------------------------------------------------------------------

fr_menu_adjust( dir )
{
    item = self.fr_menu_items[self.fr_menu_sel];

    if ( item.type != "bool" && item.type != "list" )
        return;

    ch = level.fr_ch;

    switch ( item.key )
    {
        case "round":
            level.fr_start_round = fr_round_step( level.fr_start_round, dir );
            fr_ch_set( ch, "round", level.fr_start_round );
            break;
        case "health":
            level.fr_health_setting = fr_list_step( level.fr_health_options, level.fr_health_setting, dir );
            fr_ch_set( ch, "health", level.fr_health_setting );  // (on the next restart)
            break;
        case "speed":
            n = level.fr_speed_count;
            level.fr_speed_setting = ( level.fr_speed_setting + dir + n ) % n;
            fr_ch_set( ch, "speed", level.fr_speed_setting );  // (on the next restart)
            break;
        case "walkers":
            level.fr_walkers_on = !level.fr_walkers_on;
            fr_ch_set( ch, "walkers", level.fr_walkers_on );
            fr_apply_walkers();
            break;
        case "powerups":
            level.fr_powerups_on = !level.fr_powerups_on;
            fr_ch_set( ch, "powerups", level.fr_powerups_on );
            fr_apply_powerups();
            break;
        case "magic":
            level.fr_magic_setting = !level.fr_magic_setting;
            fr_ch_set( ch, "magic", level.fr_magic_setting );
            break;
        case "power":
            level.fr_power_setting = !level.fr_power_setting;
            fr_ch_set( ch, "power", level.fr_power_setting );
            break;
        case "backspeed":
            fr_set( "backspeed", !fr_menu_bool_value( "backspeed" ) );  // (fr_back_speed sets it)
            break;
        case "side0":
        case "side1":
        case "side2":
        case "side3":
            // (A side the others already fill is skipped: never everyone on one side (the user, v1.192).
            // Random is always there.)
            n = level.fr_side_names.size;
            v = level.fr_sides[item.side];

            for ( t = 0; t < n; t++ )
            {
                v = ( v + dir + n ) % n;

                if ( !fr_side_full( item.side, v ) )
                    break;
            }

            level.fr_sides[item.side] = v;
            fr_ch_set( ch, item.key, v );
            break;
        case "gfx_hq":
        case "gfx_shadow":
            self fr_gfx_set_bool( item.key, !self fr_gfx_bool( item.key ) );
            break;
        case "gfx_flash":
            // (Muzzle Flash is just the player shadow the other way round: fr_menu_player_bool.)
            self fr_gfx_set_bool( "gfx_shadow", !self fr_gfx_bool( "gfx_shadow" ) );
            break;
        case "gfx_vanilla":
            fr_look_set_vanilla( !fr_look_vanilla() );
            break;
        case "gfx_look":
            n = fr_look_mode_names().size;
            self fr_look_set_mode( ( self fr_look_mode() + dir + n ) % n );
            break;
        case "gfx_char":
            self [[ level.ch_char_step ]]( dir );
            break;
        default:
            // HUD toggles (this player's own)
            if ( isdefined( level.fr_hud_items[item.key] ) )
                self fr_hud_menu_toggle( item.key );

            break;
    }

    self playlocalsound( "cac_grid_equip_item" );
    self fr_menu_refresh( 0 );

    // Graphics and HUD are this player's own and don't change the game.
    if ( item.section < 5 )
        level notify( "fr_settings_changed" );
}

fr_round_step( current, dir )
{
    return fr_list_step( level.fr_round_options, current, dir );
}

// Next / previous value in a sorted list, wrapping round at the ends.
fr_list_step( opts, current, dir )
{
    n = opts.size;
    i = 0;

    while ( i < n && opts[i] < current )
        i++;

    if ( i < n && opts[i] == current )
        i = i + dir;
    else if ( dir < 0 )
        i = i - 1;

    return opts[( i + n ) % n];
}

fr_restart_pending()
{
    if ( !isdefined( level.fr_ch ) )
        return 0;

    return level.fr_start_round != level.fr_loaded_round || level.fr_magic_setting != level.fr_loaded_magic || level.fr_power_setting != level.fr_loaded_power || fr_sides_text() != level.fr_loaded_sides || level.fr_health_setting != level.fr_health || level.fr_speed_setting != level.fr_speed || fr_look_vanilla() != fr_look_loaded();
}

// The Player Sides as one string ("0120"), to tell when they've changed.
fr_sides_text()
{
    text = "";

    for ( i = 0; i < level.fr_sides.size; i++ )
        text = text + level.fr_sides[i];

    return text;
}

// Player Sides: is side v (1 or 2; 0 is Random) already full for player number n, by the other players in
// the game who picked it? A side holds half the players, rounded up: one each with two players, two with
// three or four. (Double Side's spawning moves anyone over that anyway, cs_double_side_order; the menu
// doesn't offer it in the first place, the user, v1.192.)
fr_side_full( n, v )
{
    if ( v <= 0 )
        return 0;

    players = get_players();
    on = 0;

    for ( i = 0; i < players.size; i++ )
    {
        k = players[i] getentitynumber();

        if ( k != n && k < 4 && level.fr_sides[k] == v )
            on++;
    }

    return on >= int( ( players.size + 1 ) / 2 );
}

// Player Sides that no longer fit (a player left, so a side has more picks than it can take): the last
// players' picks on that side go back to Random, which spawns them on the side with fewer. When the page
// is shown.
fr_sides_fix( ch )
{
    for ( n = 3; n >= 0; n-- )
    {
        if ( isdefined( fr_player_by_number( n ) ) && fr_side_full( n, level.fr_sides[n] ) )
        {
            level.fr_sides[n] = 0;
            fr_ch_set( ch, "side" + n, 0 );
        }
    }
}

// The player with this player number (0 is player 1, white), or undefined.
fr_player_by_number( n )
{
    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        if ( players[i] getentitynumber() == n )
            return players[i];
    }

    return undefined;
}

fr_menu_action( key )
{
    if ( key == "restart" )
    {
        // Pressed: it turns orange for a moment (the restart itself waits a bit longer).
        self.fr_menu_restart.color = ( 1, 0.5, 0 );
        self.fr_menu_restart settext( "Restarting..." );
        self playlocalsound( "cac_grid_equip_item" );
        level thread fr_restart_game( 1 );
        wait 0.15;
        self.fr_menu_leaving = 1;
        self fr_menu_close();
        return;
    }

    // Back to the defaults of the challenge and the zone you're in: a normal restart already starts on
    // the challenge's; the zone is kept, and its own defaults apply.
    if ( key == "reset" )
    {
        setdvar( "fr_reset_zone", "" + level.fr_zone );
        level thread fr_restart_game( 0 );
        self.fr_menu_leaving = 1;
        self fr_menu_close();
        return;
    }
}

// keep = 1: the restart keeps the menu settings (Restart). 0: back to the defaults.
// Restart: a game that will count for records (on the defaults) map_restarts; one that won't
// fast_restarts. Back to the defaults always map_restarts.
fr_restart_game( keep )
{
    fr_players_note();

    // Someone left the game: the restart goes back to the defaults (a map restart), in the same zone.
    if ( keep && is_true( level.fr_player_left ) )
    {
        keep = 0;
        setdvar( "fr_reset_zone", "" + fr_zone_for_players() );
    }

    if ( keep )
    {
        setdvar( "fr_keep_settings", "1" );
        setdvar( "fr_force_default", "0" );
    }
    else
    {
        setdvar( "fr_keep_settings", "0" );
        setdvar( "fr_force_default", "1" );
    }

    wait 0.25;

    if ( keep && !fr_next_game_records() )
        fr_do_restart( "fast_restart" );
    else if ( getdvar( "fr_film_stub" ) == "1" )
        fr_reload_map( level.fr_ch );  // (the film being recorded is an empty one: fr_restart_after_game_over)
    else
        fr_do_restart( "map_restart" );
}

// Whether the next game, on the settings chosen in the menu now (including what's waiting for a
// restart), counts for records: every setting on its default, no cheats, no photo mode.
fr_next_game_records()
{
    if ( !isdefined( level.fr_ch ) )
        return 1;

    keys = [];
    keys[0] = "round";
    keys[1] = "health";
    keys[2] = "magic";
    keys[3] = "power";
    keys[4] = "walkers";
    keys[5] = "speed";

    for ( i = 0; i < keys.size; i++ )
    {
        if ( fr_menu_setting_changed( keys[i] ) )
            return 0;
    }

    if ( getdvar( "sv_cheats" ) == "1" || getdvar( "fr_photo" ) == "1" )
        return 0;

    return 1;
}

// "fast_restart" or "map_restart", as typed in the console. If it doesn't happen, the script's own
// map_restart.
fr_do_restart( cmd )
{
    setdvar( "fr_ok_start", "1" );  // (the mod's own restart: fr_bad_start)
    cmdexec( cmd );
    wait 2;
    map_restart( 0 );
}

fr_menu_pick_challenge( ch, zone )
{
    if ( isdefined( level.fr_ch ) && ch.id == level.fr_ch.id )
    {
        self playlocalsound( "cac_grid_nav" );
        self iprintln( "Already playing " + ch.name );
        return;
    }

    // (The zone picked: the new room starts in it, on its defaults. None: Default.)
    if ( !isdefined( zone ) )
        zone = 0;

    if ( zone > 0 && isdefined( ch.zones[zone - 1].min_players ) && get_players().size < ch.zones[zone - 1].min_players )
    {
        self playlocalsound( "cac_grid_nav" );
        self iprintln( "Co-op only" );
        return;
    }

    setdvar( "fr_reset_zone", "" + zone );
    fr_set( "last_" + ch.mapkey, ch.id );
    setdvar( "fr_keep_settings", "0" );  // a new challenge starts on its defaults
    setdvar( "fr_force_default", "1" );
    level thread fr_load_challenge( ch );
    self.fr_menu_leaving = 1;
    self fr_menu_close();
}

// Zones: restart into the zone picked, on that zone's defaults (as a new challenge starts on its own:
// nothing changed in the zone you're leaving carries over). The same as Reset to Challenge Defaults,
// into the new zone.
fr_menu_pick_zone( zone )
{
    if ( zone == level.fr_zone )
    {
        self playlocalsound( "cac_grid_nav" );
        self iprintln( "Already playing that" );
        return;
    }

    if ( fr_zone_needs_more( zone, get_players().size ) )
    {
        self playlocalsound( "cac_grid_nav" );
        self iprintln( "Co-op only" );
        return;
    }

    setdvar( "fr_reset_zone", "" + zone );
    level thread fr_restart_game( 0 );
    self.fr_menu_leaving = 1;
    self fr_menu_close();
}

// A game started by a restart typed in the console (or a key bound to one), not the mod's menu: records
// and Theater films need the menu's Restart, so it's restarted that way, keeping the settings, with a
// word about it. (Only once in a row: if that one doesn't count as the mod's either, it plays on, with no
// records: fr_nondefault_text.)
fr_bad_start_fix()
{
    level endon( "end_game" );

    if ( getdvar( "fr_fixing_start" ) == "1" )
    {
        setdvar( "fr_fixing_start", "0" );
        level.fr_bad_start_kept = 1;
        return;
    }

    flag_wait( "start_zombie_round_logic" );
    setdvar( "fr_fixing_start", "1" );
    iprintlnbold( "Please restart from the BFR menu" );
    wait 2;
    fr_restart_game( 1 );
}

// The zone to restart in for the players in the game now: this one, or Default if it needs more
// players than are left (Double Side is co-op only).
fr_zone_for_players()
{
    if ( fr_zone_needs_more( level.fr_zone, get_players().size ) )
        return 0;

    return level.fr_zone;
}

fr_zone_name()
{
    if ( !isdefined( level.fr_zone ) || level.fr_zone == 0 )
        return fr_zone_off_name( level.fr_ch );

    return level.fr_ch.zones[level.fr_zone - 1].name;
}

// What no zone is called in the zone list and on the records sheet: "Default" (a room can give it
// another name with zone_off_name; none does, a default is always just Default).
fr_zone_off_name( ch )
{
    if ( isdefined( ch ) && isdefined( ch.zone_off_name ) )
        return ch.zone_off_name;

    return "Default";
}

// Same map: a map_restart into it, the same as picking a zone (the console's, not the script's
// map_restart( 0 )). Other map: load that map with the right mode and start location.
fr_load_challenge( ch )
{
    wait 0.25;

    if ( isdefined( level.fr_mapkey ) && ch.mapkey == level.fr_mapkey )
    {
        if ( getdvar( "fr_film_stub" ) == "1" )
            fr_reload_map( ch );  // (the film being recorded is an empty one: fr_restart_after_game_over)
        else
            fr_do_restart( "map_restart" );

        return;
    }

    iprintlnbold( "Loading " + ch.name + "..." );
    wait 1;
    setdvar( "fr_film_stub", "0" );  // (a map load starts a new film)
    setdvar( "ui_zm_mapstartlocation", ch.loc );
    setdvar( "ui_zm_gamemodegroup", ch.group );
    setdvar( "fr_ok_start", "1" );
    cmdexec( "set g_gametype " + ch.gametype + "; set ui_zm_mapstartlocation " + ch.loc + "; set ui_zm_gamemodegroup " + ch.group + "; map " + ch.map );

    wait 8;
    iprintln( "Couldn't load " + ch.mapname + " from here. Start " + ch.mapname + " yourself and " + ch.name + " loads automatically." );
}

// ------------------------------------------------------------------
//  Menu contents
// ------------------------------------------------------------------

fr_menu_items( menu )
{
    items = [];

    // Main menu in sections, spaced apart. The host: the challenge and zones, its game settings, HUD and
    // Graphics, then restarting. Everyone else: HUD and Graphics only. (At most 11 rows: the panel has no
    // more. Corridor with its zones and Power uses all 11.)
    if ( menu == "main" )
    {
        host = self fr_is_host();

        // (The personal best for the room and zone being played is at the top, under their names.)
        has_zones = isdefined( level.fr_ch ) && isdefined( level.fr_ch.zones );
        desc = "The rooms.";

        if ( host )
            items[items.size] = fr_item( "Room", "sub", "challenges", desc, 0 );

        desc = "Other versions of the room.";

        if ( host && has_zones )
            items[items.size] = fr_item( "Zone", "sub", "zones", desc, 0 );

        // A room with sides to start on (Double Side's level.fr_side_names): with the room and zone.
        if ( host && isdefined( level.fr_ch ) && isdefined( level.fr_side_names ) && !level.fr_setup_mode )
            items[items.size] = fr_item( "Player Sides", "sub", "sides", "Which side each player spawns on.", 0 );

        // The game settings in their own page (the user, 2026-11-17: a cleaner main page). Orange while
        // any of them is off its default (fr_menu_change_color).
        if ( host && isdefined( level.fr_ch ) )
            items[items.size] = fr_item( "Game Settings", "sub", "zombies", "Start round, health and zombies.", 1 );

        // The HUD (it only runs on a challenge map), then Graphics, for everyone. (The room's world records
        // are under the scoreboard now: the Leaderboard page went, the user, 2026-11-22.)
        if ( isdefined( level.fr_ch ) )
            items[items.size] = fr_item( "HUD", "sub", "hud", "Your own timers and on-screen info.", 2 );

        items[items.size] = fr_item( "Graphics", "sub", "graphics", "Quality and your shadow.", 2 );

        // (Restart is the Use button on any page: fr_menu_input.)
        if ( host && isdefined( level.fr_ch ) )
            items[items.size] = fr_item( "Reset to Room Defaults", "action", "reset", "Reset to defaults for records to save.", 3 );
    }
    else if ( menu == "graphics" )
    {
        items[items.size] = fr_item( "Highest Quality", "bool", "gfx_hq", "Highest textures, LODs, shadows and bloom.", 5 );
        items[items.size] = fr_item( "Player Shadow", "bool", "gfx_shadow", "Your own shadow. Turns muzzle flash off.", 5 );
        items[items.size] = fr_item( "Muzzle Flash", "bool", "gfx_flash", "Flash when firing. Turns your shadow off.", 5 );
        // Each player's own, at once (fr_look_apply).
        items[items.size] = fr_item( "Look", "list", "gfx_look", "Vanilla, Neutral or Night.", 5 );
        // (CIA or CDC, every map: BFR_church.gsc, v1.17.)
        if ( isdefined( level.ch_char_models ) )
            items[items.size] = fr_item( "Character", "list", "gfx_char", "CIA or CDC.", 5 );
        if ( self fr_is_host() && isdefined( fr_look_name() ) )
            items[items.size] = fr_item( "Vanilla Look", "bool", "gfx_vanilla", "For everyone, on restart: the game's own look instead of the mod's.", 5 );
    }
    else if ( menu == "hud" )
    {
        for ( i = 0; i < level.fr_hud_keys.size; i++ )
        {
            h = level.fr_hud_items[level.fr_hud_keys[i]];
            section = 5;

            // Enable HUD: in its own section under the others; the crosshair and the FPS counter (the
            // game's own, not part of it) together under that.
            if ( h.key == "hud_all" )
                section = 6;
            else if ( h.key == "hud_crosshair" || h.key == "hud_fps" )
                section = 7;

            items[items.size] = fr_item( h.label, "bool", h.key, h.desc, section );
        }
    }
    else if ( menu == "zombies" )
    {
        // GAME SETTINGS (the page keeps its old Zombies key): the round, magic, power and health, then the
        // zombies' own settings under them.
        if ( isdefined( level.fr_ch ) )
        {
            round_desc = "Round the game starts on.";

            if ( level.fr_ch.defaults["round"] < 0 )
                round_desc = "Default 10 (15 for 3-4 players).";

            items[items.size] = fr_item( "Start Round", "list", "round", round_desc, 1 );

            // Only where it matters: Shaft has no perk machine or box in reach, so magic is left on.
            if ( is_true( level.fr_ch.magic_setting ) )
                items[items.size] = fr_item( "Magic", "bool", "magic", "Perk machines and the Mystery Box.", 1 );

            // Not in a zone that can't reach the Double Tap elevator (it plays with the power off).
            if ( is_true( level.fr_ch.power_setting ) && !fr_zone_no_power( level.fr_ch, level.fr_zone ) )
            {
                power_desc = "The Double Tap elevator.";

                if ( isdefined( level.fr_ch.power_desc ) )
                    power_desc = level.fr_ch.power_desc;

                power_label = "Power";

                if ( isdefined( level.fr_ch.power_label ) )
                    power_label = level.fr_ch.power_label;

                items[items.size] = fr_item( power_label, "bool", "power", power_desc, 1 );
            }

            items[items.size] = fr_item( "Player Health", "list", "health", "200 is perma Jug, 250 Juggernog, 340 both.", 1 );
            items[items.size] = fr_item( "Zombie Speed", "list", "speed", "Normal is the game's own for the round.", 2 );

            // (In its own section: it's about the players, not the zombies.)
            items[items.size] = fr_item( "Back Speed", "bool", "backspeed", "Back and sideways as fast as forward. Off is PC default.", 3 );
        }
    }
    else if ( menu == "sides" )
    {
        // (Picks that don't fit any more go back to Random first.)
        fr_sides_fix( level.fr_ch );

        // One row per player in the game (by player number), named for them.
        for ( i = 0; i < 4; i++ )
        {
            p = fr_player_by_number( i );

            if ( !isdefined( p ) )
                continue;

            item = fr_item( p.name, "list", "side" + i, "Random evens out the sides.", 0 );
            item.side = i;
            items[items.size] = item;
        }
    }
    else if ( menu == "zones" )
        items = fr_zone_items( level.fr_ch, undefined );
    else if ( issubstr( menu, "rzones_" ) )
    {
        // Another room's zones, picked from the Room page: it loads into the one picked.
        ch = fr_challenge_by_id( getsubstr( menu, 7, menu.size ) );

        if ( isdefined( ch ) )
            items = fr_zone_items( ch, ch );
    }
    else if ( menu == "challenges" )
    {
        // MAIN ROOMS (centred, grey, under the line), the main rooms (level.fr_main_rooms) each with its
        // map on the right, then All Rooms in its own section. (12 rows: the heading only while the rooms
        // leave a row for it; with the Warehouse, v1.2, they fill all 12.)
        if ( level.fr_main_rooms.size < 12 )
        {
            heading = fr_item( "MAIN ROOMS", "heading", "heading", "", 0 );
            heading.centred = 1;
            items[items.size] = heading;
        }

        for ( r = 0; r < level.fr_main_rooms.size; r++ )
        {
            ch = fr_challenge_by_id( level.fr_main_rooms[r] );

            if ( !isdefined( ch ) )
                continue;

            item = fr_item( ch.name, "challenge", ch.id, ch.mapname + ": " + fr_challenge_desc( ch ), 0 );
            item.ch = ch;
            // (No map on the right since Mob - M14 Side joined the page: the panel ran out of elements for
            // the last rows' values. The map's in the description.)
            items[items.size] = item;
        }

        // (Beta 1.0: no All Rooms folder. Mob - M14 Side, the one room it had that this page didn't,
        // is on the page now.)
    }
    else if ( menu == "all_rooms" )
    {
        // Every room under its map's name. More than the panel's 10 rows: a folder for each map.
        maps = fr_challenge_maps();
        rows = maps.size + level.fr_challenges.size;

        if ( rows > 10 )
        {
            for ( m = 0; m < maps.size; m++ )
            {
                item = fr_item( fr_menu_title( "map_" + maps[m] ), "sub", "map_" + maps[m], fr_map_room_names( maps[m] ), 0 );
                item.small = 1;  // drawn like a heading (smaller, orange), but it opens
                items[items.size] = item;
            }
        }
        else
        {
            for ( m = 0; m < maps.size; m++ )
            {
                items[items.size] = fr_item( fr_menu_title( "map_" + maps[m] ), "heading", "heading", "", m );
                items = fr_map_challenge_items( maps[m], items, m );
            }
        }
    }
    else if ( issubstr( menu, "map_" ) )
    {
        // One map's rooms.
        items = fr_map_challenge_items( getsubstr( menu, 4, menu.size ), items );
    }

    // The panel has 10 rows (the Room page 12: its heading and rooms have no values); anything past them would
    // have nowhere to draw.
    most = 10;

    if ( menu == "challenges" )
        most = 12;

    while ( items.size > most )
        items[items.size - 1] = undefined;

    return items;
}

// A room's zones as menu items: Default (no zone), then each zone. pick: the room they're picked for
// from the Room page (item.ch; undefined on the Zone page, the room being played).
fr_zone_items( ch, pick )
{
    items = [];
    off_desc = "The whole " + ch.name + ".";

    if ( isdefined( ch.zone_off_desc ) )
        off_desc = ch.zone_off_desc;

    if ( !is_true( ch.no_zone_off ) )
    {
        item = fr_item( fr_zone_off_name( ch ), "zone", "zone_0", off_desc, 0 );
        item.zone = 0;
        item.ch = pick;
        items[items.size] = item;
    }

    // Zones marked with_default (the Candy Shop's Double Side) go in no zone's section, right
    // under it; the rest after them.
    for ( pass = 0; pass < 2; pass++ )
    {
        for ( i = 0; i < ch.zones.size; i++ )
        {
            with_default = is_true( ch.zones[i].with_default );

            if ( with_default != ( pass == 0 ) )
                continue;

            section = 1;

            if ( with_default )
                section = 0;

            item = fr_item( ch.zones[i].name, "zone", "zone_" + ( i + 1 ), ch.zones[i].desc, section );
            item.zone = i + 1;
            item.ch = pick;

            // Co-op only, played solo: there, but greyed out.
            if ( isdefined( ch.zones[i].min_players ) && get_players().size < ch.zones[i].min_players )
            {
                item.locked = 1;
                item.desc = "Co-op only.";
            }

            items[items.size] = item;
        }
    }

    return items;
}

// The rooms on one map, as menu items (after the items already in the list), in a section.
fr_map_challenge_items( mapkey, items, section )
{
    if ( !isdefined( section ) )
        section = 0;

    for ( i = 0; i < level.fr_challenges.size; i++ )
    {
        ch = level.fr_challenges[i];

        if ( fr_menu_group( ch.mapkey ) != mapkey )
            continue;

        item = fr_item( ch.name, "challenge", ch.id, fr_challenge_desc( ch ), section );
        item.ch = ch;
        items[items.size] = item;
    }

    return items;
}

// The maps with challenges, in the games' order (any others after).
fr_challenge_maps()
{
    maps = array( "transit", "farm", "nuked", "dierise", "buried" );

    for ( i = 0; i < level.fr_challenges.size; i++ )
    {
        if ( !isinarray( maps, fr_menu_group( level.fr_challenges[i].mapkey ) ) )
            maps[maps.size] = fr_menu_group( level.fr_challenges[i].mapkey );
    }

    kept = [];

    for ( m = 0; m < maps.size; m++ )
    {
        for ( i = 0; i < level.fr_challenges.size; i++ )
        {
            if ( fr_menu_group( level.fr_challenges[i].mapkey ) == maps[m] )
            {
                kept[kept.size] = maps[m];
                break;
            }
        }
    }

    return kept;
}

fr_is_main_room( ch )
{
    return isinarray( level.fr_main_rooms, ch.id );
}

fr_challenge_by_id( id )
{
    for ( i = 0; i < level.fr_challenges.size; i++ )
    {
        if ( level.fr_challenges[i].id == id )
            return level.fr_challenges[i];
    }

    return undefined;
}

// The menu's map folders: one per map, named for where the challenges are (TranZit's are the Diner
// and Farm folders). Each challenge loads its own map and start location.
fr_menu_group( mapkey )
{
    return mapkey;
}

fr_map_name( mapkey )
{
    for ( i = 0; i < level.fr_challenges.size; i++ )
    {
        if ( level.fr_challenges[i].mapkey == mapkey )
            return level.fr_challenges[i].mapname;
    }

    return mapkey;
}

// A map folder's description: its rooms ("Diner, Garage.").
fr_map_room_names( mapkey )
{
    text = "";

    for ( i = 0; i < level.fr_challenges.size; i++ )
    {
        if ( fr_menu_group( level.fr_challenges[i].mapkey ) != mapkey )
            continue;

        if ( text != "" )
            text = text + ", ";

        text = text + level.fr_challenges[i].name;
    }

    return text + ".";
}

// section: groups items in a menu (a gap between groups). 5 and up mark a player's own setting
// (Graphics / HUD), which doesn't count as a game change.
fr_item( label, type, key, desc, section )
{
    item = spawnstruct();

    if ( !isdefined( section ) )
        section = 0;

    item.section = section;
    item.label = label;
    item.type = type;
    item.key = key;
    item.desc = desc;
    return item;
}

fr_challenge_desc( ch )
{
    // (A room registered in its own script sets its own: ch.desc. BFR.gsc is at the game's limit.)
    if ( isdefined( ch.desc ) )
        return ch.desc;

    if ( ch.id == "shaft" )
        return "The hallway below the freight elevator, with Jug.";

    if ( ch.id == "topbarn" )
        return "The barn's second floor. No magic.";

    if ( ch.id == "corridor" )
        return "The hallway by the power room.";

    if ( ch.id == "diner" )
        return "The Diner and its roof.";

    if ( ch.id == "garage" )
        return "The garage next to the Diner.";

    if ( ch.id == "candy" )
        return "The candy shop's first floor.";

    if ( ch.id == "cellblock" )
        return "The start's M14 side, the library boarded up.";

    if ( ch.id == "cdstreet" )
        return "C-D Street, next to the library.";

    if ( ch.id == "yellowhouse" )
        return "The yellow house's downstairs.";

    if ( ch.id == "driveway" )
        return "The green house, driveway and garage.";

    return ch.mapname;
}

fr_menu_title( menu )
{
    if ( menu == "zombies" )
        return "GAME SETTINGS";

    if ( menu == "challenges" )
        return "ROOM";

    if ( issubstr( menu, "rzones_" ) )
    {
        ch = fr_challenge_by_id( getsubstr( menu, 7, menu.size ) );

        if ( isdefined( ch ) )
            return ch.name;
    }

    if ( menu == "all_rooms" )
        return "ALL ROOMS";

    if ( issubstr( menu, "map_" ) )
    {
        key = getsubstr( menu, 4, menu.size );

        if ( key == "transit" )
            return "DINER";

        if ( key == "farm" )
            return "FARM";

        if ( key == "dierise" )
            return "DIE RISE";

        if ( key == "buried" )
            return "BURIED";

        if ( key == "prison" )
            return "MOB OF THE DEAD";

        if ( key == "nuked" )
            return "NUKETOWN";

        return fr_map_name( key );
    }

    if ( menu == "zones" )
        return "ZONES";

    if ( menu == "sides" )
        return "PLAYER SIDES";

    if ( menu == "graphics" )
        return "GRAPHICS";

    if ( menu == "hud" )
        return "HUD";

    return "Bledder's First Rooms";
}

// ------------------------------------------------------------------
//  Drawing  (clean black panel, orange highlight, white text)
// ------------------------------------------------------------------

fr_menu_create()
{
    if ( isdefined( self.fr_menu_bg ) )
        return;

    orange = ( 1, 0.5, 0 );
    self.fr_menu_elems = [];
    self.fr_menu_w = 300;

    // A player can only see a limited number of HUD elements from each of the game's two pools
    // (about 31, and the game and other scripts use some of them too). The panel, highlight, version
    // and the rows a page draws (a label each, plus a value where it has one: at most 20) use one pool,
    // with the Juggernog number (fr_menu_jug_fit); the lines, title, description, footer with its box and Restart (12) share
    // the other with the HUD. Too many in one pool and the last ones simply don't draw.
    self.fr_menu_bg = self fr_menu_box( self.fr_menu_w, 100, ( 0, 0, 0 ), 50 );
    self.fr_menu_accent = self fr_menu_box( self.fr_menu_w, 3, orange, 51, 1 );
    self.fr_menu_div1 = self fr_menu_box( self.fr_menu_w - 24, 1, ( 1, 1, 1 ), 51, 1 );
    self.fr_menu_div2 = self fr_menu_box( self.fr_menu_w - 24, 1, ( 1, 1, 1 ), 51, 1 );
    self.fr_menu_seps = [];

    for ( i = 0; i < 3; i++ )
        self.fr_menu_seps[i] = self fr_menu_box( self.fr_menu_w - 40, 1, ( 1, 1, 1 ), 51, 1 );

    self.fr_menu_bar = self fr_menu_box( self.fr_menu_w - 12, 18, orange, 52 );

    self.fr_menu_title_t = self fr_menu_text( "center", "top", 1.6, "objective", 1 );
    self.fr_menu_title_t.color = orange;
    self.fr_menu_sub = self fr_menu_text( "center", "top", 1.2, "default", 1 );
    // Your personal best under it, smaller and grey: its own element, as the lines of one text line up
    // on the left (a short room name sat off the middle over it).
    self.fr_menu_pb = self fr_menu_text( "center", "top", 1.0, "default", 1 );
    self.fr_menu_pb.color = ( 0.75, 0.77, 0.8 );
    self.fr_menu_desc = self fr_menu_text( "center", "top", 1.2, "default", 1 );
    self.fr_menu_desc.color = ( 0.75, 0.77, 0.8 );
    self.fr_menu_foot_bg = self fr_menu_box( self.fr_menu_w - 24, 38, ( 1, 1, 1 ), 51, 1 );  // a faint box behind the controls
    self.fr_menu_foot1 = self fr_menu_text( "center", "top", 1.15, "default", 1 );  // two lines
    self.fr_menu_foot1.color = ( 0.6, 0.62, 0.65 );
    // The host's Restart, under the footer: just its text, orange when pressed (fr_menu_action).
    self.fr_menu_restart = self fr_menu_text( "center", "middle", 1.5, "objective", 1 );
    self.fr_menu_ver = self fr_menu_text( "right", "bottom", 1.0, "default" );  // bottom-right corner
    self.fr_menu_ver.x = self.fr_menu_w / 2 - 7;
    self.fr_menu_ver.color = ( 0.5, 0.52, 0.55 );
    self.fr_menu_ver settext( level.fr_version );
    // Bottom-left corner, across from the version: a green or red dot and "Records On" / "Records Off"
    // (fr_records_off_why). The dot is in the menu's pool (counted in fr_menu_pool_used), its words in
    // the other, so neither pool takes two more.
    // (Small, beta 1.0, the user.)
    self.fr_menu_rec_dot = self fr_menu_box( 4, 4, ( 0.3, 0.9, 0.4 ), 53 );
    self.fr_menu_rec_dot.x = 0 - self.fr_menu_w / 2 + 8;
    self.fr_menu_rec = self fr_menu_text( "left", "bottom", 1.0, "small", 1 );
    self.fr_menu_rec.x = 0 - self.fr_menu_w / 2 + 15;
    self.fr_menu_rec.color = ( 0.75, 0.77, 0.8 );
    self.fr_menu_pad = -1;
    self fr_menu_footer();

    // A row's label and value are only made while a page draws them (fr_menu_row_label /
    // fr_menu_row_value), so the menu holds no more of its pool than it shows.
    self.fr_menu_rows = [];

    for ( i = 0; i < 12; i++ )
        self.fr_menu_rows[i] = spawnstruct();
}

// A row's label: made the first time a page draws on that row.
fr_menu_row_label( row )
{
    if ( !isdefined( row.label ) )
        row.label = self fr_menu_text( "left", "middle", 1.3, "default", 0, 1 );
}

// A row's value: made while the row has one to show, taken down when it hasn't (a heading, an action).
fr_menu_row_value( row, on )
{
    if ( !on )
    {
        if ( isdefined( row.value ) )
            row.value destroy();

        row.value = undefined;
        return;
    }

    if ( !isdefined( row.value ) )
    {
        row.value = self fr_menu_text( "right", "middle", 1.3, "default", 0, 1 );
        row.value.x = self.fr_menu_w / 2 - 16;
    }

    row.value.y = row.label.y;
}

// A Leaderboard row's round, between its label and its names: made while it has one, taken down when not.
fr_menu_row_mid( row, on )
{
    if ( !on )
    {
        if ( isdefined( row.mid ) )
            row.mid destroy();

        row.mid = undefined;
        return;
    }

    if ( !isdefined( row.mid ) )
    {
        row.mid = self fr_menu_text( "left", "middle", 1.15, "default", 0, 1 );
        row.mid.x = 120 - self.fr_menu_w / 2;
    }

    row.mid.y = row.label.y;
}

// A row the page doesn't use: its label and value taken down.
fr_menu_row_clear( row )
{
    self fr_menu_row_value( row, 0 );
    self fr_menu_row_mid( row, 0 );

    if ( isdefined( row.label ) )
        row.label destroy();

    row.label = undefined;
}

// Every menu element that's up: the fixed ones and the rows' labels and values.
fr_menu_all_elems()
{
    all = [];

    if ( isdefined( self.fr_menu_elems ) )
    {
        for ( i = 0; i < self.fr_menu_elems.size; i++ )
            all[all.size] = self.fr_menu_elems[i];
    }

    if ( isdefined( self.fr_menu_rows ) )
    {
        for ( i = 0; i < self.fr_menu_rows.size; i++ )
        {
            if ( isdefined( self.fr_menu_rows[i].label ) )
                all[all.size] = self.fr_menu_rows[i].label;

            if ( isdefined( self.fr_menu_rows[i].value ) )
                all[all.size] = self.fr_menu_rows[i].value;

            if ( isdefined( self.fr_menu_rows[i].mid ) )
                all[all.size] = self.fr_menu_rows[i].mid;
        }
    }

    return all;
}

// How much of its own element pool the menu holds now: the panel, highlight, version and records dot,
// and the rows' labels and values.
fr_menu_pool_used()
{
    used = 4;

    for ( i = 0; i < self.fr_menu_rows.size; i++ )
    {
        if ( isdefined( self.fr_menu_rows[i].label ) )
            used++;

        if ( isdefined( self.fr_menu_rows[i].value ) )
            used++;

        if ( isdefined( self.fr_menu_rows[i].mid ) )
            used++;
    }

    return used;
}

// The number on the Juggernog icon (150, 200, 340 health) is two elements in the menu's pool. It stays up
// while the menu's open if the page leaves room for it, else it's down until a page with room, or the
// menu closes. Room: the old menu (always 23) drew on Top Barn with the number down but lost its Restart
// row with it up, so the pool holds 20 to 24 of the menu's and the number's. 20 is the safe end: Top
// Barn's main page (18) keeps the number, a full 10-row page (20 to 22) takes it down. Tried live with
// the console's fr_menu_jug_room (the most the page and the number may hold together; reopen the menu).
fr_menu_jug_fit()
{
    self.fr_menu_jug_room = self fr_menu_pool_used() + 2 <= fr_menu_jug_room_max();

    if ( !self.fr_menu_jug_room )
        self fr_menu_jug_down();
    else
        self fr_jug_label_restore();
}

fr_menu_jug_room_max()
{
    if ( getdvar( "fr_menu_jug_room" ) != "" )
        return getdvarint( "fr_menu_jug_room" );

    return 20;
}

fr_menu_jug_down()
{
    self.fr_menu_jug_room = 0;

    if ( isdefined( self.fr_jug_label ) )
    {
        self fr_jug_label_hide();
        self.fr_jug_label_wanted = 1;
    }
}

// Removes the menu's HUD elements (they stay loaded after the menu is first opened). Used at game
// over to make room for the restart button.
fr_menu_destroy()
{
    if ( !isdefined( self.fr_menu_elems ) )
        return;

    elems = self fr_menu_all_elems();

    for ( i = 0; i < elems.size; i++ )
    {
        if ( isdefined( elems[i] ) )
            elems[i] destroy();
    }

    self.fr_menu_elems = undefined;
    self.fr_menu_rows = undefined;
    self.fr_menu_bg = undefined;
}

// Controls line for whichever you used last: the controller (d-pad, X, O) or the keyboard (W A S D,
// Space, melee). The [{+...}] codes draw your own bound buttons or keys.
fr_menu_footer()
{
    // 0 keyboard, 1 controller, 2 controller while downed (the game blocks the d-pad and stance
    // then, so the triggers and grenade buttons are shown instead).
    mode = 0;

    if ( self gamepadusedlast() )
    {
        mode = 1;

        if ( self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
            mode = 2;
    }

    // The host's Restart button, under the controls: yellow while the settings changed need a
    // restart to apply.
    restart = 0;

    if ( self fr_menu_can_restart() )
    {
        restart = 1;

        if ( fr_restart_pending() )
            restart = 2;
    }

    key = mode * 3 + restart;

    if ( isdefined( self.fr_menu_pad ) && self.fr_menu_pad == key )
        return;

    self.fr_menu_pad = key;

    if ( mode == 2 )
        text = "D-Pad  Scroll / Change\n[{+frag}]  Select        [{+melee}]  Back";
    else if ( mode == 1 )
        text = "D-Pad  Scroll / Change\n[{+gostand}]  Select        [{+stance}]  Back";
    else
        text = "[{+forward}] [{+back}] Wheel  Scroll        [{+moveleft}] [{+moveright}]  Change\n[{+attack}]  Select        [{+speed_throw}]  Back";

    self.fr_menu_foot1 settext( text );

    if ( restart == 2 )
        self.fr_menu_restart settext( "Hold [{+activate}]  ^3Restart to apply^7" );
    else if ( restart == 1 )
        self.fr_menu_restart settext( "Hold [{+activate}]  Restart" );
    else
        self.fr_menu_restart settext( "" );
}

// shared = 1: the pool the HUD uses (see fr_menu_create). Default: the menu's own pool.
fr_menu_box( w, h, color, sort, shared )
{
    e = newclienthudelem( self );
    e.hidewhenindemo = 1;
    e.alignx = "left";
    e.aligny = "top";
    e.horzalign = "center";
    e.vertalign = "middle";
    e.x = 0 - w / 2;
    e.y = 0;
    e.archived = is_true( shared );
    e.color = color;
    e.alpha = 0;
    e.fr_alpha = 0;
    e.sort = sort;
    e.foreground = 1;
    e.hidewheninmenu = 1;
    e setshader( "white", w, h );
    self.fr_menu_elems[self.fr_menu_elems.size] = e;
    return e;
}

// row = 1: a row's label or value, kept on its row instead of with the fixed elements (it comes and
// goes with the page, fr_menu_row_label).
fr_menu_text( alignx, aligny, scale, font, shared, row )
{
    e = newclienthudelem( self );
    e.hidewhenindemo = 1;
    e.alignx = alignx;
    e.aligny = aligny;
    e.horzalign = "center";
    e.vertalign = "middle";
    e.x = 0;
    e.y = 0;
    e.font = font;
    e.fontscale = scale;
    e.archived = is_true( shared );
    e.color = ( 1, 1, 1 );
    e.alpha = 0;
    e.fr_alpha = 0;
    e.sort = 55;
    e.foreground = 1;
    e.hidewheninmenu = 1;

    if ( !is_true( row ) )
        self.fr_menu_elems[self.fr_menu_elems.size] = e;

    return e;
}

// Lays the panel out for a menu (its height follows the number of items) and fills it in.
fr_menu_show( menu, sel, fade_in )
{
    self.fr_menu_id = menu;
    self.fr_menu_items = self fr_menu_items( menu );
    n = self.fr_menu_items.size;

    // A page that may need the Juggernog number's room (a label and a value per row at most) has it
    // taken down before its rows are made: made with it up, the last rows (the main menu's Restart)
    // never draw. fr_menu_jug_fit puts it back afterwards if the page left room.
    if ( 4 + n * 2 + 2 > fr_menu_jug_room_max() )
        self fr_menu_jug_down();

    if ( sel >= n )
        sel = 0;

    // Never on a heading or a Leaderboard record: the row after it.
    for ( k = 0; k < n && ( self.fr_menu_items[sel].type == "heading" || self.fr_menu_items[sel].type == "lb" ); k++ )
        sel = ( sel + 1 ) % n;

    self.fr_menu_sel = sel;

    // Row positions, with a gap (and a faint line) between sections.
    gap = 10;
    ys = [];
    seps = [];
    y = 68;  // (under the title, the room's line and the records line)

    for ( i = 0; i < n; i++ )
    {
        if ( i > 0 && self.fr_menu_items[i].section != self.fr_menu_items[i - 1].section )
        {
            seps[seps.size] = y + int( gap / 2 ) - 1;
            y = y + gap;
        }

        ys[i] = y;
        y = y + 20;
    }

    height = y + 76;  // footer, plus room for the version in the corner

    if ( self fr_menu_can_restart() )
        height = height + 32;  // the Restart line
    top = 0 - int( height / 2 );
    rows_end = top + y;
    self.fr_menu_row_ys = [];

    for ( i = 0; i < n; i++ )
        self.fr_menu_row_ys[i] = top + ys[i];

    for ( i = 0; i < self.fr_menu_seps.size; i++ )
    {
        if ( i < seps.size )
        {
            self.fr_menu_seps[i].y = top + seps[i];
            self.fr_menu_seps[i].fr_alpha = 0.12;
        }
        else
            self.fr_menu_seps[i].fr_alpha = 0;
    }

    self.fr_menu_bg setshader( "white", self.fr_menu_w, height );
    self.fr_menu_bg.y = top;
    self.fr_menu_bg.fr_alpha = 0.8;
    self.fr_menu_accent.y = top;
    self.fr_menu_accent.fr_alpha = 1;

    // The long main-menu title is drawn a little smaller so it fits the panel.
    self.fr_menu_title_t.fontscale = 1.6;

    if ( menu != "zombies" && menu != "lb" && menu != "challenges" && menu != "all_rooms" && menu != "zones" && !issubstr( menu, "map_" ) && !issubstr( menu, "rzones_" ) )
        self.fr_menu_title_t.fontscale = 1.3;

    self.fr_menu_title_t settext( fr_menu_title( menu ) );
    self.fr_menu_title_t.y = top + 9;
    self.fr_menu_title_t.fr_alpha = 1;

    // The challenge (and its zone if one is on), and under it your personal best there, if you have
    // one; whether its records are kept is the dot, bottom left.
    self.fr_menu_sub.y = top + 37;
    self.fr_menu_pb.fr_alpha = 0;
    pb = "";

    if ( isdefined( level.fr_ch ) )
    {
        if ( !level.fr_setup_mode )
            pb = fr_pb_line();

        self.fr_menu_sub settext( fr_challenge_title() );
    }
    else
        self.fr_menu_sub settext( "No challenge on this map" );

    if ( pb != "" )
    {
        self.fr_menu_sub.y = top + 30;
        self.fr_menu_pb settext( pb );
        self.fr_menu_pb.y = top + 47;
        self.fr_menu_pb.fr_alpha = 1;
    }

    self.fr_menu_sub.fr_alpha = 0.9;
    self.fr_menu_div1.y = top + 62;
    self.fr_menu_div1.fr_alpha = 0.15;
    self.fr_menu_div2.y = rows_end + 5;
    self.fr_menu_div2.fr_alpha = 0.15;
    self.fr_menu_desc.y = rows_end + 12;
    self.fr_menu_desc.fr_alpha = 1;
    self.fr_menu_foot_bg.y = rows_end + 30;
    self.fr_menu_foot_bg.fr_alpha = 0.07;
    self.fr_menu_foot1.y = rows_end + 35;
    self.fr_menu_foot1.fr_alpha = 1;
    self.fr_menu_restart.y = rows_end + 84;  // under the controls' box
    self.fr_menu_restart.fr_alpha = 0;

    if ( self fr_menu_can_restart() )
        self.fr_menu_restart.fr_alpha = 1;
    self.fr_menu_ver.y = top + height - 3;
    self.fr_menu_ver.fr_alpha = 1;
    self.fr_menu_rec_dot.y = top + height - 9;  // (its middle level with the words' middle)
    self.fr_menu_rec.y = top + height - 3;
    self.fr_menu_rec_dot.fr_alpha = 0;
    self.fr_menu_rec.fr_alpha = 0;

    if ( isdefined( level.fr_ch ) )
    {
        why = fr_records_off_why();
        self.fr_menu_rec_dot.color = ( 0.3, 0.9, 0.4 );
        self.fr_menu_rec settext( "Records On" );

        if ( why != "" )
        {
            self.fr_menu_rec_dot.color = ( 1, 0.25, 0.2 );
            self.fr_menu_rec settext( "Records Off - " + why );
        }

        self.fr_menu_rec_dot.fr_alpha = 1;
        self.fr_menu_rec.fr_alpha = 1;
    }

    for ( i = 0; i < self.fr_menu_rows.size; i++ )
    {
        row = self.fr_menu_rows[i];

        if ( i >= n )
        {
            self fr_menu_row_clear( row );
            continue;
        }

        self fr_menu_row_label( row );
        row.label.fontscale = 1.3;
        row.label.y = self.fr_menu_row_ys[i] + 10;  // (its value follows it, fr_menu_row_value)
        row.label settext( self.fr_menu_items[i].label );
        row.label.color = ( 1, 1, 1 );

        // On the left, or centred in the panel (a heading with .centred).
        row.label.alignx = "left";
        row.label.x = 16 - self.fr_menu_w / 2;

        if ( is_true( self.fr_menu_items[i].centred ) )
        {
            row.label.alignx = "center";
            row.label.x = 0;
        }

        // A heading (and the other maps' folders): smaller, in the menu's orange. A centred one: in the
        // grey of the main rooms' map names.
        if ( self.fr_menu_items[i].type == "heading" || is_true( self.fr_menu_items[i].small ) )
        {
            row.label.fontscale = 1.1;
            row.label.color = ( 1, 0.5, 0 );

            if ( is_true( self.fr_menu_items[i].centred ) )
                row.label.color = ( 0.6, 0.62, 0.65 );
        }

        // One that can't be picked now (a co-op only zone, solo): greyed out.
        if ( is_true( self.fr_menu_items[i].locked ) )
            row.label.color = ( 0.45, 0.46, 0.48 );

        // A Leaderboard row's label: grey (white on the highlight: fr_menu_refresh).
        if ( self.fr_menu_items[i].type == "lb" )
            row.label.color = ( 0.6, 0.62, 0.65 );
    }

    self.fr_menu_bar.fr_alpha = 0.9;
    self.fr_menu_bar.y = self.fr_menu_row_ys[sel] + 1;
    self.fr_menu_last_sel = -1;
    self.fr_menu_fading = fade_in;
    self fr_menu_refresh( 0 );
    self.fr_menu_fading = 0;
    elems = self fr_menu_all_elems();

    for ( i = 0; i < elems.size; i++ )
    {
        e = elems[i];

        if ( fade_in )
            e fadeovertime( 0.12 );

        e.alpha = e.fr_alpha;
    }
}

// Values, arrows, highlight and description. slide = move the highlight smoothly.
fr_menu_refresh( slide )
{
    n = self.fr_menu_items.size;
    sel = self.fr_menu_sel;

    for ( i = 0; i < self.fr_menu_rows.size; i++ )
    {
        row = self.fr_menu_rows[i];

        if ( i >= n )
            continue;  // (taken down, fr_menu_show)

        item = self.fr_menu_items[i];
        selected = i == sel;

        if ( item.type == "heading" )
        {
            self fr_menu_set_alpha( row.label, 0.9 );
            self fr_menu_row_value( row, 0 );
            self fr_menu_row_mid( row, 0 );
            continue;
        }

        if ( selected )
            self fr_menu_set_alpha( row.label, 1 );
        else
            self fr_menu_set_alpha( row.label, 0.85 );

        // A Leaderboard row's grey label: white on the highlight.
        if ( item.type == "lb" )
        {
            if ( selected )
                row.label.color = ( 1, 1, 1 );
            else
                row.label.color = ( 0.6, 0.62, 0.65 );
        }

        // An orange label turns white on the orange highlight.
        if ( is_true( item.small ) )
        {
            if ( selected )
                row.label.color = ( 1, 1, 1 );
            else
                row.label.color = ( 1, 0.5, 0 );
        }

        // A record setting off its default, and the folder holding it (fr_menu_change_color).
        tint = fr_menu_change_color( item.key );

        if ( isdefined( tint ) )
        {
            if ( selected )
                row.label.color = ( 1, 1, 1 );
            else
                row.label.color = tint;
        }

        self fr_menu_draw_value( row, item, selected );
    }

    // The selected label grows a little, the previous one shrinks back.
    if ( self.fr_menu_last_sel != sel )
    {
        if ( self.fr_menu_last_sel >= 0 && self.fr_menu_last_sel < n )
        {
            old = self.fr_menu_rows[self.fr_menu_last_sel].label;
            old changefontscaleovertime( 0.1 );
            old.fontscale = 1.3;

            if ( is_true( self.fr_menu_items[self.fr_menu_last_sel].small ) )
                old.fontscale = 1.1;
        }

        cur = self.fr_menu_rows[sel].label;
        cur changefontscaleovertime( 0.1 );
        cur.fontscale = 1.45;

        if ( is_true( self.fr_menu_items[sel].small ) )
            cur.fontscale = 1.25;
        self.fr_menu_last_sel = sel;
    }

    bar_y = self.fr_menu_row_ys[sel] + 1;

    if ( slide )
        self.fr_menu_bar moveovertime( 0.07 );

    self.fr_menu_bar.y = bar_y;

    item = self.fr_menu_items[sel];
    desc = item.desc;

    self.fr_menu_desc settext( desc );

    // (A value coming or going changes how much of the pool the page holds.)
    self fr_menu_jug_fit();
}

// The label colour of a row that counts for records (the settings fr_nondefault_text checks): pale orange
// for a setting off its default, orange for the Zombies folder holding one, white otherwise. Other rows:
// undefined. Goes by what's chosen in the menu now, including what's waiting for a restart.
fr_menu_change_color( key )
{
    if ( !isdefined( level.fr_ch ) )
        return undefined;

    white = ( 1, 1, 1 );
    pale = ( 1, 0.76, 0.5 );

    if ( key == "zombies" )
    {
        if ( fr_menu_setting_changed( "walkers" ) || fr_menu_setting_changed( "speed" ) || fr_menu_setting_changed( "round" ) || fr_menu_setting_changed( "health" ) || fr_menu_setting_changed( "magic" ) || fr_menu_setting_changed( "power" ) )
            return ( 1, 0.5, 0 );

        return white;
    }

    if ( key != "round" && key != "health" && key != "magic" && key != "power" && key != "walkers" && key != "speed" )
        return undefined;

    if ( fr_menu_setting_changed( key ) )
        return pale;

    return white;
}

fr_menu_setting_changed( key )
{
    ch = level.fr_ch;
    d = ch.defaults;

    switch ( key )
    {
        case "round":
            default_round = d["round"];

            // (By player count and not changed in the menu: still the default when someone has left.)
            if ( default_round < 0 && level.fr_round_auto && level.fr_start_round == level.fr_loaded_round )
                return 0;

            if ( default_round < 0 )
                default_round = fr_auto_round();

            return level.fr_start_round != default_round;
        case "health":
            return level.fr_health_setting != fr_zone_default( ch, level.fr_zone, "health" );
        case "magic":
            return level.fr_magic_setting != d["magic"];
        case "power":
            return isdefined( d["power"] ) && level.fr_power_setting != d["power"];
        case "walkers":
            return level.fr_walkers_on != fr_zone_default( ch, level.fr_zone, "walkers" );
        case "speed":
            return level.fr_speed_setting != d["speed"];
    }

    return 0;
}

fr_colors_same( a, b )
{
    return a[0] == b[0] && a[1] == b[1] && a[2] == b[2];
}

// While the menu is fading in, only the target is stored; fr_menu_show() fades everything to it.
fr_menu_set_alpha( e, a )
{
    e.fr_alpha = a;

    if ( !is_true( self.fr_menu_fading ) )
        e.alpha = a;
}

fr_menu_draw_value( row, item, selected )
{
    // A Leaderboard record's round, in its own column (fr_menu_row_mid): orange, white on the highlight.
    if ( isdefined( item.round ) )
    {
        self fr_menu_row_mid( row, 1 );
        row.mid settext( item.round );
        row.mid.color = ( 1, 0.55, 0.1 );

        if ( selected )
            row.mid.color = ( 1, 1, 1 );

        self fr_menu_set_alpha( row.mid, 1 );
    }
    else
        self fr_menu_row_mid( row, 0 );

    on_color = ( 0.4, 0.9, 0.45 );
    off_color = ( 0.6, 0.62, 0.65 );
    white = ( 1, 1, 1 );
    color = white;
    text = "";
    number = undefined;

    switch ( item.key )
    {
        case "challenges":
            if ( isdefined( level.fr_ch ) )
                text = level.fr_ch.name;
            else
                text = "None";

            break;
        case "zones":
            text = fr_zone_name();
            break;
        case "lb":
            text = item.value;

            if ( is_true( item.dim ) )
                color = off_color;

            break;
        case "round":
            number = level.fr_start_round;
            break;
        case "health":
            text = fr_hits( level.fr_health_setting ) + " (" + level.fr_health_setting + ")";
            break;
        case "speed":
            text = level.fr_speed_names[level.fr_speed_setting];
            break;
        case "gfx_look":
            names = fr_look_mode_names();
            text = names[self fr_look_mode()];
            break;
        case "gfx_char":
            text = self [[ level.ch_char_name ]]();
            break;
        case "side0":
        case "side1":
        case "side2":
        case "side3":
            text = level.fr_side_names[level.fr_sides[item.side]];

            if ( level.fr_sides[item.side] == 0 )
                color = off_color;

            break;
        case "walkers":
        case "powerups":
        case "magic":
        case "power":
        case "backspeed":
            on = fr_menu_bool_value( item.key );

            if ( on )
            {
                text = "ON";
                color = on_color;
            }
            else
            {
                text = "OFF";
                color = off_color;
            }

            break;
        default:
            if ( isdefined( level.fr_hud_items[item.key] ) || item.key == "gfx_hq" || item.key == "gfx_shadow" || item.key == "gfx_flash" || item.key == "gfx_vanilla" )
            {
                if ( self fr_menu_player_bool( item.key ) )
                {
                    text = "ON";
                    color = on_color;
                }
                else
                {
                    text = "OFF";
                    color = off_color;
                }
            }
            else if ( item.type == "zone" )
            {
                if ( item.zone == level.fr_zone && ( !isdefined( item.ch ) || item.ch.id == level.fr_ch.id ) )
                {
                    text = "Playing";
                    color = on_color;
                }
                else if ( is_true( item.locked ) )
                {
                    text = "Co-op";
                    color = off_color;
                }
            }
            else if ( item.type == "challenge" )
            {
                if ( isdefined( level.fr_ch ) && item.ch.id == level.fr_ch.id )
                {
                    text = "Playing";
                    color = on_color;
                }
                else if ( is_true( item.show_map ) )
                {
                    // A main room: its map, in grey.
                    text = item.ch.mapname;
                    color = off_color;
                }
            }
            else if ( item.type == "sub" && isdefined( level.fr_ch ) )
            {
                // The folder the room being played is in (All Rooms only for a room not on the Challenge
                // page, where a main room shows Playing on its own row).
                if ( ( item.key == "all_rooms" && !fr_is_main_room( level.fr_ch ) ) || item.key == "map_" + fr_menu_group( level.fr_ch.mapkey ) )
                {
                    text = "Playing";
                    color = on_color;
                }
            }

            break;
    }

    if ( isdefined( number ) )
        text = "" + number;

    // Selected setting: < value >.  Sub-menus end in >; one with nothing else to show only while it's
    // selected, so the main menu (11 rows since Graphics) stays inside the HUD element pool and its
    // last row, Restart, still draws.
    if ( item.type == "sub" )
    {
        if ( text != "" )
            text = text + "   >";
        else if ( selected )
            text = ">";
    }
    else if ( selected && ( item.type == "bool" || item.type == "list" ) )
        text = "<  " + text + "  >";

    // Nothing to show (Reset, Restart until it's needed, a room you're not on): no element for it.
    if ( text == "" )
    {
        self fr_menu_row_value( row, 0 );
        return;
    }

    self fr_menu_row_value( row, 1 );
    row.value settext( text );

    // (Values keep their size from page to page: set every time. Leaderboard records smaller, smaller
    // again for a long list of names; not under 1, which draws huge.)
    row.value.fontscale = 1.3;

    if ( item.type == "lb" )
    {
        row.value.fontscale = 1.15;

        if ( text.size > 26 )
            row.value.fontscale = 1;
    }

    // A setting off its default is pale orange all along its row.
    tint = fr_menu_change_color( item.key );

    if ( isdefined( tint ) && item.type != "sub" && !fr_colors_same( tint, white ) )
        color = tint;

    // Coloured values would be hard to read on the orange highlight.
    if ( selected )
        row.value.color = white;
    else
        row.value.color = color;

    self fr_menu_set_alpha( row.value, 1 );
}

// A player's own on / off setting (Graphics or HUD).
fr_menu_player_bool( key )
{
    if ( key == "gfx_hq" || key == "gfx_shadow" )
        return self fr_gfx_bool( key );

    // With the player shadow on the game draws no muzzle flash (tested 2026-11-08), so the two are one
    // setting: Muzzle Flash on = Player Shadow off.
    if ( key == "gfx_flash" )
        return !self fr_gfx_bool( "gfx_shadow" );

    if ( key == "gfx_vanilla" )
        return fr_look_vanilla();

    return self fr_hud_menu_value( key );
}

fr_menu_bool_value( key )
{
    if ( key == "walkers" )
        return level.fr_walkers_on;

    if ( key == "powerups" )
        return level.fr_powerups_on;

    if ( key == "power" )
        return level.fr_power_setting;

    // (Saved for every room; on unless set to 0.)
    if ( key == "backspeed" )
    {
        d = fr_get( key );
        return !isdefined( d ) || d != "0";
    }

    return level.fr_magic_setting;
}

// ------------------------------------------------------------------
//  Graphics (each player's own)
//    Saved on the server per player, so they carry over through restarts of this game session.
//    Highest Quality also has the level of detail and sun shadow quality (fr_gfx_hq_dvars).
// ------------------------------------------------------------------

fr_gfx_key( name )
{
    return "fr_gfx_" + name + "_" + self getguid();
}

// Highest Quality (from HIGHER_QUALITY.cfg) and what turning it off puts back (the game's defaults).
// (r_lightTweakSunLight is left out: it's the sun's brightness, not a quality setting, and 0 turns
// the sunlight off.)
fr_gfx_hq_dvars( on )
{
    d = [];

    // Level of detail: models keep their most detailed version at any distance (no pop-in), the
    // distance as far as it goes, the scale at its lowest and the game's automatic, FPS-based scale off
    // so it can't raise it again. Sun shadows: quality 2, one above the game's own highest (1, which
    // turning it off puts back).
    d["r_lodScaleRigid"] = "1";
    d["r_lodScaleSkinned"] = "1";
    d["r_autoLodScale"] = "0";

    if ( on )
    {
        d["r_texFilterMipMode"] = "Force Trilinear";
        d["r_texFilterAnisoMin"] = "16";
        d["r_texFilterAnisoMax"] = "16";
        d["r_lodBiasRigid"] = "-1000";
        d["r_lodBiasSkinned"] = "-1000";
        d["sm_sunQuality"] = "2";
        // (High quality bloom: without it the glow of small bright lights, the Diner's ceiling lights,
        // broke into blobs that crawled across them as the player moved. The user, 2026-11-10.)
        d["r_bloomHiQuality"] = "1";
    }
    else
    {
        d["r_texFilterMipMode"] = "Unchanged";
        d["r_texFilterAnisoMin"] = "1";
        d["r_texFilterAnisoMax"] = "16";
        d["r_lodBiasRigid"] = "0";
        d["r_lodBiasSkinned"] = "0";
        d["sm_sunQuality"] = "1";
        d["r_bloomHiQuality"] = "0";
    }

    return d;
}

// On until the player turns it off (both start on for everyone).
fr_gfx_bool( key )
{
    // Player Shadow is off unless it's been turned on: with it on the game draws no muzzle flash (and
    // your name rides on the shadow's body in Theater), and the flash is the better default (the user,
    // 2026-11-15). Everything else is on unless turned off.
    if ( key == "gfx_shadow" )
        return getdvar( self fr_gfx_key( key ) ) == "1";

    return getdvar( self fr_gfx_key( key ) ) != "0";
}

fr_gfx_set_bool( key, on )
{
    if ( on )
        setdvar( self fr_gfx_key( key ), "1" );
    else
        setdvar( self fr_gfx_key( key ), "0" );

    self fr_gfx_apply_bool( key, on );
}

fr_gfx_apply_bool( key, on )
{
    if ( key == "gfx_shadow" )
    {
        if ( on )
            self fr_gfx_dvar( "r_enablePlayerShadow", "1" );
        else
            self fr_gfx_dvar( "r_enablePlayerShadow", "0" );

        return;
    }

    d = fr_gfx_hq_dvars( on );
    keys = getarraykeys( d );

    for ( i = 0; i < keys.size; i++ )
        self fr_gfx_dvar( keys[i], d[keys[i]] );
}

// The host's game is the server's, so it's set there directly too (like the map look).
fr_gfx_dvar( name, value )
{
    self setclientdvar( name, value );

    if ( self fr_is_host() )
        setdvar( name, value );
}

// ------------------------------------------------------------------
//  Map look (for everyone in the game)
//    Each map has the mod's own vision set, storage\t6\raw\vision\bfr_look_<mapname>.vision, and the
//    same again as bfr_look_<mapname>_b.vision (fr_look_think). Every player needs these files.
//    They start as copies of the map's main vision set (Tranzit: zm_transit_base_off, Die Rise:
//    zm_highrise, Buried: zm_buried, MOTD: zm_prison, Nuketown: zm_nuked), to tune per map.
//    Vanilla Look (the host's, Graphics page): the mod doesn't set a vision set at all, so each area
//    has its own as normal. It applies on the next restart: once the mod has set one, the game's own
//    only come back as players move between areas.
//    (The Look is each player's, through BFR_look.csc. No custom fog: the Redux cfgs' z_fog dvars don't
//    exist here, r_fog with r_fogTweak does nothing, and neither setvolfog nor the client script's
//    setClientVolumetricFog changed anything in a test: SetWorldFogActiveBank does, between the map's
//    own fog banks only. r_zfar works but didn't look good.)
// ------------------------------------------------------------------

// The map's look file, or undefined on a map without one.
fr_look_name()
{
    // PAUSED (2026-10-31): the looks aren't tuned yet, so the game keeps its own (no Vanilla Look row
    // either). Take this out to pick it back up.
    if ( !fr_look_ready() )
        return undefined;

    map = getdvar( "mapname" );

    switch ( map )
    {
        case "zm_transit":
        case "zm_highrise":
        case "zm_buried":
        case "zm_prison":
        case "zm_nuked":
            return "bfr_look_" + map;
        default:
            return undefined;
    }
}

fr_look_ready()
{
    return 0;
}

// Kept through restarts this session (dvar fr_vanilla_look).
fr_look_vanilla()
{
    return getdvar( "fr_vanilla_look" ) == "1";
}

fr_look_set_vanilla( on )
{
    if ( on )
        setdvar( "fr_vanilla_look", "1" );
    else
        setdvar( "fr_vanilla_look", "0" );
}

// What this game started with (fr_restart_pending: a change needs a restart).
fr_look_loaded()
{
    if ( !isdefined( level.fr_look_loaded ) )
        level.fr_look_loaded = fr_look_vanilla();

    return level.fr_look_loaded;
}

// Look (the host's, Graphics page, for everyone, on restart): 0 Vanilla (the game's own, or the map
// look while that's on), 1 Neutral (the default: bfr_clean.vision, neutral colours and good contrast),
// 2 Night (bfr_night.vision: Bus Depot outside's set with less colour, its colour matrices x 0.65; and
// the sun turned to moonlight, fr_night_*). Each has a _b copy (fr_look_think). They're in the mod
// (mod.ff), so every player needs the mod. Kept through restarts this session (dvar fr_look_mode).
fr_look_mode_names()
{
    return array( "Vanilla", "Neutral", "Night" );
}

fr_look_mode()
{
    key = self fr_look_key();

    if ( getdvar( key ) == "" )
        return 1;

    return getdvarint( key );
}

// The host's is the lobby's Look row; everyone else's is kept by their id.
fr_look_key()
{
    if ( self fr_is_host() )
        return "fr_look_mode";

    return self fr_gfx_key( "look" );
}

fr_look_set_mode( mode )
{
    setdvar( self fr_look_key(), "" + mode );
    self fr_look_apply();
}

// This player's Look, now: their sun and sky, and their vision set (BFR_look.csc keeps it on).
fr_look_apply()
{
    mode = self fr_look_mode();
    // The sun's flare and glare stay in Neutral (user, 2026-11-08: off for Night only), except Die
    // Rise's Neutral, which has the sun and sky of the user's own Die Rise cfg.
    self fr_night_apply( mode == 2, mode == 1 && getdvar( "mapname" ) == "zm_highrise" );
    self.fr_look_vision = "";

    if ( mode == 1 )
        self.fr_look_vision = fr_clean_name();
    else if ( mode == 2 )
        self.fr_look_vision = fr_night_name();

    // TranZit's Diner and Garage on Neutral: the sky brighter than the map's (the fog bank held there
    // dims it). fr_night_apply has just put the map's own back for every other look.
    if ( mode == 1 && self.fr_look_vision == "bfr_clean_transit" )
    {
        van = fr_night_vanilla();

        for ( i = 2; i < 4; i++ )
        {
            if ( van[i] != "-" )
                self fr_gfx_dvar( fr_night_dvars()[i], "" + getdvarfloat( fr_night_van_key( i ) ) * 1.5 );
        }
    }

    if ( !is_true( self.afterlife_visionset ) )
        self fr_gfx_dvar( "bfr_look", self.fr_look_vision );

    // (This room's Neutral and Night, for the Look row in a film's Esc menu: bfrfilmseek.lua.)
    self setclientdvar( "bfr_look_neutral", fr_clean_name() );
    self setclientdvar( "bfr_look_night", fr_night_name() );
}

// Night's moonlight: the map's own sun, cooler and dimmer (each player's, set on spawning; any other
// look puts the map's own back, as a restart doesn't). The map's own values are read off the server
// the first time on each map and kept in dvars, so a restart with Night on doesn't read the night
// values back as the map's.
fr_night_dvars()
{
    return strtok( "r_lightTweakSunLight,r_lightTweakSunColor,r_sky_intensity_factor0,r_sky_intensity_factor1", "," );
}

fr_night_van_key( i )
{
    return "fr_night_v4_" + getdvar( "mapname" ) + "_" + i;
}

// The map's own values ("-" where the server hasn't got that setting: left alone).
fr_night_vanilla()
{
    if ( isdefined( level.fr_night_van ) )
        return level.fr_night_van;

    names = fr_night_dvars();
    van = [];

    for ( i = 0; i < names.size; i++ )
    {
        saved = getdvar( fr_night_van_key( i ) );

        if ( saved == "" )
        {
            saved = getdvar( names[i] );

            if ( saved == "" )
                saved = "-";

            setdvar( fr_night_van_key( i ), saved );
        }

        van[i] = saved;
    }

    level.fr_night_van = van;
    return van;
}

fr_night_values()
{
    // Moonlight is really a warm ~4100K, but at night our eyes see it as a pale silver-blue, which is
    // how films and games light it: #A9C7EB, at strength 3 (the user's pick).
    moon_color = "0.663 0.78 0.922";
    van = fr_night_vanilla();
    v = [];
    v[0] = "3";
    v[1] = moon_color;

    // The sky much darker too: its brightness at this much of the map's own (0 is black).
    sky_dim = 0.1;  // 10% (the user's pick)

    for ( i = 2; i < 4; i++ )
    {
        v[i] = "-";

        if ( van[i] != "-" )
            v[i] = "" + getdvarfloat( fr_night_van_key( i ) ) * sky_dim;
    }

    return v;
}

// The moonlight (or the map's own sun back), on one player. sun_off: no sun in the sky (Die Rise's
// Neutral too).
fr_night_apply( on, sun_off )
{
    names = fr_night_dvars();

    if ( on )
        vals = fr_night_values();
    else
        vals = fr_night_vanilla();

    for ( i = 0; i < names.size; i++ )
    {
        if ( vals[i] != "-" )
            self fr_gfx_dvar( names[i], vals[i] );
    }

    // No sun in the sky at night or in Neutral (its bright flare): the sun's sprite, its flare and its
    // glare off (the sun's settings from these dvars instead of the map's), so the sky is just the
    // map's. Default gives the map's own back.
    if ( on || is_true( sun_off ) )
    {
        self fr_gfx_dvar( "r_sun_from_dvars", "1" );
        self fr_gfx_dvar( "r_sunsprite_size", "0" );
        self fr_gfx_dvar( "r_sunflare_max_alpha", "0" );
        // (Its size to nothing too: from these dvars the flare had no image, and showed as a black
        // square growing and shrinking with how near you looked to the sun.)
        self fr_gfx_dvar( "r_sunflare_min_size", "0" );
        self fr_gfx_dvar( "r_sunflare_max_size", "0" );
        self fr_gfx_dvar( "r_sunglare_max_lighten", "0" );
        self fr_gfx_dvar( "r_sunblind_max_darken", "0" );
        // (Nuketown's big glow round the sun is its own lens-flare effect, not this: a black image
        // over its sprite in storage\t6\images hides it, in every look.)
        // No sun haze: the fog's glow toward the sun off, its own value kept to put back.
        if ( !isdefined( level.fr_fog_sun_opacity ) )
            level.fr_fog_sun_opacity = getdvar( "r_fogSunOpacity" );

        self fr_gfx_dvar( "r_fogSunOpacity", "0" );
    }
    else
    {
        self fr_gfx_dvar( "r_sun_from_dvars", "0" );

        if ( isdefined( level.fr_fog_sun_opacity ) && level.fr_fog_sun_opacity != "" )
            self fr_gfx_dvar( "r_fogSunOpacity", level.fr_fog_sun_opacity );
    }

    // TranZit's other sky at night (the user's pick: r_skyTransition 1). Everywhere else, and in the
    // other looks, the normal sky: set back every time, as the dvar stays on through restarts (Nuketown
    // had it for a try, and the user didn't want its flipped sky).
    if ( on && issubstr( getdvar( "mapname" ), "zm_transit" ) )
        self fr_gfx_dvar( "r_skyTransition", "1" );
    else if ( getdvar( "mapname" ) != "zm_moon" )  // (Moon's own scripts set it)
        self fr_gfx_dvar( "r_skyTransition", "0" );

    // Die Rise's Neutral: the sun and sky of the user's own Die Rise cfg ("Die Rise - REMASTERED"): no
    // sunlight, the other sky turned to 116 at brightness 1 (the user's pick, not the cfg's 1.33), no lens flares. Any other look puts
    // the map's own back (the sun and sky brightness above, these from what they were).
    if ( getdvar( "mapname" ) != "zm_highrise" )
        return;

    names = strtok( "r_skyRotation,flareDisableEffects,r_superFlareDraw", "," );

    // (Read the first time this session and kept in dvars, so a restart doesn't read ours back as the map's.)
    if ( !isdefined( level.fr_hr_sky_van ) )
    {
        level.fr_hr_sky_van = [];

        for ( i = 0; i < names.size; i++ )
        {
            if ( getdvar( "fr_hr_van_" + i ) == "" )
                setdvar( "fr_hr_van_" + i, getdvar( names[i] ) + " " );  // (a space so an empty one still counts as read)

            kept = getdvar( "fr_hr_van_" + i );
            level.fr_hr_sky_van[i] = getsubstr( kept, 0, kept.size - 1 );
        }
    }

    if ( is_true( sun_off ) )
    {
        self fr_gfx_dvar( "r_lightTweakSunLight", "0" );
        self fr_gfx_dvar( "r_lightTweakSunColor", "0 0 0" );
        self fr_gfx_dvar( "r_sky_intensity_factor0", "1" );
        self fr_gfx_dvar( "r_sky_intensity_factor1", "1" );
        self fr_gfx_dvar( "r_skyTransition", "1" );
        self fr_gfx_dvar( "r_skyRotation", "116" );
        self fr_gfx_dvar( "flareDisableEffects", "1" );
        self fr_gfx_dvar( "r_superFlareDraw", "0" );
        return;
    }

    for ( i = 0; i < names.size; i++ )
    {
        if ( level.fr_hr_sky_van[i] != "" )
            self fr_gfx_dvar( names[i], level.fr_hr_sky_van[i] );
    }
}

// Neutral's vision set: a room's own where the game's look for it is already right but for its colour
// (bfr_clean_<room>: the area's own set with its colour cast taken out, same brightness), otherwise
// bfr_clean.
fr_clean_name()
{
    if ( isdefined( level.fr_ch ) && level.fr_ch.id == "topbarn" )
        return "bfr_clean_topbarn";  // Farm inside (zm_transit_farm_int_off)

    if ( isdefined( level.fr_ch ) && level.fr_ch.id == "candy" )
        return "bfr_clean_candy";  // bfr_clean with Buried's own bloom

    // (The Diner: bfr_clean with its bloom at half. The full bloom shimmered on the Diner's lights as
    // the player moved: the user, 2026-11-10.)
    if ( isdefined( level.fr_ch ) && level.fr_ch.id == "diner" )
        return "bfr_clean_diner";

    // (The Church: the same half bloom. The full bloom blew out the sunlight through its windows: the
    // user, 2026-11-21.)
    if ( isdefined( level.fr_ch ) && level.fr_ch.id == "church" )
        return "bfr_clean_church";

    if ( isdefined( level.fr_ch ) && level.fr_ch.id == "corridor" )
        return "bfr_clean_corridor";  // Die Rise's ungraded set with its green-yellow cast taken out, leaning blue-grey

    if ( getdvar( "mapname" ) == "zm_highrise" )
        return "bfr_clean_highrise";

    if ( getdvar( "mapname" ) == "zm_prison" )
        return "bfr_clean_prison";  // Mob ungraded: its own bloom, its glow tints made grey  // Die Rise ungraded: its own bloom, its glow tints made grey

    if ( getdvar( "mapname" ) == "zm_nuked" )
        return "bfr_clean_nuked";  // bfr_clean white-balanced for Nuketown, with its own bloom

    // (TranZit's Diner and Garage use plain bfr_clean with the map's own fog. bfr_clean_transit, with
    // fog bank 2 held by BFR_look.csc so the fog didn't change at doors, was tried 2026-11-08 and
    // dropped: that fog is thicker and redder, and the user preferred the original.)
    return "bfr_clean";
}

// Night's vision set: bfr_night, or a room's own.
fr_night_name()
{
    if ( isdefined( level.fr_ch ) && level.fr_ch.id == "diner" )
        return "bfr_night_diner";  // bfr_night with saturation 1.6, purple highlights and purple bloom (the user's pick for the Diner room only)

    if ( getdvar( "mapname" ) == "zm_highrise" )
        return "bfr_night_highrise";  // the earlier Night: moonlight blue all through, saturation 0.6

    return "bfr_night";
}

// (Not a cooler sun for a room: the map's fog keeps its own colour, so the sunlit parts and the fog
// came out two different colours. The vision set cools both together instead.)

// Mob of the Dead: while this player's in Afterlife, their Look stops or it covers Afterlife's own (only
// the blue would show). Afterlife's vision set, already covered by then, is switched off and on again
// so their game puts it back up.
fr_look_afterlife_watch()
{
    self endon( "disconnect" );

    if ( getdvar( "mapname" ) != "zm_prison" || is_true( self.fr_look_afterlife_on ) )
        return;

    self.fr_look_afterlife_on = 1;
    was = 0;

    for ( ;; )
    {
        wait 0.05;
        now = is_true( self.afterlife_visionset );

        if ( now == was )
            continue;

        was = now;

        if ( now )
        {
            self fr_gfx_dvar( "bfr_look", "" );
            self thread fr_afterlife_vision_again();
        }
        else if ( isdefined( self.fr_look_vision ) )
        {
            self fr_gfx_dvar( "bfr_look", self.fr_look_vision );
        }
    }
}

fr_afterlife_vision_again()
{
    self endon( "disconnect" );
    wait 0.1;

    if ( !is_true( self.afterlife_visionset ) )
        return;

    maps\mp\_visionset_mgr::vsmgr_deactivate( "visionset", "zm_afterlife", self );
    wait 0.05;

    if ( is_true( self.afterlife_visionset ) )
        maps\mp\_visionset_mgr::vsmgr_activate( "visionset", "zm_afterlife", self );
}

// On spawning: the player's Graphics settings put back (Highest Quality and the player shadow start on
// until they turn them off), and the Look's sun. Its vision set starts with the first player in.
fr_gfx_apply_saved()
{
    self endon( "disconnect" );
    wait 0.1;
    self fr_gfx_apply_bool( "gfx_hq", self fr_gfx_bool( "gfx_hq" ) );
    self fr_gfx_apply_bool( "gfx_shadow", self fr_gfx_bool( "gfx_shadow" ) );
    self fr_look_apply();
    self thread fr_look_afterlife_watch();
    self fr_menu_dpad_set( 0 );  // (Nothing left on from before a restart.)

    // (Replaced wall-buys' chalks, for a player coming in late; nothing left over from another map.)
    if ( isdefined( level.fr_wb_hidden ) )
        self fr_gfx_dvar( "bfr_wb_hide", level.fr_wb_hidden );
    else
        self fr_gfx_dvar( "bfr_wb_hide", "" );

    if ( isdefined( level.fr_wb_shown ) )
        self fr_gfx_dvar( "bfr_wb_show", level.fr_wb_shown );
    else
        self fr_gfx_dvar( "bfr_wb_show", "" );
}

// ==================================================================
//  POWER CORRIDOR  (Die Rise)
//    The hallway next to the power room, above the stairs from the Sliquifier.
//    M14 on the wall, 100 health (no Juggernog), power off by default.
//    The perk elevator beside the hallway always carries Double Tap. It's never below the hallway,
//    so nobody can stand on its roof. Power off: it stays parked one floor up, so the shaft at the
//    hallway is open (fall in and you die). Power on: it comes down to the hallway (buy Double Tap),
//    goes back up a floor, and repeats.
//    Since v1.192 the Corridor's own code is in BFR_corridor.gsc (pc_main, pc_init and what only they
//    use). What's left here under pc_ is what other rooms use too: spawn spots, zombie walls, moved and
//    copied objects, the setup mode's pieces.
// ==================================================================

// In one of the game areas the corridor's spawns come from.
pc_in_corridor_zone( pos )
{
    if ( !isdefined( level.pc_zones ) )
        return 0;

    if ( !isdefined( level.pc_zone_probe ) )
        level.pc_zone_probe = spawn( "script_origin", pos );

    level.pc_zone_probe.origin = pos;

    for ( i = 0; i < level.pc_zones.size; i++ )
    {
        if ( level.pc_zone_probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( level.pc_zones[i], 1 ) )
            return 1;
    }

    return 0;
}

// Where a spawn spot's zombies first stand inside: the floor under the spot (rising or dropping in),
// or just inside its window (climbing in).
pc_spot_entry( spot )
{
    pos = spot.origin;
    start = pos + ( 0, 0, 32 );

    if ( isdefined( spot.script_noteworthy ) && issubstr( spot.script_noteworthy, "faller" ) )
        start = pos - ( 0, 0, 32 );
    else if ( !pc_spot_rises( spot ) && !( isdefined( spot.script_string ) && spot.script_string == "find_flesh" ) )
    {
        goal = pc_spot_goal( spot );

        if ( isdefined( goal ) && isdefined( goal.zbarrier ) )
        {
            // Inside: whichever side of the window is in the corridor's areas (else away from where
            // zombies wait outside it).
            zb = goal.zbarrier;
            fwd = anglestoforward( ( 0, zb.angles[1], 0 ) );

            if ( distance2d( zb.origin, goal.origin ) > 8 && vectordot( ( goal.origin[0] - zb.origin[0], goal.origin[1] - zb.origin[1], 0 ), fwd ) > 0 )
                fwd = fwd * -1;

            if ( !pc_in_corridor_zone( zb.origin + fwd * 80 + ( 0, 0, 40 ) ) && pc_in_corridor_zone( zb.origin - fwd * 80 + ( 0, 0, 40 ) ) )
                fwd = fwd * -1;

            pos = zb.origin + fwd * 80;
            start = pos + ( 0, 0, 40 );
        }
    }

    down = bullettrace( start, start - ( 0, 0, 400 ), 0, undefined );

    if ( down["fraction"] < 1 )
        return down["position"] + ( 0, 0, 4 );

    return pos;
}

// ------------------------------------------------------------------
//  Power
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  The hallway elevator
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  Buildable parts (Sliquifier, Trample Steam, ...): none of them in or right around the corridor.
//  Their spots are filtered before the game places them ("start_zombie_round_logic"), and anything
//  that still lands nearby is taken out once they're placed. The elevator keys are left alone.
// ------------------------------------------------------------------

pc_sliquifier_parts()
{
    while ( !flag( "start_zombie_round_logic" ) )
    {
        if ( isdefined( level.zombie_include_buildables ) && level.zombie_include_buildables.size > 0 )
            break;

        wait 0.05;
    }

    if ( level.pc_spawn_origins.size == 0 )
        return;

    // Before they're placed: drop the nearby spots.
    if ( !flag( "start_zombie_round_logic" ) && isdefined( level.zombie_include_buildables ) )
    {
        names = getarraykeys( level.zombie_include_buildables );

        for ( n = 0; n < names.size; n++ )
        {
            if ( issubstr( names[n], "keys" ) )
                continue;

            b = level.zombie_include_buildables[names[n]];

            if ( !isdefined( b.buildablepieces ) )
                continue;

            for ( i = 0; i < b.buildablepieces.size; i++ )
            {
                piece = b.buildablepieces[i];

                if ( !isdefined( piece.spawns ) )
                    continue;

                keep = [];

                for ( k = 0; k < piece.spawns.size; k++ )
                {
                    if ( !pc_near_corridor( piece.spawns[k].origin ) )
                        keep[keep.size] = piece.spawns[k];
                }

                if ( keep.size > 0 )
                    piece.spawns = keep;
            }
        }
    }

    // After they're placed: keep taking out anything that ends up nearby (checked every second, so
    // it also catches parts that are placed late or respawn).
    flag_wait( "start_zombie_round_logic" );
    level.pc_dbg_removed = 0;

    for ( ;; )
    {
        wait 1;
        pieces = pc_all_pieces();
        nearest = undefined;

        for ( k = 0; k < pieces.size; k++ )
        {
            piece = pieces[k];

            if ( !isdefined( piece.model ) )
                continue;

            if ( pc_near_corridor( piece.model.origin ) )
            {
                piece maps\mp\zombies\_zm_buildables::piece_unspawn();
                level.pc_dbg_removed++;
                continue;
            }

            d = pc_corridor_distance( piece.model.origin );

            if ( !isdefined( nearest ) || d < nearest )
            {
                nearest = d;
                level.pc_dbg_part = piece.modelname + " at " + int( d ) + " units, z " + int( piece.model.origin[2] );
            }
        }

        level.pc_dbg_pieces = pieces.size;
    }
}

// Every placed buildable part except the elevator keys (from the buildable tables and the pieces
// each build spot knows about).
pc_all_pieces()
{
    list = [];

    if ( isdefined( level.buildable_stubs ) )
    {
        for ( i = 0; i < level.buildable_stubs.size; i++ )
        {
            stub = level.buildable_stubs[i];

            if ( !isdefined( stub ) || !isdefined( stub.buildablezone ) || !isdefined( stub.buildablezone.pieces ) )
                continue;

            for ( k = 0; k < stub.buildablezone.pieces.size; k++ )
                list = pc_add_piece( list, stub.buildablezone.pieces[k] );
        }
    }

    if ( isdefined( level.zombie_include_buildables ) )
    {
        names = getarraykeys( level.zombie_include_buildables );

        for ( n = 0; n < names.size; n++ )
        {
            b = level.zombie_include_buildables[names[n]];

            if ( !isdefined( b.buildablepieces ) )
                continue;

            for ( i = 0; i < b.buildablepieces.size; i++ )
                list = pc_add_piece( list, b.buildablepieces[i].generated_piece );
        }
    }

    return list;
}

pc_add_piece( list, piece )
{
    if ( !isdefined( piece ) || !isdefined( piece.modelname ) || issubstr( tolower( piece.modelname ), "key" ) )
        return list;

    for ( i = 0; i < list.size; i++ )
    {
        if ( list[i] == piece )
            return list;
    }

    list[list.size] = piece;
    return list;
}

pc_corridor_distance( pos )
{
    best = undefined;
    keys = getarraykeys( level.pc_spawn_origins );

    for ( i = 0; i < keys.size; i++ )
    {
        d = distance( pos, level.pc_spawn_origins[keys[i]] );

        if ( !isdefined( best ) || d < best )
            best = d;
    }

    return best;
}

// Within 600 units sideways and 200 up or down of any corridor spawn (the floor right below counts).
pc_near_corridor( pos )
{
    keys = getarraykeys( level.pc_spawn_origins );

    for ( i = 0; i < keys.size; i++ )
    {
        o = level.pc_spawn_origins[keys[i]];

        if ( distance2d( pos, o ) < 600 && abs( pos[2] - o[2] ) < 200 )
            return 1;
    }

    return 0;
}

// ------------------------------------------------------------------
//  Spawning
// ------------------------------------------------------------------

// The spawn points in a random order, picked once per game (so every restart shuffles them, and a
// player who bleeds out comes back at the same one). Setup mode keeps them in order: player 1 at
// spawn 1, and so on.
pc_spawn_order()
{
    if ( isdefined( level.pc_spawn_order ) )
        return level.pc_spawn_order;

    if ( is_true( level.cs_double_side ) && !level.fr_setup_mode )
    {
        level.pc_spawn_order = cs_double_side_order();
        return level.pc_spawn_order;
    }

    set = [];

    for ( i = 0; i < level.pc_spawn_slots; i++ )
    {
        if ( isdefined( level.pc_spawn_origins[i] ) )
            set[set.size] = i;
    }

    if ( !level.fr_setup_mode )
        set = array_randomize( set );

    // A room where player 1 always starts at one spawn (level.pc_spawn_first): that one first.
    if ( isdefined( level.pc_spawn_first ) && isinarray( set, level.pc_spawn_first ) )
    {
        first = [];
        first[0] = level.pc_spawn_first;

        for ( i = 0; i < set.size; i++ )
        {
            if ( set[i] != level.pc_spawn_first )
                first[first.size] = set[i];
        }

        set = first;
    }

    level.pc_spawn_order = set;
    return set;
}

pc_spawn_dvar( slot )
{
    if ( slot == 0 )
        return pc_dvar( "pc_spawn" );

    return pc_dvar( "pc_spawn" + ( slot + 1 ) );
}

// A setup-mode dvar's name for the zone being played ("pc_copies", "pc_copies_z1", ...).
pc_dvar( name )
{
    if ( !isdefined( level.pc_dvar_suffix ) )
        return name;

    return name + level.pc_dvar_suffix;
}

// The spawn for player n: their own if it's set, otherwise one of the set ones with a sideways step.
pc_teleport()
{
    self endon( "disconnect" );
    wait 0.05;

    if ( !self pc_place_at_spawn() )
        return;

    flag_wait( "zones_initialized" );
    self fr_enable_my_zone();
}

// Puts the player at their spawn point (0 when there are none).
pc_place_at_spawn()
{
    n = self getentitynumber();
    order = pc_spawn_order();

    if ( order.size == 0 )
        return 0;

    // One player per spawn point. With more players than spawn points, the rest stand next to them:
    // a step to the right, then the left, then further right.
    slot = order[n % order.size];
    k = int( n / order.size );

    // (A spot that's more than one player's, Double Side's sides: the later ones next to it too.)
    for ( j = 0; j < n % order.size; j++ )
    {
        if ( order[j] == slot )
            k++;
    }

    step = 0;

    if ( k > 0 )
    {
        step = 36 * int( ( k + 1 ) / 2 );

        if ( k % 2 == 0 )
            step = 0 - step;
    }

    yaw = level.pc_spawn_yaws[slot];
    spot = level.pc_spawn_origins[slot];

    if ( step != 0 )
    {
        lift = spot + ( 0, 0, 16 );
        spot = playerphysicstrace( lift, lift + anglestoright( ( 0, yaw, 0 ) ) * step );
    }

    // Find the floor from a little above the spot (the saved height can be a bit off).
    // (A room with grating floors, level.fr_spawn_grating (the Warehouse): a player trace, as bullets go
    // through grating and the spawn landed on the floor below, under the walkway, v1.2.)
    if ( is_true( level.fr_spawn_grating ) )
    {
        from = spot + ( 0, 0, 30 );
        pos = playerphysicstrace( from, spot - ( 0, 0, 200 ) );

        if ( pos[2] < from[2] - 1 )
            spot = pos;
    }
    else
    {
        trace = bullettrace( spot + ( 0, 0, 56 ), spot - ( 0, 0, 200 ), 0, self );

        if ( trace["fraction"] < 1 )
            spot = trace["position"];
    }

    self setorigin( spot + ( 0, 0, 1 ) );
    self setplayerangles( ( 0, yaw, 0 ) );
    return 1;
}

// ------------------------------------------------------------------
//  Falling down a shaft (solo, with Quick Revive)
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  The hallway elevator's shaft, one floor down
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  Power Corridor setup mode  (set pc_setup 1, then restart)
//    PRONE + MELEE (aim at wall)             -> M14 wall-buy where you aim
//    PRONE + ADS + MELEE (aim at wall)       -> grenades wall-buy where you aim
//    CROUCH + MELEE                          -> spawn here (player 1, 2, 3, 4 in turn)
//    STAND + MELEE (next to the elevator)    -> this is the hallway elevator
//    ADS + MELEE at one end, then the other  -> solid wall between them
//    CROUCH + ADS + MELEE                    -> remove the last wall
//    LETHAL at an object, LETHAL again       -> move it where you aim
//    PRONE + LETHAL at an object             -> copy it (then LETHAL places the copy)
//    CROUCH + LETHAL / CROUCH + ADS + LETHAL -> turn the last one 90 / 5 degrees
//    PRONE + ADS + LETHAL                    -> level the last one (no tilt)
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  Zombie walls: the game's own perk machine collision (it stops players and zombies) set every
//  16 units along the line, with the zombies' paths through it cut, the same way the game places a
//  perk machine. Zombies go around instead of walking into it.
// ------------------------------------------------------------------

// A zone whose walls all stop zombies: each wall set for the zone (not one of the corridor's own)
// gets a zombie wall 20 units behind it, on the side away from the zone's player spawns, so it never
// sticks out past the wall into the zone.
pc_add_zone_zombie_walls()
{
    center = ( 0, 0, 0 );
    keys = getarraykeys( level.pc_spawn_origins );

    for ( i = 0; i < keys.size; i++ )
        center = center + level.pc_spawn_origins[keys[i]];

    if ( keys.size )
        center = ( center[0] / keys.size, center[1] / keys.size, center[2] / keys.size );

    for ( w = 0; w < level.tb_barriers.size; w++ )
    {
        a = level.tb_barriers[w][0];
        b = level.tb_barriers[w][1];
        own = 0;

        for ( k = 0; k < level.pc_base_wall_list.size; k++ )
        {
            if ( distance( a, level.pc_base_wall_list[k][0] ) < 4 && distance( b, level.pc_base_wall_list[k][1] ) < 4 )
                own = 1;
        }

        if ( own || distance2d( a, b ) < 1 )
            continue;

        dir = vectornormalize( ( b[0] - a[0], b[1] - a[1], 0 ) );
        n = ( 0 - dir[1], dir[0], 0 );
        mid = ( ( a[0] + b[0] ) / 2, ( a[1] + b[1] ) / 2, 0 );

        if ( vectordot( n, ( center[0] - mid[0], center[1] - mid[1], 0 ) ) > 0 )
            n = ( 0 - n[0], 0 - n[1], 0 );

        level.pc_zombie_walls[level.pc_zombie_walls.size] = array( a + n * 20, b + n * 20 );
    }
}

pc_build_zombie_walls()
{
    flag_wait( "start_zombie_round_logic" );

    // Setup mode: none, so you can walk anywhere.
    if ( !isdefined( level.pc_zombie_walls ) || level.fr_setup_mode )
        return;

    if ( is_true( level.pc_zone_walls_block_zombies ) )
        pc_add_zone_zombie_walls();

    for ( w = 0; w < level.pc_zombie_walls.size; w++ )
    {
        a = level.pc_zombie_walls[w][0];
        b = level.pc_zombie_walls[w][1];

        // A wall in level.pc_flush_walls: set back away from the players' side, so it doesn't stick out
        // past the solid wall there (and in front of a door standing just in front of that wall).
        if ( isdefined( level.pc_flush_walls ) && cs_wall_in_list( level.pc_zombie_walls[w], level.pc_flush_walls ) >= 0 )
        {
            moved = pc_flush_zombie_wall( a, b, level.pc_spawn_origins[0] );
            a = moved[0];
            b = moved[1];
        }

        pc_spawn_zombie_wall( a, b );
    }

    level.pc_zombie_walls_done = 1;
}

// One zombie wall: the perk machines' collision every 16 units from a to b, on the lower end's floor,
// with zombies' paths through it cut.
// paths_only: it only cuts the zombies' paths there (they go round, as they would a solid one), then
// goes non-solid, so it never stops a player (the perk collision does, and sticks out further).
pc_spawn_zombie_wall( a, b, paths_only )
{
    flat_a = ( a[0], a[1], 0 );
    flat_b = ( b[0], b[1], 0 );
    length = distance( flat_a, flat_b );
    floor_z = a[2];

    if ( b[2] < floor_z )
        floor_z = b[2];

    dir = ( 1, 0, 0 );

    if ( length >= 1 )
        dir = vectornormalize( flat_b - flat_a );

    along = vectortoangles( dir );
    yaw = along[1];

    t = 0;

    for ( ;; )
    {
        piece = spawn( "script_model", ( a[0], a[1], floor_z ) + dir * t, 1 );
        piece.angles = ( 0, yaw, 0 );
        piece setmodel( "zm_collision_perks1" );
        piece.script_noteworthy = "clip";
        piece.pc_no_move = 1;
        piece disconnectpaths();

        if ( is_true( paths_only ) )
            piece notsolid();

        if ( t >= length )
            break;

        t = t + 16;

        if ( t > length )
            t = length;
    }
}

// A zombie wall's line, moved straight back from the side point is on until the face of its
// collision on that side is face units out from the line (default 16: lined up with the face of the
// solid player wall on the same line). The collision is the perk machines' own, which reaches further.
pc_flush_zombie_wall( a, b, point, face )
{
    if ( !isdefined( face ) )
        face = 16;

    if ( !isdefined( point ) || distance2d( a, b ) < 1 )
        return array( a, b );

    dir = vectornormalize( ( b[0] - a[0], b[1] - a[1], 0 ) );
    left = ( 0 - dir[1], dir[0], 0 );  // the collision's own +Y once it's turned along the line
    mid = ( a + b ) * 0.5;
    side = 1;

    if ( vectordot( ( point[0] - mid[0], point[1] - mid[1], 0 ), left ) < 0 )
        side = -1;

    bounds = pc_zombie_wall_bounds();
    reach = bounds[1][1];

    if ( side < 0 )
        reach = 0 - bounds[0][1];

    shift = reach - face;

    if ( shift <= 0 )
        return array( a, b );

    move = left * ( 0 - side * shift );
    return array( a + move, b + move );
}

// The perk machine collision's own extents (mins, maxs), measured once.
pc_zombie_wall_bounds()
{
    if ( !isdefined( level.pc_zw_bounds ) )
    {
        t = spawn( "script_model", ( 0, 0, -10000 ) );
        t.angles = ( 0, 0, 0 );
        t setmodel( "zm_collision_perks1" );
        level.pc_zw_bounds = array( t getmins(), t getmaxs() );
        t delete();
    }

    return level.pc_zw_bounds;
}

// ------------------------------------------------------------------
//  Moving objects (couches, chairs, ...). Only objects the game treats as separate pieces can be
//  moved; anything built into the map itself can't.
//  Saved as: original spot -> new spot, facing. Applied when the map loads.
// ------------------------------------------------------------------

pc_grab_or_place()
{
    eye = self geteye();
    fwd = anglestoforward( self getplayerangles() );

    if ( !isdefined( self.pc_held ) )
    {
        trace = bullettrace( eye, eye + fwd * 1500, 1, self );
        ent = trace["entity"];

        if ( !pc_movable( ent ) )
            ent = pc_movable_near( trace["position"], eye );

        if ( !isdefined( ent ) )
        {
            self iprintlnbold( "That's part of the map itself - it can't be moved" );
            return;
        }

        if ( !isdefined( ent.pc_orig ) )
            ent.pc_orig = ( int( ent.origin[0] ), int( ent.origin[1] ), int( ent.origin[2] ) );

        ground = bullettrace( ent.origin + ( 0, 0, 8 ), ent.origin - ( 0, 0, 300 ), 0, ent );
        self.pc_held = ent;
        self.pc_held_lift = ent.origin[2] - ground["position"][2];
        name = "object";

        if ( isdefined( ent.model ) && ent.model != "" )
            name = ent.model;

        self iprintlnbold( "Picked up " + name + " - press Lethal again where it should go" );
        return;
    }

    ent = self.pc_held;
    trace = bullettrace( eye, eye + fwd * 1500, 0, ent );

    if ( trace["fraction"] >= 1 )
    {
        self iprintlnbold( "Aim at the floor where it should go" );
        return;
    }

    pos = trace["position"];
    n = trace["normal"];

    // Aimed at a wall: step back from it, then find the floor.
    if ( n[2] < 0.7 )
    {
        pos = pos + vectornormalize( ( n[0], n[1], 0 ) ) * 24;
        ground = bullettrace( pos + ( 0, 0, 16 ), pos - ( 0, 0, 300 ), 0, ent );
        pos = ground["position"];
    }

    ent.origin = ( int( pos[0] ), int( pos[1] ), int( pos[2] + self.pc_held_lift ) );
    self.pc_held = undefined;
    self.pc_last_moved = ent;
    pc_record_object( ent );
    self iprintlnbold( "Placed - Crouch + Lethal turns it 90, Crouch + ADS + Lethal turns it 5" );
}

pc_movable( ent )
{
    if ( !isdefined( ent ) || isplayer( ent ) || isai( ent ) || !isdefined( ent.classname ) || is_true( ent.pc_no_move ) )
        return 0;

    return ent.classname == "script_model" || ent.classname == "script_brushmodel";
}

// Props that bullets pass through: the nearest movable object within 64 units of where you aim
// (or of the line to it), skipping wall-buys and anything linked to something else.
pc_movable_near( pos, eye )
{
    ents = arraycombine( getentarray( "script_model", "classname" ), getentarray( "script_brushmodel", "classname" ), 1, 0 );
    best = undefined;
    best_d = 64;

    for ( i = 0; i < ents.size; i++ )
    {
        e = ents[i];

        if ( !isdefined( e ) || isdefined( level.fr_wall_ent ) && e == level.fr_wall_ent || is_true( e.is_elevator ) || isdefined( e._linked_ent ) || is_true( e.pc_no_move ) )
            continue;

        if ( isdefined( e.targetname ) && ( issubstr( e.targetname, "fr_wallbuy_model" ) || issubstr( e.targetname, "vending" ) || issubstr( e.targetname, "elevator" ) ) )
            continue;

        d = distance( pointonsegmentnearesttopoint( eye, pos, e.origin ), e.origin );

        if ( d < best_d )
        {
            best = e;
            best_d = d;
        }
    }

    return best;
}

pc_turn_moved( step )
{
    ent = self.pc_last_moved;

    if ( !isdefined( ent ) )
    {
        self iprintlnbold( "Move or copy something first" );
        return;
    }

    ent.angles = ( ent.angles[0], angleclamp180( ent.angles[1] + step ), ent.angles[2] );
    pc_record_object( ent );
}

// Prone + ADS + Lethal: take the tilt out of the last object moved or copied (keeps its facing).
pc_level_moved()
{
    ent = self.pc_last_moved;

    if ( !isdefined( ent ) )
    {
        self iprintlnbold( "Move or copy something first" );
        return;
    }

    ent.angles = ( 0, ent.angles[1], 0 );
    pc_record_object( ent );
    self iprintlnbold( "Levelled" );
}

// Moved objects are saved as a move, copies as a copy.
pc_record_object( ent )
{
    if ( isdefined( ent.pc_copy_index ) )
        pc_record_copy( ent );
    else
        pc_record_move( ent );
}

// Prone + Lethal at an object: make a copy of it and pick the copy up (Lethal places it).
pc_copy_aimed()
{
    if ( isdefined( self.pc_held ) )
    {
        self iprintlnbold( "Put down what you're holding first (Lethal)" );
        return;
    }

    eye = self geteye();
    fwd = anglestoforward( self getplayerangles() );
    trace = bullettrace( eye, eye + fwd * 1500, 1, self );
    ent = trace["entity"];

    if ( !pc_movable( ent ) )
        ent = pc_movable_near( trace["position"], eye );

    if ( !isdefined( ent ) || ent.classname != "script_model" || !isdefined( ent.model ) || ent.model == "" )
    {
        self iprintlnbold( "Only separate objects can be copied" );
        return;
    }

    copy = spawn( "script_model", ent.origin );
    copy.angles = ent.angles;
    copy setmodel( ent.model );
    copy.pc_copy_index = level.pc_copies.size;
    level.pc_copies[copy.pc_copy_index] = array( ent.model, copy.origin, int( copy.angles[1] ), int( copy.angles[0] ), int( copy.angles[2] ) );

    ground = bullettrace( ent.origin + ( 0, 0, 8 ), ent.origin - ( 0, 0, 300 ), 0, ent );
    self.pc_held = copy;
    self.pc_held_lift = ent.origin[2] - ground["position"][2];
    self iprintlnbold( "Copied " + ent.model + " - press Lethal where the copy should go" );
}

pc_record_copy( ent )
{
    level.pc_copies[ent.pc_copy_index] = array( ent.model, ent.origin, int( ent.angles[1] ), int( ent.angles[0] ), int( ent.angles[2] ) );
    pc_write_copies_dvar();
}

// Takes out every copy whose model name contains a word in level.pc_removed_copy_models.
pc_drop_removed_copies( from_session )
{
    if ( !isdefined( level.pc_removed_copy_models ) || !level.pc_removed_copy_models.size )
        return;

    kept = [];

    for ( i = 0; i < level.pc_copies.size; i++ )
    {
        drop = 0;

        for ( k = 0; k < level.pc_removed_copy_models.size; k++ )
        {
            if ( issubstr( tolower( level.pc_copies[i][0] ), level.pc_removed_copy_models[k] ) )
                drop = 1;
        }

        if ( !drop )
            kept[kept.size] = level.pc_copies[i];
    }

    if ( kept.size == level.pc_copies.size )
        return;

    level.pc_copies = kept;

    if ( from_session )
        pc_write_copies_dvar();
}

pc_write_copies_dvar()
{
    out = "";

    for ( i = 0; i < level.pc_copies.size; i++ )
    {
        c = level.pc_copies[i];
        o = c[1];

        if ( i > 0 )
            out = out + ";";

        out = out + c[0] + " " + int( o[0] ) + " " + int( o[1] ) + " " + int( o[2] ) + " " + c[2];

        if ( c.size >= 5 )
            out = out + " " + c[3] + " " + c[4];
    }

    setdvar( pc_dvar( "pc_copies" ), out );
}

pc_parse_copies( s )
{
    if ( !isdefined( s ) || s == "" )
        return undefined;

    list = [];
    items = strtok( s, ";" );

    for ( i = 0; i < items.size; i++ )
    {
        t = strtok( items[i], " " );

        if ( t.size < 5 )
            continue;

        if ( t.size >= 7 )
            list[list.size] = array( t[0], ( int( t[1] ), int( t[2] ), int( t[3] ) ), int( t[4] ), int( t[5] ), int( t[6] ) );
        else
            list[list.size] = array( t[0], ( int( t[1] ), int( t[2] ), int( t[3] ) ), int( t[4] ) );
    }

    return list;
}

// When the map loads: put the copies in.
pc_apply_copies()
{
    wait 0.05;

    for ( i = 0; i < level.pc_copies.size; i++ )
    {
        c = level.pc_copies[i];
        copy = spawn( "script_model", c[1] );
        copy.angles = ( 0, c[2], 0 );

        if ( c.size >= 5 )
            copy.angles = ( c[3], c[2], c[4] );
        copy setmodel( c[0] );
        copy.pc_copy_index = i;

        // (level.pc_copies_notsolid: no collision from the start. The Garage's car is slid into place
        // after it's spawned, and the collision it had where it first stood stayed there.)
        if ( is_true( level.pc_copies_notsolid ) )
            copy notsolid();
    }
}

pc_record_move( ent )
{
    entry = array( ent.pc_orig, ent.origin, int( ent.angles[1] ), int( ent.angles[0] ), int( ent.angles[2] ) );
    found = 0;

    for ( i = 0; i < level.pc_moves.size; i++ )
    {
        if ( level.pc_moves[i][0] == ent.pc_orig )
        {
            level.pc_moves[i] = entry;
            found = 1;
        }
    }

    if ( !found )
        level.pc_moves[level.pc_moves.size] = entry;

    out = "";

    for ( i = 0; i < level.pc_moves.size; i++ )
    {
        a = level.pc_moves[i][0];
        b = level.pc_moves[i][1];

        if ( i > 0 )
            out = out + ";";

        out = out + a[0] + " " + a[1] + " " + a[2] + " " + b[0] + " " + b[1] + " " + b[2] + " " + level.pc_moves[i][2];

        if ( level.pc_moves[i].size >= 5 )
            out = out + " " + level.pc_moves[i][3] + " " + level.pc_moves[i][4];
    }

    setdvar( pc_dvar( "pc_moves" ), out );
}

pc_parse_moves( s )
{
    if ( !isdefined( s ) || s == "" )
        return undefined;

    list = [];
    items = strtok( s, ";" );

    for ( i = 0; i < items.size; i++ )
    {
        t = strtok( items[i], " " );

        if ( t.size < 7 )
            continue;

        if ( t.size >= 9 )
            list[list.size] = array( ( int( t[0] ), int( t[1] ), int( t[2] ) ), ( int( t[3] ), int( t[4] ), int( t[5] ) ), int( t[6] ), int( t[7] ), int( t[8] ) );
        else
            list[list.size] = array( ( int( t[0] ), int( t[1] ), int( t[2] ) ), ( int( t[3] ), int( t[4] ), int( t[5] ) ), int( t[6] ) );
    }

    return list;
}

// When the map loads: find each object at its original spot and move it. A move with only the two
// spots keeps the object's own facing and tilt (filled in here, so it reads like the others after).
pc_apply_moves()
{
    level.pc_moved_ents = [];
    wait 0.05;
    ents = arraycombine( getentarray( "script_model", "classname" ), getentarray( "script_brushmodel", "classname" ), 1, 0 );

    for ( i = 0; i < level.pc_moves.size; i++ )
    {
        orig = level.pc_moves[i][0];

        for ( k = 0; k < ents.size; k++ )
        {
            if ( isdefined( ents[k].pc_orig ) || distancesquared( ents[k].origin, orig ) > 16 )
                continue;

            ents[k].pc_orig = orig;
            ents[k].pc_orig_origin = ents[k].origin;
            ents[k].pc_orig_angles = ents[k].angles;

            if ( ents[k].classname == "script_brushmodel" )
                ents[k] connectpaths();

            level.pc_moved_ents[level.pc_moved_ents.size] = ents[k];
            ents[k].origin = level.pc_moves[i][1];
            a = ents[k].angles;

            if ( level.pc_moves[i].size < 3 )
                level.pc_moves[i] = array( orig, level.pc_moves[i][1], int( a[1] ), int( a[0] ), int( a[2] ) );

            // Tilt: the saved one if there is one, otherwise the object's own.
            if ( level.pc_moves[i].size >= 5 )
                ents[k].angles = ( level.pc_moves[i][3], level.pc_moves[i][2], level.pc_moves[i][4] );
            else
                ents[k].angles = ( ents[k].angles[0], level.pc_moves[i][2], ents[k].angles[2] );
            break;
        }

        // (Not found: a facing to show in setup mode.)
        if ( level.pc_moves[i].size < 3 )
            level.pc_moves[i] = array( orig, level.pc_moves[i][1], 0 );
    }

    // (The Diner moves a door's own panel: the rest of that door stays where it is.)
    if ( !is_true( level.pc_no_door_follow ) )
        pc_doors_follow_moves();
}

// A door is several pieces: the door you see, its collision, sometimes more. When one piece was
// moved, the visible pieces that weren't moved themselves go with it and keep their place on it
// (so moving a door's collision brings the door along).
pc_doors_follow_moves()
{
    names = array( "zombie_door", "zombie_airlock_buy", "zombie_debris" );

    for ( n = 0; n < names.size; n++ )
    {
        trigs = getentarray( names[n], "targetname" );

        for ( t = 0; t < trigs.size; t++ )
        {
            trig = trigs[t];

            if ( !isdefined( trig.doors ) )
                continue;

            lead = undefined;

            for ( d = 0; d < trig.doors.size; d++ )
            {
                if ( isdefined( trig.doors[d] ) && isdefined( trig.doors[d].pc_orig_origin ) )
                {
                    lead = trig.doors[d];
                    break;
                }
            }

            if ( !isdefined( lead ) )
                continue;

            // Normally the visible pieces move the way the moved piece did.
            turn = lead.angles[1] - lead.pc_orig_angles[1];
            from = lead.pc_orig_origin;
            to = lead.origin;
            spot = pc_door_spot_for( lead );

            // A set spot for this door: the first visible piece goes exactly there (the rest keep
            // their place on it).
            if ( isdefined( spot ) )
            {
                first = undefined;

                for ( d = 0; d < trig.doors.size; d++ )
                {
                    part = trig.doors[d];

                    if ( isdefined( part ) && !isdefined( part.pc_orig ) && part.classname == "script_model" )
                    {
                        first = part;
                        break;
                    }
                }

                if ( !isdefined( first ) )
                    continue;

                turn = spot[2] - first.angles[1];
                from = first.origin;
                to = spot[1];
            }

            cs = cos( turn );
            sn = sin( turn );

            for ( d = 0; d < trig.doors.size; d++ )
            {
                part = trig.doors[d];

                if ( !isdefined( part ) || isdefined( part.pc_orig ) || part.classname != "script_model" )
                    continue;

                off = part.origin - from;
                part.pc_orig = ( int( part.origin[0] ), int( part.origin[1] ), int( part.origin[2] ) );
                part.origin = to + ( off[0] * cs - off[1] * sn, off[0] * sn + off[1] * cs, off[2] );
                part.angles = ( part.angles[0], part.angles[1] + turn, part.angles[2] );
            }
        }
    }
}

// The set spot (level.pc_door_spots) for the door whose moved piece started at lead's spot.
pc_door_spot_for( lead )
{
    if ( !isdefined( level.pc_door_spots ) )
        return undefined;

    for ( i = 0; i < level.pc_door_spots.size; i++ )
    {
        if ( distance( lead.pc_orig, level.pc_door_spots[i][0] ) < 4 )
            return level.pc_door_spots[i];
    }

    return undefined;
}

// A moved door is really opened: the rest of its door (the invisible clip that keeps zombies out
// and cuts their paths) is taken away too, so zombies can path through the doorway.
pc_open_moved_doors()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.5;
    pc_doors_follow_moves();  // again, in case the doors weren't set up yet the first time

    names = array( "zombie_door", "zombie_airlock_buy", "zombie_debris" );

    for ( n = 0; n < names.size; n++ )
    {
        trigs = getentarray( names[n], "targetname" );

        for ( t = 0; t < trigs.size; t++ )
        {
            trig = trigs[t];

            if ( !isdefined( trig.doors ) || !pc_door_was_moved( trig ) )
                continue;

            for ( d = 0; d < trig.doors.size; d++ )
            {
                part = trig.doors[d];

                if ( !isdefined( part ) || isdefined( part.pc_orig ) )
                    continue;

                if ( part.classname == "script_brushmodel" )
                {
                    part notsolid();
                    part connectpaths();
                }
            }
        }
    }
}

pc_door_was_moved( trig )
{
    for ( d = 0; d < trig.doors.size; d++ )
    {
        for ( m = 0; m < level.pc_moved_ents.size; m++ )
        {
            if ( trig.doors[d] == level.pc_moved_ents[m] )
                return 1;
        }
    }

    return 0;
}

// Zombies that rise from the floor or drop from above never use a window.
pc_spot_rises( spot )
{
    return isdefined( spot.script_noteworthy ) && ( issubstr( spot.script_noteworthy, "riser" ) || issubstr( spot.script_noteworthy, "faller" ) );
}

// The window a spawn spot's zombies go to: the barrier with the spot's name, else the closest.
pc_spot_goal( spot )
{
    if ( !isdefined( level.exterior_goals ) )
        return undefined;

    if ( !isdefined( spot.pc_goal ) )
    {
        if ( isdefined( spot.script_string ) )
        {
            for ( i = 0; i < level.exterior_goals.size; i++ )
            {
                if ( isdefined( level.exterior_goals[i].script_string ) && level.exterior_goals[i].script_string == spot.script_string )
                {
                    spot.pc_goal = level.exterior_goals[i];
                    break;
                }
            }
        }

        if ( !isdefined( spot.pc_goal ) )
            spot.pc_goal = pc_closest_barrier( spot.origin );
    }

    return spot.pc_goal;
}

pc_closest_barrier( pos )
{
    best = undefined;
    best_d = 0;

    for ( i = 0; i < level.exterior_goals.size; i++ )
    {
        d = distancesquared( pos, level.exterior_goals[i].origin );

        if ( !isdefined( best ) || d < best_d )
        {
            best = level.exterior_goals[i];
            best_d = d;
        }
    }

    return best;
}

// ------------------------------------------------------------------
//  Grenades wall-buy
// ------------------------------------------------------------------

pc_spawn_nades()
{
    fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    if ( isdefined( level.pc_nade_origin ) )
        fr_spawn_wallbuy( level.pc_nade_origin, level.pc_nade_yaw, level.pc_nade_weapon, "nades", level.pc_nade_chalk, 1, level.pc_nade_reach );

    if ( isdefined( level.pc_olympia_origin ) )
        fr_spawn_wallbuy( level.pc_olympia_origin, level.pc_olympia_yaw, "rottweil72_zm", "olympia" );
}

// Prone + ADS + Melee: grenades wall-buy where you aim.
pc_capture_nades()
{
    spot = self fr_aim_wall();

    if ( !isdefined( spot ) )
        return;

    level.pc_nade_origin = spot.origin;
    level.pc_nade_yaw = spot.yaw;
    setdvar( pc_dvar( "pc_nades" ), spot.origin[0] + " " + spot.origin[1] + " " + spot.origin[2] + " " + spot.yaw );
    fr_spawn_wallbuy( spot.origin, spot.yaw, level.pc_nade_weapon, "nades", level.pc_nade_chalk, 1, level.pc_nade_reach );
    self iprintlnbold( "Grenades wall-buy placed" );
}

// Crouch + Melee: spawn for player 1, then 2, 3, 4, then back to 1.
pc_capture_spawn()
{
    slot = level.pc_next_slot;
    o = self.origin;
    view = self getplayerangles();
    level.pc_spawn_origins[slot] = ( int( o[0] ), int( o[1] ), int( o[2] ) + 1 );
    level.pc_spawn_yaws[slot] = int( view[1] );
    o = level.pc_spawn_origins[slot];
    setdvar( pc_spawn_dvar( slot ), o[0] + " " + o[1] + " " + o[2] + " " + level.pc_spawn_yaws[slot] );

    if ( slot == 0 )
    {
        level.fr_spawn_origin = level.pc_spawn_origins[0];
        level.fr_spawn_yaw = level.pc_spawn_yaws[0];
    }

    level.pc_next_slot = ( slot + 1 ) % level.pc_spawn_slots;
    self iprintlnbold( "Player " + ( slot + 1 ) + " spawn saved" );
}

// ", pitch, roll" for a saved entry that has them.
pc_tilt_text( entry, first )
{
    if ( entry.size < first + 2 )
        return "";

    return ", " + entry[first] + ", " + entry[first + 1];
}

// ==================================================================
//  CANDY SHOP  (Buried)
//    The candy shop. An M14 on the wall, the game's own claymores, an Olympia in the other room, and
//    candy for 1000 (as many as you like, every player can carry one). 100 health (no Juggernog),
//    power-ups on, free Quick Revive in solo.
// ==================================================================

// Load-time: every climb and jump goes through dn_dotraverse (the Diner's copy of the game's; its Diner
// checks do nothing here), for the drop through the stairwell hole (cs_drop_push).
cs_main()
{
    level.dn_traverse_fn = getfunction( "maps/mp/animscripts/traverse/zm_shared", "dotraverse" );

    if ( isdefined( level.dn_traverse_fn ) )
        replacefunc( level.dn_traverse_fn, ::dn_dotraverse );
}

// The drop down through the hole by the stairs (zm_jump_down_127 from (636,-564) upstairs, heading -x
// toward the door): played from this much further back, so the whole jump lands that much further back
// from the door and its barrels, and you can get past (the user, 2026-11-17, with a screenshot). No
// slide. Returns where to play it from, or undefined (the game's own). Console: cs_drop_push <units>.
// (A teleport before the jump did nothing: the game plays it from its own spot. Played from a given
// spot, as the Diner's counter vault is, it moves.)
cs_drop_spot()
{
    if ( getdvar( "cs_drop_push" ) == "" )
        setdvar( "cs_drop_push", 23 );  // (lands 16 further back than the game's: played from its own spot it lands 7 short)

    push = getdvarint( "cs_drop_push" );
    start = self.traversestartnode;

    if ( push <= 0 || !isdefined( start.animscript ) || start.animscript != "zm_jump_down_127" || distance2d( start.origin, ( 636, -564, 0 ) ) > 24 )
        return undefined;

    // (From the jump's own start, not from where the zombie stands: it's short of it when the jump begins.)
    return ( start.origin[0] + push, start.origin[1], self.origin[2] );
}

// The frame of a doorway that a line runs across (mid: on the floor; dir: along the line): stepping
// straight through the doorway from the line (64 either way, at waist height), the opening is
// narrowest in the frame. A struct: centre (the frame's middle, flat), width, and depth (how far it is
// from the line, through the doorway). Undefined if there's no doorway (nothing narrower than 96).
cs_doorway_frame( mid, dir )
{
    through = ( 0 - dir[1], dir[0], 0 );
    eye = mid + ( 0, 0, 40 );
    depths = [];
    widths = [];
    narrowest = undefined;

    for ( d = -64; d <= 64; d = d + 2 )
    {
        pos = eye + through * d;
        t1 = bullettrace( pos, pos + dir * 100, 0, undefined );
        t2 = bullettrace( pos, pos - dir * 100, 0, undefined );
        w = 999;

        // (A spot inside a wall hits at once: not an opening.)
        if ( t1["fraction"] > 0.01 && t1["fraction"] < 1 && t2["fraction"] > 0.01 && t2["fraction"] < 1 )
            w = vectordot( t1["position"] - pos, dir ) - vectordot( t2["position"] - pos, dir );

        if ( w < 24 )
            w = 999;

        depths[depths.size] = d;
        widths[widths.size] = w;

        if ( !isdefined( narrowest ) || w < widths[narrowest] )
            narrowest = widths.size - 1;
    }

    if ( !isdefined( narrowest ) || widths[narrowest] >= 96 )
        return undefined;

    // The frame's depth: the run of steps around the narrowest that are about as narrow.
    lo = narrowest;
    hi = narrowest;

    while ( lo > 0 && widths[lo - 1] <= widths[narrowest] + 3 )
        lo--;

    while ( hi < widths.size - 1 && widths[hi + 1] <= widths[narrowest] + 3 )
        hi++;

    depth = ( depths[lo] + depths[hi] ) / 2;
    pos = eye + through * depth;
    t1 = bullettrace( pos, pos + dir * 100, 0, undefined );
    t2 = bullettrace( pos, pos - dir * 100, 0, undefined );
    one = vectordot( t1["position"] - pos, dir );
    two = vectordot( t2["position"] - pos, dir );
    centre = pos + dir * ( ( one + two ) / 2 );

    f = spawnstruct();
    f.centre = ( centre[0], centre[1], 0 );
    f.width = one - two;
    f.depth = depth;
    return f;
}

// Thin walls (level.cs_thin_walls, each between two floor points): TranZit's own thin wall collision
// (64 x 64 x 10, upright, centred on its origin, like the Garage's doorways), stood right on the line
// so only 5 sticks out on either side, and its ends stop at the two points (a third number: moved that
// far straight back, away from player 1's spawn side). Three high (192; a fifth number: that many 64-high
// panels). They stop
// players, zombies and bullets, and zombies' paths stop at them (a fourth number, 1: players only,
// the patch's thin player wall, zombies walk through it). Each is checked like the Garage's:
// a player-sized box pushed in from one side stops a few units from the line, or the pieces are
// turned a quarter. Not in setup mode.
cs_build_thin_walls()
{
    flag_wait( "start_zombie_round_logic" );

    if ( level.fr_setup_mode )
        return;

    for ( w = 0; w < level.cs_thin_walls.size; w++ )
        cs_build_one_thin_wall( level.cs_thin_walls[w] );
}

// One thin wall (as in level.cs_thin_walls); its pieces.
cs_build_one_thin_wall( wall )
{
    a = wall[0];
    b = wall[1];
    flat = ( b[0] - a[0], b[1] - a[1], 0 );
    len = length( flat );
    dir = ( 1, 0, 0 );

    if ( len >= 1 )
        dir = vectornormalize( flat );

    if ( isdefined( wall[2] ) && isdefined( level.pc_spawn_origins[0] ) )
    {
        back = ( 0 - dir[1], dir[0], 0 );
        spawn_at = level.pc_spawn_origins[0];

        if ( vectordot( ( spawn_at[0] - a[0], spawn_at[1] - a[1], 0 ), back ) > 0 )
            back = back * -1;

        a = a + back * wall[2];
    }

    along = vectortoangles( dir );
    yaw = along[1];
    floor_z = a[2];

    if ( b[2] < floor_z )
        floor_z = b[2];

    // Piece middles: 32 in from each end (so the ends are flush), evenly between.
    offsets = [];

    if ( len <= 64 )
        offsets[0] = len / 2;
    else
    {
        count = int( ( len - 64 + 63 ) / 64 ) + 1;
        step = ( len - 64 ) / ( count - 1 );

        for ( i = 0; i < count; i++ )
            offsets[i] = 32 + step * i;
    }

    players_only = is_true( wall[3] );
    model = "collision_wall_64x64x10_standard";

    if ( players_only )
        model = "collision_player_wall_64x64x10";

    // How many 64-high panels: 3 (192), or the wall's fifth number.
    rows = 3;

    if ( isdefined( wall[4] ) )
        rows = wall[4];

    pieces = [];

    for ( i = 0; i < offsets.size; i++ )
    {
        for ( row = 0; row < rows; row++ )
        {
            piece = spawn( "script_model", ( a[0], a[1], floor_z + 32 + 64 * row ) + dir * offsets[i], 1 );
            piece.angles = ( 0, yaw, 0 );
            piece setmodel( model );
            piece ghost();
            piece.pc_no_move = 1;

            if ( !players_only )
                piece disconnectpaths();

            pieces[pieces.size] = piece;
        }
    }

    // Thin across the line? (A player stops about 20 from the middle of a 10-thick wall.) Pushed in
    // from each side; a side whose start is stuck in something (a railing, a mannequin) doesn't count,
    // and it's only turned if every side that counts says it's thick.
    wait 0.05;
    side = ( 0 - dir[1], dir[0], 0 );
    c = ( a[0], a[1], floor_z + 40 ) + dir * offsets[int( offsets.size / 2 )];
    thick = 0;
    thin = 0;

    for ( k = 0; k < 2; k++ )
    {
        from = c + side * 64;

        if ( k == 1 )
            from = c - side * 64;

        stop = playerphysicstrace( from, c );

        if ( distance( stop, from ) < 1 )
            continue;

        if ( distance2d( stop, c ) > 30 )
            thick++;
        else
            thin++;
    }

    if ( thick > 0 && thin == 0 )
    {
        for ( i = 0; i < pieces.size; i++ )
        {
            if ( !players_only )
                pieces[i] connectpaths();

            pieces[i].angles = ( 0, yaw + 90, 0 );
        }

        wait 0.05;

        for ( i = 0; i < pieces.size; i++ )
        {
            if ( !players_only )
                pieces[i] disconnectpaths();
        }
    }

    return pieces;
}

// Double Side: each player's spot, by player number (white, blue, yellow, green). A player whose side is
// picked in the menu's Player Sides (level.fr_sides) goes there; a Random one goes to the side with fewer
// so far, the players in the game first: two and two with four players, two and one with three (with
// none picked: 1 and 3 on one side, 2 and 4 on the other). Which side gets the first Random one, and
// which spot on each side, is random each game. More than two on a side: the rest stand next to its
// spots (pc_place_at_spawn).
cs_double_side_order()
{
    sides = [];
    sides[0] = array_randomize( array( 0, 1 ) );  // the M14 side's spots
    sides[1] = array_randomize( array( 2, 3 ) );  // the Olympia side's
    count = array( 0, 0 );
    order = [];

    for ( n = 0; n < 4; n++ )
    {
        if ( level.fr_sides[n] > 0 )
        {
            s = level.fr_sides[n] - 1;
            order[n] = sides[s][count[s] % 2];
            count[s] = count[s] + 1;
        }
    }

    in_game = [];
    players = get_players();

    for ( i = 0; i < players.size; i++ )
        in_game[players[i] getentitynumber()] = 1;

    tie = randomint( 2 );

    for ( pass = 0; pass < 2; pass++ )
    {
        for ( n = 0; n < 4; n++ )
        {
            // (The players in the game on the first pass, the rest on the second.)
            if ( isdefined( order[n] ) || is_true( in_game[n] ) != ( pass == 0 ) )
                continue;

            s = tie;

            if ( count[0] < count[1] )
                s = 0;
            else if ( count[1] < count[0] )
                s = 1;

            order[n] = sides[s][count[s] % 2];
            count[s] = count[s] + 1;
        }
    }

    // (Beta 1.1, the user: never all on one side, whatever's picked. The players in the game: one and
    // one, two and one, two and two. Over that, Random ones move to a free spot on the other side
    // first, then picked ones, last player first.)
    k = 0;
    on = array( 0, 0 );

    for ( n = 0; n < 4; n++ )
    {
        if ( is_true( in_game[n] ) )
        {
            k++;
            on[int( order[n] / 2 )]++;
        }
    }

    most = int( ( k + 1 ) / 2 );

    for ( pass = 0; pass < 2; pass++ )
    {
        for ( n = 3; n >= 0; n-- )
        {
            s = int( order[n] / 2 );

            if ( !is_true( in_game[n] ) || ( level.fr_sides[n] > 0 ) != ( pass == 1 ) || on[s] <= most )
                continue;

            for ( t = 0; t < 2; t++ )
            {
                spot = sides[1 - s][t];
                free = 1;

                for ( m = 0; m < 4; m++ )
                {
                    if ( m != n && is_true( in_game[m] ) && order[m] == spot )
                        free = 0;
                }

                if ( free )
                {
                    order[n] = spot;
                    on[s]--;
                    on[1 - s]++;
                    break;
                }
            }
        }
    }

    return array( order[0], order[1], order[2], order[3] );
}

// Double Side: reviving through the middle window. Standing at the middle wall (level.cs_revive_line),
// you can revive a teammate down on the other side of it, at it too: the game's revive area around a
// downed player is made bigger (and put back on the next map load: init()), and through the wall the
// game's facing and line-of-sight checks are skipped. The usual revives, on your own side, are a bit
// more forgiving than the game's own (cs_ds_near).
cs_double_side_revives()
{
    setdvar( "revive_trigger_radius", "" + level.cs_ds_revive_reach );
    setdvar( "fr_revive_radius_set", "1" );
    flag_wait( "initial_blackscreen_passed" );

    level.cs_ds_game_can_revive = level.can_revive;
    level.can_revive = ::cs_ds_can_revive;
    level.cs_ds_game_ignore_sight = level.revive_trigger_should_ignore_sight_checks;
    level.revive_trigger_should_ignore_sight_checks = ::cs_ds_ignore_sight;
}

// (self is the one reviving.)
cs_ds_can_revive( revivee )
{
    if ( isdefined( level.cs_ds_game_can_revive ) && !self [[ level.cs_ds_game_can_revive ]]( revivee ) )
        return false;

    if ( self cs_ds_near( revivee ) )
        return true;

    return cs_ds_through_wall( self, revivee );
}

// (The game's own facing and line-of-sight checks are skipped for anyone who can revive here:
// cs_ds_near does its own, more forgiving ones.)
cs_ds_ignore_sight( reviver )
{
    if ( isdefined( level.cs_ds_game_ignore_sight ) && [[ level.cs_ds_game_ignore_sight ]]( reviver ) )
        return true;

    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        if ( players[i] != reviver && players[i] maps\mp\zombies\_zm_laststand::player_is_in_laststand() && ( reviver cs_ds_near( players[i] ) || cs_ds_through_wall( reviver, players[i] ) ) )
            return true;
    }

    return false;
}

// A downed teammate on your own side close enough to revive: within level.cs_ds_near_reach of them (the
// game's own is about 56) at about their height, looking roughly their way (within 60 degrees; the
// game's is about 25), with nothing in the way. (self is the one reviving.)
cs_ds_near( revivee )
{
    if ( abs( self.origin[2] - revivee.origin[2] ) > 64 )
        return false;

    to = ( revivee.origin[0] - self.origin[0], revivee.origin[1] - self.origin[1], 0 );
    d = length( to );

    if ( d > level.cs_ds_near_reach )
        return false;

    // (Standing right over them, any way you look.)
    if ( d > 20 )
    {
        forward = anglestoforward( self getplayerangles() );

        if ( vectordot( vectornormalize( ( forward[0], forward[1], 0 ) ), vectornormalize( to ) ) < 0.5 )
            return false;
    }

    return sighttracepassed( self.origin + ( 0, 0, 50 ), revivee.origin + ( 0, 0, 30 ), 0, undefined );
}

// Both at the middle wall, on opposite sides of it, close enough to reach through.
cs_ds_through_wall( a, b )
{
    if ( distance2d( a.origin, b.origin ) > level.cs_ds_revive_reach )
        return false;

    sa = cs_ds_wall_side( a.origin );
    sb = cs_ds_wall_side( b.origin );
    return sa != 0 && sb != 0 && sa != sb;
}

// Which side of the middle wall a spot is on (1 or -1), or 0 if it isn't at the wall: within
// level.cs_ds_wall_reach of it, along its length, on the ground floor.
cs_ds_wall_side( pos )
{
    a = level.cs_revive_line[0];
    b = level.cs_revive_line[1];

    if ( abs( pos[2] - a[2] ) > 80 )
        return 0;

    d = ( b[0] - a[0], b[1] - a[1], 0 );
    len = length( d );
    rel = ( pos[0] - a[0], pos[1] - a[1], 0 );
    along = vectordot( rel, d ) / len;

    if ( along < -24 || along > len + 24 )
        return 0;

    across = ( d[0] * rel[1] - d[1] * rel[0] ) / len;

    if ( abs( across ) > level.cs_ds_wall_reach )
        return 0;

    if ( across > 0 )
        return 1;

    return -1;
}

cs_on_spawn()
{
    if ( isdefined( level.fr_spawn_origin ) )
        self thread pc_teleport();
}

cs_zone_point( name )
{
    if ( isdefined( level.zones ) && isdefined( level.zones[name] ) && isdefined( level.zones[name].volumes ) && level.zones[name].volumes.size )
        return level.zones[name].volumes[0].origin;

    return undefined;
}

cs_spawn_olympia()
{
    fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    if ( isdefined( level.cs_olympia_origin ) )
        fr_spawn_wallbuy( level.cs_olympia_origin, level.cs_olympia_yaw, "rottweil72_zm", "olympia" );  // same buy area as the M14
}

// Stand + Melee: Olympia wall-buy where you aim.
cs_capture_olympia()
{
    spot = self fr_aim_wall();

    if ( !isdefined( spot ) )
        return;

    level.cs_olympia_origin = spot.origin;
    level.cs_olympia_yaw = spot.yaw;
    setdvar( cs_dv( "olympia" ), spot.origin[0] + " " + spot.origin[1] + " " + spot.origin[2] + " " + spot.yaw );
    fr_spawn_wallbuy( spot.origin, spot.yaw, "rottweil72_zm", "olympia" );
    self iprintlnbold( "Olympia placed" );
}

// Crouch + Use (a room with level.cs_nade_weapon): grenades wall-buy where you aim.
cs_capture_grenades()
{
    spot = self fr_aim_wall();

    if ( !isdefined( spot ) )
        return;

    level.cs_nade_origin = spot.origin;
    level.cs_nade_yaw = spot.yaw;
    setdvar( cs_dv( "nades" ), spot.origin[0] + " " + spot.origin[1] + " " + spot.origin[2] + " " + spot.yaw );
    fr_spawn_wallbuy( spot.origin, spot.yaw, level.cs_nade_weapon, "nades", level.cs_nade_chalk, 1, level.cs_nade_reach );
    self iprintlnbold( "Grenades wall-buy placed" );
}

// The setup code below is shared with the Diner: its dvars and pasted lines start with "dn" instead
// of "cs" (level.cs_prefix). level.cs_dv_sfx: added to the saved spots' dvars (each zone its own; the
// pasted lines' names stay as they are).
cs_dv( name )
{
    prefix = "cs";

    if ( isdefined( level.cs_prefix ) )
        prefix = level.cs_prefix;

    if ( isdefined( level.cs_dv_sfx ) && ( name == "wall" || name == "nades" || name == "olympia" ) )
        return prefix + "_" + name + level.cs_dv_sfx;

    return prefix + "_" + name;
}

// ------------------------------------------------------------------
//  Walls
// ------------------------------------------------------------------

// Takes the walls in level.cs_removed_walls out of the list (and out of this session's saved walls).
cs_drop_removed_walls( from_session )
{
    kept = [];

    for ( i = 0; i < level.tb_barriers.size; i++ )
    {
        if ( cs_wall_in_list( level.tb_barriers[i], level.cs_removed_walls ) < 0 )
            kept[kept.size] = level.tb_barriers[i];
    }

    if ( kept.size == level.tb_barriers.size )
        return;

    level.tb_barriers = kept;

    if ( from_session )
        tb_save_barriers_dvar();
}

// Takes the copies at the spots in level.cs_removed_copy_spots out (and out of this session's saved copies).
cs_drop_removed_copy_spots( from_session )
{
    if ( !isdefined( level.cs_removed_copy_spots ) )
        return;

    kept = [];

    for ( i = 0; i < level.pc_copies.size; i++ )
    {
        o = level.pc_copies[i][1];
        drop = 0;

        for ( k = 0; k < level.cs_removed_copy_spots.size; k++ )
        {
            if ( distance2d( o, level.cs_removed_copy_spots[k] ) < 8 && abs( o[2] - level.cs_removed_copy_spots[k][2] ) < 16 )
                drop = 1;
        }

        if ( !drop )
            kept[kept.size] = level.pc_copies[i];
    }

    if ( kept.size == level.pc_copies.size )
        return;

    level.pc_copies = kept;

    if ( from_session )
        pc_write_copies_dvar();
}

// Puts the copies in level.cs_restored_copies back where they're missing (and in this session's saved copies).
cs_restore_copies( from_session )
{
    if ( !isdefined( level.cs_restored_copies ) )
        return;

    added = 0;

    for ( k = 0; k < level.cs_restored_copies.size; k++ )
    {
        r = level.cs_restored_copies[k];
        found = 0;

        for ( i = 0; i < level.pc_copies.size; i++ )
        {
            c = level.pc_copies[i];

            if ( c[0] == r[0] && distance2d( c[1], r[1] ) < 8 && abs( c[1][2] - r[1][2] ) < 16 )
                found = 1;
        }

        if ( !found )
        {
            level.pc_copies[level.pc_copies.size] = r;
            added = 1;
        }
    }

    if ( added && from_session )
        pc_write_copies_dvar();
}

// Where a wall (its two end points) is in a list of walls, or -1.
cs_wall_in_list( wall, list )
{
    for ( i = 0; i < list.size; i++ )
    {
        if ( distance( wall[0], list[i][0] ) < 4 && distance( wall[1], list[i][1] ) < 4 )
            return i;
    }

    return -1;
}

// The walls that are marked to stop zombies (a mark whose wall was since removed doesn't count).
cs_marked_zombie_walls()
{
    list = [];

    for ( i = 0; i < level.tb_barriers.size; i++ )
    {
        if ( cs_wall_in_list( level.tb_barriers[i], level.cs_zombie_walls ) >= 0 )
            list[list.size] = level.tb_barriers[i];
    }

    return list;
}

// Prone + ADS + Melee next to one of the walls: it stops zombies too (again to undo). Takes effect
// after setup mode (no zombies come while it's on).
cs_toggle_zombie_wall()
{
    best = -1;
    best_d = 96;

    for ( i = 0; i < level.tb_barriers.size; i++ )
    {
        a = level.tb_barriers[i][0];
        b = level.tb_barriers[i][1];
        p = pointonsegmentnearesttopoint( a, b, self.origin );

        if ( abs( p[2] - self.origin[2] ) > 100 )
            continue;

        d = distance2d( p, self.origin );

        if ( d < best_d )
        {
            best = i;
            best_d = d;
        }
    }

    if ( best < 0 )
    {
        self iprintlnbold( "Stand next to one of the walls" );
        return;
    }

    wall = level.tb_barriers[best];
    k = cs_wall_in_list( wall, level.cs_zombie_walls );

    if ( k >= 0 )
    {
        kept = [];

        for ( i = 0; i < level.cs_zombie_walls.size; i++ )
        {
            if ( i != k )
                kept[kept.size] = level.cs_zombie_walls[i];
        }

        level.cs_zombie_walls = kept;
        self iprintlnbold( "Wall " + best + " lets zombies through again" );
    }
    else
    {
        level.cs_zombie_walls[level.cs_zombie_walls.size] = wall;
        self iprintlnbold( "Wall " + best + " stops zombies too" );
    }

    out = "";

    for ( i = 0; i < level.cs_zombie_walls.size; i++ )
    {
        a = level.cs_zombie_walls[i][0];
        b = level.cs_zombie_walls[i][1];

        if ( i > 0 )
            out = out + ";";

        out = out + a[0] + " " + a[1] + " " + a[2] + " " + b[0] + " " + b[1] + " " + b[2];
    }

    if ( out == "" )
        out = "none";

    setdvar( level.cs_zombie_dvar, out );
}

// ------------------------------------------------------------------
//  Candy Shop setup mode
//    PRONE + MELEE (aim at wall)             -> M14 wall-buy where you aim
//    STAND + MELEE (aim at wall)             -> Olympia wall-buy where you aim
//    CROUCH + MELEE                          -> spawn here (player 1, 2, 3, 4 in turn)
//    ADS + MELEE at one end, then the other  -> solid wall between them
//    CROUCH + ADS + MELEE                    -> remove the last wall
//    PRONE + ADS + MELEE next to a wall      -> it stops zombies too (again to undo)
//    LETHAL at an object, LETHAL again       -> move it where you aim
//    PRONE + LETHAL at an object             -> copy it (then LETHAL places the copy)
//    CROUCH + LETHAL / CROUCH + ADS + LETHAL -> turn the last one 90 / 5 degrees
//    PRONE + ADS + LETHAL                    -> level the last one (no tilt)
// ------------------------------------------------------------------

cs_setup_think()
{
    self endon( "disconnect" );
    level endon( "end_game" );
    flag_wait( "initial_blackscreen_passed" );

    self cs_setup_hud();
    self disableoffhandweapons();  // Lethal picks things up here instead of throwing

    for ( ;; )
    {
        wait 0.05;

        // Prone + ADS + Use (rooms with doors to set): the door you aim at, in turn open / shut / gone.
        if ( isdefined( level.cs_door_func ) && self usebuttonpressed() && self adsbuttonpressed() && self getstance() == "prone" )
        {
            self [[ level.cs_door_func ]]();
            self cs_setup_hud_update();

            while ( self usebuttonpressed() )
                wait 0.05;

            continue;
        }

        // Prone + Use (rooms with a Double Tap machine to place): Double Tap where you aim.
        if ( isdefined( level.cs_dt_func ) && self usebuttonpressed() && self getstance() == "prone" )
        {
            self [[ level.cs_dt_func ]]();
            self cs_setup_hud_update();

            while ( self usebuttonpressed() )
                wait 0.05;

            continue;
        }

        // Crouch + Use (rooms with a grenades wall-buy to place): grenades where you aim.
        if ( isdefined( level.cs_nade_weapon ) && self usebuttonpressed() && self getstance() == "crouch" )
        {
            self cs_capture_grenades();
            self cs_setup_hud_update();

            while ( self usebuttonpressed() )
                wait 0.05;

            continue;
        }

        // Lethal: pick up the object you aim at / put it down where you aim. Crouch + Lethal: turn it.
        if ( self fragbuttonpressed() )
        {
            stance = self getstance();

            if ( stance == "crouch" && self adsbuttonpressed() )
                self pc_turn_moved( 5 );
            else if ( stance == "crouch" )
                self pc_turn_moved( 90 );
            else if ( stance == "prone" && self adsbuttonpressed() )
                self pc_level_moved();
            else if ( stance == "prone" )
                self pc_copy_aimed();
            else
                self pc_grab_or_place();

            self cs_setup_hud_update();

            while ( self fragbuttonpressed() )
                wait 0.05;

            continue;
        }

        if ( !self meleebuttonpressed() )
            continue;

        stance = self getstance();
        ads = self adsbuttonpressed();

        if ( ads && stance == "crouch" )
            self tb_remove_last_barrier();
        else if ( ads && stance == "prone" )
            self cs_toggle_zombie_wall();
        else if ( ads && stance == "stand" )
            self tb_capture_barrier_point();
        else if ( stance == "crouch" )
            self pc_capture_spawn();
        else if ( stance == "prone" )
            self fr_capture_wall( cs_dv( "wall" ) );
        else if ( stance == "stand" )
            self cs_capture_olympia();
        else
            continue;

        self cs_setup_hud_update();

        while ( self meleebuttonpressed() )
            wait 0.05;
    }
}

// Rows 0-3 (title, buttons) are one element each. From row 4 on, two rows share one element (two
// lines): a player only sees so many elements at once.
cs_setup_hud()
{
    self.fr_setup_hud = [];

    for ( i = 0; i < 32; i++ )
    {
        if ( i >= 4 && i % 2 == 1 )
            continue;

        h = self createfontstring( "default", 1.1 );
        h.hidewhenindemo = 1;
        h.archived = 0;  // the menu's element pool (the menu is off in setup mode)
        h setpoint( "TOP", "TOP", 0, 20 + i * 14 );
        h.hidewheninmenu = 1;
        h.sort = 20;
        self.fr_setup_hud[i] = h;
    }

    self.fr_setup_hud[0].color = ( 1, 0.8, 0.2 );
    title = "CANDY SHOP SETUP MODE";

    if ( isdefined( level.cs_setup_title ) )
        title = level.cs_setup_title;

    if ( level.fr_zone > 0 )
        title = title + "  -  " + level.fr_ch.zones[level.fr_zone - 1].name;

    self.fr_setup_hud[0] settext( title );
    controls = "Prone + Melee = M14 where you aim     Stand + Melee = Olympia where you aim     Crouch + Melee = spawn here (player 1, 2, 3, 4 in turn)";

    if ( isdefined( level.cs_nade_weapon ) )
        controls = "Prone + Melee = M14 where you aim     Stand + Melee = Olympia where you aim     Crouch + Use = grenades where you aim     Crouch + Melee = spawn here (players 1-4)";

    if ( isdefined( level.cs_dt_func ) )
        controls = controls + "     Prone + Use = Double Tap where you aim";

    // A room with buttons of its own lists its own (level.cs_controls).
    if ( isdefined( level.cs_controls ) )
        controls = level.cs_controls;

    self.fr_setup_hud[1] settext( controls );
    self.fr_setup_hud[2] settext( "ADS + Melee at each end = solid wall     Crouch + ADS + Melee = remove last wall     Prone + ADS + Melee next to a wall = stops zombies too (again to undo)" );
    self.fr_setup_hud[3] settext( "Lethal = pick up / put down     Prone + Lethal = copy     Prone + ADS + Lethal = level it     Crouch + Lethal = turn 90     Crouch + ADS + Lethal = turn 5" );
    self cs_setup_hud_update();
}

cs_setup_hud_update_all()
{
    players = get_players();

    for ( i = 0; i < players.size; i++ )
        players[i] cs_setup_hud_update();
}

cs_setup_hud_update()
{
    if ( !isdefined( self.fr_setup_hud ) )
        return;

    rows = [];

    for ( i = 4; i < 32; i++ )
        rows[i] = "";

    if ( isdefined( level.fr_wall_origin ) )
        rows[4] = "level." + cs_dv( "wall_origin" ) + " = " + fr_vec_text( level.fr_wall_origin ) + ";  level." + cs_dv( "wall_yaw" ) + " = " + int( level.fr_wall_yaw ) + ";";
    else
        rows[4] = "M14: not set yet";

    if ( isdefined( level.cs_olympia_origin ) )
        rows[5] = "level." + cs_dv( "olympia_origin" ) + " = " + fr_vec_text( level.cs_olympia_origin ) + ";  level." + cs_dv( "olympia_yaw" ) + " = " + int( level.cs_olympia_yaw ) + ";";
    else if ( level.fr_zone == 0 )
        rows[5] = "Olympia: none in the Default";
    else
        rows[5] = "Olympia: not set yet";

    for ( i = 0; i < level.pc_spawn_slots; i++ )
    {
        marker = "";

        if ( i == level.pc_next_slot )
            marker = "   ^3<- next Crouch + Melee^7";

        if ( isdefined( level.pc_spawn_origins[i] ) )
            rows[6 + i] = "level.pc_spawn_origins[" + i + "] = " + fr_vec_text( level.pc_spawn_origins[i] ) + ";  level.pc_spawn_yaws[" + i + "] = " + int( level.pc_spawn_yaws[i] ) + ";" + marker;
        else
            rows[6 + i] = "player " + ( i + 1 ) + " spawn: not set" + marker;
    }

    if ( isdefined( level.cs_info_func ) )
    {
        // Another room's own two lines (the Diner's).
        info = [[ level.cs_info_func ]]();
        rows[10] = info[0];
        rows[11] = info[1];
    }
    else if ( isdefined( level.cs_info_rows ) )
    {
        // Another room's own two lines (the Diner's swapped wall-buys).
        for ( i = 0; i < 2; i++ )
        {
            if ( isdefined( level.cs_info_rows[i] ) )
                rows[10 + i] = level.cs_info_rows[i];
        }
    }
    else
    {
        if ( isdefined( level.cs_claymore_text ) )
            rows[10] = level.cs_claymore_text;
        else
            rows[10] = "claymores: looking for the claymore wall-buy...";

        if ( isdefined( level.cs_candy_text ) )
            rows[11] = level.cs_candy_text;
        else
            rows[11] = "Candy: looking for the candy counter...";

        // (The doorway railing's frame, after the candy on the same line.)
        if ( isdefined( level.cs_rail_text ) )
            rows[11] = rows[11] + "     " + level.cs_rail_text;
    }

    for ( i = 0; i < 8; i++ )
    {
        if ( i < level.tb_barriers.size )
        {
            w = level.tb_barriers[i];
            rows[12 + i] = "level.tb_barriers[" + i + "] = array( " + fr_vec_text( w[0] ) + ", " + fr_vec_text( w[1] ) + " );";

            if ( cs_wall_in_list( w, level.cs_zombie_walls ) >= 0 )
                rows[12 + i] = rows[12 + i] + "   ^3// stops zombies too^7";
        }
        else if ( i == level.tb_barriers.size )
            rows[12 + i] = "wall " + i + ": not set";
    }

    for ( i = 0; i < 4; i++ )
    {
        if ( i < level.pc_moves.size )
        {
            m = level.pc_moves[i];
            rows[20 + i] = "level.pc_moves[" + i + "] = array( " + fr_vec_text( m[0] ) + ", " + fr_vec_text( m[1] ) + ", " + m[2] + pc_tilt_text( m, 3 ) + " );";
        }
        else if ( i == level.pc_moves.size )
            rows[20 + i] = "moved object " + i + ": none";
    }

    for ( i = 0; i < 6; i++ )
    {
        if ( i < level.pc_copies.size )
        {
            c = level.pc_copies[i];
            rows[24 + i] = "level.pc_copies[" + i + "] = array( \"" + c[0] + "\", " + fr_vec_text( c[1] ) + ", " + c[2] + pc_tilt_text( c, 3 ) + " );";
        }
        else if ( i == level.pc_copies.size )
            rows[24 + i] = "copy " + i + ": none";
    }

    rows[30] = "Send the lines above, then restart";

    if ( self == get_players()[0] )
        cs_setup_write( rows );

    // Two rows per element; a text too long to draw keeps just its first row.
    for ( i = 4; i < 32; i = i + 2 )
    {
        text = rows[i];
        both = text + "\n" + rows[i + 1];

        if ( both.size <= 250 )
            text = both;

        self.fr_setup_hud[i] settext( text );
    }
}

// Setup mode's lines also go to a file, rewritten on every change (with scr_allowFileIo 1):
// storage\t6\raw\scriptdata\firstrooms\setup_<room>_z<zone>.txt. After them: each moved object's
// model, and the spots' saved dvars as they stand (everything set this session, more than the screen
// has room for).
cs_setup_write( rows )
{
    if ( !fr_io_available() )
        return;

    out = "";

    for ( i = 4; i < 30; i++ )
    {
        if ( rows[i] != "" )
            out = out + rows[i] + "\n";
    }

    out = out + "\n";
    ents = arraycombine( getentarray( "script_model", "classname" ), getentarray( "script_brushmodel", "classname" ), 1, 0 );

    for ( i = 0; i < level.pc_moves.size; i++ )
    {
        model = "not found";

        for ( k = 0; k < ents.size; k++ )
        {
            if ( isdefined( ents[k].pc_orig ) && distance( ents[k].pc_orig, level.pc_moves[i][0] ) < 4 )
            {
                model = ents[k].model;
                break;
            }
        }

        out = out + "moved object " + i + ": " + model + "\n";
    }

    names = [];
    names[names.size] = cs_dv( "wall" );
    names[names.size] = cs_dv( "nades" );
    names[names.size] = cs_dv( "olympia" );

    for ( i = 0; i < level.pc_spawn_slots; i++ )
        names[names.size] = pc_spawn_dvar( i );

    if ( isdefined( level.fr_barrier_dvar ) )
        names[names.size] = level.fr_barrier_dvar;

    if ( isdefined( level.cs_zombie_dvar ) )
        names[names.size] = level.cs_zombie_dvar;

    names[names.size] = pc_dvar( "pc_moves" );
    names[names.size] = pc_dvar( "pc_copies" );

    if ( isdefined( level.nk_dt_prefix ) )
        names[names.size] = level.nk_dt_prefix + "_dt";

    out = out + "\n";

    for ( i = 0; i < names.size; i++ )
        out = out + names[i] + " = " + getdvar( names[i] ) + "\n";

    // Anything else a room noted while it was being set up (where its fences ended up, ...).
    if ( isdefined( level.cs_setup_notes ) && level.cs_setup_notes.size > 0 )
    {
        out = out + "\n";

        for ( i = 0; i < level.cs_setup_notes.size; i++ )
            out = out + level.cs_setup_notes[i] + "\n";
    }

    prefix = "cs";

    if ( isdefined( level.cs_prefix ) )
        prefix = level.cs_prefix;

    f = fs_fopen( "firstrooms/setup_" + prefix + "_z" + level.fr_zone + ".txt", "write" );
    fs_write( f, out );
    fs_fclose( f );
}

// ==================================================================
//  DINER  (TranZit)
//    The Diner and its roof. The MP5 wall-buy sells an M14 instead and the Galvaknuckles frag
//    grenades; an Olympia on the roof; Double Tap where Speed Cola was (on with the Power setting);
//    no Mystery Box.
//    The Diner's door is open and its roof hatch is built; zombies also come from the roof.
//    100 health (no Juggernog), power-ups on, free Quick Revive in solo. Uses the Candy Shop's
//    setup mode.
//    Since v1.192 the Diner's own code is in BFR_diner.gsc (dn_main, dn_init and what only they use).
//    What's left here under dn_ is what other rooms use too: the climbs (dn_dotraverse), the windows'
//    panels, grenades, power, debris.
// ==================================================================

dn_model_reach( mins, maxs )
{
    return array( maxs[0], 0 - mins[0], maxs[1], 0 - mins[1] );
}

// ------------------------------------------------------------------
//  Wall-buys: the MP5 sells an M14, hanging where the game's gun would (its chalk stays on the wall:
//  the game draws chalk on each player's own screen). The Galvaknuckles sell frag grenades, with
//  Semtex's outline (the game has no frag one) and the same bigger buy area as the other grenade
//  wall-buys. The Olympia hangs where it's set (on the roof).
// ------------------------------------------------------------------

// A wall-buy straight in place of one of the map's: the old one's chalk comes off in the sweep, the new
// chalk goes where it was, the new gun where its gun would hang. Returns the new buy's spot.
fr_swap_wallbuy( old, spot, weapon, slot, chalk, chalk_only, reach )
{
    fr_wb_take_off( old );

    if ( !isdefined( level.fr_model_out ) )
        level.fr_model_out = [];

    level.fr_model_out[slot] = vectordot( old.origin - spot.origin, anglestoright( ( 0, spot.yaw, 0 ) ) );
    fr_spawn_wallbuy( old.origin, spot.yaw, weapon, slot, chalk, chalk_only, reach );

    if ( !isdefined( level.fr_wb_swapped ) )
        level.fr_wb_swapped = [];

    shot = spawnstruct();
    shot.origin = spot.origin;
    shot.yaw = spot.yaw;
    shot.name = weapon + " for " + old.zombie_weapon_upgrade;
    level.fr_wb_swapped[level.fr_wb_swapped.size] = shot;
    return old.origin;
}

// One of the map's wall-buys replaced: it can't be bought any more, and its chalk comes off (each
// player's own game draws it: BFR_look.csc, from the names in the dvar bfr_wb_hide). The rest of the
// map's wall-buys are left as they are.
fr_wb_take_off( w )
{
    if ( is_true( w.fr_wb_off ) )
        return;

    w.fr_wb_off = 1;

    if ( !isdefined( w.trigger_stub ) )
        return;

    maps\mp\zombies\_zm_unitrigger::unregister_unitrigger( w.trigger_stub );

    if ( !isdefined( w.trigger_stub.clientfieldname ) )
        return;

    if ( !isdefined( level.fr_wb_hidden ) )
        level.fr_wb_hidden = "";

    level.fr_wb_hidden = level.fr_wb_hidden + w.trigger_stub.clientfieldname + ";";
    players = get_players();

    for ( i = 0; i < players.size; i++ )
        players[i] fr_gfx_dvar( "bfr_wb_hide", level.fr_wb_hidden );
}

dn_closest_wallbuy( weapon, center )
{
    best = undefined;
    best_d = 0;

    for ( i = 0; i < level._spawned_wallbuys.size; i++ )
    {
        w = level._spawned_wallbuys[i];

        if ( !isdefined( w.zombie_weapon_upgrade ) || w.zombie_weapon_upgrade != weapon )
            continue;

        d = distancesquared( w.origin, center );

        if ( !isdefined( best ) || d < best_d )
        {
            best = w;
            best_d = d;
        }
    }

    return best;
}

// Where the game's own gun hangs for a wall-buy (its model's spot and facing).
dn_wallbuy_spot( w )
{
    spot = spawnstruct();
    spot.origin = w.origin;
    spot.yaw = 0;

    if ( isdefined( w.angles ) )
        spot.yaw = int( w.angles[1] );

    if ( isdefined( w.target ) )
    {
        t = getstruct( w.target, "targetname" );

        if ( isdefined( t ) && isdefined( t.origin ) )
        {
            spot.origin = t.origin;

            if ( isdefined( t.angles ) )
                spot.yaw = int( t.angles[1] );
        }
    }

    return spot;
}

// A solid panel in the doorway's wall, so the crowd outside can't push a zombie waiting its turn through
// the boards. Its paths are left alone (zombies still head this way), and the vault goes through it, as
// the Garage's front door's does.
dn_four_panel( bar )
{
    // (Facing along the doorway, as the zombie walls' panels do: 64 across it, 10 thick.)
    side = anglestoright( ( 0, bar.yaw, 0 ) );
    angles = vectortoangles( side );
    spot = bar.inside + bar.out * ( bar.thick * 0.5 );

    for ( i = 0; i < 2; i++ )
    {
        piece = spawn( "script_model", spot + ( 0, 0, 32 + i * 64 ) );
        piece.angles = ( 0, angles[1], 0 );
        piece setmodel( "collision_wall_64x64x10_standard" );
        piece ghost();
    }
}

// Four barriers: from outside, a zombie heads for whichever entrance is the way to you, which is good
// spawn control, but it means they all do. So about this many go to the other one instead.
dn_four_other_share()
{
    return 30;
}

// The spot just outside the entrance a zombie's sent to instead (once chosen, it keeps it), or undefined
// for one going its own way. Only zombies from outside, and only until they've vaulted in.
dn_four_detour( zombie, enemy )
{
    if ( is_true( zombie.dn_four_done ) || !isdefined( level.gr_bars ) || level.gr_bars.size < 2 )
        return undefined;

    if ( !isdefined( zombie.dn_four_bar ) )
    {
        zombie.dn_four_bar = -1;

        if ( isdefined( zombie.spawn_point ) && dn_spot_entry( zombie.spawn_point ) == "door" && randomint( 100 ) < dn_four_other_share() )
        {
            zombie.dn_four_bar = 0;

            if ( distance2d( enemy.origin, level.gr_bars[1].inside ) > distance2d( enemy.origin, level.gr_bars[0].inside ) )
                zombie.dn_four_bar = 1;
        }
    }

    if ( zombie.dn_four_bar < 0 )
        return undefined;

    bar = level.gr_bars[zombie.dn_four_bar];
    return bar.inside + bar.out * 70;
}

// Sandbags and their vault (gr_front_door_barrier) on a doorway set by hand as a wall in setup mode:
// the wall's two ends, its box at waist height (the doorway's frame is looked for from there, and may
// be up to slack off the line set: 40, or more for a line that couldn't be set right in the doorway).
fr_line_barrier( line, slack )
{
    if ( !isdefined( slack ) )
        slack = 40;

    a = line[0];
    b = line[1];
    lo = ( a[0], a[1], a[2] );
    hi = ( b[0], b[1], b[2] );

    if ( b[0] < a[0] )
    {
        lo = ( b[0], lo[1], lo[2] );
        hi = ( a[0], hi[1], hi[2] );
    }

    if ( b[1] < a[1] )
    {
        lo = ( lo[0], b[1], lo[2] );
        hi = ( hi[0], a[1], hi[2] );
    }

    // (Its box at waist height: the sandbags' frame is looked for from there.)
    z = ( a[2] + b[2] ) / 2 + 40;
    gr_front_door_barrier( ( lo[0], lo[1], z ), ( hi[0], hi[1], z ), slack );
}

// ------------------------------------------------------------------
//  The Diner's door (between it and the gas station) is opened at the start, so the Diner, its
//  roof and the gas station are live game areas (outside them the game kills you). A wall in the
//  doorway keeps players in.
// ------------------------------------------------------------------

// Debris in the way (if the Diner's door is debris): taken away like a bought one.
dn_clear_debris()
{
    if ( !isdefined( self.target ) )
        return;

    junk = getentarray( self.target, "targetname" );

    for ( i = 0; i < junk.size; i++ )
    {
        junk[i] connectpaths();
        junk[i] delete();
    }

    trigs = getentarray( self.target, "target" );

    for ( i = 0; i < trigs.size; i++ )
        trigs[i] trigger_off();
}

// ------------------------------------------------------------------
//  Grenades, Double Tap, the roof
// ------------------------------------------------------------------

dn_spawn_grenades()
{
    fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    if ( isdefined( level.cs_nade_origin ) )
        fr_spawn_wallbuy( level.cs_nade_origin, level.cs_nade_yaw, level.cs_nade_weapon, "nades", level.cs_nade_chalk, 1, level.cs_nade_reach );
}

// Power on (menu): the Double Tap machine (where Speed Cola was) is on from the start. The rest of
// TranZit's power stays off. Power off: it stays off.
dn_power()
{
    fr_wait_setup();
    wait 1;

    if ( level.fr_power_setting )
        level notify( "doubletap_on" );
}

// Roof: the jump up the back wall by the sign starts this many units closer to the wall, on the ground
// out of sight, so the whole jump lands that much further onto the roof (no slide). Console:
// dn_roof_push <units> (20 by default, 0 = the game's own jump).
dn_roof_push()
{
    if ( getdvar( "dn_roof_push" ) == "" )
        setdvar( "dn_roof_push", 20 );

    push = getdvarint( "dn_roof_push" );

    if ( push <= 0 || !isdefined( self.traversestartnode.target ) )
        return;

    end = getnode( self.traversestartnode.target, "targetname" );

    if ( !isdefined( end ) )
        return;

    dir = vectornormalize( ( end.origin[0] - self.traversestartnode.origin[0], end.origin[1] - self.traversestartnode.origin[1], 0 ) );
    self forceteleport( self.origin + dir * push, self.angles );
}

// Where a spawn spot's zombies come in, the way the game sends them: "hatch" (the roof's), "window"
// (they go to one of the Diner's windows and tear in) or "door" (they walk straight in, or tear into a
// building next door and walk over: the front door). Worked out once per spot.
dn_spot_entry( spot )
{
    if ( isdefined( spot.dn_entry ) )
        return spot.dn_entry;

    if ( !isdefined( level.exterior_goals ) || level.exterior_goals.size == 0 )
        return "door";

    dn_mark_diner_windows();
    entry = "door";
    goal = undefined;
    roof = level.zones["zone_diner_roof"];
    walk_in = isdefined( spot.script_string ) && spot.script_string == "find_flesh";

    if ( isdefined( roof.spawn_locations ) && isinarray( roof.spawn_locations, spot ) )
        entry = "hatch";
    else if ( !isdefined( spot.script_string ) && isdefined( spot.target ) && spot.target != "" )
    {
        // Sent to the window nearest what it targets.
        t = getent( spot.target, "targetname" );

        if ( !isdefined( t ) )
            t = getstruct( spot.target, "targetname" );

        if ( !isdefined( t ) )
            t = getnode( spot.target, "targetname" );

        if ( isdefined( t ) )
            goal = getclosest( t.origin, level.exterior_goals );
    }
    else if ( !walk_in && isdefined( spot.script_string ) )
    {
        // Sent to the window with its name.
        for ( i = 0; i < level.exterior_goals.size; i++ )
        {
            if ( isdefined( level.exterior_goals[i].script_string ) && level.exterior_goals[i].script_string == spot.script_string )
                goal = level.exterior_goals[i];
        }
    }
    else if ( !walk_in )
        goal = getclosest( spot.origin, level.exterior_goals );  // the window nearest it

    if ( entry != "hatch" && isdefined( goal ) && is_true( goal.dn_diner_window ) )
        entry = "window";

    spot.dn_entry = entry;
    return entry;
}

// Which windows are the Diner's own: one side of the window inside the Diner's area.
dn_mark_diner_windows()
{
    if ( is_true( level.dn_windows_marked ) || !isdefined( level.exterior_goals ) )
        return;

    level.dn_windows_marked = 1;
    probe = spawn( "script_origin", ( 0, 0, 0 ) );

    for ( i = 0; i < level.exterior_goals.size; i++ )
    {
        w = level.exterior_goals[i];

        if ( !isdefined( w ) )
            continue;

        mid = w.origin;
        yaw = 0;

        if ( isdefined( w.angles ) )
            yaw = w.angles[1];

        if ( isdefined( w.zbarrier ) )
        {
            mid = w.zbarrier.origin;
            yaw = w.zbarrier.angles[1];
        }

        across = anglestoforward( ( 0, yaw, 0 ) );

        for ( side = -1; side <= 1; side = side + 2 )
        {
            probe.origin = mid + across * ( 48 * side ) + ( 0, 0, 32 );

            if ( probe maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_din", 1 ) )
                w.dn_diner_window = 1;
        }
    }

    probe delete();
}

// ------------------------------------------------------------------
//  Both Sides (beta 1.1): the hatch joins the two floors. A zombie downstairs after someone on the roof
//  goes up through it (the game's own climb), and one on the roof after someone downstairs comes down
//  through it (the jump down, played at the hole), instead of out through the boarded doors and round
//  the outside (they ran at the door barriers, or jumped off the roof and came the long way round).
// ------------------------------------------------------------------

// Where a zombie heads to cross floors through the hatch (its top, on the roof: from downstairs the way
// there is the climb up), or undefined if it's on the same floor as the player it's after.
dn_hub_goal( z, e )
{
    if ( !is_true( level.dn_hub ) || !isdefined( e ) || ( isdefined( z.dn_hub_time ) && gettime() - z.dn_hub_time < 2000 ) )
        return undefined;

    if ( ( z.origin[2] > 100 ) == ( e.origin[2] > 100 ) )
        return undefined;

    // (Downstairs: only one in the Diner. One outside comes in or climbs up the usual ways.)
    if ( z.origin[2] < 100 && !z maps\mp\zombies\_zm_zonemgr::entity_in_zone( "zone_din", 1 ) )
        return undefined;

    return level.dn_hatch_top.origin;
}

// ------------------------------------------------------------------
//  Boarded windows: zombies that walk straight at you (the ones that skip the boards) can't climb in
//  through a window while any of its boards are up. They come in through the open doorway instead,
//  or through a window once all its boards are torn down. (The game never does this itself: in BO2
//  its blocker_disconnect_paths() is empty, so a window's climb stays in every route, boards or not.)
//  Three ways at once: a blocker in the window that cuts their way through it, the game's climbs
//  through the window themselves taken out (a climb is a jump between two spots, which the blocker
//  alone doesn't always stop), and any such climb still in a zombie's route stopped before it starts
//  (dn_dotraverse), the zombie then tearing in at that window the game's way. One test says which
//  climbs go through a window: dn_climb_window.
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  The counter downstairs. The game has four vaults over it (two spots, a vault each way at each), and
//  they can't be taken out of the zombies' routes (unlink_nodes leaves them linked, and a path blocker
//  over them doesn't cut them either). Going over is always the shortest way to a player across the
//  counter, so zombies went over whenever they could, and stopping them there left them stuck.
//  So zombies are steered instead. One across the counter from the player it's after:
//  - while that player is between your two points along the counter (dn_ctr_a / dn_ctr_b, set in the
//    console: "set dn_ctr_mark 1" where you stand, twice), it walks to the one vault spot (the game's
//    vault nearest the counter's middle, in the blood by the till) and goes over there, either way;
//  - otherwise it's sent round the nearer end of the counter, then chases you as usual.
//  Any of the game's vaults a zombie still starts is stopped, and it's sent round the end.
// ------------------------------------------------------------------

// "b" behind the counter, "f" in front, from how far a spot is behind its line.
dn_ctr_side_key( behind )
{
    if ( behind > 0 )
        return "b";

    return "f";
}

// What a zombie across the counter from the player it's after does (rebuilt 2026-11-17, the user:
// "start from scratch"). Why the counter was such a problem: the game's four vaults over it are always
// the shortest way to a player across it and can't be taken out of the zombies' routes, so whenever a
// zombie was let go before it was round (at the end, or after a second or two), the game sent it back
// along the counter for a vault, and it was turned round again: back and forth.
// Now a zombie across from you chooses once: over at the middle vault (you're in the vault stretch
// between dn_ctr_a and dn_ctr_b) or round the nearer end. It keeps that choice, and it isn't let go,
// until it's round on your side; from there the game chases as usual. Round an end it heads for a spot
// just past the end on its own side, then (past the end) one just past it on your side.
// Undefined: not across (or you're straight out past an end, nothing between you). plan.vault 1 = over
// (plan.side, plan.spot: its start on the zombie's side); 0 = round (plan.spot).
dn_counter_plan( z, enemy )
{
    if ( !isdefined( level.dn_ctr_vault ) || !isdefined( enemy ) || !is_player_valid( enemy ) )
        return undefined;

    mid = level.dn_ctr_mid;

    if ( abs( z.origin[2] - mid[2] ) > 40 || abs( enemy.origin[2] - mid[2] ) > 48 )
        return undefined;

    zs = vectordot( z.origin - mid, level.dn_ctr_back );
    za = vectordot( z.origin - mid, level.dn_ctr_along );
    es = vectordot( enemy.origin - mid, level.dn_ctr_back );
    ea = vectordot( enemy.origin - mid, level.dn_ctr_along );
    lo = level.dn_ctr_end_lo;
    hi = level.dn_ctr_end_hi;

    if ( zs * es >= 0 || abs( zs ) > 250 || za < lo - 250 || za > hi + 250 )
        return undefined;

    if ( ( ea < lo || ea > hi ) && abs( es ) < 20 )
        return undefined;

    // (Only zombies in the Diner: one outside is left to line up for its door or window.)
    if ( !fr_drop_in_area( z.origin ) )
        return undefined;

    now = gettime();
    kept = isdefined( z.dn_ctr_choice_time ) && now - z.dn_ctr_choice_time < 1000 && isdefined( z.dn_ctr_choice_enemy ) && z.dn_ctr_choice_enemy == enemy;

    // (Not up at the counter yet and nothing chosen: it comes at you, to the counter across from you,
    // and chooses there. From a window they ran straight for the corner, the user said, 2026-11-17.)
    if ( !kept && abs( zs ) > 110 )
    {
        if ( !isdefined( z.dn_ctr_wide ) )
            z.dn_ctr_wide = randomint( 20 );

        a = ea + ( z.dn_ctr_wide - 20 ) * 2;

        if ( a < lo + 20 )
            a = lo + 20;
        else if ( a > hi - 20 )
            a = hi - 20;

        side = 82;

        if ( zs < 0 )
            side = -82;

        p = mid + level.dn_ctr_along * a + level.dn_ctr_back * side;
        plan = spawnstruct();
        plan.side = dn_ctr_side_key( zs );
        plan.vault = 0;
        plan.spot = ( p[0], p[1], z.origin[2] );
        return plan;
    }

    if ( !kept )
    {
        z.dn_ctr_choice_vault = ( za > lo && za < hi && ea >= level.dn_ctr_lo && ea <= level.dn_ctr_hi && abs( es ) < 130 );
        z.dn_ctr_wide = randomint( 20 );
        z.dn_ctr_choice_end = dn_counter_nearer_end( z, enemy.origin, zs );
        z.dn_ctr_choice_enemy = enemy;
    }

    z.dn_ctr_choice_time = now;
    plan = spawnstruct();
    plan.side = dn_ctr_side_key( zs );
    plan.vault = z.dn_ctr_choice_vault;

    if ( plan.vault )
    {
        plan.spot = dn_counter_vault_origin( plan.side, z );
        return plan;
    }

    end = lo;
    dir = -1;

    if ( z.dn_ctr_choice_end == "hi" )
    {
        end = hi;
        dir = 1;
    }

    // (Still alongside the counter: its own side's corner. Past the end: round to yours.)
    // (Each its own spot round the corner, up to 20 wider and 10 further past: all aiming for the one
    // spot, they piled up on the corner, stood stuck, and one got shoved out of the pile, sliding.)
    if ( ( za - end ) * dir < 8 )
        plan.spot = dn_counter_end_spot( z.dn_ctr_choice_end, zs, z.origin[2], z.dn_ctr_wide );
    else
        plan.spot = dn_counter_end_spot( z.dn_ctr_choice_end, 0 - zs, z.origin[2], z.dn_ctr_wide );

    return plan;
}

// How far past the counter's end its tip spot is (console: dn_ctr_hug_past).
dn_counter_tip_past()
{
    if ( getdvar( "dn_ctr_hug_past" ) != "" )
        return getdvarfloat( "dn_ctr_hug_past" );

    // (Measured 2026-11-17: the counter's end piece reaches about 7 past where its end was found, and it
    // is about 51 deep behind the counter near both ends. At 14 past, zombies rubbed on it, stood
    // pinned, and were shoved out of the pile: the slides. 28 clears it.)
    return 28;
}

// Where a zombie starts the middle vault from, on side k: the vault's own spot, or up to 20 along the
// counter either way from it, wherever the zombie already is, so a crowd goes over side by side
// instead of all pushing for the one spot (where some stood stuck waiting).
dn_counter_vault_origin( k, z )
{
    v = level.dn_ctr_vault[k];
    off = vectordot( z.origin - v.origin, level.dn_ctr_along );

    if ( off > 20 )
        off = 20;
    else if ( off < -20 )
        off = -20;

    return v.origin + level.dn_ctr_along * off;
}

// Round the counter's end ("lo" or "hi") from side zs: a spot just past that end, just out from the
// counter's face on that side, at height h, so they curve round the corner instead of running straight
// down the strip and turning only once they're past. Tune live from the console: dn_ctr_hug_out (out
// from the face) and dn_ctr_hug_past (past the end).
dn_counter_end_spot( end, zs, h, wide )
{
    if ( !isdefined( wide ) )
        wide = 0;

    // (As tight as the corner spot for a player past the end, dn_counter_hug_goal: it was 24 out and 28
    // past, which swung them wide of the corner.)
    hug = 20;
    past = dn_counter_tip_past();

    if ( getdvar( "dn_ctr_hug_out" ) != "" )
        hug = getdvarfloat( "dn_ctr_hug_out" );

    out = level.dn_ctr_face[end + dn_ctr_side_key( zs )] + hug + wide;
    past = past + wide * 0.5;

    if ( zs < 0 )
        out = 0 - out;

    d = level.dn_ctr_end_lo - past;

    if ( end == "hi" )
        d = level.dn_ctr_end_hi + past;

    p = level.dn_ctr_mid + level.dn_ctr_along * d + level.dn_ctr_back * out;
    return ( p[0], p[1], h );
}

// The end ("lo" or "hi") that makes the shorter way round from a zombie on side zs to a point.
dn_counter_nearer_end( z, target, zs )
{
    lo = dn_counter_end_spot( "lo", zs, z.origin[2] );
    hi = dn_counter_end_spot( "hi", zs, z.origin[2] );

    if ( distance2d( z.origin, hi ) + distance2d( hi, target ) < distance2d( z.origin, lo ) + distance2d( lo, target ) )
        return "hi";

    return "lo";
}

// A zombie about to take one of the game's counter vaults (they're always in its route): it doesn't,
// and goes where dn_counter_plan says (the middle vault is played by dn_counter_vault), or (no plan)
// round the end nearer you for a moment.
dn_counter_blocked()
{
    if ( !isdefined( level.dn_ctr_links ) )
        return 0;

    start = self fr_neg_start();

    if ( !isdefined( start ) )
        return 0;

    for ( i = 0; i < level.dn_ctr_links.size; i++ )
    {
        if ( level.dn_ctr_links[i][0] != start )
            continue;

        plan = dn_counter_plan( self, self.favoriteenemy );

        if ( isdefined( plan ) )
        {
            self setgoalpos( plan.spot );
            return 1;
        }

        zs = vectordot( self.origin - level.dn_ctr_mid, level.dn_ctr_back );
        target = level.dn_ctr_mid;

        if ( isdefined( self.favoriteenemy ) )
            target = self.favoriteenemy.origin;

        hub = dn_hub_goal( self, self.favoriteenemy );

        if ( isdefined( hub ) )
            target = hub;

        self.dn_ctr_force = dn_counter_end_spot( dn_counter_nearer_end( self, target, zs ), zs, self.origin[2] );
        self.dn_ctr_force_time = gettime();
        self setgoalpos( self.dn_ctr_force );
        return 1;
    }

    return 0;
}

// Taken out unseen and sent again from another spot (not a kill: no points, no power-up).
dn_send_again()
{
    self.dn_sent_again = 1;
    self hide();
    self.no_powerups = 1;
    level.zombie_total++;
    self maps\mp\zombies\_zm_spawner::reset_attack_spot();
    self notify( "zombie_delete" );
    self dodamage( self.health + 666, self.origin, self );
}

// Copy of maps\mp\animscripts\traverse\zm_shared::dotraverse(), which every climb a zombie makes goes
// through. (The window's own climb-in, zm_mantle_over_40, calls it straight: it never asks
// level.ignore_traverse, so a check there misses exactly that climb.) The change: a climb through one of
// the Diner's windows while any of its boards are up isn't made (dn_climb_blocked).
dn_dotraverse( traversestate, traversealias, no_powerups )
{
    // (A room's own climbs to stop: the Warehouse's, v1.2.)
    if ( isdefined( level.fr_traverse_gate ) && self [[ level.fr_traverse_gate ]]() )
        return;

    if ( self dn_climb_blocked() )
        return;

    if ( self dn_counter_blocked() )
        return;

    if ( self gr_crawl_blocked() )
        return;

    if ( self dw_climb_cut() || self dw_hole_climb() )
        return;

    self endon( "killanimscript" );
    self traversemode( "nogravity" );
    self traversemode( "noclip" );
    old_powerups = 0;

    if ( isdefined( no_powerups ) && no_powerups )
    {
        old_powerups = self.no_powerups;
        self.no_powerups = 1;
    }

    self.is_traversing = 1;
    self notify( "zombie_start_traverse" );
    self.traversestartnode = self fr_neg_start();
    self orientmode( "face angle", self.traversestartnode.angles[1] );
    self.traversestartz = self.origin[2];

    if ( isdefined( self.pre_traverse ) )
        self [[ self.pre_traverse ]]();

    // Roof and Both Sides: the jump up the back wall by the sign starts a little closer to the wall, so
    // they land further in (dn_roof_push).
    if ( isdefined( level.dn_zone ) && level.dn_zone != 1 && isdefined( self.traversestartnode ) && isdefined( self.traversestartnode.animscript ) && self.traversestartnode.animscript == "zm_traverse_diner_roof_up" )
        self dn_roof_push();

    // Candy Shop: the drop through the stairwell hole lands further back (cs_drop_spot). Another room's
    // own: level.fr_drop_spot_func (the Church's, BFR_church.gsc).
    drop = undefined;

    if ( isdefined( level.fr_drop_spot_func ) && isdefined( self.traversestartnode ) )
        drop = self [[ level.fr_drop_spot_func ]]();
    else if ( level.fr_mapkey == "buried" && isdefined( self.traversestartnode ) )
        drop = self cs_drop_spot();

    if ( isdefined( drop ) )
        self animscripted( drop, ( 0, self.traversestartnode.angles[1], 0 ), traversestate, traversealias );
    else
        self setanimstatefromasd( traversestate, traversealias );
    self maps\mp\animscripts\zm_shared::donotetracks( "traverse_anim" );
    self traversemode( "gravity" );
    self.a.nodeath = 0;

    if ( isdefined( self.post_traverse ) )
        self [[ self.post_traverse ]]();

    self maps\mp\animscripts\zm_run::needsupdate();

    if ( !self.isdog )
        self maps\mp\animscripts\zm_run::moverun();

    self.is_traversing = 0;
    self notify( "zombie_end_traverse" );

    if ( isdefined( no_powerups ) && no_powerups )
        self.no_powerups = old_powerups;
}

// A zombie about to start a climb through a window that has any boards up: it doesn't, before it's moved
// at all. The climb is taken out of the routes until the window's boards are all torn down (it's added
// to the window's list, so it comes back with them). A zombie outside then goes for that window the
// game's way, boards first (dn_tear_in); one in the Diner on its way out to a window comes for you
// instead (dn_chase). (Just stopping it isn't enough: its chase points it straight back at the same climb.)
dn_climb_blocked()
{
    if ( !is_true( level.dn_windows_ready ) )
        return 0;

    start = self fr_neg_start();

    if ( !isdefined( start ) || !isdefined( start.target ) )
        return 0;

    end = getnode( start.target, "targetname" );

    if ( !isdefined( end ) )
        return 0;

    w = dn_climb_window( start.origin, end.origin );

    if ( !isdefined( w ) || maps\mp\zombies\_zm_utility::all_chunks_destroyed( w, w.barrier_chunks ) )
        return 0;

    if ( !dn_link_listed( start, end ) )
        w.dn_links[w.dn_links.size] = array( start, end );

    if ( nodesarelinked( start, end ) )
        unlinknodes( start, end );

    self setgoalpos( self.origin );

    if ( !fr_is_normal_zombie( self ) )
        return 1;

    // Which end is outside: the one nearer the window's spot out front (where the game sends its zombies).
    if ( distance2d( start.origin, w.origin ) < distance2d( end.origin, w.origin ) )
        self thread dn_tear_in( w );
    else if ( isdefined( self.ai_state ) && self.ai_state == "zombie_goto_entrance" )
        self thread dn_chase();

    return 1;
}

// A zombie stopped outside a boarded window: it goes for that window, the game's own way
// (zombie_goto_entrance: tear the boards down, its climb-in, then it comes for you).
dn_tear_in( w )
{
    self endon( "death" );

    if ( isdefined( self.ai_state ) && self.ai_state == "zombie_goto_entrance" && isdefined( self.first_node ) && self.first_node == w )
        return;

    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    self notify( "stop_zombie_goto_entrance" );
    self maps\mp\zombies\_zm_spawner::reset_attack_spot();
    wait 0.05;
    self.first_node = w;
    self thread maps\mp\zombies\_zm_spawner::zombie_goto_entrance( w );
    wait 0.1;

    // It's standing at the window already: its walk there counts as done (tearing in, it steps up to
    // its spot at the boards itself).
    if ( !is_true( self.got_to_entrance ) )
        self notify( "goal" );
}

// A zombie in the Diner on its way back out to a window to tear in at: it's in already, so it comes for
// you (as the game has a zombie do once it's climbed in).
dn_chase()
{
    self endon( "death" );
    self notify( "stop_zombie_goto_entrance" );
    self maps\mp\zombies\_zm_spawner::reset_attack_spot();
    wait 0.05;
    self maps\mp\zombies\_zm_spawner::zombie_setup_attack_properties();
    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
    self maps\mp\zombies\_zm_spawner::zombie_complete_emerging_into_playable_area();
}

// The Diner window a climb from p to q goes through (it crosses the window's wall within the window's
// width, at its height: dn_window_crossing), or undefined. The one it crosses nearest the middle of.
dn_climb_window( p, q )
{
    if ( !isdefined( level.dn_windows ) )
        return undefined;

    best = undefined;
    best_side = 0;

    for ( i = 0; i < level.dn_windows.size; i++ )
    {
        side = level.dn_windows[i] dn_window_crossing( p, q );

        if ( side >= 0 && ( !isdefined( best ) || side < best_side ) )
        {
            best = level.dn_windows[i];
            best_side = side;
        }
    }

    return best;
}

// Whether a climb is already in some window's list (each climb belongs to one window only).
dn_link_listed( a, b )
{
    if ( !isdefined( level.dn_windows ) )
        return 0;

    for ( k = 0; k < level.dn_windows.size; k++ )
    {
        links = level.dn_windows[k].dn_links;

        if ( !isdefined( links ) )
            continue;

        for ( m = 0; m < links.size; m++ )
        {
            if ( links[m][0] == a && links[m][1] == b )
                return 1;
        }
    }

    return 0;
}

// How far from the window's middle (along its wall) a line from p to q crosses the window, or -1 if it
// doesn't cross it.
dn_window_crossing( p, q )
{
    if ( !isdefined( self.dn_mid ) || !isdefined( self.dn_across ) )
        return -1;

    mid = self.dn_mid;
    across = self.dn_across;
    sp = ( p[0] - mid[0] ) * across[0] + ( p[1] - mid[1] ) * across[1];
    sq = ( q[0] - mid[0] ) * across[0] + ( q[1] - mid[1] ) * across[1];

    // One end each side of the wall (or one end on it: both windows' own climbs start on its line),
    // neither far off.
    if ( sp * sq > 0 || sp == sq || abs( sp ) > 160 || abs( sq ) > 160 )
        return -1;

    t = sp / ( sp - sq );
    x = p + ( q - p ) * t;

    if ( x[2] < self.dn_low - 16 || x[2] > self.dn_high )
        return -1;

    side = abs( ( x[0] - mid[0] ) * ( 0 - across[1] ) + ( x[1] - mid[1] ) * across[0] );

    if ( side > 40 )
        return -1;

    return side;
}

// ==================================================================
//  GARAGE  (TranZit)
//    The garage next to the Diner (the shield's workbench). Its doors are open (the front door's own
//    door stands shut in its doorway, behind a wall). The back doorway between the two sides has a
//    door shut in it. Zones: A = both sides without the bathroom, B = the Olympia side and the
//    bathroom. No Mystery Box. The M14, an Olympia, a grenades
//    wall-buy and a Double Tap machine (with the Power setting) go where you put them in setup
//    mode. 100 health (no Juggernog), power-ups on, free Quick Revive in solo. Uses the Candy
//    Store's setup mode.
//    Since v1.192 the Garage's own code is in BFR_garage.gsc (gr_main, gr_init and what only they use).
//    What's left here under gr_ is what other rooms use too: the real window barricades (gr_make_barricade,
//    the board tearing and rebuilding), doorways and doors, the Double Tap flush and the box.
// ==================================================================

// The Double Tap machine on the floor, with its back flat against the wall it was put by (a hair
// into it, so no gap shows). Works out the model's own size; the side that goes to the wall is the
// game's machines' back side (if a wall is there), otherwise the side nearest a wall.
gr_flush_dt( origin, yaw, ignore )
{
    // (ignore: something standing there its traces go through, like a Nuketown perk spot's prop.)
    down = bullettrace( origin + ( 0, 0, 40 ), origin - ( 0, 0, 120 ), 0, ignore );

    if ( down["fraction"] < 1 )
        origin = ( origin[0], origin[1], down["position"][2] );

    t = spawn( "script_model", origin - ( 0, 0, 10000 ) );
    t.angles = ( 0, 0, 0 );
    t setmodel( "zombie_vending_doubletap2" );
    reach = dn_model_reach( t getmins(), t getmaxs() );
    t delete();

    f = anglestoforward( ( 0, yaw, 0 ) );
    r = anglestoright( ( 0, yaw, 0 ) );
    dirs = array( f, f * -1, r * -1, r );
    center = origin + ( 0, 0, 40 );
    best = -1;
    best_gap = 48;

    for ( i = 0; i < 4; i++ )
    {
        len = reach[i] + 64;
        trace = bullettrace( center, center + dirs[i] * len, 0, ignore );

        if ( trace["fraction"] >= 1 )
            continue;

        gap = trace["fraction"] * len - reach[i];

        if ( gap <= -24 || gap >= 48 )
            continue;

        if ( isdefined( level.gr_perk_back ) && level.gr_perk_back == i )
        {
            best = i;
            best_gap = gap;
            break;
        }

        if ( gap < best_gap )
        {
            best = i;
            best_gap = gap;
        }
    }

    if ( best < 0 )
        return origin;

    return origin + dirs[best] * ( best_gap - 1 );
}

// ------------------------------------------------------------------
//  The garage: its doors open at the start, as if bought (the bathroom, the back). The front door's
//  own door goes back in its doorway, shut, with a zombie wall across it; the metal garage door goes
//  back down, and zombies crawl in under it (the game's own way in). The wall set across the front in
//  setup mode keeps players in.
// ------------------------------------------------------------------



// Zone B's open front door: sandbags across its doorway (level.gr_barrier_model), and zombies coming in
// vault them like the Candy Shop's railing (dw_vault_watch: its line is level.dw_open_walls). The
// doorway from where the door stood shut (door_min, door_max: as the zombie wall in the other zones
// does it), then centred in its frame as it's measured (cs_doorway_frame). Just looks: the wall across
// the front stops players, and zombies walk through.
gr_front_door_barrier( door_min, door_max, slack )
{
    // (How far the frame found can be from the doorway given, in its middle and its width, and still be
    // its own: 24, or more for a doorway set by hand in setup mode.)
    if ( !isdefined( slack ) )
        slack = 24;

    if ( isdefined( door_min ) && ( door_max[0] - door_min[0] > 16 || door_max[1] - door_min[1] > 16 ) )
    {
        mid = ( door_min + door_max ) * 0.5;
        dir = ( 1, 0, 0 );
        width = door_max[0] - door_min[0];

        if ( door_max[1] - door_min[1] > width )
        {
            dir = ( 0, 1, 0 );
            width = door_max[1] - door_min[1];
        }
    }
    else if ( isdefined( level.gr_front_door ) )
    {
        mid = level.gr_front_door + ( 0, 0, 40 );
        dir = ( 1, 0, 0 );
        width = 56;
    }
    else
        return;

    // The floor right there.
    ground = mid;
    trace = bullettrace( mid, mid - ( 0, 0, 120 ), 0, undefined );

    if ( trace["fraction"] < 1 )
        ground = trace["position"];

    // (A trace starting inside the doorway's player wall finds nothing, or the wall: the doorway's own
    // bottom is the floor then.)
    if ( isdefined( door_min ) && ( trace["fraction"] < 0.01 || ground[2] > door_min[2] + 8 ) )
        ground = ( mid[0], mid[1], door_min[2] );

    // Centred in the frame. (A frame well off from where the door stood isn't its own: not used.)
    centre = ground;
    f = cs_doorway_frame( ground, dir );

    if ( isdefined( f ) && isdefined( door_min ) && ( distance2d( f.centre, ground ) > slack || abs( f.width - width ) > slack ) )
        f = undefined;

    if ( isdefined( f ) )
    {
        centre = ( f.centre[0], f.centre[1], ground[2] );
        width = f.width;
        level.gr_barrier_text = "Front door sandbags: frame " + int( width ) + " wide at " + fr_vec_text( centre );
    }
    else
        level.gr_barrier_text = "Front door sandbags: frame NOT FOUND (where the door stood, " + int( width ) + " wide)";

    if ( level.fr_setup_mode )
        cs_setup_hud_update_all();

    gr_sandbags_at( centre, width, dir );
}

// ------------------------------------------------------------------
//  Alley: the doorway from the lobby through to the service bay (level.gr_lobby_doorway, left of the
//  grenades) is a window like the front door's: sandbags in it, one of the map's real windows on its
//  bay side (boards torn off by zombies in the bay, rebuilt from the lobby), and a solid panel in the
//  wall so nobody walks or is pushed through (the vault goes through it, as the Diner's doors'). The
//  wall's two faces are measured beside the doorway as the map loads.
// ------------------------------------------------------------------

// The sandbags across the front doorway, from its middle on the floor, width and direction along it
// (measured, or baked in: level.gr_sandbags_baked, placed as the map loads), and their vault.
gr_sandbags_at( centre, width, dir )
{
    level.dw_open_walls = array( array( centre - dir * ( width / 2 ), centre + dir * ( width / 2 ) ) );
    level.gr_sandbag_spot = array( centre, width, dir );  // (for the bake log)
    level thread dw_vault_watch();

    // As many as fill it (one in a door), side by side, each across the doorway (their length runs along
    // their own sideways axis).
    count = int( ( width + 16 ) / 64 );

    if ( count < 1 )
        count = 1;

    facing = vectortoangles( dir );

    for ( k = 0; k < count; k++ )
    {
        piece = spawn( "script_model", centre + dir * ( ( k + 0.5 ) * width / count - width / 2 ) );
        piece.angles = ( 0, facing[1] - 90, 0 );
        piece setmodel( level.gr_barrier_model );
        piece notsolid();
    }
}


// This session's saved moves, from level.pc_moves (the same format setup mode saves).
gr_write_moves_dvar()
{
    out = "";

    for ( i = 0; i < level.pc_moves.size; i++ )
    {
        a = level.pc_moves[i][0];
        b = level.pc_moves[i][1];

        if ( i > 0 )
            out = out + ";";

        out = out + a[0] + " " + a[1] + " " + a[2] + " " + b[0] + " " + b[1] + " " + b[2] + " " + level.pc_moves[i][2];

        if ( level.pc_moves[i].size >= 5 )
            out = out + " " + level.pc_moves[i][3] + " " + level.pc_moves[i][4];
    }

    setdvar( pc_dvar( "pc_moves" ), out );
}

// ------------------------------------------------------------------
//  Where zombies come from: the garage's window barriers, and outside only the ground spawns by the
//  Olympia (not one inside the garage's own area). Right after the game rebuilds its list of spawn
//  spots, the list is replaced with those.
//  While you're down (solo, Quick Revive), zombies run off to spots they can always reach: the player
//  spawns and in front of the wall-buys. (The game's own run-off spots can be behind the front wall,
//  and then they just stand there.)
// ------------------------------------------------------------------

// On the floor a little out from a wall-buy.
gr_buy_point( origin, yaw )
{
    p = origin + anglestoforward( ( 0, yaw + 90, 0 ) ) * 40;
    down = bullettrace( p + ( 0, 0, 20 ), p - ( 0, 0, 200 ), 0, undefined );

    if ( down["fraction"] < 1 )
        p = down["position"];

    return p;
}

// ------------------------------------------------------------------
//  Zone A (front door open): zombies from outside would all walk in through the front door. The half
//  of the ground spawns nearest the garage door (rather than the front door) send their zombies in
//  under the metal garage door instead, with the game's own crawl: once up, a zombie walks to the
//  start of the crawl outside the door, crawls under it, then hunts as normal.
// ------------------------------------------------------------------

// A zombie about to crawl under the metal garage door while it's shut (Default and Both Sides): it
// doesn't. One running off from a downed player (fr_find_exit_point) picks another spot at once; any
// other hunts as usual. (Cutting the crawl's links left them linked, so running off, zombies in the
// garage crawled out under the shut door to spots outside.)
gr_crawl_blocked()
{
    if ( !is_true( level.gr_garage_door_shut ) )
        return 0;

    start = self fr_neg_start();

    if ( !isdefined( start ) || !isdefined( start.animscript ) || start.animscript != "zm_traverse_garage_door" )
        return 0;

    self setgoalpos( self.origin );

    if ( isdefined( self.fr_runoff_goal ) )
        self.fr_runoff_redo = 1;

    return 1;
}

// ------------------------------------------------------------------
//  The crawl under the car: zombies from the ground spawns outside on the Olympia's side
//  (level.gr_car_side_line) walk up to the car's far side, then crawl under it and in through its
//  doorway with the garage door's own crawl (scripted, through the car and the doorway's walls, as the
//  game's crawls go through the garage door), and hunt from just inside. Every zone.
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  Alley: over the Diner's roof. Zombies from the spawn behind the Diner (level.gr_roof_riser, on
//  the road side) go up onto its roof (the game's own climb is right there), across to its east edge,
//  and jump down into the alley (the game's own jump), then hunt as normal.
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  The climb in through the M14 room's east window (level.gr_shed_window): zombies from the spawns set
//  in level.gr_add_spawns (behind the shed) walk up to the outside of it and climb in with the game's
//  own window climb, through the window's own (solid) collision as the car crawl goes through the car.
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  Barricades: six of the game's boards across the outside of an opening (on the wall's outside face),
//  laid out as the game's are, at the M14 room's east window (level.gr_window_corners) and over the
//  front door's sandbags (level.gr_front_bar_spot). Up to three zombies at once (the middle, right
//  and left spots) tear them off from outside with the game's own tear (grab, hold, pull: the take for
//  that board and spot), sometimes reaching in through it, and come in once they're all gone (the
//  window: its climb; the front door: the sandbags' vault). Players rebuild them from inside: hold
//  Use, one board a second (no points: the mod pays none for any barricade). The boards move with the
//  game's own pull and repair animations.
// ------------------------------------------------------------------

// One of the map's real windows in this opening, instead of gr_make_barricade's boards, placed where
// those boards go. Rebuilding from inside, as the game's own windows have it.
gr_real_window( inside, out_yaw, mid_z, thick, lift )
{
    out = anglestoforward( ( 0, out_yaw, 0 ) );
    yaw = out_yaw + 180;
    off = 1.5;

    if ( isdefined( level.gr_window_boards_off ) )
        off = level.gr_window_boards_off;

    if ( !isdefined( thick ) )
        thick = 4;

    if ( !isdefined( lift ) )
        lift = 0;

    // (Its animations' ground is 31 below it: that on the room's floor, so climbers stay on it.)
    base = ( inside[0], inside[1], inside[2] + 31 + lift ) + out * ( thick + off + 33.8 );
    goal = fr_zb_moved( base, ( 0, yaw, 0 ), inside );

    if ( !isdefined( goal ) )
        return undefined;

    loc = spawnstruct();
    // (40 above the floor given: the game drops the rebuild prompt from here to the ground under it, and
    // the front door's "floor" is 3 under the lobby's real one, so from there it fell through the map
    // to 2400 below and the prompt never showed. Found with a log of the user's game, 2026-11-10.)
    // Its reach as the game's own windows have it (measured from TranZit's 38: the prompt's middle 44 in
    // from the window, which is just inside the wall, 36 round it, 64 high). Here 6 inside the wall's
    // inside face, so it's never in the wall itself. (72 round a spot 31 in let the user rebuild from
    // "way too far away", 2026-11-10.)
    loc.origin = inside - out * 6 + ( 0, 0, 40 );
    loc.angles = ( 0, yaw, 0 );
    loc.radius = 36;
    loc.height = 64;
    goal.trigger_location = loc;
    goal.gr_real = 1;

    // The game's own zombies keep to the map's windows (this one's only for the shed's, gr_climb_window).
    arrayremovevalue( level.exterior_goals, goal );
    level.tear_into_position = ::gr_real_tear_position;
    level.tear_into_wait = ::gr_real_tear_wait;
    return goal;
}

// Up to its spot at the real window. No walking: the window's spots have the room's path nodes nearer
// than any outside (the map never had a way in here), so sent there a zombie goes the long way round
// through the map, then snaps back for its tear (as gr_walk_to_tear found). So it stays where it's
// walked up to (gr_climb_window's approach) and slides the last of the way.
// (The front door's has outside nodes, so there they walk to their spot, for 2 s at most, and only
// slide what's left.)
gr_real_tear_position()
{
    if ( !is_true( self.first_node.gr_real ) )
    {
        self setgoalpos( self.attacking_spot, self.first_node.zbarrier.angles );
        return;
    }

    if ( is_true( self.first_node.gr_real_walk ) )
    {
        self setgoalpos( self.attacking_spot, self.first_node.zbarrier.angles );
        self thread gr_real_goal_soon( 2 );
        return;
    }

    self thread gr_real_goal_soon( 0.05 );
}

gr_real_goal_soon( after )
{
    self endon( "death" );
    self endon( "goal" );
    wait after;
    self notify( "goal" );
}

gr_real_tear_wait()
{
    if ( !is_true( self.first_node.gr_real ) )
    {
        self waittill_notify_or_timeout( "orientdone", 1 );
        return;
    }

    mover = spawn( "script_origin", self.origin );
    mover.angles = self.angles;
    self linkto( mover );
    mover moveto( self.attacking_spot, 0.25 );
    mover rotateto( self.first_node.zbarrier.angles, 0.25 );
    mover waittill( "movedone" );
    self unlink();
    mover delete();
}

// A barricade in an opening: inside (the middle of the opening on the wall's inside face, at the inside
// floor), out_yaw (which way is out), half_width (half the opening's width), mid_z (where the boards'
// middle goes), floor_z (the inside floor). Returns it (its boards, spots, tear spot and rebuilding).
// opts (optional): its own look. opts.layout: where each board rests (as layout below) in place of the
// game's; opts.models: each board's model ("01" to "06"); opts.off: the boards this far out from the
// wall's outside face (negative: into the opening). The game's pulls and repairs still play, bent
// onto the board's own resting place as they near the opening.
gr_make_barricade( inside, out_yaw, half_width, mid_z, floor_z, given_thick, opts )
{
    bar = spawnstruct();
    out = anglestoforward( ( 0, out_yaw, 0 ) );
    side = anglestoright( ( 0, out_yaw, 0 ) );
    c = ( inside[0], inside[1], mid_z );

    // The wall's outside face (the boards go on it, as the game's do): traced in from outside, just past
    // each side of the opening. How far out it is from the inside face.
    // (given_thick: measured before and baked in, so it needs nothing out of the way.)
    thick = given_thick;
    ends = array( c + side * ( half_width + 12 ), c - side * ( half_width + 12 ) );

    for ( k = 0; k < 2 && !isdefined( given_thick ); k++ )
    {
        tr = bullettrace( ends[k] + out * 64, ends[k] - out * 4, 0, undefined );

        if ( tr["fraction"] <= 0.01 || tr["fraction"] >= 1 )
            continue;

        d = vectordot( tr["position"] - inside, out );

        if ( d < 1 || d > 40 )
            continue;

        if ( !isdefined( thick ) || d < thick )
            thick = d;
    }

    if ( !isdefined( thick ) )
        thick = 8;

    bar.thick = thick;

    // The game's own board layout: each board where its repair animation (o_zombie_board_N_repair, read
    // from the TranZit dump) leaves it, from the barricade's own spot and facing: along the facing (in),
    // to its left, up; then pitch, yaw, roll.
    layout = [];
    layout[0] = array( 27.9, 0.0, 50.4, 18.2, 90, 0 );
    layout[1] = array( 29.8, 9.1, 30.4, -82.5, -90, -180 );
    layout[2] = array( 29.9, -17.3, 18.1, -86.7, 90, 0 );
    layout[3] = array( 33.8, 1.4, 49.5, -2.0, 90, 0 );
    layout[4] = array( 31.7, 0.0, 37.8, 2.6, 90, 0 );
    layout[5] = array( 33.8, 0.0, 10.2, -10.7, 90, 0 );

    // The barricade's spot: facing in, far enough out that its boards end up just out from the wall's
    // outside face (the furthest in, 33.8 along, level.gr_window_boards_off out from it), and low
    // enough that the boards' middle (30 up) is at mid_z.
    off = 1.5;

    if ( isdefined( level.gr_window_boards_off ) )
        off = level.gr_window_boards_off;

    if ( isdefined( opts ) && isdefined( opts.off ) )
        off = opts.off;

    yaw = out_yaw + 180;
    fw = anglestoforward( ( 0, yaw, 0 ) );
    left = anglestoright( ( 0, yaw, 0 ) ) * -1;
    base = c + out * ( thick + off + 33.8 ) - ( 0, 0, 30 );
    bar.base = base;
    bar.yaw = yaw;
    bar.out = out;
    bar.inside = inside;
    bar.boards = [];

    for ( i = 0; i < layout.size; i++ )
    {
        l = layout[i];
        model = "0" + ( i + 1 );

        if ( isdefined( opts ) && isdefined( opts.models ) )
            model = opts.models[i];

        b = spawn( "script_model", ( 0, 0, 0 ) );

        // (Nuketown has no barricade boards: its thin charred plank with embers (the user's pick, beta
        // 1.1), which lies back along its y from one end, rides on the board the animations move, turned
        // and centred to lie as the game's board does: two of them end to end, about 100 long as the
        // game's are (one looked stubby).)
        if ( level.fr_mapkey == "nuked" )
        {
            for ( n = -1; n <= 1; n += 2 )
            {
                look = spawn( "script_model", ( 0, 0, 0 ) );
                look setmodel( "p6_zm_wood_plank_thick_ember_64" );
                look linkto( b, "", ( 32.2 + n * 15, 1.3 + n * 0.4, 4.15 + n * 0.5 ), ( 0, -90, 0 ) );
            }
        }
        else
            b setmodel( "p6_anim_zm_barricade_board_" + model );
        b notsolid();  // just looks (wider than the opening, they caught you outside the front door's corner)
        b.gr_home = base + fw * l[0] + left * l[1] + ( 0, 0, l[2] );
        b.gr_home_angles = ( l[3], yaw + l[4], l[5] );

        // Its own resting place: the game's animations (which end where the game's board rests) are
        // moved onto it by the difference, all of it at the opening, none of it on the ground.
        if ( isdefined( opts ) && isdefined( opts.layout ) )
        {
            o = opts.layout[i];
            home = base + fw * o[0] + left * o[1] + ( 0, 0, o[2] );
            home_angles = ( o[3], yaw + o[4], o[5] );
            b.gr_anim_dpos = home - b.gr_home;
            b.gr_anim_dang = ( angleclamp180( home_angles[0] - b.gr_home_angles[0] ), angleclamp180( home_angles[1] - b.gr_home_angles[1] ), angleclamp180( home_angles[2] - b.gr_home_angles[2] ) );
            b.gr_home = home;
            b.gr_home_angles = home_angles;
        }

        b.origin = b.gr_home;
        b.angles = b.gr_home_angles;
        b.gr_slot = i;
        b.gr_up = 1;
        b.gr_bar = bar;
        b.pc_no_move = 1;
        bar.boards[i] = b;
    }

    // Where the game's tears are played from (they're lined up on a barricade's own spot): the
    // barricade's spot, on the ground there, facing in. (The first tear checks the zombie stands on the
    // ground and lifts this if not: gr_play_tear.)
    ground = floor_z;
    down = bullettrace( ( base[0], base[1], floor_z + 48 ), ( base[0], base[1], floor_z - 64 ), 0, undefined );

    // (Green House: never more than 12 under the floor given. Outside the garage's hole it found something
    // 30 lower, and the tearing zombies stood sunk in the floor, beta 1.1.)
    if ( down["fraction"] < 1 && ( level.fr_mapkey != "nuked" || down["position"][2] > floor_z - 12 ) )
        ground = down["position"][2];

    bar.tear_origin = ( base[0], base[1], ground );

    // (The tears play 31 under their spot, as a real barricade stands: on Nuketown, where the first tear's
    // lift is off, the spot is put 31 up so they stand on the floor.)
    if ( level.fr_mapkey == "nuked" )
        bar.tear_origin = bar.tear_origin + ( 0, 0, 31 );
    bar.tear_angles = ( 0, yaw, 0 );
    bar.spots = [];  // the three spots zombies tear from (middle, right, left), who's at each

    // The board animations' ground (31 below the barricade's spot) is higher than the real ground here:
    // by this much (gr_window_board_anim brings their ground end down to it).
    bar.drop = base[2] - 31 - ground;

    // Rebuilding, from inside: where the game's own windows have it (44 in from the barricade's spot,
    // on the floor) and as big (36 round, 64 high, as the garage's own window's).
    stub = spawnstruct();
    p = base + fw * 44;
    stub.origin = ( p[0], p[1], floor_z + 4 );
    stub.radius = 36;
    stub.height = 64;
    stub.script_unitrigger_type = "unitrigger_radius";  // (as the game's windows: it fires while you stand in it; gr_window_repair_think waits for a press)
    stub.cursor_hint = "HINT_NOICON";
    stub.hint_string = get_hint_string( stub, "default_reward_barrier_piece" );
    stub.prompt_and_visibility_func = ::gr_window_repair_prompt;
    stub.gr_bar = bar;
    maps\mp\zombies\_zm_unitrigger::unitrigger_force_per_player_triggers( stub, 1 );
    maps\mp\zombies\_zm_unitrigger::register_static_unitrigger( stub, ::gr_window_repair_think );
    bar.stub = stub;

    return bar;
}

// How many of a barricade's boards are up.
gr_bar_boards_up( bar )
{
    if ( !isdefined( bar ) )
        return 0;

    n = 0;

    // One of the map's real windows (gr_real_window): its own pieces.
    if ( isdefined( bar.zbarrier ) )
    {
        count = bar.zbarrier getnumzbarrierpieces();

        for ( i = 0; i < count; i++ )
        {
            state = bar.zbarrier getzbarrierpiecestate( i );

            if ( state != "open" && state != "opening" )
                n++;
        }

        return n;
    }

    for ( i = 0; i < bar.boards.size; i++ )
    {
        if ( bar.boards[i].gr_up )
            n++;
    }

    return n;
}

gr_window_repair_prompt( player )
{
    bar = self.stub.gr_bar;

    if ( gr_bar_boards_up( bar ) >= bar.boards.size )
    {
        self sethintstring( "" );
        return false;
    }

    self sethintstring( self.stub.hint_string );
    return true;
}

gr_window_repair_think()
{
    self endon( "kill_trigger" );
    bar = self.stub.gr_bar;

    for ( ;; )
    {
        self waittill( "trigger", player );

        // (Standing in it isn't enough: it starts on a press of Use.)
        if ( !player usebuttonpressed() )
            continue;

        // Started with a press, then it keeps going for as long as you stay at it, use let go (as the
        // game's windows do in this mod: fr_blocker_repair_preamble), while any are down.
        while ( gr_bar_boards_up( bar ) < bar.boards.size )
        {
            if ( !is_player_valid( player ) || player in_revive_trigger() || distance2d( player.origin, self.stub.origin ) > self.stub.radius + 24 )
                break;

            board = undefined;

            for ( i = 0; i < bar.boards.size; i++ )
            {
                b = bar.boards[i];

                if ( !b.gr_up && !isdefined( b.gr_torn_by ) )
                {
                    board = b;
                    break;
                }
            }

            if ( !isdefined( board ) )
                break;

            // As the game's: the board's repair animation at its own length (Speed Cola: 0.31 of it),
            // and the next board a second after this one started, while it's still going up (the game
            // waits a second per board, not the animation as well).
            scalar = 1;

            if ( player hasperk( "specialty_fastreload" ) )
                scalar = 0.31;

            board.gr_anim_scalar = scalar;
            board gr_window_board_back();
            player maps\mp\zombies\_zm_blockers::handle_post_board_repair_rewards( 10, undefined );
            wait 1;
        }
    }
}

// A board back up: the game's repair for it, from where it lies on the ground outside up into its
// place, with the game's sounds.
gr_window_board_back()
{
    self.gr_up = 1;
    self show();
    play_sound_at_pos( "rebuild_barrier_hover", self.origin );
    self thread gr_window_board_rebuild();
}

gr_window_board_rebuild()
{
    self gr_window_board_anim( ( self.gr_slot + 1 ) + "_repair", 0 );
    earthquake( randomfloatrange( 0.3, 0.4 ), randomfloatrange( 0.2, 0.4 ), self.origin, 150 );  // the game's own shake as a board lands (_zm_blockers)
    self play_sound_on_ent( "rebuild_barrier_piece" );
    self play_sound_on_ent( "barrier_rebuild_slam" );  // (the board hitting the window)
}

// A board torn off: the game's pull for it, out through the opening and down onto the ground outside,
// where it lies until it's rebuilt.
gr_window_board_off()
{
    self.gr_up = 0;
    self thread gr_window_board_break_sound();
    self gr_window_board_anim( ( self.gr_slot + 1 ) + "_pull", 1 );
}

// Plays one of the game's board animations on this board (key like "3_pull"), a frame each server
// frame, from its barricade's spot. Their ground (where a pull ends and a repair starts) is brought
// down to the real ground here, more the nearer the animation is to its ground end. Ends exactly at
// the board's place when it ends in the opening.
gr_window_board_anim( key, ends_on_ground )
{
    self notify( "gr_board_anim" );
    self endon( "gr_board_anim" );
    self endon( "death" );

    bar = self.gr_bar;
    frames = gr_board_anim_frames( key );
    base = bar.base;
    yaw = bar.yaw;
    fw = anglestoforward( ( 0, yaw, 0 ) );
    left = anglestoright( ( 0, yaw, 0 ) ) * -1;
    last = frames.size - 1;

    // A repair at the game's own speed: its length from one of the map's own windows (Speed Cola's
    // share of it when the player has it), stepped through a server frame at a time.
    steps = last;

    if ( !ends_on_ground )
    {
        scalar = 1;

        if ( isdefined( self.gr_anim_scalar ) )
            scalar = self.gr_anim_scalar;

        steps = int( gr_board_anim_length( self.gr_slot, "closing" ) * scalar / 0.05 + 0.5 );

        if ( steps < 1 )
            steps = 1;
    }

    for ( s = 0; s <= steps; s++ )
    {
        i = int( s * last / ( steps * 1.0 ) + 0.5 );

        if ( i > last )
            i = last;

        f = frames[i];
        share = s / ( steps * 1.0 );

        if ( !ends_on_ground )
            share = 1 - share;

        pos = base + fw * f[0][0] + left * f[0][1] + ( 0, 0, f[0][2] - bar.drop * share );
        ang = ( f[1][0], yaw + f[1][1], f[1][2] );

        // (A board with its own resting place: the animation moved onto it near the opening.)
        if ( isdefined( self.gr_anim_dpos ) )
        {
            pos = pos + self.gr_anim_dpos * ( 1 - share );
            ang = ang + self.gr_anim_dang * ( 1 - share );
        }

        if ( s == 0 )
        {
            self.origin = pos;
            self.angles = ang;
        }
        else
        {
            self moveto( pos, 0.05 );
            self rotateto( ang, 0.05 );
        }

        wait 0.05;
    }

    if ( !ends_on_ground )
    {
        self.origin = self.gr_home;
        self.angles = self.gr_home_angles;
    }
}

// How long the game's own board animation takes for a board (its slot, 0-5) in a state ("closing": the
// repair), read once off one of the map's own windows with six boards. (None found: a second.)
gr_board_anim_length( slot, state )
{
    if ( !isdefined( level.gr_board_lengths ) )
        level.gr_board_lengths = [];

    key = state + slot;

    if ( isdefined( level.gr_board_lengths[key] ) )
        return level.gr_board_lengths[key];

    len = 1;

    if ( isdefined( level.exterior_goals ) )
    {
        for ( i = 0; i < level.exterior_goals.size; i++ )
        {
            zb = level.exterior_goals[i].zbarrier;

            if ( isdefined( zb ) && zb getnumzbarrierpieces() == 6 )
            {
                l = zb getzbarrierpieceanimlengthforstate( slot, state, 1.0 );

                if ( isdefined( l ) && l > 0 )
                    len = l;

                break;
            }
        }
    }

    level.gr_board_lengths[key] = len;
    return len;
}

// The frames of one board animation (gr_board_anim_data, built once): each a position and angles.
gr_board_anim_frames( key )
{
    if ( !isdefined( level.gr_board_anims ) )
        level.gr_board_anims = gr_board_anim_data();

    return level.gr_board_anims[key];
}

// The game's sound for a board torn off: twice, a moment apart.
gr_window_board_break_sound()
{
    self play_sound_on_ent( "break_barrier_piece" );
    wait randomfloatrange( 0.3, 0.6 );
    self play_sound_on_ent( "break_barrier_piece" );
}

// A zombie at a barricade's spot between boards, as the game's windows do it (tear_into_building): a
// swing in through the boards if a player's near, otherwise a taunt (freq in 100, a roll each time).
// Crawlers just wait.
gr_bar_wait_turn( bar, spot, freq )
{
    if ( isdefined( self.has_legs ) && !self.has_legs )
    {
        wait 0.1;
        return;
    }

    if ( self gr_window_reach_attack( bar, spot ) )
        return;

    // (One of its first three takes, as the game picks one.)
    idx = randomint( 3 );
    take = self getanimfromasd( "zm_taunt", idx );

    if ( !isdefined( take ) )
    {
        idx = 0;
        take = self getanimfromasd( "zm_taunt", 0 );
    }

    if ( !isdefined( take ) || randomint( 100 ) >= freq )
    {
        if ( freq >= 100 )
            wait 0.1;

        return;
    }

    old_origin = self.origin;
    self thread maps\mp\zombies\_zm_audio::do_zombies_playvocals( "taunt", self.animname );
    self animscripted( self.origin, self.angles, "zm_taunt", idx );
    wait getanimlength( take );
    self stopanimscripted();
    self teleport( old_origin );
}

// After each board it pulls, as the game's zombies do: half the time, with a player close to the
// barricade inside, it reaches in through it (the game's window attack from its spot) and hits
// whoever's still near it when the swing lands. Not zombies with no legs.
gr_window_reach_attack( bar, spot )
{
    if ( isdefined( self.has_legs ) && !self.has_legs )
        return 0;

    if ( !isdefined( bar.stub ) )
        return 0;

    freq = 50;

    if ( getdvar( "zombie_reachin_freq" ) != "" )
        freq = getdvarint( "zombie_reachin_freq" );

    // (The game's reach, 109.8 unless the map sets its own.)
    range = 109.8;

    if ( isdefined( level.attack_player_thru_boards_range ) )
        range = level.attack_player_thru_boards_range;

    targets = [];
    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        if ( isalive( players[i] ) && !isdefined( players[i].revivetrigger ) && distance2d( self.origin, players[i].origin ) <= range )
            targets[targets.size] = players[i];
    }

    if ( targets.size == 0 || freq < randomint( 100 ) )
        return 0;

    // Its take for the spot: right or left (from the middle, either).
    take = spot - 1;

    if ( take < 0 )
        take = randomint( 2 );

    old_origin = self.origin;
    self.gr_reaching = 1;  // (for the front door's log)
    self thread maps\mp\zombies\_zm_audio::do_zombies_playvocals( "attack", self.animname );
    self animscripted( self.origin, self.angles, "zm_window_melee", take );
    self thread gr_window_reach_timeout();

    for ( ;; )
    {
        self waittill( "window_melee_anim", note );

        if ( note == "end" )
            break;

        if ( note != "fire" )
            continue;

        // The hit: a player still near the zombie and near the barricade's inside (as the game checks:
        // 51 from where you rebuild, which is everywhere you can rebuild from). One player per swing,
        // the first in reach, as the game's windows do (it hit everyone at the window in co-op before;
        // the user, 2026-11-27).
        spot_in = bar.stub.origin;
        reach = 51;

        for ( i = 0; i < targets.size; i++ )
        {
            p = targets[i];

            if ( !isalive( p ) || isdefined( p.revivetrigger ) )
                continue;

            if ( distance2d( p.origin, self.origin ) < range && abs( p.origin[2] - self.origin[2] ) < 90 && distance2d( p.origin, spot_in ) < reach && abs( p.origin[2] - spot_in[2] ) < 51 )
            {
                p dodamage( self.meleedamage, self.origin, self, self, "none", "MOD_MELEE" );
                break;
            }
        }
    }

    self notify( "gr_reach_done" );

    self teleport( old_origin );
    self.gr_reaching = undefined;
    return 1;
}

// (A swing whose "end" never comes still ends.)
gr_window_reach_timeout()
{
    self endon( "death" );
    self endon( "gr_reach_done" );
    wait 3;
    self notify( "window_melee_anim", "end" );
}

// This zombie, outside a barricade: takes one of its three spots (middle, right, left, as the game's
// windows have; with none free it waits), then tears boards off one at a time - a board nobody else
// is on, the last put up first - until none are up.
gr_tear_window_boards( bar )
{
    self endon( "death" );
    spot = undefined;

    while ( gr_bar_boards_up( bar ) > 0 )
    {
        // (As the game's own tear does: a zombie at its barricade, tearing or waiting its turn, isn't one
        // the game's 30 s failsafe kills as stuck. It did, and it came back from another spawn (the
        // garage's) while you were elsewhere, the user, beta 1.1.)
        self.lastchunk_destroy_time = gettime();

        if ( !isdefined( spot ) )
        {
            spot = gr_window_free_spot( bar );

            // All three spots taken: it waits its turn by the window, its hunt kept off (left to the
            // game, it ran off for the map's own way in, then got snapped back for its tear).
            if ( !isdefined( spot ) )
            {
                // (Green House: knocked off its floor while it waited (off the balcony's edge): no wait down
                // there for a spot up there, beta 1.1.)
                if ( level.fr_mapkey == "nuked" && abs( self.origin[2] - bar.inside[2] ) > 40 )
                    return 1;

                self gr_wait_by_bar( bar );
                wait 0.5;
                continue;
            }

            bar.spots[spot] = self;
            self.gr_tear_spot = spot;  // (where it climbs in from after: gr_bar_enter)
            self thread gr_window_tearer_release( bar, spot );
        }

        board = undefined;

        for ( i = bar.boards.size - 1; i >= 0; i-- )
        {
            b = bar.boards[i];

            if ( b.gr_up && !isdefined( b.gr_torn_by ) )
            {
                board = b;
                break;
            }
        }

        // The boards left are all being torn by the others: as at the game's windows, a swing in through
        // them at a player near, or a taunt, before it looks again (the user: barriers as the game's).
        if ( !isdefined( board ) )
        {
            self gr_bar_wait_turn( bar, spot, 100 );
            continue;
        }

        board.gr_torn_by = self;
        suffix = "";

        if ( isdefined( self.has_legs ) && !self.has_legs )
            suffix = "_crawl";

        // The game's tear for that board from this spot (its takes: middle 1-6, right 1-6, left 1-6):
        // grab, hold, pull. The board comes off on the animation's own "board" note, as the game's do
        // (gr_tear_board_note), or at the end of the pull if none comes.
        idx = spot * 6 + board.gr_slot;
        pre = "zm_board_tear_";

        if ( level.fr_mapkey == "nuked" )
            pre = "zm_zbarrier_board_tear_";

        self gr_walk_to_tear( bar, pre + "in" + suffix, idx );
        self thread gr_tear_board_note( board );
        self gr_play_tear( bar, pre + "in" + suffix, idx, 1 );
        self gr_play_tear( bar, pre + "loop" + suffix, idx, 1 );
        self gr_play_tear( bar, pre + "out" + suffix, idx, 1 );
        self notify( "gr_tear_board_done" );

        if ( board.gr_up )
            board thread gr_window_board_off();

        board.gr_torn_by = undefined;

        // Then maybe a swing in through it at whoever's there, or now and then a taunt (the game's: 1 in 20).
        self gr_bar_wait_turn( bar, spot, 5 );
    }

    self notify( "gr_window_tear_done" );

    if ( isdefined( spot ) && isdefined( bar.spots[spot] ) && bar.spots[spot] == self )
        bar.spots[spot] = undefined;

    self stopanimscripted();
}

// Up to where a tear take starts (its spot at the barricade, facing in), walking, as the game's zombies
// walk up to their attack spot, instead of snapping there when it plays. (Stuck or slow: it plays
// from there after 2 seconds anyway.)
gr_walk_to_tear( bar, state, idx )
{
    take = self getanimfromasd( state, idx );

    if ( !isdefined( take ) )
        return;

    spot = getstartorigin( bar.tear_origin, bar.tear_angles, take );

    // A spot with no way to walk right up to it (the M14 window's): no walk, the tear played from where
    // it stands, as in 0.92. (Walked up to, it went the long way round for the room inside, then
    // stopped short and jumped into its tear.)
    if ( distance2d( gr_bar_walk_spot( bar, spot ), spot ) > 1 )
        return;

    // (Green House: no walk, the tear played from where it stands at the doorway. Its tear spots aren't
    // where zombies can walk (by the balcony's door, the ground under it was the nearest): sent there,
    // they jumped off the balcony and popped back up for their tear, beta 1.1.)
    if ( level.fr_mapkey == "nuked" )
        return;

    self gr_walk_to( spot, bar.tear_angles );
}

// Where to walk to for a spot at a barricade. The game walks a zombie to the path node nearest where
// it's sent, and a spot up against a window the map never had a way in at has the room's nodes,
// inside, nearer than any outside: sent there, the shed's zombies went the long way round (back east
// over the barrels) for the inside. So: the spot, or the nearest point straight out from it whose
// nearest node is outside the wall (gr_walk_to_tear doesn't walk to a spot that needed one). Worked
// out once per spot.
gr_bar_walk_spot( bar, spot )
{
    if ( !isdefined( bar.walk_spots ) )
        bar.walk_spots = [];

    key = int( spot[0] ) + " " + int( spot[1] );

    if ( isdefined( bar.walk_spots[key] ) )
        return bar.walk_spots[key];

    walk = spot + bar.out * 64;

    for ( push = 0; push <= 64; push = push + 4 )
    {
        q = spot + bar.out * push;
        node = gr_nearest_node( q );

        if ( isdefined( node ) && vectordot( node.origin - bar.inside, bar.out ) > bar.thick + 4 )
        {
            walk = q;
            break;
        }
    }

    bar.walk_spots[key] = walk;

    if ( getdvar( "fr_debug_shed" ) == "1" )
        iprintln( "^3bar walk spot^7 " + fr_vec_text( spot ) + " pushed out " + int( distance2d( spot, walk ) ) );

    return walk;
}

// The path node nearest a point (within 256), or undefined.
gr_nearest_node( p )
{
    nodes = getanynodearray( p, 256 );
    best = undefined;
    best_d = 0;

    for ( i = 0; i < nodes.size; i++ )
    {
        d = distancesquared( nodes[i].origin, p );

        if ( !isdefined( best ) || d < best_d )
        {
            best = nodes[i];
            best_d = d;
        }
    }

    return best;
}

// Walks to a spot (within a couple of units) and turns to the angles given, for up to 2 seconds.
// (Its hunt kept off meanwhile, sent again every second, for up to 10 seconds if it's far off.)
gr_walk_to( spot, angles )
{
    if ( distance2d( self.origin, spot ) < 6 )
        return;

    old_radius = self.goalradius;
    self.goalradius = 2;

    for ( t = 0; t < 10 && distance2d( self.origin, spot ) >= 6; t++ )
    {
        self notify( "stop_find_flesh" );
        self notify( "stop_zombie_goto_entrance" );
        self notify( "zombie_acquire_enemy" );
        self setgoalpos( spot, angles );
        msg = self waittill_any_timeout( 1, "goal", "bad_path" );

        // Close and stopped, or no way there: it plays from where it is. (A "goal" from far off is a
        // left-over one: it keeps going.)
        if ( distance2d( self.origin, spot ) < 48 && ( msg == "goal" || msg == "bad_path" ) )
            break;
    }

    self waittill_any_timeout( 0.5, "orientdone" );
    self.goalradius = old_radius;
}

// Waiting for a spot at a barricade: its hunt kept off, and standing just out from it (where it is if
// that's near, otherwise back to it).
gr_wait_by_bar( bar )
{
    self notify( "stop_find_flesh" );
    self notify( "stop_zombie_goto_entrance" );
    self notify( "zombie_acquire_enemy" );

    // (Green House: where it is, its turn waited for at the doorway: sent to a spot by the balcony's door,
    // they went off the edge of the balcony and under it, beta 1.1.)
    if ( distance2d( self.origin, bar.tear_origin ) > 90 && level.fr_mapkey != "nuked" )
        self setgoalpos( gr_bar_walk_spot( bar, bar.tear_origin + bar.out * 40 ) );
    else
        self setgoalpos( self.origin );
}

// The board comes off the moment the zombie's tear animation says so: its "board" (or
// "destroy_piece") note, the frame the game takes its own boards off on.
gr_tear_board_note( board )
{
    self endon( "death" );
    self endon( "gr_tear_board_done" );

    for ( ;; )
    {
        self waittill( "tear_anim", note );

        if ( note == "board" || note == "destroy_piece" )
        {
            if ( board.gr_up )
                board thread gr_window_board_off();

            return;
        }
    }
}

// A free spot at a barricade: 0 middle, 1 right, 2 left (undefined: all three taken).
gr_window_free_spot( bar )
{
    for ( i = 0; i < 3; i++ )
    {
        if ( !isdefined( bar.spots[i] ) || !isalive( bar.spots[i] ) )
            return i;
    }

    return undefined;
}

// If a tearing zombie dies: its spot's free for the next, and the board it was on can be torn or
// rebuilt.
gr_window_tearer_release( bar, spot )
{
    self endon( "gr_window_tear_done" );
    self waittill( "death" );

    for ( i = 0; i < bar.boards.size; i++ )
    {
        b = bar.boards[i];

        if ( isdefined( b.gr_torn_by ) && b.gr_torn_by == self )
            b.gr_torn_by = undefined;
    }

    if ( isdefined( bar.spots[spot] ) && bar.spots[spot] == self )
        bar.spots[spot] = undefined;
}

// One of the game's tear takes, from a barricade's tear spot: plays it and waits that part of it (the
// share given); returns how long is left of it. The first one played there checks the zombie's feet
// are on the ground (the tears are lined up for the game's windows, whose ground can sit differently):
// if not, the tear spot is raised or lowered to match, for every tear after.
gr_play_tear( bar, state, index, share )
{
    idx = index;

    if ( !isdefined( level.gr_tear_lengths ) )
        level.gr_tear_lengths = [];

    key = state + idx;

    if ( !isdefined( level.gr_tear_lengths[key] ) )
    {
        len = 1;
        take = self getanimfromasd( state, idx );

        if ( isdefined( take ) )
            len = getanimlength( take );

        level.gr_tear_lengths[key] = len;
    }

    len = level.gr_tear_lengths[key];
    self animscripted( bar.tear_origin, bar.tear_angles, state, idx );

    // (Not on Nuketown: at the garage's hole it moved the spot 30 down into the floor, beta 1.1.)
    if ( !isdefined( bar.tear_lifted ) && level.fr_mapkey != "nuked" )
    {
        bar.tear_lifted = 1;
        wait 0.05;
        down = bullettrace( self.origin + ( 0, 0, 72 ), self.origin - ( 0, 0, 72 ), 0, self );

        if ( down["fraction"] < 1 )
        {
            dz = down["position"][2] - self.origin[2];

            if ( abs( dz ) > 2 && abs( dz ) < 72 )
            {
                bar.tear_origin = bar.tear_origin + ( 0, 0, dz );
                self animscripted( bar.tear_origin, bar.tear_angles, state, idx );
            }
        }
    }

    wait len * share;
    return len * ( 1 - share );
}

// The barricade for a zombie at a vault: the Garage's front door, or (Four barriers) the nearest of them.
gr_bar_for( z )
{
    // (Alley has two, the front door's and the lobby doorway's: level.gr_bars, the nearest.)
    if ( isdefined( level.gr_front_real ) && !isdefined( level.gr_bars ) )
        return level.gr_front_real;

    if ( !isdefined( level.gr_bars ) )
        return level.gr_front_bar;

    best = undefined;

    for ( i = 0; i < level.gr_bars.size; i++ )
    {
        if ( !isdefined( level.gr_bars[i] ) )
            continue;

        if ( !isdefined( best ) || distance( z.origin, level.gr_bars[i].inside ) < distance( z.origin, best.inside ) )
            best = level.gr_bars[i];
    }

    return best;
}

// A zombie coming in over the front door's sandbags while its barricade has boards up: held where it
// is (its hunt stopped, so it doesn't walk in past the boards) while it waits for a spot and tears the
// boards off with the others, then vaults the sandbags as the rest do and hunts on.
// The game's climb in through a window (zombie_goto_entrance's zm_barricade_enter), at a barricade in a
// doorway: one of the map's real windows moved there, or gr_make_barricade's boards (played from where
// a real one would stand). From the spot given (0 middle, 1 right, 2 left; any, if none), with the take
// for the zombie's speed, or a crawler's. Through the doorway's sandbags and panel, as the game's goes
// through a window's sill. False if this zombie has no such take.
gr_bar_enter( bar, spot )
{
    self endon( "death" );

    if ( !isdefined( spot ) || spot < 0 || spot > 2 )
        spot = randomint( 3 );

    names = array( "m", "r", "l" );
    state = maps\mp\animscripts\zm_utility::append_missing_legs_suffix( "zm_barricade_enter" );
    substate = "barrier_" + self.zombie_move_speed + "_" + names[spot];

    if ( isdefined( self.has_legs ) && !self.has_legs )
        substate = "barrier_crawl_" + names[spot];

    index = self getanimsubstatefromasd( state, substate );

    if ( !isdefined( index ) || index < 0 )
        return 0;

    take = self getanimfromasd( state, index );

    if ( !isdefined( take ) )
        return 0;

    if ( isdefined( bar.zbarrier ) )
    {
        org = bar.zbarrier.origin;
        angles = bar.zbarrier.angles;
    }
    else
    {
        // (A real window stands 31 above the ground its zombies are on: the room's floor here. Not the
        // tears' spot: at the Diner's doors that sits 31 up already, and they climbed in mid-air.)
        org = ( bar.base[0], bar.base[1], bar.inside[2] + 31 );
        angles = ( 0, bar.yaw, 0 );
    }

    // (The sprint take that steps up on the sill, 1.4 s, stands past the middle of a thin wall: 5 out,
    // as at the M14 room's window. gr_real_enter.)
    if ( substate == "barrier_sprint_m" && getanimlength( take ) > 1.3 )
        org = org - anglestoforward( angles ) * 5;

    // (Green House: never in while a board is up. One that's on its way in when a player puts a board
    // back tears it off again first, beta 1.1, the user.)
    while ( level.fr_mapkey == "nuked" && !isdefined( bar.zbarrier ) && gr_bar_boards_up( bar ) > 0 )
    {
        if ( is_true( self gr_tear_window_boards( bar ) ) )
            return 0;
    }

    // (Green House: not from another floor: slid along the ground under the balcony, it popped up into
    // the climb, beta 1.1.)
    if ( level.fr_mapkey == "nuked" && abs( self.origin[2] - bar.inside[2] ) > 40 )
        return 0;

    // A short slide to where the climb starts, if it isn't there (one that had no boards to tear).
    start = getstartorigin( org, angles, take );

    if ( distance2d( self.origin, start ) > 4 )
    {
        mover = spawn( "script_origin", self.origin );
        mover.angles = self.angles;
        self linkto( mover );
        mover moveto( ( start[0], start[1], self.origin[2] ), 0.2 );
        mover rotateto( angles, 0.2 );
        mover waittill( "movedone" );
        self unlink();
        mover delete();
    }

    // (And a board put up while it slid there: torn off too, from where it stands now.)
    while ( level.fr_mapkey == "nuked" && !isdefined( bar.zbarrier ) && gr_bar_boards_up( bar ) > 0 )
    {
        if ( is_true( self gr_tear_window_boards( bar ) ) )
            return 0;
    }

    old_ignoreall = self.ignoreall;
    self.ignoreall = 1;
    self.is_traversing = 1;
    self.barricade_enter = 1;
    self notify( "zombie_start_traverse" );
    self traversemode( "nogravity" );
    self traversemode( "noclip" );
    self animscripted( org, angles, state, index );
    maps\mp\animscripts\zm_shared::donotetracks( "barricade_enter_anim" );
    self stopanimscripted();
    self traversemode( "gravity" );

    // (Down onto the floor it landed over, if the climb left it a little above.)
    down = bullettrace( self.origin + ( 0, 0, 30 ), self.origin - ( 0, 0, 60 ), 0, self );

    if ( down["fraction"] < 1 && self.origin[2] > down["position"][2] + 1 )
        self teleport( ( self.origin[0], self.origin[1], down["position"][2] ) );

    // (Green House: on in, clear of the doorway's collision (dn_four_panel's, about 19 in from the
    // doorway's middle). A take that ended against it left the zombie in it, running on the spot back out
    // the way it came while you were upstairs, till you came down (the user, v1.192; measured: 0.3 in past
    // it). Slid on to 40 in, or to what's in the way short of that.)
    if ( is_true( level.dw_win ) && level.fr_mapkey == "nuked" && isdefined( bar.out ) && isdefined( bar.inside ) )
        self gr_bar_clear_in( bar );

    self.ignoreall = old_ignoreall;
    self.is_traversing = 0;
    self.barricade_enter = 0;
    self notify( "zombie_end_traverse" );
    self maps\mp\animscripts\zm_run::needsupdate();
    self thread maps\mp\zombies\_zm_ai_basic::find_flesh();

    // (Green House: its goal given straight away for 2 s as it lands. Left to the chase's own refresh
    // (1 to 3 s), one in after a player upstairs pushed at the doorway's inside meanwhile, beta 1.1.)
    for ( i = 0; i < 8 && is_true( level.dw_win ) && level.fr_mapkey == "nuked"; i++ )
    {
        if ( isdefined( self.favoriteenemy ) && isdefined( level.enemy_location_override_func ) )
            self setgoalpos( self [[ level.enemy_location_override_func ]]( self, self.favoriteenemy ) );

        wait 0.25;
    }

    return 1;
}

// Slides a zombie that's just come in over a barricade (self) on into the room to 40 in from the doorway's
// middle, if it's short of that: clear of the doorway's collision (gr_bar_enter, Green House, v1.192).
gr_bar_clear_in( bar )
{
    inward = ( 0 - bar.out[0], 0 - bar.out[1], 0 );
    got = vectordot( ( self.origin[0] - bar.inside[0], self.origin[1] - bar.inside[1], 0 ), inward );

    if ( got >= 40 )
        return;

    z = self.origin[2];
    to = self.origin + inward * ( 40 - got );

    // (Something in the room short of 40 in: as far as a player could go, from further in.)
    back = ( bar.inside[0], bar.inside[1], z ) + inward * 70;
    clear = playerphysicstrace( back + ( 0, 0, 10 ), ( to[0], to[1], z + 10 ) );
    to = ( clear[0], clear[1], z );
    mover = spawn( "script_origin", self.origin );
    mover.angles = self.angles;
    self linkto( mover );
    mover moveto( to, 0.15 );
    mover waittill( "movedone" );
    self unlink();
    mover delete();
}

gr_front_bar_tear( across )
{
    self endon( "death" );
    self.dw_vaulting = 1;  // (the vault watch leaves it be meanwhile)
    vault_spot = self.dw_vault_spot;

    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    self setgoalpos( self.origin );

    old_ignoreall = self.ignoreall;
    self.ignoreall = 1;
    bar = gr_bar_for( self );

    // (A real window in the doorway: the game's own tear, at its spots.)
    spot = undefined;

    if ( isdefined( bar.zbarrier ) )
    {
        self.first_node = bar;
        self maps\mp\zombies\_zm_spawner::tear_into_building();
        spot = self.attacking_spot_index;
        self maps\mp\zombies\_zm_spawner::reset_attack_spot();
    }
    else
    {
        self.gr_tear_spot = undefined;
        self gr_tear_window_boards( bar );
        spot = self.gr_tear_spot;
    }

    self.ignoreall = old_ignoreall;

    // In as through any of the game's windows (the user, 2026-11-15: a built window behaves exactly like
    // a vanilla one): its climb from the spot it tore at, left, middle or right, at its own speed. The
    // sandbags' vault below only for a zombie the game has no such climb for.
    self.dn_four_done = 1;

    if ( self gr_bar_enter( bar, spot ) )
    {
        wait 1;  // (clear of the wall before the vault watch looks at it again)
        self.dw_vaulting = 0;
        return;
    }

    // (Green House: not in (knocked off the balcony, say): its hunt back, no vault from where it is.)
    if ( level.fr_mapkey == "nuked" )
    {
        self.dw_vaulting = 0;
        self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
        return;
    }

    // Walked back to the middle, where it vaults from (not snapped there from its tearing spot).
    if ( isdefined( vault_spot ) )
    {
        facing = vectortoangles( across );
        self gr_walk_to( vault_spot, ( 0, facing[1], 0 ) );
    }

    self.dw_vault_spot = vault_spot;
    self.gr_front_tearing = 1;  // (torn: dw_vault doesn't send it back here, and gives it its hunt back as it lands)
    self dw_vault( across );

    // (The vault refused, or cut short: its hunt back all the same.)
    if ( is_true( self.gr_front_tearing ) )
    {
        self.gr_front_tearing = undefined;
        self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
    }
}

// The game's own board animations (o_zombie_board_N_pull and _repair), read from the TranZit dump
// and sampled every 0.05 s: each frame is where the board is from the barricade's spot (along its
// facing, to its left, up) and its angles from the barricade's facing (pitch, yaw, roll).
gr_board_anim_data()
{
    a = [];

    f = [];
    f[f.size] = array( ( 27.9, 0, 50.4 ), ( 18.2, 90, 0 ) );
    f[f.size] = array( ( 27.9, 0, 50.4 ), ( 18.2, 90, 0 ) );
    f[f.size] = array( ( 26.6, 0, 50.4 ), ( 18.2, 90, 0 ) );
    f[f.size] = array( ( 20.5, 0, 50.4 ), ( 15.4, 90, -2.1 ) );
    f[f.size] = array( ( 12.1, 0, 50.4 ), ( 0.3, 90.2, -14.8 ) );
    f[f.size] = array( ( -0.1, 0, 43 ), ( -14.9, 90.2, -37.8 ) );
    f[f.size] = array( ( -12, 0, 31 ), ( -17.7, 90.4, -66.1 ) );
    f[f.size] = array( ( -19, 0, 20.3 ), ( -17.7, 90.4, -101.8 ) );
    f[f.size] = array( ( -24.4, 0, 9 ), ( -17.7, 90.4, -133.3 ) );
    f[f.size] = array( ( -28.3, 0, -2.3 ), ( -17.7, 90.4, -152.1 ) );
    f[f.size] = array( ( -31.4, 0, -12.8 ), ( -17.7, 90.4, -167.3 ) );
    f[f.size] = array( ( -34.2, 0, -21.5 ), ( -9.5, 91.7, -178.8 ) );
    f[f.size] = array( ( -36.5, 0, -27.9 ), ( 0.7, 93.1, -200.8 ) );
    f[f.size] = array( ( -37.5, 0, -30.6 ), ( 0.8, 93.2, -267.3 ) );
    f[f.size] = array( ( -38.5, 0, -31 ), ( -0.3, 93.4, -288.6 ) );
    f[f.size] = array( ( -39.4, 0, -31 ), ( -1.2, 94.1, -265.5 ) );
    f[f.size] = array( ( -40.1, 0, -31 ), ( -1.2, 94.4, -258.7 ) );
    f[f.size] = array( ( -40.9, 0, -31 ), ( -0.5, 93.5, -264.7 ) );
    f[f.size] = array( ( -41.6, 0, -31 ), ( 0, 92.9, -269.2 ) );
    f[f.size] = array( ( -42.3, 0, -31 ), ( 0, 92.9, -269.2 ) );
    f[f.size] = array( ( -42.6, 0, -31 ), ( 0, 92.9, -269.2 ) );
    f[f.size] = array( ( -42.6, 0, -31 ), ( 0, 92.9, -269.2 ) );
    f[f.size] = array( ( -42.6, 0, -31 ), ( 0, 92.9, -269.2 ) );
    f[f.size] = array( ( -42.6, 0, -31 ), ( 0, 92.9, -269.2 ) );
    a["1_pull"] = f;

    f = [];
    f[f.size] = array( ( -42.6, 0, -31 ), ( 0, 92.9, 90.8 ) );
    f[f.size] = array( ( -42.6, 0, -29.9 ), ( 0, 92.9, 126.1 ) );
    f[f.size] = array( ( -42.7, 0, -27.3 ), ( -0.1, 93, 210.6 ) );
    f[f.size] = array( ( -42.7, 0, -23.1 ), ( -0.2, 93.1, 341.1 ) );
    f[f.size] = array( ( -42.8, 0, -17.9 ), ( -0.4, 93.2, 496.2 ) );
    f[f.size] = array( ( -42.9, 0, -11.8 ), ( -0.5, 93.4, 666.7 ) );
    f[f.size] = array( ( -43.1, 0, -5.2 ), ( -0.7, 93.6, 837.2 ) );
    f[f.size] = array( ( -43.2, 0, 1.6 ), ( -0.9, 93.7, 992.3 ) );
    f[f.size] = array( ( -43.3, 0, 8.3 ), ( -1, 93.8, 1122.8 ) );
    f[f.size] = array( ( -43.4, 0, 14.6 ), ( -1.1, 93.9, 1207.3 ) );
    f[f.size] = array( ( -43.6, 0, 20.2 ), ( -1.2, 93.9, 1242.6 ) );
    f[f.size] = array( ( -43.8, 0, 23.9 ), ( -1.2, 93.9, 1242.6 ) );
    f[f.size] = array( ( -44.4, 0, 25.5 ), ( -1.2, 93.9, 1242.6 ) );
    f[f.size] = array( ( -45, 0, 25.3 ), ( -1.2, 93.9, 1242.6 ) );
    f[f.size] = array( ( -45.6, 0, 24.2 ), ( -1.2, 93.9, 1242.6 ) );
    f[f.size] = array( ( -46, 0, 22.4 ), ( -1.2, 93.9, 1242.6 ) );
    f[f.size] = array( ( -46.1, 0, 20.6 ), ( -1.2, 93.9, 1242.6 ) );
    f[f.size] = array( ( -45.7, 0, 19.4 ), ( -1.2, 93.9, 1242.6 ) );
    f[f.size] = array( ( -44.7, 0, 19.3 ), ( -1.2, 93.9, 1242.6 ) );
    f[f.size] = array( ( -36.4, 0, 23.2 ), ( -0.4, 94, 1210.8 ) );
    f[f.size] = array( ( -15, 0, 32.3 ), ( 3.8, 93, 1376.6 ) );
    f[f.size] = array( ( 6.5, 0, 41.4 ), ( 10.8, 89.9, 1221 ) );
    f[f.size] = array( ( 27.9, 0, 50.4 ), ( 18.2, 90, 1080 ) );
    a["1_repair"] = f;

    f = [];
    f[f.size] = array( ( 29.8, 9.1, 30.4 ), ( -82.5, -90, -180 ) );
    f[f.size] = array( ( 26.8, 9.1, 30.4 ), ( -82.2, -105.9, -164.3 ) );
    f[f.size] = array( ( 20.6, 9.1, 30.4 ), ( -79.8, -133, -137.4 ) );
    f[f.size] = array( ( 13.1, 9.1, 30.4 ), ( -74.5, -151.8, -119.1 ) );
    f[f.size] = array( ( 4.6, 9.1, 30.3 ), ( -68, -161.1, -110.3 ) );
    f[f.size] = array( ( -5, 9.1, 29.4 ), ( -62.2, -165.6, -106.1 ) );
    f[f.size] = array( ( -14.5, 9.1, 27.4 ), ( -58.1, -167.9, -104.2 ) );
    f[f.size] = array( ( -23.2, 9.1, 23.3 ), ( -57.2, -168.2, -103.9 ) );
    f[f.size] = array( ( -31.5, 9.1, 16.6 ), ( -57.2, -167.7, -103.9 ) );
    f[f.size] = array( ( -39.7, 9.1, 7.7 ), ( -54.2, -167.8, -102.9 ) );
    f[f.size] = array( ( -47.7, 9.1, -1.9 ), ( -36.6, -171, -99.3 ) );
    f[f.size] = array( ( -55.4, 9.1, -10.7 ), ( -9.6, -173, -97.6 ) );
    f[f.size] = array( ( -62.8, 9.1, -17.8 ), ( 9.6, -172.8, -97.6 ) );
    f[f.size] = array( ( -69.9, 9.1, -21.3 ), ( 10.6, -169.4, -97.3 ) );
    f[f.size] = array( ( -76.5, 9.1, -21.8 ), ( 5, -163.9, -96.6 ) );
    f[f.size] = array( ( -81.9, 9.1, -21.8 ), ( 1.6, -157.3, -95.5 ) );
    f[f.size] = array( ( -86.2, 9.1, -23.3 ), ( 0.5, -152.2, -94.1 ) );
    f[f.size] = array( ( -89.1, 9.1, -28 ), ( 0, -148.4, -92 ) );
    f[f.size] = array( ( -91.3, 9.1, -31 ), ( -0.2, -146.8, -88.5 ) );
    f[f.size] = array( ( -92.3, 9.1, -31 ), ( 0, -147, -85.2 ) );
    f[f.size] = array( ( -92.6, 9.1, -31 ), ( 0, -147, -85.1 ) );
    f[f.size] = array( ( -92.6, 9.1, -31 ), ( 0, -147, -87.9 ) );
    f[f.size] = array( ( -92.6, 9.1, -31 ), ( 0, -147, -91.5 ) );
    f[f.size] = array( ( -92.6, 9.1, -31 ), ( 0, -147, -94.1 ) );
    f[f.size] = array( ( -92.6, 9.1, -31 ), ( 0, -147, -94.9 ) );
    f[f.size] = array( ( -92.6, 9.1, -31 ), ( 0, -147, -94.2 ) );
    f[f.size] = array( ( -92.6, 9.1, -31 ), ( 0, -147, -92.9 ) );
    f[f.size] = array( ( -92.6, 9.1, -31 ), ( 0, -147, -91.4 ) );
    f[f.size] = array( ( -92.5, 9.1, -31 ), ( 0, -147, -90.3 ) );
    f[f.size] = array( ( -92.5, 9.1, -31 ), ( 0, -147, -90 ) );
    a["2_pull"] = f;

    f = [];
    f[f.size] = array( ( -92.5, 9.1, -31 ), ( 0, -147, -90 ) );
    f[f.size] = array( ( -91.5, 8.9, -29.9 ), ( -2.2, -146.1, -58.4 ) );
    f[f.size] = array( ( -89, 8.5, -27.3 ), ( -7.8, -144.8, 17.1 ) );
    f[f.size] = array( ( -85, 7.7, -23.1 ), ( -15.8, -140.9, 132.6 ) );
    f[f.size] = array( ( -80, 6.8, -17.9 ), ( -26, -138.5, 269.6 ) );
    f[f.size] = array( ( -74.1, 5.7, -11.8 ), ( -35.6, -131.3, 416.5 ) );
    f[f.size] = array( ( -67.9, 4.5, -5.2 ), ( -46.3, -125.9, 563 ) );
    f[f.size] = array( ( -61.3, 3.3, 1.6 ), ( -53.2, -114.3, 690.2 ) );
    f[f.size] = array( ( -54.9, 2.1, 8.3 ), ( -59.2, -103.6, 795.4 ) );
    f[f.size] = array( ( -48.9, 1, 14.6 ), ( -61.3, -93.5, 860.4 ) );
    f[f.size] = array( ( -43.6, 0, 20.2 ), ( -62.2, -89.1, 887.3 ) );
    f[f.size] = array( ( -40, -0.9, 23.9 ), ( -62.2, -89.1, 887.3 ) );
    f[f.size] = array( ( -38.5, -1.8, 25.5 ), ( -62.2, -89.1, 887.3 ) );
    f[f.size] = array( ( -38.7, -2.5, 25.3 ), ( -62.2, -89.1, 887.3 ) );
    f[f.size] = array( ( -39.8, -3, 24.2 ), ( -62.2, -89.1, 887.3 ) );
    f[f.size] = array( ( -41.6, -3.2, 22.4 ), ( -62.2, -89.1, 887.3 ) );
    f[f.size] = array( ( -43.3, -3, 20.6 ), ( -62.2, -89.1, 887.3 ) );
    f[f.size] = array( ( -44.4, -2.3, 19.4 ), ( -62.2, -89.1, 887.3 ) );
    f[f.size] = array( ( -44.4, -1.2, 19.3 ), ( -62.2, -89.1, 887.3 ) );
    f[f.size] = array( ( -36.2, 0.9, 21.2 ), ( -62.8, -90.4, 850 ) );
    f[f.size] = array( ( -14.2, 3.6, 24.3 ), ( -67.5, -94.1, 978.5 ) );
    f[f.size] = array( ( 7.8, 6.4, 27.4 ), ( -75.4, -93.8, 1112.4 ) );
    f[f.size] = array( ( 29.8, 9.1, 30.4 ), ( -82.5, -90, 1260 ) );
    a["2_repair"] = f;

    f = [];
    f[f.size] = array( ( 29.9, -17.3, 18.1 ), ( -86.7, 90, 0 ) );
    f[f.size] = array( ( 28.8, -17.3, 18.1 ), ( -86.4, 66.7, 23.3 ) );
    f[f.size] = array( ( 26.1, -17.3, 18.1 ), ( -84.5, 37.1, 52.7 ) );
    f[f.size] = array( ( 21.8, -17.3, 18.1 ), ( -81.9, 24, 65.8 ) );
    f[f.size] = array( ( 16.7, -17.3, 18.1 ), ( -80.1, 19.5, 70.2 ) );
    f[f.size] = array( ( 10.8, -17.3, 18.1 ), ( -81.4, 22.5, 67.2 ) );
    f[f.size] = array( ( 3.7, -17.3, 18.1 ), ( -86.5, 70.1, 19.8 ) );
    f[f.size] = array( ( -5.1, -17.3, 18.1 ), ( -78.9, 162.7, -72.4 ) );
    f[f.size] = array( ( -13.4, -17.3, 18.1 ), ( -71.5, 170, -79.5 ) );
    f[f.size] = array( ( -21.4, -17.3, 18.1 ), ( -66.9, 172.2, -81.5 ) );
    f[f.size] = array( ( -29.3, -17.3, 18.1 ), ( -63.6, 173.3, -82.5 ) );
    f[f.size] = array( ( -36.3, -17.3, 18.1 ), ( -61.4, 173.9, -83 ) );
    f[f.size] = array( ( -42.6, -17.3, 17.5 ), ( -59.5, 174.3, -83.4 ) );
    f[f.size] = array( ( -48.1, -17.3, 14.4 ), ( -57.6, 174.8, -83.8 ) );
    f[f.size] = array( ( -53.1, -17.3, 9.5 ), ( -55.1, 175.3, -84.2 ) );
    f[f.size] = array( ( -57.8, -17.3, 3.1 ), ( -51.5, 176, -84.6 ) );
    f[f.size] = array( ( -62.4, -17.3, -4 ), ( -46.4, 176.8, -85.2 ) );
    f[f.size] = array( ( -67.3, -17.3, -11.3 ), ( -38.4, 177.7, -85.7 ) );
    f[f.size] = array( ( -72.8, -17.3, -18.3 ), ( -26.4, 178.7, -86.2 ) );
    f[f.size] = array( ( -78.4, -17.3, -24.1 ), ( -15.4, 179.6, -86.5 ) );
    f[f.size] = array( ( -83.2, -17.3, -28.6 ), ( -6.4, 180.4, -86.7 ) );
    f[f.size] = array( ( -85.6, -17.3, -30.7 ), ( 0.3, 181.2, -86.7 ) );
    f[f.size] = array( ( -85.9, -17.3, -31 ), ( 2.5, 181.5, -86.7 ) );
    f[f.size] = array( ( -85.9, -17.3, -31 ), ( 1.2, 181.7, -86.7 ) );
    f[f.size] = array( ( -85.9, -17.3, -31 ), ( 0.2, 182, -86.7 ) );
    f[f.size] = array( ( -85.9, -17.4, -31 ), ( -0.3, 182.4, -86.7 ) );
    f[f.size] = array( ( -85.8, -17.4, -31 ), ( 0.1, 182.7, -86.7 ) );
    f[f.size] = array( ( -85.8, -17.4, -31 ), ( 0.7, 183.1, -86.7 ) );
    f[f.size] = array( ( -85.7, -17.4, -31 ), ( 0.9, 183.4, -86.7 ) );
    f[f.size] = array( ( -85.7, -17.5, -31 ), ( 1, 183.6, -86.7 ) );
    f[f.size] = array( ( -85.7, -17.5, -31 ), ( 1, 183.7, -86.7 ) );
    f[f.size] = array( ( -85.7, -17.5, -31 ), ( 1, 183.7, -86.7 ) );
    f[f.size] = array( ( -85.7, -17.5, -31 ), ( 0.9, 183.7, -86.7 ) );
    f[f.size] = array( ( -85.7, -17.5, -31 ), ( 0.9, 183.7, -86.7 ) );
    f[f.size] = array( ( -85.7, -17.5, -31 ), ( 0.8, 183.7, -86.7 ) );
    a["3_pull"] = f;

    f = [];
    f[f.size] = array( ( -85.7, -17.5, -31 ), ( 0.8, -176.3, -86.7 ) );
    f[f.size] = array( ( -84.8, -17.1, -29.9 ), ( -1.9, -176.2, -53.6 ) );
    f[f.size] = array( ( -82.7, -16.2, -27.3 ), ( -8.4, -177, 25.4 ) );
    f[f.size] = array( ( -79.2, -14.8, -23.1 ), ( -18.5, -176.1, 147 ) );
    f[f.size] = array( ( -74.9, -13, -17.9 ), ( -30.3, -178.6, 292.7 ) );
    f[f.size] = array( ( -69.9, -10.9, -11.8 ), ( -43.5, -176.6, 450.1 ) );
    f[f.size] = array( ( -64.5, -8.7, -5.2 ), ( -56.5, -180.9, 611.9 ) );
    f[f.size] = array( ( -58.9, -6.4, 1.6 ), ( -68.5, -178.3, 753.7 ) );
    f[f.size] = array( ( -53.3, -4.1, 8.3 ), ( -78.5, -185.1, 881.5 ) );
    f[f.size] = array( ( -48.2, -1.9, 14.6 ), ( -84.9, -188, 962.8 ) );
    f[f.size] = array( ( -43.6, 0, 20.2 ), ( -87.5, -201.8, 1009.4 ) );
    f[f.size] = array( ( -40.6, 1.1, 23.9 ), ( -87.5, -201.8, 1009.4 ) );
    f[f.size] = array( ( -39.3, 1.4, 25.5 ), ( -87.5, -201.8, 1009.4 ) );
    f[f.size] = array( ( -39.5, 0.9, 25.3 ), ( -87.5, -201.8, 1009.4 ) );
    f[f.size] = array( ( -40.6, 0.1, 24.2 ), ( -87.5, -201.8, 1009.4 ) );
    f[f.size] = array( ( -42.2, -0.8, 22.4 ), ( -87.5, -201.8, 1009.4 ) );
    f[f.size] = array( ( -43.7, -1.5, 20.6 ), ( -87.5, -201.8, 1009.4 ) );
    f[f.size] = array( ( -44.5, -1.6, 19.4 ), ( -87.5, -201.8, 1009.4 ) );
    f[f.size] = array( ( -44.5, -1, 19.3 ), ( -87.5, -201.8, 1009.4 ) );
    f[f.size] = array( ( -36.2, -1.7, 20 ), ( -87.5, -204.8, 973.6 ) );
    f[f.size] = array( ( -14.2, -6.9, 19.4 ), ( -87.7, -221.7, 1113.5 ) );
    f[f.size] = array( ( 7.9, -12.1, 18.7 ), ( -87.5, -252.7, 1275 ) );
    f[f.size] = array( ( 29.9, -17.3, 18.1 ), ( -86.7, -270, 1440 ) );
    a["3_repair"] = f;

    f = [];
    f[f.size] = array( ( 33.8, 1.4, 49.5 ), ( -2, 90, 0 ) );
    f[f.size] = array( ( 33.1, 1.4, 49.5 ), ( -2, 91.6, -0.1 ) );
    f[f.size] = array( ( 31.3, 1.4, 49.5 ), ( -2, 94.9, -0.2 ) );
    f[f.size] = array( ( 28.4, 1.4, 49.5 ), ( -2, 98.5, -0.3 ) );
    f[f.size] = array( ( 24.7, 1.4, 49.5 ), ( -2, 101.9, -0.4 ) );
    f[f.size] = array( ( 20.3, 1.4, 49.5 ), ( -2, 104.8, -0.5 ) );
    f[f.size] = array( ( 14.9, 1.4, 49.7 ), ( -2, 103.7, -0.5 ) );
    f[f.size] = array( ( 7.9, 1.4, 50.1 ), ( -2, 98.3, -0.3 ) );
    f[f.size] = array( ( 0.3, 1.4, 50.3 ), ( -2, 92.5, -0.1 ) );
    f[f.size] = array( ( -6.6, 1.4, 49.5 ), ( -2, 90, 0 ) );
    f[f.size] = array( ( -12.4, 1.5, 47.6 ), ( -5.7, 93.4, -3 ) );
    f[f.size] = array( ( -17.6, 2.2, 45.1 ), ( -20.3, 102.9, -15.5 ) );
    f[f.size] = array( ( -22.4, 3.1, 42.1 ), ( -35.5, 113.8, -31.5 ) );
    f[f.size] = array( ( -27, 4.3, 38.5 ), ( -41.9, 119.3, -43.9 ) );
    f[f.size] = array( ( -31.2, 5.4, 34.5 ), ( -42.6, 121.9, -52.6 ) );
    f[f.size] = array( ( -35.3, 6.3, 29.9 ), ( -39.9, 122.6, -58.6 ) );
    f[f.size] = array( ( -39.3, 7, 24.8 ), ( -35.2, 122.1, -63.4 ) );
    f[f.size] = array( ( -43.1, 7.1, 18.9 ), ( -28.6, 120.7, -68.1 ) );
    f[f.size] = array( ( -46.6, 7.1, 11.4 ), ( -21.3, 118.6, -73.5 ) );
    f[f.size] = array( ( -49.9, 7.1, 2.5 ), ( -13.8, 116.4, -81.3 ) );
    f[f.size] = array( ( -53, 7.1, -6.7 ), ( -6.9, 114.2, -91.8 ) );
    f[f.size] = array( ( -55.9, 7.1, -15.2 ), ( -1.5, 112.4, -107 ) );
    f[f.size] = array( ( -58.8, 7.1, -22.2 ), ( 2, 111.2, -126.9 ) );
    f[f.size] = array( ( -61.7, 7.1, -25.9 ), ( 2.7, 110.9, -156.2 ) );
    f[f.size] = array( ( -64.3, 7.1, -25.7 ), ( 2.7, 110.9, -201.1 ) );
    f[f.size] = array( ( -67.9, 7.1, -25.1 ), ( 2.7, 110.9, -250.8 ) );
    f[f.size] = array( ( -72.8, 7.1, -25.2 ), ( 2.7, 110.9, -301.5 ) );
    f[f.size] = array( ( -74.8, 7.1, -25.7 ), ( 2.7, 110.9, -336.1 ) );
    f[f.size] = array( ( -76.8, 7.1, -26.6 ), ( 2.7, 110.9, -351.1 ) );
    f[f.size] = array( ( -79.7, 7.1, -27.6 ), ( 2.7, 110.9, -364.8 ) );
    f[f.size] = array( ( -82.1, 7.1, -28.3 ), ( 2, 110.9, -401.6 ) );
    f[f.size] = array( ( -84.4, 7.1, -28.7 ), ( 0.4, 110.9, -445.2 ) );
    f[f.size] = array( ( -86.1, 7.1, -29 ), ( 0, 110.9, -454.9 ) );
    f[f.size] = array( ( -86.5, 7.1, -29 ), ( 0, 110.9, -450 ) );
    a["4_pull"] = f;

    f = [];
    f[f.size] = array( ( -86.5, 7.1, -29 ), ( 0, 110.9, -90 ) );
    f[f.size] = array( ( -85.6, 7, -28 ), ( -0.6, 110.5, -43.3 ) );
    f[f.size] = array( ( -83.4, 6.6, -25.5 ), ( -1.7, 109.3, 68.5 ) );
    f[f.size] = array( ( -79.9, 6, -21.4 ), ( -3.9, 108, 241.2 ) );
    f[f.size] = array( ( -75.5, 5.3, -16.4 ), ( -5.8, 105.4, 86.6 ) );
    f[f.size] = array( ( -70.4, 4.4, -10.5 ), ( -8.8, 103.7, -47.9 ) );
    f[f.size] = array( ( -64.9, 3.5, -4.2 ), ( -10.6, 100.7, -182.2 ) );
    f[f.size] = array( ( -59.2, 2.6, 2.3 ), ( -13.2, 99, -337.1 ) );
    f[f.size] = array( ( -53.5, 1.6, 8.8 ), ( -14.6, 96.8, -164.2 ) );
    f[f.size] = array( ( -48.3, 0.8, 14.8 ), ( -15.9, 95.7, -52.4 ) );
    f[f.size] = array( ( -43.6, 0, 20.2 ), ( -16.3, 95.1, -5.7 ) );
    f[f.size] = array( ( -40.5, -0.8, 23.7 ), ( -16.3, 95.1, -5.7 ) );
    f[f.size] = array( ( -39.2, -1.5, 25.3 ), ( -16.3, 95.1, -5.7 ) );
    f[f.size] = array( ( -39.4, -2.2, 25.1 ), ( -16.3, 95.1, -5.7 ) );
    f[f.size] = array( ( -40.5, -2.8, 23.9 ), ( -16.3, 95.1, -5.7 ) );
    f[f.size] = array( ( -42.1, -3, 22.2 ), ( -16.3, 95.1, -5.7 ) );
    f[f.size] = array( ( -43.6, -2.9, 20.5 ), ( -16.3, 95.1, -5.7 ) );
    f[f.size] = array( ( -44.5, -2.3, 19.4 ), ( -16.3, 95.1, -5.7 ) );
    f[f.size] = array( ( -44.5, -1.2, 19.3 ), ( -16.3, 95.1, -5.7 ) );
    f[f.size] = array( ( -35.8, 0.1, 23.1 ), ( -15.7, 95.1, -44.4 ) );
    f[f.size] = array( ( -12.6, 0.6, 31.9 ), ( -12.6, 93.8, 79.3 ) );
    f[f.size] = array( ( 10.6, 1, 40.7 ), ( -7.5, 91.2, 211.2 ) );
    f[f.size] = array( ( 33.8, 1.4, 49.5 ), ( -2, 90, 360 ) );
    a["4_repair"] = f;

    f = [];
    f[f.size] = array( ( 31.7, 0, 37.8 ), ( 2.6, 90, 0 ) );
    f[f.size] = array( ( 31.7, 0, 37.8 ), ( 3.1, 90, 0 ) );
    f[f.size] = array( ( 31.7, 0, 37.8 ), ( 4.3, 90, 0 ) );
    f[f.size] = array( ( 31.2, 0, 37.8 ), ( 5.6, 90, 0 ) );
    f[f.size] = array( ( 27.9, 0, 37.8 ), ( 6.9, 90, 0 ) );
    f[f.size] = array( ( 21.1, 0, 37.8 ), ( 7.7, 90, 0 ) );
    f[f.size] = array( ( 12.2, 0, 38 ), ( 7.7, 90, -1.4 ) );
    f[f.size] = array( ( 0.7, 0, 38.3 ), ( 6.7, 89.8, -12 ) );
    f[f.size] = array( ( -11.9, 0, 38.1 ), ( 5.8, 89.3, -35 ) );
    f[f.size] = array( ( -24.2, 0, 36.4 ), ( 5.6, 88.3, -78.7 ) );
    f[f.size] = array( ( -35.5, 0, 32.7 ), ( 5.5, 86.8, -137.5 ) );
    f[f.size] = array( ( -45.7, 0, 26.2 ), ( 5.6, 85, -209.8 ) );
    f[f.size] = array( ( -53.4, 0, 18.4 ), ( 5.5, 83, -289.8 ) );
    f[f.size] = array( ( -59.4, 0, 8.2 ), ( 5.6, 80.8, -375.2 ) );
    f[f.size] = array( ( -64.5, 0, -2.9 ), ( 5.4, 78.7, -461.7 ) );
    f[f.size] = array( ( -68.8, 0, -13.2 ), ( 5.6, 76.7, -545.6 ) );
    f[f.size] = array( ( -72.6, 0, -21.6 ), ( 5.4, 75, -624.1 ) );
    f[f.size] = array( ( -76.1, 0, -25.6 ), ( 5.4, 73.7, -691.8 ) );
    f[f.size] = array( ( -79.4, 0, -26.2 ), ( 4.5, 73, -748.8 ) );
    f[f.size] = array( ( -81.6, 0, -26.2 ), ( 1.8, 73, -791.8 ) );
    f[f.size] = array( ( -83.3, 0, -26.2 ), ( 0, 73.3, -819.7 ) );
    f[f.size] = array( ( -84.9, 0, -26.4 ), ( 0, 73.3, -822.9 ) );
    f[f.size] = array( ( -86.3, 0, -26.7 ), ( 0, 73.3, -812.2 ) );
    f[f.size] = array( ( -87.5, 0, -27 ), ( 0, 73.3, -800.9 ) );
    f[f.size] = array( ( -88.4, 0, -27.5 ), ( 0, 73.3, -799.2 ) );
    f[f.size] = array( ( -89.1, 0, -27.8 ), ( 0, 73.3, -803.7 ) );
    f[f.size] = array( ( -89.5, 0, -28.1 ), ( 0, 73.3, -808.7 ) );
    f[f.size] = array( ( -89.6, 0, -28.1 ), ( 0, 73.3, -810 ) );
    f[f.size] = array( ( -89.6, 0, -28.1 ), ( 0, 73.3, -810 ) );
    f[f.size] = array( ( -89.6, 0, -28.1 ), ( 0, 73.3, -810 ) );
    f[f.size] = array( ( -89.6, 0, -28.1 ), ( 0, 73.3, -810 ) );
    f[f.size] = array( ( -89.6, 0, -28.1 ), ( 0, 73.3, -810 ) );
    f[f.size] = array( ( -89.6, 0, -28.1 ), ( 0, 73.3, -810 ) );
    f[f.size] = array( ( -89.6, 0, -28.1 ), ( 0, 73.3, -810 ) );
    a["5_pull"] = f;

    f = [];
    f[f.size] = array( ( -89.6, 0, -28.1 ), ( 0, 73.3, -90 ) );
    f[f.size] = array( ( -88.7, 0, -27.1 ), ( 0.5, 73.6, -32.1 ) );
    f[f.size] = array( ( -86.3, 0, -24.7 ), ( 1.4, 74.6, 106.2 ) );
    f[f.size] = array( ( -82.5, 0, -20.7 ), ( 3.3, 75.6, -40 ) );
    f[f.size] = array( ( -77.8, 0, -15.8 ), ( 4.6, 77.8, -145.9 ) );
    f[f.size] = array( ( -72.3, 0, -10 ), ( 6, 80.3, -46.6 ) );
    f[f.size] = array( ( -66.4, 0, -3.8 ), ( 8.5, 81.6, 52.6 ) );
    f[f.size] = array( ( -60.3, 0, 2.6 ), ( 10.7, 82.9, -53.4 ) );
    f[f.size] = array( ( -54.2, 0, 9 ), ( 11.7, 84.8, -199.5 ) );
    f[f.size] = array( ( -48.6, 0, 14.9 ), ( 12.7, 85.7, -61.1 ) );
    f[f.size] = array( ( -43.6, 0, 20.2 ), ( 13.1, 86.2, -3.2 ) );
    f[f.size] = array( ( -40.3, 0, 23.6 ), ( 13.1, 86.2, -3.2 ) );
    f[f.size] = array( ( -38.8, 0, 25.2 ), ( 13.1, 86.2, -3.2 ) );
    f[f.size] = array( ( -39, 0, 25 ), ( 13.1, 86.2, -3.2 ) );
    f[f.size] = array( ( -40.2, 0, 23.8 ), ( 13.1, 86.2, -3.2 ) );
    f[f.size] = array( ( -41.8, 0, 22.1 ), ( 13.1, 86.2, -3.2 ) );
    f[f.size] = array( ( -43.5, 0, 20.4 ), ( 13.1, 86.2, -3.2 ) );
    f[f.size] = array( ( -44.4, 0, 19.4 ), ( 13.1, 86.2, -3.2 ) );
    f[f.size] = array( ( -44.5, 0, 19.3 ), ( 13.1, 86.2, -3.2 ) );
    f[f.size] = array( ( -36, 0, 21.9 ), ( 12.6, 86.2, -42 ) );
    f[f.size] = array( ( -13.4, 0, 27.2 ), ( 10.4, 87.1, 81.1 ) );
    f[f.size] = array( ( 9.1, 0, 32.5 ), ( 6.6, 89.1, 212 ) );
    f[f.size] = array( ( 31.7, 0, 37.8 ), ( 2.6, 90, 360 ) );
    a["5_repair"] = f;

    f = [];
    f[f.size] = array( ( 33.8, 0, 10.2 ), ( -10.7, 90, 0 ) );
    f[f.size] = array( ( 31.7, 0, 10.8 ), ( -12.6, 92.9, -0.8 ) );
    f[f.size] = array( ( 26.8, 0, 12.1 ), ( -16.9, 99.7, -2.7 ) );
    f[f.size] = array( ( 19.4, 0, 13.9 ), ( -22.8, 109.6, -5.3 ) );
    f[f.size] = array( ( 10.9, 0, 15.7 ), ( -28.8, 121, -8.5 ) );
    f[f.size] = array( ( 1.9, 0, 17.2 ), ( -34.1, 131.8, -11.4 ) );
    f[f.size] = array( ( -7.4, 0, 18.2 ), ( -40.3, 140.8, -18.7 ) );
    f[f.size] = array( ( -18.8, 0, 19.1 ), ( -48.9, 149.8, -31.1 ) );
    f[f.size] = array( ( -30.8, 0, 19.9 ), ( -57.8, 160.4, -47.5 ) );
    f[f.size] = array( ( -42, 0, 20 ), ( -65.6, 171.1, -68 ) );
    f[f.size] = array( ( -51.3, 0, 19.4 ), ( -71, 182.5, -92.6 ) );
    f[f.size] = array( ( -57.2, 0, 17.7 ), ( -74, 188.4, -120.9 ) );
    f[f.size] = array( ( -61.2, 0, 15.1 ), ( -75.5, 189.9, -150.4 ) );
    f[f.size] = array( ( -64.8, 0, 11.5 ), ( -74.5, 185.1, -169.7 ) );
    f[f.size] = array( ( -69.1, 0, 6.7 ), ( -70, 177.9, -176.2 ) );
    f[f.size] = array( ( -73.9, 0, 0.4 ), ( -60.5, 173.8, -175.4 ) );
    f[f.size] = array( ( -78.7, 0, -6.8 ), ( -49.3, 173.9, -177 ) );
    f[f.size] = array( ( -83.4, 0, -14.1 ), ( -35.7, 177.4, -181.1 ) );
    f[f.size] = array( ( -87.8, 0, -21.1 ), ( -21.5, 181.9, -184.7 ) );
    f[f.size] = array( ( -91.8, 0, -26.8 ), ( -9, 186.1, -184.7 ) );
    f[f.size] = array( ( -95.3, 0, -31 ), ( 0.2, 188.7, -179.3 ) );
    f[f.size] = array( ( -97.3, 0, -31.1 ), ( 1.9, 187, -158.9 ) );
    f[f.size] = array( ( -98.2, 0, -31.6 ), ( 0.9, 183, -128.8 ) );
    f[f.size] = array( ( -98.4, 0, -33.1 ), ( -0.4, 178.5, -97.3 ) );
    f[f.size] = array( ( -98.5, 0, -33.3 ), ( -0.6, 175.9, -84.1 ) );
    f[f.size] = array( ( -98.5, 0, -32.3 ), ( 0.6, 175.5, -87.8 ) );
    f[f.size] = array( ( -98.5, 0, -31.3 ), ( 1.8, 175.7, -95.2 ) );
    f[f.size] = array( ( -98.5, 0, -31 ), ( 2, 176, -96.9 ) );
    f[f.size] = array( ( -98.5, 0, -31 ), ( 1.1, 176.5, -93.7 ) );
    f[f.size] = array( ( -98.5, 0, -31 ), ( 0.1, 177, -90.6 ) );
    a["6_pull"] = f;

    f = [];
    f[f.size] = array( ( -98.5, 0, -31 ), ( 0, 177, -90 ) );
    f[f.size] = array( ( -97.3, 0, -29.9 ), ( -2.2, 175.8, -55.5 ) );
    f[f.size] = array( ( -94.5, 0, -27.3 ), ( -7, 172, 27.2 ) );
    f[f.size] = array( ( -90, 0, -23.1 ), ( -15.5, 167.8, 154.5 ) );
    f[f.size] = array( ( -84.4, 0, -17.9 ), ( -23.8, 159.9, 306.6 ) );
    f[f.size] = array( ( -77.8, 0, -11.8 ), ( -34.7, 154.8, 471.9 ) );
    f[f.size] = array( ( -70.8, 0, -5.2 ), ( -43.4, 145.2, 639.7 ) );
    f[f.size] = array( ( -63.5, 0, 1.6 ), ( -52.7, 140.4, 789.6 ) );
    f[f.size] = array( ( -56.3, 0, 8.3 ), ( -59.5, 132.7, 918.6 ) );
    f[f.size] = array( ( -49.6, 0, 14.6 ), ( -64.2, 129.5, 1000.4 ) );
    f[f.size] = array( ( -43.6, 0, 20.2 ), ( -66.1, 127.5, 1035.3 ) );
    f[f.size] = array( ( -39.6, 0, 23.9 ), ( -66.1, 127.5, 1035.3 ) );
    f[f.size] = array( ( -37.8, 0, 25.5 ), ( -66.1, 127.5, 1035.3 ) );
    f[f.size] = array( ( -37.9, 0, 25.3 ), ( -66.1, 127.5, 1035.3 ) );
    f[f.size] = array( ( -39.1, 0, 24.2 ), ( -66.1, 127.5, 1035.3 ) );
    f[f.size] = array( ( -41, 0, 22.4 ), ( -66.1, 127.5, 1035.3 ) );
    f[f.size] = array( ( -42.9, 0, 20.6 ), ( -66.1, 127.5, 1035.3 ) );
    f[f.size] = array( ( -44.2, 0, 19.4 ), ( -66.1, 127.5, 1035.3 ) );
    f[f.size] = array( ( -44.4, 0, 19.3 ), ( -66.1, 127.5, 1035.3 ) );
    f[f.size] = array( ( -35.8, 0, 19.2 ), ( -63.9, 126.7, 997.5 ) );
    f[f.size] = array( ( -12.6, 0, 16.2 ), ( -52.3, 114.4, 1133.2 ) );
    f[f.size] = array( ( 10.6, 0, 13.2 ), ( -32.6, 97.3, 1281.1 ) );
    f[f.size] = array( ( 33.7, 0, 10.2 ), ( -10.7, 90, 1440 ) );
    a["6_repair"] = f;

    return a;
}


// ------------------------------------------------------------------
//  The dumpster (copy 0) at the doorway next to the front door, as the map loads: turned so its long
//  side runs along the wall, pushed up against the outside of the wall (measured off the wall just past
//  each side of the doorway), centred on the doorway (then level.gr_dumpster_out out from the wall)
//  and on the ground. A zombie wall down its middle,
//  so zombies outside go round it instead of through it (a copy has no collision of its own).
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  The openings along the front (level.gr_flush_doorways, and the car's doorway), filled flush with
//  the inside of the wall once the garage's own doors have settled: the opening measured from side to
//  side, and the wall's inside face just past each side of it. A players-only wall stands with its
//  inside face right on the wall's, from side to side, so running along the wall there's nothing to
//  catch on and no dip to get stuck in. The car's doorway gets a zombie wall too, its inside face on
//  the same line.
// ------------------------------------------------------------------


// A door's reach along the doorway (u) and across it (v): umin, umax, vmin, vmax, and the middle of
// its slab across the doorway.
gr_door_span( u, v )
{
    t = spawn( "script_model", self.origin - ( 0, 0, 10000 ) );
    t.angles = ( 0, 0, 0 );
    t setmodel( self.model );
    mins = t getmins();
    maxs = t getmaxs();
    t delete();

    f = anglestoforward( ( 0, self.angles[1], 0 ) );
    l = anglestoright( ( 0, self.angles[1], 0 ) ) * -1;
    xs = array( mins[0], maxs[0] );
    ys = array( mins[1], maxs[1] );
    r = undefined;

    for ( i = 0; i < 2; i++ )
    {
        for ( j = 0; j < 2; j++ )
        {
            p = self.origin + f * xs[i] + l * ys[j];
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

    // The slab: traced from each side, high up and partway along (clear of the handle).
    slab = ( r[2] + r[3] ) * 0.5;
    pu = r[0] + ( r[1] - r[0] ) * 0.5;
    h = self.origin[2] + 75;
    front = u * pu + v * ( r[3] + 24 ) + ( 0, 0, h );
    back = u * pu + v * ( r[2] - 24 ) + ( 0, 0, h );
    one = bullettrace( front, back, 0, undefined );
    two = bullettrace( back, front, 0, undefined );

    if ( isdefined( one["entity"] ) && one["entity"] == self && isdefined( two["entity"] ) && two["entity"] == self )
        slab = ( vectordot( one["position"], v ) + vectordot( two["position"], v ) ) * 0.5;

    r[4] = slab;
    return r;
}

// ------------------------------------------------------------------
//  The back doorway (to the right of the grenades, between the Olympia side and the M14 side): a
//  door shut in it in every zone. Once the garage's own doors have opened (so none of theirs is in
//  the way), the door frame is measured and the door is set in the middle of it, both across the
//  opening and in the wall's thickness. A thin wall stands in the frame right at the door: players
//  walk right up to the door, and neither they nor zombies get through (zombies go round by the
//  front doorway).
// ------------------------------------------------------------------

// Measures the doorway around the line (from one side of it to the other) and moves the door to the
// middle of its frame. Returns the frame: along (the opening's direction), across, the middle along
// and across, the opening's width, the floor's height.
gr_center_door_in_frame( door, line )
{
    // The door's width runs along its model's longer side.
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

    mid = ( line[0] + line[1] ) * 0.5;
    down = bullettrace( mid + ( 0, 0, 40 ), mid - ( 0, 0, 120 ), 0, door );
    floor_z = mid[2];

    if ( down["fraction"] < 1 )
        floor_z = down["position"][2];

    base = ( mid[0], mid[1], floor_z + 50 );

    // In the frame, both sides of the opening are close by; outside it, along the wall, they aren't.
    lo = undefined;
    hi = undefined;

    for ( off = -40; off <= 40; off = off + 4 )
    {
        p = base + v * off;
        a = bullettrace( p, p + u * 80, 0, door );
        b = bullettrace( p, p - u * 80, 0, door );

        if ( a["fraction"] >= 1 || b["fraction"] >= 1 )
            continue;

        w = ( a["fraction"] + b["fraction"] ) * 80;

        if ( w < 24 || w > 120 )
            continue;

        if ( !isdefined( lo ) )
            lo = off;

        hi = off;
    }

    // Fallback: the line itself as the middle.
    cu = vectordot( mid, u );
    cv = vectordot( mid, v );
    width = 56;

    if ( isdefined( lo ) && hi - lo <= 64 )
    {
        pin = base + v * ( ( lo + hi ) / 2 );
        a = bullettrace( pin, pin + u * 80, 0, door );
        b = bullettrace( pin, pin - u * 80, 0, door );
        ua = vectordot( a["position"], u );
        ub = vectordot( b["position"], u );
        cu = ( ua + ub ) / 2;
        width = ua - ub;
        cv = vectordot( pin, v );

        // The wall's two faces, just past each side of the opening: the frame's middle is between them.
        total = 0;
        n = 0;
        ends = array( ua + 4, ub - 4 );

        for ( k = 0; k < 2; k++ )
        {
            q = pin + u * ( ends[k] - vectordot( pin, u ) );
            f1 = bullettrace( q + v * 64, q - v * 64, 0, door );
            f2 = bullettrace( q - v * 64, q + v * 64, 0, door );

            if ( f1["fraction"] <= 0.01 || f1["fraction"] >= 1 || f2["fraction"] <= 0.01 || f2["fraction"] >= 1 )
                continue;

            face1 = vectordot( f1["position"], v );
            face2 = vectordot( f2["position"], v );

            if ( face1 - face2 < 2 || face1 - face2 > 100 )
                continue;

            total = total + ( face1 + face2 ) / 2;
            n++;
        }

        if ( n > 0 )
            cv = total / n;
    }

    // The door's middle along the opening, and its slab across it.
    r = door gr_door_span( u, v );
    du = ( r[0] + r[1] ) / 2;
    dv = r[4];
    door.origin = door.origin + u * ( cu - du ) + v * ( cv - dv );

    return array( u, v, cu, cv, width, floor_z );
}

gr_box_here( center )
{
    if ( !isdefined( level.chests ) || !level.chests.size )
        return;

    // (Nuketown's rooms pass their own point.)
    if ( !isdefined( center ) )
        center = gr_garage_center();

    if ( !isdefined( center ) )
        center = level.pc_spawn_origins[0];

    pick = 0;
    best_d = undefined;

    for ( i = 0; i < level.chests.size; i++ )
    {
        c = level.chests[i];
        pos = c.origin;

        if ( isdefined( c.zbarrier ) )
            pos = c.zbarrier.origin;

        d = distance2d( pos, center );

        if ( !isdefined( best_d ) || d < best_d )
        {
            pick = i;
            best_d = d;
        }
    }

    chest = level.chests[pick];
    chest.no_fly_away = 1;  // never leaves

    if ( level.chest_index == pick && !is_true( chest.hidden ) )
        return;

    // The box started somewhere else: that one goes, this one comes.
    for ( i = 0; i < level.chests.size; i++ )
    {
        if ( i != pick && !is_true( level.chests[i].hidden ) )
            level.chests[i] thread maps\mp\zombies\_zm_magicbox::hide_chest();
    }

    level.chest_index = pick;
    chest thread maps\mp\zombies\_zm_magicbox::show_chest();
}

// ------------------------------------------------------------------
//  Setup mode, Prone + Use: the Double Tap machine where you aim, its back against that wall. A
//  stand-in shows where it goes; restart with Power on for the real one.
// ------------------------------------------------------------------

// ------------------------------------------------------------------
//  Before any spawns are set: everyone starts on the floor in the middle of the garage.
// ------------------------------------------------------------------

// The middle of the garage's game area (its biggest zone volume).
gr_garage_center()
{
    if ( !isdefined( level.zones ) || !isdefined( level.zones["zone_gar"] ) || !isdefined( level.zones["zone_gar"].volumes ) )
        return undefined;

    vols = level.zones["zone_gar"].volumes;
    best = undefined;
    best_area = 0;

    for ( i = 0; i < vols.size; i++ )
    {
        amin = vols[i] getabsmins();
        amax = vols[i] getabsmaxs();
        area = ( amax[0] - amin[0] ) * ( amax[1] - amin[1] );

        if ( area > best_area && area < 25000000 )
        {
            best_area = area;
            best = ( amin + amax ) * 0.5;
        }
    }

    if ( !isdefined( best ) && vols.size > 0 )
        best = vols[0].origin;

    return best;
}

// No Mystery Box (and so no Fire Sale, and no Brutus from its alarm). Also used by the Diner.
mb_no_box()
{
    flag_wait( "start_zombie_round_logic" );
    wait 0.05;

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

cd_spawn_grenades()
{
    fr_wait_setup();
    flag_wait( "fr_challenge_ready" );

    if ( isdefined( level.cs_nade_origin ) )
        fr_spawn_wallbuy( level.cs_nade_origin, level.cs_nade_yaw, level.cs_nade_weapon, "nades", level.cs_nade_chalk, 1, level.cs_nade_reach );
}

// In the house's areas (no zone: downstairs).
nk_in_room( pos )
{
    return pc_in_corridor_zone( pos + ( 0, 0, 16 ) );
}

// Where in a list of spots one is within reach of pos (and near its height), or -1.
nk_spot_listed( pos, list, reach )
{
    for ( i = 0; i < list.size; i++ )
    {
        if ( distance2d( pos, list[i] ) < reach && abs( pos[2] - list[i][2] ) < 64 )
            return i;
    }

    return -1;
}

// A climb starting at one of level.dw_cut_climbs (House Only's cut ways in): not made, and the zombie
// is sent again from another spot. (Unlinking those climbs doesn't take on Nuketown.)
dw_climb_cut()
{
    if ( !isdefined( level.dw_cut_climbs ) )
        return 0;

    start = self fr_neg_start();

    // (Default: none of the map's jumps down off the front balcony; its south end instead, dw_front_goal.
    // Nor back in through the window while who it's after is on the ground outside.)
    end = undefined;
    e = self.favoriteenemy;

    if ( isdefined( start ) && isdefined( start.target ) )
        end = getnode( start.target, "targetname" );

    if ( isdefined( end ) && level.fr_zone == 0 && dw_on_front_balcony( start.origin ) && ( end.origin[2] < start.origin[2] - 60 || isdefined( e ) && e.origin[2] < 40 && !dw_in_house( e.origin ) ) )
    {
        dw_front_spots();
        self setgoalpos( level.dw_front_jump );
        return 1;
    }

    if ( !isdefined( start ) || nk_spot_listed( start.origin, level.dw_cut_climbs, 24 ) < 0 )
        return 0;

    // (Solo upstairs: the garage roof's zombies take its hole in, dw_vault_goal's way 3.)
    if ( isdefined( self.dw_way ) && self.dw_way == 3 && distance2d( start.origin, ( -902, 309, 0 ) ) < 24 )
        return 0;

    self dn_send_again();
    return 1;
}

// House Only: the share of zombies that come in downstairs: all of them while everyone's downstairs,
// otherwise each player counts three to one for the floor they're on (75 / 25 solo, upstairs).
dw_down_share()
{
    down = 0;
    up = 0;
    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        if ( !is_player_valid( players[i] ) )
            continue;

        if ( players[i].origin[2] > 40 )
        {
            up = up + 3;
            down++;
        }
        else
        {
            down = down + 3;
            up++;
        }
    }

    if ( down + up == 0 )
        return 0.5;

    // (Solo: only the player's floor's ways in, 2026-11-22, the user. Upstairs: the balcony's door and
    // the hole over the garage's roof; downstairs: the kitchen door and the garage's hole.)
    if ( players.size == 1 )
        return int( down > up );

    // (Everyone downstairs: none to the balcony, all at the kitchen door and the garage's hole, until a
    // player goes up, beta 1.1, the user: it was no way to train solo.)
    if ( down == up * 3 )
        return 1;

    return down / ( down + up );
}

// House Only: a doorway that isn't the way in this zombie was sent to (it walks past it, not in). Only
// one stuck at it for 10 s takes it as its way in (a last resort: each zombie keeps the way it got).
dw_not_its_way( z, wall )
{
    if ( !isdefined( z.dw_way ) || !isdefined( wall[3] ) || wall[3] == z.dw_way || dw_in_house( z.origin ) )
        return 0;

    if ( distance2d( z.origin, ( wall[0] + wall[1] ) * 0.5 ) > 60 )
    {
        if ( isdefined( z.dw_press_way ) && z.dw_press_way == wall[3] )
            z.dw_press = undefined;

        return 1;
    }

    if ( !isdefined( z.dw_press ) || z.dw_press_way != wall[3] )
    {
        z.dw_press = gettime();
        z.dw_press_way = wall[3];
    }

    if ( gettime() - z.dw_press < 10000 )
        return 1;

    z.dw_way = wall[3];
    return 0;
}

// Green House: one in the house at a barrier doorway's inside, hardly moving for a second and not at a
// player: pushing at it, the map's walk out through it (cutting that walk, dn_four_panel's collision is
// wider than the doorway and cut the kitchen's walks too). Sent a step back into the house, beta 1.1.
dw_door_unstick( z )
{
    near = undefined;

    // (Anywhere in the house: one that's hardly moved for 4 s, nowhere near who it's after, not climbing:
    // sent to the middle of its floor, then its hunt as before. One stood in the kitchen, beta 1.1, the user.)
    if ( dw_in_house( z.origin ) && !is_true( z.is_traversing ) && !( isdefined( z.favoriteenemy ) && distance( z.origin, z.favoriteenemy.origin ) < 150 ) )
    {
        if ( !isdefined( z.dw_still ) || distance( z.origin, z.dw_still ) > 30 )
        {
            z.dw_still = z.origin;
            z.dw_still_at = gettime();
        }
        else if ( gettime() - z.dw_still_at > 4000 )
        {
            z.dw_still_at = gettime();

            if ( z.origin[2] > 40 )
                z setgoalpos( ( -800, 520, 80 ) );
            else
                z setgoalpos( ( -730, 480, -55 ) );

            return;
        }
    }
    else
        z.dw_still = undefined;

    for ( w = 0; w < level.dw_open_walls.size; w++ )
    {
        wall = level.dw_open_walls[w];

        if ( isdefined( wall[2] ) && abs( z.origin[2] - wall[0][2] ) < 60 && distance2d( z.origin, ( wall[0] + wall[1] ) * 0.5 ) < 60 )
        {
            near = wall[2];
            near_wall = wall;
        }
    }

    if ( !isdefined( near ) || !dw_in_house( z.origin ) || isdefined( z.favoriteenemy ) && distance( z.origin, z.favoriteenemy.origin ) < 120 )
    {
        z.dw_push = undefined;
        return;
    }

    // (Hardly moved from where it was a second and a half ago, not how fast it says it's going: one running
    // on the spot into the doorway's collision says 110, and so never counted, the user, v1.192: the
    // kitchen door, with them upstairs.)
    if ( !isdefined( z.dw_push ) || distance2d( z.origin, z.dw_push_at ) > 16 )
    {
        z.dw_push = gettime();
        z.dw_push_at = z.origin;
        return;
    }

    // (2026-11-21, the user: one still pushing at the doorway after a second and a half just vaults out
    // over that barrier, Default and House Only. Sent back into the house, they kept coming back to it.)
    if ( gettime() - z.dw_push > 1500 )
    {
        z.dw_push = undefined;
        z thread dw_force_out( near_wall );
    }
}

// Green House: a zombie in the house stuck pushing at a barrier doorway vaults out over it (whatever the
// one-way rule), from the doorway's middle, as far in as it stands.
dw_force_out( wall )
{
    self endon( "death" );
    a = ( wall[0][0], wall[0][1], 0 );
    b = ( wall[1][0], wall[1][1], 0 );
    len = distance( a, b );

    if ( len < 1 || is_true( self.dw_vaulting ) )
        return;

    dir = vectornormalize( b - a );
    out = ( 0 - dir[1], dir[0], 0 );

    if ( vectordot( ( wall[2][0], wall[2][1], 0 ) - a, out ) > 0 )
        out = out * -1;

    from = vectordot( ( self.origin[0], self.origin[1], 0 ) - a, out );

    if ( from > -10 )
        from = -10;

    self.dw_vault_spot = ( wall[0][0], wall[0][1], self.origin[2] ) + dir * ( len / 2 ) + out * from;
    self.dw_force_out = 1;
    self.dw_way = undefined;
    self.dw_balc = 0;
    self dw_vault( out );
    self.dw_force_out = undefined;
}

// Green House Default: the way out the front for upstairs zombies (dw_vault_goal). The spot inside the
// upstairs front window (players climb out there) and the balcony's south end where players jump down,
// worked out once (floors by trace).
dw_front_spots()
{
    if ( isdefined( level.dw_front_in ) )
        return;

    // (The window's middle in the house's east wall, (-505,297); out = east, square to the wall.)
    out = ( 0.957, -0.29, 0 );
    level.dw_front_out_yaw = vectortoangles( out )[1];
    level.dw_front_in = dw_floor_at( ( -505, 297, 0 ) - out * 28, 130 );
    // (The balcony's middle out from the window: it's only about 50 from the window to its fence, so the
    // vault out lands here, dw_front_take.)
    level.dw_front_land = dw_floor_at( ( -505, 297, 0 ) + out * 24, 120 );
    // (The balcony's south end, between the house and its east fence, facing south along the house.)
    level.dw_front_jump = dw_floor_at( ( -505, 245, 0 ), 120 );
    level.dw_front_jump_yaw = 253;
}

// The floor under a spot, looked for from z down (or the spot at z if nothing's found).
dw_floor_at( p, z )
{
    down = bullettrace( ( p[0], p[1], z ), ( p[0], p[1], z - 250 ), 0, undefined );

    if ( down["fraction"] < 1 )
        return down["position"];

    return ( p[0], p[1], z );
}

// On the green house's front balcony (east of the house, up at its floor).
dw_on_front_balcony( p )
{
    return !dw_in_house( p ) && p[2] > 50 && p[2] < 130 && p[0] > -570 && p[0] < -400 && p[1] > 190 && p[1] < 440;
}

// Someone a zombie upstairs should go out the front for: on the ground outside, on the driveway's side
// (nearer the balcony's jump than the garage's side of the hole; in the garage, the hole's quicker).
dw_front_wanted( enemy )
{
    if ( !isdefined( enemy ) || !isplayer( enemy ) || !is_player_valid( enemy ) || enemy.origin[2] > 40 || dw_in_house( enemy.origin ) )
        return 0;

    return distance2d( enemy.origin, ( -520, 170, 0 ) ) < distance2d( enemy.origin, ( -924, 298, 0 ) ) + 100;
}

// Where a zombie upstairs (or out on the front balcony) goes for that, or undefined.
dw_front_goal( z, enemy )
{
    if ( is_true( z.is_traversing ) )
        return undefined;

    dw_front_spots();

    // (Out on the balcony after anyone on the ground outside, wherever they are: only ever down at its
    // south end, where players jump. Some took the map's own jumps off the rest of it, out of the area,
    // 2026-11-21, the user.)
    if ( dw_on_front_balcony( z.origin ) && isdefined( enemy ) && isplayer( enemy ) && enemy.origin[2] < 40 && !dw_in_house( enemy.origin ) )
    {
        if ( !is_true( z.dw_front_busy ) && distance2d( z.origin, level.dw_front_jump ) < 30 )
            z thread dw_front_jump();

        return level.dw_front_jump;
    }

    if ( !dw_in_house( z.origin ) || z.origin[2] < 40 || !dw_front_wanted( enemy ) )
        return undefined;

    z dw_front_take();

    if ( !is_true( z.dw_front_busy ) && distance2d( z.origin, level.dw_front_start ) < 36 )
        z thread dw_front_climb();

    return level.dw_front_start;
}

// The window's vault: the barrier vault take that carries shortest, started that far back from the
// balcony's middle so it lands there (the barriers' own take carries furthest: off the balcony and down
// onto the cul-de-sac, 2026-11-21, the user). Worked out once.
dw_front_take()
{
    if ( isdefined( level.dw_front_start ) )
        return;

    level.dw_front_take = 0;
    carry = 60;
    best = undefined;

    for ( i = 0; i < 5; i++ )
    {
        a = self getanimfromasd( "zm_traverse_barrier", i );

        if ( !isdefined( a ) )
            continue;

        d = getmovedelta( a, 0, 1 );

        if ( d[0] > 20 && ( !isdefined( best ) || d[0] < best ) )
        {
            best = d[0];
            level.dw_front_take = i;
        }
    }

    if ( isdefined( best ) )
        carry = best;

    out = anglestoforward( ( 0, level.dw_front_out_yaw, 0 ) );
    level.dw_front_start = ( level.dw_front_land[0], level.dw_front_land[1], level.dw_front_in[2] ) - out * carry;
}

// Out through the upstairs front window onto the balcony: the barrier vault, from the window's inside.
dw_front_climb()
{
    self endon( "death" );
    self.dw_front_busy = 1;
    self.dw_vault_spot = level.dw_front_start;
    self.dw_front_take = level.dw_front_take;
    self.dw_force_out = 1;
    self dw_vault( anglestoforward( ( 0, level.dw_front_out_yaw, 0 ) ) );
    self.dw_front_take = undefined;
    self.dw_force_out = undefined;
    self.dw_front_busy = undefined;
}

// Just out the front window onto the balcony: walked straight to its south end and jumped down there,
// not left to the game (it took them back in through the window, 2026-11-21, the user).
dw_front_walk()
{
    self endon( "death" );

    for ( i = 0; i < 40 && dw_on_front_balcony( self.origin ); i++ )
    {
        if ( distance2d( self.origin, level.dw_front_jump ) < 30 )
        {
            self dw_front_jump();
            return;
        }

        self setgoalpos( level.dw_front_jump );
        wait 0.1;
    }
}

// Off the balcony's south end down to the driveway: the game's jump down nearest the drop's height.
dw_front_jump()
{
    self endon( "death" );
    self.dw_front_busy = 1;
    self.dw_vaulting = 1;
    crawl = !is_true( self.has_legs );
    heights = array( 127, 96, 190 );
    state = "zm_traverse";

    if ( crawl )
        state = "zm_traverse_crawl";

    idx = -1;

    for ( i = 0; i < heights.size && !( isdefined( idx ) && idx >= 0 ); i++ )
    {
        alias = "jump_down_" + heights[i];

        if ( crawl )
            alias = alias + "_crawl";

        idx = self getanimsubstatefromasd( state, alias );
    }

    self.is_traversing = 1;
    self notify( "zombie_start_traverse" );
    self traversemode( "nogravity" );
    self traversemode( "noclip" );

    if ( isdefined( idx ) && idx >= 0 )
    {
        self animscripted( level.dw_front_jump, ( 0, level.dw_front_jump_yaw, 0 ), state, idx );
        self maps\mp\animscripts\zm_shared::donotetracks( "traverse_anim" );
    }
    else
        self forceteleport( level.dw_front_jump + anglestoforward( ( 0, level.dw_front_jump_yaw, 0 ) ) * 60 );

    self traversemode( "gravity" );
    self.is_traversing = 0;
    self notify( "zombie_end_traverse" );
    self maps\mp\animscripts\zm_run::needsupdate();
    wait 1;
    self.dw_vaulting = 0;
    self.dw_front_busy = undefined;
}

// In the green house (between its four walls, on either floor), not out on the balcony or the lawn.
dw_in_house( p )
{
    walls = array( array( ( -486, 411, 0 ), ( 0.956, -0.292, 0 ) ), array( ( -990, 669, 0 ), ( -0.956, 0.292, 0 ) ), array( ( -901, 743, 0 ), ( 0.3, 0.954, 0 ) ), array( ( -905, 336, 0 ), ( -0.3, -0.954, 0 ) ) );

    for ( i = 0; i < 4; i++ )
    {
        if ( vectordot( ( p[0], p[1], 0 ) - walls[i][0], walls[i][1] ) > 0 )
            return 0;
    }

    return 1;
}

// The climb this zombie is starting: the game's own answer, unless that's far from the zombie (Nuketown's
// crawl out under the garage door named the garage hole's climb, so the crawl was played facing the hole's
// way and the zombie crawled back into the garage, v1.2): then the nearest climb's start by it.
fr_neg_start()
{
    start = self getnegotiationstartnode();

    if ( isdefined( start ) && distance2d( start.origin, self.origin ) < 64 )
        return start;

    nodes = getanynodearray( self.origin, 64 );
    best = undefined;

    for ( i = 0; i < nodes.size; i++ )
    {
        if ( isdefined( nodes[i].animscript ) && isdefined( nodes[i].target ) && ( !isdefined( best ) || distance( nodes[i].origin, self.origin ) < distance( best.origin, self.origin ) ) )
            best = nodes[i];
    }

    if ( isdefined( best ) )
        return best;

    return start;
}

// A zombie starting the map's climb in through the garage's hole (House Only): torn boards first, then in
// as through any window (its own climb isn't played).
dw_hole_climb()
{
    if ( !isdefined( level.dw_hole_bar ) )
        return 0;

    start = self fr_neg_start();

    if ( !isdefined( start ) || distance( start.origin, ( -924, 298, -56 ) ) > 24 )
        return 0;

    // (And the zombie itself at the hole: crawling out under the garage door, the game named the hole's
    // climb as the one started, so the roof's zombies (way 3) were taken in through the hole instead, every
    // one, in co-op (measured, v1.2, the user: "they get stuck at the garage door").)
    if ( distance2d( self.origin, ( -924, 298, 0 ) ) > 64 )
        return 0;

    if ( !is_true( self.dw_hole ) )
    {
        self.dw_hole_tried = 1;
        self thread dw_hole_in();
    }

    return 1;
}

dw_hole_in()
{
    self endon( "death" );
    self.dw_hole = 1;
    self notify( "stop_find_flesh" );
    self notify( "zombie_acquire_enemy" );
    self setgoalpos( self.origin );
    self.gr_tear_spot = undefined;
    self.ignoreall = 1;
    self gr_tear_window_boards( level.dw_hole_bar );
    self.ignoreall = 0;

    if ( !self gr_bar_enter( level.dw_hole_bar, self.gr_tear_spot ) )
        self thread maps\mp\zombies\_zm_ai_basic::find_flesh();

    self.dw_hole = undefined;
}

// The middle of the player spawns (or level.dw_middle_at, where a room keeps it).
dw_spawns_middle()
{
    if ( isdefined( level.dw_middle_at ) )
        return level.dw_middle_at;

    middle = ( 0, 0, 0 );
    keys = getarraykeys( level.pc_spawn_origins );

    for ( i = 0; i < keys.size; i++ )
        middle = middle + level.pc_spawn_origins[keys[i]];

    if ( keys.size )
        middle = ( middle[0] / keys.size, middle[1] / keys.size, middle[2] / keys.size );

    return middle;
}

// Zombies coming over the walls in level.dw_open_walls (wall 2) vault them like a fence: the game's own
// low-hurdle vault (mantle over 40), lined up straight across the wall, when one gets to it from the far
// side. (Only ones with legs; crawlers crawl over.)
dw_vault_watch()
{
    level endon( "end_game" );
    flag_wait( "start_zombie_round_logic" );

    for ( i = 0; i < 100 && is_true( level.dw_win ) && level.dw_open_walls.size < 2; i++ )
        wait 0.1;

    if ( level.fr_setup_mode || level.dw_open_walls.size == 0 )
        return;

    if ( is_true( level.dw_vault_centre ) )
    {
        level.dw_old_location_func = level.enemy_location_override_func;
        level.enemy_location_override_func = ::dw_vault_goal;
    }

    for ( ;; )
    {
        wait 0.05;
        zombies = getaiarray( level.zombie_team );

        for ( i = 0; i < zombies.size; i++ )
        {
            z = zombies[i];

            if ( !isdefined( z ) || !isalive( z ) || !fr_is_normal_zombie( z ) || is_true( z.dw_vaulting ) || is_true( z.is_traversing ) || is_true( z.in_the_ground ) )
                continue;

            if ( is_true( level.dw_vault_centre ) )
                dw_lining_up( z );  // (its goal radius back once it's not being lined up)

            if ( is_true( level.dw_win ) && level.fr_mapkey == "nuked" )
                dw_door_unstick( z );

            for ( w = 0; w < level.dw_open_walls.size; w++ )
            {
                if ( dw_not_its_way( z, level.dw_open_walls[w] ) )
                    continue;

                across = dw_vault_across( z, level.dw_open_walls[w] );

                if ( isdefined( across ) )
                {
                    // (The Garage's front door: in from outside with its barricade's boards up, they're
                    // torn off first: gr_front_bar_tear.)
                    bar = gr_bar_for( z );

                    // (Boards up or not: with none it still takes one of the window's spots and climbs
                    // in from there, as at the game's own windows.)
                    // (Green House: only at the barrier's own floor. One on the ground under the balcony
                    // was sent to tear its boards and popped up onto it, beta 1.1.)
                    if ( level.fr_mapkey == "nuked" && isdefined( bar ) && abs( z.origin[2] - bar.inside[2] ) > 40 )
                        break;

                    if ( isdefined( bar ) && vectordot( z.origin - bar.inside, bar.out ) > 0 )
                        z thread gr_front_bar_tear( across );
                    else
                        z thread dw_vault( across );

                    break;
                }
            }
        }
    }
}

// The way across a wall for a zombie about to go over it (from the far side from the player spawns,
// within 30 of it, along it, and moving toward it), or undefined.
dw_vault_across( z, wall )
{
    a = ( wall[0][0], wall[0][1], 0 );
    b = ( wall[1][0], wall[1][1], 0 );
    len = distance( a, b );

    if ( len < 1 || abs( z.origin[2] - wall[0][2] ) > 60 )
        return undefined;

    dir = vectornormalize( b - a );
    out = ( 0 - dir[1], dir[0], 0 );

    // out points away from the room (from the wall's own inside point, if it has one).
    m = level.dw_middle;

    if ( isdefined( wall[2] ) )
        m = wall[2];

    if ( vectordot( ( m[0], m[1], 0 ) - a, out ) > 0 )
        out = out * -1;

    rel = ( z.origin[0], z.origin[1], 0 ) - a;
    along = vectordot( rel, dir );
    from_wall = vectordot( rel, out );

    // (How far out it starts: level.dw_vault_from, or 30. Further out, it lands less far in.)
    reach = 30;

    if ( isdefined( level.dw_vault_from ) )
        reach = level.dw_vault_from;

    if ( along < -8 || along > len + 8 || abs( from_wall ) < 4 || abs( from_wall ) > reach )
        return undefined;

    // In from outside, or (with nobody to chase, a player down) out from inside.
    v = z getvelocity();
    toward = vectordot( ( v[0], v[1], 0 ), out );

    // (Four barriers: one up against the doorway's solid panel can't be moving toward it, and would run
    // on the spot for good, as ones that had vaulted out did. Close to it and hardly moving counts.)
    pressed = ( is_true( level.dn_four ) || isdefined( level.gr_lobby_bar ) || is_true( level.dw_win ) ) && from_wall > 0 && from_wall < 35 && length( ( v[0], v[1], 0 ) ) < 40;

    if ( !pressed && ( ( from_wall > 0 && toward > -20 ) || ( from_wall < 0 && toward < 20 ) ) )
        return undefined;

    // (One inside only goes out for something out there, not just for running past the wall: dw_wants_out.
    // The Garage's front door, a barricade, is one way: never out.)
    // (The Diner's door barriers too, 2026-11-17: with you down they vaulted out over the boards, and
    // one outside couldn't get back in.)
    if ( from_wall < 0 && ( is_true( level.dw_no_vault_out ) || is_true( level.dn_four ) || !dw_wants_out( z, a, out ) ) )
        return undefined;

    // (Both ways alike, the Church's Double Side, v1.191: in too only for something in there.)
    if ( from_wall > 0 && is_true( level.dw_both_ways ) && !dw_wants_out( z, a, out * -1 ) )
        return undefined;

    // (Walking to the middle first, if it's being lined up (dw_vault_goal): only from there.)
    if ( is_true( level.dw_vault_centre ) && dw_lining_up( z ) && abs( along - len / 2 ) > 10 )
        return undefined;

    // It vaults from the middle of the wall (as far out as it is), so it doesn't clip the sides.
    z.dw_vault_spot = ( wall[0][0], wall[0][1], z.origin[2] ) + dir * ( len / 2 ) + out * from_wall;

    if ( from_wall < 0 )
        return out;

    return out * -1;
}

// Has a zombie inside a wall in level.dw_open_walls (a: its first end, out: away from the room) got a
// reason to go out over it? What it's after (a point of interest, or the player it's chasing) is out
// past the wall's line, or nobody's left inside to chase (all down). Otherwise it stays in, however it
// runs past the wall.
dw_wants_out( z, a, out )
{
    if ( !is_true( z.ignore_enemyoverride ) && isdefined( z.enemyoverride ) && isdefined( z.enemyoverride[1] ) )
        return vectordot( ( z.enemyoverride[0][0], z.enemyoverride[0][1], 0 ) - a, out ) > 0;

    if ( isdefined( z.favoriteenemy ) && is_player_valid( z.favoriteenemy ) )
        return vectordot( ( z.favoriteenemy.origin[0], z.favoriteenemy.origin[1], 0 ) - a, out ) > 0;

    players = get_players();

    for ( i = 0; i < players.size; i++ )
    {
        if ( is_player_valid( players[i] ) && vectordot( ( players[i].origin[0], players[i].origin[1], 0 ) - a, out ) < 0 )
            return 0;
    }

    return 1;
}

// Zombies' goal (level.enemy_location_override_func, the map's own one passed on): one just outside a
// wall in level.dw_open_walls walks to a spot straight out from its middle, then straight in through
// it, so it comes to the vault lined up (dw_vault_lineup).
dw_vault_goal( zombie, enemy )
{
    goal = enemy.origin;

    if ( isdefined( level.dw_old_location_func ) )
        goal = zombie [[ level.dw_old_location_func ]]( zombie, enemy );

    // (Green House: one in the house on the other floor from who it's after takes the house's own stairs
    // (up the north wall, from the front end). Left to the game, those at the kitchen end went for the
    // kitchen door (out to the back stairs and the balcony) and stood there, or back out through the
    // garage's hole, a cut climb, and were sent again: gone till you came down, beta 1.1, the user.)
    // (Ahead of the vault's own check: one just in over a barrier asks here as it lands, and kept the way
    // out it got then for seconds, pushing at the doorway.)
    // (Default, 2026-11-21, the user: upstairs after someone who's jumped down into the driveway off the
    // front balcony, out the way they went: the upstairs front window, the balcony, the jump at its south
    // end (dw_front_goal). Not back down through the house and the garage.)
    if ( isdefined( zombie ) && level.fr_zone == 0 && is_true( level.dw_win ) && level.fr_mapkey == "nuked" && fr_is_normal_zombie( zombie ) && !is_true( zombie.dw_vaulting ) )
    {
        front = dw_front_goal( zombie, enemy );

        if ( isdefined( front ) )
            return front;
    }

    if ( isdefined( zombie ) && is_true( level.dw_win ) && level.fr_mapkey == "nuked" && dw_in_house( zombie.origin ) && ( zombie.origin[2] > 40 ) != ( enemy.origin[2] > 40 ) )
    {
        if ( enemy.origin[2] > 40 )
        {
            if ( zombie.origin[2] < -30 && distance2d( zombie.origin, ( -615, 580, 0 ) ) > 40 )
                return ( -615, 580, -55 );

            return ( -800, 615, 80 );
        }

        if ( zombie.origin[2] > 70 && distance2d( zombie.origin, ( -800, 615, 0 ) ) > 40 )
            return ( -800, 615, 80 );

        return ( -615, 580, -55 );
    }

    if ( !isdefined( zombie ) || is_true( zombie.dw_vaulting ) || !fr_is_normal_zombie( zombie ) )
        return goal;

    for ( w = 0; w < level.dw_open_walls.size; w++ )
    {
        if ( dw_not_its_way( zombie, level.dw_open_walls[w] ) )
            continue;

        spot = dw_vault_lineup( zombie, level.dw_open_walls[w] );

        if ( isdefined( spot ) )
        {
            if ( !isdefined( zombie.dw_old_radius ) )
                zombie.dw_old_radius = zombie.goalradius;

            zombie.goalradius = 8;
            zombie.dw_lineup_time = gettime();
            return spot;
        }
    }

    if ( isdefined( zombie.dw_old_radius ) )
    {
        zombie.goalradius = zombie.dw_old_radius;
        zombie.dw_old_radius = undefined;
    }

    hub = dn_hub_goal( zombie, enemy );

    if ( isdefined( hub ) )
        return hub;

    if ( is_true( level.dn_four ) )
    {
        detour = dn_four_detour( zombie, enemy );

        if ( isdefined( detour ) )
            return detour;
    }

    // (Green House, House Only: each zombie to its way in (dw_spawn_mix) until it's in the house.)
    if ( isdefined( level.dw_ways ) && !is_true( zombie.dw_hole ) && !dw_in_house( zombie.origin ) )
    {
        // (0 kitchen door, 1 balcony door, 2 garage's hole: the garage's zombies to its hole, the
        // backyard's to the balcony for the upstairs share, the kitchen door for the rest: dw_spawn_mix.)
        if ( !isdefined( zombie.dw_way ) )
        {
            d = dw_down_share();
            zombie.dw_way = 0;

            if ( isdefined( zombie.spawn_point ) && distance2d( zombie.spawn_point.origin, ( -955, 130, 0 ) ) < 40 )
            {
                zombie.dw_way = 2;

                // (Solo upstairs: over the garage's roof and in at the hole over it (the map's jump down
                // into the upstairs, cut for everyone else: dw_climb_cut), 2026-11-22, the user.)
                if ( get_players().size == 1 && d == 0 )
                    zombie.dw_way = 3;

                // (Co-op: the same share at each way in, wherever the players are: of the garage's zombies,
                // half to the roof's drop-in upstairs, half to its hole (the user, v1.192: the four even;
                // 2026-11-22 had the roof's a bit less, 7 in 17).)
                if ( get_players().size > 1 )
                {
                    zombie.dw_way = 2;

                    if ( randomint( 2 ) == 0 )
                        zombie.dw_way = 3;
                }
            }
            else if ( get_players().size > 1 )
                zombie.dw_way = randomint( 2 );  // (co-op: the backyard's half, kitchen door or balcony door)
            else if ( randomfloat( 1 ) < ( 1 - d ) / ( 1 - d + d / 2 ) )
                zombie.dw_way = 1;
        }

        // (The garage's zombies over the garage's roof first, the way the map has into the garage: left
        // to the game, some went round by the balcony and the kitchen door and took one of those, beta
        // 1.1, the user: each zombie sticks to the way in it got as it spawned.)
        // (Strayed north of the garage after all (the climb busy with another, the game sent it round by
        // the balcony): back up onto the roof.)
        if ( zombie.dw_way == 2 && zombie.origin[1] > 360 )
            zombie.dw_roof = 0;

        // (Way 3: out of the garage and up the climb by its door onto its roof, along the roof to the
        // ridge over the hole, then the jump down into the upstairs.)
        if ( zombie.dw_way == 3 )
        {
            if ( zombie.origin[2] > 140 && distance2d( zombie.origin, ( -901.57, 309.39, 0 ) ) < 40 )
                return ( -876, 375, 88 );

            if ( zombie.origin[2] > 40 && zombie.origin[1] < 360 )
                return ( -901.57, 309.39, 160.125 );

            return ( -776.47, 106.43, 102.7 );
        }

        if ( zombie.dw_way == 2 && !is_true( zombie.dw_roof ) )
        {
            // (Up on its roof, where the map's climb lands: sent only near the climb's foot, some still
            // went round.)
            // (Up on the garage's roof itself, south of the house: up on the balcony isn't it. Taken for it,
            // one went for the hole, jumped down off the balcony, was sent back for the roof and jumped
            // back up onto the balcony, again and again, then ran round to the garage, the user, beta 1.1.)
            if ( zombie.origin[2] > 40 && zombie.origin[1] < 360 || distance2d( zombie.origin, level.dw_ways[2] ) < 200 )
                zombie.dw_roof = 1;
            else if ( zombie.origin[2] < 0 && distance2d( zombie.origin, ( -1045, 206, 0 ) ) > 60 )
                return ( -1045, 206, -34 );  // (the foot of the roof's climb first: sent for the roof itself, some went up onto the balcony on the way)
            else
                return ( -1000, 192, 95 );
        }

        // (At the garage hole: straight onto its boards. Let go to chase a player upstairs from there,
        // some headed back up for the roof's hole.)
        if ( zombie.dw_way == 2 && !isdefined( zombie.dw_hole_tried ) && zombie.origin[2] < -30 && distance2d( zombie.origin, level.dw_ways[2] ) < 45 )
        {
            zombie.dw_hole_tried = 1;
            zombie thread dw_hole_in();
        }

        // (The balcony: six on it at most, by its door. More didn't fit and were shoved off its edge, and
        // waited down there till a spot came free, then popped back up, the user, beta 1.1. The rest wait
        // in the yard under it, by its climb, till there's room.)
        // (Only ones on the ground (on the stairs up, they go on up); one already waiting there goes once
        // fewer than four are up, so it doesn't run up and down the stairs as the count goes 5, 6, 5.)
        if ( zombie.dw_way == 1 && zombie.origin[2] < -30 && dw_balc_crowd( zombie ) >= 6 - 2 * ( distance2d( zombie.origin, ( -1110, 795, 0 ) ) < 80 ) )
        {
            zombie.lastchunk_destroy_time = gettime();  // (waiting there isn't stuck: no failsafe)
            return ( -1110, 795, -52 );
        }

        if ( !isdefined( zombie.dw_hole_tried ) )
            return level.dw_ways[zombie.dw_way];
    }

    // (Green House, Default: the backyard spawn's zombies, half up onto the back balcony for its door, half
    // to the kitchen door, 2026-11-21, the user: each barrier an even share. The driveway's hunt as ever.)
    if ( isdefined( level.dw_balc_bar ) )
    {
        if ( !isdefined( zombie.dw_balc ) )
        {
            zombie.dw_balc = 0;

            if ( level.fr_zone == 0 && isdefined( zombie.spawn_point ) && isdefined( level.dw_yard_spot ) && zombie.spawn_point == level.dw_yard_spot )
                zombie.dw_balc = 1 + randomint( 2 );  // (1 the balcony's door, 2 the kitchen door)
        }

        if ( zombie.dw_balc == 1 && zombie.origin[2] > 60 )
            zombie.dw_balc = 0;

        if ( zombie.dw_balc == 1 )
            return level.dw_balc_bar.inside + level.dw_balc_bar.out * 70;

        if ( zombie.dw_balc == 2 && isdefined( level.dw_back_bar ) )
        {
            door = level.dw_back_bar.inside + level.dw_back_bar.out * 70;

            if ( dw_in_house( zombie.origin ) || distance2d( zombie.origin, door ) < 60 )
                zombie.dw_balc = 0;
            else
                return door;
        }
    }

    return goal;
}

// How many zombies are out on the balcony by its door (House Only), not counting this one.
dw_balc_crowd( zombie )
{
    n = 0;
    zs = getaiarray( level.zombie_team );

    for ( i = 0; i < zs.size; i++ )
    {
        if ( zs[i] != zombie && isalive( zs[i] ) && abs( zs[i].origin[2] - level.dw_ways[1][2] ) < 40 && !dw_in_house( zs[i].origin ) && distance2d( zs[i].origin, level.dw_ways[1] ) < 260 )
            n++;
    }

    return n;
}

// Is a zombie being lined up with a wall's middle (dw_vault_goal gave it a spot in the last second)?
// (When nobody can be chased, a player down, it isn't: its own goal radius back.)
dw_lining_up( z )
{
    if ( isdefined( z.dw_lineup_time ) && gettime() - z.dw_lineup_time < 1000 )
        return 1;

    if ( isdefined( z.dw_old_radius ) )
    {
        z.goalradius = z.dw_old_radius;
        z.dw_old_radius = undefined;
    }

    return 0;
}

// Where a zombie near a wall's outside (within 150 out, and 150 to either side of its middle) heads
// for: a spot straight out from the middle, beyond where it starts the vault, until it's lined up
// with the middle; then a spot straight in past it. Undefined if it's not near.
dw_vault_lineup( z, wall )
{
    a = ( wall[0][0], wall[0][1], 0 );
    b = ( wall[1][0], wall[1][1], 0 );
    len = distance( a, b );

    if ( len < 1 || abs( z.origin[2] - wall[0][2] ) > 60 )
        return undefined;

    dir = vectornormalize( b - a );
    out = ( 0 - dir[1], dir[0], 0 );

    m = level.dw_middle;

    if ( isdefined( wall[2] ) )
        m = wall[2];

    if ( vectordot( ( m[0], m[1], 0 ) - a, out ) > 0 )
        out = out * -1;

    mid = a + dir * ( len / 2 );
    rel = ( z.origin[0], z.origin[1], 0 ) - mid;
    side = vectordot( rel, dir );
    from_wall = vectordot( rel, out );

    if ( from_wall < 4 || from_wall > 150 || abs( side ) > 150 )
        return undefined;

    if ( is_true( level.dw_both_ways ) && !dw_wants_out( z, a, out * -1 ) )
        return undefined;

    reach = 30;

    if ( isdefined( level.dw_vault_from ) )
        reach = level.dw_vault_from;

    spot = mid + out * ( reach + 16 );

    if ( abs( side ) <= 8 )
        spot = mid - out * 48;

    return ( spot[0], spot[1], wall[0][2] );
}

// Which of the fence vault's takes (zm_traverse_barrier: Nuketown's are v1, v2 walking, v5 running, v6,
// v7 sprinting) every zombie uses: the one whose zombie ends furthest forward, measured from the takes
// themselves the first time (or "set dw_vault_take 0-4" in the console to pick one).
dw_vault_take()
{
    forced = getdvar( "dw_vault_take" );

    if ( forced != "" )
        return int( forced );

    if ( isdefined( level.dw_vault_best_take ) )
        return level.dw_vault_best_take;

    best = 0;
    best_d = undefined;

    for ( i = 0; i < 5; i++ )
    {
        a = self getanimfromasd( "zm_traverse_barrier", i );

        if ( !isdefined( a ) )
            continue;

        d = getmovedelta( a, 0, 1 );

        if ( !isdefined( best_d ) || d[0] > best_d )
        {
            best = i;
            best_d = d[0];
        }
    }

    level.dw_vault_best_take = best;
    return best;
}

dw_vault( across )
{
    self endon( "death" );
    self.dn_four_done = 1;  // (Four barriers: on its way in, whichever entrance it was sent to)

    // (The Garage's front door: coming in with boards up on its barricade - put back meanwhile, or up
    // before it was caught - they're torn off first.)
    bar = gr_bar_for( self );

    if ( !is_true( self.dw_force_out ) && isdefined( bar ) && !is_true( self.gr_front_tearing ) && gr_bar_boards_up( bar ) > 0 && vectordot( self.origin - bar.inside, bar.out ) > 0 )
    {
        self thread gr_front_bar_tear( across );
        return;
    }

    // One way (level.dw_no_vault_out): never a vault that heads out of the room, or from inside it.
    if ( !is_true( self.dw_force_out ) && is_true( level.dw_no_vault_out ) && isdefined( level.dw_middle ) && level.dw_open_walls.size > 0 )
    {
        w = level.dw_open_walls[0];
        wmid = ( ( w[0][0] + w[1][0] ) * 0.5, ( w[0][1] + w[1][1] ) * 0.5, 0 );
        flat = ( across[0], across[1], 0 );

        if ( vectordot( ( level.dw_middle[0], level.dw_middle[1], 0 ) - wmid, flat ) <= 0 || vectordot( ( self.origin[0], self.origin[1], 0 ) - wmid, flat ) > 0 )
            return;
    }

    self.dw_vaulting = 1;

    state = "zm_traverse_barrier";
    alias = "barrier_sprint";

    if ( !is_true( self.has_legs ) )
    {
        state = "zm_traverse_barrier_crawl";
        alias = "barrier_crawl";
    }
    else if ( self.zombie_move_speed == "walk" )
        alias = "barrier_walk";
    else if ( self.zombie_move_speed == "run" )
        alias = "barrier_run";

    facing = vectortoangles( across );
    start = self.origin;

    if ( isdefined( self.dw_vault_spot ) )
        start = self.dw_vault_spot;

    // level.dw_vault_one: every zombie with legs vaults with the one take (dw_vault_take: the one that
    // carries it furthest in, so there's room to get behind it).
    take = undefined;

    if ( is_true( level.dw_vault_one ) && is_true( self.has_legs ) )
        take = self dw_vault_take();

    if ( isdefined( self.dw_front_take ) && is_true( self.has_legs ) )
        take = self.dw_front_take;  // (the green house's front window: its own, dw_front_take)

    self.is_traversing = 1;
    self notify( "zombie_start_traverse" );
    self traversemode( "nogravity" );
    self traversemode( "noclip" );

    was = self.origin;

    if ( isdefined( take ) )
        self animscripted( start, ( 0, facing[1], 0 ), state, take );
    else
        self animscripted( start, ( 0, facing[1], 0 ), state, alias );
    self maps\mp\animscripts\zm_shared::donotetracks( "traverse_anim" );

    // (Out the green house's front window and not on the balcony, inside its east fence (the box alone let
    // ones past the fence through, still up at the balcony's height mid-vault): put on it, never off its
    // edge. Then straight on to the jump, dw_front_walk.)
    if ( isdefined( self.dw_front_take ) && ( !dw_on_front_balcony( self.origin ) || 177 * ( self.origin[0] + 421 ) - 60 * ( self.origin[1] - 400 ) > -1500 ) )
        self forceteleport( level.dw_front_land );

    self traversemode( "gravity" );
    self.is_traversing = 0;
    self notify( "zombie_end_traverse" );
    self maps\mp\animscripts\zm_run::needsupdate();

    // (Green House: in over a barricade's doorway (the kitchen door, the balcony's), on in clear of its
    // collision (gr_bar_clear_in): the take that lands furthest in stops 19 in, right against it, and left
    // them running on the spot back out the way they came while you were upstairs, the user, v1.192:
    // measured 2 in 6 trips upstairs, always at that spot.)
    if ( is_true( level.dw_win ) && level.fr_mapkey == "nuked" && !is_true( self.dw_force_out ) )
    {
        in_bar = gr_bar_for( self );

        if ( isdefined( in_bar ) && isdefined( in_bar.out ) && isdefined( in_bar.inside ) && distance2d( self.origin, in_bar.inside ) < 80 && vectordot( was - in_bar.inside, in_bar.out ) > 0 && vectordot( self.origin - in_bar.inside, in_bar.out ) < 0 )
            self gr_bar_clear_in( in_bar );
    }

    if ( isdefined( self.dw_front_take ) )
        self thread dw_front_walk();

    // (One that tore the front door's boards first: its hunt back the moment it's landed. Still sent to
    // its spot outside where it tore, it walked straight back out through the sandbags.)
    if ( is_true( self.gr_front_tearing ) )
    {
        self.gr_front_tearing = undefined;
        self setgoalpos( self.origin );
        self thread maps\mp\zombies\_zm_ai_basic::find_flesh();
    }

    // (Then once it's clear, where it's got to: a zombie pulled back out shows here.)
    wait 1;  // (clear of the wall before it can vault again)
    self.dw_vaulting = 0;
}
