// Runde 2 (critical ath-yjo.1, F4/F2): Mutanten am Lader der KOPIE, je eine
// pro Lauf von scripts/test-plan-zugang.mjs der Kopie. Ausgegeben: Exit und
// die FAIL-Zeilen (gelesen wird, WELCHE Prüfung rot wird).
// Aufruf: node mutiere-lader-r2.mjs
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const K = join(import.meta.dirname, "kopie");
const PZ = "src/lib/auth/planZugang.ts";
const M = [
  ["L2 Alternativen ohne imPlan",
    "const tag = eins(eins(a.training_exercises)?.training_days);\n        return imPlan(tag?.plan_id) && darf(teamDesTages(tag));",
    "const tag = eins(eins(a.training_exercises)?.training_days);\n        return darf(teamDesTages(tag));"],
  ["L5 Bloecke ohne Vollstaendigkeit", "if (!vollstaendig(bloecke, listen.bloecke) || ", "if ("],
  ["F2a Plaene statt Athleten gezaehlt", "new Set(ausgelassen.map((m) => m.player_id)).size", "ausgelassen.length"],
  ["F2b ausgelassenePlaene = Athleten", "ausgelassenePlaene: ausgelassen.length", "ausgelassenePlaene: ausgelasseneMitglieder"],
];
const datei = join(K, PZ);
for (const [name, alt, neu] of M) {
  const orig = readFileSync(datei, "utf8");
  const n = orig.split(alt).length - 1;
  if (n !== 1) { console.log(`## ${name}: ERSETZUNG GREIFT ${n}-mal`); continue; }
  writeFileSync(datei, orig.replace(alt, neu));
  const r = spawnSync("node", [join(K, "scripts/test-plan-zugang.mjs")], { cwd: K, encoding: "utf8" });
  writeFileSync(datei, orig);
  const z = (r.stdout + r.stderr).split("\n").filter((x) => /^FAIL|fehlgeschlagen|^OK|Mutante/.test(x)).slice(0, 10);
  console.log(`## ${name} → exit ${r.status}\n   ${z.join("\n   ")}`);
}
