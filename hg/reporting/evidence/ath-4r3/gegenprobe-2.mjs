// Gegenprobe Durchgang 2 (F5): Fahrplan-Mutationen M1/M2 (wie critical Runde 1)
// und Mutationen der Pruefung selbst. Alles in Kopien im Scratch; der Worktree
// bleibt unberuehrt. Laeufe nacheinander.
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-4r3-update-fahrplan";
const S = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-4r3-update-fahrplan/storage";
const fahrplan = readFileSync(join(WT, "docs/grosses-update.md"), "utf8");
const skript = readFileSync(join(WT, "scripts/test-migrations.mjs"), "utf8");

function lauf(name, skriptPfad, env = {}) {
  const r = spawnSync("node", [skriptPfad], { encoding: "utf8", env: { ...process.env, ...env } });
  const fails = (r.stderr + r.stdout).split("\n").filter((z) => /^FAIL|^  /.test(z)).slice(0, 6);
  console.log(`${name}: exit ${r.status}`);
  for (const z of fails) console.log(`    ${z.slice(0, 220)}`);
}

function muss(text, alt, neu, name) {
  if (!text.includes(alt)) throw new Error(`${name}: Stelle nicht gefunden`);
  return text.replace(alt, neu);
}

// ---- Fahrplan-Mutationen gegen das echte Skript ----
const z0145 = fahrplan.split("\n").find((z) => z.startsWith("| 0145 |") && z.includes("Übungshistorie"));
const a = fahrplan.indexOf("### 2.1 Übersicht");
const b = fahrplan.indexOf("### 2.2 ");
const faelle = {
  M0: fahrplan,
  M1: muss(fahrplan, z0145 + "\n", "", "M1"),
  M2: fahrplan.slice(0, a) + fahrplan.slice(b),
  M8: muss(muss(fahrplan, z0145 + "\n", "", "M8"), "| 0145 | alter Code | nichts |\n", "", "M8b"),
};
for (const [name, text] of Object.entries(faelle)) {
  const p = join(S, `fahrplan-2-${name}.md`);
  writeFileSync(p, text);
  lauf(`Fahrplan ${name}`, join(WT, "scripts/test-migrations.mjs"), { FAHRPLAN: p });
}

// ---- Mutationen der Pruefung (Kopie im Scratch, root auf den Worktree) ----
const basis = muss(skript, 'const root = resolve(import.meta.dirname, "..");', `const root = ${JSON.stringify(WT)};`, "root");
const mut = {
  K0_heil: basis,
  K1_alle_Tabellen: muss(basis, "alleZeilen.slice(start + 1, ende)", "alleZeilen", "K1"),
  K2_ohne_Dateidoppel: muss(basis, "if (vorhanden.has(nr)) fehler.push(`Nummer ${nr} doppelt: ${vorhanden.get(nr)} und ${d}`);\n    else vorhanden.set(nr, d);", "vorhanden.set(nr, d);", "K2"),
  K3_ohne_Zeilendoppel: muss(basis, "if (zeilen.has(m[1])) fehler.push(`Übersicht: Zeile ${m[1]} steht doppelt`);", "", "K3"),
  K4_falsche_Meldung: muss(basis, "steht weder in der Marke „auf main“ noch in der Übersicht`", "steht weder in der Marke „auf main“ noch im Fahrplan`", "K4"),
  K5_Ende_offen: muss(basis, "let ende = alleZeilen.findIndex((z, i) => i > start && /^#{1,6} /.test(z));", "let ende = -1;", "K5"),
};
for (const [name, text] of Object.entries(mut)) {
  const p = join(S, `test-migrations-${name}.mjs`);
  writeFileSync(p, text);
  lauf(`Pruefung ${name}`, p);
}
