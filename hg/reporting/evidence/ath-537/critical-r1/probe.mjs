// critical ath-537 r1: (1) lime-Regeln alt vs neu, (2) tiefes Zusammenfuehren der Skala,
// (3) Farbklassen aus src, deren Regel eine feste Farbe (keine Variable) setzt.
// Liest nur; schreibt nichts ins Projekt.
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, resolve } from "node:path";
import { createRequire } from "node:module";
import { execFileSync } from "node:child_process";

const ROOT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-537-r1";
const req = createRequire(resolve(ROOT, "package.json"));
const ts = req("typescript");
const postcss = req("postcss");
const tailwindcss = req("tailwindcss");

function ladeConfig(quelle) {
  const out = ts.transpileModule(quelle, {
    compilerOptions: { module: ts.ModuleKind.CommonJS, esModuleInterop: true },
  }).outputText;
  const m = { exports: {} };
  new Function("module", "exports", "require", out)(m, m.exports, req);
  return m.exports.default ?? m.exports;
}
const neu = ladeConfig(readFileSync(resolve(ROOT, "tailwind.config.ts"), "utf8"));
const alt = ladeConfig(execFileSync("git", ["-C", ROOT, "show", "680beca:tailwind.config.ts"], { encoding: "utf8" }));

async function css(klassen, config) {
  const cfg = { ...config, content: [{ raw: klassen.join(" ") }] };
  const r = await postcss([tailwindcss(cfg)]).process("@tailwind utilities;", { from: undefined });
  return r.css;
}

// (2) tiefes Zusammenfuehren: kommen Tailwinds Standard-Toene zurueck?
const probe = ["text-lime-50", "text-lime-500", "bg-lime-900", "text-lime-300", "bg-lime-950", "text-lime", "bg-lime/15"];
console.log("=== NEU: Probe Skala ===");
console.log(await css(probe, neu));
console.log("=== ALT: Probe Skala ===");
console.log(await css(probe, alt));

// (3) alle Farbklassen aus src (Regex der Pruefung, grob ueber den Rohtext)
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
const nutzung = new Map();
for (const p of dateien(resolve(ROOT, "src"))) {
  for (const m of readFileSync(p, "utf8").matchAll(FARBKLASSE)) {
    if (!nutzung.has(m[1])) nutzung.set(m[1], new Set());
    nutzung.get(m[1]).add(p.slice(ROOT.length + 1));
  }
}
const klassen = [...nutzung.keys()];
const out = await css(klassen, neu);
const fest = [];
postcss.parse(out).walkRules((r) => {
  let varia = false;
  let farbe = false;
  r.walkDecls((d) => {
    if (/color|background|border|fill|stroke|outline|--tw-ring-color|--tw-gradient|--tw-shadow-color/.test(d.prop)) {
      farbe = true;
      if (/var\(--(?!tw-)/.test(d.value)) varia = true;
    }
  });
  if (farbe && !varia) {
    const sel = r.selector;
    const werte = [];
    r.walkDecls((d) => werte.push(`${d.prop}: ${d.value}`));
    fest.push(`${sel}  { ${werte.join("; ")} }`);
  }
});
console.log(`=== NEU: Regeln aus src-Farbklassen mit fester Farbe (${fest.length}) ===`);
for (const f of fest) console.log(f);
