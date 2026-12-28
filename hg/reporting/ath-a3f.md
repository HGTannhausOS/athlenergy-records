# Report — ath-a3f (mit ath-d1v)

Plan: `hg/implementation_plan/ath-a3f.md` · Branch: `task/ath-a3f-akte-sperren` (ab d1eba2d) · Gate A: HG 28.12.2026

### Dispatched
- 28.12.2026 storage 1 (ganzer Abschnitt)
- 28.12.2026 critical 1 (deep)
- 28.12.2026 backend 1 (critical 1, Befund a: Briefing)
- 28.12.2026 storage 2 (critical 1, Befunde a und h)
- 28.12.2026 critical 2 (Fixes aus Runde 1)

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


### Review

## Critical review — ath-a3f (mit ath-d1v, ath-4ln)
Reviewing: diff d1eba2d...22efd93, depth deep, round 1
Verdict: concerns

Kurz: 0166 hält, was sie für die Behandelnden verspricht. Jeder Schreibweg der App geht weiter (angriffe.mjs grün, 864 Proben). Die Lesemengen ändern sich nur bei P2. Die Zählungen im Fahrplan stimmen nachgerechnet. Ein Befund der Klasse a: Schmerzbericht und Reha-Haken legt nicht „nur der Athlet“ an, sondern **jedes Konto für sich selbst**, also auch Trainer, Athletiktrainer, Physio und Admin. Dazu darf man eine fremde Verletzung angeben. Das Briefing zählt so einen Haken als Therapietreue des verletzten Athleten (live gemessen). Die übrigen Befunde sind h, die meisten zu Prüfwerkzeugen im Diff.

Findings:
  - supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql:630-638 (dazu src/lib/briefing/load.ts:479) — Problem: `pain_reports_insert/_update` und `rehab_plan_checks_insert/_update` prüfen nur `player_id = auth.uid()`, nicht, dass das Konto ein Athlet ist, und nicht, wem die Verletzung gehört. Damit kann jedes angemeldete Konto Schmerzberichte und Reha-Haken für sich selbst anlegen und ändern, auch an der Verletzung eines anderen. Die App bietet das nur Athleten an (`actions.ts:868` und `:904`, `me.role !== "player"` → „Nur Athleten.“, dazu die Prüfung der Verletzung mit dem Dienstzugang `:874-882` und `:910-918`). Das Briefing liest die Haken einer Verletzung nur über `injury_id` (`load.ts:479-482`, ohne `player_id`) und zeigt sie als Therapietreue „x/14“ (`load.ts:821`). · Trigger: Ein Trainer liest die Kennung einer offenen Verletzung seiner Mannschaft, legal über `injuries_select` (gemessen: 1 Zeile). Dann legt er `insert into rehab_plan_checks (injury_id, player_id, check_date) values (<Verletzung von B>, <Trainer>, …)` an. Gemessen, zurückgerollt (`p9.sql`): 3 Haken angelegt, der Schmerzbericht ebenso. Athletiktrainer und Physio sehen danach in der Briefing-Abfrage für B 3 von 3 Haken, alle vom Trainer. Athletiktrainer, Physio und Admin können dasselbe. Plan, Tabelle und Abnahmekriterium 2 („legt nur der Athlet für sich an“) sind damit nicht erfüllt. Kopf und Fahrplan nennen nur die Athleten-Variante (P9). · Fix: In beide INSERT- und beide UPDATE-Regeln die Rolle aufnehmen. Kleinste Form: `player_id = (select auth.uid()) and exists (select 1 from public.profiles me where me.id = (select auth.uid()) and me.role::text = 'player')`. Vorher gegen die echte DB zählen, ob es solche Zeilen mit Nicht-Athlet als `player_id` gibt; `0166-zahlen` zeigt sie schon, mit `rolle_subjekt` ≠ player. Wer P9 gleich mitschließen will, braucht eine security-definer-Prüfung „eigene, offene Verletzung“, weil der Athlet `injuries` unter RLS nicht liest. Dazu kommen in Abschnitt 11 Angriffe „Trainer, Athletiktrainer, Physio, Admin legen Schmerzbericht/Haken für sich an einer Verletzung von pA an“. Für backend als Zweitschicht, nicht Teil von 0166: `load.ts:479` zusätzlich `.eq("player_id", playerId)`. · Owner: storage (backend für load.ts) · Class: a — Trainer, Athletiktrainer, Physio und Admin erreichen es heute über die Schnittstelle, und Behandelnde sehen danach eine falsche Therapietreue eines verletzten Athleten (falsche Gesundheitsdaten angezeigt). Möglich war es schon vor 0166 (Zweig `player_id = auth.uid()` seit 0078), aber 0166 schreibt genau diese Regeln neu, mit dem Ziel „nur der Athlet“. · In diff: yes

  - scripts/sicherheit/angriffe.mjs:1200-1211 — Problem: Keine Probe prüft, dass ein Athlet seinen eigenen Schmerzbericht oder Haken nicht einem anderen zuschreiben kann (UPDATE von `player_id`). Mutante C1 (`pain_reports_update … with check (true)`) bleibt grün: „OK – 864 Proben“ (`mutante-C1-lauf.txt`). · Trigger: Jemand lockert später die WITH-CHECK-Klausel der Änderungsregel. Dann verschiebt ein Athlet einen Schmerzwert in die Akte eines anderen (`akteData.ts:233` liest nach `player_id`), und kein Test fällt. · Fix: Angriff „Athlet ändert player_id seines Schmerzberichts/Hakens auf pB“ (aendernAngriff, `set player_id='${pB}'`), dasselbe für rehab_plan_checks. · Owner: storage · Class: h — Prüfwerkzeug könnte stärker sein, die Regel selbst stimmt heute. · In diff: yes

  - scripts/sicherheit/angriffe.mjs:1063-1064, 1132 — Problem: Die Lösch-Angriffe auf den sieben Tabellen ohne Löschweg (102 Zeilen „abgewehrt … loeschen“ im Lauf) messen nur das entzogene Tabellenrecht, nicht die Regeln. Mutante C3 legt auf allen sieben eine Löschregel `using (true)` an und bleibt grün: „OK – 864 Proben“ (`mutante-C3-lauf.txt`). Eine solche Regel sehen nur die Selbstprüfung von 0166 (beim Einspielen) und Schritt 1, Zeile 0166 (Zählung 33). · Trigger: Ein späterer Rückweg oder ein `grant` gibt DELETE zurück, und eine liegengebliebene Löschregel wird wirksam, ohne dass angriffe.mjs es vorher zeigte. · Fix: Die Lösch-Angriffe auf den sieben Tabellen ein zweites Mal mit `grant delete on … to authenticated;` in `vorher`, so misst man die Regel allein. Oder eine Katalogprobe „keine DELETE-Regel auf den sieben“. · Owner: storage · Class: h — zweite Schicht hält heute; Werkzeug misst nur eine der beiden Schichten. · In diff: yes

  - scripts/test-akte-schreibwege.mjs:204-209, 219-224, 236-239 — Problem: Die statische Prüfung übersieht mehrere Formen, in denen die App schreiben kann. Geprüft auf einer Kopie (`kopie/`, sieben Fälle in `src/faelle.ts`, `src/helfer.ts`), mit den echten 0166/Rückweg-Dateien: gemeldet wurde nur F4 (`.from(TAB)` in einer Datei, die Tabellen nennt). Nicht gemeldet:
    - F1: Builder in einer Variablen (`const q = supabase.from("injuries"); q.delete()`);
    - F2: zweite Variable gleichen Namens. `nutzlast()` nimmt die erste Definition der Datei, nicht die im Gültigkeitsbereich; `actions.ts` hat dreimal `const patch`;
    - F3: Nutzlast per Zuweisung gefüllt (`const patch = {}; patch.text = …; .from("injury_notes").update(patch)`). Genau das Muster, das `updateInjury` benutzt;
    - F5: Template-Literal mit Ausdruck;
    - F6: `"anamnesis_records" as const`;
    - F7: Helfer `from(tabelle).delete()` in einer Datei ohne Tabellennamen.

    Der Selbsttest bleibt dabei grün (19/20, rot nur der echte Lauf über die Kopie). Der heutige Code ist sauber, nachgesehen: kein Builder in einer Variablen, eine `payload`. · Trigger: Eine neue Funktion (etwa ath-n0a, Notizen) schreibt `injury_notes` mit `patch.text = …`, oder legt mit einer zweiten `payload` ohne `created_by` an. Der Test bleibt grün, und es scheitert erst in der Datenbank. · Fix: Variable im umschließenden Funktionsrumpf suchen, nächste Definition vor dem Aufruf; `<var>.<key> =` und `<var>[…] =` als weitere Schlüssel zählen oder als „nicht lesbar“ melden; `= <client>.from("<tab>")` ohne Verb als „Builder in Variable – nicht lesbar“; `.from(` mit Backtick-`${` oder ` as ` als „Tabelle nicht lesbar“; „WAS ER NICHT SIEHT“ um den Helfer-Fall ergänzen. Selbsttestfälle F1–F3 aufnehmen. · Owner: storage · Class: h — Prüfwerkzeug ohne Zähne für Formen, die heute nicht vorkommen. · In diff: yes

  - supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql:641-655 (Kopf GRENZEN :158-168) — Problem: `anamnesis_templates_insert` und `rehab_test_defs_insert` lassen den Admin über die Schnittstelle eine **Standard**vorlage bzw. einen Standardtest anlegen (`is_standard = true`, `owner_id` beliebig). Seit 0166 kann sie danach niemand mehr über die Schnittstelle ändern oder löschen. Gemessen, zurückgerollt (`vorlage-standard.sql`): INSERT 0 1, danach UPDATE 0, DELETE 0; der Physio sieht sie als Standard. Die App bietet das Anlegen von Standardvorlagen nicht an (`createAnamnesisTemplate` setzt `owner_id: me.id`). Der Kopf nennt unter GRENZEN nur „Admin löscht eigene Vorlage eines anderen“. · Trigger: Ein Admin schickt `is_standard: true` mit. Die Vorlage steht bei allen Behandelnden und lässt sich nur noch per SQL entfernen. · Fix: Entweder in den Kopf unter GRENZEN und in den Fahrplan („Nicht Teil, offen“) aufnehmen, oder INSERT auf `not is_standard` begrenzen. Das braucht HGs Wort: Ändert es, wie Standardvorlagen entstehen? Die Saat läuft über den Dienstzugang. · Owner: storage · Class: h — nur der Admin, kein geplanter Ablauf baut darauf; der Kopf benennt die Grenze unvollständig. · In diff: yes

  - Questions raised Punkt 2 des storage-Berichts, je Klasse:
    - **Athlet mit staff_teams-Zeile trägt Notizen ein** (`injury_notes_insert`, `can_coach_player` ohne Rolle): h. Es braucht einen Athleten mit `staff_teams`-Zeile. HGs Abfrage vom 28.12.2026 (bd-Erinnerung `echte-db-abfrage-28-12-2026`, records `evidence/abfragen-28-12/ergebnis.md`) zeigt nur Athletiktrainer und Physio in `staff_teams`. Bead ath-n0a besteht schon. · In diff: no
    - **Admin löscht oder ändert fremde eigene Vorlagen** (`is_strict_admin`): h. Erreichbar nur für die Rolle mit dem meisten Recht und nur über die Schnittstelle. Folge wäre eine Kaskade auf ausgefüllte Bögen eines anderen. Kein geplantes Feature baut darauf. · In diff: yes (Regel neu geschrieben, Bedingung wie 0078)
    - **Fremde Verletzung (P9), Athleten-Variante:** h. Gemessen, zurückgerollt (`p9-athlet.sql`): Der Athlet A liest 0 fremde Kennungen in `injuries`, `pain_reports`, `rehab_plan_checks`, `physio_recommendations`, `rehab_plan_items`, `anamnesis_records` und `injury_notes`. Er müsste eine `gen_random_uuid()`-Kennung erraten. Wirkung, wenn er sie kennt: Athletiktrainer sieht im Briefing für B den Haken von A (1 von 1). Schmerzberichte mit `injury_id` leer legt A beliebig oft am selben Tag an (2 angelegt), weil `NULL` im eindeutigen Schlüssel nicht greift. Die Behandelnden sehen sie in A's Akte (`akteData.ts:233` liest nach `player_id`). Das sind eigene Angaben von A. Die **Konten-Variante** (Trainer, Athletiktrainer, Physio, Admin) ist der Befund a oben. · In diff: yes
    - **„Gelesen“ ohne Wirkung** (`markUebergabeRead` meldet Erfolg bei 0 Zeilen): h, praktisch ohne Auslöser. Für Athletiktrainer und Admin fallen `can_view_player` und `can_treat_player` zusammen: Rolle in der Liste plus `coaches_team`, Admin über `is_strict_admin`. Wer die Übergabe sieht, darf sie also auch bestätigen. Der Physio bekommt den Knopf nicht (`physio/…/page.tsx:72` `isAT={false}`), die App weist ihn vorher ab (`actions.ts:375`). · In diff: no
    - **Spalten frei änderbar** (P4): h. Benannt im Kopf (GRENZEN) und im Fahrplan. Es braucht einen Behandelnden, der seine Rechte über die Schnittstelle missbraucht. · In diff: yes (benannt)
    - **TRUNCATE** (ath-88g): bleibt bei ath-88g. PostgREST schickt kein TRUNCATE (ungeprüft wie dort). · In diff: no
    - **Rückweg 0155 gibt anon `arwdDxtm` zurück:** h. Nur auf einem Rückweg, im Fahrplan 2.6 benannt. · In diff: no

  - Außerhalb der Liste: `anamnesis_templates.owner_id → profiles on delete cascade` und `anamnesis_records.template_id → anamnesis_templates on delete cascade`. Wer ein Betreuerkonto löscht, löscht dessen eigene Vorlagen und damit jeden ausgefüllten Bogen daran, auch solche, die andere ausgefüllt haben (`filled_by` ist `no action`, hält also nur Bögen des Gelöschten). Nicht geprüft: ob die App ein Konto löschen kann. · Owner: storage · Class: h — Erreichbarkeit ungeprüft, nicht Teil von 0166. · In diff: no

