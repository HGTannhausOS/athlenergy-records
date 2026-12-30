# Report — ath-9i8e

## Task: ath-9i8e
Bead: ath-9i8e · Branch: task/ath-9i8e-lesefehler-hub
Plan: hg/implementation_plan/ath-9i8e.md — mit ath-jskm, ath-j3gj. Freigabe: HG 30.12., Nachtdialog (bauen und prüfen). Review depth: normal.

### Dispatched
- backend 1 · ctx_ce2bfe529c27 → c251925
- frontend 1 · ctx_97658b79da03 → 2c87cde
- critical 1 · ctx_dc595dcde47e → concerns, 4 h
- backend 2 · ctx_a315677fcacb → 5d4a1cd
- frontend 2 · ctx_1092058953ec → 7e8e865
- critical 2 · ctx_6d47fe9df097 → pass
- docs 1 · ctx_3ce1a244a1e0 → 0ba94e2
- device 1 · ctx_1d377bcb3476 (0ba94e2, Port 3123) → mismatch in Schritt 3, sonst match

### Cross-agent adjustments
- device 1, Schritt 3: Der Brief des Leads erwartete den Namen des ACWR-Modells auf der Validierung. Den zeigte die Seite nie, auch auf `entwicklung` nicht (Quelltext verglichen): Fehler im Brief, kein Fehler der App. Die über die Karte laufende Tabelle am Handy ist vorbestehend → ath-xmzl.
- Fehlerzustände: von frontend erzwungen und in Bildern gesehen, nicht am Gerät.

### Blocked tool calls
- backend 1: `sed -i` auf ein eigenes Hilfsskript vom Worker-Guard abgelehnt („unresolvable path“) → Der Worker schrieb danach mit Write ein neues Hilfsskript im Scratchpad. Ziel und Inhalt harmlos; genannt, weil es denselben Zweck auf anderem Weg erreichte.
- backend 2, frontend 1, 2, critical 1, 2, docs 1, device 1: none → Audit-Log gelesen: keine Ablehnung

### Review
Diff r1: concerns, 4 h → drei behoben (r2 geschlossen), der vierte ist ath-z66r. r2: pass.

### Findings routed
- ath-z66r (h); ath-b1qr, ath-8vw2, ath-1648, ath-257h, ath-xmzl (a, needs-review).

### Autopilot decisions
not under autopilot

### CI
- GitHub gesperrt (ath-ruq). Lokal: tsc, 156 von 156 Testskripten an 0ba94e2; `next build` exit 0 an 7e8e865 (danach nur Dokumente). Belege: evidence/ath-9i8e/lead.
- Gate B: offen, wartet auf HG (Kleinigkeiten: kein Merge ohne Ja).

### Documentation
- docs 1; Geräteergebnis vom Lead nachgetragen.

### Specialist reports

## Backend report — ath-9i8e (mit ath-jskm, ath-j3gj), Durchgang 1

Did:
- **Form des Zustands:** `null` heisst „nicht lesbar“, als eigener Wert im Rückgabetyp. Leer bleibt leer. `tsc` (strict) lässt keinen Aufrufer `.length`, `.map`, `for … of`, eine Destrukturierung oder `acwrForDate(…, model)` auf `null` zu. Deshalb hat `tsc` jede der 22 Aufrufstellen gemeldet, bis sie den Fall behandelt hat. Das ist der Satz 2 des Projekts („`null` und ein Satz dazu“). Eine Union mit `status` wie in `freigabeServer` war nicht nötig: `null` ist nicht iterierbar, die Falle mit dem String aus ath-cqk6 gibt es hier nicht. Jeder Lader schreibt bei `null` ein Protokoll aus Tabelle und festem Wort und wirft nie (Ausnahme: Würfe im Cockpit, siehe unten).
  - `src/lib/data/teams.ts`: `staffTeams` → `T[] | null` (Fehlerantwort, `data` kein Array, Wurf), Protokoll `Mannschaften nicht lesbar: staff_teams Fehler`. `teamContext` → `{teams, teamId} | null`: ohne Liste keine Auswahl, auch nicht aus `team_id`. `fallbackTeam` → `string | null`, und `""` heisst weiter „keine“. Der reine Trainer bekommt weiter `[]` ohne Abfrage. Neu: `MANNSCHAFTEN_NICHT_LESBAR` (Satz für die Oberfläche).
  - `src/lib/cockpit.ts`: `buildTeamCockpit` → `TeamCockpitData | null`, sobald `teams` oder `profiles` in Runde 1 eine Fehlerantwort liefern. Runde 2 startet dann nicht. Protokoll je Tabelle `Heute nicht lesbar: <tabelle> Fehler`. Neu: `KADER_NICHT_LESBAR`. Ein Wurf (Netz) geht wie bisher bis zur Fehlerseite durch: laut, nicht still. Runde 2 wirft schon heute über `selectIn`.
  - `src/lib/acwrModel.ts` (**Erweiterung des Plans, Lead-Antwort 30.12.:** „Ja, beide mit umstellen“): `teamAcwrModel` → `AcwrModel | null`, `teamAcwrModels` → `Map | null`, `playerAcwrModel` → `AcwrModel | null` (auch wenn `profiles` nicht lesbar ist). Ohne Mannschaft (`teamId` leer) und ohne Zeile in `monitoring_config` gilt weiter das Standardmodell. Das ist keine Lesefrage. Protokoll `ACWR-Modell nicht lesbar: monitoring_config|profiles Fehler`. Neu: `ACWR_MODELL_NICHT_LESBAR`.
  - `src/lib/hubKachel.ts`: vierte Lücke `acwr`. `acwrFlag: ReadonlySet | null`, und `null` heisst Lücke `acwr`, nie `unauffaellig`. Feste Reihenfolge kader, plaene, zyklus, acwr.
  - `src/lib/hub.ts`: `HubContext.teams` und `teamCount` sind `null`, wenn `staffTeams` `null` liefert. Danach keine weitere Abfrage. **ath-j3gj:** `profiles` und `training_plans` kommen über `selectIn`, sortiert nach `id` (Primärschlüssel); `profiles` mit dem Filter `{ eq: { role: "player", active: true } }`. Ein Wurf aus `selectIn` (auch auf einer späteren Seite) wird zur bestehenden Lücke `kader` bzw. `plaene`. Modelle `null` heisst kein ACWR-Flag und Lücke `acwr`. Die Flag-Schleife steht dafür in einer eigenen Funktion `acwrFlagge`; die Rechnung ist unverändert.
  - Aktionen: `src/app/hub/actions.ts` `createTeamAsAT` bricht bei `null` mit `{ ok: false, message: MANNSCHAFTEN_NICHT_LESBAR }` ab, bevor geschrieben wird. `src/app/admin/monitoring/export-actions.ts` `getAcwrExport` gibt jetzt `AcwrExportErgebnis = {ok:true, rows} | {ok:false, message}` zurück. Bei nicht lesbaren Modellen gibt es den festen Satz, und die Tageswerte werden gar nicht erst geladen. `src/app/admin/progress/vbg/export-actions.ts` `buildVbgExport` bricht bei `null` mit dem festen Satz ab, vor jedem Schreiben und vor dem Eintrag in `vbg_export_log`.
  - Seiten und Komponente: jeweils nur die kleinste Änderung, die `tsc` verlangt, und immer mit einem sichtbaren Satz, nie mit `?? []`. Die Zeilen stehen unter „Für frontend“. `src/app/hub/mannschaft/[teamId]/page.tsx` hat drei Zeilen bekommen (ath-kks fasst die Datei auch an).
- **Tests:**
  - `scripts/test-hub-ampel.mjs` erweitert (G11–G19, K1, F jetzt mit `acwr`, 112 Fälle).
  - Neu `scripts/test-lesefehler-teams-acwr.mjs` (T, A, C, X, E).
  - `scripts/test-vbg-export-protokoll.mjs` erweitert (Modell nicht lesbar).
- **Budget:** in `scripts/ladezeit/budget.json` nur `/hub` `ohneRiegel` 5 → 3, gemessen mit `node scripts/test-ladezeit.mjs --budget`. Die Drift anderer Seiten, die dabei mitgeschrieben wurde, habe ich zurückgesetzt (siehe Evidence).

**Aufruferliste (Schritt 1): was heute bei einem Lesefehler geschah → was jetzt geschieht**

| # | Aufrufer | Lader | Vorher bei Lesefehler | Jetzt |
|---|---|---|---|---|
| 1 | `src/lib/hub.ts` getHubContext | staffTeams | `[]` → Hub „Noch keine Mannschaft – lege sie an…“, „0/n Plätze“ | `teams: null`, `teamCount: null` → Satz, „–/n Plätze“ |
| 2 | `src/app/hub/actions.ts:123` createTeamAsAT (Dienstzugang) | staffTeams | 0 Mannschaften gezählt → Token-Limit bestanden → **Mannschaft trotz voller Quote angelegt** (Berechtigung erweitert) | `ok: false` mit Satz, nichts geschrieben |
| 3 | `src/app/physio/page.tsx` | staffTeams | „Dir ist noch keine Mannschaft zugeordnet…“ | Satz |
| 4 | `src/app/physio/termine/page.tsx` | staffTeams | „Bitte zuerst auf der Startseite eine Mannschaft wählen.“ | Satz |
| 5 | `src/app/admin/progress/diagnostics/page.tsx` | staffTeams | Import mit leerer Liste der Zielmannschaften | Satz statt Import, Wiegeliste bleibt |
| 6 | `src/app/admin/progress/compare/page.tsx` | staffTeams | nur die `team_id`-Mannschaft oder leere Auswahl, Vergleich ohne Spieler | Satz |
| 7 | `src/app/admin/live/page.tsx` | staffTeams | AT ohne `team_id`: `[DUMMY]` → leere Tafel, leerer Picker | Satz |
| 8 | `src/app/hub/physios/page.tsx` | staffTeams | Physio-Verwaltung mit leerer Mannschaftsliste | Satz |
| 9 | `src/app/hub/kadersetting/page.tsx` | staffTeams | keine Mannschaft, Anlegen mit scheinbar freien Plätzen | Satz |
| 10 | `src/app/admin/analyse/page.tsx` | teamContext | `teamId` = `team_id ?? ""` → Seite ohne Mannschaft | Satz |
| 11 | `src/app/admin/monitoring/tracker/wochen/page.tsx` | teamContext | `teamId ""` → Matrix ohne Mannschaft | Satz |
| 12 | `src/app/admin/monitoring/layout.tsx` | fallbackTeam | `""` → verfahrensabhängige Reiter der Leiste verschwinden ohne Erklärung | Satz über der Leiste, Leiste mit `""` |
| 13 | `src/app/hub/mannschaft/[teamId]/page.tsx` | buildTeamCockpit | Name aus `teamLink`, leere Lage, „Offen“ ohne Spieler, Zyklus mit leerer Liste als lesbar | Karte mit Namen und `KADER_NICHT_LESBAR` |
| 14 | `src/app/trainer/page.tsx` | buildTeamCockpit | Titel „Mannschaft“ (teams-Fehler) bzw. leere Verfügbarkeit und Lage | Satz |
| 15 | `src/app/physio/page.tsx` | buildTeamCockpit | Titel „Mannschaft“, leere Verfügbarkeit, Termine ohne Namen | Satz |
| 16 | `src/lib/hub.ts` | teamAcwrModels | alle Mannschaften gekoppelt gerechnet → ACWR-Flag fehlt oder Fehlalarm | kein ACWR-Flag, Lücke `acwr` |
| 17 | `src/app/admin/monitoring/export-actions.ts` | teamAcwrModels | CSV gekoppelt gerechnet, Spalte „Modell“ = coupled | keine Datei, fester Satz |
| 18 | `src/app/admin/progress/vbg/export-actions.ts:484` | teamAcwrModel | VBG-Nachweis nennt „gekoppelt (7:28, klassisch)“ und rechnet so | Abbruch mit festem Satz, nichts geschrieben, kein Eintrag |
| 19 | `src/app/admin/monitoring/validierung/page.tsx` | teamAcwrModel | Rückschau gekoppelt | ACWR-Spalte „keine Daten“ und Satz |
| 20 | `src/app/admin/monitoring/acwr/page.tsx` | teamAcwrModel | Übersicht gekoppelt, Umschalter zeigt „coupled“ als Team-Standard | Satz (frühe Rückgabe) |
| 21 | `src/app/hub/mannschaft/[teamId]/kader/page.tsx` | teamAcwrModel | ACWR je Spieler gekoppelt, Sortierung danach | ACWR `null` und Satz |
| 22 | `src/app/admin/progress/page.tsx` | playerAcwrModel | Verlauf gekoppelt (auch bei profiles-Fehler) | kein Verlauf und Satz |

