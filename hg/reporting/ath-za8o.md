# Report — ath-za8o

## Task: ath-za8o
Bead: ath-za8o · Branch: task/ath-za8o-morgen-check-konto
Plan: hg/implementation_plan/ath-za8o.md — Morgen-Check lehnt bei fremdem Konto ab. Review depth: standard.

### Dispatched
- critical 1 (Plan, mit ath-dvy): ctx_7abb30a4977c, claude-opus-5-5 high, 29.12.2026, worktree ath-za8o-plan-r1 → concerns, 5 h, alle eingearbeitet
- backend 1: Abschnitt „Backend“ · dispatch ctx_fdb987040374 · worktree ath-za8o-morgen-check-konto → fertig, 622 Prüfungen, Commit 97f77a1
- frontend 1: Abschnitt „Frontend“ · dispatch ctx_09ddc8ba3e82 · dieselbe Worktree → fertig, Commit d7cad0d
- critical 1 (Diff, d7cad0d): dispatch ctx_509b589ed171 · worktree ath-za8o-r1 → pass, 2 h
- backend 2: zwei Prüfungen im Testskript · dispatch ctx_f6b9dd1a60c0 → fertig, 676 Prüfungen, Commit 2f191a3; auch Zustand, Memo und Callback bleiben geprüft (Lead)
- device 1 (2f191a3, Port 3115, Worktree ath-za8o-r1) · dispatch ctx_f9cd10d46387 → match; Konten: A demo_charlotte.frei69, B demo_katharina.gruber71, Gegenprobe auf 3d33d0f mit demo_sophie.ziegler72 und demo_lina.vogt70

- docs 1: dispatch ctx_130ea8530666 · Worktree ath-za8o-morgen-check-konto → fertig, Commit 930e20b

### Cross-agent adjustments

### Blocked tool calls
- docs 1: none → Audit-Log gelesen (97651fbc): keine Ablehnung, kein secret_hits
- device 1: im Bericht „none“. Nach dem Bericht lehnte die automatische Prüfung (auto mode) eine Korrektur an der eigenen Berichtsdatei ab, nicht wiederholt, im worker_done gemeldet → Audit-Log gelesen (881a9370): keine Ablehnung eines Wächters, kein secret_hits
- backend 2: none → Audit-Log gelesen (4d544cf3): keine Ablehnung, kein secret_hits
- critical 1 (Diff): none → Audit-Log gelesen (8991ad4f): keine Ablehnung, kein secret_hits. Eine Erlaubnisfrage in seinem Terminal hat HG beantwortet.
- frontend 1: none; `next lint` hat im Repo keine Konfiguration → Audit-Log gelesen (9cf5949f): keine Ablehnung, kein secret_hits
- critical 1 (Plan): none → Audit-Log gelesen (a4574345): keine Ablehnung, kein secret_hits
- backend 1: none → Audit-Log gelesen (158ed260): keine Ablehnung, kein secret_hits

### Review
Plan r1: concerns, 5 h, eingearbeitet (Bericht unten).
Diff r1 (d7cad0d): pass, 2 h. Beide werden in der Aufgabe behoben (backend 2), auch der zweite außerhalb der Liste: dasselbe Skript, ein Fall je Aktion.

### Device check
Runde 1 auf 2f191a3 (iPhone-Ansicht 393 px): match, Schritte 1 bis 5 und 9. Gegenprobe am alten Stand: Der Fehler tritt auf.
- **Berichtigung des Leads:** Der Bericht nennt den alten Stand „3d5f6ffe“. Das ist die Kennung eines Browser-Tabs, kein Commit. Die Worktree ath-za8o-plan-r1 steht sauber auf 3d33d0f, und das Transkript zeigt den Start des alten Servers dort.
- Zählung des Leads, sechs Tabellen, lokale Demodaten (`evidence/ath-za8o/zaehlung-*.txt`): Nach Schritt 5 bei B nichts Neues. Bei A ein Wellness-Eintrag, ein Zyklustag, eine Blutungsangabe: Die App speichert die Tageswerte auf dem Weg zum HRV-Schritt, als A angemeldet war. Alter Stand: ein Wellness-Eintrag, ein Zyklustag und eine Blutungsangabe im falschen Konto. Nach Schritt 9 bei B je ein Eintrag, auch HRV.
- Offen: Safari und ein echtes iPhone. Zu den Schritten 7 und 9 gibt es keinen Baum, nur Bilder im Scratch und die Zählung.

### Findings routed
- Grenze, gefunden in der Planprüfung zu ath-0ntu (29.12., gelesen, nicht gemessen): Die Kennung hängt am Zeichnen, nicht am Tab. Öffnet jemand im alten Tab das Blatt des Morgen-Checks erst nach dem Kontowechsel, kann der Server es für das neue Konto zeichnen, und der Vergleich passt. ath-0ntu schließt das für alle Athleten-Seiten (Tab merkt sich sein Konto). Offene Seiten und Blätter schützt ath-za8o.
- ath-0ntu (a): übrige Athleten-Seiten; HG 29.12.: in den Sprint, nach ath-za8o.
- ath-w9fe (h): Datenbank prüft die Besitzerin des eigenen Symptoms nicht.

### Autopilot decisions
not under autopilot

### CI
GitHub startet keine Läufe (ath-ruq). Ersatz lokal auf 930e20b, 29.12.2026: `check.mjs` GRÜN, tsc und 146 Testskripte (736,0 s); danach `next build` Ausgang 0, Platzhalter-Schlüssel, Europe/Berlin. Nicht gelaufen: der Job `datenbank` (keine Migration in der Aufgabe).

### Gate B
HG 29.12.2026, Dialog: „Freigeben (Recommended)“. Merge 2a52d6c nach `entwicklung`, gepusht. Konflikte nur in drei Doku-Tabellen (gegen ath-dvy), beide Seiten behalten. Auf dem gemergten Stand gelaufen: tsc, belege, zugang-gesperrt, konto-der-seite (676), zyklus-wellness; nicht der volle `check.mjs`.

### Documentation
Commit 930e20b; der Lead hat das Diff gelesen. Die Grenze „Blatt erst nach dem Wechsel geöffnet“ steht dort noch nicht, sie kommt mit ath-0ntu.

### Specialist reports


