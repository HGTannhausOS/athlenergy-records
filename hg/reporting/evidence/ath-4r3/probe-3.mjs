// Durchgang 3 (critical Runde 2): N1, N2, h1 und rueckweg-vorher auf dem
// lokalen Stack, jede Probe eine Transaktion mit rollback. Rueckweg-Dateien
// und Migration woertlich, nur ohne ihre Zeilen `begin;`/`commit;` (sonst
// waeren sie nicht zurueckzurollen). Abfragen woertlich aus dem Fahrplan.
//
//   node probe-3.mjs n1|n2|h1|vorher
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { psql, abfrageAusFahrplan, WT } from "./probe.mjs";

const ohneRahmen = (pfad) => readFileSync(join(WT, pfad), "utf8")
  .split("\n").filter((z) => !/^(begin|commit);\s*$/.test(z)).join("\n");
const rahmen = (pfad) => {
  const z = readFileSync(join(WT, pfad), "utf8").split("\n").filter((x) => x.trim() && !x.startsWith("--"));
  return z[0] === "begin;" && z[z.length - 1] === "commit;";
};
const arg = { einzeln: true, args: ["-A", "-F", " | "] };
const zeige = (name, r) => {
  console.log(`=== ${name}\n${r.out.trim()}`);
  const e = r.err.split("\n").filter((z) => /ERROR/.test(z)).join("\n");
  if (e) console.log(e);
  console.log(`exit ${r.status}`);
};

const teil = process.argv[2];

if (teil === "n1") {
  // RW0136_ALT=1: Gegenprobe mit der Fassung von 3eaa881 (ohne insert); Lauf 1 muss 0 statt 2 zeigen.
  const rw = process.env.RW0136_ALT
    ? readFileSync("/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-4r3-update-fahrplan/storage/0136_rueckweg-alt.sql", "utf8")
        .split("\n").filter((z) => !/^(begin|commit);\s*$/.test(z)).join("\n")
    : ohneRahmen("supabase/rueckweg/0136_rueckweg.sql");
  console.log(`0136_rueckweg.sql: erste Anweisung begin, letzte commit: ${rahmen("supabase/rueckweg/0136_rueckweg.sql")}`);
  const vorher = abfrageAusFahrplan("rueckweg-vorher");
  zeige("N1: Mannschaft ohne Zeile bekommt AUS, bestehende Zeilen bleiben, zweiter Lauf aendert nichts", psql(`begin;
-- Ausgangslage: je eine bestehende Zeile sicher AN und sicher AUS
update public.monitoring_config set acwr_player_entry = true
  where team_id = (select min(team_id::text)::uuid from public.monitoring_config);
update public.monitoring_config set acwr_player_entry = false
  where team_id = (select max(team_id::text)::uuid from public.monitoring_config);
-- zwei Mannschaften, wie der neue Code sie anlegt (createTeam: club_id, name, sport, sports; keine Zeile)
insert into public.teams (club_id, name, sport, sports)
  select club_id, 'Probe N1 ohne Zeile ' || g, sport, sports from public.teams, generate_series(1, 2) g
  where id = (select min(id::text)::uuid from public.teams);
create temp table neu as select id from public.teams where name like 'Probe N1 ohne Zeile %';
select 'neue Mannschaften ohne Zeile' as was, count(*)::text as n from neu
  where not exists (select 1 from public.monitoring_config c where c.team_id = neu.id);
-- rueckweg-vorher, woertlich (erste Spalte: mannschaften_ohne_einstellungen)
${vorher}
create temp table v1 as select team_id, to_jsonb(c) as zeile, acwr_player_entry from public.monitoring_config c;
select 'bestehende Zeilen vorher (AN/AUS)' as was,
  count(*) filter (where acwr_player_entry)::text || '/' || count(*) filter (where not acwr_player_entry)::text as n from v1;
-- Lauf 1
${rw}
select 'Lauf 1: neue Mannschaften mit Zeile false' as was,
  (select count(*) from public.monitoring_config c join neu on neu.id = c.team_id where c.acwr_player_entry = false)::text as n;
select 'Lauf 1: bestehende Zeilen veraendert' as was,
  (select count(*) from v1 join public.monitoring_config c using (team_id) where to_jsonb(c) is distinct from v1.zeile)::text as n;
select 'Lauf 1: bestehende Zeilen weg' as was,
  (select count(*) from v1 where not exists (select 1 from public.monitoring_config c where c.team_id = v1.team_id))::text as n;
select 'Lauf 1: Zeilen gesamt = vorher + neue' as was,
  ((select count(*) from public.monitoring_config) = (select count(*) from v1) + (select count(*) from neu))::text as n;
select 'Lauf 1: Standardwerte' as was, string_agg(column_name || '=' || column_default, ', ' order by column_name) as n
  from information_schema.columns where table_schema = 'public'
  and ((table_name = 'profiles' and column_name in ('collect_acwr', 'show_acwr')) or (table_name = 'monitoring_config' and column_name = 'acwr_player_entry'));
${vorher}
-- Lauf 2
create temp table v2 as select team_id, to_jsonb(c) as zeile from public.monitoring_config c;
${rw}
select 'Lauf 2: Zeilen veraendert, neu oder weg' as was,
  ((select count(*) from v2 join public.monitoring_config c using (team_id) where to_jsonb(c) is distinct from v2.zeile)
   + (select count(*) from public.monitoring_config c where not exists (select 1 from v2 where v2.team_id = c.team_id))
   + (select count(*) from v2 where not exists (select 1 from public.monitoring_config c where c.team_id = v2.team_id)))::text as n;
rollback;
`, arg));
}

