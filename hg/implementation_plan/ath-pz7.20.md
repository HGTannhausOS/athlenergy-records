# Implementation Plan — ath-pz7.20

## Task
Sobald ein Athlet an einer Übung etwas eintippt, meldet das Gerät „begonnen“. Betreuer können diese Übung nicht entfernen, tauschen oder löschen und den Tag nicht leeren, überschreiben oder löschen, bis gespeichert oder verworfen ist, sonst bis Tagesende (Berlin). Nicht begonnene Übungen bleiben änderbar. Behebt ath-kay.

## Context
- **HG 27.12.2026:** „Beginn beim ersten Satz melden“, bis Tagesende; ohne Netz fehlt der Schutz (benannt). **HG 28.12.2026:** „Sperre fällt sofort weg (Recommended)“ beim Verwerfen; „Nur begonnene sperren (Recommended)“ (F4). **Nachtlauf:** „Ja, nach der Gegenprüfung (Recommended)“; Gate B bei HG.
- **Eine Antwort, eine Stelle:** `src/lib/blocks/belegung.ts` sagt, was gesperrt ist; alle Lösch- und Überschreibwege fragen sie. Die Anzeige im Block kommt aus `block_week_cells` (0157) und muss dasselbe sagen.
- Die Sätze liegen bis „Training speichern“ nur im Browser (`TrainingDayView.tsx`, Entwurf; Regeln in `lib/training/entwuerfe.ts` und `slotStand`).
- **Planprüfungen:** Runde 1 (deep, 13 Befunde) und Runde 2 (deep, 9 Befunde: 4 a, 5 h, keine Frage an HG), `evidence/ath-pz7.20/planpruefung-1.md` und `-2.md`. Beide sind hier eingearbeitet; dieser Text ersetzt die früheren „Festlegungen“.
- **Nicht dabei:** Betreuer, die stellvertretend eintragen, melden nichts. Anzeige „trainiert gerade“: nicht beauftragt.

## Overall goal
Ein begonnenes Training geht nicht verloren, weil ein Betreuer gleichzeitig plant.

## Regeln (für alle Rollen)
1. **Begonnen** heißt: Die Übung trägt ungespeicherte echte Eingabe, also einen Satz oder eine Notiz, der oder die vom Gespeicherten abweicht (`satzUnveraendert`, `notizUnveraendert`, dieselbe Antwort wie `traegtEchteEingabe`). Auch, wenn die Übung schon gespeicherte Sätze hat. Kein Warm-up. Nur Dauer oder Anstrengung: keine Übung begonnen (Grenze).
2. **Ein Beginn gehört zu einer Übung.** Ein Tag ist begonnen, wenn eine seiner Übungen begonnen ist. Er gilt am Berliner Tag der **Meldung**, den die Datenbank setzt, nie am Datum der Einheit.
3. **`erfasst` heißt weiter „gesperrt“ und enthält das Begonnene.** `begonnen ⊆ erfasst` dient nur dem Wortlaut. Ebenso bei `uebungenMitEintraegen` und `katalogUebungErfasst`.
4. **Begonnen ist nicht erledigt:** In `block_week_cells` eine eigene Angabe neben `has_logs`; die Zelle ist gesperrt, zählt nicht als „✓“ und nicht in „erledigt“ und sieht aus wie heute „befüllt“.
5. **Zurückgenommen** wird nur: beim Verwerfen und nach erfolgreichem Speichern im Athletenweg, je alle Beginne des Tages; dabei auch eigene von früheren Tagen. Danach meldet das Gerät sofort alle Übungen neu, die noch begonnen sind (Speichern endete offen, weitergetippt).
6. **Nicht zurückgenommen** wird bei gescheitertem Speichern, beim Speichern durch Betreuer, beim Aufräumen alter Entwürfe, beim Abmelden (danach fehlt der Zugang) und beim Leeren eines einzelnen Satzes. Die Sperre endet dann um Mitternacht.
7. **Grenzen, benannt:** ohne Netz kein Schutz; Speichern oder Verwerfen auf einem Gerät gibt auch frei, was ein zweites noch hält, bis dort wieder getippt wird; ein im Vollbild getippter, nicht bestätigter Satz zählt noch nicht.

