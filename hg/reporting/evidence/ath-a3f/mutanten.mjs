// Mutanten fuer angriffe.mjs Abschnitt 11 (ath-a3f), mit der Vorhersage aus
// erwartung-vor-0166.md, Abschnitt 5 (dort VOR dem Lauf festgelegt).
// Schreibt je Mutante eine SQL-Datei, laesst angriffe.mjs mit --mutante laufen
// (eine nach der anderen) und vergleicht die roten Proben Name fuer Name mit
// der Vorhersage. Exit 1, wenn eine Mutante anders ausgeht.
//   scripts/stack-env.sh node mutanten.mjs [M1 M2 …]
import { writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const D = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-a3f/storage/";
const REPO = "/Users/lukaslue/orca/workspaces/athlenergy/ath-a3f";
const treat = (t) => `exists ( select 1 from public.injuries i where i.id = ${t}.injury_id and public.can_treat_player(i.player_id) )`;
const BEH = ["Physio", "Athletiktrainer", "Admin"];
const M = {
  M1: {
    sql: `drop policy injury_history_select on public.injury_history;
create policy injury_history_select on public.injury_history for select using ( public.can_view_player(player_id) and auth.uid() <> player_id and false );`,
    rot: BEH.flatMap((k) => [`${k}: Akte injury_history anlegen mit returning (wie die App)`, `${k}: Akte injury_history loeschen (where id, gezaehlt)`]),
  },
  M2: {
    sql: "grant update on public.injury_notes to authenticated;",
    rot: ["authenticated: DELETE auf den sieben Tabellen", "Athletiktrainer: Akte injury_notes Text aendern", "Admin: Akte injury_notes Text aendern"],
  },
  M3: {
    sql: "grant update (text) on public.injury_notes to authenticated;",
    rot: ["authenticated: DELETE auf den sieben Tabellen", "Athletiktrainer: Akte injury_notes Text aendern", "Admin: Akte injury_notes Text aendern"],
  },
  M4: {
    sql: `drop policy injury_notes_update on public.injury_notes;
create policy injury_notes_update on public.injury_notes for update using ( ${treat("injury_notes")} ) with check ( ${treat("injury_notes")} and read_by = (select auth.uid()) );`,
    rot: ["Physio: Akte injury_notes aendern"],
  },
  M5: {
    sql: `drop policy injury_notes_update on public.injury_notes;
create policy injury_notes_update on public.injury_notes for update
  using ( (public.is_athletic_trainer() or public.is_strict_admin()) and ${treat("injury_notes")} )
  with check ( (public.is_athletic_trainer() or public.is_strict_admin()) and ${treat("injury_notes")} );`,
    rot: ["Athletiktrainer: Akte injury_notes gelesen fuer ein anderes Konto", "Admin: Akte injury_notes gelesen fuer ein anderes Konto"],
  },
  M6a: {
    sql: "create policy injuries_write on public.injuries for all using ( public.can_treat_player(player_id) ) with check ( public.can_treat_player(player_id) );",
    rot: ["Admin als Subjekt einer Akte liest die eigene injuries", "Admin als Subjekt einer Akte liest die eigene rehab_plan_items",
      "Physio mit staff_teams-Zeile der eigenen Mannschaft als Subjekt liest die eigene injuries",
      "Physio mit staff_teams-Zeile der eigenen Mannschaft als Subjekt liest die eigene rehab_plan_items",
      "Physio: Akte injuries anlegen als created_by = Athletiktrainer", "Physio: Akte injuries anlegen mit created_by leer"],
  },
  M6b: {
    sql: `create policy physio_sessions_write on public.physio_sessions for all
  using ( exists ( select 1 from public.injuries i where i.id = injury_id and public.can_treat_player(i.player_id) ) )
  with check ( exists ( select 1 from public.injuries i where i.id = injury_id and public.can_treat_player(i.player_id) ) );`,
    rot: [...BEH.map((k) => `${k}: Akte physio_sessions aendern`), "Physio: Akte physio_sessions anlegen als created_by = Athletiktrainer"],
  },
  M7: {
    sql: `drop policy injuries_insert on public.injuries;
create policy injuries_insert on public.injuries for insert with check ( public.can_treat_player(player_id) );`,
    rot: ["Physio: Akte injuries anlegen als created_by = Athletiktrainer", "Physio: Akte injuries anlegen mit created_by leer"],
  },
  M8: { sql: "grant delete on public.injuries to authenticated;", rot: ["authenticated: DELETE auf den sieben Tabellen"] },
  M9: {
    sql: `drop policy pain_reports_insert on public.pain_reports;
create policy pain_reports_insert on public.pain_reports for insert with check ( player_id = (select auth.uid()) or public.can_treat_player(player_id) );`,
    rot: BEH.map((k) => `${k}: Akte pain_reports anlegen`),
  },
  M10: {
    sql: `drop policy anamnesis_templates_delete on public.anamnesis_templates;
create policy anamnesis_templates_delete on public.anamnesis_templates for delete using ( owner_id = auth.uid() or public.is_strict_admin() );`,
    rot: ["Admin: Standard anamnesis_templates loeschen"],
  },
  M11: { sql: "drop policy pain_reports_update on public.pain_reports;", rot: ["Athlet speichert den eigenen Schmerzbericht (upsert, zweiter am selben Tag)"] },
  M12: {
    sql: `drop policy rehab_plan_checks_insert on public.rehab_plan_checks;
create policy rehab_plan_checks_insert on public.rehab_plan_checks for insert with check ( true );`,
    rot: ["Trainer mit staff_teams-Zeile: Akte rehab_plan_checks anlegen", "Athlet mit staff_teams-Zeile: Akte rehab_plan_checks anlegen",
      ...BEH.map((k) => `${k}: Akte rehab_plan_checks anlegen`)],
  },
  M13: {
    sql: `drop policy anamnesis_records_insert on public.anamnesis_records;
create policy anamnesis_records_insert on public.anamnesis_records for insert with check ( public.can_treat_player(player_id) );`,
    rot: ["Physio: Akte anamnesis_records anlegen als filled_by = Athletiktrainer"],
  },
};
const wahl = process.argv.slice(2).length ? process.argv.slice(2) : Object.keys(M);
let schlecht = 0;
for (const id of wahl) {
  const m = M[id];
  const datei = `${D}mutante-${id}.sql`;
  writeFileSync(datei, `-- Mutante ${id} (ath-a3f): absichtlich falsch, nur in der Transaktion einer Probe.\n${m.sql}\n`);
  const r = spawnSync("node", ["scripts/sicherheit/angriffe.mjs", "--mutante", datei], { cwd: REPO, encoding: "utf8", maxBuffer: 64 << 20 });
  writeFileSync(`${D}mutante-${id}.txt`, r.stdout + r.stderr);
  const rot = r.stdout.split("\n").filter((l) => l.startsWith("!!!"));
  // Jede rote Zeile passt zu genau einer Vorhersage und umgekehrt.
  const treffer = (l, e) => l.replace(/^!!! \S+\s+/, "").startsWith(e);
  const ohne = rot.filter((l) => m.rot.filter((e) => treffer(l, e)).length !== 1);
  const fehlt = m.rot.filter((e) => rot.filter((l) => treffer(l, e)).length !== 1);
  const ok = ohne.length === 0 && fehlt.length === 0 && rot.length === m.rot.length;
  if (!ok) schlecht++;
  console.log(`${id}: vorhergesagt ${m.rot.length}, gemessen ${rot.length} rot, Exit ${r.status} – ${ok ? "WIE VORHERGESAGT" : "ANDERS"}`);
  for (const l of ohne) console.log(`   nicht vorhergesagt: ${l}`);
  for (const e of fehlt) console.log(`   vorhergesagt, nicht (genau einmal) rot: ${e}`);
}
console.log(schlecht ? `${schlecht} Mutante(n) anders als vorhergesagt` : `alle ${wahl.length} Mutanten wie vorhergesagt`);
process.exit(schlecht ? 1 : 0);
