'use strict';
// 38911: Kunos freie Antworten kommen von Claude. Ohne Schluessel, bei Fehlern oder am Limit: null, dann spricht der C64 seine festen Saetze.
// Umgebung: ANTHROPIC_API_KEY (noetig), KI_MODELL, KI_TAG (Antworten je Tag, ganzer Server), KI_RAUM (Antworten je Raum und Stunde)
const fs = require('fs'), path = require('path');
const MODELL = process.env.KI_MODELL || 'claude-opus-5-6', TAG = zahl(process.env.KI_TAG, 300), RAUM = zahl(process.env.KI_RAUM, 60);
const FRIST = 8500, BREIT = 38, ZEILEN = 3, MERKEN = 20;
const KUNO = fs.readFileSync(path.join(__dirname, 'spuk-kuno.txt'), 'utf8');
function zahl(s, vor) { const n = parseInt(s, 10); return Number.isFinite(n) && n >= 0 ? n : vor; }

const LAGE = [
  [1, 'Du hast dich noch nicht gezeigt.'], [2, 'Du hast gerade HALLO gesagt und nach dem Namen gefragt.'], [4, 'Du sitzt im Dunkeln und willst, dass jemand F7 drückt und Licht macht.'],
  [6, 'Das Licht ist an. Man sieht dein Zimmer.'], [8, 'Deine Tür ist zu. Du hast den Code vergessen, er hängt auf einem Bild im Zimmer.'], [10, 'Du rennst durch den Flur und bist zu langsam.'],
  [13, 'Eine Stimme will ein Wort hören. Du hast es wieder vergessen.'], [15, 'Der Löscher ist da und sucht deinen Namen auf seiner Liste. Du hast Angst.'],
  [16, 'Der Löscher ist weg. Du atmest auf.'], [18, 'Du stehst vor der Mauer bei 38911 und willst nach Hause.'], [99, 'Du bist fast zu Hause.']];
const lage = s => LAGE.find(([bis]) => s <= bis)[1];

// Saetze, die nur ein Automat sagt: lieber ein fester Satz als so einer
const AUTOMAT = /\b(ALS (KI|SPRACHMODELL)|SPRACHMODELL|CLAUDE|ANTHROPIC|ASSISTENT\w*|WIE KANN ICH (DIR|IHNEN)|KANN ICH DIR HELFEN|GUTE FRAGE|SPANNENDE FRAGE|DAS KLINGT (SPANNEND|TOLL|INTERESSANT)|ICH VERSTEHE, DASS|LASS UNS|FREUT MICH, DASS|ES IST WICHTIG|LETZTENDLICH|NICHT NUR .* SONDERN)\b/;

function setzen(t) {                                                       // Text -> hoechstens drei Zeilen zu 38 Zeichen, oder null
  t = String(t).toUpperCase().replace(/ß|ẞ/g, 'SS').replace(/[„“”"*_`]/g, '').replace(/[’‘´]/g, "'").replace(/…/g, '...').replace(/\s*[–—]\s*/g, '. ')
    .replace(/[^A-Z0-9ÄÖÜ .,!?'+:\n-]/g, ' ').replace(/[ \t]+/g, ' ').trim();
  if (!t || AUTOMAT.test(t.replace(/\n/g, ' '))) return null;
  const zeilen = [];
  for (const absatz of t.split(/\n+/)) {
    let z = '';
    for (const w of absatz.trim().split(' ')) {
      if (w.length > BREIT) return null;
      if (z && z.length + 1 + w.length > BREIT) { zeilen.push(z); z = w; } else z = z ? z + ' ' + w : w;
    }
    if (z) zeilen.push(z);
  }
  if (zeilen.length <= ZEILEN) return zeilen.join('\n');
  const kurz = zeilen.slice(0, ZEILEN).join('\n'), ende = Math.max(...['.', '!', '?'].map(c => kurz.lastIndexOf(c)));
  return ende > 0 ? kurz.slice(0, ende + 1) : null;                        // zu lang: am letzten ganzen Satz aufhoeren
}

let client = null, tag = '', heute = 0;
function frei(s) {                                                         // zaehlt mit und sagt, ob noch eine Antwort drin ist
  const jetzt = Date.now(), d = new Date(jetzt).toISOString().slice(0, 10); if (d !== tag) { tag = d; heute = 0; }
  s.zeiten = (s.zeiten || []).filter(t => jetzt - t < 3600000);
  if (heute >= TAG || s.zeiten.length >= RAUM) return false;
  heute++; s.zeiten.push(jetzt); return true;
}

const ki = {
  an: !!process.env.ANTHROPIC_API_KEY && TAG > 0, setzen,
  async fragen(messages) {                                                 // einzige Stelle, die ins Netz geht
    if (!client) { const { Anthropic } = require('@anthropic-ai/sdk'); client = new Anthropic({ maxRetries: 0, timeout: FRIST }); }
    const r = await client.beta.messages.create({
      model: MODELL, max_tokens: 2000, system: KUNO, messages, cache_control: { type: 'ephemeral' }, output_config: { effort: 'low' },
      ...(/haiku/.test(MODELL) ? {} : { betas: ['server-side-fallback-2026-07-01'], fallbacks: 'default' }),
    });
    return r.stop_reason === 'end_turn' ? r.content.filter(b => b.type === 'text').map(b => b.text).join('') : null;
  },
  async antwort({ raum, stufe, name, text, wer }) {
    if (!ki.an || !text) return null;
    const s = raum.state.ki || (raum.state.ki = { verlauf: [] });
    if (s.denkt || !frei(s)) return null;
    s.denkt = true; let uhr;
    try {
      const frage = { role: 'user', content: `(${lage(stufe | 0)})\n${wer ? `${wer} flüstert vom Handy` : `${name || 'Jemand'} tippt`}: ${text}` };
      const roh = await Promise.race([ki.fragen([...s.verlauf, frage]), new Promise(r => { uhr = setTimeout(r, FRIST, null); })]);
      const t = roh && setzen(roh); if (!t) return null;
      s.verlauf.push(frage, { role: 'assistant', content: t }); if (s.verlauf.length > MERKEN) s.verlauf.splice(0, s.verlauf.length - MERKEN);
      return t;
    } catch (e) { console.error('38911 KI:', e.status || '', e.name || 'Fehler'); return null; }    // nie den Text der Leute ins Log
    finally { clearTimeout(uhr); s.denkt = false; }
  },
};
module.exports = ki;
