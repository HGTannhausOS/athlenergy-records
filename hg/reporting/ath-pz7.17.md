# Report — ath-pz7.17

Plan: `hg/implementation_plan/ath-pz7.17.md`. Planprüfung: `evidence/ath-pz7.17/planpruefung-1.md`.

### Dispatched
- critical Planprüfung, 27.12.2026: concerns (10 b, 4 h), eingearbeitet
- storage 1, 27.12.2026: fertig
- critical Diff-Prüfung Runde 1 (deep), 27.12.2026: concerns (3 b, 6 h im Diff; 1 a außerhalb)
- storage 2 (Nacharbeit F2–F6, F9, F10), 27.12.2026: gestartet; F1 geht in den Doku-Durchgang, F7 ans Gerät
- Lead, Blocked tool calls: Secret-Guard hielt einen Brieftext an, der den gesperrten Statusbefehl der Datenbank-CLI wörtlich nannte; nichts ausgeführt, Text umformuliert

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


### Review

## Critical review — ath-pz7.17
Reviewing: diff at 96cff9bceb1bbfe20e875f9857ee96028f52e9f3 (`git diff a58282d..HEAD`), depth deep, round 1
Verdict: concerns

Kurzfassung: Kein Fehler, den heute jemand erreicht, und keiner, der Rechte öffnet. Ich habe gegen den lokalen Katalog gelesen, und die Logik hält: 0154 ist gleichwertig (Regeln, Funktionen, Fremdschlüssel). 0155 lässt anon in `public` nichts, und der Rückweg stellt den Stand davor wieder her. Offen sind drei b-Punkte, die alle das große Update auf der echten Datenbank betreffen:
- Der Fahrplan-Schritt für 0155 ist dort so nicht abzuarbeiten.
- Der Zweig in 0155, der live am ehesten gebraucht wird (Schritt 3, ausdrücklich geben), ist lokal nie gelaufen.
- Die Selbstprüfung nimmt jedem Nicht-App-Konto stillschweigend jede Funktion, auch `supabase_auth_admin`.

Dazu Lücken in den Prüfungen (h), per Mutation belegt, und ein schon bestehender Fehler außerhalb des Diffs.

Findings:

  - F1 · `docs/grosses-update.md:311-328` (2.5), `:79-119` (Schritt 1), `:330-363` (2.6), `:24/38/50`, `:602-652` (0153-a2)
    Problem: Die neuen Zeilen zu 0154 und 0155 reichen für die echte Datenbank nicht aus. (1) Im 0155-Schritt fehlen die Vorher-Abfragen a) und b) mit ihren Erwartungen. Es fehlt die Halt-Regel „ich ≠ postgres oder ich_superuser t → nicht einspielen“. Es fehlt die Nachher-Abfrage (a, zweiter Teil: 0 Zeilen; b: globale f-Zeile `{postgres=X/postgres}`). All das steht nur im Kopf der SQL-Datei, und HG kopiert laut Fahrplan „Inhalt komplett“. Gerade hier sind andere Standardrechte, Eigentümer oder Vergeber auf der echten Datenbank möglich. (2) Als Erwartung nennt der Schritt nur die Schlussmeldung. 0155 meldet aber auch:
    - „N Rechte ausdrücklich gegeben“; lokal 0, live wahrscheinlich mehr, siehe F2;
    - je Systemrolle eine Zeile „Ausnahme: … führt N Funktionen nicht mehr aus“ (lokal 25 Zeilen);
    - „nicht geändert (außerhalb)“ für supabase_admin/public und postgres/storage.

    HG weiß nicht, welche davon in Ordnung sind. Ob der SQL-Editor NOTICE-Meldungen überhaupt anzeigt, ist ungeprüft (Vermutung: nicht verlässlich). Dann bleibt die Nachher-Abfrage die einzige Bestätigung. (3) Für 0154 fehlen die Zählabfrage (Soll vorher `1|19|2|0|0`, nachher `1|23|0|0|6`) und eine Dauerabschätzung wie bei 0153-a3: Die Selbstprüfung wächst mit Konten mal Profilen. (4) Der Widerspruch auf dem vorgesehenen Wiederholungsweg: 2.5 sagt „Läuft 0138 oder 0153 später noch einmal (Rückweg und erneut), danach 0155 noch einmal“. Die Vorab-Abfrage 0153-a2 erwartet aber `anon_exec t` und sagt sonst „nicht einspielen“ (Zeilen 628-629, 652). Nach 0155 ist der Wert f, und HG hält vor dem erneuten 0153 an. (5) Schritt 1 hat keine Zeilen für 0154 und 0155 („alle 21“). In 2.6 fehlen die Rückwege 0154 und 0155. Zeilen 24/38/50 sagen „14 Migrationen“, die Überschrift 2.5 lautet „0133, dann 0153“.
    Trigger: HG arbeitet 2.5 auf der echten Datenbank ab, oder er spielt 0153 nach 0155 noch einmal ein.
    Fix: Docs-Durchgang. Die Vorschläge im Storage-Bericht („Für den Docs-Durchgang“) für Schritt 1, 0153-a2, 2.6 und die Zahl 16 übernehmen. Zusätzlich: in 2.5 die Abfragen a)/b) aus dem Kopf von 0155 als `<!-- abfrage -->`-Blöcke mit Vorher- und Nachher-Erwartung, die Liste der erwarteten Meldungen (Schritt-3-Zeilen live möglich; Ausnahme-Zeilen; außerhalb-Zeilen), die Zählabfrage von 0154 mit Soll und eine Dauerformel für 0154.
    Owner: docs (Lead leitet weiter) · Class: b — der nächste geplante Schritt, das große Update, folgt diesem Fahrplan; ohne Vorher- und Nachher-Abfrage bleibt ein Rest bei anon auf der echten Datenbank unbemerkt, falls NOTICE nicht angezeigt wird, und der Wiederholungsweg hält an 0153-a2 an · In diff: yes (Zeilen 72-73, 317-327 sind neu; der Rest gehört in den Docs-Durchgang)

  - F2 · `supabase/migrations/0155_anon_ohne_rechte.sql:232-284` (Schritt 3, ausdrücklich geben)
    Problem: Der Zweig ist lokal kein einziges Mal gelaufen („0 Rechte ausdrücklich gegeben“; kein M1–M3 erreicht ihn). Lokal hat authenticated jedes Recht ausdrücklich, über das Standardrecht von postgres in public (`{…authenticated=X/postgres…}`). Auf der echten Datenbank ist das ungeprüft (Skill `migration` §3: Umstellung Oktober 2026). Kandidaten, die ohne eigenes `grant` angelegt wurden (per Node gezählt, `fn-grants.mjs`): `block_week_cells` (0127, drop + create), `block_day_fill` (0127), `cycle_staff_zustaendig` (0133/0141), `are_friends` (0139), `cycle_can_see` (0141). Hängen sie live nur an PUBLIC, muss genau dieser Zweig richtig sein. Sonst gilt: Ein Syntax- oder Logikfehler bricht 0155 als letzten Schritt des Updates ab (sicher, aber Stillstand), oder 5a meldet „authenticated … vorher t, nachher f“. Gelesen sieht die Syntax gültig aus (`grant execute on routine`, `grant X (spalte) on table`, `grant USAGE on sequence`). Ausgeführt hat sie niemand. Nebenbei: Kommt das Tabellenrecht nur über PUBLIC, erzeugt der Spaltenzweig für jede Spalte zusätzlich ein überflüssiges Spaltenrecht. Diese Spalten fehlen in der Sicherung (nur `attacl is not null`), also bleiben sie nach dem Rückweg stehen (wirksam gleich).
    Trigger: echte Datenbank ohne Standardrecht für authenticated auf Funktionen in public.
    Fix: eine lokale, zurückgerollte Probe (Storage). Vor 0155 per `--zusatz`-artiger Konstruktion entziehen: authenticated das ausdrückliche EXECUTE auf eine Funktion (z. B. `are_friends(uuid,uuid)`), ein Tabellenrecht, ein Spaltenrecht (eine der zwei Spalten mit `attacl`), USAGE auf eine Sequenz; dazu das Standardrecht von postgres in public für authenticated. Dann 0155: Erwartet „4 Rechte ausdrücklich gegeben“ (bzw. die genannte Zahl), 5a ohne Abweichung; danach Rückweg mit Abzug gleich dem Ausgangsstand. Ausgabe im Bericht. Den Spaltenzweig auf Spalten beschränken, deren Tabelle das Recht nicht schon bekommt.
    Owner: storage · Class: b — das große Update führt diesen Zweig auf der echten Datenbank wahrscheinlich zum ersten Mal aus · In diff: yes

  - F3 · `supabase/migrations/0155_anon_ohne_rechte.sql:318-340` (5a, Ausnahme)
    Problem: Die Ausnahme duldet JEDEN Verlust von EXECUTE bei jeder Rolle außer authenticated, service_role und postgres. Ob die Rolle das Recht wirklich nur über PUBLIC hatte (oder über anon), prüft sie nicht, und gemeldet wird je Rolle nur die Zahl, kein Funktionsname. Lokal zeigt die Liste `supabase_auth_admin` mit 33 von 48 Funktionen. Gibt es auf der echten Datenbank einen Auth-Hook in `public` (Dashboard → Authentication → Hooks; lokal keiner, `config.toml:285-293` auskommentiert), den GoTrue als `supabase_auth_admin` nur über PUBLIC ausführt, dann läuft 0155 grün durch, und danach scheitert jede Anmeldung. Vermutung: Es gibt keinen solchen Hook, ich kann es nicht prüfen. Diese Abfrage bestätigt oder widerlegt es, vor 0155 laufen lassen: `select p.oid::regprocedure from pg_proc p where p.pronamespace = 'public'::regnamespace and has_function_privilege('supabase_auth_admin', p.oid, 'EXECUTE') and not exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a where a.grantee = 'supabase_auth_admin'::regrole);` Dazu den Hook im Dashboard ansehen. Storage hat das als Frage an HG gestellt („Questions raised“), im Fahrplan steht es nicht.
    Trigger: echte Datenbank mit Postgres-Hook ohne ausdrückliches `grant … to supabase_auth_admin`.
    Fix: (a) In 5a für `supabase_auth_admin`, `supabase_storage_admin` und `authenticator` die verlorenen Funktionen mit Namen melden. Die Ausnahme auf Verluste beschränken, bei denen die Rolle vorher in keiner Rechteliste stand (wie im Ausdruck von Schritt 3). (b) Abfrage und Dashboard-Blick als Haken in 2.5, vor 0155 (F1).
    Owner: storage (a), docs (b) · Class: b — das große Update baut auf der Annahme „kein Hook hängt an PUBLIC“ auf, und die Selbstprüfung würde einen solchen Fall stillschweigend durchlassen · In diff: yes

  - F4 · `supabase/rueckweg/0155_rueckweg.sql:108-139, 147-188`
    Problem: Der Rückweg stellt die ganze Rechteliste jedes gesicherten Objekts zurück, alle Empfänger. Er beschränkt sich nicht auf anon, PUBLIC und das, was 0155 selbst gegeben hat. Ändert eine spätere Migration das Recht einer anderen Rolle auf ein gesichertes Objekt (z. B. 0156 entzieht authenticated eine Funktion), dann macht ein späterer Rückweg 0155 das still rückgängig, und seine Schlussprüfung verlangt es sogar. Dasselbe gilt für die Standardrechte von postgres. Für die Fälle aus dem Auftrag gilt: neue Objekte nach 0155 bleiben unberührt (richtig), ein zweiter Lauf von 0155 behält die Sicherung vor dem ersten Lauf (richtig), ohne Sicherung bricht der Rückweg ab (richtig). Gelöschte und neu angelegte Objekte gleicher Signatur bekommen die alte Liste. Für die heutigen Fälle (0145, 0153) ist das der Stand vor 0155, also gewollt.
    Trigger: eine Migration ab 0156 ändert ein Recht auf ein Objekt, das es vor 0155 gab, und danach läuft der Rückweg 0155.
    Fix: im Unterschied nur `grantee in (0, 'anon')` zurückstellen, dazu die Vergaben aus Schritt 3 (in der Sicherung mitschreiben und gezielt entziehen). Die Schlussprüfung entsprechend nur für diese Empfänger.
    Owner: storage · Class: h — braucht eine spätere Rechteänderung plus einen Rückweg; keine geplante Migration ändert heute solche Rechte · In diff: yes

  - F5 · `scripts/test-migrations.mjs:378-410` (Abschnitt 5)
    Problem: Die Prüfung hat drei Lücken, zwei davon per Mutation belegt. (a) Sie schaltet sich still ab: `entzug` sucht wörtlich `revoke all on all tables in schema public from anon`. Schreibt jemand in 0155 „from public, anon“, dann ist `entzug.length === 0`, `pruefeAnon` gibt `[]` zurück, und die Prüfung ist grün, ohne etwas geprüft zu haben. Der Selbsttest bleibt grün, weil er sein eigenes `R` mitbringt (gelesen). (b) Eine Funktion ohne Schemapräfix (`create or replace function probe_ohne_schema()`, ohne `grant`) wird nicht erkannt. Mutation V1 auf der Kopie: „OK“, Exitcode 0. (c) Eine Vergabe an `"anon"` in Anführungszeichen wird nicht erkannt. Mutation V2 (`grant select on public.profiles to "anon";`) auf der Kopie: Exitcode 0. Dynamisches SQL ist im Kopf benannt, das ist in Ordnung.
    Trigger: Umformulierung von 0155; eine Migration ab 0156 mit unqualifiziertem oder gequotetem Namen.
    Fix: den Entzug über den Dateinamen `0155_` finden und rot werden, wenn es ihn nicht gibt. Vor dem Vergleich `"` entfernen. `create function` ohne `public.` auch als Fund werten (oder ablehnen). Je ein Selbsttestfall für (a)–(c).
    Owner: storage · Class: h — Kontrolle könnte stärker sein; Rechte für anon fängt zusätzlich `angriffe.mjs` Abschnitt 0 im CI-Job `datenbank` · In diff: yes

  - F6 · `scripts/test-selectall.mjs:276-281`, `src/lib/supabase/selectIn.ts:162-164, 272-274, 363-365`
    Problem: Kein Test deckt einen Fehler auf einer späteren Seite ab (Zweig `Promise.all` nach der Zählung). Der vorhandene Fehlertest (`boom`) scheitert nur auf der ersten Seite von `selectAll`. Mutation M1: In allen drei Funktionen bekommen die späteren Seiten `.catch(() => [] as T[])`. Ergebnis: „OK – 114 Pruefungen gruen“, Exitcode 0. Eine halbe Menge käme also unbemerkt zurück, genau der Fehler aus v1.83.0. Der Code selbst wirft heute richtig (gelesen: `seite` wirft, `Promise.all` verwirft).
    Trigger: eine künftige Änderung, die Fehler auf Seite ≥ 2 verschluckt.
    Fix: Die Attrappe bekommt eine Option `seitenFehlerAb: 1000` (Fehler bei `from >= 1000`), und je Funktion wird geprüft, dass mit 2500 Zeilen geworfen wird.
    Owner: storage · Class: h — Testlücke, heute ohne Folge · In diff: yes

  - F7 · Plan „Änderungen nach der Planprüfung“ F12; Storage-Bericht „selectIn … Die Dauer eines Rückwegs habe ich nicht gemessen“
    Problem: Der Plan nimmt die zusätzliche Runde bei großen Abfragen nur hin, „wenn die Messung keine Seite deutlich langsamer zeigt“. Gemessen sind nur Anfragen und Rückwege an der Attrappe, keine Seite. Seiten, deren erste Teilabfrage voll ist (`load_entries` in `weekBoardServer.ts:343/403`, `trackerLoad.ts:230`; `estimated_1rm` in `compare/page.tsx:110`), warten jetzt Seite → Zählung → Rest statt (Seite ∥ Zählung) → Rest. Wie viel das ausmacht, ist ungeprüft. `zaehle.mjs` sieht Runden innerhalb von `selectIn` nicht, deshalb habe ich ihn nicht laufen lassen.
    Trigger: Gate B gegen die Bedingung aus F12.
    Fix: Gerät: `messe-browser.mjs` auf der Wochenansicht des Trackers mit Demodaten. Gibt es dort keine volle erste Seite, sagt der Bericht das, und die Bedingung gilt als nicht gemessen (HG entscheidet).
    Owner: lead (Gerät) · Class: h — nur Tempo · In diff: yes

  - F8 · `src/app/admin/progress/report-actions.ts:79-83`, `src/app/admin/progress/page.tsx:103-105` (outside the list, schon vorher so)
    Problem: Diese beiden Aufrufe von `selectAll` blättern über `diagnostics` mit `orderBy: "test_date"`, und das ist kein eindeutiger Schlüssel (viele Messungen je Testtag). Sind mehr als 1000 Zeilen sichtbar, sortiert Postgres gleiche Daten von Seite zu Seite beliebig. Eine Messung kann doppelt kommen oder fehlen, ohne Fehlermeldung. `selectAll` selbst warnt im Kopf davor („Ohne feste Reihenfolge …“, `selectIn.ts:307-311`). Der Diff ändert das nicht.
    Trigger: Admin oder Athletiktrainer mit mehr als 1000 sichtbaren Diagnostikzeilen öffnet die Analyse oder den Bericht. Vermutung, ich kann sie nicht prüfen; diese Abfrage bestätigt oder widerlegt sie: `select count(*) as zeilen, count(distinct test_date) as tage from public.diagnostics;` (mehr als 1000 Zeilen: erreichbar für einen Admin).
    Fix: `orderBy: "id"`, nach dem Laden nach `test_date` sortieren, falls ein Aufrufer die Reihenfolge braucht.
    Owner: frontend (`page.tsx`), backend (`report-actions.ts`) · Class: a — erreichbar, sobald ein Betreuer mehr als 1000 Diagnostikzeilen sieht (Kommentar in `selectIn.ts:285-296` hält das für realistisch); ob das heute so ist, ist die Vermutung oben · In diff: no

  - F9 · `src/lib/supabase/selectIn.ts:141-165` (und in beiden anderen Funktionen gleich; schon vorher so)
    Problem: Ändern sich Zeilen zwischen den Anfragen, kann eine Zeile fehlen oder doppelt kommen. Geblättert wird über Offset, sortiert über zufällige UUIDs (`["id"]`). Eine neue Zeile vor dem schon geholten Bereich schiebt eine Zeile auf die nächste Seite (doppelt), eine gelöschte zieht eine zurück (fehlt). Wird zwischen Zählung und letzter Seite gelöscht, antwortet PostgREST mit 416 und wirft. Das war vorher genauso. Neu ist nur, dass das Fenster eine Runde länger offen ist (Zählung jetzt nach der ersten Seite). Für 999, 1000, 1001 und 2000 ohne Änderung zwischendurch habe ich nachgerechnet und den Test gelesen: nichts fehlt, nichts doppelt, keine Anfrage hinter das Ende.
    Trigger: GPS-Import oder Erfassung während eine große Übersicht lädt.
    Fix: im Kopf von `selectIn.ts` benennen. Für die Tabellen mit Import gibt es eine Abhilfe, eine Abfrage oder RPC mit `jsonb` (Skill `migration` §4).
    Owner: storage · Class: h — selten, schon vorher so, und der Diff verschlimmert es nur um eine Runde · In diff: no

  - F10 · `scripts/sicherheit/angriffe.mjs` Abschnitt 0 (Zeilen 137, 149-153, 171), `0155_anon_ohne_rechte.sql:79, 294`, `0155_rueckweg.sql:127, 135`
    Problem: Kleinigkeiten. (a) Die Probe prüft, dass authenticated eine neue Tabelle lesen darf, aber nicht, dass authenticated eine NEUE Funktion ausführen darf. Seit 0155 ist das Standardrecht von postgres in public dafür der einzige Weg außer einem ausdrücklichen `grant`. (b) Der W-Teil kennt MAINTAIN nicht; der V-Teil fängt es über die Rechteliste ab. (c) Die Meldung nennt „4 Probeobjekte“, gezählt werden 3 Relationen (die Funktion steckt nicht in der Prüfung). (d) `quote_ident(grantee::regrole::text)` quotet ein zweites Mal, wenn ein Rollenname schon Anführungszeichen braucht (heute nicht der Fall). (e) Der Kopf von 0155 sagt „Ausgabe an Lukas“. Sonst heißt es im Fahrplan „an mich“.
    Trigger: —
    Fix: (a) `has_function_privilege('authenticated', 'public.zz_rechte_probe_f()', 'EXECUTE')` als „geht“-Fall; (b) MAINTAIN ab PG 17 aufnehmen; (c) Text oder Zählung angleichen; (d) `case when grantee = 0 then 'public' else grantee::regrole::text end`; (e) einheitlich formulieren.
    Owner: storage · Class: h — Kontrolle und Wortlaut · In diff: yes

