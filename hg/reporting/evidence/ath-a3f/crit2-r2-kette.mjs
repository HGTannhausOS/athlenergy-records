// critical ath-a3f Runde 2: Kette Rueckweg, Rueckweg, 0166, 0166 in EINER Transaktion, zurueckgerollt.
// Vorhersage: nach Rueckweg 17 Schreibregeln, S1 0166 f; zweiter Rueckweg laeuft und aendert nichts (17, f);
// 0166 meldet "vorher 15"-Zweig, danach 33 und t; zweites 0166 "nachher 15", 33, t;
// Katalog am Ende Zeile fuer Zeile gleich katalog-vorher.txt (Daten-Zeilen n| ausgenommen).
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
const [repo, d] = process.argv.slice(2);
const ohneTx = (p) => {
  const z = readFileSync(join(repo, p), "utf8").split("\n");
  const b = z.findIndex((l) => l.trim() === "begin;");
  let c = -1;
  for (let i = z.length - 1; i >= 0; i--) if (z[i].trim() === "commit;") { c = i; break; }
  if (b < 0 || c < 0) throw new Error(`${p}: begin/commit nicht gefunden`);
  z[b] = "savepoint s_datei;"; z[c] = "release savepoint s_datei;";
  // set local bleibt bis zum Ende der aeusseren Transaktion; danach wieder zuruecksetzen
  return z.join("\n") + "\nset local search_path to default;\nset local lock_timeout to default;\n";
};
const s1 = readFileSync(join(d, "q-schritt-1.sql"), "utf8").trim().replace(/;\s*$/, "");
const zaehle = (name) => `select '${name}|' || (select count(*) from pg_policies where schemaname='public' and cmd <> 'SELECT' and tablename in ('anamnesis_records','anamnesis_templates','injuries','injury_history','injury_notes','injury_phases','injury_todos','pain_reports','physio_recommendations','physio_sessions','rehab_goals','rehab_plan_checks','rehab_plan_items','rehab_test_defs','rehab_test_results')) || '|' || (select da::text from (${s1}) z where z.migration = '0166');`;
const kat = readFileSync(join(d, "r2-katalog.sql"), "utf8");
const R = ohneTx("supabase/rueckweg/0166_rueckweg.sql");
const M = ohneTx("supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql");
const sql = ["\\set ON_ERROR_STOP 1", "begin;", zaehle("start"),
  R, zaehle("rueckweg1"), R, zaehle("rueckweg2"), M, zaehle("0166-1"), M, zaehle("0166-2"),
  kat, "rollback;"].join("\n");
writeFileSync(join(d, "r2-kette.sql"), sql);
console.log("geschrieben", sql.length);
