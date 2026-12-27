## Critical review — ath-pz7.16
Reviewing: plan at a58282d, depth standard, round 1
Verdict: concerns

Kurz: Der Plan trifft die vier Fehler. An drei Stellen würde er aber gebaut, wie er dasteht, einen neuen erreichbaren Fehler erzeugen oder einen alten behalten:
- „Heute“ wird halb umgestellt: Die häufigste Form, `dateKey(new Date())`, steht weder im Bestand noch im Sperrtest.
- Die Regel für Ersatzübungen übersieht die Alternative, die aus dem Wahlverlauf übernommen wird. Gerade dieser Fall steht schon im Fehlerarchiv.
- Die App rechnet danach in Berliner Zeit, die Datenbank weiter mit `current_date`.

Außerdem schreibt der Trainerweg, den der Plan anfasst, ohne Prüfung der Mannschaft in fremde Pläne.

Findings:

  - src/app/training/actions.ts:278, :307, :380; src/app/training/[dayId]/page.tsx:48; src/app/training/page.tsx:40, :100, :197; src/lib/week.ts:29, :47 (und 35 weitere Stellen, siehe Evidence)
    Problem: Der Plan zählt als „heute“ nur `new Date().toISOString().slice(0, 10)` (gezählt 21-mal in 15 Dateien, der Plan sagt 20) und `todayISO`. Daneben gibt es weitere Formen:
    - `dateKey(new Date())`: 37-mal in 31 Dateien, darunter die Startsperre in `saveDayLogs` selbst (Zeile 278).
    - 13 Parameter-Vorgaben `today: Date = new Date()` in 7 Dateien: `weeksSinceStart`, `currentWeekForPlan`, `sessionStats` (3), `rawCurrentWeek`, `activePlan` (2), `loadActivePlan`, `vbgConsent` (3), `relDay`.
    - Weitere `<Datum>.toISOString().slice(0, 10)`: 33 Treffer in 25 Dateien.

    Der Sperrtest verbietet nur die erste Form. Die Frontend-Liste nennt `training/page.tsx`, `training/[dayId]/page.tsx`, `admin/live/page.tsx` und die übrigen Seiten mit `dateKey(new Date())` nicht.
    · Trigger: Einheiten-Plan, 00:30 Berliner Zeit, Server in UTC (Vermutung für Vercel, wie in B-86).
    - `buildTrainingDay` (Backend, danach Berlin) liefert `logDate` = Montag.
    - `training/[dayId]/page.tsx:48` rechnet `startAb(logDate, dateKey(new Date()))` mit dem UTC-Sonntag. Die Seite zeigt „Startet am Mo“ und sperrt den Start. Einheiten-Pläne sind laut `startseite.ts:230` aber „nie gesperrt“.
    - Bleibt Zeile 278 auf `dateKey`, lehnt auch das Speichern ab.

    Heute ist das in sich stimmig, weil beide Seiten UTC nehmen. Erst die halbe Umstellung macht es kaputt (Familie „Halb umgestellt“).
    · Fix: Plantext, Backend 1:
    - Eine Funktion `heuteBerlin(jetzt = new Date()): string` und für Schnittstellen, die ein `Date` wollen, `parseDate(heuteBerlin())`, also lokale Mitternacht des Berliner Tags. Damit verschiebt `dateKey` in keiner Zeitzone noch einmal.
    - Der Bestand nennt alle vier Formen. Backend erzeugt ihn mechanisch, z. B. mit `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-plan/critical/zaehle-heute.mjs`, und der Bericht zeigt danach 0 offene Stellen.
    - Der Sperrtest verbietet `dateKey(new Date())`, jedes `.toISOString().slice(0, 10)` und `.toISOString().split("T")[0]` in `src/` (Ausnahmen mit Grund) und die Vorgabe `= new Date()` an Parametern, die „heute“ meinen.
    - Die Frontend-Liste nennt alle Seiten und Komponenten aus der Zählung, mindestens: `training/page.tsx`, `training/[dayId]/page.tsx`, `admin/live/page.tsx`, `physio/page.tsx`, `physio/termine/page.tsx:22`, `training/physio/page.tsx:20`, `ErfassenKopf`, `BlockMatrix`, `ProgressView:84`, `DiagnosticTrend:87`, `PainTimeline:55`, `FortschrittAnsicht:75`, `SpielReferenzEinstellungen:31`, `BlockCreateForm:31`, die Monitoring-Eingabeseiten (cmj/submax/entry, hrv, wellness, team-wochen, tracker/einrichtung, uebersicht, validierung), `hub/mannschaft/**`, `trainer/page.tsx`.
    · Owner: lead (Plan), danach backend und frontend
    · Class: a — So gebaut, wie der Plan dasteht, sperrt die App Athleten mit Einheiten-Plan jede Nacht zwischen 0:00 und 1:00/2:00 Uhr den Start (und je nach Stand das Speichern).
    · In diff: Plan (ja)

  - src/lib/training/uebungswahl.ts:72-81; src/components/training/TrainingDayView.tsx:1605; src/app/training/actions.ts:189; src/lib/training/rueckblick.ts:47
    Problem: Backend 2 ordnet Sätze nach „Plan-Slot ohne Wahl“ und „Slot mit Wahl“ zu. Der Trainingsmodus stellt aber auch ohne gespeicherte Wahl die Alternative ein: Er übernimmt die jüngste Wahl des Athleten aus anderen Wochen (Quelle 2 in `uebungswahl.ts`).
    - Das Speichern schickt `exercise_id` = Alternative und schreibt `estimated_1rm` unter der Alternative.
    - Eine Wahl für diesen Slot speichert es nicht.
    - `training_logs` kennt nur den Slot, also gibt `gemachteUebung` die Plan-Übung zurück.

    Der Fall ist bekannt:
    - Kopf von `e1rmNachTausch.ts:15-18`: „Wer seine Alternative aus der Vorwoche uebernimmt, hat fuer den Eintrag keine Wahl gespeichert“.
    - `docs/fehlerarchiv.md` v2.0.3.
    - Die „Restunschaerfe“ in `trainingDay.ts:297-299`.
    · Trigger: Der Athlet hat letzte Woche Chestpress gewählt und öffnet diese Woche den Slot „Bankdrücken (Alt. Chestpress)“. Chestpress ist vorgewählt, er speichert. Auf `/admin/progress` zeigt die e1RM-Linie Chestpress (`estimated_1rm`), die Satztabelle mit dem neuen Lader aber Bankdrücken. Im PDF genauso. Kriterium 2 wäre für diesen Weg verfehlt.
    · Fix: Die Ursache beim Schreiben beheben.
    - `coreSave` legt vor dem ersten Schreiben eine Zeile in `exercise_selections` an (oder aktualisiert sie), wenn `entry.exercise_id` zu den Kandidaten des Slots gehört (Plan-Übung, Alternativen) und von „gespeicherte Wahl, sonst Plan-Übung“ abweicht.
    - Nicht über `waehleUebung`, dessen Umzug den e1RM verschöbe, der hier schon richtig steht.
    - Dann ist `gemachteUebung` für neue Daten auf jeder Seite richtig, auch auf der Athletenseite (0145) und im Trainingsmodus, ohne eine zweite Regel.
    - Altdaten: als Grenze benennen, Umfang aus HGs Zählabfrage (unten, B-76 b).
    - Testfälle: „Wahl aus dem Verlauf, keine Slot-Wahl“; „Slot-Wahl gespeichert, Alternative danach vom Trainer entfernt“ (dort zeigt `gewaehlteUebung` die Vorgabe, `gemachteUebung` die alte Wahl).
    · Owner: backend
    · Class: a — HG sieht heute auf `/admin/progress` und im PDF Chestpress-Sätze unter Bankdrücken, und der Plan behält das für diesen Weg.
    · In diff: Plan (ja)

  - src/app/training/actions.ts:347-363 mit :241-260 (outside the list; der Plan fasst den Trainerweg in Punkt 4 an)
    Problem: `saveDayLogsForPlayer` prüft nur die Rolle (`requireManagerWrite`), nicht die Mannschaft (`darfAthlet`). `coreSave` schreibt `logged_date` über den Admin-Client. Die Bedingung `tpObj.player_id === playerId` prüft nur, dass Tag und übergebener Spieler zusammenpassen, nicht, dass der Betreuer diesen Spieler betreuen darf.
    · Trigger: Eine Athletiktrainerin von Mannschaft A ruft `saveDayLogsForPlayer(<Spieler aus B>, <Einheitentag aus B>, "2020-01-01", [], {duration_min: null, session_rpe: null})` auf.
    - Ohne Einträge scheitert keine RLS-Schreibung.
    - Zeile 254 setzt `logged_date = 2020-01-01` im fremden Plan.
    - Die Einheit zählt danach als erledigt (Wochenring, Briefing). `buildTrainingDay` lädt den Tag des Athleten unter 2020-01-01 (`trainingDay.ts:69-70`). Seine Einträge sind nicht mehr zu sehen, und sein nächstes Speichern schreibt dorthin.
    · Fix: In `saveDayLogsForPlayer` nach `requireManagerWrite`: `if (!(await darfAthlet(betreuer, playerId))) return { ok: false, message: "Keine Berechtigung für diesen Athleten." }`, wie in `setWarmupDone:314`. Im Plan unter Backend 4 als Teil des Trainerwegs.
    · Owner: backend
    · Class: a — Ein Betreuer einer anderen Mannschaft, der eine Tageskennung kennt, schreibt über die Mannschaftsgrenze. Der Fix ist eine Zeile in einer Funktion, die der Plan ohnehin ändert.
    · In diff: nein (Plan ändert die Funktion; Vorschlag: mitmachen)

  - src/app/akte/actions.ts:212, :216
    Problem: Beim Schließen einer Verletzung setzt Zeile 212 `date_closed` per App-Datum. Diese Zeile steht im Bestand und wird Berlin. Zeile 216 legt die Phase „closed“ ohne `phase_date` an, also mit der Spaltenvorgabe `default current_date` der Datenbank (0078:128, Zone der Datenbank: Vermutung UTC).
    · Trigger: Ein Physio schließt um 00:30 Berliner Zeit. `date_closed` = 28.12., `phase_date` der Phase „closed“ = 27.12. Heute sind beide UTC und stimmen überein. Erst die Umstellung erzeugt den Widerspruch.
    · Fix: Backend übergibt `phase_date` aus `heuteBerlin()`. Allgemein im Plan: Backend sucht jedes Einfügen in die 18 Spalten mit `default current_date` (Liste in Evidence), das das Datum weglässt, und übergibt es.
    · Owner: backend
    · Class: a — Die Umstellung, wie geplant, erzeugt in der Verletzungsakte zwei Daten für denselben Schritt, erreichbar für jeden Physio nach Mitternacht.
    · In diff: Plan (ja)

  - supabase/migrations/0146_athlet_belastung.sql:127; supabase/migrations/0122_player_meta.sql:98-101
    Problem: Storage ist „not needed“. Danach stehen der App mit Berliner Zeit diese SQL-Stellen gegenüber:
    - 0146 (`log_date <= current_date`): Eine Einheit, die zwischen 0:00 und 1:00/2:00 Uhr gespeichert wurde (Wochentags-Plan nach der neuen Startsperre, Einheiten-Plan mit Berliner `logDate`), fehlt bis 1:00/2:00 in der Belastungsliste des Athleten. Für Einheiten-Pläne stimmt das heute, weil beide Seiten UTC nehmen.
    - 0122 prüft Geburtsdatum und Alter mit `current_date`, die App (`hub/actions.ts:345`) mit `todayISO`.

    Kriterium 1 („‚Heute‘ hat eine Quelle“) ist so nicht erfüllbar.
    · Fix: Entweder ein kleiner Storage-Teil, oder Kriterium 1 umschreiben und die Restfälle benennen:
    - Storage-Teil: 0146 und 0122 in einer neuen Migration mit `(now() at time zone 'Europe/Berlin')::date`. 0146 ist laut HGs Abfrage vom 27.12. noch nicht in der echten Datenbank, die neue Migration reist also mit dem großen Update. Reihenfolge: zusammen mit dem Code.
    - Kriterium-Text: „eine Quelle in der App; SQL-Stellen (0146, 0122, Spaltenvorgaben) angeglichen oder benannt“.
    - Für HG in jedem Fall: `show timezone;`
    · Owner: lead (Plan), storage
    · Class: b — Das große Update bringt 0146 und diese Änderung gemeinsam auf `main`. Heute läuft 0146 in der echten Datenbank noch nicht.
    · In diff: Plan (ja)

  - src/lib/diagnostics.ts:94-100, :118-131; src/lib/training/fortschritt.ts:347; src/lib/freunde/vergleich.ts:106
    Problem: Backend 3 nimmt `cod` (und „andere Differenzen“) von der Regel „≤ 0 zählt nicht“ aus, prüft aber die Eingänge abgeleiteter Werte nicht:
    - `codDeficit(lrun, sprint_30)` mit `lrun = 0` gibt −4,2, bei Richtung `low` der Bestwert. Mit `sprint_30 = 0` gibt es die volle L-Run-Zeit.
    - `vo2max` mit Gewicht 0 bleibt positiv und steigt: VIFT 19, 20 Jahre, männlich, 80 kg → 50,31; 0 kg → 53,17. Ein Platzhalter-Gewicht macht so den Bestwert. Die Regel „≤ 0 zählt nicht“ auf den abgeleiteten Wert fängt das nicht.
    - Neutral (Gewicht, Größe) heißt „neuester Wert“: ein neuestes 0 steht dann da.

    Die Regel „≤ 0 ist ein Platzhalter“ steht heute schon zweimal (`letzterTest`, `vergleich.wert`). Mit `bestDiagTest` wäre es die dritte (Familie „Zweite Antwort“).
    · Fix: Plantext:
    - „Eine Funktion in `lib/diagnostics` (z. B. `gueltigerMesswert(spalte, v)`): Rohwerte aller Spalten (Zeiten, Höhen, VIFT, Gewicht, Größe) gelten nur endlich und > 0.“
    - „Abgeleitete Werte (`eur`, `cod`, `mas`, `vo2max`) entstehen nur aus gültigen Eingängen. Danach darf `cod` jedes Vorzeichen haben, `eur`, `mas` und `vo2max` sind dann ohnehin > 0.“
    - „`valueOf`, `letzterTest` und `vergleich.wert` rufen sie.“
    - Testfälle: `lrun = 0`, `sprint_30 = 0`, `weight = 0` bei vo2max, neuestes Gewicht 0 bei `neutral`, echtes negatives COD-Defizit bleibt.
    · Owner: backend
    · Class: b — Ob solche Zeilen existieren, ist Vermutung (Zählabfrage unten). Ohne Prüfung der Eingänge behält die Korrektur dieses Plans die Lücke für COD-Defizit und VO₂max.
    · In diff: Plan (ja)

  - src/lib/supabase/selectIn.ts:293-358; src/app/admin/progress/export-actions.ts:53-86
    Problem: Backend 2 verlangt `selectAll`. Der Lader braucht aber eine Abfrage über `training_exercises!inner(exercise_id, exercise_selections(...))` mit Filter auf die eingebettete Spalte.
    - `selectAll` kennt nur Gleichheitsfilter der Haupttabelle und eine Sortierspalte.
    - Seine Zählabfrage (`anzahl`, `select("*")` ohne Einbettung) kann einen Filter auf `training_exercises.exercise_id` nicht tragen. Abgeleitet aus dem Code und der PostgREST-Regel für eingebettete Filter, nicht gegen den Stack geprüft.
    - Der Export fragt außerdem je Übung zweimal nacheinander ab (Familie Ladezeit).
    · Fix: Plantext:
    - „Lader in zwei Schritten: (1) die Slots der Pläne des Spielers mit Plan-Übung in der Liste oder einer Wahl des Spielers in der Liste; (2) `selectIn(training_logs, …, "training_exercise_id", slotIds, ["training_exercise_id", "log_date", "set_nr"])`. Die Sortierung entspricht dem eindeutigen Schlüssel aus 0001.“
    - „Zuordnung als reine Funktion in `lib/` (Zeilen rein, Sätze je gemachter Übung raus, entdoppelt nach Slot, Datum und Satz, Wahl anderer Spieler ignoriert).“
    - „Eine Runde für alle gewählten Übungen, für Seite und Export.“
    · Owner: backend
    · Class: b — So wie geschrieben scheitert der Lader an der Zählabfrage oder blättert ohne stabile Reihenfolge. „Kein Satz doppelt, keiner verloren“ hinge dann an der Seitengröße.
    · In diff: Plan (ja)

  - Plan § Controls per layer („Lader: Abfrage gegen die lokale Datenbank mit erzeugten Sätzen“), Backend 6 („zurückgerollt“)
    Problem: Diese Kontrolle hat keinen Besitzer.
    - Backend darf laut Team-Map nur `check.mjs` und `tsc` laufen lassen, nicht den Stack.
    - Storage ist „not needed“.
    - Über den Supabase-Client lässt sich nichts zurückrollen: Jede Anfrage ist eine eigene Transaktion.
    - Ob die Demodaten Wahlen von Alternativen mit Sätzen enthalten, ist ungeprüft.
    · Fix:
    - Die reine Zuordnungsfunktion (siehe oben) wird in `check.mjs` mit festen Zeilen geprüft. Fälle: Plan-Übung ohne Wahl; eigene Wahl; Wahl = Plan-Übung (derselbe Satz käme aus beiden Wegen); Wahl eines anderen Spielers im Slot; Verlaufswahl ohne Slot-Wahl (nach dem Fix oben); Slot nach `tauschePlanUebung`.
    - Gegenprobe: alte Fassung (Filter auf die Plan-Übung) wird rot.
    - Die Abfrage selbst prüft einmal Storage oder der Lead mit `scripts/stack-env.sh` auf dem lokalen Stack: erzeugte Zeilen mit Marke einspielen und danach löschen. Das ist zustandsbehaftet, der Lead legt die Reihenfolge fest. Die Startdaten des Geräte-Durchgangs (Schritt 3) ebenso.
    · Owner: lead (Plan)
    · Class: b — Ohne diese Zuweisung hat die Lader-Schicht beim Bau keine ausführbare Kontrolle.
    · In diff: Plan (ja)

  - src/app/training/actions.ts:241-247, :305-306; src/lib/trainingDay.ts:67-71
    Problem: Backend 4 lässt drei Dinge offen, an denen ein ehrlicher Weg scheitern oder HGs Entscheidung kippen kann:
    - (i) Wann geprüft wird: `coreSave` liest den Tag heute erst nach dem Schreiben.
    - (ii) Dass Prüfung und Seite dasselbe Datum rechnen: Die Seite nimmt `buildTrainingDay` (`logged_date ?? heute` bzw. `dateForDay`).
    - (iii) Ob die Startsperre für Betreuer gilt. HG 06.12.2026: „Betreuer stellvertretend bleiben frei“, Zeile 305-306. Der Plan sagt nur „mit derselben Regel“.

    Ergebnis meiner Durchsicht der ehrlichen Wege (Nachtragen, nach Mitternacht, Einheiten-Plan, Trainer, Offline-Entwurf, verschobener Plan): Keiner wird gesperrt, wenn (i), (ii) und dieselbe Funktion für „heute“ gelten.
    - Eine Aktion, die `start_date`, `week` oder `weekday` eines bestehenden Tags ändert, gibt es an a58282d nicht (gesucht). „Verschobener Start“ ist also kein heutiger Weg.
    - Ein Entwurf trägt `logDate` aus dem Seitenaufruf, und der Schlüssel des Entwurfs enthält es (`TrainingDayView.tsx:1251`). Eine ältere, aber vergangene Seite besteht „nicht in der Zukunft“.
    · Fix: Plantext:
    - „(i) Prüfung vor dem ersten Schreiben.“
    - „(ii) Eine Funktion `datumDerEinheit(plan, tag, heute)` in `lib/`, die `buildTrainingDay` und die Prüfung beide rufen.“
    - „(iii) Wochentags-Plan: genau `dateForDay` für Athlet und Betreuer. Einheiten-Plan: ≤ heute (keine untere Grenze, eine offen gelassene Seite trägt ein älteres Datum). Startsperre `startAb` nur für den Athleten selbst.“
    - „Gültig heißt: echtes Kalenderdatum, nicht nur das Muster.“
    · Owner: lead (Plan), backend
    · Class: b — Liest Backend (iii) andersherum, verlieren Betreuer einen Weg, den HG am 06.12. ausdrücklich offen gelassen hat.
    · In diff: Plan (ja)

  - Plan Backend 1 (Testfälle) und § Controls („Zeitzone“, „Gegenprobe mit der alten Fassung“)
    Problem: Zwei Fallen machen die Tests zahnlos:
    - Unter `TZ=Europe/Berlin` liefern die alten Formen `todayISO`/`dateKey` in allen 12 Fällen das Berliner Datum (gerechnet, Evidence). Die Gegenprobe mit der alten Fassung wird dort nicht rot. CI läuft in Europe/Berlin.
    - Ein Testzeitpunkt ohne Zone (`new Date("2026-12-28T00:30:00")`) ist unter `TZ=UTC` 00:30Z = 01:30 Berlin, derselbe Tag. Auch dort bestünde die alte Fassung.
    - An den Umstellungstagen trennen nur bestimmte Uhrzeiten: 29.03. 00:30 (= 28.03. 23:30Z), 25.10. 00:30 und 01:30 (= 24.10. 22:30Z/23:30Z). Die Zeitpunkte 01:59 und 03:00 am 29.03. sowie zweimal 02:30 am 25.10. geben in allen drei Formen dasselbe Datum.
    · Fix: Plantext:
    - „`heuteBerlin(jetzt)` nimmt den Zeitpunkt als Argument.“
    - „Testzeitpunkte nur als UTC (`Date.UTC` oder `…Z`).“
    - „Fälle wie oben.“
    - „Gegenprobe mit der alten Fassung unter `TZ=UTC`; sie muss an den Fällen 0:30/1:30 rot werden, der Bericht nennt die rote Zeile.“
    · Owner: backend
    · Class: h — Robustheit des Tests in der eigenen Änderung, wird dort ohnehin behoben.
    · In diff: Plan (ja)

  - src/lib/physio/slots.ts:126-131; src/app/training/page.tsx:74 (outside the list)
    Problem: „Jetzt“ als Uhrzeit kommt aus der Serverzeit (`getHours()`). Auf einem UTC-Server (Vermutung) bleibt ein Physio-Termin, der vor einer Stunde begann, buchbar, und „nächster Termin“ zeigt einen vergangenen. Der Plan begrenzt sich auf den Kalendertag.
    · Fix: Entweder im Modul der neuen Funktion zusätzlich `jetztBerlin()` (Datum und Minute) und diese beiden Stellen umstellen, oder als Rest von B-86 benennen und einen Befund-Bead anlegen.
    · Owner: lead (Entscheidung), backend/frontend
    · Class: a — Athleten erreichen es täglich, falls der Server in UTC läuft (dieselbe Vermutung wie B-86).
    · In diff: nein

  - src/app/admin/progress/export-actions.ts:40-50; src/app/admin/progress/page.tsx:567-572
    Problem: „Die Auswahlliste der Übungen im Export folgt derselben Regel.“ Beide Listen, Seite und Export, kommen heute aus `estimated_1rm`. Das ist schon nach der gemachten Übung geschlüsselt, auch im Verlaufsfall. Stellt nur der Export auf eine Liste aus den Sätzen um, sind Seite und Export verschieden, und der Export bekommt Abschnitte ohne e1RM-Verlauf (Isometrie, Sprint).
    · Fix: „Beide Listen bleiben aus `estimated_1rm`“, oder beide wechseln. Im Plan ausdrücklich.
    · Owner: lead (Plan)
    · Class: h — Wortlaut des Plans, die Folge wäre eine Unstimmigkeit der Listen, kein falscher Wert.
    · In diff: Plan (ja)

  - src/app/admin/progress/page.tsx:185-189 (Vorher/Nachher B-101)
    Problem: Die Perzentil-Gruppen entstehen aus `bestDiagValue` aller Mitspieler. Eine 0 bei einer Sprintzeit macht diesen Spieler zum Besten der Gruppe und senkt das Perzentil jedes Mitspielers um eine Stufe (Statistik R7, Bezugsgruppe). Der Plan verlangt Vorher/Nachher „je Änderung“ und denkt dabei nur an den Bestwert des Spielers selbst.
    · Fix: Backend 6: „Für B-101 auch die Perzentile der Mitspieler vorher/nachher.“
    · Owner: backend
    · Class: h — Bericht, nicht Rechnung.
    · In diff: Plan (ja)

  - Plan § Context, § Controls, Kriterien (Kleinigkeiten)
    Problem:
    - „20-mal“: gezählt 21.
    - `export-actions.ts (ab ~54)` ist mehrdeutig: B-76 ist `admin/progress/export-actions.ts`. `admin/monitoring/export-actions.ts` ist B-84 und hat selbst `toISOString` an :55.
    - Der Name `lib/heute` ist belegt („wer braucht heute Aufmerksamkeit“). Die neue Funktion gehört woanders hin, z. B. `lib/kalender` oder `lib/format`.
    - `isToday` hat keinen Aufrufer.
    - „Agent statistik-pruefer“ steht unter § Critical, die Statistik-Liste trägt in diesem Team aber critical (Skill `athlenergy-critical`). Ich habe sie hier mit geprüft.
    - Kriterium „Ein falsches Datum wird abgelehnt“ braucht die Definition je Planart (siehe oben).
    · Fix: Plantext entsprechend.
    · Owner: lead
    · Class: h — Wortlaut.
    · In diff: Plan (ja)

