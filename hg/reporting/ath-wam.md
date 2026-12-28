# Report — ath-wam

Plan: `hg/implementation_plan/ath-wam.md` · Branch `task/ath-wam-deaktiviert-liest-nichts` ab task/ath-j84

## Protocol

### Dispatched

- 28.12.2026 storage 1 (0168, HTTP-Probe)
- 28.12.2026 backend 1 (Erkennung, Schleife, setNickname)

### Cross-agent adjustments

- Storage fragte: Reset und Neustart erlaubt? Lead: beides ja; Reset bis 0167, um einen Branch ohne 0168 nachzustellen. Demodaten danach vom Lead.
- search_path = public statt leer: vom Lead bestaetigt (Hausregel in test-migrations Abschnitt 3).
- Waechter lehnte einen Auftragstext des Leads ab (Wortfolge wie ein gesperrter Befehl); nichts ausgefuehrt, Satz umformuliert, Datei mit Write geschrieben.

### Specialist reports
## Storage report — ath-wam

Did:
- `supabase/migrations/0168_deaktiviert_liest_nichts.sql` (neu), eine Transaktion:
  - Vorprüfung: Abbruch ohne Änderung nur, wenn an `authenticator` schon ein **anderer** Wert von `pgrst.db_pre_request` steht (für alle Datenbanken oder für diese); derselbe Wert geht durch.
  - Funktion `public.zugang_pruefen()`: `returns void`, plpgsql, `stable`, `security definer`, `set search_path = public`, nur lesend. Bedingung aus `src/lib/auth.ts:41` (`if (p.active === false) redirect("/expired");`, „Ein fehlender Wert sperrt nicht“; `:31` keine Zeile → /login), im Kopf wörtlich zitiert: `exists (select 1 from public.profiles where id = auth.uid() and active = false)` → `raise sqlstate 'PT403' using message = 'Konto deaktiviert'`.
  - `revoke all … from public, anon; grant execute … to authenticated, service_role;`
  - `alter role authenticator set pgrst.db_pre_request = 'public.zugang_pruefen';`
  - Selbstprüfung: löst die Funktion **aus dem Wert der Einstellung** auf (`to_regprocedure(wert || '()')` muss die Funktion sein), prüft security definer, `search_path=public`, Rückgabe void, Rechte (authenticated, service_role ja; anon, PUBLIC nein) und ruft sie über den Namen aus dem Katalog je Rolle: service_role, Konto ohne Profil, aktives Konto → durch; deaktiviert → PT403 (vorhandene Zeile im Unterblock auf `active = false`, mit dessen Abbruch zurückgenommen, danach nachgeprüft); anon → 42501. Ohne Profile: Meldung, weiter; mit Profilen Abbruch, wenn der Sperrfall nicht geprüft wurde.
  - `notify pgrst, 'reload config';`
