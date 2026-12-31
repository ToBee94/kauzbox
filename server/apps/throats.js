'use strict';
// SIX THROATS: reicht die Aufnahme unveraendert durch. Tonhoehe, Formanten und Rauschen findet der C64 selbst.
const MIN = 3200, MAX = 96000;                                              // 8 kHz, 8 Bit: 0,4 bis 12 Sekunden
module.exports = {
  onUpload(api, kind, up) {
    if (kind !== 'voice') return 'Diese Datei passt hier nicht.';
    if (up.buf.length < MIN) return 'Das war zu kurz. Sing oder sprich mindestens eine halbe Sekunde.';
    if (up.buf.length > MAX) up.buf = up.buf.subarray(0, MAX);
    const n = String(up.meta.name || 'DEINE STIMME').slice(0, 14), l = Math.max(0, 14 - n.length) >> 1;
    api.event(up.slot, 2, api.enc(' '.repeat(l) + n, 14));
  },
  asset(api, name) { const u = name === 'UPLOAD:VOICE' && api.upload('voice'); return u ? u.buf : null; },
};
