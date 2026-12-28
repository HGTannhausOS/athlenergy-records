## Backend report — ath-04b (Durchgang 2, nur F5)
Did:
- `scripts/test-vbg-consent.mjs`: Die Prüfung „gesperrte Spalten: genau die vier aus 0160“ ist entfernt. Sie verglich `VBG_CONSENT_GESPERRTE_SPALTEN` mit einem Textliteral und las 0160 nie. Statt ihrer gibt es einen Abgleich mit der Migrationsdatei:
  - Der Test sucht in `supabase/migrations/` genau eine Datei `0160_*.sql`. Fehlt sie, gibt es mehrere oder ist sie nicht lesbar, ist das rot („0160 lesbar (…)“).
  - Vorher entfernt er Kommentare (`--`, `/* */`), sonst fände er das Beispiel-GRANT im Kopf der Datei (Zeile 56). Dann muss es genau **ein** GRANT geben, das `vbg_consents` nennt, und dieses muss die Form `grant select (…) on public.vbg_consents to authenticated;` haben. Gibt es keines, zwei (etwa zusätzlich SELECT auf die ganze Tabelle), eine andere Form oder eine Spaltenliste, die er nicht lesen kann, ist das rot mit Grund, nicht übersprungen.
  - Als „alle Spalten“ gilt die Liste `bekannt` aus der Vorprüfung von 0160 (Zeilen 143–146). Die Migration hält sie gegen die Tabelle: Eine fehlende oder zusätzliche Spalte bricht ab (Zeilen 156–166). Fehlt die Liste, ist das ebenfalls rot.
  - Vier Prüfungen, je eine eigene Zeile, damit eine rote Zeile die Prüfung nennt: `sichtNichtFreigegeben` (eine Spalte von `VBG_CONSENT_SICHT_SPALTEN` fehlt in der Freigabe), `gesperrtFreigegeben` (eine gesperrte Spalte ist freigegeben), `fehltInBeiden` (eine Spalte aus `bekannt` steht weder in der gesperrten Liste noch in der Freigabe) und `unbekannt` (eine Spalte der gesperrten Liste oder der Freigabe steht nicht in `bekannt`). `fehltInBeiden` und `unbekannt` zusammen ergeben „gesperrt ∪ freigegeben = alle Spalten“. Dass sich die beiden Listen nicht überschneiden, prüft `gesperrtFreigegeben`.
  - Selbsttests im Skript: Eine heile Liste ist grün. Je Prüfung macht eine kaputte Liste genau diese Prüfung rot und die drei anderen nicht. Dazu acht Lesefälle: heil, ohne GRANT, GRANT nur im Kommentar, zweites GRANT auf die ganze Tabelle, GRANT auf die ganze Tabelle allein, kaputte Spaltenliste, Liste `bekannt` fehlt, Liste `bekannt` heil.
- Sonst nichts geändert. Die übrigen Prüfungen (darunter „Sicht: keine gesperrte Spalte, kein *“ mit ihren beiden Selbsttests) stehen unverändert. F6 ist nicht angefasst.

Why: Laut F5 bleibt der Test grün, wenn `VBG_CONSENT_SICHT_SPALTEN` und die Freigabe in 0160 auseinanderlaufen. Den Abgleich mit Zähnen macht bisher nur `angriffe.mjs` gegen den Stack, und CI läuft nicht. Jetzt wird `check.mjs` ohne Datenbank rot, sobald eine Seite nach dem Einspielen an einer Spalte scheitern würde oder eine gesperrte Spalte freigegeben ist. Die alte Literal-Prüfung habe ich gestrichen und nicht umbenannt: `gesperrtFreigegeben`, `fehltInBeiden` und `unbekannt` legen die gesperrte Liste jetzt gegen die Datei fest, also genau das, was ihr Name versprach.
Die Entscheidung über „alle Spalten“ habe ich selbst getroffen: Die Datei 0160 enthält die vollständige Spaltenliste nur in `bekannt`. Die Tabellendefinition steht verteilt in 0091 und 0093 (`alter table … add column`). Sie zu parsen wäre brüchiger und hätte mehr verlangt, als der Brief vorsieht (nur 0160 lesen).

