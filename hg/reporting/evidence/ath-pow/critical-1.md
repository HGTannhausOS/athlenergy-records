## Critical review — ath-pow
Reviewing: diff `a224d2f...cf5b17a` (review/ath-pow-crit), depth deep, round 1
Verdict: concerns

Kurz: 0161 hält. Nach der Migration hat der Physio keinen Schreibweg mehr auf Daten, die die App ihm nicht anbietet, abgesehen von Zeilen mit seiner eigenen ID. Was die App ihm anbietet, bleibt offen. Beide Funktionsrümpfe sind bis auf den einen Namen gleich ihrer letzten Fassung: md5 mit Node nachgerechnet, die Konstanten in 0161 stimmen. Durch die Teilung von `injury_events_write` verliert niemand das Lesen. Die Proben in `angriffe.mjs` können in beide Richtungen rot werden, die Mutanten von storage belegen das. Offen ist ein Punkt im Fahrplan (F1, Klasse b, im Diff): Von den drei stillen Wegen, die 0161 aufheben, hält der Fahrplan den Rückweg 0153 nur durch einen Satz zur Reihenfolge auf. Der Einleitungssatz von 2.6 behauptet dazu das Gegenteil („die Datei bricht ohne Änderung ab“), und an den Stellen, an denen HG den Rückweg 0153 nachschlägt, steht nichts dazu.

