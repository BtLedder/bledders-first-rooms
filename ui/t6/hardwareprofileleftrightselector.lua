-- The stock selector (decompiled), with BFR's change marked in DisableSelector.
require( "T6.LeftRightSelector" )

CoD.HardwareProfileLeftRightSelector = {}
CoD.HardwareProfileLeftRightSelector.ChangeSFX = "cac_grid_nav"
CoD.HardwareProfileLeftRightSelector.SelectionChanged = function ( f1_arg0 )
	Engine.SetHardwareProfileValue( f1_arg0.parentSelectorButton.m_profileVarName, f1_arg0.value )
end

-- BFR: the sound device. The game lists its devices with Windows' default (when the game started) first,
-- but opens them in Windows' own order: the second name in its list opens Windows' second device. So
-- unless the default is Windows' first device, the labels are swapped (tested with two devices).
-- BFR_records_helper.ps1 writes Windows' order to T6.BFRSoundData, so each label here can set the name
-- that really opens that device. Without that file, or if it doesn't match the game's list, nothing changes.
CoD.HardwareProfileLeftRightSelector.SoundDeviceValue = function ( name )
	CoD.BFRSoundData = nil
	if package ~= nil and package.loaded ~= nil then
		package.loaded["T6.BFRSoundData"] = nil
	end
	pcall( require, "T6.BFRSoundData" )
	local data = CoD.BFRSoundData
	if data == nil or data.devices == nil then
		return name
	end
	local game = Dvar.sd_xa2_device_name:getDomainEnumStrings()
	if #game ~= #data.devices then
		return name
	end
	for i = 1, #data.devices, 1 do
		if data.devices[i] == name then
			return game[i]
		end
	end
	return name
end

CoD.HardwareProfileLeftRightSelector.AddChoice = function ( f2_arg0, f2_arg1, f2_arg2, f2_arg3, f2_arg4 )
	if f2_arg0.m_profileVarName == "sd_xa2_device_name" then
		f2_arg2 = CoD.HardwareProfileLeftRightSelector.SoundDeviceValue( f2_arg2 )
	end
	local f2_local0 = nil
	if f2_arg4 ~= nil then
		f2_local0 = f2_arg4
	else
		f2_local0 = CoD.HardwareProfileLeftRightSelector.SelectionChanged
	end
	CoD.LeftRightSelector.AddChoice( f2_arg0, f2_arg1, f2_local0, {
		parentSelectorButton = f2_arg0,
		value = f2_arg2,
		extraParams = f2_arg3
	} )
end

CoD.HardwareProfileLeftRightSelector.GetCurrentValue = function ( f3_arg0 )
	return Engine.GetHardwareProfileValueAsString( f3_arg0.m_profileVarName )
end

CoD.HardwareProfileLeftRightSelector.EnableSelector = function ( f4_arg0, f4_arg1 )
	f4_arg0:enableCycling()
	if f4_arg0.leftArrow ~= nil then
		f4_arg0.leftArrow:animateToState( "default", 0 )
	end
	if f4_arg0.rightArrow ~= nil then
		f4_arg0.rightArrow:animateToState( "default", 0 )
	end
	f4_arg0:enable()
end

CoD.HardwareProfileLeftRightSelector.DisableSelector = function ( f5_arg0, f5_arg1 )
	-- BFR: the sound device can be switched during a match (snd_restart works there), so the Settings
	-- menu's greying it out then doesn't take, unless there's only the one device.
	if f5_arg0.m_profileVarName == "sd_xa2_device_name" and 1 < Dvar.sd_xa2_num_devices:get() then
		return
	end
	f5_arg0:disableCycling()
	if f5_arg0.leftArrow ~= nil then
		f5_arg0.leftArrow:animateToState( "disabled", 0 )
	end
	if f5_arg0.rightArrow ~= nil then
		f5_arg0.rightArrow:animateToState( "disabled", 0 )
	end
	f5_arg0:disable()
end

CoD.HardwareProfileLeftRightSelector.new = function ( f6_arg0, f6_arg1, f6_arg2, f6_arg3, f6_arg4 )
	if not f6_arg4 then
		f6_arg4 = CoD.HardwareProfileLeftRightSelector.ChangeSFX
	end
	local f6_local0 = CoD.LeftRightSelector.new( f6_arg0, Engine.GetHardwareProfileValueAsString( f6_arg1 ), f6_arg2, f6_arg3, f6_arg4 )
	f6_local0.m_profileVarName = f6_arg1
	f6_local0.addChoice = CoD.HardwareProfileLeftRightSelector.AddChoice
	f6_local0.getCurrentValue = CoD.HardwareProfileLeftRightSelector.GetCurrentValue
	f6_local0.enableSelector = CoD.HardwareProfileLeftRightSelector.EnableSelector
	f6_local0.disableSelector = CoD.HardwareProfileLeftRightSelector.DisableSelector
	f6_local0:registerEventHandler( "refresh_choice", CoD.LeftRightSelector.RefreshChoice )
	return f6_local0
end

-- BFR: this file is one of the mod's that the game loads in a match and in a film (the main menu's isn't),
-- so it brings in the film timeline (bfrfilmseek.lua). (pcall: without it, everything else still works.)
pcall( require, "T6.BFRFilmSeek" )

