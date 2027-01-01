'use strict';
// SIDIFY: 1. Ein Lied mit Bass, Akkorden, Stimme und Schlagzeug: das Handy muss die Noten finden, der C64 muss sie spielen. 2. Ein Lied ohne Partitur: der C64 erkennt Bass und Melodie selbst.
const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), os = require('os'), { execFileSync } = require('child_process');
const R = path.join(__dirname, '..'), FS = 8000, hz = m => 440 * 2 ** ((m - 69) / 12);
const MEL = [72, 76, 79, 76, 74, 77, 81, 77, 71, 74, 79, 74, 72, 76, 72, 67], BAS = [36, 41, 43, 36], AKK = [[60, 64, 67], [60, 65, 69], [59, 62, 67], [60, 64, 67]];
function song() {                                                           // 8 Sekunden, je Note 0,5 s
  const n = 8 * FS, x = new Float64Array(n), ton = (a, l, m, v, ob, dec) => { for (let i = 0; i < l; i++) { const t = i / FS, e = Math.min(1, t / .01, (l - i) / 100) * Math.exp(-t / dec); let s = 0; for (let k = 0; k < ob.length; k++) s += ob[k] * Math.sin(2 * Math.PI * hz(m) * (k + 1) * t); x[a + i] += v * e * s; } };
  MEL.forEach((m, i) => ton(i * 4000, 3900, m, .3, [1, .5, .33, .2], 1)); BAS.forEach((m, i) => [0, 1].forEach(j => ton(i * 16000 + j * 8000, 7800, m, .3, [1, .6, .3, .2], .8))); AKK.forEach((a, i) => a.forEach(m => ton(i * 16000, 15800, m, .09, [1, .3, .1], 3)));
  const o = Buffer.alloc(n); for (let i = 0; i < n; i++) o[i] = Math.max(0, Math.min(255, Math.round(128 + 110 * x[i]))); return o;
}

