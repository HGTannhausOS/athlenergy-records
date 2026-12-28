# Plan — ath-7xd: Abgelaufener Zugang sperrt auch die Schnittstelle

## Context
- **Gate A:** HG 28.12.2026, „Freigeben (Recommended)“.
- **HG 28.12.2026 (Gate A ath-wam):** „Direkt nach ath-wam (Recommended)“, vor ath-6h2.
- **Befund** (Klasse a, ath-wam Planprüfung 1; alt B-61): Ein Athlet mit abgelaufenem Zugang (`access_until` bei Athlet, Mannschaft oder Verein) ist nur in der App gesperrt (`src/lib/auth.ts`, „Befristeter Zugang“). Seine Anmeldung geht weiter, die Sitzung wird erneuert, und an der App vorbei liest und schreibt er ohne Zeitgrenze alles, was RLS ihm zeigt. Gelesen, noch nicht über HTTP gemessen.
- **Baut auf ath-wam:** `public.zugang_pruefen()` (0168) läuft vor jeder Anfrage; die App erkennt `PT403` (`src/lib/auth/zugangGesperrt.ts`) und führt auf `/expired`, dessen Text „abgelaufen oder gesperrt“ beide Fälle deckt.
- Die Regel in der App, wörtlich: `let blocked = p.access_until != null && p.access_until < today;`, dann nur mit `p.team_id`: `(teamUntil != null && teamUntil < today) || (clubUntil != null && clubUntil < today)`; nur `p.role === "player"`; `today = heuteBerlin()`. 0026: „access_until = letzter gültiger Tag“.
- Lokal gelesen: `teams.club_id` ist `not null`; Athleten dürfen `teams` und `clubs` lesen, die App-Regel greift also auch für die Vereinsfrist.
- **Nicht dabei:** Pflicht-Passwortwechsel an der Schnittstelle (zweiter Teil von B-61, eigenes Konto); eine Anmeldesperre beim Anmeldedienst für abgelaufene Konten; Änderungen an der Verwaltung der Fristen; Realtime und Storage (von `db_pre_request` nicht erfasst, wie bei 0168).
- **Widerruf:** Ein abgelaufenes oder deaktiviertes Konto kann Zyklus-Freigabe und VBG-Einwilligung schon heute in der App nicht zurücknehmen. Diese Aufgabe ändert daran in der App nichts, schließt aber den Weg an ihr vorbei. Eigene Aufgabe ath-e3y, direkt danach (HG 28.12.2026: „Ja, direkt nach ath-7xd (Recommended)“).
- **Planprüfung 1 (28.12.2026, standard): concerns.** Regel und Berliner Tag sind gleichwertig übersetzt. Übernommen: reine SQL-Funktion mit Zeitpunkt als Parameter, Falldatei mit den Fällen unten, Verdrahtungsprüfung, 0168-Wiederholung im Fahrplan, die zwei Testskripte, Zählabfrage mit Gegenseite, keine Änderung an `team_id` in der Selbstprüfung. Nichts abgelehnt.
- **Grenze um Mitternacht:** App und Datenbank nehmen den Tag zu verschiedenen Zeitpunkten derselben Anfrage. Eine Aktion um 23:59:59 kann nach 0:00 abgelehnt werden: nichts geschrieben, Meldung „nicht gespeichert“.
- Ledger: Grenze überschritten; Ausnahme Klasse a, von HG bestimmt. Sweep-Bead ath-9b1 ist offen.

## Overall goal
Wessen Zugang abgelaufen ist, liest und schreibt nichts mehr, auch nicht an der App vorbei.

