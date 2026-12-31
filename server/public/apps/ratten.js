// RATTENFÄNGER: jedes Handy ist ein weiterer Pfeifer. Laufen mit dem Kreuz, Melodie mit vier Tasten, LAUT halten = größere Reichweite
import { h, gamepad, buzz } from '/kauz.js';
const NAMEN = [[1, 'Folgt mir', 'Ratten laufen dir nach'], [2, 'Haut ab', 'Ratten rennen weg'], [3, 'Nagt', 'Ratten fressen Bretter'], [4, 'Stillhalten', 'Ratten warten']];
const STADT = ['Wesergasse', 'Zwei Brücken', 'Die Bretterbude', 'Hameln muss es sein'];
export default function mount(el, api) {
  let ph = 0, eigene = -1, still = 0;
  const kopf = h('p', { style: { color: 'var(--mond)' } }, 'Führe die Ratten in die Weser.'), unten = h('p', { style: { fontSize: '.92rem' } }, 'Musik geht übers Wasser. Ratten nicht.');
  const balken = h('i', { style: { display: 'block', height: '100%', width: '0', background: 'var(--slot)', borderRadius: '5px', transition: 'width .4s' } });
  const nacht = h('i', { style: { display: 'block', height: '100%', width: '0', background: '#706deb', borderRadius: '5px', transition: 'width .4s' } });
  const spur = b => h('div', { style: { height: '10px', background: 'var(--rinde)', borderRadius: '5px', overflow: 'hidden' } }, b);
  const tasten = NAMEN.map(([n, t, s]) => h('button', { 'aria-pressed': 'false', style: { flexDirection: 'column', gap: '2px', minHeight: '64px' }, onpointerdown: e => { e.preventDefault(); setze(ph === n ? 0 : n); } }, t, h('span', { style: { fontWeight: 400, fontSize: '.78rem', opacity: .75 } }, s)));
  function zeige() { tasten.forEach((b, i) => { const an = ph === i + 1; b.style.background = an ? 'var(--slot)' : ''; b.style.color = an ? '#14151b' : ''; b.setAttribute('aria-pressed', an); }); }
  function setze(n) { ph = n; still = Date.now(); buzz(15); api.send(1, [n]); zeige(); }
  el.append(h('div', { class: 'meldung spalte', 'aria-live': 'off' }, kopf, spur(balken), spur(nacht), unten),
    h('div', { style: { display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' } }, tasten), gamepad(api, { fire: 'LAUT' }));
  return {
    onEvent(k, d) {
      if (k !== 1 || !d || d.length < 10) return;
      const n = d[0] | d[1] << 8, alle = d[3] | d[4] << 8, ziel = d[5] | d[6] << 8; if (n > eigene && eigene >= 0) buzz(10); eigene = n;
      kopf.textContent = d[8] ? 'Erwischt! Der Nachtwächter schimpft.' : `Du: ${n} ${n === 1 ? 'Ratte' : 'Ratten'} · alle: ${alle} von ${ziel}`;
      balken.style.width = Math.min(100, alle / Math.max(1, ziel) * 100) + '%'; nacht.style.width = Math.min(100, d[7] / 1.52) + '%';
      unten.textContent = d[7] > 110 ? 'Es wird hell. Beeil dich.' : STADT[d[9]] || '';
      if (Date.now() - still > 700 && d[2] !== ph) { ph = d[2]; zeige(); }
    },
    destroy() { api.joy(0); }
  };
}
