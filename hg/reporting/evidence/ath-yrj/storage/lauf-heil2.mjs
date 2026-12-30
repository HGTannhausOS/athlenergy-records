// Durchgang 2: angriffe.mjs ohne Mutante; zeigt Exitcode, alle roten Zeilen, Abschnitt 15 und die Schlusszeile.
//   scripts/stack-env.sh node <scratch>/lauf-heil2.mjs
import { spawnSync } from "node:child_process";
const r = spawnSync("node", ["scripts/sicherheit/angriffe.mjs"], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
const z = r.stdout.split("\n").filter((x) => x.trim());
const rot = z.filter((x) => x.startsWith("!!!"));
const ab = z.findIndex((x) => x.includes("Ausloeser cycle_freigaben_deaktiviert: after update OF active"));
console.log(`Exitcode ${r.status}; Zeilen mit Probe: ${z.filter((x) => /^(!!!|abgewehrt|geht)/.test(x)).length}; rot: ${rot.length}`);
for (const x of rot) console.log(`  ROT ${x.slice(0, 200)}`);
console.log("--- Abschnitt 15");
z.slice(ab).forEach((x, i) => console.log(`  ${String(i + 1).padStart(2)} ${x.slice(0, 220)}`));
if (r.stderr.trim()) console.log(`stderr: ${r.stderr.trim().split("\n").slice(0, 5).join(" | ")}`);
