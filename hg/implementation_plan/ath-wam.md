# Plan — ath-wam: Deaktiviertes Konto liest nichts mehr

## Context
- **HG 28.12.2026:** „Direkt nach ath-j84 (Recommended)“, eigener Plan, vor ath-6h2.
- **HG 28.12.2026 (Gate A):** „Freigeben (Recommended)“; abgelaufener Zugang (ath-7xd): „Direkt nach ath-wam (Recommended)“, vor ath-6h2.
- **Befund** (Klasse a, ath-j84 Planprüfung 1, F13): Ein deaktiviertes Konto ist in der App sofort gesperrt (`src/lib/auth.ts` `requireUserMitMannschaft`, `p.active === false`), kommt mit seinem noch gültigen Zugangstoken aber über die Schnittstelle (PostgREST) weiter an alles, was RLS ihm zeigt, bis das Token abläuft (lokal `jwt_expiry = 3600`; der echte Wert ist ungeprüft). Seit ath-j84 ist „Deaktivieren“ der Weg für ausgeschiedene Betreuer.
- **Gelesen im lokalen Katalog** (166 Migrationen): 226 Regeln auf 83 Tabellen, 134 davon fragen `auth.uid()` direkt; keine der 20 öffentlichen Funktionen mit `auth.uid()` fragt `active`; keine einschränkende (`restrictive`) Regel. Eine Prüfung in den Hilfsfunktionen allein ließe also Regeln aus.
- **Mechanismus:** PostgREST ruft vor jeder Anfrage eine Funktion auf (`pgrst.db_pre_request` an der Rolle `authenticator`). Gelesen am 28.12.2026 über den Lese-Agenten (Wortlaut-Auszüge, nicht selbst im Volltext): Supabase „Securing your API“ zeigt genau diesen Weg samt `notify pgrst, 'reload config'` und nennt die Grenze (nur Data API, nicht Realtime oder Storage; die App nutzt beide nicht). PostgREST 14: Die Funktion läuft nach dem Setzen der Token-Angaben und vor der Hauptabfrage; GET und HEAD laufen nur lesend; `raise sqlstate 'PT403'` ergibt HTTP 403; fehlendes Ausführrecht ergibt 401 ohne und 403 mit Anmeldung; Einstellungen an der Rolle sind dort „no longer recommended as it requires SUPERUSER“. **Nicht belegt:** als welche Rolle die Funktion läuft, ob sie bei `rpc` und am Wurzelpfad läuft, ob `postgres` die Einstellung im echten Projekt setzen darf. Lokal darf `postgres` es (gemessen, zurückgerollt). Alles Übrige misst storage über HTTP.
- **Verworfen:** Sitzungen beenden allein (das Zugangstoken bleibt gültig, es wird lokal geprüft); kürzere Laufzeit (nur ein kleineres Fenster); `active` in 226 Regeln (viele Stellen, jede neue Regel kann es vergessen).
- `src/lib/staff/aktivSchalten.ts`: erst Anmeldesperre, dann `profiles.active`. Bleibt so.
- **Planprüfung 1 (28.12.2026, concerns)**, voller Text `../reporting/evidence/ath-wam/planpruefung-1.md`. Alles eingearbeitet: Rechte von `anon`, Bedingung wörtlich, `setNickname`, Kontrolle auf der echten Datenbank, Rückweg mit `notify`, zweiter Lauf, leere Datenbank, Schleife bei anderen Lesefehlern, Zähne der HTTP-Probe, gemeinsamer Stack.
- **Nicht dabei:** abgelaufener Zugang (`access_until`). Er sperrt nie die Anmeldung; an der App vorbei liest ein abgelaufener Athlet **ohne Zeitgrenze** weiter (B-61). Die Datumsregel (Berliner Tag, Athlet/Mannschaft/Verein) müsste in SQL nachgebaut werden: eigener Befund, Klasse a. Die Funktion heißt deshalb neutral, damit eine zweite Bedingung dazukommen kann. Auch nicht dabei: Endpunkte des Anmeldedienstes selbst (eigenes Konto).
- Ledger: Grenze überschritten; Ausnahme Klasse a, von HG bestimmt. Sweep-Bead ath-9b1 ist offen.

