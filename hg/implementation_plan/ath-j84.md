# Implementation Plan — ath-j84

## Task
Ein Betreuerkonto, das etwas in Athletenakten hinterlassen hat, lässt sich nicht mehr löschen. Der Admin liest warum und nimmt „Deaktivieren“.

## Context
- **HG 28.12.2026 (Dialog):** „Ja, als nächstes (Recommended)“; „Ablehnen, dafür deaktivieren (Recommended)“ (ersetzt „Vorlagen behalten“). Leere oder falsch angelegte Konten bleiben löschbar.
- **HG 28.12.2026 (Gate A):** benutzte Vorlagen und Tests: „Löschen ablehnen (Recommended)“; ath-wam: „Direkt nach ath-j84 (Recommended)“; Gate A „Freigeben (Recommended)“.
- **Gemessen** (zurückgerollt, `evidence/ath-j84/`): Löschen eines Kontos nimmt mit: Notizen in Verletzungsakten (1 → 0), Zugriffsprotokoll der Akte (1 → 0), Anamnesebögen und Testergebnisse nach eigenen Vorlagen (je 1 → 0).
- **Ursache:** Fremdschlüssel von Betreuerspalten auf `profiles` mit `on delete cascade`: `injury_notes.author_id`, `akte_access_log.actor_id`, `cycle_access_log.staff_id`, `vbg_export_log.actor_id`, `physio_appointments.physio_id`, `anamnesis_templates.owner_id`, `rehab_test_defs.owner_id`.
- Andere Betreuerspalten (`created_by`, `filled_by`, …) halten das Löschen schon auf (B-06). `deleteAccount` (`src/app/admin/players/actions.ts`) meldet das über `src/lib/staff/loeschen.ts` `kontoLoeschen`, Ursache „eintraege“ bei Status 500.
- „Deaktivieren“ gibt es: `toggleActive` mit `src/lib/staff/aktivSchalten.ts` sperrt die Anmeldung und zeigt „inaktiv“.
- **ath-a2a** (h, S: Zugriffsprotokolle verschwinden mit dem Konto): eingefaltet, dieselben Fremdschlüssel. Die Aufbewahrungsfrist (Frage 13 an die Rechtsberatung) bleibt dort offen und wird eigener Befund.
- B-06 bleibt so gewollt; `docs/befunde.md` bekommt den Vermerk im docs-Durchgang.
- **Nicht dabei:** Löschfristen und Auskunft/Löschung nach DSGVO für Betreuer selbst; Übertragen von Vorlagen; Löschen eines Athletenkontos (nimmt seine Daten weiter mit).
- **ath-d49** (h, S: Athletin kann ihr Zyklus-Freigabeprotokoll ändern, löschen, erfinden): eingefaltet, weil sie nach 0167 sonst jedes Konto unlöschbar machen könnte (Planprüfung F1).
- **Planprüfung 1 (28.12.2026, concerns):** Liste der sieben Spalten bestätigt. Eingearbeitet F1 bis F12. **Nachgemessen vom Lead** (`evidence/ath-j84/pruefung-freigabe-und-reihenfolge.sql/.txt`, zurückgerollt): F2 stimmt (ein Athlet, der selbst Akteur ist, wird je nach Anlegereihenfolge der Schlüssel abgelehnt; mit `deferrable initially deferred` in beiden Fällen gelöscht). Die Vermutung in F1, ein Betreuer mit Freigabe lasse sich wegen 0133 schon heute nicht löschen, ist lokal widerlegt. F5: Wir behalten „vermutlich“ statt einer neuen Funktion. F13 (deaktiviertes Konto liest bis zum Ablauf des Tokens), F14, F15: eigene Befunde.
- Ledger: N 74/60 · G 15 überschritten schon vorher; Ausnahme: Befund der Klasse a, von HG am 28.12. als nächstes bestimmt. Sweep-Bead ath-9b1 ist offen.

## Overall goal
Was über einen Athleten dokumentiert ist, verschwindet nicht, weil ein Betreuer den Verein verlässt.

