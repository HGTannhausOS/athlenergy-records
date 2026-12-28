# Report — ath-pz7.19

Plan: `hg/implementation_plan/ath-pz7.19.md` · Branch: `task/ath-pz7.19-vbg-export-protokoll` (ab b6546b7)

### Dispatched
- Planprüfung (critical, b6546b7): concerns, eingearbeitet

### Cross-agent adjustments

### Specialist reports

#### Backend 1

## Backend report — ath-pz7.19
Did:
- **Backend 1** — `src/app/admin/progress/vbg/export-actions.ts`: Der Eintrag in `vbg_export_log` steht jetzt in `try/catch`. Scheitert er (Antwort mit `error` **oder** Wurf), schreibt die Aktion eine Zeile ins Server-Protokoll (`"Exportprotokoll fehlgeschlagen:", "buildVbgExport", <Code | "ohne Code" | "Wurf">`, keine Datenbankmeldung) und gibt `{ ok: false, message: NICHT_EXPORTIERT_OHNE_PROTOKOLL }` zurück. Der Wortlaut ist der aus dem Plan, als Modulkonstante (nicht exportiert, in einer `"use server"`-Datei erlaubt). Der Erfolg meldet nur noch „Export erstellt.“; `hinweisWenn` und sein Import sind weg. Der veraltete Kommentar aus ath-pz7.15 ist durch einen neuen ersetzt (Anlass, Regel, Testskript).
- **Backend 2** — `src/lib/vbg/types.ts`: `VbgExportResult` ist jetzt eine Unterscheidung. `ok: false` hat nur `message`, die Datenfelder sind dort `?: never`. `ok: true` verlangt `base64`, `filename`, `keyList`, `keyListFilename` und `summary`. `hinweis` gibt es nicht mehr. Warum `?: never` statt die Felder wegzulassen: So bleibt `res?.summary`, `res?.filename`, `res?.keyList` im Panel lesbar (dann `undefined`), und der einzige Frontend-Handgriff bleibt das Entfernen des Hinweis-Zweigs. Trotzdem lehnt `tsc` jeden Datenwert bei `ok: false` ab (Typprobe unten).
  - **Nötig wegen des neuen Typs, nicht im Plan:** `export-actions.ts:97`, die Mannschaftsabsage. `teamAbsageFuer` liefert `ZugangsErgebnis` (`ok: boolean`, `lib/auth/teamZugang.ts:82`). `tsc` lehnte das Durchreichen ab (erster `check.mjs`-Lauf: `TS2322 … 'ZugangsErgebnis' is not assignable to type 'VbgExportResult'`). Jetzt wird an der Stelle gebaut: `return { ok: false, message: absage.message }`. Den geteilten Typ `ZugangsErgebnis` habe ich nicht angefasst, er hat andere Leser.
- **Backend 3** — In `scripts/test-actionguard.mjs` ist die Zeile `...hinweisWenn(!!logErr)` / `buildVbgExport` ersetzt durch eine Prüfung, dass `export-actions.ts` `hinweisWenn` nicht mehr enthält (die alte Form kommt nicht zurück), mit Verweis auf das neue Skript. Neu ist `scripts/test-vbg-export-protokoll.mjs`. Es lässt die **echte** Aktionsdatei gegen eine Attrappe laufen, nach dem Muster von `test-einheit-datum.mjs` Teil B. Ersetzt sind nur Admin-Client, `requireManager`, `teamAbsageFuer`, `selectInBetween`, `getLoadMaps`, `teamAcwrModel` und `evaluateConsent`. Workbook, Kennungen und Schlüsselliste laufen echt.
  - Erfolg: Schlüssel genau `base64, filename, keyList, keyListFilename, message, ok, summary` (kein `hinweis`). Genau ein Eintrag, mit Person, Mannschaft, Zeitraum und Anzahlen. Die Attrappe liefert wirklich Namen: „Berta Beispiel“ steht in `withoutConsent`, „Anna Attrappe“ in der Schlüsselliste. So beweist das Fehlen bei den Absagen etwas.
  - Eintrag mit Fehler (`42501`) und Eintrag mit Wurf: kein Wurf nach außen, Schlüssel **genau** `message, ok`, die Meldung wörtlich, der Eintrag wurde versucht. Das Server-Protokoll hat genau eine Zeile mit Vorgang (und Code); die Datenbankmeldung steht nicht darin.
  - Fremde Mannschaft: Die Absage enthält ein Zusatzfeld `fremd`. Die Antwort hat trotzdem genau `message, ok`, und es wird nichts geschrieben.
  - Teil C, Gegenproben aus dem echten Text. Jede verlangt die Prüfung, die sie fangen soll, nicht nur „irgendwas rot“. Greift eine Ersetzung nicht, ist das selbst rot.
    1. Altes Verhalten: Abbruch entfernt, Export trotz gescheitertem Eintrag.
    2. `ok: false` mit `base64`: Nur die Positivliste fängt das.
    3. Wurf nicht gefangen.
    4. Absage wieder durchgereicht.
