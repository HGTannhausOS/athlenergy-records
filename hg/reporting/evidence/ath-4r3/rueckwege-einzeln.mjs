// Jeder Rueckweg einzeln, im Endstand nach Schritt 4 (alle spaeteren
// Migrationen drin), danach die abhaengigen Funktionen und Lesewege. Jeder
// Fall in EINER Transaktion, die zurueckgerollt wird; die begin/commit-Zeilen
// der Rueckweg-Dateien werden dafuer weggelassen (der Rest woertlich). Jeder
// Rueckweg laeuft zweimal hintereinander. Sperren (0134 vor 0145, 0147 vor
// 0152, 0152 mit Zeilen einer zweiten Einheit) muessen mit exit 3 abbrechen.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { psql, WT } from "./probe.mjs";

const rw = (nr) => readFileSync(join(WT, `supabase/rueckweg/${nr}_rueckweg.sql`), "utf8")
  .split("\n").filter((z) => !/^(begin|commit);\s*$/.test(z)).join("\n");
const zweimal = (...nrs) => nrs.map((n) => `${rw(n)}\n${rw(n)}`).join("\n");

const ids = `
create temp table k as select
  (select id from public.profiles where username = 'lokal.at') as at,
  (select min(player_id::text)::uuid from public.load_entries) as spg;
alter table k add column d date;
update k set d = (select max(entry_date) from public.load_entries where player_id = k.spg);
grant select on k to authenticated;
`;
const alsAT = `select set_config('request.jwt.claims', (select json_build_object('sub', at::text, 'role', 'authenticated')::text from k), true) is not null as rolle_gesetzt;
select set_config('request.jwt.claim.sub', (select at::text from k), true) is not null as rolle_gesetzt;
set local role authenticated;`;
const funktionen = (...namen) => `select 'Funktionen da: ${namen.join(", ")}' as was, count(*)::text as n from pg_proc where pronamespace = 'public'::regnamespace and proname in (${namen.map((n) => `'${n}'`).join(", ")});`;
const spalten = (tab, ...sp) => `select 'Spalten da: ${tab}.${sp.join("/")}' as was, count(*)::text as n from information_schema.columns where table_schema = 'public' and table_name = '${tab}' and column_name in (${sp.map((s) => `'${s}'`).join(", ")});`;
const altesGpsUpsert = `insert into public.load_entries (player_id, entry_date, parameter_key, value)
  select player_id, entry_date, parameter_key, value from public.load_entries
  where player_id = (select spg from k) and entry_date = (select d from k) limit 1
  on conflict (player_id, entry_date, parameter_key) do update set value = excluded.value;
select 'alter GPS-Upsert (onConflict player_id,entry_date,parameter_key)' as was, 'geht' as n;`;

