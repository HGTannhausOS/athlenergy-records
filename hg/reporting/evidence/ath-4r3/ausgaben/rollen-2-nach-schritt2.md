## Nach Schritt 2 (zweimal eingespielt), alter Code

- trainer-Mannschaft = GPS-Mannschaft: false
- GPS-Mannschaft tracker_enabled: true
- physio in staff_teams: T_tr/T_B/T_G: true/true/true
- Kennungen gefunden: 10 von 10

| Probe | anon | spA | spB | spG | trainer | at | physio | admin | at ohne GPS-Mannschaft |
|---|---|---|---|---|---|---|---|---|---|
| Spieltage sichtbar: Mannschaft trainer / andere | 0/0 | 1/0 | 0/1 | 0/0 | 1/0 | 1/1 | 1/1 | 1/1 | · |
| Absagen sichtbar: spA / spB | 0/0 | 1/0 | 0/1 | 0/0 | 2/0 | 2/1 | 2/1 | 2/1 | · |
| Absage fuer spA eintragen | FEHLER 42501 | ok 1 | FEHLER 42501 | FEHLER 42501 | FEHLER 42501 | FEHLER 42501 | FEHLER 42501 | FEHLER 42501 | · |
| Profil von spB (Freund von spA) sichtbar, mit injury_status | 0/0 | 0/0 | 1/1 | 0/0 | 0/0 | 1/1 | 1/1 | 1/1 | · |
| athlet_gps_tag(spG, Tag) – Schalter AUS | FEHLER 42501 | false werte=0 | false werte=0 | false werte=0 | false werte=0 | true werte=4 | true werte=4 | true werte=4 | · |
| Vergleich: load_entries von spG direkt lesbar (Zeilen) | 0 | 0 | 0 | 0 | 0 | 96 | 96 | 96 | · |
| Vergleich: monitoring_config direkt aendern (Mannschaft trainer / andere) | 0/0 | 0/0 | 0/0 | 0/0 | 0/0 | 1/1 | 1/1 | 1/1 | · |
| setze_tageswerte_einrichtung(Mannschaft trainer) | FEHLER 42501 | FEHLER P0001 | FEHLER P0001 | FEHLER P0001 | ok | ok | ok | ok | · |
| setze_tageswerte_einrichtung(andere Mannschaft) | FEHLER 42501 | FEHLER P0001 | FEHLER P0001 | FEHLER P0001 | FEHLER P0001 | ok | ok | ok | · |
| athlet_gps_tag(spG, Tag) – Schalter AN | · | false werte=0 | · | true werte=4 | false werte=0 | · | true werte=4 | · | false werte=0 |
| setze_tageswerte_einrichtung(GPS-Mannschaft) | · | · | · | · | · | · | · | · | FEHLER P0001 |

exit 0
