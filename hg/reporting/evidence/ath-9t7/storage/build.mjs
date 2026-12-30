// Baut die Probe-Dateien fuer storage ath-9t7 Durchgang 1 (0171).
// Jede Datei laeuft per stdin in psql im Container supabase_db_athlenergy, in
// EINER Transaktion, die am Ende zurueckgerollt wird (ausser keiner: alle
// enden mit rollback). Aufruf: node build.mjs <worktree>
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const wt = process.argv[2];
const aus = import.meta.dirname;
const mig = readFileSync(join(wt, "supabase/migrations/0171_zyklusregel_ausfuehrrecht.sql"), "utf8");
const m155 = readFileSync(join(wt, "supabase/migrations/0155_anon_ohne_rechte.sql"), "utf8");
const r155 = readFileSync(join(wt, "supabase/rueckweg/0155_rueckweg.sql"), "utf8");

// Ohne die eigene Transaktion, damit die Probe sie zurueckrollen kann.
const ohneTx = (s) => s.replace(/^begin;$/m, "").replace(/^commit;$/m, "");
const m171 = ohneTx(mig);
if (m171 === mig) throw new Error("begin/commit nicht gefunden");

// Die VORHER-Abfrage aus dem Kopf, unveraendert (beweist: laeuft ohne Aenderung).
const kopf = mig.split("\n");
const a = kopf.findIndex((z) => z.startsWith("--   select p.oid::regprocedure as funktion"));
const b = kopf.findIndex((z, i) => i > a && z.includes("where p.proname = 'cycle_can_see'"));
if (a < 0 || b < 0) throw new Error("VORHER-Abfrage nicht gefunden");
const vorher = kopf.slice(a, b + 1).map((z) => z.replace(/^--   /, "")).join("\n") + ";";

// Demodaten: Athletin mit 36 Tagen und 1 Einstellung, ohne Freigaben;
// Physio und Athletiktrainer derselben Mannschaft (staff_teams).
const P = "45c8a7fa-f3c1-488a-887f-fd360e7ff73d";
const kopfSql = `\\set ON_ERROR_ROLLBACK on
\\pset pager off
\\pset footer off
begin;
\\set p '${P}'
select (select id from public.profiles where role::text = 'physio' order by id limit 1) as physio,
       (select id from public.profiles where role::text = 'athletic_trainer' order by id limit 1) as at,
       (select id from public.profiles where role::text = 'admin' order by id limit 1) as admin,
       (select id from public.profiles where role::text = 'trainer' order by id limit 1) as trainer,
       (select id from public.profiles where role::text = 'player' and id <> :'p' order by id limit 1) as andere \\gset
-- Freigabe nur in dieser Transaktion: Physio Tage und Verhuetung, AT nichts.
insert into public.cycle_access_grants (player_id, staff_id, category)
values (:'p', :'physio', 'detail'), (:'p', :'physio', 'contraceptive');
`;

const zaehlen = `public.cycle_can_see(:'p', 'detail') as detail, public.cycle_can_see(:'p', 'contraceptive') as verhuetung,
  (select count(*) from public.cycle_checkins where player_id = :'p') as tage,
  (select count(*) from public.cycle_checkin_symptoms s join public.cycle_checkins c on c.id = s.checkin_id where c.player_id = :'p') as symptome,
  (select count(*) from public.cycle_bleeding_items x join public.cycle_checkins c on c.id = x.checkin_id where c.player_id = :'p') as blutung,
  (select count(*) from public.cycle_custom_symptoms where player_id = :'p') as eigene,
  (select count(*) from public.cycle_settings where player_id = :'p') as einstellung`;

const rollen = (stand) => `\\echo ===== Rollen ${stand} =====
${[["physio mit Freigabe", "physio"], ["athletiktrainer ohne Freigabe", "at"], ["admin", "admin"], ["trainer", "trainer"], ["athletin selbst", "p"], ["andere athletin", "andere"]]
  .map(([name, v]) => `select set_config('request.jwt.claims', json_build_object('sub', :'${v}', 'role', 'authenticated')::text, true) \\gset ignoriert_
set local role authenticated;
select '${stand}' as stand, '${name}' as wer, ${zaehlen};
set local role postgres;`).join("\n")}
select set_config('request.jwt.claims', json_build_object('role', 'service_role')::text, true) \\gset ignoriert_
set local role service_role;
select '${stand}' as stand, 'service_role' as wer, ${zaehlen};
set local role postgres;
select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true) \\gset ignoriert_
set local role anon;
\\echo anon ruft die Regel:
select public.cycle_can_see(:'p', 'detail');
\\echo anon liest cycle_checkins:
select count(*) from public.cycle_checkins;
set local role postgres;
`;

