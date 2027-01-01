import { h, C64, buzz } from '/kauz.js';
const N = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'H'], KL = ['Klassik', 'Orgel', 'Chip', 'Nebel'], DR = ['', 'Bum', 'Zack', 'Tss'];
const ST = [['Melodie', 1, 7], ['Akkord oben', 2, 13], ['Akkord Mitte', 4, 3], ['Akkord unten', 3, 5], ['Bass', 0, 10], ['Trommel', 5, 1]];
export default function mount(el, api) {
  const css = h('style', {}, `.sd-spur{display:grid;grid-template-columns:7.2em 3.2em 1fr;align-items:center;gap:8px;font-size:.95rem;height:30px}.sd-spur b{font:600 1rem var(--mono)}.sd-spur i{display:block;height:12px;border-radius:3px;width:0;transition:width .15s linear}
.sd-ab{display:grid;grid-template-columns:repeat(3,1fr);gap:4px;background:var(--ast);border-radius:12px;padding:4px}.sd-ab button{background:none;min-height:56px;font-size:1rem;padding:4px;min-width:0}.sd-ab button:disabled{opacity:.4}.sd-ab button.an{background:var(--auge);color:#1b1c10;filter:none}.sd-wert{flex:0 0 4.2em!important;min-width:0!important;text-align:center;align-self:center;font:600 1.1rem var(--mono)}`);
  const status = h('div', { class: 'meldung', role: 'status' }, 'Such ein Lied aus. Dein Handy schreibt die Noten auf, dein C64 spielt sie auf zwei SIDs.');
  const cmd = n => { api.send(10, [n]); buzz(10); }, btn = (t, n) => h('button', { onclick: () => cmd(n) }, t);
  let busy = false, st = null, lauf = 0;
  const up = h('label', { class: 'knopf haupt' }, 'Lied vom Handy nehmen', h('input', { type: 'file', accept: 'audio/*,.wav,.mp3,.m4a,.ogg', hidden: true, onchange: e => { const f = e.target.files[0]; e.target.value = ''; if (f) nimm(f); } }));
  async function nimm(f) {
    if (busy) return; busy = true; const nr = ++lauf, say = t => { status.textContent = t; };
    try {
      say('Das Handy liest das Lied …'); const [L, R] = await laden(await f.arrayBuffer()); if (L.length < 32000) throw Error('Das ist zu kurz, nimm mindestens zwei Sekunden.');
      const id = Date.now().toString(36) + nr, meta = { titel: f.name || 'DEIN SONG', nr: id }, lied = pcm8(L, R); let r = null;
      try { r = await hoeren(L, R, p => say(`Das Handy schreibt die Noten auf … ${Math.round(p * 100)} %`)); } catch (e) { console.warn(e); }
      if (!r) { say('Das Lied geht zum C64, er hört es sich selbst an …'); await api.upload('song', lied, { titel: meta.titel }); say('Angekommen. Der C64 lädt es jetzt in seinen Speicher.'); }
      else {
        say('Die Noten gehen zum C64 …'); await api.upload('noten', r.bytes, meta); say(`${Math.round(r.bpm)} Schläge je Minute, ${N[r.key[1]]}-${r.key[2] ? 'Moll' : 'Dur'}. Gleich geht es los. Gesang und Original kommen nach.`);
        await api.upload('gesang', r.gesang, meta); await api.upload('song', lied, meta);
      }
    } catch (e) { say(e.message && !/decode|Unable/i.test(e.message) ? e.message : 'Diese Datei kann das Handy nicht lesen.'); }
    busy = false;
  }
  const ART = [['2 × SID', 0], ['SID + Gesang', 2], ['Original', 1]].map(([t, m]) => [h('button', { onclick: () => cmd(10 + m) }, t), m]);
  const klang = h('button', { onclick: () => cmd(2) }, 'Klang'), ton = h('span', { class: 'sd-wert' }, '±0'), song = h('button', { onclick: () => cmd(7) }, 'Demo / Lied'), loop = btn('Endlos', 6), pause = btn('Pause', 8), sids = btn('Zwei SIDs', 9);
  const spur = ST.map(([t, , c]) => { const n = h('b', { style: { color: C64[c] } }, '–'), b = h('i', { style: { background: C64[c] } }); return { n, b, el: h('div', { class: 'sd-spur' }, h('span', {}, t), n, h('div', {}, b)) }; });
  el.append(css, up, status, h('div', { class: 'sd-ab' }, ART.map(a => a[0])), h('div', {}, spur.map(s => s.el)),
    h('div', { class: 'reihe' }, klang, song), h('div', { class: 'reihe' }, btn('Tiefer', 4), ton, btn('Höher', 3)), h('div', { class: 'reihe' }, sids), h('div', { class: 'reihe' }, btn('Von vorn', 5), loop, pause));
  let lad = '1/2';
  return { onEvent(k, d) {
    if (k !== 1 || !d || d.length < 21) return; st = d;
    ART.forEach(([b, m]) => { b.classList.toggle('an', d[0] === m); b.disabled = m > 0 && d.length > 23 && !(d[23] >> m & 1); }); if (d.length > 22) sids.textContent = d[22] === 1 ? 'Ein SID' : 'Zwei SIDs'; klang.textContent = 'Klang: ' + (KL[d[1]] || '?');
    const t = d[2] - 12; ton.textContent = t > 0 ? '+' + t : t < 0 ? '−' + -t : '±0'; loop.classList.toggle('an', !!d[3]); pause.textContent = d[4] ? 'Pause' : 'Weiter'; song.disabled = !d[20]; song.textContent = d[21] === 1 ? 'Zum Lied' : 'Zur Demo';
    ST.forEach(([, i], j) => { const v = d[7 + i], l = d[13 + i]; spur[j].n.textContent = i === 5 ? (l ? DR[v] || '–' : '–') : v ? N[(v + t + 120) % 12] + (Math.floor((v + t) / 12) - 1) : '–'; spur[j].b.style.width = (i !== 5 && !v ? 0 : l / 15 * 100) + '%'; });
    const z = d[21] + '/' + d[23]; if (z !== lad) { lad = z; if (d[21] !== 1) status.textContent = d[23] & 2 ? 'Dein Lied läuft. Hier umschalten: SID, SID mit Gesang, Original.' : 'Dein Lied läuft. Gesang und Original kommen noch.'; }
  }, destroy() {} };
}
// Hoechstens 60 Sekunden, stereo, 16 kHz: so braucht es die Analyse
async function laden(ab) {
  const AC = window.AudioContext || window.webkitAudioContext, OC = window.OfflineAudioContext || window.webkitOfflineAudioContext, ac = new AC(), src = await ac.decodeAudioData(ab); ac.close();
  const n = Math.floor(Math.min(60, src.duration) * 16000), oc = new OC(2, Math.max(1, Math.ceil(n * 44100 / 16000)), 44100), s = oc.createBufferSource(); s.buffer = src; let k = s; for (const q of [.54, 1.31]) { const f = oc.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = 7200; f.Q.value = 20 * Math.log10(q); k.connect(f); k = f; } k.connect(oc.destination); s.start();
  const b = await oc.startRendering(), q = 44100 / 16000; return [0, 1].map(c => { const d = b.getChannelData(c), o = new Float32Array(n); for (let i = 0; i < n; i++) { const p = i * q, j = p | 0, x = d[j] || 0; o[i] = x + ((d[j + 1] || x) - x) * (p - j); } return o; });
}
// 8 kHz, 8 Bit, mono: das Original fuer den Vergleich
function pcm8(L, R) {
  const n = L.length >> 1, y = new Float32Array(n), K = [-.032, 0, .284, .496, .284, 0, -.032]; let pk = .001; for (let i = 0; i < n; i++) { let s = 0; for (let k = 0; k < 7; k++) { const j = 2 * i + k - 3; s += K[k] * ((L[j] || 0) + (R[j] || 0)); } y[i] = s; pk = Math.max(pk, Math.abs(s)); }
  return Uint8Array.from(y, v => Math.max(0, Math.min(255, Math.round(128 + 123 * v / pk))));
}
function hoeren(L, R, melde) {                                              // im Hintergrund rechnen; wo es keine Modul-Worker gibt, direkt
  const direkt = async () => { const m = await import('/apps/sidify-noten.js'); await new Promise(r => setTimeout(r, 60)); return m.alles(L, R, melde); };
  return new Promise((ok, no) => {
    let w, da = false; try { w = new Worker('/apps/sidify-noten.js', { type: 'module' }); } catch { return direkt().then(ok, no); }
    w.onmessage = e => { const d = e.data; da = true; if (d.p !== undefined) return melde(d.p); w.terminate(); d.fehler ? no(Error(d.fehler)) : ok(d); };
    w.onerror = () => { w.terminate(); if (!da) direkt().then(ok, no); else no(Error('Analyse abgebrochen')); };
    w.postMessage([L, R]);
  });
}
