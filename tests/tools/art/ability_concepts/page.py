"""Choice page for the concept boards: every board row with buttons A, B, C and a copy button for the chat."""
import json
from board import FORMS, ELS, LAYOUT, BW

EL_NAME = {k: n for k, n, _ in ELS}
EL_TINT = dict(steel='#b9c0cc', fire='#ff9a3c', ice='#7fd4ff', bolt='#9db8ff', wind='#8fe36a', earth='#d2a25a', light='#ffe08a', dark='#c08cff')

TEMPLATE = """<!DOCTYPE html>
<html lang="de"><head><meta charset="utf-8"><title>Fähigkeiten: Auswahl</title>
<style>
body{margin:0;background:#101218;color:#e8eaf0;font:16px/1.45 "Segoe UI",sans-serif}
#wrap{width:__BW__px;margin:0 auto;padding:16px 0 150px}
h1{font-size:30px;margin:8px 15px 4px}
p.lead{margin:0 15px 18px;color:#c8ccd6;max-width:1100px}
h2{font-size:24px;margin:34px 15px 6px;padding-top:10px;border-top:2px solid #2a2e3c}
.crop{overflow:hidden;width:__BW__px}
.crop img{display:block;width:__BW__px}
.pick{display:flex;flex-wrap:wrap;gap:10px;align-items:center;margin:0 15px 26px;padding:10px 12px;background:#1a1d26;border-left:5px solid var(--tint)}
.pick b{min-width:150px;color:var(--tint)}
.pick label{cursor:pointer;padding:7px 14px;border:1px solid #3a4052;border-radius:6px;background:#222632;user-select:none}
.pick label:hover{border-color:#8891a8}
.pick input[type=radio]{position:absolute;opacity:0}
.pick label.on{background:var(--tint);color:#101218;border-color:var(--tint);font-weight:600}
.pick input[type=text]{flex:1;min-width:260px;padding:7px 10px;background:#12141b;color:#e8eaf0;border:1px solid #3a4052;border-radius:6px;font:inherit}
#bar{position:fixed;left:0;right:0;bottom:0;background:#1a1d26;border-top:2px solid #3a4052;padding:10px 18px;display:flex;gap:14px;align-items:center;flex-wrap:wrap}
#bar button{font:inherit;font-weight:600;padding:9px 18px;border-radius:6px;border:0;cursor:pointer;background:#ffe08a;color:#101218}
#bar button.low{background:#2a2f3d;color:#e8eaf0}
#out{display:none;width:100%;height:150px;background:#12141b;color:#e8eaf0;border:1px solid #3a4052;font:14px/1.4 Consolas,monospace}
</style></head><body><div id="wrap">
<h1>Fähigkeiten: Auswahl</h1>
<p class="lead">Unter jeder Zeile wählst du A, B oder C. Gefällt dir keiner der drei, wähle „keiner“ und schreib daneben, was du dir vorstellst.
Die Auswahl bleibt in diesem Browser gespeichert. Am Ende unten auf „Auswahl kopieren“ klicken und den Text in den Chat einfügen.</p>
<div id="list"></div></div>
<div id="bar"><span id="count"></span><button id="copy">Auswahl kopieren</button><button class="low" id="show">Text anzeigen</button><button class="low" id="reset">Alles zurücksetzen</button><textarea id="out" readonly></textarea></div>
<script>
const D = /*DATA*/, KEY = 'firstgame_faehigkeiten_auswahl_2026_12';
let S = {}; try { S = JSON.parse(localStorage.getItem(KEY) || '{}'); } catch (e) {}
const $ = (t, c, x) => { const e = document.createElement(t); if (c) e.className = c; if (x !== undefined) e.textContent = x; return e; };
function text() {
  const lines = ['Meine Auswahl der Fähigkeiten:']; let open = 0;
  for (const f of D) {
    const parts = [];
    for (const r of f.rows) {
      if (!r.opts.length) continue;
      const c = S[f.key + '/' + r.el] || {};
      if (!c.pick && !c.note) { open++; continue; }
      let t = r.name + ': ';
      if (c.pick === 'heute') t += 'bleibt ' + r.built; else if (c.pick === 'keiner') t += 'keiner der drei';
      else if (c.pick) t += c.pick + ' ' + r.opts.find(o => o[0] === c.pick)[1]; else t += 'noch offen';
      if (c.note) t += ' (' + c.note + ')';
      parts.push(t);
    }
    if (parts.length) lines.push(f.title + ' – ' + parts.join('; '));
  }
  if (open) lines.push('Noch offen: ' + open + ' Zeilen.');
  return { text: lines.join('\\n'), open };
}
function refresh() {
  try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) {}
  const t = text(), all = D.reduce((n, f) => n + f.rows.filter(r => r.opts.length).length, 0);
  document.getElementById('count').textContent = (all - t.open) + ' von ' + all + ' gewählt';
  document.getElementById('out').value = t.text;
}
const list = document.getElementById('list');
for (const f of D) {
  list.appendChild($('h2', '', f.n + '  ' + f.title));
  for (const r of f.rows) {
    const crop = $('div', 'crop'); crop.style.height = r.h + 'px';
    const im = $('img'); im.src = f.img; im.alt = f.title + ', ' + r.name; im.style.marginTop = (-r.y) + 'px'; crop.appendChild(im); list.appendChild(crop);
    if (!r.opts.length) { crop.style.marginBottom = '26px'; continue; }
    const id = f.key + '/' + r.el, box = $('div', 'pick'); box.style.setProperty('--tint', r.tint); box.appendChild($('b', '', r.name));
    const choices = r.opts.map(o => [o[0], o[0] + '  ' + o[1]]); if (r.built) choices.push(['heute', 'bleibt ' + r.built]); choices.push(['keiner', 'keiner']);
    const labels = [];
    for (const [val, label] of choices) {
      const l = $('label', '', label), i = $('input'); i.type = 'radio'; i.name = id; i.value = val; l.prepend(i); labels.push([l, val]);
      i.addEventListener('change', () => { (S[id] = S[id] || {}).pick = val; labels.forEach(([e, v]) => e.classList.toggle('on', v === val)); refresh(); });
      if ((S[id] || {}).pick === val) { i.checked = true; l.classList.add('on'); }
      box.appendChild(l);
    }
    const note = $('input'); note.type = 'text'; note.placeholder = 'Anmerkung (freiwillig)'; note.value = (S[id] || {}).note || '';
    note.addEventListener('input', () => { (S[id] = S[id] || {}).note = note.value.trim(); refresh(); }); box.appendChild(note); list.appendChild(box);
  }
}
document.getElementById('copy').onclick = async e => {
  const t = text().text, o = document.getElementById('out'); let ok = false;
  try { await navigator.clipboard.writeText(t); ok = true; } catch (x) { o.style.display = 'block'; o.select(); try { ok = document.execCommand('copy'); } catch (y) {} }
  e.target.textContent = ok ? 'Kopiert' : 'Bitte den Text unten von Hand kopieren'; setTimeout(() => e.target.textContent = 'Auswahl kopieren', 2500);
};
document.getElementById('show').onclick = () => { const o = document.getElementById('out'); o.style.display = o.style.display === 'block' ? 'none' : 'block'; };
document.getElementById('reset').onclick = () => { if (confirm('Wirklich die ganze Auswahl löschen?')) { S = {}; refresh(); location.reload(); } };
function fit() { document.getElementById('wrap').style.zoom = Math.min(1, (window.innerWidth - 20) / __BW__); }
window.addEventListener('resize', fit); fit(); refresh();
</script></body></html>
"""


def write(out):
    data = []
    for key, F in sorted(FORMS.items(), key=lambda kv: kv[1]['n']):
        rows = [dict(el=el, name=EL_NAME[el], tint=EL_TINT[el], y=y, h=h, built=F['rows'][el]['built'][0] if F['rows'][el]['built'] else None,
                     opts=[[l, n] for l, n, _, _ in F['rows'][el]['opts']]) for el, y, h in LAYOUT[key]]
        data.append(dict(key=key, n=F['n'], title=F['title'], img=f"{F['n']:02d}_{key}.png", rows=rows))
    p = out / 'auswahl.html'
    p.write_text(TEMPLATE.replace('__BW__', str(BW)).replace('/*DATA*/', json.dumps(data, ensure_ascii=False)), encoding='utf-8')
    return p
