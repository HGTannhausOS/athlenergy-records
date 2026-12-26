// Kontrast im hellen Modus: Schrifttoene auf amber-950 / sky-950 (solide und mit Deckkraft)
const lin = (c) => { c /= 255; return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; };
const L = ([r, g, b]) => 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
const cr = (a, b) => { const x = L(a), y = L(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); };
const mix = (fg, bg, a) => fg.map((v, i) => Math.round(v * a + bg[i] * (1 - a)));

const weiss = [255, 255, 255];
const seite = [244, 246, 249];
const inset = [237, 241, 246];
const elev = [248, 250, 252];

const text = {
  "amber-200": [146, 64, 14],
  "amber-300": [168, 75, 12],
  "sky-200": [3, 105, 161],
  "sky-300": [2, 118, 178],
  "gray-300": [51, 65, 85],
};
const kandidaten = {
  amber: { "amber-100 254 243 199": [254, 243, 199], "amber-50 255 251 235": [255, 251, 235] },
  sky: { "sky-100 224 242 254": [224, 242, 254], "sky-50 240 249 255": [240, 249, 255] },
};
const nutzung = [
  ["amber", "amber-200", [1, 0.4, 0.3, 0.25, 0.2, 0.1]],
  ["amber", "amber-300", [1, 0.2, 0.1]],
  ["amber", "gray-300", [0.1]],
  ["sky", "sky-200", [1, 0.25]],
  ["sky", "sky-300", [1]],
];
for (const [farbe, t, alphas] of nutzung) {
  for (const [name, g] of Object.entries(kandidaten[farbe])) {
    for (const a of alphas) {
      const row = [weiss, seite, inset, elev].map((bg) => cr(text[t], mix(g, bg, a)).toFixed(2));
      console.log(`${t} auf ${name} @${a}: weiss ${row[0]} seite ${row[1]} inset ${row[2]} elev ${row[3]}`);
    }
  }
}
// Opazitaet der Schrift: amber-200/80 und /70 auf amber-950/20 (Seite, Weiss), amber-300/90 auf amber-950
for (const [t, ta, name, ga] of [["amber-200", 0.8, "amber-100", 0.2], ["amber-200", 0.7, "amber-100", 0.25], ["amber-300", 0.9, "amber-100", 1]]) {
  const g = kandidaten.amber[Object.keys(kandidaten.amber)[0]];
  for (const bg of [weiss, seite]) {
    const grund = mix(g, bg, ga);
    const schrift = mix(text[t], grund, ta);
    console.log(`${t}/${ta * 100} auf amber-100/${ga * 100} auf ${bg}: ${cr(schrift, grund).toFixed(2)}`);
  }
}
// Gewicht: Luminanz der Grundtoene (rot-100 zum Vergleich)
for (const [n, c] of [["red-100", [254, 226, 226]], ["amber-100", [254, 243, 199]], ["sky-100", [224, 242, 254]]]) console.log(n, "L", L(c).toFixed(3));
