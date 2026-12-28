# Report — ath-a3f (mit ath-d1v)

Plan: `hg/implementation_plan/ath-a3f.md` · Branch: `task/ath-a3f-akte-sperren` (ab d1eba2d) · Gate A: HG 28.12.2026

### Dispatched
- 28.12.2026 storage 1 (ganzer Abschnitt)
- 28.12.2026 critical 1 (deep)

### Specialist reports
## Storage report — ath-a3f (Durchgang 1; ath-d1v und ath-4ln eingefaltet)

Did:
- **`supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql`** (neu, lokal eingespielt, 164 Migrationen, höchste 0166):
  - Auf 15 Tabellen (13 der Akte, dazu `anamnesis_templates` und `rehab_test_defs`) ersetzt sie die `for all`-Regeln durch Regeln je Befehl. Es bleiben nur die Befehle, die `src/app/akte/actions.ts` benutzt; die Schreiber sind im Kopf wörtlich zitiert. Aus 17 Schreibregeln werden 33. `injury_notes_insert` bleibt unverändert.
  - Jede Anlegeregel verlangt, dass der Eintragende er selbst ist: `created_by = (select auth.uid())`, bei der Anamnese `filled_by`.
  - `pain_reports` und `rehab_plan_checks`: Anlegen und Ändern nur `player_id = (select auth.uid())`.
  - `injury_notes_update`: nur Athletiktrainer und Admin, die den Athleten behandeln, mit `read_by = (select auth.uid())`.
  - Vorlagen: Bedingungen wie in 0078, aber Ändern und Löschen nur `not is_standard`.
  - Zweite Schicht:
    - `revoke delete` für `authenticated` auf `injuries`, `injury_phases`, `anamnesis_records`, `physio_recommendations`, `pain_reports`, `rehab_plan_checks`, `injury_notes`.
    - `revoke update on injury_notes`, danach `grant update (read_at, read_by)`.
  - 7 Kommentare an den Regeln, die eine Rolle oder Spalte eingrenzen.
  - Vorprüfung:
    - `can_treat_player`-md5 wie in 0164; anon und PUBLIC ohne Recht; `authenticated` hat, was die App braucht.
    - Je Tabelle ist der Stand „vor“, „nach“ oder „nach plus wieder angelegtes `for all`“ erlaubt; das wieder angelegte `for all` entfernt 0166.
  - Selbstprüfung in 6 Teilen: Regeltexte, alle anderen Regeln, Anzahlen je Befehl, wirksame Rechte, Rechtelisten, keine Auslöser oder Funktionen, die schreiben.
  - Kopf mit drei Abfragen für HG, ohne Platzhalter.
  - **Nachträglich, nach dem Einspielen:**
    - `set local search_path = public` gleich nach `begin;`, wie in 0154. Grund siehe unter Questions raised, Punkt 1.
    - Die lokale Zahl im Kopf korrigiert: Vorher stand „1 und 4 Standardtests“. Gezählt sind 100010 (1 Standardvorlage, 10 Bögen) und 1000008 (10 Standardtests, 8 Ergebnisse).
    - Reihenfolge-Notizen zu Rückweg 0154 und 0164 ergänzt.
    - Der Katalog ist mit beiden Fassungen gleich; Belege unten.
- **`supabase/rueckweg/0166_rueckweg.sql`** (neu):
  - Vorprüfung: je Tabelle Stand „nach“ oder „vor“.
  - Er legt die `for all`-Regeln und die drei alten Regeln aus 0078/0080 wörtlich wieder an und gibt DELETE und UPDATE zurück. Die Spaltenrechte nimmt er zurück.
  - Selbstprüfung: Regeln wie vorher, andere Regeln unverändert, Rechtelisten nur wie erwartet.
  - Auch hier ist `search_path` jetzt fest.
