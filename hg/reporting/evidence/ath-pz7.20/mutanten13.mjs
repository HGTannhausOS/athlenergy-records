// Schreibt die Mutanten M1-M21 fuer angriffe.mjs --mutante13 in den Scratch.
// Jede laeuft als postgres in der Transaktion der Probe und wird mit ihr
// zurueckgerollt. Die Funktions-Mutanten von 0163 entstehen aus der Datei selbst.
import { readFileSync, writeFileSync } from "node:fs";
const S = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/storage";
const m163 = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-pz720/supabase/migrations/0163_block_zeigt_beginn.sql", "utf8");
const a = m163.indexOf("create function public.block_week_cells(");
const b = m163.indexOf("$$;", a) + 3;
const fn = m163.slice(a, b).replace("create function", "create or replace function");
const ein = (t, alt, neu) => { if (t.split(alt).length !== 2) throw new Error("Anker: " + alt); return t.replace(alt, neu); };
const EXISTS = (warm) => `exists (select 1 from public.training_exercises e join public.training_days d on d.id = e.day_id join public.training_plans p on p.id = d.plan_id where e.id = training_starts.training_exercise_id${warm ? " and not e.is_warmup" : ""} and p.player_id = (select auth.uid()))`;
const UID = "player_id = (select auth.uid())";
const pol = (name, cmd, teil) => `drop policy training_starts_${name} on public.training_starts; create policy training_starts_${name} on public.training_starts for ${cmd} to authenticated ${teil};\n`;
const tag = (koerper) => `create or replace function public.training_starts_tag() returns trigger language plpgsql set search_path = public as $f$ begin ${koerper} return new; end; $f$;\n`;
const BERLIN = "(now() at time zone 'Europe/Berlin')::date";
const M = {
  M1: pol("select", "select", `using (${UID} or player_id in (select public.lesbare_spieler()))`),
  M2: pol("insert", "insert", `with check (${UID} and ${EXISTS(false)})`),
  M3: pol("insert", "insert", `with check (${UID})`),
  M4: pol("update", "update", `using (${UID} and ${EXISTS(true)}) with check (${UID})`),
  M5: pol("update", "update", `using (${UID}) with check (${UID} and ${EXISTS(true)})`),
  M6: pol("delete", "delete", `using (${UID} or public.can_manage_player(player_id))`),
  M7: tag(`new.gemeldet_am := coalesce(new.gemeldet_am, ${BERLIN});`),
  M8: tag("new.gemeldet_am := current_date;"),
  M9: ein(fn, `st.gemeldet_am = (now() at time zone 'Europe/Berlin')::date`, "st.gemeldet_am = current_date") + "\n",
  M10: ein(fn, "security invoker", "security definer") + "\n",
  M11: ein(fn, `\n                and st.gemeldet_am = (now() at time zone 'Europe/Berlin')::date`, "") + "\n",
  M12: ein(fn, "      or exists (select 1 from public.training_sessions s", "      or exists (select 1 from public.training_starts st2 where st2.training_exercise_id = e.id)\n      or exists (select 1 from public.training_sessions s") + "\n",
  M13: "grant select on public.training_starts to anon; create policy zz_anon on public.training_starts for select to anon using (true);\n",
  M14: "grant truncate on public.training_starts to authenticated;\n",
  M15: "revoke all on public.training_starts from service_role;\n",
  M16: pol("insert", "insert", "with check (false)"),
  M17: pol("delete", "delete", "using (false)"),
  M18: pol("update", "update", `using (${UID} and ${EXISTS(true)}) with check (false)`),
  M19: pol("select", "select", `using (${UID})`),
  M20: "drop trigger training_starts_tag on public.training_starts; create trigger training_starts_tag before insert on public.training_starts for each row execute function public.training_starts_tag();\n",
  M21: pol("insert", "insert", `with check (${UID})`) + pol("update", "update", `using (true) with check (${UID})`),
};
for (const [k, v] of Object.entries(M)) writeFileSync(`${S}/mut13-${k}.sql`, v);
console.log(`${Object.keys(M).length} Mutanten geschrieben`);
