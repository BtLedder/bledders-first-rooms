/**
 * Bledder's First Room Challenges: world records sheet.
 *
 * Setup (once):
 *   1. In the "BFR World Records" sheet: Extensions > Apps Script. Replace the code there with this
 *      file. Save.
 *   2. Pick setUp in the function list at the top and click Run. Allow access when Google asks. This
 *      lays out the Records tab and the Runs tab.
 *   3. Deploy > New deployment > type "Web app". Execute as: Me. Who has access: Anyone. Deploy and
 *      copy the Web app URL (it ends in /exec).
 *   4. Put that URL in BFR_records_helper.ps1 ($WebApp).
 *
 * The records page: open the Web app URL in a browser (PC or phone) for the world records, laid out for
 * both, with a player search, the latest records, and each record's game time and date. Share that
 * link; the sheet itself can stay private. The page is built from the Runs tab each time it's opened.
 *
 * The game sends a run here (POST) at game over when it was on the room's defaults all game. Each run
 * is a row on the "Runs" tab. Delete a row to remove a run. The world record for a room, zone and
 * player count is the highest round among its rows (it has to be past round 10); a tie goes to
 * whoever got it first. The Records tab is one page: a list of the rooms at the top by map (each one a
 * link to its records), then each map's rooms under it, with a row per zone and a column per player
 * count (1 to 4). A run on other settings only asks for the record (GET) and isn't saved.
 *
 * Runs keeps only the best KEEP (10) runs for each room, zone and player count; a run that doesn't make
 * them isn't kept. The record is always the first of them, and deleting a bad run lets the next one in.
 *
 * The Records tab is rebuilt when a run is saved, when the sheet is opened, when the Runs tab is
 * edited, and from the menu (BFR > Refresh records), so after deleting a row on Runs it catches up.
 *
 * A new room: add it to rooms.json in the mod's source (see docs/ADDING_A_ROOM.md). The build writes
 * MAPS, COOP_ONLY and ROOM_MAPS below from it; paste this file in again after that. Until then its runs
 * show after the listed rooms, on the map the game sends.
 *
 * After changing this code: Deploy > Manage deployments > edit (pencil) > Version: New version >
 * Deploy, so the same URL runs the new code. Then run setUp again.
 *
 * Discord: BFR > Discord leaderboard: set up posts the records to a Discord channel by webhook and keeps
 * them up to date. See "Discord leaderboard" below.
 *
 * Record films: the helper sends a record's Theater film (if its player said yes to that at install);
 * it's kept in a "BFR record films" folder in your Drive, one per room, zone and player count, and the
 * helpers download it from here so the game's Leaderboards can play it. See "Record films" below. The
 * first time, run setUp from the editor and allow Drive access, or uploads fail.
 */

const RUNS = 'Runs';
const RECORDS = 'Records';
const RUN_HEADERS = ['Room', 'Zone', 'Players', 'Round', 'Names', 'Game Time', 'Date', 'Time (ms)', 'Room id', 'Map', 'Film', 'Version'];
const RUN_WIDTHS = [190, 180, 80, 80, 240, 100, 140, 100, 120, 140, 70, 120];
const ZONE_WIDTH = 210;
// A record has to be past this round.
const MIN_ROUND = 10;
// The runs kept for each room, zone and player count (the best ones; the record is the first).
const KEEP = 10;
const PLAYER_WIDTH = 170;

// The maps in the game's room list order, each with its rooms and their zones (the zone list order:
// Default, the room with no zone, first).
// rooms.json begin: MAPS (tools\rooms.ps1 writes these lines from rooms.json: change that, not them)
const MAPS = [
  { name: 'Die Rise', colour: '#dc2626', rooms: [
    ['shaft', 'Shaft', ['Default']],
    ['corridor', 'Corridor', ['Default', 'M14 Side', 'Olympia Side']],
  ] },
  { name: 'Farm', colour: '#65a30d', rooms: [
    ['topbarn', 'Top Barn', ['Default']],
  ] },
  { name: 'Diner', colour: '#7c3aed', rooms: [
    ['diner', 'Diner', ['Default', 'Roof', 'Both Sides']],
    ['garage', 'Garage', ['Default', 'Alley', 'Both Sides']],
    ['warehouse', 'Warehouse', ['Default', 'Double Side', 'M14 Side', 'Olympia Side']],
  ] },
  { name: 'Buried', colour: '#b45309', rooms: [
    ['candy', 'Candy Shop', ['Default', 'Double Side', 'M14 Side', 'Olympia Side', 'Both Sides']],
    ['church', 'Church', ['Default', 'Double Side', 'M14 Side', 'Olympia Side']],
  ] },
  { name: 'Mob of the Dead', colour: '#2563eb', rooms: [
    ['cdstreet', 'C-D Street', ['Default', 'M14 Side', 'Olympia Side']],
    ['cellblock', 'Mob - M14 Side', ['Default']],
  ] },
  { name: 'Nuketown', colour: '#0d9488', rooms: [
    ['yellowhouse', 'Yellow House', ['Default', 'Whole House']],
    ['driveway', 'Green House', ['Default', 'House Only', 'Driveway']],
  ] },
  { name: 'Origins', colour: '#a16207', rooms: [
    ['trenches', 'Trenches', ['Default', 'Gen 3 Trench']],
  ] },
];
// rooms.json end: MAPS
const OTHER_MAP = 'Other Maps';
// Co-op only zones (min_players in BFR_v0.96.gsc), by room id: no solo records, "Co-op only" in their
// 1 Player cell.
// rooms.json begin: COOP_ONLY (tools\rooms.ps1 writes these lines from rooms.json: change that, not them)
const COOP_ONLY = { candy: ['Double Side'], church: ['Double Side'], warehouse: ['Double Side'] };
// rooms.json end: COOP_ONLY
// What a room's default used to be called (before v0.96 it was named for what it covered): runs saved
// under the old name count as Default.
const OLD_DEFAULTS = { corridor: 'Both Sides', cdstreet: 'Both Sides', cellblock: 'M14 Side' };
// Zones renamed since (beta 1.0: the Garage's Backlot is the Alley): runs saved under the old name count
// under the new one, and setUp rewrites them.
const OLD_ZONES = { garage: { Backlot: 'Alley' } };
const zoneOf_ = (room, zone) => (OLD_DEFAULTS[room] === zone ? 'Default' : ((OLD_ZONES[room] || {})[zone] || zone));
// A room's name as MAPS has it now (a run saved under an old name gets the new one).
const roomNameOf_ = (room, name) => {
  for (const m of MAPS) {
    for (const r of m.rooms) {
      if (r[0] === room) {
        return r[1];
      }
    }
  }
  return name;
};
const coopOnly_ =(room, zone, players) => players < 2 && (COOP_ONLY[room] || []).includes(zone);

const FONT = 'Arial';
const DARK = '#1f2937';
const GOLD = '#f59e0b';
const GREY = '#6b7280';
const LIGHT = '#9ca3af';
const BAND = '#f3f4f6';
const LINE = '#d1d5db';

// Record films (Theater films of the records), kept in a folder in the sheet owner's Google Drive. The
// folder stays private: the helper downloads a film through this web app (doGet with film=), never from
// Drive itself. Only the current record's film is kept for each room, zone and player count.
const FILM_FOLDER = 'BFR record films';
// The biggest film taken (about 75 KB a minute: 25 MB is over five hours).
const FILM_MAX = 25 * 1024 * 1024;
// A film is only taken for a run set in the last FILM_DAYS days.
const FILM_DAYS = 30;

// No film, no record. A run's film is its proof: a run saved after this rule came in (the "filmFrom"
// script property, set from the sheet's menu, BFR > Films required for new records; runs from before it
// are left as they are) counts as a record for FILM_GRACE_HOURS, shown as unverified, and after that only if its
// film arrived (its Film cell on the Runs tab says yes). A made-up run sent straight here has no film.
const FILM_GRACE_HOURS = 24;
// The least time a round can take: a run that says it got from its start round to its round faster
// than this a round isn't saved. (Real games take a minute or so a round; this only stops nonsense.)
const MS_PER_ROUND = 15000;
// Each room's map, as a film's .json names it: a film of another map isn't that run's.
// rooms.json begin: ROOM_MAPS (tools\rooms.ps1 writes these lines from rooms.json: change that, not them)
const ROOM_MAPS = {
  shaft: 'zm_highrise',
  topbarn: 'zm_transit',
  corridor: 'zm_highrise',
  candy: 'zm_buried',
  church: 'zm_buried',
  diner: 'zm_transit',
  garage: 'zm_transit',
  warehouse: 'zm_transit',
  cellblock: 'zm_prison',
  cdstreet: 'zm_prison',
  yellowhouse: 'zm_nuked',
  driveway: 'zm_nuked',
  trenches: 'zm_tomb',
};
// rooms.json end: ROOM_MAPS

function doPost(e) {
  if (e && e.parameter && e.parameter.action === 'film') {
    return text_(takeFilm_(e));
  }

  // (Clips: posted, taken down, renamed.)
  if (e && e.parameter && e.parameter.action === 'clip') {
    return text_(takeClip_(e));
  }

  // (Record montages: put on a record, taken off.)
  if (e && e.parameter && e.parameter.action === 'montage') {
    return text_(takeMontage_(e));
  }

  if (e && e.parameter && e.parameter.action === 'unmontage') {
    return text_(dropMontage_(e));
  }

  if (e && e.parameter && e.parameter.action === 'like') {
    return text_(likeClip_(e));
  }

  // (Discord pings: a player links their game name to their Discord, from their records helper.)
  if (e && e.parameter && e.parameter.action === 'discord') {
    return text_(linkDiscord_(e));
  }

  // (Shared films: a co-op game's film from the host's helper, and each player saying they have it.)
  if (e && e.parameter && e.parameter.action === 'share') {
    return text_(takeShare_(e));
  }

  if (e && e.parameter && e.parameter.action === 'sharegot') {
    return text_(gotShare_(e));
  }

  if (e && e.parameter && (e.parameter.action === 'unclip' || e.parameter.action === 'retitle')) {
    return text_(changeClip_(e, e.parameter.action === 'retitle'));
  }

  const run = readRun_(e);

  if (!run) {
    return text_('BFR|error');
  }

  // Round 10 and under is no record, nor the round the game started on (3-4 players start on 15 from beta
  // 1.0: they have to get past it), nor solo on a co-op only zone: not saved, just answered.
  if (run.round <= MIN_ROUND || (run.start > 0 && run.round <= run.start) || coopOnly_(run.room, run.zone, run.players)) {
    return text_(reply_(run, false));
  }

  // (A run faster than a game can be played isn't saved.)
  if (run.start > 0 && run.round > run.start && run.ms < (run.round - run.start) * MS_PER_ROUND) {
    return text_('BFR|rejected');
  }

  const lock = LockService.getScriptLock();
  lock.waitLock(10000);
  let reply;
  let taken = null;

  try {
    // (Text cells start with ' so Sheets keeps them as typed: a name starting with = isn't run as a
    // formula, and the game time isn't turned into a clock time.)
    const t = (s) => "'" + s;
    // (The record before this run: if this run takes it from someone else, the Discord feed says so.)
    const k = key_(run.room, run.zone, run.players);
    const before = records_(runsTab_())[k];
    runsTab_().appendRow([t(run.roomName), t(run.zone), run.players, run.round, t(run.names),
      t(formatTime_(run.ms)), new Date(), run.ms, t(run.room), t(mapOf_(run.room, run.map)), '', t(run.version)]);
    keepBest_(runsTab_());
    reply = reply_(run, true);

    try {
      const after = records_(runsTab_())[k];

      // (Someone else's record taken, the same team pushing its own, or the first record there at all:
      // feedTaken_ tells them apart. The user, 2026-12-02: the feed says whenever anyone gets a record.)
      if (after && after.round === run.round && after.ms === run.ms && after.names === run.names &&
          (!before || before.names !== after.names || before.round !== after.round || before.ms !== after.ms)) {
        taken = { before: before, after: after };
      }
    } catch (err) {
      console.error(err);
    }

    try {
      refresh_();
    } catch (err) {
      console.error(err);
    }
  } finally {
    lock.releaseLock();
  }

  if (taken) {
    try {
      feedTaken_(taken.before, taken.after);
    } catch (err) {
      console.error(err);
    }
  }

  return text_(reply);
}

function doGet(e) {
  if (e && e.parameter && e.parameter.film) {
    return text_(giveFilm_(String(e.parameter.film)));
  }

  if (e && e.parameter && e.parameter.clips) {
    return text_(listClips_(e.parameter.who));
  }

  if (e && e.parameter && e.parameter.clip) {
    return text_(giveClip_(String(e.parameter.clip)));
  }

  // (Install.bat: is this game name on the Discord tab with a user ID already? Then it doesn't ask.)
  if (e && e.parameter && e.parameter.shared !== undefined) {
    return text_(listShares_(String(e.parameter.shared)));
  }

  if (e && e.parameter && e.parameter.sharefilm) {
    return text_(giveShare_(String(e.parameter.sharefilm), String(e.parameter.who || '')));
  }

  if (e && e.parameter && e.parameter.discordof !== undefined) {
    return text_(discordOf_(String(e.parameter.discordof)));
  }

  // (The BFR website: the records page's data as JSON, for its own records page.)
  if (e && e.parameter && e.parameter.format === 'json') {
    return pageJson_();
  }

  // (A browser opening the link sends no run: it gets the records page.)
  if (!e || !e.parameter || !e.parameter.room) {
    return page_();
  }

  const run = readRun_(e);

  if (!run) {
    return text_('BFR|error');
  }

  return text_(reply_(run, false));
}

function onOpen() {
  SpreadsheetApp.getUi().createMenu('BFR').addItem('Refresh records', 'refreshAll')
    .addItem('Delete films that are no longer records', 'tidyFilms')
    .addItem('Films required for new records (on / off)', 'requireFilms')
    .addItem('Remove 3-4 player runs that ended on their round 15 start', 'removeStartRoundRuns')
    .addItem('Remove runs with no film', 'removeFilmlessRuns')
    .addItem('Delete clips not on the Clips tab', 'tidyClips')
    .addSeparator()
    .addItem('Discord leaderboard: set up', 'setUpDiscord')
    .addItem('Discord leaderboard: update now', 'updateDiscord')
    .addItem('Discord feed (new clips, records taken): set up', 'setUpFeed')
    .addItem('Discord feed: turn off', 'stopFeed')
    .addItem('Featured rooms: set up the tab', 'setUpFeatured')
    .addItem('Featured rooms: show the list the game gets', 'previewFeatured').addToUi();

  try {
    refresh_();
  } catch (err) {
    // (Someone who can only view the sheet can't rebuild it.)
  }
}

// Editing or clearing rows on the Runs tab updates the map tabs.
function onEdit(e) {
  if (e && e.range && e.range.getSheet().getName() === RUNS) {
    refresh_();
  }
}

function refreshAll() {
  refresh_();
}

// The run from the game's fields, or null if they don't make sense.
function readRun_(e) {
  const p = (e && e.parameter) || {};
  const run = {
    room: String(p.room || '').slice(0, 40),
    roomName: String(p.roomname || '').slice(0, 60),
    zone: zoneOf_(String(p.room || '').slice(0, 40), String(p.zone || '').slice(0, 60)),
    map: String(p.map || '').slice(0, 60),
    players: Number(p.players),
    names: String(p.names || '').slice(0, 200),
    round: Number(p.round),
    ms: Number(p.ms),
    // (From newer versions of the mod: the round the game started on, and the mod's version.)
    start: Number(p.start) || 0,
    version: String(p.version || '').slice(0, 30),
  };

  const whole = (n, lo, hi) => Number.isInteger(n) && n >= lo && n <= hi;

  if (!run.room || !run.zone || !whole(run.players, 1, 8) || !whole(run.round, 1, 1000) || !whole(run.ms, 0, 864000000)) {
    return null;
  }

  return run;
}

// "BFR|none", or "BFR|<1 if this run is the record>|<names>|<round>|<ms>|<1 if this run's film is
// wanted>". The film is wanted when no proven run beats this one: usually the record itself, but also a
// run under an unverified one, which it replaces if that one's film never comes.
function reply_(run, sent) {
  const k = key_(run.room, run.zone, run.players);
  const best = records_(runsTab_())[k];

  if (!best) {
    return 'BFR|none';
  }

  const isThis = sent && best.round === run.round && best.ms === run.ms && best.names === run.names;
  const solid = sent ? records_(runsTab_(), true)[k] : null;
  // (While films aren't required every run is proven as it's saved, so the best proven run can be this
  // one itself: its film is wanted then too.)
  const solidIsThis = solid && solid.round === run.round && solid.ms === run.ms && solid.names === run.names;
  const want = sent && (!solid || solidIsThis || run.round > solid.round);
  return ['BFR', isThis ? 1 : 0, best.names.replace(/\|/g, '/'), best.round, best.ms, want ? 1 : 0].join('|');
}

// When "no film, no record" came in (ms), or Infinity while it's off.
function filmFrom_() {
  return Number(PropertiesService.getScriptProperties().getProperty('filmFrom')) || Infinity;
}

