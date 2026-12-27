# Report — ath-pz7.17

Plan: `hg/implementation_plan/ath-pz7.17.md`. Planprüfung: `evidence/ath-pz7.17/planpruefung-1.md`.

### Dispatched
- critical Planprüfung, 27.12.2026: concerns (10 b, 4 h), eingearbeitet
- storage 1, 27.12.2026: fertig
- critical Diff-Prüfung Runde 1 (deep), 27.12.2026: gestartet

### Specialist reports

## Storage report — ath-pz7.17 (Durchgang 1)

Did:
- **`supabase/migrations/0154_leserechte_trainingstabellen.sql`** (neu): Die Leseregeln von topup_runs, warmup_completions, exercise_selections, exercise_settings, training_notes und pain_reports lauten jetzt `player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())` (Namen bleiben: topup_runs_select, warmup_completions_select, sel_select, exset_select, notes_select, pain_reports_select). `topup_runs_write` und `warmup_completions_write` (`for all`) sind in `_insert`, `_update` und `_delete` aufgeteilt; die Bedingung steht wörtlich da: `public.is_admin() and public.can_view_player(player_id)`. pain_reports bekommt keine Löschregel (F11). Aufbau wie 0153:
  - Selbstprüfung lesbare_spieler gegen can_view_player, mit Kontenauswahl wie 0153. Auf einer leeren Datenbank bricht sie nicht ab.
  - Sperren mit `lock_timeout 5s`.
  - Regelvergleich vorher/nachher (19 → 23 Regeln, Text aus pg_policies). Ein zweiter Lauf meldet „schon eingespielt“.
  - Im Kopf: Regeln mit Datei:Zeile, Zählabfrage, gemessene Zahlen.
- **`supabase/rueckweg/0154_rueckweg.sql`** (neu): stellt die 19 Regeln von vorher wörtlich wieder her, auch die beiden `for all`.
- **`supabase/migrations/0155_anon_ohne_rechte.sql`** (neu, F1–F5): eine Transaktion, alles in einem do-Block:
  - (0) Notice mit `current_user` und Superuser-Flag.
  - (1) Sicherung des Ist-Stands in `rechte_sicherung.vor_0155`, mit `on conflict do nothing`: rel, att, proc, defacl von postgres.
  - (2) Wirksame Rechte jeder Rolle außer anon vorher, in einer temporären Tabelle.
  - (3) Ausdrückliche Vergabe an authenticated und service_role nur dort, wo PUBLIC der einzige Weg war. Lokal: 0 Fälle.
  - (4) Entzug:
    - `revoke all on all tables/sequences/routines in schema public from anon, public`;
    - Spaltenrechte einzeln;
    - Standardrechte von postgres in public (Tabellen, Sequenzen, Funktionen, Typen für anon);
    - global (F4): Funktionen `revoke execute … from public`, dazu anon.
  - (5) Selbstprüfung, bricht ohne Änderung ab:
    - (a) keine andere Rolle verliert oder gewinnt etwas, außer den benannten Systemrollen, die EXECUTE nur über PUBLIC hatten;
    - (b) kein Eintrag für anon oder PUBLIC in relacl, attacl, proacl, nspacl (außer USAGE), typacl (außer USAGE), pg_default_acl von postgres (global und public; außer Typ-USAGE für PUBLIC); die globale f-Zeile muss existieren; anon ist Mitglied keiner Rolle;
    - (c) anon darf wirksam nichts.
  - Gemeldet, nicht geändert: Standardrechte von supabase_admin in public und von postgres in storage.
