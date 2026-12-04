# BFR (Bledder's First Rooms): notes for Claude

A Plutonium Black Ops II Zombies mod: custom first rooms with splits, personal bests, world records,
theater clips, a records sheet and a website. The plan and target dates are in
[docs/ROADMAP.md](docs/ROADMAP.md): read it before starting new features, and keep it updated when a plan
changes.

Braeden owns the project and is new to git and websites: explain things plainly, one step at a time.

## How this folder works
- On Braeden's PC the source folder is
  `C:\Users\btled\AppData\Local\Plutonium\storage\t6\BFR mod source`, a git clone of
  BtLedder/bledders-first-rooms (branch `main`). Changes made in cloud Claude sessions arrive as pull
  requests; once merged, `git pull` in this folder brings them in.
- Staying up to date is automatic: `test.bat` and `publish.ps1` run `git pull` first, and a
  SessionStart hook (`.claude/settings.json`) pulls `main` when a Claude Code session starts. If the hook
  says the pull failed or lists uncommitted changes, tell Braeden before building or editing, and offer
  to commit or set those changes aside first. Never discard them without asking.
- `test.bat` builds a test copy into Plutonium's `mods\zm_bfr` (`test.bat scripts` only copies the
  scripts). Braeden tests in game with the LAN shortcut. Nothing is tested until Braeden has played it.
- `publish.ps1` pulls, builds the release zip, commits the version and pushes, and makes the GitHub
  Release the in-game updater reads. Only run it, or push to `main`, when Braeden says so.
- Version and changelog: `mod.json` (`BETA vX`) and `BFR_Beta_v<n> changelog*.txt`.

## Where things are
- `scripts/zm/BFR.gsc`: the core script. It is at the game's size limit for one script, so put new code
  in its own file (`BFR_<room>.gsc`, `BFR_extra.gsc`) and call it by path. Don't grow BFR.gsc.
- `ui/`, `ui_mp/`: the menus (Lua). `mainlobby.lua` is the main menu.
- New rooms: one entry in `rooms.json` plus the room's script and pictures. Follow
  [docs/ADDING_A_ROOM.md](docs/ADDING_A_ROOM.md); the build checks everything against `rooms.json`.
- Records: the game posts runs to the Google Apps Script `BFR_records_apps_script.gs` (records sheet,
  films in Drive, Discord feed). It is deployed by pasting it into the Apps Script editor and making a new
  deployment version. `BFR_records_helper.ps1` is the local helper (world records, clips, updates).
- Website: `site/`, published by GitHub Pages at https://btledder.github.io/bledders-first-rooms/.
  Settings in `site/assets/config.js`; records come from the Apps Script's `?format=json`. Add `?demo` to
  any page to preview with made-up records.
