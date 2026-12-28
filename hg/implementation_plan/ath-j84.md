# Implementation Plan — ath-j84

## Task
Ein Betreuerkonto, das etwas in Athletenakten hinterlassen hat, lässt sich nicht mehr löschen. Der Admin liest warum und nimmt „Deaktivieren“.

## Context
- **HG 28.12.2026 (Dialog):** „Ja, als nächstes (Recommended)“; „Ablehnen, dafür deaktivieren (Recommended)“ (ersetzt „Vorlagen behalten“). Leere oder falsch angelegte Konten bleiben löschbar.
- **Gemessen** (zurückgerollt, `evidence/ath-j84/`): Löschen eines Kontos nimmt mit: Notizen in Verletzungsakten (1 → 0), Zugriffsprotokoll der Akte (1 → 0), Anamnesebögen und Testergebnisse nach eigenen Vorlagen (je 1 → 0).
- **Ursache:** Fremdschlüssel von Betreuerspalten auf `profiles` mit `on delete cascade`: `injury_notes.author_id`, `akte_access_log.actor_id`, `cycle_access_log.staff_id`, `vbg_export_log.actor_id`, `physio_appointments.physio_id`, `anamnesis_templates.owner_id`, `rehab_test_defs.owner_id`.
- Andere Betreuerspalten (`created_by`, `filled_by`, …) halten das Löschen schon auf (B-06). `deleteAccount` (`src/app/admin/players/actions.ts`) meldet das über `src/lib/staff/loeschen.ts` `kontoLoeschen`, Ursache „eintraege“ bei Status 500.
- „Deaktivieren“ gibt es: `toggleActive` mit `src/lib/staff/aktivSchalten.ts` sperrt die Anmeldung und zeigt „inaktiv“.
- **ath-a2a** (h, S: Zugriffsprotokolle verschwinden mit dem Konto): eingefaltet, dieselben Fremdschlüssel. Die Aufbewahrungsfrist (Frage 13 an die Rechtsberatung) bleibt dort offen und wird eigener Befund.
- B-06 bleibt so gewollt; `docs/befunde.md` bekommt den Vermerk im docs-Durchgang.
- **Nicht dabei:** Löschfristen und Auskunft/Löschung nach DSGVO für Betreuer selbst; Übertragen von Vorlagen; Löschen eines Athletenkontos (nimmt seine Daten weiter mit).
- Ledger: <beim Gate A messen>

## Overall goal
Was über einen Athleten dokumentiert ist, verschwindet nicht, weil ein Betreuer den Verein verlässt.

## Regeln
1. Hat ein Betreuer eine Aktennotiz, einen Eintrag im Zugriffsprotokoll (Akte, Zyklus, VBG-Export), einen Physio-Termin oder eine eigene Vorlage oder Testdefinition, lehnt die **Datenbank** das Löschen ab. Kein Weg der App oder von Supabase umgeht das.
2. `no action`, nicht `restrict`: Wird ein **Athlet** gelöscht, gehen dessen Zeilen wie bisher über `player_id` mit, auch wenn dieselbe Anweisung den Autor berührt.
3. Eine **unbenutzte** eigene Vorlage hält das Konto auch auf. Einfach und sicher; „Deaktivieren“ bleibt als Weg. Benannt.
4. Meldung: „Konto „Name“ nicht gelöscht: Es hat Einträge in Athletenakten oder anderen Daten hinterlassen, die erhalten bleiben. Nimm stattdessen „Deaktivieren“.“ Der Satz steht nur, wo die Datenbank wegen vorhandener Einträge abgelehnt hat, nie bei Netz- oder Dienstfehlern.
5. Persönliches ohne Athletenbezug (eigene Hub-Notizen, Termine im eigenen Kalender, Mannschaftszuordnung, Freigaben an die Person) geht weiter mit dem Konto.

