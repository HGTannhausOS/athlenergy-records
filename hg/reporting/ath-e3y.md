# Report — ath-e3y

## Task: ath-e3y
Bead: ath-e3y · Branch: task/ath-e3y-freigaben-zuruecknehmen
Plan: ../athlenergy-records/hg/implementation_plan/ath-e3y.md — gesperrte Konten nehmen Zyklus- und VBG-Freigabe auf `/expired` zurück. Review depth: deep.

### Dispatched
- Critical: Planprüfung, Runde 1 · dispatch ctx_c8513eef1f6c · worktree /Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-plan-r1 → concerns, 11 Befunde, in den Plan eingearbeitet
- Backend: Charakterisierungstest, Kern, Lader, Aktionen · dispatch ctx_49d0d27c248b → 45e2cb4 (Test allein), 52e4c41
- Storage: Probe gegen den lokalen Stack · dispatch ctx_5a5b6d7365ef → dcd142f, vom Lead nachgefahren
- Frontend: Abschnitt „Deine Freigaben“ auf /expired, drei Anordnungen · dispatch ctx_7c795c6c32fe → 5e62b4d
- Critical: Diffprüfung, Runde 1, 4875223...5e62b4d · dispatch ctx_806f940dff5a → concerns, 1 a (plausibel), 4 h
- Frontend: Befunde 1 bis 3 aus critical diff 1 · dispatch ctx_49cd8aa4150e → f6b43f7, Fehler an der echten Seite nachgestellt und behoben
- Backend: Befund 4, Test für den Freigabe-Zweig · dispatch ctx_5a3a1130d2d4 → dbc051c
- Critical: Diffprüfung, Runde 2, 5e62b4d...dbc051c · dispatch ctx_1a1bdfad4d06 → pass, keine Befunde
- Device: Spur web, Port 3111, acht Schritte, Stand dbc051c · dispatch ctx_e63e343772bb → match, Schritte 1 bis 8b
- Frontend: zurückgenommener Eintrag bleibt markiert stehen (Entscheidung HG) · dispatch ctx_5354289b5eef → fertig, Commit 835047a
- Critical: Diff dbc051c...835047a · dispatch ctx_f1721fa400c5 → concerns, 2 a, 2 h
- Backend: Kontowechsel im selben Browser (critical 3, Befund 2) · dispatch ctx_4350ce4463ce → fertig, 282 Prüfungen grün, Commit fda487e
- Frontend: critical 3, Befunde 1 bis 4 · dispatch ctx_bc9515d768bb → fertig, Commit 249495b
- Storage: Probe an die Kontoprüfung anpassen · dispatch ctx_abee9e065dfd → fertig, 226 Prüfungen grün
- Critical: Behebungen 835047a...249495b · dispatch ctx_096e3d8041a5 → pass, keine Befunde
- Device: Spur web, neun Schritte, Stand 3b3aa2c · dispatch ctx_3599f459f7e4 → match, Schritte 1 bis 9b
- Docs: Abschluss, Stand 3b3aa2c · dispatch ctx_fb114efe3cde → fertig, Commit d790249

### Cross-agent adjustments
- HG 29.12.2026, Befehl `/team:run-task`: erst bauen, wenn der geprüfte Plan steht; kein Push; CI durch lokale Prüfungen ersetzen.
- HG 29.12.2026, Design Review: Eine zurückgenommene Freigabe bleibt markiert stehen. Änderung vor Gate B, danach critical nur auf diese Änderung und ein neuer Gerätetest.

### Blocked tool calls
critical 1: none · backend 1: none (Audit-Protokoll: zwei Sperren der Rolle backend, beide vom 27.12.2026 aus einer anderen Aufgabe) · storage 1: none · frontend 1: none · critical diff 1: none · frontend 2: none · backend 2: none · critical diff 2: ein `sed` auf die eigene Kopie im Scratch, von critical_readonly abgelehnt; die Meldung nennt den Weg (in die Kopie wechseln), so gemacht, Worktree unverändert · device 1: none

Nachtrag frontend 3: ein `sed -i` auf ein eigenes Skript im Scratch vom worker_guard abgelehnt, danach mit dem Edit-Werkzeug geändert; Worktree unberührt.

Nachtrag storage 2: Read auf `scripts/lokal-aufsetzen.mjs`, die Ausgabe enthielt eine Zugangsangabe (Muster 9, Demo-Passwort der lokalen Testdaten), nicht wiederholt.

### Review
Planprüfung critical 1 bei 4875223: concerns, 11 Befunde; keine Migration nötig. Neun im Plan (c1-n), zwei als Befund-Beads. Voller Text unter Specialist reports.

Diffprüfung critical 1 bei 5e62b4d: concerns. Klasse a: leere Antwort gilt als Bestätigung, Eintrag verschwindet ohne Löschung. Befunde 1 bis 3 → frontend 2, Befund 4 (kein Test für den Freigabe-Zweig) → backend 2. Befund 5 (gesperrter Betreuer sieht bei einem Lesefehler den Satz zu Freigaben) vom Lead angenommen: Im Fehlerfall ist die Rolle nicht sicher bekannt, eine zusätzliche Abfrage lohnt nicht. Voller Text unter Specialist reports.

Diffprüfung critical 2 bei dbc051c: pass, keine Befunde. Nach „Ergebnis unbekannt“ steht die Anmeldeseite unter der Adresse /expired: vom Lead so gelassen, ein Neuladen berichtigt es.

Diffprüfung critical 3 bei 835047a (nur die Änderung „bleibt markiert stehen“): concerns. Befund 1 (a, neue Daten überstimmen die Markierung nicht) → frontend 4. Befund 2 (a, Kontowechsel im selben Browser) steckt in den Aktionen dieser Aufgabe, wird deshalb hier behoben → backend 3, dann frontend 4. Befunde 3 und 4 (h) gehen im selben Durchgang mit. Volle Prüfung an 835047a: GRÜN, tsc und 145 Testskripte (464,3 s).

Diffprüfung critical 4 bei 249495b (nur die Behebungen): pass, keine Befunde. Die Absage nach einem Kontowechsel steht unter der Überschrift „Deine Freigaben“: vom Lead so gelassen, der Satz sagt, was geschehen ist.

### Device check
Match, Schritte 1 bis 8b, Spur web, iPhone-15-Ansicht, Stand dbc051c. Der Lead hat nach den Schritten 5 und 8 in der lokalen Datenbank nachgesehen: Freigaben 0, VBG aus. Zu den Schritten 3, 4, 6 und 7 gibt es keinen gespeicherten Baum, nur die Beobachtung im Bericht.

Zweiter Durchgang (device 2) nach der Entscheidung „bleibt markiert stehen“, Stand 3b3aa2c: match, alle neun Schritte. Der Lead hat in der lokalen Datenbank nachgesehen: nach Schritt 8 Freigaben 0 und VBG aus, nach Schritt 9b Freigaben 0. Berichtigung zum Gerätebericht: die Bäume zu Schritt 4 und 7 sind da, das Bild zu Schritt 4 fehlt.

### Findings routed
Alle zurückgestellt, warten auf HG: ath-jmw3 (a, Zyklus-Seite wirkt nach Kontowechsel für das falsche Konto, backend 3) · ath-yrj (a, deaktiviert ohne Sitzung) · ath-l31 (a, Freundschaft beenden) · ath-94j (h, Protokollfehler und zweite Abfrage) · ath-2yk (h, Ladezeit-Zähler übersieht den Anmeldedienst)
- storage 1 → ath-2et (h, bestand schon, ergänzt): die beiden HTTP-Proben laufen nicht in der CI; ath-3pl war doppelt und ist geschlossen
- frontend 1 → ath-7n9 (h): Abmelden 42 px, hover am Handy. Kein `loading.tsx` für /expired: Entscheidung des Leads, nicht nachgezogen (die Seite wartet auf Anmeldedienst und eine Runde; eine zweite Fassung der Karte wäre mehr Pflege als Nutzen).
- frontend 2, Folgerung des Leads → ath-qlq (a): Dieselbe leere Antwort sieht in rund 30 weiteren Dateien wie ein Erfolg aus (`useActionResult`). Nur hier behoben, der Hook ist nicht Teil dieser Aufgabe.

### Autopilot decisions
not under autopilot

### CI
Kein GitHub-Lauf: kein Push auf HGs Anweisung, GitHub-Läufe gesperrt (ath-ruq). Ersatz: lokale Prüfungen auf dbc051c, alle vom Lead gefahren, wo nicht anders genannt.
- `node scripts/check.mjs -q`: GRÜN, tsc und 145 Testskripte (305,8 s)
- `npx next build`: Exit 0. Eine Warnung aus `@supabase/supabase-js` in der Middleware (Edge Runtime); Dateien außerhalb des Diffs.
- `scripts/sicherheit/zuruecknehmen.mjs`: 197 Prüfungen grün, gefahren auf dem Stand vor der Oberfläche (dcd142f). Kern, Lader und Aktionen sind seither unverändert.
- `angriffe.mjs` (1185) und `datenschutz/pruefe.mjs`: grün, storage 1, keine Datenbankänderung in dieser Aufgabe.
- Nicht gelaufen: `next lint` (keine ESLint-Einrichtung im Projekt, ath-0fy), echtes iPhone, Safari, Bildschirmleser.

Nach den Änderungen vom 29.12. (Stand 249495b, danach nur noch die Probe geändert, 3b3aa2c):
- tsc und alle 145 Testskripte: GRÜN, 612,8 s. Gefahren mit einem Skript des Leads, drei Skripte nebeneinander, gleiche Regel für rot wie `check.mjs`.
- `npx next build`: Exit 0.
- `scripts/sicherheit/zuruecknehmen.mjs`: 226 Prüfungen grün (storage 2).
- Doku-Commit d790249, nur Dateien unter `docs/` und `ARCHITEKTUR.md`: `check.mjs` migrations, belege, zugang grün (Lead), dazu design, zyklusflaggen, staff-zuordnung, cod-tests, hooks (docs 1).

### Documentation
docs 1: `ARCHITEKTUR.md`, `docs/grosses-update.md` (Abschnitt ath-e3y mit Abfrage ath-e3y-a), `docs/fehlerarchiv.md` (zwei Zeilen), `docs/aenderungen.md`, `docs/datenschutz/gesundheitsdaten.md`. Lead: im Fahrplan „drei Tabellen“ auf vier berichtigt, eine Planungsnotiz gestrichen; Abfrage lokal gelaufen, siebenmal t. Musternamen der zweiten Fehlerzeile so belassen.

### Gate B
HG, 29.12.2026, im Dialog: „Freigeben (Recommended)“. ath-jmw3 und danach ath-qlq als Nächstes; ath-yrj und ath-l31 vor dem großen Update; echtes iPhone, Safari und Bildschirmleser vor dem großen Update (ath-pz7.22). Merge 21c8475 nach `entwicklung`, 0 Dateien Unterschied zum Aufgaben-Branch d790249. Belege: `evidence/ath-e3y/`.

### Specialist reports

#### critical 1 (Plan)
## Critical review — ath-e3y
Reviewing: plan (`../athlenergy-records/hg/implementation_plan/ath-e3y.md`, Arbeitskopie) gegen Code bei 4875223, depth deep, round 1
Verdict: concerns

Kurz: Die fünf Annahmen des Leads halten im Kern (Einzelheiten unter Evidence). Neun Befunde betreffen den Plan selbst, ein zehnter liegt außerhalb: eine weitere Freigabe, die nur hinter `requireUser` zurückzunehmen ist (Freundschaft). Den Plan erweitert er nicht. Kein Befund verlangt eine Migration.

Findings:
  - Plan, Backend Z. 38/40 und Critical Z. 58 (Code: `src/app/training/zyklus/actions.ts:65-94`) — Problem: Zwei Sätze im Plan widersprechen sich. „Verhalten der Zyklus-Seite bleibt gleich“ steht neben „Mehrteiliges über `schreibAktion`: Gelöscht, aber nicht protokolliert, wird als solches gemeldet“. Heute läuft `setCycleAccess({on:false})` außerhalb jeder Hülle. Scheitert das Löschen, kommt `error.message` roh zurück; 0 Zeilen ergeben `ok:true` „Keine Freigabe vorhanden.“. Scheitert das Protokoll, wirft `mussKlappen` aus der Aktion heraus, und `CycleAccessManager.tsx:56` fängt den Wurf nicht. Liegt der Kern unter `schreibAktion` oder `Schritte`, ändern sich die Meldungen der Zyklus-Seite. Liegt er nicht darunter, meldet `/expired` den Teilerfolg nicht. Dazu fehlt der Kontrolle „Zyklus-Seite unverändert“ ein Prüfwerkzeug: Der Plan hat keinen Charakterisierungstest für `setCycleAccess`. · Trigger: backend baut den Kern so, wie er den Plan liest. · Fix: Im Plan festlegen, dass der Kern wirft (`mussKlappen`/`SchrittFehler`) und jeder Aufrufer selbst hüllt. Die neuen Aktionen laufen unter `schreibAktion`. `setCycleAccess` bleibt ungehüllt, ausdrücklich; der heutige ungefangene Wurf wird als h-Befund festgehalten. Wenn HG etwas anderes will: Verhaltensänderung ansagen. In beiden Fällen kommt vor dem Umbau ein Charakterisierungstest in einem eigenen Commit, mit den drei Meldungen und dem Wurf bei gescheitertem Protokoll gegen eine Attrappe (conventions D). · Owner: lead (Plan), backend · Class: b — die Backend-Scheibe dieser Aufgabe baut direkt auf dieser Festlegung auf · In diff: yes

  - `scripts/test-zugang-gesperrt.mjs:443-449` — Problem: Die Prüfung „/expired liest kein Profil und ruft keinen Wächter (sonst Schleife)“ liest nur den Text von `src/app/expired/page.tsx`. Der Plan legt Lesen und Schreiben in `src/lib/cycle/zuruecknehmenServer.ts` und `src/app/expired/actions.ts`. Ein `requireUser()` oder ein `redirect("/expired")` dort ließe die Prüfung grün und erzeugte genau die Schleife, gegen die sie steht. Die Prüfung verliert ihre Zähne durch den Umbau, und der Plan nennt das nicht. Zeile 43 im Plan behandelt nur `kontoGesperrt`. · Trigger (Mutation, beschrieben, nicht ausgeführt; Projektskill: critical ändert keine Dateien): `await requireUser()` an den Anfang des Laders setzen, die Seite ruft den Lader. `check.mjs zugang-gesperrt` bleibt grün (erwartet). Rot werden müsste „src/app/expired/page.tsx: ruft keinen Waechter“, sie bleibt es aber nicht. · Fix: Die Schleife in Z. 445 auf den Lader, `expired/actions.ts` und die neue Client-Komponente ausweiten: kein `require[A-Z]\w*(`, kein `redirect(`, im Lader kein `"use server"` (sonst wäre er ein eigener Endpunkt). Die Prüfung „liest kein Profil“ (`.from(`) gilt weiter nur für `page.tsx`. Je Zusatz eine kaputte Fassung, die rot wird. Gehört in `test-zuruecknehmen.mjs` oder in diese Datei. · Owner: backend · Class: b — die Seite dieser Aufgabe baut auf der Schleifenfreiheit auf, und diese Prüfung ist deren einzige Kontrolle im Quelltext · In diff: yes

  - `scripts/ladezeit/budget.json:269-273` — Problem: Das Budget für `/expired` steht auf 0 Runden, 0 Abfragen, 0 ohne Riegel. Mit dem Lader wird `scripts/test-ladezeit.mjs` rot, und damit `check.mjs`, das Abnahmekriterium. Der Plan erwähnt Skill `ladezeit` und Budget nicht (Grounding verlangt beides für jede Seite, die Daten lädt). Der Fehlertext schlägt `node scripts/test-ladezeit.mjs --budget` vor. Das setzt jede Seite auf den Ist-Stand und verdeckt fremde Änderungen. · Trigger: der erste `check.mjs`-Lauf nach dem Lader. · Fix: Im Plan die erwarteten Zahlen nennen. Geschätzt, ungeprüft: 1 Runde `getUser`, dann 1 Runde `Promise.all` aus Freigaben mit Namen und `cycle_settings`, also 2 Runden und 2 bis 3 Abfragen; ob `zaehle.mjs` `getUser` zählt, ist ungeprüft. Dazu eine Zeilengrenze (`.limit(300)` wie `training/zyklus/page.tsx:62`). Der `budget.json`-Diff zeigt nur die Zeile `/expired`, und critical vergleicht im Diff-Review. · Owner: lead (Plan), backend · Class: b — Abnahmekriterium „check.mjs grün“ dieser Aufgabe · In diff: yes

  - Plan, Context Z. 7 und Abnahme Z. 89 (Code: `src/app/admin/players/actions.ts:383-386`, `src/app/hub/actions.ts:761,878`, `src/lib/auth.ts:61-63`, `src/lib/supabase/middleware.ts:107-111`) — Problem: Deaktivieren setzt `ban_duration: "876000h"`. Laut `lib/auth.ts:61-63` lief eine laufende Sitzung beim Penetrationstest vom 02.12. nur noch, „bis ihr Zugangstoken ablief, bis zu eine Stunde“: Das Erneuern scheitert. Danach findet die Middleware keinen Nutzer und leitet auf `/login`, und dort greift die Anmeldesperre. Eine deaktivierte Athletin kann also nur in der Restlaufzeit ihres Zugangstokens zurücknehmen (lokal `jwt_expiry = 3600`, laut Kopf von 0168; der echte Wert ist ungeprüft), danach nie mehr. Der Plan nennt dieses Fenster nicht. Die Device-Schritte prüfen nur den abgelaufenen Fall. „Controls per layer“ überlässt die Gültigkeit der Sitzung zur Laufzeit der Browser-Prüfung, die den deaktivierten Fall nie fährt. Abnahme 1 behauptet aber „abgelaufene und deaktivierte“. · Trigger: Der Admin deaktiviert eine Athletin, die gerade nicht in der App ist. Sie kommt nie bis `/expired`, während Betreuer weiterlesen. · Fix: (a) Das Fenster in Context und Doku (`docs/gesundheitsdaten.md`, Fahrplan) als Folge von HGs Entscheidung benennen. (b) Device-Schritt: Athletin anmelden, dann deaktiviert der Lead das Konto wie `toggleActive` (Sperre plus `active = false`), dann eine Freigabe zurücknehmen. (c) Einmal messen, dass `/expired` nach Ablauf des Tokens nicht mehr erreichbar ist, oder im Bericht „nicht gemessen“ schreiben. Die verbleibende Lücke (deaktiviert, ohne Sitzung, kein Weg) als eigenen Befund-Bead für HG festhalten, nicht in diesem Plan bauen. · Owner: lead · Class: a für die verbleibende Lücke — eine deaktivierte Athletin ohne Sitzung kann heute und nach diesem Plan keine Freigabe zurücknehmen, während Betreuer lesen (HG hat die Anmeldesperre bewusst behalten; ob das so bleibt, entscheidet HG am Bead). Device-Schritt und Abnahme: b · In diff: Device und Abnahme yes, Lücke no

  - Plan, Storage Z. 45-51 — Problem: Die Probe sagt nicht, wie sie zurücknimmt. Löscht sie mit eigenen Aufrufen über den Dienstzugang, belegt sie ihre eigene Nachbildung und nicht die Aktion (conventions A). Probe 1 sagt nicht, was „liest A's Zyklusdaten nicht mehr“ je Kategorie heißt. `insights` und die Ampel der Übersicht rechnet die App mit dem Dienstzugang aus (`lib/cycle/freigabeServer.ts:42-46, 75-89`; `admin/akte/[playerId]/page.tsx:44-48`, `physio/akte/[playerId]/page.tsx:43-47`). Über die Schnittstelle ist dort nur die Freigabezeile selbst messbar. · Trigger: Die Probe wird grün, auch wenn die Aktion eine falsche Kennung nimmt oder `insights` stehen bleibt. · Fix: Rücknahmeweg der Probe festlegen. Entweder ruft sie den echten Kern aus `lib/cycle/` mit der Kennung aus `auth.getUser(<echtes Token der gesperrten Athletin>)` und ohne eigenes `delete`, oder sie misst nur vorher und nachher um die Rücknahme im Device-Durchgang. Je Kategorie die gemessene Tabelle nennen: `detail` → `cycle_checkins`, `cycle_checkin_symptoms`, `cycle_custom_symptoms`, Blutungsangaben (0130); `contraceptive` → `cycle_settings` (`cycle_settings_staff_read`, 0086:87); `insights` und Übersicht → die eigene Lesung des Betreuers in `cycle_access_grants` (`cycle_grants_staff_read`, 0086:31). · Owner: storage · Class: b — die Datenbank-Kontrolle dieser Aufgabe baut darauf auf · In diff: yes

  - Plan, Backend Z. 36 und Frontend Z. 28/30 — Problem: Zustand 1 („keine Sitzung, Seite wie heute“) und Zustand 3 („nicht lesbar“) werden am Fehler von `auth.getUser()` nicht unterschieden. `getUser()` liefert einen Fehler, wenn keine Sitzung da ist (`AuthSessionMissingError`), aber genauso, wenn der Anmeldedienst ausfällt (`AuthRetryableFetchError`, 5xx). Macht der Lader aus jedem Fehler „keine Sitzung“, sieht die Seite bei einem Ausfall aus wie ohne Freigaben (Satz 2, Familie „Leerwert als Messwert“). Bei den Aktionen ebenso: „Nicht angemeldet“ statt „Ergebnis unbekannt/Nicht gespeichert“. · Trigger: Der Anmeldedienst antwortet nicht, während die Athletin `/expired` öffnet. · Fix: Zustand 1 nur bei `user == null` ohne Fehler oder bei `AuthSessionMissingError`. Jeder andere Fehler führt zu Zustand 3; in den Aktionen die Meldung über `ohneAntwort` (`lib/actionGuard`). In `test-zuruecknehmen.mjs` mit einer kaputten Fassung, die „Fehler → keine Sitzung“ macht. · Owner: backend · Class: b — Lader und Aktionen dieser Aufgabe · In diff: yes

  - Plan, Backend Z. 39 (Code: `src/app/training/zyklus/actions.ts:132-152`) — Problem: Für „VBG zurücknehmen“ gibt es eine zweite Antwort. Ein neues `update` schreibt dieselben drei Felder wie `setVbgExportConsent(false)` („Felder wie …“ ist eine Abschrift), während der Plan genau das für die Freigaben vermeidet (Z. 38). Dazu ist offen, was 0 Zeilen melden: Bei `where vbg_export_ok = true` heißt das „schon zurückgenommen“, nicht Fehler. · Trigger: Später ändert jemand die Felder einer Rücknahme, etwa einen Protokolleintrag, an nur einer Stelle. · Fix: Ein Kern `vbgZuruecknehmen(client, playerId)` in `lib/cycle/` neben dem der Freigaben, mit `update … where player_id and vbg_export_ok = true` und `.select()` zum Zählen. `setVbgExportConsent(false)` ruft ihn. Dann legt die Zyklus-Seite für eine Spielerin ohne Zeile keine Zeile mit `false` mehr an: als Verhaltensänderung nennen, die keiner sieht. Alternativ den Unterschied begründen und als h-Befund festhalten. 0 Zeilen → `ok:true`, Eintrag verschwindet. · Owner: backend · Class: h — zweite Antwort, heute ohne erreichbare Folge · In diff: yes

  - `scripts/test-schreibpruefung.mjs:75` — Problem: Teil 2 (kein verworfener Schreibaufruf, Syntaxbaum) prüft nur `src/**/*actions*.ts`. Zieht der Kern Löschen und Protokoll aus `training/zyklus/actions.ts` nach `src/lib/cycle/`, verlassen beide Schreibaufrufe diese Prüfung; Teil 1 arbeitet zeilenweise. Der Plan nennt das nicht. · Trigger: Im Kern wird `error` nach dem `delete` oder `insert` nicht gelesen, und `check.mjs` bleibt grün. · Fix: In `test-zuruecknehmen.mjs` ausdrücklich je eine kaputte Fassung des Kerns: Fehler beim Löschen verschluckt, Fehler beim Protokoll verschluckt. Beide müssen rot werden. Im Plan unter „Controls per layer“ festhalten, dass diese Prüfung den Teil 2 für den Kern ersetzt. · Owner: backend · Class: h — Robustheit der Prüfung, heute nicht erreichbar · In diff: yes

  - Plan, Backend Z. 36 (Code: `src/app/training/zyklus/page.tsx:51-96`) — Problem: Für „welche Freigaben hat sie, an wen, mit Namen und Rolle“ entsteht eine zweite Antwort. Die Zyklus-Seite liest das selbst, der neue Lader noch einmal mit dem Dienstzugang. Der Plan nennt die Doppelung nicht. · Trigger: Eine Änderung an der Namenslogik („Name nicht geladen“) oder an der Grenze 300 kommt nur an einer Stelle an. · Fix: Den Lader als `(client, playerId)` schreiben, damit die Zyklus-Seite ihn später rufen kann. Ihre Umstellung nicht in dieser Aufgabe (Umfang); die Doppelung als h-Bead mit `Files: src/app/training/zyklus/page.tsx, src/lib/cycle/zuruecknehmenServer.ts` festhalten. · Owner: backend, lead (Bead) · Class: h — zweite Antwort ohne heutige Abweichung · In diff: yes (Lader)

  - `src/app/training/freunde/actions.ts:101-102` (outside the list; Annahme 5) — Problem: Eine weitere Freigabe ist nur hinter `requireUser` zurückzunehmen. `removeFriendship` ruft `requireUser`, also kann eine gesperrte Athletin eine Freundschaft nicht beenden. Bestätigte Freunde lesen über die Schnittstelle weiter ihre Diagnostik (`diagnostics_select … or are_friends(player_id, auth.uid())`, 0043:66-69, Stand 0153:273) und e1RM (`freunde/[friendId]/page.tsx:68-77`, Policy 0043:71-74; den heutigen Stand der e1RM-Policy nicht nachgelesen). Die Sperre aus 0169 trifft nur die Anfragen der Gesperrten, nicht die der Freunde. Das sind keine Art.-9-Daten nach der Liste im Profil (HRV und CMJ liegen in `hrv_entries` und `cmj_tests`). Ob Freunde die lesen, habe ich nicht geprüft. Plan nicht erweitern. · Trigger: Eine abgelaufene Athletin will nicht mehr, dass ein Freund ihre Testwerte sieht. · Fix: eigener Befund-Bead (`Files: src/app/training/freunde/actions.ts, src/app/expired/page.tsx`), HG entscheidet, ob `/expired` auch das darf. · Owner: lead (Bead) · Class: a — heute erreichbar: Ein Freund liest weiter die Testergebnisse einer gesperrten Athletin, die das nicht beenden kann. HG kann auf h stufen, weil es keine Art.-9-Daten sind und die Freundschaft keine Einwilligung ist · In diff: no

  - Plan, Context Z. 19 und Documentation Z. 76 (`docs/grosses-update.md`, „keine Migration, nur Code“) — Problem: Der Code verlangt zum ersten Mal Schreibrechte für `service_role` auf drei Tabellen der **echten** Datenbank: DELETE auf `cycle_access_grants`, INSERT auf `cycle_access_log`, UPDATE auf `cycle_settings`. Dazu `bypassrls`. Lokal belegt durch 0155 und die Selbstprüfung von 0167:589-590. Auf der echten Datenbank fehlen 0155 und folgende (Stand 28.12.). Vermutung, ich kann sie nicht prüfen: Dort gelten Supabases Standardrechte, also alles. Diese Abfrage bestätigt oder widerlegt sie: `select has_table_privilege('service_role', 'public.cycle_access_grants', 'DELETE') as grants_delete, has_table_privilege('service_role', 'public.cycle_access_log', 'INSERT') as log_insert, has_table_privilege('service_role', 'public.cycle_settings', 'UPDATE') as settings_update, (select rolbypassrls from pg_roles where rolname = 'service_role') as bypassrls;` · Trigger: Auf der echten Datenbank fehlt ein Recht. Die Rücknahme scheitert dann mit Meldung, nicht still. · Fix: Die Abfrage in den Fahrplan als Prüfung vor dem großen Update, erwartet viermal `t`. · Owner: docs, lead · Class: h — scheitert laut und betrifft nur den Weg dieser Aufgabe · In diff: yes (Doku)

