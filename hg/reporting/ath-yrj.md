# Report — ath-yrj

## Task: ath-yrj
Bead: ath-yrj · Branch: task/ath-yrj-freigaben-enden
Plan: hg/implementation_plan/ath-yrj.md — Deaktivieren beendet Zyklus- und VBG-Freigaben. Review depth: deep.

### Dispatched
- storage 1 · ctx_b32fd53a34d0 · worktree ath-yrj-freigaben-enden → fertig, Commit be6b54c
- storage 2 (Betreuer-Richtung) · ctx_3fd5f36ba8ec → gestartet

### Cross-agent adjustments
- Lead: eigener Protokollwert `auto_revoke_deactivated` angenommen, 0172 direkt nach 0133.
- HG 30.12.2026, Dialog: Freigaben AN einen Betreuer enden auch, wenn dieser deaktiviert wird, einmalig auch für schon deaktivierte. Aufgenommen in 0172.

### Blocked tool calls
- storage 1: viermal Hinweis des Geheimnis-Wächters (lokale Stack-Adresse in `angriffe.mjs`) → Audit-Log gelesen (3b9676f9): nur Hinweise, keine Ablehnung; nichts verwendet

### Review

### Findings routed

### Autopilot decisions
not under autopilot

### CI

### Documentation

### Specialist reports

## Storage report — ath-yrj

Did:
- `supabase/migrations/0172_freigaben_enden_beim_deaktivieren.sql` (neu, eine Transaktion, zweimal ausführbar):
  - Vorprüfung: bricht ohne Änderung ab, solange 0133 fehlt (Auslöser `cycle_freigaben_staff_teams`).
  - Prüfregel `cycle_access_log_action_check` neu mit `'grant', 'revoke', 'auto_revoke', 'auto_revoke_deactivated'`.
  - Funktion `public.cycle_freigaben_deaktiviert()`: Auslöser, security definer, `search_path = public`. `execute` ist PUBLIC, anon und authenticated entzogen. Sie löscht alle `cycle_access_grants` mit `player_id = NEW.id` und schreibt je gelöschter Zeile einen Eintrag (`player_id`, `staff_id`, `category`, `action = 'auto_revoke_deactivated'`). Sie setzt `cycle_settings.vbg_export_ok = false, vbg_export_at = null, updated_at = now()`, nur dort, wo es true war (wie `vbgZuruecknehmen`).
  - Bei jedem Fehler: `raise exception` mit demselben SQLSTATE und der Meldung „Freigaben nicht beendet, Konto nicht deaktiviert: <Ursache>“. Damit bricht das ganze UPDATE auf `profiles` ab.
  - Auslöser `cycle_freigaben_deaktiviert`: `after update of active on public.profiles for each row when (old.active is distinct from false and new.active = false)`.
  - Einmaliger Teil: dasselbe für jedes Konto mit `active = false`, mit derselben Bedingung wie die Zählabfrage.
  - Selbstprüfung von Katalog und Bestand.
  - Im Kopf: Regel aus `lib/cycle/zuruecknehmen.ts` wörtlich, Zählabfrage, Reihenfolge, Grenzen.
- `supabase/rueckweg/0172_rueckweg.sql` (neu): entfernt Auslöser und Funktion. Prüfregel und Protokollzeilen bleiben. Zweimal ausführbar, `lock_timeout` 5 s, Selbstprüfung.
- `scripts/sicherheit/angriffe.mjs`: neuer Abschnitt 15, 13 Proben (3 Katalog, 7 Verhalten, 3 Angriffe; im Quelltext gezählt).
  - Katalog: Auslöser, Funktion, Rechte.
  - Verhalten als service_role und als postgres:
    - beendet alles von P und nichts von Q;
    - Reaktivieren gibt nichts zurück;
    - andere Änderungen lösen nichts aus;
    - von false auf false passiert nichts;
    - zwei Konten in einer Anweisung werden beide behandelt;
    - wirft der Auslöser, scheitert das Deaktivieren, und nichts ist geändert.
  - Direktaufruf durch Athletin und anon, Selbstdeaktivierung.
  - Neuer Schalter `--mutante-deaktiviert <datei>` für Gegenproben.
