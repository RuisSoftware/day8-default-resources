// Day8 loading screen (d8-loadscreen): the reference example for HTML loading screens.
//
// Day8 sends messages to the page (window "message" events):
//   { type: 'day8:handover', serverName, playerName, maxPlayers, resources: [{ name, size }] }
//   { type: 'day8:progress', phase: 'starting'|'connecting'|'downloading'|'loading'|'spawning', fraction: 0..1, text }
//   { eventName: 'loadProgress', loadFraction }            (FiveM-style, for screens ported from FiveM)
// The page can call:
//   Day8.shutdown()      close the loading screen (only needed with loadscreen_manual_shutdown 'yes')
// Opened in a normal browser (no Day8), the page plays a short preview so it can be designed without the game.
(function () {
  const $ = (id) => document.getElementById(id);
  const fallback = JSON.parse(document.getElementById('day8-fallback').textContent);
  document.documentElement.style.setProperty('--accent', fallback.accent || '#c2410c');
  let tips = fallback.tips || [], tipIndex = 0;

  function showTip() {
    if (!tips.length) return;
    $('tip').textContent = 'Tip: ' + tips[tipIndex % tips.length];
    tipIndex++;
  }
  setInterval(showTip, 7000); showTip();

  function progress(phase, fraction, text) {
    $('fill').style.width = Math.max(2, Math.round(fraction * 100)) + '%';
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
    if (m.type === 'day8:handover') $('server').textContent = m.serverName || '';
    else if (m.type === 'day8:progress') progress(m.phase, m.fraction || 0, m.text);
    else if (m.eventName === 'loadProgress') progress('loading', m.loadFraction || 0);
  });

  // Preview in a normal browser: Day8 provides window.Day8 in the game.
  if (!window.Day8) {
    window.Day8 = { shutdown: () => document.body.style.opacity = '0', preview: true };
    const post = (data, ms) => setTimeout(() => window.postMessage(data, '*'), ms);
    post({ type: 'day8:handover', serverName: 'Preview server', playerName: 'Survivor', resources: [] }, 300);
    const steps = [['starting', .15, 'Starting 7 Days to Die'], ['connecting', .32, 'Connecting to the server'],
                   ['downloading', .45, 'Downloading server files'], ['loading', .8, 'Loading the world'], ['spawning', .97, 'Entering the world']];
    steps.forEach(([p, f, t], i) => post({ type: 'day8:progress', phase: p, fraction: f, text: t }, 900 + i * 1400));
  }
})();
