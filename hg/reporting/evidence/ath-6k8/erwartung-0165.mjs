// Erwartete Abweichungen von messwerte-rechte durch 0165 (ath-6k8), festgelegt
// VOR dem Einspielen. Aus der Aufnahme vorher wird die Aufnahme nachher
// errechnet; danach wird die gemessene Aufnahme Schluessel fuer Schluessel
// dagegen gehalten. Jede andere Abweichung ist ein Fehler (Exit 1).
//
//   node erwartung-0165.mjs --erwarte <vor.json> <erwartung.json>
//   node erwartung-0165.mjs --pruefe  <erwartung.json> <nach.json>
//
// Die Regel (Plan ath-6k8, Storage 4):
//   (a) injury_events, jede Rolle, jeder Schreibweg: keine Schreibregel mehr.
//       anlegen, upsert          -> "fehler 42501" (WITH CHECK ohne Regel)
//       aendern, aendern_returning, loeschen, verschieben|… -> "n=0"
//       (ohne Regel sieht UPDATE/DELETE keine Zeile)
//   (b) trainer_staff (Rolle trainer, ohne profiles.team_id, staff_teams-Zeile
//       zu ziel2) auf daily_loads, cmj_tests, submax_hr_tests: dieselbe
//       Abbildung; can_enter_player fragt beim Trainer nur noch team_id.
//   Keine andere Rolle aendert sich auf diesen Tabellen: trainer_mit und
//   trainer_allein schreiben ueber profiles.team_id, at_* ueber staff_teams
//   wie bisher, der Admin bleibt, Physio/Athlet/Freunde/anon hatten nichts.
//   Lesen: unveraendert (keine Leseregel geaendert). bestand und gesamt
//   unveraendert (jede Probe rollt zurueck). Regeln: 106 -> 103
//   (injury_events_insert/_update/_delete fallen weg).
import { readFileSync, writeFileSync } from "node:fs";
const [modus, a, b] = process.argv.slice(2);
const lies = (f) => JSON.parse(readFileSync(f, "utf8"));
const SCHREIB = new Set(["anlegen", "upsert", "aendern", "aendern_returning", "loeschen"]);
const DREI = new Set(["daily_loads", "cmj_tests", "submax_hr_tests"]);
const WEG = new Set(["injury_events_insert", "injury_events_update", "injury_events_delete"]);

function betroffen(rolle, tabelle, art) {
  // Schluessel rolle|tabelle|verschieben|a>b|ziel: split("|") gibt art "verschieben".
  const schreibt = SCHREIB.has(art) || art === "verschieben";
  if (!schreibt || rolle === "anon") return false;
  if (tabelle === "injury_events") return true;
  return rolle === "trainer_staff" && DREI.has(tabelle);
}
const neuerWert = (art) => (art === "anlegen" || art === "upsert" ? "fehler 42501" : "n=0");

if (modus === "--erwarte") {
  const vor = lies(a);
  const ergebnis = {};
  let geaendert = 0, gleich = 0;
  const jeGruppe = {};
  for (const [k, v] of Object.entries(vor.ergebnis)) {
    const [rolle, tabelle, art] = k.split("|");
    if (betroffen(rolle, tabelle, art)) {
      const w = neuerWert(art);
      ergebnis[k] = w;
      if (w !== v) {
        geaendert++;
        const g = `${tabelle === "injury_events" ? "a" : "b"} ${rolle}|${tabelle}|${art.split("|")[0]}: ${v} -> ${w}`;
        jeGruppe[g] = (jeGruppe[g] ?? 0) + 1;
      } else gleich++;
    } else ergebnis[k] = v;
  }
  const regeln = vor.regeln.filter((r) => !(r.t === "injury_events" && WEG.has(r.p)));
  if (vor.regeln.length - regeln.length !== 3) { console.error(`Regeln: ${vor.regeln.length - regeln.length} statt 3 gefunden, Format der Aufnahme pruefen`); process.exit(2); }
  writeFileSync(b, JSON.stringify({ quelle: a, ergebnis, regeln, bestand: vor.bestand, gesamt: vor.gesamt }));
  for (const [g, n] of Object.entries(jeGruppe).sort()) console.log(`${g}  ×${n}`);
  console.log(`Schluessel: ${Object.keys(ergebnis).length}; erwartet geaendert: ${geaendert}; betroffen, aber schon so: ${gleich}; Regeln ${vor.regeln.length} -> ${regeln.length}`);
  process.exit(0);
}

if (modus === "--pruefe") {
  const soll = lies(a), ist = lies(b);
  const fehler = [];
  const alle = new Set([...Object.keys(soll.ergebnis), ...Object.keys(ist.ergebnis)]);
  for (const k of alle) {
    const s = soll.ergebnis[k], i = ist.ergebnis[k];
    if (s !== i) fehler.push(`${k}: erwartet ${s ?? "(fehlt)"}, gemessen ${i ?? "(fehlt)"}`);
  }
  // Regeln Zeichen fuer Zeichen (Menge), nicht nur gezaehlt.
  const menge = (l) => new Set(l.map((r) => JSON.stringify(r)));
  const rs = menge(soll.regeln), ri = menge(ist.regeln);
  for (const r of rs) if (!ri.has(r)) fehler.push(`Regel fehlt: ${r}`);
  for (const r of ri) if (!rs.has(r)) fehler.push(`Regel unerwartet: ${r}`);
  if (ist.regeln.length !== soll.regeln.length) fehler.push(`Regeln: erwartet ${soll.regeln.length}, gemessen ${ist.regeln.length}`);
  // Je Schluessel, nicht als JSON-Text: die Reihenfolge der Schluessel
  // wechselt zwischen zwei Aufnahmen (erster Lauf 28.12.: falsch rot).
  for (const teil of ["bestand", "gesamt"])
    for (const k of new Set([...Object.keys(ist[teil]), ...Object.keys(soll[teil])]))
      if (ist[teil][k] !== soll[teil][k]) fehler.push(`${teil}.${k}: vorher ${soll[teil][k]}, nachher ${ist[teil][k]}`);
  for (const f of fehler.slice(0, 40)) console.log(`!!! ${f}`);
  console.log(`${alle.size} Schluessel verglichen, ${fehler.length} Abweichungen von der Erwartung`);
  process.exit(fehler.length ? 1 : 0);
}
console.error("Aufruf: --erwarte <vor.json> <erwartung.json> | --pruefe <erwartung.json> <nach.json>");
process.exit(2);