Class closed: n/a

Evidence:
  - **Liste „Critical“ des Plans, Tabelle gegen jeden Schreiber:** `src/app/akte/actions.ts` ganz gelesen (alle 33 Schreibaufrufe mit Nutzerzugang wie im Kopf von 0166 zitiert; `created_by: me.id` bzw. `filled_by: me.id` in jedem Anlegen). Andere Dateien in `src`, die die 15 Tabellen nennen (12 Dateien): Schreibaufrufe dort nur auf `profiles`, `vbg_export_log`, `physio_*`-Terminen und `archived_at`; also kein zweiter Schreiber. Funktionen aller Schemata, deren Rumpf eine der Tabellen nennt: nur `public.analytics_attendance`, die nur liest (kein Schreibwort). pg_cron: ein Auftrag (`vbg_purge_consent_proof`), nicht Akte. Auslöser: Selbstprüfung 6 grün. Fremdschlüssel der 15 Tabellen gelesen: Die Kaskaden (`on delete cascade`, `set null` auf `rehab_goals.test_def_id`) laufen als Eigentümer.
  - **Schreibwege der App live:** `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` → „OK – 864 Proben“, Exit 0 (`angriffe-lauf.txt`). Darin 59 Erlaubt-Proben der App-Wege mit returning, Upsert erster und zweiter am selben Tag, Kaskade, `setInjuryPhase`, `updateVbgInjury`, `markUebergabeRead`, `saveAnamnesis` und gezählten Löschungen. Abschnitt 11 (Zeilen 884–1235) gelesen: SET-Listen der App, `created_by`/`filled_by`/`read_by` wie die App, Upsert wie PostgREST, eigene Vorlage samt Kaskade (`wirkung` liest als postgres zurück).
  - **Eigene Proben**, je eine zurückgerollte Transaktion über `docker exec … psql`:
    - `p9.sql`: Trainer liest Verletzung B 1; legt 3 Haken und 1 Schmerzbericht an B's Verletzung an. AT-Briefing-Abfrage 3/3 vom Trainer, Physio ebenso 3/3. AT-Akte-Abfrage Schmerz von B: 0, weil `akteData` nach `player_id` liest.
    - `p9-athlet.sql`: Athlet A liest 0 fremde Kennungen in 7 Tabellen; Haken an B's Verletzung angelegt, AT sieht 1/1; zwei Schmerzberichte ohne Verletzung am selben Tag angelegt, AT sieht 2.
    - `vorlage-standard.sql`: Admin INSERT Standardvorlage 1, UPDATE 0, DELETE 0; Physio sieht sie.
  - **Mutanten** (`--mutante`, nur Abschnitt 11, je ein Lauf, je mit Vorhersage im Dateikopf):
    - C1 (`pain_reports_update` WITH CHECK offen): vorhergesagt 0 rot, gemessen „OK – 864 Proben“;
    - C3 (Löschregel `using (true)` auf den sieben Tabellen): vorhergesagt 0 rot, gemessen „OK – 864 Proben“.
  - **Lesen:**
    - `akte-lesen.mjs` gelesen: Er vergleicht je Konto und Tabelle die ganze Menge der IDs, nicht nur Anzahlen, über 87 Konten und anon. Er legt in allen 13 Akte-Tabellen Probezeilen für fünf Subjekte an (A, B, T, ADM, PH), auch für die Tabellen ohne Demo-Daten. Laut `lesen-nach-0166.txt` hat jede der 15 Tabellen dadurch ≥ 1 Zeile, `rehab_plan_checks` 5.
    - Er bricht ab, wenn Konten oder Bestand sich unterscheiden.
    - Grenzen:
      - Vorlagen nur mit Standardzeilen (1 bzw. 10), keine eigene Vorlage. Der Lesegewinn bzw. -verlust des Eigentümers ist nicht mit Daten belegt, nur logisch (alte Bedingung ⊂ Leseregel).
      - Ein Lesefehler in beiden Ständen zählt als gleich. Im Lauf authenticated 0; anon 15 von 15 in beiden.
      - Athletiktrainer als sich selbst behandelndes Subjekt fehlt, nur Physio und Admin. Gleiche Bedingung wie beim Physio.
    - Leseregeln live gelesen: `can_treat_player` ⊂ `can_view_player`. Für Athletiktrainer und Admin sind beide gleich.
  - **injury_notes:**
    - Regel und Spaltenrechte gelesen; die Zweite Schicht greift (Probe in angriffe.mjs, AT/Admin „Text ändern mit gelesen“ abgewehrt).
    - App: Knopf „Als gelesen bestätigen“ nur bei `isAT` (`InjuryDetailView.tsx:772`). `isAT` ist nur auf der admin-Route für Athletiktrainer und Admin wahr (`admin/…/page.tsx:73`), auf der physio-Route `false`. Autor und Physio sehen „ungelesen“.
    - Der Trainer legt nur an (`addInjuryNote`, Art auf „doku“ gezwungen); `insert … returning` geht (Probe).
  - **Was weiter breiter ist als die App, je Befehl:** Befund a (Konten außer Athlet bei Schmerz/Haken, nicht benannt); Standardvorlage anlegen (h, nicht benannt); Spalten (benannt); P9 Athlet (benannt); Admin und fremde Vorlagen (benannt); TRUNCATE (benannt); Athlet mit staff_teams-Zeile legt Notizen an (ath-n0a, im Kopf nicht ausdrücklich, „wie bisher (0078)“).
  - **Rückweg und Reihenfolgen:**
    - `0166_rueckweg.sql` ganz gelesen. Die Listen `vorher`/`nachher` sind gleich denen in 0166; das prüft test-akte-schreibwege, `node scripts/check.mjs schreibwege` → „GRUEN – tsc und 1 Testskripte“.
    - Kopf von 0166 zu 0154 gegen `0154_*.sql:174-197` geprüft: 0154 nennt `pain_reports_insert/_update` in Form 0078, also stimmt „bricht nach 0166 ab“. Ketten K1–K7 und `reihenfolgen-0166.md` gelesen, nicht wiederholt.
    - Zählungen live nachgerechnet:
      - `0164-regeln` nach 0166 = 23;
      - `0164-schreibregeln` = 27, davon `ALL` 0;
      - `0166-schreibregeln` = 33;
      - DELETE=6/INSERT=13/UPDATE=8 und 22 Regeln mit `can_treat_player` aus der Liste nachgezählt;
      - Schritt 1: 31→32 Zeilen, 22→23 false, Schluss 32 von 32.
    - `node scripts/test-migrations.mjs` → „OK – 448 Pruefungen gruen (164 Migrationen)“.
    - 0162/0163 fehlen wie im Brief.
  - **Lokale Daten danach:** pain_reports 150, rehab_plan_checks 0, anamnesis_templates 1, injuries 11, injury_notes 21, wie im storage-Bericht.
  - **Repo unberührt:** `git status --untracked-files=all --short` → keine Ausgabe; `git diff --exit-code --stat` → keine Ausgabe, Exit 0; HEAD 22efd93. Alle Proben, Mutanten und die Kopie liegen in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-a3f-crit/critical/` (`p9.sql`, `p9-athlet.sql`, `vorlage-standard.sql`, `mutante-C1.sql`, `mutante-C3.sql`, `mutante-C*-lauf.txt`, `angriffe-lauf.txt`, `kopie/`). `mutante-C2.sql` ist geschrieben, aber nie gelaufen. Der Brief nennt keinen Proben-Ordner in den records; der Lead übernimmt, was er als Beleg braucht.

Not checked:
  - Schreibwege über PostgREST selbst (HTTP, `Prefer`, die SQL-Form von PostgREST für PATCH mit Spaltenrecht und den Upsert): Ich habe kein JWT, keine Anmeldung und keine Konten-Datei benutzt. angriffe.mjs misst die Regel in SQL, wie sein Kopf sagt. Der Browser-Durchgang des Leads (Device check) muss vor allem „Als gelesen bestätigen“ als Athletiktrainer zeigen; dort trifft das neue Spaltenrecht auf PostgREST.
  - Die Ketten K1–K7 nicht selbst wiederholt, nur gelesen und die Zählungen nachgerechnet.
  - Mutanten M1–M13 des storage-Berichts nicht wiederholt.
  - Ob die App ein Konto löschen kann (Kaskade auf Vorlagen, Befund außerhalb der Liste).
  - Echte Datenbank: Ob dort Schmerzberichte oder Haken mit einem Nicht-Athleten als `player_id` stehen, ist eine Vermutung, die ich nicht prüfen kann. `0166-zahlen` aus dem Kopf zeigt es ohne Änderung (Zeilen mit `rolle_subjekt` ≠ player für `pain_reports`/`rehab_plan_checks`).
  - Ladezeit (keine Seite geändert), Statistik (keine Kennzahl geändert); `load.ts` nur für den Befund a gelesen.
  - Das ganze `check.mjs`, `tsc` allein, `next build`, `pruefe.mjs`: wie im Brief.

Blocked tool calls: `grep -rnE "const (payload|patch)\b|= supabase\.from\(|= sb\.from\(|\.from\(\`" src …` (nur lesend) → der Hook `critical_readonly.py` lehnte ihn als „writing command“ ab (vermutlich wegen Backtick oder `=` im Muster) → aufgeteilt in den einfachen Lauf `grep -rnE "const (payload|patch)" src/app/akte/actions.ts`; den Teil „Builder in einer Variablen“ habe ich nicht gesondert gesucht, sondern beim vollständigen Lesen von `actions.ts` geprüft. Sonst keine.

**Lead zu critical 1 (28.12.2026):**
- Befund a (jedes Konto legt Schmerzbericht und Haken für sich an, auch an fremder Verletzung): storage 2 nimmt die Rolle `player` in die vier Regeln auf; backend 1 zählt im Briefing nur Haken des Athleten selbst.
- Befunde h zu `angriffe.mjs` (zwei) und `test-akte-schreibwege.mjs`: storage 2.
- Standardvorlage anlegen durch den Admin: Bedingung bleibt wie im Plan (0078); storage 2 nennt die Grenze im Kopf und im Fahrplan. Wird HG am Gate B genannt.
- Außerhalb: Kaskade beim Löschen eines Betreuerkontos → Befund-Bead.


## Backend report — ath-a3f (Durchgang 1, Befund a aus critical 1)

Did:
- **`src/lib/briefing/load.ts`**: In der Abfrage auf `rehab_plan_checks` (offene Verletzung, letzte 14 Tage) steht jetzt zusätzlich `.eq("player_id", playerId)` neben `.eq("injury_id", openInj.id)`. Dazu ein Kommentar, der das Warum und den Vorfall nennt: critical ath-a3f, 3 von 3 Haken eines Trainers im Briefing. Damit zählen `physio.adherenceDone`, die Spur „Reha-Plan“ (grüne Tage) und deren Anzeige `x/14` nur noch Haken des Athleten, dessen Kurzakte es ist. Die Zahl der Abfragen ändert sich nicht, es kommt nur ein Filter dazu.
- **`scripts/test-briefing-load.mjs`** (neu, `check.mjs` findet es von selbst): Es gab kein Testskript für den Lader. `test-akte-protokoll.mjs` ersetzt `loadPlayerBriefing` durch eine Attrappe, und `test-briefing-verdict.mjs` prüft nur `verdict.ts`. Das neue Skript lässt den **echten** `loadPlayerBriefing` gegen eine Attrappe des Supabase-Clients laufen:
  - Die Attrappe wendet die Filter `eq`, `neq`, `gte`, `lte`, `in`, `is` so an wie PostgREST, dazu `order`, `limit`, `range`, `maybeSingle` und `head`/`count`.
  - Eine Methode, die sie nicht kennt, wirft. So kann sie keinen Filter stillschweigend übergehen.
  - Ersetzt sind nur die Server-Clients (werfen), `getStaffCycleFlag` und `loadWeekBoard` (holen eigene Clients).
  - Bestand: Athlet A mit offener Verletzung, 2 eigene Haken (heute, vor 3 Tagen) und Schmerz 2 von heute. Dazu von Trainer T an A's Verletzung 3 Haken an anderen Tagen und Schmerz 8 (heute) und 9 (gestern). Die Tage kommen aus `heuteBerlin`/`addDays`, wie im Lader.
  - Prüfung A: `adherenceDone` 2, `adherenceOf` 14, 2 grüne Spurtage, Anzeige „2/14“.
  - Prüfung B: `painToday` 2, Schmerzreihe nur `[2]`.
  - Prüfung C, zwei eingebaute Gegenproben: Je eine Kopie von `load.ts` ohne den `player_id`-Filter der Haken bzw. der Schmerzberichte muss A bzw. B rot machen. Greift die Ersetzung nicht mehr, weil der Quelltext umgebaut wurde, ist der Test rot.

Why:
- Befund a von critical 1 und die Zuteilung des Leads: Die Datenbankregeln (storage 2) sperren fremde Haken künftig nur für Nicht-Athleten. Ein Athlet, der die Kennung einer fremden Verletzung kennt (P9), und Zeilen, die schon in der Datenbank stehen, landen sonst weiter in der Therapietreue. Deshalb ist der Filter im Lader die zweite Schicht.
- `injury_id` bleibt im Filter: Die Therapietreue gilt der offenen Verletzung.

Interface:
- Keine neue Funktion, kein neuer Typ. `PlayerBriefing.physio.adherenceDone` und die Spur `rehab` haben dieselbe Form wie vorher. Gezählt werden jetzt nur Zeilen mit `player_id` = Athlet.
- Sichtbar: Nur wer heute fremde Haken an einer Verletzung hat, sieht eine kleinere Zahl. Lokal gibt es 0 Haken (storage 1, `0166-zahlen`). Ob es in der echten Datenbank solche Haken gibt, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie, ohne etwas zu ändern: `select count(*) from rehab_plan_checks c join injuries i on i.id = c.injury_id where c.player_id <> i.player_id;`
- Vorschlag an docs (nicht meine Datei): In `ARCHITEKTUR.md` die Briefing-Zeile um `scripts/test-briefing-load.mjs` ergänzen, falls dort Testskripte genannt werden.

Leser von `rehab_plan_checks` und `pain_reports` in `src` (gefunden mit `grep -rn` und `grep -rln "plan_checks|pain_report|adherence" src`):
| Stelle | liest | filtert nach | fremde Zeile als eigene? |
|---|---|---|---|
| `src/lib/briefing/load.ts:479` (jetzt) | `rehab_plan_checks` | `injury_id` + **`player_id`** (neu) | vorher ja (Befund a), jetzt nein, **behoben** |
| `src/lib/briefing/load.ts:414` | `pain_reports` | `player_id` (+ Datum) | nein. Ein Bericht trägt als `player_id` den Eintragenden; Berichte anderer Konten an A's Verletzung erscheinen nicht. Jetzt durch Prüfung B und Gegenprobe gesichert |
| `src/lib/akteData.ts:233` (`buildAkte`) | `pain_reports` | `player_id` | nein. Nicht geändert. `rehab_plan_checks` liest `buildAkte` nicht |
| `src/app/training/page.tsx:216` / `:223` (Startseite des Athleten, Dienstzugang) | `pain_reports`, `rehab_plan_checks` | `player_id` = eigenes Profil **und** `injury_id` + heutiges Datum | nein. Nicht meine Datei, nur benannt; keine Änderung nötig |
| `src/app/akte/actions.ts:885`, `:921` | schreiben (Upsert), lesen nicht | — | — |
| `src/lib/briefing/verdict.ts`, `src/lib/briefing/types.ts`, `src/components/briefing/PlayerBriefingModal.tsx` | nur `adherenceDone` und `painToday` aus dem Lader | — | übernehmen den Wert des Laders, der jetzt stimmt |
- Die übrigen Leser in `load.ts`, die nur nach `injury_id` filtern (`injury_phases`, `injury_todos`, `rehab_goals`, `physio_sessions`, `rehab_plan_items`, `rehab_test_results`), sind Einträge der Behandelnden an der Verletzung. Sie werden nicht als Angabe des Athleten gezeigt, darum gilt der Befund für sie nicht. Nicht geändert.

Evidence:
- `node scripts/test-briefing-load.mjs` mit Fix: „OK – 4 Pruefungen gruen (davon 2 Gegenproben)“.
- **Mutante** an der echten Datei: In `load.ts` habe ich `.eq("player_id", playerId)` in der Haken-Abfrage mit Edit entfernt, also wie vor dem Fix. Lauf, Exit 1:
  - `FAIL A. Therapietreue zählt nur Haken des Athleten — erwartet {"adherenceDone":2,…,"rehabNow":"2/14"} erhalten {"adherenceDone":5,…,"rehabGruen":5,"rehabNow":"5/14"}`
  - `FAIL C. Haken ohne player_id: Ersetzung greift nicht`. Das ist gewollt: Der Filter, den die Gegenprobe entfernen will, fehlt.
  - Danach habe ich den Filter mit Edit zurückgesetzt. Der Diff unten zeigt den Endstand.
  - Rot wurde Prüfung A, also genau die gemeinte.
- Bei diesem Mutantenlauf fiel eine Schwäche meiner eigenen Gegenprobe auf, und ich habe sie behoben: Das erste Suchmuster `[^;]*?` lief im Promise.all ohne `;` über die Haken-Abfrage hinaus und traf den `player_id`-Filter von `physio_recommendations`. Jetzt endet es vor dem nächsten `.from(`. Der zweite Mutantenlauf zeigt die erwartete Meldung „Ersetzung greift nicht“.
- `node scripts/check.mjs briefing` → „GRUEN – tsc und 2 Testskripte (23.0 s)“: `test-briefing-load`, `test-briefing-verdict`.
- `node scripts/check.mjs akte` → „GRUEN – tsc und 3 Testskripte (381.9 s)“, darunter `test-akte-protokoll` und `test-akte-schreibwege`.
- `node scripts/check.mjs ladezeit` → „GRUEN – tsc und 1 Testskripte (5.9 s)“, die Quelltext-Ratsche gegen das Budget.
- `node scripts/ladezeit/zaehle.mjs` → keine Ausgabe, Exit 0. Die Datei ist eine Bibliothek ohne eigenen Aufruf (nur Exporte); gemessen hat sie über `test-ladezeit` (oben).
- `git diff`: nur `src/lib/briefing/load.ts`, +8 Zeilen (7 Kommentar, 1 Filter). Neu und nicht versioniert: `scripts/test-briefing-load.mjs`.
- Was der Test nicht sieht: RLS und PostgREST selbst. Die Attrappe hat keine Regeln; ob die Datenbank fremde Haken beim Schreiben abweist, prüft `angriffe.mjs` (storage 2). Ob der Bildschirm `adherenceDone` und die Spur zeigt, prüft nur device. Die Leser in `src/app/**` deckt er nicht ab.
- Nicht gelaufen, wie im Brief: das ganze `check.mjs`, `next build`, Stack, Browser.

Questions raised:
- Gesundheitsdaten: Ich habe keine echten Daten berührt. Die Testdaten sind synthetisch, mit erfundenen Kennungen und ohne Namen echter Personen. Die Vermutung über die echte Datenbank und die Zählabfrage stehen unter Interface.
- Für den Lead: Den Rest von P9 sieht dieser Filter nicht. Hängt A einen eigenen Haken an eine fremde Verletzung, zählt er nirgends: Das Briefing von B filtert jetzt nach B, das von A liest A's eigene Verletzung. Er bleibt aber als falsche Zeile in der Datenbank stehen. Das gehört zu storage 2 bzw. zum P9-Befund, nicht zu backend.

Blockers: none

Blocked tool calls: none. Der Lauf `node scripts/check.mjs akte` überschritt die 300 s des Werkzeugs und lief im Hintergrund zu Ende (Exit 0). Kein Wächter und keine Berechtigung hat etwas abgelehnt.

Dateien im Repo: geändert `src/lib/briefing/load.ts`; neu `scripts/test-briefing-load.mjs`. Nichts committet. Temporäre Kopien der Gegenproben legt das Skript unter `os.tmpdir()` an (`briefing-load-*`), wie `test-akte-protokoll.mjs`.


## Storage report — ath-a3f (Durchgang 2)

Did:
- **Befund a, Rolle Athlet** (`supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql`, in der Datei selbst, weil sie auf keiner anderen Datenbank liegt): `pain_reports_insert/_update` und `rehab_plan_checks_insert/_update` verlangen jetzt `player_id = (select auth.uid()) and exists (select 1 from public.profiles me where me.id = (select auth.uid()) and me.role::text = 'player')`, bei UPDATE in USING und WITH CHECK. Bis zum Ende durchgezogen:
  - Kopf: WAS FALSCH WAR mit einem Absatz „Durchgang 2“, UEBERSETZT, WER WAS DARF, GRENZEN und LAUFZEIT (mit Messung).
  - Neue **Abfrage 4** (Zeilen, deren Subjekt kein Athlet ist), mit Erwartung und dem lokalen Ergebnis.
  - Beide `nachher`-Listen (Vorpruefung und Selbstpruefung), die vier Kommentare zu den Regeln und die Schlussmeldung.
  - `supabase/rueckweg/0166_rueckweg.sql`: `nachher`-Liste und Kopfzeile.
- **Grenze Admin-Standardvorlage** (Bedingung wie im Plan) steht im Kopf von 0166 (GRENZEN) und im Fahrplan unter „Nicht Teil, offen“. Dort steht auch: Vorhandene Zeilen mit einem Nicht-Athleten als Subjekt bleiben und sind über die API nicht mehr änderbar.
- **Fahrplan** `docs/grosses-update.md`:
  - Tabelle 2.1 und Schritt-1-SQL für 0166: zusätzlich die Zählung, dass 4 Regeln `'player'` nennen.
  - Erklärung, Abschnitt „0166“, neuer Block `<!-- abfrage: 0166-nicht-athleten -->`, erwartete Meldung zu 0166-B, Zeile zum Rückweg in 2.6.
  - Zeile „Lokal belegt“: Die erste Fassung ergibt in Schritt 1 false.
  - Absatz Reihenfolgen: Durchgang 2 eingespielt, Rechte-Matrix nicht neu gemessen.
- **Angriffe** `scripts/sicherheit/angriffe.mjs` Abschnitt 11, nur über das Ersetzungsskript `d2-setze-angriffe.mjs` geändert; Kopf (Zeilen 1–39) unverändert. 60 neue Proben, 924 statt 864:
  - Je 4 für Trainer, Athletiktrainer, Physio und Admin: Schmerzbericht und Haken für sich an der Verletzung von pA anlegen, die eigene Zeile beider Tabellen ändern. Zusammen 16.
  - h (a): Ein Athlet ohne Zuordnung schreibt den eigenen Schmerzbericht bzw. Haken pB zu (2).
  - h (b): Für die sieben Tabellen ohne Löschweg löscht jeder der sechs Schreiber zusätzlich mit DELETE-Recht, das in der Probe zurückgegeben wird. Damit wird die Regel allein gemessen (42).
- **Statische Prüfung** `scripts/test-akte-schreibwege.mjs` (Befund h):
  - F1: `.from("<tabelle>")` ohne Befehl dahinter gilt als rot, „nicht lesbar“.
  - F2: Die Nutzlast nimmt die *nächste* Definition vor dem Aufruf, deren `{ }`-Block den Aufruf umschließt. Steht sie in einer anderen Funktion, ist die Nutzlast nicht lesbar.
  - F3: Zuweisungen dazwischen werden mitgelesen. `x.k =` und `x["k"] =` zählen als Schlüssel. `x[k] =` gilt als berechnet und ist rot, wo nur bestimmte Spalten erlaubt sind. Neu zugewiesen, `Object.assign` oder `delete`: nicht lesbar.
  - F5: Ein Template mit `${…}` ist eine nicht lesbare Tabelle.
  - F6: `"<t>" as const` wird als Tabelle gelesen, ein anderes `as` ist nicht lesbar.
  - F7 steht unter WAS ER NICHT SIEHT.
  - 9 neue Selbsttest-Fälle (20 → 29 Prüfungen) und eine neue heile Datei `c.ts`.
  - Unterwegs gefunden und behoben: `VERB[v[1]]` traf `VERB.toString`, also `Buffer.from(out).toString()` in `export-actions.ts:571`. Jetzt `Object.hasOwn`.
- Lokal: Rückweg der Fassung 22efd93 und dann die neue 0166 eingespielt, gemessen. Am Ende einmal `supabase db reset` (erlaubt, danach nichts Schreibendes mehr; nur der Katalog wurde lesend verglichen). **Die Datenbank hat jetzt keine Demodaten; der Lead lädt sie neu.**

Why:
- **Keine Hilfsfunktion:** Die Rolle wird in 13 vorhandenen Regeln inline über `profiles me` gefragt, etwa in den Leseregeln von match_days, report_config und training_absences. `is_player()` gibt es nicht. Eine neue Funktion bräuchte seit 0155 ausdrückliche EXECUTE-Rechte und eine Zeile im Rechte-Test. Der Athlet liest seine eigene profiles-Zeile über `profiles_select` (`id = auth.uid()`). Das belegen die grünen Upsert-Proben unten.
- „Nur Rolle player“ statt „nicht Betreuer“: In der App legt nur der Athlet beides an (savePainReport, checkRehabToday). Jede andere Rolle zählte als Therapietreue des Athleten (Befund a: 3 Haken eines Trainers ergaben „3/14“).
- Die Löschproben ohne DELETE-Recht prüften nur die zweite Schicht (Rechte). Mutante C3 überlebte deshalb. Mit dem Recht in der Probe misst jede Probe die Regel allein.

Interface:
- `public.pain_reports`: INSERT nur wenn `player_id = auth.uid()` und das Konto die Rolle `player` hat; UPDATE ebenso in USING und WITH CHECK. SELECT unverändert, DELETE ohne Regel und ohne Recht (wie 22efd93).
- `public.rehab_plan_checks`: dasselbe.
- Alle anderen Regeln und Rechte von 0166 wie in 22efd93. Keine neue Funktion, keine neuen Rechte. Der App-Code bleibt (Athlet schreibt per Upsert, wie bisher).
- Reihenfolge: wie in 22efd93, unverändert (Code zuerst, Abschnitt „0166“ im Fahrplan).
- **Zählabfrage neu**, Abfrage 4 in 0166 bzw. `0166-nicht-athleten` im Fahrplan: Je Tabelle zählt sie alle Zeilen, Subjekt Athlet, Subjekt kein Athlet (mit Rollen), Subjekt ohne Profil und Zeilen an fremder Verletzung.
  - Lokal nach Reset (vor dem Reset gemessen, Demodaten): `pain_reports|150|150|0|-|0|0`, `rehab_plan_checks|0|0|0|-|0|0`.
  - Gegenprobe, zurückgerollt mit einem Schmerzbericht des Trainers an fremder Verletzung: `pain_reports|151|150|1|trainer|0|1`, wie vorhergesagt.
- Echte Datenbank: Vermutung, ich kann sie nicht prüfen. Dort gibt es keine Zeile mit einem Nicht-Athleten als Subjekt (die bd-Notiz `echte-db-abfrage-28-12-2026` sagt „keine Akte-Eintraege fremder Rollen“; welche Spalten jene Abfrage zählte, habe ich nicht gesehen). Abfrage 4 bestätigt oder widerlegt es, ohne Änderung lauffähig. Daneben die Abfrage des Backend-Berichts: `select count(*) from rehab_plan_checks c join injuries i on i.id = c.injury_id where c.player_id <> i.player_id;`.

Evidence (Vorhersagen vor jedem Lauf in `d2-erwartung.md`; alle Dateien im Scratch-Ordner):
- **angriffe.mjs auf der 0166 von 22efd93** mit den neuen Proben: „16 von 924 Proben schlagen fehl“. Das sind genau die 16 vorhergesagten (4 Konten × anlegen/ändern × 2 Tabellen). Die 42 Löschproben „nur die Regel“ und die 2 Umschreibe-Proben waren dort schon abgewehrt (`d2-angriffe-alt-0166.txt`).
- **angriffe.mjs auf der neuen 0166:** „OK – 924 Proben“ (`d2-angriffe-neue-0166.txt`). Darin `geht` für den Athleten: Schmerzbericht und Haken per Upsert, erster und zweiter am selben Tag (Zeilen 840–843).
- **Mutanten** gegen Abschnitt 11, je ein Lauf nacheinander, rote Proben Name für Name mit der Vorhersage verglichen: „alle 6 Mutanten wie vorhergesagt“ (`d2-mutanten-lauf.txt`).
  - C1 (critical, unverändert): 5 rot.
  - C3 (critical, unverändert): 42 rot.
  - N1 (Schmerzbericht-INSERT ohne Rolle): 4.
  - N2 (Haken-UPDATE ohne Rolle): 4.
  - M9: 7.
  - M12: 9.
- **Kette d2-k0** (zurückgerollt; S1 heißt Schritt 1 des Fahrplans):
  - Mit 22efd93 ergibt S1 für 0166 false. Die neue 0166 auf dem alten Stand bricht ab.
  - Alter Rückweg führt auf R, und R ist gleich dem Stand vor 0166 aus Durchgang 1 (0 Abweichungen).
  - Neue 0166 meldet „vorher 15“ und erreicht N; S1 ist 32/32 true. Ein zweiter Lauf meldet „nachher 15“ und lässt N unverändert.
  - Neuer Rückweg zweimal: beide Male R. 0166 erneut: N.
  - Der alte Rückweg bricht auf N ab.
  - Altes A gegen N: genau 8 Zeilen (4 Regeln, 4 Kommentare).
- **Ketten K2–K7** aus Durchgang 1 mit den neuen Dateien (`d2-k2…k7.txt`, Vergleich `d2-vergleiche-ketten.mjs`, `d2-vergleiche-meldungen.mjs`):
  - Jeder Katalog mit 0166 weicht in genau den 8 Zeilen ab. Die Stände ohne 0166 (RR; R1, R2) weichen in 0 Zeilen ab.
  - S1-Werte und Zahl der Abbrüche gleich (K2 5, K3 3, K4 1, K5 0, K6 2, K7 0).
  - Meldungen gleich, nachdem der Regeltext normalisiert ist. K2 ist gleich bis auf die Reihenfolge einer ungeordneten Liste: die Wortmengen unterscheiden sich nur im neuen Satz der drei Schlussmeldungen.
  - Die Kontenzahl der Selbstprüfung von 0154 ist 27 statt 29. Sie hängt an den Demodaten, die zwischen den Durchgängen neu geladen wurden.
- **Laufzeit** (`d2-kosten.sql`/`.txt`, zurückgerollt; ein Athlet ändert 5 000 eigene Schmerzberichte bzw. legt 5 000 an):
  - Die Rollenfrage ist ein InitPlan mit loops=1, also ein Zugriff über `profiles_pkey` mit 0,005–0,023 ms.
  - Ausführung ohne Fremdschlüssel-Auslöser: ändern 64,6 und 71,3 ms mit Rolle gegen 60,2 ms ohne; anlegen 55,7 und 74,8 ms gegen 46,2 ms.
  - Die zwei Läufe mit Rolle liegen 6,7 bzw. 19,1 ms auseinander. Das ist ein Lauf je Fall, also Rauschen; ein Preis je Zeile ist nicht zu sehen (höchstens 0,006 ms je Zeile). Vorhersage: „im Rauschen“, getroffen.
- **Echt eingespielt:** Katalog danach gleich Kettenstand N.
- **Nach `supabase db reset`:**
  - 164 Migrationen; 0166 meldet „vorher 15“, die neue Schlussmeldung und „Selbstpruefung ohne Abweichung“ (`d2-reset.txt`, `zaehle-geheimnisse` = 0).
  - Der Katalog ist byte-gleich mit dem von Hand eingespielten Stand (`cmp` ohne Ausgabe, 560 Zeilen; `d2-katalog-nach-reset.txt`). `supabase_migrations` führt jetzt den neuen Text von 0166.
- **Statische Prüfung:**
  - Echtes `src`: „OK – 29 Pruefungen gruen“, 33 Aufrufe mit Nutzerzugang (insert 14, update 9, delete 8, upsert 2), 0 mit Dienstzugang.
  - Auf der Kopie der Fälle von critical: alt (22efd93) nur F4 (`d2-kopie-alt.txt`); neu F1, F4, F5, F2, F3, F6 (6 Meldungen, `d2-kopie-neu.txt`). F7 (`helfer.ts`) wird wie angesagt nicht gemeldet.
  - Mutanten der Prüfung (`d2-mutanten-statisch.mjs`):
    - S2 (Zuweisungen nicht gelesen) und S3 (`as const` nicht gelesen) wie vorhergesagt.
    - S1 (erste statt nächste Definition) anders als vorhergesagt, aber erkannt: 4 Fälle rot statt 2, darunter die heile Fassung. Grund: Die zweite `const payload` gilt dann als neue Zuweisung, also „nicht lesbar“.
    - S4 (Builder ohne Befehl nicht melden): Der erste Versuch war eine kaputte Mutante (`if (false)` ließ `v[1]` auf null abstürzen, keine FAIL-Zeile). Neu gebaut, dann wie vorhergesagt.
- `node scripts/test-migrations.mjs`: „OK – 448 Pruefungen gruen (164 Migrationen)“, nach der letzten Änderung am Kopf von 0166 wiederholt.
- `node scripts/check.mjs schreibwege` und `check.mjs sicherheit`: je „GRUEN – tsc und 1 Testskripte“.
- `pruefe.mjs` (`d2-pruefe.txt`) gegen Durchgang 1: alle Zählzeilen gleich, Fingerabdruck `rls` gleich. Verschieden sind nur IDs und die Hashes `profiles_team` und `grants`. `grants` hasht Zeilen von `cycle_access_grants`, also Demodaten; neu geladene Demodaten erklären beides. Endet mit „Fingerabdruck gleich – alle Konstruktionen zurueckgerollt“.
- **Nicht gelaufen:** die ganze Suite (`check.mjs` ohne Filter), `next build`, die Rechte-Matrix und die Lesemengen (Leseregeln unverändert), `angriffe.mjs` nach dem Reset (keine Demodaten mehr; der Katalog ist byte-gleich mit dem Stand des grünen Laufs).

Questions raised:
- Datenschutz, für HG: Vorhandene Schmerzberichte oder Haken mit einem Nicht-Athleten als Subjekt bleiben nach 0166 stehen. Sie zählen weiter in der Therapietreue, und über die API ändert oder löscht sie niemand mehr. Abfrage 4 zeigt, ob es sie gibt. Wenn ja, entscheidet HG, ob sie per SQL gelöscht werden. 0166 löscht nichts.
- Vorschläge für Befunde (der Lead entscheidet):
  - (h) Die statische Prüfung liest Gültigkeitsbereiche nur an `{ }`, nicht mit einem Parser. Steht unter WAS ER NICHT SIEHT; ein Parser wäre Größe M.
  - (h) F7 (Helfer mit Tabelle als Parameter in einer Datei ohne Akte-Namen) bleibt unsichtbar. Abhilfe wäre, jeden `.from(<Ausdruck>)`-Schreibbefehl in `src` zu melden; das gäbe heute Treffer in Helfern außerhalb der Akte (ungezählt).
  - Die Grenze der Admin-Standardvorlage entscheidet HG bei Gate B (steht in Kopf und Fahrplan).

Blockers: none

Blocked tool calls: none


## Critical review — ath-a3f (mit ath-d1v, ath-4ln)
Reviewing: diff 22efd93..0845843 (nur die Fixes aus Runde 1), depth deep, round 2
Verdict: pass

Kurz: Befund a ist geschlossen. Trainer, Athletiktrainer, Physio und Admin legen keinen Schmerzbericht und keinen Reha-Haken mehr an, weder an fremder Verletzung noch ohne Verletzung, und ändern auch keine alte eigene Zeile. Der Athlet speichert per Upsert wie die App, den ersten und den zweiten am selben Tag (live, alle Rollen, zurückgerollt). Das Briefing zählt nur Haken des Athleten. Der Test wird dabei an der richtigen Prüfung rot. In Abschnitt 11 von angriffe.mjs werden C1 und C3 jetzt rot, ebenso zwei eigene Mutanten, jeweils genau wie vorhergesagt. Die Proben, die das DELETE-Recht zurückgeben, hinterlassen den Katalog byte-gleich. Kopf, Rückweg und Fahrplan sind nachgerechnet. Es bleiben nur Befunde der Klasse h: Fehlalarme und Lücken der statischen Prüfung (neue Formen) und ein unvollständiger Satz zur Abfrage 4.

Findings:
  - scripts/test-akte-schreibwege.mjs:298-304 — Problem: Die Suche nach `.from(` überspringt keine Kommentare, und für „Befehl dahinter“ muss die nächste Methode direkt folgen. Daraus folgen zwei **Fehlalarme auf heilem Code**, beide laut (rot) und mit irreführender Meldung. G1: Zwischen `.from("injuries")` und `.select("id")` steht ein Kommentar; das meldet „ohne Befehl dahinter (Builder in einer Variablen …)“. G2: Ein Kommentar erwähnt `supabase.from("injuries").delete()`; das meldet „injuries .delete() braucht DELETE“. · Trigger: Ein Entwickler kommentiert eine Abfragekette oder beschreibt den alten Weg im Kommentar. Der Test ist rot, und die Meldung zeigt nicht auf den Kommentar. · Fix: In `schreiber()` Kommentare und Strings vor der Suche ausblenden (gleiche Länge, `ueberspringe()` gibt es schon). Beim Blick auf die Methode Kommentare überspringen. Dazu je ein heiler Selbsttestfall. · Owner: storage · Class: h — Robustheit eines Prüfwerkzeugs. Heute nicht ausgelöst: echter Lauf grün, 33 Aufrufe; laut, nicht still. · In diff: yes
  - scripts/test-akte-schreibwege.mjs:258-286, 183-214 — Problem: Vier weitere Formen, in denen die App verbotene Spalten schreibt oder `created_by` weglässt, bleiben **still grün**. Gemessen auf einer Kopie mit eigenen Dateien:
    - X1: `patch.text += …` (zusammengesetzte Zuweisung; das Muster verlangt `=` direkt nach dem Namen);
    - X2: Ein Parameter `payload` verdeckt eine `const payload` mit `created_by` weiter oben in der Datei. Gelesen wird die Konstante;
    - X3: berechneter Schlüssel im Literal, `{ read_at, read_by, ["text"]: … }`. `schluessel()` übergeht ihn;
    - X4: Die Nutzlast wird in einer Funktion verändert, `fuelle(patch)`.

    Das sind andere Formen als F1–F7 aus Runde 1; der Kopf (WAS ER NICHT SIEHT) nennt sie nicht. · Trigger: Eine neue Funktion schreibt `injury_notes` oder legt eine Zeile in einer dieser Formen an. Der Test bleibt grün; scheitern würde es erst an der Datenbank (0166 sperrt es dort, angriffe.mjs misst das). · Fix: Kleinste Form: X1 (`[+\-*/?|&]*=` statt `=`), X3 (Schlüssel `[...]` im Literal als „berechnet“ werten) und X2/X4 (Parameter gleichen Namens bzw. Aufruf mit der Variablen als Argument zwischen Definition und Aufruf: „nicht lesbar“) im Kopf unter WAS ER NICHT SIEHT nennen oder erkennen. Ein echter Parser wäre Größe M (storage hat ihn schon als h vorgeschlagen). · Owner: storage · Class: h — Prüfwerkzeug ohne Zähne für Formen, die heute in `src` nicht vorkommen. Die Datenbank sperrt die Wirkung selbst. · In diff: yes
  - supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql:364-372 (gleich docs/grosses-update.md:3383-3391) — Problem: Die Erklärung zu `subjekt_kein_athlet` > 0 nennt zwei Ursachen: Ein Betreuer hat für sich eingetragen, oder vor 0166 ein Behandelnder für so ein Konto. Es fehlt eine dritte: Das Konto war **Athlet, als es eintrug, und hat seitdem eine andere Rolle**. Abfrage 4 liest die Rolle von heute. Gemessen, zurückgerollt: Ein Athlet, dessen Rolle auf trainer gesetzt wird, ändert danach seine eigene Zeile nicht mehr (`ok 0`). Seine Zeilen zählen in Abfrage 4 als `subjekt_kein_athlet`. · Trigger: Ein ehemaliger Spieler arbeitet heute als Trainer oder Athletiktrainer. HG liest die Zeilen als Missbrauch und löscht per SQL echte Schmerzangaben dieses Menschen aus seiner Zeit als Athlet. Ob es so ein Konto in der echten Datenbank gibt, ist eine Vermutung, ich kann sie nicht prüfen. · Fix: Im Kopf und im Fahrplan je einen Halbsatz ergänzen: „… oder das Konto war beim Eintragen Athlet und hat heute eine andere Rolle (Rolle geändert); dann sind es seine eigenen Angaben.“ · Owner: storage · Class: h — Wortlaut einer Abfrage-Erklärung; gelöscht wird nur auf HGs ausdrückliche Entscheidung. · In diff: yes
  - supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql:213-220 (LAUFZEIT) — Problem: Die Differenzen sind aus den schon gerundeten Werten gebildet. Mit den Rohwerten aus `d2-kosten.txt` (Ausführungszeit minus Auslöserzeiten) ergeben sich 4,5 und 11,2 statt 4,4 und 11,1 ms, 28,7 statt 28,6 ms und 19,2 statt 19,1 ms. „Im Rauschen“ stützt ein einziger Lauf ohne Rolle nur schwach: Alle vier Differenzen sind positiv. Was trägt, ist der Plan: InitPlan mit `loops=1` und die Obergrenze 0,0057 ms je Zeile. · Trigger: keiner im Betrieb; eine Zahl im Kommentar ist eine Zusage. · Fix: Rohwerte nennen oder „aus gerundeten Werten“ dazuschreiben. „Im Rauschen“ durch „höchstens 0,006 ms je Zeile, Rollenfrage einmal je Abfrage (loops=1)“ ersetzen. · Owner: storage · Class: h — Wortlaut, die Aussage (kein Preis je Zeile) bleibt richtig. · In diff: yes
  - Bericht storage Durchgang 2, Why (nicht im Diff) — Problem: „in 13 vorhandenen Regeln inline über `profiles me`“. Live gezählt sind es 11 Regeln außerhalb von `pain_reports`/`rehab_plan_checks` mit `FROM profiles` und `.role)::text`: match_days, monitoring_config, report_config, report_notes, report_snapshots, team_focus_exercises, team_load_config, tracker_name_map, tracker_profiles, tracker_uploads, training_absences. Mit den vier neuen sind es 15. Der Kopf von 0166 sagt nur „u. a.“ und stimmt. · Trigger: — · Fix: Zahl im Bericht berichtigen oder ihre Zählweise nennen. · Owner: storage (Bericht) · Class: h — Zahl in einem Bericht, ohne Wirkung auf Code. · In diff: no

Class closed (je Kontrolle aus Runde 1):
  - **0166, vier Regeln Schmerzbericht/Haken (Befund a): Klasse geschlossen.** Jede Rolle gemessen, Upsert erster und zweiter am Tag, Rollenwechsel und `staff_teams`-Zeile verhalten sich wie die Regel sagt.
  - **load.ts + test-briefing-load.mjs: geschlossen für die Achse des Befunds (`player_id`).** Kein Leser übersehen. Offen, aber nicht Teil des Befunds: Den `injury_id`-Filter derselben Abfrage hält der Test nicht (Mutante B6 bleibt grün).
  - **angriffe.mjs Abschnitt 11 (C1, C3): geschlossen.** C1, C3, C5, C6 rot wie vorhergesagt; Katalog nach allen Läufen byte-gleich.
  - **test-akte-schreibwege.mjs: F1–F6 geschlossen.** Offen sind F7 (benannt im Kopf), die Fehlalarme G1/G2 (Kommentare) und die stillen Formen X1–X4 (Befunde h oben).
  - **Kopf 0166, Rückweg, Fahrplan:** Zahlen und Abfragen stimmen. Offen sind nur zwei Sätze zum Wortlaut (h oben).

Evidence:
  - **Befund a, Probe aus Runde 1 mit jeder Rolle** (`r2-rollen.sql`, `r2-rollen-b.sql`, je eine Transaktion, zurückgerollt; Vorhersage im Dateikopf, alles getroffen). Konten: Athlet A mit offener Verletzung, Athlet B derselben Mannschaft, Trainer, Athletiktrainer (5 `staff_teams`-Zeilen), Physio (5), Admin.
    - T, AT, PH, ADM je: Schmerz an der Verletzung von A, Schmerz ohne Verletzung, Schmerz als Upsert, Haken, Haken als Upsert → alle `ERR 42501`. Eine schon vorhandene eigene Zeile (als postgres angelegt, wie aus der Zeit vor 0166) ändern → `ok 0`, Haken ebenso. Upsert auf diese Zeile → `ERR 42501`. Wirkung als postgres: 0 geänderte Zeilen.
    - A: Schmerz-Upsert an einem Tag ohne Zeile: zuerst `ok 1`, dann 1 Zeile mit pain 2.0; der zweite `ok 1`, weiter 1 Zeile, pain 6.0. Am Tag mit einer Demo-Zeile (heute) ebenso, Ergebnis „1 Zeilen, pain 7.0/zweiter“. Haken-Upsert zweimal `ok 1`, 1 Zeile.
    - B legt Schmerz oder Haken für A an → `ERR 42501`. A schreibt die eigene Zeile B zu → `ERR 42501` (WITH CHECK).
    - A mit `staff_teams`-Zeile seiner Mannschaft: eigener Upsert weiter `ok 1`; für B anlegen → `ERR 42501`.
    - Rollenwechsel (als postgres): A wird trainer → Upsert `ERR 42501`, Haken `ERR 42501`, eigene Zeile ändern `ok 0`. T wird player → T legt für sich an, ohne Verletzung und an der Verletzung von A → `ok 1`. Die Regel fragt also die Rolle von jetzt. Das zweite ist der benannte Rest P9 (Athlet an fremder Verletzung); das Briefing zählt es nicht mehr.
    - B setzt seine eigene Rolle → `ERR 42501`. Dazu gelesen: `authenticated` hat auf `profiles.role` nur INSERT, SELECT und REFERENCES, kein UPDATE. Den Rollenwechsel kann also nur der Dienstzugang auslösen.
  - **Briefing:** Diff von `load.ts` gelesen. Leser in `src` mit `grep -rn "rehab_plan_checks\|pain_reports" src`: genau 7 Treffer, wie im backend-Bericht. Weitere Treffer zu `plan_checks|pain_report|painReport|adherence` liegen nur in Komponenten, die Werte des Laders oder von `akteData` (filtert nach `player_id`) übernehmen. In der Datenbank liest keine Funktion, keine Sicht und keine materialisierte Sicht die beiden Tabellen (0 Treffer in `pg_proc`, `pg_views`, `pg_matviews`).
    - `node scripts/check.mjs briefing-load` → „GRUEN – tsc und 1 Testskripte (34.4 s)“.
    - Mutanten in der Kopie (`r2-mutanten-briefing.mjs`, Vorhersage im Kopf, alle getroffen):
      - B1 (Filter weg): rot, „FAIL A. Therapietreue …“ und C;
      - B3 (`.neq`): rot, A und C;
      - B4 (Schmerz-Filter weg): rot, „FAIL B. Schmerz nur vom Athleten“ und C;
      - B5 (`injury_id` doppelt statt `player_id`): rot, A und C;
      - B2 (`openInj.player_id`, gleichwertig): rot nur über C „Ersetzung greift nicht“, ein lauter Fehlalarm bei einem gleichwertigen Umbau, so angesagt;
      - B6 (`injury_id`-Filter weg): grün, siehe Class closed.

      Bei jeder roten Mutante ist die gemeinte Prüfung (A bzw. B) rot, nicht nur C.
  - **angriffe.mjs Abschnitt 11:** Diff in eine Datei im Scratch-Ordner geschrieben, zuerst nur die Hunk-Köpfe gelesen (alle ab Zeile 892), dann den Diff und die Zeilen 884–1143 gelesen.
    - Basislauf: „OK – 924 Proben“, darin 42 Proben „nur die Regel“ und die 18 neuen Proben zu Schmerzbericht und Haken (Zeilen 844–861), alle „abgewehrt“.
    - C1 (Runde 1, unverändert): „5 von 924“. Rot sind die vier Betreuer bei „eigene Zeile in pain_reports aendern“ (C1 nimmt auch USING die Rolle) und „Athlet ohne Zuordnung: … pB zuschreiben, geschrieben ohne WHERE“.
    - C3: „42 von 924“, genau die 42 Proben „nur die Regel“, 6 Konten × 7 Tabellen.
    - Eigene C5 (Haken-UPDATE: WITH CHECK nur die Rolle, ohne Bindung an `player_id`): vorhergesagt 1, gemessen „1 von 924“, „… rehab_plan_checks pB zuschreiben“.
    - Eigene C6 (Schmerz-INSERT: „keine staff_teams-Zeile“ statt „Rolle player“): vorhergesagt 2, gemessen „2 von 924“, Trainer und Admin „Schmerzbericht fuer sich … anlegen“.
    - **Zustand unverändert:** Katalog (Tabellen- und Spaltenrechte aller Tabellen in `public`, alle Regeln, Zeilenzahlen der 15 Tabellen und von `staff_teams` und `profiles`, 519 Zeilen) vor den fünf Läufen und danach: `cmp` ohne Ausgabe. `authenticated` hat auf den sieben Tabellen weiter kein `d` (`arwDxtm`, bei `injury_notes` `arDxtm`). Das `grant delete` in der Probe läuft innerhalb von `begin … rollback`; `wirkung()` rollt auch die Vorprobe zurück.
  - **test-akte-schreibwege.mjs:** ganz gelesen.
    - Echter Lauf: „OK – 29 Pruefungen gruen“, 33 Aufrufe mit Nutzerzugang (insert 14, update 9, delete 8, upsert 2).
    - Auf einer Kopie (rsync ohne node_modules, .git, .next, .lokal und env-Dateien; node_modules verlinkt) mit `critical-faelle.ts` und `critical-helfer.ts` aus Runde 1: gemeldet F1 (Zeile 6), F4 (27), F5 (30), F2 (16, `created_by` fehlt), F3 (23, `text`) und F6 (33). F7 nicht, wie im Kopf angesagt.
    - Eigene Fälle in `kopie/src/r2/`: G1 und G2 gemeldet (Fehlalarme), G3 still (Nutzlast im äußeren Block, Template ohne `${}`, heil), X1–X4 still (Lücken). Vorhersagen in den Dateien, alle getroffen.
    - Die neue Rollenbedingung erzeugt keinen Fehlalarm. Das Muster für `bindet` liest aus der Anlegeregel nur `player_id`, nicht `me.id`.
  - **Kopf 0166, Rückweg, Fahrplan:**
    - Diff von Migration, Rückweg und Fahrplan ganz gelesen. Die vier Regeltexte in `nachher` (Vorprüfung, Selbstprüfung, Rückweg) entsprechen `pg_policies` live.
    - Abfrage 4 im Kopf ist nach Normalisieren der Leerräume gleich `0166-nicht-athleten` im Fahrplan (`r2-abfragen.mjs` → true). Lokal ergibt sie `pain_reports | 150 | 150 | 0 | - | 0 | 0` und `rehab_plan_checks | 0 | 0 | 0 | - | 0 | 0`, zwei Zeilen wie angegeben.
    - `0166-schreibregeln` nach 0166: 33 Zeilen, die Befehle je Tabelle wie in 0166-C. `0166-zahlen`: 150, 0, 100010, 1000008, keine Zeile mit einem Subjekt außer Athleten.
    - Schritt 1, wörtlich aus dem Fahrplan: 32 Zeilen, alle `t`.
    - Statuszeile 0166 mit den vier Regeln der Fassung 22efd93 (zurückgerollt): `f`, wie der Fahrplan sagt. Ohne Rolle nur im USING der beiden UPDATE-Regeln: `t`. Das ist gleichwertig: Beim UPDATE muss die neue Zeile WITH CHECK bestehen, also gilt die Rolle trotzdem. Kein Befund.
    - Schlussmeldung „27 Schreibregeln auf 13 Tabellen, 22 mit can_treat_player“ nachgezählt: 33 − 6 Vorlagenregeln = 27; 27 − 4 (Schmerzbericht/Haken) − 1 (`injury_notes_insert`, `can_coach_player`) = 22.
    - LAUFZEIT mit Node aus `d2-kosten.txt` nachgerechnet: 64,6 / 71,3 / 60,2 und 55,7 / 74,8 / 46,2 ms stimmen; die Differenzen siehe Befund h.
    - Belegter Satz „wie die Leseregeln von match_days, report_config, training_absences“: alle drei live so (`FROM profiles me … me.role`).
  - **Kette, eine Transaktion, zurückgerollt** (`r2-kette.mjs` → `r2-kette.sql`/`.txt`): `begin;`/`commit;` der Dateien durch Sicherungspunkte ersetzt. Ablauf: Rückweg, Rückweg, 0166, 0166.
    - Start: 33 Regeln, 0166 `true`.
    - Nach dem ersten Rückweg 17 und `false`, dazu die Schlussmeldung aus dem Fahrplan. Nach dem zweiten ebenso.
    - 0166 meldet „Schreibregeln vorher: vorher 15“ und die neue Schlussmeldung, dann 33 und `true`. Der zweite Lauf meldet „nachher 15“, 33, `true`.
    - Katalog danach (519 Zeilen) gegen den vor der Kette: `cmp` ohne Ausgabe.
  - `node scripts/test-migrations.mjs` → „OK – 448 Pruefungen gruen (164 Migrationen)“.
  - **Lokale Daten:** Katalog zum Schluss gegen den Anfang: `cmp` ohne Ausgabe (auch die Zeilenzahlen).
  - **Repo unberührt:** `git status --untracked-files=all --short` und `git diff --exit-code --stat`: keine Ausgabe, Exit 0. HEAD 0845843.

Not checked:
  - PostgREST selbst (HTTP, `Prefer`, die SQL-Form des Upserts): gemessen ist die Regel in SQL, in der Upsert-Form, die angriffe.mjs als PostgREST-Form nennt. „Athlet meldet Schmerz zweimal am selben Tag und hakt Reha ab“ gehört in den Device-Durchgang des Leads, ebenso „Athletiktrainer bestätigt eine Übergabe“.
  - Die echte Datenbank: Ob es dort Zeilen mit einem Nicht-Athleten als Subjekt gibt, auch nach einem Rollenwechsel, ist eine Vermutung, ich kann sie nicht prüfen. `0166-nicht-athleten` bestätigt oder widerlegt sie, ohne Änderung.
  - Die Ketten K2–K7 und d2-k0 von storage, die Lesemengen und die Rechte-Matrix habe ich nicht wiederholt. Die Leseregeln sind gegenüber 22efd93 unverändert, der Diff berührt nur die vier Schreibregeln.
  - Die Mutanten N1, N2, M9 und M12 von storage nicht wiederholt.
  - Das ganze `check.mjs`, `next build`, die App: wie im Brief.
  - Statistik und Ladezeit: Die Zahl der Abfragen im Lader bleibt gleich, es kommt nur ein Filter dazu.

Blocked tool calls: none. Hinweis: Die Selbsttest-Gegenproben von `test-briefing-load.mjs` legen bei jedem Lauf Ordner `briefing-load-*` unter dem System-tmpdir an. Meine Läufe haben mehrere davon hinterlassen, außerhalb von Repo und Scratch. Gelöscht habe ich nichts. Weitere Dateien von mir, alle im Scratch-Ordner `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-a3f-crit2/critical/`: `r2-rollen.sql`, `r2-rollen-b.sql`, `r2-mutanten-briefing.mjs`, `mutante-C5.sql`, `mutante-C6.sql`, `angriffe-basis.txt`, `angriffe-C1/C3/C5/C6.txt`, `r2-katalog.sql`, `katalog-*.txt`, `r2-abfragen.mjs`, `q-*.sql`, `r2-status.mjs`, `s-alt.sql`, `s-using.sql`, `r2-kette.mjs/.sql/.txt`, `angriffe-diff.txt` (Diff von angriffe.mjs ab Zeile 892, ohne Kopf) und die Kopie `kopie/` mit `src/faelle.ts`, `src/helfer.ts`, `src/r2/*.ts`. Der Brief nennt keinen Proben-Ordner in den Records, deshalb liegen sie dort. Der Lead übernimmt, was er als Beleg braucht.

### Device check
**Lead, im Browser gegen `next start` am Stand 0845843, 28.12.2026** (`evidence/ath-a3f/browser.mjs`, Läufe 1 und 2, jede Wirkung in der Datenbank gezählt):
- Physio, Admin und Athletiktrainer tragen je Behandlung, Testergebnis, To-do, Ziel, Reha-Übung, Empfehlung, Übergabe, Anamnese (zweimal, ein Bogen), VBG-Daten, Phase, Rückkehrdatum und Vorgeschichte ein und entfernen, was die App entfernen lässt: wie erwartet.
- Athletiktrainer bestätigt eine Übergabe: `read_by` ist das Konto, der Haken steht im Bild.
- Athlet meldet Schmerz zweimal am selben Tag (zwei Reiter): eine Zeile, letzter Wert gilt. Reha-Haken zweimal: eine Zeile.
- Physio legt eine Verletzung samt erster Phase an.
- Rot in Lauf 1 (2) und Lauf 2 (1) war jedes Mal ein Rest aus dem vorigen Lauf im Skript: Phase stand schon auf RTS, der Haken war schon gesetzt, die Übergabe lag schon da. Ein allererster Lauf brach an einer falschen Reiterauswahl im Skript ab. Kein roter Punkt aus der App.


## Storage report — ath-a3f (Durchgang 3: h-Befunde aus critical Runde 2)

Did:
- `scripts/test-akte-schreibwege.mjs`
  - G1/G2: Neue Funktion `ohneKommentare()`. Sie ersetzt Kommentare durch Leerzeichen gleicher Länge, Zeilenumbrüche bleiben. Strings bleiben lesbar, und ein `//` in einem String gilt nicht als Kommentar (sie nutzt das vorhandene `ueberspringe()`). `lauf()` gibt die bereinigten Quellen an `schreiber()` (Suche nach `.from(`, Empfänger, nächste Methode) und an `pruefeAufrufe()`/`nutzlast()`. Für die nächste Methode muss nichts mehr übersprungen werden: Ein Kommentar ist danach Leerraum, und `^\s*\.(\w+)` überspringt ihn.
  - X1: Konstante `ZUWEISUNG`, einfache oder zusammengesetzte Zuweisung (`+= -= *= /= %= **= <<= >>= >>>= &= |= ^= &&= ||= ??=`), aber nicht `==`, `<=`, `>=`, `!=`. Sie gilt an allen drei Stellen in `nutzlast()` (Neuzuweisung der Variablen, `x.k op=`, `x[k] op=`).
  - X3: `schluessel()` setzt `berechnet` bei einem Teil, der mit `[` beginnt, also auch bei `["text"]: …`. Ein Literal als Nutzlast gibt `berechnet` jetzt weiter; vorher war es fest `false`. Die Meldung heißt jetzt „Nutzlast mit berechnetem Schluessel (x[k] = … oder { [k]: … })“.
  - Kopf: WAS ER IN src SUCHT nennt das Ausblenden der Kommentare (G1/G2). Unter „nicht lesbar“ stehen jetzt die zusammengesetzte Zuweisung und `[k]:` im Literal. Unter WAS ER NICHT SIEHT stehen jetzt X2 (ein Parameter verdeckt eine Variable gleichen Namens), X4 (eine Funktion verändert die Nutzlast zwischen Definition und Aufruf) und ein Regex-Literal mit Anführungszeichen (verschiebt die Erkennung von Strings und Kommentaren, wie schon in `klammer()`). Ein Parser ist nicht eingebaut.
  - 6 neue Selbsttestfälle (29 → 35 Prüfungen):
    - heil: „G1 Kommentare zwischen from und select“, „G2 alter Aufruf im Kommentar“ (`//` und `/* */`);
    - kaputt: „// in einem String ist kein Kommentar“ und „Aufruf nach Blockkommentar in derselben Zeile“, beide erwartet „c.ts:16: injuries .delete() braucht DELETE“. Sie zeigen, dass das Ausblenden keinen echten Aufruf verschluckt. Die Brief verlangte sie nicht, aber ohne sie hätte das Ausblenden selbst keine Gegenprobe.
    - kaputt: „X1 zusammengesetzte Zuweisung patch.text +=“ (erwartet „injury_notes .update(): aendert text“) und „X3 berechneter Schluessel im Literal“ (erwartet „… Nutzlast mit berechnetem Schluessel“).
- `scripts/test-briefing-load.mjs`
  - Im Bestand steht jetzt ein eigener Haken von A an einer früheren Verletzung W (`tag(4)`, im Fenster, an einem Tag ohne andere Haken). Ohne den `injury_id`-Filter zählt A deshalb 3 statt 2.
  - `ohneFilter(tabelle, spalte, wert)` ist verallgemeinert. Neue dritte Gegenprobe „Haken ohne injury_id“. Die Gegenproben stehen jetzt in einer Liste, und die Schlusszeile zählt sie aus dieser Liste („davon 3 Gegenproben“).
  - Kopf (Bestand, A, C) angepasst.
- `supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql`, nur Kommentare:
  - Abfrage 4: dritte Ursache für `subjekt_kein_athlet` > 0. Das Konto war beim Eintragen Athlet und hat heute eine andere Rolle; dann sind es seine eigenen Angaben, kein Missbrauch, nicht deswegen löschen. Dazu der Grund, warum die Abfrage die drei Ursachen nicht unterscheidet: Sie liest die Rolle von heute.
  - LAUFZEIT: Die Differenzen sind jetzt aus den Rohwerten gerechnet und als solche benannt. Statt „im Rauschen“ steht dort jetzt: alle vier Differenzen mit gegen ohne positiv, aus je einem Lauf ohne Rolle, ohne Aussage über die Streuung; es trägt der Plan (InitPlan, loops=1), und selbst die größte Differenz ist höchstens 0,006 ms je Zeile (28,7 ms / 5 000).
- `docs/grosses-update.md` (Schritt 0166-A, Ergebnis Abfrage 4): dieselbe dritte Ursache im Fahrplan. Laut Profil ist das ein docs-Pfad; die Brief hat die Änderung ausdrücklich mir gegeben. LAUFZEIT steht nur in 0166 (grep: kein „Rauschen“, „28,6“, „0,006 ms“ in docs/ und supabase/ außer 0166).

Why: Das sind die h-Befunde aus critical Runde 2, genau im Umfang der Brief.
- G1/G2 waren laute Fehlalarme auf heilem Code.
- X1 und X3 blieben still grün; jetzt werden beide erkannt. X2 und X4 bräuchten einen Parser und sind deshalb nur benannt.
- B6 blieb grün, weil der Bestand nur Haken an einer einzigen Verletzung hatte.
- Die Kommentare in 0166 waren Wortlaut. Zahlen in Kommentaren sind Zusagen, darum neu gerechnet.

Interface: unverändert. Keine Tabelle, Spalte, Regel und kein Recht geändert, keine SQL-Anweisung in 0166 geändert (Beleg unten).

Evidence:
- **0166, keine SQL-Anweisung geändert.** `s3-ohne-kommentare.mjs` entfernt jede Zeile, die mit `--` beginnt.
  - Vorher: 967 Zeilen, davon 439 Kommentarzeilen, 528 bleiben (`s3-0166-vorher.sql`).
  - Nachher: 979 Zeilen, davon 451 Kommentarzeilen, 528 bleiben (`s3-0166-nachher.sql`).
  - `cmp` der beiden Dateien: ohne Ausgabe.
  - Dazu `git diff -U0` auf 0166: nur Zeilen, die mit `--` beginnen (zwei Hunks, Kopfzeilen 218 ff. und 365 ff.).
- **LAUFZEIT mit node aus `d2-kosten.txt`** (Ausführungszeit minus Auslöserzeiten).
  - aendern: 64,647 / 71,342 ms mit Rolle, 60,175 ms ohne;
  - anlegen: 55,667 / 74,846 ms mit Rolle, 46,167 ms ohne.
  - Differenzen roh, gerundet: mit gegen mit 6,7 und 19,2; mit gegen ohne 4,5 bis 11,2 bzw. 9,5 bis 28,7 ms.
  - Aus den gerundeten Werten wären es 6,7, 19,1, 4,4, 11,1, 9,5 und 28,6 gewesen; das ist der alte Text, critical hatte recht.
  - Größte Differenz / 5 000 Zeilen = 0,0057 ms, also höchstens 0,006 ms je Zeile.
- `node scripts/check.mjs akte-schreibwege` → „GRUEN – tsc und 1 Testskripte (2.2 s)“; direkt: „33 mit Nutzerzugang (insert 14, update 9, delete 8, upsert 2), 0 mit Dienstzugang / OK – 35 Pruefungen gruen“.
- `node scripts/check.mjs briefing-load` → „GRUEN – tsc und 1 Testskripte (3.1 s)“; direkt: „OK – 5 Pruefungen gruen (davon 3 Gegenproben)“.
- `node scripts/test-migrations.mjs` → „OK – 448 Pruefungen gruen (164 Migrationen)“.
- **Mutanten** (Runner `s3-mutanten.mjs`, Vorhersage vorher in `s3-vorhersage.md`). Nur auf Kopien im Scratch-Ordner; das Repo wurde dabei nur gelesen. Alle Vorhersagen getroffen; die rote Prüfung ist jeweils die gemeinte:
  - D0 Aufrufliste des echten Laufs (Datei, Zeile, Tabelle, Befehl, Dienstzugang), HEAD-Fassung gegen neue: alt 33, neu 33, gleich: true. Das Ausblenden ändert in src keinen Fund.
  - M1, ohne Ausblenden: 2 von 35, genau „G1 … (heil)“ und „G2 … (heil)“; der echte Lauf blieb grün.
  - M2, Strings auch ausgeblendet: 25 von 35, die 24 Fälle mit Meldung aus den Quellen plus „Akte: Schreibwege gefunden“ (0 Aufrufe).
  - M3, naive `//`-Regex: 1 von 35, „// in einem String ist kein Kommentar“; echter Lauf grün, 33.
  - M4, Blockkommentar bis zum Zeilenende ausgeblendet: 2 von 35, „G1 … (heil)“ und „Aufruf nach Blockkommentar in derselben Zeile“.
  - M5, `ZUWEISUNG` nur `=`: 1 von 35, „X1 …“.
  - M6, `[k]:` nicht als berechnet gewertet: 1 von 35, „X3 …“.
  - B0, gesunde Kopie des Briefing-Tests mit Kopie von load.ts: „OK – 5 Pruefungen gruen“. Das Kopieren selbst ändert also nichts.
  - B6 (critical), Haken ohne `injury_id`-Filter: „FAIL A. Therapietreue …“ (erhalten 3/14) und „FAIL C. Haken ohne injury_id: Ersetzung greift nicht“, ROT 2 von 5. Damit wird B6 an der gemeinten Prüfung A rot.
  - B1, Haken ohne `player_id`-Filter: A (erhalten 5/14) und C „Haken ohne player_id: Ersetzung greift nicht“, 2 von 5.
  - T1, Mutante am Test, Bestand ohne den Haken an W: „FAIL C. Haken ohne injury_id: ohne Filter bleibt die Prüfung grün“, 1 von 5. Die neue Gegenprobe hat also Zähne, und der neue Bestand ist nötig.
