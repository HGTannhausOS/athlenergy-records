# Implementation Plan — ath-pz7.1

## Task
CI für den Web-Stack: GitHub Actions prüft jeden Push auf `task/**` und `entwicklung` in drei Stufen (Typen und Testskripte, `next build`, frische Supabase mit allen Migrationen und den Angriffsproben).

## Context
- Bead `ath-pz7.1`; blockiert `ath-pz7.2` (Migrationen automatisch einspielen). Alte Zeile B-30 in `docs/befunde.md`: gleicher Wunsch, ausdrücklich ohne echte Daten und ohne Zugang zur echten Datenbank.
- `team/profile.md` § Operational facts „CI: none yet" und § Team map: beides ändert sich mit dieser Aufgabe. `.github/**` gehört bisher keiner Rolle.
- `docs/fehlerarchiv.md`, Familie „Prüfwerkzeug ohne Zähne": Die CI ist ein Prüfwerkzeug, also muss jede Stufe nachweislich rot werden können.
- Skills `pruefen` (was „grün" heißt), `lokal`, `migration` §3; `scripts/check.mjs` (tsc und alle `test-*.mjs`, nacheinander).
- Vorbild physync `.github/workflows/test.yml`: startet Supabase im Runner, ohne GitHub-Secrets. Nicht übernommen: `paths-ignore '**.md'`, denn hier lesen mehrere Testskripte Markdown (u. a. `test-belege`, `test-hooks`, `test-datenschutz-zitate`).
- Bericht `ath-3ch`: `scripts/stack-env.sh` reicht Schlüssel weiter, ohne sie zu zeigen; die Startausgabe der CLI gilt als schlüsselhaltig (ungemessen).

**Gemessen am 24.12.2026, lokal auf HGs Mac**
- `check.mjs` 155,3 s (116 Testskripte). Zwei Testskripte starten Chromium über Playwright (`test-ui-pruefer`, `test-design-kritik`), `test-befehlsregeln` braucht `python3`.
- 152 Migrationsdateien, 152 lokal eingespielt.
- **`scripts/sicherheit/angriffe.mjs` läuft heute nicht durch.** Es bricht nach 8,7 s mit „Keine Testdaten: pain_reports" ab. Grund: Alle 11 Verletzungen und 146 Schmerzmeldungen des lokalen Bestands gehören zur U17, und der Probetrainer betreut genau die U17. Die danach folgenden Proben (`training_plans`, `estimated_1rm`, Wellness der eigenen Mannschaft) laufen dadurch gar nicht.
- 234 Commits und 55 Merges auf `entwicklung` in 30 Tagen. Im Repo: Actions eingeschaltet, 0 Läufe, 0 Secrets, Standardrecht des Tokens `read`.

**GitHub, gelesen am 24.12.2026 (docs.github.com)**
- GitHub Free enthält Rechenzeit für 12 USD im Monat; bei 0,006 USD je Minute (Linux, 2 Kerne) sind das 2 000 Minuten. Ohne Zahlungsmittel werden weitere Läufe gesperrt, es entstehen keine Kosten.
- Runner für private Repos: 2 Kerne, 8 GB RAM, 14 GB Platte.
- Branch-Schutz lehnt die GitHub-API für dieses Repo ab (erst mit GitHub Pro). Die CI kann einen Merge also **nicht technisch verhindern**; das bleibt Regel des Leads.
- Ob GitHub je Job auf volle Minuten aufrundet, steht nicht auf den gelesenen Seiten. Wir rechnen vorsichtig mit Aufrunden.

**Minutenbudget (gerechnet, die Zahl der Pushes ist eine Annahme):** 55 Aufgaben im Monat mit je 3 Läufen (zweimal Task-Branch, einmal `entwicklung`) sind 165 Läufe. 2 000 / 165 = 12,1 Minuten je Lauf, über beide Jobs summiert.

**Ledger:** N 4/60 · G 4/15. Zurückgestellte Befunde an Dateien dieser Aufgabe: keine. `ath-05i` und `ath-815` betreffen `seed-demo.mjs`, `lokal-aufsetzen.mjs` und `lokal-env.mjs`; diese Aufgabe führt sie höchstens aus und ändert sie nicht.

**Planprüfung critical, Runde 1 (24.12.2026, an 79b64fd): concerns**, 1 b und 14 h, alle eingearbeitet. Bericht: `hg/reporting/ath-pz7.1.md`.

## Overall goal
Nach jedem Push steht an dem Commit auf GitHub, ob Typen, Regeln, Build, Migrationen von null und Zugriffsschutz halten. Kein Geheimnis, keine echten Daten, kein Zugang zur echten Datenbank.

## Agent tasks
### Frontend
not needed for this task
### Backend
not needed for this task
### Storage
Besitz für diese Aufgabe zusätzlich: `.github/**`.

**1. `scripts/sicherheit/angriffe.mjs` vervollständigen.** Die Probe „Trainer liest pain_reports fremder Mannschaften" braucht eine fremde Schmerzmeldung. Sie wird in der Transaktion der Probe angelegt und zurückgerollt, nach dem Muster, das das Skript mit `vorher` schon hat (`eltern("guardian")`). Den Demo-Bestand nicht ändern.
- Das `vorher` hängt nur an der Trainerprobe für `pain_reports` und an deren `daten(t, b)`, das sonst vorher abbricht. Die Zeile gehört einem Spieler außerhalb der Trainermannschaft, der nicht `spieler` ist; `injury_id` bleibt leer. Ein Kommentar sagt, dass der Datenwächter für diese eine Prüfung nicht mehr auslösen kann. Für alle anderen Prüfungen bleibt er unverändert.
- Die Verbindung geht über `PG…`-Variablen in der `env`-Option von `execFileSync`, nicht mehr als URL im Argument: Node druckt den Befehl bei einem Fehler, und damit stünde das Passwort im Protokoll.
- Beleg: voller Lauf am lokalen Stack mit Ausgang 0 und Probenzahl; Zeilenzahl von `pain_reports` vorher und nachher gleich.
- Gegenprobe: `pain_reports` in einer Transaktion für den Trainer öffnen (oder an einer Kopie des Skripts im Scratch); genau diese Probe muss „OFFEN" melden.
- Werden dabei bisher nie gelaufene Proben rot, ist das ein Befund (Klasse a möglich): melden, nicht die Probe anpassen.

**2. `.github/workflows/ci.yml` anlegen.**
- Auslöser: `push` auf `task/**` und `entwicklung`. Kein `pull_request_target`, kein `workflow_dispatch` (greift erst, wenn die Datei auf `main` liegt).
- `permissions: contents: read`; keine Secrets; `persist-credentials: false` beim Checkout. Fremde Actions auf den vollen Commit-SHA gepinnt, Version als Kommentar daneben. Stand 24.12.: `actions/checkout` v7.0.1, `actions/setup-node` v7.2.0, `supabase/setup-cli` v3.2.0. Den Commit-SHA selbst nachlesen; bei annotierten Tags den Commit, nicht das Tag-Objekt.
- Runner `ubuntu-24.04`, Node 22.24.0 (wie lokal), Supabase-CLI 2.109.1 (wie lokal).
- `concurrency` je Branch: auf `task/**` bricht ein neuer Push den alten Lauf ab, auf `entwicklung` nicht.
- `defaults: run: shell: bash`, damit eine Pipe einen Fehler nicht verschluckt (`pipefail`).
- Job **pruefen**: `TZ: Europe/Berlin` (wie lokal, mehrere Testskripte rechnen mit Ortszeit), `npm ci`, `npx playwright install --with-deps chromium`, `node scripts/check.mjs -q`, danach `npx next build`. Der Build läuft auch, wenn `check.mjs` rot ist (`if: ${{ !cancelled() }}`), damit ein Lauf beide Ergebnisse zeigt. Der Build bekommt Platzhalter für URL und öffentlichen Schlüssel; nicht in Token-Form. Vorher im Worker-Worktree belegen, dass er damit durchläuft (dort gibt es keine lokale Env-Datei).
- Job **datenbank**: Checkout, Node, `npm ci`, `psql --version` als eigener Schritt. Supabase starten (nur nötige Dienste), wobei alle Migrationen von null laufen. Danach Zahl der eingespielten Migrationen gegen Zahl der `*.sql`-Dateien vergleichen (numerisch, Dateien > 0, beide Zahlen in der Meldung, keine Verbindungs-URL im Workflow), `scripts/stack-env.sh node scripts/lokal-aufsetzen.mjs`, `node scripts/sicherheit/angriffe.mjs`.
- Die Startausgabe der CLI geht nicht ins Protokoll. stdout wird verworfen, stderr geht in eine Datei. Scheitert der Start, zählt ein Schritt darin zuerst die Wert-Muster aus Punkt 3; nur bei 0 Treffern erscheinen die Zeilen in Fehlerform (Fehler, Anweisung, Name der Migration), sonst nur die Zahl. `.lokal/konten.json` wird nie ausgegeben und nie als Artefakt hochgeladen; der Workflow lädt gar keine Artefakte hoch.
- `timeout-minutes: 30` je Job von Anfang an, nach der Messung enger. Ohne Wert gelten 360 Minuten je Job.
- Kein Schritt mit `continue-on-error` und keine Pipe, die den Ausgang verschluckt.

**3. Zählwerkzeug für Protokolle,** ein kleines Skript unter `scripts/`: zählt in einer Datei nur die Wert-Muster (Token-Formen, Passwort in einer URL, `value`-Muster aus `team/stateful-commands.json`) und gibt nur Zahlen aus, nie Treffer. Selbstprobe mit einem erfundenen Schlüssel, die 1 ergeben muss, und einer sauberen Datei, die 0 ergibt. Kann es nicht lesen oder nicht zählen, endet es mit Fehler.

**4. Nichts am lokalen Stack zurücksetzen.** Den Lauf von null liefert die CI selbst.

Muss ein Testskript für Linux geändert werden, dann nur so, dass es dasselbe prüft; jede solche Änderung einzeln im Bericht.
### Critical
Review depth: deep — die CI ist selbst ein Prüfwerkzeug, und die Angriffsproben prüfen den Zugriff auf Gesundheitsdaten.
Look at:
- `.github/workflows/ci.yml`, jeder Schritt — ein Fehlschlag macht den Job rot; nichts verschluckt den Ausgang.
- `ci.yml`, Rechte und Actions — nur Leserecht, keine Secrets, Actions auf SHA gepinnt, SHA gehört zur genannten Version.
- `ci.yml`, Protokollausgaben — kein Schlüssel und kein Demo-Passwort, auch nicht im Fehlerfall.
- Job datenbank — die Proben laufen gegen den frisch gestarteten Stack; die Migrationszahl wird wirklich verglichen.
- `scripts/sicherheit/angriffe.mjs`, neue Probe — sie wird bei offener Leseregel rot, die konstruierte Zeile wird zurückgerollt, keine vorhandene Probe ist schwächer.
- Zählwerkzeug für Protokolle — kann rot werden, gibt nie einen Treffer aus, schließt bei Fehlern.
- Geänderte Testskripte (falls es welche gibt) — gleiche Aussage wie vorher.
### Device check
not needed for this task
### Compliance
not needed for this task
### Documentation
- docs: `docs/aenderungen.md` (eine Zeile), `docs/befunde.md` B-30 (Status), `README.md` (wo man das Ergebnis sieht), `docs/grosses-update.md` (CI-Stand auf `entwicklung` vor dem großen Update prüfen), `docs/fehlerarchiv.md` (Angriffsproben liefen nicht durch, ohne dass es auffiel).
- Lead: `team/profile.md` (Team map: `.github/**` bei storage; § CI mit gemessener Dauer, den zwei Jobs und dem, was die CI nicht prüft; Zeitzone; `test-migrations` läuft im Job pruefen, weil es keine Datenbank braucht; 5 statt 4 Mannschaften), Skill `pruefen`. Vorschlag an HG: Satz „until ath-pz7.1" in `team/contract.local.md`.

## Controls per layer
| Schicht | Kontrolle | Fängt |
|---|---|---|
| Typen, Regeln in `lib/`, Hooks | `check.mjs` im Job pruefen | Typfehler, falsche Rechnung, gelockerte Sperre |
| Build | `next build` | was `tsc` nicht sieht, z. B. Hook in einer Server-Komponente |
| Migrationen | Start von null und Zahlenvergleich | SQL-Fehler, falsche Reihenfolge, übersprungene Datei |
| Zugriffsschutz | `angriffe.mjs` | offene Lese- oder Schreibrechte an den geprobten Stellen |
| Die CI selbst | Rotproben (unten) | eine Stufe, die nicht scheitern kann |

Ohne Kontrolle, bewusst: Aussehen und Ladezeit (device), Zustand und Version der echten Datenbank, `scripts/datenschutz/pruefe.mjs` (Beobachtungen ohne Urteil, lokal 66 s).

**Rotproben (Lead pusht).** Drei Wegwerf-Branches `task/ath-pz7.1-rotprobe-1` bis `-3`, jeder vom Kopf des Task-Branches geschnitten, damit keine Probe die andere abbricht oder verdeckt:
1. Drei Fehler in einem Push: ein falscher Erwartungswert in einem Testskript, ein Hook in einer Server-Komponente, eine zusätzliche Migration, die `wellness_entries` für alle Angemeldeten lesbar macht. Erwartet: `check.mjs`, Build und Angriffsproben je rot, jeweils mit der gemeinten Meldung.
2. Eine Migration mit SQL-Fehler. Erwartet: Start der Datenbank rot, Fehler lesbar, kein Schlüssel im Protokoll.
3. Eine Migrationsdatei mit gültigem SQL, aber einem Namen, den die CLI überspringt. Erwartet: Start grün, Zahlenvergleich rot mit beiden Zahlen. Bricht die CLI stattdessen selbst ab, ist auch das ein gültiges Ergebnis; dann wird der Vergleich auf andere Art rot gezeigt.

Jede Probe wird vor dem Löschen der Branches als Patch in den Records abgelegt; der Bericht nennt SHA, Laufnummer und Meldung.

## Sequencing
1. storage: Angriffsproben und Workflow. 2. critical Runde 1, bevor der Workflow zum ersten Mal läuft. 3. Lead pusht; Fehlschläge gehen als neuer Durchgang an storage. 4. Dauer aus drei grünen Läufen, Rotproben. 5. critical Runde 2 über die Korrekturen. 6. Doku, Gate B.

## Acceptance criteria
- [ ] Ein Push auf den Task-Branch startet den Workflow; der Bericht nennt Commit-SHA und Laufnummer. Beide Jobs sind grün, **oder** rot nur an Angriffsproben, die eine echte Lücke zeigen und als Befund gemeldet sind. Dann entscheidet HG, wo die Korrektur gebaut wird; keine Probe wird abgeschwächt.
- [ ] Die drei Rotproben enden mit „failure" (nicht „cancelled") an den genannten Stellen mit der gemeinten Meldung.
- [ ] In der CI sind so viele Migrationen eingespielt, wie Dateien im Repo liegen.
- [ ] `angriffe.mjs` läuft vollständig durch; die sortierten Ergebniszeilen (Probe und Urteil) sind lokal und in der CI gleich.
- [ ] Workflow ohne Secrets, mit `contents: read` und SHA-gepinnten Actions. Das Zählwerkzeug besteht seine Selbstprobe und zählt 0 Treffer in den Protokollen aller Läufe, auch der roten.
- [ ] Dauer je Job aus drei grünen Läufen gemessen und gegen 12,1 Minuten je Lauf gestellt. Liegt sie darüber, entscheidet HG an Gate B über die Abhilfe (z. B. Datenbank-Job nur bei Änderungen an `supabase/**` und `scripts/**`).
- [ ] Nach dem Merge läuft der Workflow auch auf `entwicklung`, mit demselben Ergebnis wie auf dem Task-Branch.

## Gate A decisions
Alle Antworten von HG, 2026-12-24, im Fragedialog.
- Zeigt eine bisher nie gelaufene Probe eine echte Lücke, wo wird korrigiert? (eigene Aufgabe sofort danach / in ath-pz7.1) → **eigene Aufgabe, sofort danach**; die CI bleibt bis dahin dort rot.
- Änderungen in Beads und im Profil (Kriterien, `.github/**` an storage, 5 statt 4 Mannschaften, Vermerk bei ath-05i) → **alle übernehmen**.
- Gate A, einschließlich Push des Task-Branches und der drei Rotproben-Branches samt deren Löschung → **freigegeben**.
