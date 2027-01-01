'use strict';
// SIXTEEN IDIOTS: Gesichter sind 200 Byte (20 x 40 Punkte, 4 Stufen), nur im Speicher des Raums. Beim Gehen loescht server.js den Upload.
const face = slot => 'face' + String(slot).padStart(2, '0');
module.exports = {
  onUpload(api, kind, up) { if (kind !== face(up.slot)) return 'Das ist nicht dein Gesicht.'; if (up.buf.length !== 200) return 'Das Bild hat die falsche Größe.'; up.meta = {}; },
  onEvent(api, slot, kind, d) {
    if (kind === 2) { api.room.uploads.delete(face(slot)); api.event(slot, 2); return true; }
    if (kind === 4) return false;                                  // C64-Spieler an oder aus, schaltet der C64
    if (kind !== 3) return true;                                   // Selfie: [1] beginnt, [0] fertig. Der C64 wartet so lange
    const p = api.room.phones.find(x => x && x.slot === slot); if (p) p.bleibt = d[0] ? 300e3 : 0;   // die Kamera-App trennt manche Handys: Platz laenger freihalten
    api.event(slot, 3, [d[0] ? 1 : 0]); return true;
  }
};