## Regeln
1. `zugang_pruefen()` bekommt eine zweite Bedingung, aus `auth.ts` übersetzt: Rolle `player` und (eigenes Datum, Datum der Mannschaft oder Datum des Vereins der Mannschaft liegt vor heute). „Heute“ ist der Berliner Kalendertag: `(now() at time zone 'Europe/Berlin')::date`. Kein Datum sperrt nicht; am letzten gültigen Tag geht alles; ohne Mannschaft zählt nur das eigene Datum.
2. Andere Rollen sperrt ein Datum nie, auch wenn eines eingetragen ist (wie in der App).
3. Code und Status bleiben `PT403`/403. Für die App ist es dieselbe Sperre.
4. Verlängert der Admin die Frist, wirkt es sofort.
5. Die Regel steht danach an zwei Stellen (TypeScript für den Zwischenstand ohne Migration und für die Seiten, SQL für die Schnittstelle). Beide rechnen in einer reinen Funktion mit demselben Zuschnitt, und beide werden an derselben Falldatei gemessen; fehlt der Vergleich, ist die Aufgabe nicht fertig.
6. Rückweg stellt die Fassung aus 0168 wieder her und rührt die Einstellung nicht an; der Notfall-Rückweg aus 0168 schaltet weiter beides ab.
7. Wer 0168 noch einmal einspielt, muss danach 0169 noch einmal einspielen; sonst ist die Fristregel still weg. Der Fahrplan sagt das an jeder Stelle, und die Abfrage `0168-einstellung` zeigt es.
8. Der Verein ist der Verein der Mannschaft (`teams.club_id`), nie `profiles.club_id`.

## Agent tasks
### Backend
1. **Erster Commit:** reine Funktion in `src/lib/auth/` (Rolle, die drei Daten, der heutige Tag als Parameter; ruft `heuteBerlin` nicht selbst), Falldatei und Testskript; `auth.ts` unverändert. Die Fälle beschreiben das heutige Verhalten mit Zitat der Zeilen.
2. **Zweiter Commit:** `auth.ts` ruft die Funktion mit dem Ergebnis von `heuteBerlin()`, über die eine Stelle für „Konto gesperrt“ aus ath-wam. Verdrahtungsprüfung: `auth.ts` ruft sie, und keine andere Stelle in `src` vergleicht `access_until` mit einem Tag; eine eingepflanzte zweite Regel macht den Test rot.
3. Falldatei, je Fall mit Erwartung:
   - je Quelle (Athlet, Mannschaft, Verein) gestern, heute, morgen, kein Datum;
   - Trainer mit `team_id` in abgelaufener Mannschaft und in abgelaufenem Verein → frei; jede Rolle außer Athlet mit eigenem Datum gestern → frei;
   - eigenes Datum morgen, Mannschaft gestern → gesperrt;
   - ohne Mannschaft, eigenes Datum gestern → gesperrt; ohne Mannschaft, Verein nur über `profiles.club_id` abgelaufen → frei;
   - Zeitpunkte um Mitternacht aus `scripts/test-heute-berlin.mjs` (eine Liste, nicht zwei), Sommer, Winter, Umstellungstage;
   - ein Datum mit fünfstelligem Jahr: festlegen und benennen.
