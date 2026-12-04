@echo off
title Building zm_bfr (test build)
rem The test build: the menu's scripts loose in the mod folder, so a changed script only needs copying
rem there and a map_restart. "test.bat scripts" just copies the scripts (the game can stay open).
rem First it brings in merged pull requests (git pull). If that can't happen (offline, or a local change
rem gets in the way), it says so and builds what's here anyway.
where git >nul 2>nul
if errorlevel 1 (
  echo git isn't installed, so this build doesn't pull the latest changes.
) else (
  echo Getting the latest changes from GitHub...
  git -C "%~dp0." pull --ff-only
  if errorlevel 1 (
    echo.
    echo Couldn't get the latest changes ^(offline, or a local change is in the way^). Building what's here.
    echo.
  )
)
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
