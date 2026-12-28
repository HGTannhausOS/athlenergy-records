# Implementation Plan — ath-04b

## Task
Eine VBG-Einwilligung kann niemand mehr über die Schnittstelle fälschen, ändern oder löschen. Trainer und Physio kommen auch nicht mehr an den Link der Eltern. Erteilt wird nur über den Link, widerrufen über den Widerrufslink oder den Knopf des Vereins.

## Context
- **HG 27.12.2026 (Dialog):** „Direkt nach Physio-Recht (Recommended)“; Klasse a.
- **Ursache:** `vbg_consents_write` (0091) ist `for all` über `can_coach_player`. Trainer, Athletiktrainer, Physio und Admin der Mannschaft können damit eine erteilte Einwilligung anlegen oder einen Widerruf löschen. Der Export (`evaluateConsent`, `src/lib/vbgConsent.ts`) vertraut `status`, `scope`, `created_at` und `granted_at` und gäbe dann Gesundheitsdaten ohne Einwilligung weiter.
- **Gelesen, 28.12.2026:** Mit dem Zugang des Nutzers schreiben nur zwei Stellen, `requestConsent` und `revokeConsent` (`src/app/admin/progress/vbg/consent-actions.ts`). Beide prüfen vorher Rolle (Athletiktrainer, Admin) und Athlet (`darfAthlet`). `grantConsent` und `revokeByToken` schreiben schon mit dem Dienstzugang; die Löschfrist (ath-dh4) läuft in der Datenbank.
- **Weg:** Beide Aktionen schreiben mit dem Dienstzugang, danach fällt das Schreibrecht für Angemeldete ganz weg. Verworfen: „nur `pending` ohne Unterschrift anlegen“ (Vorschlag im Befund). Es ließe weiter selbst gewählte Links zu und verlangte eine Liste aller Unterschriftsfelder, die mit jeder neuen Spalte veraltet.
- Planprüfung (critical, concerns, `evidence/ath-04b/planpruefung-1.md`): alle Befunde übernommen.
- **Zweite Lücke (F1, Klasse a):** Trainer und Physio lesen über die Schnittstelle den Link (`token`) und den Widerrufslink jeder Einwilligung ihrer Mannschaft, obwohl die App ihnen beides nicht gibt. Mit dem Link unterschreiben sie als Eltern, mit dem anderen widerrufen sie im Namen der Familie. **HG 28.12.2026 (Gate A, freigegeben):** „Ja, beide zusammen (Recommended)“.
- **Mitgenommen (S, dieselbe Art):** `vbg_export_log_insert` lässt jeden Angemeldeten, auch Athleten, einen Exporteintrag im eigenen Namen erfinden. Die App schreibt ihn seit jeher nur mit dem Dienstzugang.
- **Grenzen, benannt:** Athletiktrainer und Admin fordern den Link an, sehen ihn und könnten ihn selbst ausfüllen. Nachprüfbar ist das über IP und Browser, solange die Frist läuft (ab 30 Tage, stellt der Athletiktrainer ein). Ein Athletiktrainer nur mit `profiles.team_id`, ohne Zeile in `staff_teams`, kann danach anfordern; heute weist ihn die Zeilenregel ab, die App hält ihn schon für zuständig (F4).
- **Lesen sonst unverändert:** `can_coach_player` ist eine Teilmenge von `can_view_player`; mit der `for all`-Regel fällt kein Leserecht weg.
- Ledger: Durchgang am 28.12.2026.

## Overall goal
Der Export stützt sich nur auf Einwilligungen, die über den vorgesehenen Weg entstanden sind.