- **Frontend (der eine Handgriff)** — `src/components/monitoring/VbgExportPanel.tsx`: Den Hinweis-Zweig (`hatHinweis(res)` → `<Feedback type="hinweis">`) samt Kommentar entfernt, dazu den damit unbenutzten Import `Feedback, hatHinweis`. Sonst nichts in der Datei.

Why: Das Ziel „keine Gesundheitsdaten ohne Nachweis“ hängt am einzigen Rückgabeweg mit Daten (critical: `export-actions.ts:600` alt). Die Positivliste und der Unterscheidungstyp setzen die Planprüfung um: Ein später hinzukommendes Datenfeld wird an zwei Schichten rot, im Test zur Laufzeit und in `tsc` beim Schreiben. Ein Test an der echten Aktion statt an einem herausgelösten Helfer beweist auch die Verdrahtung (Regel C: ein getesteter Helfer beweist nicht, dass er gerufen wird). Der Eintrag bleibt nach dem Bauen der Datei und vor dem `return`, also unmittelbar bevor Daten die Aktion verlassen. Kommt die Antwort beim Browser nicht an, gibt es einen Eintrag ohne Download. Das ist ein Eintrag zu viel, nie einer zu wenig.

Evidence:
- **Rot am heutigen Code (vor jeder Änderung):** `node scripts/test-vbg-export-protokoll.mjs` → Exit 1, `12 von 29 Pruefungen fehlgeschlagen`. Ausgabe in `rot-heute.txt` im Scratch-Ordner.
  - Rot: „Eintrag fehler: ok false“ (erhalten `true`), „Schlüssel genau ok und message“ (erhalten `base64, filename, hinweis, keyList, keyListFilename, message, ok, summary`) und „Meldung“ (die alte Meldung mit der Datenbankmeldung „new row violates row-level security policy“). Beim Wurf: „kein Wurf nach außen“ (geworfen) und die Folgeprüfungen. Dazu die drei Gegenproben „Stelle genau einmal im Text“, weil die neuen Textstellen noch fehlten.
  - Grün schon damals: alle Prüfungen des Erfolgswegs. Die Attrappe trägt also.
  - Die Testdatei wurde danach erweitert (Gegenproben mit benannter Prüfung, Fall „fremde Mannschaft“, vierte Gegenprobe). Die rot gelaufene Form ist nicht die, die jetzt im Worktree liegt; die Prüfungen aus dem roten Lauf stehen unverändert darin.
- **Nach der Änderung:** `ZEIGE=1 node scripts/test-vbg-export-protokoll.mjs` → `OK – 39 Pruefungen gruen`. Je Gegenprobe rot:
  - „Export trotz gescheitertem Eintrag“: `Eintrag fehler/wurf: ok false | Schlüssel genau ok und message | Meldung`
  - „Datei bei ok: false“: nur `Eintrag fehler: Schlüssel genau ok und message | Eintrag wurf: Schlüssel genau ok und message`
  - „Wurf nicht gefangen“: `Eintrag wurf: kein Wurf nach außen | ok false | Schlüssel … | Meldung | genau eine Zeile im Server-Protokoll | Server-Protokoll nennt den Vorgang`
  - „Absage durchgereicht“: `fremde Mannschaft: Schlüssel genau ok und message`
