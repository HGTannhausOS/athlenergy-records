// Listet Lesestellen grosser Tabellen in src/**/*actions*.ts ohne Zeilenriegel.
// Aufruf: node lesestellen.mjs <repo-wurzel>
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

const root = process.argv[2];
const dateien = [];
const gehe = (d) => {
  for (const e of readdirSync(join(root, d), { withFileTypes: true })) {
    if (e.isDirectory()) gehe(join(d, e.name));
    else if (/actions.*\.ts$/.test(e.name)) dateien.push(join(d, e.name));
  }
};
gehe("src");
const gross = /from\("(training_logs|training_exercises|training_days|load_entries|daily_loads|wellness_entries|diagnostics|training_sessions|cycle_checkins|exercise_selections|training_notes|warmup_completions|profiles|training_plans|topup_runs|match_days)"\)/;
for (const f of dateien.sort()) {
  const z = readFileSync(join(root, f), "utf8").split("\n");
  for (let i = 0; i < z.length; i++) {
    if (!gross.test(z[i])) continue;
    const block = z.slice(i, i + 8).join(" ");
    const bis = block.search(/;|\)\s*,\s*"|s\.lies|\.then/);
    const kette = bis > 0 ? block.slice(0, bis) : block;
    if (!/\.select\(/.test(kette)) continue;
    if (/\.(insert|update|upsert|delete)\(/.test(kette)) continue;
    if (/maybeSingle|\.single\(|\.limit\(|head: true|\.range\(/.test(kette)) continue;
    console.log(`${f}:${i + 1}  ${kette.replace(/\s+/g, " ").slice(0, 170)}`);
  }
}
