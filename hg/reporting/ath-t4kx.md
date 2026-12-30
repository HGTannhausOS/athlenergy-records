# Report — ath-t4kx

## Task: ath-t4kx
Bead: ath-t4kx (mit ath-76ta) · Branch: task/ath-t4kx-sperre-bleibt
Plan: hg/implementation_plan/ath-t4kx.md — Deaktivieren: Anmeldesperre bleibt bei jeder Ablehnung. Review depth: standard.

### Dispatched
- critical (Plan, Runde 1): Entwurf gegen den Code a7ac00d → concerns, 8 Befunde, eingearbeitet. Bericht: evidence/ath-t4kx/critical-plan-1.md
- backend: Durchgang 1 · dispatch ctx_eb8fa127986d · worktree /Users/lukaslue/orca/workspaces/athlenergy/ath-t4kx-sperre-bleibt → fertig (bb33dba), check.mjs grün (160 Testskripte), next build grün
- critical: Diff, Runde 1, an bb33dba · dispatch ctx_e5e8a55340a4 · worktree ath-t4kx-diff-r1 → **pass**, 4× h
- backend: Durchgang 2: Befunde 1, 2, 3 · dispatch ctx_08812e37f00a · worktree ath-t4kx-sperre-bleibt → fertig (c35946e), check.mjs grün (160 Testskripte), next build grün
- critical: Diff, Runde 2, nur bb33dba..c35946e · dispatch ctx_1d1600cacbd0 · worktree ath-t4kx-diff-r2 → **pass**, 1× h, Klasse geschlossen
- docs: Durchgang 1 (parallel zu Runde 2) · dispatch ctx_2a033db92fc2 · worktree ath-t4kx-sperre-bleibt → fertig

Endstand aaadad7: `check.mjs -q` grün (160 Testskripte, 466,0 s); `next build` grün an c35946e, seither nur Dokumente. Kein GitHub-Lauf.

### Cross-agent adjustments
- Gate A am 30.12.2026 durch HG („Ja“); Antworten stehen im Plan. Die überarbeitete Fassung wurde nicht erneut geprüft.
- backend 1 fragte zum Wortlaut. Entscheidung Lead: „beim Betreiber melden“ für alle statt „beim Admin“ (auch der Admin selbst kann der Bediener sein); der Hinweis auf den Knopf „entfernen“ entfällt, der Knopf trägt den Namen nicht sichtbar.

### Gate B
HG 30.12.2026: „3x ja“ (Frage: „Konto deaktivieren“ mit ath-76ta nach `entwicklung` übernehmen und hochladen). Vor dem Merge `entwicklung` d082222 eingemischt (d5c3b3d; Konflikte nur in drei Dokumenten, beide Seiten behalten), Prüflauf und Build daran: `check.mjs -q` grün (161 Testskripte, 727,4 s), `next build` grün. Gemergt als dbba1cd, Baum gleich d5c3b3d, auf GitHub per ls-remote bestätigt. ath-t4kx und ath-76ta geschlossen.

### Blocked tool calls
Siehe die Berichte der Arbeiter unten.

### Review
Plan r1 concerns (eingearbeitet), Diff r1 und r2 pass. Kein Gerätetest (laut Plan); die Meldung hat niemand im Browser gesehen.

### Findings routed
- critical Diff r2: Gatewayseite ungekürzt in der Meldung (h) → Notiz an ath-ksuk.
- critical Diff r1: 1 (nur dieser Aufrufer von ath-ksuk), 2 und 3 (nur `setPlayerActiveAsAT`) → backend 2; `deletePlayerAsAT` → ath-m2to (h); 4 → ath-w9l3 (h).

### Autopilot decisions
not under autopilot

### CI
GitHub Actions ruht bis Januar 2027 (Kontingent aufgebraucht); lokale Prüfungen zählen (HG 30.12.2026).

### Documentation

### Specialist reports

## Backend report — ath-t4kx
Did:
- `src/lib/staff/aktivSchalten.ts`
  - **Deaktivieren nimmt die Anmeldesperre nie mehr zurück.** Nach Schritt 1 (Sperre) und Schritt 2 (Profil) ruft `aktivSchalten` beim Deaktivieren `sperreSetzen` kein zweites Mal. Lehnt die Datenbank das Profil ab (jede Ablehnung, auch 0172), kommt die neue Meldung aus `deaktivierenAbgelehntMeldung(rolle, ursache)`. Bleibt die Antwort aus, kommt die bisherige Meldung, unverändert.
  - **Aktivieren ist unverändert:** Sperre wieder setzen; bei Erfolg „Nicht gespeichert. … Die Anmeldung ist wieder wie vorher.“ bzw. „Ergebnis unbekannt: Die Anmeldung ist wieder gesperrt; …“; gescheitert: „Anmeldung freigegeben, Anzeige noch „inaktiv“ …“.
  - **Entfernt:** der Zweig „Anmeldung gesperrt, Anzeige noch „aktiv“ …“. Er war nur beim Deaktivieren erreichbar und ist jetzt tot.
  - **`freigabenBeendetSatz(rolle, wann)`** hat eine dritte Form `"weiter"`, aus derselben Rollen-Weiche wie `"danach"` und `"vorher"`.
  - **Kopfkommentar:** Regel 2 und 3 neu, dazu „WARUM REGEL 2“ mit dem Preis, den HG an Gate A angenommen hat.
- `src/app/hub/actions.ts` (ath-76ta): `setPlayerActiveAsAT` prüft zuerst `prof?.role !== "player"` → `{ ok: false, message: "Kein Athlet." }`, vor der Mannschaftsprüfung, wie `deletePlayerAsAT`. Danach `rolle: prof.role` statt `prof?.role ?? null` (nach der Prüfung immer `"player"`). `admin/players/actions.ts` ist unverändert, ebenso `setPhysioActiveAsAT`.
- `scripts/test-aktiv-schalten.mjs`, umgestellt, mit Begründung im Kopf:
  - **Teil A, Deaktivieren mit abgelehntem Profil:** Protokoll `[sperren, profil:inaktiv]`, die Meldung wörtlich. Sie enthält nie „Nicht gespeichert“. Auch wenn die Auth-Attrappe eine zweite Antwort hätte (Ablehnung, Wurf), gibt es keinen dritten Aufruf.
  - **Teil A, Aktivieren:** alle Fälle mit Rücknahme wie bisher.
  - **Teil B:**
    - „0172 scheitert“ je Aktion: Meldung wörtlich mit dem Freigaben-Satz zur Rolle (Athletin bei `toggleActive`/`setPlayerActiveAsAT`, Betreuer bei `toggleActive` Physio/`setPhysioActiveAsAT`). Protokoll `["sperre:gesperrt", "profiles:update"]`, Profil bleibt aktiv, kein `hinweis`.
    - Neu „zweiter Versuch“ je Aktion: Der erste Aufruf scheitert an 0172, der zweite auf demselben Stand gelingt, deaktiviert und nennt „… sind beendet“. Protokoll über beide Aufrufe `sperre:gesperrt, profiles:update, sperre:gesperrt, profiles:update`, nie `sperre:frei`.
    - Neu ath-76ta: `setPlayerActiveAsAT` an einem Trainer (sperren), einem deaktivierten Trainer (freigeben), einem Physio und einer Kennung ohne Profil → „Kein Athlet.“, kein Schritt geschrieben, `active` unverändert.
    - Neu: der Satz `"weiter"` je Rolle.
  - **Gegenproben:** G5 und G6 auf den neuen Text beim Deaktivieren umgestellt, nicht abgeschwächt. Neu G16 (alte Rücknahme zurück), G17 (Rolle im Satz übersehen), G18 („Nicht gespeichert“ davor) und G19 (ohne Rollenprüfung, ath-76ta). G11 und G12 suchen ihre Stelle jetzt mit Kontext, weil `rolle: prof.role,` nun zweimal in `hub/actions.ts` steht.

**Wortlaut jeder geänderten Meldung** (Deaktivieren, Profil von der Datenbank abgelehnt, `ok: false`):

> Anmeldung gesperrt, aber das Konto steht noch auf „aktiv“. ‹Freigaben-Satz› Bitte noch einmal versuchen. Scheitert es wieder, bitte beim Betreiber melden; die Anmeldung bleibt bis dahin gesperrt. Ursache: ‹Text der Datenbank, mit Punkt›

‹Freigaben-Satz› (`freigabenBeendetSatz(rolle, "weiter")`):
- Athletin (`player`): „Zyklus- und VBG-Freigaben laufen weiter, falls es welche gibt.“
- jede andere Rolle: „Zyklus-Freigaben an dieses Konto laufen weiter, falls es welche gibt.“
- Rolle nicht gelesen (`null`, leer): „Zyklus- und VBG-Freigaben von und an dieses Konto laufen weiter, falls es welche gibt.“

Beispiel 0172, Athletin: „Anmeldung gesperrt, aber das Konto steht noch auf „aktiv“. Zyklus- und VBG-Freigaben laufen weiter, falls es welche gibt. Bitte noch einmal versuchen. Scheitert es wieder, bitte beim Betreiber melden; die Anmeldung bleibt bis dahin gesperrt. Ursache: Freigaben nicht beendet, Konto nicht deaktiviert: ….“

Ersetzt hat sie beim Deaktivieren: „Nicht gespeichert. ‹Ursache› Die Anmeldung ist wieder wie vorher.“ (beim Aktivieren bleibt sie). Ebenfalls weg (Deaktivieren, Rücknahme gescheitert): „Anmeldung gesperrt, Anzeige noch „aktiv“ … Meldung: …; Rücknahme: …“.

