# Implementation Plan — ath-pz7.20

## Task
Mit dem ersten eingetragenen Satz meldet das Gerät „Training läuft“. Betreuer können den Tag bis Tagesende (Berlin) nicht leeren, überschreiben oder löschen. Verwirft der Athlet das Training, fällt die Sperre sofort weg. Behebt ath-kay.

## Context
- **HG 27.12.2026:** „Beginn beim ersten Satz melden“, bis Tagesende; ohne Netz fehlt der Schutz (benannt). **HG 28.12.2026:** „Sperre fällt sofort weg (Recommended)“; ohne Netz bis Tagesende. **Nachtlauf:** „Ja, nach der Gegenprüfung (Recommended)“; Gate B bei HG.
- **Eine Antwort, eine Stelle:** `src/lib/blocks/belegung.ts` (`tagesBelegung`, `erfasst`) sagt, ob ein Tag gesperrt ist; alle Lösch- und Überschreibwege fragen sie. Die Anzeige im Block kommt aus `block_week_cells.has_logs` (0157), sie muss dasselbe sagen.
- Die Sätze liegen bis „Training speichern“ nur im Browser (`TrainingDayView.tsx`, Entwurf).
- **HG 28.12.2026 (Dialog), Frage F4:** „Nur begonnene sperren (Recommended)“: Übungen mit eingetippten Sätzen sind gesperrt, alle anderen kann der Betreuer weiter tauschen und entfernen. Umsetzung: Festlegung 11.
- **Planprüfung** (critical, deep, concerns, 13 Befunde, `evidence/ath-pz7.20/planpruefung-1.md`): übernommen im Abschnitt „Festlegungen“ unten; er gilt vor den Aufgaben, wo beide sich widersprechen.
- **Nicht dabei:** Betreuer, die stellvertretend eintragen, melden keinen Beginn. Anzeige „trainiert gerade“ für Betreuer: nicht beauftragt.
- `day_id` hängt per Kaskade an `training_days`: Der Marker verschwindet mit dem Tag.
- Baut auf ath-laz.1 auf (dieselbe Datei `TrainingDayView.tsx`).

## Overall goal
Ein begonnenes Training geht nicht verloren, weil ein Betreuer gleichzeitig plant.

## Festlegungen aus der Planprüfung
1. **Datum der Sperre (F1):** die Berliner Zeit der **Meldung**, gesetzt von der Datenbank, nicht vom Gerät schreibbar; nie das Datum der Einheit. Sonst wäre ein nachgeholter Tag nie gesperrt.
2. **Zwei Migrationen (F2):** Tabelle und Rechte vor dem Code; `block_week_cells` als eigene Datei nach 0157, mit Vorprüfung auf dessen Rumpf. Fahrplan: nach jedem erneuten 0157 noch einmal.
3. **Begonnen ist nicht erledigt (F3):** eigene Angabe neben `has_logs`; die Zelle ist gesperrt, zählt aber nicht als „✓“ und nicht in „erledigt“. Sie sieht aus wie heute „befüllt“.
4. **Melden über einen Route Handler** mit kurzer Frist, nicht als Server-Aktion (F5: Aktionen warten hintereinander, „Speichern“ hinge an der Meldung). Zurücknehmen wartet auf eine laufende Meldung.
5. **Aufräumen (F6, F12):** nur nach erfolgreichem Speichern, nur im Athletenweg, mit dem Zugang des Athleten; „alt“ heißt Meldedatum vor heute, auch beim Melden. Keine Uhrzeit speichern. Verwerfen auf einem Gerät gibt auch bei Sätzen auf einem zweiten frei (Grenze, benannt).
6. **Neu melden** je Trainingstag und Berliner Datum (F7); wiederhergestellter Entwurf nur, wenn der Tag heute trainierbar ist.
7. **Rechte (F8):** `with check` bei Anlegen und Ändern gegen den eigenen Plan; lesen nur Athlet und `can_manage_player`; `anon` und PUBLIC ausdrücklich nichts; künftige Tage lehnt der Server ab.
8. **Belegung (F9):** eigene Menge `begonnen`, auch bei einem Tag ohne Übungen; Wortlaut in den gemeinsamen Helfern, nennt den Ausweg.
9. **Kontrollen (F10):** kein `current_date` (statische Regel), Proben mit Zeile in der fremden Mannschaft, Abschnitt 8 von `angriffe.mjs` um die neue Quelle, `heute` einspeisbar, Melderegel in `lib/` mit Test.
10. Fehler von `block_week_cells` lesen statt leerer Zellen (F13, mitgenommen).
11. **Beginn je Übung (HG, F4):** Gemeldet wird je Plan-Übung beim ersten Satz oder der ersten Notiz (`training_exercise_id`, Löschen kaskadiert); der Tag ist gesperrt, sobald eine seiner Übungen begonnen ist. Eine begonnene Übung ist gesperrt wie eine mit Einträgen: in `uebungenMitEintraegen` und `katalogUebungErfasst`, also auch bei `removeExerciseFromDay`, `removeTrainingExercise`, `deleteExercise` im Katalog. **Tauschen** (`tauschePlanUebung`) ist bei gespeicherten Sätzen heute erlaubt; bei nur begonnenen lehnt es ab, weil die eingetippten Sätze sonst unter der neuen Übung stünden. Nur Dauer oder Anstrengung eingetippt: keine Übung begonnen, keine Sperre (Grenze, benannt).
12. Verwerfen und erfolgreiches Speichern nehmen alle Beginne des Tages zurück; ein geleerter einzelner Satz nimmt nichts zurück (bis Tagesende, wie HGs Regel ohne Netz).

