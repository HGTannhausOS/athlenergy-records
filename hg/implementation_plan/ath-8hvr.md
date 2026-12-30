# Implementation Plan — ath-8hvr (mit ath-zwpc, ath-50zw, ath-x0i9, ath-jplk)

## Task
Fünf kleine Fehler, bei denen die App Falsches sagt oder die Seite verrutscht.

## Context
- **ath-8hvr:** `getEnabledMethods` (`admin/monitoring/actions.ts:10`) verwirft den Fehler von `monitoring_config` und meldet alles „aus“. Leser: `MonitoringNav` (hat schon `loadFailed`), `ErfassenKopf` (blendet Reiter aus), `hub/mannschaft/[teamId]/page.tsx` (GPS-Aufgabe fehlt still). `lib/monitoringConfig` beantwortet dieselbe Frage bereits richtig.
- **ath-zwpc:** `lib/auth/teamZugangServer.betreuteTeamIds` macht aus einem Lesefehler `[]`; `darfTeam`, `darfAthlet`, `darfAthleten`, `teamAbsageFuer` sagen dann „keine Berechtigung“. Rund 25 Aufrufstellen. `staffTeamIds` (`lib/data/teams`) gibt bei Fehler `null`. Auch das Lesen des Athleten (`profiles`) verwirft den Fehler.
- **ath-50zw:** `validierung/page.tsx`, `hrvFlag`: Baseline bereit, aber keine Messung in den 7 Tagen vor dem Ausfall → „unauffällig“ und im Nenner. `wellnessFlag` daneben macht es richtig.
- **ath-x0i9:** `einwilligung/[token]/beleg/route.ts`: Widerruft der Verein, bleibt die erteilte Zeile auf `granted`; der Beleg liest sich wie gültig. Die Regel gibt es: `lib/vbgConsent.juengsterWiderruf` und `nachWiderrufAngefordert`, der Lader `widerrufeLesen` steht nicht exportiert in `consent-actions.ts`.
- **ath-jplk:** Mannschaftsseite bei 393 px seitlich verschiebbar, Ursache unbekannt.

## Overall goal
Die App unterscheidet „nicht lesbar“ von „nein“, und die Seite steht am Handy still.

## Agent tasks
### Backend
1. **zwpc:** Ein Nein bleibt ein Nein: Ein Lesefehler öffnet nie etwas. Der Grund wird unterscheidbar, die Aktionen antworten bei Lesefehler mit `ZUGANG_LESEFEHLER` statt „Keine Berechtigung“. Form so wählen, dass ein vergessener Aufrufer weiter ablehnt (kein Rückgabewert, der als wahr gilt). Jeden Aufrufer durchgehen und im Bericht aufzählen; Seiten für frontend benennen.
2. **8hvr:** `getEnabledMethods` gibt bei Lesefehler `null` zurück, über `lib/monitoringConfig` statt eigener Abfrage; `tracker_name` bleibt tolerant (fehlende Spalte heißt „Tracker“). Ohne Anmeldung wie bisher.
3. **50zw:** Die HRV-Regel der Rückschau nach `lib/` mit Test: keine Messung in den 7 Tagen → `nodata`. Sonst keine Zahl ändern (Schwelle und Baseline bleiben; B-15 ist nicht Teil davon).
4. **x0i9:** Der Beleg nutzt dieselbe Widerrufsregel. Nach Widerruf: deutliche Zeile mit Datum, kein Satz „kann jederzeit widerrufen werden“, kein alter Link. Lesefehler (Einwilligung, Text, Widerruf): kein Beleg, sondern eine kurze Meldung mit Status 503. Ein Beleg nach neuer Erteilung bleibt wie heute. `route.ts` baut ausnahmsweise backend.
### Frontend
1. **8hvr:** Die drei Leser zeigen „nicht lesbar“; keine Reiter still ausblenden, kein „aus“.
2. **zwpc:** Seiten, die `darfTeam` rufen (Einrichtung, Import), unterscheiden den Grund.
3. **50zw:** Seite ruft die neue Regel.
4. **jplk:** das überstehende Element finden und beheben, bei 393, 768 und 1180 px messen (`scrollWidth <= clientWidth`); kein `overflow-hidden` als Pflaster.
### Storage
not needed for this task
### Critical
Review depth: deep für zwpc (Rechte), standard für den Rest.
Look at: Kein Aufrufer lässt bei Lesefehler etwas zu; keiner der rund 25 Aufrufe vergessen; Einwilligung nach Widerruf und neuer Erteilung; Beleg verrät nichts Neues ohne Token.
### Device check
Lanes: web, Port 3122.
  1. Monitoring, Erfassen und Mannschaftsseite als Athletiktrainer (1180×820) und Trainer (393×852) → wie vorher, nichts seitlich verschiebbar.
  2. Validierung → Ausfall ohne HRV-Messung zeigt „–“, der Nenner stimmt.
  3. Beleg einer widerrufenen Einwilligung → Datei nennt den Widerruf.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`.

## Controls per layer
- **Regeln und Aktionen:** Testskripte mit erzwungenem Lesefehler; Gegenprobe je Aufgabe. Für zwpc eine Prüfung über alle Aufrufer im Quelltext, die bei einem neuen, falsch genutzten Aufruf rot wird.
- **Rechte:** `scripts/sicherheit/angriffe.mjs` am Endstand.
- **Anzeige:** Blick des frontend mit erzwungenem Fehler, dann Device.

## Sequencing
backend → frontend → critical → device → docs. Gleichzeitig mit ath-pz7.6, keine gemeinsame Datei außer den Dokumenten.

## Sichtbare Zahl, die sich ändert
Validierung, HRV: Ausfälle ohne Messung in den 7 Tagen davor fallen aus dem Nenner. Der Anteil kann dadurch nur steigen oder gleich bleiben (Zähler gleich, Nenner kleiner oder gleich).

## Acceptance criteria
- [ ] Ein Lesefehler heißt an keiner der Stellen „aus“, „fremd“ oder „unauffällig“ und öffnet nichts.
- [ ] Der Beleg einer widerrufenen Einwilligung nennt den Widerruf.
- [ ] Die Mannschaftsseite lässt sich bei 393 px nicht seitlich verschieben.

## Gate A decisions
HG 30.12.2026 (Dialog): Sprint 3 mit diesen Fehlern; „Ja, bis 01:00“ zu Bau und Übernahme nach geprüftem Plan ohne weitere Rückfrage.
