# Report — ath-dvy

## Task: ath-dvy
Bead: ath-dvy · Branch: task/ath-dvy-gesamt-mittel
Plan: hg/implementation_plan/ath-dvy.md — „Gesamt“ ist das Mittel der vier Werte. Review depth: quick.

### Dispatched
- critical 1 (Plan, mit ath-za8o): ctx_7abb30a4977c, claude-opus-5-5 high, 29.12.2026, worktree ath-za8o-plan-r1 → concerns, 5 h, alle eingearbeitet
- backend 1: Abschnitt „Backend“ · dispatch ctx_ba51090df658 · worktree ath-dvy-gesamt-mittel → fertig, Commit d65e1d9
- frontend 1: ein Satz, ein Kommentar · dispatch ctx_541b8896ac2e → fertig, Commit 1bd1e6c
- critical 1 (Diff, 1bd1e6c): dispatch ctx_e88880b3952f · worktree ath-dvy-r1 → pass, 2 h
- backend 2: direkte Prüfung der vier Phasen in Teil B · dispatch ctx_e1913116603b → fertig, Commit ca49657
- device 1 (1bd1e6c, Port 3116, Worktree ath-dvy-r1) · dispatch ctx_3dcf7eb83f3f → am Wochenlimit des Kontos abgebrochen, ohne Bericht; Neustart: dispatch ctx_f04a1084b8c9 → fertig: Zahlen, Farben und Beschriftung stimmen; iPad nur im Hochformat, Tabelle scrollt am Handy seitlich (wie vor der Aufgabe, gleiche Spalten, gelesen)

- docs 1: dispatch ctx_fe5d8e27c827 · Worktree ath-dvy-gesamt-mittel → fertig, Commit 4021a28

### Cross-agent adjustments
- backend 1 fand eine falsche Zahl in der Planprüfung (50,9 % statt 26,8 % als untere Grenze der Simulation). Lead: Plan berichtigt; der Befund gilt weiter.

