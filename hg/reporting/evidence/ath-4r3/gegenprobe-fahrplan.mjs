// Gegenprobe zur Fahrplan-Pruefung in scripts/test-migrations.mjs (ath-4r3).
// Schreibt kaputte Kopien des echten Fahrplans in den Scratch und laesst die
// Pruefung ueber FAHRPLAN=<kopie> dagegen laufen. Liest den Exitcode und die
// FAIL-Zeilen der Fahrplan-Pruefung.
//   node gegenprobe-fahrplan.mjs <worktree>
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const wt = process.argv[2];
const hier = import.meta.dirname;
const echt = readFileSync(join(wt, "docs/grosses-update.md"), "utf8");
const MARKE = "**Marke „auf main“:** 0001–0132, 0137–0141, 0143, 0144";
if (!echt.includes(MARKE)) throw new Error("Marke nicht gefunden");

const ohneZeilen0145 = (t) => t.split("\n").filter((z) => !z.startsWith("| 0145 |")).join("\n");
const faelle = [
  ["heile Kopie", (t) => t, 0],
  ["Zeilen von 0145 entfernt", ohneZeilen0145, 1],
  ["0145 in die Marke, Zeilen bleiben", (t) => t.replace(MARKE, `${MARKE}, 0145`), 1],
  ["Marke entfernt", (t) => t.replace(MARKE, "Marke: 0001–0132"), 1],
  ["Dateiname 0150 entfernt", (t) => t.replaceAll("supabase/migrations/0150_richtungswechsel_tests.sql", "0150"), 1],
  ["GRENZE: 0145 in die Marke UND Zeilen entfernt", (t) => ohneZeilen0145(t.replace(MARKE, `${MARKE}, 0145`)), 0],
];

let i = 0;
for (const [name, mut, soll] of faelle) {
  const datei = join(hier, `fahrplan-kopie-${++i}.md`);
  writeFileSync(datei, mut(echt));
  const r = spawnSync(process.execPath, [join(wt, "scripts/test-migrations.mjs")], {
    cwd: wt, encoding: "utf8", env: { ...process.env, FAHRPLAN: datei },
  });
  const zeilen = `${r.stdout}\n${r.stderr}`.split("\n").filter((z) => /Fahrplan|steht|Marke|Zeile|Dateiname/.test(z));
  const stimmt = r.status === soll;
  console.log(`${stimmt ? "wie erwartet" : "UNERWARTET"} | ${name} | exit ${r.status} (erwartet ${soll})`);
  for (const z of zeilen) console.log(`    ${z.trim()}`);
}
