// SIXTEEN IDIOTS: Selfie -> 20 x 40 Punkte in 4 Stufen, danach Steuerkreuz. Das Foto selbst verlässt das Handy nie.
import { h, gamepad, photoButton, C64, buzz } from '/kauz.js';
const RAMP = [[8, 7], [5, 13], [2, 10], [6, 14], [14, 3], [9, 5], [9, 8], [4, 10], [12, 15], [2, 8], [11, 15], [11, 12], [6, 3], [9, 10], [11, 14], [8, 15]];   // wie apps/idiots/gen.py
const W = 20, H = 40, SPIEL = ['Eisscholle', 'Bombe', 'Stühletanz'], TIPP = ['Schubs die anderen ins Wasser. Nicht reinfallen.', 'Hast du die Bombe? Berühr jemanden.', 'Musik aus? Renn auf einen Stuhl.'];
let gesicht = null;                                                                       // nur im Speicher dieser Seite
const oval = (x, y, r) => ((x - 9.5) * 2 / r) ** 2 + ((y - 19.5) / r) ** 2 <= 1;
export default function mount(el, api) {
  const slot = api.me.slot % 16, pal = [C64[0], C64[RAMP[slot][0]], C64[RAMP[slot][1]], C64[1]];
  let quelle = null, zoom = 1.15, hell = 0, mx = 0, my = 0, px = null, weg = false;
  function male(c, p) {
    const g = c.getContext('2d'); g.fillStyle = '#fff'; g.fillRect(0, 0, c.width, c.height); const sx = c.width / 24, sy = c.height / 44;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (oval(x, y, 20.2)) { g.fillStyle = pal[oval(x, y, 18.6) ? p[y * W + x] : 0]; g.fillRect(Math.floor((x + 2) * sx), Math.floor((y + 2) * sy), Math.ceil(sx), Math.ceil(sy)); }
  }
  function rechne() {                                                                     // Ausschnitt, Kontrast strecken, schärfen, Fehler verteilen
    const n = quelle.width, s = n / zoom, cx = n / 2 + mx * n, cy = n / 2 + my * n, a = h('canvas', { width: 80, height: 80 }), g = a.getContext('2d', { willReadFrequently: true });
    g.fillStyle = '#888'; g.fillRect(0, 0, 80, 80); g.imageSmoothingQuality = 'high'; g.drawImage(quelle, cx - s / 2, cy - s / 2, s, s, 0, 0, 80, 80);
    const d = g.getImageData(0, 0, 80, 80).data, L = new Float32Array(W * H);
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { let t = 0; for (let j = 0; j < 2; j++) for (let i = 0; i < 4; i++) { const o = ((y * 2 + j) * 80 + x * 4 + i) * 4; t += d[o] * .3 + d[o + 1] * .59 + d[o + 2] * .11; } L[y * W + x] = t / 8; }
    const v = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (oval(x, y, 18)) v.push(L[y * W + x]); v.sort((p, q) => p - q);
    const lo = v[v.length * .04 | 0], hi = Math.max(lo + 24, v[v.length * .95 | 0]), S = new Float32Array(W * H);
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { let t = 0, c = 0; for (let j = -2; j <= 2; j++) for (let i = -1; i <= 1; i++) { const yy = y + j, xx = x + i; if (yy >= 0 && yy < H && xx >= 0 && xx < W) { t += L[yy * W + xx]; c++; } } const k = L[y * W + x]; S[y * W + x] = ((k + (k - t / c) * .9) - lo) / (hi - lo) * 3 + hell; }
    px = new Uint8Array(W * H);
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const k = Math.max(0, Math.min(3, S[y * W + x])), q = Math.round(k), e = (k - q) * .75; px[y * W + x] = q; if (x + 1 < W) S[y * W + x + 1] += e * 7 / 16; if (y + 1 < H) { if (x) S[(y + 1) * W + x - 1] += e * 3 / 16; S[(y + 1) * W + x] += e * 5 / 16; if (x + 1 < W) S[(y + 1) * W + x + 1] += e / 16; } }
    male(gross, px);
  }
  const bytes = p => { const b = new Uint8Array(200); for (let c = 0; c < 5; c++) for (let y = 0; y < H; y++) for (let k = 0; k < 4; k++) b[c * H + y] |= p[y * W + c * 4 + k] << (6 - 2 * k); return b; };
  async function schicke(p) { await api.upload('face' + String(slot).padStart(2, '0'), bytes(p)); }

  // ---------------------------------------------------------------- Foto
  const gross = h('canvas', { width: 288, height: 264, style: { width: 'min(72vw,288px)', borderRadius: '10px', alignSelf: 'center', imageRendering: 'pixelated' }, 'aria-label': 'Vorschau in C64-Farben' });
  let zug = null; gross.addEventListener('pointerdown', e => { if (!quelle) return; gross.setPointerCapture(e.pointerId); zug = [e.clientX, e.clientY, mx, my]; });
  gross.addEventListener('pointermove', e => { if (!zug) return; const b = gross.getBoundingClientRect().width * zoom, k = x => Math.max(-.5, Math.min(.5, x)); mx = k(zug[2] - (e.clientX - zug[0]) / b); my = k(zug[3] - (e.clientY - zug[1]) / b); rechne(); }); for (const t of ['pointerup', 'pointercancel']) gross.addEventListener(t, () => { zug = null; });
  const regler = (t, a, b, s, w, f) => h('label', { class: 'reihe', style: { alignItems: 'center', color: 'var(--nebel)' } }, h('span', { style: { flex: '0 0 5.4em' } }, t), h('input', { type: 'range', min: a, max: b, step: s, value: w, style: { padding: 0 }, oninput: e => { f(+e.target.value); if (quelle) rechne(); } }));
  const melde = h('p', { role: 'status' }), hinweis = h('p', {}, 'Halte das Handy nah ans Gesicht. Schatten hilft, Lächeln auch.');
  const passt = h('button', { class: 'haupt', onclick: async () => { passt.disabled = true; melde.textContent = 'Wird übertragen …'; try { await schicke(px); gesicht = px; melde.textContent = ''; buzz(30); spiel(); } catch (e) { melde.textContent = e.message || 'Das hat nicht geklappt. Versuch es noch einmal.'; } passt.disabled = false; } }, 'Das bin ich');
  const rgl = h('div', { class: 'spalte' }, regler('Größe', .8, 3, .05, zoom, v => { zoom = v; }), regler('Helligkeit', -1.2, 1.2, .1, 0, v => { hell = v; }), passt);
  const foto = photoButton('Selfie machen', 240, c => { quelle = c; mx = my = 0; rechne(); gross.style.display = rgl.style.display = ''; hinweis.textContent = 'Schieb dein Gesicht ins Oval. So sieht es auf dem C64 aus.'; foto.firstChild.data = 'Neues Selfie'; foto.classList.remove('haupt'); });
  gross.style.display = rgl.style.display = 'none';
  const bild = h('div', { class: 'spalte', style: { flex: 1, justifyContent: 'center' } }, h('h2', {}, `${api.me.name}, zeig dein Gesicht`), hinweis, gross, rgl, foto,
    h('button', { onclick: () => spiel() }, 'Ohne Foto spielen'), melde, h('p', { style: { fontSize: '.85rem' } }, 'Dein Bild bleibt im Raum und wird gelöscht, wenn du gehst.'));

  // ---------------------------------------------------------------- Spiel
  const klein = h('canvas', { width: 72, height: 66, style: { width: '72px', flex: 'none', borderRadius: '10px' } }), zeile = h('strong', { style: { fontSize: '1.1rem' } }, 'Du bist dabei.'), sub = h('span', { style: { color: 'var(--nebel)' } }, 'Feuer startet das Spiel.');
  const karte = h('div', { class: 'meldung', style: { display: 'flex', gap: '14px', alignItems: 'center' } }, klein, h('div', { class: 'spalte', style: { gap: '2px', flex: 1 } }, zeile, sub));
  const pad = gamepad(api, { fire: 'ANLAUF' }), neu = h('button', { onclick: () => { api.joy(0); el.replaceChildren(bild); } }, 'Gesicht ändern'), ohne = h('button', { onclick: () => { gesicht = null; api.send(2); zeigeKlein(); } }, 'Bild löschen');
  function zeigeKlein() { klein.style.display = ohne.style.display = gesicht ? '' : 'none'; if (gesicht) male(klein, gesicht); }
  function spiel() { zeigeKlein(); el.replaceChildren(karte, pad, h('div', { class: 'reihe' }, neu, ohne)); }
  let bombe = false, stand = 0;
  if (gesicht) { spiel(); schicke(gesicht).catch(() => {}); } else el.replaceChildren(bild);
  return {
    onEvent(k, d) {
      if (k !== 1 || !d || d.length < 8 || weg) return; const [g, st, pkt, platz, b, runde, selfie, runden] = d;
      if (b && !bombe) buzz(200); bombe = !!b; karte.style.background = b ? 'var(--glut)' : ''; karte.style.color = b ? '#1d0f0c' : ''; sub.style.color = b ? '#1d0f0c' : 'var(--nebel)';
      if (st !== stand && (st === 2 || st === 3)) buzz([60, 40, 120]); stand = st;
      zeile.textContent = b ? 'Du hast die Bombe!' : st === 1 ? SPIEL[g] || '' : st === 4 ? 'Du sitzt. Bleib so.' : st === 0 ? 'Gleich bist du dabei.' : platz === 1 ? 'Gewonnen!' : `Raus auf Platz ${platz}.`;
      sub.textContent = b ? 'Schnell weg damit.' : `${st === 1 ? TIPP[g] || '' : 'Nächste Runde geht es weiter.'} ${pkt} Punkte, Runde ${Math.min(runde + 1, runden)} von ${runden}.`;
    },
    destroy() { weg = true; api.joy(0); }
  };
}