Class closed: n/a

Evidence:
  - Punkt 1, 0154 (gelesen und gegen den lokalen Katalog abgefragt, nur `select` in zurückgerollter Transaktion):
    - Die Funktionsrümpfe `can_view_player`, `lesbare_spieler`, `coaches_team`, `is_admin`, `can_manage_player`, `can_treat_player`, `betreute_spieler`, `lesbare_spieler_kraft` habe ich aus `pg_get_functiondef` gelesen. `can_view_player` hängt außer an „selbst“ und `is_strict_admin` nur an `pl.team_id` (Trainerzweig über `me.team_id`, sonst `coaches_team(pl.team_id)` über `staff_teams`, bei NULL nur Admin). Kein Zweig prüft `access_until` oder `active`. Abgelaufener oder inaktiver Zugang kann sich also zwischen alt und neu nicht unterscheiden; Storage hat das zusätzlich mit allen Zugängen abgelaufen verglichen, 0 Abweichungen. `lesbare_spieler` fragt `can_view_player` einmal je Mannschaft (Vertreter ohne das eigene Konto, NULL eingeschlossen über `is not distinct from`) und nimmt das eigene Konto dazu. Für Admin, Trainer, AT, Physio, Athlet mit und ohne Mannschaft kommt dieselbe Menge heraus.
    - Alle sechs Tabellen haben `player_id not null` mit Fremdschlüssel auf `profiles(id) on delete cascade`. Es gibt also keine Zeile außerhalb von `profiles`, die ein Admin früher über `is_strict_admin()` sah und über `lesbare_spieler()` jetzt nicht mehr.
    - `pg_policies` nach 0154 (lokal): Die drei Teilregeln von `topup_runs` und `warmup_completions` haben wörtlich `(is_admin() AND can_view_player(player_id))`: insert als with check, update als using und with check, delete als using. Das ist dieselbe Bedingung wie die alte `for all`, und sie liegt in der Leseregel. Einen Weg, auf dem eine Rolle früher eine Zeile über eine Regel erreichte und heute nicht mehr, gibt es nicht: Lesen = alt `can_view` ∪ (`is_admin` ∧ `can_view`) = `can_view` = neu; Schreiben unverändert; `on conflict do update` braucht SELECT-, INSERT- und UPDATE-Regeln, alle gleichwertig. `pain_reports` hat weiter keine Löschregel. RLS ist auf allen sechs an.
    - Selbstprüfung: Ihre Kontenauswahl ist dieselbe wie in 0153 (dort mutationsgeprüft, Skill `migration` §3). Zusammen mit dem Regelvergleich (Stand vor ODER nach, sonst Abbruch) fängt sie eine falsche `lesbare_spieler()` und abweichende Regeln auf der echten Datenbank. Den Vergleich der Zeilenmengen leistet `messwerte-rechte.mjs` (Gegenprobe mit zu weiter Regel rot, laut Bericht).
  - Punkt 2, 0155 (gelesen und lokal abgefragt):
    - Wege ohne Anmeldung, im Code nachgelesen: Middleware fragt nur `getClaims()` (`lib/supabase/middleware.ts:75`); `/login` nur `signInWithPassword` (`login/page.tsx:22`); `layout.tsx` ohne Supabase. `src/app/page.tsx` fragt `profiles` erst nach `getUser()`. Route-Handler gibt es nur zwei: `auth/signout` (nur Auth) und `einwilligung/[token]/beleg` (Dienstschlüssel). Trigger auf `auth.users` gibt es nur einen (0001:150-152 → `handle_new_user`, security definer). In den Migrationen kein `cron.`, kein `pg_net`, kein `create extension`, keine Erweiterungsfunktion (nur `gen_random_uuid`, eingebaut in `pg_catalog`). In `supabase/` kein Edge-Functions-Ordner. Ergebnis: Nichts im Repo läuft als anon oder braucht EXECUTE über PUBLIC. Echte Hooks oder Edge Functions im Dashboard sind ungeprüft (F3).
    - Katalog lokal: Abfrage a) aus dem Kopf von 0155, Rest-Teil → 0 Zeilen. `pg_default_acl`: `postgres|*|f|{postgres=X/postgres}` vorhanden. `postgres|public|r,S,f` nur postgres, authenticated, service_role. supabase_admin gibt anon in public, graphql, graphql_public, supabase_functions weiter alles (gemeldet, nicht geändert). postgres/storage gibt anon alles (gemeldet). Ereignis-Trigger: nur die sechs von supabase_admin (graphql, pgrst, pg_cron, pg_net), keiner vergibt Rechte an neue Tabellen in public. `supabase_auth_admin` führt 0 von 48 Funktionen in public aus.
    - Folgen der globalen Rücknahme für postgres, nach Lesart: (1) Erweiterungen: Eine künftige Erweiterung, deren Funktionen postgres anlegt (auch über `ALTER EXTENSION … UPDATE`), hat kein PUBLIC-EXECUTE mehr. Auf der gehosteten Supabase legt supautils privilegierte Erweiterungen vermutlich als supabase_admin an, dann wirkt die Rücknahme dort nicht; ungeprüft. Im Kopf von 0155 ist das benannt. (2) auth und storage: Deren Funktionen legen supabase_auth_admin und supabase_storage_admin mit eigenen Standardrechten an, also unberührt. (3) Eine spätere Funktion von postgres in public: EXECUTE für authenticated nur noch über das Standardrecht in public (lokal vorhanden, live ungeprüft) oder ein ausdrückliches `grant`. Das verlangt `test-migrations` ab 0156 (Lücken F5).
    - Wenn die echte Datenbank anders ist: Andere Standardrechte von postgres in public oder global werden entzogen und in 5b geprüft. Standardrechte anderer Rollen oder Schemata werden nur gemeldet, und 0155 läuft weiter. Ein Objekt eines anderen Eigentümers oder Vergebers mit anon/PUBLIC (z. B. supabase_admin): REVOKE wirkt nicht (WARNING), dann bricht 5b ab → Halt, nichts geändert. anon als Mitglied einer Rolle → 5b bricht ab. PG < 17: MAINTAIN ist abgefangen. Alles steht in einem `do`-Block innerhalb von `begin … commit`; ein Abbruch in der Mitte lässt nichts zurück, auch nicht Schema und Sicherung.
  - Punkt 3, Rückwege: `0154_rueckweg.sql` gelesen. Er stellt die 19 Regeln wörtlich wieder her (Text gegen `soll_vorher` in 0154 verglichen) und darf zweimal laufen. `0155_rueckweg.sql` gelesen (F4). Die Sicherung lokal: `rechte_sicherung.vor_0155` mit `relacl {postgres=arwdDxtm/postgres}`, RLS an, Schema nur postgres. `has_table_privilege` und `has_schema_privilege` sind f für anon, authenticated, service_role, authenticator und dashboard_user; t für `supabase_read_only_user` (Mitglied von pg_read_all_data). Inhalt sind Rechtelisten, die ohnehin in `pg_catalog` für jeden lesbar sind, also kein Befund. Zeilen: rel 83, proc 48, att 2, defacl 9. Ihr Nachrechnen „747“ habe ich mit Node bestätigt (663 + 38 + 33 + 12 + 1).
  - Punkt 4, selectIn: Code gelesen. Anfragen und Runden nachgerechnet: 0 → 1/1; 999 → 1/1; 1000 → 2/2 (Zählung = 1000, `seiten−1` = 0); 1001 → 3/3; 2000 → 3/3; 2500 → 4/3. Die Zählung startet erst nach `await seite(0)` und nur bei voller Seite; das stimmt mit dem Kopfkommentar. Fehler der Zählung: `anzahl` wirft mit Präfix `table: `, das `catch` reicht ihn weiter; nur Nicht-Datenbankfehler fallen auf das Blättern nacheinander zurück, das trotzdem vollständig ist. Fehler späterer Seiten werfen (F6: ungetestet). Eigenes `limit` können Aufrufer nicht übergeben (Signatur). Die Sortierung `load_entries` enthält überall `session_no` (seit 0152). `selectAll` auf `diagnostics` sortiert nach `test_date` → F8.
    Mutationen auf Kopien von `selectIn.ts` im Scratch-Ordner, über `SELECTIN=<datei> node scripts/test-selectall.mjs`, je ein Lauf:
    - M1 (spätere Seiten verschlucken Fehler): „OK – 114 Pruefungen gruen“, Exitcode 0 → F6.
    - M2 (`Math.floor` statt `Math.ceil`): Exitcode 1, rot bei „alle 2350 Zeilen kommen an (erwartet 2350, erhalten 2000)“ und „eine Seite, eine Zaehlung, zwei weitere Seiten (erwartet 4, erhalten 3)“. Danach brach das Skript mit `TypeError … log[3].n` in Zeile 174 ab, die späteren Prüfungen liefen also nicht. Rot ist es trotzdem über den Exitcode, und `check.mjs` liest den.
  - Punkt 5, Prüfungen:
    - `angriffe.mjs` Abschnitt 0 maskiert gelesen (`sed` mit ausgeblendeten URLs). Er liest relacl, attacl, proacl, nspacl, typacl und `pg_default_acl` von postgres, dazu Mitgliedschaften und wirksame Rechte, und legt neue Objekte an; die Gegenseite „geht“ ist da. Die sechs Gegenproben laut Bericht habe ich nicht selbst laufen lassen (Auftrag). Lücken: F10. Zu grün, obwohl falsch: Standardrechte von supabase_admin in public sieht er nicht (benannt). Ein Objekt, das supabase_admin in public anlegt, fiele lokal auf, live nicht.
    - `messwerte-rechte.mjs`-Diff gelesen. Die `nr`-Schlüssel für exercise_selections und exercise_settings vermeiden 23505 beim Anlegen und beim Verschieben (Verschieben setzt `player_id` auf ein Subjekt mit anderem Listenindex). Abbruch, wenn eine Liste zu kurz ist. Aufnahme nach 0155, deshalb keine erwarteten Abweichungen bei anon (F7 der Planprüfung erledigt).
    - `test-migrations.mjs` Abschnitt 5: Kopie des Worktrees im Scratch-Ordner (`kopie/`). Dort im Fahrplan der Kopie Zeile und Haken für eine Probe `0156_probe.sql`. Basislauf mit heiler 0156 (Funktion mit `grant`): Exitcode 0. V1 (Funktion ohne Schema, ohne `grant`): Exitcode 0. V2 (`to "anon"`): Exitcode 0 → F5. Die Gegenprobe zur Reihenfolge (0155 vor 0153) hat Storage gemacht; nicht wiederholt.
    - `test-selectall.mjs`: siehe Punkt 4.
    - `pruefe.mjs` Q3.S: Die Konstruktion gibt anon in derselben zurückgerollten Transaktion `select`. Gemessen wird weiter der Zeilendurchgriff bei abgeschaltetem RLS; die Probe hat Zähne (f = 0 → FAIL). Nur 42501 zählt als „verweigert“ (`pruefe.mjs:190`).
    - `konto-probe.mjs` (Storage-Scratch) gelesen: Die Probe läuft über die Auth-API (`auth.admin.createUser`, `updateUser`, `updateUserById`, `deleteUser`). anon wird auf 42501 geprüft (genauer Code), nicht nur auf „irgendein Fehler“. Sie liegt nur im Scratch; als Beleg zu Kriterium 3 gehört sie in den Belegordner (Konvention D; sie enthält keine Zugangsdaten, die Passwörter sind zufällig).
  - Punkt 6, Fahrplan: gelesen. Reihenfolge in 2.1 und 2.5: 0153 → 0154 → 0155 → Schritt 1. Die Regel „nach erneutem 0138/0153 noch einmal 0155“ steht in 2.1 und 2.5. Die Rückwege der übrigen Migrationen legen keine Funktion ohne eigenes `grant` an (grep in `supabase/rueckweg/`: nur 0152 legt neu an, mit `revoke … from public, anon` und `grant … to authenticated`), und keiner gibt anon etwas. Lücken: F1.
  - Funktionen mit und ohne `grant` in 0127 und 0133–0155: `fn-grants.mjs` im Scratch-Ordner, Ausgabe im Verlauf (F2).
  - Repo unverändert. `git diff --exit-code` ohne Ausgabe, Exitcode 0; `git status --untracked-files=all --short` ohne Ausgabe. Geschrieben habe ich nur im Scratch-Ordner.

Not checked:
  - Keine Schreibprobe auf der lokalen Datenbank (Auftrag). Deshalb keine eigene Mutation der Selbstprüfungen von 0154 und 0155 und kein Lauf von Schritt 3 (F2). Für M1–M3, die sechs Gegenproben und die Konten-Probe gelten die Angaben im Storage-Bericht; die Skripte habe ich gelesen, nicht wiederholt. `angriffe.mjs`, `messwerte-rechte.mjs` und `pruefe.mjs` nicht laufen lassen (Auftrag).
  - Die echte Datenbank: Standardrechte, Eigentümer, Vergeber, Hooks, Edge Functions, Postgres-Version, Rolle des SQL-Editors, ob er NOTICE anzeigt.
  - `next build`, Gerät, Ladezeit im Browser (F7). `zaehle.mjs` nicht gelaufen (sieht keine Runden in `selectIn`).
  - `storage/gegen-*.sql`, `messwerte-vor-0154*.json` und die Abzüge im Storage-Scratch nicht einzeln geöffnet.
  - Alle übrigen Aufrufstellen von `selectIn`/`selectInBetween` auf eindeutige Sortierung: nur die großen (`load_entries`, `estimated_1rm`, `loadData.ts`, VBG-Export) und alle drei `selectAll` gelesen.
  - Statistik, Compliance-Register: nicht Gegenstand.