`setPlayerActiveAsAT` an ein Konto, das nicht `player` ist, oder eine Kennung ohne Profil: „Kein Athlet.“. Vorher kam ein Trainer der eigenen Mannschaft durch, ein Konto ohne Mannschaft oder Profil bekam „Keine Berechtigung.“.

Unverändert: Deaktivieren ohne Antwort „Anmeldung gesperrt; ob die Anzeige „inaktiv“ zeigt, ist unbekannt. Bitte die Seite neu laden und prüfen. Meldung: …“, dazu alle Meldungen von Schritt 1 und alle beim Aktivieren.

Why:
- **Kein dritter Aufruf beim Deaktivieren:** HG an Gate A: jede Ablehnung, im Zweifel gesperrt. Die Sperre wird darum nicht angefasst, statt zurückgenommen zu werden. Das ist strenger als „Rücknahme überspringen, wenn …“, und es gibt keinen Zweig mehr, auf dem Deaktivieren `ban_duration: "none"` sendet.
- **„Laufen weiter“ stimmt bei jeder Ablehnung:** Das UPDATE wird mitsamt dem Auslöser zurückgerollt (critical-plan-1, Evidence, 0172:245-250). „falls es welche gibt“ hält den Satz für Konten ohne Freigabe wahr. Die Meldung nennt keine Ursache außer dem Text der Datenbank, und zwar genau wie die bisherige Rücknahme-Meldung (`messageOf(error.message)`, `satz()`). Kein weiterer Rohtext.
- **Kein „Nicht gespeichert“:** Die Sperre ist gesetzt, also ist etwas geändert (drei Zustände, `ARCHITEKTUR.md` Zeile `lib/actionGuard`).
- **Abweichungen vom Plan, vom Lead entschieden** (Frage `msg_c86231253757`, Antwort `msg_9387f5ef60ed`):
  1. Der Plan sagte „beim Admin melden“. Das ist falsch, wenn der Admin selbst deaktiviert (`toggleActive`), und die Regel kennt den Bediener nicht. Jetzt „beim Betreiber melden“, ein Satz für alle, kein Pflichtfeld. Die Begründung des Leads („Betreiber“ steht schon in `consent-actions.ts`) stimmt nicht ganz: `grep` findet das Wort in `src/app/consent/page.tsx`, `src/app/consent/physio/*`, `src/components/vbg/ControllerSettingsCard.tsx`, `src/lib/vbg/controller.ts`, nicht in `consent-actions.ts`. An der Entscheidung ändert das nichts.
  2. Die Klammer „(in der Kaderliste heißt der Knopf „entfernen“)“ entfällt. In `KaderStatusTable` ist der Knopf nur ein Mülleimer-Symbol; „entfernen“ steht nur in `title`/`aria-label` und ist auf dem iPad nicht zu sehen. Die Meldung erscheint auch in der Admin-Liste, im Kadersetting („Deaktivieren“) und in der Physio-Liste. „Bitte noch einmal versuchen.“ meint denselben Knopf.
- **Plan und Code:** Plan-Kontext Zeile 8 zitiert `aktivSchalten.ts:100`, Zeilennummern und Zweige stimmen mit dem Code am Ausgangsstand überein. Gefunden habe ich nur einen Widerspruch, über den Wortlaut oben hinaus: Der Plan schreibt „Die drei Aufrufer bekommen die neue Regel ohne eigene Änderung“, `hub/actions.ts` ändert sich wegen ath-76ta trotzdem. Das sah der Brief vor.
- **Die Meldung erreicht den Bediener:** `grep` über `src` und `scripts` auf „wie vorher“, „Rücknahme“, „Nicht gespeichert“, `setPlayerActiveAsAT`, `setPhysioActiveAsAT`, `toggleActive`, `aktivSchalten`. Die vier Anzeigestellen geben `message` unverändert weiter:
  - `PlayersManager` → `useActionResult` → `FesteMeldung` (`:221, :491`), mit der Einschränkung aus critical-plan-1 Befund 6: Eine stehende Löschmeldung verdeckt sie, das ist frontend und schon vorher so.
  - `KadersettingManager:62/153` (`still`, `FesteMeldung`)
  - `KaderStatusTable:31/53` (`still`, `FesteMeldung`)
  - `PhysioManager:229/266` (`Feedback`)

  Keine dieser Stellen kürzt, prüft `startsWith` auf diese Meldung oder schneidet ab (`truncate` steht nur an Namen). `rueckmeldung` (`lib/aktionsAntwort.ts:81-90`) zeigt jedes `ok: false` mit `still`. **Keine Komponente braucht eine Änderung.** Die alte Meldung „wieder wie vorher“ stand nur in `aktivSchalten.ts` und `test-aktiv-schalten.mjs`. Die `scripts/sicherheit/*`-Proben beschreiben nur „erst Sperre, dann Profil“, das bleibt richtig.
- **ath-76ta:** Beide Listen, die `setPlayerActiveAsAT` aufrufen, laden nur `.eq("role", "player")` (`hub/kadersetting/page.tsx:49`, `hub/mannschaft/[teamId]/kader/page.tsx:50`). Die neue Prüfung lehnt also keinen Aufruf aus der Oberfläche ab.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0.
- `node scripts/test-aktiv-schalten.mjs`: „OK – 156 Pruefungen gruen“.
- `node scripts/check.mjs aktiv`: „GRUEN – tsc und 1 Testskripte (8.0 s)“, nach der letzten Änderung.
- `node scripts/check.mjs zugang`: „GRUEN – tsc und 5 Testskripte (8.1 s)“. Gelaufen vor dem Wechsel „Admin“ → „Betreiber“, den Teil deckt der volle Lauf.
- `node scripts/check.mjs -q` (im Hintergrund, nach der letzten Änderung): „GRUEN – tsc und 160 Testskripte (571.9 s)“, Exit 0.
- `scripts/stack-env.sh npx next build` (danach, nicht gleichzeitig): Exit 0, „✓ Compiled successfully“, Routenliste vollständig. Die Warnung zu `process.version` in supabase-js (Edge Runtime, Middleware) und die zu Browserslist standen schon vorher da und haben mit dieser Änderung nichts zu tun.
- **Gegenproben**, Rot gelesen mit `ZEIGE=1`, nicht nur Exitcode:
  - **G16** alte Rücknahme beim Deaktivieren zurück: rot an „toggleActive Athletin / toggleActive Physio / setPlayerActiveAsAT / setPhysioActiveAsAT 0172 scheitert: Sperre bleibt, Profil aktiv“ und je Aktion „zweiter Versuch: Protokoll ueber beide Aufrufe“, „zweiter Versuch: nie sperre:frei“.
  - **Teil A gegen die alte Rücknahme:** Kopie der Regel in Scratch (`…/backend/alt/lib/staff/aktivSchalten.ts`, Mutante: `sperreSetzen(false)` und die alte Meldung beim Deaktivieren), Lauf `node scripts/test-aktiv-schalten.mjs <Kopie>`. 5 von 156 rot: „Deaktivieren: Profil abgelehnt → Sperre, Profil, Ende“ (erwartet `["sperren","profil:inaktiv"]`, erhalten `[…, "freigeben"]`), „… → Meldung“, „… → nie „Nicht gespeichert““, „… Auth haette Ablehnung/Wurf → kein dritter Aufruf, gleiche Meldung“.
  - **G17** Rolle im Satz übersehen (`deaktivierenAbgelehntMeldung(null, …)`): rot an „… 0172 scheitert: Meldung“ für alle vier Fälle.
  - **G19** ohne Rollenprüfung (ath-76ta): rot an „setPlayerActiveAsAT Trainer sperren: abgelehnt, nichts geschrieben“, „… Trainer freigeben: …“, dazu „… Physio sperren: …“ und „… ohne Profil: …“ (dort nur die Meldung „Keine Berechtigung.“ statt „Kein Athlet.“).
  - **G5** („Anzeige aktualisieren fehlgeschlagen“ im ersten Satz), **G6** (`"weiter"` → „beendet“) und **G18** („Nicht gespeichert.“ davor): rot an „… 0172 scheitert: Meldung“, G18 zusätzlich an „… nie „Nicht gespeichert“, kein hinweis“.
  - **G1–G4, G7–G15:** weiter rot an ihren Stellen. G9/G11/G12 jetzt auch an den neuen Meldungsprüfungen.
- **Prüfwerkzeug selbst:** Den Wechsel „Admin“ → „Betreiber“ habe ich zuerst nur in der Regel gemacht. Der Test wurde an 7 Prüfungen rot (Teil A „Profil abgelehnt → Meldung“, die zwei „kein dritter Aufruf“, die vier „0172 scheitert: Meldung“), erst danach habe ich die Erwartungen umgestellt.
- **Was der Test nicht sieht:** das Bild der Meldung in den vier Komponenten (gelesen, nicht gerendert; Plan: kein Geräte-Durchgang), den echten Anmeldedienst, den Auslöser in der Datenbank (ath-yrj, `angriffe.mjs` Abschnitt 15). Kein Zugriff auf die lokale Datenbank, wie verlangt.