- `supabase/rueckweg/0168_rueckweg.sql` (neu): genau die eine Zeile `alter role authenticator reset pgrst.db_pre_request; notify pgrst, 'reload config';`, Funktion bleibt.
- `scripts/sicherheit/zugang.mjs` (neu): HTTP-Probe (unten). Läuft auch auf einer Datenbank ohne Demodaten: Gibt es keine Mannschaft, legt sie einen Wegwerf-Verein und eine Wegwerf-Mannschaft `zugang-probe-*` an und löscht beide am Ende (Reste eines abgebrochenen Laufs zu Beginn). Die Vorprobe (Dienstschlüssel liest `teams`, Status 200) steht vor dem ersten Schreiben.
- `scripts/sicherheit/angriffe.mjs`: neuer Abschnitt **0b** zwischen Abschnitt 0 und 1 (auf Anweisung des Leads), eingefügt mit einem Ersetzungsskript an einem exakten Anker (`einfuegen-0b.mjs`; die Datei nur ab Zeile 40 gelesen). A. Katalog (10 Proben): Einstellung steht genau einmal (für alle Datenbanken oder diese) und zeigt auf `public.zugang_pruefen`; Funktion da, security definer, `search_path=public`, gibt void zurück; authenticated und service_role dürfen ausführen, anon und PUBLIC nicht. B. Aufruf der Funktion, die die Einstellung **nennt** (5 Proben, je zurückgerollt): deaktiviertes Konto PT403, aktives Konto, ohne Profil und Dienstschlüssel durch, anon 42501. Neuer Schalter `--mutante15 <datei>` (SQL vor jeder Probe des Abschnitts, zurückgerollt; Lauf endet nach dem Abschnitt).
- `scripts/test-migrations.mjs`: ein Eintrag in `EXEMPT` (`zugang_pruefen`, mit Grund). Nötig, weil Abschnitt 3 für security definer einen Prüfnamen im Rumpf verlangt; die Funktion fragt nur die eigene Zeile über `auth.uid()` (wie `ist_betreuerkonto` aus 0167). Der Eintrag erlässt nur die Rechteprüfung, nicht den festen `search_path`; Abschnitte 5 und 7 unverändert.
- `docs/grosses-update.md`: Notfallzeile ganz oben; Abschnitt 2 (29 statt 28 Migrationen, Reihenfolge, Absatz „0168 kam danach dazu“, Begründung der Stelle); Übersicht Zeile 0168 (Schritt 4 nach 0166, vor 0159); Schritt 1 Zeile 0168 (36 Zeilen, 9 true / 27 false, Erklärung, „Halt“-Zeile, wenn 0168 vor dem Code true ist); Schritt 4 Haken mit Dateiname, Schlusszählung 36; 2.6 (ohne bestimmten Code, Tabellenzeile, Verhältnis zu 0155); Abschnitt „0168“ mit **Rückweg zuerst**, 0168-A (`0168-vorher`, `0168-konten`, `0168-realtime`, PostgREST-Version), 0168-B, 0168-C (`0168-einstellung` und HGs zwei Schritte); „Regelmäßig“: `0168-einstellung` bei jedem großen Update.

Why:
- Basislinie vor 0168 über HTTP (Pflicht aus der Planprüfung): Jede der fünf Rollen las, schrieb und rief nach dem Deaktivieren mit demselben Token weiter, an allen acht Endpunkten (Befund F13 lokal bestätigt).
- security definer, weil sonst „keine Zeile sichtbar“ = „durchlassen“ wäre (Planprüfung, Befund zu Regel 2). `exists … active = false` statt `is not true`, damit ein Konto ohne Profil durchgeht (gemessen: ohne_profil 200, 0 Zeilen, vorher wie nachher).
- **Abweichung vom Plan, Regel 3:** `set search_path = public` statt `''`. `scripts/test-migrations.mjs` Abschnitt 3 verlangt für jede security-definer-Funktion `set search_path = public`, ohne Ausnahme; die Regel zu lockern stand mir nicht zu. Jeder Name im Rumpf ist ausgeschrieben (`public.profiles`, `auth.uid()`), die einzige unqualifizierte Stelle ist der Operator `=` (pg_catalog wird zuerst durchsucht). Vom Lead bestätigt (msg_a44770750080): Die Hausregel bleibt, er vermerkt die Abweichung im Plan.
- Kein Recht für anon (Plan Regel 3, 0155): Folge gemessen, siehe Interface.
- Stelle im Fahrplan: nach dem Code (Schritt 3 „Ready“), nach 0166, vor 0159. Technisch setzt 0168 0155 nicht voraus (sie nimmt anon/PUBLIC das Recht selbst), geprobt ist sie nur nach 0155.

