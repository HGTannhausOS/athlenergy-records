// F3 (Durchgang 2): Das Zurueckholen bringt nur zurueck, was ZULETZT
// automatisch entzogen wurde; ein Gleichstand der Zeit holt nie zurueck.
// Eine Transaktion, zurueckgerollt. Die Abfrage kommt woertlich aus dem
// Fahrplan (Marke 0133-zurueckholen), der Rueckweg woertlich aus
// supabase/rueckweg/0133_rueckweg.sql ohne seine begin/commit-Zeilen (sonst
// waere er nicht zurueckzurollen), zweimal.
//
// Teil A: synthetische Protokolle mit festen Zeiten je Fall (Spielerin,
//         Betreuerin, Kategorie 'insights'), vorher alle Freigaben und
//         Protokollzeilen dieser Tripel entfernt.
// Teil B: wie die echte Datenbank schreibt – mehrere Zeilen in EINER
//         Transaktion bekommen dasselbe now().
// Teil C: der ganze Weg mit Trigger: alter Code speichert eine Betreuerin
//         (alles loeschen, neu einfuegen), danach entzieht eine Spielerin
//         selbst; Rueckweg, Zurueckholen.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { psql, abfrageAusFahrplan, WT } from "./probe.mjs";

const datei = readFileSync(join(WT, "supabase/rueckweg/0133_rueckweg.sql"), "utf8");
const zeilen = datei.split("\n").filter((z) => z.trim() && !z.startsWith("--"));
const rahmen = zeilen[0] === "begin;" && zeilen[zeilen.length - 1] === "commit;";
const rw = zeilen.slice(1, -1).join("\n");
// ALT=1: die Fassung vor Durchgang 2 (Gegenprobe; muss Faelle 2, 6–9 und C falsch zurueckholen).
const zurueck = process.env.ALT
  ? `insert into public.cycle_access_grants (player_id, staff_id, category)
select distinct player_id, staff_id, category
from public.cycle_access_log where action = 'auto_revoke'
on conflict (player_id, staff_id, category) do nothing;`
  : abfrageAusFahrplan("0133-zurueckholen");

// Faelle: [Name, [[Aktion, Minute], ...], Freigabe am Ende vorhanden?, Soll nach Zurueckholen]
const faelle = [
  ["1 nur auto_revoke", [["auto_revoke", 0]], false, true],
  ["2 auto_revoke, grant, revoke", [["auto_revoke", 0], ["grant", 1], ["revoke", 2]], false, false],
  ["3 auto_revoke, grant, auto_revoke", [["auto_revoke", 0], ["grant", 1], ["auto_revoke", 2]], false, true],
  ["4 grant, auto_revoke (normaler Fall)", [["grant", 0], ["auto_revoke", 1]], false, true],
  ["5 auto_revoke, grant (Freigabe steht)", [["auto_revoke", 0], ["grant", 1]], true, true],
  ["6 Gleichstand auto_revoke = revoke", [["auto_revoke", 0], ["revoke", 0]], false, false],
  ["7 Gleichstand auto_revoke = grant", [["auto_revoke", 0], ["grant", 0]], false, false],
  ["8 auto_revoke, revoke spaeter, dann auto_revoke = grant gleichzeitig", [["auto_revoke", 0], ["revoke", 1], ["auto_revoke", 2], ["grant", 2]], false, false],
  ["9 Gleichstand zweier auto_revoke", [["auto_revoke", 0], ["auto_revoke", 0]], false, false],
];

