// Gemeinsame Bausteine der Handy-Seiten. Ein Programm liefert public/apps/<key>.js mit: export default function mount(el, api) { ...; return { onEvent(kind, data), destroy() } }
export const C64 = ['#000000', '#ffffff', '#813338', '#75cec8', '#8e3c97', '#56ac4d', '#2e2c9b', '#edf171', '#8e5029', '#553800', '#c46c71', '#4a4a4a', '#7b7b7b', '#a9ff9f', '#706deb', '#b2b2b2'];
export function h(tag, attr = {}, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attr || {})) { if (k.startsWith('on') && typeof v === 'function') e.addEventListener(k.slice(2), v); else if (k === 'class') e.className = v; else if (k === 'style' && typeof v === 'object') Object.assign(e.style, v); else if (v === true) e.setAttribute(k, ''); else if (v !== false && v != null) e.setAttribute(k, v); }
  for (const c of kids.flat()) if (c != null) e.append(c.nodeType ? c : document.createTextNode(c)); return e;
}
export const buzz = ms => { try { navigator.vibrate && navigator.vibrate(ms); } catch {} };
// Steuerkreuz + Feuer. Bits: 1 hoch 2 runter 4 links 8 rechts 16 Feuer. api.joy(bits)
export function gamepad(api, { fire = 'LOS', fire2 = null } = {}) {
  let dir = 0, btn = 0; const out = () => api.joy(dir | btn), knob = h('i'), k = h('div', { class: 'kreuz', role: 'group', 'aria-label': 'Steuerkreuz' }, knob);
  const mv = e => { const r = k.getBoundingClientRect(); let x = (e.clientX - r.left) / r.width * 2 - 1, y = (e.clientY - r.top) / r.height * 2 - 1; const l = Math.hypot(x, y); if (l > .8) { x *= .8 / l; y *= .8 / l; } knob.style.transform = `translate(${x * 95}%,${y * 95}%)`; let d = 0; if (l > .26) { const a = Math.atan2(y, x) * 180 / Math.PI; if (a > -157.5 && a < -22.5) d |= 1; if (a > 22.5 && a < 157.5) d |= 2; if (Math.abs(a) > 112.5) d |= 4; if (Math.abs(a) < 67.5) d |= 8; } if (d !== dir) { dir = d; if (d) buzz(6); out(); } };
  const up = () => { dir = 0; knob.style.transform = ''; out(); };
  k.addEventListener('pointerdown', e => { k.setPointerCapture(e.pointerId); mv(e); e.preventDefault(); }); k.addEventListener('pointermove', e => { if (k.hasPointerCapture(e.pointerId)) mv(e); }); k.addEventListener('pointerup', up); k.addEventListener('pointercancel', up);
  const mk = (t, bit) => { const b = h('button', { class: 'feuer' }, t); b.addEventListener('pointerdown', e => { b.setPointerCapture(e.pointerId); btn |= bit; buzz(12); out(); e.preventDefault(); }); const u = () => { btn &= ~bit; out(); }; b.addEventListener('pointerup', u); b.addEventListener('pointercancel', u); return b; };
  return h('div', { class: 'pad' }, k, h('div', { class: 'spalte' }, fire2 && mk(fire2, 32), mk(fire, 16)));
}
// Foto waehlen/aufnehmen -> quadratisches <canvas> size x size (funktioniert ohne HTTPS ueber die Kamera-App)
export function photoButton(text, size, cb, { front = true } = {}) {
  const i = h('input', { type: 'file', accept: 'image/*', capture: front ? 'user' : 'environment', hidden: true });
  i.addEventListener('change', async () => { const f = i.files[0]; i.value = ''; if (!f) return; const b = await loadImage(f); const s = Math.min(b.width, b.height), c = h('canvas', { width: size, height: size }); c.getContext('2d').drawImage(b, (b.width - s) / 2, (b.height - s) / 2 * .8, s, s, 0, 0, size, size); cb(c); });
  return h('label', { class: 'knopf haupt' }, text, i);
}
async function loadImage(f) { try { return await createImageBitmap(f, { imageOrientation: 'from-image' }); } catch { const u = URL.createObjectURL(f), m = new Image(); await new Promise((o, x) => { m.onload = o; m.onerror = x; m.src = u; }); return m; } }
// Audiodatei waehlen/aufnehmen -> cb(Uint8Array vorzeichenlos 8 Bit mono, rate, sekunden)
export function audioButton(text, { rate = 8000, max = 60, record = false, onstate = () => {} }, cb) {
  const i = h('input', { type: 'file', accept: 'audio/*,.wav,.mp3,.m4a,.ogg', hidden: true, capture: record ? 'user' : null });
  i.addEventListener('change', async () => { const f = i.files[0]; i.value = ''; if (!f) return; onstate('Wird umgerechnet …'); try { cb(...await toPcm(await f.arrayBuffer(), rate, max)); } catch { onstate('Diese Datei kann das Handy nicht lesen.'); } });
  return h('label', { class: 'knopf haupt' }, text, i);
}
// Direktaufnahme: braucht HTTPS oder localhost; sonst liefert die Funktion null
export function recorder(text, { rate = 8000, max = 10, onstate = () => {} }, cb) {
  if (!window.isSecureContext || !navigator.mediaDevices || !window.MediaRecorder) return null;
  const b = h('button', { class: 'haupt' }, text); let rec = null;
  b.addEventListener('click', async () => {
    if (rec) return rec.stop(); let st; try { st = await navigator.mediaDevices.getUserMedia({ audio: true }); } catch { return onstate('Das Mikrofon ist nicht erlaubt.'); }
    const parts = []; rec = new MediaRecorder(st); rec.ondataavailable = e => parts.push(e.data); const t = setTimeout(() => rec && rec.stop(), max * 1000);
    rec.onstop = async () => { clearTimeout(t); st.getTracks().forEach(x => x.stop()); rec = null; b.textContent = text; try { cb(...await toPcm(await new Blob(parts).arrayBuffer(), rate, max)); } catch { onstate('Die Aufnahme war leer.'); } };
    rec.start(); b.textContent = 'Stopp'; onstate('Aufnahme läuft …');
  }); return b;
}
export async function toPcm(ab, rate, max) {
  const AC = window.AudioContext || window.webkitAudioContext, ac = new AC(), src = await ac.decodeAudioData(ab); ac.close(); const len = Math.min(max, src.duration), OC = window.OfflineAudioContext || window.webkitOfflineAudioContext, oc = new OC(1, Math.max(1, Math.ceil(len * 44100)), 44100), s = oc.createBufferSource(), f = oc.createBiquadFilter(); s.buffer = src; f.type = 'lowpass'; f.frequency.value = rate * .45; s.connect(f).connect(oc.destination); s.start(); const d = (await oc.startRendering()).getChannelData(0); let pk = 0; for (const x of d) pk = Math.max(pk, Math.abs(x)); const g = pk > .001 ? .97 / pk : 1, n = Math.floor(len * rate), o = new Uint8Array(n), q = 44100 / rate; for (let i = 0; i < n; i++) { const p = i * q, j = p | 0, a = d[j] || 0, b = d[j + 1] || a; o[i] = Math.max(0, Math.min(255, Math.round(128 + 127 * g * (a + (b - a) * (p - j))))); } return [o, rate, n / rate];
}
