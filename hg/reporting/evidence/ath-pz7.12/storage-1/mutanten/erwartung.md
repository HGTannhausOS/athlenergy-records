# Mutanten zu 0175 – Erwartung, VOR der Messung festgelegt (30.12.2026)

Jede Mutante laeuft mit `--mutante-gruppen <datei>` in jeder Probe von Abschnitt 16
(zurueckgerollt; in G nur in Sitzung B). Erwartet ist, welche Proben rot werden.

| Mutante | Aenderung | muss rot werden | darf nicht rot werden |
|---|---|---|---|
| M1 ohne-rechte | `can_plan_team` weg | A2 schreibt T1; TR; PH; P1; A1 schreibt T2 | anon, Dienstschluessel (kein Ausfuehrrecht), A1 ohne Mannschaft |
| M2 ohne-sperre | `pg_advisory_xact_lock` weg | Sperre | alles andere |
| M3 sperre-spaet | Sperre erst nach dem Abgleich | Sperre | alles andere |
| M4 abgleich-ohne-mitglieder | Mitgliedervergleich weg | Konflikt „ohne P2“, „mit P4“ | alles andere |
| M5 abgleich-ohne-zeit-dauer | Vergleich nur id, name, weekday | Konflikt Uhrzeit, Dauer, Dauer leer | alles andere |
| M6 schreiben-schluckt | jede Schreibanweisung in eigenem Block mit `exception when others then null` | beide Abbruch-Proben (F) | alles andere |
| M7 ohne-gruppe-fremd | Pruefung gruppe_fremd weg | Ablehnung gruppe_fremd | alles andere |
| M8 kader-mit-inaktiven | `and p.active` weg | mindestens B1 (A1 verschiebt P2) und die Ablehnung „inaktiver P5 neu in G1“ oder deren Stand | – (viele Folgefehler erwartet) |
| M9 gm-write-wie-0158 | WITH CHECK wie 0158 | Katalog gm_write; gm_write P6, TR, P5, aendern P1->P6 | gm_write P4, Admin, Loeschen P7, Lesen |
| M10 ohne-anderer-tag | Pruefung gruppe_anderer_tag weg | Ablehnung gruppe_anderer_tag | alles andere |
| M11 ohne-spieler-fremd | Pruefung spieler_fremd weg | alle fuenf Ablehnungen spieler_fremd; Rueckgaengig mit P5 | alles andere |
