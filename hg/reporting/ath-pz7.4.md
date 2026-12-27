# Report — ath-pz7.4

Plan: `hg/implementation_plan/ath-pz7.4.md`. Planprüfung: `evidence/ath-pz7.4/planpruefung-1.md`.

### Dispatched
- critical Planprüfung, 27.12.2026: concerns (5 b, 6 h), eingearbeitet
- storage 1, 27.12.2026: fertig (App-Repo e51ae91, Entfernen 35128fb)
- compliance DSGVO, 27.12.2026: fertig, 229 von 229
- compliance BDSG, 27.12.2026: fertig, 75 von 75; Frage 18 im Ledger
- critical Diff-Prüfung Runde 1, 27.12.2026: concerns (1 b, 12 h)
- Lead: Ledger 03/17/18 neu gefasst, 19 neu, README, Skill, Team-Map (App-Repo 2de77f3)
- storage 2 (Nacharbeit), 27.12.2026: fertig, Diff vom Lead gelesen
- compliance 3 (Nacharbeit), 27.12.2026: fertig, 35 Zeilen, keine Klasse geändert; Gate und Feldprüfung vom Lead nachgelaufen
- critical Runde 2 und docs, 27.12.2026: gestartet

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


### Review

## Critical review — ath-pz7.4
Reviewing: diff at 35128fb (App-Repo, `a58282d..35128fb`) und 578b0cb (Records-Repo, `900290e..578b0cb -- athlenergy/compliance`), depth standard, round 1
Verdict: concerns

Kurz zu den fünf Punkten der Liste:
1. **Umzug:** in Ordnung. `altbestand/` ist vollständig und byte-gleich (12 von 12 Blobs gleich). Außer den bekannten Stellen gibt es keinen toten Verweis.
2. **`pruefe-anwendbarkeit.mjs`:** Die geprüften Regeln greifen. Zwei Kopfregeln lassen sich ausbauen, ohne dass die Selbstprobe es bemerkt (Mutation, F7). Ein grünes Ergebnis kann falsch sein, wenn eine Frage im Ledger schon beantwortet ist. **`pruefe.mjs --bericht`:** In keiner geprüften Form landet ein Bericht im App-Repo. Es bleiben nur Randfälle (F13).
3. **Skills und Profil:** Alle Befehle und Pfade gibt es. Eine alte Regel steht jetzt im Widerspruch zum Pack, die Team-Map nennt die neue Prüfung nicht (F12).
4. **Anwendbarkeit:** Die 7 Zeilen von `unklar` nach `binding` sind zulässig. Sie entscheiden Frage 02 nicht, denn der Auslöser ist eine Tatsache im Code: Der VBG-Weg baut auf Einwilligung. Die Ausschlüsse (21 + 13) und der Satz zu Teil 3 BDSG tragen. Ein sachlicher Fehler kann im Audit als erfüllt durchgehen (F1). Eine alte Tatsachenfrage ist verloren gegangen (F2).
5. **Fragen 17 und 18:** So kann HG sie noch nicht an die Beratung geben (F3).
6. **Beobachtungen (a) bis (c):** Alle drei sind aus dem Quelltext bestätigt (F8, F10, F11), (a) zusätzlich mit einem Nebenbefund (F9).

