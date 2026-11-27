@echo off
setlocal
title Bledder's First Rooms - installer

rem Installs the zm_bfr mod into Plutonium's Black Ops 2 mods folder, with the records helper, the
rem BFR Leaderboards shortcut and the BFR Zombies (LAN) shortcut. The mod's files are in the "BFR files"
rem folder next to this. An older install (the menu as a loose BFR_v*.gsc, its textures and Look files in
rem the game's own folders) is taken out, and its saved files are copied into the mod.

set "HERE=%~dp0"
set "SRC=%~dp0BFR files\"
set "T6=%LOCALAPPDATA%\Plutonium\storage\t6"
set "MOD=%T6%\mods\zm_bfr"
set "OLD=%T6%\BFR old versions"
set "HELPER=%T6%\BFR records helper"
set "STARTUP=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\BFR records helper.lnk"

if not exist "%SRC%zm_bfr\mod.ff" goto :nofiles
if not exist "%SRC%zm_bfr\mod.iwd" goto :nofiles
if not exist "%T6%\" goto :nopluto

rem Plutonium writes its settings file when the game closes, which would undo the setting below, and
rem it can't replace a mod the game has loaded.
tasklist /fi "imagename eq plutonium-bootstrapper-win32.exe" 2>nul | findstr /i "plutonium-bootstrapper" >nul && goto :running

echo.
echo  Installing Bledder's First Rooms...
echo.

rem The mod.
if not exist "%MOD%\" mkdir "%MOD%"
copy /Y "%SRC%zm_bfr\mod.ff" "%MOD%\" >nul || goto :copyfail
copy /Y "%SRC%zm_bfr\mod.iwd" "%MOD%\" >nul || goto :copyfail
copy /Y "%SRC%zm_bfr\mod.json" "%MOD%\" >nul || goto :copyfail
rem The CIA and CDC outfits' textures (Graphics > Character): kept beside the mod, and put in the game's
rem images folder only where there's no file of that name, so your own custom outfits always win.
set "OUTFITS=already there"
if exist "%SRC%zm_bfr\bfr_char_images\" (
  if not exist "%MOD%\bfr_char_images\" mkdir "%MOD%\bfr_char_images"
  copy /Y "%SRC%zm_bfr\bfr_char_images\*.iwi" "%MOD%\bfr_char_images\" >nul || goto :copyfail
  if not exist "%T6%\images\" mkdir "%T6%\images"
  for %%F in ("%SRC%zm_bfr\bfr_char_images\*.iwi") do (
    if not exist "%T6%\images\%%~nxF" (
      copy /Y "%%~fF" "%T6%\images\" >nul
      set "OUTFITS=added (yours kept)"
    )
  )
)
rem (The LAN shortcut's launcher: it finds your name by itself, see below.)
copy /Y "%SRC%bfr_lan.ps1" "%MOD%\" >nul || goto :copyfail
rem An update downloaded in the game that hasn't gone in yet: this install takes its place.
if exist "%T6%\BFR update\" rmdir /s /q "%T6%\BFR update"

rem The key binds file (which button opens the BFR menu): only if there isn't one, so your own changes
rem stay when you install a new version.
set "KEYS=already there (kept as you set it)"
if not exist "%MOD%\bfr_keybinds.cfg" (
  copy /Y "%SRC%bfr_keybinds.cfg" "%MOD%\" >nul || goto :copyfail
  set "KEYS=added"
)

rem An older install, as a loose script: moved to "BFR old versions" (as the mod it would run twice).
set "UPGRADED=no"
for %%F in ("%T6%\scripts\zm\BFR_v*.gsc" "%T6%\scripts\zm\BFR_records.gsc") do (
  if exist "%%~fF" (
    if not exist "%OLD%\" mkdir "%OLD%"
    move /Y "%%~fF" "%OLD%\" >nul && set "UPGRADED=yes"
  )
)

rem Its textures and Look files, which changed those textures in every game: they're in the mod now,
rem so they only apply while it's loaded.
for %%I in ("~-gp_glo_corrugated_metal_holes_c.iwi" "~-grus_window_glass_wired_c.iwi" "~-gglobal_window_glass_reinforced_c.iwi" "~-gglobal_window_glass_c.iwi" "loadscreen_transit_classic.iwi") do (
  if exist "%T6%\images\%%~I" del "%T6%\images\%%~I"
)
if exist "%T6%\images\~sprites_flare_mp_red-r&sprit~a14528f4.iwi" del "%T6%\images\~sprites_flare_mp_red-r&sprit~a14528f4.iwi"
if exist "%T6%\raw\vision\bfr_*.vision" del /q "%T6%\raw\vision\bfr_*.vision"

rem Its saved files (personal bests, splits, menu settings): under the mod the game keeps them in
rem mods\zm_bfr\scriptdata, so they're copied there. Only files the mod doesn't have yet; the originals
rem stay where they were.
set "SAVES=none to bring over"
for %%D in (firstrooms b2fr candy cdstreet cellblock corridor diner driveway garage shaft topbarn yellowhouse) do (
  if exist "%T6%\raw\scriptdata\%%D\" (
    robocopy "%T6%\raw\scriptdata\%%D" "%MOD%\scriptdata\%%D" /E /XC /XN /XO /XF wr_request.txt wr_reply.txt wr_helper_log.txt /NFL /NDL /NJH /NJS /NP >nul
    set "SAVES=copied into the mod"
  )
)

