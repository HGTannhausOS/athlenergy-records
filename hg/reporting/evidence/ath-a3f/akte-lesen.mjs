// Lesemengen der dreizehn Akte-Tabellen und der zwei Vorlagen-Tabellen je
// Konto (ath-a3f, Plan Storage 3, Lesevergleich; nach evidence/ath-yjo.2/
// akte-lesen.mjs). Gegen die LOKALE Datenbank ueber docker exec, ohne
// Zugangsdaten; eine Transaktion, zurueckgerollt; jede Leseprobe als echter
// Nutzer (authenticated/anon, RLS aktiv) in einer Untertransaktion.
// Konten: JEDES Profil der Datenbank und anon.
// Probezeilen in der Transaktion: je eine volle Akte (13 Tabellen, auch
// rehab_plan_checks, injury_todos, rehab_goals, die keine Demo-Daten haben) fuer
//   A    einen gewoehnlichen Athleten der Mannschaft X,
//   B    einen Athleten der Mannschaft X MIT staff_teams-Zeile fuer X,
//   T    den Demo-Trainer, MIT staff_teams-Zeile fuer seine eigene Mannschaft,
//   ADM  den ersten Admin (kann sich selbst behandeln: is_strict_admin),
//   PH   den Physio, dessen profiles.team_id auf eine seiner staff_teams-
//        Mannschaften gesetzt wird (kann sich selbst behandeln).
//   node akte-lesen.mjs --aufnehmen <datei.json> [--zusatz <datei.sql>]
//   node akte-lesen.mjs --vergleichen <datei.json> [--zusatz <datei.sql>] [--erwartet-0166]
// --erwartet-0166: jede Abweichung muss genau die Festlegung vor 0166 sein
// (erwartung-vor-0166.md): ADM und PH verlieren je ihre eigene Probezeile in
// injuries, physio_sessions, injury_phases, anamnesis_records, injury_history,
// rehab_test_results, rehab_plan_items, injury_todos, rehab_goals (18 Lesemengen
// je -1), sonst nichts. Sonst Exit 1.
import { execFileSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
const arg = (n) => { const i = process.argv.indexOf(n); return i > 0 ? process.argv[i + 1] : undefined; };
const aufnehmen = arg("--aufnehmen"), vergleichen = arg("--vergleichen"), zusatzDatei = arg("--zusatz");
if (!!aufnehmen === !!vergleichen) { console.error("--aufnehmen <f> | --vergleichen <f>"); process.exit(2); }
const zusatz = zusatzDatei ? readFileSync(zusatzDatei, "utf8") : "";
const psql = (sql) => execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1"],
  { input: sql, encoding: "utf8", maxBuffer: 256 * 1024 * 1024 }).trim();
const ein = (q) => psql(q).split("\n")[0] || "";

const TAB = ["injuries", "physio_sessions", "injury_notes", "injury_phases", "pain_reports", "anamnesis_records", "injury_history",
  "rehab_test_results", "rehab_plan_items", "rehab_plan_checks", "physio_recommendations", "injury_todos", "rehab_goals",
  "anamnesis_templates", "rehab_test_defs"];
const NEUN = ["injuries", "physio_sessions", "injury_phases", "anamnesis_records", "injury_history", "rehab_test_results",
  "rehab_plan_items", "injury_todos", "rehab_goals"];
const trainer = ein("select id from profiles where role='trainer' and team_id is not null order by id limit 1");
const tteam = ein(`select team_id from profiles where id='${trainer}'`);
const physio = ein("select id from profiles where role='physio' and exists (select 1 from staff_teams s where s.profile_id=profiles.id) order by id limit 1");
const phTeam = ein(`select team_id from staff_teams where profile_id='${physio}' order by team_id limit 1`);
const admin = ein("select id from profiles where role='admin' order by id limit 1");
const X = ein(`select t.id from teams t where t.id<>'${tteam}' and (select count(*) from profiles p where p.role='player' and p.team_id=t.id) >= 3 order by t.id limit 1`);
const [pA, pB] = psql(`select id from profiles where role='player' and team_id='${X}' order by id limit 2`).split("\n");
const tdef = ein("select id from rehab_test_defs order by id limit 1");
const tmpl = ein("select id from anamnesis_templates order by id limit 1");
for (const [k, v] of Object.entries({ trainer, physio, phTeam, admin, X, pA, pB, tdef, tmpl })) if (!v) { console.error(`fehlt: ${k}`); process.exit(2); }