## Overall goal
Wer deaktiviert ist, liest und schreibt ab diesem Moment nichts mehr, auch nicht an der App vorbei.

## Regeln
1. Vor jeder Anfrage über die Schnittstelle prüft die Datenbank das Konto im Token. Ist es deaktiviert, wird die Anfrage mit HTTP 403 und Code `PT403` abgelehnt, bevor eine Tabelle oder Funktion erreicht wird. Kein anderer Code im Projekt wirft `PT403`.
2. Bedingung, übersetzt aus `src/lib/auth.ts` (`if (p.active === false) redirect("/expired")`, „Ein fehlender Wert sperrt nicht“): `exists (select 1 from public.profiles where id = auth.uid() and active = false)`. Keine Zeile sperrt nicht. `service_role` läuft weiter wie heute. `anon` bekommt wie heute keine Daten.
3. Eine Funktion `public.zugang_pruefen()`: `security definer`, `set search_path = public` (geändert 28.12.2026, Lead: `test-migrations` Abschnitt 3 verlangt das für jede definer-Funktion; alle Namen im Rumpf sind ausgeschrieben), nur lesend. Ausführrecht für `authenticated` und `service_role`, **keines** für `anon` und PUBLIC (0155).
4. Die App erkennt Code **und** Status und führt auf `/expired`. In `auth.ts` und `app/page.tsx` führt jeder andere Lesefehler auf die Fehlerseite statt in die Schleife `/login` ↔ `/`; nur „keine Zeile ohne Fehler“ führt zu `/login`.
5. Server-Aktionen mit Dienstschlüssel prüfen das Konto vorher mit dem Zugang des Nutzers. Offen ist heute `src/app/nickname/actions.ts` (`setNickname`, B-108).
6. Aktivieren wirkt sofort, ohne neue Einstellung.
7. Rückweg, eine Zeile, ganz oben im Fahrplan: `alter role authenticator reset pgrst.db_pre_request; notify pgrst, 'reload config';`. Die Funktion bleibt dabei stehen.

