// Eigene Mutanten gegen scripts/test-zyklus-akte.mjs, nur in der Kopie.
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
  ["M1 Fehler der Tage ohne Verhuetung als keine Karte",
    [['days.status === "not_granted" && contraceptive.status === "not_visible"', 'days.status !== "granted" && contraceptive.status === "not_visible"']]],
  ["M2 Regel ohne Wert als nein (Boolean)",
    [['!regel.error && typeof regel.data === "boolean" ? regel.data : null', '!regel.error ? Boolean(regel.data) : null']]],
  ["M3 freigegeben leer als nicht freigegeben",
    [['if (rows.length === 0) return ergebnis({ status: "granted", days: [] });', 'if (rows.length === 0) return ergebnis({ status: "not_granted" });']]],
  ["M4 Fehler der Mengen verschluckt",
    [['if (syms === null || items === null ||', 'if (syms === null ||'], ['for (const it of items)', 'for (const it of items ?? [])']]],
  ["M5 Tage-Fehler vor Regel-nein geprueft",
    [['  if (!darf) return ergebnis({ status: "not_granted" });\n  if (checkins.error || !Array.isArray(checkins.data))\n    return ergebnis({ status: "unreadable" });',
      '  if (checkins.error || !Array.isArray(checkins.data))\n    return ergebnis({ status: "unreadable" });\n  if (!darf) return ergebnis({ status: "not_granted" });']]],
  ["M6 Fenster 60 Tage entfernt",
    [['.gte("entry_date", fromKey)\n', '\n']]],
  ["M7 Wurf in antwort als leere Antwort",
    [['return { data: null, error: { code: "Wurf" } };', 'return { data: [] as unknown as T, error: null };']]],
  ["M8 oderNull liefert leere Liste",
    [['zyklusFehler(teil, "Wurf");\n    return null;', 'zyklusFehler(teil, "Wurf");\n    return [] as unknown as T;']]],
  ["M9 Verhuetungsfehler ohne Tage als keine Karte",
    [['days.status === "not_granted" && contraceptive.status === "not_visible"', 'days.status === "not_granted" && contraceptive.status !== "visible"']]],
  ["M10 Regel-Fehler nicht protokolliert",
    [['if (regel.error) zyklusFehler("cycle_can_see", regel.error.code);', '']]],
  ["M11 Code ungesaeubert (Meldung statt Code)",
    [['if (checkins.error) zyklusFehler("cycle_checkins", checkins.error.code);', 'if (checkins.error) console.error("Zyklus-Akte nicht lesbar:", "cycle_checkins", (checkins.error as { message?: string }).message);']]],
  ["M12 Verhuetung null als visible Nein bleibt (keine Mutation: Kontrolle, ob ein Test null-use prueft)",
    [['use: Boolean(c.contraceptive_use),', 'use: c.contraceptive_use === null ? true : Boolean(c.contraceptive_use),']]],
  ["M13 eigene Symptome ohne Blaettern abgeschnitten bei 1 (Riegel-Kontrolle)",
    [['.from("cycle_custom_symptoms")\n        .select("id, label")\n        .eq("player_id", playerId)', '.from("cycle_custom_symptoms")\n        .select("id, label")\n        .eq("player_id", playerId)\n        .range(0, 0)']]],
  ["M14 Tage-Array leer wenn data kein Array (nicht lesbar verschluckt)",
    [['if (checkins.error || !Array.isArray(checkins.data))', 'if (checkins.error)'], ['const rows = checkins.data as', 'const rows = (checkins.data ?? []) as']]],
];

const nur = process.argv[2];
for (const [name, ersetze] of M) {
  if (nur && !name.startsWith(nur + " ")) continue;
  let text = orig;
  let ok = true;
  for (const [a, n] of ersetze) {
    if (text.split(a).length !== 2) { ok = false; break; }
    text = text.replace(a, n);
  }
  if (!ok) { console.log(`${name}: ERSETZUNG GREIFT NICHT`); continue; }
  writeFileSync(QUELLE, text);
  try {
    const r = spawnSync("node", [TEST], { cwd: kopie, encoding: "utf8", timeout: 300000 });
    const rot = (r.stderr || "").split("\n").filter((z) => z.startsWith("FAIL ") && !z.startsWith("FAIL F.")).map((z) => z.slice(5));
    const fRot = (r.stderr || "").split("\n").filter((z) => z.startsWith("FAIL F.")).length;
    console.log(`${name}: exit ${r.status}; rot A-E: ${rot.length ? rot.join(" | ") : "keine"}; F-Zeilen: ${fRot}`);
  } finally {
    writeFileSync(QUELLE, orig);
  }
}
