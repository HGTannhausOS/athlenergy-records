// backend 2, ath-9t7: Hat die neue Listen-Form von `rot` in den Gegenproben
// Zaehne? Kopie des Tests, in der die M5-Gegenprobe zusaetzlich eine Pruefung
// verlangt, die unter M5 gruen bleibt (A1). Erwartet: ROT mit genau dieser
// F-Zeile. Der Worktree wird nicht veraendert.
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-9t7-akte-nicht-freigegeben";
const test = readFileSync(join(WT, "scripts/test-zyklus-akte.mjs"), "utf8");
const alt = 'rot: ["B Regel nein, tage fehler, keine Freigabe: keine Karte", "B Regel nein, tage fehler, nur Verhütung: nicht freigegeben"],';
if (test.split(alt).length !== 2) throw new Error("Ersetzung greift nicht");
const t = test
  .replace(alt, 'rot: ["B Regel nein, tage fehler, keine Freigabe: keine Karte", "A1 keine Freigabe, 0 Einträge: keine Karte"],')
  .replace('const root = resolve(import.meta.dirname, "..");', `const root = ${JSON.stringify(WT)};`)
  .replace('import ts from "typescript";', `import ts from ${JSON.stringify(join(WT, "node_modules/typescript/lib/typescript.js"))};`);
const datei = join(mkdtempSync(join(tmpdir(), "zyklus-akte-b2z-")), "test.mjs");
writeFileSync(datei, t);
const r = spawnSync("node", [datei], { cwd: WT, encoding: "utf8", timeout: 300000 });
console.log(`exit ${r.status}`);
console.log((r.stderr || "").trim());
console.log((r.stdout || "").trim());
