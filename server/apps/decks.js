'use strict';
// TWO DECKS: Handys bringen eigene SID-Dateien mit. Sie bleiben nur im Arbeitsspeicher und verschwinden mit dem Raum.
const EIGEN = ['Dunkelwald', 'Heimflug', 'Uhrwerk', 'Versunken', 'Frostgipfel', 'Glutmorgen', 'Blutmond', 'Giftsumpf'], ERST = 8, PLAETZE = 8;
function pruefe(b) {                                                          // Kopf einer PSID; der C64 prueft beim Auflegen noch einmal und hoert auch das Tempo ab
  if (b.length < 126) return 'Das ist keine SID-Datei.'; if (b.length > 65535) return 'Die Datei ist zu groß (höchstens 64 KB).';
  const m = b.toString('latin1', 0, 4), v = b.readUInt16BE(4), o = b.readUInt16BE(6); if (m === 'RSID') return 'RSID braucht einen ganzen C64. Das geht hier nicht.'; if (m !== 'PSID') return 'Das ist keine SID-Datei.';
  if (v < 1 || v > 4 || (o !== 0x76 && o !== 0x7c) || (v > 1 && o !== 0x7c)) return 'Der Kopf dieser Datei ist kaputt.';
  let load = b.readUInt16BE(8), p = o; const play = b.readUInt16BE(12), n = b.readUInt16BE(14), s = b.readUInt16BE(16);
  if (v >= 2) { const f = b.readUInt16BE(0x76); if (f & 1) return 'Das ist keine gewöhnliche PSID (MUS-Format).'; if ((f >> 2 & 3) === 2) return 'Dieses Lied ist nur für NTSC gemacht. Hier läuft PAL.'; if (v >= 3 && (b[0x7a] || b[0x7b])) return 'Dieses Lied will zwei SIDs, jedes Deck hat nur einen.'; }
  if (!play) return 'Dieses Lied spielt nur auf eigene Faust (keine Abspieladresse).'; if (n < 1 || n > 256 || s > n) return 'Der Kopf dieser Datei ist kaputt.';
  if (!load) { if (b.length < p + 3) return 'Die Datei ist leer.'; load = b.readUInt16LE(p); p += 2; } const len = b.length - p; if (len < 1) return 'Die Datei ist leer.'; if (load < 0x200 || load + len > 0x10000) return 'Dieses Lied passt nicht in den Speicher.';
  return null;
}
const lib = api => api.room.state.lib || (api.room.state.lib = new Array(PLAETZE).fill(null));
const liste = api => [...EIGEN.map((name, i) => ({ i, name })), ...lib(api).map((e, k) => e && { i: ERST + k, name: e.name, von: e.von }).filter(Boolean)];
module.exports = {
  pruefe, EIGEN, quietUploads: true,
  onApp(api) { api.phone(255, 40, liste(api)); }, onJoin(api, slot) { api.phone(slot, 40, liste(api)); },
  onEvent(api, slot, kind, d) {
    if (kind === 41) { api.phone(slot, 40, liste(api)); return true; }
    if (kind === 20) { if (d.length === 1 && d[0] < ERST + PLAETZE && (d[0] < ERST || lib(api)[d[0] - ERST])) api.event(slot, 20, d); return true; }
    if (kind === 21) { if (d.length === 2 && d[0] < 14) api.event(slot, 21, d); return true; }
    return true;
  },
  onUpload(api, kind, up) {
    if (kind !== 'sid') return 'Hier passen nur SID-Dateien.'; const e = pruefe(up.buf); if (e) return e; const L = lib(api), p = api.room.phones[up.slot];
    let k = L.findIndex(x => x && x.slot === up.slot && x.buf.equals(up.buf)); if (k >= 0) return 'Diese Platte steht schon im Regal.';
    k = L.indexOf(null); if (k < 0) k = L.reduce((a, x, i) => x.t < L[a].t ? i : a, 0);                                  // Regal voll: die aelteste weicht
    const titel = up.buf.toString('latin1', 22, 54).replace(/\0[^]*$/, '').replace(/[^\x20-\x7e\xa1-\xff]/g, '').trim() || 'Ohne Namen';
    L[k] = { buf: up.buf, name: titel, von: p ? p.name : '', slot: up.slot, t: Date.now() };
    const c = api.enc(titel, 12); api.event(up.slot, 30, [ERST + k, ...c]); api.phone(255, 40, liste(api)); return undefined;
  },
  asset(api, name) { const m = /^T(\d\d)$/.exec(name), e = m && lib(api)[+m[1] - ERST]; return e ? e.buf : null; },
};
