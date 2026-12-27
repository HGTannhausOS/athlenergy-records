// „Code zurueck“ nachgespielt (ath-4r3), am Endstand nach Schritt 4.
// Der alte Code (13555e0, src/app/admin/players/actions.ts:278 und :284)
// speichert die Mannschaften einer Betreuerin als „alles loeschen, neu
// einfuegen“. Hier in SQL nachgebaut: delete aller staff_teams-Zeilen der
// Betreuerin, dann dieselben Zeilen wieder einfuegen (zwei Anweisungen, wie
// zwei Anfragen). Gezaehlt werden ihre Zyklus-Freigaben.
//   Lauf A: mit Trigger aus 0133 (der Fall, vor dem der Fahrplan warnt).
//   Lauf B: erst der Rueckweg von 0133 woertlich aus dem Fahrplan, dann dasselbe.
//           Danach cycle_can_see als die Betreuerin aufrufen (die Funktion aus
//           0141 ruft cycle_staff_zustaendig).
// Beide Laeufe werden zurueckgerollt.
import { psql, abfrageAusFahrplan } from "./probe.mjs";

const vorbereitung = `
create temp table s as
  select staff_id as id from public.cycle_access_grants group by 1 order by count(*) desc, 1 limit 1;
create temp table sp as
  select player_id as id, category from public.cycle_access_grants where staff_id = (select id from s) limit 1;
grant select on s, sp to authenticated;
select 'Freigaben der Betreuerin vorher' as was, count(*) as n from public.cycle_access_grants where staff_id = (select id from s);
create temp table alt as select * from public.staff_teams where profile_id = (select id from s);
`;
const altesSpeichern = `
delete from public.staff_teams where profile_id = (select id from s);
insert into public.staff_teams select * from alt;
select 'Freigaben nach altem Speichern' as was, count(*) as n from public.cycle_access_grants where staff_id = (select id from s);
select 'staff_teams-Zeilen danach = vorher' as was, ((select count(*) from public.staff_teams where profile_id = (select id from s)) = (select count(*) from alt))::int as n;
`;

const laufA = `begin;\n${vorbereitung}\n${altesSpeichern}\nrollback;\n`;
const laufB = `begin;
${vorbereitung}
-- Rueckweg 0133, woertlich aus dem Fahrplan:
${abfrageAusFahrplan("0133-rueckweg")}
select 'Trigger und Funktionen aus 0133 nach dem Rueckweg' as was,
  (select count(*) from pg_trigger where tgname in ('cycle_freigaben_profile_wechsel', 'cycle_freigaben_staff_teams'))
  + (select count(*) from pg_proc where pronamespace = 'public'::regnamespace and proname in ('cycle_freigaben_aufraeumen', 'cycle_staff_zustaendig')) as n;
${altesSpeichern}
select set_config('request.jwt.claims', (select json_build_object('sub', id::text, 'role', 'authenticated')::text from s), true) is not null as gesetzt;
select set_config('request.jwt.claim.sub', (select id::text from s), true) is not null as gesetzt;
set local role authenticated;
do $$ declare v boolean; begin
  select public.cycle_can_see((select id from sp), (select category from sp)) into v;
  raise notice 'cycle_can_see als Betreuerin: %', v;
exception when others then
  raise notice 'cycle_can_see als Betreuerin: FEHLER % – %', sqlstate, sqlerrm;
end $$;
reset role;
rollback;
`;

for (const [name, sql] of [["Lauf A – mit Trigger 0133, alter Code speichert", laufA], ["Lauf B – erst Rueckweg 0133, dann alter Code", laufB]]) {
  const r = psql(sql, { einzeln: true, args: ["-A", "-t", "-F", " | "] });
  console.log(`## ${name}`);
  console.log(r.out.trim());
  console.log(r.err.split("\n").filter((z) => /NOTICE:  cycle|ERROR/.test(z)).join("\n"));
  console.log(`exit ${r.status}\n`);
}
