# Implementation Plan — ath-pz7.14

## Task
Die Leseregeln der neun Messwert-Tabellen fragen einmal je Abfrage, wen das Konto sehen darf, statt einmal je Zeile. Wer was darf, bleibt unverändert.

## Context
- Bead `ath-pz7.14`; alte Zeile B-59 in `docs/befunde.md`. HG 26.12.2026: vor `ath-pz7.13`; live erst mit dem großen Update.
- Vorbild `supabase/migrations/0138_leserechte_je_abfrage.sql` samt `supabase/rueckweg/0138_rueckweg.sql`: `lesbare_spieler()` (gleich `can_view_player`) und `lesbare_spieler_kraft()` (dazu `are_friends`) gibt es schon. Die Selbstprüfung auf der Zieldatenbank, `lock_timeout` und der Kopf mit Abfragen werden übernommen.
- `docs/fehlerarchiv.md` v2.0.2: Der erste Entwurf von 0138 brachte nichts, weil er die Schreibregeln `for all` stehen ließ. Sie gelten auch beim Lesen.
- Skills `migration` §3 bis §6, `datenschutz`; `docs/grosses-update.md` für Reihenfolge und Abfragen.
- `load_entries` darf der Athlet auch für sich selbst **nicht** lesen (`can_coach_player`). `lesbare_spieler()` enthält ihn selbst und ist dort falsch.

**Gemessen am 26.12.2026, lokal, Demo-Daten, Konto mit den meisten Mannschaften (a3febb3)**
- `/hub` 818 ms Median (15 Aufrufe), `/hub/mannschaft/<id>` 516 ms, `/admin/monitoring/uebersicht` 519 ms. In einem Einzellauf von `/hub` (952 ms) entfielen rund 850 ms auf `training_sessions`.
- Zählung über 1.201 Zeilen `training_sessions`: 181 ms mit Regel, 0,2 ms ohne.
- Nur die Leseregel auf `lesbare_spieler()` gestellt, Transaktion zurückgerollt, gleiche Zeilenzahl: `wellness_entries` 482 → 2,2 ms, `hrv_entries` 316 → 1,8 ms, `training_sessions` 195 → 1,9 ms. Ohne Wirkung auf `cmj_tests`, `submax_hr_tests`, `daily_loads`, `diagnostics`, `load_entries`: Alle fünf haben eine Schreibregel `for all`.
- `training_logs` hat lokal 0 Zeilen; dort ist die Wirkung nicht gemessen.

**Regeln heute (lokal aus `pg_policies`)**

| Tabelle | Lesen | Schreiben |
|---|---|---|
| training_sessions, training_logs | can_view_player | getrennt: selbst oder can_manage_player |
| wellness_entries, hrv_entries | can_view_player | getrennt: nur selbst |
| daily_loads, cmj_tests, submax_hr_tests | can_view_player | `for all`: can_coach_player |
| diagnostics | can_view_player oder are_friends | `for all`: can_manage_player |
| load_entries | can_coach_player | `for all`: can_manage_player |

Beide Schreibbedingungen sind auf diesen Tabellen in der Leseregel enthalten (gelesen: `can_manage_player` und `can_coach_player` bestehen aus Teilen von `can_view_player`; auf `load_entries` ist `can_manage_player` Teil von `can_coach_player`). Das Aufteilen nimmt also niemandem das Lesen. Die Proben unten belegen es.

**Nicht Teil:** Tabellen mit derselben Regelform, die heute eng gelesen werden (je Spieler oder je Tag, aus dem Code gelesen): `topup_runs`, `warmup_completions`, `exercise_selections`, `training_notes`, `pain_reports`, `cycle_checkins` und die Tabellen von Akte und Reha. Ein Befund hält sie fest.

**Voraussetzung:** 0138 ist eingespielt (`lesbare_spieler`, `lesbare_spieler_kraft`). Laut Repo liegt sie auf `main`; der Stand der echten Datenbank ist ungeprüft.

**Planprüfung critical, Runde 1 (26.12.2026, an a3febb3): concerns**, 5 b und 5 h, alle eingearbeitet. Bestätigt: Schreiben liegt auf allen neun Tabellen im Lesen, für jede Rolle; `can_coach_player` hängt nur von der Mannschaft ab; keine Views oder Trigger hängen an den Tabellen.

**Ledger:** N 7/60 · G 7/15 (mit `ath-dtd`). `ath-aui` (Zählabfrage in `selectIn.ts`, h, S) bleibt draußen: andere Rolle, und der Nutzen ist erst nach dieser Aufgabe messbar.

