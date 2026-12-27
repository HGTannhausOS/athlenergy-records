# Report — ath-pz7.16

## Task: ath-pz7.16
Bead: ath-pz7.16 · Branch: task/ath-pz7.16-rechenfehler
Plan: hg/implementation_plan/ath-pz7.16.md — Rechenfehler (Ersatzübung, 0 als Bestwert, „heute“, Datum der Einheit), dazu ath-9ys und ath-xq9. Review depth: standard.

### Dispatched
- Backend 1: Abschnitt Backend, dazu Schritt 0 (Rundenzahl in test-belegung) und ath-9ys · worktree ath-pz716 → fertig, Commit cccd97e; 0156 dazu als 632f1bd
- Frontend 1: Seiten und Komponenten, ath-xq9 · worktree ath-pz716 → fertig; check.mjs rot an einer Zeile (Ladezeit-Budget)
- Critical 1, Teil A: Server und Datenbank an 632f1bd · worktree ath-pz716-crit → concerns (3 a, 4 h)
- Backend 2: Befunde Teil A, Riegel sichtbar · worktree ath-pz716-b3 → fertig, 1542788
- Critical 1, Teil B: Seiten und Komponenten · worktree ath-pz716-crit → concerns (2 h)
- Frontend 2: Satz der Akte aus lib/akte, Import aus lib/kalender · worktree ath-pz716 → läuft
- Critical 2: Korrekturen aus Backend 2 · worktree ath-pz716-crit → läuft
- Storage 1: Migration 0156 · worktree ath-pz716-b2 → fertig, Commit 994c6de

### Cross-agent adjustments
- Backend fragte nach Schritt 0: Rundenzahl 25 statt 22 hergeleitet. Entscheidung Lead: committet als e390ebc (gehört zu ath-pz7.15, dort zusammengeführt).
- Storage an Backend: `setInjuryPhase` muss `phase_date` selbst übergeben (steht schon im Plan); im Diff prüfen.

- Budget `/admin/progress` ohneRiegel 17 → 18: Lead hebt es nicht an; Backend macht den Riegel in der Abfragekette sichtbar.
- AkteView: „noch keine Verletzung angelegt“ stimmt nicht, wenn abgeschlossene Verletzungen da sind; Wortlaut wird in einem kleinen Frontend-Durchgang berichtigt.

### Specialist reports

## Storage report — ath-pz7.16 (Durchgang 1)

Did:
- `supabase/migrations/0156_heute_berlin.sql` (neu): In `athlet_belastung` (aus 0146, einmal) und `set_player_meta` (aus 0122, zweimal) wird genau der Ausdruck `current_date` zu `(now() at time zone 'Europe/Berlin')::date`. Alles andere ist der Live-Stand nach allen Migrationen bis 0155, Zeichen für Zeichen: Rumpf, Signatur, Vorgaben, `security definer`, `stable`/`volatile`, `search_path`, Eigentümer und Rechteliste. Keine Migration nach 0146/0122 hatte die beiden ersetzt, gegen den Katalog und per grep geprüft. In einer Transaktion mit zwei Sicherungen:
  - Vorprüfung, sonst Abbruch ohne Änderung: Beide Funktionen sind da (sonst „erst 0146“), und der Live-Rumpf ist der aus dem Repo (md5 über den Rumpf mit zusammengefassten Leerzeichen und zurückgetauschtem Ausdruck; deckt den ersten und den zweiten Lauf ab).
  - Selbstprüfung, sonst Abbruch ohne Änderung: kein `current_date` mehr, der Berliner Ausdruck genau 1- bzw. 2-mal, Rumpf nach dem Zurücktauschen gleich dem Repo, 14 Merkmale vorher gleich nachher (Eigentümer, Art, Sprache, definer, Volatilität, strict, parallel, leakproof, Kosten, Zeilen, Konfiguration, Rechteliste, Argumente samt Vorgaben, Rückgabe).
  - `grant execute … to authenticated` je Funktion, wie es Abschnitt 5 von `test-migrations.mjs` verlangt. Beide hatten das Recht schon, die Anweisung ändert nichts. Kein Recht an anon oder PUBLIC, kein revoke.
  - Im Kopf: Bestand, Begründung je „gelassen“, Reihenfolge, Abfrage vorher/nachher, Meldungen und Rückweg.
- `supabase/rueckweg/0156_rueckweg.sql` (neu): Stellt beide Funktionen wörtlich wie nach 0146/0122 her, mit denselben Vor- und Selbstprüfungen. Darf zweimal laufen. Bricht ab, wenn eine Funktion fehlt, deshalb immer vor dem Rückweg 0146.
- `docs/grosses-update.md`:
  - Abschnitt 2: Zählung 16 → 17 Migrationen (dreimal). Absatz zur Reihenfolge mit dem Hinweis, dass 0156 nicht im Ablauf von ath-4r3 mitgeprobt ist.
  - Übersicht: neue Zeile 0156 direkt nach 0146. Die Zeile 0146 sagt jetzt beim Rückweg „erst 0156 zurück“. Satz zu 0155 und 0156.
  - Schritt 1: neue Zeile `('0156', …)`. Erwartet jetzt 24 Zeilen, 9 true, 15 false; die false-Liste ist jetzt 0151–0156. Den Absatz zum Stand vom 27.12. habe ich nachgezogen.
  - Tabelle „eine andere der 17“. Schritt 2: „Die dreizehn Migrationen“ und ein Haken für `supabase/migrations/0156_heute_berlin.sql` direkt nach 0146.
  - `schritt-2-struktur`: neue Zeile „0156 heute in Berliner Zeit“, Soll 2; „Jede der 17 Zeilen“ (auch in 2.4). Schritt 4: „alle 24“.
  - 2.6: Ausnahmenliste um 0156 ergänzt, drittes festes Paar „erst 0156_rueckweg, dann 0146_rueckweg“, Zeile 0146 „alter Code, Rückweg 0156“, Tabellenzeile 0156 und ein Satz zu 0155.
  - Neuer Abschnitt „## 0156“ mit den Schritten 0156-A (Abfrage vorher), 0156-B (Einspielen, erwartete Meldungen) und 0156-C (Abfrage nachher, `anon_darf` und `rechte` genau wie vorher) und dem Rückweg.

Bestand „heute“ im Live-Katalog (lokal nach 0155, 27.12.2026; Abfrage `bestand.sql` in der Scratch-Ablage: Funktionen aller Schemata, Regeln, Sichten, Spaltenvorgaben, Prüfbedingungen, Trigger, TimeZone-Einstellungen je Funktion, Rolle und Datenbank):
| Stelle | Ausdruck | Entscheidung |
|---|---|---|
| `public.athlet_belastung` (0146:127) | `log_date <= current_date` | **geändert** (0156) |
| `public.set_player_meta` (0122:98, :101) | `p_birthdate > current_date`, `age(current_date, …)` | **geändert** (0156) |
| 18 Spaltenvorgaben `default current_date` (0001:80/96, 0003:55/69, 0004:11, 0012:12, 0060:15, 0061:14, 0062:17, 0063:14, 0064:15, 0078:39/58/128/155/259/323, 0094:29) | `CURRENT_DATE` | **gelassen**. Kein Schreibweg verlässt sich nach ath-pz7.16 noch darauf. Alle Einfügungen in diese 18 Tabellen in `src/` habe ich durchgesehen (Wegweiser `einfuegen.mjs`, dann von Hand): Jede übergibt das Datum, bis auf `setInjuryPhase` (`src/app/akte/actions.ts:250`, `injury_phases` ohne `phase_date`). Diese Stelle übergibt laut Plan („Änderungen nach der Planprüfung“) ab ath-pz7.16 Backend. Keine Funktion der Datenbank schreibt in diese Tabellen (Katalog: 0 Treffer). |
| 78 Spaltenvorgaben `default now()` | alle `timestamptz` | **gelassen**: ein Zeitpunkt, unabhängig von der Zeitzone |
| `vbg_purge_consent_proof`, `setze_tageswerte_einrichtung` | `now()` | **gelassen**: Zeitpunkte, keine Tage |
| `analytics_load_buckets`, `analytics_player_buckets` | `date_trunc(…, log_date)::date` | **gelassen**: rundet ein gespeichertes Datum, liest die Uhr nicht |
| Regeln (Policies), Sichten, Prüfbedingungen, Trigger | – | keine liest die Uhr (0 Treffer) |
| `age(x)` mit einem Argument, `current_time`, `localtime`, `localtimestamp`, `'today'`, `date_trunc('day', now())` | – | 0 Treffer in `public` |
| Zeitzone fest an Funktion, Rolle oder Datenbank | – | keine (0 Zeilen) |

Why:
- Kriterium 1 („heute“ hat eine Quelle) verlangt, dass die Datenbank denselben Tag nimmt wie die App. Planprüfung, Befund 0146/0122, Klasse b.
- Nur der Ausdruck wird getauscht, damit 0156 nicht nebenbei etwas ändert. Die Selbstprüfung macht das prüfbar, statt es zu behaupten. Die Vorprüfung schützt davor, auf der echten Datenbank eine fremde Fassung zu überschreiben.
- Keine revoke-Anweisung: Vor 0155 hat `set_player_meta` auf der echten Datenbank vermutlich noch Ausführrecht für PUBLIC (0122 hat es nie entzogen). Ein revoke in 0156, das in Schritt 2 vor 0155 läuft, hätte die Sicherung `rechte_sicherung.vor_0155` verfälscht. Deshalb bleiben die Rechte unangetastet, und die Selbstprüfung erzwingt das.
- Platz im Fahrplan: in Schritt 2 direkt nach 0146. 0146 legt die Funktion mit `current_date` an; ein erneutes 0146 macht 0156 rückgängig. So läuft 0156 mit dem Code in derselben Sitzung, und 0155 bleibt die letzte Migration.
- Reihenfolge zum Code: **frei**. Der alte Code ruft `athlet_belastung` nicht auf. Für `set_player_meta` verschiebt sich nur die Stunde nach Mitternacht; die App prüft vorher selbst, jetzt mit dem Berliner Tag.

Interface:
- `public.athlet_belastung(p_player uuid, p_vor date default null, p_anzahl int default 20) returns jsonb`. Signatur, Rückgabe, Rechte und Prüfung (`can_view_player`) bleiben. Neu: „bis heute“ heißt bis zum Berliner Tag. Eine Einheit, die nach Mitternacht mit dem Berliner Datum gespeichert wurde, steht sofort in der Liste.
- `public.set_player_meta(p_player uuid, p_birthdate date, p_set_birthdate boolean, p_height_cm int, p_set_height boolean) returns text` ('ok' | 'denied' | 'birthdate' | 'height'). Unverändert bis auf: „Zukunft“ und Alter rechnen mit dem Berliner Tag.
- Spaltenvorgaben unverändert (Server-Zeitzone). **Für Backend:** Jede Einfügung in die 18 Tabellen muss das Datum selbst übergeben, insbesondere `injury_phases.phase_date` in `setInjuryPhase` (`akte/actions.ts:250`). Sonst gilt nach Mitternacht der UTC-Vortag, und das ist die Lücke aus der Planprüfung.
- Kein neues Objekt, kein neues Recht, keine Typänderung (generierte Typen bleiben).

