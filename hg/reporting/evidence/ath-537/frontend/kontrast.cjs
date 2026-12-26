const L = (c) => { const [r, g, b] = c.map((x) => ((x /= 255) <= 0.04045 ? x / 12.92 : ((x + 0.055) / 1.055) ** 2.4)); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
const K = (a, b) => { const [x, y] = [L(a), L(b)].sort((p, q) => q - p); return ((x + 0.05) / (y + 0.05)).toFixed(2); };
const dunkel = { seite: [10, 14, 20], karte: [20, 26, 35], betreuerSeite: [14, 14, 16] };
const hell = { seite: [244, 246, 249], karte: [255, 255, 255], betreuerSeite: [231, 233, 237] };
console.log("== Marke: Schrift auf Grund");
console.log("dunkel lime-300 auf lime-950", K([190, 242, 100], [26, 46, 5]));
console.log("hell   lime-300 (77 124 15) auf lime-950 (236 252 203)", K([77, 124, 15], [236, 252, 203]));
console.log("== lime-300 / lime-400 als Schrift auf Karte und Seite");
for (const [n, c] of [["300", [190, 242, 100]], ["400", [163, 230, 53]]]) {
  console.log("dunkel", n, "Karte", K(c, dunkel.karte), "Seite", K(c, dunkel.seite), "Betreuer-Seite", K(c, dunkel.betreuerSeite));
}
const hc = [77, 124, 15];
console.log("hell 300/400 (77 124 15) Karte", K(hc, hell.karte), "Seite", K(hc, hell.seite), "Betreuer-Seite", K(hc, hell.betreuerSeite));
console.log("== Schrift auf Grund der Marken im Hellen (Vergleich)");
console.log("hell amber-300 (168 75 12) auf amber-950 (254 243 199)", K([168, 75, 12], [254, 243, 199]));
console.log("hell sky-300 (2 118 178) auf sky-950 (236 247 254)", K([2, 118, 178], [236, 247, 254]));
console.log("hell red-300 (185 28 28) auf red-950 (254 226 226)", K([185, 28, 28], [254, 226, 226]));
console.log("== amber-200 ohne Deckkraft im Hellen");
const a200 = [146, 64, 14];
console.log("hell amber-200 auf Weiss", K(a200, [255, 255, 255]), "auf Seite", K(a200, hell.seite), "auf amber-950 (254 243 199)", K(a200, [254, 243, 199]));
const mix = (f, b, a) => f.map((x, i) => Math.round(x * a + b[i] * (1 - a)));
// VbgExportPanel: bg-amber-950/20 auf Karte, BlockMatrix: bg-amber-950/25 auf Karte (weiss) -> hell
console.log("hell amber-200 auf amber-950/20 ueber Weiss", K(a200, mix([254, 243, 199], [255, 255, 255], 0.2)));
console.log("hell amber-200 auf amber-950/25 ueber Weiss", K(a200, mix([254, 243, 199], [255, 255, 255], 0.25)));
console.log("hell amber-200 auf amber-950/25 ueber Seite", K(a200, mix([254, 243, 199], hell.seite, 0.25)));
console.log("hell amber-200 auf amber-950/25 ueber Betreuer-Seite", K(a200, mix([254, 243, 199], hell.betreuerSeite, 0.25)));
console.log("== vorher: amber-200/70 und /80 im Hellen auf amber-950/25 ueber Weiss");
const g25 = mix([254, 243, 199], [255, 255, 255], 0.25), g20 = mix([254, 243, 199], [255, 255, 255], 0.2);
console.log("/70", K(mix(a200, g25, 0.7), g25), "/80", K(mix(a200, g20, 0.8), g20));
console.log("== Dunkel: amber-200 (253 230 138) auf amber-950/25 ueber Karte (20 26 35)");
console.log("ohne Deckkraft", K([253, 230, 138], mix([69, 26, 3], [20, 26, 35], 0.25)), "/70", K(mix([253, 230, 138], mix([69, 26, 3], [20, 26, 35], 0.25), 0.7), mix([69, 26, 3], [20, 26, 35], 0.25)));
