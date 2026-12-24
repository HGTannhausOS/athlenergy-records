// Probe storage Durchgang 3 (ath-pz7.1): `]` am Klassenanfang, Werkzeug an b9f3e06 gegen Arbeitsbaum.
//   node klassenanfang-probe.mjs <worktree>
// Erwartet: alt (b9f3e06) zaehlt `[]x[]` und `[^]x[]` still 0 mit Ausgang 0; neu Ausgang 2, `#2`.
// Gleich gelesene Muster (`[]]`-frei) zaehlen in beiden gleich.
import { spawnSync, execFileSync } from "node:child_process";
import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const wt = process.argv[2];
const hier = import.meta.dirname;
const altDir = join(hier, "klassenanfang-alt", "scripts");
mkdirSync(altDir, { recursive: true });
writeFileSync(join(altDir, "zaehle-geheimnisse.mjs"), execFileSync("git", ["-C", wt, "show", "b9f3e06:scripts/zaehle-geheimnisse.mjs"]));
const ALT = join(altDir, "zaehle-geheimnisse.mjs");
const NEU = join(wt, "scripts/zaehle-geheimnisse.mjs");

// Log mit Zeichen, die Python mit der Klasse aus `]`, `x`, `[` trifft (erfunden).
const log = join(hier, "klassenanfang.log");
writeFileSync(log, "K]Z KxZ K[Z KaZ\n");
const faelle = [
  ["K[]x[]Z", "Python 3 (K]Z KxZ K[Z)"],
  ["K[^]x[]Z", "Python 1 (KaZ)"],
  ["K[]]Z", "Python 1 (K]Z)"],
  ["K[x\\]]Z", "gleich gelesen: 2 (KxZ K]Z)"],
  ["K[^x]Z", "gleich gelesen: 3"],
];
let fail = 0;
for (const [i, [muster, soll]] of faelle.entries()) {
  const pol = join(hier, `klassenanfang-${i}.json`);
  writeFileSync(pol, JSON.stringify({ secret: [{ pattern: "HARMLOS", kind: "value" }, { pattern: muster, kind: "value" }] }));
  const r = (w) => { const x = spawnSync(process.execPath, [w, "--policy", pol, log], { encoding: "utf8" }); return `Ausgang ${x.status}, stdout ${JSON.stringify(x.stdout)}, stderr ${JSON.stringify(x.stderr.trim())}`; };
  console.log(`${muster.padEnd(10)} ${soll}\n  alt: ${r(ALT)}\n  neu: ${r(NEU)}`);
}
