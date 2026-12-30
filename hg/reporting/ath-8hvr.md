# Report — ath-8hvr

## Dispatched
- critical: Plan Runde 1 · dispatch ctx_f6ab75d42ebb · worktree ath-8hvr-kleine-fehler → concerns, alle im Plan
- backend A (zwpc) · dispatch ctx_3693686725dc · worktree ath-8hvr-kleine-fehler → fertig, b57e728
- backend B (x0i9, 8hvr, 50zw) · dispatch ctx_68201be0d12b · worktree ath-8hvr-regeln → fertig, 4f3d128 (zusammengeführt bcc34e4)
- critical: Diff Runde 1 zu zwpc (deep) · dispatch ctx_ccbb0260d5c3 · worktree ath-pz7-12-diff-r1 → concerns, 0 a, 6 h → Folgeauftrag backend
- frontend: Durchgang 1, Port 3122 · dispatch ctx_2188c2829a27 · worktree ath-8hvr-kleine-fehler → fertig, 9183262
- critical: Diff Runde 1, Teil B (x0i9, 8hvr, 50zw) · dispatch ctx_fe8f4430a4d1 · worktree ath-pz7-12-diff-r1 → concerns, 2 a (eine nur, falls es Zeilen ohne text_id gibt), 1 b, 3 h → backend C
- backend: Durchgang C (Review-Befunde, Widerrufsdatum) · dispatch ctx_2fe822734a3d · worktree ath-8hvr-regeln → fertig, 14898a6 (zusammengeführt cd4ddf0)
- device: Runde 1 an 9183262, Port 3122 · dispatch ctx_2360ced1da7b · worktree ath-pz7-7-device-r1 → mismatch nur an einer nicht berührten Seite (ACWR als Trainer am Handy, 19 px zu breit); alles Beauftragte match. HRV-Zeilen zurück; Einwilligungen bleiben für Runde 2 (Startdaten: `.lokal/sich-vbg.json`, `.lokal/sich-hrv.json` dort, danach zurück)
- critical: Diff Runde 1, Teil C (Anzeige) · dispatch ctx_0694ab7d4b70 · worktree ath-pz7-12-diff-r1 → concerns, 0 a, 4 h → frontend 2; 28 statt 29 Abfragen: `getEnabledMethods` liest eine Zeile statt zwei (Teil B)
- frontend: Durchgang 2 (drei kleine Review-Befunde) · dispatch ctx_a520327e2d48 · worktree ath-8hvr-kleine-fehler → fertig, deba78a
- critical: Diff Runde 2 an cd4ddf0 · dispatch ctx_83a9d9cee1e9 · worktree ath-pz7-12-diff-r1 → pass, 0 a; Rest h
- device: Runde 2 an cd4ddf0 (Belege, Mannschaftswechsel) · dispatch ctx_e8329eed24fd · worktree ath-pz7-7-device-r1 → match; Startdaten zurück
- docs: Durchgang 1 · dispatch ctx_479dc312fadc · worktree ath-8hvr-kleine-fehler → fertig, e969e78

## Findings routed
- backend C: Abgrenzung „erteilt“ ohne text_id (granted oder granted_at gesetzt) vom Lead bestätigt; Wurf beim Lesen in der Beleg-Route gibt 500 ohne Protokollwort (h) → Befund-Bead beim Abschluss
- device 1: ACWR-Seite, Knopfzeile ragt für Trainer bei 393 px 19 px hinaus („Tageswerte erfassen“ abgeschnitten) → Befund-Bead beim Abschluss
- critical Teil B: Stand der Pflichtangaben bei der Zustimmung ist nirgends gespeichert (b, storage) und Fassungswechsel zwischen zwei Unterschriften (h) → Befund-Beads beim Abschluss; Abfrage an HG: `select count(*) from public.vbg_consents where status = 'granted' and text_id is null;`
- critical zwpc: Quelltext-Test strenger, Kommentare, `teamAbsage`, Lesefehler in `setTageswert` → Folgeauftrag backend; rohe Datenbankmeldungen einiger Aktionen (h) beim Abschluss
- backend B: Beleg soll das frühere von zwei Widerrufsdaten nennen → Folgeauftrag backend; getActiveConsentText als Endpunkt (h), Wellness-Lesefehler reißt Validierung mit (h) beim Abschluss
- backend A: Berichtsaktion wirft bei Lesefehler, `teamAbsage` ohne Aufrufer, alter Kommentar in angriffe.mjs (alle h) beim Abschluss

## Berichte

## Critical review — ath-8hvr (mit ath-zwpc, ath-50zw, ath-x0i9, ath-jplk)
Reviewing: plan at 807fa07 (entwicklung), depth deep für zwpc, standard für den Rest, round 1
Verdict: concerns

Findings (nur, was den Plan ändert; wichtigstes zuerst):

  - src/lib/auth/teamZugangServer.ts:35-105 und 22 Aufrufe — Problem: Der Plan sagt nur „kein Rückgabewert, der als wahr gilt“. Das hilft nicht beim Umbau: 18 der 22 Aufrufe stehen als `if (!(await darfX(...)))` da. Bei einer mechanischen Umstellung auf eine Funktion mit Objekt-Rückgabe (`{ok:false,...}`, auch nach dem Vorbild von `pruefePlanZugang`) ist `!(objekt)` immer `false`, und die Aktion läuft für jeden weiter. Bei `Absage | null` dreht sich die Prüfung um: Fremde kommen durch. tsc meldet beides nicht. · Trigger: Eine Aufrufstelle behält beim Umbau ihr `!(await …)`. · Fix: (1) Die Funktionen `darfTeam`, `darfAthlet` und `darfAthleten` bleiben `Promise<boolean>` mit unverändertem Vertrag: `true` nur nach einem gelesenen Ja. Wer vergessen wird, lehnt also weiter ab. Den Grund liefert eine neue Funktion `pruefe…Zugang(): Promise<{ok:true}|{ok:false; message}>`, nur in der Form `const z = await pruefe…(); if (!z.ok) return …`. (2) Die Prüfung über den Quelltext unter „Controls“ konkret: Ein Testskript wird rot, sobald ein Aufruf von `pruefe…Zugang(` nicht direkt `const x = await` zugewiesen ist. Gegenprobe: Kopie mit `if (!(await pruefeTeamZugang(me, t)))` → rot (sonst ist es ein Prüfwerkzeug ohne Zähne). (3) Wer bei einem Lesefehler von `staff_teams` über die eigene `team_id` passt, behält sein Ja (`darfTeamSehen`, Zweig `profil.team_id === teamId`). „Lesefehler“ nur dann melden, wenn die Antwort davon abhängt; sonst sperrt der Fix Athletiktrainer aus, die heute arbeiten können. (4) Bleibt der Admin-Client: Wer `staffTeamIds` aus `lib/data/teams` wiederverwendet, übergibt `createAdminClient()`, nicht die Sitzung (Kopf von teamZugangServer, „ADMIN-CLIENT MIT ABSICHT“). · Owner: backend · Class: a — Bei einem Umbauweg, den der Plan zulässt, bekommt ein Betreuer Zugriff auf fremde Mannschaften (Gesundheitsdaten). · In diff: ja (geplante Dateien)

  - Aufrufer-Liste zwpc — Problem: Der Plan schreibt „rund 25“. Gezählt (grep): **22 Aufrufe in 14 Dateien**. Davon 4 über `teamAbsageFuer`, die schon sicher geformt sind (diagnostics-actions:472, vbg/export-actions:95, import-actions:61/204), und 18 boolesche: physio/termine/actions:387, progress/export-actions:42, report-actions:59, consent-actions:251/360, rpe-actions:83, tageswerte-actions:48/103/165/194, cmj/actions:52/85, submax/actions:45/70, monitoring/actions:134/197, einstellungen/page:34, import/page:30. Ein Teil davon liest nur und schreibt nichts (loadBookedSlots, progress/export-actions, report-actions, buildVbgExport, die beiden Seiten). `ZUGANG_LESEFEHLER` beginnt aber mit „Nicht gespeichert: …“ und wäre dort falsch. Außerdem fehlen im Plan die Tests, die rot werden: Wörtliche Quelltext-Anker stehen in `scripts/test-konto-der-seite.mjs:2349` (loadBookedSlots) und `scripts/test-vbg-consent-aktionen.mjs:1095` (ATHLET, Gegenproben M1/M2/M4). Stubs nur mit `darfAthlet`/`darfTeam`/`darfAthleten` haben test-zeichen-kopierwege:639, test-einheit-datum:94, test-tag-datum:87, test-belegung:1070 und test-konto-der-seite:238. · Trigger: Umbau nach Plan. · Fix: Die Liste in den Plan übernehmen. Für lesende Wege einen eigenen Satz ohne „Nicht gespeichert“ (z. B. „Die Berechtigung ließ sich gerade nicht prüfen. Bitte erneut versuchen.“). Anker und Stubs anpassen, keine Gegenprobe streichen: M1/M2 müssen weiter an „kein Schreibaufruf“ rot werden. · Owner: backend · Class: a — Ohne die Liste bleibt ein Aufruf beim alten „fremde Mannschaft“ (Halb umgestellt), und Gegenproben, die heute zählen, fallen still weg. · In diff: ja

  - src/app/einwilligung/[token]/beleg/route.ts:92 und Widerrufsdatum — Problem 1: Widerruft die **Familie** über ihren Link, steht **dieselbe Zeile** auf `revoked`. Der Beleg schreibt heute „Die Einwilligung ist noch nicht vollständig“ und den toten Widerrufslink dazu. Der Plan behandelt nur den Widerruf durch den Verein. Problem 2: Die geplante „Zeile mit Datum“ aus `juengsterWiderruf` nennt den **jüngsten** Widerruf der Person, nicht den, der diese Einwilligung beendet hat. Beispiel: A erteilt, Verein widerruft im Feb., B erteilt, B im Apr. widerrufen → Beleg A sagt „widerrufen im April“. Ein Widerruf ohne lesbaren Zeitpunkt ist `Infinity` → „Invalid Date“. Problem 3: Ein offener Link, angefordert vor dem Widerruf (auch zur Hälfte unterschrieben), ist auf der Seite tot (`WIDERRUFEN_LINK`). Sein Beleg zeigt weiter „kann jederzeit widerrufen werden“ und den Link. · Trigger: alle Zustände außer „neu erteilt nach Widerruf“. · Fix: Eine reine Funktion in `lib/vbgConsent` mit Test (neue-regel) gibt den beendenden Widerruf zurück: bei `status = 'revoked'` dessen `revoked_at`, sonst den **frühesten** Widerruf nach `created_at` dieser Zeile. Ein Datum nur, wenn es endlich ist, sonst ohne Datum. Für jeden widerrufenen Zustand: keine Zeile „noch nicht vollständig“, kein „jederzeit widerrufen“, kein Link. Der Satz kommt aus `WIDERRUFEN_ERTEILT` bzw. `WIDERRUFEN_LINK`, damit er nicht der Seite widerspricht („Falls du danach eine neue erteilt hast, gilt die neue“). `revoked_note`/`revoked_by` kommen nicht in die Datei. Testfälle: offen, zweiter Sorgeberechtigter fehlt, von der Familie widerrufen, vom Verein widerrufen, alt nach neuer Erteilung, neu nach neuer Erteilung, zwei Widerrufe. · Owner: backend · Class: a — Eine Familie lädt heute nach eigenem Widerruf einen Beleg mit „noch nicht vollständig“ und totem Widerrufslink. · In diff: ja

  - src/app/admin/progress/vbg/text-actions.ts:21-92 (getActiveConsentText) — Problem: Der Plan sagt „Lesefehler (Text): kein Beleg“. Vier der Lesungen für den Text stehen aber in `getActiveConsentText`, und die verwirft jeden Fehler. Fällt die Lesung des Textes aus, kommt `DEFAULT_CONSENT_MARKDOWN` als „Entwurf (nicht gespeichert)“. Scheitert in der Route die Lesung über `text_id`, wird `body = ""`, und Zeile 52 setzt dann **den heute aktiven Text** als „Wortlaut, dem zugestimmt wurde“ ein. Auch die Lesung des Namens (route:30) verwirft ihren Fehler. · Trigger: Lesefehler bei `vbg_consent_texts`/`profiles`/`teams`/`vbg_controller_settings`. · Fix: Der Lesefehler muss sichtbar werden, entweder als Feld `fehler` in der Rückgabe von `getActiveConsentText` oder über eine eigene Lesung in der Route. Bei geänderter Form den zweiten Aufrufer `einwilligung/[token]/page.tsx:19` mitziehen. Name nicht lesbar → 503 wie die anderen. · Owner: backend · Class: a — Ein Beleg kann heute still einen anderen Wortlaut als den zugestimmten zeigen. · In diff: ja (route) / nein (text-actions, kommt neu dazu)

  - Kontext x0i9, `widerrufeLesen` — Problem: Der Plan legt nahe, die Funktion zu exportieren. `consent-actions.ts` beginnt mit `"use server"`. Ein Export wird damit zu einem öffentlichen Server-Endpunkt, der mit dem Dienstzugang nach `player_id` liest. · Fix: in ein Modul ohne `"use server"` verschieben (z. B. ein Lader in `src/lib/`) und von dort in consent-actions und route importieren. · Owner: backend · Class: b — Der Export ist erst mit dieser Aufgabe geplant. · In diff: ja

  - src/components/monitoring/MonitoringNav.tsx:150-175 — Problem: `enabled` ist schon `T | null`, und `null` heißt dort „lädt noch / keine Mannschaft“. `.then((e) => setEnabled(e))` übersetzt fehlerfrei, wenn `getEnabledMethods` `null` liefert, und die Leiste zeigt dann dauerhaft „Verfahren werden geladen …“. tsc fängt das **nicht**, anders als in ErfassenKopf und auf der Hub-Seite. Dazu setzt der vorhandene `catch` alles auf `false`. Für den Athletiktrainer steht damit an jedem Reiter „aus“ (`inactive`), obwohl nichts bekannt ist. · Fix (frontend): in `.then` `e === null` → `setLoadFailed(true)`. Im Fehlerfall `enabled` nicht auf alles `false` setzen, sondern „aus“ unterdrücken, solange `loadFailed`. Auf Hub-Seite und in ErfassenKopf kein `verfahren?.x`: das wäre still `undefined` → ausgeblendet. · Owner: frontend · Class: a — Bei einem Lesefehler sieht der Athletiktrainer heute alle Verfahren als „aus“. · In diff: ja

  - src/app/admin/monitoring/actions.ts:10-60 (getEnabledMethods über lib/monitoringConfig) — Problem: `ladeMonitoringConfig` protokolliert auch bei `acwrModell === null` „nicht lesbar“. Wer diese Bedingung übernimmt, macht die ganze Leiste unlesbar, sobald nur die Spalte `acwr_model` fehlt. `tracker_name` braucht keine zweite Abfrage mehr: `select("*")` liefert ihn mit, wenn die Spalte da ist, und lässt ihn sonst ohne Fehler weg. · Fix: `null` nur bei `schalter === null || tracker === null`. Den Namen aus derselben Zeile lesen: entweder `werteMonitoringConfigAus` auf eine eigene `select("*")`-Antwort anwenden oder `trackerName` in `MonitoringConfig` aufnehmen. Eine Runde statt zwei. · Owner: backend · Class: h — Eine zweite Runde und eine falsche Bedingung sind im Plan nicht vorgeschrieben, nur offen. · In diff: ja

  - src/app/admin/monitoring/validierung/page.tsx:107-111 — Problem: Die HRV-Abfrage hat keinen Zeilenriegel und blättert nicht. Wellness daneben nutzt `selectInBetween`. Bei 208 Tagen Fenster schneidet PostgREST ab 1 000 Zeilen ab (gerechnet: ab 5 Athleten mit täglicher Messung, 1000/208 = 4,8, oder ab 12 bei 3 Messungen pro Woche, 1000/(208·3/7) = 11,2), ohne Reihenfolge. Nach dem Fix werden abgeschnittene Athleten zu „keine Daten“, oder sie werden mit Lücken als „unauffällig“ gewertet. Device-Schritt 2 („der Nenner stimmt“) kann das nicht prüfen, mit Demo-Daten ist es Zufall. Ein Lesefehler `h` heißt heute ebenfalls „–“/„keine Daten“ statt „nicht geladen“. · Fix: `selectInBetween` wie Wellness (dieselbe Runde, Skill ladezeit). Fehler → HRV-Spalte und Karte „unbekannt“, wie bei ACWR. · Owner: frontend (page) · Class: a — Ein Trainer sieht heute in jeder Mannschaft mit mehr als rund 5 täglich Messenden einen falschen HRV-Nenner. · In diff: ja (dieselbe Funktion)

  - Plan § „Sichtbare Zahl“ und 50zw — Antwort auf die Frage: `nodata` ist **nur** richtig, wenn im Rückblick **kein** Tag eine Messung hat. Bei einigen Tagen mit Wert wird über diese Tage bewertet (flag/clear), genau wie `wellnessFlag` (`bewertbar`). Der Plan sagt das richtig, nur so festhalten. Die Aussage „Anteil kann nur steigen oder gleich bleiben“ stimmt (Zähler gleich, Nenner ≤). Es fehlen zwei sichtbare Änderungen: (a) Fällt der Nenner auf 0, zeigt die Karte „0/0“ statt „–“. (b) Die Zeile „Mindestens ein Marker vorab auffällig x/y“ verliert ebenfalls Ausfälle im Nenner. Die neue lib-Regel ist die **alte Seitenregel** (Einzeltag, Baseline mit den geprüften Tagen, −0,5 SD), nicht `hrvStatus`. · Fix: Nenner 0 → „–“. Die Zeile „mindestens ein Marker“ unter „Sichtbare Zahl“ nennen. In ARCHITEKTUR und im Modulkopf: „Rückschau der Validierung, nicht `hrvStatus`; Abweichung B-15 offen“, sonst steht in lib/ eine zweite HRV-Antwort ohne Kennzeichnung. · Owner: backend/frontend, docs · Class: h — Wortlaut und Kennzeichnung; der Nenner-0-Fall ist reine Anzeige. · In diff: ja

  - ath-jplk: kein Befund zum Plan.