Interface:
- Funktion `public.zugang_pruefen()` → `void`; nicht von der App zu rufen. Aufruf über `/rest/v1/rpc/zugang_pruefen` möglich: service_role 204 ohne Inhalt, anon 401 42501 (gemessen).
- **Ablehnung für backend (lokal gemessen, PostgREST 14.14, `scripts/sicherheit/zugang.mjs --antwort`, Datei `probe-endstand.txt`):**
  - HTTP: Status **403**, Rumpf `{"code":"PT403","details":null,"hint":null,"message":"Konto deaktiviert"}`; bei HEAD kein Rumpf, Kopfzeile `Proxy-Status: PostgREST; error=PT403`.
  - supabase-js `.from("profiles").select("*, teams(name, access_until, clubs(access_until))").eq("id", eigene).single()`:
    `{ data: null, error: { code: "PT403", details: null, hint: null, message: "Konto deaktiviert" }, status: 403, statusText: "Konto deaktiviert", count: null }`
  - supabase-js `.rpc("lesbare_spieler")`: dieselbe Fehlerform, `status: 403`.
  - Gleich an GET, HEAD, POST, PATCH, rpc (POST und GET), Wurzelpfad `/rest/v1/`, `/graphql/v1`, für admin, athletic_trainer, trainer, physio, player.
  - Der Code wird nur in 0168 geworfen (`grep -rln PT403` über src, supabase, scripts, docs: 0168, der Eintrag in test-migrations, die Probe, der Fahrplan; im Katalog wirft nur `zugang_pruefen()` einen PT-Code).
- **`auth.getUser()` für ein deaktiviertes Konto (Anmeldesperre `ban_duration` 876000h **und** `active = false`) mit gültigem Token:** liefert den Nutzer, **kein Fehler** (`user` vorhanden, `banned_until` gesetzt, `error: null`); `GET /auth/v1/user` → 200. Meine Vorhersage (Fehler „user_banned“) war falsch. Folge für backend: `src/app/page.tsx` und die Consent-Seiten kommen mit `getUser()` durch und scheitern erst am Lesen des Profils (PT403).
- anon: an allen 8 Endpunkten 401, Code 42501 (Funktion ohne Ausführrecht). An Tabellen und rpc war das seit 0155 schon so; **neu an Wurzelpfad und `/graphql/v1`: vorher 200 (ohne Daten), jetzt 401 42501.**
- Aktive Konten, Konto ohne Profil, service_role: Status, Code und Zeilenzahl gleich der Basislinie von vor 0168, an allen 8 Endpunkten.
- Wieder aktiviert: dasselbe Token antwortet sofort wie vorher (alle 5 Rollen, alle 8 Endpunkte).
- Zusatzzeit: in der Datenbank 0,0122 ms je Aufruf (10 000 Aufrufe als authenticated, aktives Konto). Über HTTP nicht vom Rauschen zu trennen: Median GET mit Einstellung 3,13 / 1,95 / 1,44 ms, ohne 2,26 / 2,02 ms (je 300 Anfragen nacheinander, abwechselnd; der erste Lauf war der erste nach dem Start). Lokal, sagt nichts über die echte Ladezeit.
- **HTTP-Probe, Aufruf für die volle Prüfung:** `scripts/stack-env.sh node scripts/sicherheit/zugang.mjs -q` (Stand mit 0168; Exit 0 grün, 1 Abweichung, 2 Probe wertlos). Optionen: `--erwarte ohne-sperre` (vor 0168 / nach dem Rückweg), `--basislinie <datei>`, `--basislinie-schreiben <datei>`, `--antwort`, `--zeit <n>`. Verweigert jede nicht lokale URL (nur http auf 127.0.0.1, localhost, [::1]); gibt nie Token, Passwort oder Schlüssel aus (Passwörter der Wegwerfkonten entstehen im Prozess); legt sechs Wegwerfkonten `zugang-probe-*@probe.invalid` an und löscht sie am Ende (auch Reste früherer Läufe). Laufzeit lokal etwa eine Minute.
- **Vorschlag CI-Job `datenbank`:** nach `angriffe.mjs` derselbe Aufruf `scripts/stack-env.sh node scripts/sicherheit/zugang.mjs -q` (braucht PostgREST und den Anmeldedienst des frischen Stacks; ob der Job beide startet, habe ich nicht gelesen, siehe Blocked tool calls; `ci.yml` nicht angefasst). Die Katalog- und SQL-Probe gehört schon zu `angriffe.mjs` (Abschnitt 0b) und läuft damit im Job mit, sobald er wieder läuft. Sie sieht PostgREST nicht, fängt aber eine spätere Migration, die Einstellung, Funktion oder Rechte still ändert.