- Keine Datenbank benutzt, nichts zurückgesetzt, kein `next build`, nicht die ganze Suite (wie in der Brief).

Questions raised: none.

Blockers: none.

Blocked tool calls: none.

Hinweise für den Lead:
- Geänderte Dateien, nicht committet: `docs/grosses-update.md`, `scripts/test-akte-schreibwege.mjs`, `scripts/test-briefing-load.mjs`, `supabase/migrations/0166_akte_nur_was_die_app_anbietet.sql`. Sonst kein Rest im Worktree (`git status --short --untracked-files=all`: nur diese vier).
- Die Gegenproben von `test-briefing-load.mjs` legen bei jedem Lauf einen Ordner `briefing-load-*` im System-tmpdir an. Meine Läufe haben mehrere davon hinterlassen (2 Läufe direkt bzw. über `check.mjs` und 4 Kopien im Runner: B0, B6, B1, T1). Gelöscht habe ich nichts. Das ist ein Muster des Tests selbst; als h-Befund vorgeschlagen, wenn gewünscht.
- Meine Dateien im Scratch-Ordner: `s3-ohne-kommentare.mjs`, `s3-0166-vorher.sql`, `s3-0166-nachher.sql`, `s3-schreibwege-alt.mjs` (HEAD-Fassung), `s3-vorhersage.md`, `s3-mutanten.mjs`, `s3-m-*.mjs` (D0-alt, D0-neu, M1–M6, B0, B6, B1, T1), `s3-load-heil.ts`, `s3-load-B6.ts`, `s3-load-B1.ts`.
- Bericht storage Durchgang 2, Why: Critical hat dort „13 vorhandene Regeln“ als falsch gezählt gemeldet (live 11; mit den vier neuen 15). Den Bericht im Records-Repo darf ich nicht schreiben, das ist Sache des Leads. Richtig ist: 11 Regeln außerhalb von `pain_reports`/`rehab_plan_checks` mit `FROM profiles … .role` (gezählt von critical, nicht von mir nachgezählt).

