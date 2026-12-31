const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), { execFileSync } = require('child_process');
const { e2e } = require('../tools/e2e.js'), R = path.join(__dirname, '..');
test.after(() => { const S = require('../server/server.js'); S.srv.close(); S.srv.closeAllConnections(); S.c64srv.close(); setTimeout(() => process.exit(process.exitCode || 0), 1500).unref(); });
const lbl = n => { const m = fs.readFileSync(R + '/dist/ratten.lbl', 'latin1').match(new RegExp(`^al ([0-9A-F]+) \\.${n}$`, 'm')); assert(m, 'Marke ' + n); return m[1].slice(-4); };
const mem = (log, a, f) => { const m = log.match(new RegExp(`mem ${a} frame ${f}:\\s+[0-9A-F]{6}((?: [0-9A-F]{2})+)`, 'i')); assert(m, `Speicher ${a}@${f}`); return m[1].trim().split(' ').map(x => parseInt(x, 16)); };
test('Rattenfaenger: vier Handys pfeifen mit', { timeout: 90000 }, async () => {
  execFileSync('python3', ['tools/build.py', 'ratten'], { cwd: R });
  const A = { pon: 17, pph: 17, pxl: 17, psl: 17, psh: 17, drl: 2, fram: 1 }, F = [1000, 1200, 1550], args = [];
  for (const [k, n] of Object.entries(A)) { A[k] = [lbl(k), n]; for (const f of F) args.push('-m', `${A[k][0]}:${n}@${f}`); }
  let P;
  const r = await e2e({ app: 'ratten', frames: 1600, shots: [1000, 1200, 1550], out: process.env.SHOT, args, input: '100 fire\n106 none\n240 fire\n246 none\n420 fire\n426 none\n',
    phones: async ({ join, wait, em }) => {
      await wait(9500); P = []; for (const n of ['ANNA', 'BERT', 'CARLA', 'DIRK']) P.push(await join(n)); await wait(5000);
      P[0].send(1, [1]); P[1].send(1, [1]); P[2].send(1, [2]); P[3].send(1, [99]); P[3].send(1, [4]);
      P[0].joy(2 | 16); P[1].joy(2 | 4); P[2].joy(1); P[3].joy(8); await wait(3500); P[0].joy(16); P[1].joy(16); P[2].joy(16); P[3].joy(0);
      await new Promise(o => em.on('close', o));
    } });
  assert.equal(r.code, 0, r.log); const g = (k, f) => mem(r.log, A[k][0], f);
  assert.deepEqual(g('pon', 1200).slice(1, 6), [1, 1, 1, 1, 0], 'vier Pfeifer da'); assert.deepEqual(g('pph', 1200).slice(1, 5), [1, 1, 2, 4], 'Melodien; Unsinn wird verworfen');
  const x = g('pxl', 1200).slice(1, 5); assert(new Set(x).size >= 3, 'Pfeifer stehen verschieden: ' + x);
  const n = g('drl', 1550); assert(n[0] + 256 * n[1] > 30, 'Ratten ertrunken: ' + (n[0] + 256 * n[1]));
  const s = P[0].ev.filter(e => e.t === 'ev' && e.k === 1); assert(s.length > 5 && s.at(-1).d.length === 10, 'Stand am Handy');
  const d = (g('fram', 1200)[0] - g('fram', 1000)[0] + 256) & 255; assert(d >= 190, 'Bildrate haelt: ' + d + ' Schleifen in 200 Bildern');
});
