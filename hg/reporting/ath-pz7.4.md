# Report — ath-pz7.4

Plan: `hg/implementation_plan/ath-pz7.4.md`. Planprüfung: `evidence/ath-pz7.4/planpruefung-1.md`.

### Dispatched
- critical Planprüfung, 27.12.2026: concerns (5 b, 6 h), eingearbeitet
- storage 1, 27.12.2026: fertig (App-Repo e51ae91, Entfernen 35128fb)
- compliance DSGVO, 27.12.2026: fertig, 229 von 229
- compliance BDSG, 27.12.2026: fertig, 75 von 75; Frage 18 im Ledger
- critical Diff-Prüfung Runde 1, 27.12.2026: gestartet

### Specialist reports

## Storage report — ath-pz7.4 (Durchgang 1)

Did:
- **Neu: `scripts/datenschutz/pruefe-anwendbarkeit.mjs`** (ungetrackt, 1 Datei). Feldprüfung der Anwendbarkeitsdateien des Packs, je Zeile:
  - `Class:` nur aus `binding | binding-not-built | conditional | undetermined | watch | excluded` (`method/applicability.md`);
  - Pflichtfelder `Class`, `Demands`, `Scope`, `Flips-on` nicht leer (team:compliance: „Fields: Class, Demands, Scope, Flips-on, and Settled-by exactly when undetermined");
  - `Settled-by:` genau bei `undetermined`; muss eine Fragennummer „Frage NN“ nennen, und jede Nummer muss als Zeile `| NN | … |` in `ledger.md` stehen;
  - `Flips-on:` bei `conditional`/`excluded` ein Auslöser, nicht `n/a`, `keine`, `-` usw.;
  - unbekanntes Feld (z. B. `Geklärt-durch:`), doppeltes Feld, doppelte ID, ID unter `##`/`####`, Feld außerhalb eines Eintrags, Text nach einer Leerzeile in einem Eintrag, `Layer:` außerhalb des Vokabulars, ID weder im Pack noch lokal (`Source`+`Quote`+`Layer`), Reihenfolge anders als im Register;
  - Kopf: `Pack`, `Register` (= `register/<datei>`), `Register-SHA-256` (= SHA des Pack-Registers, in den ersten 31 Zeilen wie bei `verify`);
  - Vollständigkeit: jede Pack-ID bewertet (das ersetzt die Ratsche `anzahl.json`). Mit `--entwurf` wird Unvollständiges nur gezählt („N von M“), dann darf aber der Kopf `Register-SHA-256` nicht stehen (Kopf = „ganz bewertet“).
  - Selbstprobe bei **jedem** Aufruf zuerst: 30 Fälle, jeder kaputte mit genau der erwarteten **Art** von Befund (nicht nur Anzahl).
  - Ausgang 0 grün · 1 Befund/Selbstprobe rot · 2 nichts prüfbar (Ordner, Datei, Pack oder `ledger.md` fehlt, leerer `applicability/`).
  - Nicht `test-*`, nicht in `check.mjs` (Plan, Änderungen nach der Planprüfung).
- **Geändert: `scripts/datenschutz/pruefe.mjs`** (`git diff --stat`: 50 Einfügungen, 10 Löschungen; Hunks nur Kopfkommentar neu Z. 19–20 und 34–39, Imports Z. 43–44, neuer Block Z. 49–86, Schluss Z. 363–364):
  - `--bericht <ordner>` verlangt den Ordner; ohne Wert, mit `--…` als Wert, nicht bestehender Ordner, Ordner im Worktree (nach `realpath`, also auch über Symlink), Ordner in **irgendeinem Checkout desselben Repos** (gleiches `git --git-common-dir`, also auch der Hauptcheckout neben einem Worktree) → Ausgang 2, **bevor** irgendein `docker exec` läuft. `mkdirSync` entfällt; geschrieben wird nach `<ordner>/<datum>-lauf.md`.
  - Q3.S (Selbstprobe, ath-pz7.17) nicht berührt. `gesundheitsdaten.md` wird weiter von `docs/datenschutz/` gelesen (Z. 116).
- **Nicht geändert:** `scripts/test-cod-tests.mjs` (liest nur `docs/datenschutz/gesundheitsdaten.md`, die bleibt: Z. 110). `scripts/test-datenschutz-zitate.mjs` nicht gelöscht (Brief: keine Löschungen), siehe Liste unten.
- **Dateien, die der Lead löschen muss (genau 11, alle im Altbestand byte-gleich):**
  - `scripts/test-datenschutz-zitate.mjs`
  - `docs/datenschutz/korpus/SHA256SUMS`, `docs/datenschutz/korpus/bdsg.pdf`, `docs/datenschutz/korpus/bdsg.txt`, `docs/datenschutz/korpus/dsgvo-en.html`
  - `docs/datenschutz/register/anzahl.json`, `docs/datenschutz/register/bdsg.md`, `docs/datenschutz/register/dsgvo.md`
  - `docs/datenschutz/pruefungen/2026-11-08-auswertung.md`, `docs/datenschutz/pruefungen/2026-11-08-lauf.md`, `docs/datenschutz/pruefungen/2026-11-09-lauf.md`
  - Bleiben: `docs/datenschutz/gesundheitsdaten.md` (Eingabe von `pruefe.mjs` und `test-cod-tests.mjs`), `docs/datenschutz/README.md` (neu durch docs).
  - (Das sind 10 Dateien unter `docs/datenschutz/` + 1 Skript = 11; der 11er-Prüfsummenvergleich unten umfasst die 10 + das alte `README.md`.)

Why:
- `compliance-pack verify` prüft an einer Anwendbarkeitsdatei nur Kopf-SHA, ID im Pack und „irgendein `Class:`“ (gelesen: `bin/compliance-pack` `verify_project`, `entry_ids`). Die Versprechen der Durchgänge („ungeklärt mit Frage, nie erfüllt“) prüft erst die Feldprüfung. Der projektseitige Teil des alten Zitat-Tests ist damit übertragen; der Registerteil gehört dem Pack.
- `Flips-on:` auf jeder Zeile und „Frage NN“ in `Settled-by:` sind strenger als `verify`, folgen aber wörtlich team:compliance bzw. dem Plan („`Settled-by: Frage NN (ledger)`“).
- Der Git-Common-Dir-Vergleich in `pruefe.mjs`: Ein reiner `ROOT`-Vergleich hätte `--bericht /Users/lukaslue/.localgit/athlenergy/docs` aus einem Worktree durchgelassen (anderer Pfad, dasselbe Repo, gleicher Push nach GitHub).

Interface:
- `node scripts/datenschutz/pruefe-anwendbarkeit.mjs --project <compliance-ordner> [--entwurf] [--pack <pfad>]` — prüft `<ordner>/applicability/*.md` (ohne README.md) gegen `<ordner>/ledger.md` und `compliance-pack path`. Gültiger Endlauf: `--project ../athlenergy-records/athlenergy/compliance` ohne `--entwurf`.
- `node scripts/datenschutz/pruefe-anwendbarkeit.mjs --datei <pfad> [--ledger <ledger.md>] [--entwurf]` — eine Datei, z. B. ein Entwurf im Scratch des Compliance-Workers (Registername = Dateiname, also `dsgvo.md`/`bdsg.md`). Ohne `--ledger` steht ein HINWEIS, dass die Nummern nicht gegen `ledger.md` geprüft sind.
- `node scripts/datenschutz/pruefe-anwendbarkeit.mjs --selbstprobe` — nur die Selbstprobe, braucht weder Pack noch Records.
- Ausgabe je Datei: `<n> Zeilen, <b> von <m> Pack-Eintraegen, <l> lokal · Klassen: … · Settled-by: <s>, Fragen <NN …>` — daraus kann der Lead „rows join the pack“, Klassen und die gezählten `Settled-by`-Nummern in den Bericht übernehmen.
- `scripts/stack-env.sh node scripts/datenschutz/pruefe.mjs --bericht <ordner>` — Ordner muss bestehen, außerhalb jedes Checkouts des App-Repos liegen; üblich `../athlenergy-records/hg/compliance` aus dem Hauptcheckout. Ohne `--bericht` unverändert.
- Keine Schemaänderung, keine Migration, keine Rechteänderung.

Evidence:
- **Altbestand byte-gleich** (Node, SHA-256 je Datei, `docs/datenschutz` gegen `athlenergy-records/athlenergy/compliance/altbestand`): `App-Repo-Dateien ohne gesundheitsdaten.md: 11 gleich: 11 ungleich/fehlend: keine` · `gesundheitsdaten.md gleich: true`. Beispiele: `register/dsgvo.md` `08f66feb…`, `korpus/bdsg.pdf` `859631d6…`, `README.md` `0d334de0…`.
- **Selbstprobe:** `node scripts/datenschutz/pruefe-anwendbarkeit.mjs --selbstprobe` → `ok   Selbstprobe: 30 Faelle (heil still, kaputt mit genau dem erwarteten Befund)`, Ausgang 0.
- **Mutation** (Kopien im Scratch, je eine Prüfung ausgeschaltet, `--selbstprobe`):
  - ohne Klassenprüfung → Ausgang 1: `FAIL Selbstprobe „Klasse erfunden“: Befunde [], erwartet [klasse]` und `„Entwurf, Klasse erfunden“`;
  - ohne Überschriftenprüfung → Ausgang 1: `FAIL Selbstprobe „ID unter ####“: Befunde [feld-ausserhalb ×4, nicht-bewertet], erwartet [nicht-bewertet, ueberschrift]`;
  - ohne Vollständigkeitsprüfung → Ausgang 1: `„ID unter ####“`, `„Eintrag fehlt“: Befunde [], erwartet [nicht-bewertet]`, `„leere Datei“`.
- **Kaputte Probe von critical** (`…/ath-pz74-plan/critical/probe-verify/applicability/dsgvo.md`, bei `verify` „ok: 0 stop“): `--datei … --ledger …/compliance/ledger.md` → Ausgang 1, 16 Befunde, darunter `Zeile 20: Eintrags-Ueberschrift nicht „### “: #### DSGVO-A37-03`, `DSGVO-A09-01: Class „erfuellt“ unbekannt`, `DSGVO-A09-02: undetermined braucht Settled-by`, `DSGVO-A08-01: Flips-on fehlt oder leer` (die conditional-Zeile), `DSGVO-A08-01: ID doppelt (Zeile 16)`, je Zeile `Demands`/`Scope` fehlt, `226 Pack-Eintraege nicht bewertet`; Zusammenfassung `4 Zeilen, 3 von 229 Pack-Eintraegen`. (Keine Reihenfolge-Meldung für A09 vor A08: im Pack steht A09-01 in Z. 87, A08-01 in Z. 547 – richtig still.)
- **Echter Ordner heute:** `--project /Users/lukaslue/.localgit/athlenergy-records/athlenergy/compliance` → Ausgang 2, `FAIL keine Anwendbarkeitsdatei gefunden – nichts geprueft` (der Compliance-Durchgang hat noch nichts unter `applicability/`; im Scratch `ath-pz74` lag beim Lauf kein Entwurf, `find … -name "*.md"` leer). An einer echten Datei ist das Skript also **noch nicht gelaufen**.
- **`compliance-pack verify --project …/compliance`** (nur lesend): `OK register/bdsg.md: 75 entries, 75 found`, `OK register/dsgvo.md: 229 entries, 229 found`, `-- ok: 0 stop, 15 warn` (4 fetch-only, 1 exclusions unverified, 10 × no applicability file) — Stand wie im Plan.
- **`pruefe.mjs --bericht`, Ablehnung vor jedem Datenbankzugriff:** Lauf mit einem falschen `docker` (Scratch `fake-bin/docker`, druckt `DOCKER-ERREICHT` und endet mit 97) vorn im `PATH`; der lokale Stack wurde **nicht** angesprochen.
  - `--bericht` ohne Wert → Ausgang 2, `FAIL --bericht: verlangt einen Ordner, z. B. --bericht ../athlenergy-records/hg/compliance – nichts gemessen, nichts geschrieben.`
  - `--bericht --irgendwas` → Ausgang 2, gleiche Meldung.
  - `--bericht .` → Ausgang 2, `… /Users/lukaslue/orca/workspaces/athlenergy/ath-pz74 liegt im App-Repo …`
  - `--bericht docs/datenschutz` → Ausgang 2, `… ath-pz74/docs/datenschutz liegt im App-Repo …`
  - `--bericht /Users/lukaslue/.localgit/athlenergy/docs` → Ausgang 2, `… liegt in einem Checkout des App-Repos (/Users/lukaslue/.localgit/athlenergy) …`
  - `--bericht <scratch>/link-ins-repo` (Symlink auf `ath-pz74/docs`) → Ausgang 2, `… ath-pz74/docs liegt im App-Repo …`
  - `--bericht <scratch>/gibt-es-nicht` → Ausgang 2, `… ist kein bestehender Ordner …`
  - In keinem der sieben Fälle erscheint `DOCKER-ERREICHT`.
  - Gegenprobe, erlaubte Ziele: `--bericht <scratch>/storage` und `--bericht /Users/lukaslue/.localgit/athlenergy-records/hg/compliance` → `DOCKER-ERREICHT exec -i supabase_db_athlenergy psql …`, Abbruch mit Status 97 in `fingerabdruck` (die Wache lässt durch, das erste SQL geht an die Attrappe). Danach `git -C athlenergy-records status --short hg/compliance` leer: nichts geschrieben.
- **Kein Leser der entfernten Pfade:** Kopie des Worktrees im Scratch (`repo-ohne/`, per `rsync` ohne `node_modules`, `.next`, `.git`, `docs/datenschutz/{korpus,register,pruefungen}`, `scripts/test-datenschutz-zitate.mjs`; `node_modules` als Link auf den Hauptcheckout). `grep -rn --exclude-dir=node_modules -e datenschutz/korpus -e datenschutz/register -e datenschutz/pruefungen -e test-datenschutz-zitate -e anzahl.json -e docs/datenschutz/README` über die Kopie, alle Treffer:
  - `.claude/skills/datenschutz/SKILL.md:34`, `:42`, `:50`, `:61` → Lead (Skill-Umstellung, Plan Lead 2)
  - `.claude/skills/athlenergy-compliance/SKILL.md:29`, `:33` → Lead (außerdem `:16` mit `docs/datenschutz/` ohne Unterordner, critical-Liste)
  - `team/profile.md:161` (Ausnahme `docs/datenschutz/korpus/**` gegenstandslos), `:199` → Lead (außerdem `:68`)
  - `docs/befunde.md:6`, `:150` (B-114) → docs
  - `docs/datenschutz/README.md:82`, `:97` → docs (wird neu geschrieben)
  - `docs/aenderungen.md:21`, `supabase/migrations/0133_cycle_freigabe_wechsel.sql:9` → unveränderlich (Plan: Ausnahme)
  - `scripts/datenschutz/pruefe.mjs:50`, `scripts/datenschutz/pruefe-anwendbarkeit.mjs:14` → Kommentare, die die Geschichte nennen; kein Lesezugriff.
  - Kein Treffer in `.github/`, `.claude/hooks/`, `.claude/settings.json`, `team/stateful-commands.json`, `package.json`; `.claude/settings.local.json`: `grep -i -e datenschutz -e korpus` leer.
  - `grep -rn athlenergy-records scripts .github` (Worktree): nur `scripts/datenschutz/pruefe.mjs:19`, `:36` (Kommentar) und `:73` (Text der Ablehnung) — kein Lesezugriff.
- **`check.mjs` ohne die Dateien:** `node <scratch>/repo-ohne/scripts/check.mjs` → `Typen … ok`, `GRUEN – tsc und 117 Testskripte (176.3 s)`. Dort fehlt auch `../athlenergy-records` (relativ zur Kopie gibt es den Ordner nicht).
- **`check.mjs` im Worktree (einmal, voll):** `GRUEN – tsc und 118 Testskripte (172.2 s)` (118 = 117 + der alte Zitat-Test, der noch da ist).
- **`npx tsc --noEmit`** im Worktree: Ausgang 0, keine Ausgabe.
- Vor den Läufen `memory_pressure -Q`: 61 % frei. Läufe nacheinander.
- Nicht gelaufen: `npx next build` (kein App-Code geändert, nicht verlangt), `pruefe.mjs` gegen den Stack (Brief: Stack gehört ath-pz7.17), Feldprüfung an einer echten Anwendbarkeitsdatei (gibt es noch nicht).

Die 14 Prüfungen des alten `test-datenschutz-zitate.mjs` (critical plan-1) und wo sie danach stehen:
1. Mindestlänge 25 Zeichen je Zitat → **nirgends**. `verify_quotes.py` hat keine Längengrenze (gelesen: `len(quote)` nur in der Ausgabe). Vorschlag an den Pack.
2. Kopf-SHA des Registers gegen `SHA256SUMS` → **Pack**, anders gelöst: das Register ist Teil des Packs; `verify` prüft die Korpus-Summen (STOP bei Abweichung oder leerer Liste). Die Verbindung „Registerkopf nennt Korpus-SHA“ gibt es nicht mehr. Vorschlag an den Pack.
3. Jede zitierte Korpusdatei steht in `SHA256SUMS` → **nirgends ausdrücklich**; Vorschlag an den Pack.
4. Pflichtfelder je Eintrag → **Feldprüfung** (`pflicht`).
5. Klassen- und Ebenen-Vokabular → **Feldprüfung** (`klasse`, `layer`).
6. `unklar` → `Geklaert-durch` → **Feldprüfung** (`settled-fehlt`, `settled-zuviel`, `frage-fehlt`, `frage-unbekannt`).
7. `bedingt`/`ausgeschlossen` → `Kippt-bei` → **Feldprüfung** (`pflicht` für fehlendes `Flips-on`, `flips-leer` für `n/a` u. ä.).
8. Doppelte ID, doppeltes Feld → **Feldprüfung** (`doppelt`, `feld-doppelt`).
9. ID unter `####`/`##` → **Feldprüfung** (`ueberschrift`).
10. Feld vor dem ersten Eintrag → **Feldprüfung** (`feld-ausserhalb`).
11. Zitat nach Leerzeile fortgesetzt → für Anwendbarkeitsdateien **Feldprüfung** (`zeile-ohne-feld`); für das **Register** (dort stehen die Zitate) **nirgends**, `verify_quotes.py` bricht laut critical dort ab. Vorschlag an den Pack.
12. Ratsche auf die Eintragszahl → **Feldprüfung** (`nicht-bewertet`; eine fehlende Datei ergibt im `--project`-Lauf keine Zeile, aber `verify` meldet `no applicability file`, und ein leerer Ordner ist Ausgang 2). Grenze: Löscht jemand `applicability/dsgvo.md`, während `bdsg.md` bleibt, meldet die Feldprüfung nur die verbleibende Datei — dafür bleibt `verify` mit WARN, Ausgang 0. Nicht geschlossen.
13. Selbstprobe bei jedem Lauf → **Feldprüfung** ja (30 Fälle); `verify` des Packs nein (`tests/test_pack.py` läuft nicht mit). Vorschlag an den Pack.
14. Lauf in `check.mjs`/CI → **entfällt**. Weder `verify` noch die Feldprüfung laufen automatisch; beide brauchen Records-Repo und Plugin auf der Maschine. HG nimmt das an Gate B an oder nicht (Plan).
Zusätzlich: Zitate **lokaler** Einträge prüft weder `verify` noch die Feldprüfung (nur Form: `Source`/`Quote`/`Layer` vorhanden). Dafür `compliance-pack quotes <datei>` von Hand.

Questions raised:
- An den Compliance-Durchgang weiterzugeben (sonst wird seine Datei rot): `Flips-on:` steht auf **jeder** Zeile (`n/a` erlaubt außer bei `conditional`/`excluded`); `Settled-by:` nennt „Frage NN“ (mehrere: „Fragen 02 und 05“ oder „Frage 02, 05“); jede neue Nummer ab 17 muss erst in `ledger.md` stehen, sonst `frage-unbekannt`. Zeilen in Register-Reihenfolge. Ein Entwurf im Scratch prüft sich mit `--datei <entwurf>/dsgvo.md --ledger …/compliance/ledger.md --entwurf`.
- Gewollt? `pruefe.mjs --bericht` lehnt einen **nicht bestehenden** Ordner ab (früher `mkdirSync`). Ich halte das für richtig (Tippfehler fällt vor dem Lauf auf), es ist aber eine Verhaltensänderung.
- Merge mit ath-pz7.17: meine Hunks in `pruefe.mjs` liegen in Kopfkommentar, Imports, neuem Block nach `CONTAINER` und im `--bericht`-Schluss; Q3.S (vorher Z. 269–290) unberührt. Ändert ath-pz7.17 ebenfalls die Import-Zeilen 39–40 (alt), gibt es dort einen Textkonflikt.
- Sensible Daten: keine berührt; die Attrappe und die Läufe sprechen keine Datenbank an.

Befund-Vorschläge (Lead entscheidet, nicht angelegt):
- h — `pruefe.mjs --bericht` überschreibt `<datum>-lauf.md` bei einem zweiten Lauf am selben Tag still (`writeFileSync` ohne `wx`). Files: `scripts/datenschutz/pruefe.mjs`. Size: S. Bestand vorher, nicht Teil dieser Aufgabe.
- h, upstream (Pack) — Punkte 1, 2, 3, 11, 13 oben und die Feldregeln in `verify_project`; Zitate lokaler Einträge in `verify`.

Blockers: none

Blocked tool calls: none

Zurückgelassen im Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz74/storage/`), von mir angelegt, nicht gelöscht (Scratch gehört dem Lead): `fake-bin/docker` (Attrappe), `link-ins-repo` (Symlink auf `ath-pz74/docs`), `mutant-klasse.mjs`, `mutant-ueberschrift.mjs`, `mutant-vollstaendig.mjs`, `repo-ohne/` (Kopie, ~12 MB, `node_modules` als Link). Im Worktree: nur `scripts/datenschutz/pruefe.mjs` (geändert) und `scripts/datenschutz/pruefe-anwendbarkeit.mjs` (neu); `git status --short --untracked-files=all` zeigt genau diese zwei.


## Compliance applicability — register/dsgvo.md
Pack: compliance-eu-de 1.0.0-rc.1 — register SHA-256 75aae62247ada16a
Rows written: 229 (229 neu, davon 32 aus dem Altbestand neu bewertet; 0 unverändert übernommen, es gab vorher keine `applicability/dsgvo.md`)
Class distribution: binding 111 · binding-not-built 0 · conditional 9 · undetermined 88 · watch 0 · excluded 21 (Summe 229, gezählt von beiden Feldprüfungen)

Datei: `/Users/lukaslue/.localgit/athlenergy-records/athlenergy/compliance/applicability/dsgvo.md` (Kopf zuletzt geschrieben; ungetrackt, Commit macht der Lead). Entwurfsteile und Zusammensetzung liegen im Scratch (`teil1-altbestand.md` … `teil6-a37-a49.md`, `dsgvo.md` = Rumpf der gültigen Fassung, `kopf.md`). `dsgvo-rumpf.md` dort ist der Stand vor Frage 17 und überholt.

### Was dieser Durchgang tat
- Reihenfolge: zuerst die 32 IDs des Altbestands (Teil 1), dann der Rest in fünf Portionen zu 35–45 Einträgen, zusammengesetzt in Registerreihenfolge (im Register stehen A07/A08 nach A22, die Datei folgt dem).
- Am Code nur geprüft, dass die in `Demands:` genannten Tabellen, Funktionen und Routen existieren (Migrationen, `src/app`, `src/lib`, ARCHITEKTUR.md), nicht, ob eine Pflicht erfüllt ist. Keine Datenbank berührt.
- `Settled-by:` nennt Nummern aus `ledger.md`, Form `Frage NN (ledger.md)` oder `Fragen NN und NN (ledger.md)`. Verteilung (88 Zeilen): Frage 01 ×12, 02 ×17, 03 ×1, 04 ×3, 07 ×1, 10 ×10, 11 ×21, 12 ×19, 17 ×1 (A21-06); Fragen 01 und 17 ×1 (A28-16), 02 und 17 ×1 (A09-11), 15 und 17 ×1 (A06-07). Nie benutzt: 05, 06, 08, 09, 13, 14, 16. Sie kommen in `Scope:` vor (05, 08, 13, 14, 16) oder betreffen kein DSGVO-Register (09 Medizinprodukt; 06 „wer sieht was" steckt in A09-09/-12 unter 02/07). Keine Frage fällt damit weg, alle 16 bleiben im Ledger.

### Änderungen gegenüber dem Altbestand (für critical)
- 18 × `gilt` → `binding`, alle 18.
- 14 × `unklar`: 7 → `undetermined` (A08-01, A08-02, A09-09, A20-01, A35-01, A35-05, A37-03); **7 → `binding`** (A07-01, A07-03, A07-05, A07-06, A09-02, A13-09, A17-02). Grund: Der Auslöser „Verarbeitung auf Einwilligung" ist für die VBG-Weitergabe heute im Code erfüllt (Export lässt Athleten ohne erteilte Einwilligung aus, `vbg_export_log.excluded_count`, `vbg_consents`). Das sagt nichts darüber, ob Einwilligung die richtige Grundlage ist (Befund A1, Frage 02); jede dieser Zeilen trägt `Flips-on:` mit genau dieser Antwort. Für die übrigen Gesundheitsdaten bleibt die Grundlage Frage 02 und steht so in `Scope:`.
- Kein alter Eintrag fehlt: alle 32 IDs sind in der Datei (geprüft durch beide Feldprüfungen gegen das Register).

### Lesarten, die critical prüfen sollte
- **`excluded` aus dem Wortlaut des Zitats** (Lesart, keine Rechtsberatung, jeweils mit `Flips-on:`): A06-04/A09-04 (keine Notfallfunktion), A06-05/A37-01 (bei jeder Antwort auf Frage 01 kein öffentlicher Verantwortlicher), A09-05 (Sport ist keiner der vier Zwecke von lit. d), A09-06 (nichts öffentlich gemacht), A10-01/-02 (keine Strafdaten), A11-01, A17-07, A21-02/-03 (keine Direktwerbung), A22-01..03 und die Verweise A13-12, A14-13, A15-09 (keine allein automatisierte Entscheidung; `profiles.injury_status` kommt aus Einträgen der Betreuer), A35-06, A49-07/-11. Die übrigen Grundlagen nach Art. 6 und 9 (lit. b, f, g, h, i, j) sind `undetermined`, nicht ausgeschlossen.
- **A35-04 ist `undetermined`, nicht `excluded`**, obwohl A22 `excluded` ist: Art. 35(3)(a) verlangt keine allein automatisierte Entscheidung (Begründung in `Scope:`).
- **Art. 14 ist `binding`**: Spieler-CSV-Import, GPS-/Tracker-Importe und Diagnostik-Import erheben Daten nicht bei der Person. Ob von Betreuern gemessene Werte darunter fallen, ist in `Scope:` als auslegbar benannt.
- **Art. 36 ist `conditional`** (Auslöser: Ergebnis einer Folgenabschätzung, die es noch nicht gibt); Art. 35 ist `undetermined` (Frage 10).
- **Art. 38/39 sind `undetermined` (Frage 11)**, nicht `conditional`: Ein Verein kann schon eine Beauftragte haben, der Auslöser kann also jetzt erfüllt sein.

### Gate output
Lauf nach der letzten Fassung (Frage 17 eingearbeitet):
```
compliance-eu-de 1.0.0-rc.1 at /Users/lukaslue/.claude/plugins/cache/claude-team/compliance-eu-de/1.0.0-rc.1
OK     corpus: 13 shipped files match corpus/SHA256SUMS
WARN   corpus/bsi/BSI TR-03161/BSI-TR-03161-1.pdf: fetch-only source not supplied; quotes from it stay UNVERIFIED (see sources.md)
WARN   corpus/bsi/BSI TR-03161/BSI-TR-03161-2.pdf: fetch-only source not supplied; quotes from it stay UNVERIFIED (see sources.md)
WARN   corpus/bsi/BSI TR-03161/BSI-TR-03161-3.pdf: fetch-only source not supplied; quotes from it stay UNVERIFIED (see sources.md)
WARN   corpus/de_tax_accounting/Praxisleitfaden/34231-w_GoBD-Praxisleitfaden_2.2.pdf: fetch-only source not supplied; quotes from it stay UNVERIFIED (see sources.md)
OK     register/bdsg.md: 75 entries, 75 found, 0 missing
OK     register/dsgvo.md: 229 entries, 229 found, 0 missing
OK     register/ehds.md: 32 entries, 32 found, 0 missing
WARN   register/exclusions.md: 6 entries, 3 found, 0 missing, 3 unverified (source absent)   ([a] 2  [b] 1)
OK     register/gobd.md: 121 entries, 121 found, 0 missing   ([a] 109  [b] 12)
OK     register/mphg.md: 11 entries, 11 found, 0 missing   ([a] 7  [b] 4)
OK     register/sgb_v.md: 34 entries, 34 found, 0 missing
OK     register/sgb_x.md: 14 entries, 14 found, 0 missing
OK     register/stgb.md: 15 entries, 15 found, 0 missing
OK     register/ustg.md: 42 entries, 42 found, 0 missing
OK     applicability/dsgvo.md: 229 rows join the pack
WARN   register/bdsg.md: no applicability file — the whole source is unassessed
WARN   register/ehds.md: no applicability file — the whole source is unassessed
WARN   register/exclusions.md: no applicability file — the whole source is unassessed
WARN   register/gobd.md: no applicability file — the whole source is unassessed
WARN   register/mphg.md: no applicability file — the whole source is unassessed
WARN   register/sgb_v.md: no applicability file — the whole source is unassessed
WARN   register/sgb_x.md: no applicability file — the whole source is unassessed
WARN   register/stgb.md: no applicability file — the whole source is unassessed
WARN   register/ustg.md: no applicability file — the whole source is unassessed
-- ok: 0 stop, 14 warn
```
Kein „pack entries not assessed" für `dsgvo.md`; 15 → 14 WARN gegenüber dem Lauf vor dem Durchgang (die Zeile „register/dsgvo.md: no applicability file" ist weg).

Feldprüfung des Leads (storage), fertige Datei:
```
node /Users/lukaslue/orca/workspaces/athlenergy/ath-pz74/scripts/datenschutz/pruefe-anwendbarkeit.mjs --project /Users/lukaslue/.localgit/athlenergy-records/athlenergy/compliance --ledger /Users/lukaslue/.localgit/athlenergy-records/athlenergy/compliance/ledger.md
ok   Selbstprobe: 30 Faelle (heil still, kaputt mit genau dem erwarteten Befund)
ok   dsgvo.md: 229 Zeilen, 229 von 229 Pack-Eintraegen, 0 lokal · Klassen: binding 111, conditional 9, undetermined 88, excluded 21 · Settled-by: 88, Fragen 01 02 03 04 07 10 11 12 15 17
ok – 1 Datei(en) ohne Befund
```
Eigene Zusammensetz- und Feldprüfung (Scratchpad `zusammensetzen.mjs`, nicht im Repo): echte Fassung Ausgang 0, 229 von 229; Gegenprobe mit kaputter Fassung (`Class: erfuellt`, `undetermined` ohne `Settled-by`, `excluded` mit `Flips-on: n/a`, doppelte ID, leeres `Demands:`, `Settled-by` bei `binding`, `####`-Überschrift) Ausgang 1, jede Regel meldete ihren Befund. Der erste Gegenprobenlauf hatte `excluded` ohne `Flips-on` und die doppelte ID auf derselben ID; der doppelte Block überdeckte den Befund. Getrennt angeschlagen erst im zweiten Lauf.

### Open questions
- **17 (neu, per `ask` gemeldet, vom Lead in `ledger.md` eingetragen):** Findet die in `/consent` §4 angekündigte Nutzung anonymisierter Daten statt, wer sind die beauftragten Dritten, und worauf stützt sich die Anonymisierung? Auf Anweisung des Leads eingearbeitet: A21-06 → `Frage 17` (das Recht nach Art. 21 Abs. 6 hängt nur daran, ob die Verarbeitung stattfindet); A09-11 → `Fragen 02 und 17`; A06-07 → `Fragen 15 und 17`; A28-16 → `Fragen 01 und 17`. A05-02 und A13-13 sind `binding` ohne `Settled-by:`; dort nennt `Scope:` jetzt Frage 17. Danach `verify` und beide Feldprüfungen erneut gelaufen (Ausgaben oben).
- Keine weitere neue Frage: Region, Backups und Ruhezustandsverschlüsselung bei Supabase/Vercel sind Tatsachen, die HG feststellt (A32-02, A32-04; Drittland unter Frage 12), keine Fragen an die Beratung.

### Register defects
- Möglich fehlende Pflicht, **nicht am Korpus geprüft**: Art. 13(1) Einleitungssatz (Zeitpunkt der Information „at the time when personal data are obtained"). Das Register führt für Art. 13 nur die Buchstaben, für Art. 14 dagegen den Zeitpunkt (A14-14). Vorschlag an das Pack, die Fundstelle prüft der Pack-Betreuer.
- Sonst: keine. Die Reihenfolge im Register (A07/A08/A10/A11 nach A22) ist eine Eigenheit, kein Fehler; die Datei folgt ihr.

### Mapping und Probes
Keine geschrieben. Gründe: Die vorhandenen Proben (`scripts/datenschutz/pruefe.mjs`, `scripts/sicherheit/angriffe.mjs`) tragen die RLS-Zeilen (A05-06, A25-03, A32-03). Für andere bindende Zeilen fehlt ein beobachtendes Mittel; die naheliegenden Kandidaten für einen späteren Durchgang sind: Fremdschlüssel auf `profiles` ohne `on delete cascade` (A17-01, Katalogabfrage), eine Probe „kein Export nach Widerruf" (A07-03, A17-02), `anon` über alle Funktionen (A25-03).

### Sensitive-data concerns
Beobachtungen beim Benennen der Teile, kein Urteil über Erfüllung. Zur Weitergabe an critical:
- `/consent` bündelt Nutzungsbedingungen, Haftungsausschluss und eine als Einwilligung formulierte statistische Nutzung (§4, „Rücknahme … ausgeschlossen") unter einem Haken; ohne ihn ist die App gesperrt (`src/app/page.tsx`, `lib/auth.ts`). Betrifft A07-02, A07-06, A13-09, Befund E des VBG-Prüfberichts. Für Athleten wird nur `profiles.consent_accepted_at` gespeichert, keine Fassung.
- `vbg_export_log` zählt nur `player_count` je Team und Halbjahr; wer in welchem Export war, ist nicht festgehalten (A15-04, A19-01).
- Es gibt keinen Weg für Athleten zu Auskunft, Kopie, Einschränkung oder Löschung; löschen kann nur ein Admin das ganze Konto (A12-02, A15-11, A18-01, A17-04).
- `report_snapshots.payload` (jsonb) hängt an der Mannschaft, nicht an der Person, und überlebt eine Kontolöschung. Laut `grep` schreibt heute kein Code in die Tabelle (A17-01).
- `load_entries.upload_id` ist `on delete set null`: Mit dem Upload geht die Herkunft importierter Werte verloren (A14-12).
- Bekannt und nicht neu: Athletiktrainer lesen und schreiben die Akte (`can_treat_player`), Trainer lesen `injuries` (B-114), die Zyklus-Ampel in der Akte ist ohne Freigabe sichtbar (Frage 08).

Blocked tool calls: none


## Compliance applicability — register/bdsg.md
Pack: compliance-eu-de 1.0.0-rc.1 — register SHA-256 43252cb827cf55b0
Rows written: 75 (75 neu, davon 7 aus dem Altbestand neu bewertet; 0 neu bewertet nach Registeränderung, 0 unverändert)
Class distribution: binding 9 · conditional 17 · undetermined 36 · excluded 13 · binding-not-built 0 · watch 0 (gezählt von `pruefe-anwendbarkeit.mjs`; 9 + 17 + 36 + 13 = 75)

Datei: `/Users/lukaslue/.localgit/athlenergy-records/athlenergy/compliance/applicability/bdsg.md` (im Records-Repo ungetrackt, `?? athlenergy/compliance/applicability/bdsg.md`; der Commit ist Sache des Leads). Kopf zuletzt gesetzt, `Register-SHA-256` mit `shasum -a 256` über das Pack-Register gerechnet. Der Entwurf liegt noch im Scratch (`entwurf/bdsg.md` + `entwurf/teil2.md`, `voll/bdsg.md` = Kopie der fertigen Datei).

### Was ich getan habe
- Skills geladen: `team:compliance`, `athlenergy-compliance`, `compliance-eu-de:pack`, `datenschutz`, `team:conventions`. Gelesen: Plan ath-pz7.4 (mit den Änderungen nach der Planprüfung), `planpruefung-1.md`, `method/applicability.md`, `method/register-shape.md`, Pack-Register `register/bdsg.md` (alle 75 Einträge), `altbestand/register/bdsg.md` (7), Records-`README.md`, `ledger.md`, die DSGVO-Anwendbarkeit (Kopf, A05–A09, A15–A18, A32, A35–A38 und Stichproben), den VBG-Prüfbericht.
- Den Korpus `corpus/de_health_social/BDSG/BDSG.pdf` mit `compliance-pack text` extrahiert und dort § 1, § 2, § 6, §§ 22–29, §§ 32–42 und § 45 im Wortlaut gelesen, nicht nur die Zitate.
- Am Code (nur lesend, Worktree `ath-pz74-dsgvo`) geprüft, dass jede in `Demands:` genannte Tabelle, Spalte, Funktion, Policy und Route existiert: unter anderem `akte_access_log`, `cycle_access_log` (+ Policy `cycle_access_log_player`, 0086), `vbg_export_log` (Spalte heißt `actor_id`, nicht `created_by`: im Entwurf korrigiert), `consent_records`, `vbg_controller_settings.dpo_contact`/`transmission_route`, `profiles.vbg_code`, `access_until`, `clubs`, `staff_teams`, `staff_clubs`, die Helfer `can_view_player`, `can_coach_player`, `can_treat_player`, `cycle_can_see`, `coaches_team`, `is_strict_admin`, die Routen `/consent`, `/consent/physio`, die Exporte `admin/progress/vbg/export-actions.ts`, `admin/monitoring/export-actions.ts`, `admin/progress/export-actions.ts`, `AcwrExportButton`, `lib/analytics/reportPdf`, `deleteAccount`/`kontoLoeschen`. Nicht geprüft, ob eine Pflicht erfüllt ist.
- In zwei Teilen geschrieben (37 + 38 Zeilen), zuerst als Entwurf im Scratch, Kopf zuletzt, dann nach `applicability/bdsg.md` übertragen.

### Die 7 Einträge aus dem Altbestand
Alle 7 sind wieder `undetermined`, keiner ist weggefallen, keiner wurde als geklärt übernommen: BDSG-022-02 (Fragen 02, 07), -022-05, -022-07, -022-10 (je Frage 02), -026-03, -026-07 (je Frage 03), -038-02 (jetzt Fragen 10, 11 **und 17**: `/consent` §4 kündigt an, anonymisierte Daten „weiterzugeben"; ob das eine geschäftsmäßige anonymisierte Übermittlung nach § 38 Abs. 1 Satz 2 ist, hängt an Frage 17). Die `Demands:` nennen jetzt die heutigen Tabellen und Policies; der alte Hinweis „Gibt es angestellte Spieler?" ohne Nummer steht jetzt unter Frage 03.

### Anwendungsbereich, aus dem Text entschieden
- **Teil 2** gilt für nichtöffentliche Stellen (§ 1 Abs. 1 Satz 2, § 2 Abs. 4). Bei jeder Antwort auf Frage 01 ist der Verantwortliche privat (wie DSGVO-A06-05). Zeilen nur für öffentliche Stellen sind `excluded` mit Auslöser.
- **Teil 3** (§§ 45–84) hat im Register keinen Eintrag (Reading notes: nicht extrahiert). Nach § 45 Satz 1 gilt er für „die für die Verhütung, Ermittlung, Aufdeckung, Verfolgung oder Ahndung von Straftaten oder Ordnungswidrigkeiten zuständigen öffentlichen Stellen", nach § 45 Satz 5 auch für deren Auftragsverarbeiter. Keiner der möglichen Verantwortlichen ist eine solche Stelle, und athlenergy verarbeitet nicht in deren Auftrag: **Teil 3 bindet athlenergy nicht.** Auslöser, im Kopfabschnitt der Datei festgehalten: athlenergy verarbeitet für eine Polizei- oder Ordnungsbehörde. Keine lokale Zeile geschrieben (der Brief verlangt keine).
- Aus dem Wortlaut entschieden: BDSG-032-05/-06 `excluded`, weil § 32 Abs. 2 Satz 3 die Ersatzmaßnahmen für Nr. 4 und 5 ausschließt und Nr. 1 bis 3 athlenergy nicht erreichen; § 33 Abs. 2 kennt diese Ausnahme nicht, daher BDSG-033-03 `conditional`.
- Als Rechtsfrage offen gelassen, nicht entschieden: ob § 35 Abs. 2 und 3 mit ihrem Verweis „entsprechend" auf Abs. 1 auch für automatisierte Verarbeitung gelten (BDSG-035-03 bis -05, Frage 13).

### Widersprüche zur DSGVO-Datei
Keinen gefunden. Zwei Stellen, die zusammen zu lesen sind:
- DSGVO-A17-01 (binding: Löschen über Cascade auf allen Tabellen) gegen BDSG-035-03 (undetermined: unter Umständen einschränken statt löschen). Kein Widerspruch, solange Frage 13 offen ist; danach bekommt der Löschweg eventuell einen Prüfschritt.
- Wie weit die Kopie nach DSGVO-A15-11 reicht, hängt an BDSG-034-03 (binding): Für `akte_access_log`, `vbg_export_log`, `cycle_access_log` und die Backups ist festzulegen, ob sie ausschließlich der Datenschutzkontrolle dienen.

### Gate output
```
compliance-eu-de 1.0.0-rc.1 at /Users/lukaslue/.claude/plugins/cache/claude-team/compliance-eu-de/1.0.0-rc.1
OK     corpus: 13 shipped files match corpus/SHA256SUMS
WARN   corpus/bsi/BSI TR-03161/BSI-TR-03161-1.pdf: fetch-only source not supplied; quotes from it stay UNVERIFIED (see sources.md)
WARN   corpus/bsi/BSI TR-03161/BSI-TR-03161-2.pdf: fetch-only source not supplied; quotes from it stay UNVERIFIED (see sources.md)
WARN   corpus/bsi/BSI TR-03161/BSI-TR-03161-3.pdf: fetch-only source not supplied; quotes from it stay UNVERIFIED (see sources.md)
WARN   corpus/de_tax_accounting/Praxisleitfaden/34231-w_GoBD-Praxisleitfaden_2.2.pdf: fetch-only source not supplied; quotes from it stay UNVERIFIED (see sources.md)
OK     register/bdsg.md: 75 entries, 75 found, 0 missing
OK     register/dsgvo.md: 229 entries, 229 found, 0 missing
OK     register/ehds.md: 32 entries, 32 found, 0 missing
WARN   register/exclusions.md: 6 entries, 3 found, 0 missing, 3 unverified (source absent)   ([a] 2  [b] 1)
OK     register/gobd.md: 121 entries, 121 found, 0 missing   ([a] 109  [b] 12)
OK     register/mphg.md: 11 entries, 11 found, 0 missing   ([a] 7  [b] 4)
OK     register/sgb_v.md: 34 entries, 34 found, 0 missing
OK     register/sgb_x.md: 14 entries, 14 found, 0 missing
OK     register/stgb.md: 15 entries, 15 found, 0 missing
OK     register/ustg.md: 42 entries, 42 found, 0 missing
OK     applicability/bdsg.md: 75 rows join the pack
OK     applicability/dsgvo.md: 229 rows join the pack
WARN   register/ehds.md: no applicability file — the whole source is unassessed
WARN   register/exclusions.md: no applicability file — the whole source is unassessed
WARN   register/gobd.md: no applicability file — the whole source is unassessed
WARN   register/mphg.md: no applicability file — the whole source is unassessed
WARN   register/sgb_v.md: no applicability file — the whole source is unassessed
WARN   register/sgb_x.md: no applicability file — the whole source is unassessed
WARN   register/stgb.md: no applicability file — the whole source is unassessed
WARN   register/ustg.md: no applicability file — the whole source is unassessed
-- ok: 0 stop, 13 warn
```
Für `applicability/bdsg.md`: kein STOP, kein WARN „not assessed"; `75 rows join the pack` = 75 Register-Einträge.

Feldprüfung gegen das echte `ledger.md`, `node /Users/lukaslue/orca/workspaces/athlenergy/ath-pz74/scripts/datenschutz/pruefe-anwendbarkeit.mjs --project /Users/lukaslue/.localgit/athlenergy-records/athlenergy/compliance`, Ausgang 1:
```
ok   Selbstprobe: 30 Faelle (heil still, kaputt mit genau dem erwarteten Befund)
FAIL bdsg.md BDSG-026-01: Frage 18 steht nicht in ledger.md
FAIL bdsg.md BDSG-026-09: Frage 18 steht nicht in ledger.md
FAIL bdsg.md BDSG-026-10: Frage 18 steht nicht in ledger.md
ROT  bdsg.md: 75 Zeilen, 75 von 75 Pack-Eintraegen, 0 lokal · Klassen: binding 9, conditional 17, undetermined 36, excluded 13 · Settled-by: 36, Fragen 02 03 07 10 11 13 17 18
ok   dsgvo.md: 229 Zeilen, 229 von 229 Pack-Eintraegen, 0 lokal · Klassen: binding 111, conditional 9, undetermined 88, excluded 21 · Settled-by: 88, Fragen 01 02 03 04 07 10 11 12 15 17
3 Befunde
```
Rot ist sie **nur**, weil die neue Frage 18 (unten) noch nicht im Ledger steht; der Brief legt das Eintragen beim Lead. Zum Beleg derselbe Lauf gegen eine Scratch-Kopie des Ledgers mit Frage 18 angehängt (`--ledger /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz74-dsgvo/compliance/ledger-mit-18.md`), Ausgang 0:
```
ok   Selbstprobe: 30 Faelle (heil still, kaputt mit genau dem erwarteten Befund)
ok   bdsg.md: 75 Zeilen, 75 von 75 Pack-Eintraegen, 0 lokal · Klassen: binding 9, conditional 17, undetermined 36, excluded 13 · Settled-by: 36, Fragen 02 03 07 10 11 13 17 18
ok   dsgvo.md: 229 Zeilen, 229 von 229 Pack-Eintraegen, 0 lokal · Klassen: binding 111, conditional 9, undetermined 88, excluded 21 · Settled-by: 88, Fragen 01 02 03 04 07 10 11 12 15 17
ok – 2 Datei(en) ohne Befund
```
Sobald der Lead Frage 18 in `ledger.md` einträgt, muss der erste Lauf grün sein; danach bitte noch einmal laufen lassen.

Open questions:
- **18 (neu):** „Sind Trainer, Athletiktrainer, Physios und Admins Beschäftigte des Vereins oder von athlenergy im Sinne von § 26 Abs. 8 BDSG (Arbeitnehmer, arbeitnehmerähnlich, Auszubildende) oder ehrenamtlich bzw. selbstständig tätig, und regelt eine Kollektivvereinbarung (Tarifvertrag, Betriebs- oder Dienstvereinbarung) die Nutzung der App?" Warum: `akte_access_log.actor_id`, `cycle_access_log.staff_id` und `vbg_export_log.actor_id` halten fest, was ein Betreuer getan hat; ist er Beschäftigter, gilt dafür § 26 (Zweck, Frist, Leser). Frage 03 betrifft nur Spieler. Geklärt wird das durch eine Tatsache je Verein (Vertragsart der Betreuer), nicht durch Code. Genannt in BDSG-026-01, -026-09, -026-10 (Settled-by) und -026-02 (Scope).
- Gezählt: 36 Zeilen haben `Settled-by:`, und jede nennt mindestens eine Nummer. Vorkommende Nummern: 02, 03, 07, 10, 11, 13, 17, 18. Nur 18 fehlt im Ledger.

Register defects (Vorschlag an das Pack, hier nicht geändert):
- Mehrere Zitate brechen dort ab, wo die PDF-Seite umbricht oder ein Satz in Nummern übergeht, und lassen eine Bedingung weg, die zum Lesen nötig ist:
  - BDSG-027-01 beginnt mitten im Satz und lässt „Abweichend von Artikel 9 Absatz 1 … auch ohne Einwilligung" weg, also genau das, was die Vorschrift erlaubt.
  - BDSG-029-04 beginnt mit „benachrichtigen, wenn …"; es fehlt „Abweichend von der Ausnahme nach Satz 3 ist die betroffene Person nach Artikel 34 … zu".
  - BDSG-034-02/-034-03 lassen den gemeinsamen Schluss von § 34 Abs. 1 Nr. 2 weg („und die Auskunftserteilung einen unverhältnismäßigen Aufwand erfordern würde sowie eine Verarbeitung zu anderen Zwecken durch geeignete technische und organisatorische Maßnahmen ausgeschlossen ist").
  - BDSG-024-01/-024-02 lassen die Abwägung „sofern nicht die Interessen der betroffenen Person an dem Ausschluss der Verarbeitung überwiegen" weg.
  - BDSG-042-01/-042-02 enden vor den Tathandlungen und vor „gewerbsmäßig" bzw. „gegen Entgelt …".
  
  In der Anwendbarkeit habe ich jeweils aus dem Korpus gelesen und die fehlende Bedingung in `Demands:` oder `Scope:` genannt.
- § 32 Abs. 2 Satz 3 (die Ersatzmaßnahmen gelten nicht für Nr. 4 und 5) hat keinen eigenen Eintrag. Wer nur BDSG-032-05/-06 liest, übersieht ihn.
- Teil 3 und § 4 (Videoüberwachung) sind laut Reading notes nicht extrahiert. Für athlenergy ist das ohne Folge (siehe oben). Für ein Projekt mit öffentlicher Stelle wäre es eine Lücke.

Sensitive-data concerns (Hinweise für critical und den Lead, nicht von mir bewertet oder klassiert; Code nur gelesen):
1. **`cycle_access_log`:** Die Policy `cycle_access_log_player` (Migration 0086) ist `for all using (player_id = auth.uid()) with check (player_id = auth.uid())`. Vermutung aus dem SQL: Die Athletin kann eigene Zeilen des Protokolls über Zugriffe auf ihre Zyklusdaten ändern oder löschen. Ob ein Grant das verhindert, zeigt nur eine Probe auf dem lokalen Stack (storage). Ein Protokoll, das die protokollierte Person ändern kann, trägt als Nachweis nicht (BDSG-022-07, DSGVO-A05-07).
2. **`akte_access_log`** wird von Seiten und Server-Aktionen geschrieben (`physio/akte/...`, `admin/akte/...`, `akte/actions.ts`, `admin/briefing-actions.ts`), nicht von einem Trigger. `/consent/physio` Abschnitt 2 sichert Physios zu: „Jeder Zugriff auf Verletzungsakten wird protokolliert". Ungeprüft ist, ob jeder Leseweg auf `injuries`/`injury_notes`/`physio_sessions`/`anamnesis_records` eine Zeile schreibt, etwa Trainer, die `injuries` lesen (B-114), oder ein direkter PostgREST-Zugriff. Wenn nicht, stimmt eine Zusage im Text nicht (BDSG-001-03).
3. **Massenexporte ohne Protokoll:** Nur der VBG-Export schreibt eine Zeile (`vbg_export_log`). ACWR-CSV und PDF-Berichte über viele Athleten hinterlassen keine (BDSG-042-01).
4. **`/consent`** speichert für Athleten nur `profiles.consent_accepted_at`, ohne Fassung. `/consent/physio` versioniert in `consent_records`. §4 nennt keine Gesundheitsdaten ausdrücklich, obwohl die App sie verarbeitet (BDSG-026-04, -026-07).
5. **Mapping und Proben nicht geschrieben:** `mapping/` und `probes/` sind leer, wie nach dem DSGVO-Durchgang. Folgende bindende BDSG-Zeilen brauchen eine Probe, die es nicht gibt: BDSG-001-03 (schreibt jedes Öffnen einer Akte eine Zeile?), BDSG-034-03 (liest jemand die Protokolle zu einem anderen Zweck?), BDSG-042-02 (liest ein aus `staff_teams` entfernter Betreuer noch Gesundheitsdaten?). Ich habe keine Probe geschrieben, weil Proben gegen den lokalen Stack laufen und der Brief „Do not touch the database" sagt. Vorschlag: eine eigene Aufgabe für storage oder compliance.

Vorschläge für den Tracker (der Lead entscheidet, ich schreibe nichts in Beads): Punkte 1 bis 3 oben als Befund-Beads mit Probe, `source:compliance-audit`. Frage 18 ins Ledger.

Leftovers: Im Scratch liegen von mir `bdsg-korpus.txt` (Korpustext), `entwurf/bdsg.md`, `entwurf/teil2.md`, `voll/bdsg.md`, `ledger-mit-18.md` (nur für den Beleglauf, **nicht** das echte Ledger). Nichts gelöscht (kein `rm` laut Brief). Worktree unverändert (`git status --short` leer). Das echte `ledger.md`, `README.md` und `applicability/dsgvo.md` habe ich nicht angefasst.

Blocked tool calls: none
