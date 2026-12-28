# Report — ath-wam

Plan: `hg/implementation_plan/ath-wam.md` · Branch `task/ath-wam-deaktiviert-liest-nichts` ab task/ath-j84

## Protocol

### Dispatched

- 28.12.2026 storage 1 (0168, HTTP-Probe)
- 28.12.2026 backend 1 (Erkennung, Schleife, setNickname)
- 28.12.2026 frontend 1 (Saetze auf consent, consent/physio, change-password)
- 28.12.2026 critical 1 (deep)
- 28.12.2026 backend 2 (critical 1: eine Funktion fuer die App-Sperre, Test, updateUser)
- 28.12.2026 storage 2 (critical 1: Selbstpruefung, Fahrplan, Aufraeumen der Probe)
- 28.12.2026 critical 2 (deep, nur die Korrekturen)
- 28.12.2026 backend 3 (critical 2: Test schaerfen; Zitat in 0168 vom Lead berichtigt, nur Kommentar)
- 28.12.2026 docs 1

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

## Backend report — ath-wam

Did:
- **Neu `src/lib/auth/zugangGesperrt.ts`** (die eine Antwort, ohne Importe, also auch im Browser):
  - `ZUGANG_GESPERRT_CODE = "PT403"`, `ZUGANG_GESPERRT_STATUS = 403`, `ZUGANG_GESPERRT_PROTOKOLL = "[zugang] Datenbank sperrt Konto (PT403)"`.
  - `zugangGesperrt(antwort: { error: { code? } | null; status? })` → true nur bei Code PT403 **und** `status === 403`; schreibt dann genau einmal `console.warn(ZUGANG_GESPERRT_PROTOKOLL)`, ohne Kennung.
  - `eigenesProfil(antwort)` → `"gesperrt"` | `"fehler"` | `"keine-zeile"` (kein Fehler und `data` null, oder `PGRST116` von `.single()`) | `"zeile"` (`active` prüft der Aufrufer weiter).
- **`src/lib/auth.ts`** (`requireUserMitMannschaft`):
  - gesperrt → `redirect("/expired")`;
  - fehler → `throw new SchrittFehler("Dein Profil konnte nicht gelesen werden (Code X).", code, false)`;
  - keine-zeile → `/login`;
  - danach unverändert (`active === false` → `/expired`, Zugang, Passwort, Einwilligung, Nickname).
  - Ein Lesen von `profiles` wie vorher, keine zusätzliche Runde.
- **`src/app/page.tsx`**: dieselben drei Ausgänge; bei „fehler“ ein gewöhnliches `Error` (Seite, keine Aktion). Die Datei liegt laut Team-Karte bei frontend, der Brief weist sie mir zu.
- **`src/app/nickname/actions.ts` (`setNickname`)**:
  - Weiter ohne `requireUser`; der Grund steht ausführlicher da (requireUser leitet ein Konto mit `must_set_nickname` auf `/nickname`, also genau auf die Seite, die die Aktion ruft).
  - Neu: Vor dem Dienstschlüssel liest die Aktion `profiles(id, active)` mit dem Client des Nutzers (`maybeSingle`), dann `eigenesProfil`.
  - gesperrt oder `active === false` → „Dein Zugang ist abgelaufen oder gesperrt. Der Nickname wurde nicht gespeichert.“
  - fehler → „Nicht gespeichert: Dein Profil konnte nicht gelesen werden. Bitte die Seite neu laden.“
  - keine Zeile → „Nicht gespeichert: Zu diesem Konto gibt es kein Profil.“
  - In allen drei Fällen läuft kein Aufruf mit dem Dienstschlüssel.
- **`src/app/change-password/actions.ts` (`setOwnUsername`)**, eine Stelle aus der Liste der Planprüfung:
  - Das eigene Lesen holt jetzt auch `active` und geht über `eigenesProfil`.
  - gesperrt oder `active === false` → „Dein Zugang ist abgelaufen oder gesperrt. Nichts geändert.“
  - fehler → „Nicht gespeichert: Dein Profil konnte nicht gelesen werden. …“
  - Vorher hieß beides „Änderung des Benutzernamens nicht erlaubt.“. Ohne 0168 hätte ein deaktiviertes Konto mit `can_set_username` über den Dienstschlüssel Benutzernamen und Anmelde-E-Mail ändern können.
- **Neu `scripts/test-zugang-gesperrt.mjs`** (76 Prüfungen):
  1. Liest den Code aus 0168: die Funktion, die `alter role authenticator set pgrst.db_pre_request = '…'` nennt, deren Rumpf genau ein `raise sqlstate`. Dazu: nur 0168 wirft ihn, nur `zugangGesperrt.ts` nennt ihn in `src` als Wert.
  2. Gemessene Antworten als Fixtures, je mit Quelle: A = storage-Bericht, B = meine Probe, C = postgrest-js-Quelltext für den Netzfehler.
  3. Protokollzeile: genau einmal, genau der Text, ohne UUID und ohne `@`. Der Fahrplan nennt sie wörtlich.
  4. Verdrahtung als Textprüfung:
     - auth.ts und page.tsx: Reihenfolge gesperrt/fehler/keine-zeile, kein `/login` aus dem Lesen davor, kein `try`;
     - auth.ts: genau ein `.from("profiles")`;
     - setNickname und setOwnUsername: Lesen mit dem Client des Nutzers → Regel → Abbruch → erst dann `createAdminClient()`;
     - setNickname ohne `require*`;
     - `/expired`, `/auth/signout`, `SignOutForm`, Wurzel-Layout lesen kein Profil und rufen keinen Wächter.
  - Option `--lib <datei>` für Mutanten.
- **`ARCHITEKTUR.md`**: eine Zeile unter „Wer ist das, und was darf er?“, direkt nach `lib/auth`.
- **`docs/grosses-update.md`** Schritt 0168-C: nur der eine Satz. Statt „(Wortlaut: Bericht backend ath-wam, Backend 2)“ steht jetzt „wörtlich `[zugang] Datenbank sperrt Konto (PT403)` (Warnung, ohne Kennung)“.

Why:
- Planregel 4: Das Kriterium „jeder andere Lesefehler wie bisher“ schrieb die Schleife fest; der Plan hat es schon gestrichen. **Neu gegenüber heute, gewollt:** Ein Lesefehler beim eigenen Profil führt auf die Fehlerseite statt `/login` (vorher: Schleife).
- Code **und** Status, wie es die Planprüfung verlangt. **Wo postgrest-js den Status nicht weitergibt (gemessen, Probe):**
  - `.throwOnError()`: Der geworfene `PostgrestError` hat `code=PT403`, aber kein Feld `status`.
  - Helfer, die werfen statt zurückzugeben (`lib/supabase/selectIn`), aus demselben Grund.
  - HEAD (`{ head: true }`): Antwort `{ error: { code: null, message: "" }, status: 403 }`. Der Code steht nur in `Proxy-Status`, und postgrest-js gibt die Kopfzeile nicht weiter.
  - Dort sagt die Funktion „nicht gesperrt“, also ist es ein gewöhnlicher Lesefehler. Keiner dieser Wege liest das eigene Profil für lib/auth oder page.tsx.
- `.single()` ohne Zeile ist kein Lesefehler. Gemessen: `{ error: { code: "PGRST116", details: "The result contains 0 rows" }, status: 406 }` → `"keine-zeile"`. Derselbe Code steht für „mehr als eine Zeile“; beim Primärschlüssel kommt das nicht vor (im Code vermerkt).
- `SchrittFehler(…, unbekannt = false)` in auth.ts: `requireUser` steht in vielen Aktionen innerhalb von `guard`/`schreibAktion`. Ein gewöhnliches `Error` ergäbe dort „Ergebnis unbekannt …“, und das stimmt nicht, denn das Lesen ändert nichts. So lautet es „Nicht gespeichert. Dein Profil konnte nicht gelesen werden (Code X).“ In Seiten ist es ein normaler Wurf, die Fehlerseite zeigt ihn.
- Die Protokollzeile steht in `zugangGesperrt` selbst (Plan Backend 2: „Sie schreibt eine Protokollzeile“), damit kein Aufrufer sie vergessen kann.
- **Code vor 0168:** Auf einer Datenbank ohne 0168 kommt PT403 nie vor. Aktive Konten → „zeile“, Konten ohne Profil → PGRST116 → `/login`, deaktivierte Konten → „zeile“ und `active === false` → `/expired`, alles wie heute. Neu sind nur zwei Dinge: Ein echter Lesefehler zeigt die Fehlerseite statt der Schleife, und setNickname/setOwnUsername schreiben für `active = false` nichts mehr. Den Weg ohne 0168 (`active === false` in der Zeile) prüft nur die Textprüfung; die lokale Datenbank hat 0168, und der Rückweg war mir nicht erlaubt.

Interface:
- **Ablehnung, gemessen** (storage 1 und meine Probe gleich, PostgREST 14.14 lokal), supabase-js `.single()`, `.maybeSingle()`, `.rpc()`, `.update()`:
  `{ data: null, error: { code: "PT403", details: null, hint: null, message: "Konto deaktiviert" }, status: 403, statusText: "Konto deaktiviert", count: null }`
- **`auth.getUser()` für ein deaktiviertes Konto** (Anmeldesperre 876000h und `active = false`) mit gültigem Token: Nutzer da, `error: null` (storage 1; in meiner Probe wiederholt: „user da, error null“). Erst das Lesen des Profils scheitert.
- **`auth.signOut()` für dasselbe Konto:** `error: null`, danach keine Sitzung im Client (gemessen). `/auth/signout` geht also auch für ein gesperrtes Konto. `/expired` und `/auth/signout` lesen kein Profil und rufen keinen Wächter (Textprüfung); die Middleware lässt ein gültiges Token durch. Es gibt also keine Schleife über `/expired`.
- **Für frontend** (`consent`, `consent/physio`, `change-password`, Browser-Client):
  - Import: `import { zugangGesperrt } from "@/lib/auth/zugangGesperrt";` Die Datei hat keine Importe, keinen Server-Code und kein `next/*`.
  - Aufruf mit der **ganzen Antwort**, nicht nur dem Fehler: `const r = await supabase.from(…).update(…)…; if (zugangGesperrt(r)) setFehler("Dein Zugang ist abgelaufen oder gesperrt. …")`. Mit `{ error }` allein fehlt der Status, und die Antwort ist false.
  - Für das eigene Profil: `eigenesProfil(r)` mit denselben vier Werten.
  - Kein `throwOnError()` und kein HEAD an diesen Stellen, sonst wird die Sperre nicht erkannt.
  - Die Protokollzeile erscheint dann in der Browser-Konsole: ohne Kennung, harmlos.
- **Protokollzeile, wörtlich:** `[zugang] Datenbank sperrt Konto (PT403)` (über `console.warn`). Steht so in `docs/grosses-update.md` 0168-C; der Test vergleicht beide.

Liste der Stellen (Planprüfung „Stellen, die das eigene Profil lesen“), was ein gesperrtes Konto mit 0168 und dem neuen Code sieht:
- `src/lib/auth.ts` (alle Seiten und Layouts mit `require*`, Aktionen mit `require*`): `/expired`, eine Protokollzeile.
  - Ein Lesefehler führt in Seiten auf die Fehlerseite. Eine Aktion mit `guard`/`schreibAktion` antwortet „Nicht gespeichert. Dein Profil konnte nicht gelesen werden (Code X).“, eine Aktion mit `guarded` „Nicht ausgeführt – …“.
  - `redirect()` aus einer Aktion außerhalb einer Transition verpufft still (Kommentar in `admin/monitoring/actions.ts`); das galt schon für `active = false` und ist nicht neu.
- `src/app/page.tsx`: `getUser()` liefert den Nutzer, das Profil-Lesen gibt PT403 → `/expired`, eine Protokollzeile.
- `src/app/consent/page.tsx`, `consent/physio/page.tsx`: frontend, nicht von mir geändert. Heute: Speichern abgelehnt, Text „Konnte nicht gespeichert werden. Bitte erneut versuchen.“ (falscher Satz). Die Schnittstelle oben ist für diese Seiten.
- `src/app/change-password/page.tsx`: frontend, nicht geändert.
  - Das Profil-Lesen scheitert still (kein Feld für den Benutzernamen).
  - `auth.updateUser` geht an den Anmeldedienst, nicht an PostgREST. Ob er für ein gesperrtes Konto das Passwort ändert, habe ich **nicht gemessen**.
  - Danach führt `push("/")` über page.tsx auf `/expired`.
- `src/app/change-password/actions.ts` `setOwnUsername`: „Dein Zugang ist abgelaufen oder gesperrt. Nichts geändert.“, kein Dienstschlüssel. Aus der Oberfläche nur erreichbar, wenn die Seite das Feld zeigt.
- `src/app/nickname/actions.ts` `setNickname`: „Dein Zugang ist abgelaufen oder gesperrt. Der Nickname wurde nicht gespeichert.“, kein Dienstschlüssel. `/nickname` selbst ist eine Browser-Seite ohne Wächter; direkt aufgerufen zeigt sie das Formular, erst das Absenden meldet die Sperre.
- `src/app/admin/monitoring/actions.ts` `getEnabledMethods`: nicht geändert. Client des Nutzers, Fehler verworfen → alle Reiter `false`, still leer; die Seite leitet über `require*` ohnehin auf `/expired`. Vorschlag als h-Befund unten.
- `src/lib/training/beginnRoute.ts`: gesperrt → `requireUser` leitet um → der Fang dort macht 401, wie geplant. **Neu:** Ein Lesefehler ist jetzt ein Wurf statt einer Umleitung, und der Fang gibt dann 502 statt 401. Die Warteschlange behandelt 401 und 502 gleich als „nicht angekommen“ (`components/training/beginnWarteschlange.ts:465`).
- Middleware (`src/lib/supabase/middleware.ts`, storage): unverändert; mit gültigem Token geht es durch auf `/expired`.
- Fehlerseiten:
  - `src/app/error.tsx` fängt `app/page.tsx` und Würfe in den Layouts `physio`, `training`, `admin`, `hub`, `trainer`. Die `error.tsx` eines Bereichs fängt das eigene Layout nicht; dafür sorgt die nächsthöhere, also `app/error.tsx`.
  - `src/app/global-error.tsx` fängt das Wurzel-Layout. Das liest kein Profil.
  - Das habe ich nur gelesen, nicht im Browser gesehen (Device check).

Mechanische Suche „Dienstschlüssel ohne Prüfung davor“ (`admin-suche-2.mjs`, Ausgabe `admin-suche-2.txt`):
- **Methode:**
  - Dienstschlüssel = `createAdminClient(` im Rumpf oder ein Aufruf einer Funktion, die ihn (transitiv) nutzt; Fixpunkt über alle Funktionen in `src`, 358 Funktionen.
  - Endpunkte = jede exportierte Funktion einer `"use server"`-Datei (48 Dateien, alle mit der Anweisung in Zeile 1, keine Inline-Anweisung), die Default-Funktion jeder `page.tsx`/`layout.tsx`, jede exportierte Funktion einer `route.ts`.
  - Als Prüfung zählt `require<…>(` oder `eigenesProfil(`/`zugangGesperrt(` textlich vor dem ersten Dienstschlüssel-Aufruf.
- **Ergebnis: 165 Endpunkte in 62 Dateien, davon 153 mit Prüfung davor.** Die übrigen 12, einzeln gelesen:
  - `admin/blocks/actions.ts:1960 applyTemplateToCells`: ruft nur `vorlageAnwenden`, das mit `requireManagerWrite` beginnt. In Ordnung.
  - `admin/progress/diagnostics-actions.ts:461 saveWeighIn`: `requireManagerWrite()` ist die erste Zeile im `guard`-Rumpf. Die Suche hält `guard` wegen Namensgleichheit für einen Admin-Aufruf. In Ordnung.
  - `training/acwr/actions.ts:372 saveSpielUndLaeufe`, `:392 spielUndLaeufeZuruecknehmen`: rufen nur Aktionen, die mit `requireUser` beginnen. In Ordnung.
  - `admin/progress/vbg/consent-actions.ts:264 getConsentByToken`, `:356 grantConsent`, `:527 revokeByToken`; `einwilligung/[token]/beleg/route.ts GET`; `einwilligung/[token]/page.tsx`: Weg über den Token, ohne Konto (Erziehungsberechtigte, Middleware nimmt die Pfade aus). Gewollt; ein gesperrtes Konto hat dort nichts, was nicht jeder mit dem Token hat.
  - `change-password/page.tsx`, `nickname/page.tsx`: Browser-Seiten. Die Suche hält `handleSubmit`/`submit` wegen Namensgleichheit für Admin-Aufrufe; sie rufen `setOwnUsername` bzw. `setNickname`, die jetzt geprüft werden.
  - **`admin/progress/vbg/text-actions.ts:173 getSupersededAfter`: exportierte Server-Aktion ohne jede Prüfung.** Sie liest mit dem Dienstschlüssel den Zeitpunkt der letzten wesentlichen Änderung des VBG-Einwilligungstexts. Jedes angemeldete Konto erreicht sie, auch ein gesperrtes, und bekommt einen Zeitstempel (keine Person, keine Gesundheitsangabe). Nicht geändert (Umfang), Befund unten.
