// Lesemengen der dreizehn Akte-Tabellen je Konto (ath-yjo.2, Plan Storage 3,
// Lesevergleich). Gegen die LOKALE Datenbank ueber docker exec, ohne
// Zugangsdaten; eine Transaktion, zurueckgerollt; jede Leseprobe als echter
// Nutzer (authenticated/anon, RLS aktiv) in einer Untertransaktion.
// Probezeilen in der Transaktion: je eine volle Akte (13 Tabellen) fuer
//   A  einen gewoehnlichen Athleten der Mannschaft X,
//   B  einen Athleten der Mannschaft X MIT staff_teams-Zeile fuer X,
//   T  den Demo-Trainer, MIT staff_teams-Zeile fuer seine eigene Mannschaft.
// (rehab_plan_checks, injury_todos, rehab_goals haben keine Demo-Daten.)
//   node akte-lesen.mjs --aufnehmen <datei.json> [--zusatz <datei.sql>]
//   node akte-lesen.mjs --vergleichen <datei.json> [--zusatz <datei.sql>]
// Beim Vergleich: jede Abweichung je Konto und Tabelle, mit Zuordnung der IDs
// zu den Probezeilen (A/B/T) oder „demo“.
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
  "rehab_test_results", "rehab_plan_items", "rehab_plan_checks", "physio_recommendations", "injury_todos", "rehab_goals"];
const trainer = ein("select id from profiles where role='trainer' and team_id is not null order by id limit 1");
const tteam = ein(`select team_id from profiles where id='${trainer}'`);
const physio = ein("select id from profiles where role='physio' order by id limit 1");
const at = ein("select id from profiles where role='athletic_trainer' order by id limit 1");
const admin = ein("select id from profiles where role='admin' order by id limit 1");
const X = ein(`select t.id from teams t where t.id<>'${tteam}' and (select count(*) from profiles p where p.role='player' and p.team_id=t.id) >= 3 order by t.id limit 1`);
const [pA, pB, pC] = psql(`select id from profiles where role='player' and team_id='${X}' order by id limit 3`).split("\n");
const fremd = ein(`select id from profiles where role='player' and team_id='${tteam}' order by id limit 1`);
const tdef = ein("select id from rehab_test_defs order by id limit 1");
const tmpl = ein("select id from anamnesis_templates order by id limit 1");
for (const [k, v] of Object.entries({ trainer, physio, at, admin, X, pA, pB, pC, fremd, tdef, tmpl })) if (!v) { console.error(`fehlt: ${k}`); process.exit(2); }

const id = (k, j) => `00000000-0000-0000-0000-00016e${String(k * 100 + j).padStart(6, "0")}`;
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
const SUBJ = { A: [pA, 0], B: [pB, 1], T: [trainer, 3] };
const name = (x) => { const m = x.match(/^00000000-0000-0000-0000-00016e(\d{6})$/); if (!m) return "demo"; const k = Math.floor(Number(m[1]) / 100); return Object.entries(SUBJ).find(([, [, kk]]) => kk === k)?.[0] ?? "?"; };

const KONTEN = { admin, trainer, physio, athletiktrainer: at, athlet_A: pA, athlet_B_staff: pB, athlet_C: pC, athlet_fremd: fremd, anon: "anon" };
const setup = [
  ...Object.values(SUBJ).map(([p, k]) => akte(p, k)),
  `insert into staff_teams(profile_id,team_id) values ('${pB}','${X}') on conflict do nothing;`,
  `insert into staff_teams(profile_id,team_id) values ('${trainer}','${tteam}') on conflict do nothing;`,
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
console.log(`Zeilen je Tabelle (postgres, mit Probezeilen): ${JSON.stringify(stand.gesamt)}`);
console.log(`Sichtbar je Konto (Summe ueber 13 Tabellen; davon Probezeilen A/B/T):`);
for (const k of Object.keys(KONTEN)) {
  let s = 0; const p = { A: 0, B: 0, T: 0 };
  for (const t of TAB) { const l = ids(stand.erg[`${k}|${t}`]) ?? []; s += l.length; for (const x of l) { const nn = name(x); if (nn in p) p[nn]++; } }
  console.log(`  ${k.padEnd(16)} ${String(s).padStart(5)}  A=${p.A} B=${p.B} T=${p.T}`);
}
const fehler = Object.entries(stand.erg).filter(([, v]) => !v.startsWith("ids="));
if (fehler.length) console.log(`Fehler beim Lesen: ${fehler.map(([k, v]) => `${k}: ${v}`).join("; ")}`);
if (aufnehmen) { writeFileSync(aufnehmen, JSON.stringify(stand)); console.log(`aufgenommen: ${aufnehmen}`); process.exit(0); }
const alt = JSON.parse(readFileSync(vergleichen, "utf8"));
if (JSON.stringify(alt.konten) !== JSON.stringify(stand.konten) || JSON.stringify(alt.gesamt) !== JSON.stringify(stand.gesamt)) {
  console.log("Konten oder Bestand anders als bei der Aufnahme: Vergleich wertlos"); process.exit(2);
}
let abw = 0;
for (const key of Object.keys(stand.erg).sort()) {
  const a = ids(alt.erg[key]) ?? [], b = ids(stand.erg[key]) ?? [];
  const sa = new Set(a), sb = new Set(b);
  const plus = b.filter((x) => !sa.has(x)), minus = a.filter((x) => !sb.has(x));
  if (plus.length || minus.length || alt.erg[key].startsWith("fehler") !== stand.erg[key].startsWith("fehler")) {
    abw++;
    const n = (l) => l.map(name).join(",") || "-";
    console.log(`ANDERS ${key}: +${plus.length} [${n(plus)}] -${minus.length} [${n(minus)}]`);
  }
}
console.log(`Verglichen: ${Object.keys(stand.erg).length} Lesemengen (${Object.keys(KONTEN).length} Konten x ${TAB.length} Tabellen), ${abw} Abweichungen`);