Class closed: n/a

Evidence:
- **Annahme 1 (keine Migration nötig): bestätigt aus dem Quelltext, für die lokale Datenbank.**
  - Auslöser gibt es nur auf `profiles` (`after update of team_id, club_id, role`) und `staff_teams` (0133:119-126), keine auf `cycle_access_grants`, `cycle_access_log` oder `cycle_settings` (Suche über alle Migrationen).
  - Regeln: `cycle_grants_player` und `cycle_settings_own` (0086:27, 0085:25) gelten unter RLS. `cycle_access_log_insert` (0167:465-473) verlangt für `authenticated` die Rolle `player` und `ist_betreuerkonto(staff_id)`. `service_role` umgeht RLS (Supabase-Standard, steht in keiner Migration).
  - Rechte: Die Selbstprüfung von 0167 bricht ab, wenn `service_role` SELECT, INSERT, UPDATE oder DELETE auf `cycle_access_log` fehlt (0167:589-590). 0155 gibt `authenticated` und `service_role` ausdrücklich jedes Recht. Kein späteres `revoke … from service_role` trifft Zyklus-Tabellen (geprüft: 0155, 0159, 0160, 0162, 0169).
  - `zugang_pruefen` wirft für `service_role` nicht: kein `sub`, `if not found then return` (0169:285-294).
  - `cycle_access_log_action_check` erlaubt `revoke` (0133:92-93). Der Fremdschlüssel `staff_id` ist aufgeschoben (0167:406-408) und greift nicht, weil nur gelöschte, also bestehende Freigaben protokolliert werden.
  - Für die echte Datenbank: letzter Befund oben.
- **Annahme 2 (`getUser` liefert den Nutzer): bestätigt.**
  - Deaktiviert: gemessen von storage und backend in ath-wam (`reporting/ath-wam.md:58,176`: `user` da, `banned_until` gesetzt, `error: null`, `GET /auth/v1/user` → 200).
  - Abgelaufen: nicht gebannt, die Anmeldung geht weiter (0169 Kopf Z. 8).
  - Grenze für deaktivierte Konten: Befund 4, nur solange das Zugangstoken gilt.
- **Annahme 3 (keine Schleife): bestätigt aus dem Quelltext, unter einer Bedingung.**
  - Die Middleware (`lib/supabase/middleware.ts:75-120`) lässt jedes Konto mit gültigem Token durch und leitet nur ohne Nutzer auf `/login` und von `/login` weg. Auf `/expired` leitet nur `requireUser` (`lib/auth.ts:40,73`) und laut ath-wam `app/page.tsx`.
  - Eine Aktion ohne Wächter läuft also durch, wie heute `setNickname` (`nickname/actions.ts:26-31`).
  - Bedingung: Weder Lader noch Aktionen rufen einen Wächter oder `redirect("/expired")`. Die Prüfung dafür verliert ihre Zähne (Befund 2).
- **Annahme 4 (gemeinsamer Kern): hält unter Bedingungen.**
  - Das Löschen ist bei beiden Clients gleich: Filter `player_id`, `staff_id`, `category`; unter RLS deckt `cycle_grants_player` dieselbe Bedingung.
  - Das Protokoll unterscheidet sich: Mit dem Nutzerzugang gilt `cycle_access_log_insert` (Rolle `player`, `ist_betreuerkonto`), mit dem Dienstzugang nichts. Für `setCycleAccess` bleibt das gleich, solange es seinen eigenen Client übergibt.
  - Was sich ändern kann, sind Meldungen und Wurf (Befund 1). Leser und Aufrufer: `setCycleAccess` hat genau einen Aufrufer (`CycleAccessManager.tsx:5,56`). `vbg_export_ok` liest nur `training/zyklus/page.tsx:32` und `admin/progress/vbg/export-actions.ts:309-321` (Dienstzugang, ohne Filter auf aktiv). Die Rücknahme wirkt also im Export.
- **Annahme 5 (weitere Freigaben): widerlegt für die Freundschaft** (Befund 10). Sonst geprüft:
  - `show_body_metrics`: setzt der Betreuer (`admin/players/actions.ts:45,258`), keine Freigabe der Athletin.
  - `vbg_consents`: Widerruf über `/widerruf/[token]`, ohne Anmeldung.
  - `consent_records`: nur Physios (`consent/physio/page.tsx:64`).
  - `consent_accepted_at`: Die App hat überhaupt keinen Weg zum Widerruf, also nichts Sperrspezifisches. Nicht weiter verfolgt.
- **Abgleich mit den Prüfungen:**
  - `test-zugang-frist.mjs:243,281` erwartet `kontoGesperrt` genau in drei Dateien. Die neuen Aktionen rufen es nach dem Plan nicht, also bleibt die Prüfung grün.
  - `test-zugang-gesperrt.mjs:432-439` zählt jede Datei mit `auth.getUser(` als „holt das Konto“ und verbietet dort `!x.active`. Das gilt künftig auch für den Lader und die Aktionen; der Plan braucht dafür nichts.
- **Gelaufen:** `node scripts/check.mjs zugang-gesperrt` → `Typen … ok`, `GRUEN – tsc und 1 Testskripte (51.7 s)`. Das ist die Grundlinie bei 4875223.
- **Mutation:** keine ausgeführt. Laut Projektskill `athlenergy-critical` beschreibt critical die Mutation, die zeigt, dass eine Prüfung keine Zähne hat, und lässt sie die besitzende Rolle laufen (Befund 2). Am Arbeitsbaum nichts geändert; nur in diese Berichtsdatei im Scratch geschrieben.

Not checked:
- Den Quelltext von GoTrue zum Erneuern gebannter Konten nicht gelesen. Befund 4 stützt sich auf den Kommentar zum Penetrationstest in `lib/auth.ts:61-63`, nicht auf eine eigene Messung. Der echte Wert von `jwt_expiry` ist ungeprüft.
- Nichts gegen den Stack (Auftrag). `zaehle.mjs` nicht gelaufen: Den Lader gibt es noch nicht, die Zahlen in Befund 3 sind geschätzt.
- Prototypen und Gestaltung (frontend und device). Statistik: nicht betroffen.
- Ob Freunde `hrv_entries` oder `cmj_tests` lesen. Der heutige Stand der e1RM-Policy nach 0154.
- `docs/fehlerarchiv.md` nur über die Familien im Profil, nicht Zeile für Zeile. `docs/befunde.md` nicht nach Zeilen zu diesen Dateien durchsucht.

Blocked tool calls: none

#### backend 1
## Backend report — ath-e3y
Did:
- **Charakterisierungstest zuerst** (c1-1): `scripts/test-zyklus-zuruecknehmen-vorher.mjs`, vom Lead allein committet als `45e2cb4`. Er lässt die echte `src/app/training/zyklus/actions.ts` gegen eine Attrappe laufen, die die Tabellen als Zustand führt. Geprüft wird die Wirkung, nicht die Form der Abfrage, damit der Test den Umbau unverändert übersteht. 50 Prüfungen: `setCycleAccess({on:false})` meldet „Freigabe entzogen.“ und löscht genau eine Zeile, dazu genau ein `revoke` mit dem Zugang der Spielerin; „Keine Freigabe vorhanden.“ ohne Protokolleintrag; rohe `error.message` beim Löschen; Wurf `Freigabe protokollieren fehlgeschlagen: …`, wenn das Protokoll scheitert, und die Freigabe ist trotzdem weg; B-02; „Nicht verfügbar.“, „Unbekannte Kategorie.“, Umleitung. Für `setVbgExportConsent(false)` die Antworten und die Wirkung auf eine **vorhandene** Zeile. Den Fall ohne Zeile prüft er mit Absicht nicht: Dort liegt die eine angesagte Änderung.
- **Kern** `src/lib/cycle/zuruecknehmen.ts` (neu): die eine Antwort auf „wie nimmt man zurück“. Die Kerne werfen und hüllen nichts ein; jeder Aufrufer hüllt selbst (c1-1, c1-7). Dazu die reinen Regeln für Sitzung, Gruppierung und Eingabe (Signaturen unten).
- **Lader** `src/lib/cycle/zuruecknehmenServer.ts` (neu): `auth.getUser()` des Nutzer-Clients, danach erst der Dienstzugang. Dann ein `Promise.all` aus den Freigaben mit eingebettetem Namen und Rolle (`.limit(300)`) und `cycle_settings.vbg_export_ok` (`maybeSingle`). Kein Wächter, kein `redirect`, kein `"use server"`.
- **Aktionen** `src/app/expired/actions.ts` (neu): `freigabeZuruecknehmen({ staffId, category })` und `vbgFreigabeZuruecknehmen()` laufen unter `schreibAktion`. Die Kennung kommt nur aus der Sitzung, es gibt kein `on` und keine Spielerkennung. `staffId` wird als UUID geprüft, `category` gegen `FREIGABE_KATEGORIEN`. Beides geschieht vor der Sitzung, die Sitzung vor dem Dienstzugang.
- **Umbau** `src/app/training/zyklus/actions.ts`: `setCycleAccess({on:false})` ruft den Kern mit seinem eigenen `createClient()` und übersetzt zurück. `NichtZurueckgenommen` wird zu `{ok:false, message: e.antwort.message}`. Bei `ProtokollFehlt` wirft es `e.ursache`, also genau den alten Fehler (der Wurf bleibt ungefangen, wie heute). `setVbgExportConsent(false)` ruft `vbgZuruecknehmen(supabase, me.id)`. Der Freigabe-Zweig (`on: true`) bleibt in Wirkung gleich: Protokoll `"grant"` statt `input.on ? "grant" : "revoke"`, und `vbg_export_ok: true` statt `on`, weil in diesem Zweig `on` immer `true` ist.
- **Neuer Test** `scripts/test-zuruecknehmen.mjs`, 178 Prüfungen. Er prüft Regeln, beide Kerne, Lader und Aktionen gegen eine Zustands-Attrappe, dazu den Syntaxbaum: kein insert/upsert/update auf `cycle_access_grants` in den drei Dateien. 13 Gegenproben aus dem echten Text, jede rot an der genannten Prüfung. Darunter die drei aus dem Plan: Löschfehler verschluckt (G1), Protokollfehler verschluckt (G2), „Fehler der Anmeldung → keine Sitzung“ (G3).
- **`scripts/test-zugang-gesperrt.mjs`** (c1-2): Die Schleifenprüfung gilt jetzt für Kern, Lader, Aktionen und **jede Datei in `src`, die Lader oder Aktionen importiert**. Damit ist die künftige Client-Komponente von frontend ohne Teständerung erfasst, und die Seite ebenso, sobald sie den Lader importiert. Regeln: kein `require[A-Z]\w*(`, kein `redirect(` (`NextResponse.redirect` ausgenommen), im Lader kein `"use server"`. Sechs kaputte Fassungen, je rot an genau ihrer Regel; dazu Gegenproben für die Erfassung einer neuen Komponente und für ein fremdes `./actions`. „Liest kein Profil“ bleibt auf die vier alten Dateien beschränkt.
- **`scripts/ladezeit/budget.json` nicht geändert.** Heute ruft `/expired` den Lader nicht. Ein Anheben jetzt machte `test-ladezeit.mjs` rot („besser. Budget nachziehen“). Die Zeile gehört dem frontend-Durchgang. Erwartet, **gemessen** mit dem echten `zaehle.mjs` an einer gedachten `page.tsx`, die nur `await freigabenZumZuruecknehmen()` ruft (Skript `backend/zaehle-expired.mjs`): `{"runden":1,"abfragen":2,"ohneRiegel":0}`. Echte Netzrunden sind es 2, weil `auth.getUser()` eine Runde zum Anmeldedienst ist; `zaehle.mjs` zählt sie nicht, da es nur `.from`/`.rpc`/`selectIn*` zählt.

**Schnittstelle für frontend und storage** (exakt so exportiert):
```ts
// src/lib/cycle/zuruecknehmenServer.ts  (kein "use server"; nur aus Server-Komponenten)
export async function freigabenZumZuruecknehmen(): Promise<FreigabenStand>          // für page.tsx; wirft nicht
export async function freigabenLesen(client: SupabaseClient, playerId: string)
  : Promise<Exclude<FreigabenStand, { stand: "keine-sitzung" }>>                       // für später die Zyklus-Seite
export async function eigeneSitzung(): Promise<Sitzung>

// src/app/expired/actions.ts  ("use server")
export async function freigabeZuruecknehmen(eingabe: { staffId: string; category: FreigabeKategorie }): Promise<ActionResult>
export async function vbgFreigabeZuruecknehmen(): Promise<ActionResult>
//   ActionResult = { ok: boolean; message: string; hinweis?: true }  (lib/actionGuard)

// src/lib/cycle/zuruecknehmen.ts
export type FreigabenStand =
  | { stand: "keine-sitzung" }
  | { stand: "nicht-lesbar" }
  | { stand: "gelesen"; personen: FreigabePerson[]; vbg: boolean; vielleichtMehr: boolean };
export interface FreigabePerson { staffId: string; name: string | null; rolle: string | null; kategorien: FreigabeKategorie[] }
export type Sitzung = { art: "keine" } | { art: "fehler"; fehler: DbFehler } | { art: "da"; id: string };
export async function zyklusFreigabeZuruecknehmen(client: SupabaseClient,
  eingabe: { playerId: string; staffId: string; category: FreigabeKategorie }): Promise<number>  // Anzahl gelöscht
export async function vbgZuruecknehmen(client: SupabaseClient, playerId: string): Promise<number> // Anzahl geändert
export class NichtZurueckgenommen extends Error { readonly antwort: DbFehler }
export class ProtokollFehlt extends Error { readonly ursache: unknown; readonly unbekannt: boolean; readonly code: string }
export function sitzungAus(antwort): Sitzung
export function freigabenJePerson(zeilen: readonly FreigabeZeile[]): FreigabePerson[]
export function istUuid(x: unknown): x is string
export function istKategorie(x: unknown): x is FreigabeKategorie
export const FREIGABEN_GRENZE = 300
```
Für frontend:
- `name: null` bedeutet „Name nicht geladen“ (dieser Wortlaut steht heute auf der Zyklus-Seite); `rolle: null` heißt Rolle unbekannt.
- `vielleichtMehr: true` heißt: genau 300 Zeilen gelesen, es kann mehr geben, und das sollte dastehen.
- `"keine-sitzung"` → Seite wie heute. `"nicht-lesbar"` → Zustand 3, nie wie „nichts freigegeben“.

Meldungen der Aktionen:
- `freigabeZuruecknehmen`:
  - „Freigabe zurückgenommen.“
  - „Diese Freigabe bestand schon nicht mehr.“ (ok: true; die Freigabe verschwindet)
  - „Unbekannte Person.“, „Unbekannte Kategorie.“
  - „Nicht angemeldet. Bitte neu anmelden.“ (nur ohne Sitzung)
  - „Nicht gelöscht. Deine Anmeldung konnte nicht geprüft werden: …“ (Anmeldedienst gestört)
  - „Nicht gelöscht. Freigabe zurücknehmen fehlgeschlagen: …“
  - „Ergebnis unbekannt. Bitte die Seite neu laden und prüfen. Meldung: …“ → frontend lädt neu.
  - **Protokoll gescheitert: `{ ok: true, hinweis: true, message: "Freigabe zurückgenommen. Der Protokolleintrag dazu fehlt (Protokoll nicht gespeichert)." }`**, bei keiner Antwort „… Ob der Protokolleintrag dazu gespeichert wurde, ist unbekannt.“ Die Freigabe ist weg und verschwindet also, aber die Meldung darf nicht wie ein glatter Erfolg aussehen (`hinweis`).
- `vbgFreigabeZuruecknehmen` meldet entsprechend:
  - „Freigabe für den VBG-Export zurückgenommen.“
  - „Die Freigabe für den VBG-Export war schon zurückgenommen.“
  - „Nicht gespeichert. VBG-Freigabe zurücknehmen fehlgeschlagen: …“
- Beide laden danach `/expired` neu (`revalidatePath("/expired")`).

Für storage (Probe, c1-5): `zyklusFreigabeZuruecknehmen(createAdminClient-Äquivalent, { playerId: <id aus auth.getUser(token)>, staffId, category })` und `vbgZuruecknehmen(client, playerId)` aus `src/lib/cycle/zuruecknehmen.ts`. Beide brauchen nur einen `SupabaseClient` und importieren weder Next noch `lib/supabase/server`.

Why:
- **Ein Kern, der wirft, und Aufrufer, die selbst hüllen** (c1-1): So bleibt die Zyklus-Seite beim alten Verhalten, belegt durch den unveränderten Charakterisierungstest, und `/expired` meldet mit Zustand. Die Fehlerklassen tragen genau das, was jeder Aufrufer braucht. `antwort` dient `setCycleAccess` als rohe Meldung und `schreibAktion` als `s.muss` (also „Nicht gelöscht“ oder „Ergebnis unbekannt“ über `ohneAntwort`). `ursache` ist bei `ProtokollFehlt` der alte Wurf, `unbekannt` gibt den Zustand an.
- **Protokoll gescheitert → `ok: true` mit `hinweis`, nicht „Teilweise gespeichert“.** Die Hauptsache, die Rücknahme, ist gelungen. Mit `ok: false` behielte die nicht-optimistische Oberfläche eine Freigabe, die es nicht mehr gibt, und ein zweiter Versuch meldete „bestand schon nicht mehr“. Der Plan verlangt nur „nie als Nicht gespeichert“; `lib/actionGuard` nennt den Protokolleintrag selbst als Beispiel für `hinweis`.
- **Sitzung** (c1-6): `keine` nur bei `user == null` ohne Fehler oder bei `name === "AuthSessionMissingError"` (dieselbe Bedingung wie `isAuthSessionMissingError` in `@supabase/auth-js/dist/main/lib/errors.js:121-123`, ohne Paketimport, damit die Regel rein bleibt). Jeder andere Fehler, ein Wurf oder ein Nutzer ohne Kennung ergibt `fehler`. In den Aktionen wird daraus ein `SchrittFehler` mit `unbekannt = false`, wie in `lib/auth.ts:49-50`, denn vor dem Schreiben ist nichts geändert. `meldungNachFehler` macht daraus „Nicht gelöscht/gespeichert. …“, nie „Nicht angemeldet“. Die Formulierung „über `ohneAntwort`“ im Plan lese ich so: Die Meldung kommt aus dem Schrittprotokoll. `ohneAntwort` greift erst beim Schreiben (Löschen und Update); beim Prüfen der Sitzung ist der Zustand bekannt.
- **Lader liest mit dem Dienstzugang in einer Abfrage** (Freigaben mit eingebettetem Namen). Die Zyklus-Seite braucht zwei, weil sie die Freigaben mit dem Nutzerzugang liest; das geht hier nicht (PT403). Geprüft ist, dass keine anderen Felder gelesen werden: exakte Select-Texte im Test, Gegenprobe G10.
- **VBG `update … eq("vbg_export_ok", true)`**: 0 Zeilen heißt „schon zurückgenommen“, `ok: true`. Ohne Zeile entsteht keine. Das ist die eine Verhaltensänderung an der Zyklus-Seite: Vorher legte `setVbgExportConsent(false)` für eine Spielerin ohne `cycle_settings`-Zeile eine Zeile mit `false` an. Sichtbar ist das nicht, denn Seite und Export lesen fehlende Zeile und `false` gleich (`page.tsx:159` `?? false`, `export-actions.ts:321` Wahrheitswert). Ebenfalls nicht sichtbar: Bei schon ausgeschalteter Freigabe wird `updated_at` nicht mehr gesetzt.

Evidence:
- Vor dem Umbau, gegen den unveränderten Code:
  - `node scripts/test-zyklus-zuruecknehmen-vorher.mjs` → `OK – 50 Pruefungen gruen (echte Aktionsdatei)`.
  - `node scripts/check.mjs zyklus-zuruecknehmen` → `GRUEN – tsc und 1 Testskripte (172.6 s)`.
  - Zähne: `backend/gegenproben-vorher.mjs` (Scratch) verdirbt die Aktionsdatei elfmal; jede Fassung wird an der genannten Prüfung rot (Exit 1, `FAIL <Label>` in stderr), eine heile Kopie über denselben Weg ist grün: `ALLE 11 Gegenproben rot, heile Kopie gruen`.
- Nach dem Umbau:
  - `node scripts/test-zyklus-zuruecknehmen-vorher.mjs` → `OK – 50 Pruefungen gruen (echte Aktionsdatei)`.
  - `git diff --stat 45e2cb4 -- scripts/test-zyklus-zuruecknehmen-vorher.mjs` → leer.
- `node scripts/test-zuruecknehmen.mjs` → `OK – 178 Pruefungen gruen`. `ZEIGE=1` zeigt, woran jede der 13 Gegenproben rot wird; jede ist rot an mindestens der verlangten Prüfung, keine nur durch einen Wurf. Beispiele:
  - G3 ist rot an `sitzungAus: AuthRetryableFetchError → fehler`, `Lader: Anmeldedienst ausfall → nicht-lesbar` und an beiden Aktionen.
  - G5 ist rot an `vbgFreigabeZuruecknehmen ohne Sitzung (ohne): kein Dienstzugang` und `vbg Aktion: Dienstzugang erst nach der geprüften Sitzung`.
- `node scripts/test-zugang-gesperrt.mjs` → `OK – 179 Pruefungen gruen (Code aus 0169_abgelaufen_liest_nichts.sql)`. Der erste Lauf war rot, weil mein Zusatz Arrays mit `!==` verglich (der `check` dieser Datei kennt nur `===`); behoben mit `.join(" | ")`, danach grün.
- `node scripts/test-schreibpruefung.mjs` → `OK – 49 Pruefungen gruen`. Im ersten vollen `check.mjs`-Lauf war es rot: Teil 1 (zeilenweise) fand im Kern „löschen, dann ungeprüft schreiben“ in `zuruecknehmen.ts:87`. Die Prüfung stand damals eine Anweisung tiefer und war für das zeilenweise Werkzeug unsichtbar. Umgebaut zu `({ error: protokollFehler } = await …insert(…))`, danach grün. Die Gegenprobe G2 wurde auf die neue Stelle (`if (protokollFehler) {`) umgestellt und ist rot wie verlangt.
- `npx tsc --noEmit` → ohne Ausgabe. Das war vor der letzten Änderung am Kern; der volle `check.mjs` danach schließt tsc ein und ist grün.
- Voller Lauf `node scripts/check.mjs -q` nach allen Änderungen: `GRUEN – tsc und 145 Testskripte (789.3 s)`, Exit 0. Der Lauf davor, vor dem Umbau des Protokollschritts, endete mit `ROT – 1 von 146 Pruefungen fehlgeschlagen`: die Stelle in test-schreibpruefung, siehe oben.
- Leser und Aufrufer (Familie „halb umgestellt“), per `grep -rn "setCycleAccess\|setVbgExportConsent\|vbg_export_ok\|\"cycle_access_log\"" src`:
  - `setCycleAccess`: einziger Aufrufer `components/cycle/CycleAccessManager.tsx:56`.
  - `setVbgExportConsent`: einziger Aufrufer `components/cycle/CycleVbgConsent.tsx:26`.
  - `vbg_export_ok` lesen `training/zyklus/page.tsx:32`, `admin/progress/vbg/export-actions.ts:309-321` und der neue Lader; geschrieben wird es nur in `setVbgExportConsent` (an, `upsert`) und `vbgZuruecknehmen` (aus).
  - `cycle_access_log` beschreiben nur `setCycleAccess` (grant) und der Kern (revoke).
  - RLS für `setVbgExportConsent(false)` mit `.select()`: `cycle_settings_own` gilt `for all using (player_id = auth.uid())` (`0085:25-26`), also liefert das Update mit Auswahl die eigene Zeile zurück.

Nicht gelaufen: `npx next build` (Rolle frontend; die neue `"use server"`-Datei exportiert nur zwei async-Funktionen); die Probe gegen den Stack (storage); `scripts/datenschutz/pruefe.mjs` (keine Änderung an Tabellen oder RLS).

Questions raised:
- Charakterisierungstest grün, Halt → Lead: „Test allein committet als 45e2cb4. Bitte weitermachen; die Datei bleibt ab jetzt unveraendert.“
- Datenschutz, keine neue Sorge, nur zur Kenntnis: Der Lader gibt dem gesperrten Konto Name und Rolle der Personen heraus, denen **es selbst** etwas freigegeben hat. Das ist dieselbe Herausgabe wie auf der Zyklus-Seite (`page.tsx:44-50`). Die Kennung stammt nur aus `auth.getUser()`.
- Vorschläge für die Beads (Schreiben ist Sache des Leads):
  - **h**, `Files: src/app/training/zyklus/page.tsx, src/lib/cycle/zuruecknehmenServer.ts`: Die Zyklus-Seite liest Freigaben und Namen noch selbst (zweite Antwort, critical Befund 9). `freigabenLesen(client, playerId)` ist dafür vorbereitet. Größe S. Grund: heute keine Abweichung.
  - **h**, `Files: src/app/training/zyklus/actions.ts, src/components/cycle/CycleAccessManager.tsx`: Scheitert das Protokoll, wirft `setCycleAccess` ungefangen (critical Befund 1, beibehalten). Größe S.
  - **h** (neu von mir), `Files: scripts/ladezeit/zaehle.mjs`: `auth.getUser()` ist eine Netzrunde zum Anmeldedienst, zählt aber nicht als Runde. `/expired` wird künftig als 1 Runde gemessen und hat 2. Größe S. Grund: Messgenauigkeit, keine Folge für Nutzer.
- ARCHITEKTUR-Zeile für docs, Vorschlag, Abschnitt Zyklus: „**Wie nimmt eine Spielerin eine Freigabe zurück, auch gesperrt?** (ath-e3y) | `lib/cycle/zuruecknehmen`: `zyklusFreigabeZuruecknehmen(client, { playerId, staffId, category })` (löschen, nur Gelöschtes als `revoke` protokollieren, wirft `NichtZurueckgenommen`/`ProtokollFehlt`), `vbgZuruecknehmen(client, playerId)` (`update … vbg_export_ok = true`, legt keine Zeile an), `sitzungAus` (nur fehlende Sitzung ist „keine“). Gerufen von `setCycleAccess`/`setVbgExportConsent` (Zugang der Spielerin) und `app/expired/actions` (Dienstzugang, Kennung nur aus `auth.getUser()`). Lader `lib/cycle/zuruecknehmenServer` → `freigabenZumZuruecknehmen()`. Prüfung: `scripts/test-zuruecknehmen.mjs`, `test-zyklus-zuruecknehmen-vorher.mjs`, Schleife in `test-zugang-gesperrt.mjs`.“ Der Satz in Zeile 25 („ein gesperrtes oder abgelaufenes Konto kann … nicht widerrufen (ath-e3y)“) wird damit hinfällig.

