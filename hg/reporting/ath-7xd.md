# Report — ath-7xd: Abgelaufener Zugang sperrt auch die Schnittstelle

Plan: `hg/implementation_plan/ath-7xd.md` · Branch `task/ath-7xd-abgelaufen-liest-nichts`, Basis entwicklung 17f29c8.

## Protocol

### Dispatched
- 28.12.2026 critical, Planprüfung 1 (`evidence/ath-7xd/planpruefung-1.md`)
- 28.12.2026 backend 1 (Regel, Falldatei, Test; `auth.ts` unverändert)
- 28.12.2026 backend 2 (Umstellung `auth.ts` und beide Server-Aktionen, Verdrahtungsprüfung)
- 28.12.2026 storage 1 (0169, HTTP-Probe, Abschnitt 0b, Fahrplan)
- 29.12.2026 critical 1 (deep)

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

Grenzen: kein echtes Handy oder iPad; Benutzername über `/change-password` nur als Weiterleitung geprüft. Der erste Lauf brach mit „Testdaten fehlen“ ab: Die sechswöchigen Demopläne endeten in der Vorwoche. Das Skript verschiebt den Plan des Demokontos jetzt um eine Woche und stellt ihn am Ende zurück.
