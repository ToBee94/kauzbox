'use strict';
// SIDIFY: nimmt Lied, Partitur und Gesang vom Handy an und reicht sie an den C64 weiter. Die Partitur rechnet das Handy (public/apps/sidify-noten.js).
const MIN = 12000, MAX = 500000, ROW = 40;                                  // 8 kHz, 8 Bit: 1,5 bis 62 Sekunden
const titel = up => String(up.meta.titel || 'DEIN SONG').replace(/\.[a-z0-9]{2,4}$/i, '').replace(/[_]+/g, ' ');
const nr = up => String(up.meta.nr || '').slice(0, 16);
// Partitur pruefen und auf gueltige Werte bringen: der C64 vertraut ihr
function noten(b) {
  const n = b.length / ROW - 1; if (!Number.isInteger(n) || n < 75 || n > 12000 || b[0] !== 75 || b[1] !== 78 || b[2] !== 1 || b.readUInt16LE(3) !== n) return false;
  const ton = v => v === 0 || v >= 21 && v <= 108;
  for (let o = ROW; o < b.length; o += ROW) { if (!ton(b[o]) || !ton(b[o + 2]) || b[o + 4] > 23 || b[o + 9] > 3) return false; for (const i of [5, 6, 7]) if (!b[o + i] || !ton(b[o + i])) return false; }
  return true;
}
const stand = new WeakMap(), merk = (api, n) => stand.set(api.room, n);                                 // Kennung des laufenden Lieds je Raum
module.exports = {
  quietUploads: true,
  onUpload(api, kind, up) {
    if (kind === 'noten') {
      if (!noten(up.buf)) return 'Diese Noten kann der C64 nicht lesen.';
      merk(api, nr(up)); api.event(up.slot, 2, api.enc(titel(up), 20)); after(api, up, 2); return;
    }
    if (kind === 'hgesang' || kind === 'horig') {                           // 16 Bit gepackt, je 512 Werte ein Block (apps/sidify/hifi.s)
      const g = kind === 'horig' ? 392 : 132; if (!up.buf.length || up.buf.length % g || up.buf.length / g > 15000) return 'Diese Datei passt hier nicht.';
      if (!nr(up) || nr(up) !== stand.get(api.room)) return 'Inzwischen läuft ein anderes Lied.'; return after(api, up, kind === 'horig' ? 32 : 16);
    }
    if (kind !== 'song' && kind !== 'gesang') return 'Diese Datei passt hier nicht.';
    if (up.buf.length < MIN) return 'Der Song ist zu kurz, nimm mindestens zwei Sekunden.';
    if (up.buf.length > MAX) up.buf = up.buf.subarray(0, MAX);
    const dazu = nr(up); if (dazu && dazu !== stand.get(api.room)) return 'Inzwischen läuft ein anderes Lied.'; if (kind === 'gesang' && !dazu) return 'Zum Gesang fehlen die Noten.';
    if (dazu) return after(api, up, kind === 'song' ? 4 : 8); merk(api, ''); api.event(up.slot, 2, api.enc(titel(up), 20)); after(api, up, 1);
  },
};
function after(api, up, art) { setImmediate(() => api.event(up.slot, 3, [art])); }                       // erst ablegen lassen, dann melden
