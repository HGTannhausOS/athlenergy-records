// Zeile 0159 aus Schritt 1 (woertlich aus der Doku) im Stand nach dem
// Rueckweg: Funktion wie 0093 (aus der Rueckweg-Datei), pg_cron bleibt.
// Zurueckgerollt. Nur lokal.
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const repo = "/Users/lukaslue/orca/workspaces/athlenergy/ath-dh4";
const doku = readFileSync(`${repo}/docs/grosses-update.md`, "utf8");
const zeile = doku.split("\n").find((z) => z.trim().startsWith("('0159',"));
const ausdruck = zeile.trim().replace(/^\('0159',\s*/, "").replace(/\)\s*$/, "");
const rw = readFileSync(`${repo}/supabase/rueckweg/0159_rueckweg.sql`, "utf8");
const a = rw.indexOf("create or replace function public.vbg_purge_consent_proof()");
const fn = rw.slice(a, rw.indexOf("$$;", a) + 3);
const sql = `begin;\nselect 'vorher', ${ausdruck};\n${fn}\nselect 'wie-nach-rueckweg', ${ausdruck};\nrollback;\n`;
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8" });
process.stdout.write(r.stdout); process.stdout.write(r.stderr);