## Agent tasks
### Storage
1. Migration 0167: die sieben Fremdschlüssel auf `on delete no action`. Neu anlegen je Schlüssel in einer Transaktion, kurze Sperre, idempotent; Vorprüfung und Selbstprüfung im Katalog; Rückweg. Vorher den Katalog **aller** Fremdschlüssel auf `profiles` je Spalte einordnen (Athlet, Betreuer, beides) und die Liste oben bestätigen oder ergänzen; Ergebnis als Tabelle in den Bericht.
2. Kaskaden über zwei Stufen prüfen: Mannschaft, Verein, Verletzung, Athlet löschen geht weiter wie bisher, mit echten Demo-Daten und mit einem Athleten, der selbst als Autor vorkommt.
3. Zählabfragen für HG ohne Platzhalter: je Tabelle Zeilen je Rolle des Kontos; Konten, die danach nicht mehr löschbar sind (nur Anzahl).
4. Proben: ein Skript im Repo, das je Tabelle „Konto löschen → abgelehnt, Zeile da“ und „leeres Konto → gelöscht“, „Athlet löschen → Zeilen weg“ prüft (`angriffe.mjs` oder ein eigenes `scripts/test-*.mjs`, das die Migrationen liest; begründen). Es muss rot werden, wenn eine neue Betreuerspalte mit `cascade` dazukommt.
5. Fahrplan `docs/grosses-update.md`: Reihenfolge zum Code, Erwartung in Schritt 1, Rückweg.
### Backend
1. `kontoLoeschen`: Satz nach Regel 4. Beim Löschen einer Mannschaft samt Spielern bleibt der Satz für Athletenkonten passend (dort gibt es kein „statt dessen deaktivieren“ für die Mannschaft).
2. Prüfen und im Bericht belegen: Was liefert der Anmeldedienst bei der neuen Ablehnung (Status 500 wie heute)? `deletePlayerAsAT` in `src/app/hub/actions.ts` und das Zurücknehmen beim Anlegen (`hub/actions.ts`, `deleteUser(physioId)`) mitprüfen.
3. `scripts/test-loeschen.mjs` anpassen, Gegenproben für Netz- und Dienstfehler behalten.
### Frontend
1. `PlayersManager.tsx`: Der Text der Rückfrage vor dem Löschen eines Betreuerkontos sagt, dass ein Konto mit Einträgen nicht gelöscht wird und „Deaktivieren“ den Zugang sperrt. Nur Wortlaut mit vorhandenen Bausteinen. Behauptet die Rückfrage heute, alle Daten gingen verloren, wird das je Rolle richtiggestellt.
### Critical
Review depth: deep (Gesundheitsdaten, Löschen).
Look at:
- Ist die Liste der Spalten vollständig, auch Spalten auf `auth.users` und mittelbare Ketten (Vorlage → Bögen, Verletzung → Notizen)?
- Löschen eines Athleten, einer Mannschaft samt Spielern, eines Vereins: geht jeder Weg wie bisher, auch für einen Athleten mit `staff_teams`-Zeile oder einem Konto, das die Rolle gewechselt hat?
- Halb gelöscht: Kann der Anmeldedienst das Konto entfernen, während das Profil bleibt?
- Deaktiviertes Konto: Kommt es mit einer noch gültigen Sitzung an Daten, auch an der App vorbei? (Nur feststellen, Befund.)
- Wird die Probe wirklich rot bei einer neuen kaskadierenden Betreuerspalte?
### Device check
Vom Lead im Browser gemessen, Admin am Desktop: Betreuer mit Notiz löschen → abgelehnt, Satz sichtbar, Notiz und Konto da; „Deaktivieren“ → Anmeldung abgewiesen, Name an der Notiz bleibt; leeres Konto löschen → weg; Athlet löschen → weg.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/befunde.md` (B-06), `docs/grosses-update.md`.

## Controls per layer
- **Datenbank:** Probe je Tabelle und Katalogprüfung. **Regel:** `test-loeschen.mjs`. **Bildschirm:** Browser-Messung.

## Sequencing
Nach ath-a3f (0166, gleiche Tabellen und Proben). Storage, backend, frontend, critical, Messung, docs.

## Acceptance criteria
- [ ] Ein Betreuerkonto mit Einträgen in Athletenakten lässt sich auf keinem Weg löschen; keine Notiz, kein Bogen, kein Protokoll geht verloren.
- [ ] Der Admin liest den Grund und den Ausweg „Deaktivieren“.
- [ ] Ein leeres Betreuerkonto lässt sich löschen.
- [ ] Athlet, Mannschaft und Verein löschen verhalten sich wie vorher.
- [ ] Eine neue kaskadierende Betreuerspalte macht einen Test rot.
- [ ] tsc, alle Testskripte, Proben und next build grün.