- `node scripts/test-actionguard.mjs` → `OK – 99 Pruefungen gruen`. Gegenprobe der neuen Zeile: `git grep -c hinweisWenn HEAD -- src/app/admin/progress/vbg/export-actions.ts` → `2` (die Prüfung wäre am alten Stand rot); im Worktree `grep -c` → `0`.
- **Typprobe:** `typprobe.ts` im Scratch-Ordner, Ausgabe in `typprobe-ausgabe.txt`. `npx tsc --noEmit --strict --skipLibCheck` lehnt genau die fünf als Fehler markierten Zeilen ab: `ok: false` mit `base64`, mit `keyList`, mit `summary`; `ok: true` ohne Daten; `hinweis`. Absage, Erfolg und das Lesen wie im Panel (`res?.summary`) gehen durch.
- `node scripts/check.mjs -q`, erster Lauf: `ROT – 1 von 127` (die tsc-Meldung zu `ZugangsErgebnis` oben). Nach dem Fix, zweiter Lauf: `GRUEN – tsc und 126 Testskripte (732.6 s)`. Ausgabe in `check-2.txt`.
- `scripts/stack-env.sh npx next build` (nach `check.mjs`, allein) → Exit 0, `✓ Compiled successfully`, `/admin/progress/vbg` gebaut (Ausgabe in `build.txt`). Die Warnung „Compiled with warnings“ betrifft `@supabase/supabase-js` im Edge-Runtime über `src/lib/supabase/middleware.ts`, nicht diese Änderung. `Skipping linting`: `next lint` lief nicht (nicht verlangt).
- **Halb umgestellt, mechanisch gesucht:** `grep -rn "VbgExportResult|buildVbgExport|vbg_export_log|hinweisWenn(!!logErr"` über `src`, `scripts`, `docs` und `ARCHITEKTUR.md`. Leser des Typs: nur `export-actions.ts` und `VbgExportPanel.tsx`. Aufrufer der Aktion: nur das Panel. `vbg_export_log`: nur diese Aktion. Die Kommentare in `teamZugang.ts:15` und `test-team-zugang.mjs:10` betreffen die Mannschaftsprüfung, nicht den Hinweis. `grep -i "vbg.*hinweis|Exportprotokoll|export_log"` über Docs findet keinen Text, der den alten Hinweis beschreibt.
- **Nicht gelaufen:** device (laut Plan nicht nötig), `next lint`, die Datenbank (keine Änderung daran, nichts geschrieben), `scripts/datenschutz/pruefe.mjs` (keine RLS- oder Tabellenänderung).
- **Für docs:** `docs/aenderungen.md` (Plan). Keine neue `lib/`-Datei, also keine Zeile in `ARCHITEKTUR.md` nötig.

Questions raised: none. (Datenschutz: Die Änderung schließt den einzigen Weg, auf dem Gesundheitsdaten und Namen ohne Protokolleintrag hinausgingen. Neue Bedenken sind mir nicht aufgefallen.)

Blockers: none

Blocked tool calls: none. Hinweis: Der erste Lauf von `node scripts/check.mjs -q` überschritt die 600 s des Werkzeugs, wurde in den Hintergrund verschoben und lief dort zu Ende. Keine Weigerung, nur Laufzeit (1288.6 s). Der zweite Lauf lief gleich im Hintergrund.

Leftovers: Keine Dateien im Worktree außer den vier geänderten und `scripts/test-vbg-export-protokoll.mjs`. `.next/` hat `next build` erzeugt (Prüfartefakt). Im Scratch-Ordner liegen `rot-heute.txt`, `typprobe.ts`, `typprobe-ausgabe.txt`, `check-2.txt`, `build.txt` und dieser Bericht. Der Testlauf legt je Lauf ein Verzeichnis `vbg-export-*` im System-Temp an, wie `test-einheit-datum.mjs`.

#### Critical 1 (13260e7)

## Critical review — ath-pz7.19
Reviewing: diff at 13260e7, depth quick, round 1
Verdict: pass
Findings:
  - scripts/test-vbg-export-protokoll.mjs:16-19 — Problem: Der Dateikopf beschreibt Teil C mit drei Gegenproben ("altes Verhalten, Datei bei ok: false, ungefangener Wurf"). Im Skript stehen vier: „Absage durchgereicht“ (Zeile 245) fehlt im Kopf, ebenso der Fall „fremde Mannschaft“ in der Aufzählung von Teil B (Zeile 12). · Trigger: Wer nur den Kopf liest, weiß nicht, dass die Absage der Mannschaftsprüfung mitgeprüft wird. · Fix: Kopf um den Fall „fremde Mannschaft“ und die vierte Gegenprobe ergänzen. · Owner: backend · Class: h — reine Beschreibung, keine Prüfung fehlt, nichts ist erreichbar. · In diff: yes
