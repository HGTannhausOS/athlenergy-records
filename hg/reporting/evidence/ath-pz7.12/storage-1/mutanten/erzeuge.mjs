// Erzeugt die Mutanten aus der Migration selbst: jede Ersetzung muss genau
// einmal treffen, sonst bricht das Skript ab (eine Mutante, die nichts
// aendert, waere eine heile Fassung unter falschem Namen).
import { readFileSync, writeFileSync } from "node:fs";
const hier = import.meta.dirname;
const mig = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-pz7-12-gruppen/supabase/migrations/0175_gruppen_tage_setzen.sql", "utf8");
const a = mig.indexOf("create or replace function public.gruppen_tage_setzen(");
const e = mig.indexOf("\n$$;\n", a) + 5;
const fn = mig.slice(a, e);
const genau = (s, alt, neu) => {
  const n = s.split(alt).length - 1;
  if (n !== 1) throw new Error(`${alt.slice(0, 60)}: ${n} Treffer`);
  return s.replace(alt, neu);
};
const sperre = "  perform pg_advisory_xact_lock(175, hashtext(p_team::text));\n";
const abgleichMitglieder = fn.slice(fn.indexOf("     or exists (\n       (select gm.group_id"), fn.indexOf("     ) then\n    select coalesce"));
const schreiben = fn.slice(fn.indexOf("  -- f) Schreiben."), fn.indexOf("  select coalesce(jsonb_agg(jsonb_build_object(", fn.indexOf("  -- f) Schreiben.")));
const block = (text) => text.split(/;\n\n/).map((st) => st.trim().replace(/^-- [^\n]*\n/, "").trim()).filter(Boolean)
  .map((st) => `  begin\n  ${st};\n  exception when others then null;\n  end;\n`).join("\n");
const m = {
  "M1-ohne-rechte": genau(fn, "if p_team is null or not public.can_plan_team(p_team) then", "if p_team is null then"),
  "M2-ohne-sperre": genau(fn, sperre, ""),
  "M3-sperre-spaet": genau(genau(fn, sperre, ""), "  -- e) Pruefungen gegen die Datenbank.\n", `  -- e) Pruefungen gegen die Datenbank.\n${sperre}`),
  "M4-abgleich-ohne-mitglieder": genau(fn, abgleichMitglieder, "     or (false\n"),
  "M5-abgleich-ohne-zeit-dauer": fn.replaceAll("g2.id, g2.name, g2.time, g2.duration_min, g2.weekday\n", "g2.id, g2.name, g2.weekday\n").replaceAll("b.id, b.name, b.time, b.duration_min, b.weekday\n", "b.id, b.name, b.weekday\n"),
  "M6-schreiben-schluckt": genau(fn, schreiben, `  -- f) Schreiben, jede Anweisung schluckt ihren Fehler (Mutante).\n${block(schreiben)}\n`),
  "M7-ohne-gruppe-fremd": genau(fn, "             where g2.team_id <> p_team) then", "             where false) then"),
  "M8-kader-mit-inaktiven": genau(fn, "and p.role::text = 'player' and p.active\n", "and p.role::text = 'player'\n"),
  "M10-ohne-anderer-tag": genau(fn, "             where g2.weekday is distinct from s.weekday) then", "             where false) then"),
  "M11-ohne-spieler-fremd": genau(fn, "             where not ((x.value #>> '{}')::uuid = any (v_kader))\n               and not exists", "             where false\n               and not exists"),
};
if (m["M5-abgleich-ohne-zeit-dauer"].split("g2.id, g2.name, g2.weekday\n").length - 1 !== 2) throw new Error("M5 trifft nicht beide Seiten");
for (const [name, text] of Object.entries(m)) {
  if (text === fn) throw new Error(`${name}: unveraendert`);
  writeFileSync(`${hier}/${name}.sql`, `${text}\n`);
}
writeFileSync(`${hier}/M9-gm-write-wie-0158.sql`, `alter policy gm_write on public.group_members
  with check (exists (select 1 from public.training_groups g
                      where g.id = group_members.group_id and public.can_plan_team(g.team_id)));\n`);
console.log(Object.keys(m).concat("M9-gm-write-wie-0158").join("\n"));
