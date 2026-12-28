# Mutanten 0169, Vorhersage (geschrieben vor dem ersten Lauf)

Lauf: `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs --mutante-frist <datei>`;
die Mutante laeuft vor jeder Probe von Abschnitt 0c in derselben Transaktion und wird mit ihr zurueckgerollt.

| Mutante | rot erwartet (mindestens) | gruen bleibt erwartet |
|---|---|---|
| m1 `<=` statt `<` | Regel + Zeile: eigenes Datum heute, Mannschaft heute, Verein heute; Regel: Winter 23:30, Silvester 23:59 | gestern-Faelle |
| m2 UTC statt Berlin | Regel: die 8 Mitternachtsfaelle mit trenntVonUtc | alle 28 Faelle am Stichtag 11:00 UTC; Zeilen (Lauf vor 23:00 UTC) |
| m3 erstes statt jedes Datum (coalesce) | Regel + Zeile: eigenes Datum morgen, Mannschaft gestern; Mannschaft morgen, Verein gestern | eigenes Datum gestern |
| m4 Klammer um die Rolle fehlt | Regel + Zeile: Trainer in abgelaufener Mannschaft, Trainer in abgelaufenem Verein | Admin/Trainer/AT/Physio mit eigenem Datum gestern |
| m5 join statt left join (zugang_pruefen) | Zeile: ohne Mannschaft, eigenes Datum gestern | ganze Regel (A) |
| m6 Verein aus profiles.club_id (zugang_pruefen) | Zeile: Verein gestern; Mannschaft morgen, Verein gestern; ohne Mannschaft, Verein nur ueber profiles.club_id gestern; Verein der Mannschaft morgen, profiles.club_id gestern | ganze Regel (A) |
| m7 Rolle weg | Regel + Zeile: Trainer in abgelaufener Mannschaft/Verein, Admin, Trainer, Athletiktrainer, Physio mit eigenem Datum gestern | Athletenfaelle |
| m8 Verein weg | Regel + Zeile: Verein gestern; Mannschaft morgen, Verein gestern | Mitternacht (nur eigenes Datum) |
| m9 current_date statt now() (zugang_pruefen) | Rumpf: Zeitpunkt ist now(); kein Tag der Sitzung | Regel |
| m10 grant an authenticated | Rechte: genau Eigentuemer und Superuser; authenticated fuehrt nicht aus | alles andere |
| m11 security definer | Rechte: nicht security definer | alles andere |