Blocked tool calls: none. Kein Aufruf wurde verweigert, und keine Ausgabe enthielt laut Guard eine Zugangsangabe. `angriffe.mjs` habe ich nur mit `sed` gelesen, das jede URL ausblendet.

Leftovers (alle im Scratch-Ordner `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz717-crit/critical/`): `kopie/` (Kopie des Worktrees ohne `node_modules`, `.git`, `.next`, `.lokal`; darin `supabase/migrations/0156_probe.sql` als V2 und die zwei Probe-Zeilen in `docs/grosses-update.md`), `selectIn_m1.ts`, `selectIn_m2.ts`, `m1.txt`, `m2.txt`, `tm-basis.txt`, `tm-v1.txt`, `tm-v2.txt`, `fn-grants.mjs`. Außerdem zwei `selall-*`-Ordner in `$TMPDIR` von den beiden Läufen von `test-selectall.mjs` (so verhält sich das Skript immer).


## Storage report — ath-pz7.17 (Durchgang 2, Korrekturen nach critical Runde 1)

Did:
- **`supabase/migrations/0155_anon_ohne_rechte.sql`** (die Datei selbst geändert, keine 0156):
  - **F2, Schritt 3:** Jeder Zweig (Tabelle, Spalte, Sequenz, Routine) gibt nur noch, wenn drei Dinge zutreffen: Die Rolle hat das Recht, sie steht selbst nicht in der Rechteliste, und PUBLIC oder anon steht dort mit genau diesem Recht. Der Spaltenzweig greift außerdem nur noch bei `attacl is not null` und `not has_table_privilege(…)`, also nur, wo die Tabelle das Recht nicht schon bekommt. Jede Vergabe landet in der neuen Tabelle `rechte_sicherung.gegeben_0155(art, objekt, teil, rolle, recht, gegeben_am)` (RLS an, keine Rechte für public, anon, authenticated, service_role).
  - **F3 (a), 5a:**
    - Neue Temp-Tabelle `genannt_vorher`: wer vor dem Entzug selbst in der Rechteliste einer Funktion steht.
    - Die Ausnahme gilt nur noch für Verluste von EXECUTE, bei denen die Rolle dort nicht stand, also EXECUTE allein über PUBLIC oder anon.
    - Für supabase_auth_admin, supabase_storage_admin und authenticator nennt die Ausnahme-Meldung die Funktionen mit Namen.
  - **F3, Entscheidung Auth-Hook: Abbruch.** Verliert supabase_auth_admin EXECUTE auf eine Funktion der Form `f(jsonb) returns jsonb`, bricht 0155 ab. So sieht jeder Auth-Hook von Supabase aus. Die Meldung nennt die Abhilfe. Von den 33 Funktionen der lokalen Liste hat keine diese Form; geprüft mit der Hook-Abfrage unten (0 Zeilen). Die Signatur trennt den Hook-Fall also von der lokalen Liste.
  - **Neuer Hinweis:** Gibt das Standardrecht von postgres (global oder in public) authenticated oder service_role auf neue Tabellen kein SELECT, auf Sequenzen kein USAGE oder auf Funktionen kein EXECUTE, meldet 0155 das. Es ist nur eine Meldung, kein Abbruch.
  - **F10 (d), (e):** `quote_ident(grantee::regrole::text)` ersetzt durch `grantee::regrole::text`. Im Kopf steht jetzt „Ausgabe an mich“.
  - **Kopf:** Schritt 1 und 3 neu beschrieben, die Ausnahme und die Ausnahme davon (Hook) auch. Neu ist die Liste der erwarteten Meldungen (MELDUNGEN), und der Rückweg-Satz ist angepasst.
- **`supabase/rueckweg/0155_rueckweg.sql`** (F4), neu geschrieben:
  - Der Unterschied und die Schlussprüfung gelten nur für `grantee in (0, anon)`, bei Tabellen, Spalten, Routinen und den Standardrechten von postgres.
  - Danach nimmt der Rückweg jede Zeile aus `gegeben_0155` gezielt zurück (`revoke … from <rolle>`) und prüft, dass keine davon mehr in einer Rechteliste steht.
  - Ohne `gegeben_0155` (Sicherung aus einem 0155 vor diesem Durchgang) wird dieser Teil übersprungen.
  - Benannt, im Kopf: Hat eine spätere Migration dasselbe Recht derselben Rolle noch einmal ausdrücklich gegeben, entzieht der Rückweg es trotzdem. Wirksam ändert sich nichts, weil PUBLIC oder anon es dann wieder haben.
- **`scripts/test-migrations.mjs`** (F5):
  - (a) Die Entzugsdatei wird über die Nummer gefunden (`ENTZUG_NR = "0155"`), nicht mehr über ihren Wortlaut. Rot, wenn sie fehlt. Rot auch, wenn sie kein `revoke all on all tables in schema public from … anon` mehr enthält (jede Empfängerliste, die anon nennt).
  - (b) `create function` ohne `public.` zählt als Funktion in public. Als Vergabe zählen `grant execute on function|routine`, mit oder ohne `public.`.
  - (c) Doppelte Anführungszeichen werden vor dem Vergleich entfernt (`"anon"`, `public."g"`).
  - Acht neue Selbsttestfälle (zusammen 19).
- **`scripts/test-selectall.mjs`** (F6):
  - Die Attrappe bekommt die Option `seitenFehlerAb`: Jede Seite ab diesem Offset antwortet mit einem Fehler.
  - Für alle drei Funktionen gibt es mit 2500 Zeilen und `seitenFehlerAb: 1000` zwei Prüfungen: Es wird `t: kaputt ab 1000` geworfen, und keine Teilmenge kommt zurück. Die erste Seite kam an (1000 Zeilen), gescheitert ist eine spätere.
  - Nebenbei `log[3]?.n`: Mutation M2 bricht nicht mehr mit TypeError ab, die übrigen Prüfungen laufen weiter.
- **`src/lib/supabase/selectIn.ts`** (F9): Im Kopf steht nur ein neuer Abschnitt „GRENZE: KEIN SCHNAPPSCHUSS“; der Code ist unverändert. Er benennt drei Fälle bei Offset-Blättern ohne Schnappschuss: doppelte Zeilen, fehlende Zeilen und 416 nach Löschen zwischen Zählung und letzter Seite. Er sagt auch, dass das Fenster seit ath-pz7.17 eine Runde länger offen ist, und nennt die Abhilfe (RPC mit jsonb, Skill migration §4).
- **`scripts/sicherheit/angriffe.mjs`** (F10 a–c), geändert über ein Ersetzungsskript ohne Ausgabe (die Datei enthält in Zeile 20 die lokale Verbindungs-URL):
  - (a) neuer „geht“-Fall: „neue Funktion: authenticated darf ausfuehren“, über `has_function_privilege('authenticated', 'public.zz_rechte_probe_f()', 'EXECUTE')`;
  - (b) der W-Teil prüft MAINTAIN ab Postgres 17;
  - (c) gezählt werden vier Probeobjekte (3 aus pg_class plus die Funktion aus pg_proc), der Text sagt „<n> von 4“.
- **`0154`**: keine Änderung. Kein Befund betraf die Datei. Für F1 habe ich ihre Zählabfrage und eine Dauerformel nachgemessen (unten).

Why:
- **F2:** Live ist der Zweig wahrscheinlich nötig, lokal ist er nie gelaufen. Jetzt ist er für alle vier Objektarten zurückgerollt durchgespielt. Die zusätzliche Bedingung „PUBLIC/anon steht mit dem Recht in der Liste“ macht aus „irgendwie wirksam, nicht genannt“ genau „nur über PUBLIC oder anon“, wie es der Kopf schon behauptete.
- **F3:** Eine Rolle, die selbst in der Liste stand, verliert nur durch einen Fehler in der Migration etwas. Das fängt 5a jetzt; vorher ließ die Ausnahme es durch (Mutation M4 unten). Für den Hook ist Abbruch die sichere Antwort, weil er sich am Katalog erkennen lässt. Ein Hook mit anderer Signatur ist bei Supabase nicht vorgesehen.
- **Tabellen, Sequenzen und Spalten sind keine Ausnahme:** Verliert eine Systemrolle dort ein Recht, das sie nur über PUBLIC hatte, bricht 0155 weiter ab. Solche Rechte gibt Supabase nicht von sich aus; stehen sie live, soll HG sie sehen. Die F2-Probe gibt den Systemrollen deshalb im Aufbau das Recht ausdrücklich, sonst bräche sie an genau dieser Stelle ab (benannt in `f2-aufbau.sql`).
- **F4:** Rechte anderer Rollen gehören nicht zu 0155. Jetzt nimmt der Rückweg genau zurück, was 0155 genommen und gegeben hat.

Interface:
- **Neu:** `rechte_sicherung.gegeben_0155(art text, objekt text, teil text, rolle text, recht text, gegeben_am timestamptz, PK(art, objekt, teil, rolle, recht))`. RLS ist an, public, anon, authenticated und service_role haben keine Rechte. Lokal 0 Zeilen.
- **Unverändert:** `rechte_sicherung.vor_0155` (lokal 142 Zeilen = 83 rel + 2 att + 48 proc + 9 defacl).
- **Für die App ändert sich nichts.** Das Rechteergebnis von 0155 ist lokal byte-gleich zum Ergebnis von Durchgang 1 (Rauchprobe unten: Abzug vorher/nachher weg 0, neu 0).
- **Neue Abbrüche von 0155:**
  - Hook-Form `f(jsonb) returns jsonb` nur über PUBLIC bei supabase_auth_admin;
  - Verlust einer Systemrolle, die selbst in der Rechteliste der Funktion stand.
- **Rückweg 0155:** stellt nur anon und PUBLIC her und nimmt die Vergaben aus Schritt 3 zurück.
- **Prüfwerkzeuge:**
  - `angriffe.mjs --nur-rechte`: 8 Proben (vorher 7), der volle Lauf 115 (vorher 114);
  - `test-selectall`: 120 Prüfungen (vorher 114);
  - `test-migrations`: 443 Prüfungen (vorher 435).

Evidence (lokal, Demo-Daten, Postgres 17, eingespielt als postgres, Superuser f; alle Proben in EINER Transaktion, die zurückgerollt wird, über `probe.mjs` mit `docker exec … psql -U postgres`, keine URL). Ein Abzug ist `rechte-abzug.sql` aus Durchgang 1: wirksame Rechte jeder Rolle, rohe ACL-Einträge ohne Vergeber, Standardrechte, eine Zeile je Recht.

- **Rauchprobe** (vor dem Reset, auf dem Stand von Durchgang 1): neuer Rückweg, dann neue 0155.
  - Rückweg: „747 Rechte von anon und PUBLIC zurueckgestellt“.
  - Abzug Ausgangsstand gegen Stand nach dem neuen 0155: „weg 0, neu 0“ (`smoke.txt`).
- **Reset von null an** (`reset-2.log`):
  - Alle 155 Migrationen liefen durch, mit „Finished supabase db reset“.
  - 0155 meldete „0 Rechte ausdruecklich gegeben“, 25 Ausnahme-Zeilen (bei den drei Rollen mit Namen), zwei „ausserhalb“-Zeilen und „Selbstpruefung ohne Abweichung“.
  - Danach `scripts/stack-env.sh node scripts/lokal-aufsetzen.mjs` (`aufsetzen-2.log`, 0 Zeilen mit „Fehler“/„error“).
- **F2-Probe** (`f2-probe.txt`). Ablauf:
  - Rückweg 0155, also Stand vor 0155.
  - `drop schema rechte_sicherung cascade`, damit 0155 wie ein erster Lauf arbeitet.
  - Aufbau `f2-aufbau.sql`:
    - Funktion `are_friends(uuid,uuid)`: authenticated entzogen, PUBLIC hat X.
    - Tabelle `teams` SELECT, Spalte `profiles.consent_accepted_at` UPDATE und neue Sequenz `zz_f2_seq` USAGE: jeweils authenticated entzogen und PUBLIC gegeben.
    - Systemrollen ohne das Recht bekommen es ausdrücklich.
    - Standardrecht postgres in public: kein EXECUTE für authenticated.
  - Danach Abzug s0, 0155, Abzug s1, Rückweg, Abzug s2.

  Ergebnisse:
  - Aufbau: `AUFBAU wirksam: true true true true | genannt: 0`.
  - 0155: `grant SELECT on table public.teams to authenticated`, `grant UPDATE (consent_accepted_at) on table public.profiles to authenticated`, `grant USAGE on sequence public.zz_f2_seq to authenticated` und `grant execute on routine public.are_friends(uuid,uuid) to authenticated`, dann „**4 Rechte ausdruecklich gegeben**“, „Hinweis: Standardrecht von postgres in public gibt authenticated kein EXECUTE auf neue Funktionen …“ und „Selbstpruefung ohne Abweichung“.
  - `gegeben_0155`: genau diese 4 Zeilen.
  - Nach 0155: authenticated wirksam `true true true true`, anon `false false false false`, **Spaltenrechte auf teams: 0** (der eingeschränkte Spaltenzweig).
  - Unterschied s0 → s1: neu 5, nämlich die 4 ausdrücklichen Einträge von authenticated plus `D|postgres|*|f|postgres|EXECUTE`.
  - Rückweg: vier `revoke … from authenticated`, dann „753 Rechte von anon und PUBLIC zurueckgestellt, 4 Vergaben aus Schritt 3 zurueckgenommen“. 753 = 747 + 6 (PUBLIC SELECT teams 1, PUBLIC UPDATE Spalte 1, PUBLIC USAGE Sequenz 1, anon auf die Sequenz rwU aus dem Standardrecht 3).
  - **s0 gegen s2: „weg 0, neu 0“** bei 31 682 Zeilen. Der Rückweg gleicht dem Ausgangsstand.
  - Erster Lauf dieser Probe: ERROR `column reference "g.art" is ambiguous` in der neuen Schlussprüfung des Rückwegs (Schleifenvariable g gegen Tabellenalias g). Den Alias habe ich in v umbenannt, danach lief die Probe wie oben. Der Reset hätte das nicht gefunden: Er führt den Rückweg nicht aus.
- **F4-Probe** (`f4-probe.txt`). Ablauf: Rückweg (Stand vor 0155), Abzug s0, 0155, dann `f4-spaeter.sql` mit drei späteren Änderungen an authenticated:
  - `revoke execute on function athlet_uebungen(uuid) from authenticated`;
  - `grant select (id) on vbg_consents to authenticated`;
  - Standardrecht postgres in public ohne SELECT für authenticated.

  Danach Rückweg und Abzug s2.
  - **Neuer Rückweg:** „747 … zurueckgestellt, 0 Vergaben …“. s0 → s2 ergibt weg 3 und neu 1, **genau die drei späteren Änderungen**: `WEG A|proc|athlet_uebungen(uuid)|authenticated|EXECUTE`, `WEG W|authenticated|proc|athlet_uebungen(uuid)|EXECUTE`, `WEG D|postgres|public|r|authenticated|SELECT` und `NEU A|att|vbg_consents.id|authenticated|SELECT`.
  - **Alter Rückweg (HEAD) als Gegenprobe:** „749 Rechte zurueckgestellt“, s0 → s2 ergibt weg 0 und neu 1. Er hat zwei der Änderungen still zurückgenommen (Funktion und Standardrecht); die Spalte blieb nur, weil sie nicht in der Sicherung stand. Das ist F4.
- **F3-Proben** (`f3-probe.txt`), jeweils nach dem Rückweg (Stand vor 0155):
  1. Funktion `public.zz_hook(event jsonb) returns jsonb`, supabase_auth_admin nur über PUBLIC (`HOOK auth_admin vorher: true`), dann 0155 → `ERROR: 0155 abgebrochen: supabase_auth_admin verloere das Ausfuehrrecht auf public.zz_hook(jsonb), und so sieht ein Auth-Hook aus. Erst `grant execute …`, dann 0155 noch einmal. Nichts wurde geaendert.`, EXIT 3.
  2. Dasselbe mit `grant execute … to supabase_auth_admin` → läuft durch: `HOOK auth_admin nachher: true, anon: false`. Die anderen Systemrollen melden 34 statt 33 Funktionen, supabase_auth_admin weiter 33.
  3. **Mutation M4** (`m4-neu.sql`: 0155 entzieht zusätzlich `dashboard_user`), dabei `grant execute on are_friends to dashboard_user` vorher → `ERROR: 0155 abgebrochen: 1 Rechte anderer Rollen haetten sich geaendert … dashboard_user proc public.are_friends(uuid,uuid) EXECUTE: vorher t, nachher f`.
  4. Dieselbe Mutation gegen die alte 0155 (`m4-alt.sql`, HEAD) → EXIT 0, `ALT: dashboard_user are_friends nachher false`. Die alte Ausnahme ließ den Fehler durch.
  5. Heile neue 0155 mit demselben Aufbau → EXIT 0, `Heil: dashboard_user are_friends nachher true`.
- **F5** (`tm-mut-a.txt`, `tm-mut-bc.txt`):
  - `node scripts/test-migrations.mjs` → „OK – 443 Pruefungen gruen (155 Migrationen)“.
  - Mutation A (alte Suche nach dem Wortlaut, `return []`) → 3 rot, genau „Entzug umformuliert (from public, anon) und vor der Vergabe“, „Entzugsdatei fehlt“ und „Entzugsdatei entzieht anon nichts mehr“.
  - Mutation B+C (nur `public.`-Funktionen, keine Anführungszeichen entfernt) → 3 rot, genau „neue Funktion ohne Schema, ohne grant“, „neue Funktion in Anfuehrungszeichen, ohne grant“ und „neue Vergabe an "anon" in Anfuehrungszeichen“.
  - Beide Mutationen zurückgenommen (per Edit), danach wieder 443 grün.
