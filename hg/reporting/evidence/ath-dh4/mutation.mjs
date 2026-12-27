// Gegenprobe: dieselbe Probe mit einer kaputten Funktion, in derselben
// (zurueckgerollten) Transaktion. Nur lokal.
//   M1: Rumpf aus 0093 (nur erteilte Zeilen)
//   M2: least statt greatest (fruehester statt spaetester Zeitpunkt)
// Aufruf: node mutation.mjs M1|M2
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";
const repo = "/Users/lukaslue/orca/workspaces/athlenergy/ath-dh4";
const hier = import.meta.dirname;
const probe = readFileSync(join(hier, "probe-loeschen.sql"), "utf8");
let fn;
if (process.argv[2] === "M1") {
  const z = readFileSync(join(repo, "supabase/migrations/0093_vbg_consent_legal.sql"), "utf8").split("\n");
  fn = z.slice(109, 130).join("\n"); // Zeilen 110-130: create or replace ... $$;
} else if (process.argv[2] === "M2") {
  const m = readFileSync(join(repo, "supabase/migrations/0159_nachweise_loeschen.sql"), "utf8");
  const a = m.indexOf("create or replace function public.vbg_purge_consent_proof()");
  const e = m.indexOf("$$;", a) + 3;
  fn = m.slice(a, e).replaceAll("greatest(", "least(");
} else throw new Error("M1 oder M2");
if (!fn.startsWith("create or replace function public.vbg_purge_consent_proof()") || !fn.trim().endsWith("$$;")) throw new Error("Ausschnitt falsch");
// Ersetzer als Funktion: Als Zeichenkette wuerde aus „$$“ ein „$“.
const sql = probe.replace("begin;\n", () => `begin;\n${fn}\n`);
if (sql === probe) throw new Error("nicht eingesetzt");
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A"], { input: sql, encoding: "utf8" });
process.stdout.write(r.stdout); process.stdout.write(r.stderr);
console.log(`exit ${r.status}`);
