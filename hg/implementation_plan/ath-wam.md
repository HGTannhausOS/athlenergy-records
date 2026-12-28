# Plan — ath-wam: Deaktiviertes Konto liest nichts mehr

## Context
- **HG 28.12.2026:** „Direkt nach ath-j84 (Recommended)“, eigener Plan, vor ath-6h2.
- **Befund** (Klasse a, ath-j84 Planprüfung 1, F13): Ein deaktiviertes Konto ist in der App sofort gesperrt (`src/lib/auth.ts` `requireUserMitMannschaft`, `p.active === false`), kommt mit seinem noch gültigen Zugangstoken aber über die Schnittstelle (PostgREST) weiter an alles, was RLS ihm zeigt, bis das Token abläuft (lokal `jwt_expiry = 3600`; der echte Wert ist ungeprüft). Seit ath-j84 ist „Deaktivieren“ der Weg für ausgeschiedene Betreuer.
- **Gelesen im lokalen Katalog** (166 Migrationen): 226 Regeln auf 83 Tabellen, 134 davon fragen `auth.uid()` direkt; keine der 20 öffentlichen Funktionen mit `auth.uid()` fragt `active`; keine einschränkende (`restrictive`) Regel. Eine Prüfung in den Hilfsfunktionen allein ließe also Regeln aus.
- **Mechanismus:** PostgREST ruft vor jeder Anfrage eine Funktion auf (`pgrst.db_pre_request`, gesetzt an der Rolle `authenticator`; Supabase-Doku „Securing your API“, nur über die Websuche gelesen, nicht im Volltext: Data API ja, Realtime und Storage nein; beide nutzt die App nicht). Lokal darf `postgres` die Einstellung setzen (gemessen, zurückgerollt). Ob das im echten Projekt geht, ist ungeprüft.
- **Verworfen:** Sitzungen beenden allein (das Zugangstoken bleibt gültig, es wird lokal geprüft); kürzere Laufzeit (nur ein kleineres Fenster); `active` in 226 Regeln (viele Stellen, jede neue Regel kann es vergessen).
- `src/lib/staff/aktivSchalten.ts`: erst Anmeldesperre, dann `profiles.active`. Bleibt so.
- **Nicht dabei:** abgelaufener Zugang (`access_until` bei Athlet, Mannschaft, Verein). Dieselbe Lücke, aber nur für Athleten und deren eigene Sicht; die Datumsregel müsste in SQL nachgebaut werden. Vorschlag: eigener Befund, Klasse h. Auch nicht dabei: Endpunkte des Anmeldedienstes selbst (eigenes Konto, keine Athletendaten).
- Ledger: Grenze überschritten; Ausnahme Klasse a, von HG bestimmt. Sweep-Bead ath-9b1 ist offen.

## Overall goal
Wer deaktiviert ist, liest und schreibt ab diesem Moment nichts mehr, auch nicht an der App vorbei.

## Regeln
1. Vor jeder Anfrage über die Schnittstelle prüft die Datenbank das Konto im Token. Ist `profiles.active` = false, wird die Anfrage abgelehnt (HTTP 403, eigener Code), bevor eine Tabelle oder Funktion erreicht wird.
2. Nur `active = false` sperrt, wörtlich wie in `auth.ts` („Ein fehlender Wert sperrt nicht“). Kein Profil, keine Anmeldung (`anon`) und der Dienstschlüssel (`service_role`) laufen weiter wie heute.
3. Die Prüfung ist **eine** Funktion. Sie darf keine andere Anfrage stören: ein Nachschlagen über den Primärschlüssel, keine Schreibzugriffe, feste `search_path`, Ausführrecht für genau die Rollen, die PostgREST annimmt.
4. Die App erkennt genau diesen Code und führt auf `/expired` („Dein Zugang ist abgelaufen oder gesperrt“). Jeder andere Lesefehler verhält sich wie bisher. Abmelden geht weiter.
5. Aktivieren wirkt sofort, ohne neue Einstellung.
6. Ist die Funktion kaputt oder fehlt ein Recht, stünde die ganze App. Deshalb: Migration prüft sich selbst vor dem Einschalten, und der Rückweg ist eine einzelne Anweisung, die im Fahrplan ganz oben steht.