Zählabfragen für HG (Plan § Controls „Echte Datenbank“ und Kriterium 5). Alle liefern nur Zahlen, ändern nichts und brauchen keine Platzhalter. Sie lesen nur Tabellen und Spalten, die laut HGs Abfrage vom 27.12. in der echten Datenbank sind (0001, 0009, 0012, 0031, 0150). Vermutung, ich kann sie nicht prüfen; diese Abfragen bestätigen oder widerlegen.

  - Zeitzone der Datenbank (B-86):
    `show timezone;`
  - B-76 a, Sätze in Slots mit Wahl einer anderen Übung:
    `select count(*) as saetze, count(distinct l.player_id) as athleten from training_logs l join training_exercises te on te.id = l.training_exercise_id join exercise_selections s on s.training_exercise_id = l.training_exercise_id and s.player_id = l.player_id where s.exercise_id <> te.exercise_id;`
  - B-76 b, obere Schätzung der Einheiten mit Alternative aus dem Verlauf ohne Slot-Wahl (e1RM unter einer Alternative, keiner unter der Plan-Übung):
    `select count(*) as einheiten from (select distinct l.player_id, l.training_exercise_id, l.log_date from training_logs l join training_exercises te on te.id = l.training_exercise_id where not exists (select 1 from exercise_selections s where s.training_exercise_id = l.training_exercise_id and s.player_id = l.player_id) and exists (select 1 from training_exercise_alternatives a join estimated_1rm e on e.exercise_id = a.exercise_id where a.training_exercise_id = l.training_exercise_id and e.player_id = l.player_id and e.log_date = l.log_date) and not exists (select 1 from estimated_1rm e2 where e2.player_id = l.player_id and e2.log_date = l.log_date and e2.exercise_id = te.exercise_id)) x;`
  - B-101, alle Spalten der Bestwerte und der Eingänge:
    `select count(*) filter (where weight <= 0) as weight, count(*) filter (where height <= 0) as height, count(*) filter (where sprint_5 <= 0) as s5, count(*) filter (where sprint_10 <= 0) as s10, count(*) filter (where sprint_20 <= 0) as s20, count(*) filter (where sprint_30 <= 0) as s30, count(*) filter (where cmj <= 0) as cmj, count(*) filter (where sj <= 0) as sj, count(*) filter (where lrun <= 0) as lrun, count(*) filter (where vift <= 0) as vift, count(*) filter (where cod_505_left <= 0 or cod_505_right <= 0 or pro_agility_left <= 0 or pro_agility_right <= 0 or t_test <= 0 or illinois <= 0) as richtungswechsel, count(*) filter (where lrun > 0 and sprint_30 > 0 and lrun - sprint_30 <= 0) as cod_defizit_echt_le_0 from diagnostics;`
  - B-69: Hätte die neue Regel „genau `dateForDay`“ frühere Speicherungen abgelehnt?
    `select count(*) as saetze, count(*) filter (where l.log_date <> p.start_date + (d.week - 1) * 7 + (d.weekday - 1)) as datum_abweichend from training_logs l join training_exercises te on te.id = l.training_exercise_id join training_days d on d.id = te.day_id join training_plans p on p.id = d.plan_id where p.mode <> 'unit';`
  - B-86: Sätze im Nachtfenster, die beim Einheiten-Plan den UTC-Tag tragen:
    `select count(*) filter (where (l.created_at at time zone 'Europe/Berlin')::date <> (l.created_at at time zone 'UTC')::date) as im_nachtfenster, count(*) filter (where p.mode = 'unit' and l.log_date = (l.created_at at time zone 'UTC')::date and l.log_date <> (l.created_at at time zone 'Europe/Berlin')::date) as einheitenplan_utc_tag from training_logs l join training_exercises te on te.id = l.training_exercise_id join training_days d on d.id = te.day_id join training_plans p on p.id = d.plan_id;`
    (`created_at` ist der erste Speicherzeitpunkt; ein späteres Upsert ändert ihn nicht.)

