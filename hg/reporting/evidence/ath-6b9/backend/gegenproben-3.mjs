// Gegenproben Durchgang 3 (ath-6b9): die drei Punkte nach critical Runde 2 an 1210086.
// Je Mutation: Kopie von src/lib/staff/loeschen.ts (+ actionGuard.ts daneben)
// unter <scratch>/mut3-<name>/, Test gegen die Kopie, Exitcode und FAIL-Zeilen.
// Jeder Ersetzungstext muss genau einmal vorkommen, sonst ist die Gegenprobe ungueltig.
// Ausfuehren aus dem Worktree:  node <scratch>/gegenproben-3.mjs [--heil | <praefix>]
import { readFileSync, writeFileSync, mkdirSync, copyFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join, dirname } from "node:path";

const root = process.cwd();
const scratch = dirname(new URL(import.meta.url).pathname);
const original = readFileSync(join(root, "src/lib/staff/loeschen.ts"), "utf8");

const mutationen = [
  // P3-1: Zeitgrenze nicht erkannt (504/524 wie bisher)
  ["P3-1-zeitgrenze-wie-dienst", "const ZEITGRENZE = [504, 524];", "const ZEITGRENZE: number[] = [];"],
  // P3-1: Konto nach Zeitgrenze wieder „nicht gelöscht“ statt unbekannt
  ["P3-1-konto-offen-als-bleibt", 'if (ursache === "offen") {', 'if (ursache === "offen" && fehler === "\\u0000") {'],
  // P3-1: Mannschaft – offene Konten unter „Nicht gelöscht“ statt eigener Gruppe
  ["P3-1-mannschaft-offen-als-nicht-geloescht", 'gruppe("offen", ` ${ZU_SPAET}`, "Noch offen")', 'gruppe("offen", ` ${ZU_SPAET}`)'],
  // P3-2: leerer Text ohne Status
  ["P3-2-leerer-text-ohne-status", "  if (t) return t;", "  if (t !== null) return t;"],
  // P3-3: Zweig ueber status ohne name entfernt (nur noch name entscheidet)
  ["P3-3-status-ohne-name", ' || s === 0 || (typeof s === "number" && GATEWAY.includes(s))', ""],
  // P3-3: B-06-Satz fuer jede Ablehnung (Stand vorher)
  ["P3-3-b06-fuer-alle", 'return s === 500 ? "eintraege" : "unklar";', 'return "eintraege";'],
  // P3-3: Gateway wieder ab 502 (Stand vorher; fasst 505 als Dienst)
  ["P3-3-gateway-ab-502", "GATEWAY.includes(s)", "s >= 502"],
  // P3-3: nicht gekuerzt
  ["P3-3-ungekuerzt", "text.length > MAX_TECHNIK ?", "text.length > 1e9 ?"],
];

const nurHeil = process.argv[2] === "--heil";
const filter = !nurHeil && process.argv[2] ? process.argv[2] : "";
const liste = nurHeil ? [["heil", "", ""]] : mutationen.filter(([n]) => n.startsWith(filter));
for (const [name, alt, neu] of liste) {
  let text = original;
  if (alt) {
    const n = original.split(alt).length - 1;
    if (n !== 1) {
      console.log(`== ${name}: Ersetzungstext ${n}-mal gefunden – Gegenprobe UNGUELTIG`);
      continue;
    }
    text = original.replace(alt, neu);
  }
  const dir = join(scratch, `mut3-${name}`);
  mkdirSync(join(dir, "staff"), { recursive: true });
  writeFileSync(join(dir, "staff", "loeschen.ts"), text);
  copyFileSync(join(root, "src/lib/actionGuard.ts"), join(dir, "actionGuard.ts"));
  const r = spawnSync("node", ["scripts/test-loeschen.mjs", join(dir, "staff", "loeschen.ts")], { cwd: root, encoding: "utf8" });
  const fails = (r.stderr || "").split("\n").filter((l) => l.startsWith("FAIL"));
  const schluss = (r.stdout || "").trim().split("\n").pop();
  console.log(`== ${name}: exit ${r.status} · ${schluss}`);
  for (const f of fails) console.log(`   ${f}`);
  if (r.status !== 0 && fails.length === 0) console.log((r.stderr || "").slice(0, 800));
}
