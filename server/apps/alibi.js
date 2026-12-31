'use strict';
// ALIBI: merkt sich den Fall fuer spaete Handys und verteilt je Handy einen privaten Hinweis.
// C64 -> Server: 10 Fall, 11 acht Verdaechtige zu [Person, Beruf, behaupteter Ort], 12 acht Hinweise zu 5 Byte, 14 Stimmen (16), 15 Urteil, 16 Abschnitt
// Handy -> Server: 1 [Verdaechtiger 0-7 oder 255], 2 [] = alles schicken.   Server -> Handy zusaetzlich: 13 ein Hinweis
const HINT = 5;
function hint(api, slot) { const s = api.room.state; if (s.k12) { const i = (slot * 3 + (s.k10 ? s.k10[0] : 0)) % 8; api.phone(slot, 13, s.k12.slice(i * HINT, i * HINT + HINT)); } }
module.exports = {
  onC64(api, slot, kind, d) {
    const s = api.room.state;
    if (kind === 16) { if (d[0] === 0) for (const k of ['k10', 'k11', 'k12', 'k14', 'k15']) delete s[k]; s.stage = d[0]; return false; }
    if (kind >= 10 && kind <= 15) s['k' + kind] = d;
    if (kind === 12) { for (const p of api.room.phones) if (p && p.ws) hint(api, p.slot); return true; }
    return false;
  },
  onEvent(api, slot, kind, d) {
    const s = api.room.state;
    if (kind === 1) { if (s.stage !== 1 || d.length !== 1 || (d[0] > 7 && d[0] !== 255)) return true; return false; }
    if (kind === 2) { api.phone(slot, 16, [s.stage || 0]); for (const k of [10, 11, 14, 15]) if (s['k' + k]) api.phone(slot, k, s['k' + k]); hint(api, slot); return true; }
    return true;
  },
};
