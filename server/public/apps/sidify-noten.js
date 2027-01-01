// SIDIFY: macht aus einem Lied eine Partitur fuer sechs SID-Stimmen. Reines JavaScript, laeuft im Handy als Worker (oder in Node im Test).
// Weg: Spektren (Mitte/Seite) -> Harmonisches von Schlagzeug trennen -> Tempo und Raster -> Tonart, Akkorde (Viterbi) -> Bass -> Gesangsmelodie (Viterbi) -> Noten im Sechzehntelraster
export const HOP = .02, SR = 16000;
const NN = 2048, H = 320;
function fftPlan(n) {
  const c = new Float64Array(n / 2), s = new Float64Array(n / 2), rev = new Uint32Array(n), b = Math.log2(n);
  for (let i = 0; i < n / 2; i++) { c[i] = Math.cos(2 * Math.PI * i / n); s[i] = -Math.sin(2 * Math.PI * i / n); }
  for (let i = 0; i < n; i++) { let r = 0; for (let j = 0; j < b; j++) if (i >> j & 1) r |= 1 << (b - 1 - j); rev[i] = r; }
  return (re, im) => {
    for (let i = 0; i < n; i++) { const j = rev[i]; if (j > i) { let t = re[i]; re[i] = re[j]; re[j] = t; t = im[i]; im[i] = im[j]; im[j] = t; } }
    for (let l = 1; l < n; l <<= 1) { const st = n / 2 / l; for (let k = 0; k < l; k++) { const wr = c[k * st], wi = s[k * st]; for (let i = k; i < n; i += 2 * l) { const j = i + l, xr = re[j] * wr - im[j] * wi, xi = re[j] * wi + im[j] * wr; re[j] = re[i] - xr; im[j] = im[i] - xi; re[i] += xr; im[i] += xi; } } }
  };
}
const hann = n => Float64Array.from({ length: n }, (_, i) => .5 - .5 * Math.cos(2 * Math.PI * (i + .5) / n));
// Betragsspektren zweier reeller Signale in einem Durchgang; Bild t ist um t*hop zentriert
function stft(a, b, n, hop, T, K, keep) {
  const f = fftPlan(n), w = hann(n), re = new Float64Array(n), im = new Float64Array(n), A = new Float32Array(T * K), B = new Float32Array(T * K);
  for (let t = 0; t < T; t++) {
    const o = Math.round(t * hop) - n / 2; for (let i = 0; i < n; i++) { const j = o + i; if (j >= 0 && j < a.length) { re[i] = a[j] * w[i]; im[i] = b[j] * w[i]; } else re[i] = im[i] = 0; }
    f(re, im);
    for (let k = 0; k < K; k++) { const q = k ? n - k : 0, xr = (re[k] + re[q]) / 2, xi = (im[k] - im[q]) / 2, yr = (im[k] + im[q]) / 2, yi = (re[q] - re[k]) / 2; A[t * K + k] = Math.hypot(xr, xi); B[t * K + k] = Math.hypot(yr, yi); }
  }
  return [A, B];
}
function median(buf, n) { for (let i = 1; i < n; i++) { const v = buf[i]; let j = i - 1; while (j >= 0 && buf[j] > v) { buf[j + 1] = buf[j]; j--; } buf[j + 1] = v; } return buf[n >> 1]; }
function hpss(M, T, K) {                                                    // weiche Maske: Anteil des Harmonischen je Zelle
  const R = new Float32Array(T * K), b = new Float64Array(9);
  for (let t = 0; t < T; t++) for (let k = 0; k < K; k++) {
    let n = 0; for (let d = -4; d <= 4; d++) { const u = t + d * 3; if (u >= 0 && u < T) b[n++] = M[u * K + k]; } const h = median(b, n);
    n = 0; for (let d = -4; d <= 4; d++) { const u = k + d * 3; if (u >= 0 && u < K) b[n++] = M[t * K + u]; } const p = median(b, n);
    R[t * K + k] = h * h / (h * h + p * p + 1e-12);
  }
  return R;
}
const hz = m => 440 * 2 ** ((m - 69) / 12), midi = f => 69 + 12 * Math.log2(f / 440);
const mean = a => { let s = 0; for (const v of a) s += v; return s / (a.length || 1); };
const quant = (a, q) => { const s = Float64Array.from(a).sort(); return s.length ? s[Math.min(s.length - 1, Math.floor(q * s.length))] : 0; };

