// Mutanten fuer src/components/training/nachtrag.ts. Jede Mutante ersetzt GENAU EINE Stelle
// in einer Kopie (im Scratch), laesst scripts/test-nachtrag.mjs mit NACHTRAG_MODUL darauf laufen
// und sucht die vorhergesagten FAIL-Zeilen. Der Worktree wird nur gelesen.
// Aufruf: node mutanten.mjs <Worktree>
import { readFileSync, writeFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { join, resolve } from "node:path";

const worktree = resolve(process.argv[2]);
const hier = import.meta.dirname;
const quelle = readFileSync(join(worktree, "src/components/training/nachtrag.ts"), "utf8");
const test = join(worktree, "scripts/test-nachtrag.mjs");

function lauf(modul) {
  try {
    const out = execFileSync("node", [test], { env: { ...process.env, NACHTRAG_MODUL: modul }, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], maxBuffer: 1 << 24 });
    return { exit: 0, out };
  } catch (e) {
    return { exit: e.status ?? 1, out: (e.stdout ?? "") + (e.stderr ?? "") };
  }
}

// Grundlauf: die heile Kopie muss gruen sein.
writeFileSync(join(hier, "nachtrag-heil.ts"), quelle);
const heil = lauf(join(hier, "nachtrag-heil.ts"));
console.log(`Grundlauf (heile Kopie): exit ${heil.exit}, FAIL-Zeilen ${(heil.out.match(/^FAIL /gm) ?? []).length}`);