## Agent tasks
### Storage
1. **0162**, vor dem Code: Tabelle `training_starts` (`training_exercise_id` Primärschlüssel, Verweis mit Kaskade auf `training_exercises`; `player_id` Verweis mit Kaskade auf `profiles`; `gemeldet_am date`). Kein `day_id`, keine Uhrzeit. Ein Trigger setzt `gemeldet_am` bei Anlegen und Ändern auf den Berliner Tag. Kein `current_date`.
   RLS an. Lesen: der Athlet und `can_manage_player`. Anlegen und Ändern (`using` und `with check`): nur der Athlet, nur eine Übung ohne Warm-up aus seinem eigenen Plan. Löschen: nur der Athlet. Rechte ausdrücklich, `anon` und PUBLIC nichts.
2. **0163**, eigene Datei nach 0157: `block_week_cells`, letzte Fassung wörtlich, dazu die Angabe „begonnen“ (Regel 4), mit Vorprüfung auf den Rumpf aus 0157. Laufzeit für einen ganzen Block vorher und nachher. Fahrplan: nach jedem erneuten 0157 noch einmal.
3. `angriffe.mjs`: fremder Athlet, fremde Übung, Warm-up, Betreuer legt an → abgewiesen; `gemeldet_am` vom Gerät gesetzt → bleibt heute; Betreuer der Mannschaft liest, fremde Mannschaft nicht (mit Zeile in der fremden Mannschaft); Abschnitt 8 um die neue Quelle.
5. **Nächtliches Löschen** (HG 28.12.2026: „Ja, jede Nacht löschen (Recommended)“, ath-diw): Ein Auftrag mit `pg_cron` nach dem Muster von 0159 entfernt jede Nacht nach Mitternacht (Berlin, Sommer- und Winterzeit) alle Beginne vor heute. Teil von 0162, die noch nirgends eingespielt ist.
4. Rückwege für beide Dateien, `docs/grosses-update.md`, neue Tabelle in `scripts/datenschutz/pruefe.mjs`.
### Backend
1. Regel `begonneneUebungen(…)` als reine Funktion in `lib/training/` mit Test (Regel 1).
2. **Route Handler**, keine Server-Aktion (Aktionen warten hintereinander): Melden einer Liste von Übungen (mehrfach aufrufbar) und Zurücknehmen des Tages, für den angemeldeten Athleten. Prüft je Übung den eigenen Plan und mit `pruefeDatumDerEinheit`, dass der Tag heute trainierbar ist. Räumt eigene Beginne von früheren Tagen weg. Kein Gesundheitswert, nichts im Protokoll.
3. `belegung.ts` nach Regel 3: `tagesBelegung` liest die Beginne in der vorhandenen zweiten Stufe; `uebungenMitEintraegen` und `katalogUebungErfasst` (über `player_id`, auch bei gewählter Alternative) ebenso; `heute` überall einspeisbar. Ein Lesefehler bricht ab. Alle Leser aus Planprüfung 2, G6, einzeln durchgehen.
4. **`tauschePlanUebung`** (einziger Weg für `changeTrainingExercise` und `changeExercise`): lehnt bei einem Beginn von heute vor `planeUmzug` ab, mit eigener Rückgabe, nicht als Wurf.
5. `coreSave`: Beginne des Tages nach erfolgreichem Speichern zurücknehmen, nur im Athletenweg, mit dem Zugang des Athleten; scheitert ohne Folge für das Speichern.
6. **Absagen** (gemeinsame Sätze in `belegung.ts`): „{Name} hat heute mit dieser Übung begonnen und noch nicht gespeichert. Gesperrt, bis {Name} speichert oder verwirft, sonst bis Mitternacht.“ Auf Tagesebene dazu: „Übungen, die noch nicht begonnen sind, lassen sich einzeln ändern.“ Kein „gerade“. `loescheEintraegeDerUebung` sagt „lässt sich jetzt entfernen“ nur ohne Beginn von heute.
7. Fehler von `block_week_cells` lesen statt leerer Zellen zu zeigen.
8. Tests: Beginn von gestern zählt nicht; Tagesgrenze in UTC und Berlin; nur begonnene Übung in beiden Rückgaben; Gegenprobe je Quelle; statische Regel gegen `current_date`.
### Frontend
1. `TrainingDayView`: **ein** Effekt auf Formular und Notizen ruft `begonneneUebungen` und meldet neue. Merkliste je Übung und Berliner Datum (Serverzeit-Versatz aus ath-a13, nicht `logDate`).
2. Eine Warteschlange für Melden und Zurücknehmen: nie mehr als eine Anfrage, Ungemeldetes sammelt sich zu einer nächsten; kurze Frist; Gescheitertes wird nicht selbst wiederholt, der nächste Satz nimmt es mit. Nichts davon bremst Eingabe, Speichern oder Verwerfen, nichts zeigt eine Meldung.
3. Nach jedem erfolgreichen Speichern und nach dem Verwerfen: Merkliste leeren, noch Begonnenes sofort neu melden (Regel 5).
4. Wiederhergestellter Entwurf: melden, wenn der Tag heute trainierbar ist. Nicht im Betreuer-Modus.
5. Block: Zelle nach Regel 4.
### Critical
Review depth: deep — neue Tabelle, Rechte, Sperre.
Look at:
- Jeder Leser der Sperre sieht den Beginn (13 Stellen `erfasst`, 4 `uebungenMitEintraegen`, 1 `katalogUebungErfasst`, `tauschePlanUebung`, `block_week_cells`).
- Niemand kann die Übung eines anderen sperren; wer löschen darf, sieht den Beginn.
- Nach Speichern, Verwerfen und Tageswechsel bleibt keine Sperre hängen; nach Speichern und Weitertippen ist sie wieder da.
- Nichts bremst Eingabe oder Speichern; Ladezeit unverändert.
### Device check
Lanes: web, Athlet (iPhone) und Betreuer (iPad quer), vom Lead gemessen: Satz in Übung A → A entfernen und tauschen wird abgewiesen, B entfernen geht, Tag leeren wird abgewiesen, Block zeigt gesperrt; speichern → frei; weitertippen → wieder gesperrt; verwerfen → frei; ohne Netz eintragen geht weiter.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/datenschutz/gesundheitsdaten.md` (je Übung, bis zum nächsten Melden oder Speichern).

## Controls per layer
- **Datenbank:** Angriffsproben. **Regel:** `test-belegung.mjs` und der Test zu `begonneneUebungen`, je mit Gegenproben. **Anzeige gleich Sperre:** Vergleich beider Antworten an denselben lokalen Zeilen. **Zusammenspiel:** Browser.

## Sequencing
Nach ath-a13, ath-yjo.1 (ändert dieselben Aktionen), ath-04b und ath-pow (Migrationsnummern, `angriffe.mjs`); der Branch enthält alle vier. Storage, backend, frontend, critical, Messung, docs.

## Acceptance criteria
- [ ] Eine begonnene Übung lässt sich nicht entfernen, tauschen oder im Katalog löschen; eine nicht begonnene desselben Tages schon.
- [ ] Leeren, Überschreiben und Löschen des Tages wird abgelehnt, mit einem Satz, der Grund und Ausweg nennt; der Block zeigt es.
- [ ] Verwerfen und Speichern heben die Sperre auf; nach Speichern und Weitertippen ist die Übung wieder gesperrt; am nächsten Tag gilt nichts mehr.
- [ ] Ohne Netz trägt der Athlet ein wie heute.
- [ ] Kein anderer Athlet und kein Betreuer kann einen Beginn anlegen.
- [ ] angriffe.mjs, Datenschutz-Prüfung, tsc, alle Testskripte und next build grün.