**Lead:** Zahl im Bericht storage 2 berichtigt: 11 vorhandene Regeln statt 13 (critical 2, live gezaehlt).


## Documentation report — ath-a3f (mit ath-d1v, ath-4ln)

Did:
- `ARCHITEKTUR.md`, Zeile „Wer darf in der Datenbank die Akte schreiben …“: je Befehl statt `for all` (0166, 33 Regeln auf 15 Tabellen, 27 Schreibregeln der Akte, davon 22 mit `can_treat_player`); wer was löscht (niemand auf 7 Tabellen, zweite Schicht über Tabellenrecht); Schmerzbericht und Reha-Haken nur vom Athleten (Rolle `player`); Briefing zählt nur eigene Haken (`lib/briefing/load`, `loadPlayerBriefing`, `test-briefing-load.mjs`); statische Prüfung `test-akte-schreibwege.mjs`; Lesen und eigene Akte; Grenzen neu geschrieben (Admin-Standardvorlage, vorhandene Zeilen, Spalten, P9, ath-n0a, ath-88g). Alte Angaben „14 Regeln“ und „drei der 14 … ath-a3f“ ersetzt.
- `docs/aenderungen.md`: eine Zeile `task/ath-a3f-akte-sperren` (28.12.), Migration 0166, schließt ath-a3f, ath-d1v, ath-4ln, mit Grenzen.
- `docs/datenschutz/gesundheitsdaten.md`: neuer Abschnitt „… (seit 0166)“ mit Tabelle Anlegen/Ändern/Löschen je Tabelle, zweiter Schicht und Grenzen; im Abschnitt 0164 den Verweis auf ath-a3f/ath-d1v auf den neuen Abschnitt umgestellt.
- `docs/fehlerarchiv.md`: eine Zeile (critical 1, Klasse a) mit den Mustern „Halb umgestellt; Prüfwerkzeug ohne Zähne“ (C1/C3 blieben grün).
- `docs/grosses-update.md`: nicht geändert.

