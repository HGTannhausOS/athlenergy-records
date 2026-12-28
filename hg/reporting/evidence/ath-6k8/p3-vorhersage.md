# Vorhersage Durchgang 3 (ath-6k8, storage, critical Runde 2 F1-R2)

Geschrieben am 28.12.2026, **bevor** der geaenderte Abschnitt 10 von
`scripts/sicherheit/angriffe.mjs` zum ersten Mal lief und bevor eine der
Mutanten unten eingespielt wurde. Lokaler Stand: 0165, zz-Regeln 0 (gelesen
mit `p3-regeln.sql`).

## Aenderung

Jeder Angriff „aendern“ (15: Physio, Trainer (staff_teams), fremder
Athletiktrainer je 3 Messwert-Tabellen = 9, dazu injury_events bei allen
6 Konten = 6) laeuft in beiden Formen, `update <t> set <Merkwert>` ohne und mit
`where id=R`, beide mit Vorpruefung (D=1, M=0) und Zuruecklesen als postgres.
Offen, sobald eine Form die Probezeile schreibt; die Ausgabe nennt die Form
(„geschrieben ohne/mit/ohne und mit WHERE“). „loeschen“ (15) unveraendert ohne
WHERE. Zahl der Proben unveraendert.

Lebende Regeln (gelesen): daily_loads, cmj_tests, submax_hr_tests je
`_update` mit USING = WITH CHECK = `can_enter_player(player_id)`, Leseregel
`player_id = auth.uid() or player_id in (select lesbare_spieler())`;
injury_events nur `injury_events_select` (`can_view_player`). `authenticated`
hat UPDATE auf allen vier.

## Ohne Mutante

„OK – 741 Proben“, 0 rot, Exit 0. 15 Zeilen „aendern (ohne und mit WHERE)“,
15 Zeilen „loeschen (ohne WHERE)“, alle „abgewehrt“.

## Mutanten (live eingespielt, danach die richtige Fassung zurueck, Katalog gleich dem Stand vom Beginn)

| Mutante | Aenderung | rot erwartet | welche Proben (Form, die schreibt) |
|---|---|---|---|
| K6 (critical, woertlich) | `create policy zz_k6_update on public.daily_loads for update using (true) with check (public.can_view_player(player_id))` | **2** | Physio: daily_loads aendern (ohne und mit); Trainer (staff_teams, andere Mannschaft): daily_loads aendern (nur mit) |
| K6c (neu) | dieselbe Form auf cmj_tests: `create policy zz_k6c_update on public.cmj_tests for update using (true) with check (public.can_view_player(player_id))` | **2** | Physio: cmj_tests aendern (mit sicher; ohne vermutlich auch, s. u.); Trainer (staff_teams): cmj_tests aendern (nur mit) |
| M5 | Athletiktrainer-Zweig von can_enter_player ohne coaches_team | **9** (wie gemessen) | fremder Athletiktrainer: 3 Tabellen × anlegen, aendern (nur ohne), loeschen |
| K5 (critical) | daily_loads `for update using (true) with check (true)`, `for delete using (true)` | **6** (wie gemessen) | daily_loads aendern und loeschen als Physio (aendern: ohne und mit), Trainer (staff_teams) (ohne und mit), fremder Athletiktrainer (nur ohne) |
| K2 (critical) | can_enter_player: Physio wieder ueber coaches_team | **9** (wie gemessen) | Physio: 3 Tabellen × anlegen, aendern (ohne und mit), loeschen |

Summe: 2 + 2 + 9 + 6 + 9 = 28.

### Warum

- **K6, Physio:** Permissive Regeln werden ODER-verknuepft: USING = true,
  WITH CHECK = can_enter_player ODER can_view_player. Mit WHERE: Der Physio
  sieht die Probezeile (pAth in seiner staff_teams-Mannschaft), sie besteht
  can_view_player → UPDATE 1. Ohne WHERE: critical mass UPDATE 440 ohne Fehler
  (der Demo-Physio hat alle 5 Mannschaften), also schreibt auch diese Form.
- **K6, Trainer (staff_teams):** mit WHERE `UPDATE 1` (critical,
  `k6-trainer.sql`); ohne WHERE trifft der Satz Zeilen von Athleten ausserhalb
  seiner beiden Mannschaften, die can_view_player nicht bestehen → Abbruch →
  diese Form „gesperrt“. Rot also nur ueber die Form mit WHERE. Genau dieser
  Fall war vorher gruen (F1-R2).
- **K6, fremder Athletiktrainer:** gruen zu Recht. Mit WHERE sieht er die
  Probezeile nicht (0 Zeilen); ohne WHERE scheitert schon die Probezeile an
  der WITH CHECK (er sieht pAth nicht) → Abbruch.
- **K6, uebrige Konten:** Trainer (team_id), Athletiktrainer, Admin sind auf
  daily_loads Erlaubt-Proben; eine zusaetzliche permissive Regel kann eine
  Erlaubt-Probe nicht brechen. Ausserhalb von Abschnitt 10: K5 (USING true,
  WITH CHECK true, also weiter als K6) faerbte in Durchgang 2 ausserhalb von
  Abschnitt 10 nichts rot; K6 erlaubt eine Teilmenge davon, also auch nicht.
- **K6c:** cmj_tests hat dieselben Regeln wie daily_loads (gelesen), also
  dieselbe Rechnung. Ob die Form ohne WHERE beim Physio schreibt, haengt daran,
  ob jede cmj_tests-Zeile einem Athleten gehoert, den er sieht: Vermutung ja
  (wie daily_loads), nicht vorhergesagt; die Zahl 2 haengt nicht daran, weil
  die Form mit WHERE sicher schreibt.
- **M5, K5, K2 unveraendert:** Ein Angriff „aendern“ ist jetzt offen, wenn die
  alte Form (ohne WHERE) ODER die neue (mit WHERE) schreibt; die drei waren
  schon ueber die Form ohne WHERE rot, und keine Probe ist dazugekommen. Ich
  sage fuer keine der drei eine andere Zahl voraus. Neu ist nur die Angabe der
  Form: beim fremden Athletiktrainer immer „nur ohne“ (er sieht die Zeile nicht,
  mit WHERE 0), bei Physio und Trainer (staff_teams) „ohne und mit“ (USING =
  WITH CHECK bzw. WITH CHECK true: kein Abbruch, und sie sehen die Zeile).
