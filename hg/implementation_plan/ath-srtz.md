# Implementation Plan — ath-srtz

Stand: 30.12.2026, nach Planprüfung critical 1 (concerns, 11 Befunde, eingearbeitet), freigegeben (Gate A).

## Task
Wer eine Einheit kopiert, bekommt sie vollständig: Aufwärm-Kennzeichen, Haltevorgaben, Winkel, Supersätze, Alternativen und Name der Einheit gehen auf keinem Kopierweg mehr still verloren. Notizen eines Athleten gelangen dabei nie zu einem anderen.

## Context
- Befund: `bd show ath-srtz` (Klasse a). HG 30.12.2026: jetzt in Sprint 4, vor den Vorlagen.
- Bestand vom 30.12.2026 (gelesen, nichts ausgeführt): Die beiden Übungstabellen teilen 24 Nutzspalten; nur `is_key` gibt es allein im Plan. Keine SQL-Funktion kopiert.
- Kopierwege in `admin/plans/actions.ts`: `kopiereTage`, `createDayTemplateFromPlanDay`, `applyDayTemplateForRoster`; `admin/blocks/`: `copyBlockWeek`, `uebernehmenSchritte`, `zieleSchreibenSchritte`; `lib/rollingPlan.ts`; `admin/templates/actions.ts`: `copyTemplateDay`, `copyDayExercises`, `createPlansFromWeekTemplate`, `createPlansFromBlockTemplate`, `savePlanAsBlockTemplate`; `lib/plans/applyTemplate.ts`; `lib/plans/warmup.ts` und `insertWarmupIntoTemplateDay`.
- Übungsspalten vollständig sind heute nur `applyTemplateToDayId`, `zieleSchreibenSchritte`, `copyDayExercises`. Name der Einheit und Tagesnotiz fehlen auch dort teils.
- Bewusst weggelassen ist laut Kommentar nur: `is_key` und Übungsnotiz beim Speichern eines Plantags als Vorlage.
- Alternativen werden über `sort_order` wieder zugeordnet, und nichts erzwingt eindeutige Werte: Eine Alternative landet nach „Übung löschen, neue anlegen, Tag kopieren“ an der falschen Übung (per Probe belegt); haben beide dieselbe Alternative, bricht das Kopieren halb ab.
- `group_key` wandert beim Kopieren mit. In Vorlagen treffen Ändern und Auflösen deshalb jede Kopie, die der Trainer schreiben darf (ath-fd5r); für Pläne begrenzt ath-yjo.1 es auf den Plan, dort aber über alle Wochen.
- `savePlanAsBlockTemplate` schreibt Tages- und Übungsnotiz eines Athleten in die Vorlage, `createPlansFromBlockTemplate` von dort in fremde Pläne; der Vorlagen-Editor zeigt sie nicht (eigener Befund, Klasse a, hier behoben).
- Zieltage legen auch `doCopyWeek` und `duplicateTemplate` an.
- Mitgenommen: ath-xrmd (S, Lücken des Prüfskripts).
- Grundlage für den Test: `scripts/test-zeichen-kopierwege.mjs` zwingt jedes Einfügen in eine benannte Liste.
- Klasse a, daher von der Grenze der Mängelliste nicht betroffen.

## Overall goal
Eine Kopie ist gleich dem Original, bis auf das, was ausdrücklich in einer Liste mit Grund ausgenommen ist.

## Agent tasks
### Storage
not needed for this task.
### Backend
- **Eine** Spaltenliste je Tabelle in `lib/` (Übung, Tag), dazu die ausdrücklichen Ausnahmen je Richtung mit Grund. Alle Kopierwege nehmen sie.
- **Eine** reine Funktion, die aus gelesenen Quellzeilen die Zielzeilen baut: Übungen, Gruppen, Alternativen. Zuordnung der Alternativen über vorab vergebene Kennungen, nicht über `sort_order`.
- Jeder Zieltag bekommt eigene Gruppenschlüssel. Ändern und Auflösen wirken nur an **einem Tag**, in Plänen und Vorlagen: Der Editor schickt die Kennungen der Mitglieder, der Server prüft, dass sie an einem Tag liegen und den Schlüssel tragen. Das trennt auch schon verknüpfte Kopien.
- Zielzeilen werden neu von 0 an nummeriert. Ein Fehler bei den Alternativen ist ein Fehler, nie nur ein Protokolleintrag.
- Tagesangaben je Richtung in einer Liste, jede Spalte als „kopiert“, „Position“ oder „Ausnahme mit Grund“:
  - Plan → Plan (immer derselbe Athlet): Name, Notiz, Pausenhinweis, Uhrzeit; beim Ersetzen auch das Leere.
  - Plan → Vorlage: Name; **keine** Tagesnotiz, **keine** Übungsnotiz.
  - Vorlage → Plan: Name, Herkunft (`template_id`); keine Tagesnotiz. Eigene Notiz und Uhrzeit des Zieltags bleiben. „Nur Lücken“ und „Übernehmen“ ändern vorhandene Namen nicht.
  - Vorlage → Vorlage: Name, Notiz, Spieltag-Abstand (`md_offset`).
