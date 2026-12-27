// Probe (critical, ath-pz7.16 Runde 1a): Was steht nach dem Speichern einer
// KORREKTUR an einem alten Tag, der mit der Plan-Übung trainiert wurde, wenn
// der Athlet später in einer anderen Woche eine Alternative gewählt hat?
// Rein, ohne Datenbank: dieselben Funktionen, die buildTrainingDay,
// coreSave (wahlNachEintrag) und waehleUebung (umzugAmTag) rufen.
// Aufruf: node korrektur-alter-tag.mjs <worktree>
import { readFileSync } from "node:fs";
import { join, resolve } from "node:path";
import Module, { createRequire } from "node:module";

const root = resolve(process.argv[2]);
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");
Module._extensions[".ts"] = (m, datei) =>
  m._compile(
    ts.transpileModule(readFileSync(datei, "utf8"), {
      fileName: datei,
      compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true },
    }).outputText,
    datei
  );

const { gewaehlteUebung, wahlNachEintrag } = require(join(root, "src/lib/training/uebungswahl.ts"));
const { umzugAmTag, wertDesEintrags } = require(join(root, "src/lib/training/e1rmNachTausch.ts"));

const BD = "bankdruecken", CP = "chestpress";
// Woche 1, Slot s1 (Plan BD, Alternative CP): mit BD trainiert, keine Slot-Wahl.
const saetze = [{ weight: 80, reps: 5, rpe: null }, { weight: 80, reps: 5, rpe: null }];
const v = wertDesEintrags(saetze);
console.log("e1RM der alten Saetze:", v);
const werteVorher = [{ exercise_id: BD, wert: v }];

// Woche 3: Athlet waehlt im Slot s3 Chestpress (Zeile in exercise_selections).
// Jetzt oeffnet er Woche 1 zur Korrektur. buildTrainingDay:
const angezeigt = gewaehlteUebung([BD, CP], null, [{ exerciseId: CP, at: "2026-12-20T10:00:00Z" }]);
console.log("Seite zeigt fuer den alten BD-Tag:", angezeigt);

// Er korrigiert eine Wiederholung und speichert; exercise_id des Eintrags = angezeigt.
const wahl = wahlNachEintrag({ planUebung: BD, alternativen: [CP], slotWahl: null, eingetragen: angezeigt });
console.log("coreSave haelt als Wahl fest:", wahl);

// waehleUebung(alt = BD, neu = CP) -> planeUmzug -> umzugAmTag fuer den Tag
const schritte = umzugAmTag({
  art: "wahl", alt: BD, altZaehlt: true, neu: CP, neuZaehlt: true,
  zaehlt: () => true,
  eintrag: { kandidaten: [BD, CP], saetze },
  andere: [],
  werte: werteVorher,
});
console.log("Umzug des Maximalwerts am alten Tag:", JSON.stringify(schritte));
// Danach schreibt coreSave den e1RM des Eintrags unter CP (delete+insert).
