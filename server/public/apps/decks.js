// Handy-Seite von TWO DECKS: die ersten beiden Handys bedienen je ein Deck, alle wuenschen sich Lieder und laden SID-Dateien hoch
import { h, C64, buzz } from '/kauz.js';
const MELD = ['', 'Das ist keine brauchbare SID-Datei.', 'RSID braucht einen ganzen C64.', 'Nur für NTSC. Hier läuft PAL.', 'Das Lied will zwei SIDs.', 'Das Lied spielt nur auf eigene Faust.', 'Mehrfachtempo: zu schnell für die Nadel.', 'Läuft nicht mit 50 Hertz.', 'Gesampelte Klänge kann die Platte nicht.', 'Das Lied ist abgestürzt.'];
const s8 = v => v > 127 ? v - 256 : v;
export default function mount(el, api) {
  let S = null, alive = true, liste = [], wunsch = -1, tab = 'regal', w = 0, hand = null, vel = 0, sendT = 0, letzt = 0, lockT = {}, gewechselt = false;
  const say = h('div', { class: 'meldung', role: 'status' }, 'Willkommen am Pult.'), hint = (t, bad) => { say.textContent = t; say.classList.toggle('fehler', !!bad); }, op = (o, v = 0) => api.send(21, [o, v & 255]);
  // ---- Deck
  const cv = h('canvas', { width: 560, height: 560, 'aria-label': 'Platte, zum Scratchen drehen', style: { width: 'min(100%,34dvh)', aspectRatio: '1', margin: '0 auto', display: 'block', touchAction: 'none' } }), g = cv.getContext('2d');
  const winkel = e => { const r = cv.getBoundingClientRect(); return Math.atan2(e.clientY - r.top - r.height / 2, e.clientX - r.left - r.width / 2); };
  cv.addEventListener('pointerdown', e => { e.preventDefault(); cv.setPointerCapture(e.pointerId); hand = { a: winkel(e), t: performance.now(), d: 0 }; vel = 0; op(9, 0); buzz(10); });
  cv.addEventListener('pointermove', e => { if (!hand) return; const a = winkel(e); let d = a - hand.a; if (d > Math.PI) d -= 2 * Math.PI; if (d < -Math.PI) d += 2 * Math.PI; hand.a = a; hand.d += d; w += d; });
  const los = () => { if (!hand) return; hand = null; op(10); }; cv.addEventListener('pointerup', los); cv.addEventListener('pointercancel', los);
  const iv = setInterval(() => { if (!hand) return; const n = performance.now(), dt = Math.max(5, n - hand.t) / 1000; vel = Math.max(-96, Math.min(96, Math.round(hand.d / dt / 3.49 * 32))); hand.d = 0; hand.t = n; op(9, vel); }, 40);     // 33 1/3 U/min = 3,49 rad/s
  const kn = (t, f, st = {}) => h('button', { onclick: () => { buzz(10); f(); }, style: { minWidth: 0, padding: '.8em .3em', ...st } }, t);
  const bPlay = kn('Start', () => op(0)), bCue = kn('Cue', () => op(1)), bSync = kn('Sync', () => op(2)), bLoop = [1, 2, 4, 8].map(n => kn('↻ ' + n, () => op(3, n))), bSt = [0, 1, 2].map(n => kn('Stimme ' + (n + 1), () => op(4, n))), bBass = kn('Bass tauschen', () => op(11)), bNeu = kn('Nächstes Lied', () => op(13));
  const regler = (name, o, lo, hi, key) => { const i = h('input', { type: 'range', min: lo, max: hi, value: 0, 'aria-label': name, style: { padding: 0, border: 0, accentColor: 'var(--slot)', background: 'none', height: '34px' } }), v = h('b', { style: { width: '3.2em', textAlign: 'right', fontVariantNumeric: 'tabular-nums' } }, '0'); let t = 0; const raus = () => { t = 0; op(o, +i.value); };
    i.addEventListener('input', () => { lockT[key] = Date.now() + 700; v.textContent = key === 'x' ? '' : i.value; if (!t) t = setTimeout(raus, 50); }); i.addEventListener('dblclick', () => { i.value = key === 'x' ? 16 : 0; raus(); });
    return { set(x) { if ((lockT[key] || 0) > Date.now()) return; i.value = x; v.textContent = key === 'x' ? '' : x; }, el: h('label', { style: { display: 'flex', alignItems: 'center', gap: '10px', fontSize: '.92rem' } }, h('span', { style: { width: '4.2em', whiteSpace: 'nowrap', color: 'var(--nebel)' } }, name), i, v) }; };
  const rF = regler('Filter', 7, -32, 32, 'f'), rT = regler('Tempo', 5, -64, 64, 't'), rP = regler('Ton', 6, -12, 12, 'p'), rX = regler('A ↔ B', 8, 0, 32, 'x'), kopf = h('div', { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', gap: '10px' } }), deck = h('div', { class: 'spalte' }, kopf, cv, h('div', { class: 'reihe' }, bPlay, bCue, bSync), h('div', { class: 'reihe' }, bLoop), h('div', { class: 'reihe' }, bSt), rX.el, rF.el, rT.el, rP.el, h('div', { class: 'reihe' }, bBass, bNeu));
  // ---- Regal
  const li = h('div', { class: 'spalte', role: 'list' }), file = h('input', { type: 'file', accept: '.sid,audio/prs.sid', hidden: true });
  file.addEventListener('change', async () => { const f = file.files[0]; file.value = ''; if (!f) return; if (f.size > 65535) return hint('Die Datei ist zu groß (höchstens 64 KB).', true); hint('Wird ins Regal gestellt …'); try { await api.upload('sid', new Uint8Array(await f.arrayBuffer())); hint('„' + f.name.replace(/\.sid$/i, '') + '“ steht im Regal.'); buzz(40); } catch (e) { hint(e.message || 'Das hat nicht geklappt.', true); } });
  const regal = h('div', { class: 'spalte' }, h('p', {}, 'Tippe an, was als Nächstes laufen soll. Die meisten Stimmen gewinnen.'), li, h('label', { class: 'knopf haupt' }, 'Eigene .sid hochladen', file), h('p', { style: { fontSize: '.85rem' } }, 'PSID für PAL mit einem SID, höchstens 64 KB. Die Datei bleibt nur, solange dieser Raum besteht.'));
  const zeigListe = () => li.replaceChildren(...liste.map(e => h('button', { role: 'listitem', style: { justifyContent: 'space-between', textAlign: 'left', ...(e.i === wunsch ? { background: 'var(--slot)', color: '#14150c' } : {}) }, onclick: () => { wunsch = e.i; api.send(20, [e.i]); buzz(12); zeigListe(); hint('Gewünscht: ' + e.name); } }, h('span', { style: { overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' } }, e.name), h('span', { style: { fontWeight: 400, opacity: .75, fontSize: '.85rem', flex: 'none' } }, e.von || 'Kauzbau'))));
  const tD = h('button', { onclick: () => zeig('deck') }, 'Deck'), tR = h('button', { onclick: () => zeig('regal') }, 'Plattenregal'), tabs = h('div', { class: 'reihe', style: { display: 'none' } }, tD, tR), platz = h('div', {});
  function zeig(t) { tab = t; platz.replaceChildren(t === 'deck' ? deck : regal); for (const [b, k] of [[tD, 'deck'], [tR, 'regal']]) { b.style.background = k === t ? 'var(--slot)' : ''; b.style.color = k === t ? '#14150c' : ''; } }
  el.append(tabs, say, platz); zeig('regal'); api.send(41);
  const an = (b, x) => { b.style.background = x ? 'var(--slot)' : ''; b.style.color = x ? '#14150c' : ''; };
  function stand(d) {
    S = { deck: d[0], play: d[1], st: d[2], lied: d[3], bpm: (d[4] | d[5] << 8) / 10, ph: d[6] | d[7] << 8, P: d[8] | d[9] << 8, mute: d[10], loop: d[11], sync: d[12], x: d[13], f: s8(d[14]), t: s8(d[15]), p: s8(d[16]), pos: d[17] | d[18] << 8, vu: d[20], z: performance.now() };
    if (!gewechselt) { gewechselt = true; tabs.style.display = ''; zeig('deck'); hint('Du hast Deck ' + 'AB'[S.deck] + '. Dreh an der Platte.'); }
    const e = liste.find(q => q.i === S.lied); kopf.replaceChildren(h('h2', { style: { overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' } }, 'AB'[S.deck] + '  ' + (S.st ? S.st === 4 ? 'Abgelehnt' : e ? e.name : '…' : 'Leer')), h('b', { style: { fontFamily: 'var(--mono)', color: 'var(--slot)', whiteSpace: 'nowrap' } }, S.bpm ? (S.bpm * (1 + S.t / 256)).toFixed(1).replace('.', ',') + ' BPM' : '– BPM'));
    bPlay.textContent = S.play ? 'Stopp' : 'Start'; an(bPlay, S.play); an(bSync, S.sync); bLoop.forEach((b, i) => an(b, S.loop === 1 << i)); bSt.forEach((b, i) => { b.style.opacity = S.mute >> i & 1 ? .4 : 1; b.setAttribute('aria-pressed', String(!(S.mute >> i & 1))); }); rX.set(S.x); rF.set(S.f); rT.set(S.t); rP.set(S.p);
  }
  function bild(t) {
    if (!alive) return; requestAnimationFrame(bild); const dt = Math.min(.1, (t - letzt) / 1000); letzt = t; if (tab !== 'deck') return; if (!hand && S && S.play) w += 3.49 * dt * (1 + S.t / 256);
    const farbe = S && S.deck ? C64[3] : C64[7]; g.setTransform(1, 0, 0, 1, 280, 280); g.clearRect(-280, -280, 560, 560); g.fillStyle = '#050609'; g.beginPath(); g.arc(0, 0, 276, 0, 7); g.fill(); g.lineWidth = 2;
    for (let r = 122; r < 262; r += 9) { g.strokeStyle = r % 27 < 9 ? '#2c3040' : '#1a1d28'; g.beginPath(); g.arc(0, 0, r, 0, 7); g.stroke(); }
    for (const q of [-.65, 2.49]) { g.fillStyle = 'rgba(200,205,230,.10)'; g.beginPath(); g.moveTo(0, 0); g.arc(0, 0, 268, q - .16, q + .16); g.fill(); }
    if (S && S.vu && S.play) { g.strokeStyle = farbe; g.globalAlpha = .25 + S.vu / 180; g.lineWidth = 4; g.beginPath(); g.arc(0, 0, 118 + S.vu / 9, 0, 7); g.stroke(); g.globalAlpha = 1; }
    g.rotate(w); g.fillStyle = '#5a5f74'; for (let i = 0; i < 24; i++) { g.rotate(Math.PI / 12); g.fillRect(-6, -272, 12, 6); } g.fillStyle = farbe; g.fillRect(-3, -262, 6, 22); g.beginPath(); g.arc(0, 0, 108, 0, 7); g.fill();
    for (const x of [-42, 42]) { g.fillStyle = '#0b0c12'; g.beginPath(); g.arc(x, -14, 35, 0, 7); g.fill(); g.fillStyle = farbe; g.beginPath(); g.arc(x, -14, 14, 0, 7); g.fill(); } g.fillStyle = '#0b0c12'; g.beginPath(); g.moveTo(-13, 20); g.lineTo(13, 20); g.lineTo(0, 48); g.fill(); g.beginPath(); g.arc(0, 0, 6, 0, 7); g.fill();
  } requestAnimationFrame(bild);
  return {
    onEvent(k, d) { if (k === 40 && Array.isArray(d)) { liste = d; if (!liste.some(e => e.i === wunsch)) wunsch = -1; zeigListe(); } if (k === 1 && d.length >= 21) stand(d); if (k === 2 && d.length >= 2) { const e = liste.find(q => q.i === d[0]); hint((e ? e.name + ': ' : '') + (MELD[d[1]] || 'Abgelehnt.'), true); } },
    destroy() { alive = false; clearInterval(iv); if (hand) op(10); },
  };
}