- **`supabase/rueckweg/0155_rueckweg.sql`** (neu, F6): spielt den gesicherten Stand je Objekt zurück. Verglichen wird nach Empfänger, Recht und Weitergaberecht; erst revoke, dann grant, dann eine Prüfschleife. Die Sicherung bleibt stehen.
- **`src/lib/supabase/selectIn.ts`** (F12): `selectIn`, `selectInBetween` und `selectAll` holen zuerst die erste Seite. Gezählt wird nur, wenn sie voll ist, danach kommen die übrigen Seiten gleichzeitig. Bisher lief die Zählung neben der ersten Seite, obwohl der Kopfkommentar schon „erst die erste Seite“ sagte. Die Überschrift im Kopf ist berichtigt.
- **`scripts/test-selectall.mjs`**:
  - Die Attrappe zählt Anfragen und Rückwege (`_anfragen`, `_runden`) und erkennt eine Zählung neben einer offenen Seite (`_zaehlungNebenSeite`). Mit `zaehlFehler` scheitert die Zählabfrage.
  - Die Fälle 0/999/1000/1001/2000/2500 laufen für alle drei Funktionen: alle Zeilen, keine doppelt, Anfragen/Rückwege.
  - 400 Werte unter 1000 Zeilen ergeben 3 Anfragen in Teilabfragen 150/150/100.
  - Ein Fehler der Zählabfrage wird geworfen.
  - Die alten Zeilen 192–194 sind umgestellt („eine Anfrage, ein Rückweg, keine Zählung“), nicht ergänzt.
  - `SELECTIN=<datei>` lässt dieselben Prüfungen gegen eine andere Fassung laufen.
- **`scripts/sicherheit/angriffe.mjs`**: neuer Abschnitt „0. Rechte von anon und PUBLIC“ (F10).
  - Zurückgerollt legt er als postgres eine Probetabelle, -sequenz, -sicht und -funktion an.
  - Er liest relacl, attacl, proacl, nspacl, typacl und pg_default_acl über `aclexplode`, dazu die Mitgliedschaft von anon und die wirksamen Rechte über `has_*_privilege`.
  - Gegenseite („geht“): Die Probe sieht Objekte, authenticated darf die neue Tabelle lesen und `lesbare_spieler()` ausführen.
  - Optionen: `--nur-rechte` und `--zusatz <datei.sql>` (Gegenproben).
- **`scripts/sicherheit/messwerte-rechte.mjs`**: Die sechs Tabellen sind in `TABELLEN` aufgenommen. Für exercise_selections und exercise_settings gibt es einen `nr`-Schlüssel ohne Datum: Jede Saatzeile bekommt einen eigenen Wert aus der Liste, jede angelegte Zeile den Wert dahinter, mit Abbruch, wenn die Liste zu kurz ist. Der Kopf ist angepasst.
- **`scripts/datenschutz/pruefe.mjs`** (F7, eine Zeile plus Kommentar): Die Q3.S-Konstruktion gibt anon in derselben zurückgerollten Transaktion `grant select on public.${tab}`. Den Teil `--bericht` habe ich nicht angefasst.
- **`scripts/test-migrations.mjs`**: neuer Abschnitt 5 „anon ohne Rechte“, mit Selbsttest (11 Fälle, heil und kaputt, jeder mit der erwarteten Meldung).
  - a) In der Übersicht 2.1 (Einspielreihenfolge) steht die Datei mit `revoke all on all tables in schema public from anon` nach jeder Datei, die anon oder PUBLIC etwas gibt (heute 0138 auf main, 0153 im Plan).
  - b) Ab der Nummer nach 0155 braucht jede `create [or replace] function public.X` (ohne Trigger-Funktionen) in derselben Datei `grant execute on function public.X`. Keine Anweisung gibt anon oder PUBLIC etwas, auch nicht über `alter default privileges` oder eine Rollenmitgliedschaft.
- **`docs/grosses-update.md`** (nur Abschnitt 2, nötig, damit `test-migrations` grün wird):
  - zwei Zeilen in 2.1 nach 0153: `| 0154 | Leseregeln der Trainingstabellen | frei, nach 0153 | 0138 | nein | \`0154_rueckweg.sql\` |` und `| 0155 | \`anon\` ohne Rechte | frei, **als letzte**; nach jedem erneuten Einspielen von 0138 oder 0153 noch einmal | 0153, 0154 | nein | \`0155_rueckweg.sql\` |`;
  - zwei Haken in 2.5 nach dem 0153-Haken, mit den Dateinamen, den erwarteten Meldungen und dem Satz zum erneuten Lauf. Den Rest der Doku zeigt der Abschnitt „Für den Docs-Durchgang“ unten.

