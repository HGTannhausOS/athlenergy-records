# Implementation Plan — ath-a3f (mit ath-d1v)

## Task
In der Akte lässt die Datenbank nur noch zu, was die App anbietet: Verletzungen löscht niemand mehr über die Schnittstelle, Schmerzbericht und Reha-Haken trägt nur der Athlet selbst ein, fremde Notizen ändert niemand.

## Context
- **HG 28.12.2026:** „Beides sperren (Recommended)“, eine Aufgabe, zuerst das Löschen von Verletzungen. Gate A: „Freigeben (Recommended)“, 28.12.2026.
- Herkunft: Planprüfung ath-yjo.2, Befunde 2 und 3 (`evidence/ath-yjo.2/`).
- **Planprüfung 1** (deep: 11 h, keine a oder b), `evidence/ath-a3f/planpruefung-1.md`: eingearbeitet, unten als P1 bis P11 in ihrer Reihenfolge. Die Tabelle ist dort Zelle für Zelle bestätigt.
- `0164_akte_nur_behandelnde.sql`: `can_treat_player` (Physio, Athletiktrainer, Admin, mit Mannschaft) ist die eine Antwort auf „wer behandelt“. Bleibt. Muster für Vorprüfung, Selbstprüfung, Rückweg und Abfragen.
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
- **Eigene Akte (P2), HG 28.12.2026: „Ja, wie vorgesehen (Recommended)“:** Wer sich selbst behandeln dürfte (Admin; Physio oder Athletiktrainer der eigenen Mannschaft) und selbst eine Akte hat, liest sie heute nur, weil die Schreibregeln auch Lesen erlauben. Nach 0166 nicht mehr. 0078 will es so („Subjekt sieht die Akte nicht direkt“).
- **Standardvorlagen (P3), HG 28.12.2026: „Ja, gleich mitnehmen (Recommended)“:** Ein Admin kann über die Schnittstelle Standard-Anamnesebögen und Standardtests löschen, und damit alle ausgefüllten Bögen und Ergebnisse daran. Die App bietet das nicht an.
- **Grenzen, benannt (P4, P9):** Wer behandelt, kann über die Schnittstelle weiter jede Spalte einer Zeile ändern, die er ändern darf. Ein Athlet könnte einen Schmerzbericht an eine fremde Verletzung hängen, wenn er deren Kennung kennte (eigener Befund).
- Findings gefaltet: ath-d1v. Ledger: beim Gate messen (Ausnahme: Klasse a).

## Overall goal
Kein Konto kann in Gesundheitsakten über die Schnittstelle etwas anlegen, ändern oder löschen, wo die App diesen Schritt nicht anbietet (je Tabelle und Befehl, nicht je Spalte).

## Agent tasks
### Storage
1. **0166**, nach 0164 und 0165:
   - Die Regeln `for all` der Tabellen oben werden durch Regeln je Befehl ersetzt; nur die Befehle der Tabelle, mit den Bedingungen von heute (`can_treat_player`). `injury_notes_insert` behält seinen Namen (0161 und 0165 nennen ihn). Jede Anlegeregel verlangt dazu, dass der Eintragende er selbst ist (`created_by`, wie die App es überall setzt; vorher je Aufruf belegen). Lesen läuft nur noch über die Leseregeln.
   - Zweite Schicht: `authenticated` verliert das Tabellenrecht DELETE, wo niemand löscht (sieben Tabellen). Kaskaden und Dienstzugang bleiben.
   - Standardvorlagen löscht über die Schnittstelle niemand; eigene Vorlagen wie bisher, samt der Kaskade, vor der die App warnt.
   - `injury_notes`: Ändern nur Athletiktrainer und Admin, die den Athleten behandeln; Tabellenrecht UPDATE entziehen, dann nur `read_at` und `read_by` geben; `read_by` ist der Anmeldende. Die Selbstprüfung liest die wirksamen Rechte (P5).
   - `pain_reports`, `rehab_plan_checks`: Anlegen und Ändern nur `player_id = auth.uid()`. Der Upsert der App muss weiter gehen, auch der zweite am selben Tag.
   - Vorprüfung, Selbstprüfung, Rückweg, ausdrückliche Rechte (nie `grant all`), Kommentare. Die Vorprüfung erkennt und entfernt eine `for all`-Regel, die ein erneuter Teil von 0078 oder 0080 wieder angelegt hat. Erneutes 0164 oder 0154: Rückweg 0166, Datei, 0166, lokal geprobt (P6).
