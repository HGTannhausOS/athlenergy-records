// md5 der Rumpfe aus einer Migrationsdatei, wie Postgres sie speichert
// (zurueckgerollt). Aufruf: node rumpf-md5.mjs <migration.sql>
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const s = readFileSync(process.argv[2], "utf8");
const teil = (von, bis) => s.slice(s.indexOf(von), s.indexOf(bis, s.indexOf(von)));
const defs = [
  teil("create or replace function public.konto_gesperrt(", "comment on function public.konto_gesperrt"),
  teil("create or replace function public.are_friends(", "comment on function public.are_friends"),
].join("\n");
const sql = `begin;\n${defs}\nselect proname || ' ' || md5(regexp_replace(btrim(prosrc), '\\s+', ' ', 'g')) from pg_proc where oid in (to_regprocedure('public.konto_gesperrt(uuid)'), to_regprocedure('public.are_friends(uuid, uuid)')) order by 1;\nrollback;\n`;
process.stdout.write(execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-qAtX", "-v", "ON_ERROR_STOP=1"], { input: sql }).toString());
