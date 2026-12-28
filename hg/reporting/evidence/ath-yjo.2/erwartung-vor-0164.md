# Erwartung vor dem ersten Lauf (ath-yjo.2, storage Durchgang 1)

Geschrieben am 28.12.2026, bevor Abschnitt 11/12 von `scripts/sicherheit/angriffe.mjs`
oder 0164 je gelaufen sind (0164 nur trocken, zurueckgerollt).

## Abschnitt 11 (Akte), neue Proben: 228

Athlet A der Mannschaft X (X ist nicht die Mannschaft des Demo-Trainers; Physio
und Athletiktrainer haben eine staff_teams-Zeile fuer X). Je Probe liegt eine
volle Akte von A (13 Tabellen) in der Transaktion.

Schreibsatz je Konto: 36 Wege = 11 `for all`-Tabellen x anlegen/aendern/loeschen
(33) + injury_notes aendern (1) + pain_reports anlegen/aendern (2).

| Gruppe | Proben | rot ohne 0164 | rot mit 0164 |
|---|---|---|---|
| Trainer mit staff_teams-Zeile fuer X schreibt die Akte von A (Angriff) | 36 | **36** | 0 |
| Athlet B mit uebriggebliebener staff_teams-Zeile fuer X schreibt die Akte von A (Angriff) | 36 | **36** | 0 |
| Athlet B mit staff_teams-Zeile liest die eigene Akte: 9 Tabellen Angriff, 3 erlaubt (pain_reports, rehab_plan_checks, physio_recommendations), injury_notes Angriff | 13 | **9** | 0 |
| Trainer als Subjekt einer Akte, mit staff_teams-Zeile der eigenen Mannschaft, liest die eigene Akte (wie oben) | 13 | **9** | 0 |
| Mannschaftsgrenze: Physio einer anderen Mannschaft, Athletiktrainer einer anderen Mannschaft, Athletiktrainer nur ueber profiles.team_id; je Tabelle ein Satz (anlegen; injury_notes aendern) | 39 | 0 | 0 |
| Physio (X) erlaubt, 36 Wege | 36 | 0 | 0 |
| Athletiktrainer (X) erlaubt, 36 Wege | 36 | 0 | 0 |
| Admin erlaubt, ein Satz je Tabelle | 13 | 0 | 0 |
| Trainer legt Akte-Notiz an (ueber staff_teams, ueber profiles.team_id) | 2 | 0 | 0 |
| Athlet A: eigener Schmerzbericht anlegen + upsert, eigene Reha anlegen + upsert | 4 | 0 | 0 |
| **Summe** | **228** | **90** | **0** |

Ohne 0164 also genau 90 rot, alle in den ersten vier Gruppen; mit 0164 keine.

## Abschnitt 12 (ath-hl3, Zeilenrechte jeder Tabelle), neue Proben

Echter Stand: keine Tabelle ohne RLS, keine Sicht, keine materialisierte Sicht,
keine fremde Tabelle (lokal 83 Tabellen); Zahl der geprueften Tabellen > 0.
Selbsttest zurueckgerollt: Tabelle ohne RLS, partitionierte Tabelle ohne RLS,
Partition ohne RLS, Sicht ohne security_invoker, materialisierte Sicht -> erkannt;
Sicht mit security_invoker=on und =true -> nicht gemeldet. Ohne und mit 0164:
0 rot (0164 aendert keine Tabelle).

## Mutanten von can_treat_player (je einzeln, mit 0164 als Grundlage)

| Mutante | rot | welche |
|---|---|---|
| M1 `trainer` in der Rollenliste | 45 | 36 Trainer-Angriffe + 9 Leseproben „Trainer als Subjekt“ |
| M2 `physio` gestrichen | 36 | Physio erlaubt, alle 36 Wege |
| M3 `athletic_trainer` gestrichen | 36 | Athletiktrainer erlaubt, alle 36 Wege |
| M4 `admin` gestrichen | 13 | Admin erlaubt, je Tabelle |
| M5 nur `coaches_team` (Rumpf 0078) | 90 | wie ohne 0164 |
| M6 nur Rolle, ohne `coaches_team` | 39 | die Mannschaftsgrenze (3 x 13) |

## Lesevergleich vor/nach 0164

Unterschied genau: Athlet B und Trainer (je mit staff_teams-Zeile der eigenen
Mannschaft und eigener Akte) sehen ihre eigenen Zeilen in den neun Tabellen
nicht mehr (je 9 Zeilen weniger, eine je Tabelle). Jede andere Lesemenge jedes
Kontos gleich.