Evidence:
- `node scripts/test-vbg-consent.mjs` → `vbg-consent: 66 Tests OK (TZ=System).`, Exit 0.
- `node scripts/test-vbg-consent-aktionen.mjs` → `OK – 137 Pruefungen gruen (TZ=System)`.
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- Mutanten an der echten Datei, gegen den unveränderten Test. Das Skript dafür ist `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-04b/backend/mutanten-f5.mjs`, die Ausgabe steht in `…/backend/mutanten-f5.txt`. Das Skript kopiert den Test unverändert nach `…/backend/mut/<M>/scripts/`, legt eine veränderte Kopie von 0160 nach `…/backend/mut/<M>/supabase/migrations/` und startet den Test mit dem Worktree als Arbeitsverzeichnis. Jede Mutante wurde genau an der gemeinten Zeile rot (Ausgabe gelesen):
  - M0 unverändert: Exit 0, 66 OK.
  - M1 `signer_name` aus der Freigabe genommen: Exit 1, `sichtNichtFreigegeben: signer_name` und `fehltInBeiden: signer_name`. Beides ist richtig, denn die Spalte ist dann weder gesperrt noch freigegeben.
  - M2 `token` freigegeben: Exit 1, nur `gesperrtFreigegeben: token`.
  - M3 `revoked_note` aus der Freigabe genommen: Exit 1, nur `fehltInBeiden: revoked_note`.
  - M4 Spalte `gibts_nicht` freigegeben: Exit 1, nur `unbekannt: gibts_nicht`.
  - M5 zusätzliches `grant select on public.vbg_consents to authenticated;`: Exit 1, „GRANT auf vbg_consents: 2 statt 1“.
  - M6 erste Zeile des GRANT auskommentiert: Exit 1, „0 statt 1“.
  - M7 Liste `bekannt` umbenannt: Exit 1, „Liste bekannt: 0 statt 1“.
  - M8 GRANT ganz entfernt: Exit 1, „0 statt 1“.
  - M9 keine Datei 0160: Exit 1, „0160 lesbar (0 Dateien 0160_*.sql statt 1)“.
- Mutante auf der Code-Seite: In `src/lib/vbgConsent.ts` habe ich `"gibts_nicht"` an `VBG_CONSENT_GESPERRTE_SPALTEN` angehängt. Ergebnis: Exit 1, nur `FAIL Code gegen 0160: unbekannt: gibts_nicht`. Danach mit Edit zurückgesetzt. `git status --short --untracked-files=all` zeigt nur ` M scripts/test-vbg-consent.mjs`.
- Nicht gelaufen (Brief): `check.mjs`, `next build`, nichts gegen die lokale Datenbank.

Bewusst nicht abgedeckt:
- Eine spätere Migration (0161 und folgende), die die Rechte auf `vbg_consents` ändert, sieht der Test nicht. Er liest nur 0160.
- Die Liste `lesbar` in der Selbstprüfung von 0160 (Zeilen 269–272) ist eine dritte Abschrift der Freigabe. Sie wird nicht verglichen, weil das nicht Teil des Auftrags ist. Vorschlag: ein Befund der Klasse h für storage oder ein Ausbau dieses Tests, falls der Lead das will.
- Das Entfernen der Kommentare ist naiv: Ein `--` innerhalb einer SQL-Zeichenkette schneidet den Rest der Zeile ab. Auf der Zeile des GRANT steht keine Zeichenkette. Verlorener Text kann nur ein GRANT verbergen. Das ergibt beim einzigen GRANT „0 statt 1“, also rot, beim zweiten GRANT aber unbemerkt. Der zweite Fall wäre nur denkbar, wenn auf derselben Zeile davor eine Zeichenkette mit `--` stünde (Klasse h, heute nicht der Fall).

Questions raised: keine. Die Wahl von `bekannt` als „alle Spalten“ steht oben unter Why. Der Lead möge sie bestätigen oder verwerfen.
Blockers: keine.
Blocked tool calls: keine. Kein Aufruf wurde abgewiesen. Die Datei `src/lib/vbgConsent.ts` habe ich für die Mutante auf der Code-Seite kurz geändert und mit Edit zurückgesetzt, nicht mit git. Das git-Hilfsmittel habe ich nicht versucht.
Leftovers: Im Scratch-Ordner liegen `mutanten-f5.mjs`, `mutanten-f5.txt` und `mut/M0…M9/`, das Beweismaterial. Im Worktree liegt keine Datei von mir.