Blockers: none

Blocked tool calls: none

Leftovers: Ich habe keine Datei im Worktree angelegt außer den genannten Quell- und Testdateien. Die Gegenproben schreiben nur in temporäre Speicherstände (test-zuruecknehmen) oder in den Scratch (`backend/gegenproben-vorher/`). Im Scratch liegen `gegenproben-vorher.mjs`, `gegenproben-vorher/` (verdorbene Kopien von `actions.ts` aus Demo-Code, keine Daten) und `zaehle-expired.mjs`.

#### storage 1
## Storage report — ath-e3y
Did:
- **Keine Migration.** Neue Probe `scripts/sicherheit/zuruecknehmen.mjs` (shasum `6ec3f42d…`, ungetrackt im Worktree, Basis 52e4c41). Sie läuft gegen den lokalen Stack, nur über `scripts/stack-env.sh`, und verweigert jede andere URL als `127.0.0.1`/`localhost`. Exit 0 = wie erwartet, 1 = Abweichung, 2 = Probe wertlos.
- **Der echte Weg, keine Nachbildung** (c1-5): Die Probe lädt die echten Dateien `src/app/expired/actions.ts`, `src/lib/cycle/zuruecknehmenServer.ts`, `src/lib/cycle/zuruecknehmen.ts` und `src/lib/supabase/server.ts`, übersetzt mit `typescript` wie `test-zuruecknehmen.mjs`. Ersetzt sind nur `next/headers` und `next/cache`:
  - `next/headers` liefert ein `cookies()` mit den Sitzungs-Cookies der Athletin. Diese Cookies schreibt `@supabase/ssr` selbst, per `setSession` mit dem echten Token.
  - Der echte `createClient()` liest die Kennung also über `auth.getUser()` beim Anmeldedienst.
  - Die Probe löscht nichts selbst: Zurückgenommen wird über `freigabeZuruecknehmen` und `vbgFreigabeZuruecknehmen`. Damit misst sie mehr als den Kern, den der Plan nennt: Aktion, Sitzung, Kern und Lader zusammen.
- **Aufbau:** Wegwerf-Verein und -Mannschaft, Athletin A und B, Athletiktrainer S1 und Physio S2 (beide mit `staff_teams`, also zuständig nach 0141). Synthetische Zyklusdaten je Athletin: 2 Check-ins, 2 Symptome, 1 eigenes Symptom, 1 Blutungsangabe, `cycle_settings`.
- **Je Sperrart** (abgelaufen: `access_until` = gestern, Berliner Tag; deaktiviert: Anmeldesperre `876000h` und `active = false` wie `aktivSchalten`, Token davor geholt) werden die Freigaben neu gesetzt: A → S1 detail/contraceptive/insights, A → S2 detail, B → S1 detail/contraceptive, B → S2 insights, VBG bei beiden an. Danach:
  1. **Vorher:** Jeder Betreuer liest über die Schnittstelle genau, was seine Freigaben zeigen. `detail` → `cycle_checkins`, `cycle_checkin_symptoms`, `cycle_custom_symptoms`, `cycle_bleeding_items`; `contraceptive` → `cycle_settings`; `insights` → die eigene Zeile in `cycle_access_grants`. Dazu eine Gegenprobe je Kategorie, dass bei A vorher wirklich gelesen wird.
  2. **A bleibt gesperrt:** Aktiv liest A ihre Freigaben (200, 4 Zeilen). Gesperrt bekommt sie 403 PT403 auf GET Freigaben, GET `cycle_settings`, DELETE Freigaben, POST neue Freigabe und PATCH VBG. Mit dem Dienstzugang nachgelesen: nichts geschrieben. Gemessen vor und nach der Rücknahme. Deaktiviert: `banned_until` liegt in der Zukunft.
  3. **Lader und Sitzung:** `eigeneSitzung()` liefert für die gesperrte A `da` mit A's Kennung. `freigabenZumZuruecknehmen()` gibt genau A's Freigaben mit Name, Rolle und Kategorien zurück, VBG an, nicht abgeschnitten. Die Einbettung `staff:profiles!cycle_access_grants_staff_id_fkey(name, role)` funktioniert gegen das echte PostgREST; die Attrappe konnte das nicht zeigen.
  4. **Ohne Sitzung** (keine Cookies): beide Aktionen „Nicht angemeldet. Bitte neu anmelden.“, der Lader `keine-sitzung`, nichts geändert.
  5. **Zurücknehmen als A:** 4× „Freigabe zurückgenommen.“ ohne `hinweis`, VBG „… zurückgenommen.“. Eine Eingabe mit `playerId`/`player_id` von B und `on: true` ergibt „Diese Freigabe bestand schon nicht mehr.“; ein zweites VBG „war schon zurückgenommen“. Jede Aktion lädt `/expired` neu.
  6. **Nachher:**
     - S1 und S2 lesen von A in allen 6 Lesungen 0 Zeilen, von B genau wie vorher.
     - B's Zeilen in allen 7 Tabellen (`cycle_settings`, `cycle_access_grants`, `cycle_checkins`, `cycle_checkin_symptoms`, `cycle_custom_symptoms`, `cycle_bleeding_items`, `cycle_access_log`) sind Feld für Feld gleich.
     - A's Zyklusdaten sind unverändert; in `cycle_settings` stehen nur `vbg_export_ok = false` und `vbg_export_at = null`, der Rest ist gleich.
     - `cycle_access_grants` von A ist leer.
     - Protokoll: genau eine Zeile `revoke` je zurückgenommener Freigabe (Person und Kategorie), alte Zeilen unverändert, bei B keine.
     - Der Lader zeigt 0 Personen und VBG aus.
     - Entsperrt liest A mit demselben Token wieder.
- **Aufräumen:** sofort registriert, wie `zugang.mjs` (ath-wam), mit `finally`, SIGINT und SIGTERM und einem Abschnitt, der Reste früherer Läufe nach Präfix löscht. Reihenfolge: erst die Freigaben, dann das Protokoll, dann die Konten. Grund:
  - `cycle_access_log.staff_id` ist seit 0167 ein aufgeschobener Schlüssel ohne Kaskade: Eine Protokollzeile hält das Betreuerkonto.
  - Stünden die Freigaben beim Löschen der `staff_teams`-Zeilen noch, schriebe der Auslöser aus 0133 `auto_revoke`.
  - Am Ende prüft die Probe, dass kein Wegwerfkonto mehr steht; sonst Exit 2.
- **Nicht Teil von `angriffe.mjs`.** Die Probe legt Konten über den Anmeldedienst an und spricht HTTP; `angriffe.mjs` läuft in SQL in zurückgerollten Transaktionen. Sie läuft wie `zugang.mjs` von Hand. CI kennt sie nicht.
- Gegenproben, Abbruch-Probe und Zähler stehen im Scratch (siehe Evidence). Im Repo steht nur die eine neue Datei.

Why:
- Plan, Storage, Punkte 1 bis 4 und c1-5 verlangen den echten Weg mit der Kennung aus `auth.getUser(<Token der gesperrten Athletin>)`. Am ehrlichsten geht das über die Aktionen selbst mit dem echten Server-Client. Ein eigener Aufruf des Kerns mit einer Kennung, die die Probe selbst einsetzt, ließe die Verdrahtung „Kennung nur aus der Sitzung“ ungemessen.
- Die Gegenprobe „vorher liest der Betreuer“ je Kategorie ist der Grund, warum „nachher 0“ etwas beweist (Satz 4).
- B wird über alle sieben Tabellen verglichen, nicht nur über die Betreuersicht. Die VBG-Freigabe sieht kein Betreuer über die Schnittstelle, nur der Export mit dem Dienstzugang. Die Gegenprobe M6 zeigt, dass genau dieser Vergleich sie fängt.

Interface:
- Kein Schema, keine Policy, kein Recht geändert. Tabellen, Spalten und Funktionen wie bisher.
- Neues Prüfwerkzeug: `scripts/stack-env.sh node scripts/sicherheit/zuruecknehmen.mjs [--kern <datei>] [-q]`. `--kern` lädt statt `src/lib/cycle/zuruecknehmen.ts` eine andere Fassung (für Gegenproben; ihre `@/`-Importe zeigen auf `src`).
- Die Probe hängt an den Exporten `freigabeZuruecknehmen`, `vbgFreigabeZuruecknehmen` (actions), `freigabenZumZuruecknehmen` und `eigeneSitzung` (Lader) und an deren genauen Meldungstexten. Ändert frontend oder backend einen davon, wird die Probe rot; dann ist sie mitzuziehen.
- Für docs: In `ARCHITEKTUR.md` gehört die Probe in die neue Zeile „Wie nimmt ein gesperrtes Konto Freigaben zurück?“, unter „Prüfung“. Zeile 25 nennt unter „Nicht erfasst“ „… kann Zyklus-Freigabe und VBG-Einwilligung nicht widerrufen (ath-e3y)“; das wird mit dieser Aufgabe hinfällig.

Evidence (alle Läufe lokal, Stack `supabase_db_athlenergy`, API-Port 55321):
- `scripts/stack-env.sh node scripts/sicherheit/zuruecknehmen.mjs -q` am Stand der Datei → `OK – 197 Pruefungen`, Exit 0. Ein voller Lauf ohne `-q` (vor dem Zusatz „ohne Sitzung“ und „banned_until“, 192 Prüfungen) zeigt jede Zahl; Auszug:
  - `vorher: S1 liest von A checkins – 200 (2 Zeilen), erwartet 2` … `vorher: S2 liest von A settings – 200 (0 Zeilen), erwartet 0`
  - `vorher: A DELETE Freigaben → 403 PT403` · `A schreibt ueber die Schnittstelle nichts … Freigaben 4 → 4`
  - `freigabeZuruecknehmen S1 detail → „Freigabe zurückgenommen.“ – {"ok":true,"message":"Freigabe zurückgenommen."}`
  - `nachher: S1 liest von A checkins nicht mehr – 200 (0 Zeilen)` · `nachher: S1 liest von B checkins wie vorher – vorher 200 (2 Zeilen), jetzt 200 (2 Zeilen)`
  - `Protokoll A: genau eine Zeile revoke je zurueckgenommener Freigabe – 4 neue Zeilen, erwartet 4; Aktionen revoke`
  - dasselbe unter `[deaktiviert]`; `beide Sperrarten gelaufen`.
- **Gegenproben** (die Probe kann scheitern): `scripts/stack-env.sh node <scratch>/gegenproben.mjs <worktree>` verdirbt den echten Kern an je einer Stelle (jede Ersetzung trifft genau einmal) und lässt die Probe mit `--kern` laufen, eine nach der anderen. Verlangt sind Exit 1 und jede vorhergesagte Prüfung rot. Ergebnis `ALLE 6 Gegenproben rot wie vorhergesagt, heile Kopie gruen`:
  - heil: Exit 0, 0 rot.
  - **M1 löscht nichts** (`.eq("category", "keine")`): Exit 1, 38 rot. Darunter `freigabeZuruecknehmen S1 detail → …` (meldet „bestand schon nicht mehr“), `nachher: S1/S2 liest von A … nicht mehr`, `A cycle_access_grants: keine mehr`, `Protokoll A …`, `Lader als A nachher`.
  - **M2 ohne Spielerfilter** (löscht auch für B): Exit 1, 14 rot, nur bei B. Je Sperrart `nachher: S1 liest von B checkins/symptome/eigene/blutung/settings/freigaben wie vorher` (2 → 0 usw.) und `B cycle_access_grants unveraendert – 3 → 1`.
  - **M3 falsche Spielerin** (`.neq("player_id", playerId)`: löscht nur bei anderen): Exit 1, 48 rot. A liest weiter, B verliert, `freigabeZuruecknehmen S2 detail`, `Protokoll A`.
  - **M4 ohne Protokoll:** Exit 1, 2 rot. `Protokoll A … 0 neue Zeilen, erwartet 4` je Sperrart.
  - **M5 VBG bleibt an:** Exit 1, 6 rot. `VBG zweimal`, `A cycle_settings: VBG aus … nachher true`, `Lader als A nachher … vbg true`.
  - **M6 VBG für die ganze Mannschaft** (falsche Spielerin bei VBG, auf die Wegwerf-Mannschaft begrenzt, damit keine Demo-Spielerin getroffen wird): Exit 1, 2 rot. Rot ist nur `B cycle_settings unveraendert` je Sperrart; keine Betreuersicht fängt das.
  - Ausgaben je Fassung: `<scratch>/gegenproben/<name>.aus.txt`, die verdorbenen Fassungen daneben (`<name>.ts`).
- **Abbruch** (`<scratch>/abbruch.mjs`): SIGINT nach 1,5 s und 5 s, SIGTERM nach 3 s und 7 s. Jeder Lauf lief beim Signal noch und endete mit Exit 2. Beim Signal standen bis zu 4 Konten, 1 Mannschaft und 1 Verein; danach `{"konten":0,"teams":0,"clubs":0}`. Beim 1,5-s-Lauf war das Konto beim Signal noch im Entstehen („1 Wegwerfkonten geloescht“).
- **Nebenwirkung auf den Stack** (`<scratch>/auto-revoke.mjs`, nach allen Läufen): `cycle_access_log` hat grant 0, revoke 0, auto_revoke 0 Zeilen; `cycle_access_grants` hat 7 Zeilen (Demo). Der Auslöser aus 0133 hat bei keinem Lauf eine Freigabe gelöscht, und die Probe hinterlässt keine Protokollzeile. Ob es vor dem ersten Lauf auch 7 Freigaben waren, habe ich nicht gezählt; jedes Löschen durch den Auslöser stünde aber als `auto_revoke` im Protokoll.
- `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` (einmal, am Ende) → `OK – 1185 Proben`, Exit 0. Ausgabe: `<scratch>/angriffe.aus.txt`.
- `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs` (einmal, am Ende) → Exit 0, 639 Zeilen, `Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt.` Ausgabe: `<scratch>/pruefe.aus.txt`.
- `node scripts/check.mjs -q` → `GRUEN – tsc und 145 Testskripte (813.9 s)`, Exit 0. Er lief vor der letzten Änderung, die nur den Kopfkommentar der Probe betraf. Die Probe selbst ist kein Teil von `check.mjs`.
- Kein `supabase db reset`, keine Migration eingespielt. Die Läufe nacheinander, nie parallel.

Nicht gemessen (benannt):
- Next selbst: der echte Cookie-Speicher, Middleware, Seite und Komponente. Das ist Sache von device; die Probe ersetzt `next/headers` durch die Cookies, die `@supabase/ssr` schreibt.
- Ein deaktiviertes Konto nach Ablauf seines Tokens (lokal 3600 s): gefahren nur mit frischem Token.
- Der VBG-Export selbst: gemessen ist das Feld `cycle_settings.vbg_export_ok`, das er liest.
- Die echte Datenbank: Rechte von `service_role` dort nach der Abfrage im Fahrplan (Plan, Documentation).
- Eine Eingabe mit fremder Kennung, die die Aktion auswerten würde: prüft der Syntaxbaum in `test-zuruecknehmen.mjs`. Die Probe zeigt nur, dass zusätzliche Felder nichts bewirken.
- Eine Gegenprobe an Aktionen oder Lader (nur der Kern wurde verdorben, wie im Auftrag); dort decken `test-zuruecknehmen.mjs` und `test-zugang-gesperrt.mjs` ab.

Questions raised:
- Keine Frage an den Lead nötig gewesen.
- Datenschutz, zur Kenntnis: Die Probe legt nur synthetische Zyklusdaten an Wegwerfkonten an und gibt nur Zahlen, Status, Codes und die Meldungstexte der Aktionen aus, nie Zeileninhalte, Token oder Cookies. Die Gegenproben-Ausgaben im Scratch enthalten dasselbe.
- Vorschläge für Beads (Schreiben ist Sache des Leads):
  - **h**, `Files: scripts/sicherheit/zuruecknehmen.mjs, scripts/sicherheit/zugang.mjs, .github/workflows/ci.yml`: Die beiden HTTP-Proben laufen nur von Hand, weder in `angriffe.mjs` noch in der CI (Job `datenbank` hat einen frischen Stack). Eine Änderung an 0168/0169 oder am Kern fällt dort nicht auf. Größe S. Grund: heute kein erreichbarer Fehler, nur eine Kontrolle, die stärker sein könnte.
  - Für docs: Die Probe in den Fahrplan vor dem großen Update aufnehmen, neben `zugang.mjs` (lokal, vor dem Merge nach `main`).

Blockers: none

Blocked tool calls: none. Ein einziger Aufruf scheiterte: `orca orchestration task-update` als Werkzeug ohne Bash (kein solches Werkzeug). Das war mein Fehler im Aufruf, keine Sperre; danach über Bash ausgeführt.

Leftovers:
- Im Worktree: nur `scripts/sicherheit/zuruecknehmen.mjs` (neu, ungetrackt; `git status --short` zeigt genau diese Zeile).
- Im Scratch `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-e3y-freigaben-zuruecknehmen/storage/`: `gegenproben.mjs`, `gegenproben/` (6 verdorbene Kernfassungen, eine heile Kopie und je eine Ausgabe), `abbruch.mjs`, `auto-revoke.mjs`, `angriffe.aus.txt`, `pruefe.aus.txt`, `check.aus.txt`, dieser Bericht.
- Auf dem Stack: keine Wegwerfkonten, -Mannschaften oder -Vereine (zuletzt gezählt: 0/0/0).

#### frontend 1
## Frontend report — ath-e3y (Durchgang 1)

Did:
- **Seite** `src/app/expired/page.tsx`: jetzt `async`, ruft `freigabenZumZuruecknehmen()` (Lader von backend). Drei Zustände:
  1. keine Sitzung oder nichts freigegeben → Markup **byte-gleich** zu vorher (Beleg unten);
  2. Freigaben da → „Deine Freigaben“ unter dem vorhandenen Text, über „Abmelden“;
  3. Lesen gescheitert → Überschrift „Deine Freigaben“ und ein Satz „Deine Freigaben konnten gerade nicht geladen werden.“ Nie wie „nichts freigegeben“.
  - `py-8` an `<main>` nur, wenn der Abschnitt da ist (sonst bliebe die Klasse leer; ein Leerzeichen hätte das Markup von Zustand 1 verändert, das hat der erste Vergleich gefangen).
  - Das Bauteil wird bei „gelesen“ auch ohne Freigaben eingebunden und zeichnet dann nichts: Sonst verschwände eine Meldung der letzten Rücknahme („Protokoll fehlt“) mit der Seite, sobald der Server neu liefert.
- **Neue Client-Komponente** `src/components/cycle/FreigabenZuruecknehmen.tsx` (Anordnung A „Stapel“, siehe unten): je Person Name (`font-medium`) und Rolle, darunter je Kategorie eine ganze Zeile „Detaildaten zurücknehmen“ (`btn-secondary`, 52 px hoch, volle Breite); am Ende „Ampelstatus für den VBG-Export“ mit „Zurücknehmen“. Trennung nur durch Haarlinien, kein Kasten im Kasten, keine Großbuchstaben, keine Erklärabsätze, keine Akzentfarbe. `name: null` → „Name nicht geladen“ (Wortlaut der Zyklus-Seite), `rolle: null` → „Rolle unbekannt“. `vielleichtMehr` → ein Satz „Weitere Freigaben erscheinen, sobald du diese zurückgenommen hast.“
  - **Nicht optimistisch:** Der Eintrag verschwindet erst, wenn die Aktion `ok` meldet (`useActionResult({ still: true })`: Misserfolg und „Ergebnis unbekannt“ zeigen eine Meldung und lesen die Seite neu; Erfolg mit `hinweis` erscheint als Hinweis, nicht als Fehler). Für Bildschirmleser sagt ein `role="status"` die Antwort an; der Fokus geht auf die Überschrift, damit ein Enter nicht den nachgerückten Eintrag trifft.
  - **Doppeltippen trifft nie den nächsten Eintrag:** Jeder Knopf ist `disabled`, solange eine Rücknahme läuft, und `NACHLAUF_MS = 700` nach dem Verschwinden; dazu eine Referenz, die auch zwei Tippen im selben Takt fängt, und `touch-manipulation`.
- **Gemeinsame Stelle** `src/components/cycle/freigabeTexte.ts` (neu): `ROLE_LABEL`, `KATEGORIE_LABEL`. `CycleAccessManager.tsx` importiert sie statt eigener Kopien; sonst keine Änderung dort (`git diff` zeigt nur Kopf, zwei Konstanten, Import).
- **Budget** `scripts/ladezeit/budget.json`, nur die Zeile `/expired`: 0/0/0 → `runden 1, abfragen 2, ohneRiegel 0`. Gemessen mit `node scripts/test-ladezeit.mjs --liste` (nicht aus dem Plan kopiert): `1  2  0  /expired`. Dieselbe Zahl wie backend. Echte Netzrunden sind 2, weil `auth.getUser()` nicht gezählt wird (backend hat das als h-Vorschlag).
- **Prototyp** `docs/prototypen/expired-freigaben-varianten.html` (statisch, nur Dunkel, nur erfundene Namen, Werte der App aus `globals.css`): drei Anordnungen nebeneinander auf 375 px, umschaltbar auf sechs Zustände (Mit Freigaben, Grenzfälle, Nur VBG, Ein Eintrag, Lesen gescheitert, Nichts), Schalter „Tipp-Sperre an/aus“. Alles antippbar (0,4 s Wartezeit wie vom Server).

Die drei Anordnungen (Gate B zeigt HG alle):
- **A · Stapel** (gebaut): ganze Zeile je Kategorie unter dem Namen. Verhalten: Eintrag verschwindet nach Bestätigung, Tipp-Sperre. Ein Wort je Handlung, größte Ziele (52 × 309 px), ruhig; am längsten (Grenzfall mit 7 Einträgen: Abschnitt 735 px, Karte 1 025 px, die Seite scrollt).
- **B · Eine Zeile je Freigabe**: flache Liste, links Kategorie und „Name · Rolle“, rechts „Zurücknehmen“ (48 × 138 px). Verhalten: **Eintrag bleibt stehen, durchgestrichen, „Zurückgenommen“**, nichts rückt nach. Am kürzesten (Grenzfall: Abschnitt 575 px), aber Name und „Zurücknehmen“ wiederholen sich: 45 Wörter im Grenzfall gegen 30 bei A; der Name bricht in 2 Zeilen um.
- **C · Raster**: je Person eine Reihe mit drei festen Plätzen, Kachel „Detaildaten ×“ (56 × 98 px). Verhalten: Platz wird leer, Nachbarn bleiben; die Person geht erst nach 0,5 s, wenn alle Plätze leer sind. Kompakt (Abschnitt 575 px), aber „Kontrazeptiva“ füllt die Kachel bis zum Rand (erste Fassung brach mitten im Wort: eine Überarbeitung nachgezogen), das „×“ sagt nicht „zurücknehmen“, und der VBG-Eintrag fällt aus dem Raster.

Meine Empfehlung: **A**. Zu der offenen Frage (verschwinden oder markiert stehen bleiben): B zeigt die ruhigste Lösung gegen das Nachrücken, kostet aber mehr Platz und Wörter und lässt zurückgenommene Zeilen als „Reste“ stehen, bis neu geladen wird; bei A löst die Tipp-Sperre dasselbe Problem ohne Rest. Folgt HG B, ändert sich die Komponente an einer Stelle (Zeile statt `filter`). Ich habe dem `design-kritiker` nicht gefolgt, er war per Auftrag ausgenommen; die Wahl beruht auf meinen Messungen und Bildern.

Why:
- A trägt den Plan („je Person Name und Rolle, je Kategorie ein Knopf ‚… zurücknehmen‘“) wörtlich und braucht keine neue Bildsprache. Die Texte stehen nur noch einmal (Satz 1). Das Nachrücken ist ein echter Fehlerweg (Prototyp, siehe Evidence), also gehört die Sperre in den Entwurf und nicht in eine Nachbesserung.
- Keine Reibung („gedrückt halten“, design-system 1b) beim Zurücknehmen: Es ist die sichere Richtung (nimmt der App etwas, gibt nichts frei), und auf `/expired` kann man danach nichts mehr freigeben. Hier wäre eine zweite Tipp-Stufe nur Last.
- Kein Pfeil, kein Zähler, keine Meldung bei Erfolg: Das Verschwinden ist die Antwort (design-system 1d: nichts Optimistisches an Freigaben, aber auch kein Lärm).