let sql = `begin;
create temp table s as select id from public.profiles where role::text = 'athletic_trainer' order by id limit 1;
create temp table p as select row_number() over (order by id) as nr, id from public.profiles where role::text = 'player' order by id limit ${faelle.length};
select 'Spielerinnen fuer die Faelle' as was, count(*)::text as n from p;
delete from public.cycle_access_grants where staff_id = (select id from s) and player_id in (select id from p) and category = 'insights';
delete from public.cycle_access_log where staff_id = (select id from s) and player_id in (select id from p) and category = 'insights';
`;
faelle.forEach(([, schritte, steht], i) => {
  for (const [aktion, minute] of schritte) {
    sql += `insert into public.cycle_access_log (player_id, staff_id, category, action, created_at)
  select (select id from p where nr = ${i + 1}), (select id from s), 'insights', '${aktion}', timestamptz '2026-12-01 10:00:00+00' + interval '${minute} minutes';\n`;
  }
  if (steht) sql += `insert into public.cycle_access_grants (player_id, staff_id, category) select (select id from p where nr = ${i + 1}), (select id from s), 'insights';\n`;
});
sql += `
-- Teil B: zwei Zeilen in einer Transaktion, created_at = now() (Standard)
create temp table pb as select id from public.profiles where role::text = 'player' and id not in (select id from p) order by id limit 2;
delete from public.cycle_access_grants where staff_id = (select id from s) and player_id in (select id from pb) and category = 'insights';
delete from public.cycle_access_log where staff_id = (select id from s) and player_id in (select id from pb) and category = 'insights';
insert into public.cycle_access_log (player_id, staff_id, category, action) select (select min(id::text)::uuid from pb), (select id from s), 'insights', 'auto_revoke';
insert into public.cycle_access_log (player_id, staff_id, category, action) select (select min(id::text)::uuid from pb), (select id from s), 'insights', 'revoke';
insert into public.cycle_access_log (player_id, staff_id, category, action) select (select max(id::text)::uuid from pb), (select id from s), 'insights', 'auto_revoke';
select 'B: Zeiten in einer Transaktion gleich' as was,
  (select count(distinct created_at) = 1 from public.cycle_access_log where player_id in (select id from pb) and staff_id = (select id from s) and category = 'insights')::text as n;

-- Teil C vorbereiten: eine Betreuerin mit Freigaben, alter Code speichert sie
-- Die Demodaten haben keine Freigaben: drei anlegen, an Spielerinnen der eigenen Mannschaft.
create temp table sc as
  select st.profile_id as id from public.staff_teams st join public.profiles pr on pr.id = st.profile_id
  where st.profile_id <> (select id from s) and pr.role::text in ('athletic_trainer', 'trainer', 'physio')
  order by st.profile_id limit 1;
insert into public.cycle_access_grants (player_id, staff_id, category)
  select sp.id, (select id from sc), 'detail' from public.profiles sp
  where sp.role::text = 'player' and sp.team_id in (select team_id from public.staff_teams where profile_id = (select id from sc))
    and sp.id not in (select id from p) and sp.id not in (select id from pb)
  order by sp.id limit 3
  on conflict do nothing;
select 'C: Betreuerin zustaendig fuer alle drei' as was, bool_and(public.cycle_staff_zustaendig(staff_id, player_id))::text as n
  from public.cycle_access_grants where staff_id = (select id from sc);
create temp table cvor as select player_id, staff_id, category from public.cycle_access_grants where staff_id = (select id from sc);
create temp table alt as select * from public.staff_teams where profile_id = (select id from sc);
select 'C: Freigaben der Betreuerin vorher' as was, count(*)::text as n from cvor;
delete from public.staff_teams where profile_id = (select id from sc);
insert into public.staff_teams select * from alt;
select 'C: nach altem Speichern mit Trigger' as was, count(*)::text as n from public.cycle_access_grants where staff_id = (select id from sc);
-- eine Spielerin gibt spaeter neu frei und entzieht dann selbst (eigene Zeiten, spaeter als now())
create temp table cself as select player_id, staff_id, category from cvor order by player_id, category limit 1;
insert into public.cycle_access_log (player_id, staff_id, category, action, created_at)
  select player_id, staff_id, category, 'grant', now() + interval '1 minute' from cself;
insert into public.cycle_access_log (player_id, staff_id, category, action, created_at)
  select player_id, staff_id, category, 'revoke', now() + interval '2 minutes' from cself;

-- Rueckweg 0133 (Datei ohne begin/commit), zweimal
${rw}
${rw}
select 'Trigger und Aufraeum-Funktion nach Rueckweg' as was,
  ((select count(*) from pg_trigger where tgname in ('cycle_freigaben_profile_wechsel', 'cycle_freigaben_staff_teams'))
   + (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and proname = 'cycle_freigaben_aufraeumen'))::text as n;
select 'cycle_staff_zustaendig bleibt' as was, count(*)::text as n from pg_proc where pronamespace = 'public'::regnamespace and proname = 'cycle_staff_zustaendig';

-- Zurueckholen, woertlich aus dem Fahrplan
${zurueck}

select 'A ' || p.nr as was, (exists (select 1 from public.cycle_access_grants g where g.player_id = p.id and g.staff_id = (select id from s) and g.category = 'insights'))::text
  || ' (Freigaben: ' || (select count(*) from public.cycle_access_grants g where g.player_id = p.id and g.staff_id = (select id from s) and g.category = 'insights') || ')' as n
from p order by p.nr;
select 'B auto_revoke = revoke (gleiches now)' as was, (select count(*) from public.cycle_access_grants where player_id = (select min(id::text)::uuid from pb) and staff_id = (select id from s) and category = 'insights')::text as n;
select 'B nur auto_revoke' as was, (select count(*) from public.cycle_access_grants where player_id = (select max(id::text)::uuid from pb) and staff_id = (select id from s) and category = 'insights')::text as n;
select 'C: nach Rueckweg und Zurueckholen' as was, count(*)::text as n from public.cycle_access_grants where staff_id = (select id from sc);
select 'C: die selbst entzogene ist weg' as was, (not exists (select 1 from public.cycle_access_grants g join cself c using (player_id, staff_id, category)))::text as n;
rollback;
`;

const r = psql(sql, { einzeln: true, args: ["-A", "-t", "-F", " | "] });
console.log(`Rueckweg-Datei: erste Anweisung begin, letzte commit: ${rahmen}`);
console.log(`Soll Teil A: ${faelle.map(([n, , , soll]) => `${n.split(" ")[0]}=${soll}`).join(", ")}`);
console.log(r.out.trim());
console.log(r.err.split("\n").filter((z) => /ERROR|FEHLER/.test(z)).join("\n"));
console.log(`exit ${r.status}`);
