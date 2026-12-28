// Rechnet den md5 der Funktionsrumpfe einer SQL-Datei so, wie die
// Selbstpruefung ihn in pg_proc rechnet: md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')).
// Der Rumpf ist der Text zwischen `as $$` und `$$;` nach `create or replace function public.<name>(`.
//   node rumpf-md5.mjs <datei.sql>
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const s = readFileSync(process.argv[2], "utf8");
const re = /create or replace function public\.(\w+)\s*\([\s\S]*?\bas \$\$([\s\S]*?)\$\$;/g;
let m;
while ((m = re.exec(s)) !== null) {
  const sql = `select md5(regexp_replace(btrim($rumpf$${m[2]}$rumpf$), '\\s+', ' ', 'g'));`;
  const out = execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q"], { input: sql, encoding: "utf8" }).trim();
  console.log(`${m[1]} ${out}`);
}