// BFR > Films required for new records: turns "no film, no record" on from this moment (runs already
// saved stay as they are), or off again. It's a switch, not automatic, because only a helper new enough
// to send films can prove a run: turned on too early, players on an older version of the mod would lose
// every new record after a day.
function requireFilms() {
  const ui = SpreadsheetApp.getUi();
  const props = PropertiesService.getScriptProperties();
  const on = !!props.getProperty('filmFrom');
  const ask = on
    ? 'Films are required for new records. Turn that off? (Every saved run counts again.)'
    : 'Require a film for every new record from now on? A new run counts for ' + FILM_GRACE_HOURS +
      ' hours, shown as unverified, and after that only if its film arrived. Players on an older version of the mod can\'t send films: turn this on once they\'ve had time to update.';

  if (ui.alert('Films required for new records', ask, ui.ButtonSet.YES_NO) !== ui.Button.YES) {
    return;
  }

  if (on) {
    props.deleteProperty('filmFrom');
  } else {
    props.setProperty('filmFrom', String(Date.now()));
  }

  refresh_();
}

function key_(room, zone, players) {
  return [room, zone, players].join('\u0001');
}

// The record for each room, zone and player count (by key_): the highest round (past MIN_ROUND), and on
// a tie whoever got it first.
// A run counts if it's from before "no film, no record", or its film arrived, or it's still within its
// FILM_GRACE_HOURS (then it's unverified: pending). solidOnly: only the proven ones, not the pending.
function records_(runs, solidOnly) {
  const rows = runs.getDataRange().getValues().slice(1);
  const best = {};
  const from = filmFrom_();
  const now = Date.now();

  for (const row of rows) {
    const [roomName, zone, players, round, names, time, date, ms, room, map, film] = row;

    if (!room || !zone || !round || Number(round) <= MIN_ROUND || coopOnly_(String(room), String(zone), Number(players))) {
      continue;
    }

    const when = new Date(date).getTime() || 0;
    const pending = when >= from && String(film || '') !== 'yes';

    if (pending && (solidOnly || now - when > FILM_GRACE_HOURS * 3600000)) {
      continue;
    }

    const k = key_(String(room), zoneOf_(String(room), String(zone)), Number(players));
    const b = best[k];

    if (!b || Number(round) > b.round || (Number(round) === b.round && when < b.when)) {
      best[k] = { room: String(room), roomName: String(roomNameOf_(String(room), roomName)), zone: zoneOf_(String(room), String(zone)), players: Number(players),
        round: Number(round), names: String(names), time: String(time), date: date, ms: Number(ms), when: when,
        map: mapOf_(String(room), String(map || '')), pending: pending };
    }
  }

  return best;
}

// The top runs for each room, zone and player count (by key_), for the Leaderboards' RECORD INFO popup:
// each team's best run (a team: the same names, in any order), the highest round first and on a tie
// whoever got it first, TOP_RUNS at most. Every saved run counts, with its film or without (only a
// record needs its film: a run that never was one never sends it), so #1 is the record unless a run
// past it is still waiting for its film or never got one; then the record goes first anyway (pageData_).
const TOP_RUNS = 10;

function tops_(runs) {
  const rows = runs.getDataRange().getValues().slice(1);
  const teams = {};

  for (const row of rows) {
    const [, zone, players, round, names, , date, , room, , film] = row;

    if (!room || !zone || !round || Number(round) <= MIN_ROUND || coopOnly_(String(room), String(zone), Number(players))) {
      continue;
    }

    const when = new Date(date).getTime() || 0;
    const k = key_(String(room), zoneOf_(String(room), String(zone)), Number(players));
    const team = String(names).split(',').map((n) => n.trim().toLowerCase()).filter((n) => n).sort().join(',');
    const byTeam = teams[k] || (teams[k] = {});
    const b = byTeam[team];

    if (!b || Number(round) > b.round || (Number(round) === b.round && when < b.when)) {
      byTeam[team] = { round: Number(round), names: String(names), date: date, when: when };
    }
  }

  const top = {};

  for (const k of Object.keys(teams)) {
    top[k] = Object.values(teams[k]).sort((a, b) => b.round - a.round || a.when - b.when).slice(0, TOP_RUNS);
  }

  return top;
}

// ---------------------------------------------------------------------------------------------
// PLAY's FEATURED list in the game (v1.17 on), from the Featured tab: the helpers pass it to the game
// with the records, so it changes for everyone within a minute or so, no update or redeploy (only a
// change to this code needs a redeploy). No Featured tab: the game shows its own built-in list.
//   Columns A-C: Room, Zone, Words (optional: the text beside it in the game; empty = the game's own).
//     The rows come first, in order. A room or zone a player's version doesn't have yet is left out
//     for them (a new map's room before they update).
//   F1 Auto fill (tick box): fill the rest with the most popular rooms and zones of the last
//     FEATURED_DAYS days (worked out once a day). F2 Rooms shown: how many in all (10).
// BFR > Featured rooms: show the list the game gets: the list as it is now, auto picks marked.
const FEATURED = 'Featured';
// The list as it was in v1.17, for a new tab.
const FEATURED_START = [['C-D Street', 'Olympia Side'], ['Mob - M14 Side', 'Default'], ['Garage', 'Alley'],
  ['Green House', 'House Only'], ['Church', 'Olympia Side'], ['Corridor', 'Default'], ['Corridor', 'M14 Side'],
  ['Shaft', 'Default'], ['Yellow House', 'Default'], ['Candy Shop', 'Double Side']];
const FEATURED_DAYS = 30;
// Not counted among a room's players for auto fill: whoever tests every room (it would make every
// room look played).
const FEATURED_SKIP = ['bledder'];

function setUpFeatured() {
  const ss = SpreadsheetApp.getActive();
  let tab = ss.getSheetByName(FEATURED);

  if (tab) {
    ss.setActiveSheet(tab);
    SpreadsheetApp.getUi().alert('The Featured tab is already there.');
    return;
  }

  tab = ss.insertSheet(FEATURED);
  const names = [];
  const zones = [];

  for (const m of MAPS) {
    for (const r of m.rooms) {
      names.push(r[1]);
      r[2].forEach((z) => zones.includes(z) || zones.push(z));
    }
  }

  tab.getRange(1, 1, 1, 3).setValues([['Room', 'Zone', 'Words (optional)']]).setFontWeight('bold');
  tab.getRange(2, 1, FEATURED_START.length, 2).setValues(FEATURED_START);
  tab.getRange(2, 1, 40, 1).setDataValidation(SpreadsheetApp.newDataValidation().requireValueInList(names, true).setAllowInvalid(true).build());
  tab.getRange(2, 2, 40, 1).setDataValidation(SpreadsheetApp.newDataValidation().requireValueInList(zones, true).setAllowInvalid(true).build());
  tab.getRange('E1:E2').setValues([['Auto fill'], ['Rooms shown']]).setFontWeight('bold');
  tab.getRange('F1').insertCheckboxes().setValue(false);
  tab.getRange('F2').setValue(10);
  tab.getRange('E4:E8').setValues([
    ['The game\'s PLAY > FEATURED list, top to bottom. Changes reach players within a minute or so.'],
    ['Words: what the game shows beside it (empty: the game\'s own words).'],
    ['Auto fill ticked: after these rows, the most popular rooms and zones of the last ' + FEATURED_DAYS + ' days, up to Rooms shown.'],
    ['A room or zone someone\'s version doesn\'t have yet is left out for them.'],
    ['BFR > Featured rooms: show the list the game gets.']]).setFontColor(GREY);
  tab.setColumnWidth(1, 160);
  tab.setColumnWidth(2, 140);
  tab.setColumnWidth(3, 420);
  tab.setColumnWidth(5, 110);
  tab.setFrozenRows(1);
  ss.setActiveSheet(tab);
}

function previewFeatured() {
  const list = featured_();
  const ui = SpreadsheetApp.getUi();

  if (!list) {
    ui.alert('No Featured tab: the game shows its own built-in list. BFR > Featured rooms: set up the tab.');
    return;
  }

  const name = (id) => roomNameOf_(id, id);
  ui.alert('PLAY > FEATURED', list.map((f, i) => (i + 1) + '. ' + name(f.room) + ' - ' + f.zone + (f.auto ? '  (auto)' : '') +
    (f.desc ? '\n     "' + f.desc + '"' : '')).join('\n') || 'Empty: the game shows its own built-in list.', ui.ButtonSet.OK);
}

// A room as typed on the Featured tab (its name, or its id): its id, or '' if it isn't one.
function featuredRoom_(v) {
  const s = String(v || '').trim().toLowerCase();

  for (const m of MAPS) {
    for (const r of m.rooms) {
      if (r[0] === s || r[1].toLowerCase() === s) {
        return r[0];
      }
    }
  }

  // (A room this code doesn't know yet, by its id: passed on, for the versions that have it.)
  return /^[a-z0-9_]+$/.test(s) ? s : '';
}

// A zone as typed: as MAPS spells it, or as typed for a room this code doesn't know.
function featuredZone_(room, v) {
  const z = zoneOf_(room, String(v || '').trim() || 'Default');

  for (const m of MAPS) {
    for (const r of m.rooms) {
      if (r[0] === room) {
        return r[2].find((x) => x.toLowerCase() === z.toLowerCase()) || '';
      }
    }
  }

  return z;
}

// The list for the game ([{ room, zone, desc?, auto? }]), or null with no Featured tab.
function featured_() {
  const tab = SpreadsheetApp.getActive().getSheetByName(FEATURED);

  if (!tab) {
    return null;
  }

  const values = tab.getDataRange().getValues();
  const auto = values.length > 0 && values[0][5] === true;
  const shown = Math.max(1, Math.min(20, Math.floor(Number(values.length > 1 ? values[1][5] : 0)) || 10));
  const list = [];
  const seen = {};
  const add = (room, zone, words, picked) => {
    if (!room || !zone || seen[room + '|' + zone] || list.length >= shown) {
      return;
    }

    seen[room + '|' + zone] = true;
    const f = { room: room, zone: zone };

    if (words) {
      f.desc = String(words).replace(/\s+/g, ' ').trim().slice(0, 200);
    }

    if (picked) {
      f.auto = true;
    }

    list.push(f);
  };

  for (const row of values.slice(1)) {
    const room = featuredRoom_(row[0]);

    if (room) {
      add(room, featuredZone_(room, row[1]), String(row[2] || '').trim(), false);
    }
  }

  if (auto) {
    for (const p of popular_(runsTab_())) {
      add(p.room, p.zone, '', true);
    }
  }

  return list;
}

// Each room and zone by how popular it was over the FEATURED_DAYS days before today (so auto fill moves
// once a day, not with every run): each measure scaled by the busiest, then weighted. Players other than
// FEATURED_SKIP weigh most (a room people come back to and bring others to), then teams, days played,
// hours played, runs, runs this last week, and player counts played.
function popular_(runs) {
  const day = 86400000;
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  const end = today.getTime();
  const from = end - FEATURED_DAYS * day;
  const g = {};

  for (const row of runs.getDataRange().getValues().slice(1)) {
    const [, zone, players, , names, , date, ms, room] = row;
    const when = new Date(date).getTime() || 0;

    if (!room || !zone || when < from || when >= end) {
      continue;
    }

    const z = zoneOf_(String(room), String(zone));
    const k = key_(String(room), z, 0);
    const d = g[k] || (g[k] = { room: String(room), zone: z, runs: 0, others: {}, teams: {}, days: {}, ms: 0, recent: 0, sizes: {} });
    const list = String(names).split(',').map((n) => n.trim().toLowerCase()).filter((n) => n);
    d.runs++;
    list.forEach((n) => FEATURED_SKIP.includes(n) || (d.others[n] = true));
    d.teams[list.slice().sort().join(',')] = true;
    d.days[Math.floor(when / day)] = true;
    d.ms += Number(ms) || 0;
    d.recent += end - when <= 7 * day ? 1 : 0;
    d.sizes[Number(players)] = true;
  }

  const n = (o) => Object.keys(o).length;
  const measures = [[0.30, (d) => n(d.others)], [0.15, (d) => n(d.teams)], [0.15, (d) => n(d.days)],
    [0.15, (d) => d.ms], [0.10, (d) => d.runs], [0.10, (d) => d.recent], [0.05, (d) => n(d.sizes)]];
  const all = Object.values(g);
  const top = measures.map((m) => Math.max(0, ...all.map(m[1])) || 1);
  all.forEach((d) => {
    d.score = measures.reduce((s, m, i) => s + m[0] * m[1](d) / top[i], 0);
  });

  return all.sort((a, b) => b.score - a.score || (a.room + a.zone).localeCompare(b.room + b.zone));
}

// Deletes the runs past the best KEEP for each room, zone and player count, in the same order as
// records_ (the highest round, then whoever got it first). Rows records_ doesn't count are left alone.
// Proven runs and unverified ones are counted apart (so made-up runs can't push real ones out), and an
// unverified run whose film never came is deleted once it's too old for a film (FILM_DAYS).
function keepBest_(runs) {
  const rows = runs.getDataRange().getValues().slice(1);
  const groups = {};
  const from = filmFrom_();
  const now = Date.now();
  const gone = [];

  rows.forEach((row, i) => {
    const [, zone, players, round, names, , date, , room, , film] = row;

    if (!room || !zone || !round || Number(round) <= MIN_ROUND || coopOnly_(String(room), String(zone), Number(players))) {
      return;
    }

    const when = new Date(date).getTime() || 0;
    const pending = when >= from && String(film || '') !== 'yes';
    // (The same team as tops_ counts it: names in any order, any case.)
    const team = String(names).split(',').map((n) => n.trim().toLowerCase()).filter((n) => n).sort().join(',');

    // (A run whose film never came used to be deleted after FILM_DAYS. They stay now, as RECORD INFO's
    // top runs count them; still only the best KEEP, apart from the proven ones, so they can't push
    // those out.)
    const k = key_(String(room), zoneOf_(String(room), String(zone)), Number(players)) + (pending ? '\u0001pending' : '');
    (groups[k] = groups[k] || []).push({ row: i + 2, round: Number(round), when: when, team: team });
  });

  // Past the best KEEP, a run still stays if it's its team's best: one player with ten better runs
  // used to push everyone else's run off the sheet (and off TOP 5) the moment it was saved.
  for (const list of Object.values(groups)) {
    list.sort((a, b) => b.round - a.round || a.when - b.when || a.row - b.row);
    const teams = {};

    list.forEach((r, n) => {
      const first = !teams[r.team];
      teams[r.team] = true;

      if (n >= KEEP && !first) {
        gone.push(r.row);
      }
    });
  }

  // From the bottom up, so the rows above keep their numbers.
  gone.sort((a, b) => b - a).forEach((r) => runs.deleteRow(r));
}

// The tab a room's runs go on: its map in MAPS, else the map the game sent.
function mapOf_(room, sent) {
  for (const m of MAPS) {
    if (m.rooms.some((r) => r[0] === room)) {
      return m.name;
    }
  }

  return sent || OTHER_MAP;
}

function runsTab_() {
  const book = SpreadsheetApp.getActiveSpreadsheet();
  return book.getSheetByName(RUNS) || setUp().getSheetByName(RUNS);
}

// Lays out the Runs tab and the Records tab. Safe to run again: runs already on the Runs tab are kept.
function setUp() {
  const book = SpreadsheetApp.getActiveSpreadsheet();
  let runs = book.getSheetByName(RUNS);

  if (!runs) {
    runs = book.insertSheet(RUNS);
  }

  layOutRuns_(runs);

  // (Older runs from before the Map column get theirs, and a default saved under its old name is
  // called Default.)
  const last = runs.getLastRow();
  const maps = MAPS.map((m) => m.name).concat(OTHER_MAP);

  if (last > 1) {
    const zones = runs.getRange(2, 2, last - 1, 1).getValues();
    const ids = runs.getRange(2, 9, last - 1, 1).getValues();
    // (Rooms renamed since, like the Candy Store that is now the Candy Shop, get their new name.)
    const names = runs.getRange(2, 1, last - 1, 1).getValues();
    runs.getRange(2, 1, last - 1, 1).setValues(names.map(([n], i) => [roomNameOf_(String(ids[i][0]), n)]));
    runs.getRange(2, 2, last - 1, 1).setValues(zones.map(([z], i) => {
      const zone = zoneOf_(String(ids[i][0]), String(z));
      return [zone === String(z) ? z : "'" + zone];
    }));

    const cells = runs.getRange(2, 9, last - 1, 2).getValues();
    const fixed = cells.map(([room, map]) => (room ? mapOf_(String(room), String(map || '')) : ''));
    runs.getRange(2, 10, last - 1, 1).setValues(fixed.map((m) => [m ? "'" + m : '']));
    fixed.forEach((m) => m && maps.push(m));
  }

  keepBest_(runs);
  // (The record films' folder; run from the editor, this is also when Google asks for Drive access.)
  filmFolder_();
  renameOldFilms_();

  // The old tab for each map is replaced by the one Records tab.
  for (const name of maps) {
    const old = book.getSheetByName(name);

    if (old && name !== RUNS && name !== RECORDS) {
      book.deleteSheet(old);
    }
  }

  refresh_();
  book.setActiveSheet(book.getSheetByName(RECORDS));
  return book;
}

