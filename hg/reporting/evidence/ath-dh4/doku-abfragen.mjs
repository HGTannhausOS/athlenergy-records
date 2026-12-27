// Fuehrt die Abfragen aus docs/grosses-update.md, die hinter einer Marke
// <!-- abfrage: NAME --> stehen, WOERTLICH gegen die lokale Datenbank aus, in
// einer Transaktion, die zurueckgerollt wird (sie sollen ohnehin nichts
// aendern). Nur lokal. Aufruf: node doku-abfragen.mjs NAME [NAME …]
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const doku = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-dh4/docs/grosses-update.md", "utf8");
for (const name of process.argv.slice(2)) {
  const marke = `<!-- abfrage: ${name} -->`;
  const i = doku.indexOf(marke);
  if (i < 0 || doku.indexOf(marke, i + 1) >= 0) { console.log(`${name}: Marke fehlt oder doppelt`); process.exitCode = 1; continue; }
  const a = doku.indexOf("```sql\n", i) + 7;
  const e = doku.indexOf("```", a);
  const sql = doku.slice(a, e);
  const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-v", "ON_ERROR_STOP=1"],
    { input: `begin;\n${sql}\nrollback;\n`, encoding: "utf8" });
  console.log(`=== ${name} (exit ${r.status})`);
  process.stdout.write(r.stdout); process.stdout.write(r.stderr);
  if (r.status !== 0) process.exitCode = 1;
}