Findings:
  - `athlenergy/compliance/applicability/dsgvo.md:1511-1518` (DSGVO-A33-04), `:1542-1549` (DSGVO-A33-08), `applicability/bdsg.md:284-298` (BDSG-026-01), `:300-309` (BDSG-026-02), `:396-406` (BDSG-026-10) — **Problem:** Diese Zeilen behandeln `cycle_access_log` als Protokoll der Zugriffe auf Zyklusdaten bzw. als Protokoll dessen, „was ein Betreuer getan hat“:
    - A33-04: „Protokolle (`akte_access_log`, `cycle_access_log`) zeigen Zugriffe auf Akte und Zyklus“;
    - BDSG-026-01: „`cycle_access_log.staff_id` halten fest, was ein Betreuer getan hat“;
    - BDSG-026-02: Auswertung von `cycle_access_log`, um „unbefugtes Lesen nachzuweisen“.

    Laut Quelle ist die Tabelle aber ein „Audit-Log der Freigabe-Änderungen“ (`supabase/migrations/0086_cycle_access.sql:34-42`). `action` ist nur `grant | revoke | auto_revoke` (0133:93-94). `staff_id` ist die Person, *der* freigegeben wird, nicht die, die handelt. Geschrieben wird die Zeile von der Athletin selbst (`src/app/training/zyklus/actions.ts:84-90`) oder vom Trigger (0133:109). Kein Code schreibt eine Zeile, wenn ein Betreuer Zyklusdaten **liest**; `grep -rn cycle_access_log src` findet nur dieses eine Insert.
    · **Trigger:** Das erste Audit wertet A33-04 gegen `Demands:` und schreibt ein Leseprotokoll gut, das es nicht gibt. BDSG-026-02 beschreibt einen Nachweis, der mit dieser Tabelle unmöglich ist.
    · **Fix:** In diesen fünf Zeilen sagen, dass `cycle_access_log` nur Freigaben und Entzüge festhält. Lesezugriffe auf Zyklusdaten haben kein Protokoll; das als Lücke benennen.
    · Owner: compliance · Class: b — das Compliance-Audit (Profil § Compliance, `audit-<date>.md`) baut auf `Demands:` auf und würde einen nicht vorhandenen Kontrollmechanismus als vorhanden werten. · In diff: yes

  - `athlenergy/compliance/ledger.md:18` (Frage 03), `applicability/bdsg.md:298, 325, 336, 349, 374, 382, 406`, `applicability/dsgvo.md:220` — **Problem:** Ein alter Eintrag ist ohne Grund verloren gegangen.
    - Altes BDSG-026-03 (`altbestand/register/bdsg.md:59-60`): „Frage 03 … und: Gibt es in den Vereinen angestellte Spieler?“
    - Der BDSG-Bericht sagt: „der alte Hinweis … steht jetzt unter Frage 03“. Frage 03 lautet im Ledger aber unverändert „Freiwilligkeit bei angestellten Spielern?“. Sie setzt angestellte Spieler voraus und fragt nicht nach ihnen.
    - BDSG-026-01 und -026-03 bis -026-08 sowie DSGVO-A09-03 hängen aber zuerst an genau dieser Tatsache. Ihr `Settled-by: Frage 03` nennt also keine Frage, deren Antwort die Zeile klärt.

    · **Trigger:** Die Beratung beantwortet Frage 03 (Freiwilligkeit). Die Zeilen bleiben trotzdem offen, weil niemand gefragt hat, ob es angestellte Spieler gibt.
    · **Fix:** Frage 03 im Ledger um die Tatsachenfrage erweitern oder diese als eigene Nummer anlegen und in `Settled-by:` nennen.
    · Owner: Lead (Ledger) + compliance · Class: h — Wortlaut im Records-Repo, niemand erreicht damit heute einen Fehler. · In diff: yes

  - `athlenergy/compliance/ledger.md:32-33` (Fragen 17, 18) — **Problem:** So kann HG die Fragen nicht an die Beratung geben.
    - **Frage 17** verweist auf `/consent` Abschnitt 4, ohne den Wortlaut beizulegen; die Beratung hat die App nicht. Sie mischt außerdem zwei Tatsachen für HG (findet es statt, wer sind die Dritten) mit einer Rechtsfrage (Grundlage der Anonymisierung).
    - **Frage 18** hat im Ledger das „des Vereins oder von athlenergy“ aus dem Bericht verloren: Beschäftigte *wessen*? Sie ist eine Tatsachenfrage je Verein, steht aber unter „Offene Fragen an die Beratung“. Der eigentliche Rechtsteil fehlt: Sind Übungsleiter mit Aufwandsentschädigung „arbeitnehmerähnliche Personen“ (§ 26 Abs. 8 Nr. 6, im Korpus gelesen, `bdsg.txt` Z. 1449)?
    - Ob § 26 Abs. 1 BDSG nach EuGH C-34/21 überhaupt noch anwendbar ist, gehört als Frage dazu (ungeprüft, nicht im Korpus).
    - BDSG-026-09 (`bdsg.md:384-394`) betrifft Spieler- **und** Betreuerdaten. Sein `Settled-by: Frage 18` fragt nach einer Kollektivvereinbarung nur für Betreuer.

    · **Trigger:** HG reicht 17 und 18 so weiter. Die Beratung kann 17 nicht ohne den Text und 18 nicht ohne Arbeitgeber beantworten; die Tatsachenteile beantwortet sie gar nicht.
    · **Fix:** Wortlaut von §4 an 17 hängen. 17 und 18 je in einen Teil „Tatsache (HG/Verein)“ und einen Teil „Rechtsfrage“ teilen. In 18 „Beschäftigte des Vereins oder von athlenergy“ ergänzen und die Spieler in den Teil zur Kollektivvereinbarung aufnehmen.
    · Owner: Lead (Ledger) · Class: h — Wortlaut, nichts Erreichbares. · In diff: yes

  - `applicability/dsgvo.md:1014-1026` (DSGVO-A08-01), `:1102-1113`, `:1383-1389` (A30-12), `:1583-1589` (A35-02), `:1850-1855` (A39-03), `:184-197` (A09-01) — **Problem:** Begründungen widersprechen sich, und `Settled-by:` ist enger als `Scope:`.
    - **A08-01:** `Scope:` sagt „Ob überhaupt eine Verarbeitung auf Art. 6 Abs. 1 lit. a steht, ist Frage 02“. A06-01 (binding) und die 7 umgestuften Zeilen stellen aber fest, dass es solche Verarbeitung heute gibt (VBG, §4). Die Klasse `undetermined` (Frage 04: „directly to a child“, Prüftiefe) hält; nur der Satz widerspricht der eigenen Datei.
    - **A30-12, A35-02, A39-03:** Der `Scope:` nennt zwei Fragen, `Settled-by:` nur eine.
    - **A09-01:** `Scope:` schickt „Gehören Leistungstests und Körpergewicht zu den Gesundheitsdaten?“ an Frage 02 („Rechtsgrundlage“). Das ist eine Frage der Einordnung, keine der Grundlage.

    · **Trigger:** Beantwortet die Beratung nur die erste Frage, scheint die Zeile geklärt, obwohl sie es nicht ist.
    · **Fix:** Satz in A08-01 richtigstellen. `Settled-by:` auf alle im `Scope:` genannten Fragen erweitern. Für die Einordnung von Leistungs- und Körperdaten eine Frage anlegen.
    · Owner: compliance · Class: h — Wortlaut, keine falsche Klasse. · In diff: yes

  - `applicability/dsgvo.md:1000-1012` (DSGVO-A07-06), `:948-951` (A07-01) — **Problem:**
    - **A07-06:** Die alte Zeile war `unklar` wegen **Frage 03** (`altbestand/register/dsgvo.md:84`). Die Begründung für die Umstufung (Bericht, „Auslöser Einwilligung erfüllt“) behandelt nur Frage 02.
    - Außerdem macht `Demands:` aus Art. 7(4) ein Verbot („Keine Funktion … ist an eine Einwilligung geknüpft“). Das Zitat ist eine Abwägungsregel („utmost account shall be taken“). Ob der gebündelte Haken auf `/consent` die Einwilligung unwirksam macht, ist eine Rechtsfrage (Frage 05). Die Klasse `binding` trägt; der Satz entscheidet die Frage aber vorweg.
    - **A07-01:** `Scope:` sagt „Die App verarbeitet heute **nachweislich** auf Einwilligung“. Belegt ist nur der Code. Ob der VBG-Export im echten Betrieb läuft, ist eine Aussage über die echte Datenbank (Profil: als Vermutung kennzeichnen).

    · **Trigger:** Ein Audit wertet die Bündelung als feststehenden Verstoß, obwohl Frage 05 offen ist.
    · **Fix:** Demands von A07-06 als „ist an … geknüpft: festgehalten, warum die Einwilligung trotzdem freiwillig ist (Frage 05; bei Angestellten Frage 03)“. In A07-01 „nachweislich“ durch „laut Code“ ersetzen.
    · Owner: compliance · Class: h — Wortlaut, Klasse bleibt. · In diff: yes

  - `applicability/bdsg.md:815-839` (BDSG-042-01/-02), `:58-72` (BDSG-001-03) — **Problem:** `Demands:`, die das Zitat nicht trägt.
    - § 42 ist eine Strafvorschrift gegen Personen. Die Pflichten „Massenexporte protokolliert“ und „Abzug nachweisbar“ ergeben sich daraus nicht, sondern höchstens aus DSGVO Art. 5(2) und 32.
    - § 1 Abs. 2 Satz 3 lässt „Berufs- oder besondere Amtsgeheimnisse, die nicht auf gesetzlichen Vorschriften beruhen“ unberührt. Daraus macht BDSG-001-03 die Pflicht, die Zusagen der App-Bedingungen auf `/consent/physio` einzuhalten. Eine Vertraulichkeitszusage in Nutzungsbedingungen als „Berufsgeheimnis“ zu behandeln, ist eine nicht gekennzeichnete Rechtsauffassung.

    · **Trigger:** Das Audit meldet hier Lücken gegen Vorschriften, die diese Pflichten nicht enthalten (zu streng, kein falsches Bestanden).
    · **Fix:** Diese `Demands:` an DSGVO-A05-07/-A32-* hängen. BDSG-042-* auf „keine eigene Pflicht über DSGVO-A32 hinaus“ setzen, BDSG-001-03 auf das, was § 1 Abs. 2 Satz 3 sagt.
    · Owner: compliance · Class: h — die Anforderung ist zu streng, nicht zu schwach. · In diff: yes

  - `scripts/datenschutz/pruefe-anwendbarkeit.mjs:117`, `:205`, `:64-71` — **Problem:** Prüfwerkzeug ohne Zähne an zwei Stellen und ein Grün, das falsch sein kann.
    - **Zwei Regeln ohne Selbstprobefall:** „Kopffeld doppelt“ (:117) und „Register-SHA-256 nach Zeile 31“ (:205). Ausgeschaltet bleibt die Selbstprobe grün (Mutation, siehe Evidence).
    - **Falsches Grün:** `ledgerNummern` liest jede Zeile `| NN |` und nicht die Spalte `Stand`. Ist eine Frage im Ledger beantwortet, bleiben alle Zeilen mit diesem `Settled-by:` grün, und keine wird neu bewertet.
    - **Schon von storage genannt, nicht geschlossen:** Fehlt im `--project`-Lauf eine ganze Datei, wird sie nicht gemeldet. `--datei` ohne `--ledger` endet mit 0.

    · **Trigger:**
      - Jemand verschiebt den Kopf hinter Zeile 31 oder doppelt ein Kopffeld und entfernt dabei die Regel: Niemand merkt es.
      - Frage 02 wird im Ledger „beantwortet“: 17 DSGVO- und 14 BDSG-Zeilen bleiben grün `undetermined` (Zahlen aus der Verteilung im Bericht, nicht nachgezählt).
    · **Fix:**
      - zwei Fälle in `selbstprobe()`;
      - `ledgerNummern` liefert Nummer und Stand; ein `Settled-by:` auf eine nicht offene Frage ist ein Befund (oder wenigstens ein Hinweis);
      - in `--project` jede Pack-Registerdatei mit Anwendbarkeit vergleichen (`dsgvo.md`/`bdsg.md` fehlt → rot).
    · Owner: storage · Class: h — Werkzeug könnte stärker sein, nichts Erreichbares. · In diff: yes

  - `supabase/migrations/0086_cycle_access.sql:46-49` (Beobachtung a) — **Problem:** bestätigt aus dem Quelltext.
    - `cycle_access_log_player` ist `for all using (player_id = auth.uid()) with check (player_id = auth.uid())`. Keine spätere Migration ersetzt die Policy; 0133 ändert nur den Check von `action` (Z. 92-94).
    - In `supabase/migrations` gibt es kein `revoke` auf eine Tabelle außer `profiles` (grep über alle `revoke|grant`). Die Tabelle entstand unter den alten Standardrechten (Skill `migration` §3, `supabase/config.toml:28` `auto_expose_new_tables = true`). `authenticated` hat also `update` und `delete`.
    - Folge: Die Athletin kann über PostgREST mit ihrem Login eigene Zeilen ändern und löschen, auch die `auto_revoke`-Zeilen des Triggers. Sie kann auch erfundene `grant`/`revoke`-Zeilen mit beliebiger `staff_id` einfügen.
    - Die App schreibt die Zeile selbst mit dem Nutzer-Client der Athletin (`training/zyklus/actions.ts:84`). Ein reines `insert` mit Check reicht dafür.
    - Achtung: Die Tabelle protokolliert Freigaben, keine Lesezugriffe (siehe F1).

    · **Trigger:** Athletin mit gültigem Login und dem öffentlichen Schlüssel: `PATCH`/`DELETE` bzw. `POST` auf `/rest/v1/cycle_access_log`.
    · **Fix:** Die Policy durch `for select` und `for insert with check (player_id = auth.uid() and action in ('grant','revoke'))` ersetzen und `revoke update, delete on public.cycle_access_log from anon, authenticated`. Dazu eine Probe in `angriffe.mjs`.
    · Owner: storage · Class: h — ändern kann nur die Athletin, deren eigene Freigabegeschichte es ist. Keine Daten gehen über eine Berechtigungsgrenze, und keine im Korpus wörtlich gelesene Vorschrift verlangt ein unveränderliches Protokoll. Der Beweiswert (DSGVO-A05-07) sinkt. Size S. · In diff: no
    · **Laufzeitbeleg fehlt:** Rechte müssen live belegt werden (conventions B). Ich habe keinen Stack angefasst; storage führt die Probe aus.

  - `supabase/migrations/0077_physio_foundation.sql:36`, `0091_vbg_consent.sql:64`, `0086_cycle_access.sql:38` — **Problem (outside the list):** `akte_access_log.actor_id`, `vbg_export_log.actor_id` und `cycle_access_log.staff_id` sind `on delete cascade`. Löscht ein Admin das Konto eines Betreuers (`deleteAccount`), verschwindet mit ihm die Spur, welche Akten er geöffnet und welche Exporte er gemacht hat.
    · **Trigger:** Betreuer verlässt den Verein, sein Konto wird gelöscht; danach ist nicht mehr feststellbar, wer die Akte eines Athleten gelesen hat.
    · **Fix:** `actor_id` nullable mit `on delete set null` (Name oder Rolle als Text mitschreiben) oder eine Aufbewahrungsregel. Hängt an Frage 13 und gehört in DSGVO-A17-01 als begründete Ausnahme.
    · Owner: storage (+ compliance für A17-01) · Class: h — Verlust an Beweiswert, keine Daten werden zugänglich. · In diff: no

  - `src/app/consent/physio/page.tsx:112` gegen die Lesewege (Beobachtung b) — **Problem:** Die Zusage „Jeder Zugriff auf Verletzungsakten wird protokolliert.“ stimmt nicht. Lesewege auf `injuries`, `injury_notes`, `physio_sessions`, `anamnesis_records` **ohne** Zeile in `akte_access_log`:
    1. `src/lib/startseiteBetreuerLaden.ts:21-27` `ladeOffeneVerletzungen`: `injuries` (Status, erwartete Rückkehr) der Mannschaft; aufgerufen von `/trainer` und `/physio`.
    2. `src/lib/startseiteBetreuerLaden.ts:141-149` `ladeEigeneUebergaben`: `injury_notes` (Metadaten, ohne Text).
    3. `src/app/hub/mannschaft/[teamId]/page.tsx:56-60`: `injury_notes` (ungelesene Übergaben, IDs).
    4. `src/lib/analytics/load.ts:340` (`loadPeriodSummaries`) und `:612-623` (`loadTeamAnalytics`, mit `mechanism`, `status`): `/admin/analyse` und der Team-Bericht (`admin/analyse/report-actions.ts:58`).
    5. `src/app/admin/progress/vbg/export-actions.ts:264`: `injuries` `*` über den Admin-Client. Protokolliert nur in `vbg_export_log` (Zählung), nicht in `akte_access_log`.
    6. SQL `analytics_attendance` (security definer, `0119_attendance_definer.sql:150-156`) liest `injuries` für Verletzungstage.
    7. **Direkt über PostgREST:** Jede Rolle, der die RLS Lesen erlaubt (Physio und Athletiktrainer über `can_treat_player`, Trainer auf `injuries`, B-114), liest mit ihrem Login ohne Protokoll. Protokolliert wird in Seiten und Aktionen, nicht in der Datenbank.
    8. **Wo protokolliert wird, nur „best effort“:**
       - `src/app/akte/actions.ts:19-39` verschluckt Fehler;
       - `physio/akte/[playerId]/page.tsx:58` und `admin/akte/[playerId]/page.tsx:59` prüfen das Ergebnis des Inserts nicht;
       - `admin/briefing-actions.ts:46` ebenso.

       Ein fehlgeschlagener Eintrag ist still.
    9. Eigene Daten der Athletin (`src/app/training/page.tsx:180-187`, Admin-Client; `akte/actions.ts:785, 820`): kein Eintrag. Ob „jeder Zugriff“ den eigenen meint, ist offen.

    Protokolliert sind: Akte-Seiten Physio/Admin (`physio|admin/akte/[playerId]/page.tsx`, `…/verletzung/[injuryId]/page.tsx`), Kurzakte (`admin/briefing-actions.ts:46`, Lesen über `lib/briefing/load.ts:327, 468`), Schreibaktionen über `audit()`.
    · **Trigger:** Ein Physio liest `injuries` direkt per REST, oder ein Trainer öffnet `/admin/analyse`: keine Zeile.
    · **Fix:** Entweder ein Protokoll in der Datenbank (nur Schreiben ist mit Triggern sicher abbildbar; Lesen nur über eine `security definer`-Lesefunktion statt direkter Tabellenrechte) oder die Zusage in einer neuen Fassung (`physio-v2`) auf das beschränken, was protokolliert wird. HG entscheidet.
    · Owner: Lead/HG (Text), storage (Datenbank) · Class: h — die Zusage richtet sich an Physios über das Protokollieren *ihrer* Zugriffe. Eine fehlende Zeile öffnet niemandem Daten. § 22 Abs. 2 Nr. 2 BDSG verlangt nur Nachweis über „eingegeben, verändert oder entfernt“, nicht über Lesen (Korpus `bdsg.txt` Z. 1237-1238), und gilt nur, wenn § 22 die Grundlage ist (Frage 02). Trotzdem ein unwahrer Satz in einer versionierten Zustimmung (`consent_records`, `physio-v1`): als Sensitive-data concern an HG. · In diff: no

  - `src/app/admin/monitoring/export-actions.ts:25-80`, `src/app/admin/analyse/report-actions.ts:58-90`, `src/app/admin/progress/export-actions.ts:26` (Beobachtung c) — **Problem:** bestätigt.
    - Keiner der drei Wege schreibt eine Zeile:
      - ACWR-CSV: alle sichtbaren aktiven Spieler, 365 Tage, Name, Minuten, RPE, Last, ACWR;
      - Team-Bericht: lädt über `loadTeamAnalytics` auch `injuries.mechanism`/`status` und Diagnostik; ob diese Felder im PDF stehen, habe ich nicht geprüft;
      - Fortschritts-Export.
    - Nur der VBG-Export protokolliert (`admin/progress/vbg/export-actions.ts:568`, `vbg_export_log`, nur Zählung je Mannschaft und Halbjahr).

    · **Trigger:** Ein Trainer lädt die ACWR-CSV über den ganzen sichtbaren Kader; nichts hält fest, wer wann was exportiert hat.
    · **Fix:** Ein gemeinsames Exportprotokoll (wer, wann, welcher Export, welche Mannschaft, wie viele Personen) für alle Exportaktionen, wenn HG es will.
    · Owner: backend (Aktionen) + storage (Tabelle) · Class: h — keine im Korpus wörtlich gelesene Vorschrift verlangt ein Exportprotokoll; BDSG § 42 bestraft den, der Daten abzieht. Ob RPE und Last Gesundheitsdaten sind, ist offen (`briefing-actions.ts:59` sagt nein, DSGVO-A09-01 lässt es offen). · In diff: no

  - `.claude/skills/datenschutz/SKILL.md:54-58`, `team/profile.md:30` (Team-Map compliance), `.claude/skills/athlenergy-compliance/SKILL.md:20`, `athlenergy/compliance/README.md:10, 31`, `ledger.md:8` — **Problem:**
    - **(i) Eine Regel widerspricht jetzt dem Pack.** „Das Register ändert nur, wer das Gesetz oder die Übertragung korrigiert … entscheidet HG je Quelle, ob neu übertragen wird“: Das Register gehört jetzt dem Pack, und ein Projekt ändert es nie (Skill `compliance-eu-de:pack`, „Rules that do not bend“). „Zitate nur über `compliance-pack quotes`“: `quotes` prüft Zitate, es liefert keine (Text kommt aus `compliance-pack text`).
    - **(ii)** Die Team-Map-Zeile compliance nennt `node scripts/datenschutz/pruefe-anwendbarkeit.mjs` nicht als Prüfung. Laut `athlenergy-compliance` gehört er aber zum Gate.
    - **(iii)** `../athlenergy-records/…` in diesen Befehlen gibt es nur vom Hauptcheckout aus. Unter `/Users/lukaslue/orca/workspaces/athlenergy/` gibt es keinen solchen Ordner (`ls`). Das war vorher schon so; die Skripte enden laut mit 2.
    - **(iv)** Records-README Z. 10 nennt die Felder deutsch („Kippt-bei, Geklärt-durch“; die Feldprüfung weist `Geklärt-durch` zurück). Z. 31 sagt noch „Noch keine Anwendbarkeit nach dem Pack geschrieben“, und die Ledger-Zeile 2026-12-23 ist noch „offen“.

    · **Trigger:** Ein Worker folgt (i) und will das Register oder den Korpus „neu übertragen“, oder er hält sich an die Team-Map und lässt die Feldprüfung weg.
    · **Fix:**
      - (i) auf „Register und Korpus ändert nur der Pack; Fehler ins Ledger, HG meldet sie dem Pack“ umschreiben;
      - (ii) die Prüfung in die Team-Map aufnehmen;
      - (iv) im Doku-Durchgang nachziehen.
    · Owner: Lead (Skills, Profil, Records) · Class: h — Wortlaut, keine erreichbare Folge. · In diff: yes ((i) zum Teil, (ii)), (iv) no

  - `scripts/datenschutz/pruefe.mjs:66-85` — **Problem:** Kann ein Bericht noch im App-Repo landen? In keiner geprüften Form. Es bleiben Randfälle:
    - `--bericht=<ordner>` (mit `=`) wird still ignoriert (`indexOf` sucht genau `--bericht`). Der Lauf misst, schreibt nichts und warnt nicht. Das war vorher genauso.
    - Ein zweiter **Klon** des App-Repos (kein Worktree) hat ein anderes `--git-common-dir` und wird angenommen.
    - Eine Kopie ohne `.git` überspringt den Common-Dir-Vergleich (`eigen` = null).
    - Ein Symlink auf dem Dateinamen `<datum>-lauf.md` wird von `writeFileSync` verfolgt.

    · **Trigger:** `node scripts/datenschutz/pruefe.mjs --bericht=../athlenergy-records/hg/compliance`: kein Bericht, kein Fehler.
    · **Fix:** `--bericht=` ablehnen (Ausgang 2). Den Rest nennen, nicht bauen.
    · Owner: storage · Class: h · In diff: yes

