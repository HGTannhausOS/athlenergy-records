// Mutanten fuer ath-cqk6, critical Runde 2 (Stand 1f3a879). Je Mutant eine
// frische Kopie von src/lib und scripts/test-hub-ampel.mjs unter ./mut2/<nr>/,
// node_modules als Verweis auf die Worktree. Nacheinander, ein Prozess zur
// Zeit. Schreibt nichts in die Worktree.
import { cpSync, mkdirSync, readFileSync, writeFileSync, symlinkSync, existsSync } from "node:fs";
import { join } from "node:path";
import { spawnSync } from "node:child_process";

const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-cqk6-r1";
const HIER = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-cqk6-r1/critical";
const TMP = join(HIER, "tmp2");
mkdirSync(TMP, { recursive: true });

const F = "src/lib/cycle/freigabeServer.ts";
const K = "src/lib/hubKachel.ts";
const T = "scripts/test-hub-ampel.mjs";

const MUTANTEN = [
  { name: "0 unveraendert", datei: null, paare: [] },
  // Befund 1, andere Achse: die Regel heisst „weiblich“, nicht „nicht maennlich“.
  // gender darf laut 0011 auch 'divers' oder null sein.
  { name: "A weiblich = nicht maennlich", datei: F, paare: [[`profs.filter((p) => p.gender === "female")`, `profs.filter((p) => p.gender !== "male")`]] },
  // Befund 2, andere Achse: innerhalb von „unbekannt“ nicht nach Name.
  { name: "B unbekannt ohne Namensfolge", datei: K, paare: [[
    "RANG[a.markierung] - RANG[b.markierung] || a.name.localeCompare(b.name)",
    `RANG[a.markierung] - RANG[b.markierung] || (a.markierung === "unbekannt" ? 0 : a.name.localeCompare(b.name))`,
  ]] },
  // Zaehne der umgebauten Tabelle ZIEL: eine K-Gegenprobe, deren benannte
  // Pruefung nie rot wird (Vorbedingung R1b), muss den Test rot machen.
  { name: "C Test: K-Gegenprobe benennt eine Pruefung, die gruen bleibt", datei: T, paare: [[
    `muss: "R1 unbekannt vor unauffaellig, auch wenn der Name spaeter kommt",`,
    `muss: "R1b Vorbedingung: nach Name stuende Aaa vorn",`,
  ]] },
  // Zaehne von ZIEL: K-Kopie laeuft durch die falsche Pruefung.
  { name: "D Test: ZIEL.K prueft mit pruefeHub", datei: T, paare: [[
    `K: { quelle: quelleK, name: "hubKachel", pruefe: pruefeReihenfolge },`,
    `K: { quelle: quelleK, name: "hubKachel", pruefe: pruefeHub },`,
  ]] },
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
for (const m of MUTANTEN) {
  const ziel = join(HIER, "mut2", m.name.split(" ")[0]);
  if (existsSync(ziel)) { zeilen.push(`${m.name}: Ordner existiert schon, uebersprungen`); continue; }
  mkdirSync(join(ziel, "scripts"), { recursive: true });
  cpSync(join(WT, "src/lib"), join(ziel, "src/lib"), { recursive: true });
  cpSync(join(WT, T), join(ziel, T));
  symlinkSync(join(WT, "node_modules"), join(ziel, "node_modules"));
  if (m.datei) {
    const p = join(ziel, m.datei);
    const alt = readFileSync(p, "utf8");
    const neu = ersetze(alt, m.paare);
    if (neu === null || neu === alt) { zeilen.push(`${m.name}: ERSETZUNG GREIFT NICHT`); continue; }
    writeFileSync(p, neu);
  }
  const r = spawnSync("node", [T], {
    cwd: ziel,
    env: { ...process.env, TMPDIR: TMP },
    encoding: "utf8",
    maxBuffer: 64 * 1024 * 1024,
  });
  const err = (r.stderr ?? "").split("\n");
  const ok = (r.stdout ?? "").split("\n").filter((l) => l.startsWith("OK"));
  const sonst = err.filter((l) => l.startsWith("ROT") || l.startsWith("echte Fassung") || l.startsWith("FAIL H."));
  const namen = [...new Set(err.filter((l) => l.startsWith("FAIL") && !l.startsWith("FAIL H.")).map((l) => l.replace(/^FAIL /, "")))];
  zeilen.push(`## ${m.name}\nexit ${r.status}${r.signal ? ` signal ${r.signal}` : ""}\n${ok.join("\n")}\n${sonst.join("\n")}\nrote Pruefungen der echten Fassung (${namen.length}):\n${namen.slice(0, 25).map((n) => "  - " + n).join("\n")}${namen.length > 25 ? `\n  … ${namen.length - 25} weitere` : ""}\n${r.status !== 0 && namen.length === 0 && sonst.length === 0 ? "stderr-Ende:\n" + (r.stderr ?? "").slice(-1500) : ""}`);
}
writeFileSync(join(HIER, "mutanten-2-ergebnis.md"), zeilen.join("\n\n") + "\n");
console.log(zeilen.join("\n\n"));
