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

  window.BFR = {
    cfg: cfg, esc: esc, loadRecords: loadRecords, loadRooms: loadRooms, loadRelease: loadRelease,
    day: day, ago: ago, players: players,
    releasesPage: 'https://github.com/' + cfg.repo + '/releases/latest',
    oldRecordsPage: cfg.recordsUrl
  };
})();
