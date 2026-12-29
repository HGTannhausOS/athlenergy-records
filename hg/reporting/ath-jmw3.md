# Report — ath-jmw3

## Task: ath-jmw3
Bead: ath-jmw3 · Branch: task/ath-jmw3-zyklus-falsches-konto
Plan: hg/implementation_plan/ath-jmw3.md — Konto der Seite gegen Sitzung auf der Zyklus-Seite. Review depth: deep.

### Dispatched
- critical 1 (Plan, gemeinsam fuer ath-jmw3, ath-6h2, ath-9t7, ath-l31): ctx_9cd4dd7de7fe, claude-opus-5-5 high, 29.12.2026
- backend 1: Vergleich in lib, drei Aktionen, Protokollhinweis, Tests · dispatch ctx_32177fe6322f, claude-opus-5-5 high, 29.12.2026 · worktree ath-jmw3-zyklus-falsches-konto → fertig, 146 Testskripte grün, tsc rot nur an den drei Bauteilen (wie erwartet)
- frontend 1: kontoId durchreichen, Kontowechsel, leere Antwort, Schalter nicht optimistisch · dispatch ctx_2254762d303c, claude-sonnet-5-5 high, 29.12.2026 · worktree ath-jmw3-zyklus-falsches-konto (ab 774914f) → fertig; tsc, check.mjs (146) und next build grün; next lint nicht eingerichtet
- critical 2 (Diff, Runde 1): Diff bei 87bf26b, dazu ZyklusAktionen (nicht im Plan vorgesehen) · dispatch ctx_9d460ef3c043, claude-opus-5-5 high, 29.12.2026 · worktree ath-jmw3-r1 → concerns, keine Klasse a, drei h im Diff
- frontend 2: Befunde 1 und 2 der Diff-Prüfung · dispatch ctx_07b8da7f9ec2, claude-sonnet-5-5 high, 29.12.2026 · worktree ath-jmw3-zyklus-falsches-konto (ab 87bf26b) → fertig, Commit de24814; tsc, check.mjs (146), next build grün
- critical 3 (Diff, Runde 2): nur die Behebungen, `87bf26b..de24814` · dispatch ctx_2c913b28a868, claude-opus-5-5 high, 29.12.2026 · worktree ath-jmw3-r2 → concerns, keine Klasse a, zwei h
- device 0 (Gegenprobe auf 21c8475, alter Stand, Schritte 1 bis 3): dispatch ctx_3da48f34eb5a, claude-haiku-5-5 low, 29.12.2026 · worktree ath-jmw3-g0, Port 3112 → match, Fehler gezeigt
- device 1 (de24814, zehn Schritte): claude-haiku-5-5 low, 29.12.2026 · worktree ath-jmw3-g1, Port 3111 → match, zwei Punkte nicht gemessen
- device 2 (de24814): misst die Lücken von device 1 (zwei wartende Schalter, Tippen ohne Sitzung, Absage mit echtem Baum) · claude-haiku-5-5 low, 29.12.2026 · worktree ath-jmw3-g1 → match, Lücken geschlossen
- docs 1: ARCHITEKTUR, aenderungen, fehlerarchiv, grosses-update · dispatch ctx_c44835542f7a, claude-sonnet-5-5 medium, 29.12.2026 · worktree ath-jmw3-zyklus-falsches-konto → fertig, Commit dcd4f6e

### Cross-agent adjustments
- device 1 fragte nach den Schritten 1 bis 8 (wie im Auftrag) nach C und der Störung. Lead: `athlet` ist jetzt C, Trigger `zz_ath_jmw3_stoerung` lokal gesetzt. Stand davor aus der Datenbank (Freigaben / Protokoll): A 1/52 (unverändert seit dem Start), B 0/7 (Start 0/1; sechs Einträge aus den gewollten Tipps in den Schritten 6 und 8), C 0/0.
- Lead, device 1: Reihenfolge der Planschritte geändert (weniger Anmeldungen) und drei Schritte ergänzt: VBG an/aus, zwei Schalter schnell nacheinander, Protokollhinweis. Dafür setzt der Lead auf Anfrage lokal einen Trigger, der A's Protokolleintrag scheitern lässt, und nimmt ihn danach zurück.
- Lead, Gerätetest: A's Sitzung endet über `POST /auth/signout` per `fetch` aus Tab 2 statt durch Löschen der Cookies von Hand. Dieselbe Wirkung (Sitzung weg, Tab 1 bekommt kein Signal, so in ath-e3y gemessen), und niemand fasst Cookies an. Startdaten nur lokal: A demo_alina.krause81, B demo_anna.frei74, C demo_romy.bauer73; deren alte Freigaben (je 3 bei A und C) und C's Angabe sind dafür ersetzt.
- frontend 1: Meldung der drei Bauteile fest am unteren Rand statt je Karte (Abweichung von „Aussehen sonst unverändert“). Frage an HG im Dialog, Optionen „Unten fest (Recommended)“, „Zeile oben auf der Seite“, „In der Karte, wie bisher“. HG 29.12.2026: „Unten fest (Recommended)“. Weitergabe: device prüft das Aussehen, docs nennt es in aenderungen.md.

### Blocked tool calls
- backend 1: keine → Audit-Log und Sitzungsprotokoll (198bc085) gelesen: keine Ablehnung, kein secret_hits; vier Aufrufe endeten mit Exitcode ungleich 0 (tsc, Testläufe, ein eigenes Ersetzungsskript)
- critical 1 (Plan): none → Audit-Log der Sitzungen im Planprüfungs-Worktree (722b9edb, e3c10626) gelesen: keine Ablehnung, kein secret_hits
- Lead: `commit-auf-main` lehnte auch den Commit dieses Berichts einmal ab (Shell stand im Records-Repo, das normal auf seinem `main` liegt) → Wiederholung aus dem App-Repo mit `git -C` lehnte die Auto-Modus-Prüfung ab; HG gefragt, HG 29.12.2026: „erlaube commit“ → 626dce8
- docs 1: none → Audit-Log gelesen (c124477e): keine Ablehnung, kein secret_hits
- device 2: keine Sperre (37109a3e), device 1 (72e2e2b7) ebenso im Audit-Log geprüft, kein secret_hits
- device 1: keine Sperre; verwarf einige veraltete Elementbezüge und wiederholte den Tipp
- device 0: Anmeldehelfer verweigerte (Seite stand mit alter Sitzung nicht auf /login) → eigenes Browserprofil `ath-jmw3-device-0`; keine Sperre umgangen
- critical 3: none → ebenso (0b4e78d0): keine Ablehnung
- critical 2: none → Audit-Log und Sitzungsprotokoll (53302124) gelesen: keine Ablehnung
- frontend 2: none → ebenso (99b2db25): keine Ablehnung, zwei eigene Edits ohne Treffer
- Lead: Hook `commit-auf-main` lehnte den Commit von de24814 einmal ab. Er liest den Branch des Shell-Ordners (Records-Repo, dort `main`), nicht den des Ziels `git -C <Worktree>` → aus dem App-Repo wiederholt, Commit steht auf dem Task-Branch
- frontend 1: keine → Audit-Log und Sitzungsprotokoll (8c506ef6) gelesen: keine Ablehnung, kein secret_hits
- Lead: Bash, Anfang von `scripts/lokal-aufsetzen.mjs` gelesen → die Ausgabe enthielt eine Zugangsangabe (Muster #8, Demo-Passwort Betreuer, lokale Testdaten) → nicht wiederholt, nicht verwendet

### Review
**Runde 1, Diff bei 87bf26b: concerns** (keine Klasse a, drei h im Diff; Baum danach unberührt). Voller Wortlaut unten bei den Specialist reports.
1. `CycleAccessManager`: Wartezustand gilt nur für einen Knopf → frontend 2 behebt es.
2. `ZyklusAktionen`: Der Hinweis auf den fehlenden Protokolleintrag kann verdrängt werden → frontend 2 behebt es.
3. Ist das neue Konto kein Zyklus-Konto (Trainer, Spieler), leitet die Seite um, und der Satz geht verloren; Daten bleiben unberührt → nicht gebaut (Entscheidung Lead: ein Satz über eine Umleitung hinweg ist mehr als diese Aufgabe). Als Grenze benannt, Befund-Bead unten.

**Runde 2, `87bf26b..de24814`: concerns** (keine Klasse a, nichts blockiert; Baum danach unberührt). Beide Behebungen, der Konto-Filter und die Absage über das Neuladen halten. Zwei h-Befunde (Absage wird von einem späteren Hinweis verdrängt; A → B → A gibt einen Schalter zu früh frei): nicht gebaut, als Grenze benannt, ath-botz. Weitere benannte Grenze: Ein Hinweis, der erst nach dem Kontowechsel eintrifft, wird nicht gezeigt.

### Device check
**Gegenprobe (device 0) auf 21c8475, alter Stand: Fehler nachgestellt.** A's Seite offen, Sitzung B, ein Tipp auf „Insights“: Schalter geht an, keine Meldung. Der Lead hat davor und danach in der lokalen Datenbank gelesen (Freigaben / Protokolleinträge): A 1/52 → 1/52, B 0/0 → **1/1**, C 0/0 → 0/0. Die Freigabe ist im Namen von B entstanden.

**device 1 auf de24814: match, alle zehn Schritte.** Datenbank nach den Schritten 1 bis 8 (Freigaben / Protokoll): A 1/52 (unverändert), B 0/7 (nur die gewollten Tipps), C 0/0. Nach den Schritten 9 und 10: A 4/52 (drei Freigaben mit absichtlich gescheitertem Protokoll), C 0/0, weiter ohne Angabe. Trigger danach entfernt (0 Reste). Nicht gemessen und darum an device 2: der Schalter beim Tippen ohne Sitzung (Schritt 5), zwei zugleich wartende Schalter (Schritt 8), ein echter Baum zu Schritt 3.

**device 2 auf de24814: match, Lücken geschlossen** (Aufzeichnung alle 20 ms, `evidence/ath-jmw3/device-web-m1..m3.txt`):
- M1, zwei Schalter zugleich: beide warten (28 ms), der erste wird frei, während der zweite weiter wartet (487 ms), beide an (728 ms).
- M2, Tippen ohne Sitzung: Der Schalter steht in keinem Eintrag auf „an“; „Ergebnis unbekannt. Bitte prüfen.“, danach die Anmeldeseite.
- M3, Absage: Der getippte Schalter steht in keinem Eintrag auf „an“; der Satz erscheint nach 411 ms und bleibt, ab 1496 ms stehen B's Schalter da, alle aus.
- Datenbank danach (Freigaben / Protokoll): A 1/54, B 0/11. A's zwei neue Einträge (17:48:20 entzogen, 17:48:34 freigegeben) sind zwei Tipps mit A's eigener Sitzung vor M2. Der Arbeiter hielt den Schalter für aus und deutet den ersten Tipp darum als wirkungslos; Rohausgaben und Protokoll zeigen, dass beide Tipps wirkten. Während M2 und M3 kam nichts hinzu.

Belege: Bäume und Aufzeichnungen in `hg/reporting/evidence/ath-jmw3/` (keine Bilder). Die Bäume zu den Schritten 3, 6, 7, 8 und 9 von device 1 sind aus Einzelabfragen zusammengestellt, wie in jeder Datei vermerkt; für Schritt 3 gilt der vollständige Baum `device-web-m3.ax.txt`.
Abnahme: Punkt 1 bis 5 erfüllt; Punkt 2 mit der Grenze ath-0pxn (neues Konto ohne Zyklus-Seite).

### Findings routed
Alle Klasse h, zurückgestellt im Ledger; kein Vorschlag, sie vorzuziehen.
- ath-0pxn: Satz „anderes Konto“ geht verloren, wenn das neue Konto keine Zyklus-Seite hat (critical 2, Befund 3)
- ath-0t5k: `CycleAccessManager` hängt Knöpfe bei jedem Zeichnen neu ein, Fokus geht verloren (frontend 1; Datei liegt bei ath-kks)
- ath-rf65: Zyklus-Aktionen zeigen rohe Datenbankmeldungen (backend 1)
- ath-0qtq: veraltete Zeilennummern in einem Kommentar von `angriffe.mjs` (backend 1)
- ath-botz: Randfälle der Meldungen auf der Zyklus-Seite, doppelte Hülle von `FesteMeldung` (critical 3, frontend 2)
- Notiz an ath-qlq: Die Regel „leere Antwort = unbekannt“ steht jetzt auch in `ZyklusAktionen.tsx`.

**Gate B, HG 29.12.2026 (Dialog):**
- ath-za8o (Optionen: als Nächstes vor ath-qlq / nach ath-qlq / zurückstellen): „Als Nächstes, vor ath-qlq (Recommended)“.
- Hook `commit-auf-main` prüft den Shell-Ordner statt das Ziel-Repo (festhalten / nicht festhalten): „Als Befund festhalten (Recommended)“.
- Gate B (freigeben / noch nicht): „Freigeben (Recommended)“, in Kenntnis, dass es keinen grünen GitHub-Lauf gibt.
- Eingefaltet: ath-94j Teil 1 (Protokollfehler wird gemeldet), belegt durch `test-zyklus-zuruecknehmen-vorher.mjs`, `test-zuruecknehmen.mjs` und device 1 Schritt 9. Teil 2 bleibt offen.
- Merge nach `entwicklung`: 3d33d0f, inhaltlich gleich dcd4f6e.

### Autopilot decisions
not under autopilot

### CI
GitHub-Läufe gesperrt (ath-ruq); Ersatz laut Gate A, vom Lead lokal gelaufen auf **de24814**, 29.12.2026:
- `node scripts/check.mjs -q` → `GRUEN – tsc und 146 Testskripte (1023.3 s)`, Exit 0
- `npx next build` (über `scripts/stack-env.sh`) → kompiliert, 72/72 Seiten, Exit 0; Warnungen beim Kompilieren, `/training/zyklus` 4.84 kB / 103 kB
- `scripts/sicherheit/zuruecknehmen.mjs` (echte `/expired`-Aktionen am lokalen Stack) → OK, 226 Prüfungen
- `scripts/sicherheit/angriffe.mjs` → OK, 1185 Proben
Endstand **dcd4f6e** (Doku-Commit, `git ls-remote` nennt ihn): `node scripts/check.mjs -q` → `GRUEN – tsc und 146 Testskripte (299.2 s)`. `next build` und die Proben gelten von de24814 weiter: `git diff --name-only de24814..dcd4f6e` nennt nur `ARCHITEKTUR.md` und vier Dateien unter `docs/`. GitHub-Lauf 52573012711 dazu: `failure`, https://github.com/HGTannhausOS/athlenergy/actions/runs/52573012711.
GitHub: Zweig gepusht, `git ls-remote` nennt de24814. Lauf 52568254465 für diesen Commit: `failure`, beide Jobs **nicht gestartet** (Abrechnung/Limit des Kontos), https://github.com/HGTannhausOS/athlenergy/actions/runs/52568254465. Kein grüner GitHub-Lauf für diese Aufgabe. Nicht ersetzt: Migrationen von null auf frischer Datenbank (die Aufgabe hat keine Migration).

### Documentation
Commit **dcd4f6e**: `ARCHITEKTUR.md` (neue Zeile „Gehört die Seite … zum angemeldeten Konto?“, Zeile zum Zurücknehmen berichtigt, `ZyklusAktionen` als Halter der Meldung), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code, keine Migration) und `docs/datenschutz/gesundheitsdaten.md` (Aussage war überholt). Der Lead hat eine Angabe berichtigt: `addCustomSymptom` wird von der Wellness-Seite gerufen. Das Gegenmittel im Fehlerarchiv bleibt so stehen.

### Specialist reports

### critical 1 (Plan)

# critical, Planprüfung Runde 1: ath-jmw3, ath-6h2, ath-9t7, ath-l31

Grundlage: die vier Pläne in `athlenergy-records/hg/implementation_plan/`, nicht committet, so gelesen, wie sie dastehen. Code: dieser Worktree, `entwicklung` bei 21c8475. Es gibt noch keinen Diff, also auch keine Mutation. Wo ein Befund an der Steuerung hängt, steht die Mutation beschrieben, die rot werden muss.

Klassen: Befunde an einem Plan liegen im Diff der Aufgabe und werden dort behoben, gleich welche Klasse. „a (nach Umsetzung erreichbar)“ heißt: Der Plan, so gebaut, liefert einen erreichbaren Fehler aus (Form wie im Bericht ath-e3y).

---

