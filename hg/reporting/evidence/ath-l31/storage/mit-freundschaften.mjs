// Migration 0170 mit Setup davor und Zaehlabfrage danach, alles in EINER
// Transaktion, zurueckgerollt. Aufruf: node mit-freundschaften.mjs <migration.sql> <setup.sql>
import { readFileSync } from "node:fs";
import { execFileSync, spawnSync } from "node:child_process";
const [mig, setup] = process.argv.slice(2);
const m = readFileSync(mig, "utf8");
const zaehl = m.slice(m.indexOf("--   with h as"), m.indexOf("--   from f;") + "--   from f;".length)
  .split("\n").map((z) => z.replace(/^--   /, "")).join("\n");
const rumpf = m.replace(/^begin;$/m, "").replace(/^commit;$/m, "");
const sql = `begin;
${readFileSync(setup, "utf8")}
${rumpf}
\\echo Zaehlabfrage:
${zaehl.replace(/;\s*$/, "")};
\\echo Gegenrechnung mit konto_gesperrt (bestaetigt, gesperrt):
select count(*) filter (where status = 'accepted' and (public.konto_gesperrt(requester_id) or public.konto_gesperrt(addressee_id))) from public.friendships;
rollback;
`;
try {
  const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-qAX", "-v", "ON_ERROR_STOP=1"], { input: sql }); process.stdout.write(String(r.stdout)); process.stdout.write(String(r.stderr)); if (r.status) process.exit(1);
} catch (e) {
  process.stdout.write(String(e.stdout ?? ""));
  process.stdout.write(String(e.stderr ?? ""));
  process.exit(1);
}
