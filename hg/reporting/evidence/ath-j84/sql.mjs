// Fuehrt eine SQL-Datei (oder -c "<sql>") als postgres in der LOKALEN Datenbank aus
// (docker exec, wie scripts/datenschutz/pruefe.mjs). Gibt stdout und stderr aus, Exitcode von psql.
//   node sql.mjs <datei.sql> [--tabelle]
//   node sql.mjs -c "<sql>"
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
const a = process.argv.slice(2);
const sql = a[0] === "-c" ? a[1] : readFileSync(a[0], "utf8");
const flags = a.includes("--tabelle") ? ["-X"] : ["-X", "-A", "-t"];
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", ...flags, "-v", "VERBOSITY=default"], { input: sql, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
process.stdout.write(r.stdout ?? "");
if (r.stderr) process.stdout.write("STDERR:\n" + r.stderr);
process.exit(r.status ?? 1);