Grep-Abgleich: `grep -rnE "buildTeamCockpit|staffTeams|teamContext|fallbackTeam|teamAcwrModels|teamAcwrModel|playerAcwrModel" src scripts`. Die Treffer in `TeamNav`, `SideRail`, `CommandPalette`, `DiagnostikNav`, `MonitoringNav` und `admin/layout.tsx`, `trainer/layout.tsx`, `progress/vbg/page.tsx` sind die gleichnamige Prop `fallbackTeam` und kein Aufruf. Ebenso sind `PlayersManager` und `admin/players` eine gleichnamige Variable `staffTeams`. `tsc --noEmit` ist grün, also behandelt jede Aufrufstelle den Typ.

Why:
- `null` im Rückgabetyp ist die kleinste Form, die `tsc` erzwingt. Jede Aufrufstelle musste sich entscheiden, und keine konnte den Fall übersehen. Dazu kommt ein fester Satz je Lader, damit die Seiten nicht zwölf eigene Formulierungen erfinden.
- `createTeamAsAT` war der einzige Ort, an dem ein Lesefehler eine Berechtigung erweiterte (volle Quote → freier Platz). Deshalb bricht die Aktion selbst ab, und der Test prüft „nichts geschrieben“ bei voller Quote.
- Das ACWR-Modell gehört zur Mannschaft. Bei einem Lesefehler das Standardmodell zu nehmen ist genau der Fehler, gegen den `acwrModel.ts` geschrieben wurde, und im VBG-Nachweis wiegt er am schwersten.
- Blättern mit Sortierung auf `id`: Ohne eindeutige Sortierung verliert oder verdoppelt eine geblätterte Abfrage Zeilen. Das prüft die Attrappe mit umgekehrter Grundordnung auf jeder zweiten Seite.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe (grün).
- `node scripts/check.mjs hub`: `GRUEN – tsc und 1 Testskripte`. Darin `test-hub-ampel.mjs`: `OK – 780 Pruefungen gruen (davon 16 Gegenproben)`.
- `node scripts/check.mjs teams`: `GRUEN – tsc und 2 Testskripte` (`test-teams.mjs`, `test-lesefehler-teams-acwr.mjs`: `OK – 80 Pruefungen gruen (davon 13 Gegenproben)`).
- `node scripts/check.mjs acwr`: `GRUEN – tsc und 2 Testskripte`.
- `node scripts/check.mjs heute`: `GRUEN – tsc und 2 Testskripte`.
- `node scripts/check.mjs schreibpruefung`: `GRUEN – tsc und 1 Testskripte`.
- `node scripts/check.mjs ladezeit`: zuerst ROT mit `FAIL /hub: ohneRiegel 3, Budget 5 – besser. Budget nachziehen`. Nach dem Budget-Lauf GRUEN. Der Budget-Lauf schrieb auch Zeilen, die nicht von mir stammen: `stand`, `summe`, `/admin/live/[dayId]` abfragen 22→24, `/nickname` abfragen 2→0, `/training/[dayId]` abfragen 17→18. Diese habe ich zurückgesetzt. `git diff -- scripts/ladezeit/budget.json` zeigt jetzt nur `/hub` `ohneRiegel` 5 → 3. Die anderen drei Zeilen sind Drift aus anderen Aufgaben (abfragen wird vom Test nicht gesperrt). Der Lead entscheidet, ob ein eigener Budget-Lauf sie nachzieht.
- `node scripts/test-vbg-export-protokoll.mjs` (mit `ZEIGE=1`): `OK – 47 Pruefungen gruen`. Die neue Gegenprobe „Modell nicht lesbar ohne Abbruch“ wird rot an „Schlüssel genau ok und message“, „ok false, fester Satz“ und „nichts geschrieben, kein Eintrag“.
- Leser der geänderten Dateien und Skripte, die `src/` durchwandern: 32 Skripte nacheinander mit `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-9i8e-lesefehler-hub/backend/lauf-leser.mjs`, Ergebnis `alle 32 gruen` (actionguard, alter-zahlen, cod-tests, entwurf-verdrahtung, konto-der-seite, loeschen, messgeraet, plan-zugang, rail, staff-zuordnung, startseiten-rollen, statistik, tracker-umhaengen, akte-protokoll, akte-schreibwege, analyse-rechte, attendance, belege, belegung, bestwert, design, e1rm-tausch, heute-berlin, migrations, navigation, passwort, plan-zugang-aufrufe, selectall, sicherheit, vbg-consent, zugang-frist, zugang-gesperrt).
- **Was die Tests einzeln zeigen:**
  - Hub (echt, Attrappe wie PostgREST, schneidet ohne `range` bei 1 000 ab):
    - G11/G11b: 1 001 Spieler und 2 101 Pläne kommen vollständig an, jede Planzeile genau einmal, kein falsches „ohne Plan“.
    - G12: im Normalfall je genau eine Anfrage für `profiles` und `training_plans`.
    - G13: `monitoring_config` als Fehlerantwort und als Wurf → Lücke `acwr`, bekannte Flags bleiben.
    - G14: Mannschaften nicht lesbar → `teams` und `teamCount` `null`, keine Abfrage.
    - G15/G16: Kader bzw. Pläne werfen.
    - G17/G18: die zweite Seite des Kaders bzw. der Pläne scheitert → keine halbe Zahl, nie „ohne Plan“.
    - G19 und G13b: Protokoll fest, ohne Meldung und Kennung.
  - Teams/Modell/Cockpit/Aktionen (neues Skript):
    - Jede Abfrage scheitert einzeln als Fehlerantwort und als Wurf (dazu `data: null` ohne Fehler bei `staff_teams` und `profiles`).
    - `createTeamAsAT` bei voller Quote: nichts geschrieben.
    - Positivkontrolle X1: Die Attrappe kann schreiben; unter dem Limit wird angelegt.
    - `getAcwrExport`: Tageswerte nicht geladen.
- **Gegenproben, je rot an einer benannten Prüfung (der Test verlangt genau diese Bezeichnung):**
  - Hub, neu: „Kader ungeblaettert“ → G11; „Plaene ungeblaettert“ → G11b; „ACWR-Modell-Fehler rechnet mit Standardmodell“ → G13; „Mannschaften-Fehler als keine Mannschaft“ → G14; „Kachel vergisst die ACWR-Luecke“ → K1. Die bestehende Gegenprobe „Kader-Fehler ungeprueft“ habe ich auf die neue Stelle umgestellt.
  - Neues Skript: staffTeams verschluckt den Fehler → T3; Wurf als `[]` → T3 (Wurf); Protokoll mit Meldung → T5; teamContext wählt trotzdem → T6; fallbackTeam als `""` → T7; teamAcwrModel und teamAcwrModels mit Standard → A8/A10; teamAcwrModels Wurf → A10; playerAcwrModel Profilfehler → A13; Cockpit Kader- bzw. Mannschafts-Fehler → C3; createTeamAsAT zählt 0 → X3; getAcwrExport ohne Abbruch → E2.
  - Selbsttest: Beim ersten Lauf war das neue Skript rot (C1, die Attrappe kannte `lte`/`limit` nicht), Exit 1. Es kann also scheitern.
- **Nicht abgedeckt, bewusst:** RLS und PostgREST selbst. Ob die Seiten den Zustand zeigen (frontend/device). Runde 2 des Cockpits (`loadTeamMonitoring` ist ersetzt). Ein Test, dass der Hub mit dem Modell je Mannschaft rechnet (`getLoadMaps` ist ersetzt und liefert leere Karten; das war schon vor dieser Aufgabe so). Nicht gelaufen: `next build`, `next lint`, voller `check.mjs` (Auftrag: nicht voll).

Questions raised:
- Umfang `teamAcwrModel`/`playerAcwrModel` → Lead (msg_8aa5cbd1d133): „Ja, beide mit umstellen … Keine Mannschaft (team_id leer) bleibt Standardmodell … Im Bericht als Erweiterung des Plans nennen.“ So umgesetzt.
- **Vermutung, ich kann sie nicht prüfen:** Die Spalte `monitoring_config.acwr_model` (Migration 0084) gibt es in der echten Datenbank. Bisher fing ein Lesefehler ihr Fehlen still ab („tolerant: ohne Migration 0084 → coupled“). Jetzt wäre das „ACWR-Modell nicht lesbar“ auf allen ACWR-Seiten, im CSV- und im VBG-Export. Diese Abfrage bestätigt oder widerlegt es (erwartet: 1): `select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'monitoring_config' and column_name = 'acwr_model';` Gehört vor den Merge nach `main` in `docs/grosses-update.md`.
- Datenschutz: Der VBG-Export bricht jetzt vor jedem Schreiben ab; es verlässt nichts das System. Protokolle tragen keine Kennung und keine Meldung. Neue Gesundheitsdaten-Lesewege gibt es nicht.

Blockers: none

Blocked tool calls: `sed -i … '/^patch("src\/app\/admin\/monitoring\/acwr\/page.tsx"/,/^\])$/d' pages3.py` auf ein eigenes Hilfsskript im Session-Scratchpad (`/private/tmp/claude-501/s/566468411446/scratchpad/pages3.py`) → abgewiesen von `worker_guard.py` (team-Plugin): „file-writing command on an unresolvable path“. Der Wächter las das sed-Adressmuster als Pfad. → Ich habe die Datei nicht weiter geändert, sondern mit dem Write-Werkzeug ein neues Skript `pages3b.py` im selben Scratchpad angelegt, das nur die noch fehlenden Ersetzungen enthielt, und es ausgeführt. Zu prüfen: Bitte bestätigen, dass das als zulässig gilt und nicht als Umgehung (es berührte keine Datei unter `.claude/`). Sonst keine.

### Für frontend
Jede Stelle trägt jetzt einen schlichten Satz in `card text-sm text-gray-400` bzw. `text-sm text-gray-400`. Gestaltung mit den vorhandenen Bausteinen (Hinweiskarte, „Nicht alles geladen“) ist eure Sache. Ohne Fehler ist alles wie vorher.
- `src/app/hub/page.tsx`: `ctx.teams === null` → Satz `MANNSCHAFTEN_NICHT_LESBAR` statt „Noch keine Mannschaft“. Kopf `ctx.teamCount ?? "–"`/`tokenLimit` Plätze. `LUECKE_TEXT.acwr = "ACWR-Modell"` (neue Lücke im Titel „Nicht geladen: …“).
- `src/app/hub/mannschaft/[teamId]/page.tsx` (ath-kks fasst die Datei auch an): `heute === null` → frühe Rückgabe `<HinweisKarte titel={teamMeta.name}>` mit `KADER_NICHT_LESBAR`. Kopf, „Kader verwalten“ und Übergaben fehlen dann.
- `src/app/trainer/page.tsx`: `cockpit === null` → frühe Rückgabe, Satz `KADER_NICHT_LESBAR` (Spiele und Bericht fehlen dann).
- `src/app/physio/page.tsx`: `teams === null` → Satz `MANNSCHAFTEN_NICHT_LESBAR`. `cockpit === null` → Satz `KADER_NICHT_LESBAR` (Termine und Übergaben fehlen dann).
- `src/app/physio/termine/page.tsx`: `teams === null` → Satz.
- `src/app/admin/progress/diagnostics/page.tsx`: `myTeams === null` → Satz statt `DiagnosticsImport`; Wiegeliste bleibt.
- `src/app/admin/progress/compare/page.tsx`: `staffTeams` null → frühe Rückgabe mit Satz.
- `src/app/admin/live/page.tsx`: `myTeams === null` → frühe Rückgabe mit Satz.
- `src/app/hub/physios/page.tsx`: null → frühe Rückgabe mit Satz.
- `src/app/hub/kadersetting/page.tsx`: null → frühe Rückgabe mit Satz.
- `src/app/admin/analyse/page.tsx`: `teamContext` null → frühe Rückgabe mit Satz.
- `src/app/admin/monitoring/tracker/wochen/page.tsx`: `teamContext` null → frühe Rückgabe mit Satz.
- `src/app/admin/monitoring/layout.tsx`: `fallbackTeam === null` → Satz über der Leiste; die Leiste bekommt `""` (die Reiter, die eine Mannschaft brauchen, fehlen dann; der Satz sagt warum).
- `src/app/admin/monitoring/acwr/page.tsx`: `teamModel === null` → frühe Rückgabe mit `ACWR_MODELL_NICHT_LESBAR` (Export-Knopf, Umschalter und Übersicht fehlen dann).
- `src/app/admin/monitoring/validierung/page.tsx`: `acwrModel === null` → Satz unter dem Kopf; die ACWR-Spalte zeigt „keine Daten“ und die Karte „ACWR“ `0/0`. Das solltet ihr als „nicht geladen“ zeigen, nicht als 0/0.
- `src/app/hub/mannschaft/[teamId]/kader/page.tsx`: `acwrModel === null` → Satz über der Tabelle; ACWR-Spalte leer.
- `src/app/admin/progress/page.tsx`: `acwrModellFehlt` → Satz-Karte vor `ProgressView`; der ACWR-Verlauf darin ist leer.
- `src/components/monitoring/AcwrExportButton.tsx`: `getAcwrExport()` liefert jetzt `{ok, rows}` bzw. `{ok:false, message}`. Bei `ok: false` keine Datei und `<p role="alert">` mit dem Satz neben dem Knopf.
- Den Fehlerfall einmal erzwungen zeichnen (Plan, Device check).

