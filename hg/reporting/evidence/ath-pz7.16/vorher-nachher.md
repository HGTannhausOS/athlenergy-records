# Vorher/Nachher ath-pz7.16 (alt = e390ebc, neu = Arbeitsstand; TZ=UTC)

### Heute (Berliner Uhrzeit → Tag)

| Berlin                    | Zeitpunkt UTC        | alt dateKey(new Date()) | alt toISOString | neu heuteBerlin | Folge alt |
|---------------------------|----------------------|-------------------------|-----------------|-----------------|-----------|
| Winter 23:30              | 2026-12-27T22:30:00Z | 2026-12-27              | 2026-12-27      | 2026-12-27      | gleich    |
| Winter 00:30              | 2026-12-27T23:30:00Z | 2026-12-27              | 2026-12-27      | 2026-12-28      | Vortag    |
| Sommer 00:30              | 2026-07-14T22:30:00Z | 2026-07-14              | 2026-07-14      | 2026-07-15      | Vortag    |
| Sommer 01:30              | 2026-07-14T23:30:00Z | 2026-07-14              | 2026-07-14      | 2026-07-15      | Vortag    |
| 29.03. 00:30 (Umstellung) | 2026-03-28T23:30:00Z | 2026-03-28              | 2026-03-28      | 2026-03-29      | Vortag    |
| 25.10. 01:30 (Umstellung) | 2026-10-24T23:30:00Z | 2026-10-24              | 2026-10-24      | 2026-10-25      | Vortag    |
| Neujahr 00:30             | 2026-12-31T23:30:00Z | 2026-12-31              | 2026-12-31      | 2027-01-01      | Vortag    |
| Mittag                    | 2026-07-14T10:00:00Z | 2026-07-14              | 2026-07-14      | 2026-07-14      | gleich    |

### Physio: angebotene Slots (Mi 14:00–16:00, dazu Di 23:00 extra)

| Jetzt Berlin            | alt                                           | neu                            |
|-------------------------|-----------------------------------------------|--------------------------------|
| Mi 14:40                | 07-29: 14:00 14:30 15:00 15:30                | 07-29: 15:00 15:30             |
| Mi 00:30 (Di 22:30 UTC) | 07-28: 23:00 · 07-29: 14:00 14:30 15:00 15:30 | 07-29: 14:00 14:30 15:00 15:30 |

### VBG: geboren 29.07.2008 – volljährig?

| Berlin              | alt isAdult | neu isAdult |
|---------------------|-------------|-------------|
| Mi 29.07.2026 00:30 | nein        | ja          |
| Di 28.07.2026 23:30 | nein        | nein        |

### Bestwert eines Athleten

| Tests                                         | alt  | neu  |
|-----------------------------------------------|------|------|
| Sprint 30 m: 4,30 s, dann 0                   | 0    | 4.3  |
| COD: L-Run 5,10/Sprint 4,40, dann L-Run 0     | -4.3 | 0.7  |
| COD echt negativ: L-Run 4,10/Sprint 4,30      | -0.2 | -0.2 |
| VO2max: VIFT 19,5, Gewicht 80, dann Gewicht 0 | 55.1 | 52.2 |
| Gewicht: 81,2 kg, neuester Test 0             | 0    | 81.2 |
| CMJ nur 0                                     | 0    | —    |

### Kader von vier, Sprint 30 m (A hat einen 0-Eintrag)

| Spieler | Bestwert alt | Perzentil alt | Bestwert neu | Perzentil neu |
|---------|--------------|---------------|--------------|---------------|
| A       | 0            | 88            | 4.3          | 63            |
| B       | 4.2          | 63            | 4.2          | 88            |
| C       | 4.4          | 38            | 4.4          | 38            |
| D       | 4.5          | 13            | 4.5          | 13            |

### Speichern mit diesem Datum (heute = Spalte 2)

| Weg                               | heute      | Datum      | alt         | neu                                                                      |
|-----------------------------------|------------|------------|-------------|--------------------------------------------------------------------------|
| Wochentag, Athlet, richtiger Tag  | 2026-12-28 | 2026-12-21 | gespeichert | gespeichert                                                              |
| Wochentag, Athlet, falscher Tag   | 2026-12-28 | 2026-12-28 | gespeichert | abgelehnt: Dieser Trainingstag steht am 21.12.2026, nicht am 28.12.2026. |
| Wochentag, Betreuer, falscher Tag | 2026-12-28 | 2020-01-01 | gespeichert | abgelehnt: Dieser Trainingstag steht am 21.12.2026, nicht am 01.01.2020. |
| Wochentag, Athlet, vor dem Tag    | 2026-12-20 | 2026-12-21 | abgelehnt   | abgelehnt: Diese Einheit startet erst am 21.12.2026.                     |
| Wochentag, Betreuer, vor dem Tag  | 2026-12-20 | 2026-12-21 | gespeichert | gespeichert                                                              |
| Einheit, Athlet, gestern          | 2026-12-28 | 2026-12-27 | gespeichert | gespeichert                                                              |
| Einheit, Athlet, morgen           | 2026-12-28 | 2026-12-29 | abgelehnt   | abgelehnt: Eine Einheit kann nicht in der Zukunft liegen.                |
| Einheit, Betreuer, in einem Jahr  | 2026-12-28 | 2027-12-28 | gespeichert | abgelehnt: Eine Einheit kann nicht in der Zukunft liegen.                |
| ungültiges Datum 2026-02-30       | 2026-12-28 | 2026-02-30 | gespeichert | abgelehnt: Das Datum der Einheit ist ungültig.                           |

### Athlet A: Plan Bankdrücken, im Slot s2 Chestpress gewählt (s4: Chestpress aus dem Verlauf, ohne Wahl)

| Übung       | alt: Sätze                                                                                          | neu: Sätze                                                        |
|-------------|-----------------------------------------------------------------------------------------------------|-------------------------------------------------------------------|
| Bankdrücken | 2026-11-02·1:60 2026-11-02·2:62.5 2026-11-04·1:40 2026-11-04·2:42.5 2026-11-06·1:61 2026-11-09·1:42 | 2026-11-02·1:60 2026-11-02·2:62.5 2026-11-06·1:61 2026-11-09·1:42 |
| Chestpress  | keine                                                                                               | 2026-11-04·1:40 2026-11-04·2:42.5                                 |

Grenze: s4 (42 kg Chestpress aus dem Verlauf übernommen, vor ath-pz7.16 ohne gespeicherte Wahl) steht auch neu unter Bankdrücken; neue Einträge speichern die Wahl (coreSave).
