# Implementation Plan — ath-pz7.15

## Task
Scheitert ein Löschen oder Speichern, erfährt es, wer es ausgelöst hat. Heute verwerfen 136 schreibende Aufrufe in 21 Aktionsdateien ihr Ergebnis (gezählt 27.12.2026 an a58282d, Regex auf `await` am Anweisungsanfang mit delete/update/insert/upsert, ohne `mussKlappen`).

## Context
- HG 27.12.2026 (Dialog): Nachtprogramm Technik, „Ja, durcharbeiten"; ath-1ow und ath-o4h „Ja, jetzt beheben", Aussehen bleibt wie heute. **Kein neues Design.**
- Aufgenommen: ath-1p4 (h, M), ath-1ow (b, S), ath-o4h (a, S), dazu aus `docs/befunde.md` B-34 und B-43.
- Vorbilder: ath-6b9 (`src/lib/staff/loeschen.ts`, `ActionResult`, `FesteMeldung`), `setPhysioActiveAsAT` (`src/app/hub/actions.ts`: erst Anmeldesperre, dann Profil).
- `src/lib/db/schreiben.ts` erklärt `mussKlappen` (Schritt mitten in einer Änderung, wirft) gegen `pruefe` (letzter Schritt, Meldung). `scripts/test-schreibpruefung.mjs` prüft heute nur Schreiben nach Löschen und nennt diese Grenze eine bewusste Entscheidung, die eine Erweiterung verschieben darf.
- `docs/fehlerarchiv.md`: Familien „Halb umgestellt", „Oberfläche mit Sperre verwechselt".

**Gelesen**
- 38 der betroffenen Aktionen geben `void` zurück; ihre Aufrufer können nichts zeigen (`PlanEditor`, `TemplateEditor`, `ExerciseRow`, `GroupsManager`, `TeamsManager`, `LiveExerciseManager`, `KaderStatusTable`, `KadersettingManager`, `PlayersManager`, `PlanList`, `ReferenceManager`, `TrainingDayView`).
- Eine geworfene Ausnahme aus einer Server-Aktion kommt im Betrieb ohne ihren Text an; in Ereignisfunktionen ohne `catch` sieht man gar nichts.

**Bewusst nicht Teil:** ungeprüfte **Lese**zugriffe (außer `deletePlayerAsAT` und dort, wo ein Lesefehler ein Schreiben auslöst), Schreibzugriffe in `src/lib/**` (Backend zählt sie, Befund), Unteilbarkeit mehrschrittiger Änderungen, B-37 (Doppeltipp).

Ledger: N 12/60 · G 12/15. HG 27.12.2026: Durchgang auf den 28.12.2026 verschoben.

## Overall goal
Keine Aktion meldet durch Schweigen Erfolg. Im Erfolgsfall sieht und verhält sich alles wie heute.

