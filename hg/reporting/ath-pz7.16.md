# Report — ath-pz7.16

## Task: ath-pz7.16
Bead: ath-pz7.16 · Branch: task/ath-pz7.16-rechenfehler
Plan: hg/implementation_plan/ath-pz7.16.md — Rechenfehler (Ersatzübung, 0 als Bestwert, „heute“, Datum der Einheit), dazu ath-9ys und ath-xq9. Review depth: standard.

### Dispatched
- Backend 1: Abschnitt Backend, dazu Schritt 0 (Rundenzahl in test-belegung) und ath-9ys · worktree ath-pz716 → läuft
- Storage 1: Migration 0156 · worktree ath-pz716-b2 → fertig, Commit 994c6de

### Cross-agent adjustments
- Backend fragte nach Schritt 0: Rundenzahl 25 statt 22 hergeleitet. Entscheidung Lead: committet als e390ebc (gehört zu ath-pz7.15, dort zusammengeführt).
- Storage an Backend: `setInjuryPhase` muss `phase_date` selbst übergeben (steht schon im Plan); im Diff prüfen.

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