Evidence:
- Basislinie vor 0168 (HTTP, alle Rollen, anon, service_role): `--erwarte ohne-sperre --basislinie-schreiben basislinie-vor-0168.json` → „OK – 452 Pruefungen (ohne-sperre)“; jede deaktivierte Rolle antwortete wie aktiv (z. B. admin deaktiviert: rpc POST 200, 91 Zeilen).
- Vorhersage vor der Migration: `vorhersage-0168.md` (zutreffend bis auf `getUser`; HEAD-Code kam erst nach dem Lesen von `Proxy-Status`).
- `supabase migration up` → 0168 angewandt. Danach `zugang.mjs -q --basislinie …` → erst 7 rot: 5× HEAD (403 ohne Rumpf, Code nicht lesbar → Probe liest jetzt `Proxy-Status`) und 2× anon Wurzelpfad/graphql (200 → 401 42501, vorhergesagt, jetzt als einzige gewollte Änderung in der Probe benannt). Danach grün; Endstand: „OK – 530 Pruefungen (sperre)“ (`probe-endstand.txt`), darin je Rolle „PATCH mit neuem Wert schreibt nichts“ (mit Dienstschlüssel nachgelesen).
- Rückweg über HTTP: Rückweg, dann `--erwarte ohne-sperre --basislinie basislinie-vor-0168.json` → „OK – 529 Pruefungen (ohne-sperre)“ (deaktivierte Token lesen wieder, gleich der Basislinie; Kopie `basislinie-nach-rueckweg.json`). Rückweg zweimal (zweiter Lauf: ALTER ROLE, NOTIFY, keine Änderung). 0168 danach erneut und ein zweites Mal mit stehender Einstellung, je Schlussmeldung „… Selbstpruefung ohne Abweichung.“
- HTTP-Mutanten, je ein Lauf, danach volle Fassung neu eingespielt und über HTTP belegt (`heil-nach-mutant-N.txt`, je „OK – 529/530 Pruefungen (sperre)“):
  1. Einstellung weg (Rückweg) → 47 rot: 40× „genau 403 PT403“, 5× „PATCH … schreibt nichts“ (Wert danach true), 2× anon Wurzelpfad/graphql (`mutant-1-einstellung-weg.txt`).
  2. Funktion wirft nie → 45 rot: 40× „genau 403 PT403“, 5× „schreibt nichts“ (`mutant-2-wirft-nie.txt`).
  3. Funktion wirft für alle → zuerst „Probe wertlos“ (Exit 2) beim Aufbau mit dem Dienstschlüssel: falsche Stelle. Probe geändert (Vorprobe service_role vor dem Aufbau); danach rot an „Vorprobe service_role liest teams – 403 PT403“ (`mutant-3-wirft-fuer-alle.txt`). Dazu 3b „wirft für jedes Konto mit Token“ → 73 rot: 48× „kein PT403“ (6 Konten × 8), 25× „liest mindestens eine Zeile“ (`mutant-3b-…txt`).
  4. service_role ohne Ausführrecht → rot an „Vorprobe service_role liest teams – 403 42501“ (`mutant-4-service-ohne-recht.txt`). Zugleich gemessen: das ist der Totalausfall jeder Seite mit Dienstschlüssel.