## Regeln
1. Hat ein Konto eine Aktennotiz, einen Eintrag im Zugriffsprotokoll (Akte, Zyklus, VBG-Export) oder einen Physio-Termin hinterlassen, oder wurde eine seiner Vorlagen oder Testdefinitionen in einer Akte **benutzt**, lehnt die **Datenbank** das Löschen ab. Das gilt für die App, den Anmeldedienst, PostgREST und das Löschen in Studio, solange niemand das Schema ändert.
2. Geprüft wird am **Ende der Transaktion** (`no action deferrable initially deferred`): Ein Athlet ohne Einträge in fremden Akten wird wie bisher gelöscht, auch wenn er in seiner eigenen Akte als Akteur steht. Wer Einträge in **fremden** Akten hat, wird abgelehnt, egal welche Rolle das Konto heute hat.
3. Eine **unbenutzte** Vorlage oder Testdefinition geht mit dem Konto. Eine benutzte lässt sich auch **einzeln** nicht mehr löschen, weder vom Eigentümer noch vom Admin; sonst verschwänden die ausgefüllten Bögen und Ergebnisse auf diesem zweiten Weg (heute bei Tests ohne Hinweis).
4. Meldung Konto: „Konto „Name“ nicht gelöscht. Vermutlich hat es Einträge in Athletenakten oder anderen Daten hinterlassen, die erhalten bleiben. Nimm stattdessen „Deaktivieren“.“ „Vermutlich“ bleibt, weil der Anmeldedienst den Grund nicht nennt. Bei Netz- und Dienstfehlern steht der Satz nicht. Meldung Vorlage/Test: nicht gelöscht, weil sie in Akten benutzt wurde (hier nennt die Datenbank den Grund, 23503).
5. Mit dem Konto geht weiter: Hub-Notizen, eigene Termine, Verfügbarkeiten des Physios, Mannschafts- und Vereinszuordnung, eigene Einwilligung, laufende Zyklus-Freigaben. Auf leer gesetzt wird wie bisher der Name an `report_notes.updated_by`, `report_snapshots.created_by`, `templates.owner_id`, `monitoring_config.gps_einstellung_geaendert_von`; die Zeilen bleiben.
6. Jede je erteilte Zyklus-Freigabe steht im Protokoll und hält damit das Konto. Gewollt: Das Protokoll belegt, wer Zugang hatte.
7. Das Zyklus-Protokoll kann die Athletin lesen und durch Erteilen oder Entziehen fortschreiben, nicht ändern, löschen oder für beliebige Konten erfinden.