rem World records: the mod can't reach the internet, so the records helper (a small PowerShell
rem script) sends runs to the records sheet and brings the record back, through files in the mod's
rem scriptdata\firstrooms. It needs to be running while you play, so it starts with Windows.
set "RECORDS=off (not in this package)"
if not exist "%SRC%records\BFR_records_helper.ps1" goto :records_done
if not exist "%HELPER%\" mkdir "%HELPER%"
rem (A running helper is stopped first, so the new one takes over.)
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='powershell.exe'\" | Where-Object { $_.CommandLine -like ('*' + $env:HELPER + '*') } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }" >nul 2>&1
copy /Y "%SRC%records\BFR_records_helper.ps1" "%HELPER%\" >nul || goto :copyfail
rem (ffmpeg's downloader, for RENDER VIDEO's MP4s: the helper runs it when you say yes in the game.)
if exist "%SRC%get_ffmpeg.ps1" copy /Y "%SRC%get_ffmpeg.ps1" "%HELPER%\" >nul
set "RUNHELPER=-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%HELPER%\BFR_records_helper.ps1""
powershell -NoProfile -Command "$s = (New-Object -ComObject WScript.Shell).CreateShortcut($env:STARTUP); $s.TargetPath = 'powershell.exe'; $s.Arguments = $env:RUNHELPER; $s.WindowStyle = 7; $s.Save()" || goto :copyfail
set "RECORDS=on, starts with Windows (it sleeps until Black Ops 2 is open)"
start "" powershell %RUNHELPER%

rem Is it really running? An antivirus or a locked-down PC can stop it, and then no record is sent:
rem said at the end, so it isn't found out a week later.
set "BLOCKED="
powershell -NoProfile -Command "Start-Sleep -Seconds 5; if (Get-CimInstance Win32_Process -Filter \"Name='powershell.exe'\" | Where-Object { $_.CommandLine -like ('*' + $env:HELPER + '*') }) { exit 0 } else { exit 1 }" >nul 2>&1
if errorlevel 1 set "BLOCKED=yes"
if defined BLOCKED set "RECORDS=NOT RUNNING - see below"

:records_done

rem The leaderboards page's shortcut goes on the desktop (Windows' own Desktop folder: it may be in
rem OneDrive). The old name for it, from earlier versions, is taken off.
for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "DESKTOP=%%D"
set "PAGE=not in this package"
if defined DESKTOP if exist "%DESKTOP%\BFR World Records.url" del "%DESKTOP%\BFR World Records.url"
if exist "%HERE%BFR Leaderboards.url" if defined DESKTOP (
  copy /Y "%HERE%BFR Leaderboards.url" "%DESKTOP%\" >nul && set "PAGE=on your desktop"
)

rem Let scripts save files (scr_allowFileIo "1" in the zombies settings file): the mod keeps your
rem records, splits and menu settings in its scriptdata folder, and without it they're lost when the
rem game closes. Any other line for it is taken out first.
set "CFG=%T6%\players\plutonium_zm.cfg"
set "FILEIO=already on"
findstr /i /c:"scr_allowFileIo \"1\"" "%CFG%" >nul 2>&1 && goto :fileio_done
set "FILEIO=turned on"
if not exist "%T6%\players\" mkdir "%T6%\players"
if exist "%CFG%" (
  findstr /i /v /c:"scr_allowFileIo" "%CFG%" > "%CFG%.bfr_tmp"
  move /Y "%CFG%.bfr_tmp" "%CFG%" >nul || goto :cfgfail
)
rem (A line break first: the file may not end with one.)
>>"%CFG%" echo.
>>"%CFG%" echo seta scr_allowFileIo "1"
:fileio_done

rem The LAN shortcut: plays without Plutonium's servers. It needs your game folder (from Plutonium's own
rem settings). Your name it finds by itself when you start it (bfr_lan.ps1): your Plutonium name if
rem you've played BFR through Plutonium before, otherwise it asks once.
set "LAN=made: on your desktop and in this folder"
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC%lan_shortcut.ps1" -Folder "%HERE:~0,-1%" >nul 2>&1
if errorlevel 3 (
  set "LAN=couldn't be saved"
) else if errorlevel 2 (
  set "LAN=skipped - start Black Ops 2 Zombies from Plutonium once, then run Install.bat again"
)

