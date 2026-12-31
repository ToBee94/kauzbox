import { h, buzz, audioButton, recorder } from '/kauz.js';
const N = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'H'], TXT = ['Vokale', 'KAUZBAU', 'Lied', 'Stimme'], ART = ['Original', 'Gestimmt', 'Roboter', 'Klavier'], ZW = ['keine', 'Terz', 'Quinte', 'Oktave', 'Chor'], VIB = ['aus', 'sanft', 'Oper'];
const AK = [['C', 0, 0], ['Dm', 2, 1], ['Em', 4, 1], ['F', 5, 0], ['G', 7, 0], ['Am', 9, 1], ['G7', 7, 2], ['C4', 0, 3]];
export default function mount(el, api) {
  const css = h('style', {}, `.th-ak{display:grid;grid-template-columns:repeat(4,1fr);gap:8px}.th-ak button{min-height:64px;font:600 1.3rem var(--mono)}.th-ak button.an{background:var(--auge);color:#1b1c10}.th-duo{display:grid;grid-template-columns:1fr 1fr;gap:8px;text-align:center}.th-duo div{background:var(--ast);border-radius:12px;padding:8px}.th-duo b{display:block;font:600 1.6rem var(--mono);color:var(--auge)}.th-wert{flex:0 0 4.4em!important;min-width:0!important;text-align:center;align-self:center;font:600 1.05rem var(--mono)}`);
  const status = h('div', { class: 'meldung', role: 'status' }, 'Sprich oder sing einen Satz. Zwei Eulen singen ihn zweistimmig nach.');
  const cmd = n => { api.send(11, [n]); buzz(10); }, btn = (t, n) => h('button', { onclick: () => cmd(n) }, t), sag = t => { status.textContent = t; };
  let busy = false, st = null, lauscht = 0;
  const weg = async (pcm, rate, sek) => {
    if (busy) return; if (pcm.length < 3200) return sag('Das war zu kurz. Mindestens eine halbe Sekunde, bitte.');
    busy = true; sag(`${sek.toFixed(1).replace('.', ',')} Sekunden Stimme gehen zum C64 …`);
    try { await api.upload('voice', pcm, { name: 'VON ' + (api.me && api.me.name || 'DIR') }); lauscht = 1; sag('Angekommen. Die Eulen hören zu, das dauert so lange wie die Aufnahme.'); } catch (e) { sag(e.message || 'Das hat nicht geklappt.'); }
    busy = false;
  };
  const rec = recorder('Stimme aufnehmen', { rate: 8000, max: 10, onstate: sag }, weg), datei = audioButton(rec ? 'Audiodatei nehmen' : 'Stimme aufnehmen', { rate: 8000, max: 12, record: !rec, onstate: sag }, weg);
  if (rec) datei.classList.remove('haupt');
  const ak = AK.map(([t, r, m]) => h('button', { 'aria-label': 'Akkord ' + t, onclick: () => { const an = st && st[7] === r && st[8] === m; api.send(10, an ? [255, 0] : [r, m]); buzz(12); } }, t));
  const n1 = h('b', {}, '–'), n2 = h('b', {}, '–'), text = btn('Text', 1), art = btn('Art', 2), zw = btn('Zweite Stimme', 3), vib = btn('Vibrato', 4), sing = btn('Singen', 5), ton = h('span', { class: 'th-wert' }, '±0'), tempo = h('span', { class: 'th-wert' }, '100 %');
  el.append(css, ...(rec ? [rec, datei] : [datei]), status, h('div', { class: 'th-duo' }, h('div', {}, 'Herr Kauz', n1), h('div', {}, 'Frau Eule', n2)),
    h('div', { class: 'th-ak' }, ak), h('div', { class: 'reihe' }, text, sing), h('div', { class: 'reihe' }, art, zw), h('div', { class: 'reihe' }, btn('Tiefer', 7), ton, btn('Höher', 6)), h('div', { class: 'reihe' }, btn('Langsamer', 8), tempo, btn('Schneller', 9)), vib);
  const nn = v => v ? N[v % 12] + (Math.floor(v / 12) - 1) : '–';
  return { onEvent(k, d) {
    if (k !== 1 || !d || d.length < 13) return; st = d;
    text.textContent = 'Text: ' + (TXT[d[0]] || '?'); art.textContent = 'Art: ' + (ART[d[1]] || '?'); zw.textContent = 'Dazu: ' + (ZW[d[2]] || '?'); vib.textContent = 'Vibrato: ' + (VIB[d[3]] || '?'); sing.textContent = d[4] ? 'Ruhe' : 'Singen';
    n1.textContent = nn(d[5]); n2.textContent = d[2] ? nn(d[6]) : '–'; AK.forEach(([, r, m], i) => ak[i].classList.toggle('an', d[7] === r && d[8] === m));
    tempo.textContent = [50, 75, 100, 125, 150][d[11]] + ' %'; const t = d[12] - 12; ton.textContent = t > 0 ? '+' + t : t < 0 ? '−' + -t : '±0';
    if (lauscht && d[0] === 3 && d[4]) { lauscht = 0; sag('Sie singen deinen Satz. Die Akkorde unten geben die Töne vor.'); }
  }, destroy() {} };
}