## Agent tasks
### Storage
1. Migration **0162**: Tabelle `training_starts` (`day_id`, `player_id`, `log_date`, `created_at`; Schlüssel `day_id, player_id`), RLS an. Anlegen, erneuern und löschen nur der Athlet selbst und nur für einen Tag aus seinem eigenen Plan; lesen er selbst und jede Rolle, die den Tag löschen darf (Invariante in `belegung.ts`). `anon` nichts. Rechte ausdrücklich.
2. `block_week_cells`: letzte Fassung wörtlich (0157), `has_logs` zusätzlich wahr bei einem Beginn von heute (Berliner Datum, derselbe Ausdruck wie 0156). Laufzeit für einen ganzen Block vorher/nachher.
3. `angriffe.mjs`: fremder Athlet, fremder Tag, Betreuer legt an → abgewiesen; Betreuer der Mannschaft liest, fremde Mannschaft nicht.
4. Reihenfolge: **erst die Migration, dann der Code** (der Code liest die Tabelle; fehlt sie, lehnt jedes Löschen ab). Rückweg. `docs/grosses-update.md`, `scripts/datenschutz/pruefe.mjs` (neue Tabelle deklarieren).
### Backend
1. Zwei Aktionen für den angemeldeten Athleten: Beginn melden (mehrfach aufrufbar) und zurücknehmen. Prüfen, dass der Tag zu seinem Plan gehört. Kein Gesundheitswert, nichts im Protokoll.
2. `belegung.ts`: Beginn von **heute** zählt als `erfasst`; in einer vorhandenen Runde mitlesen. Ein Lesefehler bricht ab wie bei den anderen Quellen.
3. Speichern räumt den Beginn dieses Tages weg (Nebenschritt, scheitert ohne Folge); alte eigene Beginne gleich mit.
4. Die Absagen der Lösch- und Überschreibwege sagen bei nur begonnenem Training, dass dort gerade trainiert wird, statt „Einträge“.
5. Tests: gestern zählt nicht, Tagesgrenze Berlin in UTC und Berlin, Gegenprobe je Quelle.
### Frontend
1. `TrainingDayView`: beim ersten Satz mit Inhalt melden, einmal je Tag; scheitert es, beim nächsten Satz erneut, ohne Meldung und ohne die Eingabe zu bremsen. Auch, wenn ein Entwurf mit Sätzen wiederhergestellt wird. Nicht für Betreuer, nicht für einen Tag in der Zukunft.
2. „Verwerfen“ nimmt den Beginn zurück.
3. Der Browser kennt die Antwort nicht als Bedingung: Das Training läuft ohne Netz weiter wie heute.
### Critical
Review depth: deep — neue Tabelle, Rechte, Sperre.
Look at:
- Jeder Leser der Sperre sieht den Beginn (alle Aufrufer von `belegung.ts`, `block_week_cells`), keiner bleibt beim alten Stand.
- Niemand kann den Tag eines anderen sperren; wer löschen darf, sieht den Beginn.
- Nach dem Speichern, Verwerfen und Tageswechsel bleibt keine Sperre hängen.
- Rückmeldung blockiert keine Eingabe; Ladezeit der Seiten unverändert.
### Device check
Lanes: web, Athlet (iPhone) und Betreuer (iPad quer), vom Lead gemessen: erster Satz → Tag leeren wird abgewiesen, Block zeigt gesperrt; verwerfen → leeren geht; ohne Netz eintragen geht weiter.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/datenschutz/gesundheitsdaten.md`.

## Controls per layer
- **Datenbank:** Angriffsproben. **Regel:** `test-belegung.mjs` mit Gegenproben. **Anzeige gleich Sperre:** Vergleich beider Antworten an denselben lokalen Zeilen. **Zusammenspiel:** Browser.

## Sequencing
Nach ath-laz.1 und nach den Storage-Durchgängen von ath-04b und ath-pow. Storage, backend, frontend, critical, Messung, docs.

## Acceptance criteria
- [ ] Nach dem ersten Satz lehnen Leeren, Überschreiben und Löschen des Tages ab, mit einem Satz, der den Grund nennt; der Block zeigt es.
- [ ] Verwerfen hebt die Sperre auf; am nächsten Tag gilt sie nicht mehr.
- [ ] Ohne Netz trägt der Athlet ein wie heute.
- [ ] Kein anderer Athlet und kein Betreuer kann einen Beginn anlegen.
- [ ] angriffe.mjs, Datenschutz-Prüfung, tsc, alle Testskripte und next build grün.