Why:
- Diff und Berichte (storage 1–3, backend 1, critical 1–2, Browser-Durchgang des Leads). Zahlen aus den Berichten: 33 Regeln, 27/22 (von critical nachgezählt: 33 − 6 − 5), 33 Schreibaufrufe, 35 Prüfungen, 924 Proben, 18 Abweichungen der Lesemengen (0 unerwartet), 5 Prüfungen/3 Gegenproben im Briefing-Test, 16 rote Proben an `22efd93`, C1 5 / C3 42. Nichts geschätzt; INSERT 13 + UPDATE 8 + DELETE 6 = 27 nachgerechnet.
- Der Plan sagt „nur der Athlet“; der Diff (Durchgang 2) verlangt zusätzlich die Rolle `player`, das steht so in den Docs. `angriffe.mjs` habe ich nicht geöffnet, Angaben dazu nur aus den Berichten.
- Namen geprüft: `loadPlayerBriefing`, `scripts/test-briefing-load.mjs`, `scripts/test-akte-schreibwege.mjs`, `supabase/rueckweg/0166_rueckweg.sql` existieren; Abfrage `0166-nicht-athleten` steht in `docs/grosses-update.md`.
- Nichts über die echte Datenbank als Tatsache; Zeilen mit Nicht-Athlet als Subjekt sind als Vermutung mit der Abfrage `0166-nicht-athleten` gekennzeichnet.
- Geprüft: `node scripts/test-migrations.mjs` → „OK – 448 Pruefungen gruen (164 Migrationen)“; `node scripts/test-belege.mjs` → „ok – Belege-Ratsche haelt (unbelegt 0 von 61 Quellenangaben, 46 gelesene Quellen)“.