// Films kept under a zone's old name (OLD_ZONES: bfr_wr_garage_backlot_1p) are kept under its new one
// (bfr_wr_garage_alley_1p), so a record keeps its film after the rename. Run by setUp.
function renameOldFilms_() {
  const props = PropertiesService.getScriptProperties();
  const all = props.getProperties();

  for (const room of Object.keys(OLD_ZONES)) {
    for (const old of Object.keys(OLD_ZONES[room])) {
      for (let p = 1; p <= 8; p++) {
        const from = 'film:' + filmName_(room, old, p);
        const to = 'film:' + filmName_(room, OLD_ZONES[room][old], p);

        if (all[from] && !all[to]) {
          props.setProperty(to, all[from]);
          props.deleteProperty(from);
        }
      }
    }
  }
}

// BFR > Remove 3-4 player runs that ended on their round 15 start: from beta 1.0, 3 and 4 players start
// every room but the Shaft on round 15 and have to get past it for a record. Older runs of 3-4 players
// that ended on round 15 in a room that already started them there were never past their start, so they
// go. Not Mob - M14 Side (it started everyone on 10 then), the Shaft (always 10) or Top Barn (10 then too,
// with no Double Tap). Lists them and asks first.
function removeStartRoundRuns() {
  const ui = SpreadsheetApp.getUi();
  const runs = runsTab_();
  const last = runs.getLastRow();

  if (last < 2) {
    ui.alert('No runs.');
    return;
  }

  const keep = ['cellblock', 'shaft', 'topbarn'];
  const rows = runs.getRange(2, 1, last - 1, 9).getValues();
  const found = [];

  rows.forEach(([roomName, zone, players, round, names, , , , room], i) => {
    if (Number(players) >= 3 && Number(round) === 15 && keep.indexOf(String(room)) < 0) {
      found.push({ row: i + 2, text: roomName + ' - ' + zone + ', ' + players + 'p, round 15: ' + names });
    }
  });

  if (!found.length) {
    ui.alert('No 3-4 player runs ended on round 15.');
    return;
  }

  const ok = ui.alert('Remove these ' + found.length + ' runs?', found.map((f) => f.text).join('\n'), ui.ButtonSet.YES_NO);

  if (ok !== ui.Button.YES) {
    return;
  }

  // (From the bottom up, so the rows above keep their numbers.)
  found.reverse().forEach((f) => runs.deleteRow(f.row));
  refresh_();
  ui.alert('Removed ' + found.length + ' runs.');
}

// BFR > Remove runs with no film: deletes every run on the Runs tab that has no Theater film (its Film
// cell isn't "yes" and no kept film matches it), so only proven runs can be records. Runs from the last
// FILM_GRACE_HOURS are left alone: their film may still be on its way. Lists them and asks first.
function removeFilmlessRuns() {
  const ui = SpreadsheetApp.getUi();
  const runs = runsTab_();
  const last = runs.getLastRow();

  if (last < 2) {
    ui.alert('No runs.');
    return;
  }

  const films = films_();
  const now = Date.now();
  const rows = runs.getRange(2, 1, last - 1, 11).getValues();
  const found = [];

  rows.forEach(([roomName, zone, players, round, names, , date, ms, room, , film], i) => {
    if (!room || String(film || '') === 'yes') {
      return;
    }

    const when = new Date(date).getTime() || 0;

    if (now - when < FILM_GRACE_HOURS * 3600000) {
      return;
    }

    // (A film kept from before the Film column: it still counts.)
    const run = { room: String(room), zone: zoneOf_(String(room), String(zone)), players: Number(players),
      round: Number(round), ms: Number(ms), names: String(names) };
    const kept = filmFor_(run, films);

    if (kept && driveFile_(kept.demo)) {
      return;
    }

    found.push({ row: i + 2, text: roomName + ' - ' + zone + ', ' + players + 'p, round ' + round + ': ' + names });
  });

  if (!found.length) {
    ui.alert('Every run has its film.');
    return;
  }

  // (A long list is cut short in the box; the count is the whole of it.)
  const list = found.slice(0, 40).map((f) => f.text).join('\n') + (found.length > 40 ? '\n...and ' + (found.length - 40) + ' more' : '');
  const ok = ui.alert('Remove these ' + found.length + ' runs with no film?', list + '\n\nThis can\'t be undone (File > Version history can bring them back).', ui.ButtonSet.YES_NO);

  if (ok !== ui.Button.YES) {
    return;
  }

  // (From the bottom up, so the rows above keep their numbers.)
  found.reverse().forEach((f) => runs.deleteRow(f.row));
  refresh_();
  ui.alert('Removed ' + found.length + ' runs.');
}

// Rebuilds the Records tab from the Runs tab: Records first, Runs last.
function refresh_() {
  const book = SpreadsheetApp.getActiveSpreadsheet();
  const runs = book.getSheetByName(RUNS);

  if (!runs) {
    return;
  }

  const best = Object.values(records_(runs));
  const rooms = roomList_(best);

  let tab = book.getSheetByName(RECORDS);

  if (!tab) {
    tab = book.insertSheet(RECORDS);
  }

  layOutRecords_(tab, rooms, best);

  if (tab.getIndex() !== 1) {
    book.setActiveSheet(tab);
    book.moveActiveSheet(1);
  }

  if (runs.getIndex() !== book.getSheets().length) {
    book.setActiveSheet(runs);
    book.moveActiveSheet(book.getSheets().length);
  }

  // (The Discord leaderboard follows. Opening or editing the sheet can't reach Discord, so those wait for
  // the next run, the hourly update, or BFR > Discord leaderboard: update now.)
  try {
    discordSync_(false);
  } catch (err) {
    console.error(err);
  }
}

// Every room (MAPS, then any the runs have that it doesn't, on the map the game sent), each with its
// zones: the ones MAPS lists, then any zone the runs have that it doesn't.
function roomList_(best) {
  const rooms = [];

  for (const m of MAPS) {
    for (const r of m.rooms) {
      rooms.push({ id: r[0], name: r[1], zones: r[2].slice(), map: m.name, colour: m.colour });
    }
  }

  for (const b of best) {
    let room = rooms.find((r) => r.id === b.room);

    if (!room) {
      const known = MAPS.find((m) => m.name === b.map);
      room = { id: b.room, name: b.roomName || b.room, zones: [], map: b.map, colour: known ? known.colour : GREY };
      rooms.push(room);
    }

    if (!room.zones.includes(b.zone)) {
      room.zones.push(b.zone);
    }
  }

  return rooms;
}

// The Records tab: a title, the list of rooms by map (links), then each map: its row heads its columns
// (1 to 4 players); each room is a row with its Default records, and a row under it for each other zone. A record shows
// its round and names, with the game time and date in its note.
function layOutRecords_(tab, rooms, best) {
  const most = best.reduce((n, b) => Math.max(n, b.players), 4);
  const cols = 1 + most;
  const values = [];
  const style = { title: [], sub: [], index: [], gap: [], map: [], room: [], zone: [], line: [] };
  const records = [];  // [row, col, record, colour]
  const empties = [];  // [row, col]
  const coop = [];     // [row, col]: co-op only zones' 1 Player cells
  const defaults = []; // rows of a room's Default (the records that matter most): highlighted
  const anchors = {};  // room id -> its row
  const maps = {};     // row of a map heading -> its colour

  const t = (s) => "'" + s;
  const add = (row, kind) => {
    values.push(row.concat(Array(cols - row.length).fill('')));
    style[kind].push(values.length);
    return values.length;
  };

  // The records of one zone across the player counts, on row r.
  const fill = (r, room, zone) => {
    for (let p = 1; p <= most; p++) {
      const b = best.find((x) => x.room === room.id && x.zone === zone && x.players === p);

      if (coopOnly_(room.id, zone, p)) {
        values[r - 1][p] = 'Co-op only';
        coop.push([r, p + 1]);
      } else if (b) {
        records.push([r, p + 1, b, room.colour]);
      } else {
        values[r - 1][p] = '—';
        empties.push([r, p + 1]);
      }
    }
  };

  add([t('BFR World Records')], 'title');
  const count = best.length;
  add([(count ? count + (count === 1 ? ' world record' : ' world records') : 'No world records yet')
    + '. The highest round past 10 wins; a tie goes to whoever got it first. Hover over a record for its game time and date.'], 'sub');
  add([''], 'gap');

  // Each map with its rooms, in MAPS order (any other map after).
  const sections = rooms.map((r) => r.map).filter((m, i, all) => all.indexOf(m) === i)
    .map((m) => [m, rooms.filter((r) => r.map === m)]);
  const indexRows = sections.map((s) => add([t(s[0])], 'index'));

  for (const [mapName, mapRooms] of sections) {
    add([''], 'gap');
    const heads = [t(mapName)];

    for (let p = 1; p <= most; p++) {
      heads.push(p === 1 ? '1 Player' : p + ' Players');
    }

    maps[add(heads, 'map')] = mapRooms[0].colour;

    for (const room of mapRooms) {
      // The room's row has its Default records (or its only zone's), next to its name; each other zone
      // is a row under it.
      const own = room.zones.includes('Default') ? 'Default' : (room.zones.length === 1 ? room.zones[0] : null);
      const r = add([t(room.name)], 'room');
      anchors[room.id] = r;

      if (own) {
        style.line.push(r);
        fill(r, room, own);

        if (own === 'Default') {
          defaults.push(r);
        }
      }

      for (const zone of room.zones) {
        if (zone === own) {
          continue;
        }

        const z = add([t('      ' + zone)], 'zone');
        style.line.push(z);
        fill(z, room, zone);
      }
    }
  }

  // Clear the tab and size it.
  const rows = values.length;
  tab.getRange(1, 1, tab.getMaxRows(), tab.getMaxColumns()).breakApart();
  tab.clear();
  tab.clearNotes();
  tab.getBandings().forEach((b) => b.remove());
  tab.setTabColor(GOLD);

  if (tab.getMaxColumns() < cols) {
    tab.insertColumnsAfter(tab.getMaxColumns(), cols - tab.getMaxColumns());
  }

  trimColumns_(tab, cols);

  if (tab.getMaxRows() < rows + 5) {
    tab.insertRowsAfter(tab.getMaxRows(), rows + 5 - tab.getMaxRows());
  } else if (tab.getMaxRows() > rows + 20) {
    tab.deleteRows(rows + 21, tab.getMaxRows() - rows - 20);
  }

  const all = tab.getRange(1, 1, rows, cols);
  all.setValues(values).setFontFamily(FONT).setFontSize(11).setFontColor(DARK).setVerticalAlignment('middle');
  tab.getRange(1, 2, rows, most).setHorizontalAlignment('center');
  tab.setRowHeights(1, rows, 26);

  const ranges = (list, from, width) => list.map((r) => tab.getRange(r, from, 1, width).getA1Notation());
  const whole = (list) => ranges(list, 1, cols);
  const each = (list, fn) => list.length && fn(tab.getRangeList(list));

  // The title and the line under it.
  tab.getRange(style.title[0], 1, 1, cols).merge().setFontSize(24).setFontWeight('bold').setHorizontalAlignment('left');
  tab.setRowHeight(style.title[0], 50);
  tab.getRange(style.sub[0], 1, 1, cols).merge().setFontSize(10).setFontStyle('italic').setFontColor(GREY)
    .setHorizontalAlignment('left');
  style.gap.forEach((r) => tab.setRowHeight(r, 14));

  // The list of rooms, a line per map: each name a link to its row.
  sections.forEach(([title, list], i) => {
    const r = indexRows[i];
    tab.getRange(r, 2, 1, cols - 1).merge().setHorizontalAlignment('left').setWrap(true).setFontWeight('bold');
    tab.getRange(r, 1).setFontWeight('bold').setFontColor(GREY);
    let text = '';
    const links = [];

    for (const room of list) {
      if (text) {
        text += '   ·   ';
      }

      links.push([text.length, text.length + room.name.length, '#gid=' + tab.getSheetId() + '&range=A' + anchors[room.id]]);
      text += room.name;
    }

    const rich = SpreadsheetApp.newRichTextValue().setText(text);
    links.forEach(([a, b, url]) => rich.setLinkUrl(a, b, url));
    tab.getRange(r, 2).setRichTextValue(rich.build());
    tab.setRowHeight(r, 30);
  });

  // Each map's heading in its colour, with the player counts.
  for (const r of style.map) {
    tab.getRange(r, 1, 1, cols).setBackground(maps[r]).setFontColor('#ffffff').setFontWeight('bold');
    tab.getRange(r, 1).setFontSize(13);
    tab.setRowHeight(r, 32);
  }

  // Rooms: bold, on grey, with their map's colour down the left.
  each(whole(style.room), (l) => l.setBackground(BAND));
  each(ranges(style.room, 1, 1), (l) => l.setFontWeight('bold').setFontSize(12));
  style.room.forEach((r) => tab.setRowHeight(r, 30));
  each(ranges(style.zone, 1, 1), (l) => l.setFontColor(DARK));
  each(whole(style.line), (l) => l.setBorder(null, null, true, null, true, null, LINE, SpreadsheetApp.BorderStyle.SOLID));
  style.line.forEach((r) => tab.setRowHeight(r, 44));

  const colourOf = (r) => maps[Object.keys(maps).map(Number).filter((m) => m < r).pop()];

  for (const r of style.room.concat(style.zone)) {
    tab.getRange(r, 1).setBorder(null, true, null, null, null, null, colourOf(r), SpreadsheetApp.BorderStyle.SOLID_THICK);
  }

  // Each room's own row (its Default): on a light tint of its map's colour.
  for (const r of defaults) {
    tab.getRange(r, 1, 1, cols).setBackground(tint_(colourOf(r), 0.9));
  }

  each(empties.map(([r, c]) => tab.getRange(r, c).getA1Notation()), (l) => l.setFontColor(LIGHT));
  each(coop.map(([r, c]) => tab.getRange(r, c).getA1Notation()), (l) => l.setFontColor(LIGHT).setFontStyle('italic')
    .setFontSize(9).setBackground(BAND));

  // The records: the round big, the names under it, on a tint of the map's colour.
  const notes = values.map((row) => row.map(() => ''));

  for (const [r, c, b, colour] of records) {
    const round = 'Round ' + b.round;
    const text = round + '\n' + b.names;
    const rich = SpreadsheetApp.newRichTextValue().setText(text)
      .setTextStyle(0, round.length, SpreadsheetApp.newTextStyle().setBold(true).setFontSize(13).setForegroundColor(shade_(colour, 0.35)).build());

    if (b.names) {
      rich.setTextStyle(round.length + 1, text.length, SpreadsheetApp.newTextStyle().setFontSize(9).setForegroundColor(DARK).build());
    }

    tab.getRange(r, c).setRichTextValue(rich.build()).setBackground(tint_(colour, 0.85)).setWrap(true);

    // A Default record: a deeper tint, framed in the map's colour.
    if (defaults.includes(r)) {
      tab.getRange(r, c).setBackground(tint_(colour, 0.7))
        .setBorder(true, true, true, true, null, null, colour, SpreadsheetApp.BorderStyle.SOLID_MEDIUM);
    }
    const when = b.date instanceof Date ? b.date : new Date(b.date);
    notes[r - 1][c - 1] = 'Game time: ' + b.time + '\nSet on: '
      + Utilities.formatDate(when, Session.getScriptTimeZone(), 'MMM d, yyyy');
  }

  all.setNotes(notes);
  tab.setColumnWidth(1, ZONE_WIDTH);

  for (let c = 2; c <= cols; c++) {
    tab.setColumnWidth(c, PLAYER_WIDTH);
  }

  tab.setFrozenRows(0);
  tab.setHiddenGridlines(true);
}

// A colour mixed toward white (f 0 to 1).
function tint_(hex, f) {
  return mix_(hex, 255, f);
}

// A colour mixed toward black (f 0 to 1).
function shade_(hex, f) {
  return mix_(hex, 0, f);
}

function mix_(hex, to, f) {
  const n = parseInt(hex.slice(1), 16);
  return '#' + [16, 8, 0].map((s) => {
    const c = (n >> s) & 255;
    return Math.round(c + (to - c) * f).toString(16).padStart(2, '0');
  }).join('');
}

function layOutRuns_(tab) {
  const cols = RUN_HEADERS.length;
  const rows = Math.max(tab.getMaxRows(), 500);

  if (tab.getMaxRows() < rows) {
    tab.insertRowsAfter(tab.getMaxRows(), rows - tab.getMaxRows());
  }

  if (tab.getMaxColumns() < cols) {
    tab.insertColumnsAfter(tab.getMaxColumns(), cols - tab.getMaxColumns());
  }

  trimColumns_(tab, cols);
  tab.getRange(1, 1, 1, cols).setValues([RUN_HEADERS]);
  styleHeader_(tab.getRange(1, 1, 1, cols), [3, 4, 6, 7, 8]);

  const body = tab.getRange(2, 1, rows - 1, cols);
  body.setFontFamily(FONT).setFontSize(10).setVerticalAlignment('middle');
  centre_(tab, 2, rows - 1, [3, 4, 6, 7, 8]);
  tab.getRange(2, 4, rows - 1, 1).setFontWeight('bold');
  tab.getRange(2, 7, rows - 1, 1).setNumberFormat('yyyy-mm-dd hh:mm');
  tab.getRange(2, 8, rows - 1, 1).setNumberFormat('0');
  tab.getRange(2, 9, rows - 1, 2).setFontColor(GREY);

  widths_(tab, RUN_WIDTHS);
  tab.setFrozenRows(1);
  tab.setRowHeights(1, 1, 30);
  band_(tab.getRange(1, 1, rows, cols));
  tab.setHiddenGridlines(true);
}