- Selbstprüfung der Migration, zurückgerollte Varianten (`varianten/`, Bauskript `bau.mjs`), jede mit der erwarteten Meldung abgebrochen: fremder Wert („An authenticator steht schon ein anderer Wert …“), wirft nie („deaktiviertes Konto: kein Fehler; Sperrfall nicht geprueft …“), wirft für alle („service_role: PT403 …; ohne Profil: PT403 …; aktives Konto: PT403 …“), anon-Recht („anon darf ausfuehren; anon: kein Fehler“), ohne search_path („search_path nicht fest“), service_role ohne Recht („service_role ohne Ausfuehrrecht; service_role: 42501 …“), falscher Wert („Einstellung zeigt auf public.zugang_pruefe …“), security invoker („nicht security definer“), Sperrfall nicht vermerkt („Sperrfall nicht geprueft, obwohl es Profile gibt“). Zwei Varianten scheiterten zuerst an meinem Bauskript (`$$` in einer JS-Ersetzung), nicht an der Migration; korrigiert und wiederholt.
- Leere Datenbank (zurückgerollt; `delete from public.profiles` mit `session_replication_role = replica`, dafür als `supabase_admin`): „0168: keine Profile (frische Datenbank) …“, Schlussmeldung ohne Abweichung, kein Abbruch.
- Erneutes 0155 und Rückweg 0155 nach 0168, je zurückgerollt: Rechteliste der Funktion `{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`, anon f, PUBLIC f, Einstellung t, vorher gleich nachher.
- Schritt-1-Abfrage lokal: 36 Zeilen, alle t. Zeile 0168 zurückgerollt: false nach Rückweg, mit anon-Recht, ohne service_role-Recht, ohne Funktion; true heil. Abfragen 0168-vorher/-konten/-realtime/-einstellung lokal gelaufen (Werte im Fahrplan).
- Katalog lokal vorher (vor 0168): `rolconfig` von authenticator ohne pgrst-Eintrag; `postgres` nicht superuser, createrole t, ADMIN OPTION auf authenticator t; Postgres 17.6; 86 Profile, 0 deaktiviert. Auslöser auf profiles: nur `cycle_freigaben_profile_wechsel` (AFTER UPDATE OF team_id, club_id, role), feuert beim Umstellen von `active` nicht.
- Checks: `node scripts/test-migrations.mjs` → „OK – 507 Pruefungen gruen (168 Migrationen)“; `node scripts/check.mjs migrations` → „GRUEN – tsc und 1 Testskripte“; dazu die übrigen Testskripte, die Migrationen, Rückwege, `scripts/sicherheit/` oder den Fahrplan lesen, einzeln mit node (wie check.mjs, ohne tsc 13-mal): test-sicherheit 10, test-belege ok, test-befehlsregeln 199, test-loeschen 388, test-akte-schreibwege 35, test-analyse-rechte 19, test-vbg-consent 66, test-attendance 50, test-belegung 357/357, test-briefing-load 5, test-cod-tests 37, test-fortschritt 148, test-nicht-trainiert 48, alle grün. `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` → „OK – 1081 Proben“ (`angriffe-nach-0168.txt`). `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs` → ohne Fehler, „Fingerabdruck gleich – alle Konstruktionen zurueckgerollt“ (`pruefe-nach-0168.txt`). Nicht gelaufen: volle Suite, `next build` (Brief).
- **Neustart und Reset (Plan Storage 3), mit OK des Leads:**
  - Neustart (anhalten, hochfahren mit verworfener Ausgabe, `scripts/stack-status.sh`: up): Einstellung steht noch (`0: pgrst.db_pre_request=public.zugang_pruefen`), Schritt-1-Zeile 0168 t; HTTP-Probe mit Basislinie „OK – 530 Pruefungen (sperre)“ (`probe-nach-neustart.txt`). **Ein Neustart behält die Sperre.**
  - Reset bis 0167 (`supabase db reset --local --version 0167`, Protokoll `reset-bis-0167.txt`, 167 Migrationen angewandt, null Schlüssel darin gezählt): Die Einstellung ist **weg** (`rolconfig` nur noch die drei Supabase-Werte, `pgrst_einstellungen` leer, Funktion fehlt). Das Protokoll zeigt „Seeding globals from roles.sql“: Der Reset legt die Rollen neu an. PostgREST antwortet normal; Probe `--erwarte ohne-sperre` auf der leeren Datenbank „OK – 466 Pruefungen“ (`probe-nach-reset-0167.txt`; Wegwerf-Mannschaft). Der erste Lauf dort endete an der Vorprobe (keine Mannschaft, 0 Zeilen): Anlass für die Wegwerf-Mannschaft.
  - `supabase migration up --local`: 0168 angewandt; Katalog t/t/t/t/f, Zeile 0168 t; Probe „OK – 466 Pruefungen (sperre)“ (`probe-nach-migration-up.txt`), danach 0 Teams, 0 Vereine, 0 Konten übrig.
  - Rückweg auf dem Reset-Stand nicht nötig gewesen (nichts scheiterte); gemessen ist er oben über HTTP.
