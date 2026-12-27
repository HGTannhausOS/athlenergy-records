// Fasst die Abweichungen aus der Ausgabe von messwerte-rechte.mjs --vergleichen
// zusammen: je Rolle, Art (lesen/Weg) und Uebergang. Prueft die Erwartung von
// ath-cs5: keine Lesemenge anders; Schreibproben nur bei physio_mit und
// trainer_staff, nur in Tabellen des Umfangs, nur von „erlaubt“ zu „abgewiesen“.
//   node abweichungen.mjs <ausgabe.txt>
import { readFileSync } from "node:fs";
const UMFANG = new Set(["training_plans", "training_days", "training_exercises", "training_exercise_alternatives",
  "training_logs", "training_notes", "training_sessions", "exercise_selections", "exercise_settings", "estimated_1rm",
  "diagnostics", "load_entries", "training_blocks", "training_groups", "group_members", "match_days", "monitoring_config",
  "report_config", "report_notes", "report_snapshots", "team_focus_exercises", "team_load_config", "tracker_name_map",
  "tracker_profiles", "tracker_uploads"]);
const zeilen = readFileSync(process.argv[2], "utf8").split("\n");
const abw = zeilen.filter((z) => z.startsWith("!!! ") && z.includes("|"));
const je = {}; const tabellen = {}; let unerwartet = [];
for (const z of abw) {
  const m = z.match(/^!!! ([^:]+): (.*)$/);
  const [rolle, t, art] = m[1].split("|");
  const wert = m[2];
  const k = `${rolle} ${art} ${wert}`;
  je[k] = (je[k] || 0) + 1;
  (tabellen[rolle] ??= new Set()).add(t);
  // Nachher abgewiesen: keine Zeile getroffen (USING) oder 42501 (WITH CHECK).
  // Vorher erlaubt (n=1, 23505 am Schluessel) oder anders abgewiesen
  // (42501 -> n=0: vorher scheiterte erst das Ziel, jetzt schon die Zeile).
  const abgewiesenNachher = / → (n=0|fehler 42501)$/.test(wert);
  if (art === "lesen" || !["physio_mit", "trainer_staff"].includes(rolle) || !UMFANG.has(t) || !abgewiesenNachher) unerwartet.push(z);
}
console.log(zeilen.filter((z) => /^(Regeln|Verglichen|Vergleich)/.test(z)).join("\n"));
console.log(`Abweichungen: ${abw.length}`);
for (const [k, n] of Object.entries(je).sort()) console.log(`  ${k}  ×${n}`);
for (const [r, s] of Object.entries(tabellen)) console.log(`  ${r}: ${s.size} Tabellen: ${[...s].sort().join(", ")}`);
console.log(`Unerwartet: ${unerwartet.length}`);
for (const z of unerwartet.slice(0, 20)) console.log(`  ${z}`);
process.exit(unerwartet.length ? 1 : 0);