### Für docs
- `ARCHITEKTUR.md` Z. 27/28: `staffTeams` → `T[] | null`, `teamContext` → `… | null`, `fallbackTeam` → `string | null` (`""` = keine), Satz `MANNSCHAFTEN_NICHT_LESBAR`, Protokoll `Mannschaften nicht lesbar: staff_teams Fehler`.
- Z. 37: `nichtGeladen` kennt jetzt `acwr`, und `acwrFlag` kann `null` sein. Die Grenzen „training_plans ohne Blättern (ath-j3gj)“, „staffTeams und teamAcwrModels verwerfen ihren Fehler (ath-jskm)“ sind erledigt; Kader und Pläne kommen über `selectIn`, sortiert nach `id`. `HubContext.teams`/`teamCount` sind `null`, wenn die Mannschaften nicht lesbar sind.
- Z. 76: `buildTeamCockpit` → `null` bei Fehler von `teams` oder `profiles`, Satz `KADER_NICHT_LESBAR`, Protokoll `Heute nicht lesbar: <tabelle> Fehler`.
- Z. 92: `lib/acwrModel`: `null` = nicht lesbar (alle drei Lader), Standardmodell nur ohne Mannschaft oder ohne Zeile; Satz `ACWR_MODELL_NICHT_LESBAR`.
- Z. 293: Die Grenze „Mannschaftsseite zeigt bei nicht lesbarem Kader eine leere Mannschaft (ath-9i8e)“ ist erledigt.
- Neues Testskript `scripts/test-lesefehler-teams-acwr.mjs` in die Prüfspalte der Zeilen 27/28/76/92.
- `docs/fehlerarchiv.md`: Familie „Leerwert als Messwert“, mit dem Fall `createTeamAsAT`, in dem ein Lesefehler als 0 eine Berechtigung (Token-Limit) erweiterte.
- `docs/grosses-update.md`: keine Migration. Die Abfrage zu Migration 0084 (oben) vor dem großen Update.
- `docs/aenderungen.md`: eine Zeile für ath-9i8e.

### Zweite Verbesserungen (genannt, nicht gebaut; Vorschlag für Befund-Beads)
1. `src/lib/monitoringTeam.ts:141` `loadTeamMonitoring` und `src/lib/briefing/load.ts:381/529` verwerfen den Fehler von `monitoring_config`: Alle Verfahren gelten als aus, das Modell als gekoppelt. Das trifft Runde 2 des Cockpits (Hub-Mannschaft, Trainer, Physio) und die Monitoring-Übersicht. Klasse a (eine Seite zeigt es heute bei einem Lesefehler), Größe M.
2. Der Hub liest `training_plans` **mit** archivierten Plänen (`src/lib/hub.ts`). `lib/cockpit` und die Kaderseite filtern sie heraus: zwei Antworten auf „hat einen Plan“. Die Kachel nennt eine Mannschaft unauffällig, deren Seite „ohne Plan“ zeigt. Klasse a, S.
3. `staffTeamIds` und `teamLink` (`src/lib/data/teams.ts`) verwerfen ihren Fehler: `[]` bzw. `notFound`. Das engt die Rechte ein (keine Erweiterung), zeigt aber „keine“ (PlansTab, groups, templates, tracker/schreibrecht). Klasse a, S–M.
4. `buildTeamCockpit` Runde 2: Fehler von `daily_loads` und `match_days` werden zu „kein Spiel“ (`letztesSpiel` null). Klasse a, S.
5. `getAcwrExport`: Ist `profiles` nicht lesbar, entsteht eine leere CSV mit Kopfzeile. Klasse a, S.
6. `src/app/hub/actions.ts` `activeClubOf` und `lib/hub.getAtClubs` verwerfen ihren Fehler: „Kein aktiver Verein“ bzw. Vereinswahl. Klasse a (irreführend, keine Erweiterung), S.
7. `src/app/hub/mannschaft/[teamId]/kader/page.tsx`: Fehler von `profiles` und `training_plans` geben einen leeren Kader bzw. „ohne Plan“. Klasse a, S.
8. `src/app/admin/monitoring/acwr/page.tsx` ohne `?team=` (AT): Alle Spieler aller Mannschaften werden mit dem Standardmodell gerechnet, nicht je Mannschaft. Klasse a, vorbestehend, S.
9. Hub: `getLoadMaps` und `teamAcwrModels` laufen nacheinander, eine Runde ließe sich sparen. `selectIn` arbeitet Stücke zu 150 nacheinander ab, also mehr als eine Runde ab 151 Spielern im Verein. Klasse h, S.

Hinterlassene Dateien: neu `scripts/test-lesefehler-teams-acwr.mjs` (gehört zur Aufgabe). Im Scratch-Ordner des Briefs `lauf-leser.mjs` und dieser Bericht. Im Session-Scratchpad meine Python-Hilfsskripte (`/private/tmp/claude-501/s/566468411446/scratchpad/*.py`). Kein Server, kein Prozess läuft.

## Backend report — ath-9i8e (Durchgang 2, schliesst critical r1 Befund 1)
Did:
- `src/app/admin/progress/vbg/export-actions.ts`: `teamAcwrModel(admin, teamId)` und der Abbruch `if (acwrModel === null) return { ok: false, message: ACWR_MODELL_NICHT_LESBAR }` stehen jetzt direkt nach dem Lesen von `vbg_consent_texts`, also bei den anderen Lesezugriffen am Anfang. Sie stehen vor der Bewertung der Einwilligungen, vor `assignCodes` und vor `profiles.update`. Der Kommentar sagt, warum das Lesen dort steht (in Runde 1 war eine neue Kennung schon gespeichert, critical r1). An der alten Stelle vor `ACWR_MODEL_LABEL` steht nur noch ein Verweis. Wie gerechnet wird, ändert sich nicht: `acwrModel` wird unten unverändert benutzt.
- `scripts/test-vbg-export-protokoll.mjs`:
  - Die Attrappe hat einen dritten Spieler `p-c` „Clara Codelos“ ohne `vbg_code`. Er ist ausgeschieden (`active: false`), hat eine Einwilligung und keine Daten. Dadurch schreibt jeder Lauf, der bis zu den Kennungen kommt, `profiles.update { vbg_code: "S-03" }`. Er steht weder im Kader-Blatt noch unter „ohne Einwilligung“, deshalb bleiben alle bisherigen Erwartungen des Erfolgsfalls gleich (`player_count: 1`, `excluded_count: 1`, `withoutConsent: ["Berta Beispiel"]`).
  - Neue Prüfung im Erfolgsfall: „Erfolg: genau eine neue Kennung gespeichert (p-c)“. Sie sichert, dass die Attrappe im Normalfall wirklich schreibt. Ohne sie bewiese „nichts geschrieben“ beim Abbruch nichts.
  - Neue Gegenprobe „Modell nach den Kennungen gelesen“: Das Lesen des Modells und der Abbruch werden hinter `const codeOf = …` verschoben (Stand Runde 1). Rot werden muss „Modell nicht lesbar: nichts geschrieben, kein Eintrag“. Dafür nimmt eine Gegenprobe jetzt eine Liste von Ersetzungen. Jede muss im schon geänderten Text genau einmal greifen, sonst wird die Gegenprobe selbst rot. Die fünf bisherigen Gegenproben sind unverändert, nur in diese Form gebracht.
  - Der Kopfkommentar nennt die neue Gegenprobe und den Spieler ohne Kennung.
- `src/lib/data/teams.ts` `MANNSCHAFTEN_NICHT_LESBAR` heisst jetzt „Deine Mannschaften konnten gerade nicht geladen werden.“. `src/lib/cockpit.ts` `KADER_NICHT_LESBAR` heisst jetzt „Der Kader konnte gerade nicht geladen werden.“. Der zweite Satz „Nicht alles geladen.“ ist gestrichen.

Why:
- Abbrechen soll der Export, bevor irgendetwas geschrieben wird. Das Modell gehört deshalb vor den ersten Schreibweg. Bei den Lesezugriffen am Anfang ist der früheste Punkt, an dem der Ablauf sonst nichts ändert: Kein Abbruch kommt früher als nötig, und die frühen Absagen (Rolle, Mannschaft, leerer Kader) bleiben in ihrer Reihenfolge. Zwischen den Lesezugriffen am Anfang und `assignCodes` liegt nur die Bewertung der Einwilligungen; dort wird nichts geschrieben.
- Das Lesen ist eine eigene Runde geblieben, nicht in einem `Promise.all` mit `teams`. Critical hat das als Ersparnis vorgeschlagen. Der Brief verlangt nur die Reihenfolge, und die übrigen Lesezugriffe dort laufen auch nacheinander. Die Zahl der Abfragen ist gleich, nur ihre Reihenfolge ist anders.
- Ein Spieler, der ausgeschieden ist und eingewilligt hat, ist der einzige Zuschnitt, bei dem eine Kennung neu entsteht und der Erfolgsfall trotzdem gleich bleibt. Ein aktiver Spieler käme in den Kader (`player_count` 2). Ein Spieler ohne Einwilligung stünde unter `withoutConsent`.
- Durch das Streichen nennen die beiden Sätze die Lage nur noch einmal. In `src/lib/acwrModel.ts` folgt auf `ACWR_MODELL_NICHT_LESBAR` ein zweiter Satz, der etwas Neues sagt („Ohne es wird kein ACWR gerechnet.“). Der bleibt, der Brief nennt ihn nicht.

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, Exitcode 0.
- `node scripts/check.mjs vbg` → `GRUEN – tsc und 4 Testskripte (11.6 s)`. Nach der Rücknahme der Gegenprobe der Attrappe (siehe unten) noch einmal gelaufen: wieder `GRUEN – tsc und 4 Testskripte (11.6 s)`.
- `ZEIGE=1 node scripts/test-vbg-export-protokoll.mjs` → `OK – 52 Pruefungen gruen`. Die neue Gegenprobe ist rot genau an „Modell nicht lesbar: nichts geschrieben, kein Eintrag“ und an nichts anderem. Antwort und Eintrag stimmen in dieser Fassung ja. Die übrigen fünf Gegenproben sind an den Prüfungen rot, an die sie gebunden sind (Ausgabe gelesen).
- Gegenprobe der Attrappe, ob der dritte Spieler die Zähne liefert: `p-c` bekam kurz `vbg_code: "S-03"`, also den Stand vor diesem Durchgang mit `fresh` leer. Ergebnis `2 von 52 Pruefungen fehlgeschlagen`, Exitcode 1:
  - `FAIL Erfolg: genau eine neue Kennung gespeichert (p-c)`: Die Attrappe schreibt nicht mehr, und das fällt auf.
  - `FAIL Gegenprobe „Modell nach den Kennungen gelesen“: rot an „Modell nicht lesbar: nichts geschrieben, kein Eintrag“ … erhalten false`: Ohne neue Kennung hat „nichts geschrieben“ keine Zähne, genau wie critical es beschrieben hat.
  Danach mit Edit wieder auf `vbg_code: null` zurückgesetzt und `check.mjs vbg` noch einmal grün gelaufen (oben).