Why:
- 0154 ist das Muster aus 0138/0153 für die sechs Tabellen, die noch je Zeile `can_view_player` fragen. Beide `for all`-Regeln mussten geteilt werden, sonst gälte die Prüfung je Zeile beim Lesen weiter. Die Schreibbedingung liegt in der Lesebedingung, also verliert niemand das Lesen; der Mengenvergleich zeigt 0 Abweichungen.
- 0155: Kein Weg der App braucht anon (Planprüfung). Das habe ich nachgeprüft:
  - Anmeldung: `loginToEmail` rechnet nur, `signInWithPassword` geht über die Auth-API.
  - Tokenseiten: Dienstschlüssel.
  - Neue Konten: Trigger, für den EXECUTE nicht geprüft wird.
  - Die Konten-Probe unten belegt alle drei Wege.
- Nummern: 0154 sind die Leseregeln, 0155 der Entzug, weil der Entzug nach 0153 als letzte Migration laufen muss (F1).
- selectIn: Unter 1000 Zeilen fällt die zweite Anfrage weg. Der Preis ist ein Rückweg mehr bei voller erster Seite (Zahlen unter Evidence).

Interface:
- **Leseregeln (0154):** topup_runs_select, warmup_completions_select, sel_select, exset_select, notes_select, pain_reports_select = `player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())`. Schreibregeln: `topup_runs_insert/_update/_delete`, `warmup_completions_insert/_update/_delete` = `public.is_admin() and public.can_view_player(player_id)`. Wer was sieht oder schreibt, bleibt gleich; Spalten und Tabellen auch.
- **Rechte (0155):**
  - anon hat in `public` kein Recht auf Tabellen, Sichten, Sequenzen, Spalten oder Funktionen. Ein Aufruf ohne Sitzung bekommt 42501, keine leere Liste.
  - PUBLIC führt in `public` nichts mehr aus.
  - **Neue Funktionen von postgres haben kein PUBLIC EXECUTE mehr (global, alle Schemata):** Jede neue Funktion braucht `grant execute on function public.X(...) to authenticated[, service_role]` in ihrer Migration; `test-migrations` prüft das ab 0156.
  - Neue Tabellen von postgres in public bekommen weiter die Standardrechte für authenticated und service_role (von der Probe belegt).
  - Neu: Schema `rechte_sicherung`, Tabelle `vor_0155(art, objekt, teil, acl aclitem[], gesichert_am)` als Sicherung für den Rückweg. RLS ist an, und anon, authenticated, service_role und authenticator haben kein Recht darauf.
- **selectIn/selectInBetween/selectAll:** gleiche Signatur und gleiche Zeilen. Unter 1000 Treffern je Teilabfrage (150 Werte) ist es 1 Anfrage statt 2.
- **Prüfwerkzeuge:**
  - `angriffe.mjs [--nur-rechte] [--zusatz <datei.sql>]`;
  - `test-selectall.mjs` mit `SELECTIN=<datei>`;
  - `messwerte-rechte.mjs` mit 15 Tabellen.
- **Reihenfolge zum Code:** 0154 frei, 0155 frei. Der Code braucht keine der beiden, und keine entfernt etwas, das der alte Code liest; die selectIn-Änderung ist unabhängig. Im Fahrplan: 0154 nach 0153, 0155 als letzte, nach jedem erneuten 0138/0153 noch einmal.

Evidence (alles lokal, Demo-Daten, Postgres 17.6, eingespielt als postgres, Superuser f):

