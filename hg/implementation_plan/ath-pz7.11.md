# Implementation Plan — ath-pz7.11

Stand: 30.12.2026, nach Planprüfung critical 1 (concerns, 11 Befunde, eingearbeitet), freigegeben (Gate A).

## Task
Die Seite Übungen (`/admin/exercises`) nach dem abgenommenen Entwurf neu bauen: links Suche, sieben Zeichen als Filter und die Liste, rechts die gewählte Übung, immer offen und direkt änderbar.

## Context
- HG 25.12.2026: Version A abgenommen, mit Fachwörtern. HG 30.12.2026: in Sprint 4. Regeln: `bd show ath-pz7.11`.
- Entwurf: `.lokal/aus-team-init/uebungen` im Haupt-Checkout (`kern.js`, `daten.js`, `ueb.css`), Fassung a. Nicht in git.
- Zeichen: `src/lib/plans/zeichen.ts` ist die eine Stelle (`artDerUebung`, `MOEGLICHE_ARTEN`). Je Übung lassen sich Ganzkörper und Mobility heute nicht ableiten.
- `category === "strength"` steuert RIR/RPE, Gewichtsvorschlag und e1RM (`day.ts`, `zielgewicht.ts`, `trainingDay.ts`, `e1rmNachTausch.ts`, `TrainingDayView.tsx`). `body_region` liest nur `zeichen.ts`.
- `muscle_group` steuert Aufwärmsätze (`trainingDay.ts:576`): Nur die Beschriftung wird „Schwerpunkt“, vorhandene Werte bleiben unverändert.
- Löschen: Zeilenregel 0144 und `exercise_in_use` (acht Tabellen). Zusätzlich sperrt die Aktion auch Admins, sobald ein Athlet die Übung gemacht oder heute begonnen hat (`lib/blocks/belegung.ts`). Alle Verweise löschen kaskadierend.
- Vorhandener Fehler im Weg: `saveExercise` setzt `is_standard` bei jedem Ändern zurück, das Formular kennt das Feld nicht.
- Aufwärmen ist eine Platzierung, keine Eigenschaft der Übung (0106). Eine Übung der Kategorie `warmup` im Hauptteil bekommt heute Wiederholungen, kg und RPE.
- Die Bibliothek gilt für alle Vereine: Ein Artwechsel ändert für jeden Athleten, wie seine alten Einträge gelesen werden.
- 0056 hat `body_region` bei allen Übungen vorbelegt, auch ohne Kraft.
- Muster für sofortiges Speichern und Rückgängig: `lib/gruppen/warteschlange.ts` (ath-pz7.12).
- Migration: 0178 ist die nächste freie Nummer; die Vergabe im Sprint macht der Lead.
- Ledger: N 175/60 · G 128/15, von HG am 30.12.2026 auf den 31.12. verschoben (ath-9b1).
- GitHub-Tests ruhen bis Januar 2027; bis dahin zählen lokale Prüfungen.

## Overall goal
Ein Betreuer findet jede Übung in Sekunden, ändert sie ohne Speichern-Knopf und sieht sofort, was der Athlet dann einträgt. Kein Wert geht verloren.