Class closed: n/a

Evidence:
- **1 Umzug:**
  - `git ls-tree -r a58282d docs/datenschutz` gegen `git -C …/athlenergy-records ls-tree -r 578b0cb athlenergy/compliance`: alle 12 Blobs gleich (gleicher Git-Blob-Hash = byte-gleich), z. B. `register/dsgvo.md` 13e086a4…, `korpus/bdsg.pdf` 66ab554c…, `README.md` bac2288f…; `gesundheitsdaten.md` b8c4aeec… in beiden.
  - Tote Verweise: `git grep` bei 35128fb nach `datenschutz/(korpus|register|pruefungen)`, `test-datenschutz-zitate`, `anzahl.json`, `bdsg.txt`, `dsgvo-en.html`. Treffer:
    - die bekannten vier (`docs/datenschutz/README.md:82, 97, 105, 107`, `docs/befunde.md:6`, `docs/aenderungen.md:21`);
    - unveränderlich: `0133_cycle_freigabe_wechsel.sql:9`;
    - Kommentare zur Geschichte: `pruefe.mjs:50`, `pruefe-anwendbarkeit.mjs:14`;
    - `docs/fehlerarchiv.md:169` (nur append, nennt den Zitatprüfer).
  - Kein Treffer in `.github`, `.claude/hooks`, `.claude/settings.json`, `team/stateful-commands.json`, `scripts/check.mjs`, `scripts/test-hooks.mjs`, `ARCHITEKTUR.md`, `.claude/agents`.