- **Abschnitt 0b von `angriffe.mjs`** (Demodaten vom Lead neu eingespielt): voller Lauf „OK – 1096 Proben“ (vorher 1081, also 15 neue), alle 15 „geht“ (`angriffe-mit-0b.txt`). 12 Mutanten (`varianten/m15-*.sql`, Bauskript `bau-15.mjs`), Erwartung vorher in `varianten/erwartung-15.md` geschrieben (dort stand zuerst „13 Proben“ für den heilen Stand, falsch gezählt, vor den Mutantenläufen auf 15 berichtigt; die Erwartung je Mutante blieb unverändert). Jede Mutante machte genau die erwarteten Proben rot und keine andere (Dateien `varianten/m15-NN.txt`):
  - 01 Einstellung weg → 7 (genau einmal, zeigt auf, 5 Aufrufe „keine Einstellung“)
  - 02 zweiter Wert für diese Datenbank → 7 (dieselben)
  - 03 Einstellung zeigt auf eine andere Funktion, die nie wirft → 2 (zeigt auf; deaktiviert „durch“)
  - 04 wirft nie → 1 (deaktiviert „durch“)
  - 05 security invoker → 1 (security definer)
  - 06 ohne search_path → 1
  - 07 gibt boolean zurück → 2 (void; deaktiviert „durch“)
  - 08 authenticated ohne Recht → 4 (Recht; deaktiviert, aktiv, ohne Profil je 42501)
  - 09 service_role ohne Recht → 2 (Recht; Dienstschlüssel 42501)
  - 10 Recht für anon → 2 (anon darf; anon „durch“)
  - 11 Recht für PUBLIC → 3 (anon darf über PUBLIC, PUBLIC darf, anon „durch“)
  - 12 Funktion fehlt → 13 (8 Katalog, 5 Aufrufe 42883)
  Danach Katalog unverändert (1 Wert, keine `zugang_pruefe`, service_role t, anon f).
