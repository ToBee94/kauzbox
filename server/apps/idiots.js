'use strict';
// SIXTEEN IDIOTS: Gesichter sind 200 Byte (20 x 40 Punkte, 4 Stufen), nur im Speicher des Raums. Beim Gehen loescht server.js den Upload.
const face = slot => 'face' + String(slot).padStart(2, '0');
module.exports = {
  onUpload(api, kind, up) { if (kind !== face(up.slot)) return 'Das ist nicht dein Gesicht.'; if (up.buf.length !== 200) return 'Das Bild hat die falsche Größe.'; up.meta = {}; },
  onEvent(api, slot, kind) { if (kind === 2) { api.room.uploads.delete(face(slot)); api.event(slot, 2); } return true; }
};