## Critical review — ath-jmw3
Reviewing: plan at 21c8475, depth deep, round 1
Verdict: concerns
Findings:
  - `src/components/cycle/CycleAccessManager.tsx:38-56` mit `src/components/useActionResult.ts:122`, `src/lib/supabase/middleware.ts:107-111`. Problem: Der Plan lässt `CycleAccessManager` auf `useActionResult` umstellen (Plan Z. 28), nennt aber die leere Antwort nicht. Endet die Sitzung bei offener Seite, leitet die Middleware den Aufruf der Aktion auf `/login`, Next löst mit `undefined` auf, und der Hook macht daraus `{ ok: true, message: "" }`. Der optimistische Schalter bleibt dann auf „freigegeben“ bzw. „entzogen“ stehen: keine Meldung, kein Neuladen, nichts gespeichert. Heute ist es kaum besser, `res.ok` auf `undefined` wirft, und der Schalter bleibt ebenfalls im optimistischen Stand. Der Plan schließt diesen Fall also nicht. `CycleSettings` (`:33-35`) wirft heute an derselben Stelle. · Trigger: Token läuft ab oder Abmelden auf einem anderen Weg als dem Knopf, dann im alten Tab einen Schalter antippen. · Fix: In allen drei Bauteilen bestätigt nur `ok` **mit Text**, sonst „Ergebnis unbekannt“ und `router.refresh()`, wie `FreigabenZuruecknehmen.tsx:259-266`. Ob das hier geschieht oder in ath-qlq, entscheidet der Plan ausdrücklich. ath-qlq führt `CycleAccessManager` und `CycleSettings` heute nicht unter `Files:` (nur `CycleVbgConsent`). Mein Vorschlag: hier, weil der Schalter ohnehin neu gebaut wird. · Owner: frontend · Class: a, eine Spielerin sieht eine Einwilligung nach Art. 9 als erteilt oder entzogen, die nicht gespeichert ist; heute erreichbar, Familie „Leerwert als Messwert“ (`docs/fehlerarchiv.md:294`) · In diff: yes (Plan)
  - `src/components/training/CycleSettings.tsx:19,42-51` mit `src/app/training/zyklus/page.tsx:128-160`. Problem: Der Plan setzt nach dem Wechsel „Schalter, Plakette und Auswahl“ neu (Z. 26). `open` ist aber eigener Zustand (`useState(!answered)`) und wird nicht genannt. Hat A die Angabe gemacht und B nicht, steht nach der Absage und `router.refresh()` die zugeklappte Karte für B da, und sie zeigt „Kontrazeptiva: Nein“ (`initialUse` ist `null`, Z. 48-50). Das ist ein Wert, den B nie angegeben hat. Weil B nicht eingerichtet ist, verschwinden zugleich `CycleAccessManager` und `CycleVbgConsent` (`page.tsx:133-160`) und mit ihnen der Satz „anderes Konto“. Das verletzt Abnahme 2. Die Startdaten des device-Durchgangs („beide mit Verhütungsangabe“) treffen den Fall nicht. · Trigger: A eingerichtet, B nicht; Wechsel; A tippt. · Fix: `open` mit `kontoId` neu beginnen, und die Absage-Meldung über der Bedingung `onboarded` halten (oder in `CycleSettings`). Device-Startdaten: B ohne Verhütungsangabe als eigener Schritt. · Owner: frontend · Class: a (nach Umsetzung erreichbar), ein Leerwert erscheint als Angabe zur Verhütung, und der Satz geht verloren · In diff: yes (Plan)
  - Plan, Device check, Schritte 2-4. Problem: „Zweiter Tab: abmelden, als B anmelden“ kann den Fehler im Browser nicht zeigen. Das Abmelden über den Knopf setzt den Merker (`src/components/entwuerfe/speicher.ts:195-204`), und der Wächter lädt Tab 1 sofort neu (`src/components/entwuerfe/Waechter.tsx:58-63`, `speicher.ts:237-242`). Tab 1 steht dann auf `/login`, und Schritt 3 („ohne Neuladen“) findet nie den alten Stand. So steht es auch im Bericht ath-e3y (`reporting/ath-e3y.md:518,532`) und in ath-qlq. Die Browserprüfung, im Plan die einzige Kontrolle für „Next schickt die Cookies der neuen Sitzung mit“ und für die Oberfläche, kann so nicht rot werden (Satz 4). · Trigger: der Ablauf, wie er geschrieben ist. · Fix: Die Sitzung von A ohne den Knopf beenden, etwa die Cookies der Origin im Browserkontext löschen (nur Namen, nie Werte) oder das Token ablaufen lassen. Dann B in Tab 2 anmelden. Gegenprobe: derselbe Schritt auf dem Stand vor dem Fix (`entwicklung`) muss den Fehler zeigen. · Owner: lead (Plan), device · Class: h, Kontrolle ohne Zähne, kein Produktfehler · In diff: yes (Plan)
  - `src/app/training/zyklus/actions.ts:24-28` mit `src/lib/auth.ts:21-82`. Problem: Der Plan verlangt den Vergleich „vor jedem weiteren Lesen und Schreiben, auch vor der Prüfung auf Geschlecht und Rolle“ (Z. 31), sagt aber nicht, woher die Kennung der Sitzung kommt. `requireFemalePlayer` → `requireUser` liest zuerst das Profil und leitet um (gesperrt → `/expired`, Passwort, Einwilligung, Nickname). Wörtlich genommen müsste der Vergleich davor stehen, also mit eigenem `getClaims`/`getUser`, einer zweiten Sitzungsquelle. Der Test ersetzt `requireUser` ganz (`scripts/test-zuruecknehmen.mjs:131`). Das Profillesen ist für „null Zugriffe bei Absage“ also unsichtbar, die Zusage prüft nichts. · Fix: festlegen, dass `me = await requireUser()` bleibt. Die Umleitungen schreiben nichts und führen ein gesperrtes B richtig auf `/expired`. Gleich danach `kontoId` gegen `me.id` vergleichen, vor Rolle, Geschlecht und jeder Zyklustabelle, und „vor jedem weiteren Lesen“ entsprechend umformulieren. · Owner: backend · Class: h, Unschärfe im Plan, kein Weg zu fremden Daten (die Schreibwege der Seite laufen unter der Zeilenregel `player_id = auth.uid()`) · In diff: yes (Plan)
  - `scripts/test-zuruecknehmen.mjs:680-682,741-770,777` und `scripts/test-zugang-gesperrt.mjs:461-470`. Problem: Die Gegenproben G17 bis G23 ersetzen die Zeile `if (geladenFuer !== playerId) return { ok: false, message: ANDERES_KONTO };` wörtlich in `expired/actions.ts`. Wandert der Vergleich nach `lib/`, wird „Stelle genau einmal im Text“ rot. Das fällt auf, aber der Plan nennt nur „neue Signatur“ (Z. 34). Beim Umschreiben geht leicht die Zusage je Aufrufer verloren: Ein Test der Regel in `lib/` beweist nicht, dass jede der fünf Aktionen sie ruft (conventions C). Die Schleifenprüfung erfasst Kern, Lader, Aktionen und deren Importeure, nicht aber die Module, die sie **importieren**. Ein neues `lib/`-Modul, das `expired/actions.ts` lädt, steht außerhalb. · Fix: Gegenproben je Aufrufstelle (2 in `expired`, 3 in `zyklus`): „Regel nicht gerufen“ und „nach dem ersten Schreiben gerufen“. Dazu Gegenproben in der Regel selbst (locker, fehlender Wert passt, verkehrt). Die Liste in `test-zugang-gesperrt.mjs` um das neue Modul erweitern, mit einer kaputten Fassung. · Owner: backend · Class: h, Stärke der Kontrolle · In diff: yes (Plan)
  - `src/components/cycle/CycleAccessManager.tsx:38-44` gegen `.claude/skills/design-system/SKILL.md:131`. Problem: „Nicht optimistisch: alles, was eine Ampel, Freigabe oder Akte ändert.“ Der Plan behält den optimistischen Schalter (Z. 28: „nicht im optimistischen Stand … lassen“). Nach einer Absage wegen eines anderen Kontos kippt der Schalter kurz und springt zurück, das widerspricht „eine Absage kippt keinen Schalter“ (Look-at). · Fix: Wie `FreigabenZuruecknehmen` nicht optimistisch, Wartezustand am Knopf. Das ist sichtbar, also vorher ansagen (Gate A). · Owner: frontend · Class: h, Regel der Autorität in einer Datei, die der Plan ohnehin baut · In diff: yes (Plan)
Class closed: n/a
Evidence:
  - Context geprüft: Vorbild `expired/actions.ts:50,91-109` wahr. `fehlerarchiv.md:295` wahr. `CycleAccessManager` `useState(initial)` (`:27-29`) wahr. `CycleVbgConsent` über `useFolgtProp` (`:17`, `useFolgtProp.ts:24-33`) wahr, bei gleichem Wert ändert sich nichts, und das ist richtig. `CycleSettings` `use`/`type` (`:20-21`) wahr, **`open` (`:19`) fehlt**. `saveCycleSettings` gleicher Fehler (`actions.ts:108-137`) wahr. `addCustomSymptom` wird nur aus `CycleFields.tsx:13` gerufen, gezeigt in `MorgenCheck.tsx:284`; `saveTagescheckin` in `MorgenCheck.tsx:24`, wahr (den Fehler in `tages-actions` habe ich nicht gelesen). Die beiden Testskripte rufen die alte Signatur: wahr. ath-94j Teil 1/2: wahr (`bd show ath-94j`).
  - Alle exportierten Aktionen der Datei: `setCycleAccess`, `saveCycleSettings`, `setVbgExportConsent`, `addCustomSymptom` (`actions.ts:39,108,142,175`). Andere Aufrufer gibt es keine (grep). Weitere Client-Zustände auf der Seite: `CycleInsight`, `CycleInsightsCard` und `CycleWellnessMatrix` rufen keine Aktion. Neu ist nur `open` (Befund 2).
  - Leere Antwort: `useActionResult.ts:122`; Weg über die Middleware `middleware.ts:107-111`; derselbe Hergang ist bei ath-e3y gemessen (`fehlerarchiv.md:294`).
  - Folge eines falschen `saveCycleSettings` für B: `getStaffCycleFlag` gibt bei hormoneller Verhütung `null` zurück (`cycleFlagsServer.ts:90-94`). Eine falsche Angabe bei B nimmt den Betreuern deren Ampel weg.
  - Keine Mutation: Es gibt noch keinen Code.
Not checked: `tages-actions.ts` (Wellness), Safari am iPhone (ob ein Tab im Hintergrund das `storage`-Ereignis bekommt, ist nicht gemessen; das ist der realistische Weg zum Fehler).
Blocked tool calls: none

Gate A, Empfehlung:
- **`saveCycleSettings` mitnehmen.** Dieselbe Datei und dieselbe Seite. Ließe man ihn weg, wäre die Datei halb umgestellt, und eine falsche Verhütungsangabe bei B schaltet deren Ampel für die Betreuer ab (s. o.).
- **Wellness als eigener Befund**, Klasse a: Auf einem geteilten Gerät schreibt `saveTagescheckin` die Wellness- und Zyklus-Werte von A in das Konto von B (Art. 9, falsche Werte bei B und ihren Betreuern). Bauteile und Zustand sind andere, darum nicht hier. Zur Prüfung des Befunds gehört derselbe device-Weg ohne den Abmelde-Knopf.

---

## Critical review — ath-6h2
Reviewing: plan at 21c8475, depth standard, round 1
Verdict: concerns
Findings:
  - Plan, Controls „Middleware und Route zusammen“ und Device-Schritt 3. Problem: Lokal gewinnt die Löschung der Route, wenn sie denselben Namen trifft, `Path=/` setzt und keine `Domain`. Das ist aus dem Quelltext belegt (Evidence). Die einzige genannte Kontrolle kann diesen Fall aber nicht herstellen. Im Ausfall-Aufbau („unerreichbare Adresse des Anmeldedienstes“) scheitert auch das Erneuern in der Middleware (`getClaims` braucht den Dienst). Sie setzt dann kein Cookie (`middleware.ts:75,86`), und Schritt 3 wird grün, gleich wie die Route löscht. Auf Vercel laufen Middleware und Funktion getrennt; in welcher Reihenfolge die `Set-Cookie`-Kopfzeilen zusammenkommen, lässt sich nicht aus dem Quelltext sagen. · Trigger: Middleware erneuert erfolgreich, `signOut()` scheitert danach. · Fix: Ehrlich unter „Offen“: Zusammenspiel nicht im Browser gemessen, Vercel ungeprüft. Im Routentest `cookies()` mit Namen speisen, die erst die Middleware gesetzt hat (mehr Teile als im Original), und verlangen, dass die Route ihre Namen aus `cookies().getAll()` nimmt. Wenn HG es will, einen device-Aufbau mit einem lokalen Vermittler, der `/token` durchlässt und `/logout` mit 503 beantwortet. · Owner: lead (Plan), frontend · Class: h, Kontrolle ohne Zähne für eine Schicht · In diff: yes (Plan)
  - Plan Z. 26 („Cookies …, die die Anfrage mitbringt“). Problem: `signOut()` läuft durch `_useSession` (`node_modules/@supabase/auth-js/dist/main/GoTrueClient.js:3290`). Dabei kann der Client der Route selbst erneuern und mit neuer Teilzahl schreiben (`@supabase/ssr` `utils/chunker.js:4,60`: unzerteilt ↔ `.0/.1`), bevor `admin.signOut` scheitert. Diese Namen bringt die Anfrage nicht mit. Next legt sie als Rückfall in die Antwort, und überschrieben werden nur gleichnamige (`next/dist/server/web/spec-extension/adapters/request-cookies.js:78-87`). Löscht die Route nur, was hereinkam, bleibt eine vollständige Sitzung auf dem Gerät, und die Antwort lautet `nurGeraet: true`. Das verletzt „nie ok: true, solange ein Anmelde-Cookie bleibt“. · Trigger: Middleware läuft in ihre Frist von 3 s, die Route erneuert erfolgreich, dann scheitert das Abmelden oder läuft in die Frist. Das ist ein enger Fall. · Fix: Die zu löschenden Namen erst beim Bauen der Antwort aus `cookies().getAll()` nehmen (Anfrage, Middleware und eigene Schreibvorgänge): jeder Name `<storageKey>` und `<storageKey>.<n>`. Ein Test mit einer kaputten Fassung „Namen nur aus dem Kopf der Anfrage“. · Owner: frontend · Class: h, eng, aber genau die falsche Aussage, gegen die die Aufgabe steht; darum in den Plan · In diff: yes (Plan)
  - `src/app/auth/signout/route.ts`, Plan „Backend: not needed“. Problem: Die prüfbare Regel (Name aus derselben Quelle wie `@supabase/ssr`, Teile, Attribute, Frist) kann nicht aus `route.ts` exportiert werden. `scripts/test-middleware-abmelden.mjs:177` und `scripts/test-entwurf-ablauf.mjs:782` verlangen „exportiert nur POST“, und `next build` prüft die Exporte einer Route. Nach `neue-regel` gehört die Regel nach `lib/`. Liegt sie neben der Cookie-Behandlung (`src/lib/supabase/**`), ist sie storage-Gebiet, sonst backend. Der Plan nennt weder Modul noch Rolle. Falle am Rand: `scripts/test-zugang-gesperrt.mjs:445-448` prüft `route.ts` mit `/\.from\(/`, ein `Array.from(` in der Route macht den Test rot. · Fix: Modul und Rolle festlegen, `ARCHITEKTUR.md`-Zeile, Test daran. · Owner: lead (Plan) · Class: h, Form des Plans · In diff: yes (Plan)
  - `src/app/login/page.tsx:1`. Problem: Die Seite ist `"use client"` und hat keine Abfrage (`budget.json:319-323`). Der Plan verlangt „Server rendert ihn“, sagt aber nicht wie. Mit `useSearchParams` fiele die statische Seite ohne Suspense-Grenze auf das Zeichnen im Client zurück, und ohne JavaScript fehlt der Hinweis. Öffnet jemand `/login?abgemeldet=geraet` von Hand oder aus dem Verlauf, ist der Satz „Der Anmeldedienst war nicht erreichbar“ falsch (Look-at). · Fix: die Eigenschaft `searchParams` der Seite lesen, die Seite wird dadurch dynamisch, oder Server-Seite mit Client-Formular. Wortlaut, der in jedem Fall stimmt, z. B. „Auf diesem Gerät bist du abgemeldet. Ob die Abmeldung auch beim Anmeldedienst ankam, ist nicht bestätigt: Auf anderen Geräten kannst du noch angemeldet sein.“ (Gate A, HG entscheidet den Wortlaut). · Owner: frontend · Class: h, device-Schritt 4 fängt die erste Hälfte, die zweite ist Wortlaut · In diff: yes (Plan)
  - Plan, Device check Start data. Problem (Falle für den Aufbau, den frontend beschreiben soll): Der Name des Cookies hängt am ersten Teil des Hostnamens der Supabase-URL (`node_modules/@supabase/supabase-js/dist/index.cjs:1242`: `sb-${hostname.split(".")[0]}-auth-token`). Eine „unerreichbare Adresse“ mit anderem Host (`localhost` statt `127.0.0.1`) ändert den Namen. Die Route sucht dann einen anderen Namen, und die Messung zeigt nichts. Dieselbe URL trägt auch die Datenbank: Nach dem Neustart lädt keine Seite mehr, die Seite muss vorher offen sein. · Fix: `127.0.0.1` mit geschlossenem Port; im Bericht nennen. · Owner: frontend, device · Class: h · In diff: yes (Plan)
Class closed: n/a
Evidence:
  - Kann die Löschung der Route gegen das Cookie der Middleware gewinnen (lokal, Next 14.2.35)? **Ja**, unter drei Bedingungen: gleicher Name, `Path=/` (`@supabase/ssr` `utils/constants.js:4-11`), keine `Domain`. Die Kette:
    - Die Middleware gibt ihre `Set-Cookie` in `resHeaders` (`next/dist/server/lib/router-utils/resolve-routes.js:384-405`).
    - `router-server.js:234-236,258-259` setzt sie mit `setHeader` vor dem Rendern.
    - Die Antwort der Route wird danach mit `appendHeader` **angehängt** (`next/dist/server/send-response.js:21-35`).
    - Die spätere Zeile gewinnt im Browser.
    - Die Route sieht die Namen der Middleware in `cookies()`: Kopf-Override `resolve-routes.js:353-378` und `mergeMiddlewareCookies` `request-async-storage-wrapper.js:32-45,88-95`.
  - Kann `signOut()` nach der Frist noch Cookies schreiben? **In die Antwort nicht.** `appendMutableCookies` läuft einmal, direkt nach dem Ende des Handlers (`next/dist/server/future/route-modules/app-route/module.js:281-294`), und innerhalb der Antwort gewinnen die Cookies der Route je Namen (`request-cookies.js:78-87`). Spätere Schreibvorgänge landen in einem Speicher, den niemand mehr liest. Bleibt zu tun: das späte Promise fangen (`.catch`). Vor der Frist kann der eigene Client schreiben (Befund 2).
  - Context geprüft: Route heute JSON 502 bzw. 303 ohne Hinweis, Formularweg ungefangen (`route.ts:35-48`), wahr. auth-js 401/403/404 entfernen, Netz/5xx nicht (`GoTrueClient.js:3298-3312`), wahr, und ein Sitzungsfehler aus `_useSession` liefert ebenfalls `error` ohne Entfernen (`:3293-3295`). Teile `<name>.<i>` (`chunker.js:60`) wahr. Middleware-Frist 3 s (`middleware.ts:13`) und `/login` ohne Cookie ohne Umleitung (`:107-111`) wahr. `ABMELDEN_FRIST_MS` 30 s (`ablauf.ts:74`) wahr. Tests mit 502: `test-entwurf-ablauf.mjs:789,792,812`, `test-entwurf-verdrahtung.mjs:268,503`, wahr.
Not checked: Vercel (Reihenfolge der Kopfzeilen, `maxDuration`), Safari, ob `next build` den Export aus einer Route wirklich verweigert (aus der Erinnerung, nicht gemessen; der Test `:177` verweigert ihn sicher).
Blocked tool calls: none

---