Class closed: n/a
Evidence:
  - `buildVbgExport` (src/app/admin/progress/vbg/export-actions.ts), alle Rückgabewege nach `grep -n "return\|throw"` gelesen: Z. 90, 91, 100, 134, 212, 244 und 614 geben `ok: false` nur mit `message` zurück. Fehler beim Lesen werfen (Z. 122, 145, 160, 171, 188, 312), dann fängt das Panel mit fester Meldung. Daten gibt es nur in Z. 617 (`ok: true`). Dorthin kommt man nur, wenn `protokollFehler` null bleibt: Das Insert wird erwartet (`await`), `error` setzt den Code, ein Wurf führt in den `catch` mit "Wurf". Ein Rückgabeweg mit Daten ohne gespeicherten Eintrag existiert nicht.
  - Meldung und Server-Protokoll: Die Meldung ist eine feste Konstante (Z. 28–30), gleich dem Wortlaut aus dem Plan. Das Server-Protokoll (Z. 613) enthält nur den festen Text, "buildVbgExport" und den Code, "ohne Code" oder "Wurf". Keine Datenbankmeldung, kein Name, kein Gesundheitswert.
  - Typ (src/lib/vbg/types.ts): eine Unterscheidung, bei der `ok: false` die Datenfelder als `?: never` führt. Gegen die Panel-Lesestellen (`res?.summary`, `res?.keyList`) gelesen: Sie bleiben gültig. Die Typprobe des Backends habe ich nicht wiederholt, `tsc` durfte ich laut Brief nicht laufen lassen.
  - Panel (src/components/monitoring/VbgExportPanel.tsx): `run()` setzt zuerst `setRes(null)` (Z. 36). Damit sind die Datei, die Schlüsselliste und die Zusammenfassung eines früheren Erfolgs weg, bevor die neue Antwort kommt. Bei einer Absage ist `s` undefined: Die Karte mit „Erstellt“ und dem Knopf für die Schlüsselliste erscheint nicht, gezeigt wird nur `res.message` in Rot (Z. 120–122). Herunterladen nur bei `r.ok && r.base64 && r.filename` (Z. 50). Der entfernte Hinweis-Zweig hat keinen Rest: Import und Verwendung sind beide weg.
  - Test: `node scripts/test-vbg-export-protokoll.mjs` → `OK – 39 Pruefungen gruen` (Exit 0), die 39 aus dem Bericht stimmen. Der Test lädt die echte Aktionsdatei, Attrappen ersetzen nur Datenbank, Anmeldung und Lader. Die Attrappe liefert wirklich Namen („Berta Beispiel“ in `withoutConsent`, „Anna Attrappe“ in der Schlüsselliste), also beweist ihr Fehlen bei der Absage etwas. Bei „fehler“ und „wurf“ wird eine Positivliste geprüft (Schlüssel genau `message, ok`). Damit fängt der Test den Fehler, den er nennt: Gegenprobe 1 entfernt den Abbruch, der Lauf endet dann im Erfolg mit Datenfeldern, und die Positivliste wird rot. Gegenprobe 2 fängt eine Datei bei `ok: false`, Gegenprobe 3 den ungefangenen Wurf. Jede Gegenprobe verlangt die benannte Prüfung, nicht irgendein Rot, und eine Ersetzung, die nicht greift, ist selbst rot (Z. 250). Durchgedacht, nicht laufen lassen: Fehlt das `await` vor dem Insert, ist `error` undefined. Dann wird „Eintrag fehler: ok false“ rot. Wird der Wurf im `catch` verschluckt (`protokollFehler` bleibt null), wird „Eintrag wurf: ok false“ rot. Beides deckt Teil B ab, auch ohne eigene Gegenprobe.
  - `git status --untracked-files=all --short` nach dem Lauf: leer.
Not checked: `tsc`, `check.mjs`, `next build` (laut Brief verboten wegen Last). Gegenproben selbst laufen lassen habe ich nicht, die Ausgabe mit `ZEIGE=1` habe ich nur im Bericht gelesen. Den übrigen Diff außerhalb der Liste (`test-actionguard.mjs`) habe ich nur überflogen. Die Rückgabe Z. 246 gibt `codeErr.message` an den Browser. Das stand schon vorher so, liegt nicht im Diff und ist eine Postgres-Meldung ohne Gesundheitswert, deshalb kein Befund. Device ist laut Plan nicht nötig. Ob die Absage im Panel gut aussieht, müsste ein Device-Durchgang zeigen.
Blocked tool calls: none