Class closed: n/a
Evidence: Gelesen: Plan; `bd show` der fünf Beads; teamZugangServer.ts und teamZugang.ts ganz; planZugang.ts:1-120 (ZUGANG_LESEFEHLER-Text); grep aller Aufrufer von darfTeam/darfAthlet/darfAthleten/teamAbsageFuer in src und scripts (22 Treffer in 14 Dateien, von Hand gezählt); einstellungen/page.tsx:20-70; import/page.tsx:15-60; lib/data/teams.staffTeamIds; tracker/schreibrecht.ts und gruppen/schreibenServer.ts (Vorbilder mit `null` und Lesefehler); test-konto-der-seite.mjs:2330-2380; test-vbg-consent-aktionen.mjs:1085-1135 und 1415-1440 (eine fehlende Stelle wird rot, nicht still); getEnabledMethods; lib/monitoringConfig.ts ganz; MonitoringNav.tsx:130-340; ErfassenKopf.tsx ganz; hub/mannschaft/[teamId]/page.tsx:70-110; validierung/page.tsx ganz; lib/vbgConsent.ts:340-420; consent-actions.ts:155-200, 355-480, 860-940 (`"use server"` in Zeile 1); beleg/route.ts ganz; text-actions.ts:21-92. Gerechnet mit node: 25·208 = 5200, 25·208·3/7 = 2228,6, 1000/(208·3/7) = 11,2, 1000/208 = 4,8. Keine Mutation (Planprüfung). Nichts geschrieben außer dieser Datei.
Not checked: ath-jplk-Ursache (nur am Bildschirm zu klären, device); Lade-Runden mit zaehle.mjs; ob `diagnostics-actions:472` lesend oder schreibend ist; die übrigen eigenen staff_teams-Leser außerhalb von teamZugangServer (cycleFlagsServer, rail, gruppen/laden, physio/actions, hub/actions, admin-Seiten): nicht im Auftrag des Beads, nicht auf `[]`-Muster geprüft; echte Datenbank (kein Zugriff).
Blocked tool calls: none

## Backend report — ath-8hvr, Durchgang A (ath-zwpc)

Did:
- **Regel** `src/lib/auth/teamZugang.ts`: neu `Zugangsgrund = "ja" | "nein" | "lesefehler"`, `teamZugangsgrund(profil, staffTeamIds | null, teamId)`, `athletenZugangsgrund(profil, staff | null, ids, zeilen | null)` und der Satz für lesende Wege `ZUGANG_NICHT_PRUEFBAR` („Die Berechtigung ließ sich gerade nicht prüfen. Bitte erneut versuchen.“). Mit gelesener Liste ist die Antwort genau `darfTeamSehen`. Wer über die eigene `team_id` passt (Admin, Trainer, Athlet, AT/Physio mit eigener `team_id`), braucht die Liste nicht und behält sein Ja. „lesefehler“ gibt es nur, wenn die Antwort an der fehlenden Liste hängt. Ein sicheres Nein (Athlet ohne Profilzeile oder ohne Mannschaft, Trainer fremd) geht einem Lesefehler vor.
- **Lader** `src/lib/auth/teamZugangServer.ts`: `darfTeam`/`darfAthlet`/`darfAthleten` bleiben `Promise<boolean>`, wahr nur nach gelesenem Ja. Neu sind `pruefeTeamZugang`, `pruefeAthletZugang` und `pruefeAthletenZugang(…, { art: "schreiben" | "lesen", nein })` → `{ ok: true } | { ok: false; message; lesefehler }`. Schreibende Wege bekommen bei Lesefehler `ZUGANG_LESEFEHLER`, lesende `ZUGANG_NICHT_PRUEFBAR`, ein Nein bekommt den bisherigen Satz der Aufrufstelle. `staff_teams` liest jetzt `lib/data/teams.staffTeamIds(createAdminClient())` (`null` = nicht lesbar). `betreuteTeamIds` ist entfernt (eigener zweiter Leser, verwarf den Fehler). Auch `teamAbsageFuer` ist entfernt, weil kein Aufrufer mehr übrig ist. Der Fehler beim Lesen von `profiles` wird nicht mehr verworfen. Ohne Abfrage geht es, wo die Antwort im Profil steht (leere Kennung, Admin, Trainer, eigene `team_id`). Kein Weg wirft; das Protokoll schreibt nur Tabelle und festes Wort.
- **Alle 22 Aufrufer** in 14 Dateien stehen als `const zugang = await pruefe…Zugang(…)` mit folgendem `if (!zugang.ok)` (Seiten: erstes Element im `Promise.all`):

| # | Datei:Zeile | Aktion | Art | Satz bei Nein / bei Lesefehler |
|---|---|---|---|---|
| 1 | src/app/physio/termine/actions.ts:387 | loadBookedSlots | lesen | „Keine Berechtigung für diese Mannschaft.“ / `ZUGANG_NICHT_PRUEFBAR` (als `{ fehler }`) |
| 2 | src/app/admin/progress/export-actions.ts:43 | getProgressExport | lesen | wirft wie bisher mit dem Satz (Knopf zeigt seine Fehlermeldung) |
| 3 | src/app/admin/progress/report-actions.ts:62 | getDiagnosticReport | lesen | Nein → `null` wie bisher; Lesefehler → wirft (Knopf: „Der Bericht ist fehlgeschlagen“, statt „Keine Daten gefunden“) |
| 4 | src/app/admin/progress/vbg/consent-actions.ts:251 | requestConsent | schreiben | „Keine Berechtigung für diesen Athleten.“ / `ZUGANG_LESEFEHLER` |
| 5 | src/app/admin/progress/vbg/consent-actions.ts:360 | revokeConsent | schreiben | wie 4 |
| 6 | src/app/admin/progress/vbg/export-actions.ts:95 | buildVbgExport | lesen | „Keine Berechtigung für diese Mannschaft.“ / `ZUGANG_NICHT_PRUEFBAR` |
| 7 | src/app/admin/progress/diagnostics-actions.ts:472 | saveWeighIn | schreiben | „Keine Berechtigung für diese Mannschaft.“ (saved 0) / `ZUGANG_LESEFEHLER` |
| 8 | src/app/admin/monitoring/rpe-actions.ts:83 | setTageswert | schreiben | „Dieser Athlet gehört nicht zu einer von dir betreuten Mannschaft.“ / `ZUGANG_LESEFEHLER` |
| 9 | src/app/admin/monitoring/actions.ts:134 | deleteDailyLoad | schreiben | „Dieser Athlet gehört nicht zu deiner Mannschaft.“ / `ZUGANG_LESEFEHLER` |
| 10 | src/app/admin/monitoring/actions.ts:197 | saveDailyLoads | schreiben | „Mindestens ein Athlet gehört nicht zu deiner Mannschaft.“ / `ZUGANG_LESEFEHLER` |
| 11 | src/app/admin/monitoring/import-actions.ts:61 | importiere | schreiben | „Keine Berechtigung für diese Mannschaft.“ / `ZUGANG_LESEFEHLER` |
| 12 | src/app/admin/monitoring/import-actions.ts:204 | gespeicherteWerte | lesen | „Keine Berechtigung für diese Mannschaft.“ / `ZUGANG_NICHT_PRUEFBAR` |
| 13 | src/app/admin/monitoring/tageswerte-actions.ts:48 | speichereKioskEintrag | schreiben | „Dieser Athlet gehört nicht zu deiner Mannschaft.“ / `ZUGANG_LESEFEHLER` |
| 14 | src/app/admin/monitoring/tageswerte-actions.ts:103 | uebernehmeDauerFuerAlle | schreiben | „Diese Mannschaft betreust du nicht.“ / `ZUGANG_LESEFEHLER` |
| 15 | src/app/admin/monitoring/tageswerte-actions.ts:165 | setzeTageswerteEinrichtung | schreiben | wie 14 |
| 16 | src/app/admin/monitoring/tageswerte-actions.ts:194 | setzeEinheitFuerAlle | schreiben | wie 14 |
| 17 | src/app/admin/monitoring/cmj/actions.ts:52 | speichereCmjTest | schreiben | „Dieser Athlet gehört nicht zu deiner Mannschaft.“ / `ZUGANG_LESEFEHLER` |
| 18 | src/app/admin/monitoring/cmj/actions.ts:85 | loescheCmjTest | schreiben | wie 17 |
| 19 | src/app/admin/monitoring/submax/actions.ts:45 | speichereSubmaxTest | schreiben | „Dieser Spieler gehört nicht zu deiner Mannschaft.“ / `ZUGANG_LESEFEHLER` |
| 20 | src/app/admin/monitoring/submax/actions.ts:70 | loescheSubmaxTest | schreiben | wie 19 |
| 21 | src/app/admin/monitoring/einstellungen/page.tsx:35 | Seite Einrichtung | lesen | „Bitte eine Mannschaft über den Hub öffnen.“ / `ZUGANG_NICHT_PRUEFBAR`, als Absatz unter „Einrichtung“ |
| 22 | src/app/admin/monitoring/import/page.tsx:31 | Seite Import | lesen | wie 21, unter „Import“ |

  In `monitoring/actions.ts` und `vbg/consent-actions.ts` habe ich nur die Importzeile und die Zugangsprüfungen geändert (B arbeitet dort parallel).
- **Tests:** neu `scripts/test-zugang-grund.mjs`. Teil A prüft die Regel über 300 Kombinationen und feste Einzelfälle. Teil B prüft den Lader gegen eine Attrappe mit Fehler und Wurf je Tabelle, bei schreibenden und lesenden Wegen. Teil C liest jeden Aufruf im Quelltext: die Form `const`/`!x.ok`, kein `darfTeam(`/`darfAthlet(`/`darfAthleten(`/`teamAbsageFuer(` außerhalb des Laders, genau die 22 Stellen. Dazu kommen 13 Gegenproben. Angepasst, ohne eine Gegenprobe zu streichen:
  - `test-konto-der-seite.mjs`: Attrappe `pruefeTeamZugang`; der Schalter-Anker für loadBookedSlots ist jetzt `if (!zugang.ok) return { fehler: zugang.message };`.
  - `test-vbg-consent-aktionen.mjs`: Anker `ATHLET` auf die neue Zeile, M1, M2 und M4 unverändert.
  - `test-vbg-export-protokoll.mjs`: Attrappe `pruefeTeamZugang`; die Gegenprobe „Absage durchgereicht“ ist auf `if (!zugang.ok) return zugang;` umgestellt.
  - Nicht nötig waren Änderungen an den Attrappen in test-zeichen-kopierwege:639, test-einheit-datum:94, test-tag-datum:87 und test-belegung:1070: Die dort geladenen Module importieren `teamZugangServer` nicht.

Why: Den Rahmen geben die Festlegungen 1 und 2 nach critical Plan-Runde 1. Mit der booleschen Form lehnt ein vergessener oder alter Aufruf weiter ab. Die Objektform ist nur zusammen mit dem Quelltext-Test erlaubt, und der wird bei `!(await pruefe…)` rot. Den Grund liefert die reine Regel in `lib/`, damit er prüfbar ist; Seiten und Aktionen rechnen nichts selbst. Für einen Lesefehler ruft der Lader die vorhandene `staffTeamIds`, statt eine zweite Antwort auf dieselbe Frage zu bauen.

Evidence (einzeln nacheinander, letzter Stand):
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- `node scripts/test-zugang-grund.mjs` → „OK – 1077 Pruefungen gruen (13 Gegenproben rot wie erwartet)“. Mit `ZEIGE=1` wird jede Gegenprobe rot, und zwar an der genannten Prüfung:
  - R1 (eigene team_id trägt nicht ohne Liste) → „A: AT eigene team_id, Liste nicht lesbar → ja“
  - R2 (Lesefehler wird nein, Stand vorher) → „A: AT fremde Mannschaft, Liste nicht lesbar → lesefehler“
  - R3 (Lesefehler öffnet) → „A: Lesefehler öffnet nie (ja nur ohne Abhängigkeit von der Liste)“
  - R4 (Lesefehler vor sicherem Nein) → „A: Athleten, sicheres Nein vor Lesefehler (ohne Mannschaft)“
  - L1 (`staffTeamIds ?? []`, alter `betreuteTeamIds`) → „B: Team, staff_teams fehler, schreibend → Lesefehler-Satz“
  - L2 (Profilfehler verworfen) → „B: Athlet, profiles fehler → Lesefehler-Satz“
  - L3 (lesen/schreiben vertauscht) → beide Satz-Prüfungen
  - L4 (Wurf nicht gefangen) → „B: Athleten, profiles wurf → Lesefehler-Satz“
  - Q1 (`if (!(await pruefeAthletZugang(…)))` in cmj) → „C: jeder Aufruf in der Form const/!x.ok …“
  - Q2 (`if (!zugang)` in rpe) → dieselbe Prüfung
  - Q3 (Import-Seite fragt `zugang.ok` nicht ab) → dieselbe Prüfung
  - Q4 (wieder `darfAthlet` in submax) → Form-Prüfung und „C: die 22 Aufrufstellen in 14 Dateien“
  - Q5 (Prüfung in setzeTageswerteEinrichtung gestrichen) → „C: die 22 Aufrufstellen in 14 Dateien“
- `node scripts/test-team-zugang.mjs` → OK – 96 · `test-konto-der-seite` → OK – 2649 · `test-vbg-consent-aktionen` → OK – 575 · `test-vbg-export-protokoll` → OK – 52 · `test-plan-zugang-aufrufe` → OK – 65 · `test-zeichen-kopierwege` → OK – 77 · `test-einheit-datum` → 563 bestanden · `test-tag-datum` → OK – 64 · `test-belegung` → 362/362 · `test-gruppen-schreiben` → OK – 356 · `test-messgeraet` → OK – 75 · `test-cod-tests` → 37 · `test-alter-zahlen` → OK – 35 · `test-schreibpruefung` → OK – 49 · `test-lesefehler-b1qr` → OK – 280.
- `node scripts/check.mjs zugang` → „GRUEN – tsc und 6 Testskripte“.
- Nicht gelaufen (Sache des Leads): die ganze Suite, `next build`, `angriffe.mjs`/Zugriffsproben, Gerät.

**Zeilen für ARCHITEKTUR.md:**
- Zeile „Darf er auf **diese** Mannschaft?“: Den Satz „**Grenze:** `lib/auth/teamZugangServer.betreuteTeamIds` liest … öffnet nichts)“ ersetzen durch: „`lib/auth/teamZugangServer` liest `staff_teams` über `staffTeamIds` (Admin-Client). `darfTeam`/`darfAthlet`/`darfAthleten` → `boolean`, wahr nur nach gelesenem Ja. `pruefeTeamZugang`/`pruefeAthletZugang`/`pruefeAthletenZugang(…, { art, nein })` → `{ ok: true } | { ok: false, message, lesefehler }`; Lesefehler schreibend `ZUGANG_LESEFEHLER`, lesend `ZUGANG_NICHT_PRUEFBAR`. Die Regel dazu ist `lib/auth/teamZugang.teamZugangsgrund`/`athletenZugangsgrund`: Wer über die eigene `team_id` passt, behält sein Ja auch bei Lesefehler (ath-zwpc; 22 Aufrufe). Prüfung: `test-zugang-grund` (Regel, Lader, jeder Aufruf im Quelltext).“
- Zeile „Wer darf an diesem Plan … schreiben“: `darfAthlet`/`darfTeam`/`teamAbsageFuer` → `darfAthlet`/`darfTeam`/`pruefe…Zugang` (`teamAbsageFuer` gibt es nicht mehr).

**Was frontend verdrahten muss:** nichts, damit die Lösung richtig ist; beide Seiten zeigen schon `zugang.message`. Möglich, aber nicht nötig: (a) Gestaltung des Lesefehler-Absatzes auf Einrichtung und Import, falls er anders aussehen soll als „Bitte eine Mannschaft über den Hub öffnen.“ (`zugang.lesefehler` steht bereit); (b) DiagnosticReportButton zeigt bei Lesefehler „Der Bericht ist fehlgeschlagen. Bitte noch einmal versuchen.“ (Wurf). Wer den genauen Satz will, braucht eine neue Antwortform der Aktion; das ist nicht gebaut.

Questions raised: none. Sensibles: Der Lader liest weiter nur `team_id` und Kennungen mit dem Dienstzugang; ins Protokoll kommen keine Kennung und keine Datenbankmeldung (Teil B prüft das).

Zweite Befunde (genannt, nicht gebaut):
1. `report-actions.getDiagnosticReport` wirft bei Lesefehler. Das ist ein bewusster Bruch von „Server-Aktionen dürfen nicht werfen“, nach dem Muster des Wurfs von `alleDiagnostik` in derselben Aktion. Ohne neue Antwortform kommt der genaue Satz nicht an. Klasse h (der Nutzer sieht eine wahre, allgemeine Meldung).
2. `lib/auth/teamZugang.teamAbsage` hat in `src/` keinen Aufrufer mehr (nur `test-team-zugang`). Klasse h, Größe S.
3. `scripts/sicherheit/angriffe.mjs:992` nennt in einem Kommentar `darfAthlet/darfTeam` (storage-Datei). Klasse h.
4. Weitere eigene `staff_teams`-Leser außerhalb von teamZugangServer (cycleFlagsServer, rail, gruppen/laden, physio/actions, hub/actions, admin-Seiten) habe ich nicht auf das `[]`-Muster geprüft (wie critical, „Not checked“).

Blockers: none

Blocked tool calls: none

Hinterlassen: `scripts/test-zugang-grund.mjs` (neu, gehört zur Aufgabe). Hilfsskript `/private/tmp/claude-501/s/203299689732/scratchpad/umstellen.mjs` liegt außerhalb des Worktrees.

## Backend report — ath-8hvr, Durchgang B (ath-x0i9, ath-8hvr, ath-50zw)

