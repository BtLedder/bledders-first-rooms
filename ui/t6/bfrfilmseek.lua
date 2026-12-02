-- Skipping through a film (Theater). Loaded in game by hardwareprofileleftrightselector.lua, as the
-- main menu's Lua isn't there while a film plays.
--
-- The game can't jump forward in a film: it can only go back, and forward again as far as it has played.
-- But it can run a film many times faster (the "timescale" command works while one plays), which crosses
-- an hour in well under a minute. So:
--   The film's Esc menu (Demo_InGame) gets a timeline of the whole film. A click on it closes the menu
--   and runs the film fast to that point, slowing as it gets near, then goes back to normal speed. A
--   point before the one playing: back to the start first, then forward.
--   The mouse only has a pointer in that menu, not while the film plays, so the game's own bar can't be
--   clicked.
-- Where the film is: the game's clock (Engine.CurrentGameTime, in ms, which carries on from the game the
-- film was recorded in) less what it read when the film's controls were made, at its start.

CoD.BFRSeek = {}
local S = CoD.BFRSeek

S.Width = 560
S.Top = 290
S.Height = 18

-- "07:15" or "1:07:15" in seconds (0 if it isn't one).
S.Seconds = function ( text )
	local total = 0
	local parts = 0
	for part in string.gmatch( tostring( text or "" ), "%d+" ) do
		total = total * 60 + tonumber( part )
		parts = parts + 1
	end
	if parts < 2 then
		return 0
	end
	return total
end

S.Clock = function ( secs )
	secs = math.floor( secs + 0.5 )
	local h = math.floor( secs / 3600 )
	local m = math.floor( (secs - h * 3600) / 60 )
	local s = secs - h * 3600 - m * 60
	if 0 < h then
		return string.format( "%d:%02d:%02d", h, m, s )
	end
	return string.format( "%d:%02d", m, s )
end

S.Duration = function ( controller )
	local ok, text = pcall( UIExpression.GetDemoDuration, controller )
	if not ok then
		return 0
	end
	return S.Seconds( text )
end

S.Position = function ()
	if S.base == nil then
		return 0
	end
	local at = (Engine.CurrentGameTime() - S.base) / 1000
	if at < 0 then
		return 0
	end
	return at
end

S.Finish = function ()
	if S.target ~= nil or S.speed ~= nil then
		Engine.Exec( S.controller or 0, "timescale 1" )
	end
	S.target = nil
	S.speed = nil
	S.wait = nil
	if S.label ~= nil then
		S.label:setAlpha( 0 )
	end
	S.Cover( false )
end

-- A clip: the film can't be cut or jumped forward (tried: BO2's own clip saving and demo_jump do
-- nothing on Plutonium), so the run up to the clip's start happens behind a black "Loading clip"
-- screen, and the clip looks as if it starts right there.
S.Cover = function ( on )
	if S.cover == nil then
		return
	end
	if on then
		S.cover:setAlpha( 1 )
	else
		S.cover:setAlpha( 0 )
	end
	S.coverOn = on
end

-- Run the film to "target" seconds.
S.Start = function ( controller, target )
	S.controller = controller
	S.target = target
	S.speed = nil
	S.stall = 0
	S.last = nil
	S.wait = 0
	-- (The Esc menu pauses the film, and it stays paused when the menu closes: set it going.)
	pcall( function ()
		Dvar.demo_pause:set( false )
	end )
	if target < S.Position() - 1 then
		Engine.Exec( controller, "demo_jumptostart" )
		S.wait = 12
	end
	if S.label ~= nil then
		S.label:setText( "Skipping to " .. S.Clock( target ) )
		S.label:setAlpha( 1 )
	end
end