- **0155 lokal** (nach 0153, vor 0154):
  - Lauf: COMMIT. „0 Rechte ausdruecklich gegeben“.
  - Benannte Ausnahmen: 25 Rollen verlieren je 33 Funktionen in public, die sie nur über PUBLIC hatten: authenticator, dashboard_user, pgbouncer, supabase_auth_admin, supabase_etl_admin, supabase_functions_admin, supabase_privileged_role, supabase_read_only_user, supabase_replication_admin, supabase_storage_admin und 15 pg_-Rollen.
  - Gemeldet, nicht geändert: „Standardrecht von postgres in storage“ und „von supabase_admin in public, Arten f,r,S, gibt anon oder PUBLIC Rechte“. Schluss: „anon und PUBLIC ohne Rechte in public; Selbstpruefung ohne Abweichung.“
  - Rechte-Abzug aller Rollen (eine Zeile je Recht), vorher → nachher: weg 5 539, neu 1 (`postgres * f postgres EXECUTE`, die globale Zeile). Bei authenticated, service_role, postgres und supabase_admin ändert sich nichts. anon behält nur USAGE auf das Schema public und auf Typen.
  - Ein zweiter und ein dritter Lauf (nach Rückweg und neu): gleiche Meldungen; der Abzug ist byte-gleich (`cmp` leer).
  - Gegenproben gegen die Selbstprüfung, jede brach ohne Änderung ab (Abzug danach byte-gleich zum Ausgangsstand):
    - M1, Entzug auf Routinen weggelassen → „71 Rechte von anon oder PUBLIC bleiben stehen“ (38 anon + 33 PUBLIC);
    - M2, nebenbei `grant select on profiles to dashboard_user` plus `revoke execute on can_view_player from authenticated` → „31 Rechte anderer Rollen haetten sich geaendert“, mit beiden Fällen in der Liste;
    - M3, globales Funktions-Standardrecht weggelassen → „Standardrecht postgres global f: keine Zeile, also PUBLIC EXECUTE eingebaut“.
- **Rückweg 0155:** „747 Rechte zurueckgestellt“. Mit node nachgerechnet: 83·8−1 + 38 + 33 + 12 + 1 = 747. „alle gesicherten Objekte wieder wie vor 0155“. Abzug danach gegen vorher: 31 295 gegen 31 295 Zeilen, weg 0, neu 0. Ein zweiter Lauf: „0 Rechte zurueckgestellt“. Danach ist 0155 erneut einspielbar.
- **0154:**
  - Lauf: „Selbstpruefung, 28 Konten geprueft, keine Abweichung“, „Regeln der sechs Tabellen umgestellt“. Ein zweiter Lauf: „0154 ist schon eingespielt: Regeln wie nach 0154, nichts geaendert“.
  - Zählabfrage aus dem Kopf: vorher `1 | 19 | 2 | 0 | 0`, nachher `1 | 23 | 0 | 0 | 6` (beides gemessen, das Vorher nach dem Rückweg).
  - Dauer eines ganzen Laufs: 467, 433 und 454 ms (mit docker exec).
- **Mengenvergleich `messwerte-rechte.mjs`**, aufgenommen nach 0155 und vor 0154 (F7):
  - Umfang: 14 Rollen, 15 Tabellen, 15 870 Proben, GRUEN.
  - Nach 0154 von Hand: „Regeln: anders (55 → 59 Policies) · Verglichen: 210 Lesemengen, 15660 Schreibproben; 0 Abweichungen · GRUEN“.
  - Mit allen Zugängen abgelaufen und inaktiv (`--zusatz`, zurückgerollt): Aufnahme vor 0154, Vergleich nach 0154: 0 Abweichungen.
  - Gegenprobe mit absichtlich zu weiter Leseregel auf topup_runs (`or player_id = <athlet_ohne>`): „ROT … 10 Abweichungen“, jede in der Form `<konto>|topup_runs|lesen: +1 {"athlet_ohne":1}` (Admins sahen die Zeile schon). Ein erster Gegenproben-Versuch mit einer Unterabfrage auf profiles blieb grün, weil die Unterabfrage selbst unter RLS läuft; das steht im Kommentar der Scratch-Datei.
  - Rückweg 0154 zweimal (NOTICE „does not exist, skipping“ beim zweiten Lauf), dann: „Regeln: gleich wie bei der Aufnahme … 0 Abweichungen“.