Vorher/Nachher ohne echte Daten: möglich für „heute“ (feste Zeitpunkte, siehe meine Tabelle), Bestwert und Perzentile (feste Testzeilen), die Datumsregel (Tabelle der Wege, angenommen oder abgelehnt) und die Zuordnung der Sätze (feste Zeilen). Wie oft es HG trifft, sagen nur die Zählabfragen oben. Der Bericht nennt beides getrennt.

Class closed: n/a

Evidence:
- Plan gelesen: `/Users/lukaslue/.localgit/athlenergy-records/hg/implementation_plan/ath-pz7.16.md`. Grundlage: `docs/befunde.md` (B-69, B-76, B-84, B-86, B-101), `ARCHITEKTUR.md` (Zeilen 67-68, 485-490; keine Zeile für „welcher Tag ist heute“), `docs/fehlerarchiv.md` (Halb umgestellt, v2.0.3 zum Wahlverlauf).
- Heute:
  - Zählung mit `node /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-plan/critical/zaehle-heute.mjs <worktree>` an a58282d:
    - `new Date().toISOString().slice(0, 10)`: 21 in 15 Dateien (Liste mit `grep -rnoE` bestätigt)
    - alle `.toISOString().slice(0, 10)`: 33 in 25
    - `dateKey(new Date())`: 37 in 31
    - `todayISO()`: 13 in 11
    - `: Date = new Date()`: 13 in 7
    - `toLocale*String(`: 66 in 44 (z. B. `export-actions.ts:92` `toLocaleString("de-DE")` ohne Zone, Zeitstempel im PDF)
    - `new Date()` insgesamt: 167 in 96
  - Gelesen: `lib/format.ts` (`todayISO` lokal), `lib/acwr.ts:41-55` (`dateKey` lokal, mit Begründung), `lib/week.ts`, `lib/auth.ts:42-64`, `lib/trainingDay.ts:46-71`, `app/training/actions.ts` ganz, `lib/training/startseite.ts:225-236`, `app/templates/actions.ts:989-991, 1655-1657` (Plan beginnt um 0:30 Montag eine Woche zu früh), `lib/physio/slots.ts:125-131`, `app/akte/actions.ts:199-220`.
  - Zum Ablauf des Zugangs (`lib/auth.ts:45`): mit Berliner Datum endet der Zugang um 0:00 Berlin nach dem letzten Tag. Heute auf einem UTC-Server 1 bis 2 Stunden später. Kein „zu früh“. In SQL prüft nichts `access_until` (gesucht, nur 0026/0139 als Spalte und Grant).