-- (Every 50 ms while a film plays.) Fast while far off, slower as it nears, so it lands on the point.
S.Tick = function ()
	if S.target == nil then
		return
	end
	if S.wait ~= nil and 0 < S.wait then
		S.wait = S.wait - 1
		return
	end
	local at = S.Position()
	local left = S.target - at
	if left <= 0.3 then
		S.Finish()
		return
	end
	-- (Not moving, say paused or at the film's end: give up after a while.)
	if S.last ~= nil and at == S.last then
		S.stall = S.stall + 1
		if 120 < S.stall then
			S.Finish()
			return
		end
	else
		S.stall = 0
	end
	S.last = at
	local speed = 2
	if 90 < left then
		speed = 150
	elseif 15 < left then
		speed = 30
	elseif 3 < left then
		speed = 8
	end
	if speed ~= S.speed then
		S.speed = speed
		Engine.Exec( S.controller or 0, "timescale " .. speed )
	end
end

-- The film's controls (made once, when the film starts): the clock's starting point, the ticking, and
-- the "Skipping to" line.
S.AddToControls = function ( menu, controller )
	S.controls = menu
	S.montageSaved = nil
	S.montageSavedCount = nil
	pcall( S.AddNameMark, menu, controller )
	local now = Engine.CurrentGameTime()
	if S.base == nil or now < S.base then
		S.base = now
	end
	S.controller = controller
	S.target = nil
	S.speed = nil
	local label = LUI.UIText.new()
	label:setLeftRight( false, false, -300, 300 )
	label:setTopBottom( true, false, 72, 72 + CoD.textSize.Default )
	label:setFont( CoD.fonts.Default )
	label:setAlignment( LUI.Alignment.Center )
	label:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	label:setAlpha( 0 )
	menu:addElement( label )
	S.label = label
	-- (The clips' marks on Theater's bar, under the cover: S.BarMark.)
	local marks = LUI.UIElement.new()
	marks:setLeftRight( true, true, 0, 0 )
	marks:setTopBottom( true, true, 0, 0 )
	menu:addElement( marks )
	S.markHolder = marks
	local cover = LUI.UIElement.new()
	cover:setLeftRight( true, true, -2000, 2000 )
	cover:setTopBottom( true, true, -2000, 2000 )
	cover:setAlpha( 0 )
	local black = LUI.UIImage.new()
	black:setLeftRight( true, true, 0, 0 )
	black:setTopBottom( true, true, 0, 0 )
	black:setRGB( 0, 0, 0 )
	cover:addElement( black )
	local words = LUI.UIText.new()
	words:setLeftRight( false, false, -400, 400 )
	words:setTopBottom( false, false, -CoD.textSize.Default / 2, CoD.textSize.Default / 2 )
	words:setFont( CoD.fonts.Default )
	words:setAlignment( LUI.Alignment.Center )
	words:setRGB( CoD.offWhite.r, CoD.offWhite.g, CoD.offWhite.b )
	words:setAlpha( 0.6 )
	words:setText( "Loading clip..." )
	cover:addElement( words )
	menu:addElement( cover )
	S.cover = cover
	S.coverOn = false
	menu:registerEventHandler( "bfr_seek_tick", function ( self, event )
		S.Tick()
		pcall( S.ClipTick )
	end )
	menu:addElement( LUI.UITimer.new( 50, "bfr_seek_tick", false ) )
	pcall( S.ClipControls, menu, controller )
	pcall( S.AddBarMarks, menu, controller )
end

-- The watched player's name, small at the top in the middle (under the game's NEW WORLD RECORD SET /
-- NEW PERSONAL BEST line), whenever a film plays: in rendered videos
-- and screen recordings too, so a clip can't be passed off as someone else's. (Beside Theater's
-- controls, not on them, so it stays when they're hidden for a render.)
S.WatchedName = function ( controller )
	local name = nil
	pcall( function ()
		name = Engine.GetSpectatingPlayerName( controller )
	end )
	if name == nil or name == "" then
		pcall( function ()
			name = UIExpression.GetClientName( controller, UIExpression.SpectatingClient( controller ) )
		end )
	end
	if type( name ) ~= "string" then
		return ""
	end
	-- (No clan tag: the name itself.)
	name = string.gsub( name, "^%[[^%]]*%]%s*", "" )
	return name
end

S.AddNameMark = function ( menu, controller )
	if S.nameMark ~= nil then
		pcall( function ()
			S.nameMark:close()
		end )
		S.nameMark = nil
	end
	local shown = nil
	local outside = false
	-- (Made on the controls' parent once they have one, so hiding the controls for a render leaves it;
	-- until then on the controls themselves.)
	local make = function ( holder )
		if S.nameMark ~= nil then
			pcall( function ()
				S.nameMark:close()
			end )
		end
		local size = CoD.textSize.ExtraSmall
		local mark = LUI.UIText.new()
		mark:setLeftRight( false, false, -300, 300 )
		mark:setTopBottom( true, false, 30, 30 + size )
		mark:setFont( CoD.fonts.ExtraSmall )
		mark:setAlignment( LUI.Alignment.Center )
		mark:setAlpha( 0.55 )
		holder:addElement( mark )
		S.nameMark = mark
		shown = nil
	end
	local parent = menu:getParent()
	if parent ~= nil then
		make( parent )
		outside = true
	else
		make( menu )
	end
	local update = function ()
		if not outside then
			local up = menu:getParent()
			if up ~= nil then
				make( up )
				outside = true
			end
		end
		local name = S.WatchedName( controller )
		if name ~= shown and S.nameMark ~= nil then
			shown = name
			S.nameMark:setText( name )
		end
	end
	update()
	-- (The timer is on the controls: it keeps going while they're hidden.)
	menu:registerEventHandler( "bfr_name_mark", function ( self, event )
		update()
	end )
	menu:addElement( LUI.UITimer.new( 500, "bfr_name_mark", false ) )
end

-- The film's Esc menu: the timeline, under its buttons.
S.AddTimeline = function ( menu, controller )
	local duration = S.Duration( controller )
	if duration <= 0 then
		return
	end
	local small = CoD.textSize.ExtraSmall
	local top = S.Top
	local at = math.min( S.Position(), duration )

	local add = function ( left, right, t, b, r, g, bl, alpha )
		local image = LUI.UIImage.new()
		image:setLeftRight( true, false, left, right )
		image:setTopBottom( true, false, t, b )
		image:setRGB( r, g, bl )
		image:setAlpha( alpha )
		menu:addElement( image )
		return image
	end
	local text = function ( words, left, right, t, align, grey )
		local element = LUI.UIText.new()
		element:setLeftRight( true, false, left, right )
		element:setTopBottom( true, false, t, t + small )
		element:setFont( CoD.fonts.ExtraSmall )
		element:setAlignment( align )
		if grey then
			element:setRGB( 0.66, 0.66, 0.66 )
		end
		element:setText( words )
		menu:addElement( element )
		return element
	end

	add( 0, S.Width, top, top + S.Height, 0, 0, 0, 0.6 )
	add( 0, S.Width * at / duration, top, top + S.Height, CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b, 0.85 )
	local mark = add( 0, 2, top - 4, top + S.Height + 4, 1, 1, 1, 0 )
	local hover = text( "", 0, 120, top - small - 6, LUI.Alignment.Center, false )
	hover:setAlpha( 0 )
	text( S.Clock( at ), 0, 120, top + S.Height + 6, LUI.Alignment.Left, true )
	text( S.Clock( duration ), S.Width - 120, S.Width, top + S.Height + 6, LUI.Alignment.Right, true )
	text( "Click the timeline to skip there", 120, S.Width - 120, top + S.Height + 6, LUI.Alignment.Center, true )

	-- Look: a line under the timeline, clicked to go through As Recorded, Vanilla, Neutral and Night for
	-- this film (BFR_look.csc reads bfr_look_theater; the main menu clears it). Neutral and Night are
	-- the room's own, as BFR.gsc last told this game (bfr_look_neutral / bfr_look_night), else the
	-- plain ones. Only the colours change: Night's moonlight is the film's own sun as it was recorded.
	local lookTop = top + S.Height + 6 + small + 14
	local lookNames = { "As Recorded", "Vanilla", "Neutral", "Night" }
	local lookValue = function ( i )
		if i == 2 then
			return "vanilla"
		elseif i == 3 then
			local name = UIExpression.DvarString( nil, "bfr_look_neutral" )
			if name == nil or name == "" then
				name = "bfr_clean"
			end
			return name
		elseif i == 4 then
			local name = UIExpression.DvarString( nil, "bfr_look_night" )
			if name == nil or name == "" then
				name = "bfr_night"
			end
			return name
		end
		return ""
	end
	if S.look == nil then
		S.look = 1
	end
	local lookText = text( "Look: " .. lookNames[S.look] .. "   (click to change)", 0, S.Width, lookTop, LUI.Alignment.Left, false )
	local lookHit = LUI.UIElement.new()
	lookHit:setLeftRight( true, false, 0, 300 )
	lookHit:setTopBottom( true, false, lookTop - 4, lookTop + small + 4 )
	lookHit:setHandleMouse( true )
	menu:addElement( lookHit )
	lookHit:registerEventHandler( "mouseenter", function ( self, event )
		lookText:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	end )
	lookHit:registerEventHandler( "mouseleave", function ( self, event )
		lookText:setRGB( 1, 1, 1 )
	end )
	lookHit:registerEventHandler( "leftmousedown", function ( self, event )
		S.look = S.look % #lookNames + 1
		Engine.SetDvar( "bfr_look_theater", lookValue( S.look ) )
		Engine.PlaySound( "cac_grid_nav" )
		lookText:setText( "Look: " .. lookNames[S.look] .. "   (click to change)" )
	end )

	-- (The bar and a little above and below it take the mouse.)
	local hit = LUI.UIElement.new()
	hit:setLeftRight( true, false, 0, S.Width )
	hit:setTopBottom( true, false, top - 8, top + S.Height + 8 )
	hit:setHandleMouse( true )
	menu:addElement( hit )

	-- How far along the bar the pointer is, 0 to 1.
	local along = function ( event )
		local l, t, r, b = hit:getRect()
		if l == nil or event == nil or event.x == nil or r <= l then
			return nil
		end
		local f = (event.x - l) / (r - l)
		if f < 0 then
			f = 0
		elseif 1 < f then
			f = 1
		end
		return f
	end
	local point = function ( self, event )
		local f = along( event )
		if f == nil then
			return
		end
		local x = S.Width * f
		mark:setLeftRight( true, false, x - 1, x + 1 )
		mark:setAlpha( 1 )
		hover:setLeftRight( true, false, x - 60, x + 60 )
		hover:setText( S.Clock( duration * f ) )
		hover:setAlpha( 1 )
	end
	hit:registerEventHandler( "mouseenter", point )
	hit:registerEventHandler( "mouseover", point )
	hit:registerEventHandler( "mouseleave", function ( self, event )
		mark:setAlpha( 0 )
		hover:setAlpha( 0 )
	end )
	hit:registerEventHandler( "leftmousedown", function ( self, event )
		local f = along( event )
		if f == nil then
			return
		end
		Engine.PlaySound( "cac_loadout_edit_sel" )
		CoD.DemoInGame.Back( menu, { controller = controller } )
		S.Start( controller, duration * f )
	end )
	pcall( S.TimelineClips, menu, controller, duration, top, hover )
end

-- ---- Clips ----
-- A clip is a part of a film. The game's own Record marks it (R in a film, or the Film Editor's RECORD
-- button: once to start, again to stop), and its Keep Clip popup's saves put it in the main menu's CLIPS
-- page (My Clips) as well as keeping the game's own clip. (The game's own Save Clip uploads to Treyarch's
-- file share, which is gone: on Plutonium it can't keep a clip anywhere.) What's saved: the film's name
-- (bfr_play_film, set by the menus as a film is picked) and where the clip starts and ends in it, in
-- seconds, sent out in the dvar bfr_clip_save, written to players\bfr_clips.cfg, where the records helper
-- picks it up and keeps the film.
-- A clip being watched (the CLIPS page sets bfr_clip_play to "start;end;title" before the film): the
-- film runs to its start, and stops at its end.

-- (Every 50 ms while a film plays.) Notes where Record starts and stops, and runs a clip being watched.
S.ClipTick = function ()
	local ok, rec = pcall( UIExpression.IsDemoClipRecording )
	rec = ok and rec == 1
	if rec and S.recording ~= true then
		S.recording = true
		S.recStart = S.Position()
		S.recEnd = nil
		if not S.CanClip( S.controller or 0 ) then
			S.Toast( S.NotYours, 6000 )
		end
	elseif not rec and S.recording == true then
		S.recording = false
		S.recEnd = S.Position()
	end
	if S.toastUntil ~= nil and S.toastUntil < Engine.CurrentGameTime() then
		S.toastUntil = nil
		if S.toast ~= nil then
			S.toast:setAlpha( 0 )
		end
	end
	-- (A montage the game only says is playing once it does: looked for over the first few seconds.)
	if S.clip == nil and (S.viewChecks or 0) < 60 then
		S.viewChecks = (S.viewChecks or 0) + 1
		pcall( S.SetupView, S.controller or 0 )
	end
	local clip = S.clip
	if clip == nil or S.target ~= nil then
		return
	end
	if clip.started ~= true then
		-- (A clip from the film's start, or a montage: it just plays.)
		if clip.start <= 1 and clip.render == nil then
			clip.started = true
			return
		end
		-- (A moment after the film starts, then on to the clip, all behind the cover: S.Cover.)
		if clip.wait == nil then
			S.Cover( true )
		end
		clip.wait = (clip.wait or 0) + 1
		if clip.wait > 30 then
			clip.started = true
			if clip.start > 1 then
				S.Start( S.controller or 0, clip.start - 0.5 )
			else
				S.Cover( false )
			end
		end
		return
	end
	if clip.render ~= nil then
		S.RenderTick( clip )
		return
	end
	-- (Back, or jump to start, from inside the clip: it starts again at the clip's start, not the film's,
	-- behind the cover. Back into the clip after its end: it stops at the end again.)
	local now = S.Position()
	if clip.start > 1 and now < clip.start - 1.5 then
		clip.over = false
		S.toastUntil = 0
		S.Cover( true )
		S.Start( S.controller or 0, clip.start - 0.5 )
		return
	end
	if clip.over == true and clip.file ~= true and now < clip.finish - 1 then
		clip.over = false
		S.toastUntil = 0
	end
	-- (A montage ends where its film does: it stops there, a little short of or past the length known.)
	if clip.lastAt ~= nil and now == clip.lastAt and S.viewMenuOpen ~= true then
		clip.still = (clip.still or 0) + 1
	else
		clip.still = 0
	end
	clip.lastAt = now
	local ended = now >= clip.finish
	if clip.file and clip.still >= 20 and now >= clip.finish - 2.5 then
		ended = true
	end
	if clip.over ~= true and ended then
		clip.over = true
		pcall( function ()
			Dvar.demo_pause:set( true )
		end )
		-- (The clip's menu, RESTART CLIP first: the only thing to do at its end.)
		S.OpenView()
	end
end

-- ---- Watching a clip or a montage ----
-- (From CLIPS, or a record's WATCH MONTAGE.) Theater's controls are hidden: the clip just plays. Esc
-- gives the clip's own menu: RESTART CLIP (or MONTAGE), each clip of a montage to skip to, and LEAVE.
-- At the end the film stops and that menu opens by itself, RESTART first.

S.Viewing = function ()
	return S.clip ~= nil and S.clip.render == nil and S.clip.viewSet == true
end

-- Theater's bar (and the clips' marks on it) shown or hidden.
S.ShowBar = function ( on )
	local alpha = 0
	if on then
		alpha = 1
	end
	pcall( function ()
		S.bar:setAlpha( alpha )
	end )
	pcall( function ()
		S.markHolder:setAlpha( alpha )
	end )
end

-- When the film's controls are made (and a moment later, as the game may only say a montage is playing
-- once it does): a clip to watch, or a montage film (the game's own clip file), is set up for watching.
S.SetupView = function ( controller )
	local playing = false
	pcall( function ()
		playing = UIExpression.IsDemoClipPlaying() == 1
	end )
	local film = UIExpression.DvarString( nil, "bfr_play_film" ) or ""
	if S.clip == nil then
		if not playing then
			return
		end
		S.clip = {
			start = 0,
			finish = 0,
			title = "",
			id = "m",
			film = film
		}
	end
	local clip = S.clip
	if clip.render ~= nil then
		return
	end
	if clip.viewSet ~= true then
		clip.viewSet = true
		-- (A montage's clips: their lengths, from its .json, through the helper's list.)
		local data = S.ClipsData()
		local text = data and data.parts and data.parts[film]
		if text ~= nil then
			local at = 0
			clip.parts = {}
			for piece in string.gmatch( tostring( text ), "[%d%.]+" ) do
				local secs = tonumber( piece )
				if secs ~= nil and 0 < secs then
					table.insert( clip.parts, at )
					at = at + secs
				end
			end
			clip.partsEnd = at
		end
		-- (A film that's the game's clip file: a clip of its own or a montage. Which one: CLIPS says
		-- (bfr_clip_kind); a record's WATCH MONTAGE is a montage.)
		local kind = UIExpression.DvarString( nil, "bfr_clip_kind" ) or ""
		Engine.SetDvar( "bfr_clip_kind", "" )
		clip.file = playing
		clip.montage = kind == "montage" or (kind == "" and playing) or (clip.parts ~= nil and 1 < #clip.parts)
		if clip.file then
			clip.finish = math.max( clip.finish or 0, clip.partsEnd or 0, S.Duration( controller ) + 0.9 )
		end
	end
	S.ShowBar( false )
end

S.OpenView = function ()
	if S.viewMenuOpen == true then
		return
	end
	pcall( function ()
		S.controls:openPopup( "Demo_InGame", S.controller or 0 )
	end )
end

-- Back to the clip's start (behind the cover), playing.
S.Restart = function ( controller )
	local clip = S.clip
	if clip == nil then
		return
	end
	clip.over = false
	clip.still = 0
	S.toastUntil = 0
	S.Cover( true )
	S.Start( controller, math.max( 0, clip.start - 0.5 ) )
end

-- On to a clip of the montage (at seconds into it).
S.SkipTo = function ( controller, at )
	local clip = S.clip
	if clip == nil then
		return
	end
	clip.over = false
	clip.still = 0
	S.Cover( true )
	local target = clip.start + at
	if 0 < at then
		-- (The skip stops a little short of where it's aimed: aimed past the cut by that.)
		target = target + 0.3
	end
	S.Start( controller, target )
end

-- The clip's Esc menu.
S.ViewMenu = function ( controller )
	local clip = S.clip
	local title = "CLIP"
	if clip.montage then
		title = "MONTAGE"
	end
	local menu = CoD.InGameMenu.New( "Demo_InGame", controller, title )
	menu:setOwner( controller )
	-- (Open: the film is paused, which isn't its end.)
	S.viewMenuOpen = true
	CoD.InGameMenu.addButtonPrompts( menu )
	-- (Closed: the clip plays on, as there are no controls to set it going again; at its end it stays.)
	local back = function ( self, event )
		S.viewMenuOpen = false
		CoD.DemoInGame.Back( self, event )
		if S.clip ~= nil and S.clip.over ~= true then
			S.Pause( false )
		end
	end
	menu:registerEventHandler( "button_prompt_back", back )
	menu:registerEventHandler( "button_prompt_start", back )
	local list = CoD.ButtonList.new( {} )
	list:setLeftRight( true, false, 0, CoD.ButtonList.DefaultWidth )
	list:setTopBottom( true, true, CoD.Menu.TitleHeight, 0 )
	menu:addElement( list )
	local words = "RESTART CLIP"
	if clip.montage then
		words = "RESTART MONTAGE"
	end
	local restart = list:addButton( words )
	restart:setActionEventName( "bfr_view_restart" )
	menu:registerEventHandler( "bfr_view_restart", function ( self, event )
		local c = event.controller or controller
		S.viewMenuOpen = false
		CoD.DemoInGame.Back( self, event )
		S.Restart( c )
	end )
	local focus = restart
	-- (A montage: each of its clips to skip to; while it plays, the one playing is picked.)
	local parts = clip.parts
	if parts ~= nil and 1 < #parts then
		local now = S.Position() - clip.start
		for i = 1, #parts, 1 do
			local at = parts[i]
			local b = list:addButton( "CLIP " .. i .. "   " .. S.Clock( at ) )
			b:setActionEventName( "bfr_view_part" .. i )
			menu:registerEventHandler( "bfr_view_part" .. i, function ( self, event )
				local c = event.controller or controller
				S.viewMenuOpen = false
				CoD.DemoInGame.Back( self, event )
				S.SkipTo( c, at )
			end )
			if clip.over ~= true and at <= now + 0.2 then
				focus = b
			end
		end
	end
	local leave = list:addButton( "LEAVE" )
	leave:setActionEventName( "bfr_view_leave" )
	menu:registerEventHandler( "bfr_view_leave", function ( self, event )
		local c = event.controller or controller
		S.viewMenuOpen = false
		CoD.DemoInGame.Back( self, event )
		S.LeaveFilm( c )
	end )
	focus:processEvent( {
		name = "gain_focus"
	} )
	return menu
end

-- ---- Rendering a clip (RENDER VIDEO in CLIPS) ----
-- At the clip's start (reached at normal speed, then paused): the HUD off, the frame rate capped (so
-- the helper keeps up), the helper told (it waits for the frames), and a moment later the game's clock
-- fixed at 1/fps of a second a frame (fixedtime_float) and a screenshot every frame (a command that runs
-- itself again each frame). At the clip's end it all goes back as it was. If the helper falls behind
-- (bfrrenderdata.lua: frames waiting), the film pauses until it catches up.

S.Pause = function ( on )
	pcall( function ()
		Dvar.demo_pause:set( on )
	end )
end

-- The helper's word: { id = the clip it's ready to render, waiting = frames waiting for it }, or nil.
S.RenderData = function ()
	CoD.BFRRenderData = nil
	if package ~= nil and package.loaded ~= nil then
		package.loaded["T6.BFRRenderData"] = nil
		-- (The game keeps loaded files under their names in small letters: that one is cleared too.)
		package.loaded["t6.bfrrenderdata"] = nil
	end
	pcall( require, "T6.BFRRenderData" )
	return CoD.BFRRenderData
end

-- A command for the helper, as the CLIPS page sends them (the same 8 slots).
S.HelperCommand = function ( verb, id, more )
	local rnd = 0
	pcall( function ()
		rnd = math.random( 100000, 999999 )
	end )
	local slot = ((tonumber( UIExpression.DvarString( nil, "bfr_clip_cmd_n" ) ) or 0) % 8) + 1
	local value = tostring( Engine.CurrentGameTime() ) .. ".9" .. string.format( "%02d", slot ) .. "x" .. tostring( rnd ) .. ";" .. verb .. ";" .. id .. ";" .. (more or "")
	local c = S.controller or 0
	Engine.Exec( c, "set bfr_clip_cmd_n " .. slot )
	Engine.Exec( c, "seta bfr_clip_cmd" .. slot .. " \"" .. value .. "\"" )
	Engine.Exec( c, "writeconfig bfr_clips.cfg" )
end

-- Theater's controls (and these lines, which sit on them) hidden or shown while a clip renders. The
-- game's HUD stays in the video.
S.ShowMenus = function ( on )
	pcall( function ()
		if on then
			S.controls:setAlpha( 1 )
		else
			S.controls:setAlpha( 0 )
		end
	end )
end

S.CaptureOn = function ( on )
	if on then
		Engine.Exec( S.controller or 0, "set bfrloop \"screenshot; wait; vstr bfrloop\"; vstr bfrloop" )
	else
		Engine.Exec( S.controller or 0, "set bfrloop \"\"" )
	end
end

-- Everything rendering changed, back as it was (also from the main menu, if a film is left mid-render).
S.RenderUndo = function ()
	local undo = UIExpression.DvarString( nil, "bfr_render_undo" )
	if undo == nil or undo == "" then
		return
	end
	local maxfps, draw2d, hud = string.match( undo, "^([^;]*);([^;]*);?([^;]*)$" )
	if hud == nil or hud == "" then
		hud = "1"
	end
	Engine.Exec( S.controller or 0, "set bfrloop \"\"; fixedtime_float 0; fixedtime 0; com_maxfps " .. (maxfps or "85") .. "; cg_draw2D " .. (draw2d or "1") .. "; hud_enable " .. hud )
	Engine.SetDvar( "bfr_render_undo", "" )
end

S.RenderTick = function ( clip )
	local at = S.Position()
	local state = clip.rstate
	if clip.over == true then
		return
	end
	if state == nil then
		-- (On to the clip's start at normal speed: the skip lands half a second before it.)
		if at >= clip.start - 0.1 then
			S.Pause( true )
			local maxfps = UIExpression.DvarString( nil, "com_maxfps" )
			local draw2d = UIExpression.DvarString( nil, "cg_draw2D" )
			local hud = UIExpression.DvarString( nil, "hud_enable" )
			Engine.SetDvar( "bfr_render_undo", (maxfps or "85") .. ";" .. (draw2d or "1") .. ";" .. (hud or "1") )
			-- (Theater's controls hidden now, so the first frame is clean of them.)
			Engine.Exec( S.controller or 0, "com_maxfps 8" )
			S.ShowMenus( false )
			-- (The frame rate with the format picked in RENDER VIDEO: mp4, avi or png, an image sequence.)
			local format = UIExpression.DvarString( nil, "bfr_render_format" ) or ""
			if format ~= "avi" and format ~= "png" then
				format = "mp4"
			end
			S.HelperCommand( "render", clip.id, tostring( clip.render ) .. ":" .. format .. ";" .. tostring( clip.start ) .. ";" .. tostring( clip.finish ) .. ";" .. (clip.title or "") )
			clip.rstate = "waiting"
			clip.rwait = 0
		end
		return
	end
	if state == "waiting" then
		-- (Off it goes once the helper says it's ready for this clip: your own screenshots are out of the
		-- way then. Half a minute without a word: the helper isn't running.)
		clip.rwait = clip.rwait + 1
		local ready = false
		if clip.rwait % 10 == 0 then
			local data = S.RenderData()
			ready = data ~= nil and data.id == clip.id
		end
		if not ready and clip.rwait >= 600 then
			S.ShowMenus( true )
			S.RenderUndo()
			clip.over = true
			S.Toast( "Couldn't render: the records helper didn't answer. Is it running?", 600000 )
			return
		end
		if ready then
			Engine.Exec( S.controller or 0, string.format( "fixedtime_float %.4f", 1000 / clip.render ) )
			S.CaptureOn( true )
			S.Pause( false )
			clip.rstate = "capturing"
			clip.rcheck = 0
		end
		return
	end
	-- (The film itself can end a little short of the length known, as a clip file or montage does: its
	-- time stops moving. Capturing, a frame is 1/8 s of real time, so a second and a half still near the
	-- end is the film over, not a slow frame. Without this it kept capturing, menus and all: 2026-11-25.)
	if state == "capturing" and clip.rlastAt ~= nil and at == clip.rlastAt then
		clip.rstill = (clip.rstill or 0) + 1
	else
		clip.rstill = 0
	end
	clip.rlastAt = at
	-- (slippery clip, 26.6 s known, ended at 24.55: up to 5 s short counts.)
	local filmOver = clip.rstill >= 30 and at >= clip.finish - 5
	if at >= clip.finish or filmOver then
		S.CaptureOn( false )
		S.Pause( true )
		S.ShowMenus( true )
		S.RenderUndo()
		S.HelperCommand( "renderend", clip.id, "" )
		clip.over = true
		S.Toast( "Rendered. The video is saved in a moment (see CLIPS). Esc, then End Film, to go back.", 600000 )
		return
	end
	-- Every half second: is the helper keeping up?
	clip.rcheck = (clip.rcheck or 0) + 1
	if clip.rcheck >= 10 then
		clip.rcheck = 0
		local data = S.RenderData()
		local waiting = data and data.waiting
		if state == "capturing" and waiting ~= nil and waiting > 40 then
			S.CaptureOn( false )
			S.Pause( true )
			clip.rstate = "held"
		elseif state == "held" and (waiting == nil or waiting < 8) then
			S.CaptureOn( true )
			S.Pause( false )
			clip.rstate = "capturing"
		end
	end
end

-- A line at the top of the film for a few seconds (ms, or 4 s).
S.Toast = function ( words, ms )
	if S.toast == nil then
		return
	end
	S.toast:setText( words )
	S.toast:setAlpha( 1 )
	S.toastUntil = Engine.CurrentGameTime() + (ms or 4000)
end

-- The film's controls: the line saved clips are announced on, and a clip to watch.
S.ClipControls = function ( menu, controller )
	S.recording = nil
	S.recStart = nil
	S.recEnd = nil
	S.viewChecks = 0
	S.viewMenuOpen = false
	local toast = LUI.UIText.new()
	toast:setLeftRight( false, false, -500, 500 )
	toast:setTopBottom( true, false, 102, 102 + CoD.textSize.Default )
	toast:setFont( CoD.fonts.Default )
	toast:setAlignment( LUI.Alignment.Center )
	toast:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	toast:setAlpha( 0 )
	menu:addElement( toast )
	S.toast = toast
	local play = UIExpression.DvarString( nil, "bfr_clip_play" )
	if play == nil or play == "" then
		-- (Another film: no clip. The same one again, from its start: the clip again.)
		if S.clip ~= nil and S.clip.film ~= UIExpression.DvarString( nil, "bfr_play_film" ) then
			S.clip = nil
		elseif S.clip ~= nil then
			S.clip.started = nil
			S.clip.over = nil
			S.clip.wait = nil
			S.clip.still = 0
			S.clip.lastAt = nil
		end
	else
		Engine.SetDvar( "bfr_clip_play", "" )
		local parts = {}
		local rest = play
		for n = 1, 4, 1 do
			local cut = string.find( rest, ";", 1, true )
			if cut == nil then
				break
			end
			table.insert( parts, string.sub( rest, 1, cut - 1 ) )
			rest = string.sub( rest, cut + 1 )
		end
		local start = tonumber( parts[1] or "" )
		local finish = tonumber( parts[2] or "" )
		local fps = tonumber( parts[3] or "" ) or 0
		if start == nil or finish == nil or finish <= start then
			S.clip = nil
		else
			S.clip = {
				start = start,
				finish = finish,
				title = rest or "",
				id = parts[4] or "x",
				film = UIExpression.DvarString( nil, "bfr_play_film" )
			}
			if 10 <= fps and fps <= 120 then
				S.clip.render = fps
			end
		end
	end
	pcall( S.SetupView, controller )
	if S.clip ~= nil and S.clip.title ~= "" then
		local name = LUI.UIText.new()
		name:setLeftRight( false, false, -500, 500 )
		-- (Right under the watched player's name, S.AddNameMark: 30 down, ExtraSmall tall.)
		local under = 30 + CoD.textSize.ExtraSmall
		name:setTopBottom( true, false, under, under + CoD.textSize.Default )
		name:setFont( CoD.fonts.Default )
		name:setAlignment( LUI.Alignment.Center )
		name:setText( S.clip.title )
		menu:addElement( name )
	end
end

-- A clip's name, kept to what the menus and the helper take: letters, numbers, spaces and a little
-- punctuation, 40 at most.
S.CleanTitle = function ( text )
	text = string.gsub( tostring( text or "" ), "[^%w %-_!%?%.,'#%(%)&]", "" )
	text = string.gsub( text, "^%s+", "" )
	text = string.gsub( text, "%s+$", "" )
	if string.len( text ) > 40 then
		text = string.sub( text, 1, 40 )
	end
	return text
end

-- Sends a save to the records helper: in a dvar, written to playersfr_clips.cfg. (8 slots, used in
-- turn, so two sent close together both reach the helper.)
S.SendSave = function ( controller, value )
	S.clipSaveSlot = ((S.clipSaveSlot or tonumber( UIExpression.DvarString( nil, "bfr_clip_save_n" ) ) or 0) % 8) + 1
	Engine.Exec( controller, "set bfr_clip_save_n " .. S.clipSaveSlot )
	Engine.Exec( controller, "seta bfr_clip_save" .. S.clipSaveSlot .. " \"" .. value .. "\"" )
	Engine.Exec( controller, "writeconfig bfr_clips.cfg" )
end

-- Saves the part just recorded as a clip ("" for the helper to name it), for the records helper, and
-- says so (said, or the usual words).
S.SaveClip = function ( controller, title, said )
	local start = S.recStart
	local finish = S.recEnd or S.Position()
	if start == nil or finish < start + 0.5 then
		S.Toast( "Couldn't save the clip: record a part of the film first." )
		return false
	end
	local film = UIExpression.DvarString( nil, "bfr_play_film" ) or ""
	if film == "" then
		film = "unknown"
	end
	local rnd = 0
	pcall( function ()
		rnd = math.random( 100000, 999999 )
	end )
	local stamp = tostring( Engine.CurrentGameTime() ) .. "x" .. tostring( rnd )
	local clean = S.CleanTitle( title )
	-- (A moment after the game keeps it: the game writes the clips kept so far as its clip file, this
	-- one last, and the helper cuts it out of that as a film of its own: "start|ms" says how long it is.)
	S.cutQueue = S.cutQueue or {}
	table.insert( S.cutQueue, { stamp = stamp, film = film, start = start, finish = finish, title = clean } )
	if S.controls ~= nil then
		S.controls:registerEventHandler( "bfr_clip_cut", function ( self, event )
			local job = table.remove( S.cutQueue or {}, 1 )
			if job == nil then
				return
			end
			local n = S.SegmentCount()
			local ok, ms = pcall( UIExpression.GetDemoSegmentInformation, controller, n - 1, "duration" )
			ms = (ok and tonumber( ms )) or 0
			local startText = string.format( "%.1f", job.start )
			if 0 < n and 0 < ms then
				Engine.Exec( controller, "demo_saveanduploadclip 0" )
				startText = startText .. "|" .. string.format( "%d", ms )
			end
			S.SendSave( controller, job.stamp .. ";" .. job.film .. ";" .. startText .. ";" .. string.format( "%.1f", job.finish ) .. ";" .. job.title )
		end )
		S.controls:addElement( LUI.UITimer.new( 800, "bfr_clip_cut", true ) )
	else
		S.SendSave( controller, stamp .. ";" .. film .. ";" .. string.format( "%.1f", start ) .. ";" .. string.format( "%.1f", finish ) .. ";" .. clean )
	end
	S.recStart = nil
	S.recEnd = nil
	S.extraClips = S.extraClips or {}
	table.insert( S.extraClips, { id = stamp, title = S.CleanTitle( title ), start = start, finish = finish, mine = true } )
	pcall( S.BarMark, start, finish )
	S.Toast( said or "Clip saved to BFR TV. Two or more: Esc > Save Montage joins them." )
	return true
end

-- The game's Keep Clip popup, rebuilt so there is one save, not two: its Autoname and Save and Name and
-- Save did the same thing here (a film can't take typing; clips are renamed in CLIPS). Save Clip,
-- Preview Clip and Discard Clip, worded as the rest of BFR.
S.SavePopup = function ( controller )
	local popup = CoD.Menu.NewSmallPopup( "Demo_Save_Popup" )
	popup:setOwner( controller )
	popup:addSelectButton()
	popup:registerEventHandler( "demo_close_save_popup", function ( self, event )
		self:goBack( event.controller or controller )
	end )
	local title = LUI.UIText.new()
	title:setLeftRight( true, true, 0, 0 )
	title:setTopBottom( true, false, 5, 5 + CoD.textSize.Big )
	title:setFont( CoD.fonts.Big )
	title:setAlignment( LUI.Alignment.Left )
	title:setText( "Keep this clip?" )
	popup:addElement( title )
	local note = LUI.UIText.new()
	note:setLeftRight( true, true, 0, 0 )
	note:setTopBottom( true, false, 15 + CoD.textSize.Big, 15 + CoD.textSize.Big + CoD.textSize.ExtraSmall )
	note:setFont( CoD.fonts.ExtraSmall )
	note:setAlignment( LUI.Alignment.Left )
	note:setAlpha( 0.6 )
	note:setText( "Saved clips go to BFR TV. Esc > Save Montage joins them into one film." )
	popup:addElement( note )
	local list = CoD.ButtonList.new( {} )
	list:setLeftRight( true, true, 0, 0 )
	list:setTopBottom( false, true, -CoD.ButtonPrompt.Height - CoD.CoD9Button.Height * 4 + 10, 0 )
	popup:addElement( list )
	local save = list:addButton( "Save Clip" )
	save:setActionEventName( "autoname_and_save_segment" )
	save:processEvent( {
		name = "gain_focus"
	} )
	local preview = list:addButton( "Preview Clip" )
	preview:setActionEventName( "preview_segment" )
	local discard = list:addButton( "Discard Clip" )
	discard:setActionEventName( "discard_segment" )
	popup:registerEventHandler( "autoname_and_save_segment", function ( self, event )
		local c = event.controller or controller
		if not S.CanClip( c ) then
			S.Toast( S.NotYours )
			Engine.Exec( c, "demo_savesegment 1" )
		else
			S.SaveClip( c, "" )
			Engine.Exec( c, "demo_savesegment 0" )
		end
		self:goBack( c )
	end )
	popup:registerEventHandler( "preview_segment", function ( self, event )
		local c = event.controller or controller
		Engine.Exec( c, "demo_previewsegment" )
		self:goBack( c )
	end )
	popup:registerEventHandler( "discard_segment", function ( self, event )
		local c = event.controller or controller
		S.recStart = nil
		S.recEnd = nil
		Engine.Exec( c, "demo_savesegment 1" )
		self:goBack( c )
	end )
	return popup
end

-- The game's leave prompt, rebuilt in the same words: "Save Montage" in place of its Save Edited Film.
S.LeavePopup = function ( controller )
	local unsaved = 2 <= S.ClipCount( controller ) and not (S.montageSaved == true and S.SegmentCount() == S.montageSavedCount)
	local clip = UIExpression.IsDemoClipPlaying() == 1
	local popup = CoD.Menu.NewSmallPopup( "DemoInGameEnd" )
	popup:setOwner( controller )
	popup:addSelectButton()
	popup:addBackButton()
	popup:registerEventHandler( "leave_demo", function ( self, event )
		local c = event.controller or controller
		self:goBack( c )
		S.LeaveFilm( c )
	end )
	popup:registerEventHandler( "upload_clip", function ( self, event )
		if self.occludedMenu ~= nil then
			self.occludedMenu:processEvent( event )
		end
		self:goBack( event.controller or controller )
	end )
	local title = LUI.UIText.new()
	title:setLeftRight( true, true, 0, 0 )
	title:setTopBottom( true, false, 5, 5 + CoD.textSize.Big )
	title:setFont( CoD.fonts.Big )
	title:setAlignment( LUI.Alignment.Left )
	if clip then
		title:setText( "Leave this montage?" )
	else
		title:setText( "Leave the film?" )
	end
	popup:addElement( title )
	local list = CoD.ButtonList.new( {} )
	list:setLeftRight( true, true, 0, 0 )
	popup:addElement( list )
	if unsaved then
		local note = LUI.UIText.new()
		note:setLeftRight( true, true, 0, 0 )
		note:setTopBottom( true, false, 15 + CoD.textSize.Big, 15 + CoD.textSize.Big + CoD.textSize.Condensed )
		note:setFont( CoD.fonts.Condensed )
		note:setAlignment( LUI.Alignment.Left )
		note:setText( "Your clips aren't saved as a montage yet." )
		popup:addElement( note )
		list:setTopBottom( false, true, -CoD.ButtonPrompt.Height - CoD.CoD9Button.Height * 4 + 10, 0 )
		local save = list:addButton( "Save Montage" )
		save:setActionEventName( "upload_clip" )
		save:processEvent( {
			name = "gain_focus"
		} )
		list:addButton( "Leave Without Saving" ):setActionEventName( "leave_demo" )
		list:addButton( "Cancel" ):setActionEventName( "button_prompt_back" )
	else
		list:setTopBottom( false, true, -CoD.ButtonPrompt.Height - CoD.CoD9Button.Height * 3 + 10, 0 )
		list:addButton( "Yes" ):setActionEventName( "leave_demo" )
		local no = list:addButton( "No" )
		no:setActionEventName( "button_prompt_back" )
		no:processEvent( {
			name = "gain_focus"
		} )
	end
	return popup
end

-- ---- Montages ----
-- Every clip kept with Record is also a segment of the game's own film editor (its Keep Clip popup's
-- save). Esc's SAVE MONTAGE (the game's Upload Clip, whose file share is gone) joins them (the game's
-- Merge) and has the game write them as a film of their own, <film>_c, which the records helper moves
-- into CLIPS as a montage: a short film that plays straight through, cutting from one clip to the next.
-- (The game's Manage Segments, the Timeline Editor, still previews, reorders and fades them first.)

S.SegmentCount = function ()
	local ok, n = pcall( UIExpression.GetDemoSegmentCount )
	return (ok and tonumber( n )) or 0
end

-- Each clip's length in the montage, in seconds, in order (a merged piece: the clips it was made of).
S.MontageParts = function ( controller )
	local parts = {}
	for i = 0, S.SegmentCount() - 1, 1 do
		local ok, name = pcall( UIExpression.GetDemoSegmentInformation, controller or 0, i, "name" )
		local ok2, ms = pcall( UIExpression.GetDemoSegmentInformation, controller or 0, i, "duration" )
		if ok and S.mergedParts ~= nil and string.find( tostring( name or "" ), "^Merged" ) ~= nil then
			for k = 1, #S.mergedParts, 1 do
				table.insert( parts, S.mergedParts[k] )
			end
		else
			table.insert( parts, ((ok2 and tonumber( ms )) or 0) / 1000 )
		end
	end
	return parts
end

-- Clips in the montage: a saved montage leaves its clips merged as one piece ("Merged Clip.."), which
-- counts as the clips it was made of.
S.ClipCount = function ( controller )
	local n = S.SegmentCount()
	local count = 0
	for i = 0, n - 1, 1 do
		local ok, name = pcall( UIExpression.GetDemoSegmentInformation, controller or 0, i, "name" )
		if ok and S.mergedClips ~= nil and string.find( tostring( name or "" ), "^Merged" ) ~= nil then
			count = count + S.mergedClips
		else
			count = count + 1
		end
	end
	return count
end

-- (In the film's Esc menu.)
S.AddMontage = function ( menu, controller )
	local list = menu.buttonList
	local n = S.SegmentCount()
	local clips = S.ClipCount( controller )
	if list ~= nil and list.uploadClip ~= nil then
		if S.montageSaved == true and n == S.montageSavedCount then
			list.uploadClip:setLabel( "MONTAGE SAVED" )
		elseif clips < 2 then
			-- (One clip is a film of its own already: a montage joins two or more.)
			list.uploadClip:setLabel( "SAVE MONTAGE" )
			pcall( function ()
				list.uploadClip:disable()
			end )
		else
			list.uploadClip:setLabel( "SAVE MONTAGE (" .. clips .. " CLIPS)" )
		end
		menu.bfrMontageButton = list.uploadClip
	end
	-- (The game's Manage Segments: its timeline editor, where the clips of the montage are previewed,
	-- reordered, faded or deleted before saving.)
	if list ~= nil and list.manageSegments ~= nil then
		list.manageSegments:setLabel( "EDIT MONTAGE" )
		if clips < 2 then
			pcall( function ()
				list.manageSegments:disable()
			end )
		end
	end
	-- (Also the leave prompt's Save Edited Film, which sends upload_clip to this menu from on top of it:
	-- saved, then the film is left, as the prompt asked.)
	menu:registerEventHandler( "upload_clip", function ( self, event )
		S.SaveMontage( self, event.controller or controller, self.occludedBy ~= nil )
	end )
end

S.SaveMontage = function ( menu, controller, leave )
	local n = S.SegmentCount()
	if n <= 0 or S.controls == nil then
		S.Toast( "Record a clip first: R to start, R again to stop." )
		return
	end
	if S.montageSaved == true and n == S.montageSavedCount then
		S.Toast( "This montage is saved. It's in BFR TV." )
		return
	end
	if not S.CanClip( controller ) then
		S.Toast( S.NotYours )
		return
	end
	local film = UIExpression.DvarString( nil, "bfr_play_film" ) or ""
	if film == "" then
		film = "unknown"
	end
	local clipCount = S.ClipCount( controller )
	if clipCount < 2 then
		S.Toast( "A montage joins two clips or more: keep another one first." )
		return
	end
	local parts = S.MontageParts( controller )
	local ok, total = pcall( UIExpression.GetDemoSegmentInformation, controller, 0, "totalClipDuration" )
	local secs = ((ok and tonumber( total )) or 0) / 1000
	-- (Two or more: joined first. The game wants a moment between the two.)
	if 1 < n then
		Engine.Exec( controller, "demo_mergesegments" )
	end
	S.montageSaved = true
	S.montageSavedCount = 1
	if 1 < n then
		S.mergedClips = clipCount
		S.mergedParts = parts
	end
	if menu ~= nil and menu.bfrMontageButton ~= nil then
		pcall( function ()
			menu.bfrMontageButton:setLabel( "SAVING MONTAGE..." )
		end )
	end
	S.controls:registerEventHandler( "bfr_montage_save", function ( self, event )
		Engine.Exec( controller, "demo_saveanduploadclip 0" )
		local rnd = 0
		pcall( function ()
			rnd = math.random( 100000, 999999 )
		end )
		local stamp = tostring( Engine.CurrentGameTime() ) .. "x" .. tostring( rnd )
		-- ("seconds|each clip's seconds": the helper puts the clips' lengths in the montage's .json, so
		-- whoever watches it can skip from clip to clip.)
		local each = {}
		for i = 1, #parts, 1 do
			table.insert( each, string.format( "%.1f", parts[i] ) )
		end
		S.SendSave( controller, stamp .. ";" .. film .. ";montage;" .. string.format( "%.1f", secs ) .. "|" .. table.concat( each, "," ) .. ";" )
		pcall( function ()
			menu.bfrMontageButton:setLabel( "MONTAGE SAVED" )
		end )
		local clips = "clips"
		if clipCount == 1 then
			clips = "clip"
		end
		S.Toast( "Montage saved (" .. clipCount .. " " .. clips .. "). It's in BFR TV." )
		-- (From the leave prompt: the film is left once the game has had time to write the montage.)
		if leave then
			S.controls:registerEventHandler( "bfr_montage_leave", function ( self, event )
				S.LeaveFilm( controller )
			end )
			S.controls:addElement( LUI.UITimer.new( 2500, "bfr_montage_leave", true ) )
		end
	end )
	S.controls:addElement( LUI.UITimer.new( 800, "bfr_montage_save", true ) )
end

-- Leaves the film, as the game's leave prompt does.
S.LeaveFilm = function ( controller )
	if UIExpression.GameHost() == 1 then
		Engine.Exec( controller, "xpartystopdemo" )
	else
		Engine.GameModeResetModes()
		Engine.SessionModeResetModes()
		Engine.Exec( controller, "disconnect" )
	end
end

-- ---- Clips on the timelines ----
-- Every clip of the film being watched (yours and everyone's posted ones) is marked on Theater's own
-- timeline (a gold stretch from its start to its end) and on the Esc menu's timeline, where a click on
-- one skips to its start. A film finds its clips by its recording stamp (the helper's list: the same
-- in every copy of a film, so a record's film downloaded from the board shows the clips its players
-- posted), or by its name.
S.Gold = { r = 1, g = 0.78, b = 0.25 }
-- (Theater's own bar, measured on screen: 421 wide from 229 left of the middle, 646 to 656 down.)
S.BarLeft = -229
S.BarWidth = 421
S.BarTop = 646
S.BarBottom = 656

S.ClipsData = function ()
	CoD.BFRClipsData = nil
	if package ~= nil and package.loaded ~= nil then
		package.loaded["T6.BFRClipsData"] = nil
		package.loaded["t6.bfrclipsdata"] = nil
	end
	pcall( require, "T6.BFRClipsData" )
	return CoD.BFRClipsData
end

S.FilmClips = function ()
	local film = UIExpression.DvarString( nil, "bfr_play_film" ) or ""
	local data = S.ClipsData() or {}
	local ts = (data.films or {})[film]
	local list = {}
	local seen = {}
	local add = function ( c, mine )
		if c == nil or c.start == nil or c.finish == nil or seen[c.id] then
			return
		end
		-- (A clip that's a film of its own: marked where it came from, on that film.)
		if c.ms ~= nil and c.mf ~= nil then
			if (ts ~= nil and ts ~= "" and c.mts == ts) or (film ~= "" and c.mfilm == film) then
				seen[c.id] = true
				table.insert( list, { id = c.id, title = c.title or "", author = c.author, start = c.ms, finish = c.mf, mine = mine } )
			end
			return
		end
		if (ts ~= nil and ts ~= "" and c.ts == ts) or (film ~= "" and c.film == film) then
			seen[c.id] = true
			table.insert( list, { id = c.id, title = c.title or "", author = c.author, start = c.start, finish = c.finish, mine = mine } )
		end
	end
	for i = 1, #(data.mine or {}), 1 do
		add( data.mine[i], true )
	end
	for i = 1, #(data.everyone or {}), 1 do
		add( data.everyone[i], false )
	end
	-- (Saved during this film: not in the helper's list yet.)
	for i = 1, #(S.extraClips or {}), 1 do
		local c = S.extraClips[i]
		if not seen[c.id] then
			table.insert( list, c )
		end
	end
	table.sort( list, function ( a, b )
		return a.start < b.start
	end )
	return list
end

-- One clip's stretch on Theater's bar.
S.BarMark = function ( start, finish )
	local holder = S.markHolder or S.controls
	local duration = S.Duration( S.controller or 0 )
	if holder == nil or duration <= 0 then
		return
	end
	local a = S.BarWidth * math.max( 0, math.min( 1, start / duration ) )
	local b = S.BarWidth * math.max( 0, math.min( 1, finish / duration ) )
	if b < a + 2 then
		b = a + 2
	end
	local fill = LUI.UIImage.new()
	fill:setLeftRight( false, false, S.BarLeft + a, S.BarLeft + b )
	fill:setTopBottom( true, false, S.BarTop + 3, S.BarBottom )
	fill:setRGB( S.Gold.r, S.Gold.g, S.Gold.b )
	fill:setAlpha( 0.55 )
	holder:addElement( fill )
	local edge = LUI.UIImage.new()
	edge:setLeftRight( false, false, S.BarLeft + a, S.BarLeft + a + 2 )
	edge:setTopBottom( true, false, S.BarTop, S.BarBottom )
	edge:setRGB( S.Gold.r, S.Gold.g, S.Gold.b )
	holder:addElement( edge )
end

S.AddBarMarks = function ( menu, controller )
	S.extraClips = {}
	local list = S.FilmClips()
	for i = 1, #list, 1 do
		S.BarMark( list[i].start, list[i].finish )
	end
end

-- The Esc menu's timeline: each clip a gold stretch just over the bar; pointing at one names it, a click
-- skips to its start.
S.TimelineClips = function ( menu, controller, duration, top, hover )
	local list = S.FilmClips()
	for i = 1, #list, 1 do
		local c = list[i]
		local a = S.Width * math.max( 0, math.min( 1, c.start / duration ) )
		local b = S.Width * math.max( 0, math.min( 1, c.finish / duration ) )
		if b < a + 4 then
			b = a + 4
		end
		local strip = LUI.UIImage.new()
		strip:setLeftRight( true, false, a, b )
		strip:setTopBottom( true, false, top - 7, top - 2 )
		strip:setRGB( S.Gold.r, S.Gold.g, S.Gold.b )
		strip:setAlpha( 0.9 )
		menu:addElement( strip )
		local hit = LUI.UIElement.new()
		hit:setLeftRight( true, false, a - 3, b + 3 )
		hit:setTopBottom( true, false, top - 14, top - 1 )
		hit:setHandleMouse( true )
		menu:addElement( hit )
		local name = c.title
		if name == nil or name == "" then
			name = "Clip"
		end
		if c.author ~= nil and c.author ~= "" and c.mine ~= true then
			name = name .. " (" .. c.author .. ")"
		end
		name = name .. "  " .. S.Clock( c.start )
		hit:registerEventHandler( "mouseenter", function ( self, event )
			strip:setRGB( 1, 1, 1 )
			hover:setLeftRight( true, false, a - 150, a + 150 )
			hover:setText( name )
			hover:setAlpha( 1 )
		end )
		hit:registerEventHandler( "mouseleave", function ( self, event )
			strip:setRGB( S.Gold.r, S.Gold.g, S.Gold.b )
			hover:setAlpha( 0 )
		end )
		hit:registerEventHandler( "leftmousedown", function ( self, event )
			Engine.PlaySound( "cac_loadout_edit_sel" )
			CoD.DemoInGame.Back( menu, { controller = controller } )
			S.Start( controller, math.max( 0, c.start - 0.5 ) )
			return true
		end )
	end
	if 0 < #list then
		local words = LUI.UIText.new()
		words:setLeftRight( true, false, 0, S.Width )
		words:setTopBottom( true, false, top - 14 - CoD.textSize.ExtraSmall - 20, top - 14 - 20 )
		words:setFont( CoD.fonts.ExtraSmall )
		words:setAlignment( LUI.Alignment.Left )
		words:setRGB( S.Gold.r, S.Gold.g, S.Gold.b )
		local n = #list .. " clips"
		if #list == 1 then
			n = "1 clip"
		end
		words:setText( n .. " in this film: click one to skip to it" )
		menu:addElement( words )
	end
end

-- Keeping clips: only for the film's own players. Films of this PC's own games are; a record's film
-- from the board only for that record's players; a clip's film from Everyone's only for whoever posted
-- it (the user, 2026-11-22).
S.NotYours = "Only the players in this game can clip it."

S.SelfName = function ( controller )
	local name = UIExpression.GetSelfGamertag( controller ) or ""
	return (string.gsub( name, "^%[[^%]]*%]%s*", "" ))
end

S.NameIn = function ( name, names )
	for part in string.gmatch( names or "", "[^,/|]+" ) do
		if string.gsub( part, "^%s*(.-)%s*$", "%1" ) == name then
			return true
		end
	end
	return false
end

S.CanClip = function ( controller )
	local film = UIExpression.DvarString( nil, "bfr_play_film" ) or ""
	local me = S.SelfName( controller )
	local room, zone, players = string.match( film, "^bfr_wr_(%w+)_(%w+)_(%d)p$" )
	-- (A record's montage, the same.)
	if room == nil then
		room, zone, players = string.match( film, "^bfr_wrm_(%w+)_(%w+)_(%d)p$" )
	end
	if room ~= nil then
		CoD.BFRRecordsData = nil
		package.loaded["T6.BFRRecordsData"] = nil
		package.loaded["t6.bfrrecordsdata"] = nil
		pcall( require, "T6.BFRRecordsData" )
		local data = CoD.BFRRecordsData
		for r = 1, #((data and data.rooms) or {}), 1 do
			local rm = data.rooms[r]
			if rm.id == room then
				for z = 1, #(rm.rows or {}), 1 do
					local row = rm.rows[z]
					if string.lower( (string.gsub( row.zone or "", "[^%w]", "" )) ) == zone then
						local cell = row.cells and row.cells[tonumber( players )]
						return cell ~= nil and cell ~= false and S.NameIn( me, cell.names )
					end
				end
			end
		end
		return false
	end
	local id = string.match( film, "^bfr_clip_(%w+)$" )
	if id ~= nil then
		local data = S.ClipsData() or {}
		for i = 1, #(data.mine or {}), 1 do
			if data.mine[i].id == id then
				return true
			end
		end
		for i = 1, #(data.everyone or {}), 1 do
			if data.everyone[i].id == id then
				return data.everyone[i].author == me
			end
		end
		return false
	end
	return true
end

-- The three menus are made by files that load after this one, so they're wrapped as they're defined (the
-- watch comes off for the moment of each new menu, as the game's Lua has no rawset).
S.Wrapped = {}
-- The room's world records under the scoreboard (Tab / Back), for 1 to 4 players, in a BFR room: the
-- game script tells each player's game the room and zone (dvar bfr_sb_room "id|Zone"), the records come
-- from the helper's list (bfrrecordsdata.lua, as Leaderboards). Not in films.
S.RecordsRow = function ( room, zone )
	CoD.BFRRecordsData = nil
	package.loaded["T6.BFRRecordsData"] = nil
	package.loaded["t6.bfrrecordsdata"] = nil
	pcall( require, "T6.BFRRecordsData" )
	local data = CoD.BFRRecordsData
	if data == nil or data.rooms == nil then
		return nil, nil
	end
	for i = 1, #data.rooms, 1 do
		local r = data.rooms[i]
		if r.id == room then
			for z = 1, #(r.rows or {}), 1 do
				if r.rows[z].zone == zone then
					return r, r.rows[z]
				end
			end
			return r, nil
		end
	end
	return nil, nil
end

S.AddRecords = function ( menu, controller )
	if UIExpression.IsDemoPlaying( controller ) == 1 then
		return
	end
	local value = UIExpression.DvarString( nil, "bfr_sb_room" )
	if value == nil or value == "" then
		return
	end
	local bar = string.find( value, "|", 1, true )
	if bar == nil then
		return
	end
	local id = string.sub( value, 1, bar - 1 )
	local zone = string.sub( value, bar + 1 )
	local room, row = S.RecordsRow( id, zone )
	local small = CoD.textSize.ExtraSmall
	local normal = CoD.textSize.Default
	local top = S.RecordsTop or 160
	-- (Four rows: heading, "1P", round, names; the names row was left out before and spilled under the panel.)
	local height = 5 + small + 5 + small + normal + small + 10
	local panel = LUI.UIElement.new()
	panel:setLeftRight( true, true, 0, 0 )
	panel:setTopBottom( true, false, top, top + height )
	menu:addElement( panel )
	local back = LUI.UIImage.new()
	back:setLeftRight( true, true, 0, 0 )
	back:setTopBottom( true, true, 0, 0 )
	back:setRGB( 0, 0, 0 )
	back:setAlpha( 0.7 )
	panel:addElement( back )
	local text = function ( words, left, right, y, font, size, colour, alpha )
		local t = LUI.UIText.new()
		t:setLeftRight( true, false, left, right )
		t:setTopBottom( true, false, y, y + size )
		t:setFont( font )
		t:setAlignment( LUI.Alignment.Center )
		if colour ~= nil then
			t:setRGB( colour.r, colour.g, colour.b )
		end
		t:setAlpha( alpha or 1 )
		t:setText( words )
		panel:addElement( t )
		return t
	end
	local name = string.upper( (room and room.name or id) .. " - " .. zone )
	local heading = LUI.UIText.new()
	heading:setLeftRight( true, true, 10, -10 )
	heading:setTopBottom( true, false, 5, 5 + small )
	heading:setFont( CoD.fonts.ExtraSmall )
	heading:setAlignment( LUI.Alignment.Left )
	heading:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	heading:setText( "WORLD RECORDS   " .. name )
	panel:addElement( heading )
	-- (Four columns across the scoreboard's width. A Double Side zone is co-op only: no 1P, its three
	-- columns spread across the same width, the user, v1.2.)
	local low = 1
	if string.find( zone, "Double Side", 1, true ) ~= nil then
		low = 2
	end
	local width = (CoD.SDSafeWidth or 864) / (5 - low)
	for p = low, 4, 1 do
		local left = (p - low) * width
		local y = small + 10
		local cell = row and row.cells and row.cells[p]
		text( p .. "P", left, left + width, y, CoD.fonts.ExtraSmall, small, CoD.offWhite, 0.5 )
		if cell ~= nil and cell ~= false and cell.round ~= nil then
			text( "Round " .. cell.round, left, left + width, y + small, CoD.fonts.Default, normal )
			local names = cell.names or ""
			-- (34 letters fit a quarter of the panel; a Double Side's wider columns fit more.)
			local most = 34
			if low == 2 then
				most = 45
			end
			if string.len( names ) > most then
				names = string.sub( names, 1, most - 2 ) .. ".."
			end
			text( names, left + 4, left + width - 4, y + small + normal, CoD.fonts.ExtraSmall, small, CoD.offWhite, 0.6 )
		else
			text( "-", left, left + width, y + small, CoD.fonts.Default, normal, CoD.offWhite, 0.35 )
		end
	end
	-- (No list from the helper: say so, quietly.)
	if room == nil and (CoD.BFRRecordsData == nil) then
		heading:setText( "WORLD RECORDS   " .. name .. "   (no records list: is the records helper running?)" )
	end
end

S.Wrap = function ()
	if LUI.createMenu.DemoControls ~= nil and not S.Wrapped.DemoControls then
		S.Wrapped.DemoControls = true
		local stock = LUI.createMenu.DemoControls
		LUI.createMenu.DemoControls = function ( controller )
			-- (The game's own, as it makes it: one bar, Theater's controls, kept so a clip being watched
			-- can hide it.)
			local ok, menu = pcall( function ()
				local m = CoD.Menu.NewSafeAreaFromState( "DemoControls", controller )
				local bar = LUI.UIElement.new()
				bar:setLeftRight( false, false, -246, 246 )
				bar:setTopBottom( false, true, -100, -6 )
				bar:setupDemoControls()
				m:addElement( bar )
				S.bar = bar
				return m
			end )
			if not ok or menu == nil then
				S.bar = nil
				menu = stock( controller )
			end
			pcall( S.AddToControls, menu, controller )
			return menu
		end
	end
	if LUI.createMenu.Demo_Save_Popup ~= nil and not S.Wrapped.Demo_Save_Popup then
		S.Wrapped.Demo_Save_Popup = true
		LUI.createMenu.Demo_Save_Popup = function ( controller )
			return S.SavePopup( controller )
		end
	end
	if LUI.createMenu.DemoInGameEnd ~= nil and not S.Wrapped.DemoInGameEnd then
		S.Wrapped.DemoInGameEnd = true
		LUI.createMenu.DemoInGameEnd = function ( controller )
			return S.LeavePopup( controller )
		end
	end
	if LUI.createMenu.Scoreboard ~= nil and not S.Wrapped.Scoreboard then
		S.Wrapped.Scoreboard = true
		local stock = LUI.createMenu.Scoreboard
		LUI.createMenu.Scoreboard = function ( controller )
			local menu = stock( controller )
			pcall( S.AddRecords, menu, controller )
			return menu
		end
	end
	-- The match's D-pad binds (the extra Use button, bfr_use_button, and the downed-menu D-pad) on every
	-- PC in the game. The host's lobby puts them in at Start Match, but a player who joined with
	-- "connect <ip>" never went through a lobby and still had the main menu's plain binds, so their Use
	-- button did nothing. The perks HUD is made for each player at the start of every match: the binds
	-- go in then (ingamemenus.lua's BFRDpad, made to apply even if it thinks they're in already).
	if LUI.createMenu.PerksArea ~= nil and not S.Wrapped.PerksArea then
		S.Wrapped.PerksArea = true
		local stock = LUI.createMenu.PerksArea
		LUI.createMenu.PerksArea = function ( controller )
			local menu = stock( controller )
			pcall( function ()
				if CoD.isZombie == true and CoD.InGameMenu ~= nil and CoD.InGameMenu.BFRDpad ~= nil and UIExpression.IsDemoPlaying( controller ) == 0 then
					CoD.InGameMenu.BFRDpadPlain = true
					CoD.InGameMenu.BFRDpad( controller, false )
				end
			end )
			return menu
		end
	end
	if LUI.createMenu.Demo_InGame ~= nil and not S.Wrapped.Demo_InGame then
		S.Wrapped.Demo_InGame = true
		local stock = LUI.createMenu.Demo_InGame
		LUI.createMenu.Demo_InGame = function ( controller )
			if S.Viewing() then
				local ok, view = pcall( S.ViewMenu, controller )
				if ok and view ~= nil then
					return view
				end
			end
			local menu = stock( controller )
			pcall( S.AddTimeline, menu, controller )
			pcall( S.AddMontage, menu, controller )
			return menu
		end
	end
end

S.AllWrapped = function ()
	return S.Wrapped.DemoControls and S.Wrapped.Demo_InGame and S.Wrapped.Demo_Save_Popup and S.Wrapped.DemoInGameEnd and S.Wrapped.Scoreboard and S.Wrapped.PerksArea
end

S.Wrap()
if not S.AllWrapped() and getmetatable( LUI.createMenu ) == nil then
	local watch = {}
	watch.__newindex = function ( menus, name, create )
		setmetatable( menus, nil )
		menus[name] = create
		S.Wrap()
		if not S.AllWrapped() then
			setmetatable( menus, watch )
		end
	end
	setmetatable( LUI.createMenu, watch )
end