4. `scripts/test-zugang-gesperrt.mjs`: liest den Code aus der jüngsten Migration, die `zugang_pruefen` definiert, und erlaubt genau 0168 und 0169.
5. `accessUntil` in `lib/briefing/load.ts` liest kein Bauteil: als Befund melden, nicht ändern.
### Storage
1. Migration 0169: reine Funktion (Rolle, drei Daten, Zeitpunkt; gibt immer ja oder nein zurück; Berliner Tag aus dem Zeitpunkt). `zugang_pruefen()` liest die Daten mit **einer** Abfrage (`profiles`, `left join teams`, `left join clubs` über `teams.club_id`) und ruft sie mit `now()`. Beide Bedingungen, `active = false` und Frist, stehen nebeneinander. Rechte ausdrücklich wie in 0168, vorher = nachher geprüft; die neue Funktion mit eigenem Grant oder ohne jeden Zugriff von außen.
2. 0169 bricht ab, wenn die Einstellung aus 0168 fehlt oder auf eine andere Funktion zeigt. Rückweg prüft sich selbst: Rumpf gleich 0168.
3. Selbstprüfung über die reine Funktion mit Werten; höchstens ein Fall ändert `access_until` an einer Zeile, nie `team_id`, `club_id` oder `role` (löst das Aufräumen der Zyklus-Freigaben aus).
4. `angriffe.mjs` rechnet die SQL-Funktion gegen die Falldatei. Statische Prüfung: Der Rumpf von `zugang_pruefen` ruft die Funktion mit `now()`, ohne `current_date`.
5. HTTP-Probe: Wegwerf-Verein und Wegwerf-Mannschaft, darin Athlet und Trainer; vorher Basislinie, die die Lücke belegt; am Ende gelöscht, auch bei Abbruch.
6. Mutanten, je mit vorhergesagtem rotem Fall: `<=`, UTC statt Berlin, erstes statt frühestes Datum (`coalesce`), fehlende Klammer um die Rolle, `join` statt `left join`, `profiles.club_id`, Rolle weg, Verein weg.
7. Zusatzzeit je Anfrage gegenüber 0168; Begründung in `scripts/test-migrations.mjs` nachziehen (liest jetzt auch `teams` und `clubs`).
8. Fahrplan: nach 0168; Regel 7 an jeder Stelle, die 0168 wiederholt; `0168-einstellung` prüft den Rumpf mit. Zählabfrage ohne Platzhalter: gesperrte Athleten je Quelle und zusammen ohne Doppelzählung, Athleten am letzten gültigen Tag, andere Rollen mit vergangenem Datum, Athleten ohne Mannschaft mit abgelaufenem Verein.
### Frontend
Nicht nötig.
### Critical
Review depth: deep (Zugriffsschutz, wirkt auf jede Anfrage).
Look at: Übersetzung Wort für Wort; Tagesgrenze; ob jeder Mutant am vorhergesagten Fall rot wird; Wiederholung von 0168; kann ein aktiver Athlet oder ein Betreuer gesperrt werden; Kosten der zwei zusätzlichen Tabellen; Zwischenstände Code ohne 0169 und 0169 ohne Code; was mit nicht gespeicherten Eingaben auf dem Gerät geschieht, wenn die Frist um Mitternacht abläuft.
### Device check
Vom Lead: Athletin mit offenem Training, die Mannschaftsfrist wird auf gestern gesetzt → Speichern und Klick; Frist verlängert → geht wieder. Betreuer derselben Mannschaft arbeitet weiter.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/befunde.md` (B-61), `docs/datenschutz/`, `docs/grosses-update.md`.

## Controls per layer
- **Schnittstelle:** HTTP-Probe je Fall. **Datenbank:** Selbstprüfung, Abschnitt 0b. **App:** Test der reinen Funktion und Vergleich TypeScript/SQL. **Bildschirm:** Browser-Messung.

## Sequencing
Nach ath-wam. Backend 1 (Funktion, Falldatei, Test), Commit, Backend 2 (Umstellung `auth.ts`), storage, critical, Messung, docs. Code und Migration sind in der Reihenfolge frei, sobald ath-wam samt 0168 live ist.

## Acceptance criteria
- [ ] Ein Athlet mit abgelaufenem eigenem Datum, abgelaufener Mannschaft oder abgelaufenem Verein liest und schreibt über die Schnittstelle nichts mehr (HTTP gemessen).
- [ ] Am letzten gültigen Tag und nach dem Verlängern geht alles.
- [ ] Betreuer und Admin sperrt kein Datum.
- [ ] Die App sperrt genau dieselben Athleten wie die Datenbank; ein Test wird rot, wenn eine Seite abweicht.
- [ ] Die Tagesgrenze ist Mitternacht in Berlin, Sommer wie Winter, auf beiden Seiten an denselben Zeitpunkten gemessen.
- [ ] Ein erneutes 0168 ohne 0169 zeigt die Abfrage im Fahrplan an.
- [ ] tsc, alle Testskripte, Proben und next build grün.
