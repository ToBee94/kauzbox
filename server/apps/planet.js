'use strict';
// KAUZPLANET: bebaute Grundstuecke aller Spieler, eine kompakte Datei. Satz = 288 Byte: x, y, 0, 0, Name 12, Besitzer 8, Stand 4, Zeit 4, Zellen 256
const fs = require('fs'), path = require('path'), crypto = require('crypto');
const REC = 288, MAX = 4000, PER_OWNER = 6, PER_ROOM = 24, PACK = 400, MAGIC = Buffer.from('KPL1');
// KAUZSTADT und Umgebung baut jeder C64 selbst (apps/planet/stadt.inc)
const FEST = new Set([[135, 72], [136, 72], [135, 73], [136, 73], [136, 71], [137, 72], [137, 73], [132, 74], [139, 70], [138, 75], [60, 200], [200, 30], [33, 96], [230, 110], [90, 185]].map(([x, y]) => y << 8 | x));
const live = new Map(), roomNew = new Map(), last = new Map();
let P = null, rev = 0, file = '', busy = null, again = false;
function load(api) {
  if (P) return; P = new Map(); file = path.join(api.dataDir, 'planet.dat'); let b; try { b = fs.readFileSync(file); } catch { return; }
  if (!b.subarray(0, 4).equals(MAGIC)) { console.error('planet.dat ist unlesbar, wird beiseitegelegt'); try { fs.renameSync(file, file + '.kaputt-' + Date.now()); } catch {} return; }
  for (let o = 8; o + REC <= b.length; o += REC) { const r = b.subarray(o, o + REC), k = r[1] << 8 | r[0]; P.set(k, { x: r[0], y: r[1], name: Buffer.from(r.subarray(4, 16)), owner: r.toString('hex', 16, 24), rev: r.readUInt32LE(24), t: r.readUInt32LE(28), cells: Buffer.from(r.subarray(32)) }); }
  rev = Math.max(b.readUInt32LE(4), ...[...P.values()].map(p => p.rev), 0);
}
function image() {
  const b = Buffer.alloc(8 + P.size * REC); MAGIC.copy(b); b.writeUInt32LE(rev, 4); let o = 8;
  for (const p of P.values()) { b[o] = p.x; b[o + 1] = p.y; p.name.copy(b, o + 4); b.write(p.owner, o + 16, 'hex'); b.writeUInt32LE(p.rev, o + 24); b.writeUInt32LE(p.t, o + 28); p.cells.copy(b, o + 32); o += REC; } return b;
}
async function save() {                                                      // erst daneben schreiben, dann umbenennen; nie zwei zugleich
  if (busy) { again = true; return busy; }
  busy = (async () => { do { again = false; const t = file + '.neu', h = await fs.promises.open(t, 'w'); try { await h.writeFile(image()); await h.sync(); } finally { await h.close(); } await fs.promises.rename(t, file); } while (again); })().finally(() => { busy = null; });
  return busy;
}
const key = s => crypto.createHash('sha256').update('kauzplanet').update(s).digest('hex').slice(0, 16);
const c64key = api => key(api.room.token), phkey = (api, slot) => { const p = api.room.phones[slot]; return p && key(p.sid); };
const dec = b => [...b].map(c => ({ 59: 'Ä', 60: 'Ö', 61: 'Ü', 6: 'É' })[c] || String.fromCharCode(c + 32)).join('').trim();
// 0 gespeichert 1 besetzt 2 zu viele 3 fehlerhaft 4 voll 5 zu schnell
async function claim(api, who, x, y, name, cells) {
  load(api); if (!(x >= 0 && x < 256 && y >= 0 && y < 256) || cells.length !== 256 || !name.some(c => c) || !who) return 3;
  const k = y << 8 | x, old = P.get(k), now = Date.now(); if (FEST.has(k) || (old && old.owner !== who)) return 1; if (now - (last.get(who) || 0) < 1500) return 5;
  if (!old) {
    if (P.size >= MAX) return 4; let n = 0; for (const p of P.values()) if (p.owner === who) n++; if (n >= PER_OWNER) return 2;
    const day = now / 864e5 | 0, rk = api.room.token.toString('hex'), c = roomNew.get(rk), used = c && c.day === day ? c.n : 0; if (used >= PER_ROOM) return 2; roomNew.set(rk, { day, n: used + 1 });
  }
  if (last.size > 5000) last.clear(); if (roomNew.size > 5000) roomNew.clear(); last.set(who, now);
  P.set(k, { x, y, name: Buffer.from(name), owner: who, rev: ++rev, t: now / 1000 >>> 0, cells: Buffer.from(cells) });
  try { await save(); } catch (e) { console.error('planet.dat', e.message); return 3; }
  for (const [r, a] of live) if (!r.c64 || r.app !== 'planet') live.delete(r); else { a.event(255, 20, []); a.phone(255, 34, [k]); }
  return 0;
}
const TEXT = ['', 'Dieses Grundstück ist schon vergeben.', `Mehr als ${PER_OWNER} Grundstücke gibt es nicht pro Kauz.`, 'Das konnte der Server nicht lesen.', 'Der Planet ist voll.', 'Langsam, der Mörtel ist noch nass.'];
module.exports = {
  quietUploads: true,
  onApp(api) { load(api); live.set(api.room, api); },
  asset(api, name) {                                                         // W + 6 Hexziffern: alles, was neuer ist
    const m = /^W([0-9A-F]{6})$/.exec(name); if (!m) return null; load(api); const from = parseInt(m[1], 16), me = c64key(api);
    const all = [...P.values()].filter(p => p.rev > from).sort((a, b) => a.rev - b.rev), l = all.slice(0, PACK), b = Buffer.alloc(8 + l.length * 272), to = l.length ? l[l.length - 1].rev : from;
    b.writeUIntLE(to & 0xffffff, 0, 3); b.writeUInt16LE(l.length, 3); b[5] = all.length > l.length ? 1 : 0;
    l.forEach((p, i) => { const o = 8 + i * 272; b[o] = p.x; b[o + 1] = p.y; b[o + 2] = p.owner === me ? 1 : 2; p.name.copy(b, o + 4); p.cells.copy(b, o + 16); }); return b;
  },
  async onC64(api, slot, kind, d) {                                          // 10: x, y, Teil 0/1 + 128 Zellen, Teil 2 + Name
    if (kind !== 10) return false; const [x, y, t] = d, s = api.room.state; if (t === 0 || !s.bau || s.bau.x !== x || s.bau.y !== y) s.bau = { x, y, c: Buffer.alloc(256), n: 0 };
    if (t < 2) { if (d.length < 131) return true; Buffer.from(d.slice(3, 131)).copy(s.bau.c, t * 128); s.bau.n |= 1 << t; return true; }
    const b = s.bau; s.bau = null; api.event(255, 21, [t === 2 && b.n === 3 ? await claim(api, c64key(api), x, y, d.slice(3, 15).map(c => c < 64 ? c : 0), b.c) : 3]); return true;
  },
  async onUpload(api, kind, up) {                                            // plot: x, y, 256 Zellen, ?name=
    if (kind !== 'plot') return 'Das gehört nicht auf diesen Planeten.'; if (up.buf.length !== 258) return TEXT[3];
    const name = api.enc(String(up.meta.name || '').trim().slice(0, 12), 12); if (!name.some(c => c)) return 'Das Grundstück braucht einen Namen.';
    const x = up.buf[0], y = up.buf[1], r = await claim(api, phkey(api, up.slot), x, y, name, up.buf.subarray(2)); if (r) return TEXT[r];
    const p = api.room.phones[up.slot]; api.event(up.slot, 22, [x, y, ...name, ...api.enc(p ? p.name : '', 8)]);
  },
  onEvent(api, slot, kind, d) {
    load(api); if (kind === 30) { const me = phkey(api, slot); api.phone(slot, 31, { alle: [...P.values()].map(p => [p.y << 8 | p.x, p.owner === me ? 1 : 0]), fest: [...FEST] }); return true; }
    if (kind === 32 && d.length >= 2) { const p = P.get(d[1] << 8 | d[0]); api.phone(slot, 33, { k: d[1] << 8 | d[0], name: p ? dec(p.name) : '', mein: !!p && p.owner === phkey(api, slot), cells: p ? [...p.cells] : null }); return true; }
    return false;
  },
  _test: { reset() { P = null; rev = 0; last.clear(); roomNew.clear(); } },
};
