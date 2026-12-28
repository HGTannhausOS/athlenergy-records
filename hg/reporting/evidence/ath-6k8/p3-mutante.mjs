// Spielt eine Mutante von 0165 live in die lokale Datenbank ein, oder setzt
// die richtige Fassung zurueck. Quelle ist die Migration selbst.
//   node p3-mutante.mjs <0165.sql> M5|K2|K5|K6|K6c|zurueck
// Durchgang 3: Kopie von p2-mutante.mjs (Durchgang 2) mit M5, K2, K5 woertlich
// von dort, dazu K6 aus critical Runde 2 (evidence/ath-6k8/K6.sql, woertlich)
// und K6c, dieselbe Form auf cmj_tests. „zurueck“ entfernt zusaetzlich die
// Regeln von K5, K6 und K6c.
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const [datei, was] = process.argv.slice(2);
const s = readFileSync(datei, "utf8");
const anlage = (name) => {
  const a = s.indexOf(`create or replace function public.${name}(`);
  const e = s.indexOf("$$;", a);
  if (a < 0 || e < 0) throw new Error(`${name} nicht gefunden`);
  return s.slice(a, e + 3);
};
const enter = anlage("can_enter_player"), meta = anlage("can_edit_player_meta");
const ersetze = (text, alt, neu) => {
  if (text.split(alt).length !== 2) throw new Error(`Mutante: Stelle nicht genau einmal: ${alt}`);
  return text.replace(alt, neu);
};
const M = {
  M5: ersetze(enter, "or (me.role::text = 'athletic_trainer' and public.coaches_team(pl.team_id))", "or (me.role::text = 'athletic_trainer')"),
  // K2 (critical): Physio wieder ueber coaches_team, sonst Rumpf 0165.
  K2: ersetze(enter, "or (me.role::text = 'athletic_trainer' and public.coaches_team(pl.team_id))", "or (me.role::text in ('athletic_trainer', 'physio') and public.coaches_team(pl.team_id))"),
  // K5 (critical), woertlich aus K5.sql.
  K5: `create policy zz_k5_update on public.daily_loads for update using (true) with check (true);
create policy zz_k5_delete on public.daily_loads for delete using (true);`,
  // K6 (critical Runde 2), woertlich aus K6.sql.
  K6: "create policy zz_k6_update on public.daily_loads for update using (true) with check (public.can_view_player(player_id));",
  // K6c: dieselbe Form auf cmj_tests (gleiche Regeln wie daily_loads).
  K6c: "create policy zz_k6c_update on public.cmj_tests for update using (true) with check (public.can_view_player(player_id));",
  zurueck: [enter, meta,
    "drop policy if exists zz_k5_update on public.daily_loads;",
    "drop policy if exists zz_k5_delete on public.daily_loads;",
    "drop policy if exists zz_k6_update on public.daily_loads;",
    "drop policy if exists zz_k6c_update on public.cmj_tests;"].join("\n"),
};
if (!M[was]) { console.error(`unbekannt: ${was}`); process.exit(2); }
const sql = `begin;\n${M[was]}\nselect 'md5 can_enter_player=' || md5(regexp_replace(btrim(prosrc), '\\s+', ' ', 'g')) from pg_proc where oid = to_regprocedure('public.can_enter_player(uuid)');\nselect 'md5 can_edit_player_meta=' || md5(regexp_replace(btrim(prosrc), '\\s+', ' ', 'g')) from pg_proc where oid = to_regprocedure('public.can_edit_player_meta(uuid)');\nselect 'zz-Regeln=' || count(*) || ' (' || coalesce(string_agg(tablename || '.' || policyname, ', ' order by policyname), '') || ')' from pg_policies where schemaname='public' and policyname like 'zz%';\ncommit;`;
console.log(`${was}:`);
console.log(execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtXq", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8" }).trim());