- `scripts/test-migrations.mjs`: EXEMPT-Eintrag `cycle_freigaben_deaktiviert` mit Grund, wie `cycle_freigaben_aufraeumen`. Ohne ihn war der Test rot („security definer ohne Prüfname“).
- `docs/grosses-update.md`:
  - Zeile 0172 in 2.1 (nach 0133);
  - Zeile `'0172'` in der Abfrage von Schritt 1;
  - Reihenfolge „0172 direkt nach 0133“ in 2. und 2.5 (Überschrift, Reihenfolge, Checkliste);
  - Zeile in der Rückweg-Tabelle 2.6 und in der Liste „brauchen keinen bestimmten Code“;
  - neuer Abschnitt „## 0172“ mit 0172-A (Zählabfrage), 0172-B (Einspielen), 0172-C (Prüfabfrage) und Rückweg.
  - Die Summen (31 Migrationen; „38 Zeilen, 9 true, 29 false … 0151–0170“; „alle 38 auf true“) habe ich wie verlangt **nicht** angefasst. Mit 0171 und 0172 werden sie an der Zusammenführung zu 33 Migrationen und 40 Zeilen (gezählt aus 31+2 bzw. 38+2, vorausgesetzt, 0171 bringt genau eine Zeile für Schritt 1).
- Lokal eingespielt: 0172 per psql im Container (`docker exec supabase_db_athlenergy psql -U postgres -f …`), zweimal, jeweils mit COMMIT, dazu die Fassung mit Vorprüfung ein drittes Mal. **Nicht** in `supabase_migrations.schema_migrations` vermerkt: So kommt `supabase migration up` für 0171 (ath-9t7) nicht in Konflikt mit der Reihenfolge. Ein späteres `migration up` spielt 0172 noch einmal ein, und das ist geprobt unschädlich.

Why:
- **Auslöser statt App-Code:** Deaktiviert wird an drei Stellen (`toggleActive`, `setPlayerActiveAsAT`, `setPhysioActiveAsAT`), alle über `admin.from("profiles").update({ active })`. Der Auslöser fängt diese drei, jeden künftigen Weg und SQL im Editor.
- **Je Zeile mit WHEN** statt je Anweisung wie 0133: Nur die Person, deren `active` wechselt, wird behandelt. Andere Spalten lösen ihn wegen `update of active` gar nicht aus.
- **Security definer wie 0133:** Wer deaktiviert, ist nicht die Athletin. Mit fremden Zeilenrechten ließen sich ihre Freigaben und `cycle_settings` nicht ändern.
- **Eigener Protokollwert `auto_revoke_deactivated` statt `auto_revoke`:** Die Fahrplan-Abfrage „0133-zurueckholen“ holt jede Freigabe zurück, deren letzter Eintrag `auto_revoke` ist. Mit demselben Wert hätte ein Rückweg 0133 die Freigaben deaktivierter Athletinnen zurückgebracht, also genau das, was HG ausgeschlossen hat. Die Form ist dieselbe wie in der App (dieselben vier Spalten), und der Eintrag ist als automatisch erkennbar. authenticated kann den Wert nicht schreiben (Einfügeregel 0167: nur grant und revoke). Die App liest das Protokoll nirgends (grep in `src`: nur das Einfügen). **Entscheidung von mir, zur Prüfung:** Soll es doch `auto_revoke` sein, sind das zwei Stellen in der Migration plus die Proben. Dann entfällt die Kopplung an 0133 (siehe nächster Punkt), aber „0133-zurueckholen“ müsste angepasst werden.
- **Reihenfolge nach 0133:** 0133 schreibt die Prüfregel ohne den neuen Wert neu. Liefe 0133 nach 0172, scheiterte danach jedes Deaktivieren, oder 0133 bräche ab. Beides habe ich lokal gemessen. Darum die Vorprüfung, und 0172 steht in Schritt 4 direkt nach 0133, also nach dem Code. Was zwischen Schritt 3 und 0172 deaktiviert wird, beendet der einmalige Teil von 0172.
- **Fehler mit Satz und unverändertem SQLSTATE:** Die Meldung sagt der Oberfläche, was passiert ist. PostgREST wählt den HTTP-Status weiter nach der Ursache.

