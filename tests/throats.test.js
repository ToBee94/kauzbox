'use strict';
// SIX THROATS: ein Handy laedt eine kuenstliche Stimme (A - I - O, 120 bis 150 Hz) hoch, der C64 muss Tonhoehe und Formanten selbst finden.
const test = require('node:test'), assert = require('node:assert'), path = require('path'), os = require('os'), fs = require('fs'), { execFileSync } = require('child_process');
const R = path.join(__dirname, '..'), FS = 8000, V = [[750, 1250, 2550, 120], [290, 2250, 3000, 150], [420, 800, 2550, 135]];
function stimme() {                                                         // je Vokal 0,6 s, davor 0,15 s Stille
  const o = []; for (const [f1, f2, f3, f0] of V) {
    const n = FS * .6, x = new Float64Array(n); let g = 0, ph = 1; for (let i = 0; i < n; i++) { ph += f0 / FS; let p = 0; if (ph >= 1) { ph -= 1; p = 1; } g = g * .92 + p; x[i] = g; }
    let y = x; for (const [f, b] of [[f1, 70], [f2, 90], [f3, 140]]) { const r = Math.exp(-Math.PI * b / FS), c = 2 * r * Math.cos(2 * Math.PI * f / FS), z = new Float64Array(n); for (let i = 0; i < n; i++) z[i] = (1 - c + r * r) * y[i] + c * (z[i - 1] || 0) - r * r * (z[i - 2] || 0); y = z; }
    const m = y.reduce((a, v) => Math.max(a, Math.abs(v)), 0); for (let i = 0; i < 1200; i++) o.push(128); for (let i = 0; i < n; i++) o.push(Math.round(128 + 120 * y[i] / m * Math.min(1, i / 200, (n - i) / 200)));
  } return Buffer.from(o);
}
const lbl = n => { const m = new RegExp(`^al (?:C:)?(\\w+) \\.${n}$`, 'm').exec(fs.readFileSync(R + '/dist/throats.lbl', 'latin1')); return parseInt(m[1], 16); };
test('Stimme hochladen, nachsingen, Akkord vom Handy', { timeout: 80e3 }, async () => {
  execFileSync('python3', ['tools/build.py', 'throats'], { cwd: R }); const { e2e } = require('../tools/e2e.js');
  const out = process.env.BILD || path.join(os.tmpdir(), 'throats-test.png'), END = 1300, vn = lbl('vn').toString(16).padStart(4, '0');
  const r = await e2e({ app: 'throats', frames: END + 10, shots: [260, 640, 900, 1250], input: '100 fire\n106 none\n150 fire\n156 none\n', out, args: ['-m', `8900:900@${END}`, '-m', `${vn}:2@${END}`, ...(process.env.WAV ? ['-w', process.env.WAV] : [])], phones: async ({ join, wait }) => {
    const p = await join('ANNA'), q = await join('BERT'), bis = async (f, ms, t) => { const e = Date.now() + ms; while (Date.now() < e) { const s = p.ev.filter(m => m.t === 'ev' && m.k === 1).map(m => m.d).pop(); if (s && f(s)) return s; await wait(40); } assert.fail('Zeit abgelaufen: ' + t); };
    assert.equal((await p.upload('voice', Buffer.alloc(500)))[0], 400, 'zu kurz wird abgelehnt'); assert.equal((await p.upload('quatsch', Buffer.alloc(9000)))[0], 400);
    await bis(s => s[4] === 1 && s[5] > 30, 12e3, 'Vorfuehrung singt');
    assert.equal((await p.upload('voice', stimme(), { name: 'VON ANNA' }))[0], 200); await bis(s => s[0] === 3 && s[4] === 1 && s[9] === 1, 10e3, 'Stimme singt');
    q.send(10, [5, 0]); await bis(s => s[7] === 5 && s[4] === 1 && s[5] && [5, 9, 0].includes(s[5] % 12) && [5, 9, 0].includes(s[6] % 12) && s[6] > s[5], 5e3, 'F-Dur, zweistimmig');
    q.send(10, [200, 9]); await bis(s => s[7] === 255, 3e3, 'frei'); q.send(11, [2]); await bis(s => s[1] === 1, 3e3, 'Art'); q.send(11, [3]); await bis(s => s[2] === 2, 3e3, 'Quinte'); q.send(11, [99]); q.send(11, [6]); await bis(s => s[12] === 13, 3e3, 'Ton');
  } });
  const mem = {}; let k; for (const z of r.log.split('\n')) { const m = /^mem (\S+) frame/.exec(z); if (m) { k = m[1].toLowerCase(); mem[k] = []; } else if (k && /^[0-9A-F]{6} /.test(z)) mem[k].push(...z.slice(7).trim().split(' ').map(x => parseInt(x, 16))); else k = null; }
  const b = mem['8900'], n = mem[vn][0]; assert.equal(n, Math.floor(stimme().length / 160));
  const med = a => a.sort((x, y) => x - y)[a.length >> 1];
  V.forEach(([f1, f2, , f0], i) => { const z = []; for (let t = Math.round(i * 37.5 + 14); t < i * 37.5 + 32; t++) z.push(b.slice(t * 8, t * 8 + 8));
    const hz = med(z.map(x => x[1] ? 440 * 2 ** (((x[0] + 256 * x[1]) / 256 - 69) / 12) : 0)), a = med(z.map(x => x[2] * 4)), c = med(z.map(x => x[3] * 12)); console.log(`Vokal ${'AIO'[i]}: Ton ${hz.toFixed(1)} (${f0}) F1 ${a} (${f1}) F2 ${c} (${f2})`);
    assert.ok(Math.abs(hz / f0 - 1) < .01); assert.ok(Math.abs(a - f1) < 80, 'F1'); assert.ok(Math.abs(c - f2) < 130, 'F2'); });
});
test.after(() => setTimeout(() => process.exit(process.exitCode || 0), 200));
