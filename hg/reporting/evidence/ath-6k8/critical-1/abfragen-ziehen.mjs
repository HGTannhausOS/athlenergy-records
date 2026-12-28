// Zieht die Abfragen <!-- abfrage: NAME --> aus docs/grosses-update.md woertlich
// in je eine Datei im Scratch, eingerahmt von begin/rollback.
import { readFileSync, writeFileSync } from "node:fs";
const [doc, ziel, ...namen] = process.argv.slice(2);
const text = readFileSync(doc, "utf8");
for (const name of namen) {
  const re = new RegExp(`<!-- abfrage: ${name.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")} -->\\s*\\n\`\`\`sql\\n([\\s\\S]*?)\\n\`\`\``);
  const m = text.match(re);
  if (!m) { console.error(`fehlt: ${name}`); process.exitCode = 1; continue; }
  writeFileSync(`${ziel}/abfrage-${name}.sql`, `begin;\n${m[1]}\nrollback;\n`);
  console.log(`${name}: ${m[1].split("\n").length} Zeilen`);
}
