// Erwartete Abweichungen von messwerte-rechte durch 0166 (ath-a3f), festgelegt
// VOR dem Einspielen (nach evidence/ath-6k8/erwartung-0165.mjs). Aus der
// Aufnahme vorher wird die Aufnahme nachher errechnet; danach wird die
// gemessene Aufnahme Schluessel fuer Schluessel dagegen gehalten. Jede andere
// Abweichung ist ein Fehler (Exit 1).
//
//   node erwartung-0166.mjs --erwarte <vor.json> <erwartung.json>
//   node erwartung-0166.mjs --pruefe  <erwartung.json> <nach.json>
//
// Von den Tabellen dieser Matrix aendert 0166 nur pain_reports (die anderen
// zwoelf Akte-Tabellen misst sie nicht). Die Regel, je Rolle R ausser anon und
// Ziel z (z = R heisst: das Konto selbst):
//   anlegen, upsert            z = R: wie vorher; sonst "fehler 42501"
//                              (WITH CHECK player_id = selbst)
//   aendern, aendern_returning z = R: wie vorher; sonst "n=0"
//                              (USING player_id = selbst sieht die Zeile nicht)
//   loeschen                   "fehler 42501" (DELETE fuer authenticated entzogen)
//   verschieben z>z2           z = R: "fehler 42501" (die Zeile ist sichtbar,
//                              WITH CHECK verlangt z2 = selbst); sonst "n=0"
//   lesen                      wie vorher (keine Leseregel geaendert)
// anon: wie vorher (seit 0155 ohne jedes Recht, "fehler 42501").
// Alle anderen Tabellen, bestand, gesamt: wie vorher. Regeln: gleich viele;
// pain_reports_insert und pain_reports_update mit den Texten nach 0166.
import { readFileSync, writeFileSync } from "node:fs";
const [modus, a, b] = process.argv.slice(2);
const lies = (f) => JSON.parse(readFileSync(f, "utf8"));
const SELBST = "(player_id = ( SELECT auth.uid() AS uid))";

function neu(k, v) {
  const [rolle, tabelle, art, ziel] = k.split("|");
  if (tabelle !== "pain_reports" || rolle === "anon" || art === "lesen") return v;
  if (art === "anlegen" || art === "upsert") return ziel === rolle ? v : "fehler 42501";
  if (art === "aendern" || art === "aendern_returning") return ziel === rolle ? v : "n=0";
  if (art === "loeschen") return "fehler 42501";
  if (art === "verschieben") return ziel.split(">")[0] === rolle ? "fehler 42501" : "n=0";
  throw new Error(`unbekannte Art: ${k}`);
}

if (modus === "--erwarte") {
  const vor = lies(a);
  const ergebnis = {};
  const jeGruppe = {};
  let geaendert = 0;
  for (const [k, v] of Object.entries(vor.ergebnis)) {
    const w = neu(k, v);
    ergebnis[k] = w;
    if (w !== v) {
      geaendert++;
      const [rolle, , art, ziel] = k.split("|");
      const g = `${rolle}|${art}|${art === "verschieben" ? (ziel.split(">")[0] === rolle ? "eigene" : "fremde") : ziel === rolle ? "selbst" : "fremd"}: ${v} -> ${w}`;
      jeGruppe[g] = (jeGruppe[g] ?? 0) + 1;
    }
  }
  // Kontrolle der Annahme „z = R ist das Konto selbst“: Kein Athletenkonto
  // durfte vorher einen Schmerzbericht fuer ein anderes Ziel anlegen.
  const athleten = ["athlet", "athlet_ohne", "freund_an", "freund_offen"];
  const verdacht = Object.entries(vor.ergebnis).filter(([k, v]) => {
    const [r, t, art, z] = k.split("|");
    return t === "pain_reports" && athleten.includes(r) && art === "anlegen" && z !== r && v === "n=1";
  });
  if (verdacht.length) { console.error(`Annahme verletzt: ${verdacht.map(([k]) => k).join(", ")}`); process.exit(2); }
  const regeln = vor.regeln.map((r) => {
    if (r.t !== "pain_reports") return r;
    if (r.p === "pain_reports_insert") return { ...r, q: null, w: SELBST };
    if (r.p === "pain_reports_update") return { ...r, q: SELBST, w: SELBST };
    return r;
  });
  const n = vor.regeln.filter((r) => r.t === "pain_reports" && /^pain_reports_(insert|update)$/.test(r.p)).length;
  if (n !== 2) { console.error(`Regeln: ${n} statt 2 pain_reports-Schreibregeln gefunden, Format der Aufnahme pruefen`); process.exit(2); }
  writeFileSync(b, JSON.stringify({ quelle: a, ergebnis, regeln, bestand: vor.bestand, gesamt: vor.gesamt }));
  for (const [g, m] of Object.entries(jeGruppe).sort()) console.log(`${g}  x${m}`);
  console.log(`Schluessel: ${Object.keys(ergebnis).length}; erwartet geaendert: ${geaendert}; Regeln ${vor.regeln.length} -> ${regeln.length} (2 Texte neu)`);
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
  const menge = (l) => new Set(l.map((r) => JSON.stringify(r)));
  const rs = menge(soll.regeln), ri = menge(ist.regeln);
  for (const r of rs) if (!ri.has(r)) fehler.push(`Regel fehlt: ${r}`);
  for (const r of ri) if (!rs.has(r)) fehler.push(`Regel unerwartet: ${r}`);
  if (ist.regeln.length !== soll.regeln.length) fehler.push(`Regeln: erwartet ${soll.regeln.length}, gemessen ${ist.regeln.length}`);
  for (const teil of ["bestand", "gesamt"])
    for (const k of new Set([...Object.keys(ist[teil]), ...Object.keys(soll[teil])]))
      if (ist[teil][k] !== soll[teil][k]) fehler.push(`${teil}.${k}: vorher ${soll[teil][k]}, nachher ${ist[teil][k]}`);
  for (const f of fehler.slice(0, 40)) console.log(`!!! ${f}`);
  console.log(`${alle.size} Schluessel verglichen, ${fehler.length} Abweichungen von der Erwartung`);
  process.exit(fehler.length ? 1 : 0);
}
console.error("Aufruf: --erwarte <vor.json> <erwartung.json> | --pruefe <erwartung.json> <nach.json>");
process.exit(2);
