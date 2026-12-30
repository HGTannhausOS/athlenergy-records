// SQL gegen den lokalen Stack, ohne die Verbindung zu drucken: Die Angaben
// kommen aus scripts/sicherheit/angriffe.mjs (dieselbe Quelle wie die Proben)
// und gehen nur in die env von psql. Aufruf: node q.mjs <sql-datei> | -e "<sql>"
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
const quelle = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-pz7-12-gruppen/scripts/sicherheit/angriffe.mjs", "utf8");
const url = new URL(quelle.match(/new URL\("([^"]+)"\)/)[1]);
if (!["127.0.0.1", "localhost"].includes(url.hostname)) { console.error("nicht lokal"); process.exit(2); }
const env = {
  ...Object.fromEntries(Object.entries(process.env).filter(([k]) => !k.startsWith("PG"))),
  PGHOST: url.hostname, PGPORT: url.port, PGUSER: decodeURIComponent(url.username),
  PGPASSWORD: decodeURIComponent(url.password), PGDATABASE: url.pathname.slice(1),
};
const a = process.argv.slice(2);
const sql = a[0] === "-e" ? a[1] : readFileSync(a[0], "utf8");
try {
  process.stdout.write(execFileSync("psql", ["-X", "-v", "ON_ERROR_STOP=1", ...(a.includes("--at") ? ["-At"] : [])], { input: sql, env, stdio: ["pipe", "pipe", "pipe"] }).toString());
} catch (e) {
  process.stdout.write(String(e.stdout ?? ""));
  process.stderr.write(String(e.stderr ?? ""));
  process.exit(1);
}
