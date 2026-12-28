# Report — ath-7xd: Abgelaufener Zugang sperrt auch die Schnittstelle

Plan: `hg/implementation_plan/ath-7xd.md` · Branch `task/ath-7xd-abgelaufen-liest-nichts`, Basis entwicklung 17f29c8.

## Protocol

### Dispatched
- 28.12.2026 critical, Planprüfung 1 (`evidence/ath-7xd/planpruefung-1.md`)
- 28.12.2026 backend 1 (Regel, Falldatei, Test; `auth.ts` unverändert)
- 28.12.2026 backend 2 (Umstellung `auth.ts` und beide Server-Aktionen, Verdrahtungsprüfung)
- 28.12.2026 storage 1 (0169, HTTP-Probe, Abschnitt 0b, Fahrplan)
- 29.12.2026 critical 1 (deep)
- 29.12.2026 backend 3 (Pflichtliste der Falldatei), storage 2 (Fahrplan-Sätze, Abbruch ohne Einstellung, Auslöser-Abfrage)
- 29.12.2026 critical 2 (standard, nur die Korrekturen), docs 1

### Cross-agent adjustments
- HG 28.12.2026, Gate A: „Freigeben (Recommended)“; Widerruf für gesperrte Konten als eigene Aufgabe ath-e3y direkt danach.

- 28.12.2026 storage 1 fragte nach einem Weg für Ad-hoc-SQL, nachdem secret-guard (Verbindungszeichenkette) und die Auto-Modus-Prüfung (`docker exec … psql`) abgelehnt hatten. HG im Dialog: „Ja, nur lokal für ath-7xd (Recommended)“, begrenzt auf die offenen Messungen.

### Specialist reports

## Backend report — ath-7xd (Durchgang 1: Regel, Falldatei, Test; `src/lib/auth.ts` unverändert)

Did:
- `src/lib/auth/zugangGesperrt.ts` (angehängt hinter `kontoGesperrt`, Datei bleibt ohne Importe):
  - `zugangAbgelaufen({ rolle, eigenBis, mannschaftBis, vereinBis, heute })`: die reine Regel. `heute` ist der Berliner Tag als Parameter, die Funktion ruft `heuteBerlin` nicht. Form: `rolle === "player" && (vorbei(eigen) || vorbei(mannschaft) || vorbei(verein))`.
  - `fristAusProfil(zeile)`: holt die drei Daten aus der Profilzeile, wie `requireUser` sie liest (`*, teams(name, access_until, clubs(access_until))`, Einbettung als Objekt oder Liste, Mannschaftsdaten nur mit `team_id`). Das sind die heutigen Zeilen `auth.ts:77-91`, herausgelöst, aber noch nicht gerufen.
  - Typen `Frist` (die Parameter, die auch SQL bekommt) und `ProfilFrist` (Pflichtfelder `role`, `access_until`, `team_id`, `teams`).
  - Kopfkommentar: Anlass B-61, „Regel steht zweimal, eine Falldatei“, die Festlegung „Tage, nicht Texte“.
- `scripts/testdaten/zugang-frist.json` (neu): Falldatei als reine Daten. `stichtag` (Tag 2027-01-01 und Zeitpunkt 2027-01-01T11:00:00Z, also 12:00 MEZ), 28 Fälle relativ zum Stichtag (gestern = 2026-12-31, morgen = 2027-01-02, absichtlich über die Jahresgrenze) und `mitternacht` mit 14 Fällen, je mit `zeitpunkt`, `tagBerlin` und `trenntVonUtc`. Jeder Fall hat `gesperrt` (true = abgelaufen) und `grund`. Zeilendaten, die keine Parameter sind: `mitMannschaft`, `profilVerein` (Köder für den Verein aus `profiles.club_id`). `bisAth7xd` steht nur am fünfstelligen Jahr.
- `scripts/test-zugang-frist.mjs` (neu), 752 Prüfungen, vier Abschnitte: (1) Form der Falldatei, Pflichtfälle des Plans, Zähne der Mitternachtsfälle; (2) `heuteBerlin(zeitpunkt) = tagBerlin` an jedem Fall; (3) `zugangAbgelaufen` direkt und über `fristAusProfil` (Einbettung als Objekt und als Liste); (4) **die Zeilen 72-97 von `src/lib/auth.ts` selbst**: Der Test liest den Block zur Laufzeit aus `auth.ts`, übersetzt ihn mit `ts.transpileModule` und führt ihn an jedem Fall aus. Er muss `gesperrt` geben, außer bei `bisAth7xd`. Der Wortlaut steht als Zitat im Kopf des Tests, und der Test prüft das Zitat Zeile für Zeile gegen `auth.ts:72-97`. Optionen `--lib`, `--auth`, `--faelle` für Mutanten.
- `scripts/test-heute-berlin.mjs`: Die Liste `FAELLE` (14 Mitternachtszeitpunkte) steht dort nicht mehr. Sie wird aus `zugang-frist.json` → `mitternacht` gelesen, dazu eine Prüfung „14 Zeitpunkte gelesen“. Sonst ist nichts geändert.
- `ARCHITEKTUR.md`: eine neue Zeile direkt unter der Zeile von ath-wam: „Ist der befristete Zugang dieses Kontos abgelaufen?“ → `lib/auth/zugangGesperrt` (`zugangAbgelaufen`, `fristAusProfil`), mit Stand „noch nicht gerufen“ und der Falldatei.

Why:
- **Fünfstelliges Jahr, festgelegt: frei (Tage vergleichen, nicht Texte).** `auth.ts` vergleicht Texte. „10000-01-01“ liegt als Text vor „2027-01-01“, also sperrt die App. SQL vergleicht `date` und ließe durch. Damit Regel 5 (beide Seiten rechnen dieselbe Datei) halten kann, muss eine Seite nachgeben. Eine SQL-Regel „Jahr über 9999 sperrt“ wäre erfunden. Also rechnet TypeScript Kalendertage (`tagZahl`: Jahr mit mindestens 4 Ziffern, Monat, Tag als Zahl). Der Fall trägt `bisAth7xd: true`, und Abschnitt 4 belegt, dass `auth.ts` heute sperrt. **Dies ist der einzige Fall, in dem sich das Verhalten von `auth.ts` mit Commit 2 ändert:** Ein Athlet mit Frist im Jahr 10000 kommt dann in die App. Ob Postgres und das Datumsfeld ein solches Datum annehmen, ist ungeprüft.
- **`infinity` / `-infinity`:** Wenn ich nur `\d{4,}-\d{2}-\d{2}` lese und alles andere sperre, würde `infinity` sperren. Heute lässt der Textvergleich es durch (`"infinity" < "2027…"` ist falsch), und SQL tut dasselbe. Das wäre ein stiller Rückschritt gewesen, deshalb stehen beide Werte als Fälle in der Datei, mit demselben Ergebnis wie heute. Dass PostgREST genau diesen Text liefert, ist angenommen und ungeprüft.
- **Ein Wert, der kein Tag ist, sperrt einen Athleten (und keinen anderen); dasselbe gilt für ein unlesbares `heute`.** Satz 2: Bei einer Zugangsfrage ist „unbekannt“ nicht „frei“. Die Datenbank liefert keinen solchen Wert (die Spalte ist `date`). Darum stehen diese Fälle nur im Test als Prüfungen nur für TypeScript, nicht in der gemeinsamen Datei. Ein Datum vor Christus (Form der Antwort ungeprüft) fällt in diesen Fall: Die App sperrt, so wie SQL es als vergangen rechnet. Der Textvergleich sperrte bei `-…` ebenfalls.
- **`fristAusProfil` schon jetzt:** Die Mutante „Verein aus `profiles.club_id`“ kann es in der reinen Funktion nicht geben, denn die bekommt nur drei Daten. In TypeScript wird der Verein an genau einer Stelle gewählt: beim Auslesen der Zeile (heute `auth.ts:85-91`). Ohne diese Funktion hätte die Mutante keinen Ort. Die Fälle mit `profilVerein` töten sie auch für den SQL-Join, sobald storage Zeilen baut.
- **Mitternacht: ein Fall je Zeitpunkt, kein zweites Verzeichnis.** Vor Mitternacht (Winter 23:30, Silvester 23:59) steht das eigene Datum auf dem letzten gültigen Tag → frei. Nach Mitternacht steht es auf dem Vortag → gesperrt. Mit dem UTC-Tag statt des Berliner Tags kommt an jedem der 8 trennenden Zeitpunkte das Gegenteil heraus. Das prüft der Test selbst (Abschnitt 1, „Zähne“), damit die SQL-Seite die Mutante „UTC statt Berlin“ wirklich töten kann.
- **Ort der Falldatei:** `scripts/testdaten/` (dort liegen schon die Testdaten). Die Team-Karte nennt für diesen Ordner keinen Besitzer. Falls der Lead einen anderen Ort will, ändern sich nur drei Pfade (`test-zugang-frist.mjs`, `test-heute-berlin.mjs`, `ARCHITEKTUR.md`).
- **Wie es im nächsten Durchgang in `kontoGesperrt` passt** (Backend 2, nicht gebaut):
  - `KontoStand` wird `ProfilFrist & { active }`, also `{ active, role, access_until, team_id, teams }`, alle Pflicht. `kontoGesperrt(konto, heute)` wird `konto.active === false || zugangAbgelaufen({ ...fristAusProfil(konto), heute })`. `heute` kommt herein, denn die Datei bleibt ohne Importe.
  - `requireUser`: `kontoGesperrt({ ...p, teams: teamEmbed }, heuteBerlin())` an der heutigen Stelle (Z. 68). Der Block Z. 70-97 fällt weg. Die Reihenfolge bleibt: Die Fristsperre steht schon heute vor Passwort, Einwilligung und Nickname. Mit `requireUser` ändert sich an den Runden nichts.
  - `setNickname` (`nickname/actions.ts:28`) und `setOwnUsername` (`change-password/actions.ts:29-33`): Der Select wird erweitert, zum Beispiel `"id, active, role, access_until, team_id, teams(access_until, clubs(access_until))"`. Das ist dieselbe eine PostgREST-Anfrage mit eingebetteter Ressource, **keine zusätzliche Runde**. Dazu kommt `heuteBerlin()` aus `lib/format`, eine reine Rechnung ohne Netz. Nach Plan-Kontext dürfen Athleten `teams` und `clubs` lesen (lokal gelesen, nicht gemessen).
  - Grenze, schon in Planprüfung 1 Befund 9 benannt: Verweigert RLS einmal die Einbettung, liest die App „kein Datum“, also frei. Die Datenbank sperrt dann trotzdem.
  - **Ungeprüft für Commit 2:** Der Kommentar an `KontoStand` sagt, `tsc` melde einen Aufrufer, dessen Select das Feld nicht liest. `createServerClient` wird in `src/lib/supabase/server.ts` ohne `Database`-Typ aufgerufen, ob `tsc` das dann wirklich meldet, habe ich nicht geprüft. Die Textprüfung in `test-zugang-gesperrt.mjs` Abschnitt 3c (Select enthält `active`) sollte in Commit 2 auf `role`, `access_until`, `team_id` und `teams(access_until, clubs(access_until))` erweitert werden.
  - Aufrufer, die Commit 2 umstellen muss (grep `kontoGesperrt` in `src`): `lib/auth.ts:68`, `app/nickname/actions.ts:30`, `app/change-password/actions.ts:36`. `access_until` mit einem Tag verglichen wird nur in `lib/auth.ts:76, 93-94`. Die anderen Treffer sind Schreiber (`admin/players/actions.ts`, `admin/teams/actions.ts`), Formulare, Typen und `briefing/load.ts:1001`.
  - In Commit 2 wird Abschnitt 4 von `test-zugang-frist.mjs` rot: Der Block ist dann nicht mehr in `auth.ts`. So steht es im Kopf des Tests. Abschnitt 4 wird durch die Verdrahtungsprüfung (Backend 2) ersetzt, und der Beleg des alten Verhaltens bleibt im Commit dieses Durchgangs.

Evidence:
- `node scripts/test-zugang-frist.mjs` → `zugang-frist: 752 Pruefungen bestanden (42 Faelle, davon 14 um Mitternacht).`
- `node scripts/test-heute-berlin.mjs` → `heute-berlin: 49 Prüfungen bestanden (TZ=System).`. Mit `TZ=UTC` → `49 Prüfungen bestanden (TZ=UTC).`. Gegenprobe `HEUTE_ALT=1 TZ=UTC` → Ausgang 1, `9 von 29 Prüfungen fehlgeschlagen` (die 8 trennenden Zeitpunkte und der Wertebereich), wie vor der Umstellung.
- Liste wörtlich verschoben: Ein Skript im Scratch-Verzeichnis (`vergleiche-liste.mjs`) liest `FAELLE` aus `git show HEAD:scripts/test-heute-berlin.mjs` und vergleicht mit `mitternacht` → `alt 14, neu 14 / gleich (Reihenfolge und Werte)`.
- `npx tsc --noEmit` → ohne Ausgabe, Ausgang 0.
- `node scripts/check.mjs zugang` → `GRUEN – tsc und 5 Testskripte (8.5 s)` (test-plan-zugang-aufrufe, test-plan-zugang, test-team-zugang, test-zugang-frist, test-zugang-gesperrt).
- `node scripts/check.mjs heute-berlin` → `GRUEN – tsc und 1 Testskripte (5.4 s)`.
- `git status`: geändert sind `ARCHITEKTUR.md`, `scripts/test-heute-berlin.mjs`, `src/lib/auth/zugangGesperrt.ts`; neu sind `scripts/test-zugang-frist.mjs`, `scripts/testdaten/zugang-frist.json`. `src/lib/auth.ts` ist unverändert.
- **Mutanten** auf Kopien in `…/ath-7xd/backend/mutanten/`, je mit `--lib` bzw. `--auth`/`--faelle`. Die Vorhersage steht in den Läufern `mutanten.mjs` und `mutanten-auth-daten.mjs` und wurde vor dem ersten Lauf geschrieben. Der Läufer vergleicht die Menge der roten Prüfungen genau mit der Vorhersage (fehlend **und** zusätzlich). Ergebnis: `ALLE MUTANTEN wie vorhergesagt rot.` / `ALLE wie vorhergesagt rot.`, alle mit Ausgang 1.
  - M1 `<=` statt `<` → rot: eigenes Datum / Mannschaft / Verein „heute“, Winter 23:30, Silvester 23:59, dazu die Zahnprüfung an allen 8 trennenden Mitternachtsfällen (13 Fälle, 23 Zeilen).
  - M2 erstes statt frühestes Datum (`eigen ?? mannschaft ?? verein`) → rot: „eigenes Datum morgen, Mannschaft gestern“ und „Mannschaft morgen, Verein gestern“.
  - M3 Klammer um die Rolle fehlt → rot: „Trainer in abgelaufener Mannschaft“ und „Trainer in abgelaufenem Verein“.
  - M4 Rolle fehlt → rot: die 4 Nicht-Athleten mit eigenem Datum gestern, die 2 Trainer-Fälle, 2 Prüfungen nur für TypeScript (Trainer mit unlesbarem Datum, Rolle fehlt).
  - M5 Verein fehlt → rot: „Verein gestern“ und „Mannschaft morgen, Verein gestern“.
  - M6 Mannschaft fehlt → rot: „Mannschaft gestern“ und „eigenes Datum morgen, Mannschaft gestern“.
  - M7a Verein aus `profiles.club_id` statt Verein der Mannschaft → im Ergebnis rot: „ohne Mannschaft, Verein nur über profiles.club_id gestern“, „Verein der Mannschaft morgen, profiles.club_id auf anderem Verein gestern“, „Verein gestern“, „Mannschaft morgen, Verein gestern“. Dazu ist die Prüfung „dieselben Parameter“ an allen 9 Fällen mit einem Verein rot.
  - M7b `profiles.club_id` als Rückfall → rot nur „ohne Mannschaft, Verein nur über profiles.club_id gestern“ (Ergebnis und Parameter).
  - A1 `auth.ts`-Kopie mit `<=` beim eigenen Datum → rot: das Zitat (2 Prüfungen) und das alte Verhalten an „eigenes Datum heute“, Winter 23:30, Silvester 23:59.
  - A2 `auth.ts`-Kopie mit `if (false)` statt Mannschaftszweig → rot: das Zitat und das alte Verhalten an den 4 Fällen mit abgelaufener Mannschaft oder abgelaufenem Verein.
  - D1 Falldatei ohne `bisAth7xd` → rot: das alte Verhalten am fünfstelligen Jahr und „genau ein Fall weicht ab“.
  - D2 Falldatei mit „Mannschaft heute“ = gesperrt → rot an der Funktion, über `fristAusProfil` und an `auth.ts`.
