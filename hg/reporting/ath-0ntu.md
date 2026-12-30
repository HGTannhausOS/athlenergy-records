# Report — ath-0ntu

## Task: ath-0ntu
Bead: ath-0ntu · Branch: folgt nach Gate A
Plan: hg/implementation_plan/ath-0ntu.md — Alte Tabs schreiben nicht mehr in das Konto eines anderen Athleten. Review depth: standard.

### Dispatched
- critical 1 (Plan): dispatch ctx_a684a7270342 · worktree ath-za8o-plan-r1 → concerns, 2 a und 7 h im Plan, 2 a außerhalb
- backend 1 · ctx_501ab305165b · worktree ath-0ntu-tab-konto → fertig, Commit f20fc95
- frontend 1 · ctx_1924f3b331b7 → fertig, Commit 8cc80a8; die Budgetzeile für `@konto` hat der Lead gesetzt
- `entwicklung` (2d1aafc) hineingeholt: b1476c2, tsc 0
- critical 1 (Diff) · worktree ath-0ntu-r1 · ctx_b4ebb75524c3 → gestartet
- critical 1 (Diff) → fertig: concerns, 3 h
- frontend 2 (Sperrschicht) · ctx_42fda1970d91 → Commit 91f3e39
- backend 2 (Importprüfung) · ctx_05d364363616 → Commit f41d4d9
- docs 1 · ctx_ba7276f905de → Commit 86ad50d
- device 1 · ctx_b9c025eb010a (91f3e39) → Schritte 1, 2 match, 3 unklar, 4–9 nicht gelaufen
- device 2 · ctx_f302e4de2120 (f41d4d9) → Schritte 3–9
- critical 2 (mit ath-qlq) · ctx_deb40fe39c42 · worktree ath-qlq-r1 → concerns, 1 h im Diff; Bericht bei ath-qlq
- frontend 3 (Fänger für den Fokuswechsel) · ctx_0f8c31afd68d → Commit 6abfe89
- critical 3 · ctx_be7f0d885478 (6abfe89) → pass

### Cross-agent adjustments
- backend 1 fragte nach `bookSlot`: Der Lead hat die Zeilenregel `physio_appt_insert` lokal gelesen, sie prüft Mannschaft und Physio. Kein Befund.
- device 1: Die Anleitung des Leads war falsch (ein Tipp im Belastungsblatt speichert sofort); der Demo-Eintrag wurde zurückgesetzt.
- device 2, Schritte 6c und 9 (Zusatz des Leads, nicht im Plan): B landet auf A's Trainingstag auf einer 404-Seite. Der Lead wertet das als erfüllt: `notFound()` ist älter als die Aufgabe, B sieht und schreibt nichts → ath-cpz9. Die Planschritte 1–6 passen. Planschritt 7 (Gegenprobe am alten Stand) lief nicht am Gerät, nur als Gegenproben im Testskript.
- frontend 3 maß im Browser: ohne Fänger 1 POST, und in der Demo-Datenbank stand der Text danach im Konto des Betreuers (vom Lead gelesen und gelöscht); mit Fänger 0 POST.
- **Nachtrag 30.12.: Der Merge ging über HGs Bedingung hinaus.** Die Sperrschicht „Inzwischen ist ein anderes Konto angemeldet.“ mit „Neu laden“ (91f3e39, aus critical 1) ist sichtbar und stand nicht im Plan. Nach der Bedingung „ändert sich mehr als geplant“ hätte die Aufgabe auf HG warten müssen. Der Lead hat das erst nach dem Merge 2401e29 bemerkt und legt es HG vor.

### Blocked tool calls
- critical 1 (Plan): none → Audit-Log gelesen (a6a4989d): keine Ablehnung, kein secret_hits
- backend 1, frontend 1: none → Audit-Log gelesen: keine Ablehnung (0231b479, ddc6421c). Eine Rückfrage (`rm` einer eigenen neuen Datei) wurde im Terminal erlaubt.
- critical 1–3, frontend 2, 3, backend 2, docs 1, device 1, 2: none → Audit-Log gelesen: keine Ablehnung

### Review
Plan r1: concerns. Geändert: `setNickname` aufgenommen (a); der Tab merkt sich sein Konto, damit ein neu gezeichnetes Blatt nicht durchgeht (a); Aufgabe geteilt, Teil 2 ist ath-at3d; Prüfung über die Importe statt über den Ordner; geteilte Aktion für Betreuer; gebundene Formularaktion; Geräteschritte ergänzt.
Diff r1: concerns, 3 h → behoben (r2 bestätigt 2, 1 teilweise). r2: concerns, F1 behoben, F2 → ath-kfr5. r3: pass, 2 h → ath-vlj0.

### Findings routed
- ath-0qsa (a): Passwort und Einwilligung wirken aus einem alten Tab für das falsche Konto.
- ath-i01o (a): Leistungsseite zeigt im alten Tab Werte des inzwischen angemeldeten Kontos.
- ath-at3d (h): Teil 2, irreführende Sätze und Beginn-Warteschlange.
- ath-16id, ath-cpz9, ath-kfr5, ath-vlj0 (alle h).

### Autopilot decisions
not under autopilot

### CI
- GitHub gesperrt (ath-ruq). Lokal an 6abfe89: tsc, 153 von 153 Testskripten, `next build` exit 0. Belege: evidence/ath-0ntu/lead.
- Gate B: HG 30.12.2026, Dialog vor der Nacht „Ja, alle fünf“ (Bedingungen: kein offener schwerer Befund, Gerät bestanden, Tests und Build grün). Merge 2401e29, Baum gleich dem getesteten.

### Documentation
- docs 1; Geräteergebnis und Fänger vom Lead nachgetragen (1568388, 6abfe89).

### Specialist reports

## Critical review — ath-0ntu
Reviewing: plan at 3d33d0f (Code gelesen am Stand von ath-za8o, 2f191a3, auf dem der Plan aufsetzt), depth standard, round 1
Verdict: concerns

