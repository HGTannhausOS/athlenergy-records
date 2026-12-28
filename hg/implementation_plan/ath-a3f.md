# Implementation Plan — ath-a3f (mit ath-d1v)

## Task
In der Akte lässt die Datenbank nur noch zu, was die App anbietet: Verletzungen löscht niemand mehr über die Schnittstelle, Schmerzbericht und Reha-Haken trägt nur der Athlet selbst ein, fremde Notizen ändert niemand.

## Context
- **HG 28.12.2026:** „Beides sperren (Recommended)“, eine Aufgabe, zuerst das Löschen von Verletzungen. Gate A offen.
- Herkunft: Planprüfung ath-yjo.2, Befunde 2 und 3 (`evidence/ath-yjo.2/`).
- `0164_akte_schreiben_nur_behandelnde.sql`: `can_treat_player` (Physio, Athletiktrainer, Admin, mit Mannschaft) ist die eine Antwort auf „wer behandelt“. Bleibt. Muster für Vorprüfung, Selbstprüfung, Rückweg und Abfragen.
- Einziger Schreiber der App hinter RLS ist `src/app/akte/actions.ts`, gelesen am 28.12.2026:

| Tabelle | Anlegen | Ändern | Löschen |
|---|---|---|---|
| `injuries` | Behandelnde | Behandelnde | **niemand** |
| `injury_phases` | Behandelnde | **niemand** | **niemand** |
| `physio_sessions` | Behandelnde | **niemand** | Behandelnde |
| `injury_history` | Behandelnde | **niemand** | Behandelnde |
| `anamnesis_records` | Behandelnde | Behandelnde | **niemand** |
| `rehab_test_results` | Behandelnde | **niemand** | Behandelnde |
| `rehab_plan_items` | Behandelnde | **niemand** | Behandelnde |
| `physio_recommendations` | Behandelnde | Behandelnde (aktiv oder nicht) | **niemand** |
| `injury_todos`, `rehab_goals` | Behandelnde | Behandelnde (Haken) | Behandelnde |
| `injury_notes` | wie heute (auch Trainer, `can_coach_player`) | Athletiktrainer und Admin, nur „gelesen“ | niemand (heute schon) |
| `pain_reports`, `rehab_plan_checks` | nur der Athlet, eigene | nur der Athlet, eigene | **niemand** |

- **Nicht dabei:** Lesen; `rehab_test_defs` und `anamnesis_templates` (Vorlagen des Eigentümers); Akte-Notizen anlegen (ath-n0a); TRUNCATE (ath-88g); Termine.
- **Folge, die HG kennen soll:** Eine versehentlich angelegte Verletzung kann auch ein Admin nicht löschen, nur abschließen. Das bietet die App schon heute nicht an. Löschen eines Athleten samt Akte bleibt möglich (Dienstzugang, Kaskade).
- Findings gefaltet: ath-d1v. Ledger: beim Gate messen (Ausnahme: Klasse a).

## Overall goal
Kein Konto kann Gesundheitsakten über die Schnittstelle stärker verändern als über die App.

## Agent tasks
### Storage
1. **0166**, nach 0164 und 0165:
   - Die Regeln `for all` der Tabellen oben werden durch Regeln je Befehl ersetzt; nur die Befehle der Tabelle, mit den Bedingungen von heute (`can_treat_player`). Lesen läuft weiter nur über die Leseregeln: vorher belegen, dass keine Leseregel sich auf die Schreibregel stützt (eine Regel `for all` erlaubt auch Lesen).
   - `injury_notes`: Ändern nur Athletiktrainer und Admin, die den Athleten behandeln; nur `read_at` und `read_by` (Spaltenrecht), `read_by` ist der Anmeldende.
   - `pain_reports`, `rehab_plan_checks`: Anlegen und Ändern nur `player_id = auth.uid()`. Der Upsert der App muss weiter gehen, auch der zweite am selben Tag.
   - Vorprüfung, Selbstprüfung, Rückweg (vor dem Rückweg 0164), Verhalten bei erneutem 0078, 0080 und 0164, ausdrückliche Rechte, Kommentare.
2. Abfrage ohne Platzhalter für HG, vorher: Stand der Regeln und Spaltenrechte; Zahl der Schmerzberichte und Haken (nur Anzahl). Wer sie eingetragen hat, zeigt keine Spalte: dazusagen.
3. `angriffe.mjs` Abschnitt 11: je Tabelle, Befehl und Rolle eine Probe, die die Schreibregel misst und nicht die Sichtbarkeit (Muster `aendereNotiz`); die Erlaubt-Proben decken jeden Schreibweg aus `akte/actions.ts`. Mutanten mit Vorhersage.
4. Statische Prüfung: Schreibt `akte/actions.ts` auf eine Tabelle mit einem Befehl, den die Tabelle oben nicht kennt, wird ein Test rot. So fällt eine neue Funktion der App vor dem Einspielen auf.
5. `docs/grosses-update.md`: Reihenfolge, Abfragen, Zeile in Schritt 1, Rückweg-Paare; Zeile 0164 bleibt nach 0166 wahr.
### Backend
Not needed for this task: Die App schreibt nur, was erlaubt bleibt.
### Frontend
Not needed for this task.
### Critical
Review depth: deep — Rechte auf Gesundheitsakten.
Look at:
- Die Tabelle stimmt mit jedem Schreiber überein, auch mit Funktionen in der Datenbank, Auslösern und dem Dienstzugang.
- Lesen: Kein Konto verliert oder gewinnt eine Zeile, weil eine Regel `for all` wegfällt.
- `insert … returning` und Upsert der App gehen unter den neuen Regeln und Spaltenrechten.
- Reihenfolge und Rückweg zu 0164 und 0165.
### Device check
Vom Lead im Browser: Athlet meldet Schmerz zweimal am selben Tag und hakt Reha ab; Physio legt Verletzung an, schaltet die Phase weiter, trägt Behandlung, Test, Ziel, To-do und Empfehlung ein und entfernt sie, wo die App es anbietet; Athletiktrainer bestätigt eine Übergabe.
### Documentation
`ARCHITEKTUR.md` (Zeile „Akte schreiben“), `docs/aenderungen.md`, `docs/datenschutz/gesundheitsdaten.md`.

## Controls per layer
- **Datenbank:** `angriffe.mjs` mit Mutanten; Vergleich der Lesemengen je Konto vor und nach 0166. **App:** statische Prüfung und Browser.

## Sequencing
Nach dem Merge von ath-6k8. Storage, critical, Messung, docs.

## Acceptance criteria
- [ ] Kein angemeldetes Konto löscht eine Verletzung, eine Phase, eine Anamnese, eine Empfehlung, einen Schmerzbericht oder einen Reha-Haken.
- [ ] Schmerzbericht und Reha-Haken legt nur der Athlet für sich an und ändert nur er.
- [ ] Der Text einer Notiz lässt sich mit keinem Konto ändern; „gelesen“ setzt nur Athletiktrainer oder Admin.
- [ ] Jeder Schreibweg der Akte in der App geht wie vorher; die Lesemengen aller Rollen sind gleich.
- [ ] `angriffe.mjs`, `pruefe.mjs`, `tsc`, alle Testskripte und `next build` grün.
