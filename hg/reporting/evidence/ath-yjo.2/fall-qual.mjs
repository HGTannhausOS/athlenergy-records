// Fall qual: injury_notes_insert gleichen Namens und Befehls, aber mit offener Bedingung
// (ausserhalb des Repos geaendert). Fall fremd (Gegenprobe): fremde DELETE-Regel.
// Laeuft 0164 (zweiter Lauf) durch? Alles in einer Transaktion mit rollback.
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const root = "/Users/lukaslue/orca/workspaces/athlenergy/ath-yjo2-crit2";
const lines = readFileSync(`${root}/supabase/migrations/0164_akte_nur_behandelnde.sql`, "utf8").split("\n");
if (lines[225] !== "begin;" || lines[477] !== "commit;") { console.error("begin/commit nicht an Zeile 226/478"); process.exit(2); }
const body = lines.filter((l, i) => i !== 225 && i !== 477).join("\n");
const fall = process.argv[2];
const vor = {
  qual: "alter policy injury_notes_insert on public.injury_notes with check (true);",
  fremd: "create policy zz_fremd on public.injury_todos for delete using (true);",
}[fall];
const sql = `begin;\n${vor}\n${body}\nrollback;\n`;
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-v", "ON_ERROR_STOP=1"], { input: sql });
console.log("Fall", fall, "Exit", r.status);
const alle = (String(r.stdout) + "\n" + String(r.stderr)).split("\n");
console.log(alle.filter((l) => /0164|ROLLBACK|ALTER POLICY|CREATE POLICY|ERROR/.test(l)).map((l) => l.slice(0, 300)).join("\n"));
