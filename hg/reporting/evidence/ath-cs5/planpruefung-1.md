# Planprüfung critical, Runde 1: ath-cs5 und ath-dh4

Code: HEAD b6546b7 (Worktree ath-plan-b). Nur gelesen. Keine lokale Datenbank, keine App, keine Prüfskripte gestartet.
Hilfsmittel: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-plan-b/critical/policies.mjs`. Das Skript spielt `create/drop policy` und `create function` aus `supabase/migrations/` der Reihe nach ab, auch innerhalb von `do $$`-Blöcken, und gibt den Endstand aus. Der Parser ist grob: Jede Zeile, die ich unten nenne, habe ich zusätzlich in der Migration selbst nachgelesen.

---

## Critical review — ath-cs5
Reviewing: plan at b6546b7, depth deep, round 1
Verdict: concerns

### Antworten auf die Fragen des Briefs

**1. Was lässt den Physio heute schreiben?** Hergeleitet aus dem Endstand der Migrationen und mit der Planliste verglichen.
- **`can_manage_player` (0015:82-88, ruft `coaches_team`)** steckt in den Schreibregeln von zwölf Tabellen: `training_plans`, `training_days`, `training_exercises` (0138), `training_exercise_alternatives` (0141:71-84, `for all`), `training_logs`, `training_sessions`, `training_notes`, `exercise_selections`, `estimated_1rm` (0016), `exercise_settings` (0023), `diagnostics`, `load_entries` (0153:429-436). **Das ist genau die Planliste.** ✓
- **`coaches_team` direkt** steckt in den Schreibregeln von `training_blocks`, `training_groups`, `group_members`, `match_days`, `monitoring_config`, `report_config`, `report_notes`, `report_snapshots`, `team_focus_exercises`, `team_load_config`, `tracker_name_map`, `tracker_profiles` und `tracker_uploads`. Mit den Platzhaltern `report_*`, `team_*` und `tracker_*` deckt sich das mit dem Plan ✓.
  - Ebenfalls über `coaches_team` laufen `physio_rules_write`, `physio_ex_write` (0139:93-100) und `physio_appt_insert` (0139:101-110). Die braucht der Physio, sie müssen bleiben. Der Plan nennt sie nicht ausdrücklich.
- **Nicht in der Planliste** (Befund F1):
  - Tabellen über `can_coach_player` (0015:66-79, ruft ebenfalls `coaches_team`): `daily_loads`, `cmj_tests`, `submax_hr_tests` (0153:414-426), `injury_events` (0064), `vbg_consents` (0091:57-59) und `injury_notes_insert` (0078).
  - Funktionen mit `security definer` und eigener Prüfung, die damit an den Zeilenregeln vorbei schreiben:
    - `setze_tageswerte_einrichtung` (0151:46-84, `coaches_team`) schreibt `monitoring_config`;
    - `set_player_position` (0115:26-63, `can_coach_player`) schreibt `profiles.position`;
    - `set_player_meta` (0156:237-294, `can_coach_player`) schreibt Geburtsdatum und Größe.
  - Alle drei Funktionen sind für `authenticated` freigegeben.

**2. Schreibt eine Seite oder Aktion, die der Physio erreicht, mit dem Nutzer-Client in eine Tabelle des Umfangs?** Nein.
- Der Physio schreibt über `src/app/akte/actions.ts` in: `injuries` (178, 224, 252), `injury_phases` (139, 257), `physio_sessions` (294, 327), `injury_notes` (353, 379), `injury_history` (408, 440), `anamnesis_records` (465-485), `anamnesis_templates`, `rehab_test_defs`, `rehab_test_results`, `rehab_plan_items`, `physio_recommendations`, `injury_todos`, `rehab_goals` und `akte_access_log` (40).
- Über `src/app/physio/termine/actions.ts` schreibt er in `physio_availability_rules` (82, 96, 115), `physio_availability_exceptions` (159, 192) und `physio_appointments` (231, 276, 318, 366).
- Über `src/app/consent/physio/page.tsx:35` schreibt er in `consent_records`.
- Keine dieser Tabellen ist im Umfang.
- Die Trainings-, Monitoring- und VBG-Aktionen verlangen `requireManagerWrite`, `requireManager` oder `requireAthleticTrainer` (`src/lib/auth.ts:84-166`). Der Physio steht in keiner dieser Rollenlisten.
- **Eine Ausnahme betrifft eine künftige Änderung:** `injury_notes` legt der Physio in der App an (`akte/actions.ts:353`). Die Regel dafür ist `injury_notes_insert` über **`can_coach_player`**. Wer `can_coach_player` selbst verengt, nimmt dem Physio die Notizen in der Akte.

**3. Ändert die neue Bedingung in `can_manage_player` eine Leseregel, eine Datenbankfunktion oder einen Trigger?**
- **Funktionen:** Keine Funktion ruft `can_manage_player` auf. Auch `src/` ruft sie nicht per RPC. `can_treat_player` (0078:19-25) hat denselben Rumpf, ruft `can_manage_player` aber nicht und bleibt deshalb unverändert ✓.
- **Leseregeln, lokaler Endstand:** Einzige `for all`-Regel mit `can_manage_player` ist `alt_write` (0141:71-84). Ihr USING gilt auch fürs Lesen. Der Physio liest aber weiter über `alt_select` (0009, `can_view_player` → `coaches_team`).
- **Leseregeln, echte Datenbank:** Dort fehlen laut Beads-Memory `echte-db-stand-27-12-2026` die Migrationen 0153 und 0154. Deshalb sind `diagnostics_write` (0015:149-152) und `load_entries_write` (0081) dort noch `for all`. Gelesen wird trotzdem weiter über `diagnostics_select` (0043, `can_view_player`) und `load_entries_select` (0081, `can_coach_player`). Das zeigt der Abgleich bis 0152.
- **Trigger:** Es gibt nur vier (0001, 0109, 0133, 0139). Keiner ruft `can_manage_player`, keiner schreibt in eine Tabelle des Umfangs.
- **Ergebnis:** Keine Leseregel geht verloren, solange `coaches_team`, `can_view_player` und `can_coach_player` unverändert bleiben.

**4. Verlieren Trainer, Athletiktrainer, Admin oder Athlet etwas?** Nein, unter zwei Bedingungen:
- Die Rollenbedingung sitzt nur am `staff_teams`-Zweig. `is_strict_admin` ist ohnehin `role = 'admin'`.
- `can_coach_player` bleibt, wie es ist. Über die Zweige mit `profiles.team_id` schreibt der Trainer `daily_loads` und Ähnliches, und `setze_tageswerte_einrichtung` hat einen eigenen Trainer-Zweig (0151:63-68).

Für die einzelnen Rollen:
- **Athlet:** Alle betroffenen Regeln mit Athletenzugriff haben `player_id = auth.uid() or …` und bleiben deshalb gleich.
- **Athletiktrainer:** Er behält alles. Ein Athletiktrainer, der nur über `profiles.team_id` zugeordnet ist (`lib/auth/teamZugang.ts:73-78`), hatte schon vorher kein Recht über `coaches_team`; daran ändert sich nichts.

**5. Was passiert mit jemandem, der Physio ist und zusätzlich anders in `staff_teams` steht?**
- `profiles.role` ist **ein** Enum-Wert. Ein Physio, der zugleich Athletiktrainer einer anderen Mannschaft ist, ist im Modell nicht darstellbar.
- Ein Physio mit `staff_teams`-Zeilen verliert unter beiden Formen alle Schreibrechte des Umfangs. Das ist gewollt.
- Die beiden Formen unterscheiden sich nur bei **anderen** Rollen mit `staff_teams`-Zeilen, siehe F3.

**6. Was ist sicherer: „Rolle ist nicht physio“ oder „Rolle ist athletic_trainer oder admin“?**
- Die Positivliste. Gründe in F3.

### Findings
- **F1:** Der Umfang lässt Schreibwege des Physios aus.
  - Wo: Plan, `## Context` Zeile 9 und Storage 1-2.
  - Problem:
    - Die Liste kennt nur Policies. Sie übersieht die drei Funktionen, die an den Zeilenregeln vorbei schreiben: `setze_tageswerte_einrichtung` (0151:61-79), `set_player_position` (0115:41) und `set_player_meta` (0156:255).
    - Damit bleibt `monitoring_config` für den Physio schreibbar, auch wenn `monitoring_config_write` verengt wird. Kriterium 1 wäre an den Policies grün und in der Sache falsch.
    - Außerdem fehlen die Schreibtabellen über `can_coach_player`: `daily_loads`, `cmj_tests`, `submax_hr_tests`, `injury_events`, `vbg_consents`. Die Zeile im Kontext „über `can_manage_player`/`can_coach_player`“ nennt keine davon; `load_entries` schreibt über `can_manage_player`.
  - Auslöser: Ein Physio ruft per Schnittstelle `rpc('setze_tageswerte_einrichtung', {p_team: <eigene Mannschaft>, p_spieler_app: true})` auf. Oder er schickt `upsert` auf `daily_loads` oder `cmj_tests` eines betreuten Athleten.
  - Behebung:
    - Storage 1 zählt auch RPC-Schreiber.
    - `setze_tageswerte_einrichtung` kommt zu den `coaches_team`-Regeln (Bedingung auf den neuen Helfer umstellen, Trainer-Zweig unverändert).
    - Für die Tabellen über `can_coach_player` und die beiden `set_player_*`-Funktionen entscheidet HG an Gate A: drin oder eigener Bead. Wenn drin, dann über einen **eigenen** Schreibhelfer, **nie** durch Ändern von `can_coach_player`. Sonst entziehen `betreute_spieler()` (0153:154-177, Leseregeln von `load_entries` u. a.) und `injury_notes_insert` (Akte-Notizen, `akte/actions.ts:353`) dem Physio Lese- und Notizrechte.
  - Owner: lead (Plan), storage
  - Class: a. Ein Physio erreicht diese Schreibwege heute mit einer selbst gebauten Anfrage, für Athleten und Mannschaften seiner Zuordnung.
  - In diff: nein (Plan)