**Fertige Zeilen für `ARCHITEKTUR.md`** (docs-Durchgang):
- **Zeile 580, Frage:** „Konto aktiv/inaktiv schalten (erst Anmeldesperre, dann Anzeige; beim Deaktivieren wird die Sperre nie zurückgenommen, auch nicht, wenn die Datenbank das Profil ablehnt, ath-t4kx, HG 30.12.2026; beim Aktivieren wird sie wieder gesetzt, wenn das Profil scheitert, und scheitert auch das, nennt die Meldung den geltenden Zustand)“. **Antwort:** „`lib/staff/aktivSchalten` — `aktivSchalten`; gerufen von `setPlayerActiveAsAT`, `setPhysioActiveAsAT` (`hub/actions`), `toggleActive` (`admin/players/actions`). Rechteprüfung bleibt in der Aktion; `setPlayerActiveAsAT` schaltet nur Konten mit `role = 'player'` (sonst „Kein Athlet.“, wie `deletePlayerAsAT`, ath-76ta). Jede Aktion gibt `rolle` (`profiles.role` des Kontos, Pflichtfeld) für den Satz der nächsten Zeile mit. Lehnt die Datenbank das Profil beim Deaktivieren ab: `deaktivierenAbgelehntMeldung` (Anmeldung gesperrt, Konto noch „aktiv“, Freigaben laufen weiter, noch einmal versuchen, sonst beim Betreiber melden, dann die Ursache der Datenbank; nie „Nicht gespeichert“). Folge, von HG angenommen: Das Konto steht in jeder Liste als „aktiv“, die App hebt die Sperre erst auf, wenn ein zweiter Versuch gelingt und jemand danach aktiviert.“
- **Zeile 581**, in „**App:** … nach gelungenem Deaktivieren (`"danach"`, …; nie beim Aktivieren, nie bei Misserfolg)“ ersetzen durch: „… nach gelungenem Deaktivieren (`"danach"`, als Erfolg mit `hinweis`, …; nie beim Aktivieren), nach abgelehntem Profil beim Deaktivieren (`"weiter"`: „… laufen weiter, falls es welche gibt.“, in `deaktivierenAbgelehntMeldung`) und in der Rückfrage von `KaderStatusTable` (`"vorher"`)“.
- **Zeile 581, Grenzen:** „was mit der Anmeldesperre geschehen soll, wenn das Beenden der Freigaben scheitert, ist eine offene Frage an HG“ ersetzen durch: „Scheitert das Beenden der Freigaben, bleibt die Anmeldesperre (ath-t4kx), das Konto steht weiter auf „aktiv“, und Freigaben laufen weiter, bis ein zweiter Versuch gelingt; scheitert es dauerhaft (0133 nach 0172 erneut eingespielt), sperrt jeder Versuch die Anmeldung, Ausweg 0172 noch einmal, danach die Konten noch einmal deaktivieren“.
- **Zeile 581, Prüfung:** „Gegenproben G1–G15“ → „Gegenproben G1–G19 (G16 alte Rücknahme, G17 Rolle im Satz nach Ablehnung, G18 „Nicht gespeichert“ davor, G19 `setPlayerActiveAsAT` ohne Rollenprüfung)“.
- **Zeile 605:** „Schaltet `aktivSchalten` in der richtigen Reihenfolge, behält beim Deaktivieren die Sperre und nimmt nur beim Aktivieren zurück? Sagt das Deaktivieren, was endet?“ | „`test-aktiv-schalten.mjs` (Teil A: Aufrufprotokoll Sperre, Profil, beim Deaktivieren Ende, beim Aktivieren Rücknahme; Meldung wörtlich; Teil B/C seit ath-yrj: die drei echten Aktionen, `getEligibleCycleStaff` und `setCycleAccess` gegen eine Attrappe; seit ath-t4kx: 0172 scheitert, Sperre bleibt, zweiter Versuch ohne `sperre:frei`; `setPlayerActiveAsAT` nur für Athleten; Gegenproben aus dem echten Text)“.

Questions raised:
- Wortlaut „beim Admin melden“ und die Klammer zur Kaderliste → Lead (`msg_9387f5ef60ed`): ein Satz für alle, „beim Betreiber melden“; die Klammer entfällt.
- **Grenzen, die bleiben (kein Code in diesem Durchgang):**
  - (a) Scheitert beim zweiten Versuch Schritt 1 (Anmeldedienst lehnt ab), sagt die Meldung „Nicht gespeichert. Anmeldung sperren fehlgeschlagen: …“. Für diesen Aufruf stimmt das, die Sperre aus dem ersten Versuch besteht aber weiter (critical-plan-1 Befund 5b, h, nicht im Diff).
  - (b) Im halben Zustand zählt das Konto überall als aktiv: neue Zyklus-Freigaben an einen gesperrten Betreuer sind möglich, ein gesperrter Physio bleibt sichtbar (critical-plan-1 Befund 7). Die Meldung sagt nur „laufen weiter“, nicht „auch neue“. Die Aktion weiß nicht, welche Leser das Konto noch anbieten, darum habe ich es nicht behauptet.
  - (c) Die Löschmeldung in `PlayersManager` verdeckt die Schaltmeldung (Befund 6, frontend).
- **Datenschutz (zur Weitergabe an critical):** `setPlayerActiveAsAT` antwortet jetzt jedem Athletiktrainer auf eine beliebige Kennung mit „Kein Athlet.“ oder „Keine Berechtigung.“. Ein Athletiktrainer kann so per Endpunkt erfahren, ob eine Kennung ein Athletenkonto ist. `deletePlayerAsAT` verhält sich genauso (gleiche Reihenfolge, Vorbild laut Plan). Kennungen sind UUIDs, also kaum zu raten; ich halte es für h. Erfasst, nicht geändert.

Blockers: none

Blocked tool calls: none. `git show HEAD:… --output=<Datei>` hat nicht in die Datei geschrieben, sondern auf die Standardausgabe; es blieb eine leere Datei in Scratch zurück. Das war ein falscher Aufruf, keine Sperre. Die Datei habe ich danach mit `cp` aus der aktuellen Fassung und einer Mutante per Edit überschrieben. Zurückgelassen in Scratch (gehört dem Lead): `…/backend/alt/lib/{staff/aktivSchalten.ts (Mutante), actionGuard.ts, db/schreiben.ts}`. Im Arbeitsbaum nur die drei geänderten Dateien (`git status --short`); der Build hat nur ignorierte Dateien erzeugt.

**Vorschlag für Beads (Lead):** ath-76ta als `fixed → ath-t4kx` schließen, wenn der Diff durch ist.

## Critical review — ath-t4kx
Reviewing: diff at bb33dba (`git diff 696c7ce..HEAD`), depth standard, round 1
Verdict: pass

