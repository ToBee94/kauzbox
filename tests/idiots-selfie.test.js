const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), { execFileSync } = require('child_process');
const { e2e } = require('../tools/e2e.js'), R = path.join(__dirname, '..');
test.after(() => setTimeout(() => process.exit(process.exitCode || 0), 300));
test('Sixteen Idiots wartet auf Selfies, aber nicht ewig', { timeout: 90000 }, async () => {
  execFileSync('python3', ['tools/build.py', 'idiots'], { cwd: R });
  const hat = (p, k) => p.ev.filter(e => e.t === 'ev' && e.k === k).map(e => e.d); let A, B, frueh, uhr, fertig;
  const r = await e2e({ app: 'idiots', frames: 1500, shots: process.env.SHOT ? [560, 700, 800, 1100] : [], out: process.env.SHOT, input: '100 fire\n106 none\n240 fire\n246 none\n',
    phones: async ({ join, wait, em }) => {
      let zu = false; em.on('close', () => { zu = true; }); const bis = async (f, t) => { for (let i = 0; i < 400 && !f(); i++) { assert(!zu, 'Emulator zu Ende: ' + t); await wait(50); } assert(f(), t); };
      A = await join('ANNA'); B = await join('BERT'); await bis(() => hat(A, 1).length && hat(B, 1).length, 'Stand vom C64');
      B.send(3, [1]); await bis(() => hat(B, 1).at(-1)[8] === 1, 'C64 weiss vom Selfie');
      A.joy(16); await wait(150); A.joy(0); await bis(() => hat(A, 2).length >= 3, 'Uhr laeuft'); frueh = hat(A, 2).map(d => d[0]);
      A.joy(16); await wait(150); A.joy(0); await wait(600); uhr = hat(A, 2).map(d => d[0]);
      B.send(3, [0]); await bis(() => hat(A, 2).at(-1)[0] === 0, 'Start, sobald das Foto fertig ist'); fertig = true;
      const st = () => hat(A, 1).at(-1); assert.equal(st()[9], 8); B.send(4); await bis(() => st()[9] === 2, 'C64-Spieler aus'); if (!zu) await new Promise(o => em.on('close', o));
    } });
  assert.equal(r.code, 0, r.log); assert(fertig); assert.deepEqual(frueh.slice(0, 3), [60, 59, 58]); assert(uhr.at(-1) >= 50, 'zweites Feuer kuerzt nichts ab: ' + uhr);
});
