// critical r2: kann die Listenform von `rot` in den Gegenproben scheitern? Nur in der Kopie.
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";
const kopie = join(import.meta.dirname, "kopie");
const TEST = join(kopie, "scripts/test-zyklus-akte.mjs");
const orig = readFileSync(TEST, "utf8");
const alt = 'rot: ["B Regel nein, tage fehler, keine Freigabe: keine Karte", "B Regel nein, tage fehler, nur Verhütung: nicht freigegeben"],';
const V = [
  ["L1 Liste um eine Pruefung erweitert, die unter M5 gruen bleibt (A1)", alt.replace('],', ', "A1 keine Freigabe, 0 Einträge: keine Karte"],')],
  ["L2 Name in der Liste vertippt", alt.replace("keine Karte", "keine Karte X")],
  ["L3 leere Liste", 'rot: [],'],
];
for (const [name, neu] of V) {
  if (orig.split(alt).length !== 2) { console.log(`${name}: ERSETZUNG GREIFT NICHT`); continue; }
  writeFileSync(TEST, orig.replace(alt, neu));
  try {
    const r = spawnSync("node", [TEST], { cwd: kopie, encoding: "utf8", timeout: 300000 });
    const f = (r.stderr || "").split("\n").filter((z) => z.startsWith("FAIL"));
    const s = ((r.stdout || "") + (r.stderr || "")).split("\n").filter((z) => /^(OK|ROT) – /.test(z)).join(" ");
    console.log(`${name}: exit ${r.status}; ${f.join(" || ") || "kein FAIL"}; ${s}`);
  } finally { writeFileSync(TEST, orig); }
}