Did:

**ath-x0i9 (Beleg nach Widerruf)**
- `src/lib/vbgConsent.ts`: neue reine Regel `beendenderWiderruf(link, widerrufe)` → `{ zeitpunkt: number | null; satz } | null`. Eigene Zeile `revoked` → deren `revoked_at` (nie `created_at`, das wäre die Anforderung), Satz `WIDERRUFEN_LINK`. Sonst der **früheste** Widerruf, nach dem der Link nicht streng später angefordert wurde. Erteilt → `WIDERRUFEN_ERTEILT`, offen → `WIDERRUFEN_LINK`. Ein unlesbarer Zeitpunkt beendet den Link, aber ohne Datum (bisher „Invalid Date“). Die Zeit eines Widerrufs steht jetzt einmal in `widerrufZeit()`, das auch `juengsterWiderruf` nutzt (Satz 1).
- `src/lib/vbg/widerrufeServer.ts` (neu, **ohne** `"use server"`): `widerrufZeilenLesen` (Zeilen; Fehler, Wurf, keine Liste oder volle Seite → `fehler`) und `widerrufeLesen` (unverändert in Form und Verhalten, aus `consent-actions.ts` hierher verschoben). `consent-actions.ts` importiert sie nur noch. Die Aufrufstellen und `darfAthlet` sind unangetastet.
- `src/app/admin/progress/vbg/text-actions.ts` `getActiveConsentText`: Rückgabe jetzt `{ ok: false; fehler } | { ok: true; …; pflichtangaben }`. Jeder der fünf Lesefehler (Fassung, Link, Mannschaft, Verein, Einstellungen) wird `ok: false`, nie mehr der Entwurf aus dem Code. `tsc` erzwingt die Prüfung bei beiden Aufrufern.
- `src/app/einwilligung/[token]/page.tsx` (Ausnahme laut Brief): `!text.ok` → Karte „Der Text der Einwilligung lässt sich gerade nicht laden. Bitte später erneut öffnen.“, kein Formular.
- `src/app/einwilligung/[token]/beleg/route.ts` (Ausnahme laut Brief): Lesefehler bei Link, Name, Widerrufen, aktiver Fassung/Pflichtangaben oder gespeichertem Wortlaut → 503 „Der Beleg lässt sich gerade nicht erstellen. Bitte später erneut versuchen.“ Nach Widerruf: Abschnitt „Widerruf“ mit „**Widerrufen am TT.MM.JJJJ.**“ (Berliner Tag; ohne lesbares Datum nur „**Widerrufen.**“) plus der Satz der Seite. Kein „noch nicht vollständig“, kein „kann jederzeit widerrufen werden“ für diesen Link, kein Widerrufslink. `revoked_note`/`revoked_by` kommen nicht in die Datei. Ein Beleg ohne Widerruf (auch der neue nach neuer Erteilung) bleibt wie heute.
- **Nötig für Festlegung 4, darum mitgebaut:** Bisher ersetzte der Beleg den gespeicherten Wortlaut durch die **heute aktive** Fassung, sobald `## Verantwortlicher` darin fehlte. Diese Überschrift steht in keiner gespeicherten Fassung, nur in den angehängten Pflichtangaben (`lib/vbg/controller.ts:157`, grep). Bei vollständigen Pflichtangaben zeigte der Beleg also immer die aktuelle Fassung. Jetzt: gespeicherter Wortlaut + `pflichtangaben`. Eine Fassung, die über `text_id` nicht mehr da ist, gibt ebenfalls 503 (vorher Leertext → aktive Fassung).

**ath-8hvr (`getEnabledMethods`)**
- `src/lib/monitoringConfig.ts`: `aktiveVerfahrenAus(antwort)` (rein) und `ladeAktiveVerfahren(supabase, teamId)` (eine Runde `select("*")`, Name aus derselben Zeile, `TRACKER_NAME_STANDARD` „Tracker“, `KEINE_VERFAHREN`). `null` nur, wenn `schalter` oder `tracker` nicht lesbar sind, nicht wegen `acwr_model`. Protokoll wie `ladeMonitoringConfig`.
- `src/app/admin/monitoring/actions.ts:10`: `getEnabledMethods` → `Promise<AktiveVerfahren | null>`. Ohne Anmeldung wie bisher `KEINE_VERFAHREN`, sonst `ladeAktiveVerfahren`. Die zweite Abfrage nur für `tracker_name` ist weg. Mein Import steht in einer eigenen neuen Zeile, damit er nicht mit Durchgang A an der Importzeile von `darfAthlet` kollidiert.
- Die Leser kompilieren: `ErfassenKopf.tsx` und `hub/mannschaft/[teamId]/page.tsx` mit expliziter `verfahren !== null`-Prüfung, ohne `?.`. Bei `null`: in ErfassenKopf wird nichts ausgeblendet und es gibt keinen Stand für CMJ/Submax/GPS; auf der Hub-Seite gibt es keine GPS-Zeile. Die Anzeige („nicht lesbar“) ist frontend's (unten). `MonitoringNav.tsx` kompiliert unverändert, **hängt aber zur Laufzeit bei `null`** auf „Verfahren werden geladen …“ (critical-Befund). Das muss frontend verdrahten.

**ath-50zw (HRV-Rückschau)**
- `src/lib/validierungHrv.ts` (neu): `hrvRueckschau({ eintraege, ereignis, rueckblick })` → `"flag" | "clear" | "nodata" | "unbekannt"`. Wörtlich die alte Seitenregel: Einzeltag, Baseline aus den 28 Tagen vor dem Ausfall (`HRV_BASELINE_DAYS`, gleicher Wert 28), `−0,5·SD`, `HRV_SD_FLOOR`. Neu ist nur: kein Tag im Rückblick mit Messung → `nodata`. `eintraege === null` (Lesefehler) → `unbekannt`. Der Modulkopf sagt: Rückschau der Validierung, nicht `hrvStatus`, Abweichung B-15 offen. Die Seite selbst ist nicht angefasst.

Why: Die Festlegungen 3–6 des Plans, Punkt für Punkt. Das Lesen der Widerrufe musste aus der `"use server"`-Datei, sonst wäre der Beleg-Import ein öffentlicher Endpunkt. `getActiveConsentText` als Union, damit ein Aufrufer den Fehler nicht übersehen kann (`tsc`). Ohne das Lesen in der Route hätte ein Lesefehler wieder den heutigen Text als „zugestimmt“ ausgegeben. `beendenderWiderruf` antwortet nachweislich genau dann „beendet“, wenn `nachWiderrufAngefordert(link, juengsterWiderruf(…))` nein sagt (Test B12). Damit gibt es keine zweite Antwort auf „ist dieser Link tot?“.

Evidence (einzeln gelaufen, Ausgabe gelesen):
- `npx tsc --noEmit` → keine Ausgabe (grün), zuletzt nach allen Änderungen.
- `node scripts/test-vbg-consent.mjs` → `vbg-consent: 150 Tests OK`. Neu: B1–B12, darunter die sieben Zustände aus dem Review (offen, zweiter Sorgeberechtigter fehlt, Familie, Verein, alt nach neuer Erteilung, neu nach neuer Erteilung, zwei Widerrufe), dazu offener/halb unterschriebener Link vor dem Widerruf, eigene Zeile ohne `revoked_at`, unlesbare Anforderung, Gleichstand, unlesbarer Widerruf und 72 Rasterfälle gegen `nachWiderrufAngefordert`. Gegenproben, jede rot an der benannten Prüfung: GB1 jüngster statt frühester → **B7**; GB2 eigene Zeile mit `created_at` → **B3**; GB3 Gleichstand als danach → **T**; GB4 Infinity als Datum → **U**; GB5 erteilter Link mit `WIDERRUFEN_LINK` → **B4**, U; GB6 Widerrufe vor der Anforderung beenden → **B6**. Gefangen beim Bauen: U war zuerst ein Vergleich über `JSON.stringify`, und `JSON.stringify(Infinity)` ist `"null"`, GB4 blieb grün. Jetzt `=== null`, und GB4 ist rot. Die bestehenden G8/G11 zeigten auf die verschobene Zeile, nur ihr Anker ist angepasst (`widerrufZeit`), rot weiter an P4 bzw. U1.
- `node scripts/test-vbg-consent-aktionen.mjs` → `OK – 575 Pruefungen gruen`. M45 und M56 liefen gegen Text in `consent-actions.ts`, der umgezogen ist. Sie stehen jetzt als `WIDERRUF_GEGENPROBEN` an `lib/vbg/widerrufeServer.ts` (Mutante per `Module._load`, wie `GUARD_GEGENPROBEN`). Sie sind rot an denselben Fällen wie vorher: M45 „requestConsent liest Widerrufe, volle Seite …“, M56 an allen drei „Widerruf einer anderen Person“-Fällen. Keine Gegenprobe gestrichen.
- `node scripts/test-vbg-leser.mjs` → `OK – 8 Pruefungen gruen`; `lib/vbg/widerrufeServer.ts` steht als neuer `link`-Leser in `LESER`.
- `node scripts/test-lesefehler-b1qr.mjs` → `OK – 298 Pruefungen gruen (davon 58 Gegenproben)`. Neu: M12–M19 (`aktiveVerfahrenAus`, `ladeAktiveVerfahren`), EM1–EM3 (`getEnabledMethods` selbst: Fehler und Wurf → `null`, eine Abfrage, ohne Anmeldung keine Abfrage). Gegenproben: „Lesefehler als alles aus“ → **M12**; „Bedingung von ladeMonitoringConfig übernommen (acwr_model)“ → **M14**; „Wurf als alles aus“ → **M17 wurf**; „Name nicht aus der Zeile“ → **M18**; „getEnabledMethods: nicht lesbar als alles aus“ → **EM1 fehler**.
- `node scripts/test-validierung-hrv.mjs` (neu) → `OK – 18 Pruefungen gruen (5 Gegenproben)`, auch unter `TZ=UTC` und `TZ=Europe/Berlin`. Bekannte Fälle F1–F10 (inkl. Monatsrand 28.02.→03.03., Ausfalltag, Tag −8, Mindest-SD; die F9-Schwelle mit `Math.log` nachgerechnet). C1: 3 000 Zufallsverläufe gegen die alte `hrvFlag` (wörtlich aus page.tsx kopiert) zeigen keine Abweichung außer „clear ohne Messung → nodata“. C2 zeigt, dass beide Arten in der Stichprobe vorkommen. Gegenproben: GV1 alter Stand → **F3**; GV2 Lesefehler als nodata → **F1**; GV3 Ausfalltag in der Baseline → **F10**; GV4 Rückblick verschoben → **F4**; GV5 ohne Mindest-SD → **F9**. Zwei Eingabefehler in meinen eigenen Fällen (F2 hatte 10 statt 9 Baseline-Werte; F4 lag nach der Verschiebung noch im Fenster) habe ich an den Eingaben korrigiert, nicht an der Regel.
- Mitlaufen lassen, weil meine Dateien darin vorkommen oder sie über `src/` zählen, alle grün: `test-konto-der-seite` (2649), `test-vbg-fassung` (12), `test-ladezeit` (Ratsche hält), `test-statistik` (hält), `test-belege` (0 unbelegt), `test-actionguard` (142), `test-selectall` (142), `test-heute-berlin` (49), `test-design` (hält), `test-sicherheit` (10), `test-schreibpruefung` (49).
- **Nicht gelaufen:** die volle `check.mjs`, `next build`, Probes, Device, alles Laufzeitverhalten der Route und der Seite. Die Route ist nur über `tsc` geprüft; ein Testskript kompiliert sie nicht (NextResponse, docx).

**Aufrufer (grep, vollständig):**
- `getEnabledMethods`: `components/monitoring/MonitoringNav.tsx:153`, `components/start/ErfassenKopf.tsx:24`, `app/hub/mannschaft/[teamId]/page.tsx:88` (sonst nur ein Kommentar in `admin/monitoring/layout.tsx:14`).
- `getActiveConsentText`: `einwilligung/[token]/page.tsx:19`, `einwilligung/[token]/beleg/route.ts` (jetzt ein Aufruf statt zwei).
- `widerrufeLesen`: `consent-actions.ts` in `requestConsent`, `getConsentByToken` und `grantConsent` (drei Stellen, unverändert), Definition jetzt in `lib/vbg/widerrufeServer.ts`. `widerrufZeilenLesen`: nur die Route.
- `juengsterWiderruf`: `lib/vbgConsent` (`evaluateConsent`), `lib/vbg/widerrufeServer`. `beendenderWiderruf`: nur die Route.
- `hrvRueckschau`: noch kein Aufrufer. Frontend verdrahtet `validierung/page.tsx`.
- `ladeAktiveVerfahren` / `aktiveVerfahrenAus`: nur `getEnabledMethods`.

**Was frontend verdrahten muss:**
1. `MonitoringNav.tsx:153-169`: in `.then` bei `e === null` → `setLoadFailed(true)` statt `setEnabled(null)` (sonst bleibt „Verfahren werden geladen …“ stehen). Im `catch` nicht alles auf `false` setzen. Solange `loadFailed` gilt, an keinem Reiter „aus“. Satz: `VERFAHREN_NICHT_LESBAR` aus `lib/monitoringConfig`.
2. `ErfassenKopf.tsx`: Bei `verfahren === null` den Zustand zeigen (z. B. „?“ an CMJ/Submax/GPS oder `VERFAHREN_NICHT_LESBAR`). Heute ist dann still nichts ausgeblendet und es gibt keinen Stand.
3. `hub/mannschaft/[teamId]/page.tsx:96`: Bei `verfahren === null` einen Satz statt der fehlenden GPS-Aufgabe. Heute ist dann `gpsDa = null`, also keine Zeile.
4. `admin/monitoring/validierung/page.tsx`: `hrvFlag` durch `hrvRueckschau({ eintraege: hrvNichtLesbar ? null : (hByPlayer.get(pid) ?? []), ereignis: ev.event_date, rueckblick: LOOKBACK })` ersetzen. Die HRV-Abfrage über `selectInBetween<HrvEntry>(supabase, "hrv_entries", …, "player_id", ids, "entry_date", dateKey(dataFrom), heuteTag, undefined, ["player_id", "entry_date"])`. Achtung: `selectInBetween` **wirft** bei Fehler, also `.then(d => d, () => null)` für „unbekannt“. Nenner 0 → „–“. HRV-Karte/-Spalte bei Lesefehler „nicht geladen“. Der `FlagCell`-Titel für `unbekannt` sagt fest „ACWR-Modell nicht geladen“ und muss je Marker passen. Der Typ `Flag` der Seite deckt sich mit `RueckschauFlag` aus der lib.

**Zeilen für `ARCHITEKTUR.md`** (docs/Lead):
- Zeile 34 (Wann zählt die VBG-Einwilligung …), „offen: der Beleg nennt einen Widerruf durch den Verein nicht (ath-x0i9)“ ersetzen durch: „**Beleg** (`einwilligung/[token]/beleg`, ath-x0i9): `beendenderWiderruf(link, widerrufe)` in `lib/vbgConsent` – eigene widerrufene Zeile → ihr `revoked_at`, sonst der früheste Widerruf, nach dem der Link nicht streng später angefordert wurde (dieselbe Grenze wie `nachWiderrufAngefordert`, Zeit über `widerrufZeit`); Satz der Seite (`WIDERRUFEN_ERTEILT`/`WIDERRUFEN_LINK`), Datum nur, wenn lesbar; kein Widerrufslink, kein „noch nicht vollständig“, nie `revoked_note`/`revoked_by`. Wortlaut = gespeicherte Fassung (`text_id`) + Pflichtangaben (`getActiveConsentText().pflichtangaben`); jeder Lesefehler (Link, Name, Widerrufe, Fassung, Pflichtangaben) → 503. Prüfung `test-vbg-consent.mjs` B1–B12, GB1–GB6.“
- Zeile 33 bzw. 34: „Widerrufe einer Person liest `lib/vbg/widerrufeServer` (`widerrufeLesen`, `widerrufZeilenLesen`; ohne `"use server"`, Dienstzugang, Aufrufer haben Link oder Person geprüft) für `consent-actions` und den Beleg.“ Dazu: „`getActiveConsentText` (`text-actions`) → `{ ok: false; fehler }` bei jedem Lesefehler, nie der Entwurf aus dem Code; die öffentliche Seite zeigt dann kein Formular.“
- Zeile 96 (monitoring_config), ergänzen: „Die Reiter (`getEnabledMethods` in `admin/monitoring/actions`, Leser: `MonitoringNav`, `ErfassenKopf`, Mannschaftsseite des Hubs) über `ladeAktiveVerfahren`/`aktiveVerfahrenAus` → `AktiveVerfahren | null`, eine Runde, Name `tracker_name` aus derselben Zeile (fehlt → `TRACKER_NAME_STANDARD`); `null` nur bei unlesbaren Schaltern oder GPS-Schalter, nicht wegen `acwr_model` (ath-8hvr). Prüfung `test-lesefehler-b1qr` M12–M19, EM.“
- Neue Zeile: „**War vor einem Ausfall ein HRV-Flag aktiv (Validierung)?** (ath-50zw) | `lib/validierungHrv` – `hrvRueckschau({ eintraege, ereignis, rueckblick })` → `flag`/`clear`/`nodata`/`unbekannt`. Die **alte Seitenregel** (Einzeltag gegen die 28 Tage vor dem Ausfall, −0,5·SD, `HRV_SD_FLOOR`), **nicht** `hrvStatus`; Abweichung B-15 offen. `nodata` nur, wenn die Baseline nicht bereit ist oder kein Tag im Rückblick eine Messung hat; `null` (Lesefehler) → `unbekannt`. Aufrufer: `admin/monitoring/validierung/page`. Prüfung `test-validierung-hrv.mjs` (Charakterisierung gegen die alte Regel, 3 000 Verläufe).“

