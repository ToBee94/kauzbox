const test = require('node:test'), assert = require('node:assert'), path = require('path'), fs = require('fs'), { execFileSync } = require('child_process');
const { e2e } = require('../tools/e2e.js'), R = path.join(__dirname, '..');
test.after(() => setTimeout(() => process.exit(process.exitCode || 0), 300));
test('Sixteen Idiots ohne C64-Spieler: Taste C und Handy', { timeout: 90000 }, async () => {
  const lbl = n => fs.readFileSync(R + '/dist/idiots.lbl', 'latin1').match(new RegExp(`^al ([0-9A-F]+) \\.${n}$`, 'm'))[1].slice(-4); let A, B;
  const r = await e2e({ app: 'idiots', frames: 1150, shots: process.env.SHOT ? [700, 1140] : [], out: process.env.SHOT && process.env.SHOT + '2.png', input: '100 fire\n106 none\n240 fire\n246 none\n600 key:C\n606 none\n900 fire\n906 none\n', args: [500, 700, 1140].flatMap(f => ['-m', `${lbl('kind')}:16@${f}`]),
    phones: async ({ join }) => { A = await join('ANNA'); B = await join('BERT'); A.send(3, [0]); B.send(3, [0]); } });
  assert.equal(r.code, 0, r.log); const kind = f => r.log.match(new RegExp(`frame ${f}:((?:\\s+(?:[0-9A-F]{6}|[0-9A-F]{2}(?![0-9A-F])))+)`, 'i'))[1].trim().split(/\s+/).filter(x => x.length === 2).map(x => parseInt(x, 16)).filter(Boolean).sort().join('');
  assert.equal(kind(500), '11333333'); assert.equal(kind(700), '11', 'nur noch die zwei Handys'); assert.equal(kind(1140), '11', 'auch im Spiel, und die Starttaste macht keinen Mitspieler');
});
