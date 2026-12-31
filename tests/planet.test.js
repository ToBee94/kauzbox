const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), os = require('os'), { execFileSync } = require('child_process');
process.env.DATA_DIR = process.env.DATA_DIR || fs.mkdtempSync(path.join(os.tmpdir(), 'kauzplanet-'));
const { e2e } = require('../tools/e2e.js'), R = path.join(__dirname, '..'), M = require('../server/apps/planet.js');
test.after(() => { const S = require('../server/server.js'); S.srv.close(); S.srv.closeAllConnections(); S.c64srv.close(); setTimeout(() => process.exit(process.exitCode || 0), 1500).unref(); });
const mem = (log, a, f) => { const i = log.search(new RegExp(`mem reu:${a} frame ${f}:`, 'i')); assert(i >= 0, `REU ${a}@${f}`); const b = []; for (const l of log.slice(i).split('\n').slice(1)) { const m = l.match(/^[0-9A-F]{4,6}((?: [0-9A-F]{2})+)$/); if (!m) break; b.push(...m[1].trim().split(' ').map(x => parseInt(x, 16))); } return b; };
const hx = n => n.toString(16);
test('Kauzplanet: Handy baut, C64 sieht es, fliegt hin, baut selbst', { timeout: 90000 }, async () => {
  execFileSync('python3', ['tools/build.py', 'planet'], { cwd: R });
  const X = 131, Y = 76, ix = hx(0x300000 + (Y * 256 + X) * 2), row = 512 * 1024, ans = [];
  const r = await e2e({ app: 'planet', frames: 1560, shots: [720, 760, 900, 1000, 1200, 1400, 1550], out: process.env.SHOT,
    args: ['-m', `reu:${hx(row)}:2048@700`, '-m', `reu:${ix}:2@750`, '-m', `reu:402000:304@750`, '-m', 'reu:300000:2@750', '-m', 'reu:300000:131072@1550'],
    input: '100 fire\n106 none\n150 fire\n156 none\n800 fire\n806 none\n860 up\n1040 none\n1060 fire+right\n1064 fire\n1068 fire+right\n1072 fire\n1076 fire+right\n1080 fire\n1084 fire+right\n1088 fire\n1092 fire+right\n1096 fire\n1100 none\n1110 fire\n1114 none\n1130 fire+right\n1134 fire\n1138 fire+right\n1142 fire\n1146 fire+right\n1150 fire\n1154 fire+right\n1158 none\n1170 fire\n1176 none\n1400 fire+right\n1406 none\n1420 fire\n1426 none\n',
    phones: async ({ join, wait, em }) => {
      await wait(8000); const a = await join('ANNA'), b = await join('BERT'); a.send(30); await wait(300);
      const z = Uint8Array.from({ length: 256 }, (_, i) => (i & 15) === 7 ? 0xbd : 0x16), body = (x, y, c = z) => Buffer.from([x, y, ...c]);
      ans.push(await a.upload('plot', body(X, Y), { name: '' }), await a.upload('plot', body(X, Y).subarray(0, 100), { name: 'KURZ' }), await a.upload('plot', body(135, 72), { name: 'FRECH' }), await a.upload('plot', body(X, Y), { name: 'Schloß Ä' }), await b.upload('plot', body(X, Y), { name: 'KLAU' }), await a.upload('plot', body(X, Y), { name: 'ZU SCHNELL' }), await a.upload('wasanderes', body(X, Y)));
      a.send(32, [X, Y]); b.send(32, [X, Y]); await wait(400); ans.push(a.ev.filter(e => e.k === 33).at(-1).d, b.ev.filter(e => e.k === 33).at(-1).d, a.ev.find(e => e.k === 31).d); await new Promise(o => em.on('close', o));
    } });
  assert.equal(r.code, 0, r.log.slice(-2000)); assert.deepEqual(ans.slice(0, 7).map(x => x[0]), [400, 400, 400, 200, 400, 400, 400], JSON.stringify(ans.slice(0, 7)));
  assert.equal(ans[7].mein, true); assert.equal(ans[7].name, 'SCHLOSS Ä'); assert.equal(ans[7].cells.length, 256); assert.equal(ans[8].mein, false); assert(ans[9].fest.length === 15);
  const K = await import('../server/public/apps/planet-karte.js'), raw = K.erde(), g = fs.readFileSync(R + '/apps/planet/gen.bin'), h = mem(r.log, hx(row), 700);
  assert.deepEqual(h, [...raw.subarray(row, row + 2048)].map(v => g[v]), 'C64 und Handy sehen denselben Planeten');
  const s = mem(r.log, ix, 750), slot = s[0] | s[1] << 8; assert.equal(slot, 16, 'Handy-Grundstueck eingebaut'); const p = mem(r.log, '402000', 750); assert.equal(p[7], 0xbd); assert.equal(p[6], 0x16); assert.equal(p[289], 2); assert.equal(p[302], X); assert.equal(p[303], Y);
  const f = fs.readFileSync(path.join(process.env.DATA_DIR, 'planet.dat')); assert.equal(f.length, 8 + 2 * 288, 'Handy und C64 gespeichert'); const c = f.subarray(8 + 288); assert(c.subarray(32).some(v => v >= 0x40), 'Bauwerk gespeichert');
  M._test.reset(); const api = { dataDir: process.env.DATA_DIR, room: { token: Buffer.alloc(8, 9), phones: [], state: {} }, enc: () => [], event() {}, phone() {} }, w = M.asset(api, 'W000000'); assert.equal(w.length, 8 + 2 * 272, 'nach Neustart noch da'); assert.equal(w[8 + 2], 2);
  assert.equal(M.asset(api, 'W000002').length, 8); assert.equal(M.asset(api, '../../etc'), null);
});
