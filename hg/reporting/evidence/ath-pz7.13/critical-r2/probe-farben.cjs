// Probe critical Runde 2 (ath-pz7.13): Tailwind-Werte und Kontraste der Rot-/Ampeltoene.
// Aufruf: node probe-farben.cjs <worktree>
const path = require("node:path");
const wt = process.argv[2];
const req = (m) => require(require.resolve(m, { paths: [wt] }));
const colors = req("tailwindcss/colors");
const resolveConfig = req("tailwindcss/resolveConfig");
const hex = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16)).join(" ");
console.log("Tailwind red-700", hex(colors.red[700]), "| 800", hex(colors.red[800]), "| 950", hex(colors.red[950]));
console.log("Tailwind amber-950", hex(colors.amber[950]), "| sky-950", hex(colors.sky[950]), "| lime-950", hex(colors.lime[950]));
// Zusammenfuehrung wie in tailwind.config.ts (Form, nicht Werte)
const r = resolveConfig({ content: [], theme: { extend: { colors: {
  lime: "VAR", amber: { 300: "VAR" }, sky: { 300: "VAR" }, red: { 300: "VAR", 950: "VAR" } } } } });
const c = r.theme.colors;
console.log("aufgeloest: lime =", typeof c.lime === "string" ? "eine Farbe (keine Skala, lime-950/lime-300 fehlen)" : Object.keys(c.lime).join(","));
console.log("aufgeloest: amber-950 =", c.amber[950], "| amber-300 =", c.amber[300], "| sky-950 =", c.sky[950]);
const lin = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; };
const L = (s) => { const [r, g, b] = s.split(" ").map(Number); return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b); };
const k = (a, b) => { const [x, y] = [L(a), L(b)].sort((p, q) => q - p); return ((x + 0.05) / (y + 0.05)).toFixed(2); };
const hell = { "red-300": "185 28 28", "amber-300": "168 75 12", "sky-300": "2 118 178", karte: "255 255 255" };
console.log("hell, Marke rot  vorher:", k(hell["red-300"], hex(colors.red[950])), " nachher:", k(hell["red-300"], "254 226 226"));
console.log("hell, Marke amber (unveraendert):", k(hell["amber-300"], hex(colors.amber[950])));
console.log("hell, Marke sky   (unveraendert):", k(hell["sky-300"], hex(colors.sky[950])));
console.log("hell, Grund gegen Karte: rot neu", k("254 226 226", hell.karte), "| amber-950", k(hex(colors.amber[950]), hell.karte), "| sky-950", k(hex(colors.sky[950]), hell.karte));
console.log("hell, red-800 als Rand gegen Karte: vorher", k("153 27 27", hell.karte), " nachher", k("239 68 68", hell.karte));