Findings:
  - `src/lib/staff/aktivSchalten.ts:134` (Ursache, nicht im Diff), wirkt auf die neue Meldung `:172` — Problem: **„Konto steht noch auf aktiv … Freigaben laufen weiter“ kann nach einem Gatewayfehler falsch sein.** `versuche` ruft `ohneAntwort(a.error)` ohne den Status der Antwort (bekannt als ath-ksuk, h). Liefert ein Gateway beim Profil-UPDATE eine Seite ohne JSON (502/504), ist `error` nur `{ message }`, ohne `code` (`ARCHITEKTUR.md:578`). Das gilt als „abgelehnt“, obwohl offen ist, ob Postgres geschrieben hat. Seit diesem Diff ist die Folge eine andere: Die neue Meldung sagt bestimmt „das Konto steht noch auf „aktiv““ und „… laufen weiter“. Hat das UPDATE aber committet, ist das Profil inaktiv und der Auslöser hat die Freigaben beendet. Die Sperre bleibt in jedem Fall, der Zustand ist also der sichere. Der zweite Versuch geht gut aus: `false → false` erfüllt die Bedingung des Auslösers nicht (`0172:261`), das UPDATE gelingt, und „… sind beendet, falls es welche gab.“ stimmt, weil der erste Versuch sie beendet hat. Vorher war derselbe Fall schlimmer: Die Sperre wurde zurückgenommen, obwohl das Profil vielleicht schon inaktiv war. · Trigger: Gateway 502/504 ohne JSON auf `profiles` beim Deaktivieren, nachdem Postgres committet hat. · Fix: in `versuche` den Status mitgeben (`Antwort` um `status?: number` erweitern, `ohneAntwort(a.error, a.status)`; PostgREST legt `status` auf die Antwort). Dann greift beim Deaktivieren der bestehende Zweig „offen“ („ob die Anzeige „inaktiv“ zeigt, ist unbekannt“), und der stimmt. Das ist genau ath-ksuk, Punkt 1. Vorschlag: ath-ksuk um diese Folge ergänzen; weil die Datei im Diff liegt, ginge es als Fold (S). · Owner: backend · Class: h — eine Meldung ist in einem seltenen Fall zu bestimmt, aber die Sperre steht und der zweite Versuch sagt die Wahrheit; niemand erreicht Daten, die er nicht sehen darf · In diff: no (Zeile 134), die betroffene Meldung yes

  - `src/lib/staff/aktivSchalten.ts:146-153` — Problem: **Zweiter Versuch, Schritt 1 scheitert: Die Meldung klingt weniger gesperrt, als es ist.** Nach einem abgelehnten ersten Versuch ist die Anmeldung gesperrt (neu durch diesen Diff, nach jeder Ablehnung). Scheitert beim zweiten Versuch der Anmeldedienst, heißt es „Nicht gespeichert. Anmeldung sperren fehlgeschlagen: …“. Antwortet er nicht, heißt es „Ob die Anmeldung gesperrt ist, ist offen“. Für diesen einen Aufruf ist der erste Satz wahr. Er legt aber nahe, die Person könne sich anmelden. Der zweite ist falsch: Eine Anfrage, die nur `ban_duration: "876000h"` erneut setzt, kann eine bestehende Sperre nicht aufheben, ob sie ankommt oder nicht. Die Regel weiß nichts vom ersten Versuch. Die erste Meldung hat vorher gesagt „Scheitert es wieder, bitte beim Betreiber melden; die Anmeldung bleibt bis dahin gesperrt.“; wer beide liest, kommt zum richtigen Schluss. Die zweite Meldung allein nicht. Bisher nicht als Bead erfasst (critical-plan-1 Befund 5b, backend „Questions raised“ (a)). · Trigger: Der erste Versuch scheitert an der Datenbank, der zweite am Anmeldedienst (Ablehnung oder keine Antwort). · Fix: Beim Deaktivieren in beiden Meldungen von Schritt 1 einen bedingten Satz anhängen: „War die Anmeldung schon gesperrt, bleibt sie es.“ Er ist für den ersten Versuch und für den zweiten wahr. Teil A prüft heute nur `startsWith("Nicht gespeichert.")` bzw. `startsWith("Ergebnis unbekannt")`, bliebe also grün; eine wörtliche Prüfung dazu nehmen. · Owner: backend · Class: h — Wortlaut in der sicheren Richtung, die Sperre steht; niemand bekommt Zugang · In diff: no

  - `src/app/hub/actions.ts:877` (neu), Geschwister `:829-832` — Problem: **„Kein Athlet.“ verrät einem Athletiktrainer, ob eine Kennung ein Athletenkonto ist, vereinsübergreifend.** Die Rolle wird vor der Mannschaft geprüft. Für eine beliebige Kennung antwortet `setPlayerActiveAsAT` jetzt „Kein Athlet.“ (kein Profil oder keine Athletenrolle) oder „Keine Berechtigung.“ (Athlet fremder oder keiner Mannschaft). Vor dem Diff hieß beides „Keine Berechtigung.“. Bewertung: Neu ist nur, dass auch dieser Endpunkt es verrät. `deletePlayerAsAT` verrät es schon und sogar genauer: Über `zeile` unterscheidet es drei Fälle, „kein Profil“ (`"unbekannt"`), „keine Athletenrolle“ (`"bleibt"`, „Kein Athlet.“) und „Athlet, nicht deiner“ (`"bleibt"`, „Keine Berechtigung.“). Und die Antwort geht ganz an den Client. Zum Abfragen braucht es die UUID; erraten lässt sie sich nicht (122 Zufallsbits). Die Rolle ist kein Gesundheitswert. Nur diesen Endpunkt zu schließen bringt nichts, solange `deletePlayerAsAT` offen bleibt. · Trigger: Ein Athletiktrainer ruft `setPlayerActiveAsAT(<fremde Kennung>, false)` oder `deletePlayerAsAT(<fremde Kennung>)` direkt auf. · Fix: in beiden Aktionen eine Antwort für alles außerhalb der eigenen Mannschaften. Entweder die Mannschaft vor der Rolle prüfen (`ownsTeam` braucht nur `team_id`) und erst danach „Kein Athlet.“ sagen, oder ein Text für alle drei Fälle; bei `deletePlayerAsAT` dazu `zeile` angleichen. Weil `deletePlayerAsAT` außerhalb des Diffs liegt, ist das größer als diese Aufgabe; Vorschlag: Ledger, `group:rechte`, nicht in ath-t4kx. · Owner: backend · Class: h — ein Athletiktrainer erfährt über eine schon vorhandene Lücke nichts Neues, und zwar nur die Rolle zu einer Kennung, die er schon kennen muss · In diff: yes (eine der beiden Stellen)

  - `src/components/hub/KaderStatusTable.tsx:43-53` (outside the list) — Problem: **Wer den letzten aktiven Athleten einer Mannschaft entfernt, sieht keine Meldung.** `if (rows.length === 0) return …` steht vor `FesteMeldung`. Nach dem Entfernen liest `router.refresh()` neu (`:40`), die Liste ist leer, und die Meldung wird nicht mehr gezeigt. Das betrifft den Erfolg mit `hinweis` („Zyklus- und VBG-Freigaben sind beendet, falls es welche gab.“) und den Fall „offen“, in dem das UPDATE committet hat. Die Rückfrage hat den Satz vorher in der Form `"vorher"` gezeigt; ganz verloren ist die Auskunft also nicht. Der Fall dieses Diffs (abgelehnt) ist nicht betroffen, weil die Zeile dann stehen bleibt. · Trigger: Athletiktrainer entfernt in `/hub/mannschaft/<id>/kader` den letzten aktiven Athleten. · Fix: die Meldung auch im leeren Zweig zeigen (frontend, eine Zeile). · Owner: frontend · Class: h — die Rückfrage hat die Auskunft schon gegeben, und kein Zustand ist falsch angezeigt · In diff: no

Class closed: n/a

Evidence:
  - **`aktivSchalten`** (`src/lib/staff/aktivSchalten.ts`, ganz gelesen). Deaktivieren: Schritt 1 ruft `sperreSetzen(!aktiv)` = `sperreSetzen(true)` (`:145`); scheitert er, endet die Funktion (`:146-154`). Schritt 2 gelingt → Ende (`:158-162`). Sonst endet sie bei `!aktiv` in jedem Fall in `:165-173`, ohne weiteren Zugriff. Ein Aufruf `sperreSetzen(false)` kommt beim Deaktivieren in keinem Zweig vor, auch nicht über `versuche`, denn das fängt jeden Wurf (`:130-138`), und die Funktion wirft nicht. Aktivieren: vorher `sperreSetzen(aktiv)` mit `aktiv = true`, jetzt `sperreSetzen(true)`, also derselbe Aufruf. Die Meldungen sind gleich geblieben: „Ergebnis unbekannt: …“, „Nicht gespeichert. … wieder wie vorher.“ und, bei gescheiterter Rücknahme, „Anmeldung freigegeben, Anzeige noch „inaktiv“…“. Das war früher der Zweig `aktiv` des Ternärs `zustand`. Weggefallen ist nur der Zweig `!aktiv`, und der ist jetzt nicht mehr erreichbar. Andere Wege, die die Sperre aufheben: `updateUserById` steht in `src/` nur in den drei Aktionen und in `change-password` (`:82`, nur `email`). Einen anderen Weg gibt es nicht.
  - **„Freigaben laufen weiter“ bei jeder Ablehnung.** 0172 ist ein `after update of active … for each row when (old.active is distinct from false and new.active = false)` (`0172:258-261`) mit `raise` in `exception when others` (`:245-248`). Bei einer Ablehnung vor dem Auslöser (Constraint, früherer Auslöser) hat er nichts beendet. Bei einer Ablehnung in ihm oder danach rollt Postgres die ganze Anweisung zurück. In beiden Fällen laufen die Freigaben weiter. Ein Konto, das schon halb deaktiviert ist (gesperrt, `active = true`), steht genauso da, weil auch der erste Versuch zurückgerollt wurde. „falls es welche gibt“ hält den Satz für Konten ohne Freigabe wahr, ebenso für neue Freigaben im halben Zustand (HGs Entscheidung, nicht erneut gemeldet). Die einzige Lücke ist eine Antwort, die als Ablehnung zählt, aber keine ist: Befund 1.
  - **Zweiter Versuch.** Das Profil bleibt nach der Ablehnung `true`, darum feuert der Auslöser beim zweiten `true → false` wieder. Die Sperre setzt der zweite Versuch erneut, `sperre:frei` kommt im Code nicht vor. Scheitert dort Schritt 1: Befund 2.
  - **Die drei Aufrufer.** `toggleActive` (`admin/players/actions.ts:373-404`) liest die Rolle nur beim Deaktivieren; scheitert das Lesen, ist sie `null`, und es kommt der Satz für beide Seiten, der auch wahr ist. `setPhysioActiveAsAT` (`hub/actions.ts:719-772`) gibt `"physio"` weiter, `setPlayerActiveAsAT` (`:860-896`) nach der neuen Prüfung immer `"player"`. Was in der Meldung ankommt: bei der Athletin „Zyklus- und VBG-Freigaben laufen weiter …“, bei Betreuern und Admin „Zyklus-Freigaben an dieses Konto laufen weiter …“, ohne Rolle beide Seiten. Das deckt sich mit dem, was 0172 bei Erfolg beendet (ath-yrj). Alle drei reichen das Ergebnis über `schreibAktion` unverändert weiter. Angezeigt wird es so: `KaderStatusTable` und `KadersettingManager` mit `still` und `FesteMeldung`. `PhysioManager:220-231, 262-267` zeigt `msg` je Zeile mit `Feedback`, auch nach `onDone`. `PlayersManager` zeigt es, außer eine Löschmeldung verdeckt es (ath-darl, nicht erneut gemeldet). Keine Komponente prüft die Meldung auf `startsWith` (grep über `src`: nur `startMeldung.ts:40`, fremder Fall). „das Konto steht noch auf „aktiv““ passt zur Oberfläche: `PhysioManager` blendet „inaktiv“ als Abzeichen ein, die Admin-Liste zeigt „deaktiviert“ (`PlayersManager:548`), die Kaderliste lässt die Zeile stehen. „beim Betreiber melden“ hat der Lead entschieden (Bericht, „Cross-agent adjustments“), darum ist es kein Befund. Hinweis: Für den Admin, der wohl selbst der Betreiber ist, ist der Satz überflüssig, falsch ist er nicht.
  - **ath-76ta.** Aufrufer von `setPlayerActiveAsAT`: `KaderStatusTable:40` und `KadersettingManager:227`. Ihre Seiten laden nur `.eq("role", "player")` (`hub/kadersetting/page.tsx:49`, `hub/mannschaft/[teamId]/kader/page.tsx:50`). `requireAthleticTrainer` lässt nur `athletic_trainer` durch (`lib/auth.ts:140-148`). Kein Bildschirm bietet die Aktion also für eine andere Rolle an, und aus der Oberfläche wird kein Aufruf abgelehnt, der heute geht. Was wegfällt: Ein Athletiktrainer kann Trainer- und Physiokonten nicht mehr über diesen Endpunkt schalten. Für Physios gibt es `setPhysioActiveAsAT` mit eigener Prüfung. Trainerkonten schaltet nur der Admin, und das ist der Zweck von ath-76ta. Die Admin-Liste nutzt `toggleActive` und ist nicht betroffen.
  - **Kontrollen** (`scripts/test-aktiv-schalten.mjs`, Diff ganz gelesen, dazu Attrappe `:279-333` und Gegenprobenlauf `:525-615`). Die Gegenproben prüfen das Rot an der **genannten Prüfung** (`rot.includes(l)`), nicht am Exitcode, und eine fehlende Stelle wird rot („Stelle genau einmal“). Gelesen, ob jede für ihren Grund rot werden kann:
    - **G16** fügt `sperreSetzen(false)` vor die Rückgabe ein → `sperre:frei` im Protokoll → rot an „Sperre bleibt“ und an „nie sperre:frei“. Das ist der Grund, den sie nennt.
    - **G17** setzt `null` statt der Rolle → rot am wörtlichen Meldungsvergleich.
    - **G18** stellt „Nicht gespeichert.“ voran → rot an „nie „Nicht gespeichert““.
    - **G19** nimmt die Rollenprüfung heraus → der Trainer kommt durch `ownsTeam` (in der Welt `team_id: TEAM`, `:266-267`) und wird geschrieben → rot an „abgelehnt, nichts geschrieben“.
    - **G5 und G6** sind jetzt Textmutationen der neuen Meldung, rot am wörtlichen Vergleich. Der Name von G5 beschreibt den alten Fehler, ihr Zahn ist der Vergleich.
    - **Teil A** prüft beim Deaktivieren `[sperren, profil:inaktiv]` auch dann, wenn die Auth-Attrappe eine zweite Antwort bereit hätte. Damit wird ein dritter Aufruf sichtbar, ehe er wirken könnte.
    - **„Zweiter Versuch“**: Ließe die Regel das erneute Sperren aus oder gäbe sie dazwischen frei, wiche das Protokoll `[gesperrt, update, gesperrt, update]` ab. Die Fehlertabelle wird lebend gelesen (`fehler[...]` in `fuehreAus`), das Löschen zwischen den Aufrufen wirkt also.
    - Enger Geltungsbereich: Dass der zweite Versuch die **Freigaben** beendet, sieht der Test nicht. Die Attrappe hat keinen Auslöser. Er sieht nur `active = false` und den Satz „… sind beendet“. Die Datenbankschicht belegt ath-yrj (`angriffe.mjs` Abschnitt 15), und der Plan nennt das so („Datenbank: unverändert“).
    - Mutationen habe ich nicht selbst gefahren (Tiefe standard). Ihr Rot hat backend mit `ZEIGE=1` gelesen (backend-1, Evidence).
  - **Läufe:**
    - `node scripts/check.mjs aktiv` → „GRUEN – tsc und 1 Testskripte (43.3 s)“.
    - `node scripts/check.mjs zugang` → „GRUEN – tsc und 5 Testskripte (16.3 s)“.
    - `git status --untracked-files=all --short` danach: leer.
  - **Beads:** `bd list --label finding --status deferred`, durchsucht nach `aktivSchalten`, „ohne Status“, „Kein Athlet“, „sperren fehlgeschlagen“. ath-ksuk deckt die Ursache von Befund 1. ath-1p4 nennt bei `deletePlayerAsAT` nur den Lesefehler, nicht das Orakel. Zu Befund 2 und 3 habe ich keinen Bead gefunden.
  - **Fehlerfamilien:**
    - Halb umgestellt: Alle Aufrufer und Anzeigestellen per `grep` gesucht, siehe oben. Die alte Meldung „wieder wie vorher“ steht nur noch im Zweig des Aktivierens und im Test.
    - Zweite Antwort: Der Satz `"weiter"` kommt aus derselben Rollen-Weiche wie `freigabenBeendetSatz`.
    - Flüchtigkeit: Die neuen deutschen Texte nutzen „…“, ASCII-Anführungszeichen nur in ASCII-Kommentaren des Tests.
    - Zahlen: Die Kommentare enthalten keine neue Zahl. `876000h` ≈ 100 Jahre: 876000 / 24 / 365 = 100.
  - Plan, Akzeptanzkriterien: alle vier am Code erfüllt (Sperre bleibt; Meldung nennt Sperre, Anzeige, Freigaben, nächsten Schritt; zweiter Versuch deaktiviert; Aktivieren gleicher Aufruf und gleiche Meldungen).