Interface:
- Tabelle `cycle_access_log`, Spalte `action`: neuer Wert `'auto_revoke_deactivated'`, nur vom Auslöser geschrieben.
- Auslöser `cycle_freigaben_deaktiviert` auf `public.profiles` mit Funktion `public.cycle_freigaben_deaktiviert()`. Für niemanden aufrufbar, nur als Auslöser. Kein neuer Endpunkt, keine neue Spalte, kein neues Leserecht.
- **Was die beiden Aktionen bei einem Fehler des Auslösers bekommen** (gemessen über HTTP am lokalen Stack, Wegwerfkonto, `lib/staff/aktivSchalten` aus dem Repo kompiliert und mit genau den Zugriffen der Aktionen gerufen; Fehler erzwungen durch eine Prüfregel nur für dieses Konto):
  - `profilSetzen` (`admin.from("profiles").update({ active: false }).eq("id", …)`) → `status 400`, `error.code "23514"`, `error.message "Freigaben nicht beendet, Konto nicht deaktiviert: new row for relation "cycle_access_log" violates check constraint "zz_ath_yrj_probe""`.
  - `aktivSchalten` → `{ ok: false, message: "Nicht gespeichert. Anzeige aktualisieren fehlgeschlagen: Freigaben nicht beendet, Konto nicht deaktiviert: new row for relation \"cycle_access_log\" violates check constraint \"zz_ath_yrj_probe\". Die Anmeldung ist wieder wie vorher." }`, gleich für `toggleActive` und `setPlayerActiveAsAT`.
  - Danach gemessen: Profil aktiv, Anmeldesperre zurückgenommen, alle 3 Freigaben und die VBG-Freigabe stehen.
  - Allgemein: Der SQLSTATE ist der der Ursache. Eine Ursache mit 4xx oder 500 wird in `aktivSchalten` zu „abgelehnt“, also „Nicht gespeichert … wieder wie vorher“. 502, 503, 504 oder keine Antwort wird zu „offen“, beim Deaktivieren „Anmeldung gesperrt; ob die Anzeige ‚inaktiv‘ zeigt, ist unbekannt …“. Das folgt aus `ohneAntwort` (`OHNE_ANTWORT_STATUS`). Gemessen habe ich nur den 400-Fall.
  - Erkennungsmerkmal für das Backend: Die Meldung beginnt mit „Freigaben nicht beendet, Konto nicht deaktiviert:“.
- **Wie viele Freigaben endeten, erfahren die Aktionen aus der Antwort nicht.** Das UPDATE meldet nur die Profilzeile, der Auslöser ist für PostgREST unsichtbar. Möglich wären zwei Wege, beide mit Lücke:
  - (a) vor dem UPDATE mit dem Dienstzugang zählen (`cycle_access_grants` mit `player_id`, `cycle_settings.vbg_export_ok`). Eine Freigabe, die zwischen Lesen und UPDATE entsteht oder endet, fehlt in der Zahl.
  - (b) danach die Einträge `cycle_access_log` mit `player_id` und `action = 'auto_revoke_deactivated'` lesen, die nach einem vorher genommenen Zeitpunkt entstanden sind. Das hängt an der Uhr von App und Datenbank.
  - Mein Rat: eine Meldung ohne Zahl („Zyklus-Freigaben und VBG-Freigabe sind beendet“). Wird eine genaue Zahl gebraucht, ginge das nur mit einer eigenen RPC, und die steht nicht im Plan.
- Heutige Erfolgsmeldungen: `toggleActive` und `setPlayerActiveAsAT` geben kein `erfolg` mit, Meldung `""`. `setPhysioActiveAsAT` meldet „Deaktiviert.“.

