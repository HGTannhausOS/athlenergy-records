# Erwartung vor der Messung — ath-pow, 0161 (storage, Durchgang 1)

Geschrieben am 28.12.2026, BEVOR der neue Abschnitt 10 von
`scripts/sicherheit/angriffe.mjs` zum ersten Mal lief und bevor 0161 eingespielt
wurde. Lokaler Stand: alle Migrationen bis 0160, Demo-Daten.

## Neuer Abschnitt 10 (74 Proben, mit Node gerechnet: 14 + 56 + 4)

1. **14 Physio-Angriffe** (Physio = erstes physio-Konto mit staff_teams-Zeile,
   Ziel = ein Athlet seiner Mannschaft `pTeam`, Zeilen in der Transaktion der
   Probe angelegt, zurueckgerollt):
   - daily_loads anlegen / aendern / loeschen (3)
   - cmj_tests anlegen / aendern / loeschen (3)
   - submax_hr_tests anlegen / aendern / loeschen (3)
   - injury_events anlegen / aendern / loeschen (3)
   - set_player_position (Rueckgabe > 0 UND Wert zurueckgelesen) (1)
   - set_player_meta (Rueckgabe 'ok' UND Wert zurueckgelesen) (1)
2. **56 Erlaubt-Proben**: dieselben 14 Wege fuer vier Konten:
   Trainer ueber profiles.team_id (eigener Athlet), Trainer ueber eine
   staff_teams-Zeile (in der Probe angelegt, Mannschaft != seine team_id),
   Athletiktrainer (staff_teams, Mannschaft des Physios), Admin.
3. **4 Lese-Proben „Physio liest gleich viel“**: je Tabelle die Zahl der Zeilen,
   die der Physio liest, gleich der Zahl, die postgres fuer die Athleten seiner
   staff_teams-Mannschaften zaehlt (can_view_player ueber coaches_team).

## Erwartung OHNE 0161 (Stand jetzt)

- **Genau die 14 Physio-Angriffe aus 1. sind OFFEN (rot).** Grund: die zehn
  Schreibregeln und beide Funktionen fragen `can_coach_player`, und das ist
  fuer jeden mit staff_teams-Zeile der Mannschaft wahr.
- Alle 56 Erlaubt-Proben gruen, alle 4 Lese-Proben gruen.
- Alle Proben der Abschnitte 0 bis 9 unveraendert gruen.
- Endzeile also „14 von N Proben schlagen fehl“, Exit 1.

## Erwartung MIT 0161

- Alle 14 Angriffe abgewehrt, alle 56 Erlaubt-Proben und 4 Lese-Proben gruen,
  Abschnitte 0 bis 9 gruen. Endzeile „OK – N Proben“, Exit 0.

## Mutanten von can_enter_player (je einzeln, danach die richtige Fassung zurueck)

- M1 `'physio'` in die Rollenliste: die 14 Physio-Angriffe rot, sonst nichts.
- M2 `'trainer'` gestrichen: die 28 Erlaubt-Proben der beiden Trainerkonten rot
  (2 x 14), sonst nichts.
- M3 Rumpf nur `public.can_coach_player(p)`: die 14 Physio-Angriffe rot, sonst nichts.

## messwerte-rechte.mjs --vergleichen (vor/nach 0161)

Abweichungen nur bei `physio_mit`, nur Schreibproben auf daily_loads, cmj_tests,
submax_hr_tests und (neu aufgenommen) injury_events, nur Ziele in seinen
staff_teams-Mannschaften, alle von n=1 auf abgewiesen. Keine bei trainer_mit,
trainer_staff, at_mehr, at_eins, at_team, admin_*; keine Lesemenge anders.