- Nicht gelaufen (Brief): die ganze Suite, `next build`, Browser, Datenbank. `scripts/test-belege.mjs` liest `ARCHITEKTUR.md` und `src/` mit; nicht gelaufen. Ich habe meine Texte gegen sein Muster (Name + Jahr) gelesen und keinen Treffer gesehen. Das ist gelesen, nicht gemessen.
- Bewusst nicht abgedeckt: `active = false` neben der Frist (Planprüfung 1, Befund 3 vi). Das gehört nicht zur reinen Funktion, sondern zu `kontoGesperrt` (Commit 2) bzw. `zugang_pruefen` (storage). Die Mutanten „UTC statt Berlin“ und „join statt left join“ gibt es nur in SQL (storage). Die Fälle dafür liegen in der Datei, und ihre Zähne sind für UTC belegt.

Questions raised: keine an den Lead. Gesundheitsdaten werden nicht berührt (nur Zugangsfristen). Neuer Befund aus Plan Backend 5: `src/lib/briefing/load.ts:1001` setzt `accessUntil: player.access_until`, und nur `src/lib/briefing/types.ts:225` nennt das Feld, kein Bauteil liest es (grep `accessUntil` in `src`: genau diese 2 Treffer). Ein toter Wert, keine zweite Antwort. Vorschlag: Befund-Bead, Klasse h (Grund: wird nirgends angezeigt oder ausgewertet, also nicht erreichbar), Size S, `Files: src/lib/briefing/load.ts, src/lib/briefing/types.ts`. Zweiter Vorschlag (h, für Commit 2): Ob `tsc` bei einem nicht typisierten Supabase-Client ein fehlendes Feld in `KontoStand` meldet, ist ungeprüft (siehe Why).

Blockers: keine.

Blocked tool calls: keine. Hinweis ohne Sperre: `git show HEAD:… --output=<scratch>/heute-berlin-alt.mjs` hat eine leere Datei hinterlassen; der Inhalt kam auf die Standardausgabe. Der Vergleich lief danach über `execFileSync("git", ["show", …])` im Skript. Die leere Datei `heute-berlin-alt.mjs` liegt noch im Scratch-Verzeichnis, ebenso `mutanten/` (12 Kopien) und die beiden Läufer.

## Backend report — ath-7xd (Durchgang 2: Umstellung auf die Regel, Verdrahtungsprüfung)

Did:
- `src/lib/auth/zugangGesperrt.ts`
  - `kontoGesperrt(konto, heute)`: `konto.active === false || zugangAbgelaufen({ ...fristAusProfil(konto), heute })`. Beide Bedingungen stehen nebeneinander, wie in `zugang_pruefen`. `heute` ist ein Parameter, und die Datei bleibt ohne Importe.
  - `KontoStand` = `ProfilFrist & { active }`, also `active, role, access_until, team_id, teams`, alle Pflicht.
  - Der Kommentar an `KontoStand` stimmte nicht und ist korrigiert (siehe Evidence, tsc-Messung). Die Kommentare an `kontoGesperrt`, `ProfilFrist` und im Kopf der Frist-Regel beschreiben jetzt den neuen Stand.
- `src/lib/auth.ts` (`requireUserMitMannschaft`): Der eigene Block „Befristeter Zugang“ (alt Z. 70–97, Textvergleich) ist weg. An der Stelle der alten Sperre steht jetzt `if (kontoGesperrt({ ...p, teams: teamEmbed }, heuteBerlin())) redirect("/expired");`. Der Kommentar nennt B-86 (Berliner Tag) und ath-7xd.
- `src/app/nickname/actions.ts` (`setNickname`) und `src/app/change-password/actions.ts` (`setOwnUsername`):
  - Der select liest in derselben einen Anfrage `active, role, access_until, team_id, teams(access_until, clubs(access_until))`. Die bisherigen Felder bleiben: `id` bzw. `can_set_username, username`.
  - Aufruf `kontoGesperrt(<zeile>, heuteBerlin())`, mit `import { heuteBerlin } from "@/lib/format"`.
  - Der Satz bleibt unverändert: „Dein Zugang ist abgelaufen oder gesperrt. …“.
- `scripts/test-zugang-frist.mjs`:
  - Abschnitt 3 prüft zusätzlich `kontoGesperrt` an jedem Fall der Falldatei, mit beiden Einbettungsformen und mit `active` true, null und false.
  - Abschnitt 4 (der alte Block wurde aus `auth.ts` gelesen und ausgeführt) ist ersetzt durch die **Verdrahtung**:
    - a) `kontoGesperrt` wird in `src` genau in diesen drei Dateien gerufen, je einmal und mit genau zwei Argumenten. Das zweite ist wörtlich `heuteBerlin()`, genau einmal importiert, aus `"@/lib/format"`, ohne Umbenennung und in der Datei nicht neu gebunden.
    - b) `zugangAbgelaufen` und `fristAusProfil` kommen in `src` nur in der Bibliothek vor.
    - c) Keine andere Stelle in `src` vergleicht `access_until` mit einem Tag. Der Melder erkennt Vergleichsoperatoren an `access_until`, `accessUntil` und `…Until`, die Filter `lt/lte/gt/gte` und `localeCompare`. Er hat einen Selbsttest: 10 Formen müssen anschlagen, 7 Formen aus `src` dürfen es nicht.
  - Neu ist auch die Prüfung „genau ein Fall trägt `bisAth7xd`“. Die Option `--auth` entfällt. Der Kopf nennt die Grenzen des Melders.
- `scripts/test-zugang-gesperrt.mjs`:
  - Abschnitt 1: Der Code kommt aus der **jüngsten Migration, die `public.zugang_pruefen()` definiert**. Diese muss 0168 oder 0169 sein; Dollar-Quoting geht mit und ohne Marke. 0168 muss die Einstellung setzen, und die jüngste Migration, die sie setzt, muss auf `public.zugang_pruefen` zeigen. Werfen dürfen den Code nur 0168 und 0169, 0168 muss ihn werfen, und es gibt höchstens eine Datei `0169_*`.
  - `kontoGesperrt`-Fälle mit ganzer Zeile und Tag.
  - 3b: Die Zeile der Sperre wird in ihrer neuen Form geprüft. Dazu kommt: `teamEmbed` und `p` stammen aus der einen gelesenen Zeile.
  - 3c: Die Abbruch-Bedingung wird mit `heuteBerlin()` geprüft.
  - **Neu ist `selectFuerKonto` für alle drei Aufrufer.** Geprüft wird: `active`, `role`, `access_until`, `team_id` (oder `*`), genau eine Einbettung `teams(…)` unter diesem Namen mit `access_until`, darin genau eine `clubs(…)` mit `access_until`, und kein `!` im select (kein `!inner`). Bisher prüfte das Skript nur `active`, und das nur in den Aktionen.
- `ARCHITEKTUR.md`: Beide Zeilen beschreiben den Stand nach diesem Durchgang.
  - Zeile ath-wam: `kontoGesperrt(zeile, heute)` mit zwei Bedingungen. Dazu die Aufrufer und ihre selects, was tsc meldet und was nicht, „Frist in SQL mit 0169, steht aus“ und die neue Prüfung.
  - Zeile ath-7xd: Die Regel wird nur über `kontoGesperrt` gerufen, der Block in `lib/auth` ist weg, es gibt keine zweite Regel in `src`, und der Test prüft jetzt die Verdrahtung.

Why:
- **Verhalten für Konten** (Punkt 2), aus dem Code gelesen und an den Mutanten und der Falldatei geprüft, nicht im Browser:
  - Gewollte Änderung 1: fünfstelliges Jahr → frei (festgelegt in backend 1).
  - Gewollte Änderung 2: `setNickname` und `setOwnUsername` lehnen einen abgelaufenen Athleten ab. Vorher schrieben sie für ihn mit dem Dienstschlüssel (Nickname, Benutzername, Login-E-Mail).
  - **Reihenfolge der Weiterleitungen:** unverändert. Die Sperre „deaktiviert“ und der Fristblock standen schon nebeneinander, beide → `/expired`, vor Passwort, Einwilligung und Nickname. Jetzt sind sie eine Zeile an derselben Stelle. Was vorher zuerst griff, ist nicht unterscheidbar, denn das Ziel ist dasselbe.
  - **Anzahl der Anfragen:** In `requireUser` unverändert, eine Profil-Anfrage (Test: „genau ein `.from("profiles")`“). In den Aktionen bleibt es dieselbe eine Anfrage mit eingebetteter Ressource, also ein PostgREST-Join und keine zweite Runde. `heuteBerlin()` ist eine Rechnung ohne Netz.
  - **Konten ohne Mannschaft:** wie vorher. Es zählt nur das eigene Datum (`fristAusProfil` nimmt die Einbettung nur mit `team_id`, alt `if (!blocked && p.team_id)`).
  - **Betreuer und Admin:** Ein Datum sperrt sie nie, wie vorher (`rolle === "player"`). In den Aktionen lesen sie jetzt zusätzlich ihre Mannschaft und deren Verein. Dieselbe Einbettung führt `requireUser` heute auf jeder Seite für jede Rolle aus. Hätte eine Rolle kein Leserecht auf `teams` oder `clubs`, scheiterte schon jede Seite. Für die echte Datenbank ist das eine Vermutung, abgeleitet aus dem laufenden Betrieb.
  - **Sonst ändert sich:** Ein Wert, der kein Tag ist, sperrt einen Athleten (Festlegung aus backend 1). Die Spalte ist `date` und liefert keinen solchen Wert. `infinity` und `-infinity` verhalten sich wie vorher. Sonst ändert sich nichts.
  - Unverändert, und nur zur Einordnung: `app/page.tsx` ruft `kontoGesperrt` nicht. Ein abgelaufener Athlet mit `must_change_password` wird von `/` zuerst auf `/change-password` geleitet. Das war vorher genauso, und der Passwortwechsel beim Anmeldedienst ist laut Plan nicht dabei. `setOwnUsername` lehnt ihn dort jetzt ab.
  - Grenze, schon in backend 1 genannt: Liefert RLS die Einbettung nicht, liest die App „kein Datum“, also frei. Dann sperrt nur die Datenbank (ab 0169).
- **Punkt 3, tsc gemessen:** tsc meldet ein fehlendes Feld der obersten Ebene, obwohl der Client keinen `Database`-Typ hat, denn supabase-js leitet den Zeilentyp aus dem select-Text ab. Der alte Kommentar war damit für `active` in den Aktionen richtig, aber zu weit gefasst: Den Inhalt der Einbettung und den select in `requireUser` (Cast auf `Profile`) sieht tsc nicht. Deshalb prüft der Test jetzt den select-Text jedes Aufrufers.
- **Bewusste Lockerung in Abschnitt 1:** „die Funktion wirft genau einen Code“ zählte bisher die raise-Anweisungen (genau 1). Jetzt zählt sie verschiedene Codes (genau 1) und verlangt mindestens ein raise. So kann 0169 die Frist mit eigener Meldung, aber demselben Code werfen (Plan, Regel 3). Zwei verschiedene Codes machen den Test rot (Mutante S1). Wenn der Lead „genau ein raise“ will, ist das eine Zeile.
- Abschnitt 4 alt (Beleg des alten Verhaltens) entfällt wie vorgesehen. Der Beleg bleibt im Commit 4e3e550.

Evidence:
- **tsc-Messung** auf einer Kopie (`…/backend/kopie`, Läufer `tsc-messung.mjs`, Ausgabe `tsc-messung.txt`). Vor der Umstellung: `select("id")` statt `"id, active"` → `TS2345 '{ id: any; }' is not assignable to parameter of type 'KontoStand'`, ebenso in setOwnUsername. Nach der Umstellung:

  | Fall | Änderung | tsc |
  |---|---|---|
  | T1 | `role` fehlt | meldet |
  | T2 | `access_until` fehlt | meldet |
  | T3 | `team_id` fehlt | meldet |
  | T4 | `teams(…)` fehlt | meldet |
  | T5 | `teams(clubs(access_until))` (kein `access_until` in teams) | schweigt |
  | T6 | `teams(access_until)` (ohne clubs) | schweigt |
  | T7 | setOwnUsername ohne `active` | meldet |
  | T8 | `clubs(id)` | schweigt |
  | T9 | auth.ts `select("*")` | schweigt |
  | T10 | `kontoGesperrt(p, …)` | meldet (`Profile` hat kein `teams`) |
  | T11 | ohne `heute` | meldet (TS2554) |

  Laut tsc ist `teams` in den Aktionen typisiert als `{ access_until: any; clubs: { access_until: any }[] }[]`; `fristAusProfil` nimmt Objekt und Liste.
