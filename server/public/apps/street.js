// Handy-Seite von HOME STREET '85: Adresse suchen, Haeuser weg oder dazu, Kassette schicken, mitfahren
import { h, gamepad, buzz } from '/kauz.js';
export default function mount(el, api) {
  let M = null, weg = new Set(), neu = [], modus = 'weg', z = 1.1, mx = 0, my = 0, los = false;
  const utf = new TextEncoder(), info = h('div', { class: 'meldung', role: 'status' }, 'Wo hast du 1985 gewohnt? Oder heute?'), sag = (t, f) => { info.textContent = t; info.classList.toggle('fehler', !!f); };
  const feld = h('input', { type: 'text', maxlength: '120', placeholder: 'Straße Nummer, Ort', autocomplete: 'off', 'aria-label': 'Adresse' }), such = h('button', { class: 'haupt', type: 'submit' }, 'Suchen');
  const form = h('form', { class: 'spalte', onsubmit: async e => { e.preventDefault(); feld.blur(); if (feld.value.trim().length < 4) return sag('Bitte Straße, Hausnummer und Ort eingeben.', true); such.disabled = true; sag('Suche im Stadtplan … das dauert ein paar Sekunden.'); try { await api.upload('adresse', utf.encode(feld.value.trim())); feld.value = ''; } catch (x) { sag(x.message || 'Das hat nicht geklappt.', true); } such.disabled = false; } }, feld, such);
  const c = h('canvas', { width: 720, height: 720, 'aria-label': 'Karte mit Häusern', style: { width: '100%', borderRadius: '10px', background: '#171923' } }), g = c.getContext('2d');
  const X = x => 360 + (x - mx) * z * 2, Y = y => 360 - (y - my) * z * 2;
  function zeichne() {
    if (!M) return; g.clearRect(0, 0, 720, 720); g.lineCap = g.lineJoin = 'round';
    for (const pass of [0, 1]) for (const s of M.s) { g.beginPath(); s.p.forEach(([x, y], i) => i ? g.lineTo(X(x), Y(y)) : g.moveTo(X(x), Y(y))); g.lineWidth = (s.w * 2 + (pass ? 0 : 3)) * z * 2; g.strokeStyle = pass ? '#3a3f52' : '#232735'; g.stroke(); }
    const kasten = (x, y, a, l, w, fuell, rand) => { g.save(); g.translate(X(x), Y(y)); g.rotate(-a); const L = l * z * 2, W = w * z * 2; if (fuell) { g.fillStyle = fuell; g.fillRect(-L / 2, -W / 2, L, W); } if (rand) { g.strokeStyle = rand; g.lineWidth = 2; g.setLineDash(fuell ? [] : [5, 5]); g.strokeRect(-L / 2, -W / 2, L, W); } g.restore(); };
    M.h.forEach(([x, y, a, l, w], i) => weg.has(i) ? kasten(x, y, a, l, w, null, '#8f95ab') : kasten(x, y, a, l, w, i === M.ich ? '#edf171' : '#b0703a', '#0b0c12'));
    for (const [x, y] of neu) kasten(x, y, 0, 10, 9, '#75cec8', '#0b0c12');
    g.font = '600 20px system-ui'; g.textAlign = 'center'; g.fillStyle = '#f4f3e6'; g.strokeStyle = '#0b0c12'; g.lineWidth = 5; const da = new Set();
    for (const s of M.s) { if (!s.n || da.has(s.n)) continue; let b = null; for (let i = 1; i < s.p.length; i++) { const [x0, y0] = s.p[i - 1], [x1, y1] = s.p[i], px = X((x0 + x1) / 2), py = Y((y0 + y1) / 2), L = Math.hypot(x1 - x0, y1 - y0); if (px > 40 && px < 680 && py > 30 && py < 690 && (!b || L > b.L)) b = { L, px, py, a: Math.atan2(-(y1 - y0), x1 - x0) }; } if (!b) continue; da.add(s.n); let a = b.a; if (a > Math.PI / 2) a -= Math.PI; if (a < -Math.PI / 2) a += Math.PI; g.save(); g.translate(b.px, b.py); g.rotate(a); g.strokeText(s.n, 0, 7); g.fillText(s.n, 0, 7); g.restore(); }
  }
  let d = null; c.addEventListener('pointerdown', e => { c.setPointerCapture(e.pointerId); d = { x: e.clientX, y: e.clientY, mx, my, zug: false }; });
  c.addEventListener('pointermove', e => { if (!d) return; const f = 720 / c.getBoundingClientRect().width / z / 2, dx = e.clientX - d.x, dy = e.clientY - d.y; if (Math.hypot(dx, dy) > 9) d.zug = true; if (d.zug) { mx = Math.max(-380, Math.min(380, d.mx - dx * f)); my = Math.max(-380, Math.min(380, d.my + dy * f)); zeichne(); } });
  c.addEventListener('pointerup', e => { if (!d) return; const zug = d.zug; d = null; if (zug || !M) return; const r = c.getBoundingClientRect(), k = 720 / r.width, x = ((e.clientX - r.left) * k - 360) / z / 2 + mx, y = -((e.clientY - r.top) * k - 360) / z / 2 + my;
    if (modus === 'neu') { const i = neu.findIndex(q => Math.hypot(q[0] - x, q[1] - y) < 6); if (i >= 0) neu.splice(i, 1); else if (neu.length < 60) neu.push([+x.toFixed(1), +y.toFixed(1)]); else return sag('Mehr als 60 neue Häuser passen nicht.', true); }
    else { let b = -1, n = 7 / z + 2; const j = neu.findIndex(q => Math.hypot(q[0] - x, q[1] - y) < 6); if (j >= 0) neu.splice(j, 1); else { M.h.forEach(([u, v, a, l, w], i) => { const p = Math.abs((x - u) * Math.cos(a) + (y - v) * Math.sin(a)) - l / 2, q = Math.abs((y - v) * Math.cos(a) - (x - u) * Math.sin(a)) - w / 2, m = Math.max(p, q); if (m < n) { n = m; b = i; } }); if (b < 0) return; weg.has(b) ? weg.delete(b) : weg.add(b); } }
    buzz(10); sag(`${weg.size} Häuser weg, ${neu.length} dazu.`); zeichne(); });
  const schmal = { minWidth: '0', padding: '.85em .3em' }, mk = (t, m) => h('button', { style: { ...schmal, flex: '2 1 0' }, onclick: () => { modus = m; knoepfe(); } }, t), k1 = mk('Haus weg', 'weg'), k2 = mk('Haus dazu', 'neu'), knoepfe = () => { for (const [k, m] of [[k1, 'weg'], [k2, 'neu']]) { k.className = modus === m ? 'haupt' : ''; k.setAttribute('aria-pressed', modus === m); } }; knoepfe();
  const zoom = f => { z = Math.max(.45, Math.min(4, z * f)); zeichne(); }, sende = h('button', { class: 'haupt', onclick: async () => { sende.disabled = true; try { await api.upload('karte', utf.encode(JSON.stringify({ weg: [...weg], neu }))); sag('Die Kassette ist überspielt. Am C64 „Kassette vom Handy“ einlegen (F1).'); fahren(true); } catch (x) { sag(x.message || 'Das hat nicht geklappt.', true); } sende.disabled = false; } }, 'Kassette überspielen');
  const quelle = h('p', { style: { fontSize: '.8rem' } }, '© OpenStreetMap-Mitwirkende');
  const zeig = (e, an) => { e.style.display = an ? '' : 'none'; };
  const karte = h('div', { class: 'spalte' }, h('p', {}, '1985 stand noch nicht jedes Haus. Tippen ändert, Ziehen verschiebt.'), c, h('div', { class: 'reihe' }, k1, k2, h('button', { 'aria-label': 'Kleiner', style: schmal, onclick: () => zoom(1 / 1.4) }, '−'), h('button', { 'aria-label': 'Größer', style: schmal, onclick: () => zoom(1.4) }, '+')), sende, quelle);
  const pad = h('div', { class: 'spalte' }, gamepad(api, { fire: 'KLINGEL' }), h('p', {}, 'Du fährst mit. Links, rechts, vor, zurück. Vor einem Abo-Haus wirft die Klingel auch eine Zeitung.'));
  const wechsel = h('button', { onclick: () => fahren(!los) }, 'Mitfahren');
  function fahren(j) { los = j; zeig(pad, j); zeig(form, !j); zeig(karte, !j && !!M); wechsel.textContent = j ? 'Andere Adresse oder Karte ändern' : 'Mitfahren'; if (!j) zeichne(); }
  el.append(info, form, karte, pad, wechsel, h('p', { style: { fontSize: '.8rem' } }, 'Die Adresse geht nur an den Stadtplan-Dienst. Gespeichert wird bloß die Karte der Gegend.'));
  fahren(false);
  return { onEvent(kind, data) { if (kind === 31 && data && Array.isArray(data.h)) { M = data; weg = new Set(); neu = []; mx = M.x || 0; my = M.y || 0; sag(`${M.ort}: ${M.h.length} Häuser gefunden. Dein Haus ist gelb.`); fahren(false); } }, destroy() {} };
}