Not checked: das Bild der Meldung in den vier Komponenten (Länge der Meldung auf dem iPad, Umbruch; laut Plan kein Geräte-Durchgang; die Meldung hat rund 250 Zeichen plus Ursache, geschätzt, ungeprüft); ob postgrest-js bei einer Gatewayseite wirklich `code` undefiniert liefert (nur aus `ARCHITEKTUR.md:578` und dem Kopf von `ohneAntwort`, nicht am Quelltext von postgrest-js geprüft); ob GoTrue eine erneute Sperre auf ein gesperrtes Konto annimmt (kein Stack); Ladezeit (keine Seite und keine Abfrage geändert); Statistik (keine Kennzahl); der volle `check.mjs`-Lauf und `next build` (laut Brief grün an diesem Stand, nicht wiederholt).

Blocked tool calls: none. Ein `grep` mit einem Pfad in eckigen Klammern scheiterte an der Mustererweiterung von zsh („no matches found“). Das war ein Fehler im Aufruf, keine Sperre. Danach habe ich den Pfad in Anführungszeichen gesetzt. Eine Suche nach `0172_deaktivieren_*` fand die Datei nicht (falscher Name), danach habe ich sie mit `find` gesucht.

Vorschlag für Beads (Lead): Befund 1 als Notiz an ath-ksuk („aktivSchalten: nach ath-t4kx sagt die Meldung bei Gatewayfehler bestimmt ‚steht noch auf aktiv, laufen weiter‘“); Befund 2, 3 und 4 als h-Funde (2, 3: `group:rechte` bzw. Meldungen; 4: frontend), Size S, S (bzw. M mit `deletePlayerAsAT`), S. ath-76ta kann als `fixed → ath-t4kx` geschlossen werden: Die Prüfung steht, G19 hat Zähne, und keine Oberfläche verliert etwas.

## Backend report — ath-t4kx (Pass 2: critical-diff-1, Befunde 1–3)
Did:
- `src/lib/staff/aktivSchalten.ts`
  - **Befund 1:** `Antwort` hat jetzt `status?: number`, und `versuche` ruft `ohneAntwort(a.error, status)` mit dem Status der ganzen Antwort. Eine Gatewayseite ohne JSON beim Profil kommt jetzt im bestehenden Zweig „offen“ an, nicht mehr als „abgelehnt“. Beim Deaktivieren heißt das: „Anmeldung gesperrt; ob die Anzeige „inaktiv“ zeigt, ist unbekannt. …“ statt „steht noch auf „aktiv““. Beim Aktivieren: Sperre wieder setzen, dann „Ergebnis unbekannt: Die Anmeldung ist wieder gesperrt; …“. Beide Zweige gab es schon. Geändert ist nur dieser Aufrufer; die anderen Stellen aus ath-ksuk bleiben, wie sie sind.
  - **Befund 2:** neue Konstante `SCHON_GESPERRT = "War die Anmeldung schon gesperrt, bleibt sie es."` und `mitNachsatz(t)`. Scheitert beim Deaktivieren Schritt 1, enden beide Meldungen mit diesem Satz; die Ursache bekommt vorher einen Punkt (`satz`). Beim Aktivieren bleibt der Text Zeichen für Zeichen gleich (`aktiv ? t : …`).
  - Kommentare nennen den Grund und den Befund.
- `src/app/hub/actions.ts`, nur `setPlayerActiveAsAT` (**Befund 3**): Zuerst kommt die Mannschaft (`!prof?.team_id || !ownsTeam(…)` → „Keine Berechtigung.“), danach die Rolle (`prof.role !== "player"` → „Kein Athlet.“). Die Variable `teamId` fällt weg. `deletePlayerAsAT` bleibt unverändert, wie der Brief es verlangt.
- `scripts/test-aktiv-schalten.mjs` (156 → 223 Prüfungen):
  - **Teil A:**
    - Die Meldungen von Schritt 1 (abgelehnt, ohne Netz, Wurf) werden für beide Richtungen wörtlich geprüft, also beim Deaktivieren mit dem Satz und beim Aktivieren ohne ihn.
    - Profil mit Gateway 504 ohne JSON (`{ error: { message: <Seite> }, status: 504 }`): Das Protokoll und der Anfang der Meldung im Zweig „offen“ werden für beide Richtungen geprüft.
    - Gegenfall: 503 mit `code: "PGRST002"` bleibt „abgelehnt“.
  - **Teil B:**
    - Die Attrappe kann jetzt eine ganze Antwort mit Status liefern (`{ antwort }`).
    - Gateway 504 beim Profil, an allen vier Deaktivier-Fällen. Erwartet werden die Meldung „offen“ wörtlich, Protokoll `[sperre:gesperrt, profiles:update]` und ein Profil, das aktiv bleibt.
    - Gateway 504 an den drei Aktivier-Aktionen. Erwartet werden die Meldung wörtlich und das Protokoll `[sperre:frei, profiles:update, sperre:gesperrt]`.
    - Schritt 1 abgelehnt bzw. ohne Antwort, an allen vier Deaktivier-Fällen: Die Meldung mit dem Satz wird wörtlich geprüft, das Profil bleibt unberührt.
    - **Der Auslöser von Befund 2 selbst**, je Fall: Der erste Versuch scheitert an 0172, beim zweiten lehnt der Anmeldedienst ab. Erwartet werden die Meldung wörtlich und das Protokoll `[gesperrt, update, gesperrt]`.
    - Beim Aktivieren (`toggleActive` abgelehnt, `setPhysioActiveAsAT` ohne Antwort) erscheint der Satz nicht.
    - ath-76ta/Befund 3: Neu in der Welt sind die Mannschaft `t2` mit einem fremden Trainer und einer fremden Athletin.
      - Der Trainer der eigenen Mannschaft bekommt (sperren und freigeben) weiter „Kein Athlet.“, nichts wird geschrieben.
      - Der fremde Trainer, die fremde Athletin, der Physio ohne `team_id` und eine Kennung ohne Profil bekommen „Keine Berechtigung.“, nichts wird geschrieben.
      - Fremder Trainer und fremde Athletin bekommen dieselbe Antwort.
    - **Bewusst umgestellt:** Pass 1 erwartete „ohne Profil → Kein Athlet.“ und „Physio → Kein Athlet.“. Beides heißt jetzt „Keine Berechtigung.“; der Kopf des Tests sagt das.
  - **Teil G:**
    - G19 sucht die Rollenzeile an ihrer neuen Stelle.
    - Neu ist G20: `versuche` ohne Status.
    - Neu ist G21: der Satz fehlt.
    - Neu ist G22: der Satz kommt auch beim Aktivieren.
    - Neu ist G23: die Rolle wird vor der Mannschaft geprüft, also der Stand von Pass 1.