## Agent tasks
### Storage
- Migration 0178: `body_region` erlaubt zusätzlich Ganzkörper. Mobility ist die vorhandene Kategorie `warmup`. Keine neue Spalte, keine Umschreibung vorhandener Zeilen.
- Lesefunktion „In Vorlagen“: Anzahl aller Vorlagen mit dieser Übung, Namen nur der für den Aufrufer lesbaren. Alternativen und Aufwärmvorlagen zählen mit, Namen filtert `can_read_template`. Anzahl und Löschgrund für alle Übungen in einer Abfrage, Namen erst beim Öffnen. Nur Betreuerrollen; Lebendprobe gegen alle Rollen, dazu private Vorlage eines Kollegen, Vorlage eines fremden Vereins, öffentliche Vorlage.
- Zählabfrage ohne Platzhalter: Übungen je `category`, `body_region`, `iso_type`; Kraft ohne Region; doppelte Namen; `warmup`-Übungen im Hauptteil; Overcoming-Sätze mit Gewicht (Abfragen im Prüfbericht). Rückweg: was mit Zeilen geschieht, die die neuen Werte schon tragen.
### Backend
- `zeichen.ts`: Art einer Übung in beide Richtungen (Zeichen ↔ Felder), samt `MOEGLICHE_ARTEN` und Testfall. Sprung/Wurf und Lauf/Rad/Gerät sind Unterwahlen. Mobility = `warmup` und zählt im Hauptteil für das Zeichen der Einheit.
- Die Unterwahl „Mit Sätzen | Nur abhaken“ entfällt: Im Aufwärmteil wird abgehakt, im Hauptteil eingetragen, wie heute bei jeder Art.
- Mobility im Hauptteil: Wiederholungen oder Sekunden, kein kg, kein RPE, kein e1RM, keine Pausenuhr. Schon eingetragene Werte bleiben sichtbar.
- **Welche Angaben je Art gelten**, steht einmal in `lib/`. Beim Artwechsel schreibt die Aktion die nicht geltenden auf leer (Vorgaben, Unilateral, Isometrie, Region), in einem Update. Rückgängig stellt sie wieder her.
- Alle Leser von `category` und `body_region` mechanisch suchen, auch Ausschlusslisten, Wörterbücher und Sortierlisten: `isStrengthType` in `TrainingDayView`, `CATEGORY_WORD`, `ExerciseOptions.ORDER`, Aufwärm-Katalog beider Editoren, Vorgaben in `templates/actions.ts`, CSV. Je Leser im Bericht die Folge.
- Übung mit Einträgen: Ein Wechsel, der die Felder des Athleten ändert, nach Entscheidung 1.
- „Athlet trägt ein: …“ aus `fieldsFor`, `effortMode` und `versuchArt` ableiten; keine zweite Regel. Der Satz nennt Aufwärm- und Hauptteil und, wo sie sich unterscheiden, die Erfassung im Vollbild.
- Overcoming: `fieldsFor` bekommt `iso_type` und fragt nur Sekunden ab, einseitig und beidseitig. Trägt ein Satz schon ein Gewicht, bleibt das kg-Feld für ihn sichtbar, und eine Korrektur der Sekunden ändert es nicht.
- Suche und Ähnlichkeit als reine Regel: Umlaut, ß, Bindestrich, x/×, Leerzeichen, Mehrzahl; deutsche Wörter finden Fachwörter; „Meintest du“ mit höchstens drei Treffern.
- Aktion: feste Liste erlaubter Bedienelemente mit ihren Spalten, Rolle, Prüfung je Wert. Das Update trägt den bekannten alten Wert; 0 Zeilen heißt Konflikt, auch bei Rückgängig. `is_standard` bleibt unberührt.
- Name und Schwerpunkt sind Pflicht wie heute. Textfelder schreiben beim Verlassen und beim Verlassen der Seite.
- Löschen nach HGs Regel vom 25.12.: Unbenutzte Übungen ohne Rückfrage, mit Rückgängig (gleiche Kennung). Benutzte nur der Admin, mit Rückfrage, die Vorlagen und Pläne zählt, ohne Rückgängig. Gemachte oder heute begonnene niemand, wie heute.
- `exerciseTags`/`exerciseLabel` bekommen den Empfänger: Betreuer lesen Fachwörter, Athleten die deutschen.
- Alle Übungen über `selectAll` laden; ein Lesefehler heißt „nicht geladen“.
- CSV: dieselben Spalten wie heute, `warmup` wird nicht mehr still zu Kraft, Kraft ohne Region landet sichtbar unter „unklar“. Weiter nur Admin.
- Testskripte und Zeilen in `ARCHITEKTUR.md`.
### Frontend
- Skills `design-system`, `bewegung`, `ladezeit`. Kein neuer Entwurf.
- `ExercisesManager` ersetzen; CSV-Einlesen als Menüpunkt mit dem heutigen Dialog.
- Übungen mit Art „unklar“ (Kraft ohne Region) sind sichtbar und filterbar, nie still einem Zeichen zugeordnet.
- Fachwörter in der Betreuer-Oberfläche; Athletentexte nach Entscheidung 2.
- Die linke Leiste ändert ath-pz7.5, nicht diese Aufgabe.
- Handy und iPad hochkant sind nicht gestaltet: bedienbar ohne Überlauf.
### Critical
Review depth: standard — Schemaänderung und neue Lesefunktion, keine Gesundheitsdaten.
Look at:
- Leser von `category` und `body_region` — auch Ausschlusslisten; keiner behandelt Mobility als Kraft oder fällt auf einen stillen Ersatzwert.
- `fieldsFor` bei Overcoming — alte Einträge mit Gewicht bleiben sichtbar und unverändert.
- Lesefunktion „In Vorlagen“ — keine Namen fremder privater Vorlagen.
- Löschen — benutzte Übungen sind für jede Rolle so geschützt wie heute.
- Artwechsel — kein Rest der alten Art gelangt in einen Plan oder zum Athleten; Übungen mit Einträgen nach Entscheidung 1.
- Sofort speichern — ein gescheitertes Schreiben sieht nie gespeichert aus; zwei Betreuer überschreiben einander nur im selben Feld.
- Aufzählung im Bericht, was die alte Seite konnte und wo es geblieben ist.
### Device check
Lanes: web, Port vergibt der Lead.
Start data: Demobestand; je eine Übung ohne Region, eine in einer Vorlage, eine unbenutzte.
Steps (iPad quer, danach Desktop):
  1. Übungen öffnen → Liste nach Art, rechts eine Übung offen.
  2. „einseitig“ suchen → Übungen mit „Unilateral“ erscheinen.
  3. Einen Namen mit Tippfehler suchen → „Meintest du“ mit höchstens drei Vorschlägen.
  4. Unbenutzte Übung auf Mobility stellen, dann „Rückgängig“ → alle Angaben stehen wieder da.
  5. Isometrisch, Overcoming wählen → „Athlet trägt ein“ nennt nur Sekunden.
  6. Name ändern, neu laden → der neue Name steht da.
  7. „Rückgängig“ → der alte Name, auch nach Neuladen.
  8. Als Athletiktrainer eine Übung aus einer Vorlage löschen wollen → nicht möglich, das Menü nennt den Grund.
  9. Unbenutzte Übung löschen → verschwindet, „Rückgängig“ holt sie zurück.
  10. Als Athlet eine Overcoming-Übung öffnen → nur Sekunden, kein Gewicht; ein alter Satz mit Gewicht zeigt es weiter. Einseitig ebenso.
  11. Handy → kein waagerechter Überlauf.
