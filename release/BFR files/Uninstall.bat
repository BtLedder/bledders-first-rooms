@echo off
setlocal
title Bledder's First Rooms - uninstaller

rem Takes out what install.bat put in: the zm_bfr mod, the records helper (stopped, and no longer started
rem with Windows) and the records page's desktop shortcut, and anything left of an older install (a
rem loose BFR_v*.gsc, its textures and Look files). Your saved records, splits and settings (the mod's
rem scriptdata folder) are only deleted if you say so. scr_allowFileIo is left on: other mods may use it.

set "T6=%LOCALAPPDATA%\Plutonium\storage\t6"
set "MOD=%T6%\mods\zm_bfr"
set "OLD=%T6%\BFR old versions"
set "HELPER=%T6%\BFR records helper"
set "STARTUP=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\BFR records helper.lnk"

if not exist "%T6%\" goto :nopluto

rem The game can't let go of a mod it has loaded.
tasklist /fi "imagename eq plutonium-bootstrapper-win32.exe" 2>nul | findstr /i "plutonium-bootstrapper" >nul && goto :running

rem The records helper: stopped, and its Startup shortcut and folder removed.
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='powershell.exe'\" | Where-Object { $_.CommandLine -like ('*' + $env:HELPER + '*') } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }" >nul 2>&1
if exist "%STARTUP%" del "%STARTUP%"
if exist "%HELPER%\" rmdir /s /q "%HELPER%"

rem The desktop shortcuts: BFR Leaderboards (BFR World Records in earlier versions) and BFR Zombies (LAN)
rem (Windows' own Desktop folder: it may be in OneDrive).
for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "DESKTOP=%%D"
if defined DESKTOP if exist "%DESKTOP%\BFR World Records.url" del "%DESKTOP%\BFR World Records.url"
if defined DESKTOP if exist "%DESKTOP%\BFR Leaderboards.url" del "%DESKTOP%\BFR Leaderboards.url"
if defined DESKTOP if exist "%DESKTOP%\BFR Zombies (LAN).lnk" del "%DESKTOP%\BFR Zombies (LAN).lnk"

rem The mod (its saved files, in scriptdata, are asked about below).
for %%F in (mod.ff mod.iwd mod.json bfr_lan.ps1 lan_name.txt) do if exist "%MOD%\%%F" del "%MOD%\%%F"
rem (The files the helper wrote for the menu, and a test build's loose scripts.)
if exist "%MOD%\ui\" rmdir /s /q "%MOD%\ui"
if exist "%MOD%\scripts\" rmdir /s /q "%MOD%\scripts"
rem The other records' demos the helper downloaded for the Leaderboards, and the copies of your own for
rem My Records (yours stay in "BFR record demos").
if exist "%T6%\demos\bfr_wr_*" del /q "%T6%\demos\bfr_wr_*"
if exist "%T6%\demos\bfr_my_*" del /q "%T6%\demos\bfr_my_*"

rem The CIA and CDC outfits' textures BFR put in the images folder: only files that are still exactly BFR's
rem (a custom outfit you put there stays).
powershell -NoProfile -Command "$m = Join-Path $env:T6 'mods\zm_bfr\bfr_char_images'; if (Test-Path $m) { Get-ChildItem -LiteralPath $m -Filter '*.iwi' | ForEach-Object { $p = Join-Path (Join-Path $env:T6 'images') $_.Name; if ((Test-Path -LiteralPath $p) -and (Get-FileHash -LiteralPath $p).Hash -eq (Get-FileHash -LiteralPath $_.FullName).Hash) { Remove-Item -LiteralPath $p -Force } } }" >nul 2>&1
if exist "%MOD%\bfr_char_images\" rmdir /s /q "%MOD%\bfr_char_images"

rem An update downloaded in the game that hadn't gone in yet.
if exist "%T6%\BFR update\" rmdir /s /q "%T6%\BFR update"

rem ffmpeg, if BFR downloaded it (your clips and videos in "BFR clips" stay).
if exist "%T6%\BFR clips\ffmpeg.exe" del "%T6%\BFR clips\ffmpeg.exe"
if exist "%T6%\BFR clips\ffmpeg download.part" del "%T6%\BFR clips\ffmpeg download.part"
if exist "%T6%\BFR clips\ffmpeg not now.txt" del "%T6%\BFR clips\ffmpeg not now.txt"

rem An older install's loose menu, textures and Look files, and the old versions install.bat moved aside.
if exist "%T6%\scripts\zm\BFR_v*.gsc" del /q "%T6%\scripts\zm\BFR_v*.gsc"
if exist "%OLD%\" rmdir /s /q "%OLD%"
for %%I in ("~-gp_glo_corrugated_metal_holes_c.iwi" "~-grus_window_glass_wired_c.iwi" "~-gglobal_window_glass_reinforced_c.iwi" "~-gglobal_window_glass_c.iwi" "loadscreen_transit_classic.iwi") do (
  if exist "%T6%\images\%%~I" del "%T6%\images\%%~I"
)
if exist "%T6%\images\~sprites_flare_mp_red-r&sprit~a14528f4.iwi" del "%T6%\images\~sprites_flare_mp_red-r&sprit~a14528f4.iwi"
if exist "%T6%\raw\vision\bfr_*.vision" del /q "%T6%\raw\vision\bfr_*.vision"

set "SAVED=none"
if not exist "%MOD%\scriptdata\" goto :ask_done
set "SAVED=kept in mods\zm_bfr\scriptdata"
echo.
echo Your personal bests, splits and menu settings are in mods\zm_bfr\scriptdata.
echo (World records are on the records sheet, not here.)
choice /c NY /m "Delete them too"
if errorlevel 2 set "SAVED=deleted"
:ask_done

rem Deleted: the whole mod folder, and an older install's saved files. Kept: just them, in the mod
rem folder (an empty mod folder goes).
if "%SAVED%"=="deleted" (
  rmdir /s /q "%MOD%"
  for %%D in (firstrooms b2fr candy cdstreet cellblock corridor diner driveway garage shaft topbarn yellowhouse) do (
    if exist "%T6%\raw\scriptdata\%%D\" rmdir /s /q "%T6%\raw\scriptdata\%%D"
  )
) else (
  if exist "%MOD%\" if not exist "%MOD%\scriptdata\" if exist "%MOD%\bfr_keybinds.cfg" del "%MOD%\bfr_keybinds.cfg"
  if exist "%MOD%\" if not exist "%MOD%\scriptdata\" rmdir "%MOD%" 2>nul
)

echo.
echo Bledder's First Rooms is uninstalled from %T6%
echo   The zm_bfr mod: removed
echo   Records helper: stopped, no longer starts with Windows
echo   Desktop shortcuts (BFR Leaderboards, BFR Zombies LAN): removed
echo   Personal bests, splits and settings: %SAVED%
echo.
echo Done.
echo.
pause
exit /b 0

:nopluto
echo Couldn't find Plutonium's Black Ops 2 folder:
echo   %T6%
echo Nothing to uninstall.
echo.
pause
exit /b 1

:running
echo Plutonium is running. Close the game fully, then run this again.
echo (It can't let go of a mod it has loaded.)
echo.
pause
exit /b 1
