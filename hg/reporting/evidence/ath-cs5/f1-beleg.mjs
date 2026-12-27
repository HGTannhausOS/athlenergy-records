// F1 (critical ath-cs5): 0158 auf einem Stand, in dem service_role KEIN
// EXECUTE auf setze_tageswerte_einrichtung hat (wie moeglicherweise die echte
// Datenbank nach 0151). Alles in EINER Transaktion, am Ende rollback.
//   node f1-beleg.mjs <0158.sql> [<0158-alt.sql>]
// Erwartet: neue Fassung laeuft durch, Rechteliste vorher = nachher;
// alte Fassung (Gegenprobe) bricht mit „Erst 0155“ ab.
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";

const ohneTransaktion = (s) => {
  const a = s.indexOf("\nbegin;\n"), e = s.lastIndexOf("\ncommit;");
  if (a < 0 && e < 0) return s; // 0151 hat kein begin/commit
  if (a < 0 || e < 0) throw new Error("begin/commit nur halb gefunden");
  return s.slice(0, a) + "\n" + s.slice(a + 8, e) + "\n";
};
const rechte = `
  select 'f ' || p.oid::regprocedure::text || ' ' || coalesce(p.proacl::text, 'standard') as z
  from pg_proc p where p.pronamespace = 'public'::regnamespace
  union all
  select 'r ' || c.relname || ' ' || coalesce(c.relacl::text, 'standard')
  from pg_class c where c.relnamespace = 'public'::regnamespace
  union all
  select 'd ' || d.defaclrole::regrole::text || ' ' || d.defaclnamespace::text || ' ' || d.defaclobjtype::text || ' ' || d.defaclacl::text
  from pg_default_acl d`;

function lauf(datei, name) {
  const dateien = datei.split(",");
  const sql = [
    "begin;",
    "revoke execute on function public.setze_tageswerte_einrichtung(uuid, boolean, boolean) from service_role;",
    "select 'VOR setze=' || proacl::text from pg_proc where oid = to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)');",
    `create temp table rechte_vor as ${rechte};`,
    ...dateien.map((d) => ohneTransaktion(readFileSync(d, "utf8"))),
    "select 'NACH setze=' || proacl::text from pg_proc where oid = to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)');",
    `select 'RECHTE vorher=' || (select count(*) from rechte_vor) || ' nur_vorher=' || (select count(*) from (select z from rechte_vor except (${rechte})) x)
       || ' nur_nachher=' || (select count(*) from ((${rechte}) except select z from rechte_vor) y);`,
    `select 'NEU ' || z from ((${rechte}) except select z from rechte_vor) y;`,
    `select 'WEG ' || z from (select z from rechte_vor except (${rechte})) x;`,
    "rollback;",
  ].join("\n");
  let out = "", err = "", code = 0;
  try {
    out = execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-v", "ON_ERROR_STOP=1", "-f", "-"],
      { input: sql, encoding: "utf8", stdio: ["pipe", "pipe", "pipe"] });
  } catch (e) { code = e.status; out = String(e.stdout); err = String(e.stderr); }
  console.log(`== ${name} (exit ${code})`);
  for (const z of out.split("\n")) if (/^(VOR|NACH|RECHTE|NEU|WEG) /.test(z) || /^(VOR|NACH) setze=/.test(z)) console.log("  " + z);
  for (const z of err.split("\n")) if (/ERROR|NOTICE:  0158/.test(z)) console.log("  " + z.replace(/^psql:<stdin>:\d+: /, ""));
}
// Mehrere Dateien mit Komma: nacheinander in derselben Transaktion.
for (const a of process.argv.slice(2)) lauf(a, a.split(",").map((d) => d.split("/").pop()).join(" -> "));
const nachher = execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t"],
  { input: "select proacl::text from pg_proc where oid = to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)');", encoding: "utf8" }).trim();
console.log(`== Datenbank nach beiden Laeufen (zurueckgerollt): setze=${nachher}`);