Why:
- **Befund 1, an den Bibliotheken geprüft, nicht vermutet** (beide Version 2.108.1, je nur eine Kopie unter `node_modules/@supabase/`):
  - postgrest-js, `dist/index.cjs`, `processResponse`:
    - `:380` `let status = res.status`.
    - Eine Antwort, die nicht ok ist und kein JSON enthält, wird zu `:432` `error = { message: body }`, also ohne `code` und ohne `status`.
    - `:436-443` gibt `{ error, data, count, status, statusText }` zurück. Der Status steht also auf der Antwort.
    - Netzfehler kommen mit `code: ""` und `status: 0` (`:356-367`).
  - auth-js, `lib/fetch.js` `handleError`:
    - `:38-40`: 502/503/504/52x/530 werden zu `AuthRetryableFetchError(…, error.status)`. Der Status steht also auf dem Fehler, und der Name reicht `ohneAntwort` schon.
    - `GoTrueAdminApi.updateUserById` (`:698-701`) gibt `{ data: { user: null }, error }` ohne Status auf der Antwort zurück.
  - Für den Anmeldedienst ändert der Fix darum nichts (`a.status` ist dort `undefined`). Für PostgREST greift er.
  - `ohneAntwort` wertet den Status der Antwort nur bei einem Fehler **ohne** Code aus (`actionGuard.ts:150`). Eine Antwort von PostgREST selbst (PGRST002 bei 503) bleibt deshalb „abgelehnt“; Teil A prüft das.
- **Befund 2:** Der Satz ist bedingt, weil die Regel den ersten Versuch nicht kennt. Er stimmt beim ersten Versuch, und er stimmt beim zweiten. Er steht am Ende, wie der Brief es verlangt; damit der Satz davor endet, bekommt die Ursache einen Punkt.
- **Befund 3:** Außerhalb der eigenen Mannschaften antwortet der Endpunkt jetzt immer gleich. Nur wer ein Konto **seiner** Mannschaft schaltet, das kein Athletenkonto ist, liest „Kein Athlet.“. Ein Staff-Konto der eigenen Mannschaft wird weiter abgelehnt, und nichts wird geschrieben. Für die Oberfläche ändert sich nichts: Beide Listen laden nur `role = 'player'` der eigenen Mannschaft (Pass 1).

Evidence:
- `node scripts/test-aktiv-schalten.mjs`: „OK – 223 Pruefungen gruen“.
- `node scripts/check.mjs aktiv`: „GRUEN – tsc und 1 Testskripte (7.1 s)“.
- `node scripts/check.mjs zugang`: „GRUEN – tsc und 5 Testskripte (8.0 s)“.
- `node scripts/check.mjs -q` (im Hintergrund, nach der letzten Änderung): „GRUEN – tsc und 160 Testskripte (340.4 s)“, Exit 0.
- `scripts/stack-env.sh npx next build` (danach, nicht gleichzeitig): „✓ Compiled successfully“, 72/72 Seiten, Routenliste vollständig. Die Warnung zu Browserslist war schon vorher da.
- **Kontrollen, Rot gelesen mit `ZEIGE=1` (Teil B/G, echte Aktionen):**
  - **G20** (Befund 1, `ohneAntwort(a.error)`): rot an „toggleActive Athletin / toggleActive Physio / setPlayerActiveAsAT / setPhysioActiveAsAT Gateway 504 ohne JSON: Zweig „offen““ und an „toggleActive / setPlayerActiveAsAT / setPhysioActiveAsAT aktivieren, Gateway 504 ohne JSON: wieder gesperrt, unbekannt“.
  - **G21** (Befund 2, Satz fehlt): rot an „… Sperre abgelehnt: Meldung mit bedingtem Satz“, „… Sperre ohne Antwort: …“ und „… zweiter Versuch, Sperre abgelehnt: …“, je an allen vier Fällen.
  - **G22** (Satz auch beim Aktivieren): rot an „toggleActive aktivieren, Freigabe abgelehnt: ohne bedingten Satz“ und „setPhysioActiveAsAT aktivieren, Freigabe ohne Antwort: ohne bedingten Satz“.
  - **G23** (Befund 3, Rolle vor Mannschaft): rot an „setPlayerActiveAsAT fremder Trainer sperren“, „… Physio sperren (ohne team_id)“, „… ohne Profil“ und „… fremde Mannschaft: gleiche Antwort für Trainer und Athletin“. In allen Fällen kam „Kein Athlet.“ statt „Keine Berechtigung.“.
  - **G19** (ohne Rollenprüfung): weiter rot an „Trainer sperren / Trainer freigeben: abgelehnt, nichts geschrieben“. Hier kommt der Trainer der eigenen Mannschaft durch, und es wird geschrieben.
  - Auch G1–G18 bleiben rot an ihren Stellen.
- **Teil A gegen Mutanten der Regel**, Kopie in Scratch (`…/backend/pass2/lib/`, dazu `actionGuard.ts` und `db/schreiben.ts`), aufgerufen mit `node scripts/test-aktiv-schalten.mjs <Kopie>`:
  - Die heile Kopie: 223 grün.
  - A1, `ohneAntwort(a.error)`: 2 von 223 rot, „Aktivieren / Deaktivieren: Profil Gateway 504 ohne JSON → Zweig „offen““. Das Protokoll unterscheidet die Fälle nicht, weil das Aktivieren in beiden wieder sperrt; den Zahn hat die Meldung.
  - A2, Satz weg: 3 rot, „Deaktivieren: Sperre abgelehnt / ohne Netz / Wurf → Meldung woertlich“.
  - A3, Satz auch beim Aktivieren: 3 rot, „Aktivieren: Sperre abgelehnt / ohne Netz / Wurf → Meldung woertlich“.
- **Was die Kontrollen nicht sehen:**
  - ob ein echtes Gateway genau diese Antwort liefert: Die Form ist aus dem Quelltext von postgrest-js abgeleitet, nicht gemessen; kein Stack, keine Datenbank, wie verlangt.
  - ob GoTrue eine zweite Sperre annimmt
  - das Bild der Meldungen
- **Halb umgestellt, gesucht mit `grep` über `src` und `scripts`:**
  - Nach „sperren fehlgeschlagen“, „Ob die Anmeldung“, „Kein Athlet“ und „schon gesperrt“: Keine Komponente und kein anderes Testskript prüft diese Texte. „Kein Athlet.“ steht sonst nur in `deletePlayerAsAT` (unverändert) und in Meldungen anderer Aktionen („Kein Athlet gewählt.“ usw.).
  - Nach `ohneAntwort(`: `aktivSchalten` reicht den Status jetzt weiter. Ohne Status sind noch `admin/monitoring/tracker/actions.ts:191`, `lib/cycle/zuruecknehmen.ts:127` und `app/training/actions.ts:330`. Die dritte steht als Notiz schon in ath-ksuk, fehlt aber in `ARCHITEKTUR.md` Zeile 578.
- `git status --short` danach: nur die drei Dateien, die zu mir gehören.