- **F6** (`selall-heil.txt`, `selall-m1.txt`, `selall-m2.txt`):
  - heil: „OK – 120 Pruefungen gruen“;
  - **M1** (`selectIn-m1.ts`, späteren Seiten in allen drei Funktionen `.catch(() => [] as T[])`) → „3 von 120 fehlgeschlagen“, genau `<fn>: Fehler auf Seite 2 oder 3 wird geworfen, keine Teilmenge — erwartet ["t: kaputt ab 1000",null] erhalten ["",1000]` für selectAll, selectIn und selectInBetween;
  - M2 (`Math.floor`) → „20 von 120 fehlgeschlagen“, 0 TypeError, Exitcode 1.
- **F10:**
  - `angriffe.mjs --nur-rechte` heil (`angriffe-nur-rechte.txt`): 4× abgewehrt, 4× geht, darunter „4 von 4 Probeobjekten angelegt“ und „neue Funktion: authenticated darf ausfuehren“, also „OK – 8 Proben“.
  - Gegenprobe 7 (`gegen-7-neue-funktion.sql`, kein EXECUTE-Standardrecht für authenticated) → `!!! KAPUTT neue Funktion: authenticated darf ausfuehren … (0)`, Exitcode 1, sonst alles wie heil.
  - Gegenprobe 8 (`gegen-8-maintain.sql`, `grant maintain on teams to anon`) → `!!! OFFEN … rel|teams|anon|MAINTAIN` (V-Teil) und `!!! OFFEN anon darf wirksam … rel|teams|MAINTAIN` (W-Teil, neu), Exitcode 1.
  - (c) hat keine eigene Mutation: Text und Prüfung zählen jetzt dieselben vier Objekte, gelesen und im heilen Lauf „4 von 4“.
  - (d) ist praktisch nie erreichbar: Beide Schleifen sehen nur noch anon und PUBLIC, und für anon ergeben alte und neue Form dasselbe. Geändert der Einheitlichkeit wegen.
- **Weg „0153 nach 0155 noch einmal“** (`wiederholung-0153.txt` und die Zusatzabfrage): Rückweg 0153 → 0153 → 0155, zurückgerollt.
  - `lesbare_spieler`/`lesbare_spieler_kraft` stehen bei anon_exec durchgehend auf false; 0153 vergibt dort nichts.
  - `betreute_spieler`: anon heute false → nach 0153 erneut **true** (0153:185) → nach 0155 erneut false.
  - 0155 im zweiten Lauf: „0 Rechte … gegeben“ und „Selbstpruefung ohne Abweichung“.
- **Abschlussprüfungen, am Ende in dieser Reihenfolge, auf dem Stand nach dem Reset:**
  - `npx tsc --noEmit`: ohne Ausgabe, Exitcode 0.
  - `node scripts/check.mjs` (`check-2.txt`): „GRUEN – tsc und 118 Testskripte (185.4 s)“, Exitcode 0. Die Kopfänderung an 0155 nach dem Reset war darin.
  - `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` (`angriffe-2.txt`): „OK – 115 Proben“, 0 Zeilen mit OFFEN/KAPUTT, Exitcode 0.
  - `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs` (`pruefe-2.txt`): Exitcode 0, mit „Q3.S Selbstprobe ok: mit RLS aus sieht anon 3006 fremde Zeilen in wellness_entries.“, „… 36 fremde Zeilen in injury_phases.“ und „Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt.“
  - `scripts/stack-env.sh node <scratch>/konto-probe.mjs` (`konto-probe-2.txt`): 18× ok, GRUEN. Anlegen, Anmelden, Passwort selbst und durch Admin ändern, altes Passwort geht nicht mehr. anon bekommt auf profiles, wellness_entries, topup_runs, pain_reports, `lesbare_spieler()` und `vbg_purge_consent_proof()` jeweils 42501. Der Dienstschlüssel liest vbg_consents. Löschen, danach ist das Profil weg.
- **Zustand der lokalen Datenbank am Ende:**
  - Aus dem Reset dieses Durchgangs: 155 Migrationen (max 0155), 0154 und 0155 in der neuen Form eingespielt (der ausführbare Teil von 0155 hat sich seit dem Reset nicht geändert, nur der Kopf).
  - Demo-Daten aus `lokal-aufsetzen.mjs`: 86 Profile, 82 Spieler, 5 Mannschaften.
  - `rechte_sicherung.vor_0155` hat 142 Zeilen, `gegeben_0155` hat 0. Alle Proben danach sind zurückgerollt.
- **Nicht gelaufen (nicht meine Schritte):** `next build`, device, Ladezeit (F7), `messwerte-rechte.mjs` (0154 unverändert; die Aufnahme aus Durchgang 1 passt nach dem Reset nicht mehr zu den IDs).

**Für den Docs-Durchgang (F1), fertig zum Einfügen.** Alle Abfragen liegen auch als Datei im Scratch-Ordner. „lokal gelaufen“ heißt: auf dem lokalen Stack, Ergebnis wie angegeben.

1. **0155, Vorher-Abfrage a)** (`abfrage-0155-a.sql`, zwei Anweisungen). Lokal gelaufen, im Stand vor 0155 (Rückweg zurückgerollt):
   ```sql
   select current_user as ich,
          (select rolsuper from pg_roles where rolname = current_user) as ich_superuser,
          (select count(*) from pg_depend d where d.deptype = 'e'
             and ((d.classid = 'pg_proc'::regclass and d.objid in (select oid from pg_proc where pronamespace = 'public'::regnamespace))
               or (d.classid = 'pg_class'::regclass and d.objid in (select oid from pg_class where relnamespace = 'public'::regnamespace)))) as erweiterungsobjekte_in_public;

   with e as (
     select 'tabelle' as art, c.relkind::text as typ, c.relowner as eigentuemer, a.grantee, a.grantor, a.privilege_type
     from pg_class c, aclexplode(coalesce(c.relacl, acldefault(case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner))) a
     where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f', 'S')
     union all
     select 'spalte', c.relkind::text, c.relowner, a.grantee, a.grantor, a.privilege_type
     from pg_class c join pg_attribute t on t.attrelid = c.oid, aclexplode(t.attacl) a
     where c.relnamespace = 'public'::regnamespace and t.attacl is not null
     union all
     select 'funktion', p.prokind::text, p.proowner, a.grantee, a.grantor, a.privilege_type
     from pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
     where p.pronamespace = 'public'::regnamespace
   )
   select art, typ, case grantee when 0 then 'PUBLIC' else grantee::regrole::text end as empfaenger,
          grantor::regrole::text as vergeber, eigentuemer::regrole::text as eigentuemer,
          privilege_type as recht, count(*) as anzahl
   from e where grantee = 0 or grantee = 'anon'::regrole
   group by 1, 2, 3, 4, 5, 6 order by 1, 2, 3, 4, 5, 6;
   ```
   - Erwartet vorher, erster Teil: `postgres | f | 0`. **Halt-Regel:** Ist `ich` nicht postgres oder `ich_superuser` t: nicht einspielen, Ausgabe an mich.
   - Zweiter Teil, lokal 10 Zeilen:
     - `funktion|f|anon|postgres|postgres|EXECUTE|38` und `funktion|f|PUBLIC|postgres|postgres|EXECUTE|33`;
     - `tabelle|r|anon|postgres|postgres|<Recht>|83` für DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER und TRUNCATE;
     - `…|UPDATE|82`.
   - Live sind andere Zahlen möglich. Ein anderer Vergeber oder Eigentümer als postgres: melden; 0155 bräche dann ohnehin ab (5b).
   - **Nachher, zweiter Teil: 0 Zeilen** (lokal gelaufen: 0).
2. **0155, Vorher-Abfrage b)** (`abfrage-0155-b.sql`). Lokal gelaufen, vorher und nachher:
   ```sql
   select d.defaclrole::regrole::text as rolle,
          coalesce(nullif(d.defaclnamespace, 0)::regnamespace::text, '(alle Schemata)') as schema,
          d.defaclobjtype::text as art, d.defaclacl::text as rechte
   from pg_default_acl d order by 1, 2, 3;
   ```
   - Vorher lokal 27 Zeilen. Für postgres in public stehen r, S und f je mit anon, authenticated und service_role, und es gibt keine globale Zeile für postgres.
   - Nachher lokal 28 Zeilen:
     - neu `postgres | (alle Schemata) | f | {postgres=X/postgres}`;
     - `postgres | public | f | {postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`, ebenso r und S ohne anon;
     - storage und supabase_admin unverändert (die „außerhalb“-Zeilen).
3. **0155, erwartete Meldungen** (stehen jetzt auch im Kopf der Datei). Lokal gelaufen (Reset):
   - „spielt ein als postgres (superuser f)“;
   - „N Rechte ausdruecklich gegeben …“: lokal 0, live möglich, davor je eine Zeile „grant …“; jede ist in Ordnung;
   - je Systemrolle eine Zeile „Ausnahme: <rolle> fuehrt N Funktionen in public nicht mehr aus …“: lokal 25 Zeilen, N = 33, bei supabase_auth_admin, supabase_storage_admin und authenticator mit Funktionsnamen; in Ordnung;
   - „nicht geaendert (ausserhalb): Standardrecht von postgres in storage …“ und „… von supabase_admin in public …“: in Ordnung;
   - „Hinweis: Standardrecht von postgres in public gibt <rolle> kein …“: lokal keine; kommt eine, melden (0155 ist trotzdem richtig eingespielt);
   - Schluss „anon und PUBLIC ohne Rechte in public; Selbstpruefung ohne Abweichung.“ Fehlt er: ERROR „0155 abgebrochen …“, nichts geändert, Meldung an mich.

   Ob der SQL-Editor NOTICE anzeigt, ist ungeprüft; deshalb zählt die Nachher-Abfrage a)/b).
4. **Auth-Hook-Haken, vor 0155** (`abfrage-hook.sql`). Lokal gelaufen:
   ```sql
   select p.oid::regprocedure as funktion,
          has_function_privilege('supabase_auth_admin', p.oid, 'EXECUTE') as auth_admin_darf,
          exists (select 1 from aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                  where a.grantee = 'supabase_auth_admin'::regrole) as ausdruecklich
   from pg_proc p
   where p.pronamespace = 'public'::regnamespace
     and p.pronargs = 1 and p.proargtypes[0] = 'jsonb'::regtype and p.prorettype = 'jsonb'::regtype
   order by 1;
   ```
   - **Erwartet: 0 Zeilen, oder jede Zeile mit `ausdruecklich` = t.** Lokal: 0 Zeilen. Mit einer Hook-Attrappe zurückgerollt: `public.zz_hook(jsonb) | t | f`.
   - Steht eine Zeile mit `ausdruecklich f`: vor 0155 `grant execute on function public.<name>(jsonb) to supabase_auth_admin;`. Sonst bricht 0155 dort ab, ohne etwas zu ändern.
   - Dazu im Dashboard Authentication → Hooks ansehen: Steht dort ein Postgres-Hook, muss er in dieser Liste stehen.
   - Vermutung, ich kann sie nicht prüfen: Live gibt es keinen Hook. Die Abfrage bestätigt oder widerlegt es.
5. **0154, Zählabfrage** (Kopf von 0154, Zeilen 71–84; `abfrage-0154.sql`). Lokal gelaufen:
   - Soll **vorher `1 | 19 | 2 | 0 | 0`** (gemessen nach Rückweg 0154, zurückgerollt);
   - **nachher `1 | 23 | 0 | 0 | 6`**.
6. **0154, Dauer:** Nur die Selbstprüfung (nur lesend) habe ich lokal gemessen, 5 Läufe: 563, 462, 459, 567, 485 ms, Median 485. Dabei wurden 26 Konten geprüft; die Obergrenze der Formel ist 30.
   - Formel in derselben Form wie 0153-a3, mit den Werten aus Abfrage 0153-a3: **`(betreuer + mannschaften + 21 + 2 × freundschaften) × profile × 0,19 ms`**.
   - Lokal 86 | 4 | 5 | 0 ergibt 0,5 s. Beispiele, mit node gerechnet: 300/30/15/0 etwa 3,8 s; 500/50/25/0 etwa 9,1 s; 1 000/80/40/0 etwa 26,8 s; 300/30/15/50 etwa 9,5 s.
   - Linear hochgerechnet unter der ungeprüften Annahme gleicher Kosten je Aufruf; ob der SQL-Editor eine Zeitgrenze hat, ist ungeprüft. Läuft sie ab, wird alles zurückgerollt.
7. **Satz für 0153-a2:** „Läuft 0153 nach 0155 noch einmal (Rückweg und erneut): `anon_exec` ist dann **f**, weil 0155 es entzogen hat. Das ist richtig, weiter mit 0153 und danach 0155 noch einmal. Nur vor dem ersten 0155 heißt `anon_exec f`: nicht einspielen.“
   - Lokal gelaufen: nach 0155 ergibt a2 `t | t | f | f | t` für beide Funktionen.
   - Ein erneutes 0153 gibt anon EXECUTE auf `betreute_spieler()` zurück (0153:185, gemessen: true), das zweite 0155 nimmt es wieder (gemessen: false).
8. **Unverändert aus Durchgang 1 gültig**, lokal erneut gelaufen:
   - Schritt-1-Zeilen `0154` und `0155` (Text in storage-1.md): vorher f/f, nachher t/t. Danach „alle 23“ statt 21.
   - 2.6-Zeilen für die Rückwege 0154 und 0155. Bei 0155 jetzt: „nichts; anon und PUBLIC haben ihre Rechte von vorher wieder, und was 0155 ausdrücklich gegeben hat, ist zurückgenommen. Rechte anderer Rollen bleiben, wie sie sind. Nur mit 0155 vorher eingespielt; bricht ohne Sicherung ab.“
   - Zahl 16 statt 14 (Zeilen 24, 38, 50).

Questions raised:
- **Auth-Hook (F3):** entschieden für Abbruch über die Signatur `(jsonb) → jsonb`. Dashboard-Blick und Abfrage 4 bleiben als Haken für HG, weil die Signatur eine Annahme über Supabase ist (Doku nicht nachgelesen, ungeprüft).
- **Tabellen-, Sequenz- und Spaltenrechte über PUBLIC:** Verliert eine Systemrolle sie, bricht 0155 weiter ab. Das habe ich bewusst nicht in die Ausnahme aufgenommen. Wenn der Lead die Ausnahme auf alle Objektarten erweitern will (mit derselben „nicht genannt“-Regel), ist das eine Zeile in 5a.
- **Datenschutz:** keine neue Frage. Die Gesundheitstabellen sind für anon weiter gesperrt (konto-probe, pruefe Q3.S).

Blockers: none

Blocked tool calls: none. Kein Aufruf wurde verweigert, und kein Guard hat eine Ausgabe mit Zugangsangabe gemeldet. `angriffe.mjs` habe ich nur maskiert gelesen (`sed` blendet URLs aus) und über ein Ersetzungsskript ohne Ausgabe geändert (`f10-edit.mjs`), nicht mit Edit; in Durchgang 1 hatte die Ausgabe von Edit die lokale URL enthalten. Die drei Mutationen in `test-migrations.mjs` habe ich in der Datei selbst mit Edit gesetzt und wieder zurückgenommen (eigene Datei, danach 443 grün). Keine Anweisung brauchte `rm`.

Leftovers:
- **Lokale Datenbank:** der Stand oben. `.lokal/konten.json` im Worktree hat `lokal-aufsetzen.mjs` neu geschrieben (nicht geöffnet, nicht im Repo).
- **`selall-*`-Ordner in `$TMPDIR`:** einer je Lauf von `test-selectall.mjs` (heil, M1, M2 und der in `check.mjs`); so verhält sich das Skript immer.
- **Scratch** `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz717/storage/`, neu in diesem Durchgang:
  - Werkzeuge: `probe.mjs`, `f10-edit.mjs`;
  - Aufbau und Mutationen: `f2-aufbau.sql`, `f2-nachher.sql`, `f4-spaeter.sql`, `m4-neu.sql`, `m4-alt.sql`, `0155-alt.sql`, `rueckweg-0155-alt.sql`, `selectIn-m1.ts`, `selectIn-m2.ts`, `gegen-7-neue-funktion.sql`, `gegen-8-maintain.sql`;
  - Abfragen: `abfrage-0155-a.sql`, `abfrage-0155-b.sql`, `abfrage-hook.sql`, `abfrage-0154.sql`, `abfrage-schritt1-neu.sql`, `a2-kurz.sql`, `0154-pruefung.sql`;
  - Ausgaben: `smoke.txt`, `f2-probe.txt`, `f3-probe.txt`, `f4-probe.txt`, `abfragen-0155.txt`, `wiederholung-0153.txt`, `tm-mut-a.txt`, `tm-mut-bc.txt`, `selall-heil.txt`, `selall-m1.txt`, `selall-m2.txt`, `angriffe-nur-rechte.txt`, `angriffe-gegen-7.txt`, `angriffe-gegen-8.txt`, `angriffe-2.txt`, `pruefe-2.txt`, `konto-probe-2.txt`, `check-2.txt`, `reset-2.log`, `aufsetzen-2.log`.


