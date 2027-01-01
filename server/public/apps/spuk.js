// 38911 auf dem Handy: ein blauer Schirm zum Hineinfluestern. Was hier getippt wird, erscheint im Gast, und Kuno antwortet.
import { h, buzz } from '/kauz.js';
const MAX = 24, Z = ' !"#$%&\'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜ';
const CSS = `.sp-rand{background:#706deb;padding:14px;border-radius:6px;flex:1;display:flex;min-height:300px}.sp-schirm{background:#2e2c9b;color:#a5a2ff;font:700 1rem/1.45 var(--mono);flex:1;padding:12px;overflow-y:auto;max-height:56dvh;overflow-wrap:anywhere}
.sp-schirm p{color:inherit;margin:0 0 .3em}.sp-schirm .du{color:#fff}.sp-schirm .wart{opacity:.75}.sp-marke{display:inline-block;width:.62em;height:1.05em;background:#a5a2ff;vertical-align:-.15em;animation:sp-b 1s steps(1) infinite}@keyframes sp-b{50%{opacity:0}}@media (prefers-reduced-motion:reduce){.sp-marke{animation:none}}
.sp-form{display:grid;grid-template-columns:1fr auto;gap:10px}.sp-form input{font-family:var(--mono);text-transform:uppercase}.sp-vor{display:grid;grid-template-columns:1fr 1fr;gap:8px}.sp-vor button{font:600 .92rem var(--mono);min-height:46px;padding:.5em}
.sp-dunkel .sp-rand{background:#000}.sp-dunkel .sp-schirm{background:#000;color:#8f8f8f}.sp-dunkel .sp-marke{background:#8f8f8f}`;
const LAGE = ['Der C64 sieht völlig normal aus.', 'Der C64 sieht fast normal aus.', 'Jemand ist im Speicher.', 'Jemand ist im Speicher.', 'Kuno sitzt im Dunkeln.', 'Kuno hat Licht.', 'Kuno hat Licht.', 'Kuno sucht den Code für seine Tür.', 'Kuno sucht den Code für seine Tür.', 'Kuno läuft durch den Flur.', 'Kuno läuft durch den Flur.', 'Kuno braucht ein Wort.', 'Kuno braucht ein Wort.', 'Kuno braucht ein Wort.', 'Der Löscher geht um.', 'Der Löscher geht um.', 'Kuno will nach Hause.', 'Kuno will nach Hause.', 'Kuno ist fort.', 'Kuno ist fort.', 'Kuno ist fort. Sagt er.'];
const VOR = ['WER BIST DU?', 'HAST DU ANGST?', 'WARUM 1985?', 'HILFE!', 'WIE IST DAS WETTER?', 'KENNST DU DEN KAUZ?'];
export default function mount(el, api) {
  const st = h('style', {}, CSS), log = h('div', { class: 'sp-schirm', role: 'log', 'aria-live': 'polite' }), lage = h('div', { class: 'meldung' }, LAGE[0]);
  const inp = h('input', { maxlength: MAX, placeholder: 'HINEINFLÜSTERN', 'aria-label': 'Text zum Hineinflüstern', autocomplete: 'off', autocapitalize: 'characters', enterkeyhint: 'send' });
  const marke = h('span', { class: 'sp-marke' }), knopf = h('button', { class: 'haupt' }, 'Flüstern'); let wart = null;
  const zeile = (t, c = '') => { const p = h('p', { class: c }, t); log.insertBefore(p, marke); while (log.children.length > 60) log.firstChild.remove(); log.scrollTop = 1e6; return p; };
  const weg = t => { t = t.toUpperCase().replace(/[^A-Z0-9ÄÖÜ .,!?'+-]/g, ' ').trim().slice(0, MAX); if (!t) return; if (wart) wart.remove(); zeile(t, 'du'); wart = zeile('...', 'wart'); api.send(1, [...t].map(c => c.charCodeAt(0))); buzz(15); inp.value = ''; };
  const form = h('form', { class: 'sp-form', onsubmit: e => { e.preventDefault(); weg(inp.value); } }, inp, knopf);
  log.append(marke); const box = h('div', { class: 'spalte', style: { flex: '1' } }, lage, h('div', { class: 'sp-rand' }, log), form, h('div', { class: 'sp-vor' }, VOR.map(t => h('button', { type: 'button', onclick: () => weg(t) }, t)))); const hin = h('p', { hidden: true, style: { fontSize: '.85rem' } }, 'Kunos Antworten können von einer KI (Claude) kommen. Dein Text wird dafür an sie geschickt.'); box.append(hin); el.append(st, box);
  zeile('38910 BYTES FREE'); zeile('READY.'); api.send(2);
  return { onEvent(k, d) {
    if (k === 20) { if (wart) wart.remove(); wart = null; for (const t of d.map(c => c === 254 ? '\n' : c < 64 ? Z[c] : ' ').join('').split(/\n/)) zeile(t); buzz(30); }
    else if (k === 23) { if (wart) wart.textContent = d[0] ? `... NOCH ${d[0]} VOR DIR` : '...'; }
    else if (k === 24) hin.hidden = !d[0];
    else if (k === 22) { lage.textContent = (LAGE[d[0]] || LAGE[0]) + (d[1] ? ' Gerade steht die Zeit still.' : ''); box.classList.toggle('sp-dunkel', d[0] === 4); }
  }, destroy() { st.remove(); } };
}