- **F2** (`outside the list`): Einwilligungen in die VBG-Übermittlung lassen sich über die Schnittstelle fälschen und Widerrufe löschen.
  - Wo: `supabase/migrations/0091_vbg_consent.sql:57-59`.
  - Problem:
    - `vbg_consents_write` ist `for all` über `can_coach_player`. Trainer, Athletiktrainer, Physio und Admin der Mannschaft können damit eine Zeile mit `status='granted'`, `scope='guardian'` und `granted_at` anlegen. Sie können auch eine Widerrufszeile löschen oder zurück auf `granted` setzen.
    - `evaluateConsent` (`src/lib/vbgConsent.ts:170-212`) vertraut allein auf `status`, `scope` und die Zeitstempel. Eine solche Zeile gilt als „Einwilligung liegt vor“.
    - Der VBG-Export (`admin/progress/vbg/export-actions.ts:134`) übermittelt danach Verletzungsdaten nach Art. 9 ohne echte Einwilligung.
    - Kein Rechte-Entzug schützt die Tabelle: Für `authenticated` entzogen ist nur `update` auf `profiles` (0139:54-62).
  - Auslöser: Ein Trainer schickt `insert into vbg_consents(player_id,scope,status,granted_at,token,token_expires_at) values (<Athlet seiner Mannschaft>,'guardian','granted',now(),'x',now())` mit seinem JWT. Oder ein Physio löscht die Widerrufszeile aus `revokeByToken`.
  - Behebung:
    - Schreiben für `authenticated` auf ein INSERT mit `status='pending'` und leeren Unterschriftsfeldern beschränken.
    - UPDATE und DELETE nur noch über die Server-Aktionen mit Admin-Client (`grantConsent` und `revokeByToken` tun das schon).
    - `requestConsent`/`revokeConsent` (`consent-actions.ts:130, 177`) prüfen. Der Vereinswiderruf legt heute mit dem Nutzer-Client eine Zeile mit `status:'revoked'` an.
  - Owner: storage (+ backend für die Aktionen)
  - Class: a. Jeder Betreuer einer Mannschaft erreicht es heute, und es führt zu einer Übermittlung von Gesundheitsdaten ohne Rechtsgrundlage.
  - In diff: nein. Neuer Befund-Bead. Nicht in ath-cs5 mitmachen, weil er auch Trainer und Athletiktrainer betrifft.