- **`scripts/sicherheit/angriffe.mjs`**, geändert mit einem Ersetzskript in Scratch (`setze-abschnitt11.mjs`), nie mit dem Edit-Werkzeug:
  - Abschnitt 11 ist neu (alt Zeilen 882–1084, jetzt 352 Zeilen).
  - Proben je Tabelle, Befehl und Rolle messen die Schreibregel und nicht die Sichtbarkeit, mit der SET-Liste der App:
    - Angriff „ändern“ in beiden Formen, ohne und mit WHERE; „löschen“ ohne WHERE. Die Wirkung wird als postgres zurückgelesen.
    - Erlaubt-Proben für jeden Schreibweg der App: mit `returning` (6 Wege), gezählte Löschungen, Upsert für Schmerzbericht und Haken, je erster und zweiter am selben Tag.
    - Eigene Vorlagen samt Kaskade; Angriffe des Admins auf Standardvorlagen.
    - `created_by` fremd oder leer.
    - Die zweite Schicht über die wirksamen Rechte.
    - Subjekte, die ihre eigene Akte lesen.
  - Abschnitt 9, „Physio trägt eine Behandlung ein“: legt jetzt mit `created_by` an, wie die App. Ohne diese Anpassung wäre die Probe nach 0166 rot.
  - ath-4ln ist behoben: `aendereNotiz` hatte nur die Form ohne WHERE; jetzt laufen alle Änderungsangriffe in beiden Formen.
- **`scripts/test-akte-schreibwege.mjs`** (neu, statisch, von `check.mjs` über `test-*.mjs` von selbst gefunden). Es wird rot, wenn eine Datei in `src` mit dem Nutzerzugang einen Befehl schreibt, den 0166 nicht erlaubt.
  - Die Befehle liest es aus der Liste `nachher` in 0166. Es prüft, dass beide Listen `nachher` in 0166 und die Listen im Rückweg gleich sind und dass jede `create policy` in `nachher` steht.
  - Spaltenrechte liest es aus dem `grant update (…)`.
  - Spalten, die eine Anlegeregel an `auth.uid()` bindet, muss die Nutzlast setzen: als Objektliteral oder als Variable mit Literal in der Datei.
  - Ein Upsert zählt als INSERT plus UPDATE. Ketten über mehrere Zeilen werden erkannt; `createAdminClient` wird nur gezählt.
  - Selbsttest: 18 Fälle, heile und kaputte Fassungen (dazu 2 Prüfungen am echten Stand, zusammen 20).
- **`docs/grosses-update.md`** (vom Plan, Storage 5, ausdrücklich storage zugewiesen):
  - 25 statt 24 Migrationen, Reihenfolge, Absatz „0166 kam danach dazu“.
  - Zeile 0166 in 2.1, Zeile 0166 in Schritt 1 mit Erklärung. Erwartung jetzt 32 Zeilen, 9 true, 23 false; zum Schluss 32 von 32.
  - In 2.5 Reihenfolge und Haken.
  - In 2.6 Rückweg-Zeile und Absatz zu Paaren und Unabhängigkeit.
  - Hinweis nach 0164-C; neuer Abschnitt „## 0166“ mit 0166-A bis C (drei Abfragen wörtlich aus dem Kopf) und den geprobten Reihenfolgen.
  - Zeile 0164 in Schritt 1 bleibt true.

Why:
- Der Maßstab ist, was die App mit dem Nutzerzugang tut, und nicht, was 0078 erlaubte (HGs Entscheidungen im Plan).
- Lesen läuft nur noch über die Leseregeln, weil eine `for all`-Regel auch beim Lesen gilt. Dadurch verlieren zwei Arten von Konten das Lesen ihrer eigenen Akte in 9 Tabellen: Admin sowie Physio oder Athletiktrainer mit `staff_teams`-Zeile der eigenen Mannschaft (P2, von HG akzeptiert). Sonst verliert niemand etwas, gemessen.
- Die zweite Schicht (Tabellenrechte) hält, wenn später jemand eine Regel zu weit fasst. Mutante M8 zeigt, dass die Probe das sieht.
- Der Test über `insert … returning` und den zweiten Upsert am selben Tag beweist, dass Leseregel, Änderungsregel und Spaltenrechte für jeden Weg der App reichen.