Evidence:
- **Zählabfrage lokal vor 0172** (Demo-Daten): zyklus_freigaben 0 / 12, vbg_freigaben 0 / 0, konten_mit_freigabe 0 / 6, protokoll 0. Die lokale Datenbank hat kein deaktiviertes Konto mit Freigabe.
- **Probe Bestand** (vor 0172, zurückgerollt): Alina Krause (3 Freigaben) und Nele Hartmann (1) deaktiviert, beide plus Anna Frei (aktiv) mit VBG-Freigabe.
  - Zählabfrage vorher: 4 / 8, 2 / 1, 2 / 4, 0.
  - Nach 0172: 0 / 8, 0 / 1, 0 / 4, 4. Vier Einträge mit genau den gelöschten (`player_id`, `staff_id`, `category`). VBG aus und Zeitpunkt leer bei den beiden, Anna Frei unverändert t.
  - Zweiter Lauf in derselben Transaktion: `INSERT 0 0`, `UPDATE 0`, unverändert.
  - Nebenbefund: Innerhalb einer Transaktion, die schon Protokollzeilen geschrieben hat, verweigert ALTER TABLE auf `cycle_access_log` („pending trigger events“, aufgeschobene Schlüssel aus 0167). Für einen echten zweiten Lauf (neue Transaktion) spielt das keine Rolle; in der Probe steht deshalb `set constraints all immediate`.
- **0172 lokal mit COMMIT:** zweimal ohne Fehler, dazu einmal die Fassung mit Vorprüfung. Schlussmeldung „… insgesamt: 0“. Prüfabfrage 0172-C: t, t, f, t, 0, 0, 0.
- **HTTP-Probe** (`scratch/probe-http.mjs`, `scripts/stack-env.sh`, Wegwerfkonto, danach gelöscht): `OK – 26 Proben`.
  - toggleActive: deaktiviert → ok, Profil inaktiv, gesperrt, 3 → 0 Freigaben, 3 Einträge, VBG aus. Reaktiviert → ok, nichts zurück, kein weiterer Eintrag.
  - Name, Verletzungsstatus, active von true auf true, Mannschaft (gleich): Freigaben bleiben.
  - setPlayerActiveAsAT: gleich.
  - false auf false: nichts.
  - Scheitern: siehe Interface.
  - Freigaben aller anderen Konten unverändert (Zahl und md5 der Kennungen). Probe-Prüfregel entfernt, Auslöser eingeschaltet.
- **Reihenfolge-Probe** (`scratch/probe-reihenfolge.mjs`, alles zurückgerollt), 8 von 8 ok:
  - ohne 0133: 0172 bricht ab;
  - Rückweg zweimal: weg, danach endet nichts mehr;
  - Rückweg, dann 0172: wirkt wieder;
  - 0167 nach 0172 bricht ab („Funktionen schreiben in cycle_access_log: cycle_freigaben_deaktiviert()“);
  - Rückweg, dann 0167: läuft durch;
  - 0133 nach 0172 ohne Eintrag: Deaktivieren scheitert danach an `cycle_access_log_action_check`;
  - 0133 mit Eintrag: bricht ab;
  - Ausweg 0172 noch einmal: wirkt wieder.
- **Gegenproben an Abschnitt 15** (Erwartung vorher festgehalten in `scratch/erwartung-mutanten.md`, Läufe mit `scratch/mutanten-lauf.mjs`). Jede Mutante endet mit Exitcode 1, vor Abschnitt 15 jeweils 1206 Proben, 0 rot:
  - M1 ohne Auslöser: K1, B1, B2, B3, B5, B6, B7 rot, wie erwartet.
  - M2 feuert bei jeder Änderung: K1, B4, B5 rot, wie erwartet.
  - M3 löscht alle Freigaben: B1, B2, B3, B5 rot wie erwartet, **dazu B7**. Ursache: Meine Mutante ließ auch die Fehlerhülle weg, und B7 prüft den Satz. Das liegt an der Mutante, nicht an der Probe. Es zeigt nebenbei, dass B7 eine fehlende Hülle fängt.
  - M4 schluckt Fehler: nur B7 rot, wie erwartet.
  - M5 auch false auf false: K1, B5 rot, wie erwartet.
  - M6 authenticated darf ausführen: nur K3 rot, wie erwartet. Der Direktaufruf bleibt abgewehrt, weil Postgres Trigger-Funktionen nie direkt ruft.