- SQL: `current_date` entscheidet in Funktionen nur in 0146:127 und 0122:98-101. 0093:120 rechnet mit Zeitstempeln. Spalten mit `default current_date`: 18 (0001:80, :96; 0003:55, :69; 0004:11; 0012:12; 0060:15; 0061:14; 0062:17; 0063:14; 0064:15; 0078:39, :58, :128, :155, :259, :323; 0094:29).
- Zeitzonen-Fälle gerechnet: `TZ=UTC node …/critical/berlin-faelle.mjs` und `TZ=Europe/Berlin node …/critical/berlin-faelle.mjs`.
  - Unter UTC weichen lokale und UTC-Form an 6 von 12 Fällen vom Berliner Datum ab (Winter 00:30, Sommer 00:30 und 01:30, 29.03. 00:30, 25.10. 00:30, Jahreswechsel 00:30).
  - Unter Berlin weicht die lokale Form in keinem Fall ab.
  - Der zonenlose Zeitpunkt `new Date("2026-12-28T00:30:00")` ist unter UTC 00:30Z und ergibt denselben Berliner Tag.
  - Umstellungen 2026 bestätigt: 29.03. 01:00Z = 03:00 Berlin, 25.10. 01:00Z = 02:00 Berlin.
- Ersatzübung:
  - Gelesen: `admin/progress/page.tsx:544-609`, `admin/progress/export-actions.ts` ganz, `lib/trainingDay.ts:283-433`, `lib/training/uebungswahl.ts`, `lib/training/rueckblick.ts:33-48`, `lib/training/e1rmNachTausch.ts` ganz, `TrainingDayView.tsx:1596-1687` (`exercise_id` im Eintrag, keine Wahl gespeichert), `lib/supabase/selectIn.ts` ganz.
  - RLS: `exercise_selections` lesbar mit `can_view_player` (0009:47), `training_logs` über `lesbare_spieler()` (0153:323). Der Betreuer sieht also die Wahlen seiner Athleten.
  - Wahl eines anderen Spielers: `setExerciseSelectionForPlayer` prüft nicht, ob der Slot zum Spieler gehört. So eine Zeile kann entstehen, `gemachteUebung` filtert sie aber nach `player_id`.
