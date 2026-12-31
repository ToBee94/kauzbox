// Derselbe Planet wie auf dem C64 (apps/planet/erde.inc): 16x16 Zufallswerte, sechsmal verdoppelt mit kleiner werdenden Stoerungen
export const SEE = 126, N = 1024;
export function erde(seed = 0x4B5A) {
  let s = seed; const rn = () => { s = s * 5 + 0x3113 & 65535; return s >> 8; }, T = Uint8Array.from({ length: 256 }, rn);
  let A = Uint8Array.from({ length: 256 }, () => 64 + (rn() >> 1)), amp = 64, n = 16;
  while (n < N) {
    const O = new Uint8Array(4 * n * n), D = T.map(v => (v & amp - 1) - amp / 2 & 255);
    for (let r = 0; r < n; r++) {
      const a = r * n, b = (r + 1) % n * n, o0 = rn(), o1 = rn(), o2 = rn(), p = 4 * r * n, q = p + 2 * n;
      for (let i = 0; i < n; i++) {
        const j = (i + 1) % n, m0 = A[a + i] + A[a + j] >> 1, m1 = A[b + i] + A[b + j] >> 1;
        O[p + 2 * i] = A[a + i]; O[p + 2 * i + 1] = m0 + D[o0 + i & 255]; O[q + 2 * i] = (A[a + i] + A[b + i] >> 1) + D[o1 + i & 255]; O[q + 2 * i + 1] = (m0 + m1 >> 1) + D[o2 + i & 255];
      }
    }
    A = O; n *= 2; amp = Math.max(2, amp >> 1);
  }
  return A;
}
// Hoehe -> Farbe [r,g,b] fuer die Karte
export function farbe(h, l, wald) {
  const c = h < SEE ? [30 + Math.max(0, h - 90) * .5, 32 + Math.max(0, h - 90) * .7, 96 + Math.max(0, h - 90) * 1.6] : h < SEE + 3 ? [178, 120, 70] : h < SEE + 24 ? (wald ? [44, 92, 40] : [86, 172, 77]) : h < SEE + 44 ? [112, 68, 26] : [205, 205, 250];
  const k = h < SEE ? 1 : Math.max(.55, Math.min(1.45, 1 + (h - l) * .09)); return c.map(v => Math.min(255, v * k) | 0);
}
