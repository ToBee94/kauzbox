const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), { execFileSync } = require('child_process');
const { e2e } = require('../tools/e2e.js'), R = path.join(__dirname, '..'), { pruefe } = require('../server/apps/wobblers.js');
test.after(() => { const S = require('../server/server.js'); S.srv.close(); S.srv.closeAllConnections(); S.c64srv.close(); setTimeout(() => process.exit(process.exitCode || 0), 1500).unref(); });
const wesen = (p, v) => { const q = Array.from({ length: 8 }, (_, i) => p[i] || [0, 0]); return [p.length, v.length, ...q.map(a => a[0]), ...q.map(a => a[1]), ...Array.from({ length: 16 }, (_, i) => v[i] ? v[i][0] | v[i][1] << 3 | v[i][2] << 6 : 0)]; };
const HOPSER = wesen([[16, 0], [48, 0], [32, 20], [18, 30], [46, 30]], [[0, 2, 0], [1, 2, 0], [0, 1, 1], [2, 3, 0], [2, 4, 0], [3, 4, 1], [0, 3, 1], [1, 4, 1]]);
const WURM = wesen([[8, 0], [17, 6], [26, 0], [35, 6], [44, 0], [53, 6]], [[0, 1, 0], [1, 2, 0], [2, 3, 0], [3, 4, 0], [4, 5, 0], [0, 2, 1], [1, 3, 1], [2, 4, 1], [3, 5, 1]]);
const lbl = n => { const m = fs.readFileSync(R + '/dist/wobblers.lbl', 'latin1').match(new RegExp(`^al ([0-9A-F]+) \\.${n}$`, 'm')); assert(m, 'Marke ' + n); return m[1].slice(-4); };
const mem = (log, a, f) => { const i = log.search(new RegExp(`mem ${a} frame ${f}:`, 'i')); assert(i >= 0, `Speicher ${a}@${f}`); const b = []; for (const l of log.slice(i).split('\n').slice(1)) { const m = l.match(/^[0-9A-F]{4,6}:?((?: [0-9A-F]{2})+)\s*$/i); if (!m) break; b.push(...m[1].trim().split(' ').map(x => parseInt(x, 16))); } return b; };
test('Pruefung verwirft kaputte Wesen', () => {
  assert.equal(pruefe(HOPSER), null); assert.equal(pruefe(WURM), null); const P = [[0, 0], [10, 0], [5, 10]];
  for (const [d, t] of [[[], /unvoll/], [HOPSER.slice(1), /unvoll/], [wesen(P.slice(0, 2), [[0, 1, 1]]), /drei/], [wesen(P, [[0, 1, 0], [1, 2, 0]]), /Muskel/], [wesen(P, [[0, 1, 1], [0, 1, 0]]), /übereinander/], [wesen([...P, [30, 30]], [[0, 1, 1], [1, 2, 0]]), /gehört/],
    [wesen(P, [[0, 5, 1], [1, 2, 0]]), /Luft/], [wesen([[0, 0], [1, 1], [9, 9]], [[0, 1, 1], [1, 2, 0]]), /dicht/], [wesen([[0, 0], [63, 63], [9, 9]], [[0, 1, 1], [1, 2, 0]]), /lang/], [wesen([[0, 0], [99, 0], [9, 9]], [[0, 1, 1], [1, 2, 0]]), /außerhalb/], [HOPSER.map((v, i) => i ? v : 9), /acht/]]) assert.match(String(pruefe(d)), t);
});
test('Wobblers: zwei Handys malen, zuechten und rennen', { timeout: 90000 }, async () => {
  execFileSync('python3', ['tools/build.py', 'wobblers'], { cwd: R }); let a, b; const ph = lbl('phsp'), args = ['-reufast', '-m', `${ph}:17@900`, '-m', `${lbl('spgen')}:6@1390`];
  const r = await e2e({ app: 'wobblers', frames: 2180, shots: [1000, 1390, 1500, 1700, 1900, 2100], out: process.env.SHOT, args, input: '100 fire\n106 none\n150 fire\n156 none\n',
    phones: async ({ room, join, wait, em }) => {
      await wait(6500); a = await join('ANNA'); b = await join('BERT'); await wait(800);
      a.send(10, HOPSER); b.send(10, [1, 2, 3]); b.send(12, Array(4000).fill(255)); await wait(1500); b.send(10, WURM); await wait(1200);
      await wait(17500); a.send(11); await new Promise(o => em.on('close', o));
    } });
  assert.equal(r.code, 0, r.log.slice(-2000)); const ev = (p, k) => p.ev.filter(e => e.t === 'ev' && e.k === k).map(e => e.d);
  assert.deepEqual(ev(a, 3), [[1]]); assert.deepEqual(ev(b, 3), [[1]]); assert.equal(ev(b, 4).length, 1, 'kaputtes Wesen abgelehnt'); assert.deepEqual(mem(r.log, ph, 900).slice(0, 3), [1, 1, 0]);
  const s = ev(a, 1); assert(s.length >= 2, 'Stand am Handy'); assert(s.at(-1)[0] >= 2, 'Generationen: ' + JSON.stringify(s.at(-1))); assert.equal(s.at(-1)[5], 2); const d = q => q[2] | q[3] << 8; assert(d(s.at(-1)) >= d(s[0]), 'Rekord faellt nie');
  const ra = ev(a, 2), rb = ev(b, 2); assert.equal(ra.length, 1, 'Ergebnis'); assert.equal(rb.length, 1); assert.deepEqual([ra[0][0], rb[0][0]].sort(), [1, 2]); assert(Math.max(ra[0][1] | ra[0][2] << 8, rb[0][1] | rb[0][2] << 8) > 32, 'jemand kam voran');
});
