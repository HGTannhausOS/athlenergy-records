# Report — ath-za8o

## Task: ath-za8o
Bead: ath-za8o · Branch: task/ath-za8o-morgen-check-konto
Plan: hg/implementation_plan/ath-za8o.md — Morgen-Check lehnt bei fremdem Konto ab. Review depth: standard.

### Dispatched
- critical 1 (Plan, mit ath-dvy): ctx_7abb30a4977c, claude-opus-5-5 high, 29.12.2026, worktree ath-za8o-plan-r1 → concerns, 5 h, alle eingearbeitet
- backend 1: Abschnitt „Backend“ · dispatch ctx_fdb987040374 · worktree ath-za8o-morgen-check-konto → fertig, 622 Prüfungen, Commit 97f77a1
- frontend 1: Abschnitt „Frontend“ · dispatch ctx_09ddc8ba3e82 · dieselbe Worktree → fertig, Commit d7cad0d
- critical 1 (Diff, d7cad0d): dispatch ctx_509b589ed171 · worktree ath-za8o-r1 → läuft

### Cross-agent adjustments

### Blocked tool calls
- frontend 1: none; `next lint` hat im Repo keine Konfiguration → Audit-Log gelesen (9cf5949f): keine Ablehnung, kein secret_hits
- critical 1 (Plan): none → Audit-Log gelesen (a4574345): keine Ablehnung, kein secret_hits
- backend 1: none → Audit-Log gelesen (158ed260): keine Ablehnung, kein secret_hits

### Review
Plan r1: concerns, 5 h, eingearbeitet (Bericht unten).

### Findings routed
- ath-0ntu (a): übrige Athleten-Seiten; HG 29.12.: in den Sprint, nach ath-za8o.
- ath-w9fe (h): Datenbank prüft die Besitzerin des eigenen Symptoms nicht.

### Autopilot decisions
not under autopilot

### CI

### Documentation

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