Evidence (alles lokal, Demodaten, Stack auf 55321/55322; Skripte und Ausgaben in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-b2/storage/`):
- Zeitzone der lokalen Datenbank: `show timezone` → `UTC`.
- Eingespielt mit `supabase migration up` → „Applying migration 0156_heute_berlin.sql … Migrations applied“. Danach direkt per psql: Rückweg, 0156 erneut und 0156 ein drittes Mal (Meldungen: „vorher current_date“, dann „vorher schon Berliner Zeit“, jeweils „0156: heute in Berliner Zeit; Selbstpruefung ohne Abweichung.“). Endstand: 0156 eingespielt.
- Zustand (`zustand.sql`), vor 0156 → nach 0156 → nach dem Rückweg:
  - `athlet_belastung`: `def_md5` b1afb726643026ed50588de03ec0f073 → 276b4f8235ea3a7ce934f22141293f56 → b1afb726643026ed50588de03ec0f073.
  - `set_player_meta`: c6a35bbf7a1fb7731506e77be21b8708 → eb772f80dacedf8d99db8619398d5f31 → c6a35bbf7a1fb7731506e77be21b8708.
  - Alle drei Male gleich: Eigentümer postgres, definer t, Volatilität s bzw. v, `{search_path=public}`, Rechte `{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`. Argumente gleich.
  - Ausführrecht über **alle 30 Rollen** (`has_function_privilege`): je 4 (authenticated, postgres, service_role, supabase_admin), vorher und nachher gleich; anon ohne Recht.
- Definition Zeichen für Zeichen (`vergleiche-def.mjs` über `pg_get_functiondef`):
  - vor 0156 gegen nach 0156, mit zurückgetauschtem Ausdruck: „gleich: Zeichen fuer Zeichen“ (4 398 Zeichen, `current_date` 3 → Berlin 3).
  - Gegenprobe ohne Tausch: „VERSCHIEDEN ab Zeichen 1968“.
  - vor 0156 gegen nach dem Rückweg: „gleich: Zeichen fuer Zeichen“ (4 398 Zeichen). Der Rückweg stellt also Byte für Byte her.
  - nach 0156 gegen nach erneutem 0156: gleich.
- Zeitnachweis (`zeitprobe.mjs`, Ausgabe `zeitprobe-ausgabe.txt`; jede Abfrage in einer zurückgerollten Transaktion). Die Uhr ist nicht verstellt: Kopien der Live-Definitionen im Schema `probe_0156` ersetzen `current_date` (alt) bzw. `now()` (neu) durch einen festen `timestamptz`.
  - Ausdruck, Sitzung UTC (alt) gegen Berliner Tag (neu):
    - Winter 00:30 (27.12. 23:30Z): alt 2026-12-27, neu 2026-12-28.
    - Sommer 00:30 (14.07. 22:30Z): alt 2026-07-14, neu 2026-07-15.
    - Sommer 01:30: alt 2026-07-14, neu 2026-07-15.
    - Winter und Sommer 23:30 sowie 12:00: alt = neu = Berliner Tag.
    - In einer Sitzung mit `Europe/Berlin` geben beide in allen 7 Fällen den Berliner Tag. Die Abweichung hängt also an der Zeitzone der Datenbank, die neue Fassung nicht.
  - `athlet_belastung` als Athlet P, mit einer Einheit am Berliner Tag (eingefügt, zurückgerollt):
    - Winter 00:30: alt „Tag fehlt“ (jüngster Tag 2026-12-26), neu „Tag drin“ (2026-12-28).
    - Sommer 00:30 und 01:30: alt fehlt, neu drin.
    - 23:30 und 12:00: beide drin.
  - `set_player_meta` als Athletiktrainer, Geburtsdatum genau 8 Jahre vor dem Berliner Tag:
    - Winter 00:30 (2018-12-28): alt `birthdate`, neu `ok`.
    - Sommer 00:30 und 01:30 (2018-07-15): alt `birthdate`, neu `ok`.
    - 23:30 und 12:00: beide `ok`.
    - Grenzfall Geburtsdatum = Berliner Tag um 00:30: beide `birthdate`.
  - Mittag (12:00 Winter und Sommer, je eine Einheit am Tag, am Tag −5 und am Tag +1), **alt und neu je Rolle gleich**. Bei `athlet_belastung` heißt gleich: dieselbe Antwort, alt und neu in derselben Transaktion verglichen.
    - Athlet P selbst: Winter 20 Einträge, 19 Tage, jüngster 2026-12-28, Tag +1 fehlt; Sommer 2 Einträge, jüngster 2026-07-15. `set_player_meta`: `denied`, nichts geschrieben.
    - Athletiktrainer, Trainer und Physio der Mannschaft und Admin: dieselben Einträge. `set_player_meta`: `ok`, geschrieben.
    - Athlet Q derselben Mannschaft, Q als angenommener Freund, Athlet F einer anderen Mannschaft, service_role: `[]` bzw. `denied`, nichts geschrieben.
    - anon: kein Recht.
  - Erster Lauf mit „VERSCHIEDEN“ bei Rollen mit Einträgen: Das war ein Fehler im Messaufbau. Die eingefügten Zeilen bekamen je Transaktion eine neue zufällige id, und die steht im Schlüssel `'m:'||id`. Danach habe ich alt und neu in derselben Transaktion verglichen: „alle Erwartungen erfuellt“.
- Echte Funktionen nach 0156, zurückgerollt: `athlet_belastung` als P → 18 Einträge; `set_player_meta` als Athletiktrainer → `ok`; anon → „permission denied for function athlet_belastung“.
- Selbsttest der Vor- und Selbstprüfungen (`selbsttest-0156.mjs`, Ausgabe `selbsttest-ausgabe.txt`, am Stand der Dateien wie abgegeben): **16 von 16 Fällen wie erwartet**, jeder mit der Meldung geprüft, nicht nur mit dem Exitcode.
  - Heile Fälle: 0156 heil, zweimal, sowie vor 0155 mit PUBLIC/anon-Ausführrecht auf `set_player_meta` (Selbstprüfung ohne Abweichung, Rechte bleiben).
  - 0156 bricht mit der passenden Meldung ab bei: fehlender Funktion, fremdem Live-Rumpf, abweichendem Datei-Rumpf, einem übrig gebliebenen `current_date`, geänderter Volatilität, zusätzlichem Recht an anon und geändertem `search_path`.
  - Rückweg: heil und zweimal laufen durch. Er bricht ab bei fehlender Funktion, fremdem Live-Rumpf, abweichendem Datei-Rumpf und übrig gebliebenem Berliner Ausdruck.
  - Im ersten Lauf war ein Fall rot, weil das Testskript in einem JS-Ersatztext `$$` zu `$` machte. Das Skript ist korrigiert, an der Migration lag es nicht.
- HGs Abfrage (Kopf von 0156 und Schritt 0156-A, `hg-abfrage.sql`) nach 0156: je `liest_current_date f | liest_berlin t | rumpf_wie_im_repo t | authenticated_darf t | anon_darf f`, Rechte wie oben. Für „vorher“: Die md5-Werte 980ed319… und 9dd5cf12… sind aus dem Rumpf vor 0156 gerechnet.
- `node scripts/test-migrations.mjs` → „OK – 456 Pruefungen gruen (156 Migrationen)“. Gegenproben:
  - Fahrplan-Kopie ohne die Zeile 0156 (`FAHRPLAN=…/fahrplan-ohne-0156.md`) → „0156_heute_berlin.sql steht weder in der Marke … noch in der Übersicht“, 1 FAIL.
  - grant-Zeile von `athlet_belastung` vorübergehend entfernt → „Funktion public.athlet_belastung ohne grant execute in derselben Datei“, 1 FAIL. Danach mit Edit wiederhergestellt, wieder 456 grün.
- `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` → „OK – 115 Proben“; anon-Proben alle „abgewehrt“.
- `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs` → durchgelaufen; „Q0.4 Fingerabdruck gleich – alle Konstruktionen zurueckgerollt“, Fingerabdruck der Rechte vorher = nachher. Die Zeilen Q2.1/Q2.2 (nicht deklarierte Tabellen und Spalten wie `physio_availability_rules`) betreffen Tabellen, die 0156 nicht anfasst. Gegen einen Lauf vor 0156 habe ich sie nicht verglichen.
- Nicht gelaufen: `check.mjs` (macht laut Auftrag der Lead), `next build`, Gerät. Kein `supabase db reset`.

Antworten auf die Fragen des Auftrags:
- **Muss 0155 nach 0156 noch einmal laufen?** Nein. 0156 gibt anon und PUBLIC nichts und nimmt niemandem etwas. CREATE OR REPLACE behält die Rechteliste, und die Selbstprüfung bricht ab, wenn sie sich ändert (Gegenprobe „Recht an anon dazu“ → Abbruch). Gemessen: Rechteliste und Ausführrecht aller 30 Rollen vorher = nachher, `angriffe.mjs` anon-Proben abgewehrt. Das gilt auch für ein erneutes 0156 und für den Rückweg. Im Fahrplan läuft 0156 ohnehin vor 0155; `test-migrations` Abschnitt 5 a/b ist grün.
- **Reihenfolge:** nach 0146, zum Code frei. Nach jedem erneuten 0146 oder 0122 noch einmal. Rückweg 0156 vor Rückweg 0146.

Questions raised:
- Keine an den Lead offen. Datenschutz: Die Ausgaben zeigen nur Kennungen von Demokonten, Tage, Zähler und md5. Ein Zwischenlauf von `zeitprobe.mjs` hat einmal das synthetische Geburtsdatum und die Größe des Demo-Athleten P in meine Sitzung ausgegeben (Demodaten, keine echte Person). Danach habe ich das Skript auf „geschrieben/unveraendert“ umgestellt; in den gespeicherten Ausgaben steht es nicht.
- Für critical und Backend: `scripts/test-fortschritt.mjs:368-386` prüft den Text von **0146** (Quellen, Filter). Seit 0156 ist die Live-Fassung von `athlet_belastung` die in 0156. Der Rumpf ist bis auf den Ausdruck gleich, die Prüfungen würden auch an 0156 bestehen. Sie prüfen aber nicht die letzte Fassung. Vorschlag: Befund Klasse h (Robustheit des Tests), Dateien `scripts/test-fortschritt.mjs`. Nicht gebaut, weil das Testskript zu Backends Modul gehört.
- Vermutung, ich kann sie nicht prüfen: Die echte Datenbank läuft in UTC. Diese Abfrage bestätigt oder widerlegt sie: `show timezone;` (steht in Schritt 0156-A). Bei `Europe/Berlin` ändert 0156 im Verhalten nichts.

Blockers: keine.

Blocked tool calls:
- `grep -n -E "55322|PGPASS|…|psql" scripts/datenschutz/pruefe.mjs scripts/stack-env.sh scripts/sicherheit/angriffe.mjs` (gesucht, wie die Skripte die lokale Datenbank erreichen) → kein Abbruch, aber die Ausgabe enthielt einen Zugangswert (Verbindungs-URL mit Passwort, aus `angriffe.mjs`); der Secret-Guard hat es nach dem Aufruf gemeldet → nicht wiederholt, nicht verwendet. Weiter mit `docker exec supabase_db_athlenergy psql -U postgres` wie in `pruefe.mjs`, ohne Passwort.
- Sonst keine.

Hinterlassen:
- Lokale Datenbank: 0156 eingespielt (Endstand nach dem dritten Lauf, Berliner Zeit). Alle Proben und Selbsttests zurückgerollt, Fingerabdruck von `pruefe.mjs` gleich.
- Im Worktree: `supabase/migrations/0156_heute_berlin.sql`, `supabase/rueckweg/0156_rueckweg.sql`, `docs/grosses-update.md` (115 Zeilen dazu, 24 weg); nichts committet.
- Scratch-Ablage (vom Lead zu übernehmen oder zu verwerfen): `bestand.sql`, `einfuegen.mjs`, `zustand.sql`, `hg-abfrage.sql`, `selbsttest-0156.mjs`, `selbsttest-ausgabe.txt`, `zeitprobe.mjs`, `zeitprobe-ausgabe.txt`, `vergleiche-def.mjs`, `def-vor-0156.sql`, `def-nach-0156.sql`, `def-nach-0156-erneut.sql`, `def-nach-rueckweg.sql`, `fahrplan-ohne-0156.mjs`, `fahrplan-ohne-0156.md`, dieser Bericht.
- Kein Server oder Prozess läuft.

Vorgeschlagen für Beads (der Lead entscheidet): ein Befund h zu `scripts/test-fortschritt.mjs`, wie oben. Group-Vorschlag `group:tests-migrationstext`, Size S.


## Backend report — ath-pz7.16

Did:

**Schritt 0** (vom Lead als e390ebc committet): `scripts/test-belegung.mjs` erwartet 25 statt 22 Runden, jetzt hergeleitet (3 + 2 × 3 + 16) und je Tabelle gezählt (`[3, 6, 16]`). Den Kommentar in `src/lib/blocks/belegung.ts` habe ich angepasst.

**Punkt 1 – „heute“ in Berliner Zeit (B-86)**
- `src/lib/format.ts`: Es gibt jetzt eine Antwort auf „welcher Tag ist heute“: `heuteBerlin(jetzt = new Date())`. Dazu kommt `jetztBerlin(jetzt)` mit `{ datum, minuten, uhrzeit }` für die Wanduhr. `todayISO` und `isToday` rufen jetzt `heuteBerlin`. Wo eine Schnittstelle ein Date braucht, gilt `parseDate(heuteBerlin())`: lokale Mitternacht des Berliner Tags, also keine zweite Verschiebung durch `dateKey`.
- In meinen Dateien sind alle vier alten Formen umgestellt: `dateKey(new Date())`, `.toISOString().slice(0,10)`/`.split("T")[0]`, `todayISO` und Vorgaben `= new Date()`.
  - lib: `auth`, `week` (2×), `rollingPlan`, `plans/activePlan` (2×), `plans/loadActivePlan`, `briefing/verdict`, `briefing/load` (Alter über `alterAm`), `cockpit`, `cycleWellness`, `cyclePhaseInsights`, `cycleFlags`, `cycleFlagsServer`, `blocks/blockMonitoring`, `training/fortschrittLaden`, `hub`, `monitoringTeam` (`dailyTrend` bekommt den Tag übergeben), `analytics/load`, `tracker/weekBoard` (`mondayOf`), `sessionStats` (die Parameter sind jetzt Berliner Datumstexte), `trainingDay`.
  - Aktionen: `admin/blocks`, `admin/plans`, `admin/templates`, `admin/progress/diagnostics-actions`, `admin/monitoring/export-actions`, `admin/progress/vbg/export-actions` und `consent-actions` (Alter über `alterAm`), `physio/termine`, `training/acwr`, `training/hrv`, `training/wellness/tages-actions`, `akte/actions`.
  - Zwei Zeitstempel in PDFs (`admin/progress/export-actions`, `report-actions`) nennen jetzt die Zeitzone Europe/Berlin.
- Uhrzeit: `src/lib/physio/slots.ts` (`buildSlots`) rechnet mit der Berliner Wanduhr (`jetztBerlin`).
- Spaltenvorgabe `current_date`: Mein Abgleich der Inserts mit den Migrationen findet nur `injury_phases.phase_date` in `akte/actions.ts` (`setInjuryPhase`) ohne übergebenes Datum. Dort steht jetzt `heuteBerlin()`, dasselbe wie für `date_closed`.
- `src/lib/vbgConsent.ts`: `isAdult` nimmt den Berliner Tag aus `heuteBerlin(at)`. Die Vorgabe `at: Date = new Date()` bleibt, weil sie ein Zeitstempel ist (Ablauf des Links).
- Neu: `scripts/test-heute-berlin.mjs`. Er prüft feste UTC-Zeitpunkte, die Berliner Wanduhr, die Sommerzeitregel über alle halben Stunden 2020–2030 (192 864 Zeitpunkte, nachgezählt), ob die Fälle die alte und die neue Fassung trennen, und er enthält den Sperrtest. Der Sperrtest arbeitet ohne Kommentare (TS-Scanner) und sucht fünf Formen: A `dateKey(new Date())`, B `toISOString().slice(0, 10)`, C `toISOString().split("T")[0]`, D Parametervorgabe `= new Date()`, E `new Date().getX()`. Die Ausnahmen sind eine Ratsche mit Grund: Eine Ausnahme ohne Treffer ist rot. Mit Grund ausgenommen sind die Vorgaben in `format.ts` und `vbgConsent.ts` (Zeitstempel) und das Copyright-Jahr in `login/page.tsx`. Die 42 Frontend-Stellen stehen dort als „offen: Frontend-Durchgang ath-pz7.16“.

**Punkt 4 – Datum der Einheit (B-69)**
- Neu: `src/lib/training/einheitDatum.ts` mit drei Funktionen.
  - `istKalenderdatum` prüft auf ein echtes Datum per Round-Trip über `kalender.addDays`.
  - `datumDerEinheit({ plan, tag, heute })`: Im Wochentags-Plan ist das Datum genau `dateForDay`, im Einheiten-Plan `logged_date ?? heute`.
  - `pruefeDatumDerEinheit({ plan, tag, heute, logDate, wer })`:
    - ungültiges Datum → abgelehnt;
    - Wochentags-Plan → nur genau `dateForDay`, für Athlet und Betreuer;
    - Einheiten-Plan → höchstens heute;
    - `startAb` gilt nur für den Athleten, Betreuer bleiben frei (HG 06.12.2026).
- `src/lib/trainingDay.ts` (Seite) und `coreSave` in `src/app/training/actions.ts` (Prüfung) rufen dieselbe Regel.
- `coreSave` liest Tag, Plan und Slots in einer Runde, prüft alles vor dem ersten Schreiben und setzt `logged_date` ohne die frühere Nachlesung des Tages. `saveDayLogs` gibt `wer: "athlet"` mit, `saveDayLogsForPlayer` gibt `wer: "betreuer"` mit und prüft zusätzlich `darfAthlet`.
- Beide Aufrufer, `training/[dayId]` und `admin/live/[dayId]` (beide über `TrainingDayView`), nehmen `logDate` aus `buildTrainingDay` und damit aus derselben Regel.

**Punkt 2 – Sätze unter der gemachten Übung (B-76)**
- `coreSave` hält die gemachte Übung als Wahl des Slots fest, wenn sie eine Alternative des Slots ist und von „Slot-Wahl, sonst Plan-Übung“ abweicht. Die Regel steht rein in `src/lib/training/uebungswahl.ts` → `wahlNachEintrag`. Geschrieben wird über `waehleUebung` (`lib/training/e1rmNachTausch`), wie bei jeder Wahl, und vor den Sätzen.
- Neu: `src/lib/training/saetzeJeUebung.ts`.
  - Reine Zuordnung: `slotsJeGemachterUebung` ruft `rueckblick.gemachteUebung`; `ordneSaetzeZu` nimmt nur Sätze des Spielers, entdoppelt nach (Slot, Tag, Satz) und sortiert.
  - Lader `ladeSaetzeJeUebung(supabase, spielerId, uebungen)` in zwei Runden.
    - Runde 1, gleichzeitig: Slots der Pläne des Spielers mit einer Plan-Übung der Liste, Wahlen des Spielers mit einer Übung der Liste, e1RM-Verlauf.
    - Runde 2: `selectIn(training_logs, …, "training_exercise_id", slotIds, ["training_exercise_id","log_date","set_nr"])`.
    - Jeder Fehler wirft.
  - `uebungenMitE1rm` liefert die Auswahlliste, weiter aus `estimated_1rm`, aber geblättert.
- `src/app/admin/progress/export-actions.ts` nutzt den Lader. Statt 2 Abfragen je Übung nacheinander sind es 2 Runden für alle Übungen. Neu ist außerdem die Prüfung `darfAthlet`; bei Fehlen wirft die Aktion. Der Knopf zeigt bei einer abgewiesenen Antwort schon seinen Fehlertext (`PdfExportButton`, `allSettled`).

**ath-9ys – Blättern über einen eindeutigen Schlüssel**
- Neu: `src/lib/diagnostics/laden.ts` mit `alleDiagnostik(supabase)`. Es blättert über `id` mit `selectAll` und sortiert danach nach Testtag (bei gleichem Tag nach `id`, rein: `nachTesttag`).
- `report-actions.ts` nutzt es. Neu ist dort auch `darfAthlet`; ohne Recht antwortet die Aktion `null`, wie bei einem unbekannten Athleten.
- Für `page.tsx` steht der Helfer bereit (Frontend-Liste unten).
- Dieselbe Form an anderen Stellen: Ich habe alle 53 Aufrufe von `selectIn`/`selectInBetween` (22 + 31, per TS-AST gezählt) und alle 3 von `selectAll` mit ihrer Sortierung aufgelistet und gegen die Unique-Constraints der Migrationen geprüft. Nicht eindeutig sortiert waren nur die beiden `diagnostics`-Stellen in `admin/progress`. `load_entries` mit `(player_id, entry_date, session_no)` ist eindeutig, weil beide Stellen auf einen einzigen `parameter_key` filtern (Constraint 0152: `player_id, entry_date, session_no, parameter_key`).

**Punkt 3 – 0 ist kein Bestwert (B-101)**
- `src/lib/diagnostics.ts` → `gueltigerMesswert(v)`: Gültig ist nur ein endlicher Wert > 0, auch eine Zahl als Text. Den Grund je Rohspalte nennt der Kopfkommentar: Zeit, Höhe, Masse, Länge oder Geschwindigkeit, also nie ≤ 0.
- `eur`, `codDeficit`, `vift`, `mas` und `vo2max` rechnen nur aus gültigen Eingängen. `cod` behält jedes Vorzeichen.
- `compare.valueOf` ruft die Funktion; `bestDiagTest` und `bestDiagValue` geben ohne gültigen Wert `null`. `fortschritt.letzterTest` und `freunde/vergleich.wert` rufen dieselbe Funktion.

**Punkt 5 – B-84**: `admin/monitoring/export-actions.ts` ruft `loadData.tagesRpe(d)`. Die beiden Seiten gehören dem Frontend (Liste unten).

**Punkt 6 – Vorher/Nachher**
- Skript: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716/backend/vorher-nachher.mjs`.
- Ausgabe unter `TZ=UTC`: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716/backend/vorher-nachher.md`.
- „Alt“ ist `src/lib` aus `git show HEAD` (e390ebc), „neu“ der Arbeitsstand; die Eingaben sind fest.
- Die Ausgabe zeigt diese Zahlen:
  - Heute: 6 von 8 Zeitpunkten nachts gaben den Vortag.
  - Physio Mi 14:40: alt 4 Slots, neu 2 (14:00 und 14:30 hatten schon begonnen). Mi 00:30: alt zusätzlich der vergangene Di-Termin 23:00.
  - VBG, geboren 29.07.2008, am 29.07.2026 00:30: alt „nein“, neu „ja“.
  - Bestwerte:

    | Fall | alt | neu |
    |---|---|---|
    | Sprint 4,30 s, dann 0 | 0 | 4,3 |
    | COD, dann L-Run 0 | −4,3 | 0,7 |
    | echtes negatives COD | −0,2 | −0,2 |
    | VO2max, dann Gewicht 0 | 55,1 | 52,2 |
    | Gewicht, neuester Test 0 | 0 | 81,2 |
    | CMJ nur 0 | 0 | — |

  - Kader von vier, Sprint 30 m: A stand mit einer 0 im 88. Perzentil, B (der wirklich Schnellste) im 63. Neu: A 63, B 88.
  - Datum: 9 Wege. Neu abgelehnt sind der falsche Tag im Wochentags-Plan (Athlet und Betreuer), ein Datum in der Zukunft im Einheiten-Plan (auch Betreuer) und 2026-02-30.
  - Sätze: Die Chestpress-Sätze aus Slot s2 standen alt unter Bankdrücken, neu unter Chestpress. Altdaten aus dem Verlauf (s4) bleiben unter Bankdrücken.

**Neue und erweiterte Tests**
- `scripts/test-heute-berlin.mjs`: 44 Prüfungen
- `scripts/test-einheit-datum.mjs`: 75 Prüfungen, 5 Gegenproben. Er prüft die Regeln und die echte Aktionsdatei gegen eine Attrappe: jeder Weg, „nichts geschrieben“ vor jeder Ablehnung, Wahl vor den Sätzen, `darfAthlet`.
- `scripts/test-saetze-je-uebung.mjs`: 33 Prüfungen, 8 Gegenproben, alle Fälle der Planprüfung, dazu Blättern über 2 345 Slots und Fehler, die geworfen werden.
- `scripts/test-bestwert.mjs`: 45 Prüfungen, 8 Gegenproben, mit Kader-Perzentil und ath-9ys.
- `scripts/test-uebungswahl.mjs`: +7 Fälle für `wahlNachEintrag`, jetzt 18.
- `scripts/test-physio-slots.mjs`: +2 Fälle, Zeitpunkte nur in UTC.
- `scripts/test-vbg-consent.mjs`: +2 Fälle, die Zahl wird gezählt statt fest geschrieben, 24.

Why:
- **Eine Antwort je Frage:**
  - „heute“ → `heuteBerlin`;
  - „welches Datum hat die Einheit“ → `datumDerEinheit` für Seite und Prüfung;
  - „welche Übung wurde gemacht“ → weiter `gemachteUebung`, jetzt auch in Seite und Export;
  - „ist das eine Messung“ → `gueltigerMesswert`, das die drei bisherigen Platzhalterregeln (`letzterTest`, `vergleich.wert`, keine in `compare`) ersetzt.
- **Wahl über `waehleUebung`:** Mein erster Entwurf schrieb die Wahl in `coreSave` mit einem eigenen Upsert. `test-e1rm-tausch` wurde rot („nur lib/training/e1rmNachTausch aendert Uebung oder Wahl“), und zu Recht: Ein Wechsel der Wahl muss den gespeicherten Maximalwert früherer Sätze im Slot mitnehmen. Jetzt geht der Weg über `waehleUebung`. Im Normalfall (noch kein Satz im Slot) kostet das je geänderter Wahl zwei Lesungen und einen Upsert, nacheinander; meist ist es keine oder eine Wahl.
- **Rechte in den Aktionen:** `getProgressExport` und `getDiagnosticReport` prüften nur die Rolle. Weil beide in diesem Diff stehen, prüfen sie jetzt auch die Mannschaft (Fehlerfamilie „Oberfläche mit Sperre verwechselt“).
- **Migration 0156 (storage):** Mein Code ruft keine der Datenbankfunktionen aus 0146/0122. Er rechnet „heute“ in TypeScript und läuft vor wie nach 0156.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0 (zuletzt nach der Umstellung auf `waehleUebung`).
- `node scripts/check.mjs -q` → `GRUEN – tsc und 123 Testskripte (191.9 s)`.
- `TZ=UTC node scripts/check.mjs -q` → `GRUEN – tsc und 123 Testskripte (215.7 s)`. Vorher war derselbe Lauf rot: `test-e1rm-tausch.mjs … FAIL nur lib/training/e1rmNachTausch aendert Uebung oder Wahl / erwartet [] erhalten ["/src/app/training/actions.ts"]`. Behoben siehe oben, danach `OK – 132 Pruefungen gruen.`
- Nach beiden Gesamtläufen habe ich nur noch `scripts/test-bestwert.mjs` geändert (ath-9ys-Fälle ergänzt): `node scripts/test-bestwert.mjs` und `TZ=UTC …` → `bestwert: 45 Prüfungen bestanden (davon 8 Gegenproben).`
- Die geänderten Tests in beiden Zeitzonen, jeweils grün:
  - `heute-berlin: 44 Prüfungen bestanden (TZ=UTC|Europe/Berlin); offen für den Frontend-Durchgang: 42 Stellen.`
  - `einheit-datum: 75 Prüfungen bestanden (TZ=UTC|Europe/Berlin).`
  - `physio-slots: alle Tests OK`
  - `vbg-consent: 24 Tests OK`
  - `saetze-je-uebung: 33 Prüfungen bestanden (davon 8 Gegenproben).`
  - `18 Tests bestanden.` (uebungswahl)
- Gegenprobe mit der alten Fassung (`HEUTE_ALT=1 TZ=UTC node scripts/test-heute-berlin.mjs`), Exit 1, rot genau an den Nachtfällen. Die erste rote Zeile:
  ```
  FAIL heuteBerlin Winter 00:00
    erwartet "2026-12-28"  erhalten "2026-12-27"
  ```
  Rot sind auch Winter 00:30, Sommer 00:30 und 01:30, 29.03. 00:30, 25.10. 00:30 und 01:30, Neujahr 00:30, außerdem der Lauf über 2020–2030 mit 12 740 abweichenden halben Stunden. Zusammen: `heute-berlin: 9 von 24 Prüfungen fehlgeschlagen (TZ=UTC, HEUTE_ALT).` Unter `TZ=Europe/Berlin` bleibt die alte Fassung grün; das ist der Grund, warum B-86 lokal und in CI nie auffiel, und der Test prüft genau das.
- Rote Testläufe unterwegs und ihre Ursache:
  - VO2max-Erwartung im Kopf gerechnet (50,5); Node sagt 52,2164, Erwartung korrigiert.
  - Zwei Verschachtelungsfehler in meinen Erwartungen.
  - Meine Testhülle verglich mit `tmpdir()`, macOS meldet aber `/private/var`; dadurch griffen Gegenproben nicht. Behoben mit `realpath`, danach wurden sie rot wie verlangt.
- Nicht gelaufen: `next build`, device, Ladezeit (`scripts/ladezeit/zaehle.mjs` ist Sache von critical). Die lokale Datenbank habe ich nicht angefasst.

**Für den Frontend-Durchgang – welche Stelle was rufen soll**
1. `src/app/admin/progress/page.tsx`
   - :103 → `alleDiagnostik(supabase)` aus `@/lib/diagnostics/laden` statt `selectAll(…, { orderBy: "test_date" })`.
   - :564–608 → `uebungenMitE1rm(supabase, playerId)` (Schlüssel = `exerciseIdsWithData`, ersetzt die ungeblätterte `estimated_1rm`-Abfrage) und `ladeSaetzeJeUebung(supabase, playerId, selectedExercises)`:
     - `series` aus `verlauf`;
     - `rows` aus `saetze`, mit `exNameMap.get(s.exerciseId)`, `date`, `set_nr`, `weight`, `reps`, `rpe`.
     - Die Sätze kommen nach Tag, Liste, Satz sortiert.
   - :611–629 → `today = parseDate(heuteBerlin())` statt `new Date()`; `acwrStichtag(today)` bleibt.
2. `admin/monitoring/datenpunkte/page.tsx:90-91` und `admin/monitoring/acwr/page.tsx:89-90` → `tagesRpe(d)` aus `@/lib/loadData` (B-84).
3. `src/app/training/[dayId]/page.tsx:48` → `startAb(data.logDate, heuteBerlin())`.
4. `src/app/training/page.tsx`: `:74` → `jetztBerlin().uhrzeit` bzw. `.minuten`; `:42` getDay → Wochentag aus `heuteBerlin()`; die drei `dateKey(new Date())` → `heuteBerlin()`.
5. Alle übrigen Stellen der Ausnahmeliste in `scripts/test-heute-berlin.mjs` (Abschnitt „Frontend“, 42 Stellen):
   - `dateKey(new Date())` → `heuteBerlin()`;
   - `new Date().toISOString().slice(0,10)` → `heuteBerlin()`;
   - eine andere `toISOString().slice(0,10)` auf einem lokalen Datum → `dateKey(d)` oder `kalender.addDays`.

   Nach jeder Stelle die Zeile dort streichen; eine Ausnahme ohne Treffer ist rot.
6. Seiten mit eigenem `today` für ACWR → `parseDate(heuteBerlin())`:
   - `admin/progress/page.tsx:629`
   - `admin/monitoring/acwr/page.tsx:62-70`
   - `hub/mannschaft/[teamId]/kader/page.tsx:74-85`
   - `training/acwr/daten.ts:28`: `new Date(Date.now()-28*86400000)` → `addDays(heuteBerlin(), -28)`
7. `admin/progress/vbg/page.tsx:101`: Alter über 365,2425 Tage → `alterAm({ geburtsdatum, am: heuteBerlin() })`.
8. `einwilligung/[token]/beleg/route.ts:107`: `toLocaleString("de-DE")` ohne Zeitzone → `{ timeZone: "Europe/Berlin" }`.
9. `components/training/fortschritt/FortschrittAnsicht.tsx:64` (getFullYear) → Jahr aus `heuteBerlin()`.

**Zeilen für ARCHITEKTUR.md (docs)**
- „Welcher Tag ist heute?“ → `lib/format.heuteBerlin` (Uhrzeit: `jetztBerlin`).
- „Unter welchem Datum steht eine Einheit / darf sie gespeichert werden?“ → `lib/training/einheitDatum` (`datumDerEinheit`, `pruefeDatumDerEinheit`).
- „Sätze eines Spielers je gemachter Übung (Betreuer-Fortschritt, PDF)“ → `lib/training/saetzeJeUebung`.
- „Ist ein Diagnostikwert eine Messung?“ → `lib/diagnostics.gueltigerMesswert`.
- „Alle Diagnostikzeilen (geblättert)“ → `lib/diagnostics/laden.alleDiagnostik`.
- „Welche Wahl beim Speichern festhalten?“ → `lib/training/uebungswahl.wahlNachEintrag`.

Questions raised:
- **Zählabfragen für HG** (echte Datenbank). Was sie dort zeigen, ist eine Vermutung, die ich nicht prüfen kann; die Abfragen bestätigen oder widerlegen sie. Sie ändern nichts und haben keine Platzhalter. Lokal habe ich sie nicht laufen lassen (die lokale DB gehört storage).
  - B-76, Sätze unter der falschen Übung, die neu richtig stehen (eigene Wahl ≠ Plan-Übung):
    ```sql
    select count(*) as saetze, count(distinct tl.player_id) as athleten
    from training_logs tl
    join training_exercises te on te.id = tl.training_exercise_id
    join exercise_selections es on es.training_exercise_id = te.id and es.player_id = tl.player_id
    where es.exercise_id <> te.exercise_id;
    ```
  - B-76, Altdaten, die auch neu unter der Plan-Übung bleiben. Das ist eine obere Schranke: Der e1RM der Alternative kann auch aus einem anderen Slot desselben Tages stammen.
    ```sql
    select count(distinct (tl.training_exercise_id, tl.log_date)) as einheiten
    from training_logs tl
    join training_exercise_alternatives tea on tea.training_exercise_id = tl.training_exercise_id
    join estimated_1rm e on e.player_id = tl.player_id and e.log_date = tl.log_date and e.exercise_id = tea.exercise_id
    left join exercise_selections es on es.training_exercise_id = tl.training_exercise_id and es.player_id = tl.player_id
    where es.training_exercise_id is null;
    ```
  - B-101, Diagnostikzeilen mit Platzhalter ≤ 0 je Spalte. Die COD-Spalten aus 0150 sind hier nicht dabei.
    ```sql
    select count(*) filter (where sprint_30 <= 0) as sprint_30, count(*) filter (where lrun <= 0) as lrun,
           count(*) filter (where weight <= 0) as weight, count(*) filter (where height <= 0) as height,
           count(*) filter (where cmj <= 0) as cmj, count(*) filter (where sj <= 0) as sj, count(*) filter (where vift <= 0) as vift,
           count(*) filter (where sprint_5 <= 0 or sprint_10 <= 0 or sprint_15 <= 0 or sprint_20 <= 0 or sprint_25 <= 0) as splits
    from diagnostics;
    ```
- **Datenschutz (Art. 9, Minderjährige):** `isAdult` gab nachts vor dem 18. Geburtstag „minderjährig“. Neu entscheidet der Berliner Tag (Tabelle VBG). Das betrifft, ob eine VBG-Einwilligung ohne Eltern möglich ist; zur Kenntnis für critical.
- **Zweite Antwort auf „wie blättern“:** `selectIn`/`selectAll` nehmen keinen Filter über eine eingebettete Tabelle. Deshalb blättert `saetzeJeUebung` mit einer eigenen kleinen Schleife (`alleSeiten`: Sortierung über den Schlüssel, Fehler werfen, Ende an der ersten nicht vollen Seite). Vorschlag: storage gibt `selectIn` einen `eq`-Parameter wie `selectInBetween`, dann fällt die Schleife weg (Befund, Klasse h).

Blockers: none

Befunde (zum Festhalten durch den Lead; ich schreibe keine Beads):
- **a?** `setExerciseSelectionForPlayer` (`training/actions.ts:73`) prüft `darfAthlet` nicht. critical hat das in der Planprüfung schon genannt. Nicht in meinem Auftrag, also nicht geändert.
- **h** `bookSlot` (`physio/termine/actions.ts`) prüft nicht, ob ein Slot schon vorbei ist.
- **h** `coreSave` nimmt eine `exercise_id`, die kein Kandidat des Slots ist (e1RM unter beliebiger Übung). `wahlNachEintrag` hält dafür keine Wahl fest; der e1RM wird aber geschrieben.
- **h** `vbgConsent.isAdult` rechnet das Alter selbst statt über `alterAm` (zweite Antwort).
- **h** `rehab_test_results.test_date` (`akte/actions.ts`) wird ungeprüft übernommen.
- **h** `sessionStats` liest ohne `selectIn`/Riegel; `teamAttendance` hat keinen Aufrufer (tot).
- **h** `report-actions.ts` liest `profiles` (role player) ohne Blättern; ab 1 000 Spielern fehlen still welche.
- **h** `alleSeiten` in `saetzeJeUebung` (siehe Questions).

Blocked tool calls: none


### Review, Runde 1, Teil A (an 632f1bd)

## Critical review — ath-pz7.16 (Teil A: Server und Datenbank)
Reviewing: diff `e390ebc...632f1bd` at 632f1bd, depth standard, round 1
Verdict: concerns

Kurz: „Heute“, Zugang, Datumsregel, Bestwert, Rollenprüfungen und 0156 halten an den gelisteten Punkten. Zwei Befunde der Klasse a liegen im Speicherweg:
- Wer einen alten Tag korrigiert, kann ihn jetzt ganz auf die falsche Übung umschreiben lassen.
- Eine Slot-Kennung, die nicht zum Tag gehört, schreibt weiter.

Dazu kommt eine Lücke im Sperrtest. Sie lässt zwei Physio-Seiten halb umgestellt.

Findings:

  - src/lib/trainingDay.ts:438-439 mit src/app/training/actions.ts:239-256 (`wahlNachEintrag`, `waehleUebung`)
    Problem: Beim erneuten Öffnen eines schon trainierten Tags stellt die Seite die Übung nach Quelle 2 ein, also nach der jüngsten Wahl aus anderen Wochen, auch wenn an diesem Tag schon Sätze unter der Plan-Übung stehen. Speichert der Athlet dann eine Korrektur, passiert Folgendes:
    - `wahlNachEintrag` hält die Alternative als Wahl des Slots fest.
    - `waehleUebung` verschiebt den e1RM des Tages von der Plan-Übung zur Alternative und entfernt ihn bei der Plan-Übung.
    - `gemachteUebung` ordnet danach auch die Sätze der Alternative zu.

    Vorher stand bei diesem Weg der e1RM doppelt da, die Sätze blieben aber richtig unter der Plan-Übung. Jetzt steht der ganze Tag unter der Übung, die nicht gemacht wurde.
    · Trigger: Woche 1, Slot „Bankdrücken (Alt. Chestpress)“, mit Bankdrücken trainiert, keine Slot-Wahl. In Woche 3 wählt der Athlet Chestpress. Danach öffnet er Woche 1, korrigiert eine Wiederholung und speichert. Probe (rein, dieselben Funktionen):
      - Die Seite zeigt `chestpress`.
      - `wahlNachEintrag` gibt `chestpress`.
      - `umzugAmTag` gibt `[{"exercise_id":"chestpress","wert":93.3},{"exercise_id":"bankdruecken","wert":null}]`.

      Auf /admin/progress und im PDF stehen danach Sätze und e1RM dieses Tages unter Chestpress, bei Bankdrücken fehlt der Tag.
    · Fix: In `buildTrainingDay` gilt für einen Slot, der an `logDate` schon Sätze hat (`logsByTex.has(t.id)`) und keine Slot-Wahl, die Übung, die `gemachteUebung` dafür nennt (die Plan-Übung), statt Quelle 2. Dann stimmt die Anzeige mit Fortschritt und PDF überein, und die Korrektur hält nichts Falsches fest. Altdaten (Alternative aus dem Verlauf ohne Wahl) zeigen dann die Plan-Übung, wie schon in Fortschritt und PDF; das ist die benannte Grenze. Testfall in `test-einheit-datum.mjs` mit einem Satz im Slot am Tag, damit `planeUmzug` nicht leer bleibt. Die Attrappe gibt heute für `training_logs` immer `[]` zurück, deshalb läuft der Umzug in keinem Testfall.
    · Owner: backend
    · Class: a — Jeder Athlet, der nach einem Wechsel auf eine Alternative einen älteren Tag korrigiert, erzeugt Sätze und e1RM unter der falschen Übung, die HG auf /admin/progress und im PDF sieht.
    · In diff: ja

  - src/app/training/actions.ts:239-266 (`coreSave`, Schleife über die Einträge)
    Problem: Die Slots werden jetzt vor dem Schreiben gelesen, gefiltert auf `day_id = dayId`. Ein Eintrag, dessen `training_exercise_id` dort fehlt, wird aber trotzdem geschrieben: Sätze, e1RM, Notiz. Die Zeilenregel `logs_insert` (0016) prüft nur `player_id`, nicht den Slot. Der Auftrag verlangt „a foreign … slot id writes nothing“. Das Verhalten ist älter als der Diff, aber die Prüfung gehört an die Stelle, die der Diff neu baut.
    · Trigger: Attrappe aus `test-einheit-datum.mjs` in meiner Kopie, beides unter TZ=UTC:
      - `saveDayLogs("t-heute", HEUTE, [Eintrag mit Slot "s-fremd"])` (Slot im Plan von Spieler B) → `{"ok":true,"message":"Training gespeichert."}`, geschrieben: `upsert training_logs ["s-fremd","s-fremd"]`, `insert estimated_1rm`, `update training_days`.
      - `saveDayLogs("t-einheit", HEUTE, [Eintrag mit Slot "s-vor3"])` (eigener Wochentags-Tag drei Tage zurück) → gespeichert, Sätze unter 2026-12-27 statt unter dem `dateForDay` jenes Tags. Damit lässt sich die Datumsregel aus B-69 mit einer selbst gebauten Anfrage umgehen.

      Zum fremden Spieler: Die Zeile landet mit `player_id` = A im Slot von B. `buildTrainingDay` liest die Sätze nach Slot und Tag ohne Spielerfilter. Ein Betreuer, der A sehen darf, sieht sie also in der Live-Erfassung als Sätze von B.
    · Fix: Nach `s.lies(slotAntwort, …)` und vor dem ersten Schreiben: `if (entries.some((e) => !slots.has(e.training_exercise_id))) return { ok: false, message: "Nicht gespeichert: Eine Übung gehört nicht zu diesem Trainingstag." };`. Dazu je ein Testfall „fremder Slot“ und „Slot eines anderen eigenen Tags“ in `test-einheit-datum.mjs` mit „nichts geschrieben“ und eine Gegenprobe ohne die Zeile.
    · Owner: backend
    · Class: a — Mit einer selbst gebauten Anfrage an den Endpunkt schreibt ein Athlet Sätze unter ein Datum, das die neue Regel ablehnen soll, und mit einer fremden Slot-Kennung in den Trainingstag eines anderen Athleten. Die fremde Kennung muss er allerdings kennen; lesen kann er sie über die Zeilenregeln nicht.
    · In diff: ja (Funktion und Slot-Lesen neu im Diff; das Verhalten ist älter)

  - scripts/test-heute-berlin.mjs:167-174 (Sperrtest, `FORMEN`) mit src/lib/physio/slots.ts:131, src/app/physio/termine/page.tsx:20-24, src/app/training/physio/page.tsx:18-22, src/app/admin/monitoring/uebersicht/page.tsx:100-103
    Problem: Der Sperrtest kennt die Form „Variable = new Date(), dann `.getFullYear()/.getMonth()/.getDate()/.getDay()`“ nicht. Das ist der Rumpf des alten `todayISO`, und eine Zuweisung ignoriert der Scanner ausdrücklich. Solche Stellen stehen deshalb weder in der Ausnahmeliste noch in der Frontend-Liste, die der Bericht daraus ableitet, und am Ende würde der Test „0 offen“ melden, obwohl sie bleiben.
    Mindestens drei Serverstellen:
    - die beiden `todayKey()` der Physio-Seiten;
    - der Montag in `monitoring/uebersicht` (`now.getDay()`).

    Für Physio ist das jetzt eine halbe Umstellung: `buildSlots` nimmt den Berliner Tag (`jetztBerlin`), die Seiten übergeben `from` in Serverzeit.
    · Trigger: Server in UTC (Vermutung wie in B-86), 00:30 Berliner Zeit. `from` ist dann der Vortag, und `buildSlots` überspringt ihn (`date < nowKey`). Von den 28 Tagen des Fensters bleiben 27; die freien Termine des letzten Tags fehlen bis 1:00/2:00 Uhr, bei Athlet und Physio.
    · Fix: Backend nimmt diese Form in den Sperrtest auf, z. B. eine Zuweisung `= new Date()` im selben Rumpf wie ein `.get(FullYear|Month|Date|Day|Hours)()` auf derselben Variable. Alternativ schreibt Backend die Stellen von Hand in die Ausnahmeliste, mit Zahn: Eine Ausnahme ohne Treffer wird rot. Frontend stellt die Physio-Seiten auf `heuteBerlin()` um. `uebersicht:100-103` geht auf `mondayOf(heuteBerlin())`; zur Datei steht dort nur die eine `dateKey`-Stelle in der Liste. Die Planprüfung hatte `physio/termine/page.tsx:22` und `training/physio/page.tsx:20` schon für die Frontend-Liste genannt.
    · Owner: backend (Test), frontend (Seiten)
    · Class: a — Nach dem Merge sehen Athleten und Physios auf einem UTC-Server jede Nacht zwischen 0:00 und 1:00/2:00 einen Tag freier Termine nicht, sofern der Frontend-Durchgang diese Seiten nicht doch erfasst.
    · In diff: ja (Test und `slots.ts`; die Seiten gehören zu Teil B)

  - scripts/test-heute-berlin.mjs (ganz), ebenso `test-physio-slots.mjs` mit `jetztBerlin`
    Problem: Der Test fängt einen Rückfall von `heuteBerlin` auf die Zeitzone des Prozesses nur unter `TZ=UTC`. `check.mjs` setzt keine Zeitzone, CI läuft in `Europe/Berlin` (`ci.yml:46`), dieser Rechner ebenso. In den Prüfungen, die wirklich laufen, kann der Test diesen Fehler also nicht finden. Der Kopf nennt den Grund selbst, „unter Europe/Berlin … blind“, zieht aber keine Folgerung daraus.
    · Trigger: Mutation in meiner Kopie: `heuteBerlin` gibt wieder die lokalen Datumsteile zurück (der alte Rumpf von `todayISO`).
      - `TZ=Europe/Berlin node scripts/test-heute-berlin.mjs` → „44 Prüfungen bestanden“, Exit 0.
      - `TZ=UTC …` → „17 von 44 Prüfungen fehlgeschlagen“, Exit 1, z. B. `FAIL dateKey(parseDate(heuteBerlin)) Neujahr 00:30 erwartet "2027-01-01" erhalten "2026-12-31"`.
    · Fix: Der Test lässt die festen Fälle zusätzlich in einem Kindprozess mit `TZ=UTC` laufen (`execFileSync(process.execPath, [...], { env: { ...process.env, TZ: "UTC" } })`), oder `check.mjs` startet dieses Skript ein zweites Mal mit `TZ=UTC`. Gegenprobe: dieselbe Mutation muss unter `TZ=Europe/Berlin` rot werden.
    · Owner: backend
    · Class: h — Die Kontrolle könnte stärker sein: Sie bewacht die eigene Änderung, beißt aber nur in einem Lauf, den niemand regelmäßig macht.
    · In diff: ja

  - src/lib/training/uebungswahl.ts:108-109; src/app/training/actions.ts:228-232
    Problem: Der Kopf in `uebungswahl.ts` sagt „Nicht über `waehleUebung`: Dessen Umzug verschöbe Maximalwerte …“. `coreSave` schreibt aber genau über `waehleUebung`, und der Bericht begründet das. Der Kommentar in `coreSave` nennt „zwei Lesungen und ein Upsert je geänderter Wahl“. Tatsächlich sind es drei Lesungen in zwei Runden (Wahl und Slot gleichzeitig, dann die Sätze des Slots in `planeUmzug`) und ein Upsert.
    · Trigger: Lesen der Kommentare gegen den Code.
    · Fix: Den Absatz in `uebungswahl.ts` auf den heutigen Weg umschreiben (über `waehleUebung`, warum, und die Folge aus dem ersten Befund). Den Kommentar in `coreSave` auf „drei Lesungen in zwei Runden, dann ein Upsert“ korrigieren.
    · Owner: backend
    · Class: h — Wortlaut, aber ein Kommentar, der das Gegenteil des Codes sagt, führt den Nächsten zur falschen Änderung.
    · In diff: ja

  - scripts/test-saetze-je-uebung.mjs:182; src/lib/training/saetzeJeUebung.ts:187, :204, :237
    Problem: Zwei Zusagen beobachtet der Test nicht:
    - „Lader: leere Liste fragt nichts“ prüft `db.log.length` der ersten Attrappe. Der Aufruf mit leerer Liste läuft gegen eine neue Attrappe, deren Protokoll niemand ansieht. Die Prüfung wäre auch grün, wenn der Lader bei leerer Liste fragte.
    - Das Blättern verspricht „feste Reihenfolge über den eindeutigen Schlüssel“ (`.order("id")`, `.order("training_exercise_id")`, `.order("log_date").order("id")`). Die Attrappe ignoriert `order`, und keine Gegenprobe nimmt es heraus.
    · Trigger: Lesen. Eine Mutation „`if (uebungen.length === 0) return …` gestrichen“ bliebe bei dieser Prüfung grün; ebenso „`.order("id")` gestrichen“.
    · Fix: Die leere Attrappe in eine Variable legen und deren `log.length` gegen 0 prüfen. `order` je Abfrage protokollieren und gegen den Schlüssel prüfen, mit einer Gegenprobe ohne `.order("id")`.
    · Owner: backend
    · Class: h — Robustheit des Tests in der eigenen Änderung.
    · In diff: ja

  - src/app/admin/progress/report-actions.ts:173-185 (outside the list)
    Problem: Die Liste der Rohwerte des letzten Tests im PDF-Bericht druckt einen Platzhalter 0 als „0 s“ bzw. „0 cm“ (`f(v) = v != null ? …`). Nach B-101 gilt 0 nirgends mehr als Messung, nur hier steht sie noch. Ausgenommen bleiben müssen Temperatur und Druck: Dort ist 0 bzw. unter 0 ein echter Wert.
    · Trigger: letzter Test mit `sprint_30 = 0` → Bericht zeigt „30m: 0 s“.
    · Fix: Für die Messspalten `gueltigerMesswert(v) != null ? … : "—"`, Temperatur und Druck unverändert.
    · Owner: backend
    · Class: h — Anzeige eines Rohwerts im Bericht, keine Rechnung. Ein Leerwert sieht dort aber wie eine Messung aus (Satz 2).
    · In diff: Datei ja, Zeilen nein

Class closed: n/a

Evidence:
- **`lib/format.ts`** (`heuteBerlin`, `jetztBerlin`): `Intl` mit `Europe/Berlin`, `hourCycle: "h23"`.
  - `TZ=UTC node scripts/test-heute-berlin.mjs` → „44 Prüfungen bestanden“, Exit 0.
  - Selbst nachgerechnet: 192 864 halbe Stunden 2020–2030, an 12 740 davon weicht der UTC-Tag vom Berliner Tag ab. Beides stimmt mit den Zahlen im Bericht.
  - Die Fälle trennen an beiden Umstellungstagen (29.03. 00:30, 25.10. 00:30/01:30).
  - Doppelte Verschiebung: Alle 13 Stellen mit `parseDate(heuteBerlin())` in `src/` geben das `Date` an lokale Leser weiter (`dateKey`, `getFullYear/getMonth/getDate`, `setDate`, `acwrStichtag`, `acwrLadebeginn`, `weeksSinceStart`). Keine liest es über `toISOString` oder `getUTC*`. In `lib/` und den Aktionsdateien steht kein `new Date()` mehr, das einen Kalendertag bildet; die übrigen sind Zeitstempel (`vbgConsent` `at`, PDF-Zeitstempel jetzt mit `timeZone`).
- **`lib/auth.ts:46-49`**: `access_until < heuteBerlin()`, streng kleiner. Am letzten Tag gilt also `access_until == today`, nicht gesperrt. Gesperrt wird ab 0:00 Berlin des Folgetags, nicht früher.
- **`einheitDatum.ts`, `coreSave`, ehrliche Wege** gegen den Code geprüft:
  - Nachtragen (Wochentags-Plan, genau `dateForDay`).
  - Nach Mitternacht gespeichert: Beim Wochentags-Plan ist das Datum fest. Beim Einheiten-Plan trägt die Seite das Datum des Aufrufs, und ≤ heute hält.
  - Einheiten-Plan mit gesichertem `logged_date`.
  - Betreuer: keine Startsperre, Wochentags-Plan genau `dateForDay`.
  - Offline-Entwurf: Er trägt `logDate` seines Aufrufs; beim Einheiten-Plan gibt es keine untere Grenze.
  - Verschobener Planbeginn: Keine Aktion ändert `start_date` eines bestehenden Plans (grep `update({…start_date` in `src/app`: 0 Treffer). Geschähe es doch, käme eine Ablehnung mit Satz, und der Entwurf bliebe.

  Alle Ablehnungen kommen vor dem ersten Schreiben. Fremde Tageskennung und fremder Spieler schreiben nichts (`tpObj.player_id !== playerId`; `darfAthlet` vor jedem Lesen). Der fremde Slot schreibt doch: Befund 2.
- **Wahl beim Speichern**:
  - Scheitert `waehleUebung` mittendrin, nimmt `tauscheMitUmzug` die eigene Wahl zurück. Frühere Wahlen derselben Speicherung bleiben stehen, die Meldung lautet „Teilweise gespeichert: Übungswahl festhalten … unbekannt“, der Entwurf bleibt.
  - Ein zweiter Versuch hält für einen schon gewählten Slot nichts mehr fest (`slotWahl` = eingetragen).
  - Korrektur eines alten Tags: Befund 1, Probe `korrektur-alter-tag.mjs` (Ausgabe oben).
  - Der e1RM zieht beim Normalfall (Slot ohne frühere Sätze am Tag) richtig mit: `planeUmzug` ist leer, und `coreSave` schreibt den Wert unter der eingetragenen Übung.
- **`saetzeJeUebung.ts`**:
  - Kein Satz doppelt (Schlüssel Slot|Tag|Satz).
  - Keiner verloren: 1a alle Slots der Pläne mit Plan-Übung in der Liste, 1b alle eigenen Wahlen in der Liste. Ein Slot mit Plan-Übung in der Liste und eigener Wahl außerhalb fällt richtig weg.
  - Die Wahl eines anderen Spielers zählt nicht (`gemachteUebung` je Spieler, 1b auf den Spieler gefiltert, Sätze auf den Spieler gefiltert).
  - Geblättert wird über eindeutige Schlüssel: `training_exercises.id`; `exercise_selections.training_exercise_id` je Spieler eindeutig; `estimated_1rm` nach `log_date, id`; `selectIn` nach dem Schlüssel aus 0001.
  - Fehler werfen.
  - `weight: Number(null)` = 0 bei Sätzen ohne Gewicht stand schon so im alten Export, ist also nicht neu.
- **Bestwert**: Alle Schlüssel in `DIAG_METRICS`, `DIAG_SPECS` und `TESTS`, die über `gueltigerMesswert` laufen, sind Zeiten, Höhen, Massen oder Geschwindigkeiten. Keine verliert einen erlaubten Wert ≤ 0. `cod` bleibt mit Vorzeichen, abgeleitete Werte prüfen ihre Eingänge.

  Aufrufer gelesen: `admin/progress/page.tsx:187, :326, :394, :509`, `report-actions.ts:138, :153`, `CompareView.tsx:120`, `freunde/[friendId]/page.tsx:117-118`, `fortschrittLaden.ts:473`. Alle prüfen `!= null` bzw. filtern `null` vor dem Perzentil. Keiner setzt 0 ein.

  Nachgerechnet: VO2max 52,2164 (80 kg, 22 J., VIFT 19,5); 0,0357 × 80 = 2,856 (Kommentar sagt 2,9). Statistik: keine neue Schwelle und kein neues Fenster; Mindest-n und Bezugsgruppe sind unverändert.
- **`physio/slots.ts`**: `jetztBerlin` für Tag und Minute, Wanduhr (Termine stehen als Wanduhrzeit in der DB). Vergangene Slots fallen richtig weg. Der fehlende Tag am Fensterende kommt nur durch `from` aus den Seiten: Befund 3. `bookSlot` prüft „vorbei“ weiter nicht (Backend hat es als h genannt).
- **Rollen**:
  - `darfAthlet` ist für admin immer wahr. Für trainer gilt `team_id`, für athletic_trainer `staff_teams` und zusätzlich die eigene `team_id`.
  - Das ist mindestens so weit wie `can_view_player`/`can_manage_player`/`coaches_team` (0015:34-88). Kein Athlet ohne Mannschaft ist für Nicht-Admins über RLS sichtbar (`coaches_team(null)` = nur Admin).
  - `requireManager` lässt nur admin, trainer und athletic_trainer durch, `requireManagerWrite` nur admin und athletic_trainer.
  - Kein legitimer Nutzer verliert Export, Bericht oder Live-Speichern.
- **0156**:
  - Nur der Ausdruck ist getauscht (gelesen gegen 0146 und 0122). Die Funktion bleibt `stable` mit `now()`, und `now() at time zone 'Europe/Berlin'` gibt die Berliner Wanduhr.
  - Vorprüfung (md5 des Rumpfs) und Selbstprüfung (Merkmale, Rechteliste) sind vorhanden. Die Zählabfrage hat keinen Platzhalter, die Reihenfolge ist benannt (nach 0146, zum Code frei), der Rückweg stellt den alten Stand her.
  - `grosses-update.md`: 17 Migrationen, 24 Zeilen mit 9 true und 15 false, das dritte feste Rückweg-Paar, die Zeile in `schritt-2-struktur` und der Abschnitt 0156-A/B/C stimmen untereinander.
  - Die lokalen Läufe von storage habe ich nicht wiederholt (Auftrag: keine lokale DB).
- **Tests**:
  - `test-einheit-datum`: fünf Gegenproben aus dem echten Text, sinnvoll gewählt. Es fehlt der fremde Slot (Befund 2), und der Umzug läuft nie (Befund 1).
  - `test-bestwert`: acht Gegenproben, jede auf eine benannte Prüfung.
  - `test-saetze-je-uebung`: Befund 6.
  - `test-heute-berlin`: Befunde 3 und 4.
- **Mutation und Probe** (Kopie per rsync in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-crit/critical/kopie/`, ohne `node_modules`, `.git` und `.next`; `node_modules` als Symlink):
  - Mutation `heuteBerlin` → lokale Teile, Ergebnis oben.
  - Zwei Probe-Läufe in einer Kopie von `test-einheit-datum.mjs` (Ausgabe oben, die Datei selbst danach `75 Prüfungen bestanden`).
  - Reine Probe `korrektur-alter-tag.mjs` in der Scratch-Ablage.
- **Projekt unberührt**, nach allen Läufen:
  ```
  $ git diff --exit-code
  exit=0
  $ git status --untracked-files=all
  On branch review/ath-pz716-crit
  nothing to commit, working tree clean
  ```

Not checked:
- Teil B (Seiten und Komponenten) und die 42 offenen Stellen, laut Auftrag.
- Ladezeit mit `scripts/ladezeit/zaehle.mjs`: Die neuen Lader (`ladeSaetzeJeUebung`, `alleDiagnostik`) hängen erst nach dem Frontend-Durchgang an Seiten. Aus dem Quelltext gelesen:
  - Export: zwei Runden statt zwei je Übung.
  - `coreSave`: unverändert eine Leserunde, dazu drei Runden je festgehaltener Wahl.
- Ob die PostgREST-Abfrage mit `training_days!inner(training_plans!inner(player_id))` und dem Filter auf die verschachtelte Spalte auf dem Stack so filtert, wie die Attrappe annimmt. Die Kontrolle am Stack ist laut Plan die des Leads.
- `next build`, Gerät, `check.mjs` gesamt: nicht gelaufen. Gelaufen sind nur `test-heute-berlin` (am Stand und an der Mutation) und `test-einheit-datum` (an der Kopie mit Probe).
- Der Rückweg 0156 ist nur gelesen, nicht gegen 0146/0122 Zeichen für Zeichen verglichen. Storage berichtet den Byte-Vergleich auf dem Stack.
- `setExerciseSelectionForPlayer` ohne `darfAthlet` (Backend nennt es; außerhalb der Liste, nicht neu).

Blocked tool calls: none

Zurückgelassen in der Scratch-Ablage `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-crit/critical/` (vom Lead zu übernehmen oder zu verwerfen): `korrektur-alter-tag.mjs`, der Ordner `kopie/` (Mutation in `src/lib/format.ts`, Probe in `scripts/test-einheit-datum.mjs`, `node_modules` als Symlink), dieser Bericht.


## Frontend report — ath-pz7.16 (Durchgang 1)

Did:

**1. „Heute“ in Berliner Zeit (Punkte 3, 4, 5, 6, 7, 8, 9 der Backend-Liste, dazu critical 1a)**
Alle Stellen in `src/app/**` (ohne `*actions*.ts`) und `src/components/**` rufen jetzt `heuteBerlin()` / `jetztBerlin()` aus `lib/format`, für `Date`-Schnittstellen `parseDate(heuteBerlin())`, für Datumsrechnung `lib/kalender` (`addDays`, `daysBetween`, `mondayOf`, `weekdayOf`).

- Backend-Liste, Punkt für Punkt:
  1. `admin/progress/page.tsx`: `alleDiagnostik(supabase)` statt `selectAll(…, orderBy test_date)`; Auswahlliste aus `uebungenMitE1rm`; e1RM-Verlauf und Sätze aus `ladeSaetzeJeUebung` (Sätze nach Tag, Liste, Satz sortiert); `today = parseDate(heuteBerlin())`.
  2. `monitoring/datenpunkte/page.tsx` und `monitoring/acwr/page.tsx`: `tagesRpe(d)` (B-84). `acwr/page.tsx`: `today = parseDate(heuteBerlin())`.
  3. `training/[dayId]/page.tsx`: `startAb(data.logDate, heuteBerlin())`.
  4. `training/page.tsx`: ein Zeitpunkt `jetzt = jetztBerlin()` für Tag, Wochentag (`weekdayOf(heute)`) und Uhrzeit (`jetzt.uhrzeit`); die drei `dateKey(new Date())` auf `heute`; das tote `fromK` (nirgends gelesen) auf `addDays(heute, -28)`.
  5. Ausnahmeliste: alle 37 Frontend-Zeilen gestrichen (siehe unten).
  6. `acwr/page.tsx`, `kader/page.tsx`, `training/acwr/daten.ts` (`addDays(heuteBerlin(), -28)`; `admin/progress/page.tsx` siehe 1).
  7. `admin/progress/vbg/page.tsx`: Alter über `alterAm({ geburtsdatum, am: heuteBerlin() })` statt Tage geteilt durch 365,2425.
  8. `einwilligung/[token]/beleg/route.ts`: `timeZone: "Europe/Berlin"` an beiden `toLocaleString`. Die Zeile 68 (Zeitstempel der Unterschriften, `fmt`) stand nicht auf der Liste, ist aber derselbe Fehler in einem Beleg: mitgemacht.
  9. `FortschrittAnsicht.tsx`: `JAHR` war eine Konstante auf Modulebene (auf dem Server bis zum Neustart das Jahr des Starts) → Funktion `dasJahr()`; dazu `alterTage` über `daysBetween(iso, heuteBerlin())`.
- Weitere Stellen nach Muster, vom Sperrtest nicht gefunden, im selben Durchgang umgestellt (auch die drei aus critical 1a):
  - `physio/termine/page.tsx`, `training/physio/page.tsx` (`todayKey` entfernt → `heuteBerlin()`), `admin/monitoring/uebersicht/page.tsx` (Montag über `mondayOf(heuteBerlin())`, Wochen über `addDays`).
  - `admin/monitoring/wellness/page.tsx` (14 Tage über `addDays`), `cmj/page.tsx`, `submax/page.tsx`, `tracker/daten/page.tsx` (Fenster als Datumstext), `validierung/page.tsx` (`parseDate(heuteBerlin())`), `admin/plans/[planId]/page.tsx` (`daysBetween` für „MD+n“).
  - Komponenten: `PlanList` (`planEnd` über `addDays`, siehe Zahlen), `ProgressView`, `DiagnosticTrend`, `PainTimeline` (Zeitraum-Grenze), `BlockCreateForm` (war `toLocaleDateString("sv-SE")`, Geräteuhr), `VbgExportPanel` (Jahr/Halbjahr waren Modulkonstanten auf der Serveruhr → `aktuellesHalbjahr()`), `SpielReferenzEinstellungen` (`heute()` war lokale Geräteuhr; Datumsprüfung über `istKalenderdatum` aus `lib/training/einheitDatum`, statt einer dritten Kopie), `WeekSheet` (eigene `shift`-Kopie → `addDays`), `UploadHistory` (`timeZone: "Europe/Berlin"`).
- Ausnahmeliste `scripts/test-heute-berlin.mjs`: 37 Zeilen „offen: Frontend-Durchgang“ gestrichen, sonst nichts am Test geändert. **Die Konstante `FRONTEND` (Zeile 212) und die Zählung `offen` stehen noch** (Code außerhalb der Liste, darf ich nicht ändern): der Lauf meldet „offen für den Frontend-Durchgang: 0 Stellen“. Die Zeile mit der Konstante streicht der Lead oder Backend.
- Gesucht nach „Variable = new Date(), danach getX“ in `src/app` und `src/components`: keine weitere Stelle. Rest bewusst gelassen, mit Grund:
  - `login/page.tsx:103` Copyright-Jahr (steht schon als Ausnahme).
  - `components/live/NowTrainingBoard.tsx:65` `new Date()`: Uhr des Geräts, erst nach dem Einhängen im Browser gesetzt (kein Hydrationsproblem); `lib/live/schedule` rechnet mit lokalen Stunden eines `Date` (Backend-Modul). Weicht nur ab, wenn das Gerät nicht in Berlin steht. Vorschlag: Befund Klasse h, Backend.
  - `components/monitoring/import/ImportSeite.tsx:266` zeigt einen gespeicherten Zeitstempel in Gerätezeit nach einer Eingabe (nur im Browser). Befund h.
  - `admin/monitoring/cmj/entry`, `submax/entry`: `dateKey(ab)` auf `new Date("…T00:00:00Z")` liest lokale Teile einer UTC-Mitternacht; richtig in Berlin und UTC, nicht in Zeitzonen westlich von UTC. Befund h.
  - `admin/monitoring/datenpunkte/page.tsx:19` `VON = "2000-01-01"`: offenes Zeitfenster, wächst mit jeder Saison (Skill `ladezeit` §2). Befund h, nicht Teil.
  - Alle `new Date().toISOString()` für `updated_at`/`archived_at` u. Ä. sind Zeitpunkte, keine Kalendertage.

**2. ath-xq9 (`AkteView.tsx`)**
- Welche Stelle antwortet „welchen Status hat der Athlet“: `profiles.injury_status` (`InjuryStatus` in `lib/types`), in `AkteData.player.injury_status` schon geladen; die Akte-Seite zeigt es oben als Abzeichen mit `INJURY_LABELS`. In `ARCHITEKTUR.md` gibt es dafür **keine Zeile** (gesucht: Verletz/Status/INJURY/playerState ohne Treffer). Nebenstellen mit eigener Beschriftung: `lib/blocks/playerState.availability`, `lib/acwr.istVerletzt`.
- Neuer Text bei keiner offenen Verletzung, aus dem Status: `fit` → unverändert „Keine aktive Verletzung – Spieler ist im Normalbetrieb.“; `limited`/`injured` → „Status eingeschränkt, noch keine Verletzung angelegt.“ / „Status verletzt, noch keine Verletzung angelegt.“ (Beschriftung aus `INJURY_LABELS`); unbekannter Wert → „Keine aktive Verletzung angelegt.“.
- Derselbe Satz an anderer Stelle: gesucht (Normalbetrieb, „keine aktive/offene Verletzung“, „gesund“): nur diese eine Stelle. Beide Akte-Seiten (`physio/akte`, `admin/akte`) nutzen `AkteView`.
- Offen: Die Verzweigung steht als kleine Funktion `leereVerletzungenText` in der Komponente, weil `src/lib` nicht meins ist. Sie ist nicht testbar (die Testskripte kompilieren kein JSX). Wenn der Lead sie als reine Funktion in `lib/akte` haben will, ist das ein Auftrag an Backend.

**Vorher/Nachher (sichtbar; Zahl, Datum, Text)**
Alle Berliner-Tag-Änderungen wirken nur zwischen 0:00 und 1:00 (Winter) bzw. 2:00 (Sommer) deutscher Zeit auf einem Server in UTC (Vermutung für Vercel, ungeprüft); tagsüber ändert sich nichts.
| Ort | Vorher | Nachher |
|---|---|---|
| Alle „heute“-Seiten (Athlet `/training`, `/training/[dayId]`, Zyklus, Wellness, Physio, Trainer, Hub, Live, Monitoring, Termine, ACWR, Kader, Validierung) | in dieser Nachtstunde der Vortag | der Berliner Tag (Backend-Zählung: 6 von 8 Nachtzeitpunkten gaben den Vortag) |
| `/training`: „nächster eigener Physio-Termin“, Wochentag des Mannschaftstrainings | Serveruhr (UTC): ein Termin von vor 1–2 Std. galt noch als kommend | Berliner Wanduhr |
| `/admin/progress`, Satztabelle | Sätze einer Ersatzübung unter der Plan-Übung | unter der gemachten Übung (Beispiel Backend: Chestpress-Sätze standen unter Bankdrücken) |
| `/admin/progress`, Reihenfolge der Sätze | je Tag nach Satznummer über alle gewählten Übungen gemischt | je Tag, je Übung in der Reihenfolge der Auswahl, dann Satz (neu, vom Lader vorgegeben) |
| `/admin/progress`, Übungsauswahl und Diagnostik | ab 1 000 Zeilen still abgeschnitten bzw. an der Seitengrenze doppelt/fehlend (ath-9ys) | geblättert über `id` |
| `/admin/plans`, Planende (`planEnd`) | im Browser in Berlin einen Tag zu früh: Start 28.12.2026, 1 Woche → 02.01.2027; Start 13.07.2026, 4 Wochen → 08.08.2026 (gerechnet unter `TZ=Europe/Berlin`) | 03.01.2027 bzw. 09.08.2026 (auf dem Server in UTC war es schon richtig; daher zugleich eine Hydrationsabweichung) |
| `/admin/progress/vbg`, Alter für die Mitzeichnungsgrenze | Tage ÷ 365,2425, abgerundet: am 14. Geburtstag teils noch 13 (Beispiel geboren 01.03.2013, am 01.03.2027: 13; Stichprobe 492 von 1 404 Geburtstagen 2000–2012, je 14/16/18 J., gerechnet) | Kalenderalter über `alterAm`: 14 |
| Beleg der VBG-Einwilligung (docx): Erfassungszeiten und „Erzeugt am“ | Serverzeit | Berliner Zeit |
| `UploadHistory` (Zeit eines Uploads) | Serverzeit im ersten Bild, dann Gerät | Berliner Zeit |
| CSV-Dateinamen `acwr-…-<Datum>.csv`, Standarddatum neuer Pläne/Verletzungen/Einheiten (`CreatePlanForm`, `TemplateEditor`, `IntakeWizard`, `InjuryDetailView`, `BlockCreateForm`) | UTC-Tag bzw. Gerätetag | Berliner Tag |
| `FortschrittAnsicht`, `VbgExportPanel`: Jahr bzw. Halbjahr | Jahr/Halbjahr des Server-Starts | Jahr/Halbjahr des Berliner Tags |
| `/admin/akte`, `/physio/akte`, Text bei Status „Verletzt“ ohne angelegte Verletzung | „Keine aktive Verletzung – Spieler ist im Normalbetrieb.“ | „Status verletzt, noch keine Verletzung angelegt.“ |
Keine Komponente, Farbe oder Größe geändert.

**Hydration (Client-Komponenten)**
Server und Browser rechnen „heute“ jetzt gleich: `heuteBerlin()` formatiert den Zeitpunkt mit `Intl.DateTimeFormat` in `Europe/Berlin` und liest weder die Zeitzone des Prozesses noch die des Geräts. Der Tag kann zwischen Server-Render und Hydration nur differieren, wenn die Mitternacht genau dazwischen liegt (derselbe Fall wie vorher, nur zeitlich auf Sekunden verengt statt auf 1–2 Std. pro Nacht). Konstanten auf Modulebene (`JAHR`, `CURRENT_YEAR/HALF`) sind Funktionen im Render geworden. Gelesen/gerechnet, **nicht im Browser gesehen** (kein Hydrationslauf; das ist Sache des Geräte-Durchgangs).

Why:
- Kriterium 1 („Heute“ hat eine Quelle): die halbe Umstellung war der Befund der Planprüfung (Startsperre sähe Sonntag, Seite Montag). Jetzt rufen Seite, Prüfung und Datenbank (0156) denselben Tag.
- Kriterium 2 (Sätze unter der gemachten Übung): die Seite nutzt denselben Lader wie der Export, keine zweite Regel.
- Die Stellen außerhalb der Sperrtest-Formen habe ich mitgenommen, weil der Test sonst eine Halbumstellung als grün durchgelassen hätte (Fehlerfamilie „Halb umgestellt“).

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, Exit 0.
- `TZ=UTC node scripts/test-heute-berlin.mjs` und `TZ=Europe/Berlin …`: je `heute-berlin: 44 Prüfungen bestanden …; offen für den Frontend-Durchgang: 0 Stellen.`
- Mutation des Sperrtests an einer echten Datei: in `ErfassenKopf.tsx` `new Date().toISOString().slice(0, 10)` eingesetzt → `TZ=UTC` rot: `src/components/start/ErfassenKopf.tsx: toISOString().slice(0, 10) 1× (erlaubt 0)`, `1 von 44 Prüfungen fehlgeschlagen`; zurückgesetzt, wieder 44 grün.
- `node scripts/check.mjs -q` (System-Zeitzone): **ROT, 1 von 124**, einzige Zeile: `test-ladezeit.mjs  FAIL /admin/progress: ohneRiegel 18, Budget 17 – langsamer als vorher (Skill ladezeit).` Alle 123 übrigen Prüfungen und `tsc` grün. Ursache, mit `zaehle.mjs`-Zählung vorher/nachher (Skript `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716/frontend/runden.mjs`, Ausgaben `runden-vorher.json`/`runden-nachher.json`; `zaehle.mjs` hat keinen eigenen Aufruf, mein Skript ruft `analysiereSeite` für alle 88 Seiten):
  - Runden: `/admin/progress` 9 → 9, alle 88 Seiten Runden gesamt 274 → 274. Nur diese eine Seite ändert sich.
  - Abfragen `/admin/progress`: 24 → 26; ohne Riegel 17 → 18 (gesamt 340 → 341).
  - Der Zuwachs ist die Wahl-Abfrage (`exercise_selections`) in `ladeSaetzeJeUebung` und die gesplittete Auswahlliste; jede dieser Abfragen blättert in `alleSeiten` mit `.range`, die Zählung sieht das im Quelltext nicht (der Riegel steht außerhalb der Abfragekette im Rumpf von `alleSeiten`). Also keine zusätzliche Runde und kein neuer ungeblätterter Zugriff, aber der Budgetwert 17 ist überschritten. Ich habe `scripts/ladezeit/budget.json` nicht angefasst (nicht meine Datei): **Entscheidung für den Lead** (Budget auf 18 mit dieser Begründung, oder Backend lässt `alleSeiten` einen Riegel sichtbar machen).
- `scripts/stack-env.sh npx next build`: Exit 0, `✓ Generating static pages (71/71)`. Route `/admin/progress` 10.9 kB / First Load 224 kB, `/training` 5.69 kB / 104 kB, `/training/[dayId]` 198 B / 135 kB, `/admin/monitoring/tracker/einrichtung` 109 kB. Ein Vorher-Build wurde nicht gemacht, also kein Vergleich der First-Load-Zahlen (nicht gemessen). `check.mjs` und Build liefen nacheinander.
- Nicht gelaufen: device, ui-pruefer, Hydrationslauf im Browser, `TZ=UTC node scripts/check.mjs` (nur `test-heute-berlin` in beiden Zeitzonen, wie im Auftrag).

Questions raised:
- Budget `/admin/progress` `ohneRiegel` 17 → 18? (siehe Evidence) → an den Lead, Antwort offen.
- Soll die Textverzweigung von `AkteView` (`leereVerletzungenText`) als reine Funktion nach `lib/akte` (Backend, mit Testskript, Zeile in `ARCHITEKTUR.md` für „Welchen Status hat der Athlet / wie beschriften“)? → offen.
- Vorgeschlagene Befunde (Lead entscheidet, Klasse h): `NowTrainingBoard` Geräteuhr (`lib/live/schedule`); `ImportSeite:266` Gerätezeit; `cmj/entry` und `submax/entry` `dateKey(ab)` auf UTC-Mitternacht; `datenpunkte` `VON = "2000-01-01"`; `FRONTEND`-Konstante in `test-heute-berlin.mjs` streichen.
- Datenschutz (Art. 9, Minderjährige): Die Mitzeichnungsgrenze (`minorMustCosign`, VBG-Seite) rechnete das Alter mit 365,2425; am Geburtstag war es teils einen Tag zu jung. Neu Kalenderalter. Betrifft, ab wann eine minderjährige Person mitzeichnen muss; zur Kenntnis für critical. Der Beleg zeigt jetzt Berliner Zeit statt Serverzeit.

Blockers: keine (nur die offene Entscheidung zum Budget; `check.mjs` ist deswegen ROT).

Blocked tool calls: none


### Review, Runde 1, Teil B (an be7f0a7)

## Critical review — ath-pz7.16 (Teil B: Seiten und Komponenten)
Reviewing: diff `632f1bd...be7f0a7` at be7f0a7, depth standard, round 1
Verdict: concerns

Kurz: Alle geänderten Fenster sind tagsüber gleich lang wie vorher und haben dieselben Ränder. Nachgerechnet habe ich das mit altem und neuem Ausdruck an 12 Tagen, darunter Winter, Sommer und beide Umstellungswochenenden, je unter `TZ=UTC` und `TZ=Europe/Berlin`. `tagesRpe`, das VBG-Alter, die Zeitstempel im Beleg, die Startsperre und der nächste Termin halten.

Zwei Befunde:
- Ein Satz in der Akte ist in einem erreichbaren Zustand falsch.
- Eine Komponente zieht zum Prüfen eines Datums ein Modul aus dem Speicherweg in den Browser.

Den Riegel-Befund aus Teil A (18 gegen 17) melde ich laut Auftrag nicht noch einmal.

Findings:

  - src/components/akte/AkteView.tsx:33-38 (`leereVerletzungenText`), angezeigt bei :189-192 über der Liste ab :220
    Problem: Bei Status „Verletzt“ oder „Eingeschränkt“ ohne offene Verletzung steht „Status verletzt, noch keine Verletzung angelegt.“ Hat der Athlet abgeschlossene Verletzungen, ist der Satz falsch. Direkt darunter steht dann „1 abgeschlossene Verletzung“. Gemeint ist „keine offene“, gesagt wird „keine“.
    · Trigger: Ein Athlet hat eine abgeschlossene Verletzung, und `syncInjuryStatus` hat ihn beim Abschließen auf `fit` gesetzt (`akte/actions.ts:63-82`). Später setzt der Athletiktrainer ihn in der Kaderliste auf „Verletzt“ (`hub/actions.ts:780-797`, schreibt `injury_status` ohne Verletzung). Dasselbe tritt ein, wenn beim Abschließen der Abgleich scheitert („Die Ampel im Kader ist nicht aktualisiert“). Danach zeigen `/physio/akte/<id>` und `/admin/akte/<id>`: „Status verletzt, noch keine Verletzung angelegt.“ und darunter „1 abgeschlossene Verletzung“.
    · Fix: `Status ${…}, noch keine offene Verletzung angelegt.` Zu entscheiden bleibt die offene Frage aus dem Frontend-Bericht: die Verzweigung als reine Funktion nach `lib/akte`, mit Testskript, damit die drei Zweige prüfbar sind. Heute prüft sie kein Test, weil die Testskripte kein JSX kompilieren.
    · Owner: frontend (Text); backend, falls die Funktion nach `lib/` geht
    · Class: h — Wortlaut. Der Status selbst stimmt, und die Liste der abgeschlossenen Verletzungen steht sichtbar darunter, also wird keine Zahl und kein Zustand falsch gezeigt. Satz 3 verlangt trotzdem, nicht mehr zu sagen, als die Daten hergeben.
    · In diff: ja (deshalb in dieser Aufgabe zu beheben)

  - src/components/monitoring/tracker/SpielReferenzEinstellungen.tsx:10, :64 (`istKalenderdatum` aus `lib/training/einheitDatum`)
    Problem: Die Client-Komponente der GPS-Einrichtung holt sich die Datumsprüfung aus dem Modul des Athleten-Speicherwegs. Damit kommen `lib/week`, `lib/acwr` (23,7 kB Quelltext), `lib/training/startseite` und `checkAblauf` in das Browser-Paket von `/admin/monitoring/tracker/einrichtung`. Die Seite hat bisher keine andere Client-Komponente, die `lib/acwr` oder `lib/week` lädt (die Importe der Seite habe ich gelesen). Außerdem zeigt die Abhängigkeit in die falsche Richtung: Ein Tracker-Formular hängt jetzt an der Datei, die der Speicherweg ändert.
    · Trigger: `next build` vorher/nachher für die Route. Im Frontend-Bericht steht nur der Nachher-Wert (109 kB First Load), einen Vergleich gibt es nicht.
    · Fix: `istKalenderdatum` nach `lib/kalender` verschieben, dort liegen `addDays`/`dayNumber` schon. `einheitDatum` re-exportiert oder importiert es von dort, und die Komponente importiert aus `lib/kalender`.
    · Owner: backend (lib), frontend (Import)
    · Class: h — Bündelgröße und Schichtung. Nichts ist falsch, und die Zunahme ist nicht gemessen.
    · In diff: ja

Class closed: n/a

Evidence:
- **Fenster, alt gegen neu, gerechnet:** Skript `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-crit/critical/fenster-1b.mjs`.
  - Wie es rechnet: Die neuen Funktionen transpiliert es aus dem echten `src/lib/{format,kalender,acwr,week}.ts`. Die alten Ausdrücke stehen wörtlich aus `632f1bd`. Die Uhr ist gestellt, alle 30 min.
  - Tage: 15.01.2027, 15.07.2026, 27./28./29.03.2027, 24./25./26.10.2026, 31.12.2026/01.01.2027, 30.06./01.07.2026.
  - Gezählt werden nur Zeitpunkte, deren Berliner Tag der genannte ist. „Tagsüber“ heißt: UTC-Tag gleich Berliner Tag.
  - Ergebnis unter `TZ=UTC` (Server), tagsüber je 540 von 540 gleich. Das gilt für `progress`, `acwr`, `kader`, `validierung`, `cmj`/`submax` (28 und 42 Tage), `tracker/daten` (120), `uebersicht` (Montag und 8 Wochen), `wellness` (14 Tage), „MD+n“, `fromK` 28 (`training/acwr/daten`, `training/page`), `cutoff` 7/30/90/365 (ProgressView, DiagnosticTrend, PainTimeline), `alterTage`, `planEnd`, `PlanList`-heute, `BlockCreateForm`, VBG-Halbjahr, Wochentag, Physio-`from`, Jahr und `currentWeekForPlan`.
    - Der Verlauf in `progress` hat alt wie neu n=56, `2026-11-20..2027-01-14` am 15.01.
    - Tagsüber anders ist nur die Uhrzeit für den nächsten Termin (540 von 540): alt UTC-Wanduhr, neu Berliner Wanduhr. Das ist gewollt und im Frontend-Bericht genannt.
    - Nachts sind alle 36 Zeitpunkte anders, und zwar um den Vortag. Das ist der behobene Fehler.
  - Ergebnis unter `TZ=Europe/Berlin` (alter Browser, CI): Tagsüber sind alle Server-Fenster gleich. Abweichungen gibt es nur, wo der alte Code selbst danebenlag:
    - `planEnd`: alt einen Tag zu früh, z. B. Start 28.12.2026 mit 1 Woche: alt 02.01.2027, neu 03.01.2027.
    - `toISOString` nach `setDate` über eine Umstellung hinweg, um 0–2 Uhr: z. B. 120 Tage zurück vom 15.01. 01:00 gibt alt 16.09., neu 17.09.
    - `Date.now() − 28 × 24 h` über eine Umstellung, z. B. 25.10.2026 23:00: alt 28.09. (27 Tage), neu 27.09. (28 Tage).
  - Neu ist in beiden Zeitzonen und an allen Zeitpunkten genau „heute minus n“. Kein Fenster ist tagsüber länger oder kürzer geworden.
- **`admin/progress/page.tsx`:**
  - Liste aus `uebungenMitE1rm`, Verlauf aus `ladeSaetzeJeUebung().verlauf`, Tabelle aus `ladeSaetzeJeUebung().saetze`, alles aus `lib/training/saetzeJeUebung`. Der Export nutzt laut Teil A denselben Lader.
  - Übung in der Liste ohne Satz: keine Zeile, und keine Linie, solange kein e1RM da ist (wie vorher).
  - Satz einer Übung außerhalb der Liste: Er fällt in `ordneSaetzeZu` weg (`slotUebung` fehlt).
  - Athlet ohne Daten: `mitE1rm` ist leer. Bei leerer Auswahl kehrt der Lader früh zurück, `selectIn` mit leeren Schlüsseln gibt `[]` ohne Abfrage (`selectIn.ts:135`).
  - `training_plans.player_id` ist `not null` (0001:38), über 1a geht also kein Slot verloren.
  - Reihenfolge: vorher Tag, dann Satz, über die Übungen gemischt. Jetzt Tag, Reihenfolge der Auswahl, Satz. Die Tabelle (`ProgressView.tsx:289-316`) hat die Spalten Datum, Übung, Satz. Die neue Ordnung hält die Sätze einer Übung zusammen, für den Leser besser.
  - Rest: Zwei Slots mit derselben gemachten Übung am selben Tag mischen weiter „1, 1, 2, 2“. Das war vorher genauso, kein Befund.
  - Fehler: `ladeSaetzeJeUebung`, `uebungenMitE1rm` und `alleDiagnostik` werfen. `src/app/admin/error.tsx` fängt das mit `Fehlerbox`: ein Satz (`t.satz`) und der Link „Zur Übersicht“, die Leiste bleibt. Die Seite ist also nicht leer. Allerdings ersetzt ein Fehler in den Sätzen die ganze Seite samt Diagnostik. Das ist die gewollte Folge von „werfen statt halbe Tabelle“ (Plan), kein Befund.
  - Ladezeit, aus dem Quelltext: Mit Auswahl wartet die Seite eine Runde länger als vorher (Slots, dann Sätze). Vorher kamen e1RM und Sätze in einer Runde. `zaehle.mjs` zählt Runden in Ladern als Abfragen, nicht als Runden. Der Plan wollte zwei Schritte.
- **`datenpunkte`, `acwr`:** `tagesRpe` (`loadData.ts:206-208`) ist Zeichen für Zeichen der alte Ausdruck `ratedMinutes > 0 ? Math.round((load / ratedMinutes) * 10) / 10 : null`. Auch bei `ratedMinutes` gleich `null`/`undefined`/`NaN` gilt der Vergleich als falsch, und es kommt `null`, alt wie neu. In `acwr` ist `last ? tagesRpe(last) : null` gleich `last && last.ratedMinutes > 0 ? … : null`.
- **`vbg/page.tsx`:**
  - Neu ist `alterAm({ geburtsdatum, am: heuteBerlin() })` statt Tage geteilt durch 365,2425.
  - `isAdult` (`vbgConsent.ts:92-107`) rechnet schon nach Kalender und am Berliner Tag (`heuteBerlin(at)`). Dieselbe Rechnung steht in `consent-actions.ts:257` und `:375` und in `export-actions.ts:191`: Seite, Anforderung, Beleg-Prüfung und Export sind sich also einig, wer mitzeichnen muss.
  - Grenzfälle: ohne Geburtsdatum `null`, also kein Mitzeichnen. Das ist wie vorher; `isAdult` bleibt dann `false` und die strengere Regel greift. Bei Geburtsdatum in der Zukunft vorher negativ, jetzt `null`, beides kein Mitzeichnen. Über 120 Jahre ist man volljährig, beides ohne Mitzeichnen.
  - Am 14. Geburtstag jetzt 14 statt teils 13. Der Frontend-Bericht nennt das, Datenschutzhinweis gelesen.
- **`einwilligung/[token]/beleg/route.ts`:** Beide `toLocaleString` mit `timeZone: "Europe/Berlin"`. Die Zeitpunkte bleiben dieselben, nur die Anzeige ist jetzt in Berliner Zeit.
- **`training/page.tsx`:** Ein Zeitpunkt `jetztBerlin()` für `heute`, Wochentag und Uhrzeit. Die Termin-Abfrage `.gte("slot_date", heute)` und der Filter `slot_date > heute || slot_start >= jetztZeit` nutzen denselben Tag und dieselbe Uhr. `rawCurrentWeek`/`ensureRollingWeeks` nutzen als Vorgabe `parseDate(heuteBerlin())` (`rollingPlan.ts:28`).
- **`training/[dayId]/page.tsx`:** `startAb(data.logDate, heuteBerlin())`, `startAb` ist `logDate > heute`. Das ist derselbe Tag wie in der Serverprüfung aus Teil A.
- **Komponenten:**
  - `WeekSheet`: `shift` (UTC-Tagesrechnung) ist gleich `addDays`.
  - `PlanList.planEnd`: gewollt korrigiert, Zahlen oben. `PlanList`-heute und `currentWeekForPlan` rechnen im Browser jetzt mit dem Berliner Tag.
  - `BlockCreateForm`: `toLocaleDateString("sv-SE")` ist für ein Gerät in Berlin gleich `heuteBerlin()`, gerechnet.
  - `VbgExportPanel`: `getMonth() < 6` ist gleich `Monat <= 6`, gerechnet. `FortschrittAnsicht`: `alterTage` und Jahr sind gleich, gerechnet.
  - `SpielReferenzEinstellungen`: `istKalenderdatum` gegen die alte Prüfung an 275 352 Zeichenketten (`datum-1b.mjs`). Für die Jahre 1900–2100: 0 Abweichungen. Abweichungen nur bei Jahren unter 1000: neu „ungültig“, weil `Date.UTC` 0–99 als 19xx liest und `fromDayNumber` das Jahr nicht auf vier Stellen auffüllt. Als Eingabe für „Referenz ab“ belanglos.
  - Server und Browser: Alle Komponenten bilden „heute“ über `Intl` in `Europe/Berlin`. Konstanten auf Modulebene (`JAHR`, `CURRENT_YEAR/HALF`) sind jetzt Aufrufe im Render. Verschieden sind Server und Browser nur, wenn Mitternacht genau zwischen Render und Hydration liegt.
- **`AkteView`:**
  - Zustände gelesen: `fit` → „Normalbetrieb“, wahr. `limited`/`injured` ohne offene und ohne abgeschlossene Verletzung → wahr. Mit abgeschlossenen Verletzungen → Befund 1.
  - Unbekannter Wert: nicht erreichbar, weil `setInjuryStatus` auf die drei Werte prüft (`hub/actions.ts:782`) und `syncInjuryStatus` nur diese schreibt.
  - Ein anderes Modul, das „welcher Satz ohne offene Verletzung“ beantwortet, gibt es nicht. Gesucht habe ich nach `INJURY_LABELS`, „Normalbetrieb“, „keine Verletzung“. Abgeleitet wird der Status in `akte/actions.ts:63` (`syncInjuryStatus`).
- **Importe:** AST-Skript `importe-1b.mjs` über die 49 geänderten Dateien in `src/` fand 6 ungenutzte Importe: `BackLink` in `hub/mannschaft/[teamId]/page.tsx`, fünf in `TemplateEditor.tsx`. Keiner steht in einer Zeile, die der Diff anfasst, sie waren schon da (outside the list, h, kein eigener Befund). Neue Importe in Client-Komponenten: `lib/format`, `lib/kalender`, `lib/types` (klein, ohne Server-Code) und `lib/training/einheitDatum` (Befund 2). Kein Server-Lader ist im Browser gelandet.
- **Läufe:**
  - `npx tsc --noEmit`: ohne Ausgabe, Exit 0.
  - `TZ=UTC node scripts/test-heute-berlin.mjs` und `TZ=Europe/Berlin …`: je „44 Prüfungen bestanden … offen für den Frontend-Durchgang: 0 Stellen“.
  - Die Ratsche in der Ausnahmeliste hat Zähne: „keine veraltete Ausnahme“ wird rot, wenn eine Ausnahme mehr erlaubt, als gefunden wird (`:239-243`). Die gestrichenen 37 Zeilen waren also nötig.
  - `node scripts/check.mjs ladezeit`: ROT, einzige Zeile `FAIL /admin/progress: ohneRiegel 18, Budget 17`. Das ist der bekannte Befund aus Teil A. Alle Runden-Budgets grün.
- **Grep nach weiteren „heute“-Formen** in `src/app`, `src/components` (`new Date()`, `Date.now()`, `toLocale*`): nur Zeitstempel (`toISOString` für `*_at`) und Zeitmessung im Training. Dazu die vom Frontend schon benannten Reste (`NowTrainingBoard`, `login`-Jahr). Keine weitere Stelle.
- **Projekt unberührt:** Ich habe nichts mutiert, die Skripte rechnen in der Scratch-Ablage.
  ```
  $ git diff --exit-code
  (keine Ausgabe, Exit 0)
  $ git status --untracked-files=all
  On branch review/ath-pz716-crit
  nothing to commit, working tree clean
  ```

Not checked:
- Bündelgröße vorher/nachher, Hydration im Browser und das Aussehen. Das braucht einen Build-Vergleich bzw. den Geräte-Durchgang. Für Befund 2 gehört die First-Load-Zahl von `/admin/monitoring/tracker/einrichtung` vorher/nachher in die Geräte- oder Build-Messung.
- Der Lader `saetzeJeUebung` selbst, die Serverprüfung der Startsperre und `buildTrainingDay` gehören zu Teil A und sind dort geprüft. Hier habe ich nur gelesen, wie die Seiten sie aufrufen.
- `next build`, `next lint`: nicht gelaufen (nicht in den Checks meiner Rolle).
- Laufzeitverhalten der verschachtelten PostgREST-Filter am Stack: Sache des Leads (Plan).

Blocked tool calls: none

Zurückgelassen in der Scratch-Ablage `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-crit/critical/`, vom Lead zu übernehmen oder zu verwerfen: `fenster-1b.mjs`, `importe-1b.mjs`, `datum-1b.mjs`, dieser Bericht.


## Backend report — ath-pz7.16 (Durchgang 2: critical Runde 1, Teil A, dazu zwei Zusätze des Leads und zwei Punkte aus critical 1b)

Stand: Worktree `ath-pz716-b3` an 632f1bd, nichts committet. Geprüft zusätzlich an einer Kopie von be7f0a7 mit meinen Dateien darüber: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-b3/backend/kopie/`. Keine meiner Dateien wurde in be7f0a7 geändert, und `git diff --stat be7f0a7` je Datei zeigt nur meine Änderungen.

Did:

**Befund 1 – Korrektur eines alten Tages (Klasse a)**
- `src/lib/training/uebungswahl.ts`: neue reine Funktion `uebungBeimOeffnen({ kandidaten, slotWahl, verlauf, gemachtAmTag })`.
  - Stehen an diesem Tag schon Sätze im Slot, gilt die Übung, die `gemachteUebung` dafür nennt, also dieselbe Antwort wie in Fortschritt, PDF und 0145.
  - Sonst gilt wie bisher `gewaehlteUebung`.
  - Ist die gemachte Übung im Slot nicht mehr wählbar (Alternative entfernt), entscheidet ebenfalls `gewaehlteUebung`. Das ist eine benannte Grenze, dieselbe wie in `e1rmNachTausch`.
- `src/lib/trainingDay.ts:436-447`: `gemachtAmTag = logsByTex.has(t.id) ? gemachteUebung(primaryId, Slot-Wahl, playerId) : null`. Die Seite ruft `uebungBeimOeffnen`, nicht mehr `gewaehlteUebung` direkt.
- Der Fix ist der von critical, mit einem Unterschied: Die Regel steht nicht in `buildTrainingDay`, sondern rein in `lib/` mit Test. `trainingDay` gibt die Antwort von `gemachteUebung` nur hinein, damit es eine Regel bleibt.
- Der Kommentar zu `wahlNachEintrag` (Befund 5) sagt jetzt, dass über `waehleUebung` geschrieben wird, warum, und dass das nur mit `uebungBeimOeffnen` richtig ist.

Was die Seite zeigt, vorher (632f1bd) und nachher, mit `buildTrainingDay` und der echten Aktionsdatei gegen einen Stand, der sich beim Schreiben ändert (`ZEIGE=1 node scripts/test-einheit-datum.mjs`). Ausgangslage: Woche 1 mit Bankdrücken trainiert, e1RM unter Bankdrücken, in Woche 3 Chestpress gewählt.

| Fall | Seite vorher | nach Speichern vorher | Seite nachher | nach Speichern nachher |
|---|---|---|---|---|
| Tag mit Sätzen, keine Wahl, Korrektur | Chestpress | Wahl CP, Sätze und e1RM unter CP | **Bankdrücken** | keine Wahl, Sätze und e1RM unter BD, e1RM = korrigierter Wert |
| Tag mit Sätzen, gespeicherte Wahl CP, Korrektur | Chestpress | alles unter CP | Chestpress | alles unter CP |
| bewusster Wechsel über das Auswahlfeld, dann Korrektur | Chestpress | alles unter CP | Bankdrücken, nach dem Wechsel Chestpress | Wahl CP, Sätze und e1RM unter CP (der Umzug in `waehleUebung` läuft) |
| Tag ohne Sätze (Woche 2) | Chestpress | Wahl CP festgehalten, e1RM CP | Chestpress | unverändert |

„Sätze unter …“ heißt hier: was `slotsJeGemachterUebung` und `ordneSaetzeZu` daraus machen, also was Fortschritt und PDF zeigen.

**Befund 2 – Slot, der nicht zum Tag gehört (Klasse a)**
- `src/app/training/actions.ts` (`coreSave`): Nach dem Lesen der Slots (gefiltert auf `day_id = dayId`) und vor dem ersten Schreiben gilt: Trägt ein Eintrag etwas (ein Satz mit Inhalt oder eine Notiz) und gehört sein Slot nicht zum Tag, wird die ganze Speicherung abgelehnt.
- Der Satz: „Nicht gespeichert: Der Plan für diesen Tag wurde inzwischen geändert. Deine Eingaben stehen noch hier – schreib sie dir ab, bevor du die Seite neu lädst.“
- Abweichung vom Fix (strenger Abbruch bei jeder fremden Kennung): Ein **leerer** Eintrag zu einem verschwundenen Slot hält nichts auf. Er wird übersprungen, auch das Löschen seiner Notiz entfällt. Warum:
  - Ehrlicher Weg: Der Betreuer löscht einen Slot (`admin/plans/actions.ts:798`) oder legt den Tag neu an (`:960`, `:1026`, `:1126`, neue Kennungen), während die Seite offen ist.
  - Wer die entfernte Übung gar nicht gemacht hat, speichert den Rest direkt.
  - Für einen fremden Slot wird so nichts geschrieben, auch kein Löschen.
- Andere Übungen derselben Speicherung: Trägt der verschwundene Slot etwas, wird **nichts** gespeichert, auch die gültigen Übungen nicht (Test „verschwundener Slot mit Sätzen neben gültigem“).
- Entwurf: `TrainingDayView` verwirft ihn nur bei `ok` (`:1680-1686`), er bleibt also auf dem Gerät. Nach dem Neuladen kommen Eingaben aber nur für Slots zurück, deren Kennung blieb (`initState` mischt nach Slot-Kennung, `:1272-1276`). Wurde der Tag neu angelegt, sind sie nach dem Neuladen nicht mehr zu sehen. Deshalb verspricht der Satz nur, dass sie jetzt noch dastehen.
- Vorher (632f1bd): Ein fremder Slot schrieb Sätze, e1RM und Notiz. Ein gelöschter Slot scheiterte vermutlich erst beim Upsert am Fremdschlüssel. Das habe ich nicht geprüft, nur aus dem Code gelesen. Davor konnten schon Sätze anderer Übungen geschrieben sein.

**Befund 3 – Sperrtest, Form F**
- `scripts/test-heute-berlin.mjs`: neue Form „Variable = new Date(), als Tag gelesen“. Sie läuft über den Syntaxbaum, nicht per Muster:
  - Gesucht wird eine Deklaration oder Zuweisung `x = new Date()` ohne Argumente.
  - Gezählt wird sie, wenn im selben Funktionsrumpf `x.get(FullYear|Month|Date|Day|Hours|Minutes)()` steht oder `x` als Argument an `dateKey`, `mondayOf`, `acwrStichtag`, `acwrLadebeginn` oder `weeksSinceStart` geht.
- Probe im Test: die drei Stellen von critical, nachgebaut (Physio-`todayKey`, Montag mit `getDay`/`dateKey`, Zuweisung ohne `const`). Dazu `acwrStichtag(n)`. Nicht zählen dürfen ein Zeitstempel (`toISOString`), `new Date(s)` und ein Kommentar.
- An 632f1bd findet Form F 16 Stellen, alle in Frontend-Dateien, darunter alle drei von critical (`physio/termine/page.tsx`, `training/physio/page.tsx`, `monitoring/uebersicht/page.tsx`). An be7f0a7 findet sie 0, weil der Frontend-Durchgang alle umgestellt hat. Es gibt also keine Ausnahmen für Form F, und der eigene Block in der Ausnahmeliste entfiel.
- Zusatz 2 des Leads: Konstante `FRONTEND`, die 37 Ausnahmezeilen und die Zählung `offen` sind entfernt, so wie in be7f0a7. Der Test ist deshalb an 632f1bd rot (16 + 42 Stellen, erwartet) und an der Kopie von be7f0a7 grün.

**Befund 4 – Test beißt auch unter Europe/Berlin**
- `scripts/test-heute-berlin.mjs`, Teil 4: Läuft der Prozess nicht in UTC, laufen die Teile 1 und 2 noch einmal in einem Kindprozess mit `TZ=UTC`.
  - Das betrifft die festen Fälle, die Uhr, den Lauf über 2020–2030 und die Trennprüfung.
  - Der Kindprozess nutzt die schon übersetzten Dateien wieder (`HEUTE_JS`), und der Gang über `src/` läuft nur im Hauptlauf.
- `test-physio-slots.mjs` bleibt unverändert. Seine Uhr `jetztBerlin` ist über die `UHR`-Fälle von Teil 4 bewacht; das zeigt die zweite Mutation unten.

**Befund 5 – Kommentare:** `uebungswahl.ts` (Absatz zu `waehleUebung`). In `coreSave` steht jetzt „drei Lesungen in zwei Runden (bisherige Wahl und Slot gleichzeitig, dann die Sätze des Slots in `planeUmzug`) und ein Upsert“; stehen schon Sätze, kommt der Umzug dazu.

**Befund 6 – `test-saetze-je-uebung.mjs`**
- Der leere Aufruf läuft gegen eine eigene Attrappe `dbLeer`, deren Protokoll auf 0 geprüft wird.
- `order` wird je Abfrage gegen den eindeutigen Schlüssel geprüft (`training_exercises: id`, `exercise_selections: training_exercise_id`, `estimated_1rm: log_date, id`, `training_logs: training_exercise_id, log_date, set_nr`).
- Die Attrappe liefert ohne `range` höchstens 1 000 Zeilen, wie PostgREST.

**Befund 7 – Rohwerte im PDF**
- Neu: `src/lib/diagnostics/rohwerte.ts`, `rohwerteDesTests(latest)`.
  - Die Messspalten laufen über `gueltigerMesswert`: Ein Platzhalter 0 oder ein Wert unter 0 wird „—“.
  - Ein Richtungswechsel mit 0 fehlt wie ein ungetesteter.
  - Temperatur und Druck bleiben bei „nicht null“, also bleibt „0 °C“ stehen.
- `report-actions.ts` ruft die Funktion. Das ist mehr als der Einzeiler im Fix; so ist die Regel in `lib/` und testbar (`test-bestwert`).
- Sichtbare Folge im PDF: „30m: 0 s“ wird „30m: —“. Ein Wert, der als Text aus PostgREST kommt, steht jetzt normalisiert da („5.10 s“ wird „5.1 s“).

**Zusatz 1 des Leads – Riegel sichtbar**
- `saetzeJeUebung.alleSeiten` bekommt `(von, bis) => …range(von, bis)`. Alle vier Abfragen (Slots, Wahlen, e1RM-Verlauf, `uebungenMitE1rm`) hängen `.range` selbst an ihre Kette.
- `uebungenMitE1rm` ist jetzt eine einzige Kette. Der optionale Filter läuft über `.match(nur ? { exercise_id: nur } : {})`; `{}` filtert nichts (postgrest-js `match`, `index.cjs:2848`).
- Neu: eine Wiederholungssperre in `alleSeiten`. Beginnt eine spätere Seite wie die erste, gibt es einen Fehler statt einer Schleife ohne Ende. Ohne `.range` liefert PostgREST jedes Mal dieselben 1 000 Zeilen, die Schleife endete also nie.

**Aus critical 1b (Nachricht des Leads)**
- (3) `istKalenderdatum` steht jetzt in `src/lib/kalender.ts`. `einheitDatum` importiert es von dort und reicht es weiter (`export { istKalenderdatum }`), bis `SpielReferenzEinstellungen` aus `lib/kalender` importiert; das ist Sache des Frontends, danach die Weitergabe streichen.
- (4) `src/lib/akte.ts`: `leereVerletzungenText(status)` mit den Wörtern aus dem Auftrag:
  - `fit` → „Keine aktive Verletzung – Spieler ist im Normalbetrieb.“ (unverändert)
  - `limited`/`injured` → „Status eingeschränkt/verletzt, aber keine offene Verletzung angelegt.“
  - unbekannt oder null → „Keine offene Verletzung angelegt.“
  - Die Beschriftung kommt aus `INJURY_LABELS`, nachgeschlagen mit `hasOwnProperty`. Sonst gäbe „constructor“ eine Funktion zurück, und der Aufruf stürzte ab.
  - Neuer Test `scripts/test-akte-leer.mjs`. `AkteView` stellt das Frontend um.

**Test-Anpassungen wegen der Verschiebung** („halb umgestellt“, von `check.mjs` gefunden): `test-cod-tests.mjs:99-101` und `test-messgeraet.mjs:150-152` lasen den Text von `report-actions.ts`. Jetzt lesen sie `rohwerte.ts` und prüfen zusätzlich, dass `report-actions.ts` `rohwerteDesTests(latest)` ruft.

Why:
- Befund 1: Seite, Fortschritt, PDF und 0145 geben jetzt für einen Tag mit Sätzen dieselbe Antwort (`gemachteUebung`). Damit hält `wahlNachEintrag` bei einer Korrektur nichts Falsches fest, und der Umzug in `waehleUebung` zieht nur, wenn der Athlet wirklich umstellt.
- Befund 2: Eine Server-Aktion ist ein Endpunkt, und die Zeilenregel prüft den Slot nicht. Alle Prüfungen stehen vor dem ersten Schreiben; über PostgREST gibt es keine Transaktion.
- Zusatz 1: Weder ein Budget anheben noch `zaehle.mjs` lockern. Der Riegel steht jetzt dort, wo `zaehle.mjs` ihn sucht.

Evidence:
- **Kontrolle am Stack, nur lesend** (`scripts/stack-env.sh node …/backend/stack-saetze.mjs`):
  - Der Lader läuft mit dem Service-Client; jeder Schreibweg wirft im Wrapper des Skripts.
  - Mitgeschnitten werden die Slot-Kennungen der Satzabfrage.
  - Verglichen wird mit `docker exec supabase_db_athlenergy psql -U postgres` (nur `select`), Abfragen in `stack-sql-*.txt`, Vergleich `vergleiche.mjs`:
    ```
    Spieler|Slots|Sätze: Lader 82 Zeilen, SQL 82 Zeilen, nur Lader 0, nur SQL 0; Summe Sätze 1, Summe Slots 19189
    Spieler|Übung|Sätze: Lader 1 Zeilen, SQL 1 Zeilen, nur Lader 0, nur SQL 0; Summe Sätze 1
    ```
  - Demodaten: 22 Übungen, 82 Spieler mit Plan, 19 189 Slots, **1 Satz**, **0 gespeicherte Wahlen**, 0 Alternativen. Die Demodaten haben also keine gespeicherte Wahl; die Zuordnung über eine Wahl ist am Stack nicht geprüft, nur der verschachtelte Filter und das Blättern.
  - Gegenprobe: dieselbe Kontrolle mit einer Fassung ohne `.eq("training_days.training_plans.player_id", …)`, an den ersten 2 Spielern. Sie liefert je Spieler 19 189 statt 234 Slots. Der Vergleich hat also Zähne, und ohne Filter blättert der Lader auch über 20 Seiten richtig.
  - Nach den Läufen unverändert: `training_exercises` 19189, `training_logs` 1, `exercise_selections` 0, `estimated_1rm` 1969.
- **Mutation Befund 4** (Kopie, `heuteBerlin` mit dem alten Rumpf aus lokalen Teilen), `TZ=Europe/Berlin node scripts/test-heute-berlin.mjs`:
  ```
  FAIL dieselben Fälle unter TZ=UTC (Kindprozess): FAIL heuteBerlin Winter 00:00 |   erwartet "2026-12-28"  erhalten "2026-12-27" | …
  heute-berlin: 1 von 46 Prüfungen fehlgeschlagen (TZ=Europe/Berlin).   exit=1
  ```
  - Ohne gesetzte TZ (System, Berlin) dasselbe: `1 von 45`, Exit 1.
  - Zweite Mutation: `jetztBerlin` nimmt die Stunde des Prozesses. Unter Europe/Berlin ist der Kindprozess rot (`jetztBerlin Winter 00:00 … minuten 1380`), `test-physio-slots` bleibt grün. Darum reicht die Bewachung durch Teil 4.
  - Danach zurückgesetzt; `git diff --no-index` zwischen `src/lib/format.ts` des Worktrees und der Kopie ist leer.
- **Ladezeit** (`…/backend/riegel.mjs`, `analysiereSeite` und `PROTOKOLL` aus `zaehle.mjs`, an der Kopie):
  - vorher (be7f0a7): `/admin/progress {"runden":9,"abfragen":26,"ohneRiegel":18}`; `saetzeJeUebung.ts` :182, :190, :198, :235 als „OHNE RIEGEL“.
  - nachher: `{"runden":9,"abfragen":26,"ohneRiegel":14}`; alle vier „mit Riegel“.
  - `test-ladezeit` ist danach rot in die gute Richtung: `FAIL /admin/progress: ohneRiegel 14, Budget 17 – besser. Budget nachziehen`. Ich habe `budget.json` nicht geschrieben (nicht meine Datei, und an 632f1bd stimmen die Seiten nicht). Probe `--budget` an der Kopie, danach zurückgesetzt. Der Diff zeigt außer `stand` und `summe`:
    - `/admin/progress`: ohneRiegel 17 → 14, abfragen 24 → 26.
    - `/admin/blocks/[blockId]`: abfragen 30 → 25.

    Abfragen sind keine Ratsche; danach `ok – Ladezeit-Ratsche haelt`. **Für den Lead nach der Zusammenführung:** `node scripts/test-ladezeit.mjs --budget`.
- **Gegenproben** (je Ersetzung im echten Text muss die genannte Prüfung rot werden, sonst ist der Test rot):
  - `test-einheit-datum`:
    - fremder Slot und anderer eigener Tag (je „nichts geschrieben“);
    - verschwundener leerer Slot wird doch geschrieben;
    - Notiz zählt nicht als Inhalt;
    - Seite ohne `gemachtAmTag` (= 632f1bd): „Korrektur ohne Wahl: Seite zeigt …“ und „… bleiben unter Bankdrücken“ werden rot. Die `ZEIGE`-Ausgabe der Gegenprobe ist die Spalte „vorher“ der Tabelle oben.
  - `test-saetze-je-uebung`:
    - leere Liste fragt doch;
    - Slots ohne `order("id")`;
    - Slots ohne `range`;
    - ohne Wiederholungssperre;
    - Auswahlliste ohne `nur`-Filter.
  - `test-bestwert`: Rohwerte ungeprüft; Temperatur geprüft.
  - `test-akte-leer`: alter Wortlaut; Normalbetrieb für jeden Status; ohne `hasOwn`.
  - Ein Fehler unterwegs: Die erste Fassung von `test-akte-leer` brach bei der `hasOwn`-Gegenprobe mit einer Ausnahme ab, statt die Prüfung rot zu melden. Jetzt fängt der Test die Ausnahme je Aufruf.
- **Läufe:**
  - `npx tsc --noEmit` im Worktree: Exit 0, ohne Ausgabe, vor und nach den Punkten aus 1b.
  - `npx tsc --noEmit` an der Kopie: Exit 0, zuletzt nach allen Änderungen.
  - Geänderte Tests in beiden Zeitzonen (`TZ=UTC` und `TZ=Europe/Berlin`), an der Kopie, je grün:
    - `einheit-datum: 101 Prüfungen bestanden`; nach 1b 102 (`TZ=UTC` geprüft).
    - `saetze-je-uebung: 44 … (davon 13 Gegenproben)`
    - `bestwert: 54 … (davon 10 Gegenproben)`
    - `uebungswahl: 23 Tests bestanden`
    - `e1rm-tausch: OK – 132 Pruefungen gruen`
    - `physio-slots: alle Tests OK`
    - `heute-berlin: 46 (Europe/Berlin) / 45 (UTC) Prüfungen bestanden`
  - `akte-leer: 9 Prüfungen bestanden (davon 3 Gegenproben)`.
  - `node scripts/check.mjs -q`, erster Gesamtlauf an der Kopie: `ROT – 3 von 124 Pruefungen fehlgeschlagen (199.9 s)`:
    - `test-cod-tests` und `test-messgeraet` lasen den alten Text in `report-actions.ts`. Behoben, siehe oben.
    - `test-ladezeit` „besser“, siehe oben.
  - Zweiter Gesamtlauf: siehe Nachtrag unten.
- Nicht gelaufen: `next build`, Gerät, `next lint`. Den ganzen Gesamtlauf im Worktree an 632f1bd habe ich nicht gemacht: Dort ist `test-heute-berlin` erwartungsgemäß rot (Frontend-Stellen), und die Kopie ist der Stand, der zusammengeführt wird.

**Zeilen für ARCHITEKTUR.md (docs)**
- „Welche Übung gilt beim Öffnen eines Tages (mit Sätzen: die gemachte)?“ → `lib/training/uebungswahl.uebungBeimOeffnen`
- „Rohwerte des letzten Tests im PDF-Bericht (0 ist keine Messung)“ → `lib/diagnostics/rohwerte.rohwerteDesTests`
- „Ist das ein echtes Kalenderdatum?“ → `lib/kalender.istKalenderdatum` (Achtung, zweite Antwort: siehe Befunde)
- „Satz der Akte ohne offene Verletzung“ → `lib/akte.leereVerletzungenText`

Questions raised:
- **Sichtbare Änderungen**, zur Kenntnis für HG und den Lead:
  - der neue Ablehnungssatz bei geändertem Plan (Befund 2);
  - im PDF „—“ statt „0 s“, Textwerte normalisiert („5.10“ wird „5.1“);
  - die Akte sagt „aber keine offene Verletzung“ (1b, Frontend stellt um).
- **Zur Zusammenführung:** `budget.json` nachziehen (siehe Ladezeit). Ab 632f1bd ist `test-heute-berlin` rot, bis be7f0a7 dazukommt.
- Gesundheitsdaten: Die Akte (Art. 9) bekommt nur einen anderen Satz, keine neue Lese- oder Schreibstelle.

Blockers: none

Befunde (zum Festhalten durch den Lead; ich schreibe keine Beads):
- **h** Zweite Antwort auf „ist das ein Kalenderdatum“: `lib/import/leser.ts:154` hat ein eigenes `istKalenderdatum` (über `Date.UTC`, Jahre < 1000 anders), genutzt in `import-actions.ts:79, :211`. Vorschlag: auf `lib/kalender` umstellen, nachdem die Jahresgrenze entschieden ist.
- **h** Entwurf nach geändertem Plan: `TrainingDayView` mischt den Entwurf nach Slot-Kennung. Legt der Betreuer den Tag neu an, sind die Eingaben nach dem Neuladen nicht mehr zu sehen, obwohl sie im Speicher stehen (Frontend).
- **h** `coreSave` schreibt den e1RM unter einer `exercise_id`, die kein Kandidat des Slots ist (aus Durchgang 1, weiter offen). Der Weg: Der Betreuer tauscht die Plan-Übung, während die Seite offen ist; der Slot bleibt, die Übung des Eintrags ist veraltet.
- **h** `buildTrainingDay` fragt den Wahlverlauf auch für Slots ab, deren Übung wegen Sätzen am Tag schon feststeht. Kostet eine Runde nur, wenn alle offenen Slots so sind (Ladezeit, klein).
- Weiter offen aus Durchgang 1: `setExerciseSelectionForPlayer` ohne `darfAthlet` (a?).

Blocked tool calls: none

Zurückgelassen in der Scratch-Ablage `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-b3/backend/` (vom Lead zu übernehmen oder zu verwerfen):
- Ordner `kopie/`: be7f0a7 mit meinen Dateien, `node_modules` als Symlink. Meine Mutationen sind dort zurückgesetzt.
- `be7f0a7.tar`, `budget-be7f0a7.json`, `heute-be7f0a7.mjs`;
- Skripte und Ausgaben: `scan-variable.mjs`, `riegel.mjs`, `runden-vorher.json`, `stack-saetze.mjs`, `vergleiche.mjs`, `stack-lader.txt`, `stack-lader-ohne-filter.txt`, `stack-sql-spieler.txt`, `stack-sql-uebung.txt`, `check-kopie.txt`, `check-kopie-2.txt`, `neu-alleSeiten.txt` (leer, Versehen);
- dieser Bericht.

Im Worktree liegen nur meine geänderten und zwei neue Dateien (`src/lib/diagnostics/rohwerte.ts`, `scripts/test-akte-leer.mjs`), nichts committet.

**Nachtrag, Gesamtlauf und Typen nach allen Änderungen (auch 1b):**
- Zweiter Gesamtlauf `node scripts/check.mjs -q` an der Kopie (be7f0a7 und meine Dateien): Das ist ein zweiter Lauf, weil der erste meine Verschiebung als rot gemeldet hatte.
  ```
  ── test-ladezeit.mjs
     FAIL /admin/progress: ohneRiegel 14, Budget 17 – besser. Budget nachziehen: node scripts/test-ladezeit.mjs --budget
  ROT – 1 von 125 Pruefungen fehlgeschlagen (231.4 s)
  ```
  Rot ist also nur noch die Ratsche in die gute Richtung; sie wird mit `--budget` nach der Zusammenführung grün. Alles andere ist grün, `tsc` eingeschlossen.
- `npx tsc --noEmit` im Worktree nach den Punkten aus 1b: Exit 0, ohne Ausgabe.
- `TZ=Europe/Berlin` an der Kopie: `einheit-datum: 102 Prüfungen bestanden`, `akte-leer: 9 Prüfungen bestanden (davon 3 Gegenproben)`.


### Zusammenführung (Lead)
Backend 2 als 1542788, Budget f8deb4f auf dem Task-Branch.


## Frontend report — ath-pz7.16 (Pass 2)

Did:
- `src/components/akte/AkteView.tsx`: ruft jetzt `leereVerletzungenText` aus `@/lib/akte` (dem Import dort zugefügt). Die lokale Funktion samt Kommentar ist gestrichen, ebenso der Import `INJURY_LABELS, type InjuryStatus` aus `@/lib/types`. Beide wurden nur von der lokalen Funktion benutzt (grep vor dem Streichen: Zeilen 23, 28, 35).
- `src/components/monitoring/tracker/SpielReferenzEinstellungen.tsx`: `istKalenderdatum` kommt jetzt aus `@/lib/kalender` statt aus `@/lib/training/einheitDatum`.
- **Nicht getan:** das Re-Export `export { istKalenderdatum }` samt Kommentar in `src/lib/training/einheitDatum.ts:45-47` steht noch. Grund unter Blockers.

Why: Die lokale Kopie sagte noch den alten Satz („noch keine Verletzung angelegt“) neben der geprüften Fassung in `lib/akte` (Familie „Zweite Antwort auf dieselbe Frage“, Review Runde 1 Teil B). Die Komponente ruft jetzt die eine Antwort. Der Import aus `einheitDatum` war nur ein Umweg über das Re-Export.

Evidence:
- `npx tsc --noEmit`: Exit 0, keine Ausgabe.
- `node scripts/check.mjs`: „GRUEN – tsc und 124 Testskripte (251.9 s)“.
- `scripts/stack-env.sh npx next build`: erfolgreich (Compiled successfully, 71/71 Seiten). First Load JS von `/admin/monitoring/tracker/einrichtung`: **108 kB** (Seite 7.75 kB), vorher 109 kB. Die Zahl ist der Build-Ausgabe entnommen, nicht geschätzt; ob die Änderung von 1 kB von diesem Pass kommt, habe ich nicht getrennt gemessen. Akte-Seiten `/admin/akte/[playerId]` und `/physio/akte/[playerId]`: 219 kB (kein Vorher-Wert in meinem Auftrag).
- Check und Build liefen nacheinander, nie zugleich.
- Nicht geprüft: Aussehen (kein device-Durchgang in diesem Pass). Die Texte der Akte ändern sich sichtbar: statt „noch keine Verletzung angelegt“ steht jetzt der Wortlaut aus `lib/akte` („…aber keine offene Verletzung angelegt.“ bzw. „Keine offene Verletzung angelegt.“ bei unbekanntem Status). Das ist gewollt, aber device hat es nicht gesehen.

Questions raised: none

Blockers:
- Das Re-Export in `einheitDatum.ts` hat einen Nutzer: `scripts/test-einheit-datum.mjs:80` zieht `istKalenderdatum` per Destrukturierung aus `src/lib/training/einheitDatum.ts`, Zeile 96 vergleicht es mit der Funktion aus `lib/kalender`, die Zeilen 97–105 rufen es neunmal auf. Ohne Re-Export wäre `istKalenderdatum` dort `undefined` und das Testskript fiele mit TypeError um. Das Skript gehört backend, nicht mir, und mein Auftrag lautet „nichts sonst“. Deshalb ist das Re-Export stehen geblieben. Sonst nutzt niemand das Re-Export (`src/`: `import-actions.ts` und `leser.ts` haben eine eigene Funktion gleichen Namens in `lib/import/leser`, `test-import.mjs` ebenso).
- Vorschlag an den Lead: backend ändert in `scripts/test-einheit-datum.mjs` Zeile 80 auf Import aus `lib/kalender.ts` (Zeile 96, der Gleichheitscheck mit sich selbst, entfällt dann), danach streicht ein Pass die drei Zeilen 45–47 in `einheitDatum.ts`. Die zweite Funktion gleichen Namens in `lib/import/leser.ts:154` (`istKalenderdatum(iso: string): boolean`, eigene Fassung neben der in `lib/kalender.ts:64`) ist ein eigener Befund „zweite Antwort“; ich habe sie nicht angefasst und nicht geprüft, ob sie dasselbe rechnet.

Blocked tool calls: none


Lead: committet als b6198a6. check.mjs (124 Skripte) und next build grün an diesem Stand. Das Re-Export in einheitDatum bleibt, steht in ath-33j.


### Review, Runde 2 (an 3e2d504)

## Critical review — ath-pz7.16 (Runde 2: die Fixes aus Runde 1)
Reviewing: diff `be7f0a7...3e2d504` at 3e2d504, depth standard, round 2
Verdict: concerns

Kurz: Der Fall aus Befund 1 ist behoben: Ein Tag mit Sätzen und ohne Slot-Wahl öffnet mit der Übung, unter der die Sätze stehen. Das gilt auch für Betreuer, für zwei Slots derselben Übung und für den Trainingsmodus. Befund 2 hält. Fremde und verschwundene Slots schreiben nichts, auch keine Wahl, keine Notiz, keinen e1RM und keine Sitzung. Der Satz stimmt im ehrlichen Fall. Befund 4 beißt jetzt auch unter Europe/Berlin, das habe ich per Mutation nachgeprüft. Befund 7 ist für normale Werte gleich der alten Liste.

Zwei Befunde der Klasse a bleiben, beide im Diff:
- Ein alter Tag wird weiter auf die falsche Übung umgeschrieben, wenn der Trainer die Alternative entfernt hat, mit der trainiert wurde. Das ist die Ordnung „Alternative entfernt“ aus der Liste.
- Die neue Wiederholungssperre in `alleSeiten` wirft bei ehrlichen Daten.

Dazu kommen zwei Fälle, in denen der e1RM unter einer veralteten Übung landet, und zwei offene Achsen der Kontrollen.

Findings:

  - src/lib/training/uebungswahl.ts:123 (`uebungBeimOeffnen`) mit src/lib/trainingDay.ts:442-447, src/app/training/actions.ts:278-294 (`wahlNachEintrag` → `waehleUebung`)
    Problem: `uebungBeimOeffnen` nimmt die gemachte Übung nur, wenn sie noch Kandidat des Slots ist. Hat der Trainer die Alternative X entfernt, mit der der Athlet an diesem Tag trainiert hat (Slot-Wahl X, Sätze unter X), entscheidet `gewaehlteUebung`. Die Seite zeigt dann die Vorgabe oder eine Übung aus dem Verlauf. Eine Korrektur geht danach so weiter:
    - `wahlNachEintrag` hält die gezeigte Übung als Wahl fest.
    - `waehleUebung` zieht den e1RM des Tages von X dorthin.
    - Sätze und e1RM stehen danach auf Fortschritt und PDF unter einer Übung, die nicht gemacht wurde.

    Das ist dieselbe Form wie Befund 1 aus Runde 1, nur in dieser Ordnung. Vor ath-pz7.16 (e390ebc) blieben die Sätze unter X, nur der e1RM stand doppelt. Die Aufgabe macht den Fall also schlimmer. `test-uebungswahl.mjs` schreibt das falsche Verhalten sogar fest: „gemachte Übung nicht mehr wählbar: wie gewaehlteUebung“ erwartet CP aus dem Verlauf.
    · Trigger: Probe P1 und P1b (`kopie-r2/scripts/probe-r2.mjs`, echte Aktionsdatei, echtes `buildTrainingDay`, echter Umzug):
      - P1: Woche 1 mit Chestpress trainiert (Slot-Wahl CP, e1RM CP 76). Danach entfernt der Trainer CP aus dem Slot (`removeAlternative`, je Slot, auch an vergangenen Wochen möglich). Die Seite zeigt `bankdruecken`. Der Athlet korrigiert eine Wiederholung und speichert. Danach: Wahl `bankdruecken`, gemachte Übung `bankdruecken`, e1RM `[["bankdruecken",78]]`, CP ist weg.
      - P1b: Wie P1, aber KH bleibt Alternative, und ein anderer Slot mit KH steht im Verlauf. Die Seite zeigt `kurzhantel`, und nach der Korrektur steht der ganze Tag unter Kurzhantel. Diese Übung war an dem Tag weder gemacht noch die Vorgabe.
    · Fix: Für einen Tag mit Sätzen gibt `uebungBeimOeffnen` `gemachtAmTag` zurück, auch wenn diese Übung nicht mehr wählbar ist. Die Bedingung `kandidaten.includes` fällt weg. `buildTrainingDay` braucht dafür die Zeile dieser Übung: Sie kann in Phase B in die Abfrage `exercise_selections` eingebettet werden (`exercise_selections(…, exercises(…))`), ohne zusätzliche Runde. Dann ist die gezeigte Übung X. `wahlNachEintrag` gibt `null` zurück (X ist kein Kandidat aus Plan und Alternativen), und der e1RM landet unter X, wie die Sätze. Den Testfall in `test-uebungswahl` umdrehen und die Umdrehung im Bericht nennen (Konventionen A: ein Kriterium, das den Fehler festschreibt). Dazu einen Fall P1 in `test-einheit-datum` Teil D mit Gegenprobe. Ob X in der Auswahlliste mit einem Hinweis erscheint, ist sichtbar und gehört zu HG/Frontend.
    · Owner: backend
    · Class: a — Jeder Athlet, der einen alten Tag korrigiert, nachdem der Trainer dort die gemachte Alternative entfernt hat, schreibt Sätze und e1RM dieses Tages unter eine andere Übung um; HG sieht das auf /admin/progress und im PDF. Wie oft das in den echten Daten vorkommt, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage zählt die betroffenen Slots: `select count(*) from public.exercise_selections s join public.training_exercises t on t.id = s.training_exercise_id where s.exercise_id <> t.exercise_id and not exists (select 1 from public.training_exercise_alternatives a where a.training_exercise_id = t.id and a.exercise_id = s.exercise_id) and exists (select 1 from public.training_logs l where l.training_exercise_id = t.id and l.player_id = s.player_id);`
    · In diff: ja

  - src/lib/training/saetzeJeUebung.ts:169-174 (Wiederholungssperre in `alleSeiten`) mit :251-260 (`uebungenMitE1rm`)
    Problem: Die Sperre vergleicht die erste Zeile jeder Seite mit der ersten Zeile von Seite 1. Ihre Annahme lautet „eindeutiger Schlüssel“. `uebungenMitE1rm` sortiert zwar nach `id`, wählt `id` aber nicht aus. Die Zeilen sind nur `{exercise_id, exercises:{name}}` und wiederholen sich ständig. Hat ein Spieler mehr als 1 000 e1RM-Zeilen und gehört Zeile 1001 zur selben Übung wie Zeile 1, wirft der Lader. Dann zeigt /admin/progress die Fehlerseite statt der Seite. Beim Export mit `nur` gehören alle Zeilen zu einer Übung. Dort wirft der Lader also immer, sobald es mehr als 1 000 e1RM-Zeilen dieser Übung gibt. `test-saetze-je-uebung` sieht das nicht: Seine Attrappe gibt ganze Zeilen mit `id` zurück statt der gewählten Spalten, ist also freundlicher als PostgREST. Die Auswahlliste prüft es nur mit drei Zeilen.
    · Trigger: Probe `seiten-r2.mjs`. Eine Attrappe gibt nur die gewählten Spalten zurück und beachtet `range`, darauf läuft das echte `uebungenMitE1rm`:
      - 1 200 Zeilen, 3 Übungen im Wechsel: ok, weil 1000 mod 3 = 1.
      - 1 200 Zeilen, 2 Übungen im Wechsel: „WIRFT estimated_1rm: Seite ab 1000 wiederholt die erste“.
      - 1 001 Zeilen einer Übung, `nur=bd`: wirft.
      - 999 Zeilen: ok.
    · Fix: `id` in die Auswahl beider e1RM-Abfragen von `saetzeJeUebung` aufnehmen (`select("id, exercise_id, exercises(name)")`, Verlauf `select("id, exercise_id, log_date, e1rm_value")`). Dann stimmt die Annahme der Sperre. Die Attrappe im Test soll die Auswahl nachbilden, dazu ein Fall mit über 1 000 Zeilen einer Übung.
    · Owner: backend
    · Class: a — Für jeden Spieler mit über 1 000 e1RM-Zeilen (bei gleicher Übung in Zeile 1 und 1001), und beim Export einer Übung mit über 1 000 Zeilen, sehen Betreuer statt Fortschritt bzw. Export einen Fehler. Ob heute schon ein Spieler so viele Zeilen hat, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfragen bestätigen oder widerlegen sie: `select player_id, count(*) from public.estimated_1rm group by player_id having count(*) > 900 order by 2 desc;` und `select player_id, exercise_id, count(*) from public.estimated_1rm group by player_id, exercise_id having count(*) > 900 order by 3 desc;`. Ist beides leer, kommt der Fall mit dem Wachstum der Daten von selbst, ohne dass jemand etwas ändert.
    · In diff: ja

  - src/app/training/actions.ts:296-368 (`coreSave`, e1RM unter `entry.exercise_id`)
    Problem: Der e1RM wird unter der Übung geschrieben, die das Gerät schickt, ohne Abgleich mit dem Slot. Tauscht der Trainer die Plan-Übung (Planeditor oder Live, `tauschePlanUebung`), während die Seite des Athleten offen ist, landet der e1RM unter der alten Übung. Die Sätze stehen dann unter der neuen. Backend hat das in Durchgang 2 als h genannt. Es gehört aber zur Ordnung „Plan-Übung vom Trainer ersetzt“ aus der Liste, und es ist erreichbar.
    · Trigger: Probe P5: Die Seite zeigt Bankdrücken, danach tauscht der Trainer auf Kurzhantel (der Umzug zieht den e1RM mit), dann speichert der Athlet die Korrektur. Ergebnis: „Training gespeichert.“, gemachte Übung `kurzhantel`, e1RM `[["bankdruecken",78],["kurzhantel",76]]`. Am selben Tag stehen also zwei Maximalwerte, einer davon unter einer Übung ohne Sätze.
    · Fix: In `coreSave` neben der Slotprüfung, vor dem ersten Schreiben: Trägt ein Eintrag Sätze und ist `entry.exercise_id` weder Plan-Übung noch Alternative noch eigene Slot-Wahl, wird die ganze Speicherung mit dem Satz aus Befund 2 abgelehnt. Der Satz stimmt hier wörtlich, denn der Plan wurde geändert. Das kostet keine zusätzliche Runde, die Slotzeile hat alles. Es schließt auch den Weg, mit einer selbst gebauten Anfrage einen e1RM unter einer beliebigen Übung abzulegen. Zusammen mit dem Fix oben gilt dann: Eigene Slot-Wahl X ist erlaubt, P1 läuft durch.
    · Owner: backend
    · Class: a — Wechselt ein Betreuer in Live oder im Planeditor eine Übung, während der Athlet trainiert, steht der Tag auf /admin/progress mit einem e1RM unter einer Übung, zu der es keine Sätze gibt.
    · In diff: Funktion ja, Verhalten älter

  - scripts/test-einheit-datum.mjs:307-321 (Slotprüfung als Kontrolle)
    Problem: Keine Prüfung verlangt, dass die Ablehnung vor der Wahl eines gültigen Nachbarn kommt. Der Kommentar in `coreSave` verspricht „die ganze Speicherung, ohne Teilstand“. Der Fall „verschwundener Slot mit Sätzen neben gültigem“ nutzt als Nachbar aber die Plan-Übung, und dafür wird ohnehin keine Wahl geschrieben.
    · Trigger: Mutation in der Kopie: Den Ablehnungsblock hinter die Schleife `for (const w of wahlen)` verschoben. Ergebnis: `einheit-datum: 102 Prüfungen bestanden`, Exit 0. Der Test bleibt grün, obwohl dann Wahl und Umzug des Nachbarn vor der Ablehnung geschrieben würden.
    · Fix: Im genannten Fall den gültigen Nachbarn mit einer Alternative eintragen (`eintrag("s1", CP)`), Prüfung „nichts geschrieben“. Dazu eine Gegenprobe, die den Block hinter die Wahl verschiebt.
    · Owner: backend
    · Class: h — Der Code stimmt heute, die Kontrolle könnte die Reihenfolge stärker bewachen.
    · In diff: ja

  - scripts/test-heute-berlin.mjs:195-240 (Form F) und :177-183 (`FORMEN`)
    Problem: Form F schließt die drei Stellen aus Runde 1 und ihre Varianten (Zuweisung ohne `const`, Lesen über `dateKey`/`mondayOf`/`acwrStichtag`, verschachtelte Rümpfe). Die Klasse „heute aus der Uhr des Prozesses“ ist damit aber nicht geschlossen. Offen bleiben diese Formen:
    - `new Date().toLocaleDateString(…)` ohne `timeZone`, auch über eine Variable. `BlockCreateForm` stand so da und wurde nur von Hand gefunden.
    - `getUTC*` auf „jetzt“ (UTC-Tag des Servers).
    - `new Date(Date.now())` mit `get*`: `new Date(<Argument>)` zählt ausdrücklich nicht.
    - „jetzt“ über einen Helfer oder einen zweiten Namen (`const d = jetzt(); d.getDate()`, `const e = d`).
    - Leser außerhalb der festen Menge `KALENDER_LESER`.
    - `toISOString().substring(0, 10)` und `split("T").at(0)`.

    Per grep über `src/` hat heute keine dieser Formen einen Treffer auf „jetzt“. Die vorhandenen `getUTC*` lesen Tagesschlüssel, keine Uhr. „0 offen“ stimmt also für den heutigen Stand, schützt vor diesen Formen aber nicht.
    · Trigger: Lesen des Scanners und grep (siehe Evidence).
    · Fix: Bei Bedarf `toLocale(Date)?String\(` auf einer Uhr ohne `timeZone` und `getUTC*` in Form F aufnehmen. Den Rest als benannte Grenze in den Kopf des Tests schreiben.
    · Owner: backend
    · Class: h — Kein Treffer heute. Es bleibt eine Achse der Kontrolle, die stärker sein könnte.
    · In diff: ja

  - src/components/training/TrainingDayView.tsx:1418-1439, :1612-1617 (outside the list)
    Problem: Nach `router.refresh()` kommen die neuen Slots als `exercises` herein, der Zustand `form` behält die alten Schlüssel. Das Refresh kommt nach jeder Übungswahl, :2368 und :3121. `handleSave` baut die Einträge nur aus den aktuellen `exercises`. Eingaben zu einem Slot, den der Trainer inzwischen ersetzt hat, gehen deshalb weder mit noch werden sie abgelehnt. Die Meldung lautet dann „Training gespeichert.“, und der Entwurf wird gelöscht. Die Ablehnung aus Befund 2 greift nur, solange die Seite nicht neu geladen wurde. Sichtbar ist der Verlust immerhin, denn die Eingaben verschwinden beim Refresh aus der Ansicht.
    · Trigger: Der Trainer legt den Tag neu an, während der Athlet trainiert. Der Athlet stellt danach eine Übung um (Refresh) und speichert.
    · Fix: Frontend: Beim Speichern Einträge auch für Schlüssel in `form` bzw. `notes` mitschicken, die nicht mehr in `exercises` stehen. Dann lehnt der Server mit dem Satz aus Befund 2 ab. Das erweitert Backends h-Befund „Entwurf nach geändertem Plan“.
    · Owner: frontend
    · Class: h — Selten, und der Verlust ist zu sehen. Die Lücke ist älter als der Diff.
    · In diff: nein

Class closed:
- Slotprüfung (Befund 2): Fremder Slot, Slot eines anderen eigenen Tages, verschwundener Slot mit Sätzen oder nur mit Notiz und leerer verschwundener Slot sind geschlossen, je mit Gegenprobe. Offen ist die Achse Reihenfolge Ablehnung vor Wahl des Nachbarn (Befund 4 oben, h).
- Teil D, Korrektur eines alten Tags (Befund 1): Der Fall ohne Wahl ist geschlossen, mit Gegenprobe an `trainingDay`. Offen sind die Achsen „Alternative entfernt“, die `test-uebungswahl` sogar falsch festschreibt (a, oben), und „Plan-Übung ersetzt bei offener Seite“ (a, oben). Betreuer und zwei Slots derselben Übung sind ungetestet, halten aber in der Probe (P2, P3).
- Sperrtest (Befund 3): Die gemeldeten Formen sind geschlossen, die Klasse nicht. Die offenen Formen stehen oben (h).
- Kindprozess unter UTC (Befund 4): geschlossen. Mutation unter Europe/Berlin wird rot, nur über diese Prüfung. Fehlt die Datei, stürzt das Kind ab oder kann es nicht starten, ist der Status ≠ 0 bzw. `null`, und der Test wird rot. Läuft der Hauptprozess schon in UTC, entfällt das Kind zu Recht.
- `test-saetze-je-uebung` (Befund 6): leere Liste, `order` und `range` sind geschlossen. Offen ist die Achse Projektion der Auswahl: Die Attrappe liefert ganze Zeilen und verdeckt so den a-Befund zur Sperre.

Evidence:
- **Befund 1, gelesen:**
  - `trainingDay.ts:442-447`: `gemachtAmTag` steht nur, wenn am `logDate` Sätze im Slot sind (`logsByTex`, Abfrage :189-195 auf `log_date = logDate`). Es ist `gemachteUebung(primaryId, Slot-Wahl)`, dieselbe Regel wie in Fortschritt und PDF.
  - `uebungswahl.ts:117-125`. Die Seite ist die einzige Quelle der Übung im Formular: `handleSave` (:1612-1617) nimmt `ex.exercise_id` aus `exercises`. Der Entwurf im localStorage (:1262-1331) speichert nur `form`, `notes`, Dauer, Position und Uhr, keine Übung. Ein alter Entwurf kann also keine andere Übung mitbringen.
  - Der Trainingsmodus ist derselbe Baustein mit `vollbild`, dieselbe Speicherlogik (:1102). Die Betreuer-Erfassung (`admin/live/[dayId]`) ruft dasselbe `buildTrainingDay`.
  - Rest: Ein Tab, der vor dem Ausrollen dieses Fixes geöffnet war, trägt noch die alte Übung. Das ist ein Übergang, kein Befund.
  - „Sätze gelöscht und neu eingetragen“: `coreSave` löscht nur innerhalb von `filled.length > 0`. Auf null Sätze lässt sich ein Slot nicht leeren, die Sätze am Tag bleiben, und damit gilt die gemachte Übung.
  - „Nur Notiz“: Eine Wahl entsteht nur bei Sätzen mit Inhalt (:281).
- **Proben** (`kopie-r2/scripts/probe-r2.mjs`, Kopie von `test-einheit-datum.mjs` mit angehängtem Block; echte Aktionsdatei, echtes `buildTrainingDay`, echter `waehleUebung`/`planeUmzug`; Attrappe `lebend` aus dem Test). Ausgabe wörtlich:
  ```
  PROBE P1 vorher: {"seite":[["k1","bankdruecken"]],"gemacht":{"k1":"chestpress"},"e1":[["chestpress",76]]}
  PROBE P1 nach Korrektur: {"r":{"ok":true,"message":"Training gespeichert."},"seite":[["k1","bankdruecken"]],"wahl":[{"player_id":"A","training_exercise_id":"k1","exercise_id":"bankdruecken",…}],"gemacht":{"k1":"bankdruecken"},"e1":[["bankdruecken",78]]}
  PROBE P1b vorher: {"seite":[["k1","kurzhantel"],["k1x","kurzhantel"]],"gemacht":{"k1":"chestpress"},"e1":[["chestpress",76]]}
  PROBE P1b nach Korrektur: {"seite":[["k1","kurzhantel"],["k1x","kurzhantel"]],"gemacht":{"k1":"kurzhantel"},"e1":[["kurzhantel",78]]}
  PROBE P2 Betreuer: {"ex":"bankdruecken","r":{"ok":true,"message":"Training gespeichert."},"gemacht":{"k1":"bankdruecken"},"wahl":0,"e1":[["bankdruecken",78]]}
  PROBE P3 vorher: {"seite":[["k1","bankdruecken"],["k1b","chestpress"]],"gemacht":{"k1":"bankdruecken","k1b":"chestpress"},"e1":[["bankdruecken",76],["chestpress",50.7]]}
  PROBE P3 nach Korrektur: {"r":{"ok":true,…},"seite":[["k1","bankdruecken"],["k1b","chestpress"]],"gemacht":{"k1":"bankdruecken","k1b":"chestpress"},"e1":[["bankdruecken",78],["chestpress",52]]}
  PROBE P4 Plan getauscht: {"ex":"kurzhantel","gemacht":{"k1":"kurzhantel"},"e1":[["kurzhantel",78]]}
  PROBE P5 veraltete Seite: {"ex":"bankdruecken","r":{"ok":true,…},"gemacht":{"k1":"kurzhantel"},"e1":[["bankdruecken",78],["kurzhantel",76]]}
  einheit-datum: 102 Prüfungen bestanden (TZ=System).
  ```
  Was die Proben zeigen:
  - P2 (Betreuer stellvertretend), P3 (zwei Slots derselben Übung, einer mit Wahl) und P4 (Plan-Übung getauscht, Seite neu geladen) halten.
  - P1 und P1b zeigen den ersten Befund, P5 den dritten.
  - P4 und P5 stellen den Umzug von `tauschePlanUebung` (Art `plan`) von Hand nach. Die Attrappe bettet `training_days(training_plans(...))` nicht ein, deshalb läuft `tauschePlanUebung` nicht selbst.
- **Befund 2, gelesen** (`actions.ts:221-298`):
  - Die Slots sind auf `day_id = dayId` gelesen. Abgelehnt wird vor dem ersten Schreiben.
  - Ein leerer Eintrag zu einem fremden Slot wird in der Wahl-Schleife übersprungen (`!slot`) und ebenso in der Schreibschleife (:298). Damit gibt es für ihn keine Sätze, keine Löschung, keinen e1RM und keine Notiz.
  - `anyContent` zählt nur Einträge mit Inhalt, und die sind dann schon abgelehnt.
  - Die Sitzung gehört zum geprüften `dayId`.
- **Der Satz aus Befund 2:**
  - Er stimmt im ehrlichen Fall (Slot gelöscht, Tag neu angelegt).
  - Er stimmt für Betreuer, denn der Entwurfsschlüssel enthält den Spieler (:1262).
  - Er stimmt im Trainingsmodus: Der Fehler steht im Abschluss (`fehler`, :3015), die Eingaben bleiben im Zustand und im Entwurf. Nach dem Neuladen fallen sie weg, wie der Satz sagt.
  - Ein Fehlalarm durch Leserechte ist ausgeschlossen. `tex_select` (0138:207-210) verlangt nur den sichtbaren Tag, und ohne sichtbaren Tag lädt schon `buildTrainingDay` nichts. Seite und Prüfung sehen dieselben Slots.
- **Befund 4, Mutation** (Kopie `kopie-r2`, `heuteBerlin` mit lokalen Datumsteilen), `TZ=Europe/Berlin node scripts/test-heute-berlin.mjs`:
  ```
  FAIL dieselben Fälle unter TZ=UTC (Kindprozess): FAIL heuteBerlin Winter 00:00 |   erwartet "2026-12-28"  erhalten "2026-12-27" | …
    erwartet 0  erhalten 1
  heute-berlin: 1 von 46 Prüfungen fehlgeschlagen (TZ=Europe/Berlin).   (Exit 1)
  ```
  Rot wird die Prüfung des Kindprozesses, wie beabsichtigt. Zurückgesetzt, `git diff --no-index` zwischen `src/` des Worktrees und der Kopie danach leer.
- **Befund 3, grep:**
  - Abfrage `toISOString().substring/substr`, `split("T").`, `toJSON().slice`, `getUTC*`: Die Treffer liegen nur in `cmj/entry`, `submax/entry` (schon als h genannt), `DatumChip`, `startseiteBetreuer`, `kalender`, `rueckblick`, `weekBoard`, `baseline` und `import/leser`. Alle lesen einen Tagesschlüssel oder eine UTC-Mitternacht, keine Uhr.
  - Abfrage `toLocaleDateString`/`toLocaleString`/`Intl.DateTimeFormat`/`new Date(Date.now())`: Auf einer Uhr steht nur `toLocaleString(…, { timeZone: "Europe/Berlin" })`. Der Rest formatiert Zahlen oder `parseDate(…)`.
- **Befund 7** (`rohwerte-r2.mjs`): 20 000 zufällige Datensätze. Alle Messspalten haben Werte aus {0,01; 1; 1,5; 1,73; 5,1; 32,25; 78,4; 180; 2300,5; null; undefined}, Temperatur {null, 0, −3,5, 21} und Druck {null, 0, 1013}. Ergebnis: „20000 von 20000 Datensätzen gleich“ mit der alten Liste aus be7f0a7, wörtlich nachgebaut. Abweichungen gibt es nur bei Sonderwerten:
  - 0 und −1 werden „—“, die COD-Zeile fehlt dann.
  - `"5.10"` wird „5.1 s“.
  - `"abc"`, `""`, NaN und Infinity werden „—“.

  Temperatur 0 und −3,5 bleiben stehen. Alle `COD_TESTS`-Schlüssel sind Zeiten, also ist kein Wert ≤ 0 erlaubt.
- **`match({})`**: Laut postgrest-js `index.cjs:2848-2853` hängt `match` je Eintrag ein `eq.` an, `{}` hängt nichts an. Mit Wert ist das dasselbe wie `.eq`.
- **Ladezeit:**
  - `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte (11.4 s)`.
  - `budget.json` nachgerechnet: Die Summe der Abfragen 742 → 739 ist −5 (`/admin/blocks/[blockId]`) + 2 (`/admin/progress`). Ohne Riegel 340 → 337 ist −3 (`/admin/progress` 17 → 14). Die Commit-Nachricht stimmt.
- **Läufe am Stand 3e2d504:** `node scripts/check.mjs heute` → `GRUEN – tsc und 2 Testskripte (6.4 s)`. In der Kopie, deren `src/` und `scripts/` gleich dem Stand sind: `einheit-datum: 102 Prüfungen bestanden`.
- **Bericht Backend Durchgang 2:** Die Zahlen zu Gegenproben und Läufen habe ich an den Stellen nachgelesen, die ich geprüft habe; sie stimmen. Das Feld `Blocked tool calls` ist vorhanden.
- **Projekt unberührt** (nach allen Läufen):
  ```
  $ git diff --exit-code
  (keine Ausgabe, Exit 0)
  $ git status --untracked-files=all
  On branch review/ath-pz716-crit
  nothing to commit, working tree clean
  ```

Not checked:
- Die Seiten aus Teil B (AkteView, SpielReferenzEinstellungen, die Weitergabe in `einheitDatum`), laut Auftrag kein Befund.
- `tauschePlanUebung` selbst in der Probe (Umzug von Hand nachgestellt, siehe oben).
- Einheiten-Plan mit nicht gesichertem `logged_date` nach einem gescheiterten Datumsschreiben: Die Seite öffnet dann mit „heute“, und `planeUmzug` nimmt alle Tage des Slots. Nur gelesen, keine Probe, Randfall.
- `next build`, `next lint`, Gerät, der Stack und `check.mjs` gesamt: nicht gelaufen.
- Die Physio-Seiten und `uebersicht` aus Befund 3 (Frontend, be7f0a7): In Runde 1 Teil B geprüft, hier nicht wiederholt.

Blocked tool calls: none

Zurückgelassen in der Scratch-Ablage `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-crit/critical/` (vom Lead zu übernehmen oder zu verwerfen):
- `kopie-r2/`: Kopie des Worktrees an 3e2d504 ohne `.git`, `.next` und `node_modules`, mit `node_modules` als Symlink. Darin `scripts/probe-r2.mjs`. Beide Mutationen sind zurückgesetzt, `src/` ist gleich dem Worktree.
- `rohwerte-r2.mjs`, `seiten-r2.mjs`.
- dieser Bericht.


### Entscheidung des Leads nach Runde 2
Drei Klasse-a-Befunde im Diff: ein Fix-Durchgang (Backend 3), dann Runde 3 nur dazu. Die zwei h zu den Tests gehen im selben Durchgang mit. Der Frontend-Befund (Eingaben zu ersetztem Slot nach router.refresh) steht in ath-33j. Eine entfernte Alternative, mit der an dem Tag trainiert wurde, erscheint als gewählte Übung ohne neuen Hinweistext.


## Backend report — ath-pz7.16 (Durchgang 3: Befunde 1–5 aus critical Runde 2)

Worktree `/Users/lukaslue/orca/workspaces/athlenergy/ath-pz716`, Branch `task/ath-pz7.16-rechenfehler`, Basis b6198a6. Nichts committet. Geändert: 9 Dateien (`git diff --stat`: 583 Zeilen dazu, 60 weg).

Did:

- **Befund 1 (a): Alternative entfernt, alter Tag mit Sätzen.**
  - `src/lib/training/uebungswahl.ts` `uebungBeimOeffnen`: Stehen am Tag Sätze, gilt `gemachtAmTag` auch dann, wenn die Übung kein Kandidat mehr ist. Die Bedingung `kandidaten.includes` ist weg. Die Köpfe von `uebungBeimOeffnen` und `wahlNachEintrag` erklären den Anlass und den Rückweg.
  - `src/lib/trainingDay.ts`, Phase B: Die Abfrage `exercise_selections` bettet jetzt `exercises(…)` ein, mit denselben Spalten wie die Kandidaten. Dafür kommt keine Runde und keine Abfrage dazu. Die Zeile kommt nur dort in `candById`, wo am Tag Sätze im Slot stehen. So wachsen die e1RM- und Rückblick-Abfragen der Phase C nicht für jeden Slot mit alter Wahl.
  - Die Kennung der Übung kommt jetzt aus der Regel, nicht aus der geladenen Zeile (`eid = effectiveId ?? eff?.id`). `eff` fällt nur bei der Plan-Übung auf `t.exercises` zurück. Fehlte die Zeile einer entfernten Alternative, stünde sonst wieder die Plan-Übung da. Das wäre derselbe Fehler. Nach 0009:21 (`on delete cascade`) und 0001:181-182 (`exercises_select` für jeden Angemeldeten) kann die Zeile nicht fehlen. Fehlte sie doch, stünde „Übung“ ohne Werte da statt einer falschen Übung.
  - **Was das Auswahlfeld zeigt:** `options` enthält jetzt immer die gezeigte Übung. Ist sie eine entfernte Alternative, kommt sie hinten an die Kandidaten, mit Namen und Label aus ihrer Zeile. Das Feld (`TrainingDayView.tsx:2350-2376`, ein `<select value={ex.exercise_id}>`; im Trainingsmodus `Werkzeuge` mit `gewaehlt`) zeigt sie also als gewählte Übung, ohne Hinweistext, wie entschieden.
    - Vorher stand ein `<select>` mit einem Wert, den keine Option trug. Der Browser zeigt dann die erste Option, also die Vorgabe.
    - Sichtbare Änderung, mit Zahlen aus dem Test (Fall 5): Optionen vorher `[bankdruecken]` (1, das Feld war ausgeblendet, `options.length > 1`), nachher `[bankdruecken, chestpress]` (2, das Feld steht da und zeigt Chestpress).
  - **Wechsel auf eine erlaubte Übung:** Er geht weiter über `setExerciseSelection` → `waehleUebung`. Im Test (Fall 5) danach: Seite Bankdrücken, Optionen `[bankdruecken]`, Wahl, Sätze und e1RM unter Bankdrücken. Die entfernte Übung fällt aus der Liste. Ein Weg zurück zu ihr besteht nicht mehr, sie steht nicht mehr im Plan.
  - **Jede Stelle, die die Übung unter den Kandidaten nachschlägt** (grep `options.`, `candById`, `kandidaten`, `gewaehlteUebung`, `uebungBeimOeffnen`, `buildTrainingDay`, `DayExercise` über `src/`):
    - `trainingDay.ts`: `candById` für Name und Werte (s. o.), `options` (s. o.). `moeglich`/`hebbar` nahmen eine Slot-Wahl schon vorher auf. Jetzt hat sie ihre echte Kategorie statt der Vorgabe „strength“. `lastE1RM.get(eid)`: Die Übung steht in `allExerciseIds`, ihr e1RM wird also geladen.
    - Typen: `DayExercise.options` ist `{id, name, label}[]` (`TrainingDayView.tsx:130`), `exercise_id: string`. Kein Typ nimmt an, dass `exercise_id` unter den Optionen steht, also keine Änderung.
    - Live-Erfassung `admin/live/[dayId]`: ruft dasselbe `buildTrainingDay`. Ihre eigene Abfrage :33-46 dient dem Plan-Tausch und schlägt keine Wahl nach.
    - Trainingsmodus: derselbe Baustein, `Werkzeuge` bekommt `werkzeugEx.options` und `werkzeugEx.exercise_id` (:3098-3099).
    - `e1rmNachTausch.ts:192-199` zählt die Wahl ohnehin zu den Kandidaten.
    - **Archiviert:** Übungen haben kein Archivfeld (grep `archiv` in den Migrationen; nur Pläne, 0066).
    - **Gelöscht:** Die Wahl verschwindet mit der Übung (0009:21, `on delete cascade`). Dann antwortet `gemachteUebung` mit der Plan-Übung, und die ist Kandidat. Trainer löschen eine benutzte Übung nicht (0144 `exercise_in_use`), der Admin schon. Der Fall „Zeile fehlt“ ist trotzdem abgedeckt (Fall 7).
- **Befund 2 (a): Wiederholungssperre.** `src/lib/training/saetzeJeUebung.ts`:
  - `id` steht jetzt in beiden e1RM-Abfragen (`uebungenMitE1rm`: `id, exercise_id, exercises(name)`; Verlauf: `id, exercise_id, log_date, e1rm_value`).
  - Der Kommentar an der Sperre sagt jetzt, dass der Sortierschlüssel ausgewählt sein muss.
  - **Dieselbe Falle bei anderen Aufrufern:** Es gibt nur `alleSeiten` (grep `wiederholt`, `JSON.stringify(rows[0])`; `src/lib/supabase/selectIn.ts` hat keine solche Sperre).
    - Slots: `id` gewählt, Sortierung nach `id`.
    - Wahlen: `training_exercise_id` gewählt, Sortierung danach. Eindeutig je Spieler (0009:23 `unique (player_id, training_exercise_id)`, gefiltert auf `player_id`).
    - Beide hatten die Falle nicht.
- **Befund 3 (a): veraltete oder fremde Übung beim Speichern.** `src/app/training/actions.ts` `coreSave`, direkt nach der Slotprüfung, vor der Wahl und vor dem ersten Schreiben:
  - Trägt ein Eintrag Sätze mit Inhalt und ist `entry.exercise_id` weder Plan-Übung noch Alternative noch die eigene Slot-Wahl dieses Spielers, lehnt die ganze Speicherung ab. Sie nutzt den Satz aus Befund 2 von Runde 1 (jetzt die Konstante `PLAN_GEAENDERT`).
  - „Für einen Tag mit Sätzen die gemachte Übung“ ist darin enthalten, weil `gemachteUebung` (`rueckblick.ts:42-48`) genau Slot-Wahl oder Plan-Übung zurückgibt. Eine eigene Bedingung wäre eine zweite Antwort auf dieselbe Frage. Im Code-Kommentar steht das so.
  - Keine zusätzliche Runde: Die Slotzeile hatte Alternativen und Wahlen schon.
  - Ein Eintrag ohne Satz (nur Notiz) bleibt erlaubt, denn er trägt keinen e1RM und die Notiz hängt am Slot.
  - Der Kopfkommentar nennt die einzige ehrliche Ablehnung als Grenze (Race B unten).
- **Befund 4 (h): Reihenfolge Ablehnung vor Wahl.**
  - Teil B, „verschwundener Slot mit Sätzen neben gültigem“: Der Nachbar trägt jetzt die Alternative CP (`eintrag("s1", CP)`).
  - Dazu der neue Fall „fremde Übung neben Alternative“.
  - Zwei Gegenproben verschieben die Slotprüfung bzw. die Übungsprüfung hinter die Wahl-Schleife (`gegenprobeVerschoben`).
- **Befund 5 (h): Sperrtest.** `scripts/test-heute-berlin.mjs`:
  - Form F erweitert: Als „jetzt“ zählt auch `new Date(Date.now())`. Als Lesung zählen auch `getUTC*`, `toLocaleDateString`/`toLocaleString`/`toLocaleTimeString` ohne `timeZone` in einem Literal, `toISOString()`/`toJSON()` mit `.substring`/`.substr`/`.split` und `toJSON().slice`.
  - Neue Form G: dieselben Lesungen direkt an „jetzt“. Dazu `new Date(Date.now()).get*()` und jeder Kalenderleser mit „jetzt“ als Argument. Damit ist auch `mondayOf(new Date())` erfasst, das bisher keine Form sah.
  - Keine Stelle zählt doppelt mit FORMEN (eigene Prüfung).
  - Im Kopf von Form F steht die Liste der benannten Grenzen: Helfer, zweiter Name, Zustand (`useState`, z. B. NowTrainingBoard:63), Objektfeld; Leser außerhalb `KALENDER_LESER`; Optionsobjekt, das kein Literal ist; `Intl.DateTimeFormat(…).format(jetzt)`; `toISOString().slice` mit anderen Grenzen und `split("T").at(0)` an Werten, die nicht „jetzt“ sind. Diese Formen lesen in `src/` heute Tagesschlüssel, deshalb würden sie Fehlalarme geben.
  - In `src/` hat keine neue Form einen Treffer: Der Gang über `src/` ist grün, und es gibt keine neue Ausnahme.
- **Nebenauftrag:** `scripts/test-einheit-datum.mjs` importiert `istKalenderdatum` aus `src/lib/kalender`. Der Re-Export in `src/lib/training/einheitDatum.ts` (vorher :45-47) ist gestrichen. Die Prüfung „istKalenderdatum ist die aus lib/kalender“ ist entfallen, weil sie mit dem direkten Import nichts mehr prüfen würde. Weitere Importe von `einheitDatum` gibt es nicht (grep).
- **Umgedrehte Testfälle** (Konventionen A: ein Kriterium, das den Fehler festschrieb):
  1. `scripts/test-uebungswahl.mjs`: `check("gemachte Übung nicht mehr wählbar: wie gewaehlteUebung", O(null, "entfernt"), CP)` → jetzt „gemachte Übung nicht mehr wählbar (Alternative entfernt): die gemachte, nicht der Verlauf“, erwartet `"entfernt"`. Die alte Zeile steht als Kommentar darüber. Dazu kommen zwei Fälle (ohne Verlauf, Slot ohne Kandidaten).
  2. `scripts/test-einheit-datum.mjs` Teil B: `wahlNach("Übung, die im Slot nicht vorkommt", …)` erwartete „gespeichert“. Jetzt erwartet `abgelehnt(...)` die Ablehnung, und nichts wird geschrieben. Auch das gehört zu Befund 3.
- **Neue Fälle `test-einheit-datum.mjs`:**
  - Teil B: eigene Slot-Wahl, die keine Alternative mehr ist → gespeichert, ohne neue Wahl, e1RM unter ihr. Wahl eines anderen Spielers erlaubt nichts. Betreuer mit einer Übung, die nicht im Slot steht → abgelehnt. Fremde Übung nur mit Notiz → gespeichert, kein e1RM.
  - Teil D gegen den lebenden Stand:
    - Fall 5 = P1, mit Wechsel auf die Vorgabe.
    - Fall 6 = P1b.
    - Fall 7: Zeile fehlt.
    - Fall 8 = P5: abgelehnt, nichts geschrieben.
    - Fall 9: Betreuer stellt in Live um und speichert sofort, von der alten und von der neuen Seite.
    - Fall 10: Athlet stellt um und speichert sofort.
    - Fall 11: Race B als benannte Grenze, nach dem Neuladen gespeichert.
  - Die Attrappe `lebend` bettet jetzt `exercises(…)` in `exercise_selections` ein.
- **`scripts/test-saetze-je-uebung.mjs`:**
  - Die Attrappe liefert nur die Spalten des `select` (`spaltenDes`/`projiziere`; eingebettete Namen vor `(`/`!`). Eine eigene Prüfung zeigt die Projektion.
  - Neue Fälle: 1 200 Zeilen mit zwei Übungen im Wechsel; 1 001 Zeilen einer Übung mit `nur`, zwei Seiten; Verlauf mit 1 001 Zeilen, die bis auf `id` gleich sind. Der letzte ist künstlich: Nach Tag sortiert ist das die einzige Form, in der Zeile 1 001 der Zeile 1 gleicht.
  - Drei neue Gegenproben nehmen `id` wieder heraus.

Why:

- **Befund 1:** Ein Tag mit Sätzen zeigt die Übung, unter der die Sätze stehen. Nur so zieht eine Korrektur nichts um. Das ist dieselbe Regel wie `gemachteUebung` in Fortschritt, PDF und 0145, also keine zweite Antwort. Der Vorschlag von critical (Zeile in `exercise_selections` einbetten) war die billigste Lösung ohne neue Runde. Ich habe ihn übernommen und um die Option im Auswahlfeld ergänzt, weil ein `<select>` ohne passende Option sonst die Vorgabe zeigt.
- **Befund 3:** Der e1RM steht unter der Übung des Geräts, die Sätze unter dem Slot. Deckt sich beides nicht, stehen am Tag zwei Maximalwerte, einer ohne Sätze. Eine Übung außerhalb der erlaubten Menge kann nur von einer veralteten Seite oder einer gebauten Anfrage kommen.
- **Ehrliche Wege, geprüft (Teil B und D):**
  - Plan-Übung, Alternative, eigene Wahl (auch eine entfernte) gehen durch.
  - Betreuer stellt in Live um und speichert sofort: Von der neuen Seite steht alles unter Chestpress. Von der alten Seite trägt das Gerät noch die Plan-Übung, die erlaubt ist. `wahlNachEintrag` setzt die Wahl dann auf sie zurück, und Wahl, Sätze und e1RM stehen einig unter Bankdrücken. Das ist das alte Verhalten bei diesem Wettlauf; abgelehnt wird nichts.
  - Athlet stellt um und speichert sofort: wie beim Betreuer von der alten Seite.
  - **Race B, die einzige ehrliche Ablehnung:** An einem Tag mit Sätzen wechselt jemand von einer entfernten Alternative auf die Vorgabe und speichert, bevor die Seite neu lädt. Das Gerät trägt dann noch die entfernte Übung, und die ist nach dem Wechsel weder Plan noch Wahl. Abgelehnt wird mit dem Satz „Plan geändert“. Der stimmt sachlich, denn der Trainer hat sie entfernt. Nach dem Neuladen geht es (Fall 11).
  - Ohne die Ablehnung lägen e1RM unter der entfernten und unter der neuen Übung, also die Form von P5. Der Server hat keinen Stand mehr, an dem er „gerade umgestellt“ von „Plan geändert“ unterscheiden könnte.
  - Ein zweiter ehrlicher Weg wird ebenfalls abgelehnt: Der Athlet trainiert heute eine Alternative aus dem Verlauf (keine Slot-Wahl), und der Trainer entfernt sie währenddessen. Der Satz stimmt wörtlich. Nach dem Neuladen zeigt die Seite die Vorgabe. Die Eingaben kommen aus dem Entwurf zurück, weil die Slot-Kennung bleibt.
- **Befund 2:** Die Sperre setzt einen eindeutigen Schlüssel in der Zeile voraus. Den Schlüssel auszuwählen ist kleiner und sicherer, als die Sperre umzubauen. Die Attrappe war freundlicher als PostgREST (Konventionen „Prüfwerkzeug ohne Zähne“). Jetzt projiziert sie wie PostgREST.

Evidence:

- Ich habe die Tests nach den Änderungen am Stand des Worktrees laufen lassen (Ausgaben wörtlich):
  - `npx tsc --noEmit`: keine Ausgabe, Exit 0.
  - `TZ=UTC node scripts/test-einheit-datum.mjs` → `einheit-datum: 144 Prüfungen bestanden (TZ=UTC).`
  - `ZEIGE=1 TZ=Europe/Berlin node scripts/test-einheit-datum.mjs` → `einheit-datum: 144 Prüfungen bestanden (TZ=Europe/Berlin).` Auszug:
    ```
    D Alternative entfernt: {"vorher":{"id":"chestpress","name":"chestpress","optionen":["bankdruecken","chestpress"]},"seite":"chestpress","wahl":["chestpress"],"saetze":["chestpress"],"e1rm":["chestpress"]}
    D Alternative entfernt, Wechsel auf die Vorgabe: {"id":"bankdruecken","name":"bankdruecken","optionen":["bankdruecken"]}
    --- Gegenprobe Seite: gemachte Übung nur als Kandidat ---
    D Alternative entfernt: {"vorher":{"id":"bankdruecken","name":"bankdruecken","optionen":["bankdruecken"]},"seite":"bankdruecken","wahl":["bankdruecken"],"saetze":["bankdruecken"],"e1rm":["bankdruecken"]}
    ```
    Die Gegenprobe mit der Fassung b6198a6 von `uebungBeimOeffnen` zeigt den Fehler aus P1: Die Seite zeigt Bankdrücken, danach stehen Wahl, Sätze und e1RM unter Bankdrücken.
  - `TZ=UTC` und `TZ=Europe/Berlin node scripts/test-uebungswahl.mjs` → je `25 Tests bestanden.`
  - `TZ=UTC` und `TZ=Europe/Berlin node scripts/test-saetze-je-uebung.mjs` → je `saetze-je-uebung: 52 Prüfungen bestanden (davon 16 Gegenproben).`
  - `TZ=UTC node scripts/test-heute-berlin.mjs` → `heute-berlin: 48 Prüfungen bestanden (TZ=UTC).` `TZ=Europe/Berlin …` → `heute-berlin: 49 Prüfungen bestanden (TZ=Europe/Berlin).` Der Unterschied ist die Kindprozess-Prüfung, die nur außerhalb von UTC läuft.
  - `node scripts/check.mjs -q` → `GRUEN – tsc und 124 Testskripte (232.6 s)`. Darin läuft auch `ladezeit`.
  - Danach, nicht gleichzeitig: `scripts/stack-env.sh npx next build` → `✓ Compiled successfully`, `✓ Generating static pages (71/71)`, Exit 0. `/training/[dayId]` 198 B / 135 kB, `/admin/live/[dayId]` 1.66 kB / 136 kB.
- **Gegenproben (Satz 4):** Jede wird rot an der genannten Prüfung. Sonst schlägt der Test selbst fehl, und das ist in den grünen Läufen oben nicht passiert.
  - `test-einheit-datum` Teil C:
    - „ohne Übungsprüfung“ → „Übung, die im Slot nicht vorkommt: nichts geschrieben“.
    - „eigene Slot-Wahl zählt nicht“ → „Slot-Wahl entfernt (KH), KH eingetragen: gespeichert“.
    - „Wahl jedes Spielers zählt“ → „Wahl eines anderen Spielers erlaubt nichts: nichts geschrieben“.
    - „Slotprüfung erst nach der Wahl“ → „verschwundener Slot mit Sätzen neben gültigem: nichts geschrieben“ (Befund 4).
    - „Übungsprüfung erst nach der Wahl“ → „fremde Übung neben Alternative: nichts geschrieben“.
  - `test-einheit-datum` Teil D:
    - „gemachte Übung nur als Kandidat“ (Fassung b6198a6 von `uebungswahl.ts`, über eine eigene Datei eingebunden) → alle drei Prüfungen zu Fall 5 und 6.
    - „Auswahlfeld ohne die gezeigte Übung“ und „Zeile der Wahl nicht übernommen“ → „Alternative entfernt: Auswahlfeld führt sie, mit Namen“.
    - „Kennung aus der geladenen Zeile (Stand b6198a6)“ → Fall 7.
    - „ohne Übungsprüfung“ an der Aktion → beide Prüfungen zu Fall 8 (P5).
  - `test-saetze-je-uebung`: `id` aus der Auswahlliste genommen → „1 200 Zeilen, zwei Übungen im Wechsel“ bzw. „1 001 Zeilen einer Übung (Export mit nur)“ werden rot; `id` aus dem Verlauf → „Verlauf: 1 001 gleiche Zeilen bis auf id“.
  - Den Teil-B-Fall „verschwundener Slot mit Sätzen neben gültigem“ habe ich bewusst rot gesehen, über die Gegenprobe „Slotprüfung erst nach der Wahl“. Das ist die Mutation, die critical in Runde 2 grün ließ (102 Prüfungen, Exit 0).
- **`test-heute-berlin`:** Die neuen Formen haben Zähne über die Proben mit genauen Zahlen: `PROBE_F2` erwartet Form F 6 (vier Fälle, die nicht zählen dürfen, inklusive), `PROBE_G` Form G 9 (sechs, die nicht zählen dürfen). Entfällt ein Erkenner, sinkt die Zahl, und die Prüfung wird rot. Eine Mutation des Scanners selbst habe ich **nicht** laufen lassen. Das Skript liest `root` aus seinem eigenen Ort, eine Kopie in scratch hätte die falschen Dateien geprüft.
- **Nicht gelaufen:**
  - Die Proben von critical (`kopie-r2/scripts/probe-r2.mjs`, `seiten-r2.mjs`) gegen den neuen Stand. Die Fälle P1, P1b und P5 stehen jetzt als Fälle 5, 6 und 8 im Test, die Fälle aus `seiten-r2` mit projizierender Attrappe in `test-saetze-je-uebung`. Die Attrappe von `seiten-r2.mjs` liefert unabhängig vom `select` immer `{exercise_id, exercises}`, würde also auch mit dem Fix werfen.
  - Gerät, Ladezeit im Browser, `next lint`, der lokale Stack (laut Auftrag nicht angefasst).
- **Halb umgestellt, mechanisch gesucht:**
  - Leser von `uebungBeimOeffnen`: nur `trainingDay.ts:447` (Kommentar in `actions.ts`).
  - Leser von `options`: `TrainingDayView.tsx:2350`, :2371, :3098.
  - Aufrufer von `uebungenMitE1rm`/`ladeSaetzeJeUebung`: unverändert, nur die Auswahl wuchs um `id`.
  - `istKalenderdatum` aus `einheitDatum`: kein Importeur mehr.
  - Die Abfrage `exercise_selections` in `trainingDay.ts` ist dieselbe Abfrage mit einer Einbettung mehr. Ladezeit-Budget: `check.mjs` (mit `ladezeit`) ist grün.

Questions raised:

- **Gesundheitsdaten:** keine berührt (Training, Sätze, e1RM). Kein Bedenken.
- **Finding-Vorschlag (h oder b, Entscheidung beim Lead):** `waehleUebung` (`src/lib/training/e1rmNachTausch.ts:337`) und damit `setExerciseSelection`/`setExerciseSelectionForPlayer` nehmen jede Übungskennung an, ohne Abgleich mit Plan-Übung und Alternativen. Mit einer gebauten Anfrage kann ein Athlet (oder ein Betreuer mit `can_manage_player`) erst eine beliebige Übung als Slot-Wahl setzen und dann speichern. Die neue Prüfung in `coreSave` lässt die eigene Slot-Wahl zu, also auch diese. Befund 3 schließt den Weg „e1RM unter beliebiger Übung“ damit nur für `saveDayLogs` allein. Erreichbar ist es nur mit einer gebauten Anfrage und nur für Daten, die man ohnehin schreiben darf (RLS `sel_insert`/`sel_update`). Vorschlag: Klasse h, Größe S (Prüfung in `waehleUebung` gegen Slot und Alternativen; die bisherige Wahl bleibt erlaubt). `Files: src/lib/training/e1rmNachTausch.ts, src/app/training/actions.ts`.
- **Finding-Vorschlag (h):** `src/lib/import/leser.ts:154` hat ein zweites `istKalenderdatum` neben `src/lib/kalender.ts:64`. Es gibt zwei Unterschiede: Nicht-Strings wirft das zweite nicht ab, und Jahre unter 1000 nimmt es an (`Date.UTC` liest 0–99 als 19xx). Nach Satz 1 ist das eine zweite Antwort. Es wird von `import-actions.ts:8` und `leser.ts:133,141` benutzt und in `test-import.mjs:98` geprüft. Vorschlag: h, Größe S, `group:zweite-antwort`.
- **Docs-Durchgang:** `ARCHITEKTUR.md` hat keine Zeile für „Welche Übung steht beim Öffnen eines Slots?“ (`lib/training/uebungswahl`, `uebungBeimOeffnen`) und keine für „Sätze und e1RM je gemachter Übung“ (`lib/training/saetzeJeUebung`). Beide Module gab es schon vor diesem Durchgang. Ich habe die Zeilen nicht angelegt, weil `ARCHITEKTUR.md` nicht in meinem Pfad liegt.

Blockers: none

Blocked tool calls: none

Zurückgelassen: keine Dateien außerhalb der 9 geänderten. `next build` hat `.next/` neu geschrieben (Ergebnis der Prüfung). Die Testskripte schreiben ihre übersetzten Fassungen in das System-Temp (`mkdtemp`), wie bisher.


Lead: committet als 3501bdf.


## Documentation report — ath-pz7.16

Did:
- `ARCHITEKTUR.md`: sechs neue Zeilen, je in dem Abschnitt der Frage:
  - „Kraft und Belastung“: `uebungswahl` (`uebungBeimOeffnen`, `wahlNachEintrag`); `saetzeJeUebung` (`slotsJeGemachterUebung`, `ordneSaetzeZu`, `ladeSaetzeJeUebung`, `uebungenMitE1rm`); `einheitDatum` (`datumDerEinheit`, `pruefeDatumDerEinheit`).
  - „Vergleich und Bewertung“: `gueltigerMesswert` (mit `rohwerteDesTests`), `alleDiagnostik`, `leereVerletzungenText`.
  - „Daten holen“: neue Zeile „Welcher Tag ist heute?“ → `format.heuteBerlin`/`jetztBerlin`, mit Sperrtest und Hinweis auf 0156 und die Spaltenvorgaben `current_date`.
- `docs/befunde.md`: B-69, B-76, B-84, B-86, B-101 in der Statusspalte: im Branch behoben, gilt mit dem Merge nach `entwicklung`; Reste benannt (B-69: Schreibregeln der Datenbank 0016 ohne Datumsgrenze; B-76: Altdaten ohne gespeicherte Wahl bleiben unter der Plan-Übung; B-86: 18 Spaltenvorgaben `current_date` bleiben, jede Einfügung übergibt das Datum; Zeitzone der echten DB als Vermutung mit `show timezone;`).
- `docs/aenderungen.md`: eine Zeile, „ja“ sichtbar, Migration 0156, mit Vorher/Nachher-Zahlen aus `vorher-nachher.md` und dem Frontend-Bericht (Planende, VBG-Alter).
- `docs/fehlerarchiv.md`: vier Zeilen. „Heute“ in vier Formen und Sperrtest ohne die Variablenform (Halb umgestellt); Korrektur eines alten Tags auf andere Übung, zwei Runden (Zweite Antwort auf dieselbe Frage); Wiederholungssperre mit freundlicher Attrappe (Prüfwerkzeug ohne Zähne); Test blind in Europe/Berlin (Prüfwerkzeug ohne Zähne).
- `docs/grosses-update.md`: nicht geändert, nur gegengelesen (siehe Why).

Why:
- Alle Funktionsnamen in `ARCHITEKTUR.md` gegen `git grep` an `src/lib` geprüft: alle vorhanden (`heuteBerlin` `format.ts:56`, `jetztBerlin` `:68`, `datumDerEinheit` `einheitDatum.ts:50`, `uebungBeimOeffnen` `uebungswahl.ts:129`, `gueltigerMesswert` `diagnostics.ts:106`, `leereVerletzungenText` `akte.ts:22`, `valueOf` in `compare.ts:55` und weitere). Aufrufer von `gueltigerMesswert` per grep bestätigt: `compare`, `fortschritt` (:348), `freunde/vergleich` (:108).
- Zahlen: aus `vorher-nachher.md` (6 von 8 Zeitpunkte, Physio 4 → 2, VBG nein → ja, Bestwerte, Perzentil A 88 → 63 / B 63 → 88, 9 Datumswege) und dem Frontend-Bericht (Planende 02.01. → 03.01.2027 und 08.08. → 09.08.2026, 492 von 1 404 Geburtstage). Selbst nachgezählt: Von den 9 Datumswegen sind 4 neu abgelehnt (Athlet und Betreuer falscher Tag, Betreuer Zukunft, 30.02.); der Athlet am Folgetag war schon vorher abgelehnt. Die „6 von 8“ sind alle 6 Nachtfälle (die 2 übrigen sind 23:30 und Mittag), so steht es in der Zeile. Planende nicht neu gerechnet (Frontend-Bericht, gerechnet unter `TZ=Europe/Berlin`), 28.12.+7 Tage−1 = 03.01. stimmt im Kopf. Nur synthetische Daten und feste Eingaben; die Zeitzone der echten Datenbank steht als Vermutung mit Abfrage.
- `docs/grosses-update.md` an Code und Migration gelesen: 17 Migrationen, Zeile 0156 direkt nach 0146 (Übersicht :68, Abfrage :122, Haken :215, `schritt-2-struktur` :289), Rückweg „erst 0156, dann 0146“ (:373), Abschnitt „0156“ mit Schritten A/B/C (:1034–1098); `supabase/migrations/0156_heute_berlin.sql` und `supabase/rueckweg/0156_rueckweg.sql` sind im Diff, 0156 ist die letzte Datei. Das passt zum Storage-Bericht („nach 0146, zum Code frei“). Die Zeile in `aenderungen.md` sagt dasselbe und „17 statt 16“, die Zeile von ath-pz7.17 nennt noch 16 (stimmt für deren Stand).
- Checks: `node scripts/test-migrations.mjs` → „OK – 456 Pruefungen gruen (156 Migrationen)“; `node scripts/test-belege.mjs` → „ok – Belege-Ratsche haelt (unbelegt 0 von 61 Quellenangaben, 46 gelesene Quellen)“.

Left for the lead:
- In `docs/aenderungen.md` steht der Stand `3501bdf`, kein Ergebnis zu CI, Gate B oder Merge. Datum „27.12.“ ist das Datum des Durchgangs; der Lead ersetzt es, wenn nach `entwicklung` gemergt wird.
- Die Statuszellen von B-69, B-76, B-84, B-86 und B-101 sagen „gilt mit dem Merge nach `entwicklung`“; nach Gate B und Merge gilt das, vorher ist es nur im Branch. Beads-Status schreibt der Lead.
- Der Report enthält die Runde-3-Prüfung der Befunde aus Durchgang 3 (Backend 3, `3501bdf`) noch nicht; die Fehlerarchiv-Zeilen stützen sich auf Runde 1 und 2 und den Stand der Fixes aus Backend 3.

Task summary (draft for HG):
- „Heute“ ist jetzt überall der Berliner Tag, auch nachts nach Mitternacht (bis 1:00/2:00 gab ein Server in UTC den Vortag). Sichtbar: Termine, Zugang, Planende (vorher im Browser einen Tag zu früh: 28.12.2026 + 1 Woche 02.01. → 03.01.2027), Alter für die VBG-Mitzeichnung, Zeiten im Einwilligungsbeleg. Migration 0156 gleicht zwei Datenbankfunktionen an; Reihenfolge: direkt nach 0146, zum Code frei.
- `/admin/progress` und das PDF: Sätze einer Ersatzübung stehen unter der gemachten Übung (Demo: 2 von 6 Sätzen wanderten von Bankdrücken zu Chestpress). Ältere Tage ohne gespeicherte Wahl bleiben unter der Plan-Übung.
- Bestwerte: 0 gilt nicht mehr als Messung (Sprint 4,30 s dann 0: vorher 0, jetzt 4,3; Kader-Perzentil von A 88 → 63, von B 63 → 88; PDF „—“ statt „0 s“).
- Datum der Einheit wird vom Server geprüft: falscher Tag, Zukunft, 30.02. werden abgelehnt, mit einem Satz, die Eingaben bleiben auf dem Gerät. Neu auch: wurde der Plan inzwischen geändert, lehnt das Speichern mit „Der Plan für diesen Tag wurde inzwischen geändert …“ ab.
- Akte (Physio und Admin): bei Status verletzt/eingeschränkt ohne offene Verletzung steht „… aber keine offene Verletzung angelegt.“ statt „im Normalbetrieb“.
- Zum Durchklicken: Athlet (iPhone) heutiges Training speichern und einen vergangenen Tag nachtragen; Athletiktrainer (iPad quer) Fortschritt eines Athleten mit Ersatzübung und PDF-Export; Akte eines Athleten mit Status „Verletzt“ ohne offene Verletzung.
- Offen und benannt: Schreibregeln der Datenbank (0016) haben keine Datumsgrenze (B-69-Rest); Altdaten ohne Wahl (B-76-Rest). Zählabfragen für die echte Datenbank stehen im Backend-Bericht (B-76 zweimal, B-101) und in der Prüfung (e1RM-Zeilen über 900, entfernte Alternativen); was sie dort zeigen, ist Vermutung.

Questions raised:
- `ARCHITEKTUR.md` hat sonst keine Zeile für „Welchen Status hat der Athlet / wie beschriftet“ (`profiles.injury_status`, `INJURY_LABELS`, Nebenstellen `playerState.availability`, `acwr.istVerletzt`); Frontend meldete das, ich habe nur die Zeile für den leeren Akte-Satz angelegt, nicht die Statusfrage, weil dort zwei Module antworten und die Zusammenführung eine Entscheidung ist.
- Zweite Antwort `istKalenderdatum` in `lib/import/leser.ts:154` neben `lib/kalender.ts:64`: in der Zeile als „offen“ vermerkt, als Befund h vorgeschlagen (Backend 3). Beads-Eintrag Sache des Lead.
- `docs/aenderungen.md` nennt für 0155 „ab 0156 braucht jede neue Funktion ein eigenes `grant execute`“ (Zeile ath-pz7.17); 0156 hat das umgesetzt, kein Widerspruch.
- Keine Widersprüche des Diffs zu Architekturdokumenten außer dem oben genannten Statusfrage-Hinweis.

Blocked tool calls: none


### Review, Runde 3 (an 33b2a83 = 3501bdf): pass

## Critical review — ath-pz7.16 (Runde 3: die Klasse-a-Fixes aus Runde 2)
Reviewing: diff `60cce58...33b2a83` at 33b2a83, depth standard, round 3
Verdict: pass

Kurz: Alle drei Klasse-a-Befunde aus Runde 2 sind behoben. Einen neuen erreichbaren Fehler durch die Fixes habe ich nicht gefunden.
- P1, P1b und P1 durch einen Betreuer bleiben an der neuen Fassung unter Chestpress.
- Ein Tag ohne Sätze sieht in acht Fällen genau aus wie vor dem Diff.
- Jeder Aufrufer von `alleSeiten` wählt seinen eindeutigen Sortierschlüssel mit aus.
- P5 wird abgelehnt, bevor etwas geschrieben wird.
- Race B: Der Satz übertreibt, verloren geht aber nichts (h, unten).

Findings:
  - src/app/training/actions.ts:252-256 und :279-297 (`PLAN_GEAENDERT` im Fall Race B)
    Problem: In Race B hat nicht der Plan sich „inzwischen geändert“. Der Athlet hat gerade selbst umgestellt, und das Speichern kam vor dem Neuladen an. Oft war die Alternative schon entfernt, bevor die Seite geöffnet wurde. „Schreib sie dir ab, bevor du die Seite neu lädst“ ist hier zu vorsichtig:
    - Das Auswahlfeld lädt nach der Wahl ohnehin neu (`router.refresh()`, TrainingDayView:2368).
    - Die Eingaben bleiben im Zustand und im Entwurf.
    - Ein zweites Tippen auf Speichern geht durch (Probe RaceB: `r2` ok).
    · Trigger: Seite zeigt die entfernte Chestpress. Der Athlet stellt auf Bankdrücken um und tippt auf Speichern, bevor das Neuladen ankommt.
    · Fix: keiner nötig. Wenn gewünscht, einen Halbsatz für diesen Fall ergänzen („… oder die Übung wurde gerade umgestellt – dann noch einmal speichern“).
    · Owner: backend
    · Class: h — Der Satz ist ungenau, verloren geht nichts.
    · In diff: ja
  - Hygiene, je eine Zeile:
    - h, backend: Zweite Grenze (Verlaufs-Alternative während des Trainings entfernt). Nach Ablehnung und Neuladen stehen Sätze und e1RM ganz unter der Vorgabe, obwohl die Alternative gemacht wurde (Probe Grenze2). Vor dem Diff lagen sie geteilt, beides ist ungenau. Der Athlet sieht den neuen Namen über seinen Eingaben. Benannte Grenze, In diff: ja.
    - h, backend (Vorschlag aus backend-3, ich stimme zu): `waehleUebung` nimmt jede Übungskennung an. Weil `coreSave` die eigene Slot-Wahl erlaubt, kann eine gebaute Anfrage einen e1RM unter einer beliebigen Übung ablegen, aber nur in eigenen Daten. In diff: nein.
    - h, frontend/HG: Wer an einem alten Tag von der entfernten Alternative wegwechselt, kann nicht zurück, die Übung fällt aus der Liste. Benannt im Kopf von `uebungswahl.ts`. In diff: ja.
    - Device-Schritt (Sichtbares): Auf einem Slot, dessen gemachte Alternative entfernt wurde, steht jetzt das Auswahlfeld, auch wenn der Slot keine Alternativen mehr hat. Vorher war es ausgeblendet (Optionen `[bankdruecken]` → `[bankdruecken, chestpress]`). Auch die Werkzeuge im Trainingsmodus zeigen es. Das gehört in den device-Durchgang: Athlet auf dem iPhone, Betreuer in Live.
    - Docs: `ARCHITEKTUR.md` hat noch keine Zeilen für `lib/training/uebungswahl` (`uebungBeimOeffnen`) und `lib/training/saetzeJeUebung` (siehe backend-3).

Class closed: n/a (Runde 3)

Evidence:
- **Befund 1, gelesen:**
  - `uebungswahl.ts:135`: Steht `gemachtAmTag`, gilt es, ohne die Bedingung `kandidaten.includes`.
  - `trainingDay.ts:189-195`: Die Wahl kommt mit eingebetteter `exercises`-Zeile, ohne neue Runde.
  - `trainingDay.ts:249-252`: Die Zeile kommt nur bei Sätzen am Tag in `candById`.
  - `trainingDay.ts:470-473`: Die Kennung stammt aus der Regel. Die Plan-Zeile ersetzt nur die Plan-Übung.
  - `trainingDay.ts:543`: Die gezeigte Übung steht immer unter den Optionen.
  - Die Logabfrage :196-202 filtert nicht auf den Spieler. Pläne gehören aber je einem Spieler (`training_plans.player_id`, in `coreSave` :207 geprüft), also gibt es keine fremden Sätze im Slot.
  - `removeAlternative` (admin/plans/actions.ts:1261) löscht nur die Alternative, die Wahl bleibt. Damit ist die Ordnung aus P1 real.
- **Befund 1, Probe an der neuen Fassung:** Kopie `kopie-r3/` von 33b2a83, mit dem Probenblock in `kopie-r3/scripts/test-einheit-datum.mjs`. Die Probe nutzt die echte Aktionsdatei, das echte `buildTrainingDay` und die Attrappe `lebend` des Tests. Für den Vergleich alt/neu: `alt-trainingDay.ts`/`alt-uebungswahl.ts` aus `git show 60cce58:…`. Ausgabe wörtlich (gekürzt nur um die Meldungstexte, die gleich `PLAN_GEAENDERT` sind):
  ```
  PROBE V W2 ohne Saetze, Verlauf CP: {"gleich":true,…}
  PROBE V W1 ohne Saetze, Wahl CP entfernt, Slot ohne Alternativen: {"gleich":true,"alt":[{"id":"bankdruecken",…,"opt":["bankdruecken"]…}],"neu":[{"id":"bankdruecken",…,"opt":["bankdruecken"]…}]}
  PROBE V W1 ohne Saetze, Wahl CP entfernt, KH bleibt und im Verlauf: {"gleich":true,…"opt":["bankdruecken","kurzhantel"]…}
  PROBE V W1 ohne Saetze, Wahl CP gueltig: {"gleich":true,…}
  PROBE V W1 ohne Saetze, keine Wahl: {"gleich":true,…}
  PROBE V W1 mit Saetzen, keine Wahl: {"gleich":true,…}
  PROBE V W1 mit Saetzen, Wahl CP gueltig: {"gleich":true,…}
  PROBE V W1 mit Saetzen, Wahl CP entfernt: {"gleich":false,"alt":[{"id":"bankdruecken","name":"bankdruecken","opt":["bankdruecken"],"e1":null,"rb":null}],"neu":[{"id":"chestpress","name":"chestpress","opt":["bankdruecken","chestpress"],"e1":76,"rb":0}]}
  PROBE P1: {"seite":"chestpress","opt":["bankdruecken","chestpress"],"r":{"ok":true,"message":"Training gespeichert."},"wahl":["chestpress"],"gemacht":"chestpress","e1":[["chestpress",78]]}
  PROBE P1b: {"seite":"chestpress","opt":["bankdruecken","kurzhantel","chestpress"],"r":{"ok":true,…},"wahl":["chestpress"],"gemacht":"chestpress","e1":[["chestpress",78]]}
  PROBE P1 Betreuer: {"seite":"chestpress","r":{"ok":true,…},"wahl":["chestpress"],"gemacht":"chestpress","e1":[["chestpress",78]]}
  PROBE P5: {"ex":"bankdruecken","r":{"ok":false,"message":"Nicht gespeichert: Der Plan für diesen Tag wurde inzwischen geändert. …"},"geschrieben":[],"logsGleich":true,"gemacht":"kurzhantel","e1":[["kurzhantel",76]]}
  PROBE RaceB: {"alt":"chestpress","wechsel":true,"zwischen":{"wahl":["bankdruecken"],"gemacht":"bankdruecken","e1":[["bankdruecken",76]],"logs":[[1,8],[2,8]]},"nachAblehnung":{"r":{"ok":false,…},"geschrieben":[],"wahl":["bankdruecken"],"gemacht":"bankdruecken","e1":[["bankdruecken",76]]},"neu":"bankdruecken","r2":{"ok":true,…},"wahl":["bankdruecken"],"gemacht":"bankdruecken","e1":[["bankdruecken",78]],"logs":[[1,8],[2,9]]}
  PROBE Grenze2: {"alt":"chestpress","r":{"ok":false,…},"geschrieben":[],"neu":"bankdruecken","r2":{"ok":true,…},"wahl":[],"gemacht":"bankdruecken","e1":[["bankdruecken",76]]}
  PROBE Tausch, alte Uebung bleibt Alternative: {"ex":"bankdruecken","r":{"ok":true,…},"wahl":["bankdruecken"],"gemacht":"bankdruecken","e1":[["bankdruecken",78]]}
  PROBE Heute, CP entfernt waehrend Training: {"w":true,"ex":"chestpress","r":{"ok":true,…},"seite":"chestpress","opt":["bankdruecken","chestpress"],"wahl":["chestpress"],"gemacht":"chestpress","e1":[["chestpress",76]]}
  einheit-datum: 144 Prüfungen bestanden (TZ=System).
  ```
  Was die Proben zeigen:
  - Für einen Tag ohne Sätze ist die ganze `exercises`-Liste in allen fünf Fällen byte-gleich zur Fassung 60cce58. Gleich bleibt sie auch an Tagen mit Sätzen, solange die gemachte Übung noch Kandidat ist.
  - Anders ist nur der Zielfall „mit Sätzen, Wahl entfernt“. Dort zeigt die Seite jetzt Chestpress, mit dem e1RM 76 von Chestpress statt keinem.
- **Befund 2, gelesen:** `alleSeiten` hat genau vier Aufrufer, alle in `saetzeJeUebung.ts` (grep über `src` und `scripts`).
  - Slots: `id` ausgewählt, sortiert nach `id`.
  - Wahlen: `training_exercise_id` ausgewählt und sortiert. Sie ist je Spieler eindeutig (0009 `unique (player_id, training_exercise_id)`), und es wird auf `player_id` gefiltert.
  - Verlauf: `id` ausgewählt, sortiert nach `log_date, id`.
  - Auswahlliste: `id` ausgewählt, sortiert nach `id`.
  - `estimated_1rm.id` ist ein uuid-Primärschlüssel (0001:93). Die erste Zeile einer späteren Seite kann also bei ehrlichen Daten nicht der ersten Zeile von Seite 1 gleichen. Ausnahme: Zwischen zwei Seiten kommen ≥ 1 000 Zeilen mit kleinerer id dazu. Das ist die Grenze aus dem Kopf von `selectIn`.
  - Kein Leser hängt an der Zeilenform ohne `id`, beide Ergebnisse werden umgebaut (:244, :269).
- **Befund 2, Mutation** (Kopie): `id` aus der Auswahl von `uebungenMitE1rm` genommen, `node kopie-r3/scripts/test-saetze-je-uebung.mjs`:
  ```
  FAIL Auswahlliste: 1 200 Zeilen, zwei Übungen im Wechsel
    erhalten "WIRFT estimated_1rm: Seite ab 1000 wiederholt die erste (Blättern ohne range?)"
  FAIL Auswahlliste: 1 001 Zeilen einer Übung (Export mit nur)
    erhalten "WIRFT estimated_1rm: Seite ab 1000 wiederholt die erste (Blättern ohne range?)"
  FAIL Gegenprobe Auswahlliste ohne id: zwei Übungen greift nicht: 0 Treffer
  FAIL Gegenprobe Auswahlliste ohne id: Export greift nicht: 0 Treffer
  saetze-je-uebung: 4 von 52 Prüfungen fehlgeschlagen.   (Exit 1)
  ```
  Rot werden die beiden gemeinten Prüfungen. Die Gegenproben schlagen außerdem an, weil ihr Text fehlt. Danach zurückgesetzt.
- **Befund 3, gelesen** (`actions.ts:286-297`):
  - Die Prüfung steht nach Tag-, Datums- und Slotprüfung und vor der Wahl-Schleife :317. Vorher wird nur gelesen.
  - Erlaubt sind die Plan-Übung, die Alternativen und die eigene Slot-Wahl. Die Wahlen sind per RLS `sel_select` lesbar, für Athlet und Betreuer.
  - Einträge nur mit Notiz bleiben frei.
  - Es gibt einen Aufrufer (`TrainingDayView.tsx:1678-1679`). Die Übung kommt dort aus `exercises` (:1616), und das ist dieselbe Seite.
- **Ehrliche Wege, die ich durchgegangen bin:**
  - Ohne Ablehnung bleiben:
    - Plan-Übung, Alternative und eigene Wahl, auch eine entfernte (P1, P1b, P1 Betreuer).
    - Plantausch, bei dem die alte Übung Alternative bleibt (Probe „Tausch, alte Uebung bleibt Alternative“: einig unter Bankdrücken).
    - Eine Alternative wird während des Trainings mit Slot-Wahl entfernt, und der Athlet speichert weiter von der offenen Seite (Probe „Heute…“: einig unter Chestpress).
    - Betreuer bzw. Athlet stellen um und speichern sofort (Testfälle 9 und 10, alte Seite trägt die Plan-Übung). Das ist das alte Verhalten, backend nennt es.
  - Abgelehnt werden:
    - P5, gewollt. Das gilt auch für den Betreuer, der in Live tauscht und vor dem `router.refresh()` (LiveExerciseManager:52) speichert. Der Satz stimmt dort wörtlich.
    - Race B und Grenze 2, die beiden benannten Grenzen.
  - Einen weiteren ehrlich abgelehnten Weg habe ich nicht gefunden.
- **Race B gewogen:**
  - Auf dem Server schreibt die abgelehnte Speicherung nichts (`geschrieben: []`). Wahl, Sätze und e1RM stehen danach einig unter Bankdrücken. Den Umzug hat der ausdrückliche Wechsel geschrieben, nicht das Speichern.
  - Auf dem Gerät bleiben die Eingaben im Zustand, und der Entwurf wird nur bei `ok` verworfen. Gelesen in Runde 2, :1262-1331 und :1418-1439.
  - Nach dem Neuladen geht das Speichern durch (`r2` ok, Satz 2 mit 9 Wdh.).
  - Verloren geht nichts. Der Satz ist ungenau (h oben).
- **Läufe am Worktree (33b2a83):**
  - `node scripts/check.mjs uebungswahl` → `GRUEN – tsc und 1 Testskripte (5.2 s)`
  - `node scripts/check.mjs saetze` → `GRUEN – tsc und 1 Testskripte (3.8 s)`
  - `node scripts/check.mjs einheit-datum` → `GRUEN – tsc und 1 Testskripte (2.9 s)`
  - `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte (2.9 s)`. Die Einbettung in `exercise_selections` ist keine neue Abfrage.
- **Bericht backend-3:**
  - Die 144 Prüfungen in `test-einheit-datum` habe ich in der Kopie bestätigt (gleicher `src/`, mein Probenblock zählt keine Prüfungen).
  - `Blocked tool calls` ist vorhanden.
  - Die Fälle 5, 6 und 8 entsprechen P1, P1b und P5, mit Gegenproben.
- **Projekt unberührt** (nach allen Läufen):
  ```
  $ git diff --exit-code
  (keine Ausgabe, Exit 0)
  $ git status --untracked-files=all
  On branch review/ath-pz716-crit
  nothing to commit, working tree clean
  $ git diff --no-index --stat <worktree>/src <kopie-r3>/src
  (keine Ausgabe: Mutation zurückgesetzt)
  ```

Not checked:
- Befund 4 und 5 aus Runde 2 (h: Reihenfolge-Gegenproben, `test-heute-berlin` Form F/G): nur gelesen, laut Auftrag außerhalb.
- Ob Next.js Server-Aktionen eines Clients wirklich nacheinander ausführt. Davon hängt ab, ob Race B als Ablehnung ankommt oder als Überholen. Ich habe es nicht nachgeprüft. Laufen beide parallel, sieht das Speichern noch die alte Wahl. Dann ginge es durch, und der Wechsel zöge danach um. Die Daten wären einig, nur unter der neu gewählten Übung.
- RLS für Betreuer, die `can_manage_player`, aber nicht `lesbare_spieler` hätten. Dann sähen sie die Wahl nicht, und P1 würde für sie abgelehnt. Ich gehe davon aus, dass Verwalten Lesen einschließt, und habe es nicht nachgeprüft.
- `next build`, `next lint`, Gerät, Stack: nicht gelaufen.

Blocked tool calls: none. Hinweis: `git show <rev>:<pfad> --output=<datei>` schrieb leere Dateien und gab den Text aus. Das war keine Sperre. Danach mit Umleitung auf einen festen Dateinamen wiederholt.

Zurückgelassen in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-crit/critical/`, vom Lead zu übernehmen oder zu verwerfen:
- `kopie-r3/`: Kopie des Worktrees an 33b2a83 ohne `.git`, `.next`, `.lokal` und Env-Dateien, `node_modules` als Symlink. Mit `kopie-r3/scripts/test-einheit-datum.mjs` (Probenblock am Ende), `alt-trainingDay.ts`, `alt-uebungswahl.ts`, `alt-actions.ts`. Die Mutation ist zurückgesetzt.
- dieser Bericht.


### Device check, Runde 1 (Stand 3501bdf)

## Device check — ath-pz7.16
Checking: 3501bdf (HEAD der Worktree), Runde 1, Lane web (headless Tab, Port 3116) auf macOS-Browser
Verdict: mismatch

Hinweis zu Start und Weg: Die Trainingsseiten zeigen je Tag mehrere Übungen nacheinander; die Ansicht beginnt mit Kniebeuge. Die Lead-Antwort (Orca-Nachricht) sagt, die Daten seien richtig und die gesuchte Übung liege in einem anderen Slot. Ich habe in A1, A2, A5a den Slot über „Übersicht öffnen → Ablauf“ gewählt; die Schritte A1 und A3 sind danach gelaufen (A3 über die Übersicht, Schulterdrücken). Der Mismatch in der ersten Ansicht ist daher ein Befund zur Bedienung (Übung ist nicht sichtbar, bevor man den Slot wählt), nicht zu den Daten.

Steps:
  - web A1. 30.11. öffnen → Bankdrücken, 3 Sätze 60 kg × 8 · erste Ansicht zeigte Kniebeuge (112,5 kg × 5, 4 Sätze); nach Wahl „Bankdrücken“ in der Übersicht: Bankdrücken, Sätze 1–3 je 8 × 60 kg, Satz 4 „jetzt“ · match nach Slot-Wahl (Erstansicht mismatch) · device-web-A1.ax.txt (Screenshot in scratch: device-web-A1.png, nur Erstansicht)
  - web A2. Wdh. Satz 1 von 8 auf 9, Fertig, speichern → Meldung „Training gespeichert · 1 von 3 Einheiten diese Woche · 3 Einträge · 1.500 kg bewegt · 70 min“ · match (Satz 1 nach Neuladen 9 × 60 kg); zusätzlich trug ich für Sätze 1–3 RPE 2 nach, weil die Seite es vor dem Speichern verlangte (Zusatzeingabe, kein Schritt der Vorlage) · Reload über goto: Bankdrücken, Sätze 9/8/8 · tree: keine eigene Datei, Ergebnis in device-web-A2 wie oben (Hinweis: Reload per „reload“ landete auf /training, deshalb goto)
  - web A3. 07.12. öffnen, Übersicht, Schulterdrücken · 40 kg × 8, 3 erledigt · match · device-web-A3.ax.txt (Screenshot: device-web-A3.png)
  - web A4. 14.12. öffnen: Vorschau „Das steht heute an“, Warm-up gesperrt, Übungsliste mit Kniebeuge und Schulterdrücken, kein Bankdrücken; Warm-up per Knopf „Warm-up abschließen“ (Lead-Freigabe), dann „Los geht’s“ · Satz eingetragen: Schulterdrücken, 42 kg × 8, RIR 2 · Meldung „Schulterdrücken · Satz 1 gespeichert“ (Pause-Dialog) · speichern → „Training gespeichert“, „1 Eintrag · 336 kg bewegt“, „Besser als letztes Mal: Schulterdrücken +2 kg“, auch an einem Tag in der Vergangenheit · match mit Abweichung: Bankdrücken gibt es an diesem Tag nicht, daher Schulterdrücken · device-web-A4.ax.txt
  - web A5a. 23.11. öffnen, Übersicht: Schulterdrücken 3 erledigt, 38 kg × 8 · Auswahl-Feld zeigt Schulterdrücken als gewählt neben Bankdrücken · Satz 1 auf 9 Wdh., Effort RIR 2 bei Sätzen 1–3 nachgetragen, speichern → „Training gespeichert“ · Neuladen: Schulterdrücken, Satz 1 = 9 × 38 kg · match · device-web-A5a.ax.txt (Screenshot: device-web-A5a.png, Stand vor Änderung)
  - web A5. Trainingsstart (/training), Sonntag 27.12. als „heute“ markiert, „Kein Athletiktraining“ · nächstes Training: in der Wochenliste steht kein weiteres Training nach dem 27.12. (Mo 21. und Mi 23. und Fr 25. sind schon vorbei); „Nächstes Spiel“ Sa 2.1., FV Grün-Weiß · match für „heute“; kein kommendes Training sichtbar · device-web-A5.ax.txt (Screenshot: device-web-A5.png)
  - web B6. /admin/progress (Seite heißt „Analyse“, Athletin Charlotte Lang gewählt, Übungen Bankdrücken und Schulterdrücken, Alle Einträge): 30.11. Bankdrücken 60 kg: Sätze 9/8/8 (RPE 8/8/8) · 07.12. Schulterdrücken 40 kg: 8/8/8 (RPE —) · 14.12. Schulterdrücken 42 kg: 8 (RPE 8), nur Satz 1 · 23.11. Schulterdrücken 38 kg: 9/8/8 (RPE 8/8/8) · match (Zeilen aus Seitentext, Tree im Bericht) · keine Datei, Tree per exec read in der Sitzung
  - web B7. PDF-Export auf derselben Seite → Download „fortschritt_Charlotte_Lang_gesamt.pdf“, kein Fehler · match
  - web B8. /admin/plans leitet auf /admin/planung?t=einzelplaene · Plan Charlotte Lang „U21 Frauen – Kraft & Athletik“ 16.11. – 27.12. · 6 Wochen (16.11. + 6×7 − 1 = 27.12.) · Plan Aaron Bauer „Probeblock 2“ 21.12. – 27.12. · 1 Woche (21.12. + 7 − 1 = 27.12.) · match (Endrechnung stimmt), Weiterleitung: Befund für den Owner, kein Fehler · keine Datei
  - web B9. /admin/monitoring/uebersicht: ohne gewählte Mannschaft nur „Bitte eine Mannschaft über den Hub öffnen.“, kein Fehler · Team-Wochen (1. Mannschaft) zeigt die Spalten bis 21.12. als letzte Woche · match für Wochenstart 21.12., aber nicht auf der Übersicht selbst · keine Datei
  - web C10. /physio/akte/27836f11-… Linus Albrecht: „Status verletzt, aber keine offene Verletzung angelegt.“ · match · keine Datei (Tree aus der Sitzung)
  - web C11. /physio/termine: Seite öffnet, kein Fehler · Reiter „Termine“: „Keine anstehenden Termine.“; Reiter „Verfügbarkeit“: Dienstag 14:00–18:00 und Donnerstag 14:00–18:00, je 8 Slots à 30 min, Physioraum · Erwartung „erster Tag heute oder später“ nicht prüfbar: keine Termine in der Liste · mismatch (kein Termin angeboten, obwohl wöchentliche Zeiten hinterlegt sind) · keine Datei

Konsole und Server: Browserkonsole ohne Fehler und ohne Hydrationswarnung (nur Fast-Refresh-Meldungen). Dev-Server-Ausgabe ohne 500 und ohne Fehlerzeile. Einmal meldete der Browser beim Verlassen von /training/23.11. eine blockierte beforeunload-Bestätigung (Browsermeldung, kein Seitenfehler).

Pending lanes: none

Blocked tool calls: (1) sign-in helper für athletin → browser_expected_url_mismatch, weil eine Physio-Sitzung auf /physio lag; Vorgehen: über „Abmelden“ in der App abgemeldet, dann Helper erneut. (2) Klick auf @e528 im Wiederholungs-Keypad → browser_error „covered by element“; Vorgehen: Seite neu geladen (goto), gespeicherte Werte wurden nach dem Neuladen bestätigt. (3) Klick auf „Übersicht öffnen“ und „Schließen“ mehrfach → browser_stale_ref; Vorgehen: snapshot, neue Refs. (4) Ein Klick auf „Wiederholungen ändern“ öffnete unbeabsichtigt den Keypad für Satz 4; ohne Änderung geschlossen über Neuladen. Kein Guard-Refusal.

Offene Punkte für den Lead: A1 und A2 zeigen ohne Slot-Wahl Kniebeuge; zwei Stellen verlangen Effort (RIR) vor dem Speichern (B6-Vorlage nennt nur Dauer und Aufwand), und die Weiterleitung von /admin/plans sowie der fehlende Termin in C11 sollten geprüft werden. Keine Schritte ohne Daten-Schreiben außer A2, A4, A5a (alle über die App, Lead-Freigabe). Stack und Server: Dev-Server 3116 gestoppt, Tab geschlossen, Emulator nicht betroffen (web-Lane).

Lead zu Runde 1: Die Datenbank bestätigt A1 bis A5a (gelesen nach dem Lauf: 30.11. Bankdrücken 9/8/8 und e1RM 82; 07.12. Schulterdrücken unverändert; 14.12. und 23.11. Schulterdrücken mit Wahl und e1RM). Die drei genannten Abweichungen sind keine Fehler der Aufgabe: Der Trainingsmodus beginnt immer mit der ersten Übung des Tages (Kniebeuge). `/admin/plans` leitete schon vor der Aufgabe weiter (Datei nicht im Diff). „Keine anstehenden Termine“ ist die Liste gebuchter Termine, in der Datenbank steht ab heute keiner. Offen bleiben zwei Ansichten, die Runde 1 nicht gesehen hat: Monitoring-Übersicht mit Mannschaft, angebotene Physio-Termine beim Athleten. Dafür Runde 2.

### Checks (statt CI, ath-ruq)

An c6a08b8, 27.12.2026: `tsc` 0; alle 124 Testskripte grün (TZ=Europe/Berlin, in drei Teilen gleichzeitig: 42, 41, 41; gleiche Regel wie check.mjs: Ausgang 0 und Ausgabe); vier Datumstests zusätzlich in UTC grün. `next build` 0 an demselben Code (Worktree ath-pz716-geraet, nur docs verschieden). Lokale Datenbank an 0156: angriffe 115 Proben ok, pruefe ok (Fingerabdruck gleich). GitHub hat keinen Lauf gestartet.


### Device check, Runde 2 (Stand 3501bdf): match

## Device check — ath-pz7.16
Checking: 3501bdf, round 2, lanes web (headless Tab, Port 3116) on Mac (Chromium headless, Orca-Browser)
Verdict: match (mit zwei Abweichungen beim Aufbau, siehe unten)
Steps:
  - web 1. Athletin (Charlotte Lang, U21 Frauen), Gerät 393×852 (iPhone 16 Pro): /training/physio öffnen → erwartet Di 29.12.2026, 14:00–17:30 alle 30 Min, dann Do 31.12. · gesehen: „Di · Di, 29.12.26“ mit 8 Zeiten 14:00, 14:30, 15:00, 15:30, 16:00, 16:30, 17:00, 17:30 („8 frei von 8“); „Do · Do, 31.12.26“ mit denselben 8 Zeiten; danach Di 05.01.27 und weitere bis 21.01.27. Kein Tag vor heute. Kein Hinweis, dass Buchung aus ist. · match · /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-geraet/device/device-web-1.ax.txt (screenshot /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-geraet/device/device-web-1.png, scratch only)
  - web 2. Athletiktrainer (lokal.at), Gerät 1180×820 quer: /hub öffnen, ein Team wählen, dann Monitoring-Übersicht → erwartet Woche ab Mo 21.12., kein Fehler · gesehen: Team gewählt „1. Mannschaft“ (22 Athleten, /hub/mannschaft/c4c2a4d9-…). /admin/monitoring/uebersicht ohne Team-Adresse zeigt „Bitte eine Mannschaft über den Hub öffnen.“; mit Team-Adresse (?team=c4c2a4d9-…, über den Monitoring-Link des Teams) zeigt sie 22 Athleten-Karten mit ACWR und Chips Well/HRV/CMJ/Submax, vier Verlaufsdiagramme und die Tabelle „Intensität über die Wochen“. Zeilen (Woche ab Montag): 21.12., 14.12., 07.12., 30.11., 23.11., 16.11.; Spalten WOCHE, MO … SO, Ø. Aktuelle Woche 21.12. (letzte Zelle So 27.12. „heute“ im Wochenstrip). Datumslabels der Diagramme: Wellness 30.11.–27.12. (7 Stellen), HRV 30.11.–27.12., CMJ 01.11.–27.12. (je Testtag), Submax 01.11.–27.12. (je Testtag). Zusätzlich dauerhaft sichtbar: „Verfahren werden geladen …“ (grau, unter den Tabs), noch nach rund 12 s. Kein Fehler. · match mit Abweichung (Viewport, siehe unten) · /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-geraet/device/device-web-2.ax.txt (screenshot /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz716-geraet/device/device-web-2.png, scratch only)

Abweichungen beim Aufbau (kein Befund am Code, nur am Lauf):
  - Schritt 2 lief nicht bei 1180×820 quer. Die Orca-Voreinstellungen geben iPad 820×1180 (hoch) und iPad Pro 1024×1366; der Befehl `exec set viewport` ist abgelehnt. Gelaufen ist bei 1024×1366 (iPad Pro). Die Quer-Auflösung 1180×820 wurde nicht geprüft.
  - Schritt 2: Die Übersicht ohne Team-Adresse liefert nur den Hinweis „Bitte eine Mannschaft über den Hub öffnen.“; das Team kam erst über den Monitoring-Link der Teamseite (?team=…). Die Adresse aus dem Auftrag allein reicht also nicht.
  - Zwischen den Rollen habe ich einmal das falsche Konto (Rolle athlet statt athletin) in das Passwortfeld laden lassen; abgesendet wurde es nicht, die Seite wurde neu geladen und mit athletin angemeldet.

Konsole und Server: Der Dev-Server zeigt für alle Seiten 200 oder 307, keine 500. Keine unbehandelte Ausnahme im Log. Die Browser-Konsole selbst habe ich nicht ausgelesen; das gilt als nicht geprüft. Keine Hydration-Warnung im Server-Log.
Gebucht, gespeichert oder geändert: nichts.

Pending lanes: none (Android und iOS nicht Teil dieser Runde)
Blocked tool calls: `orca exec --command "set viewport 1180 820"` → Orca lehnt ab („exec does not run set viewport. Use the typed viewport or set device command.“) → Ich habe auf iPad Pro (1024×1366) ausgewichen. Ein Befehl `set device --name "iPhone 15 Pro"` → „Unknown device“ → mit iPhone 16 Pro (393×852) weitergemacht.

Server gestoppt, Tab geschlossen. Keine Emulator-Sitzung, nichts sonst offen.

Lead zu Runde 2: „Verfahren werden geladen …“ steht in `MonitoringNav` (nicht im Diff). Nachgemessen mit `evidence/ath-pz7.16/nav.mjs`, 1180×820, vier frische Aufrufe der Übersicht als Athletiktrainer: Text weg nach 3195, 695, 677 und 690 ms, keine Konsolenfehler, kein seitlicher Überlauf. Das Stehenbleiben ließ sich bei direktem Aufruf nicht nachstellen; der Weg über den Link der Teamseite ist nicht nachgemessen.


### Gate B

HG 27.12.2026: „Freigeben (Recommended)“. Merge bbc2ae4 (Baum gleich c6a08b8), auf origin bestätigt.
