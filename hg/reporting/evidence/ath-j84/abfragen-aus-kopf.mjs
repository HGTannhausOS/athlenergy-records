// Zieht die Abfragen 1–4 WOERTLICH aus dem Kopf von 0167 (Zeilen mit "--   " im Abschnitt
// ABFRAGEN) und laesst jede einzeln gegen die lokale DB laufen. So laeuft, was HG bekommt.
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const s = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-j84/supabase/migrations/0167_konto_mit_eintraegen.sql", "utf8");
const kopf = s.slice(s.indexOf("-- ABFRAGEN VOR DEM EINSPIELEN"), s.indexOf("\nbegin;"));
const abfragen = [];
let akt = null;
// Je Abfrage: Titel „-- N) …“ (auch ueber mehrere Zeilen), Leerzeile „--“, SQL, Leerzeile „--“.
let phase = "";
for (const z of kopf.split("\n")) {
  if (/^-- \d\) /.test(z)) { akt = { titel: z.slice(3), sql: [] }; abfragen.push(akt); phase = "titel"; continue; }
  if (!akt) continue;
  if (z.trim() === "--") { phase = phase === "titel" ? "sql" : "aus"; continue; }
  if (phase === "sql") akt.sql.push(z.replace(/^--   /, ""));
}
for (const a of abfragen) {
  const sql = a.sql.join("\n");
  console.log(`\n== ${a.titel}`);
  const aus = execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-v", "ON_ERROR_STOP=1"], { input: sql, stdio: ["pipe", "pipe", "pipe"] }).toString();
  console.log(aus.trimEnd());
}
console.log(`\n${abfragen.length} Abfragen gelaufen`);