## Critical review — ath-9t7
Reviewing: plan at 21c8475, depth standard, round 1
Verdict: pass
Findings:
  - Plan, Context Z. 10. Problem: „Kein `grant`/`revoke` auf diese Funktion in den Migrationen gefunden“ stimmt nur halb. `0155_anon_ohne_rechte.sql:417-419` nimmt PUBLIC alle Rechte an Routinen, und `:396-405` gibt jeder Rolle, die EXECUTE über PUBLIC hatte, das Recht ausdrücklich zurück. Außerdem rufen die Zeilenregeln die Funktion unter der Rolle des Fragenden auf (`0086_cycle_access.sql:70,84,88`). Ohne EXECUTE für `authenticated` scheiterte heute schon jedes Lesen von `cycle_checkins`. Die Folgerung (vorher messen, Abfrage im Fahrplan) bleibt richtig. · Fix: Satz richtigstellen. · Owner: lead · Class: h, Wortlaut · In diff: yes (Plan)
  - Plan Z. 10/57 („misst backend am lokalen Stack“). Problem: Zu den Prüfungen von backend gehört der Stack nicht (Team map). · Fix: storage misst es, oder der Satz entfällt mit Begründung. Die device-Schritte 1 bis 3 würden rot, wenn das Recht fehlte (dann überall „nicht lesbar“). · Owner: lead · Class: h · In diff: yes (Plan)
  - `src/lib/cycleFlagsServer.ts:140-166`, Plan Backend. Problem: Regel und Tage kommen aus zwei Anfragen, also aus zwei Transaktionen. Der Plan sagt nicht, was gilt, wenn die Regel `false` sagt und Zeilen da sind (Freigabe dazwischen erteilt oder entzogen). · Fix: Regel `false` → Zeilen verwerfen, nie anzeigen. Dazu eine kaputte Fassung im neuen Test. Device: einen Schritt als **trainer** unter `/admin/akte` ergänzen, weil der Trainer über einen anderen Zweig zuständig ist (`profiles.team_id`, `0141_zyklus_zustaendig.sql:46`). · Owner: backend, lead · Class: h · In diff: yes (Plan)
Class closed: n/a
Evidence:
  - Ist `cycle_can_see` über rpc für jede Rolle stimmig, die die Akte öffnet? **Ja.**
    - Die Funktion ist `security definer` mit `auth.uid()` (`0141:51-69`) und genau die Regel der Zeilenregeln (`0086:70,84,88`; `0130`).
    - physio (`requirePhysio`) und athletic_trainer: zuständig über `staff_teams` (`0141:44-45`).
    - trainer: zuständig über `profiles.team_id` (`:46`).
    - admin (`requireManager` lässt ihn auf `/admin/akte`): nie zuständig (`:42`), also `false` wie die Zeilenregel; ohne Verhütungszeile → `null` → keine Karte, wie heute.
    - Bedingung: der Nutzer-Client der Seite. Mit dem Dienstzugang wäre `auth.uid()` null und immer `false`; der Plan verbietet ihn.
  - Ist die sichtbare Folge vollständig? Ja, für die Fälle der Tabelle. Neu sind nur „nur Verhütung → nicht freigegeben“ (die Aufgabe) und „Detail, leer, ohne Verhütung → Karte mit ‚Keine Einträge‘“ (Plan Z. 13). Verhütung freigegeben ohne Zeile in `cycle_settings` und ohne Detail ergibt `null`, die Karte fehlt wie heute; der Satz verrät nichts.
  - Context geprüft: `error` nirgends gelesen, nacheinander (`cycleFlagsServer.ts:140-166`), wahr. Aufrufer nur die beiden Akten (grep), wahr. `test-briefing-load.mjs:68` ersetzt nur `getStaffCycleFlag`, wahr. Plakette fest (`CycleDetailCard.tsx:17`), wahr.
  - `node scripts/check.mjs ladezeit` → „GRUEN – tsc und 1 Testskripte (13.7 s)“. `zaehle.mjs` ist eine Bibliothek ohne Ausgabe (`test-ladezeit.mjs:20` ruft sie). Die erwarteten +1 Abfrage, 0 Runden sind im Plan als geschätzt markiert.
Not checked: Stack, echte Datenbank.
Blocked tool calls: none

---

## Critical review — ath-l31
Reviewing: plan at 21c8475, depth deep, round 1
Verdict: concerns
Findings:
  - `src/components/cycle/FreigabenZuruecknehmen.tsx:87-110,174-207,322-328`, Plan Z. 24. Problem: „teilen, nicht kopieren, wie, entscheidet frontend“ überlässt die riskanteste Entscheidung dem Bau, ohne Kontrolle. Machbar ist das Teilen nur für die allgemeine Maschine über eine flache, geordnete Schlüsselliste: Marken, `laeuft`, Sperre/`NACHLAUF_MS`, Fokus, Kontowechsel, leere Antwort, Nachrücken. Freigabe-spezifisch bleiben `zusammenfuehren` (zweistufig, sortiert nach `staffId` und `FREIGABE_KATEGORIEN`), die VBG-Zeile (`:207`) und `geliefert` (`:195-196`). Die Kennung `freigaben-titel` steht fest im Bauteil (`:323`, auch `expired/page.tsx:56-57`). Bei Freundschaften schlagen die Daten die Marke nie: Eine neu geschlossene Freundschaft hat eine neue Kennung, anders als `staffId:Kategorie`. JSX-Tests gibt es nicht. Ob das Zurücknehmen der Freigaben gleich bleibt, sieht nur device-Schritt 5, und der nur für einen Weg. · Fix: Die reinen Übergänge in ein `.ts`-Modul mit Testskript ziehen. Zuerst die Charakterisierung gegen das heutige Verhalten, in einem eigenen Commit vor dem Umbau (conventions D), mit kaputten Fassungen. Erst danach `FreigabenZuruecknehmen` darauf umstellen. Eigene Kennung je Abschnitt. Die Abweichung „neue Kennung“ im Plan nennen. · Owner: frontend, lead (Plan) · Class: b, diese Aufgabe baut auf der geteilten Logik, und ein unbemerkt geändertes Zurücknehmen von Art.-9-Freigaben wäre ihr Erbe · In diff: yes (Plan)
  - `src/app/training/freunde/actions.ts:101-118` mit `src/lib/actionGuard.ts:275-287`. Problem: „`removeFriendship` behält Meldungen und Hülle“ hat keine Kontrolle; kein Test ruft die Aktion (grep: nur `actions.ts`, `FriendsManager.tsx`). Heute liefern 0 Zeilen einen `SchrittFehler` mit „Freundschaft wurde nicht gelöscht: … neu laden“, und ohne Anzahl lautet die Antwort „Ergebnis unbekannt“. Ein Kern, der zählt und wirft, verschiebt das. · Fix: Charakterisierungstest für `removeFriendship` (Erfolg, 0 Zeilen, Fehler, ohne Anzahl, Wurf), committet vor dem Umbau; der Diff des Tests danach muss leer sein. · Owner: backend · Class: h · In diff: yes (Plan)
  - `src/lib/cycle/zuruecknehmenServer.ts:85-93`, Plan Z. 30. Problem: „Lader neben `freigabenZumZuruecknehmen`, in derselben Runde“. Prüft der neue Lader die Sitzung selbst, sind das zwei Anfragen an den Anmeldedienst, und bei einem Wechsel dazwischen zeigt eine Seite die Freigaben von A und die Freunde von B. Mit Namen in einer zweiten Abfrage wären es zwei Runden statt einer (`budget.json:269-273`, erwartet 1 Runde, 3 Abfragen). · Fix: einmal `eigeneSitzung()`, dann ein `Promise.all` aus Freigaben, Einstellungen und Freundschaften. Die Namen beider Seiten über die eingebetteten Fremdschlüssel in derselben Abfrage, mit `.limit` (sonst `ohneRiegel` > 0). · Owner: backend · Class: h · In diff: yes (Plan)
  - Plan Z. 29/31. Problem: Der Kern löscht, „wenn das Konto Absender oder Empfänger ist“. Die Aktion auf `/expired` kann damit auch eingehende offene Anfragen löschen (ablehnen), die die Seite nicht zeigt. Das schadet nicht, geht aber über „sonst nichts“ hinaus, und Probe und Test messen es nicht. · Fix: entscheiden und so schreiben. Entweder nur `accepted` oder (`pending` und Absender = Konto), oder das Ablehnen ausdrücklich erlauben. · Owner: backend · Class: h · In diff: yes (Plan)
  - Plan, Controls per layer. Problem: „Der Lader gibt nur Namen und Art heraus“ (Look-at) hat keine genannte Prüfung. · Fix: Im Lader-Test die zurückgegebenen Schlüssel und die gewählten Spalten festhalten, mit einer kaputten Fassung, die eine Spalte (z. B. `birthdate`) dazunimmt. · Owner: backend · Class: h · In diff: yes (Plan)
Class closed: n/a
Evidence:
  - Gesendete, offene Anfragen: Der Plan hat **recht**. Ändern darf nur die angefragte Person (`0109_friendship_accept.sql:40-43`), der Trigger hält die Beteiligten fest (`:46-66`). `acceptFriendRequest` prüft nur den Empfänger (`freunde/actions.ts:85-94`). `are_friends` fragt nur nach `accepted` und ob der Fragende beteiligt ist (`0139_sicherheit.sql:138-150`). Freunde lesen `diagnostics` und `estimated_1rm` über `lesbare_spieler_kraft` (`0138:94-110,215`, `0153:403`). Nirgends wird geprüft, ob das andere Konto gesperrt ist. Nimmt G nach der Sperre an, liest G die Werte. Eingehende Anfragen: Das gesperrte Konto bekommt auf jede Anfrage PT403 (`0168:155`, `0169:298-301`), und `requireUser` leitet auf `/expired` (`auth.ts:40,73`). Annehmen geht nicht, wahr.
  - Kraft- und Testwerte: `diagnostics` (HRV/CMJ) sind laut Profil Gesundheitsdaten nach Art. 9, auch von Minderjährigen.
  - Context geprüft: `removeFriendship` über `requireUser` (`actions.ts:102`), wahr. Anzeigename `nickname ?? name` (`freunde/page.tsx:36`), wahr. Der Vergleich nur bei `accepted` (`freunde/[friendId]/page.tsx:47-60`) passt zu device-Schritt 7.
Not checked: Stack, Probe-Ablauf, Safari.
Blocked tool calls: none

Gate A, Empfehlung:
- **Freundschaften auf `/expired`: ja.** Ohne das kann ein gesperrtes Konto nicht beenden, dass andere seine Diagnostikwerte lesen. Mit der Freundschaft hat es dem zugestimmt, und der Widerruf muss so leicht gehen wie die Erteilung (dieselbe Begründung wie `middleware.ts:95-96`).
- **ath-yrj und Freundschaften: ja, aber vorher die Alternative abwägen.** `are_friends` bzw. `lesbare_spieler_kraft` könnten für ein gesperrtes Konto (deaktiviert oder abgelaufen) nichts mehr herausgeben. Das deckt auch ein Konto ohne Sitzung ab und kehrt beim Entsperren zurück, ohne Zeilen zu löschen. Das wäre eine storage-Migration. Vorher aufzählen, was Freunde heute sehen (Familie „Richtiger Einwand, falsche Folgerung“).

---

## Zwischen den Plänen

- **Gleichzeitig ath-jmw3, ath-6h2, ath-9t7: im Code ja.** Die Dateimengen sind disjunkt:
  - jmw3: `training/zyklus/{page,actions}`, `cycle/CycleAccessManager`, `cycle/CycleVbgConsent`, `training/CycleSettings`, `expired/actions`, neues `lib`-Modul, `test-zuruecknehmen.mjs`, `test-zyklus-zuruecknehmen-vorher.mjs`, ggf. `test-zugang-gesperrt.mjs`.
  - 6h2: `auth/signout/route`, `entwuerfe/{ablauf,texte}`, `login/page`, neues `lib`-Modul, `test-entwurf-ablauf.mjs`, `test-entwurf-verdrahtung.mjs`. Gelesen, aber nicht geändert, wird `route.ts` von `test-middleware-abmelden.mjs` und `test-zugang-gesperrt.mjs`.
  - 9t7: `cycleFlagsServer`, `CycleDetailCard`, neues `test-zyklus-akte.mjs`.
  - `check.mjs` sammelt `test-*.mjs` selbst (`check.mjs:67-68`), also keine gemeinsame Liste.
  - `budget.json` ändert in diesem Dreier nur 9t7. l31 ändert später `/expired` (Z. 269), weit weg von den Akten-Zeilen (Z. 14, 339).
- **Gemeinsam sind die Dokumente.** `docs/aenderungen.md`, `docs/fehlerarchiv.md` und `docs/grosses-update.md` bekommen je eine Zeile am Ende, das ergibt bei jedem zweiten Merge einen Konflikt. `ARCHITEKTUR.md:292` (Zeile ath-e3y) ändern jmw3 und l31; das ist durch die Reihenfolge entschärft.
- **Gemeinsam ist der lokale Stack.** Die Startdaten von jmw3 (Freigaben von A/B) und 9t7 (Freigaben A bis D an den Physio) schreiben in dieselbe Datenbank. Nehmen zwei Durchgänge dieselben Demo-Athletinnen, verdirbt der eine dem anderen die Erwartung. Der Lead teilt getrennte Konten zu.
- **ath-l31 nach jmw3**: richtig (`expired/actions.ts`, `test-zuruecknehmen.mjs`, `ARCHITEKTUR.md:292`).

## Vorgeschlagene Befunde (außerhalb der vier Pläne)

- Wellness-Seite, Konto der Seite gegen Konto der Sitzung. Files: `src/app/training/wellness/tages-actions.ts`, `src/app/training/zyklus/actions.ts` (`addCustomSymptom`), `src/components/training/check/MorgenCheck.tsx`, `src/components/training/CycleFields.tsx`. Claim: Auf einem geteilten Gerät schreibt der Tages-Check-in von A in das Konto von B. Class: a, erreichbar ohne Codeänderung, Gesundheitswerte im falschen Konto. Size: M. (Nur aus der Form von ath-jmw3 abgeleitet, `tages-actions.ts` nicht gelesen.)
- Akte, Auswertungen über die bloße Freigabezeile. Files: `src/app/physio/akte/[playerId]/page.tsx`, `src/app/admin/akte/[playerId]/page.tsx`, `src/lib/cyclePhaseInsights.ts`, `src/lib/cycleWellness.ts`. Claim: `insights` wird aus der Zeile in `cycle_access_grants` gelesen (`physio:42-48`, `admin:43-49`) und dann mit dem Dienstzugang geladen (`cyclePhaseInsights.ts:44`, `cycleWellness.ts:45`), nicht über `cycle_can_see(…, 'insights')`. Eine Freigabezeile, die die Zuständigkeit überlebt hat, zeigt die Auswertung weiter. Das ist die zweite Antwort auf die Frage, die ath-9t7 für `detail` richtig stellt. Class: h, eng (die Akte muss sichtbar sein, die Zuständigkeit nicht; vor 0133 bleiben Zeilen stehen). Size: S. Kann in ath-9t7 mitgefaltet werden, wenn der Plan die Akten-Seiten ohnehin anfasst.
- Akte, Symptome ohne Riegel. Files: `src/lib/cycleFlagsServer.ts`. Claim: `.in("checkin_id", ids)` (`:180-193`) ohne `selectIn`. 61 Tage × 17 Symptome sind 1 037 Zeilen > 1 000 (gerechnet; 16 je Tag ergeben 976), dann schneidet PostgREST still ab. Class: h, braucht 17 Symptome an jedem Tag. Size: S. Faltbar in ath-9t7, das die Funktion neu schreibt.

## Gemeinsam

Evidence (Befehle): `node -e` Versionen (next 14.2.35, @supabase/ssr 0.5.2, auth-js 2.108.1, supabase-js 2.108.1), `node scripts/check.mjs ladezeit` (grün, 13,7 s), `node -e` Rechnung 1000/61 = 16,39, 61×16 = 976, 61×17 = 1 037; `bd show ath-94j`, `ath-qlq`, `ath-kks`; sonst nur gelesen. Keine Datei im Projekt geändert, keine Kopie angelegt, nichts gestartet.
Not checked: keine Mutation (kein Diff), kein Stack, keine echte Datenbank, kein Browser, Vercel.
Blocked tool calls: none

## Backend report — ath-jmw3

Did:
- **Neue Regel** `src/lib/auth/kontoDerSeite.ts` (rein, ohne Importe, läuft also auch im Browser):
  - `kontoDerSeitePasst(kontoDerSeite: unknown, kontoDerSitzung: string): boolean`: true nur, wenn beide derselbe nicht leere Text sind. Es wird nicht getrimmt und Groß-/Kleinschreibung zählt.
  - `ANDERES_KONTO_SATZ = "Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert."` Ohne „zurückgenommen“, gilt für Freigeben, Entziehen, VBG und Verhütung.
- **`src/app/training/zyklus/actions.ts`**:
  - Neue Signaturen: `setCycleAccess(kontoId, input)`, `saveCycleSettings(kontoId, input)`, `setVbgExportConsent(kontoId, on)`.
  - In jeder der drei Aktionen gilt dieselbe Reihenfolge, sichtbar in der Aktion selbst und nicht in einem Helfer:
    1. `const me = await requireUser();`
    2. direkt danach `if (!kontoDerSeitePasst(kontoId, me.id)) return { ok: false, message: ANDERES_KONTO_SATZ };`
    3. danach `zyklusFreigeschaltet(me)` (Rolle und Geschlecht)
    4. erst dann Client, Zuständige und Tabellen.
  - Geschrieben wird weiter nur mit `me.id`. `kontoId` ist reiner Vergleichswert.
  - `requireFemalePlayer()` bleibt nur für `addCustomSymptom`. Die Aktion vergleicht nicht und ist im Kopfkommentar als ath-za8o benannt.
  - `SaveResult` heißt jetzt `ActionResult` (`{ ok, message, hinweis?: true }`). Das passt zu den alten Aufrufern.
- **ath-94j Teil 1 (Protokollhinweis)** in `src/lib/cycle/zuruecknehmen.ts`:
  - Neu `freigabeProtokollieren(client, { playerId, staffId, category, action: "grant" | "revoke" })`. Herausgezogen aus `zyklusFreigabeZuruecknehmen`, das sie mit `"revoke"` ruft. Sie wirft `ProtokollFehlt` mit `unbekannt` wie bisher.
  - `mitProtokollHinweis` ist aus `app/expired/actions.ts` hierher gewandert und dort unverändert importiert.
  - `setCycleAccess` meldet beim Freigeben und beim Entziehen nach einem gescheiterten Protokoll Erfolg mit Hinweis, lädt `/training/zyklus` neu und wirft nicht mehr. Ein Wurf beim Upsert oder beim Löschen fliegt weiter wie bisher.
- **`src/app/expired/actions.ts`**: Statt `geladenFuer !== playerId` steht an beiden Stellen `!kontoDerSeitePasst(geladenFuer, playerId)`. Der eigene Satz `ANDERES_KONTO` („… nichts wurde zurückgenommen.“) bleibt. Das Verhalten ist gleich, weil `playerId` aus `sitzungAus` nie leer ist.
- **Tests**:
  - neu `scripts/test-konto-der-seite.mjs` (322 Prüfungen)
  - geändert `scripts/test-zyklus-zuruecknehmen-vorher.mjs` (50), `scripts/test-zuruecknehmen.mjs` (287), `scripts/test-zugang-gesperrt.mjs` (197)