// ---------------------------------------------------------------- Schlag: Anschlagkurven in 5-ms-Schritten, gerades Tempo, langsam nachgefuehrt
function onsets(x) {
  const n = 512, hop = 80, K = 256, T = Math.floor(x.length / hop), [A] = stft(x, x, n, hop, T, K), band = [[1, 4], [5, 14], [40, 128], [160, 250]], E = band.map(() => new Float64Array(T));
  for (let k = 0; k < T * K; k++) A[k] = Math.log1p(50 * A[k] / n * 4);
  band.forEach(([a, b], j) => { for (let t = 3; t < T; t++) { let s = 0; for (let k = a; k <= b; k++) { const d = A[t * K + k] - A[(t - 3) * K + k]; if (d > 0) s += d; } E[j][t] = s / (b - a + 1); } });
  E.forEach(e => { const s = quant(e, .98) || 1; for (let t = 0; t < T; t++) e[t] = Math.min(1.5, e[t] / s); });
  return { E, T, dt: hop / SR };
}
function tempo(on) {
  const { E, T, dt } = on, e = new Float64Array(T); for (let t = 0; t < T; t++) e[t] = E[0][t] + .5 * E[1][t] + E[2][t] + .4 * E[3][t];
  const m = mean(e); for (let t = 0; t < T; t++) e[t] -= m;
  const sm = new Float64Array(T); for (let t = 2; t < T - 2; t++) sm[t] = (e[t - 2] + 2 * e[t - 1] + 3 * e[t] + 2 * e[t + 1] + e[t + 2]) / 9;
  const ac = l => { let s = 0; const i = Math.floor(l), f = l - i; for (let t = 0; t < T - i - 1; t += 2) s += sm[t] * (sm[t + i] * (1 - f) + sm[t + i + 1] * f); return s / (T - i); };
  let best = [-1e9, 120]; for (let b = 70; b <= 180; b += .5) { const p = 60 / b / dt, s = (ac(p) + .7 * ac(2 * p) + .7 * ac(4 * p) + .4 * ac(p / 2)) * Math.exp(-.5 * (Math.log2(b / 118) / .55) ** 2); if (s > best[0]) best = [s, b]; }
  const kamm = (b, a, z) => { const p = 60 / b / dt; let q = [-1e9, 0]; for (let o = 0; o < p; o++) { let s = 0, n = 0; for (let t = a + o; t < z - 1; t += p) { const i = Math.floor(t); s += sm[i] + (sm[i + 1] - sm[i]) * (t - i); n++; } s /= n || 1; if (s > q[0]) q = [s, a + o]; } return q; };
  let fine = [-1e9]; for (let b = best[1] - 1.5; b <= best[1] + 1.5; b += .02) { const q = kamm(b, 0, T); if (q[0] > fine[0]) fine = [q[0], b, q[1]]; }
  const p = 60 / fine[1] / dt, n = Math.ceil(T / p) + 1, off = new Float64Array(n);                                  // Nachfuehrung: in Fenstern von 16 Schlaegen den besten Versatz suchen, geglaettet
  const dev = 18, S = []; for (let i = 0; i < n; i++) { const r = new Float64Array(2 * dev + 1); for (let d = -dev; d <= dev; d++) { let s = 0; for (let j = i - 8; j <= i + 8; j++) { const t = Math.round(fine[2] + j * p + d); if (t >= 0 && t < T) s += sm[t]; } r[d + dev] = s; } S.push(r); }
  let C = S[0].slice(); const bk = []; for (let i = 1; i < n; i++) { const D = new Float64Array(2 * dev + 1), B = new Int16Array(2 * dev + 1); for (let a = 0; a <= 2 * dev; a++) { let q = -1e9, w = 0; for (let b = Math.max(0, a - 1); b <= Math.min(2 * dev, a + 1); b++) { const v = C[b] - (a !== b ? 1.2 : 0); if (v > q) { q = v; w = b; } } D[a] = q + S[i][a]; B[a] = w; } bk.push(B); C = D; }
  let j = C.indexOf(Math.max(...C)); for (let i = n - 1; i >= 0; i--) { off[i] = j - dev; if (i) j = bk[i - 1][j]; }
  const beat = i => { const k = Math.max(0, Math.min(n - 1, i)), a = Math.floor(k), f = k - a; return (fine[2] + i * p + off[a] * (1 - f) + off[Math.min(n - 1, a + 1)] * f) * dt; };
  return { bpm: fine[1], beat, n };
}
function vit(n, T, em, tr) {                                                // allgemeines Viterbi: em(t, i), tr(i, j, t)
  let C = new Float64Array(n); const bk = []; for (let i = 0; i < n; i++) C[i] = em(0, i);
  for (let t = 1; t < T; t++) { const D = new Float64Array(n), B = new Int16Array(n); for (let j = 0; j < n; j++) { let q = -1e18, w = 0; for (let i = 0; i < n; i++) { const v = C[i] + tr(i, j, t); if (v > q) { q = v; w = i; } } D[j] = q + em(t, j); B[j] = w; } bk.push(B); C = D; }
  let j = 0; for (let i = 1; i < n; i++) if (C[i] > C[j]) j = i; const o = new Int16Array(T); for (let t = T - 1; t >= 0; t--) { o[t] = j; if (t) j = bk[t - 1][j]; } o.wert = Math.max(...C); return o;
}
const DUR = [6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88], MOLL = [6.33, 2.68, 3.52, 5.38, 2.6, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17], SK = [[0, 2, 4, 5, 7, 9, 11], [0, 2, 3, 5, 7, 8, 10]];
function korr(a, b) { const x = mean(a), y = mean(b); let s = 0, p = 0, q = 0; for (let i = 0; i < a.length; i++) { s += (a[i] - x) * (b[i] - y); p += (a[i] - x) ** 2; q += (b[i] - y) ** 2; } return s / Math.sqrt(p * q + 1e-12); }

