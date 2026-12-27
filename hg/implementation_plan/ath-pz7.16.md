# Implementation Plan — ath-pz7.16

## Task
Vier bekannte Rechenfehler beheben: Sätze einer Ersatzübung stehen unter der falschen Übung, 0 gilt als Bestwert, „heute" ist Serverzeit statt deutscher Zeit, und das Datum einer Einheit kommt ungeprüft vom Gerät.

## Context
- HG 27.12.2026 (Dialog): Rechenfehler beheben, auch wenn sich Zahlen ändern → „Ja, mit Vorher/Nachher". Übernommen wird erst nach HGs Ja.
- `docs/befunde.md`: B-76, B-101, B-86, B-69, dazu B-84 (dieselbe Rechnung dreimal, keine Zahl ändert sich).
- Skills `neue-regel`, `statistik`, `ladezeit`; Rolle der Regel: `ARCHITEKTUR.md`. Familien „Zweite Antwort", „Leerwert als Messwert", „Flüchtigkeit" (Kalender).
- **Baut auf ath-pz7.15 auf** (dieselben Aktionsdateien): der Zweig startet an dessen letztem Stand.

**Gelesen an a58282d**
- B-76: `src/app/admin/progress/page.tsx` (ab ~577) und `export-actions.ts` (ab ~54) filtern nach der Übung des Plans. Die Regel steht in `lib/training/rueckblick.gemachteUebung`; `lib/trainingDay.ts:305-352` wendet sie schon an, in SQL steht sie in 0145. Beide Stellen lesen außerdem ohne `selectAll` (Grenze 1 000 Zeilen) und ohne Fehlerprüfung.
- B-101: `lib/compare.bestDiagTest` nimmt Werte ≤ 0; genutzt auf Fortschritt, Bericht, Vergleich, Freunde.
- B-86: `lib/format.todayISO` nutzt die Zeitzone des Servers. Daneben steht 20-mal `new Date().toISOString().slice(0, 10)` (UTC) in `src/`, u. a. `lib/auth.ts:45` (Zugang abgelaufen), `lib/trainingDay.ts:67`, `training/actions.ts:258`, `templates/actions.ts:989, 1655`, `physio/termine/actions.ts:69`. Zwischen 0:00 und 1:00/2:00 deutscher Zeit ist das der Vortag. In SQL rechnet 0146 mit `current_date`.
- B-69: `saveDayLogs` nimmt `logDate` vom Gerät. Bei Wochentags-Plänen ist es immer `dateForDay(start, Woche, Wochentag)`.

**Bewusst nicht Teil:** B-15 (Validierungsseite HRV), B-16 (Monotonie ohne Mindestzahl: braucht eine Fachentscheidung), B-109/B-110 (Kaderampel, kommt mit dem Neubau), B-77, B-83. Schreibregeln der Datenbank ohne Datumsgrenze (0016) bleiben und werden als Rest von B-69 benannt.

Ledger: N 12/60 · G 12/15. HG 27.12.2026: Durchgang auf den 28.12.2026 verschoben.

## Overall goal
Auf jeder Seite dieselbe richtige Antwort: welche Übung, welcher Bestwert, welcher Tag.

