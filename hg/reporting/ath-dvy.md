# Report — ath-dvy

## Task: ath-dvy
Bead: ath-dvy · Branch: task/ath-dvy-gesamt-mittel
Plan: hg/implementation_plan/ath-dvy.md — „Gesamt“ ist das Mittel der vier Werte. Review depth: quick.

### Dispatched
- critical 1 (Plan, mit ath-za8o): ctx_7abb30a4977c, claude-opus-5-5 high, 29.12.2026, worktree ath-za8o-plan-r1 → concerns, 5 h, alle eingearbeitet

### Cross-agent adjustments

### Blocked tool calls
- critical 1 (Plan): none → Audit-Log gelesen (a4574345): keine Ablehnung, kein secret_hits

### Review
Plan r1: concerns, 5 h, eingearbeitet (Bericht unten).

### Findings routed
- ath-2fl4 (h): Karte und Tabelle urteilen nach verschiedenen Schwellen; zu ath-pz7.35.

### Autopilot decisions
not under autopilot

### CI

### Documentation

### Specialist reports


## Critical review — ath-dvy
Reviewing: plan at 3d33d0f (Plan `hg/implementation_plan/ath-dvy.md`, nicht committet), depth quick, round 1
Verdict: concerns
Findings:
  - Plan, Backend Z. 24-26, mit `src/lib/cycleWellness.ts:40-41,135-140`. Problem: `null / 4` ist in JavaScript `0` (in Node nachgerechnet). Schreibt die Umrechnung `avg(…) / n`, wird eine leere Phase zu „0.0“ und färbt grün, weil 0 minus Zyklusmittel unter −0,5 liegt. So sähe ein Leerwert wie ein Messwert aus (Satz 2). Der geplante Test „leere Phase `null`“ fängt das nur, wenn eine aktive Tabelle (2 Zyklen, Einträge) eine Phase ohne Eintrag hat. Die Liste der kaputten Fassungen nennt diese Fassung nicht. · Trigger: Wellness nur an Tagen einer Phase nicht eingetragen (etwa nie in der frühen Follikelphase). · Fix: Kaputte Fassung „geteilt ohne `null`-Schutz“ dazu, muss an „leere Phase `null`“ rot werden. Die Testdaten haben eine Phase mit n = 0 in einer aktiven Tabelle. · Owner: backend · Class: h — heute nicht im Code, die naheliegende Umsetzung erzeugt es; im Plan festlegen · In diff: yes (Plan)
  - Plan, Backend Z. 24 und 26. Problem: „Rechnung als reine Funktion, damit sie prüfbar ist“, und getestet wird diese Funktion. Die kaputten Fassungen „nur die Phasen geteilt“ und „nur das Zyklusmittel geteilt“ liegen aber in der Verdrahtung in `getCycleWellnessCorrelation`. Eine geprüfte Hilfsfunktion beweist nicht, dass ihr Aufrufer sie für beide Zeilen benutzt (Konventionen C). Bleibt dort `overall[m.key] = avg(…)` stehen, ist der Test grün und die Tabelle falsch. Das Zyklusmittel wäre dann 4-mal so groß, und jede Phase färbte grün. · Trigger: Umsetzung, die nur die Phasenwerte durch die Funktion schickt. · Fix: Die reine Funktion baut aus Zeilen und Phasenzuordnung das ganze `{ overall, phases }`, und `getCycleWellnessCorrelation` gibt es unverändert zurück. Oder der Test ruft die echte `getCycleWellnessCorrelation` gegen eine Attrappe des Dienst-Clients. Er prüft „Gesamt = Mittel der vier“ ausdrücklich in **beiden** Zeilenarten (Phasen und „Ø Zyklus“), sonst wird „nur die Phasen geteilt“ nicht rot. · Owner: backend · Class: h — Kontrolle, die an der Verdrahtung vorbeiprüfen kann · In diff: yes (Plan)
  - Plan, Context Z. 8 und Backend Z. 24, mit `supabase/migrations/0060_wellness.sql:16-21`. Problem: „Gesamt“ = `total` / 4 ist nur dann das Mittel der vier Spalten (Abnahme 1), wenn in jeder Zeile `total = sleep + fatigue + soreness + stress` gilt. Die Datenbank prüft das nicht: Die Spalte ist „redundant“, `not null`, ohne Bedingung. Im Code schreibt sie nur `wellnessTotal` (`tages-actions.ts:151`). Die Demo-Daten rechnen dasselbe (`seed-demo.mjs:247,408`, `seed_monitoring_demo.sql:60`). device kann eine Abweichung also nicht sehen. Ob es in der echten Datenbank abweichende Zeilen gibt (ältere Formulare, Importe): Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select count(*) from wellness_entries where total <> sleep + fatigue + soreness + stress;` · Trigger: eine Zeile mit abweichendem `total`. · Fix: Das Mittel je Zeile aus den vier Spalten (`CORE_WELLNESS_KEYS`) rechnen, nicht aus `total`. Dann gilt Abnahme 1 schon durch die Rechnung, und die lose Abhängigkeit von der redundanten Spalte ist weg. Sonst die Abfrage in den Plan, und HG lässt sie vor dem Merge laufen. · Owner: backend, lead · Class: h — ungeprüft, ob die echte Datenbank solche Zeilen hat · In diff: yes (Plan)
  - Plan, Overall goal Z. 18 und Abnahme 2. Problem: „jede Farbe bedeutet in jeder Spalte dasselbe“ stimmt nur in Skalenpunkten. 0,5 im Mittel der vier heißt 2 Punkte in der Summe je Tag der Phase: etwa eine Frage an jedem Tag um 2 höher, oder alle vier um 0,5. Das Mittel aus vier Fragen rauscht weniger als eine einzelne Frage. Deshalb färbt „Gesamt“ bei gleicher Schwelle im Nullkader deutlich seltener als eine Einzelspalte. Simuliert, Annahmen nicht gemessen: Person unverändert, Items ganzzahlig 1–7 um 3, Zyklus 28 Tage, Phasen 5/9/7/7 Tage, 100 Tage Fenster, Zyklusmittel enthält die Phase wie im Code, 4 000 Läufe je Zeile. Je Zelle gefärbt, Einzelfrage gegen Gesamt (Mittel) gegen Gesamt heute (Summe):
      · SD 1,0, Items unkorreliert, täglich: 1,0 % / 0,0 % / 17,9 %
      · SD 1,0, r 0,5, täglich: 0,9 % / 0,1 % / 36,8 %
      · SD 1,0, r 0,5, 3 Einträge je Woche: 9,8 % / 3,4 % / 53,9 %
      · SD 1,5, r 0,5, 3 je Woche: 20,1 % / 10,1 % / 65,5 %
    Tabellen mit mindestens einer gefärbten Gesamt-Zelle, heute gegen neu: 50,9–97,0 % gegen 0,0–32,3 % über alle 12 gerechneten Annahmen. Der Fehler ist damit bestätigt, und das Mittel ist die richtige Reparatur. Der Plan muss aber sagen, was gleich ist (die Abweichung in Skalenpunkten) und was nicht (die Fehlalarmrate). · Trigger: die Lesart „Farbe heißt überall gleich wahrscheinlich echt“. · Fix: Im Kommentar an `tintColor` und im Plan: „0,5 Skalenpunkte, Konvention; im Mittel der vier seltener gefärbt als je Frage, weil es weniger rauscht“, dazu die Nullkader-Zahlen als simuliert. Abnahme 2 bleibt so. · Owner: backend (Kommentar), lead (Plan) · Class: h — Wortlaut, keine falsche Anzeige · In diff: yes (Plan)
  - `src/lib/cyclePhaseInsights.ts:23-24,206-229` mit `src/app/training/zyklus/page.tsx:164-165` und den Akte-Seiten `:96-97`. Problem: Dieselbe Frage („ist Wellness in Phase X belasteter?“) hat auf derselben Seite zwei Antworten. Die Karte darüber nimmt eine relative Abweichung von 15 % der Summe und mindestens 3 Einträge je Phase. Die Tabelle nimmt 0,5 absolut und färbt auch eine Phase mit n = 1 (R2). Nach der Änderung liegt die Schwelle der Karte, umgerechnet auf das Mittel, bei 0,300 / 0,450 / 0,600 / 0,750 für Zyklusmittel der Summe 8 / 12 / 16 / 20 (gerechnet). Das ist näher an 0,5 als heute (Tabelle 0,125 je Frage), aber nicht gleich. · Trigger: Karte sagt „belasteter“, Gesamt bleibt grau, oder umgekehrt. · Fix: nicht hier. Als Befund festhalten und mit ath-pz7.35 (Neubau Zyklus-Seite) zusammenführen: eine Schwelle und ein Mindest-n in `lib/`. · Owner: backend · Class: h — bestand vorher, die Änderung verkleinert den Abstand · In diff: no (outside the list)
Class closed: n/a
Evidence:
  - Leser von `total`: `cycleWellness.ts` ist der einzige Leser, der geändert wird. Unverändert bleiben `cyclePhaseInsights.ts:107,199` (relative Abweichung, durch Teilen ohnehin nicht berührt), `lib/wellness.ts` (Baseline, Zone, Serie), `admin/monitoring/wellness`, `uebersicht`, `vbg/export-actions.ts:297`, `briefing/load.ts:390`, `training/page.tsx:127` und die Monitoring-Bauteile. `values.total` und `overall.total` liest nur `CycleWellnessMatrix` (grep). Die drei Einbaustellen (`training/zyklus/page.tsx:165`, `physio/akte/[playerId]/page.tsx:97`, `admin/akte/[playerId]/page.tsx:99`) rufen dieselbe Funktion: wahr. `test-akte-protokoll.mjs:644` hängt nur am Variablennamen.
  - Kaputte Fassungen: „Summe statt Mittel“ wird rot an „zwischen 1 und 7“ und „= Mittel der vier“. „Nur Zyklusmittel geteilt“ wird rot an der Phasenzeile. „Nur Phasen geteilt“ wird nur rot, wenn die Zeile „Ø Zyklus“ geprüft wird und die Verdrahtung unter dem Test liegt (Befund 2). Es fehlt „ohne `null`-Schutz“ (Befund 1).
  - Nachgerechnet mit Node: `null / 4` = 0. Schwelle der Karte 0,15 × Summe / 4. Nullkader: Skript `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-za8o-plan-r1/critical/nullkader-dvy.mjs` (festes Saatkorn). Alle 12 Zeilen der Ausgabe stammen aus einem Lauf.
  - Für `cycleWellness` gibt es keine Zeile in `ARCHITEKTUR.md` (grep): Der Plan sieht sie vor, richtig.
  - Projekt unberührt: Geschrieben habe ich nur in den Scratch (Skript und diese Datei), keine Mutation im Baum.
Not checked: wie die Tabelle mit dem neuen Satz auf dem iPhone umbricht (device); ob die Schwelle 0,5 fachlich trägt (der Plan nennt sie richtig eine Konvention); `assignPhases` bei Zyklen, die nicht 28 Tage lang sind (die Simulation nimmt 28 an); Gate-Checks.
Blocked tool calls: none