- **Pflichtprüfungen am Ende, nacheinander:**
  - `node scripts/check.mjs migrations`: erst ROT (EXEMPT fehlte), nach dem Eintrag GRÜN. Direkt danach `node scripts/test-migrations.mjs`: „OK – 536 Pruefungen gruen (171 Migrationen)“.
  - `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs`: „OK – 1230 Proben“, Exitcode 0. Das ist der Stand mit 0172 eingespielt, Abschnitt 15 eingeschlossen. Einen Lauf ohne Abschnitt 15 habe ich nicht gemacht, die Zahl davor ist also nicht gemessen. Die Angabe „1206 Proben vor Abschnitt 15“ aus dem Mutantenlauf zählt nur Zeilen, die mit geht/abgewehrt/!!! beginnen.
  - `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs`: Exitcode 0, „Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt“. Die Zeilen Q2.1/Q2.2 („nicht deklariert“) standen schon vorher so da, 0172 berührt sie nicht.
- Nicht gelaufen: `tsc`/`next build` außerhalb von `check.mjs migrations`, das volle `check.mjs`, Gerät. Die echte Datenbank habe ich nicht berührt.

Questions raised:
- An den Lead, zur Entscheidung (siehe Why): Protokollwert `auto_revoke_deactivated` statt `auto_revoke`, und damit 0172 fest nach 0133 (Schritt 4, nach dem Code) statt „frei“. Der Plan sagt „0172 und Code sind unabhängig voneinander einspielbar“. Das gilt weiter für den Code, aber nicht für 0133.
- Für backend/frontend: Die Erfolgsmeldung „Freigaben beendet“ stimmt erst, wenn 0172 eingespielt ist. Im Fahrplan sind das wenige Minuten zwischen Schritt 3 und Schritt 4, und der einmalige Teil holt sie nach.
- Datenschutz, außerhalb meines Auftrags, festgehalten:
  - (1) Freigaben **an** ein deaktiviertes Betreuerkonto bleiben stehen und wirken nach dessen Reaktivierung wieder. HG hat nur die Athletin entschieden.
  - (2) Eine Freigabe, die der Dienstzugang einem schon deaktivierten Konto neu anlegt, beendet 0172 nicht (kein Übergang; Probe B5). Die App bietet das nicht an, denn die Athletin ist gesperrt.
  - Vorschlag: beides als Befund-Bead, Klasse h, außer HG sieht (1) als Lücke.
- Für docs: `docs/datenschutz/gesundheitsdaten.md` braucht den neuen Protokollwert. ARCHITEKTUR-Zeile, Vorschlag: „**Was endet, wenn ein Konto deaktiviert wird?** 0172: Auslöser `cycle_freigaben_deaktiviert` auf `profiles` löscht die Zyklus-Freigaben der Person, protokolliert `auto_revoke_deactivated`, setzt `vbg_export_ok` false; Reaktivieren gibt nichts zurück. Zurücknehmen durch die Athletin selbst: `lib/cycle/zuruecknehmen`.“

Blockers: none

Blocked tool calls:
- Read `scripts/sicherheit/angriffe.mjs` (Zeilen 1–280) → Ausgabe enthielt einen Zugangswert (Verbindungs-URL mit Passwort, die lokale Stack-URL in Zeile 21; secret guard Hinweis) → nicht wiederholt, danach nur noch Bereiche ohne diese Zeile gelesen.
- Drei Edit-Aufrufe auf `scripts/sicherheit/angriffe.mjs` (Abschnitt 15 einfügen, Direktaufruf-Probe, Selbstdeaktivierung) → secret guard meldete nach jedem, die Ausgabe enthalte einen Zugangswert (Verbindungs-URL mit Passwort) → nicht wiederholt, nichts davon verwendet. Meine Änderungen berühren diese Zeile nicht.
- Sonst nichts abgelehnt.
- Liegengelassen außerhalb des Worktrees: zwei von mir angelegte tsc-Ausgabeordner `$TMPDIR/ath-yrj-aktiv-*` (kompiliertes `aktivSchalten`, aus `probe-http.mjs`). Meine SQL-Kopien in `/tmp` des Datenbank-Containers sind gelöscht. Im Worktree nichts außer den genannten Dateien.
