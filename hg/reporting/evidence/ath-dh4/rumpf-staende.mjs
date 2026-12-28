// Abfrage 0159-rumpf aus docs/grosses-update.md woertlich in drei Staenden,
// jeder in einer Transaktion, die zurueckgerollt wird. Nur lokal.
//   jetzt     : so wie die lokale Datenbank steht (0159 eingespielt)
//   rueckweg  : nach supabase/rueckweg/0159_rueckweg.sql (dessen commit durch
//               die Abfrage und rollback ersetzt) -> Rumpf aus 0093
//   fehlt     : Funktion in der Transaktion entfernt
//   geaendert : Funktion mit anderem Rumpf ersetzt
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const W = "/Users/lukaslue/orca/workspaces/athlenergy/ath-dh4";
const doku = readFileSync(`${W}/docs/grosses-update.md`, "utf8");
const i = doku.indexOf("<!-- abfrage: 0159-rumpf -->");
const a = doku.indexOf("```sql\n", i) + 7;
const abfrage = doku.slice(a, doku.indexOf("```", a));
const rueck = readFileSync(`${W}/supabase/rueckweg/0159_rueckweg.sql`, "utf8");
if (rueck.split("\ncommit;").length !== 2) throw new Error("commit nicht genau einmal");
const staende = {
  jetzt: `begin;\n${abfrage}\nrollback;\n`,
  rueckweg: rueck.replace("\ncommit;", `\n${abfrage}\nrollback;`),
  fehlt: `begin;\ndrop function public.vbg_purge_consent_proof();\n${abfrage}\nrollback;\n`,
  geaendert: `begin;\ncreate or replace function public.vbg_purge_consent_proof() returns integer language plpgsql security definer set search_path = public as $$ begin return 0; end $$;\n${abfrage}\nrollback;\n`,
};
for (const [k, sql] of Object.entries(staende)) {
  const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-At", "-q", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8" });
  const zeilen = r.stdout.split("\n").filter((z) => z.includes("|") || z === "");
  console.log(`${k.padEnd(10)} exit ${r.status}: ${r.stdout.trim().split("\n").filter((z) => /\|/.test(z)).join(" / ") || "(keine Zeile)"}${r.status ? ` ${r.stderr.trim()}` : ""}`);
}
const nach = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-At", "-q"], { input: abfrage, encoding: "utf8" });
console.log(`danach    : ${nach.stdout.trim()}`);
