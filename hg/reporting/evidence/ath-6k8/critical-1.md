## Critical review — ath-6k8
Reviewing: diff at 83fd00c (`git show HEAD`, Zweig review/ath-6k8-crit), depth deep, round 1
Verdict: concerns

Kurz: Die Migration hält an jedem Punkt der Liste. Die Tabelle des Plans stimmt mit jedem Schreiber der App überein, und niemand verliert etwas, was eine Server-Aktion anbietet, auch nicht beim Import und am Kiosk. `can_enter_player` und `can_edit_player_meta` geben nie null zurück. Außer den 9 Regeln und den zwei `set_player_*` liest niemand die beiden Funktionen. `injury_events` hat keinen Schreiber mehr und wird gelesen wie vorher. Vorprüfung, Selbstprüfung, Rückweg und die Zeilen 0161 und 0165 in Schritt 1 habe ich in eigenen zurückgerollten Ketten nachgemessen, mit demselben Ergebnis wie im Bericht. Offen sind zwei h-Befunde im eigenen Diff. Der wichtigere betrifft Abschnitt 10 von `angriffe.mjs`: 8 Proben des fremden Athletiktrainers messen die Leseregel und nicht die Schreibregel, und der Kopf des Abschnitts sagt das Gegenteil (F1).

Findings:
  - `scripts/sicherheit/angriffe.mjs:775` mit `:783-785` (Proben) und `:701-704` (Kopf) — Problem: Beim Konto „Athletiktrainer einer anderen Mannschaft“ (`fremdAT`) können die 8 Proben „aendern“ und „loeschen“ auf allen vier Tabellen nicht über die Schreibregel rot werden. Das Konto sieht die Probezeile nicht: `lesbare_spieler()` bzw. `can_view_player` hängt wie die Schreibregel an `coaches_team`. Deshalb trifft `update … where id=R` bzw. `delete … where id=R` 0 Zeilen, ganz gleich, was die Schreibregel sagt, und `angriff()` zählt 0 als „abgewehrt“. Der Kopf (701-704) behauptet aber: „Ohne sie blieben Fassungen gruen, die beim Athletiktrainer nur die Rolle fragen, in can_enter_player wie in can_edit_player_meta“. Für `can_enter_player` stimmt das nur bei den 3 Anlege-Proben. Dass M5 nur 3 von 9 Proben rot färbte, steht allein in der Mutanten-Tabelle des storage-Berichts. In `angriffe.mjs`, in seiner Ausgabe und in `erwartung-vor-0165.md` (Vorhersage 9) steht es nicht. In Abschnitt 10 gibt es keine weiteren solchen Proben: Physio, beide Trainer, Athletiktrainer und Admin lesen ihre Zielzeile. Das zeigen K2 und K5 (rot für Physio und Trainer über `staff_teams`) sowie M1 und M7 von storage (rot für Trainer, Athletiktrainer und Admin). · Trigger: eine spätere Fassung von `can_enter_player`, deren Zweig für den Athletiktrainer zum Ändern und Löschen die Mannschaft nicht mehr fragt (oder eine zusätzliche Regel `for update/delete using (true)`); Abschnitt 10 bleibt dann bei diesem Konto grün. Gemessen mit K5. · Fix: Ändern und Löschen beim fremden Athletiktrainer so wie in Abschnitt 11 (`aendereNotiz`, Kommentar `:826-832`): ohne WHERE auf einen Merkwert setzen bzw. löschen, danach als postgres nur die Probezeile zurücklesen (geändert/noch da). Ein UPDATE oder DELETE ohne WHERE fragt nur die Schreibregel, nicht die Leseregel. Danach muss M5 9 Proben rot färben. Die kleinere Lösung: die 8 Proben als „(Zeile unsichtbar: misst die Leseregel)“ benennen und den Kopf auf „anlegen und Stammdaten“ verengen. Die Vorhersage in `erwartung-vor-0165.md` bleibt, wie sie war (Beleg D), und bekommt einen Nachtrag. · Owner: storage · Class: h — eine Kontrolle dieser Aufgabe ist schwächer, als ihr Kopf behauptet; erreichbar ist nichts (0165 selbst ist richtig, das zeigen die Anlege-Proben, K5 und die Lesemengen). · In diff: yes
  - `docs/grosses-update.md`, Übersicht, Zeile 0165, Spalte „Daten“: „nein, nur Regeln und drei Funktionen, eine neu“ — Problem: Es sind vier Funktionen: `can_enter_player`, `set_player_position` und `set_player_meta` werden ersetzt, `can_edit_player_meta` kommt neu dazu. Wörtlich gelesen hieße „drei, eine neu“: zwei ersetzt, eine neu. · Trigger: HG vergleicht die Übersicht mit 0165-C (vier Funktionen). · Fix: „nein, nur Regeln und vier Funktionen, eine davon neu“. · Owner: storage (Fahrplan) oder docs · Class: h — Wortlaut, eine Zahl als Zusage. · In diff: yes