## Agent tasks
### Storage
1. Migration 0168: Funktion, Rechte, `alter role authenticator set pgrst.db_pre_request`, `notify pgrst, 'reload config'`. Erst Funktion und Selbstprüfung je Rolle (`anon`, `authenticated` aktiv/inaktiv/ohne Profil, `service_role`), dann einschalten. Vorhandene andere Einstellung an derselben Stelle → Abbruch. Rückweg.
2. **Probe über den echten Weg:** Die Proben in `angriffe.mjs` laufen in SQL und sehen die Einstellung nicht. Neue Probe über HTTP gegen das lokale PostgREST mit Wegwerfkonten je Rolle (Token vor dem Deaktivieren geholt): lesen, schreiben, Funktion aufrufen; danach wieder aktivieren. Dazu: alle anderen Rollen und `anon` wie vorher. Sie läuft in der Datenbank-Hälfte mit.
3. Messen: Zusatzzeit je Anfrage (vorher/nachher, gleiche Abfrage, viele Läufe); Antwort bei Ablehnung (Status, Code, Text); ob ein Neustart des Stacks und `supabase db reset` die Einstellung behalten bzw. neu setzen.
4. Fahrplan: 0168 **nach** dem Code; Zählabfrage (wie viele Konten sind deaktiviert), Abfrage, ob die Einstellung steht, Rückweg als eine Zeile.
### Backend
1. `src/lib/auth.ts` und `src/app/page.tsx`: Code aus Regel 1 → `/expired`. Alle weiteren Stellen mechanisch suchen, die das eigene Profil lesen und bei Fehler zum Login führen (`change-password`, `consent`, `nickname`, Server-Aktionen, `signout`), und je Stelle sagen, was ein gesperrtes Konto sieht. Keine Schleife zwischen `/login`, `/` und `/expired`.
2. Die Erkennung ist eine Funktion mit Testskript und Zeile in `ARCHITEKTUR.md`.
### Frontend
Nicht nötig, außer die Suche findet eine Client-Seite (`consent`, `change-password`), die den Fehler falsch zeigt.
### Critical
Review depth: deep (Zugriffsschutz, wirkt auf jede Anfrage).
Look at:
- Kann die Prüfung umgangen werden (anderes Schema, Funktionsaufruf, GraphQL, fehlender oder fremder Claim)?
- Kann sie ein aktives Konto, `anon` (Anmeldeseite) oder den Dienstschlüssel sperren?
- Was passiert, während die Einstellung neu geladen wird, und wenn die Funktion fehlt?
- App ohne 0168 und 0168 ohne App: beide Zwischenstände.
- Kann die HTTP-Probe rot werden?
### Device check
Vom Lead im Browser: Physio mit offener Akte wird deaktiviert → nächster Klick führt auf `/expired`, Abmelden geht; wieder aktiviert → Anmeldung geht. Athletin ebenso im offenen Training. Alle fünf Rollen: Anmelden, Startseite, eine Datenseite wie vorher.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/datenschutz/`, `docs/grosses-update.md`.

## Controls per layer
- **Schnittstelle:** HTTP-Probe je Rolle. **Datenbank:** Selbstprüfung der Migration, Katalogprobe, dass die Einstellung steht. **App:** Testskript der Erkennung. **Bildschirm:** Browser-Messung.

## Sequencing
Nach ath-j84 (0167). Storage, backend, critical, Messung, docs. Vorher ath-6h2 nicht beginnen (gleiche Dateien).

## Acceptance criteria
- [ ] Ein Token, das vor dem Deaktivieren geholt wurde, liest, schreibt und ruft danach nichts mehr auf (HTTP gemessen, je Rolle).
- [ ] Nach dem Aktivieren geht dasselbe Token wieder, solange es gilt.
- [ ] Anmeldeseite, aktive Konten aller Rollen und der Dienstschlüssel verhalten sich wie vorher.
- [ ] Ein deaktiviertes Konto sieht in der App „Kein Zugang“ und kann sich abmelden.
- [ ] Die Zusatzzeit je Anfrage ist gemessen und steht im Bericht.
- [ ] Der Rückweg ist geprobt und eine Zeile lang.
- [ ] tsc, alle Testskripte, Proben und next build grün.