function styleHeader_(range, centred) {
  range.setFontFamily(FONT).setFontSize(11).setFontWeight('bold').setFontColor('#ffffff')
    .setBackground(DARK).setVerticalAlignment('middle')
    .setBorder(null, null, true, null, null, null, GOLD, SpreadsheetApp.BorderStyle.SOLID_THICK);
  const tab = range.getSheet();

  for (let c = 1; c <= range.getNumColumns(); c++) {
    tab.getRange(range.getRow(), c).setHorizontalAlignment(centred.includes(c) ? 'center' : 'left');
  }
}

function centre_(tab, row, count, cols) {
  for (const c of cols) {
    tab.getRange(row, c, count, 1).setHorizontalAlignment('center');
  }
}

function widths_(tab, widths) {
  widths.forEach((w, i) => tab.setColumnWidth(i + 1, w));
}

// Alternating row colours under a header row; new rows are covered as they fill in.
function band_(range) {
  range.getSheet().getBandings().forEach((b) => b.remove());
  range.applyRowBanding(SpreadsheetApp.BandingTheme.LIGHT_GREY, true, false)
    .setHeaderRowColor(DARK).setFirstRowColor('#ffffff').setSecondRowColor(BAND);
}

function trimColumns_(tab, cols) {
  if (tab.getMaxColumns() > cols) {
    tab.deleteColumns(cols + 1, tab.getMaxColumns() - cols);
  }
}

function formatTime_(ms) {
  const secs = Math.floor(ms / 1000);
  const h = Math.floor(secs / 3600);
  const m = Math.floor((secs % 3600) / 60);
  const s = secs % 60;
  const mm = h > 0 ? String(m).padStart(2, '0') : String(m);
  return (h > 0 ? h + ':' : '') + mm + ':' + String(s).padStart(2, '0');
}

function text_(body) {
  return ContentService.createTextOutput(body).setMimeType(ContentService.MimeType.TEXT);
}

// ---- Discord leaderboard ----
//
// A read-only Discord channel with the world records: a heading message, then one message per room (its
// zones, 1 to 4 players each), posted by a webhook and edited in place whenever a record changes. Nothing
// changes for players: it's all from the Runs tab.
//
// Setup: in Discord, the channel's Edit Channel > Integrations > Webhooks > New Webhook > Copy Webhook URL.
// Then in the sheet, BFR > Discord leaderboard: set up, and paste it. The URL is kept in the script's
// properties (not in this code). Set up again to move the board or post it fresh.
//
// It updates when a run is saved or a film arrives, every hour (for unverified records that run out),
// and from BFR > Discord leaderboard: update now (after deleting runs by hand). Only changed rooms are
// edited. A message deleted in Discord makes the whole board post again, in order.

const DISCORD_PAGE = 'https://script.google.com/macros/s/AKfycbw13-FkHmbY6iU6sDReNgqvUWrh_cK68jHlwQuzk-E7NcP3XA-Y57Ff1b6crH-xD5KT0w/exec';
const DISCORD_HOOK = /^https:\/\/(?:ptb\.|canary\.)?discord(?:app)?\.com\/api\/webhooks\/\d+\/[\w-]+$/;

// BFR > Discord leaderboard: set up.
function setUpDiscord() {
  const ui = SpreadsheetApp.getUi();
  const props = PropertiesService.getScriptProperties();
  const answer = ui.prompt('Discord leaderboard',
    'Paste the channel\'s webhook URL (Edit Channel > Integrations > Webhooks > New Webhook > Copy Webhook URL).',
    ui.ButtonSet.OK_CANCEL);

  if (answer.getSelectedButton() !== ui.Button.OK) {
    return;
  }

  const hook = answer.getResponseText().trim();

  if (!DISCORD_HOOK.test(hook)) {
    ui.alert('That isn\'t a Discord webhook URL. It starts with https://discord.com/api/webhooks/');
    return;
  }

  // (The old board goes first, if there was one on this webhook.)
  const old = props.getProperty('discordHook');

  if (old) {
    discordClear_(old);
  }

  props.setProperty('discordHook', hook);
  props.deleteProperty('discordMsgs');

  // Every hour, for unverified records that run out with nothing else happening.
  if (!ScriptApp.getProjectTriggers().some((t) => t.getHandlerFunction() === 'updateDiscord')) {
    ScriptApp.newTrigger('updateDiscord').timeBased().everyHours(1).create();
  }

  discordSync_(true);
  ui.alert('The leaderboard is posted. It updates by itself from now on.');
}

// BFR > Discord leaderboard: update now (and the hourly trigger).
function updateDiscord() {
  // (Not while a run is being saved: that updates the board itself.)
  const lock = LockService.getScriptLock();

  if (!lock.tryLock(30000)) {
    return;
  }

  try {
    discordSync_(false);
  } finally {
    lock.releaseLock();
  }
}

