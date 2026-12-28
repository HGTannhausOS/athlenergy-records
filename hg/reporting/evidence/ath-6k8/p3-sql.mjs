// Durchgang 3: fuehrt eine SQL-Datei als postgres in der lokalen Datenbank aus
// und gibt die Ausgabe aus. Nur lokal (docker exec auf den Stack-Container).
//   node p3-sql.mjs <datei.sql>
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const sql = readFileSync(process.argv[2], "utf8");
process.stdout.write(execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtXq", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8", maxBuffer: 64 << 20 }));