Mittragen, schon von storage als Befund vorgeschlagen (nicht doppelt anlegen):
  - (h) Die Sätze im Rumpf von `set_player_position` und `set_player_meta` („dieselbe Berechtigung wie beim Erfassen von Tageswerten“) stimmen seit 0165 nicht mehr. Sie bleiben bewusst wörtlich stehen, wegen der Tauschprobe; was gilt, sagt der Kommentar am Objekt. Gelesen: 0165:437-438 und :479-481.
  - (h) Die Abbruchmeldung des erneuten 0161 nach 0165 nennt „ausserhalb des Repos geaendert?“. Gemessen (K-B1): „0161 abgebrochen: Der Rumpf von set_player_meta (md5 cdcecf4c…) ist weder der aus 0156 noch der aus 0161 (ausserhalb des Repos geaendert?)“. Der Fahrplan erklärt die Meldung im Abschnitt 0161 wörtlich passend.
  - H4 gibt es als Befund schon: ath-w9v (deferred, class:h; HGs Abfrage vom 28.12.: 0 Konten).

Class closed: n/a

Evidence:
- **Liste 1 – Schreiber der App** (gelesen, nicht vom Plan übernommen):
  - Mit dem Nutzer-Client, also hinter RLS:
    - `admin/monitoring/actions.ts:127,190` (`deleteDailyLoad`, `saveDailyLoads`: `requireManager` + `darfAthlet`/`darfAthleten`);
    - `tageswerte-actions.ts:41,100,192` (Kiosk: `speichereKioskEintrag`, `uebernehmeDauerFuerAlle`, `setzeEinheitFuerAlle`: `requireManager` + `darfAthlet`/`darfTeam`, Sitzung des Betreuers);
    - `cmj/actions.ts:38,83` und `submax/actions.ts:32,68` (`requireManager` + `darfAthlet`);
    - Import `import-actions.ts:60` (`requireManagerWrite`, also Admin oder Athletiktrainer, + `teamAbsageFuer` → `darfTeam`; schreibt `cmj_tests`);
    - `rpe-actions.ts:62,83` (`setTageswert`: `requireManagerWrite` + `darfAthlet`; `TABELLE` in `src/lib/monitoring/tageswerte.ts:194` nennt nur `daily_loads`, `training_sessions` und `topup_runs`);
    - `hub/actions.ts:473,510` (`setPlayerBirthdate` → `set_player_meta`, `requireAthleticTrainer`, Ziel vorher `.eq("role","player")`);
    - `admin/analyse/einrichtung/actions.ts:155,165` (`savePlayerPositions` → `set_player_position`, `requireAthleticTrainer`, keine eigene Mannschaftsprüfung; die Datenbank ist die einzige Grenze).
  - Gegen 0165 gehalten:
    - Trainer: `darfTeam` vergleicht `profil.team_id === teamId` (teamZugangServer.ts:43-44), 0165 vergleicht `me.team_id = pl.team_id`.
    - Admin: `darfAthlet` gibt true, 0165 hat den Admin-Zweig.
    - Athletiktrainer: In App und Datenbank zählt `staff_teams`; der `team_id`-Zweig bleibt, wie bisher, nur in der App (H4, ath-w9v).
    - Stammdaten: In 0161 hieß das für den Athletiktrainer `coaches_team(pl.team_id)`, in 0165 heißt es `is_athletic_trainer()` + `can_manage_player` → `can_plan_team` (Athletiktrainer mit `staff_teams`-Zeile). Das ist dieselbe Menge, eingeschränkt auf Athleten als Ziel.
    - Niemand verliert etwas, was die App anbietet.
  - **Mit dem Dienstzugang, von 0165 nicht betroffen:** `training/acwr/actions.ts` (Selbsterfassung des Athleten, `createAdminClient` :44, :116, :172, :236, :293, :311, :346), `training/profil/actions.ts:27` (eigene Größe), `admin/players/actions.ts` und `admin/players/import-actions.ts` (Anlegen mit Geburtsdatum und Position), `hub/actions.ts:416-436` (Anlegen, laut Planprüfung), `scripts/seed-demo.mjs`, `scripts/seed_monitoring_demo.sql` (postgres).
  - `e1rmNachTausch.ts` schreibt `training_logs`/`training_notes`, nicht die vier Tabellen.
  - In der Datenbank schreiben nur `handle_new_user`, `set_player_position` und `set_player_meta` in `profiles` oder in die vier Tabellen (Regex über alle `pg_proc` außer den Systemschemata, `merge`/`truncate` eingeschlossen). `authenticated` hat kein UPDATE auf `profiles.position/birthdate/height_cm` (gemessen mit `has_column_privilege`).
