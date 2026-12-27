// Liest die SQL-Bloecke des Abschnitts „ath-3uw“ WOERTLICH aus
// docs/grosses-update.md (Marker <!-- abfrage: … -->) und laesst sie in EINER
// Transaktion gegen die lokale Datenbank laufen; am Ende rollback.
// Reihenfolge wie im Fahrplan: A, B, C (= A), B noch einmal, Rueckweg, A.
// Aufruf: node 05-fahrplan-bloecke.mjs <pfad zu docs/grosses-update.md>
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";

const text = readFileSync(process.argv[2], "utf8");
function block(name) {
  const marke = `<!-- abfrage: ${name} -->`;
  const i = text.indexOf(marke);
  if (i < 0 || text.indexOf(marke, i + 1) >= 0) throw new Error(`Marker ${name}: nicht genau einmal`);
  const m = text.slice(i + marke.length).match(/^\s*```sql\n([\s\S]*?)\n```/);
  if (!m) throw new Error(`Marker ${name}: kein sql-Block direkt danach`);
  if (/<[a-z-]+>|'<|\$\{/.test(m[1])) throw new Error(`Marker ${name}: Platzhalter im Block`);
  return m[1].trim();
}
const A = block("ath-3uw-a"), B = block("ath-3uw-b"), R = block("ath-3uw-rueckweg");
const zuSql = (s) => (s.endsWith(";") ? s : s + ";");
const skript = [
  "\\pset pager off",
  "\\set ON_ERROR_STOP 1",
  "\\echo '--- vor der Transaktion: A ---'", zuSql(A),
  "begin;",
  "\\echo '--- B (Befehl) ---'", zuSql(B),
  "\\echo '--- C (= A) ---'", zuSql(A),
  "\\echo '--- B noch einmal ---'", zuSql(B),
  "\\echo '--- Rueckweg ---'", zuSql(R),
  "\\echo '--- A nach dem Rueckweg ---'", zuSql(A),
  "rollback;",
  "\\echo '--- nach dem rollback: A ---'", zuSql(A),
].join("\n");
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-f", "/dev/stdin"],
  { input: skript, encoding: "utf8" });
process.stdout.write(r.stdout);
process.stderr.write(r.stderr);
process.exit(r.status ?? 1);