// The board's messages in order: { key, body } (the body without its timestamp).
function discordMessages_() {
  const best = Object.values(records_(runsTab_()));
  const rooms = roomList_(best);
  const most = best.reduce((n, b) => Math.max(n, b.players), 4);
  const colour = (hex) => parseInt(String(hex).slice(1), 16);
  // (Names as typed: Discord's markdown characters escaped, and no one pinged: allowed_mentions.)
  const esc = (s) => String(s).slice(0, 150).replace(/([\\*_~`|>\[\]])/g, '\\$1');
  const quiet = { parse: [] };
  const count = best.length;
  const msgs = [{
    key: 'head',
    body: { username: 'BFR World Records', allowed_mentions: quiet, embeds: [{
      title: '🏆 BFR World Records',
      url: DISCORD_PAGE,
      color: colour(GOLD),
      description: (count ? count + (count === 1 ? ' world record' : ' world records') : 'No world records yet') +
        '. The highest round past 10 wins; a tie goes to whoever got it first.\n' +
        'This board updates by itself when a record is set.\n\n' +
        '[Records page, with game times and dates](' + DISCORD_PAGE + ')',
    }] },
  }];

  // A room's message: its Default (or its only zone) across the top, starred, in a quote bar, with the
  // whole word Round; then its other zones side by side (inline fields: 3 across on PC, stacked on phones),
  // with R12 for Round 12 so the names fit the narrow columns.
  for (const room of rooms) {
    let pending = false;
    const zoneLines = (zone, long) => {
      const lines = [];

      for (let p = 1; p <= most; p++) {
        const b = best.find((x) => x.room === room.id && x.zone === zone && x.players === p);
        const label = '`' + p + 'P` ';

        if (coopOnly_(room.id, zone, p)) {
          lines.push(label + '*Co-op only*');
        } else if (b) {
          lines.push(label + (long ? '**Round ' + b.round + '**  ·  ' : '**R' + b.round + '** ') + esc(b.names) + (b.pending ? ' ⏳' : ''));
          pending = pending || b.pending;
        } else {
          lines.push(label + '—');
        }
      }

      return lines;
    };
    const own = room.zones.includes('Default') ? 'Default' : (room.zones.length === 1 ? room.zones[0] : null);
    const embed = { title: room.name, color: colour(room.colour) };

    if (own) {
      embed.description = ('**⭐ ' + esc(own) + '**\n' + zoneLines(own, true).map((l) => '> ' + l).join('\n')).slice(0, 4000);
    }

    const fields = room.zones.filter((z) => z !== own).slice(0, 25)
      .map((zone) => ({ name: zone.slice(0, 256), value: zoneLines(zone, false).join('\n').slice(0, 1024), inline: true }));

    if (fields.length) {
      embed.fields = fields;
    }

    embed.footer = { text: room.map + (pending ? '   ·   ⏳ unverified until its film arrives' : '') };
    msgs.push({ key: 'room:' + room.id, body: { username: 'BFR World Records', allowed_mentions: quiet, embeds: [embed] } });
  }

  return msgs;
}

// Brings the board up to date: edits the rooms that changed, or (force, a new room, or a message gone
// from Discord) deletes the board and posts it all again in order.
function discordSync_(force) {
  const props = PropertiesService.getScriptProperties();
  const hook = props.getProperty('discordHook');

  if (!hook) {
    return;
  }

  const msgs = discordMessages_();
  const keys = msgs.map((m) => m.key);
  const hash = (body) => Utilities.base64Encode(Utilities.computeDigest(Utilities.DigestAlgorithm.MD5, JSON.stringify(body)));
  let saved = {};

  try {
    saved = JSON.parse(props.getProperty('discordMsgs') || '{}');
  } catch (err) {
  }

  let repost = force || !saved.keys || saved.keys.join('\n') !== keys.join('\n');

  if (!repost) {
    for (const m of msgs) {
      const h = hash(m.body);

      if (saved.hashes[m.key] === h) {
        continue;
      }

      if (!discordSend_(hook, 'patch', saved.ids[m.key], m.body)) {
        repost = true;
        break;
      }

      saved.hashes[m.key] = h;
      props.setProperty('discordMsgs', JSON.stringify(saved));
    }
  }

  if (!repost) {
    return;
  }

  discordClear_(hook);
  saved = { keys: keys, ids: {}, hashes: {} };

  for (const m of msgs) {
    saved.ids[m.key] = discordSend_(hook, 'post', null, m.body);
    saved.hashes[m.key] = hash(m.body);
    // (Saved as it goes: a board half posted is still deleted next time.)
    props.setProperty('discordMsgs', JSON.stringify(saved));
  }
}

// Deletes the board's messages (the ones saved for this script).
function discordClear_(hook) {
  const props = PropertiesService.getScriptProperties();
  let saved = {};

  try {
    saved = JSON.parse(props.getProperty('discordMsgs') || '{}');
  } catch (err) {
  }

  for (const id of Object.values(saved.ids || {})) {
    if (id) {
      discordSend_(hook, 'delete', id);
    }
  }

  props.deleteProperty('discordMsgs');
}

// One webhook call: 'post' gives the new message's id, 'patch' and 'delete' give true, or null if the
// message is gone. Waits out Discord's rate limit.
function discordSend_(hook, method, id, body) {
  const url = hook + (id ? '/messages/' + id : '') + (method === 'post' ? '?wait=true' : '');
  const opts = { method: method, muteHttpExceptions: true, contentType: 'application/json' };

  if (body) {
    const copy = JSON.parse(JSON.stringify(body));
    const now = new Date().toISOString();
    (copy.embeds || []).forEach((e) => { e.timestamp = now; });

    // (An edit can't change the webhook's name.)
    if (method !== 'post') {
      delete copy.username;
    }

    opts.payload = JSON.stringify(copy);
  }

  for (let tries = 0; tries < 4; tries++) {
    const res = UrlFetchApp.fetch(url, opts);
    const code = res.getResponseCode();

    if (code === 429) {
      let wait = 1;

      try {
        wait = Number(JSON.parse(res.getContentText()).retry_after) || 1;
      } catch (err) {
      }

      Utilities.sleep(Math.min(wait * 1000 + 250, 15000));
      continue;
    }

    // (Webhooks may send 5 or so a couple of seconds: a short gap between calls.)
    Utilities.sleep(350);

    if (code === 404) {
      return null;
    }

    if (code >= 300) {
      throw new Error('Discord ' + code + ': ' + res.getContentText().slice(0, 300));
    }

    return method === 'post' ? JSON.parse(res.getContentText()).id : true;
  }

  throw new Error('Discord kept saying slow down.');
}

// ---- Discord feed ----
//
// A Discord channel (any, not the leaderboard's) where the sheet posts each world record taken from
// someone (clips are not posted: players share their own in a clips channel), pinging them if their Discord is on the "Discord" tab (Name as
// the game shows it, Discord user ID: in Discord, Settings > Advanced > Developer Mode, then right-click
// them > Copy User ID). Set up from BFR > Discord feed: set up, with the channel's webhook URL.

const FEED_TAB = 'Discord';

function setUpFeed() {
  const ui = SpreadsheetApp.getUi();
  const answer = ui.prompt('Discord feed',
    'Paste the webhook URL of the channel for records taken (Edit Channel > Integrations > Webhooks > New Webhook > Copy Webhook URL). It can be the same channel as the leaderboard\'s only if nothing else is posted there: use another.',
    ui.ButtonSet.OK_CANCEL);

  if (answer.getSelectedButton() !== ui.Button.OK) {
    return;
  }

  const hook = answer.getResponseText().trim();

  if (!DISCORD_HOOK.test(hook)) {
    ui.alert('That isn\'t a Discord webhook URL. It starts with https://discord.com/api/webhooks/');
    return;
  }

  PropertiesService.getScriptProperties().setProperty('feedHook', hook);
  feedTab_();
  ui.alert('The feed is on. To ping players when their record is taken, put their game name and Discord user ID on the "Discord" tab.');
}

function stopFeed() {
  PropertiesService.getScriptProperties().deleteProperty('feedHook');
  SpreadsheetApp.getUi().alert('The Discord feed is off.');
}

// The Discord tab: Name, Discord user ID, and (hidden) who linked it: a hash of that player's records
// helper key, so only the PC that linked a name can change it. Rows typed in by hand have none.
function feedTab_() {
  const ss = SpreadsheetApp.getActive();
  let tab = ss.getSheetByName(FEED_TAB);

  if (!tab) {
    tab = ss.insertSheet(FEED_TAB);
    tab.getRange(1, 1, 1, 2).setValues([['Name (as in the game)', 'Discord user ID']]);
    styleHeader_(tab.getRange(1, 1, 1, 2), false);
    widths_(tab, [220, 220]);
    tab.setFrozenRows(1);
  }

  if (String(tab.getRange(1, 3).getValue()) !== 'Linked by') {
    tab.getRange(1, 3).setValue('Linked by');
    tab.hideColumns(3);
  }

  return tab;
}

// POST action=discord: name (as in the game), id (a Discord user ID, or empty to stop the pings), key
// (the records helper's own key). Players set it up themselves (Discord pings.bat): a name already
// linked from another PC stays theirs ("taken"); a row typed in by hand is taken over. Linking a new name
// drops the PC's old one. Replies "BFR|discord|ok", "|taken" or "|bad".
function linkDiscord_(e) {
  const p = e.parameter;
  const name = String(p.name || '').trim().slice(0, 40);
  const id = String(p.id || '').trim();

  if (!p.key || (id && (!/^\d{15,21}$/.test(id) || !name))) {
    return 'BFR|discord|bad';
  }

  const hash = clipHash_(p.key);
  const lock = LockService.getScriptLock();
  lock.waitLock(20000);

  try {
    const tab = feedTab_();
    const last = tab.getLastRow();
    const rows = last >= 2 ? tab.getRange(2, 1, last - 1, 3).getValues() : [];
    const lower = name.toLowerCase();

    if (id && rows.some((r) => String(r[0]).trim().toLowerCase() === lower && r[2] && r[2] !== hash)) {
      return 'BFR|discord|taken';
    }

    // (This PC's rows go, and a hand-typed row for the same name: replaced by the new one.)
    for (let i = rows.length - 1; i >= 0; i--) {
      const r = rows[i];

      if (r[2] === hash || (id && !r[2] && String(r[0]).trim().toLowerCase() === lower)) {
        tab.deleteRow(i + 2);
      }
    }

    // (Text, so Sheets keeps all of a long ID's digits.)
    if (id) {
      tab.appendRow(["'" + name, "'" + id, hash]);
    }
  } finally {
    lock.releaseLock();
  }

  return 'BFR|discord|ok';
}

// "BFR|discord|yes" if the name has a Discord user ID on the Discord tab, else "BFR|discord|no".
function discordOf_(name) {
  const lower = name.trim().toLowerCase();
  const tab = SpreadsheetApp.getActive().getSheetByName(FEED_TAB);

  if (!lower || !tab || tab.getLastRow() < 2) {
    return 'BFR|discord|no';
  }

  const rows = tab.getRange(2, 1, tab.getLastRow() - 1, 2).getValues();
  const found = rows.some((r) => String(r[0]).trim().toLowerCase() === lower && /^\d{15,21}$/.test(String(r[1]).trim()));
  return found ? 'BFR|discord|yes' : 'BFR|discord|no';
}

// The Discord user IDs for a run's names ("A/B" or "A|B"), from the Discord tab.
function feedPings_(names) {
  const tab = SpreadsheetApp.getActive().getSheetByName(FEED_TAB);

  if (!tab || tab.getLastRow() < 2) {
    return [];
  }

  const ids = {};

  for (const [name, id] of tab.getRange(2, 1, tab.getLastRow() - 1, 2).getValues()) {
    if (String(name).trim() && /^\d{15,21}$/.test(String(id).trim())) {
      ids[String(name).trim().toLowerCase()] = String(id).trim();
    }
  }

  const out = [];

  for (const n of String(names).split(/[|\/]/)) {
    const id = ids[n.trim().toLowerCase()];

    if (id && !out.includes(id)) {
      out.push(id);
    }
  }

  return out;
}

const feedEsc_ = (s) => String(s).slice(0, 150).replace(/([\*_~`|>\[\]@])/g, '\\$1');

function feedPost_(body) {
  const hook = PropertiesService.getScriptProperties().getProperty('feedHook');

  if (!hook) {
    return;
  }

  body.username = 'BFR';
  discordSend_(hook, 'post', null, body);
}

// The names in a record's names cell ("A|B" or "A/B").
const feedNames_ = (names) => String(names).split(/[|\/]/).map((n) => n.trim()).filter((n) => n);

function feedTaken_(before, after) {
  const players = after.players + 'P';

  // (No record there before: they placed it. No pings: nobody lost one.)
  if (!before) {
    const team = String(after.names).replace(/[|\/]/g, ' / ');
    feedPost_({
      embeds: [{
        title: '🏁 ' + feedEsc_(after.roomName) + ' / ' + feedEsc_(after.zone) + '  ·  ' + players,
        url: DISCORD_PAGE,
        color: parseInt(GOLD.slice(1), 16),
        description: '**' + feedEsc_(team) + '** placed the record with **Round ' + after.round + '**.' +
          (after.pending ? '\n⏳ Unverified until its film arrives.' : ''),
      }],
    });
    return;
  }

  const was = feedNames_(before.names);
  const winners = feedNames_(after.names).map((n) => n.toLowerCase());

  // (The same team again (in any order): it beat its own record, the user, v1.2. No pings.)
  if (was.length === winners.length && was.every((n) => winners.includes(n.toLowerCase()))) {
    const team = String(after.names).replace(/[|\/]/g, ' / ');
    // (Records go by round, a tie keeps the first, so it's always a higher round.)
    if (after.round <= before.round) {
      return;
    }

    const pushed = '** pushed their record to **Round ' + after.round + '** (from Round ' + before.round + ').';
    feedPost_({
      embeds: [{
        title: '📈 ' + feedEsc_(after.roomName) + ' / ' + feedEsc_(after.zone) + '  ·  ' + players,
        url: DISCORD_PAGE,
        color: parseInt(GOLD.slice(1), 16),
        description: '**' + feedEsc_(team) + pushed +
          (after.pending ? '\n⏳ Unverified until its film arrives.' : ''),
      }],
    });
    return;
  }

  // (Pinged: each player who lost it, solo or co-op, if they're on the Discord tab; a teammate who's in
  // the new record too isn't, and anyone not on the tab is just left out.)
  const pings = feedPings_(was.filter((n) => !winners.includes(n.toLowerCase())).join('|'));
  const old = String(before.names).replace(/\|/g, ' / ');
  const now = String(after.names).replace(/\|/g, ' / ');
  feedPost_({
    content: pings.length ? pings.map((id) => '<@' + id + '>').join(' ') + ' your record was taken.' : '',
    allowed_mentions: { users: pings },
    embeds: [{
      title: '👑 ' + feedEsc_(after.roomName) + ' / ' + feedEsc_(after.zone) + '  ·  ' + players,
      url: DISCORD_PAGE,
      color: parseInt(GOLD.slice(1), 16),
      description: '**' + feedEsc_(now) + '** took the record with **Round ' + after.round + '**.\n' +
        'It was ' + feedEsc_(old) + "'s, Round " + before.round + '.' +
        (after.pending ? '\n⏳ Unverified until its film arrives.' : ''),
    }],
  });
}

// ---- Record films ----
//
// The records helper sends a record's film (POST, action=film) with the run's fields (room, zone,
// players, round, ms, names, as for a run), the film as base64 (demo) and its .json (json). It is taken
// only when that run is the current record (round, time and names match), set in the last FILM_DAYS
// days, the record has no film yet, and the file is a Theater film no bigger than FILM_MAX. It replaces
// the older record's film for that room, zone and player count. Replies: "BFR|film|ok|<name>",
// "BFR|film|have" (this record has its film already), "BFR|film|notrecord", "BFR|film|old",
// "BFR|film|bad" (not a film, or too big), "BFR|film|error".
//
// The records page's data gives each record with a film its name and version (film: { name, v }); the
// helper asks for it with doGet ?film=<name>, answered "BFRFILM|<name>|<v>|<demo base64>|<json base64>"
// or "BFR|film|none".
//
// To remove a film (say a junk one): delete its two files from the "BFR record films" folder in Drive.
// BFR > Delete films that are no longer records clears out the rest.

// A record's film's name: bfr_wr_<room>_<zone>_<n>p, in small letters and digits (bfr_wr_corridor_m14side_1p).
function filmName_(room, zone, players) {
  const slug = (s) => String(s).toLowerCase().replace(/[^a-z0-9]/g, '');
  return 'bfr_wr_' + slug(room) + '_' + slug(zone) + '_' + players + 'p';
}

// Every film kept, by name: { demo, json (Drive file ids), round, ms, names, size, v }.
function films_() {
  const all = PropertiesService.getScriptProperties().getProperties();
  const films = {};

  for (const k of Object.keys(all)) {
    if (k.indexOf('film:') === 0) {
      try {
        films[k.slice(5)] = JSON.parse(all[k]);
      } catch (err) {
      }
    }
  }

  return films;
}

// The film kept for this record (b from records_), or null (none, or it was the older record's).
function filmFor_(b, films) {
  const f = films[filmName_(b.room, b.zone, b.players)];
  return f && f.round === b.round && f.ms === b.ms && f.names === b.names ? f : null;
}

function filmFolder_() {
  const props = PropertiesService.getScriptProperties();
  const id = props.getProperty('filmFolder');

  if (id) {
    try {
      const folder = DriveApp.getFolderById(id);

      if (!folder.isTrashed()) {
        return folder;
      }
    } catch (err) {
    }
  }

  const folder = DriveApp.createFolder(FILM_FOLDER);
  props.setProperty('filmFolder', folder.getId());
  return folder;
}

// The Drive file, or null if it was deleted.
function driveFile_(id) {
  try {
    const file = DriveApp.getFileById(id);
    return file.isTrashed() ? null : file;
  } catch (err) {
    return null;
  }
}

function trashFile_(id) {
  const file = id && driveFile_(id);

  if (file) {
    file.setTrashed(true);
  }
}

// Whether the bytes are laid out as a Theater film: chunks of [u32 compressed size, u32 size, the
// compressed data], then an 8-byte tail.
function isFilm_(bytes) {
  const n = bytes.length;
  const u32 = (o) => ((bytes[o] & 255) | ((bytes[o + 1] & 255) << 8) | ((bytes[o + 2] & 255) << 16)) + (bytes[o + 3] & 255) * 16777216;
  let o = 0;
  let chunks = 0;

  while (o + 8 <= n - 8) {
    const comp = u32(o);
    const raw = u32(o + 4);

    if (comp < 1 || raw < 1 || raw > 4 * 1024 * 1024 || o + 8 + comp > n - 8) {
      return false;
    }

    o += 8 + comp;
    chunks++;
  }

  return chunks > 0 && o === n - 8;
}

// The film's .json with only the game's own fields (short text each), or null if it isn't one.
// (bfrparts: a montage's clips' lengths in seconds, "6.2,6.3,...", so a record's montage can be skipped
// through clip by clip.)
const FILM_JSON_KEYS = ['date', 'gamemodegroup', 'gametype', 'length', 'location', 'map', 'mod', 'revision', 'server', 'timestamp', 'bfrparts'];

function filmJson_(text) {
  let data;

  try {
    data = JSON.parse(String(text || '').slice(0, 4000));
  } catch (err) {
    return null;
  }

  if (!data || typeof data !== 'object' || typeof data.map !== 'string') {
    return null;
  }

  const clean = {};

  for (const k of FILM_JSON_KEYS) {
    if (data[k] !== undefined) {
      clean[k] = String(data[k]).slice(0, 100);
    }
  }

  return JSON.stringify(clean);
}

function takeFilm_(e) {
  const run = readRun_(e);
  const p = e.parameter;

  if (!run) {
    return 'BFR|film|error';
  }

  if (String(p.demo || '').length > FILM_MAX * 4 / 3 + 16) {
    return 'BFR|film|bad';
  }

  let bytes;

  try {
    bytes = Utilities.base64Decode(String(p.demo || ''));
  } catch (err) {
    return 'BFR|film|bad';
  }

  const json = filmJson_(p.json);

  if (bytes.length < 2048 || bytes.length > FILM_MAX || !isFilm_(bytes) || !json) {
    return 'BFR|film|bad';
  }

  const lock = LockService.getScriptLock();
  lock.waitLock(20000);

  try {
    // The film's run: a row on the Runs tab with the same room, zone, players, round, time and names.
    const tab = runsTab_();
    const rows = tab.getDataRange().getValues();
    let at = -1;

    for (let i = 1; i < rows.length; i++) {
      const [, zone, players, round, names, , , ms, room] = rows[i];

      if (String(room) === run.room && zoneOf_(String(room), String(zone)) === run.zone && Number(players) === run.players &&
          Number(round) === run.round && Number(ms) === run.ms && String(names) === run.names) {
        at = i;
        break;
      }
    }

    if (at < 0) {
      return 'BFR|film|notrecord';
    }

    const when = new Date(rows[at][6]).getTime() || 0;
    const best = { room: run.room, zone: run.zone, players: run.players, round: run.round, ms: run.ms, names: run.names, when: when };

    // (Only for a run no proven run beats: the record, or the one that is once an unverified run above
    // it runs out of time.)
    const solid = records_(tab, true)[key_(run.room, run.zone, run.players)];
    const isSolid = solid && solid.round === run.round && solid.ms === run.ms && solid.names === run.names;

    if (solid && !isSolid && (solid.round > run.round || (solid.round === run.round && solid.when <= when))) {
      return 'BFR|film|notrecord';
    }

    if (Date.now() - when > FILM_DAYS * 86400000) {
      return 'BFR|film|old';
    }

    // The film has to be of that run: the mod's, on the room's map, at least as long as the game, and
    // finished before the run got here (and not long before: a run can be sent late).
    const info = JSON.parse(json);
    const length = /^(\d+)H (\d+)M (\d+)S$/.exec(String(info.length || ''));
    const seconds = length ? Number(length[1]) * 3600 + Number(length[2]) * 60 + Number(length[3]) : -1;
    const ended = Number(info.timestamp) * 1000;

    if (String(info.mod || '').indexOf('zm_bfr') < 0 || (ROOM_MAPS[run.room] && info.map !== ROOM_MAPS[run.room]) ||
        seconds < Math.floor(run.ms / 1000) - 5 || !(ended <= when + 600000) || !(ended >= when - (FILM_DAYS + 1) * 86400000)) {
      return 'BFR|film|bad';
    }

    const name = filmName_(best.room, best.zone, best.players);
    const films = films_();
    const have = filmFor_(best, films);

    if (have && driveFile_(have.demo)) {
      if (String(rows[at][10] || '') !== 'yes') {
        tab.getRange(at + 1, 11).setValue('yes');
      }

      return 'BFR|film|have';
    }

    const folder = filmFolder_();
    const demoFile = folder.createFile(Utilities.newBlob(bytes, 'application/octet-stream', name + '.demo'));
    const jsonFile = folder.createFile(Utilities.newBlob(json, 'application/json', name + '.json'));
    const old = films[name];

    if (old) {
      trashFile_(old.demo);
      trashFile_(old.json);
    }

    PropertiesService.getScriptProperties().setProperty('film:' + name, JSON.stringify({
      demo: demoFile.getId(), json: jsonFile.getId(), round: best.round, ms: best.ms, names: best.names,
      size: bytes.length, v: String(Date.now()),
    }));
    // (The run is proven from here on, whatever happens to its film later.)
    tab.getRange(at + 1, 11).setValue('yes');

    try {
      refresh_();
    } catch (err) {
      console.error(err);
    }

    return 'BFR|film|ok|' + name;
  } finally {
    lock.releaseLock();
  }
}

function giveFilm_(name) {
  if (/^bfr_wrm_[a-z0-9]+_[a-z0-9]+_\d+p$/.test(name)) {
    return giveMontage_(name);
  }

  if (!/^bfr_wr_[a-z0-9]+_[a-z0-9]+_\d+p$/.test(name)) {
    return 'BFR|film|none';
  }

  const films = films_();
  const best = Object.values(records_(runsTab_())).find((b) => filmName_(b.room, b.zone, b.players) === name);
  const f = best && filmFor_(best, films);
  const demo = f && driveFile_(f.demo);
  const json = f && driveFile_(f.json);

  if (!demo || !json) {
    return 'BFR|film|none';
  }

  return ['BFRFILM', name, f.v, Utilities.base64Encode(demo.getBlob().getBytes()),
    Utilities.base64Encode(json.getBlob().getBytes())].join('|');
}

// BFR > Delete films that are no longer records: moves to the Drive bin every film that isn't the
// current record's (and any file in the folder that isn't a kept film).
function tidyFilms() {
  const props = PropertiesService.getScriptProperties();
  const films = films_();
  const keep = {};

  // (The record's, and the best proven run's: under an unverified record, that one's film is the one
  // kept, until the record's own comes.)
  for (const b of Object.values(records_(runsTab_())).concat(Object.values(records_(runsTab_(), true)))) {
    const f = filmFor_(b, films);

    if (f && driveFile_(f.demo) && driveFile_(f.json)) {
      keep[filmName_(b.room, b.zone, b.players)] = f;
    }
  }

  const ids = {};

  for (const name of Object.keys(films)) {
    if (keep[name]) {
      ids[keep[name].demo] = 1;
      ids[keep[name].json] = 1;
    } else {
      trashFile_(films[name].demo);
      trashFile_(films[name].json);
      props.deleteProperty('film:' + name);
    }
  }

  const files = filmFolder_().getFiles();

  while (files.hasNext()) {
    const file = files.next();

    if (!ids[file.getId()]) {
      file.setTrashed(true);
    }
  }

  try {
    tidyMontages_();
  } catch (err) {
    console.error(err);
  }
}

// The records page (doGet with no run): PAGE_HTML with the records in it.
// ---- Shared films ----
//
// In co-op only the host's game records a film, so the host's records helper shares the film of every
// co-op game with the players who were in it. POST action=share: id (the game's run
// id), host (the host's game name), names ("a, b, c": everyone in the game), room, roomname, zone,
// players, round, film (the film's own name, as the host's demos folder has it), demo (base64), json.
// Replies "BFR|share|ok", "BFR|share|have" (already shared), "BFR|share|none" (no one else to share it
// with), "BFR|share|bad", "BFR|share|error".
// Each player's helper asks GET shared=<their name>: one line per film for them they haven't got,
// "BFRSHARE|id|film|room|zone|players|round|host", or "BFRSHARE|none"; downloads one with
// GET sharefilm=<id>&who=<their name> ("BFRFILM|film|id|demo|json", as giveFilm_, or "BFR|share|none");
// then POST action=sharegot (id, who). Once every player has it, or after SHARE_DAYS, its files go.
// The files are kept in a private Drive folder, SHARE_FOLDER; each share is a script property share:<id>.
const SHARE_FOLDER = 'BFR shared films';
const SHARE_DAYS = 7;

// A name as both sides compare it: no clan tag in front, no case.
const shareName_ = (s) => String(s || '').replace(/^\[[^\]]*\]\s*/, '').trim().toLowerCase();

function shareFolder_() {
  const props = PropertiesService.getScriptProperties();
  const id = props.getProperty('shareFolder');

  if (id) {
    try {
      const folder = DriveApp.getFolderById(id);

      if (!folder.isTrashed()) {
        return folder;
      }
    } catch (err) {
    }
  }

  const folder = DriveApp.createFolder(SHARE_FOLDER);
  props.setProperty('shareFolder', folder.getId());
  return folder;
}

// Every share, by id (those past SHARE_DAYS go, files and all).
function shares_() {
  const props = PropertiesService.getScriptProperties();
  const all = props.getProperties();
  const out = {};
  const old = Date.now() - SHARE_DAYS * 86400000;

  for (const key of Object.keys(all)) {
    if (key.indexOf('share:') !== 0) {
      continue;
    }

    let s;

    try {
      s = JSON.parse(all[key]);
    } catch (err) {
      props.deleteProperty(key);
      continue;
    }

    if (!s || !(s.time > old)) {
      dropShare_(key.slice(6), s);
      continue;
    }

    out[key.slice(6)] = s;
  }

  return out;
}

function dropShare_(id, s) {
  if (s) {
    trashFile_(s.demo);
    trashFile_(s.json);
  }

  PropertiesService.getScriptProperties().deleteProperty('share:' + id);
}

const shareId_ = (s) => String(s || '').replace(/[^0-9A-Za-z_-]/g, '').slice(0, 40);