- **Für frontend:**
  - Signaturen: `setCycleAccess(kontoId: string, input: { staffId: string; category: "detail" | "contraceptive" | "insights"; on: boolean }): Promise<SaveResult>`, `saveCycleSettings(kontoId: string, input: { use: boolean; type: string | null }): Promise<SaveResult>`, `setVbgExportConsent(kontoId: string, on: boolean): Promise<SaveResult>`, mit `SaveResult = ActionResult = { ok: boolean; message: string; hinweis?: true }`.
  - Regel: `kontoDerSeitePasst` und `ANDERES_KONTO_SATZ` in `src/lib/auth/kontoDerSeite.ts`, Import `@/lib/auth/kontoDerSeite`.
  - Absagesatz, genau: `Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.` (mit `ok: false`, ohne `hinweis`).
  - Erfolg mit Hinweis, genau, je mit `ok: true, hinweis: true`:
    - Protokoll scheitert mit Antwort: `Freigegeben. Der Protokolleintrag dazu fehlt (Protokoll nicht gespeichert).` bzw. `Freigabe entzogen. Der Protokolleintrag dazu fehlt (Protokoll nicht gespeichert).`
    - Protokoll ohne Antwort oder Wurf: `Freigegeben. Ob der Protokolleintrag dazu gespeichert wurde, ist unbekannt.` bzw. `Freigabe entzogen. Ob der Protokolleintrag dazu gespeichert wurde, ist unbekannt.`
  - Weiter ungefangen werfen können alle drei Aktionen: `requireUser` (Umleitung bzw. `SchrittFehler` beim Profillesen), ein Wurf beim Upsert oder Löschen ohne Netz und `saveCycleSettings`/`setVbgExportConsent` ohne Netz. Das war vorher schon so.
- **Vorschlag für die `ARCHITEKTUR.md`-Zeile** (docs trägt ein, Abschnitt Zyklus):
  `| **Gehört die Seite, von der eine Aktion kommt, noch zum angemeldeten Konto?** (ath-jmw3; auf einem geteilten Gerät wirkte ein Tipp im alten Tab sonst für das inzwischen angemeldete Konto) | lib/auth/kontoDerSeite — kontoDerSeitePasst(kontoDerSeite, kontoDerSitzung): true nur bei gleichem, nicht leerem Text; fehlend, leer, Liste, Objekt, String-Objekt, Zahl, Leerzeichen, andere Schreibweise passen nie. Der Wert ist nur Vergleichswert, nie Quelle der Kennung. ANDERES_KONTO_SATZ („Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“). Ohne Importe. Gerufen von setCycleAccess, saveCycleSettings, setVbgExportConsent (direkt nach requireUser, vor Rolle, Geschlecht und jeder Tabelle) und app/expired/actions (nach der geprüften Sitzung, eigener Satz „… nichts wurde zurückgenommen.“). Nicht gerufen von addCustomSymptom und saveTagescheckin (Wellness-Seite, ath-za8o). Prüfung: scripts/test-konto-der-seite.mjs (Regel, drei Aktionen, Gegenproben je Aufrufstelle und in der Regel), test-zuruecknehmen.mjs G17–G26 (expired). |`
  - In Zeile 292 („Wie nimmt … zurück?“) wären danach zu ändern:
    - Die Grenze „die Zyklus-Seite nimmt die Kennung weiter aus der Sitzung ohne Vergleich mit der Seite (ath-jmw3)“ fällt weg.
    - Der Satz zu `test-zyklus-zuruecknehmen-vorher.mjs` („bleibt unverändert“) stimmt nicht mehr: Er hat seit ath-jmw3 die neue Signatur und zwei geänderte Protokoll-Erwartungen.
    - Ergänzen: `freigabeProtokollieren` und `mitProtokollHinweis` stehen jetzt im Kern.

Why:
- **Vergleich je Aktion sichtbar statt in `requireFemalePlayer(kontoId)`.** Nur so lassen sich die Gegenproben „nicht gerufen“, „nach dem ersten Schreiben“ und „Kennung aus der Eingabe“ je Aufrufstelle einbauen (c1-5). Critical sieht dann in jeder Aktion, dass der Vergleich vor jedem Zugriff steht.
- **`requireUser` bleibt die eine Quelle der Sitzung (c1-4).** Sein Profillesen ist im Test ersetzt und zählt nicht als Zugriff.
- **Der Vergleich steht vor Rolle und Geschlecht.** Ein nicht freigeschaltetes Konto mit fremder Seite bekommt darum „anderes Konto“. Wer gemeint war, ist dann ohnehin unklar.
- **Protokoll: eine Stelle für das Schreiben und Einordnen des Fehlers, für `grant` und `revoke`.** Sonst müsste `setCycleAccess` beim Freigeben den Fehler aus `mussKlappen` (ein nackter `Error`) neu deuten, ohne `ohneAntwort` zu kennen. Das wäre eine zweite Antwort auf „fehlt der Eintrag, oder ist er offen?“.
- **`mitProtokollHinweis` wandert in den Kern,** damit `/expired` und die Zyklus-Seite denselben Satz bauen.
- **Neu laden bei Erfolg mit Hinweis.** Die Freigabe steht bzw. ist weg, die Seite soll den Stand zeigen.
- **Die Schleifenprüfung folgt den Wert-Importen der drei `/expired`-Dateien jetzt transitiv,** statt nur ein Modul mehr aufzuzählen. Damit ist auch das nächste neue `lib/`-Modul auf diesem Weg erfasst (critical 1, Befund 5).

Evidence:
- **`npx tsc --noEmit`** → Exit 2, genau drei Fehler, sonst keine:
  ```
  src/components/cycle/CycleAccessManager.tsx(45,23): error TS2554: Expected 2 arguments, but got 1.
  src/components/cycle/CycleVbgConsent.tsx(26,33): error TS2554: Expected 2 arguments, but got 1.
  src/components/training/CycleSettings.tsx(33,23): error TS2554: Expected 2 arguments, but got 1.
  ```
- **`node scripts/check.mjs`** (alles) → `Typen … ROT`, `Tests (146)`: alle 146 Testskripte grün, `ROT – 1 von 147 Pruefungen fehlgeschlagen (280.8 s)`. Das eine Rot ist tsc mit genau den drei Zeilen oben.
- **Einzeln gelaufen:**
  - `node scripts/test-konto-der-seite.mjs` → `OK – 322 Pruefungen gruen`
  - `node scripts/test-zyklus-zuruecknehmen-vorher.mjs` → `OK – 50 Pruefungen gruen (echte Aktionsdatei)`. Zwei Zeilen auf stderr, `Server-Action Nebenschritt fehlgeschlagen: setCycleAccess 23503` und `… TypeError`, sind gewollt: Server-Protokoll nur mit Vorgang und Code.
  - `node scripts/test-zuruecknehmen.mjs` → `OK – 287 Pruefungen gruen`
  - `node scripts/test-zugang-gesperrt.mjs` → `OK – 197 Pruefungen gruen (Code aus 0169_abgelaufen_liest_nichts.sql)`
- **Gegenproben mit `ZEIGE=1` gelesen, nicht nur der Exitcode.** Jede wird an den genannten Prüfungen rot:
  - **In der Regel** (`test-konto-der-seite.mjs`):
    - R1 locker (`==` ohne Typprüfung): rot an „Wert als Liste“, „Wert als String-Objekt“ und an den Aktionen (z. B. „setCycleAccess Freigeben Wert als Liste: Absage“, „… beide Konten unverändert“).
    - R2 fehlender Wert passt: rot an „Wert fehlt/null passt nicht“ und an den Aktionen.
    - R3 leerer Wert passt auf leere Sitzung: rot nur an „Regel: leer gegen leer passt nicht“. In den Aktionen nicht erreichbar, weil `me.id` nie leer ist.
    - R4 verkehrt: rot an „gleiche Kennung passt“ und an „richtige Kennung: Antwort wie vorher“.
  - **Je Zyklus-Aufrufstelle**, je Aktion:
    - „Regel nicht gerufen“: rot an „fremde Kennung: Absage“, „keine Tabelle angefasst“, „beide Konten unverändert“.
    - „Kennung aus der Eingabe statt aus der Sitzung“ (`me = { ...requireUser(), id: kontoId }`): rot an „fremde Kennung: keine Tabelle angefasst“ und „beide Konten unverändert“.
  - **Je Zweig „Regel erst nach dem ersten Schreiben“:** Freigeben (nach dem Upsert), Entziehen (nach dem Löschen), Verhütung (nach dem Upsert), VBG an (nach dem Upsert), VBG aus (nach dem Zurücknehmen). Jeweils rot an „<Fall> fremde Kennung: beide Konten unverändert“.
  - **`/expired`** (`test-zuruecknehmen.mjs`):
    - G17/G18 (Regel nicht gerufen), G19/G20 (fehlender Wert passt an der Aufrufstelle), G21/G22 (verkehrt), G23 (Kennung aus dem Vergleichswert): rot wie vorher an denselben Prüfungen.
    - Neu G25/G26 (Regel erst nach dem Löschen bzw. Schreiben): rot an „anderes Konto: beide Konten unverändert, kein Protokoll“ und „kein Dienstzugang, kein Schreiben“.
    - G15 (kein `freigabeProtokollieren`) und G16 (Hinweis durch glatten Erfolg ersetzt): rot an „Protokolleintrag grant“ bzw. „Erfolg mit Hinweis, kein Wurf“.
  - **Schleifenprüfung** (`test-zugang-gesperrt.mjs`), alle grün:
    - Neu kaputt: „Regel kontoDerSeite ruft requireUser“ → rot an „ruft keinen Waechter“, „Regel kontoDerSeite leitet um“ → rot an „leitet nicht um“.
    - Synthetische Fälle: ein neues Modul und ein zweites dahinter werden erfasst, ein reiner Typ-Import nicht. Ohne den Import fällt `kontoDerSeite` aus der Liste. Das zeigt, dass die Aufnahme am Import hängt und nicht fest eingetragen ist.
- **Geänderte Erwartungen** (bewusst, Plan Backend). An jeder Stelle steht die alte Erwartung im Kommentar:
  1. `test-zyklus-zuruecknehmen-vorher.mjs` „Protokoll scheitert: die Aktion wirft“ [„Freigabe protokollieren fehlgeschlagen: …“, Error] → „Erfolg mit Hinweis, kein Wurf“ `{ ok: true, message: "Freigabe entzogen. Der Protokolleintrag dazu fehlt (Protokoll nicht gespeichert).", hinweis: true }`
  2. dort „Protokoll scheitert: nicht neu geladen“ `[]` → „neu geladen“ `["/training/zyklus"]`
  3. dort „Protokoll ohne Antwort: Wurf fliegt durch“ [„fetch failed“, TypeError] → Erfolg mit Hinweis „… ist unbekannt.“
  4. `test-zuruecknehmen.mjs` Teil H „Zyklus Freigabe, Protokoll scheitert (Fehler|Wurf): Aktion wirft“ → „Erfolg mit Hinweis, kein Wurf“ (`Freigegeben.` plus Satz)
  5. dort „… nicht neu geladen“ → „… neu geladen“
  6. G16 muss jetzt an „Erfolg mit Hinweis, kein Wurf“ rot werden statt an „Aktion wirft“ und „nicht neu geladen“.
  - Sonst sind nur Aufrufe um das erste Argument (die Sitzungskennung, derselbe Fall wie vorher) und die Texte der Gegenproben G15–G22 an den neuen Quelltext angepasst. Keine andere `chk`/`check`-Erwartung ist geändert (`git diff -U0` gelesen).
- **Leser und Aufrufer, mechanisch gesucht** (`grep setCycleAccess|setVbgExportConsent|saveCycleSettings|ANDERES_KONTO` in `src`, `scripts`):
  - Komponenten: `CycleAccessManager.tsx:45`, `CycleVbgConsent.tsx:26`, `CycleSettings.tsx:33`. Das sind die drei tsc-Fehler.
  - Tests: `test-zyklus-zuruecknehmen-vorher.mjs`, `test-zuruecknehmen.mjs` (angepasst).
  - `scripts/sicherheit/zuruecknehmen.mjs`: ruft nur die `/expired`-Aktionen, deren Signatur und Satz unverändert sind.
  - `scripts/sicherheit/angriffe.mjs:2033`: nur ein Kommentar mit Zeilennummern (siehe unten).
  - `CycleFields.tsx` importiert nur `addCustomSymptom` (unverändert).
- **Nicht gelaufen** (nach Brief): `next build`, Stack, Probe `scripts/sicherheit/zuruecknehmen.mjs`, device. Ob Next die Cookies der neuen Sitzung mitschickt, sieht kein Test hier, das misst device.

Questions raised:
- Keine Frage an den Lead nötig gewesen.
- Datenschutz (Skill gelesen): keine neue Tabelle, Spalte oder Zeilenregel. Geschrieben wird nur mit der Kennung der Sitzung, und das Server-Protokoll trägt nur Vorgang und Fehlercode, nie Kennung oder Meldung. Offen bleibt wie geplant ath-za8o: `addCustomSymptom` und `saveTagescheckin` vergleichen nicht. Das betrifft Art.-9-Werte im falschen Konto auf geteiltem Gerät.

Blockers: keine.
- Erwartet und nach Brief so gelassen: `tsc` bleibt rot an den drei Komponenten, bis frontend sie umstellt. Keine Signatur gelockert.

Hinweise für Beads (h, nicht gebaut):
- `scripts/sicherheit/angriffe.mjs:2033` (storage): Der Kommentar „Wie setCycleAccess (src/app/training/zyklus/actions.ts:57-90)“ nennt Zeilennummern, die schon vor dieser Aufgabe nicht mehr stimmten. Jetzt steht `setCycleAccess` bei 72–149. Klasse h, Wortlaut. Size S.
- Die drei Zyklus-Aktionen sind weiter nicht in `schreibAktion`/`guard` gehüllt: Rohe Datenbankmeldungen und Würfe laufen bis zur Oberfläche. Das ist der Stand vor ath-e3y und von der Charakterisierung so festgehalten, im Plan nicht vorgesehen. Klasse h. Wahrscheinlich gehört das zu ath-qlq oder `group:fehler-melden`.
- ath-94j kann laut Notiz auf Teil 2 verkleinert werden. Teil 1 ist hier gebaut.

Blocked tool calls: keine.
- Ein Bash-Aufruf von mir enthielt `;` und Pipes (zwei Testläufe hintereinander) gegen die Worktree-Vorgabe „ein Befehl je Aufruf“. Er lief durch, es kam keine Ablehnung. Danach nur noch Einzelbefehle.
- Eine Edit-Meldung „file had been modified on disk since you last read it“ kam von meiner eigenen vorherigen Änderung per `node -e`, keine Ablehnung.

Leftovers: keine. Neu angelegt sind nur `src/lib/auth/kontoDerSeite.ts` und `scripts/test-konto-der-seite.mjs`, beide Teil der Lieferung. `test-zugang-gesperrt.mjs` legt wie bisher einen Ordner unter dem System-Temp an (`zugang-gesperrt-*`); das ist das Verhalten des Skripts, nicht neu.

## Frontend report — ath-jmw3

Did:
- **Neues Bauteil** `src/components/cycle/ZyklusAktionen.tsx` (Client). Es hält **einen** `useActionResult({ still: true })` und die eine Meldung der Seite, und es gibt den drei Bauteilen den Hook `useZyklusAktion(kontoId)`. Der Hook wickelt jeden Aufruf ab:
  - Er ruft die Aktion mit der `kontoId`, die das Bauteil beim Tippen hatte, und gibt eines von vier Ergebnissen zurück: `bestaetigt`, `abgesagt`, `unbekannt`, `veraltet`.
  - `bestaetigt` heißt nur: `ok` **mit** Text. Eine leere Antwort ergibt `unbekannt` („Ergebnis unbekannt. Bitte prüfen.“) und `router.refresh()`.
  - `veraltet` heißt: Die Seite zeigt inzwischen ein anderes Konto. Das Bauteil ändert dann nichts mehr.
  - Die Meldung steht als `FesteMeldung` (fest am unteren Rand, wie im Training) mit Schließen-Knopf und etwas Luft darunter.
- `src/app/training/zyklus/page.tsx`: `profile.id` als `kontoId` an alle drei Bauteile. `<ZyklusAktionen>` umschließt `CycleSettings` und die Bedingung `onboarded`, die Meldung steht also oberhalb von `onboarded` (c1-2).
- `src/components/cycle/CycleAccessManager.tsx`:
  - **Nicht mehr optimistisch.** Der Schalter kippt erst bei `bestaetigt`. Bis dahin ist der Knopf gesperrt und gedämpft (`disabled`, `opacity-60`, neu `aria-busy`).
  - Der eigene `msg`-Zustand und `Feedback` sind weg.
  - `granted` beginnt neu aus `grants`, wenn sich `kontoId` oder der **Inhalt** der Freigaben ändert (Vergleich über eine sortierte Schlüsselliste, nicht über die Identität des Arrays). Bei Kontowechsel wird zusätzlich `busy` freigegeben.
- `src/components/cycle/CycleVbgConsent.tsx`:
  - Eigener Hook und `SchliessbareMeldung` sind weg.
  - Bei Kontowechsel wird `ok` aus `initialOk` erzwungen (`useFolgtProp` allein ändert bei gleichem Wert beider Konten nichts) und `busy` freigegeben.
  - Die Plakette kippt nur bei `bestaetigt`.
- `src/components/training/CycleSettings.tsx`:
  - `open`, `use`, `type`, `saving` und die lokale Meldung beginnen neu, wenn sich `kontoId`, `initialUse` oder `initialType` ändern (`open = initialUse == null`). Damit steht bei einem Konto ohne Angabe die offene Frage da, nie „Nein“ (c1-2).
  - Die Karte klappt nur bei `bestaetigt` zu. Nur „Bitte die Methode wählen.“ bleibt lokal, weil es vor dem Senden entsteht.
- Der Hook `src/components/useActionResult.ts` und alle `*actions*.ts` sind unverändert.

