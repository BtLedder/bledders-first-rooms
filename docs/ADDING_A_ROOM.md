# Adding a room

Everything about a room that more than one file needs (its id, names, map, zones, splits files, best
prefixes, default settings, pictures) lives in `rooms.json`. The build (`build.ps1`, or `tools\rooms.ps1`
on its own) writes it into the files that list rooms and checks the game scripts against it, and stops
with a list of what's wrong if anything disagrees. So adding a room is: the room's own script, its
pictures, and one entry in `rooms.json`.

Use the Warehouse (v1.2) as the example throughout: `scripts/zm/BFR_warehouse.gsc` and its entry in
`rooms.json`.

## 1. Pick the names

- [ ] The room id: lowercase, no spaces (`warehouse`). It names the saved settings, the records and the
      pictures, so don't change it later.
- [ ] A short prefix for the room's functions and its records (`wh_`). Taken: `tb_ pc_ cs_ dn_ gr_ mb_ cd_
      nk_ dw_ ch_ wh_ ex_ shaft_`.
- [ ] The zone names, Default first (`Default`, `M14 Side`, `Olympia Side`, `Double Side`). They're the
      names records are kept under: renaming one later needs an old-name entry (`oldNames` in
      `rooms.json`, `OLD_ZONES` in the Apps Script).
- [ ] Default can have its own name (the Trenches' `Gen 2`, shown as "Trenches - Gen 2"): `ch.zone_off_name`
      in the register function, and the same name for the first zone in `rooms.json`.

## 2. The room's script

- [ ] `scripts/zm/BFR_<room>.gsc`, with `<prefix>register()`, `<prefix>init()` and `<prefix>main()`.
      Copy `wh_register` (the top of `BFR_warehouse.gsc`): it calls `scripts\zm\bfr::fr_add_challenge`
      and `fr_add_zone` for each zone, sets the defaults, and `ch.desc` (the line under its name on the
      in-game Room page).
- [ ] Each zone gets its own splits file and best prefix (`warehouse/splits_zone_a.txt`, `wh_a_best_`).
      Never reuse one or change it later: that's where the personal bests are.
- [ ] Co-op only zones: `ch.zones[n].min_players = 2;`. Listed with Default (above the other zones):
      `ch.zones[n].with_default = 1;`.
- [ ] `BFR.gsc`, `fr_register_challenges`: call the register function, as the Church's and the
      Warehouse's are (`getfunction( "scripts/zm/bfr_<room>", "<prefix>register" )`). Keep anything else
      out of `BFR.gsc`: it's at the game's limit for one script.
- [ ] A main room (on the Room page as well as in All Rooms): add it to `level.fr_main_rooms` in
      `BFR.gsc`. The in-game Room page has 12 rows and the 12 main rooms fill it, so the 13th needs that
      page to scroll first (the build says so).

## 3. Pictures

For each zone and for the room's list picture (`bfr_<room>_<zone>`, `bfr_<room>_list`):

- [ ] `images/<name>.iwi`
- [ ] `materials/<name>.json`: copy another room's, change only `textures[0].image`.

`mod.zone`'s material lines are written by the build (every `materials/bfr_<room>_*.json`), and it
stops if a picture `rooms.json` names is missing.

## 4. rooms.json

- [ ] An entry in `rooms` (its place there is its place in the main menu's All Rooms, within its map):

  | Key | What it is |
  | --- | --- |
  | `id` | the room id |
  | `name` | its name in the records (sheet, page, Discord, helper), as `fr_add_challenge` has it |
  | `menuName` | its name in the main menu (capitals) |
  | `isNew` | `true` shows NEW beside it in PLAY (take it off the last new room) |
  | `mapkey`, `map`, `loc`, `group`, `gametype` | as `fr_add_challenge` has them |
  | `desc` | the main menu's words for it |
  | `listImage` | its list picture |
  | `settings` | the main menu's defaults, as `ch.defaults`: `round`, `health`, `walkers`; `magic`, `magicSetting` (Top Barn); `power`, `powerLabel`, `powerHint` (rooms with a Power setting) |
  | `zones` | Default first, then as `ch.zones[0]`, `[1]`, ... |

  Each zone: `name`, `splits`, `best`, `image`, and where they differ from the room's: `health`,
  `walkers`; and `noPower` (no Power setting in it), `coopOnly`, `withDefault`, `oldNames`.
- [ ] A main room: its id in `mainRooms`, where it goes on the main menu's page.
- [ ] Its id in its map's `rooms` in `maps` (the records page's order). A new map: a new entry there
      (`key` as the rooms' `mapkey`, `name` as `fr_add_challenge`'s map name, `colour` for the records
      page), and a `CoD.BFR.Maps` entry in `ui/t6/mainlobby.lua`.

## 5. Build and check

- [ ] `test.bat`. The build writes the room into `ui/t6/mainlobby.lua`, `BFR_records_apps_script.gs`,
      `BFR_records_helper.ps1` and `zone_source/mod.zone`, between their `rooms.json begin` / `end`
      lines (don't change those lines by hand: the next build puts them back). If it stops, it lists
      what doesn't agree.
- [ ] Play every zone solo, and the co-op only ones in co-op.
- [ ] The records: paste `BFR_records_apps_script.gs` into Apps Script, Deploy > Manage deployments >
      edit > New version (the URL stays the same), then run setUp. Play one run per zone and check it
      shows on the records page under the right room and zone.

## 6. Ship

- [ ] Bump `mod.json`'s version, `build.bat`, then `publish.ps1`.

## By hand, not in rooms.json

- The Featured list (`CoD.BFR.Featured` in `ui/t6/mainlobby.lua`): your pick.
- A room's own Look (`fr_clean_name` / `fr_night_name` in `BFR.gsc`, `vision/*.vision` and their
  `rawfile` lines in `mod.zone`).
- Old names in the Apps Script (`OLD_DEFAULTS`, `OLD_ZONES`).
- The maps' main menu pictures and order (`CoD.BFR.Maps`).