Left for the lead: keine Statuswörter („CI grün“, „freigegeben“) geschrieben. Die Zeile in `docs/aenderungen.md` nennt den Browser-Durchgang am Stand `0845843` als Tatsache; kommen weitere Commits dazu, ist der Stand dort zu aktualisieren.

Task summary (draft for the user):
- Über die Schnittstelle löscht in der Akte niemand mehr eine Verletzung, Phase, Anamnese, Empfehlung, Notiz, einen Schmerzbericht oder Reha-Haken; die App bot das nie an (Migration 0166).
- Schmerzbericht und Reha-Haken trägt nur der Athlet für sich ein; vorher konnte jedes Konto sie für sich anlegen, und das Briefing zählte sie als Therapietreue. Das Briefing zählt jetzt nur Haken des Athleten selbst.
- Notiz-Text lässt sich nicht ändern; „gelesen“ (Übergabe bestätigen) setzt nur ein Athletiktrainer oder Admin, der den Athleten behandelt. Standardvorlagen ändert und löscht niemand; Admin, Physio oder Athletiktrainer lesen die eigene Akte nicht mehr direkt.
- Zum Durchklicken (lokal): Athlet (iPhone) meldet Schmerz zweimal am selben Tag und hakt Reha ab; Physio (iPad) legt Verletzung, Behandlung, Test, Ziel an; Athletiktrainer (iPad) bestätigt eine Übergabe.
- Grenzen: Ein Admin legt weiter Standardvorlagen an; Zeilen, die Betreuer vor 0166 für sich eingetragen haben, bleiben (Abfrage `0166-nicht-athleten`, ob es sie gibt, ist Vermutung).

