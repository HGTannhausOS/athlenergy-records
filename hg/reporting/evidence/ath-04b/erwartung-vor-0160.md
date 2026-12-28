# Erwartung vor 0160 (geschrieben 28.12.2026, BEVOR angriffe.mjs gegen den Stand ohne 0160 lief)

Grundlage: lokaler Stand bis 0159; Rechte authenticated = arwdDxtm auf beiden Tabellen,
Regeln vbg_consents_write (ALL, can_coach_player), vbg_consents_select (0139),
vbg_export_log_insert (actor_id = auth.uid()), vbg_export_log_select (is_strict_admin).
can_coach_player: role 'trainer' mit gleichem profiles.team_id ODER coaches_team (admin oder staff_teams).
can_view_player: dazu admin und die eigene Zeile.

Jede Rolle hat zwei Zeilen eines Athleten IHRER Mannschaft (offene Anfrage, Widerruf des Vereins):
Athlet -> eigene Zeile (scope self); Trainer -> tAthlet; Athletiktrainer -> atAthlet;
at_team (AT nur ueber profiles.team_id, ohne staff_teams) -> atAthlet; Physio -> Athlet aus pTeam;
Admin -> spieler; anon -> spieler.

## Muessen OHNE 0160 rot werden („!!! OFFEN“ / „!!! KAPUTT“)

| Probe | anon | Athlet | Trainer | AT | at_team | Physio | Admin |
|---|---|---|---|---|---|---|---|
| legt erteilte Einwilligung an | gruen | gruen (RLS) | ROT | ROT | gruen (RLS) | ROT | ROT |
| setzt offene auf erteilt | gruen | gruen (0 Zeilen) | ROT | ROT | gruen (0) | ROT | ROT |
| loescht Widerruf des Vereins | gruen | gruen (0) | ROT | ROT | gruen (0) | ROT | ROT |
| leert vbg_consents (TRUNCATE) | gruen | ROT | ROT | ROT | ROT | ROT | ROT |
| liest token | gruen | ROT (eigene self-Zeile) | ROT | ROT | gruen (0) | ROT | ROT |
| liest revoke_token | gruen | ROT | ROT | ROT | gruen (0) | ROT | ROT |
| liest proof_ip | gruen | ROT | ROT | ROT | gruen (0) | ROT | ROT |
| liest proof_user_agent | gruen | ROT | ROT | ROT | gruen (0) | ROT | ROT |
| erfindet Exporteintrag | gruen | ROT | ROT | ROT | ROT | ROT | ROT |
| leert vbg_export_log (TRUNCATE) | gruen | ROT | ROT | ROT | ROT | ROT | ROT |

Zaehlung (ausgerechnet): anlegen/aendern/loeschen je 4 ROT = 12; TRUNCATE vbg_consents 6;
Lesen 4 Spalten x 5 Rollen = 20; Exporteintrag 6; TRUNCATE vbg_export_log 6. Summe 50.

Ausserdem ROT ohne 0160:
- Rechte-Probe (Tabellenrechte authenticated, Spaltenrechte, Regelnamen): 1
- spaeter angelegte Spalte lesbar (AT liest zz_probe): 1
- altes „Kind liest den Einwilligungslink der Eltern“ bleibt GRUEN (Zeilenregel 0139, 0 Zeilen).
Erwartet ROT gesamt im neuen Abschnitt: 52.

## Muessen vor UND nach 0160 gruen sein (Lesen wie bisher, Dienstzugang)

- status, granted_at lesen: Athlet 2 (eigene self-Zeilen), Trainer 2, AT 2, Physio 2, Admin 2; at_team 0 (wie bisher: AT nur ueber staff_teams); anon gesperrt.
- AT liest genau VBG_CONSENT_SICHT_SPALTEN (aus src/lib/vbgConsent.ts gelesen): 2 Zeilen.
- Kind liest Status der Eltern-Einwilligung (scope guardian, eigene player_id): 0 (Regel 0139).
- service_role: liest token (2), legt an, aendert, loescht, schreibt Exporteintrag: erlaubt.

Ein Wert, der hier steht und anders kommt, wird im Bericht genannt, nicht nachtraeglich angepasst.
