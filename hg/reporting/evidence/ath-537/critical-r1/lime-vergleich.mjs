// critical ath-537 r1: alle Farbklassen aus src, die nicht lime-300/400/950 sind, alt (680beca) gegen neu.
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, resolve } from "node:path";
import { createRequire } from "node:module";
import { execFileSync } from "node:child_process";

const ROOT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-537-r1";
const req = createRequire(resolve(ROOT, "package.json"));
const ts = req("typescript");
const postcss = req("postcss");
const tailwindcss = req("tailwindcss");
const lade = (q) => {
  const out = ts.transpileModule(q, { compilerOptions: { module: ts.ModuleKind.CommonJS, esModuleInterop: true } }).outputText;
  const m = { exports: {} };
  new Function("module", "exports", "require", out)(m, m.exports, req);
  return m.exports.default ?? m.exports;
};
const neu = lade(readFileSync(resolve(ROOT, "tailwind.config.ts"), "utf8"));
const alt = lade(execFileSync("git", ["-C", ROOT, "show", "680beca:tailwind.config.ts"], { encoding: "utf8" }));
const FARBNAMEN =
  "slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|white|black|transparent|current|accent|ink|bg|hairline";
const FARBKLASSE = new RegExp(
  String.raw`(?<![\w-])((?:bg|text|border(?:-[trblxy])?|ring|from|via|to|fill|stroke|divide|outline|decoration|shadow|accent|caret|placeholder)-(?:${FARBNAMEN})(?:-\w+)*(?:\/(?:\d+|\[[\d.]+\]))?)(?![\w-])`,
  "g",
);
const dateien = (d) =>
  readdirSync(d).flatMap((n) => {
    const p = join(d, n);
    return statSync(p).isDirectory() ? dateien(p) : /\.(tsx|ts|css)$/.test(n) ? [p] : [];
  });
const k = new Set();
for (const p of dateien(resolve(ROOT, "src"))) for (const m of readFileSync(p, "utf8").matchAll(FARBKLASSE)) k.add(m[1]);
const ohneNeue = [...k].filter((x) => !/lime-(300|400|950)/.test(x));
const css = async (cfg) =>
  (await postcss([tailwindcss({ ...cfg, content: [{ raw: ohneNeue.join(" ") }] })]).process(
    "@tailwind base; @tailwind components; @tailwind utilities;",
    { from: undefined },
  )).css;
const a = await css(alt);
const b = await css(neu);
const limeK = ohneNeue.filter((x) => x.includes("lime"));
console.log(`Klassen verglichen: ${ohneNeue.length}, davon mit lime: ${limeK.length}`);
console.log(`CSS alt ${a.length} Zeichen, neu ${b.length} Zeichen, gleich: ${a === b}`);