## Agent tasks
### Storage
1. Migration 0167. Fünf Betreuerschlüssel (`injury_notes.author_id`, `akte_access_log.actor_id`, `cycle_access_log.staff_id`, `vbg_export_log.actor_id`, `physio_appointments.physio_id`) und zwei Kindschlüssel (`anamnesis_records.template_id`, `rehab_test_results.test_def_id`) auf `on delete no action deferrable initially deferred`. `anamnesis_templates.owner_id` und `rehab_test_defs.owner_id` bleiben `cascade`. Kurze Sperre, idempotent, Vor- und Selbstprüfung im Katalog, Rückweg. Der Katalog **aller** Fremdschlüssel auf `profiles` wird je Spalte eingeordnet (Tabelle im Bericht).
2. `cycle_access_log`: Regel 7. Lesen nur eigene; Einfügen nur eigene Zeile mit `grant`/`revoke` und einem `staff_id`, das ein Betreuerkonto ist und bei `grant` eine bestehende Freigabe hat (Reihenfolge in `setCycleAccess` beachten: Freigabe zuerst, dann Protokoll); `update`/`delete` für `authenticated` entzogen. Der Auslöser aus 0133 schreibt weiter. Proben in `angriffe.mjs` für jede Rolle.
3. Probe je Tabelle: Konto mit Eintrag → abgelehnt, Zeile und Konto da; leeres Konto → weg; Konto mit unbenutzter Vorlage → weg samt Vorlage; benutzte Vorlage einzeln löschen → abgelehnt; Athlet, auch als eigener Akteur → weg samt Zeilen, **in beiden Anlegereihenfolgen der Schlüssel**; Mannschaft, Verein, Verletzung löschen wie bisher. Jeden Weg einzeln: Anmeldedienst, PostgREST als Admin auf `profiles`, SQL auf `auth.users`.
4. Statischer Test: Erlaubnisliste **jeder** Spalte auf `profiles` mit `cascade` oder `set null`, dazu die Kindschlüssel aus 1; Endzustand über alle Migrationen, alle drei Schreibweisen. Rot bei einer neuen Spalte unter fremdem Namen und beim Zurückdrehen eines Schlüssels. Dieselbe Liste gegen den Katalog der lokalen Datenbank.
5. Zählabfragen für HG ohne Platzhalter: je Tabelle Zeilen je Rolle; Konten, die danach nicht mehr löschbar sind (Anzahl); Konten mit Rolle player und Einträgen in fremden Akten (Anzahl).
6. Fahrplan `docs/grosses-update.md`: **Migration vor dem Code oder gleichzeitig, nie der neue Text zuerst.** Status in Schritt 1, Rückweg.
### Backend
1. `kontoLoeschen`: Satz nach Regel 4. Beim Löschen einer Mannschaft samt Spielern bleibt der Satz für Athletenkonten passend.
2. `deletePlayerAsAT` (`src/app/hub/actions.ts`) über `kontoLoeschen` statt rohem Fehlertext.
3. `deleteAnamnesisTemplate` und `deleteTestDef` (`src/app/akte/actions.ts`): 23503 in den Satz aus Regel 4 übersetzen.
4. Messen: Was liefert der Anmeldedienst bei der Ablehnung am Ende der Transaktion (Status, nichts halb gelöscht: Konto, Sitzungen, Profil da)? Rücknahme beim Anlegen eines Physios unverändert.
5. `scripts/test-loeschen.mjs` anpassen, Gegenproben für Netz- und Dienstfehler behalten.
### Frontend
Nur Wortlaut mit vorhandenen Bausteinen: Rückfrage in `PlayersManager.tsx` (Konto mit Einträgen wird nicht gelöscht, „Deaktivieren“ sperrt den Zugang; je Rolle richtig), `KadersettingManager.tsx` und `TeamsManager.tsx` prüfen, `AnamnesisTemplateBuilder.tsx` („Bereits ausgefüllte Bögen … werden mit entfernt“ wird falsch), `TestDefsManager.tsx`.
### Critical
Review depth: deep (Gesundheitsdaten, Löschen).
Look at:
- Aufgeschobene Prüfung: Kommt die Ablehnung auf jedem Weg an (Anmeldedienst, PostgREST), und meldet kein Weg vorher Erfolg?
- `cycle_access_log`: jede Rolle, Erteilen und Entziehen aus der App, Auslöser aus 0133.
- Löschen eines Athleten, einer Mannschaft samt Spielern, eines Vereins: geht jeder Weg wie bisher, auch für einen Athleten mit `staff_teams`-Zeile oder einem Konto, das die Rolle gewechselt hat?
- Halb gelöscht: Kann der Anmeldedienst das Konto entfernen, während das Profil bleibt?
- Wird die Probe wirklich rot bei einer neuen kaskadierenden Betreuerspalte?
### Device check
Vom Lead im Browser gemessen, Admin am Desktop: Betreuer mit Notiz löschen → abgelehnt, Satz sichtbar, Notiz und Konto da; „Deaktivieren“ → Anmeldung abgewiesen, Name an der Notiz bleibt; leeres Konto löschen → weg; Athlet löschen → weg. Physio: benutzten Test löschen → abgelehnt mit Satz; unbenutzten → weg. Athletin: Zyklus-Freigabe erteilen und entziehen wie bisher.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/befunde.md` (B-06), `docs/grosses-update.md`.

## Controls per layer
- **Datenbank:** Probe je Tabelle und Katalogprüfung. **Regel:** `test-loeschen.mjs`. **Bildschirm:** Browser-Messung.

## Sequencing
Nach ath-a3f (0166, gleiche Tabellen und Proben). Storage, backend, frontend, critical, Messung, docs.

## Acceptance criteria
- [ ] Ein Konto mit Einträgen in fremden Athletenakten lässt sich weder über die App noch über den Anmeldedienst, PostgREST oder SQL auf `auth.users` löschen; keine Notiz, kein Bogen, kein Testergebnis, kein Protokoll geht dabei verloren.
- [ ] Eine benutzte Vorlage oder Testdefinition lässt sich nicht löschen; der Betreuer liest warum.
- [ ] Der Admin liest den vermutlichen Grund und den Ausweg „Deaktivieren“.
- [ ] Ein leeres Betreuerkonto lässt sich löschen, auch mit unbenutzter eigener Vorlage.
- [ ] Ein Athlet ohne Einträge in fremden Akten, eine Mannschaft und ein Verein lassen sich löschen wie vorher, unabhängig von der Anlegereihenfolge der Schlüssel.
- [ ] Eine Athletin kann keine Protokollzeile ändern oder löschen und keine Freigabe für ein Athletenkonto oder unbekanntes Konto erfinden; Erteilen und Entziehen gehen weiter. **Gestrichen (Lead, 28.12.2026, critical 1):** „für ein fremdes Konto“ gilt nicht für Betreuerkonten: Eine `revoke`-Zeile für jedes bekannte Betreuerkonto geht weiter. Die Prüfung der Zuständigkeit (seit 0141) läuft mit den Rechten des Aufrufers und bräuchte hier eine eigene Hülle (ath-as7, berichtigt nach critical 2).
- [ ] Eine neue kaskadierende Spalte auf `profiles` oder `auth.users` (außerhalb des Schemas `auth`) macht einen Test rot.
- [ ] tsc, alle Testskripte, Proben und next build grün.