// Bassband: 2 kHz Abtastrate, 256-ms-Fenster; je Rasterschritt Salienz fuer MIDI 24-55
const B0 = 24, BN = 32;
function basslinie(M, T, grid, S, seg, tun) {
  const n = Math.floor(M.length / 8), x = new Float32Array(n), w = hann(33); let ws = 0; for (const v of w) ws += v;
  for (let i = 0; i < n; i++) { let s = 0; for (let j = 0; j < 33; j++) s += w[j] * (M[i * 8 + j - 16] || 0); x[i] = s / ws; }
  const N = 512, K = 200, [A] = stft(x, x, N, 40, T, K), d = 2000 / N, at = (t, f) => { const k = f / d, i = Math.floor(k); return i >= K - 1 ? 0 : A[t * K + i] + (A[t * K + i + 1] - A[t * K + i]) * (k - i); };
  const F = new Float32Array(T * BN), pk = (t, f) => Math.max(at(t, f * .985), at(t, f), at(t, f * 1.015));
  for (let t = 0; t < T; t++) for (let i = 0; i < BN; i++) { const f = hz(B0 + i + tun), a = pk(t, f), b = pk(t, 2 * f), c = pk(t, 3 * f), u = pk(t, f / 2); F[t * BN + i] = P.b1 * Math.sqrt(a) + P.b2 * Math.sqrt(Math.min(b, 6 * a)) + P.b3 * Math.sqrt(Math.min(c, 6 * a)) - P.bu * Math.sqrt(Math.min(u, a)); }
  const sal = [], ch = []; for (let s = 0; s < S; s++) { const [a, z] = seg(s), v = new Float64Array(BN), c = new Float64Array(12); for (let t = a; t < z; t++) for (let i = 0; i < BN; i++) v[i] += F[t * BN + i] / Math.max(1, z - a); const m = mean(v); for (let i = 0; i < BN; i++) { v[i] = Math.max(0, v[i] - m); const loc = v[i] >= (v[i - 1] || 0) && v[i] >= (v[i + 1] || 0); if (loc && i < 28) c[(B0 + i) % 12] += v[i] ** (1 + P.bl); } sal.push(v); ch.push(c); }
  return { sal, ch };
}
const QU = [[0, 4, 7], [0, 3, 7], [0, 4, 7, 10], [0, 3, 7, 10], [0, 4, 7, 11], [0, 5, 7], [0, 3, 7, 10, 14]];
const P = { vf: .9, vs: 1, vb: 45, vz: .35, ak: 1.8, kw: .08, q9: 0, b5: .2, bl: 1, b1: .55, b2: .9, b3: .7, bu: 1, bw: 5, cw: 3.5, ex: 1.15, hd: .85, h1: 1, ce: 2, rest: .25, sk: .15, mid: .8, rc: .5, nc: .25 };
export const param = o => Object.assign(P, o);
export function analyse(L, R, melde = () => {}) {
  const N = Math.min(L.length, R.length), M = new Float32Array(N), D = new Float32Array(N); let pk = 1e-6;
  for (let i = 0; i < N; i++) { M[i] = (L[i] + R[i]) / 2; D[i] = (L[i] - R[i]) / 2; pk = Math.max(pk, Math.abs(M[i])); } for (let i = 0; i < N; i++) { M[i] /= pk; D[i] /= pk; }
  const T = Math.floor(N / H), K = 640, df = SR / NN;                       // bis 5 kHz
  melde(.03); const [mm, ms] = stft(M, D, NN, H, T, K); melde(.2); const hm = hpss(mm, T, K); melde(.4);
  const on = onsets(M), tp = tempo(on); melde(.5);
  // Stimmung: mittlere Abweichung der Spektralgipfel vom Halbtonraster
  let tx = 0, ty = 0; const PF = [], PA = [], PC = [];                      // Gipfel je Bild: Halbton, Staerke, Mitten-Anteil
  for (let t = 0; t < T; t++) { const f = [], a = [], c = []; const o = t * K; for (let k = 6; k < K - 1; k++) { const v = mm[o + k]; if (v > mm[o + k - 1] && v >= mm[o + k + 1] && v > .15) { const x = Math.log(mm[o + k - 1] + 1e-9), y = Math.log(v), z = Math.log(mm[o + k + 1] + 1e-9), d = (x - z) / (2 * (x - 2 * y + z)), m = midi((k + d) * df), g = v * hm[o + k]; f.push(m); a.push(g); const s = ms[o + k]; c.push(Math.max(0, 1 - 1.6 * s / (v + 1e-9))); if (k > 25) { const w = Math.sqrt(g); tx += w * Math.cos(2 * Math.PI * m); ty += w * Math.sin(2 * Math.PI * m); } } } PF.push(f); PA.push(a); PC.push(c); }
  const tun = Math.atan2(ty, tx) / 2 / Math.PI;
  // Chroma je Achtel, daraus Tonart und Akkorde
  const ns = 4, grid = []; let G0 = 0; while (tp.beat(G0) > 0) G0--; while (tp.beat(G0 + 1) <= 0) G0++;                     // Raster: Schritt 0 liegt auf einem Schlag am oder vor dem Anfang
  for (let i = G0 * ns; ; i++) { const t = tp.beat(i / ns) / HOP; if (t >= T) break; grid.push(t); }
  const S = grid.length, seg = i => [Math.max(0, Math.round(grid[i])), Math.max(0, Math.min(T, i + 1 < S ? Math.round(grid[i + 1]) : T))];
  const ch = [], cb = []; for (let s = 0; s < S; s++) { const c = new Float64Array(12), b = new Float64Array(12), [a, z] = seg(s); for (let t = a; t < z; t++) for (let i = 0; i < PF[t].length; i++) { const m = PF[t][i] - tun, r = Math.round(m), w = Math.max(0, 1 - Math.abs(m - r) * 2.2); if (m > 91) break; if (m < 52) b[(r + 120) % 12] += w * PA[t][i]; else c[r % 12] += w * Math.sqrt(PA[t][i]) * (m < 76 ? 1 : .5); } ch.push(c); cb.push(b); }
  const all = new Float64Array(12); ch.forEach(c => { const n = Math.hypot(...c) + 1e-9; for (let i = 0; i < 12; i++) all[i] += c[i] / n; });
  const keys = []; for (let r = 0; r < 12; r++) for (const mo of [0, 1]) { const v = korr(all, all.map((_, i) => (mo ? MOLL : DUR)[(i - r + 12) % 12])); keys.push([v, r, mo]); } keys.sort((a, b) => b[0] - a[0]);
  let key, sc = null, chord0 = null; const leiter = k => { const o = new Uint8Array(12); SK[k[2]].forEach(i => { o[(i + k[1]) % 12] = 1; }); return o; };
  // Akkorde im Achtelraster: Dur, Moll, Septimen und Vorhalt; gespielt wird spaeter der Dreiklang
  const QB = [.12, .1, 0, 0, -.05, -.25, P.q9], NC = 12 * QU.length, tpl = [];
  for (let i = 0; i < NC; i++) { const r = i % 12, v = new Float64Array(12).fill(-.08); QU[i / 12 | 0].forEach((q, j) => { v[(r + q) % 12] = [1, .9, .9, .75, .7][j]; }); const n = Math.hypot(...v); tpl.push(v.map(x => x / n)); }
  const leise = quant(ch.map(c => Math.hypot(...c)), .5) * .12, nb = Math.floor(S / 2), bass = basslinie(M, T, grid, S, seg, tun), roh = [];
  for (let b = 0; b < nb; b++) {
    const c = new Float64Array(12), l = new Float64Array(12); for (const s of [b * 2, b * 2 + 1]) for (let i = 0; i < 12; i++) { c[i] += ch[s][i]; l[i] += bass.ch[s][i]; }
    const mi = Math.min(...c); for (let i = 0; i < 12; i++) c[i] -= mi * .7; const n = Math.hypot(...c), ln = Math.max(...l) + 1e-9, e = new Float64Array(NC);
    for (let k = 0; k < NC; k++) { let v = 0; for (let i = 0; i < 12; i++) v += tpl[k][i] * c[i]; const r = k % 12, q = QU[k / 12 | 0]; e[k] = (n < leise ? 0 : 6 * v / n) + P.bw * (l[r] + P.b5 * l[(r + 7) % 12] + .15 * l[(r + q[1]) % 12]) / ln + QB[k / 12 | 0] * 4; }
    roh.push(e);
  }
  let cem; for (const k of keys.slice(0, 5)) {                              // Tonart: die, mit der die Akkordfolge am besten aufgeht
    const q = leiter(k), dia = Float64Array.from({ length: NC }, (_, i) => { let d = 0; for (const x of QU[i / 12 | 0]) d += q[(i + x) % 12] - 1; return .7 * d; }), e = roh.map(z => z.map((v, i) => v + dia[i]));
    const w = vit(NC, nb, (t, i) => e[t][i], (i, j) => i === j ? 0 : i % 12 === j % 12 ? -1.5 : -P.cw); w.wert += k[0] * nb * P.kw; if (!chord0 || w.wert > chord0.wert) { chord0 = w; key = k; sc = q; cem = e; }
  }
  // Taktanfang: dort wechseln Akkorde, dort sitzt die Kick; danach noch einmal mit Taktgewicht
  const bph = new Float64Array(8), kick = s => { const i = Math.round(grid[s] * 4); let m = 0; for (let d = -4; d <= 6; d++) m = Math.max(m, on.E[0][i + d] || 0); return m; };
  for (let b = 1; b < nb; b++) if (chord0[b] % 12 !== chord0[b - 1] % 12) bph[b % 8]++; for (let b = 0; b < nb; b++) bph[b % 8] += b & 1 ? -1 : .15 * kick(b * 2);
  let bar = 0; for (let i = 1; i < 8; i++) if (bph[i] > bph[bar]) bar = i;
  const chord = vit(NC, nb, (t, i) => cem[t][i], (i, j, t) => i === j ? 0 : i % 12 === j % 12 ? -1.5 : -P.cw * [.5, 1.7, 1.2, 1.4, .7, 1.7, 1.1, .9][(t - bar + 8) % 8]); melde(.6);
  const bar16 = bar * 2;
  // ---- Bass: ein Ton je Sechzehntel, Viterbi mit Akkordwissen; Anschlag, wenn es im Bassband knallt
  const bs = [], bq = []; for (let s = 0; s < S; s++) bq.push(Math.max(...bass.sal[s])); const bm = quant(bq, .8) + 1e-9;
  const bv = vit(BN + 1, S, (s, i) => { if (i === BN) return .32 * 3; const q = chord[Math.min(nb - 1, s >> 1)], m = B0 + i, r = (m - q % 12 + 120) % 12, d = QU[q / 12 | 0]; return 3 * bass.sal[s][i] / Math.max(bm * .6, bq[s]) * Math.min(1, bq[s] / bm * 1.6) + (r === 0 ? .5 : r === 7 ? .15 : d.includes(r) ? 0 : -.35) + (sc[m % 12] ? 0 : -.5) + (m < 27 ? -.6 : m > 43 ? -.05 * (m - 43) : 0); }, (i, j, t) => i === j ? 0 : i === BN || j === BN ? -.7 : -1.1 - (t & 1 ? .5 : 0) - (Math.abs(i - j) === 12 ? .5 : 0));
  const hit = (e, s) => { const i = Math.round(grid[s] * 4); let m = 0; for (let d = -5; d <= 7; d++) m = Math.max(m, e[i + d] || 0); return m; };
  // ---- Melodie: Summe der Obertoene, Mitte bevorzugt; ein Zustand je Halbton und Pause
  const L0 = 48, LN = 37, melod = ce => {
    const sm = new Float32Array(T * LN), ls = [], lq = [];
    for (let t = 0; t < T; t++) for (let i = 0; i < PF[t].length; i++) {
      const p = PF[t][i]; if (p < 47) continue; const g = ((PC[t][i] ** ce) * mm[t * K + Math.min(K - 1, Math.round(hz(p) / df))]) ** P.ex; if (g <= 0) continue;
      for (let h = 1, w = 1; h <= 10; h++, w *= P.hd) { const m = p - tun - 12 * Math.log2(h) - L0; if (m < -1) break; for (let j = Math.max(0, Math.ceil(m - .7)); j <= Math.min(LN - 1, m + .7); j++) sm[t * LN + j] += g * w * (1 - Math.abs(m - j) / .7) * (h === 1 ? P.h1 : 1); }
    }
    for (let s = 0; s < S; s++) { const [a, z] = seg(s), v = new Float64Array(LN); for (let t = a; t < z; t++) for (let j = 0; j < LN; j++) v[j] += sm[t * LN + j] / Math.max(1, z - a); ls.push(v); lq.push(Math.max(...v)); }
    const lm = quant(lq, .8) + 1e-9, spur = (mc, mid, rest) => vit(LN + 1, S, (s, j) => { if (j === LN) return 3 * rest; const m = L0 + j; return 3 * ls[s][j] / Math.max(lm * .55, lq[s]) * Math.min(1, lq[s] / lm * 1.5) + (sc[m % 12] ? 0 : -P.sk) - mid * Math.abs(m - mc) / 12; }, (i, j, t) => i === j ? 0 : i === LN || j === LN ? -P.rc : -P.nc - .06 * Math.abs(i - j) - (t & 1 ? .15 : 0));
    return { ls, lq, lm, spur };
  };
  const g1 = melod(P.ce), erst = g1.spur(62, .5, P.rest), lq = g1.lq, mitte = quant(Array.from(erst).map((j, s) => [j, lq[s]]).filter(x => x[0] < LN && x[1] > g1.lm * .5).map(x => x[0] + L0), .5) || 62, lv = g1.spur(Math.max(56, Math.min(74, mitte)), P.mid, P.rest); melde(.8);   // zweiter Durchgang um die mittlere Lage der Stimme
  // Wo laenger niemand singt, uebernimmt das fuehrende Instrument (egal, wo es im Stereobild steht)
  const g2 = melod(0), iv = g2.spur(70, .4, .2), voll = s => { let n = 0; for (let i = s; i < Math.min(S, s + 16); i++) n += lv[i] < LN; return n; }, lead = Int16Array.from(lv); melde(.9);
  for (let s = 0; s < S;) { let e = Math.min(S, s + 16); if (voll(s) <= 6) { while (e < S && lv[e] === LN) e++; for (let i = s; i < e; i++) { lead[i] = iv[i]; lq[i] = g2.lq[i] / g2.lm * g1.lm; } s = e; } else s++; }
  return { ch, T, M, D, mm, ms, hm, K, df, on, tp, tun, PF, PA, PC, grid, S, seg, key, sc, chord, bass, nb, bar16, bv: Array.from(bv, i => i === BN ? 0 : B0 + i), gesang: Array.from(lv, j => j === LN ? 0 : L0 + j), lv: Array.from(lead, j => j === LN ? 0 : L0 + j), lq, hit, melde, pk };
}