- **2 Feldprüfung:**
  - Ganz gelesen.
  - `node scripts/datenschutz/pruefe-anwendbarkeit.mjs --project /Users/lukaslue/.localgit/athlenergy-records/athlenergy/compliance` → Ausgang 0: `bdsg.md: 75 Zeilen, 75 von 75 … binding 9, conditional 17, undetermined 36, excluded 13 · Settled-by: 36, Fragen 02 03 07 10 11 13 17 18`; `dsgvo.md: 229 Zeilen, 229 von 229 … binding 111, conditional 9, undetermined 88, excluded 21 · Settled-by: 88`. Das sind die Zahlen der Berichte.
  - `compliance-pack verify --project …` → `0 stop, 13 warn`, `applicability/bdsg.md: 75 rows join the pack`, `applicability/dsgvo.md: 229 rows join the pack`.
  - **Mutation** auf Kopien im Scratch (`orig.mjs` = Kopie des Skripts; je eine Regel ausgeschaltet, je ein Lauf `--selbstprobe`):
    - `mut-kopfzeilen.mjs` (Z. 205 `if (false && …)`) → `ok   Selbstprobe: 30 Faelle`, Ausgang 0;
    - `mut-kopfdoppelt.mjs` (Z. 117 entfernt) → `ok   Selbstprobe: 30 Faelle`, Ausgang 0.

    Beide Regeln haben also keinen Selbstprobefall. Die drei Mutationen von storage (Klasse, Überschrift, Vollständigkeit) habe ich nicht wiederholt.
  - **`pruefe.mjs`:** Diff gelesen (Z. 49-86 und Schluss). Die Wache läuft auf Modulebene vor der ersten Funktion `sql()`. Die Läufe von storage mit falschem `docker` nicht wiederholt (Stack und Docker nicht angefasst).
- **3 Skills und Profil:** Diff gelesen.
  - Vorhanden (`ls`): `scripts/stack-env.sh`, `src/lib/auth/teamZugang.ts`, `teamZugangServer.ts`, `docs/datenschutz/gesundheitsdaten.md`, `…/athlenergy-records/hg/compliance`, `…/compliance/altbestand/README.md`.
  - `compliance-pack verify` und die Feldprüfung laufen wie geschrieben (oben).
  - Gegen das Pack gelesen: `method/applicability.md`.
- **4 Anwendbarkeit:**
  - `bdsg.md` ganz gelesen, `dsgvo.md` ganz gelesen. Altbestand (`register/dsgvo.md`, `register/bdsg.md`, `README.md`) ganz gelesen.
  - Gegen die Zitate im Pack-Register geprüft:
    - die 7 umgestuften Zeilen A07-01, -03, -05, -06, A09-02, A13-09, A17-02 (IDs zeigen auf dieselben Absätze wie im Altbestand);
    - alle 21 DSGVO- und 13 BDSG-Ausschlüsse;
    - Stichprobe: DSGVO-A05-04, -A05-07, -A06-01, -A08-01, -A08-02, -A09-11, -A11-01, -A12-02, -A13-11, -A13-13, -A14-10, -A14-14, -A15-01, -A17-07, -A21-06, -A25-02, -A28-16, -A30-01, -A33-04, -A34-03, -A35-04, -A37-02; BDSG-001-01, -001-02, -001-03, -026-01, -026-02, -026-09, -026-10, -034-02, -034-03, -034-06, -035-03, -035-05, -042-01, -042-02 (36 Zeilen).
  - **BDSG-Korpus** per `compliance-pack text corpus/de_health_social/BDSG/BDSG.pdf` (Scratch `bdsg.txt`):
    - § 32 Abs. 2 Satz 3 (Z. 1668-1669) „Die Sätze 1 und 2 finden in den Fällen des Absatzes 1 Nummer 4 und 5 keine Anwendung“: BDSG-032-05/-06 `excluded` trägt;
    - § 45 Satz 1 (Z. 1999-2002) mit „soweit sie Daten zum Zweck der Erfüllung dieser Aufgaben verarbeiten“: die Aussage „Teil 3 bindet nicht“ trägt;
    - § 22 Abs. 2 Nr. 2 (Z. 1237-1238); § 26 Abs. 8 Nr. 6 (Z. 1449).
  - **Ergebnis zu den 7 Umstufungen:** Zulässig, solange Frage 02 offen ist. Der Auslöser des Zitats („Where processing is based on consent“) ist eine Tatsache im Code: Der VBG-Export verlangt und speichert Einwilligung. Jede Zeile hat `Flips-on: Antwort auf Frage 02 …` und nennt im `Scope:`, dass die übrigen Gesundheitsdaten an Frage 02 hängen. Ausnahmen im Wortlaut siehe Befunde A07-06/A07-01 und A08-01.
  - **Ausschlüsse:** alle 34 mit Grund und Auslöser; keiner beruht auf einer offenen Frage (A06-05/A37-01/BDSG-036-01: bei jeder Antwort auf Frage 01 privat).
  - **Kein alter Eintrag fehlt** (32 + 7 IDs da, Feldprüfung vollständig). Inhaltlich verloren ist die Tatsachenfrage aus altem BDSG-026-03 (Befund).
- **5 Ledger:** gelesen; `Settled-by:` gegen den Wortlaut der Fragen geprüft (Befunde zu 03, 17, 18).
- **6 Beobachtungen:**
  - Migrationen 0077, 0086, 0091, 0133, 0141, 0119 gelesen; `grep -rn -i "^\s*(revoke|grant) "` über alle Migrationen; `supabase/config.toml:28`; Skill `migration` §3.
  - Leser über `grep` nach Tabellennamen, `.from(...)`, `injuries!`, `selectIn(…"injuries")` in `src/`, danach die einzelnen Stellen gelesen.
  - Exportaktionen gelesen.
  - Kein Stack, keine Datenbank, keine Probe gelaufen: (a) ist aus dem Quelltext bestätigt, der Laufzeitbeleg fehlt.