## Overall goal
Leseabfragen auf Messwerten kosten so viel wie ihre Zeilen, nicht so viel wie ihre Rechteprüfungen. Für jedes Konto ist die Menge der sichtbaren und änderbaren Zeilen dieselbe wie vorher.

## Agent tasks
### Frontend
not needed for this task
### Backend
not needed for this task
### Storage
**1. Migration `0153_leserechte_messwerte.sql`** (Nummer per `supabase migration new` prüfen).
- Neue Funktion `betreute_spieler()` für `load_entries`: eine Frage je Mannschaft an `can_coach_player`. Der Vertreter je Mannschaft wird über **alle** Profile gewählt, das eigene Konto eingeschlossen, und es gibt kein `union` mit dem eigenen Konto. (Anders als `lesbare_spieler()`: Sonst fehlte ein Trainer, der allein in seiner Mannschaft ist, in seiner eigenen Menge, und die Selbstprüfung bräche ab.) `security definer`, `search_path`, Rechte wie 0138.
- Leseregeln: `training_sessions`, `training_logs`, `wellness_entries`, `hrv_entries`, `daily_loads`, `cmj_tests`, `submax_hr_tests` mit `player_id = (select auth.uid()) or player_id in (select lesbare_spieler())`; `diagnostics` mit `lesbare_spieler_kraft()`; `load_entries` mit `betreute_spieler()`.
- Die fünf `for all`-Regeln in insert, update und delete aufteilen, Bedingungen wörtlich. Die übrigen Schreibregeln nicht anfassen.
- Selbstprüfung auf der Zieldatenbank wie 0138, über alle Profile, das eigene eingeschlossen: für alle Betreuerkonten und 20 Athleten stimmen `lesbare_spieler`, `lesbare_spieler_kraft` und `betreute_spieler` mit `can_view_player`, `are_friends` und `can_coach_player` überein. Eine Abweichung bricht ab. Sie meldet ihre Kontenzahl und bricht bei 0 ab.
- Regelvergleich vor jeder Änderung, als Mengengleichheit je Tabelle über Name, Befehl, permissive, Rollen, `using` und `with check`. Er kennt genau zwei gültige Stände: den von heute (dann einspielen) und den nach 0153 (dann „schon eingespielt", nichts ändern). Alles andere bricht ab und nennt Tabelle, Regel und gefundenen Text. Der Solltext stammt aus Postgres 17 lokal; die Version der echten Datenbank ist ungeprüft, das steht im Kopf.
- Kopf: Anlass, Messung, Voraussetzung 0138, Vorher-Abfrage (darin: beide Funktionen vorhanden, Soll 2), Nachher-Abfrage, Zeitpunkt, Rückweg; ohne Platzhalter. Ein zweiter Lauf ändert nichts.

**2. `supabase/rueckweg/0153_rueckweg.sql`**: stellt die Regeln von heute wörtlich wieder her, auch bei zweimaligem Lauf; `betreute_spieler()` bleibt stehen.

**3. Proben am lokalen Stack (mit Ausgabe im Bericht).** Skript in `scripts/`, damit es wiederholbar ist; es läuft in Transaktionen und rollt zurück.
- **Konten:** Die Demo-Daten haben nicht jede Rolle. Die Probe legt die fehlenden in der Transaktion an (Muster `konto()` in `angriffe.mjs`): Admin mit und ohne Mannschaft, Trainer mit und ohne Mannschaft und einer allein in seiner Mannschaft, Athletiktrainer mit einer und mehreren Mannschaften, Physio mit und ohne Zuordnung, Athlet mit und ohne Mannschaft, Freund angenommen und offen, anon. Fehlt ein Konto, bricht die Probe ab.
- **Lesen:** je Rolle und Tabelle dieselbe Menge von Schlüsseln vorher und nachher. Gezählt wird „sichtbar" und „nicht sichtbar": Wo eine Rolle etwas sehen darf, muss sichtbar über 0 sein; wo nicht, nicht sichtbar über 0. `training_logs` ist lokal leer, dort legt die Probe Zeilen an.
- **Schreiben:** je Rolle an eigener, betreuter und fremder Zeile Anlegen, Ändern, Löschen, dazu `on conflict do update`, `update … returning` und das Verschieben von `player_id` von betreut nach fremd und zurück. Verglichen werden Fehlercode **und** Zahl der betroffenen Zeilen.
- **Gegenproben**, jede nennt die Probe, die rot wurde: `load_entries` über `lesbare_spieler()` (mit einem Athleten, der eigene Zeilen hat); `diagnostics` über `lesbare_spieler()` (Freund verliert Zeilen); `cmj_insert` mit `can_view_player` (Athlet dürfte anlegen); eine fremde Bedingung in einer der neun Regeln → der Regelvergleich bricht ab; `betreute_spieler()` über `can_view_player` → die Selbstprüfung bricht ab.
- **Dauerhaft in der CI:** `scripts/sicherheit/angriffe.mjs` bekommt: Spieler liest eigene `load_entries` → gesperrt; Spieler und Trainer lesen fremde Zeilen auf allen neun Tabellen → gesperrt; Freund angenommen liest `diagnostics` → erlaubt, offen → gesperrt; Freund liest `training_sessions` → gesperrt.
- `explain (analyze)` je Tabelle vorher und nachher. Die Prüffunktion steht nicht mehr in der Zeilenfilterung.
- `scripts/sicherheit/angriffe.mjs` und `test-migrations.mjs` grün; Rückweg eingespielt, verglichen, Migration erneut eingespielt.
- Ein `supabase db reset` nur nach Rückfrage beim Lead.

### Critical
Review depth: deep — Zugriffsregeln auf Gesundheitsdaten.
Look at:
- Jede der neun Leseregeln — dieselbe Menge wie vorher, für jede Rolle.
- `load_entries` — der Athlet sieht seine eigenen Zeilen weiterhin nicht.
- `diagnostics` — Freunde sehen, was sie heute sehen, nicht mehr.
- `betreute_spieler()` — hängt `can_coach_player` wirklich nur von der Mannschaft ab? Konten ohne Mannschaft.
- Aufgeteilte Schreibregeln — `using` und `with check` wörtlich, keine Lücke bei update.
- Selbstprüfung, Regelvergleich und Proben — können sie rot werden?
- Rückweg — stellt er den heutigen Stand wörtlich her?
### Device check
not needed for this task: keine sichtbare Änderung. Der Lead vergleicht Seiten und misst.
### Documentation
`docs/grosses-update.md` (Reihenfolge, Vorher- und Nachher-Abfrage, Rückweg); `docs/aenderungen.md` eine Zeile; `docs/befunde.md` B-59 Status; Skill `migration` §3 (für Tabellen mit vielen Zeilen `lesbare_spieler()`, nie `for all`); `ARCHITEKTUR.md`, falls die Funktionen aus 0138 dort stehen.

## Controls per layer
- **Rechte:** Mengenvergleich je Rolle und Tabelle; fängt zu viel und zu wenig. Danach dauerhaft die erweiterten Angriffsproben in der CI.
- **Echte Datenbank:** Regelvergleich und Selbstprüfung in der Migration selbst; kein anderes Mittel vorher.
- **Tempo:** `explain` je Tabelle; der Lead misst `/hub`, Mannschaftsseite und Monitoring-Übersicht vorher und nachher mit demselben Skript. Lokale Zahlen vergleichen zwei Stände, sie sagen nichts über die echte Ladezeit.
- **Viele Nutzer gleichzeitig:** kein Mittel in dieser Aufgabe.
- **Später hinzukommende Regeln:** kein Mittel. Ob `test-migrations` künftig `for all` auf diesen Tabellen ablehnt, ist ein möglicher Befund.

## Sequencing
Storage (Proben am alten Stand zuerst, damit das Vorher feststeht), Messung durch den Lead, critical, CI.

## Acceptance criteria
- [x] Für jede geprüfte Rolle und jede der neun Tabellen ist die Menge der lesbaren Zeilen vorher gleich nachher; jede Tabelle hat Bestand, und jede Rolle hat, je nach Recht, sichtbare oder verborgene Zeilen über 0.
- [x] Anlegen, Ändern und Löschen verhalten sich je Rolle wie vorher.
- [x] In `explain` läuft auf keiner der neun Tabellen beim Lesen eine Prüffunktion je Zeile.
- [x] `/hub` vorher und nachher gemessen, Zahlen im Bericht.
- [x] Alle fünf Gegenproben werden rot, mit Ausgabe im Bericht, auch Regelvergleich und Selbstprüfung der Migration.
- [x] Ein zweiter Lauf der Migration ändert nichts.
- [x] Die neuen Angriffsproben laufen in der CI.
- [x] Rückweg ausgeführt und verglichen.
- [x] Vorher- und Nachher-Abfrage ohne Platzhalter in Migration und `docs/grosses-update.md`.
- [x] `check.mjs` grün, CI grün mit SHA.

## Gate A decisions
- 26.12.2026, HG, Dialog: Reihenfolge (Zugriffsregeln zuerst / erst ath-pz7.13) → **Zugriffsregeln zuerst**.
- 26.12.2026, HG, Dialog: Live-Termin (Vorab einspielen / Mit dem großen Update) → **Mit dem großen Update**.
- 26.12.2026, HG, Dialog: „Gate A für ath-pz7.14 freigeben?" → **Freigeben**.