Why:
- **Eine Meldung oben im Rahmen statt je Bauteil (c1-2).** Hat das neue Konto keine Verhütungsangabe, verschwinden `CycleAccessManager` und `CycleVbgConsent` nach dem Neuladen, und ihre Meldung mit ihnen. Der Rahmen bleibt gezeichnet.
- **`FesteMeldung` statt einer Zeile oben auf der Seite.** Wer bei den Freigaben ganz unten tippt, sähe eine Zeile oben nicht. Das ist eine **sichtbare Änderung**: Die Meldungen aus `CycleAccessManager` (stand in der Karte), `CycleVbgConsent` (unter dem Knopf) und `CycleSettings` (in der Karte) stehen jetzt alle am unteren Rand. Ob das HG so will, entscheidet er. Zurück auf „inline je Bauteil“ geht nur, wenn die Absage beim nicht eingerichteten Konto anders gehalten wird.
- **Leere Antwort einmal im Rahmen** statt dreimal nachgebaut (Satz 1). Der Hook bleibt unverändert (ath-qlq).
- **Kein `key={kontoId}`**, weil er den Hook samt Absage verwirft. Der Wechsel wird beim Zeichnen erkannt, wie in `FreigabenZuruecknehmen`.
- **Inhalt statt Identität im `CycleAccessManager`.** Jedes Neuladen liefert ein neues Array. Zusätzlich folgt der Schalter jetzt der Seite nach „Ergebnis unbekannt“, wenn doch gespeichert wurde.
- **Regel im Bauteil.** „Nur `ok` mit Text bestätigt“ steht in `ZyklusAktionen.tsx` und damit in einer Komponente. Die Skripte kompilieren kein JSX. Die Regel ist eine Zeile (`res.ok && res.message === ""`), dieselbe wie in `FreigabenZuruecknehmen.tsx:260`. Soll sie nach `lib/`, ist das Sache von backend, und beide Stellen zögen um.

**Einbaustellen** (mechanisch gesucht: `grep -rnE "CycleSettings|CycleAccessManager|CycleVbgConsent" src scripts`):
- `CycleSettings`: nur `src/app/training/zyklus/page.tsx` (einmal). Sonst nirgends.
- `CycleAccessManager`: nur `page.tsx` (einmal).
- `CycleVbgConsent`: nur `page.tsx` (einmal).
- `useZyklusAktion` wird nur von diesen drei gerufen. Ohne `ZyklusAktionen` darüber wirft der Hook sofort (Fehler beim Bauen der Seite statt stiller Fehlfunktion).
- Skripte nennen die Namen nur in Kommentaren (`test-zyklus-zuruecknehmen-vorher.mjs:26`, `test-konto-der-seite.mjs`, `lib/auth/kontoDerSeite.ts:22`).

**Verhalten je Bauteil** (Meldung = Zeile in `FesteMeldung`):

| | Absage (`ok: false`) | leere Antwort | Wurf (kein Netz) | Erfolg | Antwort nach Kontowechsel |
|---|---|---|---|---|---|
| **CycleAccessManager** | Schalter bleibt, Knopf frei. Satz aus der Aktion steht da, die Seite liest neu (Hook). | Schalter bleibt, Knopf frei. „Ergebnis unbekannt. Bitte prüfen.“, `router.refresh()`. | Schalter bleibt, Knopf frei. „Ergebnis unbekannt. Bitte prüfen.“, die Seite liest neu (Hook, `still`). | Schalter kippt **erst jetzt**. Kein Satz, außer bei `hinweis: true` („Freigegeben. Der Protokolleintrag dazu fehlt …“): Der Schalter kippt, der Satz steht in Bernstein. „Keine Freigabe vorhanden.“ (`ok: true`) zählt als bestätigt, der Schalter ist aus. | `busy` ist beim Wechsel schon frei, `granted` aus den Props des neuen Kontos. Die Antwort ändert weder Schalter noch `busy`. Ihr Satz (falls einer erscheint) steht im Hook. |
| **CycleVbgConsent** | Plakette bleibt, Knopf frei, Satz steht da, die Seite liest neu. | Plakette bleibt, Knopf frei, „Ergebnis unbekannt“, Neuladen. | wie Zeile Absage, „Ergebnis unbekannt“. | Plakette kippt, `router.refresh()`. | `ok` und `busy` sind beim Wechsel schon neu. Die Antwort ändert nichts. |
| **CycleSettings** | Karte bleibt offen, Auswahl bleibt, Satz steht da, die Seite liest neu. Hat das neue Konto eine Angabe, zeigt die Karte danach deren Stand (zu); hat es keine, steht die Frage offen da, ohne Vorauswahl. | Karte bleibt offen, „Ergebnis unbekannt“, Neuladen. Liefert die Seite danach andere Werte (doch gespeichert), zeigt die Karte den gespeicherten Stand. | wie leere Antwort. | Karte klappt zu, `router.refresh()`. | Alles beim Wechsel neu aus den Props. Die Antwort ändert nichts mehr (`saving` bleibt unangetastet). |

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- `node scripts/check.mjs -q` → `GRUEN – tsc und 146 Testskripte (324.7 s)`.
- `npx next build` → `✓ Compiled successfully`, `✓ Generating static pages (72/72)`. Route `/training/zyklus`: 4.37 kB, First Load JS 102 kB. Der Wert vorher ist nicht gemessen (kein Build von `entwicklung` gelaufen, und `budget.json` führt für diese Seite nur Runden und Abfragen, nicht JS). Runden, Abfragen und Lader der Seite sind unverändert: 6 / 17 / 12 im Budget, kein Eingriff in den Lader. Die Warnung zu `process.version` in `supabase-js` (Edge Runtime, `middleware.ts`) und die Browserslist-Hinweise sind vorhanden, nicht von dieser Änderung.
- `npx next lint` → **nicht gelaufen**: Es fragte interaktiv nach der ESLint-Einrichtung („How would you like to configure ESLint?“), im Repo ist keine ESLint-Konfiguration. Ich habe nichts bestätigt, `git status` danach zeigt keine neue Datei. `next build` meldet „Skipping linting“. Ein Lint-Ergebnis gibt es also nicht.
- Mutation (einzige Kontrolle für die Verdrahtung, kein JSX-Test möglich): `kontoId` an `CycleVbgConsent` in `page.tsx` entfernt → `tsc` rot mit `page.tsx(172,12): error TS2741: Property 'kontoId' is missing …`. Zurückgesetzt, `tsc` wieder grün. Das beweist nur: Ein Einbau ohne `kontoId` baut nicht. Nicht bewiesen: dass der Wert aus der Seite und nicht aus dem Bauteil kommt, das Zurücksetzen beim Wechsel, die Reihenfolge der Antworten.
- Nicht abgedeckt, ausdrücklich: Das Verhalten nach einem Kontowechsel (Zurücksetzen von Schaltern, Plakette, `open`; „Meldung bleibt“; „späte Antwort ändert nichts“) hat keinen Test, den eine kaputte Fassung rot machen könnte. Die Skripte kompilieren kein JSX. Das fängt nur der device-Durchgang (Schritte 3 bis 6) und critical beim Lesen.

Not checked:
- **Kein eigener Blick auf die laufende App** (nach Brief: Der lokale Stack ist mit anderen Aufgaben geteilt). Wie die feste Meldung auf dem iPhone aussieht (Abstand zur `AthleteNav`, die darunter bei z-30 liegt; die Meldung bei z-60 deckt sie ab, solange sie steht, wie im Training), ob `h-16` Luft genug lässt und ob ein Tipp auf „×“ erreichbar ist, ist ungesehen.
- Ob Next nach `revalidatePath` die neuen Props mit **neuer `kontoId`** in dieselbe Instanz bringt (das ist die Annahme hinter jedem Zurücksetzen) und ob die Cookies der neuen Sitzung mitgeschickt werden, sieht nur device.
- Safari am iPhone, Hintergrund-Tab.
- Reihenfolge Antwort der Aktion gegen neue Seite (beide Fälle sind behandelt, keiner gemessen).

Gefunden, nicht angefasst (außerhalb meines Auftrags):
- `CycleAccessManager`: `Toggle` ist als Komponente **innerhalb** des Renders definiert (`const Toggle = …`, `<Toggle …/>`). Bei jedem Zeichnen ist das ein neuer Typ, die Knöpfe werden ausgehängt und neu eingehängt, der Fokus geht verloren. Das war schon vorher so. Klasse h, Größe S, Datei liegt in ath-kks' Bereich (baut Seite und Freigaben um).
- `saveCycleSettings` liefert bei Erfolg „Gespeichert.“, das nirgends mehr angezeigt wird (`still`; vorher stand es nur in der geöffneten Karte, die sich sofort schloss). Kein Fehler, nur zur Kenntnis.
- Eine Absage mit leerem `message` würde in `Feedback` nichts zeigen (`message` leer → `null`). Die Aktionen liefern immer Text, es gibt keinen Weg dorthin außer einem Wurf (der hat seinen eigenen Satz). Nur zur Kenntnis.

Questions raised: none (die Entscheidung `FesteMeldung` statt einer Zeile oben steht unter „Why“ und ist eine Zeile zu ändern).

Blockers: none

Blocked tool calls: none. Zwei Bemerkungen ohne Ablehnung: (1) `npx next lint` wurde nicht abgelehnt, sondern blieb an der interaktiven ESLint-Abfrage hängen (Exit 1, nichts bestätigt, keine Datei entstanden). (2) Nach dem Lauf von `next build` liegen die üblichen Build-Dateien in `.next/`, nicht von mir entfernt.

Leftovers: neu angelegt nur `src/components/cycle/ZyklusAktionen.tsx` (Teil der Lieferung). Geändert: `page.tsx`, `CycleAccessManager.tsx`, `CycleVbgConsent.tsx`, `CycleSettings.tsx`. Die Einrückung der Kinder unter `<ZyklusAktionen>` in `page.tsx` ist nicht eingerückt (kein Formatierer im Lauf), Verhalten unberührt.

## Critical review — ath-jmw3
Reviewing: diff at 87bf26b (`git diff entwicklung...task/ath-jmw3-zyklus-falsches-konto`, 774914f backend, 87bf26b frontend), depth deep, round 1
Verdict: concerns (keine Klasse a; drei h-Befunde im Diff, davon einer mit Entscheidung „beheben oder als Grenze benennen“)
Findings:
  - `src/components/cycle/CycleAccessManager.tsx:44,66,70` — Problem: Der Wartezustand ist ein einziger Wert (`busy: string | null`). Seit der Schalter nicht mehr optimistisch ist, trägt dieser Zustand die Zusage „bis zur Bestätigung Wartezustand am Knopf“ (Plan, Frontend, c1-6), und das hält er nur für einen Knopf. Next reiht Server-Aktionen eines Tabs nacheinander ein (`next/dist/shared/lib/router/action-queue.js:112-143`). Tippt die Spielerin X und dann Y, setzt `setBusy(Y)` X wieder frei, obwohl X noch wartet. X zeigt dann den alten Stand, ist tippbar und gibt keine Rückmeldung. Ein zweiter Tipp auf X schickt dieselbe Richtung noch einmal, weil `granted` noch nicht gekippt ist: beim Freigeben ein zweiter Protokolleintrag `grant`, beim Entziehen „Keine Freigabe vorhanden.“. Kommt danach die Antwort zu X, gibt `setBusy(null)` (Z. 70) auch Y frei, während Y noch läuft. Der Endstand der Schalter stimmt, weil Set-Operationen gleich bleiben, wenn man sie wiederholt. · Trigger: zwei Schalter kurz nacheinander antippen, bei langsamem Netz. · Fix: `busy` als `Set<string>`: beim Start hinzufügen, nach der eigenen Antwort nur den eigenen Schlüssel entfernen, beim Kontowechsel leeren. Z. 94, 97, 102 und 169 lesen dann `busy.has(k)`. · Owner: frontend · Class: h — weder falsche Daten noch ein Weg über eine Grenze; die Folge ist ein fehlender Wartezustand und höchstens ein doppelter `grant`-Eintrag im Protokoll · In diff: yes
  - `src/components/cycle/ZyklusAktionen.tsx:53-54,95-100` (mit `src/components/useActionResult.ts:113,125,129,148`) — Problem: Die drei Bauteile teilen sich **einen** Platz für die Meldung. Er wird auf drei Wegen geleert oder ersetzt, bevor die Spielerin ihn gelesen haben muss. (1) Jeder neue Tipp in einem der drei Bauteile ruft `run` → `setMsg(null)` und `setUnbekannt(false)`. (2) Die Antwort einer schon eingereihten zweiten Aktion überschreibt die erste: Der Hinweis „Freigegeben. Der Protokolleintrag dazu fehlt …“ wird durch „Ergebnis unbekannt“ eines Wurfs ersetzt oder durch einen zweiten Hinweis. (3) `hookMeldung ?? unbekannt` (Z. 54) versteckt ein gleichzeitiges „Ergebnis unbekannt“ hinter einer anderen Meldung, und × (Z. 66-69) löscht beide. Bei der Absage schadet das nicht: Jede weitere Aktion unter der fremden Sitzung wird ebenfalls abgesagt und zeigt denselben Satz wieder. Verloren gehen kann aber der Hinweis auf den fehlenden Protokolleintrag (Abnahme 4: „wird gemeldet statt geworfen“). Gemeldet wird er, nur lesbar ist er nicht sicher. Nebenbei ist `veraltet` nicht ganz still: Eine Antwort mit `hinweis` zeigt ihren Satz über `run` (Z. 96) auch dann, wenn die Seite inzwischen dem anderen Konto gehört. Erreichbar ist das nur über eine Navigation, während die Aktion läuft. Nur sie überholt die Warteschlange (`action-queue.js:121-135`). Der neu gelesene Baum einer erfolgreichen Aktion entsteht mit den Cookies derselben Anfrage, also für dasselbe Konto. · Trigger: (2) Freigabe X mit gescheitertem Protokoll, gleich danach Y antippen, Y wirft (kein Netz). · Fix: Die kleinste Änderung, die den Hinweis rettet: Ein Hinweis (`hinweis: true`) wird nicht durch einen neuen Tipp gelöscht, sondern nur durch ×. Alternativ ausdrücklich so lassen und die Grenze im Bericht nennen, weil dieselbe Regel in allen `still`-Aufrufern des Hooks gilt (dann gehört sie zu ath-qlq/`group:fehler-melden`). · Owner: frontend · Class: h — kein falscher Stand auf dem Schirm (die Schalter zeigen den gespeicherten Stand), nur eine Meldung, die verdrängt werden kann · In diff: yes
  - `src/app/training/zyklus/page.tsx:24,26` mit `src/components/useActionResult.ts:127` — Problem: Die Absage überlebt `router.refresh()` nur, solange das neue Konto selbst eine Spielerin mit Zyklus-Seite ist. Ist B ein Spieler, ein Trainer, Physio oder Athletiktrainer, leitet die neu gelesene Seite um (`redirect("/training")` bzw. `"/admin/monitoring"`). Damit wird `ZyklusAktionen` samt Satz ausgehängt. Der alte Tab steht dann ohne ein Wort auf B's Startseite. Dasselbe gilt, wenn `requireUser` beim Neulesen für B umleitet (Passwort, Einwilligung, Nickname, `/expired`). Abnahme 2 („Die Seite sagt es in einem Satz“) und das Overall goal („erfährt, warum nichts passiert ist“) gelten für diesen Fall nicht. Die device-Startdaten (drei Athletinnen) treffen ihn nicht. Daten sind nicht betroffen: Die Aktion hat vor jedem Zugriff abgesagt (Test B, „keine Tabelle angefasst“). · Trigger: Auf dem geteilten iPad meldet sich in Tab 2 ein Trainer oder ein Mitspieler an, und A tippt in Tab 1. · Fix: Entscheidung des Leads. Entweder als Grenze in Bericht und `docs/fehlerarchiv.md`-Zeile benennen (empfohlen, weil ein Satz über eine Umleitung hinweg einen eigenen Weg bräuchte, etwa `sessionStorage` oder einen Hinweis-Parameter am Ziel, und das ist mehr als diese Aufgabe), oder einen device-Schritt „B ist Trainer“ ergänzen, damit das Verhalten wenigstens gesehen ist. · Owner: lead (Benennen), frontend (falls gebaut) · Class: h — nichts wird geändert oder falsch angezeigt, es fehlt nur der erklärende Satz · In diff: yes
Class closed: n/a

