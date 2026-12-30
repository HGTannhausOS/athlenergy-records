// Baut eine Kopie des Testskripts in den Scratch, die Gegenprobe M8 (critical 2, Befund 2) im Speicher
// auf die Route anwendet: Import `cookies as keks`, `const speicher = keks();`. Die Route verhaelt sich gleich.
// Die Datei auf der Platte bleibt unberuehrt (readFileSync wird nur in der Kopie umgebogen).
import { readFileSync, writeFileSync } from "node:fs";

const REPO = "/Users/lukaslue/orca/workspaces/athlenergy/ath-6h2-geraet-abmelden";
const ZIEL = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-6h2-geraet-abmelden/frontend/test-entwurf-ablauf.m8.mjs";
const mitM8 = process.argv[2] !== "ohne";

let t = readFileSync(`${REPO}/scripts/test-entwurf-ablauf.mjs`, "utf8");
const ersetze = (alt, neu) => {
  if (!t.includes(alt)) throw new Error(`Textstelle fehlt: ${alt}`);
  t = t.replace(alt, () => neu);
};
ersetze('import { readFileSync } from "node:fs";', `import { readFileSync as rfs } from "node:fs";
const M8 = ${mitM8};
function readFileSync(datei, ...rest) {
  let q = rfs(datei, ...rest);
  if (M8 && String(datei).endsWith("src/app/auth/signout/route.ts")) {
    const a1 = 'import { cookies } from "next/headers";';
    const a2 = "const speicher = cookies();";
    if (!q.includes(a1) || !q.includes(a2)) throw new Error("M8 passt nicht zur Route");
    q = q.replace(a1, 'import { cookies as keks } from "next/headers";').replace(a2, "const speicher = keks();");
  }
  return q;
}`);
ersetze('import ts from "typescript";', `import { createRequire as cr0 } from "node:module";
const ts = cr0("${REPO}/")("typescript");`);
ersetze('const root = resolve(import.meta.dirname, "..");', `const root = "${REPO}";`);
ersetze("const require = createRequire(import.meta.url);", `const require = createRequire("${REPO}/scripts/x.mjs");`);
writeFileSync(ZIEL, t);
console.log("geschrieben:", ZIEL, mitM8 ? "(mit M8)" : "(ohne M8, Kontrolle)");
