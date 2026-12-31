const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), os = require('os'), { execFileSync, spawn } = require('child_process');
const { e2e } = require('../tools/e2e.js'), R = path.join(__dirname, '..'), { pruefe } = require('../server/apps/decks.js'), T = fs.mkdtempSync(path.join(os.tmpdir(), 'decks-'));
test.after(() => { const S = require('../server/server.js'); S.srv.close(); S.srv.closeAllConnections(); S.c64srv.close(); fs.rmSync(T, { recursive: true, force: true }); setTimeout(() => process.exit(process.exitCode || 0), 1500).unref(); });
execFileSync('python3', ['tools/build.py', 'decks'], { cwd: R });
const NAMEN = ['dusk', 'finale', 'uhrwerk', 'riff', 'frost', 'ember', 'blutmond', 'swamp'], lied = n => fs.readFileSync(`${R}/apps/decks/sid/${n}.sid`);
// kleine PSID aus Maschinencode; Vorgaben ueberschreiben Kopffelder
function psid({ magic = 'PSID', v = 2, off = 0x7c, load = 0x1000, init = 0x1000, play = 0x1003, n = 1, s = 1, speed = 0, name = 'TEST', flags = 0x14, sid2 = 0, code = [0x4c, 6, 0x10, 0x4c, 7, 0x10, 0x60, 0x60] } = {}) {
  const h = Buffer.alloc(0x7c); h.write(magic, 0, 'latin1'); [v, off, load, init, play, n, s].forEach((x, i) => h.writeUInt16BE(x, 4 + 2 * i)); h.writeUInt32BE(speed, 18); h.write(name, 22, 'latin1'); h.writeUInt16BE(flags, 0x76); h[0x7a] = sid2; return Buffer.concat([h, Buffer.from(code)]);
}
const emu = (args) => new Promise((ok, no) => { const p = spawn(R + '/emu/u64', args); let o = ''; p.stdout.on('data', x => o += x); p.stderr.on('data', x => o += x); p.on('close', c => c ? no(new Error('Emulator ' + c + ' ' + o)) : ok(o)); });
const protokoll = f => { const F = new Map(); for (const l of fs.readFileSync(f, 'latin1').split('\n')) { const a = l.split(/\s+/); if (a.length < 5 || a[2] !== '0') continue; const k = +a[0]; if (!F.has(k)) F.set(k, []); F.get(k).push(a[3] + a[4]); } return F; };
test('Kopfpruefung: nur PSID fuer PAL mit einem SID', () => {
  for (const n of NAMEN) assert.equal(pruefe(lied(n)), null, n); assert.equal(pruefe(psid()), null);
  for (const [b, t] of [[Buffer.alloc(10), /keine SID/], [Buffer.alloc(500), /keine SID/], [psid({ magic: 'RSID' }), /RSID/], [psid({ v: 3, sid2: 0x42 }), /zwei SIDs/], [psid({ flags: 0x18 }), /NTSC/], [psid({ play: 0 }), /eigene Faust/], [psid({ off: 9 }), /kaputt/], [psid({ n: 0 }), /kaputt/], [psid({ s: 5 }), /kaputt/],
    [psid({ load: 0xfffe }), /passt nicht/], [psid({ load: 0x100 }), /passt nicht/], [psid({ load: 0, code: [0, 16] }), /leer/], [Buffer.concat([psid(), Buffer.alloc(65536)]), /64 KB/]]) assert.match(String(pruefe(b)), t);
});
test('Deck spielt bei normalem Tempo genau dieselben Register wie das Lied selbst', { timeout: 90000 }, async () => {
  await Promise.all([1, 3, 6].map(async i => {
    const b = lied(NAMEN[i]), m = Buffer.alloc(0x10000); b.copy(m, 0x1000, 126); Buffer.from([0x78, 0xa9, 0x35, 0x85, 1, 0xa9, 0, 0x20, 0, 0x10, 0xa9, 0x80, 0xcd, 0x12, 0xd0, 0xd0, 0xfb, 0x20, 3, 0x10, 0xa9, 0x80, 0xcd, 0x12, 0xd0, 0xf0, 0xfb, 0x4c, 0x0a, 0xc0]).copy(m, 0xc000);
    Buffer.from([0x0b, 8, 10, 0, 0x9e, 0x32, 0x30, 0x36, 0x31, 0, 0, 0, 0x4c, 0, 0xc0]).copy(m, 0x801); const f = `${T}/${i}`; fs.writeFileSync(f + '.prg', Buffer.concat([Buffer.from([1, 8]), m.subarray(0x801, 0xd000)]));
    const L = ['100 fire', '106 none', '150 fire', '156 none']; let t = 300; for (let k = 0; k < i; k++, t += 10) L.push(`${t} key:F1`, `${t + 3} none`); t += 60; L.push(`${t} key:1`, `${t + 3} none`); fs.writeFileSync(f + '.txt', L.join('\n') + '\n');
    await Promise.all([emu([f + '.prg', '1500', '-sid', f + '.a']), emu([R + '/dist/decks.prg', String(t + 1100), '-c64u', '-reufast', '-i', f + '.txt', '-sid', f + '.b'])]); const A = protokoll(f + '.a'), B = protokoll(f + '.b');
    const a = Array.from({ length: 1490 }, (_, k) => (A.get(k) || []).join()), d = Array.from({ length: 950 }, (_, k) => (B.get(t + 100 + k) || []).join()); let off = -1; for (let o = 0; o < 400 && off < 0; o++) if (d.slice(0, 50).every((x, k) => x === a[o + k])) off = o;
    assert(off >= 0, NAMEN[i] + ': kein gemeinsamer Anfang'); assert.deepEqual(d.map((x, k) => x === a[off + k] ? 0 : 1).reduce((x, y) => x + y), 0, NAMEN[i] + ': Bilder weichen ab');
  }));
});
test('Two Decks: Handys legen auf, laden hoch, wuenschen', { timeout: 90000 }, async () => {
  let a, b, c, r1, r2, r3, bad = [], S = {};
  const r = await e2e({ app: 'decks', frames: 2150, shots: [700, 1000, 1400, 1700, 2000, 2140], out: process.env.SHOT, args: ['-reufast'], input: '100 fire\n106 none\n150 fire\n156 none\n', phones: async ({ room, join, wait, em }) => {
    await wait(5500); a = await join('ANNA'); b = await join('BERT'); c = await join('CARL'); await wait(1500);
    const st = p => p.ev.filter(e => e.t === 'ev' && e.k === 1).map(e => e.d).at(-1), op = (p, ...x) => p.send(21, x), bis = async (f, t = 9000) => { for (const z = Date.now(); Date.now() - z < t; await wait(60)) if (f()) return true; return false; };
    const eigen = Buffer.from(lied('riff')); eigen.fill(0, 22, 54); eigen.write('Annas Lied', 22, 'latin1');
    r1 = await a.upload('sid', eigen, {}); r2 = await c.upload('sid', psid({ magic: 'RSID' }), {}); r3 = await c.upload('bild', Buffer.alloc(9), {}); a.send(21, [99, 1]); a.send(21, Array(500).fill(7)); c.send(21, [0, 0]); c.send(20, [77]); await wait(1200);
    op(a, 12, 8); op(b, 12, 4); S.lied = await bis(() => st(a) && st(a)[2] >= 2 && st(a)[3] === 8 && st(b) && st(b)[2] >= 2 && st(b)[3] === 4); await wait(2600); if (!st(a)[1]) op(a, 0, 0); if (!st(b)[1]) op(b, 0, 0); op(b, 8, 16);
    S.bpm = await bis(() => (st(a)[4] | st(a)[5] << 8) && (st(b)[4] | st(b)[5] << 8)); S.a = st(a); S.b = st(b); op(b, 2, 0); op(b, 7, 240); op(a, 4, 1); op(a, 5, 200); await wait(1500); S.a2 = st(a); S.b2 = st(b);
    for (const v of [40, 90, 200, 160, 30]) { op(a, 9, v); await wait(120); } op(a, 10, 0); await wait(400); S.a3 = st(a); c.send(20, [6]); await wait(300); op(a, 13, 0); S.wunsch = await bis(() => st(a)[3] === 6, 5000);
    // was erst beim Abspielen auffaellt, meldet der C64: Mehrfachtempo, gesampelte Klaenge, Endlosschleife
    const code = (i, p) => [0x4c, 6, 0x10, 0x4c, 6 + i.length, 0x10, ...i, ...p];
    for (const [n, x] of [['TEMPO', code([0xa9, 0x20, 0x8d, 5, 0xdc, 0x60], [0x60])], ['DIGI', code([0x60], [0xa2, 9, 0x8e, 0x18, 0xd4, 0xca, 0xd0, 0xfa, 0x60])], ['ENDLOS', code([0x60], [0x4c, 7, 0x10])]]) { const [s] = await c.upload('sid', psid({ name: n, code: x, speed: n === 'TEMPO' ? 1 : 0 }), {}); assert.equal(s, 200); const k = 9 + bad.length; await wait(900); op(a, 12, k); let e; await bis(() => e = a.ev.find(e => e.t === 'ev' && e.k === 2 && e.d[0] === k), 5000); bad.push(e ? e.d[1] : 0); }
    await new Promise(o => em.on('close', o));
  } });
  if (process.env.LOG) console.log(JSON.stringify(S), r1, r2, r3, bad); assert.equal(r.code, 0, r.log.slice(-2000));
  assert.equal(r1[0], 200); assert.equal(r2[0], 400); assert.match(r2[1], /RSID/); assert.equal(r3[0], 400); assert(S.lied, 'eigene Datei liegt auf'); assert(S.bpm, 'Takt gefunden');
  assert(Math.abs((S.a[4] | S.a[5] << 8) - 1071) < 5, 'BPM A'); assert(Math.abs((S.b[4] | S.b[5] << 8) - 1500) < 5, 'BPM B'); assert.equal(S.b2[12], 1, 'Sync'); assert.equal(S.b2[14], 240, 'Filter'); assert.equal(S.b2[13], 16, 'Ueberblender'); assert.equal(S.a2[10], 2, 'Stimme stumm'); assert.equal(S.a2[15], 256 - 56, 'Tempo'); assert(S.wunsch, 'Wunsch von CARL'); assert.deepEqual(bad, [6, 8, 9]);
  const L = c.ev.filter(e => e.t === 'ev' && e.k === 40).at(-1).d; assert(L.some(e => e.name === 'Annas Lied' && e.von === 'ANNA')); assert(!c.ev.some(e => e.t === 'ev' && e.k === 1), 'nur zwei Handys sind Pulte');
});
