// Shared content of the K75 concept pages: real names of the game, illustrative numbers.
const Q = new URLSearchParams(location.search);
const SCREEN = Q.get('s') || 'hud';
const EL = {
  fire: {n: 'Feuer', c: '#ff7a2e', d: '#7a2a08'}, ice: {n: 'Eis', c: '#7fd4ff', d: '#14506e'},
  lightning: {n: 'Blitz', c: '#b9ccff', d: '#2b3f86'}, wind: {n: 'Wind', c: '#6fe0a8', d: '#12553a'},
  earth: {n: 'Erde', c: '#d2a468', d: '#5c3e17'}, light: {n: 'Licht', c: '#ffe08a', d: '#7a5a10'},
  dark: {n: 'Dunkelheit', c: '#a878ff', d: '#3a1c78'}
};
const ELK = ['fire', 'ice', 'lightning', 'wind', 'earth', 'light', 'dark'];
// icon frames: 0 steel, 1 fire, 2 ice, 3 lightning, 4 wind, 5 earth, 6 light, 7 dark
const icon = (form, el) => `../assets/form_${form}_${el < 0 ? 0 : el + 1}.png`;
const HUD = {
  cls: 'Arkanistin', level: 14, hp: 186, hpMax: 240, lives: 3, livesLeft: 2, xp: .62, time: '14:32',
  active: [{f: 'geschoss', e: 0, r: 7, cd: 0}, {f: 'kette', e: 2, r: 5, cd: 0}, {f: 'nova', e: 1, r: 3, cd: .58}],
  passive: [{f: 'aura', e: 1, r: 4}, {f: 'schild', e: -1, r: 2}, {f: 'begleiter', e: 5, r: 1}],
  combo: {n: 6, filled: 4, charges: 3, chargesFilled: 2},
  orbs: [1, .6, 1, .2, 0, .45, .1], account: 1284,
  boss: {name: 'Aschenflügel', hp: .38, attack: 'Magmaeruption'},  // phase 3 (below half), ability 3 of the catalogue
  floor: 'Etage 2', tasks: 'Aufgaben 1/2', talent: 2,
  meter: {total: '11,4k', rows: [['Waffe', 4200, '4,2k'], ['Feuerball', 3100, '3,1k'], ['Kettenblitz', 2600, '2,6k'], ['Reaktionen', 900, '900'], ['Entladungen', 650, '650']]},
  toast: {a: 'fire', b: 'lightning', name: 'Überladung'}
};
const MENU = {
  items: [['Spiel fortsetzen', 'Held · Versunkener Tempel · Etage 2 · 12:40'], ['Neues Spiel'], ['Talente', '2 Punkte frei'], ['Einstellungen'], ['Musik und Lizenzen'], ['Spielstand wechseln'], ['Beenden']],
  sel: 0, slot: 'Spielstand 1', acc: 12, accXp: .44, accXpText: '2 590 / 5 900', stock: [1234, 880, 412, 96, 0, 310, 57], runs: 37, playtime: '14 h 20 min'
};
const LEVELUP = {
  level: 14, gains: ['+0,15 Macht', '+1,2 Leben', '+0,3 % Waffentempo'], sel: 1,
  cards: [
    {name: 'Glutodem', f: 'faecher', e: 0, kind: 'Aktiv', form: 'Fächer', from: 0, to: 1,
      text: 'Kein Geschoss: Ein Kegel aus Feuer faucht einen Atemzug lang aus deiner Hand. Was im Kegel steht, brennt lichterloh.',
      stats: [['Schaden je Sekunde', '', '64'], ['Dauer', '', '1,4 s'], ['Abklingzeit', '', '5,0 s']]},
    {name: 'Kettenblitz', f: 'kette', e: 2, kind: 'Aktiv', form: 'Kette', from: 5, to: 6, choice: true,
      text: 'Ein Blitz springt sofort und weit von Gegner zu Gegner, viele Sprünge.',
      stats: [['Schaden', '48', '56'], ['Sprünge', '6', '7'], ['Abklingzeit', '3,2 s', '3,0 s']]},
    {name: 'Frosthauch', f: 'aura', e: 1, kind: 'Passiv', form: 'Aura', from: 4, to: 5,
      text: 'Kälte bremst alle in deinem Kreis; ein Frostpuls stößt sie zurück.',
      stats: [['Verlangsamung', '32 %', '36 %'], ['Radius', '140', '150'], ['Frostpuls alle', '4,0 s', '3,6 s']]}
  ]
};
// Clean vector element glyphs for the versions without a pixel grid (24 x 24).
const GLYPH = {
  fire: 'M12.4 1.5c.6 4.2 6.1 6.3 6.1 12.4a6.5 6.5 0 0 1-13 0c0-3 1.7-5 3-7.3.7 1.7 1.3 2.6 2.2 2.9-.5-2.6.1-5.5 1.7-8z',
  ice: 'M12 1.5 18.5 12 12 22.5 5.5 12zM12 5.6 8.6 12 12 18.4 15.4 12z',
  lightning: 'M13.6 1.5 4.8 13.4h5.6L8.6 22.5 19.2 9.6h-5.9z',
  wind: 'M15.5 2.6A9.6 9.6 0 1 0 21.6 16 7.6 7.6 0 1 1 15.5 2.6z',
  earth: 'M12 1.8 20.8 6.9v10.2L12 22.2 3.2 17.1V6.9zM12 6l-5 3v6l5 3 5-3V9z',
  light: 'M12 .8 14 10l9.2 2-9.2 2-2 9.2-2-9.2L.8 12 10 10z',
  dark: 'M12 3.2a8.8 8.8 0 1 0 0 17.6 8.8 8.8 0 0 0 0-17.6zm2.6 5.4a3.6 3.6 0 1 1 0 7.2 3.6 3.6 0 0 1 0-7.2z'
};
const glyph = (k, size, fill) => `<svg class="glyph" width="${size}" height="${size}" viewBox="0 0 24 24"><path fill-rule="evenodd" fill="${fill || EL[k].c}" d="${GLYPH[k]}"/></svg>`;
const el = (tag, cls, html) => { const e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; };
// Schematic map of a generated floor (3 x 3 zones, ways, places); s = size in px.
function miniMap(s, pal) {
  const p = Object.assign({bg: '#0b0d12', zone: '#2a3140', zoneLit: '#465066', way: '#566078', fog: '#12151c', me: '#ffd36e', boss: '#e5484d', chest: '#f0b54a', arena: '#b88cff', stairs: '#7fd4ff'}, pal || {});
  const c = s / 3, z = c * .62, o = (c - z) / 2;
  const lit = [1, 1, 0, 1, 1, 1, 0, 1, 0];
  let g = `<svg width="${s}" height="${s}" viewBox="0 0 ${s} ${s}"><rect width="${s}" height="${s}" fill="${p.bg}"/>`;
  const ways = [[0, 1], [0, 3], [1, 4], [3, 4], [4, 5], [4, 7], [5, 8], [2, 5], [6, 7]];
  for (const [a, b] of ways) {
    const ax = (a % 3 + .5) * c, ay = (Math.floor(a / 3) + .5) * c, bx = (b % 3 + .5) * c, by = (Math.floor(b / 3) + .5) * c;
    g += `<line x1="${ax}" y1="${ay}" x2="${bx}" y2="${by}" stroke="${lit[a] && lit[b] ? p.way : p.fog}" stroke-width="${c * .16}"/>`;
  }
  for (let i = 0; i < 9; i++) { const x = (i % 3) * c + o, y = Math.floor(i / 3) * c + o; g += `<rect x="${x}" y="${y}" width="${z}" height="${z}" rx="${p.rx || 0}" fill="${lit[i] ? (i == 4 ? p.zoneLit : p.zone) : p.fog}"/>`; }
  const at = (i, dx, dy) => [(i % 3 + .5 + (dx || 0)) * c, (Math.floor(i / 3) + .5 + (dy || 0)) * c];
  const dia = (x, y, r, f) => `<path d="M${x} ${y - r}L${x + r} ${y}L${x} ${y + r}L${x - r} ${y}z" fill="${f}"/>`;
  let [x, y] = at(4, 0, -.02); g += `<circle cx="${x}" cy="${y}" r="${c * .2}" fill="none" stroke="${p.boss}" stroke-width="${Math.max(1.5, c * .035)}"/>` + dia(x, y, c * .09, p.boss);
  [x, y] = at(1, .1, -.08); g += `<rect x="${x - c * .06}" y="${y - c * .05}" width="${c * .12}" height="${c * .1}" fill="${p.chest}"/>`;
  [x, y] = at(5, .05, .08); g += dia(x, y, c * .08, p.arena);
  [x, y] = at(7, 0, .05); g += `<path d="M${x - c * .08} ${y + c * .06}h${c * .05}v-${c * .04}h${c * .05}v-${c * .04}h${c * .05}v-${c * .04}h${c * .04}v${c * .16}h-${c * .19}z" fill="${p.stairs}"/>`;
  [x, y] = at(3, .12, .1); g += `<path d="M${x} ${y - c * .11}L${x + c * .08} ${y + c * .08}L${x} ${y + c * .03}L${x - c * .08} ${y + c * .08}z" fill="${p.me}" transform="rotate(70 ${x} ${y})"/>`;
  g += `<rect x="${x - c * .55}" y="${y - c * .33}" width="${c * 1.1}" height="${c * .66}" fill="none" stroke="rgba(255,255,255,.28)" stroke-width="1"/>`;
  return g + '</svg>';
}