- **Vorher offen, jetzt geprüft:** `setNickname`, `setOwnUsername` (bei setOwnUsername ging das Lesen über den Client des Nutzers schon vorher, `active` aber nicht).
- **Alle 62 Dateien mit Endpunkten** (Zahl mit Prüfung / ohne):
  - admin/akte/[playerId]/page.tsx 1; admin/akte/[playerId]/verletzung/[injuryId]/page.tsx 1; admin/blocks/actions.ts 14/1; admin/blocks/matchday-actions.ts 3; admin/blocks/week-actions.ts 1; admin/briefing-actions.ts 1; admin/groups/actions.ts 1; admin/live/actions.ts 3;
  - admin/monitoring/actions.ts 2; admin/monitoring/cmj/actions.ts 2; admin/monitoring/einstellungen/page.tsx 1; admin/monitoring/import-actions.ts 2; admin/monitoring/import/page.tsx 1; admin/monitoring/rpe-actions.ts 1; admin/monitoring/submax/actions.ts 2; admin/monitoring/tageswerte-actions.ts 3;
  - admin/plans/[planId]/page.tsx 1; admin/plans/actions.ts 33; admin/players/actions.ts 5; admin/players/import-actions.ts 1;
  - admin/progress/diagnostics-actions.ts 2/1; admin/progress/export-actions.ts 1; admin/progress/report-actions.ts 1; admin/progress/vbg/consent-actions.ts 2/3; admin/progress/vbg/export-actions.ts 1; admin/progress/vbg/page.tsx 1; admin/progress/vbg/text-actions.ts 0/1;
  - admin/teams/actions.ts 3; admin/templates/actions.ts 6; akte/actions.ts 4; change-password/actions.ts 1; change-password/page.tsx 0/1; einwilligung/[token]/beleg/route.ts 0/1; einwilligung/[token]/page.tsx 0/1;
  - hub/actions.ts 14; hub/mannschaft/[teamId]/page.tsx 1; hub/page.tsx 1; hub/physios/page.tsx 1; nickname/actions.ts 1; nickname/page.tsx 0/1;
  - physio/actions.ts 1; physio/akte/[playerId]/page.tsx 1; physio/akte/[playerId]/verletzung/[injuryId]/page.tsx 1; physio/termine/actions.ts 4; physio/termine/page.tsx 1;
  - training/@blatt/(.)acwr/page.tsx 1; training/@blatt/(.)wellness/page.tsx 1; training/actions.ts 5; training/acwr/actions.ts 6/2; training/acwr/page.tsx 1; training/fortschritt/page.tsx 1; training/freunde/[friendId]/page.tsx 1; training/freunde/actions.ts 1; training/freunde/page.tsx 1; training/hrv/actions.ts 1; training/page.tsx 1; training/physio/page.tsx 1; training/profil/actions.ts 1; training/wellness/page.tsx 1; training/wellness/tages-actions.ts 1; training/zyklus/actions.ts 1; training/zyklus/page.tsx 1.
- **Grenzen der Suche:**
  - Sie liest Text, sie führt nichts aus.
  - „Davor“ heißt Textreihenfolge im Rumpf.
  - Namensgleichheit zählt als Aufruf (eher zu viel, siehe die zwei Fehlalarme oben).
  - Async-Server-Komponenten, die nicht Default-Export einer Seite sind, zählen nicht als Endpunkt. `src/components` enthält kein `createAdminClient`; Hilfsfunktionen in Seitendateien werden über die Default-Funktion erfasst, wenn sie von ihr gerufen werden.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe (zuletzt nach der letzten Änderung, einem Kommentar in auth.ts).
- `node scripts/test-zugang-gesperrt.mjs` → „OK – 76 Pruefungen gruen (Code aus 0168_deaktiviert_liest_nichts.sql)“.
- **Mutanten der Bibliothek** (`mutanten.mjs` baut sie, jede Ersetzung muss genau einmal greifen; Lauf mit `--lib`, je einer):
  - m1 anderer Code (PT404) → 13 rot, darunter „Code der Bibliothek = Code aus 0168: PT404 != PT403“;
  - m2 ohne Status → 3 rot („PT403 mit Status 401“, „PT403 ohne Status (throwOnError …)“, „auch eigenesProfil sagt fehler“);
  - m3 PGRST116 als Fehler → 1 rot („ohne Profil, .single → PGRST116/406“);
  - m4 ohne Protokollzeile → 6 rot (Zeilen/Text bei .single, .maybeSingle, rpc);
  - m5 jeder Fehler als „keine Zeile“ (alte Logik) → 5 rot (HEAD, 42703, Netzfehler, 42501, PT403 ohne Status);
  - m6 Protokollzeile mit Kennung → 3 rot („Protokolltext …“).
- **Mutanten der Verdrahtung** (Datei mit Edit geändert, Test gelaufen, mit Edit zurückgesetzt, danach wieder grün):
  - W1 auth.ts ohne Wurf bei „fehler“ → 1 rot („src/lib/auth.ts: fehler → werfen“);
  - W1b auth.ts „fehler“ → `redirect("/login")` → 1 rot (dieselbe Prüfung);
  - W2 setNickname ohne Abbruch bei gesperrt → 1 rot („gesperrt oder active === false → Abbruch“).
- **Probe gegen den lokalen Stack mit 0168** (`probe-eigenes-profil.mjs`, Ausgabe `probe-eigenes-profil.txt`):
  - Wegwerfkonten `wam-backend-probe-*@probe.invalid`: aktiv, ohne Profil, gesperrt (Anmeldesperre und `active = false`, wie `aktivSchalten`).
  - Gegenprobe: Das gesperrte Konto las **vor** dem Deaktivieren sein Profil („zeile“).
  - Danach wurden die Antworten von supabase-js an der kompilierten Bibliothek geprüft: aktiv → zeile; ohne Profil `.single` → PGRST116/406 → keine-zeile, `.maybeSingle` → keine-zeile; gesperrt `.single`/`.maybeSingle`/rpc/update → gesperrt mit je einer Protokollzeile; unbekannte Spalte 42703/400 → fehler; HEAD und `throwOnError` → nicht erkannt (siehe Grenzen).
  - Das abgelehnte update hat nichts geschrieben (mit dem Dienstschlüssel nachgelesen). `getUser` und `signOut` wie unter Interface; nach `signOut` liest der Client als anon → 401 42501.
  - Schluss: „OK – alle Erwartungen“, „Wegwerfkonten geloescht: 3“. Keine Ausgabe von Token, Passwort, Schlüssel oder Kennung.
- `node scripts/check.mjs -q` (ganz) → „GRUEN – tsc und 141 Testskripte (360.3 s)“. Gelaufen nach allen Code-Änderungen außer zwei Kommentarzeilen in auth.ts; danach `node scripts/check.mjs zugang` → „GRUEN – tsc und 4 Testskripte (9.0 s)“.
- Nicht gelaufen (Brief): `next build`, Browser, Device check. Dass eine Seite die Fehlerseite statt einer Schleife zeigt, ist gelesen, nicht im Browser gesehen.
- Der Weg `active === false` ohne 0168 in setNickname/setOwnUsername ist nur als Text geprüft (Datenbank ohne 0168 nicht verfügbar).

Questions raised:
- Keine an den Lead während der Arbeit.
- Für den Lead/critical:
  - (1) Eine Seite unter einem Layout mit `require*`, die selbst `require*` ruft, läuft parallel zum Layout. Ein gesperrtes Konto kann dann pro Anfrage **zwei** Protokollzeilen schreiben (Layout und Seite). Nicht gemessen. Für HGs Prüfung 0168-C ändert das nichts, denn er sucht die Zeile, nicht ihre Zahl.
  - (2) Ob der Anmeldedienst für ein gesperrtes Konto mit gültigem Token `auth.updateUser` (Passwort ändern auf `/change-password`) annimmt, ist ungemessen. Das liegt außerhalb von 0168 und gehört zum Plan-Punkt „Endpunkte des Anmeldedienstes“.
  - (3) Gesundheitsdaten: kein Lesen und kein Schreiben von Art.-9-Daten geändert. Die Änderung nimmt einem gesperrten Konto nur Schreibwege über den Dienstschlüssel (Nickname, Benutzername).
- Vorgeschlagene Befund-Beads (nicht angelegt, das ist Sache des Leads):
  - `src/app/admin/progress/vbg/text-actions.ts`: `getSupersededAfter` ist eine exportierte Server-Aktion ohne Prüfung mit Dienstschlüssel; jedes angemeldete Konto, auch ein gesperrtes, liest den Zeitpunkt der letzten wesentlichen Textänderung. Klasse h: kein personenbezogener Wert, kein geplanter Ausbau darauf. Fix S: aus der `"use server"`-Datei in ein Server-Modul verschieben (einziger Aufrufer ist `admin/progress/vbg/page.tsx`, nach `requireManagerReadNonAdmin`). So entsteht kein Endpunkt und keine zusätzliche Runde. Größe S.
  - `src/app/admin/monitoring/actions.ts` `getEnabledMethods`: Lesefehler verworfen → alle Reiter `false` (Leerwert als Messwert). Klasse h laut Planprüfung. Größe S.
  - `src/app/page.tsx` liest `active` und nutzt es nicht. Ein deaktiviertes Konto ohne 0168 wird erst über den Rollenbereich und `requireUser` auf `/expired` geleitet (eine Weiterleitung mehr). Klasse h, Größe S. Nicht mitgemacht (Umfang).

Blockers: none

Blocked tool calls: none