- **explain (analyze)** vor und nach 0154. Die Zeilen sind erzeugt und zurückgerollt: topup_runs 15 006, warmup_completions 29 930, exercise_selections 16 400, exercise_settings 1 804, training_notes 20 500, pain_reports 14 906. Median aus 5 Läufen, ms; die Formen stammen aus den Aufrufstellen.

  | Abfrageform | vorher | nachher | can_ im Plan vorher → nachher |
  |---|---|---|---|
  | topup loadData.ts:174 (Mannschaft, AT, 1000 Zeilen) | 456,5 | 6,4 | JA → nein |
  | topup loadData (Trainer) | 174,7 | 4,1 | JA → nein |
  | topup briefing/load.ts:139 (Athlet) | 1,1 | 0,0 | JA → nein |
  | warmup trainingDay.ts:110 (Athlet) | 0,2 | 0,0 | JA → nein |
  | exercise_selections trainingDay.ts:179 (Athlet) | 1,4 | 0,0 | JA → nein |
  | training_notes trainingDay.ts:191 (Athlet, ohne player_id) | 1,1 | 0,2 | JA → nein |
  | exercise_settings trainingDay.ts:279 (Athlet) | 1,4 | 0,0 | JA → nein |
  | pain_reports briefing/load.ts:412 (Athlet) | 0,1 | 0,0 | JA → nein |
  | pain_reports akteData.ts:233 (Physio) | 31,8 | 1,5 | JA → nein |
  | `select *` je Tabelle × AT/Trainer/Athlet (18 Formen) | 253,5 … 4 737,8 | 1,3 … 5,3 | JA → nein, in allen 18 |

  Zeilenzahlen je Form vorher und nachher gleich. Lokale Zeiten vergleichen zwei Stände und sagen nichts über die echte Datenbank.
- **selectIn:**
  - `node scripts/test-selectall.mjs` → „OK – 114 Pruefungen gruen“.
  - Gegenprobe mit der Fassung aus HEAD (`SELECTIN=<scratch>/selectIn-alt.ts`) → „42 von 114 fehlgeschlagen“. Rot sind genau Anfragen/Rückwege und „keine Zählung neben einer offenen Seite“; die Vollständigkeitsprüfungen bleiben bei beiden Fassungen grün, wie gewollt. Beispiele:
    - `selectAll 999: Anfragen/Rueckwege erwartet [1,1] erhalten [2,1]`;
    - `selectAll 1000: erwartet [2,2] erhalten [2,1]`;
    - `2500: erwartet [4,3] erhalten [4,2]`;
    - `400 Werte: drei Anfragen, keine Zaehlung erwartet [3,0] erhalten [6,3]`.
  - Abtausch (aus der Attrappe, Anfragen/Rückwege alt → neu):

    | Treffer je Teilabfrage | alt | neu |
    |---|---|---|
    | 0 | 2/1 | 1/1 |
    | 999 | 2/1 | 1/1 |
    | 1000 | 2/1 | 2/2 |
    | 1001 | 3/2 | 3/3 |
    | 2000 | 3/2 | 3/3 |
    | 2500 | 4/2 | 4/3 |
    | 10 096 (load_entries) | – | 12 Anfragen in 3 Rückwegen |

    Die Dauer eines Rückwegs habe ich nicht gemessen (lokal ohne Netzstrecke).
