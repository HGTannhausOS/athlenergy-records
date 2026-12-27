// Rechte je Rolle im Uebergang (ath-4r3): Spieltage, Absagen, Profil eines
// Freundes, athlet_gps_tag, setze_tageswerte_einrichtung.
// Laeuft in EINER Transaktion, die am Ende zurueckgerollt wird. Die
// Testzeilen (zwei Spieltage 2099, zwei Absagen, eine Freundschaft) gibt es
// nur darin. Jede Probe laeuft als echte Rolle (authenticated/anon,
// Zeilenrechte aktiv) mit gesetzter JWT-Kennung; ein Fehler wird als
// „FEHLER <sqlstate>“ festgehalten statt die Transaktion abzubrechen.
// Gibt nur Zahlen und Kennzeichen aus, keine Werte einzelner Personen.
//   node rollen.mjs <titel>
import { psql } from "./probe.mjs";

const ROLLEN = ["anon", "spA", "spB", "spG", "trainer", "at", "physio", "admin"];

const setup = `
begin;
create schema probe_4r3;
grant usage on schema probe_4r3 to authenticated, anon;
create table probe_4r3.ids (k text primary key, id uuid);
create table probe_4r3.erg (nr serial, rolle text, probe text, wert text);
grant select on probe_4r3.ids to authenticated, anon;
grant insert, select on probe_4r3.erg to authenticated, anon;
grant usage on sequence probe_4r3.erg_nr_seq to authenticated, anon;

insert into probe_4r3.ids select 'admin', id from public.profiles where username = 'lokal.admin';
insert into probe_4r3.ids select 'at', id from public.profiles where username = 'lokal.at';
insert into probe_4r3.ids select 'trainer', id from public.profiles where username = 'testertrainer';
insert into probe_4r3.ids select 'physio', id from public.profiles where username = 'testerphysio';
insert into probe_4r3.ids select 'T_tr', team_id from public.profiles where username = 'testertrainer';
insert into probe_4r3.ids select 'spA', min(id::text)::uuid from public.profiles
  where role::text = 'player' and team_id = (select id from probe_4r3.ids where k = 'T_tr');
insert into probe_4r3.ids select 'T_B', min(team_id::text)::uuid from public.profiles
  where role::text = 'player' and team_id is not null and team_id <> (select id from probe_4r3.ids where k = 'T_tr');
insert into probe_4r3.ids select 'spB', min(id::text)::uuid from public.profiles
  where role::text = 'player' and team_id = (select id from probe_4r3.ids where k = 'T_B');
insert into probe_4r3.ids select 'spG', min(player_id::text)::uuid from public.load_entries;
insert into probe_4r3.ids select 'T_G', team_id from public.profiles where id = (select id from probe_4r3.ids where k = 'spG');
create table probe_4r3.gps_tag as
  select max(entry_date) as d from public.load_entries where player_id = (select id from probe_4r3.ids where k = 'spG');
grant select on probe_4r3.gps_tag to authenticated, anon;

-- Lage festhalten (nur Kennzeichen):
insert into probe_4r3.erg (rolle, probe, wert) values
  ('lage', 'trainer-Mannschaft = GPS-Mannschaft', ((select id from probe_4r3.ids where k = 'T_tr') = (select id from probe_4r3.ids where k = 'T_G'))::text),
  ('lage', 'GPS-Mannschaft tracker_enabled', (select coalesce(tracker_enabled, false)::text from public.monitoring_config
     where team_id = (select id from probe_4r3.ids where k = 'T_G'))),
  ('lage', 'physio in staff_teams: T_tr/T_B/T_G', (select
     exists (select 1 from public.staff_teams where profile_id = (select id from probe_4r3.ids where k = 'physio') and team_id = (select id from probe_4r3.ids where k = 'T_tr'))::text || '/' ||
     exists (select 1 from public.staff_teams where profile_id = (select id from probe_4r3.ids where k = 'physio') and team_id = (select id from probe_4r3.ids where k = 'T_B'))::text || '/' ||
     exists (select 1 from public.staff_teams where profile_id = (select id from probe_4r3.ids where k = 'physio') and team_id = (select id from probe_4r3.ids where k = 'T_G'))::text)),
  ('lage', 'Kennungen gefunden', (select count(*) filter (where id is not null)::text || ' von ' || count(*)::text from probe_4r3.ids));

-- Testzeilen
insert into public.match_days (team_id, date) values
  ((select id from probe_4r3.ids where k = 'T_tr'), '2099-01-01'),
  ((select id from probe_4r3.ids where k = 'T_B'), '2099-01-02');
insert into public.friendships (requester_id, addressee_id, status) values
  ((select id from probe_4r3.ids where k = 'spA'), (select id from probe_4r3.ids where k = 'spB'), 'accepted');
do $$ begin
  if to_regclass('public.training_absences') is not null then
    execute $q$insert into public.training_absences (player_id, absence_date) values
      ((select id from probe_4r3.ids where k = 'spA'), '2099-01-01'),
      ((select id from probe_4r3.ids where k = 'spB'), '2099-01-01')$q$;
  end if;
end $$;
`;

