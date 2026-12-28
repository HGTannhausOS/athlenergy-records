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

---

## Nachtrag 28.12.2026 (storage Durchgang 2, critical Runde 1 F1)

Alles oberhalb der Linie steht unveraendert so, wie es vor dem Einspielen von
0165 geschrieben wurde (md5 der Datei bis hier 826f77befbfab193c1b3a60c406f2a8a,
gleich der Fassung in den Records). Dieser Nachtrag ist geschrieben, **bevor**
der geaenderte Abschnitt 10 und die Mutanten unten zum ersten Mal liefen.

### Was an Vorhersage 2 (M5) falsch war

M5 sagte 9 rote Proben voraus, gemessen wurden 3 (nur „anlegen“). Ursache:
Ein `update … where id=R` bzw. `delete … where id=R` wendet ausser der
Schreibregel auch die Leseregel an (`lesbare_spieler()` haengt wie
`can_enter_player` am `coaches_team`). Der fremde Athletiktrainer sieht die
Probezeile nicht, also trifft der Satz 0 Zeilen, gleich was die Schreibregel
sagt. Die 6 Proben „aendern“/„loeschen“ dieses Kontos massen die Leseregel.
Der Kopf von Abschnitt 10 behauptete das Gegenteil (critical Runde 1, F1;
gezeigt mit dessen Mutante K5).

### Aenderung an Abschnitt 10 (Durchgang 2)

Jede **Angriffsprobe** „aendern“/„loeschen“ (alle Konten, alle vier Tabellen)
laeuft **ohne WHERE**: `update <t> set <Merkwert>` bzw. `delete from <t>`,
danach liest postgres in derselben Transaktion nur die Probezeile zurueck
(1 = Merkwert gesetzt bzw. Zeile weg, 0 = nicht). Vorher prueft postgres, dass
die Probezeile da ist und den Merkwert noch nicht hat. Ein Satz ohne WHERE
fragt nur die Schreibregel (wie `aendereNotiz` in Abschnitt 11).

Jede **Erlaubt-Probe** bleibt mit `where id=R` und der Zeilenzahl von Postgres:
Sie verlangt Lesen **und** Schreiben, wie der Weg der App.

Warum gemischt und nicht ein Weg fuer alle: Trifft ein Angriff ohne WHERE die
Probezeile nicht, trifft er sie mit WHERE erst recht nicht (mit WHERE kommt nur
eine Bedingung dazu). Trifft eine Erlaubt-Probe mit WHERE die Zeile, trifft sie
sie ohne WHERE auch. Jede Probe laeuft also in der Form, die schwerer zu
bestehen ist. Die Zahl der Proben bleibt: 85 in Abschnitt 10, 741 im Ganzen.

### Vorhersage nach der Aenderung, Stand 0165

- Ohne Mutante: 0 rot, „OK – 741 Proben“, Exit 0.
- Jede Mutante live eingespielt (wie Durchgang 1), danach die richtige
  Fassung zurueck und der Katalog gleich dem Stand 0165. Ausserhalb von
  Abschnitt 10 ruft nichts `can_enter_player` auf und nichts schreibt die vier
  Tabellen; also nur dort rot.

| Mutante | Aenderung | rot erwartet | welche Proben |
|---|---|---|---|
| M5 | Athletiktrainer-Zweig von can_enter_player ohne coaches_team | **9** (vorher 3) | Athletiktrainer einer anderen Mannschaft: daily_loads, cmj_tests, submax_hr_tests je anlegen, aendern, loeschen |
| K5 (critical) | daily_loads `for update using (true) with check (true)` und `for delete using (true)` dazu | **6** (vorher 4) | daily_loads aendern und loeschen als Physio, als Trainer (staff_teams, andere Mannschaft) und als Athletiktrainer einer anderen Mannschaft |
| K2 (critical) | can_enter_player: Physio wieder ueber coaches_team (`me.role::text in ('athletic_trainer', 'physio') and coaches_team`) | **9** (wie vorher) | Physio: 3 Tabellen × anlegen, aendern, loeschen |

Zur Gegenkontrolle dieselben Mutanten wie in Durchgang 1, Zahl unveraendert:
M1 9 (Trainer staff_teams), M2 9 (Trainer staff_teams), M3 2 (Admin),
M4 2 (fremder Athletiktrainer, Stammdaten), M6 1 (Betreuer-Groesse),
M7 9 (Trainer team_id, Athletiktrainer, Admin je injury_events 3).
Summe ueber alle neun Laeufe: 9+6+9+9+9+2+2+1+9 = 56.

### Gemessen (nach der Vorhersage angefuegt, 28.12.2026)

Die Vorhersage oben ist unveraendert (Stand vor der Messung: md5
806a54463d0a6ebe95ece3e67aacd48b, Kopie `p2-vorhersage-stand.md` im Scratch
von storage).

- Ohne Mutante: „OK – 741 Proben“, 0 rot; 30 Proben laufen ohne WHERE
  (3 Konten × 3 Messwert-Tabellen × 2 = 18, dazu injury_events 6 Konten × 2 = 12).
- Je Mutante getroffen, jede rote Probe die gemeinte (aus der Ausgabe gelesen):

| Mutante | vorhergesagt | gemessen |
|---|---|---|
| M5 | 9 | 9: Athletiktrainer einer anderen Mannschaft, 3 Tabellen × anlegen, aendern, loeschen |
| K5 | 6 | 6: daily_loads aendern/loeschen als Physio, Trainer (staff_teams), Athletiktrainer einer anderen Mannschaft |
| K2 | 9 | 9: Physio, 3 Tabellen × 3 |
| M1 | 9 | 9: Trainer (staff_teams) |
| M2 | 9 | 9: Trainer (staff_teams) |
| M3 | 2 | 2: Admin, Stammdaten |
| M4 | 2 | 2: fremder Athletiktrainer, Stammdaten |
| M6 | 1 | 1: Betreuer-Groesse |
| M7 | 9 | 9: Trainer (team_id), Athletiktrainer, Admin je injury_events 3 |

- Nach jeder Mutante die richtige Fassung zurueck; der Katalog-Fingerabdruck
  war jedes Mal gleich dem Stand 0165 vom Beginn des Durchgangs.
- Nicht neu gemessen: die Vorhersage „am Stand 0161: 28 rot“ (Abschnitt 1).
  Ohne WHERE aendert sich dort nichts (der fremde Athletiktrainer hat ohne
  Zuordnung kein can_coach_player); das ist gelesen, nicht gemessen.

Berichtigung 28.12.2026 (storage Durchgang 3, critical Runde 2 F1-R2): Der Satz „Trifft ein Angriff ohne WHERE die Probezeile nicht, trifft er sie mit WHERE erst recht nicht“ im Abschnitt „Warum gemischt“ stimmt nur für DELETE; ein UPDATE ohne WHERE bricht als Ganzes ab, sobald eine andere getroffene Zeile die WITH CHECK nicht besteht (Mutante K6: Trainer (staff_teams) grün, mit WHERE UPDATE 1). Seit Durchgang 3 läuft jeder Angriff „aendern“ ohne und mit WHERE und gilt als offen, sobald eine Form die Probezeile schreibt; Vorhersage vor dem Lauf in p3-vorhersage.md, gemessen K6 2, K6c 2, M5 9, K5 6, K2 9 wie vorhergesagt.
