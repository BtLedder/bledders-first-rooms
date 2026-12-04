# Bledder's First Rooms (BFR)

A Plutonium Black Ops II Zombies mod: first-room challenges with their own rules, splits, personal bests,
world records, Theater clips (BFR TV) and more.

**Download:** the latest zip is under [Releases](../../releases/latest). Extract it and run Install.bat
(close Plutonium first). From BETA v1.17 on, the game's main menu tells you when there's a new version and
installs it for you (UPDATES).

## Source
- `scripts/zm` the game scripts (BFR.gsc, BFR_church.gsc, BFR_look.csc)
- `ui`, `ui_mp` the menus (Lua)
- `BFR_records_helper.ps1` the records helper (world records, clips, updates)
- `BFR_records_apps_script.gs` the records sheet's Apps Script
- `rooms.json` the list of rooms: the build writes it into the menu, the records script and helper and
  mod.zone, and checks the game scripts against it. Adding a room: [docs/ADDING_A_ROOM.md](docs/ADDING_A_ROOM.md)
- `release` Install.bat, README and the other files that go in the zip
- `build.ps1` builds the mod (needs OpenAssetTools' Linker).
- `publish.ps1` builds the zip and puts a version here.
- `site` the BFR website (home, download, rooms, records), published by GitHub Pages. Its records come from
  the Apps Script's `?format=json`; its settings are in `site/assets/config.js`. Preview with made-up records:
  open any page with `?demo` on the end.
