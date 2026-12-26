// Baut die Vorab-Dateien fuer Durchgang 3 (ath-pz7.14). Jede laeuft mit
// `node lauf.mjs vorab <datei>` in EINER Transaktion vor der Migration, rollback.
//   vorab-leer-vorher.sql   Rueckweg (Stand vor 0153), dann profiles leer   -> F1, muss gruen sein
//   vorab-vorher.sql        nur der Rueckweg (Stand vor 0153)               -> Kontrolle: umgestellt
//   vorab-searchpath.sql    search_path = pg_catalog (wie m7)               -> F5, "schon eingespielt"
//   vorab-m5-heil.sql       Freundschaft ausserhalb der Stichprobe (m5), Funktion heil  -> gruen
//   vorab-m5.sql            dieselbe Freundschaft, lesbare_spieler_kraft ohne Freunde (m5) -> F4, rot
import { readFileSync, writeFileSync } from "node:fs";
const hier = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7.14-leseregeln-messwerte/storage/";
const rw = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-pz7.14-leseregeln-messwerte/supabase/rueckweg/0153_rueckweg.sql", "utf8");
const rumpf = rw.replace(/^begin;\s*$/m, "-- (begin entfernt)").replace(/^commit;\s*$/m, "-- (commit entfernt)");
if (/^\s*(begin|commit)\s*;/im.test(rumpf)) throw new Error("Rueckweg hat noch begin/commit");
const leer = [
  "-- profiles leeren wie auf einer frischen Datenbank; replica, damit nichts kaskadiert (Muster critical m8)",
  "set local session_replication_role = replica;",
  "delete from public.profiles;",
  "set local session_replication_role = origin;",
  "select 'profile=' || count(*) from public.profiles;",
].join("\n");
const zaehle = "select 'regeln_neun=' || count(*) from pg_policies where schemaname='public' and tablename in ('training_sessions','training_logs','wellness_entries','hrv_entries','daily_loads','cmj_tests','submax_hr_tests','diagnostics','load_entries');";
writeFileSync(hier + "vorab-vorher.sql", `${rumpf}\n${zaehle}\n`);
writeFileSync(hier + "vorab-leer-vorher.sql", `${rumpf}\n${zaehle}\n${leer}\n`);
writeFileSync(hier + "vorab-searchpath.sql", "set local search_path = pg_catalog;\nshow search_path;\n");
const m5 = readFileSync("/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7.14-r1/critical/m5-freund-ausserhalb.sql", "utf8").split("\n");
const freund = m5.find((z) => z.startsWith("with a as"));
const kraft = m5.find((z) => z.startsWith("create or replace function public.lesbare_spieler_kraft"));
if (!freund || !kraft) throw new Error("m5: Zeilen nicht gefunden");
const zeig = "select 'freundschaft ' || requester_id || ' -> ' || addressee_id from public.friendships where status='accepted';";
writeFileSync(hier + "vorab-m5-heil.sql", `${freund}\n${zeig}\n`);
writeFileSync(hier + "vorab-m5.sql", `${freund}\n${zeig}\n${kraft}\n`);
console.log("geschrieben");
