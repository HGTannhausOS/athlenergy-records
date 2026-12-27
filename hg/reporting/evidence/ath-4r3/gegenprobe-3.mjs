// Gegenprobe h2 (Durchgang 3): nur ein Dateiname im Haken zaehlt.
// Fahrplan-Kopien und eine mutierte Kopie der Pruefung, nur im Scratch,
// Laeufe nacheinander. Exitcode und die Meldung werden gelesen.
import { readFileSync, writeFileSync, existsSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-4r3-update-fahrplan";
const S = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-4r3-update-fahrplan/storage";
const muss = (text, alt, neu, name) => {
  const n = text.split(alt).length - 1;
  if (n !== 1) throw new Error(`${name}: „${alt.slice(0, 60)}“ steht ${n}-mal, erwartet 1`);
  return text.replace(alt, neu);
};
const lauf = (skript, fahrplan, name) => {
  const r = spawnSync("node", [skript], { encoding: "utf8", env: { ...process.env, ...(fahrplan ? { FAHRPLAN: fahrplan } : {}) } });
  const zeilen = (r.stdout + r.stderr).split("\n").filter((z) => z.trim() !== "");
  console.log(`--- ${name}: exit ${r.status}\n${zeilen.join("\n")}`);
};

const plan = readFileSync(join(WT, "docs/grosses-update.md"), "utf8");
const skript = join(WT, "scripts/test-migrations.mjs");

// R0 heil, R1: Dateiname 0153 nur aus dem Haken 0153-B entfernt (Fliesstext bleibt).
writeFileSync(join(S, "fahrplan-3-R0.md"), plan);
writeFileSync(join(S, "fahrplan-3-R1.md"),
  muss(plan, "- [ ] Inhalt von `supabase/migrations/0153_leserechte_messwerte.sql`", "- [ ] Inhalt von `0153`", "R1"));
lauf(skript, join(S, "fahrplan-3-R0.md"), "R0 heil (neuer Fahrplan)");
lauf(skript, join(S, "fahrplan-3-R1.md"), "R1 Dateiname nur im Fliesstext (neuer Fahrplan)");

// Die Kopie des Critical aus Runde 2 (alter Fahrplan), falls lesbar.
const r1alt = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-4r3-crit/critical/fahrplan-R1.md";
if (existsSync(r1alt)) lauf(skript, r1alt, "R1 des Critical (Fahrplan 3eaa881)");
else console.log(`--- R1 des Critical: ${r1alt} nicht da`);

// K: die Pruefung selbst mutiert, Haken-Pruefung zurueck auf „irgendwo im Text“.
const quelle = readFileSync(skript, "utf8");
const basis = muss(quelle, 'const root = resolve(import.meta.dirname, "..");', `const root = ${JSON.stringify(WT)};`, "root");
writeFileSync(join(S, "test-migrations-3-K0_heil.mjs"), basis);
writeFileSync(join(S, "test-migrations-3-K1_irgendwo.mjs"),
  muss(basis, "} else if (imPlan && !imHaken(datei)) {", "} else if (imPlan && !text.includes(`supabase/migrations/${datei}`)) {", "K1"));
// K2: zu eng – nur die erste Zeile des Hakens zaehlt (Fortsetzungszeilen fallen weg).
writeFileSync(join(S, "test-migrations-3-K2_nur_erste_Zeile.mjs"),
  muss(basis, "    } else if (aktuell) {\n      aktuell.push(z);\n    }", "    } else if (aktuell) {\n      aktuell = null;\n    }", "K2"));
lauf(join(S, "test-migrations-3-K0_heil.mjs"), null, "K0 heil");
lauf(join(S, "test-migrations-3-K1_irgendwo.mjs"), null, "K1 Dateiname irgendwo im Text (alte Pruefung)");
lauf(join(S, "test-migrations-3-K2_nur_erste_Zeile.mjs"), null, "K2 nur erste Zeile des Hakens");