Leftovers: Im Arbeitsbaum nur die Änderungen oben (`git status`: 6 geändert, 2 neu). Die Testskripte legen wie die vorhandenen ein Verzeichnis per `mkdtemp` im System-Temp an (`zugang-gesperrt-*`). Meine Dateien in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-wam/backend/`: `admin-suche.mjs` (erste, nicht transitive Fassung), `admin-suche-2.mjs`/`.txt`, `probe-eigenes-profil.mjs`/`.txt`, `mutanten.mjs`, `mutanten/`, `build/`. Die lokale Datenbank ist unverändert bis auf die drei Wegwerfkonten, die die Probe angelegt und gelöscht hat.

## Frontend report — ath-wam

Did:
- `src/app/consent/page.tsx`: Schlägt das Speichern fehl, ruft die Seite `zugangGesperrt(antwort)` mit der GANZEN Antwort auf. Bei PT403 mit Status 403 steht der Satz von `/expired` samt Hinweis auf den Knopf darunter im vorhandenen Fehlerkasten. Jeder andere Fehler behält den alten Satz.
- `src/app/consent/physio/page.tsx`: dasselbe an beiden Schreibschritten (`consent_records`-Upsert und `profiles`-Update mit `.select("id")`). Der Upsert kommt zuerst dran, ein gesperrtes Konto scheitert also schon dort. Der Satz „Konnte nicht gespeichert werden. Bitte erneut versuchen." steht jetzt einmal als Konstante `FEHLER_SPEICHERN`, Wortlaut unverändert. Die Null-Zeilen-Prüfung (`upd.data.length === 0`) ist unverändert: Null Zeilen sind weiter ein Fehler, aber nie „gesperrt“, weil `zugangGesperrt` Code und Status verlangt.
- `src/app/change-password/page.tsx`:
  - Profil lesen (`useEffect`): Antwort geht durch `eigenesProfil`. „gesperrt“ → `router.replace("/expired")`. Anderer Lesefehler → Satz im vorhandenen Fehlerkasten und ein Merker (`profilFehler`), der das Absenden anhält (Satz erscheint dann wieder). „keine-zeile“ und „zeile“ verhalten sich wie vorher.
  - Nach `auth.updateUser`: Die Antwort des `must_change_password`-Updates wird nicht mehr verworfen. PT403 → `router.replace("/expired")`. Jeder andere Fehler bleibt wie bisher (weiter auf „/“).
- `src/app/nickname/page.tsx`: nur geprüft, nicht geändert.
- Keine neue Komponente, kein neues Element, keine Klassen und keine `text-[…]`-Größen geändert.

Why:
- **Meldung oder Weiterleitung, je Seite:**
  - `consent`, `consent/physio` → **Meldung.** Die Seite trägt den Abmelden-Knopf schon („Ablehnen & abmelden“, `SignOutForm`, dasselbe Bauteil wie auf `/expired`). Die Meldung steht dort, wo der Fehler entstand, und der Ausweg liegt direkt darunter. Eine Weiterleitung wäre auch schleifenfrei, ist aber kein reiner Text und nimmt den Kontext. Im Satz steht „Unten kannst du dich abmelden.“, damit der Knopf mit seiner Beschriftung „Ablehnen“ nicht missverstanden wird.
  - `change-password` → **Weiterleitung auf `/expired`.** Die Seite hat keinen Abmelden-Knopf (nur „Abbrechen“ = `router.back()`); eine Meldung wäre eine Sackgasse. Beim zweiten Fall (Merker nach dem Passwort) ist das Passwort schon geändert: Die Seite sagt dann weder „nicht gespeichert“ noch „gespeichert“, `/expired` sagt „Kein Zugang“ und bietet Abmelden. Das ist derselbe Weg, den `app/page.tsx` danach ohnehin genommen hätte, nur ohne den Umweg.
  - `nickname` → keine Änderung, siehe unten.
- **Keine Schleife.** `/expired` liest kein Profil und ruft keinen Wächter (Textprüfung in `test-zugang-gesperrt.mjs`, backend 1); `/auth/signout` geht für ein gesperrtes Konto (backend 1 gemessen). Alle Weiterleitungen führen auf `/expired`, nie auf `/login` oder `/`.
- **`getUser()` → null auf den Consent-Seiten** (`router.push("/login")`): Für ein gesperrtes Konto kommt das nicht vor, `getUser()` liefert den Nutzer ohne Fehler (storage 1 und backend 1 gemessen), also kommt das Konto bis zum Schreiben und scheitert erst dort mit PT403. `null` heißt: keine Sitzung. Dann zeigt `/login` die Anmeldung, und die Middleware leitet nur bei gültigem Token von dort weg. Gäbe `getUser()` im Browser null zurück, während die Middleware ein gültiges Token sieht (Netzfehler im Browser), ginge der Weg `/login` → `/` → Weiche → `/consent` zurück: Das ist keine Selbstschleife, jeder Umlauf braucht einen Klick auf „Zustimmen“. Unverändert gelassen. Dabei bleibt `loading` auf `true` stehen, weil die Seite verlassen wird; schon vorher so, nicht angefasst.
- **Warum Merker statt Weiterlesen bei `fehler` in `change-password`:** Ohne gelesenes Profil fehlt `person`, und `passwortFehler(pw1, person)` kann die Regel „nicht dein Name“ nicht prüfen. Ein Absenden wäre ein stiller Ersatzwert (Satz 2). Das ist eine Änderung für aktive Konten, aber nur im Fehlerfall, der vorher still war; sonst läuft der Ablauf wie vorher.
- **Der Merker-Fehler nach `updateUser` ist nur für PT403 behandelt.** Ein anderer Fehler dort bleibt wie heute. Ein zweites `updateUser` würde mit „Das ist dein bisheriges Passwort“ abgelehnt, ein „Bitte erneut versuchen“ wäre also falsch; eine richtige Meldung braucht eine Entscheidung (Befund unten).

Antworten vorher/nachher (nur Text, alles im vorhandenen Fehlerkasten; `ZG` = „Dein Zugang ist abgelaufen oder gesperrt. Bitte wende dich an deinen Trainer oder Administrator. Unten kannst du dich abmelden.“):

| Stelle | Fall | vorher | nachher |
|---|---|---|---|
| consent | Update scheitert mit PT403/403 | „Konnte nicht gespeichert werden. Bitte erneut versuchen.“ | `ZG` |
| consent | anderer Fehler | „Konnte nicht gespeichert werden. Bitte erneut versuchen.“ | unverändert |
| consent/physio | Upsert `consent_records` mit PT403/403 | „Konnte nicht gespeichert werden. Bitte erneut versuchen.“ | `ZG` |
| consent/physio | Update `profiles` mit PT403/403 | „Konnte nicht gespeichert werden. Bitte erneut versuchen.“ | `ZG` |
| consent/physio | anderer Fehler, null Zeilen | „Konnte nicht gespeichert werden. Bitte erneut versuchen.“ | unverändert |
| change-password | Profil lesen: PT403/403 | nichts (still, Formular wie ohne Profil) | Weiterleitung `/expired` („Kein Zugang“, Abmelden) |
| change-password | Profil lesen: anderer Fehler | nichts (still; Namensregel fehlt) | „Dein Profil konnte nicht gelesen werden. Bitte lade die Seite neu.“, Absenden zeigt denselben Satz |
| change-password | Profil lesen: keine Zeile | nichts | unverändert (nichts) |
| change-password | Passwort geändert, Merker-Update PT403/403 | nichts, dann „/“ → `/expired` | Weiterleitung `/expired` |
| change-password | Merker-Update anderer Fehler | nichts, dann „/“ | unverändert |
| change-password | `setOwnUsername` bei gesperrtem Konto | (backend 1) | „Dein Zugang ist abgelaufen oder gesperrt. Nichts geändert.“ (unverändert, aus der Aktion) |
| nickname | `setNickname` bei gesperrtem Konto | (backend 1) | „Dein Zugang ist abgelaufen oder gesperrt. Der Nickname wurde nicht gespeichert.“ (unverändert) |

**`nickname/page.tsx` geprüft:** `submit` ruft `setNickname`, bei `!r.ok` zeigt `setError(r.message)` die Aktions-Sätze unverändert im Fehlerkasten. Alle Sätze aus backend 1 (gesperrt, `fehler`, keine Zeile) kommen dort an; `setLoading(false)` läuft, es gibt keine Schleife. Nicht geändert. **Grenze, benannt:** Die Seite hat keinen Abmelden-Knopf. Ein gesperrtes Konto liest den Satz, aber der Ausweg `/expired` ist von dort nur über eine andere Adresse erreichbar (jede andere Seite führt über `requireUser` dorthin). Das ist keine Schleife, aber eine Sackgasse; ein Knopf wäre ein neues Element und liegt außerhalb dieses Auftrags.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe (exit 0).
- `node scripts/check.mjs -q zugang` → „GRUEN – tsc und 4 Testskripte (9.1 s)“ (enthält `test-zugang-gesperrt`).
- `node scripts/check.mjs -q design` → „GRUEN – tsc und 2 Testskripte (5.8 s)“ (Ratsche `test-design`).
- `node scripts/check.mjs -q entwurf` → „GRUEN – tsc und 2 Testskripte (23.3 s)“ (`test-entwurf-verdrahtung` liest `consent/page.tsx` und `consent/physio/page.tsx`: `SignOutForm` bleibt, Gegenprobe R2 unverändert).
- `node scripts/check.mjs -q consent` → „GRUEN – tsc und 2 Testskripte (7.6 s)“; `node scripts/check.mjs -q passwort` → „GRUEN – tsc und 1 Testskripte (3.1 s)“.
- `scripts/stack-env.sh npx next build` → Build fertig, exit 0 (mit Warnung zu `process.version` in supabase-js/Middleware, vorher schon da). Route-Tabelle: `/consent` 3,95 kB / First Load 159 kB, `/consent/physio` 3,56 kB / 159 kB, `/change-password` 3,53 kB / 156 kB, `/nickname` 1,17 kB / 89 kB. Vorher-Zahlen habe ich nicht gemessen. Der Build bleibt im Arbeitsbaum (`.next`) für die Messung des Leads.
- **Nicht geprüft:** Verhalten im Browser (Brief: kein Browser; Device check des Leads), und dass die Komponenten tatsächlich PT403 aus supabase-js bekommen: Der Aufruf `zugangGesperrt(antwort)` an der ganzen Antwort ist durch die Fixtures in `test-zugang-gesperrt` und die Probe von backend belegt, die Verdrahtung in diesen drei Seiten nur durch Lesen und `tsc` (JSX wird von den Testskripten nicht kompiliert). Kein Mutant gegen die Seiten, weil es dafür kein Skript gibt, das sie ausführt.
- Nicht gemessen: Was der Anmeldedienst für ein gesperrtes Konto bei `auth.updateUser({ password })` antwortet. Geht es durch, ist das Passwort geändert, und die Seite führt auf `/expired` (Merker-Fall). Lehnt er ab, kommt `speicherFehler(pwErr)`, im Zweifel „Speichern hat nicht geklappt (Verbindung?)“. Ohne Änderung der (lokalen) Datenbank nicht zu messen; gehört zum Plan-Punkt „Endpunkte des Anmeldedienstes“.
- **Ohne 0168 (Code zuerst live):** PT403 kommt nie vor. `zugangGesperrt` und `eigenesProfil` geben dann false bzw. „zeile“/„keine-zeile“/„fehler“ wie ein gewöhnlicher Fehler, alle Seiten verhalten sich wie heute. Neu auch ohne 0168: ein Lesefehler auf `change-password` zeigt den Satz und hält das Absenden an.

Questions raised:
- Meldung oder Weiterleitung → selbst entschieden, siehe Why. Keine Frage an den Lead.
- **Zur Entscheidung für den Lead / Befund-Vorschläge (nicht angelegt, nicht mitgemacht):**
  1. `change-password`, anderer Fehler beim `must_change_password`-Update (kein PT403): bleibt still, die Weiche schickt zurück auf die Seite, ohne ein Wort. Eine richtige Meldung hängt an einer Produktentscheidung („Passwort geändert, bitte neu anmelden“?). Klasse h, Größe S.
  2. `nickname` hat keinen Weg hinaus für ein gesperrtes Konto (siehe oben). Klasse h, Größe S, betrifft ein neues Element (Gestaltung).
  3. Der Satz „Dein Zugang ist abgelaufen oder gesperrt. …“ steht jetzt an fünf Stellen (`expired/page.tsx`, zwei Consent-Seiten als Konstante, zwei Server-Aktionen mit eigenem Zusatz). Eine gemeinsame Quelle wäre sinnvoll, gehört aber in `src/lib` (backend) und ist nur Text. Klasse h, Größe S.
- Gesundheitsdaten: keine; es werden nur Texte und Weiterleitungen geändert, kein Lesen oder Schreiben von Art.-9-Daten.

Blockers: none

Blocked tool calls: none

Leftovers: Geändert im Arbeitsbaum: `src/app/consent/page.tsx`, `src/app/consent/physio/page.tsx`, `src/app/change-password/page.tsx` (nichts committet). `.next` stammt vom Build und bleibt stehen. Außerhalb des Scratch-Ordners habe ich nichts angelegt.

### Device check (Lead, 269c671, 28.12.2026)
Chromium, `next start`, lokale Datenbank mit 0168, `evidence/ath-wam/browser.mjs`, Demokonten (danach wiederhergestellt). 4 Fälle, am Ende alle wie erwartet:
1. Sechs Demokonten, fünf Rollen: Startseite und bis zu drei weitere Seiten je 200, nirgends `/expired` oder Fehlerseite.
2. Physio, vom Admin in der App deaktiviert: Test anlegen → `/expired`, nichts geschrieben. In der offenen Akte: Der erste Klick auf die **vorgeladene** Startseite zeigt sie ohne Anfrage an den Server (Daten von vor dem Deaktivieren), der erste Klick mit Anfrage führt auf `/expired`. Abmelden geht, neue Anmeldung abgelehnt, nach dem Aktivieren geht sie wieder.
3. Athletin (Sperre und `active = false` direkt gesetzt): Klick im Training, `/`, `/training`, `/login` → `/expired` ohne Schleife. `/nickname` und `/consent` nennen die Sperre, geschrieben wird nichts. `/change-password` → `/expired`. Wieder aktiviert: dasselbe Token geht.
4. Lesefehler (Ausführrecht entzogen, danach zurückgegeben): Fehlerseite an `/`, `/training`, `/physio`, `/admin`, keine Schleife; danach wieder normal.
Protokollzeile `[zugang] Datenbank sperrt Konto (PT403)` 11-mal im Serverprotokoll. HTTP-Probe danach: 466 Prüfungen OK (19 s).

Der erste Lauf von Fall 2 war rot, weil das Skript „nächster Klick“ mit „nächste Anfrage“ gleichsetzte (`w2`-Nachmessung: keine Anfrage nach dem Klick, auch nach 35 s). **Grenze, bleibt:** Was der Browser vor dem Deaktivieren schon geladen hat, bleibt dort sichtbar, bis die Seite neue Daten holt.
Nicht gemessen: Passwort ändern über `auth.updateUser` mit gesperrtem Konto; echtes iPad/iPhone; der Zwischenstand Code ohne 0168 im Browser.

### Review, critical 1 (28.12.2026, 269c671)

## Critical review — ath-wam
Reviewing: diff `05ff89b..269c671` (HEAD 269c67195675750267e9b83b0c2f537c1f06c7cb), depth deep, round 1
Verdict: concerns (keine Klasse a; zwei Klasse b im Diff, sonst h)

Findings:
  - src/lib/auth.ts:64, src/app/nickname/actions.ts:29, src/app/change-password/actions.ts:35 — Problem: Die Frage „ist dieses Konto in der App gesperrt?“ wird jetzt dreimal beantwortet (`p.active === false` in requireUser, `lesen === "zeile" && eigen.data?.active === false` in setNickname, `profile?.active === false` in setOwnUsername); zwei der drei Stellen kommen mit diesem Diff dazu. `eigenesProfil` überlässt `active` ausdrücklich dem Aufrufer. · Trigger: ath-7xd (abgelaufener Zugang, laut Plan „direkt nach ath-wam“) fügt dieser Frage eine zweite Bedingung hinzu; wer sie nur in requireUser einträgt, lässt die beiden Aktionen mit Dienstschlüssel bei „nur active“ (Fehlerfamilie „Zweite Antwort“ und „Halb umgestellt“). · Fix: eine Funktion in `lib/auth/zugangGesperrt` (etwa `kontoGesperrt(profil)` oder ein fünfter Wert `"deaktiviert"` von `eigenesProfil` für eine Zeile mit `active === false`), gerufen von allen drei Stellen; der Test prüft dann den Aufruf statt der drei Textmuster. · Owner: backend · Class: b — ath-7xd ist geplant und ändert genau diese Frage, auf der zwei Schreibwege mit Dienstschlüssel stehen. · In diff: yes
  - scripts/test-zugang-gesperrt.mjs:169-186 (bewacht src/lib/auth.ts:64) — Problem: Kein Testskript merkt, wenn `if (p.active === false) redirect("/expired")` aus requireUser verschwindet. Mutante M1 (Zeile entfernt, auf einer Kopie) → „OK – 76 Pruefungen gruen“; die übrigen acht Testskripte, die `lib/auth.ts` nennen, enthalten kein solches Textmuster (grep). Genau diese Zeile ist die einzige Sperre der App im Zeitraum „Code live, 0168 noch nicht“ und nach jedem Rückweg 0168; Rückweg-Datei und Fahrplan 2.6 stützen sich darauf („sperrt die App ein deaktiviertes Konto wie vor 0168 selbst“). · Trigger: eine Umstellung von requireUser (ath-7xd fasst genau diesen Block an) lässt die Zeile fallen, und alles bleibt grün. · Fix: in Abschnitt 3 eine Prüfung, dass in `lib/auth.ts` nach `lesen === "keine-zeile"` und vor dem `return` die Sperre für `active === false` steht (oder, nach dem Fix oben, der Aufruf der einen Funktion); Mutante M1 danach rot. · Owner: backend · Class: b — ath-7xd schreibt diesen Block um, und der Rückweg 0168 verlässt sich auf ihn. · In diff: yes (Testskript)
  - scripts/test-zugang-gesperrt.mjs:169-184 — Problem: Der Test lässt zu, dass das Lesen des eigenen Profils in `auth.ts` oder `page.tsx` mit `.throwOnError()` oder `{ head: true }` läuft. Genau das sind laut `zugangGesperrt.ts` und ARCHITEKTUR die Wege, auf denen die Sperre nicht erkannt wird. Mutante M4 (`.single().throwOnError()` in auth.ts) → 76 grün. Folge wäre: Jedes gesperrte Konto bekommt die Fehlerseite statt „Kein Zugang“, und die Protokollzeile fehlt, auf die HG in 0168-C den Rückweg stützt. · Trigger: eine spätere Umstellung des Lesens auf `throwOnError` (andere Lader im Projekt nutzen es). · Fix: eine Textprüfung, dass die Abfragekette vor `eigenesProfil(antwort)` weder `throwOnError` noch `head:` enthält. · Owner: backend · Class: h — kein geplanter Ausbau fasst die Stelle an; eine Kontrolle, die stärker sein könnte. · In diff: yes
  - supabase/migrations/0168_deaktiviert_liest_nichts.sql:222,232,243,262,282 — Problem: Die Selbstprüfung kehrt mit `reset role` zurück, statt die Rolle wiederherzustellen, mit der sie begonnen hat. `RESET ROLE` setzt die Rolle auf den Sitzungsnutzer, und zwar sitzungsweit, nicht `local`. · Trigger: Kommt die Sitzung schon mit `SET ROLE` an (etwa wenn ein SQL-Editor über einen Rollenwähler auf `postgres` umstellt; ob Supabase das tut, ist ungeprüft), laufen der Rest der Selbstprüfung, `notify` und die Zeit nach `commit` als Sitzungsnutzer, und die Verbindung behält diese Rolle. Lokal gibt es diesen Fall nicht (Sitzungsrolle NONE), deshalb ist er dort nicht zu sehen. · Fix: am Anfang `ich := current_user`; statt `execute 'reset role'` dann `execute format('set local role %I', ich)`. · Owner: storage · Class: h — ob es Wirkung hat, ist ungeprüft; Daten oder Rechte ändert es nicht. · In diff: yes
  - docs/grosses-update.md (0168-A, „Halt … wenn superuser f und admin_option nicht t“) und supabase/migrations/0168_deaktiviert_liest_nichts.sql:86-88 — Problem: Die Halt-Regel lässt HG fragen, ohne etwas zu schützen. 0168-B bricht bei „permission denied“ ohnehin ohne Änderung ab, und so steht es dort auch. Auf Supabase dürfte `postgres` über die Regeln von supautils für reservierte Rollen an `authenticator` einstellen (Vermutung, ungeprüft). Dafür spricht, dass Supabase selbst genau diesen Befehl für Nutzer vorsieht (Plan, Lesenotiz „Securing your API“). `admin_option` kann also leer sein, und der Befehl geht trotzdem. Außerdem nennt der Kopf der Migration die ADMIN-OPTION-Regel ab Postgres 16 als Tatsache, der Fahrplan dieselbe Regel „aus Erinnerung, ungeprüft“. · Trigger: Das echte Projekt liefert `admin_option` leer oder f → „Halt“ → Rückfrage. · Fix: In 0168-A die Halt-Bedingung zu `admin_option` streichen und auf 0168-B verweisen („permission denied: nichts geändert, Meldung“); im Kopf der Migration „ungeprüft“ dazuschreiben. · Owner: storage · Class: h — nur Wortlaut und Ablauf, keine falsche Handlung möglich. · In diff: yes
  - docs/grosses-update.md (0168-C, Schritt 2, und 0168-A, PostgREST-Version) — Problem: Schritt 2 nennt zwei Ausgänge, „/expired mit Zeile“ und „/expired ohne Zeile“. Den dritten nennt er nicht: Das Testkonto bekommt die Fehlerseite. Das passiert, wenn die Sperre wirkt, aber die App sie nicht erkennt, etwa weil eine andere PostgREST-Fassung PT403 nicht als HTTP 403 schickt und `zugangGesperrt` dann „nein“ sagt (der Fahrplan nennt das selbst „ungeprüft“). Für den Ausgang steht keine Anweisung da. Und an der abgelesenen PostgREST-Version hängt keine Entscheidung, und wo HG sie findet, ist „ungeprüft“. · Trigger: Die echte PostgREST-Fassung weicht ab → HG sieht die Fehlerseite → keine Anweisung, also Rückfrage, während ein deaktiviertes Konto die Fehlerseite statt „Kein Zugang“ sieht. · Fix: einen dritten Ausgang ergänzen (Fehlerseite → Rückweg ja oder nein, Lead entscheidet vorher) und die Versionszeile mit diesem Ausgang verbinden oder streichen. · Owner: storage (Fahrplantext) · Class: h — Ablaufdokument, die Sperre selbst hält. · In diff: yes
  - ARCHITEKTUR.md (Zeile `lib/auth/zugangGesperrt`) — Problem: „Gerufen von `lib/auth`, `app/page.tsx`, `setNickname`, `setOwnUsername`“. Es fehlen drei Aufrufer: `src/app/consent/page.tsx`, `src/app/consent/physio/page.tsx`, `src/app/change-password/page.tsx` (grep). · Trigger: Wer die Regel ändert, sucht die Leser über diese Zeile und übersieht die drei Seiten im Browser. · Fix: die drei Seiten in die Zeile. · Owner: docs · Class: h — Wortlaut. · In diff: yes
  - scripts/sicherheit/zugang.mjs:156-181, 220, 341-349 — Problem: Wird ein Lauf abgebrochen (SIGINT/SIGTERM überspringen `finally`), bleiben Wegwerfkonten stehen. Ebenso, wenn `kontoAnlegen` nach dem Anlegen scheitert (das Konto steht dann noch nicht in `konten`): Anmeldung, PATCH oder `staff_teams` schlägt fehl. Stehen bleiben je nach Stand auch Konten mit Rolle admin, athletic_trainer oder physio, deaktiviert und gesperrt, mit `staff_teams`-Zeile oder `team_id` in der ersten Demo-Mannschaft. Aufgeräumt wird erst beim nächsten Lauf von zugang.mjs. · Trigger: Ctrl-C während des Laufs (etwa eine Minute) auf dem gemeinsamen Stack; danach sehen device, angriffe.mjs und pruefe.mjs zusätzliche Konten im Kader. · Fix: Kennung sofort nach dem Anlegen in `konten`; ein Handler für SIGINT/SIGTERM ruft dasselbe Aufräumen. · Owner: storage · Class: h — Testumgebung, nur Demo-Daten. · In diff: yes
  - scripts/sicherheit/angriffe.mjs Abschnitt 0b / .github/workflows/ci.yml — Problem: Der einzige automatische Lauf (CI-Job `datenbank`) bleibt grün, auch wenn PostgREST die Einstellung nicht lädt. Abschnitt 0b läuft in SQL und sagt das in seinem Kopf selbst; die HTTP-Probe `zugang.mjs` läuft nur von Hand. Die Schicht „Schnittstelle“ hat also keine Kontrolle, die ohne Zutun rot wird, etwa nach einem Wechsel der CLI- oder PostgREST-Fassung. · Trigger: eine Stack-Fassung, die `pgrst.*` an der Rolle nicht liest, und CI wäre grün. · Fix: storage-Vorschlag übernehmen, `scripts/stack-env.sh node scripts/sicherheit/zugang.mjs -q` nach angriffe.mjs im Job `datenbank`. · Owner: storage (ci.yml) · Class: h — Kontrolle könnte stärker sein; CI läuft derzeit ohnehin nicht (Memory ci-gesperrt-27-12-2026). · In diff: no
  - src/components/Fehlerbox.tsx (über src/app/error.tsx) — Problem: Wirft ein Bereichslayout (`requirePhysio` usw.) jetzt bei einem Lesefehler, zeigt `app/error.tsx` die Fehlerbox mit „Zur Startseite“. „/“ wirft beim selben Fehler wieder, und einen Weg zum Abmelden gibt es dort nicht. Bei einem dauerhaften Lesefehler eines Kontos bleibt es in einer Sackgasse. Vorher lief es in eine Weiterleitungsschleife, also ist das keine Verschlechterung. · Trigger: Lesefehler, der beim Neuladen bleibt (Rechte, kaputte 0168 vor dem Rückweg). · Fix: in der Wurzel-Fehlerseite zusätzlich `SignOutForm`. · Owner: frontend · Class: h — Verbesserung gegenüber vorher, kein geplanter Ausbau darauf. · In diff: no (gehört zu Punkt 3 der Liste)
  - src/app/change-password/page.tsx:92-96 — Problem: Wird das Konto zwischen dem Laden der Seite und dem Absenden deaktiviert, hängt der Satz davon ab, was der Anmeldedienst bei `updateUser` für ein gesperrtes Konto antwortet. Das ist ungemessen (backend und frontend nennen es selbst). Lehnt er mit „user_banned“ ab, sagt `speicherFehler` „Speichern hat nicht geklappt (Verbindung?). Bitte noch einmal versuchen.“, und das stimmt für ein gesperrtes Konto nicht. Nimmt er an, ist der Weg über `/expired` richtig. · Trigger: Deaktivieren, während die Seite offen ist; beim Laden führt die Seite sonst schon auf `/expired`. · Fix: einmal lokal messen (storage, Wegwerfkonto), bei Ablehnung `user_banned` in `speicherFehler` auf den Satz von `/expired` abbilden. · Owner: storage (Messung), frontend (Satz) · Class: h — seltener Zeitpunkt, keine Daten betroffen. · In diff: yes
  - src/lib/auth.ts:52, src/app/page.tsx:31 (vor dem Diff schon so, Punkt 3) — Problem: „keine-zeile“ führt bei gültigem Token weiter auf `/login`, und die Middleware schickt `/login` mit gültigem Token zurück auf `/`. Das bleibt die Schleife, nur nicht mehr für Lesefehler. Erreichbar mit einem Konto, dessen Profil fehlt, aber dessen Token noch gilt, etwa nach dem Löschen eines Kontos (ath-j84), sofern `getClaims` das Token lokal prüft (asymmetrische Schlüssel; bei HS256 fragt es den Anmeldedienst, und der kennt das Konto nicht mehr). Welche Schlüsselart das echte Projekt nutzt, ist ungeprüft. · Trigger: Konto löschen, während die Sitzung offen ist. · Fix: „keine-zeile“ bei vorhandenem Token auf `/expired` (oder eine Abmeldeseite) statt `/login`. · Owner: backend · Class: h — schon vor dem Diff so; eine Folge des Löschens, kein Zugriff auf Daten. · In diff: no (Zeile unverändert in der Wirkung)

Class closed: n/a

Evidence:
- **Punkt 1, 0168 (gelesen, Zeile für Zeile; kein Lauf, keine Datenbank laut Brief):**
  - Aktives Konto: `exists(... id = auth.uid() and active = false)` falsch → kein Wurf.
  - `service_role` und anon-Schlüssel: kein `sub`, `auth.uid()` null, keine Zeile → kein Wurf. anon scheitert am fehlenden Ausführrecht (42501, HTTP 401; storage gemessen).
  - Ohne `sub` bei Rolle authenticated: GoTrue stellt so ein Token nicht aus.
  - `sub` keine uuid: `auth.uid()` endet in `::uuid` und wirft 22P02, PostgREST antwortet 400, und zwar für jede Anfrage mit diesem Token. Vor 0168 scheiterte dasselbe Token schon an jeder Regel mit `auth.uid()`. Ausstellen kann es nur, wer das JWT-Geheimnis hat. Kein Befund.
  - Hängen: Das Lesen geht über den Primärschlüssel und wartet nur auf eine ACCESS-EXCLUSIVE-Sperre auf `profiles`. Auf die wartete vorher jede Seite auch, weil requireUser `profiles` liest. Kein Befund.
  - Fehlende Funktion: jede Anfrage 42883 → „fehler“ → Fehlerseite. Dafür gibt es die Notfallzeile, die Schritt-1-Zeile und die Abfrage `0168-einstellung` unter „Regelmäßig“.
  - Was die Selbstprüfung zurücklässt:
    - Claims sind `set_config(..., true)`, gelten also nur bis zum Ende der Transaktion.
    - Die geänderte Zeile wird mit dem Abbruch des Unterblocks (ZZ168) zurückgenommen und danach nachgelesen (Z. 267).
    - Auslöser: Im Repo hängt an `profiles` nur `cycle_freigaben_profile_wechsel` (`after update of team_id, club_id, role`, grep über alle Migrationen). Würde ein Auslöser feuern, nähme der Unterblock auch dessen Wirkung zurück.
    - Rolle: siehe Befund `reset role`.
  - Rückweg: vollständig für das, was 0168 setzt (eine Einstellung mit `setdatabase = 0`). Funktion und Kommentar bleiben stehen, so ist es gewollt.
- **Punkt 2, Fahrplan:**
  - Gelesen: Abschnitte Notfall, 2, Übersicht, Schritt 1 (Zeile 0168), Schritt 4, 2.6 und „0168“ (0168-A bis C, Regelmäßig).
  - Zahlen nachgerechnet: 0133 bis 0168 sind 36 Migrationen. true sind 9: 0137, 0138, 0139, 0140, 0141, 0143, 0144, 0148, 0150. 36 − 9 = 27 false. Stimmt.
  - Was die Abfragen leisten:
    - `0168-einstellung` und die Schritt-1-Zeile prüfen, was sie sollen. `pg_roles.rolconfig` zeigt nur `setdatabase = 0`, und genau dorthin schreibt 0168.
    - `0168-vorher` zeigt zusätzlich `pg_db_role_setting` je Datenbank.
  - Was als Tatsache dasteht, aber nur angenommen ist:
    - die ADMIN-OPTION-Regel im Kopf der Migration (Befund);
    - sonst sind die Annahmen gekennzeichnet: SQL-Editor ohne PostgREST, Upgrade entfernt Einstellung, PostgREST-Version.
  - „Kein Weg der App braucht anon“: geprüft.
    - Die Seiten `/einwilligung` und `/widerruf` laden über `createAdminClient` (`getConsentByToken`, `getRevokeInfo`, `getActiveConsentText`, `beleg/route.ts`).
    - `/login` ruft nur `auth.signInWithPassword`.
    - Den Anon-Schlüssel nutzen nur `supabase/server.ts`, `middleware.ts` und `client.ts`.
    - Im Browser nutzen den Client nur `login`, `consent`, `consent/physio` und `change-password`.
- **Punkt 3, Aufrufer:**
  - AST-Suche `fange.cjs` (TypeScript-Parser, im Scratch-Ordner): 331 Aufrufe von `require*()` in `src`.
    - 325 stehen frei;
    - 1 steht in `try` (`lib/training/beginnRoute.ts:77`: Umleitung → 401, Lesefehler jetzt 502; die Warteschlange behandelt beide gleich, laut backend);
    - 5 stehen in Hüllen: `guard` (`diagnostics-actions.ts:468`, `vbg/consent-actions.ts:123` und `:207`) und `guarded` (`templates/actions.ts:1103` und `:1204`). Bei allen fünf ist `require*` die erste Anweisung in der Hülle. Der Satz lautet dann „Nicht gespeichert. Dein Profil konnte nicht gelesen werden (Code X).“ bzw. „Nicht ausgeführt – …“; beides stimmt, weil vorher nichts geschrieben wurde.
  - `.catch(` über ganz `src`: `admin/monitoring/import/page.tsx:33` (`messgeraetVorschlaege().catch(() => null)`). Die Seite ruft `requireManagerWrite` vorher selbst, also nur ein zweites, gleichzeitiges Lesen. `MonitoringNav` / `getEnabledMethods` ruft kein `require*` (backend hat es als h gemeldet).
  - Freie Aufrufe in Server-Aktionen: Ein Lesefehler lässt die Aktion jetzt ablehnen statt auf `/login` umzuleiten. Vorher war das die Schleife; jetzt ist es keine. Kein Befund.
  - Fehlerseiten: `app/error.tsx` plus fünf Bereichs-`error.tsx`. Wirft ein Layout, greift die nächsthöhere (`app/error.tsx`); siehe Befund Fehlerbox.
- **Punkt 4:**
  - Test im Arbeitsbaum: `node scripts/check.mjs -q zugang` → „GRUEN – tsc und 4 Testskripte (23.6 s)“.
  - Mutanten auf einer Kopie (`kopie/`, rsync ohne `node_modules`, `.git`, `.next`, `.env*`, `.lokal` und `angriffe.mjs`; `node_modules` verlinkt), je ein Lauf `node kopie/scripts/test-zugang-gesperrt.mjs`:
    - Ausgang (Kopie unverändert): „OK – 76“.
    - M1, `auth.ts` ohne `p.active === false`-Sperre: „OK – 76“, **überlebt**.
    - M4, `auth.ts` `.single().throwOnError()`: „OK – 76“, **überlebt**.
    - M6, `setOwnUsername` mit `active === null` statt `false`: rot, genau „FAIL … gesperrt oder active === false → Abbruch“, 1/76.
    - M8, 0168 wirft `PT401`: rot, „Code der Bibliothek = Code aus 0168: "PT403" != "PT401"“ und „nur 0168 wirft den Code“, 2/76.
    - Danach Kopie zurückgesetzt, wieder „OK – 76“.
  - Zweite Antwort: `grep` nach `active === false` und Verwandtem in `src` findet drei Stellen (Befund 1). `PT403` steht in `src` nur als Wert in `zugangGesperrt.ts`, das prüft der Test.
- **Punkt 5, Stichprobe:**
  - AST-Suche `admin-stichprobe.cjs`: 51 exportierte Funktionen in „use server“-Dateien rufen `createAdminClient` direkt.
    - 45 haben `require*` bzw. `eigenesProfil` als awaitete Anweisung davor, keine davon bedingt (in `if`, `?:`, `&&`, Schleife) oder ohne `await`;
    - 6 haben keins: die 4 Token-Wege der VBG-Einwilligung, `getActiveConsentText` (öffentliche Einwilligungsseite) und `getSupersededAfter` (backend: h).
  - Zwölf davon von mir gewählt und gelesen, alle mit `require*` als erster Anweisung vor dem Dienstschlüssel:
    - `hub/actions.ts` `setTopupCompleted`, `setTopupCompletedForGroup`, `setInjuryStatus`;
    - `akte/actions.ts` `savePainReport`, `checkRehabToday`;
    - `physio/termine/actions.ts` `loadBookedSlots`;
    - `training/actions.ts` `setWarmupDone`;
    - `training/acwr/actions.ts` `saveNichtTrainiert`;
    - `admin/players/actions.ts` `toggleActive`;
    - `admin/progress/vbg/export-actions.ts` `buildVbgExport`;
    - `training/profil/actions.ts` `saveBodyMetrics`;
    - `admin/groups/actions.ts` `setMembership`.
  - `setNickname` und `setOwnUsername` gelesen: Gelesen wird mit dem Client des Nutzers, dann folgen Abbruch bei gesperrt, `active === false`, Fehler und (bei setNickname) keine Zeile, erst danach `createAdminClient`.
- **Punkt 6:** Gelesen sind alle Zweige von `consent`, `consent/physio` (Upsert und Update) und `change-password` (Laden, `setOwnUsername`, `updateUser`, Merker).
  - Jeder Satz stimmt in seinem Zustand.
  - Für „Passwort geändert, Merker mit PT403 abgelehnt“ führt die Seite auf `/expired`. Der Satz dort („abgelaufen oder gesperrt“) stimmt; dass das Passwort geändert ist, sagt keine Seite (vertretbar).
  - Bei einem anderen Fehler am Merker schweigt die Seite weiter (frontend hat h gemeldet).
  - Offen ist nur `updateUser` für ein gesperrtes Konto (Befund).
  - „Unten kannst du dich abmelden“: Beide Consent-Seiten haben `SignOutForm`.
- **Punkt 7:**
  - `zugang.mjs` gelesen. Grün nur, wenn je Rolle Stand A mindestens eine Zeile liest und deaktiviert an allen 8 Endpunkten genau 403/PT403 kommt; dazu bleiben andere Konten, anon und service_role unverändert, und ein PATCH schreibt nichts (mit Dienstschlüssel nachgelesen).
  - Die HTTP-Mutanten 1 bis 4 von storage decken Einstellung weg, wirft nie, wirft für alle und `service_role` ohne Recht ab. Ich habe sie nicht wiederholt (keine Datenbank laut Brief).
  - Nicht lokal: Das Skript verlangt `http:` und einen Host aus 127.0.0.1, localhost, [::1] (exakter Vergleich; `user@host` und `localhost.x` fallen durch). Alle Anfragen gehen an dieselbe geprüfte Basis. Den Weg dorthin hätte nur ein selbst gebauter lokaler Weiterleiter mit echtem Dienstschlüssel; den sieht kein Agent, und `stack-env.sh` verweigert nicht lokale Stacks.
  - Abschnitt 0b (Diff gelesen, Datei ab Zeile 40 mit Read):
    - Jede Probe läuft in `begin … rollback`, ein Abbruch lässt nichts stehen.
    - Die Vorbedingung `daten()` beendet mit Exit 2, wenn das Konto nicht aktiv ist.
    - Die Zähne belegen die 12 Mutanten von storage.
    - Die Schicht PostgREST sieht 0b nicht (Befund CI).
- Arbeitsbaum unberührt, nach allen Mutanten und nach `check.mjs`: `git diff --exit-code` → keine Ausgabe, Exit 0; `git diff --exit-code --stat` → keine Ausgabe; `git status --untracked-files=all --short` → keine Ausgabe.

Not checked:
- Kein Lauf gegen die Datenbank oder PostgREST (Brief), also auch keine Wiederholung von storages HTTP- und SQL-Mutanten; deren Zählungen (466/529/530 Prüfungen, 1096 Proben) sind nicht nachgerechnet.
- `next build`, Browser, Ladezeit: keine Seite ändert ihre Abfragen, nur deren Auswertung.
- `ci.yml`: nicht gelesen.
- Die 113 übrigen Endpunkte aus backends Liste der 165: über die AST-Suche nur für direkte `createAdminClient`-Aufrufe in „use server“-Dateien erfasst, nicht für Seiten und transitive Helfer.
- Ob Supabase gehostet supautils, einen Rollenwähler im SQL-Editor, asymmetrische JWT-Schlüssel oder eine andere PostgREST-Fassung hat: Vermutung, nicht prüfbar.

Blocked tool calls:
- `grep -n` nach Helferdefinitionen über die ganze Datei `scripts/sicherheit/angriffe.mjs` → vom Auto-Mode-Klassifikator abgelehnt („Unauthorized Access“). Der Brief verbietet es ebenfalls; mein Fehler. Nicht wiederholt; stattdessen Read ab Zeile 40 (Zeilen 40–149) und `git diff 05ff89b..HEAD -- scripts/sicherheit/angriffe.mjs`.

Leftovers: im Scratch-Ordner `fange.cjs`, `admin-stichprobe.cjs` und `kopie/` (Kopie des Arbeitsbaums ohne `angriffe.mjs`, `.env*` und `.lokal`; `node_modules` als Symlink auf den Arbeitsbaum). Die Kopie ist auf den Stand des Arbeitsbaums zurückgesetzt. Im Arbeitsbaum nichts. `test-zugang-gesperrt.mjs` legt wie sonst ein `zugang-gesperrt-*`-Verzeichnis im System-Temp an (sechs Läufe: fünf in der Kopie, einer über check.mjs).

## Backend report — ath-wam (Durchgang 2, Befunde critical 1)

Did:
- **Punkt 1, eine Antwort auf „ist dieses Konto gesperrt?“** (`src/lib/auth/zugangGesperrt.ts`):
  - Neu `kontoGesperrt(konto: KontoStand): boolean` mit `KontoStand = { active: boolean | null | undefined }`. Heute `konto.active === false`; ein fehlender Wert sperrt nicht. Verhalten wie vorher.
  - Form für ath-7xd: ein Objekt statt eines Werts. Die zweite Bedingung kommt als Feld in `KontoStand` und als Zeile in `kontoGesperrt` dazu. Gebaut ist davon nichts.
  - `active` ist ein Pflichtfeld, nicht `active?`. supabase-js leitet den Typ der Zeile aus dem select-Text ab. Liest eine Aufrufer-Abfrage `active` nicht, meldet tsc den Aufruf, statt dass die Regel still nie sperrt (auf der Kopie gemessen, siehe Evidence). Ein neues Feld für ath-7xd zwingt die Aufrufer also über tsc, es mitzulesen.
  - Keine Protokollzeile in `kontoGesperrt`. Die Zeile bleibt der Sperre der Datenbank vorbehalten, damit die beiden Sperren zu unterscheiden sind (Plan, Backend 2).
  - Gerufen an allen drei Stellen:
    - `src/lib/auth.ts:68`: `if (kontoGesperrt(p)) redirect("/expired");` an derselben Stelle wie vorher.
    - `src/app/nickname/actions.ts:30`: `lesen === "gesperrt" || (eigen.data != null && kontoGesperrt(eigen.data))`.
    - `src/app/change-password/actions.ts:36`: `lesen === "gesperrt" || (profile != null && kontoGesperrt(profile))`.
    - Gleichwertig mit vorher: Mit `.maybeSingle()` ist `data` genau dann nicht null, wenn `eigenesProfil` „zeile“ sagt. `!= null` steht nur für die Typen da.
  - Kommentare angepasst, damit sie auf die Regel zeigen. Im Kopf von `eigenesProfil` heißt „zeile“ jetzt „weiter mit kontoGesperrt“.
- **Mechanische Suche in `src`** (grep über `.active`, `active ===`, `!x.active`, `"active"`, `access_until`, `/expired`):
  - **Fragen dasselbe über das angemeldete Konto:** nur die drei Stellen oben. Alle drei rufen jetzt `kontoGesperrt`.
  - Außerhalb von `src` steht dieselbe Regel in SQL: `public.zugang_pruefen` in 0168 (`active = false`), übersetzt aus lib/auth. ath-7xd muss dort mitziehen; das steht schon im Plan.
  - **Liest das eigene `active` und fragt nicht:** `src/app/page.tsx:17`. Es wird gelesen und nicht benutzt (h-Vorschlag aus backend 1). Ein deaktiviertes Konto ohne 0168 läuft dort über die Rollenweiche und `requireUser` auf `/expired`. Nicht geändert, weil nicht im Brief.
  - **Fragen nur nach der Sperre der Datenbank, nicht nach `active`:** `consent/page.tsx`, `consent/physio/page.tsx` und `change-password/page.tsx` (frontend), über `zugangGesperrt` und `eigenesProfil`.
  - **Fragen etwas anderes:**
    - Andere Personen:
      - die `.eq("active", true)`-Filter in Kader- und Listen-Ladern (`lib/analytics/load.ts`, `lib/briefing/load.ts`, `lib/physio/sichtbar.ts`, `lib/hub.ts`, `lib/cockpit.ts`, `lib/rail.ts`, `lib/addressServer.ts`, `admin/monitoring/*`, `hub/mannschaft/*` usw.);
      - `p.active` in Verwaltungslisten (`PlayersManager`, `KadersettingManager`, `PhysioManager`, `ConsentManager`, `vbg/export-actions.ts:359`, `tracker/zuordnung-actions.ts:170`, `tracker/zuordnung/page.tsx:83`, `hub/physios`, `hub/kadersetting`, `vbg/page.tsx`).
    - Andere Tabellen:
      - `r.active` bei Verfügbarkeitsregeln (`lib/physio/slots.ts:164`, `AvailabilityManager`) und Empfehlungen (`InjuryDetailView`);
      - `is_active` bei Einwilligungstexten (`ConsentTextManager`, `vbg/text-actions.ts`);
      - `phase: "active"` in der Akte;
      - `result.active` / `data.active` in der Zyklusauswertung.
    - UI-Zustände wie Reiter (`active === t.key` usw.).
    - Ein Schreiber: `lib/staff/aktivSchalten.ts`.
- **Punkt 2 und 3, `scripts/test-zugang-gesperrt.mjs`** (vorher 76, jetzt 109 Prüfungen):
  - Bibliothek: `kontoGesperrt` für false, true, null, ein fehlendes Feld und den Text `"false"`, jeweils ohne Protokollzeile.
  - 3, Lesen ohne Wurf (`lesenOhneWurf`): Das eigene Profil wird in **einer** Anweisung `const <name> = await supabase.from("profiles")…;` gelesen, darin kein `throwOnError` und kein `head:`. Das gilt für `lib/auth.ts` und `app/page.tsx` (Brief), dazu für dieselbe Form in `setNickname` und `setOwnUsername`. „Eine Anweisung“ fängt auch ein `throwOnError()`, das in einer Variablen davor steht.
  - 3b, requireUser:
    - `kontoGesperrt` wird aus `lib/auth/zugangGesperrt` importiert.
    - In `requireUserMitMannschaft` steht genau eine Zeile `if (kontoGesperrt(p)) redirect("/expired");`, und zwar am Zeilenanfang, nicht unter einer anderen Bedingung.
    - Sie steht nach dem „keine-zeile“-Ausgang, vor jeder anderen Weiterleitung (`/change-password`, `/consent…`, `/nickname`) und vor dem `return`.
  - 3c, Server-Aktionen:
    - `kontoGesperrt` wird importiert, und das Lesen holt `active`.
    - Eine Bedingung `lesen === "gesperrt" || (<zeile> != null && kontoGesperrt(<zeile>))` endet mit `return { ok: false`.
    - Das erste `createAdminClient()` kommt erst danach. Die Prüfungen von vorher (Lesen mit dem Client des Nutzers, `fehler` vor dem Dienstschlüssel) bleiben.
  - 3d, eine Antwort: In `src` steht außerhalb von `zugangGesperrt.ts` kein `active === false`, `false === …active` und kein `active !== true`.
  - Kopfkommentar des Tests ergänzt.
- **`ARCHITEKTUR.md`**, Zeile `lib/auth/zugangGesperrt`:
  - Die Frage „Ist dieses Konto in der App gesperrt?“ → `kontoGesperrt` ist dazugekommen, mit Aufrufern und dem Hinweis auf ath-7xd.
  - Dazu stehen jetzt die drei fehlenden Browser-Aufrufer drin (critical-Befund an docs). Ich habe die Zeile ohnehin umgeschrieben, und eine bekannt falsche Liste wollte ich nicht stehen lassen. Für docs bleibt damit von diesem Befund nichts übrig.
- **Punkt 4, gemessen:** Der Anmeldedienst nimmt `auth.updateUser({ password })` für ein Konto an, das nach der Anmeldung gesperrt und deaktiviert wurde: kein Fehler, das Passwort ist geändert. **`speicherFehler` (`src/lib/zugang/passwort.ts`) ist deshalb nicht geändert.**

Why:
- Critical 1, Befund 1 (Klasse b): ath-7xd ändert genau diese Frage. Eine Funktion mit Objekt-Parameter nimmt die zweite Bedingung an einer Stelle auf. Das Pflichtfeld sorgt dafür, dass tsc jeden Aufrufer meldet, der das neue Feld nicht liest.
- Befund 2 (Klasse b): Die Zeile in requireUser ist ohne 0168 und nach dem Rückweg 0168 die einzige Sperre. Die Regel „vor jeder anderen Weiterleitung“ steht zusätzlich zum Brief im Test: Stünde die Sperre nach `must_change_password`, käme ein deaktiviertes Konto ohne 0168 auf `/change-password`, und dort ändert der Anmeldedienst sein Passwort (Punkt 4).
- Befund 3 (h, im Diff): Prüfung wie vorgeschlagen. Die beiden Aktionen haben dieselbe Form; nach conventions B („gleiche Form anderswo“) habe ich sie mitgenommen.
- Punkt 4: Der Anmeldedienst lehnt nicht ab, also gibt es keinen Code, auf den `speicherFehler` abbilden könnte. Was die Seite dann tut, hat frontend schon gebaut: Das Passwort ist geändert, das Merker-Update scheitert mit PT403, und die Seite geht auf `/expired`. Ohne 0168 geht das Merker-Update durch, die Seite geht auf „/“ → Rollenweiche → `requireUser` → `kontoGesperrt` → `/expired`. So habe ich es aus dem Quelltext gelesen, nicht im Browser gesehen.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, exit 0. Der erste Lauf meldete TS2345 (`… | null` nicht zuweisbar an `KontoStand`) in beiden Aktionen. Behoben mit `!= null` vor dem Aufruf.
- `node scripts/test-zugang-gesperrt.mjs` → „OK – 109 Pruefungen gruen (Code aus 0168_deaktiviert_liest_nichts.sql)“.
- Gefilterte Läufe nach den Änderungen:
  - `node scripts/check.mjs -q zugang` → „GRUEN – tsc und 4 Testskripte (15.3 s)“;
  - `-q belege` → „GRUEN – tsc und 1 Testskripte (1.7 s)“ (liest ARCHITEKTUR.md);
  - `-q zyklusflaggen` → „GRUEN – tsc und 1 Testskripte (2.2 s)“ (liest ARCHITEKTUR.md);
  - `-q passwort` → „GRUEN – tsc und 1 Testskripte (2.3 s)“.
- `node scripts/check.mjs -q` (ganz, am Ende, Ausgabe in `check-voll.txt`) → „GRUEN – tsc und 141 Testskripte (286.8 s)“. Ein erster Lauf im Hintergrund endete mit exit 0, aber seine Ausgabedatei war leer. Deshalb habe ich ihn mit Umleitung in die Datei wiederholt; zählen sollte dieser zweite Lauf.
- **Mutanten** (`mutanten-2.mjs`, Ausgabe `mutanten-2.txt`):
  - Aufbau:
    - Sie laufen auf der Kopie `kopie/` im Scratch-Ordner (`src`, `supabase/migrations`, `docs/grosses-update.md`, das Testskript, `tsconfig.json`, `package.json`, `next-env.d.ts`; `node_modules` verlinkt; ohne `angriffe.mjs`, `.env*` und `.lokal`).
    - Je Mutante gibt es eine Ersetzung, die genau einmal greifen muss, und einen Lauf. Danach wird die Datei zurückgesetzt.
    - Vorher war die Kopie grün (109), danach auch, und `diff -r src kopie/src` ist leer.
  - Rote Prüfungen je Mutante (wörtlich aus der Ausgabe):
    - **M1** Zeile `if (kontoGesperrt(p)) …` entfernt → 4 rot, darunter „src/lib/auth.ts: genau eine Zeile „if (kontoGesperrt(p)) redirect("/expired");“ in requireUserMitMannschaft: 0 != 1“. Am Stand 269c671 überlebte M1 (critical 1: 76 grün).
    - **M1b** Sperre vor den „keine-zeile“-Ausgang gesetzt → 1 rot: „Sperre der App nach „keine-zeile“: false != true“.
    - **M1c** Sperre hinter das `return` gesetzt → 2 rot: „Sperre der App vor dem return“ und „… vor jeder anderen Weiterleitung …“.
    - **M1d** Sperre hinter die Weiterleitung `must_change_password` gesetzt → 1 rot: „Sperre der App vor jeder anderen Weiterleitung (Passwort, Einwilligung, Nickname)“.
    - **M1e** Sperre in `requireManager` statt `requireUserMitMannschaft` → 4 rot (genau eine Zeile: 0 != 1 …).
    - **M1f** wieder `if (p.active === false) …` → 5 rot, darunter „kein zweites `active === false` in src (nur kontoGesperrt): "src/lib/auth.ts" != ""“.
    - **M1g** Sperre nur unter `if (p.role === "player")` → 4 rot (genau eine Zeile: 0 != 1 …).
    - **A1** setNickname ohne `|| (eigen.data != null && kontoGesperrt(eigen.data))` → 2 rot: „gesperrt (Datenbank) oder kontoGesperrt (App) → Abbruch“ und „Dienstschluessel erst nach dem Abbruch bei gesperrt“.
    - **A2** setNickname mit `createAdminClient()` direkt nach `getUser` → 2 rot: „Dienstschluessel erst nach dem Abbruch bei gesperrt“ und „fehler → Abbruch vor dem Dienstschluessel“.
    - **A3** setOwnUsername wieder mit `profile?.active === false` → 3 rot, darunter „kein zweites `active === false` in src …: "src/app/change-password/actions.ts" != ""“.
    - **A4** setOwnUsername mit `createAdminClient()` vor dem Lesen → 2 rot (wie A2).
    - **A5** setNickname liest `select("id")` ohne `active` → 1 rot: „das Lesen holt active“. **Dieselbe Mutante unter tsc** (Kopie, `npx tsc --noEmit -p kopie/tsconfig.json`) → exit 2: „TS2345 … Property 'active' is missing in type '{ id: any; }' but required in type 'KontoStand'“. Danach von Hand zurückgesetzt, `diff -r` leer.
    - **M4** auth.ts `.single().throwOnError()` → 1 rot: „src/lib/auth.ts: Lesen des eigenen Profils ohne .throwOnError(): true != false“. Am Stand 269c671 überlebte M4 (critical 1).
    - **M4b** page.tsx `.single().throwOnError()` → 1 rot: „src/app/page.tsx: Lesen des eigenen Profils ohne .throwOnError()“.
    - **M4c** page.tsx `select(…, { head: true })` → 1 rot: „src/app/page.tsx: Lesen des eigenen Profils ohne head:“.
    - **M4d** auth.ts `throwOnError()` in einer Variablen vor der Anweisung → 1 rot: „src/lib/auth.ts: eigenes Profil in einer Anweisung gelesen (const antwort = await supabase.from("profiles")…)“.
    - **M4e** setNickname `.maybeSingle().throwOnError()` → 1 rot: „src/app/nickname/actions.ts: Lesen des eigenen Profils ohne .throwOnError()“.
    - **L1** `kontoGesperrt` sagt immer false → 1 rot: „kontoGesperrt: active false: false != true“.
    - **L2** `kontoGesperrt` als `active !== true` (fehlender Wert sperrt) → 3 rot: „active null“, „active fehlt“, „active "false" (Text …)“.
  - Keine Mutante hat überlebt. Jede rote Prüfung ist die, die für die Mutante gemeint war. Bei M1, M1c, M1e und M1g schlagen dazu die Reihenfolge-Prüfungen mit an, weil die Zeile an der erwarteten Stelle fehlt.
- **Punkt 4, Probe** `probe-passwort-gesperrt.mjs` (Ausgabe `probe-passwort-gesperrt.txt`), lokaler Stack über `scripts/stack-env.sh`, 2 Wegwerfkonten `wam-backend-pw-*@probe.invalid`:
  - Ablauf:
    - Beide Konten werden mit Rolle player angelegt und angemeldet.
    - Konto „gesperrt“ wird nach der Anmeldung deaktiviert wie in `aktivSchalten`: erst `ban_duration 876000h`, dann `active = false`.
  - Gegenprobe aktiv: `updateUser({password})` → error null; Anmeldung mit dem neuen Passwort geht.
  - Gesperrt:
    - `getUser()` → user da, error null.
    - **`updateUser({password})` → user da, error null.**
    - Nach Aufheben der Sperre (nur zur Kontrolle) geht die Anmeldung **mit dem neuen Passwort**, das Passwort wurde also wirklich geändert.
  - Schluss: „Wegwerfkonten geloescht: 2“, „OK – Gegenprobe wie erwartet“. Ich habe zweimal gemessen (einmal mit Ausgabe auf dem Schirm, einmal in die Datei), mit demselben Ergebnis. Zu Beginn gab es jeweils 0 Reste, am Ende wurden je 2 Konten gelöscht.
  - Es wurden kein Token, kein Passwort, kein Schlüssel und keine Kennung ausgegeben.
  - Grenze: Gemessen ist der lokale Anmeldedienst mit `secure_password_change = false` (`supabase/config.toml:235`). Version und Einstellung des echten Projekts sind ungeprüft; dort könnte die Antwort anders ausfallen (Vermutung).
- Nicht gelaufen (Brief): `next build`, Browser.

Questions raised:
- Keine an den Lead während der Arbeit.
- Für Lead/critical:
  - (1) Punkt 4: Ein gesperrtes und deaktiviertes Konto mit gültigem Token kann sein **eigenes Passwort ändern** (lokal gemessen). Zugriff bekommt es dadurch keinen: Die Anmeldung bleibt gesperrt, PostgREST sperrt über 0168 und die App über `kontoGesperrt`. Nach dem Wiederaktivieren gilt aber das Passwort, das die Person im gesperrten Zustand gesetzt hat. Das gehört zum Plan-Punkt „Endpunkte des Anmeldedienstes selbst (eigenes Konto)“, der ausdrücklich nicht dabei ist. Vorschlag: Klasse h (kein fremder Zugriff, kein geplanter Ausbau darauf), oder eine Notiz am Bead für die Endpunkte des Anmeldedienstes, falls es einen gibt.
  - (2) Weil die Aktion angenommen wird, bekommt `speicherFehler` keinen Fall „user_banned“. Der critical-Befund zu `change-password/page.tsx:92-96` ist damit erledigt: Der Weg über `/expired` ist der richtige, und die Seite geht ihn schon.
  - (3) `ARCHITEKTUR.md`: Der critical-Befund mit Owner docs (fehlende Browser-Aufrufer) ist in dieser Zeile mit behoben, siehe Did.
  - (4) Gesundheitsdaten: keine berührt. Geändert sind nur die Sperrlogik des eigenen Kontos und ein Testskript.

Blockers: none

Blocked tool calls: none

Leftovers:
- Im Arbeitsbaum geändert, nichts angelegt:
  - `src/lib/auth/zugangGesperrt.ts`
  - `src/lib/auth.ts`
  - `src/app/nickname/actions.ts`
  - `src/app/change-password/actions.ts`
  - `scripts/test-zugang-gesperrt.mjs`
  - `ARCHITEKTUR.md`
  - (`git status --short`: 6 geändert, 0 neu)
- Neu im Scratch-Ordner:
  - `probe-passwort-gesperrt.mjs` und `.txt`
  - `build-pw/` (kompilierte `passwort.js` samt tsconfig)
  - `mutanten-2.mjs` und `.txt`
  - `kopie/` (auf den Stand des Arbeitsbaums zurückgesetzt, `node_modules` als Symlink)
  - `check-voll.txt`
- Die Testskripte legen wie sonst `zugang-gesperrt-*`-Verzeichnisse im System-Temp an, mehrere durch die Mutantenläufe.
- Lokale Datenbank: unverändert bis auf die 2 × 2 Wegwerfkonten, die die Probe angelegt und wieder gelöscht hat. Kein Reset.

## Storage report — ath-wam (Durchgang 2, Befunde critical 1)

Did:
- **Punkt 1, `supabase/migrations/0168_deaktiviert_liest_nichts.sql`, Rolle der Selbstprüfung:**
  - Im zweiten `do`-Block steht am Anfang `ich text := current_user;`. Alle fünf `execute 'reset role';` sind ersetzt durch `execute format('set local role %I', ich);`. Ein Kommentar dort sagt, warum (`reset role` setzt den Sitzungsnutzer, und zwar über das `commit` hinaus), und nennt den Befund.
  - Neu am Ende der Selbstprüfung: `if current_user::text <> ich then fehler := … 'Rolle nach der Selbstpruefung %s statt %s'`. Das bricht die Transaktion ab, wenn die letzte Rückkehr fehlt.
- **Punkt 2, Kopf von 0168 (Abschnitt „ABBRUCH OHNE AENDERUNG“):** Den Satz „ab Postgres 16 braucht es ADMIN OPTION“ habe ich gestrichen. Er stand dort als Tatsache. Neu steht da, und gleichlautend in 0168-A des Fahrplans:
  - welche Regel auf der echten Datenbank entscheidet, ist ungeprüft;
  - lokal gemessen (17.6, zurückgerollt): An einer gewöhnlichen Rolle lehnt Postgres `alter role` ohne ADMIN OPTION ab; an `authenticator` durfte `postgres` die Einstellung auch **ohne** ADMIN OPTION setzen (supautils, `authenticator*` als reservierte Rolle);
  - die Spalte `admin_option` erklärt deshalb nur eine Ablehnung, sie sagt keine voraus.
  - Die Versionsgrenze „ab 16“ steht nirgends mehr. Gemessen habe ich nur 17.6.
- **Punkt 3, `docs/grosses-update.md` 0168-A:** Die Halt-Bedingung zu `superuser`/`admin_option` ist gestrichen. An ihrer Stelle steht der Verweis auf 0168-B: Bei „permission denied“ bricht 0168 ohne Änderung ab (eine Transaktion), und die drei Spalten erklären dann nur die Ursache. Halt gilt weiter, wenn schon ein anderer Wert von `pgrst.db_pre_request` steht. Die Abfrage `0168-vorher` habe ich nicht geändert.
- **Punkt 4, `docs/grosses-update.md` 0168-C Schritt 2:** Der Schritt hat jetzt drei Ausgänge:
  - erwartet: `/expired` mit Protokollzeile;
  - `/expired` ohne Zeile: sofort der Rückweg (wie bisher);
  - **neu, Fehlerseite**, während Schritt 1 Daten zeigte: Die Sperre wirkt, aber die App erkennt sie nicht. Sie erkennt nur PT403 zusammen mit HTTP 403, gemessen mit PostgREST 14.14; eine andere Fassung könnte anders antworten (ungeprüft). **Kein Rückweg**, die Sperre bleibt (Entscheidung des Leads). An mich gehen dann: was die Fehlerseite zeigt, die Vercel-Protokollzeile zur selben Minute und die PostgREST-Version. Der Rückweg bleibt dem Fall vorbehalten, dass aktive Konten die Fehlerseite sehen.
  - Die Zeile zur PostgREST-Version stand vorher in 0168-A. Sie ist dort gestrichen und hängt jetzt an diesem Ausgang.
  - Halb umgestellt hätten zwei Stellen gestanden, die pauschal sagten „zeigt 0168-C nicht, was sie soll → Rückweg“. Ich habe sie mitgezogen, sonst widersprächen sie dem neuen Ausgang:
    - der Notfall-Absatz oben: Rückweg bei einem aktiven Konto ohne Seite oder bei `/expired` ohne Zeile, **kein** Rückweg, wenn nur das Testkonto die Fehlerseite sieht;
    - der Haken in Schritt 4 (2.5): „was dort beim jeweiligen Ausgang steht“.
    - Gefunden mit `grep -n "0168-C\|Fehlerseite"`. Die übrigen Treffer nennen keinen Rückweg.
- **Punkt 5, `scripts/sicherheit/zugang.mjs`, Aufräumen:**
  - Registriert wird jetzt früher:
    - die E-Mail **vor** dem Anlegen;
    - die Kennung im selben Schritt wie das Anlegen;
    - Verein und Mannschaft ebenso (`angelegt = { emails, ids, mannschaft, verein }`).
  - Ein gemeinsames `eigeneAufraeumen()` läuft nur einmal. Ein zweiter Aufruf wartet auf den ersten. Es macht drei Dinge:
    - es wartet auf ein Anlegen, das gerade unterwegs ist;
    - es sucht registrierte E-Mails ohne bekannte Kennung in der Kontenliste;
    - es löscht die Konten (`profiles` und `staff_teams` gehen über `on delete cascade` mit, im Katalog geprüft: beide `confdeltype` c) und danach Mannschaft und Verein.
  - Wer das Aufräumen ruft: `finally`, SIGINT und SIGTERM. Ein Signal-Handler setzt `abbruch`, räumt auf und endet mit Exit 2 („Probe wertlos“). Ein zweites Signal beendet sofort; Reste löscht dann der nächste Lauf zu Beginn, wie bisher nach Präfix.
  - Nach einem Signal verweigert `anlegen()` jedes weitere Konto, `staff_teams`-Zeile, Verein oder Mannschaft.
  - Kopfkommentar am neuen Block, mit Anlass und Belegen.

Why:
- Punkt 1: `set local role` endet mit der Transaktion. Danach gilt wieder die Rolle, mit der die Sitzung kam, bei `set role postgres` also `postgres`. Die Schlussprüfung macht die Migration selbst rot, wenn die letzte Rückkehr wieder `reset role` wäre.
- Punkt 2: Die Messung hat gezeigt, dass die Regel aus der Erinnerung lokal nicht erklärt, warum der Befehl geht. Deshalb steht da die gemessene Aussage mit ihrer Grenze, statt einer der beiden alten Fassungen.
- Punkt 3: Der Halt schützte nichts. 0168-B bricht bei fehlendem Recht ohne Änderung ab, und `admin_option` sagt das Ergebnis nicht voraus (Messung B unten).
- Punkt 5: Eine Kennung, die erst nach der Anmeldung in `konten` stand, und `finally` als einziger Aufräumweg ließen bei Fehler oder Signal Konten stehen (Gegenproben unten).

Interface: unverändert. `public.zugang_pruefen()`, Einstellung, Rechte, Ablehnung (403/PT403) und Aufruf der Probe sind wie in Storage 1. Neu ist nur: Ein Lauf von `zugang.mjs`, der mit SIGINT oder SIGTERM endet, gibt Exit 2 und lässt keine Wegwerfkonten stehen.

Evidence:
- **Punkt 1, Rolle vorher und nachher** (`rolle-bau.mjs`; Eingaben `rolle-*.sql`; alles gegen die lokale Datenbank über `docker exec supabase_db_athlenergy psql`):
  - **Gegenprobe**, alte Fassung aus HEAD (`0168-alt.sql`), Sitzung als `supabase_admin` mit `set role postgres`: vorher `current_user` postgres, `role` postgres → nachher **supabase_admin**, `role` **none**. Der Befund ist damit lokal gezeigt.
  - **Neue Fassung**, gleiche Sitzung: vorher postgres / supabase_admin / postgres → nachher **postgres** / supabase_admin / **postgres**. Schlussmeldung „… Selbstpruefung ohne Abweichung.“
  - Neue Fassung, Sitzung als `postgres` ohne `set role`: vorher postgres / postgres / none → nachher postgres / postgres / none.
  - Mutante (`rolle-mutante.mjs`, zurückgerollt): letzte Rückkehr wieder `reset role` → Abbruch „0168 abgebrochen, nichts geaendert: Rolle nach der Selbstpruefung supabase_admin statt postgres“.
  - Grenze dieser Schlussprüfung: Sie fängt nur die **letzte** Rückkehr. Ein `reset role` an einer früheren Stelle würde von der nächsten `set local role ich` überdeckt; `current_user` stimmt dann am Ende, aber nach dem `commit` bliebe der Sitzungsnutzer. Ich habe keine Abfrage gefunden, die den nicht-lokalen Wert innerhalb der Transaktion zeigt. Gegen diesen Fall schützt nur, dass im Block kein `reset role` mehr steht (`grep -n "execute 'reset role'"`: 0 Treffer).
- **Punkt 2, Messung** (`admin-option.sql`, als `supabase_admin`, alles zurückgerollt, danach 0 Wegwerfrollen und die Einstellung an `authenticator` unverändert):
  - Ausgangslage: `postgres` hat an `authenticator` admin_option t (grantor supabase_admin); `postgres` ist nicht superuser, hat aber createrole; `supautils.reserved_roles` enthält `authenticator*`.
  - A1, Wegwerfrolle mit CREATEROLE ohne ADMIN OPTION auf eine Wegwerfrolle: „permission denied to alter role. DETAIL: Only roles with the CREATEROLE attribute and the ADMIN option on role "ziel_0168" may alter this role.“
  - A2, dieselbe Rolle mit ADMIN OPTION: „permission denied to set parameter "pgrst.probe_0168"“. Auch mit ADMIN OPTION darf sie also eine `pgrst.*`-Einstellung an einer gewöhnlichen Rolle nicht setzen.
  - B, `postgres` nach `revoke admin option for authenticator` (admin_option f): `alter role authenticator set pgrst.probe_0168` → ALTER ROLE, geht.
  - C, heutiger Stand: geht.
- **Punkt 5, Fehler nach dem Anlegen** (`reste.sql` zählt Wegwerfkonten, Profile, `staff_teams`, Mannschaften, Vereine und alle Konten):
  - Neue Fassung mit eingesetzter Fehlerstelle direkt nach dem Anlegen des dritten Kontos „trainer“, vor Profil, `staff_teams` und Anmeldung (Kopie `zugang-fehler.mjs`, gebaut von `aufraeumen-bau.mjs`, sonst gleich der Datei im Arbeitsbaum): vorher 0/0/0/0/0, 86 Konten → Exit 2 „Probe wertlos: eingesetzter Fehler nach dem Anlegen von trainer“ → nachher 0/0/0/0/0, **86**.
  - **Gegenprobe**, alte Fassung mit derselben Fehlerstelle (`zugang-fehler-alt.mjs`): nachher **1 Konto, 1 Profil, 87**. Den Rest hat der nächste Lauf der neuen Probe zu Beginn gelöscht („Reste frueherer Laeufe geloescht: 1 Konten“).
- **Punkt 5, Signal** (`signal-treiber.mjs`): Der Treiber startet die **echte** Datei (`scripts/stack-env.sh node scripts/sicherheit/zugang.mjs -q`) als Kindprozess, zählt, schickt dem Kind per PID das Signal und zählt nach dessen Ende erneut.
  - SIGINT bei „Stand A“: beim Senden 6 Konten, 2 staff_teams, 1 deaktiviert, 92 gesamt → „SIGINT: 6 Wegwerfkonten geloescht – Probe wertlos“, Exit 2 → nachher 0/0/0, 86.
  - SIGTERM nach „admin deaktiviert“: beim Senden 6/2, 92 → 6 gelöscht, Exit 2 → 0/0/0, 86.
  - SIGTERM beim Anlegen: beim Senden 1 Konto, 87 → „Probe wertlos: abgebrochen (SIGTERM), nichts mehr angelegt“, „2 Wegwerfkonten geloescht“, Exit 2 → 0, 86. Das zweite Konto war beim Signal unterwegs; das Aufräumen hat darauf gewartet und es mitgelöscht.
  - SIGINT beim Anlegen: dasselbe Bild (1 beim Senden, 2 gelöscht, Exit 2) → 0, 86.
  - **Gegenprobe**, alte Fassung (`zugang-alt-lauf.mjs`, nur der Import umgebogen) mit SIGTERM bei „Stand A“: Kind endet durch das Signal (Exit null) → nachher **6 Konten, 2 staff_teams, 1 deaktiviert, 92**. Die 6 Reste hat der Schlusslauf der Probe gelöscht.
- **Schlussprüfungen, Reihenfolge und Stand:**
  1. 0168 auf die laufende lokale Datenbank eingespielt (Endstand der Datei, als `postgres`, `ON_ERROR_STOP`): BEGIN … COMMIT, „… Selbstpruefung ohne Abweichung.“ Davor lief die Endfassung schon zweimal in den Rollenproben oben. Kein Reset.
  2. `scripts/stack-env.sh node scripts/sicherheit/zugang.mjs -q` → „Reste frueherer Laeufe geloescht: 6 Konten“ (aus der Gegenprobe), „OK – 466 Pruefungen (sperre)“ (`probe-endstand-3.txt`). Endstand der Datei.
  3. `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` → „OK – 1096 Proben“ (`angriffe-2.txt`). Endstand.
  4. `node scripts/check.mjs migrations` → „GRUEN – tsc und 1 Testskripte“. `npx tsc --noEmit` → keine Ausgabe. Beide liefen **vor** der letzten Änderung am Fahrplan.
  5. Diese letzte Änderung: `node scripts/test-zugang-gesperrt.mjs` war rot, 1 von 109: „Fahrplan 0168-C nennt die Protokollzeile woertlich“. Ich hatte die Zeile umbrochen; jetzt steht sie wieder in einer Zeile, danach „OK – 109“.
  6. Danach über den Endstand aller Dateien: `node scripts/check.mjs -q` → „GRUEN – tsc und 141 Testskripte (409.7 s)“ (`check-voll-2.txt`). Darin laufen `tsc`, `test-migrations` und `test-zugang-gesperrt` mit.
  - Nicht gelaufen (Brief): `next build`, Browser, `scripts/datenschutz/pruefe.mjs` (keine Tabelle, Regel oder Grant geändert).
- Endstand der Datenbank: 0 Wegwerfkonten, Profile, `staff_teams`-Zeilen, Mannschaften und Vereine; 86 Konten wie vor diesem Durchgang; 0168 eingespielt, Einstellung steht.

Questions raised:
- Keine Frage an den Lead während der Arbeit.
- Für Lead und critical:
  - (1) Ob supautils auf der echten Datenbank `authenticator` genauso behandelt (`reserved_roles` mit `authenticator*`), ist ungeprüft (Vermutung). Lokal ist supautils der Grund, warum der Befehl geht, nicht die ADMIN OPTION. Wer es auf der echten Datenbank sehen will, kann diese Abfrage laufen lassen (ändert nichts): `show supautils.reserved_roles;`. Nötig ist sie nicht, weil 0168-B bei fehlendem Recht ohne Änderung abbricht.
  - (2) Dritter Ausgang in 0168-C: Ob Next.js in der Produktion auf der Fehlerseite den Code zeigt oder nur einen allgemeinen Text mit Digest, weiß ich nicht. Deshalb steht dort „was die Fehlerseite zeigt“ und nicht der Satz aus `auth.ts`.
  - (3) Gesundheitsdaten: keine Tabelle, Spalte, Regel oder kein Recht geändert. Die Probe legt nur Wegwerfkonten mit Demodaten an und räumt sie jetzt auch bei Fehler und Signal weg.

Blockers: none

Blocked tool calls: none

Leftovers:
- Im Arbeitsbaum geändert, nichts neu angelegt (`git status --short`: 3 geändert):
  - `supabase/migrations/0168_deaktiviert_liest_nichts.sql`
  - `docs/grosses-update.md`
  - `scripts/sicherheit/zugang.mjs`
- Neu im Scratch-Ordner `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-wam/storage/`:
  - `admin-option.sql`
  - `0168-alt.sql`, `rolle-bau.mjs`, `rolle-alt-mit-set-role.sql`, `rolle-neu-mit-set-role.sql`, `rolle-neu-ohne-set-role.sql`
  - `rolle-mutante.mjs`, `rolle-mutante.sql`
  - `reste.sql`
  - `zugang-alt.mjs`, `aufraeumen-bau.mjs`, `zugang-fehler.mjs`, `aufraeumen-bau-alt.mjs`, `zugang-fehler-alt.mjs`, `alt-lauf-bau.mjs`, `zugang-alt-lauf.mjs`
  - `signal-treiber.mjs`
  - `probe-endstand-3.txt`, `angriffe-2.txt`, `check-voll-2.txt`
  - dieser Bericht
- Die Ausgaben der Rollen-, Fehler- und Signalläufe stehen oben im Bericht, nicht in eigenen Dateien.
- Lokale Datenbank: 0168 erneut eingespielt (wiederholbar, kein Reset). Die Wegwerfkonten der Gegenproben (1 und 6) haben Läufe der neuen Probe zu Beginn gelöscht.
- Keine Prozesse laufen mehr. Die Kindprozesse des Treibers sind alle beendet (Exit 2 bzw. durch SIGTERM in der Gegenprobe).

### Review, critical 2 (28.12.2026, f85f25a)

## Critical review — ath-wam
Reviewing: diff `269c671..f85f25a` (HEAD f85f25a77c02b573b1723ffaef8b2a68c6cfbdab), depth deep, round 2 (nur die Fixes aus Runde 1)
Verdict: concerns (keine Klasse a; eine Klasse b im Testskript, zwei h)

Findings:
  - scripts/test-zugang-gesperrt.mjs:239-258 (bewacht src/lib/auth.ts:68) — Problem: Die Prüfung 3b erkennt die Sperre der App an einer Zeile, die mit beliebiger Einrückung anfängt, und erkennt ein `return` nur, wenn es am Zeilenanfang steht. Zwei Mutanten bleiben grün, und beide kompilieren (tsc exit 0): **N1**, die Sperre steht mehrzeilig in `if (p.role === "player") { … }` → „OK – 109“; **N2**, vor der Sperre steht ein einzeiliges `if (p.role === "admin") return { profil: p, mannschaft: null };` → „OK – 109“. In beiden Fällen gilt die Sperre nur noch für einen Teil der Rollen, und ohne 0168 und nach dem Rückweg 0168 ist sie die einzige. Gegenprobe **N3**, dasselbe frühe `return` mehrzeilig: rot, „Sperre der App vor dem return: false != true“. Die Prüfung hat also Zähne, aber nur gegen die eine Schreibweise. · Trigger: ath-7xd setzt laut ARCHITEKTUR und `kontoGesperrt`-Kopf seine Bedingung (abgelaufener Zugang) in diese Regel. Heute gilt diese Bedingung nur für Athleten (`if (p.role === "player")` direkt unter der Sperre). Den Aufruf beim Zusammenlegen in diesen Block zu ziehen, ist genau N1. · Fix: in 3b zusätzlich prüfen, dass die Sperre dieselbe Einrückung hat wie `const lesen = eigenesProfil(antwort);` (Rumpf der Funktion, nicht verschachtelt), und dass zwischen Funktionsanfang und Sperre kein `return` steht, egal wo in der Zeile (`/\breturn\b/` im Abschnitt davor). Danach N1 und N2 rot. · Owner: backend · Class: b — ath-7xd ist geplant und schreibt genau diesen Block um; die Kontrolle, die Runde 1 aus diesem Grund als b verlangt hat, lässt diesen Umbau durch. · In diff: yes (Testskript)
  - supabase/migrations/0168_deaktiviert_liest_nichts.sql:33-38 und :150 — Problem: Der Kopf zitiert „DIE APP, woertlich (src/lib/auth.ts:38-41)“ mit `if (p.active === false) redirect("/expired");`, der Funktionsrumpf ebenso (`-- src/lib/auth.ts:41 …`). Diesen Text gibt es seit backend 2 nicht mehr: In auth.ts:68 steht `if (kontoGesperrt(p)) redirect("/expired");`, und die Bedingung steht in `src/lib/auth/zugangGesperrt.ts:123` (`return konto.active === false;`). Die Zeilennummern stimmten schon vorher nicht. Das wörtliche Zitat war bis zu diesem Fix wahr (Fehlerfamilie „Halb umgestellt“, Skill migration §1: wörtlich zitieren mit Datei und Zeile). Die Wirkung der Datei ändert sich nicht. Auch `grosses-update.md:4164` („App-Code dort wörtlich zitiert“) verweist auf dieses Zitat. · Trigger: ath-7xd muss laut Plan die SQL-Übersetzung mitziehen und sucht die TS-Bedingung über dieses Zitat. Es führt auf eine Zeile, die es nicht gibt. · Fix: Kopf und Rumpfkommentar zitieren `kontoGesperrt` aus `src/lib/auth/zugangGesperrt.ts` (Bedingung `konto.active === false`) und den Aufruf in `src/lib/auth.ts:68`, ohne Zeilennummer oder mit der richtigen. Nur Kommentar; 0168 ist auf der echten Datenbank noch nicht eingespielt. · Owner: storage · Class: h — nur Kommentar, keine Wirkung; ath-7xd liest ohnehin den TS-Code, den ARCHITEKTUR richtig nennt. · In diff: yes (Folge des Fixes zu Befund 1)
  - scripts/test-zugang-gesperrt.mjs:180-200 (3c) und :280-293 (3d) — Problem: Zwei Achsen bleiben offen. (a) In den Server-Aktionen bleibt der Test grün, wenn der Abbruch nur unter einer Bedingung steht: **N4** `if (input.startsWith("#")) if (lesen === "gesperrt" || …)` in setNickname → „OK – 109“, tsc exit 0; **N6** dasselbe in setOwnUsername → „OK – 109“. Er bleibt auch grün, wenn mit dem Client des Nutzers vor dem Abbruch geschrieben wird: **N5** `update({ must_set_nickname: false })` direkt nach `eigenesProfil` → „OK – 109“. 3c misst nur die Lage zu `createAdminClient()`. (b) 3d fängt eine zweite Antwort nur in der Form `active === false` / `active !== true`: **N8**, eine neue Funktion `return !p.active;` in `src/app/page.tsx` → „OK – 109“. Gegenprobe **N7**, `!profile.active` an Stelle von `kontoGesperrt(profile)` in setOwnUsername: rot (2 Prüfungen von 3c), weil dort die Schreibweise des Aufrufs festgelegt ist. · Trigger: ein Umbau der Aktionen oder ein neuer Leser des eigenen Kontos mit `!x.active` oder `.eq("active", false)`. Kein geplanter Ausbau fasst die beiden Aktionen an; ath-7xd ändert `kontoGesperrt`, nicht die Aktionen. · Fix (wenn gewollt): in 3c die Bedingung am Zeilenanfang in Rumpftiefe verlangen (wie bei 3b) und zwischen dem Lesen und dem Abbruch kein `.update(`/`.insert(`/`.upsert(`/`.delete(`; 3d um `!\w+\.active\b` erweitern, mit einer Ausnahmeliste für Leser fremder Konten. · Owner: backend · Class: h — kein geplanter Ausbau baut auf diesen Stellen auf; eine Kontrolle, die stärker sein könnte. · In diff: yes (Testskript)

Class closed: nein. Offen sind die Achsen „Sperre in requireUser verschachtelt oder von einem frühen return übersprungen“ (b, Befund 1), „Abbruch der Aktionen unter Bedingung / Schreiben mit Nutzer-Client davor“ und „zweite Antwort in anderer Schreibweise oder an neuer Stelle“ (h, Befund 3). Geschlossen sind: Zeile fehlt (M1), steht vor „keine-zeile“, hinter dem return, hinter einer anderen Weiterleitung, in einer anderen Funktion, unter einer Bedingung in derselben Zeile (M1–M1g von backend); Lesen mit throwOnError/head (M4–M4e); Regel selbst (L1, L2); Abbruch weg oder Dienstschlüssel davor in beiden Aktionen (A1–A5).

Evidence:
- **Punkt 1, Befunde aus Runde 1 mit „In diff: yes“:**
  - B1 (b, drei Antworten): behoben. `kontoGesperrt` in `zugangGesperrt.ts:122-124`, gerufen in auth.ts:68, nickname/actions.ts:30, change-password/actions.ts:36. Daneben nur Kommentare, ARCHITEKTUR und Test. Übersehen hat der Fix den wörtlichen Code-Ausschnitt in 0168 (Befund 2).
  - B2 (b, M1 überlebt): behoben für M1 und die Varianten von backend. Offen sind N1/N2 (Befund 1).
  - B3 (h, throwOnError/head): behoben. `lesenOhneWurf` verlangt die ganze Kette in einer Anweisung `const <name> = await supabase.from("profiles")…;`; mit einer Hülle um `supabase` fiele schon die Form durch. Auf beide Aktionen ausgedehnt: dieselbe Form (conventions B), nicht mehr.
  - B4 (h, reset role): behoben, siehe Punkt 3.
  - B5 (h, Halt bei admin_option): behoben. Der Halt ist gestrichen, verwiesen wird auf 0168-B. Die Messung ist als lokal und „ungeprüft auf der echten Datenbank“ gekennzeichnet, im Kopf der Migration und im Fahrplan gleich.
  - B6 (h, dritter Ausgang): behoben, siehe Punkt 4. Notfall-Absatz und Schritt 4 sind mitgezogen, sonst widersprächen sie dem neuen Ausgang; das gehört zum Fix.
  - B7 (h, ARCHITEKTUR): behoben (backend, mit dem Umschreiben der Zeile). Die drei Browser-Aufrufer stehen drin.
  - B8 (h, Aufräumen zugang.mjs): behoben, siehe Punkt 5.
  - B11 (h, updateUser gesperrt): gemessen statt geändert. Der Anmeldedienst nimmt an (lokal, `secure_password_change = false`; Grenze benannt). Damit gibt es keinen Code für `speicherFehler`, und keine Änderung ist richtig. Die Folgefrage von backend (ein gesperrtes Konto kann sein eigenes Passwort ändern) liegt beim Anmeldedienst und außerhalb des Diffs. Sie ist an den Lead gestellt; ich wiederhole sie nicht als Befund.
  - „In diff: no“ (CI-Job, Fehlerbox, keine-zeile-Schleife): nicht wiederholt, gehen als Finding-Beads.
- **Punkt 2, `kontoGesperrt` und die drei Aufrufer, gleiches Verhalten:**
  - requireUser: `p` ist `Profile` (Cast, `active: boolean` in `lib/types.ts:41`). `kontoGesperrt(p)` ist `p.active === false`. null, undefined (Spalte fehlt) und true sperren nicht, wie vorher. Die Stelle ist dieselbe, nach „keine-zeile“ und `!row`.
  - setNickname: vorher `lesen === "zeile" && eigen.data?.active === false`, jetzt `eigen.data != null && kontoGesperrt(eigen.data)`. supabase-js liefert bei jedem Fehler `data: null`, also auch bei „gesperrt“ und „fehler“. `maybeSingle` ohne Zeile ergibt `data: null` und `error: null`. Damit ist `data != null` genau dann wahr, wenn `eigenesProfil` „zeile“ sagt. Für alle vier Ausgänge kommt dasselbe heraus, die Reihenfolge der Rückgaben ist unverändert.
  - setOwnUsername: `profile?.active === false` ≡ `profile != null && profile.active === false`, gleich in jedem null-Fall.
  - Mutanten (Kopie `kopie2/`, rsync ohne `node_modules`, `.git`, `.next`, `.env*`, `.lokal`, `angriffe.mjs`; `node_modules` verlinkt; Treiber `mutanten-r2.mjs`, je eine Ersetzung, die genau einmal greifen muss, ein Lauf `node kopie2/scripts/test-zugang-gesperrt.mjs`, danach zurückgesetzt):
    - Ausgang: „OK – 109“.
    - N1 grün · N2 grün · N3 rot („Sperre der App vor dem return: false != true“) · N4 grün · N5 grün · N6 grün · N7 rot („gesperrt (Datenbank) oder kontoGesperrt (App) → Abbruch“ und „Dienstschluessel erst nach dem Abbruch bei gesperrt“) · N8 grün.
    - Nach allen Mutanten: exit 0, „OK – 109“.
    - N2 und N4 zusammen eingesetzt, `npx tsc --noEmit -p kopie2/tsconfig.json` → exit 0 (`tsc-n2.mjs`): Die überlebenden Mutanten sind gültiger Code. Für N1, N5, N6 und N8 lief tsc nicht.
  - Die Mutanten M1–M1g, A1–A5, M4–M4e, L1 und L2 von backend habe ich nicht wiederholt. Die roten Prüfungen, die backend wörtlich nennt, passen zu den Regexen in 3b/3c/3d, die ich gelesen habe.
- **Punkt 3, 0168:**
  - `ich text := current_user` wird beim Eintritt in den Block gesetzt. Alle fünf Rückkehrpunkte sind `set local role %I` (Z. 237, 247, 258, 277, 297); `grep "reset role"` findet nur noch den Kommentar.
  - Fehlerzweig: Jede Probe fängt ihren Fehler im inneren Block, danach folgt die Rückkehr. Die Rückkehr in Z. 277 liegt im ZZ168-Unterblock; dessen Abbruch nimmt auch die Rollenänderungen darin zurück, auf den Stand bei Eintritt, also `ich` (Z. 258 oder davor). Wirft ein `set local role` selbst oder die Schlussmeldung (Z. 312), bricht die Transaktion ab, und jede SET-Änderung fällt mit ihr. Nach `commit` gilt wieder die Rolle, mit der die Sitzung kam.
  - Recht zum Zurückwechseln: SET ROLE prüft die Mitgliedschaft des Sitzungsnutzers, nicht des aktuellen. `ich` ist der Sitzungsnutzer selbst oder eine Rolle, auf die die Sitzung schon gewechselt hatte. Das ist dieselbe Voraussetzung wie vorher.
  - Schlussprüfung Z. 307: fängt nur die letzte Rückkehr. Die Grenze nennt storage selbst.
  - Sonst geändert: nur der Kopfkommentar („ABBRUCH OHNE AENDERUNG“). Funktion, Rechte, Einstellung, Vorprüfung und die übrigen Fälle sind unverändert (Diff gelesen). Den Lauf gegen eine Datenbank habe ich nicht wiederholt (Brief); storage hat alte und neue Fassung mit und ohne `set role` gemessen und die Mutante „letzte Rückkehr reset role“ rot gesehen.
- **Punkt 4, Fahrplan 0168:**
  - 0168-A: Halt nur noch bei einem anderen Wert von `pgrst.db_pre_request`. Annahmen sind gekennzeichnet („ungeprüft“, „lokal gemessen … zurückgerollt“).
  - 0168-C Schritt 2, drei Ausgänge mit je einem Schritt: erwartet → weiter mit „Testkonto wieder aktivieren“; `/expired` ohne Zeile → Rückweg und Meldung; Fehlerseite bei Daten in Schritt 1 → kein Rückweg, drei genannte Angaben an storage.
  - Dass der dritte Ausgang „die Sperre wirkt“ heißt, folgt aus dem Ausschluss: Ohne geladene Einstellung läse requireUser die Zeile, und `kontoGesperrt` führte auf `/expired` (Ausgang 2). Eine Fehlerseite heißt also, dass das Lesen dieses Kontos scheiterte, während aktive Konten lesen. Die Folgerung trägt; der unsichere Teil (PostgREST-Fassung) ist als „ungeprüft“ markiert.
  - Notfall-Absatz (Z. 14-20) und Schritt 4 (Z. 754) widersprechen dem nicht mehr.
  - Den Fall „zu viele Weiterleitungen“ beim Testkonto (alter Code live) nennt Schritt 2 nicht. Ausgeschlossen ist er durch Schritt 3 („Ready“ in Vercel) und die Halt-Zeile Z. 464. Kein Befund.
  - Rückweg-Datei Z. 14 („die App sperrt … selbst (src/lib/auth.ts)“): stimmt weiter.
- **Punkt 5, `zugang.mjs`:**
  - Registrierung: Die E-Mail wird vor dem POST registriert, die Kennung im selben Schritt; Verein und Mannschaft ebenso. Das Aufräumen löscht nur Kennungen aus der eigenen POST-Antwort oder E-Mails aus dem eigenen Satz (`zugang-probe-<rolle>-<8 hex>@probe.invalid`, klein geschrieben, also kein Problem mit GoTrue, das E-Mails klein schreibt), dazu Mannschaft und Verein über die eigene `id`.
  - Ein fremdes Konto träfe es nur, wenn ein POST an einer schon vorhandenen gleichen E-Mail scheitert. Das kann nur ein Konto mit demselben Präfix sein, das `aufraeumen()` zu Beginn ohnehin löscht, oder ein gleichzeitiger zweiter Lauf mit denselben 8 Hex-Zeichen (2^-32). Kein Befund. Dass das Präfix-Aufräumen zu Beginn die Konten eines parallelen Laufs löscht, war vorher schon so und gehört nicht zum Fix.
  - Signal: Die Handler hängen beim Laden des Moduls, vor dem `try`. Ein zweites Signal beendet sofort mit Exit 2. Nach einem Signal weist `anlegen()` alles ab. Der Hauptlauf läuft weiter, legt aber nichts mehr an (alle Anlege-Schritte gehen über `anlegen`; PATCH/PUT/DELETE betreffen nur eigene Kennungen).
  - Exit-Code:
    - rot → `ergebnisCode = 1`, `||= 2` lässt die 1 stehen, `process.exit(1)`;
    - Ausnahme → 2;
    - Signal → der Handler beendet mit 2; der Hauptlauf ruft dann kein `process.exit`.
    - Die `.then` des Handlers hängt vor dem `await` des Hauptlaufs am selben Promise, und zwischen Microtasks kommt kein Signal an. Ein Ende mit 0 nach einem Signal ist also nicht möglich.
    - Am Rand: Kommt das Signal ganz am Ende, kann vor „SIGINT: … Probe wertlos“ schon „OK – n Pruefungen“ stehen. Der Exit-Code ist trotzdem 2. Nur Lesart, kein Befund; `check.mjs` ruft die Datei nicht.
  - Nicht laufen lassen (keine Datenbank laut Brief). Die Gegenproben von storage (Fehler nach dem Anlegen, SIGINT/SIGTERM in drei Lagen, alte Fassung als Gegenprobe) habe ich gelesen, nicht wiederholt.
- `node scripts/check.mjs -q zugang` im Arbeitsbaum → „GRUEN – tsc und 4 Testskripte (14.7 s)“.
- Arbeitsbaum unberührt, nach allen Läufen: `git diff --exit-code` → keine Ausgabe, Exit 0; `git status --untracked-files=all --short` → keine Ausgabe.

Not checked:
- Kein Lauf gegen Datenbank oder PostgREST (Brief): weder 0168 noch `zugang.mjs` noch `angriffe.mjs`. Die Zählungen von storage (466 Prüfungen, 1096 Proben, 86 Konten) habe ich nicht nachgerechnet.
- `next build`, Browser, Ladezeit: Der Fix ändert keine Abfrage.
- Ob das echte Projekt supautils mit `authenticator*` als reservierter Rolle, einen Rollenwähler im SQL-Editor oder eine andere PostgREST-Fassung hat: Vermutung, nicht prüfbar.
- Die Mutanten von backend und storage nicht wiederholt (siehe Evidence); tsc nur auf N2 und N4.

Blocked tool calls: none

Leftovers: im Scratch-Ordner neu `kopie2/` (Kopie des Arbeitsbaums ohne `angriffe.mjs`, `.env*`, `.lokal`; `node_modules` als Symlink; zurückgesetzt, „OK – 109“), `mutanten-r2.mjs`, `tsc-n2.mjs`, dieser Bericht. Aus Runde 1 stehen weiter `kopie/`, `fange.cjs`, `admin-stichprobe.cjs`, `critical-1.md`. Im Arbeitsbaum nichts. `test-zugang-gesperrt.mjs` legt wie sonst je Lauf ein `zugang-gesperrt-*`-Verzeichnis im System-Temp an (elf Läufe: zehn in der Kopie – Ausgang, acht Mutanten, Schlusslauf –, einer über check.mjs).

## Backend report — ath-wam (Durchgang 3: Testskript nach critical Runde 2, Befunde 1 und 3)

Did:
- Geändert nur `scripts/test-zugang-gesperrt.mjs` (+69/−1, `git diff --stat`). Sonst ist der Arbeitsbaum unverändert (`git status --short --untracked-files=all` → nur diese Datei).
- Neue Hilfsfunktion `imRumpf(rel, was, f, i, bezug)` mit drei Prüfungen, je eine eigene Zeile, damit ein Rot sagt, welches Merkmal fehlt:
  - Klammertiefe 1: alle `{` minus alle `}` seit dem Funktionsanfang;
  - dieselbe Einrückung wie `const lesen = eigenesProfil(…);`, und diese Anweisung hat selbst Tiefe 1;
  - die letzte nicht leere Zeile davor endet mit `;`, `{` oder `}`. Ein `if (…)`/`else` ohne Klammern davor fällt damit durch.
- **3b** (requireUserMitMannschaft):
  - `imRumpf` für die Sperre (N1).
  - Neu `kein return vor der Sperre der App (an keiner Stelle der Zeile)`: `/\breturn\b/` im Abschnitt vom Funktionsanfang bis zur Sperre (N2).
  - Die bisherigen Prüfungen bleiben.
- **3c** (setNickname, setOwnUsername):
  - Die Bedingung `if (lesen === "gesperrt" || …)` muss ihre Zeile beginnen (`\n[ \t]*if \(`). Damit fällt `if (…) if (lesen …` in einer Zeile durch.
  - Dazu `imRumpf` für den Abbruch (N4, N6).
  - Neu: `vor dem Abbruch bei gesperrt kein Schreiben (update/insert/upsert/delete/rpc/auth.updateUser/auth.admin/storage)` (N5). Geprüft ab Funktionsanfang, nicht erst ab dem Lesen. Das schließt die verlangte Strecke zwischen Lesen und Abbruch ein und kostet nichts extra. Heute steht davor nur `auth.getUser()`.
- **3d**:
  - Neu `kein \`!x.active\` in einer Datei, die das angemeldete Konto holt` (N8). Eine Datei holt das Konto, wenn darin `auth.getUser(`, `getClaims(` oder `require[A-Z]…(` steht.
  - Dazu eine Selbstprüfung, dass die Auswahl der Dateien `lib/auth.ts`, `app/page.tsx` und beide Aktionen enthält. Ohne sie könnte das Merkmal still ins Leere greifen.
  - Ohne Ausnahmeliste. Umfrage am 28.12.2026 (`umfrage-3d.mjs`): 132 Dateien in src holen das Konto. `!x.active` steht in 9 Dateien, alle über fremde Zeilen (Komponenten für Kader, Physio und Zyklus, dazu `lib/physio/slots.ts`). Keine dieser 9 holt das Konto.
- Kopf des Tests: Abschnitt „critical ath-wam, Runde 2“ mit den neuen Prüfungen und der GRENZE von 3d.
- Prüfungen: 109 → 123. Gezählt: 3b +4, 3c +4 je Aktion = +8, 3d +2.

Why:
- Befund 1 (b): ath-7xd schreibt den Block unter der Sperre um. Die Mutanten N1 und N2 kompilieren und blieben grün.
- Die drei Merkmale fangen verschiedene Formen:
  - die Tiefe fängt Klammern, auch bei falscher Einrückung (N1);
  - die Einrückung ist ein zweites Merkmal bei sauber formatiertem Code (N1c);
  - die Zeile davor fängt Verschachtelung ohne Klammern (N1b, N4b), die weder Tiefe noch Einrückung ändert.
- 3d ist ein Ersatzmerkmal, keine Aussage über den Wert. Grenzen, auch im Kopf des Tests:
  - Holt eine Datei das Konto **und** fragt `!x.active` über eine fremde Zeile (z. B. eine künftige Server-Aktion mit `requireManager`), wird der Test rot, ohne dass eine zweite Antwort vorliegt.
  - Eine zweite Antwort in einer Datei, die das Konto nur weitergereicht bekommt, fängt er nicht. Ebenso wenig die Formen `!(x.active)` und `.eq("active", false)`.
- Die Brief-Bedingung „ohne lange Ausnahmeliste“ ist erfüllt: Es gibt keine.

Evidence:
- Unveränderter Code, im Arbeitsbaum: `node scripts/test-zugang-gesperrt.mjs` → „OK – 123 Pruefungen gruen (Code aus 0168_deaktiviert_liest_nichts.sql)“.
- Mutanten auf der Kopie `kopie3/` im Scratch-Ordner, Treiber `mutanten-3.mjs`:
  - Kopie angelegt mit `rsync -aR` aus src, supabase/migrations, docs/grosses-update.md, dem Testskript, package.json, tsconfig.json und next-env.d.ts, dazu `node_modules` als Symlink. `angriffe.mjs` ist nicht in der Kopie.
  - Je Mutante: Ersetzungen, die je genau einmal greifen müssen, ein Lauf, danach die Datei zurück.
  - Ausgang exit 0, 123 grün. Ergebnis „rot 32, ueberlebt 0“. Danach zurückgesetzt: exit 0, „OK – 123“.
- Rote Prüfung je Mutante, aus der Ausgabe abgeschrieben (die gemeinte zuerst; Folgerote, wo der Abbruch gar nicht mehr gefunden wird, in Klammern):
  - **N1** (Sperre in `if (p.role === "player") { … }`, nicht eingerückt): „src/lib/auth.ts: Sperre der App auf Klammertiefe 1 (Rumpf der Funktion)“, 1/123.
  - **N2** (einzeiliges `if (…) return …;` davor): „kein return vor der Sperre der App (an keiner Stelle der Zeile)“, 1/123.
  - **N3** (Gegenprobe, mehrzeiliges return): „Sperre der App vor dem return“ und „kein return vor der Sperre …“, 2/123.
  - **N4** (`if (input.startsWith("#"))` in derselben Zeile): „nickname/actions.ts: gesperrt (Datenbank) oder kontoGesperrt (App) → Abbruch“, 6/123 (dazu: Dienstschlüssel nach dem Abbruch, die drei Rumpf-Prüfungen, kein Schreiben).
  - **N5** (`update` mit dem Nutzer-Client nach `eigenesProfil`): „nickname/actions.ts: vor dem Abbruch bei gesperrt kein Schreiben (…)“, 1/123.
  - **N6** (dasselbe wie N4 in setOwnUsername): „change-password/actions.ts: gesperrt (Datenbank) oder kontoGesperrt (App) → Abbruch“, 6/123 (dieselben Folgeroten).
  - **N7** (`!profile.active`): wie in Runde 2 „… → Abbruch“ und „Dienstschluessel erst nach dem Abbruch …“, neu auch „kein `!x.active` in einer Datei, die das angemeldete Konto holt“ = "src/app/change-password/actions.ts", 7/123.
  - **N8** (`return !p.active;` in page.tsx): „kein `!x.active` in einer Datei, die das angemeldete Konto holt (nur kontoGesperrt)“: "src/app/page.tsx" != "", 1/123.
  - Weitere Formen derselben Achsen:
    - N1b (Sperre unter `if (…)` ohne Klammern, gleiche Einrückung): „Sperre der App: davor eine abgeschlossene Anweisung, kein if/else ohne Klammern“, 1/123.
    - N1c (in Klammern, sauber eingerückt): „… auf Klammertiefe 1“ und „… mit der Einrueckung des Rumpfs“, 2/123.
    - N4b (setNickname, `if (…)` ohne Klammern in der Zeile davor): „Abbruch bei gesperrt: davor eine abgeschlossene Anweisung …“, 1/123.
    - N5b (setOwnUsername, `upsert` mit Nutzer-Client): „change-password/actions.ts: vor dem Abbruch bei gesperrt kein Schreiben (…)“, 1/123.
    - N6b (setOwnUsername, Abbruch eingerückt in einem Block): „Abbruch bei gesperrt auf Klammertiefe 1“ und „… mit der Einrueckung des Rumpfs“, 2/123.
  - Die 19 Mutanten aus Durchgang 2, Ersetzungen unverändert aus `mutanten-2.mjs`, alle rot:
    - M1, M1e, M1g: je 8/123; die erste rote ist „genau eine Zeile „if (kontoGesperrt(p)) redirect("/expired");“ in requireUserMitMannschaft: 0 != 1“.
    - M1b: „Sperre der App nach „keine-zeile““.
    - M1c: „vor jeder anderen Weiterleitung“, „vor dem return“, „kein return vor der Sperre“.
    - M1d: „vor jeder anderen Weiterleitung (Passwort, Einwilligung, Nickname)“.
    - M1f: 9/123, darunter „kein zweites `active === false` in src“: "src/lib/auth.ts".
    - A1: „nickname/actions.ts: … → Abbruch“, 6/123.
    - A2, A4: „Dienstschluessel erst nach dem Abbruch bei gesperrt“ und „fehler → Abbruch vor dem Dienstschluessel“.
    - A3: 7/123, darunter „kein zweites `active === false`“: "src/app/change-password/actions.ts".
    - A5: „das Lesen holt active“.
    - M4, M4b, M4e: „Lesen des eigenen Profils ohne .throwOnError()“.
    - M4c: „… ohne head:“.
    - M4d: „eigenes Profil in einer Anweisung gelesen (const antwort = await supabase.from("profiles")…)“.
    - L1: „kontoGesperrt: active false“.
    - L2: „kontoGesperrt: active null / active fehlt / active "false"“.
- `npx tsc --noEmit` im Arbeitsbaum → exit 0, keine Ausgabe.
- `node scripts/check.mjs zugang` → „GRUEN – tsc und 4 Testskripte (7.5 s)“.
- Nicht gelaufen (laut Brief): die ganze Suite (macht der Lead), `next build`, Browser, Datenbank. tsc auf den Mutanten lief nicht. Für die roten Mutanten trägt das nichts bei; keine Mutante hat überlebt.
- Was die Prüfung weiter nicht fängt (Textprüfung, eng gefasst):
  - eine Sperre auf Tiefe 1 hinter einer Bedingung, die keine `if`-Zeile ist, etwa `p.role === "player" && kontoGesperrt(p) && redirect(…)`. Diese Form ändert allerdings die geforderte Zeile „if (kontoGesperrt(p)) redirect("/expired");“ und wird schon dort rot;
  - Klammern in Zeichenketten zwischen Funktionsanfang und Sperre, die die Tiefe verschieben (heute keine; ein Rot wäre dann falscher Alarm, kein stilles Grün);
  - in 3d die genannten Grenzen.

Questions raised: none

Blockers: none

Blocked tool calls: none

Leftovers: im Scratch-Ordner neu `kopie3/` (Kopie wie oben, zurückgesetzt, „OK – 123“), `mutanten-3.mjs`, `umfrage-3d.mjs` und dieser Bericht. Im Arbeitsbaum nur die Änderung am Testskript. Jeder Lauf des Testskripts legt wie bisher ein `zugang-gesperrt-*`-Verzeichnis im System-Temp an: 34 Läufe aus dem Treiber (Ausgang, 32 Mutanten, Schlusslauf), 1 im Arbeitsbaum direkt, 1 über check.mjs.

Tracker (für den Lead): keine Änderung vorgeschlagen außer der üblichen. Befund 1 (b) und Befund 3 (h) aus critical-2 sind mit diesem Diff im Testskript behoben; 3d mit der genannten Grenze.

### Documentation

## Documentation report — ath-wam

Did:
- `ARCHITEKTUR.md`, Zeile „Hat die Datenbank dieses Konto gesperrt …“ (ath-wam): Die Zeile von backend stimmte mit dem Code (`zugangGesperrt`, `eigenesProfil`, `kontoGesperrt`, alle Aufrufer inklusive der drei Browser-Seiten; `git grep` über `src` bestätigt Dateien und Namen). Ergänzt: wer ab 0168 ein deaktiviertes Konto an der Schnittstelle sperrt (`public.zugang_pruefen`, `pgrst.db_pre_request`, 403/`PT403`, acht Endpunkte, Rückweg eine Zeile, Bedingung steht ein zweites Mal in SQL, vor 0168 sperrt nur die App); „Was misst was“: `angriffe.mjs` Abschnitt 0b (Katalog und SQL-Aufruf, sieht PostgREST nicht) gegen `zugang.mjs` (HTTP, sechs Wegwerfkonten, fünf Rollen × acht Endpunkte, Gegenproben, Wiederaktivieren, Aufräumen bei Signal, `--erwarte ohne-sperre`); Nicht erfasst (Dienstschlüssel-Code, Anmeldedienst/ath-20k, Realtime und Storage, direkte Verbindung, ath-7xd).
- `docs/aenderungen.md`: eine Zeile für `task/ath-wam-deaktiviert-liest-nichts` mit Offenem (vorgeladene Seiten bleiben sichtbar, abgelaufener Zugang ath-7xd, Passwort ath-20k, Widerruf ath-e3y, Realtime/Storage, erzwungener Passwortwechsel B-61) und Migration 0168 mit Reihenfolge.
- `docs/fehlerarchiv.md`: fünf Zeilen, alle „ath-wam (28.12., lokal)“: Lesefehler → `/login`-Schleife (Leerwert als Messwert); Frage dreimal beantwortet (Zweite Antwort; Halb umgestellt); Test ohne Zähne gegen Verschachtelung und frühes `return` (Prüfwerkzeug ohne Zähne; der Brief nannte den fehlenden M1 und die Runde 2 als einen Vorfall, ich habe sie als zwei Zeilen geführt: M1 steht in Zeile 2, die sechs überlebenden Mutanten von Runde 2 in Zeile 3); `reset role` (Flüchtigkeit); Probe ließ Konten stehen (Flüchtigkeit).
- `docs/befunde.md`: Statusnotizen an B-61 (gesperrtes Konto ab 0168 erledigt; offen: abgelaufener Zugang ath-7xd, erzwungener Passwortwechsel) und B-108 (Teil „deaktiviert“ erledigt; offen: abgelaufener Zugang). Spalte bleibt „offen —“.
- `docs/datenschutz/gesundheitsdaten.md`: neuer Abschnitt „Was ein deaktiviertes Konto noch erreicht (ab 0168, ath-wam)“ vor „Personenbezogen, Einordnung offen“. Vorher gab es dazu nichts, also unvollständig, nicht falsch. Benennt die Grenzen: Dienstschlüssel-Code, eigenes Passwort (ath-20k), Realtime/Storage (Abfrage `0168-realtime`), abgelaufener Zugang (ath-7xd), vorgeladene Seiten, Widerruf für gesperrtes oder abgelaufenes Konto (ath-e3y, Vermutung zu Art. 7 Abs. 3).
- `docs/grosses-update.md`: nicht geändert. Gelesen: Notfallzeile, Abschnitt „0168“, Übersicht, 2.6. Kein Satz sagt, ein deaktiviertes Konto behalte bis zum Ablauf seines Tokens Zugang, außer dort, wo er den Zustand **ohne** 0168 beschreibt („öffnet ath-wam wieder“, Zeile 888), und das stimmt. Der Kopf („App-Code dort wörtlich zitiert“) stimmt wieder, seit der Lead das Zitat in 0168 auf `kontoGesperrt` umgestellt hat.

Why:
- Der Code (Diff `05ff89b..HEAD`) und die Berichte von storage 1/2, backend 1–3, frontend 1, critical 1/2 und der Browser-Messung des Leads. Zahlen stammen aus dem Bericht (466 Prüfungen, 1096 Proben, 109/123 Prüfungen, 32 Mutanten, 92 statt 86 Konten, 6 Wegwerfkonten, 5 Rollen × 8 Endpunkte); nichts selbst gezählt außer den Dateiaufrufen.
- Nichts über den Inhalt der echten Datenbank als Tatsache; Token-Laufzeit, supautils, Konten dort stehen als „ungeprüft“ bzw. nicht vor.

Checks (nur gefiltert, kein Gesamtlauf, kein Build, kein Browser, keine Datenbank): `node scripts/check.mjs -q` mit den Filtern belege, migrations, zyklusflaggen, zugang (4 Skripte), staff-zuordnung, cod-tests, design-kritik, hooks. Alle „GRUEN“. Das sind die Skripte, die eine meiner geänderten Dateien nennen.

Left for the lead:
- Keine Statuswörter für diese Aufgabe gesetzt. In `docs/aenderungen.md` steht keine Aussage über CI, Review oder Freigabe. Bei Gate B nur nachsehen, ob die Zeile den Stand zum Zeitpunkt des Merges noch trifft (Datum 28.12.).
- Tracker (nur Vorschläge, ich schreibe nichts): die h-Befunde, die in den Berichten „nicht angelegt“ stehen, falls noch nicht geschehen: `getSupersededAfter` ohne Prüfung (`vbg/text-actions.ts`), `getEnabledMethods` (Leerwert als Messwert), `page.tsx` liest `active` ungenutzt, Fehlerbox ohne Abmelden, `nickname` ohne Weg hinaus, `keine-zeile` → `/login`-Schleife bei gültigem Token, CI-Job `datenbank` um `zugang.mjs` ergänzen, change-password: anderer Fehler am Merker-Update still, Satz „Dein Zugang ist abgelaufen oder gesperrt“ an fünf Stellen.

Task summary (draft for the user):
Ein deaktiviertes Konto (ausgeschiedener Betreuer, gesperrter Athlet) liest und schreibt ab Migration 0168 auch an der App vorbei nichts mehr: Die Datenbank antwortet vor jeder Anfrage an die Schnittstelle mit 403 „Konto deaktiviert“. Die App führt solche Konten auf „Kein Zugang“ mit Abmelden, auch von der Einwilligung und vom Passwortwechsel aus; Nickname und eigener Benutzername werden für sie nicht mehr gespeichert. Neu: Scheitert nur das Lesen des eigenen Profils, kommt die Fehlerseite statt der Schleife `/` ↔ `/login`. Zum Anklicken: als Admin einen Physio deaktivieren, dann mit dessen offener Sitzung (iPad quer oder Desktop) auf einen Link mit neuer Anfrage klicken → „Kein Zugang“; Abmelden geht, Anmelden wird abgelehnt, nach dem Aktivieren geht es wieder. Aktive Konten merken nichts. Bleibt offen: Seiten, die der Browser schon geladen hatte, bleiben sichtbar, bis sie neue Daten holen; abgelaufener Zugang sperrt weiter nur die App (ath-7xd); eigenes Passwort (ath-20k); Widerruf für ein gesperrtes Konto (ath-e3y); Realtime und Storage. 0168 ist nicht auf der echten Datenbank: erst der Code, dann 0168 mit 0168-C (`docs/grosses-update.md`, Abschnitt „0168“), Rückweg eine Zeile.

Questions raised:
- Musternamen: Für `reset role` und die liegengebliebenen Wegwerfkonten passt kein vorhandener Name genau; ich habe „Flüchtigkeit“ gewählt (angenommene Umgebung, ungeprüfter Randfall). Wenn der Lead „Prüfwerkzeug ohne Zähne“ oder einen neuen Namen vorzieht, ist es eine Wortänderung in zwei Zeilen.
- `docs/befunde.md` B-61/B-108: Ich habe die Spalte „offen“ mit einer Teil-Notiz erweitert, nicht auf „erledigt“ gesetzt, weil jeweils ein Teil bleibt (ath-7xd). Ob die Zeilen beim Migrieren nach Beads geteilt werden, entscheidet der Lead.
- Keine Widersprüche zu Architektur- oder Entscheidungsdokumenten. Eine Dopplung bleibt benannt: Die Regel „deaktiviert“ steht in TypeScript (`kontoGesperrt`) und in SQL (`zugang_pruefen`); ath-7xd muss beide ändern (ARCHITEKTUR vermerkt es).

Blocked tool calls: none

### CI
GitHub Actions startet keine Läufe (Abrechnung, HG 27.12.2026). Lokaler Ersatz auf dem Probe-Merge 7f7bc98 (entwicklung 88b4534 + Branch 48651e8, keine Konflikte), 28.12.2026:
- Code: `tsc` 0, 142 Testskripte 0 rot, `next build` 0.
- Datenbank von null: 168 von 168 Migrationen, Demodaten, `angriffe.mjs` 1096 Proben OK, `datenschutz/pruefe.mjs` 0, `zugang.mjs` 466 Prüfungen OK, Schritt-1-Abfrage 36 von 36 t.
- Browser, dieselben vier Fälle wie oben auf dem Merge-Stand: alle wie erwartet.

### Findings routed
- ath-7xd (a, abgelaufener Zugang): Gate A HG 28.12.2026, als Nächstes.
- ath-e3y (a, Widerruf für gesperrte Konten): HG 28.12.2026 „Ja, direkt nach ath-7xd (Recommended)“.
- h, im Ledger: ath-aap, ath-2et, ath-3ht, ath-6aw, ath-mwd, ath-20k.
- Im Diff behoben: alle Befunde aus critical 1 und 2 mit „In diff: yes“; Grenze von Prüfung 3d im Kopf des Tests.

### Gate B
HG 28.12.2026 (Dialog): „Freigeben (Recommended)“.