**Für `ARCHITEKTUR.md`: nur was von Pass 1 abweicht** (docs-Durchgang):
- **Zeile 578:** „drei direkte Aufrufer ohne Status bleiben offen: `admin/monitoring/tracker/actions`, `lib/staff/aktivSchalten`, `lib/cycle/zuruecknehmen`“ ersetzen durch „direkte Aufrufer ohne Status bleiben offen: `admin/monitoring/tracker/actions`, `lib/cycle/zuruecknehmen`, `app/training/actions` (Freigabe des Datums in `coreSave`; ath-ksuk); `lib/staff/aktivSchalten` reicht seit ath-t4kx `antwort.status` weiter“.
- **Zeile 580:** In der Antwort aus Pass 1 „`setPlayerActiveAsAT` schaltet nur Konten mit `role = 'player'` (sonst „Kein Athlet.“, wie `deletePlayerAsAT`, ath-76ta)“ ersetzen durch „`setPlayerActiveAsAT` prüft erst die Mannschaft, dann die Rolle: Alles außerhalb der eigenen Mannschaften (auch ohne Profil) bekommt „Keine Berechtigung.“, nur ein Nicht-Athletenkonto der eigenen Mannschaft bekommt „Kein Athlet.“, und nichts wird geschrieben (ath-76ta, ath-t4kx); `deletePlayerAsAT` prüft noch die Rolle zuerst (eigener Befund)“. Dazu nach „… nie „Nicht gespeichert““ einfügen: „Scheitert beim Deaktivieren schon die Sperre (abgelehnt oder ohne Antwort), endet die Meldung mit „War die Anmeldung schon gesperrt, bleibt sie es.“, beim Aktivieren nie. Eine Gatewayseite ohne JSON beim Profil (Status auf der Antwort, kein Code) zählt als „offen“, nicht als Ablehnung“.
- **Zeile 581, Prüfung:** „Gegenproben G1–G19 (…)“ aus Pass 1 ersetzen durch „Gegenproben G1–G23 (… G19 `setPlayerActiveAsAT` ohne Rollenprüfung, G20 `versuche` ohne Status, G21 ohne Satz nach gescheiterter Sperre, G22 Satz auch beim Aktivieren, G23 Rolle vor Mannschaft)“.
- **Zeile 605:** in der Klammer aus Pass 1 nach „`setPlayerActiveAsAT` nur für Athleten“ ergänzen: „, außerhalb der eigenen Mannschaften immer „Keine Berechtigung.“; Gateway 504 ohne JSON als „offen“; Satz „schon gesperrt“ nach gescheiterter Sperre beim Deaktivieren“.

Questions raised:
- none (keine Frage an den Lead nötig).
- **Zur Kenntnis (Datenschutz, zur Weitergabe an critical):** Die Rolle einer fremden Kennung verrät jetzt nur noch `deletePlayerAsAT` (Rolle vor Mannschaft, `zeile` mit drei Fällen). Das bleibt der eigene Befund, wie im Brief.

Blockers: none

Blocked tool calls: none. Zurückgelassen in Scratch (gehört dem Lead): `…/backend/pass2/lib/{staff/aktivSchalten.ts, actionGuard.ts, db/schreiben.ts}`. `aktivSchalten.ts` ist dort die Mutante A3, nicht die heile Fassung.

**Vorschlag für Beads (Lead):**
- ath-ksuk, Notiz: „lib/staff/aktivSchalten reicht den Status seit ath-t4kx weiter (Fold, critical-diff-1 Befund 1); offen bleiben tracker/actions, cycle/zuruecknehmen, training/actions (coreSave)“, dazu `src/lib/staff/aktivSchalten.ts` aus `Files:` nehmen.
- Befund 2 als `fixed → ath-t4kx`.
- Befund 3, nur für `setPlayerActiveAsAT`, als `fixed → ath-t4kx`. Den Rest für `deletePlayerAsAT` als h-Fund erfassen (`group:rechte`, Size S).

## Critical review — ath-t4kx
Reviewing: diff at c35946e (`git diff bb33dba..c35946e`), depth standard, round 2
Verdict: pass

Findings:
  - `src/lib/staff/aktivSchalten.ts:145` — Problem: **Die Gatewayseite kommt ungekürzt in die Meldung.** `versuche` gibt `messageOf(a.error.message)` weiter, und bei einem 504 ohne JSON ist `message` die ganze HTML-Seite (postgrest-js `:432`). `actionGuard` kürzt genau diesen Fall auf 200 Zeichen (`technik`, `MAX_TECHNIK`, `:153-158`: „eine Gatewayseite kommt ganz als `message`“). `aktivSchalten` kürzt nicht. Vorher stand dieselbe Seite in der Meldung „abgelehnt“, neu ist also nur der Zweig. Der Test schreibt aber jetzt die ungekürzte Seite als Erwartung fest (`GATEWAY_SEITE` in Teil B). · Trigger: 502/504 mit HTML-Seite beim Profil-UPDATE. Die Meldung zeigt dann die ganze Seite; eine Seite von Cloudflare hat einige KB (geschätzt, ungeprüft). · Fix: `technik` exportieren und in `versuche` auf den Text anwenden; die Erwartung im Test anpassen. · Owner: backend · Class: h — es geht nur um die Länge einer Fehlermeldung, kein Zustand ist falsch und keine Daten kommen zu jemandem · In diff: yes (Zeile 145 und Test), Ursache vor dem Diff

Class closed: yes. Die Achsen von Befund 1 bis 3 sind abgedeckt: Status, Satz beim Deaktivieren, Satz beim Aktivieren, Reihenfolge Mannschaft/Rolle und ein Aufrufer, der den Status verliert. Offen bleibt nur eine Laufzeitfrage, die keine Kontrolle im Code klären kann: ob GoTrue eine bestehende Sperre bei einer gescheiterten erneuten Sperre stehen lässt (siehe Evidence, Satz).

Evidence:
  - **Befund 1: geschlossen.** Ich habe die installierten Bibliotheken selbst gelesen, beide in Version 2.108.1 (`package.json`).
    - postgrest-js `dist/index.cjs`, `processResponse`:
      - `:380`: `status = res.status`.
      - Nicht ok und kein JSON: `:432` `error = { message: body }`, ohne `code`.
      - `:436-443`: Status und Fehler kommen in derselben Antwort zurück.
      - Netzfehler: `code: ""`, `status: 0` (`:356-367`).
    - Die Aufrufer geben den Builder unverändert zurück (`admin/players/actions.ts:399`, `hub/actions.ts:766`, `:895`). `await` liefert also die ganze Antwort mit `status`.
    - auth-js:
      - `updateUserById` (`GoTrueAdminApi.js:689-703`) gibt `{ data, error }` ohne Status zurück. `a.status` ist dort `undefined`, für den Anmeldedienst ändert sich also nichts.
      - 502/503/504/52x/530 werden zu `AuthRetryableFetchError` (`lib/fetch.js:38-40`), ein Netzfehler auch, mit Status 0 (`:122`).
    - **Kann eine echte Ablehnung jetzt als „offen“ gelten?** Nur bei einem Fehler **ohne** `code` mit Status 0/502/503/504/52x/530 (`actionGuard.ts:146-151`). PostgREST und Postgres antworten immer mit Code: SQLSTATE oder PGRST, auch bei 503/504. Das bleibt „abgelehnt“, Teil A prüft es mit PGRST002. Ohne Code bleibt nur eine Seite des Gateways. Ist das Gateway selbst vor Postgres gescheitert, wurde nichts geschrieben. Die Meldung sagt dann „unbekannt“, und aus Sicht der App stimmt das. Zu einer falschen Aussage führt es nicht.
    - **Kann ein „offen“ als Ablehnung gelten?** Nur bei Antworten ohne Code, deren Status nicht in der Liste steht. Beispiele: ein HTML-500 eines Proxys oder eine 2xx-Antwort mit einem Körper, der kein JSON ist. Ein UPDATE ohne `select` bekommt von PostgREST 204 und einen leeren Körper (`:386-387`), das ist kein Fehler. Beide Fälle verlangen einen Proxy, der sich anders verhält als der von Supabase. Ich kann das nicht prüfen und habe es nicht gemessen. Die Liste gehört `actionGuard` und liegt außerhalb dieses Diffs. Vorschlag: eine Notiz an ath-ksuk, kein eigener Befund.
    - Was der Fix verändert: Beim Aktivieren mit 504 kommt jetzt „Ergebnis unbekannt: Die Anmeldung ist wieder gesperrt …“ statt „Nicht gespeichert … wieder wie vorher“. Das ist richtiger, und den Zweig gab es schon (`:196-200`).
  - **Befund 2: geschlossen.** `mitNachsatz` hängt den Satz nur bei `!aktiv` an, und nur in den beiden Zweigen von Schritt 1 (`:160`, `:165`, `:170`). In keinem anderen Zweig steht er.
    - **„War die Anmeldung schon gesperrt, bleibt sie es.“ stimmt in jedem dieser Fälle:**
      - Abgelehnt: Die Anfrage setzt nur `ban_duration: "876000h"`. `sperre:frei` kommt beim Deaktivieren in keinem Zweig vor (Runde 1, und G16 steht).
      - Offen: Kam die Anfrage an, ist die Person danach gesperrt. Kam sie nicht an, bleibt der alte Stand.
      - Erster Versuch an einem aktiven Konto: Die Anmeldung war nicht gesperrt. Der Satz ist bedingt und bleibt darum wahr.
      - Konto ohne Auth-Nutzer (GoTrue 404): Der Satz ist ebenfalls wahr, denn ohne Auth-Nutzer gibt es keine Anmeldung.
    - Annahme, nicht geprüft (kein Stack): Eine gescheiterte PUT-Anfrage an GoTrue nimmt eine bestehende Sperre nicht zurück.
    - Nicht abgedeckt, und das ist Absicht: Jemand anderes aktiviert dasselbe Konto gleichzeitig. Der Satz spricht nur über diese Anfrage.
    - `satz()` setzt vor den Satz einen Punkt. Ein leerer Text wird über `messageOf` zu „Unbekannter Fehler.“ (`actionGuard.ts:53`), es entsteht also kein „: .“.
  - **Befund 3: geschlossen für `setPlayerActiveAsAT`** (`hub/actions.ts:877-883`).
    - Ohne Profil, ohne `team_id`, fremde Mannschaft: „Keine Berechtigung.“. „Kein Athlet.“ kommt nur bei einem Konto der eigenen Mannschaft.
    - `ownsTeam` (`:66-78`) verwirft einen Lesefehler und gibt `false` zurück. Die Prüfung schlägt also geschlossen fehl, und das war schon vorher so.
    - Für die Oberfläche ändert sich nichts: Die Listen laden nur Athleten der eigenen Mannschaft (Runde 1).
    - Was übrig bleibt: Nur wenn `team_id` gesetzt ist, läuft eine zusätzliche Abfrage. „Keine Mannschaft“ und „fremde Mannschaft“ ließen sich also höchstens an der Laufzeit unterscheiden. Dafür braucht es die UUID, und `deletePlayerAsAT` verrät mehr (ath-m2to). Kein Befund.
  - **Kontrollen G19–G23** (Test-Diff ganz gelesen). Die Gegenproben laufen bei jedem Lauf mit. Sie prüfen, ob die Stelle genau einmal vorkommt, und das Rot an der **genannten** Prüfung (`rot.includes(l)`, `:743-755`).
    - **G20** nimmt den Status weg. Rot erwartet an den Prüfungen „Gateway 504“ in Teil B, also an den echten Aktionen. Teil B liefert über `{ antwort }` die ganze Antwort mit Status (`:337`). Ließe ein Aufrufer den Status fallen, etwa mit `({ error }) => ({ error })`, würde Teil B an allen vier Fällen beim Deaktivieren und allen drei beim Aktivieren rot. Damit ist auch „halb umgestellt“ abgedeckt.
    - **G21 und G22** vergleichen den Wortlaut, im ersten und im zweiten Versuch und für beide Richtungen.
    - **G23** setzt die Rolle wieder vor die Mannschaft und wird rot an „fremde Mannschaft: gleiche Antwort“.
    - **G19** nimmt nur die Rollenzeile heraus. Dann kommt der Trainer der eigenen Mannschaft durch, und es wird geschrieben.
    - Die Bedingung „mit Code bleibt abgelehnt“ prüft Teil A (PGRST002), nicht eine Gegenprobe. Die Logik dafür steht in `actionGuard` und hat sich nicht geändert.
  - **Läufe:**
    - `node scripts/check.mjs aktiv` → „GRUEN – tsc und 1 Testskripte (22.6 s)“. Weil die Gegenproben in jedem Lauf mitlaufen, sind G19–G23 damit an ihren genannten Stellen rot.
    - `git status --untracked-files=all --short` danach: leer.

