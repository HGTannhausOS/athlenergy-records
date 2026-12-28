// Durchgang 2 (nach mutanten-lauf.mjs aus Durchgang 1): je Mutante live
// einspielen, angriffe.mjs laufen lassen, rote Proben zaehlen, richtige Fassung
// zurueck (immer, auch nach einem Fehler), danach den Katalog-Fingerabdruck
// gegen den Stand 0165 vom Beginn des Durchgangs vergleichen. Ausgaben je
// Mutante in p2-angriffe-<M>.txt und p2-katalog-nach-<M>.txt.
//   node p2-mutanten-lauf.mjs <repo> M5 K5 K2 …
import { execFileSync, spawnSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
const ORDNER = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-6k8/storage";
const [repo, ...liste] = process.argv.slice(2);
const mig = `${repo}/supabase/migrations/0165_eintragen_wie_app.sql`;
const mutante = (m) => execFileSync("node", [`${ORDNER}/p2-mutante.mjs`, mig, m], { encoding: "utf8" }).trim();
const katalog = () => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtXq", "-v", "ON_ERROR_STOP=1"],
  { input: readFileSync(`${ORDNER}/katalog.sql`, "utf8"), encoding: "utf8", maxBuffer: 64 << 20 });
const soll = readFileSync(`${ORDNER}/p2-katalog-start.txt`, "utf8");
let falsch = 0;
for (const m of liste) {
  try {
    console.log(mutante(m));
    const r = spawnSync("scripts/stack-env.sh", ["node", "scripts/sicherheit/angriffe.mjs"], { cwd: repo, encoding: "utf8", maxBuffer: 64 << 20 });
    const aus = (r.stdout ?? "") + (r.stderr ?? "");
    writeFileSync(`${ORDNER}/p2-angriffe-${m}.txt`, aus);
    const rot = aus.split("\n").filter((z) => z.startsWith("!!!"));
    console.log(`  Exit ${r.status}; rot ${rot.length}; Schluss: ${aus.trim().split("\n").pop()}`);
    for (const z of rot) console.log(`    ${z}`);
  } finally {
    console.log("  " + mutante("zurueck").split("\n").join("\n  "));
    const k = katalog();
    writeFileSync(`${ORDNER}/p2-katalog-nach-${m}.txt`, k);
    const gleich = k === soll;
    if (!gleich) falsch++;
    console.log(`  Katalog nach Ruecksetzen ${gleich ? "GLEICH" : "ANDERS"} dem Stand 0165 (${k.split("\n").length - 1} Zeilen)`);
  }
}
if (falsch) { console.error(`${falsch} Ruecksetzungen nicht gleich dem Stand 0165`); process.exit(1); }
