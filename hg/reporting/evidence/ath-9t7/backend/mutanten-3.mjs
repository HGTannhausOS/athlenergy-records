// backend 3, ath-9t7: Mutanten N6, N7, N8, N11 (critical r2, Befund 1),
// Zaehne von E4 und der Liste in F (Befund 2). Je Lauf eine Kopie des Laders
// und eine Kopie des Tests im Temp-Ordner; der Worktree wird nicht veraendert.
// Ausgegeben: Exitcode, rote Pruefungen A-E, die F-Zeilen woertlich, stdout.
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-9t7-akte-nicht-freigegeben";
const quelle = readFileSync(join(WT, "src/lib/cycleFlagsServer.ts"), "utf8");
const test = readFileSync(join(WT, "scripts/test-zyklus-akte.mjs"), "utf8");
const tmp = mkdtempSync(join(tmpdir(), "zyklus-akte-b3-"));

function ersetze(text, paare, wo) {
  for (const [a, n] of paare) {
    if (text.split(a).length !== 2) throw new Error(`${wo}: Ersetzung greift nicht: ${a.slice(0, 60)}`);
    text = text.replace(a, n);
  }
  return text;
}

// [Name, Ersetzungen im Lader, Ersetzungen im Test]
const M = [
  ["KONTROLLE unveraendert", [], []],
  ["N6 Log cycle_settings gestrichen", [['zyklusFehler("cycle_settings", cfg.error.code);', ""]], []],
  ["N7 Log ohne Wert gestrichen", [['if (darf === null && !regel.error) zyklusFehler("cycle_can_see", "ohne Wert");', ""]], []],
  ["N8 Log cycle_custom_symptoms gestrichen", [['if (customs.error) zyklusFehler("cycle_custom_symptoms", customs.error.code);', ""]], []],
  ["N11 Wurf in antwort ohne Code", [['return { data: null, error: { code: "Wurf" } };', "return { data: null, error: {} };"]], []],
  ["N11b Wurf in antwort mit code undefined", [['return { data: null, error: { code: "Wurf" } };', "return { data: null, error: { code: undefined } };"]], []],
  ["E4-a neue Protokollquelle im Lader ohne E2-Fall", [['if (checkins.error) zyklusFehler("cycle_checkins", checkins.error.code);', 'if (checkins.error) zyklusFehler("cycle_checkins", checkins.error.code);\n  if (false) zyklusFehler("cycle_neu", "x");']], []],
  ["E4-b Quelle in PROTOKOLL_QUELLEN gestrichen", [], [['  ["cycle_bleeding_items", "Fehler", "Fehler"],\n', ""]]],
  ["L3 Gegenprobe M5 mit rot: []", [], [['rot: ["B Regel nein, tage fehler, keine Freigabe: keine Karte", "B Regel nein, tage fehler, nur Verhütung: nicht freigegeben"],', "rot: [],"]]],
  ["L1 Gegenprobe M5 verlangt zusaetzlich A1", [], [['rot: ["B Regel nein, tage fehler, keine Freigabe: keine Karte", "B Regel nein, tage fehler, nur Verhütung: nicht freigegeben"],', 'rot: ["B Regel nein, tage fehler, keine Freigabe: keine Karte", "B Regel nein, tage fehler, nur Verhütung: nicht freigegeben", "A1 keine Freigabe, 0 Einträge: keine Karte"],']]],
];

let nr = 0;
for (const [name, imLader, imTest] of M) {
  const lader = join(tmp, `lader-${nr}.ts`);
  writeFileSync(lader, ersetze(quelle, imLader, `${name} Lader`));
  const t = ersetze(test, imTest, `${name} Test`)
    .replace('const root = resolve(import.meta.dirname, "..");', `const root = ${JSON.stringify(WT)};`)
    .replace('import ts from "typescript";', `import ts from ${JSON.stringify(join(WT, "node_modules/typescript/lib/typescript.js"))};`)
    .replace('const QUELLE = join(root, "src/lib/cycleFlagsServer.ts");', `const QUELLE = ${JSON.stringify(lader)};`);
  const tdatei = join(tmp, `test-${nr++}.mjs`);
  writeFileSync(tdatei, t);
  const r = spawnSync("node", [tdatei], { cwd: WT, encoding: "utf8", timeout: 300000 });
  const zeilen = (r.stderr || "").split("\n");
  const rot = zeilen.filter((z) => z.startsWith("FAIL ") && !z.startsWith("FAIL F.")).map((z) => z.slice(5));
  const f = zeilen.filter((z) => z.startsWith("FAIL F."));
  const schluss = zeilen.filter((z) => z.startsWith("ROT")).join("");
  console.log(`\n## ${name}: exit ${r.status}\n  rot A-E: ${rot.length ? rot.join(" | ") : "keine"}\n  F: ${f.length ? f.join("\n     ") : "keine"}\n  ${(r.stdout || "").trim() || schluss}`);
}
