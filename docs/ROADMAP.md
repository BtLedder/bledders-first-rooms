# BFR roadmap: betas to full launch

Copied from the roadmap doc (https://claude.ai/artifact/A5qAqUXMYygGNzaJt98bsT) on 2026-12-04. That doc
is where Braeden plans and comments; when the plan changes, update both.

## Summary

A hotfix and three betas, one new map each, get BFR from v1.2 to a full **v2.0 launch when it's ready,
likely mid-January 2027**, with Season 1 starting that day. Dates are targets, not deadlines: launch
happens when the checklist below is done. Each beta has one headline so it can be tested and shipped in a
week.

| Release | Target | Headline |
|---|---|---|
| v1.2.1 | Dec 3 | Warehouse stairs pathing fix ([PR 3](https://github.com/BtLedder/bledders-first-rooms/pull/3)) |
| Beta v1.3 | About Dec 10 | Trenches: Gen 2 and Gen 3 on Origins |
| Beta v1.4 | About Dec 17 | Farmhouse room + theater overhaul (trailer work starts) |
| Beta v1.5 | About Dec 24 | New Die Rise room + weighted leaderboard + ranks |
| Beta v1.6 | About Jan 3 | The unlock road + website v2 |
| Polish week | About Jan 3 to 10 | Bug fixes only, no new features |
| v2.0 launch | When ready, likely mid-January | Season 1 starts, trailer drops |

The big risks are cosmetics (character skins may not be possible without new model files) and theater
camera tools (we don't yet know which camera settings Plutonium lets a mod change). Both get a short test
in v1.4 so the plan can change before it costs a week. Browser-playable demos, cross-room montages with
music, and full T6GR/MVM-style tools come after launch.

## Release by release

Size: **S** is an evening, **M** is 2 to 3 evenings, **L** is most of a week. Each beta keeps two days at
the end for in-game testing.

### v1.2.1 (Dec 3): hotfix
| Item | Size | Notes |
|---|---|---|
| Warehouse stairs pathing fix (Olympia side) | S | Done in PR 3. Test in game, then publish. |

### Beta v1.3 (Dec 10): Trenches
| Item | Size | Notes |
|---|---|---|
| Gen 2 room | L | First Origins (zm_tomb) room: new map key, menus, pictures, splits, records. |
| Gen 3 room | M | Reuses the Gen 2 setup on the same map. |
| In-game room page scrolls | S | The main room page is full at 12; Trenches makes 14. Has to ship with them. |
| Split BFR.gsc, step 1 | M | Shared helpers into BFR_kit.gsc, so Origins code has room. |

Then a breather week before Farmhouse: bug reports from Trenches get fixed as small patches.

### Beta v1.4 (Dec 17): Farmhouse and theater
Theater must be done here so Braeden has 2 weeks for the trailer before launch.

| Item | Size | Notes |
|---|---|---|
| Farmhouse room | M | Farm is already set up for Top Barn, so less new setup than Origins. |
| Theater free cam and FOV | M | Starts with a one-evening test of what Plutonium allows. |
| Theater scrubbing | M | The game can't jump forward in a film, only fast-forward. The Esc menu timeline already does that; test whether a click on the native bar can work too. |
| Theater cleanup | S | Braeden's list of rough edges. |
| Round number on the theater film list | S | The helper already knows each run's round; it labels the film. |
| Cosmetics test | S | One evening: can we swap a camo and a player model in game? Decides the road's rewards. |

### Beta v1.5 (Dec 24): Die Rise, leaderboard and ranks
| Item | Size | Notes |
|---|---|---|
| New Die Rise room | M | Same map as Shaft and Corridor. |
| Weighted player leaderboard | M | Points by room difficulty, in game and on the site. Design below. |
| Rank system and rank icons | M | Icon ladder plus tally marks, pick your own icon. Design below. |
| One setting for the records link | S | The /exec link is copied in the helper, mainlobby.lua and README today. |

### Beta v1.6 (about Jan 3): the road and website v2
| Item | Size | Notes |
|---|---|---|
| The unlock road and feats | L | Rewards set by the v1.4 cosmetics test. |
| Website v2 | L | Player leaderboard, player and room pages, record videos you can scrub, season page. |
| Room screenshots on the website | S | PNG screenshots, since .iwi images don't show in browsers. |

### Polish week (about Jan 3 to 10)
No new features: bug fixes from the betas, menu and text cleanup, README and download page.

### v2.0 launch (when ready)
| Item | Size | Notes |
|---|---|---|
| Season 1 and featured rooms | M | 8 featured rooms, 2 months from launch day. |
| Trailer | Braeden's | Made with the v1.4 theater tools; about 2 weeks. |
| Custom domain | S | Optional; about $12 a year. |
| Launch post | S | Discord and download page. |

**Ready to launch when:**
- [ ] All 16 rooms in, with no known pathing or records bugs
- [ ] Theater tools done and the trailer finished
- [ ] Ranks, weighted leaderboard and the road working
- [ ] Website v2 live
- [ ] A full polish week with no new features

## Feature designs

These share one idea: **runs earn points, points drive everything**. The records sheet already keeps
every run's room, zone, player count and round, and the top 10 runs per board, so points are worked out
there. Progress follows a player to any PC and can't be edited in a local file.

### 1. Weighted player leaderboard
Today the in-game Leaderboards rank players by how many world records they hold, ties broken by highest
round. The new ranking gives each board a difficulty tier and pays out for top 10 places, not just first.

`points = tier points × place factor × player factor`

| Part | Values |
|---|---|
| Tier points (set per room and zone) | Tier 1: 100 · Tier 2: 150 · Tier 3: 200 · Tier 4: 300 · Tier 5: 400 |
| Place factor (place on that board) | 1st: 1.0 · 2nd: 0.7 · 3rd: 0.55 · 4th to 10th: 0.4 down to 0.1 |
| Player factor | Solo: 1.0 · 2P: 0.8 · 3P: 0.7 · 4P: 0.6 (each player gets it) |

Example: the Shaft solo record at Tier 5 is worth 400 points; second place on it is 280. An easy Tier 1
record is 100. Tiers are set by feel (a low record round usually means a hard room). Ties go to the higher
best round, as today.

### 2. Ranks and rank icons
Rank comes from total points, using the game's zombies icons as the ladder and tally marks as steps inside
each icon:
1. Bone, then 1 to 5 tally marks
2. Crossbones, then 1 to 5 tally marks
3. Skull with knife, then 1 to 5 tally marks
4. Skull with shotguns, then 1 to 5 tally marks
5. Blue eyes: reserved for the season's top 10 or a current #1 record

**Pick your icon:** a player can show any icon they've reached or passed. The rank number still shows the
real level next to it on the leaderboard.

### 3. The unlock road and feats
- **The road (per season):** about 30 tiers. Every run earns road XP equal to the round reached times the
  room's tier. Tiers give camos, calling-card style banners and icon frames. It resets each season, and
  last season's rewards stay.
- **Feats (permanent):** one-off goals, such as round 20 on Shaft unlocks the Shaft skin, any top 10 place
  unlocks the Record camo, a #1 record unlocks the Champion skin. Each map gets its own feat cosmetic.

Camos are the safest bet because the mod already ships its own materials. Character skins may need new
model files, which is why v1.4 starts with a one-evening test.

### 4. Seasons and room rotation
With Gen 2, Gen 3, Farmhouse and a new Die Rise room, BFR reaches **16 rooms**. Seasons don't lock any of
them: every room is always playable, always keeps its records, and always earns road XP and leaderboard
points. A season picks **8 featured rooms** that get extra weight:

| | Every room | Featured rooms (8 per season) |
|---|---|---|
| Playable, records kept | Yes | Yes |
| All-time leaderboard points | Yes | Yes |
| Road XP | Normal | Double |
| Season leaderboard | No | Yes, these 8 only |
| Season rewards (top 10, #1) | No | Yes |

Featured rooms mix easy, medium and hard, and new rooms debut as featured. Season 1 runs 2 months from
launch day, with all four new rooms featured. Records on every room matter: the all-time records and
leaderboard stay live on all 16 rooms all the time; the season board is extra on top.

## Website, demos, montages and theater tools

The mod already has **RENDER VIDEO** on the CLIPS page: it plays a clip frame by frame with the HUD off,
screenshots each frame, and the helper turns them into an MP4 with ffmpeg. Most video ideas build on that.

| Idea | Can it work? | How | When |
|---|---|---|---|
| Website like ZFFR / ZWR, cleaner | Yes | Player leaderboard with points, a page per player and per room, top 10 per board, season page. Data from the records sheet. | v1.6 |
| Watch a record's demo on the site and scrub | Yes, as a video | A browser can't play a .demo, but it can play the rendered MP4. The helper renders each new record's film and uploads it (YouTube unlisted or Drive); the site embeds it. | Launch for records; clips after |
| Sound in rendered videos | Unsure | Needs a test of recording game audio during a render. | After launch |
| Montages across rooms and games | Yes | The game only joins clips from one film, so cross-room montages are joined as videos with ffmpeg. | After launch |
| Music on montages | Yes | ffmpeg adds a chosen music file. Copyrighted songs may get claimed on YouTube. | After launch |
| Theater free cam with no collision | Unsure | Depends on whether Plutonium lets a mod turn off theater camera bounds. Tested in v1.4. | v1.4 if it works |
| FOV in theater | Likely | The FOV setting is usually changeable. | v1.4 |
| Colours and sunlight | Partly | The mod ships vision files, so a few looks picked in theater are realistic. Fine sun controls likely aren't. | v1.4 or after |
| Dolly cam | Hard | Needs to move the camera along a path, which may not be reachable from the mod's Lua. | After launch |
| Port T6GR | No | T6GR is a closed plugin for a different BO2 client (Redacted), not Plutonium. Single features can be rebuilt. | n/a |

## After launch
- Cross-room montages and music on montages
- Sound in rendered videos
- Dolly cam and fine sunlight controls
- Rendered videos for every clip (records come first)
- BFR.gsc split steps 3 to 5, if space runs out again
- Season 2: its featured rooms and road

## Decisions still open
- [x] Launch date: launch when ready (likely mid-January)
- [ ] Whether character skins must be in v2.0, or camos first and skins later
- [ ] Whether Season 1 starts at launch or a few weeks after
- [ ] Difficulty tier for each room and zone (Claude can draft a list to adjust)
