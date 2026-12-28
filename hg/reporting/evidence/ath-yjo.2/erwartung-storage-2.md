# Vorhersage vor der Messung — storage 2, ath-yjo.2

Geschrieben, bevor die geaenderte `scripts/sicherheit/angriffe.mjs` je lief.

Aenderung (F1, F2):
- Jede Probe „… Akte injury_notes aendern“ (Physio, Athletiktrainer, Trainer/Athlet mit Zuordnung, Admin, die drei Grenzproben) aendert ohne WHERE auf den Merkwert read_at = '2001-01-01 00:00:00+00' und liest als postgres die Probezeile id164(0,3) zurueck. 1 = geschrieben, 0 = gesperrt.
- Neue Zeile in `schreiber`: „Athlet ohne Zuordnung (eigene Akte)“, pA auf die eigene Akte, ohne pain_reports (anlegen, aendern) und rehab_plan_checks (alle drei Wege). 11 Tabellen: 10 x 3 Wege + injury_notes 1 = 31 neue Proben.
- Gesamt: 695 + 31 = 726 Proben.

Vorhersage, je ein Lauf:

| Lauf | rot vorhergesagt | welche |
|---|---|---|
| Stand 0164, ohne Mutante | 0 von 726 | — |
| M6 (nur Rolle) | 39 | die 36 von Durchgang 1 + 3 „…: Akte injury_notes aendern“ der Grenze (Physio anderer Mannschaft, AT anderer Mannschaft, AT nur ueber profiles.team_id) |
| K2 (Rolle, irgendeine staff_teams-Zeile) | 26 | 13 „Physio einer anderen Mannschaft“, 13 „Athletiktrainer einer anderen Mannschaft“ (je 12 wie bisher + injury_notes); „AT nur ueber profiles.team_id“ gruen (keine Zeile mehr) |
| K3 (Subjektzweig ohne Zuordnung) | 31 | alle 31 „Athlet ohne Zuordnung (eigene Akte)“ |
| M1 (trainer in der Liste) | 45 | wie Durchgang 1 |
| M2 (ohne physio) | 36 | wie Durchgang 1 |
| M3 (ohne athletic_trainer) | 36 | wie Durchgang 1 |
| M4 (ohne admin) | 13 | wie Durchgang 1 |
| M5 (Rumpf 0078 = Stand nach dem Rueckweg) | 90 | wie Durchgang 1; die neue Zeile bleibt gruen (pA ohne Zuordnung, coaches_team falsch) |
| K1 (or p = auth.uid()) | 49 | 18 Leseproben wie bei critical + 31 „Athlet ohne Zuordnung (eigene Akte)“ |
| K4 (Sperrliste role <> trainer) | 45 | wie bei critical; neue Zeile gruen (coaches_team falsch) |