- **Repo unberührt:**
  - `git status --short --untracked-files=all` → leer;
  - `git diff --exit-code` → keine Ausgabe, Ausgang 0;
  - `git -C /Users/lukaslue/.localgit/athlenergy-records status --short athlenergy/compliance` → leer;
  - HEAD `35128fb`, Records-HEAD `578b0cb`.

Not checked:
- `node scripts/check.mjs`, `npx tsc --noEmit` und `npx next build` nicht erneut gelaufen; es gilt der Lauf von storage (118 bzw. 117 Skripte).
- Keine Laufzeitprobe zu (a), weil die Datenbank einem anderen Durchgang gehört; die Probe bleibt storage.
- Ob `mechanism` im Team-PDF erscheint, nicht geprüft.
- Die übrigen rund 180 DSGVO- und 40 BDSG-Zeilen nur gelesen, nicht einzeln gegen das Pack-Zitat gelegt.
- Ob § 26 Abs. 1 BDSG nach EuGH C-34/21 anwendbar ist: ungeprüft, nicht im Korpus, nur als Frage genannt.
- Die Doku-Stellen, die der Brief ausnimmt (README, befunde, ARCHITEKTUR, aenderungen).
- Device.

Blocked tool calls: none

Zurückgelassen (von mir angelegt, im Scratch `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz74-crit/critical/`): `orig.mjs`, `mut-kopfzeilen.mjs`, `mut-kopfdoppelt.mjs`, `bdsg.txt`, dieser Bericht. Im Projekt nichts.

Vorschläge für den Tracker (Lead entscheidet):
- F1–F6, F12 (i), (ii) und F13 liegen im Diff dieser Aufgabe und werden hier behoben (Runde 1).
- Die Befunde zu `cycle_access_log` (a), `on delete cascade` der Protokolle, der Physio-Zusage (b) und den Exporten (c) als Befund-Beads, `source:compliance-audit`, Klasse h, Größe S/S/M/M.
- Die Physio-Zusage zusätzlich als Sensitive-data concern an HG.


### Findings routed
- ath-d49 (h, S) Zyklus-Freigabeprotokoll änderbar
- ath-a2a (h, S) Protokolle hängen am Konto
- ath-3uw (h, M) Zusage an Physios stimmt nicht: HG an Gate B vorlegen
- ath-rg5 (h, M) Exporte ohne Protokoll


### Nacharbeit nach Runde 1

## Storage report — ath-pz7.4 (Durchgang 2, Korrekturen nach critical Runde 1)

Did:
- **`scripts/datenschutz/pruefe-anwendbarkeit.mjs`** (vom Lead in 2de77f3 committet, jetzt geändert):
  1. **Kopfregeln mit Selbstprobefall.** Die zwei Regeln haben jetzt eigene Befundarten: `kopf-doppelt` (Kopffeld doppelt) und `kopf-spaet` (Register-SHA-256 nach Zeile 31). Bisher hießen beide `kopf`, wie auch „Kopffeld fehlt“. Mit eigener Art kann ein Fall nicht über eine andere Kopfregel grün werden. Neue Fälle „Kopffeld doppelt“ (zweites `Pack:`) und „Register-SHA-256 nach Zeile 31“ (30 Leerzeilen davor, SHA in Zeile 35).
  2. **Stand der Frage.** `ledgerNummern` liefert jetzt eine `Map` von Nummer auf Stand. Der Stand ist die letzte Zelle. Ein `\|` in einer Zelle trennt nicht. Eine Zeile mit weniger als 3 Zellen bekommt einen leeren Stand und wird dadurch rot statt still grün. Nennt ein `Settled-by:` eine Frage, deren Stand ohne `**` nicht `offen` ist, ergibt das den Befund `frage-nicht-offen` („Zeile neu bewerten“). In der Selbstprobe hat Frage 02 eine Zelle mit `**` und Semikolons und dem Stand `offen`; der Fall „heil“ verlangt, dass sie still bleibt. Frage 03 ist „beantwortet 2027-01-05“. Neue Fälle: „Frage im ledger nicht offen“ und „eine von zwei Fragen nicht offen“ (`Fragen 02 und 03`).
  3. **Fehlende Datei im `--project`-Lauf.** Neu ist `BEWERTETE_REGISTER = ["bdsg.md", "dsgvo.md"]` mit Kommentar: Die Liste wird nicht aus dem Ordner abgeleitet, weil sonst gerade die gelöschte Datei unbekannt wäre. `verify` meldet für sie nur dieselbe WARN wie für nie bewertete Register. Ein neues Register kommt im selben Commit wie seine Datei dazu. `pruefeProjekt(dateinamen)` gibt `datei-fehlt` zurück, `main()` zählt das als roten Befund. Zwei Selbstprobefälle: eine Datei fehlt (rot) und beide sind da (still), jeweils mit `README.md` daneben.
  4. **`--datei` ohne `--ledger`.** Die letzte Zeile beginnt dann mit `TEILWEISE` statt `ok` und endet auf „Fragennummern und ihr Stand NICHT gegen ledger.md geprueft (--ledger fehlt)“. Im roten Fall steht derselbe Zusatz hinter „N Befunde“. Der Ausgang bleibt 0 bzw. 1; der Brief verlangt nur die Zeile.
  - Kopfkommentar nachgezogen. Die Selbstprobe hat jetzt 36 Fälle statt 30: 4 neue Datei-Fälle und 2 Projekt-Fälle.
- **`scripts/datenschutz/pruefe.mjs`**: `--bericht=<irgendwas>`, auch `--bericht=` leer, wird in `berichtZiel()` vor allem anderen mit Ausgang 2 abgelehnt. Das läuft auf Modulebene, also vor dem ersten `sql()`. Im Kommentar an der Wache stehen, bewusst nicht gebaut: ein zweiter Klon (anderes `--git-common-dir`), eine Kopie ohne `.git`, ein Symlink auf `<datum>-lauf.md` und das stille Überschreiben beim zweiten Lauf am selben Tag. Kopfkommentar um eine Zeile ergänzt.
- `git diff --stat`: 2 Dateien, 93 Einfügungen, 14 Löschungen. `git status --short --untracked-files=all` zeigt genau diese zwei.

Why:
- F7: Eine Regel ohne Selbstprobefall lässt sich ausbauen, ohne dass es auffällt. Die zwei Mutationen von critical beweisen jetzt das Gegenteil (siehe Evidence).
- Falsches Grün: Hat eine Frage eine Antwort und bleiben ihre `undetermined`-Zeilen trotzdem grün, wird nie neu bewertet. Das wäre genau der Fall, den das Werkzeug verhindern soll (Satz 4).
- Eine Liste im Skript statt einer Ableitung: Nur eine Liste kennt eine gelöschte Datei noch.
- `TEILWEISE` statt nur `HINWEIS` oben: Wer nur die letzte Zeile oder den Ausgang liest, hielt einen Lauf ohne Ledger bisher für vollständig.
- `--bericht=` ablehnen statt auslegen: Dann gibt es nur eine Schreibweise, und nichts wird still ignoriert.

Interface:
- `node scripts/datenschutz/pruefe-anwendbarkeit.mjs --project <ordner>` ist rot (Ausgang 1), wenn `applicability/bdsg.md` oder `applicability/dsgvo.md` fehlt oder ein `Settled-by:` auf eine Frage zeigt, die nicht `offen` ist.
- `--datei <pfad>` ohne `--ledger`: letzte Zeile `TEILWEISE – …`, Ausgang 0.
- Neue Befundarten: `kopf-doppelt`, `kopf-spaet`, `frage-nicht-offen`, `datei-fehlt`.
- Exporte: `ledgerNummern` liefert jetzt `Map<NN, Stand>` statt `Set` (`.has` bleibt). Neu sind `BEWERTETE_REGISTER` und `pruefeProjekt`. `grep` nach Aufrufern außerhalb des Skripts: Es gibt keine, das Skript wird nur direkt gestartet.
- Wichtig für Compliance und Lead: Bekommt eine Frage im Ledger einen anderen Stand als `offen`, wird die Feldprüfung für jede Zeile mit diesem `Settled-by:` rot, bis die Zeile neu bewertet ist. Das ist gewollt. Ein neu bewertetes Register gehört in `BEWERTETE_REGISTER`.
- `pruefe.mjs`: nur `--bericht <ordner>` mit Leerzeichen, sonst unverändert.
- Kein Schema, keine Migration, keine Rechteänderung.

