@echo off
title Bledder's First Rooms - Discord pings

rem Turns Discord pings on or off: a ping when someone beats one of your world records. Asks for your
rem Discord user ID (BFR files\discord_pings.ps1); the records helper does the rest.

if not exist "%~dp0BFR files\discord_pings.ps1" goto :nofiles
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0BFR files\discord_pings.ps1"
echo.
pause
exit /b 0

:nofiles
echo Couldn't find "BFR files" next to this. Extract the whole zip to a folder first, then run it from there.
echo.
pause
exit /b 1
