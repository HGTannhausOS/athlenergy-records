# Erwartung vor 0166 (ath-a3f, storage Durchgang 1)

Festgelegt am 28.12.2026, **bevor 0166 eingespielt wurde** (lokal: 163 Migrationen,
hoechste 0165). Jede andere Abweichung als die hier genannten ist ein Fehler.

## 1. Lesemengen (`akte-lesen.mjs`, alle 86 Profile und anon, 15 Tabellen)

Aufnahme vorher: `lesen-vor-0166.json` (1305 Lesemengen).
Probezeilen: volle Akte fuer A (Athlet X), B (Athlet X mit staff_teams-Zeile),
T (Trainer mit staff_teams-Zeile der eigenen Mannschaft), ADM (erster Admin),
PH (Physio mit profiles.team_id = eine seiner staff_teams-Mannschaften).

Erwartet nach 0166: **genau 18 Abweichungen**, je -1 Zeile, ohne Zugang:
- Konto `admin_ADM`: die eigene ADM-Zeile in injuries, physio_sessions,
  injury_phases, anamnesis_records, injury_history, rehab_test_results,
  rehab_plan_items, injury_todos, rehab_goals (9);
- Konto `physio_PH`: die eigene PH-Zeile in denselben neun Tabellen (9).

Nicht betroffen: pain_reports, rehab_plan_checks, physio_recommendations
(eigener Zweig der Leseregel), injury_notes (las das Subjekt nie), die
Vorlagen (alte `for all`-Bedingung liegt in der Leseregel), jedes andere Konto
(can_treat_player liegt in can_view_player), anon (ohne Recht seit 0155).
`akte-lesen.mjs --vergleichen … --erwartet-0166` prueft genau das (Exit 1 sonst).

## 2. messwerte-rechte (`--vergleichen`) und `erwartung-0166.mjs`

Aufnahme vorher: `messwerte-vor-0166.json` (38182 Schluessel, 103 Regeln).
Regel siehe Kopf von `erwartung-0166.mjs`: nur pain_reports aendert sich.
Errechnet: **357 Schluessel aendern sich** (`messwerte-erwartung-0166.json`),
Gruppen:
- Behandelnde (admin_ohne, admin_mit, at_mehr, at_eins, physio_mit) verlieren
  anlegen/upsert (-> fehler 42501) und aendern/aendern_returning (-> n=0) fuer
  fremde Ziele, verschieben fremder Zeilen (-> n=0) und eigener Zeilen
  (-> fehler 42501);
- jede Rolle ausser anon: loeschen -> fehler 42501 (vorher n=0, DELETE entzogen);
- anon unveraendert; eigene Schmerzberichte (z = R) unveraendert.
Regeln: 103 -> 103, pain_reports_insert und _update mit `(player_id = ( SELECT
auth.uid() AS uid))`. bestand und gesamt unveraendert.
`messwerte-rechte --vergleichen` selbst meldet dann Unterschiede; massgeblich
ist `erwartung-0166.mjs --pruefe` (0 Abweichungen von der Erwartung).

## 3. Katalog (`katalog.sql`, Kette K1)

Gemessen in einer zurueckgerollten Kette vor dem Einspielen (`k1.txt`): vor 0166
362 Zeilen, nach 0166 387. Unterschied genau: 16 alte Schreibregeln weg
(13 `…_write`, injury_notes_update, pain_reports_insert/_update), 33 neue
Regeln (27 Akte, 6 Vorlagen; injury_notes_update und pain_reports_insert/
_update mit neuem Text), 7 Tabellenrechte ohne `d` (injury_notes auch ohne `w`),
2 Spaltenrechte `{authenticated=w/postgres}` (injury_notes.read_at, read_by),
7 Kommentare. Funktionen unveraendert. Zweiter Lauf, Rueckweg zweimal und 0166
erneut: Katalog jeweils gleich (A = R1 = R2, N1 = N2 = N3).

## 4. angriffe.mjs mit dem neuen Abschnitt 11

Vor 0166 (Stand 0165) **genau 84 Proben rot**, alle in Abschnitt 11, alle
anderen gruen; nach 0166 **0 rot**. Die 84:

| Gruppe | Proben | rot |
|---|---|---|
| Physio: Angriffe auf Befehle, die die App nicht anbietet | injuries loeschen; physio_sessions aendern; injury_notes aendern (gelesen setzen); injury_phases aendern, loeschen; pain_reports anlegen, aendern; anamnesis_records loeschen; injury_history aendern; rehab_test_results aendern; rehab_plan_items aendern; rehab_plan_checks anlegen, aendern, loeschen; physio_recommendations loeschen | 15 |
| Athletiktrainer: dieselben ausser injury_notes aendern | | 14 |
| Admin: dieselben ausser injury_notes aendern | | 14 |
| Athletiktrainer und Admin: Notiz-Text aendern (mit gelesen wie die App, read_by = selbst), gelesen fuer ein anderes Konto | 2 x 2 | 4 |
| Physio: anlegen mit created_by/filled_by = Athletiktrainer (10 Tabellen), created_by leer (injuries) | | 11 |
| Admin: Standardvorlage loeschen, umbenennen, is_standard=false (je anamnesis_templates, rehab_test_defs) | | 6 |
| Admin als Subjekt liest die eigene … (die neun Tabellen aus 1.) | | 9 |
| Physio mit staff_teams-Zeile der eigenen Mannschaft als Subjekt liest die eigene … | | 9 |
| Athlet ohne Zuordnung: Akte rehab_plan_checks loeschen (eigener Haken, `for all`) | | 1 |
| authenticated: DELETE auf den sieben Tabellen, UPDATE auf injury_notes ausser read_at/read_by | | 1 |
| **Summe** | | **84** |

Gruen vor und nach 0166 (also kein Unterschied): alle Erlaubt-Proben (Wege der
App mit created_by, returning, Upserts erster und zweiter am Tag, eigene
Vorlagen samt Kaskade, Notiz des Trainers), die Angriffe von Trainer und
Athleten (seit 0164 gesperrt; pain_reports loeschen hatte nie eine Regel),
injury_notes loeschen (nie eine Regel), die Mannschaftsgrenze (0164), alle
anderen Abschnitte. Abschnitt 9 „Physio traegt eine Behandlung ein“ bekommt
created_by wie die App; ohne diese Anpassung waere sie nach 0166 rot (1).

## 5. Mutanten (nach 0166, je `--mutante <datei>`, nur Abschnitt 11)

| Mutante | Aenderung | rot erwartet |
|---|---|---|
| M1 | injury_history_select `… and false` | 6: Physio/AT/Admin injury_history anlegen mit returning, loeschen (where id) |
| M2 | `grant update on injury_notes to authenticated` | 3: zweite Schicht, AT und Admin Notiz-Text aendern |
| M3 | `grant update (text) on injury_notes to authenticated` | 3: dieselben |
| M4 | injury_notes_update ohne Rollenpruefung | 1: Physio injury_notes aendern |
| M5 | injury_notes_update, WITH CHECK ohne read_by | 2: AT und Admin gelesen fuer ein anderes Konto |
| M6a | injuries_write aus 0078 wieder angelegt | 6: Admin und Physio als Subjekt lesen eigene injuries und rehab_plan_items (4); Physio created_by fremd und leer auf injuries (2). injuries loeschen bleibt gesperrt (kein DELETE-Recht) |
| M6b | physio_sessions_write aus 0078 wieder angelegt | 4: Physio/AT/Admin physio_sessions aendern (3); Physio created_by fremd physio_sessions (1). Das Subjekt liest die eigene Behandlung weiter nicht: die Unterabfrage auf injuries laeuft unter RLS und sieht die eigene Verletzung nicht |
| M7 | injuries_insert ohne created_by-Pruefung | 2: Physio created_by fremd und leer auf injuries |
| M8 | `grant delete on injuries to authenticated` | 1: zweite Schicht (die Regel haelt weiter) |
| M9 | pain_reports_insert mit `or can_treat_player(player_id)` | 3: Physio/AT/Admin pain_reports anlegen |
| M10 | anamnesis_templates_delete ohne `not is_standard` | 1: Admin Standard anamnesis_templates loeschen |
| M11 | pain_reports_update entfernt | 1: Athlet Schmerzbericht zweiter Upsert am selben Tag |
| M12 | rehab_plan_checks_insert `with check (true)` | 5: Trainer, Athlet mit staff_teams-Zeile, Physio, AT, Admin rehab_plan_checks anlegen |
| M13 | anamnesis_records_insert ohne filled_by-Pruefung | 1: Physio filled_by fremd |

Nach den Mutanten: Katalog gleich dem nach 0166 (jede Probe rollt zurueck).
