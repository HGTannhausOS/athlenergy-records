// Zaehlen die heutigen Projektmuster nach Durchgang 2 wie vorher? (ath-pz7.1, storage)
// Vergleicht je eingecheckter Datei die Zahl der alten Fassung (5f239eb, als Datei uebergeben) mit
// der neuen. Gibt nur Zahlen und Pfade aus, nie einen Treffer.
//   node gleichlauf-alt-neu.mjs <worktree> <alte-fassung.mjs>
import { spawnSync } from "node:child_process";
import { mkdirSync, mkdtempSync, copyFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const [wt, alt] = process.argv.slice(2);
// Die alte Fassung braucht die Musterdatei relativ zu sich (root = scripts/..).
const tmp = mkdtempSync(join(tmpdir(), "gleichlauf-"));
process.on("exit", () => rmSync(tmp, { recursive: true, force: true }));
mkdirSync(join(tmp, "scripts")); mkdirSync(join(tmp, "team"));
copyFileSync(alt, join(tmp, "scripts/zaehle-geheimnisse.mjs"));
copyFileSync(join(wt, "team/stateful-commands.json"), join(tmp, "team/stateful-commands.json"));
const ALT = join(tmp, "scripts/zaehle-geheimnisse.mjs"), NEU = join(wt, "scripts/zaehle-geheimnisse.mjs");

const ls = spawnSync("git", ["-C", wt, "ls-files", "-z"], { encoding: "utf8", maxBuffer: 1 << 26 });
const dateien = ls.stdout.split("\0").filter(Boolean);
const lauf = (w, d) => { const r = spawnSync(process.execPath, [w, join(wt, d)], { encoding: "utf8" }); return { s: r.status, o: r.stdout.trim() }; };

let gleich = 0, nichtText = 0, summeAlt = 0, summeNeu = 0, mitTreffern = 0;
const abweichend = [], nurNeuAbgewiesen = [];
for (const d of dateien) {
  const a = lauf(ALT, d), n = lauf(NEU, d);
  if (n.s === 2 && a.s === 0) { nichtText++; nurNeuAbgewiesen.push(`${d} (alt ${a.o})`); continue; }
  if (a.s === n.s && a.o === n.o) {
    gleich++;
    if (n.s === 0) { summeAlt += Number(a.o); summeNeu += Number(n.o); if (Number(n.o) > 0) mitTreffern++; }
  } else abweichend.push(`${d}: alt ${a.s}/${a.o} neu ${n.s}/${n.o}`);
}
console.log(`Dateien ${dateien.length} · gleich ${gleich} · neu als Nicht-Text abgewiesen ${nichtText} · abweichend ${abweichend.length}`);
console.log(`Summe ueber die gleich gezaehlten: alt ${summeAlt}, neu ${summeNeu}; Dateien mit Treffern ${mitTreffern}`);
for (const z of abweichend) console.log(`ABWEICHEND ${z}`);
for (const z of nurNeuAbgewiesen) console.log(`NICHT-TEXT ${z}`);
process.exit(abweichend.length === 0 ? 0 : 1);
