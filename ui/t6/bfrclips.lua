-- CLIPS: the main menu's clips page (loaded by mainlobby.lua). Two tabs:
--   MY CLIPS: the clips you've saved in Theater (Record in a film, then save it in the Keep Clip popup:
--     bfrfilmseek.lua). Watch, post to Community, take down, rename or delete each one.
--   COMMUNITY: the clips everyone has posted, newest or most liked first (the clip of the week on top of most liked).
--     Watch, like or render any of them.
-- Both tabs show either clips or montages (Back / Tab, or a click on CLIPS / MONTAGES: CoD.BFR.clipKind).
-- Each row has its room's picture. RENDER VIDEO makes a video of a clip (bfrfilmseek.lua plays it frame by
-- frame, the helper saves it in BFR clips\videos).
-- The records helper keeps the list (bfrclipsdata.lua in the mod's ui\t6 folder: CoD.BFRClipsData, read
-- again every second while the page is open) and does what's asked of it: the page sends it a command in
-- the dvar bfr_clip_cmd ("stamp;verb;id;more"), written to players\bfr_clips.cfg.
-- A clip plays its film, run on to where the clip starts and stopped where it ends (bfr_clip_play).
-- A montage (Save Montage in a film's Esc menu: the clips kept there, joined by the game into a film of
-- their own) is a clip of its own short film, from its start to its end. One made from a world record's
-- film can go on that record (POST TO RECORD, for the record's players): the Leaderboards' Watch box then
-- has WATCH MONTAGE.


CoD.BFR.ClipsPage = {
	rows = 7,
	right = 1020,
	thumbW = 72,
	titleLeft = 84,
	statusLeft = 520,
	lengthLeft = 720,
	dateLeft = 860,
	-- (Everyone's: posted by, likes, length, date.)
	authorLeft = 440,
	likesLeft = 630,
	lengthLeft2 = 740
}

CoD.BFR.Gold = { r = 1, g = 0.78, b = 0.25 }

-- A clip's picture: its room's picture of its zone (the rooms' own, in mod.ff), or nil.
CoD.BFR.ClipPicture = function ( c )
	if c == nil or c.room == nil or c.room == "" or CoD.BFR.Rooms == nil then
		return nil
	end
	local name = string.upper( c.room )
	for i = 1, #CoD.BFR.Rooms, 1 do
		local room = CoD.BFR.Rooms[i]
		if room.name == name then
			local images = room.zoneImages or {}
			local n = 1
			local zone = c.zone or ""
			for z in string.gmatch( room.zones or "", "[^,]+" ) do
				if string.gsub( z, "^%s+", "" ) == zone then
					break
				end
				n = n + 1
			end
			return images[n] or images[1] or room.listImage
		end
	end
	return nil
end

CoD.BFR.LoadClips = function ()
	CoD.BFRClipsData = nil
	if package ~= nil and package.loaded ~= nil then
		package.loaded["T6.BFRClipsData"] = nil
		-- (The game keeps loaded files under their names in small letters: that one is cleared too.)
		package.loaded["t6.bfrclipsdata"] = nil
	end
	pcall( require, "T6.BFRClipsData" )
	if CoD.BFRClipsData ~= nil then
		CoD.BFR.lastClips = CoD.BFRClipsData
	end
	return CoD.BFR.lastClips
end

-- Sends the helper a command: post, unpost, delete, rename (more = the new name) or get (download).
CoD.BFR.ClipCommand = function ( controller, verb, id, more )
	local rnd = 0
	pcall( function ()
		rnd = math.random( 100000, 999999 )
	end )
	-- (time.sequence, so the helper does them in order even when the menu's time stands still.)
	CoD.BFR.clipCmdSeq = ((CoD.BFR.clipCmdSeq or 0) + 1) % 1000
	local value = tostring( Engine.CurrentGameTime() ) .. "." .. string.format( "%03d", CoD.BFR.clipCmdSeq ) .. "x" .. tostring( rnd ) .. ";" .. verb .. ";" .. id .. ";" .. (more or "")
	-- (8 slots, used in turn, so two sent close together both reach the helper.)
	CoD.BFR.clipCmdSlot = ((CoD.BFR.clipCmdSlot or tonumber( UIExpression.DvarString( nil, "bfr_clip_cmd_n" ) ) or 0) % 8) + 1
	Engine.Exec( controller, "set bfr_clip_cmd_n " .. CoD.BFR.clipCmdSlot )
	Engine.Exec( controller, "seta bfr_clip_cmd" .. CoD.BFR.clipCmdSlot .. " \"" .. value .. "\"" )
	Engine.Exec( controller, "writeconfig bfr_clips.cfg" )
end

CoD.BFR.OpenClips = function ( menu, event )
	CoD.BFR.LoadClips()
	-- (What was new this visit: posts after this, seen once COMMUNITY is open; see CoD.BFR.TvLook.)
	CoD.BFR.tvSeenBefore = nil
	CoD.BFR.clipTab = CoD.BFR.clipTab or 1
	if CoD.BFR.clipKind == nil and UIExpression.DvarString( nil, "bfr_clips_kind" ) == "montages" then
		CoD.BFR.clipKind = "montages"
	end
	if CoD.BFR.clipGroup == nil then
		local g = UIExpression.DvarString( nil, "bfr_clips_group" )
		if g == "game" or g == "room" then
			CoD.BFR.clipGroup = g
		end
	end
	menu:openMenu( "BFRClips", event.controller )
	menu:close()
end

-- The clips on a tab (1 mine, 2 everyone's).
-- (Deleted and renamed clips show so straight away, before the helper has caught up.)
CoD.BFR.clipsGone = CoD.BFR.clipsGone or {}
CoD.BFR.clipsRenamed = CoD.BFR.clipsRenamed or {}
CoD.BFR.ClipList = function ( tab, anyKind )
	local data = CoD.BFR.lastClips or {}
	local montages = CoD.BFR.clipKind == "montages"
	local all = data.mine or {}
	if tab == 2 then
		all = data.everyone or {}
	end
	local list = {}
	for i = 1, #all, 1 do
		local c = all[i]
		if not (tab == 1 and CoD.BFR.clipsGone[c.id]) and (anyKind == true or (c.montage == true) == montages) then
			local name = CoD.BFR.clipsRenamed[c.id]
			if name ~= nil then
				c.title = name
			end
			c.order = i
			table.insert( list, c )
		end
	end
	if tab == 2 then
		local top = CoD.BFR.clipSort == "top"
		table.sort( list, function ( a, b )
			if (a.week == true) ~= (b.week == true) then
				return a.week == true
			end
			if top and (a.likes or 0) ~= (b.likes or 0) then
				return (a.likes or 0) > (b.likes or 0)
			end
			return a.order < b.order
		end )
	elseif (CoD.BFR.clipGroup or "none") ~= "none" then
		CoD.BFR.GroupClips( list, CoD.BFR.clipGroup )
	end
	return list
end

-- My Clips' grouping (Y / S, or a click on it): "none" (newest first), "game" (by the game, the film,
-- each clip came from) or "room" (by room and zone). Kept in bfr_clips_group for coming back from a film.
CoD.BFR.ClipGroups = { { "none", "NOT GROUPED" }, { "game", "GROUPED BY GAME" }, { "room", "GROUPED BY ROOM" } }
CoD.BFR.ClipGroupName = function ()
	local g = CoD.BFR.clipGroup or "none"
	for n = 1, #CoD.BFR.ClipGroups, 1 do
		if CoD.BFR.ClipGroups[n][1] == g then
			return CoD.BFR.ClipGroups[n][2], n
		end
	end
	return CoD.BFR.ClipGroups[1][2], 1
end

CoD.BFR.ClipGroupStep = function ( menu )
	local name, n = CoD.BFR.ClipGroupName()
	CoD.BFR.clipGroup = CoD.BFR.ClipGroups[n % #CoD.BFR.ClipGroups + 1][1]
	Engine.SetDvar( "bfr_clips_group", CoD.BFR.clipGroup )
	menu.bfrClipPick = 0
	menu.bfrClipPage = 1
	Engine.PlaySound( "cac_grid_nav" )
	menu:addElement( LUI.UITimer.new( 1, "bfr_clips_redraw", true ) )
end

CoD.BFR.MonthNames = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }

-- The game a clip came from: its film's name (a cut clip or montage keeps its source film's in mfilm),
-- and words for it. Theater names a game's film after when it started ("..._11_25_2026_16_50").
CoD.BFR.ClipGame = function ( c )
	local film = c.mfilm
	if film == nil or film == "" then
		film = c.film or ""
		if string.find( film, "^bfr_cut_" ) or string.find( film, "^bfr_mtg_" ) then
			film = c.rec or film
		end
	end
	local words = nil
	if string.find( film, "^bfr_wr_" ) or string.find( film, "^bfr_wrm_" ) then
		words = "World record game"
	elseif string.find( film, "^bfr_my_" ) then
		words = "Your best game"
	else
		local mo, d, y, h, mi = string.match( film, "_(%d+)_(%d+)_(%d%d%d%d)_(%d+)_(%d+)$" )
		if mo ~= nil and CoD.BFR.MonthNames[tonumber( mo )] ~= nil then
			words = "Game of " .. CoD.BFR.MonthNames[tonumber( mo )] .. " " .. tonumber( d ) .. ", " .. string.format( "%d:%02d", tonumber( h ), tonumber( mi ) )
		end
	end
	return film, words or (c.date and ("Game of " .. c.date)) or "Game"
end

CoD.BFR.ClipWhere = function ( c )
	local where = c.room or ""
	if c.zone ~= nil and c.zone ~= "" then
		where = where .. " / " .. c.zone
	end
	if where == "" then
		where = c.map or ""
	end
	return where
end

-- The list grouped (My Clips): each clip's group key and heading, groups in the order of their newest
-- clip, newest first inside each.
CoD.BFR.GroupClips = function ( list, by )
	local first = {}
	for i = 1, #list, 1 do
		local c = list[i]
		if by == "game" then
			local film, words = CoD.BFR.ClipGame( c )
			c.groupKey = film
			c.groupName = string.upper( CoD.BFR.ClipWhere( c ) ) .. "   " .. words
		else
			c.groupKey = CoD.BFR.ClipWhere( c )
			c.groupName = string.upper( c.groupKey )
		end
		if first[c.groupKey] == nil then
			first[c.groupKey] = i
		end
	end
	table.sort( list, function ( a, b )
		if a.groupKey ~= b.groupKey then
			return first[a.groupKey] < first[b.groupKey]
		end
		return a.order < b.order
	end )
	return list
end

-- Which rows go on which page: 7 clip rows' worth of room each, a group's heading taking a thinner
-- row (and again at the top of a page it carries on to). pageOf[i]: the page clip i is on.
CoD.BFR.ClipPages = function ( list, grouped )
	local p = CoD.BFR.ClipsPage
	local rowHeight = CoD.textSize.Default + CoD.textSize.ExtraSmall + 10
	local headHeight = CoD.textSize.ExtraSmall + 12
	local room = p.rows * rowHeight
	local pages = { {} }
	local pageOf = {}
	local used = 0
	local last = nil
	for i = 1, #list, 1 do
		local c = list[i]
		local head = grouped and (c.groupKey ~= last or used == 0)
		local need = rowHeight
		if head then
			need = need + headHeight
		end
		if room < used + need and used > 0 then
			table.insert( pages, {} )
			used = 0
			head = grouped
			need = rowHeight
			if head then
				need = need + headHeight
			end
		end
		local page = pages[#pages]
		if head then
			local more = c.groupKey == last
			table.insert( page, { head = true, name = c.groupName, more = more } )
		end
		table.insert( page, { index = i } )
		pageOf[i] = #pages
		used = used + need
		last = c.groupKey
	end
	return pages, pageOf, rowHeight, headHeight
end

-- Everyone's: newest first, or most liked first.
CoD.BFR.ClipSort = function ( menu )
	if CoD.BFR.clipSort == "top" then
		CoD.BFR.clipSort = "new"
	else
		CoD.BFR.clipSort = "top"
	end
	CoD.BFR.clipTab = 2
	menu.bfrClipPick = 0
	menu.bfrClipPage = 1
	Engine.PlaySound( "cac_grid_nav" )
	menu:addElement( LUI.UITimer.new( 1, "bfr_clips_redraw", true ) )
end

LUI.createMenu.BFRClips = function ( controller )
	local menu = CoD.Menu.New( "BFRClips" )
	menu.m_ownerController = controller
	menu:setPreviousMenu( "MainLobby" )
	menu:addTitle( "BFR TV" )
	CoD.BFR.clipsMenu = menu
	menu:addBackButton()
	menu.bfrClipPick = CoD.BFR.clipPickNext or 0
	CoD.BFR.clipPickNext = nil
	menu.bfrClipPage = 1

	menu:registerEventHandler( "bfr_clips_redraw", function ( self, event )
		CoD.BFR.DrawClips( self )
	end )
	-- The helper's list, read again every second: redrawn when it's changed (a post gone through, a
	-- clip downloaded, a new clip saved).
	menu:registerEventHandler( "bfr_clips_reload", function ( self, event )
		local was = CoD.BFR.lastClips and CoD.BFR.lastClips.updated
		CoD.BFR.LoadClips()
		local now = CoD.BFR.lastClips and CoD.BFR.lastClips.updated
		if now ~= was and self.occludedBy == nil then
			CoD.BFR.DrawClips( self )
		end
	end )
	menu:addElement( LUI.UITimer.new( 1000, "bfr_clips_reload", false ) )
	menu:registerEventHandler( "ui_keyboard_input", CoD.BFR.RenamedClip )
	menu:registerEventHandler( "bfr_clips_sort", function ( self, event )
		if self.occludedBy ~= nil then
			return
		elseif (CoD.BFR.clipTab or 1) == 1 then
			CoD.BFR.ClipGroupStep( self )
		else
			CoD.BFR.ClipSort( self )
		end
	end )
	-- (The game's own prompt takes the button, the key and a click; the button is read below too.)
	menu:registerEventHandler( "bfr_clips_kind", function ( self, event )
		if self.occludedBy == nil then
			CoD.BFR.ClipKind( self )
		end
	end )
	local madeK, promptK = pcall( CoD.ButtonPrompt.new, "select", "Clips / Montages", menu, "bfr_clips_kind", false, false, false, false, "TAB" )
	if madeK and promptK ~= nil then
		pcall( menu.addRightButtonPrompt, menu, promptK )
	end
	local made, prompt = pcall( CoD.ButtonPrompt.new, "alt2", "Group / Sort", menu, "bfr_clips_sort", false, false, false, false, "S" )
	if made and prompt ~= nil then
		pcall( menu.addRightButtonPrompt, menu, prompt )
	end
	-- The videos folder (RENDER VIDEO saves there): opened on the desktop by the helper.
	menu:registerEventHandler( "bfr_clips_videos", function ( self, event )
		if self.occludedBy == nil then
			CoD.BFR.ClipCommand( event.controller or controller, "openvideos", "videos", "" )
			CoD.BFR.ClipNote( "The videos folder opens on your desktop (Alt+Tab to it).", "VIDEOS" )
		end
	end )
	local madeV, promptV = pcall( CoD.ButtonPrompt.new, "alt1", "Videos folder", menu, "bfr_clips_videos", false, false, false, false, "V" )
	if madeV and promptV ~= nil then
		pcall( menu.addRightButtonPrompt, menu, promptV )
	end

	-- Left / right, LB / RB: the tabs. Up / down: the clips. A / Enter: the picked clip's options.
	local keys = LUI.UIElement.new()
	keys:setLeftRight( true, true, 0, 0 )
	keys:setTopBottom( true, true, 0, 0 )
	keys:registerEventHandler( "gamepad_button", function ( self, event )
		if event.down ~= true or menu.occludedBy ~= nil then
			return
		end
		if event.button == "shoulderl" or event.button == "left" or event.button == "shoulderr" or event.button == "right" then
			CoD.BFR.ClipTab( menu, 3 - (CoD.BFR.clipTab or 1) )
			return true
		end
		if event.button == "select" then
			menu:processEvent( {
				name = "bfr_clips_kind",
				controller = event.controller
			} )
			return true
		end
		if event.button == "alt1" then
			menu:processEvent( {
				name = "bfr_clips_videos",
				controller = event.controller
			} )
			return true
		end
		if event.button == "alt2" then
			menu:processEvent( {
				name = "bfr_clips_sort",
				controller = event.controller
			} )
			return true
		end
		local count = #CoD.BFR.ClipList( CoD.BFR.clipTab or 1 )
		local pick = menu.bfrClipPick or 0
		if count > 0 and event.button == "down" then
			CoD.BFR.PickClip( menu, math.min( pick + 1, count ) )
			return true
		elseif count > 0 and event.button == "up" then
			CoD.BFR.PickClip( menu, math.max( pick - 1, 1 ) )
			return true
		elseif pick > 0 and event.button == "primary" then
			CoD.BFR.AskClip( menu, event.controller or controller )
			return true
		end
	end )
	menu:addElement( keys )

	CoD.BFR.DrawClips( menu )
	-- Test hook (unattended checks): +set bfr_test_render <clip id>,<fps>,<format> renders that clip of
	-- yours, as RENDER VIDEO does.
	local testRender = UIExpression.DvarString( nil, "bfr_test_render" )
	if testRender ~= "" then
		Engine.SetDvar( "bfr_test_render", "" )
		menu:registerEventHandler( "bfr_test_render_now", function ( self, event )
			local id, fps, format = string.match( testRender, "^([^,]+),(%d+),(%w+)$" )
			local list = CoD.BFR.ClipList( 1, true )
			for n = 1, #list, 1 do
				if list[n].id == id then
					Engine.SetDvar( "bfr_render_format", format )
					CoD.BFR.WatchClip( self, list[n], true, controller, tonumber( fps ) )
					return
				end
			end
		end )
		menu:addElement( LUI.UITimer.new( 3000, "bfr_test_render_now", true ) )
	end
	-- Test hook (unattended checks): +set bfr_test_kbd <ms> opens the rename box on the first clip then.
	-- (The value: how long to wait, in ms.)
	local testKbd = tonumber( UIExpression.DvarString( nil, "bfr_test_kbd" ) or "" )
	if testKbd ~= nil then
		Engine.SetDvar( "bfr_test_kbd", "" )
		menu:registerEventHandler( "bfr_test_kbd_now", function ( self, event )
			local list = CoD.BFR.ClipList( 1 )
			if list[1] ~= nil then
				CoD.BFR.RenameClip( controller, list[1] )
			end
		end )
		menu:addElement( LUI.UITimer.new( testKbd, "bfr_test_kbd_now", true ) )
	end
	Engine.PlaySound( "cac_loadout_edit_sel" )
	return menu
end

CoD.BFR.ClipTab = function ( menu, tab )
	if tab == CoD.BFR.clipTab then
		return
	end
	CoD.BFR.clipTab = tab
	menu.bfrClipPick = 0
	menu.bfrClipPage = 1
	Engine.PlaySound( "cac_grid_nav" )
	-- (Drawn a moment later, outside the key press or click that asked for it.)
	menu:addElement( LUI.UITimer.new( 1, "bfr_clips_redraw", true ) )
end

-- Clips or montages, on both tabs (kept in bfr_clips_kind for coming back from watching one).
CoD.BFR.ClipKind = function ( menu, kind )
	if kind == nil then
		kind = "montages"
		if CoD.BFR.clipKind == "montages" then
			kind = "clips"
		end
	end
	if kind == (CoD.BFR.clipKind or "clips") then
		return
	end
	CoD.BFR.clipKind = kind
	Engine.SetDvar( "bfr_clips_kind", kind )
	menu.bfrClipPick = 0
	menu.bfrClipPage = 1
	Engine.PlaySound( "cac_grid_nav" )
	menu:addElement( LUI.UITimer.new( 1, "bfr_clips_redraw", true ) )
end

-- The picked clip (i on the whole list): its row lit up, on whichever page it's on.
CoD.BFR.PickClip = function ( menu, i )
	local tab = CoD.BFR.clipTab or 1
	local list = CoD.BFR.ClipList( tab )
	local count = #list
	if i < 1 or count < i then
		return
	end
	local pages, pageOf = CoD.BFR.ClipPages( list, tab == 1 and (CoD.BFR.clipGroup or "none") ~= "none" )
	local page = pageOf[i] or 1
	if menu.bfrClipPick ~= i then
		Engine.PlaySound( "cac_grid_nav" )
	end
	menu.bfrClipPick = i
	if page ~= menu.bfrClipPage then
		menu.bfrClipPage = page
		menu:addElement( LUI.UITimer.new( 1, "bfr_clips_redraw", true ) )
		return
	end
	CoD.BFR.ShowClipPick( menu )
end

CoD.BFR.ShowClipPick = function ( menu )
	local rows = menu.bfrClipRows or {}
	for n = 1, #rows, 1 do
		local r = rows[n]
		local on = r.index == menu.bfrClipPick
		if on then
			r.title:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
		else
			r.title:setRGB( 1, 1, 1 )
		end
	end
	local pick = menu.bfrClipHighlight
	if pick == nil then
		return
	end
	pick:setAlpha( 0 )
	for n = 1, #rows, 1 do
		local r = rows[n]
		if r.index == menu.bfrClipPick then
			pick:setTopBottom( true, false, r.top, r.bottom )
			pick:setAlpha( 0.3 )
		end
	end
end

-- New on COMMUNITY: posts by others since you last looked there (bfr_tv_seen, kept in the mod's settings:
-- the newest post time seen then). Looking (COMMUNITY open) marks them seen; for the rest of this visit
-- they keep a NEW on their row, so you can tell which they were.
CoD.BFR.TvLook = function ( controller )
	if CoD.BFR.TvNewest == nil then
		return
	end
	if CoD.BFR.tvSeenBefore == nil then
		CoD.BFR.tvSeenBefore = CoD.BFR.TvSeen()
	end
	if CoD.BFR.TvSeen() < CoD.BFR.TvNewest() then
		Engine.Exec( controller or 0, "seta bfr_tv_seen " .. string.format( "%.0f", CoD.BFR.TvNewest() ) )
	end
end

CoD.BFR.TvIsNew = function ( c )
	local me = ""
	pcall( function ()
		me = UIExpression.GetSelfGamertag( 0 ) or ""
	end )
	return type( c.when ) == "number" and CoD.BFR.tvSeenBefore ~= nil and CoD.BFR.tvSeenBefore < c.when and c.author ~= me
end

-- A slow orange NEW: from fully on to faint and back.
CoD.BFR.AddNewTag = function ( parent, left, top, size )
	local tag = CoD.BFR.AddText( parent, "NEW", left, left + 60, top, CoD.fonts.ExtraSmall, size, CoD.BOIIOrange )
	local dim = false
	local function step()
		dim = not dim
		tag:beginAnimation( "bfr_new", 1100 )
		if dim then
			tag:setAlpha( 0.25 )
		else
			tag:setAlpha( 1 )
		end
	end
	tag:registerEventHandler( "transition_complete_bfr_new", function ( self, event )
		if event == nil or not event.interrupted then
			step()
		end
	end )
	step()
	return tag
end

-- (Where the tab's NEW goes: just past COMMUNITY.)
CoD.BFR.NewTagLeft = 168

-- The page: the two tabs, then a row per clip, 7 to a page.
CoD.BFR.DrawClips = function ( menu )
	local p = CoD.BFR.ClipsPage
	local tab = CoD.BFR.clipTab or 1
	local list = CoD.BFR.ClipList( tab )
	local data = CoD.BFR.lastClips or {}
	if menu.page ~= nil then
		menu.page:close()
	end
	local page = LUI.UIElement.new()
	page:setLeftRight( true, true, 0, 0 )
	page:setTopBottom( true, true, 0, 0 )
	menu:addElement( page )
	menu.page = page
	-- A dark backing behind the page, so the list reads cleanly over the bright background.
	local backing = LUI.UIImage.new()
	backing:setLeftRight( true, false, -24, p.right + 24 )
	backing:setTopBottom( true, false, CoD.textSize.Big + 10, 610 )
	backing:setRGB( 0, 0, 0 )
	backing:setAlpha( 0.45 )
	page:addElement( backing )
	menu.bfrClipRows = {}
	menu.bfrClipHighlight = nil

	local text = CoD.BFR.AddText
	local small = CoD.textSize.ExtraSmall
	local normal = CoD.textSize.Default
	local centre = LUI.Alignment.Center
	local top = CoD.textSize.Big + 25
	-- (On COMMUNITY: what's new is seen now.)
	if tab == 2 then
		CoD.BFR.TvLook( menu.m_ownerController or 0 )
	end
	local unseen = tab ~= 2 and CoD.BFR.TvNewest ~= nil and CoD.BFR.TvSeen() < CoD.BFR.TvNewest()

	-- The tabs: the one showing in white with an orange line under it, the other grey. A click on
	-- either picks it.
	local tabs = {
		{ name = "MY CLIPS", count = #CoD.BFR.ClipList( 1 ) },
		{ name = "COMMUNITY", count = #CoD.BFR.ClipList( 2 ) }
	}
	local tabWidth = 230
	for t = 1, 2, 1 do
		local left = (t - 1) * (tabWidth + 20)
		local on = t == tab
		local colour = CoD.BFR.Grey
		if on then
			colour = nil
		end
		text( page, tabs[t].name, left, left + tabWidth, top, CoD.fonts.Big, CoD.textSize.Condensed, colour )
		if t == 2 and unseen then
			CoD.BFR.AddNewTag( page, left + CoD.BFR.NewTagLeft, top + (CoD.textSize.Condensed - small) / 2, small )
		end
		text( page, tostring( tabs[t].count ), left, left + tabWidth, top + 4, CoD.fonts.Default, normal, CoD.BFR.Grey, LUI.Alignment.Right )
		local line = LUI.UIImage.new()
		line:setLeftRight( true, false, left, left + tabWidth )
		line:setTopBottom( true, false, top + CoD.textSize.Condensed + 6, top + CoD.textSize.Condensed + 9 )
		if on then
			line:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			line:setAlpha( 1 )
		else
			line:setRGB( 1, 1, 1 )
			line:setAlpha( 0.15 )
		end
		page:addElement( line )
		local spot = LUI.UIElement.new()
		spot:setLeftRight( true, false, left, left + tabWidth )
		spot:setTopBottom( true, false, top - 4, top + CoD.textSize.Condensed + 12 )
		spot:setHandleMouse( true )
		-- (Takes the press too: the game sends the release only to what took the press.)
		spot:registerEventHandler( "leftmousedown", function ( self, event )
			return true
		end )
		spot:registerEventHandler( "leftmouseup", function ( self, event )
			if event.inside then
				CoD.BFR.ClipTab( menu, t )
			end
			return true
		end )
		page:addElement( spot )
	end
	-- CLIPS / MONTAGES, right of the tabs: the one showing in white with an orange line.
	-- (On COMMUNITY, a steady NEW just after the other one's name when it has posts new to you: a new
	-- montage while you're on CLIPS. newLeft: where, past the name.)
	local kinds = { { "CLIPS", "clips", 90, 70 }, { "MONTAGES", "montages", 140, 115 } }
	local kindLeft = 2 * (tabWidth + 20) + 10
	local newOf = {}
	if tab == 2 then
		local all = CoD.BFR.ClipList( 2, true )
		for n = 1, #all, 1 do
			if CoD.BFR.TvIsNew( all[n] ) then
				if all[n].montage == true then
					newOf.montages = true
				else
					newOf.clips = true
				end
			end
		end
	end
	for k = 1, 2, 1 do
		local on = kinds[k][2] == (CoD.BFR.clipKind or "clips")
		local colour = CoD.BFR.Grey
		if on then
			colour = nil
		end
		local w = kinds[k][3]
		if not on and newOf[kinds[k][2]] then
			text( page, "NEW", kindLeft + kinds[k][4], kindLeft + kinds[k][4] + 40, top + 4 + (normal - small) / 2, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange )
		end
		text( page, kinds[k][1], kindLeft, kindLeft + w, top + 4, CoD.fonts.Default, normal, colour, centre )
		if on then
			local line = LUI.UIImage.new()
			line:setLeftRight( true, false, kindLeft + 8, kindLeft + w - 8 )
			line:setTopBottom( true, false, top + 4 + normal + 3, top + 4 + normal + 6 )
			line:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			page:addElement( line )
		end
		local spot = LUI.UIElement.new()
		spot:setLeftRight( true, false, kindLeft, kindLeft + w )
		spot:setTopBottom( true, false, top - 2, top + normal + 12 )
		spot:setHandleMouse( true )
		local kind = kinds[k][2]
		-- (Takes the press too: the game sends the release only to what took the press.)
		spot:registerEventHandler( "leftmousedown", function ( self, event )
			return true
		end )
		spot:registerEventHandler( "leftmouseup", function ( self, event )
			if event.inside then
				CoD.BFR.ClipKind( menu, kind )
			end
			return true
		end )
		page:addElement( spot )
		kindLeft = kindLeft + w
	end
	local switch = "LB / RB or arrows: switch tabs"
	if tab == 2 then
		local order = "NEWEST FIRST"
		if CoD.BFR.clipSort == "top" then
			order = "MOST LIKED FIRST"
		end
		text( page, order, 0, p.right, top + 10 - small - 6, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange, LUI.Alignment.Right )
	else
		-- My Clips: how they're grouped (Y / S or a click steps it), left of the videos link.
		local groupWords = CoD.BFR.ClipGroupName()
		local groupLink = text( page, groupWords, 0, p.right - 200, top + 10 - small - 6, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange, LUI.Alignment.Right )
		local groupSpot = LUI.UIElement.new()
		groupSpot:setLeftRight( true, false, p.right - 380, p.right - 200 )
		groupSpot:setTopBottom( true, false, top + 10 - small - 8, top + 8 )
		groupSpot:setHandleMouse( true )
		groupSpot:registerEventHandler( "leftmousedown", function ( self, event )
			return true
		end )
		groupSpot:registerEventHandler( "mouseenter", function ( self, event )
			groupLink:setRGB( 1, 1, 1 )
			return true
		end )
		groupSpot:registerEventHandler( "mouseleave", function ( self, event )
			groupLink:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			return true
		end )
		groupSpot:registerEventHandler( "leftmouseup", function ( self, event )
			if event.inside then
				CoD.BFR.ClipGroupStep( menu )
			end
			return true
		end )
		page:addElement( groupSpot )
		-- My Clips: where the rendered videos go, a click (or V / X) away.
		local link = text( page, "OPEN VIDEOS FOLDER", 0, p.right, top + 10 - small - 6, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange, LUI.Alignment.Right )
		local spot = LUI.UIElement.new()
		spot:setLeftRight( true, false, p.right - 180, p.right )
		spot:setTopBottom( true, false, top + 10 - small - 8, top + 8 )
		spot:setHandleMouse( true )
		-- (Takes the press too: the game sends the release only to what took the press.)
		spot:registerEventHandler( "leftmousedown", function ( self, event )
			return true
		end )
		spot:registerEventHandler( "mouseenter", function ( self, event )
			link:setRGB( 1, 1, 1 )
			return true
		end )
		spot:registerEventHandler( "mouseleave", function ( self, event )
			link:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			return true
		end )
		spot:registerEventHandler( "leftmouseup", function ( self, event )
			if event.inside then
				menu:processEvent( {
					name = "bfr_clips_videos",
					controller = event.controller or menu.m_ownerController
				} )
			end
			return true
		end )
		page:addElement( spot )
	end
	text( page, switch, 0, p.right, top + 10, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, LUI.Alignment.Right )
	top = top + CoD.textSize.Condensed + 28

	-- Nothing to show: what to do.
	if #list == 0 then
		local lines = {}
		local montages = CoD.BFR.clipKind == "montages"
		if tab == 1 and montages then
			lines = {
				"No montages yet.",
				"In Theater, keep two or more clips in a film, then pick Save Montage in its Esc menu:",
				"the montage shows up here, ready to watch or post for everyone."
			}
		elseif tab == 2 and montages and data.online ~= false then
			lines = {
				"Nobody has posted a montage yet.",
				"Post one of yours from My Clips and it shows up here for everyone."
			}
		elseif tab == 1 then
			lines = {
				"No clips yet.",
				"In Theater, play a film and press Record (R) to start and again to stop. Then pick a save",
				"in the Keep Clip box: the clip shows up here, ready to watch or post for everyone."
			}
		elseif data.online == false then
			lines = {
				"Can't get the Community page right now.",
				"Is the records helper running? It fetches them, and posts yours."
			}
		else
			lines = {
				"Nobody has posted a clip yet.",
				"Post one of yours from My Clips and it shows up here for everyone."
			}
		end
		text( page, lines[1], 0, p.right, top + 10, CoD.fonts.Default, normal )
		for n = 2, #lines, 1 do
			text( page, lines[n], 0, p.right, top + 10 + normal + 8 + (n - 2) * (small + 2), CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
		end
		return
	end

	-- Column headings.
	local last = "STATUS"
	if tab == 2 then
		last = "POSTED BY"
	end
	text( page, "CLIP", p.titleLeft, p.statusLeft, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	if tab == 1 then
		text( page, last, p.statusLeft, p.lengthLeft, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
		text( page, "LENGTH", p.lengthLeft, p.dateLeft, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	else
		text( page, last, p.authorLeft, p.likesLeft, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
		text( page, "LIKES", p.likesLeft, p.lengthLeft2, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
		text( page, "LENGTH", p.lengthLeft2, p.dateLeft, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	end
	text( page, "DATE", p.dateLeft, p.right, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	top = top + small + 6

	local grouped = tab == 1 and (CoD.BFR.clipGroup or "none") ~= "none"
	local layout, pageOf, rowHeight, headHeight = CoD.BFR.ClipPages( list, grouped )
	local pages = #layout
	local index = math.min( math.max( menu.bfrClipPage or 1, 1 ), pages )
	menu.bfrClipPage = index
	local first = nil
	local lastRow = 0
	local pick = LUI.UIImage.new()
	pick:setLeftRight( true, false, -8, p.right + 8 )
	pick:setTopBottom( true, false, 0, 0 )
	pick:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	pick:setAlpha( 0 )
	local shade = 0
	for n = 1, #layout[index], 1 do
		local item = layout[index][n]
		if item.head then
			-- A group's heading: its name in orange on a thin strip ("(more)" where it carries on).
			local strip = LUI.UIImage.new()
			strip:setLeftRight( true, false, -8, p.right + 8 )
			strip:setTopBottom( true, false, top + 2, top + headHeight - 2 )
			strip:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			strip:setAlpha( 0.12 )
			page:addElement( strip )
			local name = item.name
			if item.more then
				name = name .. "   (more)"
			end
			CoD.BFR.FitText( page, name, 0, p.right, top + 6, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange )
			top = top + headHeight
		end
		if item.index ~= nil then
		local i = item.index
		first = first or i
		lastRow = i
		shade = shade + 1
		local c = list[i]
		local bar = LUI.UIImage.new()
		bar:setLeftRight( true, false, -8, p.right + 8 )
		bar:setTopBottom( true, false, top, top + rowHeight - 2 )
		bar:setRGB( 0, 0, 0 )
		if shade % 2 == 1 then
			bar:setAlpha( 0.55 )
		else
			bar:setAlpha( 0.3 )
		end
		page:addElement( bar )
		local mid = top + (rowHeight - normal) / 2
		-- The room's picture (the map's name in its place without one).
		local thumbH = rowHeight - 8
		local picture = CoD.BFR.ClipPicture( c )
		local thumb = LUI.UIImage.new()
		thumb:setLeftRight( true, false, 0, p.thumbW )
		thumb:setTopBottom( true, false, top + 3, top + 3 + thumbH )
		if picture ~= nil then
			thumb:setImage( RegisterMaterial( picture ) )
		else
			thumb:setRGB( 0.2, 0.2, 0.2 )
			thumb:setAlpha( 0.8 )
		end
		page:addElement( thumb )
		if c.week == true and tab == 2 then
			local edge = LUI.UIImage.new()
			edge:setLeftRight( true, false, -8, -4 )
			edge:setTopBottom( true, false, top, top + rowHeight - 2 )
			edge:setRGB( CoD.BFR.Gold.r, CoD.BFR.Gold.g, CoD.BFR.Gold.b )
			page:addElement( edge )
		end
		local titleRight = p.statusLeft - 10
		if tab == 2 then
			titleRight = p.authorLeft - 10
		end
		local title = CoD.BFR.FitText( page, c.title or "", p.titleLeft, titleRight, top + 4, CoD.fonts.Default, normal )
		local where = CoD.BFR.ClipWhere( c )
		-- (Under the title: NEW in orange first if it's new to you, then CLIP OF THE WEEK in gold or the
		-- room in grey.)
		local whereLeft = p.titleLeft
		if tab == 2 and CoD.BFR.TvIsNew( c ) then
			text( page, "NEW", p.titleLeft, p.titleLeft + 50, top + 4 + normal, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange )
			whereLeft = p.titleLeft + 42
		end
		if c.week == true and tab == 2 then
			text( page, "CLIP OF THE WEEK   " .. string.upper( where ), whereLeft, titleRight, top + 4 + normal, CoD.fonts.ExtraSmall, small, CoD.BFR.Gold )
		else
			text( page, string.upper( where ), whereLeft, titleRight, top + 4 + normal, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
		end
		if tab == 1 then
			local status, colour = CoD.BFR.ClipStatus( c )
			text( page, status, p.statusLeft, p.lengthLeft, mid, CoD.fonts.Default, normal, colour, centre )
			text( page, c.length or "", p.lengthLeft, p.dateLeft, mid, CoD.fonts.Default, normal, nil, centre )
		else
			text( page, c.author or "", p.authorLeft, p.likesLeft, mid, CoD.fonts.Default, normal, nil, centre )
			local likeColour = CoD.BFR.Grey
			if c.liked == true then
				likeColour = CoD.BOIIOrange
			end
			text( page, tostring( c.likes or 0 ), p.likesLeft, p.lengthLeft2, mid, CoD.fonts.Default, normal, likeColour, centre )
			text( page, c.length or "", p.lengthLeft2, p.dateLeft, mid, CoD.fonts.Default, normal, nil, centre )
		end
		text( page, c.date or "", p.dateLeft, p.right, mid, CoD.fonts.Default, normal, CoD.BFR.Grey, centre )
		table.insert( menu.bfrClipRows, {
			index = i,
			top = top,
			bottom = top + rowHeight - 2,
			title = title
		} )
		top = top + rowHeight
		end
	end
	first = first or 1
	page:addElement( pick )
	menu.bfrClipHighlight = pick

	-- Each row: the mouse picks it, a click opens its options.
	for n = 1, #menu.bfrClipRows, 1 do
		local r = menu.bfrClipRows[n]
		local spot = LUI.UIElement.new()
		spot:setLeftRight( true, false, -8, p.right + 8 )
		spot:setTopBottom( true, false, r.top, r.bottom )
		spot:setHandleMouse( true )
		-- (Takes the press too: the game sends the release only to what took the press.)
		spot:registerEventHandler( "leftmousedown", function ( self, event )
			return true
		end )
		spot:registerEventHandler( "mouseenter", function ( self, event )
			CoD.BFR.PickClip( menu, r.index )
			return true
		end )
		spot:registerEventHandler( "leftmouseup", function ( self, event )
			if event.inside then
				CoD.BFR.PickClip( menu, r.index )
				CoD.BFR.AskClip( menu, event.controller or menu.m_ownerController )
			end
			return true
		end )
		page:addElement( spot )
	end

	CoD.BFR.DrawRenderLine( page, data.render )
	local hint = "Pick a clip to watch, like or render it"
	if tab == 1 then
		hint = "Pick a clip to watch, render, post, rename or delete it"
	end
	text( page, hint, 0, p.right, top + 10, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange )
	if pages > 1 then
		text( page, "Page " .. index .. " of " .. pages, 0, p.right, top + 10, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, LUI.Alignment.Right )
	end
	-- (On a controller one is always picked: the first, to begin with.)
	if (menu.bfrClipPick or 0) < first or lastRow < (menu.bfrClipPick or 0) then
		if CoD.useController then
			menu.bfrClipPick = first
		else
			menu.bfrClipPick = 0
		end
	end
	CoD.BFR.ShowClipPick( menu )
end

-- The last video made (or being made), at the bottom of the page.
CoD.BFR.DrawRenderLine = function ( page, r )
	if r == nil then
		return
	end
	local words = nil
	local colour = CoD.BFR.Grey
	if r.state == "rendering" then
		words = "Rendering " .. r.title .. ":  " .. tostring( r.done or 0 ) .. " of " .. tostring( r.total or 0 ) .. " frames"
		colour = CoD.BOIIOrange
	elseif r.state == "saving" then
		words = "Saving the video of " .. r.title .. "..."
		colour = CoD.BOIIOrange
	elseif r.state == "done" then
		words = "Video saved: BFR clips\\videos\\" .. (r.file or "") .. "   (V opens the folder)"
	elseif r.state == "failed" then
		words = "Couldn't make the video of " .. r.title .. ". Try rendering it again."
		colour = { r = 0.85, g = 0.35, b = 0.3 }
	end
	if words ~= nil then
		CoD.BFR.AddText( page, words, 0, CoD.BFR.ClipsPage.right, 580, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, colour )
	end
end

-- A clip of yours: posted, being posted or taken down, its film missing, or just saved.
CoD.BFR.ClipStatus = function ( c )
	if c.ready == false then
		return "No film", { r = 0.85, g = 0.35, b = 0.3 }
	elseif c.working ~= nil and c.working ~= "" then
		return c.working, CoD.BFR.Grey
	elseif c.onrecord == true then
		return "On the record", CoD.BOIIOrange
	elseif c.posted == true then
		return "Posted", CoD.BOIIOrange
	end
	if c.montage == true then
		return "Montage", CoD.BFR.Grey
	end
	return "Saved", CoD.BFR.Grey
end

-- The picked clip's options.
CoD.BFR.AskClip = function ( menu, controller )
	local list = CoD.BFR.ClipList( CoD.BFR.clipTab or 1 )
	local c = list[menu.bfrClipPick or 0]
	if c == nil or menu.occludedBy ~= nil then
		return
	end
	CoD.BFR.askClip = c
	CoD.BFR.askClipTab = CoD.BFR.clipTab or 1
	CoD.BFR.clipsMenu = menu
	menu:openPopup( "BFRClipOptions", controller )
end

LUI.createMenu.BFRClipOptions = function ( controller )
	local c = CoD.BFR.askClip
	local mine = CoD.BFR.askClipTab == 1
	local popup = CoD.Menu.NewMediumPopup( "BFRClipOptions" )
	popup.m_ownerController = controller
	popup:addTitle( CoD.BFR.Shorten( string.upper( c.title or "CLIP" ), CoD.fonts.Big, CoD.textSize.Big, 560 ) )
	popup:addBackButton()
	local top = CoD.textSize.Big + 20
	local line = CoD.textSize.Default
	local where = c.room or c.map or ""
	if c.zone ~= nil and c.zone ~= "" then
		where = where .. " / " .. c.zone
	end
	CoD.BFR.AddText( popup, where, 0, 520, top, CoD.fonts.Default, line )
	local picture = CoD.BFR.ClipPicture( c )
	if picture ~= nil then
		local frame = LUI.UIImage.new()
		frame:setLeftRight( true, false, 576, 924 )
		frame:setTopBottom( true, false, 6, 214 )
		frame:setRGB( 0, 0, 0 )
		frame:setAlpha( 0.6 )
		popup:addElement( frame )
		local image = LUI.UIImage.new()
		image:setLeftRight( true, false, 580, 920 )
		image:setTopBottom( true, false, 10, 210 )
		image:setImage( RegisterMaterial( picture ) )
		popup:addElement( image )
	end
	local about = (c.length or "") .. "   " .. (c.date or "")
	if not mine and c.author ~= nil then
		about = "Posted by " .. c.author .. "   " .. about
	end
	if c.montage == true then
		about = "Montage   " .. about
	end
	CoD.BFR.AddText( popup, about, 0, 520, top + line + 4, CoD.fonts.Default, line, CoD.BFR.Grey )
	local buttons = { { "WATCH", "bfr_clip_watch" }, { "RENDER VIDEO", "bfr_clip_render" } }
	if not mine then
		local likes = " (" .. tostring( c.likes or 0 ) .. ")"
		if c.liked == true then
			table.insert( buttons, 2, { "UNLIKE" .. likes, "bfr_clip_unlike" } )
		else
			table.insert( buttons, 2, { "LIKE" .. likes, "bfr_clip_like" } )
		end
	end
	if mine then
		if c.posted == true then
			table.insert( buttons, { "TAKE DOWN FROM COMMUNITY", "bfr_clip_unpost" } )
		else
			table.insert( buttons, { "POST TO COMMUNITY", "bfr_clip_post" } )
		end
		-- (A montage of a world record's film, for that record's players: on the record, or off it.)
		if c.montage == true and c.rec ~= nil and CoD.BFR.NameIn( UIExpression.GetSelfGamertag( controller ), c.recnames ) then
			if c.onrecord == true then
				table.insert( buttons, { "TAKE OFF THE RECORD", "bfr_clip_unrecord" } )
			else
				table.insert( buttons, { "POST TO RECORD", "bfr_clip_record" } )
			end
		end
		table.insert( buttons, { "RENAME", "bfr_clip_rename" } )
		table.insert( buttons, { "DELETE", "bfr_clip_delete" } )
	end
	local listTop = top + line * 2 + 30
	local list = CoD.ButtonList.new( {
		leftAnchor = true,
		rightAnchor = false,
		left = 0,
		right = 420,
		topAnchor = true,
		bottomAnchor = false,
		top = listTop,
		bottom = listTop + CoD.CoD9Button.Height * #buttons
	} )
	popup:addElement( list )
	for n = 1, #buttons, 1 do
		local b = list:addButton( buttons[n][1] )
		b:setActionEventName( buttons[n][2] )
		if n == 1 then
			b:processEvent( {
				name = "gain_focus"
			} )
		end
	end
	local busy = c.working ~= nil and c.working ~= ""
	local note = function ( words )
		popup:goBack( controller )
		CoD.BFR.ClipNote( words )
	end
	popup:registerEventHandler( "bfr_clip_watch", function ( self, event )
		self:addElement( LUI.UITimer.new( 1, "bfr_clip_watch_now", true ) )
	end )
	popup:registerEventHandler( "bfr_clip_watch_now", function ( self, event )
		CoD.BFR.WatchClip( self, c, mine, controller )
	end )
	-- (A like shows at once; the helper tells the sheet.)
	local like = function ( on )
		CoD.BFR.ClipCommand( controller, "like", c.id, on and "1" or "0" )
		if on ~= (c.liked == true) then
			c.likes = math.max( 0, (c.likes or 0) + (on and 1 or -1) )
		end
		c.liked = on
		popup:goBack( controller )
		if CoD.BFR.clipsMenu ~= nil then
			CoD.BFR.DrawClips( CoD.BFR.clipsMenu )
		end
	end
	popup:registerEventHandler( "bfr_clip_like", function ( self, event )
		like( true )
	end )
	popup:registerEventHandler( "bfr_clip_unlike", function ( self, event )
		like( false )
	end )
	popup:registerEventHandler( "bfr_clip_render", function ( self, event )
		if mine and c.ready == false then
			note( "This clip's film is missing, so it can't be rendered." )
			return
		end
		CoD.BFR.renderClip = c
		CoD.BFR.renderMine = mine
		self:goBack( controller )
		if CoD.BFR.FfmpegState() == "no" then
			CoD.BFR.ffmpegNext = "BFRClipFormat"
			CoD.BFR.clipsMenu:openPopup( "BFRGetFfmpeg", controller )
		else
			CoD.BFR.clipsMenu:openPopup( "BFRClipFormat", controller )
		end
	end )
	popup:registerEventHandler( "bfr_clip_post", function ( self, event )
		if busy then
			return
		end
		CoD.BFR.ClipCommand( controller, "post", c.id, UIExpression.GetSelfGamertag( controller ) )
		note( "Posting. It shows up in Community in a moment." )
	end )
	popup:registerEventHandler( "bfr_clip_unpost", function ( self, event )
		if busy then
			return
		end
		CoD.BFR.ClipCommand( controller, "unpost", c.id, "" )
		note( "Taking it down from Community. It stays in My Clips." )
	end )
	popup:registerEventHandler( "bfr_clip_record", function ( self, event )
		if busy then
			return
		end
		CoD.BFR.ClipCommand( controller, "record", c.id, UIExpression.GetSelfGamertag( controller ) )
		note( "Posting it to " .. (c.rec or "the record") .. ". It shows on the Leaderboards in a minute." )
	end )
	popup:registerEventHandler( "bfr_clip_unrecord", function ( self, event )
		if busy then
			return
		end
		CoD.BFR.ClipCommand( controller, "unrecord", c.id, "" )
		note( "Taking it off the record. It stays in My Clips." )
	end )
	popup:registerEventHandler( "bfr_clip_rename", function ( self, event )
		self:goBack( controller )
		CoD.BFR.RenameClip( controller, c )
	end )
	popup:registerEventHandler( "bfr_clip_delete", function ( self, event )
		self:goBack( controller )
		CoD.BFR.clipsMenu:openPopup( "BFRClipDelete", controller )
	end )
	Engine.PlaySound( "cac_loadout_edit_sel" )
	return popup
end

-- Rename: the game's own typing box (it works in the main menu, not in a film), of the kind that takes
-- the longest name (CoD.BFR.ClipKeyboardType), titled "Name your clip" (below). What's typed comes back
-- to the CLIPS page as ui_keyboard_input; the new name shows straight away, and the helper renames the
-- clip (on Community too, if it's posted). Names are cut to 40 (CleanClipTitle).
-- (Tested 2026-11-26: the class name type takes 15, this one, the Twitter name, 40 and more, spaces too.)
CoD.BFR.ClipKeyboardType = CoD.KEYBOARD_TYPE_TWITTER_USER or 15
CoD.BFR.RenameClip = function ( controller, c )
	CoD.BFR.renaming = c
	local kind = tonumber( UIExpression.DvarString( nil, "bfr_test_kbd_type" ) or "" ) or CoD.BFR.ClipKeyboardType
	Engine.Exec( controller, "ui_keyboard_new " .. tostring( kind ) )
end

-- The typing box (the game's KeyboardTextField popup) titles itself from its type: while a clip is being
-- renamed it says so instead.
if CoD.KeyboardTextField ~= nil and CoD.KeyboardTextField.Update ~= nil and not CoD.BFR.wrappedKeyboard then
	CoD.BFR.wrappedKeyboard = true
	local stockUpdate = CoD.KeyboardTextField.Update
	CoD.KeyboardTextField.Update = function ( menu, event )
		local result = stockUpdate( menu, event )
		if CoD.BFR.renaming ~= nil and menu.header ~= nil then
			menu.header:setText( "Name your clip" )
		end
		return result
	end
end

CoD.BFR.RenamedClip = function ( menu, event )
	local c = CoD.BFR.renaming
	CoD.BFR.renaming = nil
	if c == nil or event.input == nil then
		return true
	end
	local name = CoD.BFR.CleanClipTitle( event.input )
	if name ~= "" and name ~= c.title then
		CoD.BFR.ClipCommand( event.controller or menu.m_ownerController, "rename", c.id, name )
		CoD.BFR.clipsRenamed[c.id] = name
		CoD.BFR.DrawClips( menu )
	end
	return true
end

-- A clip's name cut short with ".." where it's wider than width at that font and size (names can be 40
-- letters long).
CoD.BFR.Shorten = function ( words, font, size, width )
	words = tostring( words or "" )
	-- (GetTextDimensions gives left, top, right, bottom: as four values, or in a table.)
	local wide = function ( text )
		local ok, l, t, r = pcall( GetTextDimensions, text, font, size )
		if ok and type( l ) == "table" and l[3] ~= nil then
			return l[3] - (l[1] or 0)
		elseif ok and type( l ) == "number" and type( r ) == "number" then
			return r - l
		end
		return 0
	end
	if wide( words ) <= width then
		return words
	end
	local n = string.len( words )
	while 1 < n and width < wide( string.sub( words, 1, n ) .. ".." ) do
		n = n - 1
	end
	return string.gsub( string.sub( words, 1, n ), "%s+$", "" ) .. ".."
end

-- (As bfrfilmseek.lua's S.CleanTitle.)
CoD.BFR.CleanClipTitle = function ( text )
	text = string.gsub( tostring( text or "" ), "[^%w %-_!%?%.,'#%(%)&]", "" )
	text = string.gsub( text, "^%s+", "" )
	text = string.gsub( text, "%s+$", "" )
	if string.len( text ) > 40 then
		text = string.sub( text, 1, 40 )
	end
	return text
end

-- A short popup with one line on it.
CoD.BFR.ClipNote = function ( words, title )
	CoD.BFR.clipNoteText = words
	CoD.BFR.clipNoteTitle = title or "BFR TV"
	if CoD.BFR.clipsMenu ~= nil then
		CoD.BFR.clipsMenu:openPopup( "BFRClipNote", CoD.BFR.clipsMenu.m_ownerController )
	end
end

LUI.createMenu.BFRClipNote = function ( controller )
	local popup = CoD.Menu.NewSmallPopup( "BFRClipNote" )
	popup.m_ownerController = controller
	popup:addTitle( CoD.BFR.clipNoteTitle or "BFR TV" )
	popup:addBackButton()
	CoD.BFR.AddText( popup, CoD.BFR.clipNoteText or "", 0, 500, CoD.textSize.Big + 20, CoD.fonts.Default, CoD.textSize.Default )
	return popup
end

LUI.createMenu.BFRClipDelete = function ( controller )
	local c = CoD.BFR.askClip
	local popup = CoD.Menu.NewSmallPopup( "BFRClipDelete" )
	popup.m_ownerController = controller
	popup:addTitle( "DELETE CLIP?" )
	popup:addBackButton()
	local top = CoD.textSize.Big + 20
	CoD.BFR.AddText( popup, CoD.BFR.Shorten( c.title or "", CoD.fonts.Default, CoD.textSize.Default, 480 ), 0, 500, top, CoD.fonts.Default, CoD.textSize.Default )
	local more = "It can't be brought back."
	if c.posted == true then
		more = "It comes off Community too. It can't be brought back."
	end
	CoD.BFR.AddText( popup, more, 0, 500, top + CoD.textSize.Default + 4, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, CoD.BFR.Grey )
	local listTop = top + CoD.textSize.Default * 2 + 24
	local list = CoD.ButtonList.new( {
		leftAnchor = true,
		rightAnchor = false,
		left = 0,
		right = 300,
		topAnchor = true,
		bottomAnchor = false,
		top = listTop,
		bottom = listTop + CoD.CoD9Button.Height * 2
	} )
	popup:addElement( list )
	local no = list:addButton( "NO" )
	no:setActionEventName( "bfr_clip_keep" )
	local yes = list:addButton( "YES, DELETE IT" )
	yes:setActionEventName( "bfr_clip_gone" )
	no:processEvent( {
		name = "gain_focus"
	} )
	popup:registerEventHandler( "bfr_clip_keep", function ( self, event )
		self:goBack( controller )
	end )
	popup:registerEventHandler( "bfr_clip_gone", function ( self, event )
		CoD.BFR.ClipCommand( controller, "delete", c.id, "" )
		CoD.BFR.clipsGone[c.id] = true
		self:goBack( controller )
		if CoD.BFR.clipsMenu ~= nil then
			CoD.BFR.DrawClips( CoD.BFR.clipsMenu )
		end
	end )
	return popup
end

-- Plays a clip: its film, if it's in the demos folder (everyone's are downloaded the first time, while a
-- popup waits), run to the clip and stopped at its end. Back from the film, CLIPS opens again.
CoD.BFR.WatchClip = function ( popup, c, mine, controller, render )
	if c.ready == false and mine then
		popup:goBack( controller )
		CoD.BFR.ClipNote( "This clip's film is missing, so it can't be played.", "CAN'T PLAY IT" )
		return
	end
	if not mine and c.ready ~= true then
		CoD.BFR.ClipCommand( controller, "get", c.id, "" )
		CoD.BFR.waitClip = c
		CoD.BFR.waitRender = render
		popup:goBack( controller )
		CoD.BFR.clipsMenu:openPopup( "BFRClipWait", controller )
		return
	end
	CoD.BFR.PlayClip( c, controller, render )
end

-- RENDER VIDEO, first: what to make. MP4, AVI or an image sequence, each with what it's for (the picked
-- one's words under the list). Then the frame rate (BFRClipRender).
CoD.BFR.RenderFormats = {
	{ "MP4", "mp4", "The default. Plays anywhere and the file stays small. Pick this if you're not sure." },
	{ "AVI", "avi", "Higher quality, but a much bigger file. Easier to cut up in a video editor." },
	{ "IMAGE SEQUENCE", "png", "Every frame as its own picture (PNG), nothing lost: the highest quality. For editing: load the folder into your editor, which joins them into a video at the quality you want." }
}

LUI.createMenu.BFRClipFormat = function ( controller )
	local c = CoD.BFR.renderClip
	local popup = CoD.Menu.NewSmallPopup( "BFRClipFormat" )
	popup.m_ownerController = controller
	popup:addTitle( "RENDER VIDEO" )
	popup:addBackButton()
	local top = CoD.textSize.Big + 16
	local small = CoD.textSize.ExtraSmall
	CoD.BFR.AddText( popup, "How should " .. CoD.BFR.Shorten( c.title or "the clip", CoD.fonts.ExtraSmall, small, 330 ) .. " be saved?", 0, 520, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	local listTop = top + small + 14
	local formats = CoD.BFR.RenderFormats
	local list = CoD.ButtonList.new( {
		leftAnchor = true,
		rightAnchor = false,
		left = 0,
		right = 320,
		topAnchor = true,
		bottomAnchor = false,
		top = listTop,
		bottom = listTop + CoD.CoD9Button.Height * #formats
	} )
	popup:addElement( list )
	-- (The picked one's words, in up to three lines under the list.)
	local aboutTop = listTop + CoD.CoD9Button.Height * #formats + 12
	local about = {}
	for n = 1, 3, 1 do
		about[n] = CoD.BFR.AddText( popup, "", 0, 520, aboutTop + (n - 1) * (small + 3), CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	end
	local show = function ( words )
		local lines = {}
		local line = ""
		for word in string.gmatch( words, "%S+" ) do
			if line ~= "" and string.len( line ) + 1 + string.len( word ) > 62 then
				table.insert( lines, line )
				line = word
			elseif line == "" then
				line = word
			else
				line = line .. " " .. word
			end
		end
		table.insert( lines, line )
		for n = 1, 3, 1 do
			about[n]:setText( lines[n] or "" )
		end
	end
	local first = nil
	for k = 1, #formats, 1 do
		local f = formats[k]
		local button = list:addButton( f[1] )
		button:setActionEventName( "bfr_render_format_" .. f[2] )
		local gain = button.m_eventHandlers and button.m_eventHandlers.gain_focus
		button:registerEventHandler( "gain_focus", function ( self, event )
			local result = nil
			if gain ~= nil then
				result = gain( self, event )
			end
			show( f[3] )
			return result
		end )
		popup:registerEventHandler( "bfr_render_format_" .. f[2], function ( self, event )
			Engine.SetDvar( "bfr_render_format", f[2] )
			self:goBack( controller )
			if f[2] == "mp4" and CoD.BFR.FfmpegState() ~= "yes" then
				CoD.BFR.ffmpegNext = "BFRClipRender"
				CoD.BFR.clipsMenu:openPopup( "BFRGetFfmpeg", controller )
			else
				CoD.BFR.clipsMenu:openPopup( "BFRClipRender", controller )
			end
		end )
		if first == nil then
			first = button
		end
	end
	show( formats[1][3] )
	first:processEvent( {
		name = "gain_focus"
	} )
	return popup
end

-- ffmpeg (the free video tool MP4s are made with), as the helper last said: "yes" (there), "no" (not
-- there, not asked yet), "declined" (not there, NOT NOW picked), "getting" (downloading) or "failed".
CoD.BFR.FfmpegState = function ()
	local data = CoD.BFR.lastClips or {}
	return data.ffmpeg or "yes"
end

-- MP4s need ffmpeg: download it? Asked the first time RENDER VIDEO is picked without it, and when MP4 is
-- picked without it. The helper downloads it (get_ffmpeg.ps1, checked against gyan.dev's checksum);
-- this waits and shows how far it's got, then goes on to CoD.BFR.ffmpegNext (the format or frame rate
-- popup). NOT NOW: not asked again on RENDER VIDEO (an MP4 is then made as an AVI).
LUI.createMenu.BFRGetFfmpeg = function ( controller )
	local popup = CoD.Menu.NewSmallPopup( "BFRGetFfmpeg" )
	popup.m_ownerController = controller
	popup:addTitle( "RENDER VIDEO" )
	popup:addBackButton()
	local top = CoD.textSize.Big + 16
	local small = CoD.textSize.ExtraSmall
	local lines = {}
	for n = 1, 2, 1 do
		lines[n] = CoD.BFR.AddText( popup, "", 0, 520, top + (n - 1) * (small + 3), CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	end
	lines[1]:setText( "MP4 videos are made with ffmpeg, a free video tool (about 110 MB, from gyan.dev)." )
	lines[2]:setText( "It isn't on this PC yet. Without it, videos are saved as bigger AVI files." )
	local listTop = top + 2 * (small + 3) + 14
	local list = CoD.ButtonList.new( {
		leftAnchor = true,
		rightAnchor = false,
		left = 0,
		right = 320,
		topAnchor = true,
		bottomAnchor = false,
		top = listTop,
		bottom = listTop + CoD.CoD9Button.Height * 2
	} )
	popup:addElement( list )
	local get = list:addButton( "DOWNLOAD FFMPEG" )
	get:setActionEventName( "bfr_ffmpeg_get" )
	local skip = list:addButton( "NOT NOW" )
	skip:setActionEventName( "bfr_ffmpeg_skip" )
	get:processEvent( {
		name = "gain_focus"
	} )
	local onward = function ()
		local nextMenu = CoD.BFR.ffmpegNext or "BFRClipFormat"
		CoD.BFR.ffmpegNext = nil
		popup:goBack( controller )
		CoD.BFR.clipsMenu:openPopup( nextMenu, controller )
	end
	local waiting = false
	local finished = false
	local tries = 0
	popup:registerEventHandler( "bfr_ffmpeg_get", function ( self, event )
		if waiting then
			if CoD.BFR.FfmpegState() ~= "getting" then
				onward()
			end
			return
		end
		waiting = true
		CoD.BFR.ClipCommand( controller, "getffmpeg", "ffmpeg", "" )
		CoD.BFR.lastClips = CoD.BFR.lastClips or {}
		CoD.BFR.lastClips.ffmpeg = "getting"
		lines[1]:setText( "Downloading ffmpeg..." )
		lines[2]:setText( "You can wait here, or go back: it carries on downloading." )
		list:setAlpha( 0 )
		self:addElement( LUI.UITimer.new( 1000, "bfr_ffmpeg_wait", false ) )
	end )
	popup:registerEventHandler( "bfr_ffmpeg_wait", function ( self, event )
		tries = tries + 1
		CoD.BFR.LoadClips()
		local data = CoD.BFR.lastClips or {}
		local state = data.ffmpeg or "yes"
		if finished then
			return
		elseif state == "yes" then
			finished = true
			lines[1]:setText( "ffmpeg is ready." )
			lines[2]:setText( "" )
			self:addElement( LUI.UITimer.new( 800, "bfr_ffmpeg_done", true ) )
		elseif state == "failed" then
			finished = true
			lines[1]:setText( "The download didn't work. For now, videos are saved as AVI." )
			lines[2]:setText( "Pick MP4 again another time to try again." )
			self:addElement( LUI.UITimer.new( 4000, "bfr_ffmpeg_done", true ) )
		elseif state == "getting" then
			local mb = data.ffmpegmb or 0
			if 0 < mb then
				lines[1]:setText( "Downloading ffmpeg...  " .. mb .. " of about 110 MB" )
			end
		elseif 20 < tries then
			lines[1]:setText( "No answer. Is the records helper running?" )
		end
	end )
	popup:registerEventHandler( "bfr_ffmpeg_done", function ( self, event )
		onward()
	end )
	popup:registerEventHandler( "bfr_ffmpeg_skip", function ( self, event )
		if waiting then
			return
		end
		CoD.BFR.ClipCommand( controller, "noffmpeg", "ffmpeg", "" )
		CoD.BFR.lastClips = CoD.BFR.lastClips or {}
		CoD.BFR.lastClips.ffmpeg = "declined"
		if CoD.BFR.ffmpegNext == "BFRClipRender" then
			Engine.SetDvar( "bfr_render_format", "avi" )
		end
		onward()
	end )
	return popup
end

-- RENDER VIDEO: the frame rate, and where the videos go.
LUI.createMenu.BFRClipRender = function ( controller )
	local c = CoD.BFR.renderClip
	local popup = CoD.Menu.NewSmallPopup( "BFRClipRender" )
	popup.m_ownerController = controller
	popup:addTitle( "RENDER VIDEO" )
	popup:addBackButton()
	local top = CoD.textSize.Big + 16
	local small = CoD.textSize.ExtraSmall
	local what = "A smooth video"
	local format = UIExpression.DvarString( nil, "bfr_render_format" )
	if format == "png" then
		what = "A folder of pictures"
	elseif format == "avi" then
		what = "A smooth AVI video"
	end
	local lines = {
		what .. " of " .. CoD.BFR.Shorten( c.title or "the clip", CoD.fonts.ExtraSmall, small, 300 ) .. ", frame by frame.",
		"The game's HUD, no Theater controls, no sound. Saved in BFR clips\\videos.",
		"The clip plays slowly while it renders: keep the game in front and wait",
		"for \"Rendered\". The page shows how far it's got."
	}
	for n = 1, #lines, 1 do
		CoD.BFR.AddText( popup, lines[n], 0, 520, top + (n - 1) * (small + 3), CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	end
	local listTop = top + #lines * (small + 3) + 14
	local list = CoD.ButtonList.new( {
		leftAnchor = true,
		rightAnchor = false,
		left = 0,
		right = 320,
		topAnchor = true,
		bottomAnchor = false,
		top = listTop,
		bottom = listTop + CoD.CoD9Button.Height * 3
	} )
	popup:addElement( list )
	local first = list:addButton( "60 FPS" )
	first:setActionEventName( "bfr_render_60" )
	list:addButton( "30 FPS" ):setActionEventName( "bfr_render_30" )
	list:addButton( "OPEN VIDEOS FOLDER" ):setActionEventName( "bfr_render_folder" )
	first:processEvent( {
		name = "gain_focus"
	} )
	local go = function ( fps )
		CoD.BFR.renderFps = fps
		popup:addElement( LUI.UITimer.new( 1, "bfr_render_go", true ) )
	end
	popup:registerEventHandler( "bfr_render_60", function ( self, event )
		go( 60 )
	end )
	popup:registerEventHandler( "bfr_render_30", function ( self, event )
		go( 30 )
	end )
	popup:registerEventHandler( "bfr_render_go", function ( self, event )
		CoD.BFR.WatchClip( self, c, CoD.BFR.renderMine, controller, CoD.BFR.renderFps )
	end )
	popup:registerEventHandler( "bfr_render_folder", function ( self, event )
		CoD.BFR.ClipCommand( controller, "openvideos", "videos", "" )
		self:goBack( controller )
		CoD.BFR.ClipNote( "The videos folder opens on your desktop (Alt+Tab to it).", "VIDEOS" )
	end )
	return popup
end

-- (render: a frame rate to render the clip at, or nil to watch it.)
CoD.BFR.PlayClip = function ( c, controller, render )
	local play = tostring( c.start or 0 ) .. ";" .. tostring( c.finish or 0 ) .. ";" .. tostring( render or 0 ) .. ";" .. tostring( c.id or "x" ) .. ";" .. CoD.BFR.CleanClipTitle( c.title )
	Engine.SetDvar( "bfr_clip_play", play )
	-- (A montage or a clip: the film's menu says which.)
	if c.montage == true then
		Engine.SetDvar( "bfr_clip_kind", "montage" )
	else
		Engine.SetDvar( "bfr_clip_kind", "clip" )
	end
	Engine.SetDvar( "bfr_play_film", c.film )
	Engine.SetDvar( "bfr_watch_back", "clips" )
	Engine.SetDvar( "bfr_watch_page", CoD.BFR.clipTab or 1 )
	CoD.BFR.watchStarted = true
	CoD.SwitchToTheaterLobby( controller )
	Engine.SetDvar( "cg_drawFriendlyNames", 0 )
	CoD.BFR.FilmSpeedReset( controller )
	Engine.Exec( 0, "demo_play " .. c.film .. "\n" )
end

-- Someone's clip, downloading: waits for the helper to say it's in (the list, read every second),
-- then plays it. A minute at most.
LUI.createMenu.BFRClipWait = function ( controller )
	local c = CoD.BFR.waitClip
	local popup = CoD.Menu.NewSmallPopup( "BFRClipWait" )
	popup.m_ownerController = controller
	popup:addTitle( "DOWNLOADING" )
	popup:addBackButton()
	local line = CoD.BFR.AddText( popup, "Getting " .. CoD.BFR.Shorten( c.title or "the clip", CoD.fonts.Default, CoD.textSize.Default, 360 ) .. "...", 0, 500, CoD.textSize.Big + 20, CoD.fonts.Default, CoD.textSize.Default )
	local tries = 0
	popup:registerEventHandler( "bfr_clip_wait", function ( self, event )
		tries = tries + 1
		CoD.BFR.LoadClips()
		local list = CoD.BFR.ClipList( 2, true )
		for n = 1, #list, 1 do
			if list[n].id == c.id and list[n].ready == true then
				self:addElement( LUI.UITimer.new( 1, "bfr_clip_wait_play", true ) )
				CoD.BFR.waitClip = list[n]
				return
			end
		end
		if tries == 60 then
			line:setText( "Couldn't download it. Is the records helper running?" )
		end
	end )
	popup:registerEventHandler( "bfr_clip_wait_play", function ( self, event )
		CoD.BFR.PlayClip( CoD.BFR.waitClip, controller, CoD.BFR.waitRender )
	end )
	popup:addElement( LUI.UITimer.new( 1000, "bfr_clip_wait", false ) )
	return popup
end