function als(rolle) {
  if (rolle === "anon") {
    return `reset role;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select set_config('request.jwt.claim.sub', '', true);
set local role anon;`;
  }
  return `reset role;
select set_config('request.jwt.claims', (select json_build_object('sub', id::text, 'role', 'authenticated')::text from probe_4r3.ids where k = '${rolle}'), true);
select set_config('request.jwt.claim.sub', (select id::text from probe_4r3.ids where k = '${rolle}'), true);
set local role authenticated;`;
}

/** Ein Block, der eine Probe als die aktuelle Rolle ausfuehrt. sql liefert einen Text in v. */
function probe(rolle, name, sql) {
  return `do $p$ declare v text; begin
  begin
    execute $q$${sql}$q$ into v;
    insert into probe_4r3.erg (rolle, probe, wert) values ('${rolle}', '${name}', coalesce(v, 'null'));
  exception when others then
    insert into probe_4r3.erg (rolle, probe, wert) values ('${rolle}', '${name}', 'FEHLER ' || sqlstate);
  end;
end $p$;`;
}

const id = (k) => `(select id from probe_4r3.ids where k = '${k}')`;
const PROBEN = [
  ["Spieltage sichtbar: Mannschaft trainer / andere",
   `select count(*) filter (where team_id = ${id("T_tr")})::text || '/' || count(*) filter (where team_id = ${id("T_B")})::text from public.match_days where date >= '2099-01-01'`],
  ["Absagen sichtbar: spA / spB",
   `select count(*) filter (where player_id = ${id("spA")})::text || '/' || count(*) filter (where player_id = ${id("spB")})::text from public.training_absences`],
  ["Absage fuer spA eintragen",
   `with x as (insert into public.training_absences (player_id, absence_date) values (${id("spA")}, '2099-01-03') returning 1) select 'ok ' || count(*)::text from x`],
  ["Profil von spB (Freund von spA) sichtbar, mit injury_status",
   `select count(*)::text || '/' || count(injury_status)::text from public.profiles where id = ${id("spB")}`],
  ["athlet_gps_tag(spG, Tag) – Schalter AUS",
   `select coalesce((r->>'sichtbar') || ' werte=' || coalesce(jsonb_array_length(r->'werte'), 0)::text, 'null') from (select public.athlet_gps_tag(${id("spG")}, (select d from probe_4r3.gps_tag)) as r) s`],
  ["Vergleich: load_entries von spG direkt lesbar (Zeilen)",
   `select count(*)::text from public.load_entries where player_id = ${id("spG")}`],
  ["Vergleich: monitoring_config direkt aendern (Mannschaft trainer / andere)",
   `with a as (update public.monitoring_config set updated_at = now() where team_id = ${id("T_tr")} returning 1),
         b as (update public.monitoring_config set updated_at = now() where team_id = ${id("T_B")} returning 1)
    select (select count(*) from a)::text || '/' || (select count(*) from b)::text`],
  ["setze_tageswerte_einrichtung(Mannschaft trainer)",
   `select 'ok' from (select public.setze_tageswerte_einrichtung(${id("T_tr")}, true, null)) s`],
  ["setze_tageswerte_einrichtung(andere Mannschaft)",
   `select 'ok' from (select public.setze_tageswerte_einrichtung(${id("T_B")}, true, null)) s`],
];