// Kuenstliche Band, 24 Sekunden, stereo, 16 kHz: jede Note ist bekannt
const BPM = 108, G = 60 / BPM / 4, RA = 16000, FOLGE = [[57, 60, 64], [53, 57, 60], [60, 64, 67], [55, 59, 62]], WURZEL = [33, 41, 36, 43];
const STIMME = [[69, 4], [72, 2], [71, 2], [69, 4], [0, 4], [69, 2], [72, 2], [74, 4], [72, 4], [0, 4], [76, 4], [74, 2], [72, 2], [67, 6], [0, 2], [74, 3], [71, 3], [67, 2], [71, 4], [0, 4]];
function band() {
  const takte = 10, n = Math.floor((takte * 16 * G + .1) * RA), L = new Float32Array(n), R = new Float32Array(n), ob = [], soll = { bass: [], mel: [], akk: [], anfang: .1 }; let z = 12345; const rausch = () => { z = (z * 1103515245 + 12345) & 0x7fffffff; return z / 0x3fffffff - 1; };
  const ton = (s, l, m, v, d, pan, vib, obt) => { const a = Math.round((.1 + s * G) * RA), k = Math.round(l * G * RA * .96); let ph = 0; for (let i = 0; i < k && a + i < n; i++) { const t = i / RA, f = hz(m) * (1 + vib * Math.sin(2 * Math.PI * 5.5 * t) * Math.min(1, t * 4)), e = Math.min(1, t / .008, (k - i) / 200) * Math.exp(-t / d); ph += f / RA; let x = 0; for (let h = 1; h <= obt.length && h * f < 7000; h++) x += obt[h - 1] * Math.sin(2 * Math.PI * h * ph); L[a + i] += v * e * x * (1 - pan); R[a + i] += v * e * x * (1 + pan); } };
  const krach = (s, v, d, hoch, f0) => { const a = Math.round((.1 + s * G) * RA); let l = 0, ph = 0; for (let i = 0; i < d * 5 * RA && a + i < n; i++) { const t = i / RA, r = rausch(), e = Math.exp(-t / d); let x = (hoch ? r - l : 0) * e * v; l = r; if (f0) { ph += f0 * (1 + 2 * Math.exp(-t / .02)) / RA; x += Math.sin(2 * Math.PI * ph) * e * v; } L[a + i] += x; R[a + i] += x; } };
  for (let t = 0; t < takte; t++) { const c = t % 4; for (let s = 0; s < 16; s += 2) ton(t * 16 + s, 2, WURZEL[c], .16, .5, 0, 0, [1, .7, .5, .3, .2]); FOLGE[c].forEach((m, i) => ton(t * 16, 16, m, .045, 3, [-.7, .5, .8][i], 0, [1, .5, .4, .2, .15])); for (let s = 0; s < 16; s++) { soll.bass.push(WURZEL[c]); soll.akk.push([9, 5, 0, 7][c] + (c ? 0 : 12)); } for (const s of [0, 8, 10]) krach(t * 16 + s, .4, .06, false, 50); for (const s of [4, 12]) krach(t * 16 + s, .3, .05, true, 180); for (let s = 2; s < 16; s += 4) krach(t * 16 + s, .12, .015, true, 0); }
  let s = 0; for (let i = 0; s < takte * 16; i++) { const [m, l] = STIMME[i % STIMME.length]; if (m) ton(s, l, m, .11, 2, 0, .008, [1, .8, .6, .5, .3, .2, .1]); for (let j = 0; j < l; j++) soll.mel.push(m); s += l; }
  return { L, R, soll };
}
const modul = () => import('data:text/javascript;base64,' + fs.readFileSync(path.join(R, 'server/public/apps/sidify-noten.js')).toString('base64'));
let fertig; const rechne = async () => { if (!fertig) { const b = band(), m = await modul(); fertig = { ...m.alles(b.L, b.R), soll: b.soll, row: m.ROW }; } return fertig; };
test('Das Handy findet Takt, Tonart, Akkorde, Bass und Melodie', { timeout: 30e3 }, async () => {
  const { bytes, soll, bpm, key, row, gesang } = await rechne(), n = bytes.length / row - 1, z = { bass: 0, mel: 0, akk: 0, okt: 0, falsch: 0 }, zahl = { bass: 0, mel: 0, akk: 0 }; let an = 0, sprung = 0, alt = 0, trom = 0;
  for (let t = 0; t < n; t++) {
    const o = row * (t + 1), s = Math.floor(((t + 2.5) * .02 - .1) / G), x = ((t + 2.5) * .02 - .1) / G - s; if (bytes[o + 3] & 128) { an++; if (alt && Math.abs(bytes[o + 2] - alt) === 12) sprung++; alt = bytes[o + 2]; }
    if (bytes[o + 9]) { const q = Math.round((t * .02 - .1) / G), w = [1, 0, 3, 0, 2, 0, 3, 0, 1, 0, 1, 0, 2, 0, 3, 0][(q % 16 + 16) % 16]; if (w && (bytes[o + 9] === w || w === 1 && bytes[o + 9] === 3)) trom++; else z.falsch++; }
    if (s < 0 || s >= soll.bass.length || x < .15 || x > .85) continue; zahl.bass++; if (bytes[o] === soll.bass[s]) z.bass++; zahl.akk++; if (bytes[o + 4] === soll.akk[s]) z.akk++; if (soll.mel[s]) { zahl.mel++; if (bytes[o + 2] === soll.mel[s]) z.mel++; else if (bytes[o + 2] % 12 === soll.mel[s] % 12) z.okt++; }
  }
  const p = k => z[k] / zahl[k], wahr = STIMME.filter(x => x[0]).length * 2; console.log(`Tempo ${bpm.toFixed(1)} Tonart ${key[1]}/${key[2]} | richtig: Bass ${p('bass').toFixed(2)} Melodie ${p('mel').toFixed(2)} Akkorde ${p('akk').toFixed(2)} | Oktavfehler ${z.okt} Spruenge ${sprung} Anschlaege ${an} (gespielt ${wahr}) Trommel ${trom} richtig ${z.falsch} falsch`);
  assert.ok(Math.abs(bpm - BPM) < 1, 'Tempo'); assert.ok(key[1] === 0 && key[2] === 0 || key[1] === 9 && key[2] === 1, 'Tonart C-Dur oder a-Moll'); assert.ok(p('bass') > .9, 'Bass'); assert.ok(p('mel') > .85, 'Melodie'); assert.ok(p('akk') > .85, 'Akkorde'); assert.ok(sprung <= 1, 'Oktavspruenge'); assert.ok(an < wahr * 1.6, 'kein Flackern'); assert.ok(trom > z.falsch * 4, 'Schlagzeug');
  assert.ok(gesang.length > 170000 && gesang.some(v => v > 180), 'Gesang herausgeloest');
});
test('Der C64 spielt die Partitur, mit Gesang, das Original und ein Lied ohne Partitur', { timeout: 120e3 }, async () => {
  execFileSync('python3', ['tools/build.py', 'sidify'], { cwd: R }); const k = await rechne(), { e2e } = require('../tools/e2e.js'), out = process.env.BILD || path.join(os.tmpdir(), 'sidify-test.png'), ab = [], ohne = [], noten = Buffer.from(k.bytes);
  await e2e({ app: 'sidify', frames: 2900, shots: [900, 1200, 1500, 2600], input: '100 fire\n106 none\n150 fire\n156 none\n', out, args: process.env.WAV ? ['-w', process.env.WAV] : [], phones: async ({ join, wait }) => {
    const p = await join('ANNA'), q = await join('BERT'), st = () => p.ev.filter(m => m.t === 'ev' && m.k === 1).map(m => m.d).pop(), bis = async (f, ms, t) => { const e = Date.now() + ms; while (Date.now() < e) { const s = st(); if (s && f(s)) return s; await wait(40); } assert.fail('Zeit abgelaufen: ' + t + ' ' + st()); };
    const kaputt = Buffer.from(noten); kaputt[k.row * 9] = 200; assert.equal((await p.upload('noten', kaputt, { nr: 'x' }))[0], 400, 'kaputte Noten abgelehnt'); await bis(s => s[4] === 1, 15e3, 'Demo spielt');
    assert.equal((await p.upload('noten', noten, { nr: 'a1', titel: 'Testband.mp3' }))[0], 200); assert.equal((await p.upload('gesang', Buffer.from(k.gesang), { nr: 'b2' }))[0], 400, 'Gesang zu einem anderen Lied');
    await bis(s => s[21] >= 0x20, 12e3, 'Partitur laeuft'); assert.equal(st()[22], 2, 'zwei SIDs'); p.ev.length = 0; assert.equal((await p.upload('gesang', Buffer.from(k.gesang), { nr: 'a1' }))[0], 200); assert.equal((await p.upload('song', Buffer.from(k.gesang), { nr: 'a1' }))[0], 200);
    await wait(9000); ab.push(...p.ev.filter(m => m.t === 'ev' && m.k === 1).map(m => m.d)); await bis(s => s[23] === 6, 12e3, 'Gesang und Original da');
    p.send(10, [12]); await bis(s => s[0] === 2, 3e3, 'mit Gesang'); await wait(1500); p.send(10, [9]); await bis(s => s[0] === 0 && s[22] === 1, 3e3, 'ein SID'); await wait(1000); p.send(10, [9]); p.send(10, [11]); await bis(s => s[0] === 1 && s[22] === 2, 3e3, 'Original'); p.send(10, [10]); await bis(s => s[0] === 0, 3e3, 'SID');
    const vor = st()[21]; assert.equal((await p.upload('song', Buffer.alloc(3000)))[0], 400, 'zu kurz wird abgelehnt'); assert.equal((await p.upload('quatsch', Buffer.alloc(30000)))[0], 400); q.send(10, [2]); await bis(s => s[1] === 1, 3e3, 'Klang'); q.send(10, [3]); await bis(s => s[2] === 13, 3e3, 'Tonart'); q.send(10, [4]);
    assert.equal((await p.upload('song', song(), { titel: 'Testlied_Eins.mp3' }))[0], 200); await bis(s => s[21] >= 0x20 && s[21] !== vor, 12e3, 'Lied ohne Partitur laeuft'); p.ev.length = 0;
    await wait(8800); ohne.push(...p.ev.filter(m => m.t === 'ev' && m.k === 1).map(m => m.d)); p.send(10, [1]); await bis(s => s[0] === 1, 3e3, 'Original ohne Partitur');
  } });
  const folge = (i, x = ab) => x.map(d => d[7 + i]).filter((v, j, a) => v && v !== a[j - 1]), mel = folge(1), wahr = STIMME.map(x => x[0]).filter(Boolean); let i = 0; for (const n of mel) if (n === wahr[i]) i++; console.log('C64 spielt', mel.join(' '), '| Bass', folge(0).join(' '), '| Treffer', i);
  assert.ok(i >= 8, `Melodie auf dem C64: ${i} Noten in Reihenfolge`); for (const b of WURZEL) assert.ok(folge(0).includes(b), 'Bass ' + b);
  const m2 = folge(1, ohne), b2 = folge(0, ohne); let j = 0; for (const n of m2) if (n === MEL[j]) j++; console.log('Selbst erkannt', m2.join(' '), '| Bass', b2.join(' '), '| Treffer', j);
  assert.ok(j >= 14, `Melodie selbst erkannt: ${j} von 16 Noten`); for (const b of [36, 41, 43]) assert.ok(b2.includes(b), 'Bass ' + b);
  const v = ohne.filter(d => d[8]).length, gut = ohne.filter(d => MEL.includes(d[8])).length; assert.ok(gut / v > .85, `falsche Melodietoene: ${v - gut} von ${v}`);
});
test.after(() => setTimeout(() => process.exit(process.exitCode || 0), 200));