- **F3:** Die Form „Rolle ist nicht Physio“ übersetzt die Regel der App nicht.
  - Wo: Plan, Storage 2.
  - Problem:
    - Das Ziel des Plans lautet: „Schreibrechte in der Datenbank folgen der Rolle, die die App verlangt“. Die App verlangt eine Positivliste: `requireManagerWrite`, `profile.role === "admin" || profile.role === "athletic_trainer"` (`src/lib/auth.ts:160-166`).
    - Skill `migration` verlangt eine wörtliche Übersetzung.
    - Vorlagen im Haus: `vbg_ctrl_write` (0093:67-72, 0139:118 `is_athletic_trainer()`), `templates_insert` (0042), `equipment_write` (0044).
    - „Nicht Physio“ lässt Trainer und Athleten mit einer veralteten `staff_teams`-Zeile im vollen Planungsrecht. Das ist möglich: `updatePlayer` ändert erst die Rolle und löscht danach die Zuordnungen (`admin/players/actions.ts:315-349`). Scheitert das Löschen, bleibt die Zeile stehen.
    - „Nicht Physio“ öffnet außerdem jede künftige Rolle im Enum automatisch.
  - Auslöser: Ein Athletiktrainer wird zum Trainer umgestellt, und das Löschen in Zeile 341-349 scheitert. Danach schreibt er als Trainer Pläne und Diagnostik seiner früheren Mannschaften.
  - Behebung:
    - Im Helfer: `is_strict_admin() or (role = 'athletic_trainer' and staff_teams-Zuordnung)`, mit Zitat von `auth.ts:162` im Kommentar.
    - Die Zählabfrage (Storage 4) zählt alle Rollen in `staff_teams`, nicht nur Physios. Sie läuft ohne Anpassung: `select p.role::text, count(*) from public.staff_teams st join public.profiles p on p.id = st.profile_id group by 1 order by 1;`
  - Owner: lead (Plan), storage
  - Class: b. 0158 baut die Regel, und jede spätere Rolle erbt die gewählte Form.
  - In diff: nein (Plan)

- **F4:** Kriterium 3 „Alle anderen Rollen unverändert“ verbietet die richtige Antwort.
  - Wo: Plan, Acceptance criteria.
  - Problem: Mit der Positivliste aus F3 verliert ein Trainer oder Athlet mit veralteter `staff_teams`-Zeile Schreibrechte. Das ist gewollt, verletzt aber das Kriterium. Nach `team:conventions` §A wird so ein Kriterium gestrichen und das Streichen vermerkt.
  - Auslöser: Die Zählabfrage aus F3 findet eine Trainer- oder Athletenzeile.
  - Behebung: Neu formulieren: „Athletiktrainer und Admin schreiben wie vorher; Trainer schreibt über seine Mannschaft (`profiles.team_id`) wie vorher; Athlet wie vorher; Leserechte aller Rollen unverändert; Schreibrechte erhält niemand neu.“
  - Owner: lead
  - Class: b. Gate A baut auf dem Kriterium auf.
  - In diff: nein (Plan)

