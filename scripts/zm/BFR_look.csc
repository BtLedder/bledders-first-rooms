// BFR's client script: each player's Look, in their own game and without a restart.
// BFR.gsc puts the vision set's name in this player's dvar bfr_look ("" for the game's own look).

#include clientscripts\mp\_utility;

main()
{
	level thread bfr_look_watch();
	level thread bfr_wallbuy_watch();
	level thread bfr_wallbuy_show();
}

// The map's client scripts set each area's vision set as the player moves between areas, over this. So
// while a Look is on, it's put back every frame, switching between the two identical files (the same
// vision set again does nothing). Back to "": the game's own for where the player is now, by having the
// game's monitor (fog_vol_to_visionset_monitor) apply it again. The set seen when the Look went on is
// only for a map without that monitor: it's usually the map's base set, not the area's (on the Diner
// that made Vanilla the plain TranZit set, not the Diner's warm one).
bfr_look_watch()
{
	waitforclient( 0 );
	on = "";
	own = undefined;
	b = false;

	for ( ;; )
	{
		wait 0.05;
		want = getdvar( "bfr_look" );

		// Theater: the Look picked in the film's Esc menu (bfrfilmseek.lua) goes over the one the film
		// was played with: "vanilla" for the game's own, else a vision set's name. The main menu
		// clears it, so it's never set in a game.
		theater = getdvar( "bfr_look_theater" );

		if ( theater == "vanilla" )
			want = "";
		else if ( theater != "" )
			want = theater;

		if ( want == "" )
		{
			if ( on != "" )
			{
				if ( isdefined( level._fogvols_inited ) && level._fogvols_inited )
					level._fv2vs_force_instant_transition = 1;
				else if ( isdefined( own ) )
					VisionSetNaked( 0, own, 0 );
			}

			on = "";
			bfr_fog_hold( false );
			continue;
		}

		if ( on == "" )
			own = GetVisionSetNaked( 0 );

		on = want;
		b = !b;

		bfr_fog_hold( want == "bfr_clean_transit" );

		if ( b )
			VisionSetNaked( 0, want + "_b", 0 );
		else
			VisionSetNaked( 0, want, 0 );
	}
}

// TranZit's Diner and Garage on Neutral: the map gives each area its own fog (inside the buildings, the
// backlot, the road), so it changed at every door. Fog bank 2 has no areas: one even haze everywhere,
// so the look is the same inside and out. Held every frame (the bus and the power set banks too); off,
// the map's own bank goes back (the power's, level.current_fog, or 1).
bfr_fog_hold( on )
{
	if ( on )
	{
		setworldfogactivebank( 0, 2 );
		level.bfr_fog_held = 1;
		return;
	}

	if ( !isdefined( level.bfr_fog_held ) )
		return;

	level.bfr_fog_held = undefined;
	bank = 1;

	if ( isdefined( level.current_fog ) )
		bank = level.current_fog;

	setworldfogactivebank( 0, bank );
}

// Wall-buy chalks BFR.gsc has replaced: bfr_wb_hide holds their names (the game's, split by ";"). The
// game draws each player's chalk from level._active_wallbuys, as they connect.
bfr_wallbuy_watch()
{
	waitforclient( 0 );

	for ( ;; )
	{
		wait 0.25;
		text = getdvar( "bfr_wb_hide" );

		if ( text == "" || !isdefined( level._active_wallbuys ) )
			continue;

		names = strtok( text, ";" );

		for ( i = 0; i < names.size; i++ )
		{
			w = level._active_wallbuys[names[i]];

			if ( isdefined( w ) && isdefined( w.fx ) && isdefined( w.fx[0] ) )
			{
				deletefx( 0, w.fx[0] );
				w.fx[0] = undefined;
			}
		}
	}
}

// Wall-buy chalks BFR.gsc adds (bfr_wb_show: "effect name,x,y,z,yaw" each, split by ";"), drawn in this
// player's own game as the game draws its own (wallbuy_player_connect): drawn by the server they had
// no glow round them.
bfr_wallbuy_show()
{
	waitforclient( 0 );
	shown = "";
	fx = [];

	for ( ;; )
	{
		wait 0.25;
		text = getdvar( "bfr_wb_show" );

		if ( text == shown )
			continue;

		for ( i = 0; i < fx.size; i++ )
			deletefx( 0, fx[i] );

		fx = [];
		shown = text;
		list = strtok( text, ";" );

		for ( i = 0; i < list.size; i++ )
		{
			v = strtok( list[i], "," );

			if ( v.size < 5 || !isdefined( level._effect[v[0]] ) )
				continue;

			angles = ( 0, float( v[4] ), 0 );
			fx[fx.size] = playfx( 0, level._effect[v[0]], ( float( v[1] ), float( v[2] ), float( v[3] ) ), anglestoforward( angles ), anglestoup( angles ), 0.1 );
		}
	}
}