### Documentation
`ARCHITEKTUR.md` (Art der Übung, Suche, „Athlet trägt ein“), `docs/aenderungen.md`, `docs/grosses-update.md` (0178: Reihenfolge, Zählabfrage, Rückweg).

## Controls per layer
- **Datenbank:** Lebendprobe je Rolle fängt eine zu offene Lesefunktion; `test-migrations` fängt eine fehlerhafte Prüfregel.
- **Regel:** Testskript für Zeichen in beide Richtungen fängt verlorene Angaben; Suchfälle mit kaputter Fassung fangen eine Suche, die alles oder nichts findet.
- **Aktion:** Tests für falsche Rolle, 0 Zeilen und unberührtes `is_standard`, unbekanntes Feld, leeren Namen und Konflikt bei Rückgängig.
- **Bild:** nur device. Echtes iPad bleibt offen (ath-pz7.22).

## Sequencing
storage → backend → frontend → critical (Diff) → device → docs. Migration vor dem Code.

## Acceptance criteria
- [ ] Die Seite entspricht dem Entwurf auf iPad quer und Desktop, hell und dunkel.
- [ ] Jede Übung hat genau eine sichtbare Art oder steht ausdrücklich unter „unklar“.
- [ ] „Athlet trägt ein“ stimmt mit der Trainingsseite des Athleten überein.
- [ ] Alles, was die alte Seite konnte, geht noch oder ist im Bericht mit Grund genannt.

## Gate A decisions
HG 31.12.2026 (Dialog): alle Empfehlungen übernommen. **Gate A: freigegeben von HG am 31.12.2026**. Die Empfehlungen unten sind damit die Entscheidungen.
1. Eine Übung hat schon Einträge von Athleten, und ihre Art wird umgestellt (etwa Kraft auf Lauf). Alte Einträge würden dann falsch gelesen, auch in anderen Vereinen. Empfehlung: Solche Wechsel sperren und „Als neue Variante kopieren“ anbieten; Wechsel zwischen Unter-, Ober- und Ganzkörper bleiben frei.
2. Sieht auch der Athlet „Yielding/Overcoming“? Empfehlung: Nein, er behält „haltend/überwindend“.
3. Rad und Gerät: Der Entwurf sagt „Puls-Zone und Gefühl“, der Athlet trägt heute Distanz, Dauer, Tempo und RPE ein. Empfehlung: Felder lassen, der Satz nennt das Tatsächliche.
4. Vorhandene Aufwärmübungen heißen künftig Mobility, die Unterwahl „Mit Sätzen | Nur abhaken“ entfällt. Im Hauptteil fragt die App dafür kein kg und kein RPE mehr. Empfehlung: ja.
