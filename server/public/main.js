import { h, C64, buzz } from '/kauz.js';
const root = document.getElementById('app'); let ws = null, me = null, cur = null, curKey = null, wake = null, tries = 0, dead = false, last = 0;
const store = { get: k => { try { return localStorage.getItem(k); } catch { return null; } }, set: (k, v) => { try { localStorage.setItem(k, v); } catch {} } };
const hex = n => Array.from(crypto.getRandomValues(new Uint8Array(n)), x => x.toString(16).padStart(2, '0')).join('');
let sid = store.get('kauz-sid'); if (!sid) store.set('kauz-sid', sid = hex(16));
const eyes = () => h('div', { class: 'augen', 'aria-hidden': 'true' }, h('i'), h('i'));
const apps = await fetch('/api/apps').then(r => r.json()).catch(() => []), code = location.pathname.slice(1).toUpperCase();

if (!code) home(); else join(code);

function home() {
  const inp = h('input', { maxlength: 4, autocapitalize: 'characters', autocomplete: 'off', spellcheck: 'false', 'aria-label': 'Raumcode', placeholder: 'KAUZ' });
  root.replaceChildren(h('div', { class: 'mitte' }, eyes(), h('h1', {}, 'Welcher Raum?'), h('p', {}, 'Vier Zeichen, sie stehen groß auf dem C64.'),
    h('form', { class: 'spalte', style: { width: '100%' }, onsubmit: e => { e.preventDefault(); const v = inp.value.trim().toUpperCase(); if (v.length === 4) location.href = '/' + v; } }, h('div', { class: 'code' }, inp), h('button', { class: 'haupt' }, 'Raum betreten')),
    h('div', { class: 'liste', style: { marginTop: '28px' } }, h('h2', {}, 'Programme für den C64 Ultimate'), h('p', {}, 'Jedes Programm lädt einzeln und findet denselben Raum wieder.'), h('a', { class: 'knopf haupt', href: '/kauzbox.zip', style: { display: 'flex' } }, 'Alle mit Einstellungen laden (ZIP)'), apps.map(a => h('a', a.prg ? { href: `/prg/${a.key}.prg`, download: a.key + '.prg' } : {}, a.titel, h('span', {}, a.kurz), h('em', {}, a.prg ? 'PRG laden' : 'fehlt noch'))))));
}
function join(c) {
  const n = h('input', { maxlength: 8, value: store.get('kauz-name') || '', autocomplete: 'off', placeholder: 'Dein Name', 'aria-label': 'Dein Name' });
  root.replaceChildren(h('div', { class: 'mitte' }, eyes(), h('h1', {}, 'Raum ' + c), h('p', {}, 'Höchstens acht Zeichen. So heißt du auf dem C64.'), h('form', { class: 'spalte', style: { width: '100%' }, onsubmit: e => { e.preventDefault(); store.set('kauz-name', n.value.trim()); connect(c); } }, n, h('button', { class: 'haupt' }, 'Mitmachen'))));
  if (store.get('kauz-room') === c && store.get('kauz-name') != null && Date.now() - +(store.get('kauz-time') || 0) < 36e5) connect(c);
}
function connect(c) {
  dead = false; store.set('kauz-room', c); store.set('kauz-time', Date.now()); ws = new WebSocket((location.protocol === 'https:' ? 'wss://' : 'ws://') + location.host + '/ws');
  ws.onopen = () => { tries = 0; ws.send(JSON.stringify({ t: 'hello', room: c, name: store.get('kauz-name') || '', sid })); };
  ws.onmessage = e => { const m = JSON.parse(e.data);
    if (m.t === 'you') { me = m; document.documentElement.style.setProperty('--slot', C64[m.color]); show(m.app, m.on); lock(); }
    else if (m.t === 'app') { if (m.app !== curKey) buzz(20); curKey = null; show(m.app, true); } else if (m.t === 'c64') show(curKey, m.on);
    else if (m.t === 'ev' && cur && cur.onEvent) cur.onEvent(m.k, m.d); else if (m.t === 'players' && cur && cur.onPlayers) cur.onPlayers(m.list);
    else if (m.t === 'err') { dead = true; notice(m.text, true); } };
  ws.onclose = e => { if (dead || e.code === 4002) { if (e.code === 4002) notice('Der Raum ist in einem anderen Fenster offen.', true); return; } if (cur && cur.destroy) cur.destroy(); cur = null; curKey = null; notice('Verbindung weg, ich versuche es wieder …'); setTimeout(() => connect(c), Math.min(5000, 400 * 2 ** tries++)); };
}
function notice(t, back) { root.replaceChildren(h('div', { class: 'mitte' }, eyes(), h('h1', {}, t), back && h('a', { class: 'knopf haupt', href: '/' }, 'Anderen Raum eingeben'))); }
async function show(key, on) {
  const a = apps.find(x => x.key === key); if (on && key === curKey && cur) return; if (cur && cur.destroy) { try { cur.destroy(); } catch {} } cur = null; curKey = key; api.joy(0, true);
  if (!on || !a) return notice(on ? 'Gleich geht es los.' : 'Warte auf den C64. Lade dort das nächste Programm, du bleibst im Raum.');
  const el = h('div', { id: 'spiel' }); root.replaceChildren(h('header', { class: 'kopf' }, h('span', { class: 'raum' }, me.room), h('span', { class: 'titel' }, a.titel), h('span', { class: 'ich' }, h('b'), me.name)), el);
  try { const m = await import(`/apps/${key}.js`); if (curKey === key) cur = m.default(el, api) || {}; } catch (e) { console.error(e); const { gamepad } = await import('/kauz.js'); if (curKey === key) { el.append(gamepad(api)); cur = {}; } }
}
const api = {
  get me() { return me; }, joy(v, force) { if (v === last && !force) return; last = v; if (ws && ws.readyState === 1 && me) ws.send(JSON.stringify({ t: 'joy', v })); },
  send(k, d = [], extra = {}) { if (ws && ws.readyState === 1) ws.send(JSON.stringify({ ...extra, t: 'ev', k, d: [...d] })); },              // Art 0-249, Bytes
  async upload(kind, bytes, meta = {}) { const r = await fetch(`/up/${me.room}/${sid}/${kind}?${new URLSearchParams(meta)}`, { method: 'POST', body: bytes }); if (!r.ok) throw new Error(await r.text()); },
};
async function lock() { try { wake = await navigator.wakeLock.request('screen'); } catch {} }
document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'visible' && me) lock(); }); window.addEventListener('blur', () => api.joy(0));
