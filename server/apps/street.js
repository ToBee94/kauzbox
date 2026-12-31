// HOME STREET '85: Adresse -> Nominatim -> Overpass -> kleine Binaerkarte fuer die REU (Format wie apps/street/karte.py)
// Umgebung: NOMINATIM_URL, OVERPASS_URL (mehrere mit Komma, der naechste springt ein, wenn einer ausfaellt). Regeln der Dienste: eine Anfrage zur Zeit, hoechstens eine je Sekunde, Zwischenspeicher auf der Platte, neutraler Name.
// Adressen werden nie protokolliert oder gespeichert; auf der Platte liegen nur Karten, benannt nach der auf etwa 100 m gerundeten Koordinate.
const fs = require('fs'), path = require('path');
const NOM = () => process.env.NOMINATIM_URL || 'https://nominatim.openstreetmap.org', OVP = () => (process.env.OVERPASS_URL || 'https://overpass-api.de/api/interpreter,https://overpass.private.coffee/api/interpreter,https://overpass.kumi.systems/api/interpreter').split(',').map(x => x.trim()).filter(Boolean);
const UA = { 'User-Agent': 'kauzbox-server' }, U = 40, RAD = 390, MAXKARTE = 60000;
class Fehler extends Error {}
// ---------------- Anfragen: streng nacheinander, mindestens 1,1 s Abstand
let kette = Promise.resolve(), zuletzt = 0, wartend = 0;
function holen(url, opt, ms) {
  if (wartend >= 6) return Promise.reject(new Fehler('Gerade wollen viele nach Hause. Bitte gleich noch einmal.'));
  wartend++; const p = kette.then(async () => {
    const w = zuletzt + 1100 - Date.now(); if (w > 0) await new Promise(o => setTimeout(o, w)); zuletzt = Date.now();
    let r; try { r = await fetch(url, { ...opt, headers: { ...UA, ...(opt && opt.headers) }, signal: AbortSignal.timeout(ms), redirect: 'error' }); if (!r.ok) { await r.arrayBuffer().catch(() => {}); throw new Fehler(r.status === 429 || r.status === 504 ? 'Der Kartendienst ist überlastet. Bitte in einer Minute noch einmal.' : 'Der Kartendienst antwortet mit einem Fehler.'); }
      const b = await r.arrayBuffer(); if (b.byteLength > 24 << 20) throw new Fehler('Die Karte ist zu groß.'); return JSON.parse(Buffer.from(b).toString('utf8')); }
    catch (e) { if (e instanceof Fehler) throw e; throw new Fehler(e.name === 'TimeoutError' ? 'Der Kartendienst braucht zu lange. Bitte später noch einmal.' : 'Der Kartendienst ist nicht erreichbar.'); }
    finally { zuletzt = Date.now(); }
  }).finally(() => wartend--); kette = p.catch(() => {}); return p;
}
async function overpass(q) {
  let f; for (const u of OVP()) try { return await holen(u, { method: 'POST', body: new URLSearchParams({ data: q }), headers: { 'Content-Type': 'application/x-www-form-urlencoded' } }, 30000); } catch (e) { f = e; }
  throw f || new Fehler('Kein Kartendienst eingestellt.');
}
// ---------------- Rechnen
const hash = n => { n = Math.imul(n ^ n >>> 15, 0x2c1b3c6d); n = Math.imul(n ^ n >>> 12, 0x297a2d39); return (n ^ n >>> 15) >>> 0; };
const flaeche = p => { let a = 0; for (let i = 0; i < p.length; i++) { const [x, y] = p[i], [u, v] = p[(i + 1) % p.length]; a += x * v - u * y; } return a / 2; };
const mitte = p => { const a = flaeche(p); if (Math.abs(a) < 1) return [p.reduce((s, q) => s + q[0], 0) / p.length, p.reduce((s, q) => s + q[1], 0) / p.length]; let x = 0, y = 0; for (let i = 0; i < p.length; i++) { const [a0, b0] = p[i], [a1, b1] = p[(i + 1) % p.length], k = a0 * b1 - a1 * b0; x += (a0 + a1) * k; y += (b0 + b1) * k; } return [x / 6 / a, y / 6 / a]; };
function huelle(p) { const s = [...p].sort((a, b) => a[0] - b[0] || a[1] - b[1]), k = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]), h = q => { const r = []; for (const x of q) { while (r.length > 1 && k(r[r.length - 2], r[r.length - 1], x) <= 0) r.pop(); r.push(x); } r.pop(); return r; }; return h(s).concat(h(s.reverse())); }
// kleinstes Rechteck entlang einer Hauswand: Mitte, Winkel der langen Seite, Laenge, Breite
function rechteck(p) {
  const h = huelle(p); if (h.length < 3) return null; let best = null;
  for (let i = 0; i < p.length && i < 60; i++) { const a = Math.atan2(p[(i + 1) % p.length][1] - p[i][1], p[(i + 1) % p.length][0] - p[i][0]), c = Math.cos(a), s = Math.sin(a); let u0 = 1e9, u1 = -1e9, v0 = 1e9, v1 = -1e9;
    for (const [x, y] of h) { const u = x * c + y * s, v = y * c - x * s; u0 = Math.min(u0, u); u1 = Math.max(u1, u); v0 = Math.min(v0, v); v1 = Math.max(v1, v); } const A = (u1 - u0) * (v1 - v0); if (!best || A < best.A - 1e-6) { const u = (u0 + u1) / 2, v = (v0 + v1) / 2; best = { A, x: u * c - v * s, y: u * s + v * c, a, l: u1 - u0, w: v1 - v0 }; } }
  if (best.w > best.l) { best.a += Math.PI / 2; [best.l, best.w] = [best.w, best.l]; } return best;
}
const ecken = r => { const c = Math.cos(r.a), s = Math.sin(r.a); return [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([u, v]) => [r.x + u * r.l / 2 * c - v * r.w / 2 * s, r.y + u * r.l / 2 * s + v * r.w / 2 * c]); };
function halb(p, nx, ny, d) { const o = []; for (let i = 0; i < p.length; i++) { const a = p[i], b = p[(i + 1) % p.length], da = a[0] * nx + a[1] * ny - d, db = b[0] * nx + b[1] * ny - d; if (da >= 0) o.push(a); if (da * db < 0) { const t = da / (da - db); o.push([a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]); } } return o; }
// Umriss -> hoechstens acht Rechtecke (verwinkelte und sehr lange Haeuser werden geteilt)
function teile(p, tiefe = 0) {
  const r = rechteck(p); if (!r || r.w < 1.5 || r.l < 2) return []; const voll = Math.abs(flaeche(p)) / r.A;
  if ((voll > .78 && r.l < 70) || tiefe === 3) { r.l = Math.min(r.l, 90); r.w = Math.min(r.w, 60); return [r]; }
  const c = Math.cos(r.a), s = Math.sin(r.a), d = r.x * c + r.y * s; let best = null;
  for (const [nx, ny, m, L] of [[c, s, d, r.l], [-s, c, r.y * c - r.x * s, r.w]]) for (const k of r.l >= 70 ? [m] : [m, ...p.slice(0, 24).flatMap(q => { const v = q[0] * nx + q[1] * ny; return [v - .02, v + .02]; }).filter(v => Math.abs(v - m) < L / 2 - 1.5)]) { const a = halb(p, nx, ny, k), b = halb(p, -nx, -ny, -k); if (a.length < 3 || b.length < 3) continue; const ra = rechteck(a), rb = rechteck(b); if (!ra || !rb) continue; const A = ra.A + rb.A + (r.l >= 70 && nx !== c ? 1e6 : 0); if (!best || A < best.A) best = { A, a, b }; }
  return best && (best.A < r.A * .93 || r.l >= 70) ? [...teile(best.a, tiefe + 1), ...teile(best.b, tiefe + 1)] : [r];
}
const zahl = v => { const n = parseFloat(String(v || '').replace(',', '.')); return isFinite(n) ? n : 0; };
// ---------------- Overpass-Antwort -> Modell in Metern um die Adresse
const BREIT = { motorway: 0, trunk: 5, primary: 4.6, secondary: 4.2, tertiary: 3.6, unclassified: 2.8, residential: 2.8, living_street: 2.5, pedestrian: 3, service: 1.8, road: 2.8 };
function modell(j, lat, lon) {
  if (!j || !Array.isArray(j.elements)) throw new Fehler('Der Kartendienst hat Unsinn geschickt.');
  const kx = 111320 * Math.cos(lat * Math.PI / 180), ky = 110574, P = g => (Array.isArray(g) ? g : []).filter(q => q && isFinite(q.lat) && isFinite(q.lon)).slice(0, 2000).map(q => [(q.lon - lon) * kx, (q.lat - lat) * ky]);
  const h = [], s = [], b = [];
  const haus = (g, t, id) => {
    let p = P(g); if (p.length > 1 && Math.hypot(p[0][0] - p[p.length - 1][0], p[0][1] - p[p.length - 1][1]) < .1) p.pop(); if (p.length < 3 || Math.abs(flaeche(p)) < 9) return;
    const art = String(t.building || ''), klein = /garage|shed|carport|hut|roof|kiosk/.test(art); let hoch = zahl(t.height) || (zahl(t['building:levels']) ? zahl(t['building:levels']) * 2.8 + .4 : 0);
    if (!hoch) hoch = klein ? 2.6 : /church|cathedral/.test(art) ? 14 : /apartments|office|commercial|hotel|retail|public|civic/.test(art) ? 11.6 : Math.abs(flaeche(p)) > 350 ? 8.8 : 5.8;
    hoch = Math.max(2.4, Math.min(25, hoch)); const flach = klein || /flat/.test(t['roof:shape'] || '') || hoch > 14 && !/church|cathedral/.test(art);
    for (const r of teile(p)) { const m = Math.hypot(r.x, r.y); if (m < RAD) h.push({ x: +r.x.toFixed(1), y: +r.y.toFixed(1), a: +r.a.toFixed(3), l: +r.l.toFixed(1), w: +r.w.toFixed(1), h: +hoch.toFixed(1), r: flach || r.w > 22 ? 0 : +Math.min(4.6, r.w * .42).toFixed(1), z: hash(id + h.length * 7) & 255 }); }
  };
  for (const e of j.elements) { if (!e || typeof e !== 'object') continue; const t = e.tags || {}, id = +e.id || 0;
    if (e.type === 'node' && t.natural === 'tree') { const [q] = P([e]); if (q && Math.hypot(...q) < RAD) b.push([+q[0].toFixed(1), +q[1].toFixed(1)]); }
    else if (t.building && t.building !== 'no') { if (e.geometry) haus(e.geometry, t, id); else for (const m of Array.isArray(e.members) ? e.members : []) if (m && m.role === 'outer') haus(m.geometry, t, id); }
    else if (e.type === 'way' && BREIT[t.highway] && t.tunnel !== 'yes') { const p = P(e.geometry); if (p.length > 1 && (t.name || t.highway !== 'service')) s.push({ n: String(t.name || '').slice(0, 60), w: BREIT[t.highway], g: t.highway === 'service' ? 0 : 1, p: p.map(q => [+q[0].toFixed(1), +q[1].toFixed(1)]) }); } }
  h.sort((a, c) => a.x * a.x + a.y * a.y - c.x * c.x - c.y * c.y); if (!s.length || h.length < 3) throw new Fehler('Dort kennt die Karte zu wenige Häuser. Bitte eine andere Adresse.');
  return { h: h.slice(0, 1500), s: s.slice(0, 400), b: b.slice(0, 600) };
}
// ---------------- Modell + Aenderungen vom Handy -> Binaerkarte
const kurz = n => { let t = n.toUpperCase().replace(/ß|ẞ/g, 'SS'); if (t.length > 18) t = t.replace(/STRASSE$/, 'STR.').replace(/ALLEE$/, 'ALL.').replace(/PLATZ$/, 'PL.'); return t; };
function karte(m, ort, enc, weg = new Set(), neu = [], ax = 0, ay = 0) {
  const felder = new Map(), namen = [], lage = [], s8 = v => Math.max(-127, Math.min(127, Math.round(v))) & 255;
  const feld = (x, y) => { const cx = Math.floor(x * U / 1024) + 16, cy = Math.floor(y * U / 1024) + 16; if (cx < 0 || cy < 0 || cx > 31 || cy > 31) return null; const k = cy * 32 + cx; if (!felder.has(k)) felder.set(k, { x: cx, y: cy, h: [], s: [], p: [] }); return felder.get(k); };
  const name = n => { n = kurz(n); let i = namen.indexOf(n); if (i < 0 && namen.length < 200) i = namen.push(n) - 1; return Math.max(0, i); }; let nr = 0;
  const seg = []; for (const s of m.s) for (let i = 1; i < s.p.length; i++) seg.push([...s.p[i - 1], ...s.p[i], s]);
  const nah = (x, y, nur) => { let b = null; for (const g of seg) { if (nur && !g[4].n) continue; const dx = g[2] - g[0], dy = g[3] - g[1], L = dx * dx + dy * dy || 1, t = Math.max(0, Math.min(1, ((x - g[0]) * dx + (y - g[1]) * dy) / L)), qx = g[0] + dx * t, qy = g[1] + dy * t, d = Math.hypot(x - qx, y - qy); if (!b || d < b.d) b = { d, x: qx, y: qy, g }; } return b; };
  const haeuser = m.h.filter((_, i) => !weg.has(i)).concat(neu);
  for (const q of haeuser) { const f = feld(q.x, q.y); if (!f || f.h.length >= 12) continue; const b = Buffer.alloc(24); b.writeInt16LE(Math.round(q.x * U), 0); b.writeInt16LE(Math.round(q.y * U), 2); b[4] = 4; b[5] = Math.max(12, Math.min(125, Math.round(q.h * 5))); b[6] = Math.round(q.r * 5); b[7] = q.r ? 1 : 0; b[8] = q.h > 13 ? [2, 6, 6, 3][q.z & 3] : [1, 2, 3, 2, 1, 4, 5, 7][q.z & 7]; b[9] = q.z; b.writeUInt16LE(nr, 10);
    ecken(q).forEach(([x, y], i) => { b[12 + i * 2] = s8((x - q.x) * U / 16); b[13 + i * 2] = s8((y - q.y) * U / 16); }); f.h.push(b); lage.push({ q, nr }); nr++; }
  const knoten = new Map();
  for (const s of m.s) { const n = name(s.n), P = [s.p[0]]; for (let i = 1; i < s.p.length; i++) if (i === s.p.length - 1 || Math.hypot(s.p[i][0] - P[P.length - 1][0], s.p[i][1] - P[P.length - 1][1]) > 5) P.push(s.p[i]);
    if (s.n) for (const q of s.p) { const k = q.join(); (knoten.get(k) || knoten.set(k, { q, n: new Set(), w: 0 }).get(k)).n.add(s.n); knoten.get(k).w = Math.max(knoten.get(k).w, s.w); }
    let lauf = 14, seite = 1;
    for (let i = 1; i < P.length; i++) { const [x0, y0] = P[i - 1], [x1, y1] = P[i], L = Math.hypot(x1 - x0, y1 - y0); if (L < .5) continue; const ux = (x1 - x0) / L, uy = (y1 - y0) / L, k = Math.ceil(L / 34);
      for (let j = 0; j < k; j++) { const a = [x0 + (x1 - x0) * j / k, y0 + (y1 - y0) * j / k], b = [x0 + (x1 - x0) * (j + 1) / k, y0 + (y1 - y0) * (j + 1) / k], f = feld((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); if (!f || f.s.length >= 12 || Math.max(...[...a, ...b].map(Math.abs)) > 800) continue; const r = Buffer.alloc(16); [...a, ...b].forEach((v, i) => r.writeInt16LE(Math.round(v * U), i * 2)); r[8] = s8(ux * 127); r[9] = s8(uy * 127); r[10] = Math.round(s.w * 10); r[11] = s.g; r[12] = n; f.s.push(r); }
      for (; lauf < L && s.g; lauf += 31) { const x = x0 + ux * lauf - uy * seite * (s.w + 1.9), y = y0 + uy * lauf + ux * seite * (s.w + 1.9); seite = -seite; punkt(x, y, 1, 0, 8 + hash(Math.round(x * 3) * 977 + Math.round(y * 3)) % 240); } lauf -= L; } }
  function punkt(x, y, typ, par, ph) { const f = feld(x, y); if (!f || f.p.length >= 12) return; if (nah(x, y).d < 1.2) return; for (const { q } of lage) { const dx = x - q.x, dy = y - q.y; if (dx * dx + dy * dy > 3000) continue; const c = Math.cos(q.a), s = Math.sin(q.a); if (Math.abs(dx * c + dy * s) < q.l / 2 + .5 && Math.abs(dy * c - dx * s) < q.w / 2 + .5) return; } const b = Buffer.alloc(8); b.writeInt16LE(Math.round(x * U), 0); b.writeInt16LE(Math.round(y * U), 2); b[4] = typ; b[5] = par; b[6] = ph; f.p.push(b); }
  for (const { q, n, w } of knoten.values()) if (n.size > 1) { let i = 0; for (const t of [...n].slice(0, 2)) { const g = m.s.find(s => s.n === t && s.p.some(z => z.join() === q.join())), j = g.p.findIndex(z => z.join() === q.join()), z = g.p[j + 1] || g.p[j - 1], L = Math.hypot(z[0] - q[0], z[1] - q[1]) || 1, ux = (z[0] - q[0]) / L, uy = (z[1] - q[1]) / L, e = i++ ? -1 : 1; punkt(q[0] + ux * (w + 4) - uy * e * (g.w + 2.2), q[1] + uy * (w + 4) + ux * e * (g.w + 2.2), 2, name(t), 0); } }
  for (const [x, y] of m.b) if (nah(x, y).d > 2) punkt(x, y, hash(Math.round(x * 9) ^ Math.round(y * 77)) & 3 ? 0 : 3, 0, 0);
  // Start: naechste Strasse mit Namen, rechts fahren. Ziele: das Haus der Adresse und neun andere in der Naehe
  const st = nah(ax, ay, true) || nah(ax, ay), g = st.g, dx = g[2] - g[0], dy = g[3] - g[1], L = Math.hypot(dx, dy) || 1, vor = Math.hypot(st.x - g[0], st.y - g[1]) > L / 2 ? -1 : 1, ux = vor * dx / L, uy = vor * dy / L;
  const kand = lage.filter(l => l.q.l * l.q.w > 45 && Math.hypot(l.q.x - st.x, l.q.y - st.y) < 230 && nah(l.q.x, l.q.y).d < 32), ziele = []; if (kand.length) ziele.push(kand.reduce((a, b) => Math.hypot(a.q.x - ax, a.q.y - ay) < Math.hypot(b.q.x - ax, b.q.y - ay) ? a : b).nr);
  for (const l of kand.sort((a, b) => hash(a.nr * 31 + 5) - hash(b.nr * 31 + 5))) if (ziele.length < 10 && !ziele.includes(l.nr)) ziele.push(l.nr);
  const liste = [...felder.values()].filter(f => f.h.length + f.s.length + f.p.length).sort((a, b) => Math.hypot(a.x - 15.5, a.y - 15.5) - Math.hypot(b.x - 15.5, b.y - 15.5)), teileB = []; let n = 64 + namen.length * 18, anz = 0;
  for (const f of liste) { const d = Buffer.concat([...f.h, ...f.s, ...f.p]); if (n + 8 + d.length > MAXKARTE) break; const k = Buffer.from([f.x, f.y, d.length & 255, d.length >> 8, f.h.length, f.s.length, f.p.length, 0]); teileB.push(k, d); n += 8 + d.length; anz++; }
  const kopf = Buffer.alloc(64); kopf.write('KS'); kopf[2] = 1; kopf[3] = namen.length; kopf.writeUInt16LE(anz, 4); kopf.writeInt16LE(Math.max(-32000, Math.min(32000, Math.round((st.x + uy * 1.6) * U))), 6); kopf.writeInt16LE(Math.max(-32000, Math.min(32000, Math.round((st.y - ux * 1.6) * U))), 8); kopf.writeUInt16LE(Math.round(Math.atan2(ux, uy) / 2 / Math.PI * 65536) & 65535, 10);
  Buffer.from(enc(kurz(ort), 24)).copy(kopf, 12); kopf[36] = 1; kopf.writeUInt16LE(nr, 37); kopf[39] = ziele.length; for (let i = 0; i < 10; i++) kopf.writeUInt16LE(i < ziele.length ? ziele[i] : 65535, 40 + i * 2);
  return Buffer.concat([kopf, ...namen.map(x => Buffer.from(enc(x, 18))), ...teileB]);
}
// ---------------- Ablauf
const ordner = api => { const d = path.join(api.dataDir, 'street'); fs.mkdirSync(d, { recursive: true }); return d; };
async function umgebung(api, lat, lon) {
  const f = path.join(ordner(api), `${lat}_${lon}.json`);
  try { if (Date.now() - fs.statSync(f).mtimeMs < 90 * 864e5) return JSON.parse(fs.readFileSync(f, 'utf8')); } catch {}
  const q = `[out:json][timeout:25][maxsize:33554432];(way["building"](around:${RAD},${lat},${lon});relation["building"](around:${RAD},${lat},${lon});way["highway"~"^(${Object.keys(BREIT).filter(k => BREIT[k]).join('|')})$"](around:${RAD},${lat},${lon});node["natural"="tree"](around:260,${lat},${lon}););out tags geom;`;
  const m = modell(await overpass(q), lat, lon);
  try { const t = f + '.' + process.pid; fs.writeFileSync(t, JSON.stringify(m)); fs.renameSync(t, f); const alle = fs.readdirSync(ordner(api)).filter(x => x.endsWith('.json')); if (alle.length > 500) for (const x of alle.map(x => [fs.statSync(path.join(ordner(api), x)).mtimeMs, x]).sort((a, b) => a[0] - b[0]).slice(0, alle.length - 500)) fs.unlinkSync(path.join(ordner(api), x[1])); } catch {}
  return m;
}
const text = (api, farbe, t) => api.event(255, 21, [farbe, ...api.enc(t.toUpperCase().replace(/ß/g, 'SS').replace(/…/g, '...'), 38)]);
async function suchen(api, slot, adr) {
  const S = api.room.state; adr = String(adr).normalize('NFC').replace(/[\u0000-\u001f<>]/g, ' ').replace(/\s+/g, ' ').trim(); if (adr.length < 4 || adr.length > 120 || !/\p{L}{2}/u.test(adr)) return 'Bitte Straße, Hausnummer und Ort eingeben.';
  if (S.laeuft) return 'Es wird schon gesucht. Einen Moment.'; S.laeuft = true; text(api, 7, 'Suche die Strasse im Stadtplan ...');
  try {
    const r = await holen(`${NOM()}/search?format=jsonv2&limit=1&addressdetails=1&accept-language=de&q=${encodeURIComponent(adr)}`, {}, 15000), o = Array.isArray(r) && r[0], lat = o && +o.lat, lon = o && +o.lon;
    if (!o || !isFinite(lat) || !isFinite(lon) || Math.abs(lat) > 80 || Math.abs(lon) > 180) throw new Fehler('Diese Adresse kennt der Stadtplan nicht.');
    const a = o.address || {}, ort = String(a.city || a.town || a.village || a.municipality || a.suburb || a.county || 'Zuhause').slice(0, 24); text(api, 7, 'Gefunden. Hole die Häuser ...');
    const la = +lat.toFixed(3), lo = +lon.toFixed(3), m = await umgebung(api, la, lo), ax = (lon - lo) * 111320 * Math.cos(la * Math.PI / 180), ay = (lat - la) * 110574; if (api.room.state !== S) return 'Das Programm wurde inzwischen gewechselt.'; S.m = m; S.ax = ax; S.ay = ay; S.ort = ort; S.von = slot; S.weg = new Set(); S.neu = []; bauen(api, slot); text(api, 13, `${ort}: ${m.h.length} Häuser, Seite A.`);
    if (slot < 16) api.phone(slot, 31, { ort, ich: m.h.reduce((b, q, i) => Math.hypot(q.x - ax, q.y - ay) < Math.hypot(m.h[b].x - ax, m.h[b].y - ay) ? i : b, 0), x: Math.round(ax), y: Math.round(ay), h: m.h.map(q => [q.x, q.y, q.a, q.l, q.w, q.h]), s: m.s.map(s => ({ n: s.n, w: s.w, p: s.p })) }); return null;
  } catch (e) { const t = e instanceof Fehler ? e.message : 'Das hat nicht geklappt. Bitte noch einmal.'; text(api, 10, t.slice(0, 38)); return t; }
  finally { S.laeuft = false; }
}
function bauen(api, slot) { const S = api.room.state; S.bin = karte(S.m, S.ort, api.enc, S.weg, S.neu, S.ax, S.ay); const p = slot < 16 && api.room.phones[slot]; api.event(slot < 16 ? slot : 255, 20, api.enc(p && p.name ? p.name : 'DER C64', 8)); }
module.exports = {
  quietUploads: true,
  asset(api, name) { return name === 'KARTE' && api.room.state.bin || null; },
  onC64(api, slot, kind, d) { if (kind !== 10) return false; const t = String.fromCharCode(...d.slice(0, 40).map(c => { c &= 127; return { 59: 196, 60: 214, 61: 220, 6: 201 }[c] || (c < 64 ? c + 32 : 32); })); suchen(api, 255, t).then(f => { if (f && !api.room.state.laeuft) text(api, 10, f.slice(0, 38)); }); return true; },
  async onUpload(api, kind, up) {
    const S = api.room.state;
    if (kind === 'adresse') { if (up.buf.length > 400) return 'Die Adresse ist zu lang.'; const t = await suchen(api, up.slot, up.buf.toString('utf8')); up.buf = Buffer.alloc(1); return t || undefined; }
    if (kind === 'karte') { if (!S.m) return 'Erst eine Adresse suchen.'; if (up.buf.length > 40000) return 'Das sind zu viele Änderungen.'; let j; try { j = JSON.parse(up.buf.toString('utf8')); } catch { return 'Die Änderungen sind unlesbar.'; }
      if (!j || !Array.isArray(j.weg) || !Array.isArray(j.neu) || j.weg.length > 1500 || j.neu.length > 60) return 'Das sind zu viele Änderungen.'; const weg = new Set(), neu = [];
      for (const i of j.weg) { if (!Number.isInteger(i) || i < 0 || i >= S.m.h.length) return 'Die Änderungen passen nicht zur Karte.'; weg.add(i); }
      for (const q of j.neu) { if (!Array.isArray(q) || q.length !== 2 || !q.every(v => typeof v === 'number' && Math.abs(v) < RAD)) return 'Ein neues Haus steht neben der Karte.'; let b = null; for (const s of S.m.s) for (let i = 1; i < s.p.length; i++) { const [x0, y0] = s.p[i - 1], [x1, y1] = s.p[i], L = (x1 - x0) ** 2 + (y1 - y0) ** 2 || 1, t = Math.max(0, Math.min(1, ((q[0] - x0) * (x1 - x0) + (q[1] - y0) * (y1 - y0)) / L)), d = Math.hypot(q[0] - x0 - t * (x1 - x0), q[1] - y0 - t * (y1 - y0)); if (!b || d < b.d) b = { d, a: Math.atan2(y1 - y0, x1 - x0) }; } neu.push({ x: q[0], y: q[1], a: b ? b.a : 0, l: 11, w: 8.5, h: 5.8, r: 3.4, z: hash(neu.length * 9 + 1) & 255 }); }
      S.weg = weg; S.neu = neu; bauen(api, up.slot); return; }
    return 'Damit kann dieses Programm nichts anfangen.';
  },
  _test: { modell, karte, teile, Fehler }
};