### Documentation

## Documentation report — ath-pz7.19
Did: `docs/aenderungen.md`: eine Zeile für `task/ath-pz7.19-vbg-export-protokoll` (28.12., Stand `13260e7`), ohne Migration. Dazu der Kommentar im Kopf von `scripts/test-vbg-export-protokoll.mjs` (außerhalb meiner Pfade, vom Lead beauftragt): Fall „fremde Mannschaft“ und vierte Gegenprobe „Absage durchgereicht“ ergänzt, nur Kommentar.
Why: Diff `13260e7` (`export-actions.ts`, `types.ts`, `VbgExportPanel.tsx`, Tests); der Plan nennt nur `docs/aenderungen.md`. Die Zeile nennt, was ein Trainer sieht: ohne gespeicherten Eintrag keine Datei, nur die Meldung (Wortlaut aus dem Plan; im Diff nicht gegengelesen), ebenso bei Absage der Mannschaftsprüfung. Der Kopfkommentar entspricht den Fällen im Test (Zeilen 197–208, 244–246 vor der Änderung vorhanden).
Grep nach altem Verhalten in `docs/**`, `ARCHITEKTUR.md`, `README.md` (`vbg_export_log`, `VbgExportResult`, `buildVbgExport`, Hinweis zum Protokoll): kein Text beschreibt den alten Hinweis-Weg; keine Korrektur nötig. `docs/aenderungen.md` Zeile ath-pz7.15 erwähnt den VBG-Hinweis nicht. `ARCHITEKTUR.md` Z. 543/562 nennen `ActionResult.hinweis` allgemein, das bleibt richtig.
Test: `node scripts/test-vbg-export-protokoll.mjs` → „OK – 39 Pruefungen gruen“.
Left for the lead: nichts markiert. In der Zeile steht „Stand `13260e7`“; bei weiteren Commits nachziehen. Kein Ergebnis wie „CI grün“ geschrieben.
Task summary (draft for the user): Ohne gespeicherten Protokolleintrag gibt es keinen VBG-Export mehr: Scheitert der Eintrag, sieht der Admin (VBG-Export, /admin/progress/vbg) nur „Nicht exportiert: Der Protokolleintrag konnte nicht gespeichert werden. Bitte erneut versuchen.“ – keine Datei, keinen Nachweis, keine Namensliste. Dasselbe gilt bei einer Absage der Mannschaftsprüfung. Der Typ lässt ohne Erfolg keine Daten mehr zu, der Hinweis-Zweig im Export-Fenster entfällt. Zum Klicken: Desktop, Admin, VBG-Export, mit scheiterndem Eintrag (nur lokal herstellbar, Testskript deckt es ab).
Questions raised: Die Zahl „39 Prüfungen“ stammt aus dem Lauf eben; die Meldungswortlaut-Angabe in der Zeile stammt aus dem Plan, nicht aus dem Diff geprüft. Sonst none.
Blocked tool calls: none

### CI
GitHub startet keine Laeufe (HG 27.12.2026: vorerst lokal). Lokal an f52f361, 28.12.2026: tsc ok, 126 von 126 Testskripten gruen (drei Teile), next build ok. Keine Migration.

**Sammelprobe, 28.12.2026:** ath-laz 62d57f6, ath-pz7.19 f52f361, ath-cs5 00d4e5a, ath-3uw ed250a4 und ath-pz7.21 7b15d8a in dieser Reihenfolge auf b6546b7 zusammengefuehrt (Wegwerf-Branch review/sammelprobe, 16eeab3). Konflikte nur in vier Dokumenten (`evidence/sammelprobe-28-12/aufloesen.py`). `tsc` 0, 129 von 129 Testskripten, `angriffe.mjs` 278 Proben, `next build` 0.

### Gate B
HG 28.12.2026 (Dialog): „Alle sechs freigeben (Recommended)“. Merge f64c2a8 in entwicklung, Stand gleich der Sammelprobe 6cd938b (tsc 0, 129/129, angriffe 296, pruefe 0, build 0).