- **F5:** Ein enger Umfang lässt Löschketten offen.
  - Wo: Plan, „Umfang nach HGs Entscheidung an Gate A“, Storage 2.
  - Problem:
    - HG wurde nach „Trainingstagen“ gefragt. Beschränkt Gate A den Umfang auf die zwölf Tabellen über `can_manage_player`, behält der Physio `training_blocks_write` und `groups_write`.
    - Löscht er einen Block, setzt die Datenbank `training_plans.block_id` auf null (0096:37-39).
    - Löscht er eine Gruppe, setzt sie `profiles.group_id` auf null (0020:25-26), und `group_members` wird mitgelöscht (0030:18).
    - Fremdschlüsselaktionen laufen ohne Zeilenregeln. Der Physio ändert so Pläne an `plans_update` vorbei.
  - Auslöser: `delete from training_blocks where id = <Block seiner Mannschaft>`
  - Behebung: Der Plan schreibt fest, dass jede Elterntabelle im Umfang liegt, deren `on delete` eine geschützte Tabelle erreicht. Mindestens `training_blocks`, `training_groups` und `group_members` gehören zu den Plantabellen.
  - Owner: lead, storage
  - Class: b. Der Umfang wird an Gate A festgelegt.
  - In diff: nein (Plan)

- **F6:** Die Rollenregel steht im Plan an zwei Stellen.
  - Wo: Plan, Storage 2: „`can_manage_player` verlangt zusätzlich … ; für `coaches_team` eine neue Hilfsfunktion mit demselben Zusatz“.
  - Problem:
    - Das ist eine zweite Antwort auf dieselbe Frage (Satz 1, Familie „Zweite Antwort“).
    - Außerdem führt die Dokumentationsliste `ARCHITEKTUR.md` nicht auf. Dort steht bisher keine Zeile „Wer darf in der Datenbank planen?“. Zeile 129 verweist nur auf `can_manage_player`.
  - Auslöser: Eine künftige Rolle wird nur an einer der beiden Stellen nachgetragen.
  - Behebung:
    - **Ein** Helfer `<name>(team uuid)` mit Rolle und Zuordnung. `can_manage_player` ruft ihn auf, ebenso die `coaches_team`-Schreibregeln und `setze_tageswerte_einrichtung`.
    - Eine Zeile in `ARCHITEKTUR.md`.
    - Hinweis zu `test-migrations.mjs:96`: Ein Name, der nicht mit `can_`, `is_` oder `coaches_` beginnt, muss einen der Helfernamen im Rumpf tragen. `is_strict_admin` genügt.
  - Owner: lead, storage, docs
  - Class: b. 0158 legt die Stelle fest, die spätere Rollen erben.
  - In diff: nein (Plan)

- **F7:** Das Kriterium „keine neue Unterabfrage je Zeile“ ist so nicht erfüllbar.
  - Wo: Plan, Storage 3.
  - Problem:
    - `can_manage_player` läuft in jedem USING und CHECK je Zeile.
    - Eine Rollenabfrage darin ist ein weiterer Zugriff je Aufruf. Funktionen mit `security definer` werden nicht eingebettet (inlined), das Ergebnis also nicht über Zeilen hinweg zwischengespeichert. Das ist mein Kenntnisstand, ungeprüft.
  - Auslöser: Die Wochenkopie mit vielen `training_exercises`-Zeilen.
  - Behebung:
    - Den einen `profiles`-Zugriff, den `is_strict_admin()` heute schon macht, als einzigen Rollenzugriff verwenden (`select case me.role … from profiles me where me.id = auth.uid()`). Dann kommt netto kein Zugriff dazu.
    - Das Kriterium als Messung formulieren: Laufzeit vorher/nachher plus `explain analyze` der Wochenkopie, ohne Zahl im Voraus.
  - Owner: storage
  - Class: h. Fehlt die Laufzeit, wird es langsamer, aber nicht falsch.
  - In diff: nein (Plan)

- **F8:** Die Kontrollen belegen „unverändert“ nicht.
  - Wo: Plan, Storage 5 und `## Controls per layer`.
  - Problem:
    - `angriffe.mjs` prüft Einzelfälle. „Leserechte des Physios unverändert“ und „alle anderen Rollen unverändert“ belegt nur ein Vorher-/Nachher-Vergleich je Rolle und Tabelle (Konvention B).
    - Dafür gibt es `scripts/sicherheit/messwerte-rechte.mjs --aufnehmen/--vergleichen`. Es deckt 15 Tabellen ab, darunter `training_logs`, `training_sessions`, `training_notes`, `exercise_selections`, `exercise_settings`, `diagnostics` und `load_entries`.
    - Nicht abgedeckt sind `training_plans`, `training_days`, `training_exercises`, `training_exercise_alternatives`, `estimated_1rm` und die Tabellen über `coaches_team`.
    - Außerdem behaupten `angriffe.mjs:395-403` (Kommentar und Zeile „Physio … false“) den alten Stand: „Physio duerfen“.
  - Auslöser: 0158 verengt versehentlich eine Leseregel. Ein Kandidat wäre ein `for all`, das aufgeteilt wird, ohne dass die Select-Regel es ersetzt. `angriffe.mjs` bleibt dann grün, weil es diese Zeile nicht prüft.
  - Behebung:
    - Storage 5 nimmt `messwerte-rechte.mjs` vor 0158 auf und vergleicht danach. Erwartete Abweichung: genau die Schreibspalten des Physios, nichts sonst. Die fehlenden Tabellen werden ergänzt oder ein gleichartiger Vergleich wird gebaut.
    - `angriffe.mjs` Abschnitt 8: Den Physio als `angriff` führen und den Kommentar berichtigen.
    - Device-Durchgang zusätzlich: „Notiz in der Akte anlegen“ (`injury_notes` über `can_coach_player`) und „Sprechzeit anlegen“ (`physio_availability_rules` über `coaches_team`). Beide Schritte belegen, dass die Helfer, die bleiben sollen, unberührt sind.
  - Owner: lead (Plan), storage
  - Class: b. Es ist eine Rechteänderung, und Konvention B verlangt die Probe gegen jede Rolle.
  - In diff: nein (Plan)