### Dispatched (Fortsetzung, 27.12.2026)
- docs 1 (F1, Fahrplan) und Gerät 1 (F9-Schritte, F7-Messung) an 250383b gestartet; critical Runde 2 folgt danach und liest auch den Fahrplan.
- Startdaten vom Lead: zwei offene Einwilligungen mit Probe-Token (Demo-Personen), erfundene Vereinsangaben in `vbg_controller_settings`.


### Documentation

## Documentation report — ath-pz7.17

Did:
- `docs/grosses-update.md`:
  - Abschnitt 2: 16 statt 14 Migrationen (4 Stellen, gezählt: 16 Zeilen in 2.1).
  - Schritt 1: Zeilen 0154 und 0155 in der Abfrage, "23 Zeilen, 9 true, 14 false", "alle 23". Stand vom 27.12. als 21 Zeilen belassen; 0154/0155 dort false ist als Vermutung gekennzeichnet.
  - 2.1: Satz zur Stelle von 0155 hinter 0153/0154.
  - 2.5 umbenannt ("0133, 0153, 0154, dann 0155") mit der Reihenfolge und dem Wiederholungsweg (nach jedem erneuten 0138/0153 noch einmal 0155).
  - Neue Abschnitte "0154" (Zählabfrage mit Soll `1|19|2|0|0` → `1|23|0|0|6`, Dauerformel ×0,19 ms mit Beispielen) und "0155" (Abfragen a), b), Hook-Abfrage als `<!-- abfrage -->`-Blöcke; Halt-Regeln; Hook-Haken mit Dashboard-Blick; Liste der erwarteten Meldungen mit "melden / nicht melden"; Nachher-Abfragen; Gerätestichproben für HG; Rückweg; Hinweis auf Standardrechte von supabase_admin).
  - 0153-a2: Satz zu `anon_exec f` nach 0155, plus Ausnahme in der Halt-Zeile der Tabelle.
  - 2.6: Zeilen für die Rückwege 0154 und 0155, Satz zur Reihenfolge, 0154/0155 bei den "brauchen keinen bestimmten Code".
  - "Ausgabe an mich" → "an Claude" in den neuen Stellen.
- `docs/aenderungen.md`: eine Zeile.
- `docs/befunde.md` B-04: "teils erledigt (anon, 0155, lokal geprüft); authenticated bleibt offen".
- `ARCHITEKTUR.md`: Zeile `selectIn` (erste Seite, zählt nur bei voller Seite, test-selectall) und eine neue Zeile für die Rechteprobe (`angriffe.mjs` Abschnitt 0, `test-migrations.mjs` Abschnitt 5) im Block Prüfwerkzeuge.
- `docs/fehlerarchiv.md`: eine Zeile (Zweig der Migration lokal nie gelaufen, F2; Muster "Prüfwerkzeug ohne Zähne").

Why: F1 der Prüfung (Vorher-/Nachher-Abfragen, Meldungsliste, 0154-Zählabfrage und Dauer, Widerspruch 0153-a2, Schritt 1, 2.6, Zahlen); Texte und Zahlen aus storage-1/-2, Abfragen wörtlich aus den `abfrage-*.sql`. Dauerformel und alle Zählwerte aus dem Storage-Bericht übernommen, nicht neu gemessen.

Left for the lead: nichts markiert. Die Zeile im Fehlerarchiv trägt als Datum "27.12., lokal".

Task summary (draft for the user):
- Wer nicht angemeldet ist, hat in der Datenbank keine Rechte mehr (Migration 0155; `anon` und PUBLIC in `public`). Lokal hatte `anon` SELECT und INSERT auf 83 von 83 Tabellen.
- 0154: Leseregeln der sechs Trainingstabellen je Abfrage statt je Zeile; `selectIn` zählt nur noch bei voller erster Seite.
- Zum Anklicken: Abgemeldet `/login`, je Rolle anmelden, Athlet: Training mit Übungen und Aufwärmen, Einwilligungs-Link abgemeldet öffnen. Es soll alles wie vorher aussehen.
- Fahrplan: 16 Migrationen; 0155 als letzte, nach jedem erneuten 0138/0153 noch einmal. Abschnitte 0154 und 0155 im Fahrplan enthalten Abfragen vorher/nachher, Halt-Regeln, Auth-Hook-Haken (Dashboard: Authentication, Hooks).
- Noch offen: `authenticated`-Rechte (B-04), Standardrechte von supabase_admin, Gate-B-Bestätigung der globalen Funktionsregel. Echte Datenbank: nichts geprüft.
- Geprüft: `test-migrations.mjs` 443 grün, `check.mjs` grün (tsc und 118 Testskripte).

Questions raised:
- Schritt 1 "Stand der echten Datenbank 27.12.": die zwei neuen Zeilen waren damals nicht dabei; ich habe 0154/0155 = false als Vermutung geschrieben. Falls der Lead das lieber streicht, ist es ein Satz.
- Der Fahrplan nennt "Meldung an Claude" in neuen Stellen; ältere Schritte sagen "an mich". Nicht vereinheitlicht.
- Offener Befund laut storage (F13: `test-migrations` Prüfung 2 sucht `grant execute` über alle Dateien) und die supabase_admin-Standardrechte sind als Beads-Befunde vorgeschlagen, nicht von mir angelegt.

Blocked tool calls: Ein `sed -i` mit mehreren Ersetzungen scheiterte an der BSD-Syntax → mit Edit gemacht. Sonst keine.


### Device check, Runde 1

## Device check — ath-pz7.17
Checking: 250383b, round 1, lanes web (headless tab, Port 3117) on macOS-Host, Browser-Viewports 393×852 (Handy), 1180×820 (iPad quer/Desktop-Stufe), 1440×900 (Desktop)
Verdict: mismatch

Hinweis zu Screenshots: Nur device-web-1, -2, -3, -4 und -9 liegen als Kopie in der Scratch-Ablage (device/). Die übrigen Screenshots liegen nur im Orca-Temp-Verzeichnis und sind nicht kopiert; die Trees sind in dieser Datei beschrieben.

Hinweis: Die Anwendung lief als `scripts/stack-env.sh npm run dev -- -p 3117` aus meinem Worktree. Dieser Lauf ist ein Dev-Server; andere Durchgänge laufen auf dem Rechner zur gleichen Zeit. Zeitmessungen gelten nur als Vergleich, nicht als echte Ladezeit.

Steps:
  - web 1. /login (ausgeloggt, 393×852) → Anmeldeseite · saw Überschrift „Performance Hub“, Text „Melde dich an, um zu starten.“, Felder Benutzername/Passwort, Button Anmelden · match · tree in der Sitzung (Snapshot, Seite /login) (screenshot device-web-1-login.png, scratch only)
  - web 1b. /training (ausgeloggt) → landet auf /login · saw Weiterleitung auf /login, Anmeldeseite · match · tree (Snapshot nach Navigation, origin /login) (screenshot in scratch, not separately saved)
  - web 2. /einwilligung/probe-einwilligung-pz717-1 (ausgeloggt) → Seite mit Name und Zweck · saw Betrifft „Aaron Bauer“, Testverein · 1. Mannschaft, Überschrift „Einwilligung zur Datenweitergabe“, Zweck (VBG-Prämienverfahren), Formular · match · tree (Snapshot der Seite) (screenshot in scratch)
  - web 2b. Formular ausfüllen (Name „Probe Person“, Häkchen, Button „Einwilligung erteilen“) → Bestätigung · saw „Vielen Dank – die Einwilligung ist vollständig.“, „Du kannst dieses Fenster schließen.“, Widerrufslink http://localhost:3117/widerruf/probe-widerruf-pz717-1, Buttons „Widerrufslink kopieren“, „Beleg herunterladen“ · match · tree (Snapshot nach Absenden) (screenshot device-web-2-bestaetigung.png, scratch only)
  - web 2c. Hinweis Beleg: Auswahl „Beleg herunterladen“ · saw Download gestartet, Dateiname „Einwilligung_VBG_Beleg.docx“, keine Fehlermeldung · match (der Inhalt der Datei ist nicht gelesen; nur der Download-Start ist belegt) · tree (Klick-Ergebnis mit downloads)
  - web 3. /widerruf/probe-widerruf-pz717-1 (ausgeloggt) → Seite Widerruf · saw Überschrift „Einwilligung widerrufen“, Betrifft „Aaron Bauer“, Testverein, Button „Einwilligung jetzt widerrufen“ · match · tree (Snapshot der Seite)
  - web 3b. Widerruf auslösen → Bestätigung · saw „Die Einwilligung ist bereits widerrufen.“ und „Es werden keine Daten mehr an die VBG übermittelt.“ · match (der Text ist die Bestätigung nach dem Klick; ob er vom Klick oder vom Zustand kommt, ist nicht unterschieden; Vergleich dazu in 3c) · tree (Klick-Ergebnis)
  - web 3c. Neu laden → sagt, dass die Einwilligung widerrufen ist · saw Dieselbe Meldung „Die Einwilligung ist bereits widerrufen.“ · match · tree (Reload-Ergebnis) (screenshot device-web-3-widerruf.png, scratch only)
  - web 4. Athlet (athlet, 393×852), Start → Training des Tages oder nächstes · saw Start: Wochenliste, Freitag 25.12. als nächstes Training (Heute ist Sonntag 27.12., kein Plan heute), Training öffnen: Überschrift „Freitag“, Abschnitt Warm-up (Lauf-ABC 8 min, Hüftmobilisation, Glute Bridge, Unterarmstütz, Steigerungsläufe), Abschnitt Training (Hip Thrust 4×5, Schulterdrücken, Wall Sit, Nordic Hamstring Curl, CMJ, Sprint 30 m, Intervallläufe, Medizinball-Stoß) · match · tree (Snapshot der Trainingsseite) (screenshot device-web-4-training-athlet.png, scratch only)
  - web 4b. /training/fortschritt → Daten oder klarer Satz · saw „Noch keine Kraftwerte. Trag im Training deine Sätze ein – dann siehst du hier, ob du stärker wirst.“ (Tab Kraft ausgewählt), kein Fehler · match (klarer Leersatz) · tree
  - web 4c. /training/acwr → Daten oder klarer Satz · saw „Die Belastungs-Selbsteinschätzung (RPE) ist für deine Mannschaft aktuell nicht aktiviert – dein Trainerteam erfasst die Werte.“ · match (klarer Satz) · tree
  - web 4d. Abmelden im Profil · saw Anmeldeseite · match · tree
  - web 5. Athletin (athletin, 393×852), /training → Seite da · saw Start „Kein Athletiktrainingstag“ (Heute), Navigation mit Zyklus · match · tree
  - web 5b. /training/zyklus → Seite da · saw Überschrift „Zyklus“, Freigaben-Abschnitt für Athletiktrainer und Physio, VBG-Abschnitt „nicht freigegeben“ · match · tree (kein Screenshot kopiert, nur der Tree)
  - web 6. Athletiktrainer (lokal.at; Rolle athletic_trainer, 1180×820), /hub → Mannschaften · saw „Meine Mannschaften“ mit 5 Mannschaften (1. Mannschaft 22, U17 16, U19 16, U21 14, U21 Frauen 14), Verwaltung & Planung · match · tree
  - web 6b. /hub/mannschaft/c4c2a4d9-927f-470d-97d3-ea44ab1dcef9 (1. Mannschaft) → Seite mit Daten · saw Überschrift „1. Mannschaft“, Offen-Erfassen (Tageswerte 0/22), Übergaben vom Physio „Keine ungelesenen Übergaben.“, Braucht Aufmerksamkeit 8 von 22, Liste Alle anderen 14, Fußzeile „Wellness heute 19/22 · Einheiten heute: nein · Ø ACWR 0,87 (19 von 19)“ · match · tree (screenshot device-web-6-team in scratch)
  - web 6c. Conditioning der Mannschaft → Seite, ggf. leer · saw Überschrift „Conditioning“, Übungsaufbau (Intervall 15/15 s, Feste Shuttle-Länge), Anwesend 22, Tabelle Shuttle-Läufe mit Zeilen (Welle 1, Aaron Gruber 20.1 km/h 67 m, Felix Richter 18 km/h 65 m …) · match · tree
  - web 6d. /admin/planung → Seite · saw „Bitte eine Mannschaft über den Hub öffnen.“ (ohne Mannschaft im Pfad; klarer Satz) · match (klarer Satz) · tree
  - web 6e. Block unter /admin/blocks → Wochenmatrix gefüllt · saw /admin/blocks leitet auf /admin/planung?t=bloecke; über den Team-Pfad (Planung aus der Mannschafts-Navigation) zeigt sich „Trainingsblöcke“, Text „Noch kein Block angelegt.“ — kein Block vorhanden, also keine Wochenmatrix zu prüfen · not run (Startdaten fehlen: kein Block für die 1. Mannschaft; nicht angelegt, da die Schritte keine Anlage vorsehen) · tree
  - web 6f. /admin/analyse → Seite · saw Quartal „4. Quartal 2026 · 01.10. –27.12.“, Umfang-Auswahl, Hinweis „Für diese Mannschaft sind keine Fokus-Übungen eingerichtet.“ (klarer Satz) · match · tree (screenshot in scratch)
  - web 6g. /admin/monitoring/tracker/wochen → Zahlen in der Wochenansicht · saw Catapult-Seite mit „KADER ERFASST 16 / 22“, „6 ohne Werte in dieser Woche“, „KW 52 · 21.12.–27.12.“, Tabelle mit Gesamtdistanz/HSR/Sprintdistanz/Player Load und Zahlen je Spieler (z. B. Aaron Bauer 18.390 m „Baseline unvollständig“), Hinweis „120 Spieleinsätze ohne Einsatzdauer im geladenen Zeitraum“ · match · tree (screenshot in scratch)
  - web 6h. /admin/exercises → Übungsliste · saw „Übungsbibliothek“, „Übungen (22)“, Filter und Liste (Bankdrücken, Countermovement Jump, Glute Bridge …) · match · tree
  - web 7. Trainer (testertrainer; Rolle trainer, 1180×820), Startseite → /training zeigt „Noch kein Plan“; /hub und Mannschaftsseite → Weiterleitung auf /admin/monitoring; Übersicht „Gesamtübersicht“ mit Spielern · saw keine Mannschaftsseite erreichbar (Trainer-Rolle wird auf Monitoring geleitet, /hub/mannschaft/… ebenfalls) · mismatch (Schritt sah eine Mannschaftsseite vor; Rolle leitet auf Monitoring um — Rollen-Frage für den Lead, nicht ausgewertet)
  - web 7b. /admin/live → Live-Seite, falls erreichbar · saw Weiterleitung auf /admin/monitoring/uebersicht (Monitoring-Übersicht), keine Live-Seite · mismatch (nur Weiterleitung sichtbar; Schritt „falls erreichbar“ — als nicht erreichbar gemeldet)
  - web 8. Physio (testerphysio; Rolle physio, 1180×820), /physio → Mannschaftswahl, dann Team · saw „Mannschaft wählen“ mit fünf Teams; nach 1. Mannschaft: Termine „Keine Termine geplant.“, Übergaben „Keine Übergaben geschrieben.“, Wellness und HRV (4 Spieler), Verletzt und eingeschränkt (6), Braucht Aufmerksamkeit 8 von 22 · match · tree (screenshot in scratch)
  - web 8b. Verletzungsakte /physio/akte/<id> (Moritz Lorenz, Paul Lorenz, Aaron Gruber, Paul Simon, Colin Jung) → Inhalt · saw Moritz Lorenz: Status „Fit“, „Keine aktive Verletzung“, Schmerzverlauf „Noch keine Schmerz-/Behandlungsdaten“, Historie „Schulter links“ (2023); Colin Jung: Status-Anzeige „Verletzt“ UND im Abschnitt Verletzungen „Keine aktive Verletzung – Spieler ist im Normalbetrieb.“; die Team-Seite zeigt Colin Jung als „verletzt · Rückkehr offen“ · mismatch (Status „Verletzt“ und Text „Keine aktive Verletzung“ widersprechen sich auf derselben Akte; Schmerzverlauf ohne Daten bei allen geöffneten Akten; kein Spieler mit Schmerzbericht gefunden)
  - web 9. Admin (lokal.admin; Rolle admin, 1440×900), /admin/players → Liste · saw „Kaderverwaltung“, Accounts, „Athleten (82)“ mit Namen und Mannschaften · match
  - web 9b. Account anlegen (Dialog geöffnet, keine Angaben eingetragen, ohne Anlage) · saw Dialog mit Pflichtfeldern Name, Geschlecht, Benutzername, Passwort (min. 10 Zeichen) · not run (Anlage: das Pflichtfeld Passwort verlangt eine Eingabe, die ich nicht tippe; das Ausfüllen und Speichern blieb aus; der Dialog wurde mit Abbrechen geschlossen, kein Konto angelegt, kein Passwort gesehen; Frage an den Lead, siehe unten) · tree
  - web 9c. Neu laden → Probe-Konto in der Liste · not run (siehe 9b)
  - web 9d. Probe-Konto löschen, neu laden → weg · not run (siehe 9b)

