// Mutanten von critical ath-7xd (Runde 2). Das Testskript des Worktrees bleibt
// unveraendert; abgewandelt werden nur Bibliothek und Falldatei, als Kopien in
// diesem Scratch-Ordner, uebergeben mit --lib / --faelle. Je Variante ein Lauf,
// nacheinander.
// Vorhersage vor dem ersten Lauf geschrieben: "rot" mit den FAIL-Zeilen
// (Teilstrings), die erscheinen muessen, oder "gruen".
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const repo = "/Users/lukaslue/orca/workspaces/athlenergy/ath-7xd-crit2";
const aus = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-7xd-crit2/critical/mutanten";
mkdirSync(aus, { recursive: true });
const test = join(repo, "scripts/test-zugang-frist.mjs");
const lib = readFileSync(join(repo, "src/lib/auth/zugangGesperrt.ts"), "utf8");
const daten = JSON.parse(readFileSync(join(repo, "scripts/testdaten/zugang-frist.json"), "utf8"));

function ersetze(text, alt, neu) {
  if (text.split(alt).length !== 2) throw new Error(`Muster nicht genau einmal: ${alt}`);
  return text.replace(alt, neu);
}
const LIB_K5 = ersetze(lib, "fristVorbei(f.mannschaftBis, f.heute) || fristVorbei(f.vereinBis, f.heute)", "fristVorbei(f.mannschaftBis ?? f.vereinBis, f.heute)");
const LIB_K3 = ersetze(lib, 'if (s === "infinity") return Infinity;', "");

const V = [];
V.push({ id: "basis", soll: "gruen", namen: [] });
V.push({ id: "K5b", was: "Regel mannschaft ?? verein, ohne Fall „Mannschaft morgen, Verein gestern“", lib: LIB_K5,
  faelle: { ...daten, faelle: daten.faelle.filter((f) => f.name !== "Mannschaft morgen, Verein gestern") },
  soll: "rot", namen: ["Fall am Stichtag vorhanden: Mannschaft morgen, Verein gestern", "Stichtag: 28 Faelle"] });
V.push({ id: "K6", was: "infinity nicht erkannt, ohne beide infinity-Faelle", lib: LIB_K3,
  faelle: { ...daten, faelle: daten.faelle.filter((f) => !/infinity/.test(f.name)) },
  soll: "rot", namen: ["Fall am Stichtag vorhanden: eigenes Datum infinity", "Fall am Stichtag vorhanden: eigenes Datum -infinity", "Stichtag: 28 Faelle"] });

// Je einen der 42 Faelle streichen (Bibliothek unveraendert).
daten.faelle.forEach((f, i) => V.push({ id: `S-st-${i}`, was: `streiche Stichtag „${f.name}“`,
  faelle: { ...daten, faelle: daten.faelle.filter((_, j) => j !== i) },
  soll: "rot", namen: [`Fall am Stichtag vorhanden: ${f.name}`, "Stichtag: 28 Faelle"] }));
daten.mitternacht.forEach((m, i) => V.push({ id: `S-mn-${i}`, was: `streiche Mitternacht „${m.name}“`,
  faelle: { ...daten, mitternacht: daten.mitternacht.filter((_, j) => j !== i) },
  soll: "rot", namen: ["Mitternacht: 14 Zeitpunkte"] }));

// Je einen der 42 Faelle umbenennen (Daten gleich).
daten.faelle.forEach((f, i) => V.push({ id: `U-st-${i}`, was: `benenne Stichtag „${f.name}“ um`,
  faelle: { ...daten, faelle: daten.faelle.map((g, j) => (j === i ? { ...g, name: `${g.name} (umbenannt)` } : g)) },
  soll: "rot", namen: [`Fall am Stichtag vorhanden: ${f.name}`] }));
// Vorhersage: Mitternacht wird nur gezaehlt, nicht beim Namen gesucht -> gruen.
daten.mitternacht.forEach((m, i) => V.push({ id: `U-mn-${i}`, was: `benenne Mitternacht „${m.name}“ um`,
  faelle: { ...daten, mitternacht: daten.mitternacht.map((g, j) => (j === i ? { ...g, name: `${g.name} (umbenannt)` } : g)) },
  soll: "gruen", namen: [] }));

// Ersetzen: einen Fall streichen und einen anderen unter neuem Namen doppeln (Anzahl bleibt).
V.push({ id: "E-st", was: "Stichtag: „Mannschaft morgen, Verein gestern“ ersetzt durch Kopie von „Verein gestern“ unter neuem Namen",
  faelle: { ...daten, faelle: [...daten.faelle.filter((f) => f.name !== "Mannschaft morgen, Verein gestern"), { ...daten.faelle.find((f) => f.name === "Verein gestern"), name: "Verein gestern (zweiter)" }] },
  soll: "rot", namen: ["Fall am Stichtag vorhanden: Mannschaft morgen, Verein gestern"] });
// Vorhersage gruen: Anzahl 14, Namen eindeutig, noch 7 trennende Faelle.
V.push({ id: "E-mn", was: "Mitternacht: „Neujahr 00:30“ (trennend) ersetzt durch Kopie von „Silvester 23:59“ unter neuem Namen",
  faelle: { ...daten, mitternacht: [...daten.mitternacht.filter((m) => m.name !== "Neujahr 00:30"), { ...daten.mitternacht.find((m) => m.name === "Silvester 23:59"), name: "Silvester 23:59 (zweiter)" }] },
  soll: "gruen", namen: [] });

const ergebnisse = [];
for (const m of V) {
  const args = [test];
  if (m.lib) { const p = join(aus, `${m.id}.ts`); writeFileSync(p, m.lib); args.push("--lib", p); }
  if (m.faelle) { const p = join(aus, `${m.id}.json`); writeFileSync(p, JSON.stringify(m.faelle, null, 1)); args.push("--faelle", p); }
  const r = spawnSync("node", args, { encoding: "utf8", cwd: repo });
  const fails = r.stderr.match(/^FAIL [^\n]*/gm) ?? [];
  const rot = r.status !== 0;
  const fehlend = m.namen.filter((n) => !fails.some((z) => z.includes(n)));
  const wie = m.soll === "rot" ? rot && fehlend.length === 0 : r.status === 0;
  ergebnisse.push({ ...m, exit: r.status, fails, fehlend, wie });
  writeFileSync(join(aus, `${m.id}.txt`), `exit ${r.status}\n${r.stdout}\n${r.stderr}`);
}
for (const e of ergebnisse)
  console.log(`${e.id} ${e.wie ? "wie vorhergesagt" : "ABWEICHUNG"} | soll ${e.soll} | exit ${e.exit} | ${e.fails.length} FAIL${e.fehlend.length ? ` | fehlend: ${e.fehlend.join("; ")}` : ""}${e.was ? ` | ${e.was}` : ""}${["K5b", "K6", "E-st"].includes(e.id) ? `\n    ${e.fails.join("\n    ")}` : ""}`);
const n = (p) => ergebnisse.filter((e) => e.id.startsWith(p));
for (const p of ["S-st", "S-mn", "U-st", "U-mn"]) console.log(`${p}: ${n(p).length} Laeufe, rot ${n(p).filter((e) => e.exit !== 0).length}, wie vorhergesagt ${n(p).filter((e) => e.wie).length}`);
console.log(ergebnisse.every((e) => e.wie) ? "ALLE wie vorhergesagt" : "ABWEICHUNGEN");
