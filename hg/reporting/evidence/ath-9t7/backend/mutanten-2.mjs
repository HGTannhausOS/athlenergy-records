// backend 2, ath-9t7: Mutanten M5, M10, M12 (critical r1) und Boolean(null)
// gegen den Test im Worktree. Je Mutante eine Kopie des Laders im Temp-Ordner,
// eine Kopie des Tests hier im Scratch, deren QUELLE auf die Kopie zeigt.
// Ausgegeben: Exitcode und die roten Pruefungen A-E (F-Zeilen nur gezaehlt).
// Der Worktree wird nicht veraendert.
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-9t7-akte-nicht-freigegeben";
const quelle = readFileSync(join(WT, "src/lib/cycleFlagsServer.ts"), "utf8");
const test = readFileSync(join(WT, "scripts/test-zyklus-akte.mjs"), "utf8");
const tmp = mkdtempSync(join(tmpdir(), "zyklus-akte-b2-"));

const M = [
  ["KONTROLLE unveraendert", []],
  ["M5 Tage-Fehler vor Regel-nein", [[
    '  if (!darf) return ergebnis({ status: "not_granted" });\n  if (checkins.error || !Array.isArray(checkins.data))\n    return ergebnis({ status: "unreadable" });',
    '  if (checkins.error || !Array.isArray(checkins.data))\n    return ergebnis({ status: "unreadable" });\n  if (!darf) return ergebnis({ status: "not_granted" });',
  ]]],
  ["M10 Regel-Fehler nicht protokolliert", [['if (regel.error) zyklusFehler("cycle_can_see", regel.error.code);', ""]]],
  ["M12 leer als Ja (auf neue Zeile uebertragen)", [['typeof c.contraceptive_use === "boolean" ? c.contraceptive_use : null', "c.contraceptive_use === null ? true : Boolean(c.contraceptive_use)"]]],
  ["Boolean(null) leer als Nein", [['typeof c.contraceptive_use === "boolean" ? c.contraceptive_use : null', "Boolean(c.contraceptive_use)"]]],
];

let nr = 0;
for (const [name, ersetze] of M) {
  let text = quelle;
  let ok = true;
  for (const [a, n] of ersetze) {
    if (text.split(a).length !== 2) { ok = false; break; }
    text = text.replace(a, n);
  }
  if (!ok) { console.log(`${name}: ERSETZUNG GREIFT NICHT`); continue; }
  const lader = join(tmp, `lader-${nr}.ts`);
  writeFileSync(lader, text);
  const t = test
    .replace('const root = resolve(import.meta.dirname, "..");', `const root = ${JSON.stringify(WT)};`)
    .replace('import ts from "typescript";', `import ts from ${JSON.stringify(join(WT, "node_modules/typescript/lib/typescript.js"))};`)
    .replace('const QUELLE = join(root, "src/lib/cycleFlagsServer.ts");', `const QUELLE = ${JSON.stringify(lader)};`);
  const tdatei = join(tmp, `test-${nr++}.mjs`);
  writeFileSync(tdatei, t);
  const r = spawnSync("node", [tdatei], { cwd: WT, encoding: "utf8", timeout: 300000 });
  const zeilen = (r.stderr || "").split("\n");
  const rot = zeilen.filter((z) => z.startsWith("FAIL ") && !z.startsWith("FAIL F.")).map((z) => z.slice(5));
  const f = zeilen.filter((z) => z.startsWith("FAIL F.")).length;
  console.log(`${name}: exit ${r.status}; rot A-E: ${rot.length ? rot.join(" | ") : "keine"}; F-Zeilen: ${f}; stdout: ${(r.stdout || "").trim()}`);
}
