// F2 (critical ath-cs5): Ein erneutes 0151 nach 0158 setzt
// setze_tageswerte_einrichtung auf coaches_team zurueck. Die neue Zeile 0158
// aus Schritt 1 (docs/grosses-update.md) muss das als false zeigen, ein
// erneutes 0158 muss es beheben. Alles in EINER Transaktion, am Ende rollback.
//   node f2-beleg.mjs <0151.sql> <0158.sql> <grosses-update.md>
import { readFileSync } from "node:fs";
import { spawnSync, execFileSync } from "node:child_process";

const [m0151, m0158, fahrplan] = process.argv.slice(2);
const ohneTransaktion = (s) => {
  const a = s.indexOf("\nbegin;\n"), e = s.lastIndexOf("\ncommit;");
  if (a < 0 && e < 0) return s; // 0151 hat kein begin/commit
  if (a < 0 || e < 0) throw new Error("begin/commit nur halb gefunden");
  return s.slice(0, a) + "\n" + s.slice(a + 8, e) + "\n";
};
// Zeile 0158 woertlich aus dem Fahrplan (Schritt 1), nicht abgeschrieben.
const zeile = readFileSync(fahrplan, "utf8").split("\n").find((z) => z.trimStart().startsWith("('0158',"));
if (!zeile) throw new Error("Zeile 0158 in Schritt 1 nicht gefunden");
const ausdruck = zeile.trim().replace(/^\('0158',\s*/, "").replace(/\)$/, "");
const abfrage = (marke) => `select '${marke} schritt1_0158=' || (${ausdruck})::text
  || ' setze_fragt_can_plan_team=' || coalesce((select (position('can_plan_team' in prosrc) > 0)::text from pg_proc where oid = to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)')), 'fehlt');`;

const sql = [
  "begin;",
  abfrage("A vorher"),
  "-- 0151 erneut",
  ohneTransaktion(readFileSync(m0151, "utf8")),
  abfrage("B nach erneutem 0151"),
  "-- 0158 erneut",
  ohneTransaktion(readFileSync(m0158, "utf8")),
  abfrage("C nach erneutem 0158"),
  "rollback;",
].join("\n");
console.log(`Zeile 0158 aus dem Fahrplan: ${zeile.trim()}`);
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-v", "ON_ERROR_STOP=1", "-f", "-"],
  { input: sql, encoding: "utf8" });
console.log(`exit ${r.status}`);
for (const z of r.stdout.split("\n")) if (/schritt1_0158=/.test(z)) console.log("  " + z);
for (const z of r.stderr.split("\n")) if (/ERROR|NOTICE:  0158/.test(z)) console.log("  " + z.replace(/^psql:<stdin>:\d+: /, ""));
const nachher = execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t"],
  { input: `select (${ausdruck})::text;`, encoding: "utf8" }).trim();
console.log(`Datenbank danach (zurueckgerollt), Zeile 0158: ${nachher}`);