- Bestwert:
  - Gelesen: `lib/compare.ts` ganz, `lib/diagnostics.ts:88-132`, Aufrufer `bestDiagTest`/`bestDiagValue` (friends page :117-118; progress page :187, :326, :394, :509; report-actions :137, :152; CompareView :120), `fortschritt.letzterTest` (:338-351), `vergleich.wert` (:105-107), Spalten der Tabelle `diagnostics` (0012, 0070, 0150).
  - Gerechnet (Node): `codDeficit(0, 4,2)` = −4,2; `codDeficit(9,1, 0)` = 9,1; VO₂max 50,31 (80 kg) gegen 53,17 (0 kg), Differenz 2,86.
  - Statistik: Ein Bestwert ist ein Allzeit-Maximum und damit anfällig für unplausible Ausreißer (z. B. 1,2 s auf 10 m). Das ist nicht Teil des Auftrags und nach dem Leitstern genannt, nicht gebaut.
- B-84: `tagesRpe` (`loadData.ts:206-208`) rechnet wortgleich wie die drei Stellen (datenpunkte :90-91, acwr :89-90, monitoring/export-actions :89-91). Die Umstellung ändert keine Zahl.
- Datumsregel: Wege einzeln gegen `buildTrainingDay`, `coreSave`, `TrainingDayView` (Entwurfsschlüssel :1251, Fehlerweg :1677-1683, der Entwurf bleibt bei `ok: false`) und `admin/live/[dayId]/page.tsx:84` (dieselbe `logDate` wie beim Athleten) geprüft.
  - Kein Code ändert `start_date`, `week` oder `weekday` bestehender Tage (`grep` über `src/app/**/*actions*.ts` und Migrationen).
  - Block-Pläne starten am Montag (`blocks/actions.ts:505`), `ensurePlanDays` legt `week`/`weekday` aus dem Datum an. `dateForDay` ergibt für Tage ab Blockbeginn dasselbe Datum.
