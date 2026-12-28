# Implementation Plan — ath-9bs

## Task
Hat ein Athlet mit Einheiten-Plan ein Training nicht gespeichert, findet er es am nächsten Tag wieder und kann es unter dem richtigen Datum speichern.

## Context
- **HG 28.12.2026:** „Ja, als nächstes einplanen (Recommended)“. Gate A: HG 28.12.2026 „Freigeben (Recommended)“.
- **Ursache:** `src/lib/training/einheitDatum.ts` `datumDerEinheit`: Beim Einheiten-Plan ist das Datum einer noch nicht gesicherten Einheit „heute“. Der Entwurf liegt unter `atapp:draft:<wer>:<Tag>:<Datum>` (`TrainingDayView.tsx`, `draftKey`). Morgen fragt die Seite nach einem anderen Schlüssel.
- **Planprüfung 1** (standard: 5 a, 6 h), `evidence/ath-9bs/planpruefung-1.md`: eingearbeitet, F1 bis F11 stehen dort mit Zeilen.
- Speichern darf der Athlet unter gestern schon heute: `pruefeDatumDerEinheit` nimmt beim Einheiten-Plan jedes echte Datum bis heute.
- `src/lib/training/entwuerfe.ts` (ath-a13): Schlüssel lesen (`entwurfDatum`), echte Eingabe (`traegtEchteEingabe`), Frist von 7 Tagen. Keine zweite Antwort daneben.
- ath-a13: Der Entwurf von gestern zählt heute schon bei der Frage vor dem Abmelden und wird nach 7 Tagen gelöscht. Beides bleibt.
- ath-pz7.20 ändert `TrainingDayView.tsx` und meldet begonnene Übungen (Regel „Wiederhergestellter Entwurf: melden, wenn der Tag heute trainierbar ist“).
- **Nicht dabei:** Wochentags-Pläne (dort ist das Datum fest, der Entwurf wird gefunden); Neugestaltung der Seite.

## Overall goal
Was ein Athlet eingetippt hat, geht nicht verloren, nur weil Mitternacht war.

## Regeln
1. **Angeboten, nicht aufgezwungen.** Öffnet jemand eine noch nicht gesicherte Einheit und liegt auf dem Gerät ein Entwurf mit echter Eingabe für dieselbe Person und denselben Tag unter einem früheren Datum, steht oben ein Hinweis: „Nicht gespeichertes Training vom 27.12.“ mit „Weitermachen“ und „Verwerfen“. Wer nichts davon tippt, trainiert heute normal.
2. **Weitermachen** öffnet dieselbe Einheit unter dem alten Datum. Gespeichert wird unter diesem Datum: Das Training war gestern.
3. **Verwerfen** löscht nur diesen Entwurf, nach der Rückfrage, die es beim Verwerfen schon gibt.
   Solange das alte Datum gilt, steht oben sichtbar „Training vom 27.12. nachtragen“ mit „Zu heute“ (F3).
4. Trägt der Entwurf von heute schon echte Eingabe, erscheint der Hinweis nicht. Bei mehreren alten Entwürfen gilt der jüngste; nach dem Verwerfen erscheint der nächste, nach dem Speichern keiner (Regel 5).
5. Ist die Einheit inzwischen gesichert (auch durch einen Betreuer, auch auf einem anderen Gerät), gilt deren Datum. Der alte Entwurf wird dann nicht angeboten. Grenze, benannt.
6. Nichts wird still umdatiert, zusammengeführt oder gelöscht. Hat ein Betreuer inzwischen eine Übung entfernt, sagt der Hinweis: „Eingaben zu 1 inzwischen entfernten Übung kommen nicht zurück.“ Liegt nur dazu etwas vor, gibt es kein Angebot, und der Entwurf bleibt unberührt (F5).
7. **Eine gesicherte Einheit behält ihr Datum.** Speichern unter einem anderen Datum wird abgelehnt: „Diese Einheit ist inzwischen unter dem 28.12. gespeichert. Deine Eingaben stehen noch hier.“ Das schließt eine Lücke, die es heute schon gibt, wenn eine Seite über Mitternacht offen bleibt (F1).
8. **Fortlaufende Pläne** (jede Woche neue Einheiten): Am Montag steht der Hinweis auf der gleich nummerierten Einheit der neuen Woche und öffnet die Einheit der Vorwoche (F2). **HG 28.12.2026: „Ja, auch über die Woche (Recommended)“.**

Grenzen, benannt: Vor „Weitermachen“ sperrt der alte Entwurf keine Übung; ein ganz neu angelegter Tag bietet nichts an; ein Entwurf, an dem spät weitergetippt wurde, bleibt etwas länger liegen, als er angeboten wird.