Not checked:
  - Ob Supabase-Gateways eine Seite mit `code` liefern. Gemessen habe ich nichts: kein Netz, keine Datenbank.
  - Wie GoTrue eine erneute oder gescheiterte Sperre auf einem gesperrten Konto behandelt (kein Stack).
  - Das Bild der längeren Meldungen.
  - Der volle `check.mjs`-Lauf und `next build`: Laut Brief sind beide an diesem Stand grün.
  - Ladezeit und Statistik: Keine Seite, keine Abfrage und keine Kennzahl wurden geändert.

Blocked tool calls: none

Vorschlag für Beads (Lead):
  - Den Befund oben als h-Fund erfassen, Size S, oder in dieser Aufgabe als kleinen Pass beheben, weil er im Diff liegt.
  - Eine Notiz an ath-ksuk: „Status ohne Code außerhalb der Liste (HTML-500 eines Proxys, 2xx ohne JSON) zählt als abgelehnt; nicht gemessen“.
  - Die Befunde 1, 2 und 3 aus Runde 1 können als `fixed → ath-t4kx` gelten. Befund 1 betrifft nur `aktivSchalten`, die anderen Stellen bleiben bei ath-ksuk.

## Dokumentationsbericht — ath-t4kx (mit ath-76ta), Durchgang 1

Did:
- `ARCHITEKTUR.md`: Zeile „Konto aktiv/inaktiv schalten“ (Sperre bleibt beim Deaktivieren, `deaktivierenAbgelehntMeldung`, Satz „schon gesperrt“, Gateway als „offen“, Rollenprüfung in `setPlayerActiveAsAT`, angenommener Preis); Zeile „Was endet …“ (`"weiter"`, „nie bei Misserfolg“ entfernt, Grenze „offene Frage an HG“ ersetzt, G1–G23); Prüfzeile am Ende; Zeile `ohneAntwort` (Aufrufer ohne Status nach Pass 2).
- `docs/aenderungen.md`: neue Zeile ath-t4kx am Ende; Zeile ath-yrj (alte Meldung „Nicht gespeichert …“ entfernt, „Offen: Frage an HG“ ersetzt); Zeile B-34 um „beim Deaktivieren seit ath-t4kx nicht mehr“ ergänzt.
- `docs/grosses-update.md`: neuer Abschnitt „ath-t4kx“ vor „3. Nach dem Update“ (nur Code, Preis, Meldung, zwei Häkchen, Grenzen); Abschnitt „0172“ (Satz zum Scheitern, Ausweg „danach die Konten noch einmal deaktivieren“); 2.5 (Hinweis bei „0133 nie erneut“).
- `docs/fehlerarchiv.md`: eine Zeile ath-76ta, Muster „Oberfläche mit Sperre verwechselt“ (kein vorhandener Eintrag dazu).

Why:
- Alle Wortlaute aus `src/lib/staff/aktivSchalten.ts` und `src/app/hub/actions.ts` (geprüft mit `git grep`: `deaktivierenAbgelehntMeldung`, `SCHON_GESPERRT`, `freigabenBeendetSatz(…, "weiter")`, „Kein Athlet.“/„Keine Berechtigung.“); Zahl 223 Prüfungen und G1–G23 aus Backend Pass 2 (nicht selbst neu gelaufen). Pass 2 gilt, Pass 1 ist überholt (Rolle nach Mannschaft, „Betreiber“, „weiter“).
- Der Grosse-Update-Abschnitt sagt „keine Migration“ aus dem Diff (3 Dateien: `scripts/test-aktiv-schalten.mjs`, `src/app/hub/actions.ts`, `src/lib/staff/aktivSchalten.ts`). Die Suche nach „wie vorher“, „Rücknahme“, „offene Frage“ fand in `grosses-update.md` keine Stelle, die die Rücknahme der Sperre behauptet; die „ath-yrj wartet auf HG“-Zeile (Zugangstoken) betrifft etwas anderes und bleibt.
- Offene Beads gelesen mit `bd show`: ath-ksuk (Rest: tracker/actions, cycle/zuruecknehmen, training/actions), ath-m2to (`deletePlayerAsAT` verrät Rolle), ath-w9l3 (Kaderliste ohne Meldung beim letzten Athleten), ath-darl (alte Löschmeldung verdeckt Fehlermeldung in `PlayersManager`).
- Prüfungen: `node scripts/check.mjs migrations` GRÜN, `node scripts/check.mjs belege` GRÜN (je 1 Testskript, 2.5 s und 1.9 s).

Left for the lead:
- Die Zeile in `aenderungen.md` ist „implementiert“ formuliert, ohne CI/Freigabe-Wort; kein Wort zum Ausgang des Tasks.
- Die zweite Prüfrunde läuft parallel; ändert sie Wortlaut oder Testzahl (223, G1–G23), müssen die Zeilen in ARCHITEKTUR (3 Stellen), `aenderungen.md` und dem Abschnitt „ath-t4kx“ nachgezogen werden.
- Beads-Vorschläge aus Backend Pass 2: ath-ksuk Notiz/Files (steht schon in der Notiz), ath-76ta als `fixed → ath-t4kx`, Befund 2 und 3 als fixed.

Task summary (draft for HG):
Beim Deaktivieren bleibt die Anmeldesperre jetzt immer, auch wenn die Datenbank das Profil ablehnt (z. B. weil das Beenden der Freigaben nach 0172 scheitert). Der Preis, den du angenommen hast: Das Konto steht danach in jeder Liste auf „aktiv“, die Freigaben laufen weiter, und die Sperre fällt erst, wenn ein zweiter Versuch gelingt und jemand das Konto aktiviert. Die Meldung sagt das und nennt den nächsten Schritt („beim Betreiber melden“). Eine Gatewayseite beim Profil gilt als „offen“, nicht als abgelehnt. Aktivieren ist unverändert. Mit ath-76ta schaltet der Athletiktrainer über den Endpunkt nur noch Athletenkonten der eigenen Mannschaft. Keine Migration, keine Reihenfolge. Zum Anklicken gibt es nichts: Der Fehlerfall lässt sich an der Oberfläche nicht auslösen, die Meldung hat niemand im Browser gesehen; kein GitHub-Lauf. Offen: ath-ksuk (Rest), ath-m2to, ath-w9l3, ath-darl.

Questions raised:
- Die Frage in `ARCHITEKTUR.md` (Zeile „Was endet …“) und `aenderungen.md`, ob die Sperre bleibt, ist beantwortet und aus beiden entfernt.
- Der Satz „eine offene Sitzung läuft bis zum Ablauf des Tokens weiter (lokal 3600 s, echt ungeprüft)“ stammt aus dem Plan, nicht aus einer Messung; im Text als ungeprüft gekennzeichnet.
- Im Abschnitt „ath-t4kx“ steht „Betreiber (HG)“; der Backend-Bericht merkt an, dass „Betreiber“ in `consent-actions.ts` nicht vorkommt (nur in anderen Dateien). Keine Auswirkung auf die Doku.
- Die Zeile `ohneAntwort` in `ARCHITEKTUR.md` nennt `app/training/actions` (`coreSave`) als Aufrufer ohne Status; das kommt aus ath-ksuk (Notiz: nach dem Merge von ath-2su), nicht aus diesem Diff. Ob ath-2su schon auf `entwicklung` ist, habe ich nicht geprüft.

Blocked tool calls: none
