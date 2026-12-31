'use strict';
// WOBBLERS: gemalte Wesen pruefen. Ereignis 10 = 34 Byte: Punkte n (3-8), Verbindungen m (2-16), x8, y8, je Verbindung a | b<<3 | Muskel<<6. Der C64 prueft dasselbe noch einmal.
const last = new WeakMap();
function pruefe(d) {
  if (!Array.isArray(d) || d.length !== 34) return 'Diese Zeichnung ist unvollständig.';
  const n = d[0], m = d[1]; if (!(n >= 3)) return 'Es braucht mindestens drei Punkte.'; if (n > 8) return 'Höchstens acht Punkte.'; if (!(m >= 2)) return 'Es braucht mindestens zwei Verbindungen.'; if (m > 16) return 'Höchstens 16 Verbindungen.';
  if (d.slice(2, 18).some(v => !(v >= 0 && v < 64))) return 'Ein Punkt liegt außerhalb.';
  const g = [0, 1, 2, 3, 4, 5, 6, 7], da = new Set(); let mus = 0;
  for (const v of d.slice(18, 18 + m)) {
    const a = v & 7, b = v >> 3 & 7; if (v > 127 || a === b || a >= n || b >= n) return 'Eine Verbindung hängt in der Luft.';
    const k = Math.min(a, b) * 8 + Math.max(a, b); if (da.has(k)) return 'Zwei Verbindungen liegen übereinander.'; da.add(k); if (v & 64) mus++;
    const l = (d[2 + a] - d[2 + b]) ** 2 + (d[10 + a] - d[10 + b]) ** 2; if (l < 9) return 'Zwei Punkte liegen zu dicht beieinander.'; if (l > 4095) return 'Eine Verbindung ist zu lang.';
    const p = g[a], q = g[b]; for (let i = 0; i < 8; i++) if (g[i] === q) g[i] = p;
  }
  if (!mus) return 'Ohne Muskel bleibt es liegen. Male mindestens einen.'; if (mus > 8) return 'Höchstens acht Muskeln, sonst platzt es.';
  for (let i = 1; i < n; i++) if (g[i] !== g[0]) return 'Ein Punkt gehört noch nicht dazu. Verbinde ihn.';
  return null;
}
module.exports = {
  pruefe,
  onEvent(api, slot, kind, d) {
    if (kind === 11) { api.event(slot, 11, [0]); return true; } if (kind !== 10) return true;
    const e = pruefe(d); if (e) { api.phone(slot, 4, e); return true; }
    const p = api.room.phones[slot], now = Date.now(); if (!p) return true; if (now - (last.get(p) || 0) < 700) { api.phone(slot, 4, 'Langsam, es schlüpft noch.'); return true; } last.set(p, now);
    const o = d.slice(); for (let i = o[0]; i < 8; i++) o[2 + i] = o[10 + i] = 0; for (let i = o[1]; i < 16; i++) o[18 + i] = 0;
    api.event(slot, 10, o); return true;
  },
};