- **F9:** Die Reihenfolge auf der echten Datenbank ist nicht genannt.
  - Wo: Plan, Storage 4 „Reihenfolge zum Code: beliebig“.
  - Problem:
    - Zur Code-Reihenfolge stimmt „beliebig“: Kein Physio-Weg der App nutzt den Umfang.
    - Zur Reihenfolge der Migrationen sagt der Plan nichts. Auf der echten Datenbank fehlen 0151-0153, wahrscheinlich auch 0154-0157 (Memory nennt nur bis 0153). Dort gelten andere Policies: `diagnostics_write` und `load_entries_write` als `for all`.
    - Die lokale Probe prüft nur den Endstand.
    - `setze_tageswerte_einrichtung` (0151) gibt es dort noch nicht. Ändert 0158 die Funktion, muss 0158 nach 0151 laufen.
  - Auslöser: HG spielt 0158 vor 0151 ein. Dann bricht `create or replace` der Funktion nicht ab, legt sie aber mit der neuen Prüfung vor ihrer Spalte `rpe_verdeckt` an, und das `insert` darin scheitert. Ungeprüft.
  - Behebung: `docs/grosses-update.md` erhält den Satz „0158 nach 0151-0157“. Der Plan sagt, dass die Leserechte auch im Stand vor 0153 erhalten bleiben (siehe oben, Frage 3).
  - Owner: storage, docs
  - Class: h. Das Runbook ist ohnehin die Reihenfolge-Stelle.
  - In diff: nein (Plan)

### Kriterien und Zuschnitt
- **K1** „Physio kann in keiner Tabelle des beschlossenen Umfangs schreiben“: Ergänzen um „auch nicht über eine Funktion“ (F1).
- **K2** ist erfüllbar. Kontrolle wie in F8.
- **K3** muss neu formuliert werden (F4).
- **K4** ist erfüllbar. `next build` prüft hier nichts Neues, weil kein Code geändert wird. CI startet laut Memory `ci-gesperrt-27-12-2026` derzeit nicht.
- **Zuschnitt:** Ja, kleiner geht. Die Aufgabe bleibt bei einem Helfer (F6):
  - `can_manage_player` mit den zwölf Tabellen;
  - die `coaches_team`-Schreibregeln mit den Eltern aus F5;
  - `setze_tageswerte_einrichtung`.
- **Eigener Bead:** die Wege über `can_coach_player` (`daily_loads`, `cmj_tests`, `submax_hr_tests`, `injury_events`, `set_player_position`, `set_player_meta`). Sie brauchen einen zweiten Schreibhelfer, `injury_notes` muss erhalten bleiben, und es gibt Trainer-Zweige.
- **Ebenfalls eigener Bead:** `vbg_consents` (F2).

Class closed: n/a

Evidence:
- Policy-Endstand aus allen 157 Migrationen per Skript abgespielt, jede genannte Regel in der Datei nachgelesen: 0015, 0016, 0020, 0023, 0030, 0059, 0064, 0078, 0081, 0091, 0096, 0103, 0112, 0135, 0138, 0139, 0141, 0151, 0153, 0154.
- Endstand bis 0152 getrennt abgespielt (Näherung an die echte Datenbank).
- Funktionen mit Helfer-Aufrufen: `betreute_spieler`, `block_fill_counts`, `block_day_fill`, `setze_tageswerte_einrichtung`, `set_player_meta`, `set_player_position` und `athlet_gps_tag`. Keine ruft `can_manage_player`.
- `grep can_manage_player` in `src/`: nur Kommentare (`training/actions.ts:104`, `tracker/actions.ts:66`, `blocks/belegung.ts:36`, `tracker/schreibrecht.ts:20`).
- Trigger: vier, alle oben genannt.
- Schreibwege des Physios aus `akte/actions.ts`, `physio/termine/actions.ts` und `consent/physio/page.tsx`. Rollenwächter aus `lib/auth.ts:84-166`.
- Zuordnungswege in `staff_teams`: `admin/players/actions.ts:106-158, 298-349`, `hub/actions.ts:148, 621, 697-707` und `admin/teams/actions.ts:62-76` (nur `staff_clubs`, das nur für Athletiktrainer gepflegt wird).
- Prüfung der Einwilligung: `lib/vbgConsent.ts:155-212`.

