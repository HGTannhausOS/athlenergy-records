// Laesst die Abfragen des Fahrplans mit den genannten Marken woertlich gegen die lokale DB laufen.
//   node doku-abfragen.mjs schritt-1 schritt-2-struktur 0167-schluessel ...
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
const doku = readFileSync("/Users/lukaslue/orca/workspaces/athlenergy/ath-j84/docs/grosses-update.md", "utf8");
for (const name of process.argv.slice(2)) {
  const m = doku.match(new RegExp(`<!-- abfrage: ${name} -->\\n\`\`\`sql\\n([\\s\\S]*?)\\n\`\`\``));
  if (!m) { console.log(`== ${name}: NICHT GEFUNDEN`); continue; }
  const aus = execFileSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtX", "-F", " | ", "-v", "ON_ERROR_STOP=1"], { input: m[1], stdio: ["pipe", "pipe", "pipe"] }).toString().trimEnd();
  console.log(`== ${name}\n${aus}`);
}