## Agent tasks
### Backend
1. **Heute.** Eine Funktion für „heute in Berlin" (`Intl`, `Europe/Berlin`, unabhängig von der Serverzeitzone); `todayISO` und `isToday` nutzen sie. Alle Stellen in `lib/` und Aktionsdateien, die „heute" als Kalendertag meinen, rufen sie. Reine Zeitstempel und Dateinamen-Zusätze bleiben nur, wenn begründet. Ein Test verbietet neue `toISOString().slice(0, 10)` auf `new Date()` in `src/` (Ausnahmen mit Grund). Testfälle: 23:30 und 0:30 im Winter, 0:30 und 1:30 im Sommer, beide Umstellungstage, Jahreswechsel, je mit Serverzeit UTC und Berlin.
2. **Ersatzübung.** Eine Ladefunktion in `lib/`, die Sätze eines Spielers der **gemachten** Übung zuordnet, für Seite und Export. Sätze einer Übung kommen also aus Plan-Slots mit dieser Übung (ohne Wahl) und aus Slots, in denen sie gewählt wurde. `selectAll`, Fehler werden geworfen. Die Auswahlliste der Übungen im Export folgt derselben Regel.
3. **Bestwert.** Werte ≤ 0 und nicht endliche Werte zählen bei Tests nicht als Messung, außer bei Kennzahlen, die 0 oder negativ sein dürfen (`cod`-Defizit und andere Differenzen): je Kennzahl prüfen und in den Kommentar schreiben. Gibt es keinen gültigen Wert: `null`.
4. **Datum der Einheit.** `saveDayLogs` (und der Trainerweg) prüfen auf dem Server: gültiges Datum; Wochentags-Plan → genau `dateForDay`; Einheiten-Plan → nicht in der Zukunft; die vorhandene Startsperre für künftige Tage (`startAb`, suchen) entscheidet mit derselben Regel. Eine Einheit, die vor Mitternacht begonnen und danach gespeichert wird, muss gespeichert werden. Abgelehnt wird mit einem Satz, die Eingaben bleiben auf dem Gerät.
5. **B-84:** drei Stellen rufen `loadData.tagesRpe`.
6. **Vorher/Nachher:** Skript in der Scratch-Ablage mit Demodaten (Ersatzübung und 0-Werte als erzeugte Zeilen, zurückgerollt oder als feste Eingaben), das je Änderung Zahlen vorher und nachher ausgibt.

### Frontend
Komponenten und Seiten in `src/app/**`, `src/components/**`, die „heute" selbst bilden (`CreatePlanForm`, `PlanList`, `TemplateEditor`, `InjuryDetailView`, `IntakeWizard`, Dateinamen in `AcwrDataTable`, `AcwrExportButton`), rufen die gemeinsame Funktion. `admin/progress/page.tsx`, `monitoring/acwr/page.tsx`, `monitoring/datenpunkte/page.tsx` nutzen die Funktionen aus `lib/`. Keine sichtbare Änderung außer den Zahlen.

### Storage
not needed for this task. `current_date` in 0146 und in Spalten-Vorgaben: Storage-Befund, falls Backend eine Stelle findet, an der App und Datenbank dadurch verschieden antworten.

### Critical
Review depth: standard — Zahlen, die Betreuer lesen, und der Speicherweg der Athleten. Dazu der Agent `statistik-pruefer` für Punkt 3.
Look at:
- gemeinsame „heute"-Funktion — richtig an Umstellungstagen; Datumsrechnung danach verschiebt nicht noch einmal.
- `lib/auth.ts` — Zugang läuft am letzten Tag nicht zu früh ab.
- Ladefunktion Ersatzübung — kein Satz doppelt, keiner verloren; Wahl eines anderen Spielers zählt nicht.
- `bestDiagTest` — keine Kennzahl verliert erlaubte Werte ≤ 0; alle Aufrufer.
- `saveDayLogs` — kein ehrlicher Weg wird gesperrt: Nachtragen, nach Mitternacht, Einheiten-Plan, Trainer trägt ein, offene Offline-Entwürfe.

### Device check
Lanes: web. Start data (Lead): ein Athlet mit Plan für heute, ein zweiter mit gewählter Ersatzübung und Sätzen.
Steps:
  1. Athlet: heutiges Training öffnen, einen Satz eintragen, speichern → gespeichert, nach Neuladen da.
  2. Athlet: vergangenen Tag öffnen, nachtragen → gespeichert.
  3. Athletiktrainer: Fortschritt des zweiten Athleten → Sätze stehen unter der gemachten Übung.

### Documentation
`ARCHITEKTUR.md` (heute; Sätze je gemachter Übung), `docs/aenderungen.md`, `docs/befunde.md` (B-69 Rest, B-76, B-84, B-86 Rest, B-101), `docs/fehlerarchiv.md`.

## Controls per layer
- **Regeln:** Testskripte je Regel, Gegenprobe mit der alten Fassung.
- **Zeitzone:** Tests laufen mit `TZ=UTC` und `TZ=Europe/Berlin`.
- **Lader:** Abfrage gegen die lokale Datenbank mit erzeugten Sätzen.
- **Echte Datenbank:** kein Mittel. Wie oft die Fehler dort vorkommen, zeigen nur HGs Zählabfragen (B-76, B-101); der Bericht nennt sie.