rem Clip videos: RENDER VIDEO in BFR TV saves a small MP4 with ffmpeg (a free video tool), or a bigger AVI
rem without it. Not asked here any more: the first time you render a clip without it, the game asks,
rem and the helper downloads it then (get_ffmpeg.ps1, copied in with the helper above).
set "VIDEO=MP4 (ffmpeg already there)"
if not exist "%T6%\BFR clips\ffmpeg.exe" set "VIDEO=asked the first time you render a clip"

rem Discord pings: a ping on Discord when someone beats one of your world records. Asked once (not again
rem once it's on: "Discord pings.bat" in this folder changes it or turns it off).
set "PINGS=off (Discord pings.bat in this folder turns them on)"
findstr /r /c:"^discord_id=[0-9]" "%HELPER%\settings.txt" >nul 2>&1 && set "PINGS=on (Discord pings.bat changes it)"
findstr /r /c:"^discord_id=[0-9]" "%HELPER%\settings.txt" >nul 2>&1 && goto :pings_done
if not exist "%SRC%discord_pings.ps1" goto :pings_done
rem (Your game name already on the records sheet's Discord tab with a user ID: on, and not asked.)
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC%discord_pings.ps1" -T6 "%T6%" -Check
if errorlevel 1 goto :pings_ask
set "PINGS=on (your name is on the records sheet)"
goto :pings_done
:pings_ask
echo.
echo  Discord pings: get a ping on Discord when someone beats one of your world records.
echo  You'll need your Discord user ID (it shows you how to copy it).
echo.
choice /c YN /m " Set up Discord pings now"
if errorlevel 2 goto :pings_done
powershell -NoProfile -ExecutionPolicy Bypass -File "%SRC%discord_pings.ps1" -T6 "%T6%"
if errorlevel 3 goto :pings_done
if errorlevel 1 goto :pings_done
set "PINGS=on (Discord pings.bat changes it)"
:pings_done

cls
echo.
echo  Bledder's First Rooms - installed to:
echo    %MOD%
echo.
echo    Older loose version taken out ........ %UPGRADED%
echo    Your bests, splits and settings ...... %SAVES%
echo    Saving records and splits ............ %FILEIO%
echo    World records helper ................. %RECORDS%
echo    BFR Leaderboards shortcut ............ %PAGE%
echo    BFR Zombies (LAN) shortcut ........... %LAN%
echo    Key binds file ....................... %KEYS%
echo    CIA / CDC outfit textures ............ %OUTFITS%
echo    Clip videos .......................... %VIDEO%
echo    Discord pings ........................ %PINGS%
if defined BLOCKED goto :blocked
echo.
echo  ===========================================================================
echo.
echo     ALL SET!   Bledder's First Rooms is installed and ready to play.
echo.
echo  ===========================================================================
echo.
echo     HOW TO PLAY - pick one:
echo.
echo       A) ONLINE: start Plutonium, launch Black Ops 2 Zombies,
echo          open MODS and load "Bledder's First Rooms".
echo.
echo       B) LAN, without Plutonium's servers: double-click
echo          "BFR Zombies (LAN)" on your desktop or in this folder.
echo.
echo     Then press PLAY and pick a room.
echo     In a game, the BFR menu opens with your Tactical Grenade button
echo     (or type .m in chat).
echo.
echo  ===========================================================================
echo.
pause
exit /b 0

:blocked
echo.
echo  ===========================================================================
echo.
echo     INSTALLED - but the records helper didn't start.
echo.
echo     Something on this PC stopped it, often an antivirus. The mod still works,
echo     but your records won't be sent until it's allowed. Allow this file in your
echo     antivirus, then run Install.bat again:
echo       %HELPER%\BFR_records_helper.ps1
echo.
echo  ===========================================================================
echo.
echo     HOW TO PLAY - pick one:
echo.
echo       A) ONLINE: start Plutonium, launch Black Ops 2 Zombies,
echo          open MODS and load "Bledder's First Rooms".
echo.
echo       B) LAN, without Plutonium's servers: double-click
echo          "BFR Zombies (LAN)" on your desktop or in this folder.
echo.
echo  ===========================================================================
echo.
pause
exit /b 0

:nofiles
echo Couldn't find the mod next to this installer (the "BFR files" folder).
echo Extract the whole zip to a folder first, then run Install.bat from there.
echo.
pause
exit /b 1

:nopluto
echo Couldn't find Plutonium's Black Ops 2 folder:
echo   %T6%
echo Install Plutonium and start Black Ops 2 Zombies once, then run this again.
echo.
pause
exit /b 1

:running
echo Plutonium is running. Close the game fully, then run this again.
echo (It can't replace a mod the game has loaded, and it saves its settings file on closing.)
echo.
pause
exit /b 1

:cfgfail
echo Couldn't change Plutonium's settings file:
echo   %CFG%
echo Close the game and anything that has that file open, and try again.
echo.
pause
exit /b 1

:copyfail
echo Copying failed. Close anything that has these files open and try again.
echo.
pause
exit /b 1