Not checked:
- Keine Probe an der lokalen Datenbank (laut Brief verboten). Alle Aussagen zu Rechten stammen aus dem Quelltext der Migrationen, keine ist live gemessen.
- Policies, die per `execute format(...)` dynamisch entstehen, erfasst das Skript nicht. In 0153 und 0154 stehen sie wörtlich und wurden gelesen. 0155 ändert nur Grants.
- Tabellenrechte nach 0155 auf `vbg_consents` für `authenticated`: Dass `insert` erlaubt ist, habe ich daraus geschlossen, dass kein Entzug existiert. Nicht live gemessen.
- Laufzeitfolgen (F7) nicht gemessen.

Blocked tool calls: none

---

## Critical review — ath-dh4
Reviewing: plan at b6546b7, depth standard, round 1
Verdict: concerns

### Antworten auf die Fragen des Briefs

**Ist pg_cron das richtige Werkzeug?** Ja, sofern das Projekt es zulässt. Die Alternativen hier:
- **Vercel Cron:** braucht eine Route, den Service-Role-Schlüssel in der App, ein `CRON_SECRET` und Backend-Arbeit. Dazu kommt die Annahme „Vercel deploys main“, die noch nicht bestätigt ist.
- **Geplanter GitHub-Workflow:** braucht ein Datenbankgeheimnis in GitHub, und Actions startet derzeit keine Läufe (Memory `ci-gesperrt-27-12-2026`).
- **Aufräumen bei Gelegenheit** in `grantConsent`: hält die Frist nicht ein, wenn niemand eine Einwilligung abgibt.
- **pg_cron:** kein Geheimnis außerhalb der Datenbank, nichts in der App, Kontrolle per Abfrage.

**Rechte am Schema `cron`, Ausfall, Bedingung der Funktion:** siehe D1 bis D6.

### Findings
- **D1:** Die Bedingung der Funktion erfasst Einwilligungen, die nie erteilt wurden, nicht. Der Plan übernimmt sie.
  - Wo: `supabase/migrations/0093_vbg_consent_legal.sql:118-120`. Plan, Storage 3 „nach derselben Fristregel wie die Funktion“.
  - Problem:
    - `proof_ip` und `proof_user_agent` werden bei **jeder** Unterschrift geschrieben (`admin/progress/vbg/consent-actions.ts:344-347`). `granted_at` wird erst gesetzt, wenn alle Unterschriften da sind (393-394).
    - Bleibt eine Einwilligung bei `pending` stehen, etwa weil die zweite erziehungsberechtigte Person nie unterschreibt, trägt sie IP und Browserkennung **für immer**. Die Funktion verlangt `c.granted_at is not null`.
    - Dasselbe gilt für einen Widerruf vor der Erteilung. `revokeByToken` (482-490) widerruft auch Zeilen mit `pending`, dann bleibt `granted_at` null.
    - Außerdem speichert die Tabelle den Zeitpunkt der ersten Unterschrift nicht. `signer_name` hat keinen Zeitstempel, `guardian2_at` und `minor_cosign_at` haben einen. Der Fristbeginn für diese Zeilen ist eine Entscheidung für HG, etwa `coalesce(granted_at, revoked_at, guardian2_at, minor_cosign_at, token_expires_at)`.
    - Kriterium 1 („leert nur abgelaufene Nachweise“) lässt die richtige Antwort zu. Storage 3 und 4 („dieselbe Bedingung“) schreiben dagegen die Lücke fest.
  - Auslöser: Eine Einwilligung für eine minderjährige Person mit `require_second_guardian = true`, die erste Unterschrift vor zwei Jahren, die zweite fehlt.
  - Behebung:
    - HG entscheidet an Gate A den Fristbeginn für Zeilen, die nie erteilt wurden. Die Funktion wird in 0159 entsprechend ersetzt, oder die Lücke geht als eigener Bead weiter.
    - Zusätzliche Zählabfrage an HG, läuft ohne Anpassung: `select status, count(*) from public.vbg_consents where (proof_ip is not null or proof_user_agent is not null) and granted_at is null group by status order by 1;`
    - Probe (Storage 4) um „alte Zeile mit `pending` und IP“ ergänzen.
  - Owner: lead (Plan), storage
  - Class: a, sobald es eine solche Zeile gibt älter als die Frist, sonst b. Die Abfrage oben entscheidet das. Bis dahin ist es eine Vermutung, die ich nicht prüfen kann.
  - In diff: nein (Plan)

- **D2:** Die Frist richtet sich nach der Mannschaft von heute, nicht nach der bei der Einwilligung.
  - Wo: `0093_vbg_consent_legal.sql:120-126`.
  - Problem:
    - Die Funktion holt die Vereinsfrist über die **aktuelle** `profiles.team_id`.
    - Ein Athlet ohne Mannschaft (die Mannschaft wurde gelöscht, `team_id` ist per `on delete set null` leer, 0007:24) bekommt 365 Tage, auch wenn sein Verein 30 eingestellt hatte.
    - Ein Athlet, der in einen anderen Verein gewechselt ist, bekommt die Frist des neuen Vereins.
    - `vbg_consents` hat keine Spalte für den Verein.
  - Auslöser: Ein Verein stellt `proof_retention_days = 90` ein, der Athlet verlässt die Mannschaft. Die IP bleibt bis zu 365 Tage.
  - Behebung: Im Plan als bekannte Grenze benennen und HG fragen. Einfachste Lösung: Ohne Vereinszuordnung gilt die **kürzeste** Frist statt 365. Wer gerade keine Mannschaft hat, verliert dadurch höchstens früher einen Nachweis, den er nicht mehr braucht. Die Rechtsfrage entscheidet HG.
  - Owner: lead, storage
  - Class: h. Es tritt nur mit einer kurzen Vereinsfrist zusammen mit Mannschaftsverlust oder -wechsel auf, und die Löschung läuft bisher ohnehin gar nicht.
  - In diff: nein