Findings:
  - `docs/grosses-update.md:494-495` (Einleitung 2.6), `:539` (Zeile Rückweg 0153), `:1052-1062` (Abschnitt „0153“, Rückweg), `:542` und `:1365-1368` (0156); dazu `supabase/rueckweg/0153_rueckweg.sql:1-41` (ohne Vorprüfung, nicht im Diff)
    · Problem: 2.6 sagt „Sieben Paare haben eine feste Reihenfolge, und die Datei bricht ohne Änderung ab, wenn sie nicht stimmt“. Für das neue Paar „erst Rückweg 0161, dann Rückweg 0153“ ist das falsch. Der Rückweg 0153 läuft nach 0161 durch, legt `daily_loads_write`, `cmj_write` und `submax_write` als `for all` mit `can_coach_player` wieder an und gibt dem Physio neun Schreibwege zurück, ohne jede Meldung. Das bestätigt die eigene Kette K6a von storage, und die Datei hat keine Vorprüfung (Zeilen 31-36: `drop policy if exists …` für die geteilten Regeln, dann `create policy … for all`). Der Unterpunkt in 2.6 (:513-518) sagt das zwar richtig. Die Tabellenzeile des Rückwegs 0153 nennt aber weiter „Setzt voraus: –, verloren: nichts“, und der Abschnitt „0153 → Rückweg, falls etwas nicht stimmt“ erwähnt 0161 nicht. Genau dort schlägt HG nach, wenn er 0153 zurücknehmen will. Dasselbe gilt kleiner für 0156: Ihre Zeile (:542) und ihr Abschnitt (:1366, „nach jedem erneuten 0146 oder 0122 noch einmal“) sagen nicht, dass danach auch 0161 noch einmal laufen muss und dass ihr Rückweg nach 0161 abbricht.
    · Zu den drei stillen Wegen: Erneutes 0115 und erneutes 0122 kommen im Fahrplan nirgends als Schritt vor (grep: nur Hinweise). Schritt 1, Zeile 0161, zeigt beide nachher als false (K2, K3a/b). Der Rückweg 0153 steht als Notfallweg im Fahrplan. Er wird nur durch die Reihenfolge aufgehalten, also nicht vor dem Schaden. Schritt 1 zeigt ihn erst danach als false (K6a). Die Zeile 0161 in Schritt 1 deckt alle drei ab; das habe ich an der Abfrage nachgelesen: `not exists` über alle Schreibregeln mit `can_coach_player(` außer `injury_notes_insert`, `cmd <> 'SELECT'`, also auch `ALL`, und beide Funktionsrümpfe ohne `can_coach_player`.
    · Trigger: Nach dem großen Update stimmt etwas mit 0153 nicht. HG folgt dem Abschnitt „0153“ oder verlässt sich auf den Einleitungssatz von 2.6 und spielt `0153_rueckweg.sql` vor `0161_rueckweg.sql` ein. Bis 0153 und 0161 wieder laufen, schreibt der Physio Tageswerte, CMJ- und Submax-Tests.
    · Fix, die kleinste wirksame Änderung: In `supabase/rueckweg/0153_rueckweg.sql` direkt nach `begin`/`lock_timeout` eine Vorprüfung, die abbricht, wenn `to_regprocedure('public.can_enter_player(uuid)') is not null` („Erst Rückweg 0161, dann dieser“). Dann stimmt der Einleitungssatz von 2.6. Der geprobte Ausweg (0153 erneut, Rückweg 0161, Rückweg 0153) läuft weiter, weil `can_enter_player` beim letzten Schritt schon weg ist. Zusätzlich im Fahrplan: Zeile Rückweg 0153 → „Setzt voraus: Rückweg 0161 (wenn eingespielt)“; im Abschnitt „0153“ derselbe Satz; Zeile und Abschnitt 0156 → „Rückweg 0161 vorher; nach erneutem 0122 + 0156 auch 0161 noch einmal“. Ohne die Vorprüfung muss der Einleitungssatz von 2.6 „sechs davon brechen ab, beim Paar 0161/0153 nicht“ heißen. Die Vorprüfung trägt Size S und ist danach lokal im Rückweg-Paar zu proben, wie bei K6.
    · Owner: storage (Rückweg 0153, Fahrplan laut Brief storage) · Class: b — Das große Update ist der nächste geplante Schritt auf der echten Datenbank und enthält den Rückweg 0153 als Notfallweg. Folgt HG dort dem Abschnitt „0153“ oder dem Einleitungssatz, schreibt der Physio wieder, ohne dass eine Meldung erscheint. · In diff: yes (Fahrplan); die Rückweg-Datei 0153 liegt außerhalb und deckt sich mit storage-Befundvorschlag 3.

  - `supabase/migrations/0161_physio_traegt_nicht_ein.sql:325-337`, Aufrufer `src/app/admin/monitoring/import-actions.ts:105` (CMJ-Import, ein upsert über alle Zeilen), `src/app/admin/monitoring/tageswerte-actions.ts:126` (Kader-upsert), `src/app/admin/monitoring/actions.ts:207` (je Athlet ein upsert in einer Schleife)
    · Problem: Je geschriebener Zeile wird `can_enter_player` bis zu dreimal ausgewertet: bei upsert mit Konflikt für insert WITH CHECK, update USING und update WITH CHECK. Jede Auswertung liest einmal mehr `profiles`; als security definer wird die Funktion nicht eingebettet. storage hat gemessen: +2,704 ms auf 16 Zeilen, also 0,169 ms je Zeile (frische Verbindung: 0,222 ms; mit Node gerechnet). Der größte Schreiber ist der CMJ-Import. Bei 200 Zeilen sind das linear hochgerechnet +34 bis +44 ms, bei 1 000 Zeilen +169 bis +222 ms. Das ist lokal und linear hochgerechnet, nicht gemessen; über die echte Datenbank sagt es nichts. Andere Seiten oder Importe, die viele Zeilen über diese Regeln schreiben, gibt es nicht: grep über `src`. Die Selbsterfassung der Athleten schreibt mit dem Dienstzugang.
    · Trigger: großer CMJ-Import.
    · Fix: wie storage-Befundvorschlag 1. Messen, bevor gebaut wird.
    · Owner: storage · Class: h — kein Fehler, eine Laufzeitfrage im Bereich von Millisekunden; keine geplante Funktion baut darauf. · In diff: yes (in der Aufgabe nicht nötig; als Ledger-Eintrag führen).

  - `scripts/sicherheit/angriffe.mjs:762-768` (Leseprobe Abschnitt 10) — outside the list nur zur Stärke
    · Problem: „Physio liest gleich viel“ vergleicht mit einer Sollmenge, die die Probe selbst aufschreibt: eigene Zeilen plus Athleten seiner `staff_teams`-Mannschaften. Verglichen wird also nicht mit dem gemessenen Stand vor 0161. Würde `lesbare_spieler()` für den Physio künftig absichtlich etwas mehr liefern, etwa Freunde, wird die Probe rot, obwohl 0161 nichts verschuldet hat. Dass 0161 niemandem das Lesen nimmt, belegt ohnehin die Rechte-Matrix von storage: 544 Lesemengen, 0 Abweichungen, über alle Konten.
    · Fix: keiner nötig; höchstens den Kommentar auf „Sollmenge nach Definition“ schärfen.
    · Owner: storage · Class: h — Wortlaut einer Probe, die heute richtig misst. · In diff: yes.

  - `supabase/migrations/0161_physio_traegt_nicht_ein.sql` (Tabellenrechte der vier Tabellen) — outside the list, vorbestehend
    · Problem: `authenticated` hat TRUNCATE auf `daily_loads`, `cmj_tests`, `submax_hr_tests` und `injury_events`, und RLS gilt für TRUNCATE nicht (storage-Befundvorschlag 4). Über die Schnittstelle ist das nicht erreichbar: PostgREST kennt kein TRUNCATE, und keine Funktion in `public` führt TRUNCATE aus. grep `truncate` in den Rümpfen der Definer-Funktionen: keiner, Skript `funcs.mjs`.
    · Fix: eigener Befund, gemeinsam mit den übrigen Tabellen.
    · Owner: storage · Class: h — heute über keinen Weg der App oder der Schnittstelle erreichbar. · In diff: no.

