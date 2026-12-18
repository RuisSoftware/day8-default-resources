// Day8 loading screen (d8-loadscreen): the reference example for HTML loading screens.
//
// Day8 sends messages to the page (window "message" events):
//   { type: 'day8:handover', serverName, playerName, accentColor }
//   { type: 'day8:progress', phase: 'starting'|'connecting'|'downloading'|'loading'|'spawning', fraction: 0..1, text }
//   { eventName: 'loadProgress', loadFraction }            (for loading screens written for other platforms)
//   { type: 'day8:stage', stages: [{ id, label, detail, seconds, done, count, total }] }
// The page can call:
//   Day8.shutdown()      close the loading screen (only needed with loadscreen_manual_shutdown 'yes')
//   Day8.ready()         the page has drawn (sent on load); Day8's own loading screen then steps aside
// Opened in a normal browser (no Day8), the page plays a short preview so it can be designed without the game.
(function () {
  const $ = (id) => document.getElementById(id);
  const fallback = JSON.parse(document.getElementById('day8-fallback').textContent);
  const accent = (c) => { if (/^#[0-9a-f]{6}$/i.test(c || '')) document.documentElement.style.setProperty('--accent', c); };
  accent(fallback.accent);
  let tips = fallback.tips || [], tipIndex = 0;

  function showTip() {
    if (!tips.length) return;
    $('tip').textContent = tips[tipIndex % tips.length];
    tipIndex++;
  }
  setInterval(showTip, 7000); showTip();

  function progress(phase, fraction, text) {
    $('fill').style.width = Math.max(1, Math.round(fraction * 100)) + '%';
    $('percent').textContent = Math.round(fraction * 100) + '%';
    if (text) $('status').textContent = text;
    let seen = false;
    for (const li of document.querySelectorAll('#steps li')) {
      const now = li.dataset.phase === phase;
      li.className = now ? 'now' : (seen ? '' : 'done');
      if (now) seen = true;
    }
  }

  window.addEventListener('message', (e) => {
    const m = e.data || {};
    if (m.type === 'day8:handover') {
      $('server').textContent = m.serverName || '';
      $('player').textContent = m.playerName ? '· ' + m.playerName : '';
      accent(m.accentColor);
    }
    else if (m.type === 'day8:progress') progress(m.phase, m.fraction || 0, m.text);
    else if (m.eventName === 'loadProgress') progress('loading', m.loadFraction || 0);
  });

  // In the game the NUI engine gives the page GetParentResourceName(); Day8.shutdown() and Day8.ready() ("the page has
  // drawn", so Day8's own screen can step aside) go through Day8's built-in callback __day8_loadscreen.
  if (!window.Day8 && typeof GetParentResourceName === 'function') {
    const call = (data) => fetch('https://' + GetParentResourceName() + '/__day8_loadscreen', {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) }).catch(() => {});
    window.Day8 = { shutdown: () => call({ shutdown: true }), ready: () => call({ ready: true }) };
    const ready = () => requestAnimationFrame(() => window.Day8.ready());
    if (document.readyState === 'complete') ready(); else window.addEventListener('load', ready);
  }

  // Preview in a normal browser: no GetParentResourceName, so no game.
  if (!window.Day8) {
    window.Day8 = { shutdown: () => document.body.style.opacity = '0', preview: true };
    const post = (data, ms) => setTimeout(() => window.postMessage(data, '*'), ms);
    post({ type: 'day8:handover', serverName: 'Preview server', playerName: 'Survivor' }, 300);
    const steps = [['starting', .15, 'Starting 7 Days to Die'], ['connecting', .32, 'Connecting to the server'],
                   ['downloading', .45, 'Downloading server files'], ['loading', .8, 'Loading the world'], ['spawning', .97, 'Entering the world']];
    steps.forEach(([p, f, t], i) => post({ type: 'day8:progress', phase: p, fraction: f, text: t }, 900 + i * 1400));
  }
})();