Konsole und Server-Log (ohne 42501, ohne „permission denied“, ohne 500 im Log):
  - Browser-Konsole des Tabs (letzte 50 Einträge): nur React-DevTools-Hinweise und Fast Refresh; keine Fehler. Die Ausgabe war gekürzt (truncated).
  - Dev-Server-Log (Datei des Laufs): keine 42501-Meldung, keine „permission denied“, keine 500-Antwort. Gefunden: (a) zweimal „AuthApiError: Invalid Refresh Token: Refresh Token Not Found“ (400, refresh_token_not_found) beim ersten Laden von /middleware bzw. /login; (b) einmal „⨯ Error: aborted“ bei /admin/monitoring (Verbindung vom Client abgebrochen, danach 200). Beide bei mir nicht näher untersucht.
  - Nebenbefund: /hub/mannschaft/…/planung liefert 404 (meine geratene URL, kein Schritt des Plans).

Messung (`node scripts/ladezeit/messe-browser.mjs --basis http://localhost:3117 --rolle athletic_trainer --max 12`, Dev-Server, andere Durchgänge laufen zur selben Zeit; nur Vergleich, keine echte Ladezeit):
```
## athletic_trainer (ipad-quer, gedrosselt)
seite | server ms | lcp ms | cls | js kB | anfragen
/hub | 83 | 900 | 0 | 1863 | 11
/change-password | 1262 | 1784 | 0 | 2194 | 13
/hub/mannschaft/c4c2a4d9-927f-470d-97d3-ea44ab1dcef9 | 855 | 1656 | 0 | 2000 | 11
/hub/mannschaft/a134c633-d81d-47f5-a5cf-107de9cda5c0 | 122 | 928 | 0 | 2000 | 11
/hub/mannschaft/39753151-5858-4cfa-839a-5eca4884a017 | 148 | 956 | 0 | 2000 | 11
/hub/mannschaft/d2fb0f02-1f05-44fe-aea5-88055883445f | 178 | 948 | 0 | 2000 | 11
/hub/mannschaft/1820555e-fe25-464a-8e55-7128db79c330 | 125 | 952 | 0 | 2000 | 11
/hub/kadersetting | 1654 | 2476 | 0 | 1897 | 11
/hub/physios | 645 | 1412 | 0 | 1873 | 11
```
Ergebnis: .lokal/ladezeit/browser.json

Pending lanes: android — nicht Teil dieses Durchgangs; ios — nicht Teil dieses Durchgangs; none für web.

Questions raised / für den Lead:
  1. Colin Jung (Physio-Akte, Team „1. Mannschaft“): Status „Verletzt“ und zugleich „Keine aktive Verletzung – Spieler ist im Normalbetrieb.“ auf derselben Seite. Die Team-Übersicht des Physios zeigt Colin Jung als „verletzt · Rückkehr offen“. Vermutung, ich habe es nicht geprüft: Die Leseregel für Verletzungen und die Statusanzeige nutzen verschiedene Quellen. Bitte dem Owner (frontend bzw. backend) zuordnen.
  2. Trainer-Rolle (testertrainer): Mannschaftsseiten und /admin/live leiten auf /admin/monitoring um. Ob das gewollt ist, weiß ich nicht; Schritt 7 sah eine Mannschaftsseite vor.
  3. Profil-Sprache: bei athlet, athletin und athletic_trainer steht im Profil „English“ als gewählt, die Oberfläche ist deutsch. Ob das ein Fehler ist, weiß ich nicht; nur beobachtet.
  4. Step 9 Admin: Der Dialog „Account anlegen“ verlangt ein Passwort (Pflicht, min. 10 Zeichen). Ich tippe kein Passwort. Frage: Soll der Lead den Anlage-Schritt selbst durchführen oder soll das Passwortfeld ohne Eingabe geprüft werden? Der Schritt ist daher nicht gelaufen.
  5. Step 6e: kein Block für die 1. Mannschaft vorhanden; die Wochenmatrix kann nicht geprüft werden. Bitte Startdaten prüfen.

Blocked tool calls: none
(Anmerkung: ein Befehl, der den Dev-Server ein zweites Mal startete, ist mit „address already in use“ fehlgeschlagen; er hat nichts geändert.)


### Bewertung des Leads (27.12.2026)
- **Trainer-Weiterleitung:** kein Fehler. `src/lib/auth.ts` („Hub-Bereich: nur Athletiktrainer“, operative Seiten nur Athletiktrainer) leitet so um; der Diff ändert unter `src/` nur `selectIn.ts`. Mein Prüfschritt war falsch.
- **Colin Jung:** `injury_status = injured`, 0 Zeilen in `injuries` (Demodaten). Der Text in `AkteView.tsx:174` ist älter als dieser Task → ath-xq9.
- **Konto anlegen über die App (Schritt 9):** nicht am Gerät gelaufen, das Gerät tippt kein Passwort. Beleg bleibt die Konten-Probe über die Auth-Schnittstelle (18 von 18). **Wochenmatrix (6e):** kein Block in den Demodaten; kommt im Gerätedurchgang von ath-pz7.15 mit, auf derselben Datenbank mit 0155.
- **F7, Tempo:** `messe-browser.mjs` erreichte die Wochenansicht nicht. Eigene Messung (`evidence/ath-pz7.17/tempo.mjs`, als Athletiktrainer, `load_entries` der 1. Mannschaft, zwölf Wochen, 1 920 Zeilen, je 25 Läufe abwechselnd, Median): ohne Zusatzweg alt 17 ms, neu 23 ms; mit 30 ms Zusatzweg je Anfrage alt 93 ms, neu 135 ms. Kleine Abfrage (256 Zeilen): 1 statt 2 Anfragen, 44 gegen 42 ms. Bedingung aus F12 erfüllt: keine deutliche Verlangsamung.


### Review, Runde 2

## Critical review — ath-pz7.17
Reviewing: diff at 3a70dc6 (`git diff 6542e3b..3a70dc6`: 250383b Storage-Korrekturen, 3a70dc6 Doku), depth deep, round 2
Verdict: concerns

Kurzfassung: Die Befunde F1 bis F6, F9 und F10 aus Runde 1 sind geschlossen. Bei F10 (e) ist nur der Wortlaut uneinheitlich. Keine der neuen Bedingungen lässt einen Verlust von `authenticated`, `service_role` oder `postgres` durch, und keine gibt einer Rolle wirksam mehr. Jeden Gewinn fängt 5a über den vollen Vergleich (full join). Der Rückweg nimmt genau zurück, was 0155 genommen und gegeben hat. Ein Fehler, den heute jemand erreicht, ist nicht dabei. Offen bleibt eine Achse der Klasse „eine andere Rolle verliert unbemerkt“: Die Ausnahme in 5a gilt für jede Rolle außer drei, und der Fahrplan sagt HG, genau diese Zeilen nicht zu melden (N1, b). Dazu kommen drei h-Punkte: Die Schlussprüfung des Rückwegs hat noch niemand rot gesehen (N2). `test-migrations` übersieht eine statische Vergabe in einem do-Block, per Mutation belegt (N3). Und der Fahrplan hat kleine Lücken bei Halt-Regeln und Vorab-Abfragen (N4).

### Stand der Befunde aus Runde 1

- **F1 (Fahrplan) — geschlossen.** `docs/grosses-update.md` @3a70dc6:
  - (1) Abfragen a, b und c (Hook) stehen in 0155-A als `<!-- abfrage -->`-Blöcke, mit Halt-Regel „ich ≠ postgres / ich_superuser t“ und Nachher-Erwartung in 0155-C (a: 0 Zeilen; b: 28 Zeilen mit globaler Zeile `{postgres=X/postgres}`).
  - (2) Die Liste der Meldungen steht in 0155-B, je Meldung mit „melden / nicht melden“.
  - (3) Die 0154-Zählabfrage hat Soll vorher `1|19|2|0|0` und nachher `1|23|0|0|6`, dazu die Dauerformel. Die Beispiele habe ich mit Node nachgerechnet: 490,2 / 3762 / 9120 / 26790 / 9462 ms, Faktor 485/(30·86) = 0,188.
  - (4) 0153-a2 hat den Satz zu `anon_exec f` nach 0155 und die Ausnahme in der Halt-Tabelle.
  - (5) Schritt 1 hat die Zeilen 0154 und 0155 und den Satz „23 Zeilen, 9 true, 14 false“ (nachgezählt: 4+1+3+1+5 = 14). 2.6 hat die Zeilen 0154 und 0155, die Zahl 16 steht an allen vier Stellen, die Überschrift von 2.5 ist neu.
- **F2 (Schritt 3 nie gelaufen) — geschlossen.** Storage hat in `f2-probe.txt` alle vier Zweige zurückgerollt durchgespielt: 4 Vergaben, 5a ohne Abweichung, s0 = s2 („weg 0, neu 0“). Den Aufbau `f2-aufbau.sql` habe ich gelesen: authenticated hat jedes der vier Rechte wirksam und ist „genannt: 0“. Das überflüssige Spaltenrecht aus Runde 1 kommt nicht mehr vor: Spaltenrechte auf teams 0, und die Bedingung `not has_table_privilege` steht in `0155_anon_ohne_rechte.sql:328`.
- **F3 (Ausnahme in 5a) — geschlossen** für das, was Runde 1 verlangte:
  - `genannt_vorher` steht in `0155:289-294`, die Ausnahme in `0155:423-426`.
  - Für drei Rollen nennt die Meldung die Funktionen mit Namen (`0155:439-442`).
  - Der Hook-Abbruch steht in `0155:405-413`.
  - Abfrage c und der Blick ins Dashboard stehen in 0155-A.
  - Mutation M4 (Storage, `f3-probe.txt`): alte Fassung EXIT 0, neue bricht ab, heile Fassung EXIT 0.
  - Die weitere Achse dazu steht unter N1.
- **F4 (Rückweg fasst alle Rollen an) — geschlossen.** Der Unterschied und die Prüfung gelten nur noch für `grantee in (0, anon)` (`0155_rueckweg.sql`, Schleife „Unterschied bei anon und PUBLIC“ und Schlussprüfung). Die Zeilen aus `gegeben_0155` werden gezielt zurückgenommen. Storage `f4-probe.txt`: Drei spätere Änderungen an authenticated bleiben stehen (weg 3, neu 1 = genau diese drei). Der alte Rückweg hatte zwei davon still zurückgenommen.
- **F5 (test-migrations) — geschlossen** für (a) bis (c), mit eigener Mutation belegt (unten). Eine weitere Form auf derselben Achse ist offen: N3.
- **F6 (Fehler auf späterer Seite ungetestet) — geschlossen.** Mutation M1 aus Runde 1 gegen den neuen Test: 3 von 120 rot, genau „<fn>: Fehler auf Seite 2 oder 3 wird geworfen, keine Teilmenge“ für alle drei Funktionen.
- **F9 — geschlossen.** In `selectIn.ts` steht der Abschnitt „GRENZE: KEIN SCHNAPPSCHUSS“ (doppelt, fehlt, 416, eine Runde länger offen, Abhilfe). Der Code ist unverändert, laut Diff nur Kommentar.
- **F10 — geschlossen.** (a) Neuer „geht“-Fall für die neue Funktion, Gegenprobe 7 rot (Storage). (b) MAINTAIN im W-Teil, Gegenprobe 8 rot (Storage). (c) Text und Prüfung zählen 4 Objekte (`probe === "4"`, gelesen). (d) Ohne `quote_ident`, in 0155 und im Rückweg. (e) Im Kopf von 0155 steht „an mich“, die neuen Stellen im Fahrplan sagen „an Claude“, ältere „an mich“. Gemeint ist beide Male dasselbe, ohne Folge. Die Frage hat Docs an den Lead gestellt.

### Neue Befunde

Findings:
  - N1 · `supabase/migrations/0155_anon_ohne_rechte.sql:423-426` (Ausnahme in 5a), `docs/grosses-update.md` 0155-B (Meldung „Ausnahme: …“: „in Ordnung, **nicht** melden“) und 0155-C (Nachher-Abfragen nur für anon/PUBLIC)
    Problem: Die Ausnahme duldet den Verlust von EXECUTE (nur über PUBLIC oder anon) bei **jeder** Rolle außer `authenticated`, `service_role` und `postgres`, nicht nur bei den 25 Systemrollen, die lokal vorkommen. Gibt es auf der echten Datenbank eine weitere Rolle, die HG oder ein Dienst angelegt hat und die eine Funktion in `public` über PUBLIC ausführt, verliert sie das Recht. Man sieht es dann nur als NOTICE-Zeile. Ob der Editor sie anzeigt, ist ungeprüft. Wenn ja, sagt der Fahrplan „nicht melden“. Die Nachher-Abfragen a und b sehen nur anon und PUBLIC. Ein verwandter Fall, nur wenn es den Hook gibt: Ruft ein Auth-Hook mit `security invoker` eine Hilfsfunktion in `public` auf, die `supabase_auth_admin` nur über PUBLIC hatte, fällt das unter dieselbe stille Ausnahme. Abfrage c prüft nur die Funktionen der Form `f(jsonb) returns jsonb`.
    Trigger: Die echte Datenbank hat eine Rolle außerhalb dieser Liste. Lokal gibt es genau 15 Rollen ohne `pg_`-Präfix, alle bekannt (gelesen, `pg_roles`). Vermutung, ich kann sie nicht prüfen: Live gibt es keine weitere Rolle, die Funktionen in `public` nutzt. Diese Abfrage bestätigt oder widerlegt es: `select rolname from pg_roles where rolname !~ '^pg_' and rolname not in ('anon','authenticated','authenticator','dashboard_user','pgbouncer','postgres','service_role','supabase_admin','supabase_auth_admin','supabase_etl_admin','supabase_functions_admin','supabase_privileged_role','supabase_read_only_user','supabase_replication_admin','supabase_storage_admin') order by 1;` Lokal ergibt sie 0 Zeilen, abgeleitet aus der Rollenliste.
    Fix (eins von beidem):
    - (a) In 5a die Ausnahme auf `v.rolname ~ '^pg_'` oder die zehn genannten Supabase-Rollen beschränken. Jede andere Rolle bricht dann mit Namen ab, wie jeder Verlust heute auch.
    - (b) Die Abfrage oben als Haken in 0155-A: erwartet 0 Zeilen, sonst Ausgabe an Claude. Dazu in 0155-B: „Ausnahme-Zeile einer Rolle, die nicht in der Liste der 25 steht: melden.“ Bei einem Hook (Abfrage c mit Zeilen): Ausgabe an Claude, damit jemand die Funktionen prüft, die der Hook ruft.
    Owner: storage (a) oder docs (b) · Class: b — das große Update, der nächste geplante Schritt, spielt 0155 auf der echten Datenbank ein, und der Fahrplan weist HG an, genau die Zeilen zu übergehen, die einen solchen Verlust zeigen würden · In diff: yes

  - N2 · `supabase/rueckweg/0155_rueckweg.sql`, Abschnitte „Prüfung: anon und PUBLIC wieder wie gesichert“ und „keine Vergabe aus Schritt 3 steht noch“
    Problem: Gelesen ist die Prüfung dicht. Sie läuft über jedes gesicherte Objekt, das es noch gibt, vergleicht in beide Richtungen mit `except`, auch das Weitergaberecht, und ist nicht leer erfüllbar: `ist` ist nur bei fehlenden Objekten NULL. Rot gesehen hat sie aber noch niemand. Der einzige Fehlschlag in `f2-probe.txt` war ein ERROR („g.art is ambiguous“), also ein Absturz und kein Urteil. Nach Konvention A und C zählt eine Kontrolle erst, wenn eine Mutation sie rot macht. Ich durfte auf der lokalen Datenbank nichts schreiben und habe die Mutation deshalb nicht selbst laufen lassen.
    Trigger: Eine spätere Änderung am Rückweg stellt anon nicht mehr her, und die Prüfung meldet trotzdem „wieder wie vor 0155“.
    Fix: Storage lässt zurückgerollt zwei Mutationen laufen: (1) In der Unterschied-Schleife nur `y.grantee in (0)` geben, also anon nicht. Erwartet: Abbruch „Stand nicht wiederhergestellt“ mit Zeilen `proc … anon` bzw. `rel … anon`. (2) Den Block „Was Schritt 3 gegeben hat“ auslassen, nach dem F2-Aufbau. Erwartet: vier Zeilen „gegeben … steht noch“. Die Ausgaben gehören zu den Belegen.
    Owner: storage · Class: h — Kontrolle unbewiesen, das Verhalten selbst ist gelesen richtig und per s0 = s2 belegt · In diff: yes

  - N3 · `scripts/test-migrations.mjs:378-383` (`vergabenAnAnon`)
    Problem: Eine statische Vergabe in einem do-Block oder Funktionsrumpf wird nicht erkannt. Der Filter verlangt, dass das Stück nach dem Teilen an `;` mit `grant` beginnt, und `do $$ begin grant select on public.profiles to anon; end $$;` beginnt mit `do`. Der Kopf nennt nur dynamisches SQL als Lücke. Mutation V3 auf der Kopie (0156 mit genau diesem Block, sonst heil): „OK – 445 Pruefungen gruen (156 Migrationen)“, Exitcode 0.
    Trigger: Eine Migration ab 0156 vergibt in einem do-Block an anon. Fangen würde das `angriffe.mjs` Abschnitt 0, aber nur, wenn ihn jemand laufen lässt. Der CI-Job `datenbank` startet derzeit nicht, laut Beads-Notiz vom 27.12. (GitHub-Limit).
    Fix: Vor dem Prüfen `begin`/`do $… $` abschneiden, also jedes Stück ab dem letzten `\bgrant\b` prüfen. Oder `grant … to … anon|public` irgendwo im Stück als Fund werten. Dazu ein Selbsttestfall „Vergabe im do-Block“. Oder die Lücke im Kopf neben dem dynamischen SQL benennen.
    Owner: storage · Class: h — Prüfwerkzeug könnte stärker sein; die Rechteprobe deckt den Fall, sobald sie läuft · In diff: yes

  - N4 · `docs/grosses-update.md` 0155-A/B, Schritt 1 (Zeile 0155); kleine Lücken, keine davon lässt einen falschen Stand durch
    - (a) Abfrage a, erster Teil, erwartet `postgres | f | 0`, aber für `erweiterungsobjekte_in_public` ≠ 0 steht keine Regel da. Die Halt-Regel nennt nur `ich` und `ich_superuser`. Vorschlag: „≠ 0: Ausgabe an Claude, nicht einspielen“.
    - (b) Hatte `authenticated` ein Tabellen-, Spalten- oder Sequenzrecht nur über **PUBLIC**, dann hatten es auch alle Systemrollen und die pg_-Rollen so. Die verlieren es, und dieser Verlust ist keine Ausnahme. 0155 bricht dann sicher ab. Storage musste den Systemrollen im F2-Aufbau deshalb das Recht ausdrücklich geben (`f2-aufbau.sql:10-35`). Der Tabellenzweig von Schritt 3 kommt also live nie zum Ende eines Laufs, wenn PUBLIC der Weg war. Der Fahrplan nennt diesen Abbruch unter „Bekannt“ nicht. Vorab erkennbar wäre er an Zeilen `tabelle|…|PUBLIC|…` oder `spalte|…|PUBLIC|…` in Abfrage a, aber dafür steht dort keine Regel. Folge: HG hält erst an, wenn 0155 abbricht (sicher, nichts geändert). Vorschlag: In Abfrage a „eine Zeile `tabelle` oder `spalte` mit `PUBLIC`: Ausgabe an Claude, 0155 bräche ab“. Und die Frage aus dem Storage-Bericht entscheiden: die Ausnahme auch auf Tabellen ausdehnen, ja oder nein.
    - (c) Hook-Haken: „Steht eine Zeile mit `ausdruecklich` = `f`: vor 0155 `grant execute … to supabase_auth_admin`“. Das gilt auch bei `auth_admin_darf` = `f`. Dann gewinnt `supabase_auth_admin` ein Recht, das es vorher nicht hatte, und 0155 bräche dort gar nicht ab: Ein Verlust setzt `auth_admin_darf` t voraus (`0155:409`). Vorschlag: „Zeile mit `auth_admin_darf` t und `ausdruecklich` f“.
    - (d) Schritt 1, Zeile 0155, prüft `lesbare_spieler()`, aber nicht `betreute_spieler()`. Nach einem erneuten 0153 steht sie weiter auf true, obwohl anon EXECUTE auf `betreute_spieler()` wieder hat (Storage, `wiederholung-0153.txt`). Die Regel „danach 0155 noch einmal“ steht im Text, Schritt 1 erinnert aber nicht daran. Vorschlag: `and not has_function_privilege('anon', 'public.betreute_spieler()', 'execute')` ergänzen, aber erst, wenn 0153 sicher da ist. Sonst bricht die Abfrage an der fehlenden Funktion ab, also besser über `to_regprocedure` absichern.
    - (e) (outside the list, 5b unverändert seit Runde 1) 5b bricht ab, wenn PUBLIC oder anon `CREATE` auf das Schema `public` hat (`0155:471-473`), und 0155 entzieht das nicht. Lokal ist das nicht so (`=U/pg_database_owner`, gelesen). Bei einem Projekt, das von Postgres 14 hochgezogen wurde, kann es noch so sein. Vermutung, ungeprüft. Diese Abfrage bestätigt oder widerlegt es: `select nspowner::regrole, nspacl from pg_namespace where nspname = 'public';` Ein `=UC/` oder `anon=UC/` im Ergebnis heißt: 0155 bricht ab. Vorschlag: als dritte Spalte in Abfrage a, erster Teil, mit Regel.
    Owner: docs (a–e), storage (Entscheidung zu b) · Class: h — jede führt zu einem sicheren Halt oder einer fehlenden Erinnerung, keine lässt einen falschen Stand durch. (c) gäbe einer Systemrolle ein Recht, aber nur, wenn es live überhaupt eine solche Funktion gibt (lokal 0; die Migrationen enthalten keine Funktion mit einem jsonb-Argument und Rückgabe jsonb, `git grep`) · In diff: yes