Questions raised: none an den Lead während der Arbeit. Datenschutz-Hinweise für critical/Lead:
- Der Beleg enthält wie bisher Name und Unterschriften (kein Gesundheitswert); neu ist nur ein Widerrufsdatum. Notiz und Urheber des Widerrufs bleiben draußen. Die 503-Antwort verrät nichts über den Token.
- **Zweiter Befund, genannt, nicht gebaut (h):** `getActiveConsentText` ist ein Export einer `"use server"`-Datei, also ein öffentlicher Endpunkt. Mit einem beliebigen Token liest er mit dem Dienstzugang Fassung und Pflichtangaben des Vereins zu diesem Link. Die Inhalte sind ohnehin öffentlich (Art.-13-Angaben), vorbestehend. Gleiches Muster wie `getSupersededAfter` (ath-aap): Umzug in einen Lader ohne `"use server"` wäre die Abhilfe.
- **Zweiter Befund, genannt, nicht gebaut (h):** Festlegung 3 wörtlich umgesetzt: Bei einer eigenen widerrufenen Zeile gilt deren `revoked_at`. Widerruft der Verein im Februar und die Familie den (schon toten) erteilten Link im April über ihren Widerrufslink, nennt der Beleg April, obwohl die Einwilligung im Februar endete. Ob stattdessen das Frühere gelten soll, entscheidet der Lead/HG; ein Einzeiler in `beendenderWiderruf`.
- **Vorbestehend, genannt:** `validierung/page.tsx` lädt Wellness über `selectInBetween`, das bei Fehler wirft. Ein Wellness-Lesefehler reißt heute `Promise.all` und damit die Seite mit, statt „unbekannt“ zu zeigen.

Blockers: none

Blocked tool calls: none

## Critical review — ath-zwpc (ath-8hvr, Durchgang A)
Reviewing: diff at b57e728f88e95545e92cf65773a6dd76360f9170, depth deep, round 1
Verdict: concerns (kein Klasse-a-Befund; eine Lücke im Quelltext-Test, den der Plan als Sicherheitsargument nennt)

Findings:
  - scripts/test-zugang-grund.mjs:336-341 (Teil C) — Problem: Der Test prüft nur, dass der **erste Gebrauch** von `zugang` die Zeichenfolge `!zugang.ok` ist. Er prüft nicht, dass darauf sofort ein `return`/`throw` folgt, und nicht, dass die Prüfung vor dem ersten Lesen/Schreiben der Aktion steht. Festlegung 1 („Ein Testskript wird rot, sobald ein Aufruf anders dasteht“) hält damit nur für die Gegenprobe `!(await …)`. Zwei falsche Fassungen, die grün blieben (aus dem Regex abgeleitet, nicht ausgeführt, siehe Evidence):
      (1) `src/app/admin/monitoring/cmj/actions.ts:86`: `if (!zugang.ok && zugang.lesefehler) return { ok: false, message: zugang.message };` → Ein sicheres Nein (fremder Athlet) läuft durch bis zum Löschen. Erster Gebrauch ist `!zugang.ok`, 22 Stellen, kein `darf…(`: alle C-Prüfungen bleiben grün. Dasselbe gilt für `if (!zugang.ok) console.error(…);` ohne `return`.
      (2) `src/app/admin/monitoring/tageswerte-actions.ts:194-195`: Die beiden Zeilen `const zugang = …; if (!zugang.ok) return …` stehen hinter dem `update` von `daily_loads` (oder in einem `if (opts.spiel !== undefined) { … }`). Die Form stimmt, es bleiben 22 Stellen: grün. Geschrieben wird dann vor der Prüfung.
    · Trigger: der nächste Umbau einer der 22 Aufrufstellen. · Fix: In Teil C nach `!x.ok` verlangen, dass die Bedingung mit `)` endet und die Anweisung mit `return`/`throw` beginnt (Block: erste Anweisung im Block, wie `report-actions` mit `if (zugang.lesefehler) throw …; return null;`). Außerdem prüfen, dass im Rumpf der Funktion vor dem Aufruf kein `.from(`/`.rpc(`/`.upsert(`/`.update(`/`.delete(` steht (Ausnahme mit Begründung: `rpe-actions.setTageswert` liest die Zeile vorher mit RLS, um die Athleten-ID zu bekommen). `test-plan-zugang-aufrufe` macht das schon für die Planaktionen: „sofortiges `return` vor dem ersten Schreiben“. Zwei neue Gegenproben: die Fassungen (1) und (2), und beide müssen an der Formprüfung rot werden. · Owner: backend · Class: h — Heute ist keine Aufrufstelle falsch (alle 22 von Hand gelesen, siehe Evidence), also kann niemand den Fehler erreichen; der Kontrolle fehlen nur Zähne · In diff: yes
  - src/lib/auth/teamZugang.ts:96 und src/lib/auth/teamZugangServer.ts:34 — Problem: Beide Kommentare nennen `scripts/test-team-zugang.mjs` als Prüfung („prüft das über alle Fälle“, „liest jeden Aufruf im Quelltext nach“). Das Skript enthält aber weder `teamZugangsgrund` noch `pruefe…` (grep: 0 Treffer). Geprüft wird in `scripts/test-zugang-grund.mjs`. Ein Kopf, der auf den falschen Test zeigt, schickt den nächsten Prüfer an die falsche Stelle. · Trigger: lesen. · Fix: beide Kommentare auf `test-zugang-grund.mjs` (Teil A bzw. C) ändern. · Owner: backend · Class: h — nur Text · In diff: yes
  - src/lib/auth/teamZugang.ts:255 `teamAbsage` — Problem: Seit `teamAbsageFuer` entfernt ist, ruft es in `src/` niemand mehr auf (nur noch `scripts/test-team-zugang.mjs:120-123`). Toter Code mit einem eigenen Absagesatz. Den Befund nennt backend selbst (Zweitbefund 2). · Fix: entfernen, den Test anpassen. · Owner: backend · Class: h — toter Code · In diff: yes (Datei; die Zeile nicht)
  - ARCHITEKTUR.md:30 und :32 — Problem: Zeile 30 nennt als „Grenze“ noch `betreuteTeamIds` mit verworfenem Fehler. Zeile 32 nennt `teamAbsageFuer`. Beides gibt es nach diesem Diff nicht mehr. Die Texte zum Ersetzen stehen im backend-Bericht. · Fix: docs-Durchgang. · Owner: docs · Class: h — Dokumentation hinkt nach, im Ablauf vorgesehen · In diff: no
  - src/app/admin/monitoring/rpe-actions.ts:75-80 (outside the list) — Problem: `setTageswert` wirft den `error` beim Lesen der Zeile weg und meldet dann „Eintrag nicht gefunden.“. Das ist genau die Familie „Leerwert als Messwert / Lesefehler als Nein“, die diese Aufgabe 6 Zeilen tiefer behebt. Es lehnt ab und öffnet nichts. · Fix: `error` lesen → `ZUGANG_LESEFEHLER` oder ein eigener Lesesatz. · Owner: backend · Class: h — Die Meldung ist falsch, ein Recht wird nicht berührt · In diff: no (Funktion im Diff, Zeilen nicht)
  - Pre-existing, outside the list: Einige der 22 Aktionen geben Datenbankmeldungen roh an den Browser (`saveWeighIn` „Kader nicht lesbar: ${rosterErr.message}“, `tageswerte-actions` `e1.message`/`error.message`, `deleteDailyLoad` `leseFehler.message`). Fremde Mannschaftsdaten stehen darin nicht, aber sie verraten etwas über die Datenbank. Die neuen Sätze dieses Diffs tun das nicht. · Owner: backend · Class: h · In diff: no

Class closed: n/a

Evidence:
- **Regel (teamZugang.ts:105-152)**: `teamZugangsgrund` gegen `darfTeamSehen` (Zeilen 46-79) Zweig für Zweig gelesen. Mit gelesener Liste gilt für jede Rolle dieselbe Antwort: leere Mannschaft nein; admin ja; trainer/player nur eigene `team_id`; AT/Physio Liste oder eigene `team_id`; eine unbekannte Rolle fällt wie bei `darfTeamSehen` in den Zweig AT/Physio. Ohne Liste ist es „lesefehler“ nur, wenn das Ja an der Liste hängt. Die eigene `team_id` trägt auch ohne Liste (Festlegung 1). `athletenZugangsgrund`: Für ein Ja muss jede Kennung eine Zeile haben, sonst nein. Ein Athlet ohne Mannschaft geht über `teamZugangsgrund(…, null)` und ist nein. Ein sicheres Nein geht einem Lesefehler vor. Leere `ids` und admin sind ja wie vorher. Teil A, 300 Fälle: 5 Rollen × 3 eigene × 5 gefragte × 4 Listen = 300 (nachgerechnet).
- **Lader (teamZugangServer.ts)**: `staffLesen` → `lib/data/teams.staffTeamIds` mit dem Admin-Client (`error`/kein Array/Wurf → `null`, Protokoll nur Tabelle + festes Wort, teams.ts:87-89). `athletGrund`: Profilfehler oder Wurf → lesefehler. Keine Zeile → `[]` → nein, ohne `staff_teams` zu lesen. `athletenGrund`: Kennungen eindeutig, leere herausgefiltert. Mehr als 1000 Kennungen oder eine zu lange URL ergeben fehlende Zeilen bzw. einen Fehler, also nein oder lesefehler, nie ja. Kein Weg wirft (`createAdminClient` liegt jeweils im `try`). Gegenüber vorher keine zusätzliche Runde.
- **22 Aufrufer** (grep `pruefe(Team|Athlet|Athleten)Zugang\(` → 22 in 14 Dateien, kein `darfTeam(`/`darfAthlet(`/`darfAthleten(`/`teamAbsageFuer(` mehr in `src/` außerhalb des Laders). Jede Stelle im Rumpf gelesen. Überall folgt `if (!zugang.ok)` direkt mit `return`/`throw`, und vor jedem Lesen und Schreiben der Aktion steht nur Eingabeprüfung. Einzige Ausnahme ist `setTageswert`: Dort liest die Aktion die Zeile mit RLS vorher, weil die Athleten-ID aus der Zeile kommen muss (bestehende Absicht). Die Nein-Sätze sind gleich wie vorher (`teamAbsage` sagte „Keine Berechtigung für diese Mannschaft.“, Zeile 261). Bei einem Lesefehler stehen nur `ZUGANG_LESEFEHLER` („Nicht gespeichert: Die Berechtigung ließ sich nicht prüfen …“, planZugang.ts:87) oder `ZUGANG_NICHT_PRUEFBAR`, ohne Mannschaft, Kennung oder Datenbanktext. „Gibt es nicht“ und „gehört dir nicht“ antworten gleich, also kein Orakel für die Existenz. `report-actions` gibt bei Nein `null` zurück und wirft bei Lesefehler; `export-actions` wirft bei beiden.
- **Beide Seiten** (einstellungen/page.tsx:34-48, import/page.tsx:29-63): Die parallelen Abfragen laufen über `createClient` (RLS), auch `trackerKonfig` (konfig.ts:71). `messgeraetVorschlaege` hängt an keiner Mannschaft. Bis `!zugang.ok` wird nichts davon gezeigt; abgelehnt werden nur Überschrift und `zugang.message`. Wirft eine Nebenabfrage (z. B. `trackerKonfig`), lehnt `Promise.all` ab und es kommt die Fehlerseite. Daten gehen dabei nicht hinaus, das Verhalten ist unverändert gegenüber vorher.
- **Angepasste Tests**: `test-konto-der-seite` zählt jetzt auch `pruefeTeamZugang` mit. Der Anker der S-Gegenprobe liegt hinter dem Aufruf, die Gegenprobe wird also weiter an „kein Zugriff“ rot (gezählt wird der Aufruf der Attrappe). Abgeschwächt ist dabei nichts. `test-vbg-consent-aktionen`: nur der Anker `ATHLET` ist neu, M1/M2/M4 sind gleich. `test-vbg-export-protokoll`: Die Absage trägt jetzt zusätzlich `lesefehler`. Die Prüfung „Schlüssel genau ok und message“ und die Gegenprobe „Absage durchgereicht“ bleiben bestehen; die Prüfung ist eher strenger geworden. Keine Prüfung ist gestrichen.
- **Gegenproben aus Teil D**, zwei Stichproben am Quelltext nachvollzogen: Q2 (`if (!zugang)`): Der erste Gebrauch ist `!zugang)` ohne `.ok`, also rot. Q3 (Import-Seite `if (!team)`): Der nächste Treffer für `zugang` ist `{zugang.message}`, davor steht `{` statt `!`, also rot. Für beide sind Ersetzung und Ziel richtig. Die Fassungen (1) und (2) im Befund oben habe ich nicht ausgeführt; das Ergebnis ist aus dem Regex in Zeile 323-340 abgeleitet. Nach athlenergy-critical beschreibt critical die Mutation, der Lead oder backend führt sie aus.
- `node scripts/check.mjs zugang` → „GRUEN – tsc und 6 Testskripte (20.7 s)“.
- Worktree unberührt: `git status --short --untracked-files=all` → leer. Keine Mutation, keine Datei im Repo angelegt.
- backend-Bericht gelesen; er hat das Feld `Blocked tool calls`. Seine Aussage „13 Gegenproben“ (8 in D, 5 Quelltext) stimmt mit dem Skript überein.

Not checked:
- Die ganze `check.mjs`, `next build`, `angriffe.mjs`, die lokale Datenbank (laut Brief nicht erlaubt). Die Attrappen in test-zeichen-kopierwege, test-einheit-datum, test-tag-datum und test-belegung nennen nur `darfAthlet`. backend sagt, die geladenen Module importieren `teamZugangServer` nicht; das habe ich nicht nachgeprüft, die volle `check.mjs` zeigt es.
- Ob jede der 22 Stellen die richtige `art` übergibt, deckt kein Test ab. Von Hand gelesen: richtig. Ladezeit (`zaehle.mjs`) nicht gelaufen: keine zusätzliche Runde und keine neue Abfrage auf den Seiten.
- Die anderen `staff_teams`-Leser außerhalb von `teamZugangServer` (backend Zweitbefund 4).
- Wie die Lesefehler-Absätze auf den beiden Seiten aussehen: ein device-Schritt ist möglich, aber einen Lesefehler kann man lokal nicht erzwingen.

Blocked tool calls: none

## Frontend report — ath-8hvr, Durchgang 1

Did:
- **MonitoringNav** (`src/components/monitoring/MonitoringNav.tsx`): `null` von `getEnabledMethods` und der `catch`-Zweig rufen dieselbe Funktion: `setEnabled(null)` und `setLoadFailed(true)`. Kein „alles aus“ mehr. Solange `loadFailed` gilt, ist jeder Opt-in-Reiter sichtbar (`visible`), und `inactive()` kann ohne Stand nie „aus“ schreiben. Der Satz ist `VERFAHREN_NICHT_LESBAR` aus `lib/monitoringConfig`, dazu „Alle Reiter stehen, ohne zu sagen, welche Verfahren aus sind. Seite neu laden.“ (`role="status"`).
- **ErfassenKopf** (`src/components/start/ErfassenKopf.tsx`): Bei `verfahren === null` bleiben alle Reiter, ohne Stand, und unter den Reitern steht `VERFAHREN_NICHT_LESBAR` (`role="status"`, amber). Kein `?.`, nichts ausgeblendet, kein „aus“.
- **Mannschaftsseite** (`src/app/hub/mannschaft/[teamId]/page.tsx`): `CockpitNichtGeladen verfahrenLesbar` ist jetzt `heute.verfahren !== null && verfahren !== null`. Es gibt also **eine** Karte „Verfahren – nicht geladen“ mit demselben Satz, auch wenn nur die Reiter-Schalter unlesbar sind. Die GPS-Aufgabe fehlt dann wie bisher, die Karte sagt warum.
- **Validierung** (`src/app/admin/monitoring/validierung/page.tsx`):
  - `hrvFlag` ruft `hrvRueckschau` aus `lib/validierungHrv`. Der Typ `Flag` ist `RueckschauFlag`. Eigene Regel, `hrvBaseline`, `lnRmssd` und `HRV_SD_FLOOR` sind aus der Seite entfernt.
  - Die HRV-Abfrage blättert über `selectInBetween` (`player_id`, `entry_date`, bis `heuteTag`). `.then(d => d, () => null)` macht den Wurf zu „unbekannt“.
  - Bei unlesbarer HRV: Karte „HRV – nicht geladen“ mit Satz, Zusammenfassung „–“ / „nicht geladen“, Zellen „?“.
  - Nenner 0 steht als „–“ (Karten Wellness, HRV, ACWR mit „keine Datenbasis“, und die Zeile „Mindestens ein Marker …“). Der Zusatz „(ohne ACWR)“ heißt jetzt „(ohne HRV)“, „(ohne ACWR)“ oder „(ohne HRV und ACWR)“.
  - Der `title` der Zelle nennt den Marker: „HRV: nicht geladen“ statt fest „ACWR-Modell nicht geladen“.
- **ath-jplk** (`src/components/start/Bloecke.tsx`, `KopfZeile`): `grid-cols-1` am äußeren und am inneren Raster.

Why:
- jplk, Ursache: Unterhalb von `lg` hatte das Raster keine Spaltenvorgabe, also eine `auto`-Spalte. Deren Mindestbreite ist die des breitesten unbrechbaren Inhalts. Der `truncate`-Satz einer Aufgabe in der Karte „Offen“ ist ein Inhalt ohne Umbruch. Er weitete die Spalte auf 471 px, und die Seite maß 531 px bei 393 px Fenster. `grid-cols-1` ist `minmax(0, 1fr)`, der Satz wird gekürzt statt die Seite zu verbreitern. Kein `overflow-hidden`. Die Spur: die tiefsten ragenden Elemente waren `section.relief-karte` und `div.grid.content-start` mit je 471 px.
- Leser nur mit dem vorhandenen Satz aus `lib/`, kein zweiter Wortlaut (Satz 1). Nicht lesbar heißt nie „aus“ und nie ausgeblendet (Satz 2).