- **Rechteprobe `angriffe.mjs --nur-rechte`:** 4× abgewehrt, 3× geht, „OK – 7 Proben“. Gegenproben einzeln, jede mit der roten Zeile:
  1. `grant select (id) on public.profiles to anon` → `!!! OFFEN anon/PUBLIC in Rechtelisten … att|profiles.id|anon|SELECT` und wirksam `att|profiles.id|SELECT`.
  2. neue Sequenz plus `grant usage … to anon` → `rel|zz_gegen_seq|anon|USAGE`, wirksam `seq|zz_gegen_seq|USAGE`.
  3. `grant execute on function public.lesbare_spieler() to public` → `proc|lesbare_spieler()|PUBLIC|EXECUTE`, wirksam `proc|lesbare_spieler()|EXECUTE`.
  4. `alter default privileges for role postgres in schema public grant select on tables to anon`, dann die Probetabelle → `rel|zz_rechte_probe|anon|SELECT`, `rel|zz_rechte_probe_v|anon|SELECT`, `defacl|postgres public r|anon|SELECT`, wirksam 4 Zeilen.
  5. (zusätzlich) `grant authenticated to anon` → `mitglied|authenticated|anon|MEMBER`, wirksam 3 920 Zeilen.
  6. (zusätzlich) `alter default privileges for role postgres grant execute on functions to public` → `defacl|postgres * f|PUBLIC|EXECUTE (keine Zeile, also eingebauter Standard)` und `proc|zz_rechte_probe_f()|PUBLIC|EXECUTE`.

  Erster Lauf: 2 rote „geht“-Zeilen, weil die Probe selbst falsch verglich (`boolean || text` ergibt „true“, nicht „t“). Korrigiert, mit Kommentar im Code.
- **Konten-Probe (F8)**, `scripts/stack-env.sh node <scratch>/konto-probe.mjs`, über die Auth-API und supabase-js, Passwörter zufällig und nie ausgegeben, nach 0155: alle 18 Punkte ok, GRUEN.
  - Konto anlegen (Admin-API); das Profil legt handle_new_user an (Rolle player).
  - Anmelden; eigenes Profil lesen.
  - Passwort selbst ändern (`updateUser`), neu anmelden; Passwort durch Admin setzen, neu anmelden; das alte Passwort geht nicht mehr.
  - anon ohne Sitzung: profiles, wellness_entries, topup_runs und pain_reports → 42501; `rpc lesbare_spieler` und `rpc vbg_purge_consent_proof` → 42501.
  - Der Dienstschlüssel liest vbg_consents.
  - Konto löschen; das Profil ist weg (0 Zeilen).
- **`pruefe.mjs` (F7):** Ohne die neue Zeile lässt die Konstruktion anon nach 0155 nichts lesen. Belegt mit psql: RLS aus auf wellness_entries, `set local role anon`, `select count(*)` → `ERROR: permission denied for table wellness_entries`. Mit der Zeile, nach dem Reset: „Q3.S Selbstprobe ok: mit RLS aus sieht anon 3006 fremde Zeilen in wellness_entries.“, „… 36 fremde Zeilen in injury_phases.“, „Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt.“, Exitcode 0.
- **test-migrations:**
  - `node scripts/test-migrations.mjs` → „OK – 435 Pruefungen gruen (155 Migrationen)“; die 11 Selbsttestfälle des neuen Abschnitts sind darin.
  - Vor den Fahrplanzeilen rot mit genau den zwei erwarteten Meldungen (0154/0155 weder in Marke noch Übersicht; „0155_anon_ohne_rechte.sql fehlt in der Übersicht, 0153_leserechte_messwerte.sql gibt anon oder PUBLIC ein Recht“).
  - Gegenprobe am echten Fahrplan (Kopie mit 0155 vor 0153, `FAHRPLAN=…`) → „0155_anon_ohne_rechte.sql steht in der Übersicht vor 0153_leserechte_messwerte.sql, das anon oder PUBLIC ein Recht gibt – 0155 muss danach laufen“, 1 von 435 rot.
- **Von null an:** `supabase db reset` (Ausgabe in eine Datei im Scratch):
  - Alle 155 Migrationen liefen durch; „0154: keine Profile, die Selbstpruefung hat nichts zu pruefen.“; 0155 mit denselben Meldungen wie oben; „Finished supabase db reset“.
  - Danach `scripts/stack-env.sh node scripts/lokal-aufsetzen.mjs`, Ausgabe in eine Datei.
  - Stand am Ende: 155 Migrationen (max 0155), 86 Profile, 82 Spieler, 5 Mannschaften, 0154 und 0155 eingespielt. Nach dem Reset liefen Rückweg 0154 und 0154 noch einmal (Zählabfrage, siehe oben).