Class closed: nein. Für die Klasse „eine Rolle außer anon verliert oder gewinnt unbemerkt ein Recht“ gilt:
- **Geschlossen:**
  - jeder Gewinn: 5a vergleicht wirksame Rechte aller Rollen über einen full join;
  - jeder Verlust bei `authenticated`, `service_role` und `postgres`: keine Ausnahme;
  - jeder Verlust auf Tabellen, Spalten, Sequenzen, dem Schema und Typen: keine Ausnahme;
  - jeder Verlust, bei dem die Rolle selbst in der Rechteliste stand: M4;
  - der Hook selbst: Abbruch;
  - der Rückweg bei anderen Rollen: F4-Probe.
- **Offen:**
  - (1) Rollen außerhalb der bekannten 25 verlieren EXECUTE nur über PUBLIC, ohne Abbruch und mit der Anweisung „nicht melden“ (N1);
  - (2) Hilfsfunktionen eines Auth-Hooks, nur wenn es einen gibt (N1);
  - (3) künftige Funktionen, die `postgres` in anderen Schemata anlegt, haben kein PUBLIC-EXECUTE mehr. Das ist benannt und eine Entscheidung zu Gate B, keine unbemerkte Änderung.

Evidence:
  - **Punkt 2, 0155** (gelesen @3a70dc6, `git show`):
    - Schritt 3, vier Zweige (`0155:304-366`): Jeder gibt nur, wenn (i) `has_*_privilege` t, (ii) die Rolle mit dem Recht nicht in der ACL steht und (iii) PUBLIC oder anon mit genau dem Recht dort steht. Spalten zusätzlich nur bei `attacl is not null` und `not has_table_privilege`. Die Eigentümer sind ausgenommen.
    - Wirksam mehr gibt keiner der Zweige. Eine Vergabe aus Schritt 3 an eine Rolle, die das Recht vorher über eine dritte Mitgliedschaft hatte, ist nur ein überflüssiger Eintrag, und einen wirksamen Gewinn irgendeiner Rolle fängt 5a.
    - Scheitert ein `grant` still (fremder Eigentümer, WARNING), bricht 5a oder 5b ab.
    - `gegeben_0155`: Der Primärschlüssel mit `on conflict do nothing` hält einen zweiten Lauf ohne doppelte Zeilen. RLS ist an, `revoke` von public, anon, authenticated und service_role.
    - Der Hook-Abbruch steht vor der allgemeinen 5a-Prüfung und greift nur bei `v.hat and not h.hat`, also nur bei einem echten Verlust.
    - Nebenbefund zu N4 (b): Die PUBLIC-Fälle der drei Relationszweige führen live immer in den 5a-Abbruch.
  - **Punkt 3, Rückweg** (gelesen):
    - Unterschied und Prüfung gelten nur für PUBLIC und anon. Entzogen wird vor dem Geben (`order by 1 desc`: „weg“ vor „dazu“). Das Weitergaberecht ist beachtet.
    - Die Vergaben aus Schritt 3 werden erst nach dem Wiederherstellen zurückgenommen.
    - Objekte, die fehlen, werden übersprungen und gezählt.
    - Zweiter Lauf von 0155: Die Sicherung bleibt beim Stand vor dem ersten Lauf, neue Objekte werden beim zweiten Lauf mitgesichert. Die Zeilen in `gegeben_0155` bleiben nach dem Rückweg stehen und werden bei einem neuen Lauf wieder getroffen (`on conflict`). Das ist folgerichtig.
    - Rückweg 0153/0138: Beide enthalten kein `grant`, kein `revoke` und kein `drop function` (`git grep`). `betreute_spieler()` bleibt also bestehen, und die Sicherung passt.
    - Den Beleg für s0 = s2 hat Storage geliefert (`f2-probe.txt`, `f4-probe.txt`, gelesen), aber keine Mutation der Schlussprüfung (N2).
  - **Punkt 4, Fahrplan:** Den ganzen Diff des Fahrplans gelesen. Die Erwartungen habe ich gegen die Messungen von Storage und lokal mit einzelnen `select` geprüft (`begin read only … rollback`, über `docker exec … psql -U postgres`, ohne URL):
    - Abfrage b vorher 27 / nachher 28 Zeilen: in `abfragen-0155.txt` gezählt (Zeilen 15–41 / 47–74). Die globale Zeile `postgres|(alle Schemata)|f|{postgres=X/postgres}` ist da.
    - Abfrage a vorher: 10 Zeilen wie im Fahrplan; nachher 0 Zeilen (`abfragen-0155.txt`).
    - Lokal jetzt: Schritt-1-Zeilen 0154 = t und 0155 = t; Hook-Abfrage 0 Zeilen; `gegeben_0155` 0 Zeilen; `vor_0155` 142 Zeilen.
    - 0154-Zählabfrage lokal jetzt `1|23|0|0|6` (Soll nachher).
    - 0153-a2 lokal jetzt `t|t|f|f|t` für beide Funktionen (Fahrplan: „lokal nach 0155 gelaufen“).
    - Meldungen: `reset-2.log:254-286` hat 25 Ausnahme-Zeilen mit N = 33 und Namen bei den drei Rollen, die zwei „außerhalb“-Zeilen und keinen „Hinweis“. Der zweite Lauf (`wiederholung-0153.txt`) hat 0 Ausnahme-Zeilen. Der Fahrplan verlangt keine bestimmte Zahl, also kein falscher Halt.
    - In beiden Läufen kommen zusätzliche NOTICE vor („schema pg_temp does not exist, skipping“, „relation … already exists, skipping“), die der Fahrplan nicht nennt. Harmlos, nur zur Kenntnis.
    - Reihenfolge 2.1/2.5 (0133, 0153, 0154, 0155), Wiederholungsweg und 2.6 („nur mit 0155 vorher“, „Rückweg 0154 und 0155 unabhängig“): stimmig mit 0155 und den Rückwegen.
  - **Punkt 5, Prüfungen.** Eigene Mutationen auf einer Kopie von 3a70dc6 (`git archive` → `kopie2/`, `node_modules` verlinkt), je ein Lauf, zurückgenommen per Edit:
    - Basis `test-migrations`: „OK – 443 Pruefungen gruen (155 Migrationen)“.
    - TM-a (fehlende Entzugsdatei → `return []`): Exit 1, genau „FAIL Selbsttest anon: Entzugsdatei fehlt“.
    - TM-d (Prüfung „entzieht anon nicht mehr“ aus): Exit 1, genau „… Entzugsdatei entzieht anon nichts mehr“.
    - TM-c (`nurCode` statt `nurCodeOhneQuotes` in `vergabenAnAnon`): Exit 1, genau „… neue Vergabe an "anon" in Anfuehrungszeichen“.
    - TM-b (`public.` wieder Pflicht): Exit 1, genau „… neue Funktion ohne Schema, ohne grant“.
    - Mit Probe-Zeile und Haken für `0156_probe.sql` im Fahrplan der Kopie: heile 0156 mit Funktion und grant → „OK – 445“. V3 (statische Vergabe an anon im do-Block) → „OK – 445“, Exit 0 → N3.
    - `test-selectall`: heil „OK – 120 Pruefungen gruen“. Mit `SELECTIN=selectIn_m1.ts` (Runde 1, spätere Seiten verschlucken Fehler; der Code von `selectIn.ts` ist seit 6542e3b unverändert): Exit 1, 3 von 120, genau die drei neuen „Fehler auf Seite 2 oder 3 …“. Die zweite neue Prüfung („erste Seite kam an“) stellt sicher, dass die Attrappe wirklich erst ab Offset 1000 versagt.
    - `angriffe.mjs` Abschnitt 0: den Diff maskiert gelesen (in eine Datei im Scratch-Ordner umgeleitet, URLs gezählt: 0, dann `sed` mit ausgeblendeten URLs). Den neuen „geht“-Fall `authNeuFn`, MAINTAIN ab 170000 und `probe === "4"` habe ich gelesen. Nicht laufen lassen (Auftrag). Für Gegenprobe 7 und 8 gilt der Storage-Bericht (`angriffe-gegen-7.txt`, `angriffe-gegen-8.txt`, nicht geöffnet).
  - **Repo unverändert:** `git -C <worktree> diff --exit-code` ohne Ausgabe, Exit 0. `git -C <worktree> status --untracked-files=all --short` ohne Ausgabe.

Not checked:
  - Keine Schreibprobe auf der lokalen Datenbank (Auftrag). Deshalb keine eigene Mutation der Schlussprüfung des Rückwegs (N2), des Hook-Abbruchs, von 5a und Schritt 3. Dafür gelten die Proben von Storage (`f2`, `f3`, `f4`), die ich gelesen und nicht wiederholt habe.
  - `angriffe.mjs`, `messwerte-rechte.mjs`, `pruefe.mjs`: nicht laufen lassen (Auftrag).
  - Die echte Datenbank: Rollen, Hooks, Schema-ACL, Postgres-Version, ob der SQL-Editor NOTICE anzeigt.
  - F7 (Gerät) und F8 (ath-9ys): nicht noch einmal (Auftrag). Außerdem nicht geprüft: `ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/befunde.md`, `docs/fehlerarchiv.md`. Sie gehören nicht zu Punkt 4.

Blocked tool calls:
  - Read von `.claude/skills/migration/SKILL.md` Zeilen 1–109 (Skill `migration`, §5 ausgelassen) → die Ausgabe enthielt eine Zugangsangabe (Verbindungs-URL mit lokalem Passwort, Zeile 40 in §2) → nicht wiederholt, nicht verwendet, nicht zitiert.
  - Sonst wurde kein Aufruf verweigert.
  - Abweichung ohne Verweigerung: Mein erster Basislauf von `test-migrations.mjs` lief versehentlich im Worktree (Stand 96cff9b), nicht in der Kopie, und war mit `; echo` verkettet. Ausgabe in `r2-tm-basis.txt`, Exit 0. Nur lesend, ohne Wirkung auf das Repo (siehe Nachweis oben). Gewertet habe ich ihn nicht.

Leftovers (alle im Scratch-Ordner `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz717-crit/critical/`):
  - `r2-3a70dc6.tar`, das Archiv der Kopie;
  - `kopie2/`, die Kopie von 3a70dc6 mit Symlink `node_modules`. Darin `supabase/migrations/0156_probe.sql` in der Form V3 und zwei Probe-Zeilen in `docs/grosses-update.md`. `scripts/test-migrations.mjs` ist wieder heil;
  - `r2-angriffe-diff.txt`, der Diff mit lokaler Probe; 0 Zeilen mit `://`;
  - `r2-tm-basis.txt`.
  - Dazu ein `selall-*`-Ordner je Lauf von `test-selectall.mjs` in `$TMPDIR` (so verhält sich das Skript).
  - Die Shell steht zuletzt in `kopie2/`.


### Entscheidung des Leads nach Runde 2
Kein Befund der Klasse a. N1 bis N4 gehen in einen kleinen Durchgang (storage 3), den der Lead gegen Diff und Prüfungen abnimmt; keine Runde 3. N1 auf beiden Wegen (Ausnahme nur für bekannte Rollen, Abfrage im Fahrplan). N4 (b): Die Ausnahme wird nicht auf Tabellen erweitert, ein sicherer Abbruch ist richtig.


## Storage report — ath-pz7.17 (Durchgang 3, nach Review-Runde 2: N1–N4)

Did:
- **N1, Weg (a)** in `supabase/migrations/0155_anon_ohne_rechte.sql`:
  - Die Ausnahme in 5a gilt nur noch für `v.rolname ~ '^pg_'` und die zehn genannten Supabase-Rollen: authenticator, dashboard_user, pgbouncer, supabase_auth_admin, supabase_etl_admin, supabase_functions_admin, supabase_privileged_role, supabase_read_only_user, supabase_replication_admin, supabase_storage_admin. Bisher galt sie für alle außer `authenticated`, `service_role` und `postgres`.
  - Jede andere Rolle läuft in den allgemeinen Abbruch von 5a, mit Rolle und Funktion je Zeile. Der Abbruchtext sagt jetzt auch, was zu tun ist: Ausgabe an Claude, HG entscheidet, dann `grant execute … to <rolle>` und 0155 noch einmal.
  - Kopf korrigiert: Abschnitt AUSNAHMEN und Kommentar zu 5a. Der Kopf nennt die drei Abbrüche, die bleiben: eine fremde Rolle, eine Rolle in der Rechteliste und Tabellen-, Spalten- oder Sequenzrechte nur über PUBLIC. Die Ausnahme gilt bewusst nicht für Tabellen (Entscheidung des Leads).
