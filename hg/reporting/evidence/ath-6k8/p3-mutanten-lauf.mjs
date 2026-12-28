// Durchgang 3 (Kopie von p2-mutanten-lauf.mjs): Katalog-Fingerabdruck zu
// Beginn festhalten, dann je Mutante live einspielen, angriffe.mjs laufen
// lassen, rote Proben zaehlen, richtige Fassung zurueck (immer, auch nach einem
// Fehler), danach den Katalog gegen den Stand vom Beginn vergleichen. Mutanten
// laufen nacheinander (sie sind live, nicht in zurueckgerollten Transaktionen).
// Ausgaben je Mutante in p3-angriffe-<M>.txt und p3-katalog-nach-<M>.txt.
//   node p3-mutanten-lauf.mjs <repo> K6 K6c M5 K5 K2
import { execFileSync, spawnSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
const ORDNER = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-6k8/storage";
const [repo, ...liste] = process.argv.slice(2);
const mig = `${repo}/supabase/migrations/0165_eintragen_wie_app.sql`;
const mutante = (m) => execFileSync("node", [`${ORDNER}/p3-mutante.mjs`, mig, m], { encoding: "utf8" }).trim();
const katalog = () => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtXq", "-v", "ON_ERROR_STOP=1"],
  { input: readFileSync(`${ORDNER}/katalog.sql`, "utf8"), encoding: "utf8", maxBuffer: 64 << 20 });
const soll = katalog();
writeFileSync(`${ORDNER}/p3-katalog-start.txt`, soll);
console.log(`Katalog zu Beginn: ${soll.split("\n").length - 1} Zeilen, gleich dem Schluss von Durchgang 2: ${soll === readFileSync(`${ORDNER}/p2-katalog-schluss.txt`, "utf8") ? "ja" : "NEIN"}`);
let falsch = 0;
for (const m of liste) {
  try {
    console.log(mutante(m));
    const r = spawnSync("scripts/stack-env.sh", ["node", "scripts/sicherheit/angriffe.mjs"], { cwd: repo, encoding: "utf8", maxBuffer: 64 << 20 });
    const aus = (r.stdout ?? "") + (r.stderr ?? "");
    writeFileSync(`${ORDNER}/p3-angriffe-${m}.txt`, aus);
    const rot = aus.split("\n").filter((z) => z.startsWith("!!!"));
    console.log(`  Exit ${r.status}; rot ${rot.length}; Schluss: ${aus.trim().split("\n").pop()}`);
    for (const z of rot) console.log(`    ${z}`);
  } finally {
    console.log("  " + mutante("zurueck").split("\n").join("\n  "));
    const k = katalog();
    writeFileSync(`${ORDNER}/p3-katalog-nach-${m}.txt`, k);
    const gleich = k === soll;
    if (!gleich) falsch++;
    console.log(`  Katalog nach Ruecksetzen ${gleich ? "GLEICH" : "ANDERS"} dem Stand vom Beginn (${k.split("\n").length - 1} Zeilen)`);
  }
}
if (falsch) { console.error(`${falsch} Ruecksetzungen nicht gleich dem Stand vom Beginn`); process.exit(1); }