Evidence:
- **Zyklus-Seite unverändert** (Rendern, nicht Lesen): `render-zyklus.cjs` (Scratch) rendert `CycleAccessManager` mit fünf Eingaben (mit/ohne Freigaben, ohne Staff, mit „fremden“, fremde ohne Freigaben; alle Rollen inkl. unbekannter) zu statischem Markup. `zyklus-vorher.html` (Stand dcd142f) und `zyklus-nachher.html`: `cmp` → gleich, 20 278 Zeichen beide. **Gegenprobe:** Beschriftung „Insights“ → „Insight“ in `freigabeTexte.ts`: `cmp` → verschieden (Zeichen 15 079, 20 274 Zeichen), danach zurückgesetzt. Grenze: Es ist das Markup der Komponente, nicht die Seite im Browser; ein aktives Athletenkonto gab es auf dem Stack nicht (beide Athletenkonten sind abgelaufen), daher kein Bild der echten Zyklus-Seite. Dieselben Klassen und dasselbe CSS ergeben dasselbe Bild.
- **`/expired` ohne Freigaben wie heute:** Konto `athlet` (keine Freigaben), iPhone SE, vor dem Umbau und nach dem Umbau, `<main>` per `outerHTML`: `cmp` → gleich (885 Zeichen). Auch `athletin` nach der letzten Rücknahme, nach Neuladen: gleich demselben Stand. Die PNGs sind nicht byte-gleich (zwei Läufe desselben Codes unterscheiden sich schon, Hintergrundeffekt), deshalb zählt das Markup.
- **Prototyp gemessen** (`proto-messen.mjs`, `scripts/ui/kritik.mjs`-Zahlen, 6 Zustände × 3 Varianten, 375 px): Schriftgrößen überall 14/16/24 px; Kontrast 0 Befunde; abgeschnitten 0; verdeckt 0; Befunde-Liste leer in allen 18 Fällen; kleinste Ziele A 52 × 309, B 48 × 138, C 56 × 98 px. Gegenprobe der Messung nicht neu gefahren (Werkzeug hat seine eigene Gegenprobe `test-design-kritik.mjs`, läuft in `check.mjs`).
- **Doppeltippen, Prototyp** (`proto-doppeltipp.mjs`: tippen, nach der Antwort sofort noch einmal an dieselbe Stelle): A mit Sperre 1 zurückgenommen, **A ohne Sperre 2**, B 1, C 1. Die Sperre kann also scheitern.
- **Doppeltippen, echte Seite** (`taps.mjs`, Konto `athletin`, iPhone SE, echtes Touch): zweites Tippen 60 ms nach dem ersten, danach ein drittes 16 ms nach dem Verschwinden des Eintrags (nach 753 ms), beide an dieselbe Stelle. Ergebnis: `["Kontrazeptiva …","Insights …","Zurücknehmen"]`, also nur „Detaildaten“ weg. **Nicht gefahren:** die Gegenprobe an der echten Komponente (`NACHLAUF_MS = 0`, erwartet zwei weg), weil der Zustand danach verbraucht war. Der Lead kann auf Wunsch neu aufsetzen; ich mache sie dann in einem Durchgang.
- **Echte Rücknahmen** (letzte Schritte, nach den Layoutprüfungen): Start 4 Knöpfe → nach Doppeltippen 3 → Neuladen 3 (gleicher Stand) → nach Kontrazeptiva 2 → nach Insights 1 → nach VBG 0 → Neuladen: Seite wie heute. Konsole: keine Fehler. Das ist Device-Schritt 1 bis 5 aus dem Plan (ohne Gewähr für das iPhone mit Safari). Nicht gefahren: Schritt 6 bis 8 (Athlet ohne Freigaben ist mit dem Markupvergleich belegt; Weg `/training/zyklus` und deaktivierte Konten gehören dem device-Durchgang).
- **Lesen gescheitert, echt erzwungen:** Dev-Server mit ungültigem Dienstschlüssel (`scripts/stack-env.sh sh -c 'SUPABASE_SERVICE_ROLE_KEY=ungueltig exec npm run dev -- -p 3111'`, danach wieder normal): `athletin` meldet sich an (Anmeldedienst geht), Seite zeigt „Deine Freigaben konnten gerade nicht geladen werden.“, Bild `expired-lesefehler.png`. Nicht wie „nichts freigegeben“.
- **Gemessen am echten Bild** (`scripts/ui/pruefe.mjs --basis http://localhost:3111 --rolle athletin --seite /expired`, iPhone 15, SE, Pixel): Überlauf 0, außerhalb 0, abgeschnitten 0, Überlappung 0, Kleinschrift 0, JS-Fehler 0. Ein Befund je Gerät: Tippfläche „Abmelden“ 111 × 42 px (< 44; **besteht schon heute**, `btn-secondary`), axe: `meta-viewport` (Zoomsperre, bekannter Befund aus design-system 3). Meine Knöpfe: 52 px.
- **Längster Name** (`langname.mjs`, Anzeige im DOM geändert, nichts gespeichert): „Maximilian Oberhuber-Stein“ und ein 46 Zeichen langer Name ohne Leerzeichen bei 375 und bei 320 px: Dokumentbreite = Fensterbreite, Name bricht um (24 → 48 px hoch), keine Verschiebung nach rechts.
- `npx tsc --noEmit` → ohne Ausgabe. `npx next build` → grün; `/expired` 1,72 kB, First Load JS 93,4 kB (vorher nicht gemessen, kein Vorher-Build gefahren). `node scripts/check.mjs -q` → `GRUEN – tsc und 145 Testskripte (654.7 s)`, Exit 0, nach dem letzten Codestand. Darin `test-design.mjs` (Ratsche: keine neue `text-[…px]`), `test-ladezeit.mjs` (Budget), `test-zugang-gesperrt.mjs` (Schleifenprüfung erfasst die neue Komponente, weil sie die Aktionen importiert).
- **`npx next lint` nicht gelaufen:** Das Projekt hat keine ESLint-Konfiguration; `next lint` fragt interaktiv nach einer (Abbruch, es wurde nichts angelegt, `git status` geprüft). Das steht auch in der Rollentabelle des Profils als Prüfung; sie ist faktisch nicht eingerichtet.

Questions raised:
- Verschwinden oder stehen bleiben? Ich baue A (Eintrag verschwindet) mit Tipp-Sperre, wie vom Lead verlangt; B zeigt die Alternative. → HG entscheidet bei Gate B.
- Ob `/expired` ein `loading.tsx` braucht (Skill `ladezeit`: jede Seite mit Datenzugriff). Keines gebaut: Die Karte hätte dann eine zweite Fassung von Kopf und Text (CLAUDE.md Satz 1), und die Seite wartet nur auf `getUser` und eine Runde. → Frage an den Lead, ob nachgezogen werden soll.
- Datenschutz, zur Kenntnis: Die Komponente zeigt Name und Rolle der Betreuer, denen die angemeldete Person selbst etwas freigegeben hat, sonst nichts; die Kennung stammt nicht aus der Komponente. Meine Screenshots und der Prototyp enthalten nur lokale Demo- bzw. erfundene Namen, keine Gesundheitswerte.
- Vorschläge für Beads (Schreiben ist Sache des Leads):
  - **h**, `Files: src/app/expired/page.tsx`, Größe S: „Abmelden“ ist 42 px hoch (unter 44), Befund von `pruefe.mjs` auf allen drei Handygeräten. Nicht angefasst, weil Zustand 1 aussehen soll wie heute; ath-mwd nennt dieselbe Seite.
  - **h**, `Files: src/components/cycle/FreigabenZuruecknehmen.tsx, src/app/globals.css`, Größe S: `btn-secondary` hat `hover:` ohne `@media (hover: hover)`; nach dem Tippen auf dem Handy steht der nachgerückte Knopf violett umrandet (Bild `tap-2-nach-doppeltippen.png`). Regel steht in design-system 3.

Blockers: none

Blocked tool calls: none. (`npx next lint` fragte interaktiv nach einer Konfiguration und endete ohne Ausgabe; das ist keine Sperre, sondern fehlende Einrichtung. `node scripts/ui/pruefe.mjs --help` kennt keine Hilfe und lief mit Vorgabe `localhost:3000` ins Leere: keine Wirkung, kein Server dort.)

Leftovers:
- Im Worktree geändert oder neu: `scripts/ladezeit/budget.json` (eine Zeile), `src/app/expired/page.tsx`, `src/components/cycle/CycleAccessManager.tsx`; neu: `docs/prototypen/expired-freigaben-varianten.html`, `src/components/cycle/FreigabenZuruecknehmen.tsx`, `src/components/cycle/freigabeTexte.ts`. Nichts committet.
- Von meinen Prüfungen erzeugt, ignoriert von git: `.lokal/ui/` (Bericht und Bilder von `pruefe.mjs`), `.next` (Build und Dev). Nicht entfernt.
- Zustand des Stacks: Konto `athletin` hat jetzt **keine** Freigaben mehr und `vbg_export_ok = false` (echte Rücknahmen). Für eine Wiederholung muss der Lead neu aufsetzen. Mein Dev-Server ist gestoppt, Port 3111 frei, nichts läuft.

Welche Bilder was zeigen (alle im Scratch `…/frontend/`):
- `proto-a|b|c-voll.png`, `proto-a|b|c-grenz.png`, `proto-a|b|c-fehler.png`: die drei Anordnungen, Zustand „Mit Freigaben“ (2 Personen + VBG), „Grenzfälle“ (längster Name, Name und Rolle fehlen, 7 Einträge) und „Lesen gescheitert“.
- `expired-vorher-athlet.png` / `expired-nachher-athlet.png` (+ `.html`): `/expired` ohne Freigaben vor und nach dem Umbau (Markup gleich).
- `expired-vorher-athletin.png`: Seite vor dem Umbau, Konto mit Freigaben (zeigt noch keine). `expired-nachher-athletin.png`: dasselbe Konto danach, mit „Deine Freigaben“ (iPhone SE).
- `expired-lesefehler.png`: Zustand 3 mit erzwungenem Fehler.
- `langname-se375.png`, `langname-klein320.png`: längster Name bei 375 und 320 px.
- `tap-1-start.png`, `tap-2-nach-doppeltippen.png`, `tap-4-nach-Kontrazeptiva.png`, `tap-4-nach-Insights.png`, `tap-4-nach-Zurcknehmen.png`: die echten Rücknahmen Schritt für Schritt.
- `zyklus-vorher.html`, `zyklus-nachher.html`, `zyklus-kaputt.html` (Gegenprobe): Markup der Zyklus-Komponente.
- Skripte: `render-zyklus.cjs`, `stub-actions.cjs`, `proto-messen.mjs`, `proto-doppeltipp.mjs`, `sehen.mjs`, `langname.mjs`, `taps.mjs`.

#### critical 1 (Diff)
## Critical review — ath-e3y
Reviewing: diff `4875223...5e62b4d` (HEAD 5e62b4db6590ce465cb3ae8d2c432af17c6ffedb), depth deep, round 1
Verdict: concerns

Kurz: Die Sperren halten. Die Kennung kommt nur aus der Sitzung, keine Eingabe trifft eine fremde Zeile, nichts gibt frei, und `setCycleAccess` sowie die Zurücknahme der VBG-Freigabe verhalten sich wie vorher. Alle neun Planbefunde c1-1 bis c1-9 sind im Code erfüllt. Ein Befund betrifft die Komponente: Ein Eintrag kann ohne Bestätigung verschwinden, wenn die Sitzung während der offenen Seite endet. Er ist PLAUSIBLE und aus dem Quelltext von Next hergeleitet, nicht gefahren; ein device-Schritt klärt ihn. Dazu kommen drei h-Befunde im Diff.

Findings:
  - `src/components/cycle/FreigabenZuruecknehmen.tsx:82-89` (mit `src/components/useActionResult.ts:122`) — Problem: Die Komponente behandelt jedes `res.ok` als bestätigte Rücknahme. `useActionResult` macht aus einer **leeren** Antwort der Aktion (`res == null`) aber `{ ok: true, message: "" }`, gedacht für eine Umleitung aus der Aktion. Dann setzt die Komponente den Eintrag auf `weg`. Er verschwindet, obwohl nichts gelöscht wurde. Es gibt keine Meldung und kein Neuladen (`router.refresh()` läuft nur bei Misserfolg). Damit ist „ein Eintrag verschwindet nie ohne Bestätigung“ verletzt. · Trigger: Die Sitzung endet, während `/expired` offen ist. Das ist genau das Fenster aus c1-4: Bei einer deaktivierten Athletin läuft das Zugangstoken ab, oder sie meldet sich in einem zweiten Tab ab. Dann tippt sie „… zurücknehmen“. Die Middleware (`src/lib/supabase/middleware.ts:107-111`, Matcher deckt jeden POST ab) leitet den Aufruf der Aktion mit 307 auf `/login`. Für `/login` gibt es diese Aktion nicht, also rendert Next die Not-found-Seite als HTML (`node_modules/next/dist/server/app-render/app-render.js:916-925`). Der Client sieht keine Flight-Antwort und löst mit `undefined` auf (`server-action-reducer.js:89-92, 114-115`, Next 14.2.35). Die Athletin hält die Freigabe für zurückgenommen, der Betreuer liest weiter. Nach einem Neuladen landet sie auf `/login`, wo die Anmeldesperre greift, und sieht den Irrtum nie. Hergeleitet aus dem Quelltext, nicht gefahren: ob der Browser die 307 samt `Next-Action`-Kopfzeile so weiterreicht, habe ich nicht gemessen. · Fix: In `zuruecknehmen()` nur `res.ok && res.message !== ""` als Bestätigung nehmen; beide Aktionen geben bei Erfolg immer einen Text zurück. Sonst den Eintrag stehen lassen, „Ergebnis unbekannt“ zeigen und `router.refresh()` rufen, was dann richtig auf `/login` führt. Den Hook nicht ändern, andere `still`-Aufrufer verlassen sich auf das Verhalten bei Umleitungen. Device-Schritt dazu: als abgelaufene Athletin `/expired` in Tab 1 öffnen, in Tab 2 abmelden, in Tab 1 eine Freigabe zurücknehmen. Erwartet: Der Eintrag bleibt oder die Seite geht auf `/login`; danach mit dem Dienstzugang prüfen, dass die Freigabe noch steht. · Owner: frontend · Class: a — eine deaktivierte Athletin am Ende ihres Fensters bekommt angezeigt, ihre Freigabe sei weg, während der Betreuer weiter ihre Zyklusdaten liest (nach dem Merge erreichbar). · Verdict: PLAUSIBLE · In diff: yes

  - `src/components/cycle/FreigabenZuruecknehmen.tsx:84-88` — Problem: Bei Misserfolg gibt die Komponente die Sperre sofort frei (`gesperrt.current = false`), während `run` die Seite neu liest (`router.refresh()`). Bei „Ergebnis unbekannt“ kann die Löschung aber geklappt haben. Dann verschwindet der Eintrag mit dem Neuladen, und der nächste rückt nach, ohne die Sperre `NACHLAUF_MS`. Ein Doppeltippen trifft ihn nicht, das zweite Tippen fällt in den laufenden Aufruf. Ein bewusstes zweites Tippen zum Wiederholen trifft ihn aber, wenn das Neuladen kurz davor eintrifft. · Trigger: Die Antwort aufs Löschen geht verloren (`code: ""` oder 5xx-Gateway), die Athletin liest „Ergebnis unbekannt“ und tippt auf dieselbe Stelle, um es noch einmal zu versuchen. · Fix: Die Sperre nicht an die eigene Antwort binden, sondern an das Nachrücken: Ein `useEffect` auf die Liste der sichtbaren Schlüssel setzt `NACHLAUF_MS`, sobald ein Eintrag oberhalb eines anderen wegfällt, egal ob durch Bestätigung, Neuladen oder neue Daten der Seite. Oder einfacher: Auch bei Misserfolg `NACHLAUF_MS` halten. · Owner: frontend · Class: h — braucht verlorene Antwort, tatsächliche Löschung und ein genau getimtes zweites Tippen, und es trifft nur eine weitere eigene Freigabe (die sichere Richtung). · In diff: yes

  - `src/components/cycle/CycleAccessManager.tsx:119-125` — Problem: Die Toggles auf der Zyklus-Seite schreiben „Detaildaten“, „Kontrazeptiva“ und „Insights“ weiter als feste Texte. Der Plan verlangte, die Kategorienamen „nicht ein zweites Mal“ hinzuschreiben. frontend 1 schreibt „importiert sie statt eigener Kopien“, aber nur `ROLE_LABEL` und der Block „Nicht mehr in deiner Mannschaft“ lesen `freigabeTexte.ts`. Familie „halb umgestellt“. Dazu ist `type Category` (Z. 14) eine Kopie von `FreigabeKategorie`. · Trigger: Jemand ändert eine Beschriftung in `freigabeTexte.ts`, und die Toggles der Zyklus-Seite zeigen weiter das alte Wort. · Fix: `label={KATEGORIE_LABEL.detail}` usw. (oder über `FREIGABE_KATEGORIEN` schleifen) und `Category` durch `FreigabeKategorie` ersetzen. Das Markup bleibt byte-gleich; frontends `render-zyklus.cjs` belegt es mit einem `cmp`. · Owner: frontend · Class: h — heute gleicher Wortlaut, keine sichtbare Abweichung. · In diff: yes (Datei im Diff, Zeilen nicht)

  - `src/app/training/zyklus/actions.ts:63-82` — Problem: Der Diff baut den Freigabe-Zweig von `setCycleAccess` um. Das Protokoll `grant` wandert aus dem gemeinsamen Schluss in den Zweig, und aus `input.on ? "grant" : "revoke"` wird `"grant"`. Keine Prüfung hält diesen Zweig fest. Der Charakterisierungstest deckt mit Absicht nur `on: false` ab, `test-zuruecknehmen.mjs` lädt die Datei nicht, und `angriffe.mjs` prüft nur SQL. Gelesen ist der Umbau gleichwertig, gleiche Reihenfolge und gleicher Wurf. Belegt hat das keine Kontrolle (Mutation unten: grün). · Trigger: Eine spätere Änderung im Zweig schreibt `revoke` oder lässt den Eintrag weg, und `check.mjs` bleibt grün. · Fix: Einen Fall `on: true` in **einer anderen** Datei, nicht im Charakterisierungstest, der unverändert bleiben muss. Etwa in `test-zuruecknehmen.mjs` mit derselben Zustands-Attrappe: Freigabe neu → genau ein `grant`; schon vorhanden (`ignoreDuplicates`) → Verhalten festhalten; Protokoll scheitert → Wurf. · Owner: backend · Class: h — heute nach Lesart gleichwertig, nur eine fehlende Kontrolle. · In diff: yes

  - `src/app/expired/page.tsx:52-61` — Problem: Plan Frontend, Zustand 1: „nichts freigegeben, keine Sitzung **oder kein Athlet**: Seite sieht aus wie heute“. Der Lader kennt die Rolle nicht. Scheitert das Lesen oder der Anmeldedienst, zeigt `/expired` auch einem gesperrten Betreuer „Deine Freigaben konnten gerade nicht geladen werden.“, obwohl Betreuer nie Freigaben haben. Im Normalfall ist die Seite für Betreuer byte-gleich wie vorher (0 Zeilen → Bauteil `null`, kein `py-8`). · Trigger: Ein abgelaufenes Betreuerkonto öffnet `/expired`, während der Dienstschlüssel oder das Netz zur Datenbank stört. · Fix: Entweder hinnehmen und im Plan festhalten, dass Zustand 3 auch Betreuer trifft: Bei einem Fehler des Anmeldedienstes ist die Rolle ohnehin nicht zu wissen. Oder bei Sitzung `da` die Rolle in derselben Runde mitlesen und für Nicht-Spieler Zustand 1 zeigen, was eine Abfrage mehr kostet und das Budget ändert. Entscheidung des Leads. · Owner: lead, frontend · Class: h — nur im Fehlerfall, ein falscher Satz ohne Datenfolge. · In diff: yes

Class closed: n/a

Evidence:
- **Punkt 1, `FreigabenZuruecknehmen.tsx`** (ganz gelesen, dazu `useActionResult.ts`, `Feedback.tsx:51-76`):
  - Doppeltippen: Das erste Tippen setzt `gesperrt.current` synchron, jedes weitere Tippen während `run` kehrt in Z. 78 zurück. Nach Erfolg bleibt die Referenz `NACHLAUF_MS = 700` gesetzt. `setLaeuft(null)` und `setNachlauf(true)` stehen nach demselben `await` und werden in React 18 zusammen gerendert, also gibt es keinen Takt, in dem `disabled` falsch wäre. Bei Misserfolg bleibt der Eintrag stehen, ein zweites Tippen trifft also denselben Eintrag. Ausnahme ist das Neuladen, Befund 2.
  - Verschwinden ohne Bestätigung: nur über die leere Antwort, Befund 1. Sonst erst nach `res.ok` mit Text.
  - Misserfolg: `setMsg({ok:false})` → `SchliessbareMeldung` mit `role="alert"`, dazu `router.refresh()`.
  - Ergebnis unbekannt: Ein Wurf wird zu `ERGEBNIS_UNBEKANNT` mit Neuladen. „Ergebnis unbekannt …“ von `schreibAktion` kommt als `ok:false` zurück (`actionGuard.ts:328`) und wird gezeigt.
  - Protokolleintrag fehlt: `ok:true, hinweis:true` → `useActionResult.ts:128-129` → Feedback vom Typ „hinweis“. Beim letzten Eintrag hält `!meldung` (Z. 111) den Abschnitt offen.
  - Neue Daten der Seite, während die Sperre läuft: `weg` ist eine Menge von Schlüsseln, und das Filtern ist idempotent. Liefert `revalidatePath` die neuen Props mit der Antwort oder kurz davor, ist der Eintrag ohnehin weg, und die Sperre steht über `laeuft !== null` bzw. die Referenz. Ein Eintrag, der in den neuen Props wieder auftauchte, bliebe durch `weg` verborgen. Das ist auf `/expired` nicht erreichbar, denn dort gibt niemand frei.
  - Nebenbei, ohne Befund: Nach der letzten Rücknahme ohne Meldung verschwindet die Überschrift, auf der der Fokus liegt, und der Fokus fällt auf `body`.
- **Punkt 2, `page.tsx`**:
  - `nicht-lesbar` → eigener Abschnitt mit Satz, nie das leere Bauteil.
  - `keine-sitzung` → nichts.
  - `gelesen` ohne Einträge → Bauteil `null`, `main` ohne `py-8`. frontend 1 hat das Markup verglichen (885 Zeichen, `cmp` gleich).
  - Betreuer: Der Lader fragt `player_id = <Betreuer-Kennung>` ab, das ergibt 0 Zeilen → wie vorher. Ausnahme ist der Fehlerfall, Befund 5.
  - Keine Schleife: Die Seite ruft keinen Wächter, kein `redirect`, kein `.from(`.
  - `createClient().setAll` schluckt den Cookie-Fehler in Server-Komponenten (`lib/supabase/server.ts:19-27`), also wird ein Erneuern im Lader nicht fälschlich zu „nicht lesbar“.
- **Punkt 3, Texte**: `grep` über `src` nach den Kategorienamen und `ROLE_LABEL`. Die einzige verbliebene Kopie im Aufrufer sind die Toggles, Befund 3. `ROLE_LABELS` in `components/akte/InjuryDetailView.tsx:69` und die Rollentexte in `admin/layout.tsx:49` und `admin/players/actions.ts:183` sind ältere, eigene Tabellen außerhalb des Plans; nicht als Befund gezählt. Zyklus-Seite unverändert: belegt durch frontends Rendervergleich mit Gegenprobe; die beiden Zeilen im Diff von `CycleAccessManager` sind nur Import und Entfernen der Konstanten.
- **Punkt 4, Charakterisierungstest**:
  - `git show --stat 45e2cb4` → nur `scripts/test-zyklus-zuruecknehmen-vorher.mjs`, 344 Zeilen.
  - `git diff --stat 45e2cb4 HEAD -- scripts/test-zyklus-zuruecknehmen-vorher.mjs` → leer.
  - Der Test lädt die echte `actions.ts` und damit den echten Kern (`@/lib/cycle/zuruecknehmen` ist nicht ersetzt). Er schützt also den neuen Weg.
  - Mutationen auf einer Kopie (s. u.): M-A und M-B rot, M-C grün (Befund 4).
- **Punkt 5, c1-1 bis c1-9**:
  - c1-1: Der Kern wirft, die Aufrufer hüllen selbst. `setCycleAccess` übersetzt `NichtZurueckgenommen` in die rohe Meldung und wirft bei `ProtokollFehlt` `ursache`, also den alten Fehler aus `mussKlappen`, der immer wirft (`lib/db/schreiben.ts:57-62`). Der Test steht allein im Commit davor.
  - c1-2: Die Schleifenprüfung erfasst Kern, Lader, Aktionen und jeden Importeur, mit sechs kaputten Fassungen. Alle exportierten Wächter in `lib/auth.ts` beginnen mit `require`, also deckt der reguläre Ausdruck sie.
  - c1-3: `budget.json` ändert nur `/expired`, auf 1/2/0, gemessen von backend und frontend. `.limit(300)` steht im Lader, beide Abfragen in einem `Promise.all`.
  - c1-4: Device-Schritt 8 steht im Plan, die Doku folgt bei close-task. Der Rest ist Bead ath-yrj.
  - c1-5: Die Probe ruft die echten Aktionen mit Cookies, die `@supabase/ssr` geschrieben hat, und kein eigenes `.delete(` beim Zurücknehmen (`grep`: nur `glas.delete` für Cookies). Die Tabellen je Kategorie sind wie im Plan.
  - c1-6: `sitzungAus` gibt nur bei `AuthSessionMissingError` oder `user == null` „keine“ zurück. Gegenprobe G3 vorhanden.
  - c1-7: `vbgZuruecknehmen` macht `update … eq(vbg_export_ok, true)` mit `.select()`, ohne `upsert`, und `setVbgExportConsent(false)` ruft es.
  - c1-8: G1 und G2 vorhanden.
  - c1-9: Es gibt `freigabenLesen(client, playerId)`.
- **Plan-Punkte**:
  - Aktionen: `staffId` per UUID, `category` per Liste. Die Kennung kommt nur aus `kennungAusSitzung()`, der Dienstzugang erst danach (G5). Es gibt kein `insert/upsert/update` auf `cycle_access_grants` (Syntaxbaum, G11). Zusätzliche Felder in der Eingabe wirken nicht (Test „fremde Kennung in der Eingabe“, Probe Schritt 5).
  - Ein Fehler beim Prüfen der Sitzung meldet „Nicht gelöscht. Deine Anmeldung konnte nicht geprüft werden: …“, nie „Nicht angemeldet“.
  - VBG legt keine Zeile an, und das Feld, das der Export liest, misst die Probe (M5, M6).
  - Server-Protokoll: nur Vorgang und Code, keine Kennung und keine Meldung (Lader Z. 71/88/95, `guard`).
- **Mutationen** (Kopie unter `<scratch>/critical/kopie/`, `rsync` ohne `node_modules`, `.git`, `.next`, `.lokal`; `node_modules` zurückverlinkt; je eine Fassung, nacheinander, freier Speicher 45 %):
  - Heil: `node kopie/scripts/test-zuruecknehmen.mjs` → `OK – 178 Pruefungen gruen`.
  - **M-A** Kern ohne `.eq("staff_id", staffId)` → `test-zuruecknehmen.mjs` Exit 1, `10 von 178`, rot u. a. an „Kern: nur die eigene Zeile gelöscht“, „Aktion: genau die eigene Zeile weg“, „Aktion: nichts zu löschen → kein Protokoll“. `test-zyklus-zuruecknehmen-vorher.mjs` Exit 1, `9 von 50`, rot u. a. an „entziehen: genau diese Freigabe weg, alle anderen da“, „keine Freigabe: Antwort“. Das ergänzt G6, das nur den Spielerfilter verdirbt.
  - **M-B** `setCycleAccess`: `ProtokollFehlt` → `return { ok: true, … }` statt Wurf → Vorher-Test Exit 1, `2 von 50`, rot an genau „Protokoll scheitert: die Aktion wirft“ und „Protokoll ohne Antwort: Wurf fliegt durch“. Der Charakterisierungstest schützt also auch gegen den neuen Code.
  - **M-C** `setCycleAccess`, Freigabe-Zweig: `action: "grant"` → `"revoke"` → Vorher-Test `OK – 50 Pruefungen gruen`. `grep` nach `cycle_access_log` in `scripts/test-*.mjs` findet nur die beiden Tests dieser Aufgabe → Befund 4.
  - Nach jeder Mutation zurückgesetzt. `diff -r -q` zwischen `src` des Worktrees und der Kopie → leer.
- **Repo unberührt**: `git diff --exit-code` → keine Ausgabe, Exit 0. `git status --untracked-files=all --short` → keine Ausgabe.
- Datenschutz: Der Lader gibt dem gesperrten Konto mit dem Dienstzugang Name und Rolle **aller** Personen, denen es selbst etwas freigegeben hat, auch wenn RLS ihm deren Profil heute verbergen würde. Die Zyklus-Seite zeigt dort „Name nicht geladen“. Das ist kein Befund: Es sind die eigenen Empfänger, und kein Gesundheitswert wird gelesen. Ich nenne es, weil sich das Verhalten der beiden Seiten hier unterscheidet.

