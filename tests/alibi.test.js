// ALIBI von Anfang bis Ende: Tag simulieren, Akte, Handys stimmen ab, Beweise am Band sammeln, anklagen, Urteil.
const test = require('node:test'), assert = require('node:assert'), fs = require('fs'), path = require('path'), { e2e } = require('../tools/e2e.js');
const L = Object.fromEntries(fs.readFileSync(path.join(__dirname, '../dist/alibi.lbl'), 'utf8').split('\n').map(l => l.match(/^al (?:C:)?([0-9A-F]+) \.(\S+)/)).filter(Boolean).map(m => [m[2], parseInt(m[1], 16)]));
const FALL = 1234, F = 2000;
// Eingabe fuer Fall 1234: Akte zu, Notizbuch, Karte IDX pruefen, abspielen bis ins Dunkle, zurueckspulen, anklagen
function eingabe(idx) {
  const l = ['100 fire', '106 none', '150 fire', '156 none', '720 fire', '725 none']; let f = 760; const tap = (k, gap = 14, hold = 4) => { l.push(`${f} ${k}`, `${f + hold} none`); f += gap; };
  tap('key:F5', 40); for (let i = 0; i < idx >> 1; i++) tap('down'); if (idx & 1) tap('right');
  tap('fire'); tap('fire', 30); tap('up', 130); tap('left', 330, 250); tap('key:F5', 40); tap('fire'); tap('right'); tap('right'); tap('right'); tap('fire'); return l.join('\n') + '\n';
}
test('Fall loesen, Handys stimmen mit', { timeout: 90000 }, async () => {
  const idx = +(process.env.IDX || 6), dump = n => ['-m', `${L[n].toString(16)}:8@${F - 5}`]; let akte, sus, ann, bert, urteil;
  const r = await e2e({
    app: 'alibi', frames: F, input: eingabe(idx), shots: process.env.OUT ? [690, 800, 860, 1000, 1290, 1500, 1700, F - 5] : [], out: process.env.OUT,
    args: ['-poke', `149:${L.k_seed.toString(16)}=${(FALL & 255).toString(16)},${(L.k_seed + 1).toString(16)}=${(FALL >> 8).toString(16)}`, ...dump('sus'), ...dump('evd'), ...dump('MM'), ...dump('vote'), ...dump('accu')],
    phones: async ({ join, wait }) => {
      ann = await join('ANNA'); bert = await join('BERT'); const hat = (p, k) => p.ev.filter(e => e.t === 'ev' && e.k === k).map(e => e.d);
      for (let i = 0; i < 250 && !(hat(ann, 11).length && hat(ann, 13).length); i++) await wait(100);
      akte = hat(ann, 10)[0]; sus = hat(ann, 11)[0]; assert.equal(akte[0] | akte[1] << 8, FALL); assert.equal(sus.length, 24);
      assert.equal(hat(ann, 12).length, 0, 'die Liste aller Hinweise darf kein Handy sehen'); assert.equal(hat(ann, 13)[0].length, 5); assert.notDeepEqual(hat(ann, 13)[0], hat(bert, 13)[0]);
      for (let i = 0; i < 50 && !hat(ann, 16).some(d => d[0] === 1); i++) await wait(100); ann.send(1, [idx]); bert.send(1, [(idx + 1) % 8]); bert.send(1, [99]); bert.send(1, []); await wait(1500);
      const v = hat(ann, 14).pop(); assert.ok(v, 'keine Stimmen vom C64 ' + JSON.stringify(ann.ev.map(e => [e.t, e.k]))); assert.equal(v[ann.me.slot], idx); assert.equal(v[bert.me.slot], (idx + 1) % 8);
      const spaet = await join('SPAET'); spaet.send(2); await wait(400); assert.equal(hat(spaet, 11).length, 1); assert.equal(hat(spaet, 13).length, 1);
      for (let i = 0; i < 350 && !hat(ann, 15).length; i++) await wait(100); urteil = hat(ann, 15)[0];
    },
  });
  assert.equal(r.code, 0, r.log); const g = i => r.log.split('mem ').slice(1)[i].split('\n')[1].trim().split(/\s+/).slice(1).map(x => parseInt(x, 16));
  const M = g(2)[0], mi = g(0).indexOf(M); console.log('Taeter Karte', mi, 'Beweise', g(1), 'Urteil', urteil);
  assert.ok(mi >= 0); assert.ok(urteil, 'kein Urteil'); assert.equal(urteil[1], M); assert.equal(urteil[4], +(mi === idx), 'Urteil stimmt nicht'); assert.equal(mi, idx, 'IDX im Test anpassen');
  assert.equal(g(1)[idx] & 13, 13, 'Luege, Waffe und Ort muessen notiert sein');
});
test.after(() => setTimeout(() => process.exit(process.exitCode || 0), 300));
