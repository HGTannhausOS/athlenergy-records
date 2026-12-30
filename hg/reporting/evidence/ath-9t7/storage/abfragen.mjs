// Zieht Abfragen mit Marke <!-- abfrage: NAME --> aus dem Fahrplan in je eine
// Datei im Scratch (unveraendert), damit sie lokal so laufen, wie HG sie
// einfuegt. Aufruf: node abfragen.mjs <worktree> NAME...
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
const [wt, ...namen] = process.argv.slice(2);
const text = readFileSync(join(wt, "docs/grosses-update.md"), "utf8");
for (const n of namen) {
  const i = text.indexOf(`<!-- abfrage: ${n} -->`);
  if (i < 0) throw new Error(`Abfrage ${n} fehlt`);
  const a = text.indexOf("```sql\n", i) + 7;
  const b = text.indexOf("```", a);
  writeFileSync(join(import.meta.dirname, `abfrage-${n}.sql`), "\\pset pager off\n" + text.slice(a, b));
  console.log(`abfrage-${n}.sql`);
}
