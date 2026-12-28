// Spielt eine Mutante von 0165 live in die lokale Datenbank ein, oder setzt
// die richtige Fassung zurueck. Quelle ist die Migration selbst.
//   node p2-mutante.mjs <0165.sql> M1|…|M7|K2|K5|zurueck
// Durchgang 2: Kopie von mutante.mjs (Durchgang 1, unveraendert), dazu K2 und
// K5 aus critical Runde 1 (evidence/ath-6k8/critical-1/K2.sql, K5.sql).
// „zurueck“ entfernt zusaetzlich die Regeln von K5.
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
const ENTER_0161 = `create or replace function public.can_enter_player(p uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles me
    where me.id = auth.uid()
      and me.role::text in ('trainer', 'athletic_trainer', 'admin')
  ) and public.can_coach_player(p);
$$;`;
const IE_0161 = `create policy injury_events_insert on public.injury_events for insert with check (public.can_enter_player(player_id));
create policy injury_events_update on public.injury_events for update using (public.can_enter_player(player_id)) with check (public.can_enter_player(player_id));
create policy injury_events_delete on public.injury_events for delete using (public.can_enter_player(player_id));`;
const M = {
  M1: ENTER_0161,
  M2: ersetze(enter, "or (me.role::text = 'trainer' and me.team_id is not null and me.team_id = pl.team_id)", "or (me.role::text = 'trainer')"),
  M3: ersetze(meta, "and public.is_athletic_trainer() and", "and (public.is_athletic_trainer() or public.is_strict_admin()) and"),
  M4: ersetze(meta, " and public.can_manage_player(p);", ";"),
  M5: ersetze(enter, "or (me.role::text = 'athletic_trainer' and public.coaches_team(pl.team_id))", "or (me.role::text = 'athletic_trainer')"),
  M6: ersetze(meta, "where pl.id = p and pl.role::text = 'player'", "where pl.id = p"),
  M7: IE_0161,
  // K2 (critical): Physio wieder ueber coaches_team, sonst Rumpf 0165.
  K2: ersetze(enter, "or (me.role::text = 'athletic_trainer' and public.coaches_team(pl.team_id))", "or (me.role::text in ('athletic_trainer', 'physio') and public.coaches_team(pl.team_id))"),
  // K5 (critical), woertlich aus K5.sql.
  K5: `create policy zz_k5_update on public.daily_loads for update using (true) with check (true);
create policy zz_k5_delete on public.daily_loads for delete using (true);`,
  zurueck: [enter, meta,
    "drop policy if exists zz_k5_update on public.daily_loads;",
    "drop policy if exists zz_k5_delete on public.daily_loads;",
    "drop policy if exists injury_events_insert on public.injury_events;",
    "drop policy if exists injury_events_update on public.injury_events;",
    "drop policy if exists injury_events_delete on public.injury_events;"].join("\n"),
};
if (!M[was]) { console.error(`unbekannt: ${was}`); process.exit(2); }
const sql = `begin;\n${M[was]}\nselect 'md5 can_enter_player=' || md5(regexp_replace(btrim(prosrc), '\\s+', ' ', 'g')) from pg_proc where oid = to_regprocedure('public.can_enter_player(uuid)');\nselect 'md5 can_edit_player_meta=' || md5(regexp_replace(btrim(prosrc), '\\s+', ' ', 'g')) from pg_proc where oid = to_regprocedure('public.can_edit_player_meta(uuid)');\nselect 'injury_events Regeln=' || count(*) from pg_policies where schemaname='public' and tablename='injury_events';\nselect 'daily_loads Regeln=' || count(*) || ', zz-Regeln=' || count(*) filter (where policyname like 'zz%') from pg_policies where schemaname='public' and tablename='daily_loads';\ncommit;`;
console.log(`${was}:`);
console.log(execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtXq", "-v", "ON_ERROR_STOP=1"], { input: sql, encoding: "utf8" }).trim());