// ---------------------------------------------------------------- Partitur: 40 Byte je 20 ms, davor 40 Byte Kopf (Aufbau siehe apps/sidify/noten.s)
// 0 Bass 1 Bass-Pegel ($80 Anschlag) 2 Melodie 3 Pegel 4 Akkord 5-7 Akkordtoene 8 $80 Anschlag, 1 klingt 9 Schlagzeug (1 Bum 2 Zack 3 Tss) 10 Schlag (1) Takt (2) gesungen (4) 11-35 Spektrum, 50 Halbtoene zu 4 Bit
export const ROW = 40, LAG = 2;                                             // LAG: Noten zwei Bilder frueher, wegen des harten Neustarts im C64
export function partitur(L, R, melde = () => {}) {
  const a = analyse(L, R, melde), { T, S, grid, seg, chord, nb, bar16, on, hit, mm, K, df, tun } = a, lv = a.lv.slice(), bv = a.bv.slice(), o = new Uint8Array(ROW * (T + 1)), pos16 = s => ((s - bar16) % 16 + 16) % 16;
  const kurz = v => { for (let s = 1; s < S - 1; s++) if (v[s] !== v[s - 1] && v[s] !== v[s + 1]) { if (v[s - 1] === v[s + 1]) v[s] = v[s - 1]; else if (!v[s - 1] && !v[s + 1]) v[s] = 0; else if (!v[s]) v[s] = v[s - 1]; } }; kurz(lv); kurz(bv);
  // Pegel je Schritt; ein Ton schlaegt neu an, wenn er wechselt oder das Original deutlich neu ansetzt
  const lt = quant(a.lq, .95) + 1e-9, peg = (v, t) => Math.max(6, Math.min(15, Math.round(15 + 3.2 * Math.log2(v / t + 1e-6)))), neu = (v, s, e, g) => v[s] && (v[s] !== v[s - 1] || hit(e, s) > g && hit(e, s) > 1.4 * Math.min(hit(e, s - 1 < 0 ? 0 : s - 1), s + 1 < S ? hit(e, s + 1) : 9)), bn = [], ln = [];
  for (let s = 0; s < S; s++) { bn.push(neu(bv, s, on.E[0], .55)); ln.push(!!lv[s] && (lv[s] !== lv[s - 1] || s > 1 && a.lq[s] > 1.45 * a.lq[s - 1] && hit(on.E[1], s) > .45)); }
  // Schlagzeug: Anschlagstaerke gemischt mit dem Mittel derselben Stelle im Takt
  const mit = e => { const m = new Float64Array(16), n = new Float64Array(16), h = []; for (let s = 0; s < S; s++) { h.push(hit(e, s)); m[pos16(s)] += h[s]; n[pos16(s)]++; } return h.map((x, s) => .5 * x + .5 * m[pos16(s)] / n[pos16(s)]); }, [h0, h1, h2, h3] = on.E.map(mit), dr = new Uint8Array(S), hell = s => h1[s] + h3[s], halb = p => { let x = 0, n = 0; for (let s = 0; s < S; s++) if (pos16(s) % 8 === p) { x += hell(s); n++; } return x / n; }, sw = (halb(0) + halb(4)) / 2, gerade = halb(4) > halb(0) * 1.06;
  const bum = 1.08 * quant(h0.filter((_, s) => pos16(s) % 2 === 0), .5);                                                      // neben den Schlaegen zaehlt nur, was lauter ist als der Bass
  for (let s = 0; s < S; s++) { const st = Math.max(h0[s], h2[s]), p = pos16(s) % 8; if (st > .75 && (h0[s] > .7 || h2[s] > .7)) dr[s] = (gerade ? p === 4 || p % 4 && hell(s) > sw * 1.15 : hell(s) > sw * 1.12) ? 2 : h0[s] > .5 && (p % 4 === 0 || h0[s] > bum) ? 1 : h3[s] > .3 ? 3 : 0; else if (h3[s] > .42) dr[s] = 3; }
  // Akkordlage: drei Toene um MIDI 62, kleinste Bewegung
  let lage = [58, 62, 65]; const lagen = [];
  const ab = []; for (let b = 0; b < nb; b++) {                             // gleich bleiben, solange der Akkord bleibt, hoechstens einen halben Takt
    if (b && chord[b] === chord[b - 1] && (2 * b - bar16) % 8) { lagen.push(lage); continue; } ab.push(b);
    const r = chord[b] % 12, q = QU[chord[b] / 12 | 0], kl = new Float64Array(12); for (let e = b; e < nb && chord[e] === chord[b] && (e === b || (2 * e - bar16) % 8); e++) for (const s of [e * 2, e * 2 + 1]) for (let i = 0; i < 12; i++) kl[i] += a.ch[s][i];
    const w = Array.from(kl, (x, i) => x * (q.some(y => (r + y) % 12 === i) ? P.ak : 1) * (a.sc[i] ? 1 : .5)), t = w.map((_, i) => i).sort((x, y) => w[y] - w[x]).slice(0, 3).sort((x, y) => x - y);     // die drei Toene, die wirklich klingen; Akkordtoene bevorzugt
    let best = null; for (let u = 0; u < 3; u++) for (let m = 53; m <= 65; m++) if (m % 12 === t[u]) { const v = [m]; for (const w of [1, 2]) { let x = v[w - 1] + 1; while (x % 12 !== t[(u + w) % 3]) x++; v.push(x); } const c = v.reduce((z, x, i) => z + Math.abs(x - lage[i]), 0) + .5 * Math.abs(v[1] - 62); if (!best || c < best[0]) best = [c, v]; }
    lage = best[1]; lagen.push(lage);
  }
  const lw = quant(a.bass.sal.map(v => Math.max(...v)), .95) + 1e-9, leise = quant(a.lq, .5) * .05, set = (t, i, v) => { if (t >= 0 && t < T) o[ROW * (t + 1) + i] = v; };
  for (let s = 0; s < S; s++) {
    const [x, z] = seg(s), b = Math.min(nb - 1, s >> 1), v = lagen[b], q = chord[b], ck = (QU[q / 12 | 0][1] === 3 ? 12 : 0) + q % 12, ca = s % 2 === 0 && ab.includes(b), bl = peg(Math.max(...a.bass.sal[s]), lw), ll = peg(a.lq[s], lt);
    for (let t = x; t < z; t++) { const e = t === x, u = t - LAG; set(u, 0, bv[s]); set(u, 1, bv[s] ? bl | (e && bn[s] ? 128 : 0) : 0); set(u, 2, lv[s]); set(u, 3, lv[s] ? ll | (e && ln[s] ? 128 : 0) : 0); set(u, 4, ck); set(u, 5, v[0]); set(u, 6, v[1]); set(u, 7, v[2]); set(u, 8, (e && ca ? 128 : 0) | (a.lq[s] > leise || bv[s] ? 1 : 0)); if (e) { set(t, 9, dr[s]); set(t, 10, o[ROW * (t + 1) + 10] | (pos16(s) % 4 ? 0 : pos16(s) ? 1 : 3)); } if (a.gesang[s] && u >= 0) o[ROW * (u + 1) + 10] |= 4; }
  }
  for (let t = T - LAG; t < T; t++) for (let i = 4; i < 8; i++) o[ROW * (t + 1) + i] = o[ROW * (T - LAG) + i];
  // Bild: 50 Halbtoene ab MIDI 33
  let ref = 1e-3; for (let t = 0; t < T; t++) { let mx = 0; const e = new Float64Array(50); for (let i = 0; i < 50; i++) { const c = hz(33 + i + tun) / df, w = Math.max(.6, c * .03); let m = 0; for (let k = Math.max(1, Math.round(c - w)); k <= c + w; k++) m = Math.max(m, mm[t * K + k]); e[i] = m * (1 + i / 25); mx = Math.max(mx, e[i]); } ref = Math.max(ref * .995, mx); for (let i = 0; i < 50; i++) { const n = Math.max(0, Math.min(8, Math.round(8 + 1.6 * Math.log2(e[i] / ref + 1e-9)))); if (n) o[ROW * (t + 1) + 11 + (i >> 1)] |= i & 1 ? n << 4 : n; } }
  o.set([75, 78, 1, T & 255, T >> 8, Math.round(a.tp.bpm), a.key[1] + 12 * a.key[2], Math.round((2 ** (tun / 12) - 1) * 4096) & 255]); melde(1); return { bytes: o, a, lv, bv, ln, bn, dr };
}
// ---------------------------------------------------------------- Gesang herausloesen: was in der Mitte steht und auf den Obertoenen der gesungenen Note liegt; 8 kHz, 8 Bit
export function gesang(r) {
  const { a } = r, { M, D, PF, PA, PC, gesang: gv, grid, S, seg, T, tun } = a, n = 1024, hop = 256, w = hann(n), f = fftPlan(n), N = M.length, o = new Float32Array(N + n), F0 = new Float64Array(T);
  for (let s = 0; s < S; s++) if (gv[s]) { const [x, z] = seg(s); for (let t = x; t < z; t++) { let b = 0, best = gv[s] + tun; for (const h of [1, 2, 3]) for (let i = 0; i < PF[t].length; i++) { const m = PF[t][i] - 12 * Math.log2(h), d = Math.abs(m - gv[s] - tun); if (d < P.vf && PA[t][i] * PC[t][i] * (1 - d / 2) > b) { b = PA[t][i] * PC[t][i] * (1 - d / 2); best = m; } } F0[t] = hz(best); } }
  const re = new Float64Array(n), im = new Float64Array(n), d1 = SR / n;
  for (let t = 0; t * hop < N; t++) {
    const p = t * hop - n / 2, g = F0[Math.min(T - 1, Math.round(t * hop / H))]; if (!g) continue;
    for (let i = 0; i < n; i++) { const j = p + i, v = j >= 0 && j < N; re[i] = v ? M[j] * w[i] : 0; im[i] = v ? D[j] * w[i] : 0; } f(re, im);
    const mr = new Float64Array(n), mi = new Float64Array(n);
    for (let k = 1; k < n / 2; k++) {
      const q = n - k, xr = (re[k] + re[q]) / 2, xi = (im[k] - im[q]) / 2, yr = (im[k] + im[q]) / 2, yi = (re[q] - re[k]) / 2, m = Math.hypot(xr, xi), s = Math.hypot(yr, yi), F = k * d1, h = Math.max(1, Math.round(F / g)), dv = Math.abs(F - h * g);
      const mitte = Math.max(0, 1 - P.vs * s / (m + 1e-9)), kamm = Math.exp(-.5 * (dv / (P.vb + h * g * .012)) ** 2), gw = (F < 120 ? 0 : 1) * mitte * Math.max(kamm, F > 2500 ? P.vz : 0); mr[k] = xr * gw; mi[k] = xi * gw; mr[q] = mr[k]; mi[q] = -mi[k];
    }
    for (let i = 0; i < n; i++) mi[i] = -mi[i]; f(mr, mi); for (let i = 0; i < n; i++) if (p + i >= 0) o[p + i] += mr[i] / n * w[i] * (hop / n) * 8 / 3;
  }
  const l = Math.floor(N / 2), y = new Float32Array(l); for (let i = 0; i < l; i++) y[i] = .25 * (o[2 * i - 1] || 0) + .5 * o[2 * i] + .25 * o[2 * i + 1];
  // Lautstaerke angleichen, damit der 4-Bit-Wandler immer gut ausgesteuert ist
  let env = 0; const all = quant(Float32Array.from(y, Math.abs).filter((_, i) => i % 7 === 0), .98) + 1e-6, u = new Uint8Array(l); for (let i = 0; i < l; i++) { const v = Math.abs(y[i + 40] || 0); env = v > env ? env + (v - env) * .05 : env * .9996; u[i] = Math.max(0, Math.min(255, Math.round(128 + 100 * y[i] / Math.max(env, all * .3)))); }
  return { u8: u, roh: y };
}
// ---------------------------------------------------------------- 16 Bit fuer den Sampler im Ultimate (apps/sidify/hifi.s): 4 Bit je Wert, 64 Stufen
const STUFE = Int32Array.from({ length: 64 }, (_, i) => Math.round(16 * (32700 / 16) ** (i / 63))), WEITER = [-1, -1, 0, 0, 1, 2, 3, 4];
const NEXT = new Uint8Array(512), SCHRITT = new Int32Array(512); for (let k = 0; k < 64; k++) for (let m = 0; m < 8; m++) { NEXT[k * 8 + m] = Math.max(0, Math.min(63, k + WEITER[m])); SCHRITT[k * 8 + m] = (STUFE[k] >> 3) + m * (STUFE[k] >> 2); }
function packer(x, grenze) {                                                // x in 16-Bit-Werten; nib() packt den naechsten Wert, einen Schritt voraus geschaut
  let p = 0, k = 0, i = 0; const n = x.length;
  return { stand: () => [p & 255, p >> 8 & 255, k, 0], ist: () => p, nib() {
    const v = x[i] || 0, w = i + 1 < n ? x[i + 1] : 0, e = v - p, s = e < 0 ? 8 : 0, g = s ? -1 : 1, m0 = Math.max(0, Math.min(7, Math.round((Math.abs(e) - (STUFE[k] >> 3)) / (STUFE[k] >> 2)))); let best = 1e18, bm = 0, bp = p; i++;
    for (let m = Math.max(0, m0 - 1); m <= Math.min(7, m0 + 1); m++) { const q = p + g * SCHRITT[k * 8 + m]; if (q > grenze || q < -grenze) continue; const k2 = NEXT[k * 8 + m], a = Math.abs(w - q), m2 = Math.max(0, Math.min(7, Math.round((a - (STUFE[k2] >> 3)) / (STUFE[k2] >> 2)))), r = a - SCHRITT[k2 * 8 + m2], c = (v - q) * (v - q) + .7 * r * r; if (c < best) { best = c; bm = m; bp = q; } }
    if (best === 1e18) { const q = p + (p > 0 ? -1 : 1) * SCHRITT[k * 8]; p = q; k = NEXT[k * 8]; return q < p ? 8 : p > 0 ? 8 : 0; }
    p = bp; k = NEXT[k * 8 + bm]; return s | bm;
  } };
}
const TIEF = (() => { const n = 63, c = (n - 1) / 2, h = Float64Array.from({ length: n }, (_, i) => { const t = i - c, w = .42 - .5 * Math.cos(2 * Math.PI * (i + 1) / (n + 1)) + .08 * Math.cos(4 * Math.PI * (i + 1) / (n + 1)); return w * (t ? Math.sin(Math.PI * t * .47) / (Math.PI * t) : .47); }); const s = h.reduce((a, b) => a + b); return h.map(v => v / s); })();
export function halb(x) { const n = x.length >> 1, y = new Float32Array(n), c = 31; for (let i = 0; i < n; i++) { let s = 0; const o = 2 * i - c; for (let j = Math.max(0, -o), e = Math.min(63, x.length - o); j < e; j++) s += TIEF[j] * x[o + j]; y[i] = s; } return y; }
const VOR = 2;                                                              // der C64 rechnet die Zwischenwerte mit zwei Werten Verzug
export function packeGesang(y, bl) {                                        // y: 16 kHz, hoechstens +-16000
  const x = new Float32Array(bl * 256); x.set(y.subarray(VOR, VOR + x.length)); const e = packer(x, 16200), o = new Uint8Array(bl * 132);
  for (let b = 0, q = 0; b < bl; b++) { o.set(e.stand(), q); q += 4; for (let i = 0; i < 128; i++) o[q++] = e.nib() << 4 | e.nib(); } return o;
}
export function packeOriginal(L, R, bl) {                                   // L, R: 32 kHz
  const n = Math.min(L.length, bl * 512), M = new Float32Array(bl * 512), D = new Float32Array(bl * 512); let pk = 1e-6, sk = 1e-6; for (let i = 0; i < n; i++) { M[i] = (L[i] + R[i]) / 2; D[i] = (L[i] - R[i]) / 2; pk = Math.max(pk, Math.abs(L[i]), Math.abs(R[i])); }
  const S = halb(D); for (const v of S) sk = Math.max(sk, Math.abs(v)); let g = Math.min(29500 / pk, 15000 / sk);
  for (let v = 0; ; v++) {
    const a = packer(M.map(x => x * g), 32700), x = new Float32Array(bl * 256); for (let i = 0; i < x.length - VOR; i++) x[i] = S[i + VOR] * g; const c = packer(x, 16200), o = new Uint8Array(bl * 392), h = [0, 0, 0, 0], m = new Int32Array(512); let q = 0, mx = 0;
    for (let b = 0; b < bl; b++) {
      o.set(a.stand(), q); o.set(c.stand(), q + 4); q += 8; for (let i = 0; i < 256; i++) { const u = a.nib(); m[2 * i] = a.ist(); o[q++] = u << 4 | a.nib(); m[2 * i + 1] = a.ist(); }
      for (let i = 0; i < 256; i++) { const u = c.nib(); if (i & 1) o[q++] |= u; else o[q] = u << 4; h.shift(); h.push(c.ist()); const s0 = Math.abs(h[1]), s1 = Math.abs((9 * (h[1] + h[2]) - h[0] - h[3]) / 16); mx = Math.max(mx, Math.abs(m[2 * i]) + s0, Math.abs(m[2 * i + 1]) + s1); }
    }
    if (mx < 32760 || v > 5) return o; g *= 32000 / mx;
  }
}
// Gesang fuer 16 Bit: die Stimme voll, der Rest der Mitte leise darunter, damit nichts pumpt und blubbert
export function stimme(r, rest = .28) {
  const { a } = r, { M, D, PF, PA, PC, gesang: gv, S, seg, T, tun } = a, n = 1024, hop = 256, w = hann(n), f = fftPlan(n), N = M.length, o = new Float32Array(N + n), F0 = new Float64Array(T), sm = new Float64Array(n / 2);
  for (let s = 0; s < S; s++) if (gv[s]) { const [x, z] = seg(s); for (let t = x; t < z; t++) { let b = 0, best = gv[s] + tun; for (const h of [1, 2, 3]) for (let i = 0; i < PF[t].length; i++) { const m = PF[t][i] - 12 * Math.log2(h), d = Math.abs(m - gv[s] - tun), v = PA[t][i] * PC[t][i] * (1 - d / 2); if (d < P.vf && v > b) { b = v; best = m; } } F0[t] = hz(best); } }
  const re = new Float64Array(n), im = new Float64Array(n), mr = new Float64Array(n), mi = new Float64Array(n), d1 = SR / n; let ges = 0;
  for (let t = 0; t * hop < N; t++) {
    const p = t * hop - n / 2, g = F0[Math.min(T - 1, Math.round(t * hop / H))]; ges += ((g ? 1 : 0) - ges) * .4;
    for (let i = 0; i < n; i++) { const j = p + i, v = j >= 0 && j < N; re[i] = v ? M[j] * w[i] : 0; im[i] = v ? D[j] * w[i] : 0; } f(re, im); mr.fill(0); mi.fill(0);
    for (let k = 1; k < n / 2; k++) {
      const q = n - k, xr = (re[k] + re[q]) / 2, xi = (im[k] - im[q]) / 2, yr = (im[k] + im[q]) / 2, yi = (re[q] - re[k]) / 2, m = Math.hypot(xr, xi), s = Math.hypot(yr, yi), F = k * d1, mitte = Math.max(0, 1 - P.vs * s / (m + 1e-9));
      let v = 0; if (g) { const h = Math.max(1, Math.round(F / g)), dv = Math.abs(F - h * g); v = Math.exp(-.5 * (dv / (P.vb * 1.15 + h * g * .014)) ** 2); } if (F > 2500) v = Math.max(v, .85 * ges);
      const gw = F < 110 ? 0 : mitte * (rest + (1 - rest) * v) * Math.min(1, (F - 90) / 80); sm[k] = gw > sm[k] ? sm[k] + (gw - sm[k]) * .8 : sm[k] + (gw - sm[k]) * .45; mr[k] = xr * sm[k]; mi[k] = -xi * sm[k]; mr[q] = mr[k]; mi[q] = -mi[k];
    }
    f(mr, mi); for (let i = 0; i < n; i++) if (p + i >= 0) o[p + i] += mr[i] / n * w[i] * (hop / n) * 8 / 3;
  }
  const y = o.subarray(0, N), all = quant(Float32Array.from(y, Math.abs).filter((_, i) => i % 7 === 0), .97) + 1e-6; let env = all * .5; const z = new Float32Array(N);
  for (let i = 0; i < N; i++) { const v = Math.abs(y[Math.min(N - 1, i + 80)]); env = v > env ? env + (v - env) * .01 : env + (v - env) * .0002; const u = y[i] * (all / Math.max(env, all * .25)) ** .5 / all * .55; z[i] = 15500 * Math.tanh(u); }     // sanft verdichten, weich begrenzen
  return z;
}
export function alles32(L, R, hifi, melde = () => {}) {                       // 32 kHz stereo hinein
  const bl = Math.floor(L.length / 2560) * 5, n = bl * 512; L = L.subarray(0, n); R = R.subarray(0, n); const l = halb(L), q = halb(R), r = partitur(l, q, p => melde(p * (hifi ? .75 : .85))), o = { bytes: r.bytes, bpm: r.a.tp.bpm, key: Array.from(r.a.key) };
  if (!hifi) { o.gesang = gesang(r).u8; melde(1); return o; } r.a.mm = r.a.ms = r.a.hm = null;
  o.hgesang = packeGesang(stimme(r), bl); melde(.9); o.horig = packeOriginal(L, R, bl); melde(1); return o;
}
export function alles(L, R, melde = () => {}) { const r = partitur(L, R, p => melde(p * .85)), g = gesang(r); melde(1); return { bytes: r.bytes, gesang: g.u8, bpm: r.a.tp.bpm, key: Array.from(r.a.key) }; }
if (typeof WorkerGlobalScope !== 'undefined' && self instanceof WorkerGlobalScope) self.onmessage = e => { try { const r = alles32(e.data[0], e.data[1], e.data[2], p => self.postMessage({ p })); self.postMessage(r, [r.bytes.buffer, ...['gesang', 'hgesang', 'horig'].filter(k => r[k]).map(k => r[k].buffer)]); } catch (x) { self.postMessage({ fehler: String(x) }); } };
