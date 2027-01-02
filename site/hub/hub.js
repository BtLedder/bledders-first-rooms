// BFR HUB ON A PHONE: this page saved to the home screen opens like an app. The same records as the website's pages
// (the Apps Script's ?format=json), in the look of the PC's Hub (launcher/).
// Pages by the address: #home, #boards, #players, #alerts, #me and #p=<name>. Add ?demo for made-up records.
// Kept on the phone only (localStorage): which player you are, the last records (shown at once while the new ones load)
// and the alerts, which are worked out here by comparing your records with the last time the page was open.
(function () {
  'use strict';
  var esc = BFR.esc;
  var LISTS = ['ALL', '1P', '2P', '3P', '4P'];
  var GOALS = [['Bronze', '#d08a4c'], ['Silver', '#ccd3da'], ['Gold', '#f7d659']];
  var TIER = { hard: 'Hard', normal: 'Normal', easy: 'Easy' };
  var SHORT = 5;                 // Rows of a long list before "Show all".
  var FRESH = 120000;            // Coming back to the page after this long reads the records again.
  var COUNT = 60000;             // How often the open page asks how many are playing.
  var demo = /[?&]demo\b/.test(location.search);
  var $ = function (id) { return document.getElementById(id); };
  var low = function (s) { return String(s || '').trim().toLowerCase(); };

  // ---- Kept on the phone ----
  var keep = function (name, value) {
    try { localStorage.setItem((demo ? 'bfrhub-demo-' : 'bfrhub-') + name, JSON.stringify(value)); } catch (e) { /* Full or off: works without. */ }
  };
  var kept = function (name) {
    try { return JSON.parse(localStorage.getItem((demo ? 'bfrhub-demo-' : 'bfrhub-') + name)); } catch (e) { return null; }
  };

  var me = kept('me') || '';     // The player's name on the leaderboards, as they picked it.
  var data = null, cells = [], tiers = {}, release = null;
  var readAt = 0, reading = false, failed = false;
  var count = 1, map = '', list = 0, open = {};
  var playing = 0, playingAt = 0, askedAt = 0;
  var was = '', from = 'players', scrolls = {}, steps = 0;

  // ---- Small pieces ----
  var when = function (iso) {
    var h = (Date.now() - new Date(iso).getTime()) / 36e5;
    if (isNaN(h)) { return ''; }
    return h < 1 ? 'Just now' : h < 24 ? Math.floor(h) + 'h ago' : h < 720 ? Math.floor(h / 24) + 'd ago' : BFR.day(iso);
  };
  var picture = function (room, zone) { return '../assets/rooms/' + room + '_' + String(zone).toLowerCase().replace(/[^a-z0-9]+/g, '-') + '.jpg'; };
  var pic = function (room, zone) { return '<img class="pic" src="' + esc(picture(room, zone)) + '" alt="" loading="lazy">'; };
  var svg = function (d) { return '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="' + d + '"/></svg>'; };
  var rank = function (p, size) {
    var x = BFR.iconOf(p);
    return '<img src="../assets/ranks/rank_' + x.icon + '_' + x.eye + '.png" width="' + size + '" height="' + size + '" alt="">';
  };
  var flag = function (p) {
    var name = (window.BFR_COUNTRIES || {})[p.c];
    return name ? '<img class="flag" src="../assets/flags/' + esc(p.c) + '.svg" alt="' + esc(name) + '">' : '';
  };
  var rating = function (r) { return Number(r).toFixed(1); };
  var wrs = function (n) { return n ? n + ' world record' + (n === 1 ? '' : 's') : 'No world records yet'; };
  var has = function (names, name) { return !!name && String(names || '').split(',').some(function (n) { return low(n) === low(name); }); };
  var lists = function () { return [data.ratings || []].concat(data.ratingsBy || []); };
  var player = function (name, only) {
    return data && name ? (lists()[only || 0] || []).filter(function (p) { return low(p.n) === low(name); })[0] || null : null;
  };
  var link = function (name) { return low(name) === low(me) ? '#me' : '#p=' + encodeURIComponent(name); };
  var cell = function (key) { return cells.filter(function (c) { return c.key === key; })[0] || null; };
  var place = function (c) { return c.many ? c.room + ' - ' + c.label : c.room; };
  var size = function (n) { return n === 1 ? 'Solo' : n + ' players'; };
  var seg = function (what, names, on) {
    return '<div class="stay"><div class="seg">' + names.map(function (n, i) { return '<button type="button" data-' + what + '="' + i + '" aria-pressed="' + (i === on) + '">' + n + '</button>'; }).join('') + '</div></div>';
  };
  // A long list in its box, short until asked for.
  var some = function (id, rows) {
    return rows.length <= SHORT + 1 || open[id] ? rows.join('') : rows.slice(0, SHORT).join('') + '<button type="button" class="more" data-open="' + esc(id) + '">Show all ' + rows.length + '</button>';
  };
  var waiting = function () {
    return '<div class="box msg">' + (failed ? 'The records didn\'t load. Check your connection.<button type="button" class="btn" data-again>Try again</button>' : 'Loading the records...') + '</div>';
  };

  // Every board with a record: { key: "room id|zone|players", ... }.
  var index = function () {
    cells = [];
    (data.maps || []).forEach(function (m) {
      m.rooms.forEach(function (r) {
        r.rows.forEach(function (z) {
          z.cells.slice(0, 4).forEach(function (c, i) {
            if (!c || c.coop || !c.round) { return; }
            cells.push({ key: r.id + '|' + z.zone + '|' + (i + 1), id: r.id, zone: z.zone, room: r.name, label: z.label || z.zone, many: r.rows.length > 1,
              map: m.name, players: i + 1, round: c.round, names: c.names, date: c.date, top: c.top && c.top.length ? c.top : [c] });
          });
        });
      });
    });
  };

  // ---- HOME ----
  // The week's room: { room, zone, goals, top, mine, left }, or null. left: seconds, by this phone's clock.
  var week = function () {
    var g = data.weekGoals || data.roomOfWeek;
    if (!g) { return null; }
    var top = ((data.week || {}).cur || {})[g.room + '|' + g.zone] || [];
    return { g: g, top: top, mine: me ? top.filter(function (t) { return low(t[0]) === low(me); })[0] : null, left: data.weekNow ? data.weekNow.ends - Date.now() / 1000 : null };
  };
  var nameOf = function (room, zone) {
    var name = '';
    (data.maps || []).forEach(function (m) {
      m.rooms.forEach(function (r) {
        if (r.id !== room) { return; }
        var z = r.rows.filter(function (x) { return x.zone === zone; })[0];
        name = r.rows.length > 1 ? r.name + ' - ' + ((z || {}).label || zone) : r.name;
      });
    });
    return name || room;
  };
  var left = function (s) {
    var d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600);
    return d ? d + 'd ' + h + 'h' : h + 'h ' + Math.floor(s % 3600 / 60) + 'm';
  };
  var weekBox = function () {
    var w = week();
    if (!w) { return ''; }
    if (w.left !== null && w.left <= 0) {
      return '<section class="box msg">The week just ended. The new Room of the Week shows here in a minute.<button type="button" class="btn" data-again>Look again</button></section>';
    }
    var goals = (w.g.goals || []).map(function (need, i) {
      var got = w.mine && w.mine[1] >= need;
      return '<div class="' + (got ? 'got' : '') + '" style="--c:' + GOALS[i][1] + '"><span class="num">Round ' + need + '</span><small>' + GOALS[i][0] + (got ? ' earned' : '') + '</small></div>';
    }).join('');
    return '<section class="week" style="background-image:url(' + esc(picture(w.g.room, w.g.zone)) + ')">' + (w.left === null ? '' : '<span class="ends">Ends in <b>' + left(w.left) + '</b></span>') +
      '<h2>Room of the Week</h2><h1>' + esc(nameOf(w.g.room, w.g.zone)) + '</h1><p>' +
      (w.mine ? 'Your best this week: <b>Round ' + w.mine[1] + '</b>' : 'Solo, highest round.' + (me ? ' You have no run on it this week yet.' : '')) + '</p>' +
      (goals ? '<div class="goals">' + goals + '</div>' : '') +
      (w.top.slice(0, 3).map(function (t, i) {
        return '<a class="row ' + (low(t[0]) === low(me) ? 'mine' : '') + '" href="' + link(t[0]) + '"><span class="num at" style="color:' + GOALS[2 - i][1] + '">' + (i + 1) + '</span><span class="who"><b>' + esc(t[0]) + '</b></span><span class="num">Round ' + t[1] + '</span></a>';
      }).join('') || '<p class="none">No runs yet this week. Be the first!</p>') + '</section>';
  };
  var recordRow = function (c) {
    return '<button type="button" class="row ' + (has(c.names, me) ? 'mine' : '') + '" data-rec="' + esc(c.key) + '">' + pic(c.id, c.zone) +
      '<span class="who"><b>' + esc(place(c)) + '</b><small>' + esc(c.names) + '</small></span><span class="end"><span class="num">Round ' + c.round + '</span><small>' + c.players + 'P, ' + when(c.date) + '</small></span></button>';
  };
  // (What Bledder wrote, the week's room and the newest version, as on the PC's Hub.)
  var news = function () {
    var out = (data.news || []).map(function (n) { return { title: n.title, text: n.text, time: n.time }; });
    var w = week();
    if (w && w.left > 0 && (w.g.goals || []).length === 3) {
      out.push({ title: nameOf(w.g.room, w.g.zone) + ' is the Room of the Week', time: weekStart(),
        text: 'Reach round ' + w.g.goals[0] + ', ' + w.g.goals[1] + ' or ' + w.g.goals[2] + ' solo for bronze, silver or gold.' });
    }
    if (release) { out.push({ title: versionName(release) + ' is out', text: 'Update from BFR Hub on your PC.', time: release.date }); }
    return out.sort(function (a, b) { return new Date(b.time) - new Date(a.time); }).slice(0, 4);
  };
  var weekStart = function () { return new Date((data.weekNow.ends - 604800) * 1000).toISOString(); };
  var versionName = function (r) { return String(r.name).replace(/^BFR\s+/, ''); };

  var standalone = function () { return navigator.standalone === true || matchMedia('(display-mode: standalone)').matches; };
  var hint = function () {
    if (standalone() || kept('hint') || !matchMedia('(pointer: coarse)').matches) { return ''; }
    var apple = /iPhone|iPad|Macintosh/.test(navigator.userAgent);
    return '<section class="box hint"><p>Keep BFR Hub on your home screen: ' + (apple ? 'tap Share, then Add to Home Screen.' : 'open your browser\'s menu, then Add to Home screen.') + '</p><button type="button" data-hint>Got it</button></section>';
  };
  var home = function () {
    var p = player(me);
    var you = p ? '<a class="you" href="#me"><span><b>' + esc(p.n) + '</b><small>#' + p.p + ' overall</small></span>' + rank(p, 38) + '<span class="num">' + rating(p.r) + '</span></a>'
      : data ? '<button type="button" class="you" data-who><b>' + (me ? esc(me) : 'Pick your name') + '</b></button>' : '';
    var head = '<div class="head"><img class="sign" src="sign.png" alt="BFR Hub"><div class="playing" id="playing" hidden><b></b><small>playing now</small></div>' + you + '</div>';
    if (!data) { return head + waiting(); }
    var posts = news().map(function (n) {
      return '<article class="story"><small>' + when(n.time) + '</small><b>' + esc(n.title) + '</b>' + (n.text ? '<p>' + esc(n.text) + '</p>' : '') + '</article>';
    }).join('');
    return head + hint() + weekBox() +
      '<section class="box"><header><h2>New records</h2><a href="#boards">All records</a></header>' +
      cells.slice().sort(function (a, b) { return new Date(b.date) - new Date(a.date); }).slice(0, 4).map(recordRow).join('') + '</section>' +
      '<section class="season"><h2>Season 1</h2><span>Coming soon</span></section>' +
      (posts ? '<section class="box"><header><h2>News</h2></header>' + posts + '</section>' : '') +
      '<div class="foot-note">' + (failed ? 'No connection. Showing the last records.' : 'Records read ' + when(new Date(readAt)).toLowerCase() + '.') +
      '<br><button type="button" data-again>Refresh</button><a href="../download.html">Get the mod</a><a href="../rooms.html">Rooms</a></div>';
  };

  // ---- RECORDS ----
  var boards = function () {
    var head = '<div class="head"><h1>Records</h1></div>';
    if (!data) { return head + waiting(); }
    return head + seg('count', ['1P', '2P', '3P', '4P'], count - 1) +
      '<div class="chips">' + [''].concat(data.maps.map(function (m) { return m.name; })).map(function (n) {
        return '<button type="button" data-map="' + esc(n) + '" aria-pressed="' + (n === map) + '">' + (esc(n) || 'All maps') + '</button>';
      }).join('') + '</div>' +
      data.maps.filter(function (m) { return !map || m.name === map; }).map(function (m) {
        return m.rooms.map(function (r) {
          // (Default first, as the sheet sends a room's own zone.)
          var name = function (z) { return z.label || z.zone; };
          var rows = r.rows.slice().sort(function (a, b) { return (name(b) === 'Default') - (name(a) === 'Default'); });
          return '<section class="box room" style="--c:' + esc(m.colour) + '"><header style="background-image:linear-gradient(transparent 30%,rgba(6,5,4,.85)),url(' + esc(picture(r.id, rows[0].zone)) + ')"><h2>' + esc(r.name) + '</h2><small>' + esc(m.name) + '</small></header>' +
            rows.map(function (z) {
              var c = cell(r.id + '|' + z.zone + '|' + count), tier = TIER[(tiers[r.id] || {})[z.zone]] || '';
              var coop = z.cells[count - 1] && z.cells[count - 1].coop;
              return c ? '<button type="button" class="row ' + (has(c.names, me) ? 'mine' : '') + '" data-rec="' + esc(c.key) + '"><span class="who"><b>' + esc(name(z)) + '</b><small>' + esc(c.names) + '</small></span><span class="end"><span class="num">' + c.round + '</span><small>' + tier + '</small></span></button>'
                : '<div class="row"><span class="who"><b>' + esc(name(z)) + '</b><small>' + (coop ? 'Co-op only' : 'No record yet') + '</small></span><span class="end"><small>' + tier + '</small></span></div>';
            }).join('') + '</section>';
        }).join('');
      }).join('');
  };

  // ---- PLAYERS and a profile ----
  var players = function () {
    var head = '<div class="head"><h1>Top players</h1></div>';
    if (!data) { return head + waiting(); }
    var all = lists()[list] || [], id = 'list' + list, shown = open[id] ? all : all.slice(0, 10);
    return head + seg('list', LISTS, list) + '<section class="box">' + (shown.map(function (p) {
      var a = player(p.n) || p;
      return '<a class="row ' + (low(p.n) === low(me) ? 'mine' : '') + '" href="' + link(p.n) + '"><span class="num at">' + p.p + '</span>' + rank(a, 38) +
        '<span class="who"><b>' + esc(p.n) + flag(a) + '</b><small>' + wrs(p.w) + '</small></span><span class="end"><span class="num">' + rating(p.r) + '</span></span></a>';
    }).join('') || '<p class="msg">No ratings yet.</p>') + (all.length > shown.length ? '<button type="button" class="more" data-open="' + id + '">Show all ' + all.length + ' players</button>' : '') + '</section>';
  };
  var profile = function (name, mine) {
    var head = '<div class="head">' + (mine ? '<h1>My profile</h1>' : '<button type="button" class="back" data-back aria-label="Back">' + svg('M15 4 7 12l8 8') + '</button><h2>Player</h2>') + '</div>';
    if (!data) { return head + waiting(); }
    var p = player(name);
    var pick = mine ? '<button type="button" class="btn" data-who>' + (name ? 'Not you? Pick your name' : 'Pick your name') + '</button>' : '';
    if (!p) {
      return head + '<div class="box msg">' + (name ? 'No rating for ' + esc(name) + ' yet. A player shows up here after a run past round 10.'
        : 'Pick your name on the leaderboards to see your rating, your records and what to beat next. There\'s no account or password.') + '</div>' + pick;
    }
    // (b: [room id, zone, players, round, 1 if theirs is the record].)
    var bests = (p.b || []).map(function (b) { return { c: cell(b[0] + '|' + b[1] + '|' + b[2]), round: b[3], wr: b[4] }; }).filter(function (b) { return b.c; });
    var high = function (a, b) { return b.round - a.round || (new Date(b.c.date) - new Date(a.c.date)); };
    var row = function (b) {
      return '<button type="button" class="row" data-rec="' + esc(b.c.key) + '">' + pic(b.c.id, b.c.zone) + '<span class="who"><b>' + esc(place(b.c)) + '</b><small>' + b.c.players + 'P, ' + esc(b.c.map) + '</small></span><span class="end"><span class="num">Round ' + b.round + '</span></span></button>';
    };
    var box = function (title, id, rows) { return rows.length ? '<section class="box"><header><h2>' + title + '</h2></header>' + some(id, rows) + '</section>' : ''; };
    var held = bests.filter(function (b) { return b.wr; }).sort(high), others = bests.filter(function (b) { return !b.wr; }).sort(high);
    // (Closest to the record first, by share of its rounds past 10, as the rating counts them and as on the PC's Hub.)
    var part = function (b) { return (b.round - 10) / Math.max(1, b.c.round - 10); };
    var next = others.filter(function (b) { return b.c.round >= b.round; }).sort(function (a, b) { return part(b) - part(a) || (a.c.round - a.round) - (b.c.round - b.round); }).slice(0, 3);
    var id = low(p.n);
    return head + '<div class="card">' + rank(p, 78) + '<div><h1>' + esc(p.n) + '</h1>' + flag(p) + '</div><span class="num">' + rating(p.r) + '<small>Rating</small></span></div>' +
      '<div class="five">' + LISTS.map(function (n, i) {
        var x = player(p.n, i);
        return '<div><small>' + n + '</small><span class="num">' + (x ? '#' + x.p : '-') + '</span><small>' + (x ? rating(x.r) : '') + '</small></div>';
      }).join('') + '</div>' +
      // (World records first: Braeden, 2027-01-01.)
      box(wrs(held.length), id + '-held', held.map(row)) +
      (mine ? box('What to beat next', id + '-next', next.map(function (b) {
        return '<button type="button" class="row" data-rec="' + esc(b.c.key) + '">' + pic(b.c.id, b.c.zone) + '<span class="who"><b>' + esc(place(b.c)) + '</b><small>' + b.c.players + 'P, you\'re at round ' + b.round + '</small></span><span class="end"><span class="num">Round ' + (b.c.round + 1) + '</span><small>takes it</small></span></button>';
      })) : '') +
      box(held.length ? 'Other best rounds' : 'Best rounds', id + '-best', others.map(row)) + pick;
  };

  // ---- ALERTS ----
  // Kept: { name, recs: { board: round }, place, week, version, list: [{ title, text, time, pic, rec | go, unread }] }.
  var alertsNow = function () { var a = kept('alerts'); return a && Array.isArray(a.list) ? a : { name: '', recs: {}, list: [] }; };
  var note = function () {
    var a = alertsNow(), add = [], p = player(me), recs = {};
    cells.forEach(function (c) { if (has(c.names, me)) { recs[c.key] = c.round; } });
    // (Another name, or the first time: nothing to compare with yet.)
    if (p && low(a.name) === low(me)) {
      Object.keys(a.recs || {}).forEach(function (key) {
        var c = cell(key);
        // (A lower round there now: the run was taken down, not beaten.)
        if (c && !has(c.names, me) && c.round >= a.recs[key]) {
          add.push({ title: c.names + ' took your record', text: place(c) + ', ' + size(c.players).toLowerCase() + '. Round ' + c.round + ', yours was ' + a.recs[key] + '.', time: c.date, pic: [c.id, c.zone], rec: key });
        }
      });
      if (a.place && p.p !== a.place && Math.min(p.p, a.place) <= 10) {
        add.push({ title: 'You ' + (p.p < a.place ? 'moved up' : 'dropped') + ' to #' + p.p, text: 'On the ALL list, with a rating of ' + rating(p.r) + '.', time: new Date().toISOString(), go: 'players' });
      }
    }
    var w = week();
    if (w && w.left > 0 && a.week !== w.g.room + '|' + w.g.zone + '|' + data.weekNow.ends) {
      a.week = w.g.room + '|' + w.g.zone + '|' + data.weekNow.ends;
      add.push({ title: 'New Room of the Week: ' + nameOf(w.g.room, w.g.zone), text: (w.g.goals || []).length === 3 ? 'Reach round ' + w.g.goals[0] + ', ' + w.g.goals[1] + ' or ' + w.g.goals[2] + ' solo.' : 'Solo, highest round.', time: weekStart(), pic: [w.g.room, w.g.zone], go: 'home' });
    }
    a.name = p ? me : a.name;
    if (p) { a.recs = recs; a.place = p.p; }
    store(a, add);
  };
  var noteVersion = function () {
    var a = alertsNow(), v = versionName(release);
    if (a.version === v) { return; }
    a.version = v;
    store(a, [{ title: v + ' is out', text: 'Update from BFR Hub on your PC.', time: release.date, go: 'home' }]);
  };
  var store = function (a, add) {
    a.list = add.map(function (x) { x.unread = 1; return x; }).concat(a.list).sort(function (x, y) { return new Date(y.time) - new Date(x.time); }).slice(0, 30);
    keep('alerts', a);
  };
  var alerts = function () {
    var head = '<div class="head"><h1>Alerts</h1></div>';
    var l = alertsNow().list;
    if (!data && !l.length) { return head + waiting(); }
    var html = head + (!me ? '<div class="box msg">Pick your name to get an alert here when someone takes one of your records.<button type="button" class="btn" data-who>Pick your name</button></div>' : '') +
      (l.length ? '<section class="box">' + l.map(function (a) {
        return '<button type="button" class="row" ' + (a.rec ? 'data-rec="' + esc(a.rec) + '"' : 'data-go="' + esc(a.go) + '"') + '>' + (a.pic ? pic(a.pic[0], a.pic[1]) : '<img class="pic" src="sign.png" alt="">') +
          '<span class="who wrap"><b>' + esc(a.title) + '</b><small>' + esc(a.text) + '</small><small>' + when(a.time) + '</small></span>' + (a.unread ? '<span class="new"></span>' : '') + '</button>';
      }).join('') + '</section>' : '<div class="box msg">Nothing yet.</div>') +
      '<p class="foot-note">Alerts show up here when you open BFR Hub.</p>';
    return html;
  };
  var unread = function () { return alertsNow().list.filter(function (x) { return x.unread; }).length; };

  // ---- The page ----
  var TABS = [['home', 'Home', 'M3 11 12 4l9 7v9h-6v-6H9v6H3z'], ['boards', 'Records', 'M4 20V11h4v9M10 20V4h4v16M16 20v-6h4v6M2 20h20'],
    ['players', 'Players', 'M9 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zM2 20v-2c0-2 2-4 7-4s7 2 7 4v2M16 4.500a3.5 3.5 0 0 1 0 6.300M19 14.500c2 .6 3 2 3 3.500v2'],
    ['alerts', 'Alerts', 'M5 17V11a7 7 0 0 1 14 0v6l2 1H3zM10 21h4'], ['me', 'Me', 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21v-2c0-3 3-4.500 8-4.500s8 1.500 8 4.500v2']];
  var PAGES = { home: home, boards: boards, players: players, alerts: alerts, me: function () { return profile(me, true); } };
  // How many are in the game with BFR loaded, as on the game's main menu. Nothing when it isn't known, or nobody is.
  // (Next to the sign, which is there on Home while the records load too: Braeden, 2027-01-01.)
  var playingLine = function () {
    var p = $('playing');
    if (!p) { return; }
    p.hidden = !playing || Date.now() - playingAt > 4 * COUNT;
    p.firstChild.textContent = playing;
  };
  var show = function () {
    var at = location.hash.slice(1), name = '';
    if (at.indexOf('p=') === 0) { try { name = decodeURIComponent(at.slice(2)); } catch (e) { name = at.slice(2); } }
    var page = name ? at : PAGES[at] ? at : 'home';
    var main = $('main'), chips = document.querySelector('.chips'), across = chips ? chips.scrollLeft : 0;
    if (was) { scrolls[was] = main.scrollTop; }
    if (!name) { from = page; }
    main.innerHTML = name ? profile(name) : PAGES[page]();
    playingLine();
    // (The same page drawn again, or back to a list from a player: where it was. A tab: from its top.)
    main.scrollTop = was === page || (!name && was.indexOf('p=') === 0) ? scrolls[page] || 0 : 0;
    chips = document.querySelector('.chips');
    if (chips) { chips.scrollLeft = across; }
    if (page === 'alerts' && unread()) {
      var a = alertsNow();
      a.list.forEach(function (x) { delete x.unread; });
      keep('alerts', a);
    }
    was = page;
    var n = unread();
    $('tabs').innerHTML = TABS.map(function (t) {
      return '<a href="#' + t[0] + '"' + (t[0] === from ? ' aria-current="page"' : '') + '>' + svg(t[2]) + t[1] + (t[0] === 'alerts' && n ? '<i>' + n + '</i>' : '') + '</a>';
    }).join('');
    var w = data && week();
    var back = w ? 'url(' + picture(w.g.room, w.g.zone) + ')' : '';
    if ($('bg').dataset.pic !== back) { $('bg').dataset.pic = back; $('bg').style.backgroundImage = back; }
  };

  // ---- From the bottom: a record's top runs, and picking your name ----
  var sheet = function (html, kind) {
    var s = $('sheet');
    s.className = kind || '';
    s.innerHTML = html;
    if (!s.open) { s.showModal(); }
    s.scrollTop = 0;
  };
  var record = function (key) {
    var c = cell(key);
    if (!c) { return; }
    var tier = TIER[(tiers[c.id] || {})[c.zone]];
    sheet('<header style="background-image:linear-gradient(transparent,#12100e),url(' + esc(picture(c.id, c.zone)) + ')"><h2>' + esc(place(c)) + '</h2><small>' + size(c.players) + ', ' + esc(c.map) + (tier ? ', ' + tier : '') + '</small></header>' +
      c.top.map(function (t, i) {
        return '<div class="row ' + (has(t.names, me) ? 'mine' : '') + '"><span class="num at">' + (i + 1) + '</span><span class="who"><b>' + esc(t.names) + '</b><small>' + (i ? '' : 'World record, ') + BFR.day(t.date) + '</small></span><span class="end"><span class="num">Round ' + t.round + '</span></span></div>';
      }).join('') + '<div class="foot"><button type="button" class="btn" data-shut>Close</button></div>');
  };
  var names = function (find) {
    var l = (data.ratings || []).filter(function (p) { return low(p.n).indexOf(low(find)) >= 0; });
    return l.map(function (p) {
      return '<button type="button" class="row ' + (low(p.n) === low(me) ? 'mine' : '') + '" data-me="' + esc(p.n) + '">' + rank(p, 36) + '<span class="who"><b>' + esc(p.n) + flag(p) + '</b></span><span class="end"><span class="num">' + rating(p.r) + '</span></span></button>';
    }).join('') || '<p class="msg">No one by that name. You show up here after your first run past round 10.</p>';
  };
  var who = function () {
    sheet('<div class="foot"><h2>Which player are you?</h2><input id="find" type="search" autocomplete="off" autocapitalize="off" autocorrect="off" spellcheck="false" placeholder="Find your name" aria-label="Find your name"></div><div id="names">' + names('') + '</div><div class="foot"><button type="button" class="btn" data-shut>Close</button></div>', 'pick');
    $('find').oninput = function () { $('names').innerHTML = names(this.value); };
  };

  // ---- Reading ----
  var getJson = function (url) {
    return fetch(url, { cache: 'no-store' }).then(function (r) {
      if (!r.ok) { throw new Error('HTTP ' + r.status); }
      return r.json();
    });
  };
  var read = function () {
    if (reading) { return; }
    reading = true;
    getJson(demo ? '../data/sample-records.json' : BFR.cfg.recordsUrl + '?format=json').then(function (d) {
      if (!d || !d.maps) { throw new Error('Not records data'); }
      if (demo) { d.weekNow = { n: 155, ends: Math.round(Date.now() / 1000) + 6 * 86400 }; }
      data = d;
      readAt = Date.now();
      failed = false;
      index();
      note();
      keep('data', { at: readAt, data: d });
    }).catch(function () { failed = true; }).then(function () { reading = false; show(); });
  };

  // (The call the records helper makes, with nobody's name: pid=0 isn't counted, and a space is no name.)
  var ask = function () {
    if (document.hidden || Date.now() - askedAt < 10000) { return; }
    askedAt = Date.now();
    (demo ? Promise.resolve('BFR|here\nBFR|playing|12') : fetch(BFR.cfg.recordsUrl + '?here=%20&friends=%20&pid=0', { cache: 'no-store' }).then(function (r) { return r.text(); })).then(function (t) {
      var m = /^BFR\|here[^]*?^BFR\|playing\|(\d+)\s*$/m.exec(t);
      if (m) { playing = Number(m[1]); playingAt = Date.now(); }
    }).catch(function () { /* As it was; gone after 4 minutes. */ }).then(playingLine);
  };

  document.addEventListener('click', function (e) {
    if (e.target === $('sheet')) { $('sheet').close(); return; }
    var b = e.target.closest('button');
    if (!b) { return; }
    var d = b.dataset;
    if (d.rec) { record(d.rec); }
    else if (d.go) { location.hash = d.go; }
    else if (d.count) { count = Number(d.count) + 1; show(); }
    else if (d.list) { list = Number(d.list); show(); }
    else if ('map' in d) { map = d.map; show(); }
    else if (d.open) { open[d.open] = true; show(); }
    else if ('shut' in d) { $('sheet').close(); }
    else if ('who' in d) { who(); }
    else if (d.me) { me = d.me; keep('me', me); note(); $('sheet').close(); show(); }
    else if ('back' in d) { if (steps > 0) { history.back(); } else { location.hash = 'players'; } }
    else if ('hint' in d) { keep('hint', 1); show(); }
    else if ('again' in d) { failed = false; b.textContent = 'Loading...'; read(); }
  });
  window.addEventListener('hashchange', function () {
    steps++;
    if ($('sheet').open) { $('sheet').close(); }
    show();
  });
  document.addEventListener('visibilitychange', function () {
    if (!document.hidden && Date.now() - readAt > FRESH) { read(); }
    if (!document.hidden && Date.now() - playingAt > COUNT) { playingLine(); ask(); }
  });

  // The last records at once, then the new ones.
  var old = kept('data');
  if (old && old.data && old.data.maps) { data = old.data; readAt = old.at; index(); }
  show();
  read();
  ask();
  setInterval(ask, COUNT);
  getJson('../data/rooms.json').then(function (d) {
    d.maps.forEach(function (m) { m.rooms.forEach(function (r) { tiers[r.id] = r.tiers || {}; }); });
    show();
  }).catch(function () { /* No difficulty words, then. */ });
  BFR.loadRelease().then(function (r) { release = r; noteVersion(); show(); }).catch(function () { /* No version news, then. */ });
})();