## Agent tasks
### Backend
1. `requestConsent` und `revokeConsent`: Schreiben mit dem Dienstzugang, erst nach den beiden Prüfungen; den offenen Vorgang zum Wiederverwenden liest `requestConsent` ebenso, nach den Prüfungen. Fehler und verlorene Antwort über `actionGuard`, keine rohe Datenbankmeldung.
2. Test (neu oder `test-vbg-consent.mjs`): ohne Rolle oder bei fremdem Athleten kein Schreibaufruf auf `vbg_consents` (gezählt werden Schreibaufrufe, nicht Zugänge; `darfAthlet` liest selbst mit dem Dienstzugang). Vier Gegenproben: Athletenprüfung je Aktion weg, Rollenprüfung weg, Schreiben vor die Prüfung gezogen. Dazu der Fall aus F4.
### Storage
1. Migration **0160**, eine Transaktion: Schreibregel von `vbg_consents` und Anlegeregel von `vbg_export_log` entfernen; `insert`, `update`, `delete`, `truncate` für PUBLIC, `anon` und `authenticated` entziehen; Lesen nur noch auf die Spalten ohne `token`, `revoke_token`, `proof_ip`, `proof_user_agent`. Selbstprüfung der wirksamen Rechte je Rolle (Tabelle, Spalten) und dass keine unbekannte Regel übrig ist. Unabhängig von 0158 und 0159. Rückweg mit dem Satz, dass er die Lücke öffnet; vor dem alten Code einzuspielen, sonst kann der Verein nicht widerrufen.
2. `angriffe.mjs`: je Rolle (ohne Anmeldung, Athlet, Trainer, Athletiktrainer, auch `at_team`, Physio, Admin) anlegen als erteilt, ändern, Widerruf löschen, leeren, Link lesen, Exporteintrag erfinden → alles abgewiesen; Status und Datum lesen wie vorher. Jede Probe hat eine Zeile der eigenen Mannschaft (sonst kann sie nicht scheitern); vorher aufschreiben, welche ohne 0160 rot werden müssen. Die Rechte selbst zusätzlich prüfen.
3. Abfragen für HG ohne Platzhalter: auffällige Einwilligungen, je Status und je verletzter Bedingung (Liste in F3, wörtlich aus `requestConsent` und `grantConsent`), nur Zahlen, Wort „auffällig“. Dabei steht, was keine Abfrage sieht: ein gelöschter Widerruf des Vereins, eine sorgfältig nachgebaute Zeile. Gegenprobe: echte Zeile über den Link ergibt 0. **Die Abfrage läuft vor 0159**, weil dessen erster Lauf die beste Spur (IP, Browser) alter Zeilen leert.
4. `docs/grosses-update.md`: **erst der Code, dann 0160** (der alte Code könnte danach keinen Link mehr anlegen); nach ath-pz7.19.
### Frontend
`src/app/admin/progress/vbg/page.tsx`: Spaltenliste statt `*`; an `ConsentManager` gehen nur die angezeigten Felder.
### Critical
Review depth: deep — Einwilligung in die Weitergabe von Gesundheitsdaten.
Look at:
- Leser von `vbg_consents` mit dem Zugang des Nutzers — keiner braucht eine gesperrte Spalte, keiner liest `*`.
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
Nach ath-dh4 (Migrationsnummer, gemeinsame Datei `grosses-update.md`); Branch von `entwicklung` f64c2a8 (enthält ath-cs5, ath-dh4 und ath-pz7.19). Backend, frontend, dann storage, critical, Messung, docs.

## Acceptance criteria
- [ ] Keine Rolle kann über die Schnittstelle eine Einwilligung anlegen, ändern oder löschen oder einen Exporteintrag erfinden.
- [ ] Trainer, Physio und Athlet können weder Link noch Widerrufslink noch Nachweis über die Schnittstelle lesen.
- [ ] Anfordern, Unterschreiben, Widerrufen durch Verein und Link gehen wie vorher.
- [ ] HG kann vor dem Einspielen zählen, ob es auffällige Einwilligungen gibt.
- [ ] angriffe.mjs, Datenschutz-Prüfung, tsc, alle Testskripte und next build grün.