Evidence:
- **Selbstprobe:** `node scripts/datenschutz/pruefe-anwendbarkeit.mjs --selbstprobe` gibt `ok   Selbstprobe: 36 Faelle (heil still, kaputt mit genau dem erwarteten Befund)` aus, Ausgang 0.
- **Mutation** mit `node <scratch>/mutiere-2.mjs <skript>`. Das Skript baut je Mutante eine Kopie im Scratch, prüft, dass die Ersetzung genau einmal trifft, und startet `--selbstprobe`:
  - `mut2-kopfdoppelt` (Mutation von critical, Regel :117 aus) → Ausgang 1, `FAIL Selbstprobe „Kopffeld doppelt“: Befunde [], erwartet [kopf-doppelt]`
  - `mut2-kopfzeilen` (Mutation von critical, Regel :205 `false && …`) → Ausgang 1, `FAIL Selbstprobe „Register-SHA-256 nach Zeile 31“: Befunde [], erwartet [kopf-spaet]`
  - `mut2-stand` (Prüfung des Stands aus) → Ausgang 1, die Fälle „Frage im ledger nicht offen“ und „eine von zwei Fragen nicht offen“, jeweils `Befunde [], erwartet [frage-nicht-offen]`
  - `mut2-projekt` (`pruefeProjekt` meldet nie etwas) → Ausgang 1, `FAIL Selbstprobe „Projekt: bewertete Datei fehlt“: Befunde [], erwartet [datei-fehlt]`
  - `mut2-letzte-zelle` (Stand = Fragezelle statt letzter Zelle) → Ausgang 1, `FAIL Selbstprobe „heil“: Befunde [frage-nicht-offen], erwartet []` und jeder Fall, der Frage 02 nennt. Die Zelle mit `**` und `;` ist also wirklich geprüft.
  - Jede Mutante ist an dem Fall rot geworden, der zu ihrer Regel gehört; die Meldungen sind gelesen, nicht nur die Ausgänge.
- **Echter Lauf** mit `--project /Users/lukaslue/.localgit/athlenergy-records/athlenergy/compliance` → Ausgang 0:
  - `ok   bdsg.md: 75 Zeilen, 75 von 75 Pack-Eintraegen, 0 lokal · Klassen: binding 9, conditional 17, undetermined 36, excluded 13 · Settled-by: 36, Fragen 02 03 07 10 11 13 17 18`
  - `ok   dsgvo.md: 229 Zeilen, 229 von 229 Pack-Eintraegen, 0 lokal · Klassen: binding 111, conditional 9, undetermined 88, excluded 21 · Settled-by: 88, Fragen 01 02 03 04 07 10 11 12 15 17`
  - `ok – 2 Datei(en) ohne Befund`
  - Unmittelbar danach war `git -C …/athlenergy-records status --short athlenergy/compliance` leer. Beim Lauf lag also keine halbe Änderung des anderen Durchgangs im Arbeitsbaum, und kein Befund stammt von ihm. Frage 19 steht im Ledger, wird aber in keinem `Settled-by:` genannt. Das ist die Sache des Compliance-Durchgangs, kein Befund der Feldprüfung.
- **Gegenproben am echten Bestand** (Kopien im Scratch, Records-Repo nur gelesen):
  - Projektordner nur mit `bdsg.md` und `ledger.md` (`<scratch>/projekt-ohne-dsgvo`) → Ausgang 1: `FAIL applicability/dsgvo.md fehlt, das Register ist bewertet (BEWERTETE_REGISTER)`, `1 Befunde`. Das belegt, dass `main()` den Projekttest aufruft und nicht nur die Selbstprobe.
  - Ledger-Kopie mit Frage 02 = „beantwortet (Probe)“ (`<scratch>/ledger-02-beantwortet.md`, per `sed`), `--datei …/applicability/bdsg.md --ledger <kopie>` → Ausgang 1, 16 Befunde `Frage 02 hat in ledger.md den Stand „beantwortet (Probe)“, nicht „offen“ – Zeile neu bewerten` (BDSG-022-01 bis -022-15 und BDSG-026-06). Die Zahl stammt aus der Ausgabe („16 Befunde“). Die Schätzung „14 BDSG-Zeilen“ im Review war nicht nachgezählt.
  - `--datei …/applicability/bdsg.md` ohne `--ledger` → letzte Zeile `TEILWEISE – 1 Datei(en) ohne Befund – Fragennummern und ihr Stand NICHT gegen ledger.md geprueft (--ledger fehlt)`, Ausgang 0.
- **`pruefe.mjs`** mit der Docker-Attrappe aus Durchgang 1 (`<scratch>/fake-bin/docker` druckt `DOCKER-ERREICHT` und endet mit 97) vorn im `PATH`. Stack und Docker sind nicht angefasst.
  - `--bericht=/Users/lukaslue/.localgit/athlenergy-records/hg/compliance` → Ausgang 2, `FAIL --bericht: die Form --bericht=<ordner> gilt nicht, bitte --bericht <ordner> (mit Leerzeichen) – nichts gemessen, nichts geschrieben.` Kein `DOCKER-ERREICHT`.
  - `--bericht=` → Ausgang 2, gleiche Meldung, kein `DOCKER-ERREICHT`.
  - Wiederholung `--bericht .` → Ausgang 2, `… ath-pz74 liegt im App-Repo …`, kein `DOCKER-ERREICHT`.
  - Gegenprobe mit erlaubtem Ziel, `--bericht <scratch>/storage` → `DOCKER-ERREICHT exec -i supabase_db_athlenergy psql …`, Status 97 in `fingerabdruck`. Die Wache lässt also durch; das erste SQL geht an die Attrappe.
  - Danach war `git -C …/athlenergy-records status --short hg/compliance athlenergy/compliance` leer.
- **`npx tsc --noEmit`** → Ausgang 0, keine Ausgabe.
- **`node scripts/check.mjs datenschutz`** → Ausgang 2: `Typen … ok`, `Kein Testskript enthaelt "datenschutz".` Grund: Das einzige passende Skript war `test-datenschutz-zitate.mjs`, und das hat der Lead in 35128fb entfernt. Der Filter läuft also ins Leere. Das ist kein roter Test. Die Feldprüfung ist bewusst kein `test-*`.
- **`node scripts/check.mjs cod`** → `GRUEN – tsc und 1 Testskripte (2.4 s)`.
- Vor den Läufen meldete `memory_pressure -Q` 58 % frei. Alles lief nacheinander.
- Nicht gelaufen: der volle `check.mjs`, `next build` (kein App-Code geändert) und `pruefe.mjs` gegen den Stack (Brief).

Questions raised:
- An den Lead: Der Brief nennt `node scripts/check.mjs datenschutz` als Prüfung. Seit 35128fb trifft der Filter kein Skript mehr und endet mit Ausgang 2. Steht er noch in einem Plan, einem Skill oder im Profil, gehört er ersetzt, etwa durch `--selbstprobe` der Feldprüfung. Ich habe nicht nachgesehen, wo er steht; das liegt außerhalb meiner Pfade.
- An Compliance und Lead: Mit dieser Änderung wird ein Stand ungleich `offen` im Ledger sofort rot. Wer eine Antwort einträgt, muss im selben Zug die betroffenen Zeilen neu bewerten, sonst bleibt der Gate-Lauf rot.
- Sensible Daten: keine berührt. Keine Datenbank, nur Kopien der Records-Dateien (Anwendbarkeit und Ledger, ohne Gesundheitswerte) im Scratch.

Blockers: none

Blocked tool calls: none

Zurückgelassen im Scratch `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz74/storage/`, von mir angelegt und nicht gelöscht (der Scratch gehört dem Lead): `mutiere-2.mjs`, `mut2-kopfdoppelt.mjs`, `mut2-kopfzeilen.mjs`, `mut2-stand.mjs`, `mut2-projekt.mjs`, `mut2-letzte-zelle.mjs`, `projekt-ohne-dsgvo/` (Kopien von `applicability/bdsg.md` und `ledger.md`), `ledger-02-beantwortet.md`, dieser Bericht. Im Worktree sind nur die zwei Skripte geändert.


## Compliance applicability — register/dsgvo.md und register/bdsg.md (ath-pz7.4, Durchgang 3: Korrekturen nach critical Runde 1)
Pack: compliance-eu-de 1.0.0-rc.1 — register SHA-256 dsgvo 75aae62247ada16a, bdsg 43252cb827cf55b0 (beide unverändert, Kopf unverändert)
Rows written: 35 neu bewertet im Wortlaut (DSGVO 23, BDSG 12), 0 neu, 269 unverändert (DSGVO 206, BDSG 63); dazu je ein Absatz „Durchgang 3" unter `## Hinweise`
Class distribution: unverändert. dsgvo.md: binding 111, conditional 9, undetermined 88, excluded 21. bdsg.md: binding 9, conditional 17, undetermined 36, excluded 13. **Keine Klasse geändert**: Keine Korrektur verlangte es. BDSG-042-01/-02 und BDSG-001-03 bleiben `binding` (die Vorschriften gelten heute), verlangen aber nur noch, was ihr Zitat trägt.

