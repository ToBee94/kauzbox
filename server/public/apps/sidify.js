import { h, C64, buzz, audioButton } from '/kauz.js';
const N = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'H'], KL = ['Klassik', 'Orgel', 'Chip', 'Nebel'], DR = ['', 'Bum', 'Zack', 'Tss'];
const ST = [['Melodie', 1, 7], ['Akkord oben', 2, 13], ['Akkord Mitte', 4, 3], ['Akkord unten', 3, 5], ['Bass', 0, 10], ['Trommel', 5, 1]];
export default function mount(el, api) {
  const css = h('style', {}, `.sd-spur{display:grid;grid-template-columns:7.2em 3.2em 1fr;align-items:center;gap:8px;font-size:.95rem;height:30px}.sd-spur b{font:600 1rem var(--mono)}.sd-spur i{display:block;height:12px;border-radius:3px;width:0;transition:width .15s linear}
.sd-ab{display:grid;grid-template-columns:1fr 1fr;gap:4px;background:var(--ast);border-radius:12px;padding:4px}.sd-ab button{background:none;min-height:56px;font-size:1.1rem}.sd-ab button.an{background:var(--auge);color:#1b1c10;filter:none}.sd-wert{flex:0 0 4.2em!important;min-width:0!important;text-align:center;align-self:center;font:600 1.1rem var(--mono)}`);
  const status = h('div', { class: 'meldung', role: 'status' }, 'Such ein Lied aus. Dein C64 hört es sich an und spielt es mit zwei SIDs nach.');
  const cmd = n => { api.send(10, [n]); buzz(10); }, btn = (t, n) => h('button', { onclick: () => cmd(n) }, t);
  let name = '', busy = false, st = null;
  const up = audioButton('Lied vom Handy nehmen', { rate: 8000, max: 60, onstate: t => { status.textContent = t; } }, async (pcm, rate, sek) => {
    if (busy) return; if (sek < 2) { status.textContent = 'Das ist zu kurz, nimm mindestens zwei Sekunden.'; return; }
    busy = true; status.textContent = `${Math.round(sek)} Sekunden gehen zum C64 …`;
    try { await api.upload('song', pcm, { titel: name || 'DEIN SONG' }); status.textContent = 'Angekommen. Der C64 lädt es jetzt in seinen Speicher.'; } catch (e) { status.textContent = e.message || 'Das hat nicht geklappt.'; }
    busy = false;
  });
  const inp = up.querySelector('input'); inp.addEventListener('change', () => { name = inp.files[0] ? inp.files[0].name : ''; }, true);
  const orig = h('button', { onclick: () => st && st[0] === 0 && cmd(1) }, 'Original'), sid = h('button', { onclick: () => st && st[0] === 1 && cmd(1) }, '2 × SID');
  const klang = h('button', { onclick: () => cmd(2) }, 'Klang'), ton = h('span', { class: 'sd-wert' }, '±0'), song = h('button', { onclick: () => cmd(7) }, 'Demo / Lied'), loop = btn('Endlos', 6), pause = btn('Pause', 8);
  const spur = ST.map(([t, , c]) => { const n = h('b', { style: { color: C64[c] } }, '–'), b = h('i', { style: { background: C64[c] } }); return { n, b, el: h('div', { class: 'sd-spur' }, h('span', {}, t), n, h('div', {}, b)) }; });
  el.append(css, up, status, h('div', { class: 'sd-ab' }, orig, sid), h('div', {}, spur.map(s => s.el)),
    h('div', { class: 'reihe' }, klang, song), h('div', { class: 'reihe' }, btn('Tiefer', 4), ton, btn('Höher', 3)), h('div', { class: 'reihe' }, btn('Von vorn', 5), loop, pause));
  let lad = 0;
  return { onEvent(k, d) {
    if (k !== 1 || !d || d.length < 21) return; st = d;
    orig.classList.toggle('an', d[0] === 1); sid.classList.toggle('an', d[0] === 0); klang.textContent = 'Klang: ' + (KL[d[1]] || '?');
    const t = d[2] - 12; ton.textContent = t > 0 ? '+' + t : t < 0 ? '−' + -t : '±0'; loop.classList.toggle('an', !!d[3]); pause.textContent = d[4] ? 'Pause' : 'Weiter'; song.disabled = !d[20]; song.textContent = d[21] === 1 ? 'Zum Lied' : 'Zur Demo';
    ST.forEach(([, i], j) => { const v = d[7 + i], l = d[13 + i]; spur[j].n.textContent = i === 5 ? (l ? DR[v] || '–' : '–') : v ? N[(v + t + 120) % 12] + (Math.floor((v + t) / 12) - 1) : '–'; spur[j].b.style.width = (i !== 5 && !v ? 0 : l / 15 * 100) + '%'; });
    if (d[19]) lad = 1; else if (lad) { lad = 0; status.textContent = 'Dein Lied läuft. Oben umschalten: Original gegen SID.'; }
  }, destroy() {} };
}
