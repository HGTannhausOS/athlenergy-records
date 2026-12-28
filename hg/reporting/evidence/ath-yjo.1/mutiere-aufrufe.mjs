// Mutanten der Regeln in scripts/test-plan-zugang-aufrufe.mjs (Pass 2, F3).
// Je Mutante eine Kopie hier im Scratch, root auf den Worktree festgelegt,
// ein Lauf nach dem anderen. Ausgegeben werden die FAIL-Zeilen je Mutante.
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-yjo1";
const HIER = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yjo1/backend";
const quelle = readFileSync(join(WT, "scripts/test-plan-zugang-aufrufe.mjs"), "utf8")
  .replace('const root = resolve(import.meta.dirname, "..");', `const root = ${JSON.stringify(WT)};`);

const MUTANTEN = [
  ["T1 A2 aus: return nicht verlangt", "if (!/^\\s*(?:\\{\\s*)?return\\b/.test(rumpf.slice(w.index + w[0].length)))", "if (false)"],
  ["T2 A4 aus: Tiefe egal", "if (!zweigErlaubt && (tiefeBei(rumpf, b.index) !== oben || tiefeBei(rumpf, w.index) !== oben))", "if (false)"],
  ["T3 A3 aus: export const nicht gewählt", "/export\\s+(?:const|let|var)\\s+([\\w$]+)/g", "/(?!)x/g"],
  ["T4 A3 aus: export {}/default nicht gewählt", "/export\\s*(?:default\\b|\\*|\\{|class\\b|enum\\b)[^\\n;]*/g", "/(?!)x/g"],
  ["T5 A5 aus: keine Pfeil-Helfer", "/(?<![\\w$.])(?:const|let|var)\\s+([\\w$]+)/g", "/(?!)x/g"],
  ["T6 A5 aus: keine relativen Importe", "((?:@\\/|\\.{1,2}\\/)[^\"']+)", "(@\\/[^\"']+)"],
  ["T7 guarded nicht durchschaut", "const rumpf = ohneGuarded(f.rumpf);", "const rumpf = f.rumpf;"],
];

for (const [name, alt, neu] of MUTANTEN) {
  if (!quelle.includes(alt)) { console.log(`${name}: ERSETZUNG GREIFT NICHT`); continue; }
  const datei = join(HIER, "mutante-aufrufe.mjs");
  writeFileSync(datei, quelle.replace(alt, neu));
  const r = spawnSync("node", [datei], { encoding: "utf8" });
  const fails = (r.stderr + r.stdout).split("\n").filter((z) => z.startsWith("FAIL ") || z.startsWith("  src/"));
  console.log(`${name}: Exit ${r.status}\n  ${fails.join("\n  ") || "(kein FAIL)"}`);
}