Class closed: n/a

Evidence:
- **Regelstand selbst abgeleitet:** `node …/evidence/ath-cs5/policies.mjs supabase/migrations 9999 all` gibt nach Wiedergabe aller 161 Migrationen jede Regel in letzter Fassung aus. Davon habe ich alle Zeilen mit Befehl ≠ select gelesen. Funktionen: eigenes Skript `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pow-crit/critical/funcs.mjs`, letzte Fassung je Funktion, `security definer` und schreibend. Es fand 6: `cycle_freigaben_aufraeumen` (Trigger), `handle_new_user` (Trigger), `set_player_meta` und `set_player_position` (beide 0161, `can_enter_player`), `setze_tageswerte_einrichtung` (0158, `can_plan_team`) und `vbg_purge_consent_proof` (0159). `is_staff` gibt es nicht (grep: 0 Treffer). Eine Rollenliste mit `physio` steht nur in 0133/0141 (Zyklus: Triggerfunktion und Lesehelfer) und in 0139:166 (`handle_new_user`, Trigger). Sichten, Regeln (`create rule`) und `storage.objects`-Regeln: grep, 0 Treffer.
- **Schreibwege eines Physios** (Rolle `physio`, `staff_teams`-Zeilen, `team_id` null), Stand nach 0161:

| Objekt | Weg (Helfer) | Bietet die App es an? | Stand |
|---|---|---|---|
| `daily_loads`, `cmj_tests`, `submax_hr_tests` insert/update/delete | `can_enter_player` (0161) | nein (`requireManager`, `tageswerte-actions.ts:41,100,164,192`, `cmj/actions.ts:38,83`, `submax/actions.ts:32,68`, `import-actions.ts:60`) | zu |
| `injury_events` insert/update/delete | `can_enter_player` (0161) | nein (kein Schreiber in `src`) | zu |
| `set_player_position`, `set_player_meta` | `can_enter_player` (0161) | nein (`requireAthleticTrainer`, `einrichtung/actions.ts:155/165`, `hub/actions.ts:473/510`) | zu |
| `injury_notes_insert` | `can_coach_player` | ja, `akte/actions.ts:353` | offen, angeboten |
| `injury_notes_update`, `injuries`, `injury_phases`, `injury_history`, `injury_todos`, `physio_sessions`, `physio_recommendations`, `anamnesis_records`, `rehab_goals`, `rehab_plan_items`, `rehab_plan_checks`, `rehab_test_results`, `pain_reports` insert/update | `can_treat_player` (= `coaches_team` des Athleten) | ja, `akte/actions.ts:118,139,178,224,252,257,294,327,380,408,440,465-485,606,636,659-687,703,725,746-788,808-851,885,921` | offen, angeboten |
| `akte_access_log_insert` | `actor_id = auth.uid()` und `can_view_player` | ja, `akte/actions.ts:40` (Protokoll) | offen, angeboten |
| `physio_appt_insert` (Physio-Zweig) | `physio_id = auth.uid()` und `coaches_team(team_id)` und `can_view_player(player_id)` | ja, `physio/termine/actions.ts:231,276` | offen, angeboten |
| `physio_appt_update/delete` | `physio_id = auth.uid()`; Beteiligte fest durch Trigger `physio_appt_fest` (0139:184-204) | ja, `termine/actions.ts:318` (Status), `:366` | offen, angeboten; Athlet und Mannschaft nicht umhängbar |
| `physio_rules_write`, `physio_ex_write` | `physio_id = auth.uid()`, WITH CHECK `coaches_team(team_id)` | ja, `termine/actions.ts:78-193` | offen, angeboten |
| `anamnesis_templates_write`, `rehab_test_defs_write` | Eigentümer, `not is_standard` | ja, `akte/actions.ts:501-538,562-583` | offen, angeboten |
| `consent_records_insert` | `profile_id = auth.uid()` | ja (Zustimmung Physio) | offen, angeboten |
| `profiles_update` | eigene Zeile, Spaltenrecht nur `must_change_password`, `consent_accepted_at` (0139:54-65) | ja | offen, angeboten |
| `topup_runs`, `warmup_completions` | `is_admin()` (admin, trainer) und `can_view_player` | — | zu |
| alles über `can_manage_player`/`can_plan_team` (Pläne, Tage, Übungen, Diagnostik, `load_entries`, Gruppen, Spieltage, Berichte, GPS, Monitoring-Einstellungen) | 0158 | — | zu |
| `vbg_consents`, `vbg_export_log` | keine Schreibregel, kein Schreibrecht (0160:249-264) | Anfordern/Widerrufen über den Dienstzugang nach den Prüfungen (`consent-actions.ts:117,201`) | zu für die Schnittstelle |
| eigene Zeilen (`player_id`/`owner_id` = `auth.uid()`: Zyklus, HRV, Wellness, Training, Hub, Freunde) | eigene ID | — | offen, nur über sich selbst, harmlos |
| `setze_tageswerte_einrichtung` | `can_plan_team` + Rolle trainer (0158) | — | zu |
| `vbg_purge_consent_proof`, Triggerfunktionen | kein EXECUTE für authenticated bzw. nicht direkt aufrufbar | — | zu |

  Ergebnis: Kein Schreibweg bleibt offen, den die App dem Physio nicht anbietet. Was angeboten ist, bleibt: Akte, Notizen, Behandlungen, Termine, Return-to-Play über `injuries`/`injury_phases` (`akte/actions.ts:224-257`) und Einwilligungsanfragen über den Dienstzugang, von RLS unberührt.
