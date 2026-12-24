// Zeigt nur die prints-Muster der Regeldatei an einem Commit (value-Muster nur als Laenge).
// Aufruf: node zeige_prints_rev.mjs <rev>   (im Worktree)
import { spawnSync } from "node:child_process";
const r = spawnSync("git", ["show", `${process.argv[2]}:team/stateful-commands.json`], { encoding: "utf8" });
if (r.status !== 0) { console.log(`git Ausgang ${r.status}`); process.exit(1); }
const p = JSON.parse(r.stdout);
(p.secret || []).forEach((e, k) => {
  if (typeof e !== "object") { console.log(`#${k + 1}: keine Objektform`); return; }
  if (e.kind === "prints") console.log(`#${k + 1} [${e.label}]: ${e.pattern}`);
  else console.log(`#${k + 1} [${e.label}] Art ${e.kind}, Laenge ${String(e.pattern).length}`);
});