Interface:
- Kein neues Objekt, keine Funktion, keine Spalte. Für backend und frontend gilt nach 0166 (Nutzerzugang):

  | Tabelle | erlaubte Befehle | zusätzliche Bedingung |
  |---|---|---|
  | `injuries` | INSERT, UPDATE | INSERT mit `created_by` = selbst |
  | `injury_phases` | INSERT | `created_by` = selbst |
  | `physio_sessions`, `injury_history`, `rehab_test_results`, `rehab_plan_items` | INSERT, DELETE | INSERT mit `created_by` = selbst |
  | `anamnesis_records` | INSERT, UPDATE | INSERT mit `filled_by` = selbst |
  | `physio_recommendations` | INSERT, UPDATE | INSERT mit `created_by` = selbst |
  | `injury_todos`, `rehab_goals` | INSERT, UPDATE, DELETE | INSERT mit `created_by` = selbst |
  | `pain_reports`, `rehab_plan_checks` | INSERT, UPDATE | nur `player_id` = selbst, Upsert geht |
  | `injury_notes` | INSERT (wie bisher), UPDATE | UPDATE nur Spalten `read_at`, `read_by`; nur Athletiktrainer oder Admin; `read_by` = selbst |
  | `anamnesis_templates`, `rehab_test_defs` | INSERT, UPDATE, DELETE | Standard nie ändern oder löschen |

  Lesen unverändert, außer P2.
- Ein neuer Schreibweg der App, der davon abweicht, macht `scripts/test-akte-schreibwege.mjs` rot.
- **Reihenfolge:** frei zum Code; in Schritt 4 nach 0164 und 0165, vor 0159. Ein erneutes 0164 oder 0154 bricht nach 0166 ab; Weg dann: Rückweg 0166, Datei, 0166.
- **Zählabfragen:** im Kopf von 0166 und im Fahrplan (`0166-schreibregeln`, `0166-rechte`, `0166-zahlen`).
- **Vorschlag für `ARCHITEKTUR.md`** (docs schreibt sie), Zeile: „Darf die App die Akte so schreiben? → Regeln je Befehl in 0166; `scripts/test-akte-schreibwege.mjs` liest sie und prüft jeden Schreibaufruf in `src`.“

