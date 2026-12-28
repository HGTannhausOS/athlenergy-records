// ath-9bs backend 2: Runden je Speichern VOR dem Befund 1 (Stand HEAD = efef2cb),
// mit derselben Zaehlung wie test-einheit-datum.mjs I5. Laeuft auf einer KOPIE
// im Scratch (kopie2/), die Aktionsdatei dort ist die von HEAD. Der Worktree
// wird nur gelesen.
// Aufruf: node runden-vorher.mjs <Worktree> <Scratch>
import { cpSync, existsSync, mkdirSync, readFileSync, symlinkSync, writeFileSync, realpathSync } from "node:fs";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

const wt = resolve(process.argv[2]);
const scratch = resolve(process.argv[3]);
if (!scratch.startsWith("/Users/lukaslue/.cache/claude-team/scratch/")) throw new Error("Kopie nur im Scratch");
const kopie = join(scratch, "kopie2");
if (!existsSync(kopie)) {
  mkdirSync(kopie);
  for (const x of ["package.json", "tsconfig.json"]) cpSync(join(wt, x), join(kopie, x));
  symlinkSync(realpathSync(join(wt, "node_modules")), join(kopie, "node_modules"));
}
for (const x of ["src", "scripts"]) cpSync(join(wt, x), join(kopie, x), { recursive: true });

const lauf = (name) => {
  const r = spawnSync(process.execPath, [join("scripts", "test-einheit-datum.mjs")], {
    cwd: kopie, encoding: "utf8", maxBuffer: 64 * 1024 * 1024, env: { ...process.env, ZEIGE_RUNDEN: "1" },
  });
  const zeile = `${r.stdout}\n${r.stderr}`.split("\n").find((z) => z.startsWith("Runden je Speichern:"));
  console.log(`${name}: ${zeile ?? "(keine Zeile)"} exit ${r.status}`);
};

lauf("nachher (Worktree-Stand)");
writeFileSync(join(kopie, "src/app/training/actions.ts"), readFileSync(join(scratch, "actions-vorher.ts"), "utf8"));
lauf("vorher (HEAD efef2cb)");