const acl = (stand) => `\\echo ===== Rechte ${stand} (VORHER-Abfrage aus dem Kopf von 0171, unveraendert) =====
${vorher}
`;

// Rechteliste wie vor 0155 (lokal gesichert in rechte_sicherung.vor_0155):
// {=X/postgres,postgres=X/postgres,anon=X/postgres,authenticated=X/postgres,service_role=X/postgres}
const vor155 = `\\echo ===== Rechteliste wie vor 0155 hergestellt =====
grant execute on function public.cycle_can_see(uuid, text) to public, anon;
`;

const f = {};
f["h1-jetzt"] = `${kopfSql}${acl("vorher")}${rollen("vorher")}\\echo ===== 0171 =====\n${m171}\n${acl("nach 0171")}${rollen("nach 0171")}\\echo ===== 0171 zweiter Lauf =====\n${m171}\n${acl("nach zweitem Lauf")}rollback;\n`;
f["h2-vor0155"] = `${kopfSql}${vor155}${acl("vorher")}${rollen("vorher")}\\echo ===== 0171 =====\n${m171}\n${acl("nach 0171")}${rollen("nach 0171")}\\echo ===== 0171 zweiter Lauf =====\n${m171}\n${acl("nach zweitem Lauf")}rollback;\n`;
// 0155 nach 0171 (Reihenfolge, wenn 0155 auf der echten Datenbank noch fehlt)
f["h3-0155-danach"] = `${kopfSql}${vor155}\\echo ===== 0171 =====\n${m171}\n\\echo ===== 0155 danach =====\n${ohneTx(m155)}\n${acl("nach 0171 und 0155")}rollback;\n`;
// Rueckweg 0155 nach 0171, wenn 0155 VOR 0171 lief (der lokale Stand)
f["h4-rueckweg0155"] = `${kopfSql}\\echo ===== 0171 =====\n${m171}\n\\echo ===== Rueckweg 0155 danach =====\n${ohneTx(r155)}\n${acl("nach Rueckweg 0155")}\\echo ===== 0171 noch einmal =====\n${m171}\n${acl("nach 0171 erneut")}rollback;\n`;

// Abbruchfaelle: jede muss mit „0171 abgebrochen“ enden.
const abbruch = (name, vorbereitung, migration = m171) => {
  f[name] = `\\pset pager off\nbegin;\n${vorbereitung}\n${migration}\n\\echo ===== danach (nur wenn kein Abbruch) =====\n${acl("danach")}rollback;\n`;
};
abbruch("a1-fehlt", "alter function public.cycle_can_see(uuid, text) rename to cycle_can_see_weg;");
abbruch("a2-zweite-signatur", "create function public.cycle_can_see(uuid) returns boolean language sql as $x$ select false $x$;");
// Nicht mehr mit einer neuen Rolle und `grant … to current_user with set
// true`: Das liess den lokalen Postgres am 29.12.2026 21:51:51 UTC mit
// Segfault abstuerzen. authenticated ist eine vorhandene Rolle ohne Besitz.
abbruch("a3-nicht-eigentuemer", "set local role authenticated;");
abbruch("a4-fremde-rolle-verliert", `${vor155}create role probe_0171_verliert;`);
abbruch("a5-rueckgabe", "alter function public.cycle_can_see(uuid, text) security invoker;");
// Mutationen der Migration selbst, auf dem Stand wie vor 0155
const ohneGrant = m171.replace(/^grant execute on function public\.cycle_can_see\(uuid, text\) to authenticated, service_role;$/m, "");
if (ohneGrant === m171) throw new Error("grant-Zeile nicht gefunden");
abbruch("m1-ohne-grant", `${vor155}revoke all on function public.cycle_can_see(uuid, text) from authenticated, service_role;`, ohneGrant);
const nurPublic = m171.replace("from public, anon;", "from public;");
if (nurPublic === m171) throw new Error("revoke-Zeile nicht gefunden");
abbruch("m2-anon-bleibt", vor155, nurPublic);
const nurAnon = m171.replace("from public, anon;", "from anon;");
abbruch("m3-public-bleibt", vor155, nurAnon);

for (const [name, text] of Object.entries(f)) writeFileSync(join(aus, `probe-${name}.sql`), text);
console.log(Object.keys(f).map((n) => `probe-${n}.sql`).join("\n"));