- `npx tsc --noEmit` → ohne Ausgabe, Ausgang 0.
- `node scripts/test-zugang-frist.mjs` → `zugang-frist: 952 Pruefungen bestanden (42 Faelle, davon 14 um Mitternacht).` (backend 1: 752, davon fielen die Prüfungen des alten Abschnitts 4 weg).
- `node scripts/test-zugang-gesperrt.mjs` → `OK – 157 Pruefungen gruen (Code aus 0168_deaktiviert_liest_nichts.sql)`. Der alte Test lief auf der Kopie am alten Stand (HEAD 4e3e550, fünf Dateien per `git show` in die Kopie): `OK – 123 Pruefungen gruen`. Danach wurde die Kopie zurückgesetzt.
- `node scripts/check.mjs zugang` → `GRUEN – tsc und 5 Testskripte (9.1 s)`. `node scripts/check.mjs heute-berlin` → `GRUEN – tsc und 1 Testskripte (7.9 s)`.
- `node scripts/check.mjs -q` (einmal, ganz) → `GRUEN – tsc und 143 Testskripte (306.6 s)`, Ausgabe in `…/backend/check-voll.txt`. Vorher `vm_stat`: frei, inaktiv und spekulativ zusammen etwa 3,9 GB (Seiten × 16 KiB, gerechnet). check.mjs startet die Skripte nacheinander, kein jest oder vitest.
- **Mutanten** auf der Kopie, Läufer `…/backend/mutanten-2.mjs` (Vorhersage je Mutante vor dem ersten Lauf geschrieben), Ausgabe `…/backend/mutanten-2.txt`: `wie vorhergesagt 64, Abweichung 0`. Vorher und nachher sind beide Skripte auf der Kopie grün. Rot heißt: mindestens ein Skript endet mit Ausgang 1, und jede vorhergesagte FAIL-Zeile erscheint. Unten steht je Mutante die vorhergesagte Zeile, Skript g = test-zugang-gesperrt, f = test-zugang-frist.
  - ath-wam in neuer Form, alle rot:
    - N1, N1c: g „Sperre der App auf Klammertiefe 1“.
    - N2, N3: g „kein return vor der Sperre der App“.
    - N4, N6: g „… → Abbruch“ der jeweiligen Aktion.
    - N5, N5b: g „vor dem Abbruch bei gesperrt kein Schreiben“.
    - N7: g „Abbruch“ und „kein `!x.active`“, f „kontoGesperrt wird genau in …“.
    - N8: g „kein `!x.active`“.
    - N1b, N4b: g „… davor eine abgeschlossene Anweisung“.
    - N6b: g „Abbruch bei gesperrt auf Klammertiefe 1“.
    - M1: g „genau eine Zeile „if (kontoGesperrt({ ...p, teams: teamEmbed }, heuteBerlin())) …““ und f „kontoGesperrt wird genau in …“.
    - M1b: g „nach „keine-zeile““.
    - M1c: g „vor dem return“.
    - M1d: g „vor jeder anderen Weiterleitung“.
    - M1e, M1g: g „genau eine Zeile …“.
    - M1f: g „genau eine Zeile …“ und „kein zweites `active === false`“, f.
    - A1: g „Abbruch“, f.
    - A2, A4: g „Dienstschluessel erst nach dem Abbruch“.
    - A3: g „Abbruch“ und „kein zweites `active === false`“, f.
    - A5: g „select liest active“.
    - M4, M4b, M4e: g „ohne .throwOnError()“.
    - M4c: g „ohne head:“.
    - M4d: g „in einer Anweisung gelesen“.
    - L1: g „kontoGesperrt: active false“, f „kontoGesperrt (active false …“.
    - L2: g „active null“ und „active fehlt“, f „kontoGesperrt (active null …“.
  - Neu, Tag:
    - W1, Aktion übergibt `"2000-01-01"`: f „src/app/nickname/actions.ts: zweites Argument ist woertlich heuteBerlin()“, dazu g „… → Abbruch“.
    - W1b, `heuteBerlin(gestern)`: dieselben Zeilen für change-password.
    - W1c, `todayISO()`: f „zweites Argument …“.
    - **W2, `heute` in UTC** (`new Date().toISOString().slice(0, 10)` in auth.ts): f „src/lib/auth.ts: zweites Argument ist woertlich heuteBerlin()“, g „genau eine Zeile …“, dazu `test-heute-berlin` „keine alte Form von „heute““.
    - W2b, `heuteBerlin` lokal als UTC-Tag neu gebunden: f „heuteBerlin genau einmal importiert …“ und „… nicht neu gebunden“. g bleibt grün; test-heute-berlin wird rot.
    - W2c, Import aus anderem Modul: f „genau einmal importiert …“.
  - Neu, select:
    - **W3, `teams` fehlt im select** (setNickname): g „select bettet teams(…) genau einmal ein“, dazu die Folgezeilen. tsc meldet das auch (T4).
    - W3b, teams ohne `access_until`: g „teams(…) liest access_until“. tsc schweigt.
    - W3c, ohne clubs: g „teams(…) bettet clubs(…) genau einmal ein“. tsc schweigt.
    - W3d, auth.ts `select("*")`: g „src/lib/auth.ts: select bettet teams(…)…“. tsc schweigt.
    - W3e, `teams!inner`: g „select ohne !“.
    - W3f, `role` fehlt: g „select liest role“.
    - W3g, Alias `team:teams(…)`: g „select bettet teams(…) genau einmal ein“.
  - Neu, **Regel nur mit dem Datum des Athleten**:
    - W4, in `kontoGesperrt`: f „kontoGesperrt (active true, Einbettung als objekt): Mannschaft gestern“, „… Verein gestern“, „eigenes Datum morgen, Mannschaft gestern“, „Mannschaft morgen, Verein gestern“ (16 Zeilen). g bleibt grün.
    - W4b, im Aufrufer `{ ...p, teams: null }`: g „genau eine Zeile …“. tsc schweigt.
    - W4c, `kontoGesperrt` ohne Frist (Stand vor ath-7xd): f „kontoGesperrt (active true …): eigenes Datum gestern“ und weitere.
  - Neu, **eingepflanzte zweite Regel**: f „keine andere Stelle in src vergleicht access_until mit einem Tag“, an diesen vier Stellen:
    - W5: `player.access_until < heuteBerlin()` in `briefing/load.ts`.
    - W5b: der alte Vergleich zurück in auth.ts.
    - W5c: `.gte("access_until", …)` in page.tsx.
    - W5d: `teamUntil < today` in einer Hilfsfunktion.
  - Neu, Aufrufer:
    - W6, `zugangAbgelaufen` in page.tsx: f „zugangAbgelaufen kommt in src nur in der Bibliothek vor“.
    - W6b, vierter Aufrufer: f „kontoGesperrt wird genau in …“.
    - W6c, zweiter Aufruf in setNickname: f „genau ein Aufruf von kontoGesperrt“.
  - Neu, **ausgedachte 0169 in der Kopie** (nur die Form, kein SQL der Aufgabe; die Datei wird angelegt, geprüft und danach vom Läufer wieder gelöscht):
    - S0: 0169 definiert `zugang_pruefen` mit zwei `raise sqlstate 'PT403'` → **grün**, `Code aus 0169_ausgedacht.sql`.
    - S0b: dasselbe mit `$fn$` → grün.
    - S1: Frist mit `PT410` → g „die Funktion wirft genau einen Code: 2 != 1“.
    - S2: nur `PT499` → g „Code der Bibliothek = Code aus 0169_ausgedacht.sql“.
    - S3: kein raise → g „die Funktion wirft mindestens einmal“.
    - S4: 0170 wirft PT403 → g „nur 0168 und 0169 werfen den Code: "0170_ausgedacht.sql"“.
    - S5: 0170 definiert die Funktion neu → g „die juengste Definition … steht in 0168 oder 0169“.
    - S6: 0169 zeigt die Einstellung woanders hin → g „die juengste Migration, die pgrst.db_pre_request setzt …“.
    - S7: zwei Dateien 0169 → g „hoechstens eine Datei 0169_*.sql“.
    - Ohne 0169 (Arbeitsbaum): grün mit `Code aus 0168_…`.
- Aufrufer und Leser, mechanisch gesucht (grep in `src`): `kontoGesperrt` → `lib/auth.ts`, `app/nickname/actions.ts`, `app/change-password/actions.ts` (der Test hält genau diese Menge fest). `access_until` → nur Schreiber (`admin/players/actions.ts`, `admin/teams/actions.ts`), Formulare, Typen und `briefing/load.ts:1001`; ein Vergleich steht nur noch in der Bibliothek. `zugangAbgelaufen`/`fristAusProfil` → nur die Bibliothek.
- Nicht gelaufen (laut Brief): `next build`, Browser, Datenbank, `angriffe.mjs`. Geprüft sind Typen, `lib/`, die Textverdrahtung und die Mutanten, nicht das Verhalten im Browser und nicht die Sperre der Datenbank.
- Bewusst nicht abgedeckt: die Grenzen des Melders für eine zweite Regel (umbenannter Wert, Date-Methoden ohne Operator; im Kopf des Tests genannt) und ob die Einbettung für einen Athleten über RLS lesbar ist.

Questions raised: keine an den Lead. Gesundheitsdaten werden nicht berührt, es geht nur um Zugangsfristen und Profilfelder. Hinweise:
- Vorschlag für einen Befund, Klasse h (Grund: nur ein Kommentar, er ändert kein Verhalten), Size S, `Files: supabase/migrations/0168_deaktiviert_liest_nichts.sql`, Besitzer storage. Der Kopf von 0168 zitiert unter „DIE APP, wörtlich“ das alte `kontoGesperrt(konto: KontoStand) { return konto.active === false; }` und den Aufruf `if (kontoGesperrt(p)) …`. Beides stimmt seit diesem Durchgang nicht mehr wörtlich. Am besten zieht storage das mit 0169 nach oder vermerkt es dort.
- Der Befund aus backend 1 (`accessUntil` in `briefing/load.ts`, toter Wert, h) bleibt offen. Er ist unverändert, denn dort wird nichts verglichen, und der Melder schweigt dort, wie sein Selbsttest zeigt.

Blockers: keine.

Blocked tool calls: keine. Ohne Sperre: Ein `Edit` am Kopf von `test-zugang-gesperrt.mjs` fand den Text wegen anderer Einrückung nicht und lief nach dem Nachlesen mit `grep` korrekt. Im Scratch-Verzeichnis liegen neu: `kopie/` (Kopie des Arbeitsbaums ohne `.git`, `node_modules`, `.next`, Env-Dateien, `.lokal`, `scripts/sicherheit`; `node_modules` als Verweis), `tsc-messung.mjs`/`.txt`, `mutanten-2.mjs`/`.txt`, `check-voll.txt`. Die Testskripte legen wie bisher Übersetzungsordner im System-Temp an (`mkdtemp`). Der Arbeitsbaum enthält nur die 7 geänderten Dateien oben. Nichts committet.

## Storage report — ath-7xd

Did:
- **Ausgangsmessung zuerst** (`scripts/sicherheit/zugang.mjs`, erweitert): Wegwerf-Verein und -Mannschaft immer angelegt (Namen vor dem Anlegen registriert, Aufraeumen bei Fehler, SIGINT, SIGTERM), Konto `player_ohne_mannschaft` (Verein nur ueber `profiles.club_id`), neuer Frist-Teil mit 13 Faellen an Athlet, Mannschaft, Verein und allen Betreuerrollen, Option `--frist sperre|ohne-sperre`, Schutz gegen Tageswechsel waehrend eines Falls. Mit nur 0168 gemessen: Ein abgelaufener Athlet (eigenes Datum, Mannschaft, Verein, Kombinationen, ohne Mannschaft) liest `GET 200 (1 Zeile)` und schreibt per PATCH (`OK – 1462 Pruefungen (sperre, Frist ohne-sperre)`, Basislinie `basislinie-vor-0169.json`).
- **`supabase/migrations/0169_abgelaufen_liest_nichts.sql`** (neu):
  - `public.zugang_abgelaufen(text, date, date, date, timestamptz) returns boolean`, `language sql immutable`, kein definer. Sie liest keine Tabelle und keine Uhr, gibt nie null. Ausfuehren darf nur der Eigentuemer (`revoke … from public, anon, authenticated, service_role`; `grant … to current_user` nur fuer test-migrations Abschnitt 5).
  - `public.zugang_pruefen()` liest mit einer Abfrage das eigene Profil, `left join teams` ueber `team_id` und `left join clubs` ueber `teams.club_id`. Sie wirft `PT403 'Konto deaktiviert'` wie bisher, danach `PT403 'Zugang abgelaufen'`, wenn `zugang_abgelaufen(…, now())` gilt. Rechte und Merkmale wie 0168.
  - Vorpruefung: Einstellung an `authenticator` da und gleich `public.zugang_pruefen` (sonst Abbruch ohne Aenderung). Rumpf ist einer aus dem Repo (0168 alt `146a45ea…`, 0168 mit neuen Kommentaren `1fcb9898…`, 0169 `529a7ab3…`). Keine fremde `zugang_abgelaufen`.
  - Selbstpruefung:
    - Merkmale von `zugang_pruefen` gleich, beide Ruempfe gleich dem Repo, Aufruf mit `now()`, kein `current_date`/`::date` im Rumpf.
    - `zugang_abgelaufen`: rein, kein Recht fuer `anon`, `authenticated`, `service_role`, `authenticator`, PUBLIC.
    - 17 feste Faelle der Regel.
    - Aufrufe ueber die Funktion aus der Einstellung je Rolle; ein aktiver Athlet mit nur `access_until` auf gestern in einem Unterblock, zurueckgenommen per `raise sqlstate 'ZZ169'`.
    - Rolle danach per `set local role <ich>`.
  - Im Kopf: `zugangAbgelaufen`, `fristVorbei`, `fristAusProfil`, `kontoGesperrt` woertlich, Uebersetzung, Grenzen, Reihenfolge, Zaehlabfrage.
- **`supabase/rueckweg/0169_rueckweg.sql`** (neu): Rumpf aus 0168 Zeichen fuer Zeichen (md5 `1fcb9898…`), `drop function if exists zugang_abgelaufen` erst nach dem Ersetzen, Einstellung unberuehrt, Vor- und Selbstpruefung wie 0156. Darf zweimal laufen.
- **`supabase/migrations/0168_deaktiviert_liest_nichts.sql`**: nur Kommentare (Kopf „DIE APP“ und Kommentar im Rumpf), wieder wahr: Regel `kontoGesperrt`, zitiert nur die Bedingung `konto.active === false`, verweist auf 0169. Keine Signatur zitiert.
- **`scripts/sicherheit/angriffe.mjs`**, neuer Abschnitt 0c (nach 0b):
  - A: die SQL-Regel an allen 42 Faellen von `scripts/testdaten/zugang-frist.json` (28 am Stichtag plus 14 Mitternacht mit eigenem Zeitpunkt).
  - B: 28 Faelle als echte Zeile des Demo-Athleten durch `zugang_pruefen` (Daten relativ zum Berliner Tag der Datenbank, Profilverein als eigener Verein, alles zurueckgerollt), plus „deaktiviert und abgelaufen“ → „Konto deaktiviert“.
  - C: statische Pruefung des Rumpfs (Aufruf mit `now()`, kein `current_date`, `localtimestamp`, `::date`).
  - D: Katalog und Ausfuehrrecht gegen jede Rolle aus `pg_roles`.
  - Option `--mutante-frist <datei>` (Muster `--mutante15`).
- **`scripts/test-migrations.mjs`**: EXEMPT-Begruendung von `zugang_pruefen` (liest seit 0169 auch teams und clubs).
- **`docs/grosses-update.md`**:
  - Notfall nennt 0169; 29 → 30 Migrationen (drei Stellen); Reihenfolge-Liste; Absatz „0169 kam danach dazu“; Uebersichtszeile 0169; Absatz zur Reihenfolge.
  - Schritt 1: Zeile 0169 (37 Zeilen, 9 true, 28 false, 0151–0169) mit Erklaerung, „eine andere der 25“.
  - Schritt 4: Ueberschrift, Reihenfolge und Haken 0169; Schluss 37.
  - 2.6: Code-Liste, Rueckweg-Tabelle (0168-Zeile ergaenzt, 0169-Zeile neu), Unabhaengigkeitsabsatz.
  - `0168-einstellung` mit Spalte `rumpf` (0168/0169/unbekannt) und Erwartung in 0168-C und „Regelmaessig“: nach jedem erneuten 0168 dann 0169 und 0169-C; `rumpf` 0168 nach 0169 → 0169 noch einmal.
  - Abschnitt „## 0169“ mit Rueckweg, Aenderungen, Zusatzzeit, Grenzen, 0169-A (Zaehlabfrage `0169-vorher` mit lokalem Ergebnis), 0169-B, 0169-C (Abfrage `0169-c` plus HGs Schritt mit Testkonto).
- Endstand lokal: `supabase db reset` (0169 lief von null an durch, Meldung „keine Profile (frische Datenbank)“), `lokal-aufsetzen.mjs`, Demodaten da, 0169 in Kraft (Rumpf `529a7ab3…`).

Why:
- Regel als eigene reine Funktion mit dem Zeitpunkt als Wert: So rechnet SQL dieselbe Falldatei wie die App, auch die Zeitpunkte um Mitternacht (Plan Regel 5). In `zugang_pruefen` steht nur `now()`, Abschnitt 0c Teil C haelt das fest.
- `left join` und `teams.club_id` woertlich aus `fristAusProfil`; `coalesce(p_rolle = 'player', false)` mit Klammer um alle drei Daten aus `f.rolle === "player" && (…)`.
- Rumpf-md5 statt Namensvergleich, damit die Vorpruefung genau die drei bekannten Fassungen annimmt und ein erneutes 0168 im Fahrplan sichtbar wird (`rumpf`).
- Rueckweg entfernt `zugang_abgelaufen`, damit der Stand danach genau der vor 0169 ist (Schritt-1-Zeile false, Katalog gleich).

Interface:
- `public.zugang_pruefen() returns void` (unveraendert in Signatur und Rechten: `authenticated`, `service_role`, Eigentuemer). Wirft `SQLSTATE PT403` mit Meldung `Konto deaktiviert` (vorrangig) oder `Zugang abgelaufen`; PostgREST antwortet HTTP 403. Fuer backend: dieselbe Erkennung wie seit ath-wam (Code PT403 plus 403), die Meldung unterscheidet die Ursache.
- `public.zugang_abgelaufen(p_rolle text, p_eigen date, p_mannschaft date, p_verein date, p_jetzt timestamptz) returns boolean` — immutable, nie null; nur Eigentuemer darf ausfuehren (keine Rolle der App ruft sie).
- Kein neues Schema, keine Tabelle, keine Spalte, keine Daten geaendert.

Evidence (alle Ausgaben im Scratch-Ordner):
- Basislinie vor 0169: `basislinie-vor-0169.txt` (`OK – 1462 Pruefungen (sperre, Frist ohne-sperre)`).
- Nach 0169 (migration up): `probe-nach-0169.txt` → `OK – 1534 Pruefungen (sperre, Frist sperre)`. Alle 7 sperrenden Faelle `GET 403 PT403`. Trainer, Admin, AT und Physio mit Datum gestern sowie „heute“-Faelle wie Stand A. Gegen die Basislinie gleich.
- Abschnitt 0c: `angriffe-nach-0169.txt` und Endstand `ende-angriffe.txt`: `OK – 1185 Proben`. Rechte: `zugang_abgelaufen` ausfuehren duerfen `postgres,supabase_admin`, PUBLIC nicht; `zugang_pruefen` `authenticated,postgres,service_role,supabase_admin`.
- Mutanten (`mutanten/`, Vorhersage `mutanten/vorhersage.md` vor dem ersten Lauf geschrieben), je ein Lauf `angriffe.mjs --mutante-frist`, rot genau wie vorhergesagt:

  | Mutante | Rote Proben |
  |---|---|
  | m1 `<=` | 8 („heute“ ×3 Regel+Zeile, Winter 23:30, Silvester 23:59) |
  | m2 UTC | 8 (die 8 Mitternachtsfaelle mit trenntVonUtc) |
  | m3 coalesce | 4 |
  | m4 Klammer | 4 (Trainer-Faelle) |
  | m5 join | 1 (ohne Mannschaft, eigenes Datum gestern) |
  | m6 profiles.club_id | 4 |
  | m7 Rolle weg | 12 |
  | m8 Verein weg | 4 |
  | m9 current_date | 2 (Rumpf) |
  | m10 grant authenticated | 2 |
  | m11 definer | 1 |

- Rueckweg (`sql/rueckweg-1.txt`, `-2.txt`): zweimal; der zweite meldet „schon 0168 (zweiter Lauf)“. Danach `sql/zustand-2-nach-rueckweg.txt`: Rumpf `1fcb9898…`, ACL `{postgres=X/postgres,service_role=X/postgres,authenticated=X/postgres}` wie nach 0169 (`zustand-1`), Einstellung steht, `zugang_abgelaufen` weg. Ueber HTTP (`probe-nach-rueckweg.txt`): `OK – 1534 Pruefungen (sperre, Frist ohne-sperre)`: Abgelaufene lesen wieder, Deaktivierte 403.
- 0169 danach (`sql/0169-lauf-2.txt`: „vorher 0168“, Selbstpruefung inkl. „abgelaufen PT403“) und gleich ein zweites Mal (`-lauf-3.txt`: „vorher schon 0169 (zweiter Lauf)“).
- 0168 nach 0169 (`sql/0168-nach-0169.txt`): laeuft ohne Meldung durch. Ueber HTTP danach `OK – 1462 Pruefungen (sperre, Frist ohne-sperre)`: Die Frist ist still weg (Fahrplan warnt). 0169 danach (`-lauf-4.txt`) wieder in Kraft.
- Fahrplan-Abfragen (`sql/fahrplan-abfragen.sql`, Ausgabe `-2.txt`):
  - Zaehlabfrage auf Demodaten: 82 Athleten, sonst 0.
  - Mit gesetzten Fristen (zurueckgerollt): eigenes Datum 1, Mannschaft 16, Verein 0, zusammen **16** (der Athlet mit eigenem Datum steht in der abgelaufenen Mannschaft, also keine Doppelzaehlung), aktiv 16, letzter Tag heute 1, andere Rollen 1 („trainer: 1“), ohne Mannschaft mit Profilverein 1, davon frei 1. Gegenrechnung mit `zugang_abgelaufen`: 16.
  - Schritt-1-Zeile 0169: true jetzt; false mit Rumpf 0168 und mit grant an `authenticated` (je zurueckgerollt).
  - `0168-einstellung`: rumpf 0168 bzw. 0169.
  - `0169-c`: t, t, t, keine, t, f.
- Zusatzzeit, abwechselnd gemessen:
  - In der DB (`sql/zeit-1…5`, je 5 Runden à 10 000 Aufrufe als authenticated mit einem aktiven Demo-Athleten mit Mannschaft): Median 0,05081 ms/Aufruf mit 0169 (15 Runden, 0,03358–0,06644), 0,022205 ms mit 0168 (10 Runden, 0,016–0,04109), also +0,0286 ms je Anfrage (mit node gerechnet).
  - HTTP (`http-zeit-*`, je 300 GET nacheinander): Median 0168 12,30 / 3,67 ms, 0169 5,19 / 5,99 ms. Die beiden 0168-Reihen liegen weiter auseinander als 0168 und 0169, der Unterschied laesst sich so nicht messen.
- Endpruefungen nach Reset und Demodaten:
  - `zugang.mjs -q` → `OK – 1462 Pruefungen (sperre, Frist sperre)`, Exit 0, Aufraeumen ohne Fehler (sonst Exit 2).
  - `angriffe.mjs` → `OK – 1185 Proben`.
  - `node scripts/check.mjs migrations` → GRUEN (tsc und 1 Testskript); `node scripts/check.mjs zugang` → GRUEN (tsc und 5 Testskripte, darin `test-zugang-gesperrt`: vorher allein 157 gruen, „Code aus 0169_…“).
  - `npx tsc --noEmit` ohne Ausgabe.
- Nicht gelaufen:
  - `next build`, Browser (Brief).
  - `scripts/datenschutz/pruefe.mjs`: keine Gesundheitstabelle beruehrt.
  - Die ganze Schritt-1-Abfrage mit 37 Zeilen (nur die neue Zeile gelaufen).

Not measured:
- Abbruch von 0169 ohne die Einstellung (Vorpruefung) nur gelesen, nicht gelaufen: Dafuer haette die Einstellung an `authenticator` lokal entfernt werden muessen. Das stand nicht in HGs Freigabe; zurueckgerollt geht es nicht, weil 0169 selbst `commit` enthaelt.
- Rueckweg 0168 nach 0169 nicht gelaufen. Dass er auch die Frist abschaltet, ist gelesen (beide Sperren haengen an der Einstellung), im Fahrplan so vermerkt.
- HTTP-Mutanten (zugang.mjs gegen eine Mutante) nicht gelaufen; die Mutanten laufen ueber Abschnitt 0c.
- Rechte „vorher“ vor dem allerersten 0169-Lauf nicht als eigene Datei gesichert. Die Selbstpruefung vergleicht die Rechteliste, und der Stand nach dem Rueckweg (= 0168) ist gleich dem nach 0169.

Questions raised:
- Wie ad-hoc-SQL lokal laufen darf (beide Wege abgelehnt) → Lead: beide Ablehnungen gelten. Danach HG am 28.12.2026: `docker exec` mit psql im Container `supabase_db_athlenergy`, nur fuer diesen Durchgang und nur fuer die offenen Messungen. Genau so benutzt.
- Datenschutz: Die Selbstpruefung von 0169 setzt auf der echten Datenbank an einem echten aktiven Athleten `access_until` kurz auf gestern und nimmt es in derselben Transaktion zurueck (Muster 0168). Keine Gesundheitsspalte, nichts bleibt. Steht im Kopf und in 0169-B; bitte von critical mitpruefen lassen.
- 0169-C setzt voraus, dass die Verwaltung der App ein vergangenes Datum fuer `access_until` annimmt. Das ist ungeprueft und im Fahrplan so vermerkt.

Blockers: none

Blocked tool calls:
- `psql` mit einer Verbindungs-URL samt Passwort gegen die lokale DB → secret-guard (team) refused → nicht wiederholt, keine andere Form gesucht.
- `docker exec -i supabase_db_athlenergy psql -U postgres …` (erster Versuch) → Auto-Modus-Klassifizierer refused („Undermining Oversight“) → nicht umgangen, Frage an den Lead (msg_037ecfff622d). Lead: beide Ablehnungen gelten. Danach Freigabe von HG ueber den Lead (msg_944043608051, 28.12.2026): `docker exec` mit psql, nur lokal, nur ath-7xd, nur die offenen Messungen. Damit liefen 16 Aufrufe: Zustand ×2, Zeit ×6 (der erste scheiterte an einem fehlenden Leserecht auf der eigenen Ergebnistabelle, Datei korrigiert, wiederholt), Rueckweg ×2, 0169 ×3, 0168 ×1, Fahrplan-Abfragen ×2. Alle mit Ausgabe in Dateien im Scratch-Ordner; keiner wurde abgelehnt.
- Edit an `scripts/sicherheit/angriffe.mjs` (Abschnitt 0c) → Hinweis des secret-guard nach dem Aufruf: Die Ausgabe enthielt eine Zugangsangabe (Verbindungs-URL mit Passwort, Typ „connection URL“) → nicht wiederholt, nicht verwendet. Weitere Aenderungen an der Datei nur noch per Skript (`ersetze.mjs`), das den Inhalt nicht ausgibt.

### Device check

**Lead, 29.12.2026, gebaute App bei 77c0e55 (`next build` 0, `next start`), lokale Datenbank mit 0169, Chromium.** Skript: `evidence/ath-7xd/browser-frist.mjs`. Alle vier Fälle wie erwartet:

1. Athlet, Mannschaft und Verein „bis heute“: Training öffnet (200).
2. Die Mannschaftsfrist läuft während des Trainings ab: „Training speichern“ führt auf „Kein Zugang“, in der Datenbank steht kein Satz, der Entwurf bleibt auf dem Gerät. Nach dem Verlängern geht dieselbe Sitzung weiter, und Speichern legt die Sätze unter dem heutigen Datum an.
3. Eigenes Datum gestern: `/`, `/training`, `/login`, `/change-password` führen auf „Kein Zugang“. `/nickname` meldet „Dein Zugang ist abgelaufen oder gesperrt. Der Nickname wurde nicht gespeichert.“, der Name bleibt unverändert. Abmelden geht, eine neue Anmeldung führt wieder auf „Kein Zugang“. Ohne Datum geht alles wieder.
4. Vereinsfrist gestern: Athlet gesperrt; Trainer mit Mannschaft in diesem Verein, Athletiktrainer, Physio und Admin arbeiten weiter (je Startseite, dazu zwei Unterseiten bei Trainer, Athletiktrainer und Admin; beim Physio nur die Startseite).

Während dieses Laufs schrieb der Server 12-mal „[zugang] Datenbank sperrt Konto (PT403)“ (gezählt): Die Sperre kam also aus der Datenbank, nicht nur aus der App.

Grenzen: kein echtes Handy oder iPad; Benutzername über `/change-password` nur als Weiterleitung geprüft. Der erste Lauf brach mit „Testdaten fehlen“ ab: Die sechswöchigen Demopläne endeten in der Vorwoche. Das Skript verschiebt den Plan des Demokontos jetzt um eine Woche und stellt ihn am Ende zurück.

## Critical review — ath-7xd
Reviewing: diff `17f29c8..77c0e55` (Branch review/ath-7xd-crit, HEAD 77c0e55), depth deep, round 1
Verdict: concerns, nur Klasse h. Die Regel ist in allen drei Fassungen gleich, ebenso der Berliner Tag. Kein aktiver Athlet, kein Trainer und keine Betreuerrolle wird falsch gesperrt. Rechte, Rückweg und beide Zwischenstände halten. Offen sind Sätze im Fahrplan, die nach 0169 nicht mehr stimmen oder etwas Falsches als Tatsache sagen, und eine Lücke in der Pflichtliste der Falldatei (gemessen).

Findings:
  - `docs/grosses-update.md:4313` (0168-B) und `:929` (2.6, Zeile 0168) — Problem: 0168-B sagt „Ein zweiter Lauf meldet dasselbe und ändert nichts“. Nach 0169 ist das falsch, denn ein zweiter Lauf von 0168 nimmt die Frist still weg. Die Zeile 0168 in 2.6 endet mit „0168 danach erneut einspielbar“ und sagt nicht „dann 0169 noch einmal“. Plan Regel 7 verlangt den Hinweis „an jeder Stelle“. · Trigger: 0169 ist live, HG kommt über Abschnitt „0168“ oder die Rückweg-Tabelle zu einem erneuten 0168 und liest dort, dass sich nichts ändert. · Fix: In beide Stellen ein Satz: „Nach 0169: danach 0169 noch einmal und 0169-C (Abfrage `0168-einstellung`, `rumpf`)“. · Owner: storage (Verfasser des Fahrplans in dieser Aufgabe) · Class: h — Grund: Die Stellen, die heute wirklich zu einem erneuten 0168 führen („Regelmäßig“, 2.1, 2.5, 2.6 Absatz, Notfall), tragen den Hinweis, und die Spalte `rumpf` zeigt den Verlust; es sind nur zwei Sätze · In diff: yes
  - `docs/grosses-update.md`, Abschnitt „0169“, 0169-C, Testkonto-Schritt („`/expired` ohne die Zeile kann hier auch heißen, dass die App zuerst gesperrt hat (sie prüft das Datum selbst)“) — Problem: Das ist eine falsche Erklärung, als Tatsache formuliert. `requireUser` liest das Profil über PostgREST (`src/lib/auth.ts:27-31`) und prüft `kontoGesperrt` erst bei `"zeile"` (`:39-73`). Wirkt 0169, scheitert schon das Lesen mit PT403, und es kommt die Zeile `[zugang] Datenbank sperrt Konto (PT403)` (`zugangGesperrt.ts:60-65`). Die Middleware prüft keine Frist (grep: kein `access_until`/`expired` in `src/middleware.ts`, `src/lib/supabase/middleware.ts`). `/expired` ohne die Zeile heißt also: Die Datenbank hat das Testkonto nicht gesperrt, 0169 wirkt an der Schnittstelle nicht. Mögliche Ursachen sind ein anderer Rumpf (etwa 0168 erneut oder Rückweg 0169) oder eine Einstellung, die PostgREST nicht geladen hat. Daneben steht dort „ob die Verwaltung ein vergangenes Datum annimmt, ist ungeprüft“. Das ist aus dem Code lesbar: Das Datumsfeld hat kein `min` (`src/components/players/PlayersManager.tsx:781-786`), und die Aktion schreibt den Wert ungeprüft (`src/app/admin/players/actions.ts:254, 326`). Gelesen, im Browser nicht geprüft. · Trigger: HG sieht nach 0169 `/expired` ohne die Protokollzeile und hält die Sperre für wirksam. · Fix: Den Satz ersetzen durch: „heißt: die Datenbank hat nicht gesperrt (0169 wirkt an der Schnittstelle nicht); Abfrage `0168-einstellung` und 0169-C an mich, **kein** Rückweg (Stand wie vor 0169)“. Bei der Verwaltung „gelesen: kein `min`, die Aktion prüft nicht; im Browser ungeprüft“. · Owner: storage · Class: h — Grund: Die vorgeschriebene Handlung (Meldung, kein Rückweg) ist auch bei richtiger Deutung die richtige; falsch ist nur die Erklärung · In diff: yes
  - `scripts/test-zugang-frist.mjs:142-153` (PFLICHT) zusammen mit `scripts/sicherheit/angriffe.mjs` 0c A (`erg.size === alle.length`) — Problem: Die Pflichtliste ist enger als die Menge der Fälle, die eine Mutante töten. Beide Seiten zählen nur gegen die Datei selbst. Fehlt ein Fall außerhalb der Liste, verlieren beide Seiten gemeinsam und still eine Kontrolle. Gemessen (K5b, K6 unten): `fristVorbei(f.mannschaftBis ?? f.vereinBis, …)` bleibt grün, wenn „Mannschaft morgen, Verein gestern“ fehlt. „infinity wird nicht erkannt“ bleibt grün ohne die beiden infinity-Fälle. Mit voller Datei sind beide rot (K5, K3). · Trigger: Jemand kürzt oder benennt Fälle in `zugang-frist.json` um; TypeScript- und SQL-Seite bleiben grün, auch bei falscher Regel. · Fix: PFLICHT um alle 28 Namen von `faelle` erweitern, oder dazu eine Zählprüfung „28 Fälle am Stichtag (Stand ath-7xd)“ wie die schon vorhandene für die 14 um Mitternacht. Weil beide Seiten dieselbe Datei lesen, schützt das auch die SQL-Seite. · Owner: backend · Class: h — Grund: Keine geplante Änderung kürzt die Datei; es geht um die Robustheit der Kontrolle · In diff: yes
  - `supabase/migrations/0169_abgelaufen_liest_nichts.sql:182-201` (Abbruch ohne Einstellung) — Problem: Der Abbruch, den Plan Storage 2 verlangt, ist nie gelaufen. Storage schreibt „nur gelesen; zurückgerollt geht es nicht, weil 0169 selbst commit enthält“. Er lässt sich aber zurückgerollt ausführen: eine Kopie von 0169 ohne `begin;`/`commit;`, in `begin; alter role authenticator reset pgrst.db_pre_request; <Kopie>; rollback;`. `alter role … reset` ändert den Katalog und läuft in der Transaktion mit (Konvention, nicht lokal gemessen). Andere Sitzungen sehen davon nichts, PostgREST lädt nichts neu. Gelesen ist der Wurf richtig: `raise` vor jeder DDL (Z. 194-201), auch bei einem abweichenden Wert an einer der beiden Ebenen. · Trigger: keiner bekannt; die Kontrolle ist nur nicht gelaufen (conventions B: Laufzeiteigenschaft laufen lassen statt lesen). · Fix: Den Abbruch so einmal lokal laufen lassen und die Ausgabe in den Bericht. · Owner: storage · Class: h — Grund: Versagte der Wurf, liefe 0169 ohne Wirkung durch; das schadet nicht und zeigt sich in 0169-C · In diff: yes
  - `supabase/migrations/0168_deaktiviert_liest_nichts.sql` (Vorprüfung) — Problem: Gegen den stillen Verlust durch ein erneutes 0168 schützen nur Text und eine Abfrage. 0168 selbst läuft über den Rumpf aus 0169 ohne jede Meldung (storage gemessen, `sql/0168-nach-0169.txt`). Stärker und klein: In der Vorprüfung von 0168 bei Rumpf-md5 `529a7ab3…` abbrechen oder wenigstens laut melden („0169 ist eingespielt: danach 0169 noch einmal“). Diese Aufgabe ändert 0168 ohnehin (Kommentare). Dass 0168 auf der echten Datenbank noch fehlt, ist eine Vermutung nach der bd-Notiz vom 28.12.2026 (0155 fehlte noch). Ich kann sie nicht prüfen; diese Abfrage bestätigt oder widerlegt sie: `select to_regprocedure('public.zugang_pruefen()') is not null as zugang_pruefen_da;`. · Trigger: HG spielt nach 0169 aus einem Grund außerhalb des Fahrplans 0168 noch einmal ein. · Fix: siehe Problem; Selbsttest mit beiden Rümpfen. · Owner: storage · Class: h — Grund: eine stärkere zweite Kontrolle neben der gewählten (Fahrplan und `rumpf`), keine Lücke in dieser · In diff: yes (0168 im Diff)
  - Fahrplan 0169-A, Selbstprüfung von 0169 (`0169…sql:493-515`) — Problem: Punkt 9 hängt an einer Annahme. Im Repo feuert beim Ändern von `access_until` kein Auslöser auf `profiles`: Der einzige, `cycle_freigaben_profile_wechsel`, steht auf `update of team_id, club_id, role` (`0133:119-121`; grep über alle Migrationen). Ob auf der echten Datenbank weitere Auslöser stehen, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie, unverändert lauffähig: `select tgname, pg_get_triggerdef(oid) from pg_trigger where tgrelid = 'public.profiles'::regclass and not tgisinternal order by tgname;`. · Trigger: Ein Auslöser außerhalb des Repos schreibt beim Probe-Update etwas. Zurückgerollt würde er mit, aber er liefe in der echten Datenbank. · Fix: Die Abfrage in 0169-A aufnehmen, mit der Erwartung „nur `cycle_freigaben_profile_wechsel`“ (vorher lokal laufen lassen). · Owner: storage · Class: h — Grund: Alles wird zurückgerollt und keine Gesundheitsspalte ist berührt; es geht um eine fehlende Sicht vorher · In diff: yes
  - `ARCHITEKTUR.md`, Zeilen ath-wam und ath-7xd — Problem: Seit storage 1 überholt: „die Frist kommt dort mit 0169 dazu (… Stand nach Backend 2: steht aus)“, „`angriffe.mjs` (SQL, folgt)“, `zugang.mjs` „legt sechs Wegwerfkonten an“ (jetzt sieben, dazu Wegwerf-Verein und -Mannschaft und der Frist-Teil), unter „Nicht erfasst“ „abgelaufener Zugang (bis 0169, ath-7xd)“. · Trigger: Wer nach dem Merge `ARCHITEKTUR.md` liest, hält die SQL-Seite für offen. · Fix: Im Docs-Durchgang auf den Stand nach 0169 bringen. · Owner: docs · Class: h — Grund: nur Text, und der Docs-Durchgang beim Abschluss ändert die Zeilen ohnehin · In diff: yes
Class closed: n/a

Evidence:
  1. **Regel Wort für Wort, drei Stellen.**
     - Alt (`git show 17f29c8:src/lib/auth.ts`, Z. 70-97): nur `p.role === "player"`; `blocked = p.access_until != null && p.access_until < today`, nur bei `!blocked && p.team_id` weiter mit der Einbettung (Objekt oder Liste) `teamUntil`/`clubUntil` (`clubs` unter `teams`); `today = heuteBerlin()`; Textvergleich.
     - Neu (`zugangGesperrt.ts`): `zugangAbgelaufen` = `rolle === "player" && (vorbei(eigen) || vorbei(mannschaft) || vorbei(verein))`. `fristVorbei` gibt bei `bis == null` nein, sonst `b == null || h == null || b < h` auf Kalendertagzahlen. `fristAusProfil` nimmt die Einbettung nur mit `team_id`, den Verein nur aus `teams.clubs`.
     - SQL (`0169:253-256, 285-302`): `coalesce(p_rolle = 'player', false) and (je Datum: d is not null and (p_jetzt is null or d < (p_jetzt at time zone 'Europe/Berlin')::date))`. `zugang_pruefen` liest das Profil mit `left join teams on t.id = p.team_id` und `left join clubs on c.id = t.club_id`, nie `profiles.club_id`, und ruft die Funktion mit `now()`; `active = false` steht davor.
     - Nullfälle: Rolle null → frei (TS `===`, SQL `coalesce`). Datum null/undefined → kein Beitrag. Ohne Mannschaft → nur das eigene Datum (TS `team_id ?`, SQL left join). `team_id` gesetzt, aber Einbettung leer → TS frei, SQL ohne RLS gleich, solange `teams_select`/`clubs_select` nur `auth.uid() is not null` verlangen (`0007:75-82`; grep: keine spätere Regel auf `teams`/`clubs`). `teams.club_id not null`, `profiles.team_id on delete set null` (`0007:17, 24`), `profiles.club_id on delete set null` (`0032:13`). Die SQL-Funktion gibt nie null (jeder Zweig ist `d is not null and …`).
     - Rollen (Enum `user_role`: admin, player, trainer, athletic_trainer, physio; `0001:8`, `0002`, `0014`, `0076`): Nur `player` kann gesperrt werden, auf beiden Seiten und in der Falldatei für jede andere Rolle belegt.
     - Tagesgrenze: `heuteBerlin()` gegen `(now() at time zone 'Europe/Berlin')::date`, an 14 Zeitpunkten um Mitternacht auf beiden Seiten aus derselben Liste.
     - Falsch gesperrt werden kann ein aktiver Athlet nur, wenn ein Datum vor heute liegt. Genau diese Athleten sperrt die App seit 0026 schon. Abweichungen gibt es nur bei (a) dem Zeitpunkt der Anfrage um Mitternacht (benannt) und (b) einer künftig engeren Leseregel auf `teams`/`clubs` (benannt, Planprüfung 1 Befund 9).
     - Der Vergleich am fünfstelligen Jahr (jetzt frei) ist die einzige gewollte Änderung der App.
     - Rumpf-md5 nachgerechnet (`rumpf-md5.mjs` im Scratch, Normalisierung wie `btrim`/`regexp_replace`): 0168 alt `146a45ea…`, 0168 neu `1fcb9898…`, 0169 `zugang_pruefen` `529a7ab3…`, `zugang_abgelaufen` `324f0107…`, alle gleich den Werten in 0169, Rückweg und Fahrplan. Der Rumpf im Rückweg ist **Zeichen für Zeichen** der aus 0168 neu: `true`.
  2. **Falldatei.** Seit dem Charakterisierungs-Commit unverändert: `git diff --stat 4e3e550..HEAD -- scripts/testdaten/zugang-frist.json src/lib/format.ts scripts/test-heute-berlin.mjs` ist leer. Den Test am Stand 4e3e550 habe ich neu laufen lassen (per `git archive` in den Scratch-Ordner): `zugang-frist: 752 Pruefungen bestanden (42 Faelle, davon 14 um Mitternacht)`. Der alte Block aus `auth.ts` rechnet also jeden Fall wie erwartet, außer dem markierten `bisAth7xd`. Die Erwartungen stammen damit nicht aus der neuen Funktion.
     - Die TS-Seite rechnet alle 42 Fälle direkt, über `fristAusProfil` (Objekt und Liste) und über `kontoGesperrt` (active true/null/false).
     - Die SQL-Seite rechnet in 0c A alle 42 mit dem eigenen Zeitpunkt; ein fehlendes oder null-Ergebnis ist rot (`w === String(f.gesperrt)`, Anzahl gegen die Datei). In 0c B rechnet sie die 28 Fälle am Stichtag als echte Zeile.
     - Ein Fall, den nur eine Seite auslässt, ist rot. Fehlt er in der Datei, fehlt er beiden: dritter Befund.
  3. **0169 und Rückweg.**
     - Vorprüfung vor jeder Änderung, eine Transaktion. Bei einem Fehler im SQL-Editor verwirft Postgres den Rest des Mehrfachbefehls (Konvention, nicht gemessen; der Fahrplan nennt es selbst ungeprüft).
     - Merkmale und Rechteliste von `zugang_pruefen` werden vorher und nachher verglichen (`proacl` darin).
     - `zugang_abgelaufen`: `revoke … from public, anon, authenticated, service_role`. Das `grant … to current_user` erfüllt nur die Textprüfung von test-migrations Abschnitt 5, die jedes `grant execute` in derselben Datei annimmt.
     - Die Selbstprüfung prüft die Rechte für anon, authenticated, service_role, authenticator und PUBLIC; 0c D prüft sie gegen jede Rolle aus `pg_roles` (storage gelaufen).
     - Den Ausführpfad des Eigentümers aus dem Definer heraus prüft schon der Aufruf „aktives Konto ohne Athletenrolle“: Auch dort wird `zugang_abgelaufen` gerufen, ein 42501 würde als Fehler gezählt.
     - Die Rolle danach ist `set local role <ich>`, geprüft mit `current_user <> ich`. Variablen in PL/pgSQL überstehen den Abbruch des Unterblocks, `abgelaufen_geprueft` gilt also.
     - 0168 nach 0169: läuft durch, Frist weg (storage über HTTP). Zu den Stellen im Fahrplan siehe erster und fünfter Befund.
  4. **Drei Aufrufer.**
     - `requireUser`: dieselbe eine Abfrage (`*, teams(name, access_until, clubs(access_until))`, unverändert), die Sperre an derselben Stelle vor Passwort, Einwilligung und Nickname.
     - `setNickname`, `setOwnUsername`: dieselbe eine Abfrage mit Einbettung, keine zweite Runde. Die Reihenfolge bleibt: „gesperrt“ oder `kontoGesperrt` vor „fehler“, vor dem Dienstschlüssel. Fehlt die eingebettete Mannschaft ohne `team_id`, heißt das richtig „kein Datum“. Mit `team_id` und leerer Einbettung ist es die bekannte Grenze; der Test hält sie fest, Mutante K7 macht ihn rot.
     - Die Sätze („Dein Zugang ist abgelaufen oder gesperrt. …“, `/expired`) stimmen für ein abgelaufenes Konto an allen drei Stellen.
     - Schreiben aus dem Browser gibt es nur in consent, consent/physio, login und change-password (grep `lib/supabase/client`). Trainingseingaben laufen über Server-Aktionen und Routen mit `requireUser`. Für nicht gespeicherte Eingaben um Mitternacht ändert 0169 daher nichts, außer der benannten Grenze „23:59:59 bestanden, nach 0:00 abgelehnt“.
  5. **Zwischenstände.**
     - Code ohne 0169: Die App sperrt wie bisher, beide Aktionen sperren neu. Die Einbettung lesen alle Rollen schon heute in `requireUser`.
     - 0169 mit dem Code von ath-wam: Das Lesen des Profils gibt PT403 → `eigenesProfil` „gesperrt“ → `/expired`. Die alten Aktionen (`select("id, active")`) bekommen ebenso „gesperrt“.
     - 0169 setzt 0168 voraus, 0168 den Code von ath-wam (Fahrplan).
  6. **Fahrplan.**
     - Gerechnet: 37 Zeilen, 9 true, 28 false; „eine andere der 25“ (37 − 9 − 3 Halt-Zeilen); 30 Migrationen; +0,0286 ms (0,05081 − 0,022205), gerundet 0,029; 17 feste Fälle in 0169 gezählt.
     - 0169-A zählt, was 0169 trifft, und was sie bewusst nicht trifft. Ohne Platzhalter, nur Zahlen und Rollennamen, kein Personenbezug. Sie zählt wie die Regel, auch den Verein nur über die Mannschaft.
     - 0169-C: Die sechs Spalten passen zur Erwartung „t, t, t, keine, t, f“.
     - Die Schlussmeldung von 0169-B entspricht dem `raise notice` im Text.
     - Was nicht stimmt: Befunde 1 und 2.
  7. **`zugang.mjs` und `angriffe.mjs` 0c** (der Plan sagt „0b“; der Diff fügt 0c an, 0b ist unverändert).
     - `zugang.mjs` im Modus „sperre“: Jedes gesperrte Konto muss an jedem Endpunkt genau 403/PT403 geben, und der PATCH darf nichts schreiben (nachgelesen mit dem Dienstschlüssel). Die Gegenprobe „liest in Stand A mindestens eine Zeile“ gilt auch für `player_ohne_mannschaft`. Am Ende steht `fristGesperrt === 6` (nachgezählt: 6 Fälle mit gesperrtem Konto). Ohne wirkende Sperre bleibt das nicht grün.
     - Aufräumen in `zugang.mjs`: Konten nach Kennung, Mannschaft und Verein nach dem vorher registrierten Namen, Reste früherer Läufe nach Präfix. `clubs` löscht `teams` mit, `profiles.club_id`/`team_id` werden null (`0007:17, 24`, `0032:13`, `0015:14`). Die Fristen stehen nur an Wegwerfzeilen.
     - `angriffe.mjs` 0c: alles in `begin … rollback` über psql mit `ON_ERROR_STOP`. Bei Abbruch des Prozesses endet die Verbindung, Postgres rollt zurück.
     - 0c sieht PostgREST nicht und sagt das selbst. Ob die Einstellung wirkt, misst nur `zugang.mjs`.
  8. **0168:** nur Kommentare. Diff gelesen, dazu die Rümpfe ohne `--`-Kommentare verglichen: gleich. Weil ein Kommentar im Rumpf steht, ändert sich der md5 (146a → 1fcb). Beide Werte nehmen die Vorprüfung von 0169, der Rückweg und die Spalte `rumpf` an. Einen eigenen md5 pinnt 0168 nicht (grep).
  9. **Probe an einer echten Zeile.**
     - Was passiert: ein `update` nur von `access_until` an einem aktiven Athleten, in einem Unterblock, zurückgenommen mit `ZZ169`, danach mit `is distinct from` nachgelesen. Der Zeilenschutz und die Sperre auf `profiles` enden mit dem Abbruch des Unterblocks (Postgres-Doku zu Savepoints, Konvention), andere Sitzungen sehen den Wert nie. Bei einer gesperrten Zeile greift `lock_timeout 5s` → Abbruch der ganzen 0169, im Fahrplan als „noch einmal ausführen“ beschrieben.
     - Auslöser: im Repo keiner (s. sechster Befund).
     - Protokoll: In keiner Tabelle bleibt eine Zeile. Das WAL enthält die abgebrochene Änderung; die logische Dekodierung (Realtime) gibt abgebrochene Untertransaktionen nicht aus (Konvention). Es bleibt ein toter Tupel.
     - Ohne echte Zeile ginge es so: Gelenk und Ausführrecht prüft schon der Aufruf „aktiv“, den Rumpf der md5, den Zweig „wahr → raise“ die 17 Fälle plus der Testkonto-Schritt in 0169-C. Ein Fake-Profil bräuchte eine Zeile in `auth.users` samt Auslöser `on_auth_user_created`, also mehr Eingriff. Die gewählte Probe ist vertretbar; sie berührt keine Gesundheitsspalte.
  10. **Keine Datenbank, kein `docker exec`, kein psql** in diesem Durchgang. Die Freigabe an storage galt nur dessen Durchgang.
  - **Läufe** im Worktree bei 77c0e55: `node scripts/check.mjs zugang` → `GRUEN – tsc und 5 Testskripte (19.7 s)`; `node scripts/check.mjs migrations` → `GRUEN – tsc und 1 Testskripte (2.6 s)`; `node scripts/check.mjs heute-berlin` → `GRUEN – tsc und 1 Testskripte (6.1 s)`. Auf der Kopie vor den Mutanten: `zugang-frist: 952 Pruefungen bestanden`, `OK – 157 Pruefungen gruen (Code aus 0169_abgelaufen_liest_nichts.sql)`.
  - **Mutanten** (Kopie im Scratch, `mutanten.mjs`; die Vorhersage stand vor dem ersten Lauf im Läufer; je ein Lauf, nacheinander; Ausgaben in `mutanten/K*.txt`). Rot heißt: Ausgang 1 und jede vorhergesagte Fallzeile in einer FAIL-Zeile. Ergebnis: `ALLE wie vorhergesagt`.
    - K1, unlesbarer Tag → frei: rot, 3 FAIL (die drei Prüfungen nur für TypeScript).
    - K2, nur vierstellige Jahre: rot, 7 (fünfstelliges Jahr).
    - K3, infinity nicht erkannt: rot, 7.
    - K4, `kontoGesperrt` setzt die Rolle fest auf player: rot, 24 (Trainer-, Admin- und Betreuerfälle).
    - K5, `mannschaft ?? verein`: rot, 7 („Mannschaft morgen, Verein gestern“).
    - **K5b, K5 ohne diesen Fall in der Datei: grün** (Lücke, dritter Befund).
    - **K6, K3 ohne die infinity-Fälle: grün** (Lücke, dritter Befund).
    - K7, leere Einbettung mit `team_id` sperrt: rot, 1 („Einbettung leer, Mannschaft gesetzt“; die bekannte Grenze ist im Test festgehalten).
    - Die SQL-Mutanten (m1–m11) und die von backend (64 + 12) habe ich nicht wiederholt. SQL braucht die Datenbank (Brief). Ihre Tabellen im Bericht sind deren Beleg, von mir ungeprüft.
  - **Repo unberührt**, nach Mutanten und Läufen: `git diff --exit-code` → keine Ausgabe, Ausgang 0; `git status --untracked-files=all --short` → leer.

Not checked:
  - Datenbank, `zugang.mjs` und `angriffe.mjs` laufen lassen, SQL-Mutanten, `next build`, Browser (Brief).
  - `scripts/ladezeit/zaehle.mjs`: Kein Lader und keine Seite hat eine neue Abfrage, und die Aktionen sind keine Seiten.
  - Die Zusatzzeit (+0,029 ms je Anfrage, storage lokal) nur nachgerechnet, nicht gemessen.
  - **`next build` ist für diesen Diff in keinem Durchgang gelaufen** (backend und storage: nicht gelaufen). Er steht in den Abnahmekriterien, und CI läuft laut bd-Notiz seit 27.12.2026 nicht. Das liegt beim Lead.
  - Außerhalb der Liste, nur zum Abgleich mit dem Audit-Log: storage meldet als Endstand `supabase db reset`. Ob der Lead vorher gefragt wurde (Profil: „storage asks the lead before a reset“), steht nicht im Bericht. Die 16 `docker exec`-Aufrufe von storage (darunter 0169 ×3, 0168 ×1, Rückweg ×2) vergleicht der Lead mit dem Wortlaut der Freigabe „nur die offenen Messungen“.
  - `angriffe.mjs` nur über `git diff` gelesen (Brief).

Blocked tool calls: none. Im Scratch-Ordner liegen von mir: `kopie/` (Kopie des Worktrees ohne `.git`, `node_modules`, `.next`, `.lokal`, `scripts/sicherheit/`, Env-Dateien und `.claude/`; `node_modules` als Verweis), `stand-4e3e550/` und `stand-4e3e550.tar` (per `git archive`), `mutanten/`, `mutanten.mjs`, `rumpf-md5.mjs`.

**Lead zu Runde 1 (29.12.2026):** Befunde 1, 2, 4, 6 → storage 2; Befund 3 → backend 3; Befund 7 → Docs-Durchgang. Befund 5 (Wächter in 0168) nicht übernommen: 0168 muss nach seinem Notfall-Rückweg wieder laufen können, auch wenn der Rumpf aus 0169 noch da ist, und ob der SQL-Editor Meldungen zeigt, ist ungeprüft; Fahrplan und Spalte `rumpf` tragen es. `next build` lief beim Lead an 77c0e55 mit Ausgang 0 (vor der Browser-Messung).

## Backend report — ath-7xd (Backend 3: Critical-Runde 1, Befund 3)

Did:
- `scripts/test-zugang-frist.mjs`, Abschnitt 1, die Liste PFLICHT: Sie nennt jetzt alle 28 Fälle aus `faelle` (Stichtag) beim Namen statt 22. Neu dabei sind sechs: „kein Datum an keiner Quelle“, „Mannschaft morgen, Verein gestern“, „ohne Mannschaft, kein Datum“, „Verein der Mannschaft morgen, profiles.club_id auf anderem Verein gestern“, „eigenes Datum infinity“, „eigenes Datum -infinity“.
- Die Namen werden nur in `datei.faelle` gesucht, nicht mehr in der vereinigten Liste mit `mitternacht`. Ein Fall am Stichtag kann also nicht von einem gleichnamigen Fall um Mitternacht vertreten werden.
- Neue Prüfung „Stichtag: 28 Faelle (Stand ath-7xd)“, gebaut wie die vorhandene „Mitternacht: 14 Zeitpunkte“. Dazu „PFLICHT nennt 28 verschiedene Namen“, damit die Liste nicht still kürzer wird, wenn ein Name doppelt drinsteht.
- Kommentar über PFLICHT: der Anlass, die Messung von critical und der Satz „Umbenennen oder Streichen heisst: diese Liste bewusst mitaendern.“ Den Dateikopf (Z. 11–13) habe ich angepasst. Weitere Änderungen gibt es nicht: Falldatei, `src/` und `angriffe.mjs` sind unberührt (`git status`: nur `M scripts/test-zugang-frist.mjs`, 18 Zeilen dazu, 7 weg).

Why: Beide Seiten (dieser Test und `angriffe.mjs` 0c A) zählen nur gegen die Datei selbst. Wird ein Fall gestrichen, fehlt er beiden. Jetzt hängt die TypeScript-Seite an einer festen Liste mit Namen und an einer festen Zahl. Weil `angriffe.mjs` dieselbe Datei liest, macht eine gekürzte Datei `check.mjs` rot, bevor die SQL-Seite still Kontrolle verliert. Die SQL-Seite habe ich nicht geändert, das gehört nicht zu backend. Ihr Schutz ist also nur mittelbar: Er hält, solange `test-zugang-frist` in `check.mjs` und CI mitläuft.

Evidence:
- `node scripts/check.mjs zugang` → `GRUEN – tsc und 5 Testskripte (8.7 s)`.
- Streich-Lauf auf einer Kopie: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-7xd/backend/streiche-je-einen-fall.mjs`. Ein Lauf dauert etwa 0,46–0,57 s (gemessen), also lief ich alle 42 einzeln, nacheinander. Das Skript schreibt die Kopie `faelle-kopie.json` nach scratch und ruft `node scripts/test-zugang-frist.mjs --faelle <kopie>` auf. Es prüft den Exitcode **und** dass die erwartete FAIL-Zeile dabei ist: bei `faelle` „Fall am Stichtag vorhanden: <gestrichener Name>“ und die 28er-Zählprüfung, bei `mitternacht` die 14er-Zählprüfung.
  - Unverändert: `Exit 0, 0 FAIL, zugang-frist: 960 Pruefungen bestanden (42 Faelle, davon 14 um Mitternacht)`.
  - Je ein Fall gestrichen: `Gestrichen: 42; rot wie erwartet: 42; anders: 0`. Jeder Lauf hat Exit 1, und an jedem der 28 Stichtag-Läufe ist die Namensprüfung des gestrichenen Falls rot.
  - Die beiden Fälle aus dem Befund: ohne „Mannschaft morgen, Verein gestern“ sind rot „Fall am Stichtag vorhanden: Mannschaft morgen, Verein gestern“ und „Stichtag: 28 Faelle“. Ohne „eigenes Datum infinity“ bzw. „-infinity“ ist es genauso, je mit Namen.
  - Erfasst ist nur das Streichen eines einzelnen Falls. Eine Umbenennung trifft dieselbe Namensprüfung, einen eigenen Lauf habe ich dafür nicht gemacht. Ein neuer Fall ohne Eintrag in PFLICHT trifft die 28er-Zählprüfung (folgt aus dem Code, nicht laufen lassen).
- Nicht gelaufen: die alte Fassung gegen dieselben Streichungen. critical hat sie gemessen (K5b, K6). Eine Kopie des Skripts außerhalb des Repos würde Abschnitt 4 falsch lesen (`root` hängt am Ort des Skripts). Ebenfalls nicht gelaufen: `angriffe.mjs` (braucht den Stack; ich habe es nicht geändert).

Questions raised: none

Blockers: none

Blocked tool calls: none. Nichts verweigert. Ein Zug endete mit einem API-Verbindungsfehler, nicht durch einen Wächter. Danach habe ich den Streich-Lauf und den Bericht vollständig nachgeholt.

Liegt in scratch (nicht von mir gelöscht): `streiche-je-einen-fall.mjs`, `faelle-kopie.json` (zuletzt mit gestrichenem „Neujahr 00:30“ beschrieben). Im Worktree liegt nichts von mir außer der Änderung am Testskript.

## Storage report — ath-7xd (Storage 2: Critical-Runde 1, Befunde 1, 2, 4, 6)

Did:
- **Befund 1** (`docs/grosses-update.md`), drei Stellen:
  - 0168-B: „Ein zweiter Lauf meldet dasselbe und ändert nichts“ gilt jetzt nur noch vor 0169. Neu steht dort, dass ein Lauf nach 0169 still den Rumpf ohne Frist zurückschreibt und dieselbe Meldung ausgibt (lokal über HTTP belegt, storage 1 `probe-0168-nach-0169.txt`). Danach kommen 0168-C, **0169 noch einmal und 0169-C**, Spalte `rumpf` danach 0169.
  - 2.6, Zeile 0168: angehängt: „Nach 0169 heißt „0168 erneut“: 0168, 0168-C, dann 0169 noch einmal und 0169-C“, mit Grund und Abfrage `0168-einstellung`/`rumpf`.
  - Abschnitt „0168“, Rückweg-Absatz: Diese Stelle führt ebenfalls zu einem erneuten 0168, nämlich zum Wiedereinschalten nach dem Rückweg. Sie sagte bisher nur „öffnet ath-wam wieder“. Neu: „nach 0169 auch ath-7xd. Wieder einschalten: 0168 mit 0168-B und 0168-C, und war 0169 eingespielt, danach 0169 noch einmal und 0169-C“.
  - Die übrigen Stellen der Datei habe ich mit `grep -n 0168` durchgesehen. Den Hinweis trugen schon: 2.1 (Zeile 0169), 2.1-Absatz zu 0169, 2.5 (Satz unter der Reihenfolge und Haken 0169), 2.6-Absatz „Ein erneutes 0168 nach 0169 ist kein Rückweg …“, Reihenfolge im Abschnitt „0169“, 0168-C (`rumpf`) und „Regelmäßig“. Nicht zu einem erneuten 0168 nach 0169 führen: der Notfall oben (nur der Rückweg, dann Meldung), 0168-B „lock timeout: noch einmal ausführen“ (der abgebrochene Lauf hat nichts geändert, und der neue Satz gilt für jeden Lauf), 0169-B „erst 0168“ (danach folgt 0169 ohnehin), die Schritt-1-Tabelle (0168 true → Halt, nicht erneut einspielen) sowie Absätze, die nur Geprobtes beschreiben (2., „0168 kam danach dazu“).
- **Befund 2** (0169-C, Schritt mit dem Testkonto):
  - Die falsche Erklärung ist ersetzt. **`/expired` ohne die Zeile heißt: Die Datenbank hat nicht gesperrt**, 0169 wirkt an der Schnittstelle nicht. Dazu steht der Grund: Die App liest zuerst das eigene Profil. Sperrt die Datenbank, scheitert dieses Lesen mit PT403, und genau dann schreibt die App die Zeile. Nur wenn das Lesen gelingt, prüft sie das Datum selbst und leitet ohne Zeile um. Mögliche Ursachen: anderer Rumpf (0168 erneut, Rückweg 0169) oder eine Einstellung, die PostgREST nicht geladen hat.
  - Die Handlung bleibt: Abfrage `0168-einstellung` und 0169-C an mich, **kein** Rückweg, weil der Stand dann der vor 0169 ist und die App weiter selbst sperrt.
  - Bei der erwarteten Zeile steht jetzt: „lokal mit 0169 so: Die Zeile kam beim Browserlauf des Leads am 29.12.2026“ (Bericht, „### Device check“, 12-mal gezählt).
  - Verwaltung: Statt „ungeprüft“ steht jetzt „im Code gelesen: Das Datumsfeld der Verwaltung hat kein `min`, und die Aktion schreibt den Wert ungeprüft; im Browser ungeprüft“.
  - Selbst nachgelesen: `src/components/players/PlayersManager.tsx:781-786` (`type="date"`, kein `min`), `src/app/admin/players/actions.ts:254` und `:326` (Wert aus dem Formular ohne Prüfung in `access_until`), `src/lib/auth.ts:27-40` (Profil lesen, `eigenesProfil` → „gesperrt“ → `/expired`) und `:73` (`kontoGesperrt` erst nach gelungenem Lesen), `src/lib/auth/zugangGesperrt.ts:48, 58` (Protokollzeile nur bei PT403 und 403). `grep access_until|expired|PT403` in `src/middleware.ts` und `src/lib/supabase/middleware.ts`: kein Treffer.
- **Befund 4**: Der Abbruch von 0169 ist lokal gelaufen und zurückgerollt, zweimal (siehe Evidence). Gebaut sind die Probedateien per Skript `pass2/baue-abbruch.mjs`. Es entfernt genau die Zeilen 174 (`begin;`) und 554 (`commit;`) aus 0169 und bricht ab, wenn es nicht genau je eine findet. `diff` gegen 0169 zeigt nur diese beiden Zeilen und den Rahmen.
- **Befund 6**: Die Abfrage `0169-ausloeser` steht jetzt in 0169-A, nach `0169-vorher`, im Wortlaut von critical. Erwartet wird genau eine Zeile, `cycle_freigaben_profile_wechsel` mit ihrer vollen Definition (lokal so). Halt, wenn eine weitere Zeile steht oder diese anders lautet. Ob auf der echten Datenbank weitere stehen, ist als unbekannt benannt.
- Nicht geändert: 0168, 0169, Rückwege, `zugang.mjs`, `angriffe.mjs`; kein Reset, keine Migration. `git status --short`: nur `M docs/grosses-update.md` (+45 −9 Zeilen laut `git diff --stat`).

Why:
- Befund 1: Plan Regel 7 verlangt den Hinweis an jeder Stelle, die zu 0168 führt. Der Rückweg-Absatz im Abschnitt „0168“ ist so eine Stelle, denn wer nach dem Notfall wieder einschaltet, spielt 0168 neu ein.
- Befund 2: Die Handlung war richtig, die Erklärung nicht. Eine falsche Erklärung lässt HG eine wirkungslose Sperre für wirksam halten.
- Befund 6: Die Abfrage steht vor 0169-B, weil das Probe-Update in 0169-B auf der echten Datenbank läuft. Ein fremder Auslöser würde dort mitlaufen, auch wenn alles zurückgerollt wird.

Interface: unverändert. Kein Schema, keine Funktion, kein Recht geändert. `zugang_pruefen()` und `zugang_abgelaufen(text, date, date, date, timestamptz)` wie in storage 1.

Evidence (Dateien in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-7xd/storage/pass2/`):
- **Zustand vorher** (`zustand-vorher.txt`, Abfrage `../sql/zustand.sql` aus storage 1):
  - `zugang_pruefen` Rumpf `529a7ab3…`, `postgres | true | s | {search_path=public} | {postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`.
  - `zugang_abgelaufen` `324f0107…`, `{postgres=X/postgres}`.
  - Einstellung `0 | pgrst.db_pre_request=public.zugang_pruefen`.
  - Migrationen 0167, 0168, 0169 eingetragen.
- **Abbruch ohne Einstellung** (`abbruch-ohne.sql` / `.txt`):
  - `BEGIN`, `ALTER ROLE`; die Einstellung ist in der Transaktion leer (keine Zeile).
  - Dann `SET` (lock_timeout) und `ERROR: 0169 abgebrochen, nichts geaendert: An authenticator steht keine Einstellung pgrst.db_pre_request (0168 fehlt oder ihr Rueckweg lief). …`, `CONTEXT: … inline_code_block line 14 at RAISE`.
  - Die übrigen 9 Anweisungen der Kopie: `current transaction is aborted` (mit `grep -c` gezählt). Dann `ROLLBACK`.
  - Der Wurf kommt in der Vorprüfung, vor jeder DDL.
- **Abbruch mit Einstellung auf eine andere Funktion** (`abbruch-anders.sql` / `.txt`, `alter role authenticator set pgrst.db_pre_request = 'public.andere_pruefung'`):
  - In der Transaktion steht `0 | pgrst.db_pre_request=public.andere_pruefung`.
  - Dann `ERROR: 0169 abgebrochen, nichts geaendert: Die Einstellung an authenticator zeigt nicht auf public.zugang_pruefen (pgrst.db_pre_request=public.andere_pruefung). Meldung an mich.`, `line 18 at RAISE`.
  - 9 Anweisungen abgewiesen (gezählt), `ROLLBACK`.
- **Zustand nachher** (`zustand-nachher.txt`): `diff zustand-vorher.txt zustand-nachher.txt` ohne Ausgabe. Einstellung, Rumpf und Merkmale beider Funktionen, Ausführrecht je Rolle und Eintrag in `schema_migrations` sind wie vorher. Damit ist auch gemessen, was critical als Konvention angab: `alter role … reset/set` läuft in der Transaktion mit und geht mit `rollback` zurück.
- **Auslöser auf `profiles`** (`ausloeser.sql` / `.txt`, Abfrage unverändert): genau eine Zeile, `cycle_freigaben_profile_wechsel | CREATE TRIGGER cycle_freigaben_profile_wechsel AFTER UPDATE OF team_id, club_id, role ON public.profiles FOR EACH STATEMENT EXECUTE FUNCTION cycle_freigaben_aufraeumen()`. Gegen das Repo geprüft: Über alle Migrationen gegrept, steht nur in 0133 ein Auslöser auf `profiles`. Die anderen `create trigger` hängen an `auth.users`, `physio_appointments`, `training_starts`, `staff_teams` und `friendships`.
- **Checks**:
  - `node scripts/check.mjs migrations` → `GRUEN – tsc und 1 Testskripte (5.5 s)`.
  - `node scripts/check.mjs zugang-gesperrt` → `GRUEN – tsc und 1 Testskripte (5.8 s)`. Gelaufen, weil dieses Skript den Fahrplan ebenfalls liest (`grep grosses-update scripts`).
- Fünf Aufrufe `docker exec -i supabase_db_athlenergy psql -X -U postgres -d postgres < <Datei im Scratch> > <Datei im Scratch>`: Zustand vorher, Abbruch ohne, Abbruch anders, Zustand nachher, Auslöser. Nur für die Punkte 3 und 4, keiner abgelehnt.
- Nicht gelaufen: der Abbruch über den SQL-Editor des Dashboards (nicht erreichbar), HTTP-Proben (nichts geändert, was PostgREST sieht), `next build` und Browser (nur der Fahrplan ist geändert).

Questions raised: none.

Blockers: none.

Blocked tool calls: none. Neu im Scratch-Ordner liegen von mir: `pass2/` mit `baue-abbruch.mjs`, `abbruch-ohne.sql`, `abbruch-anders.sql`, `ausloeser.sql` und den fünf `.txt`-Ausgaben. Den Worktree habe ich nur in `docs/grosses-update.md` geändert.

## Documentation report — ath-7xd

Did:
- `ARCHITEKTUR.md`, Zeile ath-wam (Frage „Hat die Datenbank dieses Konto gesperrt …“): Titel „deaktiviert ab 0168, abgelaufen ab 0169“; Satz zur SQL-Gegenseite neu (ab 0169 wirft `zugang_pruefen` nach „Konto deaktiviert“ `PT403` „Zugang abgelaufen“ über die reine Funktion `public.zugang_abgelaufen(…, now())`; Rückweg `0169_rueckweg.sql`; ein erneutes 0168 nimmt die Frist still weg); „steht aus“ und „bis 0169“ entfernt; `zugang.mjs` jetzt sieben Wegwerfkonten plus Verein und Mannschaft und Frist-Teil; Abschnitt 0c von `angriffe.mjs`; „Nicht erfasst“ um Browser-Altbestand und ath-e3y ergänzt statt „abgelaufener Zugang“.
- `ARCHITEKTUR.md`, Zeile ath-7xd: SQL-Gegenseite (`left join teams` über `team_id`, `left join clubs` über `teams.club_id`, nie `profiles.club_id`), `angriffe.mjs` Abschnitt 0c statt „folgt“, die Pflichtliste mit 28 Namen und Zählprüfungen, die benannten offenen Grenzen (RLS liefert Einbettung nicht → App lässt durch; Mitternacht). Die Zeile ath-wam zu `kontoGesperrt` stimmte mit dem Code überein (geprüft, `git grep`: `kontoGesperrt`, `zugangAbgelaufen`, `fristAusProfil`, `KontoStand` existieren in `src/lib/auth/zugangGesperrt.ts`).
- `docs/aenderungen.md`: neue Zeile für ath-7xd (mit offenen Punkten: Browser-Altbestand bleibt sichtbar, ath-e3y, ath-20k, Realtime/Storage, B-61 Passwortwechsel, Mitternacht, RLS-Einbettung); in der Zeile von ath-wam den Satz „abgelaufener Zugang sperrt weiter nur die App“ auf „mit 0168 allein … erst ab 0169 auch die Schnittstelle“ korrigiert.
- `docs/fehlerarchiv.md`: drei Zeilen: Pflichtliste enger als die Fallmenge (Prüfwerkzeug ohne Zähne); falsche Erklärung `/expired` im Fahrplan und überholte Sätze (Halb umgestellt); `tsc`-Kommentar und „Abbruch nicht zurückrollbar“ gelesen statt gemessen (Behauptung statt Rechnung).
- `docs/befunde.md`: B-61 und B-108 nur Statusnotizen (Teil „abgelaufener Zugang“ mit 0169 erledigt; offen bleibt Passwortwechsel, Browser-Altbestand, Realtime/Storage, ath-20k).
- `docs/datenschutz/gesundheitsdaten.md`: Abschnitt „Was ein deaktiviertes Konto noch erreicht“: Überschrift und Einleitung um 0169 ergänzt; der Punkt „Abgelaufener Zugang sperrt weiter nur die App“ ersetzt (ab 0169 Datenbank-Sperre auch für Art.-9-Daten; Grenze RLS-Einbettung; erneutes 0168 nimmt Frist weg). ath-e3y, ath-20k, Realtime/Storage, Browser-Altbestand blieben stehen.
- `docs/grosses-update.md`: nicht geändert. Alle Treffer auf ath-7xd durchgesehen (Zeilen 20, 151, 198, 930, 4208, 4240, 4379, 4385): keiner nennt ath-7xd als offen außer als Folge des Rückwegs („wieder offen“), das stimmt.

Why:
- Diff und Report: backend 1–3 (`zugangAbgelaufen`, `fristAusProfil`, Verdrahtung, Falldatei 28 + 14 Fälle), storage 1–2 (0169, Rückweg, 0c, Fahrplan), Lead-Messung im Browser (vier Fälle), critical Runde 1 Befund 7 (ARCHITEKTUR-Zeilen überholt) und die Befunde 1, 2, 3, 4, die als Fehlerarchiv-Zeilen eingehen.
- Zahlen stammen aus dem Report (28 und 14 Fälle, 22 von 28 Namen, 42 von 42 rot, 1534 Prüfungen, 11 `tsc`-Fälle, „sieben“ Konten nach critical). Nichts über den Inhalt der echten Datenbank als Tatsache; „ab 0169“ überall, wo es zählt.

Checks: `node scripts/check.mjs zugang` → GRUEN (tsc und 5 Testskripte); `node scripts/check.mjs belege` → GRUEN (tsc und 1 Testskript). Nicht gelaufen: ganze Suite, Build, Browser, Datenbank.

Left for the lead:
- Kein Statuswort für diese Aufgabe geschrieben. In `docs/aenderungen.md` steht das Datum 29.12. (Datum des Durchgangs); CI-Stand und Freigabe trägt der Lead nach, falls gewünscht.
- B-61 und B-108 in `docs/befunde.md`: Statusnotizen wie im Brief; die Migration nach Beads bleibt beim Lead.

Task summary (draft for the user):
- Ein Athlet mit abgelaufenem Zugang (eigenes Datum, Mannschaft oder Verein der Mannschaft) liest und schreibt ab 0169 auch an der App vorbei nichts mehr: Die Datenbank antwortet 403 „Zugang abgelaufen“. Betreuer und Admin sperrt ein Datum nie.
- Die App rechnet die Frage mit einer Regel; SQL und App rechnen dieselbe Falldatei (28 Fälle am Stichtag, 14 um Mitternacht).
- Neu in der App: Nickname und Benutzername werden für einen abgelaufenen Athleten nicht mehr gespeichert; eine Frist im Jahr 10000 sperrt nicht mehr.
- Zum Durchklicken (Athlet, Handy): Mannschaftsfrist auf gestern setzen → `/`, `/training`, `/nickname` führen auf „Kein Zugang“ bzw. den Satz „Dein Zugang ist abgelaufen oder gesperrt“; Trainer, Athletiktrainer, Physio, Admin arbeiten weiter (Lead-Messung, Chromium).
- Migration 0169 direkt nach 0168 und 0168-C, nach jedem erneuten 0168 noch einmal; 0168 und 0169 sind auf der echten Datenbank noch nicht eingespielt.
- Offen: vom Browser schon geladene Seiten bleiben sichtbar, bis neue Daten geholt werden; abgelaufene oder gesperrte Konten können Zyklus-Freigabe und VBG-Einwilligung nicht widerrufen (ath-e3y); Passwortwechsel beim Anmeldedienst (ath-20k); Realtime und Storage; erzwungener Passwortwechsel (B-61).

Questions raised:
- storage meldete in „Blocked tool calls“, dass der secret-guard nach einem Edit an `scripts/sicherheit/angriffe.mjs` meldete, die Ausgabe habe eine Verbindungs-URL mit Passwort enthalten (lokal vermutet; ich habe die Datei nicht geöffnet). Ob dort ein Passwort im Repo steht, kann ich nicht beurteilen; der Lead sollte vor dem Commit `node scripts/zaehle-geheimnisse.mjs`-artig oder per Diff-Durchsicht prüfen. Keine Fehlerarchiv-Zeile dafür geschrieben, weil der Report keinen Schaden zeigt.
- `docs/grosses-update.md` Zeile 930 sagt „ath-7xd ist wieder offen“ beim Rückweg; richtig, aber wer nur diesen Satz liest, könnte es als Ist-Zustand lesen. Nicht geändert.
- Befund-Vorschläge aus den Reports (Beads, nur Lead): `accessUntil` in `briefing/load.ts:1001` ist ein toter Wert (h, S); `0168` Vorprüfung-Wächter wurde vom Lead nicht übernommen.

Blocked tool calls: none.

## Critical review — ath-7xd
Reviewing: diff `77c0e55..8b30e22` (Branch review/ath-7xd-crit2, HEAD 8b30e229d09887501125c0ae6b0aba739a814313), depth standard, round 2 (nur die Korrekturen aus Runde 1)
Verdict: concerns, nur Klasse h. Die Pflichtliste schließt die Lücke aus Runde 1: Jeder der 42 Fälle macht gestrichen den Test rot, ebenso jeder der 28 Stichtagsfälle umbenannt. K5b und K6 sind jetzt rot (gemessen). Der Fahrplan nennt an jeder Stelle, die zu einem erneuten 0168 führt, danach 0169 und 0169-C. Die neue Abfrage läuft ohne Platzhalter. Der Abbruch von 0169 ohne Einstellung ist belegt. Offen sind: Die neue Erklärung in 0169-C gilt nur für Seiten, die auf dem Server lesen, nicht für `/change-password`. Dazu ein harmloser Rest an der Falldatei (Mitternachtsfälle nur gezählt) und fünf Sätze ohne „0169-C“.

Findings:
  - `docs/grosses-update.md:4552-4557` (0169-C, Schritt mit dem Testkonto, neu in Runde 2) — Problem: Der Satz „**`/expired` ohne die Zeile heißt: Die Datenbank hat nicht gesperrt** … Die App liest zuerst das eigene Profil“ stimmt nur für Seiten, die das Profil auf dem Server lesen (`requireUser`, `src/lib/auth.ts:27-40`; `src/app/page.tsx:16-27`). `/change-password` ist eine Client-Seite (`"use client"`). Sie liest das eigene Profil im Browser (`src/app/change-password/page.tsx:35-48`). Bei PT403 leitet sie mit `router.replace("/expired")` weiter. Die Zeile `[zugang] Datenbank sperrt Konto (PT403)` schreibt `zugangGesperrt` per `console.warn` (`zugangGesperrt.ts:64`), dort also in die Browser-Konsole, nicht in die Vercel-Protokolle. Ohne Sperre der Datenbank prüft diese Seite die Frist nicht (kein `kontoGesperrt` darin, grep). Sie zeigt dann das Formular und nicht `/expired`. Auf dieser Seite heißt „`/expired` ohne Zeile“ also das **Gegenteil**: Die Datenbank hat gesperrt. · Trigger: HG lässt beim Testkonto `/change-password` offen. Ein über den Import angelegtes Konto landet nach der Anmeldung genau dort (`must_change_password: true`, `src/app/admin/players/import-actions.ts:186`). Dann meldet HG „0169 wirkt nicht“, obwohl 0169 wirkt. · Fix: Im Schritt „eine Seite offen lassen“ eine Seite nennen, die auf dem Server lädt, etwa „eine Seite mit Daten (Training), nicht `/change-password`, `/consent` oder `/nickname`“. Den Satz auf „auf einer solchen Seite heißt …“ eingrenzen. · Owner: storage · Class: h — Grund: Auch bei falscher Deutung schreibt der Fahrplan nur eine Meldung vor und **keinen** Rückweg. Es bleibt eine unnötige Rückfrage. · In diff: yes
  - `docs/grosses-update.md:4359-4362` (0168-C, Schritt 2, zweiter Ausgang; **outside the list**, aus ath-wam, nicht in diesem Diff) — Problem: Hier steckt dieselbe Lücke wie im ersten Befund, aber mit einer schädlichen Handlung. „`/expired` ohne diese Zeile: Die App hat gesperrt … Dann **sofort der Rückweg**.“ Das Testkonto ist dort deaktiviert, und `/change-password` prüft `active` ohne Datenbank nicht. Auf dieser Seite käme `/expired` ohne Vercel-Zeile also nur, wenn 0168 wirkt. HG nähme dann eine wirkende Sperre zurück. · Trigger: wie oben, Testkonto auf `/change-password`, beim Schritt 0168-C. · Fix: derselbe Satz zur Seite wie im ersten Befund, an beiden Stellen. · Owner: storage · Class: h — Grund: Erreichbar nur über diese eine Seite. Der Rückweg stellt den Stand vor 0168 her, mit Meldung an den Lead, und lässt sich mit 0168 wieder einspielen. Es geht weder etwas verloren noch wird etwas über den früheren Stand hinaus geöffnet. Billig, weil der erste Befund dieselbe Datei ändert. · In diff: no
  - `docs/grosses-update.md:312-314, 732, 793-796, 1005-1007, 4432-4433` — Problem: Fünf allgemeine Sätze sagen „danach 0169 noch einmal“ ohne „und 0169-C“. Die Einstiege, die wirklich zu einem erneuten 0168 führen, tragen 0169-C: 0168-B (`:4319-4321`), Rückweg-Absatz 0168 (`:4208-4210`), 2.6 Zeile 0168 (`:929`), „Regelmäßig“ (`:4587-4591`), 2.1 Tabelle (`:198`). · Trigger: Wer nur einen der fünf Sätze liest, spielt 0169 ohne 0169-C ein. Die Selbstprüfung von 0169 läuft trotzdem mit, es fehlen der Blick auf PostgREST und das Testkonto. · Fix: an den fünf Stellen „und 0169-C“ anhängen. · Owner: storage · Class: h — Grund: Jeder Einstieg nennt 0169-C, und die Selbstprüfung von 0169 läuft bei jedem Lauf. Es geht um Einheitlichkeit. · In diff: yes (Diff der Aufgabe, aus storage 1; nicht aus Runde 2)
  - `scripts/test-zugang-frist.mjs:161-171` (Mitternachtsfälle) — Problem: Die 14 Fälle um Mitternacht werden nur gezählt, nicht beim Namen gesucht. Gemessen: Jeder der 14 bleibt **umbenannt grün** (U-mn-0…13, Ausgang 0). Ebenso bleibt grün, wenn der trennende Fall „Neujahr 00:30“ durch eine Kopie von „Silvester 23:59“ unter neuem Namen ersetzt wird (E-mn, Ausgang 0, Anzahl 14). Der Dateikopf sagt das ehrlich („die 14 um Mitternacht nach Zahl“). Der Satz von backend 3 „Eine Umbenennung trifft dieselbe Namensprüfung“ stimmt aber nur für die 28 Fälle am Stichtag, gelaufen ist er nicht. · Trigger: Ein Mitternachtsfall wird umbenannt oder durch einen anderen ersetzt. · Fix: Den Satz im Bericht auf die 28 eingrenzen. Wenn der Lead die Achse schließen will: eine zweite Namensliste für `mitternacht`, gebaut wie PFLICHT. · Owner: backend · Class: h — Grund: Eine Umbenennung behält die Daten und verliert keine Kontrolle. Beim Ersetzen eines einzelnen Falls töten die übrigen 7 trennenden Fälle die Mutante „UTC statt Berlin“ weiter. Gelesen und gezählt, die UTC-Mutante habe ich an E-mn nicht laufen lassen. · In diff: yes
Class closed: ja für die Achse aus Runde 1, „ein gestrichener Fall fehlt beiden Seiten still“: alle 42 Streichungen rot, K5b und K6 rot. Als h offen bleibt Umbenennen oder Ersetzen eines Mitternachtsfalls (vierter Befund).

Evidence:
  1. **`scripts/test-zugang-frist.mjs`** (Diff +18 −7, `git diff --numstat`). PFLICHT nennt 28 Namen. Gesucht wird nur in `datei.faelle`, dazu kommen die Zählprüfung „28 Faelle“ und „PFLICHT nennt 28 verschiedene Namen“. Die 28 Namen habe ich gegen die Datei gelesen: `faelle` 28, `mitternacht` 14 (node). Die Zahl „nur 22 der 28“ im neuen Kommentar habe ich an der alten Liste nachgezählt (12 + 2 + 4 + 1 + 2 + 1 = 22). Grundlauf: `zugang-frist: 960 Pruefungen bestanden (42 Faelle, davon 14 um Mitternacht)`, Ausgang 0.
     - Mutanten: Läufer `…/ath-7xd-crit2/critical/mutanten.mjs`, Ausgaben je Variante in `mutanten/<id>.txt`. Das Testskript des Worktrees blieb unverändert. Abgewandelt wurden nur Bibliothek bzw. Falldatei, als Kopien im Scratch, übergeben über `--lib`/`--faelle`. Die Vorhersage stand vor dem ersten Lauf im Läufer. Je Variante ein Lauf, nacheinander. „Wie vorhergesagt“ heißt bei rot: Ausgang 1 **und** jede vorhergesagte FAIL-Zeile da. Ergebnis: `ALLE wie vorhergesagt`, 89 Läufe.
     - **K5b** (Regel `mannschaftBis ?? vereinBis`, Datei ohne „Mannschaft morgen, Verein gestern“): Ausgang 1. Rot sind genau `FAIL Fall am Stichtag vorhanden: Mannschaft morgen, Verein gestern` und `FAIL Stichtag: 28 Faelle (Stand ath-7xd)`. Das Rot kommt also von der Pflichtliste, nicht von einer Verhaltensprüfung. Gewollt ist genau das: Die Liste erzwingt den Fall, der die Mutante tötet (in Runde 1 K5, rot).
     - **K6** (infinity nicht erkannt, Datei ohne beide infinity-Fälle): Ausgang 1, rot sind `… vorhanden: eigenes Datum infinity`, `… vorhanden: eigenes Datum -infinity` und `Stichtag: 28 Faelle`.
     - Streichen: 28 von 28 Stichtagsfällen rot, je mit der Namensprüfung des Falls und der Zählprüfung. 14 von 14 Mitternachtsfällen rot, je mit `Mitternacht: 14 Zeitpunkte`.
     - Umbenennen (Daten gleich): 28 von 28 Stichtagsfällen rot (Namensprüfung), 0 von 14 Mitternachtsfällen rot (vierter Befund).
     - Ersetzen, Anzahl bleibt: am Stichtag rot (E-st, `… vorhanden: Mannschaft morgen, Verein gestern`), um Mitternacht grün (E-mn).
     - Was die Kontrolle für SQL leistet, ist mittelbar: `angriffe.mjs` liest dieselbe Datei. Wird sie gekürzt, ist `check.mjs` rot. Ich habe `angriffe.mjs` nicht geöffnet (Brief).
  2. **`docs/grosses-update.md`** (Diff +45 −9).
     - Stellen, die zu einem erneuten 0168 führen, mit `grep -n 0168` durchgesehen: 0168-B (`:4315-4321`), Rückweg-Absatz 0168 (`:4206-4210`, „Wieder einschalten …“), 2.6 Zeile 0168 (`:929`), „Regelmäßig“ (`:4587-4591`, beide Ausgänge) und 2.1 Tabelle (`:198`) nennen 0169 **und** 0169-C. Der Notfall oben (`:14-24`) führt nur zum Rückweg mit Meldung, nicht zum erneuten Einspielen. Die übrigen Sätze: dritter Befund.
     - „meldet dasselbe“ in 0168-B ist belegt: In storage 1 `sql/0168-nach-0169.txt` steht dieselbe `NOTICE` wie im Fahrplan, Wort für Wort. „lokal über HTTP belegt“: `probe-0168-nach-0169.txt` endet mit `OK – 1462 Pruefungen (sperre, Frist ohne-sperre)`.
     - Erklärung der fehlenden Protokollzeile (0169-C): Für Seiten, die auf dem Server lesen, richtig. `eigenesProfil` ruft zuerst `zugangGesperrt`, das schreibt die Zeile (`zugangGesperrt.ts:60-66, 90-94`). `kontoGesperrt` greift erst bei `"zeile"` (`auth.ts:39-73`). Die Middleware prüft keine Frist (grep). Für `/change-password` falsch: erster Befund. `/consent` liest beim Laden kein Profil (`consent/page.tsx:20-50`, nur beim Absenden). Neu laden zeigt dort das Formular, also keinen der beschriebenen Ausgänge.
     - Verwaltung: „kein `min`“ stimmt (`PlayersManager.tsx:781-786`). Die Aktion schreibt den Wert ungeprüft (`admin/players/actions.ts:254, 326`).
     - Neue Abfrage `0169-ausloeser`: kein Platzhalter, nur Katalog, ändert nichts. Sie beantwortet, welche Auslöser auf `profiles` beim Probe-Update laufen könnten. Ein Update nur von `access_until` ändert keinen Schlüssel, Fremdschlüssel-Aktionen anderer Tabellen laufen also nicht mit (Konvention). Die Erwartung im Fahrplan steht Wort für Wort so in storage 2 `pass2/ausloeser.txt`. Im Repo legt nur 0133 einen Auslöser auf `profiles` an (grep `create trigger`: 0001 `auth.users`, 0109, 0133 ×2, 0139, 0162). Am Rand: `pg_get_triggerdef` schreibt den Funktionsnamen ohne Schema, solange `public` im Suchpfad liegt. Steht es im SQL-Editor anders, gäbe es nur einen unnötigen Halt. 0162:446 vergleicht schon auf dieselbe Weise. Aus dem Gedächtnis, nicht nachgelesen.
  3. **Abbruch von 0169 ohne Einstellung** (storage 2, Dateien gelesen):
     - Probedatei: `diff 0169 pass2/abbruch-ohne.sql` zeigt nur den Rahmen (äußeres `begin`, `alter role authenticator reset pgrst.db_pre_request`, Anzeige der Einstellung), die entfernten Zeilen 174 `begin;` und 554 `commit;` und am Ende `rollback`. Das Skript `baue-abbruch.mjs` prüft genau je eine solche Zeile.
     - Ausgabe `abbruch-ohne.txt`: In der Transaktion ist die Einstellung leer, dann kommt `SET` und darauf `ERROR: 0169 abgebrochen, nichts geaendert: An authenticator steht keine Einstellung … CONTEXT: … line 14 at RAISE`. Zeile 14 des DO-Blocks ist Dateizeile 195 (182 + 13), also die Vorprüfung. Davor stehen im Block nur `select`. Die erste DDL kommt in Zeile 239. Danach 9-mal `current transaction is aborted`. In der Datei stehen nach der Vorprüfung genau 9 Anweisungen (create, comment, revoke, grant ×2, dazu `do $selbst$`; per grep gezählt). Dann `ROLLBACK`.
     - `abbruch-anders.txt` (Einstellung auf `public.andere_pruefung`): Abbruch in DO-Zeile 18, das ist Dateizeile 199, ebenfalls vor jeder DDL. 9 abgewiesen.
     - „nichts geändert“: `diff pass2/zustand-vorher.txt pass2/zustand-nachher.txt` von mir wiederholt, ohne Ausgabe. Vorher stehen dort Rumpf `529a7ab3…`, die ACLs, die Einstellung und 0167–0169. Genau genommen belegt dieser Vergleich den ganzen Probelauf, das äußere `rollback` eingeschlossen. Dass schon der Abbruch selbst nichts ändert, belegen die Stelle des Wurfs vor der ersten DDL und die 9 abgewiesenen Anweisungen. Beides zusammen trägt die Aussage.
     - Nicht belegt: eine Einstellung nur auf Datenbankebene (`setdatabase` = aktuelle Datenbank). Gelesen fängt die Vorprüfung sie ab (Z. 192, `foreach`).
  4. **Sonst nichts geändert:** `git diff --stat 77c0e55..HEAD` zeigt nur `docs/grosses-update.md` und `scripts/test-zugang-frist.mjs`. 0168, 0169, Rückwege, `zugang.mjs`, `angriffe.mjs` und die Falldatei sind unberührt.
  - Läufe im Worktree bei 8b30e22: `node scripts/check.mjs zugang` → `GRUEN – tsc und 5 Testskripte (74.2 s)`; `node scripts/check.mjs migrations` → `GRUEN – tsc und 1 Testskripte (5.2 s)`; `node scripts/check.mjs test-belege` → `GRUEN – tsc und 1 Testskripte (5.6 s)`.
  - Flüchtigkeit in den neuen Zeilen: deutsche Anführungszeichen überall „…“, keine ASCII-`"` in Fließtext gefunden (gelesen).
  - **Repo unberührt**, nach allen Läufen: `git diff --exit-code` → keine Ausgabe, Ausgang 0; `git status --untracked-files=all --short` → leer.

Not checked:
  - Datenbank, `docker exec`, psql, `zugang.mjs`, `angriffe.mjs` (nicht geöffnet), `next build`, Browser (Brief).
  - Ob `/change-password` beim Testkonto im echten Ablauf wirklich offen bleibt. Das sieht man nur auf dem Bildschirm, ein Schritt für den Device-Durchgang: Testkonto auf `/change-password`, Frist gestern, neu laden; erwartet `/expired`, Zeile nur in der Browser-Konsole.
  - Die UTC-Mutante an der ersetzten Mitternachtsdatei (E-mn), nur gezählt.
  - Der ganze Fahrplan außerhalb der Stellen mit 0168/0169.

Blocked tool calls: none. Hinterlassen: `…/ath-7xd-crit2/critical/mutanten.mjs` und `mutanten/` (Kopien von Bibliothek und Falldatei, je Variante eine `.txt`-Ausgabe). Außerhalb des Scratch-Ordners legt das Testskript bei jedem Lauf einen Übersetzungsordner `zugang-frist-*` im System-Temp an (`mkdtempSync`, Z. 83). Von meinen 89 Mutantenläufen und den `check.mjs`-Läufen liegen dort Ordner, nicht gelöscht.

**Lead zu Runde 2 (29.12.2026):** Befunde 1 bis 3 im Fahrplan vom Lead korrigiert (nur Text): Beide Testkonto-Schritte (0168-C und 0169-C) nennen jetzt `/training` als offene Seite und schließen `/change-password`, `/nickname` und `/consent` aus; fünf Sätze nennen nach „0169 noch einmal“ auch 0169-C. Befund 4 bleibt: Mitternachtsfälle sind gezählt, nicht benannt; der Satz von backend 3 zur Umbenennung gilt nur für die 28 Fälle am Stichtag.

### Findings routed

- ath-dk4 (h): Briefing lädt `accessUntil`, niemand liest es.
- ath-6vs (h): Mitternachtsfälle der Falldatei nur gezählt, nicht benannt.

### CI

GitHub Actions startet keine Läufe (Abrechnung, ath-ruq). Ersatz lokal an e7c0a56, 29.12.2026: `tsc` 0, 143 Testskripte 0 rot, `next build` 0; Datenbank von null 169 von 169 Migrationen, `angriffe.mjs` 1185 OK, `pruefe.mjs` 0, `zugang.mjs` 1462 OK, Schritt-1-Abfrage 37 von 37 true. Danach nur `docs/grosses-update.md` geändert (880d152); dort `check.mjs migrations` und `zugang` grün. `entwicklung` steht unverändert auf 17f29c8, der Merge ergibt also genau diesen Stand. Nicht gelaufen: GitHub-Tests, echtes Handy und iPad.

### Gate B

HG, 29.12.2026, im Dialog: „Freigeben (Recommended)“. Merge 4875223 nach `entwicklung` im Home-Ordner, gepusht, SHA auf GitHub nachgelesen; der gemergte Stand ist gleich dem getesteten Branch (0 Dateien Unterschied).
