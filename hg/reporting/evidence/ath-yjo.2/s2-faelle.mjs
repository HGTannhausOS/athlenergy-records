// Baut die zurueckgerollten Testfaelle fuer 0164 (storage 2). Jede Datei ist
// EINE Transaktion, die mit rollback endet: Die Zeilen „begin;“ und „commit;“
// der Migration und des Rueckwegs werden entfernt, davor steht ein begin, am
// Ende ein rollback. Schreibt nur in den Scratch-Ordner.
import { readFileSync, writeFileSync } from "node:fs";
const repo = "/Users/lukaslue/orca/workspaces/athlenergy/ath-yjo2";
const aus = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yjo2/storage";
const rumpf = (f) => readFileSync(`${repo}/${f}`, "utf8").split("\n").filter((z) => z !== "begin;" && z !== "commit;").join("\n");
const mig = rumpf("supabase/migrations/0164_akte_nur_behandelnde.sql");
const rw = rumpf("supabase/rueckweg/0164_rueckweg.sql");
// Ein Stueck SQL zwischen Vor- und Selbstpruefung der Migration.
const zwischen = (sql) => {
  const marke = "$pruef$;\n";
  if (mig.split(marke).length !== 2) throw new Error("Marke $pruef$ nicht genau einmal");
  return mig.replace(marke, () => marke + sql + "\n");
};
const stand = `select 'STAND treat=' || md5(regexp_replace(btrim(prosrc), '\\s+', ' ', 'g')) from pg_proc where oid = to_regprocedure('public.can_treat_player(uuid)');`;
const fremd = {
  all: "create policy zz_fremd_all on public.injuries for all to authenticated using (public.can_coach_player(player_id));",
  insert: "create policy zz_fremd_ins on public.rehab_goals for insert to authenticated with check (true);",
  ohne_notiz: "drop policy injury_notes_insert on public.injury_notes;",
};
const faelle = {
  // Stand 0164
  "a-0164-zweiter-lauf": [mig],
  "b-0164-fremd-all": [fremd.all, mig],
  "c-0164-fremd-insert": [fremd.insert, mig],
  "d-0164-ohne-notizregel": [fremd.ohne_notiz, mig],
  "e-0164-selbstpruefung-fremd": [zwischen(fremd.insert)],
  // Stand nach dem Rueckweg
  "f-rueckweg-dann-0164": [rw, stand, mig],
  "g-rueckweg-fremd-all-0164": [rw, stand, fremd.all, mig],
  "h-rueckweg-ohne-notizregel-0164": [rw, stand, fremd.ohne_notiz, mig],
  "i-rueckweg-selbstpruefung-fremd": [rw, stand, zwischen(fremd.all)],
  // Rueckweg mit fremder Schreibregel: laeuft er durch (er braucht die Pruefung nicht)?
  "j-rueckweg-mit-fremder-regel": [fremd.all, rw, stand],
};
for (const [name, teile] of Object.entries(faelle)) {
  const sql = ["\\set ON_ERROR_STOP 1", "begin;", stand, ...teile, stand, "rollback;", ""].join("\n");
  writeFileSync(`${aus}/s2-fall-${name}.sql`, sql);
}
console.log(`${Object.keys(faelle).length} Faelle geschrieben`);