Evidence:
- **Messung ath-jplk** (Playwright als Athletiktrainer, `scripts/ui/sitzung.mjs`, `scrollWidth`/`clientWidth` von `html`, Skript `messe-breite.mjs` im Scratch):

  | Breite | vorher | nachher |
  |---|---|---|
  | 393 px | 531/393, SEITLICH | 393/393, OK |
  | 768 px | 768/768 | 768/768 |
  | 1180 px | 1180/1180 | 1180/1180 |

  Nur der Athletiktrainer sieht die Seite (`requireAthleticTrainer` leitet Trainer nach `/admin/monitoring` um). Andere Rollen gibt es hier nicht zu messen. Zahlen aus der Messung, nicht geschätzt.
- **Erzwungene Lesefehler, Port 3122, je Stelle einmal** (Screenshots im Scratch: `erfassen-forciert.png`, `nav-trainer-forciert.png`, `nav-at-forciert.png`, `team-forciert.png`, `validierung-forciert.png`):
  - `ladeAktiveVerfahren` gab vorübergehend `null` zurück:
    - Erfassen (AT, 1180): Reiter Tageswerte, Live, Import, CMJ, Submax stehen alle, darunter der Satz, kein „aus“.
    - MonitoringNav, Trainer (393): Readiness-Bereich und „Team-Wochen“ stehen, Satz in Amber, kein „aus“.
    - MonitoringNav, AT (`/admin/monitoring/wellness`, 1180): Wellness, HRV, CMJ, Submax stehen, kein „aus“.
    - Mannschaftsseite (AT, 393): Karte „Verfahren · nicht geladen“ mit dem Satz.
  - HRV-Abfrage der Validierung gab vorübergehend `null` zurück (AT, 393):
    - Karte „HRV nicht geladen“.
    - Zusammenfassung HRV „–“ / „nicht geladen“.
    - Zeile „(ohne HRV): 3/3“.
    - HRV-Zellen „?“.
  - **Zurückgenommen:** beide Einschübe mit Edit entfernt. `git grep FORCIERT-FRONTEND -- src` ist leer, und `git diff --stat` zeigt `src/lib/monitoringConfig.ts` nicht (nicht im Diff). Es wurden keine Daten geändert. Der Dev-Server auf 3122 ist gestoppt (`lsof -ti tcp:3122` leer).
- Checks einzeln:
  - `npx tsc --noEmit` → keine Ausgabe (grün), zuletzt nach allen Änderungen.
  - `node scripts/check.mjs lesefehler` → GRUEN – tsc und 2 Testskripte.
  - `node scripts/check.mjs design` → GRUEN – tsc und 2 Testskripte.
  - `node scripts/check.mjs ladezeit` → **ROT**: `FAIL /admin/monitoring/validierung: ohneRiegel 2, Budget 3 – besser. Budget nachziehen: node scripts/test-ladezeit.mjs --budget`. Das ist keine Verschlechterung: Die HRV-Abfrage hat jetzt einen Riegel (`selectInBetween`), die Seite hat eine Abfrage ohne Zeilenriegel weniger (3 → 2). Das Budget in `scripts/ladezeit/budget.json` ist nicht mein Pfad und die Zahl ändert sich durch Backends Vorgabe aus dem Plan. Ich habe es nicht angefasst. Der Lead zieht es nach (Befehl oben) oder gibt es mir ausdrücklich.
- **Nicht gelaufen:** volle `check.mjs`, `next build`, Device-Durchgang, Messung der Rollen Trainer und Physio auf ihren Startseiten (siehe Befund unten).

Befunde, genannt und nicht gebaut:
- `KopfZeile` wird auch von `src/app/trainer/page.tsx` und `src/app/physio/page.tsx` benutzt. Die `grid-cols-1`-Änderung wirkt dort mit; ich habe diese Seiten nicht gemessen. Für device: dort bei 393 px `scrollWidth <= clientWidth` mitprüfen.
- Wellness in `validierung/page.tsx` wirft bei Lesefehler (`selectInBetween` ohne Fangen) und reißt die Seite mit. Das ist schon im Backend-Bericht genannt, nicht Teil dieses Auftrags.
- Die Karte „HRV nicht geladen“ und die Zusammenfassung „HRV – nicht geladen“ sagen dasselbe zweimal; gleiches Muster wie beim ACWR-Modell, deshalb so gelassen.

Questions raised: none

Blockers: none

Blocked tool calls: none

## Critical review — ath-8hvr Teil B (ath-x0i9, ath-8hvr, ath-50zw)
Reviewing: diff at 4f3d128 (Zusammenführung bcc34e4), depth standard, für x0i9 deep, round 1
Verdict: concerns (1 a, 1 a unter Vorbehalt der Zählabfrage, 1 b, 3 h)

