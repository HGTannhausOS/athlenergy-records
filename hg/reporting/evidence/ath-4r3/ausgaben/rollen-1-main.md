## Stand main (13555e0), vor Schritt 2

- trainer-Mannschaft = GPS-Mannschaft: false
- GPS-Mannschaft tracker_enabled: true
- physio in staff_teams: T_tr/T_B/T_G: true/true/true
- Kennungen gefunden: 10 von 10

| Probe | anon | spA | spB | spG | trainer | at | physio | admin | at ohne GPS-Mannschaft |
|---|---|---|---|---|---|---|---|---|---|
| Spieltage sichtbar: Mannschaft trainer / andere | 0/0 | 0/0 | 0/0 | 0/0 | 1/0 | 1/1 | 1/1 | 1/1 | · |
| Absagen sichtbar: spA / spB | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | · |
| Absage fuer spA eintragen | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | FEHLER 42P01 | · |
| Profil von spB (Freund von spA) sichtbar, mit injury_status | 0/0 | 1/1 | 1/1 | 0/0 | 0/0 | 1/1 | 1/1 | 1/1 | · |
| athlet_gps_tag(spG, Tag) – Schalter AUS | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | · |
| setze_tageswerte_einrichtung(Mannschaft trainer) | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | · |
| setze_tageswerte_einrichtung(andere Mannschaft) | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | FEHLER 42883 | · |
| athlet_gps_tag(spG, Tag) – Schalter AN | · | FEHLER 42883 | · | FEHLER 42883 | FEHLER 42883 | · | FEHLER 42883 | · | FEHLER 42883 |
| setze_tageswerte_einrichtung(GPS-Mannschaft) | · | · | · | · | · | · | · | · | FEHLER 42883 |

exit 0