- **D3:** Die Zählabfrage soll die Regel nicht ein zweites Mal hinschreiben.
  - Wo: Plan, Storage 3.
  - Problem:
    - Eine abgeschriebene Bedingung ist eine zweite Antwort (Satz 1).
    - Schon der Bead hat sie mit festen 365 Tagen falsch abgeschrieben.
  - Auslöser: Die Abfrage weicht von der Funktion ab, z. B. bei Vereinsfrist oder `granted_at is not null`.
  - Behebung:
    - Die Funktion selbst zählen lassen: `begin; select public.vbg_purge_consent_proof(); rollback;`. Das Ergebnis ist die Zeilenzahl.
    - Ob der SQL-Editor von Supabase ein ausdrückliches `rollback` ausführt, ist ungeprüft. Wird doch geleert, geschieht nur, was die Migration ohnehin tut.
    - Dazu die Abfrage aus D1.
  - Owner: storage
  - Class: h. Es ist ein Kontrollwerkzeug, kein Fehler im Ablauf.
  - In diff: nein

- **D4:** Das Kriterium „Niemand außer dem Eigentümer sieht oder ändert Aufträge“ ist auf dem echten Projekt wohl nicht durch die Migration steuerbar.
  - Wo: Plan, Storage 2.
  - Problem:
    - Ein Supabase-Artikel trägt den Titel „Revoking privileges on Storage, pg_cron, Vault, and extension objects has no effect“ (zitiert nach Suchergebnis, Volltext nicht gelesen, ungeprüft). Laut Suchergebnis hat PUBLIC keine Nutzung des Schemas `cron`, `postgres` hat sie. `postgres` ist auch die Rolle des SQL-Editors.
    - Lokal: Postgres 17. Version auf dem echten Projekt: unbekannt.
    - Die lokale Probe sagt deshalb nichts über das echte Projekt (Konvention B).
  - Auslöser: Supabase vergibt auf dem echten Projekt andere Rechte am Schema `cron` als lokal.
  - Behebung:
    - Kriterium eng fassen: `anon`, `authenticated` und `service_role` haben keine Nutzung von `cron` und kein `execute` auf `cron.schedule`, `cron.unschedule` und `cron.alter_job`. PostgREST stellt `cron` nicht bereit.
    - HG lässt nach dem Einspielen diese Abfrage laufen, ohne Anpassung: `select r, has_schema_privilege(r, 'cron', 'usage') as nutzung from unnest(array['anon','authenticated','service_role']) r;`
  - Owner: storage
  - Class: b. Die Kontrolle für die echte Datenbank (`## Controls per layer`) baut darauf auf.
  - In diff: nein (Plan)

- **D5:** Was scheitert, wenn das Projekt die Erweiterung nicht zulässt.
  - Wo: Plan, `## Context` Zeile 9.
  - Problem:
    - `create extension pg_cron` schlägt fehl. Steht die Migration in einer Transaktion, bleibt nichts zurück. Ohne Transaktion ist sie halb eingespielt.
    - Zur Schemaangabe widersprechen sich die Quellen (zitiert nach Suchergebnis, ungeprüft): `with schema pg_catalog` gegen `with schema extensions`. Laut einem Suchergebnis schreibt `supautils` die Angabe auf dem echten Projekt ohnehin um.
    - Ein Ersatzweg ist im Plan nicht genannt.
  - Auslöser: HG spielt 0159 ein, und der Befehl scheitert an der Schemaangabe oder an `shared_preload_libraries`.
  - Behebung:
    - Vorabfrage an HG: `select name, default_version, installed_version from pg_available_extensions where name = 'pg_cron';`
    - Migration in `begin … commit`.
    - Lokal genau die Anweisung testen, die HG ausführt.
    - Im Plan festhalten: Ohne pg_cron wird nichts geplant, und der Bead bleibt offen. Den Weg über Vercel Cron als eigene Aufgabe mit Backend-Teil nennen, nicht still bauen.
  - Owner: storage, lead
  - Class: h. Ein Fehlschlag ist laut und lässt keinen Schaden zurück.
  - In diff: nein

