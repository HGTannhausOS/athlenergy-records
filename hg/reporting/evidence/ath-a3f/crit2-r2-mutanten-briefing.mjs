// critical ath-a3f Runde 2: Mutanten an src/lib/briefing/load.ts, NUR in der Kopie.
// Aufruf: node r2-mutanten-briefing.mjs <kopie>
// Vorhersage (vor dem Lauf):
//   B1 Haken-Filter weg                         -> rot: A (5/14) und C "Haken: Ersetzung greift nicht"
//   B2 Filter = openInj.player_id (gleichwertig) -> gruen (gleicher Wert; keine Schwaeche)
//   B3 Filter .neq("player_id", "")             -> rot: A und C Haken
//   B4 Schmerz-Filter weg                        -> rot: B und C "Schmerz: Ersetzung greift nicht"
//   B5 Haken-Filter auf injury_id statt player   -> rot: A und C Haken (doppeltes injury_id)
//   B6 Haken-Abfrage ganz ohne Filter ausser player_id (injury_id weg) -> gruen (Bestand hat nur V; nicht Gegenstand des Fixes)
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const kopie = process.argv[2];
const datei = join(kopie, "src/lib/briefing/load.ts");
const orig = readFileSync(datei, "utf8");
const HAKEN = `.eq("injury_id", openInj.id)\n          .eq("player_id", playerId)`;
const SCHMERZ = `.from("pain_reports")\n      .select("report_date, pain")\n      .eq("player_id", playerId)`;
if (orig.split(HAKEN).length !== 2 || orig.split(SCHMERZ).length !== 2) {
  console.error("Ankertext nicht genau einmal gefunden");
  process.exit(2);
}
const M = {
  B1: orig.replace(HAKEN, `.eq("injury_id", openInj.id)`),
  B2: orig.replace(HAKEN, `.eq("injury_id", openInj.id)\n          .eq("player_id", openInj.player_id)`),
  B3: orig.replace(HAKEN, `.eq("injury_id", openInj.id)\n          .neq("player_id", "")`),
  B4: orig.replace(SCHMERZ, `.from("pain_reports")\n      .select("report_date, pain")`),
  B5: orig.replace(HAKEN, `.eq("injury_id", openInj.id)\n          .eq("injury_id", openInj.id)`),
  B6: orig.replace(HAKEN, `.eq("player_id", playerId)`),
};
try {
  for (const [name, text] of Object.entries(M)) {
    if (text === orig) { console.log(`${name}: Mutation griff nicht`); continue; }
    writeFileSync(datei, text);
    const r = spawnSync("node", ["scripts/test-briefing-load.mjs"], { cwd: kopie, encoding: "utf8" });
    const zeilen = (r.stdout + r.stderr).split("\n").filter((z) => /^(FAIL|OK|ROT)/.test(z));
    console.log(`${name}: exit ${r.status}\n  ${zeilen.join("\n  ")}`);
  }
} finally {
  writeFileSync(datei, orig);
}
console.log(readFileSync(datei, "utf8") === orig ? "Kopie zurueckgesetzt" : "KOPIE NICHT ZURUECKGESETZT");
