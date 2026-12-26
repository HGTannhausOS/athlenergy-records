// critical ath-537 r1: Kontraste aus den Kommentaren nachrechnen; Farbklassen, die nur in .css stehen.
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, resolve } from "node:path";

const L = ([r, g, b]) => {
  const c = [r, g, b].map((v) => {
    v /= 255;
    return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
};
const k = (a, b) => {
  const [x, y] = [L(a), L(b)].sort((p, q) => q - p);
  return ((x + 0.05) / (y + 0.05)).toFixed(2);
};
console.log("dunkel 300 auf 950", k([190, 242, 100], [26, 46, 5]));
console.log("hell 300 auf 950", k([77, 124, 15], [236, 252, 203]));
console.log("hell lime auf weiss", k([77, 124, 15], [255, 255, 255]));
console.log("hell lime auf 244 246 249", k([77, 124, 15], [244, 246, 249]));
console.log("hell lime auf 231 233 237", k([77, 124, 15], [231, 233, 237]));

const ROOT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-537-r1";
const FARBNAMEN =
  "slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|white|black|transparent|current|accent|ink|bg|hairline";
const FARBKLASSE = new RegExp(
  String.raw`(?<![\w-])((?:bg|text|border(?:-[trblxy])?|ring|from|via|to|fill|stroke|divide|outline|decoration|shadow|accent|caret|placeholder)-(?:${FARBNAMEN})(?:-\w+)*(?:\/(?:\d+|\[[\d.]+\]))?)(?![\w-])`,
  "g",
);
function dateien(dir) {
  const aus = [];
  for (const n of readdirSync(dir)) {
    const p = join(dir, n);
    if (statSync(p).isDirectory()) aus.push(...dateien(p));
    else if (/\.(tsx|ts|css)$/.test(n)) aus.push(p);
  }
  return aus;
}
const ausCss = new Set();
const ausTs = new Set();
for (const p of dateien(resolve(ROOT, "src"))) {
  let t = readFileSync(p, "utf8");
  if (p.endsWith(".css")) t = t.replace(/\/\*[\s\S]*?\*\//g, "");
  for (const m of t.matchAll(FARBKLASSE)) (p.endsWith(".css") ? ausCss : ausTs).add(m[1]);
}
const nurCss = [...ausCss].filter((x) => !ausTs.has(x));
console.log(`Klassen aus .css: ${ausCss.size}, davon nur in .css: ${nurCss.length}: ${nurCss.join(" ")}`);
console.log(`Klassen aus .ts/.tsx (Rohtext, mit Kommentaren): ${ausTs.size}`);