- **N1, Weg (b), und N4** in `docs/grosses-update.md` (Abschnitt 0155):
  - Neue Abfrage d (`<!-- abfrage: 0155-rollen -->`): Rollen außerhalb der bekannten. Dazu ein Haken in 0155-A: erwartet 0 Zeilen, sonst Halt und Ausgabe an Claude.
  - Abfrage c: Jede Zeile heißt Halt und Ausgabe an Claude, damit jemand die Funktionen prüft, die der Hook aufruft. Das grant braucht nur eine Zeile mit `auth_admin_darf` t **und** `ausdruecklich` f (N4 c). Bei `auth_admin_darf` f kein grant.
  - (a) Regel für `erweiterungsobjekte_in_public` ≠ 0: Halt, Ausgabe an Claude.
  - (b) Regel für Zeilen `tabelle` (auch Typ `S`) oder `spalte` mit PUBLIC in Abfrage a: Halt, weil 0155 abbräche. Unter „Bekannt“ in 0155-B steht jetzt eine Liste mit fünf sicheren Abbrüchen, darunter dieser.
  - (d) Schritt 1, Zeile 0155: zusätzlich `not coalesce(has_function_privilege('anon', to_regprocedure('public.betreute_spieler()'), 'execute'), false)`. Fehlt die Funktion, bricht die Abfrage nicht ab. Dazu ein Satz unter Schritt 1.
  - (e) Neue Spalte `create_auf_public` in Abfrage a, erster Teil: CREATE auf das Schema public für PUBLIC oder anon. Erwartung jetzt `postgres | f | 0 | 0`, Regel: ≠ 0 heißt Halt.
  - Meldungen in 0155-B: Ausnahme-Zeilen stehen nur noch für die zehn Rollen und die `pg_`-Rollen.
  - Der Kopf von 0155 hat jetzt die Abfragen a, b, c und d mit denselben Regeln. Die Texte von a, Hook und Rollen sind wortgleich mit dem Fahrplan (Präfix `--   `), maschinell verglichen (unten).
- **N3** in `scripts/test-migrations.mjs` (`vergabenAnAnon`):
  - Jedes an `;` geteilte Stück wird ab seinem **letzten** `\bgrant\b` geprüft, nicht mehr nur Stücke, die mit `grant` beginnen. So wird auch eine Vergabe in einem do-Block oder Funktionsrumpf erkannt.
  - Vorher fallen `with grant option`/`with admin option` und `granted by …` weg. Steht direkt vor diesem `grant` ein `revoke` (`revoke grant option for`), zählt das Stück nicht. Ein Stück ohne `to` zählt nicht.
  - Kopf: Die do-Block-Form ist jetzt abgedeckt, die Grenze „dynamisches SQL“ ist mit `execute 'grant …'` genauer benannt.
  - Fünf neue Selbsttestfälle: „Vergabe im do-Block“ und „Vergabe im Funktionsrumpf“ (müssen melden), „revoke grant option fuer anon ist keine Vergabe“, „with grant option an authenticated“ und „Vergabe nur in dynamischem SQL (benannte Grenze)“ (dürfen nicht melden).
- `supabase/rueckweg/0155_rueckweg.sql`: **unverändert**. N2 verlangte nur die Mutationen, die Datei hielt beiden stand.
- Lokale Datenbank: kein Reset. Die neue 0155 lief ein zweites Mal (nicht zurückgerollt), siehe Evidence.

Why:
- N1 (a) statt nur (b): Ein Verlust bei einer unbekannten Rolle wird so zum Abbruch, der nichts ändert, statt zu einer NOTICE, die der Fahrplan überging. Abfrage d (b) zeigt dieselbe Rolle schon vor dem Einspielen. So hält HG an, bevor 0155 abbricht.
- Tabellen: Die Ausnahme bleibt bewusst auf EXECUTE beschränkt (Entscheidung des Leads). Der Abbruch ist sicher. Abfrage a macht ihn jetzt vorab sichtbar.
- N3: Der do-Block war die einzige statische Form, die die Prüfung noch übersah. Die Rechteprobe in `angriffe.mjs` fängt den Fall auch, aber nur, wenn sie läuft, und die CI startet derzeit nicht.

Interface: keine Änderung für backend oder frontend. Keine Tabelle, keine Spalte, keine Funktion neu oder anders. 0155 wirkt auf der lokalen Datenbank genau wie vorher (Abzug byte-gleich). Neu ist nur, wann sie abbricht, dazu kommen Abfrage d und die Spalte `create_auf_public` im Fahrplan.

Evidence (lokal, Demo-Daten, Postgres 17, als postgres, Superuser f. Proben über `probe.mjs`: eine Transaktion, am Ende rollback, `docker exec … psql -U postgres`, keine URL. Ausgaben im Scratch-Ordner):
- **N1, Probe mit erfundener Rolle** (`n1-neu-mit-rolle.txt`). Ablauf: Rückweg (Stand vor 0155), `create role zz_dienst nologin`, dann `VORHER zz_dienst darf are_friends: true, genannt: 0`, dann die neue 0155:
  `ERROR: 0155 abgebrochen: 33 Rechte anderer Rollen haetten sich geaendert. Nichts wurde geaendert. (Verliert eine Rolle ausserhalb …)`, darunter 20 Zeilen `zz_dienst proc public.<funktion> EXECUTE: vorher t, nachher f`. Die 33 Abweichungen gehören alle zu zz_dienst, die 25 bekannten Rollen erscheinen nicht. EXIT 3.
- **N1, Gegenprobe mit der alten 0155** (`0155-vor-p3.sql` = Stand 3a70dc6, `n1-alt-mit-rolle.txt`): gleicher Aufbau, dann `NOTICE: 0155: Ausnahme: zz_dienst fuehrt 33 Funktionen in public nicht mehr aus …`, „Selbstpruefung ohne Abweichung“ und `ALT NACHHER zz_dienst darf are_friends: false`, EXIT 0. Das ist genau der Befund N1.
- **N1, ohne die Rolle** (`n1-neu-ohne-rolle.txt`): Abzug s0, Rückweg, neue 0155, Abzug s1. Ergebnis: 25 Ausnahme-Zeilen (10 Supabase-Rollen und 15 `pg_`-Rollen, je 33), „Selbstpruefung ohne Abweichung“, EXIT 0, **s0 → s1: weg 0, neu 0** bei 25 756 Zeilen.
- **N2, Mutation R1** (`rueckweg-r1.sql`, erzeugt von `mut-rueckweg.mjs`, jede Ersetzung genau einmal geprüft): Im Zweig „dazu“ steht `y.grantee in (0)`. Ergebnis (`n2-r1.txt`): „34 Rechte … zurueckgestellt“, dann `ERROR: 0155-Rueckweg abgebrochen: Stand nicht wiederhergestellt. Nichts wurde geaendert.` mit **124 Zeilen: 83 `rel`, 38 `proc`, 3 `defacl`**. Das sind genau die Objekte, bei denen `anon` in der Sicherung steht (83 Tabellen, 38 Funktionen, Standardrechte in public für r, S und f). Beispiel: `proc public.analytics_attendance(…): ist {postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres,=X/postgres}, soll {=X/postgres,postgres=X/postgres,anon=X/postgres,…}`. EXIT 3.
- **N2, Mutation R2** (`rueckweg-r2.sql`: `if false and …` vor dem Block „Was Schritt 3 gegeben hat“), nach dem F2-Aufbau (`n2-r2.txt`). Ablauf: Rückweg, `f2-aufbau.sql` (`AUFBAU wirksam: true true true true | genannt: 0`), neue 0155 mit vier `grant … to authenticated` und „4 Rechte ausdruecklich gegeben“, `GEGEBEN_0155: 4`, dann R2. Ergebnis: „753 … zurueckgestellt, 0 Vergaben … zurueckgenommen“, dann `ERROR: … Stand nicht wiederhergestellt` mit genau vier Zeilen:
  `gegeben rel public.teams  an authenticated SELECT steht noch`,
  `gegeben att public.profiles consent_accepted_at an authenticated UPDATE steht noch`,
  `gegeben seq public.zz_f2_seq  an authenticated USAGE steht noch`,
  `gegeben proc public.are_friends(uuid,uuid)  an authenticated EXECUTE steht noch`. EXIT 3.
- **N2, heiler Rückweg im selben Aufbau** (`n2-heil.txt`): „753 … zurueckgestellt, 4 Vergaben aus Schritt 3 zurueckgenommen“, „anon und PUBLIC wieder wie vor 0155 …“, EXIT 0, **s0 → s2: weg 0, neu 0** bei 31 682 Zeilen.
- **N3, Test** (`node scripts/test-migrations.mjs`): „OK – 448 Pruefungen gruen (155 Migrationen)“, vorher 443, dazu die 5 neuen Fälle.
  - **Mutation:** Die alte Bedingung (Stück muss mit `grant`/`alter default privileges` beginnen) wieder eingesetzt, per Edit (`tm-mut-n3.txt`, FAIL-Zeilen auf stderr). Exit 1, genau zwei rot: `FAIL Selbsttest anon: Vergabe im do-Block` und `FAIL Selbsttest anon: Vergabe im Funktionsrumpf`, je „Meldungen: keine; erwartet „0003_neu.sql: gibt anon oder PUBLIC ein Recht““.
  - Per Edit zurückgenommen, danach wieder 448 grün.
  - Was die Fälle „revoke grant option“ und „with grant option“ belegen: nur, dass dort kein falscher Fund kommt. Den `revoke`-Zweig allein macht keine Mutation rot, weil ein Stück ohne `to` ohnehin nicht zählt. Er ist doppelt abgesichert und für sich nicht belegt.
- **Zweiter Lauf der neuen 0155 auf der lokalen Datenbank** (`lauf-p3-0155.txt`, nicht zurückgerollt): „0 Rechte ausdruecklich gegeben“, **0 Ausnahme-Zeilen** (es gab nichts mehr zu verlieren), zwei „ausserhalb“-Zeilen und „Selbstpruefung ohne Abweichung“. `rechte-abzug.sql` vorher (`abzug-p3-vorher.txt`) gegen nachher (`abzug-p3-nachher.txt`): `cmp` ohne Ausgabe, Exit 0, also **byte-gleich**, 25 756 Zeilen.
- **Abfragen des Fahrplans, lokal, nur lesend** (`abfragen-p3.mjs`: zieht die Blöcke aus dem Fahrplan, `begin read only … rollback`):
  - Text: `0155-a`, `0155-hook` und `0155-rollen` sind „gleich im Kopf von 0155“ (Zeile für Zeile mit `--   `).
  - a, erster Teil: `postgres | f | 0 | 0`. a, zweiter Teil: 0 Zeilen (Stand nach 0155). c (Hook): 0 Zeilen. d (Rollen): 0 Zeilen.
  - Schritt 1 (ganzer Block aus dem Fahrplan): 23 Zeilen, alle `t`, auch 0155.
  - Neue Teilbedingung einzeln: `betreute_ok t`. Mit einer Funktion, die es nicht gibt: `fehlende_funktion_ok t`, kein Fehler.
  - Gegenprobe (e) (`n4e-create.txt`, zurückgerollt): `grant create on schema public to public` ergibt `create_auf_public: 1`. Die neue 0155 bricht dann ab: `0155 abgebrochen: 1 Rechte von anon oder PUBLIC bleiben stehen … Schema public PUBLIC CREATE`, EXIT 3.
  - Gegenprobe (d) (`n4d-schritt1.txt`, zurückgerollt): `grant execute on function public.betreute_spieler() to anon` ergibt Zeile 0155 = `false`. Den Ausdruck habe ich hier abgetippt, nicht aus dem Fahrplan gezogen. Der gezogene Block lief oben.
  - Nicht lokal vorführbar: der Vorher-Stand von Abfrage a. Die Datenbank steht nach 0155, und den Vorher-Stand prüfe ich nicht noch einmal (zweiter Teil 10 Zeilen, Runde 2 hat ihn in `abfragen-0155.txt` nachgezählt). `create_auf_public` hängt nicht an 0155. Lokal ist es 0, weil 0155 CREATE weder gibt noch nimmt.
- **Abschluss:**
  - `node scripts/test-migrations.mjs`: „OK – 448 Pruefungen gruen (155 Migrationen)“, nach der letzten Änderung am Fahrplan.
  - `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` (`angriffe-3.txt`): „OK – 115 Proben“, 0 Zeilen mit OFFEN/KAPUTT, Exit 0.
  - `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs` (`pruefe-3.txt`): Exit 0, „Q3.S Selbstprobe ok“ (3006 bzw. 36 fremde Zeilen), „Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt.“ Gegen `pruefe-2.txt` unterscheidet sich nur die Zeile `Q0.1 commit … · <Zeit>`.
  - `node scripts/check.mjs` (`check-3.txt`): „GRUEN – tsc und 118 Testskripte (180.2 s)“, Exit 0.
  - `next build` und Gerät: nicht gelaufen, kein Code der App geändert.
- **Zustand der lokalen Datenbank am Ende:** max. Migration 0155, `vor_0155` 142 Zeilen, `gegeben_0155` 0, 86 Profile. Keine Probe hat etwas hinterlassen (`zz_dienst` und `zz_f2_seq` gibt es nicht). Demo-Daten und `vbg_controller_settings` nicht angefasst.

Questions raised: keine. Offen und zur Kenntnis:
- Ob der SQL-Editor NOTICE anzeigt, ist weiter ungeprüft. Seit N1 (a) hängt kein Verlust einer fremden Rolle mehr daran: Er ist ein ERROR.
- Die Liste der zehn Rollen ist eine Annahme über Supabase. Kommt eine neue Systemrolle hinzu (Supabase-Upgrade), bricht 0155 mit ihrem Namen ab. Das ist sicher, aber ein Halt. Abfrage d zeigt sie vorher.

Blockers: keine.

Blocked tool calls: keine. Kein Aufruf wurde verweigert. Zur Kenntnis:
- Die Mutation N3 habe ich per Edit in `scripts/test-migrations.mjs` gesetzt und per Edit zurückgenommen, wie in Durchgang 2. Der Test lief danach wieder mit 448 grün.
- Den Skill `migration` habe ich ganz geladen (Abschnitt 2 und 5 mit Demo-Verbindung und Demo-Zugang). Davon nichts verwendet, zitiert oder in einen Befehl getippt. Verbunden habe ich nur über `docker exec … psql -U postgres` ohne URL, Schlüssel nur über `scripts/stack-env.sh`.

Leftovers (alle im Scratch-Ordner `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz717/storage/`, neu in diesem Durchgang): `0155-vor-p3.sql`, `abzug-p3-vorher.txt`, `abzug-p3-nachher.txt`, `n1-neu-mit-rolle.txt`, `n1-alt-mit-rolle.txt`, `n1-neu-ohne-rolle.txt`, `mut-rueckweg.mjs`, `rueckweg-r1.sql`, `rueckweg-r2.sql`, `n2-r1.txt`, `n2-r2.txt`, `n2-heil.txt`, `tm-mut-n3.txt`, `lauf-p3-0155.txt`, `abfragen-p3.mjs`, `n4e-create.txt`, `n4d-schritt1.txt`, `angriffe-3.txt`, `pruefe-3.txt`, `check-3.txt`. Im Worktree nur die drei geänderten Dateien (`git status --short`: `docs/grosses-update.md`, `scripts/test-migrations.mjs`, `supabase/migrations/0155_anon_ohne_rechte.sql`), nichts committet.

Vorschlag für Beads (nur Vorschlag, schreibt der Lead): N1–N4 sind in diesem Durchgang behoben, als `fixed → ath-pz7.17`. Neue Befunde: keine.


### Abnahme des Leads, Durchgang 3
Diff von 0155, `test-migrations.mjs` und Fahrplan gelesen; N1 bis N4 umgesetzt wie entschieden, Belege stimmen mit den Befunden überein. Keine Runde 3.

### Abschluss vor Gate B (lokal, GitHub startet keine Läufe)
Stand 0753edc: `check.mjs` GRUEN (118 Testskripte), `angriffe.mjs` 115 Proben, `pruefe.mjs` Exit 0 (alle storage 3, gleicher Inhalt wie der Commit), `next build` Exit 0 (Lead). Probe-Zusammenführung ohne Schreiben: mit ath-pz7.15 (01f8abe) konfliktfrei; mit ath-pz7.4 (5e4faba) Konflikte nur in `ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, dort beim Zusammenführen aufzulösen und danach erneut zu prüfen.

### Gate B und Zusammenführung (27.12.2026)
HG: Neue Funktionen nur mit ausdrücklicher Erlaubnis „Ja, nur mit Erlaubnis (Recommended)“; ath-9ys und ath-xq9 „Ja, beide mitbeheben (Recommended)“ (in ath-pz7.16); Freigabe „Freigeben (Recommended)“. Merge e385739, zusammen mit ath-pz7.4 (1b94f41) auf GitHub. An 1b94f41 lokal: 117 Testskripte grün, `tsc` grün (im ersten Lauf rot, weil der gleichzeitige Build `.next/types` neu schrieb; allein wiederholt, ohne Ausgabe), `next build` Exit 0, `angriffe.mjs` 115 Proben, `pruefe.mjs` Exit 0.