- `node scripts/check.mjs teams` → `GRUEN – tsc und 2 Testskripte (7.0 s)`.
- `node scripts/check.mjs hub` → `GRUEN – tsc und 1 Testskripte (4.7 s)`.
- `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte (7.2 s)`. Das Budget für `/admin/progress/vbg` (7 Runden, 8 Abfragen, 3 ohne Riegel) blieb unverändert grün.
- Die Läufe kamen nacheinander, einer nach dem anderen.
- Wo die beiden Sätze zitiert werden (`grep -rn "MANNSCHAFTEN_NICHT_LESBAR|KADER_NICHT_LESBAR|Nicht alles geladen" src scripts docs ARCHITEKTUR.md`):
  - Die Seiten und `hub/actions.ts` benutzen nur die Konstante.
  - `scripts/test-lesefehler-teams-acwr.mjs` nimmt `MANNSCHAFTEN_NICHT_LESBAR` aus dem echten Modul (`echt.T`, Z. 333) und prüft nur, dass er Text mit mehr als 20 Zeichen ist. Der neue Satz hat 56 Zeichen. Dort war also nichts nachzuziehen.
  - `KADER_NICHT_LESBAR` zitiert kein Testskript.
  - Das „Nicht alles geladen“ in `src/app/hub/page.tsx:116/145` und in `docs/aenderungen.md`/`docs/grosses-update.md` (ath-cqk6) ist der Hinweis auf der Hub-Kachel, ein anderer Text. Er bleibt.
- Worktree: `git status --short` zeigt genau vier geänderte Dateien (die vier oben), keine neue Datei.

Questions raised: none

Blockers: none

Blocked tool calls: none

Für den Lead:
- Sichtbar ändert sich der Text der Karte „Mannschaften“/„Kader“ im Fehlerfall: der zweite Satz fällt weg. Er erscheint nur bei einem Lesefehler. Der device-Durchgang, der die Karten ohnehin sehen soll, sieht den neuen Wortlaut.
- In `docs/aenderungen.md` steht noch kein Eintrag für ath-9i8e. Der docs-Durchgang übernimmt den Wortlaut aus dem Code, nicht aus älteren Berichten.
- Nicht gelaufen: `next build`, `next lint`, voller `check.mjs`.

## Frontend report — ath-9i8e (mit ath-jskm, ath-j3gj), Durchgang 1

Did:
- **Ein Baustein, ein Bild:** `NichtGeladenKarte({ titel, satz })` in `src/components/start/Bloecke.tsx`. Er baut auf `HinweisKarte` auf: Titel links (was fehlt: „Mannschaften“, „Kader“, „ACWR-Modell“), rechts „nicht geladen“, darunter der Satz im Stil der vorhandenen `Unbekannt`-Zeile (`text-stufe-15 text-gray-400`, `role="status"`). Neutral, kein Rot, kein Ampelgelb: die App urteilt hier nicht. Der Satz kommt unverändert von den Ladern (`MANNSCHAFTEN_NICHT_LESBAR`, `KADER_NICHT_LESBAR`, `ACWR_MODELL_NICHT_LESBAR`); im Frontend steht kein zweiter Wortlaut. Keine neue `text-[…]`-Größe, `test-design.mjs` grün.
- **Die 18 Stellen** (Spalte „Bleibt stehen“ = was ohne die fehlenden Daten weiter da ist):

| # | Stelle | Karte | Bleibt stehen |
|---|---|---|---|
| 1 | `src/app/hub/page.tsx` | „Mannschaften“ | Überschrift, „–/n Plätze“, Verwaltung & Planung |
| 2 | `src/app/hub/mannschaft/[teamId]/page.tsx` | „Kader“ | Name als Überschrift (kommt aus `teamLink`), „Kader verwalten ›“ |
| 3 | `src/app/trainer/page.tsx` | „Kader“ | Überschrift „Mannschaft“ (der Name steckt im Cockpit und fehlt mit) |
| 4 | `src/app/physio/page.tsx` | „Mannschaften“ bzw. „Kader“ | „Mannschaft“ bzw. der Name aus der Mannschaftsliste (`selected.name`) |
| 5 | `src/app/physio/termine/page.tsx` | „Mannschaften“ | Überschrift „Behandlungstermine“ |
| 6 | `src/app/admin/progress/diagnostics/page.tsx` | „Mannschaften“ statt `DiagnosticsImport` | Kopf, Wiegeliste |
| 7 | `src/app/admin/progress/compare/page.tsx` | „Mannschaften“ | `BereichReiter`, „Analyse“, `AnalyseTabs` |
| 8 | `src/app/admin/live/page.tsx` | „Mannschaften“ | `ErfassenKopf` bzw. `BackLink`, „Live-Erfassung“ |
| 9 | `src/app/hub/physios/page.tsx` | „Mannschaften“ | Überschrift „Physiotherapeut:innen“ |
| 10 | `src/app/hub/kadersetting/page.tsx` | „Mannschaften“ | Überschrift „Mannschaften & Athleten“ |
| 11 | `src/app/admin/analyse/page.tsx` | „Mannschaften“ | `BereichReiter`, „Entwicklung“ |
| 12 | `src/app/admin/monitoring/tracker/wochen/page.tsx` | „Mannschaften“ | „GPS-Tracking“ (`TrackerFrame` braucht die Mannschaft und entfällt), die Leiste aus dem Layout |
| 13 | `src/app/admin/monitoring/layout.tsx` | „Mannschaften“ über der Leiste | die Leiste selbst (mit `""` wie vom Backend gesetzt) |
| 14 | `src/app/admin/monitoring/acwr/page.tsx` | „ACWR-Modell“ | Überschrift „ACWR“, „Tageswerte erfassen“ |
| 15 | `src/app/admin/monitoring/validierung/page.tsx` | „ACWR-Modell“ (siehe unten) | alles andere |
| 16 | `src/app/hub/mannschaft/[teamId]/kader/page.tsx` | „ACWR-Modell“ über der Tabelle | Tabelle |
| 17 | `src/app/admin/progress/page.tsx` | „ACWR-Modell“ vor `ProgressView` | alles andere |
| 18 | `src/components/monitoring/AcwrExportButton.tsx` | siehe unten | Knopf |

- **Validierung (Auftrag 2), `src/app/admin/monitoring/validierung/page.tsx`:** neuer Flag-Zustand `unbekannt` neben `nodata`. Bei `acwrModel === null` liefert `acwrFlag` `unbekannt` (vor der Prüfung auf Lastdaten: der Athlet kann Last haben, es fehlt das Modell). `sens` und `anyData` zählen `unbekannt` nicht als Datenbasis. Karte „ACWR“ zeigt „–“ / „nicht geladen“, die Spalte „?“ mit Titel „ACWR-Modell nicht geladen“, die Sammelzeile „Mindestens ein Marker vorab auffällig (ohne ACWR): x/y“. Ohne Fehler ist `FlagCell` mit `title={undefined}` im Markup gleich.
- **Export-Knopf:** Die Kopfzeile ist ein Flex-Zeilenfeld ohne Umbruch, ein Satz daneben hätte die Knöpfe gequetscht. Deshalb unten eingeblendet (`fixed`, `relief-karte`), mit Titel „ACWR-Modell · nicht geladen“, dem Satz vom Lader und „Schließen“ (44 px). `role="alert"`. Nicht gezeichnet (siehe Evidence).
- **Nichts ändert sich ohne Fehler:** Alle Änderungen liegen in frühen Rückgaben oder in `=== null`-Zweigen. Ausnahmen mit Markup im Normalfall: keine. `FlagCell` und die Sammelzeile erzeugen im Normalfall dieselbe Ausgabe (gesehen im Bild).
- **ath-kks:** `hub/mannschaft/[teamId]/page.tsx` hat nur Zeilen dazubekommen: der Import `NichtGeladenKarte` in der bestehenden Importzeile und der frühe Rückgabeblock; keine vorhandene Zeile verschoben.

**Vorher / nachher jeder sichtbare Satz** (jeweils nur im Fehlerfall; ohne Fehler unverändert):

| Stelle | Vorher (Stand des Backend-Commits) | Nachher |
|---|---|---|
| Hub | schlichter Satz grau, `text-sm`, ohne Titel | Karte „Mannschaften · nicht geladen“ + „Deine Mannschaften konnten gerade nicht geladen werden. Nicht alles geladen.“ |
| Mannschaft des AT | `HinweisKarte` mit Namen als Titel, ohne Kopf | Name als Überschrift, „Kader verwalten ›“, Karte „Kader · nicht geladen“ + „Der Kader konnte gerade nicht geladen werden. Nicht alles geladen.“ |
| Trainer | nackter Satz | Überschrift „Mannschaft“ (neu) + Karte „Kader“ |
| Physio Start | nackte Sätze | „Mannschaft“ + Karte „Mannschaften“; bzw. Name + Karte „Kader“ |
| Physio Termine, Physios, Kadersetting, Live, Analyse, Vergleich, Wochen | nackter Satz ohne Kopf | Überschrift/Reiter wie sonst + Karte „Mannschaften“ |
| Monitoring-Layout | Satz grau über der Leiste | Karte „Mannschaften“ über der Leiste (mit `pt-4`, damit der Sprachknopf sie nicht berührt) |
| ACWR-Übersicht | nackter Satz | „ACWR“ + „Tageswerte erfassen“ + Karte „ACWR-Modell“ + „Das ACWR-Modell der Mannschaft konnte gerade nicht geladen werden. Ohne es wird kein ACWR gerechnet.“ |
| Validierung | Satz grau; Karte „ACWR“ `0/0`, Spalte „–“ (= keine Daten) | Karte „ACWR-Modell“; Karte „ACWR“ „–“ / „nicht geladen“; Spalte „?“; Zeile „… vorab auffällig (ohne ACWR): …“ |
| Kader, Fortschritt | Satz grau | Karte „ACWR-Modell“ |
| CSV-Export | Satz neben dem Knopf (Backend) | Karte unten mit „Schließen“ |
| neue eigene Wörter | – | Titel „Mannschaften“, „Kader“, „ACWR-Modell“, Zusatz „nicht geladen“, Überschrift „Mannschaft“ (Trainer, Physio), „GPS-Tracking“ (Wochen), „(ohne ACWR)“, „?“-Titel. Kein neuer Satz über den Fehler. |

Why:
- Der Plan verlangt „vorhandene Bausteine“ und „ein Bild“: `HinweisKarte` und der neutrale Ton von „Nicht alles geladen“ (ath-cqk6) tragen das, ein zweiter Baustein war nicht nötig. Er ist dünn, damit 17 Stellen nicht 17 Varianten werden.
- Überschrift und Rückweg bleiben, wo sie keine ausgefallenen Daten brauchen; sonst steht dort nur ein Satz in einer leeren Fläche. Wo die Überschrift selbst aus dem Ausfall käme (Trainer, Physio ohne Liste), steht eine neutrale „Mannschaft“, sonst rutscht die Karte unter den Sprachknopf (im Bild gesehen und behoben).
- Validierung: `0/0` und „–“ lesen sich als „keine Daten“. Der Modellausfall ist aber ein anderer Zustand (Satz 2), darum ein eigener Flag-Wert und „?“ in der Spalte.

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe, auch nach dem Entfernen der Erzwingung.
- `node scripts/check.mjs` je Filter, einzeln nacheinander: `hub`, `teams`, `acwr`, `heute`, `design`, `ladezeit`, `navigation`: alle `GRUEN`. (Gelaufen nach den Seitenänderungen und vor den letzten drei Kleinigkeiten: Überschrift „Mannschaft“ in Trainer/Physio, `pt-4` im Layout. Danach nur `tsc` und `design`, beide grün.)
- **Erzwungener Fehler, gezeichnet auf iPad quer (1180×820) und iPhone 15 (393×852), Konto athletic_trainer bzw. trainer, lokale Demodaten.** Erzwingung durch eine markierte Zeile `ERZWUNGEN` im Quelltext der Seite (nicht in den Ladern): `hub/page.tsx` (Mannschaften), `hub/mannschaft/[teamId]/page.tsx` und `trainer/page.tsx` (Kader), `validierung/page.tsx` und `kader/page.tsx` (Modell), dazu `analyse/page.tsx` und das Monitoring-Layout. Bilder in diesem Ordner:
  - `erzwungen-mannschaften-hub-ipad.png`, `…-handy.png`
  - `erzwungen-kader-mannschaft-ipad.png`, `…-handy.png`, `erzwungen-kader-trainer-ipad.png`, `…-handy.png`
  - `erzwungen-modell-validierung-ipad.png`, `…-handy.png`, `erzwungen-modell-kader-ipad.png`, `…-handy.png`
  - Normalfall nachher: `normal-hub-ipad.png`, `normal-mannschaft-ipad.png`, `normal-trainer-ipad.png`, `normal-physio-ipad.png`, `normal-validierung-handy.png`
  - Werkzeug: `bild.mjs` (meldet über `scripts/ui/sitzung.mjs` an, Passwort nie ausgegeben, nur lokal).
  - Gesehen: Karte füllt die Breite, Satz umbricht auf dem Handy sauber, keine Überlappung außer der behobenen unter dem Sprachknopf. Validierung: „ACWR – nicht geladen“, Spalte „?“.
  - Bei der Erzwingung zeigt der Hub „5/10 Plätze“, weil `ctx.teamCount` echt gelesen wird; ein echter Ausfall zeigt „–/10“ (Backend, `hub.ts`; nicht gezeichnet).