## Critical review — ath-za8o
Reviewing: plan at 3d33d0f (Plan `hg/implementation_plan/ath-za8o.md`, nicht committet), depth standard, round 1
Verdict: concerns
Findings:
  - Plan, Device check, Schritt 1 (und 3, 6) mit `src/lib/supabase/middleware.ts:113-118`, `src/components/entwuerfe/speicher.ts:195-204,236-242`, `src/components/entwuerfe/Waechter.tsx` (in `src/app/layout.tsx`). Problem: „In einem zweiten Tab desselben Browsers B anmelden“ geht so nicht. Ist A angemeldet, leitet die Middleware `/login` auf `/` um. Der Anmelde-Helfer weigert sich dann, weil die URL nicht mehr wörtlich `/login` ist (Profil, Sign-in). Meldet sich A vorher über den Knopf ab, setzt das den Merker, und der Wächter lädt Tab 1 sofort neu: Der alte Stand, den der Schritt braucht, ist weg. Genau diese Falle hat critical in ath-jmw3 gefunden (`reporting/ath-jmw3.md:111`), und der Plan von ath-jmw3 hat sie behoben (`implementation_plan/ath-jmw3.md:18,60`). Dieser Plan übernimmt das nicht. Die einzige Browser-Kontrolle für die Abnahme „(Test und Browser)“ kann so nicht rot werden. · Trigger: der Ablauf, wie er geschrieben ist. · Fix: Wie in ath-jmw3 Schritt 2: A's Sitzung ohne den Knopf beenden. Dazu die Anmelde-Cookies des Browserkontexts löschen (nach Namen, nie Werte lesen), dann in Tab 2 B anmelden. Gegenprobe: Schritt 1 einmal auf `entwicklung` 3d33d0f. Dort muss die Wellness von A in B's Konto landen (die Zeilenzählung des Leads zeigt es). Die Zählung nennt ihre Tabellen: `wellness_entries`, `hrv_entries`, `cycle_checkins`, `cycle_checkin_symptoms`, `cycle_bleeding_items`, `cycle_custom_symptoms`, je Konto. · Owner: lead (Plan), device · Class: h — Kontrolle ohne Zähne, kein Produktfehler · In diff: yes (Plan)
  - Plan, Frontend Z. 25 und Controls per layer Z. 58, mit `src/components/training/check/MorgenCheck.tsx:96-126`, `src/app/training/wellness/page.tsx:33`, `src/app/training/@blatt/(.)wellness/page.tsx:25`. Problem: „Das Bauteil beginnt neu, wenn sich `kontoId` ändert“ reicht nur in einer Form: als neue Instanz (`key`), sodass die Antworten und die Kennung immer aus demselben Zeichnen stammen. Zwei andere Formen lassen genau den Fehler offen, vor dem der Plan selbst warnt (Z. 13). (a) Ein Zurücksetzen per `useEffect` oder ein `useFolgtProp` je Feld: Das erste Zeichnen mit B's Props trägt noch A's Antworten. Ein Tipp in diesem Zeichnen, oder ein Feld, das beim Zurücksetzen vergessen wurde, wird mit B's Kennung geschickt und besteht den Vergleich. Allein `MorgenCheck` hat 11 `useState`, dazu `customs` und `newLabel` in `CycleFields`. (b) Die Kennung über eine Ref („neuester Wert“) lesen: Dann paart der Abschluss von `speichern` nach dem `await` A's Antworten mit B's Kennung. Keine Kontrolle fängt ein fehlendes `key`. `tsc` sieht nur eine fehlende `kontoId`, und die kommt über `morgenCheckProps` ohnehin an beiden Stellen an. device Schritt 4 lädt hart neu, das hängt das Bauteil mit oder ohne `key` neu ein. Die Zeile „device fängt verlorene oder mitgenommene Antworten“ stimmt für diesen Fall also nicht. · Trigger: Das Bauteil bekommt bei bleibender Instanz B's Props. Das geschieht durch `router.refresh()` oder ein erneutes Lesen derselben Route im alten Tab. Heute ist das selten: Ich habe im Morgen-Check keinen Weg gefunden, der es nach dem Wechsel auslöst, ohne das Bauteil auszuhängen. Es ist aber genau die Falle, die der Plan nennt. · Fix: Im Plan festlegen: `export default function MorgenCheck(p) { return <MorgenCheckInhalt key={p.kontoId} {...p} /> }`, das ist eine Stelle für beide Einbaustellen und jede künftige. `kontoId` wird nur aus `p` desselben Zeichnens gelesen, nie aus einer Ref oder einem Kontext. In „Controls per layer“: „Neubeginn: nur gelesen (critical, Diff), kein Test, kein device-Schritt“ statt des device-Satzes. · Owner: frontend, lead (Plan) · Class: h — heute kein erreichbarer Weg gefunden; der Plan muss die sichere Form vorschreiben und darf keine Kontrolle behaupten, die es nicht gibt · In diff: yes (Plan)
  - Plan, Backend Z. 31, mit `scripts/test-konto-der-seite.mjs:280,293-295,402-411`, `src/lib/monitoring/schalter.ts:23`. Problem: „dieselben Fälle wie die vorhandenen“ lässt drei Lücken. (1) Die Prüfung „beide Konten unverändert“ vergleicht nur `cycle_access_grants`, `cycle_settings` und `cycle_access_log` (Z. 280). Für die drei neuen Aktionen kann sie nicht rot werden. Die Gegenprobe „erst nach dem ersten Schreiben“ würde dann nur an „keine Tabelle angefasst“ rot, nicht an der Prüfung, für die sie gebaut ist (Konventionen C: die Prüfung nennen, die rot wird). (2) Der Plan verlangt den Vergleich vor dem Schalter (Look at, Z. 38). `verfahrenSperre` liest `monitoring_config` über `createAdminClient`. Ersetzt der Test `@/lib/monitoring/schalter` durch einen Platzhalter ohne Zähler, sieht die Prüfung „kein Client, keine Tabelle“ das Lesen nicht. Dann gibt es für diese Reihenfolge keine Kontrolle. (3) Bei `saveTagescheckin` laufen alle Schreibvorgänge in `checkinSchreiben` unter `schreibAktion`. Die Gegenprobe N braucht dort einen eigenen Anker. · Trigger: Der Test wird nach dem Muster der Zyklus-Aktionen erweitert, ohne Schnappschuss und Schalter anzupassen. · Fix: Der Schnappschuss `unveraendert` umfasst `wellness_entries`, `hrv_entries`, `cycle_checkins`, `cycle_checkin_symptoms`, `cycle_bleeding_items` und `cycle_custom_symptoms`, für beide Konten vorbelegt. Der Schalter läuft echt gegen die Attrappe, mit `monitoring_config` (SIE's Mannschaft an), oder ein zählender Ersatz steht im Tupel „kein Zugriff“. Zusätzliche Gegenprobe je Aktion mit Schalter: „Vergleich nach dem Schalter“, muss an „kein Client“ rot werden. Anker N für `saveTagescheckin`: `const r = await schreibAktion(…); <Vergleich>; return r;`. Für `saveHrv` und `addCustomSymptom` passt `UPSERT_GEPRUEFT` (je einmal in der Funktion, `hrv/actions.ts:54`, `zyklus/actions.ts:256`). Je Zweig ein Fall: `saveTagescheckin` mit Zyklus (Symptom und Mengenposten) und ohne, `addCustomSymptom` neu und Duplikat (Duplikat liest nur). Teil C und D (Exporte, Import der Regel, kein eigener Vergleich) auch für `tages-actions.ts` und `hrv/actions.ts`. Die erwartete Antwort bei eigener Kennung und falscher Rolle ist je Aktion verschieden („Nur Athleten …“ statt „Nicht verfügbar.“). · Owner: backend · Class: h — Robustheit der Kontrolle, kein Produktfehler · In diff: yes (Plan)
  - Plan, Context und Acceptance (fehlt), mit `supabase/migrations/0085_cycle_tracking.sql:68-95`. Problem: Der Plan sagt nichts über Daten, die der Fehler schon in das falsche Konto geschrieben hat. Ganz finden lassen sie sich nicht, eine Teilmenge hinterlässt aber eine Spur: Ein Check-in von B, der ein eigenes Symptom von A trägt. Die Zeilenregel von `cycle_checkin_symptoms` prüft nur, wem der Check-in gehört, nicht, wem `custom_symptom_id` gehört. Dieselbe Lücke erlaubt es einer Spielerin, absichtlich eine fremde `custom_symptom_id` anzuhängen. Dafür braucht sie die fremde UUID, und die bekommt der Client nie (`cycle_custom_symptoms` nur eigene Zeilen). Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select count(*) from cycle_checkin_symptoms s join cycle_checkins c on c.id = s.checkin_id join cycle_custom_symptoms cs on cs.id = s.custom_symptom_id where cs.player_id <> c.player_id;` · Trigger: alter Tab vor diesem Fix, mit eigenem Symptom gespeichert. · Fix: Abfrage in den Plan (für HG, vor oder nach dem Merge). Bei einem Ergebnis über 0 entscheidet HG, was mit den Zeilen geschieht. Die fehlende Prüfung auf die Besitzerin des Symptoms als eigener Befund (storage), nicht hier. · Owner: lead (Frage an HG), storage (Befund) · Class: h — ob es solche Zeilen gibt, ist ungeprüft; der absichtliche Weg braucht eine UUID, die niemand bekommt · In diff: no (zweiter Teil outside the list)
  - `src/components/training/check/MorgenCheck.tsx:227-236` mit `:167-179`. Problem: Im HRV-Schritt speichert `speichern` erst HRV und ruft dann `gehe`, das die geänderten Tageswerte nachspeichert. Wechselt das Konto genau zwischen den beiden Aufrufen, ist HRV für A gespeichert, die Tageswerte werden abgelehnt, und der Satz sagt „nichts wurde geändert“. · Trigger: Kontowechsel in Tab 2 in den Millisekunden zwischen zwei Anfragen. · Fix: als Grenze im Bericht nennen, nicht bauen. · Owner: lead · Class: h — praktisch nicht erreichbar, nur der Satz wäre falsch, kein Wert landet falsch · In diff: no
Class closed: n/a
Evidence:
  - Context gegen den Code: Die drei Aktionen nehmen die Kennung nur aus der Sitzung: wahr (`tages-actions.ts:80,117`, `hrv/actions.ts:21,43`, `zyklus/actions.ts:227,240,253`). Aufrufer: `saveTagescheckin` und `saveHrv` nur `MorgenCheck.tsx:24-25`. `addCustomSymptom` nur `CycleFields.tsx:112`, und `CycleFields` ist nur in `MorgenCheck.tsx:284` eingebaut. In `src` und `scripts` gibt es keine weiteren Aufrufer (grep). `scripts/test-zyklus-zuruecknehmen-vorher.mjs` lädt `zyklus/actions.ts`, ruft `addCustomSymptom` aber nicht. `angriffe.mjs` nennt die Datei nur im Kommentar (`:2033`). `test-zugang-gesperrt.mjs` folgt nur den Importen der `/expired`-Dateien, ein neuer Import der Regel in `tages-actions`/`hrv/actions` ändert dort nichts. Einbau an zwei Stellen, beide über `morgenCheckProps`: wahr (`wellness/page.tsx:33`, `@blatt/(.)wellness/page.tsx:25`, `daten.ts:100-116`). `requireFemalePlayer` nur von `addCustomSymptom`: wahr (`zyklus/actions.ts:56-61,227`). `saveHrv` gehört dazu: richtig, sonst schriebe Schritt 2 weiter fremd.
  - Falle `useState`, andere Wege: Blatt, Zurück-Cache (Safari stellt Tab 1 samt Zustand wieder her), Router-Cache (Zurückkehren in 30 s zeigt die zwischengespeicherte Seite von A, neue Instanz), eine Anfrage, die noch läuft, eine eingereihte Anfrage (Next reiht Aktionen hintereinander). Auf jedem dieser Wege kommen A's Antworten mit A's Kennung, aus demselben Zeichnen oder demselben Abschluss. Bei Sitzung B ist das eine Absage, bei Sitzung A richtig. Eine laufende Anfrage trägt die Cookies vom Zeitpunkt des Sendens. Einen Weg, auf dem A's Antworten mit B's Kennung gehen, habe ich nur gefunden, wenn die Instanz bleibt und die Props wechseln (Befund 2). Der Wächter lädt nur nach einem Abmelden über den Knopf neu (`speicher.ts:236-257`), nicht nach einem Anmelden.
  - Kein Neuladen nach der Absage: Für die Athletin bleibt nichts hängen. `speichert` wird im `finally` frei, der Knopf bleibt nutzbar. `fehler` steht über dem Knopf und wird nur von `zuSchritt` gelöscht. Im HRV-Schritt bleibt `tagGeaendert` bei einer Absage gesetzt (`:177` vor `:178`), die Tageswerte werden weder verworfen noch als gespeichert gezählt. Das gilt heute und bleibt so, solange `gehe` nicht geändert wird. Gewinn gegenüber ath-jmw3: Weil die Seite nicht neu liest, geht der Satz auch dann nicht verloren, wenn B ein Trainer ist (dort ath-0pxn). Meldet A sich wieder an (Anmelden setzt keinen Merker), speichert Tab 1 danach richtig. Abwägung für HG, kein Befund: A's Antworten (Art. 9) bleiben in einem Tab sichtbar, dessen Sitzung B gehört. Sichtbar waren sie dort aber schon vor dem Tipp, ein Neuladen nach dem Tipp verkürzt das nur.
  - Umfang: ath-0ntu (`bd show`) ist Klasse a, P2, deferred. Belastung, Training, Körpermaße und Freunde sind eigene Seiten mit eigenem Laden. Der Morgen-Check führt zur Belastung per Navigation (`MorgenCheck.tsx:184-187`), die Belastung liest dann für die Sitzung neu und erbt keine alte Kennung. Die Abgrenzung stimmt. Nach dem Row Bar schlägt der Lead ath-0ntu bei Gate A als Nächstes vor (a wird vorgeschlagen, nicht still geschoben).
  - Kontrollen je Abnahme: „schreiben nichts (Test)“ fängt der erweiterte Test, wenn Befund 3 umgesetzt ist. „(Browser)“ kann es erst mit Befund 1. „Antworten bleiben stehen“ zeigt device Schritt 1. „Nach dem Neuladen keine Antwort des alten Kontos“ ist mit Schritt 4 richtig, sagt aber nichts über `key` (Befund 2). „Mit richtigem Konto wie vorher“ zeigt Schritt 5 und der Testfall mit richtiger Kennung.
  - Nichts ausgeführt außer `grep`, `sed`, `bd show`. Kein Test, keine Mutation. Geschrieben nur diese Datei in den Scratch.
Not checked: `next build`, `tsc`, `check.mjs` (Plan-Review, Maschine belegt); das Aussehen der Absage im Blatt auf dem iPhone (device); ob Safari im Hintergrund das Speicher-Ereignis bekommt; `docs/fehlerarchiv.md` zeilenweise (nur die Familie „halb umgestellt“ über die Aufrufersuche).
Blocked tool calls: none

## Backend report — ath-za8o
Did:
- `src/app/training/wellness/tages-actions.ts`: `saveTagescheckin(kontoId, input)`. Direkt nach `requireUser()` steht `if (!kontoDerSeitePasst(kontoId, me.id)) return { ok: false, message: ANDERES_KONTO_SATZ };`, vor Rolle, Schalter (`verfahrenSperre`) und den Eingabeprüfungen. Geschrieben wird weiter nur mit `me.id` (`checkinSchreiben(s, me.id, …)`). Import der Regel, ein Kommentarblock zum Warum.
- `src/app/training/hrv/actions.ts`: `saveHrv(kontoId, input)`, derselbe Vergleich an derselben Stelle, Upsert weiter mit `me.id`.
- `src/app/training/zyklus/actions.ts`: `addCustomSymptom(kontoId, label)`: `requireUser()`, Vergleich, dann `zyklusFreigeschaltet(me)` („Nicht verfügbar.“). `requireFemalePlayer` ist gelöscht, es gab keinen Aufrufer mehr (grep). Den Kopfkommentar habe ich nachgezogen: vier Aktionen statt drei, der Satz „addCustomSymptom vergleicht NICHT … offener Befund ath-za8o“ ist weg, dazu der Grund, warum kein Helfer die Sitzung holt.
- `src/lib/auth/kontoDerSeite.ts`: nur Kommentare. Neue Aufrufer, Morgen-Check als Anlass, Verweis auf ath-0ntu für die übrigen Seiten. Am `ANDERES_KONTO_SATZ` steht jetzt die Grenze aus dem Plan (Kontowechsel zwischen HRV und Nachspeichern der Tageswerte). Code und Satz sind unverändert.
- `scripts/test-konto-der-seite.mjs`:
  - Die Attrappe führt jetzt eine Welt mit allen Tabellen, für beide Konten vorbelegt: `wellness_entries`, `hrv_entries`, `cycle_checkins`, `cycle_checkin_symptoms`, `cycle_bleeding_items`, `cycle_custom_symptoms` (c1-3), dazu die bisherigen drei und `monitoring_config`. Neue Zeilen bekommen eine Kennung (`neu-<n>`), damit `.select("id").single()` nach Upsert und Insert eine Antwort hat.
  - „beide Konten unverändert“ vergleicht jetzt die ganze Welt, vorher drei Tabellen. „ANDERE unverändert“ bei richtiger Kennung vergleicht alle Zeilen von ANDERE über alle Tabellen. Vorher waren es Anzahl der Freigaben und Einstellungen.
  - Der Schalter ist nicht ersetzt, er läuft echt gegen die Attrappe. Sein Lesen zählt also als Tabelle und Client. Bei richtiger Kennung wird zusätzlich geprüft, dass er gelesen hat.
  - Neue Fälle: `addCustomSymptom` neu und Duplikat (das Duplikat liest nur), `saveTagescheckin` ohne und mit Zyklus (zwei Symptome, davon ein eigenes, und ein Mengenposten), `saveHrv`. Bei eigener Kennung und falscher Rolle erwartet jeder Fall die Antwort seiner Aktion („Nur Athleten können einen Check-in abgeben.“ bzw. „… HRV-Werte erfassen.“ bzw. „Nicht verfügbar.“).
  - Teil C: Exporte je Datei (zyklus, tages, hrv), dazu „jeder Export hat einen Fall“. Teil D: Import der Regel und kein eigener Vergleich, auch für `tages-actions.ts` und `hrv/actions.ts`.
  - Teil G, je neue Aktion: „Regel nicht gerufen“, „Kennung aus der Eingabe“, „erst nach dem ersten Schreiben“. Den Anker für `saveTagescheckin` habe ich nach c1-3 gesetzt: `const r = await schreibAktion(…); <Vergleich>; return r;`. Für `saveTagescheckin` und `saveHrv` kommt „Vergleich nach dem Schalter“ dazu. R1, R2 und R4 tragen je eine Erwartung an einer neuen Aktion.

Why:
- Die Regel gibt es schon. Ich rufe sie auf und baue keine zweite. Der Vergleich steht sichtbar in jeder Aktion, damit das Testskript ihn je Aufrufstelle verderben kann, wie in ath-jmw3.
- Der Vergleich kommt vor den Schalter, weil `verfahrenSperre` schon `monitoring_config` liest, über den Admin-Client. Ohne den echten Schalter in der Attrappe hätte diese Reihenfolge keine Kontrolle (c1-3, Punkt 2).
- `requireFemalePlayer` ist gelöscht statt umgebaut. Ein Helfer, der die Sitzung holt und prüft, lädt dazu ein, den Vergleich hinter ihm zu vergessen. Der Plan sagt „entfällt, wenn niemand sie mehr ruft“.
- Anders als in ath-jmw3 vergleicht der Schnappschuss die ganze Welt. So kann „erst nach dem ersten Schreiben“ an der Prüfung rot werden, für die die Gegenprobe gebaut ist (c1-3, Punkt 1). Der Lauf unten zeigt das.

Evidence:
- `node scripts/test-konto-der-seite.mjs` → `OK – 622 Pruefungen gruen`, Exitcode 0.
- `ZEIGE=1 node scripts/test-konto-der-seite.mjs`: Jede Gegenprobe wird rot, und zwar an den Prüfungen, die sie nennt (der Lauf prüft jede genannte Prüfung einzeln; grün heißt, alle wurden rot). Aus der Ausgabe:
  - „S saveTagescheckin: Vergleich nach dem Schalter“ wird rot (24) nur an „… keine Tabelle angefasst, kein Client, keine Zuständigen gefragt“, nicht an „unverändert“. So war es gemeint: Gelesen ist dann schon, geschrieben noch nicht. „S saveHrv“ ebenso (12).
  - „N Check-in ohne/mit Zyklus: nach dem Schreiben“ (je 64), „N HRV“ (22) und „N Eigenes Symptom“ (44) werden rot an „<Fall> fremde Kennung: beide Konten unverändert“.
  - „Z … Regel nicht gerufen“ für addCustomSymptom (64), saveTagescheckin (84) und saveHrv (42). „Z … Kennung aus der Eingabe“ für dieselben drei (28, 28, 14).
  - Beim Duplikat ohne Regel bleibt die Welt unverändert, nur gelesen wurde. Der Test erwartet dort rot an „kein Zugriff“ und an der Absage, nicht an „unverändert“.
- `node scripts/check.mjs konto-der-seite` → `ROT – 1 von 2 Pruefungen fehlgeschlagen`. Typen ROT, Testskript grün.
- `npx tsc --noEmit`, die vollständige Liste, genau diese drei Fehler und keine anderswo:
  - `src/components/training/check/MorgenCheck.tsx(199,5): error TS2554: Expected 2 arguments, but got 1.` (saveTagescheckin)
  - `src/components/training/check/MorgenCheck.tsx(228,25): error TS2554: Expected 2 arguments, but got 1.` (saveHrv)
  - `src/components/training/CycleFields.tsx(112,23): error TS2554: Expected 2 arguments, but got 1.` (addCustomSymptom)
  Beide Dateien habe ich nicht angefasst und keine Signatur gelockert (Brief).
- Weitere Skripte, die meine Dateien lesen, einzeln:
  - `node scripts/test-zuruecknehmen.mjs` → `OK – 287 Pruefungen gruen`
  - `node scripts/test-zyklus-zuruecknehmen-vorher.mjs` → `OK – 50 Pruefungen gruen (echte Aktionsdatei)`
  - `node scripts/test-schreibpruefung.mjs` → `OK – 49 Pruefungen gruen (611 Dateien, 1888 Funktionen; 49 Aktionsdateien, 0 Ausnahmen).`
  - `node scripts/test-actionguard.mjs` → `OK – 109 Pruefungen gruen`
  - Die Zeilen „Server-Action … fehlgeschlagen“ in diesen Läufen sind Protokollausgaben der Tests selbst. Exitcode jeweils 0.
- Aufrufer, mechanisch gesucht (`grep` über `src` und `scripts`): `saveTagescheckin` nur `MorgenCheck.tsx:24,199`; `saveHrv` nur `MorgenCheck.tsx:25,228` (dazu ein Kommentar in `hrv/page.tsx:7`); `addCustomSymptom` nur `CycleFields.tsx:13,112`. `requireFemalePlayer` hatte keinen weiteren Aufrufer. Skripte, die die Dateien laden: test-konto-der-seite, test-zuruecknehmen und test-zyklus-zuruecknehmen-vorher (zyklus); test-schreibpruefung und test-actionguard durchsuchen alle Aktionsdateien. Alle oben grün. `angriffe.mjs` nennt `zyklus/actions.ts` nur im Kommentar (`:2033`, die Zeilenangabe darin war schon vorher veraltet, das ist nicht von hier).
- Nicht gelaufen (Brief): das ganze `check.mjs`, `next build`, Datenbank, Stack, App. Das Testskript prüft die Aktionen. Ob die Oberfläche die Kennung mitgibt und bei anderem Konto neu beginnt (`key`), prüft es nicht.

Für frontend, die drei Signaturen und ihre Absage:
- `saveTagescheckin(kontoId: string, input: { wellness: TagesWellness; zyklus: TagesZyklus | null }): Promise<SaveResult>`, `SaveResult = { ok: boolean; message: string }` (aus `tages-actions.ts`).
- `saveHrv(kontoId: string, input: HrvInput): Promise<SaveResult>`, `SaveResult = { ok: boolean; message: string }` (aus `hrv/actions.ts`).
- `addCustomSymptom(kontoId: string, label: string): Promise<{ ok: boolean; message: string; id?: string; label?: string }>`.
- Bei fremdem, fehlendem oder leerem `kontoId` antworten alle drei mit `{ ok: false, message: "Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert." }`, dem Wert von `ANDERES_KONTO_SATZ` aus `@/lib/auth/kontoDerSeite`. `addCustomSymptom` gibt dann weder `id` noch `label` zurück. Die Absage wirft nicht, sie kommt vor jedem Zugriff und ohne `revalidatePath`. Die Seite liest also nicht neu. Ohne Sitzung leitet `requireUser()` wie bisher um, bevor verglichen wird.

Questions raised: none. Beobachtung ohne Befund: `addCustomSymptom` ruft `label.trim()` ungeprüft. Ein Wert, der über HTTP kein Text ist, wirft, und `CycleFields` fängt den Wurf nicht. Das war vorher schon so, der Plan lässt es unberührt (Context, ath-qlq). Ich habe nichts daran geändert.
Blockers: none
Blocked tool calls: none

## Frontend report — ath-za8o (Pass 1)

Did:
- `src/app/training/wellness/daten.ts`: `MorgenCheckDaten.kontoId` (Wert `profile.id`, in `ladeMorgenCheck`), und `morgenCheckProps` gibt `kontoId: d.kontoId` mit. Seite und Blatt bauen ihre Props darüber, bekommen die Kennung also ohne eigene Zeile.
- `src/components/training/check/MorgenCheck.tsx`:
  - `MorgenCheckProps.kontoId: string` ist Pflicht.
  - Der Export ist jetzt ein dünner Mantel: `export default function MorgenCheck(p) { return <MorgenCheckInhalt key={p.kontoId} {...p} />; }`. Der bisherige Körper heißt `MorgenCheckInhalt`. Das Bauteil beginnt bei anderer `kontoId` neu (c1-2). Kein `useEffect`, keine Ref, kein Kontext: `p.kontoId` wird nur im Zeichnen der Instanz gelesen, an die es gebunden ist.
  - `saveTagescheckin(p.kontoId, {…})` (`speichereTageswerte`), `saveHrv(p.kontoId, {…})` (`speichern`), `<CycleFields kontoId={p.kontoId} …/>`.
  - Dabei den Einzug des `saveTagescheckin`-Aufrufs gerichtet und das doppelte Semikolon (`});;`) entfernt. Kein Verhalten geändert.
- `src/components/training/CycleFields.tsx`: Prop `kontoId: string`, `addCustomSymptom(kontoId, label)`. Der Satz der Absage landet über das vorhandene `addFehler` am Feld (`<p className="text-xs text-red-300">`), wie jede andere Absage der Aktion.
- Keine Änderung am Aussehen. Kein neues Element, keine neue Klasse, keine neue `text-[…]`-Größe. Der Absagesatz erscheint nur an den vorhandenen Fehlerstellen: `role="alert"` über dem Knopf (Tageswerte und HRV) und am Feld für eigene Symptome.

Mount-Stellen und Aufrufer (mechanisch gesucht, `grep` über `src` und `scripts`):
- `MorgenCheck` wird an genau zwei Stellen eingebaut, beide mit `{...morgenCheckProps(d)}`: `src/app/training/wellness/page.tsx:33` und `src/app/training/@blatt/(.)wellness/page.tsx:25`. Keine dritte. Beide ändere ich nicht, sie bekommen `kontoId` über `morgenCheckProps`.
- `CycleFields` wird nur in `MorgenCheck.tsx:284` eingebaut (jetzt mit `kontoId`). Keine andere Einbaustelle.
- Aufrufer der Aktionen: `saveTagescheckin` nur `MorgenCheck.tsx` (`speichereTageswerte`); `saveHrv` nur `MorgenCheck.tsx` (`speichern`); `addCustomSymptom` nur `CycleFields.tsx` (`eigenesAnlegen`). Sonst nur Kommentare (`hrv/page.tsx:7`, `zyklus/actions.ts`, `lib/auth/kontoDerSeite.ts`) und `scripts/test-konto-der-seite.mjs`.
- Wer `MorgenCheckDaten`/`ladeMorgenCheck`/`morgenCheckProps` nutzt: nur die beiden Seiten oben. Das neue Pflichtfeld bricht niemanden sonst.

Why:
- `key` statt Zurücksetzen (c1-2): Alle Eingaben (11 `useState` in `MorgenCheck`, dazu `customs` und `newLabel` in `CycleFields`) liegen im Zustand. Mit `key` stammen Antworten und Kennung immer aus demselben Zeichnen. Eine bleibende Instanz mit fremden Props kann es nicht mehr geben. Der Mantel ist eine Stelle für Seite, Blatt und jeden künftigen Einbau.
- `kontoId` in die geladenen Daten, nicht in die beiden Seiten: eine Stelle, damit Seite und Blatt nie auseinanderlaufen (Familie „halb umgestellt“).
- Pflichtfeld statt optional: `tsc` fängt eine vergessene Einbaustelle (Controls per layer).

gehe und das Nachspeichern geänderter Tageswerte (gelesen, nicht geändert):
- `gehe` (`MorgenCheckInhalt`): Bei `tagGeaendert && p.wellnessAn` wird `speichereTageswerte()` gerufen. `if (!r.ok) return setFehler(r.message);` kommt vor `setTagGeaendert(false)`. Nach einer Absage bleibt `tagGeaendert` also gesetzt (die Werte werden nicht verworfen und nicht als gespeichert gezählt), der Satz steht über dem Knopf, und die Funktion kehrt zurück, ohne `router.back/push/replace/refresh` oder `window.location.assign` zu erreichen: der Ablauf geht nicht weiter. `speichern` ruft `gehe` mit `await`, das `finally` gibt `speichert` frei, der Knopf bleibt nutzbar.
- HRV-Schritt, Absage von `saveHrv`: `if (!r.ok) return setFehler(r.message);` vor `await gehe(ziel)`. Kein Weiterkommen, keine Änderung nötig.
- Tageswerte-Schritt, Absage von `saveTagescheckin`: dieselbe Form, `setTagGeaendert(false)` nur nach `ok`.
- Der Satz bleibt bis `zuSchritt` stehen (das `setFehler(null)` macht), die Seite lädt nach einer Absage nicht neu, die Antworten bleiben im Zustand.
- Grenze (aus dem Plan, im Bericht zu nennen, nicht gebaut): Wechselt das Konto genau zwischen `saveHrv` und dem Nachspeichern der Tageswerte in `gehe`, ist HRV für das richtige Konto gespeichert, und der Satz sagt trotzdem „nichts wurde geändert“. Kein Wert landet falsch.
- Beobachtung ohne Befund: Der Absagesatz ist derselbe, ob `saveHrv` oder das Nachspeichern ihn liefert. Wer nach einer Absage im HRV-Schritt erneut „Speichern“ tippt, ruft `saveHrv` noch einmal; auch das lehnt ab. Nichts wird doppelt geschrieben.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, Exitcode 0. Die drei vorherigen Fehler (`MorgenCheck.tsx:199`, `:228`, `CycleFields.tsx:112`) sind weg, kein neuer.
- `node scripts/check.mjs konto-der-seite` → `GRUEN – tsc und 1 Testskripte (26.6 s)`.
- Weitere Läufe mit Filter, einzeln: `node scripts/check.mjs design` → `GRUEN – tsc und 2 Testskripte` (enthält die Ratsche `test-design.mjs`, keine neue `text-[…]`-Größe); `node scripts/check.mjs entwurf` → `GRUEN – tsc und 2 Testskripte`; `node scripts/check.mjs nachtrag` → `GRUEN – tsc und 1 Testskripte`. Ich habe die Skripte mit `grep` nach `MorgenCheck`, `CycleFields`, `wellness/daten` durchsucht: nur `test-konto-der-seite.mjs` nennt sie (in Kommentaren und Fällen). Die anderen oben genannten Skripte lesen `components/training/…` allgemein oder alle Dateien. Das ganze `check.mjs` nicht gelaufen (Brief).
- `scripts/stack-env.sh npx next build` → Exitcode 0 („✓ Compiled successfully“, „Generating static pages (72/72)“). Route-Tabelle: `/training/wellness` 177 B / 96.9 kB First Load JS, `/training/(.)wellness` 1.4 kB / 98.1 kB. Einen Vorher-Wert habe ich nicht gemessen (kein Build auf 97f77a1 gemacht): keine Aussage über eine Veränderung. Warnungen: Edge-Runtime-Hinweis zu `@supabase/supabase-js` und alte Browserslist-Daten, beides nicht von hier.
- `npx next lint --file …` → startet die interaktive ESLint-Einrichtung („How would you like to configure ESLint?“) und bricht ohne Konfiguration ab. Im Repo gibt es also keine ESLint-Konfiguration; das Lint-Ergebnis fehlt. Ich habe nichts bestätigt und keine Konfiguration angelegt (`git status` danach: nur meine drei Dateien).
- Kontrolle für das `key`: gibt es keine, weder Test noch Gerät (Plan, Controls per layer). Es ist nur durch Lesen belegt: `MorgenCheck.tsx` Mantel vor `MorgenCheckInhalt`. Gegenprobe am Quelltext nicht gelaufen: ich habe das `key` nicht entfernt, um zu sehen, was rot wird, weil nichts rot werden kann.

Eigener Blick: nicht gemacht. In meiner Worktree gibt es kein `.lokal/konten.json` (die Datei schreibt der Lead vor dem Durchgang), ohne Konto kommt die App nicht über `/login`, und ich darf keine Daten verändern. Ich habe keinen Server gestartet (Port 3115 nicht belegt, nichts zu beenden). Gelesen, nicht gesehen: der Absagesatz am Feld und über dem Knopf, die Antworten bleiben im Zustand, der Neubeginn bei anderer Kennung. Die Wirkung im Browser prüft device (Plan, Device check, Schritte 1–6).

Nicht angefasst und offen für andere:
- `CycleFields` fängt einen Wurf von `addCustomSymptom` nicht (ath-qlq, Plan). Unberührt.
- Hygiene (nicht eingefaltet, Plan): ath-rf65 (rohe Datenbankmeldungen).
- Absagesatz am Feld ist `text-xs text-red-300` ohne `role="alert"`: Das war schon so (`addFehler`), den Plan lässt Aussehen unverändert. Als Anmerkung für critical/device, kein Befund von mir.

Questions raised: none
Blockers: none
Blocked tool calls: `npx next lint --file …` → kein Block durch eine Regel, sondern der Aufruf scheiterte, weil im Repo keine ESLint-Konfiguration liegt (interaktive Einrichtung, Exitcode 1) → ich habe nicht eingerichtet und lint nicht weiter versucht, Lücke oben genannt. Sonst none.

## Critical review — ath-za8o
Reviewing: diff `entwicklung...task/ath-za8o-morgen-check-konto` at d7cad0d7a336e08af92e557e7d310619fc963056 (Basis entwicklung 3d33d0f), depth standard, round 1
Verdict: pass
Findings:
  - `src/components/training/check/MorgenCheck.tsx:111-113` mit `scripts/test-konto-der-seite.mjs` Teil D. Problem: Der Neubeginn bei anderem Konto hängt allein an `key={p.kontoId}`, und keine Prüfung wird rot, wenn das `key` wegfällt. Die Lesart stimmt heute (siehe Evidence), das hält aber nur, solange ein Reviewer es nachliest (Konventionen D: „A control that holds only because a reviewer reconstructed it is not a control“). · Trigger: Jemand vereinfacht den Mantel später zu `export default function MorgenCheck(p)` mit Körper oder baut `MorgenCheckInhalt` an einer zweiten Stelle ohne `key` ein. Danach trägt eine bleibende Instanz nach `router.refresh()` die Antworten von A mit der Kennung von B, und der Vergleich lässt sie durch. · Fix (klein, Vorschlag): In Teil D von `test-konto-der-seite.mjs` eine Quelltextprüfung ergänzen. (a) Der Standardexport von `MorgenCheck.tsx` gibt genau `<MorgenCheckInhalt key={p.kontoId} {...p} />` zurück. (b) `MorgenCheckInhalt` wird nicht exportiert und kommt im Repo nur an dieser einen Stelle als JSX vor. (c) In `MorgenCheck.tsx` und `CycleFields.tsx` steht `kontoId` nicht in `useRef`, `useContext` oder `useEffect`. Dazu eine Gegenprobe „key entfernt“, die rot werden muss. Das ist nur eine Textprüfung, also schwach. Sie wird aber rot, und heute wird gar nichts rot. Behält der Lead die Planentscheidung „nur gelesen“, gehört der Eintrag ins Hygienebuch. · Owner: backend (Testskript) · Class: h — heute ist kein Weg erreichbar, das `key` ist richtig gesetzt; es geht nur darum, wie gut die Kontrolle künftige Änderungen fängt · In diff: yes
  - `scripts/test-konto-der-seite.mjs:136` (Welt: `monitoring_config` nur mit `wellness_enabled: true, hrv_enabled: true`), `src/app/training/hrv/actions.ts:35`, `src/app/training/wellness/tages-actions.ts:100`. Problem (outside the list): Kein Fall lässt den Schalter AUS. Die Mutante M2 (`if (sperre && false) return …` in `saveHrv`, Schalter wird weiter gelesen, die Sperre aber übergangen) wurde nur an „Gegenprobe ‚S saveHrv …‘: Stelle genau einmal im Text“ rot, also am Textanker, an keiner Verhaltensprüfung. Ohne diesen Anker bliebe sie grün. Vorher hat überhaupt kein Testskript `verfahrenSperre` geprüft (grep über `scripts`: nur dieses Skript). Die Lücke ist also nicht neu, und dieser Diff verkleinert sie sogar. · Trigger: Eine Änderung, die die Sperre in `saveHrv`/`saveTagescheckin` übergeht, bleibt in `check.mjs` grün. · Fix: ein Fall je Aktion mit `monitoring_config` aus: richtige Kennung, dann Absage mit dem Satz aus `schalter.ts` und nichts geschrieben. Das passt in dieses Skript oder in ein eigenes für den Schalter. · Owner: backend · Class: h — schwache Kontrolle, kein Produktfehler · In diff: no (die Schalterzeilen sind unverändert; das Testskript ist im Diff)
Class closed: n/a
Evidence:
  - **Die drei Aktionen** (`tages-actions.ts:94-95`, `hrv/actions.ts:28-29`, `zyklus/actions.ts:225-227`): Der Vergleich steht jeweils in der Zeile direkt nach `requireUser()`, vor Rolle/Geschlecht, vor `verfahrenSperre` (liest `monitoring_config` über `createAdminClient`, `schalter.ts:23`) und vor jedem Zugriff auf `input`. Geschrieben wird nur mit `me.id`: `checkinSchreiben(s, me.id, …)` (`:132`); Symptome und Mengen über `checkinId` aus dem Upsert-Ergebnis; HRV-Upsert `player_id: me.id` (`:51`); Symptom-Insert `player_id: me.id` (`zyklus/actions.ts:252`). `kontoId` kommt in keinem Schreibzugriff vor. `requireFemalePlayer` ist entfernt, `zyklusFreigeschaltet(me)` prüft danach wie vorher (Antwort unverändert „Nicht verfügbar.“). Das einzige Lesen vor dem Vergleich ist das Profil in `requireUser` selbst, und ohne es gibt es nichts zu vergleichen.
  - **Woher `kontoId` kommt** (`wellness/daten.ts:43-104`, `wellness/page.tsx:9-11,33`, `@blatt/(.)wellness/page.tsx:17-19,25`): Seite und Blatt rufen in einer Anfrage einmal `requireUser()`. Das Profil liest `profiles` mit `eq("id", claims.sub)` (`lib/auth.ts:21-31`). Dasselbe `profile` geht in `ladeMorgenCheck`. Jede Vorbelegung filtert auf `profile.id`: Wellness heute, HRV heute, HRV-Vorwerte, Zyklus über `ladeZyklusCheckin(supabase, profile, …)` (Einstellungen, Check-in, eigene Symptome mit `player_id = profile.id`; Symptome und Mengen über `c.id` dieses Check-ins) und `ladeBelastung(profile)`. `kontoId: profile.id` steht im selben Rückgabeobjekt `d`. `morgenCheckProps(d)` baut daraus Kennung und Vorbelegung zusammen. Kennung und Antworten stammen also immer aus demselben Lauf und gehören zum selben Konto. Den Nutzer-Client baut `createClient()` aus den Cookies derselben Anfrage, die auch `requireUser` liest.
  - **Zustand außerhalb von `MorgenCheckInhalt`**: grep nach `localStorage|sessionStorage|entwuerfe|Entwurf` in `MorgenCheck.tsx`, `check/`, `CycleFields.tsx`, `WellnessFields.tsx`, `@blatt/`, `wellness/` und `training/layout.tsx` findet keine Entwürfe (nur das Wort „Entwurf“ in zwei Kommentaren im Layout). Die Entwurfsablage (`components/entwuerfe/*`) nutzen nur `SignOutForm`, `TrainingDayView`, `beginnUmgebung` und `beginnWarteschlange`. `Blatt.tsx` hält nur Ziehgesten und den Body-Overflow, keine Antworten. `CycleFields` (`customs`, `newLabel`, `addFehler`) hängt unter `MorgenCheckInhalt` und beginnt mit ihm neu. Kein Service Worker, kein `BroadcastChannel`, kein `sendBeacon` (grep `src`, `public`). Router-Cache, Zurück und bfcache stellen eine Seite von A immer als Ganzes wieder her, mit A's Kennung und A's Antworten aus demselben Zeichnen. Bei Sitzung B ist das eine Absage, kein Fehlschreiben. Eine Instanz bekommt fremde Props nur bei `router.refresh()` oder beim erneuten Lesen derselben Route, und dann wechselt `key` mit `kontoId`, und das Bauteil hängt sich neu ein. In `MorgenCheckInhalt` wird `p.kontoId` nur aus `p` gelesen: `speichereTageswerte` (`:220`), `saveHrv` (`:249`), `CycleFields kontoId` (`:305`). Keine Ref, kein Kontext, kein Effekt. Die Abschlüsse nach `await` (`gehe`, `speichereTageswerte`) halten das `p` ihrer eigenen Instanz.
  - **`gehe` im HRV-Schritt** (`MorgenCheck.tsx:188-215, 240-263`): Lehnt `saveHrv` ab, kehrt die Funktion vor `gehe` zurück (`:255`). Lehnt das Nachspeichern ab, steht `if (!r.ok) return setFehler(r.message)` (`:198`) vor `setTagGeaendert(false)` (`:199`). Die Tageswerte bleiben also geändert und gelten nicht als gespeichert. Es gibt keine Navigation, kein `refresh`, und das `finally` gibt den Knopf frei. Gleiches gilt für den Nebenknopf „Heute nicht gemessen/Unverändert lassen“ (`:405`, ruft `gehe` direkt). Die Grenze „Kontowechsel zwischen HRV und Nachspeichern“ steht als Kommentar an `ANDERES_KONTO_SATZ`.
  - **Andere Aufrufer und Schreibwege**: Ein grep über `src`, `scripts` nach `saveTagescheckin|saveHrv|addCustomSymptom|requireFemalePlayer` findet die drei Aktionsdateien, `MorgenCheck.tsx`, `CycleFields.tsx`, `hrv/page.tsx` (nur ein Kommentar), `kontoDerSeite.ts` (Kommentar) und `test-konto-der-seite.mjs`. Geschrieben wird in die sechs Tabellen nur an diesen Stellen (grep `.from("<Tabelle>")` mit `upsert|insert|delete|update` über `src`): `tages-actions.ts:157,183,205,210,224,229`, `hrv/actions.ts:49`, `zyklus/actions.ts:251`. Alles andere liest nur (`training/page.tsx`, `wellness/daten.ts`, `zyklus/page.tsx`, `lib/cycle*`, `lib/briefing/load.ts`, `lib/monitoringTeam.ts`, Admin-Seiten, `vbg/export-actions.ts`). Es gibt keine RPC in `app/training` oder `lib/cycle` auf diese Tabellen (nur `fortschritt/actions.ts`, andere Funktionen) und keinen Schreibzugriff aus dem Browser.
  - **Schnappschuss im Test, alte drei Aktionen** (`git show entwicklung:scripts/test-konto-der-seite.mjs` gegen HEAD gelesen): Vorher verglich „beide Konten unverändert“ `[Freigaben ohne id, Einstellungen, Protokoll]`. Jetzt vergleicht es die ganze Welt samt ids, also strenger. Vorher hieß „ANDERE unverändert“ bei richtiger Kennung: Anzahl der Freigaben von ANDERE = 1 und ihre Einstellung gleich. Jetzt ist es `anteil(ANDERE)` über alle Tabellen. Neu laden, Rolle/Geschlecht mit eigener und fremder Kennung, Umleitung, Exporte und die Gegenproben R1–R4, Z und N bleiben für die drei alten Aktionen mit denselben Erwartungen und Ankern. Dazu kommen Erwartungen an den neuen Aktionen. Die Attrappe klont die Welt (`structuredClone`), WELT selbst wird nicht verändert.
  - **Eigene Mutanten auf einer Kopie** (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-za8o-r1/critical/kopie`, rsync ohne `node_modules`, `.git`, `.next`, `.lokal`, `node_modules` als Symlink; nacheinander, je ein Lauf, `node scripts/test-konto-der-seite.mjs`; zum Vergleich das alte Testskript aus `entwicklung` als `scripts/test-konto-alt.mjs` in der Kopie). Ausgangslage in der Kopie: neu `OK – 622`, alt `OK – 322`.
    - M1, alte Aktion: In `setCycleAccess` Freigeben steht nach dem Upsert `update({ category: input.category }).eq("category", "detail")`. Das ist ein Schreibzugriff ohne Filter auf die Spielerin und ändert die Freigabe von ANDERE von detail auf insights. Altes Skript: `OK – 322 Pruefungen gruen`, sieht es also nicht. Neues Skript: genau 1 rot, `setCycleAccess Freigeben richtige Kennung: hat für SIE gewirkt, ANDERE unverändert` (erhalten `category: "insights"` bei g-1). Der neue Schnappschuss ist für die alten Aktionen also mindestens so stark und an dieser Stelle stärker.
    - M2, `saveHrv` `if (sperre && false)`: rot nur an „Gegenprobe ‚S saveHrv: Vergleich nach dem Schalter‘: Stelle genau einmal im Text“, ein Textanker, keine Verhaltensprüfung → Befund 2.
    - M2b, `saveHrv` liest den Schalter nicht (`const sperre = null`): rot an `saveHrv richtige Kennung: Schalter gelesen` und an der S-Gegenprobe („rot an … kein Zugriff“ wird nicht mehr erfüllt). Die neue Prüfung „Schalter gelesen“ hat also Zähne.
    - M3, `addCustomSymptom` mit dem Vergleich hinter der Duplikat-Abfrage (vor dem Insert): 36 rot, darunter `addCustomSymptom Duplikat fremde Kennung: Absage „anderes Konto“` (erhalten `ok: true, id: "eigen-sie"`), `… neu fremde Kennung: keine Tabelle angefasst …` (erhalten ein `select` auf `cycle_custom_symptoms`) und `… Spieler/Betreuerin mit fremder Kennung` (erhalten „Nicht verfügbar.“). Rot an den gemeinten Prüfungen.
    - M4, Test-Mutante: „beide Konten unverändert“ zurück auf die alten drei Tabellen. 20 rot, alle als „Gegenprobe … rot an ‚… beide Konten unverändert‘“ bei addCustomSymptom, saveTagescheckin und saveHrv (R1, R2, R4, Z, N). Die Erweiterung auf sechs Tabellen trägt also, und die Gegenproben merken, wenn sie wieder enger wird.
    - Nach jeder Mutante mit Edit zurückgesetzt; `diff -r -q <worktree>/src <kopie>/src` und `diff -q` des Testskripts danach leer.
  - **Zahlen aus dem Backend-Bericht nachgerechnet** (`ZEIGE=1` in der Kopie, unverändert): 622 Prüfungen; S saveTagescheckin 24, S saveHrv 12, N Check-in ohne/mit Zyklus je 64, N HRV 22, N Eigenes Symptom 44, Z „Regel nicht gerufen“ 64/84/42, Z „Kennung aus der Eingabe“ 28/28/14. Alles stimmt.
  - **Läufe im Projekt**: `node scripts/check.mjs konto-der-seite` → `GRUEN – tsc und 1 Testskripte (44.0 s)` (tsc ok). Dazu ein versehentlicher Lauf `node scripts/test-konto-der-seite.mjs` im Worktree statt in der Kopie (vor dem `cd`), unverändert → `OK – 622 Pruefungen gruen`; er liest nur.
  - **Fehlerfamilien**: halb umgestellt – alle Aufrufer und Einbaustellen erfasst, `kontoId` ist Pflicht, und tsc ist grün. Zweite Antwort – die Regel `kontoDerSeitePasst` wird gerufen, Teil D prüft, dass daneben kein eigener Vergleich steht. Server-Aktion ohne Mannschaftsprüfung – nur eigene Zeilen, der Schalter über `me.team_id`. Ladezeit – keine neue Abfrage, `daten.ts` reicht nur einen vorhandenen Wert weiter. Datenschutz – keine neue Tabelle oder Spalte, die Absage protokolliert nichts und gibt keinen Gesundheitswert aus.
  - **Repo unberührt**: `git -C <worktree> diff --exit-code` → keine Ausgabe, Exitcode 0. `git -C <worktree> status --untracked-files=all` → `On branch review/ath-za8o-r1` / `nothing to commit, working tree clean`.
Not checked: `next build` und das ganze `check.mjs` (Brief; frontend hat `next build` gemeldet). Das Aussehen der Absage auf Seite und Blatt, ob Next nach einem Kontowechsel `router.refresh` wirklich mit neuem `key` neu einhängt (zur Laufzeit, nur gelesen), Safari/bfcache (device). Die echte Datenbank und die Abfrage auf falsch abgelegte Symptome (HG). Die Doku-Zeilen (`ARCHITEKTUR.md` u. a.) gehören zum Doku-Durchgang. `docs/fehlerarchiv.md` nicht Zeile für Zeile, nur die Familien oben.
Blocked tool calls: none. (`git show … --output=<datei>` hat eine leere Datei geschrieben und den Text auf stdout ausgegeben. Das war keine Ablehnung; danach habe ich mit `>` in dieselbe Scratch-Datei umgeleitet.) Liegen geblieben im Scratch, nicht gelöscht: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-za8o-r1/critical/kopie/` (Kopie samt Symlink `node_modules` und `scripts/test-konto-alt.mjs`).

## Backend report — ath-za8o (Pass 2)
Did:
- Nur `scripts/test-konto-der-seite.mjs` (+193/−9 laut `git diff --stat`). Kein Produktcode.
- **Befund 1, Teil D2** (neu, nach dem bisherigen Teil D): Textprüfung am Quelltext ohne Kommentare.
  - (a) `MorgenCheck.tsx` hat genau ein `export default`. Dessen Körper (bis zur `}` am Zeilenanfang, Leerraum zusammengezogen) ist genau `return <MorgenCheckInhalt key={p.kontoId} {...p} />;`.
  - (b) `MorgenCheckInhalt` wird nicht exportiert (`export … MorgenCheckInhalt`, `export { … }`). Über alle `.ts`/`.tsx` unter `src` (rekursiv) steht es genau einmal als JSX, nämlich `MorgenCheck.tsx: <MorgenCheckInhalt key={p.kontoId} {...p} />`. Der Name kommt dort genau zweimal vor (Definition und dieser Einbau), damit auch `createElement(MorgenCheckInhalt…)` oder eine Weitergabe als Wert auffällt.
  - (c) In `MorgenCheck.tsx` und `CycleFields.tsx` steht `kontoId` in keinem Aufruf von `useRef`, `useState`, `useReducer`, `useMemo`, `useCallback`, `useEffect`, `useLayoutEffect`, `useInsertionEffect`, `useContext` oder `createContext`. Geprüft wird jeweils von der Zeile des Aufrufs bis zu seiner schließenden Klammer, Typargumente werden übersprungen; `const kontoId = useContext(…)` fällt so auch auf. Dazu in keinem `.current = …` und in keinem `.Provider`. Den Brief („Ref, Kontext, Effekt“) habe ich um Zustand, Memo und Callback erweitert, weil diese die Kennung genauso einfrieren. Begründung unter Why.
  - Ein Kommentar über D2 sagt, dass das eine Textprüfung ist, und zählt auf, was sie nicht sieht. Ob React zur Laufzeit neu einhängt und Next die neuen Props liefert: das sieht nur device. Ebenso wenig eine Kennung unter anderem Namen (`const id = p.kontoId; useRef(id)`, beim Entpacken umbenannt, `profile.id` über eine andere Prop), einen Mantel außerhalb, Zustand in anderen Kindern oder im Browser-Speicher. Klammern in Zeichenketten zählt sie nur grob.
  - 12 Gegenproben D2, jede muss **genau** an ihren Prüfungen rot werden (Vergleich der ganzen Rot-Liste, nicht nur „enthält“). Gegenproben auf `MorgenCheck.tsx`:
    - key entfernt → (a), (b JSX)
    - key aus anderer Prop → (a), (b JSX)
    - Mantel aufgelöst, der Körper ist wieder der Standardexport → (a), (b JSX), (b Name)
    - zweiter Einbau ohne key in derselben Datei → (b JSX), (b Name)
    - zweiter Einbau ohne key in einer anderen Datei unter `src` (nur als Ersatztext, nichts angelegt) → (b JSX), (b Name)
    - `MorgenCheckInhalt` exportiert → (b Export)
    - `useRef<string>(p.kontoId)` → (c Hook)
    - `useRef("")` + `.current = p.kontoId` → (c current)
    - `useState(p.kontoId)` → (c Hook)
    - Zurücksetzen per `useEffect(…, [p.kontoId])` → (c Hook)
    - `<KontoKontext.Provider value={p.kontoId}>` um den Einbau → (a), (c Provider)

    Die zwölfte auf `CycleFields.tsx`: `kontoId` aus `useContext` statt aus den Props → CycleFields (c Hook).
- **Befund 2, Teil B2** (neu, in `alles()`, also auch in jedem Lauf der G-Gegenproben): je ein Fall für `saveTagescheckin mit Zyklus` und `saveHrv`. Richtige Kennung (SIE). In `monitoring_config` ist nur die Spalte der Aktion aus (`wellness_enabled: false` bzw. `hrv_enabled: false`), die andere bleibt an. Vier Prüfungen je Fall:
  - Absage mit dem Satz, wörtlich aus `schalter.ts` übernommen („Der Wellness-Check ist für deine Mannschaft nicht aktiviert.“ / „Die HRV-Erfassung ist für deine Mannschaft nicht aktiviert.“);
  - das Protokoll der Attrappe ist genau `[{ dienst, monitoring_config, select }]`, also nur der Schalter gelesen und nichts geschrieben;
  - „beide Konten unverändert“: `anteil(SIE)`, `anteil(ANDERE)` und die ganze Welt gleich der Ausgangswelt;
  - nicht neu geladen.

  Dazu `lauf(f, k, ich, welt = WELT)`: die Welt ist wählbar, der Standard bleibt unverändert.
- **Gegenprobe M2** (in G): je Aktion `if (sperre)` → `if (sperre && false)` innerhalb der Funktion. Pflicht: rot an den vier Prüfungen „Schalter aus“ dieser Aktion. Neu ist die Prüfung „rot an nichts sonst“ (Feld `genau` an GEGENPROBEN; die alten Gegenproben bleiben bei „enthält“).
- Kopfkommentar: B2, D2 und die M2-Gegenprobe ergänzt. Der Satz zu dem, was der Test nicht sieht, nennt jetzt D2 statt „nur critical“.

Why:
- Befund 1: Das `key` war nur durch Lesen belegt (Konventionen D: „A control that holds only because a reviewer reconstructed it is not a control“). Ein Test, der JSX rendert, geht in den Skripten nicht (kein JSX-Compiler). Also bleibt nur der Text. Er wird bei den zwei Auslösern aus dem Review rot (Mantel vereinfacht, zweiter Einbau ohne key), und heute wurde gar nichts rot.
- Rot-Liste **genau** statt „enthält“: So zeigt jede Gegenprobe, welche Prüfung sie fängt, und keine Prüfung schlägt nebenbei an (Konventionen C: „A red result does not certify which assertion caught it“).
- (c) um `useState`/`useMemo`/`useCallback` erweitert: Ziel des Plans ist „`kontoId` nur aus den Props desselben Zeichnens“, und `useState(p.kontoId)` verletzt das genau wie eine Ref. Heute kommt keiner dieser Aufrufe mit `kontoId` vor. Ein künftiger, berechtigter `useCallback` mit `p.kontoId` würde rot, und dann muss jemand entscheiden. Wenn der Lead nur den Umfang aus dem Brief will, reicht es, `State|Reducer|Memo|Callback` aus `HOOK` zu streichen; die Gegenprobe „Zustand eingefroren“ fällt dann mit weg.
- Befund 2: Nur die Spalte der Aktion auszuschalten fängt auch eine Aktion, die die falsche Spalte liest. Den Satz habe ich wörtlich übernommen und nicht über `verfahrenSperre(null, …)` erzeugt: Die Erwartung soll nicht vom Prüfling kommen. Ändert jemand den Text in `schalter.ts`, wird der Test rot, und das soll so sein (sichtbarer Text).
- `saveTagescheckin` mit Zyklus statt ohne, weil der Fall in sechs Tabellen schreiben würde. Der Fall ohne Zyklus durchläuft denselben Schalter-Zweig vor jeder Verzweigung nach `zyklus` (`tages-actions.ts:98-101`).

Evidence:
- `ZEIGE=1 node scripts/test-konto-der-seite.mjs` (Worktree) → `OK – 676 Pruefungen gruen` (vorher 622 laut critical). Differenz 54, nachgerechnet:
  - D2: 1 (a) + 1 (b Export) + 2 (b JSX, b Name) + 2 Dateien × 3 (c) = 10;
  - B2: 2 × 4 = 8;
  - M2: 2 × (Anker + 4 + „nichts sonst“) = 12;
  - D2-Gegenproben: 12 × (Anker + genau) = 24.

  Die `ZEIGE`-Zeilen der neuen Gegenproben im Wortlaut:
  - M2 saveTagescheckin rot (4): die vier „saveTagescheckin mit Zyklus Schalter aus: …“;
  - M2 saveHrv rot (4): die vier „saveHrv Schalter aus: …“;
  - D2 wie unter Did aufgelistet (z. B. „key entfernt“ rot (2): (a) | (b) genau einmal als JSX, mit key).
- Mutanten am **echten Text** in einer Kopie (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-za8o-morgen-check-konto/backend/kopie`: `src` und `scripts` kopiert, `node_modules` als Symlink), je eine Mutante pro Lauf, nacheinander:
  - M2 in `hrv/actions.ts` (`if (sperre && false)`) → `7 von 670 Pruefungen fehlgeschlagen`. Rot an den vier Verhaltensprüfungen:
    - „saveHrv Schalter aus: Absage …“ (erhalten `{"ok":true,"message":"HRV gespeichert. Danke!"}`);
    - „… nur der Schalter gelesen, nichts geschrieben“ (erhalten zusätzlich `{nutzer, hrv_entries, upsert}`);
    - „… beide Konten unverändert“ (neue Zeile `neu-1` für SIE, `entry_date 2026-12-29`);
    - „… nicht neu geladen“ (erhalten `["/training","/training/hrv"]`).

    Dazu die zwei Textanker der Gegenproben „S saveHrv“ und „M2 saveHrv“ (Stelle nicht mehr im Text, erwartbar) und „M2 saveTagescheckin: rot an nichts sonst“, weil in diesem Lauf die Basisdatei selbst verdorben ist. Die Mutante wird also an den Verhaltensprüfungen rot, nicht nur am Anker (Befund 2 erledigt).
  - `key` entfernt in `MorgenCheck.tsx` → `14 von 672 Pruefungen fehlgeschlagen`. Im Hauptlauf rot an (a) (erhalten `return <MorgenCheckInhalt {...p} />;`) und an (b) „genau einmal als JSX, mit key“. Die übrigen 12 Treffer sind D2-Gegenproben, deren Basis in diesem Lauf verdorben ist: 4 Textanker nicht gefunden, 8 mit zusätzlichem Rot an (a) und (b JSX).
  - Kopie danach zurückgesetzt (mit Edit); `diff -r -q src <kopie>/src` → keine Ausgabe.
- `node scripts/check.mjs konto-der-seite` → `GRUEN – tsc und 1 Testskripte (4.8 s)`.
- `git status --short` → nur ` M scripts/test-konto-der-seite.mjs`.
- Nicht gelaufen (Brief): das ganze `check.mjs`, `next build`, Datenbank, Stack, App.

Questions raised:
- Keine an den Lead. Zur Entscheidung des Leads: Soll (c) beim Umfang aus dem Brief bleiben (Ref, Kontext, Effekt)? Ich habe zusätzlich Zustand, Memo und Callback geprüft (Why).
- Beobachtung ohne Befund: Die Meldung „beide Konten unverändert“ druckt bei Rot die ganze Welt, mehrere KB. Das ist dieselbe Form wie bei den vorhandenen Prüfungen, also nicht geändert.

Blockers: none

Blocked tool calls: none. Liegen geblieben im Scratch, nicht gelöscht: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-za8o-morgen-check-konto/backend/kopie/` (Kopie von `src` und `scripts` samt Symlink `node_modules`, zurückgesetzt).

## Device check — ath-za8o
Checking: 2f191a3, round 1, lanes web (iPhone 393 px, headless tabs) on the local stack; old-state counter-check on 3d5f6ffe-era worktree ath-za8o-plan-r1 (3d5f6ff…, commit 3d5f6ffe), port 3115
Verdict: match (steps 1 to 5 and 9 as expected on 2f191a3; the counter-check reproduced the bug on the old state, as expected)

Steps:
  - web 1. Als A /training/wellness, vier Fragen und Menstruation beantworten; B in tab 2 anmelden; Speichern in tab 1 → expected Satz „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“, Antworten stehen noch · saw Satz im Alert, Antworten 2/2/2/2, Ja, Tagesmenge mittel unverändert sichtbar · match · device-web-1-refusal.ax.txt (screenshot device-web-1-refusal.png, scratch only)
  - web 2. In tab 1 eigenes Symptom „Geraetetest“ anlegen → expected derselbe Satz, kein neues Symptom · saw Satz im Alert und Absatz beim Symptomfeld, Symptomliste unverändert (10 Standardsymptome, kein Geraetetest), Eingabe steht noch im Feld · match · device-web-2-refusal.ax.txt (device-web-2-refusal.png, scratch only)
  - web 3. Tab 1 frisch als A bis HRV; dann auf B wechseln, RMSSD 45 speichern → expected derselbe Satz · saw Speichern-Taste führt bei A zum HRV-Schritt (Schritt 2 von 2) mit Speichern-Status; beim Wechsel zu HRV hat die App A's Tageswerte gespeichert (Button „Speichern, weiter zu HRV“, Status „Speichern …“, danach HRV-Schritt); bei RMSSD-Speichern als B: Satz im Alert · match · device-web-3-refusal.ax.txt (device-web-3-refusal.png, scratch only)
  - web 4. Tab 1 neu laden → expected leerer Morgen-Check von B, keine Antwort von A · saw „0 von 4 beantwortet“, keine Auswahl, Menstruation ohne Eingabe, Symptomliste ohne Geraetetest · match · device-web-4-reload-B.ax.txt (device-web-4-reload-B.png, scratch only)
  - web 5. Schritt 1 über die Startseite (Blatt) → expected derselbe Satz im Blatt · saw Startseite /training, Eintrag „HRV eintragen“ öffnet das Blatt; es öffnete direkt im HRV-Schritt, weil A's Tageswerte schon gespeichert waren; über „← Tageswerte“ zurück, Schlafqualität auf 3 geändert, als B „Speichern, weiter zu HRV“ → Satz „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“ im Blatt, Antworten bleiben · match · device-web-5-sheet-refusal.ax.txt (device-web-5-sheet-refusal.png, scratch only)
  - web 7 (Gegenprobe, alter Stand 3d5f6ffe in ath-za8o-plan-r1, Profil ath-za8o-alt, frische Athletinnen athletin/athlet nach Anweisung des Leads) → expected kein Satz, Eintrag bei B · saw kein Satz, Speichern ging durch auf HRV-Schritt; nach Neuladen als athlet (lina) zeigt der Morgen-Check „Heute schon erfasst“ mit den Antworten der athletin (2/2/2/2, Ja, mittel, 1 Stück) · match (Fehler reproduziert) · device-web-7-old-state-B-shows-A.png (scratch only; kein Ax-Baum, Werte im Bericht)
  - web 9. Neuer Stand 2f191a3 auf 3115, frischer Tab als B (katharina): Morgen-Check mit vier Antworten, Ja, Tagesmenge mittel, weiter zu HRV, RMSSD 45, Speichern → expected läuft durch wie heute · saw Speichern ohne Satz, HRV-Schritt blieb mit Feld „45“ und Speichern-Taste bereit; danach Startseite: „HRV eintragen“-Link ist weg, Heute-Karte ohne HRV-Hinweis · match · device-web-9-new-B-hrv-saved.png (scratch only, kein Ax-Baum gespeichert)

Pending lanes: none (web only; android and ios not part of this brief)
Blocked tool calls: none. Note: one `orca snapshot` call on the fresh tab returned "page did not finish loading"; `orca wait --load load` resolved it and the snapshot ran (not a refusal by a guard).

Notes for the lead:
  - Step 1 and 3: the app stores A's daily values when it moves from Tageswerte to HRV (the button "Speichern, weiter zu HRV" saves). Visible in the UI, not verified in the database.
  - The old-state run also shows the bug in the data as you counted: the athlet's account received the athletin's entry.
  - Tracker: no change proposed from device. Finding for the lead: step 5 start from the sheet opens at the HRV step once daily values exist for the day (expected behaviour, not a mismatch).
  - Leftovers: none created in the worktree. The dev servers are stopped. Browser tabs closed; profiles ath-za8o-device and ath-za8o-alt deleted. Scratch files are in device/ (ax.txt trees for steps 1 to 5 and 4; screenshots for steps 1 to 9).

## Documentation report — ath-za8o

Did:
- `ARCHITEKTUR.md`, Zeile „Gehört die Seite, von der eine Aktion kommt, noch zum angemeldeten Konto?“ (ath-jmw3) in place erweitert:
  - Frage und Aufrufer: jetzt auch `addCustomSymptom`, `saveTagescheckin` (`wellness/tages-actions`) und `saveHrv` (`hrv/actions`); Vergleich vor Rolle, Schalter (`verfahrenSperre`), Eingabeprüfung und Tabellen; `requireFemalePlayer` gelöscht.
  - Anzeige: `kontoId` in `wellness/daten.ts` und `morgenCheckProps`; `MorgenCheck` als Mantel mit `key={p.kontoId}`; Absage an den vorhandenen Fehlerstellen, Eingaben bleiben, kein Neuladen.
  - Prüfung: `test-konto-der-seite.mjs` (sechs Aktionen, Welt mit allen Tabellen, echter Schalter, Teil D2 als Textprüfung des `key`).
  - Grenzen: der alte Satz „vergleichen noch nicht (ath-za8o)“ ist ersetzt durch die HRV-Grenze, ath-0ntu (übrige Athleten-Seiten, nur gelesen) und ath-w9fe (Datenbank prüft die Besitzerin des eigenen Symptoms nicht).
- `docs/aenderungen.md`: eine neue Zeile für ath-za8o (sichtbar: ja; Migration: nein). In der ath-jmw3-Zeile „(ath-za8o)“ zu „behoben mit ath-za8o, Zeile darunter“ geändert.
- `docs/fehlerarchiv.md`: eine neue Zeile, Muster „Oberfläche mit Sperre verwechselt“, mit der Zählung am alten Stand (3d33d0f, lokale Demodaten): je ein Wellness-Eintrag, ein Zyklustag und eine Blutungsangabe im falschen Konto; B zeigt „Heute schon erfasst“ mit A's Antworten.
- `docs/grosses-update.md`: neuer Abschnitt „ath-za8o“ nach ath-jmw3: nur Code, keine Migration, keine Reihenfolge; Hinweis auf offene Tabs mit alter Signatur (aus dem Quelltext gelesen, nicht gemessen); Prüfpunkt für HG; die Abfrage aus dem Plan (nur Vermutung, ändert nichts); Grenzen. Im ath-jmw3-Abschnitt die Grenze „vergleichen noch nicht (ath-za8o)“ auf den neuen Abschnitt verwiesen.
- `docs/datenschutz/gesundheitsdaten.md` (nicht in meiner Liste, aber vom Plan genannt und durch die Aufgabe falsch geworden): Satz zu ath-za8o berichtigt.

Why:
- Diff und Berichte (backend 1 und 2, frontend, critical, device, Lead): drei Aktionen mit `kontoId` als erstem Argument, `MorgenCheck`-Mantel, Testskript 676 Prüfungen (Zahl aus dem Bericht backend 2, von mir nicht neu gerechnet).
- Gegen den Code bei 2f191a3 geprüft: `git grep` findet `kontoDerSeitePasst` und `ANDERES_KONTO_SATZ` in `hrv/actions.ts:29`, `tages-actions.ts:95` und `zyklus/actions.ts:226`; `requireFemalePlayer` kommt nur noch in einem Kommentar (`zyklus/actions.ts:52`) vor; `acwr/actions`, `profil/actions` und `freunde/actions` sind als Aufrufer in `src` vorhanden. Der Bead ath-w9fe existiert (`bd show`).
- Zahlen der Gegenprobe stammen aus dem Bericht (Zählung des Lead, device 7). Keine Aussage über die echte Datenbank; die Abfrage steht als Vermutung mit dem Satz „ich kann sie nicht prüfen“.

Checks (einzeln, nicht das ganze `check.mjs`): `test-belege` 61 Quellenangaben ok; `test-migrations` 509 Prüfungen grün; `test-zugang-gesperrt` 197 grün; `test-zyklusflaggen` 37 grün; `test-staff-zuordnung` 39 grün; `test-cod-tests` 37 grün; `test-hooks` 103 grün. Ausgewählt per `grep` auf die Namen der geänderten Dokumente in `scripts/test-*.mjs`.

Left for the lead:
- Nichts mit Statuswort. Die Wörter „behoben mit ath-za8o“ (aenderungen, ath-jmw3-Zeile) und der neue Abschnitt in `grosses-update.md` gelten, sobald ath-za8o nach `entwicklung` geht; Gate B und CI schreibe ich nicht hin.
- Nicht aus den Berichten belegt und darum nicht geschrieben: Messwerte zu `next build` (frontend nennt Größen ohne Vorher-Wert).
- Der Lead prüft die Formulierung „A's Tageswerte stehen in A“ in der Fehlerarchiv-Zeile: Sie beruht auf der Zählung des Lead (bei A je ein Eintrag, bei B nach Schritt 5 nichts Neues) und der Beobachtung von device, nicht auf einer eigenen Messung.

Task summary (draft for the user):
Der Morgen-Check schreibt nicht mehr in ein anderes Konto. Ist im selben Browser inzwischen jemand anderes angemeldet, lehnen Tageswerte, HRV und „eigenes Symptom anlegen“ ab und sagen: „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“ Die Antworten bleiben stehen, die Seite lädt nicht neu. Nach dem Neuladen steht ein leerer Morgen-Check für das neue Konto da, kein Rest des alten. Gilt auf `/training/wellness` und im Blatt der Startseite (Athletin, iPhone). Am alten Stand landeten je ein Wellness-Eintrag, ein Zyklustag und eine Blutungsangabe im falschen Konto (lokale Demodaten). Zum Anklicken: als Athletin den Morgen-Check ausfüllen und mit HRV speichern; läuft wie vorher. Keine Migration, nur Code. Offen: Kontowechsel genau zwischen HRV und Nachspeichern der Tageswerte (Satz dann falsch, kein Wert falsch), die übrigen Athleten-Seiten (ath-0ntu), Safari und echtes iPhone nicht geprüft.

Questions raised:
- `docs/datenschutz/gesundheitsdaten.md` ist nicht in den „Owned paths“ der Brief-Liste, aber der Plan nennt sie, und die Brief-Regel erlaubt die Berichtigung unter `docs/**`; ich habe genau einen Satz geändert.
- `docs/befunde.md`: ob ein `B-…`-Eintrag durch ath-za8o erledigt ist, habe ich nicht untersucht (nicht im Plan genannt).
- Die Beobachtung der Backend-Rolle, dass `addCustomSymptom` bei einem Nicht-Text einen Wurf auslöst, den `CycleFields` nicht fängt (ath-qlq), steht nicht in der Dokumentation; sie ist als eigener Befund geführt.

Blocked tool calls: none
