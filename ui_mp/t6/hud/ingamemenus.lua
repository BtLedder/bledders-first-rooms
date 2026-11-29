require( "T6.CoDBase" )
require( "T6.MFPopup" )
require( "T6.HUD.EndGamePopup" )
require( "T6.HUD.team_marinesopfor" )

if CoD.isZombie == true then
	require( "T6.Zombie.RestartGamePopupZombie" )
else
	require( "T6.HUD.changeclass" )
end
require( "T6.HUD.class" )
require( "T6.Options" )
CoD.InGameMenu = InheritFrom( CoD.Menu )

-- BFR: the game's own file (decompiled; it is this short), with the D-pad given back to the pause menu.
-- In a match BFR binds the D-pad to "vstr bfr_dpad_<way>" (so it works in BFR's menu while downed:
-- mainlobby.lua's CoD.BFR.DpadBinds), and menus don't take a vstr bind. So while the pause menu or
-- anything under it is open, the D-pad has the game's plain binds, and BFR's again once it shuts. Not
-- in a film (Theater keeps the plain ones).
CoD.InGameMenu.BFRDpad = function ( controller, plain )
	if controller == nil or UIExpression.IsDemoPlaying( controller ) ~= 0 then
		return
	end
	if plain == (CoD.InGameMenu.BFRDpadPlain == true) then
		return
	end
	CoD.InGameMenu.BFRDpadPlain = plain
	local ways = { { "DPAD_UP", "up", 1 }, { "DPAD_DOWN", "down", 2 }, { "DPAD_LEFT", "left", 3 }, { "DPAD_RIGHT", "right", 4 } }
	-- (The buttons from bfr_keybinds.cfg, worked out as mainlobby.lua's CoD.BFR.PadButtons does, v1.192:
	-- the BFR menu's D-pad button (blank: D-pad left, unless the extra Use is there; NONE: none) and the
	-- extra Use (blank: R1 with the game's Default layout; NONE: none). In here both are their own buttons.)
	local menuButton = string.upper( UIExpression.DvarString( nil, "bfr_menu_button" ) or "" )
	local useButton = string.upper( UIExpression.DvarString( nil, "bfr_use_button" ) or "" )
	local layout = string.lower( UIExpression.DvarString( nil, "gpad_buttonsConfig" ) or "" )
	if useButton == "" then
		if layout == "" or layout == "buttons_default" then
			useButton = "BUTTON_LSHLDR"
		end
	elseif useButton == "NONE" then
		useButton = ""
	end
	if menuButton == "" then
		if useButton ~= "DPAD_LEFT" then
			menuButton = "DPAD_LEFT"
		end
	elseif menuButton == "NONE" then
		menuButton = ""
	end
	-- (L1 as Use: in a match L1 Use (R1 stays the lethal grenade), in here the tactical again.)
	if useButton == "BUTTON_LSHLDR" and not plain then
		Engine.Exec( controller, "bind BUTTON_LSHLDR \"+activate\"" )
		Engine.Exec( controller, "seta bfr_pad_l1 \"1\"" )
	elseif useButton == "BUTTON_LSHLDR" or UIExpression.DvarString( nil, "bfr_pad_l1" ) == "1" then
		Engine.Exec( controller, "bind BUTTON_LSHLDR \"+smoke\"" )
		Engine.Exec( controller, "seta bfr_pad_l1 \"0\"" )
	end
	for i = 1, #ways, 1 do
		local slot = "actionslot " .. ways[i][3]
		if ways[i][1] == menuButton and not plain then
			-- (The BFR menu's: the tactical's command while that menu's shut, its own way while it's open,
			-- BFR.gsc fr_menu_dpad_set; set here only if a game was joined without BFR's lobby.)
			if UIExpression.DvarString( nil, "bfr_dpad_menu_" .. ways[i][2] ) == "" then
				Engine.Exec( controller, "seta bfr_dpad_menu_" .. ways[i][2] .. " \"+smoke;wait 6;-smoke\"" )
			end
			Engine.Exec( controller, "bind " .. ways[i][1] .. " \"vstr bfr_dpad_menu_" .. ways[i][2] .. "\"" )
		elseif ways[i][1] == useButton and not plain then
			Engine.Exec( controller, "bind " .. ways[i][1] .. " \"+activate\"" )
		elseif plain then
			Engine.Exec( controller, "bind " .. ways[i][1] .. " \"+" .. slot .. "\"" )
		else
			-- (A game joined without going through BFR's lobby: the dvar's own press, if it has none.)
			if UIExpression.DvarString( nil, "bfr_dpad_" .. ways[i][2] ) == "" then
				Engine.Exec( controller, "seta bfr_dpad_" .. ways[i][2] .. " \"+" .. slot .. ";wait 6;-" .. slot .. "\"" )
			end
			Engine.Exec( controller, "bind " .. ways[i][1] .. " \"vstr bfr_dpad_" .. ways[i][2] .. "\"" )
		end
	end
end

CoD.InGameMenu.New = function ( f1_arg0, f1_arg1, f1_arg2 )
	if CoD.isZombie == true then
		pcall( CoD.InGameMenu.BFRDpad, f1_arg1, true )
	end
	local f1_local0 = CoD.Menu.New( f1_arg0 )
	f1_local0:setClass( CoD.InGameMenu )
	f1_local0:setOwner( f1_arg1 )
	if f1_arg2 ~= nil then
		f1_local0:addTitle( f1_arg2 )
	end
	return f1_local0
end

CoD.InGameMenu.BackButtonPressed = function ( f2_arg0, f2_arg1 )
	if CoD.isZombie == true and UIExpression.IsDemoPlaying( f2_arg1.controller ) == 0 and CoD.InGameMenu.m_unpauseDisabled and CoD.InGameMenu.m_unpauseDisabled[f2_arg1.controller + 1] ~= nil and CoD.InGameMenu.m_unpauseDisabled[f2_arg1.controller + 1] > 0 then
		if f2_arg0.menuName ~= "class" then
			CoD.Menu.ButtonPromptBack( f2_arg0, f2_arg1 )
		end
		return 
	end
	CoD.Menu.ButtonPromptBack( f2_arg0, f2_arg1 )
	if not f2_arg0.previousMenuName then
		if CoD.isZombie == true then
			pcall( CoD.InGameMenu.BFRDpad, f2_arg1.controller, false )
		end
		if CoD.isZombie == true and UIExpression.IsDemoPlaying( f2_arg1.controller ) == 0 then
			Engine.SetDvar( "cl_paused", 0 )
		end
		if f2_arg0.occludedMenu ~= nil then
			f2_arg0.occludedMenu:processEvent( {
				name = "close_ingame_menu",
				controller = f2_arg1.controller
			} )
		end
		Engine.SendMenuResponse( f2_arg1.controller, "vcs", "ingame_menu_closed" )
	end
end

CoD.InGameMenu.StartButtonPressed = function ( f3_arg0, f3_arg1 )
	if CoD.isZombie == true and UIExpression.IsDemoPlaying( f3_arg1.controller ) == 0 then
		if CoD.InGameMenu.m_unpauseDisabled and CoD.InGameMenu.m_unpauseDisabled[f3_arg1.controller + 1] ~= nil and CoD.InGameMenu.m_unpauseDisabled[f3_arg1.controller + 1] > 0 then
			return 
		end
		Engine.SetDvar( "cl_paused", 0 )
	end
	if CoD.isZombie == true then
		pcall( CoD.InGameMenu.BFRDpad, f3_arg1.controller, false )
	end
	CoD.Menu.ButtonPromptBack( f3_arg0, f3_arg1 )
	if not f3_arg0.previousMenuName and f3_arg0.occludedMenu ~= nil then
		f3_arg0.occludedMenu:processEvent( {
			name = "close_ingame_menu",
			controller = f3_arg1.controller
		} )
	end
end

CoD.InGameMenu.addButtonPrompts = function ( f4_arg0 )
	f4_arg0:addSelectButton()
	f4_arg0:addBackButton()
	f4_arg0.backButtonPrompt = CoD.ButtonPrompt.new( "select", "", f4_arg0, "button_prompt_back", true )
	f4_arg0.startButtonPrompt = CoD.ButtonPrompt.new( "start", "", f4_arg0, "button_prompt_start", true )
	f4_arg0:addRightButtonPrompt( f4_arg0.backButtonPrompt )
	f4_arg0:addRightButtonPrompt( f4_arg0.startButtonPrompt )
end

CoD.InGameMenu.CloseAllInGameMenus = function ( f5_arg0, f5_arg1 )
	if CoD.isZombie == true and UIExpression.IsDemoPlaying( f5_arg1.controller ) == 0 then
		if CoD.InGameMenu.m_unpauseDisabled == nil then
			CoD.InGameMenu.m_unpauseDisabled = {}
		end
		CoD.InGameMenu.m_unpauseDisabled[f5_arg1.controller + 1] = 0
	end
	if CoD.isZombie == true then
		pcall( CoD.InGameMenu.BFRDpad, f5_arg1.controller, false )
	end
	f5_arg0:dispatchEventToChildren( f5_arg1 )
	if not f5_arg0.m_inputDisabled then
		f5_arg0.previousMenuName = nil
		f5_arg0:goBack()
		if f5_arg0.occludedMenu then
			f5_arg0.occludedMenu:processEvent( f5_arg1 )
		end
	end
end

CoD.InGameMenu:registerEventHandler( "close_all_ingame_menus", CoD.InGameMenu.CloseAllInGameMenus )
CoD.InGameMenu:registerEventHandler( "button_prompt_back", CoD.InGameMenu.BackButtonPressed )
CoD.InGameMenu:registerEventHandler( "button_prompt_start", CoD.InGameMenu.StartButtonPressed )