Antworten auf die Punkte des Briefs und des Plans:
  - `zyklus/actions.ts`: Der Vergleich steht vor jedem Zugriff. In allen drei Aktionen (`:80-82`, `:159-161`, `:191-193`) kommt erst `requireUser()`, direkt danach `kontoDerSeitePasst(kontoId, me.id)`, dann Rolle und Geschlecht, dann erst Client und Tabellen. Geschrieben wird nur mit `me.id` (`:104,114,173,200,211`). `kontoId` kommt sonst nirgends vor. Hält.
  - Alle exportierten Aktionen: `addCustomSymptom` vergleicht nicht. Sie ist im Kopf benannt (`:125-126`), der Befund ath-za8o existiert (class:a, deferred), und Test C (`test-konto-der-seite.mjs:316-317`) wird bei jedem neuen Export rot. Andere Aufrufer der drei Aktionen gibt es nicht (grep `src`). Hält.
  - `expired/actions.ts`: Verhalten und Sätze unverändert. `kontoDerSeitePasst(geladenFuer, playerId)` unterscheidet sich von `!==` nur, wenn beide leer sind, und `playerId` ist nie leer (`sitzungAus` gibt eine leere Kennung als `fehler` zurück). `ANDERES_KONTO` bleibt der eigene Satz. `mitProtokollHinweis` ist Zeichen für Zeichen derselbe Text samt `console.error` (alt `expired/actions.ts:67-79` gegen neu `zuruecknehmen.ts:139-150`), der Aufruf `:105` ist unverändert. Hält.
  - `zuruecknehmen.ts`: `freigabeProtokollieren` ist der alte Block aus `zyklusFreigabeZuruecknehmen` mit `action` als Parameter, Wurf → `ProtokollFehlt(e, true, …)`, Fehler → `mussKlappen`-Ursache und `ohneAntwort`. Gelesen gegen `git show entwicklung:src/lib/cycle/zuruecknehmen.ts`. Der Pfad `revoke` für `/expired` ist unverändert. Hält.
  - Protokollfehler: Freigeben (`actions.ts:112-123`) und Entziehen (`:139-142`) melden `ok: true, hinweis: true` und laden neu. Ein Wurf beim Upsert oder Löschen fliegt weiter wie vorher. `CycleAccessManager` kippt bei `hinweis` (es ist `bestaetigt`), und der Hook zeigt den Satz in Bernstein (`useActionResult.ts:128-130`). Hält, mit Befund 2 (der Satz kann verdrängt werden).
  - `ZyklusAktionen`, zwei Aktionen gleichzeitig: Next schickt die Aktionen eines Tabs nacheinander, nicht gleichzeitig (Warteschlange, s. Befund 1). Wirkliche Überholung gibt es nur durch eine Navigation. Was dabei verdrängt werden kann: Befund 2. Eine Absage wird nie durch einen falschen Erfolg ersetzt: Jede weitere Aktion unter der fremden Sitzung wird selbst abgesagt, und ein stiller Erfolg setzt keine Meldung.
  - `veraltet`, was die Spielerin sieht, wenn die Antwort nach dem Wechsel kommt. Absage: Der Satz steht (über `run`), nichts kippt. Leere Antwort: kein Satz, nichts kippt. Praktisch nicht erreichbar, weil eine leere Antwort aus einer Umleitung kommt und die Seite dann ohnehin geht. Erfolg mit Hinweis: Der Satz steht auf der Seite des anderen Kontos (Befund 2, nur über eine Navigation erreichbar). Stiller Erfolg: nichts. `busy`/`saving` sind beim Wechsel schon frei (`CycleAccessManager.tsx:58-63`, `CycleVbgConsent.tsx:30-35`, `CycleSettings.tsx:40-48`, dort steht `kontoId` im Stand).
  - Absage und Neuladen, B mit und C ohne Verhütungsangabe: `ZyklusAktionen` steht in beiden Fällen an derselben Stelle (`page.tsx:134`, zweites Kind von `div`). Der Zustand bleibt also über `router.refresh()` erhalten. `CycleSettings` bleibt erstes Kind und setzt `open = initialUse == null` (C: Frage offen, ohne Vorauswahl, nirgends „Nein“). `loading.tsx` unter `/training` greift beim Neuladen nicht (Übergang, kein Fallback). `main.animate-rise` hält kein `transform` (`tailwind.config.ts:169-175`, `backwards`), `fixed` richtet sich also am Bildschirm aus. Aus dem Quelltext gelesen; den Beweis liefert device Schritt 3 und 5. Grenze: Befund 3.
  - `CycleAccessManager`, `granted` gegen `grants`: Ich habe keine Reihenfolge gefunden, die einen Schalter **dauerhaft** falsch lässt. Erfolg mit `revalidatePath`: Die Fortsetzung setzt `k` lokal, danach bringt der Baum `k` mit → gleich. „Keine Freigabe vorhanden.“ (ohne neuen Baum) löscht `k` lokal, und das ist der Stand des Servers. Wurf mit gespeicherter Änderung: Neuladen → `stand` ändert sich → angeglichen. Absage oder Fehler: nichts lokal, und der Stand ändert sich nicht. Zwei Antworten kommen nie in vertauschter Reihenfolge an (Warteschlange). Möglich ist ein kurzes Zurückspringen: Wird der Baum T1 der ersten Aktion erst nach der lokalen Änderung der zweiten übernommen, verliert Y für einen Augenblick seinen Stand, bis T2 kommt. Gesehen ist das nicht, es ist nur gelesen.
  - Geänderte Testerwartungen (Backend-Bericht 1-6): Jede ist im Plan gedeckt (Backend, Z. 38-39, „ändert sich bewusst“). Neu laden beim Hinweis ist eine Folge, die backend begründet, und `[]` → `["/training/zyklus"]` ist genauso scharf wie vorher. Die Liste in G16 hat jetzt einen Eintrag statt zwei. Der zweite („nicht/neu geladen“) kann nach dem Umbau nicht mehr rot werden, weil `revalidatePath` vor dem `return` steht. Das ist keine Lockerung. Sonst ist keine `chk`/`check`-Erwartung entfernt, nur das erste Argument ergänzt (Diff Zeile für Zeile gelesen).
  - Tests, jede neue Prüfung kann rot werden: `test-konto-der-seite.mjs` hat Gegenproben je Aufrufstelle (nicht gerufen, Kennung aus der Eingabe, nach dem ersten Schreiben in fünf Zweigen) und in der Regel (R1-R4). Jede verlangt das Rot an genannten Prüfungen (`:425`), und „Stelle genau einmal im Text“ (`:414`) fängt Gegenproben, die verrutscht sind. Die Reihenfolge „vor Rolle“ sichert die Prüfung `Spieler mit fremder Kennung: Absage „anderes Konto“` (`:303`). Eine Fassung, die nach der Rolle vergleicht, liefert dort „Nicht verfügbar.“. Das ist gelesen, nicht gelaufen.

Evidence:
  - Gelesen: Plan (f14f3e9), Bericht (critical 1, Backend, Frontend), der ganze Diff `src/`, die Test-Diffs von `test-zuruecknehmen.mjs`, `test-zyklus-zuruecknehmen-vorher.mjs` und `test-zugang-gesperrt.mjs`, `test-konto-der-seite.mjs` ganz, `useActionResult.ts`, `useFolgtProp.ts`, `Feedback.tsx` (`FesteMeldung`, `SchliessbareMeldung`), `training/layout.tsx`, `tailwind.config.ts:155-180`, `globals.css:575-600`, `next/dist/shared/lib/router/action-queue.js:25-154`, die Stellen `resolve(`/`redirectLocation` in `server-action-reducer.js`, `bd show ath-za8o`, `bd show ath-qlq`.
  - `node scripts/check.mjs konto-der-seite` → `GRUEN – tsc und 1 Testskripte (28.8 s)`.
  - `node scripts/check.mjs zuruecknehmen` → `GRUEN – tsc und 2 Testskripte (8.0 s)`.
  - grep der Aufrufer (`setCycleAccess|saveCycleSettings|setVbgExportConsent|useZyklusAktion|mitProtokollHinweis|freigabeProtokollieren` in `src`): nur die genannten Stellen.
  - Keine eigene Mutation. Die Mutationen, die der Plan als Sicherheitsargument nennt, sind die eingebauten Gegenproben, und sie laufen in den beiden grünen Läufen oben mit (`test-konto-der-seite.mjs:413-426`, `test-zuruecknehmen.mjs` G15-G26). Die Oberfläche hat keine Kontrolle, die eine Mutation treffen könnte (keine JSX-Tests). Ihre Zusagen sind oben gelesen und gehen an device.
  - Repo unberührt: `git status --untracked-files=all --short` → keine Ausgabe; `git rev-parse HEAD` = `87bf26b29f1d4913f31dc5eb80184d021467900f` = Kopf des Task-Branches.
  - Ladezeit: Am Lader der Seite ändert der Diff nichts (`page.tsx`: nur JSX und Props). Keine neue Abfrage, darum `zaehle.mjs` nicht gelaufen.

Hinweise für Beads (Lead):
  - ath-qlq: Unter `Files:` steht `CycleVbgConsent.tsx`. Die Regel „leere Antwort = unbekannt“ steht für die Zyklus-Seite jetzt in `src/components/cycle/ZyklusAktionen.tsx:98` (dieselbe Zeile wie `FreigabenZuruecknehmen.tsx:260`, also zweimal in Komponenten). Bekommt der Hook die Vorgabe, werden beide überflüssig. Die Datei nachtragen.
  - Befund 3 als h-Bead oder als Satz im Fehlerarchiv, je nach Entscheidung.

Not checked: das Aussehen von `FesteMeldung` auf dem iPhone (Abstand zur `AthleteNav`, ob die Meldung bei zwei Zeilen die letzte Karte verdeckt, Erreichbarkeit von ×), Safari im Hintergrund, ob Next nach dem Wechsel die Cookies der neuen Sitzung mitschickt (das sieht nur device). Nicht geprüft habe ich auch, ob React den Baum T1 vor der zweiten Antwort übernimmt (nur gelesen), `tages-actions.ts` (ath-za8o) und `next build` (frontend meldet grün). Ob die feste Meldung gewollt ist, habe ich nicht bewertet, das entscheidet HG.
Blocked tool calls: none

## Frontend report — ath-jmw3 (Durchgang 2, Befunde 1 und 2 der Diff-Prüfung Runde 1 bei 87bf26b)

Did:
- **Befund 1**, `src/components/cycle/CycleAccessManager.tsx`: `busy` ist jetzt ein `ReadonlySet<string>` statt eines einzelnen Werts.
  - Beim Tippen kommt nur der eigene Schlüssel hinzu (`setBusy((alt) => new Set(alt).add(k))`), nach der eigenen Antwort fliegt nur der eigene wieder raus. Beim Kontowechsel wird die Menge geleert (`setBusy(new Set())`).
  - Alle Leser fragen `busy.has(k)`: `disabled`, `aria-busy`, `opacity-60` am Schalter und `disabled` am „zurücknehmen“-Knopf der Nicht-mehr-in-der-Mannschaft-Liste.
  - Zusätzlich gibt `toggle` bei `busy.has(k)` sofort zurück. Ein wartender Schalter schickt dieselbe Richtung nicht noch einmal.
  - Antwort `veraltet`: `toggle` kehrt zurück, bevor es `busy` anfasst. Der Schlüssel könnte im neuen Konto schon wieder warten (gleiche Person, gleiche Kategorie), und das gehört der neuen Anfrage.
  - Sichtbare Nebenwirkung: Der „zurücknehmen“-Knopf in der Fremden-Liste hatte bisher kein `aria-busy` und kein Dämpfen, er hat jetzt beides, wie der Schalter. Vorher war er nur `disabled`.
- **Befund 2**, `src/components/cycle/ZyklusAktionen.tsx`: Der Rahmen merkt sich jeden Hinweis selbst.
  - `ZyklusAktionen` hält `hinweise: {konto, text}[]`. `useZyklusAktion` schreibt einen Erfolg mit Hinweis über `merkeHinweis(konto, text)` hinein (`hatHinweis(res) && res.message`, nach dem Prüfen auf `veraltet` und auf die leere Antwort). Nur das × der Zeile nimmt ihn weg. Ein neuer Tipp und eine spätere Antwort rühren ihn nicht an.
  - Der Hinweis des Hooks (`useActionResult` setzt ihn zusätzlich in seine eine Meldung) wird nicht mehr gezeigt: `hookAbsage = hookMeldung && !hookMeldung.hinweis ? hookMeldung : null`. Sonst stünde derselbe Satz zweimal da, und der des Hooks verschwände beim nächsten Tipp ohnehin.
  - Gleiche Sätze stehen nur einmal da. Der Satz nennt weder Person noch Kategorie („Freigegeben. Der Protokolleintrag dazu fehlt …“), zwei gleiche wüssten nicht mehr als einer. Es gibt höchstens vier verschiedene Sätze (Freigegeben/Freigabe entzogen, mal „fehlt“, mal „unbekannt“), die Menge ist also von selbst begrenzt.
  - **Was zugleich zu sehen ist** (neue Komponente `MeldungenAmRand`, untereinander, jede Zeile mit eigenem ×, von oben nach unten): (1) die gemerkten Hinweise in Bernstein; (2) die Meldung des Hooks, wenn sie keine Hinweis ist (Absage oder Wurf, rot); (3) „Ergebnis unbekannt. Bitte prüfen.“ nach einer leeren Antwort (rot). Früher lag (3) hinter (2) (`hookMeldung ?? unbekannt`) und war unlesbar. Hinweis und spätere Absage oder „Ergebnis unbekannt“ sind also beide lesbar. Jedes × schließt nur seine eigene Zeile (`reset()` für die des Hooks, `setUnbekannt(false)`, Hinweis nach Text).
  - Die Hülle ist die von `FesteMeldung` (fest unten, Mitte, `z-[60]`, Safe-Area), in der jetzt eine Spalte steht (`flex-col gap-1`), jede Zeile als `bg-bg-card p-1 shadow-card` mit `SchliessbareMeldung`. Bei einer einzelnen Meldung ist das Bild dasselbe wie vorher. Der Abstand unter der Karte (`h-16` vorher) ist jetzt `Zeilen × 4 rem` (geschätzt, ungemessen).
  - **Konto und späte Antwort:**
    - Ein Hinweis gehört zu dem Konto, für das die Seite beim Tippen gelesen hat. Jeder Aufruf von `useZyklusAktion` schreibt beim Zeichnen das aktuelle Konto in eine Referenz des Rahmens (`kontoJetzt`). `MeldungenAmRand` zeigt nur Hinweise mit diesem Konto. Die Komponente steht **nach** `{children}`, damit beim Zeichnen alle Kinder die Referenz schon gesetzt haben (stünde sie im Rumpf von `ZyklusAktionen`, wäre es der Wert davor, und der Hinweis des alten Kontos stünde einen Zeichenzug lang beim neuen).
    - Eine Antwort mit Hinweis, die erst nach dem Wechsel eintrifft (`veraltet`), wird nicht gemerkt und ihr Hinweis nicht gezeigt. Sie ist die einzige Hinweis-Antwort, die verloren geht: Die Spielerin, die getippt hat, erfährt dann nicht, dass der Protokolleintrag fehlt, weil die Seite inzwischen dem anderen Konto gehört. Ein Satz „für das vorige Konto“ bräuchte eine Zeile Text, die nicht in meinem Auftrag steht. Das ist eine Grenze, die der Lead benennen oder entscheiden muss.
    - Eine **Absage** nach dem Wechsel bleibt wie vorher: Der Hook zeigt sie, sie erklärt den Wechsel.
    - Beim Merken werden Hinweise eines anderen Kontos endgültig verworfen. Wechselt die Seite A → B → A und kam dazwischen kein neuer Hinweis, taucht der von A wieder auf (er gehört ja zu A). Das ist gelesen, nicht gesehen.

Why:
- Befund 1: Seit der Schalter nicht mehr optimistisch ist, trägt `busy` die Zusage „bis zur Bestätigung gesperrt“ (Plan c1-6) für jeden wartenden Schalter, und Next reiht die Aktionen eines Tabs nacheinander ein (Befund 1, `action-queue.js`). Eine Menge ist die kleinste Form, die der Befund nennt.
- Befund 2: Gewählt habe ich die kleinste Form des Befunds: Hinweis nur durch × entfernen. Das ging nicht allein in `ZyklusAktionen` über den Hook (`run` setzt `setMsg(null)` bei jedem Start, und `useActionResult.ts` bleibt unverändert, ath-qlq), also hält der Rahmen die Hinweise selbst. Die Regel gilt damit nur für die Zyklus-Seite; die anderen `still`-Aufrufer des Hooks haben sie nicht (Befund nennt das, gehört zu ath-qlq/`group:fehler-melden`).
- Mehrere Zeilen statt einer: Nur so sind Hinweis und spätere Absage beide lesbar. `FesteMeldung` fasst nur eine. Ich habe sie nicht geändert (`Feedback.tsx` gehört nicht zu diesem Durchgang) und ihre Hülle in `MeldungenAmRand` nachgebaut, mit Kommentar. Das ist eine zweite Fassung derselben drei Klassenzeilen (Satz 1). Ob `FesteMeldung` eine Liste bekommen soll, damit die Hülle nur einmal steht, entscheidet der Lead.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- `node scripts/check.mjs -q` → `GRUEN – tsc und 146 Testskripte (385.7 s)`.
- `npx next build` → `✓ Compiled successfully`, `✓ Generating static pages (72/72)`. Route `/training/zyklus`: 4.84 kB, First Load JS 103 kB (im ersten Durchgang 4.37 kB und 102 kB, +0.47 kB und +1 kB, gelesen aus den beiden Ausgaben, nicht gerechnet auf mehr Stellen). `next lint` nicht gelaufen (keine ESLint-Konfiguration im Repo, wie im ersten Durchgang).
- Keine Mutation und kein Test, der die Änderungen kennt: Die Testskripte kompilieren kein JSX. Nicht bewiesen sind also alle vier Zusagen dieses Durchgangs: zwei wartende Schalter bleiben beide gesperrt, ein Hinweis überlebt einen neuen Tipp, Hinweis und Absage stehen beide da, der Hinweis des alten Kontos steht nicht beim neuen. Sie sind nur gelesen und gehen an den device-Durchgang. Vorschlag für device (Lead entscheidet): zwei Schalter kurz nacheinander tippen (langsames Netz); Freigabe mit gescheitertem Protokoll, danach eine zweite Aktion; dieselbe, dann Kontowechsel im zweiten Tab.

Questions raised: none

Blockers: none

Blocked tool calls: none. Zur Kenntnis: Beim Bearbeiten hatte ich einen Edit mit nicht vorhandenem Text abgesetzt (Tippfehler von mir), das Werkzeug hat ihn mit „String to replace not found“ abgewiesen, nichts wurde geändert. Danach den richtigen abgesetzt.

Not checked:
- Aussehen und Abstand mehrerer Zeilen am unteren Rand auf dem iPhone (Abstandhalter `Zeilen × 4 rem` geschätzt; ob die oberste Zeile bei drei Zeilen noch die letzte Karte verdeckt), Erreichbarkeit der ×, Verhältnis zur `AthleteNav` (z-30 unter der Meldung bei z-60).
- Die Reihenfolge „Kinder zeichnen vor `MeldungenAmRand`“ ist die Annahme hinter dem Konto-Filter. Sie folgt aus der Reihenfolge der Kinder im Baum, ich habe sie nicht gemessen.
- Dass die Antwort einer eingereihten zweiten Aktion wirklich nach der ersten eintrifft (Befund 1 nennt die Warteschlange, ich habe sie nicht ausgeführt).

Gefunden, nicht angefasst:
- `Toggle` ist weiterhin eine Komponente im Rumpf von `CycleAccessManager` (neuer Typ je Zeichnen, Fokus geht verloren); aus dem ersten Durchgang bekannt, Klasse h, Bereich ath-kks.
- Befund 3 ist nach der Entscheidung des Leads nicht gebaut.

Leftovers: geändert nur `src/components/cycle/CycleAccessManager.tsx` und `src/components/cycle/ZyklusAktionen.tsx` (`git status --short` zeigt nur diese zwei). Keine neue Datei. Die Build-Dateien in `.next/` liegen wie nach jedem Build da, nicht von mir entfernt.

