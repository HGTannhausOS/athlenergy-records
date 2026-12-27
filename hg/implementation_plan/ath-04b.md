# Implementation Plan — ath-04b

## Task
Eine VBG-Einwilligung kann niemand mehr über die Schnittstelle fälschen, ändern oder löschen. Erteilt wird sie nur über den Link, widerrufen über den Widerrufslink oder den Knopf des Vereins.

## Context
- **HG 27.12.2026 (Dialog):** „Direkt nach Physio-Recht (Recommended)“; Klasse a.
- **Ursache:** `vbg_consents_write` (0091) ist `for all` über `can_coach_player`. Trainer, Athletiktrainer, Physio und Admin der Mannschaft können damit eine erteilte Einwilligung anlegen oder einen Widerruf löschen. Der Export (`evaluateConsent`, `src/lib/vbgConsent.ts`) vertraut `status`, `scope`, `created_at` und `granted_at` und gäbe dann Gesundheitsdaten ohne Einwilligung weiter.
- **Gelesen, 28.12.2026:** Mit dem Zugang des Nutzers schreiben nur zwei Stellen, `requestConsent` und `revokeConsent` (`src/app/admin/progress/vbg/consent-actions.ts`). Beide prüfen vorher Rolle (Athletiktrainer, Admin) und Athlet (`darfAthlet`). `grantConsent` und `revokeByToken` schreiben schon mit dem Dienstzugang; die Löschfrist (ath-dh4) läuft in der Datenbank.
- **Weg:** Beide Aktionen schreiben mit dem Dienstzugang, danach fällt das Schreibrecht für Angemeldete ganz weg. Verworfen: „nur `pending` ohne Unterschrift anlegen“ (Vorschlag im Befund). Es ließe weiter selbst gewählte Links zu und verlangte eine Liste aller Unterschriftsfelder, die mit jeder neuen Spalte veraltet.
- **Mitgenommen (S, dieselbe Art):** `vbg_export_log_insert` lässt jeden Angemeldeten, auch Athleten, einen Exporteintrag im eigenen Namen erfinden. Seit ath-pz7.19 schreibt nur der Dienstzugang.
- **Grenze, benannt:** Wer den Link anfordern darf, sieht ihn und kann ihn selbst ausfüllen. Das verhindert kein Zeilenrecht; der Nachweis (Name, IP, Browser) macht es nachprüfbar. Auch das Leserecht auf Link und Nachweis bleibt, wie es ist (Frage an critical).
- Ledger: Durchgang am 28.12.2026.

## Overall goal
Der Export stützt sich nur auf Einwilligungen, die über den vorgesehenen Weg entstanden sind.

## Agent tasks
### Backend
1. `requestConsent` und `revokeConsent`: Schreiben mit dem Dienstzugang, erst nach den beiden Prüfungen; `requestConsent` liest einen offenen Vorgang wie bisher. Fehler und verlorene Antwort über `actionGuard`, keine rohe Datenbankmeldung.
2. Test (neu oder `test-vbg-consent.mjs`): ohne Rolle oder bei fremdem Athleten wird nichts geschrieben, auch nicht mit dem Dienstzugang; mit Gegenprobe. Kein weiterer Schreibweg mit dem Zugang des Nutzers in `src/`.
### Storage
1. Migration **0160**, eine Transaktion: Schreibregel von `vbg_consents` und Anlegeregel von `vbg_export_log` entfernen; `insert`, `update`, `delete`, `truncate` für `anon` und `authenticated` entziehen; Leserecht und Dienstzugang unverändert. Rückweg.
2. `angriffe.mjs`: je Rolle (Athlet, Trainer, Athletiktrainer, Physio, Admin) anlegen als erteilt, ändern, Widerruf löschen, Exporteintrag erfinden → alles abgewiesen; Lesen wie vorher; Gegenprobe ohne 0160 rot.
3. Abfragen für HG ohne Platzhalter: erteilte Einwilligungen ohne die Spuren, die der Link immer hinterlässt (Bedingung aus `grantConsent` zitieren, nur Zahlen je Status; geleerte Nachweise dürfen nicht als Fälschung zählen).
4. `docs/grosses-update.md`: **erst der Code, dann 0160** (der alte Code könnte danach keinen Link mehr anlegen); nach ath-pz7.19.
### Frontend
not needed for this task
### Critical
Review depth: deep — Einwilligung in die Weitergabe von Gesundheitsdaten.
Look at:
- Beide Aktionen — jede Prüfung liegt vor dem ersten Zugriff mit dem Dienstzugang; die Prüfung kann nicht still durchlassen.
- 0160 — kein Schreibweg für Angemeldete bleibt, auch nicht über Funktionen oder Spaltenrechte; Lesen unverändert.
- HGs Abfrage — ändert nichts, meldet echte Einwilligungen nicht als falsch.
### Device check
Lanes: web, Athletiktrainer (iPad quer): Einwilligung anfordern → Link erscheint; Link ohne Anmeldung öffnen und unterschreiben → „erteilt“; widerrufen → „widerrufen“; neu anfordern, Widerrufslink benutzen → „widerrufen“. (Lead misst, nur Demodaten.)
### Documentation
`ARCHITEKTUR.md` (wer schreibt eine Einwilligung), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/datenschutz/gesundheitsdaten.md`.

## Controls per layer
- **Aktion:** Test mit Attrappe. **Datenbank:** Angriffsproben je Rolle. **Zusammenspiel:** Durchgang im Browser mit 0160. **Echte Datenbank:** nur HGs Abfrage.

## Sequencing
Nach ath-dh4 (Migrationsnummer, gemeinsame Datei `grosses-update.md`); Branch auf ath-dh4, dazu ath-pz7.19. Backend, dann storage, critical, Messung, docs.

## Acceptance criteria
- [ ] Keine Rolle kann über die Schnittstelle eine Einwilligung anlegen, ändern oder löschen oder einen Exporteintrag erfinden.
- [ ] Anfordern, Unterschreiben, Widerrufen durch Verein und Link gehen wie vorher.
- [ ] HG kann vor dem Einspielen zählen, ob es auffällige Einwilligungen gibt.
- [ ] angriffe.mjs, Datenschutz-Prüfung, tsc, alle Testskripte und next build grün.