- **Liste 2 – die beiden Funktionen:**
  - Rümpfe gelesen: 0165:381-399 und :407-418.
  - Helfer gelesen (`coaches_team`, `can_coach_player`, `can_manage_player`, `can_plan_team`, `is_athletic_trainer`, `is_strict_admin`, `lesbare_spieler`, `betreute_spieler`).
  - Nie null: nur `exists` und `and` über drei `exists`-Funktionen; storage hat 11 Fälle gemessen, darunter ein Ziel null und ein fehlendes Profil.
  - Leser in der Datenbank (`pg_depend`, Regeln, `prosrc`, Sichten): genau 12 Abhängigkeiten auf 9 Regeln, dazu `set_player_meta` und `set_player_position`. Keine Leseregel, keine Sicht, keine weitere Funktion.
  - Im Repo nennen sie außerdem nur Kommentare (0158, 0164), `rueckweg/0153` (Prüfung auf Vorhandensein), `rueckweg/0161`, `rueckweg/0165`, `test-migrations.mjs`, Fahrplan und Doku.
  - `node scripts/test-migrations.mjs`: „OK – 446 Pruefungen gruen (163 Migrationen)“. Der neue Name in `PRUEF_GRUND` schwächt nichts: `can_edit_player_meta` fragt selbst `can_manage_player`.
- **Liste 3 – `injury_events`:**
  - Live-Katalog: eine Regel (`injury_events_select`, `can_view_player`), RLS an, kein Trigger, keine Funktion nennt die Tabelle, keine Sicht.
  - Fremdschlüssel `player_id` → `profiles` mit `on delete cascade`; Fremdschlüsselaktionen umgehen RLS, das ist unverändert.
  - In `src` nur der Leser `validierung/page.tsx:84`; sonst nennen die Tabelle nur Saat- und Prüfskripte.
  - Lesen gemessen: Kette C, eine Transaktion. Je Konto (86 Profile) × 4 Tabellen sichtbare Zeilen als `authenticated`, nach 0165 und nach dem Rückweg 0165: „344 Mengen, Summe 6700“ beide Male, **0 Abweichungen**.
  - Ein Athlet sieht in der Summe 439 `daily_loads`, genau so viele wie der eine Admin; das belegt, dass die Messung wirklich unter RLS lief.
  - Im Stand 0064 ist `can_coach_player` ⊆ `can_view_player` (Rümpfe gelesen); das Wegnehmen von `injury_events_write` (`for all`) ändert also auch dort kein Lesen.
- **Liste 4 – Abschnitt 10, Mutation:**
  - Grundlage ist eine Kopie von `angriffe.mjs` im Scratch, gebaut mit `kopie10.mjs`, Ersetzung je genau einmal, keine Ausgabe des Inhalts. Die Mutante läuft in jeder Probe von Abschnitt 10 in der Transaktion der Probe und wird mit ihr zurückgerollt (`--mutante` von `angriffe.mjs` wirkt nur in Abschnitt 11).
  - Die Kopie ohne Mutante: „OK – 741 Proben“ (`m10-basis.txt`).
  - Eigene Mutanten, jede mit Vorhersage vor dem Lauf, alle getroffen:

    | Mutante | vorhergesagt | gemessen | rot |
    |---|---|---|---|
    | K1 `can_enter_player` ohne Admin | 9 | 9 | Admin, 3 Tabellen × 3 Wege, „KAPUTT“ |
    | K2 Physio über `coaches_team` zurück | 9 | 9 | Physio, 3 × 3, „OFFEN“ |
    | K3 Stammdaten = Athlet ∧ `can_enter_player` | 4 | 4 | Trainer (`team_id`) und Admin, je 2 |
    | K4 nur `injury_events_insert` aus 0161 zurück | 3 | 3 | Trainer (`team_id`), Athletiktrainer, Admin: anlegen |
    | K5 `daily_loads` update/delete `using (true)` | 4 rot, fremdAT grün | 4 rot, fremdAT „abgewehrt“ | Physio und Trainer (`staff_teams`): ändern und löschen |

  - K5 belegt F1: Selbst eine Schreibregel für jeden lässt „Athletiktrainer einer anderen Mannschaft: daily_loads aendern/loeschen“ grün (`m10-K5.txt:441-442`).
  - Direkt gemessen (`sicht-fremdAT.sql`, zurückgerollt): Ein Athletiktrainer ohne seine Zuordnung, mit 4 übrigen, sieht die Probezeile in allen vier Tabellen nicht (je 0). postgres sieht sie (1).
  - Die rote Probe ist jedes Mal die gemeinte; gelesen in der Ausgabe, nicht nur am Exitcode.
  - Sollzahlen mit Node nachgerechnet: 85 Proben, 56 Angriffe, 29 erlaubt, am Stand 0161 28 rot, wie im Kopf und im Bericht.