Geschrieben habe ich nur `applicability/dsgvo.md` und `applicability/bdsg.md` im Records-Repo. `ledger.md` habe ich nicht angefasst, ebenso wenig App-Repo, Datenbank oder Git. `git -C …/athlenergy-records diff --stat athlenergy/compliance`: nur diese zwei Dateien, 199 Zeilen hinzu, 120 entfernt.

### Was je Befund geändert ist

**F1 (`cycle_access_log` ist kein Leseprotokoll)**: Quelle gelesen. 0086:34-42 „Audit-Log der Freigabe-Änderungen", `staff_id` ist die Person, der freigegeben wird. 0133:93-94 `action in ('grant','revoke','auto_revoke')`, 0133:100-110 schreibt der Trigger `auto_revoke`. In `src` gibt es genau einen Schreiber (`training/zyklus/actions.ts:84`, die Athletin) und keinen Leser. Staff liest Zyklusdaten über Akte-Seiten und Kurzakte (`getStaffCycleFlag`, nur mittelbar als Akte-`view` in `akte_access_log`), über die Übersicht (`lib/cycle/freigabeServer.ts:80-84`), den VBG-Export (`export-actions.ts:286, 306`) und direkt über PostgREST. Keiner dieser Wege schreibt eine Zeile „gelesen".
- Die fünf Zeilen der Prüfung sind umgeschrieben, jede nennt die Lücke ausdrücklich: DSGVO-A33-04, DSGVO-A33-08, BDSG-026-01, BDSG-026-02, BDSG-026-10.
- Weitere Zeilen, die die Suche in beiden Dateien fand: DSGVO-A05-07 (Lücke genannt, Zyklusdaten in die Liste ohne Protokoll aufgenommen), BDSG-022-07 („für Änderungen der Zyklus-Freigaben, nicht für die Zyklusdaten selbst"), BDSG-034-03 („Freigaben und Entzüge, kein Leseprotokoll; kein Leser im App-Code"; der alte Satz „die Athletin liest eigene Zeilen" beschrieb eine Policy als Leseweg, den der Code nicht hat).
- Unverändert, weil richtig: DSGVO-A07-03 Scope (Freigaben „protokolliert in `cycle_access_log`") und DSGVO-A09-01 (Protokolltabellen gehören in die Deklaration).

**F2 (Frage 03)**: geprüft. Frage 03 fragt jetzt zuerst die Tatsache (angestellte Spieler?) und dann die Freiwilligkeit. `Settled-by:` mit Frage 03 steht bei BDSG-026-01, -026-03 bis -026-08, -026-10 und DSGVO-A09-03. Jede dieser Zeilen hängt zuerst an der Tatsache, BDSG-026-03 zusätzlich an der Freiwilligkeit. Das passt jetzt. Zwei Zeilen brauchten zusätzlich Frage 02 (siehe F4): BDSG-026-08 und DSGVO-A09-03.

**F3, nur BDSG-026-09**: Der Scope sagt jetzt, dass der Tatsachenteil von Frage 18 Kollektivvereinbarungen für Betreuer **und** angestellte Spieler erfragt und die Antwort die Zeile klärt. „(Vorschlag im Bericht)" ist entfernt, auch in BDSG-026-01. `Settled-by: Frage 18` bleibt.

**F4 (Widersprüche, `Settled-by:` enger als `Scope:`)**:
- A08-01: Der falsche Satz ist ersetzt. Laut Code gibt es Verarbeitung auf lit. a (A06-01). Offen ist nur „directly" und die Prüftiefe, also Frage 04.
- `Settled-by:` erweitert, mechanisch gesucht (Skript im Scratch, Fragen im `Scope:`/`Demands:` gegen `Settled-by:` aller `undetermined`-Zeilen):
  - DSGVO: A06-02 → 01, 02; A06-06 → 02, 19; A09-03 → 02, 03; A09-09 → 02, 07; A30-12 → 01, 12; A35-02 → 10, 11; A37-02 → 01, 10, 11; A37-03 → 01, 11; A37-04 → 10, 11, 17 (Scope nannte „Folgenabschätzung" ohne Nummer); A39-03 → 10, 11.
  - BDSG: 022-15 → 02, 15, 17; 026-08 → 02, 03; 038-01 → 01, 11.
  - Bewusst nicht erweitert: DSGVO-A20-01. Frage 16 betrifft dort nur die Form der Kopie, nicht ob Art. 20 bindet; der Scope sagt das selbst.
- Frage 19 statt 02, wo es um die Einordnung von Daten geht: A09-01 (Scope), A05-03 (Scope, `binding`, ohne `Settled-by:`), A06-06 (Scope und `Settled-by:`).
- Weitere Widersprüche aus derselben Suche: In A09-03, A09-08 und A37-04 stand noch „das BDSG ist ein späterer Durchgang". Ersetzt durch die BDSG-IDs (BDSG-026-06, -022-04, -038-01/-02).

**F5**:
- A07-06: Die Demands sind keine Verbotsregel mehr. Sie verlangen jetzt, festzuhalten, warum die Einwilligung trotz Knüpfung freiwillig ist (Frage 05; bei Angestellten Frage 03). Der Scope nennt Art. 7(4) eine Abwägungsregel und sagt, dass die Zeile Frage 05 nicht entscheidet.
- Am Code berichtigt:
  - Der alte Satz „`vbg_consents` nur im VBG-Export, nirgends sonst" stimmte nicht. `lib/briefing/load.ts:424` liest den Stand für die Kurzakte, dazu Beleg-Route und VBG-Seiten, aber keiner sperrt damit eine Funktion.
  - `/consent` gilt für jede Rolle außer `physio` (`lib/auth.ts:73-74`).
- A07-01: „nachweislich" → „laut Code". Dazu die Kennzeichnung als Vermutung mit der Abfrage `select count(*) from public.vbg_export_log;`.

**F6**:
- BDSG-042-01/-02: „Keine eigene Anforderung an die App über DSGVO-A32-* hinaus". Der Text sagt, welche DSGVO-Zeilen das Audit stattdessen wertet. Die Tatsachen zu Exporten sind nach DSGVO-A32-06 (Scope) verschoben, die Probe „Zugang endet mit der Zuordnung" nach DSGVO-A32-03 (Demands).
- Dabei ist `access_until` weggefallen. Es befristet Athleten, Mannschaften und Vereine; `lib/auth.ts:44-66` sperrt damit nur `role === "player"`, nicht die Zuordnung eines Betreuers. Das ist dasselbe Fehlerbild wie F1.
- BDSG-001-03 verlangt jetzt nur, was § 1 Abs. 2 Satz 3 sagt: eine Vorrangregel. Keine BDSG-Erlaubnis hebt eine Schweigepflicht auf. Die Gleichsetzung „Physio-Bedingungen = Berufsgeheimnis" steht jetzt als offene Rechtsfrage im Scope und wird nicht mehr verlangt.
- Den § 42-Text habe ich im Korpus gelesen (`compliance-pack text corpus/de_health_social/BDSG/BDSG.pdf`, Abs. 1 „gewerbsmäßig", Abs. 2 „gegen Entgelt oder in der Absicht …", Abs. 3 Antragsrecht).

### Suche nach demselben Fehlerbild (`Demands:` nennt eine Tabelle, Funktion oder Kontrolle als wirkend, die Quelle zeigt es nicht)

**Mechanisch:** Jeder `…`-Name in einem `Demands:`-Feld beider Dateien (Skript `namen.mjs` im Scratch) habe ich in `supabase/migrations`, `src`, `scripts` und `docs` dieses Worktrees gesucht. Alle Tabellen, Spalten, Funktionen und Routen gibt es.
- Ohne Treffer waren nur Namen außerhalb des App-Repos (`compliance-pack verify`, `ledger.md`, `applicability/`, `/team:compliance-audit`) und das Muster `src/**/*actions*.ts`.
- Pfade einzeln mit `ls` bestätigt, darunter `lib/vbg/consentText.ts`, `lib/auth.ts`, `lib/staff/loeschen.ts`, `admin/analyse/report-actions.ts`, die Komponenten und die Token-Seiten.

**Inhaltlich geprüft (was die Zeile behauptet gegen Migration oder Code):**

| Behauptung (Zeile) | Quelle | Ergebnis |
|---|---|---|
| `akte_access_log` hält fest, wer eine Akte geöffnet und geändert hat (A05-07, A33-04, A33-08, BDSG-022-07, -026-*) | 0077:34-55; Schreiber nur `physio/akte/*`, `admin/akte/*`, `admin/briefing-actions.ts:46`, `akte/actions.ts:29` (`audit()`, „best effort", Fehler verschluckt); andere Lesewege ohne Zeile, z. B. `lib/startseiteBetreuerLaden.ts:23, 143`, `hub/mannschaft/[teamId]/page.tsx:57` | **berichtigt**: nur protokollierte Wege |
| `cycle_access_log` protokolliert Zugriffe (5 Zeilen + 3) | 0086, 0133 | **berichtigt** (F1) |
| `vbg_export_log` hält VBG-Exporte fest (A05-07, A15-04, BDSG-022-15) | 0091:63-84, `export-actions.ts:568`; nur Zählung je Mannschaft und Halbjahr | stimmt, Zählung ergänzt in A05-07 |
| `vbg_purge_consent_proof()` setzt die Frist für `proof_ip`/`proof_user_agent` um (A05-05) | 0093:110-133 (Kommentar „Regelmaessig aufrufen, z. B. per Cron"); 0139:134-135 nur `service_role`; kein Aufruf in `src`, keine Zeitplanung in Migrationen, nichts in `.github` | **berichtigt**: Funktion ohne Aufruf, als Lücke benannt |
| `test-migrations.mjs` und `angriffe.mjs` schlagen bei neuer Tabelle ohne RLS an (A25-01) | `test-migrations.mjs:10-22` (Klammern, `grant`, `security definer`); kein `relrowsecurity` in `angriffe.mjs`; `pruefe.mjs` Q1 (Z. 117-131) nur deklarierte Tabellen | **berichtigt**: kein Werkzeug prüft alle Tabellen, als Lücke benannt |
| `pruefe.mjs` meldet jede Tabelle oder Spalte mit Gesundheitsbezug außerhalb der Deklaration (A05-03, A09-01) | `pruefe.mjs:133-149`: Q2.1/Q2.2 nur über Namensliste `WORT`, Q2.3 vollständig | **berichtigt**: Wortliste genannt |
| `access_until` beendet Zugang eines Betreuers (BDSG-042-02) | 0026:10-12; `lib/auth.ts:44-66` nur `player` | **entfernt** (siehe F6) |
| `vbg_consents` nur im VBG-Export gelesen (A07-06) | Leser: `admin/progress/vbg/{consent-actions,export-actions,page,text-actions}`, Beleg-Route, `lib/briefing/load.ts:424` | **berichtigt** (F5) |
| `material_change` setzt alte Einwilligungen außer Kraft (A09-02) | `export-actions.ts:171-197` (`supersededAfter`) | stimmt |
| Ohne Angaben des Verantwortlichen kein Einwilligungslink (A13-01) | `lib/vbg/controller.ts:4-8`, `consent-actions.ts:509ff.` | stimmt laut Kommentar und Aktion; den Sperrpfad habe ich nicht bis ins Letzte verfolgt |
| Beleg mit Wortlaut und Widerrufslink (BDSG-026-05) | `einwilligung/[token]/beleg/route.ts:61-98` | stimmt |
| `consent_records` versioniert Physio-Zustimmung (BDSG-022-08) | 0077:14-31, `consent/physio/page.tsx:35` | stimmt |
| `akte_access_log`/`vbg_export_log` lesen nur `is_strict_admin()`, nur Einfügungen (BDSG-026-02, -026-10, -034-03) | 0077:53-55, 0091:79-84; in `src` nur `insert` | stimmt |
| `tracker_uploads` (Datei, Zeitpunkt, wer); `load_entries.upload_id` `on delete set null` (A14-12) | 0081:62-69, 0081:95 | stimmt |
| FK ohne Regel `vbg_consents.created_by`, `vbg_consent_texts.created_by`; `report_snapshots.created_by` `set null` (A17-01) | 0091:38, 0092:23, 0112:203 | stimmt („etwa": es gibt weitere ohne Regel, u. a. 0078 Akte-Tabellen) |
| 0136 Monitoring AUS, 0147 `athlete_gps_visible` Standard aus (A25-02) | 0136 vorhanden; 0147:51 `default false` | stimmt |
| `can_treat_player` (0078), `lesbare_spieler` (0138), `betreute_spieler` (0153) | Migrationen | vorhanden |
| `angriffe.mjs` in CI-Job `datenbank`, Schreibproben zurückgerollt (A32-03, A32-05, BDSG-022-14) | `ci.yml:78, 168`; `angriffe.mjs:58, 70` (`begin … rollback`) | stimmt (ob CI zurzeit läuft, ist Betrieb, nicht Quelltext) |
| Server-Aktionen `setCycleAccess`, `toggleActive`, `resetPassword`, `saveBodyMetrics`, `createPlayer`, `deleteAccount` → `kontoLoeschen` → `deleteUser` | `src` | vorhanden |

Die übrigen Namen habe ich nur auf Existenz geprüft, nicht auf ihr Verhalten. Das betrifft Demands, die eine Anforderung formulieren und nicht behaupten, dass etwas schon wirkt.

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

Feldprüfung `node /Users/lukaslue/orca/workspaces/athlenergy/ath-pz74/scripts/datenschutz/pruefe-anwendbarkeit.mjs --project /Users/lukaslue/.localgit/athlenergy-records/athlenergy/compliance` (lief ohne Fehler; das Skript, das der andere Durchgang ändert, hatte schon 36 Selbstprobefälle):

```
ok   Selbstprobe: 36 Faelle (heil still, kaputt mit genau dem erwarteten Befund)
ok   bdsg.md: 75 Zeilen, 75 von 75 Pack-Eintraegen, 0 lokal · Klassen: binding 9, conditional 17, undetermined 36, excluded 13 · Settled-by: 36, Fragen 01 02 03 07 10 11 13 15 17 18
ok   dsgvo.md: 229 Zeilen, 229 von 229 Pack-Eintraegen, 0 lokal · Klassen: binding 111, conditional 9, undetermined 88, excluded 21 · Settled-by: 88, Fragen 01 02 03 04 07 10 11 12 15 17 19
ok – 2 Datei(en) ohne Befund
```

Open questions:
- Keine neue Frage. Frage 19 ist jetzt benutzt (A06-06 `Settled-by:`), Fragen 15 und 17 neu in BDSG-022-15, Frage 12 neu in A30-12.
- Nicht in meinem Auftrag, aus der Prüfung: `akte_access_log.actor_id`, `vbg_export_log.actor_id` und `cycle_access_log.staff_id` sind `on delete cascade` (0077:36, 0091:65, 0086:38). Laut Prüfung gehört das als begründete Ausnahme in DSGVO-A17-01 (Owner storage + compliance). Ich habe A17-01 nicht geändert; das wäre ein eigener Schritt, sobald storage entschieden hat.

Register defects: none.

Sensitive-data concerns:
- **Kein Leseprotokoll für Zyklusdaten** (Art. 9, auch Minderjährige): Wer als Betreuer mit Freigabe, über den VBG-Export oder direkt über PostgREST Zyklusdaten liest, hinterlässt keine Zeile. Jetzt in acht Zeilen als Lücke benannt. Vorschlag: Befund-Bead.
- **`vbg_purge_consent_proof()` wird nie aufgerufen.** IP-Adresse und Browserkennung von Sorgeberechtigten aus `vbg_consents` bleiben deshalb vermutlich unbegrenzt gespeichert. Das ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage bestätigt oder widerlegt sie: `select count(*) from public.vbg_consents where (proof_ip is not null or proof_user_agent is not null) and granted_at < now() - interval '365 days';` (365 ist der Standard der Funktion; ein Verein kann in `vbg_controller_settings.proof_retention_days` anders eingestellt haben). Vorschlag: Befund-Bead (storage).
- **Kein Werkzeug prüft RLS auf allen Tabellen** in `public` (A25-01). Eine neue Tabelle ohne RLS fiele lokal und in CI nicht auf. Vorschlag: Befund-Bead (storage).
- Der Satz „Jeder Zugriff auf Verletzungsakten wird protokolliert" auf `/consent/physio` (Z. 112) stimmt laut Code nicht. Er ist schon als Hinweis an HG in der Prüfung; jetzt steht er auch im Scope von BDSG-001-03, ohne dort eine Anforderung zu sein.

Blocked tool calls: none

Zurückgelassen (von mir angelegt, außerhalb des Projekts, im Session-Scratchpad; `rm` ist im Auftrag nicht erlaubt): `/private/tmp/claude-501/s/299523528194/scratchpad/namen.mjs`, `/private/tmp/claude-501/s/299523528194/scratchpad/fragen.mjs`, `/private/tmp/claude-501/s/299523528194/scratchpad/bdsg.txt`. Im App-Repo und im Records-Repo nichts außer den zwei Dateien. Commit im Records-Repo steht aus (Lead).

Vorschläge für den Tracker (Lead entscheidet): drei Befund-Beads, `source:compliance-audit`, Klasse h:
1. Leseprotokoll Zyklusdaten fehlt.
2. Löschlauf `vbg_purge_consent_proof` ohne Aufruf.
3. Keine RLS-Prüfung über alle Tabellen.

Optional ein vierter: Q2 in `pruefe.mjs` findet nur Spalten mit Namen aus der Wortliste.
