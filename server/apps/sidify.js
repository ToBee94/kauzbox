'use strict';
// SIDIFY: nimmt den Song an und reicht ihn unveraendert durch. Die Analyse macht der C64 selbst.
const MIN = 12000, MAX = 500000;                                            // 8 kHz, 8 Bit: 1,5 bis 62 Sekunden
module.exports = {
  onUpload(api, kind, up) {
    if (kind !== 'song') return 'Diese Datei passt hier nicht.';
    if (up.buf.length < MIN) return 'Der Song ist zu kurz, nimm mindestens zwei Sekunden.';
    if (up.buf.length > MAX) up.buf = up.buf.subarray(0, MAX);
    const t = String(up.meta.titel || 'DEIN SONG').replace(/\.[a-z0-9]{2,4}$/i, '').replace(/[_]+/g, ' ');
    api.event(up.slot, 2, api.enc(t, 20));
  },
  asset(api, name) { const u = name === 'UPLOAD:SONG' && api.upload('song'); return u ? u.buf : null; },
};
