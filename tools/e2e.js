// Ende-zu-Ende: echter Server + Emulator (Echtzeit) + Test-Handys.   const { e2e } = require('../tools/e2e.js')
// await e2e({ app:'ratten', frames:900, shots:[300,600], input:'100 fire\n106 none\n', out:'/pfad/bild.png', args:[], phones: async ({ room, join, wait }) => { const p = await join('ANNA'); p.joy(16) } })
const { spawn, execFileSync } = require('child_process'), fs = require('fs'), os = require('os'), path = require('path');
async function e2e({ app, frames = 900, shots = [], input = '100 fire\n106 none\n', out, args = [], phones = async () => {} }) {
  const R = path.join(__dirname, '..'), d = fs.mkdtempSync(path.join(os.tmpdir(), 'kauz-')), H = 20000 + (process.pid % 20000) * 2, C = H + 1;
  process.env.HTTP_PORT = H; process.env.C64_PORT = C; if (!process.env.DATA_DIR) process.env.DATA_DIR = d + '/data';
  const S = require('../server/server.js'), { Phone, wait } = require('./phone.js');
  fs.writeFileSync(d + '/a.prg', S.patchPrg(fs.readFileSync(`${R}/dist/${app}.prg`), '127.0.0.1')); fs.writeFileSync(d + '/i.txt', input);
  const a = [d + '/a.prg', String(frames), '-rt', ...(process.env.KAUZ_U64 ? ['-uciwait'] : ['-c64u']), '-kbslow', '4', '-i', d + '/i.txt', '-o', d + '/s', ...(shots.length ? ['-s', shots.join(',')] : []), ...args];
  const em = spawn(R + '/emu/u64', a); let log = ''; em.stdout.on('data', x => log += x); em.stderr.on('data', x => log += x); const end = new Promise(r => em.on('close', r));
  let room; for (let i = 0; i < 200 && !room; i++) { await wait(25); room = [...S.rooms.values()][0]; } if (!room) { em.kill(); throw new Error('Kein Raum. ' + log); }
  const ps = [], join = async n => { const p = new Phone(room.code, 'localhost:' + H, n); await p.ready; ps.push(p); return p; }; let err;
  try { await phones({ room, join, wait, em }); } catch (e) { err = e; } const code = await end; ps.forEach(p => p.close());
  if (out && shots.length) execFileSync('python3', ['-c', `import sys,glob,re\nfrom PIL import Image\nF=sorted(glob.glob(sys.argv[1]+'/s_*.ppm'),key=lambda p:int(re.findall(r'_(\\d+)\\.',p)[-1]));I=[Image.open(f) for f in F];c=min(4,len(I));w,h=I[0].size;o=Image.new('RGB',(w*c,h*((len(I)+c-1)//c)));[o.paste(x,(i%c*w,i//c*h)) for i,x in enumerate(I)];o.save(sys.argv[2])`, d, out]);
  if (err) throw err; return { code, log, room, dir: d };
}
module.exports = { e2e };