- Gesundheitsdaten: Keine der vorgeschlagenen Abfragen und Skripte liest oder gibt Werte einer Person aus, nur Zählungen. Der Plan arbeitet mit Demodaten. Kein Befund.
- Ausgeführt habe ich nur die zwei Node-Skripte in meiner Scratch-Ablage (Zählung, Zeitzonen-Fälle) und eine Node-Zeile zur Rechnung. Kein Test, kein `check.mjs`, keine Mutation, kein Zugriff auf die Datenbank.

Not checked:
- Der Stand von ath-pz7.15, auf dem dieser Zweig starten soll: kein Zweig und kein Commit mit „ath-pz7.15“ in `git log --all`. Ob pz7.15 `coreSave` anders ordnet (Prüfung vor dem Schreiben), ist offen.
- Ob die Server bei Vercel und Supabase in UTC laufen (Vermutung wie in B-86; `show timezone;` klärt die Datenbank).
- Ob die lokalen Demodaten Alternativen mit gespeicherter Wahl und Sätzen enthalten.
- Ladezeit mit `zaehle.mjs`: Es gibt noch keinen Code. Der N+1 im Export ist aus dem Quelltext gelesen.
- Ob alle Testskripte unter `TZ=UTC` grün sind (Kriterium 6). Viele melden ihre TZ schon (`test-week.mjs`, `test-acwr.mjs`), gelaufen ist keiner.
- Die 66 `toLocale*String`-Stellen einzeln: Anzeige von Uhrzeiten auf dem Server (z. B. PDF-Zeitstempel) gehört zur selben Familie, nur gezählt.

Blocked tool calls:
- `git branch -a --list "*pz7.15*"` (nach dem Stand von ath-pz7.15 gesucht) → refused by the `git_lead_only` hook (team plugin: „git is reserved for the team lead“). Auch mein Auftrag verbietet `git branch`, ich hatte das übersehen. Weiter mit dem lesenden `git log --oneline --all --grep "ath-pz7.15"` (kein Treffer) und `bd show ath-pz7.15`.

Zurückgelassen in der Scratch-Ablage (vom Lead zu übernehmen oder zu verwerfen): `zaehle-heute.mjs`, `berlin-faelle.mjs`, dieser Bericht `plan-1.md`. Im Worktree habe ich nichts geändert.
