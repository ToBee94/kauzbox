const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), os = require('os'), http = require('http'), { execFileSync } = require('child_process');
process.env.DATA_DIR = process.env.DATA_DIR || fs.mkdtempSync(path.join(os.tmpdir(), 'kauzstrasse-'));
const R = path.join(__dirname, '..'), OP = fs.readFileSync(path.join(__dirname, 'street-overpass.json'), 'utf8'), log = [];
// Ersatz fuer Nominatim und Overpass: kein Internet noetig
const falsch = http.createServer((q, s) => { let b = ''; q.on('data', d => b += d); q.on('end', () => { log.push({ t: Date.now(), url: q.url, ua: q.headers['user-agent'], b }); if (q.url.startsWith('/search')) { const n = /nirgendwo/i.test(decodeURIComponent(q.url)); s.end(JSON.stringify(n ? [] : [{ lat: '53.5503287', lon: '9.9925658', address: { city: 'Hamburg' } }])); } else s.end(OP); }); });
const { e2e } = require('../tools/e2e.js'), M = require('../server/apps/street.js');
test.after(() => { const S = require('../server/server.js'); falsch.close(); S.srv.close(); S.srv.closeAllConnections(); S.c64srv.close(); setTimeout(() => process.exit(process.exitCode || 0), 1500).unref(); });
const mem = (log, a, f) => { const i = log.search(new RegExp(`mem ${a} frame ${f}:`, 'i')); assert(i >= 0, `${a}@${f}`); const b = []; for (const l of log.slice(i).split('\n').slice(1)) { const m = l.match(/^[0-9A-F]{4,6}((?: [0-9A-F]{2})+)$/); if (!m) break; b.push(...m[1].trim().split(' ').map(x => parseInt(x, 16))); } return b; };
const lbl = n => { const m = fs.readFileSync(R + '/dist/street.lbl', 'utf8').match(new RegExp(`^al 00([0-9A-F]{4}) \\.${n}$`, 'm')); assert(m, n); return m[1]; };
test('Home Street: Umrisse, Grenzen der Karte, kaputte Antworten', () => {
  const m = M._test.modell(JSON.parse(OP), 53.5503, 9.9926), enc = (t, n) => [...Buffer.alloc(n)], b = M._test.karte(m, 'X', enc); assert(m.h.length > 300); assert(b.length < 60000); assert(m.h.every(q => q.l <= 90 && q.w <= q.l + .1 && q.h <= 25));
  assert.equal(M._test.teile([[0, 0], [20, 0], [20, 20], [14, 20], [14, 6], [0, 6]]).length, 2, 'L-Haus wird zwei Quader'); assert(M._test.teile([[0, 0], [200, 0], [200, 12], [0, 12]]).length >= 3);
  let o = 64 + b[3] * 18, n = b.readUInt16LE(4), h = 0; while (n--) { const L = b.readUInt16LE(o + 2); assert.equal(L, b[o + 4] * 24 + b[o + 5] * 16 + b[o + 6] * 8); assert(b[o] < 32 && b[o + 1] < 32 && b[o + 4] <= 12); h += b[o + 4]; o += 8 + L; } assert.equal(o, b.length);
  for (const j of [null, {}, { elements: [] }, { elements: [null, { type: 'way', tags: { building: 'yes' }, geometry: 'x' }] }]) assert.throws(() => M._test.modell(j, 53, 9), M._test.Fehler);
});
test('Home Street: Adresse vom Handy, Karte aendern, C64 laedt und faehrt', { timeout: 90000 }, async () => {
  await new Promise(o => falsch.listen(0, '127.0.0.1', o)); process.env.NOMINATIM_URL = `http://127.0.0.1:${falsch.address().port}`; process.env.OVERPASS_URL = `http://127.0.0.1:${falsch.address().port}/api`;
  execFileSync('python3', ['tools/build.py', 'street'], { cwd: R }); const ans = [], aus = []; const alt = [console.log, console.error]; console.log = (...a) => { aus.push(a.join(' ')); }; console.error = console.log; let karte;
  const r = await e2e({ app: 'street', frames: 1500, shots: [500, 760, 900, 1000, 1100, 1250, 1400, 1490], out: process.env.SHOT,
    args: ['-m', 'reu:10000:64@950', '-m', `0x${lbl('nziel')}:1@1490`, '-m', `0x${lbl('kidz')}:16@1300`, '-m', `0x${lbl('okx')}:6@1000`, '-m', `0x${lbl('okx')}:6@1490`, '-m', `0x${lbl('names')}:18@1490`],
    input: '100 fire\n106 none\n150 fire\n156 none\n800 fire\n806 none\n1050 up\n1490 none\n',
    phones: async ({ join, wait, room, em }) => {
      await wait(5500); const a = await join('ANNA'), b = await join('BERT');
      ans.push(await a.upload('adresse', Buffer.from('x')), await a.upload('karte', Buffer.from('{"weg":[],"neu":[]}')), await a.upload('adresse', Buffer.from('Nirgendwo 1')), await a.upload('adresse', Buffer.from('Rathausmarkt 1, Hamburg')));
      const m = a.ev.find(e => e.k === 31); ans.push(m && m.d); const up = j => a.upload('karte', Buffer.from(typeof j === 'string' ? j : JSON.stringify(j)));
      ans.push(await up('{'), await up({ weg: [99999], neu: [] }), await up({ weg: [], neu: [[9999, 0]] }), await up({ weg: [], neu: [['a', {}]] }), await up({ weg: [0, 1, 2], neu: [[30, 12]] })); karte = room.state.bin;
      ans.push(await b.upload('adresse', Buffer.from('Rathausmarkt 1, Hamburg'))); await up({ weg: [0, 1, 2], neu: [[30, 12]] }); karte = room.state.bin; for (let i = 0; i < 40; i++) { b.joy(i & 1 ? 1 : 0); await wait(200); } b.joy(16); await wait(200); b.joy(0); await new Promise(o => em.on('close', o));
    } }); [console.log, console.error] = alt;
  assert.equal(r.code, 0, r.log.slice(-2000)); assert.deepEqual(ans.map(x => Array.isArray(x) ? x[0] : 'm'), [400, 400, 400, 200, 'm', 400, 400, 400, 400, 200, 200], JSON.stringify(ans).slice(0, 900)); assert(ans[4].h.length > 300 && ans[4].ort === 'Hamburg');
  assert.equal(log.filter(l => l.url.startsWith('/api')).length, 1, 'zweite Suche kommt aus dem Zwischenspeicher'); assert(log.every(l => l.ua === 'kauzbox-server')); for (let i = 1; i < log.length; i++) assert(log[i].t - log[i - 1].t >= 1000, 'hoechstens eine Anfrage je Sekunde');
  assert(!/rathausmarkt|nirgendwo/i.test(aus.join('\n')), 'Adressen stehen in keinem Protokoll'); assert(!/rathausmarkt 1/i.test(fs.readdirSync(process.env.DATA_DIR + '/street').join() + JSON.stringify(Object.keys(JSON.parse(fs.readFileSync(path.join(process.env.DATA_DIR, 'street', fs.readdirSync(process.env.DATA_DIR + '/street')[0])))))));
  assert.deepEqual(mem(r.log, 'reu:10000', 950), [...karte.subarray(0, 64)], 'Karte liegt in der REU'); assert.equal(mem(r.log, lbl('nziel'), 1490)[0], 10); assert(mem(r.log, lbl('kidz'), 1300)[1] > 0, 'BERT faehrt mit');
  assert.notDeepEqual(mem(r.log, lbl('okx'), 1490), mem(r.log, lbl('okx'), 1000), 'das Rad faehrt'); assert(mem(r.log, lbl('names'), 1490).some(v => v), 'Strassenname');
});