## Sequencing
Nach ath-pz7.15. Backend → Frontend → critical (und statistik-pruefer) → Gerät → lokale Prüfungen → Doku. Gate B morgens durch HG, nach ath-pz7.15.

## Acceptance criteria
- [ ] „Heute" hat eine Quelle und stimmt um Mitternacht und an Umstellungstagen.
- [ ] Sätze einer Ersatzübung stehen in Seite und Export unter der gemachten Übung.
- [ ] 0 ist nie ein Bestwert, wo 0 keine Messung ist.
- [ ] Ein falsches Datum wird abgelehnt, jeder ehrliche Speicherweg geht.
- [ ] Je Änderung Zahlen vorher und nachher im Bericht.
- [ ] `check.mjs` in beiden Zeitzonen grün, `next build` ok, mit SHA.

## Änderungen nach der Planprüfung (27.12.2026; gehen dem Text oben vor)
Bericht: `../reporting/evidence/ath-pz7.16/planpruefung-1.md`, Urteil concerns. Jeder dort unter „Fix (Plantext)“ stehende Vorschlag gilt wörtlich, außer wo hier etwas anderes steht.

- **„Heute" vollständig:** `heuteBerlin(jetzt = new Date())` in `lib/format` (nicht `lib/heute`), für `Date`-Schnittstellen `parseDate(heuteBerlin())`. Umgestellt werden **alle vier Formen**, auch `dateKey(new Date())` (37 Stellen in 31 Dateien) und die Vorgaben `today = new Date()`. Bestand und Nachweis mit `zaehle-heute.mjs`: danach 0 offene Stellen. Der Sperrtest verbietet alle Formen.
- **Uhrzeit „jetzt"** (Physio-Termine, `lib/physio/slots.ts`, `training/page.tsx:74`): kommt mit in die Aufgabe, dieselbe Ursache.
- **Datenbank:** Storage-Teil kommt dazu: eine Migration mit der nächsten freien Nummer nach ath-pz7.17 gleicht 0146 und 0122 an (`(now() at time zone 'Europe/Berlin')::date`), mit Rückweg und Fahrplan. Backend übergibt das Datum überall, wo heute eine Spaltenvorgabe `current_date` greift, auch `phase_date` in der Akte.
- **Ersatzübung aus dem Verlauf:** `coreSave` speichert die Wahl für den Slot mit, wenn die eingetragene Übung eine Alternative des Slots ist und abweicht. Altdaten bleiben als benannte Grenze.
- **Rechte:** `saveDayLogsForPlayer` prüft zusätzlich `darfAthlet` (Klasse a, eine Zeile).
- **Bestwert:** eine Funktion `gueltigerMesswert` in `lib/diagnostics` für Rohwerte (endlich, größer 0); abgeleitete Werte nur aus gültigen Eingängen; `letzterTest` und `vergleich.wert` rufen sie.
- **Lader** in zwei Schritten mit reiner Zuordnungsfunktion; beide Übungslisten bleiben aus `estimated_1rm`.
- **Datum der Einheit:** eine Funktion `datumDerEinheit` für Seite und Prüfung, geprüft vor dem ersten Schreiben; Startsperre nur für den Athleten, Betreuer bleiben frei (HG 06.12.2026); Einheiten-Plan: nicht in der Zukunft.
- **Tests:** Zeitpunkte nur in UTC, Gegenprobe unter `TZ=UTC`.
- **Kontrolle am Stack** und Startdaten: der Lead.
- **HGs Zählabfragen** stehen im Bericht der Prüfung und kommen in den Morgenbericht.

## Gate A decisions
- 27.12.2026, HG, Dialog: „Darf ich bekannte Rechenfehler beheben, auch wenn sich angezeigte Zahlen ändern?" → **Ja, mit Vorher/Nachher**. Umsetzen ohne Rückfrage nach Planprüfung → **Ja, durcharbeiten**. Mängelliste → **Ja, auf morgen**.