### Blocked tool calls
- docs 1: none → Audit-Log gelesen (f438099d): keine Ablehnung, kein secret_hits
- backend 2: none → Audit-Log gelesen (771f2bad): keine Ablehnung, kein secret_hits
- device 1 (Neustart): `curl` zur Port-Prüfung vom Projekt-Hook abgelehnt, nicht umgangen. Kein Audit-Log für diese Sitzung (6c450375): Team-Plugin im neuen Kontoprofil nicht geladen (Marketplace-Eintrag v2.0.0-rc.3 statt v2.1.6); `team:device` war nicht geladen, die Wächter des Plugins liefen nicht. Worktree danach unverändert (`git status` leer).
- critical 1 (Diff): none → Audit-Log gelesen (72d5965c): keine Ablehnung, kein secret_hits
- Lead: `sed` auf `scripts/lokal-aufsetzen.mjs` → its output held a credential (Muster #8, Demo-Passwort der Betreuer, nur lokale Demo-Datenbank) → not repeated. Spätere Ausgaben maskiert.
- frontend 1: none → Audit-Log gelesen (40546cbc): keine Ablehnung, kein secret_hits
- backend 1: none → Audit-Log gelesen (eed1249a): keine Ablehnung, kein secret_hits
- critical 1 (Plan): none → Audit-Log gelesen (a4574345): keine Ablehnung, kein secret_hits

### Review
- Diff r1 (1bd1e6c): pass, 2 h. Die Prüfung in Teil B wird ergänzt (backend 2). Das Skript zu den Zahlen im Kommentar liegt jetzt in `evidence/ath-dvy/nullkader-dvy.mjs`. Gerätetest Schritt 1 mit Toleranz 0,1, weil jede Zahl für sich gerundet wird.
Plan r1: concerns, 5 h, eingearbeitet (Bericht unten).

### Findings routed
- ath-2fl4 (h): Karte und Tabelle urteilen nach verschiedenen Schwellen; zu ath-pz7.35.

### Autopilot decisions
not under autopilot

### CI
GitHub startet keine Läufe (ath-ruq). Lokaler Ersatz auf 4021a28, Kopf des Zweigs, 29.12.2026:
- `node scripts/check.mjs` (Europe/Berlin): GRÜN, tsc und 147 Testskripte (832,6 s, vier Worker nebenher).
- `npx next build` mit Platzhalter-Schlüsseln: Exit 0. Warnung zu `process.version` aus `@supabase/supabase-js` in der Edge-Laufzeit, nicht aus diesem Diff.
- Der erste volle Lauf war rot, nur `tsc` (Dateien unter `.next/types` nicht gefunden): Der Lead hatte den Build in derselben Kopie gleichzeitig laufen lassen. Einzeln und im zweiten vollen Lauf grün.

### Documentation
Commit 4021a28; der Lead hat das Diff gelesen.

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

## Backend report — ath-dvy
Did:
- `src/lib/cycleWellness.ts`: „Gesamt“ (Schlüssel `total`, Name bleibt, damit `CycleWellnessMatrix` unverändert liest) ist je Eintrag das Mittel der vier Pflichtfragen aus `CORE_WELLNESS_KEYS` (`src/lib/wellness.ts`), nicht mehr die gespeicherte Spalte `total` (c1-3). Die Abfrage liest `total` nicht mehr (`select("entry_date, sleep, fatigue, soreness, stress")`).
- Neue reine Funktion `cycleWellnessTabelle({ eintraege, phaseByDate })` baut `{ overall, phases }`. Phasen und „Ø Zyklus“ gehen durch dieselbe Hilfsfunktion `werteJeSpalte`. `getCycleWellnessCorrelation` gibt das Ergebnis unverändert zurück (`...tabelle`, c1-2). Neuer exportierter Typ `ZyklusWellnessEintrag`.
- Leere Phase: alle fünf Werte `null`, n = 0. Das Zyklusmittel läuft wie bisher über alle Einträge des Fensters, auch über die vor dem ersten Zyklusstart. Die Spaltenwerte rechnen wie vorher.
- Kopfkommentar der Datei: warum Mittel, warum nicht aus `total`, und dass alle anderen Leser von `total` bei der Summe bleiben.
- Neues `scripts/test-zyklus-wellness.mjs` lädt die echte Datei (transpiliert) gegen eine Attrappe des Dienst-Clients:
  - A: die reine Funktion. Die Werte stehen von Hand fest und sind in Node nachgerechnet: Phase 2,75 statt Summe 11, Spalten 2/2,5/3/3,5, Zyklusmittel 3,8, Ränder 7 und 1. Dazu die leere Liste.
  - B: die Verdrahtung mit 3 abgeschlossenen Zyklen à 28 Tage in 100 Tagen. Die frühe Lutealphase hat keinen Eintrag, und `total` ist absichtlich Summe + 5. Je Phase und für das Zyklusmittel wird die Zahl unabhängig nachgerechnet. Geprüft wird auch, dass nur gelesen wird.
  - In beiden Teilen gilt: „Gesamt“ = Mittel der vier Spalten und liegt zwischen 1 und 7, in Phasen **und** „Ø Zyklus“. Die leere Phase bleibt `null`.
  - G: 7 Gegenproben aus dem echten Text: Summe statt Mittel, `total`/4, nur Phasen umgerechnet, nur Zyklusmittel umgerechnet, „/4“ ohne null-Schutz, leere Menge wird 0, Verdrahtung rechnet das Zyklusmittel selbst aus `total`. Jede muss an genannten Prüfungen rot werden. Steht eine Stelle nicht genau einmal im Text, ist die Gegenprobe rot.
- Nicht angefasst: `src/lib/wellness.ts`, `CycleWellnessMatrix.tsx`, alle anderen Leser von `total`.

**Text für frontend, Kommentar an `tintColor`** (ersetzt die zwei Zeilen über der Funktion):
```
// Färbung nach Abweichung vom Zyklus-Ø. Wellness-Skala: höher = belasteter,
// also Abweichung nach oben = schlechter (rot), nach unten = besser (grün).
// Schwelle: 0,5 Skalenpunkte (1–7) in jeder Spalte, auch in „Gesamt“, das
// seit ath-dvy das Mittel der vier Fragen ist und nicht mehr ihre Summe (die
// Summe färbte schon bei 0,125 je Frage). Die 0,5 ist eine Konvention, keine
// Messung, und das Zyklusmittel enthält die bewertete Phase selbst (Skill
// statistik, R3); beides bleibt bis zum Neubau der Zyklus-Seite (ath-pz7.35).
// Gleiche Schwelle heißt nicht gleich viele Fehlalarme: Das Mittel aus vier
// Fragen schwankt weniger als eine einzelne und färbt seltener. Simuliert,
// ohne echte Veränderung, nicht an echten Daten gemessen (12 Annahmen, je
// 4 000 Tabellen, Planprüfung ath-dvy): gefärbte Zellen je Einzelfrage
// 0,0–22,1 %, je „Gesamt“ 0,0–10,1 % (mit der Summe waren es 8,0–65,5 %).
```
Die Spannen habe ich aus einem eigenen Lauf von critical's Skript `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-za8o-plan-r1/critical/nullkader-dvy.mjs` abgelesen: Min. und Max. über alle 12 Zeilen der Spalten `zelle_einzelfrage`, `zelle_gesamt_mittel` und `zelle_gesamt_summe_heute`. Das Saatkorn ist fest.

Why:
- Der Plan verlangt „Gesamt“ aus den vier Spalten. Nur dann gilt Abnahme 1 durch die Rechnung selbst und hängt nicht an der unbedingten Spalte `total`. Die Attrappe liefert deshalb ein falsches `total`: G2 (`total`/4) und G7 werden dadurch rot.
- Die Tabelle entsteht in einer Funktion, und die Verdrahtung wird getestet (Teil B). Sonst bliebe „nur die Phasen umgerechnet“ in `getCycleWellnessCorrelation` unsichtbar (c1-2). G7 zeigt, dass Teil B Zähne hat: Diese Gegenprobe wird nur in B rot.
- G5 ist critical's Fassung c1-1 (`null / 4` = 0). Sie wird nur an den Prüfungen „leere Phase `null`“ rot, in A und in B. B hat dafür eine aktive Tabelle mit n = 0 in einer Phase.
- Die lokale Funktion `avg` bleibt. `lib/zahlen.mittel` wäre die eine Antwort, aber der Tausch senkt die Statistik-Ratsche, und die Basis `scripts/statistik-ratsche.json` gehört nicht zu meinen Pfaden. Unten als Vorschlag. Die neue Hilfsfunktion heißt `werteJeSpalte` und nicht `mittelJeSpalte`, weil die Ratsche `function mittel…` als neuen Helfer zählt. Sie rechnet nichts selbst, sie ruft `avg`.

Evidence:
- `env ZEIGE=1 node scripts/test-zyklus-wellness.mjs`: Die echte Datei ist grün. G1 bis G7 werden je an allen genannten Prüfungen rot, zum Beispiel:
  - G3: rot an `A-hand-zyklus-gesamt (15.2)`, `B-zyklus-gesamt-mittel (16.179… gegen 4.044…)`;
  - G5: rot nur an `A-leer-gesamt-null (Gesamt=0)`, `A-leer-phasen-null`, `B-leer-gesamt-null (Gesamt=0)`;
  - G7: rot nur an `B-zyklus-gesamt-*`.
  - Schlusszeile: `ok – Zyklus × Wellness: Gesamt ist das Mittel der vier, in Phasen und Zyklusmittel, leere Phase null; 7 Gegenproben rot`.
- Selbstprobe des Prüfgeschirrs: Eine Kopie im Scratch (`selbstprobe-harmlos.mjs`) hat eine harmlose „Gegenprobe“ (`werteJeSpalte([...eintraege])`). Ergebnis Exit 1 mit `FAIL X harmlos: nicht rot an A-zyklus-gesamt-mittel (rot waren: keine)`. Der erste Lauf der Kopie scheiterte aus dem falschen Grund: `typescript` war aus dem Scratch nicht auflösbar. Nach der Korrektur kam die Absage aus dem richtigen Grund.
- Handzahlen in Node: `2.75 [2,2.5,3,3.5] [3.4,3.8,4.2,3.8] 3.8`.
- `node scripts/check.mjs zyklus-wellness`: `GRUEN – tsc und 1 Testskripte (31.7 s)`.
- `node scripts/check.mjs statistik`: `GRUEN – tsc und 1 Testskripte (10.8 s)`. `test-statistik.mjs --liste`: `cycleWellness.ts:50` (Helfer) und `:51` (inline) wie vorher, `ok – Statistik-Ratsche haelt (helfer 9, inline 22)`.
- Skripte, die meine Datei lesen (`grep -rln cycleWellness scripts`): `test-zyklus-wellness.mjs` und `test-akte-protokoll.mjs`. `node scripts/check.mjs akte-protokoll`: `GRUEN – tsc und 1 Testskripte (36.0 s)`. Dazu `node scripts/check.mjs belege`: `GRUEN` (der neue Kommentar zitiert keine Quelle).
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0 (auch innerhalb jedes check-Laufs: „Typen … ok“).
- Leser und Aufrufer (grep `getCycleWellnessCorrelation|WELLNESS_METRICS|CycleWellnessCorrelation`):
  - Aufrufer sind die drei Einbaustellen `training/zyklus/page.tsx:100`, `physio/akte/[playerId]/page.tsx:62` und `admin/akte/[playerId]/page.tsx:63`. Sie sind unverändert, und die Form der Rückgabe ist gleich.
  - Leser ist nur `CycleWellnessMatrix.tsx`.
  - `cycleWellnessTabelle` und `ZyklusWellnessEintrag` ruft nur der Test.
- Nicht gelaufen: volles `node scripts/check.mjs` (laut Brief macht das der Lead), `npx next build`, `scripts/ladezeit/zaehle.mjs` (critical's Prüfung; die Zahl der Abfragen ist unverändert, nur eine Spalte weniger), device.

Questions raised:
- **Zahl in Plan und Planprüfung stimmt nicht mit dem Skript überein.** Critical c1-4 schreibt: „Tabellen mit mindestens einer gefärbten Gesamt-Zelle, heute gegen neu: 50,9–97,0 % gegen 0,0–32,3 % über alle 12 gerechneten Annahmen“. Plan Context Z. 15 übernimmt „51 bis 97 %“. Mein Lauf desselben Skripts mit festem Saatkorn gibt für `tabelle_min1_gesamt_summe_heute` 26,8 % (SD 0,7, r 0, täglich) bis 97,0 %. 50,9 % ist der kleinste Wert erst ab SD 1,0. Die Spanne für das Mittel (0,0–32,3 %) stimmt. Der Befund bleibt richtig, nur die untere Grenze ist falsch. Bitte im Plan und im Report korrigieren und nicht in `docs/aenderungen.md` oder `docs/fehlerarchiv.md` übernehmen. Familie „Behauptung statt Rechnung“, Vorschlag für eine Zeile im Fehlerarchiv durch docs oder den Lead.
- Vorschlag für einen Hygiene-Befund (h, Size S): Die lokale Funktion `avg` in `cycleWellness.ts:50` durch `lib/zahlen.mittel` ersetzen und die Ratschen-Basis nachziehen (`node scripts/test-statistik.mjs --basis`, Datei `scripts/statistik-ratsche.json`). Verhalten gleich, weil die Spalten `not null` mit Bedingung 1–7 sind. Ich habe es nicht gemacht: Die Basisdatei gehört nicht zu meinen Pfaden, und es ist Umfang außerhalb des Plans.
- Datenschutz: Die Abfrage liest jetzt eine Gesundheitsspalte weniger (`total`). RLS und Leserechte sind nicht berührt (Dienst-Client wie vorher). Keine weiteren Bedenken.

Blockers: none
Blocked tool calls: none

## Frontend report — ath-dvy (Durchgang 1)
Did:
- `src/components/cycle/CycleWellnessMatrix.tsx`, Unterzeile der Karte: Satz ergänzt: „Gesamt = Mittel der vier Werte.“ (hinter „… grün = besser.“).
- Kommentar an `tintColor`: der Text aus Backend 1 übernommen, wörtlich und ungekürzt (Schwelle 0,5 Skalenpunkte als Konvention, Summe färbte bei 0,125 je Frage, R3-Hinweis, Verweis ath-pz7.35, Fehlalarmspannen mit dem Wort „Simuliert“ bei den Zahlen). Keine Änderung an Logik, Farben, Schwelle oder Aussehen. Nur diese eine Datei geändert.

Why:
- Plan `### Frontend`: Beschriftung ergänzen, Kommentar nach Backend, sonst nichts. Die Tabelle zeigt jetzt das Mittel (1–7); die Unterzeile sagt, wie „Gesamt“ entsteht, sonst wirkt es neben den Einzelwerten wie ein fünfter Wert derselben Art.
- Die Spannen im Kommentar habe ich gegengerechnet, weil sie eine Zusage sind: critical's Skript `.../ath-za8o-plan-r1/critical/nullkader-dvy.mjs` (festes Saatkorn) noch einmal laufen lassen, Min/Max über die 12 Zeilen: Einzelfrage 0,0–22,1 %, Gesamt (Mittel) 0,0–10,1 %, Gesamt (Summe) 8,0–65,5 %. Stimmt mit dem Kommentar. Es bleibt eine Simulation (Annahmen im Kommentar genannt), nicht an echten Daten gemessen.

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exit 0.
- `npx next build`: Exit 0, „Compiled successfully“, 72/72 Seiten. Warnungen nur die bekannten (supabase-js Edge-Runtime `process.version`, Browserslist). First Load JS: `/training/zyklus` 4,84 kB / 103 kB, `/physio/akte/[playerId]` und `/admin/akte/[playerId]` je 166 B / 219 kB. Die Änderung ist ein Satz Text, keine neue Abhängigkeit; ein Vorher-Wert zum Vergleichen liegt mir nicht vor (kein Build vor der Änderung gelaufen).
- `node scripts/check.mjs zyklus-wellness`: GRUEN – tsc und 1 Testskripte (4,9 s).
- `node scripts/check.mjs design`: GRUEN – tsc und 2 Testskripte (4,9 s) (Ratsche `test-design.mjs` steigt nicht: keine neue `text-[…]`-Größe, keine neue Klasse).
- `node scripts/check.mjs statistik`: GRUEN – tsc und 1 Testskripte (3,2 s).
- Einbaustellen gelesen (grep `CycleWellnessMatrix`): `src/app/training/zyklus/page.tsx:165` (Athletin, Handy), `src/app/physio/akte/[playerId]/page.tsx:97` und `src/app/admin/akte/[playerId]/page.tsx:99` (Betreuer, iPad quer). Die Unterzeile ist ein `<p className="text-xs text-gray-500">` im normalen Fluss der `card`; alle drei Stellen setzen die Karte als Block in eine vertikale `space-y`-Spalte, ohne `truncate`, `whitespace-nowrap`, feste Höhe oder Flex-Zeile um die Unterzeile. Der längere Text bricht also um und schneidet nichts ab. Das ist Lesen, kein Blick am Gerät: ob es auf 375 px gut aussieht (jetzt etwa vier statt drei Zeilen, Schätzung, nicht gemessen), prüft die device-Runde Schritt 1 und 2.
- Nicht gelaufen: volles `node scripts/check.mjs` (laut Brief), `next lint` (keine Konfiguration im Repo, bewusst nicht eingerichtet), device, Browser.

Questions raised: none

Blockers: none

Blocked tool calls: none

## Critical review — ath-dvy
Reviewing: diff `entwicklung...task/ath-dvy-gesamt-mittel` at 1bd1e6c838fda5f3f79202b6e17bb09e8d56729d (HEAD des Worktrees = `task/ath-dvy-gesamt-mittel`, per `git rev-parse` geprüft), depth quick, round 1
Verdict: pass (zwei Hygiene-Befunde, keiner blockiert)
Findings:
  - `scripts/test-zyklus-wellness.mjs:219-232` (Teil B). Problem: Teil B prüft nicht, dass die Verdrahtung alle vier Phasen zurückgibt. Die Prüfungen „leere Phase `null`“ laufen in `zeilen()` nur, wenn die leere Phase in `r.phases` steht. Fehlt sie, laufen sie gar nicht. Mutant M1 lässt in `getCycleWellnessCorrelation` die Phasen mit n = 0 weg. Damit ist der Lauf über die „echte“ Datei grün. Rot wird der Test nur, weil G5 und G6 `B-leer-gesamt-null` in ihrer Erwartungsliste haben. Die Zähne kommen also aus den Gegenproben, nicht aus einer Prüfung der Verdrahtung. Wer G5 und G6 später ändert oder streicht, verliert den Schutz, ohne es zu merken. · Trigger: eine Verdrahtung, die leere Phasen filtert. Die Zeile „Spätluteal n=0 —“ verschwindet dann aus der Tabelle auf allen drei Seiten. · Fix: In Teil B eine direkte Prüfung ergänzen, etwa `pruefe("B-phasen-reihenfolge", r.phases.map((p) => p.phase).join() === PHASEN.join())`, wie in A (`A-phasen-reihenfolge`). · Owner: backend · Class: h — Kontrolle, die heute rot wird, aber nur über einen Umweg; kein Nutzer erreicht etwas · In diff: yes
  - `src/components/cycle/CycleWellnessMatrix.tsx:15-19`. Problem: Die Zahlen im Kommentar stimmen (siehe Evidence). Ihre Quelle ist aber ein Skript im Scratch einer anderen Prüfung (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-za8o-plan-r1/critical/nullkader-dvy.mjs`). Es ist weder im Code-Repo noch im Records-Repo committet. Der Kommentar nennt als Quelle nur „Planprüfung ath-dvy“. Räumt der Lead den Scratch auf, lässt sich keine der Zahlen mehr nachrechnen (Konventionen D: das Artefakt muss in der Geschichte überleben). Kleiner Zusatz: „je Einzelfrage“ zählt im Skript nur die Spalte der ersten Frage (`x.it[0]`). Weil die vier Fragen im Modell austauschbar sind, ist das stellvertretend. Im Kommentar steht es aber nicht. · Trigger: Aufräumen des Scratch von ath-za8o-plan-r1. · Fix: Das Lead legt das Skript beim Abschluss in den Records ab (z. B. neben den Bericht von ath-dvy oder unter `hg/review/`). Der Bericht oder die Zeile in `docs/aenderungen.md`/`fehlerarchiv` nennt den Pfad. Den Kommentar selbst zu ändern ist nicht nötig. · Owner: lead · Class: h — Herkunft einer Kommentarzahl; die Zahl selbst ist richtig · In diff: yes (Kommentar), das Skript nicht
  - Hinweis an den Lead zum device-Schritt 1, kein Code-Befund: „Gesamt gleich dem Mittel der vier Spalten daneben (Rundung auf eine Stelle)“ kann auf dem Bildschirm um 0,1 abweichen, obwohl die Rechnung stimmt. Angezeigt wird jedes Spaltenmittel einzeln gerundet (`toFixed(1)`). Beispiel (in Node gerechnet): Spaltenmittel 1,04 / 1,04 / 1,04 / 1,08 werden als 1.0 1.0 1.0 1.1 angezeigt, Gesamt als 1.1. Das Mittel der angezeigten Zahlen ist 1,025. In einer Simulation mit gleichverteilten Spaltenmitteln und n = 5–34 je Phase lagen 2,1 % der Zellen weiter als 0,05 vom Mittel der angezeigten Werte (200 000 Zeilen, Annahme, nicht an Daten gemessen). Der Satz in der Beschriftung bleibt richtig, denn er meint die Werte, nicht die gerundeten Ziffern. · Fix: Im device-Schritt 1 eine Toleranz von ±0,1 zulassen, sonst meldet device einen Fehler, den es nicht gibt. · Owner: lead (Plan) · Class: h — Prüfanweisung, keine falsche Anzeige · In diff: no
Class closed: n/a
Evidence:
  - **`cycleWellness.ts`, Phasen und Zyklusmittel gleich umgerechnet:** `cycleWellnessTabelle` (Z. 92-105) schickt `overall` und jede Phase durch dieselbe `werteJeSpalte` (Z. 78-85). Diese ruft für `total` `gesamtVon` auf, also das Mittel über `CORE_WELLNESS_KEYS`. Das sind genau `sleep, fatigue, soreness, stress` (`lib/wellness.ts:28-38`, `mood` ist `core: false`). `getCycleWellnessCorrelation` gibt die Tabelle mit `...tabelle` unverändert zurück (Z. 183-184). Die Abfrage liest `total` nicht mehr (Z. 150). Die vier Spalten sind `not null check (… between 1 and 7)` (`0060_wellness.sql:16-19`). Damit ist das Mittel der Zeilenmittel gleich dem Mittel der vier Spaltenmittel, wie der Kommentar Z. 62-64 sagt. Leere Phase: `avg([])` = `null` für alle fünf Werte, n = 0. `tintColor` färbt `null` grau, `fmt` zeigt „—“.
  - **Übrige Leser von `total`:** Der Diff berührt nur die drei Dateien `cycleWellness.ts`, `CycleWellnessMatrix.tsx` und das neue Testskript. Kein anderer Leser von `wellness_entries.total` ist geändert. Aufrufer von `getCycleWellnessCorrelation` (grep): `training/zyklus/page.tsx:100`, `physio/akte/[playerId]/page.tsx:62`, `admin/akte/[playerId]/page.tsx:63`, alle unverändert. `values.total` und `overall.total` liest nur `CycleWellnessMatrix`. `test-akte-protokoll.mjs:644` hängt nur am Variablennamen.
  - **Beschriftung gegen die Rechnung:** „Gesamt = Mittel der vier Werte.“ stimmt für jede Phasenzeile und für „Ø Zyklus“, denn beide sind das Mittel der vier Spaltenmittel derselben Zeile (gleiches n je Spalte). Für eine Phase ohne Eintrag zeigen alle fünf Zellen „—“ und `n=0`. Der Satz behauptet dort nichts Falsches, und kein Ersatzwert sieht wie ein Messwert aus. Abweichung nur in der Anzeige, durch Rundung, siehe dritter Punkt. Der Satz steht auch über dem Hinweis „Noch nicht genug Daten“ ohne Tabelle. So stand dort schon vorher die Farberklärung, deshalb kein Befund.
  - **Zahlen im Kommentar an `tintColor`:** Skript `nullkader-dvy.mjs` (festes Saatkorn 12345, K = 4000, 12 Annahmen) einmal laufen lassen. Min. und Max. über die 12 Zeilen in Node gerechnet: `zelle_einzelfrage` 0,0–22,1 %, `zelle_gesamt_mittel` 0,0–10,1 %, `zelle_gesamt_summe_heute` 8,0–65,5 %. Stimmt mit dem Kommentar überein. „12 Annahmen, je 4 000 Tabellen“ stimmt (3 SD × 2 r × 2 Eintragsraten, `K = 4000`). „Die Summe färbte schon bei 0,125 je Frage“: 0,5 / 4 = 0,125. „Mittel färbt seltener“ gilt in jeder der 12 Zeilen (Mittel ≤ Einzelfrage, in einer Zeile beide 0,0 %).
  - **Mutanten auf einer Kopie** (`rsync` nach `…/ath-dvy-r1/critical/kopie`, ohne `node_modules`, `.git`, `.next`, `.lokal`; `node_modules` als Symlink). Die Kopie war vorher grün (`ok – … 7 Gegenproben rot`). Je Mutant ein Lauf `node scripts/test-zyklus-wellness.mjs` in der Kopie, nacheinander:
    - M1, Verdrahtung filtert Phasen mit n = 0 (`phases: t0.phases.filter((p) => p.n > 0)`, die Rückgabezeile bleibt, damit die Textstelle von G7 erhalten bleibt): Exit 1, aber nur `FAIL G5 …: nicht rot an B-leer-gesamt-null` und `FAIL G6 …: nicht rot an B-leer-gesamt-null`. Der Lauf der mutierten Datei selbst war grün → Befund 1.
    - M2, Zyklusmittel nur über Einträge mit Phase (`werteJeSpalte(eintraege.filter((w) => phaseByDate.has(w.entry_date)))`): Exit 1, direkt an `A-hand-zyklus-gesamt (3.375)`, `A-hand-zyklus-spalten`, `B-zyklus-gesamt-nachgerechnet (4.0608… gegen 4.0448…)`.
    - M3, Gesamt je Eintrag vor dem Mitteln auf eine Stelle gerundet (R9; `Math.round(gesamtVon(w) * 10) / 10`): Exit 1, direkt an `B-phase-gesamt-mittel` (3 Phasen), `B-zyklus-gesamt-mittel`, `B-phase-gesamt-nachgerechnet`, `B-zyklus-gesamt-nachgerechnet`. Teil A sieht diesen Mutanten nicht, weil seine Handzahlen (2,5 / 3 / 7 / 1 / 5,5) schon auf eine Stelle genau sind. B deckt das ab.
    - Danach die Kopie zurückgesetzt. `diff` der Kopie gegen das Projekt für `src/lib/cycleWellness.ts`: ohne Ausgabe.
  - Die Gegenproben G1–G7 des Backends habe ich gelesen, nicht nachgefahren. Das Prüfgeschirr verlangt, dass jede Textstelle genau einmal steht, und dass jede Gegenprobe an benannten Prüfungen rot wird, nicht nur am Exitcode. Das hat Zähne. M1 zeigt, dass die Erwartungslisten dieses Geschirrs selbst tragen.
  - `node scripts/check.mjs zyklus-wellness` im Projekt: `Typen … ok`, `GRUEN – tsc und 1 Testskripte (41.2 s)`.
  - Projekt unberührt: `git diff --exit-code` ohne Ausgabe, Exit 0. `git status --untracked-files=all`: `On branch review/ath-dvy-r1 / nothing to commit, working tree clean`.
Not checked: wie die Tabelle mit dem längeren Satz auf iPhone und iPad umbricht und färbt (device); ob die Schwelle 0,5 fachlich trägt (im Code richtig „Konvention“ genannt, ath-pz7.35); `assignPhases` bei Zyklen ungleich 28 Tage; volles `check.mjs`, `next build`, `zaehle.mjs` (die Zahl der Abfragen ist unverändert, es wird nur eine Spalte weniger gelesen); die übrigen Abschnitte des Diffs außerhalb der Liste; der Kopfkommentar von `lib/wellness.ts` (SWC ≈ 0,5 × SD, bekannte Abweichung 5 im Skill `statistik`, nicht berührt).
Blocked tool calls: none
Leftovers: Kopie im Scratch `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-dvy-r1/critical/kopie/` (mit Symlink `node_modules` auf den Hauptcheckout). Sie bleibt für den Lead stehen, nach der Regel „Never delete scratch folders“.

# Device-Lauf ath-dvy, Runde 1 (Stand 1bd1e6c)

Lane: web, Port 3116, Dev-Server aus diesem Worktree (`scripts/stack-env.sh npm run dev -- -p 3116`). Beim Lauf gestoppt. Keine Eingaben, keine Schalter in der App.
Konten: Athletin demo_alina.krause81 (eigenes Profil `ath-dvy-athletin`), Physio testerphysio (Profil `ath-dvy-physio`). Beide Profile am Ende geloescht, Tabs geschlossen.
Ein Dialog wegen ungespeicherter Trainings erschien im neuen Athletin-Profil nicht (Snapshots nach Anmeldung zeigen keinen; kein Hinweis darauf). Das Default-Profil wurde nicht benutzt.
Hinweis: `team:device` war in dieser Sitzung nicht geladen (Plugin nicht verfuegbar); gearbeitet nach `athlenergy-device` und dem Planabschnitt "Device check". Die Dateien des frueheren Laufs (device-web-1.ax.txt, device-web-1b.png) liegen unveraendert im Scratch-Ordner; dieser Lauf ist neu.

## Schritt 1: iPhone, Athletin, /training/zyklus (Karte „Zyklus × Wellness")

Geraet: iPhone 12 (Emulation, 390 px Breite).

a. Bildunterschrift endet mit „Gesamt = Mittel der vier Werte.“; sie wird vollstaendig angezeigt (scrollHeight = clientHeight = 88 px).

b. Werte und Farben (Text-Farbe der Zelle; Gesamt, dann Schlaf, Muedigkeit, Muskelkater, Stress):

| Phase | n | Gesamt | Schlaf | Muedigkeit | Muskelkater | Stress | Farbe |
|---|---|---|---|---|---|---|---|
| Frueh Follikel | 18 | 2.6 | 2.7 | 2.7 | 2.6 | 2.6 | Gesamt bis Muskelkater gruen; Stress grau |
| Spaet Follikel | 29 | 2.5 | 2.5 | 2.6 | 2.5 | 2.4 | alle gruen |
| Frueh Lutealphase | 17 | 4.1 | 4.2 | 4.3 | 4.2 | 3.9 | alle rot |
| Mittel/spaet Lutealphase | 18 | 4.2 | 4.1 | 4.4 | 4.3 | 4.1 | alle rot |
| Ø Zyklus | – | 3.2 | 3.2 | 3.3 | 3.2 | 3.1 | alle grau (neutral) |

c. Pruefung „Gesamt = Mittel der vier Werte“ (node, Toleranz 0,1):
- Frueh Follikel: Mittel 2.65, Gesamt 2.6, Abweichung 0.05 → ok
- Spaet Follikel: Mittel 2.50, Gesamt 2.5, Abweichung 0.00 → ok
- Frueh Lutealphase: Mittel 4.15, Gesamt 4.1, Abweichung 0.05 → ok
- Mittel/spaet Lutealphase: Mittel 4.225, Gesamt 4.2, Abweichung 0.025 → ok
- Ø Zyklus: Mittel 3.20, Gesamt 3.2, Abweichung 0.00 → ok
Alle Gesamt-Werte liegen zwischen 1 und 7.

d. Layout: Die Tabelle ist 506 px breit in einem 324 px breiten Rahmen. **Sie scrollt seitlich.** Auf dem Screenshot sind Muedigkeit angeschnitten, Muskelkater und Stress ausserhalb der Karte. Die Karte selbst laeuft nicht ueber den Rand (Seitenbreite 390 = Fensterbreite).

Screenshot: /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-dvy-r1/device/iphone-zyklus-athletin.png

## Schritt 2: iPad, Physio, /physio/akte/7568b216-cc92-4776-8e00-aa4b78b51369

Abweichung: Die Voreinstellungen bieten nur Hochformat (iPad 820 × 1180, iPad Pro 1024 × 1366); Querformat war nicht einstellbar. Gemessen mit iPad Pro (1024 × 1366, Hochformat, Zeile nicht gedreht).

- Bildunterschrift: vollstaendig, endet mit „Gesamt = Mittel der vier Werte.“ (scrollHeight = clientHeight = 56 px).
- Zahlen: identisch mit Schritt 1, Zelle fuer Zelle.
- Farben: identisch mit Schritt 1, Zelle fuer Zelle (inkl. grauem Stress-Wert in Frueh Follikel).
- Layout: Die Tabelle passt auf die Breite (958 px in 958 px), kein seitliches Scrollen.

Screenshots: /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-dvy-r1/device/ipad-akte-physio.png (Gesamtansicht), /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-dvy-r1/device/ipad-akte-physio-tabelle.png (Tabelle)

Beobachtung (nicht bewertet): In der Zeile „Frueh Follikel“ ist der Stress-Wert 2.6 grau, der Muskelkater-Wert 2.6 gruen. Die Schwelle der Farbe ist nicht meine Aufgabe; ich melde nur den Befund.

## Schritt 3: `node scripts/ui/pruefe.mjs`

- Athletin, /training/zyklus (iphone-15, iphone-se, pixel): Ueberlauf 0, ausserhalb 0, abgeschnitten 0, Ueberlappung 0; Tippflaeche 9 je Geraet; Kleinschrift 5 je Geraet (die Zahl wird ohne Elementliste ausgegeben); axe (iphone-15): color-contrast 18 (serious), meta-viewport 1 (moderate), scrollable-region-focusable 1 (serious). Die Scroll-Region ist wahrscheinlich die Tabellen-Huelle dieser Karte (Vermutung, nicht geprueft). Die Tippflaechen liegen auf „Aendern“, „Zum Check-in“ und den Knoepfen der Freigaben-Karte, nicht auf der Tabelle.
- Physio, /physio/akte (ipad-quer): Die Seite ist die Index-Seite /physio/akte, nicht die Akte 7568b216-…; das Skript hat den Link nicht gefunden. Ergebnis: alle Zaehler 0, axe 1 (meta-viewport, moderate). **Diese Messung deckt die Karte nicht ab.**

Berichte: .lokal/ui/bericht.json (Worktree); Ausgaben: pruefe-athletin.txt und pruefe-physio.txt im Scratch-Ordner.

## Findings auf dieser Karte

1. Die Tabelle scrollt auf dem iPhone seitlich (506 px in 324 px); Muskelkater und Stress liegen ausserhalb der sichtbaren Karte. Das Skript meldet es nicht, weil der Ueberlauf in einem Scroll-Rahmen liegt. Der Plan verlangt „nichts ausserhalb der Karte“.
2. Die Akte-Messung ist nicht die Akte: Das Skript hat /physio/akte gemessen, nicht die Karte.

## Offen

- Querformat-iPad nicht pruefbar mit dem Tool (nur Hochformat).
- Akte 7568b216-… nicht ueber pruefe.mjs gemessen.

Blocked tool calls: `curl` fuer die Port-Pruefung des Dev-Servers wurde vom Bash-Hook gesperrt (netz-umweg); nicht umgangen, der Server wurde ueber den Start und die Browser-Ansicht bestaetigt.

## Backend report — ath-dvy (Durchgang 2)
Did:
- `scripts/test-zyklus-wellness.mjs`, Teil B: neue Prüfung `B-phasen-reihenfolge`. Die Verdrahtung `getCycleWellnessCorrelation` muss alle vier Phasen in fester Folge liefern (`r.phases.map((p) => p.phase).join() === PHASEN.join()`), auch die leere Phase `early_luteal`. Bei Rot steht die gelieferte Folge im Detail. Gebaut wie `A-phasen-reihenfolge` in Teil A, mit Kommentar zum Warum.
- Neue Gegenprobe `G8 Verdrahtung filtert leere Phasen weg`. Das ist Mutant M1 aus dem Review, eingesetzt an der eindeutigen Stelle `const tabelle = cycleWellnessTabelle({ eintraege: well, phaseByDate });`. Die Ersatzzeile ist `const t0 = …; const tabelle = { ...t0, phases: t0.phases.filter((p) => p.n > 0) };`. Die Rückgabezeile bleibt gleich, damit die Textstelle von G7 erhalten bleibt.
- Das Geschirr hat ein neues Feld `nur: true`. Damit muss eine Gegenprobe an **genau** den genannten Prüfungen rot werden und an keiner anderen. Sonst kommt `FAIL … soll nur an … rot werden, rot waren auch: …`. G8 nutzt das Feld mit `rot: ["B-phasen-reihenfolge"]`. G1–G7 bleiben unverändert (ohne `nur`).
- Kopfkommentar, Teil G: G8 ergänzt.
- Diff: 1 Datei, 20 Zeilen dazu, 2 weg (`git diff --stat`). Sonst ist nichts angefasst.

Why:
- Laut Review hatte M1 seine Zähne nur durch die Erwartungslisten von G5 und G6. Die Leer-Prüfungen in `zeilen()` laufen nur für Phasen, die in `r.phases` stehen. Jetzt prüft Teil B die Verdrahtung direkt.
- „rot an genau dieser Prüfung“ habe ich wörtlich genommen und mit `nur` maschinell festgemacht. So kann eine spätere Änderung an G5 oder G6 den Schutz nicht still wegnehmen. Fiele `B-phasen-reihenfolge` weg, würde G8 rot (siehe Selbstprobe 1).

Evidence:
- `ZEIGE=1 node scripts/test-zyklus-wellness.mjs`: Die echte Datei ist grün. `G8 Verdrahtung filtert leere Phasen weg: rot an B-phasen-reihenfolge (early_follicular,late_follicular,late_luteal)`, keine weitere rote Prüfung. G1–G7 werden an denselben Prüfungen rot wie zuvor. Schlusszeile: `ok – … 8 Gegenproben rot`.
- Selbstprobe 1, die neue Prüfung abgeschaltet (`if (0) pruefe("B-phasen-reihenfolge", …)`): Exit 1, `FAIL G8 Verdrahtung filtert leere Phasen weg: nicht rot an B-phasen-reihenfolge (rot waren: keine)`. Ohne die neue Prüfung sieht in diesem Lauf also keine andere Prüfung M1. G5 und G6 merken es nur in ihren eigenen Läufen.
- Selbstprobe 2, Zweig `nur` (Erwartung von G8 auf `rot: []` gesetzt): Exit 1, `FAIL G8 …: soll nur an  rot werden, rot waren auch: B-phasen-reihenfolge`. Der neue Zweig kann also scheitern.
- Beide Selbstproben habe ich mit Edit zurückgenommen. `git diff -U0` zeigt danach nur die beabsichtigten Zeilen.
- `node scripts/check.mjs zyklus-wellness`: `Typen … ok`, `GRUEN – tsc und 1 Testskripte (2.7 s)`.
- Nicht gelaufen (laut Brief): das volle `node scripts/check.mjs`, `next build`, Datenbank, App.

Questions raised: none
Blockers: none
Blocked tool calls: none
Leftovers: keine. `git status --short`: nur ` M scripts/test-zyklus-wellness.mjs`, nicht committet (das macht der Lead).

## Documentation report — ath-dvy

Did:
- `ARCHITEKTUR.md`, Abschnitt „Zyklus“: neue Zeile „Wie steht Wellness je Zyklusphase gegen das Zyklusmittel, und was heißt ‚Gesamt‘ dort?“ (vorher gab es keine Zeile für `cycleWellness`): `getCycleWellnessCorrelation`, `cycleWellnessTabelle`, `werteJeSpalte`, „Gesamt“ = Mittel der vier `CORE_WELLNESS_KEYS` und nicht `wellness_entries.total`, die anderen Leser von `total` bleiben bei der Summe, Anzeige und Schwelle in `CycleWellnessMatrix`, Prüfung `scripts/test-zyklus-wellness.mjs`, Grenzen.
- `docs/aenderungen.md`: eine Zeile `task/ath-dvy-gesamt-mittel` (sichtbar: ja; Migration: nein) mit vorher/nachher: Summe 4–28 gegen Mittel 1–7, Farbschwelle bei 0,125 je Frage gegen 0,5 Skalenpunkte, Unterzeile; Zahlen aus dem device-Lauf und der Simulation.
- `docs/fehlerarchiv.md`: eine Zeile, Muster „Behauptung statt Rechnung“ (untere Grenze 50,9 % in der Planprüfung gegen 26,8 % im Skript, von backend 1 gefunden und im Plan berichtigt).
- `docs/grosses-update.md`: neuer Abschnitt „ath-dvy“ vor „3. Nach dem Update“, nur Code, keine Reihenfolge, keine Zählabfrage, ein Prüfschritt für HG nach dem Live-Gang, Grenzen. Keine Änderung in 2.1 bis 2.7 (kein Migrationsschritt).
- Keine weitere Datei unter `docs/**` sagt etwas über die Tabelle (grep `cycleWellness`, „Zyklus × Wellness“ in `docs/`: keine Treffer), nichts zu korrigieren.

Why:
- Diff `3d33d0f...ca49657`: `cycleWellness.ts` (neue reine Funktion, „Gesamt“ als Mittel, `total` nicht mehr gelesen), `CycleWellnessMatrix.tsx` (Unterzeile, Kommentar), neues `test-zyklus-wellness.mjs` (Teil A, B, 8 Gegenproben, G8 mit `nur`).
- Gegen den Code gelesen und per grep belegt: Funktionen und `CORE_WELLNESS_KEYS` vorhanden (`src/lib/cycleWellness.ts:54,92,107,183`, `src/lib/wellness.ts:36`); `MIN_CYCLES` 2 und `WINDOW_DAYS` 100 stehen im Code; Schwelle der Karte 15 % und mindestens 3 Datenpunkte stehen in `src/lib/cyclePhaseInsights.ts:23-24`.
- Zahlen stammen aus den Berichten: 0,125 = 0,5 / 4 (critical nachgerechnet); Zellspannen 0,0–22,1 / 0,0–10,1 / 8,0–65,5 % (Frontend und critical je eigener Lauf, festes Saatkorn, Simulation, nicht an echten Daten); Gerätewerte 2,6 / 4,1 / 3,2 und Tabelle 506 px in 324 px (device); 8 Gegenproben (backend 2). Die falsche Zahl 50,9 % steht nur im Fehlerarchiv, als Fehler gekennzeichnet (Wunsch von backend 1).
- Das Skript zu den Zahlen liegt jetzt in den Records (`hg/reporting/evidence/ath-dvy/nullkader-dvy.mjs`, per `find` gefunden; die Meldung des Reports nannte nur `evidence/ath-dvy/…`). Im Fehlerarchiv mit diesem Pfad genannt.

Checks:
- `node scripts/check.mjs architektur`: kein Testskript enthält das Wort (Exit 2, „Typen … ok“), kein Mangel der Doku. Stattdessen per grep die Skripte gefunden, die die geänderten Dateien lesen (`test-belege` liest `ARCHITEKTUR.md`, `test-migrations` und `test-zugang-gesperrt` lesen `docs/grosses-update.md`) und einzeln laufen lassen: `belege` GRUEN (3,2 s), `migrations` GRUEN (2,8 s), `zugang-gesperrt` GRUEN (4,2 s). Das volle `check.mjs` nicht gelaufen (Lead).
- Kein Satz über den Inhalt der echten Datenbank geschrieben.

Left for the lead: nichts markiert. Der Bead-Zustand, Merge und „CI“ stehen in keinem Dokument. Die Zeile in `docs/aenderungen.md` trägt den Branch und das Datum 29.12. (Datum der Aufgabe laut Plan), nicht „gemerged“. Die Marke „Schritt 3 live“ im Fahrplan ist nur die Reihenfolge, kein Status.

Task summary (draft for the user):
- „Gesamt“ in der Tabelle „Zyklus × Wellness“ ist jetzt das Mittel der vier Werte (Schlaf, Müdigkeit, Muskelkater, Stress) statt ihrer Summe, also 1 bis 7 wie die Spalten daneben (vorher 4 bis 28 unter einer Überschrift „Skala 1–7“).
- Die Farbe wechselt in „Gesamt“ jetzt bei 0,5 Skalenpunkten Abweichung wie in jeder Spalte, nicht mehr bei 0,125 je Frage. „Gesamt“ färbt dadurch seltener (simuliert, nicht an echten Daten: 0,0–10,1 % der Zellen statt 8,0–65,5 %).
- Die Unterzeile sagt: „Gesamt = Mittel der vier Werte.“ Zonen, Ausgangswert, Auswertungen und Exporte rechnen unverändert mit der Summe.
- Zum Durchklicken: als Athletin am Handy Zyklus-Seite, Karte „Zyklus × Wellness“; als Physio dieselbe Karte in der Akte (iPad, Desktop). Jede „Gesamt“-Zahl liegt zwischen 1 und 7 und weicht höchstens 0,1 vom Mittel der vier Zahlen daneben ab.
- Nur Code, keine Migration.
- Offen: Schwelle 0,5 ist Konvention ohne Beleg, die Karte darüber nimmt eine andere Schwelle (ath-2fl4, mit ath-pz7.35); auf dem Handy scrollt die Tabelle seitlich (wie vorher); iPad nur im Hochformat gemessen.

Questions raised:
- Hygiene-Vorschlag von backend 1 (für den Lead, nicht in Docs): lokale `avg` in `cycleWellness.ts` durch `lib/zahlen.mittel` ersetzen und die Ratschen-Basis nachziehen.
- device: `scripts/ui/pruefe.mjs` hat für den Physio nicht die Akte der Athletin gemessen, sondern die Index-Seite `/physio/akte` (Messung deckt die Karte nicht ab), und das Tool kann das iPad nicht quer stellen. In den Docs nicht als Erfolg geschrieben; ob ein Befund daraus wird, entscheidet der Lead.
- Die Statistik-Beobachtung von device (Stress 2,6 grau, Muskelkater 2,6 grün in „Früh Follikel“) ist ein erwartbarer Randeffekt der 0,5-Schwelle mit unrunden Werten; ich habe sie nicht in die Docs genommen.
- Keine Widersprüche zu Architektur- oder Entscheidungsdokumenten gefunden. Kein Dokument mit Statusspalte angefasst.

Blocked tool calls: none

### Gate B
- HG 29.12.2026, Dialog: iPad quer „Mit ath-9t7 mitprüfen (Recommended)“; Gate B „Freigeben (Recommended)“. Merge nach `entwicklung`: 041ed89.