Evidence (Ausgaben in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-a3f/storage/`):
- **Erwartung vor dem Einspielen schriftlich:** `erwartung-vor-0166.md` und `erwartung-0166.mjs` / `messwerte-erwartung-0166.json`. Vor dem Mutantenlauf ist dort eine Vorhersage korrigiert worden, M6b von 6 auf 4: Das Subjekt liest die Behandlung auch mit `for all` nicht, weil die Unterabfrage unter RLS läuft. Die Ketten-Vorhersage steht in `ketten-erwartung.md`, ebenfalls vorher geschrieben.
- **angriffe.mjs** (`angriffe-vor-0166.txt`, `angriffe-nach-0166.txt`):
  - Vor 0166, mit dem neuen Abschnitt 11: „84 von 864 Proben schlagen fehl“, genau die 84 vorhergesagten (15 + 14 + 14 + 4 + 11 + 6 + 9 + 9 + 1 + 1).
  - Nach 0166: „OK – 864 Proben“.
- **Lesemengen** (`akte-lesen.mjs`, 87 Konten × 15 Tabellen = 1305 Lesemengen):
  - Nach 0166: „18 Abweichungen, davon 0 nicht erwartet – WIE FESTGELEGT“ (`lesen-nach-0166.txt`). Das sind genau `admin_ADM` und `physio_PH` je −1 in 9 Tabellen.
  - Selbsttest vor dem Einspielen: 0166 als zurückgerollter Zusatz ergibt WIE FESTGELEGT. Mit zusätzlich entfernter `rehab_plan_checks_select` wird er rot: „24 Abweichungen, 6 nicht erwartet“, Exit 1 (`lesen-selbsttest-kaputt.txt`).
- **messwerte-rechte `--vergleichen`** gegen den Stand vorher (Commit d1eba2d):
  - 357 Abweichungen, Regeln 103 → 103. Das Werkzeug meldet ROT; das ist für einen gewollten Unterschied seine normale Antwort.
  - Maßgeblich: `erwartung-0166.mjs --pruefe` ergibt „38182 Schlüssel verglichen, 0 Abweichungen von der Erwartung“.
- **pruefe.mjs:** lief durch, „Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt“ (`pruefe-nach-0166.txt`).
- **Statische Tests:**
  - `test-migrations.mjs`: „OK – 448 Pruefungen gruen (164 Migrationen)“. Vor dem Fahrplan-Eintrag war genau 1 Prüfung rot: „0166 … steht weder in der Marke … noch in der Übersicht“.
  - `test-sicherheit.mjs`: „OK – 10 Pruefungen gruen“.
  - `test-akte-schreibwege.mjs`: „OK – 20 Pruefungen gruen“, 33 Schreibaufrufe mit Nutzerzugang (insert 14, update 9, delete 8, upsert 2), 0 mit Dienstzugang.
  - Gegenprobe mit einer kaputten Kopie von 0166 (ohne `injury_history_delete`, über `AKTE_0166`/`AKTE_0166_RUECKWEG`): genau 1 rot, „src/app/akte/actions.ts:440: injury_history .delete() braucht DELETE“.
- **Mutanten** (`mutanten.mjs`, `mutanten-lauf.txt`), nur Abschnitt 11, jede rote Probe Name für Name gegen die Vorhersage: „alle 14 Mutanten wie vorhergesagt“.

  | Mutante | Wirkung |
  |---|---|
  | M1 | 6 |
  | M2 | 3 |
  | M3 | 3 |
  | M4 | 1 |
  | M5 | 2 |
  | M6a | 6 |
  | M6b | 4 |
  | M7 | 2 |
  | M8 | 1 |
  | M9 | 3 |
  | M10 | 1 |
  | M11 | 1 |
  | M12 | 5 |
  | M13 | 1 |

  Danach ist der Katalog Byte für Byte gleich dem nach 0166 (`cmp`, `katalog-nach-mutanten.txt`).
- **Rückweg und Reihenfolgen**, je eine Transaktion mit rollback:
  - **K1:** 0166, zweiter Lauf, Rückweg zweimal, 0166 erneut. Katalog vor 0166 = nach den Rückwegen (362 Zeilen); nach 0166 = zweiter Lauf = erneut (387 Zeilen).
  - **K2:** erneutes 0164 bricht ab. Danach Teil 0078 (Funktion), 0166 bricht ab, 0164 bricht ab, dann Rückweg 0166, 0164, 0166. Rückweg 0164 läuft nach 0166; danach brechen 0166 und 0164 ab, dann Rückweg 0166, 0164, 0166. Rückweg 0166 und Rückweg 0164, dann 0164 und 0166. Katalog N1 = N2 = N3 = N0.
  - **K3:** 0154 bricht ab; Rückweg 0154 läuft. Danach drei Wege zurück, Katalog jeweils N0.
  - **K4:** erneutes `for all` aus 0078/0080: Schritt 1 zeigt 0166 false, Rückweg 0166 bricht ab. 0166 meldet „entfernt die wieder angelegten for-all-Regeln auf: anamnesis_templates, injuries, injury_todos“; danach Katalog N0.
  - **K5:** 0165 erneut, Rückweg 0165, 0165: Katalog N0, Schritt 1 wie erwartet.
  - **K6 und K7:** Rückweg 0155 und fremder `search_path`, siehe Questions raised, Punkt 1.
  - Mit der endgültigen Fassung sind K2 bis K6 noch einmal gelaufen (`k2b.txt` bis `k6b.txt`), mit denselben Ergebnissen.
- **Schritt-1-Zeile 0166:** wörtlich aus dem Fahrplan gelesen.
  - true nach 0166, nach Rückweg 0164 und nach Rückweg 0155.
  - false nach Rückweg 0166 und nach erneutem `for all`.
  - Nach 0166 lokal 32 von 32 Zeilen true.
- **Abfragen für HG:** lokal gelaufen. `0166-zahlen` ergibt pain_reports 150, rehab_plan_checks 0, 100010, 1000008, keine Zeile mit einem Subjekt außer Athleten. `0166-rechte` und `0166-schreibregeln` nach 0166 wie in 0166-C beschrieben (33 Zeilen).
- **Lokale Daten:** Alle Probezeilen sind zurückgerollt. Zeilen injuries 11, physio_sessions 112, injury_notes 21, pain_reports 150, Vorlagen 1 und 10, Haken 0, wie vorher. Katalog zum Schluss gleich dem direkt nach 0166 (`cmp`). 0166 bleibt eingespielt.

Questions raised:
1. **Lücke in meiner eigenen 0166, im Durchgang behoben:**
   - Die Vorprüfung vergleicht die Regeltexte aus `pg_policies`, und die hängen am `search_path` der Sitzung.
   - In K6 lief 0155 vor 0166 in derselben Transaktion. 0155 setzt `search_path = pg_catalog, pg_temp`, und 0166 brach ab: „Die Schreibregeln entsprechen weder dem Stand vor noch dem nach 0166“. Geändert wurde dabei nichts.
   - Behoben wie in 0154 mit `set local search_path = public` in 0166 und im Rückweg. K7 belegt es: fremder `search_path` vor jeder Datei, zweimal Rückweg, zweimal 0166, Katalog gleich, Rückweg-Stand gleich dem Stand vor 0166 (362/362).
   - Der lokal eingespielte Stand stammt aus der Fassung ohne diese Zeile. Der Katalog ist gleich; nur `supabase_migrations` führt den alten Text. Lead entscheidet, ob eine Zeile in `docs/fehlerarchiv.md` nötig ist (Familie „Halb umgestellt“: Lehre aus 0154 nicht übernommen).
2. **Befunde, nicht Teil von 0166** (Vorschlag als Beads; die Klasse entscheidet der Lead):
   - **Athlet trägt Notizen ein:** Ein Athlet mit `staff_teams`-Zeile kann über `can_coach_player` (ohne Rolle) Akte-Notizen anlegen. Das ist schon ath-n0a.
   - **Admin löscht fremde Vorlagen:** Ein Admin löscht oder ändert über die Schnittstelle eigene Vorlagen anderer Konten (`is_strict_admin`); die App bietet nur eigene an. Vorschlag h, oder b, falls eine Vorlagenverwaltung geplant ist.
   - **Fremde Verletzung (P9):** Ein Athlet kann einen Schmerzbericht oder Reha-Haken an eine fremde oder abgeschlossene Verletzung hängen, wenn er deren Kennung kennt, oder `injury_id` leer lassen. Die App prüft das nur mit dem Dienstzugang. Vorschlag a oder h; die Wirkung auf die Lesesicht ist ungeprüft.
   - **„Gelesen“ ohne Wirkung:** `markUebergabeRead` meldet Erfolg bei 0 geänderten Zeilen (Physio oder ein nicht zuständiger Athletiktrainer). Gehört zu backend; Vorschlag h.
   - **Spalten frei änderbar:** Wer behandelt, ändert weiter jede Spalte einer Zeile, die er ändern darf (auch `player_id`); 0166 regelt je Befehl, nicht je Spalte. Benannt im Kopf von 0166, GRENZEN.
   - **TRUNCATE:** bleibt, schon ath-88g.
   - **Rückweg 0155:** gibt `anon` auf allen Tabellen `arwdDxtm` zurück (bekannt, Fahrplan 2.6).
3. **Gesundheitsdaten:** keine echten Daten berührt; nur Demo-Konten und Probezeilen in zurückgerollten Transaktionen. Die Leseänderung P2 betrifft Admin, Physio und Athletiktrainer als Subjekt einer Akte. Ob es solche Zeilen in der echten Datenbank gibt, ist eine Vermutung (lokal keine); die Abfrage `0166-zahlen` bestätigt oder widerlegt sie.
4. **`docs/grosses-update.md` ist eigentlich ein Pfad der docs-Rolle.** Der Plan (Storage 5) und der Brief haben ihn mir ausdrücklich gegeben.

Blockers: none

Blocked tool calls: none (kein Wächter und keine Berechtigung hat einen Aufruf abgelehnt)

Nicht gelaufen, wie im Brief: das ganze `check.mjs`, `tsc`, `next build`, Gerät und Browser.

Dateien im Repo:
- geändert: `scripts/sicherheit/angriffe.mjs`, `docs/grosses-update.md`
- neu: `supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql`, `supabase/rueckweg/0166_rueckweg.sql`, `scripts/test-akte-schreibwege.mjs`

Vorschlag Beads, durch den Lead:
- ath-4ln schließen (in diesem Durchgang behoben).
- Die Befunde aus Questions raised, Punkt 2, als `finding` anlegen.