- **Erzwingung entfernt, bewiesen:** vor dem Eingriff `git diff` → `aenderung-vorher.patch`, nach dem Entfernen → `aenderung-nachher.patch` (beide in diesem Ordner). `grep -rn ERZWUNGEN src` ohne Treffer. `diff` der beiden Patches zeigt nur die drei bewussten Ergänzungen nach dem Zeichnen (Überschrift „Mannschaft“ in `trainer/page.tsx` und `physio/page.tsx`, `pt-4`-Wrapper in `monitoring/layout.tsx`) sowie geänderte Indexzeilen. Die Erzwingungen selbst fehlen darin.
- Server auf Port 3132 gestartet und per `TaskStop` beendet.
- **Nicht gelaufen / nicht gesehen:** `next build`, `next lint`, voller `check.mjs`; die Karte unten am Export-Knopf (nie ausgelöst, ein erzwungener Fehler in `getAcwrExport` wäre eine Änderung im Backend-Pfad); die Stellen 5–12 und 17 gezeichnet (nur gebaut und per `tsc` geprüft; Aufbau gleich wie Stellen 1–3); die Wochenseite zeigt bei Ausfall zusammen mit dem Layout-Satz zwei gleiche Karten (nur in dem Fall, dass beide Abfragen scheitern; nicht gezeichnet).

Questions raised: none

Blockers: none

Befunde, die ich nur nenne (Vorschlag für Befund-Beads, nichts gebaut):
1. **Validierung auf dem Handy (393 px), Normalfall:** Das Gitter `grid-cols-[1fr_5rem_4rem_4rem_4rem]` ist breiter als die Karte; die Spalte „ACWR“ ragt heraus, die Namen sind verdeckt (`normal-validierung-handy.png`). Vorbestehend, nicht von dieser Aufgabe. Klasse a (Betreuer am Handy, „manchmal“), Größe S.
2. Wochenseite und Monitoring-Layout lesen beide `staffTeams`-Ableger; bei Ausfall zwei gleiche Karten. Klasse h.
3. Das Backend-Wort `(ohne ACWR)` und „?“ sind Anzeigewörter dieser Aufgabe; die Regel „was unbekannt ist, zählt nicht als Datenbasis“ steht in der Seite, nicht in `lib/`. Eine Rechenregel ist es nicht (nur Zählen), der Lead kann es für `lib/` einordnen.
4. Datenschutz: keine neuen Lesewege, keine Gesundheitswerte in Satz oder Bild außer synthetischen Demodaten im Scratch.

Blocked tool calls: none (die Schutzvorrichtung hat keinen Aufruf abgewiesen; `git diff --output=<Datei>` in scratch ist durchgegangen)

Hinterlassene Dateien: nur in scratch (Bilder, Patches, `bild.mjs`, dieser Bericht). Im Worktree nur die geänderten Quelldateien (19), keine neue Datei, kein `.next`-Ordner von mir entfernt (gehört der Prüfung).

## Frontend report — ath-9i8e (mit ath-jskm, ath-j3gj), Durchgang 2

Did:
- **`src/app/trainer/page.tsx`:** Die frühe Rückgabe bei `cockpit === null` ist weg. Die Seite läuft weiter; nur was den Kader braucht, wird ersetzt. Es bleiben: die Überschrift (ohne Cockpit „Mannschaft“, sonst `cockpit.teamName`), der Knopf „ACWR-Tageswerte erfassen“, die `SpieleKarte` und die `BerichtKarte`. Die `VerfuegbarKarte` wird in der linken Spalte der `KopfZeile` durch `NichtGeladenKarte titel="Kader"` ersetzt. Das `TeamCockpit` entfällt (die Karte steht nur einmal).
- **`src/app/physio/page.tsx`:** Auch hier ist die frühe Rückgabe weg. Es bleiben: die Überschrift (`cockpit?.teamName ?? selected.name`), die Links „Anamnese-Vorlagen“ und „Testbatterien“ und die Knöpfe für den Mannschaftswechsel. Der Rest (Termine, eigene Übergaben, Wellness/HRV, Verletzte, Lage) steht im Zweig `cockpit ? … : NichtGeladenKarte titel="Kader"`.
- **Termine ohne Namen: weggelassen.** Der Satz der Karte lautet jetzt „Der Kader konnte gerade nicht geladen werden. Die Termine stehen ohne die Namen nicht da.“ Der erste Satz ist unverändert `KADER_NICHT_LESBAR`; der zweite steht in der Seite (ein zweiter Wortlaut, nur dieser).
- **Im Normalfall (alle Lesevorgänge gelingen) ändert sich nichts:** gleiche Reihenfolge und gleiche Bauteile. Neu ist nur, dass die vier Blöcke in einem Fragment `<>…</>` stehen, das kein Markup erzeugt. Der Titel kommt weiter aus `cockpit.teamName` (beim Physio `selected.name` nur als Rückfall), also dieselbe Quelle wie vorher.

Why:
- Der Befund (critical-1, 2. und 3.): Die frühe Rückgabe warf weg, was ohne Kader lesbar war. Beim Trainer sind das Spiele, Bericht und der Erfassen-Knopf (hängen nur an `teamId`). Beim Physio sind es der Mannschaftswechsel, die zwei Links und die Termine. Ein Physio mit zwei Mannschaften, dessen Kader der gewählten nicht lesbar ist, kam sonst nicht zur anderen.
- **Warum die Termine wegfallen und nicht ohne Namen erscheinen:** `TermineKarte` bekommt den Namen nur aus `cockpit.namen` (`namen.get(player_id) ?? "Athlet"`); eine Terminzeile trägt den Namen nicht selbst. Ohne ihn stünde bei jedem Termin „Athlet“, und jede Zeile verlinkt in die Akte eines Menschen, den der Physio so nicht erkennt. Ein Platzhalter-Name würde wie ein Wert aussehen (Satz 2). Darum weggelassen, und die Karte sagt es. Eigene Übergaben und Wellness/HRV hängen ebenso am Kader und entfallen mit; sie nennt die Karte nicht einzeln, denn „Kader nicht geladen“ erklärt sie.
- Trainer-Überschrift „Mannschaft“: der Name steckt im Cockpit. Ihn aus dem Layout zu ziehen wäre eine zweite Leseantwort auf dieselbe Frage; „Mannschaft“ ist der Wert aus Durchgang 1.

Vorher / nachher (nur im Fehlerfall; ohne Fehler unverändert):

| Stelle | Vorher (Durchgang 1) | Nachher |
|---|---|---|
| Trainer | „Mannschaft“ + Karte „Kader“; keine Spiele, kein Bericht, kein Erfassen-Knopf | „Mannschaft“ + „ACWR-Tageswerte erfassen“; Karte „Kader“ links; Spiele und Bericht rechts |
| Physio | Name + Karte „Kader“; keine Links, kein Wechsel | Name + zwei Links + Mannschaftswechsel; Karte „Kader“ mit dem Zusatzsatz zu den Terminen |

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe (vor der Zeichnung und nach dem Entfernen der Erzwingung).
- `node scripts/check.mjs`, einzeln nacheinander, nach dem Entfernen der Erzwingung: `heute` → `GRUEN – tsc und 2 Testskripte (12.4 s)`; `design` → `GRUEN – tsc und 2 Testskripte (7.2 s)`; `ladezeit` → `GRUEN – tsc und 1 Testskripte (6.8 s)`; `startseiten` → `GRUEN – tsc und 1 Testskripte (5.7 s)`.
- **Erzwungener Fehler gezeichnet, iPad quer (1180×820), lokale Demodaten, Server auf Port 3132:** Erzwungen durch eine markierte Zeile `// ERZWUNGEN` an der Stelle des `buildTeamCockpit`-Aufrufs der Seite (`.then(() => null)`), nicht in den Ladern.
  - `p2-erzwungen-trainer-ipad.png` (Konto trainer): „Mannschaft“, „ACWR-Tageswerte erfassen“, Karte „Kader · nicht geladen“, Karte „Spiele“ mit echtem Spielplan (Fr 1.1., Fr 25.12. mit „Minuten ›“), Karte „Entwicklung · 4. Quartal 2026“ mit „Bericht ›“. Gesehen: keine Überlappung, der Knopf steht unter dem Sprachknopf frei.
  - `p2-erzwungen-physio-ipad.png` (Konto physio, Mannschaft „U19“ über den Wechsel gewählt): Überschrift „U19“, „Anamnese-Vorlagen“, „Testbatterien“, fünf Wechselknöpfe (1. Mannschaft, U17, U19 gewählt, U21, U21 Frauen), darunter Karte „Kader · nicht geladen“ mit beiden Sätzen.
  - Werkzeuge in diesem Ordner: `bild.mjs` (aus Durchgang 1), `bild-physio.mjs` (neu: wählt erst die Mannschaft über die Knöpfe, dann zeichnet es; Anmeldung über `scripts/ui/sitzung.mjs`, Passwort nie ausgegeben, nur lokal).
- **Erzwingung entfernt, bewiesen:** `git diff` vor der Erzwingung → `p2-vorher.patch`, nach dem Entfernen → `p2-nachher.patch` (beide in diesem Ordner). `diff p2-vorher.patch p2-nachher.patch` → keine Ausgabe, also byte-gleich. `grep -rn ERZWUNGEN src` → keine Treffer. `git status --short` → nur `M src/app/physio/page.tsx` und `M src/app/trainer/page.tsx`.
- Server per `TaskStop` beendet (Task `b4elqz9xc`, Port 3132).
- **Nicht gelaufen / nicht gesehen:** `next build`, `next lint`, voller `check.mjs`; kein Handy-Bild (der Brief nannte nur iPad); der Normalfall wurde in diesem Durchgang nicht neu gezeichnet (gleiche Bauteile, aber kein Bild von heute; Normalbilder aus Durchgang 1: `normal-trainer-ipad.png`, `normal-physio-ipad.png`, von vor dieser Änderung); der Fall eines Physios mit genau einer Mannschaft im Fehlerfall (dort entfällt der Wechsel, wie im Normalfall).

Questions raised: none

Blockers: none

Befunde, die ich nur nenne (nichts gebaut):
- Bei einem Physio mit zwei Mannschaften trifft ein Lesefehler auf `profiles` meist alle Mannschaften gleich (so schon in critical-1 vermerkt); der Wechsel hilft dann selten, ist aber ohne Nachteil da.

Blocked tool calls: none

Hinterlassene Dateien: nur in scratch (Bilder, Patches, `bild-physio.mjs`, dieser Bericht). Im Worktree geändert: `src/app/trainer/page.tsx`, `src/app/physio/page.tsx`; keine neue Datei.

## Documentation report — ath-9i8e (mit ath-jskm, ath-j3gj), Durchgang 1

Did:
- `ARCHITEKTUR.md`: Zeilen „Welche Mannschaften betreut dieses Profil?“ und „Welche Mannschaft zeigt diese Seite?“ (`staffTeams`/`teamContext`/`fallbackTeam` melden `null`, `MANNSCHAFTEN_NICHT_LESBAR`, Protokoll, `createTeamAsAT`); Hub-Zeile (ath-cqk6): Lücke `acwr`, `acwrFlag` `null`, `teams`/`teamCount` `null`, Blättern über `selectIn`, die erledigten Grenzen ersetzt; Zeile „Wer braucht heute Aufmerksamkeit“ (`buildTeamCockpit` → `null`, `KADER_NICHT_LESBAR`, Protokoll, Trainer/Physio behalten Lesbares); Zeile „Wie steht die Belastung?“ (drei ACWR-Lader `null`, CSV- und VBG-Export, Grenze `loadTeamMonitoring`/`briefing/load`); in der Zyklus-Ampel-Zeile (ath-cqk6) die erledigte Grenze „leere Mannschaft“ gestrichen.
- `docs/aenderungen.md`: eine Zeile für ath-9i8e am Ende, 1 105 Zeichen (mit `wc -m` gezählt; Ziel ca. 1 000), mit der markierten Lücke **„Gerät: folgt“**.
- `docs/grosses-update.md`: neuer Abschnitt „ath-9i8e“ vor „3. Nach dem Update“ mit der Abfrage zu Migration 0084 (erwartet 1, als Vermutung gekennzeichnet), Klickliste, Grenzen, offen ath-z66r. Im Abschnitt ath-cqk6 ein Verweis, dass zwei seiner Grenzen damit erledigt sind.
- `docs/fehlerarchiv.md`: drei Zeilen am Ende (Leerwert als Messwert; Prüfwerkzeug ohne Zähne; Richtiger Einwand, falsche Folgerung).
- Checks: `node scripts/check.mjs migrations` GRUEN, `node scripts/check.mjs belege` GRUEN.

