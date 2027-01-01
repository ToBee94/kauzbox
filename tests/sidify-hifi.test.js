'use strict';
// SIDIFY mit Ultimate Audio: das Handy packt Gesang und Original, der C64 entpackt sie und gibt sie ueber den 16-Bit-Sampler aus. Verglichen wird, was wirklich herauskommt.
const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), os = require('os'), { execFileSync } = require('child_process');
const R = path.join(__dirname, '..'), FS = 32000, N = Math.floor(FS * 24 / 2560) * 2560;
const modul = () => import('data:text/javascript;base64,' + fs.readFileSync(path.join(R, 'server/public/apps/sidify-noten.js')).toString('base64'));
function lied() {                                                           // gesungene Linie in der Mitte, Klang links und rechts, Bass, Schlaege
  const L = new Float32Array(N), Q = new Float32Array(N), M = [69, 72, 71, 67, 74, 72, 69, 64], B = [33, 41, 36, 43]; let p = 0, b = 0, l = 0, r = 0, z = 1;
  for (let i = 0; i < N; i++) { const t = i / FS, k = Math.floor(t * 2), u = t * 2 - k, f = 440 * 2 ** ((M[k % 8] - 69) / 12) * (1 + .006 * Math.sin(35 * t)), g = 440 * 2 ** ((B[(k >> 2) % 4] - 69) / 12), e = Math.min(1, u * 20, (1 - u) * 10); p += f / FS; b += g / FS; l += g * 4 / FS; r += g * 6 / FS; z = z * 16807 % 2147483647; let v = 0; for (let h = 1; h < 8; h++) v += Math.sin(2 * Math.PI * h * p) / h; const s = (z / 1073741823 - 1) * Math.exp(-u * 30) * .25, m = .12 * e * v + .2 * Math.sin(2 * Math.PI * b) + s; L[i] = m + .12 * Math.sin(2 * Math.PI * l) + .04 * Math.sin(6 * Math.PI * l); Q[i] = m + .12 * Math.sin(2 * Math.PI * r); }
  return [L, Q];
}
test('Der C64 spielt Gesang und Original ueber den Sampler', { timeout: 120e3 }, async () => {
  const m = await modul(), [L, Q] = lied(), k = m.alles32(L, Q, true), bl = N / 512, w = path.join(os.tmpdir(), `sidify-hifi-${process.pid}.wav`); assert.equal(k.horig.length, bl * 392); assert.equal(k.hgesang.length, bl * 132); assert.equal((k.bytes.length / 40 - 1) * 160, bl * 128, 'Noten und Klang gleich lang');
  execFileSync('python3', ['tools/build.py', 'sidify'], { cwd: R }); const { e2e } = require('../tools/e2e.js'), marke = {}; let p;
  await e2e({ app: 'sidify', frames: 2150, shots: [1000, 1700], input: '100 fire\n106 none\n150 fire\n156 none\n', out: process.env.BILD || path.join(os.tmpdir(), 'sidify-hifi.png'), args: ['-ua', '-w', w], phones: async ({ join, wait }) => {
    p = await join('ANNA'); const st = () => p.ev.filter(x => x.t === 'ev' && x.k === 1).map(x => x.d).pop(), bis = async (f, ms, t) => { const e = Date.now() + ms; while (Date.now() < e) { const s = st(); if (s && f(s)) return s; await wait(30); } assert.fail('Zeit abgelaufen: ' + t + ' ' + st()); };
    await bis(s => s[4] === 1, 15e3, 'Demo'); assert.equal(st()[24] & 1, 1, 'Sampler erkannt'); assert.equal((await p.upload('hgesang', Buffer.from(k.hgesang), { nr: 'q' }))[0], 400, 'Klang ohne Noten');
    assert.equal((await p.upload('noten', Buffer.from(k.bytes), { nr: 'a', titel: 'Hifi.mp3' }))[0], 200); assert.equal((await p.upload('hgesang', Buffer.from(k.hgesang.subarray(1)), { nr: 'a' }))[0], 400, 'krumme Laenge');
    for (const [a, b] of [['hgesang', k.hgesang], ['horig', k.horig]]) assert.equal((await p.upload(a, Buffer.from(b), { nr: 'a' }))[0], 200);
    await bis(s => s[0] === 2 && s[21] >= 0x20, 12e3, 'Gesang setzt von selbst ein'); const v = st()[24] >> 1; p.send(10, [13]); await bis(s => s[24] >> 1 === v + 1, 3e3, 'Gesang lauter'); await bis(s => s[23] === 6, 20e3, 'Original spielbar');
    p.send(10, [9]); await bis(s => s[0] === 2 && s[22] === 1, 3e3, 'Gesang auch mit einem SID'); p.send(10, [9]); p.send(10, [11]); await bis(s => s[0] === 1, 3e3, 'Original'); await wait(4000); p.send(10, [8]); await bis(s => !s[4], 3e3, 'Pause'); await wait(400); p.send(10, [8]); await wait(2500); p.send(10, [5]); await wait(2500); p.send(10, [10]); await bis(s => s[0] === 0, 3e3, 'SID');
  } });
  const b = fs.readFileSync(w), rate = b.readUInt32LE(24), x = new Int16Array(b.buffer.slice(b.byteOffset + 44, b.byteOffset + b.length - (b.length - 44) % 4)), ton = new Int16Array(x.length >> 1), n = x.length >> 1; for (let i = 0; i < n; i++) ton[i] = x[2 * i]; fs.unlinkSync(w);
  // in jedem Fenster die beste Stelle im Original suchen: grob ueber 4 kHz, dann fein
  const T = 1600, mit = a => { const o = new Float32Array(a.length >> 3); for (let i = 0; i < o.length; i++) { let s = 0; for (let j = 0; j < 8; j++) s += a[8 * i + j]; o[i] = s / 8; } return o; }, grob = mit(L); const aus = (s, f, l) => Float32Array.from({ length: l }, (_, i) => { const q = s * rate + i * rate / f, j = Math.floor(q); return ton[j] + (ton[j + 1] - ton[j]) * (q - j); }), co = (a, c, o) => { let s = 0, u = 0, v = 1e-9; for (let i = 0; i < a.length; i++) { const y = c[o + i] || 0; s += a[i] * y; u += a[i] * a[i]; v += y * y; } return s / Math.sqrt(u * v + 1e-9); };
  const g = []; for (let s = 11; s < n / rate - .3; s += .4) { const f = aus(s, FS * .99903, T), a = mit(f); let q = -1, o = 0; for (let i = 0; i < grob.length - T / 8; i++) { const c = co(a, grob, i); if (c > q) { q = c; o = i; } } for (let i = o * 8 - 12; i <= o * 8 + 12; i++) q = Math.max(q, co(f, L, i)); g.push([s, o / 4000, q]); }
  const gut = g.filter(a => a[2] > .97); console.log('Fenster wie das Original:', gut.length, gut.map(a => a[0].toFixed(1) + '>' + a[1].toFixed(2)).join(' ')); assert.ok(gut.length >= 16, `nur ${gut.length} Fenster klingen wie das Original`); assert.ok(gut.some(a => a[1] < 2), 'von vorn');
});
test.after(() => setTimeout(() => process.exit(process.exitCode || 0), 200));
