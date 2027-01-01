'use strict';
// KAUZBOX-SERVER: HTTP + WebSocket fuer Handys, TCP fuer C64 Ultimate. Beschreibung: docs/PROTOKOLL.md
const http = require('http'), net = require('net'), fs = require('fs'), path = require('path'), crypto = require('crypto');
const { WebSocketServer } = require('ws');
const QRCode = require('qrcode');
const APPS = require('./apps.js');

const HTTP_PORT = +(process.env.HTTP_PORT || 8080), C64_PORT = +(process.env.C64_PORT || 6464);
const PUBLIC_URL = (process.env.PUBLIC_URL || '').replace(/\/+$/, '');     // z.B. https://kauz.example  (fuer den QR-Code)
const C64_HOST = process.env.C64_HOST || '';                                // Adresse, die in die PRG-Dateien geschrieben wird
const DATA = process.env.DATA_DIR || path.join(__dirname, 'data'), DIST = process.env.DIST_DIR || path.join(__dirname, '..', 'dist');
const ROOM_TTL = 30 * 60e3, MAX_ROOMS = 500, MAX_UP = 8 << 20, WINDOW = 6, BLOB = 2048;
fs.mkdirSync(DATA, { recursive: true });

const mods = {};
for (const a of APPS) { try { mods[a.key] = require('./apps/' + a.key + '.js'); } catch (e) { if (e.code !== 'MODULE_NOT_FOUND' || !/apps\/|apps\\/.test(e.message)) throw e; mods[a.key] = {}; } }

