'use strict';
// 38911: Warteschlange fuer Gefluestertes. Der C64 bekommt immer nur einen Satz und meldet sich mit der Antwort.
// Handy -> Server: 1 Text (Latin-1, hoechstens 24 Zeichen), 2 [] = Stand schicken.   Server -> C64: 1 Bildschirmcodes
// C64 -> Handy: 20 Antwort (Bildschirmcodes, 254 = neue Zeile), 21 besetzt, 22 [Stufe, eingefroren, 8 Zeichen Name].   Server -> Handy: 23 [Platz in der Schlange], 24 [KI an]
// Freie Antworten: C64 -> Server 30 [Folge, Stufe, Handy oder 255, Text]; Server -> C64 30 [Folge, Stueck, Text, 254 = neue Zeile], dann 31 [Folge, 1 gut | 0 fester Satz, Zahl der Stuecke]
const ki = require('./spuk-ki.js');
const MAX = 24, WARTE = 90000, PAUSE = 1500, STUECK = 40, BREIT = 38, ZEILEN = 3;
const sauber = d => String.fromCharCode(...d.slice(0, 200)).toUpperCase().replace(/ß|ẞ/g, 'SS').replace(/[^A-Z0-9ÄÖÜ .,!?'+-]/g, ' ').replace(/ +/g, ' ').trim().slice(0, MAX).trim();
const lesen = d => [...d].filter(c => c < 64).map(c => c > 58 && c < 62 ? 'ÄÖÜ'[c - 59] : String.fromCharCode(c + 32)).join('').replace(/ +/g, ' ').trim();
function weiter(api) {
  const s = api.room.state, q = s.q || (s.q = []); if (s.offen && Date.now() - s.seit < WARTE) return;
  while (q.length && !(api.room.phones || []).some(p => p && p.slot === q[0].slot)) q.shift();
  s.offen = q.shift() || null; if (!s.offen) return; s.seit = Date.now(); api.event(s.offen.slot, 1, s.offen.b);
}
async function denken(api, d) {
  const s = api.room.state, [folge, stufe, wer] = d, text = lesen(d.slice(3, 41)), ph = wer < 16 && (api.room.phones || []).find(p => p && p.slot === wer); let t = null; s.frage = folge;
  if (ki.an && text) try { t = await ki.antwort({ raum: api.room, stufe, name: s.stand ? lesen(s.stand.slice(2)) : '', text, wer: ph ? ph.name : '' }); } catch { t = null; }
  if (api.room.state !== s || s.frage !== folge) return;       // Programm neu gestartet oder laengst die naechste Frage
  const b = typeof t === 'string' ? t.split('\n').map(z => z.trim()).filter(Boolean).slice(0, ZEILEN).flatMap((z, i) => [...(i ? [254] : []), ...[...api.enc(z, BREIT)].slice(0, Math.min(BREIT, z.length))]) : [];
  let n = 0; for (let i = 0; i < b.length; i += STUECK) api.event(0, 30, [folge, n++, ...b.slice(i, i + STUECK)]);
  api.event(0, 31, [folge, +(n > 0), n]);
}
module.exports = {
  sauber, lesen,
  onEvent(api, slot, kind, d) {
    const s = api.room.state; s.q = s.q || [];
    if (kind === 2) { if (s.stand) api.phone(slot, 22, s.stand); api.phone(slot, 24, [+!!ki.an]); return true; }
    if (kind !== 1) return true;
    const t = sauber(d.filter(x => Number.isInteger(x) && x >= 32 && x < 256)); if (!t) return true;
    s.q = s.q.filter(x => x.slot !== slot);                     // je Handy wartet hoechstens ein Satz
    s.q.push({ slot, b: [...api.enc(t, MAX)].slice(0, t.length) }); weiter(api); api.phone(slot, 23, [s.q.length]); return true;
  },
  onC64(api, slot, kind, d) {
    const s = api.room.state; s.q = s.q || [];
    if (kind === 22) { s.stand = d; return false; }
    if (kind === 20) { s.offen = null; setTimeout(() => { if (api.room.state === s) weiter(api); }, PAUSE).unref(); return false; }
    if (kind === 21) { if (s.offen) s.q.unshift(s.offen); s.offen = null; setTimeout(() => { if (api.room.state === s) weiter(api); }, 4 * PAUSE).unref(); return true; }
    if (kind === 30 && d.length > 3) { denken(api, d); return true; }   // nicht warten: der Rest vom C64 soll weiterlaufen
    return true;
  },
};