## Device check — ath-jmw3
Checking: 21c8475 (old code, Gegenprobe vor dem Fix), round 0, lanes web on iPhone 12 viewport (390×844, mobile) at http://localhost:3112
Verdict: match
Steps:
  - web 1. Als A (demo_alina.krause81) anmelden, /training/zyklus öffnen → erwartet: A's Schalter, genau einer an · sah: Freigaben „Lokal Athletiktrainer / Athletiktrainer“ Detaildaten aria-pressed=true, Kontrazeptiva und Insights false; „Lokal Physio / Physio“ alle drei false; VBG „nicht freigegeben“ · match · tree: Schritt 1 Snapshot im Lauf (Zyklus-Seite, Abschnitt Freigaben) (screenshot device-0-web-1.png, scratch only)
  - web 2. Tab 2 (gleiches Profil): fetch /auth/signout ohne Abmelde-Knopf → erwartet 200 · sah: 200. Danach /login direkt geöffnet, als B (demo_anna.frei74) angemeldet → erwartet B's Startseite · sah: /training, Überschrift „Morgen-Check“, „Heute“ mit Training 17:30 und 19:00, Navigation Start/Leistung/Zyklus/Freunde/Profil · match · tree: Snapshot Tab 2 nach Anmeldung (kein Screenshot angelegt)
  - web 2. Tab 1 nach dem Signout ohne Neuladen → erwartet: bleibt unberührt · sah: URL weiterhin /training/zyklus, Schalter unverändert, kein Umleiten, kein Wechsel auf Anmeldung, kein Signout-Hinweis · match
  - web 3. Tab 1 ohne Neuladen: Zustand vor dem Tippen → erwartet: A's Stand · sah: wie Schritt 1 (Lokal Athletiktrainer Detaildaten an, übrige aus) · match · screenshot device-0-web-3-vor-tap.png
  - web 3. Tab 1: Insights bei Athletiktrainer (aus) angetippt → erwartet: keine Ablehnung, Schalter geht an · sah: Schalter direkt disabled (Wartezustand), danach aria-pressed=true; Freigabe-Zeile zeigt Insights an; keine Meldung, keine Umleitung, kein Neuladen; die Insights-Liste und die Zyklus×Wellness-Tabelle wurden neu gerechnet (Werte verändert) · match · screenshot device-0-web-3a-nach-tap.png
  - web 3. Tab 1, etwa 5 Sekunden nach dem Tippen → erwartet: Schalter bleibt an, keine Meldung · sah: Insights Athletiktrainer aria-pressed=true, enabled; Detaildaten an; Kontrazeptiva aus; Lokal Physio unverändert aus; keine Meldung „anderes Konto“, kein „Ergebnis unbekannt“; „nicht freigegeben“ beim VBG unverändert · match · tree: Snapshot Tab 1 ~5 s nach dem Tippen (screenshot device-0-web-3b-fuenf-sek.png)
  - web 4. Entziehen, VBG-Schalter, Verhütung → not run (Pass auf Schritte 1 bis 3 begrenzt)
  - web 5. C → not run
  - web 6. A-Cookies lose, ohne Anmeldung tippen → not run
  - web 7. B Freigabe setzen und entziehen → not run

Pending lanes: android, ios — none yet (epic ath-9oj); web steps 4 to 7 not run in this pass by brief.
Blocked tool calls: `scripts/device-sign-in.sh` für A auf dem Standard-Browserprofil ging nicht, weil die Seite schon auf /training stand (Sitzung eines früheren Kontos, Herkunft unbekannt) → Helper verweigerte den Lauf (browser_expected_url_mismatch); ich habe den Tab in ein eigens angelegtes isoliertes Browserprofil „ath-jmw3-device-0“ (id 6943fd7c-6351-488e-a604-c09328624b4) umgehängt und dort neu angemeldet. Kein Cookie oder Token gelesen. Nicht geschlossen: das Profil „ath-jmw3-device-0“ bleibt bei Orca bestehen (Aufräumen durch den Lead).

Notes for the lead:
  - Die Tree-Dateien (.ax) sind nicht als eigene Dateien abgelegt; die Ergebnisse stehen oben, je Schritt mit Snapshot-Angabe.
  - Der Befund bei Schritt 3 gilt für den Stand 21c8475: der Tipp auf A's Seite wurde ohne Ablehnung als erfolgreich angezeigt, obwohl die Sitzung B gehört. Der Datenbankstand von A und B ist nicht von mir geprüft, das liest der Lead.
  - Der Dev-Server (Port 3112) ist gestoppt, Tabs 1 und 2 sind geschlossen. Das Gerät ist nicht gesondert freigegeben (web-Lane hat keinen Emulator-Helfer).

## Critical review — ath-jmw3
Reviewing: diff at de24814 (`git diff 87bf26b..de24814`, `CycleAccessManager.tsx`, `ZyklusAktionen.tsx`), depth deep, round 2
Verdict: concerns (keine Klasse a, nichts blockiert; zwei h-Befunde im Diff)
Findings:
  - `src/components/cycle/ZyklusAktionen.tsx:51-56,98` (mit `src/components/useActionResult.ts:113,125,129,148`) — Problem: Der Kommentar sagt, dass Hinweis, Absage und „Ergebnis unbekannt“ zugleich zu sehen sind, jedes mit eigenem ×. Für die Absage gilt das nur, solange kein Hinweis nach ihr kommt. Die Absage (oder „Ergebnis unbekannt“ nach einem Wurf) liegt weiter im einen Platz des Hooks. Kommt danach eine eingereihte Antwort mit Hinweis, überschreibt `run` diesen Platz mit dem Hinweis (`useActionResult.ts:129`). `hookAbsage` blendet ihn aus (Z. 98), weil er `hinweis` trägt. Die Absage verschwindet also ohne ×, und nichts zeigt sie wieder. Der Hinweis selbst steht richtig in `hinweise`. In der anderen Reihenfolge ist alles lesbar: Hinweis, dann Absage oder Wurf; Hinweis, dann leere Antwort; Absage und leere Antwort eingereiht in beliebiger Reihenfolge. · Trigger: X und Y kurz nacheinander tippen. X wirft (Netz kurz weg, `action-queue.js:74-76` startet Y trotzdem), Y wird gespeichert, aber der Protokolleintrag scheitert. Dann ist „Ergebnis unbekannt“ zu X weg, und nur der Hinweis zu Y steht da. „Anderes Konto“ ist so nicht zu verlieren: Nach dieser Absage wird jede weitere Aktion unter derselben fremden Sitzung ebenfalls abgesagt, und einen Hinweis gibt es nur nach einem Erfolg. · Fix: Am kleinsten ist es, die Grenze im Kommentar Z. 51-56 und im Bericht zu nennen: Eine Absage, auf die ein Hinweis folgt, ersetzt der Hook. Wer sie retten will, lässt `ausfuehren` bei `!res.ok` den Satz selbst im Rahmen merken, wie `hinweise` (leere `message` → `ERGEBNIS_UNBEKANNT`), und zeigt `hookMeldung` gar nicht mehr. · Owner: frontend (Kommentar oder Bau), lead (Grenze benennen) · Class: h — kein falscher Stand auf dem Schirm, denn Wurf und Absage lesen neu (`useActionResult.ts:127,150`) und die Schalter zeigen den gespeicherten Stand; es fehlt ein Satz in einer Folge aus zwei seltenen Fehlern, dieselbe Klasse wie Befund 2 aus Runde 1 · In diff: yes
  - `src/components/cycle/CycleAccessManager.tsx:80-85` (mit `ZyklusAktionen.tsx:184-185,197`) — Problem: `veraltet` vergleicht die Kennung, nicht die Anzeige. Wechselt die Seite während einer laufenden Anfrage zweimal (A → B → A), ist die alte Antwort nicht `veraltet`, denn `kontoJetzt.current === konto` ist wieder A. Die Menge wurde bei beiden Wechseln geleert (Z. 61-66). Tippt die Spielerin denselben Schalter nach der Rückkehr zu A noch einmal, wartet ein zweiter Schlüssel `k`. Die alte Antwort nimmt ihn dann weg (Z. 81-85). Damit ist der Schalter frei, solange die neue Anfrage noch läuft, also genau die Folge von Befund 1 aus Runde 1. Dauerhaft hängt kein Schlüssel (s. Evidence). · Trigger: Nur eine Navigation überholt die Warteschlange (`action-queue.js:121-135`). Nötig sind also zwei Kontowechsel samt Navigation in die Zyklus-Seite, während eine einzige Freigabe-Anfrage läuft. · Fix: benennen genügt. Wer es baut, vergleicht in `useZyklusAktion` einen Zähler, der bei jedem Wechsel von `kontoId` steigt, statt der Kennung selbst. · Owner: lead (benennen), frontend (falls gebaut) · Class: h — erreichbar nur über eine konstruierte Folge von zwei Wechseln, und die Folge ist höchstens ein doppelter Protokolleintrag `grant`, kein falscher Stand · In diff: yes (das Wegnehmen des Schlüssels ist neu, der Vergleich stammt aus Runde 1)
Class closed: n/a — Runde 1 hat keine Kontrolle (Test oder Wächter) bemängelt. Die Zusagen dieses Durchgangs prüft keine Kontrolle, weil die Testskripte kein JSX kompilieren. Sie sind gelesen und gehen an device (Vorschläge des Frontend-Berichts, Z. 431).

Antworten auf die Punkte des Briefs:
  - **Befund 1, jeder wartende Schalter bleibt bis zu seiner eigenen Antwort gesperrt.** Hält, bis auf den zweiten h-Befund. `toggle` fügt nur `k` hinzu (Z. 75) und nimmt nur `k` weg (Z. 81-85). Jeder Leser fragt `busy.has(k)`: Schalter Z. 109, 112, 117, Fremden-Knopf Z. 184, 187, 189 (per grep, kein Leser von `busy ===` übrig). So endet jeder Ausgang:
    - Erfolg und Absage: Schlüssel weg.
    - Wurf: `run` fängt ihn (`useActionResult.ts:143-160`) und liefert `{ok:false, message:""}`, daraus wird `abgesagt` und der Schlüssel ist weg.
    - Netzfehler der Warteschlange: `reject` (`action-queue.js:74-76`) landet im selben `catch`.
    - Umleitung aus der Aktion (`requireUser` → `redirect`, `src/lib/auth.ts:23-82`): `server-action-reducer.js:110-115` löst mit `actionResult` = `undefined` auf und wirft nicht. Daraus wird die leere Antwort, `unbekannt`, Schlüssel weg. Zudem verlässt die Seite die Route.
    - `isNextControlFlow`-Weiterwurf (`useActionResult.ts:145`): kommt bei Server-Aktionen in Next 14.2 nicht beim Aufrufer an, siehe Umleitung.
    - Kontowechsel: `veraltet` kehrt zurück, ohne die Menge anzufassen. Geleert wird sie in demselben Zeichnen von `CycleAccessManager`, das auch die Referenz des Hooks auf das neue Konto setzt (Z. 41 → `ZyklusAktionen.tsx:185` und Z. 61-66). Referenz und Leeren gehen also im selben Commit ein.
    - Eine neue Anfrage auf denselben Schlüssel nach dem Wechsel behält ihren Schlüssel (Kommentar Z. 77-79 stimmt).
    - Kann ein Schlüssel für immer bleiben? Nur wenn `await ausfuehren` nie zurückkehrt oder `veraltet` ohne Leeren eintritt. Ersteres nicht: Eine von einer Navigation verworfene Aktion löst ihr eigenes Promise trotzdem auf (`server-action-reducer.js:115/174`, `discarded` unterdrückt nur den Router-Zustand, `action-queue.js:61-63`). Letzteres nur vorübergehend, siehe die Referenz unten.
    - `if (busy.has(k)) return` (Z. 73) liest den Stand des Zeichnens. React 18 zeichnet nach einem Klick synchron neu, bevor der nächste Klick verarbeitet wird, und dann ist der Knopf ohnehin `disabled`.
  - **Befund 2, der Hinweis überlebt neue Tipps und spätere Antworten.** Hält.
    - Ein neuer Tipp leert nur den Platz des Hooks (`run` → `setMsg(null)`) und `unbekannt` (Z. 195). `hinweise` ist eigener Zustand des Rahmens, und nur `onHinweisClose` (×) entfernt daraus (Z. 111).
    - Eine spätere Antwort desselben Kontos hängt an (Z. 87-90), ein gleicher Satz bleibt einer. Verschiedene Sätze gibt es genau 4: zwei Anfänge (`actions.ts:122` „Freigegeben.“, `:141` „Freigabe entzogen.“) mal zwei Endungen (`zuruecknehmen.ts:145-147`). Gezählt, nicht geschätzt.
    - Weg ist der Hinweis nur durch ×, beim Kontowechsel (ausgeblendet, endgültig verworfen, wenn das andere Konto einen Hinweis bekommt) oder bei `veraltet` (Grenze des Leads).
    - Zugleich lesbar sind: Hinweis + Absage, Hinweis + „unbekannt“, eingereiht Absage + „unbekannt“ in beiden Reihenfolgen. Nicht lesbar: Absage oder Wurf, gefolgt von einem Hinweis (erster Befund).
    - Ein neuer Tipp leert Absage und „Ergebnis unbekannt“. Das ist die Regel des Hooks („bis die nächste Aktion startet“, `Feedback.tsx:48-50`), Runde 1 hat es nicht bemängelt, und beide lesen vorher neu. Kein Befund.
  - **Der Konto-Filter (`kontoJetzt`, beim Zeichnen geschrieben, nach den Kindern gelesen).** Hält in jeder Folge, die einen Commit erreicht.
    - `MeldungenAmRand` hat weder Zustand noch Kontext und kein `memo`. Es zeichnet genau dann, wenn `ZyklusAktionen` zeichnet, und immer als Geschwister nach `{children}`. React geht in die Tiefe: Der Teilbaum der Kinder ist fertig, bevor `MeldungenAmRand` beginnt.
    - Ein neues Konto kommt nur über neue Kind-Elemente aus dem Server-Baum. Die sind eine neue Prop von `ZyklusAktionen`, also zeichnen in diesem Durchgang erst die Kinder (sie schreiben das neue Konto) und dann `MeldungenAmRand`. Kein Aufblitzen.
    - Zeichnet `ZyklusAktionen` nur wegen eigenen Zustands (`hinweise`, `unbekannt`, Hook), bleiben die Kinder stehen (gleiche Elemente). Die Referenz behält dann den Wert des letzten Zeichnens, und das ist das angezeigte Konto.
    - Zeichnet ein Kind nur wegen eigenen Zustands, schreibt es dieselbe Kennung.
    - Konto C: `CycleSettings` ist erstes Kind (`page.tsx:135`), immer gezeichnet, ohne `memo` (`CycleSettings.tsx:19`), und schreibt C. Hinweise von A werden ausgefiltert.
    - Zusätzlich: Wird `CycleAccessManager` bei C ausgehängt, bleibt die Referenz seines Hooks auf A stehen. Eine späte Antwort mit Hinweis ist dort also NICHT `veraltet` und wird als A gemerkt (Z. 204). Sie wird trotzdem nicht gezeigt, weil `rahmen.kontoJetzt` C ist. Der Filter fängt hier ab, was `veraltet` durchlässt.
    - Kann der Hinweis des alten Kontos beim neuen stehen? Nein. Dafür müsste die Referenz hinter dem angezeigten Baum zurückliegen. Ein Commit setzt aber das Zeichnen voraus, das sie geschrieben hat.
    - Kann der Hinweis des richtigen Kontos fehlen? Nur vorübergehend. Schreiben beim Zeichnen ist gegen die Regeln von React. Ein Übergangs-Zeichnen (`router.refresh()` läuft in `startTransition`, `action-queue.js:99`), das abgebrochen wird, lässt in der Referenz schon B stehen, während noch A angezeigt wird. Ein dringendes Update (etwa ein ×) in dieser Lücke blendet dann A's Hinweis aus. Kurz darauf wird B übernommen, und dort ist er ohnehin ausgeblendet. Das ist nicht zu sehen und nach Lesart kein Befund. Dasselbe gilt für die Referenz des Hooks seit Runde 1. Gebaut ist es unter React 18.3 ohne React Compiler (`package.json:20`, `next.config.js` ohne `reactCompiler`). Mit Compiler gälte das nicht mehr.
  - **Die Absage „anderes Konto“ überlebt das Neuladen weiter.** Hält. `ZyklusAktionen` steht unverändert an `page.tsx:134`, der Hook samt Platz bleibt erhalten. `MeldungenAmRand` ist ein neues Geschwister nach `{children}`, der Platz der Kinder (erstes Kind des Providers) ist unverändert, es wird also nichts neu eingehängt. `hookAbsage` wird nicht nach Konto gefiltert und steht bei B wie bei C. Entfernt wird sie nur durch × (`reset`), einen neuen Tipp (`run`) oder eine spätere Antwort desselben Hooks (erster Befund). Die Umleitung zu einer anderen Startseite bleibt die benannte Grenze ath-0pxn.

Evidence:
  - Gelesen: der ganze Diff `87bf26b..de24814`, beide Dateien bei de24814 vollständig, `useActionResult.ts` ganz, `Feedback.tsx:33-96` (`hatHinweis`, `SchliessbareMeldung`, `FesteMeldung`), `page.tsx:120-178`, `src/lib/auth.ts` (Umleitungen in `requireUser`), `zuruecknehmen.ts:125-150`, `actions.ts` (Hinweis-Stellen), `node_modules/next/dist/shared/lib/router/action-queue.js:25-149`, `server-action-reducer.js` (Stellen `resolve(`/`reject(`/`redirectLocation`), Plan `### Critical`, Bericht ab Z. 363 (critical 1, Frontend Durchgang 2).
  - grep der Aufrufer von `useZyklusAktion`: `CycleSettings.tsx:29`, `CycleVbgConsent.tsx:26`, `CycleAccessManager.tsx:41`, keine weiteren. grep `busy` in `CycleAccessManager.tsx`: nur `has`/`add`/`delete`/`new Set`.
  - Nicht gelaufen: `check.mjs`, `tsc`. Keiner der Befunde lässt sich damit bestätigen (kein JSX in den Testskripten). Frontend meldet `tsc` Exit 0, `check.mjs -q` GRUEN (146 Skripte) und `next build` grün. Das habe ich nicht nachgeprüft.
  - Keine Mutation: Im Diff gibt es keine Kontrolle, auf die eine zielen könnte.
  - Repo unberührt: `git status --untracked-files=all --short` → keine Ausgabe. `git rev-parse HEAD` = `de248143510c281327c50529bd6df4933a41362a`.

Hinweise für den Lead:
  - Die Fremden-Liste hat jetzt `aria-busy` und `opacity-60` (sichtbare Nebenwirkung, im Frontend-Bericht genannt). Das ist ein device-Blick, kein Befund.
  - Der Abstandhalter `Zeilen × 4 rem` ist geschätzt, und bei bis zu 6 Zeilen (4 Hinweise + Absage + „unbekannt“) deckt die Liste einen großen Teil des iPhone-Bildschirms. Mit `z-[60]` liegt sie über der `AthleteNav`. Beides kann nur device sehen.
  - Die Hülle von `FesteMeldung` steht jetzt zweimal (`Feedback.tsx:90-91` und `ZyklusAktionen.tsx:162-165`). Der Frontend-Bericht nennt das. Ob daraus ein h-Bead wird (eine Liste in `FesteMeldung`), entscheidet der Lead.

