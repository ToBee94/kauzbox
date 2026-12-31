// Handy-Seite von KAUZPLANET: Parzelle suchen, bebauen, benennen, abschicken
import { h, C64, buzz } from '/kauz.js';
import { erde, farbe, SEE, N } from '/apps/planet-karte.js';
const PAL = [['Wiese', '#6fbf58'], ['Wald', '#2f6f2a'], ['Wasser', '#4b48c8'], ['Sand', '#c08a4a'], ['Fels', '#7a4a20'], ['Schnee', '#d8d8ff'], ['Straße', '#4a4a4a'], ['Beton', '#8c8c8c'], ['Ziegel', '#a3474c'], ['Rosa', '#d98a8e'], ['Putz', '#e4e4e4'], ['Lila', '#8e3c97'], ['Türkis', '#75cec8'], ['Haus mit Licht', '#6b6b6b'], ['Lampe', '#edf171'], ['Teer', '#1c1c1c']];
const HOCH = i => i * i / 4 + i * 3;
const STEMPEL = {
  Haus: { z: ['4d4d4d4d4d', '5858585858', '6868686868', '5858585858', '4d4d4d4d4d'] }, Turm: { z: ['0000000000', '00ededed00', '00edfeed00', '00ededed00', '0000000000'] },
  Baum: { z: ['0000310000', '0041514100', '3151615131', '0041514100', '0000310000'] }, Kauz: { z: ['00a900a900', '8484848484', '9e8f838f9e', '8484848484', '0074747400'] },
};
let RAW = null;
export default function mount(el, api) {
  if (!RAW) RAW = erde();
  let sel = null, own = new Map(), fest = new Set(), cells = new Uint8Array(256), tool = 'mal', col = 13, hoch = 5, down = false, undo = [], alive = true, info = null;
  const say = h('div', { class: 'meldung', role: 'status' }, 'Tippe auf die Karte und such dir eine Parzelle.');
  const hint = (t, bad) => { say.textContent = t; say.classList.toggle('fehler', !!bad); };
  // ---- Karte: ein Punkt je Parzelle, darunter die Lupe
  const map = h('canvas', { width: 512, height: 512, 'aria-label': 'Karte des Planeten', style: { width: '100%', aspectRatio: '1', borderRadius: '10px', imageRendering: 'pixelated' } }), lupe = h('canvas', { width: 360, height: 216, 'aria-label': 'Ausschnitt, tippen wählt genau', style: { width: '100%', borderRadius: '10px' } });
  const base = document.createElement('canvas'); base.width = base.height = 256;
  { const g = base.getContext('2d'), im = g.createImageData(256, 256); for (let y = 0; y < 256; y++) for (let x = 0; x < 256; x++) { const X = x * 4 + 2, Y = y * 4 + 2, c = farbe(RAW[Y * N + X], RAW[Y * N + X - 2], RAW[Y * N + (X + 512) % N] >= SEE); im.data.set([...c, 255], (y * 256 + x) * 4); } g.putImageData(im, 0, 0); }
  const RX = 5, RY = 3, Z = 360 / 11;
  function drawMap() {
    const g = map.getContext('2d'); g.imageSmoothingEnabled = false; g.drawImage(base, 0, 0, 512, 512);
    for (const [k, m] of own) { g.fillStyle = m ? '#edf171' : '#e0705f'; g.fillRect((k & 255) * 2 - 1, (k >> 8) * 2 - 1, 4, 4); } g.fillStyle = '#e0705f'; for (const k of fest) g.fillRect((k & 255) * 2 - 1, (k >> 8) * 2 - 1, 4, 4);
    if (sel) { g.strokeStyle = '#edf171'; g.lineWidth = 3; g.strokeRect((sel.x - RX) * 2, (sel.y - RY) * 2, (2 * RX + 1) * 2, (2 * RY + 1) * 2); }
    const l = lupe.getContext('2d'); l.fillStyle = '#171923'; l.fillRect(0, 0, 360, 216); if (!sel) return;
    for (let j = -RY; j <= RY; j++) for (let i = -RX; i <= RX; i++) {
      const x = sel.x + i & 255, y = sel.y + j & 255, k = y << 8 | x, px = (i + RX) * Z, py = (j + RY) * Z - 6;
      for (let v = 0; v < 4; v++) for (let u = 0; u < 4; u++) { const X = x * 4 + u, Y = y * 4 + v; l.fillStyle = `rgb(${farbe(RAW[Y * N + X], RAW[Y * N + (X + N - 1) % N], RAW[Y * N + (X + 512) % N] >= SEE)})`; l.fillRect(px + u * Z / 4, py + v * Z / 4, Z / 4 + .5, Z / 4 + .5); }
      if (own.has(k) || fest.has(k)) { l.fillStyle = own.get(k) ? 'rgba(237,241,113,.8)' : 'rgba(224,112,95,.8)'; l.fillRect(px + 7, py + 7, Z - 14, Z - 14); }
      l.strokeStyle = 'rgba(11,12,18,.35)'; l.lineWidth = 1; l.strokeRect(px, py, Z, Z);
    }
    l.strokeStyle = '#edf171'; l.lineWidth = 4; l.strokeRect(RX * Z, RY * Z - 6, Z, Z);
  }
  const go = h('button', { class: 'haupt', disabled: true, onclick: () => open() }, 'Hier bauen');
  function pick(x, y) { sel = { x: x & 255, y: y & 255 }; info = null; const k = sel.y << 8 | sel.x; go.disabled = true; hint(`Parzelle ${sel.x}.${sel.y} …`); if (fest.has(k)) hint(`Parzelle ${sel.x}.${sel.y} gehört der Stadt.`); else if (own.has(k)) api.send(32, [sel.x, sel.y]); else { hint(`Parzelle ${sel.x}.${sel.y} ist frei.`); go.disabled = false; go.textContent = 'Hier bauen'; } drawMap(); }
  const pos = (c, e) => { const r = c.getBoundingClientRect(); return [(e.clientX - r.left) / r.width, (e.clientY - r.top) / r.height]; };
  map.addEventListener('pointerdown', e => { const [x, y] = pos(map, e); pick(x * 256 | 0, y * 256 | 0); buzz(6); });
  lupe.addEventListener('pointerdown', e => { if (!sel) return; const [x, y] = pos(lupe, e); pick(sel.x + Math.floor(x * 11) - RX, sel.y + Math.floor((y * 216 + 6) / Z) - RY); buzz(6); });
  const karte = h('div', { class: 'spalte' }, map, h('p', {}, 'Rot ist vergeben, Gelb gehört dir. In der Lupe triffst du genau.'), lupe, go);
  // ---- Bauen
  const iso = h('canvas', { width: 640, height: 460, 'aria-label': 'Vorschau', style: { width: '100%', borderRadius: '10px', background: 'linear-gradient(#0b0c12,#3a2a6a 55%,#c46c71 80%,#edf171)' } }), grid = h('canvas', { width: 480, height: 480, 'aria-label': 'Bauraster 16 mal 16', style: { width: '100%', aspectRatio: '1', borderRadius: '10px', touchAction: 'none' } });
  const shade = (c, k) => { const v = parseInt(c.slice(1), 16); return `rgb(${[v >> 16, v >> 8 & 255, v & 255].map(q => Math.max(0, Math.min(255, q * k)) | 0)})`; };
  function draw() {
    if (!alive) return; const g = grid.getContext('2d'); g.font = '600 13px ui-monospace,monospace'; g.textAlign = 'center'; g.textBaseline = 'middle';
    for (let i = 0; i < 256; i++) { const x = (i & 15) * 30, y = (15 - (i >> 4)) * 30, c = cells[i], q = PAL[c & 15][1], z = c >> 4; g.fillStyle = shade(q, .55 + z / 24); g.fillRect(x, y, 30, 30); g.fillStyle = shade(q, .85 + z / 24); g.fillRect(x + 1, y + 1, 27, 27); if (z) { g.fillStyle = [5, 10, 14].includes(c & 15) ? '#1c1c1c' : '#fff'; g.fillText(z, x + 15, y + 16); } }
    const v = iso.getContext('2d'); v.clearRect(0, 0, 640, 460); const W = 19, H = 9;
    for (let s = 30; s >= 0; s--) for (let i = 0; i < 16; i++) { const j = s - i; if (j < 0 || j > 15) continue; const c = cells[j * 16 + i], z = HOCH(c >> 4) * 1.55 + 4, q = PAL[c & 15][1], X = 320 + (i - j) * W, Y = 436 - (i + j) * H, T = Y - z;
      const p = (f, ...a) => { v.fillStyle = f; v.beginPath(); for (let k = 0; k < a.length; k += 2) v.lineTo(a[k], a[k + 1]); v.fill(); };
      p(shade(q, .62), X - W, Y - H, X, Y, X, T, X - W, T - H); p(shade(q, .42), X + W, Y - H, X, Y, X, T, X + W, T - H); p(q, X, T, X + W, T - H, X, T - 2 * H, X - W, T - H);
      if ((c & 15) === 13) for (let k = 8; k < z - 6; k += 9) if ((k * 7 + i * 5 + j * 3) % 4) { p('#edf171', X - W + 4, Y - H + 2 - k, X - 4, Y - 2 - k, X - 4, Y - 6 - k, X - W + 4, Y - H - 2 - k); if ((k + i) % 3) p('#c9b24a', X + W - 4, Y - H + 2 - k, X + 4, Y - 2 - k, X + 4, Y - 6 - k, X + W - 4, Y - H - 2 - k); } }
  }
  const at = e => { const [x, y] = pos(grid, e), i = x * 16 | 0, j = 15 - (y * 16 | 0); return i >= 0 && i < 16 && j >= 0 && j < 16 ? [i, j] : null; };
  let lastc = -1;
  function put(e) {
    const p = at(e); if (!p) return; const i = p[1] * 16 + p[0]; if (i === lastc && down) return; lastc = i; const z = cells[i] >> 4;
    if (tool === 'mal') cells[i] = hoch << 4 | col; else if (tool === 'rauf') cells[i] = Math.min(15, z + 1) << 4 | cells[i] & 15; else if (tool === 'runter') cells[i] = Math.max(0, z - 1) << 4 | cells[i] & 15;
    else STEMPEL[tool].z.forEach((r, b) => { for (let a = 0; a < 5; a++) { const c = parseInt(r.substr(a * 2, 2), 16), x = p[0] + a - 2, y = p[1] + b - 2; if (c && x >= 0 && x < 16 && y >= 0 && y < 16) cells[y * 16 + x] = c; } });
    draw();
  }
  grid.addEventListener('pointerdown', e => { try { grid.setPointerCapture(e.pointerId); } catch {} undo.push(cells.slice()); if (undo.length > 40) undo.shift(); lastc = -1; down = false; put(e); down = true; buzz(5); e.preventDefault(); }); grid.addEventListener('pointermove', e => { if (down && !(tool in STEMPEL)) put(e); }); for (const n of ['pointerup', 'pointercancel']) grid.addEventListener(n, () => { down = false; });
  const tools = [['mal', 'Malen'], ['rauf', 'Höher'], ['runter', 'Tiefer'], ...Object.keys(STEMPEL).map(k => [k, k])].map(([k, t]) => h('button', { 'data-t': k, 'aria-pressed': 'false', style: { minWidth: '72px' }, onclick: () => { tool = k; mark(); } }, t));
  const farben = PAL.map(([t, c], i) => h('button', { 'aria-label': t, title: t, style: { background: i === 13 ? 'repeating-linear-gradient(#6b6b6b 0 6px,#edf171 6px 10px)' : c, minWidth: 0, minHeight: '40px', padding: 0, flex: '1 1 11%' }, onclick: () => { col = i; tool = 'mal'; mark(); } }));
  const hv = h('output', {}, '5'), hr = h('input', { type: 'range', min: 0, max: 15, value: 5, 'aria-label': 'Höhe', style: { padding: 0, accentColor: 'var(--auge)' }, oninput: () => { hoch = +hr.value; hv.textContent = hoch; tool = 'mal'; mark(); } }), cn = h('span', {}, '');
  const mark = () => { for (const b of tools) { const a = b.dataset.t === tool; b.setAttribute('aria-pressed', a); b.style.background = a ? 'var(--auge)' : ''; b.style.color = a ? '#1b1c10' : ''; } farben.forEach((b, i) => { b.style.outline = i === col ? '3px solid var(--mond)' : ''; }); cn.textContent = PAL[col][0]; };
  const name = h('input', { maxlength: 12, placeholder: 'Name, höchstens 12 Zeichen', 'aria-label': 'Name der Parzelle', autocomplete: 'off', autocapitalize: 'characters' }), titel = h('h2', {}, '');
  const send = h('button', { class: 'haupt', onclick: async () => {
    if (!name.value.trim()) { hint('Erst ein Name, dann ein Grundbucheintrag.', true); name.focus(); return; } send.disabled = true; hint('Die Brieftaube fliegt …');
    try { await api.upload('plot', Uint8Array.from([sel.x, sel.y, ...cells]), { name: name.value.trim() }); own.set(sel.y << 8 | sel.x, 1); buzz(60); show(false); drawMap(); hint(`${name.value.trim()} steht! Auf dem C64 bringt FEUER euch hin.`); } catch (e) { hint(e.message || 'Das hat nicht geklappt.', true); } send.disabled = false;
  } }, 'Abschicken');
  const bau = h('div', { class: 'spalte', style: { display: 'none' } }, titel, iso, h('div', { class: 'reihe', style: { gap: '6px' } }, tools), h('div', { style: { display: 'grid', gridTemplateColumns: 'auto 1fr 2ch', gap: '10px', alignItems: 'center' } }, 'Höhe', hr, hv), h('div', { class: 'reihe', style: { gap: '6px' } }, farben), h('p', {}, 'Farbe: ', cn), grid,
    h('div', { class: 'reihe' }, h('button', { onclick: () => { const u = undo.pop(); if (u) { cells = u; draw(); } } }, 'Zurück'), h('button', { onclick: () => { undo.push(cells.slice()); cells.fill(0); draw(); } }, 'Alles weg'), h('button', { onclick: () => { show(false); hint('Tippe auf die Karte und such dir eine Parzelle.'); } }, 'Zur Karte')), name, send);
  function show(b) { karte.style.display = b ? 'none' : ''; bau.style.display = b ? '' : 'none'; window.scrollTo(0, 0); if (!b) drawMap(); }
  function open() { if (!sel) return; undo = []; cells = info && info.cells ? Uint8Array.from(info.cells) : new Uint8Array(256); name.value = info ? info.name : ''; titel.textContent = `Parzelle ${sel.x}.${sel.y}`; hint('Fingerspitze genügt: malen, stapeln, stempeln.'); mark(); show(true); draw(); }
  el.append(say, karte, bau); mark(); drawMap(); api.send(30);
  return {
    onEvent(k, d) {
      if (k === 31) { own = new Map(d.alle); fest = new Set(d.fest); drawMap(); if (!sel) { sel = { x: 131, y: 76 }; pick(131, 76); } }
      if (k === 33 && sel && d.k === (sel.y << 8 | sel.x)) { if (d.mein) { info = d; go.disabled = false; go.textContent = 'Weiterbauen'; hint(`${d.name} gehört dir.`); } else hint(d.name ? `${d.name}: schon vergeben.` : 'Schon vergeben.'); }
      if (k === 34) { for (const q of d) if (!own.has(q)) own.set(q, 0); drawMap(); }
    }, destroy() { alive = false; },
  };
}