const faelle = [
  ["Vorher (Endstand): alter GPS-Upsert", 3, `${ids}\n${altesGpsUpsert}`],
  ["0153", 0, `${zweimal("0153")}
select 'Regeln der neun Tabellen / for all / betreute_spieler' as was,
  (select count(*) from pg_policies where schemaname = 'public' and tablename in ('training_sessions', 'training_logs', 'wellness_entries', 'hrv_entries', 'daily_loads', 'cmj_tests', 'submax_hr_tests', 'diagnostics', 'load_entries'))::text || '/' ||
  (select count(*) from pg_policies where schemaname = 'public' and cmd = 'ALL' and tablename in ('training_sessions', 'training_logs', 'wellness_entries', 'hrv_entries', 'daily_loads', 'cmj_tests', 'submax_hr_tests', 'diagnostics', 'load_entries'))::text || '/' ||
  (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and proname = 'betreute_spieler')::text as n;`],
  ["0152 mit Zeile einer zweiten Einheit (Sperre)", 3, `insert into public.load_entries (player_id, entry_date, parameter_key, value, session_no)
  select player_id, entry_date, parameter_key, value, 2 from public.load_entries limit 1;
${rw("0152")}`],
  ["0152", 0, `${ids}\n${zweimal("0152")}
${spalten("load_entries", "session_no")}
${spalten("monitoring_config", "gps_referenz_ab", "gps_min_minuten", "gps_aufwaermen_zaehlen", "gps_ersatz_referenz", "gps_einstellung_geaendert_am", "gps_einstellung_geaendert_von")}
${spalten("tracker_uploads", "system", "session_no")}
select 'GPS-Schluessel' as was, string_agg(conname, ', ') as n from pg_constraint where conrelid = 'public.load_entries'::regclass and contype = 'u';
${altesGpsUpsert}
${alsAT}
select 'athlet_gps_tag als AT (Fassung 0147)' as was, (r->>'sichtbar') || ' werte=' || jsonb_array_length(r->'werte') || ' session_no im Wert=' || coalesce((r->'werte'->0) ? 'session_no', false)::text as n
  from (select public.athlet_gps_tag((select spg from k), (select d from k)) as r) s;
reset role;`],
  ["0147 vor 0152 (Sperre)", 3, rw("0147")],
  ["0152, dann 0147", 0, `${ids}\n${zweimal("0152", "0147")}
${funktionen("athlet_gps_tag")}
${spalten("monitoring_config", "athlete_gps_visible")}
${alsAT}
select 'load_entries des GPS-Athleten als AT (Regel)' as was, count(*)::text as n from public.load_entries where player_id = (select spg from k);
reset role;`],
  ["0151", 0, `${ids}\n${zweimal("0151")}
${funktionen("setze_tageswerte_einrichtung")}
${spalten("monitoring_config", "rpe_verdeckt")}
${alsAT}
with u as (update public.monitoring_config set acwr_player_entry = acwr_player_entry returning 1)
select 'monitoring_config als AT aendern (Regel)' as was, count(*)::text as n from u;
reset role;`],
  ["0150", 0, `${zweimal("0150")}
${spalten("diagnostics", "cod_505_left", "cod_505_right", "pro_agility_left", "pro_agility_right", "t_test", "illinois")}
select 'diagnostics select *' as was, count(*)::text as n from (select * from public.diagnostics) x;`],
  ["0149", 0, `${zweimal("0149")}
${spalten("diagnostics", "equipment_1_vendor", "equipment_2_vendor")}
select 'diagnostics select *' as was, count(*)::text as n from (select * from public.diagnostics) x;`],
  ["0148", 0, `${zweimal("0148")}
select 'profiles_select mit are_friends' as was, count(*)::text as n from pg_policies where schemaname = 'public' and tablename = 'profiles' and policyname = 'profiles_select' and position('are_friends' in qual) > 0;`],
  ["0146", 0, `${zweimal("0146")}\n${funktionen("athlet_belastung")}`],
  ["0134 vor 0145 (Sperre)", 3, rw("0134")],
  ["0145, dann 0134", 0, `${zweimal("0145", "0134")}
${funktionen("athlet_uebungen", "athlet_uebung_saetze")}
${spalten("training_logs", "weight_left", "weight_right")}
select 'Saetze / Pruefsumme grund' as was, count(*)::text || ' / ' || md5(string_agg(concat_ws('|', id, player_id, training_exercise_id, log_date, set_nr, weight, reps, rpe,
  created_at, distance, pace, duration, reps_left, reps_right), ';' order by id)) as n from public.training_logs;`],
  ["0136", 0, `${zweimal("0136")}
select 'Standardwerte' as was, string_agg(column_name || '=' || column_default, ', ' order by column_name) as n from information_schema.columns
  where table_schema = 'public' and ((table_name = 'profiles' and column_name in ('collect_acwr', 'show_acwr')) or (table_name = 'monitoring_config' and column_name = 'acwr_player_entry'));
select 'Zeilen monitoring_config (bleiben)' as was, count(*)::text as n from public.monitoring_config;`],
  ["0135", 0, `${zweimal("0135")}
select 'training_absences da' as was, (to_regclass('public.training_absences') is not null)::text as n;
${spalten("training_days", "start_time")}
select 'match_days_select nennt player' as was, (position('''player''' in qual) > 0)::text as n from pg_policies where tablename = 'match_days' and policyname = 'match_days_select';`],
];

let fehler = 0;
for (const [name, soll, body] of faelle) {
  const r = psql(`begin;\n${body}\nrollback;\n`, { einzeln: true, args: ["-A", "-t", "-F", " = "] });
  const zeilen = r.out.split("\n").filter((z) => z.includes(" = ") && !/^t$/.test(z));
  const meldung = r.err.split("\n").filter((z) => /ERROR/.test(z)).map((z) => z.replace(/^psql:<stdin>:\d+: /, ""));
  const stimmt = r.status === soll;
  if (!stimmt) fehler++;
  console.log(`### Rueckweg ${name} – exit ${r.status} (erwartet ${soll}) ${stimmt ? "wie erwartet" : "UNERWARTET"}`);
  for (const z of zeilen) console.log(`- ${z}`);
  for (const z of meldung) console.log(`- Meldung: ${z}`);
  console.log("");
}
console.log(fehler === 0 ? "alle Faelle wie erwartet" : `${fehler} Faelle unerwartet`);
process.exit(fehler === 0 ? 0 : 1);