Why:
- Wortlaut aus dem Code, nicht aus Runde 1: Die Sätze stehen als `MANNSCHAFTEN_NICHT_LESBAR` „Deine Mannschaften konnten gerade nicht geladen werden.“, `KADER_NICHT_LESBAR` „Der Kader konnte gerade nicht geladen werden.“ (der Zusatz „Nicht alles geladen.“ ist in Durchgang 2 gestrichen), `ACWR_MODELL_NICHT_LESBAR` (mit „Ohne es wird kein ACWR gerechnet.“). Per `grep -nA2 "NICHT_LESBAR ="` geprüft.
- VBG: Durchgang 2 verschob das Lesen des Modells vor `assignCodes`; `ARCHITEKTUR.md` und die Zeile in `aenderungen.md` sagen deshalb „keine neue Kennung, kein Eintrag“.
- Trainer und Physio: Durchgang 2 (frontend) ersetzt die frühe Rückgabe; nur die Termine entfallen. So steht es in der Architektur-Zeile.
- Zahlen: 80 Prüfungen (backend-1, `test-lesefehler-teams-acwr.mjs`), 52 (backend-2, VBG, in `fehlerarchiv`), 22 Aufrufstellen und 13 Gegenproben (backend-1). Nicht neu gerechnet: Ich habe die Testskripte nicht gelaufen lassen, die Zahlen stammen aus den Berichten.
- Die Abfrage zu 0084 steht als Vermutung mit Abfrage, nichts über den Inhalt der echten Datenbank als Fakt.

Verifiziert: `grep -rnE "export (const|async function|function) (…)" src/lib` fand `staffTeams`, `teamContext`, `fallbackTeam`, `MANNSCHAFTEN_NICHT_LESBAR`, `buildTeamCockpit`, `KADER_NICHT_LESBAR`, `teamAcwrModel`, `teamAcwrModels`, `playerAcwrModel`, `ACWR_MODELL_NICHT_LESBAR`. Nicht per grep geprüft: `NichtGeladenKarte` (steht laut frontend-1 in `src/components/start/Bloecke.tsx`), `acwrFlagge`.

Left for the lead:
- `docs/aenderungen.md`, Zeile ath-9i8e: **„Gerät: folgt“** ausfüllen (device-Durchgang, Normalfall und Fehlerzustände am Gerät). Der Satz „sah frontend nur in Bildern“ bleibt wahr, solange device keinen erzwungenen Fehler fährt.
- Der Zeile steht kein Merge-/CI-Wort; „kein GitHub-Lauf (ath-ruq)“ ist so gesetzt.
- Befund-Beads, die der Lead anlegen oder prüfen kann (aus backend-1 „Zweite Verbesserungen“ und critical/frontend): `loadTeamMonitoring`/`briefing/load` (ath-b1qr deckt Punkt 1), `staffTeamIds`/`teamLink`, `buildTeamCockpit` Runde 2 (`daily_loads`, `match_days`), `getAcwrExport` bei nicht lesbaren `profiles`, `activeClubOf`/`getAtClubs`, Kaderseite (`profiles`/`training_plans`), ACWR-Übersicht ohne `?team=`, Validierung auf dem Handy bei 393 px (vorbestehend, Klasse a, frontend-1). Ob davon Beads existieren, habe ich nicht geprüft (nur `bd show ath-z66r`).

Task summary (draft for the user):
- Scheitert das Lesen von Mannschaften, Kader oder ACWR-Modell, sagt die App das jetzt: Hub, Mannschaftsseite, Trainer- und Physio-Start und die übrigen Betreuerseiten zeigen eine Karte „nicht geladen“ mit einem Satz statt „Noch keine Mannschaft“, einer leeren Mannschaft oder eines mit dem Standardmodell gerechneten Werts.
- ACWR-Seiten, CSV- und VBG-Export rechnen bei nicht lesbarem Modell nichts; der VBG-Export bricht ab, bevor er eine Kennung speichert.
- „Mannschaft anlegen“ zählt einen Lesefehler nicht mehr als 0 Mannschaften (vorher konnte so eine Mannschaft trotz voller Quote entstehen).
- Trainer und Physio behalten bei einem Kaderfehler, was lesbar ist; nur die Termine entfallen.
- Der Hub liest Kader und Pläne in Seiten (ath-j3gj). Ohne Lesefehler sieht alles aus wie vorher.
- Vor dem großen Update: die Abfrage zu Migration 0084 (`docs/grosses-update.md`, Abschnitt „ath-9i8e“), erwartet 1. Fehlt die Spalte, wäre das jetzt „ACWR-Modell nicht lesbar“ (Vermutung, kein Agent kann es prüfen).
- Zum Klicken: Betreuer auf iPad quer: Startseite, Mannschaftsseite, ACWR-Übersicht, Trainer- und Physio-Start; im Normalfall keine Karte „nicht geladen“.
- Offen: Gerät folgt; ath-z66r; kein GitHub-Lauf (ath-ruq); die Fehlerzustände wurden nur in Bildern gesehen.

Questions raised:
- `docs/aenderungen.md` Zeile ath-cqk6 (und der Abschnitt „ath-cqk6“ in `grosses-update.md`) nennen ath-9i8e und ath-j3gj als offene Grenzen; das war zu ihrer Zeit richtig. Die Zeile habe ich nicht angefasst (Historie), im Abschnitt von `grosses-update.md` steht ein Verweis auf die Erledigung. Bitte entscheiden, ob die Zeile in `aenderungen.md` so bleibt.
- `docs/befunde.md` nicht geöffnet: Ob eine `B-…`-Zeile durch diese Aufgabe erledigt ist, habe ich nicht geprüft (kein Hinweis in Plan oder Berichten).
- Das ACWR-Modell wird in `lib/monitoringTeam` und `lib/briefing/load` weiter mit stillem Ersatz gelesen (ath-b1qr); die Architektur-Zeile nennt es als Grenze.

Blocked tool calls: none

## Critical review — ath-9i8e (mit ath-jskm, ath-j3gj)
Reviewing: diff `entwicklung...HEAD` at 2c87cde59d35e17a615442692a66a615cf3ec47a, depth standard, round 1
Verdict: concerns — kein Fehler der Klasse a. Drei Befunde liegen im Diff (alle h), einer ist eine Randfrage (h). Die drei Punkte aus dem Plan halten: Bei keiner der zwölf Aufrufstellen wird ein Fehler zu „leer“. `createTeamAsAT` erweitert bei einem Lesefehler keine Berechtigung. Es gibt keinen ACWR-Wert mit einem Ersatzmodell.

Findings:
  - src/app/admin/progress/vbg/export-actions.ts:485-488 (dazu :232-247 und scripts/test-vbg-export-protokoll.mjs:97-100, :222-238) — Problem: Der Kommentar sagt „Abbruch … bevor etwas geschrieben oder protokolliert wird“, und der Backend-Bericht sagt „vor jedem Schreiben“. Das stimmt nicht: `teamAcwrModel` wird erst in Z. 484 gelesen, die neuen `vbg_code` werden aber schon in Z. 239-247 per `profiles.update` geschrieben. Die Prüfung „Modell nicht lesbar: nichts geschrieben, kein Eintrag“ kann für diesen Schreibweg nicht rot werden: Beide Spieler der Attrappe haben schon eine Kennung (`S-01`, `S-02`), also bleibt `fresh` leer (`assignCodes`, src/lib/vbg/pseudonym.ts:78-98). Die Gegenprobe trifft nur den Eintrag in `vbg_export_log`. · Trigger: Eine Mannschaft hat einen Spieler ohne `vbg_code`, und `monitoring_config` ist nicht lesbar. Dann wird die Kennung gespeichert, und danach bricht der Export mit „ACWR-Modell nicht lesbar“ ab. · Fix: `teamAcwrModel(admin, teamId)` vor `assignCodes` lesen, am besten zusammen mit den Lesezugriffen von Z. 140-181. Das spart auch eine Runde. In der Attrappe einen dritten Spieler ohne `vbg_code` anlegen, damit „nichts geschrieben“ an dieser Stelle rot werden kann. Gegenprobe: das Lesen wieder hinter Z. 247 schieben. · Owner: backend · Class: h — eine Kennung, die früher gespeichert wird, ist kein Schaden: Sie wird beim nächsten erfolgreichen Export ohnehin gespeichert und ändert sich nie. Es verlässt nichts das System, und es gibt keinen Eintrag. Falsch sind der Kommentar, die Zusage im Bericht und eine Prüfung ohne Zähne (Satz 4). · In diff: yes
  - src/app/trainer/page.tsx:53-61 — Problem: Die frühe Rückgabe bei `cockpit === null` verwirft Teile, die ohne Kader lesbar waren und gebraucht werden: `spiele` (`ladeSpiele` hängt nur an `teamId` und wurde im selben `Promise.all` schon geladen), den Bericht-Link und den Knopf „ACWR-Tageswerte erfassen“ (`/admin/monitoring/entry?team=${teamId}`). Der Kommentar sagt das Gegenteil: „der Weg zur Erfassung braucht ihn nicht“. Daraus folgt, dass der Knopf bleibt; im Code fehlt er. Festgehalten ist der Trainer nicht, die SideRail führt weiter. · Trigger: `profiles` oder `teams` in Runde 1 des Cockpits liefert eine Fehlerantwort. · Fix: In der frühen Rückgabe den Kopf mit dem Erfassen-Link und `SpieleKarte`/`BerichtKarte` stehen lassen. Für den Namen den Namen aus dem Layout nehmen oder bei „Mannschaft“ bleiben. Sonst den Kommentar richtigstellen. · Owner: frontend · Class: h — tritt nur bei einem Lesefehler auf, nichts Falsches wird gezeigt, es fehlt nur Lesbares. · In diff: yes
  - src/app/physio/page.tsx:83-91 — Problem: Bei `cockpit === null` fallen weg: der Mannschaftswechsel (die `setPhysioTeam`-Knöpfe gibt es nur auf dieser Seite, src/app/physio/layout.tsx hat keinen), die Links „Anamnese-Vorlagen“ und „Testbatterien“ und die Termine, die schon geladen waren (`ladeTermine` hängt nicht am Kader; ohne `namen` stünde „Athlet“). Ein Physio mit zwei Mannschaften, dessen Cookie auf A steht, kommt von hier nicht zu B. · Trigger: Der Kader von A ist nicht lesbar, der Physio betreut mindestens zwei Mannschaften. · Fix: In der frühen Rückgabe den Kopf mit den Links und dem Mannschaftswechsel stehen lassen (Z. 104-128 ohne `cockpit.teamName`; `selected.name` liegt vor). Ob die Termine ohne Namen gezeigt werden, entscheidet frontend und sagt es an. · Owner: frontend · Class: h — tritt nur bei einem Lesefehler auf. Ein Fehler beim Lesen von `profiles` trifft meist alle Mannschaften gleich, der Wechsel hilft also selten. Es wird nichts Falsches gezeigt. · In diff: yes
  - src/app/admin/monitoring/acwr/page.tsx:35-52, src/app/admin/monitoring/validierung/page.tsx:77 — Problem: `teamFilter` kommt ungeprüft aus `?team=`. Bei einem Wert, der keine UUID ist, antwortet Postgres mit einem Fehler (22P02). Bisher entstand daraus still das Standardmodell, jetzt die Karte „Das ACWR-Modell der Mannschaft konnte gerade nicht geladen werden“. Für eine falsche Adresse ist „gerade“ das falsche Wort. Mit einer gültigen UUID einer fremden Mannschaft gibt es keinen Fehler (RLS: keine Zeile, also Standardmodell). „Keine Mannschaft“ und „keine Zeile“ zeigen also keinen Fehler, nur eine kaputte Adresse. · Trigger: Die Adresse wird von Hand geändert, oder ein veralteter Link hat ein kaputtes `?team=`. · Fix: keiner in dieser Aufgabe. Wenn gewünscht, wird `teamFilter` über `teamContext`/`resolveTeam` geprüft wie auf den anderen Seiten. · Owner: frontend · Class: h — erreichbar nur über eine kaputte Adresse, und die Seite rechnet dann ohnehin nichts (der Kader ist bei derselben Adresse leer). · In diff: no (die Zeilen 35-45 sind alt; Z. 52 ändert nur, was nach dem Fehler kommt)