Findings:
  - src/app/einwilligung/[token]/beleg/route.ts:86-90 — Problem: Der Beleg setzt die **heutigen** Pflichtangaben nach Art. 13 (`getActiveConsentText(token).pflichtangaben`, gebaut aus den heutigen `vbg_controller_settings`) unter den gespeicherten Wortlaut. Ohne Kennzeichnung stehen sie als Teil des Textes da, dem zugestimmt wurde. Bei der Zustimmung sah die Familie die Pflichtangaben von damals: Die Seite zeigt `text.body`, und dort sind sie angehängt. Ein Stand von damals ist nirgends gespeichert (in `vbg_consents` fehlt eine Spalte dafür, 0091/0093 gelesen). Hat der Verein seitdem Verantwortlichen, Datenschutzbeauftragten oder Kontakt geändert, zeigt der Beleg andere Angaben als die, denen zugestimmt wurde. Das widerspricht Festlegung 4: „Nie ein anderer Wortlaut als der zugestimmte“. Der Fehler bestand schon vorher und war schlimmer (dort ersetzte die aktive Fassung den ganzen Text); der Diff verbessert ihn, behebt ihn aber nicht. · Trigger: Der Verein ändert seine Einstellungen nach einer Erteilung, danach lädt die Familie den Beleg. · Fix (S, im Task): Die Pflichtangaben nicht in den Wortlaut mischen, sondern als eigenen Abschnitt „Pflichtangaben nach Art. 13 (Stand <Erzeugungsdatum>)“ hinter den Wortlaut stellen, mit dem Satz, dass sie sich seit der Zustimmung geändert haben können. Den Stand bei der Erteilung festzuhalten, wäre eigene Arbeit für storage (Migration), Klasse b. · Owner: backend · Class: a — Jede Familie kann den Beleg nach einer Änderung der Vereinsangaben laden und sieht dann Angaben, denen sie nicht zugestimmt hat. · In diff: yes
  - src/app/einwilligung/[token]/beleg/route.ts:91-94 — Problem: Eine Zeile ohne `text_id` bekommt `active.body`, also die **heute aktive** Fassung als „Wortlaut, dem zugestimmt wurde“. `grantConsent` (consent-actions.ts:722) speichert `text_id = null`, wenn bei der Erteilung keine Fassung aktiv war. Das gilt auch für Erteilungen vor 0092. Auch das widerspricht Festlegung 4. Ob es solche Zeilen gibt, ist eine Vermutung; ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select count(*) from public.vbg_consents where status = 'granted' and text_id is null;` · Trigger: eine erteilte Zeile ohne `text_id`. · Fix: Für `status = 'granted'` ohne `text_id` die aktuelle Fassung nicht als zugestimmten Wortlaut ausgeben. Stattdessen der Satz „Welche Fassung zugestimmt wurde, ist nicht gespeichert“ und die aktuelle Fassung ausdrücklich als „heute gültige Fassung“ (oder 503, Entscheidung Lead). Bei offenen Zeilen darf die aktuelle Fassung bleiben. · Owner: backend · Class: a, wenn die Abfrage > 0 liefert, sonst h — Erreichbar nur, wenn es solche Zeilen gibt. · In diff: yes (der Zweig liegt im geänderten Block)
  - src/app/admin/monitoring/actions.ts:14-26 mit src/components/monitoring/MonitoringNav.tsx:153-156 — Problem: `getEnabledMethods` gibt jetzt `null` zurück. Die Leiste ist noch nicht angepasst und setzt `setEnabled(null)`. Das ist derselbe Zustand wie „keine Mannschaft / lädt“, nur bleibt er stehen. Bis frontend-Punkt 1 gebaut ist, steht die Leiste bei einem Lesefehler also auf „Verfahren werden geladen …“ statt einer Aussage (backend-Bericht, Frontend 1). Keine Daten falsch, aber ein Satz-2-Fall auf Zeit. · Fix: Frontend 1–3 im selben Merge nach `entwicklung`; Teil B allein nicht übernehmen. · Owner: Lead (Reihenfolge), frontend · Class: b — Der geplante frontend-Durchgang baut auf diesem Rückgabewert auf und muss vor dem Merge stehen. · In diff: yes
  - src/app/einwilligung/[token]/beleg/route.ts (ganz) und src/app/admin/progress/vbg/text-actions.ts:25-117 — Problem: Für die Route und für die neuen Fehlerwege von `getActiveConsentText` gibt es keinen Test. `grep` über `scripts/` findet `beleg/route` nur in der Leserliste von `test-vbg-leser`. Geprüft ist nur die reine Regel (`beendenderWiderruf`, B1–B12, GB1–GB6). Ungeprüft bleibt alles, was die Datei tatsächlich erreicht: 503 bei Link-, Namens-, Widerrufs-, Fassungs- und Pflichtangaben-Fehler, kein Widerrufslink und kein „noch nicht vollständig“ nach `ende`, `revoked_note`/`revoked_by` nicht in der Datei, die Seite ohne Formular bei `!text.ok`. Ein geprüfter Helfer beweist nicht, dass der Aufrufer ihn richtig verdrahtet (conventions C). · Fix: ein Testteil, der `route.ts` mit der Attrappe aus `test-vbg-consent-aktionen` lädt (`consentTextDocx` abfangen, Text prüfen), je Lesefehler 503 und nie Dateiinhalt. Dazu Gegenproben: `if (linkFehler) return nichtLesbar();` streichen, `!ende &&` streichen, `revoked_note` in `sig`. · Owner: backend · Class: h — Der Code tut es heute (gelesen); der Kontrolle fehlen nur Zähne · In diff: yes
  - src/app/einwilligung/[token]/beleg/route.ts:21-22 — Problem: `nichtLesbar()` schreibt nichts ins Server-Protokoll. Auch `getActiveConsentText` gibt den Schritt (`fehler: "Fassung lesen"` …) zurück, und niemand protokolliert ihn. Bei einem dauerhaften 503 sieht der Betrieb nicht, welcher Schritt scheitert. · Fix: `console.error("Beleg nicht lesbar:", <Schritt>)`, fest, ohne Token und ohne Kennung (wie `nichtLesbar` in `lib/monitoringConfig`). · Owner: backend · Class: h · In diff: yes
  - src/app/admin/progress/vbg/consent-actions.ts:713-722 (outside the list, pre-existing) — Problem: `text_id` wird bei der **letzten** Unterschrift aus der dann aktiven Fassung gesetzt. Wird die Fassung zwischen der ersten und der zweiten Unterschrift gewechselt, nennt der Beleg einen Wortlaut, den die erste Person nicht gesehen hat. Ebenso, wenn die Fassung zwischen Öffnen und Absenden der Seite wechselt. · Owner: backend/storage · Class: h — braucht einen Fassungswechsel mitten in einem Vorgang · In diff: no

Class closed: n/a

**Zur Entscheidung des Leads (bei zwei Widerrufen das FRÜHERE Datum, auch bei eigener widerrufener Zeile).** Dabei ist zu beachten:
1. Es ist kein Einzeiler. Für `status = 'revoked'` liest die Route die Widerrufe heute nicht (route.ts:60). Neu muss sie es tun, und damit wird auch dort ein Lesefehler zum 503: neuer Fehlerweg mit eigenem Test. Die Seite (`getConsentByToken`) liest für widerrufene Zeilen weiter nicht; das ist in Ordnung, der Satz bleibt derselbe.
2. Die **eigene Zeile steht selbst in der Liste**: Sie hat `status revoked` und gehört derselben Person. `widerrufZeit` nimmt `revoked_at ?? created_at`. Fehlt `revoked_at` an der eigenen Zeile, zählt deren `created_at` (die Anforderung des Links) als Widerruf und wird zum frühesten Datum. Damit würde B9 („nicht die Anforderung“) falsch. Die eigene Zeile also aus der Liste nehmen und nur über ihr `revoked_at` werten. Dafür muss `widerrufZeilenLesen` `id` mitlesen; ein Abgleich über Zeitstempel wäre brüchig.
3. Die Nachweiszeile von `revokeByToken` (consent-actions.ts:881-889, `created_at ≈ revoked_at` = eigener Widerruf) ändert das Minimum nicht. Ein Test mit beiden Zeilen gehört trotzdem dazu.
4. Widerrufe, die **vor** der Anforderung der eigenen Zeile liegen, zählen weiter nicht (B6, GB6). Das Minimum geht nur über Widerrufe mit `t ≥ angefordert` plus das eigene `revoked_at`.
5. Ist das eigene Datum unlesbar und gibt es einen lesbaren fremden Widerruf, gilt dessen Datum; sonst bleibt es ohne Datum (U, B9). Ein unlesbarer fremder Widerruf (Infinity) darf ein lesbares eigenes Datum nie verdrängen.
6. Der Satz bleibt `WIDERRUFEN_LINK` für widerrufene Zeilen, wie die Seite (consent-actions.ts:417-418).
7. Tests: „beides“ in beiden Reihenfolgen (Verein zuerst, Familie zuerst). B12 um `status: "revoked"` erweitern; dort ist die Vergleichsregel `nachWiderrufAngefordert` nicht anwendbar, also ein eigenes Raster. GB2 muss weiter rot werden. Eine Gegenprobe „eigene Zeile in der Liste mit `revoked_at = null`“ muss an B9 rot werden.
8. Kommentar in `beendenderWiderruf` und die ARCHITEKTUR-Zeile aus dem backend-Bericht (Zeile 48) mit ändern: Beide sagen „eigene Zeile → ihr `revoked_at`“.

Evidence:
- **Regel `beendenderWiderruf`** (vbgConsent.ts:442-466) gegen die Seite (`getConsentByToken`, consent-actions.ts:417-440) Zustand für Zustand:
  - offen bzw. zweite Person fehlt, ohne Widerruf: `null`, „noch nicht vollständig“ plus Link; die Seite zeigt das Formular. Kein Widerspruch.
  - Familie widerruft (`revokeByToken` setzt die eigene Zeile auf `revoked` mit `revoked_at`): eigenes Datum, `WIDERRUFEN_LINK`. Gleicher Satz wie die Seite.
  - Verein widerruft (`revokeConsent` legt nur eine neue Zeile an, consent-actions.ts:339-346): erteilte Zeile mit Datum des Vereins, `WIDERRUFEN_ERTEILT`. Die Seite zeigt denselben Satz und den Beleg-Knopf.
  - beides: eigene Zeile gewinnt, siehe oben.
  - alt nach neuer Erteilung: A Februar, B `null`.
  - neu: `null`.
  - Abweichung nur bei einem abgelaufenen offenen Link mit späterem Widerruf: Die Seite sagt „abgelaufen“, der Beleg „widerrufen“. Beides ist wahr, kein Widerspruch.
  - „tot“ hat dieselbe Grenze wie die Seite: `max t ≥ a` ⇔ es gibt ein `t ≥ a`; unlesbare Anforderung und Infinity-Widerruf gehen in dieselbe Richtung. B12 prüft das: 2 Stände × 6 Zeiten × 6 Listen = 72 Fälle (nachgerechnet).
- **Route**: Token unter 20 Zeichen → 404 vor jedem Lesen. Unbekannter Token → 404, Lesefehler → 503 mit festem Satz und `no-store`, ohne Kennung oder Meldung. Nach `ende` kein Widerrufslink (`!ende &&`, Zeile 99) und kein „noch nicht vollständig“. `revoked_note`/`revoked_by` kommen nicht in `sig`, obwohl `select("*")` sie liest. Das Datum steht in Berliner Zeit. Ein Gesundheitswert steht nicht in der Datei (Name, Unterschriften, Datum).
- **getActiveConsentText**: zwei Aufrufer (`page.tsx:19`, `route.ts:73`; grep). Jeder Fehler gibt `{ ok: false }` zurück, nie den Entwurf. Gibt es keine aktive Zeile, kommt wie bisher der Entwurf; ein eindeutiger Index auf `is_active` steht in 0092:28. Die Seite prüft zuerst `info`; nur auf dem Formularweg zeigt `!text.ok` den Satz statt des Formulars, sonst ist alles unverändert. Die Funktion bleibt ein öffentlicher Endpunkt (vorbestehend, backend-Zweitbefund).
- **Umzug von `widerrufeLesen`**: Abfrage, Riegel, Fehlercodes und `juengsterWiderruf` sind Zeichen für Zeichen gleich. `widerrufeServer.ts` hat kein `"use server"`. Die drei Aufrufer (consent-actions.ts:241, 434, 622) sind unverändert. Die Gegenproben M45 und M56 sind umgezogen, nicht gestrichen (WIDERRUF_GEGENPROBEN, mit echter Aktionsdatei), und `test-vbg-leser` kennt die neue Datei.
- **getEnabledMethods**: Ohne Anmeldung `KEINE_VERFAHREN` ohne Abfrage wie vorher (EM3). Ohne Mannschaft keine Abfrage. `null` nur, wenn Schalter oder GPS-Schalter nicht lesbar sind, nicht wegen `acwr_model` (M14 mit Gegenprobe). Eine Runde mit `select("*")`; auf `monitoring_config` gibt es keine Spaltenrechte, die das brechen könnten (grep `grant select (` in den Migrationen: keine Treffer). Den Namen aus derselben Zeile prüft M18.
- **hrvRueckschau** gegen `hrvFlag` (validierung/page.tsx:151-168) Zeile für Zeile: gleicher Filter `< ereignis`, Fenster `HRV_BASELINE_DAYS = 28` (hrv.ts:47) über das Kalendermodul statt `Date`, gleiche Schwelle `mean − 0,5·max(sd, 0,1)`. Neu sind nur `nodata` ohne Messung im Rückblick und `unbekannt` bei `null`. Die Charakterisierung über 3 000 Verläufe (test-validierung-hrv C1/C2) vergleicht mit einer wörtlichen Kopie der alten Regel. Statistik: Der Zähler bleibt gleich, der Nenner wird kleiner oder bleibt gleich; „mindestens ein Marker x/y“ ändert sich mit (im Plan genannt). R3 ist weiter verletzt (B-15, offen, unverändert). Die Seite benutzt die Funktion noch nicht (frontend).
- **Zusammenführung**: `git diff b57e728 bcc34e4 --stat` ergibt genau die Statistik von 4f3d128 (16 Dateien, 808+/135−), `git diff 4f3d128 bcc34e4 --stat` genau die von b57e728 (20 Dateien, 831+/152−). Beide Seiten kamen also vollständig an. In actions.ts und consent-actions.ts stehen beide Importe (`pruefe…Zugang` und `ladeAktiveVerfahren` bzw. `widerrufeLesen`), `darfAthlet` ist dort nicht mehr.
- Läufe: `node scripts/check.mjs vbg` → GRUEN, tsc und 6 Testskripte (13,4 s). `lesefehler` → GRUEN, 2 Skripte (4,2 s). `validierung` → GRUEN, 1 Skript (2,3 s).
- `git status --short --untracked-files=all` → leer. Keine Mutation, keine Datei im Repo.
- backend-Bericht B hat `Blocked tool calls`; seine Zweitbefunde (öffentlicher Endpunkt, eigene Zeile April) sind hier aufgenommen.

Not checked: volle `check.mjs`, `next build`, die Datenbank (laut Brief nicht erlaubt); die Anzeige (MonitoringNav, Validierungsseite, Mannschaftsseite), sie kommt später; wie die Word-Datei aussieht (device, Plan-Schritt 3); Ladezeit (`zaehle.mjs`): die Route liest für nicht widerrufene Zeilen eine Abfrage mehr, nacheinander.

Blocked tool calls: none

## Critical review — ath-8hvr Teil C (Anzeige, mit ath-50zw, ath-jplk)
Reviewing: diff at 9183262, depth light, round 1
Verdict: concerns (kein Klasse-a-Befund; 4 h)

Findings:
  - src/components/start/ErfassenKopf.tsx:54-62 — Problem: Der neue Satz `VERFAHREN_NICHT_LESBAR` erscheint für **jede** Rolle. `BereichReiter` gibt für alle außer dem Athletiktrainer und ohne Mannschaft `null` zurück (BereichReiter.tsx:38-40). Für den Trainer ergibt das zweierlei:
    (1) Auf den Erfassen-Seiten unter `/admin/monitoring` (einstellungen, entry, cmj/entry, submax/entry, import) blendet sich `MonitoringNav` nur beim AT aus (MonitoringNav.tsx: `role === "athletic_trainer" && istErfassenPfad`). Beim Trainer steht derselbe Satz deshalb **zweimal**: in der Leiste und unter dem Kopf.
    (2) Auf den übrigen Aufrufern (admin/live, progress/diagnostics, hub/…/erfassen) steht ein Satz über Reiter, die der Trainer gar nicht sieht.
    Die Vorgabe „ein Satz“ ist damit nicht eingehalten. · Trigger: Trainer, `monitoring_config` nicht lesbar. · Fix: Den Satz nur zeigen, wenn die Reiter selbst stehen (`rolle === "athletic_trainer" && teamId`), sonst `reiter` allein zurückgeben. · Owner: frontend · Class: h — Wortlaut und Anzeige, nichts Falsches, kein Recht berührt · In diff: yes
  - src/components/monitoring/MonitoringNav.tsx:150-171 — Problem: Beim Wechsel der Mannschaft wird nur `loadFailed` zurückgesetzt, `enabled` nicht. Bis die neue Antwort da ist, zeigt die Leiste den Stand der **vorigen** Mannschaft: deren „aus“-Marken, deren sichtbare Reiter und gegebenenfalls „Für diese Mannschaft ist kein Opt-in-Verfahren aktiv“. Das ist ein „aus“ ohne gelesenen Stand für die neue Mannschaft. Späte Antworten der alten Anfrage verwirft `active` richtig. Der Fehler bestand schon vorher, liegt aber im geänderten Effekt. Daneben: Fällt `team` weg, bleibt `loadFailed` stehen, und `visible` zeigt dann ohne Mannschaft alle Opt-in-Reiter (ein Satz dazu kommt nicht, er hängt an `team &&`). · Trigger: Mannschaft über `?team=` wechseln, oder die Mannschaft aus der Adresse nehmen. · Fix: Am Anfang des Effekts `setEnabled(null)` zusammen mit `setLoadFailed(false)`, und zwar für beide Zweige. · Owner: frontend · Class: h — kurzzeitig falsche Marke im Browser, keine Daten, die Seiten prüfen selbst · In diff: yes
  - src/app/hub/mannschaft/[teamId]/page.tsx:231 — Problem: `…verfahren !== null}acwrModellLesbar=…`: Zwischen zwei Props fehlt das Leerzeichen. tsc nimmt es an, lesbar ist es nicht. · Fix: Leerzeichen einfügen. · Owner: frontend · Class: h · In diff: yes
  - scripts/ladezeit/budget.json:301 (Mannschaftsseite 29 → 28) — Problem: Diese Zahl ist gemessen; die Ratsche verlangt Gleichheit in beide Richtungen (test-ladezeit.mjs:252-263), und `check.mjs ladezeit` ist grün. Begründet ist sie aber nirgends. Der Diff ändert an der Seite keine Abfrage, nur Kommentar und Prop. Die eine Abfrage weniger kommt aus Teil B: `getEnabledMethods` liest jetzt eine Zeile mit `select("*")` statt zwei Abfragen. Commit-Nachricht und frontend-Bericht nennen nur die Zahl. Die Validierung (3 → 2 ohne Riegel) ist begründet: Die HRV-Abfrage läuft jetzt über `selectInBetween`. · Fix: Die Ursache im Bericht bzw. bei `docs/aenderungen.md` nennen („getEnabledMethods eine Abfrage, Teil B“). · Owner: Lead/docs · Class: h · In diff: yes

Class closed: n/a

Evidence:
- **MonitoringNav**: Die Zustände habe ich am Code durchgegangen.
  - lädt: `enabled = null`, `loadFailed = false`, „Verfahren werden geladen …“.
  - nicht lesbar: `null` oder ein Wurf führen auf denselben Weg `nichtLesbar` (`enabled = null`, `loadFailed = true`). Alle Opt-in-Reiter stehen, `inactive` braucht `enabled` und zeigt deshalb kein „aus“, der Satz hat `role="status"`.
  - gelesen: wie vorher.
  - Mannschaft gewechselt: siehe Befund 2.
  - Trainer bei Lesefehler: Er sieht Wellness, HRV, CMJ, Submax, Catapult und Team-Wochen. Dieselben Reiter sieht er heute, sobald das Verfahren an ist. `atOnly`-Reiter bleiben hinter `canConfigure`, und alle Zielseiten prüfen selbst mit `requireManagerReadNonAdmin` (hrv, wellness, cmj, submax, team-wochen, tracker/wochen, layout; grep). Keine Seite wird erreichbar, die der Trainer nicht ohnehin per Adresse und bei eingeschaltetem Verfahren per Reiter erreicht.
- **Validierung**:
  - HRV über `selectInBetween` bis `heuteTag`, geblättert nach `(player_id, entry_date)`. Der Schlüssel ist eindeutig (`unique (player_id, entry_date)`, 0061:22), also verliert oder verdoppelt das Blättern keine Zeile. Ein Wurf wird zu `null`, dann `hrvNichtLesbar` und „unbekannt“.
  - Bei unlesbarer HRV: `sens` nimmt „unbekannt“ heraus, also HRV-Nenner 0 und auf der Karte „–“ / „nicht geladen“. `anyData` zählt nur Zeilen mit Wellness- oder ACWR-Daten, der Satz heißt „(ohne HRV)“ bzw. „(ohne HRV und ACWR)“. Ein Nenner 0 ergibt „–“, nie „0/0“.
  - Die obere Grenze „bis heute“ ändert nichts, denn `hrvRueckschau` filtert `< ereignis`. Wenn alles lesbar ist und jeder Ausfall mindestens eine Messung im Rückblick hat, bleiben die Zahlen gleich. Abweichen können sie nur durch `nodata` ohne Messung (gewollt) und bei Mannschaften mit mehr als 1 000 HRV-Zeilen, die bisher abgeschnitten wurden (im Plan genannt). Die Regel selbst ist in Teil B charakterisiert (3 000 Verläufe).
  - Vorbestehend, schon von backend genannt: Ein Wellness-Lesefehler reißt die Seite weiter mit.
- **ErfassenKopf und Mannschaftsseite**: Die Mannschaftsseite zeigt eine Karte (`CockpitNichtGeladen`, `verfahrenLesbar` = beide Quellen lesbar) mit einem Satz aus `lib/monitoringConfig`. `ErfassenKopf` kommt dort nicht vor (grep: nur die Unterseite `erfassen`). Zu `ErfassenKopf` siehe Befund 1.
- **KopfZeile**: drei Aufrufer, trainer/page.tsx:79, physio/page.tsx:129 und hub/mannschaft/[teamId]/page.tsx:170. Ab `lg` überschreibt `lg:grid-cols-[1.25fr_1fr]` die neue Vorgabe; der breite Aufbau bleibt gleich. Die innere Spalte `grid-cols-1` füllt wie vorher die `auto`-Spur, die sich bei freiem Platz ohnehin dehnt. Sie verhindert nur noch, dass unbrechbarer Inhalt sie breiter macht. Gemessen hat frontend nur die Mannschaftsseite. Trainer- und Physio-Start bei 393 px gehören in den device-Durchgang (`scrollWidth <= clientWidth`, wie frontend vorschlägt).
- **budget.json**: Die Ratsche ist eine Gleichheitsprüfung, `check.mjs ladezeit` ist grün, also sind 2 und 28 die gemessenen Werte. Begründung siehe Befund 4. Die Summen sinken um je 1 (746, 307), passend zu den beiden Seiten.
- Läufe: `node scripts/check.mjs lesefehler` → GRUEN, tsc und 2 Skripte (7,0 s). `node scripts/check.mjs ladezeit` → GRUEN, tsc und 1 Skript (15,3 s). `node scripts/ladezeit/zaehle.mjs` direkt gibt nichts aus (Bibliothek, die Zahlen liefert `test-ladezeit`).
- Der frontend-Bericht hat `Blocked tool calls`.
- Worktree unberührt; keine Datei im Repo geschrieben.

Not checked: Aussehen (device); volle `check.mjs`, `next build`; die App und die Datenbank (laut Brief nicht erlaubt).

Blocked tool calls: none

## Device check — ath-8hvr
Checking: 9183262 (HEAD checked before start), round 1, lanes web on headless browser tab (macOS host, dev server port 3122)
Verdict: mismatch

Steps:
  - web 1. athletic_trainer, team page at 393×852 → expected no sideways scroll, no "nicht geladen", Offen card readable · saw innerWidth 393, scrollWidth 393 = clientWidth 393, no "nicht geladen", Offen card "Tageswerte 0/16" readable · match · tree in this report, step 1 (screenshot device-web-1a-393.png, scratch only; ax tree not saved as a file)
  - web 1. same page at 768×1024 → saw scrollWidth 768 = clientWidth 768, no "nicht geladen" · match · (device-web-1a-768.png, scratch only)
  - web 1. same page at 1180×820 → saw scrollWidth 1170 = clientWidth 1170 (scrollbar gutter, no overflow), Offen and Übergaben cards readable, texts in "Braucht Aufmerksamkeit" intact · match · (device-web-1a-1180.png, scratch only)
  - web 2. trainer, /trainer at 393×852 → saw scrollWidth 393 = clientWidth 393, no "nicht geladen" · match · (device-web-2-trainer-393.png, scratch only)
  - web 2. trainer, /trainer at 1180×820 → saw scrollWidth 1180 = clientWidth 1180, "Verfügbar" card left, "Spiele" and "Entwicklung" side by side on the right · match · (device-web-2-trainer-1180.png, scratch only)
  - web 2. physio, /physio at 1180×820 → saw scrollWidth 1180 = clientWidth 1180, "Termine" and "Meine Übergaben" side by side · match · (device-web-2-physio-1180.png, scratch only)
  - web 2. physio, /physio at 393×852 → saw scrollWidth 393 = clientWidth 393, no "nicht geladen" · match · (device-web-2-physio-393.png, scratch only)
  - web 3. athletic_trainer, Monitoring Überblick at 1180×820 → saw tabs Überblick, Belastung, Readiness, Setup, Gesamt, Team-Wochen; no "nicht lesbar"; scroll 1170 = client 1170 · match · (device-web-3-monitor-overview-1180.png, scratch only)
  - web 3. athletic_trainer, Wellness (Readiness/wellness page) at 1180×820 → saw "Wellness-Monitoring", "Heute erfasst 0 / 16", no "nicht lesbar", no overflow · match · (device-web-3-wellness-1180.png, scratch only)
  - web 3. athletic_trainer, Erfassen (input area) at 1180×820 → saw "Tageswerte 0/16" tabs, athlete list with Anton Frei selected, scale 1–10 input, no "nicht lesbar", no overflow · match · (device-web-3-erfassen-1180.png, scratch only)
  - web 3. trainer, Überblick at 393×852 → saw no "nicht lesbar", no "nicht geladen", scroll 393 = client 393 · match · (device-web-3-trainer-uebersicht-393.png, scratch only)
  - web 3. trainer, Wellness at 393×852 → saw no "nicht lesbar", no overflow · match · (device-web-3-trainer-wellness-393.png, scratch only)
  - web 3. trainer, ACWR at 393×852 → saw scrollWidth 412 against clientWidth 393: the action row "CSV-Export · Datenpunkte · Tageswerte erfassen" reaches 412 px, the "Tageswerte erfassen" button is cut off at the right edge in the picture; no "nicht lesbar" · mismatch · (device-web-3-trainer-acwr-393.png, scratch only)
  - web 3. trainer, Einstellungen at 393×852 → saw no "nicht lesbar", scroll 393 = client 393 · match · (no separate picture)
  - web 3. trainer, Team-Wochen at 393×852 → saw no "nicht lesbar", scroll 393 = client 393 · match · (device-web-3-trainer-team-wochen-393.png, scratch only)
  - web 4. athletic_trainer, /admin/monitoring/validierung, team U17, at 1180×820 → saw Ausfälle 3 (im Zeitraum), Wellness 3/3, HRV 2/2, ACWR 0/3; line "Mindestens ein Marker vorab auffällig: 3/3 Ausfällen."; rows: Bela Vogel 25.12. (Infekt) WELL ●, HRV "–" (keine Daten), ACWR ○; Max Scholz 25.12. WELL ●, HRV ●, ACWR ○; Bruno Mayer 11.12. WELL ●, HRV ●, ACWR ○. No "0/0" anywhere; no sideways scroll (1170 = 1170) · match · (device-web-4-validierung-1180.png, scratch only)
  - web 4. same page at 393×852 → saw the same four cards, same line, same three rows (Datum and Art on one line), HRV denominator 2/2 without Bela Vogel; no "0/0"; no sideways scroll (393 = 393) · match · (device-web-4-validierung-393.png, scratch only)
  - web 5. public receipt, signed out, 393×852, key jost → the page is the consent receipt "Einwilligung zur Datenweitergabe an die VBG"; "Erfasste Unterschriften: Jost Böhm (Spieler:in selbst), erfasst am 2.10.2026, 12:00:00"; "Beleg … Erzeugt am 30.12.2026"; no revocation entry (only the standard Widerruf text and the revocation link offer that a valid consent carries) · match · (receipt read in the page, not saved as a file)
  - web 5. public receipt, signed out, 393×852, key til_alt → "Widerrufen am 1.12.2026." and "Die Einwilligung wurde widerrufen."; signature line "erfasst am 17.11.2026"; no "noch nicht vollständig"; no link line · match · (receipt read in the page)
  - web 5. public receipt, signed out, 393×852, key noah_erteilt → "Widerrufen am 1.12.2026." and "Diese Einwilligung wurde widerrufen."; signature line "erfasst am 2.10.2026"; no reason given, no name of who revoked; no "noch nicht vollständig"; no link line · match · (receipt read in the page)

Pending lanes: none
Blocked tool calls: none refused. Notes on how the steps ran:
  - One tab was used for all accounts; at the start it still held a physio session, signed out through the app's "Abmelden" before the athletic trainer sign-in. No fresh browser profile per account was possible with the tools; each account was signed out through the app before the next one.
  - Opening a receipt with /beleg navigates to a .docx attachment and the navigation fails (ERR_FAILED). I did not open the key pages themselves; I read each receipt's document text inside the signed-out page (fetch of the same address, text read from word/document.xml) and kept only the state lines. Nothing was written to disk and no token is in this report.
  - No separate accessibility-tree files were saved: the trees were read in-session and only the lines the steps check are cited here; the screenshots are in scratch.
  - Dev server on port 3122 stopped (background task stopped), tab closed. No project file was touched.
  - Tracker suggestion for the lead: step 3 trainer ACWR at 393×852 overflows by 19 px (action row); the owner is frontend (the monitoring ACWR page).

## Backend report — ath-8hvr (Folgeauftrag C, mit Nachtrag 6–10)

Did:
1. **Teil C strenger** (`scripts/test-zugang-grund.mjs`, `pruefeQuelle`). Zwei neue Prüfungen:
   - „C: nach !x.ok endet die Bedingung, sofort return/throw“. Nach `if (!x.ok` muss `)` stehen, danach `return`/`throw`. In der Block-Form muss das die erste Anweisung im Block sein; davor ist nur `if (x.lesefehler) throw …;` erlaubt (report-actions).
   - „C: vor der Prüfung kein Lesen oder Schreiben der Datenbank (Ausnahme setTageswert)“. Im Rumpf ab der letzten Funktionsdeklaration bis zum Aufruf darf kein `.from(`/`.rpc(`/`.insert(`/`.upsert(`/`.update(`/`.delete(` stehen. Einzige Ausnahme ist `rpe-actions.ts#setTageswert`. Wird die Ausnahme nicht mehr gebraucht, wird die Prüfung rot.
   - Neue Gegenproben: Q6 (cmj `&& zugang.lesefehler`), Q7 (`if (!zugang.ok) console.error`), Q8 (tageswerte `setzeEinheitFuerAlle`, Prüfung hinter das update geschoben) und Q9 (Ausnahme veraltet). `QUELLE_PROBEN` kann jetzt mehrere Ersetzungen je Probe.
2. **Kommentare** auf `scripts/test-zugang-grund.mjs` umgestellt: `teamZugang.ts` verweist auf Teil A, `teamZugangServer.ts` auf Teil C (Form jetzt mit return/throw und „vor jedem Lesen“).
3. **`teamAbsage` und `ZugangsErgebnis` entfernt** (`teamZugang.ts`). Laut grep in src und scripts gab es keine Aufrufer. Der Block in `test-team-zugang.mjs` ist gestrichen. Dass die Absage nicht verrät, ob die Mannschaft existiert, prüft schon test-zugang-grund Teil B („Team fremd“, „Athlet unbekannt“).
4. **`rpe-actions.setTageswert`**: Ein Lesefehler der Zeile gibt jetzt `ZUGANG_LESEFEHLER` zurück statt „Eintrag nicht gefunden.“; danach wird nichts mehr abgefragt. Test: test-zugang-grund Teil E prüft die echte Aktion gegen die Attrappe. Fälle: Fehler → Lesefehler-Satz, nur `daily_loads` abgefragt; keine Zeile → „Eintrag nicht gefunden.“; fremder Athlet → Nein-Satz. Gegenprobe E1 nimmt die neue Zeile heraus.
5. und 6. **`beendenderWiderruf`** (`lib/vbgConsent.ts`): Es zählt das Minimum aus dem eigenen `revoked_at` (unlesbar → Infinity) und jedem fremden Widerruf ab der Anforderung.
   - Die eigene Zeile wird über die `id` aus der Liste genommen, nur wenn `link.id` gesetzt ist (sonst gilt `undefined === undefined`).
   - Ein unlesbarer fremder Widerruf verdrängt nie ein lesbares Datum. Der Satz bleibt `WIDERRUFEN_LINK`.
   - Kopfkommentar angepasst. `widerrufZeilenLesen` liest jetzt `id` mit (Typ `WiderrufZeile`).
   - Die Route liest die Widerrufe jetzt immer, auch bei widerrufener Zeile. Ein Lesefehler gibt dort 503.
7. **Pflichtangaben**: nicht mehr im Wortlaut, sondern als eigener Abschnitt dahinter: „## Pflichtangaben nach Art. 13 DSGVO (Stand TT.MM.JJJJ)“ plus „Diese Angaben sind von heute. Sie können sich seit der Zustimmung geändert haben.“
8. **Ohne `text_id`, erteilt oder nach der Erteilung widerrufen** (`status === "granted" || granted_at != null`): Der Beleg schreibt „**Welche Fassung zugestimmt wurde, ist nicht gespeichert.**“, darunter „## Heute gültige Fassung (Stand …)“ und die Pflichtangaben getrennt; Fassung „nicht gespeichert“. Offene Zeilen bleiben wie bisher. Dafür liefert `getActiveConsentText` zusätzlich `wortlaut` (die Fassung ohne Pflichtangaben).
9. **Neues Testskript `scripts/test-vbg-beleg.mjs`**: Die echte Route läuft mit dem echten `getActiveConsentText` gegen eine Attrappe; abgefangen wird nur `consentTextDocx`. Geprüft:
   - 503 je Lesefehler (10 Schritte, Widerrufe auch als Wurf);
   - Verein, Familie und beide Reihenfolgen; „Widerrufen.“ ohne Datum;
   - kein Link und kein „noch nicht vollständig“ nach dem Ende;
   - `revoked_note`/`revoked_by` nicht in der Datei;
   - Punkte 7 und 8, offene Zeilen.
   10 Gegenproben G1–G10.
10. **Protokoll**: `nichtLesbar(schritt)` schreibt `console.error("Beleg nicht lesbar:", <Wort>)`. Mögliche Wörter: Link, Name, Widerrufe, Wortlaut, sowie die festen Schritte aus `getActiveConsentText` („Fassung lesen“, „Link lesen“, „Mannschaft lesen“, „Verein lesen“, „Einstellungen lesen“). Kein Token, keine Kennung, keine DB-Meldung (geprüft, Gegenprobe G8).

Why: Die Formprüfung liess beide Fassungen aus der Review grün; jetzt wird jede an ihrer benannten Prüfung rot. Der Beleg darf nie einen Wortlaut oder Angaben als zugestimmt ausgeben, die nicht gespeichert sind (Festlegung 4). Ein Widerruf, der die Einwilligung früher beendet hat, bestimmt das Datum, auch wenn der tote Link danach noch einmal widerrufen wurde.

Evidence:
- `npx tsc --noEmit` → ohne Ausgabe.
- `node scripts/check.mjs zugang` → GRUEN, tsc und 6 Testskripte (14.2 s). test-zugang-grund einzeln mit ZEIGE=1: „OK – 1557 Pruefungen gruen (18 Gegenproben rot wie erwartet)“. Q6/Q7 sind rot an „…sofort return/throw“, Q8/Q9 an „…kein Lesen oder Schreiben der Datenbank…“, E1 an „E: setTageswert, Zeile fehler → …“.
- `node scripts/check.mjs vbg` → GRUEN, tsc und 7 Testskripte (18.3 s).
  - test-vbg-consent: 162 OK. Rot wie erwartet: GB7 (Stand davor, eigene Zeile allein) an E1/E4, GB8 (eigene Zeile nicht aus der Liste) an B9L, GB9 (ohne id-Schutz) an B4/B7/T/U, GB10 (unlesbar fremd verdrängt) an E5, GB11 an E4, GB2 (neuer Anker) an B3, GB6 an B6/E3. Neu ist B12R: Raster für die eigene widerrufene Zeile, 144 Fälle mit ausgeschriebener Erwartung.
  - test-vbg-consent-aktionen: 575 OK. Die Erwartung zum Spaltentext ist auf „id, status, revoked_at, created_at“ nachgezogen (3 Stellen), weil die Attrappe die Abfrage am Spaltentext erkennt.
  - test-vbg-beleg: „echter Stand grün, 10 Gegenproben rot wie erwartet“.
- `node scripts/check.mjs tageswert` → GRUEN, 1 Skript.
- Zusätzlich gelaufen, weil sie die geänderten Dateien lesen, alle GRUEN: `ladezeit`, `lesefehler` (2), `kopierwege`, `actionguard`, `belege`, `schreib` (3), `konto`.
- Nicht gelaufen: volle `check.mjs`, `next build`, Device (Aussehen der Word-Datei), Datenbank.

Questions raised:
- Die Review schlug als Gegenprobe vor, nur `!ende &&` zu streichen. Das ist eine gleichwertige Mutante: Der Link steht ohnehin nur im Zweig ohne Ende, die Datei ändert sich also nicht. G2 nimmt stattdessen den `else`-Zweig weg und wird rot. `!ende &&` bleibt als zweite Sicherung stehen.
- Abgrenzung „erteilt“ ohne `text_id`: Ich nehme `status = 'granted'` oder `granted_at` gesetzt. Eine offene Zeile, die halb unterschrieben und dann widerrufen wurde, zeigt die heutige Fassung wie bisher. Bitte bestätigen oder anders festlegen.
- Ein Wurf (keine Fehlerantwort) beim Lesen von Link, Name, Fassung oder Wortlaut wird in der Route nicht gefangen: Next antwortet dann 500, ohne Datei und ohne festes Protokollwort. Vorschlag: Befund h.
- ARCHITEKTUR.md (docs-Durchgang):
  - Es fehlt eine Zeile „Welcher Widerruf hat diesen Link beendet (Beleg)?“ → `lib/vbgConsent.beendenderWiderruf`: frühester beendender Widerruf, eigene Zeile über id und revoked_at, fremde ab Anforderung; Lesen über `lib/vbg/widerrufeServer.widerrufZeilenLesen`; Test `test-vbg-consent` B/E, Route `test-vbg-beleg`.
  - Die Plan-Zeile (Zeile 32) nennt `teamAbsageFuer` als Lader-Funktion. In `src` gibt es sie nicht mehr; bitte dort auf `pruefeTeamZugang` umstellen.
  - Die Zeile, die mein Bericht B vorgeschlagen hatte („eigene Zeile → ihr revoked_at“), ist überholt.
- Nicht gebaut (laut Nachtrag Befunde): den Stand der Pflichtangaben speichern (Migration, storage) und den Fassungswechsel zwischen zwei Unterschriften.
- Zählabfrage aus der Review, ob Punkt 8 erreichbar ist (Vermutung, ich kann sie nicht prüfen): `select count(*) from public.vbg_consents where status = 'granted' and text_id is null;`

Blockers: none

Blocked tool calls: none

Geänderte Dateien: scripts/test-team-zugang.mjs, scripts/test-vbg-consent-aktionen.mjs, scripts/test-vbg-consent.mjs, scripts/test-zugang-grund.mjs, scripts/test-vbg-beleg.mjs (neu), src/app/admin/monitoring/rpe-actions.ts, src/app/admin/progress/vbg/text-actions.ts, src/app/einwilligung/[token]/beleg/route.ts, src/lib/auth/teamZugang.ts, src/lib/auth/teamZugangServer.ts, src/lib/vbg/widerrufeServer.ts, src/lib/vbgConsent.ts. Nicht im Repo: eine Hilfsdatei im Scratchpad (route-mitte.ts).

## Frontend report — ath-8hvr, Folgeauftrag (Review 1c, Befunde 1–3)

Did:
- **Befund 2, MonitoringNav** (`src/components/monitoring/MonitoringNav.tsx`, Effekt): Am Anfang stehen jetzt `setEnabled(null)` und `setLoadFailed(false)` für beide Zweige; der `else`-Zweig ist weg. Beim Wechsel der Mannschaft zeigt die Leiste bis zur Antwort nicht mehr das „aus“ der vorigen. Fällt `team` weg, bleibt `loadFailed` nicht stehen.
- **Befund 3** (`src/app/hub/mannschaft/[teamId]/page.tsx:231`): Leerzeichen zwischen `verfahren !== null}` und `acwrModellLesbar=`.
- **Befund 1, ErfassenKopf** (`src/components/start/ErfassenKopf.tsx`): Der Code ist nicht geändert, nur ein Kommentar ergänzt. Die Prüfung steht schon in Zeile 19: `if (rolle !== "athletic_trainer" || !teamId) return null;`. Sie kommt vor `getEnabledMethods` und vor dem Satz. Der Satz erscheint also nur beim Athletiktrainer mit Mannschaft, genau dort, wo `BereichReiter` die Reiter auch zeigt (`BereichReiter.tsx:38-40`: gleiche Bedingung). Trainer und Admin sehen von `ErfassenKopf` nichts, auch keinen zweiten Satz neben `MonitoringNav`. Beim Athletiktrainer blendet sich `MonitoringNav` auf Erfassen-Pfaden aus (`istErfassenPfad`), also steht der Satz dort einmal. Gelesen am Code, nicht im Browser geprüft (kein Server, wie im Brief).

Why: Befund 1 beschreibt einen Fall (Satz für jede Rolle), den die Zeile 19 schon ausschließt. Ich habe keinen zweiten, gleichlautenden Schutz um den Satz gebaut, damit es keine zweite Bedingung für dieselbe Frage gibt (Satz 1). Der Kommentar hält fest, warum die Bedingung genügt. Wenn critical das anders sieht (etwa ein Aufrufer mit anderer Rolle), bitte mit dem Aufrufer benennen.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe (grün).
- `node scripts/check.mjs lesefehler` → GRUEN – tsc und 2 Testskripte (9.4 s).
- `node scripts/check.mjs design` → GRUEN – tsc und 2 Testskripte (7.6 s).
- Nicht gelaufen: `ladezeit`, volle `check.mjs`, `next build`, Browser (kein Server). Der Effekt ist nur gelesen, nicht gesehen: das Zurücksetzen bei Mannschaftswechsel und beim Wegfall von `team` ist am Code nachvollzogen, nicht gemessen. Nicht committet.

Questions raised: none

Blockers: none

Blocked tool calls: none

## Critical review — ath-8hvr (mit ath-zwpc, ath-x0i9, ath-50zw, ath-jplk)
Reviewing: diff 9183262..cd4ddf0, depth standard, Beleg deep, round 2
Verdict: pass (kein Klasse-a-Befund; offene Achsen nur h)

Findings:
  - Rücknahme, 1c Befund 1 (ErfassenKopf): **frontend hat recht.** `ErfassenKopf.tsx:19` gibt mit `if (rolle !== "athletic_trainer" || !teamId) return null;` schon vor `getEnabledMethods` und vor dem Satz zurück. Der Satz erscheint also nur beim Athletiktrainer mit Mannschaft. Dort blendet sich `MonitoringNav` auf Erfassen-Pfaden aus, der Satz steht einmal. Ich hatte die Bedingung aus `BereichReiter` abgeleitet und Zeile 19 nicht gelesen. Kein Befund.
  - src/app/einwilligung/[token]/beleg/route.ts:93-98 — Problem: Sind die Pflichtangaben **heute** unvollständig (`active.pflichtangaben === null`), enthält der Beleg weder sie noch einen Satz dazu. Ein erteilter Beleg steht dann still ohne Art.-13-Angaben da. · Fix: In diesem Fall ein Satz statt des Abschnitts („Die Pflichtangaben des Vereins sind derzeit unvollständig.“). · Owner: backend · Class: h — selten (die Einwilligung setzte vollständige Angaben voraus); gezeigt wird nichts Falsches, nur weniger · In diff: yes
  - src/app/einwilligung/[token]/beleg/route.ts:120-122 (offene Zeile) — Problem: Für `pending` gilt weiter `active.body`, also heutige Fassung mit eingemischten Pflichtangaben ohne „Stand“. Auch ein halb unterschriebener Link bekommt die heutige Fassung, obwohl die erste Person womöglich eine frühere sah. `text_id` wird erst bei der letzten Unterschrift gesetzt; das stand in 1b schon als h. · Owner: backend/storage · Class: h — nichts ist erteilt; vorbestehend · In diff: no (Zweig unverändert)
  - scripts/zugang (Kontrolle `test-zugang-grund` Teil C), offene Achsen: (1) eine Prüfung, die **bedingt** läuft (`if (opts.x) { const zugang = …; if (!zugang.ok) return … }`), besteht Form, `sofort` und `vorher`; (2) ein Helfer, der vor der Prüfung selbst liest (im Testkopf als „Grenze“ benannt). · Owner: backend · Class: h — heute steht keine der 22 Stellen so (Runde 1 von Hand gelesen) · In diff: yes
  - Aus 1c Befund 4 offen: Die Ursache für 28 statt 29 Abfragen der Mannschaftsseite (`getEnabledMethods`, eine Abfrage statt zwei, Teil B) steht weiter in keinem Bericht. · Owner: Lead/docs (`docs/aenderungen.md`) · Class: h · In diff: no
  - Aus Runde 1 weiter offen, Ledger: `ARCHITEKTUR.md:30/32` (docs-Durchgang, nicht in diesem Diff); rohe Datenbankmeldungen an den Browser in einigen der 22 Aktionen (vorbestehend). · Class: h · In diff: no

Class closed:
- **Zugangskontrolle Teil C:** Form, sofortiges `return`/`throw` und „vor jedem Datenbankzugriff“ sind geschlossen; Q6, Q7 und Q8 sind genau meine zwei Fassungen aus Runde 1 plus Varianten, und die veraltete Ausnahme fängt Q9. Offen bleiben die Achsen „bedingte Ausführung“ und „lesender Helfer“ (h, oben).
- **Beleg-Route:** geschlossen für Lesefehler je Schritt (Fehlerantwort; bei den Widerrufen auch Wurf), Protokoll ohne Kennung, kein Link und kein „noch nicht vollständig“ nach dem Ende, Notiz und Urheber draußen, eigene Zeile per `id`, ohne `text_id`. Die Gegenproben G1–G10 (`test-vbg-beleg`) treffen je eine dieser Achsen. Offen und benannt: Ein Wurf im Link- oder Namensschritt ergibt Next 500 statt 503. Das verrät nichts, ist aber nicht derselbe Satz (h, im Test so festgehalten).
- **Regel `beendenderWiderruf`:** geschlossen. E1–E5, B9L, das Raster B12R mit 4 × 6 × 6 = 144 Fällen (nachgerechnet) und die Gegenproben GB7–GB11.

Evidence:
- **Befunde 1 (zwpc):**
  - B1: Teil C prüft jetzt `sofort` (Regex: Bedingung endet nach `!x.ok`, dann `return`/`throw`, im Block nur `if (x.lesefehler) throw` davor) und `vorher` (kein `.from/.rpc/.insert/.upsert/.update/.delete` im Rumpf vor dem Aufruf, eine benannte Ausnahme, die rot wird, wenn sie nicht mehr gebraucht wird). Behoben.
  - B2: Beide Kommentare verweisen auf `test-zugang-grund`. Behoben.
  - B3: `teamAbsage` und `ZugangsErgebnis` sind entfernt. Ihre Prüfung „gleiche Absage für gibt es nicht / gehört dir nicht“ ist nicht verloren, Teil B prüft dasselbe am Lader („Team fremd“, „Athlet unbekannt“). Behoben.
  - B5: `setTageswert` meldet bei einem Lesefehler der Zeile `ZUGANG_LESEFEHLER`; Teil E mit Gegenprobe E1. Behoben.
- **Befunde 1b:**
  - a1 Pflichtangaben: eigener Abschnitt „Pflichtangaben nach Art. 13 DSGVO (Stand <heute Berlin>)“ mit dem Satz, dass sie sich geändert haben können, hinter dem Wortlaut. Behoben.
  - a2 ohne `text_id`: Abgrenzung `status === "granted" || granted_at != null`, also auch eine nach der Erteilung widerrufene Zeile. Das ist richtig: `revokeByToken` überschreibt `status`, nicht `granted_at`. Für diese Zeilen: „Welche Fassung zugestimmt wurde, ist nicht gespeichert.“, darunter „Heute gültige Fassung (Stand …)“, Fassung „nicht gespeichert“. Eine offene Zeile bleibt wie bisher (G10 prüft die Abgrenzung). Ein ungespeicherter Wortlaut erscheint nirgends als zugestimmt: Mit `text_id` kommt die gespeicherte Fassung oder 503; erteilt ohne `text_id` steht der Satz; offen ist nichts zugestimmt. Behoben.
  - b MonitoringNav: in 9183262 behoben, siehe 1c.
  - h Route ohne Test: neu `test-vbg-beleg.mjs`, lädt die echte Route gegen eine Attrappe. Behoben.
  - h Protokoll: `console.error("Beleg nicht lesbar:", schritt)`, fester Schritt; der Test prüft, dass weder Token, Kennung noch Datenbankmeldung darin stehen (G8). Behoben.
- **Früheres Datum:**
  - Die eigene Zeile zählt mit ihrem `revoked_at` oder, wenn es unlesbar ist, als Infinity, nie mit `created_at`.
  - In der Liste wird sie über `id` übersprungen, nur bei gesetzter `link.id` (GB9 schützt vor `undefined === undefined`). `widerrufZeilenLesen` liest `id` mit.
  - Fremde Widerrufe vor der Anforderung zählen nicht (E3). Ein unlesbarer fremder Widerruf verdrängt kein lesbares Datum (E5).
  - Die Route liest jetzt immer und gibt auch bei einer widerrufenen Zeile 503 (Testschritt „Widerrufe (eigene Zeile widerrufen)“, Fehler und Wurf). Die Nachweiszeile von `revokeByToken` ändert das Minimum nicht (E1 enthält sie).
  - Alle acht Punkte aus meiner Liste in 1b sind umgesetzt; Kommentar und Regel stimmen überein.
- **Öffentlicher Endpunkt `getActiveConsentText`:** `wortlaut` ist `base`, und `body` war schon `base` + `\n\n` + Pflichtangaben (beides lieferte die Funktion schon vorher). Ohne Token ist `body === base`. Er verrät also nichts, was vorher nicht schon in `body` stand.
- **MonitoringNav:** `setEnabled(null)` und `setLoadFailed(false)` stehen am Anfang des Effekts mit den Abhängigkeiten `[team]`. Die Leiste sitzt in `admin/monitoring/layout.tsx` und bleibt beim Seitenwechsel innerhalb des Monitorings stehen. Der Effekt läuft also nur, wenn sich `team` ändert, und beim ersten Einhängen, wo `enabled` ohnehin `null` ist. Kein Flackern bei jedem Seitenwechsel; beim Wechsel der Mannschaft einmal „Verfahren werden geladen …“, so gewollt. Ändert ein Link ohne `?team=` den Wert auf `fallbackTeam`, lädt sie neu, und das ist richtig. Ohne Mannschaft bleibt kein `loadFailed` stehen.
- **Mannschaftsseite:** Das Leerzeichen zwischen den Props ist da.
- Läufe: `node scripts/check.mjs zugang` → GRUEN, tsc und 6 Testskripte (32,1 s). `node scripts/check.mjs vbg` → GRUEN, tsc und 7 Testskripte (22,1 s; neu `test-vbg-beleg`).
- Beide Berichte (backend-c, frontend-2) haben `Blocked tool calls`.
- Worktree unberührt; keine Datei im Repo geschrieben.

Not checked: volle `check.mjs`, `next build`; App, device und Datenbank (laut Brief nicht erlaubt); wie die Word-Datei aussieht.

Blocked tool calls: none

## Device check — ath-8hvr
Checking: cd4ddf0, round 2, lanes web on headless browser tab (macOS host, dev server port 3122)
Verdict: match

Steps:
  - web 1a. Receipt jost, signed out → Zustand: "Betrifft: Jost Böhm · Fassung: nicht gespeichert"; "Welche Fassung zugestimmt wurde, ist nicht gespeichert."; "Heute gültige Fassung (Stand 30.12.2026)"; Unterschrift: "Jost Böhm (Spieler:in selbst), erfasst am 2.10.2026, 12:00:00"; no revocation line · match · (read in the page, not saved as a file)
  - web 1a. Pflichtangaben section, jost → Überschrift "Pflichtangaben nach Art. 13 DSGVO (Stand 30.12.2026)"; erster Satz "Diese Angaben sind von heute. Sie können sich seit der Zustimmung geändert haben." · match
  - web 1b. Receipt til_alt, signed out → Zustand: "Betrifft: Til Beck · Fassung: nicht gespeichert"; "Welche Fassung zugestimmt wurde, ist nicht gespeichert."; "Heute gültige Fassung (Stand 30.12.2026)"; Unterschrift "Til Beck (Spieler:in selbst), erfasst am 17.11.2026, 11:00:00"; "Widerrufen am 1.12.2026." and "Die Einwilligung wurde widerrufen." · match
  - web 1b. Pflichtangaben section, til_alt → Überschrift "Pflichtangaben nach Art. 13 DSGVO (Stand 30.12.2026)"; erster Satz "Diese Angaben sind von heute. Sie können sich seit der Zustimmung geändert haben." · match
  - web 1c. Receipt noah_erteilt, signed out → Zustand: "Betrifft: Noah Vogel · Fassung: nicht gespeichert"; "Welche Fassung zugestimmt wurde, ist nicht gespeichert."; "Heute gültige Fassung (Stand 30.12.2026)"; Unterschrift "Noah Vogel (Spieler:in selbst), erfasst am 2.10.2026, 12:00:00"; "Widerrufen am 1.12.2026." and "Diese Einwilligung wurde widerrufen." (no reason, no revoking person) · match
  - web 1c. Pflichtangaben section, noah_erteilt → Überschrift "Pflichtangaben nach Art. 13 DSGVO (Stand 30.12.2026)"; erster Satz "Diese Angaben sind von heute. Sie können sich seit der Zustimmung geändert haben." · match
  - web 2. athletic_trainer, 1180×820, Monitoring team U17 (8fb80c20…): Überblick → Readiness → Überblick; tab bar top 24 px in each state, second row (Gesamt / Team-Wochen, or Wellness / HRV / CMJ / Submax) at 66 px; no "nicht lesbar"; scrollWidth 1170 = clientWidth 1170 · match · (device-web-r2-2-readiness-1180.png, device-web-r2-2-uebersicht-u17-1180.png, scratch only)
  - web 2. Team switch to U19 (4a49bc55…): Überblick → Readiness → Überblick; tab bar top 24 px in each state, second row at 66 px; no "nicht lesbar"; scrollWidth 1170 = clientWidth 1170 · match · (device-web-r2-2-uebersicht-u19-1180.png, scratch only)
  - web 2. Observation (not a mismatch): on U17 the Überblick second row reads "Team-Wochen" followed by a small "aus" in the picture; on U19 the same row has no "aus". Its meaning is not checked here; owner to say whether it belongs there.

Pending lanes: none
Blocked tool calls: none refused. Notes on how the steps ran:
  - The tab opened with a leftover athlete session from another pass; it was signed out through the app's "Abmelden" on the profile page before the receipts, and the login page was confirmed afterwards.
  - Receipts were read in the signed-out page by fetching the same address and reading the document text (a /beleg navigation downloads a docx and fails with ERR_FAILED); the three receipts show the expected states; no token in this report.
  - The team switch was done by changing the team parameter of the monitoring URL, since no team selector control was found in the page's controls.
  - Dev server on port 3122 stopped (background task stopped), tab closed. No project file touched; HEAD cd4ddf0 confirmed before start.

## Documentation report — ath-8hvr (mit ath-zwpc, ath-x0i9, ath-50zw, ath-jplk)

Did:
- `ARCHITEKTUR.md`
  - Zeile „Darf er auf **diese** Mannschaft?“: die „Grenze“ zu `betreuteTeamIds` ersetzt durch den Zugang der Aktionen (`staffTeamIds`, `darfTeam`/`darfAthlet`/`darfAthleten` → boolean, `pruefe…Zugang` → `{ ok } | { ok: false, message, lesefehler }`, Regel `teamZugangsgrund`/`athletenZugangsgrund`, 22 Aufrufe in 14 Dateien, `test-zugang-grund`).
  - Zeile „Wer darf an diesem Plan … schreiben“: `teamAbsageFuer` → `pruefe…Zugang`, Hinweis, dass es `teamAbsageFuer` nicht mehr gibt.
  - Zeile „Wann zählt die VBG-Einwilligung …“: „offen: der Beleg nennt einen Widerruf durch den Verein nicht“ ersetzt durch den Beleg-Absatz (`beendenderWiderruf` nach der **Endfassung** aus Durchgang C: Minimum aus eigenem `revoked_at` über `id` und fremden Widerrufen ab Anforderung; Pflichtangaben als eigener Abschnitt mit Stand; ohne `text_id` „nicht gespeichert“; 503; `widerrufeServer`; `getActiveConsentText` → `{ ok: false }`; Tests). Offene Punkte aus den Berichten stehen dort.
  - Zeile `monitoring_config`: `ladeAktiveVerfahren`/`aktiveVerfahrenAus` → `AktiveVerfahren | null`, `getEnabledMethods` und seine drei Leser.
  - Neue Zeile „War vor einem Ausfall ein HRV-Marker aktiv (Rückschau der Validierung)?“ für `lib/validierungHrv.hrvRueckschau`, mit Kennzeichnung „alte Seitenregel, nicht `hrvStatus`, B-15 offen“ (critical-Forderung).
- `docs/aenderungen.md`: fünf Zeilen am Ende, je Aufgabe (ath-8hvr, ath-zwpc, ath-x0i9, ath-50zw, ath-jplk), mit Wirkung für HG: HRV-Anteil kann sich ändern (Ausfälle ohne Messung verlassen den Nenner, Mannschaften mit mehr als 1 000 HRV-Zeilen waren abgeschnitten); Beleg zeigt den zugestimmten Wortlaut, Pflichtangaben mit Stand, sagt „nicht gespeichert“; Budget 29 → 28 und 3 → 2 mit Ursache (critical Teil C, Befund 4).
- `docs/fehlerarchiv.md`: drei Zeilen, alle mit dem vorhandenen Muster „Leerwert als Messwert“: Beleg zeigte aktive statt zugestimmter Fassung (ath-x0i9), Lesefehler als „aus“ in den Reitern (ath-8hvr), Ausfall ohne HRV als „unauffällig“ (ath-50zw). Ohne Versionsnummer, Schreibweise „(30.12., lokal)“ wie die letzten Zeilen.
- `docs/grosses-update.md`: ein Satz im Abschnitt „ath-z8i“, Grenzen („Offen: ath-x0i9 (Beleg nennt den Widerruf durch den Verein nicht)“) war durch diese Aufgabe überholt; jetzt Verweis auf `docs/aenderungen.md`. Kein neuer Abschnitt, keine Migration.

Why:
- Diff `807fa07..HEAD` (39 Dateien) und die Berichte backend A/B/C, frontend, critical, device. Wo B und C sich unterscheiden (Beleg-Regel „eigene Zeile → ihr Datum“ gegen „Minimum“; Pflichtangaben im Wortlaut gegen eigener Abschnitt), gilt Bericht C, wie vom Lead verlangt. Die Zeile aus Bericht B für ARCHITEKTUR ist damit nicht übernommen.
- Alle Zahlen stammen aus den Berichten (22 Aufrufe in 14 Dateien, 29 → 28, 3 → 2, 393/393 statt 531, 1000/208 = 4,8, 1000/(208·3/7) = 11,2, 3 000 Verläufe, 10 Gegenproben). Nichts über die echte Datenbank als Tatsache; die Abfrage zu `text_id is null` steht als Vermutung mit Abfrage in aenderungen und fehlerarchiv.
- Grep nach dem Schreiben: alle genannten Funktionen und Sätze existieren in `src/lib` (`ladeAktiveVerfahren`, `beendenderWiderruf`, `widerrufZeilenLesen`, `hrvRueckschau`, `teamZugangsgrund`, `pruefeAthletenZugang`, `ZUGANG_NICHT_PRUEFBAR`, `VERFAHREN_NICHT_LESBAR`, `TRACKER_NAME_STANDARD`). `teamAbsageFuer` und `betreuteTeamIds` stehen in ARCHITEKTUR.md nur noch als „gibt es nicht mehr“; ein Kommentar in `src/lib/auth/teamZugangServer.ts:37` nennt `betreuteTeamIds` als Vorgeschichte (Code, nicht meiner).
- Nicht per grep geprüft: `getActiveConsentText`, `pruefe…Zugang` und `aktiveVerfahrenAus` stehen in `src/app` bzw. in den Treffern oben; `getEnabledMethods` in `src/app/admin/monitoring/actions.ts` (Bericht B, nicht erneut gegrept).

Left for the lead:
- In den fünf Zeilen von `docs/aenderungen.md` steht kein Ergebnis zu CI, Review oder Merge, nur „kein GitHub-Lauf (ath-ruq)“ bei ath-x0i9, wie bei den Nachbarzeilen. Der Lead ergänzt Branch-Stand (`Stand <SHA>`) nach dem Gate, wie bei anderen Zeilen üblich.
- Der Zeilenverweis „Befund h“ in der Zeile ath-50zw (Wellness-Lesefehler) und die „Offen (Befund)“-Punkte in ath-x0i9 und ath-jplk nennen noch keine Bead-Nummern; der Lead trägt sie ein, sobald die Befund-Beads stehen.

Task summary (draft for the user):
- Reiter des Monitorings (Leiste, Kopf der Erfassen-Seiten, Mannschaftsseite des Hubs) sagen bei einem Lesefehler „nicht lesbar“ statt „aus“ oder „lädt“. Lesefehler bei der Berechtigung für eine Mannschaft heißen jetzt „Berechtigung ließ sich nicht prüfen“ statt „keine Berechtigung“ (22 Aufrufe in 14 Dateien).
- Beleg der VBG-Einwilligung: nennt den Widerruf mit Datum (den beendenden), zeigt den Wortlaut, dem zugestimmt wurde, die Pflichtangaben mit Stand dahinter, sagt „nicht gespeichert“, wenn die Fassung fehlt, und bei jedem Lesefehler gibt es keine Datei, sondern einen Satz (503).
- Validierung: HRV-Anteil kann sich ändern. Ausfälle ohne HRV-Messung verlassen den Nenner, Mannschaften mit mehr als 1 000 HRV-Zeilen wurden vorher abgeschnitten, jetzt wird geblättert; Nenner 0 steht als „–“.
- Mannschaftsseite am Handy rollt nicht mehr seitlich (393/393 statt 531/393).
- Zu klicken: Athletiktrainer iPad/Desktop: Monitoring-Leiste, Validierung (U17: HRV 2/2), Mannschaftsseite am Handy; Beleg einer widerrufenen und einer offenen Einwilligung herunterladen. Die erzwungenen Fehlerzustände sah nur frontend, nicht device.
- Offen: ACWR-Seite des Trainers 19 px zu breit bei 393 px; Wellness-Lesefehler reißt die Validierung mit; Stand der Pflichtangaben bei der Zustimmung nicht gespeichert; Fassungswechsel zwischen Unterschriften; Zählabfrage `select count(*) from public.vbg_consents where status = 'granted' and text_id is null;` (Vermutung, nur HG kann sie laufen lassen).

Questions raised:
- `docs/befunde.md` und `docs/ideen.md` enthalten keine Zeile zu ath-8hvr, ath-zwpc, ath-x0i9, ath-50zw oder ath-jplk (grep), also nichts zu vermerken.
- Die Zeile in ARCHITEKTUR.md über `lib/validierungHrv` sagt „Aufrufer: validierung/page“: Der frontend-Bericht verdrahtet sie, im Diff geprüft habe ich die Seite nicht Zeile für Zeile (`git diff --stat`: 78 Zeilen in `validierung/page.tsx`).
- Beschreibungen „Stand des Beleg-Lesefehlers bei einem Wurf: 500 statt 503“ stammen aus Bericht C („Questions raised“) und sind dort als Vorschlag für einen Befund h genannt, nicht entschieden. Ebenso steht die Abgrenzung „erteilt = `status = granted` oder `granted_at` gesetzt“ bei der Zeile ohne `text_id` als Vorschlag von backend (Bestätigung vom Lead/HG offen); in ARCHITEKTUR steht sie so, wie gebaut.

Blocked tool calls: none

## Abschluss (Lead)
- Merge nach `entwicklung`: a31beca (30.12.2026), auf GitHub. Grundlage: HGs Freigabe für Sprint 3 („Ja, bis 01:00“, 30.12.).
- Lokal an cd4ddf0: 170 Testskripte und tsc grün, `next build` Exit 0, `angriffe.mjs` OK 1420 Proben. Danach nur Dokumente (die Skripte, die Dokumente lesen, erneut grün). Kein GitHub-Lauf (Kontingent, bis Januar).
- Geschlossen: ath-8hvr, ath-zwpc, ath-x0i9, ath-50zw, ath-jplk.
- Neue Befunde (deferred): ath-u1r2 (a, ACWR-Knopf am Handy), ath-lcpu (b, Stand der Pflichtangaben), ath-23gw, ath-kk72, ath-0y4z, ath-r9b9 (h).
- Blocked tool calls: keine gemeldet. Nicht gesehen: Word-Datei in Word selbst (nur der Text gelesen).
