# Erwartung vor der Messung — storage ath-pz7.20, Durchgang 1

Geschrieben 2026-12-28 um 04:57 UTC (05:57 Berlin), bevor `angriffe.mjs` mit Abschnitt 13 zum ersten Mal lief.

## Gesunder Lauf

- Abschnitt 13 hat 60 Proben (gezählt im Quelltext `abschnitt13.txt`): 30 aus der Kontenmatrix (6 Konten × 5 Befehle), 18 für den Athleten selbst, 4 für das Datum, 8 für die Blockansicht.
- Abschnitt 8 behält seine Zahl an Proben. Neu ist nur die Quelle „Beginn“ im Satz je Konto.
- Erwartet: 0 Fehlschläge. Gesamtzahl = alte Zahl + 60.

## Mutanten (`--mutante13 <datei>`, wirken nur in Abschnitt 13, zurückgerollt)

Die Zeitzonen-Vorhersage gilt für einen Lauf zwischen 00:00 und 10:00 UTC. In diesem Fenster weicht der Tag in UTC−12 vom Berliner Tag ab, der Tag in UTC+14 nicht (Berlin = UTC+1).

| Mutante | Änderung | rot (vorhergesagt) | welche |
|---|---|---|---|
| M1 | Leseregel `player_id = uid or player_id in lesbare_spieler()` | 3 | Trainer liest, Physio liest, Trainer sieht begonnen in der Blockansicht |
| M2 | Anlegeregel ohne `not e.is_warmup` | 1 | Warm-up melden |
| M3 | Anlegeregel nur `player_id = uid` | 8 | Athlet: fremde Übung als eigene, Warm-up; die 6 anderen Konten: „meldet die Übung des Athleten als eigene“ |
| M4 | Änderung, with check nur `player_id = uid` | 2 | an fremde Übung hängen, an eigene Warm-up-Zeile hängen |
| M5 | Änderung, using nur `player_id = uid` | 1 | Beginn umhängen, dessen Übung inzwischen Warm-up ist |
| M6 | Löschregel `… or can_manage_player(player_id)` | 2 | Athletiktrainer der Mannschaft löscht, Admin löscht |
| M7 | Auslöser behält den Wert des Geräts (`coalesce`) | 4 | 2 Zeitzonen, Update auf 2001, erneutes Melden von gestern |
| M8 | Auslöser mit `current_date` | 2 | UTC−12: Auslöser-Probe und Blockansicht-Probe |
| M9 | 0163 vergleicht mit `current_date` | 1 | Blockansicht in UTC−12 |
| M10 | 0163 `security definer` | 1 | Trainer sieht begonnen in der Blockansicht |
| M11 | 0163 ohne Datumsbedingung | 1 | Beginn von gestern zeigt nicht begonnen |
| M12 | 0163 `has_logs` schließt den Beginn ein | 1 | Begonnen zählt nicht als erfasst |
| M13 | `grant select` an anon und Regel für anon `using (true)` | 1 | anon liest |
| M14 | `grant truncate` an authenticated | 1 | TRUNCATE |
| M15 | `revoke all` von service_role | 1 | Dienstschlüssel liest |
| M16 | Anlegeregel `with check (false)` | 5 | eigene melden, zweites Mal (Upsert; Annahme: Postgres prüft die Anlegeregel auch auf dem Konfliktweg am vorgeschlagenen Satz), 2 Zeitzonen, erneutes Melden |
| M17 | Löschregel `using (false)` | 2 | eigenen löschen, eigenen an inzwischen Warm-up löschen |
| M18 | Änderung `with check (false)` | 4 | an andere eigene Übung hängen, zweites Mal (Upsert), Update auf 2001, erneutes Melden |
| M19 | Leseregel nur `player_id = uid` | 6 | Athletiktrainer liest, Admin liest, Blockansicht: begonnen, nicht erfasst, 2 Zeitzonen |
| M20 | Auslöser nur `before insert` | 2 | Update auf 2001, erneutes Melden von gestern |
| M21 | Kombination: Anlegeregel nur `player_id = uid`, Änderung `using (true)` und with check nur `player_id = uid` | 12 | M3 (8) + M4 (2) + umhängen trotz Warm-up (1) + über den Beginn eines anderen Athleten hinweg melden (1) |

Abschnitt 8, Quelle „Beginn“: Die Mutante M19 wird echt eingespielt und danach mit einem zweiten Lauf von 0162 zurückgesetzt. Vorhergesagt rot in Abschnitt 8: 2 (Athletiktrainer und Admin, „sieht nicht: Beginn“). In Abschnitt 13 rot wie M19: 6. Gesamt 8.

Was keine Probe sehen kann: Die using-Bedingung der Änderungsregel ist für jedes fremde Konto doppelt gedeckt, durch die Leseregel (WHERE) und durch with check. Nur der Fall „Übung inzwischen Warm-up“ trennt sie (M5).
