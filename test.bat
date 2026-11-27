@echo off
title Building zm_bfr (test build)
rem The test build: the menu's scripts loose in the mod folder, so a changed script only needs copying
rem there and a map_restart. "test.bat scripts" just copies the scripts (the game can stay open).
if /i "%~1"=="scripts" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1" -Test -ScriptsOnly
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1" -Test
)
if errorlevel 1 (
  echo.
  echo Build failed.
)
pause