- **Wer verliert etwas:** Nach den Definitionen (0015:34-88, 0161:325-337) behalten Trainer über `team_id`, Trainer über `staff_teams` (H1), Athletiktrainer mit Zuordnung und Admin alles: `coaches_team` → `is_strict_admin`, auch bei einem Athleten ohne Mannschaft. Es verlieren nur der Physio und ein `player` mit `staff_teams`-Zeile. Der Athletiktrainer nur mit `team_id` hatte das Recht nie (H4). Die Positivliste ist gleich `MANAGER_ROLES` (`src/lib/auth.ts:84`, gelesen). Code-Unabhängigkeit stichprobenartig am alten Stand nachgesehen (`git grep 13555e0`): `requireManager`/`requireAthleticTrainer` vor jedem gefundenen Schreiber (`monitoring/actions.ts:126,180`, `cmj/actions.ts:26`, `submax/actions.ts:23`, `einrichtung/actions.ts:155`).
- **`injury_events_write` geteilt:** Ihr USING `can_coach_player` besteht aus zwei Zweigen, und beide stehen wörtlich in `can_view_player` (0015:53-62 gegen 66-79). Die permissive `for all`-Regel gab beim Lesen also nichts über `injury_events_select` hinaus, und niemand verliert Lesen. Für update und delete braucht die Lesesicht keine Erweiterung. Das deckt sich mit der Rechte-Matrix von storage (0 Lesemengen anders). Lesen von `injury_events` wertet keine Schreibfunktion mehr je Zeile aus.
- **Rümpfe:** Skript `rumpf.mjs` im Scratch, md5 gebildet wie 0161 (`btrim` nur Leerzeichen, dann `\s+` → Leerzeichen):
  - `set_player_position` aus 0115 = `b7c9f16048b468ac01b0c3257fdd5b41` = 0161 zurückgetauscht;
  - `set_player_meta` aus 0156 = `a9f348fa986ec0780ba4078b1751f1bc` = 0161 zurückgetauscht;
  - 0122 = `9dd5cf12d453ac50dab77c3369d442a3`; `can_enter_player` = `f203c262eee470a8894de38343e0e12e`.
  - Alle vier Konstanten in 0161 und im Rückweg stimmen. Kopf (Sprache, definer, `search_path`, Rückgabe, Signatur) gegen 0115:26-34 und 0156:237-248 gelesen: gleich. Unterschiedlich ist nur der Name in der Prüfung; die Kommentare im Rumpf sind wortgleich.
- **Vorprüfung, Selbstprüfung, Rückweg** gelesen: 0161:157-320, 490-625; Rückweg 1-347.
  - Ein offen gelassenes Recht fängt die Vorprüfung über die genaue Regelmenge je Tabelle; jede zusätzliche permissive oder restriktive Regel bricht ab.
  - Selbstprüfung 5 sieht jede Schreibregel in `public` mit `can_coach_player(`, auch `ALL`. Selbstprüfung 6 sieht jede volatile Funktion mit `can_coach_player` und fängt damit auch eine liegengebliebene Überladung von `set_player_meta`/`set_player_position`.
  - Ein verlorenes Recht sieht keine der SQL-Prüfungen: Sie prüfen Text, nicht Wirkung. Das decken die 56 Erlaubt-Proben und Mutant M2 ab (28 rot, darunter `set_player_position`/`set_player_meta` für beide Trainerwege; `angriffe-mutante-M2.txt` gelesen).
  - Gemischte Stände (Funktionen „davor“, Tabellen „0161“ und umgekehrt) behandeln beide Dateien je Objekt (K2, K6b).
  - Der Regeltext stammt aus `pg_policies` und ist gegen dieselbe Deparse-Ausgabe geschrieben, die 0153s eigene Selbstprüfung auf der echten Datenbank vorher bestehen muss.
