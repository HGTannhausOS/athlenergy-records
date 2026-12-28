// Je Mutante: einspielen, angriffe.mjs laufen lassen, rote Proben zaehlen,
// richtige Fassung zurueck (immer, auch nach einem Fehler). Ausgaben je
// Mutante in angriffe-<M>.txt in diesem Ordner.
//   node mutanten-lauf.mjs <repo> M1 M2 …
import { execFileSync, spawnSync } from "node:child_process";
import { writeFileSync } from "node:fs";
const ORDNER = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-6k8/storage";
const [repo, ...liste] = process.argv.slice(2);
const mig = `${repo}/supabase/migrations/0165_eintragen_wie_app.sql`;
const mutante = (m) => execFileSync("node", [`${ORDNER}/mutante.mjs`, mig, m], { encoding: "utf8" }).trim();
for (const m of liste) {
  try {
    console.log(mutante(m));
    const r = spawnSync("scripts/stack-env.sh", ["node", "scripts/sicherheit/angriffe.mjs"], { cwd: repo, encoding: "utf8", maxBuffer: 64 << 20 });
    const aus = (r.stdout ?? "") + (r.stderr ?? "");
    writeFileSync(`${ORDNER}/angriffe-${m}.txt`, aus);
    const rot = aus.split("\n").filter((z) => z.startsWith("!!!"));
    console.log(`  Exit ${r.status}; rot ${rot.length}`);
    for (const z of rot) console.log(`    ${z}`);
  } finally {
    console.log("  " + mutante("zurueck").split("\n").join("\n  "));
  }
}
