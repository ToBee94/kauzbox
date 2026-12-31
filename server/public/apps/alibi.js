// ALIBI auf dem Handy: ein Notizbuch je Ermittler. Verdaechtige ansehen, Notiz machen, Stimme abgeben, ein geheimer Hinweis.
import { h, C64, buzz } from '/kauz.js';
import N from '/apps/alibi-namen.js';
const FARBE = [7, 13, 3, 1, 14, 5, 8, 15, 4, 7, 2, 13, 12, 1, 3, 14], WAFFE = { MESSER: 'einem Messer', HAMMER: 'einem Hammer', SEIL: 'einem Seil', GIFT: 'Gift', LEUCHTER: 'einem Leuchter', PISTOLE: 'einer Pistole' };
const CSS = `.al-akte{background:#f3ecd2;color:#231f14;border-radius:4px;padding:14px 16px;box-shadow:0 0 0 1px #cbbd8a inset}.al-akte h2{color:#8a2f24;letter-spacing:.02em}.al-akte p{color:#231f14}
.al-hin{border-left:4px solid var(--auge);padding:10px 14px;background:var(--ast);border-radius:0 10px 10px 0}.al-hin b{color:var(--auge)}
.al-liste{display:grid;gap:8px}.al-k{display:grid;grid-template-columns:40px 1fr auto;gap:2px 12px;align-items:center;text-align:left;width:100%;background:var(--ast);padding:10px 12px;border:2px solid transparent;border-radius:10px;font-weight:400}
.al-k strong{font-size:1.05rem}.al-k span{color:var(--nebel);font-size:.92rem;grid-column:2}.al-k.an{border-color:var(--auge);filter:none}.al-k.an em{background:var(--auge);color:#1b1c10}.al-k em{grid-column:3;grid-row:1/4;font:700 .85rem var(--mono);font-style:normal;padding:.5em .7em;border-radius:8px;background:var(--rinde);min-width:4.6em;text-align:center}
.al-k svg{grid-row:1/4;width:36px;height:60px}.al-n{display:flex;gap:6px}.al-n button{min-height:44px;padding:.5em .8em;font-size:.88rem;flex:1}.al-n button.an{background:var(--moos);color:#0b0c12;filter:none}`;
const klein = s => s.toLowerCase().replace(/(^|[ -])([a-zäöü])/g, (_, a, b) => a + b.toUpperCase()), zeit = (a, b) => `${String(a).padStart(2, '0')}:${String(b).padStart(2, '0')}`;
export default function mount(el, api) {
  let stage = 0, fall = null, sus = [], hin = null, votes = new Array(16).fill(255), res = null, meine = 255, note = {};
  const st = h('style', {}, CSS), box = h('div', { class: 'spalte' }); el.append(st, box);
  const name = p => klein(N.leute[p] || '?'), beruf = (p, j) => klein((N.berufe[j] || ['', ''])[p & 1]), ort = o => klein(N.orte[o] || '?');
  function figur(p) { const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); s.setAttribute('viewBox', '0 0 12 21'); s.setAttribute('aria-hidden', 'true'); const r = (x, y, w, H, c) => { const e = document.createElementNS(s.namespaceURI, 'rect'); for (const [k, v] of Object.entries({ x, y, width: w, height: H, fill: c })) e.setAttribute(k, v); s.append(e); }, f = C64[FARBE[p & 15]], d = '#6b6b6b', q = C64[10], w = p & 1;
    r(4, 1, 4, 5, q); r(3, 0, 5, 2, d); r(3, 1, 2, w ? 7 : 3, d); r(7, 3, 1, 1, '#000'); r(3, 6, 5, 8, f); if (w) { r(2, 11, 7, 5, f); r(4, 16, 1, 4, q); r(6, 16, 1, 4, q); } else { r(3, 14, 2, 6, d); r(6, 14, 2, 6, d); } r(3, 20, 3, 1, d); r(6, 20, 3, 1, d); return s; }
  function hinweis() { if (!hin) return null; const [t, a, b, x, y] = hin, wer = a < 64 ? name(a) : '';
    const s = t === 1 ? `${wer} hat ein Motiv: ${klein(N.motive[b] || '')}.` : t === 2 ? `${wer} hatte um ${zeit(x, y)} etwas in der Hand: ${klein(N.dinge[b] || '')}.` : t === 3 ? `Die Aussage von ${wer} stimmt nicht. Warum, weiß ich nicht.` : t === 4 ? `${wer} war es nicht. Frag nicht, woher ich das weiß.` : `Um ${zeit(x, y)} ging jemand in Haus ${b + 1}, der dort nichts zu suchen hatte.`;
    return h('div', { class: 'al-hin' }, h('b', {}, 'Nur für dich: '), s); }
  function zeichne() {
    const k = [];
    if (stage === 0 || !fall) k.push(h('div', { class: 'mitte' }, h('h1', {}, 'Der Tag läuft noch'), h('p', {}, 'Der C64 nimmt gerade 64 Leute auf, einen ganzen Tag lang. Einer davon übertreibt es heute Abend.')));
    else {
      k.push(h('div', { class: 'al-akte' }, h('h2', {}, `Fall ${fall[0] | fall[1] << 8}`), h('p', {}, `${name(fall[2])} (${beruf(fall[2], fall[3])}) liegt tot hier: ${ort(fall[4])}. Umgebracht mit ${WAFFE[N.dinge[fall[5]]] || 'etwas'}. Gefunden um ${zeit(fall[8], fall[9])} von ${name(fall[10])}.`), h('p', { style: { marginTop: '6px' } }, `Das Band ist von ${zeit(fall[11], fall[12])} bis ${zeit(fall[13], fall[14])} beschädigt.`)));
      if (stage === 3 || res) { const [an, mo, mv, w, ok, idx] = res || []; if (res) k.push(h('div', { class: 'al-hin' }, h('h2', {}, ok ? 'Richtig angeklagt' : 'Falsch angeklagt'), h('p', {}, `${name(mo)} war es. Motiv: ${klein(N.motive[mv] || '')}. ` + (ok ? '' : `${name(an)} ist unschuldig und sehr verstimmt. `)), h('p', { style: { color: 'var(--mond)', marginTop: '6px' } }, meine === 255 ? 'Du hast dich enthalten. Sehr diplomatisch.' : meine === idx ? 'Deine Stimme lag richtig.' : 'Deine Stimme lag daneben.'))); }
      else if (stage === 2) k.push(h('div', { class: 'al-hin' }, 'Es ist angeklagt. Schau auf den Bildschirm: Das Band zeigt die fehlenden Minuten.')); else k.push(hinweis());
      if (stage === 1 && sus.length) k.push(h('h2', {}, `Wo warst du um ${zeit(fall[6], fall[7])}?`), h('div', { class: 'al-liste' }, sus.map(([p, j, o], i) => {
        const n = votes.filter(v => v === i).length;
        return h('div', {}, h('button', { class: 'al-k' + (meine === i ? ' an' : ''), 'aria-pressed': String(meine === i), onclick: () => { meine = meine === i ? 255 : i; api.send(1, [meine]); buzz(20); zeichne(); } }, figur(p), h('strong', {}, name(p)), h('em', {}, n ? `${n} Stimme${n > 1 ? 'n' : ''}` : 'Stimme'), h('span', {}, beruf(p, j)), h('span', {}, `Sagt: „${ort(o)}“`)),
          h('div', { class: 'al-n' }, ['lügt', 'Waffe', 'Tatort'].map((t, q) => h('button', { class: (note[i] >> q & 1) ? 'an' : '', 'aria-pressed': String(!!(note[i] >> q & 1)), onclick: () => { note[i] = (note[i] || 0) ^ 1 << q; zeichne(); } }, t)))); })));
    }
    const y = scrollY; box.replaceChildren(...k.filter(Boolean)); scrollTo(0, y);
  }
  zeichne(); api.send(2);
  return { onEvent(k, d) {
    if (k === 16) { if (d[0] === 0) { fall = null; sus = []; hin = null; res = null; votes.fill(255); note = {}; meine = 255; } stage = d[0]; } else if (k === 10) { fall = d; } else if (k === 11) sus = Array.from({ length: 8 }, (_, i) => d.slice(i * 3, i * 3 + 3)); else if (k === 13) { hin = d; buzz(30); } else if (k === 14) { votes = d; if (api.me) meine = d[api.me.slot]; } else if (k === 15) { res = d; buzz(60); } else return;
    zeichne();
  }, destroy() { st.remove(); } };
}
