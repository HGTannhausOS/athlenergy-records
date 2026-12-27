# Implementation Plan — ath-dh4

## Task
IP-Adresse und Browserkennung zu VBG-Einwilligungen werden nach der eingestellten Frist wirklich gelöscht. Die Funktion dafür gibt es seit 0093, aber nichts ruft sie auf, und unvollständige Einwilligungen übergeht sie.

## Context
- **HG 27.12.2026:** als kleine Aufgabe einplanen, Zählabfrage vorher an HG.
- `vbg_purge_consent_proof()` (0093): Vereinsfrist, sonst 365 Tage; nur Zeilen mit `granted_at`. IP und Kennung stehen aber schon ab der ersten Unterschrift da: Fehlt die zweite, bleiben sie für immer.
- Planprüfung (critical, concerns, `evidence/ath-cs5/planpruefung-1.md`, Abschnitt ath-dh4): alle Befunde übernommen.
- **HG 27.12.2026 (Gate A, freigegeben):** Fristbeginn ohne vollständige Einwilligung „Ab der letzten Aktivität“: der späteste gespeicherte Zeitpunkt aus Unterschrift, Widerruf oder Ablauf des Links; danach dieselbe Frist.
- **Grenzen, benannt:** Die Frist kommt vom heutigen Verein des Athleten; ohne Mannschaft gelten 365 Tage (eigener Befund). Lässt HGs Projekt `pg_cron` nicht zu, scheitert die Migration als Ganzes und ändert nichts; dann neue Aufgabe mit anderem Weg.
- Ledger: N 29/60 · Durchgang am 28.12.2026.

## Overall goal
Die zugesagte Löschfrist wird jeden Tag von selbst eingehalten, und HG kann nachsehen, dass es läuft.

## Agent tasks
### Storage
1. Migration **0159** in einer Transaktion: Funktion um die unvollständigen Zeilen ergänzen; `pg_cron` einrichten; einen gleichnamigen Auftrag entfernen, dann täglich planen. Rückweg in derselben Form.
2. Rechte: `anon`, `authenticated`, `service_role` ohne Nutzung von `cron` und ohne `execute` auf planen/entfernen/ändern.
3. Abfragen für HG, ohne Platzhalter: vorher `pg_available_extensions`; wie viele Zeilen der erste Lauf leert (die Funktion zählt selbst, mit `rollback`; ob der SQL-Editor das ausführt, sagen), unvollständige je Status; nachher: Auftrag genau einmal, letzter Lauf mit Ergebnis, Rechte am Schema.
4. Probe: alte vollständige und alte unvollständige Zeile geleert, junge bleibt, Vereinsfrist gilt, Einwilligung selbst unverändert, zweimal eingespielt ein Auftrag.
### Backend
not needed for this task
### Frontend
not needed for this task
### Critical
Review depth: standard — löscht Daten in der echten Datenbank.
Look at:
- 0159 — leert nur die zwei Spalten, nur nach Frist; Rechte; scheitert ganz oder gar nicht.
- Abfragen — ändern nichts, laufen ohne Anpassung.
### Device check
not needed for this task
### Documentation
`docs/aenderungen.md`, `docs/grosses-update.md`.

## Controls per layer
- **Datenbank:** Probe lokal. **Echte Datenbank:** HGs Abfrage nach dem Einspielen.

## Sequencing
Nach ath-cs5 (eine lokale Datenbank, Migrationsnummer).

## Acceptance criteria
- [ ] Der Auftrag läuft täglich und leert nur abgelaufene Nachweise, auch bei unvollständigen Einwilligungen.
- [ ] HG hat die Abfragen vor dem Einspielen.
- [ ] Migrationen von null, angriffe.mjs und alle Testskripte grün.