2. Abfrage ohne Platzhalter für HG, vorher: Stand der Regeln und Spaltenrechte; Zahl der Schmerzberichte und Haken und der Akte-Zeilen, deren Subjekt kein Athlet ist (nur Anzahl). Wer sie eingetragen hat, zeigt keine Spalte: dazusagen.
3. `angriffe.mjs` Abschnitt 11: je Tabelle, Befehl und Rolle eine Probe, die die Schreibregel misst und nicht die Sichtbarkeit (Muster `aendereNotiz`, mit der SET-Liste der App). Die Erlaubt-Proben decken jeden Schreibweg aus `akte/actions.ts`, mit einem eigenen Helfer für `returning` und gezählte Löschungen (P1). Vergleich der Lesemengen mit Zeilen für `rehab_plan_checks` und einem Admin als Subjekt: genau dieser eine Unterschied muss erscheinen (P2, P8). Mutanten mit Vorhersage.
4. Statische Prüfung: Schreibt irgendeine Datei in `src` mit dem Nutzerzugang auf eine der Tabellen mit einem Befehl, den 0166 nicht erlaubt, wird ein Test rot. Er liest die Befehle aus 0166, nicht aus einer Abschrift; Selbsttest mit kaputter und heiler Fassung (P7). So fällt eine neue Funktion der App vor dem Einspielen auf.
5. `docs/grosses-update.md`: Reihenfolge, Abfragen, Zeile in Schritt 1, Rückweg-Paare; Zeile 0164 bleibt nach 0166 wahr, 0164-C bekommt einen Hinweis; neue Zeile 0166 (keine `for all`-Regel auf den dreizehn Tabellen); Rückweg 0155 nach 0166 als Paar.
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
Vom Lead im Browser: Athlet meldet Schmerz zweimal am selben Tag und hakt Reha ab; Physio legt Verletzung an, schaltet die Phase weiter, trägt Behandlung, Test, Ziel, To-do und Empfehlung ein und entfernt sie, wo die App es anbietet, speichert VBG-Daten, die Vorgeschichte und die Anamnese zweimal; ein Durchgang als Admin; Athletiktrainer bestätigt eine Übergabe.
### Documentation
`ARCHITEKTUR.md` (Zeile „Akte schreiben“), `docs/aenderungen.md`, `docs/datenschutz/gesundheitsdaten.md`.

## Controls per layer
- **Datenbank:** `angriffe.mjs` mit Mutanten; Vergleich der Lesemengen je Konto vor und nach 0166. **App:** statische Prüfung und Browser.

## Sequencing
Nach dem Merge von ath-6k8. Storage, critical, Messung, docs.

## Acceptance criteria
- [ ] Kein angemeldetes Konto löscht über die Schnittstelle eine Verletzung, eine Phase, eine Anamnese, eine Empfehlung, einen Schmerzbericht oder einen Reha-Haken. Ausnahme: die Kaskade beim Löschen einer eigenen Vorlage, wie in der App.
- [ ] Schmerzbericht und Reha-Haken legt nur der Athlet für sich an und ändert nur er.
- [ ] Der Text einer Notiz lässt sich mit keinem Konto ändern; „gelesen“ setzt nur Athletiktrainer oder Admin.
- [ ] Jeder Schreibweg der Akte in der App geht wie vorher; die Lesemengen aller Rollen sind gleich, außer der eigenen Akte (P2).
- [ ] `angriffe.mjs`, `pruefe.mjs`, `tsc`, alle Testskripte und `next build` grün.