## Agent tasks
### Storage
1. Migration 0168 in einer Transaktion: Funktion, Rechte, Selbstprüfung, Einstellung, `notify`. Abbruch nur, wenn schon ein **anderer** Wert von `pgrst.db_pre_request` steht. Die Selbstprüfung ruft die Funktion, die im Wert der Einstellung steht, je Rolle: aktiv, ohne Profil, `service_role` durch; deaktiviert gesperrt (vorhandene Zeile in einem Unterblock umgestellt und zurückgenommen). Ohne jedes Profil meldet sie das und läuft weiter.
2. **HTTP-Probe** gegen das lokale PostgREST, Wegwerfkonten je Rolle, Token vor dem Deaktivieren geholt. Vorher liest jedes Token mindestens eine Zeile; danach genau 403 und `PT403` bei GET, HEAD, POST, PATCH, `rpc` (POST und GET), Wurzelpfad, `/graphql/v1`. Andere Rollen, `service_role` und `anon` gegen eine Basislinie von vor 0168. Wieder aktiviert: dasselbe Token liest. Rückweg über HTTP geprobt. Mutanten: Einstellung weg; Funktion wirft nie; wirft für alle; Recht für `service_role` fehlt. Danach steht die heile Fassung, geprüft. Kein Token wird ausgegeben.
3. Messen: Zusatzzeit je Anfrage; genaue Antwort bei Ablehnung (Vorlage für das Testskript); was `auth.getUser()` für ein gesperrtes Konto mit gültigem Token liefert; ob Reset und Neustart die Einstellung behalten. Reset und Neustart nur nach Rückfrage beim Lead.
4. Fahrplan: nach 0155 und erst, wenn der neue Code nachweislich live ist. Vorher: Einstellung der Rolle, Recht von `postgres`, Postgres-Version, Zahl deaktivierter Konten, Realtime-Tabellen und Storage-Dateien (alle ohne Platzhalter). Direkt danach zwei Schritte von HG: Seite mit aktivem Konto laden; Testkonto mit offener Sitzung deaktivieren und die Protokollzeile aus Backend 2 suchen. Wirkt es nicht: sofort Rückweg. Die Abfrage „Einstellung steht“ gehört zu jedem großen Update.
### Backend
1. Regeln 4 und 5. Die Liste der Stellen im Prüfbericht (consent, consent/physio, change-password, monitoring, beginnRoute) abarbeiten: je Stelle steht im Bericht, was ein gesperrtes Konto sieht.
2. Die Erkennung ist eine Funktion mit Testskript und Zeile in `ARCHITEKTUR.md`. Das Testskript liest den Code aus 0168 und benutzt die gemessene Antwort. Sie schreibt eine Protokollzeile ohne Kennung: Nur so ist die Sperre der Datenbank von der der App zu unterscheiden.
### Frontend
`consent`, `consent/physio`, `change-password`: Ein gesperrtes Konto sieht „Dein Zugang ist abgelaufen oder gesperrt“ statt „Bitte erneut versuchen“. Nur Text, keine Gestaltung.
### Critical
Review depth: deep (Zugriffsschutz, wirkt auf jede Anfrage).
Look at:
- Kann die Prüfung umgangen werden (anderes Schema, Funktionsaufruf, GraphQL, fehlender oder fremder Claim)?
- Kann sie ein aktives Konto, `anon` (Anmeldeseite) oder den Dienstschlüssel sperren?
- Was passiert, während die Einstellung neu geladen wird, und wenn die Funktion fehlt?
- App ohne 0168 und 0168 ohne App: beide Zwischenstände.
- Kann die HTTP-Probe rot werden?
### Device check
Vom Lead im Browser; belegt „keine Schleife, Abmelden geht“, nicht die Sperre selbst (die belegt die HTTP-Probe). Physio mit offener Akte und Athletin im offenen Training werden deaktiviert: nächster Klick **und** eine Speicher-Aktion; `/consent` und `/nickname` direkt; Abmelden; wieder aktiviert → Anmeldung geht. Alle fünf Rollen: Anmelden, Startseite, eine Datenseite wie vorher.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/datenschutz/`, `docs/grosses-update.md`.

## Controls per layer
- **Schnittstelle:** HTTP-Probe je Rolle. **Datenbank:** Selbstprüfung der Migration, Katalogprobe, dass die Einstellung steht. **App:** Testskript der Erkennung; Server-Aktionen mit Dienstschlüssel: Quelltextsuche und Probe an `setNickname`. **Echte Datenbank:** HGs Prüfung mit Testkonto und Protokollzeile. **Bildschirm:** Browser-Messung.

## Sequencing
Nach ath-j84 (0167). Storage, backend, frontend, critical, Messung, docs. ath-6h2 erst danach beginnen (gleiche Dateien).

## Acceptance criteria
- [x] Ein Token, das vor dem Deaktivieren geholt wurde, liest, schreibt und ruft danach nichts mehr auf (HTTP gemessen, je Rolle).
- [x] Nach dem Aktivieren geht dasselbe Token wieder, solange es gilt.
- [x] Anmeldeseite, aktive Konten aller Rollen und der Dienstschlüssel verhalten sich wie vorher.
- [x] Ein deaktiviertes Konto sieht in der App „Kein Zugang“ und kann sich abmelden.
- [x] Die Zusatzzeit je Anfrage ist gemessen und steht im Bericht.
- [x] Der Rückweg ist über HTTP geprobt und eine Zeile lang.
- [x] `setNickname` schreibt für ein deaktiviertes Konto nichts.
- [x] Ein Lesefehler führt zur Fehlerseite, nicht in eine Schleife.
- [x] tsc, alle Testskripte, Proben und next build grün.
