// Haengt die genannten SQL-Dateien aneinander und gibt sie psql im lokalen Container.
// Jede Datei, die etwas anlegt, endet selbst mit rollback; dieser Lauf schreibt nichts fest.
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const sql = process.argv.slice(2).map((f) => readFileSync(f, "utf8")).join("\n");
if (!/rollback;\s*$/i.test(sql.trim() + "\n")) { console.error("Abbruch: Lauf endet nicht mit rollback"); process.exit(9); }
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-v", "ON_ERROR_STOP=1", "-f", "-"], { input: sql, encoding: "utf8" });
process.stdout.write(r.stdout);
process.stderr.write(r.stderr);
console.log(`exit ${r.status}`);
process.exit(r.status ?? 1);
