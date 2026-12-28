// Fuehrt eine SQL-Datei (oder -e "<sql>") als postgres in der LOKALEN Datenbank
// aus und gibt Ausgabe und Meldungen (NOTICE, Fehler) aus. Nur lokal (docker
// exec auf den Stack-Container). Exitcode wie psql.
//   node sql.mjs <datei.sql>
//   node sql.mjs -e "<sql>"
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const sql = process.argv[2] === "-e" ? process.argv[3] : readFileSync(process.argv[2], "utf8");
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtXq", "-v", "ON_ERROR_STOP=1"],
  { input: sql, encoding: "utf8", maxBuffer: 64 << 20 });
process.stdout.write(r.stdout ?? "");
process.stdout.write(r.stderr ?? "");
process.exit(r.status ?? 1);