- Zeichen bleibt bei `kopierteWahl` und `schreibeWahlen`. Tagesangaben erst nach den Übungen schreiben.
- Ist eine Quelle nicht vollständig lesbar, wird nichts geschrieben: `createPlansFromWeekTemplate`, `createPlansFromBlockTemplate` und `savePlanAsBlockTemplate` legen heute dann leere Pläne oder Vorlagen mit Erfolgsmeldung an (Fund aus der Prüfung zu ath-1cxe).
- Nie kopiert: Kennung, Anlagezeit, `logged_date`; Datum und Woche werden neu gerechnet. Anpassungen beim Eintragen (Sätze, RPE, weglassen) gewinnen weiter.
- Aufwärmteile: Notiz, Gruppen und Alternativen mitnehmen.
- Sperren für erfasste und begonnene Tage bleiben, wo sie sind; keine Umstellung der Reihenfolge von Prüfen und Schreiben.
### Frontend
`PlanEditor`, `TemplateEditor`, `GroupBlock`: Kennungen der Gruppenmitglieder mitschicken. Kein neues Aussehen.
### Critical
Review depth: standard — zwölf und mehr Schreibwege, keine Rechteänderung.
Look at:
- Vollständigkeit der Wege — mechanisch gesucht: jedes Einfügen in die beiden Tages-, Übungs- und Alternativentabellen nimmt die gemeinsame Liste.
- Alternativen — richtige Übung auch bei doppeltem `sort_order`.
- Gruppenschlüssel — Original und Kopie sind unabhängig, Übungen einer Gruppe bleiben zusammen.
- Notizen — keine Notiz eines Athleten gelangt in eine Vorlage oder in den Plan eines anderen, auch nicht aus schon vorhandenen Vorlagen.
- Sperren — kein erfasster oder begonnener Tag wird durch die Umstellung überschreibbar.
- `overrides` in `applyTemplate` und `zieleSchreibenSchritte` — gewinnen weiter.
### Device check
Lanes: web, Port vergibt der Lead.
Start data: Plan mit einer Woche: Aufwärmübung, Supersatz mit Alternative, exzentrische Übung mit Tempo, isometrische mit Winkel, benannte Einheit mit Notiz; dazu eine Blockvorlage, deren Wochen sich einen alten Gruppenschlüssel teilen.
Steps (Desktop):
  1. Woche in die nächste kopieren → alle Angaben stehen dort.
  2. Supersatz in der Kopie auflösen → im Original besteht er noch.
  3. In der alten Blockvorlage den Supersatz in Woche 3 ändern → die anderen Wochen bleiben.
  4. Plan als Blockvorlage speichern, daraus einen Plan für einen anderen Athleten anlegen → alle Angaben stehen dort, die Notizen nicht.
  5. Als Athlet die kopierte Einheit öffnen → Aufwärmen getrennt vom Hauptteil, Winkel und Tempo sichtbar, Alternative wählbar.
### Documentation
`ARCHITEKTUR.md` (eine Stelle fürs Kopieren; die Zeile, die `copyDayExercises` „einzige Stelle“ nennt, berichtigen), `docs/aenderungen.md`, `docs/fehlerarchiv.md` („Halb umgestellt“).

## Controls per layer
- **Spalten:** Test vergleicht die Liste mit den Migrationen; eine neue Spalte ohne Eintrag oder Ausnahme macht ihn rot. Gegenprobe mit entfernter Spalte.
- **Wege:** `test-zeichen-kopierwege` erweitert; ein Einfügen an der gemeinsamen Funktion vorbei wird rot. Geprüft je Einfügestelle, nicht je Funktion, mit Alternativentabellen und Abfragen in Variablen; Selbsttest je Lücke. Grenze: sieht kein `.rpc`.
- **Sperren und Anpassungen**, vor dem Umbau festgehalten: `uebernehmenSchritte` lässt einen belegten Zieltag unberührt; „nur begonnen“ für `applyDayTemplateForRoster` und `vorlageAnwenden`; Sätze, RPE, RPE entfernt, gestrichene Übung, auch im Supersatz.
- **Verhalten:** Je Weg ein Lauf gegen die Attrappe mit vollständiger Quelle, Vergleich Feld für Feld, auch mit doppeltem `sort_order`. Die Attrappe erzwingt die Eindeutigkeit der Alternativen wie die Datenbank.
- **Echte Datenbank lokal:** nur die Wege im Gerätetest; die übrigen sind dort nicht belegt.

## Sequencing
Setzt auf dem Zweig von ath-rvze auf (gleiche Datei). Erst ein Verhaltenstest je Weg für das, was heute richtig ist (eigener Commit, damit der Umbau daran gemessen wird) → backend → frontend → critical (Diff) → device → docs.

## Acceptance criteria
- [ ] Auf jedem Kopierweg kommt jede Nutzspalte an oder steht mit Grund in der Ausnahmeliste.
- [ ] Supersätze und Alternativen kommen auf jedem Weg an der richtigen Übung an.
- [ ] Eine Änderung am Supersatz einer Kopie verändert das Original nicht.
- [ ] Erfasste und begonnene Tage sind so geschützt wie vorher.

## Gate A decisions
HG 31.12.2026 (Dialog): alle Empfehlungen übernommen. **Gate A: freigegeben von HG am 31.12.2026**. Die Empfehlungen unten sind damit die Entscheidungen.
1. Notizen aus dem Plan eines Athleten: Heute landen sie über die Blockvorlage bei anderen Athleten. Empfehlung: Notizen gehen nie in eine Vorlage, und vorhandene Tagesnotizen in Vorlagen werden nicht mehr übernommen.
2. Supersatz ändern wirkt heute in einem Plan auf alle Wochen, künftig nur auf den einen Tag. Empfehlung: ja, das passt zum neuen Entwurf („zuerst nur diese Woche“).
3. Schon beschädigte Kopien (fehlendes Kennzeichen, Winkel) lassen sich nicht zuverlässig reparieren, die Herkunft ist meist nicht gespeichert. Empfehlung: nicht reparieren.
