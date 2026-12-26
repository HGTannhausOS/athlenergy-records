// Vergleicht die Menge der gelesenen Farbklassen: Leseregel an 8bf9881 (alt) gegen ecee188 (neu).
// Liest nur. Aufruf aus dem Worktree: node <scratch>/vergleich.mjs <worktree>
import { createRequire } from "node:module";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, resolve, relative } from "node:path";

const ROOT = process.argv[2];
const req = createRequire(resolve(ROOT, "package.json"));
const ts = req("typescript");
const resolveConfig = req("tailwindcss/resolveConfig");

const ALT_NAMEN =
  "slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|white|black|transparent|current|accent|ink|bg|hairline";
const ALT = new RegExp(
  String.raw`(?<![\w-])((?:bg|text|border(?:-[trblxy])?|ring|from|via|to|fill|stroke|divide|outline|decoration|shadow|accent|caret|placeholder)-(?:${ALT_NAMEN})(?:-\w+)*(?:\/(?:\d+|\[[\d.]+\]))?)(?![\w-])`,
  "g",
);
function neuRegex(namen) {
  const alt = namen.map((n) => n.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")).join("|");
  return new RegExp(
    String.raw`(?<![\w-])((?:bg|text|border(?:-[trblxyse])?|ring(?:-offset)?|from|via|to|fill|stroke|divide|outline|decoration|shadow|accent|caret|placeholder)-(?:${alt})(?:-\w+)*(?:\/(?:\d+|\[[^\]\s]*\]))?)(?![\w-])`,
    "g",
  );
}

const quelle = ts.transpileModule(readFileSync(resolve(ROOT, "tailwind.config.ts"), "utf8"), {
  compilerOptions: { module: ts.ModuleKind.CommonJS, esModuleInterop: true },
}).outputText;
const m = { exports: {} };
new Function("module", "exports", "require", quelle)(m, m.exports, req);
const config = m.exports.default ?? m.exports;
const namen = Object.keys(resolveConfig(config).theme.colors);
console.log("Namen neu:", namen.length, namen.join(","));
console.log("alt, nicht neu:", ALT_NAMEN.split("|").filter((n) => !namen.includes(n)).join(","));
console.log("neu, nicht alt:", namen.filter((n) => !ALT_NAMEN.split("|").includes(n)).join(","));
const NEU = neuRegex(namen);

function texte(name, text) {
  if (name.endsWith(".css")) return [text.replace(/\/\*[\s\S]*?\*\//g, (c) => c.replace(/[^\n]/g, " "))];
  const art = name.endsWith(".tsx") ? ts.ScriptKind.TSX : ts.ScriptKind.TS;
  const sf = ts.createSourceFile(name, text, ts.ScriptTarget.Latest, false, art);
  const aus = [];
  const b = (n) => {
    if (ts.isStringLiteral(n) || ts.isNoSubstitutionTemplateLiteral(n) || ts.isTemplateHead(n) || ts.isTemplateMiddle(n) || ts.isTemplateTail(n)) aus.push(n.text);
    ts.forEachChild(n, b);
  };
  b(sf);
  return aus;
}
function dateien(dir) {
  const aus = [];
  for (const n of readdirSync(dir)) {
    const p = join(dir, n);
    if (statSync(p).isDirectory()) aus.push(...dateien(p));
    else if (/\.(tsx|ts|css)$/.test(n)) aus.push(p);
  }
  return aus;
}
const alt = new Map(), neu = new Map();
const merk = (map, k, ort) => { if (!map.has(k)) map.set(k, []); map.get(k).push(ort); };
for (const p of dateien(resolve(ROOT, "src"))) {
  const rel = relative(ROOT, p);
  for (const t of texte(rel, readFileSync(p, "utf8"))) {
    for (const x of t.matchAll(ALT)) merk(alt, x[1], rel);
    for (const x of t.matchAll(NEU)) merk(neu, x[1], rel);
  }
}
console.log("alt gelesen:", alt.size, "neu gelesen:", neu.size);
console.log("nur alt:", [...alt.keys()].filter((k) => !neu.has(k)).map((k) => `${k} (${alt.get(k).join(" ")})`));
console.log("nur neu:", [...neu.keys()].filter((k) => !alt.has(k)).map((k) => `${k} (${neu.get(k).join(" ")})`));
const klammer = [...neu.keys()].filter((k) => /\/\[/.test(k));
console.log("neu mit Klammer-Deckkraft:", klammer.length, klammer.filter((k) => !/\/\[[\d.]+\]$/.test(k)));