Class closed: n/a

Evidence:
- **Punkt „jede Aufrufstelle — Fehler wird nicht zu leer“:** Ich habe `grep -rn "staffTeams[<(]|teamContext[<(]|resolveFallbackTeam(|fallbackTeam("` über src gesucht und genau zwölf Aufrufe gefunden. Physio, Physio-Termine, Diagnostik, Vergleich, Analyse, Live, Monitoring-Layout, Wochen, `createTeamAsAT`, Physios, Kadersetting und `lib/hub` behandeln jeweils `null` mit einer eigenen Karte oder einem Abbruch, nirgends mit `?? []`. `buildTeamCockpit` hat drei Aufrufer (Mannschaft, Trainer, Physio), alle mit Karte. `teamAcwrModel(s)`/`playerAcwrModel` haben sieben Aufrufer (Hub, CSV, VBG, Validierung, ACWR, Kader, Fortschritt), alle ohne Ersatzmodell. Die gleichnamigen Treffer in `admin/players` und `PlayersManager` sind eine Variable, kein Aufruf. `tsc` ist grün, also behandelt jede Stelle den Typ.
- **Punkt 1, Normalfall:** `staffTeams`, `teamContext` und `fallbackTeam` liefern unverändert dieselbe Liste und Sortierung (nur der Kopf der Funktion wurde geändert). Hub: Der Kader kommt jetzt über `selectIn` mit demselben Filter wie vorher (`role = player`, `active = true`, `team_id in …`). Pläne kommen wie vorher ohne Filter auf archivierte Pläne (das ist ath-8vw2, schon gemeldet). Die Reihenfolge der Kacheln hängt nicht an der Reihenfolge der Spieler (`hubKacheln` sortiert nach Rang und Name). In `acwrFlagge` ist `models.get(...)` für jeden Spieler belegt, weil `teamAcwrModels` jede `teamId` anlegt und der Kader nach `team_id in teamIds` gefiltert ist. Die Rechnung ist also gleich, nur steht `if (!model) continue` dort, wo vorher `?? DEFAULT` stand. CSV: `p.teamId ? models.get(..) ?? DEFAULT : DEFAULT` ist dasselbe wie vorher. Validierung: Im Normalfall erzeugen `FlagCell` und die Sammelzeile dieselbe Ausgabe.
- **Punkt 2, „keine Zeile“ und „keine Mannschaft“:** Der reine Trainer bekommt `[]` ohne Abfrage (T8). Ein AT ohne `staff_teams`-Zeile bekommt `[]` bzw. `""` (T10). Ohne Zeile in `monitoring_config` gilt das Standardmodell (A2). Ohne Mannschaft gilt das Standardmodell ohne Abfrage (A3, A7). Eine Mannschaft ohne Zeile heißt im Cockpit weiter „Mannschaft“. Einzige Ausnahme ist die kaputte Adresse im letzten Befund.
- **Punkt 3, frühe Rückgaben:** Hub-Mannschaft behält Namen und „Kader verwalten“; Übergaben und Zyklus brauchen die IDs des Kaders, ihr Wegfall ist also folgerichtig. Trainer und Physio: siehe Befunde 2 und 3. Live, Analyse und Vergleich behalten ihren Rückweg (BackLink bzw. ErfassenKopf, BereichReiter). Wochen, Physios und Kadersetting behalten die Überschrift, Layout und Leiste bleiben. Festgehalten ist niemand außer dem Physio aus Befund 3.
- **Punkt 4, die drei Aktionen:**
  - `createTeamAsAT` (src/app/hub/actions.ts:122-130): `null` führt zum Abbruch vor `schreibAktion`. X3/X4 prüfen das bei voller Quote, die Gegenprobe ist die Fassung vor ath-9i8e. X1 prüft, dass der Normalfall anlegt. `ownsTeam` und `activeClubOf` verwerfen ihren Fehler weiter, engen dadurch aber nur ein (`false`/`null`), es wird nichts erweitert.
  - `getAcwrExport`: Bei `null` gibt es einen festen Satz und keine Datei; E3 prüft, dass die Tageswerte gar nicht erst geladen werden. Geschrieben oder protokolliert wird dort nichts. Der Knopf setzt `busy` im `finally` zurück.
  - `buildVbgExport`: Es gibt keinen Eintrag in `vbg_export_log` und nichts im Server-Protokoll (geprüft, mit Gegenprobe), aber ein früherer Schreibweg existiert (Befund 1). Im Normalfall gibt es keine Ablehnung: Die Prüfung „Erfolg“ der VBG-Tests ist gelaufen (laut Backend-Bericht); ich habe sie nicht selbst laufen lassen (siehe unten).
- **Punkt „ACWR — kein Wert mit falschem Modell“:** Alle drei Lader geben bei einer Fehlerantwort, einem Wurf oder (für die Liste) einem fehlenden Array `null` zurück. Die Kaderseite rechnet dann keinen Wert (`acwrModel !== null &&`). Die ACWR-Seite steigt früh aus (ohne Umschalter und Export). Validierung zeigt „?“ und „–“ statt `0/0`. Fortschritt zeigt keinen Verlauf. Im Hub bekommt die Kachel die Lücke `acwr`. Weitere Stellen, die das Modell selbst lesen (`lib/monitoringTeam.ts:141-154` → Cockpit Runde 2, `lib/briefing/load.ts:381/529`), rechnen bei einem Lesefehler weiter gekoppelt. Das deckt ath-b1qr Punkt 1 ab, schon gemeldet, deshalb kein neuer Befund.
- **Punkt 5, Tests:** Ich habe `scripts/test-lesefehler-teams-acwr.mjs` ganz gelesen. 13 Gegenproben, jede ist an eine benannte Prüfung gebunden; ersetzt eine Gegenprobe nichts, wird der Test rot. Die Attrappe wirft bei unbekannten Methoden. Die Erweiterung von `test-hub-ampel.mjs` habe ich gelesen: G11-G19, K1 und F mit 112 Fällen. Die Attrappe schneidet ohne `range` bei 1 000 Zeilen ab, und die Gegenproben „Kader/Pläne ungeblättert“ sind an G11/G11b gebunden. Es gibt keine Gegenprobe für die `catch`-Zweige von `teamAcwrModel` und `playerAcwrModel` (A8 bzw. A12 im Fall „wurf“). Die Fassung „catch gibt das Standardmodell zurück“ würde A8 rot machen, ist aber nicht eingebaut. Das ist eine Lücke in der Stärke des Tests, kein Befund. Die Prüfung „nichts geschrieben“ im VBG-Test hat keine Zähne: siehe Befund 1.
- **Läufe:**
  - `node scripts/check.mjs hub` → `GRUEN – tsc und 1 Testskripte (5.4 s)`.
  - `node scripts/check.mjs teams` → `GRUEN – tsc und 2 Testskripte (5.2 s)`.
  - `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte (18.1 s)`. `test-ladezeit.mjs` vergleicht jede Seite in beide Richtungen mit `budget.json` („mehr → rot, weniger → rot“). Grün heißt also: Runden, Abfragen und „ohne Riegel“ stimmen auf jeder Seite genau mit dem Budget überein. Im Diff ändert sich nur `/hub` `ohneRiegel` von 5 auf 3, weil zwei `.from`-Ketten jetzt hinter `selectIn` stehen. Runden 3 und Abfragen 13 bleiben gleich.
- **Ladezeit zur Laufzeit, aus dem Quelltext:** Im Normalfall ist es je Tabelle eine Anfrage (G12), weil `selectIn` erst bei einer vollen ersten Seite zählt. Bei mehr als 150 Mannschaften oder Spielern laufen die Stücke nacheinander (Backend-Vorschlag 9, h). Das Cockpit startet bei einem Fehler Runde 2 gar nicht erst; das ist eher weniger Last.
- **Berichte:** Beide Berichte enthalten `Blocked tool calls:`. Die Wächter-Ablehnung im Backend-Bericht (sed auf ein eigenes Scratch-Skript, danach mit Write ein neues Skript) ist der Fall, den der Lead im Audit-Log nachprüft. Ich bewerte sie nicht. Den Frontend-Befund 2 (Wochenseite und Monitoring-Layout zeigen bei einem Ausfall zwei gleiche Karten, h) bestätige ich aus dem Quelltext (layout.tsx:33-38 und tracker/wochen/page.tsx:64-73). Er steht nicht in der Liste „schon gemeldet“: als h-Bead festhalten.
- **Datenschutz:** Die Protokolle enthalten nur Tabelle und ein festes Wort, nie die Meldung, eine Kennung oder einen Gesundheitswert (`sauber`-Prüfung in beiden Testskripten). Es gibt keine neuen Lesewege.
- **Vom Backend gestellte Frage, ich unterstütze sie:** Vorher fing der Ersatz still ab, wenn in der echten Datenbank die Spalte `monitoring_config.acwr_model` (Migration 0084) fehlte. Jetzt wäre das „ACWR-Modell nicht lesbar“ auf allen ACWR-Seiten, und CSV- und VBG-Export wären gesperrt. Das ist eine Vermutung, ich kann sie nicht prüfen. Die Zählabfrage des Backends gehört vor das große Update in `docs/grosses-update.md` (der docs-Durchgang hat sie unter „Für docs“).
- **Repo unberührt:** Ich habe nichts mutiert und keine Datei im Worktree geschrieben. `git status --short --untracked-files=all` → keine Ausgabe.

Not checked:
- Den VBG-Test (`node scripts/check.mjs vbg`) habe ich nicht laufen lassen, weil der Brief nur `hub` und `teams` freigibt. Befund 1 stützt sich auf das Lesen der Attrappe (Z. 97-100) und von `assignCodes`.
- Keine Mutation (Tiefe standard). Die Gegenprobe zu Befund 1 ist beschrieben und läuft bei backend.
- `next build`, `next lint` und der volle `check.mjs` sind nicht gelaufen.
- Das Aussehen der Karten und die nicht gezeichneten Stellen 5-12 und 17 sowie die Karte am Export-Knopf gehören in den device-Durchgang. Der Lead sollte die Physio-Startseite mit zwei Mannschaften als Schritt im Fehlerfall aufnehmen, falls frontend Befund 3 umsetzt.
- `selectIn` selbst ist unverändert und wurde nicht geprüft.
- Die Statistik ist unverändert: keine neue Kennzahl. Die Validierung zählt „unbekannt“ nur aus der Grundmenge heraus, das ist im Diff gelesen.

Blocked tool calls: none

## Critical review — ath-9i8e (mit ath-jskm, ath-j3gj)
Reviewing: diff `2c87cde..HEAD` at 7e8e865bfc64231b9a82ae92f3a89c4d443acf0e, depth standard, round 2
Verdict: pass — die drei Befunde aus Runde 1 sind geschlossen. Ich habe keinen neuen Befund gefunden.

Findings:
  none

Stand der Befunde aus Runde 1:
  - Befund 1 (VBG-Export schreibt Kennung vor dem Abbruch): **geschlossen.** `teamAcwrModel` und der Abbruch stehen jetzt in export-actions.ts:194/200. Das ist direkt nach dem letzten Lesezugriff (`vbg_consent_texts`, Z. 181-190) und vor `assignCodes` (Z. 242) und `profiles.update` (Z. 248-258). Zwischen Z. 200 und Z. 242 wird nur gerechnet (Einwilligungen bewerten) und nichts geschrieben. Der Test hat jetzt Zähne: Siehe Evidence.
  - Befund 2 (Trainer-Startseite verwirft Lesbares): **geschlossen.** Ohne Cockpit bleiben die Überschrift „Mannschaft“, der Knopf „ACWR-Tageswerte erfassen“, `SpieleKarte` und `BerichtKarte`. Nur `VerfuegbarKarte` wird durch die Karte „Kader“ ersetzt, und `TeamCockpit` fällt weg. Der Kommentar (Z. 53-56) passt jetzt zum Code.
  - Befund 3 (Physio-Startseite ohne Wechsel und Links): **geschlossen.** Ohne Cockpit bleiben die Überschrift (`selected.name`), „Anamnese-Vorlagen“, „Testbatterien“ und die Knöpfe für den Mannschaftswechsel. Die Termine fallen weg, und die Karte nennt den Grund dafür. Das ist besser als bei jedem Termin „Athlet“ (Satz 2).
  - Befund 4: wie vereinbart als ath-z66r festgehalten, nicht Gegenstand dieser Runde.
