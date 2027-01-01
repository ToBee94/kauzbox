const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), { execFileSync } = require('child_process');
const { e2e } = require('../tools/e2e.js'), R = path.join(__dirname, '..');
test.after(() => { const S = require('../server/server.js'); S.srv.close(); S.srv.closeAllConnections(); S.c64srv.close(); setTimeout(() => process.exit(process.exitCode || 0), 1500).unref(); });
const lbl = n => { const m = fs.readFileSync(R + '/dist/idiots.lbl', 'latin1').match(new RegExp(`^al ([0-9A-F]+) \\.${n}$`, 'm')); assert(m, 'Marke ' + n); return m[1].slice(-4); };
const mem = (log, a, f) => { const m = log.match(new RegExp(`mem ${a} frame ${f}:((?:\\s+(?:[0-9A-F]{6}|[0-9A-F]{2}(?![0-9A-F])))+)`, 'i')); assert(m, `Speicher ${a}@${f}`); return m[1].trim().split(/\s+/).filter(x => x.length === 2).map(x => parseInt(x, 16)); };
test('Sixteen Idiots: 16 Handys, Gesichter, eine Runde', { timeout: 90000 }, async () => {
  execFileSync('python3', ['tools/build.py', 'idiots'], { cwd: R });
  const A = { kind: 16, self: 16, sco: 16, plc: 16, frm: 1, game: 1, round: 1 }, F = [780, 950, 1050, 1980], args = [];
  for (const [k, n] of Object.entries(A)) { A[k] = [lbl(k), n]; for (const f of F) args.push('-m', `${A[k][0]}:${n}@${f}`); } for (const f of F) args.push('-m', `9300:200@${f}`, '-m', `9500:200@${f}`);
  const N = ['ANNA', 'BERT', 'CARLA', 'DIRK', 'EMIL', 'FRIEDA', 'GUSTAV', 'HANNA', 'IGOR', 'JULE', 'KLAUS', 'LOTTE', 'MAX', 'NINA', 'OLAF', 'PAULA'], P = [], bild = Buffer.alloc(200, 0xaa); let leer;
  const r = await e2e({ app: 'idiots', frames: 2000, shots: [720, 950, 1300, 1980], out: process.env.SHOT, args, input: '100 fire\n106 none\n240 fire\n246 none\n',
    phones: async ({ join, wait, room, em }) => {
      await wait(6500); for (const n of N) P.push(await join(n));
      assert.equal((await P[3].upload('face03', bild))[0], 200); assert.equal((await P[5].upload('face05', bild))[0], 200);
      assert.equal((await P[4].upload('face03', bild))[0], 400, 'fremdes Gesicht abgelehnt'); assert.equal((await P[4].upload('face04', Buffer.alloc(5000)))[0], 400, 'falsche Laenge abgelehnt');
      await wait(5000); P[5].send(2); await wait(300); leer = [room.uploads.has('face03'), room.uploads.has('face05')];
      P[0].joy(16); await wait(200); P[0].joy(0); await wait(4500);
      const t = setInterval(() => P.forEach((p, i) => p.joy(i < 2 ? 0 : [1, 2, 4, 8, 5, 6, 9, 10][Math.random() * 8 | 0] | (Math.random() < .3 ? 16 : 0))), 300);
      await new Promise(o => em.on('close', o)); clearInterval(t);
    } });
  assert.equal(r.code, 0, r.log); const g = (k, f) => mem(r.log, A[k][0], f);
  assert.deepEqual(leer, [true, false], 'Loeschen entfernt das Bild vom Server');
  assert(g('kind', 950).every(k => k === 1), 'alle 16 Plaetze sind Handys: ' + g('kind', 950)); assert.equal(g('self', 950)[3], 1); assert.equal(g('self', 950)[5], 0, 'geloeschtes Gesicht ist wieder die Vorgabe');
  const f3 = mem(r.log, '9300', 950); assert(f3.includes(0xaa) && f3.every(b => (b & ~0xaa) === 0), 'Selfie im C64, nur im Oval'); assert(mem(r.log, '9500', 950).some(b => (b & 0x55) !== 0), 'Vorgabegesicht');
  const d = (g('frm', 1050)[0] - g('frm', 950)[0] + 256) & 255; assert(d >= 95, '50 Bilder je Sekunde mit 16 Gesichtern: ' + d + ' von 100');
  // Runde 1 laeuft noch: jemand hat schon einen Platz. Oder sie ist vorbei: dann gab es Punkte (die Plaetze sind zu Beginn von Runde 2 wieder leer).
  const rd = g('round', 1980)[0], plc = g('plc', 1980), sco = g('sco', 1980), stand = `Runde ${rd}, Plaetze ${plc}, Punkte ${sco}`; console.log(stand);
  if (rd > 0) assert.deepEqual([...sco].sort((a, b) => b - a), [10, 8, 6, 5, 4, 3, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0], 'Wertung nach Runde 1: ' + stand);
  else assert(plc.some(p => p > 1), 'jemand ist raus: ' + stand); const s = P[7].ev.filter(e => e.t === 'ev' && e.k === 1); assert(s.length > 10 && s.at(-1).d.length === 10, 'Stand am Handy');
  console.log('Bilder in 100 Rasterbildern bei 16 Gesichtern:', d);
});