- **Liste 5 – Vorprüfung, Selbstprüfung, Rückweg:**
  - Kette A, eine Transaktion, Dateien wörtlich, nur `begin;`/`commit;` entfernt und geprüft:
    1. Stand 0165: Schritt 1 0161 t, 0165 t.
    2. Rückweg 0165: 0161 t, 0165 f. Der Trainer setzt die Position eines eigenen Athleten: 1 (offen wie nach 0161).
    3. 0165 („vorher wie 0161“, viermal): t/t, dieselbe Probe 0.
    4. Erneutes 0115: f/f, die Probe 1 (die Lücke ist wirklich offen).
    5. 0165 („set_player_position vorher wie 0115 (mit can_coach_player)“, die anderen „zweiter Lauf“): t/t, die Probe 0.
  - B1/B2: Nach 0165 brechen ein erneutes 0161 und der Rückweg 0161 ab. Die Meldungen sind wörtlich die, die der Fahrplan zitiert.
  - Echte Datenbank (Vermutung, ich kann sie nicht prüfen): 0165 läuft dort erst nach 0155, 0156, 0160, 0161 und 0164, und dieselben Rumpf-md5 von 0115 und 0156 prüft schon 0161. Neue Bedingungen, die 0161 nicht schon stellt, sind nur:
    - kein Trigger auf den vier Tabellen;
    - keine Funktion schreibt `injury_events`.
  - Beides ist lokal leer, und das Schema kommt aus denselben Migrationen.
  - 0162 und 0163 (storage-Kopien `pz720-*.sql`, gelesen) nennen weder `can_coach_player` noch `can_enter_player` noch `injury_events` und legen keine Regel auf den vier Tabellen an. Sie stoßen sich an keiner Selbstprüfung von 0165.
  - Dass ein falscher Stand durchgeht, habe ich nicht gefunden. Gemischte Stände (Messwert-Funktion 0165, Stammdaten-Funktion 0161) entstehen durch keine Datei im Repo, weil Migration und Rückweg je eine Transaktion sind.
  - Rechte: Die Vorprüfung verlangt EXECUTE für `authenticated` und keines für PUBLIC/`anon`. `service_role` auf `can_enter_player` gibt 0161:342 selbst; das grant in 0165 ändert die Rechteliste also nicht, und Selbstprüfung 1 bricht deshalb nicht ab.
- **Liste 6 – `docs/grosses-update.md`:**
  - Abfragen wörtlich aus dem Dokument gezogen (`abfragen-ziehen.mjs`) und lokal zurückgerollt gelaufen:
    - `schritt-1`: 31 Zeilen, alle t (Stand 0165);
    - `0165-regeln`: 13 Zeilen, Inhalt wie in 0165-C;
    - `0161-regeln`: 12 Zeilen mit dreimal „fragt keine von beiden“, wie im Hinweis unter 0161-C;
    - `0165-einordnung`: `0|1|1|12`, wie angegeben;
    - `0165`: keine Zeile.
  - Gezählt: 31 Zeilen im Block (Zeilen 209-239). Erwartung für die echte Datenbank: 9 t (0137-0141, 0143, 0144, 0148, 0150), 22 f, gleich der Aufzählung.
  - 24 Migrationen = 0133-0165 (33) − 7 von `main` − 0162, 0163. 0162/0163 fehlen in Schritt 1 ohne Fehler (`test-migrations` grün).
  - Zeile 0161 neu: true nach 0161 und nach 0165 und nach dem Rückweg 0165 (Kette A); false nach erneutem 0115 (Kette A) und ohne `can_enter_player` (Rückweg 0161).
  - Den erneuten Teil von 0064 habe ich gelesen, nicht gemessen: `injury_events_write` hat Befehl ALL und nennt `can_coach_player`, das fängt die Bedingung „keine Schreibregel außer `injury_notes_insert` mit `can_coach_player`“.
  - Rückweg-Paare: 5 + 5 = 10, gezählt.
  - SQL in Migration und Dokument verglichen: Die Abfragen `0165` und `0165-einordnung` sind dieselben wie im Kopf der Migration. Die md5 in Schritt 1 und in `0165-regeln` sind dieselben wie in den Konstanten der Migration.
  - Ein Satz stimmt nicht (F2). Den Satz „Rechte-Matrix 297 Abweichungen“ habe ich nicht nachgemessen.