- **Schritt-1-Vorschläge lokal geprüft:** `m0154` und `m0155` (Text unten) beide `t`.
- **Gelaufene Prüfungen** (nach dem Reset, außer wo genannt):
  - `npx tsc --noEmit`: ohne Ausgabe, Exitcode 0.
  - `node scripts/check.mjs migrations`: GRUEN (auch nach der letzten Kopfänderung an 0154).
  - `node scripts/check.mjs selectall`: GRUEN.
  - `node scripts/check.mjs`: „GRUEN – tsc und 118 Testskripte (187.9 s)“.
  - `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs`: „OK – 114 Proben“.
  - `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs`: Exitcode 0, siehe oben.
- **Nicht gelaufen (nicht meine Schritte):** `next build`, device und Ladezeit im Browser. `messwerte-rechte.mjs` habe ich nach dem Reset nicht erneut aufgenommen: Die Demodaten haben neue IDs, die Aufnahme von vorher passt nicht mehr.

**Für den Docs-Durchgang (`docs/grosses-update.md`), fertig zum Einfügen:**
- Text in Abschnitt 2: „14 Migrationen“ wird zu 16 (Zeilen 24, 38, 50). 2.5 heißt dann „0133, dann 0153, 0154, 0155“ oder wird nach F1 zu einem eigenen Schritt nach 2.5. Meine zwei Haken bleiben dabei, wie sie sind, nur innerhalb von Abschnitt 2 und nach dem 0153-Haken von 2.5; `test-migrations` prüft die Reihenfolge in der Übersicht 2.1, nicht die Stelle der Haken.
- Schritt 1 (Abfrage `schritt-1`), zwei Zeilen, lokal beide `t` nach dem Einspielen:
  - `(select count(*) from pg_policies where schemaname = 'public' and position('lesbare_spieler' in qual) > 0 and tablename in ('topup_runs', 'warmup_completions', 'exercise_selections', 'exercise_settings', 'training_notes', 'pain_reports')) = 6 as "0154"`
  - `(not has_function_privilege('anon', 'public.lesbare_spieler()', 'execute') and not has_table_privilege('anon', 'public.profiles', 'select') and exists (select 1 from pg_default_acl where defaclrole = 'postgres'::regrole and defaclnamespace = 0 and defaclobjtype = 'f')) as "0155"`

  Vorher ist beides f (vor 0155 hatte anon EXECUTE auf lesbare_spieler aus 0138, lokal im Abzug gesehen; vor 0154 ist regeln_je_abfrage 0). Danach heißt es in 2.5 „alle 23 auf true“ statt 21.
- 0153-a2 bekommt einen Satz: „Vor 0155 `anon_exec t`; nach 0155 `f` (0155 entzieht es). Läuft 0153 nach 0155 noch einmal, danach 0155 noch einmal.“
- Zählabfragen: 0154: Abfrage im Kopf der Datei (Zeilen 70–88), Soll vorher `1 | 19 | 2 | 0 | 0`, nachher `1 | 23 | 0 | 0 | 6`. 0155: Abfragen a) und b) im Kopf der Datei (Rechte von anon/PUBLIC je Objekt mit Vergeber und Eigentümer; pg_default_acl; Erweiterungsobjekte in public), mit lokalen Erwartungswerten.

  Auf der echten Datenbank sind andere Werte möglich (Vermutung, nicht geprüft): andere Standardrechte, Erweiterungsobjekte in public, eine andere einspielende Rolle. Die Abfragen zeigen das vorher.
- Rückwege für 2.6:
  - `| 0154 | – | nichts; die Leseregeln fragen wieder je Zeile |`
  - `| 0155 | – | nichts; anon und PUBLIC haben ihre Rechte von vorher wieder (aus rechte_sicherung.vor_0155). **Nur mit 0155 vorher eingespielt**; bricht ohne Sicherung ab |`
  - Reihenfolge: Erst Rückweg 0155, dann Rückweg 0154 ist nicht nötig (unabhängig). Rückweg 0153 oder ein erneutes 0138/0153 → danach 0155 noch einmal.