- **D6:** Mehrfaches Einspielen und Rückweg hängen von der pg_cron-Version ab.
  - Wo: Plan, Storage 1 und 4.
  - Problem:
    - Ob `cron.schedule(name, …)` einen bestehenden Auftrag gleichen Namens ersetzt, hängt von der Version ab (Kenntnisstand, ungeprüft). Lokal und echt können sich unterscheiden.
    - `cron.unschedule(name)` wirft einen Fehler, wenn es den Auftrag nicht gibt (ungeprüft).
  - Auslöser: Die echte pg_cron-Version ersetzt nicht. Zweimal eingespielt laufen dann zwei Aufträge.
  - Behebung:
    - Erst `select cron.unschedule(jobid) from cron.job where jobname = '<name>';`, dann `cron.schedule`. Der Rückweg nutzt dieselbe Form.
    - Die Abfrage „läuft es?“ zählt zusätzlich `count(*) from cron.job where jobname = '<name>'` mit Erwartung 1.
    - Die Zeitzone ist UTC; für einen täglichen Lauf egal.
  - Owner: storage
  - Class: h.
  - In diff: nein

### Weitere Prüfpunkte ohne Befund
- **Rechte der Funktion:** 0139:134-135 entzieht `execute` für `public`, `anon` und `authenticated` und gibt es `service_role`. Der Eigentümer behält das Recht. Der Auftrag läuft als die Rolle, die ihn plant, also `postgres` in der Migration.
- **Kontext Zeile 8:** „ausführbar nur für service_role“ ist ungenau, denn auch der Eigentümer darf ausführen. Für die Aufgabe ist das richtig so.
- **Löscht nur die zwei Spalten:** Das UPDATE setzt nur `proof_ip` und `proof_user_agent` (0093:117) ✓. Zeitpunkt, Name und Fassung bleiben ✓.
- **Vereinsfrist:** `vbg_controller_settings.club_id` ist Primärschlüssel (0093:26). Die Unterabfrage liefert also höchstens eine Zeile und kann nicht mit „more than one row“ abbrechen ✓.
- **`test-migrations.mjs:81`:** `vbg_purge_consent_proof` steht bereits in `EXEMPT` ✓.

### Kriterien und Zuschnitt
- **K1** lässt die richtige Antwort zu. Storage 3 schränkt sie ein (D1).
- **K2** ist erfüllbar und um die Abfrage aus D1 und die Vorabfrage aus D5 zu ergänzen.
- **K3 „Migrationen von null“:** Lokal heißt das `supabase db reset`. Storage fragt vorher den Lead, weil ath-cs5 dieselbe Datenbank nutzt. CI startet derzeit nicht.
- **Zuschnitt:** Die Aufgabe ist schon klein (S). Teilbar wäre:
  - (1) Auftrag planen mit der Funktion, wie sie ist;
  - (2) die Bedingung für nie erteilte Zeilen (D1).

  (2) braucht HGs Entscheidung zum Fristbeginn. Fällt sie an Gate A, gehört (2) in diese Aufgabe, denn 0159 fasst die Funktion ohnehin an. Fällt sie nicht, (1) jetzt und (2) als Bead.

Class closed: n/a

Evidence:
- Gelesen:
  - `0093_vbg_consent_legal.sql:24-133` (Tabelle, Frist, Funktion);
  - `0139_sicherheit.sql:133-135, 231-233`;
  - `0091_vbg_consent.sql:21-59`;
  - `0007_teams.sql:24`;
  - `admin/progress/vbg/consent-actions.ts:292-521` (wann IP, Browserkennung und `granted_at` geschrieben werden, Widerruf);
  - `lib/vbgConsent.ts:155-212`;
  - `test-migrations.mjs:70-132`.
- Websuche zu pg_cron auf Supabase. Nur Ergebnisseiten, keine Volltexte. Alle Aussagen daraus sind als „zitiert nach Suchergebnis, ungeprüft“ gekennzeichnet:
  - [Supabase KB: Revoking privileges on Storage, pg_cron, Vault … has no effect](https://supabase.com/kb/troubleshooting/revoking-privileges-on-storage-pg_cron-vault-and-extension-objects-has-no-effect-916576)
  - [Supabase Cron Install](https://supabase.com/docs/guides/cron/install)
  - [supabase/supabase Issue #28966](https://github.com/supabase/supabase/issues/28966)
  - [supabase/supautils](https://github.com/supabase/supautils)
  - [Postgres as a CRON Server](https://supabase.com/blog/postgres-as-a-cron-server)

Not checked:
- Ob pg_cron lokal in `shared_preload_libraries` steht. Lokale Datenbank laut Brief tabu.
- Welche pg_cron-Version lokal und auf dem echten Projekt läuft.
- Ob der SQL-Editor ein ausdrückliches `rollback` ausführt (D3).
- Ob es Zeilen gibt, wie sie D1 beschreibt. Das ist eine Vermutung; die Abfrage in D1 klärt es.

Blocked tool calls: none

---

## Hinweise an den Lead
- **Vorgeschlagene Beads** (Tracker-Schreiben ist Sache des Leads):
  - (a) F2 `vbg_consents` schreibbar für Betreuer, Klasse a, `domain:betreuung`, `Files: supabase/migrations/0091_vbg_consent.sql, src/app/admin/progress/vbg/consent-actions.ts, src/lib/vbgConsent.ts`, Size M;
  - (b) Physio-Schreibwege über `can_coach_player` und `set_player_*`, falls HG sie nicht in ath-cs5 nimmt, Klasse a, Size M;
  - (c) D1, falls HG es nicht in ath-dh4 nimmt.
- **Liegen gelassen in Scratch:** `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-plan-b/critical/policies.mjs` (Abspiel-Skript, von mir angelegt). Im Worktree nichts geändert.
