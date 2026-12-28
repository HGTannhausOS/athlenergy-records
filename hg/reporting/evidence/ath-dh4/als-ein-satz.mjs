// Schickt eine SQL-Datei als EINE Abfrage (simple query, psql -c), so wie ein
// Editor den ganzen Text auf einmal schickt. Nur lokal: docker exec in den
// lokalen Datenbank-Container. Aufruf: node als-ein-satz.mjs <datei.sql>
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const sql = readFileSync(process.argv[2], "utf8");
const r = spawnSync("docker", ["exec", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-c", sql], { encoding: "utf8" });
process.stdout.write(r.stdout);
process.stdout.write(r.stderr);
console.log(`exit ${r.status}`);