if (teil === "n2") {
  const rw = ohneRahmen("supabase/rueckweg/0152_rueckweg.sql");
  const mig = ohneRahmen("supabase/migrations/0152_gps_einheiten.sql");
  const struktur = abfrageAusFahrplan("schritt-2-struktur");
  const v2 = abfrageAusFahrplan("schritt-2-vorher");
  const daten = abfrageAusFahrplan("schritt-2-daten");
  const ok = `select count(*) filter (where ok)::text || ' von ' || count(*)::text || ' true; false: ' || coalesce(string_agg(pruefung, '; ') filter (where not ok), '-') as struktur from (${struktur.replace(/;\s*$/, "")}) s;`;
  zeige("N2: 0152 nach ihrem Rueckweg erneut, Halt-Zweig", psql(`begin;
create temp table gps0 as select player_id, entry_date, parameter_key, value from public.load_entries;
select 'vorher: GPS-Zeilen' as was, count(*)::text as n from gps0;
${ok}
-- Rueckweg 0152 (alter Code laeuft im Halt)
${rw}
select 'nach Rueckweg 0152' as was, '' as n;
${ok}
${v2}
-- Im Halt importiert der alte Code GPS: Upsert ueber den alten Schluessel (onConflict player_id,entry_date,parameter_key)
insert into public.load_entries (player_id, entry_date, parameter_key, value)
  select player_id, entry_date + 1000, parameter_key, value from gps0 order by player_id, entry_date, parameter_key limit 3
  on conflict (player_id, entry_date, parameter_key) do update set value = excluded.value;
insert into public.load_entries (player_id, entry_date, parameter_key, value)
  select player_id, entry_date + 1000, parameter_key, value + 1 from gps0 order by player_id, entry_date, parameter_key limit 3
  on conflict (player_id, entry_date, parameter_key) do update set value = excluded.value;
select 'Halt: alter Import, 3 neue Zeilen (zweimal geschrieben)' as was, ((select count(*) from public.load_entries) - (select count(*) from gps0))::text as n;
-- 0152 noch einmal, woertlich
${mig}
select 'nach 0152 erneut' as was, '' as n;
${ok}
${daten}
select 'Zeilen: alle alten Werte unveraendert da' as was,
  (not exists (select 1 from gps0 g where not exists (select 1 from public.load_entries l
     where l.player_id = g.player_id and l.entry_date = g.entry_date and l.parameter_key = g.parameter_key
       and l.value is not distinct from g.value and l.session_no = 1)))::text as n;
select 'Zeilen: gesamt = vorher + 3' as was, ((select count(*) from public.load_entries) = (select count(*) from gps0) + 3)::text as n;
rollback;
`, arg));
}

if (teil === "h1") {
  const rw = ohneRahmen("supabase/rueckweg/0133_rueckweg.sql");
  const zaehlen = abfrageAusFahrplan("0133-zaehlen");
  const zurueck = abfrageAusFahrplan("0133-zurueckholen");
  zeige("h1: 0133-zaehlen vor und nach dem Zurueckholen", psql(`begin;
${zaehlen}
select 'auto_revoke im Protokoll (Demodaten)' as was, count(*)::text as n from public.cycle_access_log where action = 'auto_revoke';
${rw}
-- Paare Betreuer/Spielerin: zwei zustaendige, eines nicht zustaendig (Betreuer einer anderen Mannschaft)
create temp table paare as
  (select st.id as staff_id, sp.id as player_id, true as zustaendig
     from public.profiles st cross join public.profiles sp
    where st.role::text in ('athletic_trainer', 'trainer', 'physio') and sp.role::text = 'player'
      and public.cycle_staff_zustaendig(st.id, sp.id) order by st.id, sp.id limit 2)
  union all
  (select st.id, sp.id, false
     from public.profiles st cross join public.profiles sp
    where st.role::text in ('athletic_trainer', 'trainer', 'physio') and sp.role::text = 'player' and sp.team_id is not null
      and not public.cycle_staff_zustaendig(st.id, sp.id) order by st.id, sp.id limit 1);
select 'Paare zustaendig/nicht zustaendig' as was,
  count(*) filter (where zustaendig)::text || '/' || count(*) filter (where not zustaendig)::text as n from paare;
delete from public.cycle_access_grants g using paare p where g.staff_id = p.staff_id and g.player_id = p.player_id;
delete from public.cycle_access_log l using paare p where l.staff_id = p.staff_id and l.player_id = p.player_id;
insert into public.cycle_access_log (player_id, staff_id, category, action, created_at)
  select player_id, staff_id, 'insights', 'auto_revoke', timestamptz '2026-12-01 10:00+00' from paare;
select 'Soll: freigaben +3, an_nicht_zustaendige +1' as was, '' as n;
${zaehlen}
${zurueck}
${zaehlen}
rollback;
`, arg));
}

if (teil === "vorher") {
  const q = abfrageAusFahrplan("rueckweg-vorher");
  zeige("rueckweg-vorher am Stand", psql(`begin;\n${q}\nrollback;\n`, arg));
  zeige("rueckweg-vorher nach Rueckweg 0133 und 0136", psql(`begin;\n${ohneRahmen("supabase/rueckweg/0133_rueckweg.sql")}\n${ohneRahmen("supabase/rueckweg/0136_rueckweg.sql")}\n${q}\nrollback;\n`, arg));
  zeige("0133-zaehlen am Stand", psql(`begin;\n${abfrageAusFahrplan("0133-zaehlen")}\nrollback;\n`, arg));
}