const id = (k, j) => `00000000-0000-0000-0000-0001a3${String(k * 100 + j).padStart(6, "0")}`;
const akte = (p, k) => { const I = id(k, 1), i = (j) => id(k, j); return `
insert into injuries(id,player_id,body_code) values ('${I}','${p}','probe');
insert into physio_sessions(id,injury_id,session_date,treatment) values ('${i(2)}','${I}','2001-01-01','Probe');
insert into injury_notes(id,injury_id,author_id,text) values ('${i(3)}','${I}','${physio}','Probe');
insert into injury_phases(id,injury_id,phase,phase_date) values ('${i(4)}','${I}','active','2001-01-01');
insert into pain_reports(id,player_id,injury_id,report_date,pain) values ('${i(5)}','${p}','${I}','2001-01-01',3);
insert into anamnesis_records(id,player_id,template_id,injury_id) values ('${i(6)}','${p}','${tmpl}','${I}');
insert into injury_history(id,player_id,body_code) values ('${i(7)}','${p}','probe');
insert into rehab_test_results(id,injury_id,test_def_id,test_date) values ('${i(8)}','${I}','${tdef}','2001-01-01');
insert into rehab_plan_items(id,injury_id,exercise) values ('${i(9)}','${I}','Probe');
insert into rehab_plan_checks(id,injury_id,player_id,check_date) values ('${i(10)}','${I}','${p}','2001-01-01');
insert into physio_recommendations(id,injury_id,player_id,text) values ('${i(11)}','${I}','${p}','Probe');
insert into injury_todos(id,injury_id,text) values ('${i(12)}','${I}','Probe');
insert into rehab_goals(id,injury_id,title) values ('${i(13)}','${I}','Probe');`; };
const SUBJ = { A: [pA, 0], B: [pB, 1], T: [trainer, 3], ADM: [admin, 4], PH: [physio, 5] };
const name = (x) => { const m = x.match(/^00000000-0000-0000-0000-0001a3(\d{6})$/); if (!m) return "demo"; const k = Math.floor(Number(m[1]) / 100); return Object.entries(SUBJ).find(([, [, kk]]) => kk === k)?.[0] ?? "?"; };

