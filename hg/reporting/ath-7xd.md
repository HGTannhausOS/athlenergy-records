# Report — ath-7xd: Abgelaufener Zugang sperrt auch die Schnittstelle

Plan: `hg/implementation_plan/ath-7xd.md` · Branch `task/ath-7xd-abgelaufen-liest-nichts`, Basis entwicklung 17f29c8.

## Protocol

### Dispatched
- 28.12.2026 critical, Planprüfung 1 (`evidence/ath-7xd/planpruefung-1.md`)
- 28.12.2026 backend 1 (Regel, Falldatei, Test; `auth.ts` unverändert)
- 28.12.2026 backend 2 (Umstellung `auth.ts` und beide Server-Aktionen, Verdrahtungsprüfung)

### Cross-agent adjustments
- HG 28.12.2026, Gate A: „Freigeben (Recommended)“; Widerruf für gesperrte Konten als eigene Aufgabe ath-e3y direkt danach.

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
