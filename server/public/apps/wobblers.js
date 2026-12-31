// Handy-Seite von WOBBLERS: Wesen aus Punkten, Knochen und Muskeln malen
import { h, C64, buzz } from '/kauz.js';
const VOR = {
  Dackel: [[14, 0], [22, 16], [42, 16], [50, 0], [24, 0], [40, 0], [54, 26]], Dackelv: ['0-1', '1-2', '2-3', '0-4', '5-3', '1-4', '2-5', '2-6', '0~2', '3~1', '4~2', '5~1'],
  Hopser: [[16, 0], [48, 0], [32, 20], [18, 30], [46, 30]], Hopserv: ['0-2', '1-2', '0~1', '2-3', '2-4', '3~4', '0~3', '1~4'],
  Wurm: [[8, 0], [17, 6], [26, 0], [35, 6], [44, 0], [53, 6]], Wurmv: ['0-1', '1-2', '2-3', '3-4', '4-5', '0~2', '1~3', '2~4', '3~5'],
};
const bau = n => ({ p: VOR[n].map(q => [...q]), v: VOR[n + 'v'].map(s => [+s[0], +s[2], s[1] === '~' ? 1 : 0]) });
export default function mount(el, api) {
  const KEY = 'kauz-wobbler', farbe = C64[api.me.color]; let W = null, tool = 'p', sel = -1, drag = -1, von = -1, ziel = null, undo = [], versuche = 0, timer = 0, drin = false, alive = true, t0 = performance.now(), geladen = false;
  try { const o = JSON.parse(localStorage.getItem(KEY)); if (o && Array.isArray(o.p) && Array.isArray(o.v) && o.p.length <= 8 && o.v.length <= 16 && o.p.every(q => Array.isArray(q) && q.length === 2 && q.every(Number.isInteger)) && o.v.every(q => Array.isArray(q) && q.length === 3)) W = o; } catch {} if (!W) { W = bau('Hopser'); geladen = true; }
  const merk = () => { undo.push(JSON.stringify(W)); if (undo.length > 40) undo.shift(); geladen = false; }, sichern = () => { try { localStorage.setItem(KEY, JSON.stringify(W)); } catch {} };
  const say = h('div', { class: 'meldung', role: 'status' }, 'Male dein Wesen: Punkte setzen, dann von Punkt zu Punkt ziehen.'), hint = (t, bad) => { say.textContent = t; say.classList.toggle('fehler', !!bad); };
  const cv = h('canvas', { width: 640, height: 560, 'aria-label': 'Zeichenfläche', style: { width: '100%', borderRadius: '10px', background: '#12141d' } }), g = cv.getContext('2d');
  const S = 640 / 64, FL = 505, X = x => (x + .5) * S * 63 / 64 + 2, Y = y => FL - y * 7.7, ab = e => { const r = cv.getBoundingClientRect(), px = (e.clientX - r.left) / r.width * 640, py = (e.clientY - r.top) / r.height * 560; return [px, py, Math.max(0, Math.min(63, Math.round((px - 7) / (S * 63 / 64)))), Math.max(0, Math.min(63, Math.round((FL - py) / 7.7)))]; };
  const nah = (px, py, d = 46) => { let b = -1, m = d * d; W.p.forEach((q, i) => { const l = (X(q[0]) - px) ** 2 + (Y(q[1]) - py) ** 2; if (l < m) { m = l; b = i; } }); return b; };
  function weg(i) { W.p.splice(i, 1); W.v = W.v.filter(v => v[0] !== i && v[1] !== i).map(v => [v[0] - (v[0] > i), v[1] - (v[1] > i), v[2]]); }
  function verbinde(a, b) {
    if (a === b || a < 0 || b < 0) return; const i = W.v.findIndex(v => (v[0] === a && v[1] === b) || (v[0] === b && v[1] === a)), art = tool === 'm' ? 1 : 0;
    if (i >= 0) { if (W.v[i][2] === art) return; merk(); W.v[i][2] = art; } else { if (W.v.length >= 16) return hint('Mehr als 16 Verbindungen gehen nicht.', true); merk(); W.v.push([a, b, art]); }
    if (art && W.v.filter(v => v[2]).length > 8) { W = JSON.parse(undo.pop()); return hint('Höchstens acht Muskeln, sonst platzt es.', true); } buzz(12);
  }
  cv.addEventListener('pointerdown', e => {
    e.preventDefault(); cv.setPointerCapture(e.pointerId); const [px, py, x, y] = ab(e), i = nah(px, py);
    if (tool === 'p') { if (i >= 0) { merk(); drag = i; } else if (W.p.length >= 8) hint('Mehr als acht Punkte gehen nicht. Punkte kannst du verschieben.', true); else { merk(); W.p.push([x, y]); drag = W.p.length - 1; buzz(8); } }
    else if (tool === 'x') { if (i >= 0) { merk(); weg(i); buzz(15); } else { let b = -1, m = 26; W.v.forEach((v, k) => { const [ax, ay, bx, by] = [X(W.p[v[0]][0]), Y(W.p[v[0]][1]), X(W.p[v[1]][0]), Y(W.p[v[1]][1])], t = Math.max(0, Math.min(1, ((px - ax) * (bx - ax) + (py - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2 || 1))), d = Math.hypot(ax + t * (bx - ax) - px, ay + t * (by - ay) - py); if (d < m) { m = d; b = k; } }); if (b >= 0) { merk(); W.v.splice(b, 1); buzz(15); } } }
    else { von = i; ziel = [px, py]; if (i < 0) { sel = -1; hint('Fang auf einem Punkt an.'); } }
  });
  cv.addEventListener('pointermove', e => { if (!cv.hasPointerCapture(e.pointerId)) return; const [px, py, x, y] = ab(e); if (drag >= 0) W.p[drag] = [x, y]; else if (von >= 0) ziel = [px, py]; });
  const auf = e => { if (von >= 0 && ziel) { const i = nah(...ziel); if (i >= 0 && i !== von) { verbinde(von, i); sel = -1; } else if (i === von) { if (sel >= 0 && sel !== von) { verbinde(sel, von); sel = -1; } else sel = sel === von ? -1 : von; } } drag = von = -1; ziel = null; sichern(); };
  cv.addEventListener('pointerup', auf); cv.addEventListener('pointercancel', auf);
  const T = [['p', 'Punkt'], ['k', 'Knochen'], ['m', 'Muskel'], ['x', 'Weg']].map(([k, t]) => h('button', { style: { minWidth: 0, padding: '.85em .3em' }, 'aria-pressed': 'false', onclick: () => { tool = k; sel = -1; zeig(); hint({ p: 'Tippen setzt einen Punkt, Ziehen verschiebt ihn.', k: 'Zieh von Punkt zu Punkt. Knochen halten die Länge.', m: 'Zieh von Punkt zu Punkt. Muskeln ziehen und strecken sich.', x: 'Tippe auf einen Punkt oder eine Verbindung.' }[k]); } , 'data-t': k }, t));
  const zeig = () => T.forEach(b => { const an = b.dataset.t === tool; b.setAttribute('aria-pressed', an); b.style.background = an ? 'var(--slot)' : ''; b.style.color = an ? '#14150c' : ''; });
  const los = h('button', { class: 'haupt', onclick: () => { versuche = 0; schick(); } }, 'Züchten!'), rennen = h('button', { onclick: () => { api.send(11); hint('Rennen angemeldet. Schau auf den großen Bildschirm.'); }, disabled: true }, 'Rennen starten');
  function schick() {
    clearTimeout(timer); const n = W.p.length, d = [n, W.v.length, ...Array.from({ length: 8 }, (_, i) => W.p[i] ? W.p[i][0] : 0), ...unten()]; for (let i = 0; i < 16; i++) { const v = W.v[i]; d.push(v ? v[0] | v[1] << 3 | v[2] << 6 : 0); }
    api.send(10, d); hint('Unterwegs zum C64 …');
  }
  const unten = () => { const m = W.p.length ? Math.min(...W.p.map(q => q[1])) : 0; return Array.from({ length: 8 }, (_, i) => W.p[i] ? W.p[i][1] - m : 0); };             // auf den Boden stellen
  const st = h('div', { class: 'liste' }), wert = (a, b) => h('div', { style: { flex: '1 1 0' } }, h('p', { style: { fontSize: '.8rem' } }, a), b), G = h('b', { style: { fontSize: '1.35rem' } }, '–'), D = h('b', { style: { fontSize: '1.35rem' } }, '–'), P = h('b', { style: { fontSize: '1.35rem' } }, '–');
  st.append(h('div', { class: 'meldung', style: { display: 'flex', gap: '12px' } }, wert('Generation', G), wert('Rekord', D), wert('Platz', P)));
  const meter = (l, o) => ((l | o << 8) / 32).toFixed(1).replace('.', ',') + ' m';
  const lade = n => { merk(); W = bau(n); geladen = true; sichern(); };
  el.append(cv, h('div', { class: 'reihe' }, T), h('div', { class: 'reihe klein' }, h('button', { onclick: () => { if (undo.length) { W = JSON.parse(undo.pop()); sichern(); } } }, 'Zurück'), Object.keys(VOR).filter(k => !k.endsWith('v')).map(n => h('button', { onclick: () => lade(n) }, n)), h('button', { onclick: () => { merk(); W = { p: [], v: [] }; tool = 'p'; zeig(); sichern(); } }, 'Leer')), h('div', { class: 'reihe' }, los, rennen), say, st); for (const b of el.querySelectorAll('.klein button')) Object.assign(b.style, { minWidth: 0, padding: '.85em .2em', fontSize: '.88rem' }); zeig();
  function bild(t) {
    if (!alive) return; requestAnimationFrame(bild); g.clearRect(0, 0, 640, 560); g.fillStyle = '#262a38'; for (let y = 0; y < 64; y += 8) for (let x = 0; x <= 64; x += 8) g.fillRect(X(x) - 2, Y(y) - 2, 4, 4);
    g.fillStyle = '#1d3a22'; g.fillRect(0, FL + 12, 640, 60); g.fillStyle = '#56ac4d'; g.fillRect(0, FL + 9, 640, 5); const s = (t - t0) / 1000;
    if (!W.p.length) { g.fillStyle = '#8f95ab'; g.font = '30px system-ui,sans-serif'; g.textAlign = 'center'; g.fillText('Tippe, um den ersten Punkt zu setzen', 320, 270); }
    W.v.forEach((v, i) => { const a = W.p[v[0]], b = W.p[v[1]]; if (!a || !b) return; g.lineCap = 'round'; g.lineWidth = v[2] ? 13 + 6 * Math.sin(s * 5 + i * 1.7) : 9; g.strokeStyle = v[2] ? '#e0705f' : '#f4f3e6'; g.beginPath(); g.moveTo(X(a[0]), Y(a[1])); g.lineTo(X(b[0]), Y(b[1])); g.stroke(); });
    if (von >= 0 && ziel) { g.setLineDash([14, 12]); g.lineWidth = 7; g.strokeStyle = tool === 'm' ? '#e0705f' : '#f4f3e6'; g.beginPath(); g.moveTo(X(W.p[von][0]), Y(W.p[von][1])); g.lineTo(...ziel); g.stroke(); g.setLineDash([]); }
    W.p.forEach((q, i) => { g.fillStyle = i === sel || i === von || i === drag ? '#fff' : farbe; g.beginPath(); g.arc(X(q[0]), Y(q[1]), i === sel || i === von ? 19 : 15, 0, 7); g.fill(); });
    if (W.p.length > 1) { const k = W.p.reduce((a, q) => q[1] > a[1] ? q : a), x = X(k[0]), y = Y(k[1]) - 12, zu = s % 4.3 > 4.15; for (const o of [-15, 15]) { g.fillStyle = '#edf171'; g.beginPath(); g.ellipse(x + o, y, 16, zu ? 2 : 16, 0, 0, 7); g.fill(); if (!zu) { g.fillStyle = '#0b0c12'; g.beginPath(); g.arc(x + o + 4, y + 2, 7, 0, 7); g.fill(); } } }
  } requestAnimationFrame(bild);
  return {
    onEvent(k, d) {
      if (k === 1 && d.length >= 6) { G.textContent = d[0] | d[1] << 8; D.textContent = meter(d[2], d[3]); P.textContent = d[4] + ' von ' + d[5]; if (!drin) { drin = true; rennen.disabled = false; } }
      if (k === 2 && d.length >= 4) { hint(d[0] === 1 ? `Gewonnen! ${meter(d[1], d[2])} in zehn Sekunden.` : `Platz ${d[0]} von ${d[3]} mit ${meter(d[1], d[2])}.`); buzz(d[0] === 1 ? 200 : 40); }
      if (k === 3) { if (d[0]) { drin = true; rennen.disabled = false; hint('Geschlüpft! Dein Wesen lernt jetzt auf dem C64 laufen.'); buzz(60); } else if (versuche++ < 8) { hint('Gerade läuft ein Rennen, gleich ist dein Wesen dran …'); timer = setTimeout(schick, 2500); } else hint('Der C64 ist beschäftigt. Versuch es später noch mal.', true); }
      if (k === 4) hint(String(d), true);
    }, destroy() { alive = false; clearTimeout(timer); sichern(); },
  };
}