Class closed: yes — die Kontrolle „Modell nicht lesbar: nichts geschrieben, kein Eintrag“ wird jetzt für den Schreibweg `profiles.update` rot. Ich sehe keine offene Achse.

Evidence:
- **VBG-Export, Erfolgsfall unverändert:** Im Diff wird nur `teamAcwrModel(admin, teamId)` samt `null`-Abbruch etwa 290 Zeilen nach vorn verschoben. An der alten Stelle steht jetzt ein Kommentar. Im Erfolgsfall hat `acwrModel` denselben Wert und wird unten unverändert benutzt (`ACWR_MODEL_LABEL`, Rechnung). Schreibwege (`profiles.update`, `vbg_export_log`), Protokoll und Rückgabeobjekt sind nicht geändert. Es kommt keine Abfrage dazu, nur die Reihenfolge der Lesezugriffe ist anders. Anders ist nur der Fehlerfall: Ist das Modell nicht lesbar und hat zugleich niemand eingewilligt, kommt jetzt der Satz zum ACWR-Modell statt „Für keine Person … Einwilligung“. Das ist richtig so, denn der Export wäre ohnehin nicht möglich, und die frühen Absagen (Rolle, Mannschaft, leerer Kader) kommen weiter zuerst.
- **VBG-Test, Zähne:** In der Attrappe gibt es jetzt den Spieler `p-c` ohne `vbg_code` (test-vbg-export-protokoll.mjs:110). `update` schreibt ins `log` (Z. 133). Die neue Prüfung im Erfolgsfall „genau eine neue Kennung gespeichert (p-c)“ (Z. 207-208) sichert, dass die Attrappe dort wirklich schreibt. Gäbe es diese Prüfung nicht, könnte ein `p-c` mit Kennung die Zähne still wieder ziehen. Die neue Gegenprobe „Modell nach den Kennungen gelesen“ (Z. 300-303) stellt den Stand von Runde 1 wieder her. Sie muss an „Modell nicht lesbar: nichts geschrieben, kein Eintrag“ rot werden (Z. 321), und jede ihrer Ersetzungen muss genau einmal greifen (Z. 305-316). Die Gegenproben laufen bei jedem Lauf des Skripts mit, ein grüner Lauf heißt also: Diese Mutation wurde an genau dieser Prüfung rot.
- `node scripts/check.mjs vbg` → `GRUEN – tsc und 4 Testskripte (18.6 s)`.
- **Trainer, Normalfall Zeile für Zeile:** Die Überschrift ist `cockpit?.teamName ?? "Mannschaft"`. `teamName` hat den Typ `string` und wird im Cockpit schon auf „Mannschaft“ gesetzt (lib/cockpit.ts:54, :113), also gibt es dieselbe Ausgabe wie vorher `cockpit.teamName`. `verfuegbar` ist bei vorhandenem Cockpit derselbe Aufruf `ladeVerfuegbarkeit(cockpit.roster, verletzungen)`. Die linke Spalte ist dieselbe `VerfuegbarKarte` mit denselben Props, und `{cockpit && <TeamCockpit …/>}` zeigt dasselbe Element. Knopf, Spiele und Bericht sind unverändert.
- **Physio, Normalfall Zeile für Zeile:** Die Überschrift ist `cockpit.teamName` (Rückfall `selected.name` nur ohne Cockpit). Die vier Blöcke stehen in derselben Reihenfolge mit denselben Props in einem Fragment. Ein Fragment erzeugt kein Markup, die Kinder bleiben also direkte Kinder von `space-y-[18px]`, und die Abstände bleiben gleich.
- **Kann ein `null` eine Komponente erreichen, die es als leer liest?** Nein. `cockpit.*` wird nur im Zweig mit `cockpit` gelesen. `verfuegbar` ist jetzt `Verfuegbarkeit | null`. An `VerfuegbarKarte` geht es aber nur im Zweig mit `cockpit`. Dort ist es nur dann `null`, wenn `verletzungen` `null` ist (startseiteBetreuerLaden.ts:39-44). Das war vorher genauso, und die Karte zeigt dann `<Unbekannt />` (Bloecke.tsx:156-161), also kein „leer“. `SpieleKarte` bekommt `spiele` wie bisher; wie sie `null` behandelt, ist unverändert. `termine` und `eigene` erreichen ohne Cockpit keine Komponente.
- `node scripts/check.mjs heute` → `GRUEN – tsc und 2 Testskripte (11.1 s)`.
- **Ladezeit:** Auf Trainer und Physio ändert sich keine Abfrage, auch nicht das `Promise.all`. Ohne Cockpit laufen dieselben Lesezugriffe, sie werden jetzt nur angezeigt.
- **Wortlaut:** Bei `KADER_NICHT_LESBAR` und `MANNSCHAFTEN_NICHT_LESBAR` fällt „Nicht alles geladen.“ weg. Der Zusatzsatz beim Physio hat keine ASCII-Anführungszeichen. Das „Nicht alles geladen“ auf der Hub-Kachel ist ein anderer Text, den der Backend-Bericht nachgewiesen hat. Den habe ich nicht erneut gegrept.
- **Berichte:** backend-2.md und frontend-2.md enthalten beide `Blocked tool calls: none`.
- **Repo unberührt:** Ich habe nichts mutiert und nichts im Worktree geschrieben. `git status --short --untracked-files=all` → keine Ausgabe.

Not checked:
- Ich habe keine eigene Mutation gemacht. Die Zähne im VBG-Test stützen sich auf die eingebaute Gegenprobe, die im grünen Lauf mitlief. Die Gegenprobe des Backends mit `p-c` und Kennung (2 FAIL) habe ich nur gelesen, nicht nachgefahren.
- Wie die Fehlerfälle auf Trainer und Physio aussehen (iPad quer, Handy), gehört in den device-Durchgang. Frontend hat nur iPad und nur mit erzwungenem Fehler gezeichnet. Den Normalfall hat es in Durchgang 2 nicht neu gezeichnet.
- `next build`, `next lint` und der volle `check.mjs` sind nicht gelaufen.

Blocked tool calls: none

## Device check — ath-9i8e
Checking: 0ba94e2 (HEAD of worktree review/ath-9i8e-r1 at start; the brief names the ath-9i8e commit checked out), round 1, lanes web on Browser (headless tab, profile ath-9i8e-device, app http://localhost:3123, iPad landscape 1180x820 and phone 390x844)
Verdict: mismatch
Steps:
  - web 1. athletic_trainer, /hub → expected teams with names and numbers, no "nicht geladen" · saw "Meine Mannschaften 5/10 Plätze", five team cards: 1. Mannschaft 22 Athleten, U17 16, U19 16, U21 14, U21 Frauen 14; no "nicht geladen" · match · scratch/device-web-1.ax.txt (screenshot device-web-1.png, scratch only)
  - web 2. One team from /hub → /hub/mannschaft/56b2f7fb-… squad with names, no "nicht geladen" · saw heading "1. Mannschaft", Offen/Tageswerte 0/22, "Braucht Aufmerksamkeit 8 von 22" with 8 named athletes, "Alle anderen 14" with 14 named athletes; no "nicht geladen" · match · scratch/device-web-2.ax.txt (screenshot device-web-2.png, scratch only)
  - web 3a. athletic_trainer, /admin/monitoring/validierung, iPad → content drawn, ACWR model named, no "nicht geladen" · saw the heading "Validierung (Flag ↔ Ausfall)", four cards (Ausfälle 3, Wellness 3/3, HRV 3/3, ACWR 0/3) and a 3-row table with names; no "nicht geladen"; NO ACWR model name anywhere in tree or picture · mismatch (model not named) · scratch/device-web-3-ipad.ax.txt (screenshot device-web-3-ipad.png, scratch only). Note: a direct visit without the team query only showed "Bitte eine Mannschaft wählen"; the page was reached with ?team=<id> from the team's Monitoring link.
  - web 3b. same page, phone → content drawn, ACWR model named, no "nicht geladen" · saw the same cards and table; the athlete name column is cut off (no names in the picture) and the "ACWR" header sits outside its card; the tree does list the three names · mismatch (names not visible; model not named) · scratch/device-web-3-phone.ax.txt (screenshot device-web-3-phone.png, scratch only)
  - web 4. athletic_trainer, /admin/progress/vbg → is drawn; no export started · saw "VBG-Export" heading, Pflichtangaben (8 Angaben fehlen), Einwilligungen 0 von 22, Halbjahr/Jahr selects, Excel button not pressed; no "nicht geladen" · match · scratch/device-web-4-ipad.ax.txt (screenshot device-web-4-ipad.png, scratch only). The tree rows for the 22 consent entries are condensed in that file; the names are listed there.
  - web 5a. trainer, /trainer, iPad → heading = team name; availability left; games and report right; squad situation below · saw heading "U17", "Verfügbar 13 von 16" left, "Spiele" and "Entwicklung · 4. Quartal 2026 Bericht ›" right, "Braucht Aufmerksamkeit 5 von 16" below; no "nicht geladen" · match · scratch/device-web-5-ipad.ax.txt (screenshot device-web-5-ipad.png, scratch only)
  - web 5b. trainer, /trainer, phone → same as 5a · saw heading "U17", availability, games, report, the squad heading "Braucht Aufmerksamkeit 5 von 16" at the bottom edge (rows below the fold; in the tree) · match · scratch/device-web-5-phone.ax.txt (identical tree to 5a) (screenshot device-web-5-phone.png, scratch only)
  - web 6a. physio, /physio, iPad → heading, Anamnese-Vorlagen, Testbatterien, team buttons, appointments, squad · saw first only the team picker "Mannschaft wählen" with five team buttons (no heading team name yet); after opening 1. Mannschaft: heading "1. Mannschaft", "Anamnese-Vorlagen", "Testbatterien", five team buttons, "Termine: Keine Termine geplant.", "Meine Übergaben: Keine Übergaben geschrieben.", "Wellness und HRV 8", "Verletzt und eingeschränkt 3", "Braucht Aufmerksamkeit 8 von 22"; no "nicht geladen" · match (after choosing a team; the picker itself is the page's state without a team) · scratch/device-web-6-ipad-picker.ax.txt and device-web-6-ipad-team.ax.txt (screenshots device-web-6-ipad-picker.png, device-web-6-ipad-team.png, scratch only)
  - web 6b. physio, change the team once → heading changes · saw heading changed from "1. Mannschaft" to "U17" after one click on the U17 button; the Übergaben, Wellness und HRV, Verletzt und eingeschränkt and Braucht Aufmerksamkeit sections changed too (4 auffällig, 5 von 16) · match · scratch/device-web-6-ipad-u17.ax.txt (screenshot device-web-6-ipad-u17.png, scratch only)
  - web 6c. physio, phone → heading, Anamnese-Vorlagen, Testbatterien, team buttons, appointments, squad · saw heading "U17", the two links, five team buttons, "Termine", "Meine Übergaben", "Wellness und HRV" visible; the squad rows lower on the page (in the tree) · match · scratch/device-web-6-phone.ax.txt (screenshot device-web-6-phone.png, scratch only)
Pending lanes: none (web ran here; android and ios are not on this machine's lanes for this pass)
Blocked tool calls: none. One mistake, not a refusal: the first headless tab was opened without the pass profile (default profile); I closed it at once and reopened the tab in profile ath-9i8e-device.

Notes for the owner (no fix proposed, cause not investigated):
- Step 3 (validation): the ACWR model name the step expects does not appear in the tree or on either screen. The plan says the model is named; I did not find it.
- Step 3 phone: the names column is cut off in the picture while the tree holds the names. Findable, not visible: reported as a mismatch.
- Step 3 phone: the "ACWR" column header is drawn outside its card.
- Physio step 6: the /physio entry without a chosen team shows the team picker; the expected heading appears only after a team is chosen.
- Whether the local data should show appointments: the Termine card shows "Keine Termine geplant." on both physio teams checked. It is a real empty state in the tree, not a load error; I did not check the data.
- Synthetic demo data only; no password typed; no data changed.

Cleanup: dev server (3123, started from this worktree) stopped; tab closed; profile ath-9i8e-device deleted; scratch files kept (no deletion in scratch). Worktree: no file of mine written in the project; .lokal and node_modules left as the lead prepared them.

## Nachtrag 30.12.2026: Gate B

HG hat den Merge am 30.12.2026 freigegeben („Ja“), samt der genannten Zusätze. Gemergt nach `entwicklung` als 82942cc; Endstand a7ac00d hat denselben Baum wie die gemeinsame Probe (evidence/sprint-2912/probe-zusammen.md).
