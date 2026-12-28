# Plan — ath-7xd: Abgelaufener Zugang sperrt auch die Schnittstelle

## Context
- **HG 28.12.2026 (Gate A ath-wam):** „Direkt nach ath-wam (Recommended)“, vor ath-6h2.
- **Befund** (Klasse a, ath-wam Planprüfung 1; alt B-61): Ein Athlet mit abgelaufenem Zugang (`access_until` bei Athlet, Mannschaft oder Verein) ist nur in der App gesperrt (`src/lib/auth.ts`, „Befristeter Zugang“). Seine Anmeldung geht weiter, die Sitzung wird erneuert, und an der App vorbei liest und schreibt er ohne Zeitgrenze alles, was RLS ihm zeigt. Gelesen, noch nicht über HTTP gemessen.
- **Baut auf ath-wam:** `public.zugang_pruefen()` (0168) läuft vor jeder Anfrage; die App erkennt `PT403` (`src/lib/auth/zugangGesperrt.ts`) und führt auf `/expired`, dessen Text „abgelaufen oder gesperrt“ beide Fälle deckt.
- Die Regel in der App, wörtlich: `let blocked = p.access_until != null && p.access_until < today;`, dann nur mit `p.team_id`: `(teamUntil != null && teamUntil < today) || (clubUntil != null && clubUntil < today)`; nur `p.role === "player"`; `today = heuteBerlin()`. 0026: „access_until = letzter gültiger Tag“.
- Lokal gelesen: `teams.club_id` ist `not null`; Athleten dürfen `teams` und `clubs` lesen, die App-Regel greift also auch für die Vereinsfrist.
- **Nicht dabei:** Pflicht-Passwortwechsel an der Schnittstelle (zweiter Teil von B-61, eigenes Konto); eine Anmeldesperre beim Anmeldedienst für abgelaufene Konten; Änderungen an der Verwaltung der Fristen.
- Ledger: Grenze überschritten; Ausnahme Klasse a, von HG bestimmt. Sweep-Bead ath-9b1 ist offen.

## Overall goal
Wessen Zugang abgelaufen ist, liest und schreibt nichts mehr, auch nicht an der App vorbei.

## Regeln
1. `zugang_pruefen()` bekommt eine zweite Bedingung, aus `auth.ts` übersetzt: Rolle `player` und (eigenes Datum, Datum der Mannschaft oder Datum des Vereins der Mannschaft liegt vor heute). „Heute“ ist der Berliner Kalendertag: `(now() at time zone 'Europe/Berlin')::date`. Kein Datum sperrt nicht; am letzten gültigen Tag geht alles; ohne Mannschaft zählt nur das eigene Datum.
2. Andere Rollen sperrt ein Datum nie, auch wenn eines eingetragen ist (wie in der App).
3. Code und Status bleiben `PT403`/403. Für die App ist es dieselbe Sperre.
4. Verlängert der Admin die Frist, wirkt es sofort.
5. Die Regel steht danach an zwei Stellen (TypeScript für den Zwischenstand ohne Migration und für die Seiten, SQL für die Schnittstelle). Ein Test vergleicht beide an denselben Fällen; fehlt der Vergleich, ist die Aufgabe nicht fertig.
6. Rückweg stellt die Fassung aus 0168 wieder her; der Notfall-Rückweg aus 0168 schaltet weiter beides ab.

## Agent tasks
### Storage
1. Migration 0169: `create or replace function public.zugang_pruefen()`, sonst nichts an Rechten oder Einstellung ändern; Selbstprüfung wie 0168, dazu je ein Fall: eigenes Datum, Mannschaft, Verein, letzter gültiger Tag, Betreuer mit abgelaufenem Datum, Athlet ohne Mannschaft. Rückweg.
2. HTTP-Probe (`scripts/sicherheit/zugang.mjs`) und Abschnitt 0b in `angriffe.mjs` um diese Fälle erweitern; vorher Basislinie, die die Lücke belegt. Mutanten: `<=` statt `<`; UTC statt Berlin; Verein vergessen; Rolle vergessen.
3. Tagesgrenze ohne Warten prüfen: die Datumsrechnung mit festen Zeitpunkten um Mitternacht (Sommer- und Winterzeit) gegen `heuteBerlin`.
4. Zusatzzeit je Anfrage gegenüber 0168.
5. Fahrplan: nach 0168, mit Zählabfrage ohne Platzhalter: wie viele Athleten heute durch eigenes Datum, Mannschaft oder Verein abgelaufen sind (diese sperrt die App heute schon).
### Backend
1. Die Regel aus `auth.ts` in eine reine Funktion in `src/lib/auth/` ziehen, ohne Änderung des Verhaltens; vorher ein Test, der das heutige Verhalten festhält.
2. Test, der TypeScript und SQL an denselben Fällen vergleicht: Die Fälle liegen in einer Datei, die beide lesen (Testskript und `angriffe.mjs`).
3. Suchen, wer `access_until` noch auswertet (`lib/briefing/load.ts`): zeigt es dieselbe Antwort?
### Frontend
Nicht nötig.
### Critical
Review depth: deep (Zugriffsschutz, wirkt auf jede Anfrage).
Look at: Übersetzung Wort für Wort; Tagesgrenze; kann ein aktiver Athlet oder ein Betreuer gesperrt werden; Kosten der zwei zusätzlichen Tabellen; Zwischenstände Code ohne 0169 und 0169 ohne Code; was mit nicht gespeicherten Eingaben auf dem Gerät geschieht, wenn die Frist um Mitternacht abläuft.
### Device check
Vom Lead: Athletin mit offenem Training, die Mannschaftsfrist wird auf gestern gesetzt → Speichern und Klick; Frist verlängert → geht wieder. Betreuer derselben Mannschaft arbeitet weiter.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/befunde.md` (B-61), `docs/datenschutz/`, `docs/grosses-update.md`.

## Controls per layer
- **Schnittstelle:** HTTP-Probe je Fall. **Datenbank:** Selbstprüfung, Abschnitt 0b. **App:** Test der reinen Funktion und Vergleich TypeScript/SQL. **Bildschirm:** Browser-Messung.

## Sequencing
Nach ath-wam. Backend (Test des Ist-Verhaltens, Funktion, Falldatei), storage, critical, Messung, docs.

## Acceptance criteria
- [ ] Ein Athlet mit abgelaufenem eigenem Datum, abgelaufener Mannschaft oder abgelaufenem Verein liest und schreibt über die Schnittstelle nichts mehr (HTTP gemessen).
- [ ] Am letzten gültigen Tag und nach dem Verlängern geht alles.
- [ ] Betreuer und Admin sperrt kein Datum.
- [ ] Die App sperrt genau dieselben Athleten wie die Datenbank; ein Test wird rot, wenn eine Seite abweicht.
- [ ] Die Tagesgrenze ist Mitternacht in Berlin, Sommer wie Winter.
- [ ] tsc, alle Testskripte, Proben und next build grün.