Not checked: das Aussehen mehrerer Zeilen am unteren Rand, die Erreichbarkeit der ×, ob eingereihte Antworten wirklich in Reihenfolge eintreffen (nur aus `action-queue.js` gelesen), das Verhalten bei abgebrochenen Übergängen in React (nur gelesen, nicht ausgelöst), `CycleSettings.tsx` und `CycleVbgConsent.tsx` (nicht im Diff dieser Runde), `next build` und `lint`.
Blocked tool calls: none

## Device check — ath-jmw3
Checking: de24814, round 1, lanes web on iPhone 12 viewport (390 x 844, Orca `set device`), app port 3111 from this worktree, normal tabs in browser profile ath-jmw3-device-0 (two tabs: tab 1 = the cycle page, tab 2 = account switching)
Verdict: match (steps 1 to 10 run; step 5 and step 8 with the limits noted below; no mismatch seen)
Steps:
  - web 1. Sign in as A (demo_alina.krause81, via the sign-in helper), open /training/zyklus → expected A's switches, exactly one on · saw Athletiktrainer Detaildaten on (aria-pressed true), the other five off, Kontrazeptiva "Nein" · match · /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-jmw3-g1/device/device-web-1.ax.txt (screenshot device-web-1.png, scratch only)
  - web 2. Switch to B in tab 2 (signout request 200, then sign in B demo_anna.frei74) → B's start page · saw /training with the Morgen-Check and the week list · match · device-web-2.ax.txt (screenshot device-web-2.png)
  - web 3. Tab 1 without reload, tap an OFF permission (Athletiktrainer Kontrazeptiva) → refusal sentence "Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.", fixed at the bottom above the navigation bar; the tapped switch never on; B's switches all off; sentence still there after 10 s; × (44 x 44 px) closes it · saw exactly that; the sentence fully readable in the screenshot; × closed it · match · device-web-3.ax.txt (reconstructed from click result and eval reads, see Notes; screenshot device-web-3.png)
  - web 4a. Reset to A, Switch to B, tab 1 revoke A's ON permission (Detaildaten) → refusal sentence, switches all off, no "Gespeichert" · saw refusal, switches all off, no "Gespeichert" · match · device-web-4a.ax.txt (screenshot device-web-4a.png)
  - web 4b. Reset to A, Switch to B, tab 1 tap the VBG button → refusal sentence, no "Gespeichert", VBG badge still "nicht freigegeben" · saw refusal, no "Gespeichert", badge "nicht freigegeben" · match · device-web-4b.ax.txt (screenshot device-web-4b.png)
  - web 4c. Reset to A, Switch to B, tab 1 "Ändern" on the contraceptive card, Ja, method Kombinierte Pille, Speichern → refusal sentence, no "Gespeichert", card still "Nein" · saw refusal, no "Gespeichert", card "Nein" · match · device-web-4c.ax.txt (screenshot device-web-4c.png)
  - web 5. Reset to A, tab 2 signed out with nobody signed in, tap an OFF permission in tab 1 → expected the switch does not turn, nothing says it was granted, say what appears · saw the alert "Ergebnis unbekannt. Bitte prüfen." in the click result; on the next read tab 1 showed the sign-in page (Benutzername, Passwort, Anmelden) at the URL /training/zyklus · match on "nothing says granted" (no "Freigegeben" or "Gespeichert" text); switch state not measured before the page changed to sign-in · device-web-5.ax.txt (screenshot device-web-5.png)
  - web 6. Sign in B, /training/zyklus, turn Athletiktrainer Kontrazeptiva on → reload: on; turn off → reload: off; no refusal · saw on after reload (aria-pressed true), off after reload (false); no alert at any point · match · device-web-6.ax.txt
  - web 7. As B, VBG on, then off (Freigabe widerrufen) → badge follows after each confirmation · saw badge "freigegeben" with button "Freigabe widerrufen" after on (screenshot device-web-7-on.png), badge "nicht freigegeben" after off (device-web-7-off.png) · match · device-web-7.ax.txt
  - web 8. As B, two permissions one after the other (Athletiktrainer Detaildaten, then Athletiktrainer Kontrazeptiva) → each waits disabled until its own answer; both on; reload: both on; then both off · saw each tap show "[disabled]" in its own click result; reload both true; after cleanup reload both false · match with limit: the second tap was sent after the first had settled, not while the first was still in flight (a stale-ref error on the first try of the second tap, no tap sent) · device-web-8.ax.txt
  - web 9. (after the lead's answer: C set, log fault on A) Sign in A, turn Athletiktrainer Kontrazeptiva on → turns on and an amber sentence "Freigegeben. Der Protokolleintrag dazu fehlt (Protokoll nicht gespeichert)." · saw both; second tap Physio Detaildaten on, amber sentence still there; × closed it, no status or alert element left · match · device-web-9.ax.txt (screenshot device-web-9a.png)
  - web 10. Turn Athletiktrainer/Physio Insights on so the amber sentence stands (Physio Insights tapped). Switch to C (demo_romy.bauer73, --rolle athlet) in tab 2. Tab 1 tap a permission → refusal sentence readable; contraceptive question open, neither Ja nor Nein preselected, Speichern disabled; no switches; no VBG card; amber sentence of A not shown · saw exactly that (screenshot device-web-10.png, tree device-web-10.ax.txt) · match
Pending lanes: none
Blocked tool calls: none (no permission or hook refusal in this pass). Tool errors that were retried and not blocks: browser_stale_ref on several taps (refs re-keyed after the page updated; a fresh snapshot was taken and the tap repeated); browser_expected_url_mismatch at the first sign-in attempt (the profile still held a session from an earlier pass; ended with the signout request, then the helper signed in).

Notes for the lead:
- Tree files: the record is `orca snapshot` output. Snapshot text was saved in abridged form for the page body (the Zyklus insights, the table and the unchanged blocks are cut and marked as such in each file). Steps 3, 6, 7, 8 and 9 have no snapshot taken at that moment; their files are reconstructed from click results, eval reads of aria-pressed and alert text, and screenshots, and each file says so. Step 10 has a full snapshot. Screenshots are scratch only.
- Observation at step 3 and 4: after the refusal the cycle page's insights and the wellness table showed different numbers than before the refusal (for example "Frühe Follikelphasen" 10.6 changed to 10.3, and the Insights list changed to Kopfschmerzen/Wassereinlagerungen), which matches a refresh that loaded B's data. The summary numbers of "Dein Zyklus" (10, 28, 28) did not change. Not judged further.
- Step 5: the switch state directly after the tap was not read before the page moved to sign-in, so "the switch does not turn" is not measured, only that no "Freigegeben" or "Gespeichert" text appeared.
- Step 8 is not a true simultaneous double tap.
- The measurement after step 8: `node scripts/ui/pruefe.mjs --basis http://localhost:3111 --rolle athletin --seite /training/zyklus` (verbatim):
  ## athletin (Start /training, 1 Seiten)
  seite | geraet | ueberlauf | ausserhalb | abgeschnitten | ueberlappung | tippflaeche | kleinschrift | axe | js-fehler
  /training/zyklus | iphone-15 | 0 | 0 | 0 | 0 | 9 | 5 | 20 | 0
  /training/zyklus | iphone-se | 0 | 0 | 0 | 0 | 9 | 5 | – | 0
  /training/zyklus | pixel | 0 | 0 | 0 | 0 | 9 | 5 | – | 0
  Bericht: .lokal/ui/bericht.json (written into this worktree by the script; not removed by me).
- Stack state: the local stack was not touched by me. The sign-in helper and the app ran against it; accounts A, B, C were used as the brief names. The stale tab profile session at the start was ended by a signout request, not by any database command.
- Cleanup: dev server on 3111 stopped (background task b8deh47av); both tabs closed; no emulator involved (web lane). Files I created in the worktree: `.lokal/ui/bericht.json` (from the measurement script). No other files written in the worktree.

## Device check — ath-jmw3
Checking: de24814, round 2, lanes web on iPhone 12 viewport (390 x 844, Orca `set device --name "iPhone 12"`) on app port 3111 from this worktree, normal tabs in browser profile ath-jmw3-device-0 (tab 1 = the cycle page, tab 2 = account switching)
Verdict: match (M1, M2 and M3 run; no mismatch seen)
Steps:
  - web M1. As B on /training/zyklus, all six switches off, recorder with taps 0,1 → expected `0w` together, the first answer frees only its own switch, both end `1`, no refusal · saw `0 0 0 0 0 0` → `0w 0w …` (28 ms) → `1 0w …` (487 ms) → `1 1 0 0 0 0` (728 ms), no alert or status at any point · match · raw recording device-web-m1.txt (no tree of this run; the recording is the record)
  - web M1 reload. Reload tab 1 → expected both on · saw `true` for Detaildaten and Kontrazeptiva, Insights false, the three of physio false · match · eval read of aria-pressed (no tree saved for this step)
  - web M1 off. Both turned off again (one tap by index, one by button) → expected both off · saw all six `false` after a 1.5 s wait · match · eval read only
  - web M2. As A on /training/zyklus in tab 1, exactly one on (Detaildaten, index 0); tab 2 signed out with the sign-out request (200), nobody signed in; recorder with tap 4 (an off switch) → expected index 4 never `1` · saw `1 0 0 0 0 0` → `0w` at 24 ms → `0` at 284 ms with "Ergebnis unbekannt. Bitte prüfen."; from 803 ms no switch in the tree (sign-in state) · match (switch 4 never `1`; no "Freigegeben" or "Gespeichert" text) · raw recording device-web-m2.txt
  - web M3. As A in tab 1, freshly opened (goto, no reload after the sign-in), Detaildaten on; tab 2 switched to B (sign-out request 200, login as demo_anna.frei74); tab 1 without reload, recorder with tap 1 (an off switch) → expected index 1 never `1`, sentence "Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert." appears and stays, afterwards all switches off · saw index 1 never `1` (`0w` at 30 ms, `0` at 411 ms), the sentence at 411 ms and still at 1496 ms and at the end of the recording (12 s); afterwards eval read `false` on all six switches, the alert present · match · raw recording device-web-m3.txt; unabridged `orca snapshot` of tab 1 saved as device-web-m3.ax.txt (scratch; written with shell redirect, the tree contains the sentence in the alert, and all switches are off)
Pending lanes: none
Notes for the lead:
  - The M3 recording shows index 0 going from `1` to `0` at 1496 ms with no tap on it. It matches the refresh to B's data after the refusal (pass 1 saw the same kind of change in the insights), so it is recorded, not judged.
  - In M1's first setup of M2 a tap on Detaildaten, made directly after a sign-in redirect, did not change the switch and showed no alert; a second tap after a short wait worked. Not part of the three measurements, not repeated, no tree of that moment saved.
  - The first A sign-in on tab 1 hit `browser_expected_url_mismatch` because the profile still held a session from an earlier pass; it was ended with the sign-out request (200), then the helper signed in.
  - An `orca click` on the second switch of M1's cleanup returned "Stale ref … cannot be recovered" (several matching controls named Kontrazeptiva); I used an index tap in the page instead.
  - Stack: not touched by me. Accounts used: A demo_alina.krause81 (--rolle athletin), B demo_anna.frei74 (--rolle athlet), nobody in M2 after step 4. No password typed by me; the sign-in helper filled every password.
  - Tree files of the M1 reload and the M2 steps were not saved as snapshots; the recordings and the eval reads are the record for them.
Blocked tool calls: none refused by a permission, hook or sandbox. Tool errors that were retried and are not blocks: `browser_expected_url_mismatch` at the first sign-in (leftover session, ended by sign-out request); "Stale ref" on one `orca click` (replaced by an index tap in the page).
Cleanup: dev server on 3111 stopped (background task btb6bxshl, stopped by TaskStop); both tabs closed (tab 1 474e9788…, tab 2 e0a2f2f3…); no emulator (web lane); no file written into the worktree; the device profile ath-jmw3-device-0 is signed out (the last sign-out was tab 2's sign-out before M3, then B signed in in tab 2, which is closed; the profile still holds B's session cookie from tab 2's sign-in).

## Documentation report — ath-jmw3

Did:
- `ARCHITEKTUR.md`, Abschnitt Zyklus, Zeile „Wie nimmt ein gesperrtes oder abgelaufenes Konto seine Freigaben zurück?“:
  - Die Grenze „Zyklus-Seite ohne Vergleich (ath-jmw3)“ ist gestrichen.
  - Der Satz zu `test-zyklus-zuruecknehmen-vorher.mjs` („bleibt unverändert“) ist korrigiert: neue Signatur, zwei bewusst geänderte Erwartungen.
  - `setCycleAccess` meldet einen fehlenden Protokolleintrag als Erfolg mit Hinweis, statt zu werfen.
  - `freigabeProtokollieren` und `mitProtokollHinweis` stehen jetzt im Kern.
  - Verweis auf `kontoDerSeitePasst`.
- `ARCHITEKTUR.md`, neue Zeile direkt darunter, „Gehört die Seite … noch zum angemeldeten Konto?“:
  - Modul `lib/auth/kontoDerSeite`, Aufrufer, Anzeige über `components/cycle/ZyklusAktionen` (die eine Meldung der Zyklus-Seite, Hook `useZyklusAktion`), Prüfung, benannte Grenzen.
- `ARCHITEKTUR.md`, Zeile „Wo erscheint der Misserfolg einer Aktion…“ (`useActionResult`): ein Satz, dass `ZyklusAktionen` die Meldung der drei Zyklus-Bauteile hält.
- `docs/aenderungen.md`: eine neue Zeile für die Aufgabe, mit den sichtbaren Änderungen (Absage-Satz; Meldungen fest unten, HG 29.12.; Schalter erst nach Bestätigung; bernsteinfarbener Satz bei fehlendem Protokolleintrag).
- `docs/aenderungen.md`, Zeile ath-e3y: „nimmt die Kennung weiter nur aus der Sitzung (ath-jmw3)“ stimmte nicht mehr → „nahm … (behoben mit ath-jmw3, Zeile darunter)“.
- `docs/fehlerarchiv.md`: eine Zeile, Muster „Oberfläche mit Sperre verwechselt“. Gemessen am alten Stand (21c8475, device 0, lokale Datenbank): B 0 → 1 Freigabe und 0 → 1 Protokolleintrag, A 1/52 unverändert, C 0/0.
- `docs/grosses-update.md`: neuer Abschnitt „ath-jmw3“ (nur Code, keine Migration, keine Zählabfrage), mit einer Kontrollzeile für HG und den Grenzen.
- Außerdem korrigiert: `docs/datenschutz/gesundheitsdaten.md` (Z. 291–292). Dort stand, die Zyklus-Seite vergleiche nicht (ath-jmw3). Jetzt: vergleichen Freigeben, Entziehen, VBG und Verhütung; Tages-Check-in und eigene Symptome noch nicht (ath-za8o).

Why:
- Der Diff bei de24814 und der Backend-Bericht trugen die neue Regel, die drei Signaturen und `freigabeProtokollieren`/`mitProtokollHinweis`; die Frontend-Berichte trugen `ZyklusAktionen`.
- Nachgeprüft am Code: Die Funktionen und Konstanten stehen in `src/lib/auth/kontoDerSeite.ts`, `src/lib/cycle/zuruecknehmen.ts`, `src/app/training/zyklus/actions.ts`, `src/app/expired/actions.ts`, `src/components/cycle/ZyklusAktionen.tsx` (grep).
- Die Zahlen (146 Testskripte, 1185 Proben, 226 Prüfungen, 0 → 1) sind aus dem Bericht des Leads übernommen, nicht neu gerechnet.
- Der Vorschlag des Backend-Berichts wurde nicht unbesehen kopiert: Er ist um die Anzeige, die Grenzen und die Schleifenprüfung ergänzt, und der Satz „Nicht gerufen von saveTagescheckin“ hängt jetzt an ath-za8o.

Left for the lead:
- Kein Status geschrieben. In `docs/aenderungen.md` steht „(29.12.)“ als Datum der Aufgabe; Merge-Datum und „Gate B“ setzt der Lead.
- Beads-IDs (ath-0pxn, ath-botz, ath-za8o, ath-qlq) sind aus dem Bericht übernommen, nicht per `bd show` nachgeprüft.

Task summary (draft for the user):
- Auf der Zyklus-Seite wirkt ein Tipp im alten Tab nicht mehr für ein anderes Konto im selben Browser. Die Seite sagt: „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“ Gemessen am alten Stand: B bekam 1 Freigabe und 1 Protokolleintrag von A's Tab.
- Sichtbar: Meldungen der Zyklus-Seite stehen fest am unteren Rand (HG 29.12.). Freigabe-Schalter, VBG-Plakette und Verhütungskarte ändern sich erst nach der Bestätigung. Ein fehlender Protokolleintrag steht als bernsteinfarbener Satz da, bis man × tippt.
- Klicken: Athletin, Handy, `/training/zyklus`; zweiter Tab mit anderem Konto, im ersten Tab einen Schalter tippen.
- Geprüft laut Bericht: 146 Testskripte, `next build`, Probe 226 und 1185, device 10 Schritte und 3 Messungen, alles ohne Abweichung. Kein GitHub-Lauf (gesperrt, ath-ruq).
- Offen: Konto ohne Zyklus-Seite → Satz geht bei der Umleitung verloren (ath-0pxn); später eintreffender Hinweis wird nicht gezeigt; Randfälle der Meldungen (ath-botz); Tages-Check-in und eigene Symptome vergleichen noch nicht (ath-za8o).
- Keine Migration.

Questions raised:
- `docs/fehlerarchiv.md`, Zeile ath-e3y („Offen auf der Zyklus-Seite … ath-jmw3“): Sie ist append-only und bleibt stehen. Die neue Zeile benennt die Auflösung. Falls der Lead die alte Zeile ergänzt haben will, ist das seine Entscheidung.
- Der Gegenmittel-Satz der neuen Fehlerarchiv-Zeile („beim Einführen der Regel jede Aktion derselben Seite suchen“) ist meine Ableitung aus ath-za8o, nicht aus einem Bericht. Der Lead streicht ihn, falls er ihn nicht so führen will.
- Im Fahrplan steht: Eine vor dem Live-Gang geladene Zyklus-Seite ruft die Aktion mit der alten Signatur und bekommt „anderes Konto“. Das ist aus dem Quelltext gelesen, nicht gemessen und im Text so gekennzeichnet.

Checks:
- `node scripts/check.mjs architektur` fand kein Testskript mit diesem Wort. Die Skripte, die die geänderten Dateien lesen, habe ich per grep gefunden und einzeln gefiltert gelaufen: `belege`, `zugang-gesperrt`, `migrations`, `zyklusflaggen`, `staff-zuordnung`, `cod-tests`, `hooks`. Jedes lief GRUEN (tsc und 1 Testskript).

Blocked tool calls: none