- **Fahrplan:**
  - Jede Abfrage (`0161`, `0161-einordnung`, `0161-regeln`, Zeile 0161 in Schritt 1) gelesen: ohne Platzhalter, nur `select`. Die Kopfabfragen von 0161 sind wortgleich mit 0161-A.
  - Zählungen mit Node nachgerechnet: 22 Migrationen (0133-0161 sind 29, ohne die 7 von `main`); Schritt 1 mit 29 Zeilen, 9 true, 20 false; `0161-regeln` mit 10 + 2 = 12 vorher, 12 + 3 = 15 nachher; 14 Physio-Angriffe (4 × 3 + 2).
  - Die Zahlen aus dem storage-Bericht stimmen: 6 623 − 6 443 = 180 = 4 × 45; 220 = 4 × 55.
- **Proben `angriffe.mjs` Abschnitt 10** (Zeilen 682-775 gelesen, Kopf erst ab Zeile 40):
  - Tabellenproben: Die Zeile entsteht als postgres, `daten()` prüft, dass es etwas zu treffen gibt, Erlaubt verlangt `> 0`, und dieselbe Zeile ist für die Erlaubt-Proben derselben Mannschaft erreichbar.
  - `fn()` liest den Wert vorher (muss 0 sein), filtert den Rückgabewert, liest nach `reset role` als postgres zurück und bricht bei Widerspruch ab.
  - Gegenprobe ohne 0161 (`angriffe-vor-0161.txt`): genau 14 OFFEN, beide Funktionen „(1 Zeilen)“. M1 und M3 je 14 rot, M2 28 rot (Dateien gelesen und gezählt). Jede neue Probe kann also scheitern.
  - Der Trainer-Weg über `staff_teams` misst wirklich den Zweig über `coaches_team`: `sTeam <> tteam`.
- **`node scripts/test-migrations.mjs`:** `OK – 493 Pruefungen gruen (161 Migrationen)`.
- **Mutation:** keine eigene. Der Brief verbietet die lokale Datenbank, und die Kontrollen sind Regeln und Proben gegen die Datenbank. Die Mutanten M1–M3 hat storage live gefahren; ihre Ausgaben habe ich gelesen und gezählt, nicht wiederholt.
- **Repo unverändert:** `git status --untracked-files=all --short` gab nichts aus; HEAD `cf5b17a`.

Not checked:
- Die lokale Datenbank (laut Brief). Für Rechte ist nach `team:conventions` B der Lauf der Beleg, nicht mein Lesen. Belege sind die Läufe von storage (Angriffe, Rechte-Matrix, Ketten K1–K8); deren Ausgabedateien habe ich teilweise gelesen.
- `check.mjs`, `tsc`, `next build` (laut Brief).
- Ein Athlet mit übriggebliebener `staff_teams`-Zeile: nicht geprobt, lokal gibt es keinen. Die Abfrage 0161-A zeigt ihn auf der echten Datenbank.
- Der Stand der echten Datenbank. Jede Aussage dazu wäre eine Vermutung.
- Die Code-Unabhängigkeit am alten Stand 13555e0 nur stichprobenartig. Das Muster deckte `.from(...).delete()` über zwei Zeilen nicht ab.
- `docs/aenderungen.md`, `ARCHITEKTUR.md`, `fehlerarchiv.md`: Sie kommen erst im docs-Durchgang.

Blocked tool calls: none

Befundvorschläge für den Lead (Beads schreibt der Lead):
- F1 oben (Klasse b, im Diff): in der Aufgabe beheben. Am wirksamsten ist die Vorprüfung im Rückweg 0153; dazu die drei Textstellen im Fahrplan. Danach im Rückweg-Paar lokal proben.
- Laufzeit (h, `group:ladezeit`, S): deckt sich mit storage-Vorschlag 1, mit den hochgerechneten Importzahlen von oben.
- TRUNCATE (h, S): deckt sich mit storage-Vorschlag 4; heute nicht erreichbar.
- Storage-Vorschläge 2 (Funktionsblock in `test-migrations.mjs`), 5 und 6 (H1–H3): einverstanden, nichts hinzuzufügen.
