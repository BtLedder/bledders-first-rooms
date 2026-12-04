require( "T6.CoDBase" )
require( "T6.Lobby" )
require( "T6.EdgeShadow" )
require( "T6.Menus.Playercard" )
require( "T6.JoinableList" )
require( "T6.Error" )
require( "T6.Menus.CODTv" )
require( "T6.Menus.SignOutPopup" )
require( "T6.Menus.RejoinSessionPopup" )

if CoD.isWIIU then
	require( "T6.WiiUControllerSettings" )
end
if CoD.isZombie == false and (CoD.isXBOX or CoD.isPS3) then
	require( "T6.Menus.EliteAppPopup" )
end
CoD.MainLobby = {}
CoD.MainLobby.ShouldPreventCreateLobby = function ()
	if UIExpression.AcceptingInvite() == 1 or 1 == Engine.IsJoiningAnotherParty() or UIExpression.PrivatePartyHost() == 0 or Engine.IsGameLobbyRunning() then
		return true
	else
		return false
	end
end

CoD.MainLobby.OnlinePlayAvailable = function ( f2_arg0, f2_arg1, f2_arg2 )
	local f2_local0 = f2_arg1.controller
	if f2_arg2 == nil then
		f2_arg2 = false
	end
	if CoD.isPC and Engine.IsVacBanned() then
		local f2_local1 = f2_arg0:openPopup( "Error", f2_local0 )
		f2_local1:setMessage( Engine.Localize( "PLATFORM_VACBANNED" ) )
		f2_local1.anyControllerAllowed = true
		f2_local1.callingMenu = f2_arg0
		return 0
	elseif CoD.isWIIU and Engine.IsSignedInToDemonware( contoller ) == false then
		if UIExpression.IsPrimaryLocalClient( f2_local0 ) == 1 then
			Engine.Exec( f2_local0, "xsigninlive" )
		end
		return 0
	elseif UIExpression.IsGuest( f2_local0 ) == 1 then
		local f2_local1 = f2_arg0:openPopup( "Error", f2_local0 )
		f2_local1:setMessage( Engine.Localize( "XBOXLIVE_NOGUESTACCOUNTS" ) )
		f2_local1.anyControllerAllowed = true
	elseif UIExpression.DvarBool( f2_local0, "live_betaexpired" ) == 1 then
		local f2_local1 = f2_arg0:openPopup( "Error", f2_local0 )
		f2_local1:setMessage( Engine.Localize( "MP_BETACLOSED" ) )
	elseif UIExpression.IsSignedInToLive( f2_local0 ) == 0 then
		if CoD.isPS3 or CoD.isWIIU then
			if UIExpression.IsPrimaryLocalClient( f2_local0 ) == 1 then
				Engine.Exec( f2_local0, "xsigninlive" )
			else
				Engine.Exec( f2_local0, "signclientin" )
			end
		elseif CoD.isPC then
			if 0 == UIExpression.GetUsedControllerCount() then
				Engine.Exec( f2_local0, "xsigninlivenoguests" )
			else
				Engine.Exec( f2_local0, "xsigninlive" )
			end
		elseif 0 == UIExpression.GetUsedControllerCount() then
			Engine.Exec( f2_local0, "xsigninlivenoguests" )
		elseif UIExpression.IsSignedIn( f2_local0 ) == 1 then
			f2_arg0:openPopup( "popup_signintolive", f2_local0 )
		else
			Engine.Exec( f2_local0, "xsigninlive" )
		end
	elseif (UIExpression.IsContentRatingAllowed( f2_local0 ) == 0 or UIExpression.IsAnyControllerMPRestricted() == 1) and not f2_arg2 then
		local f2_local1 = f2_arg0:openPopup( "Error", f2_local0 )
		f2_local1:setMessage( Engine.Localize( "XBOXLIVE_MPNOTALLOWED" ) )
		f2_local1.anyControllerAllowed = true
	elseif UIExpression.IsDemonwareFetchingDone( f2_local0 ) == 1 then
		local f2_local1 = Engine.GetPlayerStats( f2_local0 )
		f2_local1 = f2_local1.cacLoadouts.resetWarningDisplayed
		local f2_local2 = Engine.GetPlayerStats( f2_local0 )
		f2_local2 = f2_local2.cacLoadouts.classWarningDisplayed
		if f2_local1:get() == 0 then
			f2_local1:set( 1 )
			if f2_local2 ~= nil then
				f2_local2:set( 1 )
			end
			local f2_local3 = f2_arg0:openPopup( "Error", f2_local0 )
			f2_local3:setMessage( Engine.Localize( "MENU_STATS_RESET" ) )
			f2_local3.anyControllerAllowed = true
		elseif CoD.isZombie == false and f2_local2:get() == 0 then
			f2_local2:set( 1 )
			local f2_local3 = f2_arg0:openPopup( "Error", f2_local0 )
			f2_local3:setMessage( Engine.Localize( "MENU_RESETCUSTOMCLASSES" ) )
			f2_local3.anyControllerAllowed = true
		else
			return 1
		end
	else
		Engine.ExecNow( nil, "initiatedemonwareconnect" )
		local f2_local1 = f2_arg0:openPopup( "popup_connectingdw", f2_local0 )
		f2_local1.openingStore = f2_arg2
		f2_local1.callingMenu = f2_arg0
	end
	return 0
end

CoD.MainLobby.IsControllerCountValid = function ( f3_arg0, f3_arg1, f3_arg2 )
	if f3_arg2 < UIExpression.GetUsedControllerCount() then
		local f3_local0 = f3_arg0:openPopup( "Error", f3_arg1 )
		f3_local0:setMessage( Engine.Localize( "XBOXLIVE_TOOMANYCONTROLLERS" ) )
		f3_local0.anyControllerAllowed = true
		return 0
	else
		return 1
	end
end

CoD.MainLobby.OpenPlayerMatchPartyLobby = function ( f4_arg0, f4_arg1 )
	if CoD.MainLobby.ShouldPreventCreateLobby() then
		return 
	elseif CoD.MainLobby.OnlinePlayAvailable( f4_arg0, f4_arg1 ) == 1 then
		Engine.ProbationCheckForDashboardWarning( CoD.GAMEMODE_PUBLIC_MATCH )
		local f4_local0, f4_local1 = Engine.ProbationCheckInProbation( CoD.GAMEMODE_PUBLIC_MATCH )
		if f4_local0 == true then
			f4_arg0:openPopup( "popup_public_inprobation", f4_local1 )
			return 
		end
		local f4_local2, f4_local3 = Engine.ProbationCheckForProbation( CoD.GAMEMODE_PUBLIC_MATCH )
		f4_local1 = f4_local3
		if f4_local2 == true then
			f4_arg0:openPopup( "popup_public_givenprobation", f4_local1 )
			return 
		elseif Engine.ProbationCheckParty( CoD.GAMEMODE_PUBLIC_MATCH, f4_arg1.controller ) == true then
			f4_arg0:openPopup( "popup_public_partyprobation", f4_arg1.controller )
			return 
		end
		f4_local2 = UIExpression.DvarInt( f4_local1, "party_maxlocalplayers_playermatch" )
		if CoD.MainLobby.IsControllerCountValid( f4_arg0, f4_arg1.controller, f4_local2 ) == 1 then
			f4_arg0.lobbyPane.body.lobbyList.maxLocalPlayers = f4_local2
			CoD.SwitchToPlayerMatchLobby( f4_arg1.controller )
			if CoD.isZombie == true then
				Engine.PartyHostSetUIState( CoD.PARTYHOST_STATE_SELECTING_PLAYLIST )
				CoD.PlaylistCategoryFilter = "playermatch"
				f4_arg0:openMenu( "SelectMapZM", f4_arg1.controller )
				CoD.GameGlobeZombie.MoveToCenter( f4_arg1.controller )
			else
				f4_arg0:openMenu( "PlayerMatchPartyLobby", f4_arg1.controller )
			end
			f4_arg0:close()
		end
	end
end

CoD.MainLobby.OpenLeagueSelectionPopup = function ( f5_arg0, f5_arg1 )
	if CoD.MainLobby.ShouldPreventCreateLobby() then
		return 
	elseif CoD.MainLobby.OnlinePlayAvailable( f5_arg0, f5_arg1 ) == 1 then
		Engine.ProbationCheckForDashboardWarning( CoD.GAMEMODE_PUBLIC_MATCH )
		local f5_local0, f5_local1 = Engine.ProbationCheckInProbation( CoD.GAMEMODE_LEAGUE_MATCH )
		if f5_local0 == true then
			f5_arg0:openPopup( "popup_league_inprobation", f5_local1 )
			return 
		end
		local f5_local2, f5_local3 = Engine.ProbationCheckForProbation( CoD.GAMEMODE_LEAGUE_MATCH )
		f5_local1 = f5_local3
		if f5_local2 == true then
			f5_arg0:openPopup( "popup_league_givenprobation", f5_local1 )
			return 
		elseif Engine.ProbationCheckParty( CoD.GAMEMODE_LEAGUE_MATCH, f5_arg1.controller ) == true then
			f5_arg0:openPopup( "popup_league_partyprobation", f5_arg1.controller )
			return 
		end
		Engine.PartyHostSetUIState( CoD.PARTYHOST_STATE_SELECTING_PLAYLIST )
		CoD.PlaylistCategoryFilter = "leaguematch"
		f5_local2 = f5_arg0:openPopup( "PlaylistSelection", f5_arg1.controller )
		f5_local2:addCategoryButtons( f5_arg1.controller )
		Engine.PlaySound( "cac_screen_fade" )
	end
end

CoD.MainLobby.OpenLeaguePlayPartyLobby = function ( f6_arg0, f6_arg1 )
	if CoD.MainLobby.ShouldPreventCreateLobby() then
		return 
	elseif CoD.MainLobby.OnlinePlayAvailable( f6_arg0, f6_arg1 ) == 1 then
		local f6_local0 = UIExpression.DvarInt( controller, "party_maxlocalplayers_playermatch" )
		if CoD.MainLobby.IsControllerCountValid( f6_arg0, f6_arg1.controller, f6_local0 ) == 1 then
			f6_arg0.lobbyPane.body.lobbyList.maxLocalPlayers = f6_local0
			CoD.SwitchToLeagueMatchLobby( f6_arg1.controller )
			f6_arg0:openMenu( "LeaguePlayPartyLobby", f6_arg1.controller )
			f6_arg0:close()
		end
	end
end

CoD.MainLobby.OpenCustomGamesLobby = function ( f7_arg0, f7_arg1 )
	if CoD.MainLobby.ShouldPreventCreateLobby() then
		return 
	elseif CoD.MainLobby.OnlinePlayAvailable( f7_arg0, f7_arg1 ) == 1 and CoD.MainLobby.IsControllerCountValid( f7_arg0, f7_arg1.controller, UIExpression.DvarInt( controller, "party_maxlocalplayers_privatematch" ) ) == 1 then
		CoD.SwitchToPrivateLobby( f7_arg1.controller )
		if CoD.isZombie == true then
			Engine.SetDvar( "ui_zm_mapstartlocation", "" )
			f7_arg0:openMenu( "SelectMapZM", f7_arg1.controller )
			CoD.GameGlobeZombie.MoveToCenter( f7_arg1.controller )
		else
			local f7_local0 = f7_arg0:openMenu( "PrivateOnlineGameLobby", f7_arg1.controller )
		end
		f7_arg0:close()
	end
end

CoD.MainLobby.OpenSoloLobby_Zombie = function ( f8_arg0, f8_arg1 )
	if CoD.MainLobby.ShouldPreventCreateLobby() then
		return 
	elseif CoD.MainLobby.OnlinePlayAvailable( f8_arg0, f8_arg1 ) == 1 then
		local f8_local0 = 1
		if CoD.MainLobby.IsControllerCountValid( f8_arg0, f8_arg1.controller, f8_local0 ) == 1 then
			f8_arg0.lobbyPane.body.lobbyList.maxLocalPlayers = f8_local0
			CoD.SwitchToPlayerMatchLobby( f8_arg1.controller )
			Engine.PartyHostSetUIState( CoD.PARTYHOST_STATE_SELECTING_PLAYLIST )
			Dvar.party_maxplayers:set( 1 )
			CoD.PlaylistCategoryFilter = CoD.Zombie.PLAYLIST_CATEGORY_FILTER_SOLOMATCH
			f8_arg0:openMenu( "SelectMapZM", f8_arg1.controller )
			CoD.GameGlobeZombie.MoveToCenter( f8_arg1.controller )
			f8_arg0:close()
		end
	end
end

CoD.MainLobby.OpenTheaterLobby = function ( f9_arg0, f9_arg1 )
	if CoD.MainLobby.ShouldPreventCreateLobby() then
		return 
	elseif UIExpression.CanSwitchToLobby( f9_arg1.controller, Dvar.party_maxplayers_theater:get(), Dvar.party_maxlocalplayers_theater:get() ) == 0 then
		Dvar.ui_errorTitle:set( Engine.Localize( "MENU_NOTICE_CAPS" ) )
		Dvar.ui_errorMessage:set( Engine.Localize( "MENU_FILESHARE_MAX_LOCAL_PLAYERS" ) )
		CoD.Menu.OpenErrorPopup( f9_arg0, {
			controller = f9_arg1.controller
		} )
		return 
	elseif Engine.CanViewContent() == false then
		f9_arg0:openPopup( "popup_contentrestricted", f9_arg1.controller )
		return 
	elseif CoD.MainLobby.OnlinePlayAvailable( f9_arg0, f9_arg1 ) == 1 and CoD.MainLobby.IsControllerCountValid( f9_arg0, f9_arg1.controller, UIExpression.DvarInt( controller, "party_maxlocalplayers_theater" ) ) == 1 then
		CoD.SwitchToTheaterLobby( f9_arg1.controller )
		-- BFR: (the room pictures in Theater, if the Theater menu loaded after this file)
		CoD.BFR.WrapLobbyMenus()
		local f9_local0 = f9_arg0:openMenu( "TheaterLobby", f9_arg1.controller, {
			parent = "MainLobby"
		} )
		f9_arg0:close()
	end
end

CoD.MainLobby.OpenCODTV = function ( f10_arg0, f10_arg1 )
	if Engine.CanViewContent() == false then
		f10_arg0:openPopup( "popup_contentrestricted", f10_arg1.controller )
		return 
	elseif Engine.IsLivestreamEnabled() then
		f10_arg0:openPopup( "CODTv_Error", f10_arg1.controller )
		return 
	elseif CoD.MainLobby.OnlinePlayAvailable( f10_arg0, f10_arg1 ) == 1 and Engine.IsCodtvContentLoaded() == true then
		CoD.perController[f10_arg1.controller].codtvRoot = "community"
		f10_arg0:openPopup( "CODTv", f10_arg1.controller )
	end
end

CoD.MainLobby.OpenBarracks = function ( f11_arg0, f11_arg1 )
	if UIExpression.IsGuest( f11_arg1.controller ) == 1 then
		f11_arg0:openPopup( "popup_guest_contentrestricted", f11_arg1.controller )
		return 
	elseif CoD.MainLobby.OnlinePlayAvailable( f11_arg0, f11_arg1 ) == 1 then
		if CoD.isZombie == true then
			Engine.Exec( f11_arg1.controller, "party_setHostUIString ZMUI_VIEWING_LEADERBOARD" )
			f11_arg0:openPopup( "LeaderboardCarouselZM", f11_arg1.controller )
		else
			Engine.Exec( f11_arg1.controller, "party_setHostUIString MENU_VIEWING_PLAYERCARD" )
			f11_arg0:openPopup( "Barracks", f11_arg1.controller )
		end
	end
end

CoD.MainLobby.OpenStore = function ( f12_arg0, f12_arg1 )
	if f12_arg0.occludedBy then
		return 
	end
	Engine.SetDvar( "ui_openStoreForMTX", 0 )
	if Engine.CheckNetConnection() == false then
		local f12_local0 = f12_arg0:openPopup( "popup_net_connection_store", f12_arg1.controller )
		f12_local0.callingMenu = f12_arg0
		return 
	end
	Engine.Exec( f12_arg1.controller, "setclientbeingusedandprimary" )
	if CoD.MainLobby.OnlinePlayAvailable( f12_arg0, f12_arg1, true ) == 1 then
		if not CoD.isPS3 or UIExpression.IsSubUser( f12_arg1.controller ) ~= 1 then
			Dvar.ui_storeButtonPressed:set( true )
			CoD.perController[f12_arg1.controller].codtvRoot = "ingamestore"
			if CoD.isPC then
				Engine.ShowMarketplaceUI( f12_arg1.controller )
			else
				f12_arg0:openPopup( "CODTv", f12_arg1.controller )
			end
		else
			local f12_local0 = f12_arg0:openPopup( "Error", f12_arg1.controller )
			f12_local0:setMessage( Engine.Localize( "MENU_SUBUSERS_NOTALLOWED" ) )
			f12_local0.anyControllerAllowed = true
		end
	end
end

CoD.MainLobby.OpenControlsMenu = function ( f13_arg0, f13_arg1 )
	f13_arg0:openPopup( "WiiUControllerSettings", f13_arg1.controller, true )
end

CoD.MainLobby.OpenOptionsMenu = function ( f14_arg0, f14_arg1 )
	f14_arg0:openPopup( "OptionsMenu", f14_arg1.controller )
end

CoD.MainLobby.UpdateButtonPaneButtonVisibilty_Multiplayer = function ( f15_arg0 )
	if CoD.isPartyHost() then
		f15_arg0.body.buttonList:addElement( f15_arg0.body.matchmakingButton )
		f15_arg0.body.buttonList:addElement( f15_arg0.body.leaguePlayButton )
		if not Engine.IsBetaBuild() then
			f15_arg0.body.buttonList:addElement( f15_arg0.body.customGamesButton )
		end
		f15_arg0.body.buttonList:addElement( f15_arg0.body.theaterButton )
		f15_arg0.body.buttonList:addElement( f15_arg0.body.postTheaterSpacer )
	else
		f15_arg0.body.matchmakingButton:closeAndRefocus( f15_arg0.body.codtvButton )
		f15_arg0.body.leaguePlayButton:closeAndRefocus( f15_arg0.body.codtvButton )
		if not Engine.IsBetaBuild() then
			f15_arg0.body.customGamesButton:closeAndRefocus( f15_arg0.body.codtvButton )
		end
		f15_arg0.body.theaterButton:closeAndRefocus( f15_arg0.body.codtvButton )
		f15_arg0.body.postTheaterSpacer:closeAndRefocus( f15_arg0.body.codtvButton )
	end
end

CoD.MainLobby.UpdateButtonPaneButtonVisibilty_Zombie = function ( f16_arg0 )
	-- BFR: Play and Theater are the party host's (as Custom Games and Theater were).
	if CoD.isPartyHost() then
		f16_arg0.body.buttonList:addElement( f16_arg0.body.customGamesButton )
		f16_arg0.body.buttonList:addElement( f16_arg0.body.theaterSpacer )
		f16_arg0.body.buttonList:addElement( f16_arg0.body.theaterButton )
	else
		f16_arg0.body.customGamesButton:closeAndRefocus( f16_arg0.body.barracksButton )
		f16_arg0.body.theaterSpacer:closeAndRefocus( f16_arg0.body.barracksButton )
		f16_arg0.body.theaterButton:closeAndRefocus( f16_arg0.body.barracksButton )
	end
end

CoD.MainLobby.UpdateButtonPaneButtonVisibilty = function ( f17_arg0 )
	if f17_arg0 == nil or f17_arg0.body == nil then
		return 
	elseif CoD.isZombie == true then
		CoD.MainLobby.UpdateButtonPaneButtonVisibilty_Zombie( f17_arg0 )
	else
		CoD.MainLobby.UpdateButtonPaneButtonVisibilty_Multiplayer( f17_arg0 )
	end
	f17_arg0:setLayoutCached( false )
end

CoD.MainLobby.UpdateButtonPromptVisibility = function ( f18_arg0 )
	if f18_arg0 == nil then
		return 
	end
	f18_arg0:removeBackButton()
	local f18_local0 = false
	if f18_arg0.joinButton ~= nil then
		f18_arg0.joinButton:close()
		f18_local0 = true
	end
	f18_arg0.friendsButton:close()
	if f18_arg0.partyPrivacyButton ~= nil then
		f18_arg0.partyPrivacyButton:close()
	end
	f18_arg0:addBackButton()
	f18_arg0:addFriendsButton()
	if f18_local0 then
		f18_arg0:addJoinButton()
	end
	if f18_arg0.panelManager.slidingEnabled ~= true then
		f18_arg0.friendsButton:disable()
	end
	if f18_arg0.panelManager:isPanelOnscreen( "buttonPane" ) then
		f18_arg0:addPartyPrivacyButton()
	end
	f18_arg0:addNATType()
end

CoD.MainLobby.PopulateButtons_Multiplayer = function ( f19_arg0 )
	if Engine.IsBetaBuild() then
		f19_arg0.body.matchmakingButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_MATCHMAKING_CAPS" ), nil, 2 )
		f19_arg0.body.leaguePlayButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_LEAGUE_PLAY_CAPS" ), nil, 1 )
	else
		f19_arg0.body.matchmakingButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_MATCHMAKING_CAPS" ), nil, 1 )
		f19_arg0.body.leaguePlayButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_LEAGUE_PLAY_CAPS" ), nil, 2 )
	end
	f19_arg0.body.matchmakingButton.hintText = Engine.Localize( CoD.MPZM( "MPUI_PLAYER_MATCH_DESC", "ZMUI_PLAYER_MATCH_DESC" ) )
	f19_arg0.body.matchmakingButton:setActionEventName( "open_player_match_party_lobby" )
	CoD.SetupMatchmakingLock( f19_arg0.body.matchmakingButton )
	f19_arg0.body.leaguePlayButton.hintText = Engine.Localize( "MPUI_LEAGUE_PLAY_DESC" )
	f19_arg0.body.leaguePlayButton:setActionEventName( "open_league_play_party_lobby" )
	if not Engine.IsBetaBuild() then
		f19_arg0.body.customGamesButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_CUSTOMGAMES_CAPS" ), nil, 3 )
		f19_arg0.body.customGamesButton.hintText = Engine.Localize( CoD.MPZM( "MPUI_CUSTOM_MATCH_DESC", "ZMUI_CUSTOM_MATCH_DESC" ) )
		f19_arg0.body.customGamesButton:setActionEventName( "open_custom_games_lobby" )
		CoD.SetupCustomGamesLock( f19_arg0.body.customGamesButton )
	end
	f19_arg0.body.theaterButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_THEATER_CAPS" ), nil, 4 )
	f19_arg0.body.theaterButton:setActionEventName( "open_theater_lobby" )
	f19_arg0.body.theaterButton.hintText = Engine.Localize( CoD.MPZM( "MPUI_THEATER_DESC", "ZMUI_THEATER_DESC" ) )
	f19_arg0.body.postTheaterSpacer = f19_arg0.body.buttonList:addSpacer( CoD.CoD9Button.Height / 2, 5 )
	if Engine.IsBetaBuild() then
		f19_arg0.body.codtvButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_FILESHARE_COMMUNITY_CAPS" ), nil, 6 )
	else
		f19_arg0.body.codtvButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_COD_TV_CAPS" ), nil, 6 )
	end
	f19_arg0.body.codtvButton.hintText = Engine.Localize( "MPUI_COD_TV_DESC" )
	f19_arg0.body.codtvButton:setActionEventName( "open_cod_tv" )
	if not Engine.IsBetaBuild() then
		f19_arg0.body.barracksButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_BARRACKS_CAPS" ), nil, 7 )
		f19_arg0.body.barracksButton.id = "CoD9Button" .. "." .. "MainLobby" .. "." .. Engine.Localize( "MENU_BARRACKS_CAPS" )
		CoD.SetupBarracksLock( f19_arg0.body.barracksButton )
		CoD.SetupBarracksNew( f19_arg0.body.barracksButton )
		f19_arg0.body.barracksButton:setActionEventName( "open_barracks" )
	end
	if CoD.isZombie == false and not Engine.IsBetaBuild() and (CoD.isXBOX or CoD.isPS3) and Engine.IsEliteAvailable() and Engine.IsEliteButtonAvailable() then
		f19_arg0.body.eliteAppButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_ELITE_CAPS" ), nil, 8 )
		f19_arg0.body.eliteAppButton.hintText = Engine.Localize( "MENU_ELITE_DESC" )
		f19_arg0.body.eliteAppButton:setActionEventName( "open_eliteapp_popup" )
	end
	f19_arg0.body.buttonList:addSpacer( CoD.CoD9Button.Height / 2, 8 )
	f19_arg0.body.optionsButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_OPTIONS_CAPS" ), nil, 11 )
	f19_arg0.body.optionsButton.hintText = Engine.Localize( "MPUI_OPTIONS_DESC" )
	f19_arg0.body.optionsButton:setActionEventName( "open_options_menu" )
	if not CoD.isWIIU and Dvar.ui_inGameStoreVisible:get() == true and (CoD.isPS3 ~= true or CoD.isZombie ~= true) then
		f19_arg0.body.ingameStoreButton = f19_arg0.body.buttonList:addButton( Engine.Localize( "MENU_INGAMESTORE" ), nil, 12 )
		if CoD.isPC then
			f19_arg0.body.ingameStoreButton.hintText = Engine.Localize( "PLATFORM_STORE_DESC" )
		else
			f19_arg0.body.ingameStoreButton.hintText = Engine.Localize( "MENU_STORE_DESC" )
		end
		f19_arg0.body.ingameStoreButton:setActionEventName( "open_store" )
	end
end