- **Rückschritt in der Probe, gefunden und behoben:** Nach dem Einbau der Wegwerf-Mannschaft lief deren Aufräumen vor der Vorprobe. Die HTTP-Mutanten M3 (wirft für alle) und M4 (service_role ohne Recht) endeten dadurch als „Probe wertlos“ (Exit 2, „DELETE /rest/v1/teams → 403“) statt rot mit Namen. Vorprobe vor das Aufräumen gezogen; danach je ein Lauf: M3 → „!!! FEHL Vorprobe service_role liest teams – 403 PT403“, M4 → „… – 403 42501“, je Exit 1; nach jeder Mutante volles 0168 per psql neu eingespielt (Schlussmeldung ohne Abweichung). M1, M2, M3b laufen über die Prüfungen nach dem Aufbau, die Änderung berührt sie nicht (nicht wiederholt).
- Endstand des Stacks: Demodaten des Leads, 0168 eingespielt, Einstellung steht; HTTP-Probe ohne Basislinie „OK – 466 Pruefungen (sperre)“ (`probe-endstand-2.txt`; die alte Basislinie passt nicht mehr, weil die neu eingespielten Demodaten andere Zeilenzahlen geben, z. B. athletic_trainer rpc 19 statt 17); 0 Wegwerfkonten, 0 Wegwerf-Mannschaften; 86 Profile, 0 deaktiviert. Nach dem Reseed erneut: `pruefe.mjs` „Fingerabdruck gleich“ (`pruefe-endstand.txt`), test-migrations 507 grün, `check.mjs migrations` grün, test-sicherheit 10, test-befehlsregeln 199, test-loeschen 388, test-akte-schreibwege 35, test-belegung 357/357, test-briefing-load 5.
- Alle Dateien in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-wam/storage/`. Nicht entfernt, außerhalb davon: zwei Hilfsskripte im Scratchpad der Sitzung, `/private/tmp/claude-501/s/059935254690/scratchpad/kopf.mjs` und `/private/tmp/claude-501/s/059935254690/scratchpad/rpc.mjs` (lesen nur, geben keine Schlüssel aus).
- Im Arbeitsbaum: neu `supabase/migrations/0168_deaktiviert_liest_nichts.sql`, `supabase/rueckweg/0168_rueckweg.sql`, `scripts/sicherheit/zugang.mjs`; geändert `scripts/test-migrations.mjs`, `scripts/sicherheit/angriffe.mjs`, `docs/grosses-update.md`. Nichts committet.

Questions raised:
- `set search_path = public` statt `''` → Lead: bestätigt, Hausregel bleibt, Abweichung wird im Plan vermerkt.
- anon bekommt am Wurzelpfad `/rest/v1/` und an `/graphql/v1` jetzt 401 statt 200. Laut 0155 braucht kein Weg der App anon an der Schnittstelle; ob Supabase-Werkzeuge (Dashboard, Studio) den Wurzelpfad als anon lesen, ist ungeprüft. Auf der echten Datenbank fehlt 0155 noch: Dort liefert anon heute 200 (leere Listen bzw. Daten nach RLS), nach 0168 überall 401 (Vermutung, folgt aus der lokalen Messung).
- **Gemeinsamer Stack (berichtigt):** Meine Vermutung war, ein Reset auf einem Branch ohne 0168 lasse die Einstellung stehen und jede PostgREST-Anfrage scheitere für alle Arbeitsbäume. **Gemessen ist das Gegenteil:** Der Reset bis 0167 legt die Rollen neu an und entfernt die Einstellung; PostgREST antwortet danach normal (466 Prüfungen OK). Ein Neustart behält sie. Darum kein Hinweis für lokale Arbeit im Fahrplan (Anweisung des Leads: nur wenn sie stehen bleibt). Bleibt eine Lage, die ich nicht gemessen habe: 0168 eingespielt, danach die Funktion von Hand gelöscht, ohne Reset. Dann zeigt die Einstellung ins Leere; Abhilfe ist der Rückweg.
- Für die echte Datenbank sagt der lokale Reset nichts: Dort gibt es keinen Reset, und ob ein Supabase-Upgrade die Einstellung behält, ist ungeprüft (Abfrage `0168-einstellung` unter „Regelmäßig“).
- Der Wortlaut der Protokollzeile, die HG in 0168-C in den Vercel-Protokollen suchen soll, kommt von backend (Backend 2); im Fahrplan steht ein Verweis, docs trägt ihn ein.
- „Code nachweislich live“: Im Fahrplan ist das Schritt 3 (Vercel „Ready“ für den Commit des Updates), wie bei 0133/0157/0160. Ein eigenes Live-Zeichen des neuen Codes vor 0168 gibt es nicht; die Protokollzeile erscheint erst, wenn die Datenbank sperrt.
- Gesundheitsdaten: keine Tabelle, keine Spalte, keine Leseregel geändert; die Sperre nimmt einem deaktivierten Konto den Zugriff auf alle (auch Art.-9-)Daten. Realtime und Storage sind nicht erfasst (lokal aus; echte Datenbank: Abfrage `0168-realtime`).

Blockers: none

Blocked tool calls:
- `grep` über `.github/workflows/ci.yml` nach dem Start-Befehl des Stacks u. a. → abgelehnt vom secret-guard („project's secret pattern #5: Stack-Start ohne verworfene Ausgabe“), weil das Suchmuster den Text des Befehls enthielt; keine Ausgabe erhalten. Nicht in anderer Form wiederholt; der CI-Vorschlag stützt sich auf die Beschreibung im Profil, der Workflow ist ungelesen.
- `orca orchestration ask` mit der Rückfrage zu Reset und Neustart → abgelehnt vom secret-guard (dasselbe Muster #5), weil der Fragetext den Namen des Start- und Stoppbefehls der CLI enthielt; nichts wurde ausgeführt. Dieselbe Frage ohne den Befehlsnamen gestellt („Stack anhalten und wieder hochfahren“), Nachricht msg_0534718367fa. Der Befehl selbst lief nie.
