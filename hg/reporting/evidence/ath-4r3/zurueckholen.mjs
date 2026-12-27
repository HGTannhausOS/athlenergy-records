// 0133: Freigaben verlieren (alter Code mit Trigger), Rueckweg, Zurueckholen –
// beide Abfragen woertlich aus dem Fahrplan. Zurueckgerollt.
import { psql, abfrageAusFahrplan } from "./probe.mjs";

const sql = `begin;
create temp table s as
  select staff_id as id from public.cycle_access_grants group by 1 order by count(*) desc, 1 limit 1;
create temp table alt as select * from public.staff_teams where profile_id = (select id from s);
select 'vorher', count(*) from public.cycle_access_grants where staff_id = (select id from s);
delete from public.staff_teams where profile_id = (select id from s);
insert into public.staff_teams select * from alt;
select 'nach altem Speichern mit Trigger', count(*) from public.cycle_access_grants where staff_id = (select id from s);
select 'Protokoll auto_revoke', count(*) from public.cycle_access_log where action = 'auto_revoke';
${abfrageAusFahrplan("0133-rueckweg")}
${abfrageAusFahrplan("0133-zurueckholen")}
select 'nach Rueckweg und Zurueckholen', count(*) from public.cycle_access_grants where staff_id = (select id from s);
rollback;
`;
const r = psql(sql, { einzeln: true, args: ["-A", "-t", "-F", " | "] });
console.log(r.out.trim());
console.log(r.err.split("\n").filter((z) => /ERROR/.test(z)).join("\n"));
console.log(`exit ${r.status}`);