function takeShare_(e) {
  const p = e.parameter;
  const id = shareId_(p.id);
  const film = String(p.film || '');
  const host = shareName_(p.host);
  const round = parseInt(p.round, 10) || 0;

  if (!id || !/^[a-z]+_zm_[a-z]+_\d+_\d+_\d{4}_\d+_\d+$/.test(film) || round < 1) {
    return 'BFR|share|bad';
  }

  const names = String(p.names || '').split(/\s*[,|]\s*/).map(shareName_).filter((n) => n);
  const to = names.filter((n, i) => n !== host && names.indexOf(n) === i).slice(0, 7);

  if (to.length === 0) {
    return 'BFR|share|none';
  }

  if (String(p.demo || '').length > FILM_MAX * 4 / 3 + 16) {
    return 'BFR|share|bad';
  }

  let bytes;

  try {
    bytes = Utilities.base64Decode(String(p.demo || ''));
  } catch (err) {
    return 'BFR|share|bad';
  }

  const json = filmJson_(p.json);

  if (bytes.length < 2048 || bytes.length > FILM_MAX || !isFilm_(bytes) || !json) {
    return 'BFR|share|bad';
  }

  const lock = LockService.getScriptLock();
  lock.waitLock(20000);

  try {
    const props = PropertiesService.getScriptProperties();

    if (props.getProperty('share:' + id)) {
      return 'BFR|share|have';
    }

    const folder = shareFolder_();
    const demo = folder.createFile(Utilities.newBlob(bytes, 'application/octet-stream', film + '.demo'));
    const jsonFile = folder.createFile(Utilities.newBlob(json, 'application/json', film + '.json'));
    const clean = (s) => String(s || '').replace(/[|\r\n]/g, ' ').slice(0, 40);
    props.setProperty('share:' + id, JSON.stringify({
      film: film, room: clean(p.room), zone: clean(p.zone), players: parseInt(p.players, 10) || 0,
      round: round, host: clean(p.host), to: to, got: [], demo: demo.getId(), json: jsonFile.getId(),
      time: Date.now()
    }));
  } catch (err) {
    console.error(err);
    return 'BFR|share|error';
  } finally {
    lock.releaseLock();
  }

  return 'BFR|share|ok';
}

function listShares_(who) {
  const me = shareName_(who);

  if (!me) {
    return 'BFRSHARE|none';
  }

  const lines = [];
  const all = shares_();

  for (const id of Object.keys(all)) {
    const s = all[id];

    if (s.to.indexOf(me) >= 0 && s.got.indexOf(me) < 0) {
      lines.push(['BFRSHARE', id, s.film, s.room, s.zone, s.players, s.round, s.host].join('|'));
    }
  }

  return lines.length ? lines.join('\n') : 'BFRSHARE|none';
}

function giveShare_(id, who) {
  const s = shares_()[shareId_(id)];
  const me = shareName_(who);
  const demo = s && s.to.indexOf(me) >= 0 && driveFile_(s.demo);
  const json = demo && driveFile_(s.json);

  if (!demo || !json) {
    return 'BFR|share|none';
  }

  return ['BFRFILM', s.film, shareId_(id), Utilities.base64Encode(demo.getBlob().getBytes()),
    Utilities.base64Encode(json.getBlob().getBytes())].join('|');
}

function gotShare_(e) {
  const id = shareId_(e.parameter.id);
  const me = shareName_(e.parameter.who);
  const lock = LockService.getScriptLock();
  lock.waitLock(10000);

  try {
    const props = PropertiesService.getScriptProperties();
    const text = props.getProperty('share:' + id);

    if (!text) {
      return 'BFR|share|none';
    }

    const s = JSON.parse(text);

    if (s.to.indexOf(me) < 0) {
      return 'BFR|share|none';
    }

    if (s.got.indexOf(me) < 0) {
      s.got.push(me);
    }

    // (Everyone has it: it goes from Drive.)
    if (s.to.every((n) => s.got.indexOf(n) >= 0)) {
      dropShare_(id, s);
    } else {
      props.setProperty('share:' + id, JSON.stringify(s));
    }
  } finally {
    lock.releaseLock();
  }

  return 'BFR|share|ok';
}

// ---- Record montages ----
//
// A montage is a short film a record's player made from the record's film in Theater: the best moments
// joined by the game itself (its own clip file), cutting straight from one to the next. The records helper
// posts one (POST, action=montage) with id and key (as a clip's), title, author, the record's room, zone,
// players, round and names, the film as base64 (demo) and its .json (json). It is taken only while that
// is the record (round and names match), and it's a Theater film of the room's map from the mod, no longer
// than MONTAGE_SECS and no bigger than MONTAGE_MAX. One montage a record: a new one replaces the one
// before, unless that was posted by someone else (only its own key can replace it or take it off;
// a new record clears it). Replies: "BFR|montage|ok", "BFR|montage|notrecord", "BFR|montage|taken",
// "BFR|montage|bad", "BFR|montage|error". POST action=unmontage (id, key, room, zone, players) takes it
// off: "BFR|montage|ok" or "BFR|montage|none".
//
// The records page's data gives each record with a montage montage: { name, v, id, title, author }; the
// helper downloads it as it does a record's film (doGet ?film=<name>, name bfr_wrm_<room>_<zone>_<n>p).
// The files are kept in a private Drive folder, MONTAGE_FOLDER. To remove one: delete its two files there.
const MONTAGE_FOLDER = 'BFR record montages';
const MONTAGE_MAX = 10 * 1024 * 1024;
const MONTAGE_SECS = 600;

function montageName_(room, zone, players) {
  const slug = (s) => String(s).toLowerCase().replace(/[^a-z0-9]/g, '');
  return 'bfr_wrm_' + slug(room) + '_' + slug(zone) + '_' + players + 'p';
}

// Every montage kept, by name: { demo, json (Drive file ids), round, names, hash, id, title, author, size, v }.
function montages_() {
  const all = PropertiesService.getScriptProperties().getProperties();
  const list = {};

  for (const k of Object.keys(all)) {
    if (k.indexOf('montage:') === 0) {
      try {
        list[k.slice(8)] = JSON.parse(all[k]);
      } catch (err) {
      }
    }
  }

  return list;
}

// The montage kept for this record (b from records_), or null (none, or it was an older record's).
function montageFor_(b, list) {
  const m = list[montageName_(b.room, b.zone, b.players)];
  return m && m.round === b.round && m.names === b.names ? m : null;
}

function montageFolder_() {
  const props = PropertiesService.getScriptProperties();
  const id = props.getProperty('montageFolder');

  if (id) {
    try {
      const folder = DriveApp.getFolderById(id);

      if (!folder.isTrashed()) {
        return folder;
      }
    } catch (err) {
    }
  }

  const folder = DriveApp.createFolder(MONTAGE_FOLDER);
  props.setProperty('montageFolder', folder.getId());
  return folder;
}

// The record a montage request is for: { b (from records_), name }, or null.
function montageRecord_(p) {
  const room = String(p.room || '').slice(0, 40);
  const zone = zoneOf_(room, String(p.zone || '').slice(0, 60));
  const players = Number(p.players);

  if (!room || !zone || !Number.isInteger(players) || players < 1 || players > 8) {
    return null;
  }

  const b = records_(runsTab_())[key_(room, zone, players)];
  return b ? { b: b, name: montageName_(room, zone, players) } : null;
}

function takeMontage_(e) {
  const p = e.parameter;
  const id = String(p.id || '');
  const key = String(p.key || '');

  if (!/^[A-Za-z0-9_]{1,40}$/.test(id) || key.length < 8 || key.length > 100) {
    return 'BFR|montage|error';
  }

  if (String(p.demo || '').length > MONTAGE_MAX * 4 / 3 + 16) {
    return 'BFR|montage|bad';
  }

  let bytes;

  try {
    bytes = Utilities.base64Decode(String(p.demo || ''));
  } catch (err) {
    return 'BFR|montage|bad';
  }

  const json = filmJson_(p.json);

  if (bytes.length < 2048 || bytes.length > MONTAGE_MAX || !isFilm_(bytes) || !json) {
    return 'BFR|montage|bad';
  }

  const lock = LockService.getScriptLock();
  lock.waitLock(20000);

  try {
    const rec = montageRecord_(p);

    // (Only while it's the record: the round and names the helper saw.)
    if (!rec || rec.b.round !== Number(p.round) || rec.b.names !== String(p.names || '')) {
      return 'BFR|montage|notrecord';
    }

    const info = JSON.parse(json);
    const length = /^(\d+)H (\d+)M (\d+)S$/.exec(String(info.length || ''));
    const seconds = length ? Number(length[1]) * 3600 + Number(length[2]) * 60 + Number(length[3]) : -1;

    if (String(info.mod || '').indexOf('zm_bfr') < 0 || (ROOM_MAPS[rec.b.room] && info.map !== ROOM_MAPS[rec.b.room]) ||
        seconds < 1 || seconds > MONTAGE_SECS) {
      return 'BFR|montage|bad';
    }

    const list = montages_();
    const have = montageFor_(rec.b, list);
    const hash = clipHash_(key);

    if (have && have.hash !== hash && driveFile_(have.demo)) {
      return 'BFR|montage|taken';
    }

    const folder = montageFolder_();
    const demoFile = folder.createFile(Utilities.newBlob(bytes, 'application/octet-stream', rec.name + '.demo'));
    const jsonFile = folder.createFile(Utilities.newBlob(json, 'application/json', rec.name + '.json'));
    const old = list[rec.name];

    if (old) {
      trashFile_(old.demo);
      trashFile_(old.json);
    }

    PropertiesService.getScriptProperties().setProperty('montage:' + rec.name, JSON.stringify({
      demo: demoFile.getId(), json: jsonFile.getId(), round: rec.b.round, names: rec.b.names, hash: hash, id: id,
      title: clipText_(p.title) || 'Montage', author: clipText_(p.author) || 'Someone', size: bytes.length,
      v: String(Date.now()),
    }));
    return 'BFR|montage|ok';
  } finally {
    lock.releaseLock();
  }
}

function dropMontage_(e) {
  const p = e.parameter;
  const lock = LockService.getScriptLock();
  lock.waitLock(20000);

  try {
    const rec = montageRecord_(p);
    const name = rec ? rec.name : '';
    const m = name && montages_()[name];

    if (!m || m.hash !== clipHash_(String(p.key || ''))) {
      return 'BFR|montage|none';
    }

    trashFile_(m.demo);
    trashFile_(m.json);
    PropertiesService.getScriptProperties().deleteProperty('montage:' + name);
    return 'BFR|montage|ok';
  } finally {
    lock.releaseLock();
  }
}

// doGet ?film=bfr_wrm_...: the record's montage, as giveFilm_ gives a film.
function giveMontage_(name) {
  const list = montages_();
  const best = Object.values(records_(runsTab_())).find((b) => montageName_(b.room, b.zone, b.players) === name);
  const m = best && montageFor_(best, list);
  const demo = m && driveFile_(m.demo);
  const json = m && driveFile_(m.json);

  if (!demo || !json) {
    return 'BFR|film|none';
  }

  return ['BFRFILM', name, m.v, Utilities.base64Encode(demo.getBlob().getBytes()),
    Utilities.base64Encode(json.getBlob().getBytes())].join('|');
}

// (With BFR > Delete films that are no longer records: montages of records that are gone too.)
function tidyMontages_() {
  const props = PropertiesService.getScriptProperties();
  const list = montages_();
  const keep = {};

  for (const b of Object.values(records_(runsTab_()))) {
    const m = montageFor_(b, list);

    if (m) {
      keep[montageName_(b.room, b.zone, b.players)] = m;
    }
  }

  const ids = {};

  for (const name of Object.keys(list)) {
    if (keep[name]) {
      ids[keep[name].demo] = 1;
      ids[keep[name].json] = 1;
    } else {
      trashFile_(list[name].demo);
      trashFile_(list[name].json);
      props.deleteProperty('montage:' + name);
    }
  }

  if (!props.getProperty('montageFolder')) {
    return;
  }

  const files = montageFolder_().getFiles();

  while (files.hasNext()) {
    const file = files.next();

    if (!ids[file.getId()]) {
      file.setTrashed(true);
    }
  }
}

// ---- Clips ----
//
// Theater clips players post from the game's CLIPS page (through the records helper). A clip is a part of
// a film: the film (kept in a private Drive folder, CLIP_FOLDER, given out only through this web app) and
// where the clip starts and ends in it, in seconds. Each posted clip is a row on the Clips tab: the list
// players see is the rows there, so deleting a row takes a clip off (BFR > Delete clips not on the Clips
// tab moves its film to the Drive bin). Only whoever posted a clip can take it down or rename it: the
// helper sends a key made when the clip was saved, and only its hash is kept here.
const CLIPS = 'Clips';
const CLIP_HEADERS = ['Date', 'Title', 'Posted by', 'Room', 'Zone', 'Map', 'Length', 'Likes', 'Id'];
const CLIP_WIDTHS = [140, 260, 160, 150, 130, 130, 80, 70, 200];
// (The Likes column: CLIP_HEADERS' second to last. A clip's likers are kept with it, as hashes of their
// helpers' keys, so a player likes a clip once.)
const CLIP_LIKES_COL = CLIP_HEADERS.length - 1;
const CLIP_LIKERS_MAX = 150;
// Clip of the week: the most liked clip posted in the last WEEK_DAYS days (at least one like).
const WEEK_DAYS = 7;
const CLIP_FOLDER = 'BFR clips';
const CLIP_MAX = 25 * 1024 * 1024;
// The most clips listed (newest first); older rows stay on the tab.
const CLIP_LIST_MAX = 200;
// The most clips one player can post in a day (against spam).
const CLIPS_PER_DAY = 20;

function clipsTab_() {
  const ss = SpreadsheetApp.getActive();
  let tab = ss.getSheetByName(CLIPS);

  if (!tab) {
    tab = ss.insertSheet(CLIPS);
    tab.getRange(1, 1, 1, CLIP_HEADERS.length).setValues([CLIP_HEADERS]);
    styleHeader_(tab.getRange(1, 1, 1, CLIP_HEADERS.length), false);
    widths_(tab, CLIP_WIDTHS);
    tab.setFrozenRows(1);
  }

  return tab;
}

function clipFolder_() {
  const props = PropertiesService.getScriptProperties();
  const id = props.getProperty('clipFolder');

  if (id) {
    try {
      const folder = DriveApp.getFolderById(id);

      if (!folder.isTrashed()) {
        return folder;
      }
    } catch (err) {
    }
  }

  const folder = DriveApp.createFolder(CLIP_FOLDER);
  props.setProperty('clipFolder', folder.getId());
  return folder;
}