Questions raised:
- **Standardrechte außerhalb von 0155** (gemeldet, nicht geändert, wie im Plan): supabase_admin gibt neuen Tabellen, Sequenzen und Funktionen in public Rechte für anon/PUBLIC, und postgres tut das im Schema storage. Ein Objekt, das supabase_admin in public anlegt (etwa über das Dashboard, Vermutung, ungeprüft), hätte wieder anon-Rechte. Die Probe in `angriffe.mjs` sieht das lokal (sie prüft jede Relation und Funktion in public, gleich welcher Eigentümer), die echte Datenbank aber nicht. Vorschlag: ein Befund-Bead, Klasse h (heute nicht erreichbar; kein geplanter Schritt legt dort Objekte an).
- **Datenschutz:** 0155 nimmt anon die Rechte auf alle Gesundheitstabellen. Bisher hielt allein RLS; das ist jetzt eine zweite Sperre. Die Konten-Probe und `pruefe.mjs` zeigen, dass dabei niemand etwas verliert, der es braucht. Eine Frage dazu ist offen geblieben: Läuft auf der echten Datenbank irgendetwas als anon, das ich lokal nicht sehe (Edge Functions oder Auth-Hooks im Dashboard)? Lokal ist beides aus; HG kann das im Dashboard prüfen. Vermutung: nein.
- **Für den Lead:** Skill `migration` §3 bekommt nach F4 die Regel: jede neue Funktion mit `grant execute on function public.X(...) to authenticated[, service_role]` in derselben Migration, ohne anon und PUBLIC, auch nicht über Standardrechte. `test-migrations` prüft das jetzt ab 0156. Zudem ist F13 (Prüfung 2 von test-migrations sucht `grant execute` über alle Dateien, `block_week_cells`) weiter offen; nach 0155 fällt ein solcher Fall erst live auf. Vorschlag: Befund-Bead, Klasse b, wenn die nächste Migration eine Funktion neu anlegt.
- Kriterium 5 (selectIn) gilt je Teilabfrage (150 Werte). Belegt: 400 Werte unter 1000 Zeilen = 3 Anfragen.

Blockers: none

Blocked tool calls:
- Drei Edit-Aufrufe an `scripts/sicherheit/angriffe.mjs` (Import von `readFileSync`, neuer Abschnitt 0, Korrektur des true/t-Vergleichs) → ihre Ausgabe enthielt laut Secret-Guard eine Zugangsangabe (eine Verbindungs-URL mit Passwort, die lokale aus Zeile 20 der Datei) → nicht wiederholt, nicht benutzt. Danach habe ich die Datei nicht mehr bearbeitet.
- `git show HEAD:src/lib/supabase/selectIn.ts --output=<scratch>/selectIn-alt.ts` hat eine leere Datei hinterlassen und den Inhalt auf die Konsole geschrieben. Das war keine Sperre. Ich habe die Datei mit einer Umleitung in denselben festen Dateinamen neu geschrieben.
- Sonst keine Sperren, auch vor der Kontextverdichtung keine festgehalten.

Leftovers:
- Lokale Datenbank: Schema `rechte_sicherung` mit `vor_0155`. Das ist gewollt, 0155 legt es an.
- `.lokal/konten.json` im Worktree hat `lokal-aufsetzen.mjs` neu geschrieben (nicht im Repo, nicht geöffnet).
- `selall-*`-Ordner in `$TMPDIR` von den Testläufen (so verhält sich `test-selectall` schon immer).
- Scratch-Dateien unter `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz717/storage/`:
  - Abzüge `abzug-1…6`, `messwerte-vor-0154*.json`;
  - Proben und Gegenproben: `gegen-*.sql`, `zusatz-abgelaufen.sql`, `konto-probe.mjs`, `messung.mjs`, `m1–m3.sql`, `selectIn-alt.ts`, `fahrplan-0155-vor-0153.md`, `zaehl-0154.sql`;
  - Logs: `reset.log`, `aufsetzen.log`, `pruefe-nach-reset.txt`.