Not checked:
- Nichts gegen den Stack und keinen Browser (Auftrag, Rolle). Befund 1 ist nur aus dem Quelltext von Next 14.2.35 hergeleitet; dazu gehört der device-Schritt oben.
- `check.mjs` voll, `tsc` und `next build` nicht neu gelaufen (frontend 1 grün auf diesem Code). Gelaufen sind nur zwei einzelne Testskripte auf der Kopie.
- `zaehle.mjs` nicht selbst gelaufen. Das Budget hat backend mit `zaehle.mjs` und frontend mit `test-ladezeit.mjs --liste` gemessen; `test-ladezeit` ist in frontends grünem `check.mjs`.
- Die Probe `scripts/sicherheit/zuruecknehmen.mjs` habe ich nur auf den Rücknahmeweg gelesen (c1-5), nicht Zeile für Zeile; ihre Gegenproben M1 bis M6 aus storage 1 nicht nachgefahren.
- Prototyp `docs/prototypen/…` und Gestaltung (device, HG bei Gate B). „Verschwinden oder stehen bleiben“ nicht als Befund gezählt (HG offen).
- Statistik: nicht betroffen. `docs/befunde.md` nicht nach Zeilen zu diesen Dateien durchsucht.

Blocked tool calls: none

#### frontend 2
## Frontend report — ath-e3y (Durchgang 2)

Did:
- **Befund 1 (a), leere Antwort** — `src/components/cycle/FreigabenZuruecknehmen.tsx`: Bestätigt ist nur `res.ok` mit Text. Bei `res.ok && res.message === ""` bleibt der Eintrag stehen, die Meldung „Ergebnis unbekannt. Bitte prüfen.“ (`ERGEBNIS_UNBEKANNT` aus dem Hook, kein zweiter Wortlaut) erscheint, die Komponente ruft `router.refresh()`. Eigener Zustand `unbekannt`, weil der Hook diesen Fall nicht meldet; `meldung` ist Hook-Meldung oder diese. Der Hook ist unverändert.
- **Befund 2 (h), Sperre bei Nachrücken durch Neuladen** — Die Sperre hängt jetzt am Nachrücken statt an der eigenen Antwort: Fällt ein vorher sichtbarer Eintrag aus der Anzeige (Bestätigung, Neuladen nach „Ergebnis unbekannt“, neue Daten), sperrt `sperren()` `NACHLAUF_MS` (700) lang. Erkannt **beim Zeichnen** (Zustand `gesehen`), nicht im Effekt: Ein Effekt liefe erst nach dem Zeichnen, ein Tippen dazwischen träfe schon den nachgerückten Eintrag. Die Frist startet ein Effekt auf `sperrNr` und verlängert sich bei jedem neuen Sperren. Der Pfad der eigenen Bestätigung ruft dasselbe `sperren()`.
- **Befund 3 (h)** — `src/components/cycle/CycleAccessManager.tsx`: Die Toggles laufen über `FREIGABE_KATEGORIEN` und lesen `KATEGORIE_LABEL[c]` (`freigabeTexte.ts`); `type Category` ist weg, überall `FreigabeKategorie`. Die Reihenfolge ist dieselbe wie vorher (detail, contraceptive, insights).
- Nicht angefasst: Befund 4 (backend), Befund 5 (angenommen). Nichts committet.

Why:
- 1: Ein Eintrag verschwindet nie ohne Bestätigung; nach einer Antwort ohne Text weiß niemand, ob gelöscht wurde. Beide Aktionen antworten bei Erfolg immer mit einem Satz (`src/app/expired/actions.ts`), eine leere Antwort ist darum nie ein Erfolg.
- 2: Bei „Ergebnis unbekannt“ hat die Löschung vielleicht geklappt; rückt dann der nächste Eintrag nach, träfe ein bewusstes zweites Tippen ihn.
- 3: Satz 1 (zweite Antwort auf dieselbe Frage).

Evidence:
- **Befund 1 vorher, echte Seite** (`repro-leer.mjs`, Konto `athletin`, iPhone SE, Touch, ein Browserkontext, Tab 1 `/expired`, Tab 2 beendet die Sitzung, Tab 1 tippt „Detaildaten zurücknehmen“):
  - Über den Knopf „Abmelden“ in Tab 2 reproduziert es **nicht**: Der Wächter (`Waechter.tsx`, `storage`-Ereignis) lädt Tab 1 sofort neu, Tab 1 steht auf `/login`, kein Eintrag mehr da. Das ist der gemeldete Weg im Wortsinn, und er ist durch den Wächter geschützt.
  - Es reproduziert, wenn die Sitzung **ohne** den Merker endet (anderes Gerät, abgelaufenes Token, Konto deaktiviert; im Skript `fetch("/auth/signout")` aus Tab 2, dieselbe Route wie der Knopf, Cookies danach 0). Ergebnis: Knöpfe 4 → 3, **keine Meldung** (`role=alert` leer), URL bleibt `/expired`, Konsole ohne Fehler. Netz: POST `/expired` mit `Next-Action` → **307**, dann POST `/login` → 200 `text/html`. Die Datenbank (Dienstzugang, nur Zählung) **unverändert**: 7 Freigaben, 1 VBG vorher und nachher. Der Befund stimmt also, Next löst die Aktion mit `undefined` auf. Bild: `leer-vorher.png`.
- **Befund 1 nachher**, derselbe Lauf, alle 40 ms beobachtet: 42 ms 4 Knöpfe; 83 ms 4 Knöpfe und „Ergebnis unbekannt. Bitte prüfen.“; 168 ms Anmeldeseite (das Neuladen folgt der Weiterleitung, der Inhalt ist `/login`). Datenbank wieder 7 / 1, also nichts gelöscht, nichts als bestätigt gezeigt. Beobachtung am Rand: Nach dem Neuladen steht die Anmeldeseite unter der **URL `/expired`** (Next folgt der Weiterleitung beim `router.refresh()` ohne die Adresse zu ändern); ein hartes Neuladen ginge auf `/login`. Ich habe es so gelassen (nicht beauftragt, Hook nicht anfassen).
- **Befund 2 an der echten Komponente** (`sperre.mjs nachrueck`): Die Aktions-Anfrage wird im Browser abgebrochen (Antwort verloren), die Zeile „Detaildaten“ vorher per Dienstzugang gelöscht (so, wie die Aktion es täte), dann Tippen → „Ergebnis unbekannt“ → Neuladen → „Kontrazeptiva“ rückt an dieselbe Stelle → sofort (nächster Frame nach dem Verschwinden) ein Tippen dorthin.
  - Mit Sperre: Knopf an der Stelle `disabled: true`, **1** Aktions-Anfrage.
  - **Gegenprobe** (Aufruf `sperren()` beim Nachrücken auskommentiert): `disabled: false`, **2** Aktions-Anfragen, das zweite Tippen kam durch. Danach zurückgesetzt (`git diff` zeigt den Aufruf wieder).
- **Gegenprobe aus Durchgang 1, Sperre 0** (`sperre.mjs doppel`, echte Rücknahmen, 2. Tippen nach 60 ms, 3. 16 ms nach dem Verschwinden): `NACHLAUF_MS = 0` → Eintrag weg nach 134 ms, danach nur noch „Insights“ und VBG: **zwei** Einträge zurückgenommen. `NACHLAUF_MS = 700` (Endstand) → weg nach 135 ms, übrig „Kontrazeptiva“, „Insights“, VBG: **einer**. Wieder auf 700 gesetzt.
- **Befund 3**: `render-zyklus.cjs`, fünf Eingaben, Markup vor (HEAD) und nach der Änderung: `cmp` gleich, 20 278 Zeichen. **Gegenprobe**: Beschriftung „Insights“ → „InsightsX“ in `freigabeTexte.ts` → `cmp` verschieden (Zeichen 1125, jetzt 20 302 Zeichen); danach zurückgesetzt (`git diff --stat` zeigt `freigabeTexte.ts` nicht). Grenze wie in Durchgang 1: Markup der Komponente, nicht die Seite im Browser.
- **Stand des Stacks wiederhergestellt**: Die Skripte tragen gelöschte Zeilen mit denselben Werten (id, created_at) wieder ein. Endstand per `stand.mjs`/Skriptausgabe: `athletin` 3 Freigaben (2 + 1 an die zwei Personen) und VBG 1; 7 Zeilen insgesamt wie am Anfang. Die Abmeldung per `fetch` hat die Sitzungen von `athletin` serverseitig beendet; die Skripte melden neu an.
- `npx tsc --noEmit` → ohne Ausgabe. `node scripts/check.mjs zugang` → GRUEN, 5 Testskripte (darunter die Schleifenprüfung, die die Komponente erfasst). `… design` → GRUEN, 2. `… zuruecknehmen` → GRUEN, 2 (darunter `test-zyklus-zuruecknehmen-vorher.mjs`, das `CycleAccessManager` nennt). `npx next build` (Dev-Server vorher gestoppt) → grün; `/expired` 1,94 kB, First Load JS 93,6 kB (Durchgang 1: 1,72 kB / 93,4 kB; +0,22 kB), `/training/zyklus` 3,89 kB / 102 kB. Das volle `check.mjs` läuft der Lead.
- Nicht gefahren: der Leerantwort-Fall auf dem VBG-Knopf (gleicher Codepfad `zuruecknehmen()`), Safari/iPhone, Screenreader.

Questions raised:
- Soll das Neuladen nach „Ergebnis unbekannt“ hart auf `/login` gehen (`window.location`), damit die Adresse stimmt? Heute zeigt `router.refresh()` die Anmeldeseite unter `/expired`. Vorschlag: nein, solange nichts stört; sonst h-Befund, Größe S, `Files: src/components/cycle/FreigabenZuruecknehmen.tsx`.
- Beobachtung zur Planlage (c1-4): Der Weg „Abmelden in einem zweiten Tab“ ist durch den Wächter gedeckt; der Device-Schritt dazu muss die Sitzung anders beenden (abgelaufenes Token, anderes Gerät), sonst sieht er den Fehler nie.
- Datenschutz: Die Skripte lasen nur Zählungen und Kürzel (8 Zeichen) von Kennungen aus der lokalen Demo-Datenbank, kein Gesundheitswert, kein Name; kein Passwort ausgegeben, keine `.env` geöffnet.

Blockers: none

Blocked tool calls: none

Leftovers:
- Im Worktree geändert: `src/components/cycle/FreigabenZuruecknehmen.tsx`, `src/components/cycle/CycleAccessManager.tsx`. Nichts committet.
- Von mir erzeugt, ignoriert von git: `.next` (Dev und Build). Dev-Server gestoppt, Port 3111 frei, nichts läuft.
- Scratch (`…/frontend/`): `repro-leer.mjs`, `sperre.mjs`, `stand.mjs`, `leer-nachher.png`, `sperre-nachrueck-mit-sperre.png`, `sperre-nachrueck-gegenprobe.png`, `sperre-doppel-nachlauf-0.png`, `sperre-doppel-nachlauf-700.png`, `zyklus-vorher-r2.html`, `zyklus-nachher-r2.html`, `zyklus-gegenprobe-r2.html`. `leer-vorher.png`.

#### backend 2
## Backend report — ath-e3y (backend 2: critical Diff-Prüfung 1, Befund 4)
Did:
- `scripts/test-zuruecknehmen.mjs`, neuer Teil H: lässt die echte `src/app/training/zyklus/actions.ts` laufen, nur `setCycleAccess({ on: true })`. Insgesamt 18 Prüfungen:
  - Neue Freigabe: Antwort „Freigegeben.“, genau eine Zeile mehr und genau ein Eintrag `grant`. Erst `upsert`, dann `insert`. Geschrieben wird nur mit dem Zugang der Spielerin, ohne Dienstzugang. `/training/zyklus` wird neu geladen.
  - Freigabe besteht schon (`ignoreDuplicates`): keine zweite Zeile, trotzdem genau ein weiterer Eintrag `grant`, Antwort „Freigegeben.“. So verhält sich die Aktion heute und so vor ath-e3y (Belege unten).
  - Protokoll scheitert (Fehler / Wurf): die Aktion wirft („Freigabe protokollieren fehlgeschlagen: …“ als `Error` bzw. `TypeError` „fetch failed“). Die Freigabe steht trotzdem, die Seite wird nicht neu geladen.
  - Zusätzlich, weil es zum umgebauten Zweig gehört: `upsert` scheitert → rohe Meldung, keine Zeile, kein Protokoll.
