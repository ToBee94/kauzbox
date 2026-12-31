'use strict';
// SIDIFY: ein Handy laedt ein kuenstliches Lied hoch, der C64 muss Bass und Melodie selbst erkennen.
const test = require('node:test'), assert = require('node:assert'), path = require('path'), os = require('os'), { execFileSync } = require('child_process');
const R = path.join(__dirname, '..'), FS = 8000, hz = m => 440 * 2 ** ((m - 69) / 12);
const MEL = [72, 76, 79, 76, 74, 77, 81, 77, 71, 74, 79, 74, 72, 76, 72, 67], BAS = [36, 41, 43, 36], AKK = [[60, 64, 67], [60, 65, 69], [59, 62, 67], [60, 64, 67]];
function song() {                                                           // 8 Sekunden, je Note 0,5 s
  const n = 8 * FS, x = new Float64Array(n), ton = (a, l, m, v, ob, dec) => { for (let i = 0; i < l; i++) { const t = i / FS, e = Math.min(1, t / .01, (l - i) / 100) * Math.exp(-t / dec); let s = 0; for (let k = 0; k < ob.length; k++) s += ob[k] * Math.sin(2 * Math.PI * hz(m) * (k + 1) * t); x[a + i] += v * e * s; } };
  MEL.forEach((m, i) => ton(i * 4000, 3900, m, .3, [1, .5, .33, .2], 1)); BAS.forEach((m, i) => [0, 1].forEach(j => ton(i * 16000 + j * 8000, 7800, m, .3, [1, .6, .3, .2], .8))); AKK.forEach((a, i) => a.forEach(m => ton(i * 16000, 15800, m, .09, [1, .3, .1], 3)));
  const o = Buffer.alloc(n); for (let i = 0; i < n; i++) o[i] = Math.max(0, Math.min(255, Math.round(128 + 110 * x[i]))); return o;
}
test('Lied hochladen, erkennen, umschalten', { timeout: 90e3 }, async () => {
  execFileSync('python3', ['tools/build.py', 'sidify'], { cwd: R }); const { e2e } = require('../tools/e2e.js');
  const out = process.env.BILD || path.join(os.tmpdir(), 'sidify-test.png'), ab = [];
  await e2e({ app: 'sidify', frames: 1650, shots: [620, 1000, 1300, 1600], input: '100 fire\n106 none\n150 fire\n156 none\n', out, args: process.env.WAV ? ['-w', process.env.WAV] : [], phones: async ({ join, wait }) => {
    const p = await join('ANNA'), q = await join('BERT'), bis = async (f, ms, t) => { const e = Date.now() + ms; while (Date.now() < e) { const s = p.ev.filter(m => m.t === 'ev' && m.k === 1).map(m => m.d).pop(); if (s && f(s)) return s; await wait(40); } assert.fail('Zeit abgelaufen: ' + t); };
    assert.equal((await p.upload('song', Buffer.alloc(3000)))[0], 400, 'zu kurz wird abgelehnt'); assert.equal((await p.upload('quatsch', Buffer.alloc(30000)))[0], 400);
    await bis(s => s[4] === 1 && s[5] >= 1, 15e3, 'Demo spielt');
    assert.equal((await p.upload('song', song(), { titel: 'Testlied_Eins.mp3' }))[0], 200); await bis(s => s[20] >= 0x20 && s[21] === s[20], 12e3, 'Lied laeuft'); p.ev.length = 0;
    await wait(8800); ab.push(...p.ev.filter(m => m.t === 'ev' && m.k === 1).map(m => m.d));
    q.send(10, [1]); await bis(s => s[0] === 1, 3e3, 'Original'); q.send(10, [2]); await bis(s => s[1] === 1, 3e3, 'Klang'); q.send(10, [3]); await bis(s => s[2] === 13, 3e3, 'Tonart'); q.send(10, [1]); await bis(s => s[0] === 0, 3e3, 'SID');
  } });
  const folge = i => ab.map(d => d[7 + i]).filter((v, j, a) => v && v !== a[j - 1]), mel = folge(1), bas = folge(0);
  let k = 0; for (const n of mel) if (n === MEL[k]) k++; console.log('Melodie', mel.join(' '), '| Bass', bas.join(' '), '| Treffer', k);
  assert.ok(k >= 14, `Melodie: ${k} von 16 Noten in Reihenfolge`); for (const b of [36, 41, 43]) assert.ok(bas.includes(b), 'Bass ' + b);
  const v = ab.filter(d => d[8]).length, gut = ab.filter(d => MEL.includes(d[8])).length; assert.ok(gut / v > .85, `falsche Melodietoene: ${v - gut} von ${v}`);
});
test.after(() => setTimeout(() => process.exit(process.exitCode || 0), 200));