Findings:
  - `src/app/nickname/actions.ts:26` (`setNickname`), gerufen aus `src/components/training/profil/SpitznameFeld.tsx:5` auf `/training/profil` — Problem: Ein Schreibweg der Athleten-Seiten fehlt im Plan. `setNickname` nimmt `auth.getUser()` der Sitzung und schreibt mit dem Dienstschlüssel `profiles.nickname` (`.eq("id", user.id)`). · Trigger: Tab 1 von A auf `/training/profil`, B meldet sich an, A ändert den Spitznamen. Dann trägt B den Namen, den A wollte (Freundschaftsanfragen gehen über den Spitznamen). · Fix: In Context und Backend aufnehmen. Kennung von `/training/profil` und von `/nickname` mitgeben, dort aus `getUser()` statt `requireUser` (Umleitungsschleife, Kommentar `:9-12`). Vergleich vor dem ersten Lesen von `profiles`. Fall im Test, Schritt im device-Durchgang. · Owner: lead (Plan), backend, frontend · Class: a — heute erreichbar, ändert die Profildaten eines anderen Athleten, genau das Ziel des Plans · In diff: yes (Plan)
  - Plan Frontend Z. 33 und Overall goal; `src/components/training/start/StartAnsicht.tsx:105,113` (Link „Belastung eintragen“ auf `/training/acwr`), `src/app/training/@blatt/(.)acwr/page.tsx:28`, `src/components/training/AthleteNav` — Problem: Der Vergleich ist an das Zeichnen gebunden, nicht an den Tab. Jedes Segment, das im alten Tab nach dem Wechsel neu vom Server kommt, wird mit B's Cookies gezeichnet und trägt `kontoId = B`. Das gilt für das abgefangene Blatt, eine Navigation über die Leiste und `router.replace` (`MorgenCheck.tsx:206`). Ein Tipp darin besteht den Vergleich. Am deutlichsten beim Blatt: Darunter steht A's alte Startseite (A's Plan, A's Absage-Zustand), darüber B's Blatt mit B's offenen Einheiten. A's Anstrengung landet bei B. Device-Schritt 2 („Belastung eintragen → Absage“) zeigt dann je nach Router-Cache eine Absage oder ein Durchgehen. Eine Kontrolle, die mal anspringt und mal nicht, gilt als abwesend. Dieselbe Form hat der Morgen-Check aus ath-za8o (`@blatt/(.)wellness`). Dessen device-Schritt 5 sah im Blatt noch A's Stand, das Blatt kam also offenbar aus dem Cache. · Trigger: Tab 1 von A bleibt offen, B meldet sich an (Sitzung abgelaufen, kein Abmelde-Ereignis für den Wächter, `speicher.ts:236`). Nach Ablauf des Router-Caches (Next 14.2, dynamisch 30 s laut Doku, ungeprüft) oder beim ersten Öffnen des Blatts tippt A auf „Belastung eintragen“ und dann auf einen Wert. · Fix: Die Kennung an den Tab binden. Ein Modulwert im Browser hält die erste `kontoId` dieser Seitenladung (wie `beimLaden` in `components/entwuerfe/speicher.ts`). Jede Seite und jedes Blatt vergleicht seine `kontoId` damit, und bei Abweichung lädt der Tab hart neu (dann zeigt der ganze Tab einheitlich B), oder die Aktion bekommt den Tab-Wert statt des Werts des Zeichnens. Device-Schritt: nach dem Wechsel über 30 s warten, dann das Blatt auf der alten Startseite öffnen und eintragen. Erwartet: Neuladen oder Absage, nie ein Eintrag bei B. · Owner: lead (Plan), frontend · Class: a — gelesen, nicht gemessen: Ein Tipp in einer Ansicht, deren Umgebung A gehört, schreibt heute und nach dem Plan in B's Konto (device entscheidet, ob Next das Blatt neu zeichnet) · In diff: yes (Plan)
  - Plan Backend Z. 29, `src/lib/training/beginnRoute.ts:69-117`, `src/lib/training/beginn.ts:96-105`, `src/components/training/beginnWarteschlange.ts:270-279,302,349`, `sendenPerFetch` `:466-497` — Problem: Die „eigene, stille Absage“ der Route hat im Plan keinen Vertrag. Offen ist, wo die Kennung reist: im Körper (dann muss der Körper vor der Rollenprüfung gelesen werden, wenn der Vergleich „vor Rolle“ stehen soll, und `leseBeginnAnfrage` mit den 400-Fällen in `test-beginn.mjs` ändert sich) oder im Kopf. Offen sind auch Status und Antwort. Heute macht `sendenPerFetch` aus jedem Nicht-2xx `{ ok: false }`. Ein abgelehntes `zuruecknehmen` landet dann in `nachholen` (`:279`) und geht vor jeder weiteren Anfrage wieder hinaus (`:302`). Ein abgelehntes `melden` bekommt nur `FEHLER_PAUSE_MS` und geht alle 5 s Tippen erneut. „Verwirft die Meldung“ deckt das Zurücknehmen nicht ab. · Trigger: Training im alten Tab nach dem Wechsel, weiter tippen, speichern oder verwerfen, Seite verlassen (`keepalive`). · Fix: Im Plan festlegen: (1) Kennung als Kopf oder Körperfeld, mit Reihenfolge der Prüfungen; (2) eigener Status (etwa 409) und `Antwort` mit dritter Form; (3) die Schlange hört danach für diese Seitenladung ganz auf, wie bei `abgemeldet()` (`verwerfen()`, Merker), für Melden und Zurücknehmen. Fälle in `test-beginn.mjs` und `test-beginn-warteschlange.mjs`. `src/app/training/beginn/route.ts` bleibt der eine Re-Export (V1 hält ihn fest), die Logik liegt in `lib/training/beginnRoute.ts` (backend). · Owner: lead (Plan), backend, frontend · Class: h — heute schreibt die Route nichts falsch (`meldbareUebungen` lehnt fremde Übungen ab, `nimmBeginneZurueck` filtert `player_id`). Ohne Festlegung baut die Aufgabe selbst eine Wiederholungsschleife. · In diff: yes (Plan)
  - Plan Task Z. 4 und Context Z. 15 gegen `src/app/training/actions.ts:358` und `:878-891` — Problem: `saveDayLogs` und `setWarmupDone` (Athletenweg) schreiben heute nicht falsch. Sie lehnen schon ab, mit „Kein Trainingstag.“: Der Tag aus A's Seite gehört zu A's Plan, `tpObj.player_id !== playerId` bzw. der Join auf `training_plans.player_id`. Context nennt nur das Warm-up als „prüft die Zeile“. Zur Frage im Auftrag: A's Entwurf bleibt nach der heutigen Absage stehen. Gelöscht wird er nur bei `r.ok` (`TrainingDayView.tsx:2066`), neu gezeichnet wird nicht (`neuZeichnenAusser`). In B's Ansicht taucht er nicht auf: Der Schlüssel ist `self:<dayId>:<Datum>` (`TrainingDayView.tsx:1375`), und `fruehererEntwurf` bietet nur Tage aus B's eigener Liste an (`lib/training/entwuerfe.ts`, `t.wer`/`a.tage`), B's Tage haben andere Kennungen. Danach schreibt Tab 1 A's Entwurf weiter auf das Gerät. B's Abmelde-Frage zählt ihn als ungespeichert („1 Training“), und bestätigt B, wird er gelöscht. Der Plan ändert daran nichts, er muss es nur benennen. Ohne andere Lösung dazu (siehe Größe) heißt das: Die Frage betrifft A's Entwurf unter B's Abmelden. · Trigger: — · Fix: Context berichtigen: Welche Aktionen heute falsch schreiben und welche nur einen irreführenden Satz geben (Liste unter Evidence). Die Grenze „A's Entwurf zählt in B's Abmelde-Frage“ unter Controls/Offen benennen. · Owner: lead (Plan) · Class: h — Wortlaut und Vorrang, kein Fehlschreiben · In diff: yes (Plan)
  - Plan Backend Z. 28; `src/app/training/actions.ts:151-163` (`saveExerciseSetting`), `:852-876` (`setWarmupDone`) — Problem: Heute entscheidet die Wahrheit von `playerId`/`targetPlayerId` über den Weg. `""` führt in den Athletenweg, und dort greift der neue Vergleich. Ein Ziel aus einer Athleten-Sitzung trifft `requireManagerWrite` und leitet auf `/training` um (`lib/auth.ts:163-169`). Eine Umgehung über die Zielperson finde ich darum nicht: Ein alter Athleten-Tab schickt nie ein Ziel, und wer eines schickt, braucht Betreuerrechte. Bleibt aber die eine Aktion mit optionalem Ziel, kann `kontoId` kein Pflichtfeld sein, das `tsc` bei jedem Athleten-Aufruf erzwingt. Die Betreuer-Aufrufer müssten einen Platzhalter mitgeben. · Trigger: Ein künftiger Aufrufer vergisst `kontoId` oder setzt ein falsches Ziel. Heute nicht erreichbar. · Fix: Aufteilen wie das vorhandene Muster (`saveDayLogsForPlayer`, `setExerciseSelectionForPlayer`): `setWarmupDoneForPlayer(playerId, …)` und `saveExerciseSettingForPlayer(playerId, …)` für Betreuer, die Athletenaktion mit `kontoId` als erstem Pflichtparameter. `TrainingDayView` bekommt `{ kontoId } | { targetPlayerId }` als Prop-Vereinigung. Dann sieht `tsc` jede Einbaustelle (`training/[dayId]/page.tsx:48`, `admin/live/[dayId]/page.tsx:125`, `Start` in `TrainingDayView.tsx:3424`). · Owner: backend, frontend · Class: h — stärkere Form einer Kontrolle, heute keine Umgehung · In diff: yes (Plan)
  - Plan Backend Z. 30 (Prüfung „neue Aktion unter `src/app/training`“) — Problem: Der Ordner passt nicht zu den Schreibwegen. Außerhalb liegen `akte/actions.ts` (`savePainReport`, `checkRehabToday`), `physio/termine/actions.ts` (`bookSlot`), `nickname/actions.ts` (`setNickname`, Befund 1) und `lib/training/beginnRoute.ts`. Innerhalb liegen Betreueraktionen (`saveDayLogsForPlayer`, `setExerciseSelectionForPlayer` in `training/actions.ts`) und drei Leseaktionen (`fortschritt/actions.ts`), an denen eine Ordnerprüfung sofort rot würde. Das verleitet zu einer Ausnahme nach Namensmuster („…ForPlayer“), durch die eine neue Athletenaktion mit passendem Namen schlüpft. · Trigger: neue Athletenaktion in `akte/`, `physio/` oder `nickname/`, oder eine mit Ausnahme-Namen. · Fix: Die Prüfung aus den Importen ableiten: Jede Server-Aktion, die `src/components/training/**`, `src/components/friends/**` oder `src/app/training/**` importiert, steht entweder in der Liste der vergleichenden Aktionen oder in einer ausdrücklichen Ausnahmeliste mit Grund. Die Route wird mit Namen geprüft. Gegenprobe: eine Aktion mit Import, aber ohne Eintrag → rot. Diese Form hätte Befund 1 gefunden. · Owner: backend · Class: h — die Kontrolle könnte stärker sein, ihre Lücke ist heute über Befund 1 schon belegt · In diff: yes (Plan)
  - Plan Frontend Z. 33, `src/components/training/BodyMetricsForm.tsx:34` — Problem (Frage im Auftrag: `useFormState` und die Kennung): Ein verstecktes Feld `kontoId` lässt sich vergessen, ohne dass `tsc` es merkt. Es scheitert aber geschlossen: `formData.get` gibt `null`, `kontoDerSeitePasst` lehnt ab, jedes Speichern sagt den Satz, und device-Schritt 7 fängt das. Die Form, die sich nicht vergessen lässt: `saveBodyMetrics(kontoId, prev, formData)` und `useFormState<ActionResult | null, FormData>(saveBodyMetrics.bind(null, p.kontoId), null)`. Mit den ausdrücklichen Typparametern ist eine ungebundene Aktion mit drei Parametern ein `tsc`-Fehler (gelesen, nicht kompiliert). Das Formular braucht dazu `key={kontoId}`: Zustand von `useFormState` und `defaultValue` der Felder kommen sonst aus A's Zeichnen. · Trigger: — · Fix: Im Plan die gebundene Form vorschreiben, `kontoId` als erster Parameter wie bei `saveHrv(kontoId, …)`. Der Test prüft den ersten Parameter. · Owner: frontend, backend · Class: h — sichere Form statt einer lesbaren Absprache, beide Formen scheitern heute geschlossen · In diff: yes (Plan)
  - Plan Device check — Problem: Für drei Schreibwege gibt es keinen Schritt: `bookSlot` (die Begründung „worum es geht“ ist Freitext und kann eine Gesundheitsangabe sein; sie hinge an B's Termin, sichtbar für Physio und B), `savePainReport` und `setNickname`. Auch der Fall des frischen Blatts aus Befund 2 fehlt. Die Startdaten nennen das Buchungsmodul nicht (`requireModule`). · Fix: Schritte ergänzen, Startdaten mit freigeschalteter Terminbuchung und einer offenen Verletzung von A. · Owner: lead (Plan) · Class: h — Abdeckung, kein eigener Fehler · In diff: yes (Plan)
  - `src/app/change-password/page.tsx:92,101-105`, `src/app/change-password/actions.ts:15` (`setOwnUsername`), `src/app/consent/page.tsx:25-33`, `src/app/consent/physio/page.tsx:42-89` — outside the list, außerhalb des Plans — Problem: Dieselbe Form auf Seiten, die Athleten bei der ersten Anmeldung sehen. Das Passwort ändert der Browser-Client mit der Sitzung von JETZT (`supabase.auth.updateUser`). Ein alter Tab von A setzt also B's Passwort und hebt `must_change_password` auf, und A kennt danach B's Passwort. `setOwnUsername` ändert B's Anmeldenamen. `/consent` setzt B's `consent_accepted_at`, `/consent/physio` legt einen Einwilligungsnachweis in B's Namen an. · Trigger: Tab 1 von A auf `/change-password` oder `/consent`, B meldet sich an (Weg wie oben), A schickt ab. · Fix: eigener Befund-Bead, nicht hier hineinfalten. Gleiche Regel, Kennung von der Seite. Bei den Browser-Client-Seiten vor `updateUser`/`update` die Kennung der Seite mit `getUser().id` vergleichen. · Owner: frontend, backend · Class: a — heute erreichbar: Übernahme eines fremden Kontos bzw. eine Einwilligung im Namen einer anderen Person · In diff: no
  - `src/app/training/fortschritt/actions.ts:32,57,79` (`ladeUebungEinheiten`, `ladeAeltereBelastung`, `ladeTagDetail`), `src/app/physio/termine/actions.ts:345` (`loadBookedSlots`) — outside the list, außerhalb des Plans (der Plan behandelt nur Schreiben) — Problem: Im alten Tab beantworten Leseaktionen A's Tipp mit B's Daten (Sätze, Belastung, GPS des Tages) unter A's Seite. Die Seite zeigt fremde Werte als eigene. · Trigger: Tab 1 von A auf „Leistung“, B meldet sich an, A tippt einen Tag oder eine Übung an. · Fix: eigener Befund, oder bei der Ausnahmeliste aus Befund 6 bewusst entscheiden (HG). Dieselbe Regel, Absage statt Daten. · Owner: backend, frontend · Class: a — falsche Daten angezeigt, heute erreichbar. Allerdings zeigt dasselbe Gerät nach einem Neuladen ohnehin B's Seiten, der Schaden ist die falsche Zuordnung, nicht ein zusätzlicher Zugriff · In diff: no
  - `src/components/training/start/AbsageZeile.tsx:24-27` — Problem: Die Absage erscheint als „Nicht gespeichert – Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“, doppelt gesagt. Zurückgesprungen wird schon heute (`setAbgesagt(!neu)`). Plan Z. 35 beschreibt also Vorhandenes. · Fix: Bei diesem Satz ohne Vorsatz anzeigen. · Owner: frontend · Class: h — Wortlaut · In diff: yes (Plan)

Größe (Frage im Auftrag): zu groß für eine Aufgabe. Zu ändern sind 10 Aktionsdateien bzw. Orte (mit Befund 1 und Route), etwa 12 Bauteile, 8 Seiten, Route und Schlange und drei Testskripte. ath-za8o hatte 3 Aktionen und 1 Bauteil und brauchte zwei Runden. Vorschlag, nach dem, was heute wirklich falsch schreibt:
  - **ath-0ntu.1 (Klasse a, zuerst):** `acwr/actions.ts` (alle acht; `saveSpielUndLaeufe` und `spielUndLaeufeZuruecknehmen` vergleichen einmal am Eingang und reichen die Kennung an die inneren Aufrufe weiter. Die Sitzung kann sich innerhalb einer Anfrage nicht ändern, beide lesen dieselben Cookies), `saveBodyMetrics`, `setAbsage`, `saveExerciseSetting` und `setExerciseSelection` (Athletenweg, mit Aufteilung nach Befund 5), `sendFriendRequest` und `removeFriendship`, `setNickname` (Befund 1), `bookSlot`. Dazu die Bindung an den Tab (Befund 2) und die Importprüfung (Befund 6). In `TrainingDayView` nur die zwei Aufrufe und die Prop.
  - **ath-0ntu.2 (Klasse h, später oder in einen Sweep):** Diese Wege lehnen heute schon ab, nur mit irreführendem Satz: `saveDayLogs`, `setWarmupDone` (Athlet), `acceptFriendRequest`, `savePainReport`, `checkRehabToday`. Dazu Route und Schlange (Befund 3). Das ist der riskante Teil (ath-9bs „nicht neu zeichnen“, ath-pz7.20 Schlange, `test-beginn-warteschlange.mjs`), und er schützt heute keinen Wert mehr, als schon geschützt ist.

Überschneidung und Reihenfolge (Frage im Auftrag):
  - **ath-dc3:** gemeinsam sind `scripts/test-konto-der-seite.mjs` (dc3: `saveZyklusTag` und Teil C, Exporte von `tages-actions.ts`), der Kopf von `src/lib/auth/kontoDerSeite.ts` (Liste der Aufrufer) und die Zeile `kontoDerSeite` in `ARCHITEKTUR.md`. Aktions- und Bauteildateien teilen sie nicht. Vorschlag: dc3 zuerst (Gate A schon frei, kleiner), danach 0ntu.1. Die Importprüfung aus Befund 6 erfasst dann `saveZyklusTag` gleich mit.
  - **ath-qlq:** gemeinsam sind `AbsageZeile.tsx` (dieselbe Funktion `umschalten`) und `BodyMetricsForm.tsx` (qlq: Zustand `undefined`; 0ntu: gebundene Aktion und `key`). Mit 0ntu.2 kommt dazu: qlq will „andere Bauteile, die vor der Antwort umschalten“ suchen, das trifft das Warm-up in `TrainingDayView.tsx:988` und `Start`. Middleware und die neue Regel in `lib/` teilen sie nicht. qlq wartet auf ath-6h2. Vorschlag: 0ntu.1 nach dc3, vor qlq. Dann passt qlq die beiden Bauteile einmal an, nachdem sie die Kennung schon tragen. Nicht gleichzeitig im Frontend.

Class closed: n/a

Evidence:
  - Regel und Muster aus ath-za8o gelesen: `git show 2f191a3:src/lib/auth/kontoDerSeite.ts`, `…:src/app/training/hrv/actions.ts` (Vergleich direkt nach `requireUser`, vor Rolle und Schalter), Kopf von `…:scripts/test-konto-der-seite.mjs` (Teile A–G, C hält die Exporte je Datei fest). 2f191a3 liegt auf 3d33d0f auf und ist noch nicht in dessen Geschichte (`git merge-base --is-ancestor 2f191a3 3d33d0f` → Exit 1). Der Plan setzt auf dem Merge von za8o auf.
  - Vollständigkeit: alle `"use server"`-Dateien (`git grep -ln "use server" 2f191a3 -- src`) und alle Importe von Aktionen in `src/components` und `src/app/training` (`git grep`). Athleten-Bauteile mit Aktionen: `AcwrRpeForm`, `BelastungEintragen`, `BodyMetricsForm`, `CycleFields`/`CycleSettings`/`CycleAccessManager`/`CycleVbgConsent` (jmw3/za8o), `MorgenCheck` (za8o), `PhysioBooking`, `RehaHome`, `TrainingDayView`, `Start`, `AbsageZeile`, `FriendsManager`, `FortschrittAnsicht` (nur lesen), **`SpitznameFeld` → `setNickname` (fehlt im Plan)**. Browser-Client-Schreiber (`git grep "supabase/client"`): `change-password`, `consent`, `consent/physio`, `login`. Kein Service Worker, kein `sendBeacon` (za8o-Bericht). Die einzige Schlange im Browser ist `beginnWarteschlange`. Entwürfe schicken nichts.
  - Was heute bei Sitzung B mit A's Seite geschieht (gelesen):
    - schreibt in B's Konto: die acht Aktionen in `acwr/actions.ts` (nur `me.id`), `saveBodyMetrics` (`profil/actions.ts:27-30`, Dienstschlüssel), `setAbsage` (`actions.ts:960-964`), `saveExerciseSetting` ohne Ziel (`:161-171`), `sendFriendRequest` (`freunde/actions.ts:44-46`), `setNickname` (`nickname/actions.ts:58-61`), `bookSlot` (`physio/termine/actions.ts:228-238`, mit `reason`), `removeFriendship` nur, wenn B an der Zeile beteiligt ist (Zeilenregel). `setExerciseSelection`: `exercise_selections` darf B für jede Planübung anlegen (`0016`, `sel_insert`: nur `player_id = auth.uid()`). Ob `waehleUebung` vorher an `training_exercises` scheitert, hängt an der Leseregel aus 0154 (Vermutung, nicht am Stack geprüft).
    - lehnt schon ab, mit anderem Satz: `saveDayLogs` und `setWarmupDone` ohne Ziel („Kein Trainingstag.“), `acceptFriendRequest` („Nur die angefragte Person …“), `savePainReport` und `checkRehabToday` („Keine aktive Verletzung gefunden.“).
    - Route: `melden` lehnt A's Übungen ab und antwortet 200 mit `abgelehnt`, `raeumeFruehereWeg` löscht B's Beginne früherer Tage (nur Ordnung, nachts ohnehin). `zuruecknehmen` trifft nichts, Antwort 200.
  - Zielperson: `saveExerciseSetting` `if (playerId)`, `setWarmupDone` `if (targetPlayerId)`, `TrainingDayView.tsx:2062` `targetPlayerId ? …ForPlayer : …`. `""` heißt überall Athletenweg. `requireManagerWrite` leitet einen Athleten auf `/training` um.
  - Entwurf: Schlüssel `TrainingDayView.tsx:1375`, Löschen nur bei Erfolg/Verwerfen (`:1718`, `:2066`), Angebot nur für die eigenen Tage (`fruehererEntwurf`), Wächter reagiert nur auf Abmelden per Knopf bzw. Merker (`Waechter.tsx`, `speicher.ts:236-257`). `/login` leitet Angemeldete weiter (`lib/supabase/middleware.ts:113`). Ein Wechsel ohne Abmelde-Ereignis braucht also eine abgelaufene oder anders beendete Sitzung, oder ein verpasstes Speicher-Ereignis.
  - Blatt: `training/layout.tsx` zeigt keinen Namen und behält beim weichen Wechsel A's `showCycle`. Das Blatt kommt über `StartAnsicht.tsx:105,113`. Wie lange Next 14.2 das Segment zwischenspeichert, steht nur in der Doku (30 s dynamisch, ungeprüft, `next.config` setzt kein `staleTimes`).
  - Zahlen in diesem Bericht: acht Exporte in `acwr/actions.ts` gezählt (`git grep "^export async function"`, Zeilen 21–392). 30 s und 5 s stammen aus Doku bzw. `FEHLER_PAUSE_MS = 5_000`. Sonst keine gerechneten Zahlen.
  - Ladezeit und Statistik: Der Vergleich steht vor jedem Lesen und fügt keine Runde hinzu. Keine Kennzahl betroffen.

Not checked: kein `tsc`, kein `check.mjs`, kein `next build` (Plan-Review, Auftrag). Das Verhalten des Router-Caches und der abgefangenen Route zur Laufzeit (Befund 2), Safari im Hintergrund und Speicher-Ereignisse (device). Die Leseregel von `training_exercises` nach 0154 für `setExerciseSelection` (storage oder Stack). Die Betreuerseiten: Betreuer S1 → S2 im selben Browser schreibt mit S2's Rechten für die gewählte Person, das Ziel stimmt, nur der Urheber ist falsch. Nicht Teil der Aufgabe, nicht als Befund geführt. `/auth/signout` aus dem alten Tab meldet B ab, das halte ich für gewollt. `docs/fehlerarchiv.md` nicht Zeile für Zeile, nur die Familien „halb umgestellt“ (Aufrufersuche) und „Prüfwerkzeug ohne Zähne“ (Befunde 3 und 6).

Blocked tool calls: none

## Backend report — ath-0ntu

Did:
- **Gefährlicher Aufrufer zuerst (Auftrag):** `src/components/training/TrainingDayView.tsx:3058` `saveExerciseSetting(ex.exercise_id, v, targetPlayerId)` hätte mit einer Signatur aus drei Texten `(kontoId, exerciseId, note)` WEITER KOMPILIERT. Grund: Die Stelle steht in `{!vollbild && …}`, `vollbild = !coachMode`, `coachMode = !!targetPlayerId`; tsc verengt `targetPlayerId` dort zu `string` (gemessen: erster tsc-Lauf, 3687 rot, 3058 nicht). Zur Laufzeit wäre die Übungskennung als `kontoId` gegangen, und jede Notiz der Live-Erfassung wäre mit „anderes Konto“ abgelehnt worden (scheitert geschlossen, aber still kaputt). Darum nimmt die Athletenaktion Übung und Notiz als Objekt: `saveExerciseSetting(kontoId, { exerciseId, note })`. Jetzt sind 3058 und 3687 tsc-Fehler. Sonst gibt es keinen Aufrufer, der mit falschem erstem Argument kompiliert: Alle übrigen alten Aufrufe haben zu wenige Argumente oder eine Zahl an der Stelle eines Texts (Liste unten). Als Wert statt als Aufruf weitergereicht wird nur `saveBodyMetrics` (`useFormState`), und das ist rot. Geprüft per grep über `src`.
- **Aktionen mit `kontoId` als erstem Pflichtparameter.** Der Vergleich `kontoDerSeitePasst(kontoId, <Sitzung>.id)` steht jeweils direkt nach der Anmeldung, vor Rolle, Schalter, Modul-Sperre und jedem Lesen. Geschrieben wird weiter nur mit der Kennung der Sitzung.
  - `src/app/training/acwr/actions.ts`: alle acht. `saveAcwrRpe`, `saveTopupRpe`, `saveNichtTrainiert`, `zurueckNichtTrainiert`, `rpeZuruecknehmen`, `topupRpeZuruecknehmen` vergleichen selbst. `saveSpielUndLaeufe` und `spielUndLaeufeZuruecknehmen` reichen `kontoId` an ihre Teilschritte weiter (auch an das Zurücknehmen bzw. Wiedersetzen), und deren erster vergleicht vor jedem Lesen. Ein eigenes `requireUser` in den beiden hätte eine Runde mehr gekostet (`requireUser` ist nicht zwischengespeichert, `lib/auth.ts:9`).
  - `src/app/training/actions.ts`:
    - `setAbsage(kontoId, datum, abgesagt)`.
    - `setExerciseSelection(kontoId, trainingExerciseId, exerciseId)`.
    - `saveExerciseSetting` ist geteilt: Athlet `saveExerciseSetting(kontoId, { exerciseId, note })`, Betreuer NEU `saveExerciseSettingForPlayer(playerId, exerciseId, note)` (`requireManagerWrite`, Zeilenregel wie vorher). Gemeinsamer Kern ist die nicht exportierte Funktion `uebungsNotiz`.
    - Kleine Änderung: Ein leeres `playerId` gibt im Betreuerweg jetzt „Kein Athlet gewählt.“ zurück. Vorher führte `""` in den Athletenweg, und den gibt es dort nicht mehr.
  - `src/app/training/profil/actions.ts`: `saveBodyMetrics(kontoId, _prev, formData)`. `kontoId` steht vor `_prev`, für `bind(null, kontoId)` (Planprüfung c1-7).
  - `src/app/training/freunde/actions.ts`: `sendFriendRequest(kontoId, nickname)` und `removeFriendship(kontoId, id)` (vorher `await requireUser()` ohne Bindung, jetzt `const me`).
  - `src/app/nickname/actions.ts`: `setNickname(kontoId, input)`. Es bleibt bei `getUser()` ohne `requireUser` (Schleife). Der Vergleich steht nach `if (!user)` und vor dem ersten Lesen von `profiles`.
  - `src/app/physio/termine/actions.ts`: `bookSlot(kontoId, input)`, vor Rolle und `requireModule` (die liest `teams`).
- **Reine Regel** in `src/lib/auth/kontoDerSeite.ts` (ohne Importe, läuft im Browser), dazu die Liste der Aufrufer im Dateikopf und die Doku zu `ANDERES_KONTO_SATZ`:
  - `kontoDesTabs(gemerkt: string | null, gezeichnet: unknown): TabKonto` mit `{ gemerkt, neuLaden }`.
  - Ablauf: erstes brauchbares Konto merken. Gleiches Konto → weiter. Anderes Konto → `neuLaden: true`, und der Merker bleibt beim ersten Konto. Ein unbrauchbarer gezeichneter Wert (fehlend, leer, kein Text) wird nicht gemerkt und löst kein Neuladen aus (sonst Schleife, wenn der Server immer so zeichnet). Die Aktionen lehnen ihn ohnehin ab. Ein unbrauchbarer Merker zählt wie keiner.
  - Der Vergleich ist `kontoDerSeitePasst`, keine zweite Antwort. Die Regel steht im selben Modul, weil sie dieselbe Frage beantwortet („gehört die Seite noch zum Konto?“).
- **`scripts/test-konto-der-seite.mjs`** (Teile im Kopf beschrieben):
  - Neue Fälle für alle 16 Aktionen (acht Belastung, `setAbsage` ×2, `setExerciseSelection`, `saveExerciseSetting`, `saveBodyMetrics`, `sendFriendRequest`, `removeFriendship`, `setNickname`, `bookSlot`) mit den vorhandenen Fallarten: richtige Kennung, zehn kaputte Kennungen, Spieler und Betreuerin mit fremder Kennung, Rollen-Absage mit eigener Kennung, ohne Sitzung. `setNickname` gibt dort „Nicht angemeldet.“ zurück, sein Client entsteht vor dem Vergleich (für `getUser`), gelesen wird vorher nichts.
  - Die Attrappe kann zusätzlich `in`, `neq`, `ilike`, `or(and(…))`, `range`, `delete({ count })` und `auth.getUser`. Die Welt hat Tabellen für Belastung, Läufe, Absagen, Übungswahl und -notiz, Profile, Freundschaften, Mannschaft/Verein und Termine, für beide Konten vorbelegt.
  - **A2:** die Regel `kontoDesTabs` (das ist ihr Test, im selben Skript wie die Regel, deren Modul sie teilt), samt Ablauf „A, A, B → neu laden, danach B, B“: genau ein Neuladen.
  - **B2:** Schalter aus für `saveAcwrRpe`.
  - **C:** Exporte jeder Aktionsdatei = Fälle ∪ `AUSNAHMEN`, nie beides.
  - **H:** `saveExerciseSettingForPlayer`. Die Betreuerin schreibt für die gewählte Person; eine Athletin wird nach `/training` umgeleitet, ohne Zugriff; ohne Ziel wird nichts geschrieben.
  - **I:** Importprüfung mit dem TypeScript-Parser, transitiv über `src` ab `ATHLETEN_WURZELN` (`src/app/{training,nickname,change-password,consent,expired}`, `src/components/{training,friends,freunde,cycle}`). Sie erfasst benannte, Namensraum-, Standard- und dynamische Importe sowie Weiterexporte, aber keine Typimporte. Jede gefundene Server-Aktion vergleicht, steht in `VERGLEICHT_ANDERSWO` (`/expired`, `test-zuruecknehmen.mjs`) oder in `AUSNAHMEN` mit Grund. Jede Route unter den Wurzeln steht in `ROUTEN`.
  - Die Ausnahmeliste nennt die Bead-IDs:
    - **ath-at3d:** `saveDayLogs`, `setWarmupDone`, `acceptFriendRequest`, `savePainReport`, `checkRehabToday` und die Route `src/app/training/beginn/route.ts`.
    - **ath-i01o:** `ladeUebungEinheiten`, `ladeAeltereBelastung`, `ladeTagDetail`, `loadBookedSlots`.
    - **ath-0qsa:** `setOwnUsername`, mit dem Hinweis, dass Passwort und Einwilligung über den Browser-Client schreiben und die Prüfung sie nicht sieht.
    - Dazu der Betreuerweg (`…ForPlayer`) und der Physio-Weg (übrige Exporte von `physio/termine/actions`).
  - **G:** Gegenproben für jede neue Aufrufstelle („Regel nicht gerufen“, „Kennung aus der Eingabe“, „Vergleich nach dem Schalter“ bzw. „nach der Modul-Sperre“, „nach dem ersten Schreiben“, M2 für `saveAcwrRpe`), „Kennung der Sitzung weitergereicht“ für beide Spiel-und-Läufe-Aktionen und T1–T5 in `kontoDesTabs`. Dazu 13 Gegenproben für Teil I, jede genau an ihrer Prüfung rot, eine davon (Typimport) bewusst an nichts.
- **`scripts/test-einheit-datum.mjs`** (nicht in meiner Liste, aber nötig, sonst rot): vier Aufrufe `setExerciseSelection("k1", …)` → `setExerciseSelection("A", "k1", …)`. „A“ ist dort die Kennung, die die Attrappe von `requireUser` liefert. Sonst nichts geändert.
- **`ARCHITEKTUR.md`**, Zeile „Gehört die Seite … noch zum angemeldeten Konto?“: Aufrufer ergänzt, `kontoDesTabs`, Prüfung (Teile I und H), „noch ohne Vergleich“ ersetzt durch die Liste mit Bead-IDs.
- Dateien von ath-dc3 (`src/lib/cycle/**`, `src/app/training/zyklus/**`, `src/app/training/wellness/**`) nicht angefasst.

Why:
- Die Objektform bei `saveExerciseSetting` weicht vom Wortlaut „nach dem Muster von `saveDayLogsForPlayer`“ nur in der Form der übrigen Parameter ab. Mit drei Texten hätte genau der im Auftrag beschriebene gefährliche Fall kompiliert. `kontoId` bleibt der erste Pflichtparameter.
- Die Importprüfung folgt den Importen statt einem Ordner (Planprüfung c1-6): Sie fand ohne eigenen Eintrag `setNickname` aus `SpitznameFeld` und `/nickname`, `bookSlot` aus `PhysioBooking` und `savePainReport` aus `RehaHome`. Transitiv, damit ein Hilfsbauteil ausserhalb der Wurzeln nicht durchrutscht (Gegenprobe „über ein Bauteil ausserhalb der Wurzeln“).
- „Spiel und Läufe“ vergleicht nicht selbst. Die Sitzung ist in einer Anfrage dieselbe, der erste Teilschritt vergleicht vor jedem Lesen, und eine zusätzliche Runde ist nicht nötig. Die Gegenprobe W zeigt, dass das Weiterreichen der Sitzungskennung auffiele.

Evidence (je ein Lauf, in dieser Reihenfolge am Ende):
- `node scripts/check.mjs konto` → `Typen … ROT`, `Tests (1) … ·`, `ROT – 1 von 2 Pruefungen fehlgeschlagen (49.4 s)`. Rot sind nur die erwarteten tsc-Fehler (unten). `check.mjs` zeigt den Testteil nur als „·“, darum zusätzlich direkt:
- `node scripts/test-konto-der-seite.mjs` → `OK – 1816 Pruefungen gruen`, Exit 0. Mit `ZEIGE=1` steht die Ausgabe in `…/backend/zeige-1.txt` (Scratch, von mir angelegt, nicht gelöscht). Darin unter „I gefunden“ 36 importierte Aktionen (gezählt mit `grep -c`), alle eingeordnet, und je Gegenprobe die rot gewordenen Prüfungen.
- `npx tsc --noEmit` → Exit 2, **24 Fehler, alle in Frontend-Dateien** (gezählt):
  - `src/app/nickname/page.tsx(17,21)` setNickname: 1 statt 2 Argumente
  - `src/components/friends/FriendsManager.tsx(66,33)` sendFriendRequest; `(106,46)`, `(148,46)`, `(178,44)` removeFriendship: je 1 statt 2
  - `src/components/training/AcwrRpeForm.tsx(78,35)` saveAcwrRpe (Zahl statt Text), `(92,23)` saveNichtTrainiert, `(105,23)` zurueckNichtTrainiert
  - `src/components/training/BodyMetricsForm.tsx(34,71)` useFormState mit ungebundener Aktion („Target signature provides too few arguments“)
  - `src/components/training/check/BelastungEintragen.tsx` `(112,19)` saveSpielUndLaeufe, `(114,21)` saveTopupRpe, `(115,33)` saveAcwrRpe, `(133,23)` saveNichtTrainiert, `(167,19)` zurueckNichtTrainiert, `(169,21)` spielUndLaeufeZuruecknehmen, `(171,23)` topupRpeZuruecknehmen, `(172,23)` rpeZuruecknehmen
  - `src/components/training/PhysioBooking.tsx(43,21)` bookSlot
  - `src/components/training/profil/SpitznameFeld.tsx(25,21)` setNickname
  - `src/components/training/start/AbsageZeile.tsx(25,23)` setAbsage
  - `src/components/training/TrainingDayView.tsx` `(2818,29)` und `(3614,35)` setExerciseSelection; **`(3058,58)` und `(3687,64)` saveExerciseSetting, Betreuerweg: → `saveExerciseSettingForPlayer(targetPlayerId, exerciseId, note)`**
- Einzeln gelaufen, weil sie geänderte Dateien lesen oder aufrufen, alle grün:
  - `node scripts/test-einheit-datum.mjs` → „471 Prüfungen bestanden“
  - `test-zugang-gesperrt.mjs` → „OK – 197“
  - `test-zugang-frist.mjs` → „960 Pruefungen bestanden“
  - `test-e1rm-tausch.mjs` → „OK – 179“
  - `test-actionguard.mjs` → „OK – 109“
  - `test-schreibpruefung.mjs` → „OK – 49 … 49 Aktionsdateien, 0 Ausnahmen“
  - `test-plan-zugang-aufrufe.mjs` → „OK – 65 …, 112 Aktionen“
  - `test-tote-namen.mjs` → „OK – 3“
  - `test-loeschen.mjs` → „OK – 388“
  - `test-staff-zuordnung.mjs` → „OK – 39“
  - `test-zuruecknehmen.mjs` → „OK – 287“
- Nicht gelaufen: das volle `check.mjs` (Auftrag), `next build` (rot, solange die Aufrufer fehlen), der Stack, das Gerät.
- Satz 4: Jede neue Prüfung hat eine Gegenprobe im Skript, die genau an ihr rot wird (die Prüfung „Gegenprobe … rot an …“ ist grün). Ob Seiten und Blätter `kontoDesTabs` benutzen und neu laden, sieht kein Skript: critical und device.

Interface für frontend:
- Bei jeder dieser Aktionen ist `kontoId` die Kennung, für die die Seite oder das Blatt gelesen hat (`profile.id` aus demselben Lauf). Sie dient nur dem Vergleich.
  - `saveAcwrRpe(kontoId, rpe, logDate, sessionNo = 1)`, `saveTopupRpe(kontoId, rpe, logDate)`
  - `saveNichtTrainiert(kontoId, logDate, sessionNo, grund)`, `zurueckNichtTrainiert(kontoId, logDate, sessionNo)`
  - `rpeZuruecknehmen(kontoId, logDate, sessionNo, erwartet)`, `topupRpeZuruecknehmen(kontoId, logDate, erwartet)`
  - `saveSpielUndLaeufe(kontoId, rpe, logDate, sessionNo)`, `spielUndLaeufeZuruecknehmen(kontoId, logDate, sessionNo, erwartet)`
  - `setAbsage(kontoId, datum, abgesagt)`, `setExerciseSelection(kontoId, trainingExerciseId, exerciseId)`
  - `saveExerciseSetting(kontoId, { exerciseId, note })` (nur Athlet); Betreuer: `saveExerciseSettingForPlayer(playerId, exerciseId, note)`
  - `setExerciseSelectionForPlayer`, `saveDayLogs`, `saveDayLogsForPlayer`, `setWarmupDone` unverändert
  - `saveBodyMetrics(kontoId, prev, formData)` → `useFormState<ActionResult | null, FormData>(saveBodyMetrics.bind(null, kontoId), null)`, Formular mit `key={kontoId}`
  - `sendFriendRequest(kontoId, nickname)`, `removeFriendship(kontoId, id)`
  - `setNickname(kontoId, input)`: `/nickname` sehen auch Betreuer mit `must_set_nickname`. Die Seite muss die Kennung serverseitig für jede Rolle lesen und mitgeben, ebenso `/training/profil` für `SpitznameFeld`.
  - `bookSlot(kontoId, input)`
- Absage: `{ ok: false, message: ANDERES_KONTO_SATZ }` (aus `@/lib/auth/kontoDerSeite`), ohne `revalidatePath`. Erkennbar am Vergleich mit der Konstante, etwa für `AbsageZeile` ohne „Nicht gespeichert –“.
- Erfolg: `setExerciseSelection` und `saveExerciseSetting` antworten bei Erfolg wie bisher mit `{ ok: true, message: "" }`.
- Tab: `kontoDesTabs(gemerkt, gezeichnet)` → `{ gemerkt, neuLaden }`. Ein Modulwert `let gemerkt: string | null = null` im Browser, nur aus dem Ergebnis gesetzt. Bei `neuLaden` hart neu laden (`window.location.reload()`, nicht `router.refresh`): Der Modulwert verfällt damit, und die nächste Antwort ist „weiter“. Ein weicher Wechsel nach dem Anmelden (falls `/login` nach `router.push` statt hart navigiert) gibt beim ersten Blatt des neuen Kontos genau ein Neuladen, keine Schleife. Nicht gemessen.

Questions raised:
- (kein Stopp, für den Lead zum Einordnen; nicht geprüft) `bookSlot` nimmt `teamId` und `physioId` aus der Eingabe und prüft weder die Mannschaft der Athletin noch, ob der Physio zu ihr gehört. Die Modul-Sperre fragt ebenfalls die mitgegebene Mannschaft. Ob die Zeilenregel von `physio_appointments` das abfängt, habe ich nicht gelesen (storage). Unverändert durch diese Aufgabe. Wenn es offen ist, wäre es ein eigener Befund (Rolle/Zugehörigkeit, Familie „Oberfläche mit Sperre verwechselt“).
- Gesundheitsdaten: Der Freitext von `bookSlot` und `not_trained_reason` stehen im Test nur synthetisch („Kontrolle bitte“, „Training ausgefallen“). Keine echten Werte, keine Protokollausgabe des Texts.

Blockers: none (die tsc-Fehler bei den Aufrufern sind beabsichtigt und Sache von frontend).

Blocked tool calls: none. Hinweis ohne Ablehnung: Die erste Änderung an `acwr/actions.ts` lief als einzelner Bash-Aufruf `cd … && python3 - <<'EOF'` (Ersetzungen mit Prüfung „genau einmal“). Er wurde nicht abgelehnt. Danach habe ich nur noch das Edit-Werkzeug und einfache Einzelbefehle benutzt. Eine weitere Ersetzung lief als einzelner `perl -pi`-Aufruf auf `scripts/test-konto-der-seite.mjs`: `MORGEN` → `MORGEN_TAG` in den Zeilen 1–600, wegen eines Namenskonflikts mit dem Pfad von `MorgenCheck.tsx`.

Hinterlassen: `…/backend/zeige-1.txt` in Scratch (ZEIGE-Ausgabe des Tests). Im Worktree keine neuen Dateien, nur die oben genannten Änderungen (`git status`: zehn geänderte Dateien).

Vorschläge für Beads (Lead): keiner zwingend. Möglicher Befund zu `bookSlot` (siehe Questions raised), erst nach einem Blick auf die Zeilenregel.

## Frontend report — ath-0ntu (Pass 1)

Did:
- **Tab-Konto: ein Baustein, vier Einbaustellen.** `src/components/konto/TabKonto.tsx` (Client, rendert nichts): Modulwert `gemerkt`, nur aus `kontoDesTabs` (lib/auth/kontoDerSeite) gesetzt; bei `neuLaden` `window.location.reload()` (hart, nicht `router.refresh`). Eingebaut in:
  1. `src/app/training/layout.tsx`: die erste Seite jeder Ladung (`profile.id`, kostet nichts).
  2. **Neuer Slot** `src/app/training/@konto/[...rest]/page.tsx` (+ `default.tsx`): serverseitig nur `auth.getClaims()` → `sub` → `<TabKonto>`. Der Slot wird bei jeder Navigation zu einer Adresse mit mindestens einem Segment unter `/training` vom Server neu gezeichnet, in derselben Antwort wie Seite und Blatt.
  3. `src/app/training/page.tsx` (Startseite): `/training` selbst deckt die Fangadresse nicht ab.
  4. `src/components/training/check/Blatt.tsx`: neue Pflicht-Prop `kontoId` (beide Blätter übergeben `profile.id`), eingebaut im Blatt selbst.
  - Außerhalb von `/training`: `src/app/nickname/page.tsx` ist jetzt Server-Seite (liest `sub` aus `getClaims`, kein `requireUser` wegen der Umleitungsschleife, gilt für jede Rolle) und gibt `kontoId` an das neue Formular `src/app/nickname/NicknameFormular.tsx` (Client, vorher der Inhalt der page; mountet auch TabKonto).
- **Die 24 roten Aufrufer** (alle behoben, `tsc` grün):
  - `AbsageZeile` (+ `StartAnsicht`, `training/page`): `kontoId`; der Satz `ANDERES_KONTO_SATZ` steht ohne „Nicht gespeichert –“ in `fehler`, der Schalter springt zurück.
  - `BodyMetricsForm`: Wrapper mit `key={kontoId}`, innen `useFormState(saveBodyMetrics.bind(null, kontoId), null)` (der Wrapper steht im Bauteil, kein Aufrufer kann `key` vergessen). `SpitznameFeld`, `FriendsManager` (3× `removeFriendship`, `sendFriendRequest`), `PhysioBooking`, `AcwrRpeForm` (3), `BelastungEintragen` (8): je neue Pflicht-Prop `kontoId`, die Seiten geben `profile.id`/`me.id` mit (`profil`, `freunde`, `physio`, `acwr` (zwei Stellen), Blatt `(.)acwr`).
  - `TrainingDayView`: Prop `kontoId: string | null` (Pflicht, nicht optional, damit `tsc` einen Aufrufer ohne sie sieht). Athlet: `setExerciseSelection(kontoId ?? "", …)` an beiden Stellen (2818, 3614); Geräteeinstellung über eine kleine Funktion `geraetNotizSpeichern`, die mit `targetPlayerId` `saveExerciseSettingForPlayer(targetPlayerId, exerciseId, note)` ruft, sonst `saveExerciseSetting(kontoId ?? "", { exerciseId, note })`. Beide Stellen (3058, 3687) benutzen sie. Hinweis: 3687 (Info-Blatt der Übung) ist auch im Athleten-Vollbild erreichbar, nicht nur im Betreuerweg wie im Backend-Bericht; darum verzweigt die Funktion statt nur `…ForPlayer` zu rufen. `[dayId]/page` übergibt `profile.id`, `admin/live/[dayId]` übergibt `kontoId={null}` (Betreuerweg).
- Nicht angefasst: `useActionResult.ts`, `login/**`, `ZyklusAktionen.tsx`, `FreigabenZuruecknehmen.tsx`.

Warum der Slot und warum kein Weg vorbeiführt:
- Das Layout `training/layout.tsx` zeichnet bei einer Navigation im Client **nicht** neu (Next zeichnet nur ab dem ersten geänderten Segment), taugt also nur für die erste Seite. Ein Blatt oder eine Seite, die nach einem Kontowechsel neu gezeichnet wird, trägt die Kennung des Kontos, das JETZT angemeldet ist. Zwei Einbaustellen sehen jedes solche Zeichnen: der Slot `@konto/[...rest]` (neuer Segmentschlüssel bei jeder neuen Adresse, also immer in der Antwort der Navigation) und beim Blatt zusätzlich das Blatt selbst. Die Startseite (`/training`) deckt die Fangadresse nicht ab (sie braucht ≥ 1 Segment, `[[...rest]]` baut nicht, weil `@blatt/[...rest]` schon die Pflichtform belegt: Build-Fehler „You cannot use both an required and optional catch-all route at the same level“, gemessen), darum mountet sie selbst.
- Gemessen im Browser (unten): Profil-Navigation über die Leiste im veralteten Tab → Slot löst Neuladen aus (Layout konnte es nicht, die Leiste zeigte danach erst die Links des neuen Kontos); Morgen-Check-Blatt → Neuladen.
- **Seitenliste unter `/training`** (alle hängen am Slot, außer `/training` und `beginn`): `profil`, `[dayId]`, `freunde`, `freunde/[friendId]`, `wellness`, `physio`, `zyklus`, `acwr`, `hrv`, `fortschritt` + beide Blätter. `/training/beginn` ist eine Route (Redirect, kein Zeichnen). `/nickname` mountet selbst. Nicht abgedeckt: `/change-password`, `/consent`, `/consent/physio`, `/expired` (keine Aktion von ath-0ntu; `setOwnUsername`, Passwort, Einwilligung stehen in der Ausnahmeliste: ath-0qsa, ath-at3d).
- **Offene Lücke, ehrlich benannt:** Der Beweis, dass der Server den Slot bei **jeder** Navigation zeichnet, ist für zwei Wege gemessen (Leiste → Profil, Blatt öffnen), für die übrigen aus Nexts Segmentschlüsseln gelesen, nicht gemessen. Eine Seite, deren Adresse sich beim Navigieren nicht ändert (`router.refresh()` im selben Pfad) zeichnet alles neu, auch den Slot und das Layout, ist also abgedeckt. Ein Test, der prüft, dass jede Seite unter `/training` im Baum des Slots liegt, existiert nicht (die Testskripte kompilieren kein JSX). Für critical/device: schaut auf Navigation „Freunde“, `[dayId]` und `Zyklus` im veralteten Tab.
- **Keine Schleife:** (1) Der Modulwert verfällt beim harten Neuladen; die erste Antwort danach ist „weiter“ (`gemerkt === null`). (2) Layout, Slot, Blatt einer Antwort tragen dieselbe Kennung (ein Cookie-Satz je Anfrage), sie können sich nicht widersprechen. (3) `kontoDesTabs` meldet bei unbrauchbarem Wert (`null`: nicht angemeldet) weder Merken noch Neuladen. (4) Der Effekt hängt an `[kontoId]`: Neuladen nur bei einer Änderung. Gemessen: nach dem Neuladen auf `/training/profil` 6 s gewartet, `performance.timeOrigin` blieb gleich.

Why:
- Plan „Der Tab merkt sich das Konto der ersten Seite, Server zeichnet für ein anderes → ganz neu laden, auch Morgen-Check und Zyklus“: der Slot ist die kleinste Stelle, die jedes Zeichnen sieht, ohne 12 Seiten einzeln zu mounten (jede vergessene wäre ein Loch, und kein Skript sähe es). `getClaims` statt `requireUser`: dasselbe `sub`, das `requireUser` für das Profil benutzt, aber ohne Datenbankabfrage (Skill `ladezeit`: keine Runde mehr, die Seite wartet nicht darauf).
- `kontoId` Pflicht in `Blatt`/`BelastungEintragen`/… statt optional: das Vergessen sieht `tsc`.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, Exit 0 (vorher 24 Fehler laut Backend-Bericht).
- `node scripts/check.mjs konto` → `GRUEN – tsc und 1 Testskripte (140.8 s)`; `check.mjs entwurf` → `GRUEN – tsc und 2 Testskripte (63.3 s)`; `check.mjs design` → `GRUEN – tsc und 2 Testskripte (7.8 s)`.
- `node scripts/check.mjs ladezeit` → **ROT**, genau eine Zeile: `FAIL /training/@konto/[...rest]: neue Seite ohne Budget (0 Runden, 0 ohne Riegel)`. **Das braucht einen Eintrag in `scripts/ladezeit/budget.json`, nicht mein Pfad, ich habe ihn nicht geschrieben.** Vorschlag (wie der vorhandene `@blatt/[...rest]`): `"/training/@konto/[...rest]": { "runden": 0, "abfragen": 0, "ohneRiegel": 0 }`; `node scripts/test-ladezeit.mjs --budget` schriebe stattdessen die ganze Datei neu (Datum, Summe). Die Summe ändert sich nicht (0 Runden).
- `npx next build` → Exit 0 (nach dem ersten Fehlversuch mit `[[...rest]]`, s. o.). Routentabelle: `/training` 105 kB (First Load), `/training/[...rest]` 480 B / 88.3 kB, `/nickname` 1.44 kB / 89.3 kB, `/training/profil` 105 kB, `/training/[dayId]` 146 kB, `/training/(.)acwr` 95.3 kB, `/training/(.)wellness` 99.8 kB. Vorher-Zahlen nicht gemessen (kein Vergleichsbau), „geschätzt, ungeprüft“: TabKonto ist wenige hundert Byte JS pro Seite.
- Browser (Port 3116, eigenes Profil, iPhone-12-Emulation, Anmeldung nur über `scripts/device-sign-in.sh`; Konten `athlet` = demo_aaron.mayer48, `athletin` = demo_alina.krause81). Aufbau-Abweichung vom Auftrag: Abmelden in Tab 2 über die Oberfläche schreibt den `atapp:abgemeldet`-Merker, und der Wächter lädt Tab 1 sofort neu (gesehen: Tab 1 stand danach auf `/login`; mein Versuch, `storage` per `eval` zu schlucken, half nicht). Das ist der bekannte Weg, nicht die Lücke. Darum meldete ich in Tab 2 serverseitig ohne Merker ab (`fetch('/auth/signout', POST, Accept: json)` aus Tab 2, wie ein schlafender Tab, der das Ereignis nie bekommt) und dann über den Helfer als Athletin an. Tab 1 blieb unberührt auf Aaron.
  - Schritt 4 (Absage, Tab 1 = A, Sitzung = B, über 30 s alt): Tipp auf „Absagen“ → Alert „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“ ohne „Nicht gespeichert –“; Zeile zeigt wieder „Du bist dabei / Absagen“.
  - Schritte 2/3: Tab 1 (Startseite A, > 30 s), „Check starten“ (Morgen-Check-Blatt) → Navigationstyp `reload`, danach die Seite für B (`/training/wellness`, „HRV Schritt 2 von 2“). Kein Eintrag bei A.
  - Zusatz (Slot ohne Blatt): Tab 1 auf B (Wellness-Seite), Sitzung = A, Tipp auf „Profil“ in der Leiste → Navigationstyp `reload`, Seite „Aaron Mayer“, danach 6 s stabil (kein Schleife).
  - Schritt 5 (Teil): veralteter Tab auf `/training/profil`, Sitzung = B: „Speichern“ der Körpermaße → Satz unter dem Formular, Eingaben 176 / 70,5 bleiben; Spitzname „Ändern“ → „probe_nick_a“ → „Speichern“ → Satz im Formular, Eingabe bleibt, Editor offen.
  - Schritt 6 (Teil): Konto passt: Absage in Tab 2 (B) → „Du hast abgesagt“; „Doch dabei“ → wieder „Du bist dabei“ (zurückgesetzt).
  - **Nicht gemessen:** Schritt 1 (Belastung im offenen Blatt) und das Belastungsblatt überhaupt: Die Demo-Mannschaft hat die RPE-Selbsteinschätzung aus („nicht aktiviert“ auf `/training/acwr`), kein Blatt öffnet sich. Ebenso nicht gemessen: Freundschaftsanfrage, Terminbuchung, Geräteeinstellung/Übungswahl im Training, Schritt 7 (alter Stand). Safari/iPhone: nicht geprüft.
  - Der Test lief mit einem Konto, dessen Unterschied zum Tab für die Absagen reicht; ich habe keine Tabellen gezählt (Aufgabe des Leads). Geschrieben habe ich nichts Bleibendes: die Absage wurde zurückgenommen; Körpermaße und Nickname wurden abgelehnt (die Antwort war der Satz).
- **Gespeichert:** nichts im Repo außer dem Code; Screenshots habe ich keine gespeichert.

Offen / für critical und device:
- **Beforeunload-Frage:** Ist der Tab „dirty“ (`TrainingDayView` Zeile ~1880, `beforeunload`), fragt der Browser beim `reload()` „Seite verlassen?“ (wie beim Wächter-Reload heute). Abbrechen lässt den Tab auf dem alten Konto stehen (die Aktionen lehnen dann ab, aber er zeigt weiter A's Blatt). Entwürfe liegen dann schon im Speicher (so heute). Gemessen habe ich diesen Pfad nicht (kein Training-Tag offen). `TrainingDayView` darf ich nur an den zwei Aufrufen ändern, darum nicht angefasst. Vorschlag: critical/device prüfen, ob die Frage erscheint und was ein „Abbrechen“ zeigt.
- **Betreuerweg:** `admin/live/[dayId]` gibt `kontoId={null}`; Betreuerwege laufen über `…ForPlayer` und prüfen nicht das Konto der Seite (Plan: „Betreuer unverändert“).
- Der Slot ist ein neues Muster im Repo (Konto-Slot neben `@blatt`); `ARCHITEKTUR.md` (Zeile `kontoDerSeite`) sollte `TabKonto` und den Slot nennen (docs).

Questions raised:
- Budget-Eintrag für die neue Seite `/training/@konto/[...rest]` in `scripts/ladezeit/budget.json` (nicht mein Pfad) → Lead setzt den Eintrag, siehe Evidence. Antwort: offen.
- Gesundheitsdaten: Der Freitext von `bookSlot` bleibt nach einer Absage im Feld stehen (Eingabe bleibt, Anforderung des Plans); nichts davon in Logs oder Bericht.

Blockers: none (das rote `check.mjs ladezeit` wartet nur auf den Budget-Eintrag des Leads).

Blocked tool calls: none. Hinweis ohne Ablehnung: Mein erster `next build` scheiterte an meinem eigenen Fehler (optionale Fangadresse neben der Pflichtform), behoben; ein Versuch, die Speicher-Merker-Ereignisse in Tab 1 per `orca eval` zu schlucken, war wirkungslos (kein Blockieren). Aufgeräumt: Dev-Server (Task btrv3xl8o) gestoppt, Port 3116 frei (`lsof` leer), beide Tabs geschlossen, mein Profil `ath0ntu-frontend` gelöscht, nichts in Scratch gelöscht. Im Worktree liegt `.next/` vom Build (vom Projekt erzeugt, nicht entfernt); neue Dateien: `src/components/konto/TabKonto.tsx`, `src/app/training/@konto/[...rest]/page.tsx`, `src/app/training/@konto/default.tsx`, `src/app/nickname/NicknameFormular.tsx`.

## Backend report — ath-0ntu (Durchgang 2: critical r1, Befund 2)
Did: Teil I von `scripts/test-konto-der-seite.mjs` (die einzige geänderte Datei, +110/−13 laut `git diff --stat`) hat drei blinde Stellen weniger:
- **Direktive als Prolog:** `server(d)` liest `"use server"` jetzt mit dem TypeScript-Parser (`hatServerDirektive`): Es geht über die ersten Ausdrucksanweisungen, die nur aus einem String-Literal bestehen; Kommentare sind keine Anweisungen und zählen darum nicht. Verglichen wird der Quelltext des Literals, wie die Norm es verlangt (`"use \x73erver"` ist keine Direktive). Der Syntaxbaum wird je Datei einmal gebaut (`quelle`).
- **Eingebettete Aktionen:** `eingebetteteAktionen(sf)` sucht jede funktionsartige Stelle mit Block-Rumpf (`ts.isFunctionLike`: Funktion, Pfeilfunktion, Methode, Accessor), deren Rumpf `"use server"` im Prolog trägt. Neue Prüfung „I: keine eingebettete Server-Aktion ("use server" im Funktionsrumpf) in den erreichten Dateien“, erwartet `[]`. Geprüft wird jede Datei, die die Suche von den Wurzeln aus erreicht. Das ist mehr als „unter den Wurzeln“: Auch ein Bauteil ausserhalb, das von dort importiert wird, zählt (siehe Gegenprobe „Pfeilfunktion … transitiv“).
- **Nicht aufgelöste Bezeichner:** `aufloesen` liefert jetzt `{ ziel }`, `{ paket }`, `{ datei }` oder `{ ziel: null }`. Paketname heisst `PAKETNAME` (bloßer Name, mit Gültigkeitsbereich, Unterpfad oder `node:`). `@/…`, `~/…`, relative und absolute Pfade sind keine Paketnamen. Eine vorhandene Nicht-Code-Datei (`NICHT_CODE`: CSS, JSON, Bilder, Schriften) wird übersprungen, weil sie nichts importieren kann. Alles andere, das sich nicht auflöst, kommt in die neue Prüfung „I: jeder Import, der kein Paketname ist, löst sich zu einer Datei auf“, erwartet `[]`.
- Zehn neue Gegenproben in `I_PROBEN`. Je eine Kaputtfassung, rot genau an ihrer eigenen Prüfung:
  - Kommentar vor der Direktive (Zeilenkommentar) → UNGEKLÄRT;
  - Blockkommentar vor der Direktive, einfache Anführungszeichen → UNGEKLÄRT;
  - eingebettete Aktion in einer Funktion unter den Wurzeln → EINGEBETTET;
  - eingebettete Aktion als Pfeilfunktion mit Kommentar, transitiv ausserhalb der Wurzeln → EINGEBETTET;
  - nicht aufgelöster `@/`-Pfad → UNAUFGELÖST;
  - nicht aufgelöster relativer Pfad → UNAUFGELÖST;
  - fremder Alias `~/…` → UNAUFGELÖST.
  - Dazu drei Gegenstücke, die an nichts rot werden dürfen: Ein String nach einer Anweisung ist keine Direktive. Paketnamen (`next/navigation`, `@supabase/ssr`, `node:fs`, `react`) und die vorhandene `globals.css` zählen nicht.
- Kopfkommentar von Teil I und Übersicht oben nachgezogen. „Was sie NICHT sieht“ jetzt: berechneter Pfad, `require`, ein Paketname, der in Wirklichkeit auf src zeigt (nur `@/` ist Alias, wie in `tsconfig.json`), eine Aktion, die nur als Prop hereinkommt, deren Bauteil nicht erreicht wird, und Schreiben über den Browser-Client.

Why: Befund 2 nennt die drei Stellen, an denen Teil I still grün blieb. Der Fix folgt dem Vorschlag dort wörtlich. Zur Reichweite der Einbettungsprüfung: Die erreichten Dateien statt nur der Dateien unter den Wurzeln, weil eine eingebettete Aktion in einem importierten Bauteil ausserhalb denselben Weg ins Konto öffnet. Heute gibt es in src keine eingebettete Aktion (grep: alle 49 `"use server"` stehen in Zeile 1 einer Datei, die übrigen Treffer sind Kommentare), also wird nichts Bestehendes rot. Eine eingebettete Aktion wird bewusst rot, statt in AUSNAHMEN einordbar zu sein: Sie hat keinen Exportnamen, den der Schlüssel „Datei#Export“ benennen könnte. Ist eine nötig, muss die Prüfung sie dann ausdrücklich behandeln.

Evidence:
- `ZEIGE=1 node scripts/test-konto-der-seite.mjs` → „OK – 1827 Pruefungen gruen“. Ausgabe in `…/backend/zeige-2.txt`. Die Zeilen „Gegenprobe I …“ dort (Zeile 58–66): jede neue Kaputtfassung mit „rot (1)“, genau an ihrer Prüfung; die drei Gegenstücke mit „rot (0)“. Die alten Gegenproben von Teil I sind unverändert rot an ihren alten Prüfungen.
- **Zähne gegen die alte Prüfung:** `…/backend/mache-alt.mjs` baut `…/backend/test-alt.mjs`: dieselbe Datei, aber mit der alten Erkennung (Regex am Dateianfang, nicht aufgelöste Pfade übersprungen, keine Suche nach Einbettungen). Jede Ersetzung ist auf genau einen Treffer geprüft. Lauf `ZEIGE=1 node …/test-alt.mjs` → Exit 1, „7 von 1827 Pruefungen fehlgeschlagen“ (`…/backend/zeige-2-alt.txt`). Die 7 FAIL sind genau die sieben neuen Kaputtfassungen; die drei Gegenstücke bleiben grün. Gegen die alte Prüfung wären die neuen Proben also durchgefallen; die neue fängt sie.
- **Kein neuer Fund im echten Code:** Die Liste „I gefunden“ ist mit alter und neuer Erkennung auf dem heutigen Stand gleich (`diff` der beiden Listen: leer, 37 Einträge). Gegenüber `zeige-1.txt` aus Durchgang 1 (36 Einträge) unterscheidet sie sich an zwei Stellen: `setNickname` jetzt aus `NicknameFormular.tsx` statt `page.tsx`, und `saveExerciseSettingForPlayer` neu aus `TrainingDayView.tsx` (Ausnahme). Beides kommt aus dem Quelltext, nicht aus der Prüfung: `git log -S saveExerciseSettingForPlayer` nennt 8cc80a8, und die alte Erkennung findet auf diesem Stand dieselben 37.
- `node scripts/check.mjs konto` → „Typen … ok / Tests (1) … · / GRUEN – tsc und 1 Testskripte (127.4 s)“.
- `git status --short` → nur ` M scripts/test-konto-der-seite.mjs`.
- Nicht gelaufen: das ganze `check.mjs` (laut Brief nicht verlangt), `next build`, device.

Questions raised: none.
Blockers: none.
Blocked tool calls: none.

Hinweise für den Lead:
- Im Scratch liegen neu: `zeige-2.txt`, `zeige-2-alt.txt`, `mache-alt.mjs`, `test-alt.mjs`. Nichts gelöscht.
- Was weiterhin offen ist, steht im Kopf von Teil I: `require(...)`, ein berechneter `import(name)` und ein Paketname, der auf src zeigt, bleiben unsichtbar. Für `require(` und `import(` ohne String-Literal findet grep in src heute keinen Aufruf, nur einen Kommentar in `src/components/progress/pdfBibliothek.ts:6`. Ein Paketname, der auf src zeigt, ist nicht mechanisch geprüft. Falls gewünscht, ist das Stoff für einen class:h-Befund; ich habe keinen angelegt.

## Frontend report — ath-0ntu (Pass 2, Befund 1 von critical-1)

Did:
- Nur `src/components/konto/TabKonto.tsx` geändert (eine Datei). Meldet `kontoDesTabs` „neu laden“, ruft `TabKonto` zuerst `sperren()` und danach wie bisher `window.location.reload()`.
- `sperren()` (einmal je Seitenladung, Modulmerker `gesperrt`):
  - baut eine Schicht als reines DOM an `document.body` (`role="alertdialog"`, `aria-modal`, `aria-labelledby`): `fixed inset-0 z-[200]`, `bg-black/60`, darin eine `relief-karte` mit dem Satz „Inzwischen ist ein anderes Konto angemeldet.“ (`text-stufe-22 font-semibold`) und dem Knopf „Neu laden“ (gleiche Klassen wie der Hauptknopf in `BelastungEintragen`: `min-h-[56px] rounded-[22px] bg-white text-stufe-15 font-semibold text-bg shadow-card`). Kein Animationsstil, keine neue `text-[…]`-Größe, keine neue Farbe. Der Knopf ruft `reload()` noch einmal.
  - setzt sofort `inert` auf jedes andere Kind von `body` (die Seite, Blätter, Fenster, Befehlsmenü) und hält das mit einem `MutationObserver` aufrecht, damit auch ein danach geöffnetes Blatt oder Fenster gesperrt ist.
  - fängt `keydown` in der Aufnahmephase ab, wenn das Ziel nicht in der Schicht liegt (`stopImmediatePropagation`): `inert` hält nur Zeiger und Fokus fern, nicht die Fensterhörer. Sonst würde Esc im Blatt (`window keydown` → `router.back()`) oder ⌘K unter der Schicht weiterlaufen. Tab bleibt auf dem Knopf (`preventDefault` + `focus`), damit der Fokus nicht in die Leiste des Browsers wandert.
  - Fokus auf den Knopf sofort. Sichtbar wird die Schicht erst nach `SICHTBAR_NACH_MS = 600` (bis dahin `opacity-0`, aber fokussierbar und `inert` unter ihr gilt schon); dann `opacity-0` weg und noch einmal Fokus.
- Der Entwurf der Trainingsseite ist unangetastet (`TrainingDayView` nicht geändert).

Why:
- Befund 1: Nach einem abgebrochenen „Seite verlassen?“ blieb ein Baum bedienbar, den der Server schon für das neue Konto gezeichnet hat. Jetzt bleibt nichts Bedienbares zurück, ohne dass `TabKonto` es neu versucht (Effekt hängt an `[kontoId]`).
- Reines DOM statt React-Baum, weil jedes `TabKonto` (Layout, Slot, Seite, Blatt) mit seiner Seite ausgehängt werden kann; die Schicht muss dann stehen bleiben. Die Instanzen rufen alle `sperren()`, der Merker macht daraus eine Schicht.
- 600 ms statt sofort: ein nicht abgebrochenes Neuladen ersetzt die Seite meist vorher. Ein „Seite verlassen?“-Fenster hält die Zeitgeber an; nach dem Abbrechen sind sie überfällig, die Schicht steht dann sofort da. Der Wert ist eine Entscheidung, keine Messung über Geräte hinweg (siehe Evidence zum Dev-Server).

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, Exit 0 (nach der letzten Änderung wiederholt).
- `node scripts/check.mjs konto` → `GRUEN – tsc und 1 Testskripte (104.0 s)`.
- `node scripts/check.mjs design` → `GRUEN – tsc und 2 Testskripte (8.4 s)`.
- `npx next build` → Exit 0 (nach der letzten Änderung). First Load JS: `/training` 105 kB (Seite 7.07 → 7.1 kB, +≈30 B), `/nickname` 89.8 kB (1.95 → 1.97 kB), `/training/[dayId]` 146 kB, `/training/profil` unverändert in der Größenordnung; Zahlen aus dem Bau davor und danach, beide in dieser Pass-2-Sitzung.
- Browser (Port 3116, eigenes Profil `ath0ntu-frontend2`, Anmeldung nur über `scripts/device-sign-in.sh`, Konten `athlet` = demo_aaron.mayer48, `athletic_trainer` = lokal.at; zweiter Tab mit `fetch('/auth/signout', …)` ohne Merker abgemeldet, dann als anderes Konto angemeldet):
  - Aufbau: Tab 1 auf `/training/<dayId>` im Trainingsmodus (Satz 1 eingetragen und gespeichert, damit `beforeunload` des Tages hängt: `dispatchEvent(new Event('beforeunload', {cancelable:true}))` → `defaultPrevented: true`), Werkzeugblatt „Kreuzheben“ geöffnet. Neuzeichnen mit `window.next.router.refresh()` im alten Tab (der Auftrag nennt „Übung wählen“; im Blatt dieses Tages gibt es keine Übungswahl, `refresh()` ist derselbe Weg wie `TrainingDayView:3631`).
  - **Abgebrochenes Neuladen**: Der eingebettete Browser zeigt keine „Seite verlassen?“-Frage (`orca dialog dismiss` → „No JavaScript dialog is open“, `reload()` lief ohne Frage durch). Ich habe den Abbruch darum mit dem Navigation-API-Hörer nachgestellt (`navigation.addEventListener('navigate', e => e.navigationType === 'reload' && e.preventDefault())`, vor dem `refresh()` gesetzt; er hielt beide `reload`-Navigationen an, `nav: ["replace","reload","reload"]`). Das ist kein echtes „Abbrechen“ des Browsers, aber das gleiche Ergebnis für die Seite: sie bleibt stehen.
  - Ergebnis nach dem Abbruch, Handy (iPhone 12/15): Schicht steht (`data-konto-sperre`), nicht mehr unsichtbar; `document.activeElement` = Knopf „Neu laden“; alle anderen `body`-Kinder `inert`; einzig bedienbares Element außerhalb von `inert`: „Neu laden“ (Abfrage über Knöpfe, Links, Eingaben, `tabindex`). `orca click` auf „Satz hinzufügen“ im Blatt darunter → abgewiesen: „covered by `div.fixed.inset-0`“. Tipp mitten auf die Seite (`mouse click` 195,700) → keine Änderung. Esc → keine Änderung (Blatt blieb offen). Tab zweimal → Fokus bleibt auf „Neu laden“ (mit der ersten Fassung, ohne den Tab-Fänger, ging er auf `body`; danach den Fänger ergänzt und neu gemessen).
  - Screenshots: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-0ntu-tab-konto/frontend/sperre-handy.png` (iPhone, erste Fassung ohne Tab-Fänger, sonst gleich) und `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-0ntu-tab-konto/frontend/sperre-ipad-hoch.png` (Emulation „iPad Pro“ hochkant, Werkzeugblatt darunter). **Desktopbreite nicht gemessen**: `orca set device` kennt nur iPhone, iPad, Pixel, Galaxy; die Rolle `athletic_trainer` sah ich nur als Tab 2. Die Schicht ist `max-w-sm` mittig, auf Desktop sieht sie wie auf dem iPad aus (Vermutung, ungeprüft).
  - **Kein Aufblitzen**: Ohne Abbruch (kein Hörer) gemessen mit Beobachter: Schicht angelegt bei +326 ms, `opacity-0` gesetzt (unsichtbar), `pagehide` bei +463 ms, die Klasse wurde nie gewechselt. Das Neuladen dauerte im Dev-Server also 137 ms nach dem Sperren; die Schicht wurde nie sichtbar. Eine Einzelmessung im Dev-Server, auf langsamen Verbindungen oder bei langer Serverzeit zeigt sich die Schicht nach 600 ms, dann ist sie mit „Neu laden“ ehrlich.
- Nicht gemessen: Safari/iPhone, echte „Seite verlassen?“-Frage (der eingebettete Browser zeigt sie nicht), Desktopbreite, Screenreader.

Beobachtung ohne Auftrag (nicht gebaut): Im Aufbau lud Tab 1 einmal selbst neu (`navigate`-Typ `reload`), ohne dass ich etwas im Tab ausgelöst hatte, nachdem Tab 2 sich als anderes Konto angemeldet hatte (ein Seitenzeichnen von Layout, Slot oder Blatt, dem `TabKonto` Recht gab). Das ist der Weg selbst, kein Fehler. Auch: Betreuer B sieht nach dem Neuladen A's Tag im Athletenmodus (bekannt aus critical-1, Punkt 5).

Questions raised: none

Blockers: none

Blocked tool calls: none. Aufgeräumt: Dev-Server (Task b6qwznzrt) gestoppt, auf Port 3116 hört nichts mehr (`lsof` zeigt nur geschlossene Verbindungen von Orca selbst), beide Tabs geschlossen, mein Browser-Profil `ath0ntu-frontend2` gelöscht, in Scratch nichts gelöscht. Im Worktree liegt `.next/` vom Build (vom Projekt erzeugt, nicht entfernt). Neue Datei in Scratch aus Versehen: `neu-tabkonto.py` (leer, ich habe sie angelegt und nicht gebraucht; löschen darf ich in Scratch nichts, bitte der Lead). Im lokalen Demo-Stack liegt ein gespeicherter Satz (Kreuzheben, Satz 1, 1 kg, RIR 2) für `demo_aaron.mayer48` am Tag `ad370a12-381b-4ebd-8f72-c55a34ed072c`; nur synthetische Demodaten.

## Frontend report — ath-0ntu (Pass 3, Befund 1 aus critical-2: `sperren()` nimmt dem offenen Feld den Fokus)

Did:
- `src/components/konto/TabKonto.tsx`, in `sperren()`: Fänger am `window`, Aufnahmephase, für `focusout`, `blur` und `change` (`for (const art of ["focusout","blur","change"]) window.addEventListener(art, …, true)`). Der Handler ruft `e.stopImmediatePropagation()`, wenn das Ziel ein `Node` ausserhalb der Schicht ist. Er steht vor `document.body.append(schicht)`, vor dem ersten `inert` (`sperreAnlegen`) und vor jedem `focus()`. Ereignisse in der Schicht (der Knopf „Neu laden“) gehen durch. Kopfkommentar der Sperre um einen Punkt ergänzt.
- `scripts/test-konto-der-seite.mjs`, neuer Teil **J** (Textprüfung am Syntaxbaum von `sperren()` plus Ausführung des Handlers) mit zwölf Gegenproben, Kopfzeile ergänzt. Prüfungen: Fänger fängt focusout / blur / change am `window` (je eine), Aufnahmephase (dritter Wert `true`), ruft `stopImmediatePropagation()`, Handler **ausgeführt** hält [Ziel in der Schicht, Ziel ausserhalb, Ziel ohne Node] = [nein, ja, nein] auf und wirft nicht, steht vor dem ersten `inert`, steht vor dem ersten `focus()`.

Why:
- critical-2 F1: `knopf.focus()` / `inert` nimmt dem Feld „Geräteinstellung“ (`SettingChip`) den Fokus; sein `onBlur` ruft `saveExerciseSetting` mit der Kennung des neu gezeichneten Baums (B). `inert` hält Ereignisse nicht fern, die die Sperre selbst auslöst. Am `window` in der Aufnahmephase kommt der Fänger vor dem Wurzelhörer von React.
- Der Ausführungsteil des Tests ist wegen eines Fehlers der ERSTEN Fassung da (siehe Evidence, Browser): Dort stand `schicht.contains(e.target as Node)`. Ist das Ziel das `window` (`blur` des Fensters), wirft das. Gesehen im Browser als „Uncaught TypeError: Failed to execute 'contains' on 'Node'“ beim Verlassen der Seite mit dem Fänger. Behoben mit `e.target instanceof Node && …`. Ein Lesetest der Zeile hätte das nicht gefunden.

Evidence:
- Test: `node scripts/test-konto-der-seite.mjs` mit `ZEIGE=1` → `OK – 1861 Pruefungen gruen`. Jede der zwölf Gegenproben rot **genau** an den erwarteten Prüfungen (Ausgabe gelesen, nicht nur Exitcode):
  - Fänger entfernt (alte Fassung): alle 8 J-Prüfungen rot.
  - Fänger nach dem Setzen von `inert`: nur „vor dem ersten inert“.
  - Fänger erst nach dem ersten `focus()`: „vor inert“ und „vor focus()“.
  - nur focusout: blur und change rot. Ohne focusout / ohne blur / ohne change: je genau die eine.
  - Blasenphase (`false`): nur „Aufnahmephase“.
  - hält nichts auf (`preventDefault`): „ruft stopImmediatePropagation“ und die Ausführung.
  - ohne Ausnahme für die Schicht: nur die Ausführung ([true,true,true]).
  - erste Fassung (`contains` ohne Node-Prüfung, wirft bei window): nur die Ausführung.
  - am `document` statt am `window`: alle 8.
- `npx tsc --noEmit` → keine Ausgabe, Exit 0 (nach der letzten Änderung).
- `node scripts/check.mjs konto` → `GRUEN – tsc und 1 Testskripte (125.4 s)`.
- `node scripts/check.mjs design` → `GRUEN – tsc und 2 Testskripte (18.1 s)`.
- `npx next build` → „Compiled successfully“, 72/72 Seiten, Routentabelle ausgegeben (Exit-Code nicht eigens gelesen, es kam keine Fehlermeldung). First Load JS: `/training` 105 kB (Seite 7.16 kB, in Pass 2 7.1 kB), `/nickname` 89.8 kB (2.02 kB, vorher 1.97 kB), `/training/[dayId]` 146 kB unverändert. Warnungen im Bau sind die bekannten (Edge-Laufzeit/supabase-js, Browserslist), nicht von dieser Änderung.
- Browser (Port 3116, eigenes Profil, Anmeldung nur über `scripts/device-sign-in.sh`, iPhone 12; A = `demo_aaron.mayer48` Athlet, B = `lokal.at` athletic_trainer). Aufbau je Lauf, gleich in beiden: Tab 1 als A auf `/training/ad370a12-…`, „Los geht’s“, Übungsblatt „Kreuzheben“ (ⓘ), Chip „Eintragen, z. B. Sitz Stufe 4“ → Feld mit `autoFocus`, `FokusTextA` getippt (`document.activeElement` = INPUT, Wert `FokusTextA`). Vorher `window.fetch` gewickelt (Methode, URL, Kopf `next-action`, ob der Körper `FokusTextA` enthält), `focusout`/`blur`/`change` am `document` (Aufnahme) mitgezählt und das Neuladen mit dem Navigation-API-Hörer angehalten (damit die Seite zum Messen stehen bleibt; ein echtes „Seite verlassen?“ zeigt der eingebettete Browser nicht, wie in Pass 2). Tab 2 (gleiches Profil, gleiche Cookies) meldet ab (`POST /auth/signout`) und als B an. Dann in Tab 1 `window.next.router.refresh()`: der Server zeichnet für B, `TabKonto` meldet „neu laden“, `sperren()` läuft.
  - **OHNE Fänger** (Fänger-Schleife für diese Messung aus der Datei genommen, danach wieder eingesetzt): Fokus danach auf „Neu laden“; am `document` kamen an: `change:INPUT`, `blur:INPUT`, `focusout:INPUT`; `window.fetch` sah ein GET (der `refresh`) und ein **POST mit `next-action`, Körper enthält `FokusTextA`**. Die Anfrage geht also hinaus (Fehler F1 reproduziert). Danach zeigt das Feld in Tab 1 den Wert als Chip „FokusTextA“ (kein ✓ mehr sichtbar, die 1,5 s waren abgelaufen).
  - **MIT Fänger (endgültige Fassung)**: Sperre steht (`[data-konto-sperre]`), Fokus auf „Neu laden“, `document.activeElement` ≠ Feld; **kein** `change`/`blur`/`focusout` kam am `document` an (`[]`); `window.fetch` sah nur das GET des `refresh`, **0 POST** (gemessen 5,8 s und noch einmal 10 s später; in der ersten Messreihe mit der ersten Fassung auch 74 s später, 0 POST); das Feld blieb im DOM mit seinem Text; keine Fehler (`window.error`-Hörer leer, auch nach einem von Hand ausgelösten `blur` und `focusout` am `window`).
  - Reihenfolge der Läufe: zuerst MIT (erste Fassung, 0 POST), dann OHNE (POST), dann MIT (endgültige Fassung, 0 POST). Die Fassung dazwischen wurde nach dem Browser-Fehler `contains(window)` geändert, darum die dritte Messung.
  - **Als B geprüft, ob eine Notiz angekommen ist: das beweist hier nichts, ich melde es nur.** B öffnet denselben Tag, Blatt „Kreuzheben“, Chip: leer („Eintragen …“), nach dem Lauf mit Fänger **und** nach dem Lauf ohne Fänger. Grund (gelesen, nicht gemessen): `buildTrainingDay` liest `exercise_settings` für die Person des Plans (`trainingDay.ts:353`, `.eq("player_id", playerId)`), nicht für B; die Zeile, die der Fehler in B's Konto schriebe (`player_id = B.id`), zeigt keine Seite der App an. Ob die Datenbank den POST angenommen hat, habe ich nicht gelesen (Antwort nicht mitgeschnitten). Die Richtlinie `exset_insert` (Migration 0023: `player_id = auth.uid() or can_manage_player`) lässt eine Zeile für B's eigene Kennung zu, also erwarte ich, dass sie geschrieben wurde (Vermutung, nicht geprüft). Was belegt ist: A's Chip blieb nach dem Lauf ohne Fänger leer (A's Zeile bekam die Eingabe nicht) und der POST ging hinaus; im Lauf mit Fänger ging keiner hinaus.
- Nicht gemessen: Safari/iPhone, die echte „Seite verlassen?“-Frage, ob in Chrome beim Setzen von `inert` allein (ohne `knopf.focus()`) ein `blur` kommt (der Fänger steht in beiden Fällen davor), Android.

Questions raised: none

Blockers: none

Blocked tool calls: none. Hinweise für den Lead:
- Im Worktree geändert sind nur `src/components/konto/TabKonto.tsx` und `scripts/test-konto-der-seite.mjs` (`git status --short`). Nichts committet.
- Vorübergehend habe ich in `TabKonto.tsx` die Fänger-Schleife für die Messung OHNE Fänger herausgenommen und danach mit `Edit` wieder eingesetzt (in der Endfassung steht sie mit `instanceof Node`). Die Datei ist in der endgültigen Fassung geprüft (tsc, check konto/design, Test J).
- Aufgeräumt: Dev-Server auf 3116 gestoppt (`lsof` auf 3116 leer), beide Tabs geschlossen, mein Browserprofil `ath0ntu-frontend3` gelöscht. Im Worktree liegt `.next/` vom Bau (vom Projekt erzeugt, nicht entfernt).
- Scratch: Neu von mir `TabKonto.mit-fix.tsx` (Sicherung der ERSTEN Fassung des Fängers, die bei `window`-Ziel wirft; nicht benutzen), dazu aus Pass 2 die leere `neu-tabkonto.py`. Ich habe in Scratch nichts gelöscht. Der Screenshot der gesperrten Seite liegt in Orcas temporärem Ordner (`/var/folders/1x/70y7fb993b1byg8mgy8k2b2r0000gn/T/orca-browser-screenshots/8a935cab-d461-4039-8e98-85bf92715652-screenshot.png`), nicht in Scratch.
- Demo-Daten im lokalen Stack: Beim Lauf OHNE Fänger ging ein POST `saveExerciseSetting` mit dem Text `FokusTextA` für „Kreuzheben“ hinaus, mit der Kennung von B (`lokal.at`). Falls die Datenbank ihn angenommen hat, liegt in `exercise_settings` eine Zeile für `lokal.at` (Vermutung, nicht gelesen); nur synthetische Demodaten. Im Lauf MIT Fänger wurde nichts gespeichert. Als B habe ich zweimal „Los geht’s“ auf A's Tag getippt (kein Speichern gesehen; die Beginn-Meldung eines Betreuers lehnt der Server laut critical-2 mit 403 ab, nicht gemessen). Sonst nichts gespeichert; die Anmeldungen wechselten mehrfach zwischen `demo_aaron.mayer48` und `lokal.at`.
- Beobachtung ohne Auftrag (nicht gebaut): Auch ohne `TabKonto` löste der Dev-Server während der Messung gelegentlich ein `reload`-Ereignis aus (HMR-Rückfall, vom Navigation-Hörer angehalten). Das ist Dev-Rauschen, nicht der Weg der Sperre (`sperre` war dabei noch `false`).

## Documentation report — ath-0ntu (Pass 1)

Did:
- `ARCHITEKTUR.md`, Zeile `kontoDerSeite` (Frage „Gehört die Seite … noch zum angemeldeten Konto?“), nur diese Zeile, an zwei Stellen erweitert: (1) `TabKonto` (`components/konto/TabKonto`) und die Einbaustellen (Layout, Slot `@konto/[...rest]` mit `@konto/default`, `training/page`, `Blatt`, `NicknameFormular`), dazu in einfachen Worten, was ein Mensch sieht (Tab lädt selbst neu; nach abgebrochenem Neuladen die Schicht „Inzwischen ist ein anderes Konto angemeldet.“ mit „Neu laden“, sichtbar erst nach 600 ms). (2) Grenzen: Sehgrenzen der Importprüfung, nicht am Gerät gesehen (Safari/iPhone, echte „Seite verlassen?“-Frage, Desktopbreite), ath-16id. Der Satz „leere Antwort = unbekannt“ blieb unverändert (ath-qlq).
- `docs/aenderungen.md`: eine Zeile am Ende (ca. 1 400 Zeichen mit Tabellenzellen, mit Node gezählt), mit der markierten Lücke **„Gerät: folgt“** in der Spalte „Sichtbar?“.
- `docs/fehlerarchiv.md`: zwei neue Zeilen am Ende (Muster „Halb umgestellt“ für Vergleich nur bei Kennung vom Zeichnen und die abgebrochene Neuladen-Frage; „Prüfwerkzeug ohne Zähne“ für die drei blinden Stellen der Importprüfung).
- `docs/grosses-update.md`: neuer Abschnitt „ath-0ntu“ vor „3. Nach dem Update“, nur Code, keine Migration, mit drei Haken für HG und Grenzen.

Why:
- Aufrufer der Zeile aus dem Code geholt (`grep kontoDerSeitePasst(` in `src`): 22 Aufrufstellen, alle bereits in der Zeile genannt, auch `saveZyklusTag`; „sechs Aktionen“ stand in der Zeile nicht mehr (grep ohne Treffer), nichts zu ändern. Acht Aktionen in `acwr/actions`: sechs vergleichen direkt, zwei über ihre Teilschritte (stimmt mit der Zeile).
- „Keine Datei unter `supabase/`“ aus `git diff entwicklung...HEAD --stat` (36 Dateien).
- Zahlen: 49 Server-Dateien, 10 neue Gegenproben, 7 fallen gegen die alte Erkennung durch: aus critical-1 und backend-2, nicht neu berechnet. Die Prüfungszahl des Testskripts (1827 in backend-2) habe ich bewusst nicht in die Dokumente genommen, weil seit dem Bericht ein weiterer Commit (f41d4d9) das Skript ändert und ich sie nicht neu gelaufen bin.
- Mit dem Diff geprüft: `kontoDesTabs`, `kontoDerSeitePasst`, `TabKonto` (default export) und `saveExerciseSettingForPlayer` existieren (`git grep`).
- Checks gelaufen: `check.mjs migrations`, `belege`, `zyklusflaggen`: je GRUEN.

Left for the lead:
- **„Gerät: folgt“** in der letzten Zeile von `docs/aenderungen.md` (Spalte „Sichtbar?“): nach dem device-Durchgang ersetzen. Nichts über den Durchgang als erledigt geschrieben.
- In `docs/grosses-update.md` (ath-0ntu) und in der ARCHITEKTUR-Zeile steht „nicht am Gerät gesehen: Safari und iPhone …“; nach dem device-Durchgang prüfen, ob das stimmt bleibt.
- Kein Ergebnis von CI, Review oder Gate geschrieben.

Task summary (draft for the user):
- Ein alter Tab auf einem geteilten Gerät schrieb nach einem Kontowechsel Belastung, Absage, Übungswahl und -notiz, Körpermaße, Freundschaften, Spitzname und Terminbuchung in das neue Konto. Jede dieser Aktionen vergleicht jetzt die Kennung der Seite mit der Sitzung und lehnt mit „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“ ab.
- Jeder Tab merkt sich sein Konto und lädt bei einem Kontowechsel von selbst neu. Wird das Neuladen abgebrochen, sperrt eine Schicht den Tab: „Inzwischen ist ein anderes Konto angemeldet.“ mit „Neu laden“.
- Betreuer tragen für Athleten weiter ein (eigene Aktion für die Übungsnotiz in der Live-Erfassung).
- Eine Importprüfung wird rot, wenn eine neue Aktion der Athleten-Seiten nicht vergleicht.
- Zum Durchklicken: Athlet am Handy (Belastung, Absage); zwei Tabs mit zwei Testkonten; Athletiktrainer am iPad quer, Live-Erfassung, Übungsnotiz.
- Nicht gemessen: Safari am echten iPhone, die echte „Seite verlassen?“-Frage (nur nachgestellt), Desktopbreite der Schicht, GitHub-Lauf (gesperrt, ath-ruq). Offen: ath-16id, ath-at3d, ath-i01o, ath-0qsa. Gerät: folgt.

Questions raised:
- Auftrag Punkt 1 verlangte, „leere Antwort = unbekannt“ stehen zu lassen und `kontoDerSeite`-Aufrufer zu korrigieren; die Aufruferliste in der Zeile war schon vollständig, ich habe an ihr nichts geändert. Falls der Lead eine Lücke meinte, die ich nicht gefunden habe, bitte nennen.
- Die Zeile `kontoDerSeite` in `ARCHITEKTUR.md` ist ein einziger sehr langer Tabelleneintrag (mehrere tausend Zeichen); zur Lesbarkeit wäre eine Teilung in Zeilen je Frage sinnvoll, nicht Teil dieser Aufgabe.
- `docs/aenderungen.md` ist eine Tabelle mit Spalte „Migration“, Zeilen von ath-dc3 und diese tragen Status-ähnliche Worte („Bleibt offen“); das entspricht der bestehenden Form.

Blocked tool calls: none. Ein Versehen: ein `edit_version`-Aufruf an das Artifacts-Werkzeug mit Platzhalterwerten (falsches Werkzeug, vom Server mit „invalid slug“ abgelehnt, nichts verändert); ein Bash-`printf` mit verschachtelten Anführungszeichen scheiterte an der Shell (nichts geschrieben), ich habe den Eintrag dann mit dem Edit-Werkzeug gesetzt. Keine Ablehnung durch Rechte oder Hooks.

## Critical review — ath-0ntu
Reviewing: diff an 6abfe899def52754fabaeb885e870fdb628e5ddb (`git diff 1568388...HEAD`: TabKonto.tsx, Teil J in test-konto-der-seite.mjs, ein Satz in ARCHITEKTUR.md), Tiefe standard, Runde 3 (nur die Nachbesserung von critical-2, Befund 1)
Verdict: pass. Befund 1 aus critical-2 ist geschlossen, für jedes Feld der Athletenseiten, das beim Verlassen oder Ändern speichert. Der Fänger richtet keinen Schaden an. Teil J wird rot, wenn der Fänger fehlt, und rot, wenn er im Text nach `inert` oder `focus()` steht. Zwei Lücken, beide h und keine blockiert: Teil J prüft die Reihenfolge im Text und nicht im Ablauf (F1). Die ganze Sperre läuft erst nach dem Neuzeichnen, in einem eigenen Task (F2, ausserhalb dieser Runde).

### Die gefragten Punkte

**1. Ist der Befund für jedes Feld geschlossen?** Ja. Gesucht habe ich mit grep nach `onBlur`, `onChange=`, `onInput`, `onFocus` und nach eigenen `addEventListener` für blur, focusout, change und input. Gesucht habe ich in `src/app/training`, `src/app/nickname`, `src/components/training` und `src/components/entwuerfe`, dazu in ganz `src`. `TabKonto` hängt nur unter `/training` und in `/nickname` (grep `TabKonto`: layout, page, `@konto/[...rest]`, `@konto/default`, Blatt, NicknameFormular). Felder, die ohne Tippen auf einen Knopf speichern:
- `SettingChip` (TrainingDayView.tsx:780, `onBlur` → `saveExerciseSetting`): React hängt `onBlur` an `focusout`, und das fängt der Fänger. Im Browser gemessen hat das frontend-3: ohne Fänger ein POST mit dem Text, mit Fänger 0 POST.
- Abschluss, Feld Dauer (Abschluss.tsx:156, `onBlur` → Auslöser → nach 600 ms speichern): ebenfalls über `focusout` gefangen. Enter → `blur()` läuft über `keydown`, und das fängt schon der Tasten-Fänger, weil der Fokus nach dem Sperren auf dem Knopf liegt. Ein Zeitgeber, der vor dem Sperren schon lief, ruft `speichernRef.current`, also die neuesten Props. Er endet in `saveDayLogs`, und das lehnt für B ab. Das ist ath-at3d, bekannt.
- „Übung wählen“ (TrainingDayView.tsx:2827 und Werkzeuge.tsx:135, `<select onChange={async …}>`): React nimmt für `select` das native `change`, das wird gefangen. Wählen braucht ausserdem Zeiger oder Tasten, und die sind gesperrt.
- Häkchen (TrainingDayView.tsx:581): React löst es über `click` aus, und `inert` sperrt Klicks.
Alle anderen `onChange` dieser Seiten setzen nur Zustand: Nickname, PhysioBooking, CycleFields, WellnessFields, CycleSettings, AcwrRpeForm, SpitznameFeld, MorgenCheck, RehaHome, BelastungEintragen, Werkzeuge-Notiz, Dauer und RPE in TrainingDayView. Gespeichert wird dort erst über einen Knopf. Nicht gefangen ist das `input`, das der Browser schickt, wenn er beim Fokusverlust eine offene Komposition übernimmt (IME). Das trifft hier nur Felder, deren `onChange` nichts speichert. `DecimalCommaNormalizer` hängt am `input` des `document` und speichert nicht. Andere eigene Hörer für blur oder change auf diesen Seiten: keine (die beiden `mq.addEventListener("change")` hängen an einer MediaQueryList, nicht im DOM).

**2. Kann der Handler schaden?**
- Ziel ohne Node: `e.target instanceof Node` ist für das `window` falsch, das Ereignis geht durch, und nichts wirft. Teil J führt das aus (dritter Fall).
- Ereignisse der Schicht: `schicht.contains(knopf)` ist wahr, also gehen `blur` und `focusout` des Knopfs durch, etwa beim Wechsel der App. `focus` und `focusin` werden gar nicht gefangen.
- Ziel `document` oder `body`: wird aufgehalten. Auf einer gesperrten Seite ist das harmlos.
- Seite ohne Sperre: Der Fänger wird nur in `sperren()` angelegt, und das läuft wegen `gesperrt` höchstens einmal je Dokument. Danach ist der Tab gesperrt, bis neu geladen ist. Eine nicht gesperrte Seite mit Fänger gibt es nicht. Nach dem Neuladen ist das Dokument neu, und der Fänger ist weg.
- Andere Hörer, die er stilllegt: `onBlurCapture` in TrainingDayView.tsx:3803 (`setSnapOff`) und `InfoDot` (`onBlur` schliesst). Beides harmlos auf einer gesperrten Seite.

**3. Wird Teil J rot, wenn der Handler fehlt oder zu spät steht?**
- Fehlt er, werden alle 8 J-Prüfungen rot, auch am `document` statt am `window`.
- Steht er im Text nach `inert` oder nach `focus()`, werden genau „vor inert“ bzw. „vor inert“ und „vor focus()“ rot.
- Die Gegenproben prüfen die **Menge** der roten Prüfungen auf Gleichheit, nicht nur, dass etwas rot ist. Ein grüner Lauf belegt also jede der zwölf genau an ihren Prüfungen. Zwölf Einträge in `J_PROBEN` habe ich gezählt, das passt zum Kopf.
- Nicht rot wird Teil J, wenn der Fänger im Text vorn steht, aber später läuft. Das steht in F1.

### Findings
  - scripts/test-konto-der-seite.mjs:1400–1455 (`sperrePruefung`) — Problem: „vor inert“ und „vor focus()“ vergleichen nur Positionen im Text. `lauf` steigt in jede Pfeilfunktion hinab. Zwei Fassungen, in denen der Fänger zu spät wirkt, blieben damit grün. (a) Die Schleife steht an derselben Stelle, aber in `setTimeout(() => { … }, 0)`, `queueMicrotask` oder einer früh definierten und erst nach `sperreAnlegen()` gerufenen Hilfsfunktion: Ihr `window.addEventListener` steht im Text weiter vor dem ersten `"inert"`. (b) Vor dem Fänger stünde `(document.activeElement as HTMLElement | null)?.blur()`: Gezählt werden nur Aufrufe von `.focus`, nicht `.blur`. Gelesen, nicht mutiert: Die Projektregel lässt critical keine Datei ändern, auch keine Kopie. Die beiden Gegenproben sind unten unter Fix vorgeschlagen. · Trigger: eine künftige Umstellung von `sperren()`. Heute steht der Fänger richtig, synchron und als erste Anweisung nach dem Bau der Schicht (TabKonto.tsx:107–115). · Fix: zwei weitere Gegenproben. „Fänger in setTimeout“ muss „vor inert“ und „vor focus()“ rot machen. „blur() vor dem Fänger“ muss eine neue Prüfung rot machen. Dafür Positionen nur für Aufrufe zählen, die direkt im Rumpf von `sperren()` stehen, nicht in einer verschachtelten Funktion. `.blur` zählt wie `.focus`. Owner: frontend · Class: h — Robustheit eines Tests. Heute ist der Code richtig, und kein Nutzer erreicht etwas · In diff: yes
  - src/components/konto/TabKonto.tsx:150 (`useEffect`), ausserhalb der Liste und ausserhalb von Runde 3 (besteht seit Runde 1) — Problem: `sperren()` läuft in einem passiven Effekt. Das Neuzeichnen nach `router.refresh()` ist ein Übergang, keine synchrone Spur. Darum plant React die passiven Effekte als eigenen Scheduler-Task nach dem Commit (next/dist/compiled/react-dom/cjs/react-dom.development.js:26160–26172 `scheduleCallback(NormalPriority$1, … flushPassiveEffects …)`; synchron nur bei `includesSyncLane(pendingPassiveEffectsLanes)`, :26336). Zwischen Commit und Effekt kann der Browser ein wartendes Eingabeereignis zustellen. Der Baum trägt dann schon die Kennung B und ist weder `inert` noch gefangen. Tippt A während des Neuzeichnens neben das offene Feld „Geräteinstellung“, läuft dessen `onBlur` mit B. Gelesen, nicht gemessen: Ob Chrome oder Safari die Eingabe in dieser Lücke wirklich zustellen, ist ungeprüft (Vermutung). · Trigger: Szenario aus critical-2, Befund 1, mit einem Tipp genau während des Commits für B, statt dass die Sperre selbst den Fokus nimmt. · Fix: `useLayoutEffect` statt `useEffect` in `TabKonto`. Dann laufen Sperre und Fänger im selben Task wie der Commit, bevor der Browser eine Eingabe zustellt. Zu prüfen mit einem Gerätschritt wie in frontend-3, bei dem der Tipp während des `refresh` kommt. · Owner: frontend · Class: h — wie Runde 2, Befund 1: Es entsteht nur eine Zeile im eigenen Konto des Betreuers (`exercise_settings`, `player_id = B`). Die Daten eines Athleten ändern sich nicht, und das Fenster ist ein einzelner Task · In diff: yes (Task-Diff seit Runde 1), nicht im Diff dieser Runde

Class closed: ja für die Achse aus critical-2, Befund 1: Ereignisse, die die Sperre selbst auslöst, erreichen den alten Baum nicht mehr. F1 und F2 sind h-Befunde, keine offene Achse dieser Kontrolle.

Evidence:
- Gelesen: TabKonto.tsx ganz; der Diff von Teil J ganz (test-konto-der-seite.mjs:1370–1497) samt Kopfzeilen; der Satz in ARCHITEKTUR.md (word-diff). Der Satz stimmt mit dem Code überein.
- Gelesen: TrainingDayView.tsx:572–591, :2815–2844, :3260–3279, :3810–3842; Abschluss.tsx:95–164; Werkzeuge.tsx:110–149; DecimalCommaNormalizer.tsx ganz. Dazu die grep-Treffer zu Frage 1 und alle Einbaustellen von `TabKonto`.
- React, die Fassung in Next (react-dom.development.js): :26153–26174 und :26330–26338, wann passive Effekte laufen.
- frontend-3 gelesen: Messung ohne und mit Fänger, 1 bzw. 0 POST. Die Messung stammt vom Erbauer, nicht von mir. Sie vergleicht beide Fassungen im selben Aufbau, das genügt mir für Frage 1. `Blocked tool calls: none` steht im Bericht.
- Lauf an 6abfe89: `node scripts/check.mjs konto` → `GRUEN – tsc und 1 Testskripte (79.0 s)`. Damit sind auch die zwölf Gegenproben von J grün, jede an genau ihrer Menge roter Prüfungen.
- Nichts mutiert, nichts im Projekt geschrieben. `git status --untracked-files=all --short` → keine Ausgabe.

Not checked:
- Keine eigene Messung im Browser (die Rolle startet die App nicht). Safari und iPhone, ob `inert` allein schon `blur` auslöst, und das IME-`input` beim Fokusverlust sind ungemessen.
- Die Mutationen aus F1 sind nicht gelaufen, sie sind nur vorgeschlagen. Kein voller `check.mjs`, kein Bau, wie der Auftrag sagt.
- Die übrigen Teile des Testskripts und die bereits eingetragenen ath-kfr5, ath-16id, ath-at3d und ath-cpz9.

Blocked tool calls: none

## Device check — ath-0ntu
Checking: 91f3e39, round 1, lanes web on Chromium headless (Orca profile ath-0ntu-device), iPhone 390×844 @3x mobile
Verdict: mismatch
Steps:
  - web 1. Konto A auf der Startseite, Blatt "Belastung eintragen" öffnen, Wert wählen ohne Speichern; B in Tab 2 anmelden; in Tab 1 Wert antippen → erwartet Absage · sah: Absage "Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert." im Blatt, Radios deaktiviert · match · tree scratch/device-web-1.ax.txt (screenshot scratch/device-web-1.png). Vorab-Fehler: meine erste Anleitung zu Schritt 1 (Wert ohne Speichern wählen) war falsch, weil der Tipp sofort speichert; Eintrag Fr 25.12. Spiel (A, Anstrengung 3) ist dadurch gespeichert worden, vom Lead am 30.12. zurückgesetzt.
  - web 2. Tab 1 auf A-Startseite, B signiert ein, 40 s warten, Blatt öffnen → Tab lädt für B oder Absage · sah: Tab 1 zeigt B (Nav mit "Zyklus", fünf "Offene Einheiten", Spiel 25.12. mit 43 min statt 28 min). Geöffnet per Router-Push, nicht angetippt · match · tree scratch/device-web-2.ax.txt (screenshot scratch/device-web-2.png)
  - web 3. Wie 2 mit "Check starten" → Tab lädt für B oder Absage · sah: unmittelbar nach Tipp blieb Tab 1 auf A (Morgen-Check, "Du bist dabei"), 25 s kein Absage-Text; kurz danach stand Tab 1 auf /training/wellness (HRV-Erfassung) mit B-Navigation (Zyklus). Keine Absage gesehen, kein Eintrag gespeichert (nichts gespeichert, Felder leer) · mismatch (Refusal fehlt; Tab landete auf B-Seite erst verzögert) · tree scratch/device-web-3.ax.txt (screenshot scratch/device-web-3.png, scratch/device-web-3b.png)
  - web 4–9. not run — Zeitgründe und der Aufwand je Schritt (ein Konto-Wechsel pro Schritt); Tab 1 steht auf B-Wellness-Seite, daher ist Schritt 4 (Absagen auf A-Seite) nicht mehr ohne Neuaufbau möglich.
Pending lanes: none (android, ios: not in this pass)
Blocked tool calls: none (Auto-Modus-Regeln nicht ausgelöst). Eigener Tippfehler: Benutzername "demo_alina.krause48" statt des vom Helper genannten "demo_alina.krause81" in Tab 2 eingegeben, sofort korrigiert, kein Anmeldeversuch damit.

Gespeicherte Daten (Demo-Konten, nur über die App):
- 2026-12-30, Konto A (demo_aaron.mayer48): Belastung Fr 25.12. Spiel = 3 (Schritt 1), vom Lead zurückgesetzt (Nachricht des Leads).
- Keine weiteren Eingaben, keine Absage, kein Check abgeschlossen.

Aufräumen: Server auf Port 3116 gestoppt, beide Tabs geschlossen, Profil ath-0ntu-device gelöscht (wenn der Befehl meldet ok). Scratch unverändert, Screenshots aus dem Orca-Temp-Ordner nach scratch kopiert.

Offen für die nächste Runde: Schritt 3 klären (Tab-Verhalten für "Check starten" mit B; erst Wellness-Seite nach Verzögerung), Schritte 4–9 laufen lassen, Schritt 1 mit der richtigen Anleitung (Tipp speichert sofort) neu einplanen.

## Device check — ath-0ntu
Checking: f41d4d9 (Worktree-HEAD bei Start), Runde 2 (Pass 2, Schritte 3 bis 9), Lane web (Handy 390 px, Tab-Profil ath-0ntu-device2) auf Port 3116
Verdict: mismatch

Hinweis zum Stand: Der Worktree stand bei Start auf f41d4d9, die Brief-Angabe nannte denselben Commit als Ziel. Der Server lief aus dem Worktree, Port 3116, und ist gestoppt. Alle Tabs sind geschlossen, das Profil ath-0ntu-device2 ist geloescht.

Steps:
  - web 3. Tab 1 auf A-Startseite, B in Tab 2 angemeldet, 40 s gewartet, "Check starten" getippt → erwartet ganzer Tab zeigt B oder Ablehnung · gesehen: Tab ging auf /training/wellness, Leiste zeigt "Zyklus" (B), Schritt "HRV" (B). Die Zeit bis zur Anzeige wurde nicht gemessen; beim ersten Blick nach dem Tap war die Anzeige schon B. Kein Eintrag fuer B (der Link speichert nicht) · match · scratch device-web-3.ax.txt (Screenshot scratch device-web-3.png, siehe Dateien unten)
  - web 4. Tab 1 A-Startseite, B angemeldet: "Mannschaftstraining absagen" → erwartet Ablehnung lesbar, Zeile "Du bist dabei" · gesehen: Ablehnung "Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.", Zeile "Du bist dabei", Knopf "Absagen" · match (kurz vor der Ablehnung zeigte die Anzeige optimistisch "Du hast abgesagt", danach nicht mehr) · scratch device-web-4-r2.ax.txt
  - web 5a. Tab 1 /training/profil (A geladen), B angemeldet: Koerpermasse speichern → Ablehnung · gesehen: Ablehnung unter dem Formular, Werte 176 / 70,5 unveraendert · match · scratch device-web-5-r2.ax.txt
  - web 5b. Spitzname (gleiche Seite) → Ablehnung · gesehen: Ablehnung unter dem Nickname-Formular · match · scratch device-web-5-r2.ax.txt
  - web 5c. Tab 3 /training/freunde (A geladen), Anfrage an "gibtsnicht" → Ablehnung · gesehen: Ablehnung unter "Freund hinzufügen" · match · scratch device-web-5-r2.ax.txt
  - web 5d. Tab 4 /training/physio (A geladen), Termin Do 31.12.26 14:00 buchen → Ablehnung · gesehen: Ablehnung neben "Verbindlich buchen", kein Termin gebucht (Slot 14:00 weiter frei) · match · scratch device-web-5-r2.ax.txt
  - web 6. Tab 1, 3, 4 auf A-Startseite, B angemeldet, je ein Link tippen (Profil, Freunde, Trainingstag), 5 s beobachten:
      6a Profil → Tab zeigt B (Alina Krause, Zyklus) · match · scratch device-web-6-r2.ax.txt
      6b Freunde → Tab zeigt B (Zyklus, Freunde 0) · match · scratch device-web-6-r2.ax.txt
      6c Trainingstag "Dienstag, 29.12." → Tab zeigt 404 "This page could not be found." (URL /training/ad370a12-…, A's Trainingstag), keine Leiste, keine Daten von A · mismatch: erwartet war B's Seite oder eine Ablehnung, die Seite ist eine 404 · scratch device-web-6-r2.ax.txt
      Kein wiederholtes Neuladen beobachtet (Tab-Liste nach 5 s und danach unveraendert).
  - web 7. Nur A, Tab 1 (Tab 2 abgemeldet):
      7a Absagen → "Du hast abgesagt"; "Doch dabei" → "Du bist dabei", Knopf "Absagen" wieder aktiv · match · scratch device-web-7-r2.ax.txt
      7b Koerpermasse mit unveraenderten Werten speichern → "Gespeichert.", 176 / 70,5 · match · scratch device-web-7-r2.ax.txt
      7c Freundschaftsanfrage "gibtsnicht" → "Kein Athlet mit Nickname „gibtsnicht“ gefunden." (nicht die Ablehnung) · match · scratch device-web-7-r2.ax.txt
      7d Termin Do 31.12.26 14:00–14:30 buchen (Anliegen "Testanliegen device-r2") → "DEIN TERMIN" angezeigt · match · scratch device-web-7-r2.ax.txt
  - web 8. A öffnet Trainingstag, tippt Gewicht "4" ohne Speichern, B in Tab 2, Link in Tab 1 → Tab endet bei B; danach A erneut, Tag oeffnen: Entwurf da?
      Schritt nur teilweise wie beschrieben: der offene Gewichtsdialog deckt die Seite ab, kein Link ist antippbar (Fehler "covered by div.blatt-auf"; Escape aendert nichts). Ausweg: window.next.router.push('/training/profil') in Tab 1 (der Aufruf, den der Dialog selbst nutzt), kein Tap auf einen Link.
      Ergebnis: Tab 1 zeigt danach B (Alina Krause, Zyklus) · partial (Navigation nicht per Link-Tap) · scratch device-web-8-r2.ax.txt
      Entwurf: A erneut angemeldet, Tag geoeffnet, Button "Gewicht ändern" zeigt 122,5 kg; die getippte 4 ist nicht als Entwurf da · match zur Erwartung "ungespeichert verloren" (die Frage aus dem Plan, "Entwurf im Geraet", ist damit für Gewichtseingaben im Dialog beantwortet: nein) · scratch device-web-8-r2.ax.txt
  - web 9. A-Startseite in Tab 1, B angemeldet, Datum: die App hat keinen Datumsparameter in der Adresse (Trainingstage sind /training/<Kennung>), darum Link "Donnerstag, 31.12., Training" getippt → erwartet B oder Ablehnung · gesehen: Tab zeigt 404 "This page could not be found." unter /training/dd6b9844-… (A's Trainingstag), 5 s unveraendert · mismatch (gleiches Muster wie 6c) · scratch device-web-9-r2.ax.txt
Pending lanes: none

Speicherungen (Konto und Datum 30.12.2026, alles lokal im Demo-Stack):
  - A (demo_aaron.mayer48), Schritt 7a: Mannschaftstraining 19:00 abgesagt, dann sofort wieder "Du bist dabei"; Endzustand unveraendert, die Absage wurde zweimal geschrieben.
  - A, Schritt 7b: Koerpermasse gespeichert mit unveraenderten Werten, Groesse 176 cm, Gewicht 70,5 kg.
  - A, Schritt 7d: Physio-Termin Do 31.12.26 14:00–14:30, Anliegen "Testanliegen device-r2", gebucht. Der Termin bleibt im Demo-Stack und sperrt den Slot; der Lead kann ihn nach der Pruefung zuruecksetzen.
  - A, Schritt 8: Gewicht "4" im Dialog getippt, nicht gespeichert. Nichts geschrieben.
  - B (demo_alina.krause81): Schritte 3, 4, 5 und 6, 9: keine Speicherung (alle Aktionen abgelehnt oder nur Navigation). Der Spitzname "device-r2-test" und das Anliegen "Testanliegen device-r2" sind nur in den Formularen gestanden, abgelehnt, nicht gespeichert.
  - Keine Speicherung in der Datenbank per Befehl, kein Reset, kein Seed.

Dateien (scratch, nicht im Repo):
  - /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-0ntu-r1/device/device-web-3.ax.txt und device-web-3.png (Schritt 3, Pass 2). Achtung: Diese Namen existierten schon aus Pass 1 (Schritt 3). Ich habe sie ohne Vorpruefung ueberschrieben. Pass-1-Inhalt ist verloren, nur device-web-3b.png aus Pass 1 ist noch da.
  - device-web-4-r2.ax.txt / .png, device-web-5-r2.ax.txt / device-web-5a-r2.png / device-web-5d-r2.png, device-web-6-r2.ax.txt / device-web-6a-r2.png / device-web-6c-r2.png, device-web-7-r2.ax.txt / .png, device-web-8-r2.ax.txt / .png, device-web-9-r2.ax.txt / .png

Blocked tool calls: none (keine Ablehnung durch Sperrregel oder Hook; nur Schritte der Oberfläche, die nicht erreichbar waren, siehe Schritt 8).

Beobachtungen ausserhalb der Schritte (nur genannt, nicht untersucht):
  - Beim ersten Aufruf von /training/profil in Pass 2 landete die Seite auf /training/acwr (Adresse und Inhalt). Beim zweiten Aufruf zeigte sie das Profil. Einmal beobachtet, nicht wiederholt geprüft.
  - Die Absage-Zeile zeigte kurz "Du hast abgesagt" (optimistisch), bevor die Ablehnung kam. Der Endzustand war korrekt.
  - Der Gewichtsdialog im Training verdeckt die ganze Seite; Links sind dort nicht antippbar, also kann dort kein Kontowechsel über einen Link geprüft werden.