- Gegenproben im selben Muster wie G1–G13: G14 `"grant"` → `"revoke"` (critical's M-C), G15 Protokoll-insert weg, G16 `mussKlappen` entfernt. Jede muss an den genannten Prüfungen rot werden.
- Attrappe: `upsert` beachtet jetzt `onConflict` und `ignoreDuplicates`. Ohne Optionen gilt der Schlüssel `player_id` wie bisher, und kein bestehender Fall nutzt `upsert` mit Optionen.
- `requireUser` und `getEligibleCycleStaff` werden nur ersetzt, wenn `zyklus/actions.ts` sie lädt (Abfrage auf `parent.filename`). Kern, Lader und `/expired`-Aktionen sehen weiter die echten Module.
- Den Dateikopf um Teil H ergänzt. Die Zyklus-Datei steht nicht in `DATEI`, weil Teil F (kein Schreiben auf `cycle_access_grants`) für sie nicht gilt.
Why: Befund 4 (class h): Den Freigabe-Zweig hielt keine Prüfung fest, und M-C blieb grün. Der Charakterisierungstest bleibt unverändert (Auftrag). Darum steht `on: true` in einer anderen Datei, mit derselben Art Zustands-Attrappe.
Evidence:
- `ZEIGE=1 node scripts/test-zuruecknehmen.mjs` → `OK – 205 Pruefungen gruen` (vorher 178; +18 Teil H, +9 aus G14–G16: je eine Textanker-Prüfung und zwei „rot an“-Prüfungen). Woran die Gegenproben rot werden:
  - G14: „Zyklus Freigabe neu: genau ein Protokolleintrag grant“ und „Zyklus Freigabe schon da: trotzdem genau ein Protokolleintrag grant“.
  - G15: dieselben zwei, dazu „erst Freigabe, dann Protokoll“ und die Protokoll-scheitert-Fälle.
  - G16: „Protokoll scheitert (Fehler): Aktion wirft“ und „nicht neu geladen“.
- Mutation auf einer Kopie, `<scratch>/backend/kopie-2/` (`src` und die beiden Testskripte kopiert, `node_modules` verlinkt):
  - Kopie unverändert → `OK – 205 Pruefungen gruen`.
  - M-C (`sed` auf `action: "grant",` → `"revoke"`; `git diff --no-index --stat` zeigt 1 Datei, 1 Zeile) → Exit 1, `4 von 201`. Rot sind genau die zwei `grant`-Prüfungen, mit erwartet `grant` und erhalten `revoke`. Dazu kommen die Textanker von G14 und G15, die nach der Mutation den Text nicht mehr finden (erwartet).
  - Derselbe Stand gegen `test-zyklus-zuruecknehmen-vorher.mjs` → `OK – 50 Pruefungen gruen`. Das reproduziert die Lücke, die critical gefunden hat.
- Heutiges Verhalten = Verhalten vor dem Umbau: In der Kopie liegt `zyklus/actions.ts` aus 45e2cb4. Ergebnis: Exit 1, `3 von 199`. Rot sind nur die Textanker von G14–G16, weil der alte Text `action: input.on ? "grant" : "revoke"` lautet. Alle 18 Prüfungen von Teil H sind auf der alten Fassung grün.
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- `node scripts/test-zyklus-zuruecknehmen-vorher.mjs` → `OK – 50 Pruefungen gruen (echte Aktionsdatei)`. `git diff --stat 45e2cb4 -- scripts/test-zyklus-zuruecknehmen-vorher.mjs` → leer.
- `git status --short --untracked-files=all` → nur ` M scripts/test-zuruecknehmen.mjs`. Nichts unter `src/` geändert.
- `check.mjs` voll nicht gelaufen (Auftrag: der Lead beim letzten Commit).
Questions raised: keine. Nur ein Hinweis, kein Defekt nach Auftrag: Bei einer schon bestehenden Freigabe schreibt die Aktion einen weiteren `grant` ins Protokoll, ohne dass sich etwas ändert. Das war vor ath-e3y genauso und ist jetzt festgehalten. Soll das anders werden, wäre das eine neue Entscheidung (höchstens h), nicht Teil dieses Passes.
Blockers: keine
Blocked tool calls: keine. Ein eigener Fehlgriff, nichts wurde verweigert: `git show <rev>:<datei> --output=<kopie>` hat die Kopie der Zyklus-Aktionen leer geschrieben. Danach habe ich sie mit `git show … > <kopie>` neu geschrieben und per `git diff --no-index --stat` geprüft (31+/51−, nur diese Datei). Betroffen war nur die Kopie im Scratch.
Übrig: `<scratch>/backend/kopie-2/` (Kopie von `src` und zwei Testskripten, `node_modules` als Link; `zyklus/actions.ts` dort ist der Stand aus 45e2cb4). Sie bleibt nach Rolle liegen, der Lead räumt auf.

#### critical 2 (Diff)
## Critical review — ath-e3y
Reviewing: diff `5e62b4d...HEAD` (HEAD dbc051c8afb499153928d79b780f3b96a0c13acd), depth deep, round 2 (nur die Korrekturen aus Runde 1)
Verdict: pass

Kurz: Befund 1 (a) ist auf allen Wegen geschlossen, und kein Erfolg wird jetzt als „unbekannt“ gelesen. Die neue Sperre läuft nicht in eine Schleife und gibt nicht zu früh frei, solange eine Aktion läuft. Ein nachgerückter Eintrag wird erfasst. Hängen bleiben kann sie nur unter einer Bedingung, die auf `/expired` nicht eintritt. `CycleAccessManager` verhält sich wie vorher. Teil H wird unter M-C genau an den zwei `grant`-Prüfungen rot, sonst an keiner. Der Charakterisierungstest ist seit 45e2cb4 unverändert.

Findings: none

Class closed: yes. Befund 4: Der Freigabe-Zweig ist jetzt gegen M-C, gegen ein falsches `onConflict` und gegen eine verschluckte Upsert-Meldung festgehalten, je durch eine eigene Mutation von mir. Befund 2: Die Sperre der Komponente belegt frontends Gegenprobe im Browser. Ich kann sie nicht nachfahren (kein Stack, kein Browser). Offen ist keine Achse mit Verhaltensfolge (zu `ignoreDuplicates` siehe Evidence, Punkt 4).

Evidence:
- **Punkt 1, `FreigabenZuruecknehmen.tsx:110-140`** (ganz gelesen, dazu `useActionResult.ts`, `expired/actions.ts`, `actionGuard.ts:343-403`):
  - Beide Knöpfe gehen durch dieselbe `zuruecknehmen()`. Freigabe: Z. 205, VBG: Z. 224. Eine leere Antwort wird zu `{ok:true, message:""}` (`useActionResult.ts:122`). Daraufhin setzt Z. 122-127 `unbekannt`, ruft `router.refresh()` und kehrt zurück, **bevor** `setWeg` läuft. Der Eintrag bleibt, und das gilt auch für den letzten: `sichtbar` ist nicht leer, also bleibt der Abschnitt offen. `meldung` = Hook-Meldung, sonst `ERGEBNIS_UNBEKANNT` (Z. 85). Ein Schließen setzt beide zurück (Z. 244-247). Ein neues Tippen setzt `unbekannt` vorher auf false (Z. 118). `run` ruft bei einer leeren Antwort selbst kein Neuladen, es läuft also genau eines.
  - Kein Erfolg wird zu „unbekannt“: Jeder Erfolgsweg beider Aktionen gibt einen Satz zurück, nie einen leeren (`expired/actions.ts:94, 95, 97` mit Zusatz, `115, 116`). `guard` reicht das Ergebnis unverändert durch (Z. 385-386), `onError` gibt nur `ok:false` zurück. `STILL` (`{ok:true, message:""}`, `actionGuard.ts:119`) importiert keine der beiden Aktionen. Ein Wurf aus `run` endet als `{ok:false, message:""}` und damit im Zweig `!res.ok`, nicht in „unbekannt“.
  - Den Fall „Antwort ohne Inhalt“ hat frontend 2 an der echten Seite vorher und nachher gefahren (307 → `/login`, Datenbank 7/1 unverändert). Den VBG-Knopf haben sie nicht gefahren. Er geht durch denselben Code, das habe ich gelesen.
- **Punkt 2, Sperre (Z. 87-102, 147-158)**:
  - **Schleife:** Nein. `setGesehen(schluessel)` im Zeichnen führt zu genau einem erneuten Zeichnen. Danach ist der Vergleich gleich (Länge und Elemente), und es wird nichts mehr gesetzt. Alle drei Updates im Zeichnen betreffen eigenen Zustand, das ist erlaubt.
  - **Doppeltes Sperren** nach eigener Bestätigung (`sperren()` in Z. 139 und noch einmal beim Zeichnen): Beides landet in einem Commit, `sperrNr` steigt um 2, und der Effekt startet **einen** Zeitgeber. Ein späteres Sperren löscht ihn und startet ihn neu (Z. 97), verlängert die Frist also nur.
  - **Zu frühes Freigeben, während eine Aktion läuft:** Möglich ist nur, dass die Referenz zurückgesetzt wird. Ablauf: A scheitert, das Neuladen läuft, B wird angetippt, das Neuladen nimmt A heraus, die Sperre greift, und der Zeitgeber setzt `gesperrt.current = false`, während B noch läuft. Der Knopf bleibt trotzdem `disabled`, weil `laeuft !== null` (Z. 160), und das ist längst im DOM. Ein deaktivierter Knopf löst keinen Klick aus. Die Referenz braucht es nur für zwei Tippen im selben Takt, bevor `laeuft` gezeichnet ist, und dort steht sie. Dasselbe gilt für `gesperrt.current = false` in Z. 125/131, während `nachlauf` noch wahr ist: Dann hält das `disabled` aus `nachlauf`.
  - **Nachrücken erfasst:** Jeder Wegfall eines vorher sichtbaren Schlüssels sperrt, egal an welcher Stelle und aus welchem Grund. Das schließt den Wegfall des Personenkopfs mit ein: Der Schlüssel der letzten Kategorie fällt weg. `nachlauf` kommt im **selben** Commit ins DOM wie der nachgerückte Eintrag, es gibt also kein Fenster für ein Tippen. Nicht erfasst sind ein Umsortieren und ein Einfügen ohne Wegfall. Auf `/expired` gibt niemand frei, und eine Umsortierung bräuchte die Umbenennung einer Betreuungsperson in derselben Sekunde. Darum ist das kein Befund.
  - **Für immer gesperrt:** `gesperrt.current = true` wird beim Zeichnen geschrieben. Verwirft React dieses Zeichnen (eine unterbrochene Transition, z. B. aus `router.refresh()`), verfallen die Zustands-Updates, die Referenz aber bleibt. Beim Wiederholen mit denselben Props fehlt derselbe Schlüssel gegenüber `gesehen` wieder. Dann wird erneut gesperrt, der Commit folgt, und der Zeitgeber gibt wieder frei. Hängen bliebe die Referenz nur, wenn die verworfene Transition durch Daten ersetzt würde, in denen der Schlüssel **wieder** steht. Das kann auf `/expired` nicht passieren: Niemand gibt frei, und `weg` blendet aus. Folge wäre ohnehin nur die sichere Richtung (Tippen wirkt nicht, bis neu geladen wird). Darum ist das kein Befund. Wer es sauberer will: das Erkennen in einen `useLayoutEffect` legen. Der läuft nach dem Commit und vor jedem Ereignis, ohne dass beim Zeichnen etwas geschrieben wird.
  - Die Gegenprobe von frontend 2 an der echten Komponente: Ohne den Aufruf `sperren()` beim Nachrücken gingen 2 Aktions-Anfragen durch, mit ihm 1. Das ist eine Gegenprobe mit kaputter und heiler Fassung. Ich habe sie gelesen, nicht nachgefahren.
- **Punkt 3, `CycleAccessManager.tsx`**:
  - `FREIGABE_KATEGORIEN` = `["detail","contraceptive","insights"]` (`lib/cycle/freigabe.ts:34-38`), dieselbe Reihenfolge wie die drei festen Toggles vorher.
  - `KATEGORIE_LABEL` = „Detaildaten“, „Kontrazeptiva“, „Insights“ (`freigabeTexte.ts:20-24`), Wortlaut gleich.
  - `key={c}` ist neu und nötig (Liste), es ändert nichts am Verhalten. `Toggle` war schon vorher eine Komponente innerhalb der Renderfunktion, daran hat sich nichts geändert.
  - `FreigabeKategorie` ist genau der Typ, den `Category` kopiert hatte.
  - `lib/cycle/freigabe.ts` hat keinen Import, also kommt nichts Serverseitiges ins Client-Bündel.
  - Das Markup hat frontend 2 mit `cmp` belegt (20 278 Zeichen gleich, Gegenprobe „InsightsX“ verschieden).
- **Punkt 4, `scripts/test-zuruecknehmen.mjs`**:
  - Heil: `ZEIGE=1 node scripts/test-zuruecknehmen.mjs` im Worktree → `OK – 205 Pruefungen gruen`. Die eingebaute G14 (= M-C) wird rot **nur** an „Zyklus Freigabe neu: genau ein Protokolleintrag grant“ und „Zyklus Freigabe schon da: trotzdem genau ein Protokolleintrag grant“. G15 und G16 werden nur an Prüfungen aus Teil H rot. Keine G1-G13 verändert ihre rote Menge durch Teil H.
  - Eigene Mutationen auf einer Kopie (`<scratch>/critical/kopie-r2/`: rsync ohne `node_modules`, `.git`, `.next`, `.lokal`; `node_modules` zurückverlinkt; je eine Fassung, nacheinander, jede mit `git diff --no-index` gegen `src` des Worktrees belegt und danach zurückgesetzt):
    - Kopie heil → `OK – 205`.
    - **M-C** `action: "grant"` → `"revoke"` → Exit 1, `4 von 201`. Rot sind die zwei `grant`-Prüfungen (erwartet `grant`, erhalten `revoke`), außerdem „Stelle genau einmal im Text“ von G14 und G15, weil ihr Anker mutiert ist; das ist erwartet. Sonst ist nichts rot. Derselbe Stand gegen `test-zyklus-zuruecknehmen-vorher.mjs` → `OK – 50`. Die Lücke aus Runde 1 hält jetzt also nur der neue Teil H.
    - **M-D** `onConflict: "player_id"` → Exit 1, `3 von 205`: „Freigabe neu: genau diese Zeile dazu“, „Protokoll scheitert (Fehler/Wurf): Freigabe steht trotzdem“. Die Attrappe beachtet `onConflict` also wirklich.
    - **M-E** `ignoreDuplicates: true` entfernt → `OK – 205`, grün. Die Attrappe kann „nichts tun“ und „mit gleichen Werten überschreiben“ nicht unterscheiden. Am Verhalten ändert das nichts: Die Spielerin hat `for all` auf `cycle_access_grants` (`0086_cycle_access.sql:27-28`), auf den Freigaben liegt kein Trigger (`0133` hängt an `profiles`/`staff_teams`), und die Nutzdaten enthalten nur die drei Schlüsselspalten. Darum ist das kein Befund. In der engsten wahren Form hält der Fall „schon da“ fest, dass keine zweite Zeile entsteht und trotzdem ein `grant` geschrieben wird, nicht die Option selbst.
    - **M-F** `if (error) return …` nach dem Upsert (Z. 70) → `void error;` → Exit 1, `2 von 205`: „Zyklus Freigabe scheitert: rohe Meldung“, „… keine Zeile, kein Protokoll“.
  - 205 = 178 + 18 + 9 und 201 = 205 − 2 × 2 (G14 und G15 übersprungen) habe ich nachgerechnet, beides stimmt mit backend 2 überein.
  - Ersatz nur für die Zyklus-Datei: `Module._load` vergleicht `parent.filename === ZYKLUS`. Unter G14-G16 lädt `FASSUNG` dieselbe Datei unter demselben Pfad, der Ersatz greift also auch für die verdorbene Fassung. Kern, Lader und die `/expired`-Aktionen sehen weiter die echten Module, und Teil F prüft den Syntaxbaum, nicht die Laufzeit.
  - Charakterisierungstest: `git diff --stat 45e2cb4 HEAD -- scripts/test-zyklus-zuruecknehmen-vorher.mjs` → leer. Der Worktree ist sauber, die Datei ist also auch dort unverändert.
- **Repo unberührt**: `git -C <worktree> diff --exit-code` → keine Ausgabe, Exit 0. `git -C <worktree> status --untracked-files=all --short` → keine Ausgabe.

Not checked:
- Nichts gegen den Stack und kein Browser (Auftrag, Rolle). Die Aussagen zur Sperre im Browser (Gegenprobe Nachrücken, Doppeltippen) und zur Leerantwort stammen aus frontend 2, gelesen, nicht nachgefahren. Safari/iPhone und Bildschirmleser fehlen auch dort. Der device-Schritt zu c1-4 muss die Sitzung **ohne** den Abmelde-Knopf beenden (anderes Gerät, abgelaufenes Token), wie frontend 2 schreibt. Sonst lädt der Wächter Tab 1 neu, und der Fall tritt nie ein.
- `useActionResult` und seine anderen Aufrufer (Auftrag; eigener Befund ath-qlq).
- `check.mjs` voll, `tsc`, `next build` und `next lint` nicht neu gelaufen (frontend 2: tsc leer, Build grün). Gelaufen sind nur `test-zuruecknehmen.mjs` (Worktree und Kopie) und `test-zyklus-zuruecknehmen-vorher.mjs` (Kopie).
- Die Frage von frontend 2, ob nach „Ergebnis unbekannt“ hart auf `/login` gewechselt werden soll (Anmeldeseite unter der URL `/expired`): Entscheidung des Leads, nicht bewertet.

Blocked tool calls: `sed -i '' 's/…"grant"…/…"revoke"…/' <absoluter Pfad der Kopie>/src/app/training/zyklus/actions.ts` vom Worktree aus → refused by hook `critical_readonly.py` („file-writing command on a project path“). Er hat den Ausdruck als Projektpfad gelesen, obwohl das Ziel die Kopie im Scratch war. Ich bin, wie die Meldung verlangt, mit `cd` in die Kopie gewechselt und habe dort mit relativem Pfad mutiert. Den Worktree hat der verweigerte Aufruf nicht verändert (Belege oben).

Leftovers: `<scratch>/critical/kopie-r2/` (Kopie des Worktrees, `node_modules` als Link, `src` gleich dem Worktree). Bleibt nach Rolle liegen.

#### device 1
## Device check — ath-e3y
Checking: Commit dbc051c (HEAD des Worktrees bei Start), Runde 1, Lane web (localhost:3111, headless, iPhone 15 393x852) auf this-machine
Verdict: match (Schritte 1 bis 8b)
Steps:
  - web 1. Als athletin anmelden → „Kein Zugang“, „Deine Freigaben“ mit zwei Personen und VBG-Eintrag, „Abmelden“ → erwartet wie beschrieben · sah „Kein Zugang“, Bereich „Deine Freigaben“ mit Lokal Athletiktrainer (Detaildaten, Kontrazeptiva zurücknehmen) und Lokal Physio (Insights zurücknehmen), VBG-Eintrag „Zurücknehmen“, „Abmelden“ · match · device-web-1.ax.txt (screenshot device-web-1.png, scratch only)
  - web 1a. Messung `node scripts/ui/pruefe.mjs --basis http://localhost:3111 --rolle athletin --seite /expired` → iphone-15: ueberlauf 0, ausserhalb 0, abgeschnitten 0, ueberlappung 0, tippflaeche 1, kleinschrift 0, axe 1, js-fehler 0; iphone-se und pixel: tippflaeche 1 (axe nicht gemessen). Bekannt vor dem Pass: Abmelden 42 px hoch, axe meta-viewport. · match mit Bekanntem · Bericht .lokal/ui/bericht.json
  - web 2. Detaildaten zurücknehmen (Person 1) → nur dieser Eintrag verschwindet · sah Detaildaten weg, Status „Freigabe zurückgenommen.“, Kontrazeptiva, Insights und VBG blieben · match · device-web-2.ax.txt (screenshot device-web-2.png, scratch only)
  - web 3. Seite neu laden → derselbe Stand wie nach Schritt 2 · sah Kontrazeptiva, Insights, VBG; Detaildaten fehlt · match · kein Screenshot und keine Baum-Datei in scratch; gesehen im Lauf (Revision 16 nach Schritt 2 und 3), Inhalt wie oben
  - web 4. VBG zurücknehmen → Eintrag verschwindet, zwei übrige bleiben · sah VBG weg, Status „Freigabe für den VBG-Export zurückgenommen.“, Kontrazeptiva und Insights blieben · match · kein Screenshot und keine Baum-Datei in scratch; gesehen im Lauf (Revision 13)
  - web 5. Rest zurücknehmen → „Deine Freigaben“ weg, nur Text und „Abmelden“ · sah Text, Status „Freigabe zurückgenommen.“ (nach dem letzten Klick sichtbar), „Abmelden“; kein Bereich „Deine Freigaben“ · match mit Anmerkung: der Status-Text steht zusätzlich da, im Schritt nicht genannt · device-web-5.ax.txt (screenshot device-web-5.png, scratch only)
  - web 6. Als athlet (abgelaufen, ohne Freigaben) anmelden → „Kein Zugang“, Text, „Abmelden“, keine „Deine Freigaben“ · sah genau das · match · kein Screenshot und keine Baum-Datei in scratch; gesehen im Lauf (Revision 24)
  - web 7. /training/zyklus aufrufen → „Kein Zugang“ · die Adresse wurde auf /expired umgeleitet, „Kein Zugang“ mit „Abmelden“ · match · kein Screenshot und keine Baum-Datei in scratch; gesehen im Lauf
  - web 8. Als athlet abmelden → /login (ok). Als athletin anmelden (aktiv nach Antwort des Leads) → /training · match
  - web 8a. /training/zyklus als athletin (aktiv) → Zyklus-Seite mit Freigaben-Bereich (Lokal Athletiktrainer, Lokal Physio, je Detaildaten/Kontrazeptiva/Insights als Schaltflächen), VBG-Bereich „nicht freigegeben“ · match als Seite, nicht gegen einen festen Schritttext geprüft · device-web-8a.png (scratch only), device-web-8a.ax.txt. Nicht geklärt: welcher Freigabe-Zustand die Schaltflächen zeigt; ich habe nichts geändert.
  - web 8b. Nach Deaktivierung durch den Lead (Antwort msg_a9ca95672fb1; die Frage an den Lead blieb zuerst ohne Antwort) neu laden → „Kein Zugang“ mit „Deine Freigaben“ und einem Eintrag „Detaildaten zurücknehmen“ · sah genau das · match · device-web-8b.ax.txt (kein Screenshot). Eintrag getippt → Eintrag verschwindet, Status „Freigabe zurückgenommen.“, „Abmelden“ bleibt · match
Pending lanes: none (Schritte 1 bis 8b gelaufen). Android, iOS: none (nicht in diesem Pass).
Blocked tool calls: none. Ein zweiter Startversuch des Dev-Servers auf 3111 scheiterte mit EADDRINUSE (eigener Fehler, kein Befehl blockiert). Der Dev-Server wurde zweimal gestartet und gestoppt; kein Prozess läuft mehr.

#### frontend 3
## Frontend report — ath-e3y (Durchgang 3)

Did:
- `src/components/cycle/FreigabenZuruecknehmen.tsx`: Arrangement A bleibt. Eine bestätigte Rücknahme macht aus dem Knopf an derselben Stelle eine stille, nicht antippbare Zeile „<Kategorie> zurückgenommen“ (VBG: „Zurückgenommen“). Gleiche Höhe (52 px) und Breite (309 px), gleiche Rundung, Rand durchsichtig, `text-gray-400`, kein Durchstreichen, kein Zusatztext. Sie bleibt, bis die Seite neu geöffnet wird, auch wenn die Antwort der Aktion (`revalidatePath`) schon neue Daten ohne den Eintrag bringt.
  - Wie: `angezeigt` hält die Zeilen; neue Props werden beim Zeichnen mit `zusammenfuehren` verschmolzen. Die Daten gelten, nur zurückgenommene Zeilen und die laufende (`laeuft`) bleiben an ihrem alten Platz (Personen nach `staffId` wie im Lader, Kategorien in der Reihenfolge von `FREIGABE_KATEGORIEN`). Eine unbestätigte Zeile, die der Server nicht mehr liefert, fällt weg.
  - Unverändert gilt: markiert wird nur nach einer Antwort mit Text; eine leere Antwort ist „Ergebnis unbekannt“, der Knopf bleibt antippbar; „Protokolleintrag fehlt“ erscheint weiter als Hinweis (die Zeile wird dann auch still); ein Tippen trifft nie einen anderen Eintrag.
- **Sperre, was noch gebraucht wird und was weg ist.**
  - Bleibt: das Nachrücken ohne eigene Bestätigung. Nach „Ergebnis unbekannt“ liest die Seite neu; hat die Löschung doch geklappt, ist der Knopf weg und der nächste steht an seiner Stelle. Dann sperrt jedes Verschwinden einer unbestätigten Zeile 700 ms (`gesehen`/`sperren`/`NACHLAUF_MS`). Dazu `laeuft` und `gesperrt` (Knöpfe gesperrt, solange eine Rücknahme läuft; zwei Tippen im selben Takt).
  - Weg: `sperren()` nach der eigenen Bestätigung. Es rückt nach ihr nichts mehr nach, ein zweites Tippen trifft die stille Zeile.
  - Weg (tot): die frühere Rückkehr-Zweig „Überschrift fokussieren“ (`titel`, `tabIndex` an `h2`), der Zweig „nichts mehr übrig, nur Satz für Bildschirmleser“ (nach einer Rücknahme bleibt immer eine stille Zeile), der Zustand `weg`.
- **Bildschirmleser, Fokus.** Nach der Bestätigung geht der Fokus auf die stille Zeile selbst (`tabIndex={-1}`, liest „Detaildaten zurückgenommen, <Name>“ vor, der Name als `sr-only`); die Live-Region `role="status"` sagt zusätzlich den Satz der Aktion an („bestand schon nicht mehr“ sagt mehr als die Zeile). Auch nach Misserfolg und „unbekannt“ kehrt der Fokus auf die Zeile zurück (ein gesperrter Knopf verlöre ihn sonst).
- **`src/app/expired/page.tsx`**: `py-8` am `<main>` steht jetzt immer, nicht nur bei Freigaben in den Daten. Grund (gefunden, nicht beauftragt, zum Ziel nötig): Nach der letzten Rücknahme liefert der Server keine Freigaben mehr, `py-8` fiel weg, und die ganze Karte sprang um 32 px nach oben, obwohl die stillen Zeilen noch stehen. Gemessen: erster Lauf, „nach allen“, Zeile 1 bei y 301 statt 333.

Why:
- Entscheidung HG 29.12.2026: Ein zurückgenommener Eintrag bleibt markiert stehen. Damit rückt nach eigener Antwort nichts nach, und die Sperre dafür ist überflüssig; für „Neuladen nach unbekanntem Ergebnis“ ist sie weiter nötig (Befund 2 aus critical Runde 1).
- Die Seite ohne Freigaben sieht aus wie heute: `py-8` ändert dort nichts (siehe Evidence), die Karte bleibt in der Mitte. Das Markup ist dort nicht mehr byte-gleich (eine Klasse mehr); das war mein Maßstab in Durchgang 1, das Aussehen ist der Maßstab der Entscheidung.

Evidence (echte Seite, Konto `athletin`, iPhone SE 375 × 667, Touch, `scripts/ui/sitzung.mjs`; Skript `ablauf3.mjs` im Scratch; keine Passwörter ausgegeben, Zählung und Kürzel):
- **Vorher** (Bild `f3-ablauf-endstand-1-vorher.png`): vier Knöpfe, y 333 / 393 / 534 / 655, je 52 × 309.
- **Nach einer Rücknahme** (1,5 s später, nach `revalidatePath`; `…-2-nach-einer.png`): Zeile 1 „Detaildaten zurückgenommen“ (`p`), y 333 → 333, h 52 → 52, w 309 → 309, x 33 → 33; alle anderen Zeilen unverschoben. Datenbank 3 → 2 Freigaben, VBG 1: der Server liefert den Eintrag also nicht mehr, die Zeile bleibt. Fokus auf der stillen Zeile, Live-Region „Freigabe zurückgenommen.“. 1 Aktions-Anfrage. Zweimal auf die stille Zeile getippt: 0 neue Anfragen, nichts verändert.
- **Doppeltippen** (Kontrazeptiva: Tippen bei 0 und 60 ms, ein drittes 16 ms nach dem Stillwerden; `…-3-doppeltippen.png`): zwei stille Zeilen, Insights und VBG weiter Knöpfe, Anfragen insgesamt 2 (Detaildaten, Kontrazeptiva), Datenbank 1 Freigabe.
- **Nach allen** (`…-4-nach-allen.png`): vier stille Zeilen an den vier alten Plätzen (y 333 / 393 / 534 / 655), „Deine Freigaben“ steht noch, Datenbank 0 / 0, 4 Anfragen, Fokus auf der letzten stillen Zeile, Konsole leer.
- **Nach Neuladen** (`…-5-neu-geladen.png`): kein Abschnitt; `<main>` gleich dem Stand „wie heute“ aus Durchgang 1 bis auf `py-8`.
- **Seite ohne Freigaben wie heute** (`leer-gleich.mjs`, Konto `athlet`, mit und ohne `py-8` per Skript): Lage und Größe von `<main>` und Karte bei 375 × 667, iPhone 15 (393 × 852) und quer 667 × 375 jeweils GLEICH, Dokumenthöhe gleich.
- **Leere Antwort** (`ablauf3.mjs leer`, Sitzung in Tab 2 per `fetch("/auth/signout")` beendet, Tab 1 tippt): nach 86 ms alle Knöpfe gesperrt „Nehme zurück…“, nach 170 ms wieder vier Knöpfe antippbar plus „Ergebnis unbekannt. Bitte prüfen.“, nach 293 ms Anmeldeseite (Neuladen). Keine stille Zeile. Datenbank unverändert 3 / 1. (Das Neuladen zeigt die Anmeldeseite unter der Adresse `/expired`, wie in Durchgang 2 gemeldet.)
- **Gegenproben** (je eine Fassung verdorben, gefahren, zurückgesetzt; `git diff --stat` am Ende nur die zwei Dateien):
  - `zusammenfuehren` behält nichts (`() => false`): rot. Nach einer Rücknahme verschwindet die Zeile, die anderen rücken 60 px hoch, ein Tippen an dieselbe Stelle löst eine zweite Aktion aus (Anfragen 1), der Fokus fällt auf `body`.
  - Fokus nach Bestätigung entfernt: rot, Fokus auf `body` (nach einer und nach allen).
  - Sperre beim Verschwinden einer unbestätigten Zeile entfernt, `sperre.mjs nachrueck` (Antwort verloren, Zeile schon gelöscht, Neuladen, sofort Tippen an die Stelle): heil 1 Anfrage, Knopf an der Stelle `disabled: true`; ohne Sperre 2 Anfragen, `disabled: false`. Rot.
  - `|| k === laeuft` aus dem Zusammenführen entfernt: **grün**, das Ergebnis ändert sich nicht. Die Daten der Aktion treffen in dieser Messung nie vor ihrer Antwort ein; ich konnte die Reihenfolge nicht erzwingen. Die Klausel bleibt als Absicherung für den Fall, dass Next sie je vertauscht (ohne sie fiele die Zeile dann weg und die Nachrück-Sperre griffe), aber **kein Test kann sie rot machen**.
- `npx tsc --noEmit` → ohne Ausgabe. `node scripts/check.mjs zugang` → GRUEN, 5 Testskripte. `… design` → GRUEN, 2. `… zuruecknehmen` → GRUEN, 2. `npx next build` (Dev-Server vorher gestoppt, Port 3111 frei) → grün; `/expired` 2,38 kB, First Load JS 94 kB (Durchgang 2: 1,94 kB / 93,6 kB, +0,44 kB). Das volle `check.mjs` fährt der Lead.
- Nicht gefahren: der Fall „Protokolleintrag fehlt“ an der echten Seite (der Pfad ist unverändert: Hook zeigt den Hinweis, die Komponente markiert die Zeile; nur gelesen, nicht erzwungen); der VBG-Knopf mit leerer Antwort (gleicher Codepfad `zuruecknehmen()`); Bildschirmleser, Safari, echtes iPhone. Ob Fokus-Vorlesen und Live-Region zusammen doppelt klingen, kann ich ohne Bildschirmleser nicht sagen.

Questions raised:
- `py-8` an `<main>` jetzt immer: ändert das Markup der Seite ohne Freigaben um eine Klasse, nicht das Aussehen (gemessen). Falls der Lead byte-gleiches Markup will, ginge nur eine Variante, die die Klasse nach den Daten setzt, und die sprang wieder. Ich habe die Variante gewählt, die nicht springt.
- `zusammenfuehren` ist eine kleine reine Regel in der Komponente (Zusammenführen neuer Daten mit zurückgenommenen Zeilen). Die Testskripte kompilieren kein JSX; nach `neue-regel` gehörte sie in `lib/` mit Test (backend). Ich habe sie nicht verschoben (Umfang, kein Auftrag); die Gegenproben an der echten Seite halten sie fest. Vorschlag: h-Befund, Größe S, `Files: src/components/cycle/FreigabenZuruecknehmen.tsx, src/lib/cycle/zuruecknehmen.ts`.
- Datenschutz, zur Kenntnis: Skripte lasen nur Zählungen und 8-stellige Kürzel aus der lokalen Demo-Datenbank, kein Gesundheitswert, kein Passwort, keine `.env`.
- Vorgeschlagen für Beads (Schreiben ist Sache des Leads): die Zeile oben (h). Und: `ZEILE_STILL` wiederholt die Form von `btn` (`rounded-xl`, Höhe 52 px) von Hand; ändert sich `btn`, rutscht die stille Zeile ab (h, S).

Blockers: none

Blocked tool calls: Ein `sed -i ''` auf meine eigene Datei im Scratch (`ablauf3.mjs`, Debugausgabe einfügen) wurde vom Wächter `worker_guard.py` abgelehnt („file-writing command on an unresolvable path“). Ich habe die Datei danach mit dem Edit-Werkzeug geändert; die Worktree-Dateien blieben unberührt.

Leftovers:
- Im Worktree geändert: `src/components/cycle/FreigabenZuruecknehmen.tsx`, `src/app/expired/page.tsx`. Nichts committet. `git status --short` zeigt genau diese zwei.
- Von mir erzeugt, ignoriert von git: `.next` (Dev und Build). Dev-Server gestoppt (Task `bc6f13xlz`), Port 3111 frei, nichts läuft.
- Stack-Stand: `athletin` wieder wie zu Beginn (3 Freigaben, VBG an); jedes Skript stellt die gelöschten Zeilen mit denselben `id`/`created_at` und den VBG-Feldern wieder her. Letzte Zählung: 3 / 1.
- Scratch (`…/frontend/`): `ablauf3.mjs`, `leer-gleich.mjs`, Bilder `f3-ablauf-endstand-1…5-*.png`, `f3-ablauf-gegenprobe-*`, `f3-leer-leer-*`, `f3-ablauf-nach-*` (frühere Läufe, `…-nach-4-nach-allen.png` zeigt den 32-px-Sprung vor der `py-8`-Korrektur); `sperre.mjs` aus Durchgang 2 wiederverwendet.

#### critical 3 (Diff)
## Critical review — ath-e3y
Reviewing: diff `dbc051c...835047a` at 835047a (zurückgenommene Zeile bleibt markiert stehen, HG 29.12.), depth deep, Runde 1 dieser Änderung (nach Runde 2 der Aufgabe)
Verdict: concerns
Findings:
  - `src/components/cycle/FreigabenZuruecknehmen.tsx:257` und `:287` (mit `:64-69`, `:142`) — Problem: Die Darstellung fragt nur `zurueck.has(k)` und nicht die Daten. Liefert der Server `k` (oder `vbg: true`) wieder, steht trotzdem „… zurückgenommen“ bzw. „Zurückgenommen“ da, obwohl die Freigabe besteht. Der Kopf von `zusammenfuehren` sagt „Die Daten gelten“, die Darstellung widerspricht. Der Zusammenführer selbst ist richtig (nachgerechnet, Fall „zurückgenommen UND wieder geliefert“ → genau eine Zeile `a:detail`), der Fehler sitzt allein im Vorrang beim Zeichnen. · Trigger: `/expired` bleibt in Tab oder Gerät 1 offen, die Athletin nimmt „Detaildaten“ an X zurück (Zeile still). Der Admin verlängert oder entsperrt das Konto, die Athletin gibt X auf dem Handy wieder frei. Danach tippt sie in Tab 1 eine andere Rücknahme. `revalidatePath` bringt `X:detail` wieder mit, die Zeile bleibt „Detaildaten zurückgenommen“, bis neu geladen wird. Für VBG gleich (`zeigVbg`, `:287`). · Fix: In dem Zweig `vorProps !== personen` (`:141-145`) alles aus `zurueck` entfernen, was die neuen Daten liefern (und `VBG`, wenn `vbg` wahr ist). Die Richtung ist sicher: Kommt ein veralteter Stand an, wird eine schon gelöschte Zeile wieder zum Knopf, ein Tippen ergibt „bestand schon nicht mehr“, und nichts rückt. Dazu `:64-69` so lassen, dann stimmt er. · Owner: frontend · Class: a — die eigene Athletin sieht heute, ohne Codeänderung, eine bestehende Art.-9-Freigabe als zurückgenommen. Der Weg ist eng (Entsperren, neu freigeben auf einem anderen Gerät, alter Tab bleibt offen, weiteres Tippen); HG kann auf h stufen · In diff: yes
  - `src/app/expired/actions.ts:93` und `:115` mit `FreigabenZuruecknehmen.tsx:207` (vor diesem Diff schon so, `outside the list` nur insofern, als die Zeilen nicht geändert sind) — Problem: Die Aktion nimmt die Kennung aus der **aktuellen** Sitzung, die Seite zeigt die Freigaben der Sitzung **beim Laden**. Wechselt dazwischen das Konto im Browser, löscht der Tipp für das andere Konto: 0 Zeilen → „Diese Freigabe bestand schon nicht mehr.“ → `ok` mit Text → die Zeile des ersten Kontos steht als „zurückgenommen“ da, obwohl seine Freigabe besteht. Hat das zweite Konto dieselbe Freigabe (gleiche Person, gleiche Kategorie), wird **dessen** Freigabe gelöscht. Dieselbe Form wie Befund 1 aus Runde 1 (leere Antwort), nur mit einer neuen Sitzung statt keiner. Der Wächter (`entwuerfe/Waechter.tsx:61-69`) lädt Tab 1 nur beim Abmelden über den Knopf neu, nicht beim Anmelden eines anderen. · Trigger: geteiltes Gerät. Athletin A hat `/expired` offen, ihre Sitzung endet ohne Knopf (Token abgelaufen), Person B meldet sich im selben Browser in Tab 2 an, A tippt in Tab 1. · Fix: Die Seite gibt die Kennung, für die sie gelesen hat, an das Bauteil, das sie jeder Aktion mitgibt. Die Aktion vergleicht sie mit der Sitzung und antwortet bei Abweichung `ok: false` („Inzwischen ist ein anderes Konto angemeldet. Nichts zurückgenommen.“). Die Kennung bleibt Vergleichswert, nie Quelle (`kennungAusSitzung` bleibt). Je eine kaputte Fassung in `test-zuruecknehmen.mjs`. · Owner: backend (Aktion), frontend (Weitergabe) · Class: a — erreichbar ohne Codeänderung auf einem geteilten Gerät und zeigt eine bestehende Freigabe als zurückgenommen. Der Weg ist eng, HG kann auf h stufen · In diff: no (vorbestehend; die Änderung macht aus „verschwindet“ nur „markiert“)
  - `src/components/cycle/FreigabenZuruecknehmen.tsx:35-37`, `:204-210`, `:222-225` — Problem: Die Sperre nach der eigenen Bestätigung fällt mit der Begründung weg „es rückt nichts nach“. Rücken kann es aber auch durch eine Zeile, die **neu erscheint**, und `gesehen` sperrt nur, wenn ein Schlüssel **wegfällt**. Am Limit (`FREIGABEN_GRENZE` = 300 Zeilen, `vielleichtMehr`) bringt `revalidatePath` nach der Rücknahme die 301. Zeile mit. Sortiert der Lader sie vor eine vorhandene (SQL nach `category` alphabetisch, Anzeige nach `FREIGABE_KATEGORIEN`: `detail` vor `contraceptive`), schiebt sie alles darunter um eine Zeile. Nachgerechnet: alt `b:contraceptive`, neu `b:detail b:contraceptive` → `detail` steht über `contraceptive`. Ein zweites Tippen trifft dann einen anderen Eintrag. · Trigger: 300 oder mehr Freigabezeilen einer Athletin (100 Personen mit allen drei Kategorien), Rücknahme, sofort erneutes Tippen weiter unten. · Fix: In `:222-225` auch sperren, wenn ein neuer Schlüssel vor einem schon gesehenen steht (nur Anhängen am Ende bleibt ohne Sperre). Oder die Grenze im Kopf als benannte Lücke stehen lassen. · Owner: frontend · Class: h — praktisch unerreichbar, 300 Zeilen je Athletin · In diff: yes
  - `src/components/cycle/FreigabenZuruecknehmen.tsx:197-202` mit `:123-125`, `:170-172` — Problem: Nach Misserfolg oder „Ergebnis unbekannt“ geht der Fokus auf den Knopf. Hat die Löschung doch geklappt, entfernt das Neuladen von `run` den Knopf, und der Fokus fällt auf `<body>`. Der Kommentar `:123-125` sagt, genau das werde vermieden. Die Richtung ist sicher: Ein Enter auf `body` trifft nichts, und die Nachrück-Sperre greift. · Trigger: Die Antwort aufs Löschen geht verloren, die Löschung hat geklappt, Tastatur oder Bildschirmleser. · Fix: Fällt der Fokus-Schlüssel beim Zusammenführen weg, auf die Überschrift fokussieren (`tabIndex={-1}` dafür wieder an `h2`) oder den Kommentar auf „Knopf oder stille Zeile, solange sie steht“ einschränken. · Owner: frontend · Class: h — kein falscher Eintrag erreichbar, nur der Fokus geht verloren · In diff: yes
Class closed: n/a
Evidence:
  - Punkt 1 (zurückgenommen, obwohl die Freigabe besteht), alle Wege gelesen: Leere Antwort → `useActionResult.ts` `res == null` → `{ok:true, message:""}` → `:190` „unbekannt“, nicht markiert. Wurf → `{ok:false, message:""}` → `:197`, nicht markiert. `NichtZurueckgenommen` → `s.muss` → `schreibAktion` `ok:false`. „Protokolleintrag fehlt“ → `mitProtokollHinweis`, `ok:true` mit Text, gelöscht ist sie → markiert, richtig. `n === 0` → „bestand schon nicht mehr“ → markiert, richtig für dieselbe Sitzung (Befund 2 für eine andere). Eine erneute Freigabe kann nur die Athletin selbst schreiben (`training/zyklus/actions.ts:65`, Policy `cycle_grants_player` 0086:27; gesperrt → PT403), also nur nach Entsperren → Befund 1. VBG: gleicher Pfad, gleicher Vorrang.
  - Punkt 2 (Zusammenführen): `zusammenfuehren` abgeschrieben und in Node nachgerechnet (`merge-probe.mjs` im Scratch): sieben Fälle (eine Person mit drei Kategorien, mittlere zurück; erste Person ganz zurück; erste und letzte zurück; alles zurück; unbestätigte Zeile nicht mehr geliefert → fällt weg; zurückgenommen und wieder geliefert → keine Doppelzeile; neue Zeile am Limit → vor der vorhandenen). Alle Plätze wie vorher, kein Doppel, jeder Fall idempotent (zweites Zusammenführen gleich), also keine Schleife über `setVorProps`/`setAngezeigt`. Lader sortiert Personen mit `localeCompare` (`zuruecknehmen.ts:230`), Kategorien nach `FREIGABE_KATEGORIEN` (`:235`) und filtert unbekannte (`:216`): gleiche Ordnung wie der Zusammenführer. `localeCompare` gegen Bytefolge an 2 000 zufälligen UUIDs: gleich. Gleicher Name bei zwei Personen: Schlüssel sind `staffId`, nicht der Name. Eine geliefert gebliebene Freigabe kann nicht verloren gehen: das Ergebnis startet mit allen neuen Daten. Die `laeuft`-Klausel: `danach` (`revalidatePath`) läuft auch nach Fehler (`actionGuard.ts:382`). Bleibt eine Zeile nur durch `laeuft` und die Antwort ist Misserfolg, nimmt das `router.refresh()` von `run` sie beim nächsten Zusammenführen weg und `gesehen` sperrt. Gelesen, nicht erzwungen (frontend konnte die Reihenfolge auch nicht erzwingen).
  - Punkt 3 (Sperre): Ein Tippen auf die stille Zeile löst nichts aus (`<p>` ohne Handler). `setLaeuft(null)`, `setZurueck` und `setFokus` liegen im selben Takt nach `await` und werden zusammen gezeichnet, also gibt es keinen Zwischenstand mit Knopf. Für immer gesperrt nur, wenn `run` wirft (`isNextControlFlow`); die Aktionen leiten nicht um. Das war vor dem Diff schon so und ist nicht erreichbar. Zu früh entsperrt: Die eigene Antwort setzt `gesperrt.current = false`, auch wenn ein `nachlauf` läuft. Die Knöpfe sind dann aber schon gesperrt gezeichnet, ein Tippen kommt nicht durch. Kein Befund. Tot sind wirklich: `weg`, `titel`, `tabIndex` an `h2` und der `sr-only`-Zweig. `git grep` fand keinen Leser in `src` und `scripts`. `sperren` lebt weiter (nur über `gesehen`).
  - Punkt 4 (Fokus, Ansage): Erfolg → `fokusAuf(key)` im selben Takt wie `setZurueck`. Der Ref-Wechsel Knopf → `<p>` (gleicher `key`, anderer Typ, neu eingehängt) ist vor dem Effekt fertig, der Fokus landet auf der stillen Zeile. `nr` lässt den Effekt auch beim selben Schlüssel laufen. Die Live-Region wird bei jedem Start auf "" gesetzt, die gleiche Antwort wird also wieder angesagt. Misserfolg und unbekannt: Fokus auf den Knopf, Meldung über `SchliessbareMeldung`; Lücke siehe Befund 4. Ob Fokus-Vorlesen und Live-Region doppelt klingen, ist nur am Bildschirmleser zu entscheiden → Schritt für device (VoiceOver, iPhone).
  - Punkt 5 (`page.tsx`): Einzige Änderung ist `py-8` immer, `freigaben` entfernt (kein weiterer Leser). Ohne Freigaben (alle Rollen, keine Sitzung) zeichnet das Bauteil `null`, der Unterschied ist nur die Klasse. Sichtbar wird er erst, wenn die Karte höher ist als der Bildschirm minus 64 px. Gemessen hat frontend 375×667, 393×852, 667×375: gleich. Niedrigere Bildschirme sind nicht gemessen (etwa Handy quer mit Browserleisten). Dort gäbe es höchstens 32 px Luft oben, harmlos. Kein Befund. `test-entwurf-verdrahtung.mjs:462` prüft nur `<SignOutForm buttonClassName`, bleibt unberührt.
  - Nichts gegen den Stack gefahren, kein `check.mjs`, keine Mutation (Projektskill: critical ändert keine Dateien; die Gegenproben des Bauteils hat frontend an der echten Seite gefahren, Bericht frontend-3). Repo unberührt: `git status --short --untracked-files=all` → leer, HEAD 835047ac150a8fbabb0243647d8406a571c27c7a.
Not checked: Bildschirmleser, Safari, echtes iPhone (device). Ob Next die Daten von `revalidatePath` je vor der Antwort der Aktion anwendet: nicht erzwungen. `check.mjs`, `tsc` und `next build` an 835047a fährt der Lead. Bekannt und nicht wieder gemeldet: Zusammenführen in der Komponente statt `src/lib`, `ZEILE_STILL` als Abschrift der Knopfform.
Blocked tool calls: none

#### backend 3
## Backend report — ath-e3y (backend 3: critical diff 3, Befund 2)

Did:
- `src/app/expired/actions.ts`: Beide Aktionen bekommen als **erstes, Pflicht-Argument** `kontoId: string`, die Kennung, für die die Seite gelesen hat.
  - `freigabeZuruecknehmen(kontoId: string, eingabe: { staffId, category })`
  - `vbgFreigabeZuruecknehmen(kontoId: string)`
  - Reihenfolge in der Aktion: Eingabe prüfen (nur Zyklus-Freigabe), Sitzung prüfen (`kennungAusSitzung`, unverändert), dann `kontoId !== playerId` → `{ ok: false, message: "Inzwischen ist ein anderes Konto angemeldet, nichts wurde zurückgenommen." }`. Erst danach entsteht der Dienstzugang. Bei Abweichung wird nichts gelesen, gelöscht oder protokolliert, auch nichts ins Server-Protokoll geschrieben. Ohne Sitzung bleibt es „Nicht angemeldet.“, mit kaputter Sitzung „Nicht gelöscht/gespeichert. Deine Anmeldung …“, wie bisher.
  - `kontoId` ist nur Vergleichswert. Wessen Zeilen getroffen werden, kommt weiter allein aus der Sitzung. Fehlt der Wert, ist er kein String, leer oder anders geschrieben (strikter Vergleich), gilt das als Abweichung.
  - Kopfkommentar um den Grund ergänzt (critical ath-e3y, Diff-Prüfung 3, Befund 2).
- `src/lib/cycle/zuruecknehmen.ts`: `FreigabenStand` bekommt im Zweig `stand: "gelesen"` das Feld **`kontoId: string`**. Die beiden anderen Zweige bleiben ohne.
- `src/lib/cycle/zuruecknehmenServer.ts`: `freigabenLesen` setzt `kontoId: playerId`. Das ist die Kennung, für die gelesen wurde; über `freigabenZumZuruecknehmen` ist es immer die der Sitzung. Eine Zeile.
- `scripts/test-zuruecknehmen.mjs`:
  - Alle bisherigen Aufrufe auf die neue Form umgestellt (`[SIE, EIN]`, `[SIE]`).
  - Der alte Fall „vbg Aktion: Argument mit fremder Kennung wird nicht gelesen“ ist durch den neuen Teil E2 ersetzt.
  - Neuer Teil **E2** für beide Aktionen:
    - gleiches Konto → zurückgenommen;
    - je einmal anderes Konto, Wert fehlt, `null`, leer, mit Leerzeichen und kein String → genau die Absage, kein Dienstzugang, kein Schreiben, beide Spielerinnen unverändert, kein Protokoll, nichts im Server-Protokoll. Beide haben S1/detail und VBG an, also genau der Fall, in dem ohne Vergleich die Freigabe der anderen gelöscht würde;
    - ohne Sitzung mit fremdem Wert → „Nicht angemeldet“;
    - die alte Aufrufform (ein Argument) löscht nichts.
  - Lader: `kontoId` in den beiden exakten Erwartungen, dazu ein eigener Fall (`freigabenLesen(…, ANDERE)` → `kontoId === ANDERE`).
  - Gegenproben **G17–G24**:
    - Vergleich fehlt, je Aktion;
    - fehlender Wert gilt als passend (`!= null &&`), je Aktion;
    - Vergleich verkehrt, je Aktion;
    - Kennung aus dem Vergleichswert statt aus der Sitzung;
    - Lader meldet eine andere Kennung.
  - G5 an den neuen Text angepasst: die Vergleichszeile steht jetzt in Such- und Ersatztext, sonst ist die Stelle nicht mehr eindeutig. Was G5 prüft, bleibt gleich.

Übergabe an frontend (Feld und Argumentreihenfolge):
- Seite: `stand.kontoId` (nur bei `stand.stand === "gelesen"`) an das Bauteil geben, etwa `kontoId={stand.kontoId}`.
- Bauteil: `freigabeZuruecknehmen(kontoId, { staffId: p.staffId, category: c })` und `vbgFreigabeZuruecknehmen(kontoId)`.
- Die Absage hat `ok: false` und kein `hinweis`. Die Zeile darf also nicht als zurückgenommen markiert werden.
- `revalidatePath("/expired")` läuft auch nach der Absage (`danach` in `guard`, `actionGuard.ts:382-385`). Das Neuladen bringt danach die Freigaben des **neu** angemeldeten Kontos mit einem anderen `kontoId`. Vorschlag: das Bauteil mit `key={stand.kontoId}` einbinden, damit `zurueck`, `angezeigt` und die Sperren beim Kontowechsel neu beginnen. Sonst können Markierungen des ersten Kontos auf gleiche Schlüssel (`staffId:category`) des zweiten fallen. Das ist frontends Entscheidung, nicht gebaut.
- `npx tsc --noEmit` ist rot an genau zwei Stellen, beide frontend:
  - `src/components/cycle/FreigabenZuruecknehmen.tsx(272,63)`: TS2554, Expected 2 arguments, but got 1
  - `src/components/cycle/FreigabenZuruecknehmen.tsx(298,61)`: TS2554, Expected 1 arguments, but got 0
  - `src/app/expired/page.tsx` ist heute **nicht** rot: Sie reicht das neue Feld nur noch nicht weiter. Rot wird sie erst, wenn das Bauteil die Pflicht-Eigenschaft bekommt.

Übergabe an storage (`scripts/sicherheit/zuruecknehmen.mjs`, ruft die geänderten Aktionen):
- `:506`, `:510`, `:516` und `:518` rufen ohne `kontoId`. Mit Sitzung antworten sie jetzt mit der Absage, und die Probe wird rot. Ändern auf `AKTIONEN.freigabeZuruecknehmen(K.A.id, { … })` und `AKTIONEN.vbgFreigabeZuruecknehmen(K.A.id)`.
- `:497` und `:498` (ohne Sitzung) bleiben grün, weil die Sitzung vor dem Vergleich geprüft wird. Der Form halber sollten sie trotzdem `K.A.id` mitgeben.
- Vorschlag für einen Live-Fall: Seite für A, Sitzung B. Also `als(K.B, () => AKTIONEN.freigabeZuruecknehmen(K.A.id, …))`, falls B Sitzungs-Cookies bekommt, sonst `als(K.A, …(K.B.id, …))`. Erwartet: die Absage, A und B unverändert, kein neuer Protokolleintrag. Dazu an `:489` `l.kontoId === K.A.id` prüfen.
- Die Zählung `revalidiert.length === GRANTS.A.length + 3` (`:521`) ändert sich, wenn der neue Fall in diesem Abschnitt steht, weil `danach` auch nach der Absage neu lädt.

Befund (nicht geändert, Zyklus-Seite außerhalb des Auftrags): `src/app/training/zyklus/actions.ts` hat **dieselbe Form**, und zwar in beide Richtungen.
- `setCycleAccess` und `setVbgExportConsent` nehmen die Kennung aus `requireUser()` der aktuellen Sitzung. Die Seite zeigt den Stand des Kontos beim Laden.
- Meldet sich im selben Browser eine andere Spielerin an (geteiltes Gerät, alter Tab offen), gibt es drei Fälle:
  - „entziehen“ löscht deren Freigabe mit gleicher Person und Kategorie, oder es antwortet `ok: true` „Keine Freigabe vorhanden.“;
  - **„freigeben“ (`on: true`) legt eine Freigabe im Namen der anderen Spielerin an**, wenn die Person für deren Mannschaft zuständig ist;
  - der VBG-Schalter erteilt oder widerruft deren Einwilligung.
- Das Anlegen ist eine Art.-9-Einwilligung im Namen der falschen Person und damit schwerer als Befund 2 auf `/expired`.
- Gebremst wird es nur durch `requireFemalePlayer` (beide Konten müssen Spielerinnen sein) und bei der Freigabe durch die Zuständigkeitsprüfung.
- Vorschlag: Klasse a. Begründung: erreichbar ohne Codeänderung auf einem geteilten Gerät, gleicher enger Weg wie Befund 2; HG kann auf h stufen. Als Finding-Bead mit `Files: src/app/training/zyklus/actions.ts, src/app/training/zyklus/** (Bauteil, das die Aktionen ruft)`, Größe M (geschätzt, ungeprüft). Gleiche Abhilfe: Kennung der Seite mitgeben, vergleichen.

Why: Der Fehler sitzt zwischen „für wen gelesen wurde“ und „für wen geschrieben wird“. Nur die Aktion sieht beides, also vergleicht sie dort. Den Wert aus der Seite als Quelle zu nehmen, wäre die gefährliche Richtung: Der Dienstzugang geht an jeder Zeilenregel vorbei. Deshalb nur Vergleich, und G23 hält diese Richtung fest. Das Feld steht im Stand des Laders, damit die Seite keine zweite Sitzungsprüfung braucht (eine Frage, eine Antwort).

Evidence:
- `node scripts/check.mjs zuruecknehmen` → `Typen … ROT`, `Tests (2) … ··` (beide grün), tsc nur die zwei Bauteil-Stellen oben. `ROT – 1 von 3 Pruefungen fehlgeschlagen`.
- `node scripts/check.mjs zugang` → `Tests (5) … ·····` (alle grün), tsc dieselben zwei Stellen. `ROT – 1 von 6 Pruefungen fehlgeschlagen`.
- `ZEIGE=1 node scripts/test-zuruecknehmen.mjs` → `OK – 282 Pruefungen gruen`. Jede Gegenprobe wird an den genannten Prüfungen rot, unter anderem:
  - G17 und G18: „… anderes Konto: Absage“, „… anderes Konto: beide Konten unverändert, kein Protokoll“, „… Wert fehlt: Absage“;
  - G19 und G20: „… Wert fehlt: Absage“ und „… Wert null: kein Dienstzugang, kein Schreiben“; „anderes Konto“ bleibt dort grün, wie erwartet;
  - G21 und G22: „… gleiches Konto: zurückgenommen“;
  - G23: „freigabeZuruecknehmen anderes Konto: Absage“ und „… beide Konten unverändert“;
  - G24: „Lader: kontoId ist die Kennung, für die gelesen wurde“.
- `git diff --exit-code --stat 45e2cb4 -- scripts/test-zyklus-zuruecknehmen-vorher.mjs` → leer, Exit 0: Die Charakterisierung ist unverändert.
- Geänderte Dateien (`git diff --stat`): `scripts/test-zuruecknehmen.mjs`, `src/app/expired/actions.ts`, `src/lib/cycle/zuruecknehmen.ts`, `src/lib/cycle/zuruecknehmenServer.ts`.
- Aufrufer per grep gesucht:
  - Aktionen: nur `FreigabenZuruecknehmen.tsx:272`, `:298` und `scripts/sicherheit/zuruecknehmen.mjs` (siehe oben);
  - `FreigabenStand` bzw. `freigabenLesen`: nur Lader, Seite (indirekt) und Test.
- Nicht gelaufen: der volle `check.mjs` (Lead), `next build`, nichts gegen den Stack.
- `ARCHITEKTUR.md` hat keine Zeile zu `lib/cycle/zuruecknehmen` bzw. `/expired`-Aktionen (grep leer). Falls der docs-Durchgang sie anlegt, gehört `kontoId` als Vergleichswert hinein.

Questions raised: none. Datenschutz-Anliegen: der Befund oben zur Zyklus-Seite (Einwilligung im Namen einer anderen Spielerin auf geteiltem Gerät), an critical weiterzugeben.
Blockers: none
Blocked tool calls: none

#### frontend 4
## Frontend report — ath-e3y (Durchgang 4: critical Diff 3, Befunde 1–4)

Did:
- `src/components/cycle/FreigabenZuruecknehmen.tsx`
  - **Befund 1, Daten schlagen die Marke.** Kommen neue Daten (Zweig `vorProps !== personen`), fliegt aus `zurueck` alles, was der Server wieder liefert (und `VBG`, wenn `vbg` wahr ist). Die Zeile wird wieder zum Knopf. Gezeichnet wird mit dem lokalen Stand `zu`, nicht mit dem State, der erst im nächsten Zeichnen gilt.
  - **Befund 2, Konto der Seite.** Neue Pflicht-Eigenschaft `kontoId`. Jede Rücknahme gibt sie als erstes Argument an die Aktion (`freigabeZuruecknehmen(konto, { … })`, `vbgFreigabeZuruecknehmen(konto)`). Eine Absage ist `ok: false` und markiert nie eine Zeile (gleicher Zweig wie jeder Misserfolg). Eine Antwort, die nach einem Kontowechsel eintrifft, markiert nichts und holt den Fokus nicht zurück (`kontoJetzt`).
  - Wechselt `kontoId` (Daten des neuen Kontos), beginnen Marken, Anzeige, Fokus und `gesehen` beim Zeichnen neu, und die Liste ist 700 ms gesperrt. **Kein `key={kontoId}`**: Es würde den Hook mit der Absage verwerfen, der Satz käme nie an (siehe Gegenprobe). Der Wechsel wird darum im Bauteil erkannt, die Meldung bleibt.
  - **Befund 3.** Gesperrt wird auch, wenn eine neue Zeile VOR einer schon gesehenen steht (`neuVorGesehenem`). Nur Anhängen am Ende sperrt nicht.
  - **Befund 4.** Verschwindet die Zeile mit dem Fokus (`fokus.key` nicht mehr in den Schlüsseln), geht der Fokus auf die Überschrift (`h2` wieder mit `tabIndex={-1}`, `ref`, `outline-none`), aber nur, wenn der Fokus sonst auf `<body>` liegt. Wer zu „Abmelden“ gewechselt ist, wird nicht zurückgeholt.
  - Kopfkommentar um alle vier Punkte ergänzt, mit dem Vorfall.
- `src/app/expired/page.tsx`: `kontoId={stand.kontoId}` an das Bauteil (nur im Zweig `stand === "gelesen"`).

Why: Befund 1 und 2 sind dieselbe Frage, „gehört, was ich zeige, zu dem, was gilt“: Die Daten und das Konto gelten, die Marke ist nur ein Gedächtnis. Zu 2 nimmt die Aktion die Kennung aus der Sitzung und vergleicht nur (backend 3); hier reicht das Bauteil den Vergleichswert durch und zeigt den Satz.

Evidence (echte Seite, `athletin`, iPhone SE 375 × 667, Touch, `scripts/ui/sitzung.mjs`, Dev-Server Port 3111; Skript `ablauf4.mjs` im Scratch, nur Zählungen und Kurzkennungen, kein Passwort; jedes Skript stellt die Zeilen wieder her). Jede Gegenprobe: eine Zeile verdorben, gefahren, zurückgesetzt; am Ende `grep GEGENPROBE src` leer.
- **Befund 1** (`neu`: Detaildaten und VBG zurückgenommen, beide per Dienstzugang wieder erteilt, dann „Insights zurücknehmen“):
  - heil: Detaildaten und VBG sind wieder Knöpfe, Insights still; erneutes Tippen auf Detaildaten nimmt es zurück (DB 3 → 1 Freigaben, VBG 1);
  - Gegenprobe (Marken bleiben): Detaildaten und VBG stehen weiter als „zurückgenommen“, obwohl die DB beide hat (Freigaben 3, VBG 1). Rot.
- **Befund 2** (`konto`: Marke gesetzt, im selben Browserkontext die Cookies auf `athlet` getauscht = Anmeldung in Tab 2, dann Tippen auf „Insights“ in Tab 1):
  - heil: Absage „Inzwischen ist ein anderes Konto angemeldet, nichts wurde zurückgenommen.“ steht (Bild `f4-konto-heil-1.png`), die Zeilen des ersten Kontos sind weg (das zweite hat keine), Fokus auf der Überschrift, 1 Aktions-Anfrage, **DB unverändert** für beide Konten (Freigaben 2 / VBG 1 des ersten, 4 der anderen, wie vor dem Tippen);
  - Gegenprobe `key={kontoId}` an der Seite: Satz **nicht** zu sehen, „KEIN ABSCHNITT“. Rot (Bestätigt den Verdacht aus dem Auftrag);
  - Gegenprobe ohne Neubeginn beim Kontowechsel: die markierte Zeile des ersten Kontos („… zurückgenommen, <Name>“) steht unter dem zweiten Konto. Rot. Das zeigt zugleich, dass ohne den Neubeginn Name und Rolle eines Fremdkontos sichtbar blieben.
  - Nicht gezeigt: dass eine Absage selbst nie markiert. Der Zweig ist der gemeinsame Misserfolgszweig, und der Neubeginn überdeckt eine Marke ohnehin; eine eigene Gegenprobe wäre nicht rot geworden.
- **Befund 3** (`nachrueck`: neue Freigabe der ersten Person „Insights“ per Dienstzugang, Tippen auf „Detaildaten“; sie kommt mit der Antwort):
  - heil: nach dem Eintreffen (345 ms) sind alle 4 Knöpfe gesperrt, nach 1059 ms wieder frei (714 ms);
  - Gegenprobe (`neuVorGesehenem` aus): 0 gesperrt, die Zeilen darunter sind um 60 px nach unten gerückt. Rot.
- **Befund 4** (`fokus`: Antwort der Aktion geht verloren, Zeile per Dienstzugang gelöscht, Neuladen nimmt den Knopf weg):
  - heil: Fokus auf `h2#freigaben-titel`, Meldung „Ergebnis unbekannt. Bitte prüfen.“;
  - Gegenprobe (Prüfung aus): Fokus auf `body`. Rot.
- **Wie in Durchgang 3** (`ablauf3.mjs ablauf` und `leer` unverändert gefahren): nach einer Rücknahme bleibt die Zeile still an derselben Stelle (y 333, 52 × 309), nur 1 Anfrage, Tippen auf die stille Zeile 2× → 0 Anfragen; Doppeltippen: 2 Anfragen insgesamt, DB 1 Freigabe; nach allen vier stille Zeilen an den alten Plätzen, DB 0 / 0, Überschrift da, nach Neuladen kein Abschnitt, Konsole leer. Leere Antwort: Knöpfe 85 ms gesperrt, bei 173 ms wieder frei mit „Ergebnis unbekannt“, bei 331 ms Anmeldeseite, DB 3 / 1, keine stille Zeile.
- `npx tsc --noEmit` ohne Ausgabe. `node scripts/check.mjs zugang` GRUEN (5), `… design` GRUEN (2), `… zuruecknehmen` GRUEN (2). `npx next build` (Dev-Server vorher gestoppt, Port 3111 frei) grün; `/expired` 2,64 kB, First Load JS 94,3 kB (Durchgang 3: 2,38 kB / 94 kB). Das volle `check.mjs` fährt der Lead.
- Stack-Stand am Ende: `athletin` 3 Freigaben, VBG an; andere Konten 4 Freigaben, unverändert.

Questions raised:
- Nach dem Kontowechsel zeigt die Seite (jetzt das zweite Konto) die Überschrift „Deine Freigaben“ mit der Absage darunter und sonst nichts, bis die Meldung geschlossen wird (Bild `f4-konto-heil-1.png`). Der Satz sagt, was geschehen ist; ich habe das so gelassen. Falls der Lead die Überschrift dort nicht will, wäre das eine Ein-Zeilen-Änderung.
- Dieselbe Form auf der Zyklus-Seite (backend 3, Befund): `setCycleAccess` und `setVbgExportConsent` nehmen die Kennung aus der Sitzung. Nicht mein Auftrag, nicht angefasst; das Bauteil dort bräuchte dieselbe Weitergabe.
- `kontoJetzt.current = kontoId` wird beim Zeichnen gesetzt (Muster wie `vorProps`); der Test kann es nicht rot machen: Der Fall „Antwort trifft nach Kontowechsel ein“ ließ sich an der echten Seite nicht erzwingen (die Daten kamen im Lauf nie vor der Absage). Der Zweig ist Absicherung, ungeprüft.
- Datenschutz: Skripte lasen nur Zählungen und Kurzkennungen aus der lokalen Demo-Datenbank. Ein Fremdkonto sah in der Gegenprobe ohne Neubeginn Name und Rolle aus dem Konto davor; mit dem Code ist das behoben.

Blockers: none

Blocked tool calls: none

Leftovers:
- Im Worktree geändert: `src/components/cycle/FreigabenZuruecknehmen.tsx`, `src/app/expired/page.tsx`. Nichts committet.
- Von mir erzeugt, ignoriert von git: `.next` (Dev und Build). Dev-Server gestoppt, Port 3111 frei, nichts läuft.
- Scratch (`…/frontend/`): `ablauf4.mjs`, Bilder `f4-neu-*`, `f4-konto-*`, `f4-nachrueck-*`, `f4-fokus-*`.

#### critical 4 (Diff)
## Critical review — ath-e3y
Reviewing: diff `835047a...249495b` at 249495bbc23dd8a63ae4c4eff394fff208c39cb1 (Korrekturen zu critical Diff 3, Befunde 1–4), depth deep, Runde 2 dieser Änderung
Verdict: pass
Findings: none
Class closed: yes. Befund 1 (Daten schlagen die Marke) und Befund 2 (Konto der Seite) sind auf beiden Knöpfen zu, Befund 3 und 4 auch. Offen ist keine Achse. Zwei Grenzen sind benannt (unten, Punkt 3 und Punkt 5), es sind keine Befunde.
Evidence:
  - Punkt 1, Befunde 1 und 2 auf jedem Weg:
    - Gezeichnet wird nur noch über `zu` (`FreigabenZuruecknehmen.tsx:344` Zyklus-Zeile, `:378` VBG, `:207` `zeigVbg`). `zurueck` hat keinen Leser mehr.
    - Beide Knöpfe gehen durch dasselbe `zuruecknehmen` (`:360-362`, `:389`). `konto` ist das `kontoId` des Zeichnens, dessen Zeilen der Knopf zeigt: Zeilen und Kennung wechseln im selben Zeichnen (`:179-191`). Ein alter Knopf, der noch im DOM steht, schickt das alte Konto und bekommt die Absage.
    - Aktionen (`actions.ts:101-109`, `:132-135`): `playerId` kommt allein aus `kennungAusSitzung()`. `kontoId` steht nur in `geladenFuer !== playerId`, und das vor `createAdminClient()`. Weitere Exporte gibt es nicht (Test „genau zwei Exporte“, `:432`). Der Lader setzt `kontoId: playerId` (`zuruecknehmenServer.ts:77`), die Seite bekommt es über `freigabenZumZuruecknehmen` aus der Sitzung (`:85-93`). Die Kennung der Seite wird also nie zur Quelle dafür, wessen Zeilen gelöscht werden.
    - Aufrufer mit `git grep`: nur das Bauteil und die Probe `scripts/sicherheit/zuruecknehmen.mjs:497-518`. Die Probe ist bekannt, sie wird im storage-Durchgang angepasst.
    - Eine Absage enthält keinen Namen. Kein Antworttext der Aktionen nennt eine Person (`actions.ts:49-50`, `:68-78`, `:112-139`).
  - Punkt 2, Kontowechsel ohne `key`:
    - Keine Schleife. Jeder Zustand, der beim Zeichnen gesetzt wird, macht seine eigene Bedingung im nächsten Zeichnen falsch: `vorKonto`, `vorProps`/`angezeigt`, `gesehen`, `fokus` → null. `zu` und `schluessel` hängen danach nur am Zustand, nicht an neuen Objekten.
    - Nichts vom ersten Konto bleibt stehen:
      - Marken: `zu = new Set()`.
      - Zeilen, Namen und Rollen: `sichtbar = personen` (das neue Konto). Die Refs der alten Zeilen löschen sich über `merke(...)(null)`.
      - Was übrig bleibt, sind `angesagt`, die Hook-Meldung und `unbekannt`. Sie tragen keinen Namen. Praktisch steht dort die Absage des Tippens, das den Wechsel ausgelöst hat: `run` leert die Meldung bei jedem Start, `angesagt` wird bei jedem Start auf "" gesetzt.
    - Reihenfolge nachgelesen (Next 14.2.35, `server-action-reducer.js:105-175`): Ergebnis und Daten kommen in derselben Antwort, und `resolve(actionResult)` läuft vor dem Übergang. Die Fortsetzung nach `await run` sieht also noch Konto A. Sie nimmt den Zweig `!res.ok` und setzt `fokusAuf(A-Schlüssel)`. Danach zeichnet der Übergang Konto B: `setFokus(null)`, `zumTitel` → Fokus auf `h2`. Das hat frontend-4 an der echten Seite auch so gesehen.
    - Der Zweig `kontoJetzt` (`:255-258`) greift nur, wenn die Daten von B vor der Antwort gezeichnet wurden. Das kommt praktisch nicht vor. Nur Absicherung, ungeprüft (frontend sagt das selbst).
    - Nicht dauerhaft gesperrt:
      - `sperren()` beim Wechsel startet die 700-ms-Frist (`:209-216`).
      - Gibt der `kontoJetzt`-Zweig `gesperrt` zu früh frei, sind die Knöpfe über `nachlauf` schon deaktiviert gezeichnet.
      - Selbst ein durchgekommenes Tippen auf einen alten Knopf schickt das alte Konto, und der Server sagt ab. Das Bauteil ist hier nur Darstellung. Die Sperre gegen das falsche Konto ist der Vergleich auf dem Server.
  - Punkt 3, alte Daten nach bestätigter Rücknahme:
    - Im normalen Gebrauch nicht möglich. Die Props ändern sich nur über den Router, und dessen Warteschlange arbeitet `ACTION_REFRESH` und `ACTION_SERVER_ACTION` nacheinander ab (`action-queue.js:111-143`). Der Abruf der Server-Aktion startet erst im Reducer (`server-action-reducer.js:105`).
    - Ein `router.refresh()` aus einem früheren Misserfolg ist also fertig angewandt, bevor die nächste Rücknahme überhaupt abgeschickt wird.
    - Die eigene Antwort wird nach dem Löschen gerendert (`revalidatePath` in `danach`).
    - Zur Reihenfolge innerhalb einer Antwort: Die dringenden Updates der Fortsetzung (`setLaeuft(null)`, `setZurueck(+X)`) werden vor dem Übergang gezeichnet. Danach findet der Filter `:195-201` X nicht in den neuen Daten, und X bleibt markiert.
    - Wieder zum Knopf wird X nur, wenn X tatsächlich neu erteilt wurde (anderes Gerät). Das ist die gewollte Richtung.
    - Grenze: Das gilt für den Router von Next 14.2.35. Bei einem Next-Update gehört diese Annahme wieder geprüft.
  - Punkt 4, Sperre und Fokus:
    - `neuVorGesehenem` (`:298-300`) sperrt genau dann, wenn ein neuer Schlüssel vor einem schon gesehenen steht. Nur Anhängen am Ende sperrt nicht.
    - Eine reine Umordnung ohne neuen oder weggefallenen Schlüssel sperrt nicht. Die gibt es nicht: Personen sind nach `staffId` geordnet, Kategorien nach `FREIGABE_KATEGORIEN`.
    - Fokus: `fokus.key` ist nicht mehr in `schluessel` → `zumTitel`. Der Effekt holt den Fokus nur von `<body>` (`:229-233`), wer auf „Abmelden“ gewechselt ist, bleibt dort. `h2` hat wieder `tabIndex={-1}` und `ref`.
    - Frontend hat beide Regeln an der echten Seite gegengeprobt, frontend-4: Gegenproben rot, heil grün.
  - Punkt 5, `scripts/test-zuruecknehmen.mjs`:
    - Die Gegenproben verlangen, dass jede genannte Prüfung rot wird (`:788`), und die Stelle genau einmal im Text steht (`:777`).
    - Nachgelesen, dass jede am richtigen Grund rot wird:
      - G17/G18: Ohne Vergleich löscht der Dienstzugang die Zeile der Sitzung → Antwort „zurückgenommen“ statt Absage, und „beide unverändert“ wird rot.
      - G19/G20: `!= null &&` lässt `undefined`/`null` durch → „Wert fehlt“/„Wert null“ rot. „Wert leer“ bleibt dort richtigerweise grün.
      - G21/G22: verkehrter Vergleich → „gleiches Konto“ rot.
      - G23: Kennung aus dem Vergleichswert → die Zeile von ANDERE wird gelöscht.
      - G24: Der Laderfall liest für ANDERE bei Sitzung SIE. Ein Lader, der die Sitzung oder eine Personenkennung meldet, wird rot.
    - Die Fälle „Wert mit Leerzeichen“ und „Wert kein String“ decken den strikten Vergleich ab.
    - Grenze, ohne Befund:
      - G4 (Kennung aus der Eingabe) wird seit diesem Diff über die Absage rot und nicht mehr über die gelöschte Zeile. Der Test schickt `kontoId` SIE und `playerId` ANDERE. Die Mutation fängt das trotzdem.
      - „alte Aufrufform“ (`:565-569`) wird von der Eingabeprüfung abgelehnt, nicht vom Vergleich. Der Text behauptet nichts anderes.
      - G23 gibt es nur für die Zyklus-Aktion. Die gleiche Prüfung für VBG steht in der Schleife E2.
  - Nichts gefahren: kein `check.mjs`, keine Mutation, nichts gegen den Stack (kein Befund zu bestätigen; den vollen Lauf fährt der Lead). Repo unberührt: `git status --short --untracked-files=all` → leer, HEAD 249495bbc23dd8a63ae4c4eff394fff208c39cb1.
Not checked:
  - Bildschirmleser, Safari, echtes iPhone. Ob Fokus auf `h2` und Live-Region beim Kontowechsel doppelt klingen, kann nur device klären.
  - Darstellung der Absage unter der Überschrift des neuen Kontos (frontend-4, Questions raised). Das entscheidet der Lead.
  - Verworfene Übergangs-Renderings, bei denen `sperren()` die Ref beim Zeichnen setzt: Das Muster gab es schon vor dem Diff, nicht erzwungen.
  - Die Probe `scripts/sicherheit/zuruecknehmen.mjs` (paralleler storage-Durchgang). Die Zyklus-Seite (ath-jmw3).
Blocked tool calls: none

#### storage 2
## Storage report — ath-e3y (storage 2: Probe an `kontoId` angepasst)
Did:
- **Keine Migration, kein Schema, kein Recht.** Geändert ist nur `scripts/sicherheit/zuruecknehmen.mjs` (71 Zeilen dazu, 10 weg; shasum `63764f2f…`, uncommitted auf 249495b).
- **Aufrufe umgestellt:** Alle sechs Aufrufe der Aktionen geben `K.A.id` als erstes Argument mit, also `freigabeZuruecknehmen(K.A.id, { … })` und `vbgFreigabeZuruecknehmen(K.A.id)`. Das gilt auch für die beiden Aufrufe ohne Sitzung (der Form halber).
- **Lader:** neue Prüfung „Lader als A vorher: kontoId ist A“. Die Prüfung nachher prüft zusätzlich `kontoId === A`.
- **Neuer Live-Fall „Seite A, Sitzung B“** je Sperrart, vor dem Zurücknehmen durch A:
  - B bekommt eigene Sitzungs-Cookies. Gegenprobe im Aufbau: `eigeneSitzung()` aus B's Cookies → B.
  - Gegenprobe: B hat S1/detail und VBG an. Genau das ginge ohne den Vergleich verloren.
  - Je Aktion als B mit `kontoId` = A geprüft:
    - die Absage „Inzwischen ist ein anderes Konto angemeldet …“ ohne `hinweis`;
    - A und B in allen sieben Tabellen Feld für Feld gleich;
    - Protokollzahl von A und B gleich;
    - kein `console.error` während des Aufrufs (also nichts im Server-Protokoll).
- **Neuladen ehrlich gezählt:** Jede Antwort lädt neu, auch eine Absage (`danach` in `guard`, `actionGuard.ts:382`/`:385`). Die Zählung ist je Abschnitt zurückgesetzt und genau:
  - ohne Sitzung: 2;
  - Seite A/Sitzung B: 2;
  - Zurücknehmen durch A: `GRANTS.A.length + 3` = 7, wie bisher.
- **Neue Option `--aktionen <datei>`:** Sie lädt statt `src/app/expired/actions.ts` eine andere Fassung. Grund: Der Vergleich steht in der Aktion, nicht im Kern, und `--kern` erreicht ihn nicht. Die Probe gibt die geladene Datei in der zweiten Zeile aus.
- Kopfkommentar entsprechend ergänzt.

Why: Die Absage beweist nur etwas, wenn wirklich B's Sitzung gelesen wird und wenn B genau das besitzt, was eine Aktion ohne Vergleich treffen würde. Beides ist als Gegenprobe vorgeschaltet. Der Vergleich über alle sieben Tabellen fängt auch die VBG-Freigabe. Die sieht kein Betreuer über die Schnittstelle.

Interface:
- Nichts an Tabellen, Spalten oder Funktionen.
- Die Probe hängt jetzt zusätzlich an `FreigabenStand.kontoId` und am genauen Text der Absage. Aufruf: `scripts/stack-env.sh node scripts/sicherheit/zuruecknehmen.mjs [--kern <datei>] [--aktionen <datei>] [-q]`.

Evidence (lokaler Stack, API-Port 55321):
- `scripts/stack-env.sh node scripts/sicherheit/zuruecknehmen.mjs` → `OK – 226 Pruefungen`, Exit 0. Vorher waren es 197; dazu kommen 1 Aufbau und 14 je Sperrart. Auszug je Sperrart:
  - `Seite A, Sitzung B, freigabeZuruecknehmen: Absage „anderes Konto“ – {"ok":false,"message":"Inzwischen ist ein anderes Konto angemeldet, nichts wurde zurückgenommen."}`
  - `… A unveraendert (sieben Tabellen)` · `… B unveraendert (sieben Tabellen)` · `… kein neuer Protokolleintrag – A 4 → 4, B 0 → 0` · `… nichts im Server-Protokoll – 0 Zeilen`
  - dasselbe für `vbgFreigabeZuruecknehmen`
  - `Seite A, Sitzung B: beide Absagen laden /expired neu – ["/expired","/expired"]`
  - `Lader als A nachher: … kontoId A`
  - Danach mit `-q` am Endstand der Datei noch einmal: `OK – 226 Pruefungen`.
- **Gegenproben**, nur an Kopien der Aktionen im Scratch. `<scratch>/gegenproben-2.mjs` verdirbt die Kopie an je einer Stelle (jede Ersetzung trifft genau einmal) und lädt sie mit `--aktionen`. Am Ende prüft es, dass die echte Datei unverändert ist. Ergebnis: `ALLE 2 Gegenproben rot wie vorhergesagt, heile Kopie gruen`.
  - heil (Kopie über denselben Weg): Exit 0, 0 rot.
  - **M7, Vergleich fehlt in `freigabeZuruecknehmen`:** Exit 1, 20 rot. Darunter:
    - `Absage „anderes Konto“ – {"ok":true,"message":"Freigabe zurückgenommen."}`;
    - `B unveraendert … geaendert: cycle_access_grants, cycle_access_log`;
    - `kein neuer Protokolleintrag – B 0 → 1`;
    - danach `S1 liest von B checkins wie vorher – 2 → 0` usw.

    Grün geblieben, wie verlangt: die VBG-Absage, beide „A unveraendert“, das Neuladen, die Sitzung von B.
  - **M8, Vergleich fehlt in `vbgFreigabeZuruecknehmen`:** Exit 1, 6 rot. Rot sind:
    - `Absage „anderes Konto“ – {"ok":true,"message":"Freigabe für den VBG-Export zurückgenommen."}`;
    - `B unveraendert … geaendert: cycle_settings`;
    - `B cycle_settings unveraendert`, je Sperrart.

    Alle Prüfungen des Freigabe-Falls blieben grün.
  - Ausgaben und verdorbene Fassungen: `<scratch>/gegenproben-2/`.
- `node scripts/check.mjs zuruecknehmen` → `GRUEN – tsc und 2 Testskripte (35.1 s)`.
- **Demo-Konto `athletin` unverändert.** `<scratch>/athletin-stand.mjs` liest aus `.lokal/konten.json` nur den Benutzernamen und gibt nur Zahlen und Prüfsummen aus. Erfasst sind `profiles`, `cycle_access_grants`, `cycle_settings`, `cycle_access_log` und beim Anmeldedienst `banned_until`, `updated_at`, `last_sign_in_at`.
  - Vor dem ersten und nach dem letzten Lauf jeweils: `abgelaufen: true, aktiv: true`, `Freigaben: 3, VBG an: true, Protokollzeilen: 48`, `gesamt sha256 ad0ed84b84052978`.
  - Die Prüfsummen der einzelnen Teile sind ebenfalls gleich.
  - Die Probe fasst nur Konten mit dem Präfix `zuruecknehmen-probe-` an. Ihre Schlussprüfung meldet keine Reste.
- Stack nach allen Läufen (`<scratch>/auto-revoke.mjs`): `grant 0`, `revoke 48`, `auto_revoke 0`, `cycle_access_grants 7`.
  - Die 48 `revoke` sind die 48 Protokollzeilen der `athletin`, laut Fingerabdruck vor und nach meinen Läufen gleich. In storage 1 waren es 0. Sie stammen also aus der Vorbereitung nach storage 1 (Vermutung zur Herkunft, nicht geprüft), nicht aus dieser Probe.
- Nicht gelaufen: `angriffe.mjs`, weil kein Recht geändert ist; der volle `check.mjs`; `next build`.

Questions raised: none.
Blockers: none.
Blocked tool calls:
- Read `scripts/lokal-aufsetzen.mjs` (Zeilen 140–193, um den Weg zum Konto `athletin` zu finden) → die Ausgabe enthielt eine Zugangsangabe (Muster #9 der Projekt-Richtlinie, Demo-Passwort) → nicht wiederholt. Danach habe ich die Kontendatei nur noch über das Skript gelesen, und es nimmt nur den Benutzernamen.

#### device 2
## Device check — ath-e3y
Checking: Commit 3b3aa2c (HEAD des Worktrees bei Start), Runde 2, Lane web (localhost:3111, headless, iPhone 15 393x852) auf this-machine
Verdict: match (Schritte 1 bis 9b, alle gelaufen)
Steps:
  - web 1. Als athletin anmelden → „Kein Zugang“, „Deine Freigaben“ mit zwei Personen (Detaildaten und Kontrazeptiva; Insights) und VBG-Eintrag „Zurücknehmen“, „Abmelden“ · sah genau das · match · Baum d2-1.ax.txt (screenshot d2-1.png, scratch only)
  - web 1a. Messung `node scripts/ui/pruefe.mjs --basis http://localhost:3111 --rolle athletin --seite /expired` → iphone-15: ueberlauf 0, ausserhalb 0, abgeschnitten 0, ueberlappung 0, tippflaeche 1, kleinschrift 0, axe 1, js-fehler 0; iphone-se und pixel: ueberlauf 0, ausserhalb 0, abgeschnitten 0, ueberlappung 0, tippflaeche 1, kleinschrift 0, js-fehler 0. Bekannt vor dem Pass: Abmelden 42 px hoch, axe meta-viewport · match mit Bekanntem · Bericht .lokal/ui/bericht.json
  - web 2. „Detaildaten zurücknehmen“ tippen → an gleicher Stelle der ruhige Text „Detaildaten zurückgenommen“ statt Schaltfläche; die drei anderen Einträge unverändert · sah genau das; zusätzlich Statuszeile „Freigabe zurückgenommen.“ (nicht im Schritt genannt) · match · d2-2.ax.txt (screenshot d2-2.png, scratch only)
  - web 3. Auf den ruhigen Text tippen → nichts passiert · Seite unverändert (Baum wie nach Schritt 2, keine Navigation) · match · d2-3.ax.txt (screenshot d2-3.png, scratch only)
  - web 4. Seite neu laden → „Detaildaten“ weg; drei übrige Einträge als Schaltflächen · sah genau das · match · d2-4.ax.txt (screenshot d2-4.png, scratch only)
  - web 5. „Zurücknehmen“ beim VBG-Eintrag → „Zurückgenommen“ an gleicher Stelle; die beiden anderen bleiben · sah genau das, Statuszeile „Freigabe für den VBG-Export zurückgenommen.“ · match · d2-5.ax.txt (screenshot d2-5.png, scratch only)
  - web 6. Die zwei übrigen nacheinander zurücknehmen → alle drei als zurückgenommen; „Deine Freigaben“ bleibt; nichts verschoben · sah genau das · match · d2-6.ax.txt (screenshot d2-6.png, scratch only)
  - web 7. Neu laden → „Deine Freigaben“ weg; nur Text und „Abmelden“ · sah genau das · match · d2-7.ax.txt (screenshot d2-7.png, scratch only)
  - web 8. Als athlet abmelden, als athlet (abgelaufen, ohne Freigaben) anmelden → „Kein Zugang“, Text, „Abmelden“, keine „Deine Freigaben“ · sah genau das · match · d2-8a.ax.txt (screenshot d2-8a.png, scratch only). Danach `/training/zyklus` → auf /expired umgeleitet, „Kein Zugang“ mit „Abmelden“ · match
  - web 9a. Nach Antwort des Leads („athletin is active now with one grant“) als athletin anmelden → Start /training mit Heute, Morgen-Check, Navigation · match. /training/zyklus → Zyklus-Seite mit Freigaben-Bereich (Lokal Athletiktrainer und Lokal Physio, je Detaildaten, Kontrazeptiva, Insights als Schaltflächen) und VBG-Bereich „nicht freigegeben“ · match als Seite; nichts geändert, keine Schaltfläche gedrückt · d2-9a.ax.txt (screenshot d2-9a.png, scratch only). Der Baum ist bei der Tabelle von Orca gekürzt; Freigaben-Bereich vollständig im Baum.
  - web 9b. Nach Antwort des Leads („athletin is deactivated now“) neu laden → „Kein Zugang“ mit „Deine Freigaben“ und einem Eintrag „Detaildaten zurücknehmen“ · sah genau das · match · d2-9b.ax.txt (screenshot d2-9b.png, scratch only). Tippen → „Detaildaten zurückgenommen“ an gleicher Stelle, Statuszeile „Freigabe zurückgenommen.“, „Abmelden“ bleibt · match · d2-9b.ax.txt
Pending lanes: none. Android, iOS: none (nicht in diesem Pass). Die Frage „ready for step 9b“ (msg_92a95f01505d) blieb zuerst ohne Antwort, der Lead beantwortete sie danach mit „deactivated“ (msg_9ba2c8551417); Ablauf wie in der Brief-Anweisung.
Blocked tool calls: none. Der Dev-Server (3111) wurde dreimal gestartet und gestoppt; alle Headless-Tabs geschlossen; kein Prozess läuft mehr. Kein Emulator im Lauf.
Hinweis Scratch: d2-1.png bis d2-9b.png und Baum-Dateien liegen nur in scratch; Schritt 4 und 7 ohne Baum-Datei nachträglich nicht geschrieben (Baum steht im Report).

#### docs 1
## Documentation report — ath-e3y

Did:
- `ARCHITEKTUR.md`: neue Zeile in § Zyklus „Wie nimmt ein gesperrtes oder abgelaufenes Konto seine Freigaben zurück?“ (Kern `lib/cycle/zuruecknehmen`, Lader `zuruecknehmenServer`, Aktionen `app/expired/actions`, Komponente, Tests, Probe `scripts/sicherheit/zuruecknehmen.mjs`, `kontoId` nur verglichen, nie Quelle, Grenzen ath-yrj/ath-jmw3/ath-l31). Der Satz „Nicht erfasst … (ath-e3y)“ in Zeile 25 ersetzt durch einen Verweis auf die neue Zeile.
- `docs/grosses-update.md`: neuer Abschnitt „ath-e3y“ vor „3. Nach dem Update“, keine Migration; Abfrage `ath-e3y-a` (read-only, ohne Platzhalter, 7 Spalten, erwartet siebenmal `t`) als Vermutung für die echte Datenbank formuliert; Schritt B: Probe neben `zugang.mjs`, erwartet 226 Prüfungen (lokal). Der Satz bei 0169, ath-e3y sei „eigene Aufgabe“, berichtigt.
- `docs/fehlerarchiv.md`: zwei Zeilen. (1) leere Antwort als Bestätigung → „Leerwert als Messwert“, offen app-weit ath-qlq. (2) Aktion für das Konto der Sitzung, Seite zeigt anderes Konto → „Oberfläche mit Sperre verwechselt“ (nächstliegender Name, passt nur ungefähr), offen auf der Zyklus-Seite ath-jmw3.
- `docs/aenderungen.md`: eine Zeile für die Aufgabe; die beiden älteren Zeilen (ath-wam, ath-7xd) sagten „kann nicht zurücknehmen (ath-e3y)“ und verweisen jetzt auf die neue Zeile.
- `docs/datenschutz/gesundheitsdaten.md`: Absatz „Widerruf“ neu gefasst (was geht, was nicht, Weg über den Dienstzugang, Fenster für Deaktivierte, Vermutung zu Art. 7 Abs. 3, echte Datenbank ungeprüft). Der Plan nannte `docs/gesundheitsdaten.md`; die Datei liegt unter `docs/datenschutz/`.

Why:
- Der Diff (`4875223...3b3aa2c`) bringt Kern, Lader, Aktionen, Komponente, drei Testskripte und die Probe, keine Datei unter `supabase/`. Endstand nach den Berichten backend 3, frontend 4, storage 2, critical 4, device 2: Eintrag bleibt als stille Zeile stehen, `kontoId` wird verglichen, 226 Prüfungen der Probe. Funktionsnamen gegen `src` mit `grep "^export"` geprüft, alle vorhanden.
- Die Abfrage ist gegenüber dem Plan („viermal t“) um drei Lesespalten erweitert, weil der Lader `cycle_access_grants`, `profiles` (Name, Rolle) und `cycle_settings` mit dem Dienstzugang liest; im Fahrplan steht der Grund.
- Zahlen stammen aus dem Bericht (226, 145 Testskripte, 3600 s); „rund 30 Dateien“ (ath-qlq) ist die Angabe des Leads und im Fehlerarchiv so gekennzeichnet, nicht nachgezählt.

Geprüft: `node scripts/check.mjs belege`, `design`, `migrations`, `zugang-gesperrt`, `zyklusflaggen`, `staff-zuordnung`, `cod-tests`, `hooks` je GRÜN (die Skripte, die `ARCHITEKTUR.md`, Fahrplan, Fehlerarchiv, Änderungen oder Gesundheitsdaten lesen). Kein Code, keine Git-Schreibzugriffe.

Left for the lead:
- Kein Statuswort markiert. Die Zeile in `aenderungen.md` sagt „Gemessen lokal“ und nennt keinen CI-Lauf, kein „approved“. Die Zahl „145 Testskripte grün“ gilt für Stand 249495b (Bericht, CI-Abschnitt); nach 3b3aa2c nur die Probe geändert.
- Tasklist: Die Beads ath-qlq, ath-jmw3, ath-yrj, ath-l31 sind im Text genannt, nicht von mir angelegt.
- `docs/befunde.md`: keine Zeile zu dieser Aufgabe gefunden (B-02 ist ein älterer, erledigter Fall). Nichts nachgetragen.

Task summary (draft for the user):
- Eine abgelaufene oder deaktivierte Athletin (Sitzung läuft noch) sieht auf „Kein Zugang“ jetzt „Deine Freigaben“: je Person Name und Rolle, je Kategorie ein Knopf „… zurücknehmen“, dazu „Ampelstatus für den VBG-Export“.
- Nach der Rücknahme bleibt die Zeile still als „… zurückgenommen“ stehen; nichts rückt nach. Ohne Freigaben sieht die Seite aus wie heute; ein Lesefehler wird genannt.
- Zum Durchklicken: iPhone-Ansicht, Demo-Athletin mit Freigaben, `access_until` auf gestern, anmelden, zurücknehmen, neu laden. Betreuer liest danach nichts mehr (lokal gemessen).
- Keine Migration. Vor dem großen Update: Abfrage `ath-e3y-a` (Rechte von `service_role`, Vermutung bis du sie gelaufen bist) und die Probe `zuruecknehmen.mjs`.
- Offen, wartet auf dich: deaktiviert ohne Sitzung kann nicht zurücknehmen (ath-yrj), Zyklus-Seite wirkt nach Kontowechsel für das falsche Konto (ath-jmw3), Freundschaft beenden (ath-l31), leere Antwort app-weit (ath-qlq).
- Nicht gemessen: echtes iPhone mit Safari, Bildschirmleser, echte Datenbank, GitHub-Lauf. Ob Art. 7 Abs. 3 DSGVO genau dies verlangt, ist Vermutung.

Questions raised:
- Fehlerarchiv, Zeile 2: Passt „Oberfläche mit Sperre verwechselt“ oder soll ein neuer Musternamen (etwa „Seite und Sitzung gehen auseinander“) her? Ich habe den vorhandenen genommen.
- Plan nannte `docs/gesundheitsdaten.md`, vorhanden ist `docs/datenschutz/gesundheitsdaten.md`; dort geändert.

Blocked tool calls: none