CoD.MainLobby.PopulateButtons_Zombie = function ( f20_arg0 )
	-- BFR: Play (the rooms, in place of Custom Games), then Theater and Leaderboards, then Options.
	-- No Matchmaking (Server Browser), Solo Play, COD TV or Store. The buttons sit a little lower than the
	-- game's, under the title, so the page isn't all at the top.
	f20_arg0.body.buttonList:setTopBottom( true, true, CoD.Menu.TitleHeight + CoD.BFR.ButtonDrop, 0 )
	-- BFR: UPDATE NOW, above PLAY, only while there's an update out: pulsing white / orange, opens Updates.
	f20_arg0.body.updateNowButton = nil
	if CoD.BFR.UpdatePending ~= nil and CoD.BFR.UpdatePending( CoD.BFR.LoadUpdate() ) then
		f20_arg0.body.updateNowButton = f20_arg0.body.buttonList:addButton( "UPDATE NOW", nil, 0 )
		f20_arg0.body.updateNowButton.hintText = (CoD.BFR.lastUpdate.latest or "A new version") .. " is out."
		f20_arg0.body.updateNowButton:setActionEventName( "bfr_open_updates" )
		pcall( CoD.BFR.AddPulse, f20_arg0.body.updateNowButton, "UPDATE NOW" )
		f20_arg0.body.updateNowSpacer = f20_arg0.body.buttonList:addSpacer( CoD.CoD9Button.Height / 2, 0 )
	end
	f20_arg0.body.customGamesButton =f20_arg0.body.buttonList:addButton( "PLAY", nil, 1 )
	f20_arg0.body.customGamesButton:setActionEventName( "bfr_open_rooms" )
	CoD.SetupCustomGamesLock( f20_arg0.body.customGamesButton )
	-- (After the lock setup, which puts the game's own Custom Games text back.)
	f20_arg0.body.customGamesButton.hintText = "Pick a room. Friends can join."
	f20_arg0.body.theaterSpacer = f20_arg0.body.buttonList:addSpacer( CoD.CoD9Button.Height / 2, 2 )
	f20_arg0.body.theaterButton = f20_arg0.body.buttonList:addButton( Engine.Localize( "MENU_THEATER_CAPS" ), nil, 3 )
	f20_arg0.body.theaterButton:setActionEventName( "open_theater_lobby" )
	f20_arg0.body.theaterButton.hintText = Engine.Localize( CoD.MPZM( "MPUI_THEATER_DESC", "ZMUI_THEATER_DESC" ) )
	-- BFR: Leaderboards is the BFR records.
	f20_arg0.body.barracksButton = f20_arg0.body.buttonList:addButton( Engine.Localize( "MPUI_LEADERBOARDS_CAPS" ), nil, 4 )
	f20_arg0.body.barracksButton.hintText = "The BFR records, and your own."
	f20_arg0.body.barracksButton:setActionEventName( "bfr_open_records" )
	-- BFR: Clips, saved in Theater, and everyone's (bfrclips.lua).
	f20_arg0.body.clipsButton = f20_arg0.body.buttonList:addButton( "BFR TV", nil, 5 )
	f20_arg0.body.clipsButton.hintText = "Watch clips and montages."
	f20_arg0.body.clipsButton:setActionEventName( "bfr_open_clips" )
	pcall( CoD.BFR.AddTvBox, f20_arg0.body.clipsButton, "BFR TV" )
	-- (BFR: My Records is a page of Leaderboards now: Triangle / Y there swaps to it.)
	f20_arg0.body.optionSpacer = f20_arg0.body.buttonList:addSpacer( CoD.CoD9Button.Height / 2, 6 )
	f20_arg0.body.optionsButton = f20_arg0.body.buttonList:addButton( Engine.Localize( "MENU_OPTIONS_CAPS" ), nil, 7 )
	f20_arg0.body.optionsButton.hintText = Engine.Localize( "MPUI_OPTIONS_DESC" )
	f20_arg0.body.optionsButton:setActionEventName( "open_options_menu" )
	-- BFR: Updates (a new version of BFR, from its GitHub releases: the records helper checks, downloads it
	-- and puts it in when the game closes). With one out, UPDATE NOW shows above PLAY too.
	f20_arg0.body.updatesButton = f20_arg0.body.buttonList:addButton( "UPDATES", nil, 8 )
	f20_arg0.body.updatesButton.hintText = "Check for a new version of BFR."
	f20_arg0.body.updatesButton:setActionEventName( "bfr_open_updates" )
	-- BFR: Unload Mod, back to the normal game (Plutonium's loadmod with no mod). On its own, under a gap:
	-- it's rarely wanted.
	f20_arg0.body.unloadSpacer = f20_arg0.body.buttonList:addSpacer( CoD.CoD9Button.Height / 2, 9 )
	f20_arg0.body.unloadModButton = f20_arg0.body.buttonList:addButton( "UNLOAD MOD", nil, 10 )
	f20_arg0.body.unloadModButton.hintText = "Back to the normal game."
	f20_arg0.body.unloadModButton:setActionEventName( "bfr_unload_mod" )
end

CoD.MainLobby.PopulateButtons = function ( f21_arg0 )
	if CoD.isZombie == true then
		CoD.MainLobby.PopulateButtons_Zombie( f21_arg0 )
	else
		CoD.MainLobby.PopulateButtons_Multiplayer( f21_arg0 )
	end
	if CoD.isWIIU then
		f21_arg0.body.controlsButton = f21_arg0.body.buttonList:addButton( Engine.Localize( "MENU_CONTROLLER_SETTINGS_CAPS" ), nil, 9 )
		f21_arg0.body.controlsButton.hintText = Engine.Localize( "MENU_CONTROLLER_SETTINGS_DESC" )
		f21_arg0.body.controlsButton:setActionEventName( "open_controls_menu" )
	end
	-- (BFR: no "N Online" count in zombies: it says nothing about the mod. Recent Records has its own.)
	if CoD.isOnlineGame() and CoD.isZombie ~= true then
		if f21_arg0.playerCountLabel == nil then
			f21_arg0.playerCountLabel = LUI.UIText.new()
			f21_arg0:addElement( f21_arg0.playerCountLabel )
		end
		f21_arg0.playerCountLabel:setLeftRight( true, false, 0, 0 )
		f21_arg0.playerCountLabel:setTopBottom( false, true, -30 - CoD.textSize.Big, -30 )
		f21_arg0.playerCountLabel:setFont( CoD.fonts.Big )
		f21_arg0.playerCountLabel:setRGB( CoD.offWhite.r, CoD.offWhite.g, CoD.offWhite.b )
		local f21_local0 = CoD.Menu.GetOnlinePlayerCountText()
		local f21_local1 = nil
		if f21_local0 ~= "" then
			f21_arg0.playerCountLabel:setText( f21_local0 )
			f21_local1 = LUI.UITimer.new( 60000, "update_online_player_count", false, f21_arg0.playerCountLabel )
		else
			f21_local1 = LUI.UITimer.new( 1000, "update_online_player_count", false, f21_arg0.playerCountLabel )
		end
		f21_arg0.playerCountLabel:registerEventHandler( "update_online_player_count", CoD.MainLobby.UpdateOnlinePlayerCount )
		f21_arg0.playerCountLabel.timer = f21_local1
		f21_arg0:addElement( f21_local1 )
	end
end

CoD.MainLobby.UpdateOnlinePlayerCount = function ( f22_arg0 )
	if CoD.isOnlineGame() then
		local f22_local0 = CoD.Menu.GetOnlinePlayerCountText()
		if f22_local0 ~= "" then
			f22_arg0:setText( f22_local0 )
			f22_arg0.timer.interval = 60000
			f22_arg0.timer:reset()
		end
	end
end

CoD.MainLobby.FirstSignedInToLive = function ( f23_arg0 )
	if f23_arg0 ~= nil then
		if CoD.isXBOX then
			f23_arg0.anyControllerAllowed = false
		end
		if f23_arg0.friendsButton == nil then
			f23_arg0:addFriendsButton()
		end
	end
end

CoD.MainLobby.LastSignedOutOfLive = function ( f24_arg0 )
	if f24_arg0 ~= nil and CoD.isXBOX then
		f24_arg0.anyControllerAllowed = true
	end
end

CoD.MainLobby.PlayerSelected = function ( f25_arg0, f25_arg1 )
	if f25_arg1.joinable ~= nil and CoD.canJoinSession( UIExpression.GetPrimaryController(), f25_arg1.playerXuid ) then
		if f25_arg0.joinButton == nil and not f25_arg0.m_blockJoinButton then
			f25_arg0:addJoinButton()
			f25_arg0:addNATType()
		end
	elseif f25_arg0.joinButton ~= nil then
		f25_arg0.joinButton:close()
		f25_arg0.joinButton = nil
	end
	f25_arg0:dispatchEventToChildren( f25_arg1 )
end

CoD.MainLobby.PlayerDeselected = function ( f26_arg0, f26_arg1 )
	if f26_arg0.joinButton ~= nil then
		f26_arg0.joinButton:close()
		f26_arg0.joinButton = nil
	end
	f26_arg0:dispatchEventToChildren( f26_arg1 )
end

CoD.MainLobby.CurrentPanelChanged = function ( f27_arg0, f27_arg1 )
	if CoD.isPC then
		f27_arg0.m_blockJoinButton = f27_arg1.id ~= "PanelManager.lobbyPane"
	end
end

CoD.MainLobby.BusyList_Update = function ( f28_arg0, f28_arg1, f28_arg2, f28_arg3, f28_arg4 )
	CoD.PlayerList.Update( f28_arg0, Engine.GetBusyFriendsOfAllLocalPlayers( f28_arg0.maxRows - f28_arg2 ), f28_arg2, f28_arg3, f28_arg4 )
end

CoD.MainLobby.Update = function ( f29_arg0, f29_arg1 )
	if f29_arg0 == nil then
		return 
	elseif UIExpression.IsDemonwareFetchingDone( f29_arg1.controller ) == 1 == true then
		f29_arg0.panelManager:processEvent( {
			name = "fetching_done"
		} )
	end
	CoD.MainLobby.UpdateButtonPaneButtonVisibilty( f29_arg0.buttonPane )
	CoD.MainLobby.UpdateButtonPromptVisibility( f29_arg0 )
	f29_arg0:dispatchEventToChildren( f29_arg1 )
end

CoD.MainLobby.ClientLeave = function ( f30_arg0, f30_arg1 )
	Engine.ExecNow( f30_arg1.controller, "leaveAllParties" )
	Engine.PartyHostClearUIState()
	CoD.StartMainLobby( f30_arg1.controller )
	CoD.MainLobby.UpdateButtonPaneButtonVisibilty( f30_arg0.buttonPane )
	CoD.MainLobby.UpdateButtonPromptVisibility()
end

CoD.MainLobby.GoBack = function ( f31_arg0, f31_arg1 )
	Engine.SessionModeResetModes()
	Engine.Exec( controller, "xstopprivateparty" )
	if CoD.isPS3 then
		Engine.Exec( f31_arg1.controller, "signoutSubUsers" )
	end
	f31_arg0:setPreviousMenu( "MainMenu" )
	CoD.Menu.goBack( f31_arg0, f31_arg1.controller )
end

CoD.MainLobby.Back = function ( f32_arg0, f32_arg1 )
	local f32_local0, f32_local1 = nil
	if CoD.Lobby.OpenSignOutPopup( f32_arg0, f32_arg1 ) == true then
		return 
	elseif UIExpression.IsPrimaryLocalClient( f32_arg1.controller ) == 0 then
		Engine.Exec( f32_arg1.controller, "signclientout" )
		f32_arg0:processEvent( {
			name = "controller_backed_out"
		} )
		return 
	elseif UIExpression.AloneInPartyIgnoreSplitscreen( f32_arg1.controller, 1 ) == 0 then
		local f32_local2 = {
			params = {}
		}
		if not CoD.isPartyHost() then
			f32_local2.titleText = Engine.Localize( "MENU_LEAVE_LOBBY_TITLE" )
			f32_local2.messageText = Engine.Localize( "MENU_LEAVE_LOBBY_CLIENT_WARNING" )
			table.insert( f32_local2.params, {
				leaveHandler = CoD.MainLobby.ClientLeave,
				leaveEvent = "client_leave",
				leaveText = Engine.Localize( "MENU_LEAVE_LOBBY_AND_PARTY" ),
				debugHelper = "You're a client of a private party, remove you from the party"
			} )
		else
			f32_local2.titleText = Engine.Localize( "MENU_DISBAND_PARTY_TITLE" )
			f32_local2.messageText = Engine.Localize( "MENU_DISBAND_PARTY_HOST_WARNING" )
			table.insert( f32_local2.params, {
				leaveHandler = CoD.MainLobby.GoBack,
				leaveEvent = "host_leave",
				leaveText = Engine.Localize( "MENU_LEAVE_AND_DISBAND_PARTY" ),
				debugHelper = "You're the leader of a private party, choosing this will disband your party"
			} )
		end
		CoD.Lobby.ConfirmLeave( f32_arg0, f32_arg1.controller, f32_local0, f32_local1, f32_local2 )
	else
		CoD.MainLobby.GoBack( f32_arg0, f32_arg1 )
	end
end

CoD.MainLobby.AddLobbyPaneElements = function ( f33_arg0, f33_arg1 )
	CoD.LobbyPanes.addLobbyPaneElements( f33_arg0, f33_arg1, UIExpression.DvarInt( nil, "party_maxlocalplayers_mainlobby" ) )
	-- BFR (beta 1.0, the user): no "friends playing" list under the party: it ran into Recent Records.
	-- (The player lists only use it when it's there.)
	if CoD.isZombie == true then
		-- BFR: the player list sits lower, its first player level with PLAY, and counts to 4 (no room
		-- takes the party's 8).
		local list = f33_arg0.body.lobbyList
		local top = CoD.Menu.TitleHeight + CoD.BFR.ListDrop
		list:setTopBottom( true, false, top, top + 1000 )
		if list.statusRow ~= nil and list.statusRow.setText ~= nil then
			local setText = list.statusRow.setText
			list.statusRow.setText = function ( self, text )
				if text ~= nil then
					text = (string.gsub( text, "%(8 ", "(4 " ))
				end
				setText( self, text )
			end
		end
	end
end

CoD.MainLobby.ButtonListButtonGainFocus = function ( f34_arg0, f34_arg1 )
	f34_arg0:dispatchEventToParent( {
		name = "add_party_privacy_button"
	} )
	CoD.Lobby.ButtonListButtonGainFocus( f34_arg0, f34_arg1 )
end

CoD.MainLobby.ButtonListAddButton = function ( f35_arg0, f35_arg1, f35_arg2, f35_arg3 )
	local f35_local0 = CoD.Lobby.ButtonListAddButton( f35_arg0, f35_arg1, f35_arg2, f35_arg3 )
	f35_local0:registerEventHandler( "gain_focus", CoD.MainLobby.ButtonListButtonGainFocus )
	return f35_local0
end

CoD.MainLobby.AddButtonPaneElements = function ( f36_arg0 )
	CoD.LobbyPanes.addButtonPaneElements( f36_arg0 )
	f36_arg0.body.buttonList.addButton = CoD.MainLobby.ButtonListAddButton
end

CoD.MainLobby.PopulateButtonPaneElements = function ( f37_arg0 )
	CoD.MainLobby.PopulateButtons( f37_arg0 )
	CoD.MainLobby.UpdateButtonPaneButtonVisibilty( f37_arg0 )
end

CoD.MainLobby.GoToFindingGames_Zombie = function ( f38_arg0, f38_arg1 )
	Engine.Exec( f38_arg1.controller, "xstartparty" )
	Engine.Exec( f38_arg1.controller, "updategamerprofile" )
	local f38_local0 = f38_arg0:openMenu( "PublicGameLobby", f38_arg1.controller )
	f38_local0:setPreviousMenu( "MainLobby" )
	f38_local0:registerAnimationState( "hide", {
		alpha = 0
	} )
	f38_local0:animateToState( "hide" )
	f38_local0:registerAnimationState( "show", {
		alpha = 1
	} )
	f38_local0:animateToState( "show", 500 )
	f38_arg0:close()
end

CoD.MainLobby.ButtonPromptJoin = function ( f39_arg0, f39_arg1 )
	if UIExpression.IsGuest( f39_arg1.controller ) == 1 then
		local f39_local0 = f39_arg0:openPopup( "Error", controller )
		f39_local0:setMessage( Engine.Localize( "XBOXLIVE_NOGUESTACCOUNTS" ) )
		f39_local0.anyControllerAllowed = true
		return 
	end
	local f39_local0 = f39_arg0.lobbyPane.body.lobbyList.selectedPlayerXuid
	if f39_local0 ~= nil then
		Engine.SetDvar( "selectedPlayerXuid", f39_local0 )
		CoD.joinPlayer( f39_arg1.controller, f39_local0 )
	end
end

LUI.createMenu.MainLobby = function ( f40_arg0 )
	local f40_local0 = Engine.Localize( CoD.MPZM( "MENU_MULTIPLAYER_CAPS", "MENU_ZOMBIES_CAPS" ) )
	if CoD.isZombie == true then
		f40_local0 = "BLEDDER'S FIRST ROOMS"
	end
	local f40_local1 = CoD.Lobby.New( "MainLobby", f40_arg0, nil, f40_local0 )
	f40_local1.controller = f40_arg0
	f40_local1.anyControllerAllowed = true
	f40_local1:setPreviousMenu( "MainMenu" )
	if CoD.isPC then
		f40_local1.m_blockJoinButton = true
	end
	if CoD.isZombie == true then
		Engine.Exec( f40_arg0, "xsessionupdate" )
		-- (The player's own menu key from bfr_keybinds.cfg: read in, then bound a moment later, once the
		-- file's lines have run.)
		Engine.Exec( f40_arg0, "exec bfr_keybinds.cfg" )
		CoD.BFR.DpadBinds( f40_arg0, true )
		f40_local1:registerEventHandler( "bfr_menu_binds", function ( menu, event )
			CoD.BFR.DpadBinds( f40_arg0, true )
		end )
		f40_local1:addElement( LUI.UITimer.new( 400, "bfr_menu_binds", true ) )
		CoD.BFR.FilmSpeedReset( f40_arg0 )
		Engine.SetDvar( "cg_drawFriendlyNames", 1 )
		pcall( CoD.BFR.AddTicker, f40_local1 )
		-- Test hook (unattended checks): +set bfr_test_gt <gametype> saves that game type in the profile, as
		-- picking a room does (a +map test launch otherwise keeps the last one: a Theater film's zclassic
		-- broke Nuketown's, client field mismatch).
		local testGt = UIExpression.DvarString( nil, "bfr_test_gt" )
		if testGt ~= nil and testGt ~= "" then
			Engine.SetDvar( "bfr_test_gt", "" )
			Engine.SetGametype( testGt )
			Engine.SetDvar( "ui_gametype", testGt )
			Engine.SetProfileVar( f40_arg0, CoD.profileKey_gametype, testGt )
			Engine.CommitProfileChanges( f40_arg0 )
		end
		-- Test hook (unattended checks): +set bfr_test_room <room>,<zone> starts that room's zone from the
		-- main lobby, as FEATURED does (the menu's own launch: a +map launch can get the game type wrong).
		local testRoom = UIExpression.DvarString( nil, "bfr_test_room" )
		if testRoom ~= nil and testRoom ~= "" then
			Engine.SetDvar( "bfr_test_room", "" )
			f40_local1:registerEventHandler( "bfr_test_room_now", function ( menu, event )
				local id, zone = string.match( testRoom, "^([^,]+),?(%d*)$" )
				local room = CoD.BFR.RoomById( id or "" )
				if room ~= nil then
					CoD.BFR.QuickStart( menu, room, { zone = tonumber( zone ) or 0 }, f40_arg0 )
				end
			end )
			f40_local1:addElement( LUI.UITimer.new( 2000, "bfr_test_room_now", true ) )
		end
		-- Test hook (unattended checks): +set bfr_test_film <name> plays that film from the main lobby.
		if UIExpression.DvarString( nil, "bfr_test_film" ) ~= "" then
			f40_local1:registerEventHandler( "bfr_test_film_now", function ( menu, event )
				local name = UIExpression.DvarString( nil, "bfr_test_film" )
				Engine.SetDvar( "bfr_test_film", "" )
				CoD.SwitchToTheaterLobby( f40_arg0 )
				Engine.SetDvar( "bfr_play_film", name )
				Engine.Exec( 0, "demo_play " .. name .. "\n" )
			end )
			f40_local1:addElement( LUI.UITimer.new( 1500, "bfr_test_film_now", true ) )
		end
		f40_local1:registerEventHandler( "bfr_open_rooms", CoD.BFR.OpenRooms )
		f40_local1:registerEventHandler( "bfr_open_updates", function ( menu, event )
			menu:openPopup( "BFRUpdates", event.controller )
		end )
		f40_local1:registerEventHandler( "bfr_open_records", CoD.BFR.OpenRecords )
		f40_local1:registerEventHandler( "bfr_open_clips", function ( menu, event )
			if CoD.BFR.OpenClips ~= nil then
				CoD.BFR.OpenClips( menu, event )
			end
		end )
		Engine.SetDvar( "bfr_clip_play", "" )
		Engine.SetDvar( "bfr_clip_kind", "" )
		-- Your game name for the records helper (bfr_clips.cfg, its channel): Discord pings link it to
		-- your Discord (Discord pings.bat). Written only when it changes.
		pcall( function ()
			local me = UIExpression.GetSelfGamertag( f40_arg0 ) or ""
			me = string.gsub( string.gsub( me, "^%[[^%]]*%]%s*", "" ), "[\"%c]", "" )
			if me ~= "" and me ~= UIExpression.DvarString( nil, "bfr_self_name" ) then
				Engine.Exec( f40_arg0, "seta bfr_self_name \"" .. me .. "\"" )
				Engine.Exec( f40_arg0, "writeconfig bfr_clips.cfg" )
			end
		end )
		-- Test hook (unattended checks): +set bfr_test_clips 1 opens CLIPS (2: on Everyone's).
		local testClips = UIExpression.DvarString( nil, "bfr_test_clips" )
		if testClips ~= "" then
			Engine.SetDvar( "bfr_test_clips", "" )
			CoD.BFR.clipTab = tonumber( testClips ) or 1
			f40_local1:registerEventHandler( "bfr_test_clips_now", function ( menu, event )
				CoD.BFR.OpenClips( menu, { controller = f40_arg0 } )
			end )
			f40_local1:addElement( LUI.UITimer.new( 1500, "bfr_test_clips_now", true ) )
		end
		-- Test hook (unattended checks): +set bfr_test_board <n> opens the Leaderboards on tab n (the maps,
		-- then PLAYERS).
		local testBoard = UIExpression.DvarString( nil, "bfr_test_board" )
		if testBoard ~= "" then
			Engine.SetDvar( "bfr_test_board", "" )
			CoD.BFR.boardMap = tonumber( testBoard ) or 1
			f40_local1:registerEventHandler( "bfr_test_board_now", function ( menu, event )
				CoD.BFR.OpenRecords( menu, { controller = f40_arg0 } )
			end )
			f40_local1:addElement( LUI.UITimer.new( 1500, "bfr_test_board_now", true ) )
		end
		f40_local1:registerEventHandler( "bfr_open_my_records", CoD.BFR.OpenMyRecords )
		f40_local1:registerEventHandler( "bfr_unload_mod", function ( menu, event )
			Engine.Exec( event.controller, "loadmod \"\"" )
		end )
		f40_local1:registerEventHandler( "open_solo_lobby_zombie", CoD.MainLobby.OpenSoloLobby_Zombie )
		f40_local1:registerEventHandler( "restartMatchmaking", CoD.MainLobby.GoToFindingGames_Zombie )
		Engine.SetDvar( "party_readyPercentRequired", 0 )
	elseif (CoD.isXBOX or CoD.isPS3) and Engine.IsEliteAvailable() and Engine.IsEliteButtonAvailable() then
		f40_local1:registerEventHandler( "open_eliteapp_popup", CoD.MainLobby.OpenEliteAppPopup )
		f40_local1:registerEventHandler( "elite_registration_ended", CoD.MainLobby.elite_registration_ended )
	end
	f40_local1:addTitle( f40_local0 )
	f40_local1.addButtonPaneElements = CoD.MainLobby.AddButtonPaneElements
	f40_local1.populateButtonPaneElements = CoD.MainLobby.PopulateButtonPaneElements
	f40_local1.addLobbyPaneElements = CoD.MainLobby.AddLobbyPaneElements
	f40_local1:updatePanelFunctions()
	f40_local1:registerEventHandler( "partylobby_update", CoD.MainLobby.Update )
	f40_local1:registerEventHandler( "button_prompt_back", CoD.MainLobby.Back )
	f40_local1:registerEventHandler( "first_signed_in", CoD.MainLobby.FirstSignedInToLive )
	f40_local1:registerEventHandler( "last_signed_out", CoD.MainLobby.LastSignedOutOfLive )
	f40_local1:registerEventHandler( "player_selected", CoD.MainLobby.PlayerSelected )
	f40_local1:registerEventHandler( "player_deselected", CoD.MainLobby.PlayerDeselected )
	f40_local1:registerEventHandler( "current_panel_changed", CoD.MainLobby.CurrentPanelChanged )
	f40_local1:registerEventHandler( "open_player_match_party_lobby", CoD.MainLobby.OpenPlayerMatchPartyLobby )
	f40_local1:registerEventHandler( "open_league_play_party_lobby", CoD.MainLobby.OpenLeagueSelectionPopup )
	f40_local1:registerEventHandler( "playlist_selected", CoD.MainLobby.OpenLeaguePlayPartyLobby )
	f40_local1:registerEventHandler( "open_custom_games_lobby", CoD.MainLobby.OpenCustomGamesLobby )
	f40_local1:registerEventHandler( "open_theater_lobby", CoD.MainLobby.OpenTheaterLobby )
	f40_local1:registerEventHandler( "open_cod_tv", CoD.MainLobby.OpenCODTV )
	f40_local1:registerEventHandler( "open_barracks", CoD.MainLobby.OpenBarracks )
	if CoD.isWIIU then
		f40_local1:registerEventHandler( "open_controls_menu", CoD.MainLobby.OpenControlsMenu )
	end
	f40_local1:registerEventHandler( "open_options_menu", CoD.MainLobby.OpenOptionsMenu )
	f40_local1:registerEventHandler( "open_session_rejoin_popup", CoD.MainLobby.OpenSessionRejoinPopup )
	f40_local1:registerEventHandler( "button_prompt_join", CoD.MainLobby.ButtonPromptJoin )
	f40_local1:registerEventHandler( "open_store", CoD.MainLobby.OpenStore )
	f40_local1.lobbyPane.body.lobbyList:setSplitscreenSignInAllowed( true )
	CoD.MainLobby.PopulateButtons( f40_local1.buttonPane )
	CoD.MainLobby.UpdateButtonPaneButtonVisibilty( f40_local1.buttonPane )
	CoD.MainLobby.UpdateButtonPromptVisibility( f40_local1 )
	if CoD.useController then
		if CoD.isZombie then
			f40_local1.buttonPane.body.buttonList:selectElementIndex( 1 )
			if f40_local1.buttonPane.body.updateNowButton ~= nil then
				f40_local1.buttonPane.body.updateNowButton:processEvent( {
					name = "lose_focus"
				} )
				f40_local1.buttonPane.body.customGamesButton:processEvent( {
					name = "gain_focus"
				} )
			end
		elseif not f40_local1.buttonPane.body.buttonList:restoreState() then
			if CoD.isPartyHost() then
				if Engine.IsBetaBuild() then
					f40_local1.buttonPane.body.leaguePlayButton:processEvent( {
						name = "gain_focus"
					} )
				else
					f40_local1.buttonPane.body.matchmakingButton:processEvent( {
						name = "gain_focus"
					} )
				end
			else
				f40_local1.buttonPane.body.theaterButton:processEvent( {
					name = "gain_focus"
				} )
			end
		end
	end
	f40_local1.categoryInfo = CoD.Lobby.CreateInfoPane()
	f40_local1.playlistInfo = CoD.Lobby.CreateInfoPane()
	f40_local1.lobbyPane.body:close()
	f40_local1.lobbyPane.body = nil
	CoD.MainLobby.AddLobbyPaneElements( f40_local1.lobbyPane, Engine.Localize( "MENU_PARTY_CAPS" ) )
	if 1 == UIExpression.AnySignedInToLive() then
		CoD.MainLobby.FirstSignedInToLive( f40_local1 )
	else
		CoD.MainLobby.LastSignedOutOfLive( f40_local1 )
	end
	Engine.SystemNeedsUpdate( nil, "party" )
	if CoD.isPS3 then
		f40_local1.anyControllerAllowed = false
	end
	if not CoD.isZombie then
		CoD.CheckClasses.CheckClasses()
	end
	Engine.SessionModeSetOnlineGame( true )
	if CoD.isZombie == true then
		-- Recent Records belongs to the player list's panel and the title (with the version) to the
		-- buttons' panel, so each slides away with its panel when you move across to the player list
		-- and the stats (fixed on the menu, they sat on top of the stats pages).
		CoD.BFR.AddFeed( f40_local1, f40_local1.lobbyPane )
		-- The title a little lower, with the mod's version under it, on its left edge.
		if f40_local1.titleElement ~= nil then
			local drop = CoD.BFR.TitleDrop
			local holder = LUI.UIElement.new()
			holder:setLeftRight( true, false, 0, f40_local1.width or 1280 )
			holder:setTopBottom( true, true, 0, 0 )
			f40_local1.buttonPane:addElement( holder )
			f40_local1.titleElement:close()
			holder:addElement( f40_local1.titleElement )
			f40_local1.titleElement:setTopBottom( true, false, drop, drop + CoD.textSize.Big )
			-- EARLY ACCESS in orange under it, a little smaller (beta 1.0, the user), then the version.
			local early = math.floor( CoD.textSize.Big * 0.62 )
			CoD.BFR.AddText( holder, "EARLY ACCESS", 0, 600, drop + CoD.textSize.Big - 2, CoD.fonts.Big, early, CoD.BOIIOrange )
			CoD.BFR.AddText( holder, CoD.BFR.Version, 0, 300, drop + CoD.textSize.Big + early, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, CoD.BFR.Grey )
			pcall( CoD.BFR.AddUpdateLine, f40_local1, holder, drop + CoD.textSize.Big + early + CoD.textSize.ExtraSmall + 2 )
		end
	end
	-- Back from a film watched from the Leaderboards (bfr_watch_back, set by its WATCH button): the page
	-- it was picked on opens again, in place of this menu.
	local watchBack = UIExpression.DvarString( nil, "bfr_watch_back" )
	if CoD.isZombie == true and (watchBack == "board" or watchBack == "mine" or watchBack == "clips") then
		Engine.SetDvar( "bfr_watch_back", "" )
		CoD.BFR.watchStarted = nil
		f40_local1:registerEventHandler( "bfr_watch_return", function ( self, event )
			CoD.BFR.boardMap = tonumber( UIExpression.DvarString( nil, "bfr_watch_map" ) or "" ) or 1
			local page = tonumber( UIExpression.DvarString( nil, "bfr_watch_page" ) or "" ) or 1
			if watchBack == "clips" then
				CoD.BFR.clipTab = page
				CoD.BFR.OpenClips( self, { controller = f40_arg0 } )
			elseif watchBack == "mine" then
				CoD.BFR.myPageNext = page
				CoD.BFR.OpenMyRecords( self, { controller = f40_arg0 } )
			else
				CoD.BFR.boardFirst = tonumber( UIExpression.DvarString( nil, "bfr_watch_first" ) or "" ) or 1
				CoD.BFR.boardFirstMap = CoD.BFR.boardMap
				CoD.BFR.OpenRecords( self, { controller = f40_arg0 } )
			end
		end )
		f40_local1:addElement( LUI.UITimer.new( 150, "bfr_watch_return", true ) )
	end
	return f40_local1
end

CoD.MainLobby.OpenSessionRejoinPopup = function ( f41_arg0, f41_arg1 )
	f41_arg0:openPopup( "RejoinSessionPopup", f41_arg1.controller )
end

CoD.MainLobby.elite_registration_ended = function ( f42_arg0, f42_arg1 )
	if UIExpression.IsGuest( f42_arg1.controller ) == 1 then
		f42_arg0:openPopup( "popup_guest_contentrestricted", f42_arg1.controller )
		return 
	elseif Engine.IsPlayerEliteRegistered( f42_arg1.controller ) then
		if Engine.ELaunchAppSearch( f42_arg1.controller ) then
			local f42_local0 = f42_arg0:openPopup( "EliteAppLaunchExecPopup", f42_arg1.controller )
		else
			local f42_local0 = f42_arg0:openPopup( "EliteAppDownloadPopup", f42_arg1.controller )
		end
	end
end

CoD.MainLobby.OpenEliteAppPopup = function ( f43_arg0, f43_arg1 )
	if UIExpression.IsGuest( f43_arg1.controller ) == 1 then
		f43_arg0:openPopup( "popup_guest_contentrestricted", f43_arg1.controller )
		return 
	elseif Engine.IsPlayerEliteRegistered( f43_arg1.controller ) then
		if Engine.ELaunchAppSearch( f43_arg1.controller ) then
			local f43_local0 = f43_arg0:openPopup( "EliteAppLaunchExecPopup", f43_arg1.controller )
		else
			local f43_local0 = f43_arg0:openPopup( "EliteAppDownloadPopup", f43_arg1.controller )
		end
	else
		local f43_local0 = f43_arg0:openPopup( "EliteRegistrationPopup", f43_arg1.controller )
	end
end


-- ------------------------------------------------------------------
--  BFR (Bledder's First Room Challenges)
--    Rooms: Main Rooms, then All Rooms by map. Picking one opens the private match lobby on that
--    room's map and start location (friends can still join), and tells BFR.gsc which room to load
--    (the fr_last_<mapkey> dvar its own room picker uses).
--    Keep the rooms in step with fr_add_challenge / level.fr_main_rooms in scripts\zm\BFR.gsc.
-- ------------------------------------------------------------------

CoD.BFR = {}

-- The D-pad in the in-game menu while downed: each way runs a dvar holding a short press of its own
-- action slot, which BFR.gsc's fr_menu_dpad_set changes while it's needed. Saved in BFR's own bindings
-- only. Set again every time, as changing the controller layout in Options puts the plain binds back.
-- Menus don't take a vstr bind, so the main menu and Theater get the game's plain D-pad binds back
-- ("plain"), and the private match lobby, on the way into a game, puts the vstr ones in.
-- The controller's BFR buttons, from bfr_keybinds.cfg (the user, v1.192): the button that opens the BFR
-- menu (blank: D-pad left, unless the extra Use is there; NONE: just the tactical grenade's button) and
-- the extra Use (blank: R1, the lethal grenade moving to L1, only with the game's Default button layout;
-- NONE: none, Square / X only). Returns the menu button, the Use button ("" for none).
CoD.BFR.PadButtons = function ()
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
	return menuButton, useButton
end

CoD.BFR.DpadBinds = function ( controller, plain )
	local ways = { { "DPAD_UP", "up", 1 }, { "DPAD_DOWN", "down", 2 }, { "DPAD_LEFT", "left", 3 }, { "DPAD_RIGHT", "right", 4 } }
	local menuButton, useButton = CoD.BFR.PadButtons()
	for i = 1, #ways, 1 do
		local slot = "actionslot " .. ways[i][3]
		if ways[i][1] == menuButton then
			-- (The D-pad button that opens the BFR menu: in a match it runs bfr_dpad_menu_<way>, the
			-- tactical grenade's command (what opens the menu) while the menu's shut and its own way while
			-- it's open (BFR.gsc fr_menu_dpad_set). In the menus it's the plain D-pad button, v1.192.)
			if plain then
				Engine.Exec( controller, "bind " .. ways[i][1] .. " \"+" .. slot .. "\"" )
			else
				Engine.Exec( controller, "seta bfr_dpad_menu_" .. ways[i][2] .. " \"+smoke;wait 6;-smoke\"" )
				Engine.Exec( controller, "bind " .. ways[i][1] .. " \"vstr bfr_dpad_menu_" .. ways[i][2] .. "\"" )
			end
		elseif ways[i][1] == useButton and not plain then
			-- (The D-pad button picked in bfr_keybinds.cfg as an extra Use button: Use in a match only,
			-- its own D-pad way in the menus. BFR's in-game menu takes it as select, BFR.gsc fr_menu_act_watch.)
			Engine.Exec( controller, "bind " .. ways[i][1] .. " \"+activate\"" )
		elseif plain then
			Engine.Exec( controller, "bind " .. ways[i][1] .. " \"+" .. slot .. "\"" )
		else
			Engine.Exec( controller, "seta bfr_dpad_" .. ways[i][2] .. " \"+" .. slot .. ";wait 6;-" .. slot .. "\"" )
			Engine.Exec( controller, "bind " .. ways[i][1] .. " \"vstr bfr_dpad_" .. ways[i][2] .. "\"" )
		end
		Engine.Exec( controller, "bind2 " .. ways[i][1] .. " \"\"" )
	end
	CoD.BFR.ShoulderBinds( controller, plain, useButton )
	CoD.BFR.MenuBinds( controller )
end

-- R1 as the extra Use (bfr_use_button's default, v1.192): in a match R1 is Use and L1 the lethal
-- grenade (the BFR menu has the D-pad now, and BFR rooms have no tactical grenades); in the menus both
-- are the game's own again (L1 tactical, R1 lethal), as they are with any other Use button.
-- (bfr_pad_r1: they were swapped, so they're put back even once R1 isn't the Use button any more.)
CoD.BFR.ShoulderBinds = function ( controller, plain, useButton )
	-- (L1 as the extra Use, the user's correction: R1 stays the lethal grenade. In a match L1 is Use, in
	-- the menus the tactical again.)
	if useButton == "BUTTON_LSHLDR" and not plain then
		Engine.Exec( controller, "bind BUTTON_LSHLDR \"+activate\"" )
		Engine.Exec( controller, "seta bfr_pad_l1 \"1\"" )
	elseif useButton == "BUTTON_LSHLDR" or UIExpression.DvarString( nil, "bfr_pad_l1" ) == "1" then
		Engine.Exec( controller, "bind BUTTON_LSHLDR \"+smoke\"" )
		Engine.Exec( controller, "seta bfr_pad_l1 \"0\"" )
	end
end

-- ------------------------------------------------------------------
-- Updates: what the records helper last found (bfrupdatedata.lua, CoD.BFRUpdateData): state "none" (not
-- checked yet), "uptodate", "available", "downloading", "ready" (goes in when the game closes), "failed"
-- or "offline". Its commands go the clips' way (CoD.BFR.ClipCommand, id "update").
-- ------------------------------------------------------------------
CoD.BFR.LoadUpdate = function ()
	CoD.BFRUpdateData = nil
	if package ~= nil and package.loaded ~= nil then
		package.loaded["T6.BFRUpdateData"] = nil
		package.loaded["t6.bfrupdatedata"] = nil
	end
	pcall( require, "T6.BFRUpdateData" )
	if CoD.BFRUpdateData ~= nil then
		CoD.BFR.lastUpdate = CoD.BFRUpdateData
	end
	return CoD.BFR.lastUpdate or {}
end

-- Whether there's an update on its way in (out, downloading, downloaded, or the game restarting for it).
CoD.BFR.UpdatePending = function ( u )
	local state = u.state or "none"
	return state == "available" or state == "downloading" or state == "ready" or state == "restarting" or state == "closing" or state == "failed"
end

-- One line for where updates are, and its colour (nil: nothing to say).
CoD.BFR.UpdateWords = function ( u )
	local state = u.state or "none"
	if state == "available" then
		return "UPDATE AVAILABLE: " .. (u.latest or ""), CoD.BOIIOrange
	elseif state == "downloading" then
		return "Downloading " .. (u.latest or "the update") .. "...  " .. tostring( u.got or 0 ) .. " of " .. tostring( u.mb or 0 ) .. " MB", CoD.BOIIOrange
	elseif state == "ready" then
		return (u.latest or "The update") .. " is ready: close the game to update", CoD.BOIIOrange
	elseif state == "restarting" or state == "closing" then
		return "Closing the game to update...", CoD.BOIIOrange
	elseif state == "failed" then
		return "The update didn't download. Try again in Updates.", { r = 0.85, g = 0.35, b = 0.3 }
	end
	return nil
end

-- Words on a button pulsing white / orange until it's picked (then orange, as any picked button): the
-- main menu's UPDATE NOW. The game's buttons keep their words' colour to themselves, so the pulsing words
-- are a copy on top of the button's own, in the same place.
CoD.BFR.UpdatePulse = { ms = 900 }

CoD.BFR.AddPulse = function ( button, label )
	local font = CoD.CoD9Button.Font or CoD.fonts.Condensed
	local height = CoD.CoD9Button.TextHeight or CoD.textSize.Condensed
	local words = LUI.UIText.new()
	words:setLeftRight( true, true, CoD.BFR.TvBox.textLeft, 0 )
	words:setTopBottom( false, false, -height / 2, height / 2 )
	words:setFont( font )
	words:setAlignment( LUI.Alignment.Left )
	words:setText( label )
	button:addElement( words )
	local focused = false
	local bright = false
	local function pulse()
		if focused then
			return
		end
		bright = not bright
		words:beginAnimation( "bfr_pulse", CoD.BFR.UpdatePulse.ms )
		if bright then
			words:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
		else
			words:setRGB( 1, 1, 1 )
		end
	end
	words:registerEventHandler( "transition_complete_bfr_pulse", function ( self, event )
		if event == nil or not event.interrupted then
			pulse()
		end
	end )
	local handlers = button.m_eventHandlers or {}
	local gain = handlers.gain_focus
	local lose = handlers.lose_focus
	if lose == nil and LUI.UIButton ~= nil then
		lose = LUI.UIButton.loseFocus
	end
	button:registerEventHandler( "gain_focus", function ( self, event )
		local result = nil
		if gain ~= nil then
			result = gain( self, event )
		end
		focused = true
		words:beginAnimation( "bfr_still", 1 )
		words:setAlpha( 0 )
		return result
	end )
	button:registerEventHandler( "lose_focus", function ( self, event )
		local result = nil
		if lose ~= nil then
			result = lose( self, event )
		end
		focused = false
		words:beginAnimation( "bfr_still", 1 )
		words:setAlpha( 1 )
		words:setRGB( 1, 1, 1 )
		bright = false
		pulse()
		return result
	end )
	words:setRGB( 1, 1, 1 )
	pulse()
end

-- Under the main menu's version: the update line, read again every few seconds. A click opens Updates.
-- An update out (or downloaded) also opens Updates by itself, once a game, the first time the main menu is
-- showing with nothing on top of it.
CoD.BFR.AddUpdateLine = function ( menu, parent, top )
	local small = CoD.textSize.ExtraSmall
	local line = CoD.BFR.AddText( parent, "", 0, 600, top, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange )
	-- (pop: the timer's turn, with the menu up; never while it's still being made.)
	local show = function ( pop )
		local u = CoD.BFR.LoadUpdate()
		local words, colour = CoD.BFR.UpdateWords( u )
		line:setText( words or "" )
		if colour ~= nil then
			line:setRGB( colour.r, colour.g, colour.b )
		end
		local state = u.state or "none"
		if pop and (state == "available" or state == "ready") and CoD.BFR.updateShown ~= (u.latest or "") .. state and menu.occludedBy == nil then
			CoD.BFR.updateShown = (u.latest or "") .. state
			menu:openPopup( "BFRUpdates", menu.m_ownerController or 0 )
		end
	end
	line:registerEventHandler( "bfr_update_line", function ( self, event )
		show( true )
	end )
	line:addElement( LUI.UITimer.new( 3000, "bfr_update_line", false ) )
	-- (And once a second after the menu is up, so an update's popup opens straight away.)
	line:addElement( LUI.UITimer.new( 1000, "bfr_update_line", true ) )
	CoD.BFR.ClickSpot( parent, 0, 420, top - 2, top + small + 4, function ( event )
		menu:openPopup( "BFRUpdates", event.controller or menu.m_ownerController or 0 )
	end )
	show()
end

-- (How many lines of the release's notes the popup has room for.)
CoD.BFR.UpdateNotes = 4
-- (CLOSE GAME: how long to wait for the helper to say it's ready for the game to close, in seconds.)
CoD.BFR.RestartWait = 10

-- UPDATES: the new version and its notes, then one button that does the next thing: UPDATE NOW
-- (downloads it, with a bar), CLOSE GAME (the game closes and the helper puts the update in; you open the
-- game again yourself: v1.191, it used to start again by itself, which didn't work for everyone), or
-- CHECK NOW with nothing new. Esc / Back for later.
LUI.createMenu.BFRUpdates = function ( controller )
	local popup = CoD.Menu.NewMediumPopup( "BFRUpdates" )
	popup.m_ownerController = controller
	popup:addTitle( "UPDATES" )
	popup:addBackButton()
	local top = CoD.textSize.Big + 16
	local normal = CoD.textSize.Default
	local small = CoD.textSize.ExtraSmall
	local text = CoD.BFR.AddText
	local width = 600
	local headline = text( popup, "", 0, width, top, CoD.fonts.Default, normal )
	local mine = text( popup, "", 0, width, top + normal + 2, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	local notes = {}
	local notesTop = top + normal + small + 12
	for n = 1, CoD.BFR.UpdateNotes, 1 do
		notes[n] = text( popup, "", 0, width, notesTop + (n - 1) * (small + 2), CoD.fonts.ExtraSmall, small )
	end
	-- The download bar, and two lines for where things are.
	local barTop = notesTop + CoD.BFR.UpdateNotes * (small + 2) + 8
	local barW = 400
	local barH = 8
	local track = LUI.UIImage.new()
	track:setLeftRight( true, false, 0, barW )
	track:setTopBottom( true, false, barTop, barTop + barH )
	track:setRGB( 1, 1, 1 )
	track:setAlpha( 0 )
	popup:addElement( track )
	local fill = LUI.UIImage.new()
	fill:setLeftRight( true, false, 0, 0 )
	fill:setTopBottom( true, false, barTop, barTop + barH )
	fill:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	fill:setAlpha( 0 )
	popup:addElement( fill )
	local statusTop = barTop + barH + 6
	local status = text( popup, "", 0, width, statusTop, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	local status2 = text( popup, "", 0, width, statusTop + small + 2, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	local listTop = statusTop + small * 2 + 12
	local list = CoD.ButtonList.new( {
		leftAnchor = true,
		rightAnchor = false,
		left = 0,
		right = 320,
		topAnchor = true,
		bottomAnchor = false,
		top = listTop,
		bottom = listTop + CoD.CoD9Button.Height
	} )
	popup:addElement( list )
	local main = list:addButton( "CHECK NOW" )
	main:setActionEventName( "bfr_update_main" )
	local asked = nil
	local waited = 0
	local show = function ()
		local u = CoD.BFR.LoadUpdate()
		local state = u.state or "none"
		local pending = CoD.BFR.UpdatePending( u )
		mine:setText( "You have " .. (u.current or CoD.BFR.Version or "") .. "." )
		if pending then
			headline:setText( (u.latest or "A new version") .. " is out!" )
			headline:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
		elseif state == "uptodate" then
			headline:setText( "You have the latest version." )
			headline:setRGB( 1, 1, 1 )
		else
			headline:setText( "" )
		end
		local lines = {}
		if pending then
			lines = u.notes or {}
		end
		for n = 1, CoD.BFR.UpdateNotes, 1 do
			local l = lines[n] or ""
			if n == CoD.BFR.UpdateNotes and #lines > n then
				l = "..."
			end
			notes[n]:setText( CoD.BFR.Shorten and CoD.BFR.Shorten( l, CoD.fonts.ExtraSmall, small, width - 10 ) or l )
		end
		-- The bar: while it downloads (full once it's in).
		local part = nil
		if state == "downloading" then
			part = 0
			if (u.mb or 0) > 0 then
				part = math.min( 1, (u.got or 0) / u.mb )
			end
		elseif state == "ready" or state == "restarting" or state == "closing" then
			part = 1
		end
		if part ~= nil then
			track:setAlpha( 0.15 )
			fill:setAlpha( 1 )
			fill:setLeftRight( true, false, 0, math.floor( barW * part ) )
		else
			track:setAlpha( 0 )
			fill:setAlpha( 0 )
		end
		local label = "CHECK NOW"
		local a, b = "", ""
		if state == "available" then
			label = "UPDATE NOW"
			a = tostring( u.mb or 0 ) .. " MB. Then close the game and open it again, and it's in."
		elseif state == "downloading" then
			label = "DOWNLOADING..."
			a = "Downloading: " .. tostring( u.got or 0 ) .. " of " .. tostring( u.mb or 0 ) .. " MB"
		elseif state == "ready" then
			label = "CLOSE GAME"
			a = "Downloaded. CLOSE GAME, then open the game again."
			b = "The update goes in while the game is closed."
		elseif state == "restarting" or state == "closing" then
			label = "CLOSING..."
			a = "Closing the game. Open it again to play the new version."
		elseif state == "failed" then
			label = "TRY AGAIN"
			a = "The download didn't work"
			if u.why ~= nil and u.why ~= "" then
				a = a .. " (" .. u.why .. ")"
			end
			a = a .. "."
		elseif state == "offline" then
			a = "Couldn't reach GitHub. Check your internet, then CHECK NOW."
		elseif state == "none" then
			a = "Not checked yet. Is the records helper running?"
		elseif u.checked ~= nil and u.checked ~= "" then
			a = "Last checked " .. u.checked
		end
		if asked == "check" and not pending then
			a = "Checking..."
		elseif asked == "restart" and state == "ready" then
			label = "CLOSING..."
			a = "Getting the update ready..."
			b = ""
		elseif asked == "lost" then
			a = "The records helper didn't answer. Close the game: the update goes in then."
			b = ""
		end
		main:setLabel( label )
		status:setText( a )
		status2:setText( b )
	end
	popup:registerEventHandler( "bfr_update_tick", function ( self, event )
		show()
		local u = CoD.BFR.lastUpdate or {}
		if asked == "check" and u.checked ~= self.bfrChecked then
			asked = nil
		end
		-- CLOSE GAME: quit once the helper says it's waiting for the game to close.
		if asked == "restart" then
			if u.state == "closing" or u.state == "restarting" then
				asked = "quit"
				Engine.Exec( controller, "quit" )
			else
				waited = waited + 1
				if waited > CoD.BFR.RestartWait then
					asked = "lost"
					show()
				end
			end
		end
	end )
	popup:addElement( LUI.UITimer.new( 1000, "bfr_update_tick", false ) )
	popup:registerEventHandler( "bfr_update_main", function ( self, event )
		local u = CoD.BFR.lastUpdate or {}
		local state = u.state or "none"
		if state == "available" or state == "failed" then
			CoD.BFR.ClipCommand( controller, "getupdate", "update", "" )
			CoD.BFR.lastUpdate.state = "downloading"
			CoD.BFR.lastUpdate.got = 0
		elseif state == "ready" then
			if asked ~= "restart" and asked ~= "quit" then
				asked = "restart"
				waited = 0
				CoD.BFR.ClipCommand( controller, "closeupdate", "update", "" )
			end
		elseif state == "downloading" or state == "restarting" or state == "closing" then
			return
		else
			asked = "check"
			self.bfrChecked = u.checked
			CoD.BFR.ClipCommand( controller, "checkupdate", "update", "" )
		end
		Engine.PlaySound( "cac_grid_nav" )
		show()
	end )
	main:processEvent( {
		name = "gain_focus"
	} )
	show()
	Engine.PlaySound( "cac_loadout_edit_sel" )
	return popup
end

-- What's new on BFR TV's COMMUNITY (bfrclips.lua: CoD.BFR.TvLook): the newest post by someone else, and
-- the newest seen there (bfr_tv_seen, kept in the mod's settings).
CoD.BFR.TvNewest = function ()
	local data = CoD.BFR.lastClips or {}
	local list = data.everyone or {}
	local me = ""
	pcall( function ()
		me = UIExpression.GetSelfGamertag( 0 ) or ""
	end )
	local newest = 0
	for i = 1, #list, 1 do
		local c = list[i]
		if type( c.when ) == "number" and newest < c.when and c.author ~= me then
			newest = c.when
		end
	end
	return newest
end

CoD.BFR.TvSeen = function ()
	return tonumber( UIExpression.DvarString( nil, "bfr_tv_seen" ) or "" ) or 0
end

-- BFR TV's play box, just after its name: white with a dark triangle, orange with a white one when the
-- button is picked (like the text). textLeft: where the button's text starts (tuned from a screenshot).
CoD.BFR.TvBox = { textLeft = 0, gap = 10 }

CoD.BFR.AddTvBox = function ( button, words )
	local font = CoD.CoD9Button.Font or CoD.fonts.Condensed
	local height = CoD.CoD9Button.TextHeight or CoD.textSize.Condensed
	-- (GetTextDimensions gives left, top, right, bottom: as four values, or in a table.)
	local wide = 0
	local ok, l, t, r = pcall( GetTextDimensions, words, font, height )
	if ok and type( l ) == "table" and l[3] ~= nil then
		wide = l[3] - (l[1] or 0)
	elseif ok and type( l ) == "number" and type( r ) == "number" then
		wide = r - l
	end
	if wide <= 0 then
		wide = math.floor( height * 0.5 * string.len( words ) )
	end
	local boxH = math.floor( height * 0.62 )
	local boxW = math.floor( boxH * 1.5 )
	local left = CoD.BFR.TvBox.textLeft + wide + CoD.BFR.TvBox.gap
	local box = LUI.UIImage.new()
	box:setLeftRight( true, false, left, left + boxW )
	box:setTopBottom( false, false, -boxH / 2, boxH / 2 )
	box:setImage( RegisterMaterial( "bfr_play_box" ) )
	button:addElement( box )
	local tri = math.floor( boxH * 0.8 )
	local play = LUI.UIImage.new()
	play:setLeftRight( true, false, left + (boxW - tri) / 2, left + (boxW - tri) / 2 + tri )
	play:setTopBottom( false, false, -tri / 2, tri / 2 )
	play:setImage( RegisterMaterial( "bfr_play" ) )
	button:addElement( play )
	local function paint( on )
		if on then
			box:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			play:setRGB( 1, 1, 1 )
		else
			box:setRGB( 1, 1, 1 )
			play:setRGB( 0.08, 0.08, 0.08 )
		end
	end
	paint( false )
	-- (The button's own focus handlers, with the box's colour change after each.)
	local handlers = button.m_eventHandlers or {}
	local gain = handlers.gain_focus
	local lose = handlers.lose_focus
	if lose == nil and LUI.UIButton ~= nil then
		lose = LUI.UIButton.loseFocus
	end
	button:registerEventHandler( "gain_focus", function ( self, event )
		local result = nil
		if gain ~= nil then
			result = gain( self, event )
		end
		paint( true )
		return result
	end )
	button:registerEventHandler( "lose_focus", function ( self, event )
		local result = nil
		if lose ~= nil then
			result = lose( self, event )
		end
		paint( false )
		return result
	end )
end

-- The key and controller button that open the BFR menu, from bfr_keybinds.cfg in the mod's folder
-- (bfr_menu_key, bfr_menu_button; run when the main menu opens). The menu opens on the tactical grenade's
-- command (+smoke: BFR rooms have no tactical grenades), so the picked ones are bound to it. A blank key:
-- just the tactical grenade's key, as set in the game's Controls. A blank button: D-pad left (v1.192,
-- CoD.BFR.PadButtons). A key picked before and since changed is unbound (bfr_menu_bound: the ones this
-- put on +smoke).
CoD.BFR.MenuBinds = function ( controller )
	local key = string.upper( UIExpression.DvarString( nil, "bfr_menu_key" ) or "" )
	-- (The controller's two, as worked out from the file: CoD.BFR.PadButtons. "" for none.)
	local button, use = CoD.BFR.PadButtons()
	local was = UIExpression.DvarString( nil, "bfr_menu_bound" ) or ""
	local now = ""
	for old in string.gmatch( was, "[^ ]+" ) do
		-- (Not a D-pad button: DpadBinds, just before this, already gave it back its own bind. Nor L1 / R1:
		-- CoD.BFR.ShoulderBinds puts those back.)
		if old ~= key and old ~= button and old ~= use and string.sub( old, 1, 5 ) ~= "DPAD_" and old ~= "BUTTON_LSHLDR" and old ~= "BUTTON_RSHLDR" then
			Engine.Exec( controller, "unbind " .. old )
		end
	end
	if key ~= "" and string.find( key, "[^%w_]" ) == nil then
		Engine.Exec( controller, "bind " .. key .. " \"+smoke\"" )
		now = key
	end
	-- (The extra Use button, bfr_use_button: a D-pad one is bound in DpadBinds, R1 in ShoulderBinds.)
	if use ~= "" and use ~= button and string.find( use, "[^%w_]" ) == nil then
		if string.sub( use, 1, 5 ) ~= "DPAD_" and use ~= "BUTTON_LSHLDR" then
			Engine.Exec( controller, "bind " .. use .. " \"+activate\"" )
		end
		now = now .. " " .. use
	end
	-- (A D-pad button is bound in DpadBinds, which keeps the other three for scrolling.)
	if button ~= "" and string.find( button, "[^%w_]" ) == nil then
		if string.sub( button, 1, 5 ) ~= "DPAD_" then
			Engine.Exec( controller, "bind " .. button .. " \"+smoke\"" )
		end
		now = now .. " " .. button
	end
	Engine.Exec( controller, "seta bfr_menu_bound \"" .. now .. "\"" )
end

-- Skipping through a film is the timeline in the film's Esc menu (bfrfilmseek.lua), which runs the film
-- fast to the point clicked. If a film is left in the middle of that, it would stay fast: so the speed is
-- put back to normal on the way into Theater and at the main menu.
CoD.BFR.FilmSpeedReset = function ( controller )
	Engine.Exec( controller, "timescale 1" )
	-- (And the Look picked for a film in its Esc menu: never left on for a game.)
	Engine.SetDvar( "bfr_look_theater", "" )
	Engine.SetDvar( "bfr_wb_show", "" )  -- (the last game's added chalks: not drawn over a film, BFR_look.csc)
	-- (A film left while a clip was rendering: its settings back as they were, bfrfilmseek.lua.)
	local undo = UIExpression.DvarString( nil, "bfr_render_undo" )
	if undo ~= nil and undo ~= "" then
		local maxfps, draw2d, hud = string.match( undo, "^([^;]*);([^;]*);?([^;]*)$" )
		if hud == nil or hud == "" then
			hud = "1"
		end
		Engine.Exec( controller, "set bfrloop \"\"; fixedtime_float 0; fixedtime 0; com_maxfps " .. (maxfps or "85") .. "; cg_draw2D " .. (draw2d or "1") .. "; hud_enable " .. hud )
		Engine.SetDvar( "bfr_render_undo", "" )
	end
end

-- The main lobby's ticker: a thin strip along the bottom of the screen that scrolls through your records
-- someone took in the last week ("Newguy took your Diner / Default solo record: Round 25 ..."), from the
-- records helper (bfrtakendata.lua in the mod's ui\t6 folder). Nothing at all while there are none.
CoD.BFR.Ticker = { height = 26, bottom = 58, label = 150, speed = 1.5, gap = "          " }

CoD.BFR.LoadTaken = function ()
	CoD.BFRTakenData = nil
	if package ~= nil and package.loaded ~= nil then
		package.loaded["T6.BFRTakenData"] = nil
		-- (The game keeps loaded files under their names in small letters: that one is cleared too.)
		package.loaded["t6.bfrtakendata"] = nil
	end
	pcall( require, "T6.BFRTakenData" )
	return CoD.BFRTakenData
end

CoD.BFR.AddTicker = function ( menu )
	local data = CoD.BFR.LoadTaken()
	if data == nil or data.items == nil or #data.items == 0 then
		return
	end
	local T = CoD.BFR.Ticker
	local size = CoD.textSize.ExtraSmall
	local line = ""
	for i = 1, #data.items, 1 do
		local item = data.items[i]
		if i > 1 then
			line = line .. T.gap
		end
		line = line .. item.text
		if item.ago ~= nil and item.ago ~= "" then
			line = line .. "  -  " .. item.ago .. " ago"
		end
	end
	local strip = LUI.UIElement.new()
	strip:setLeftRight( true, true, 0, 0 )
	strip:setTopBottom( false, true, -T.bottom - T.height, -T.bottom )
	menu:addElement( strip )
	local back = LUI.UIImage.new()
	back:setLeftRight( true, true, 0, 0 )
	back:setTopBottom( true, true, 0, 0 )
	back:setRGB( 0, 0, 0 )
	back:setAlpha( 0.6 )
	strip:addElement( back )
	-- The scrolling words, inside a window that hides them where they leave it.
	local window = LUI.UIElement.new()
	window:setLeftRight( true, true, T.label, 0 )
	window:setTopBottom( true, true, 0, 0 )
	pcall( window.setUseStencil, window, true )
	strip:addElement( window )
	local words = LUI.UIText.new()
	local width = string.len( line ) * size * 0.5 + 40
	words:setTopBottom( false, false, -size / 2, size / 2 )
	words:setFont( CoD.fonts.ExtraSmall )
	words:setAlignment( LUI.Alignment.Left )
	words:setText( line )
	window:addElement( words )
	-- The label, on its own orange block at the left.
	local tag = LUI.UIImage.new()
	tag:setLeftRight( true, false, 0, T.label - 8 )
	tag:setTopBottom( true, true, 0, 0 )
	tag:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	tag:setAlpha( 0.9 )
	strip:addElement( tag )
	local label = LUI.UIText.new()
	label:setLeftRight( true, false, 0, T.label - 8 )
	label:setTopBottom( false, false, -size / 2, size / 2 )
	label:setFont( CoD.fonts.ExtraSmall )
	label:setAlignment( LUI.Alignment.Center )
	label:setRGB( 0, 0, 0 )
	if #data.items == 1 then
		label:setText( "RECORD TAKEN" )
	else
		label:setText( #data.items .. " RECORDS TAKEN" )
	end
	strip:addElement( label )
	-- From the right edge to off the left, then round again.
	local start = 720
	local x = start
	words:setLeftRight( true, false, x, x + width )
	strip:registerEventHandler( "bfr_ticker_step", function ( self, event )
		x = x - T.speed
		if x < -width then
			x = start
		end
		words:setLeftRight( true, false, x, x + width )
	end )
	strip:addElement( LUI.UITimer.new( 16, "bfr_ticker_step", false ) )
end

CoD.BFR.RecordsURL = "https://script.google.com/macros/s/AKfycbw13-FkHmbY6iU6sDReNgqvUWrh_cK68jHlwQuzk-E7NcP3XA-Y57Ff1b6crH-xD5KT0w/exec"

-- rooms.json begin: Rooms (tools\rooms.ps1 writes these lines from rooms.json: change that, not them)
CoD.BFR.Rooms = {
	{ id = "shaft", zones = "Default", image = "bfr_shaft_list", listImage = "bfr_shaft_list", zoneImages = { "bfr_shaft_default" }, name = "SHAFT", mapkey = "dierise", map = "zm_highrise", loc = "rooftop", group = "zclassic", gametype = "zclassic", desc = "The hallway at the bottom of the spawn elevator. Six open windows, Olympia wallbuy and Jug." },
	{ id = "topbarn", zones = "Default", image = "bfr_topbarn_list", listImage = "bfr_topbarn_list", zoneImages = { "bfr_topbarn_default" }, name = "TOP BARN", mapkey = "farm", map = "zm_transit", loc = "farm", group = "zsurvival", gametype = "zstandard", desc = "The barn's second floor on Farm. Olympia wallbuy." },
	{ id = "corridor", zones = "Default, M14 Side, Olympia Side", image = "bfr_corridor_list", listImage = "bfr_corridor_list", zoneImages = { "bfr_corridor_default", "bfr_corridor_m14", "bfr_corridor_olympia" }, name = "CORRIDOR", mapkey = "dierise", map = "zm_highrise", loc = "rooftop", group = "zclassic", gametype = "zclassic", desc = "The hallway next to the power room, elevator room, and storage room. Four windows, M14, Olympia, and nades." },
	{ id = "candy", zones = "Default, M14 Side, Olympia Side, Both Sides, Double Side", image = "bfr_candy_list", listImage = "bfr_candy_list", zoneImages = { "bfr_candy_default", "bfr_candy_m14", "bfr_candy_olympia", "bfr_candy_both", "bfr_candy_double" }, name = "CANDY SHOP", mapkey = "buried", map = "zm_buried", loc = "processing", group = "zclassic", gametype = "zclassic", desc = "Both downstairs rooms. Two windows, two uncontrolled spawns. M14 wallbuy and claymores." },
	{ id = "church", zones = "Default, M14 Side, Olympia Side, Double Side", image = "bfr_church_list", listImage = "bfr_church_list", zoneImages = { "bfr_church_default", "bfr_church_m14", "bfr_church_olympia", "bfr_church_double" }, name = "CHURCH", mapkey = "buried", map = "zm_buried", loc = "processing", group = "zclassic", gametype = "zclassic", desc = "The church where Vulture Aid was, both floors. Three windows and an M14 wallbuy." },
	{ id = "diner", zones = "Default, Roof, Both Sides", image = "bfr_diner_list", listImage = "bfr_diner_list", zoneImages = { "bfr_diner_default", "bfr_diner_roof", "bfr_diner_both" }, name = "DINER", mapkey = "transit", map = "zm_transit", loc = "transit", group = "zclassic", gametype = "zclassic", desc = "Inside the Diner. Four windows and the M14." },
	{ id = "garage", zones = "Default, Alley, Both Sides", image = "bfr_garage_list", listImage = "bfr_garage_list", zoneImages = { "bfr_garage_default", "bfr_garage_backlot", "bfr_garage_both" }, name = "GARAGE", mapkey = "transit", map = "zm_transit", loc = "transit", group = "zclassic", gametype = "zclassic", desc = "The Garage lobby and repair bay. Four windows, M14 wallbuy, and nades." },
	{ id = "warehouse", zones = "Default, M14 Side, Olympia Side, Double Side", image = "bfr_warehouse_list", listImage = "bfr_warehouse_list", zoneImages = { "bfr_warehouse_default", "bfr_warehouse_m14", "bfr_warehouse_olympia", "bfr_warehouse_double" }, name = "WAREHOUSE", mapkey = "transit", map = "zm_transit", loc = "transit", group = "zclassic", gametype = "zclassic", desc = "The Power Station room past the power door, with the lava pit. M14, Olympia, and nades." },
	{ id = "cellblock", zones = "Default", image = "bfr_cellblock_list", listImage = "bfr_cellblock_list", zoneImages = { "bfr_cellblock_default" }, name = "MOB - M14 SIDE", mapkey = "prison", map = "zm_prison", loc = "prison", group = "zclassic", gametype = "zclassic", desc = "The M14 side of the MOTD first room. Two windows and a boardable library door. Starting with one afterlife and Brutus on round 13." },
	{ id = "cdstreet", zones = "Default, M14 Side, Olympia Side", image = "bfr_cdstreet_list", listImage = "bfr_cdstreet_list", zoneImages = { "bfr_cdstreet_default", "bfr_cdstreet_m14", "bfr_cdstreet_olympia" }, name = "C-D STREET", mapkey = "prison", map = "zm_prison", loc = "prison", group = "zclassic", gametype = "zclassic", desc = "The street between cell blocks C and D, the library, and broadway. M14, nades and the Olympia." },
	{ id = "yellowhouse", zones = "Default, Whole House", image = "bfr_yellowhouse_list", listImage = "bfr_yellowhouse_list", zoneImages = { "bfr_yellowhouse_default", "bfr_yellowhouse_whole" }, name = "YELLOW HOUSE", mapkey = "nuked", map = "zm_nuked", loc = "nuked", group = "zsurvival", gametype = "zstandard", desc = "Downstairs only. The garage, kitchen, living room, and stairs. No controlled spawns and a Remington wallbuy.\n\nRemember to shoot down the bike." },
	{ id = "driveway", zones = "Default, House Only, Driveway", image = "bfr_driveway_list", listImage = "bfr_driveway_list", zoneImages = { "bfr_driveway_default", "bfr_driveway_house", "bfr_driveway_driveway" }, name = "GREEN HOUSE", mapkey = "nuked", map = "zm_nuked", loc = "nuked", group = "zsurvival", gametype = "zstandard", desc = "The driveway, garage, living room, and bedroom with a dropdown spot on the balcony. M14 wallbuy and nades." },
	{ id = "trenches", isNew = true, zones = "Default, Gen 3 Trench", image = "bfr_trenches_list", listImage = "bfr_trenches_list", zoneImages = { "bfr_trenches_default", "bfr_trenches_gen3" }, name = "TRENCHES", mapkey = "tomb", map = "zm_tomb", loc = "tomb", group = "zclassic", gametype = "zclassic", desc = "The two trenches off the spawn room. Gen 2: Remington and claymores. Gen 3: B23R, fire tunnel shut." }
}
-- rooms.json end: Rooms

-- zones: as BFR.gsc's fr_add_zone names them, Default first.
-- image: the picture shown while a room is highlighted: the room's own (a "bfr_" material in mod.ff, its
-- Default zone's, with faded edges: bfr_<room>_menu), or for now the game's own picture of its map and start location, from Custom Games.
-- zoneImages: the room's own picture for each zone, in the zones' order, shown in the lobby.
-- rooms.json begin: MainRooms (tools\rooms.ps1 writes these lines from rooms.json: change that, not them)
CoD.BFR.MainRooms = { "shaft", "topbarn", "diner", "garage", "warehouse", "corridor", "candy", "cellblock", "cdstreet", "yellowhouse", "driveway", "church" }
-- rooms.json end: MainRooms

-- The maps in the games' order (as the in-game All Rooms folder).
CoD.BFR.Maps = {
	{ key = "transit", image = "menu_zm_transit_zencounter_diner", name = "TRANZIT" },  -- (the game's own Diner picture, as the other maps' folders; the rooms inside have their own) (v1.2, the user: one TranZit category for the Diner, the Garage and the Warehouse; the records' map name stays "Diner")
	{ key = "farm", image = "menu_zm_transit_zsurvival_farm", name = "FARM" },
	{ key = "nuked", image = "menu_zm_nuked_zsurvival_nuked", name = "NUKETOWN" },
	{ key = "dierise", image = "menu_zm_highrise_zclassic_rooftop", name = "DIE RISE" },
	{ key = "buried", image = "menu_zm_buried_zclassic_processing", name = "BURIED" },
	{ key = "prison", image = "menu_zm_prison_zclassic_prison", name = "MOB OF THE DEAD" },
	{ key = "tomb", image = "menu_zm_tomb_zclassic_tomb", name = "ORIGINS" }  -- (v1.3; the picture's name guessed from the others' pattern)
}

CoD.BFR.MapName = function ( key )
	for i = 1, #CoD.BFR.Maps, 1 do
		if CoD.BFR.Maps[i].key == key then
			return CoD.BFR.Maps[i].name
		end
	end
	return key
end

CoD.BFR.RoomById = function ( id )
	for i = 1, #CoD.BFR.Rooms, 1 do
		if CoD.BFR.Rooms[i].id == id then
			return CoD.BFR.Rooms[i]
		end
	end
	return nil
end

-- Main lobby: Play. The same checks Custom Games made before letting you pick a map, then the rooms
-- (a full screen menu, as the game's own map picker; Back goes to the main lobby).
CoD.BFR.OpenRooms = function ( menu, event )
	if CoD.MainLobby.ShouldPreventCreateLobby() then
		return
	elseif CoD.MainLobby.OnlinePlayAvailable( menu, event ) == 1 and CoD.MainLobby.IsControllerCountValid( menu, event.controller, UIExpression.DvarInt( nil, "party_maxlocalplayers_privatematch" ) ) == 1 then
		-- (ALL ROOMS first, always; FEATURED is the second tab, the user, v1.192.)
		menu:openMenu( "BFRRooms", event.controller )
		menu:close()
	end
end

-- Go to another of the room menus (this one closes; Back comes back to it).
CoD.BFR.GoTo = function ( menu, name, controller )
	menu:openMenu( name, controller )
	menu:close()
end

-- A menu with a title and a list of buttons, laid out as the main lobby's.
-- items: { label, hint, event, handler } or { spacer = true }
CoD.BFR.NewListMenu = function ( name, controller, title, previous, items, tab )
	local menu = CoD.Menu.New( name )
	menu.m_ownerController = controller
	menu:setPreviousMenu( previous )
	menu:addTitle( title )
	menu:addSelectButton()
	menu:addBackButton()
	local listTop = CoD.textSize.Big + 30
	if tab ~= nil then
		listTop = listTop + CoD.BFR.Tabs.drop
		CoD.BFR.AddTabs( menu, controller, tab )
	end
	local list = CoD.ButtonList.new( {
		leftAnchor = true,
		rightAnchor = false,
		left = 0,
		right = 600,
		topAnchor = true,
		bottomAnchor = true,
		top = listTop,
		bottom = -80
	} )
	menu:addElement( list )
	menu.buttonList = list

	-- The highlighted item's picture, to the right of the list.
	for i = 1, #items, 1 do
		if items[i].image ~= nil and menu.preview == nil then
			menu.preview = LUI.UIStreamedImage.new( {
				leftAnchor = true,
				rightAnchor = false,
				left = CoD.BFR.PreviewLeft,
				right = CoD.BFR.PreviewLeft + CoD.BFR.PreviewWidth,
				topAnchor = true,
				bottomAnchor = false,
				top = CoD.BFR.PreviewTop,
				bottom = CoD.BFR.PreviewTop + CoD.BFR.PreviewHeight,
				alpha = 0
			} )
			menu:addElement( menu.preview )
			-- The rusted metal frame round the mod's own room pictures (with its shadow), over the picture.
			menu.previewFrame = LUI.UIImage.new()
			menu.previewFrame:setLeftRight( true, false, 0, 0 )
			menu.previewFrame:setTopBottom( true, false, 0, 0 )
			menu.previewFrame:setImage( RegisterMaterial( "bfr_menu_frame" ) )
			menu.previewFrame:setAlpha( 0 )
			menu:addElement( menu.previewFrame )

			-- The room's zones, in their own section to the right of the picture: a faint dark panel with a
			-- small ZONES heading and a zone per line (the user's layout, 2026-11-09). Placed by ShowPreview.
			menu.zoneBack = LUI.UIImage.new()
			menu.zoneBack:setLeftRight( true, false, 0, 0 )
			menu.zoneBack:setTopBottom( true, false, 0, 0 )
			menu.zoneBack:setRGB( 1, 1, 1 )  -- (a faint light panel: black doesn't show on the dark backdrop)
			menu.zoneBack:setAlpha( 0 )
			menu:addElement( menu.zoneBack )
			menu.zoneTitle = CoD.BFR.AddText( menu, "", 0, 0, 0, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, CoD.BFR.Grey )
			menu.zoneLines = {}
			for k = 1, CoD.BFR.ZonePanel.most, 1 do
				menu.zoneLines[k] = CoD.BFR.AddText( menu, "", 0, 0, 0, CoD.fonts.Default, CoD.textSize.Default )
			end

			-- Its text, under it: a heading (the room), then the description.
			menu.infoLines = {}
			local top = CoD.BFR.PreviewTop + CoD.BFR.PreviewHeight + 15
			for k = 1, CoD.BFR.InfoLines, 1 do
				local colour = nil
				if k == 1 then
					colour = CoD.BOIIOrange
				end
				menu.infoLines[k] = CoD.BFR.AddText( menu, "", CoD.BFR.PreviewLeft, CoD.BFR.PreviewLeft + CoD.BFR.PreviewWidth, top, CoD.fonts.Default, CoD.textSize.Default, colour )
				top = top + CoD.textSize.Default
			end
		end
	end
	for i = 1, #items, 1 do
		local item = items[i]
		if item.spacer then
			list:addSpacer( CoD.CoD9Button.Height / 2 )
		else
			local hint = item.hint
			if item.image ~= nil and menu.preview ~= nil then
				hint = nil
			end
			local button = list:addButton( item.label, hint )
			button:setActionEventName( item.event )
			-- (A new room: NEW just past its name, pulsing, as BFR TV's.)
			if item.newTag then
				pcall( CoD.BFR.AddRoomNewTag, button, item.label )
			end
			if item.image ~= nil and menu.preview ~= nil then
				button.bfrItem = item
				button:registerEventHandler( "gain_focus", function ( self, event )
					CoD.BFR.ShowPreview( menu, self.bfrItem )
					return CoD.CoD9Button.GainFocus( self, event )
				end )
			end
			menu:registerEventHandler( item.event, item.handler )
			if menu.firstButton == nil then
				menu.firstButton = button
			end
		end
	end
	if CoD.useController and menu.firstButton ~= nil then
		menu.firstButton:processEvent( {
			name = "gain_focus"
		} )
	end
	Engine.PlaySound( "cac_loadout_edit_sel" )
	return menu
end

-- The picture (right of the list) and the text under it.
CoD.BFR.PreviewLeft = 400
CoD.BFR.PreviewWidth = 520
CoD.BFR.PreviewTop = CoD.textSize.Big + 50
CoD.BFR.PreviewHeight = 293
-- The metal frame's layout (menu units; must match make_frame.py): its outside starts `out` left of
-- the text and `top` below PreviewTop; the bar is `bar` wide; the picture inside is picW x picH (the
-- old fade pictures' film frame size); the frame image has its shadow room (marginL/T) and is imgW x imgH.
CoD.BFR.Frame = { out = 6, top = 2, bar = 12, picW = 432, picH = 255, marginL = 16, marginT = 16, imgW = 516, imgH = 333 }
CoD.BFR.InfoLines = 9  -- heading, then the description's lines
-- The zones' panel: `gap` right of the picture's frame, `width` wide, `pad` inside it; up to `most` zones.
CoD.BFR.ZonePanel = { gap = 18, width = 158, pad = 12, most = 6 }
CoD.BFR.InfoChars = 44

-- Words into lines of at most InfoChars.
CoD.BFR.Wrap = function ( text, lines )
	-- (A blank line in the text, "\n\n", stays a blank line: each paragraph is wrapped on its own.)
	local gap = string.find( text, "\n\n", 1, true )
	if gap ~= nil then
		CoD.BFR.Wrap( string.sub( text, 1, gap - 1 ), lines )
		table.insert( lines, "" )
		CoD.BFR.Wrap( string.sub( text, gap + 2 ), lines )
		return
	end
	local line = ""
	for word in string.gmatch( text, "%S+" ) do
		if line ~= "" and string.len( line ) + 1 + string.len( word ) > CoD.BFR.InfoChars then
			table.insert( lines, line )
			line = word
		elseif line == "" then
			line = word
		else
			line = line .. " " .. word
		end
	end
	if line ~= "" then
		table.insert( lines, line )
	end
end

CoD.BFR.ShowPreview = function ( menu, item )
	menu.preview:setImage( RegisterMaterial( item.image ) )
	-- The mod's own room pictures: the plain picture inside the rusted metal frame (bfr_menu_frame,
	-- lit from the menu's planet glow, made by make_frame.py), the frame's outside just left of the
	-- text below it (by eye). The game's own pictures as they come, without it.
	local F = CoD.BFR.Frame
	if string.sub( item.image, 1, 4 ) == "bfr_" then
		local left = CoD.BFR.PreviewLeft - F.out
		local top = CoD.BFR.PreviewTop + F.top
		menu.preview:setLeftRight( true, false, left + F.bar, left + F.bar + F.picW )
		menu.preview:setTopBottom( true, false, top + F.bar, top + F.bar + F.picH )
		if menu.previewFrame ~= nil then
			menu.previewFrame:setLeftRight( true, false, left - F.marginL, left - F.marginL + F.imgW )
			menu.previewFrame:setTopBottom( true, false, top - F.marginT, top - F.marginT + F.imgH )
			menu.previewFrame:setAlpha( 1 )
		end
	else
		menu.preview:setLeftRight( true, false, CoD.BFR.PreviewLeft, CoD.BFR.PreviewLeft + CoD.BFR.PreviewWidth )
		menu.preview:setTopBottom( true, false, CoD.BFR.PreviewTop, CoD.BFR.PreviewTop + CoD.BFR.PreviewHeight )
		if menu.previewFrame ~= nil then
			menu.previewFrame:setAlpha( 0 )
		end
	end
	-- (Only the game's own pictures stream in; the mod's are in mod.ff.)
	if string.sub( item.image, 1, 4 ) ~= "bfr_" then
		menu.preview:setupUIStreamedImage( 0 )
	end
	menu.preview:setAlpha( 1 )
	local lines = { item.heading or "" }
	if item.text ~= nil then
		CoD.BFR.Wrap( item.text, lines )
	end
	for k = 1, CoD.BFR.InfoLines, 1 do
		menu.infoLines[k]:setText( lines[k] or "" )
	end
	-- The zones, in their panel right of the picture, its top level with the picture's frame.
	if menu.zoneBack ~= nil then
		local Z = CoD.BFR.ZonePanel
		local zones = {}
		if item.zones ~= nil then
			zones = CoD.BFR.ZoneList( item )
		end
		local small = CoD.textSize.ExtraSmall
		local normal = CoD.textSize.Default
		local left = CoD.BFR.PreviewLeft + CoD.BFR.PreviewWidth + Z.gap
		local top = CoD.BFR.PreviewTop
		if string.sub( item.image, 1, 4 ) == "bfr_" then
			left = CoD.BFR.PreviewLeft - F.out + F.bar * 2 + F.picW + Z.gap
			top = CoD.BFR.PreviewTop + F.top
		end
		if #zones == 0 then
			menu.zoneBack:setAlpha( 0 )
			menu.zoneTitle:setText( "" )
		else
			local count = math.min( #zones, Z.most )
			menu.zoneBack:setLeftRight( true, false, left, left + Z.width )
			menu.zoneBack:setTopBottom( true, false, top, top + Z.pad + small + 6 + count * (normal + 2) + Z.pad - 2 )
			menu.zoneBack:setAlpha( 0.09 )
			menu.zoneTitle:setLeftRight( true, false, left + Z.pad, left + Z.width )
			menu.zoneTitle:setTopBottom( true, false, top + Z.pad, top + Z.pad + small )
			menu.zoneTitle:setText( "ZONES" )
		end
		for k = 1, Z.most, 1 do
			local y = top + Z.pad + small + 6 + (k - 1) * (normal + 2)
			menu.zoneLines[k]:setLeftRight( true, false, left + Z.pad, left + Z.width )
			menu.zoneLines[k]:setTopBottom( true, false, y, y + normal )
			menu.zoneLines[k]:setText( zones[k] or "" )
		end
	end
end

-- A new room (isNew in CoD.BFR.Rooms) shows NEW beside its name in PLAY until it's picked the first
-- time (bfr_seen_<id>, kept in the mod's settings, as BFR TV's bfr_tv_seen; the user, v1.2).
CoD.BFR.RoomIsNew = function ( room )
	return room.isNew == true and UIExpression.DvarString( nil, "bfr_seen_" .. room.id ) ~= "1"
end

CoD.BFR.RoomItem = function ( room, withMap )
	return {
		newTag = CoD.BFR.RoomIsNew( room ),
		label = room.name,
		heading = room.name,
		text = room.desc,
		zones = room.zones,
		-- (Its list picture, framed by ShowPreview: bfr_<room>_list, the room's picture with the film
		-- gate's thick sides cropped, made by make_list_pics.py. The game's own picture for a room without.)
		image = room.listImage or room.image,
		event = "bfr_room_" .. room.id,
		handler = function ( menu, event )
			if CoD.BFR.RoomIsNew( room ) then
				Engine.Exec( event.controller or 0, "seta bfr_seen_" .. room.id .. " 1" )
			end
			CoD.BFR.StartRoom( menu, room, event.controller )
		end
	}
end

-- NEW on a PLAY button, just past its name (measured in the button's own font, as the game's lobby
-- measures its buttons), centred on its line.
CoD.BFR.AddRoomNewTag = function ( button, label )
	local font = CoD.CoD9Button.Font or CoD.fonts.Condensed
	local size = CoD.CoD9Button.TextHeight or CoD.textSize.Condensed
	local small = CoD.textSize.ExtraSmall
	local width = string.len( label ) * size * 0.5
	local ok, l, t, r = pcall( GetTextDimensions, label, font, size )
	if ok and type( l ) == "table" then
		width = (l[3] or 0) - (l[1] or 0)
	elseif ok and type( l ) == "number" and type( r ) == "number" then
		width = r - l
	end
	local left = width + 16
	local top = (CoD.CoD9Button.Height - small) / 2
	if CoD.BFR.AddNewTag ~= nil then
		CoD.BFR.AddNewTag( button, left, top, small )
	else
		CoD.BFR.AddText( button, "NEW", left, left + 60, top, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange )
	end
end

-- Play: the main rooms, then All Rooms.
LUI.createMenu.BFRRooms = function ( controller )
	local items = {}
	for i = 1, #CoD.BFR.MainRooms, 1 do
		local room = CoD.BFR.RoomById( CoD.BFR.MainRooms[i] )
		if room ~= nil then
			table.insert( items, CoD.BFR.RoomItem( room, true ) )
		end
	end
	-- (All Rooms, every room by map, is off the list for now (the user, 2026-11-09): every room is a main
	-- room. LUI.createMenu.BFRAllRooms is still there to put back.)
	Engine.SetDvar( "bfr_play_tab", "all" )
	-- (No FEATURED tab for now, the user, v1.2: PLAY is just the rooms. To put it back, pass 1 as the
	-- last argument here: CoD.BFR.Tabs, LUI.createMenu.BFRFeatured and the sheet's Featured list are kept.)
	return CoD.BFR.NewListMenu( "BFRRooms", controller, "PLAY", "MainLobby", items, nil )
end

-- ------------------------------------------------------------------
--  PLAY's two tabs: ALL ROOMS, every room to its lobby, and FEATURED (the user's pick of the best rooms
--  and zones, v1.17), each to its room's lobby with that zone picked. PLAY always opens on ALL ROOMS
--  (the user, v1.192; it was FEATURED first). LB / RB (or the left / right arrow keys, the prompt at the
--  bottom, Y / F, or a click on the other tab's name) swap them.
-- ------------------------------------------------------------------

CoD.BFR.Tabs = { drop = 40, gap = 40, names = { "ALL ROOMS", "FEATURED" }, menus = { "BFRRooms", "BFRFeatured" } }

-- The featured rooms, in the user's order: room id, zone number (0 = Default, as BFR.gsc's fr_zone),
-- picture, and words (the room's own words for a Default; a zone's, my drafts).
CoD.BFR.Featured = {
	{ id = "cdstreet", zone = 2, image = "bfr_cdstreet_olympia_list", desc = "The library side of C-D Street, with the Olympia." },
	{ id = "cellblock", zone = 0, image = "bfr_cellblock_list" },
	{ id = "garage", zone = 1, image = "bfr_garage_backlot_list", desc = "The alley between the Garage and the Diner. Olympia wallbuy, three ways in, and Jug when you play solo." },
	{ id = "driveway", zone = 1, image = "bfr_driveway_house", desc = "The green house only: three ways in, the kitchen door, the balcony and the hole above the garage. M14 wallbuy and nades." },
	{ id = "church", zone = 2, image = "bfr_church_olympia", desc = "The doorway end of the church and the whole upstairs, with the Olympia." },
	{ id = "corridor", zone = 0, image = "bfr_corridor_list" },
	{ id = "corridor", zone = 1, image = "bfr_corridor_m14_list", desc = "The hallway side of the Corridor, with the M14 and Jug." },
	{ id = "shaft", zone = 0, image = "bfr_shaft_list" },
	{ id = "yellowhouse", zone = 0, image = "bfr_yellowhouse_list" },
	{ id = "candy", zone = 4, image = "bfr_candy_double_list", coop = true, desc = "Both downstairs rooms, split in two: two players on each side, reviving each other through the window. Co-op only." }
}

-- The tab strip under the title: the tab shown in orange, the other grey, LB / RB beside them.
CoD.BFR.AddTabs = function ( menu, controller, tab )
	local T = CoD.BFR.Tabs
	local top = CoD.textSize.Big + 26
	local size = CoD.textSize.Default
	local left = 0
	CoD.BFR.AddText( menu, "LB", left, left + 30, top + 3, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, CoD.BFR.Grey )
	left = left + 34
	for i = 1, #T.names, 1 do
		local colour = CoD.BFR.Grey
		if i == tab then
			colour = CoD.BOIIOrange
		end
		local width = string.len( T.names[i] ) * 13
		CoD.BFR.AddText( menu, T.names[i], left, left + width, top, CoD.fonts.Default, size, colour )
		-- (The other tab's name can be clicked, the user, v1.192: on keyboard and mouse it only swapped
		-- with the keys before.)
		if i ~= tab then
			CoD.BFR.ClickSpot( menu, left - 6, left + width + 6, top - 4, top + size + 6, function ( event )
				if not menu.bfrSwapping then
					menu.bfrSwapping = true
					menu:processEvent( {
						name = "bfr_tab_swap",
						controller = event.controller or controller
					} )
				end
			end )
		end
		left = left + width + T.gap
	end
	CoD.BFR.AddText( menu, "RB", left - T.gap + 6, left - T.gap + 40, top + 3, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, CoD.BFR.Grey )

	local other = 2
	if tab == 2 then
		other = 1
	end
	menu:registerEventHandler( "bfr_tab_swap", function ( self, event )
		Engine.PlaySound( "cac_grid_nav" )
		CoD.BFR.GoTo( self, T.menus[other], event.controller or controller )
	end )
	-- (The game's own prompt takes the controller button, the key and the mouse; if it can't be made,
	-- LB / RB and the arrow keys still swap.)
	local made, prompt = pcall( CoD.ButtonPrompt.new, "alt2", T.names[other], menu, "bfr_tab_swap", false, false, false, false, "F" )
	if made and prompt ~= nil then
		pcall( menu.addRightButtonPrompt, menu, prompt )
	end
	local keys = LUI.UIElement.new()
	keys:setLeftRight( true, true, 0, 0 )
	keys:setTopBottom( true, true, 0, 0 )
	keys:registerEventHandler( "gamepad_button", function ( self, event )
		if event.down ~= true then
			return
		end
		if event.button == "shoulderl" or event.button == "shoulderr" or event.button == "left" or event.button == "right" or event.button == "alt2" then
			if not menu.bfrSwapping then
				menu.bfrSwapping = true
				menu:processEvent( {
					name = "bfr_tab_swap",
					controller = event.controller or controller
				} )
			end
			return true
		end
	end )
	menu:addElement( keys )
end

-- The list FEATURED shows: the records sheet's (its Featured tab, through the helper:
-- CoD.BFRRecordsData.featured, { id, zone = the zone's name, desc }), so it can change without an
-- update; with none (no helper, offline, no tab on the sheet), the built-in one above. A sheet row this
-- version doesn't have (a room or zone from a newer version) is left out. A sheet row with no words
-- gets the built-in row's words for that zone, else the room's own.
CoD.BFR.FeaturedList = function ()
	local data = CoD.BFR.LoadRecords()
	local rows = nil
	if data ~= nil then
		rows = data.featured
	end
	if rows == nil or #rows == 0 then
		return CoD.BFR.Featured
	end
	local list = {}
	for i = 1, #rows, 1 do
		local r = rows[i]
		local room = CoD.BFR.RoomById( r.id or "" )
		if room ~= nil then
			local zones = CoD.BFR.ZoneList( room )
			local zone = nil
			for z = 1, #zones, 1 do
				if string.lower( zones[z] ) == string.lower( r.zone or "Default" ) then
					zone = z - 1
				end
			end
			if zone ~= nil then
				local known = nil
				for k = 1, #CoD.BFR.Featured, 1 do
					if CoD.BFR.Featured[k].id == room.id and CoD.BFR.Featured[k].zone == zone then
						known = CoD.BFR.Featured[k]
					end
				end
				local image = room.listImage
				if zone > 0 and room.zoneImages ~= nil and room.zoneImages[zone + 1] ~= nil then
					image = room.zoneImages[zone + 1]
				end
				local desc = nil
				if known ~= nil then
					image = known.image
					desc = known.desc
				end
				if r.desc ~= nil and r.desc ~= "" then
					desc = r.desc
				end
				local s = CoD.BFR.SettingsFor( room )
				local coop = s.coop ~= nil and s.coop[zone] == true
				table.insert( list, { id = room.id, zone = zone, image = image, desc = desc, coop = coop } )
			end
		end
	end
	if #list == 0 then
		return CoD.BFR.Featured
	end
	return list
end

LUI.createMenu.BFRFeatured = function ( controller )
	local items = {}
	local featured = CoD.BFR.FeaturedList()
	for i = 1, #featured, 1 do
		local f = featured[i]
		local room = CoD.BFR.RoomById( f.id )
		if room ~= nil then
			local label = room.name
			if f.zone > 0 then
				label = room.name .. " - " .. CoD.BFR.ZoneName( room, f.zone )
			end
			local text = f.desc or room.desc
			table.insert( items, {
				label = label,
				heading = label,
				text = text,
				image = f.image,
				event = "bfr_featured_" .. i,
				handler = function ( menu, event )
					CoD.BFR.QuickStart( menu, room, f, event.controller or controller )
				end
			} )
		end
	end
	Engine.SetDvar( "bfr_play_tab", "featured" )
	return CoD.BFR.NewListMenu( "BFRFeatured", controller, "PLAY", "MainLobby", items, 2 )
end

-- A featured room picked: the room's lobby opens on that zone, on its defaults (friends can join there,
-- then Start Match). A co-op only zone with nobody else in the party: just a word.
CoD.BFR.QuickStart = function ( menu, room, f, controller )
	if f.coop and Engine.PartyGetPlayerCount() < 2 then
		Engine.PlaySound( "cac_grid_nav" )
		if menu.infoLines ~= nil then
			menu.infoLines[CoD.BFR.InfoLines]:setText( "Co-op only: invite a friend first." )
		end
		return
	end
	CoD.BFR.StartRoom( menu, room, controller, false, f.zone )
end

-- All Rooms: a folder for each map.
LUI.createMenu.BFRAllRooms = function ( controller )
	local items = {}
	for m = 1, #CoD.BFR.Maps, 1 do
		local map = CoD.BFR.Maps[m]
		local names = ""
		for i = 1, #CoD.BFR.Rooms, 1 do
			if CoD.BFR.Rooms[i].mapkey == map.key then
				if names ~= "" then
					names = names .. ", "
				end
				names = names .. CoD.BFR.Rooms[i].name
			end
		end
		if names ~= "" then
			table.insert( items, {
				label = map.name,
				hint = names,
				heading = map.name,
				text = "Rooms: " .. names,
				image = map.image,
				event = "bfr_map_" .. map.key,
				handler = function ( menu, event )
					CoD.BFR.mapKey = map.key
					CoD.BFR.GoTo( menu, "BFRMapRooms", event.controller )
				end
			} )
		end
	end
	return CoD.BFR.NewListMenu( "BFRAllRooms", controller, "ALL ROOMS", "BFRRooms", items )
end

-- One map's rooms.
LUI.createMenu.BFRMapRooms = function ( controller )
	local items = {}
	for i = 1, #CoD.BFR.Rooms, 1 do
		if CoD.BFR.Rooms[i].mapkey == CoD.BFR.mapKey then
			table.insert( items, CoD.BFR.RoomItem( CoD.BFR.Rooms[i], false ) )
		end
	end
	return CoD.BFR.NewListMenu( "BFRMapRooms", controller, CoD.BFR.MapName( CoD.BFR.mapKey ), "BFRAllRooms", items )
end

-- A room picked: what Custom Games -> map -> start location did, straight to the private match lobby.
-- (inLobby: picked in the lobby itself, so the party's already there, as the game's own map change.)
CoD.BFR.StartRoom = function ( menu, room, controller, inLobby, zone )
	Engine.PlaySound( "zmb_ui_map_level_select" )

	-- Which room BFR.gsc loads on this map, and its settings: the room's defaults until they're
	-- changed in the lobby. (zone: a Featured room's zone, with that zone's own defaults.)
	CoD.BFR.lobby = CoD.BFR.NewLobby( room )
	if zone ~= nil and zone > 0 then
		CoD.BFR.lobby.zone = zone
		CoD.BFR.lobby.health = CoD.BFR.ZoneHealth( room, zone )
		CoD.BFR.lobby.walkers = CoD.BFR.ZoneWalkers( room, zone )
	end
	CoD.BFR.ApplyLobby( controller )
	CoD.BFR.HookLobby()

	if not inLobby then
		CoD.SwitchToPrivateLobby( controller )
	end
	Engine.Exec( controller, "loadcommonff" )
	Engine.SetDvar( "ui_mapname", room.map )
	Engine.SetProfileVar( controller, CoD.profileKey_map, room.map )
	Engine.Exec( controller, "resetCustomGametype" )
	Engine.SetGametype( room.gametype )
	Engine.SetDvar( "ui_gametype", room.gametype )
	Engine.SetDvar( "ui_zm_gamemodegroup", room.group )
	Engine.SetDvar( "ui_zm_mapstartlocation", room.loc )
	Engine.Exec( controller, "xupdatepartystate" )
	Engine.SetProfileVar( controller, CoD.profileKey_gametype, room.gametype )
	Engine.PartyHostClearUIState()
	Engine.CommitProfileChanges( controller )
	local group = nil
	if CoD.Zombie.GameTypeGroups ~= nil then
		group = CoD.Zombie.GameTypeGroups[room.gametype]
	end
	if group ~= nil then
		Engine.PartySetMaxPlayerCount( group.maxPlayers )
	end
	-- (No start countdown.)
	Engine.Exec( controller, "set party_gameStartTimerLength 0" )
	Engine.Exec( controller, "set party_gameStartTimerLengthPrivate 0" )
	if group ~= nil then
		Dvar.party_maxplayers_privatematch:set( group.maxPlayers )
		Dvar.party_maxlocalplayers_privatematch:set( group.maxLocalPlayers )
	end
	Engine.Exec( controller, "xsessionupdate" )

	-- The Custom Games lobby, with the room's zone and settings (Start Match starts at once).
	-- (System Link, as the LAN shortcut starts the game: the game's LAN lobby, as Custom Games opened.)
	local lobbyName = "PrivateOnlineGameLobby"
	if UIExpression.SessionMode_IsSystemlinkGame() == 1 then
		lobbyName = "PrivateLocalGameLobby"
		if group ~= nil then
			Dvar.party_maxplayers_systemlink:set( group.maxPlayers )
			Dvar.party_maxlocalplayers_systemlink:set( group.maxLocalPlayers )
		end
	end
	menu:openMenu( lobbyName, controller )
	menu:close()
end

-- ------------------------------------------------------------------
--  The lobby for a room, titled with the room's name: Start Match, Zone (a drop-down of the room's
--  zones), then Starting Round, Player Health, Power (rooms that have it) and Look. The settings
--  are handed to BFR.gsc the way its own menu's Restart does: the fr_<room>_<setting> dvars, with
--  fr_keep_settings so it uses them, and fr_reset_zone for the zone.
--  (Cheats stay off: there's no setting for them. BFR.gsc saves no records in a game with them on.)
-- ------------------------------------------------------------------

-- Each room's defaults (as ch.defaults in BFR.gsc; magic is on and speed Normal unless
-- set). magicSetting: Power shows for the magic setting (Top Barn). powerLabel: Power shows, with
-- powerHint. zoneHealth / zoneWalkers / noPower / coop: by zone number (0 = Default). (Since 2026-11-20:
-- walkers are on only in the bigger rooms and zones, as BFR.gsc's defaults; v1.18: on but for the user's list.)
-- rooms.json begin: RoomSettings (tools\rooms.ps1 writes these lines from rooms.json: change that, not them)
CoD.BFR.RoomSettings = {
	shaft = { round = 10, health = 250, walkers = 0 },
	topbarn = { round = -1, health = 100, walkers = 0, magic = 0, magicSetting = true },
	corridor = { round = -1, health = 100, walkers = 1, zoneWalkers = { [1] = 0, [2] = 0 }, power = 0, powerLabel = "POWER", powerHint = "The Double Tap elevator.", zoneHealth = { [1] = 250, [2] = 150 }, noPower = { [1] = true } },
	candy = { round = -1, health = 100, walkers = 1, zoneWalkers = { [1] = 0, [2] = 0, [4] = 0 }, zoneHealth = { [1] = 150, [2] = 150 }, coop = { [4] = true } },
	church = { round = -1, health = 100, walkers = 1, zoneWalkers = { [1] = 0, [2] = 0, [3] = 0 }, zoneHealth = { [2] = 150 }, coop = { [3] = true } },
	diner = { round = -1, health = 100, walkers = 1, zoneWalkers = { [1] = 0 }, power = 0, powerLabel = "POWER", powerHint = "Double Tap where Speed Cola was.", noPower = { [1] = true } },
	garage = { round = -1, health = 100, walkers = 1, zoneWalkers = { [1] = 0 }, power = 0, powerLabel = "POWER", powerHint = "Double Tap and the Mystery Box.", zoneHealth = { [1] = 150 } },
	warehouse = { round = -1, health = 100, walkers = 0, zoneHealth = { [1] = 100, [2] = 100, [3] = 100 }, coop = { [3] = true } },
	cellblock = { round = -1, health = 100, walkers = 1 },
	cdstreet = { round = -1, health = 100, walkers = 1 },
	yellowhouse = { round = -1, health = 150, walkers = 0, power = 0, powerLabel = "POWER", powerHint = "Double Tap and the Mystery Box.", noPower = { [0] = true } },
	driveway = { round = -1, health = 100, walkers = 1, zoneWalkers = { [1] = 0 }, power = 0, powerLabel = "POWER", powerHint = "Double Tap and the Mystery Box.", zoneHealth = { [1] = 150 } },
	trenches = { round = -1, health = 100, walkers = 0 }
}
-- rooms.json end: RoomSettings

-- The choices, as BFR.gsc's level.fr_round_options etc.
CoD.BFR.RoundOptions = { 1, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100 }
CoD.BFR.HealthOptions = { 50, 100, 150, 200, 250, 340 }
CoD.BFR.SpeedNames = { "NORMAL", "WALK", "JOG", "RUN", "SPRINT", "SUPER SPRINT" }
CoD.BFR.LookNames = { "VANILLA", "NEUTRAL", "NIGHT" }

CoD.BFR.SettingsFor = function ( room )
	return CoD.BFR.RoomSettings[room.id] or {}
end

CoD.BFR.ZoneHealth = function ( room, zone )
	local s = CoD.BFR.SettingsFor( room )
	if s.zoneHealth ~= nil and s.zoneHealth[zone] ~= nil then
		return s.zoneHealth[zone]
	end
	return s.health or 100
end

CoD.BFR.ZoneWalkers = function ( room, zone )
	local s = CoD.BFR.SettingsFor( room )
	if s.zoneWalkers ~= nil and s.zoneWalkers[zone] ~= nil then
		return s.zoneWalkers[zone]
	end
	return s.walkers or 0
end

CoD.BFR.HasPower = function ( room, zone )
	local s = CoD.BFR.SettingsFor( room )
	return s.powerLabel ~= nil and not (s.noPower ~= nil and s.noPower[zone])
end

CoD.BFR.ZoneName = function ( room, zone )
	local zones = CoD.BFR.ZoneList( room )
	return string.upper( zones[zone + 1] or "Default" )
end

-- The Look (BFR.gsc's fr_look_mode: 0 Vanilla, 1 Neutral, 2 Night; Neutral until it's changed). It
-- isn't a room's setting, so it stays as it was when another room is picked.
CoD.BFR.CurrentLook = function ()
	local look = tonumber( UIExpression.DvarString( nil, "fr_look_mode" ) )
	return look or 1
end

-- A room just picked: its defaults, Default zone.
CoD.BFR.NewLobby = function ( room )
	local s = CoD.BFR.SettingsFor( room )
	return {
		room = room,
		zone = 0,
		round = s.round or 10,
		health = CoD.BFR.ZoneHealth( room, 0 ),
		magic = s.magic or 1,
		power = s.power or 0,
		walkers = CoD.BFR.ZoneWalkers( room, 0 ),
		speed = 0,
		look = CoD.BFR.CurrentLook()
	}
end

-- The lobby's settings into the dvars BFR.gsc reads when the game starts.
CoD.BFR.ApplyLobby = function ( controller )
	local L = CoD.BFR.lobby
	if L == nil then
		return
	end
	local id = L.room.id
	local set = function ( name, value )
		Engine.Exec( controller, "set " .. name .. " " .. tostring( value ) )
	end
	-- (So records, splits and settings save without anyone editing a config file: the mod's menu can
	-- turn this on itself, before the game starts.)
	Engine.Exec( controller, "seta scr_allowFileIo 1" )
	set( "fr_last_" .. L.room.mapkey, id )
	set( "fr_reset_zone", L.zone )
	set( "fr_keep_settings", 1 )
	set( "fr_force_default", 0 )
	set( "fr_" .. id .. "_zone", L.zone )
	local keys = { "round", "health", "magic", "power", "walkers", "speed" }
	for i = 1, #keys, 1 do
		set( "fr_" .. id .. "_" .. keys[i], L[keys[i]] )
	end
	set( "fr_look_mode", L.look )
	-- (This start is the mod's own, not a restart typed in the console: BFR.gsc's fr_bad_start.)
	set( "fr_ok_start", 1 )
end

-- Back from a game the menus have started afresh and the lobby is forgotten, so it's rebuilt from what
-- the game left: the room BFR.gsc last played on this map (fr_last_<map>) and its fr_<room>_<setting>s.
CoD.BFR.RestoreLobby = function ( controller )
	local map = UIExpression.DvarString( nil, "ui_mapname" )
	local loc = UIExpression.DvarString( nil, "ui_zm_mapstartlocation" )
	local mapkey = nil
	for i = 1, #CoD.BFR.Rooms, 1 do
		if CoD.BFR.Rooms[i].map == map and CoD.BFR.Rooms[i].loc == loc then
			mapkey = CoD.BFR.Rooms[i].mapkey
			break
		end
	end
	if mapkey == nil then
		return
	end
	local room = CoD.BFR.RoomById( UIExpression.DvarString( nil, "fr_last_" .. mapkey ) )
	if room == nil or room.map ~= map then
		return
	end
	local L = CoD.BFR.NewLobby( room )
	-- (Only the zone comes back: the game settings changed in the in-game menu last game don't, so
	-- the lobby always starts a game on the room's defaults, with that zone's own health.)
	local zone = tonumber( UIExpression.DvarString( nil, "fr_" .. room.id .. "_zone" ) )
	if zone ~= nil then
		L.zone = zone
		L.health = CoD.BFR.ZoneHealth( room, zone )
		L.walkers = CoD.BFR.ZoneWalkers( room, zone )
	end
	local look = tonumber( UIExpression.DvarString( nil, "fr_look_mode" ) )
	if look ~= nil then
		L.look = look
	end
	CoD.BFR.lobby = L
	-- (BFR.gsc used these up starting the last game, and the game's lobby config puts the countdown back.)
	CoD.BFR.ApplyLobby( controller )
	Engine.Exec( controller, "set party_gameStartTimerLength 0" )
	Engine.Exec( controller, "set party_gameStartTimerLengthPrivate 0" )
end

-- The game's lobby functions this replaces (each still runs for a lobby that isn't a room's).
CoD.BFR.HookLobby = function ()
	pcall( require, "T6.Menus.PrivateOnlineGameLobby" )
	pcall( require, "T6.Menus.PrivateLocalGameLobby" )
	if CoD.PrivateGameLobby == nil then
		return
	end
	if CoD.BFR.StockPopulateZombie == nil then
		CoD.BFR.StockPopulateZombie = CoD.PrivateGameLobby.PopulateButtons_Project_Zombie
	end
	CoD.PrivateGameLobby.PopulateButtons_Project_Zombie = CoD.BFR.PopulateLobby
	if CoD.BFR.StockPictureUpdate == nil and CoD.MapInfoImage ~= nil then
		CoD.BFR.StockPictureUpdate = CoD.MapInfoImage.ZombieUpdate
		CoD.MapInfoImage.ZombieUpdate = CoD.BFR.PictureUpdate
	end
	CoD.BFR.WrapLobbyMenus()
end

-- The two lobby menus: a room's has the room's name for a title, and the Zone button's events. (These
-- go on the menu, as the game's own lobby buttons' do: only a menu can open a popup.)
CoD.BFR.LobbyMenuNames = { "PrivateOnlineGameLobby", "PrivateLocalGameLobby" }

-- The D-pad in the match lobby: the host keeps the plain binds (the D-pad works in the lobby) until
-- Start Match, which puts in the vstr ones for the game; cancelling puts the plain ones back. A friend
-- who joined gets no Start Match event, so their lobby sets the vstr ones straight away.
CoD.BFR.LobbyDpad = function ( menu, controller )
	local host = true
	if CoD.PrivateGameLobby ~= nil and CoD.PrivateGameLobby.IsHost ~= nil then
		local ok, isHost = pcall( CoD.PrivateGameLobby.IsHost, menu, controller )
		if ok and isHost == false then
			host = false
		end
	end
	if not host then
		CoD.BFR.DpadBinds( controller, false )
		return
	end
	CoD.BFR.DpadBinds( controller, true )
	local watch = LUI.UIElement.new()
	watch:registerEventHandler( "start_game", function ( self, event )
		CoD.BFR.DpadBinds( controller, false )
		Engine.Exec( controller, "set fr_ok_start 1" )
	end )
	watch:registerEventHandler( "cancel_start_game", function ( self, event )
		CoD.BFR.DpadBinds( controller, true )
	end )
	menu:addElement( watch )
end

CoD.BFR.WrapLobbyMenu = function ( stock )
	return function ( controller, userData )
		if CoD.BFR.lobby == nil then
			CoD.BFR.RestoreLobby( controller )
		end
		CoD.BFR.HookLobby()
		local menu = stock( controller, userData )
		pcall( CoD.BFR.LobbyDpad, menu, controller )
		-- In a friend's lobby the room is theirs: the one this PC last hosted (kept from an earlier
		-- game, or rebuilt above) is forgotten, so the lobby shows what the host sends, not that room.
		local host = true
		if CoD.PrivateGameLobby ~= nil and CoD.PrivateGameLobby.IsHost ~= nil then
			local ok, isHost = pcall( CoD.PrivateGameLobby.IsHost, menu, controller )
			if ok and isHost == false then
				host = false
			end
		end
		if not host then
			CoD.BFR.lobby = nil
		end
		local L = CoD.BFR.lobby
		if L ~= nil then
			-- The room's map, start location and game type sent to the party again every 2 seconds
			-- while the lobby's open: a friend who joined after the room was picked wasn't told them
			-- (their lobby showed Green Run's bus depot), was dropped as the game loaded, and the host
			-- was left on a black screen. One who joined before the pick was told by the pick itself,
			-- which is all this does again.
			menu:registerEventHandler( "bfr_party_sync", function ( self, event )
				Engine.Exec( controller, "xupdatepartystate" )
			end )
			menu:addElement( LUI.UITimer.new( 2000, "bfr_party_sync", false ) )
			menu:setPreviousMenu( "MainLobby" )
			menu:setTitle( L.room.name )
			menu.panelManager.panels.buttonPane.titleText = L.room.name
			menu:registerEventHandler( "bfr_open_zones", function ( self, event )
				self:openPopup( "BFRZonePicker", event.controller or controller )
				Engine.PlaySound( "cac_grid_nav" )
			end )
			menu:registerEventHandler( "bfr_open_room_picker", function ( self, event )
				self:openPopup( "BFRRoomPicker", event.controller or controller )
				Engine.PlaySound( "cac_grid_nav" )
			end )
			-- (A moment after the room is picked, as the zone below.)
			menu:registerEventHandler( "bfr_room_picked", function ( self, event )
				local room = CoD.BFR.pickedRoom
				CoD.BFR.pickedRoom = nil
				if room ~= nil then
					CoD.BFR.StartRoom( self, room, controller, true )
				end
			end )
			-- (A moment after the zone is picked, not inside the press: the buttons are rebuilt.)
			menu:registerEventHandler( "bfr_lobby_refresh", function ( self, event )
				self.populateButtons( self.buttonPane )
				if self.buttonPane.body ~= nil and self.buttonPane.body.buttonList ~= nil then
					self.buttonPane.body.buttonList:selectElementIndex( 3 )
				end
			end )
			CoD.BFR.lobbyMenu = menu
			-- A Featured room: the match starts by itself, as if Start Match was pressed (the
			-- game's own start, then the D-pad binds and the mod's start mark: LobbyDpad).
			if CoD.BFR.autoStart and host then
				CoD.BFR.autoStart = nil
				menu:registerEventHandler( "bfr_auto_start", function ( self, event )
					Engine.Exec( controller, "set fr_ok_start 1" )
					self:processEvent( {
						name = "start_game",
						controller = controller
					} )
				end )
				menu:addElement( LUI.UITimer.new( 800, "bfr_auto_start", true ) )
			end
		end
		CoD.BFR.autoStart = nil
		return menu
	end
end

CoD.BFR.WrappedLobbyMenus = {}

CoD.BFR.WrapLobbyMenus = function ()
	for i = 1, #CoD.BFR.LobbyMenuNames, 1 do
		local name = CoD.BFR.LobbyMenuNames[i]
		if LUI.createMenu[name] ~= nil and not CoD.BFR.WrappedLobbyMenus[name] then
			CoD.BFR.WrappedLobbyMenus[name] = true
			LUI.createMenu[name] = CoD.BFR.WrapLobbyMenu( LUI.createMenu[name] )
		end
	end
	if LUI.createMenu.TheaterLobby ~= nil and not CoD.BFR.WrappedLobbyMenus.TheaterLobby then
		CoD.BFR.WrappedLobbyMenus.TheaterLobby = true
		LUI.createMenu.TheaterLobby = CoD.BFR.WrapTheaterMenu( LUI.createMenu.TheaterLobby )
	end
end

-- Theater: the film's room and zone picture in place of the map's, for films the records helper has
-- tied to a room (bfrfilmsdata.lua in the mod's ui\t6 folder, read again each time Theater opens).
CoD.BFR.LoadFilms = function ()
	CoD.BFRFilmsData = nil
	if package ~= nil and package.loaded ~= nil then
		package.loaded["T6.BFRFilmsData"] = nil
		-- (The game keeps loaded files under their names in small letters: that one is cleared too.)
		package.loaded["t6.bfrfilmsdata"] = nil
	end
	pcall( require, "T6.BFRFilmsData" )
	if CoD.BFRFilmsData ~= nil then
		CoD.BFR.lastFilms = CoD.BFRFilmsData
	end
	return CoD.BFR.lastFilms
end

CoD.BFR.FilmPicture = function ( demo )
	local films = CoD.BFR.lastFilms
	if demo == nil or demo.name == nil or films == nil then
		return nil
	end
	local name = string.gsub( demo.name, "%.demo$", "" )
	local film = films[name]
	if film == nil then
		return nil
	end
	for i = 1, #CoD.BFR.Rooms, 1 do
		local room = CoD.BFR.Rooms[i]
		if room.id == film.room then
			if room.zoneImages ~= nil and room.zoneImages[(film.zone or 0) + 1] ~= nil then
				return room.zoneImages[(film.zone or 0) + 1]
			end
			if string.sub( room.image or "", 1, 4 ) == "bfr_" then
				return room.image
			end
			return nil
		end
	end
	return nil
end

-- A film's room and zone as words ("Green House - House Only", just the room for its Default), or nil:
-- from the helper's film list, a record film's name (bfr_wr_<room>_<zone>_<n>p, bfr_my_, bfr_wrm_), or
-- a clip's or montage's own room and zone (the CLIPS list).
CoD.BFR.FilmRoom = function ( demoName )
	if demoName == nil then
		return nil
	end
	local name = string.gsub( demoName, "%.demo$", "" )
	local id = nil
	local zoneIndex = nil
	local zoneKey = nil
	local films = CoD.BFR.lastFilms
	if films ~= nil and films[name] ~= nil then
		id = films[name].room
		zoneIndex = films[name].zone or 0
		if zoneIndex < 0 then
			zoneIndex = nil
			zoneKey = string.lower( string.gsub( films[name].zonename or "", "[^%w]", "" ) )
		end
	else
		local _, _, room, zone = string.find( name, "^bfr_wrm?_([a-z0-9]+)_([a-z0-9]+)_%d+p$" )
		if room == nil then
			_, _, room, zone = string.find( name, "^bfr_my_([a-z0-9]+)_([a-z0-9]+)_%d+p$" )
		end
		id = room
		zoneKey = zone
	end
	local roomName = nil
	local zoneName = nil
	if id ~= nil then
		for i = 1, #CoD.BFR.Rooms, 1 do
			local room = CoD.BFR.Rooms[i]
			if room.id == id then
				roomName = room.name
				-- (Written as the game writes its maps, "Candy Shop": the records' own name for it.)
				local board = CoD.BFRRecordsData or CoD.BFR.lastRecords
				if board ~= nil and board.rooms ~= nil then
					for r = 1, #board.rooms, 1 do
						if board.rooms[r].id == id and board.rooms[r].name ~= nil then
							roomName = board.rooms[r].name
						end
					end
				end
				local zones = CoD.BFR.ZoneList( room )
				if zoneIndex ~= nil then
					zoneName = zones[zoneIndex + 1]
				elseif zoneKey ~= nil then
					for z = 1, #zones, 1 do
						if string.lower( string.gsub( zones[z], "[^%w]", "" ) ) == zoneKey then
							zoneName = zones[z]
						end
					end
				end
			end
		end
	else
		-- (A clip or montage: its own room and zone, as CLIPS shows them.)
		local data = CoD.BFR.lastClips
		if data ~= nil then
			for _, list in ipairs( { data.mine or {}, data.everyone or {} } ) do
				for i = 1, #list, 1 do
					if list[i].film == name and list[i].room ~= nil and list[i].room ~= "" then
						roomName = list[i].room
						zoneName = list[i].zone
					end
				end
			end
		end
	end
	if roomName == nil then
		return nil
	end
	if zoneName ~= nil and zoneName ~= "" and zoneName ~= "Default" then
		return roomName .. " - " .. zoneName
	end
	return roomName
end

-- A film's round and whether it was a record (2 world record, 1 personal best, 0 neither), from the
-- helper's film list; nil when it doesn't know.
CoD.BFR.FilmRound = function ( demoName )
	local films = CoD.BFR.lastFilms
	if demoName == nil or films == nil then
		return nil
	end
	local f = films[(string.gsub( demoName, "%.demo$", "" ))]
	if f == nil or f.round == nil then
		return nil
	end
	return f.round, f.rec or 0
end

-- The Theater list's rows: each film's room and zone in place of its map, made smaller to fit its column
-- when it's long. (Plutonium's Theater menu fills the list in its global RefreshListFunc: run again
-- after it. Each row: the button, its row of texts: a spacer, the map, the date, the length.)
CoD.BFR.LabelFilmList = function ( list )
	if list == nil or list.verticalList == nil then
		return
	end
	local width = 225
	if CoD.TheaterLobby ~= nil and CoD.TheaterLobby.DemoList ~= nil and CoD.TheaterLobby.DemoList.ColumnWidth ~= nil then
		width = CoD.TheaterLobby.DemoList.ColumnWidth[1] or width
	end
	local font = CoD.fonts.Default
	local size = CoD.textSize.Default
	local button = list.verticalList:getFirstChild()
	while button ~= nil do
		local label = button.demo and CoD.BFR.FilmRoom( button.demo.name )
		local row = button:getFirstChild()
		local round, rec = nil, 0
		if button.demo ~= nil then
			round, rec = CoD.BFR.FilmRound( button.demo.name )
		end
		-- (A record game's row: orange behind it, a personal best's lighter.)
		if row ~= nil and round ~= nil and rec > 0 and not button.bfrTinted then
			button.bfrTinted = true
			local tint = LUI.UIImage.new()
			tint:setLeftRight( true, true, 0, 0 )
			tint:setTopBottom( true, true, 1, -1 )
			tint:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			if rec >= 2 then
				tint:setAlpha( 0.4 )
			else
				tint:setAlpha( 0.18 )
			end
			if not pcall( row.addElementBefore, row, tint ) then
				button:addElement( tint )
			end
		end
		-- (The date column: shorter, with the round: "Nov 22 22:44   Round 13".)
		if row ~= nil and round ~= nil then
			local texts = {}
			local child = row:getFirstChild()
			while child ~= nil do
				if child.setText ~= nil then
					table.insert( texts, child )
				end
				child = child:getNextSibling()
			end
			if texts[2] ~= nil then
				local date = button.demo.date or ""
				local _, _, day, clock = string.find( date, "^%a+ (%a+ %d+) (%d+:%d+)" )
				if day ~= nil then
					date = day .. " " .. clock
				end
				texts[2]:setText( date .. "   Round " .. round )
			end
		end
		if label ~= nil and row ~= nil then
			local child = row:getFirstChild()
			while child ~= nil do
				if child.setText ~= nil then
					child:setText( label )
					local ok, dims = pcall( GetTextDimensions, label, font, size )
					local wide = 0
					if ok and type( dims ) == "table" and dims[3] ~= nil then
						wide = dims[3] - (dims[1] or 0)
					end
					if wide > width - 4 then
						local smaller = math.max( math.floor( size * (width - 4) / wide ), math.floor( size * 2 / 3 ) )
						child:setTopBottom( false, false, -smaller / 2, smaller / 2 )
					end
					break
				end
				child = child:getNextSibling()
			end
		end
		button = button:getNextSibling()
	end
end

-- Leaves Theater for the main lobby, as its Back button does once you've said yes. (Plutonium's Theater
-- menu, raw\ui_mp\t6\menus\theaterlobby.lua, keeps its own leave function to itself, so this is the same
-- steps; the game's own menu has CoD.TheaterLobby.LeaveLobby.)
CoD.BFR.LeaveTheater = function ( menu, controller )
	if CoD.TheaterLobby ~= nil and CoD.TheaterLobby.LeaveLobby ~= nil then
		CoD.TheaterLobby.LeaveLobby( menu, {
			controller = controller
		} )
		return
	end
	Engine.SetTheaterFileInfo( false )
	Engine.SetDvar( "invite_visible", 1 )
	Engine.SetGametype( Dvar.ui_gametype:get() )
	Engine.ExecNow( controller, "xstoppartykeeptogether" )
	CoD.resetGameModes()
	CoD.StartMainLobby( controller )
	Engine.SessionModeSetPrivate( false )
	menu:processEvent( {
		name = "lose_host"
	} )
	CoD.Menu.goBack( menu, controller )
end

CoD.BFR.WrapTheaterMenu = function ( stock )
	return function ( controller, userData )
		CoD.BFR.LoadFilms()
		if CoD.BFR.LoadClips ~= nil then
			pcall( CoD.BFR.LoadClips )
		end
		-- (The list's rows get their rooms each time it's filled.)
		if RefreshListFunc ~= nil and not CoD.BFR.wrappedRefreshList then
			CoD.BFR.wrappedRefreshList = true
			local stockRefresh = RefreshListFunc
			RefreshListFunc = function ( menu, list )
				local result = stockRefresh( menu, list )
				pcall( CoD.BFR.LabelFilmList, list )
				return result
			end
		end
		-- No name tags while watching: the player shadow draws your own third-person body, and your
		-- name rode around on it in first person. (The game has no "only my own name" setting, so a
		-- co-op film loses the others' names too. MainLobby turns them back on.)
		Engine.SetDvar( "cg_drawFriendlyNames", 0 )
		pcall( CoD.BFR.FilmSpeedReset, controller )
		local menu = stock( controller, userData )
		local preview = nil
		if menu ~= nil and menu.infoList ~= nil then
			preview = menu.infoList.preview
		end
		if preview ~= nil then
			local setImage = preview.setImage
			preview.setImage = function ( self, material )
				local picture = nil
				if CoD.TheaterLobby ~= nil then
					picture = CoD.BFR.FilmPicture( CoD.TheaterLobby.CurrentDemo )
					-- (And the film's name, for a clip saved in it: bfrfilmseek.lua.)
					local demo = CoD.TheaterLobby.CurrentDemo
					if demo ~= nil and demo.name ~= nil then
						Engine.SetDvar( "bfr_play_film", (string.gsub( demo.name, "%.demo$", "" )) )
						-- (And its room and zone, on the game type's line.)
						local room = CoD.BFR.FilmRoom( demo.name )
						if room ~= nil and menu.infoList ~= nil and menu.infoList.gametype ~= nil then
							menu.infoList.gametype:setText( "ROOM: " .. room )
						end
						-- (And the round it got to, on the host's line: always "Private Match" here.)
						local round, rec = CoD.BFR.FilmRound( demo.name )
						if round ~= nil and menu.infoList ~= nil and menu.infoList.server ~= nil then
							local words = "ROUND: " .. round
							if rec >= 2 then
								words = words .. " (world record)"
							elseif rec == 1 then
								words = words .. " (personal best)"
							end
							menu.infoList.server:setText( words )
						end
					end
				end
				if picture ~= nil then
					return setImage( self, RegisterMaterial( picture ) )
				end
				return setImage( self, material )
			end
		end
		-- (pcall: if hold-to-scroll ever breaks, Theater still opens without it.)
		if menu ~= nil then
			pcall( CoD.BFR.HoldToScroll, menu )
		end
		-- A film watched from the Leaderboards has ended (the game comes back to Theater): leave Theater
		-- straight away, and the main lobby opens the Leaderboards page it was picked on
		-- (CoD.BFR.WatchReturn). Not while that film is only just starting (watchStarted: the menus start
		-- afresh after a film, which clears it).
		local back = UIExpression.DvarString( nil, "bfr_watch_back" )
		if menu ~= nil and (back == "board" or back == "mine" or back == "clips") and CoD.BFR.watchStarted ~= true then
			menu:registerEventHandler( "bfr_watch_leave", function ( self, event )
				if not pcall( CoD.BFR.LeaveTheater, self, controller ) then
					Engine.SetDvar( "bfr_watch_back", "" )
				end
			end )
			menu:addElement( LUI.UITimer.new( 100, "bfr_watch_leave", true ) )
		end
		return menu
	end
end

-- Theater's film list moves one film per push of the stick or D-pad. Holding up or down keeps it
-- going: after a short pause, the same step repeats until it's let go.
CoD.BFR.HoldToScroll = function ( menu )
	local hold = LUI.UIElement.new()
	hold:setLeftRight( true, true, 0, 0 )
	hold:setTopBottom( true, true, 0, 0 )
	hold.ticks = 0
	local note = function ( text )
		if hold.log ~= nil then
			table.insert( hold.lines, text )
			if #hold.lines > 6 then
				table.remove( hold.lines, 1 )
			end
			hold.log:setText( table.concat( hold.lines, "  |  " ) )
		end
	end
	local watch = function ( event )
		if hold.repeating then
			return
		end
		note( tostring( event.button ) .. " " .. tostring( event.down ) )
		if event.button ~= "up" and event.button ~= "down" then
			hold.button = nil
			return
		end
		if event.down == true then
			hold.button = event.button
			hold.controller = event.controller
			hold.ticks = 0
		else
			hold.button = nil
		end
	end
	-- (The film list takes each press before any element added after it, so the press is seen at the
	-- menu itself, then passed on to the menu's own handling as before.)
	local stock = nil
	if menu.m_eventHandlers ~= nil then
		stock = menu.m_eventHandlers.gamepad_button
	end
	if stock == nil and LUI.UIElement ~= nil then
		stock = LUI.UIElement.gamepadButton
	end
	if stock == nil then
		note( "no stock handler" )
		hold:registerEventHandler( "gamepad_button", function ( self, event )
			watch( event )
		end )
	else
		note( "watching" )
		menu:registerEventHandler( "gamepad_button", function ( self, event )
			watch( event )
			return stock( self, event )
		end )
	end
	-- (Safety: a hold stops by itself after about 12 s, and any other button stops it.)
	hold:registerEventHandler( "bfr_hold_tick", function ( self, event )
		if self.button == nil then
			return
		end
		self.ticks = self.ticks + 1
		if self.ticks > 150 then
			self.button = nil
			return
		end
		-- (First repeat after about 0.4 s, then one step every 0.08 s.)
		if self.ticks >= 5 then
			self.repeating = true
			menu:processEvent( {
				name = "gamepad_button",
				button = self.button,
				down = true,
				controller = self.controller
			} )
			self.repeating = nil
		end
	end )
	hold:addElement( LUI.UITimer.new( 80, "bfr_hold_tick", false ) )
	menu:addElement( hold )
end

-- The caption in the picture's frame: the room, then the zone, in place of the map and mode.
CoD.BFR.PictureUpdate = function ( self, map, gametype )
	CoD.BFR.StockPictureUpdate( self, map, gametype )
	local L = CoD.BFR.lobby
	if L ~= nil and not Engine.GameModeIsMode( CoD.GAMEMODE_THEATER ) then
		self.mapNameText:setText( L.room.name )
		self.gameTypeText:setText( CoD.BFR.ZoneName( L.room, L.zone ) )
		-- The room's own picture of the zone picked, where it has one.
		local image = nil
		if L.room.zoneImages ~= nil then
			image = L.room.zoneImages[L.zone + 1]
		end
		if image ~= nil and self.mapImage ~= nil then
			self.mapImage:registerAnimationState( "change_map", {
				material = RegisterMaterial( image ),
				alpha = 1
			} )
			self.mapImage:animateToState( "change_map", 100 )
		end
	end
end

-- The settings BFR.gsc's fr_nondefault_text checks: any off its default and no records are saved.
-- (Walkers and speed have no row here, but can come back changed from the in-game menu.)
CoD.BFR.RecordKeys = { "round", "health", "magic", "power", "walkers", "speed" }

CoD.BFR.DefaultValue = function ( key )
	local L = CoD.BFR.lobby
	local s = CoD.BFR.SettingsFor( L.room )
	if key == "round" then
		return s.round or 10
	elseif key == "health" then
		return CoD.BFR.ZoneHealth( L.room, L.zone )
	elseif key == "magic" then
		return s.magic or 1
	elseif key == "power" then
		return s.power or 0
	elseif key == "walkers" then
		return CoD.BFR.ZoneWalkers( L.room, L.zone )
	elseif key == "speed" then
		return 0
	end
	return nil
end

-- (Round 10 picked by 1-2 players is what Default starts on anyway, so it still counts as default.)
CoD.BFR.IsDefault = function ( key, value )
	local default = CoD.BFR.DefaultValue( key )
	if value == default then
		return true
	end
	return key == "round" and default == -1 and value == 10 and Engine.PartyGetPlayerCount() < 3
end

-- The line above the picture: shown while anything's off its default.
CoD.BFR.UpdateRecordsNote = function ()
	local L = CoD.BFR.lobby
	local note = CoD.BFR.recordsNote
	if L == nil or note == nil then
		return
	end
	local changed = false
	for i = 1, #CoD.BFR.RecordKeys, 1 do
		local key = CoD.BFR.RecordKeys[i]
		if not CoD.BFR.IsDefault( key, L[key] ) then
			changed = true
		end
	end
	if changed then
		note:setAlpha( 1 )
	else
		note:setAlpha( 0 )
	end
end

CoD.BFR.AddRecordsNote = function ( pane )
	if pane.body.bfrRecordsNote ~= nil then
		pane.body.bfrRecordsNote:close()
	end
	local bottom = -CoD.ButtonPrompt.Height - 15 - (350 - CoD.CoD9Button.Height) / CoD.MapInfoImage.AspectRatio
	local note = LUI.UIText.new()
	note:setLeftRight( true, false, 6, 430 )
	note:setTopBottom( false, true, bottom - CoD.textSize.ExtraSmall, bottom )
	note:setFont( CoD.fonts.ExtraSmall )
	note:setAlignment( LUI.Alignment.Left )
	note:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	note:setText( "* Records are only saved on default settings." )
	pane.body:addElement( note )
	pane.body.bfrRecordsNote = note
	CoD.BFR.recordsNote = note
	CoD.BFR.UpdateRecordsNote()
end

-- A left / right setting. The current value is added first, so it's the one showing. A setting that
-- counts for records says DEFAULT on its default, and has the game's changed-setting mark off it.
CoD.BFR.AddSetting = function ( list, controller, label, key, hint, values, labels )
	local L = CoD.BFR.lobby
	local default = CoD.BFR.DefaultValue( key )
	local selector = list:addDvarLeftRightSelector( controller, label, nil, hint, 220 )
	local first = 1
	for i = 1, #values, 1 do
		if values[i] == L[key] then
			first = i
		end
	end
	for k = 0, #values - 1, 1 do
		local i = (first - 1 + k) % #values + 1
		local choiceLabel = labels[i]
		if default ~= nil and values[i] == default then
			choiceLabel = "DEFAULT"
		end
		selector:addChoice( controller, choiceLabel, values[i], nil, function ( choice )
			L[key] = choice.value
			CoD.BFR.ApplyLobby( controller )
			if default ~= nil then
				selector:showStarIcon( not CoD.BFR.IsDefault( key, choice.value ) )
				CoD.BFR.UpdateRecordsNote()
			end
		end )
	end
	selector:registerEventHandler( "gain_focus", CoD.PrivateGameLobby.ButtonGainFocusZombie )
	selector:registerEventHandler( "lose_focus", CoD.PrivateGameLobby.ButtonLoseFocusZombie )
	selector:registerEventHandler( "start_game", selector.disable )
	selector:registerEventHandler( "cancel_start_game", selector.enable )
	return selector
end

CoD.BFR.Numbers = function ( values )
	local labels = {}
	for i = 1, #values, 1 do
		labels[i] = tostring( values[i] )
	end
	return labels
end

-- The lobby's buttons under Start Match (the host's; anyone else sees the game's own).
CoD.BFR.PopulateLobby = function ( pane, isHost )
	local L = CoD.BFR.lobby
	if L == nil or isHost ~= true or pane.menuName == "TheaterLobby" then
		return CoD.BFR.StockPopulateZombie( pane, isHost )
	end
	local controller = pane.panelManager.m_ownerController
	local list = pane.body.buttonList
	local room = L.room
	local s = CoD.BFR.SettingsFor( room )

	CoD.BFR.recordsNote = nil

	-- Room and Zone: what's picked on the right, as the settings show theirs.
	local addPicker = function ( label, hint, event, text )
		local button = list:addButton( label, hint )
		button:setActionEventName( event )
		button:registerEventHandler( "start_game", button.disable )
		button:registerEventHandler( "cancel_start_game", button.enable )
		local value = LUI.UIText.new()
		value:setLeftRight( true, false, 250, 600 )
		value:setTopBottom( false, false, -CoD.textSize.Condensed / 2, CoD.textSize.Condensed / 2 )
		value:setFont( CoD.fonts.Condensed )
		value:setAlignment( LUI.Alignment.Left )
		value:setText( text )
		button:addElement( value )
	end
	addPicker( "ROOM", "Which room to play.", "bfr_open_room_picker", room.name )
	addPicker( "ZONE", "Which part of the room.", "bfr_open_zones", CoD.BFR.ZoneName( room, L.zone ) )

	list:addSpacer( CoD.CoD9Button.Height * 1 )

	-- The game settings (Starting Round, Player Health, Power) aren't here any more (the user,
	-- 2026-11-15): they're only in the in-game menu's Game Settings, so every game started from the
	-- lobby is on the room's defaults. Look stays: it doesn't change how the game plays.
	CoD.BFR.AddSetting( list, controller, "LOOK", "look", "Vanilla, Neutral or Night.", { 0, 1, 2 }, CoD.BFR.LookNames )
	CoD.BFR.AddRecordsNote( pane )

	-- (As the game's own: Start Match focused, the globe moved up.)
	pane:registerEventHandler( "enable_sliding_zm", CoD.PrivateGameLobby.EnableSlidingZombie )
	pane.defaultFocusButton = pane.body.startMatchButton
	list.hintText:setAlpha( 1 )
	if true == CoD.useController and not pane:restoreState() then
		list:selectElementIndex( 1 )
	end
	if pane.menuName ~= "TheaterLobby" then
		CoD.GameGlobeZombie.MoveToUpDirectly()
	end
end

-- Zone picked in the drop-down. Health on its default moves to the new zone's default.
CoD.BFR.PickZone = function ( zone, controller )
	local L = CoD.BFR.lobby
	if L.health == CoD.BFR.ZoneHealth( L.room, L.zone ) then
		L.health = CoD.BFR.ZoneHealth( L.room, zone )
	end
	if L.walkers == CoD.BFR.ZoneWalkers( L.room, L.zone ) then
		L.walkers = CoD.BFR.ZoneWalkers( L.room, zone )
	end
	L.zone = zone
	if not CoD.BFR.HasPower( L.room, zone ) then
		L.power = CoD.BFR.DefaultValue( "power" )
	end
	CoD.BFR.ApplyLobby( controller )
	if CoD.BFR.lobbyMenu ~= nil then
		CoD.BFR.lobbyMenu:addElement( LUI.UITimer.new( 1, "bfr_lobby_refresh", true ) )
	end
end

-- The Room and Zone drop-downs: a small list over the lobby, next to its button.
CoD.BFR.ZonePicker = {
	left = 250,
	width = 280
}

-- row: which lobby row it opens over (Start Match is 0). labels: the choices. current: the one to
-- highlight. onPick( i ) is called with the choice's number, and the list closes.
CoD.BFR.NewPicker = function ( name, controller, row, labels, current, onPick )
	local popup = CoD.Menu.New( name )
	popup.m_ownerController = controller
	popup:addBackButton()
	local p = CoD.BFR.ZonePicker
	local h = CoD.CoD9Button.Height
	local top = CoD.Menu.TitleHeight + h * row

	local back = LUI.UIImage.new()
	back:setLeftRight( true, false, p.left - 10, p.left + p.width )
	back:setTopBottom( true, false, top - 4, top + #labels * h + 4 )
	back:setRGB( 0, 0, 0 )
	back:setAlpha( 0.9 )
	popup:addElement( back )
	local edge = LUI.UIImage.new()
	edge:setLeftRight( true, false, p.left - 10, p.left - 7 )
	edge:setTopBottom( true, false, top - 4, top + #labels * h + 4 )
	edge:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	popup:addElement( edge )

	local list = CoD.ButtonList.new( {
		leftAnchor = true,
		rightAnchor = false,
		left = p.left,
		right = p.left + p.width,
		topAnchor = true,
		bottomAnchor = false,
		top = top,
		bottom = top + #labels * h + 40
	} )
	popup:addElement( list )
	local focus = nil
	for i = 1, #labels, 1 do
		local button = list:addButton( labels[i] )
		button:setActionEventName( "bfr_picker_" .. i )
		popup:registerEventHandler( "bfr_picker_" .. i, function ( self, event )
			Engine.PlaySound( "cac_grid_nav" )
			onPick( i )
			self:goBack( controller )
		end )
		if i == current or focus == nil then
			focus = button
		end
	end
	if focus ~= nil then
		focus:processEvent( {
			name = "gain_focus"
		} )
	end
	return popup
end

LUI.createMenu.BFRZonePicker = function ( controller )
	local L = CoD.BFR.lobby
	local zones = CoD.BFR.ZoneList( L.room )
	local s = CoD.BFR.SettingsFor( L.room )
	local labels = {}
	for i = 1, #zones, 1 do
		labels[i] = string.upper( zones[i] )
		if s.coop ~= nil and s.coop[i - 1] then
			labels[i] = labels[i] .. " (CO-OP)"
		end
	end
	return CoD.BFR.NewPicker( "BFRZonePicker", controller, 2, labels, L.zone + 1, function ( i )
		CoD.BFR.PickZone( i - 1, controller )
	end )
end

-- Every room: the main rooms in their order, then the rest.
LUI.createMenu.BFRRoomPicker = function ( controller )
	local L = CoD.BFR.lobby
	local rooms = {}
	local labels = {}
	local current = 1
	local add = function ( room )
		table.insert( rooms, room )
		table.insert( labels, room.name )
		if room.id == L.room.id then
			current = #rooms
		end
	end
	for i = 1, #CoD.BFR.MainRooms, 1 do
		local room = CoD.BFR.RoomById( CoD.BFR.MainRooms[i] )
		if room ~= nil then
			add( room )
		end
	end
	for i = 1, #CoD.BFR.Rooms, 1 do
		local isMain = false
		for k = 1, #CoD.BFR.MainRooms, 1 do
			if CoD.BFR.MainRooms[k] == CoD.BFR.Rooms[i].id then
				isMain = true
			end
		end
		if not isMain then
			add( CoD.BFR.Rooms[i] )
		end
	end
	return CoD.BFR.NewPicker( "BFRRoomPicker", controller, 1, labels, current, function ( i )
		if rooms[i].id ~= L.room.id and CoD.BFR.lobbyMenu ~= nil then
			CoD.BFR.pickedRoom = rooms[i]
			CoD.BFR.lobbyMenu:addElement( LUI.UITimer.new( 1, "bfr_room_picked", true ) )
		end
	end )
end

-- Leaderboards: the world records, in game. The menu can't reach the internet, so the records helper
-- (BFR_records_helper.ps1) writes them to bfrrecordsdata.lua in the mod's ui\t6 folder, and this reads
-- that file again each time Leaderboards opens.
-- (If the file can't be read again, say while the helper is swapping in a new one, or the game won't
-- load it twice, the records it read last time stay.)
CoD.BFR.LoadRecords = function ()
	local last = CoD.BFR.lastRecords
	CoD.BFRRecordsData = nil
	if package ~= nil and package.loaded ~= nil then
		package.loaded["T6.BFRRecordsData"] = nil
		-- (The game keeps loaded files under their names in small letters: that one is cleared too.)
		package.loaded["t6.bfrrecordsdata"] = nil
	end
	pcall( require, "T6.BFRRecordsData" )
	if CoD.BFRRecordsData ~= nil and CoD.BFRRecordsData.rooms ~= nil then
		CoD.BFR.lastRecords = CoD.BFRRecordsData
		return CoD.BFRRecordsData
	end
	CoD.BFRRecordsData = last
	return last
end

-- Recent Records: the latest world records, in a dark box at the bottom right of the main menu (under
-- the player list). The helper writes them as CoD.BFRRecordsData.recent, newest first; with none (no
-- helper, or an older one) nothing is drawn. Each record takes two lines: the room and zone with its
-- round, then who got it with the player count and how long ago.
CoD.BFR.Feed = { width = 400, over = 6, pad = 12, bottom = 144, row = 43, most = 6, namesMost = 30 }

-- The main menu's layout, in two rows that line up across: the title with the player list beside it,
-- then the buttons with Recent Records beside them (its top level with PLAY; the gap above it holds a
-- full party of four). How far the title, the player list and the buttons sit below the game's own
-- places, and the version shown under the title (keep it in step with mod.json).
CoD.BFR.TitleDrop = 40
CoD.BFR.ListDrop = -9
CoD.BFR.ButtonDrop = 148
CoD.BFR.Version = "BETA v1.2"

CoD.BFR.AddFeed = function ( menu, parent )
	local data = CoD.BFR.LoadRecords()
	if data == nil or data.recent == nil or #data.recent == 0 then
		return
	end
	local F = CoD.BFR.Feed
	local count = math.min( #data.recent, F.most )
	local small = CoD.textSize.ExtraSmall
	local normal = CoD.textSize.Default
	local head = F.pad + small + 8
	local height = head + count * F.row + F.pad - 4
	-- (When the helper last fetched the records, under them: beta 1.0, the user.)
	local foot = 0
	if data.updated ~= nil and data.updated ~= "" then
		foot = small
		height = height + foot
	end
	local inner = F.width + F.over - F.pad
	local text = CoD.BFR.AddText
	local right = LUI.Alignment.Right

	local feed = LUI.UIElement.new()
	-- (As wide as the player row above it, which runs a little past the menu's right edge.)
	feed:setLeftRight( false, true, -F.width, F.over )
	feed:setTopBottom( false, true, -F.bottom - height, -F.bottom )
	local feedParent = parent or menu
	feedParent:addElement( feed )
	menu.bfrFeed = feed

	local back = LUI.UIImage.new()
	back:setLeftRight( true, true, 0, 0 )
	back:setTopBottom( true, true, 0, 0 )
	back:setRGB( 0, 0, 0 )
	back:setAlpha( 0.45 )
	feed:addElement( back )

	text( feed, "RECENT RECORDS", F.pad, inner, F.pad - 2, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	-- (How many records there are in all, and how many players hold one.)
	if data.count ~= nil and data.holders ~= nil and 0 < data.count then
		local records = data.count .. " records"
		if data.count == 1 then
			records = "1 record"
		end
		local holders = data.holders .. " players"
		if data.holders == 1 then
			holders = "1 player"
		end
		text( feed, records .. " by " .. holders, F.pad, inner, F.pad, CoD.fonts.ExtraSmall, small - 2, CoD.BFR.Grey, right )
	end
	local line = LUI.UIImage.new()
	line:setLeftRight( true, true, F.pad, -F.pad )
	line:setTopBottom( true, false, head - 4, head - 3 )
	line:setRGB( 1, 1, 1 )
	line:setAlpha( 0.15 )
	feed:addElement( line )

	for i = 1, count, 1 do
		local r = data.recent[i]
		local top = head + (i - 1) * F.row
		local names = r.names or ""
		if F.namesMost < string.len( names ) then
			names = string.sub( names, 1, F.namesMost - 3 ) .. "..."
		end
		local players = "1 Player"
		if r.players ~= nil and 1 < r.players then
			players = r.players .. " Players"
		end
		text( feed, (r.room or "") .. " - " .. (r.zone or ""), F.pad, inner, top, CoD.fonts.Default, normal - 4 )
		text( feed, "Round " .. (r.round or ""), F.pad, inner, top, CoD.fonts.Default, normal - 4, nil, right )
		text( feed, names, F.pad, inner, top + normal - 5, CoD.fonts.ExtraSmall, small - 2, CoD.BFR.Grey )
		text( feed, players .. "   " .. (r.ago or ""), F.pad, inner, top + normal - 5, CoD.fonts.ExtraSmall, small - 2, CoD.BFR.Grey, right )
	end
	if foot > 0 then
		text( feed, "Last refreshed " .. data.updated, F.pad, inner, head + count * F.row - 2, CoD.fonts.ExtraSmall, small - 4, CoD.BFR.Grey, right )
	end
end

CoD.BFR.RecordsFor = function ( id )
	if CoD.BFRRecordsData == nil then
		return nil
	end
	local rooms = CoD.BFRRecordsData.rooms
	for i = 1, #rooms, 1 do
		if rooms[i].id == id then
			return rooms[i]
		end
	end
	return nil
end

CoD.BFR.PlayersName = function ( p )
	if p == 1 then
		return "1 PLAYER"
	end
	return p .. " PLAYERS"
end

CoD.BFR.OpenRecords = function ( menu, event )
	if CoD.BFR.LoadRecords() == nil then
		menu:openPopup( "BFRNoRecords", event.controller )
		return
	end
	-- (It opens on the world records; My Records is the same menu's other page.)
	CoD.BFR.LoadMyRecords()
	CoD.BFR.boardMine = false
	CoD.BFR.myPage = 1
	menu:openMenu( "BFRLeaderboard", event.controller )
	menu:close()
end

LUI.createMenu.BFRNoRecords = function ( controller )
	local popup = CoD.Menu.NewMediumPopup( "BFRNoRecords" )
	popup.m_ownerController = controller
	popup:addTitle( "LEADERBOARDS" )
	popup:addBackButton()
	CoD.BFR.AddText( popup, "No records yet.", 0, 600, CoD.textSize.Big + 20, CoD.fonts.Default, CoD.textSize.Default )
	CoD.BFR.AddText( popup, "Is the records helper running?", 0, 600, CoD.textSize.Big + 20 + CoD.textSize.Default, CoD.fonts.Default, CoD.textSize.Default )
	Engine.PlaySound( "cac_loadout_edit_sel" )
	return popup
end

CoD.BFR.AddText = function ( parent, text, left, right, top, font, size, colour, align )
	local element = LUI.UIText.new()
	element:setLeftRight( true, false, left, right )
	element:setTopBottom( true, false, top, top + size )
	element:setFont( font )
	element:setAlignment( align or LUI.Alignment.Left )
	if colour ~= nil then
		element:setRGB( colour.r, colour.g, colour.b )
	end
	element:setText( text )
	parent:addElement( element )
	return element
end

-- Leaderboards: every map in a strip across the top, the one shown highlighted (LB / RB, or a click on a
-- map, change it), and that map's rooms below, laid out as the game's own
-- leaderboards: a row per room and zone, a column for each of 1-4 players. It shows either the world
-- records (the round and who got it) or your personal bests; the button at the top swaps them.
-- (No DualButtonPrompt: its keyboard key lookup crashed the menu. The keys are read here instead.)
CoD.BFR.Board = {
	labelRight = 260,
	colLeft = 280,
	colWidth = 185,
	right = 1020
}

-- The page is redrawn a moment later, not inside the button press that asked for it (the press comes
-- from a button on the page being replaced).
CoD.BFR.RedrawBoard = function ( menu, index )
	menu.bfrNextMap = index
	menu:addElement( LUI.UITimer.new( 1, "bfr_board_redraw", true ) )
end

LUI.createMenu.BFRLeaderboard = function ( controller )
	local menu = CoD.Menu.New( "BFRLeaderboard" )
	menu.m_ownerController = controller
	menu:setPreviousMenu( "MainLobby" )
	menu:addTitle( "LEADERBOARDS" )
	menu:addBackButton()
	menu:registerEventHandler( "bfr_board_redraw", function ( self, event )
		self.bfrSwapping = nil
		CoD.BFR.DrawBoard( self )
	end )
	-- Triangle / Y (on the keyboard M, or a click on the prompt) swaps between the world records and My
	-- Records. The swap is drawn a moment later, outside the button press.
	menu:registerEventHandler( "bfr_board_mine", function ( self, event )
		if self.bfrSwapping == true then
			return
		end
		self.bfrSwapping = true
		CoD.BFR.boardMine = not (CoD.BFR.boardMine == true)
		if CoD.BFR.boardMine then
			CoD.BFR.LoadMyRecords()
			CoD.BFR.myPage = 1
		end
		Engine.PlaySound( "cac_grid_nav" )
		self:addElement( LUI.UITimer.new( 1, "bfr_board_redraw", true ) )
	end )
	-- (The game's own prompt: it takes the controller button, the key and the mouse. If it can't be made,
	-- the button is read below instead.)
	local made, prompt = pcall( CoD.ButtonPrompt.new, "alt2", "My Records", menu, "bfr_board_mine", false, false, false, false, "M" )
	if made and prompt ~= nil and pcall( menu.addRightButtonPrompt, menu, prompt ) then
		menu.bfrSwapPrompt = prompt
	end
	-- My Records: X / Square (P, or a click on ALL / 1P / 2P / 3P / 4P) shows one player count at a time.
	menu:registerEventHandler( "bfr_board_players", function ( self, event )
		if CoD.BFR.OnPlayersTab() then
			CoD.BFR.SetTopPlayers( self, ((CoD.BFR.topPlayers or 0) + 1) % 5 )
			return
		end
		if CoD.BFR.boardMine ~= true then
			return
		end
		CoD.BFR.SetMyPlayers( self, ((CoD.BFR.myPlayers or 0) + 1) % 5 )
	end )
	local madeP, promptP = pcall( CoD.ButtonPrompt.new, "alt1", "Players", menu, "bfr_board_players", false, false, false, false, "P" )
	if madeP and promptP ~= nil and pcall( menu.addRightButtonPrompt, menu, promptP ) then
		menu.bfrPlayersPrompt = promptP
	end

	-- LB / RB change the map (on My Records, the page).
	local keys = LUI.UIElement.new()
	keys:setLeftRight( true, true, 0, 0 )
	keys:setTopBottom( true, true, 0, 0 )
	keys:registerEventHandler( "gamepad_button", function ( self, event )
		if event.down ~= true then
			return
		end
		local mine = CoD.BFR.boardMine == true
		-- (Triangle / Y is read here: the game's prompt only takes it when it thinks a controller was the
		-- last thing used, which it didn't in this menu. If both do, the swap still happens once.)
		if event.button == "alt2" then
			menu:processEvent( {
				name = "bfr_board_mine",
				controller = event.controller
			} )
			return true
		end
		if event.button == "alt1" and (mine or CoD.BFR.OnPlayersTab()) then
			menu:processEvent( {
				name = "bfr_board_players",
				controller = event.controller
			} )
			return true
		end
		-- (World records: LB / RB change the map, and the D-pad, stick or arrow keys move around the records.
		-- My Records: LB / RB and left / right turn the page, up / down move through it.)
		if not mine and (event.button == "left" or event.button == "right" or event.button == "up" or event.button == "down") then
			CoD.BFR.MoveFilm( menu, event.button )
			return true
		end
		local step = 0
		if event.button == "shoulderl" or (mine and event.button == "left") then
			step = -1
		elseif event.button == "shoulderr" or (mine and event.button == "right") then
			step = 1
		end
		if step ~= 0 then
			if not mine then
				CoD.BFR.RedrawBoard( menu, CoD.BFR.boardMap + step )
			elseif (menu.bfrPages or 1) > 1 then
				menu.bfrNextPage = (CoD.BFR.myPage or 1) + step * CoD.BFR.My.rows
				menu:addElement( LUI.UITimer.new( 1, "bfr_board_redraw", true ) )
			end
			return true
		end
		-- Up / down move through the records with a film, A or Enter watches the picked one.
		local films = menu.bfrFilms or {}
		local pick = menu.bfrFilmPick or 0
		local lowest = 0
		if mine then
			lowest = 1
		end
		-- (My Records: past the last or first one showing, the list scrolls a row.)
		if mine and event.button == "down" and pick >= #films and (CoD.BFR.myPage or 1) < (menu.bfrPages or 1) then
			menu.bfrNextPage = (CoD.BFR.myPage or 1) + 1
			menu.bfrScrollPick = "last"
			menu:addElement( LUI.UITimer.new( 1, "bfr_board_redraw", true ) )
			return true
		elseif mine and event.button == "up" and pick <= 1 and (CoD.BFR.myPage or 1) > 1 then
			menu.bfrNextPage = (CoD.BFR.myPage or 1) - 1
			menu.bfrScrollPick = "first"
			menu:addElement( LUI.UITimer.new( 1, "bfr_board_redraw", true ) )
			return true
		end
		if #films > 0 and event.button == "down" then
			CoD.BFR.PickFilm( menu, math.min( pick + 1, #films ) )
			return true
		elseif #films > 0 and event.button == "up" then
			CoD.BFR.PickFilm( menu, math.max( pick - 1, lowest ) )
			return true
		elseif pick > 0 and event.button == "primary" then
			CoD.BFR.AskWatch( menu, event.controller or controller )
			return true
		end
	end )
	menu:addElement( keys )

	CoD.BFR.DrawBoard( menu )
	Engine.PlaySound( "cac_loadout_edit_sel" )
	return menu
end

-- Draws whichever page of Leaderboards is showing, the world records or My Records, with its title and
-- the swap prompt's word for the other one.
CoD.BFR.DrawBoard = function ( menu )
	local mine = CoD.BFR.boardMine == true
	if mine then
		CoD.BFR.ShowMyRecords( menu, menu.bfrNextPage or CoD.BFR.myPage or 1 )
	else
		CoD.BFR.ShowBoard( menu, menu.bfrNextMap or CoD.BFR.boardMap or 1 )
	end
	menu.bfrNextPage = nil
	menu.bfrNextMap = nil
	local title = "LEADERBOARDS"
	local other = "My Records"
	if mine then
		title = "MY RECORDS"
		other = "World Records"
	end
	if menu.setTitle ~= nil then
		pcall( menu.setTitle, menu, title )
	end
	-- (The title lines up with the page's left edge: the world records' room column, or My Records' own
	-- column, both centred.)
	if menu.titleElement ~= nil then
		local menuWidth = menu.width or CoD.Menu.Width
		local left = (menuWidth - CoD.BFR.Board.right) / 2
		if not mine then
			left = (menuWidth - CoD.BFR.Grid.width) / 2 + CoD.BFR.Grid.labelLeft
		end
		pcall( function ()
			menu.titleElement:setLeftRight( true, false, left, left + menuWidth )
		end )
	end
	local prompt = menu.bfrSwapPrompt
	if prompt ~= nil and prompt.setText ~= nil then
		pcall( prompt.setText, prompt, other )
	end
	-- (The Players prompt only on My Records and the Players tab.)
	if menu.bfrPlayersPrompt ~= nil then
		local alpha = 0
		if mine or CoD.BFR.OnPlayersTab() then
			alpha = 1
		end
		pcall( menu.bfrPlayersPrompt.setAlpha, menu.bfrPlayersPrompt, alpha )
	end
end

CoD.BFR.ZoneList = function ( room )
	local zones = {}
	for zone in string.gmatch( room.zones or "Default", "[^,]+" ) do
		zone = string.gsub( zone, "^%s+", "" )
		zone = string.gsub( zone, "%s+$", "" )
		table.insert( zones, zone )
	end
	return zones
end

CoD.BFR.RecordRow = function ( room, zone )
	local records = CoD.BFR.RecordsFor( room.id )
	if records == nil then
		return nil
	end
	for i = 1, #records.rows, 1 do
		if records.rows[i].zone == zone then
			return records.rows[i]
		end
	end
	return nil
end

-- One map's page.
-- The small print on the Leaderboards and My Records (lighter than the game's offGray, which was
-- hard to read over the backdrop).
CoD.BFR.Grey = { r = 0.66, g = 0.66, b = 0.66 }

-- The world records page: wider than the menu and centred on the screen, a column for the room and
-- one for each of 1-4 players, wider for more players so every name fits (and a name list too long
-- for its column is drawn smaller, never cut off or wrapped).
CoD.BFR.Grid = {
	width = 1120,
	labelLeft = 14,
	labelRight = 214,
	cols = { 190, 220, 236, 260 },
	-- (The most rows that fit with the hint lines above the Back / My Records prompts, seen in game: a map
	-- with more scrolls, the user, v1.2: TRANZIT with the Warehouse's Double Side has ten, BURIED nine.)
	rows = 7
}

-- Text that's drawn smaller when it's too long for its space (down to two thirds of its size), centred
-- on the line it would have taken.
CoD.BFR.FitText = function ( parent, words, left, right, top, font, size, colour, align )
	local room = right - left - 8
	-- (GetTextDimensions gives left, top, right, bottom: as four values, or in a table.)
	local ok, l, t, r = pcall( GetTextDimensions, words, font, size )
	local wide = 0
	if ok and type( l ) == "table" and l[3] ~= nil then
		wide = l[3] - (l[1] or 0)
	elseif ok and type( l ) == "number" and type( r ) == "number" then
		wide = r - l
	end
	if 0 < wide then
		if room < wide then
			local smaller = math.max( math.floor( size * room / wide ), math.floor( size * 2 / 3 ) )
			top = top + math.floor( (size - smaller) / 2 )
			size = smaller
		end
	end
	return CoD.BFR.AddText( parent, words, left, right, top, font, size, colour, align )
end

-- A spot the mouse can click (and point at).
CoD.BFR.ClickSpot = function ( parent, left, right, top, bottom, click, over )
	local spot = LUI.UIElement.new()
	spot:setLeftRight( true, false, left, right )
	spot:setTopBottom( true, false, top, bottom )
	spot:setHandleMouse( true )
	if over ~= nil then
		spot:registerEventHandler( "mouseenter", function ( self, event )
			over( event )
		end )
	end
	spot:registerEventHandler( "leftmousedown", function ( self, event )
		return true
	end )
	spot:registerEventHandler( "leftmouseup", function ( self, event )
		if event.inside then
			click( event )
		end
		return true
	end )
	parent:addElement( spot )
	return spot
end

-- The strip's tabs: the maps, then PLAYERS (CoD.BFR.ShowTopPlayers).
CoD.BFR.BoardTab = function ( m )
	if CoD.BFR.Maps[m] ~= nil then
		return CoD.BFR.Maps[m].name
	end
	return "PLAYERS"
end

-- The Players tab is showing (the one after the maps).
CoD.BFR.OnPlayersTab = function ()
	return CoD.BFR.boardMine ~= true and CoD.BFR.boardMap == #CoD.BFR.Maps + 1
end

CoD.BFR.Strip = { playersWidth = 200, gap = 20 }

CoD.BFR.ShowBoard = function ( menu, index )
	local count = #CoD.BFR.Maps + 1
	if index < 1 then
		index = count
	elseif count < index then
		index = 1
	end
	if CoD.BFR.boardMap ~= nil and CoD.BFR.boardMap ~= index then
		Engine.PlaySound( "cac_grid_nav" )
	end
	-- (Another map: its list from the top.)
	if CoD.BFR.boardFirstMap ~= index then
		CoD.BFR.boardFirst = 1
		CoD.BFR.boardFirstMap = index
	end
	CoD.BFR.boardMap = index
	local map = CoD.BFR.Maps[index]
	local g = CoD.BFR.Grid
	local width = g.width

	if menu.page ~= nil then
		menu.page:close()
	end
	-- (Centred on the menu, which is centred on the screen.)
	local page = LUI.UIElement.new()
	page:setLeftRight( false, false, -width / 2, width / 2 )
	page:setTopBottom( true, true, 0, 0 )
	menu:addElement( page )
	menu.page = page

	local text = CoD.BFR.AddText
	local fit = CoD.BFR.FitText
	local small = CoD.textSize.ExtraSmall
	local normal = CoD.textSize.Default
	local centre = LUI.Alignment.Center

	-- The columns' left edges.
	local colLeft = {}
	local x = g.labelRight + 6
	for p = 1, 4, 1 do
		colLeft[p] = x
		x = x + g.cols[p]
	end

	-- Every map in a strip across the top, the one shown highlighted (an orange bar under it, its name in
	-- orange), the others grey; a click on one shows it, as LB / RB do. The < and > at the ends step
	-- along too.
	local top = CoD.textSize.Big + 25
	-- (The maps in one bar with the < and > at its ends; PLAYERS in a bar of its own on the right, a
	-- gap away, as it isn't a map: CoD.BFR.Strip.)
	local keyWidth = 44
	local S = CoD.BFR.Strip
	local mapsRight = width - S.playersWidth - S.gap
	local stripLeft = keyWidth + 6
	local stripRight = mapsRight - keyWidth - 6
	local weights = {}
	local total = 0
	for m = 1, count - 1, 1 do
		weights[m] = string.len( CoD.BFR.BoardTab( m ) ) + 4
		total = total + weights[m]
	end
	local tabHeight = normal + 10
	for b = 1, 2, 1 do
		local back = LUI.UIImage.new()
		if b == 1 then
			back:setLeftRight( true, false, 0, mapsRight )
		else
			back:setLeftRight( true, false, mapsRight + S.gap, width )
		end
		back:setTopBottom( true, false, top - 4, top + tabHeight )
		back:setRGB( 0, 0, 0 )
		back:setAlpha( 0.45 )
		page:addElement( back )
	end
	text( page, "<", 0, keyWidth, top + 2, CoD.fonts.Default, normal, CoD.BFR.Grey, centre )
	text( page, ">", mapsRight - keyWidth, mapsRight, top + 2, CoD.fonts.Default, normal, CoD.BFR.Grey, centre )
	CoD.BFR.ClickSpot( page, 0, keyWidth, top - 4, top + tabHeight, function ( event )
		CoD.BFR.RedrawBoard( menu, index - 1 )
	end )
	CoD.BFR.ClickSpot( page, mapsRight - keyWidth, mapsRight, top - 4, top + tabHeight, function ( event )
		CoD.BFR.RedrawBoard( menu, index + 1 )
	end )
	x = stripLeft
	for m = 1, count, 1 do
		local w = 0
		if m < count then
			w = (stripRight - stripLeft) * weights[m] / total
		else
			-- (PLAYERS: its own bar.)
			x = mapsRight + S.gap
			w = width - x
		end
		if m == index then
			local glow = LUI.UIImage.new()
			glow:setLeftRight( true, false, x + 2, x + w - 2 )
			glow:setTopBottom( true, false, top - 4, top + tabHeight )
			glow:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			glow:setAlpha( 0.18 )
			page:addElement( glow )
			local under = LUI.UIImage.new()
			under:setLeftRight( true, false, x + 2, x + w - 2 )
			under:setTopBottom( true, false, top + tabHeight - 3, top + tabHeight )
			under:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			page:addElement( under )
			text( page, CoD.BFR.BoardTab( m ), x, x + w, top + 2, CoD.fonts.Default, normal, CoD.BOIIOrange, centre )
		else
			local name = text( page, CoD.BFR.BoardTab( m ), x, x + w, top + 2, CoD.fonts.Default, normal, CoD.BFR.Grey, centre )
			local which = m
			CoD.BFR.ClickSpot( page, x, x + w, top - 4, top + tabHeight, function ( event )
				CoD.BFR.RedrawBoard( menu, which )
			end, function ( event )
				name:setRGB( 1, 1, 1 )
			end ):registerEventHandler( "mouseleave", function ( self, event )
				name:setRGB( CoD.BFR.Grey.r, CoD.BFR.Grey.g, CoD.BFR.Grey.b )
			end )
		end
		x = x + w
	end
	top = top + tabHeight + 14

	-- (The Players tab: the players with the most world records, no films to pick.)
	if map == nil then
		menu.bfrBoardCells = nil
		menu.bfrBoardCount = 0
		menu.bfrFilms = {}
		menu.bfrFilmToggle = nil
		menu.bfrFilmPick = 0
		menu.bfrPickHint = nil
		menu.bfrFilmHighlight = nil
		CoD.BFR.ShowTopPlayers( menu, page, top )
		return
	end

	-- Column headings.
	text( page, "ROOM", g.labelLeft, g.labelRight, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	for p = 1, 4, 1 do
		text( page, CoD.BFR.PlayersName( p ), colLeft[p], colLeft[p] + g.cols[p], top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	end
	top = top + small + 6

	-- A row per room and zone. More than fit (g.rows): a window of them that scrolls (the D-pad, stick or
	-- arrow keys past the last one showing, or a click on the bar at the right), with "x-y of N".
	local rowHeight = normal + small + 10
	local entries = {}
	local shade = false
	for i = 1, #CoD.BFR.Rooms, 1 do
		local room = CoD.BFR.Rooms[i]
		if room.mapkey == map.key then
			local zones = CoD.BFR.ZoneList( room )
			shade = not shade
			for z = 1, #zones, 1 do
				table.insert( entries, { room = room, zone = zones[z], z = z, shade = shade } )
			end
		end
	end
	local first = 1
	if #entries > g.rows then
		first = math.max( 1, math.min( CoD.BFR.boardFirst or 1, #entries - g.rows + 1 ) )
	end
	CoD.BFR.boardFirst = first
	local last = math.min( #entries, first + g.rows - 1 )
	menu.bfrBoardFirst = first
	menu.bfrBoardLast = last
	menu.bfrBoardCount = #entries
	-- (Every record on the map, showing or not, for moving round them: CoD.BFR.MoveFilm.)
	local cells = {}
	for r = 1, #entries, 1 do
		local row = CoD.BFR.RecordRow( entries[r].room, entries[r].zone )
		for p = 1, 4, 1 do
			local cell = row and row.cells and row.cells[p]
			if cell and not cell.coop and cell.round ~= nil and not (p == 1 and CoD.BFR.IsDoubleSide( entries[r].zone )) then
				table.insert( cells, { row = r, col = p } )
			end
		end
	end
	menu.bfrBoardCells = cells
	local listTop = top
	local films = {}
	for rowNumber = first, last, 1 do
		local entry = entries[rowNumber]
		local room = entry.room
		local zone = entry.zone
		local z = entry.z
		shade = entry.shade
		do
			do
				local row = CoD.BFR.RecordRow( room, zone )

				local bar = LUI.UIImage.new()
				bar:setLeftRight( true, false, 0, width )
				bar:setTopBottom( true, false, top, top + rowHeight - 2 )
				bar:setRGB( 0, 0, 0 )
				if shade then
					bar:setAlpha( 0.55 )
				else
					bar:setAlpha( 0.3 )
				end
				page:addElement( bar )

				-- A room's Default row (its main records) stands out: tinted orange, with a stripe.
				if z == 1 then
					local tint = LUI.UIImage.new()
					tint:setLeftRight( true, false, 0, width )
					tint:setTopBottom( true, false, top, top + rowHeight - 2 )
					tint:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
					tint:setAlpha( 0.16 )
					page:addElement( tint )
					local stripe = LUI.UIImage.new()
					stripe:setLeftRight( true, false, 0, 4 )
					stripe:setTopBottom( true, false, top, top + rowHeight - 2 )
					stripe:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
					page:addElement( stripe )
				end

				local mid = top + (rowHeight - normal) / 2
				-- (The room's name on its Default row, and on the top row showing when that's one of its
				-- zones further down: scrolled, its Default row is above.)
				if z == 1 or rowNumber == first then
					fit( page, room.name, g.labelLeft, g.labelRight, top + 4, CoD.fonts.Default, normal )
					text( page, string.upper( zone ), g.labelLeft, g.labelRight, top + 4 + normal, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
				else
					fit( page, string.upper( zone ), g.labelLeft + 16, g.labelRight, mid, CoD.fonts.Default, normal, CoD.BFR.Grey )
				end

				for p = 1, 4, 1 do
					local left = colLeft[p]
					local right = left + g.cols[p]
					local cell = row and row.cells and row.cells[p]
					if (cell and cell.coop) or (p == 1 and CoD.BFR.IsDoubleSide( zone )) then
						text( page, "Co-op only", left, right, mid, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
					elseif cell and cell.round ~= nil then
						-- (Every record can be picked, for its RECORD INFO: its top runs, and WATCH where it has a
						-- film or montage. The picked one is lit.)
						local film = nil
						if true then
							film = {
								left = left,
								right = right,
								top = top,
								bottom = top + rowHeight - 2,
								row = rowNumber,
								col = p,
								film = cell.film,
								montage = cell.montage,
								montitle = cell.montitle,
								monby = cell.monby,
								room = room.name,
								zone = zone,
								players = p,
								round = cell.round,
								names = cell.names,
								date = cell.date,
								-- (Its top runs, for RECORD INFO. Not "top": that's where it is on the page.)
								runs = cell.top
							}
							table.insert( films, film )
						end
						local roundText = text( page, "Round " .. cell.round, left, right, top + 4, CoD.fonts.Default, normal, nil, centre )
						if film ~= nil then
							film.roundText = roundText
						end
						-- (Unverified: the sheet hasn't got this run's film yet. Without it, it stops counting
						-- after a day.)
						local names = cell.names
						if cell.pending == true then
							names = names .. "  (unverified)"
						end
						fit( page, names, left, right, top + 4 + normal, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
					else
						text( page, "-", left, right, mid, CoD.fonts.Default, normal, CoD.BFR.Grey, centre )
					end
				end
				top = top + rowHeight
			end
		end
	end

	-- (More than fit: which ones are showing, and a thin bar at the right that shows where; a click above
	-- or below its marker scrolls a row.)
	local scrollHint = ""
	if #entries > g.rows then
		scrollHint = "Rows " .. first .. "-" .. last .. " of " .. #entries .. "    Up / down: scroll"
		local listH = top - listTop
		local track = LUI.UIImage.new()
		track:setLeftRight( true, false, width + 8, width + 11 )
		track:setTopBottom( true, false, listTop, top )
		track:setRGB( 1, 1, 1 )
		track:setAlpha( 0.12 )
		page:addElement( track )
		local thumbH = math.max( 20, listH * g.rows / #entries )
		local thumbTop = listTop + (listH - thumbH) * (first - 1) / math.max( 1, #entries - g.rows )
		local thumb = LUI.UIImage.new()
		thumb:setLeftRight( true, false, width + 8, width + 11 )
		thumb:setTopBottom( true, false, thumbTop, thumbTop + thumbH )
		thumb:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
		page:addElement( thumb )
		CoD.BFR.ClickSpot( page, width, width + 24, listTop, thumbTop, function ( event )
			CoD.BFR.ScrollBoard( menu, -1 )
		end )
		CoD.BFR.ClickSpot( page, width, width + 24, thumbTop + thumbH, top, function ( event )
			CoD.BFR.ScrollBoard( menu, 1 )
		end )
	end

	if CoD.BFRRecordsData ~= nil and CoD.BFRRecordsData.updated ~= nil then
		text( page, "Updated " .. CoD.BFRRecordsData.updated, g.labelLeft, width, top + 10, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	end
	text( page, "LB / RB or click a map: change map", 0, width - g.labelLeft, top + 10, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, LUI.Alignment.Right )
	if scrollHint ~= "" then
		text( page, scrollHint, 0, width - g.labelLeft, top + 10 + small + 2, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, LUI.Alignment.Right )
	end

	-- Records with a film: the D-pad, stick or arrow keys move around them (or the mouse points at one),
	-- A / Enter / a click watches it. The picked one gets the game's own leaderboard highlight (its
	-- lobby bar, as a picked row in the game's leaderboards) and its round in orange.
	menu.bfrFilms = films
	menu.bfrFilmToggle = nil
	menu.bfrFilmPick = 0
	menu.bfrPickHint = nil
	if #films > 0 then
		-- (The picked record's date shows here in its place: CoD.BFR.PickFilm.)
		menu.bfrPickHint = text( page, "Pick a record for its top 5 and film", 0, width, top + 10, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange, centre )
		local pick = LUI.UIImage.new()
		pick:setLeftRight( true, false, 0, 0 )
		pick:setTopBottom( true, false, 0, 0 )
		pick:setImage( RegisterMaterial( "menu_mp_lobby_bar_name" ) )
		pick:setRGB( 1, 1, 1 )
		pick:setAlpha( 0 )
		page:addElement( pick )
		menu.bfrFilmHighlight = pick
		for i = 1, #films, 1 do
			local f = films[i]
			CoD.BFR.ClickSpot( page, f.left, f.right, f.top, f.bottom, function ( event )
				CoD.BFR.PickFilm( menu, i )
				CoD.BFR.AskWatch( menu, event.controller or menu.m_ownerController )
			end, function ( event )
				CoD.BFR.PickFilm( menu, i )
			end )
		end
		-- (Scrolled to a record: it's picked.)
		local want = menu.bfrPickCell
		menu.bfrPickCell = nil
		if want ~= nil then
			for i = 1, #films, 1 do
				if films[i].row == want.row and films[i].col == want.col then
					CoD.BFR.PickFilm( menu, i )
				end
			end
		end
	else
		menu.bfrFilmHighlight = nil
		menu.bfrPickCell = nil
	end
end

-- A Double Side zone (co-op only: no 1P record).
CoD.BFR.IsDoubleSide = function ( zone )
	return zone ~= nil and string.find( zone, "Double Side", 1, true ) ~= nil
end

-- The world records a row up or down (way -1 / 1), keeping the picked record if it still shows, and
-- with pick (a record, { row, col }) picked once it's drawn. Nothing to scroll: nothing happens.
CoD.BFR.ScrollBoard = function ( menu, way, pick )
	local count = menu.bfrBoardCount or 0
	local first = menu.bfrBoardFirst or 1
	local rows = CoD.BFR.Grid.rows
	local wanted = math.max( 1, math.min( first + way, count - rows + 1 ) )
	if count <= rows or (wanted == first and pick == nil) then
		return
	end
	if pick == nil then
		local f = menu.bfrFilms and menu.bfrFilms[menu.bfrFilmPick or 0]
		if f ~= nil and wanted <= f.row and f.row <= wanted + rows - 1 then
			pick = { row = f.row, col = f.col }
		end
	end
	CoD.BFR.boardFirst = wanted
	menu.bfrPickCell = pick
	if pick == nil then
		Engine.PlaySound( "cac_grid_nav" )
	end
	CoD.BFR.RedrawBoard( menu, CoD.BFR.boardMap )
end

-- The D-pad, stick or arrow keys on the world records: the next record with a film that way (left /
-- right along its row, up / down to the nearest row that has one, to the closest column). Nothing
-- picked yet: the first one (the last, going up).
CoD.BFR.MoveFilm = function ( menu, way )
	local films = menu.bfrFilms or {}
	local all = menu.bfrBoardCells or films
	local at = films[menu.bfrFilmPick or 0]
	if at == nil then
		if #films > 0 then
			if way == "up" then
				CoD.BFR.PickFilm( menu, #films )
			else
				CoD.BFR.PickFilm( menu, 1 )
			end
		elseif way == "up" then
			CoD.BFR.ScrollBoard( menu, -1 )
		elseif way == "down" then
			CoD.BFR.ScrollBoard( menu, 1 )
		end
		return
	end
	local best = nil
	local bestScore = nil
	for i = 1, #all, 1 do
		local f = all[i]
		local score = nil
		if way == "left" and f.row == at.row and f.col < at.col then
			score = at.col - f.col
		elseif way == "right" and f.row == at.row and at.col < f.col then
			score = f.col - at.col
		elseif way == "down" and at.row < f.row then
			score = (f.row - at.row) * 10 + math.abs( f.col - at.col )
		elseif way == "up" and f.row < at.row then
			score = (at.row - f.row) * 10 + math.abs( f.col - at.col )
		end
		if score ~= nil and (bestScore == nil or score < bestScore) then
			best = i
			bestScore = score
		end
	end
	if best == nil then
		-- (Nothing more that way: rows past the last one showing still scroll into view.)
		if way == "up" then
			CoD.BFR.ScrollBoard( menu, -1 )
		elseif way == "down" then
			CoD.BFR.ScrollBoard( menu, 1 )
		end
		return
	end
	local target = all[best]
	for i = 1, #films, 1 do
		if films[i].row == target.row and films[i].col == target.col then
			CoD.BFR.PickFilm( menu, i )
			return
		end
	end
	-- (Not showing: scrolled to, just far enough, and picked.)
	local first = menu.bfrBoardFirst or 1
	local rows = CoD.BFR.Grid.rows
	if target.row < first then
		CoD.BFR.ScrollBoard( menu, target.row - first, { row = target.row, col = target.col } )
	else
		CoD.BFR.ScrollBoard( menu, target.row - (first + rows - 1), { row = target.row, col = target.col } )
	end
end

-- Picks the i-th record with a film (0: none, back on the toggle button).
CoD.BFR.PickFilm = function ( menu, i )
	local films = menu.bfrFilms or {}
	if i < 0 or #films < i or menu.bfrFilmPick == i then
		return
	end
	local was = menu.bfrFilmPick or 0
	menu.bfrFilmPick = i
	Engine.PlaySound( "cac_grid_nav" )
	-- (World records: the picked one's date under the board.)
	if menu.bfrPickHint ~= nil and CoD.BFR.boardMine ~= true then
		local f = films[i]
		if i > 0 and f ~= nil and f.date ~= nil and f.date ~= "" then
			menu.bfrPickHint:setText( "Round " .. f.round .. ", set " .. f.date )
		else
			menu.bfrPickHint:setText( "Pick a record for its top 5 and film" )
		end
	end
	if menu.bfrFilmToggle ~= nil then
		if i == 0 then
			menu.bfrFilmToggle:processEvent( {
				name = "gain_focus"
			} )
		elseif was == 0 then
			menu.bfrFilmToggle:processEvent( {
				name = "lose_focus"
			} )
		end
	end
	if was > 0 and films[was] ~= nil and films[was].roundText ~= nil then
		films[was].roundText:setRGB( 1, 1, 1 )
	end
	if i > 0 and films[i].roundText ~= nil then
		films[i].roundText:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	end
	local pick = menu.bfrFilmHighlight
	if pick ~= nil then
		if i == 0 then
			pick:setAlpha( 0 )
		else
			local f = films[i]
			pick:setLeftRight( true, false, f.left + 2, f.right - 2 )
			pick:setTopBottom( true, false, f.top, f.bottom )
			pick:setAlpha( 0.3 )
		end
	end
end

-- "Watch <room> / <zone> / N players?" for the picked record.
CoD.BFR.AskWatch = function ( menu, controller )
	local f = menu.bfrFilms and menu.bfrFilms[menu.bfrFilmPick or 0]
	if f == nil or menu.occludedBy ~= nil then
		return
	end
	CoD.BFR.watchFilm = f
	menu:openPopup( "BFRWatchFilm", controller )
end

-- The best runs for a record's room, zone and player count, in RECORD INFO beside the record: TOP 5 (each
-- team's best run; #1 is the record), your own run lit up, and where you are if you're not in the top 5.
-- They come with the record (cell.top: the records sheet's top runs, up to 10, written by the helper).
CoD.BFR.TopRuns = { left = 440, right = 960, shown = 5 }

CoD.BFR.AddTopRuns = function ( popup, f, controller, top )
	local runs = f.runs
	if runs == nil or #runs == 0 then
		return
	end
	local T = CoD.BFR.TopRuns
	local text = CoD.BFR.AddText
	local small = CoD.textSize.ExtraSmall
	local normal = CoD.textSize.Default
	local me = ""
	pcall( function ()
		me = UIExpression.GetSelfGamertag( controller ) or ""
	end )
	local rowH = normal + 8
	-- (Headings: TOP 5 over the ranks, then ROUND, PLAYERS and the date.)
	local roundL, namesL, namesR = T.left + 34, T.left + 104, T.right - 62
	text( popup, "TOP " .. T.shown, T.left, T.right, top - 4, CoD.fonts.Default, normal )
	local heads = top + normal + 2
	text( popup, "#", T.left, T.left + 24, heads, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, LUI.Alignment.Center )
	text( popup, "ROUND", roundL, namesL, heads, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	text( popup, "PLAYERS", namesL, namesR, heads, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	local y = heads + small + 8
	local mine = nil
	for i = 1, #runs, 1 do
		local r = runs[i]
		local yours = CoD.BFR.NameIn ~= nil and me ~= "" and CoD.BFR.NameIn( me, r.names )
		if yours and mine == nil then
			mine = i
		end
		if i <= T.shown then
			local bar = LUI.UIImage.new()
			bar:setLeftRight( true, false, T.left - 6, T.right )
			bar:setTopBottom( true, false, y - 3, y + rowH - 5 )
			if yours then
				bar:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
				bar:setAlpha( 0.22 )
			else
				bar:setRGB( 0, 0, 0 )
				if i % 2 == 1 then
					bar:setAlpha( 0.45 )
				else
					bar:setAlpha( 0.25 )
				end
			end
			popup:addElement( bar )
			local colour = nil
			if i == 1 then
				colour = CoD.BOIIOrange
			end
			text( popup, tostring( i ), T.left, T.left + 24, y, CoD.fonts.Default, normal, CoD.BOIIOrange, LUI.Alignment.Center )
			text( popup, tostring( r.round ), roundL, namesL, y, CoD.fonts.Default, normal, colour )
			-- (Smaller when long, down to two thirds; past that cut with "..", never on two lines.)
			local names = r.names
			if CoD.BFR.Shorten ~= nil then
				names = CoD.BFR.Shorten( names, CoD.fonts.Default, math.floor( normal * 2 / 3 ), namesR - namesL - 10 )
			end
			CoD.BFR.FitText( popup, names, namesL, namesR, y, CoD.fonts.Default, normal )
			text( popup, r.date or "", T.right - 60, T.right - 4, y + 3, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, LUI.Alignment.Right )
			y = y + rowH
		end
	end
	-- (Not in the top 5: where you are, if you're in the runs at all.)
	if mine ~= nil and mine > T.shown then
		local r = runs[mine]
		text( popup, "You: Round " .. r.round .. ", #" .. mine, T.left, T.right, y + 4, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange )
	end
end

LUI.createMenu.BFRWatchFilm = function ( controller )
	local f = CoD.BFR.watchFilm
	local popup = CoD.Menu.NewMediumPopup( "BFRWatchFilm" )
	popup.m_ownerController = controller
	popup:addTitle( "RECORD INFO" )
	popup:addBackButton()
	local top = CoD.textSize.Big + 20
	local line = CoD.textSize.Default
	-- (The play button, like YouTube's: an orange rounded box with a white triangle, just right of the
	-- WATCH button's word and centred on it.)
	-- (A little lower with the date line above.)
	local gap = 30
	if f.date ~= nil and f.date ~= "" then
		gap = 46
	end
	local buttonTop = top + line * 2 + gap
	local buttons = 0
	if f.film ~= nil and f.film ~= "" then
		buttons = buttons + 1
	end
	if f.montage ~= nil and f.montage ~= "" then
		buttons = buttons + 1
	end
	-- (A list of two puts its first button half a button higher than a list of one: moved down by that,
	-- so WATCH stays beside the play button.)
	-- (Measured 2026-11-26: the list's first button now sits at its top with two buttons too, so no shift:
	-- with the old half-button shift WATCH sat below the play button.)
	local shift = 0
	local boxH = line + 2
	local boxW = math.floor( boxH * 1.5 )
	local boxLeft = 82
	if f.film == nil or f.film == "" then
		boxLeft = 210
	end
	local boxTop = buttonTop + math.floor( (CoD.CoD9Button.Height - boxH) / 2 )
	-- (No film or montage to watch: no play box.)
	if buttons == 0 then
		boxTop = -1000
	end
	local box = LUI.UIImage.new()
	box:setLeftRight( true, false, boxLeft, boxLeft + boxW )
	box:setTopBottom( true, false, boxTop, boxTop + boxH )
	box:setImage( RegisterMaterial( "bfr_play_box" ) )
	box:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
	popup:addElement( box )
	local tri = math.floor( boxH * 0.8 )
	local triLeft = boxLeft + (boxW - tri) / 2
	local triTop = boxTop + (boxH - tri) / 2
	local play = LUI.UIImage.new()
	play:setLeftRight( true, false, triLeft, triLeft + tri )
	play:setTopBottom( true, false, triTop, triTop + tri )
	play:setImage( RegisterMaterial( "bfr_play" ) )
	popup:addElement( play )
	CoD.BFR.AddText( popup, f.room .. " / " .. f.zone .. " / " .. CoD.BFR.PlayersName( f.players ), 0, 600, top, CoD.fonts.Default, line )
	CoD.BFR.AddText( popup, "Round " .. f.round .. "   " .. f.names, 0, 600, top + line + 4, CoD.fonts.Default, line, CoD.BFR.Grey )
	-- (When it was set.)
	if f.date ~= nil and f.date ~= "" then
		CoD.BFR.AddText( popup, "Set " .. f.date, 0, 600, top + line * 2 + 8, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, CoD.BFR.Grey )
	end
	local list = CoD.ButtonList.new( {
		leftAnchor = true,
		rightAnchor = false,
		left = 0,
		right = 300,
		topAnchor = true,
		bottomAnchor = false,
		top = top + line * 2 + gap + shift,
		bottom = top + line * 2 + gap + shift + CoD.CoD9Button.Height * buttons
	} )
	popup:addElement( list )
	-- (How to skip through it, under the buttons; and whose montage it is.)
	local below = buttonTop + shift + CoD.CoD9Button.Height * buttons + 12
	if f.montage ~= nil and f.montage ~= "" then
		local by = f.montitle or "Montage"
		if f.monby ~= nil and f.monby ~= "" then
			by = by .. " by " .. f.monby
		end
		CoD.BFR.AddText( popup, "Montage: " .. by, 0, 600, below, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, CoD.BFR.Grey )
		below = below + CoD.textSize.ExtraSmall + 4
	end
	if buttons > 0 then
		CoD.BFR.AddText( popup, "In the film: press Esc and click the timeline to skip.", 0, 600, below, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, CoD.BFR.Grey )
	else
		CoD.BFR.AddText( popup, "No film for this record yet.", 0, 600, buttonTop, CoD.fonts.ExtraSmall, CoD.textSize.ExtraSmall, CoD.BFR.Grey )
	end
	pcall( CoD.BFR.AddTopRuns, popup, f, controller, top )
	-- (WATCH plays the record's film; WATCH MONTAGE, the montage one of its players put on it: its best
	-- moments, cut together.)
	local first = nil
	if f.film ~= nil and f.film ~= "" then
		first = list:addButton( "WATCH" )
		first:setActionEventName( "bfr_watch" )
	end
	if f.montage ~= nil and f.montage ~= "" then
		local montage = list:addButton( "WATCH MONTAGE" )
		montage:setActionEventName( "bfr_watch_montage" )
		if first == nil then
			first = montage
		end
	end
	if first ~= nil then
		first:processEvent( {
			name = "gain_focus"
		} )
	end
	-- (Played a moment later, outside the button press, as the test that proved it was: Theater mode
	-- first, then the film; demo_play alone, outside Theater mode, fails.)
	popup:registerEventHandler( "bfr_watch", function ( self, event )
		self.bfrPlay = f.film
		self:addElement( LUI.UITimer.new( 1, "bfr_watch_now", true ) )
	end )
	popup:registerEventHandler( "bfr_watch_montage", function ( self, event )
		self.bfrPlay = f.montage
		self:addElement( LUI.UITimer.new( 1, "bfr_watch_now", true ) )
	end )
	popup:registerEventHandler( "bfr_watch_now", function ( self, event )
		local play = self.bfrPlay or ""
		if string.match( play, "^bfr_wr_[%w_]+$" ) == nil and string.match( play, "^bfr_my_[%w_]+$" ) == nil and string.match( play, "^bfr_wrm_[%w_]+$" ) == nil then
			return
		end
		-- Where to come back to when the film's over (CoD.BFR.WatchReturn): the page it was picked on. In
		-- dvars, as the menus start afresh after a film.
		local from = "board"
		if CoD.BFR.boardMine == true then
			from = "mine"
		end
		Engine.SetDvar( "bfr_watch_back", from )
		Engine.SetDvar( "bfr_watch_map", CoD.BFR.boardMap or 1 )
		Engine.SetDvar( "bfr_watch_page", CoD.BFR.myPage or 1 )
		Engine.SetDvar( "bfr_watch_first", CoD.BFR.boardFirst or 1 )
		CoD.BFR.watchStarted = true
		CoD.SwitchToTheaterLobby( controller )
		Engine.SetDvar( "cg_drawFriendlyNames", 0 )
		CoD.BFR.FilmSpeedReset( controller )
		Engine.SetDvar( "bfr_play_film", play )
		Engine.Exec( 0, "demo_play " .. play .. "\n" )
	end )
	Engine.PlaySound( "cac_loadout_edit_sel" )
	return popup
end

-- My Records: your own best game in each room, zone and player count, with its film. The records helper
-- keeps them (bfrmyrecordsdata.lua in the mod's ui\t6 folder, newest first) and puts each film in the
-- demos folder; this lists them in two sections, the ones that are the world record right now and your
-- other personal bests. Up / down or the mouse picks one with a film, A / Enter / a click watches it
-- (the Leaderboards' Watch box). LB / RB or left / right turn the page when there's more than one.
CoD.BFR.LoadMyRecords = function ()
	CoD.BFRMyRecordsData = nil
	if package ~= nil and package.loaded ~= nil then
		package.loaded["T6.BFRMyRecordsData"] = nil
		-- (The game keeps loaded files under their names in small letters: that one is cleared too.)
		package.loaded["t6.bfrmyrecordsdata"] = nil
	end
	pcall( require, "T6.BFRMyRecordsData" )
	if CoD.BFRMyRecordsData ~= nil and CoD.BFRMyRecordsData.records ~= nil then
		CoD.BFR.ownMyRecords = CoD.BFRMyRecordsData.records
	end
	local ok, merged = pcall( CoD.BFR.WithBoardRecords, CoD.BFR.ownMyRecords or {} )
	if ok and merged ~= nil then
		CoD.BFR.lastMyRecords = merged
	else
		CoD.BFR.lastMyRecords = CoD.BFR.ownMyRecords
	end
	return CoD.BFR.lastMyRecords or {}
end

-- Your own games (the helper's list: only games this PC hosted reach it, as the room's script runs on
-- the host), with every world record on the board that has your name on it and isn't in that list
-- already: a co-op record set in a friend's game. Those come with the board's film and no date.
CoD.BFR.WithBoardRecords = function ( own )
	local list = {}
	for i = 1, #own, 1 do
		table.insert( list, own[i] )
	end
	local board = CoD.BFRRecordsData or CoD.BFR.lastRecords
	local me = UIExpression.GetSelfGamertag( UIExpression.GetPrimaryController() )
	if board == nil or board.rooms == nil or me == nil or me == "" then
		return list
	end
	for r = 1, #board.rooms, 1 do
		local room = board.rooms[r]
		for z = 1, #room.rows, 1 do
			local row = room.rows[z]
			for p = 1, #row.cells, 1 do
				local cell = row.cells[p]
				if cell ~= false and cell ~= nil and cell.round ~= nil and cell.names ~= nil and CoD.BFR.NameIn( me, cell.names ) then
					local have = false
					for i = 1, #own, 1 do
						if own[i].room == room.id and own[i].zone == row.zone and own[i].players == p and cell.round <= own[i].round then
							have = true
						end
					end
					if not have then
						table.insert( list, { room = room.id, name = room.name, zone = row.zone, players = p, round = cell.round, names = cell.names, date = "", wr = true, film = cell.film } )
					end
				end
			end
		end
	end
	return list
end

-- Whether a name is one of a record's names ("Lskiaa, Bledder").
CoD.BFR.NameIn = function ( name, names )
	for part in string.gmatch( names, "[^,/|]+" ) do
		if string.gsub( part, "^%s*(.-)%s*$", "%1" ) == name then
			return true
		end
	end
	return false
end

-- (Only the test hook opens Leaderboards straight on My Records; in the menu it's Triangle / Y there.)
CoD.BFR.OpenMyRecords = function ( menu, event )
	CoD.BFR.LoadRecords()
	CoD.BFR.LoadMyRecords()
	CoD.BFR.boardMine = true
	CoD.BFR.myPage = CoD.BFR.myPageNext or 1
	CoD.BFR.myPageNext = nil
	menu:openMenu( "BFRLeaderboard", event.controller )
	menu:close()
end

CoD.BFR.My = {
	rows = 8,
	playersLeft = 330,
	roundLeft = 560,
	dateLeft = 720,
	filmLeft = 890
}

-- My Records' player count: 0 = all, 1-4. Back to page 1, redrawn a moment later (outside the press).
CoD.BFR.SetMyPlayers = function ( menu, players )
	if CoD.BFR.myPlayers == players then
		return
	end
	CoD.BFR.myPlayers = players
	CoD.BFR.myPage = 1
	menu.bfrNextPage = 1
	Engine.PlaySound( "cac_grid_nav" )
	menu:addElement( LUI.UITimer.new( 1, "bfr_board_redraw", true ) )
end

CoD.BFR.AddPlayerTabs = function ( menu, page, top, only, set, right )
	local b = CoD.BFR.Board
	local normal = CoD.textSize.Default
	local names = { "ALL", "1P", "2P", "3P", "4P" }
	local width = 64
	set = set or CoD.BFR.SetMyPlayers
	-- (Clear of Plutonium's version text in the screen's top right corner.)
	local left0 = (right or (b.right - 150)) - #names * width
	for k = 1, #names, 1 do
		local left = left0 + (k - 1) * width
		local on = (k - 1) == only
		local colour = CoD.BFR.Grey
		if on then
			colour = nil
		end
		CoD.BFR.AddText( page, names[k], left, left + width, top, CoD.fonts.Default, normal, colour, LUI.Alignment.Center )
		if on then
			local line = LUI.UIImage.new()
			line:setLeftRight( true, false, left + 10, left + width - 10 )
			line:setTopBottom( true, false, top + normal + 3, top + normal + 6 )
			line:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			page:addElement( line )
		end
		local spot = LUI.UIElement.new()
		spot:setLeftRight( true, false, left, left + width )
		spot:setTopBottom( true, false, top - 4, top + normal + 8 )
		spot:setHandleMouse( true )
		-- (Takes the press too: the game sends the release only to what took the press.)
		spot:registerEventHandler( "leftmousedown", function ( self, event )
			return true
		end )
		spot:registerEventHandler( "leftmouseup", function ( self, event )
			if event.inside then
				set( menu, k - 1 )
			end
			return true
		end )
		page:addElement( spot )
	end
end

-- The Players tab's player count: 0 = all, 1-4. Redrawn a moment later (outside the press).
CoD.BFR.SetTopPlayers = function ( menu, players )
	if CoD.BFR.topPlayers == players then
		return
	end
	CoD.BFR.topPlayers = players
	Engine.PlaySound( "cac_grid_nav" )
	menu:addElement( LUI.UITimer.new( 1, "bfr_board_redraw", true ) )
end

-- Everyone on the world records: how many each holds (a co-op record counts for each of its players),
-- by player count, and their highest round. only (0 = all, 1-4): the records counted for the ranking,
-- and the highest round of all of them. Most records first; a tie goes to the higher round.
CoD.BFR.TopPlayers = function ( only )
	local data = CoD.BFRRecordsData or CoD.BFR.lastRecords
	local byName = {}
	local list = {}
	local highest = nil
	if data == nil or data.rooms == nil then
		return list, highest
	end
	for i = 1, #data.rooms, 1 do
		local room = data.rooms[i]
		local rows = room.rows or {}
		for r = 1, #rows, 1 do
			local row = rows[r]
			for p = 1, 4, 1 do
				local cell = row.cells and row.cells[p]
				if type( cell ) == "table" and cell.round ~= nil and type( cell.names ) == "string" and cell.names ~= "" then
					local rec = {
						round = cell.round,
						room = room.name,
						zone = row.zone,
						players = p,
						names = cell.names
					}
					local counted = only == 0 or only == p
					if counted and (highest == nil or highest.round < rec.round) then
						highest = rec
					end
					for name in string.gmatch( cell.names, "[^,]+" ) do
						name = string.gsub( name, "^%s+", "" )
						name = string.gsub( name, "%s+$", "" )
						if name ~= "" then
							local who = byName[name]
							if who == nil then
								who = { name = name, count = 0, by = { 0, 0, 0, 0 } }
								byName[name] = who
								table.insert( list, who )
							end
							who.by[p] = who.by[p] + 1
							if counted then
								who.count = who.count + 1
								if who.best == nil or who.best.round < rec.round then
									who.best = rec
								end
							end
						end
					end
				end
			end
		end
	end
	local ranked = {}
	for i = 1, #list, 1 do
		if list[i].count > 0 then
			table.insert( ranked, list[i] )
		end
	end
	table.sort( ranked, function ( a, b )
		if a.count ~= b.count then
			return a.count > b.count
		elseif a.best.round ~= b.best.round then
			return a.best.round > b.best.round
		end
		return string.lower( a.name ) < string.lower( b.name )
	end )
	return ranked, highest
end

-- "Shaft, Default, 2P"
CoD.BFR.RecordWhere = function ( rec )
	return (rec.room or "") .. ", " .. (rec.zone or "") .. ", " .. rec.players .. "P"
end

-- The Players tab: the top 10 by world records held (ALL or one player count: X / Square, P or a click),
-- each with their records by player count and their highest round, then the highest round of all.
-- (v1.19: 10, not 5 (the user). One line a row so ten fit: the highest round and where, side by side.)
CoD.BFR.TopShown = 10
CoD.BFR.ShowTopPlayers = function ( menu, page, top )
	local g = CoD.BFR.Grid
	local width = g.width
	local text = CoD.BFR.AddText
	local fit = CoD.BFR.FitText
	local small = CoD.textSize.ExtraSmall
	local normal = CoD.textSize.Default
	local centre = LUI.Alignment.Center
	local only = CoD.BFR.topPlayers or 0
	local ranked, highest = CoD.BFR.TopPlayers( only )
	local edge = width - g.labelLeft

	text( page, "MOST WORLD RECORDS", g.labelLeft, width, top + 4, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	CoD.BFR.AddPlayerTabs( menu, page, top, only, CoD.BFR.SetTopPlayers, edge )
	top = top + normal + 18

	-- Columns: rank, player, records, 1P-4P, highest round.
	local rankL, rankR = g.labelLeft, 70
	local nameL, nameR = 80, 360
	local countL, countR = 360, 480
	local pL = { 480, 560, 640, 720, 800 }
	local bestL, bestR = 800, edge
	text( page, "#", rankL, rankR, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	text( page, "PLAYER", nameL, nameR, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	text( page, "RECORDS", countL, countR, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	for p = 1, 4, 1 do
		local colour = CoD.BFR.Grey
		if p == only then
			colour = CoD.BOIIOrange
		end
		text( page, p .. "P", pL[p], pL[p + 1], top, CoD.fonts.ExtraSmall, small, colour, centre )
	end
	text( page, "HIGHEST ROUND", bestL, bestR, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	top = top + small + 6

	local rowHeight = normal + 8
	local shown = math.min( #ranked, CoD.BFR.TopShown )
	if shown == 0 then
		text( page, "No records yet.", 0, width, top + 20, CoD.fonts.Default, normal, CoD.BFR.Grey, centre )
		top = top + 20 + normal
	end
	for i = 1, shown, 1 do
		local who = ranked[i]
		local bar = LUI.UIImage.new()
		bar:setLeftRight( true, false, 0, width )
		bar:setTopBottom( true, false, top, top + rowHeight - 2 )
		bar:setRGB( 0, 0, 0 )
		if i % 2 == 1 then
			bar:setAlpha( 0.55 )
		else
			bar:setAlpha( 0.3 )
		end
		page:addElement( bar )
		-- (First place stands out, as a room's Default row does.)
		if i == 1 then
			local tint = LUI.UIImage.new()
			tint:setLeftRight( true, false, 0, width )
			tint:setTopBottom( true, false, top, top + rowHeight - 2 )
			tint:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			tint:setAlpha( 0.16 )
			page:addElement( tint )
			local stripe = LUI.UIImage.new()
			stripe:setLeftRight( true, false, 0, 4 )
			stripe:setTopBottom( true, false, top, top + rowHeight - 2 )
			stripe:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			page:addElement( stripe )
		end
		local mid = top + (rowHeight - normal) / 2
		text( page, tostring( i ), rankL, rankR, mid, CoD.fonts.Default, normal, CoD.BOIIOrange, centre )
		fit( page, who.name, nameL, nameR, mid, CoD.fonts.Default, normal )
		text( page, tostring( who.count ), countL, countR, mid, CoD.fonts.Default, normal, nil, centre )
		for p = 1, 4, 1 do
			local n = who.by[p]
			local words = tostring( n )
			local colour = nil
			if n == 0 then
				words = "-"
				colour = CoD.BFR.Grey
			elseif only ~= 0 and p ~= only then
				colour = CoD.BFR.Grey
			end
			text( page, words, pL[p], pL[p + 1], mid, CoD.fonts.Default, normal, colour, centre )
		end
		text( page, "Round " .. who.best.round, bestL, bestL + 120, mid, CoD.fonts.Default, normal, nil, centre )
		fit( page, CoD.BFR.RecordWhere( who.best ), bestL + 120, bestR, mid + math.floor( (normal - small) / 2 ), CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
		top = top + rowHeight
	end

	-- The highest round of all (in the player count picked), and who set it.
	if highest ~= nil then
		top = top + 6
		local tall = normal + small + 16
		local bar = LUI.UIImage.new()
		bar:setLeftRight( true, false, 0, width )
		bar:setTopBottom( true, false, top, top + tall )
		bar:setRGB( 0, 0, 0 )
		bar:setAlpha( 0.55 )
		page:addElement( bar )
		local stripe = LUI.UIImage.new()
		stripe:setLeftRight( true, false, 0, 4 )
		stripe:setTopBottom( true, false, top, top + tall )
		stripe:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
		page:addElement( stripe )
		text( page, "HIGHEST ROUND", g.labelLeft + 6, nameR, top + 8, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
		text( page, "Round " .. highest.round, g.labelLeft + 6, nameR, top + 8 + small, CoD.fonts.Default, normal, CoD.BOIIOrange )
		fit( page, highest.names, 260, edge, top + 8, CoD.fonts.Default, normal )
		text( page, CoD.BFR.RecordWhere( highest ), 260, edge, top + 8 + normal, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
		top = top + tall
	end

	if CoD.BFRRecordsData ~= nil and CoD.BFRRecordsData.updated ~= nil then
		text( page, "Updated " .. CoD.BFRRecordsData.updated, g.labelLeft, width, top + 10, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	end
	text( page, "LB / RB or click a map: change map", 0, edge, top + 10, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, LUI.Alignment.Right )
end

-- (My Records has no menu of its own any more: it's drawn in the Leaderboards menu, CoD.BFR.DrawBoard.)
CoD.BFR.ShowMyRecords = function ( menu, index )
	local m = CoD.BFR.My
	local b = CoD.BFR.Board
	local all = CoD.BFR.lastMyRecords or {}

	-- World records first, then the other personal bests (each newest first, as the helper wrote them).
	-- Only one player count when one is picked (CoD.BFR.myPlayers: 0 = all).
	local only = CoD.BFR.myPlayers or 0
	local list = {}
	for pass = 1, 2, 1 do
		for i = 1, #all, 1 do
			if (all[i].wr == true) == (pass == 1) and (only == 0 or (all[i].players or 1) == only) then
				table.insert( list, all[i] )
			end
		end
	end

	-- (It scrolls: index is the first row showing, from 1 to the last full window.)
	local most = math.max( 1, #list - m.rows + 1 )
	index = math.max( 1, math.min( index, most ) )
	if CoD.BFR.myPage ~= index then
		Engine.PlaySound( "cac_grid_nav" )
	end
	CoD.BFR.myPage = index
	menu.bfrPages = most
	menu.bfrMyCount = #list

	if menu.page ~= nil then
		menu.page:close()
	end
	-- (Centred on the menu, as the world records are.)
	local page = LUI.UIElement.new()
	page:setLeftRight( false, false, -b.right / 2, b.right / 2 )
	page:setTopBottom( true, true, 0, 0 )
	menu:addElement( page )
	menu.page = page

	local text = CoD.BFR.AddText
	local small = CoD.textSize.ExtraSmall
	local normal = CoD.textSize.Default
	local centre = LUI.Alignment.Center
	local top = CoD.textSize.Big + 12
	menu.bfrFilms = {}
	menu.bfrFilmToggle = nil
	menu.bfrFilmPick = 0
	menu.bfrFilmHighlight = nil

	-- ALL / 1P / 2P / 3P / 4P, on the title's line at the right: the one showing in white with an orange line.
	if #all > 0 then
		CoD.BFR.AddPlayerTabs( menu, page, CoD.textSize.Big - normal - 4, only )
	end

	if #list == 0 and #all > 0 then
		text( page, "No " .. only .. "-player records yet.", 0, b.right, top + 10, CoD.fonts.Default, normal )
		return
	end

	if #list == 0 then
		text( page, "No records yet.", 0, b.right, top + 10, CoD.fonts.Default, normal )
		text( page, "Play a room on its default settings. Your best game in each room, zone and player", 0, b.right, top + 10 + normal + 8, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
		text( page, "count is kept here with its film. (The records helper has to be running.)", 0, b.right, top + 10 + normal + 8 + small + 2, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
		return
	end

	-- Column headings.
	text( page, "ROOM", 0, m.playersLeft, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
	text( page, "PLAYERS", m.playersLeft, m.roundLeft, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	text( page, "ROUND", m.roundLeft, m.dateLeft, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	text( page, "DATE", m.dateLeft, m.filmLeft, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	text( page, "FILM", m.filmLeft, b.right, top, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
	top = top + small + 6

	local rowHeight = normal + small + 10
	local films = {}
	local section = nil
	local first = index
	local last = math.min( #list, first + m.rows - 1 )
	for i = first, last, 1 do
		local r = list[i]

		-- Its section's heading, above the first row of each kind on the page.
		local kind = "PERSONAL BESTS"
		if r.wr == true then
			kind = "WORLD RECORDS"
		end
		if kind ~= section then
			section = kind
			if i ~= first then
				top = top + 8
			end
			text( page, kind, 0, b.right, top, CoD.fonts.Default, normal, CoD.BOIIOrange )
			top = top + normal + 6
		end

		local bar = LUI.UIImage.new()
		bar:setLeftRight( true, false, -8, b.right + 8 )
		bar:setTopBottom( true, false, top, top + rowHeight - 2 )
		bar:setRGB( 0, 0, 0 )
		if (i - first) % 2 == 0 then
			bar:setAlpha( 0.55 )
		else
			bar:setAlpha( 0.3 )
		end
		page:addElement( bar )

		local mid = top + (rowHeight - normal) / 2
		text( page, r.name or "", 0, m.playersLeft, top + 4, CoD.fonts.Default, normal )
		text( page, string.upper( r.zone or "" ), 0, m.playersLeft, top + 4 + normal, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey )
		if (r.players or 1) > 1 then
			text( page, CoD.BFR.PlayersName( r.players ), m.playersLeft, m.roundLeft, top + 4, CoD.fonts.Default, normal, nil, centre )
			text( page, r.names or "", m.playersLeft, m.roundLeft, top + 4 + normal, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
		else
			text( page, CoD.BFR.PlayersName( 1 ), m.playersLeft, m.roundLeft, mid, CoD.fonts.Default, normal, nil, centre )
		end
		local roundText = text( page, "Round " .. (r.round or 0), m.roundLeft, m.dateLeft, mid, CoD.fonts.Default, normal, nil, centre )
		text( page, r.date or "", m.dateLeft, m.filmLeft, mid, CoD.fonts.Default, normal, CoD.BFR.Grey, centre )

		if r.film ~= nil and r.film ~= "" then
			-- (The play button, as in the Watch box: an orange rounded box with a white triangle.)
			local boxH = normal
			local boxW = math.floor( boxH * 1.5 )
			local boxLeft = (m.filmLeft + b.right - boxW) / 2
			local box = LUI.UIImage.new()
			box:setLeftRight( true, false, boxLeft, boxLeft + boxW )
			box:setTopBottom( true, false, mid, mid + boxH )
			box:setImage( RegisterMaterial( "bfr_play_box" ) )
			box:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
			page:addElement( box )
			local tri = math.floor( boxH * 0.8 )
			local play = LUI.UIImage.new()
			play:setLeftRight( true, false, boxLeft + (boxW - tri) / 2, boxLeft + (boxW - tri) / 2 + tri )
			play:setTopBottom( true, false, mid + (boxH - tri) / 2, mid + (boxH - tri) / 2 + tri )
			play:setImage( RegisterMaterial( "bfr_play" ) )
			page:addElement( play )
			table.insert( films, {
				left = -10,
				right = b.right + 10,
				top = top,
				bottom = top + rowHeight - 2,
				film = r.film,
				room = r.name or "",
				zone = r.zone or "",
				players = r.players or 1,
				round = r.round or 0,
				names = r.names or "",
				roundText = roundText
			} )
		else
			text( page, "No film", m.filmLeft, b.right, mid, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, centre )
		end
		top = top + rowHeight
	end

	-- (More than fit: which ones are showing, and how to scroll. A thin bar at the right shows where.)
	if #list > m.rows then
		text( page, first .. "-" .. last .. " of " .. #list .. "    Up / down or LB / RB: scroll", 0, b.right, top + 10, CoD.fonts.ExtraSmall, small, CoD.BFR.Grey, LUI.Alignment.Right )
		local listTop = CoD.textSize.Big + 12 + small + 6
		local listH = top - listTop
		local track = LUI.UIImage.new()
		track:setLeftRight( true, false, b.right + 12, b.right + 15 )
		track:setTopBottom( true, false, listTop, top )
		track:setRGB( 1, 1, 1 )
		track:setAlpha( 0.12 )
		page:addElement( track )
		local thumbH = math.max( 20, listH * m.rows / #list )
		local thumbTop = listTop + (listH - thumbH) * (first - 1) / math.max( 1, #list - m.rows )
		local thumb = LUI.UIImage.new()
		thumb:setLeftRight( true, false, b.right + 12, b.right + 15 )
		thumb:setTopBottom( true, false, thumbTop, thumbTop + thumbH )
		thumb:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
		page:addElement( thumb )
	end

	menu.bfrFilms = films
	if #films > 0 then
		text( page, "Pick a record to watch it", 0, b.right, top + 10, CoD.fonts.ExtraSmall, small, CoD.BOIIOrange )
		local pick = LUI.UIImage.new()
		pick:setLeftRight( true, false, 0, 0 )
		pick:setTopBottom( true, false, 0, 0 )
		pick:setRGB( CoD.BOIIOrange.r, CoD.BOIIOrange.g, CoD.BOIIOrange.b )
		pick:setAlpha( 0 )
		page:addElement( pick )
		menu.bfrFilmHighlight = pick
		for i = 1, #films, 1 do
			local f = films[i]
			local spot = LUI.UIElement.new()
			spot:setLeftRight( true, false, f.left, f.right )
			spot:setTopBottom( true, false, f.top, f.bottom )
			spot:setHandleMouse( true )
			spot:registerEventHandler( "mouseenter", function ( self, event )
				CoD.BFR.PickFilm( menu, i )
			end )
			spot:registerEventHandler( "leftmousedown", function ( self, event )
				return true
			end )
			spot:registerEventHandler( "leftmouseup", function ( self, event )
				if event.inside then
					CoD.BFR.PickFilm( menu, i )
					CoD.BFR.AskWatch( menu, event.controller or menu.m_ownerController )
				end
				return true
			end )
			page:addElement( spot )
		end
		-- (After a scroll the pick stays at the edge it scrolled from; on a controller the first one is
		-- picked straight away.)
		local keep = menu.bfrScrollPick
		menu.bfrScrollPick = nil
		if keep == "last" then
			CoD.BFR.PickFilm( menu, #films )
		elseif keep == "first" or CoD.useController then
			CoD.BFR.PickFilm( menu, 1 )
		end
	end
end

-- CLIPS, in a file of its own.
pcall( require, "T6.BFRClips" )

-- This file loads before the game's lobby menus do, so they're wrapped as they're defined: coming back
-- from a game opens one straight away, without going through the room lists. (The watch comes off for
-- the moment of each new menu, as the game's Lua has no rawset.)
CoD.BFR.WrapLobbyMenus()
if getmetatable( LUI.createMenu ) == nil then
	local watch = {}
	watch.__newindex = function ( menus, name, create )
		setmetatable( menus, nil )
		menus[name] = create
		CoD.BFR.WrapLobbyMenus()
		local waiting = not CoD.BFR.WrappedLobbyMenus.TheaterLobby
		for i = 1, #CoD.BFR.LobbyMenuNames, 1 do
			if not CoD.BFR.WrappedLobbyMenus[CoD.BFR.LobbyMenuNames[i]] then
				waiting = true
			end
		end
		if waiting then
			setmetatable( menus, watch )
		end
	end
	setmetatable( LUI.createMenu, watch )
end
