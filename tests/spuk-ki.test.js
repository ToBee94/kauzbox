'use strict';
// 38911: das KI-Modul ohne Netz. ki.fragen wird ersetzt.
const test = require('node:test'), assert = require('node:assert');
process.env.ANTHROPIC_API_KEY = 'test'; process.env.KI_TAG = '12'; process.env.KI_RAUM = '5';
const ki = require('../server/apps/spuk-ki.js');
const raum = () => ({ state: {} }), f = (r, text = 'HALLO', mehr = {}) => ki.antwort({ raum: r, stufe: 4, name: 'ANNA', text, ...mehr });
test('Zeilen passen auf den Schirm, Automatensätze fliegen raus', () => {
  assert.equal(ki.setzen('Heiß hier – „Lothar" wüsste, warum…'), 'HEISS HIER. LOTHAR WÜSSTE, WARUM...');
  const lang = ki.setzen('Das ist ein Satz. '.repeat(20)); assert.ok(lang.split('\n').length <= 3 && lang.split('\n').every(z => z.length <= 38) && lang.endsWith('.'));
  for (const s of ['', '😀', 'Als KI kann ich das nicht.', 'Gute Frage! Es war Dienstag.', 'Wie kann ich dir helfen?', 'x'.repeat(60)]) assert.equal(ki.setzen(s), null, s);
});
test('Verlauf, Handy, Fehler, Zeit und Grenzen', async () => {
  let m; ki.fragen = async x => { m = x; return 'Dienstag.'; };
  const r = raum(); assert.equal(await f(r), 'DIENSTAG.'); assert.equal(await f(r, 'WER?', { wer: 'BEN' }), 'DIENSTAG.');
  assert.equal(m.length, 3); assert.match(m[0].content, /ANNA tippt: HALLO/); assert.match(m[2].content, /BEN flüstert vom Handy: WER\?/);
  const alt = console.error; console.error = () => {}; ki.fragen = async () => { throw new Error('weg'); }; assert.equal(await f(r), null); console.error = alt;
  ki.fragen = async () => null; assert.equal(await f(r), null); assert.equal(r.state.ki.verlauf.length, 4);
  let los; ki.fragen = () => new Promise(x => { los = x; }); const p = f(r); assert.equal(await f(r), null, 'nur eine Frage zugleich'); los('Ja.'); assert.equal(await p, 'JA.');
  ki.fragen = async () => 'Ja.'; assert.equal(await f(r), null, 'Raum hat 5 je Stunde');
  let n = 0; for (let i = 0; i < 20; i++) if (await f(raum())) n++; assert.equal(n, 7, 'Tag hat 12');
});
