# Gesundheitsdaten – die Deklaration

Welche Tabellen und Spalten Gesundheitsdaten im Sinne von Art. 9 DSGVO
tragen. **Eine Deklaration, keine Ableitung:** Keine Spalte der Datenbank
sagt von sich, dass sie Gesundheitsdaten enthält. Diese Liste ist die eine
Stelle, an der das festgelegt wird (Satz 1). `scripts/datenschutz/pruefe.mjs`
liest die Tabellen unten und prüft sie gegen die laufende Datenbank; eine
Tabelle, die nach Gesundheit klingt und hier fehlt, meldet sie.

Übernommen aus physync (`probes/art9_surface.md`): Dort waren laut physync 59 Spalten
deklariert und 129 weitere nie beurteilt (zitiert nach physync, hier nicht nachgeprüft). Eine neue Gesundheitsspalte ist
für jede Kontrolle unsichtbar, die nur Tabellen zählt.

Stand 08.11.2026, Einordnung durch mich – **die rechtliche Bewertung ist
Frage 02 an die Beratung** (`README.md`).

**Besitzer** sagt, wie eine Zeile einer Person zugeordnet wird: direkt
(`player_id`) oder über eine andere Tabelle (`injury_id→injuries`).

## Art. 9 – Gesundheitsdaten

| Tabelle | Besitzer | Zweck | Spalten mit Gesundheitsbezug |
|---|---|---|---|
| wellness_entries | player_id | Befinden täglich, Trainingssteuerung | sleep, fatigue, soreness, stress, mood, total, note |
| hrv_entries | player_id | Erholung (HRV), Trainingssteuerung | rmssd, hr_rest, note |
| injuries | player_id | Verletzungsakte | body_code, side, diagnosis, severity, mechanism, tissue, injury_type, body_region, recidive, status, expected_return, return_date, absence_reason |
| injury_events | player_id | Verlauf Einsatzfähigkeit | status, kind, note |
| injury_history | player_id | Vorgeschichte | body_code, side, kind, days_out, had_surgery, note |
| injury_notes | injury_id→injuries | Notizen zur Akte | text |
| injury_phases | injury_id→injuries | Reha-Phasen | phase |
| injury_todos | injury_id→injuries | Aufgaben zur Akte | text |
| pain_reports | player_id | Schmerzberichte | pain, note |
| anamnesis_records | player_id | Anamnese | answers |
| physio_sessions | injury_id→injuries | Behandlungen | treatment, pain, note |
| physio_recommendations | player_id | Empfehlungen Physio | text |
| physio_appointments | player_id | Termine beim Physio | reason, cancel_note |
| rehab_goals | injury_id→injuries | Reha-Ziele | title, note |
| rehab_plan_items | injury_id→injuries | Reha-Plan | exercise, dosage, note |
| rehab_plan_checks | player_id | Reha-Plan erledigt | check_date |
| rehab_test_results | injury_id→injuries | Reha-Tests | value, value_left, value_right, note |
| cycle_checkins | player_id | Zyklus täglich | menstruation, bleeding_intensity, note |
| cycle_checkin_symptoms | checkin_id→cycle_checkins | Zyklus-Symptome | symptom_key, intensity, duration |
| cycle_bleeding_items | checkin_id→cycle_checkins | Blutungsmenge | product, size, saturation, count |
| cycle_custom_symptoms | player_id | eigene Symptome | label |
| cycle_settings | player_id | Verhütung | contraceptive_use, contraceptive_type |

## Gesundheitsspalten in anderen Tabellen

Die Lücke, die physync zuerst übersehen hat: eine Gesundheitsangabe in einer
Tabelle, die selbst keine Gesundheitstabelle ist.

| Tabelle.Spalte | Was | Wer liest die Tabelle |
|---|---|---|
| profiles.injury_status | fit / eingeschränkt / verletzt | jeder, der das Profil sieht (`profiles_select`): die Person, strenger Admin, Trainer der eigenen Mannschaft, Betreuer der Mannschaft. Bis 0148 auch bestätigte Freunde, vereinsübergreifend (B-85) |
| profiles.height_cm | Körpergröße | dito – Einordnung offen |
| profiles.weight_kg | Körpergewicht | dito – Einordnung offen |

## Personenbezogen, Einordnung offen

Leistungs- und Belastungsdaten. Nach meiner Einschätzung keine
Gesundheitsdaten, aber nicht ausgeschlossen (Herzfrequenz, Gewicht).
Entscheidung: Frage 02. Die Prüfabfrage behandelt sie wie personenbezogene
Daten (Mannschaftsgrenze, kein Lesen ohne Anmeldung).

| Tabelle | Besitzer | Zweck | Spalten |
|---|---|---|---|
| diagnostics | player_id | Leistungsdiagnostik | weight, height, hr_max, sprint_*, cmj, vift, lrun, cod_505_*, pro_agility_*, t_test, illinois (0150) |
| cmj_tests | player_id | Sprungtests | jump_height_*, rsi_mod |
| submax_hr_tests | player_id | Herzfrequenz-Test | hrex_bpm, hrr_60s |
| training_sessions | player_id | eigene Einheiten | duration_min, session_rpe |
| daily_loads | player_id | Tageslast | duration_min, rpe |
| load_entries | player_id | GPS-/Trackerwerte je Tag (Betreuer tragen ein) | key, value, is_match. Lesen: Betreuer (RLS 0081); seit 0147 der Athlet selbst ueber `athlet_gps_tag`, nur eigene Werte, nur wenn der AT den Schalter `monitoring_config.athlete_gps_visible` je Mannschaft einschaltet (Standard aus) |