## Agent tasks
### Backend
1. **Jeder verworfene Schreibaufruf** in `src/**/*actions*.ts` wertet seinen Fehler aus. Aktionen mit `void` geben `ActionResult` (`{ ok, message }`) zurück; der vorhandene Typ der Datei bleibt.
2. **Mehrschrittige Aktionen:** Schritte mit `mussKlappen`; an der Grenze der Aktion wird die Ausnahme in `{ ok: false, message }` verwandelt. Dafür **eine** Hilfsfunktion in `src/lib/db/schreiben.ts`. Sie darf Umleitungen von Next (`NEXT_REDIRECT`, `NEXT_NOT_FOUND`) nie schlucken: Rechteprüfung steht außerhalb, und die Funktion reicht sie trotzdem durch. Ist vor dem Fehler schon etwas geändert, sagt die Meldung das.
3. **Meldungstext:** ein verständlicher deutscher Satz zuerst („Nicht gespeichert."), dann die technische Ursache. Keine Namen oder Gesundheitswerte in Protokolle.
4. **0 Zeilen:** Löscht eine Aktion **ein bestimmtes Objekt nach Kennung** (Vorlage, Plan, Gruppe, Übung, Datensatz), gilt 0 gelöschte Zeilen nicht als Erfolg (Zeilenrechte lehnen ohne Fehler ab). Beim Leeren eines Tages oder einer Zuordnung ist 0 erlaubt.
5. **`revalidatePath`** läuft auch nach einem Teilerfolg.
6. **ath-o4h:** `renameTeam`, `setTeamSports`, `setTeamAccessUntil`, `setTeamReference`, `setClubAccessUntil`, `setClubPhysioBooking`.
7. **B-34:** `setPlayerActiveAsAT`, `toggleActive`: erst Anmeldesperre, dann Profil, beide geprüft, wie `setPhysioActiveAsAT`.
8. **`deletePlayerAsAT`:** Lesefehler heißt nicht mehr „Kein Athlet.".
9. **B-43:** `saveExerciseSetting` wertet den Fehler aus. `setWarmupDone`: `dayId` muss zu einem Plan des Spielers gehören; im Trainerpfad muss die Mannschaft von `targetPlayerId` betreut sein (vorhandene Funktion aus `lib/auth`/`lib/data/teams`, nichts nachbauen). Die Randfälle `setHasInput`/`hasContent` bleiben liegen.
10. **Audit-Einträge** (`akte/actions.ts` `audit`, VBG-Export): ein gescheiterter Protokolleintrag wird gemeldet. Ob die Hauptsache dann abbricht, richtet sich nach dem heutigen Verhalten; Abweichung im Bericht begründen.
11. **Prüfung:** `scripts/test-schreibpruefung.mjs` bekommt einen zweiten Teil: In `src/**/*actions*.ts` gibt es keinen verworfenen Schreibaufruf mehr. Ausnahmen nur in einer Liste mit Datei, Funktion und Grund; eine überflüssige Ausnahme macht den Test rot. Selbsttest mit kaputter und heiler Fassung. Der Kopfkommentar wird angepasst. Dazu ein Test der Hilfsfunktion aus 2.

### Frontend
1. **Alle Aufrufer** der geänderten Aktionen werten das Ergebnis aus, auch ein Werfen (Netz weg: „Ergebnis unbekannt. Bitte prüfen."). Misserfolg erscheint über die vorhandenen Bauteile in `src/components/Feedback.tsx`, sichtbar ohne Scrollen. **Erfolg zeigt nichts Neues.** Keine neue Farbe, Größe oder Anordnung.
2. Ein gemeinsamer Hook statt zwölf eigener Fassungen. `ExerciseRow` bekommt ihn über `RowActions`/`GroupActions`.
3. Nach einem Misserfolg zeigt die Oberfläche den gespeicherten Stand (`router.refresh()`, bei `defaultValue` das Feld neu aufbauen), außer beim Text, den jemand gerade getippt hat: der bleibt stehen.
4. **ath-1ow:** Drei klare Wege mit den vorhandenen Browser-Rückfragen: (1) „Mannschaft löschen?" Abbrechen = nichts. (2) „Auch alle Athletenprofile löschen?" OK = mit Athleten. (3) nur nach Abbrechen in 2: „Nur die Mannschaft löschen? Die Athleten bleiben ohne Mannschaft." Abbrechen = nichts.
5. `TrainingDayView`: Übungswahl, ⓘ-Einstellung und „Aufwärmen erledigt" sagen es, wenn sie scheitern; das Zurückrollen bleibt.

### Storage
not needed for this task

### Critical
Review depth: standard — viele Stellen, ein Muster; endgültiges Löschen und Rechteprüfungen sind dabei.
Look at:
- `src/lib/db/schreiben.ts` — Umleitungen von Next kommen durch; kein Fehler wird zu Erfolg.
- `setWarmupDone`, `saveExerciseSetting` — Rolle **und** Zugehörigkeit; ein berechtigter Weg von heute bleibt offen.
- `setPlayerActiveAsAT`, `toggleActive` — Reihenfolge; das Profil zeigt nie eine Sperre, die nicht gilt.
- Lösch-Aktionen nach Kennung — 0 Zeilen ist kein Erfolg; keine legitime 0 wird zum Fehler.
- `coreSave`, `saveTagescheckin` — ein gescheiterter Nebenschritt lässt gespeicherte Werte nicht als verloren erscheinen.
- alle Aufrufer (`grep`) — keiner ignoriert ein Ergebnis; der Erfolgsfall ist unverändert.
- `TeamsManager.tsx` — kein Weg über „Abbrechen" löscht etwas.
- `scripts/test-schreibpruefung.mjs` — wird rot bei einem neuen verworfenen Aufruf, auch mehrzeilig und mit anderem Client-Namen.

### Device check
Lanes: web. Admin 1440×900, Athletiktrainer 1180×820, Athlet 393×852.
Start data (Lead): Demodaten; eine Probe-Mannschaft „Sperrprobe" und eine Vorlage „Sperrvorlage", deren Ändern und Löschen ein Auslöser in der lokalen Datenbank ablehnt. Danach entfernt der Lead beides.
Steps:
  1. Admin, „Vereine & Mannschaften", „Sperrprobe" umbenennen → Fehlermeldung im Bild, ohne Scrollen.
  2. Dort „Löschen", OK, Abbrechen, Abbrechen → Mannschaft steht noch da, keine Meldung.
  3. Athletiktrainer, „Sperrvorlage" löschen → Fehlermeldung im Bild, Vorlage steht noch da.
  4. Eine andere Vorlage umbenennen, eine Übung ändern → gespeichert, keine neue Meldung, nach Neuladen da.
  5. Gruppe anlegen, umbenennen, löschen → wie heute.
  6. Athlet, Training öffnen, Aufwärmen abhaken, neu laden → Haken bleibt.

### Documentation
`ARCHITEKTUR.md`: Zeile zu `lib/db/schreiben` ergänzen. `docs/aenderungen.md`: eine Zeile. `docs/befunde.md`: B-34, B-43 (Rest benennen). `docs/fehlerarchiv.md`: eine Zeile mit den gezählten Stellen.

## Controls per layer
- **Quelltext:** erweiterter Test, 0 verworfene Aufrufe. Gegenproben an einer Kopie: je eine Stelle einzeilig, mehrzeilig, mit fremdem Client-Namen, in `Promise.all`; jede muss rot werden.
- **Hilfsfunktion:** Test mit Fehler, Ausnahme, Umleitung, Teilerfolg.
- **Aufrufer:** `tsc` meldet ignorierte Ergebnisse nicht; critical sucht sie, Gerät löst zwei Fehler echt aus.
- **Rechte in `setWarmupDone`:** Lead ruft die Aktion lokal mit fremder Kennung auf oder prüft über `angriffe.mjs`; sonst offen benannt.
- **Echte Datenbank:** kein Mittel.

## Sequencing
Backend → Frontend → critical → Gerät → lokale Prüfungen (GitHub startet keine Läufe, HG 27.12.: „Vorerst nur lokal testen") → Doku. Gate B morgens durch HG.

## Acceptance criteria
- [ ] 0 verworfene Schreibaufrufe in Aktionsdateien, Ausnahmen einzeln begründet.
- [ ] Jeder Aufrufer zeigt einen Misserfolg sichtbar; der Erfolgsfall ist unverändert.
- [ ] „Abbrechen" löscht nie etwas.
- [ ] Die sechs Verwaltungsaktionen melden Fehler.
- [ ] Anmeldesperre und Anzeige widersprechen sich nicht.
- [ ] `check.mjs` grün, `next build` ok, Angriffsproben ok, mit SHA.

## Änderungen nach der Planprüfung (27.12.2026; gehen dem Text oben vor)
Bericht: `../reporting/evidence/ath-pz7.15/planpruefung-1.md`, Urteil concerns. Jeder dort unter „Fix (Plantext)“ stehende Vorschlag gilt wörtlich, außer wo hier etwas anderes steht.

- **Hilfsfunktion:** vorhandene `guard` aus `src/lib/actionGuard.ts` erweitern (Schrittprotokoll für Teilerfolg, `revalidatePath` auch im Fehlerfall). Nichts Neues in `schreiben.ts`. Ins Server-Protokoll nur Vorgang und Fehlercode, nie Meldung, Werte oder Namen.
- **Hook:** `useActionResult` um „Erfolg bleibt still" erweitern. Kein neuer Hook.
- **Drei Zustände in der Meldung:** „Nicht gespeichert." nur, wenn nichts geändert wurde und die Datenbank geantwortet hat; „Teilweise gespeichert: …"; „Ergebnis unbekannt.". Nach einem Anlegen: „<X> angelegt, aber …". `coreSave`: Scheitert nur `logged_date`, bleibt es ein Erfolg mit Hinweis.
- **„Verworfen" ist weiter gefasst:** auch gebundene Ergebnisse, deren `error` nie gelesen wird (10 Stellen, im Bericht genannt), `Promise.all` und `auth.admin.*`. Der Test arbeitet auf dem Syntaxbaum (`typescript`). Die Zahl im Bericht kommt aus diesem Werkzeug, nicht aus der Regex („136" ist überholt).
- **`setWarmupDone`:** beide Prüfungen gibt es schon und bleiben; nur der Lesefehler wird richtig gemeldet. `setExerciseSelection` und `setExerciseSelectionForPlayer` geben ein Ergebnis zurück.
- **0 Zeilen:** „<X> wurde nicht gelöscht: schon weg oder keine Berechtigung.", danach neu laden; mehrere: „n von m". Rücknahme-Löschungen im Fehlerweg sind ausgenommen. Ändern nach Kennung mit 0 Zeilen: Befund.
- **B-34:** Scheitert der zweite Schritt, wird der erste zurückgenommen; scheitert auch das, nennt die Meldung den geltenden Zustand. Auch für `setPhysioActiveAsAT`.
- **`briefing-actions.ts`:** Daten werden weiter gezeigt; ein gescheiterter Zugriffseintrag geht als Code ins Protokoll und wird im Bericht begründet.
- **`RowActions`/`GroupActions`** geben `Promise<ActionResult>` zurück. `setClubCrest` wird mit ausgewertet; `ModuleToggle` rollt auch bei Misserfolg zurück.
- **ath-1ow:** Wortlaut der drei Fragen wie im Bericht. Gerät zusätzlich: OK, Abbrechen, OK → Mannschaft weg, Athleten da.
- **Gerät, Startdaten:** Auslöser für „Sperrvorlage" überspringt still (0 Zeilen), der für „Sperrprobe" wirft. Der Lead legt an und entfernt.
- **Kriterien:** gestrichen „Anmeldesperre und Anzeige widersprechen sich nicht" (verbietet die richtige Antwort), ersetzt durch die Regel zu B-34. Ergänzt: ein Teilerfolg heißt nie „nicht gespeichert"; 0 Zeilen werden gemeldet; Umleitungen von Next kommen unverändert an. Der Erfolgsfall zeigt nichts Neues außer der dritten Rückfrage.

## Gate A decisions
- 27.12.2026, HG, Dialog: Programm → „2 und 3" (Technik, Datenschutz-Unterlagen). Umsetzen ohne Rückfrage nach unabhängiger Planprüfung → **Ja, durcharbeiten**. Verwaltungsfehler → **Ja, jetzt beheben**. Durchgang der Mängelliste → **Ja, auf morgen**.
