// Day8 pause menu (d8-pausemenu): the reference example for HTML pause menus.
//
// Day8 sends (window "message" events):
//   { type: 'day8:pausemenu', open: true|false, serverName, playerName, players, maxPlayers,
//     items: [{ id, label, resource }] }       buttons other resources added with AddPauseMenuItem in Lua
// The page calls:
//   Day8.resume()                 close the menu and play on
//   Day8.openSettings(panel)      the game's own settings: 'video', 'audio', 'controls' or 'game'
//   Day8.pressItem(id)            a resource's button: Day8 fires the Lua event 'pauseMenuItem' (id) in that resource
//   Day8.quit()                   leave the server and close the game (there is no main menu in Day8)
// Opened in a normal browser, the page shows a preview with example buttons.
(function () {
  const $ = (id) => document.getElementById(id);
  function render(m) {
    document.body.style.display = m.open === false ? 'none' : '';
    $('server').textContent = m.serverName || '';
    $('players').textContent = m.maxPlayers ? `${m.players || 0} / ${m.maxPlayers} players` : '';
    $('items').innerHTML = '';
    for (const item of m.items || []) {
      const b = document.createElement('button');
      b.textContent = item.label; b.dataset.item = item.id;
      $('items').appendChild(b);
    }
  }
  document.addEventListener('click', (e) => {
    const b = e.target.closest('button'); if (!b) return;
    if (b.dataset.item) return Day8.pressItem(b.dataset.item);
    if (b.dataset.action === 'resume') Day8.resume();
    else if (b.dataset.action === 'settings') Day8.openSettings(b.dataset.panel);
    else if (b.dataset.action === 'quit') Day8.quit();
  });
  window.addEventListener('keydown', (e) => { if (e.key === 'Escape') Day8.resume(); });
  window.addEventListener('message', (e) => { const m = e.data || {}; if (m.type === 'day8:pausemenu') render(m); });

  if (!window.Day8) {   // preview in a normal browser
    const log = (s) => console.log('[preview] ' + s);
    window.Day8 = { resume: () => log('resume'), openSettings: (p) => log('settings ' + p), pressItem: (id) => log('item ' + id), quit: () => log('quit'), preview: true };
    window.postMessage({ type: 'day8:pausemenu', open: true, serverName: 'Preview server', players: 3, maxPlayers: 16,
      items: [{ id: 'orp:character', label: 'Character', resource: 'orp-core' }, { id: 'orp:bank', label: 'Bank', resource: 'orp-bank' }] }, '*');
  }
})();