const clipText_ = (s) => String(s || '').replace(/[^A-Za-z0-9 \-_!?.,'#()&]/g, '').trim().slice(0, 40);
const clipHash_ = (key) => Utilities.base64Encode(Utilities.computeDigest(Utilities.DigestAlgorithm.SHA_256, String(key)));
const clipLength_ = (secs) => {
  const s = Math.round(secs);
  return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0');
};

// The clip kept under id ({ demo, json, hash, title, author, room, zone, map, start, finish, date }), or null.
function clipInfo_(id) {
  const text = PropertiesService.getScriptProperties().getProperty('clip:' + id);

  if (!text) {
    return null;
  }

  try {
    return JSON.parse(text);
  } catch (err) {
    return null;
  }
}

function setClipInfo_(id, info) {
  PropertiesService.getScriptProperties().setProperty('clip:' + id, JSON.stringify(info));
}

// The Clips tab's row for id (its number), or 0.
function clipRow_(tab, id) {
  const last = tab.getLastRow();

  if (last < 2) {
    return 0;
  }

  const ids = tab.getRange(2, CLIP_HEADERS.length, last - 1, 1).getValues();

  for (let i = 0; i < ids.length; i++) {
    if (String(ids[i][0]) === id) {
      return i + 2;
    }
  }

  return 0;
}

// POST action=clip: id, key, title, author, room, zone, map, start, finish, demo (base64), json.
function takeClip_(e) {
  const p = e.parameter;
  const id = String(p.id || '');

  if (!/^c\d{12}[a-z0-9]{4}$/.test(id) || !p.key || String(p.demo || '').length > CLIP_MAX * 4 / 3 + 16) {
    return 'BFR|clip|bad';
  }

  const start = Number(p.start);
  const finish = Number(p.finish);

  if (!(start >= 0) || !(finish > start)) {
    return 'BFR|clip|bad';
  }

  let bytes;

  try {
    bytes = Utilities.base64Decode(String(p.demo));
  } catch (err) {
    return 'BFR|clip|bad';
  }

  const json = filmJson_(String(p.json || ''));

  if (bytes.length < 2048 || bytes.length > CLIP_MAX || !isFilm_(bytes) || !json) {
    return 'BFR|clip|notfilm';
  }

  const hash = clipHash_(p.key);
  const lock = LockService.getScriptLock();
  lock.waitLock(20000);

  try {
    const old = clipInfo_(id);

    if (old && old.hash !== hash) {
      return 'BFR|clip|notyours';
    }

    // (Spam: a day's worth from this key's player at most.)
    const today = Object.values(clips_()).filter((c) => c.hash === hash && Date.now() - new Date(c.date).getTime() < 86400000);

    if (!old && today.length >= CLIPS_PER_DAY) {
      return 'BFR|clip|toomany';
    }

    const folder = clipFolder_();

    if (old) {
      trashFile_(old.demo);
      trashFile_(old.json);
    }

    const demo = folder.createFile(Utilities.newBlob(bytes, 'application/octet-stream', id + '.demo'));
    const jsonFile = folder.createFile(Utilities.newBlob(json, 'application/json', id + '.json'));
    const info = {
      demo: demo.getId(), json: jsonFile.getId(), hash: hash,
      title: clipText_(p.title) || 'Clip', author: clipText_(p.author) || 'Someone',
      room: clipText_(p.room), zone: clipText_(p.zone), map: clipText_(p.map),
      start: Math.round(start * 10) / 10, finish: Math.round(finish * 10) / 10,
      date: old ? old.date : new Date().toISOString(),
      // (The film's recording stamp: the same in every copy of it, so a film shows all its clips.)
      ts: String(JSON.parse(json).timestamp || '').replace(/[^0-9]/g, '').slice(0, 12)
    };
    // (A montage: the Clips Feed's Montages side. Its film's json has its clips' lengths, bfrparts.)
    if (p.montage === '1' || JSON.parse(json).bfrparts) {
      info.montage = true;
    }
    // (A clip that's a film of its own: the film it came from (its stamp) and where in it, for the marks on
    // that film.)
    const sts = String(p.sts || '').replace(/[^0-9]/g, '').slice(0, 12);
    const ss = Number(p.ss);
    const sf = Number(p.sf);

    if (sts && ss >= 0 && sf > ss) {
      info.sts = sts;
      info.ss = Math.round(ss * 10) / 10;
      info.sf = Math.round(sf * 10) / 10;
    }
    setClipInfo_(id, info);
    const tab = clipsTab_();
    const t = (s) => "'" + s;
    info.likes = old && old.likes ? old.likes : [];
    setClipInfo_(id, info);
    const row = [new Date(info.date), t(info.title), t(info.author), t(info.room), t(info.zone), t(info.map),
      t(clipLength_(info.finish - info.start)), info.likes.length, t(id)];
    const at = clipRow_(tab, id);

    if (at) {
      tab.getRange(at, 1, 1, row.length).setValues([row]);
    } else {
      tab.appendRow(row);
    }
  } finally {
    lock.releaseLock();
  }

  return 'BFR|clip|ok';
}

// POST action=unclip (take down) or action=retitle (title=): id, key.
function changeClip_(e, retitle) {
  const p = e.parameter;
  const id = String(p.id || '');
  const lock = LockService.getScriptLock();
  lock.waitLock(20000);

  try {
    const info = clipInfo_(id);
    const tab = clipsTab_();
    const at = clipRow_(tab, id);

    // (Already gone: done.)
    if (!info) {
      return retitle ? 'BFR|clip|none' : 'BFR|clip|ok';
    }

    if (info.hash !== clipHash_(p.key || '')) {
      return 'BFR|clip|notyours';
    }

    if (retitle) {
      info.title = clipText_(p.title) || info.title;
      setClipInfo_(id, info);

      if (at) {
        tab.getRange(at, 2).setValue("'" + info.title);
      }

      return 'BFR|clip|ok';
    }

    trashFile_(info.demo);
    trashFile_(info.json);
    PropertiesService.getScriptProperties().deleteProperty('clip:' + id);

    if (at) {
      tab.deleteRow(at);
    }
  } finally {
    lock.releaseLock();
  }

  return 'BFR|clip|ok';
}

// Every clip kept: id -> info.
function clips_() {
  const all = PropertiesService.getScriptProperties().getProperties();
  const out = {};

  for (const k of Object.keys(all)) {
    if (k.indexOf('clip:') === 0) {
      try {
        out[k.slice(5)] = JSON.parse(all[k]);
      } catch (err) {
      }
    }
  }

  return out;
}

// GET ?clips=list (&who=<helper key>): "BFRCLIPS|" + the clips on the Clips tab, newest first (no keys,
// no file ids), each with its likes, whether who liked it, and week: true on the clip of the week.
function listClips_(who) {
  const me = who ? clipHash_(who) : '';
  const tab = clipsTab_();
  const last = tab.getLastRow();
  const kept = clips_();
  const list = [];

  if (last >= 2) {
    const ids = tab.getRange(2, CLIP_HEADERS.length, last - 1, 1).getValues();

    for (const [id] of ids) {
      const c = kept[String(id)];

      if (c) {
        const likes = c.likes || [];
        list.push({ id: String(id), title: c.title, author: c.author, room: c.room, zone: c.zone, map: c.map,
          start: c.start, finish: c.finish, date: c.date, ts: c.ts || '', likes: likes.length, liked: !!me && likes.includes(me),
          sts: c.sts || '', ss: c.ss, sf: c.sf, montage: !!c.montage });
      }
    }
  }

  list.sort((a, b) => String(b.date).localeCompare(String(a.date)));
  const week = weekClip_(list);

  if (week) {
    week.week = true;
  }

  return 'BFRCLIPS|' + JSON.stringify(list.slice(0, CLIP_LIST_MAX));
}

// The clip of the week in a list: the most likes among clips posted in the last WEEK_DAYS days (the
// first posted on a tie), or null.
function weekClip_(list) {
  const from = Date.now() - WEEK_DAYS * 86400000;
  let best = null;

  for (const c of list) {
    const when = new Date(c.date).getTime() || 0;

    if (when < from || !(c.likes > 0)) {
      continue;
    }

    if (!best || c.likes > best.likes || (c.likes === best.likes && when < new Date(best.date).getTime())) {
      best = c;
    }
  }

  return best;
}

// POST action=like: id, who (the liker's helper key), on (1 like, 0 take it back). Answers
// "BFR|like|<likes>|<1 if who likes it>", or "BFR|like|none" for a clip not on the Clips tab.
function likeClip_(e) {
  const p = e.parameter;
  const id = String(p.id || '');
  const who = String(p.who || '');

  if (!/^c\d{12}[a-z0-9]{4}$/.test(id) || who.length < 16) {
    return 'BFR|like|none';
  }

  const me = clipHash_(who);
  const on = String(p.on) !== '0';
  const lock = LockService.getScriptLock();
  lock.waitLock(20000);

  try {
    const tab = clipsTab_();
    const at = clipRow_(tab, id);
    const info = clipInfo_(id);

    if (!at || !info) {
      return 'BFR|like|none';
    }

    let likes = (info.likes || []).filter((h) => h !== me);

    if (on) {
      likes.push(me);
    }

    // (The oldest likers are forgotten past CLIP_LIKERS_MAX, to keep the clip's note small enough.)
    likes = likes.slice(-CLIP_LIKERS_MAX);
    info.likes = likes;
    setClipInfo_(id, info);
    tab.getRange(at, CLIP_LIKES_COL).setValue(likes.length);
    return ['BFR', 'like', likes.length, on ? 1 : 0].join('|');
  } finally {
    lock.releaseLock();
  }
}

// GET ?clip=<id>: "BFRCLIP|id|<film, base64>|<film's .json, base64>", for a clip on the Clips tab.
function giveClip_(id) {
  if (!/^c\d{12}[a-z0-9]{4}$/.test(id) || !clipRow_(clipsTab_(), id)) {
    return 'BFR|clip|none';
  }

  const c = clipInfo_(id);
  const demo = c && driveFile_(c.demo);
  const json = c && driveFile_(c.json);

  if (!demo || !json) {
    return 'BFR|clip|none';
  }

  return ['BFRCLIP', id, Utilities.base64Encode(demo.getBlob().getBytes()),
    Utilities.base64Encode(json.getBlob().getBytes())].join('|');
}

// BFR > Delete clips not on the Clips tab: a clip whose row was deleted has its film moved to the Drive
// bin and is forgotten.
function tidyClips() {
  const tab = clipsTab_();
  const last = tab.getLastRow();
  const listed = {};

  if (last >= 2) {
    for (const [id] of tab.getRange(2, CLIP_HEADERS.length, last - 1, 1).getValues()) {
      listed[String(id)] = true;
    }
  }

  let gone = 0;
  const kept = clips_();

  for (const id of Object.keys(kept)) {
    if (!listed[id]) {
      trashFile_(kept[id].demo);
      trashFile_(kept[id].json);
      PropertiesService.getScriptProperties().deleteProperty('clip:' + id);
      gone++;
    }
  }

  SpreadsheetApp.getUi().alert(gone + ' clip(s) deleted.');
}

function page_() {
  // (Escaped so nothing in a name can end the page's script.)
  const json = JSON.stringify(pageData_()).replace(/</g, '\\u003c')
    .replace(/\u2028/g, '\\u2028').replace(/\u2029/g, '\\u2029');
  return HtmlService.createHtmlOutput(PAGE_HTML.replace('/*__DATA__*/null', () => json))
    .setTitle('BFR World Records')
    .addMetaTag('viewport', 'width=device-width, initial-scale=1');
}

// The records page's data as JSON, for the BFR website (it fetches link?format=json). Kept for a minute,
// so a busy site doesn't read the sheet and Drive on every visit. (Google lets any site read a web app's
// text output, so no extra setup is needed for the website to fetch it.)
const PAGE_JSON_SECS = 60;

function pageJson_() {
  const cache = CacheService.getScriptCache();
  let json = cache.get('page_json');

  if (!json) {
    json = JSON.stringify(pageData_());

    // (A cache entry holds up to 100 KB: bigger, and it's worked out every time.)
    try {
      cache.put('page_json', json, PAGE_JSON_SECS);
    } catch (err) {
    }
  }

  return ContentService.createTextOutput(json).setMimeType(ContentService.MimeType.JSON);
}

// The records for the page: each map with its rooms, each room's rows (its own one, its Default,
// first) with a cell per player count, plus the latest records and a few counts.
function pageData_() {
  const best = Object.values(records_(runsTab_()));
  const tops = tops_(runsTab_());
  const rooms = roomList_(best);
  const most = best.reduce((n, b) => Math.max(n, b.players), 4);
  const iso = (d) => {
    const t = d instanceof Date ? d : new Date(d);
    return isNaN(t.getTime()) ? '' : t.toISOString();
  };
  const films = films_();
  const montages = montages_();
  // (A record with a kept film also gets the film's name and version, for the helper.)
  const rec = (b) => {
    const r = { round: b.round, names: b.names, time: b.time, date: iso(b.date) };
    const f = filmFor_(b, films);

    if (f) {
      r.film = { name: filmName_(b.room, b.zone, b.players), v: f.v };
    }

    // (And its montage, if one of its players put one on it.)
    const m = montageFor_(b, montages);

    if (m) {
      r.montage = { name: montageName_(b.room, b.zone, b.players), v: m.v, id: m.id, title: m.title, author: m.author };
    }

    // (Unverified: its film hasn't arrived yet. Without it, the run stops counting after a day.)
    if (b.pending) {
      r.pending = true;
    }

    // (The top runs for it: RECORD INFO in the game's Leaderboards.)
    const all = tops[key_(b.room, b.zone, b.players)] || [];
    const team = (names) => String(names).split(',').map((n) => n.trim().toLowerCase()).filter((n) => n).sort().join(',');
    const t = [{ round: b.round, names: b.names, date: b.date }].concat(all.filter((x) => team(x.names) !== team(b.names))).slice(0, TOP_RUNS);
    r.top = t.map((x) => ({ round: x.round, names: x.names, date: iso(x.date) }));

    return r;
  };
  const maps = [];

  for (const room of rooms) {
    let map = maps.find((m) => m.name === room.map);

    if (!map) {
      map = { name: room.map, colour: room.colour, rooms: [] };
      maps.push(map);
    }

    const own = room.zones.includes('Default') ? 'Default' : (room.zones.length === 1 ? room.zones[0] : null);
    const rows = room.zones.map((zone) => {
      const cells = [];

      for (let p = 1; p <= most; p++) {
        const b = best.find((x) => x.room === room.id && x.zone === zone && x.players === p);
        cells.push(coopOnly_(room.id, zone, p) ? { coop: true } : (b ? rec(b) : null));
      }

      return { zone: zone, own: zone === own, cells: cells };
    });

    // (Its own row first.)
    rows.sort((a, b) => Number(b.own) - Number(a.own));
    map.rooms.push({ id: room.id, name: room.name, rows: rows });
  }

  const recent = best.slice().sort((a, b) => b.when - a.when).slice(0, 6).map((b) => {
    const room = rooms.find((r) => r.id === b.room);
    return Object.assign(rec(b), { room: room ? room.name : b.roomName, zone: b.zone, players: b.players, map: room ? room.map : b.map });
  });

  const holders = {};
  best.forEach((b) => b.names.split(',').forEach((n) => n.trim() && (holders[n.trim().toLowerCase()] = 1)));

  const data = { most: most, count: best.length, rooms: rooms.length, holders: Object.keys(holders).length,
    updated: new Date().toISOString(), maps: maps, recent: recent };

  // (PLAY's FEATURED list, for the game: only with a Featured tab, else the game keeps its own.)
  const featured = featured_();

  if (featured) {
    data.featured = featured;
  }

  return data;
}

// The page itself (its records go where /*__DATA__*/null is). Its editable copy: BFR_records_page.html.
const PAGE_HTML = String.raw`<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>BFR World Records</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Oswald:wght@500;600;700&family=Inter:wght@400;500;600;700&display=swap">
<style>
:root {
  --bg: #0d0f13;
  --panel: #161920;
  --panel-2: #1c2029;
  --line: #262b36;
  --text: #e8eaef;
  --muted: #9199a8;
  --faint: #5d6574;
  --gold: #f5a524;
  --radius: 14px;
}
* { box-sizing: border-box; }
html, body { margin: 0; }
body {
  background: var(--bg);
  color: var(--text);
  font: 15px/1.4 Inter, system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
  -webkit-font-smoothing: antialiased;
}
.wrap { max-width: 1100px; margin: 0 auto; padding: 0 16px 64px; }
button { font: inherit; color: inherit; }

/* Header */
header.top {
  padding: 36px 0 20px;
  background:
    radial-gradient(900px 260px at 15% -40%, rgba(245, 165, 36, .22), transparent 70%),
    radial-gradient(700px 240px at 95% -60%, rgba(124, 58, 237, .25), transparent 70%);
}
.eyebrow {
  font: 600 12px/1 Inter, sans-serif; letter-spacing: .16em; text-transform: uppercase; color: var(--gold);
}
h1 {
  font: 700 clamp(34px, 7vw, 56px)/1 Oswald, Impact, sans-serif;
  letter-spacing: .01em; text-transform: uppercase; margin: 10px 0 12px;
}
.lede { color: var(--muted); margin: 0; max-width: 640px; }
.stats { display: flex; gap: 10px; flex-wrap: wrap; margin-top: 18px; }
.stat {
  background: var(--panel); border: 1px solid var(--line); border-radius: 999px;
  padding: 6px 14px; font-size: 13px; color: var(--muted);
}
.stat b { color: var(--text); font-weight: 700; margin-right: 4px; }

/* Toolbar */
.bar {
  position: sticky; top: 0; z-index: 5;
  background: rgba(13, 15, 19, .88); backdrop-filter: blur(10px); -webkit-backdrop-filter: blur(10px);
  border-bottom: 1px solid var(--line);
  margin: 0 -16px; padding: 10px 16px;
}
.search { display: block; position: relative; margin-top: 10px; }
.search input {
  width: 100%; height: 40px; border-radius: 10px; border: 1px solid var(--line);
  background: var(--panel); color: var(--text); padding: 0 36px 0 38px; font: inherit; outline: none;
}
.search input:focus { border-color: var(--gold); }
.search svg { position: absolute; left: 12px; top: 11px; width: 18px; height: 18px; color: var(--faint); }
.search .clear {
  position: absolute; right: 6px; top: 6px; width: 28px; height: 28px; border: 0; border-radius: 8px;
  background: transparent; color: var(--muted); cursor: pointer; display: none;
}
.search.has .clear { display: block; }
.players { display: none; }
.seg { display: flex; flex: 1; gap: 4px; background: var(--panel); border: 1px solid var(--line); border-radius: 12px; padding: 4px; }
.seg button {
  border: 0; background: transparent; height: 32px; min-width: 40px; border-radius: 7px;
  font-weight: 600; font-size: 13px; color: var(--muted); cursor: pointer;
}
.seg button[aria-pressed="true"] { background: var(--gold); color: #1a1205; }
.chips { display: flex; gap: 8px; overflow-x: auto; scrollbar-width: none; }
.chips::-webkit-scrollbar { display: none; }
.chip {
  flex: none; display: inline-flex; align-items: center; gap: 8px; text-decoration: none;
  color: var(--text); font-size: 13px; font-weight: 500; padding: 6px 12px; border-radius: 999px;
  background: var(--panel); border: 1px solid var(--line);
}
.chip i { width: 8px; height: 8px; border-radius: 50%; background: var(--c); }

/* Recent */
h2 {
  font: 600 14px/1 Inter, sans-serif; letter-spacing: .14em; text-transform: uppercase;
  color: var(--muted); margin: 28px 0 12px;
}
.recent { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 10px; }
.rec {
  text-align: left; cursor: pointer; border: 1px solid var(--line); border-radius: 12px; padding: 12px 14px;
  background: linear-gradient(135deg, color-mix(in srgb, var(--c) 20%, var(--panel)), var(--panel) 70%);
  border-left: 3px solid var(--c);
}
.rec:hover { border-color: color-mix(in srgb, var(--c) 60%, var(--line)); border-left-color: var(--c); }
.rec .where { font-size: 12px; color: var(--muted); }
.rec .round { font: 600 22px/1.1 Oswald, sans-serif; margin: 4px 0 2px; }
.rec .who { font-size: 13px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.rec .when { font-size: 12px; color: var(--faint); margin-top: 4px; }

/* Maps */
.map { margin-top: 30px; scroll-margin-top: 130px; }
.map-head {
  display: flex; align-items: center; gap: 12px; padding: 14px 18px; border-radius: var(--radius) var(--radius) 0 0;
  background: linear-gradient(90deg, var(--c), color-mix(in srgb, var(--c) 55%, var(--bg)));
}
.map-head h3 { font: 600 22px/1 Oswald, sans-serif; text-transform: uppercase; letter-spacing: .03em; margin: 0; flex: 1; }
.map-head .n { font-size: 12px; font-weight: 600; background: rgba(0, 0, 0, .25); padding: 4px 10px; border-radius: 999px; }
.map-body {
  background: var(--panel); border: 1px solid var(--line); border-top: 0;
  border-radius: 0 0 var(--radius) var(--radius); overflow: hidden;
}
.grid { display: grid; grid-template-columns: minmax(150px, 1.3fr) repeat(var(--cols), minmax(0, 1fr)); }
.cols {
  font-size: 11px; font-weight: 600; letter-spacing: .1em; text-transform: uppercase; color: var(--muted);
  border-bottom: 1px solid var(--line); background: var(--panel-2);
}
.cols > div { padding: 9px 10px; }
.cols > div:not(:first-child) { text-align: center; }
.room + .room { border-top: 5px solid var(--bg); }  /* a thin gap between rooms */
.row { align-items: stretch; }
.row + .row { border-top: 1px dashed var(--line); }
.label { padding: 12px 10px 12px 18px; display: flex; flex-direction: column; justify-content: center; min-width: 0; }
.row.own { background: color-mix(in srgb, var(--c) 9%, var(--panel)); }
.row.own .label { font-weight: 700; font-size: 16px; border-left: 3px solid var(--c); padding-left: 15px; }
.row.own .label small { font-weight: 500; font-size: 11px; color: var(--muted); letter-spacing: .08em; text-transform: uppercase; }
.row.zone .label { color: var(--muted); padding-left: 32px; font-size: 14px; }
.cell { padding: 6px; display: flex; }
.cell > * { flex: 1; }
.empty { display: flex; align-items: center; justify-content: center; color: var(--faint); min-height: 52px; }
.coop {
  display: flex; align-items: center; justify-content: center; text-align: center; min-height: 52px;
  font-size: 12px; font-style: italic; color: var(--faint);
  background: repeating-linear-gradient(135deg, transparent 0 6px, rgba(255, 255, 255, .025) 6px 12px);
  border-radius: 9px;
}
.wr {
  border: 1px solid transparent; border-radius: 9px; padding: 7px 10px; cursor: pointer; text-align: center;
  background: color-mix(in srgb, var(--c) 16%, var(--panel-2)); min-height: 52px; min-width: 0;
  display: flex; flex-direction: column; justify-content: center;
}
.wr:hover, .wr:focus-visible { border-color: color-mix(in srgb, var(--c) 70%, transparent); outline: none; }
.row.own .wr { background: color-mix(in srgb, var(--c) 30%, var(--panel-2)); border-color: color-mix(in srgb, var(--c) 75%, transparent); }
.wr .r { font: 600 19px/1.1 Oswald, sans-serif; }
.wr .n { font-size: 12px; color: var(--muted); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.row.own .wr .n { color: color-mix(in srgb, var(--text) 80%, transparent); }
mark { background: rgba(245, 165, 36, .35); color: inherit; border-radius: 3px; padding: 0 1px; }
.wr.hit { box-shadow: 0 0 0 2px var(--gold); }
.none { text-align: center; color: var(--muted); padding: 60px 0; display: none; }
footer { color: var(--faint); font-size: 12px; text-align: center; margin-top: 40px; }

/* Phone: one player count at a time */
@media (max-width: 720px) {
  .players { display: flex; align-items: center; gap: 10px; margin-top: 10px; }
  .players > span {
    font-size: 11px; font-weight: 700; letter-spacing: .12em; text-transform: uppercase; color: var(--gold);
  }
  .seg button { flex: 1; height: 38px; font-size: 15px; font-weight: 700; color: var(--text); background: var(--panel-2); }
  .map { scroll-margin-top: 175px; }
  .grid { grid-template-columns: minmax(0, 1fr) minmax(0, 1.1fr); }
  .grid > .p { display: none; }
  body[data-p="1"] .grid > .p1, body[data-p="2"] .grid > .p2,
  body[data-p="3"] .grid > .p3, body[data-p="4"] .grid > .p4 { display: flex; }
  body[data-p="1"] .cols > .p1, body[data-p="2"] .cols > .p2,
  body[data-p="3"] .cols > .p3, body[data-p="4"] .cols > .p4 { display: block; }
  .recent {
    display: flex; overflow-x: auto; scroll-snap-type: x mandatory; scrollbar-width: none;
    margin: 0 -16px; padding: 0 16px 4px;
  }
  .recent::-webkit-scrollbar { display: none; }
  .rec { flex: none; width: 76%; scroll-snap-align: start; }
  .map-head h3 { font-size: 19px; }
  .label { padding-left: 14px; }
  .row.own .label { padding-left: 11px; }
  .row.zone .label { padding-left: 24px; }
}

/* Record details */
.sheet-bg {
  position: fixed; inset: 0; background: rgba(0, 0, 0, .55); z-index: 20; display: none;
  align-items: center; justify-content: center; padding: 16px;
}
.sheet-bg.open { display: flex; }
.sheet {
  width: min(420px, 100%); background: var(--panel); border: 1px solid var(--line); border-radius: 18px;
  overflow: hidden; box-shadow: 0 20px 60px rgba(0, 0, 0, .5);
}
.sheet .band { height: 6px; background: var(--c); }
.sheet .in { padding: 20px 22px 22px; }
.sheet .where { color: var(--muted); font-size: 13px; }
.sheet .big { font: 700 44px/1 Oswald, sans-serif; margin: 8px 0 4px; }
.sheet .who { font-size: 16px; font-weight: 600; }
.sheet dl { display: grid; grid-template-columns: auto 1fr; gap: 8px 16px; margin: 18px 0 0; font-size: 14px; }
.sheet dt { color: var(--muted); }
.sheet dd { margin: 0; text-align: right; font-weight: 600; }
.sheet .close {
  width: 100%; margin-top: 20px; height: 42px; border-radius: 10px; border: 1px solid var(--line);
  background: var(--panel-2); cursor: pointer; font-weight: 600;
}
@media (max-width: 720px) {
  .sheet-bg { align-items: flex-end; padding: 0; }
  .sheet { width: 100%; border-radius: 18px 18px 0 0; border-bottom: 0; }
}
</style>
</head>
<body data-p="1">
<div class="wrap">
  <header class="top">
    <div class="eyebrow">Bledder's First Room Challenges</div>
    <h1>World Records</h1>
    <p class="lede">Tap a record for its game time and date.</p>
    <div class="stats" id="stats"></div>
  </header>

  <div class="bar">
    <nav class="chips" id="chips" aria-label="Maps"></nav>
    <label class="search" id="searchBox">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/></svg>
      <input id="q" type="search" placeholder="Search a player" autocomplete="off" aria-label="Search a player">
      <button class="clear" id="clear" type="button" aria-label="Clear search">&#x2715;</button>
    </label>
    <div class="players" id="players">
      <span>Players</span>
      <div class="seg" id="seg" role="group" aria-label="Players"></div>
    </div>
  </div>

  <section id="recentWrap">
    <h2>Latest records</h2>
    <div class="recent" id="recent"></div>
  </section>

  <main id="maps"></main>
  <p class="none" id="none"></p>
  <footer id="foot"></footer>
</div>

<div class="sheet-bg" id="sheetBg" role="dialog" aria-modal="true" aria-label="Record">
  <div class="sheet" id="sheet"></div>
</div>

<script>
var DATA = /*__DATA__*/null;

if (!DATA) {
  document.querySelector('.wrap').innerHTML = '<header class="top"><div class="eyebrow">Bledder\'s First Room Challenges</div>' +
    '<h1>World Records</h1><p class="lede">This file is the records page\'s design, with no records in it. ' +
    'Open the records link (the web app link, ending in /exec) to see the world records.</p></header>';
}

if (DATA) (function () {
  var most = DATA.most;
  var $ = function (id) { return document.getElementById(id); };
  var esc = function (s) {
    return String(s).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  };
  var players = function (p) { return p === 1 ? '1 Player' : p + ' Players'; };
  var day = function (iso) {
    if (!iso) { return ''; }
    return new Date(iso).toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: 'numeric' });
  };
  var ago = function (iso) {
    var d = (Date.now() - new Date(iso).getTime()) / 86400000;
    if (d < 1) { return 'today'; }
    if (d < 2) { return 'yesterday'; }
    if (d < 30) { return Math.floor(d) + ' days ago'; }
    return day(iso);
  };

  // Every record, so a tap can find its details.
  var all = [];

  // Stats.
  $('stats').innerHTML =
    '<span class="stat"><b>' + DATA.count + '</b>world record' + (DATA.count === 1 ? '' : 's') + '</span>' +
    '<span class="stat"><b>' + DATA.rooms + '</b>rooms</span>' +
    '<span class="stat"><b>' + DATA.holders + '</b>record holder' + (DATA.holders === 1 ? '' : 's') + '</span>';

  // Player tabs (phone only).
  var seg = '';
  for (var p = 1; p <= most; p++) {
    seg += '<button type="button" data-p="' + p + '">' + p + 'P</button>';
  }
  $('seg').innerHTML = seg;

  var setP = function (p) {
    document.body.setAttribute('data-p', p);
    var bs = $('seg').querySelectorAll('button');
    for (var i = 0; i < bs.length; i++) {
      bs[i].setAttribute('aria-pressed', bs[i].getAttribute('data-p') === String(p) ? 'true' : 'false');
    }
    try { localStorage.setItem('bfr_p', p); } catch (e) {}
  };
  $('seg').addEventListener('click', function (e) {
    var b = e.target.closest('button');
    if (b) { setP(b.getAttribute('data-p')); }
  });
  var savedP = null;
  try { savedP = localStorage.getItem('bfr_p'); } catch (e) {}
  setP(savedP && Number(savedP) <= most ? savedP : 1);

  // Map chips.
  $('chips').innerHTML = DATA.maps.map(function (m, i) {
    return '<a class="chip" href="#map' + i + '" style="--c:' + m.colour + '"><i></i>' + esc(m.name) + '</a>';
  }).join('');

  // A record's cell.
  var cell = function (c, p, colour, where) {
    if (!c) { return '<div class="empty" aria-label="No record">&mdash;</div>'; }
    if (c.coop) { return '<div class="coop">Co-op only</div>'; }
    var id = all.length;
    all.push({ rec: c, p: p, colour: colour, where: where });
    return '<button type="button" class="wr" data-id="' + id + '" data-names="' + esc(c.names.toLowerCase()) + '">' +
      '<span class="r">Round ' + c.round + '</span><span class="n" data-raw="' + esc(c.names) + '">' + esc(c.names) + '</span></button>';
  };

  var rowHtml = function (cls, label, cells, colour, where) {
    var h = '<div class="grid row ' + cls + '">' + '<div class="label">' + label + '</div>';
    for (var p = 1; p <= most; p++) {
      h += '<div class="cell p p' + p + '">' + cell(cells ? cells[p - 1] : null, p, colour, where) + '</div>';
    }
    return h + '</div>';
  };

  // The maps: each room's own row (its Default) next to its name, its other zones under it.
  var html = DATA.maps.map(function (m, i) {
    var cols = '<div class="grid cols"><div>Room</div>';
    for (var p = 1; p <= most; p++) { cols += '<div class="p p' + p + '">' + players(p) + '</div>'; }
    cols += '</div>';

    var rooms = m.rooms.map(function (room) {
      var own = room.rows.filter(function (r) { return r.own; })[0];
      var h = '<div class="room">';
      h += rowHtml('own', esc(room.name) + (own && own.zone === 'Default' ? '<small>Default</small>' : ''),
        own ? own.cells : null, m.colour, { room: room.name, zone: own ? own.zone : '' , map: m.name });
      room.rows.forEach(function (r) {
        if (!r.own) {
          h += rowHtml('zone', esc(r.zone), r.cells, m.colour, { room: room.name, zone: r.zone, map: m.name });
        }
      });
      return h + '</div>';
    }).join('');

    var n = m.rooms.length;
    return '<section class="map" id="map' + i + '" style="--c:' + m.colour + ';--cols:' + most + '">' +
      '<div class="map-head"><h3>' + esc(m.name) + '</h3><span class="n">' + n + ' room' + (n === 1 ? '' : 's') + '</span></div>' +
      '<div class="map-body">' + cols + rooms + '</div></section>';
  }).join('');
  $('maps').innerHTML = html;

  // Latest records.
  var whereText = function (w) {
    return w.room + (w.zone && w.zone !== 'Default' ? ' · ' + w.zone : '');
  };
  if (DATA.recent.length) {
    $('recent').innerHTML = DATA.recent.map(function (r) {
      var id = all.length;
      var colour = (DATA.maps.filter(function (m) { return m.name === r.map; })[0] || {}).colour || '#6b7280';
      all.push({ rec: r, p: r.players, colour: colour, where: { room: r.room, zone: r.zone, map: r.map } });
      return '<button type="button" class="rec" data-id="' + id + '" style="--c:' + colour + '">' +
        '<div class="where">' + esc(whereText(r)) + ' · ' + players(r.players) + '</div>' +
        '<div class="round">Round ' + r.round + '</div>' +
        '<div class="who">' + esc(r.names) + '</div>' +
        '<div class="when">' + ago(r.date) + '</div></button>';
    }).join('');
  } else {
    $('recentWrap').style.display = 'none';
  }

  $('foot').textContent = 'Updated ' + new Date(DATA.updated).toLocaleString(undefined,
    { month: 'short', day: 'numeric', hour: 'numeric', minute: '2-digit' }) + ' · refresh for the latest';

  // Record details.
  var openSheet = function (id) {
    var x = all[id];
    if (!x) { return; }
    var r = x.rec;
    var dl = '<dt>Players</dt><dd>' + players(x.p) + '</dd>';
    if (r.time) { dl += '<dt>Game time</dt><dd>' + esc(r.time) + '</dd>'; }
    if (r.date) { dl += '<dt>Set on</dt><dd>' + day(r.date) + '</dd>'; }
    $('sheet').style.setProperty('--c', x.colour);
    $('sheet').innerHTML = '<div class="band"></div><div class="in">' +
      '<div class="where">' + esc(x.where.map) + ' · ' + esc(whereText(x.where)) + '</div>' +
      '<div class="big">Round ' + r.round + '</div>' +
      '<div class="who">' + esc(r.names) + '</div>' +
      '<dl>' + dl + '</dl>' +
      '<button type="button" class="close" id="closeSheet">Close</button></div>';
    $('sheetBg').classList.add('open');
    $('closeSheet').focus();
  };
  var closeSheet = function () { $('sheetBg').classList.remove('open'); };
  document.addEventListener('click', function (e) {
    var b = e.target.closest('.wr, .rec');
    if (b) { openSheet(Number(b.getAttribute('data-id'))); return; }
    if (e.target.id === 'closeSheet' || e.target.id === 'sheetBg') { closeSheet(); }
  });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { closeSheet(); } });

  // Search: only the rooms with that player's records, their names marked.
  var markName = function (raw, q) {
    if (!q) { return esc(raw); }
    var low = raw.toLowerCase();
    var out = '';
    var i = 0;
    var j;
    while ((j = low.indexOf(q, i)) !== -1) {
      out += esc(raw.slice(i, j)) + '<mark>' + esc(raw.slice(j, j + q.length)) + '</mark>';
      i = j + q.length;
    }
    return out + esc(raw.slice(i));
  };
  var search = function () {
    var q = $('q').value.trim().toLowerCase();
    $('searchBox').classList.toggle('has', q.length > 0);
    var shown = 0;
    var maps = document.querySelectorAll('.map');
    for (var i = 0; i < maps.length; i++) {
      var mapHits = 0;
      var rooms = maps[i].querySelectorAll('.room');
      for (var k = 0; k < rooms.length; k++) {
        var hits = 0;
        var wrs = rooms[k].querySelectorAll('.wr');
        for (var w = 0; w < wrs.length; w++) {
          var hit = q && wrs[w].getAttribute('data-names').indexOf(q) !== -1;
          wrs[w].classList.toggle('hit', !!hit);
          var n = wrs[w].querySelector('.n');
          n.innerHTML = markName(n.getAttribute('data-raw'), hit ? q : '');
          if (hit) { hits++; }
        }
        rooms[k].style.display = !q || hits ? '' : 'none';
        mapHits += hits;
      }
      maps[i].style.display = !q || mapHits ? '' : 'none';
      shown += mapHits;
    }
    // (On a phone, one player count shows: if it has none of the hits, the first one that does.)
    if (q && shown) {
      var cur = document.body.getAttribute('data-p');
      if (!document.querySelector('.cell.p' + cur + ' .wr.hit')) {
        for (var p = 1; p <= most; p++) {
          if (document.querySelector('.cell.p' + p + ' .wr.hit')) { setP(p); break; }
        }
      }
    }
    $('recentWrap').style.display = q || !DATA.recent.length ? 'none' : '';
    $('none').style.display = q && !shown ? 'block' : 'none';
    $('none').textContent = q ? 'No world records for “' + $('q').value.trim() + '”.' : '';
  };
  $('q').addEventListener('input', search);
  $('clear').addEventListener('click', function () { $('q').value = ''; search(); $('q').focus(); });
})();
</script>
</body>
</html>
`;
