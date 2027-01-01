// 38911: Handys fluestern in den Gast, der Server filtert und reiht ein, Kuno antwortet fest oder frei (KI hier durch einen Ersatz), die Geschichte laeuft weiter.
const test = require('node:test'), assert = require('node:assert'), { e2e } = require('../tools/e2e.js');
const { sauber } = require('../server/apps/spuk.js'), ki = require('../server/apps/spuk-ki.js'), text = d => d.map(c => c === 254 ? '|' : c > 58 && c < 62 ? 'ÄÖÜ'[c - 59] : String.fromCharCode(c + 32)).join('');
const F = 2990, b = s => [...s].map(c => c.charCodeAt(0));
test('Filter laesst nur den Zeichensatz des Gastes durch', () => {
  assert.equal(sauber(b('Grüß dich, <b>Kuno</b>!')), 'GRÜSS DICH, B KUNO B !'.slice(0, 24)); assert.equal(sauber(b('x'.repeat(90))).length, 24); assert.equal(sauber([1, 2, 255, 200]), ''); assert.equal(sauber(b('   \n ')), '');
});
test('Fluestern, freie und feste Antworten', { timeout: 100000 }, async () => {
  const l = ['100 fire', '106 none', '150 fire', '156 none'], N = { ' ': 'SPACE' }, tipp = (f, t) => { for (const c of t) { l.push(`${f} key:${N[c] || c}`, `${f + 4} none`); f += 8; } l.push(`${f} key:RETURN`, `${f + 4} none`); return f; };
  tipp(1650, 'ADA'); tipp(2380, 'WIE GEHT ES DIR'); tipp(2600, 'WAS MACHST DU'); tipp(2740, 'MAGST DU KEKSE');
  const fragen = [], warte = ms => new Promise(r => setTimeout(r, ms)); ki.an = true;
  ki.antwort = async q => { fragen.push({ ...q, raum: 0 }); if (/ANGST/.test(q.text)) return null; if (/MACHST/.test(q.text)) { await warte(2500 + 1500); return 'VIEL ZU SPÄT'; } await warte(300); return /WER/.test(q.text) ? 'ICH BIN KUNO, UND DAS IST EINE LÄNGERE\nZEILE. SIE KOMMT IN MEHREREN STÜCKEN.\nEHRLICH.'.replace('LÄNGERE', 'LANGE') : /KEKSE/.test(q.text) ? 'NUR MIT KRÜMELN.' : 'WARM UND TROCKEN.\nWIE IMMER.'; };
  let ann, bert, stand; const hat = (p, k) => p.ev.filter(e => e.t === 'ev' && e.k === k).map(e => e.d), dump = f => ['-m', `9400:1000@${f}`];
  const r = await e2e({
    app: 'spuk', frames: F, input: l.join('\n') + '\n', shots: process.env.OUT ? [250, 500, 800, 2340, 2495, 2560, 2675, F - 5] : [], out: process.env.OUT, args: ['-m', `9400:1000@${F - 5}`],
    phones: async ({ join, wait }) => {
      ann = await join('ANNA'); bert = await join('BERT'); for (let i = 0; i < 200 && !hat(ann, 22).length; i++) await wait(100); assert.ok(hat(ann, 22).length, 'kein Stand vom C64');
      ann.send(1, b('Wer bist du?')); bert.send(1, b('eins')); bert.send(1, b('hast du angst?')); bert.send(1, []); bert.send(1, [999, -3, 'x']); bert.send(7, [1]); ann.send(9);
      for (let i = 0; i < 300 && !(hat(ann, 20).length && hat(bert, 20).length); i++) await wait(100);
      const sp = await join('SPAET'); sp.send(2); await wait(300); assert.equal(hat(sp, 22).length, 1, 'spaetes Handy bekommt den Stand'); assert.deepEqual(hat(sp, 24), [[1]]);
      for (let i = 0; i < 400 && fragen.length < 5; i++) await wait(100); stand = hat(ann, 22).pop();
    },
  });
  assert.equal(r.code, 0, r.log); const a = hat(ann, 20), c = hat(bert, 20), roh = r.log.split('mem ')[1].split('\n').slice(1).join(' ').split(/\s+/).filter(x => x.length === 2).map(x => parseInt(x, 16)), schirm = Array.from({ length: 25 }, (_, i) => text(roh.slice(i * 40, i * 40 + 40)).trimEnd());
  console.log(a.map(text), c.map(text), 'Stand', stand, '\n' + schirm.join('\n'), '\n', fragen);
  assert.equal(a.length, 1); assert.equal(text(a[0]), 'ICH BIN KUNO, UND DAS IST EINE LANGE|ZEILE. SIE KOMMT IN MEHREREN STÜCKEN.|EHRLICH.'); assert.equal(c.length, 1, 'je Handy wartet nur der letzte Satz'); assert.match(text(c[0]), /NUR VOR DEM LÖSCHER/, 'ohne KI-Antwort der feste Satz');
  assert.equal(stand[0], 4); assert.equal(text(stand.slice(2, 5)), 'ADA'); const f = fragen.find(q => /GEHT/.test(q.text)); assert.deepEqual([f.text, f.name, f.wer, f.stufe], ['WIE GEHT ES DIR', 'ADA', '', 4]); assert.equal(fragen[0].wer, 'ANNA');
  const s = schirm.join('\n'); assert.match(s, /WIE GEHT ES DIR\nWARM UND TROCKEN\.\nWIE IMMER\./); assert.match(s, /WAS MACHST DU\nMAGST DU KEKSE\nNUR MIT KRÜMELN\./, 'die verspaetete Antwort darf nicht mehr erscheinen'); assert.doesNotMatch(s, /SPÄT/);
});
test.after(() => setTimeout(() => process.exit(process.exitCode || 0), 300));
