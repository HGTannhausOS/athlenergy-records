// critical r2: eigene Mutanten gegen scripts/test-zyklus-akte.mjs (Stand 61188c5), nur in der Kopie.
// Je Mutante: Quelle ersetzen (genau einmal), Test laufen lassen, Exitcode und
// die roten Pruefungen (A-E, nicht F) festhalten, Quelle zuruecksetzen.
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const kopie = join(import.meta.dirname, "kopie");
const QUELLE = join(kopie, "src/lib/cycleFlagsServer.ts");
const TEST = join(kopie, "scripts/test-zyklus-akte.mjs");
const orig = readFileSync(QUELLE, "utf8");

const M = [
  ["N0 Kontrolle (unveraendert)", []],
  ["N1 M5-Klasse, andere Form: nein nur ohne Tage-Fehler",
    [['if (!darf) return ergebnis({ status: "not_granted" });', 'if (!darf && !checkins.error) return ergebnis({ status: "not_granted" });']]],
  ["N2 M5-Klasse: Tage-Fehler vor Regel-null und Regel-nein",
    [['  if (darf === null) return ergebnis({ status: "unreadable" });', '  if (checkins.error) return ergebnis({ status: "unreadable" });\n  if (darf === null) return ergebnis({ status: "unreadable" });']]],
  ["N3 M12-Klasse: leer als Nein (?? false)",
    [['typeof c.contraceptive_use === "boolean" ? c.contraceptive_use : null', 'c.contraceptive_use ?? false']]],
  ["N4 M12-Klasse: Nein als leer (|| null)",
    [['typeof c.contraceptive_use === "boolean" ? c.contraceptive_use : null', 'c.contraceptive_use || null']]],
  ["N5 Art der Verhuetung verloren",
    [['type: c.contraceptive_type,', 'type: null,']]],
  ["N6 M10-Klasse: Verhuetungsfehler nicht protokolliert",
    [['zyklusFehler("cycle_settings", cfg.error.code);', '']]],
  ["N7 M10-Klasse: Regel ohne Wert nicht protokolliert",
    [['if (darf === null && !regel.error) zyklusFehler("cycle_can_see", "ohne Wert");', '']]],
  ["N8 M10-Klasse: Fehler eigene Symptome nicht protokolliert",
    [['if (customs.error) zyklusFehler("cycle_custom_symptoms", customs.error.code);', '']]],
  ["N9 M10-Klasse: selectIn-Fehler nicht protokolliert",
    [['zyklusFehler(teil, "Fehler");\n    return null;', 'return null;']]],
  ["N10 M10-Klasse: Tage-Fehler nicht protokolliert",
    [['if (checkins.error) zyklusFehler("cycle_checkins", checkins.error.code);', '']]],
  ["N11 Wurf in antwort ohne Code (Protokoll ohne Code)",
    [['return { data: null, error: { code: "Wurf" } };', 'return { data: null, error: {} };']]],
];

const nur = process.argv[2];
for (const [name, ersetze] of M) {
  if (nur && !name.startsWith(nur + " ")) continue;
  let text = orig, ok = true;
  for (const [a, n] of ersetze) {
    if (text.split(a).length !== 2) { ok = false; break; }
    text = text.replace(a, n);
  }
  if (!ok) { console.log(`${name}: ERSETZUNG GREIFT NICHT`); continue; }
  writeFileSync(QUELLE, text);
  try {
    const r = spawnSync("node", [TEST], { cwd: kopie, encoding: "utf8", timeout: 300000 });
    const zeilen = (r.stderr || "").split("\n");
    const rot = zeilen.filter((z) => z.startsWith("FAIL ") && !z.startsWith("FAIL F.")).map((z) => z.slice(5));
    const fRot = zeilen.filter((z) => z.startsWith("FAIL F."));
    const schluss = ((r.stdout || "") + (r.stderr || "")).split("\n").filter((z) => /^(OK|ROT) – /.test(z)).join(" ");
    console.log(`${name}: exit ${r.status}; rot A-E: ${rot.length ? rot.join(" | ") : "keine"}; F-Zeilen: ${fRot.length}; ${schluss}`);
  } finally {
    writeFileSync(QUELLE, orig);
  }
}
