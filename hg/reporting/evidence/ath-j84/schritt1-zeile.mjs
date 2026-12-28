// Zeile 0167 fuer Schritt 1 und Zeile fuer die Strukturpruefung von Schritt 2 (wortgleich wie im
// Fahrplan): jetzt (nach 0167); nach dem Rueckweg (zurueckgerollt); mit nur einem Schluessel zurueck.
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const SCHRITT1 = `(select count(*) from pg_constraint where contype = 'f' and confdeltype = 'a' and condeferrable and condeferred and conname in ('injury_notes_author_id_fkey', 'akte_access_log_actor_id_fkey', 'cycle_access_log_staff_id_fkey', 'vbg_export_log_actor_id_fkey', 'physio_appointments_physio_id_fkey', 'anamnesis_records_template_id_fkey', 'rehab_test_results_test_def_id_fkey')) = 7 and not has_table_privilege('authenticated', 'public.cycle_access_log', 'delete') and to_regprocedure('public.ist_betreuerkonto(uuid)') is not null`;
const STRUKTUR = `concat_ws('/', (select count(*) from pg_constraint where contype = 'f' and confdeltype = 'a' and condeferrable and condeferred and conname in ('injury_notes_author_id_fkey', 'akte_access_log_actor_id_fkey', 'cycle_access_log_staff_id_fkey', 'vbg_export_log_actor_id_fkey', 'physio_appointments_physio_id_fkey', 'anamnesis_records_template_id_fkey', 'rehab_test_results_test_def_id_fkey'))::text, has_table_privilege('authenticated', 'public.cycle_access_log', 'update,delete,truncate')::text, coalesce(has_function_privilege('anon', to_regprocedure('public.ist_betreuerkonto(uuid)'), 'execute'), true)::text)`;
const ps = (sql) => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtX", "-q", "-v", "ON_ERROR_STOP=1"], { input: sql, stdio: ["pipe", "pipe", "pipe"] }).toString().split("\n").filter((z) => z.startsWith("ERG"));
const frage = `select 'ERG ' || (${SCHRITT1})::text || ' ' || ${STRUKTUR};`;
console.log("nach 0167:", ps(frage).join(" "));
const rueck = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-j84/supabase/rueckweg/0167_rueckweg.sql", "utf8").replace(/^begin;$/m, "").replace(/^commit;$/m, "");
console.log("nach Rueckweg (zurueckgerollt):", ps(`begin;\n${rueck}\n${frage}\nrollback;`).join(" "));
console.log("ein Schluessel zurueck (zurueckgerollt):", ps(`begin;\nalter table public.vbg_export_log drop constraint vbg_export_log_actor_id_fkey, add constraint vbg_export_log_actor_id_fkey foreign key (actor_id) references public.profiles(id) on delete cascade;\n${frage}\nrollback;`).join(" "));
console.log("DELETE zurueck (zurueckgerollt):", ps(`begin;\ngrant delete on public.cycle_access_log to authenticated;\n${frage}\nrollback;`).join(" "));
console.log("anon darf ist_betreuerkonto (zurueckgerollt):", ps(`begin;\ngrant execute on function public.ist_betreuerkonto(uuid) to anon;\n${frage}\nrollback;`).join(" "));
