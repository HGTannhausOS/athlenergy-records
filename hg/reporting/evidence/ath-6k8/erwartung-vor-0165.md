# Erwartung vor 0165 (ath-6k8, storage Durchgang 1)

Geschrieben am 28.12.2026, **bevor** 0165 lokal eingespielt und bevor der neue
Abschnitt 10 von `angriffe.mjs` zum ersten Mal lief. Lokaler Stand dabei:
162 Migrationen bis 0164, Demodaten frisch, Commit 26970ec.

## 1. `scripts/sicherheit/angriffe.mjs`, Abschnitt 10 (neu)

85 Schreibproben, dazu die 4 unveraenderten Leseproben „Physio liest …“.

| Konto | Messwerte (3 Tab. × 3) | injury_events (3) | position, meta (2) | Summe |
|---|---|---|---|---|
| Physio | 9 Angriffe | 3 Angriffe | 2 Angriffe | 14 |
| Trainer (profiles.team_id) | 9 erlaubt | 3 Angriffe | 2 Angriffe | 14 |
| Trainer (staff_teams, andere Mannschaft) | 9 Angriffe | 3 Angriffe | 2 Angriffe | 14 |
| Athletiktrainer | 9 erlaubt | 3 Angriffe | 2 erlaubt | 14 |
| Athletiktrainer einer anderen Mannschaft | 9 Angriffe | 3 Angriffe | 2 Angriffe | 14 |
| Admin | 9 erlaubt | 3 Angriffe | 2 Angriffe | 14 |
| Athletiktrainer → Groesse eines Betreuers | – | – | 1 Angriff | 1 |

Summe 85 = 6 × 14 + 1; davon erlaubt 9 + 9 + 2 + 9 = 29, Angriffe 56.

### Vorhersage am Stand 0161 (vor 0165): 28 rot

| Konto | rot | warum |
|---|---|---|
| Physio | 0 | 0161 nimmt ihn schon heraus |
| Trainer (profiles.team_id) | 5 | injury_events 3 (can_enter_player), position + meta 2 |
| Trainer (staff_teams) | 14 | can_coach_player ueber coaches_team, alles offen |
| Athletiktrainer | 3 | injury_events |
| Athletiktrainer anderer Mannschaft | 0 | ohne Zuordnung ist can_coach_player falsch (lokal hat er keine team_id) |
| Admin | 5 | injury_events 3, position + meta 2 |
| Betreuer-Groesse | 1 | can_coach_player fragt die Rolle des Ziels nicht |

5 + 14 + 3 + 5 + 1 = 28. Die 29 erlaubten gruen. Exit 1.

### Vorhersage nach 0165: 0 rot, Exit 0.

## 2. Mutanten (live nach 0165, je danach die richtige Fassung zurueck)

| Mutante | Aenderung | rot erwartet | welche Proben |
|---|---|---|---|
| M1 | can_enter_player mit dem Rumpf aus 0161 | 9 | Trainer (staff_teams): 3 Tabellen × 3 |
| M2 | Trainer-Zweig ohne Mannschaftsvergleich (`me.role::text = 'trainer'`) | 9 | Trainer (staff_teams): 3 × 3 |
| M3 | can_edit_player_meta: `(is_athletic_trainer() or is_strict_admin())` | 2 | Admin: position, meta |
| M4 | can_edit_player_meta ohne `can_manage_player(p)` | 2 | Athletiktrainer anderer Mannschaft: position, meta |
| M5 | Athletiktrainer-Zweig von can_enter_player ohne coaches_team | 9 | Athletiktrainer anderer Mannschaft: 3 × 3 |
| M6 | can_edit_player_meta ohne Pruefung der Zielrolle | 1 | Betreuer-Groesse |
| M7 | injury_events_insert/_update/_delete wie 0161 zurueck | 9 | Trainer (team_id) 3, Athletiktrainer 3, Admin 3 |

M2 ist in Abschnitt 10 von M1 nicht zu unterscheiden (beide 9, dieselben
Proben); M2 zeigt, dass die Probe den Mannschaftsvergleich selbst traegt.

## 3. `scripts/sicherheit/messwerte-rechte.mjs --vergleichen`

Regel und Werkzeug: `erwartung-0165.mjs` (dieser Ordner). Aus
`messwerte-vor-0165.json` errechnet: `messwerte-erwartung-0165.json`.

- (a) injury_events, jede Rolle ausser anon, jeder Schreibweg: anlegen und
  upsert → `fehler 42501`, aendern, aendern_returning, loeschen, verschieben →
  `n=0`.
- (b) trainer_staff auf daily_loads, cmj_tests, submax_hr_tests: dieselbe
  Abbildung.
- Nichts sonst, kein Lesen; bestand und gesamt gleich; Regeln 106 → 103
  (genau die drei von injury_events fehlen).

Errechnet: **297 Schluessel aendern sich** (von 38182), 1072 betroffene
Schluessel hatten den Wert schon. `--vergleichen` gegen die Aufnahme vorher:
Exit 1 erwartet; `erwartung-0165.mjs --pruefe` gegen die Aufnahme nachher:
0 Abweichungen, Exit 0.

Selbsttest des Pruefers (vor dem Einspielen gelaufen):
- Erwartung gegen sich selbst: 0 Abweichungen, Exit 0.
- Aufnahme vorher gegen Erwartung: 301 Abweichungen (297 Schluessel, 3 Regeln
  unerwartet, 1 Regelzahl), Exit 1.
- Ein verfaelschter Schluessel (`trainer_mit|daily_loads|anlegen|ziel1`):
  1 Abweichung, Exit 1.