- **Beads:** Den Befund H4 gibt es als ath-w9v.
- **Repo und Datenbank unverändert:**
  - `git status --untracked-files=all --short`: keine Ausgabe; `git diff --exit-code`: Exit 0, keine Ausgabe.
  - Lokale Datenbank danach: `0165-regeln` wie oben.
  - Probezeilen mit Datum 2001: je 0. `position`/`height_cm` der Probe: 0. `staff_teams` 10, `injury_events` 12, keine Regel `zz_%`.
- **Artefakte** (Scratch `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-6k8-crit/critical/`):
  - Skripte: `kopie10.mjs`, `abfragen-ziehen.mjs`, `kette-bauen.mjs`;
  - Mutanten `mut/K1.sql` … `mut/K5.sql` mit Ausgaben `m10-K1.txt` … `m10-K5.txt` und `m10-basis.txt`;
  - Ketten und Abfragen: `kette-A.sql/.txt`, `kette-B1.sql`, `kette-B2.sql`, `kette-C.sql/.txt`, `sicht-fremdAT.sql`, `lesen-zaehlen.sql`, `stamm-probe.sql`, `abfrage-*.sql`;
  - Diffs: `diff-fahrplan.txt`, `diff-angriffe-u0.txt`.
  - Hinweis an den Lead: `angriffe-m10.mjs` ist eine Kopie von `angriffe.mjs` mit dessen Kopf (lokale Demo-Zugangsdaten). Sie gehört nicht in die Records; bitte beim Aufräumen löschen. Ich lösche keine Scratch-Dateien.

Not checked:
- `check.mjs`, `tsc`, `next build`, `pruefe.mjs` (Auftrag). Gerät und Browser: kein Weg der App ändert sich, das belegen die Erlaubt-Proben, nicht ein Klick.
- `messwerte-rechte.mjs` und die 297 erwarteten Abweichungen habe ich nicht nachgemessen, nur den geänderten Kopf gelesen. Ob dort Schreibproben aus demselben Grund wie in F1 nicht rot werden können (Zeile unsichtbar), habe ich nicht geprüft.
- Der vollständige Ablauf des großen Updates in Fahrplan-Reihenfolge von `main` aus; die Ketten K6 (erneutes 0146), K7 (Teil von 0064) und K8 (Paar 0165/0155) von storage habe ich gelesen, nicht wiederholt.
- Laufzeit (die Zahlen von storage nicht nachgemessen; sie gelten ohnehin nur lokal).
- Außerhalb der Liste, nur bemerkt und nicht verfolgt: `authenticated` hat INSERT auf alle Spalten von `profiles`, und `profiles_insert` lässt den Admin anlegen. Der Admin könnte also über die Schnittstelle ein Profil mit Position und Geburtsdatum anlegen. Das bietet ihm die App beim Anlegen von Athleten (über den Dienstzugang) ohnehin an; es ist vorbestehend und nicht Teil von 0165.
- TRUNCATE (ath-88g), wie in Migration und Plan ausgenommen.

Blocked tool calls:
- `grep -nE "^import|readFileSync\(|new URL|__dirname|process\.cwd" scripts/sicherheit/angriffe.mjs` → Kein Wächter hat den Aufruf abgelehnt, aber seine Ausgabe enthielt ein Zugangsdatum (eine Verbindungs-URL mit Passwort, aus dem Kopf der Datei, Zeile < 40). Der Wächter hat es nach dem Aufruf gemeldet. → Nicht wiederholt, nicht zitiert, nicht verwendet. Danach habe ich `angriffe.mjs` nur noch mit Read ab Zeile 40 gelesen und für die Kopie mit einem Skript bearbeitet, das nur Trefferzahlen ausgibt.
- Sonst keine.
