// backend Durchgang 2 (ath-cqk6): Mutanten 9 und 12 aus critical Runde 1,
// dazu "unbekannt: 0" und eine unveraenderte Kopie. Je Mutant eine frische
// Kopie von src/lib und scripts/test-hub-ampel.mjs unter ./mut2/<nr>/,
// node_modules als Verweis. Nacheinander, ein Prozess zur Zeit. Schreibt
// nichts in die Worktree.
import { cpSync, mkdirSync, readFileSync, writeFileSync, symlinkSync, existsSync } from "node:fs";
import { join } from "node:path";
import { spawnSync } from "node:child_process";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-cqk6-hub-ampel";
const HIER = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-cqk6-hub-ampel/backend";
const TMP = join(HIER, "tmp2");
mkdirSync(TMP, { recursive: true });

const F = "src/lib/cycle/freigabeServer.ts";
const K = "src/lib/hubKachel.ts";

const MUTANTEN = [
  { name: "0 unveraendert", datei: null, paare: [] },
  { name: "9 weiblich-Pruefung entfernt", datei: F, paare: [["    if (!weiblich.has(id)) continue;\n", ""]] },
  { name: "12 Kachel: unbekannt gleichrangig mit unauffaellig", datei: K, paare: [["  unbekannt: 1,", "  unbekannt: 2,"]] },
  { name: "12b Kachel: unbekannt gleichrangig mit auffaellig", datei: K, paare: [["  unbekannt: 1,", "  unbekannt: 0,"]] },
];

function ersetze(text, paare) {
  let t = text;
  for (const [alt, neu] of paare) {
    const i = t.indexOf(alt);
    if (i < 0 || t.indexOf(alt, i + 1) >= 0) return null;
    t = t.slice(0, i) + neu + t.slice(i + alt.length);
  }
  return t;
}

const zeilen = [];
MUTANTEN.forEach((m) => {
  const ziel = join(HIER, "mut2", m.name.split(" ")[0]);
  if (existsSync(ziel)) { zeilen.push(`${m.name}: Ordner existiert schon, uebersprungen`); return; }
  mkdirSync(join(ziel, "scripts"), { recursive: true });
  cpSync(join(WT, "src/lib"), join(ziel, "src/lib"), { recursive: true });
  cpSync(join(WT, "scripts/test-hub-ampel.mjs"), join(ziel, "scripts/test-hub-ampel.mjs"));
  symlinkSync(join(WT, "node_modules"), join(ziel, "node_modules"));
  if (m.datei) {
    const p = join(ziel, m.datei);
    const alt = readFileSync(p, "utf8");
    const neu = ersetze(alt, m.paare);
    if (neu === null || neu === alt) { zeilen.push(`${m.name}: ERSETZUNG GREIFT NICHT`); return; }
    writeFileSync(p, neu);
  }
  const r = spawnSync("node", ["scripts/test-hub-ampel.mjs"], {
    cwd: ziel,
    env: { ...process.env, TMPDIR: TMP },
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
  });
  const err = (r.stderr ?? "").split("\n");
  const namen = [...new Set(err.filter((l) => l.startsWith("FAIL")).map((l) => l.replace(/^FAIL /, "")))];
  const ende = err.filter((l) => l.startsWith("ROT") || l.startsWith("echte Fassung"));
  const ok = (r.stdout ?? "").split("\n").filter((l) => l.startsWith("OK"));
  zeilen.push(`## ${m.name}\nexit ${r.status}${r.signal ? ` signal ${r.signal}` : ""}\n${[...ok, ...ende].join("\n")}\nrote Pruefungen (${namen.length}):\n${namen.map((n) => "  - " + n).join("\n")}`);
});
writeFileSync(join(HIER, "mutanten-2-ergebnis.md"), zeilen.join("\n\n") + "\n");
console.log(zeilen.join("\n\n"));