// Jedes Profil als Konto (Name: Rolle_laufende Nummer nach id; die Subjekte
// heissen nach ihrem Kuerzel), dazu anon.
const profile = psql("select id || '|' || role::text from profiles order by role::text, id").split("\n").map((z) => z.split("|"));
const KONTEN = {};
const zaehler = {};
for (const [pid, rolle] of profile) {
  const sub = Object.entries(SUBJ).find(([, [p]]) => p === pid)?.[0];
  zaehler[rolle] = (zaehler[rolle] ?? 0) + 1;
  KONTEN[sub ? `${rolle}_${sub}` : `${rolle}_${zaehler[rolle]}`] = pid;
}
KONTEN.anon = "anon";
const setup = [
  ...Object.values(SUBJ).map(([p, k]) => akte(p, k)),
  `insert into staff_teams(profile_id,team_id) values ('${pB}','${X}') on conflict do nothing;`,
  `insert into staff_teams(profile_id,team_id) values ('${trainer}','${tteam}') on conflict do nothing;`,
  `update profiles set team_id='${phTeam}' where id='${physio}';`,
].join("\n");
const probeFn = `
create function pg_temp.lies(wer text, tab text) returns text language plpgsql as $f$
declare e text;
begin
  begin
    if wer = 'anon' then
      perform set_config('request.jwt.claims', '', true); set local role anon;
    else
      perform set_config('request.jwt.claims', json_build_object('sub', wer, 'role', 'authenticated')::text, true);
      set local role authenticated;
    end if;
    execute format('select coalesce(string_agg(id::text, '','' order by id), '''') from public.%I', tab) into e;
    e := 'ids=' || e;
    raise exception using errcode = 'XX999', message = 'zurueck';
  exception when others then
    if sqlstate <> 'XX999' then e := 'fehler ' || sqlstate; end if;
  end;
  if current_user <> 'postgres' then raise exception 'Rolle nicht zurueckgesetzt'; end if;
  return e;
end $f$;`;
const proben = Object.entries(KONTEN).flatMap(([k, w]) => TAB.map((t) => `('${k}|${t}', pg_temp.lies('${w}', '${t}'))`));
const skript = `begin;
${setup}
${zusatz}
select 'TREAT=' || md5(regexp_replace(btrim(prosrc), '\\s+', ' ', 'g')) from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');
select 'GESAMT=' || json_object_agg(t, n) from (${TAB.map((t) => `select '${t}' t, (select count(*) from public.${t}) n`).join(" union all ")}) x;
${probeFn}
select 'ERG=' || json_object_agg(k, v order by k) from (values ${proben.join(",\n")}) x(k, v);
rollback;`;
const roh = psql(skript);
const teil = (m) => { const z = roh.split("\n").find((l) => l.startsWith(`${m}=`)); if (!z) throw new Error(`ohne ${m}`); return z.slice(m.length + 1); };
const stand = { konten: KONTEN, treat: teil("TREAT"), gesamt: JSON.parse(teil("GESAMT")), erg: JSON.parse(teil("ERG")) };
const ids = (v) => (v.startsWith("ids=") ? (v.length > 4 ? v.slice(4).split(",") : []) : null);
console.log(`can_treat_player md5 ${stand.treat}${zusatzDatei ? ` (mit Zusatz ${zusatzDatei})` : ""}`);
console.log(`Konten: ${Object.keys(KONTEN).length} (alle Profile und anon); Lesemengen: ${Object.keys(stand.erg).length}`);
console.log(`Zeilen je Tabelle (postgres, mit Probezeilen): ${JSON.stringify(stand.gesamt)}`);
const fehler = Object.entries(stand.erg).filter(([k, v]) => !v.startsWith("ids=") && !k.startsWith("anon|"));
const anonFehler = Object.entries(stand.erg).filter(([k, v]) => k.startsWith("anon|") && !v.startsWith("ids="));
console.log(`Lesefehler: authenticated ${fehler.length}${fehler.length ? ` (${fehler.slice(0, 5).map(([k, v]) => `${k}: ${v}`).join("; ")})` : ""}; anon ${anonFehler.length} von ${TAB.length}`);
if (aufnehmen) { writeFileSync(aufnehmen, JSON.stringify(stand)); console.log(`aufgenommen: ${aufnehmen}`); process.exit(0); }
const alt = JSON.parse(readFileSync(vergleichen, "utf8"));
if (JSON.stringify(alt.konten) !== JSON.stringify(stand.konten) || JSON.stringify(alt.gesamt) !== JSON.stringify(stand.gesamt)) {
  console.log("Konten oder Bestand anders als bei der Aufnahme: Vergleich wertlos"); process.exit(2);
}
let abw = 0, unerwartet = 0;
const erwartet = (key, plus, minus, fehlerWechsel) => {
  const [konto, t] = key.split("|");
  const sub = konto.endsWith("_ADM") ? "ADM" : konto.endsWith("_PH") ? "PH" : null;
  return sub && NEUN.includes(t) && plus.length === 0 && !fehlerWechsel && minus.length === 1 && name(minus[0]) === sub;
};
for (const key of Object.keys(stand.erg).sort()) {
  const a = ids(alt.erg[key]) ?? [], b = ids(stand.erg[key]) ?? [];
  const sa = new Set(a), sb = new Set(b);
  const plus = b.filter((x) => !sa.has(x)), minus = a.filter((x) => !sb.has(x));
  const fw = alt.erg[key].startsWith("fehler") !== stand.erg[key].startsWith("fehler");
  if (plus.length || minus.length || fw) {
    abw++;
    const ok = erwartet(key, plus, minus, fw);
    if (!ok) unerwartet++;
    const n = (l) => l.map(name).join(",") || "-";
    console.log(`${ok ? "erwartet" : "ANDERS  "} ${key}: +${plus.length} [${n(plus)}] -${minus.length} [${n(minus)}]`);
  }
}
console.log(`Verglichen: ${Object.keys(stand.erg).length} Lesemengen (${Object.keys(KONTEN).length} Konten x ${TAB.length} Tabellen), ${abw} Abweichungen, davon ${unerwartet} nicht erwartet`);
if (process.argv.includes("--erwartet-0166")) {
  const ok = abw === 18 && unerwartet === 0;
  console.log(ok ? "WIE FESTGELEGT (18 erwartete Abweichungen, keine andere)" : `NICHT WIE FESTGELEGT (erwartet 18, alle erwartet; gemessen ${abw}, ${unerwartet} nicht erwartet)`);
  process.exit(ok ? 0 : 1);
}