// ---------------------------------------------------------------- Zeichen
const UM = { 'Ä': '[', 'Ö': '\\', 'Ü': ']', 'ß': 'SS', 'É': '&' };
function enc(s, n) {                                                        // Text -> C64-Zeichen (ASCII-32)
  const b = [...String(s).toUpperCase()].map(c => UM[c] || c).join('').replace(/[^ !'()*+,\-./0-9:;=?A-Z[\\\]&]/g, '');
  const o = [...b].map(c => c.charCodeAt(0) - 32); return n ? Array.from({ length: n }, (_, i) => o[i] || 0) : o;
}
const COLORS = [7, 13, 10, 14, 3, 5, 8, 4, 1, 2, 15, 12, 6, 9, 11, 7];

// ---------------------------------------------------------------- Raeume
const rooms = new Map(), byToken = new Map();
const ALPH = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
function newRoom() {
  if (rooms.size >= MAX_ROOMS) { sweep(); if (rooms.size >= MAX_ROOMS) return null; }
  let code; do code = Array.from({ length: 4 }, () => ALPH[crypto.randomInt(ALPH.length)]).join(''); while (rooms.has(code));
  const r = { code, token: crypto.randomBytes(8), c64: null, app: null, phones: new Array(16).fill(null), joy: Buffer.alloc(16), joyDirty: false, uploads: new Map(), state: {}, seen: Date.now() };
  rooms.set(code, r); byToken.set(r.token.toString('hex'), r); return r;
}
function closeRoom(r) { for (const p of r.phones) if (p) { try { p.ws && p.ws.close(4001, 'Raum geschlossen'); } catch {} } rooms.delete(r.code); byToken.delete(r.token.toString('hex')); }
function sweep() { const now = Date.now(); for (const r of rooms.values()) if (!r.c64 && now - r.seen > ROOM_TTL) closeRoom(r); }

function send(r, type, payload) {                                           // -> C64
  if (!r.c64 || r.c64.destroyed) return false;
  const p = Buffer.from(payload || []), h = Buffer.from([p.length & 255, p.length >> 8, type]); r.c64.write(Buffer.concat([h, p])); return true;
}
const api = r => ({
  room: r, enc, dataDir: DATA,
  event: (slot, kind, data = []) => send(r, 5, [slot, kind, ...[...data].slice(0, 64)]),           // an den C64
  phone: (slot, kind, data) => { for (const p of r.phones) if (p && p.ws && (slot === 255 || p.slot === slot)) p.ws.send(JSON.stringify({ t: 'ev', k: kind, d: data })); },
  upload: kind => r.uploads.get(kind),                                      // {buf, slot, meta}
});
function pub(r) { return r.phones.filter(Boolean).map(p => ({ slot: p.slot, name: p.name, color: p.color, on: !!p.ws })); }
function phonesAll(r, o) { const s = JSON.stringify(o); for (const p of r.phones) if (p && p.ws) p.ws.send(s); }

// Dateien zum C64: Stuecke zu 2 KB, hoechstens WINDOW unbestaetigt, damit Joystickdaten nie dahinter warten
function sendAsset(r, tag, addr, buf) {
  const s = r.c64; if (!s) return; s.job = { tag, addr, buf, pos: 0, open: 0 }; s.stale = (s.stale || 0) + (s.inflight || 0); s.inflight = 0; pumpAsset(r);
}
function pumpAsset(r) {
  const s = r.c64, j = s && s.job; if (!j) return;
  while (s.inflight < WINDOW && j.pos < j.buf.length) {
    const n = Math.min(BLOB, j.buf.length - j.pos), a = j.addr + j.pos;
    if (a + n > 0xFE0000) { send(r, 8, [j.tag]); s.job = null; return; }
    send(r, 6, Buffer.concat([Buffer.from([j.tag, a & 255, a >> 8 & 255, a >> 16]), j.buf.subarray(j.pos, j.pos + n)])); j.pos += n; s.inflight++;
  }
  if (j.pos >= j.buf.length && s.inflight === 0) { const n = j.buf.length; send(r, 7, [j.tag, n & 255, n >> 8 & 255, n >> 16]); s.job = null; }
}

// ---------------------------------------------------------------- C64 (TCP)
const c64srv = net.createServer(s => {
  s.setNoDelay(true); s.setKeepAlive(true, 20e3); s.inflight = 0; s.stale = 0; let buf = Buffer.alloc(0), room = null;
  const hello = setTimeout(() => { if (!room) s.destroy(); }, 10e3);
  s.on('error', () => {});
  s.on('close', () => { clearTimeout(hello); if (room && room.c64 === s) { room.c64 = null; room.seen = Date.now(); phonesAll(room, { t: 'c64', on: false }); } });
  s.on('data', d => {
    buf = Buffer.concat([buf, d]);
    while (buf.length >= 3) { const n = buf[0] | buf[1] << 8; if (n > 300) { s.destroy(); return; } if (buf.length < 3 + n) break; const t = buf[2], p = buf.subarray(3, 3 + n); buf = buf.subarray(3 + n); try { msg(t, Buffer.from(p)); } catch (e) { console.error('C64', t, e); } }
  });
  async function msg(t, p) {
    if (t === 1) {                                                          // HELLO: Version, Programm, Token
      const app = APPS.find(a => a.id === p[1]); room = byToken.get(p.subarray(2, 10).toString('hex')) || newRoom(); if (!room) { s.destroy(); return; }
      if (room.c64 && room.c64 !== s) room.c64.destroy();
      room.c64 = s; room.app = app ? app.key : null; room.state = {}; room.joy.fill(0); room.seen = Date.now();
      const url = roomUrl(room, s); let q; try { q = QRCode.create(url.toUpperCase().startsWith('HTTP') ? url : url, { errorCorrectionLevel: 'L' }).modules; } catch { q = null; }
      const rows = Buffer.alloc(5 * 33); let size = 0;
      if (q && q.size <= 33) { size = q.size; for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) if (q.get(y, x)) rows[y * 5 + (x >> 3)] |= 128 >> (x & 7); }
      send(room, 1, Buffer.concat([Buffer.from(enc(room.code)), room.token, Buffer.from([size]), rows]));
      for (const ph of room.phones) if (ph) { ph.joy = 0; if (ph.ws) send(room, 2, [ph.slot, ph.color, ...enc(ph.name, 8)]); }
      phonesAll(room, { t: 'app', app: room.app, on: true }); const m = mods[room.app]; if (m && m.onApp) m.onApp(api(room)); return;
    }
    if (!room) return; room.seen = Date.now(); const m = mods[room.app] || {};
    if (t === 2 && p.length >= 2) { const slot = p[0], kind = p[1], d = [...p.subarray(2)]; if (m.onC64 && await m.onC64(api(room), slot, kind, d)) return; api(room).phone(slot, kind, d); return; }
    if (t === 3 && p.length >= 4) {
      const tag = p[0], addr = p[1] | p[2] << 8 | p[3] << 16, name = p.subarray(4).toString('latin1'); let b = null;
      try { b = m.asset ? await m.asset(api(room), name) : null; if (!b && name.startsWith('UPLOAD:')) { const u = room.uploads.get(name.slice(7).toLowerCase()); b = u && u.buf; } } catch (e) { console.error('Datei', room.app, e.message); }
      if (room.c64 !== s) return; if (!b || !b.length) send(room, 8, [tag]); else sendAsset(room, tag, addr, Buffer.from(b)); return;
    }
    if (t === 4) { if (s.stale > 0) s.stale--; else if (s.inflight > 0) s.inflight--; pumpAsset(room); }
  }
});
setInterval(() => { for (const r of rooms.values()) if (r.joyDirty) { r.joyDirty = false; send(r, 4, r.joy); } }, 20).unref();
setInterval(sweep, 60e3).unref();

function roomUrl(r, s) { let b = PUBLIC_URL; if (!b) { let ip = (s && s.localAddress || '127.0.0.1').replace(/^::ffff:/, ''); b = `http://${ip}${HTTP_PORT === 80 ? '' : ':' + HTTP_PORT}`; } return `${b}/${r.code}`; }

// ---------------------------------------------------------------- HTTP
const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2' };
const PUB = path.join(__dirname, 'public');
function file(res, p, type) { fs.readFile(p, (e, b) => { if (e) { res.writeHead(404, { 'content-type': 'text/plain; charset=utf-8' }); res.end('Nicht gefunden'); } else { res.writeHead(200, { 'content-type': type || TYPES[path.extname(p)] || 'application/octet-stream', 'cache-control': 'no-cache', 'x-content-type-options': 'nosniff' }); res.end(b); } }); }
function patchPrg(b, host) {                                                // Serveradresse hinter KAUZHOST: eintragen
  b = Buffer.from(b); const m = Buffer.from('KAUZHOST:', 'latin1').map(c => c - 32), i = b.indexOf(m); if (i < 0) return b;
  const h = Buffer.alloc(48); h.write(host.slice(0, 47), 'latin1'); h.copy(b, i + m.length); b.writeUInt16LE(C64_PORT, i + m.length + 48); return b;
}
const CFG = path.join(__dirname, '..', 'tools', 'kauz.cfg.txt');
function prgHost(req) { const h = C64_HOST || (req.headers.host || '').replace(/:\d+$/, ''); return /^[A-Za-z0-9.-]+$/.test(h) ? h : ''; }
function zip(L) {                                                           // einfaches ZIP ohne Kompression
  const out = [], dir = []; let off = 0;
  for (const [n, b] of L) { const nm = Buffer.from(n), crc = require('zlib').crc32(b), h = Buffer.alloc(30); h.writeUInt32LE(0x04034b50, 0); h.writeUInt16LE(20, 4); h.writeUInt16LE(0x5c21, 12); h.writeUInt32LE(crc, 14); h.writeUInt32LE(b.length, 18); h.writeUInt32LE(b.length, 22); h.writeUInt16LE(nm.length, 26); const d = Buffer.alloc(46); d.writeUInt32LE(0x02014b50, 0); d.writeUInt16LE(20, 4); h.copy(d, 6, 4, 28); d.writeUInt32LE(off, 42); out.push(h, nm, b); dir.push(d, nm); off += 30 + nm.length + b.length; }
  const D = Buffer.concat(dir), e = Buffer.alloc(22); e.writeUInt32LE(0x06054b50, 0); e.writeUInt16LE(L.length, 8); e.writeUInt16LE(L.length, 10); e.writeUInt32LE(D.length, 12); e.writeUInt32LE(off, 16); return Buffer.concat([...out, D, e]);
}
const tries = new Map(); setInterval(() => tries.clear(), 60e3).unref();
function guard(ip) { const n = (tries.get(ip) || 0) + 1; tries.set(ip, n); return n <= 60; }                                          // Raumcodes nicht durchprobieren lassen

const srv = http.createServer((req, res) => {
  const u = new URL(req.url, 'http://x'), p = decodeURIComponent(u.pathname);
  if (req.method === 'POST') {
    const m = p.match(/^\/up\/([A-Z0-9]{4})\/([a-f0-9]{16,64})\/([a-z0-9]{1,16})$/), r = m && rooms.get(m[1]), ph = r && r.phones.find(x => x && x.sid === m[2]);
    if (!ph) { res.writeHead(404); res.end(); req.resume(); return; }
    const c = []; let n = 0; req.on('data', d => { n += d.length; if (n > MAX_UP) { res.writeHead(413); res.end(); req.destroy(); } else c.push(d); });
    req.on('end', async () => {
      if (n > MAX_UP) return; const up = { buf: Buffer.concat(c), slot: ph.slot, meta: Object.fromEntries(u.searchParams) }, md = mods[r.app] || {}; let ok = true, text = '';
      try { if (md.onUpload) { const x = await md.onUpload(api(r), m[3], up); if (typeof x === 'string') { ok = false; text = x; } } if (ok) { r.uploads.set(m[3], up); let t = 0; for (const v of r.uploads.values()) t += v.buf.length; if (t > 24 << 20) { r.uploads.clear(); r.uploads.set(m[3], up); } if (!md.quietUploads) api(r).event(ph.slot, 250, enc(m[3]).slice(0, 16)); } } catch (e) { console.error('Upload', e); ok = false; text = 'Das hat nicht geklappt.'; }
      res.writeHead(ok ? 200 : 400, { 'content-type': 'text/plain; charset=utf-8' }); res.end(text || 'ok');
    }); return;
  }
  if (req.method !== 'GET' && req.method !== 'HEAD') { res.writeHead(405); res.end(); return; }
  if (p === '/' || /^\/[A-Za-z0-9]{4}$/.test(p)) return file(res, path.join(PUB, 'index.html'));
  if (p === '/health') { res.writeHead(200); return res.end('ok'); }
  if (p === '/api/apps') { res.writeHead(200, { 'content-type': 'application/json' }); return res.end(JSON.stringify(APPS.map(a => ({ ...a, prg: fs.existsSync(path.join(DIST, a.key + '.prg')) })))); }
  const g = p.match(/^\/prg\/([a-z]+)\.prg$/);
  if (g && APPS.some(a => a.key === g[1])) return fs.readFile(path.join(DIST, g[1] + '.prg'), (e, b) => {
    if (e) { res.writeHead(404); return res.end('Noch nicht gebaut'); }
    const host = prgHost(req); res.writeHead(200, { 'content-type': 'application/octet-stream', 'content-disposition': `attachment; filename="${g[1]}.prg"` }); res.end(patchPrg(b, host));
  });
  const cf = p.match(/^\/prg\/([a-z]+)\.cfg$/);
  if (cf && APPS.some(a => a.key === cf[1])) return file(res, CFG, 'application/octet-stream');
  if (p === '/kauzbox.zip') { const host = prgHost(req), L = []; for (const a of APPS) { const q = path.join(DIST, a.key + '.prg'); if (fs.existsSync(q)) L.push([a.key + '.prg', patchPrg(fs.readFileSync(q), host)], [a.key + '.cfg', fs.readFileSync(CFG)]); } res.writeHead(200, { 'content-type': 'application/zip', 'content-disposition': 'attachment; filename="kauzbox.zip"' }); return res.end(zip(L)); }
  const f = path.normalize(path.join(PUB, p)); if (!f.startsWith(PUB + path.sep)) { res.writeHead(404); return res.end(); }
  file(res, f);
});

// ---------------------------------------------------------------- Handys (WebSocket)
const wss = new WebSocketServer({ server: srv, path: '/ws', maxPayload: 65536 });
wss.on('connection', (ws, req) => {
  const ip = process.env.TRUST_PROXY ? String(req.headers['x-forwarded-for'] || '').split(',').pop().trim() : req.socket.remoteAddress; let r = null, ph = null, cnt = 0, win = Date.now();
  ws.alive = true; ws.on('pong', () => { ws.alive = true; }); ws.on('error', () => {});
  ws.on('message', raw => {
    const now = Date.now(); if (now - win > 1000) { win = now; cnt = 0; } if (++cnt > 120) return;
    let o; try { o = JSON.parse(raw); } catch { return; } if (!o || typeof o !== 'object') return;
    if (o.t === 'hello' && !ph) {
      if (!guard(ip)) return ws.close(4003, 'Zu viele Versuche'); r = rooms.get(String(o.room || '').toUpperCase()); if (!r) { ws.send(JSON.stringify({ t: 'err', text: 'Diesen Raum gibt es nicht.' })); return ws.close(4004, 'Kein Raum'); }
      const sid = /^[a-f0-9]{16,64}$/.test(o.sid || '') ? o.sid : crypto.randomBytes(16).toString('hex'); ph = r.phones.find(x => x && x.sid === sid);
      if (!ph) { let i = r.phones.indexOf(null); if (i < 0) { i = r.phones.findIndex(x => !x.ws); if (i >= 0) drop(r, r.phones[i]); } if (i < 0) { ws.send(JSON.stringify({ t: 'err', text: 'Der Raum ist voll (16 Handys).' })); return ws.close(4005, 'Voll'); } ph = { sid, slot: i, color: COLORS[i], joy: 0 }; r.phones[i] = ph; }
      else if (ph.ws && ph.ws !== ws) ph.ws.close(4002, 'Anderswo geoeffnet');
      clearTimeout(ph.gone); ph.name = (enc(o.name || '').length ? String(o.name).trim() : 'KAUZ ' + (ph.slot + 1)).slice(0, 8); ph.ws = ws;
      ws.send(JSON.stringify({ t: 'you', slot: ph.slot, color: ph.color, sid, name: ph.name, room: r.code, app: r.app, on: !!r.c64 })); send(r, 2, [ph.slot, ph.color, ...enc(ph.name, 8)]);
      const m = mods[r.app]; if (m && m.onJoin) m.onJoin(api(r), ph.slot); phonesAll(r, { t: 'players', list: pub(r) }); return;
    }
    if (!ph) return; r.seen = now;
    if (o.t === 'joy') { const v = (o.v | 0) & 63; if (r.joy[ph.slot] !== v) { if (r.joyDirty && (v & ~r.joy[ph.slot]) === 0 && (r.joy[ph.slot] & ~v)) { r.joyDirty = false; send(r, 4, r.joy); } r.joy[ph.slot] = v; r.joyDirty = true; } return; }
    if (o.t === 'ev' && Number.isInteger(o.k) && o.k >= 0 && o.k < 250) { const d = Array.isArray(o.d) ? o.d.slice(0, 4096).map(x => x & 255) : [], m = mods[r.app] || {}; Promise.resolve().then(() => m.onEvent && m.onEvent(api(r), ph.slot, o.k, d, o)).then(h => { if (!h) api(r).event(ph.slot, o.k, d); }).catch(e => console.error('Handy', r.app, e)); }
  });
  ws.on('close', () => { if (ph && ph.ws === ws) { ph.ws = null; r.joy[ph.slot] = 0; r.joyDirty = true; const pp = ph, rr = r; ph.gone = setTimeout(() => drop(rr, pp), ph.bleibt || 60e3); ph.gone.unref(); phonesAll(r, { t: 'players', list: pub(r) }); } });
});
function drop(r, p) { if (p.ws || r.phones[p.slot] !== p) return; r.phones[p.slot] = null; for (const [k, v] of r.uploads) if (v.slot === p.slot) r.uploads.delete(k); send(r, 3, [p.slot]); const m = mods[r.app]; if (m && m.onLeave) m.onLeave(api(r), p.slot); phonesAll(r, { t: 'players', list: pub(r) }); }
setInterval(() => { for (const w of wss.clients) { if (!w.alive) { w.terminate(); continue; } w.alive = false; w.ping(); } }, 15e3).unref();

srv.listen(HTTP_PORT, () => console.log(`Handys:  http://localhost:${HTTP_PORT}`)); c64srv.listen(C64_PORT, () => console.log(`C64:     Port ${C64_PORT} (TCP)`));
module.exports = { rooms, patchPrg, srv, c64srv };
for (const sig of ['SIGINT', 'SIGTERM']) process.on(sig, () => process.exit(0));
