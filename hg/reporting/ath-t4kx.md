# Report — ath-t4kx

## Task: ath-t4kx
Bead: ath-t4kx (mit ath-76ta) · Branch: task/ath-t4kx-sperre-bleibt
Plan: hg/implementation_plan/ath-t4kx.md — Deaktivieren: Anmeldesperre bleibt bei jeder Ablehnung. Review depth: standard.

### Dispatched
- critical (Plan, Runde 1): Entwurf gegen den Code a7ac00d → concerns, 8 Befunde, eingearbeitet. Bericht: evidence/ath-t4kx/critical-plan-1.md
- backend: Durchgang 1 · dispatch ctx_eb8fa127986d · worktree /Users/lukaslue/orca/workspaces/athlenergy/ath-t4kx-sperre-bleibt → fertig (bb33dba), check.mjs grün (160 Testskripte), next build grün
- critical: Diff, Runde 1, an bb33dba · dispatch ctx_e5e8a55340a4 · worktree ath-t4kx-diff-r1 → **pass**, 4× h
- backend: Durchgang 2: Befunde 1, 2, 3 · dispatch ctx_08812e37f00a · worktree ath-t4kx-sperre-bleibt → läuft

### Cross-agent adjustments
- Gate A am 30.12.2026 durch HG („Ja“); Antworten stehen im Plan. Die überarbeitete Fassung wurde nicht erneut geprüft.
- backend 1 fragte zum Wortlaut. Entscheidung Lead: „beim Betreiber melden“ für alle statt „beim Admin“ (auch der Admin selbst kann der Bediener sein); der Hinweis auf den Knopf „entfernen“ entfällt, der Knopf trägt den Namen nicht sichtbar.

### Blocked tool calls

### Review

### Findings routed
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