const M = [
  ["M1 Schluessel ohne Datum", "return `${dayId}:${logDate}`;", "return `${dayId}`;", ["Schluessel: gleicher Tag, anderes Datum"]],
  ["M2 Kennung erlaubt Schraegstrich", "/^[A-Za-z0-9_-]{1,64}$/", "/^[A-Za-z0-9_/-]{1,64}$/", ["Kennung: Schraegstrich"]],
  ["M2c Kennung erlaubt Punkt", "/^[A-Za-z0-9_-]{1,64}$/", "/^[A-Za-z0-9_.-]{1,64}$/", ["Kennung: zwei Punkte"]],
  ["M2b Kennung ohne Laengengrenze", "/^[A-Za-z0-9_-]{1,64}$/", "/^[A-Za-z0-9_-]+$/", ["Kennung: 65 Zeichen"]],
  ["M3 Person immer self", 'wer: a.targetPlayerId ?? "self",', 'wer: "self",', ["Person: Entwurf des Athleten (self) auf der Seite des Betreuers", "Person: Betreuer, eigener Entwurf"]],
  ["M4 heute ist das Datum der Seite", "heute: a.lage.heute,", "heute: a.logDate,", ["Seite steht unter dem alten Datum"]],
  ["M5 ohne Vorwoche", "if (a.lage.vorwoche) tage.push(a.lage.vorwoche);", "", ["Vorwoche: Entwurf der Vorwochen-Einheit wird auf der neuen angeboten"]],
  ["M6 Wunschdatum immer moeglich", "wunschdatumAb: a.lage.wunschdatumAb }];", 'wunschdatumAb: "2000-01-01" }];', ["Wunschdatum nicht moeglich"]],
  ["M7 immer Einzahl", 'n === 1 ? "Übung" : "Übungen"', '"Übung"', ["Wort: zwei entfernte Uebungen"]],
  ["M8 Titel", "Nicht gespeichertes Training vom ", "Nicht gespeichertes Training am ", ["Wort: Titel"]],
  ["M9 Zeile oben", " nachtragen`;", " eintragen`;", ["Wort: Zeile oben"]],
  ["M10 von immer", "const von = a.ausTag !== a.dayId ? kennungAusAdresse(a.ausTag) : null;", "const von = kennungAusAdresse(a.ausTag);", ["Adresse: Weitermachen, gleiche Einheit", "Adresse: Weitermachen in der Betreuer-Erfassung"]],
  ["M11 Datum ungeprueft", "|| !istKalenderdatum(a.datum)) return null;\n  const von", ") return null;\n  const von", ["Adresse: Datum kein Kalenderdatum", "Adresse: Datum mit Anhang"]],
  ["M12 Basis ungeprueft (Weitermachen)", "if (!BASEN.includes(a.basisPfad) || kennungAusAdresse(a.dayId) === null ||", "if (kennungAusAdresse(a.dayId) === null ||", ["Adresse: fremder Anfang"]],
  ["M12b Basis ungeprueft (Zu heute)", "if (!BASEN.includes(a.basisPfad) || kennungAusAdresse(ziel) === null) return null;", "if (kennungAusAdresse(ziel) === null) return null;", ["Zu heute: fremder Anfang"]],
  ["M13 Zu heute ohne von", "const ziel = kennungAusAdresse(a.von) ?? a.dayId;", "const ziel = a.dayId;", ["Zu heute: von der Einheit der neuen Woche gekommen", "Verwerfen unter altem Datum, von der neuen Woche gekommen"]],
  ["M14 Zu heute mit Wunschdatum", "return `${a.basisPfad}/${ziel}`;", "return `${a.basisPfad}/${ziel}?datum=x`;", ["Zu heute: enthaelt nie ein Wunschdatum"]],
  ["M15 Verwerfen auch unter heute", "if (!a.lage.wunschdatumGilt) return null;\n  return zuHeuteAdresse({ basisPfad: a.lage.basisPfad, dayId: a.dayId, von: a.lage.von });", "return zuHeuteAdresse({ basisPfad: a.lage.basisPfad, dayId: a.dayId, von: a.lage.von });", ["Verwerfen unter heute: nirgends hin"]],
  ["M16 Speichern auch ohne gesichertes Datum", "a.datumGesichert !== true", "a.datumGesichert === false", ["Speichern, Feld fehlt", "Speichern, Feld ist der Text"]],
  ["M17 Speichern behaelt von", "von: null });\n}\n\n/**\n * Soll der Hinweis", "von: a.lage.von });\n}\n\n/**\n * Soll der Hinweis", ["Speichern unter altem Datum, Datum gesichert"]],
  ["M18 Speichern auch unter heute", "if (!a.lage.wunschdatumGilt || a.datumGesichert", "if (a.datumGesichert", ["Speichern unter heute: kein Wechsel"]],
  ["M19 Hinweis trotz Eingabe", "a.angebot !== null && !a.hatEingabe", "a.angebot !== null", ["Zeigen: etwas eingetragen: nein"]],
  ["M20 gleiches Angebot immer", "a.schluessel === b.schluessel;", "true;", ["Gleich: anderer Entwurf"]],
  ["M21 Rueckfrage ohne Datum", "Die Eingaben vom ${formatDateShort(a.datum)} sind dann weg.", "Die Eingaben sind dann weg.", ["Wort: Rueckfrage nennt das Datum"]],
];

let abweichend = 0;
for (const [id, alt, neu, erwartet] of M) {
  const teile = quelle.split(alt);
  if (teile.length !== 2) {
    console.log(`${id}: die Stelle steht ${teile.length - 1}-mal im Quelltext (soll 1): ${alt.slice(0, 60)}`);
    abweichend++;
    continue;
  }
  const datei = join(hier, `nachtrag-${id.split(" ")[0]}.ts`);
  writeFileSync(datei, teile.join(neu));
  const r = lauf(datei);
  const fails = r.out.split("\n").filter((z) => z.startsWith("FAIL "));
  const fehlt = erwartet.filter((e) => !fails.some((z) => z.includes(e)));
  const ok = r.exit !== 0 && fehlt.length === 0;
  if (!ok) abweichend++;
  console.log(`${ok ? "ROT wie vorhergesagt" : "ANDERS"} ${id}: exit ${r.exit}, ${fails.length} FAIL-Zeilen${fehlt.length ? `, nicht rot geworden: ${JSON.stringify(fehlt)}` : ""}`);
}
console.log(`${M.length} Mutanten, ${abweichend} anders als vorhergesagt`);
process.exit(abweichend === 0 && heil.exit === 0 ? 0 : 1);