Questions raised:
- `docs/grosses-update.md` Abschnitt 0164 (Zeile ~2823) sagt weiter „Nicht Teil, offen: Schmerzmeldungen, Reha-Häkchen … (ath-a3f)“. Für den Stand nach 0164 stimmt es; nach 0166 ist es erledigt. Storage hat dort einen Hinweis nach 0164-C ergänzt; ob der Satz selbst angepasst wird, entscheidet der Lead. Kein falscher Satz gefunden, den ich ändern müsste.
- Storage 1 meldete, die Lehre aus 0154 (`set local search_path`) sei in der ersten Fassung von 0166 nicht übernommen worden (Familie „Halb umgestellt“); der lokale Stand stammte aus der Fassung ohne die Zeile, nach `supabase db reset` führt `supabase_migrations` die neue. Ich habe dafür keine eigene Zeile im Fehlerarchiv angelegt, weil es vor dem Einspielen gefunden und behoben wurde; Lead entscheidet.
- Befund-Beads laut Berichten (nicht von mir angelegt): Kaskade beim Löschen eines Betreuerkontos auf Vorlagen und ausgefüllte Bögen; Admin ändert/löscht fremde eigene Vorlagen; `markUebergabeRead` meldet Erfolg bei 0 Zeilen; statische Prüfung ohne Parser (X2, X4, F7); Tempordner `briefing-load-*` im System-tmpdir (Gegenproben von `test-briefing-load.mjs` räumen nicht auf).
- Gesundheitsdaten: keine echten Daten berührt; Datenschutz-Hinweis für HG (vorhandene Zeilen mit Nicht-Athlet als Subjekt, Löschung nur auf HGs Entscheidung) steht in `gesundheitsdaten.md`.

Blocked tool calls: none

### CI
GitHub Actions startet keine Läufe (Abrechnung). Ersatz lokal, am zusammengeführten Stand 1b5bdb3 (`review/sammelprobe8` = entwicklung 931d15c + 69cd350), 28.12.2026: 166 von 166 Migrationen von null, Demodaten, `angriffe.mjs` 996 Proben grün, `pruefe.mjs` 0, Schritt-1-Abfrage 34 von 34 true, `tsc` 0, 140 Testskripte 0 rot, `next build` 0. Die Browser-Messung lief am Stand 0845843; danach kamen nur Prüfskripte, Kommentare in 0166 und Dokumentation dazu (`git diff --stat 0845843..69cd350`: keine Datei unter `src/`).
