// Shared bits for every page: loading the records, the rooms and the latest release.
(function () {
  var cfg = window.BFR_CONFIG;

  var esc = function (s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  };

  var getJson = function (url) {
    return fetch(url, { cache: 'no-store' }).then(function (r) {
      if (!r.ok) { throw new Error('HTTP ' + r.status); }
      return r.json();
    });
  };

  // The records, as the Apps Script's ?format=json gives them (the same data its own page shows).
  // Add ?demo to a page's address to see it with made-up records instead.
  var records = null;
  var loadRecords = function () {
    if (!records) {
      var demo = /[?&]demo\b/.test(location.search);
      records = demo ? getJson('data/sample-records.json')
        : getJson(cfg.recordsUrl + '?format=json').then(function (d) {
          if (!d || !d.maps) { throw new Error('Not records data'); }
          return d;
        });
    }
    return records;
  };

  var loadRooms = function () { return getJson('data/rooms.json'); };

  // The newest GitHub release: its version, date and zip.
  var loadRelease = function () {
    return getJson('https://api.github.com/repos/' + cfg.repo + '/releases/latest').then(function (r) {
      var zip = (r.assets || []).filter(function (a) { return /\.zip$/i.test(a.name); })[0];
      return {
        name: r.name || r.tag_name,
        date: r.published_at,
        notes: r.body || '',
        zip: zip ? zip.browser_download_url : null,
        zipName: zip ? zip.name : null,
        size: zip ? zip.size : 0,
        page: r.html_url
      };
    });
  };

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
  var players = function (p) { return p === 1 ? '1 Player' : p + ' Players'; };

  // A player's rank icon as the game shows it: the icon and eye colour they picked (si, se), kept by the records
  // script to what they've unlocked; else their rank's (i) and first top 10's eyes (e). Eyes only on the skulls
  // (icons 3-5). Pictures: assets/ranks/rank_<icon>_<eye>.png, eye 0 none, 1 blue, 2 purple, 3 red, 4 yellow,
  // 5 green (the in-game pictures, from images/bfr_rank_s_*.iwi).
  var EYES = ['', 'blue', 'purple', 'red', 'yellow', 'green'];
  var iconOf = function (r) {
    var icon = Math.max(1, Math.min(5, Number(r.si) || Number(r.i) || 1));
    var eye = Number(r.se) || Number(r.e) || (r.t ? 1 : 0);
    if (icon <= 2 || eye < 0 || eye > 5) { eye = 0; }
    return { icon: icon, eye: eye };
  };
  var rankImg = function (r, size) {
    var x = iconOf(r);
    return '<img class="rank" src="assets/ranks/rank_' + x.icon + '_' + x.eye + '.png" width="' + (size || 32) +
      '" height="' + (size || 32) + '" alt="" title="Rank ' + x.icon + (x.eye ? ', ' + EYES[x.eye] + ' eyes' : '') + '">';
  };
  // A country's flag (picked by the player on the Customization page's COUNTRY tab), or nothing.
  var flagImg = function (code) {
    var names = window.BFR_COUNTRIES || {};
    if (!code || !names[code]) { return ''; }
    return '<img class="flag" src="assets/flags/' + esc(code) + '.svg" alt="' + esc(names[code]) + '" title="' + esc(names[code]) + '">';
  };
  // A player's profile page.
  var profileLink = function (name) { return 'players.html#p=' + encodeURIComponent(name); };

  window.BFR = {
    cfg: cfg, esc: esc, loadRecords: loadRecords, loadRooms: loadRooms, loadRelease: loadRelease,
    day: day, ago: ago, players: players,
    EYES: EYES, iconOf: iconOf, rankImg: rankImg, flagImg: flagImg, profileLink: profileLink,
    releasesPage: 'https://github.com/' + cfg.repo + '/releases/latest',
    oldRecordsPage: cfg.recordsUrl
  };
})();