let sql = setup;
for (const r of ROLLEN) {
  sql += `\n${als(r)}\n`;
  for (const [name, q] of PROBEN) sql += probe(r, name, q) + "\n";
}
// Schalter AN fuer die GPS-Mannschaft (nur wenn es ihn gibt), dann noch einmal.
sql += `
reset role;
do $$ begin
  if exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'monitoring_config' and column_name = 'athlete_gps_visible') then
    execute $q$update public.monitoring_config set athlete_gps_visible = true where team_id = (select id from probe_4r3.ids where k = 'T_G')$q$;
  end if;
end $$;
`;
for (const r of ["spG", "spA", "physio", "trainer"]) {
  sql += `\n${als(r)}\n` + probe(r, "athlet_gps_tag(spG, Tag) – Schalter AN",
    `select coalesce((r->>'sichtbar') || ' werte=' || coalesce(jsonb_array_length(r->'werte'), 0)::text, 'null') from (select public.athlet_gps_tag(${id("spG")}, (select d from probe_4r3.gps_tag)) as r) s`) + "\n";
}
// Athletiktrainer OHNE die GPS-Mannschaft (Zuordnung in der Transaktion entzogen).
sql += `
reset role;
delete from public.staff_teams where profile_id = (select id from probe_4r3.ids where k = 'at') and team_id = (select id from probe_4r3.ids where k = 'T_G');
${als("at")}
${probe("at ohne GPS-Mannschaft", "athlet_gps_tag(spG, Tag) – Schalter AN", `select coalesce((r->>'sichtbar') || ' werte=' || coalesce(jsonb_array_length(r->'werte'), 0)::text, 'null') from (select public.athlet_gps_tag(${id("spG")}, (select d from probe_4r3.gps_tag)) as r) s`)}
${probe("at ohne GPS-Mannschaft", "setze_tageswerte_einrichtung(GPS-Mannschaft)", `select 'ok' from (select public.setze_tageswerte_einrichtung(${id("T_G")}, true, null)) s`)}
reset role;
\\pset format unaligned
\\pset tuples_only on
\\pset fieldsep '|'
select rolle, probe, wert from probe_4r3.erg order by nr;
rollback;
`;

const r = psql(sql, { einzeln: true });
if (r.status !== 0) {
  console.error(r.err);
  console.log(`exit ${r.status}`);
  process.exit(r.status ?? 1);
}
const zeilen = r.out.trim().split("\n").filter((z) => z.includes("|")).map((z) => z.split("|"));
console.log(`## ${process.argv[2] ?? "Rollen"}\n`);
for (const [rolle, p, w] of zeilen.filter((z) => z[0] === "lage")) console.log(`- ${p}: ${w}`);
const spalten = [...new Set(zeilen.filter((z) => z[0] !== "lage").map((z) => z[0]))];
const proben = [...new Set(zeilen.filter((z) => z[0] !== "lage").map((z) => z[1]))];
console.log(`\n| Probe | ${spalten.join(" | ")} |\n|---|${spalten.map(() => "---").join("|")}|`);
for (const p of proben) {
  console.log(`| ${p} | ${spalten.map((s) => zeilen.find((z) => z[0] === s && z[1] === p)?.[2] ?? "·").join(" | ")} |`);
}
console.log(`\nexit ${r.status}`);