## Agent tasks
### Backend
1. `lib/training/entwuerfe`: reine Funktion „jüngster früherer Entwurf mit echter Eingabe“ (Einträge, Person, Tag, Datum der Seite), mit Test und allen Gegenproben aus F11. Sie bekommt die zulässigen Tage, die heutigen Übungen und die Angabe „Wunschdatum möglich“. Eine Grenze für Angebot und Wunschdatum, einmal gerechnet: weniger als 7 Berliner Tage (F6).
2. `lib/training/einheitDatum`: `datumDerEinheit` nimmt wahlweise ein gewünschtes Datum an. Es gilt nur beim Einheiten-Plan, nur ohne gesichertes Datum, nur als echtes Datum vor heute innerhalb derselben Grenze, nicht vor Planbeginn und bei fortlaufenden Plänen nicht vor der Woche der Einheit (F10). Sonst wie bisher. Kein Fehler, kein leerer Bildschirm.
3. `pruefeDatumDerEinheit`: Regel 7, vor dem ersten Schreiben. Die Meldung begonnener Übungen (ath-pz7.20) darf daran nicht scheitern. `coreSave` gibt als Feld zurück, ob das Datum der Einheit gesichert ist (F8).
4. `lib/trainingDay.buildTrainingDay` reicht das Wunschdatum durch und liefert „Wunschdatum möglich“ (Einheiten-Plan, ungesichert; F4) sowie die Vorwochen-Einheit (Regel 8); alle Abfragen, die am Datum hängen (Sätze, Notizen, letzte Werte), folgen ihm. Zeile in `ARCHITEKTUR.md` im docs-Durchgang.
### Frontend
1. `training/[dayId]` und `admin/live/[dayId]` lesen das Wunschdatum aus der Adresse und reichen es weiter; `key` nach Tag und Datum, damit nichts vom anderen Datum stehen bleibt (F7). Alle Wechsel mit `router.replace` (F3).
2. `TrainingDayView`: Hinweis nach Regel 1 mit den vorhandenen Bausteinen und Farben, im normalen Ablauf der Seite, kein neues Blatt. Mindestens 44 px hohe Tasten, bei 375 px Breite ohne Überlauf, hell und dunkel. Auch vor dem Start im Trainingsmodus sichtbar. Skills `design-system` und `ladezeit`; keine zusätzliche Runde zum Server.
3. Nach dem Speichern oder Verwerfen eines alten Trainings führt der Weg zurück auf die Einheit ohne Wunschdatum, nach dem Speichern nur, wenn das Datum gesichert ist.
### Storage
Not needed for this task.
### Critical
Review depth: standard.
Look at:
- Die Adresse kann jeder von Hand ändern: Welche Daten liest und schreibt die Seite dann, für Athlet und Betreuer?
- Kein Entwurf wird unter einem falschen Datum gespeichert, überschrieben oder still gelöscht; auch nicht beim Zurückgehen, Neuladen oder bei zwei Tabs.
- Aufräumen nach 7 Tagen und Abmelden sehen den Entwurf weiter wie heute.
- Zusammenspiel mit ath-pz7.20: Ein altes Training sperrt heute, solange es ungespeichert ist, und die Sperre fällt nach Speichern oder Verwerfen.
- Zählung der Woche und „letztes Training“ bei einem nachträglich unter gestern gespeicherten Training.
### Device check
Vom Lead im Browser gemessen, Athlet (375 und 393 px, hell und dunkel) und Betreuer (iPad quer): Entwurf von gestern → Hinweis; Weitermachen → Sätze da, Datum gestern; Speichern → unter gestern in der Datenbank, Entwurf weg; Verwerfen → nur dieser Entwurf weg; ohne Antippen → Training von heute, alter Entwurf bleibt; Wunschdatum von Hand auf morgen, vor 30 Tagen und Unsinn → heute; „Zurück“ und Neuladen nach dem Verwerfen; Betreuer speichert dazwischen, dann der Athlet → abgelehnt, Eingaben noch da; Montag mit Training vom Sonntag.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`.

## Controls per layer
- **Regel:** `test-entwuerfe.mjs` und `test-einheit-datum.mjs` mit Gegenproben. **Seite:** Browser-Messung. **Daten:** Lesen der gespeicherten Zeilen nach der Messung.

## Sequencing
Nach ath-pz7.20 (gleiche Datei). Backend, frontend, critical, Messung, docs.

## Acceptance criteria
- [ ] Ein gestern nicht gespeichertes Training lässt sich heute öffnen und wird unter gestern gespeichert.
- [ ] Wer heute neu beginnt, wird davon nicht gestört; der alte Entwurf bleibt bis zum Verwerfen oder bis zur Frist.
- [ ] Ein ungültiges oder zu altes Wunschdatum zeigt die Einheit wie bisher.
- [ ] Gespeichert wird nur unter dem Datum, unter dem die Einheit schon steht; Eingaben gehen dabei nicht verloren.
- [ ] Wer unter einem alten Datum arbeitet, sieht das deutlich und kommt mit einem Tipp zu heute.
- [ ] Wochentags-Pläne verhalten sich unverändert.
- [ ] tsc, alle Testskripte und next build grün; die Seite lädt mit gleich vielen Runden wie vorher.
