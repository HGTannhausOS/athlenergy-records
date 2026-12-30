# Bericht — ath-b1qr: Lesefehler nie als leer (mit ath-1648, ath-8vw2)

Plan: `../implementation_plan/ath-b1qr.md` · Sprint 2 · Freigabe HG 30.12.2026

## Dispatched
- critical: Plan, Runde 1 · dispatch ctx_22f2c022fb37 → concerns, alle übernommen
- backend: Durchgang 1 · dispatch ctx_384fb10b806b · worktree ath-b1qr-lesefehler → fertig, c04f829
- frontend: Durchgang 1, Port 3125 · dispatch ctx_f8162415508a · worktree ath-b1qr-lesefehler → fertig, 1c95cc4
- critical: Diff backend, Runde 1 · dispatch ctx_ac074d91816a · worktree ath-pz7-7-diff-r2 → concerns (2 a in den Dateien der Aufgabe: Befund 1 → backend 2, Befund 2 → frontend 1 als Zusatz)
- backend: Durchgang 2 · dispatch ctx_9f2b8fe989dc · worktree ath-pz7-12-gruppen, Branch task/ath-b1qr-backend → fertig, c322269
- frontend: Durchgang 2, Port 3125 · dispatch ctx_58819fb66658 · worktree ath-b1qr-lesefehler → läuft

## Findings routed
- frontend 1: Monitoring-Leiste → ath-8hvr (a); Überlauf Mannschaftsseite → ath-jplk (h)
- backend 1, Befund 2 (betreuteTeamIds) → ath-zwpc (a); ath-1aam nach critical auf training/page.tsx eingegrenzt
- backend 1: Athletenseiten lesen `monitoring_config` ohne Fehlerprüfung (a) → ath-1aam; Befunde 5 und 6 → frontend 1; übrige beim Abschluss

## Berichte

## Backend report — ath-b1qr (mit ath-1648, ath-8vw2), Durchgang 1

Worktree `task/ath-b1qr-lesefehler` auf entwicklung 4104630 (mit ath-pz7.7 und ath-pz7.12). Nicht committet (Git gehört dem Lead). 48 Dateien geändert, dazu 4 neue (`git diff --stat`: 1 132 Zeilen hinzu, 384 weg, ohne die neuen Dateien).

### Did

**Neue Module in `lib/`**
- `src/lib/monitoringConfig.ts`: **eine** Auswertung der Zeile aus `monitoring_config` für Monitoring, Briefing und Cockpit (vorher drei).
  - Rein: `werteMonitoringConfigAus({data, error})` → `{ schalter, tracker, acwrModell }`. Bei einer Fehlerantwort, einer Liste oder einem Nicht-Objekt ist alles `null`. Ohne Zeile ist alles aus, mit Standardmodell. Mit Zeile zählt nur ein echtes `true`. Das Modell kommt über `modellAusZeile`.
  - Lader: `ladeMonitoringConfig(supabase, teamId)`. Ohne Mannschaft gilt „ohne Zeile“, und es läuft keine Abfrage. Ein Wurf wird zu „nicht lesbar“. Protokoll: `Einstellung nicht lesbar: monitoring_config Fehler`.
  - Satz `VERFAHREN_NICHT_LESBAR`.
- `src/lib/vereinWahl.ts`
  - `vereinLage(clubs | null, cookie)` → `{lesbar:false} | {lesbar:true, clubs, active, needsSelection}`.
  - `vereinUmleitung(seite, lage)`, rein, für `start | hub | verein-waehlen | kadersetting | physios`: Ist der Verein nicht lesbar, leitet keine Seite um. Nur der Start geht dann auf `/hub`, wo der Satz steht.
  - Sätze `VEREIN_NICHT_LESBAR`, `VEREIN_WAHL_SATZ.{lesen,fremd}`.
- `src/lib/kaderLaden.ts`
  - `ladeAktivenKader(supabase, spalten, teamId?)`: `selectAll` nach `id`, danach `localeCompare(…, "de")`. Ein Fehler gibt `null`, nie `[]`.
  - `ladeKaderStatus(supabase, teamId, heute)`: erst der Kader, dann in **einem** `Promise.all` Pläne (`selectIn`, `athletenMitPlan`), Lasten, `loggedOnDate` und Modell. Jedes Teil kann `null` sein; ist der Kader nicht lesbar, wird nichts weiter gefragt.
  - Sätze `KADER_NICHT_LESBAR`, `PLAENE_NICHT_LESBAR`, `ERFASST_NICHT_LESBAR`.

**Geänderte Module in `lib/`**
- `acwrModel.ts`: neu `modellAusZeile(zeile)`. Ohne Zeile gilt das Standardmodell, eine Zeile ohne Spalte `acwr_model` gibt `null`, sonst `toAcwrModel`. `teamAcwrModel` ruft es; vorher wurde eine fehlende Spalte still zu „gekoppelt“.
- `monitoringTeam.ts`: `enabled`, `activeCount`, `acwrModell` und `counts.acwr` sind `null`, wenn sie nicht lesbar sind. Ohne Modell gibt es keinen ACWR-Wert, `acwrKey` bleibt `none` (dieselbe Zone wie verletzt).
- `briefing/load.ts`, `briefing/types.ts`, `briefing/verdict.ts`: über `ladeMonitoringConfig`.
  - `readiness.enabled`, `load.model`, `load.trackerEnabled`, `load.acute` und `load.chronic` sind nullbar.
  - Ohne Modell wird kein Punkt gerechnet.
  - Das Urteil wertet `trackerEnabled === true` (vorher hätte `null` als „aus“ gezählt).
- `plans/activePlan.ts`: die **eine** Regel „hat einen Plan“.
  - `zaehltAlsPlan(plan)` ist `archived_at === null` und wirft, wenn `archived_at` nicht gelesen wurde. So wird eine vergessene Spalte laut und nie still zu „versorgt“.
  - `athletenMitPlan(plaene)`.
  - Das Datum zählt weiterhin nicht (wie im Plan; die offene Frage steht unten).
- `heute.ts`: `Lesung<T>` und `letztesSpielDatum(spielplan, spielLast)`. Ein nicht lesbarer Spielplan heißt nie „kein Spiel“; die Spiel-Last zählt nur, wenn der Spielplan lesbar und leer ist.
- `cockpit.ts`
  - „Hat einen Plan“ über `athletenMitPlan`.
  - `fakten.spiel: Lesung<string | null>` ersetzt `letztesSpiel`. Ist das Spiel nicht lesbar, ist `trainingHeute` `null`.
  - `verfahren: Verfahren[] | null`, neu `acwrModellLesbar`. Das ACWR-Zeichen sagt „Modell nicht geladen“; `acwrBewertet` ist nullbar.
  - Die Fehler von `match_days` und `daily_loads` werden getrennt protokolliert.
- `loadData.ts`: `loggedOnDate` → `Set | null`, über `selectIn` (mit Riegel; vorher ungeblättert und Fehler verworfen).
- `data/teams.ts`: `staffTeamIds` → `string[] | null`. `teamLink` → `{lesbar:false} | {lesbar:true, team | null}`; `notFound()` gilt nur noch für „nicht zugeordnet“.
- `hub.ts`
  - `getAtClubs` → `AtClub[] | null`.
  - `resolveActiveClub` → `VereinLage`.
  - Der Hub liest `archived_at` mit und ruft `athletenMitPlan`. Vorher zählten dort archivierte Pläne, das war die zweite Antwort (ath-8vw2).
- `blocks/blockMonitoring.ts`: `enabled` ist nullbar, neu `acwrModellLesbar`.
- `tracker/schreibrecht.ts`: Ist `staffTeamIds` `null`, kommt `ZUGANG_LESEFEHLER`, nie „fremd“.

**Server-Aktionen**
- `src/app/hub/actions.ts`
  - `ownsTeam` heißt jetzt `betreutTeam` und gibt `{ok:true} | {ok:false, message}` zurück. Ein Lesefehler oder Wurf von `staff_teams` gibt `ZUGANG_LESEFEHLER`, „nicht betreut“ den bisherigen Satz. Die neue Form ist umbenannt, damit kein `!(await ownsTeam(…))` sie falsch liest. Alle 12 Aufrufstellen sind umgestellt, `deletePlayerAsAT` behält `zeile: "bleibt"`.
  - `activeClubOf` → `{ok:false}` | `{ok:true, club | null}`. `createTeamAsAT` und `createPhysioAsAT` lehnen mit `VEREIN_NICHT_LESBAR` ab.
  - `mannschaftenUndVereine` wirft bei `getAtClubs === null` wie die beiden anderen Lesungen dort. `setPhysioTeams` und `setPhysioActiveAsAT` antworten dann `Fehler: <Satz>`.
  - `setActiveClub` gibt einen Satz zurück: lesen → `VEREIN_NICHT_LESBAR`, fremd → `VEREIN_WAHL_SATZ.fremd`, sonst Cookie und Umleitung auf `/hub`.
  - Neu `setActiveClubForm(clubId)` für das Formular der Vereinswahl. Bei einer Absage geht es zurück auf `/hub/verein-waehlen?fehler=lesen|fremd`; in der Adresse steht nur das feste Wort.
- `src/app/admin/monitoring/export-actions.ts` (`getAcwrExport`): Kader über `ladeAktivenKader` (nach `id` geblättert, nach Name sortiert). Ist der Kader nicht lesbar, kommt `{ok:false, message: KADER_NICHT_LESBAR}`, bevor Modell und Tageswerte gefragt werden.

**Seiten und Komponenten**: nur die kleinste Änderung, die `tsc` verlangte und das heutige Bild hält. Keine verwandelt den Fehler in „leer“. Liste für frontend unten.

**Tests**
- neu `scripts/test-lesefehler-b1qr.mjs`: 224 Prüfungen, davon 34 Gegenproben.
  - Die echten Dateien laufen gegen eine PostgREST-Attrappe. Sie liefert nur die gewählten Spalten, ohne `range` höchstens 1 000 Zeilen, zählt über `head`, `maybeSingle` mit mehr als einer Zeile ist ein Fehler, Schreibzugriffe werden mitgeschrieben.
  - Jede Abfrage scheitert einzeln, als Fehlerantwort **und** als Wurf.
  - Teile M, L, V, H, P, S, K, LD, E, C, A, T; Aufbau im Kopf der Datei.
- erweitert:
  - `test-hub-ampel`: alle Plan-Zeilen mit `archived_at`, neu G20, G21 und G21b (40 Zufallsläufe mit nur archivierten Plänen), zwei neue Gegenproben, eine angepasst.
  - `test-teams`: §7 (Lesefehler von `staffTeamIds` und `teamLink`).
  - `test-tracker-umhaengen`: B37 (staff_teams nicht lesbar → Lesefehler-Satz, nichts geändert, für Umhängen und Vergessen) und eine Gegenprobe auf `schreibrecht`.
  - `test-aktiv-schalten`: `setPhysioActiveAsAT` mit nicht lesbaren Vereinen, Gegenprobe G15.
  - `test-briefing-load`: Abschnitt F und 3 Gegenproben.
  - `test-plan-zugang`: Erwartung bei staff_teams auf Lesefehler, neue Mutation.
- angepasst an die neue Form: `test-loeschen`, `test-lesefehler-teams-acwr` (Fixture, Mocks, Gegenproben-Texte).
- `scripts/ladezeit/budget.json` neu gemessen (siehe Evidence).

### Why
- **Eine Auswertung statt drei** (Satz 1): Monitoring, Briefing und Cockpit lasen `monitoring_config` je selbst und machten aus einem Fehler je „aus“ und „gekoppelt“. Jetzt antwortet `monitoringConfig`, `acwrModel.modellAusZeile` entscheidet das Modell. `teamAcwrModel` ruft dieselbe Funktion, damit es zum Modell keine zweite Antwort gibt.
- **Nullbare Felder umbenannt oder als Vereinigungstyp** (`spiel` statt `letztesSpiel`, `betreutTeam` statt `ownsTeam`, `VereinLage`, `TeamLinkLesung`). Der Brief warnt, dass `tsc` `new Set(null)`, `!x` und `?? default` nicht findet. Mit einer neuen Form muss jede Aufrufstelle brechen; danach habe ich sie zusätzlich per `grep` gesucht (unten).
- **Ein Lesefehler erweitert nie ein Recht**: In jeder Aktion prüft der Code `staff_teams` und `staff_clubs` vor dem ersten Schreiben, ein Fehler lehnt mit Satz ab. Teil A prüft das je Aktion gegen eine Attrappe, die jeden Schreibzugriff mitschreibt (A2/A8: `geschrieben` bleibt `[]`).
- **Keine Umleitung bei unlesbarem Verein**: Vorher hätten Hub und Vereinswahl sich gegenseitig geschickt. `vereinUmleitung` ist rein, V8 läuft jede Lage von jeder Seite aus bis zu 6 Schritte und verlangt Ruhe.
- **`zaehltAlsPlan` wirft bei fehlendem `archived_at`**: Die Attrappe liefert nur gewählte Spalten. Fehlt die Spalte in einem `select`, würde `!plan.archived_at` jeden Plan als aktiv zählen. Dieser stille Fehler ist genau die Familie „Leerwert als Messwert“. Die Lader fangen den Wurf und melden „Pläne nicht lesbar“ (K8).
- Die Kaderseite lädt in **zwei** Runden statt sieben, weil `ladeKaderStatus` Pläne, Lasten, „heute erfasst“ und Modell nach dem Kader parallel holt (Skill `ladezeit` §1).

### Evidence
- `npx tsc --noEmit`: ohne Ausgabe (nach der letzten Änderung).
- `node scripts/test-lesefehler-b1qr.mjs` → `OK – 224 Pruefungen gruen (davon 34 Gegenproben)`.
- Gefilterte Läufe, einer nach dem anderen, alle `GRUEN`:

  | Filter | Testskripte |
  |---|---|
  | `lesefehler` | 2 |
  | `hub-ampel` | 1 |
  | `teams` | 2 |
  | `tracker` | 10 |
  | `aktiv-schalten` | 1 |
  | `briefing` | 2 |
  | `plan` | 3 |
  | `loeschen` | 1 |
  | `heute` | 2 |
  | `block` | 2 |
  | `akte` | 5 |
  | `vbg` | 6 |
  | `fortschritt` | 1 |
  | `statistik` | 1 |
  | `alter-zahlen` | 1 |
  | `gruppen` | 2 |
  | `actionguard` | 1 |
  | `tageswerte` | 1 |
  | `zyklus` | 9 |
  | `ladezeit` | 1 |

  Damit lief jedes Testskript, das eines der geänderten Module lädt (Suche nach den Modulnamen in `scripts/test-*.mjs`). Kein voller Lauf, keine Datenbank, keine App.
- Zählstände der Einzelläufe:

  | Skript | Prüfungen |
  |---|---|
  | `test-aktiv-schalten` | 226 |
  | `test-tracker-umhaengen` | 322 |
  | `test-hub-ampel` | 785 (18 Gegenproben) |
  | `test-teams` | 25 |
  | `test-lesefehler-teams-acwr` | 80 (13 Gegenproben) |
  | `test-briefing-load` | 31 (13 Gegenproben) |
  | `test-plan-zugang` | 137 |
  | `test-loeschen` | 388 |

  Die letzten fünf sind vor der letzten, kosmetischen Änderung an `monitoringTeam` gezählt; danach liefen sie grün über `check.mjs`.
- **Ladezeit**, Vorher und Nachher mit **demselben** Werkzeug: Vorher ist `git archive HEAD` in den Scratch-Ordner gelegt, dort lief `test-ladezeit.mjs --budget`.

  | Messung | Vorher (HEAD) | Nachher |
  |---|---|---|
  | `/hub/mannschaft/[teamId]/kader` Runden | 7 | 2 |
  | `/hub/mannschaft/[teamId]/kader` Abfragen | 10 | 9 |
  | `/hub/mannschaft/[teamId]/kader` ohne Riegel | 4 | 0 |
  | `/admin/monitoring/acwr` ohne Riegel | 1 | 0 (Runden 3, Abfragen 9 gleich) |
  | Summe Runden | 271 | 266 |
  | Summe Abfragen | 746 | 745 |
  | Summe ohne Riegel | 313 | 308 |

  Sonst ändert sich keine Seite. `budget.json` ist mit `--budget` nachgezogen. Der Diff zeigt noch weitere Zeilen (`/admin/blocks/[blockId]` Abfragen 25 → 26, `/consent*`, `/expired`, `/einwilligung/[token]`, `/`). Die stammen aus früheren Merges: An HEAD gemessen sind sie schon so, die Datei war dort veraltet. `check.mjs ladezeit` → `GRUEN`.
- **Gegenproben**: jede mit der Prüfung, die rot werden **muss**; gelesen über `ZEIGE=1`, alle trafen. Jede verlangt eine genau einmal vorkommende Textstelle; greift eine Ersetzung nicht, ist der Test rot.

  | Gegenprobe | wird rot an |
  |---|---|
  | Fehlerantwort → „nichts eingestellt“ | M1 |
  | Wurf → „nichts eingestellt“ | M7 wurf |
  | Liste als Zeile | M5 |
  | `modellAusZeile` ohne Spaltenprüfung | M11 |
  | Monitoring Schalter `?? alle aus` | L2 |
  | Monitoring Modell `?? "coupled"` | L2 (auch L3) |
  | `vereinLage(null)` → leere Liste | V1 |
  | Hub ↔ Wahl im Kreis | V8 (auch V7) |
  | Wahl leitet bei einem Verein nicht mehr | V7 |
  | `getAtClubs` Fehler → `[]` | H3 fehler |
  | `getAtClubs` Wurf → `[]` | H3 wurf |
  | archivierte zählen | P2 (auch P4, P6) |
  | fehlende Spalte zählt still | P3 |
  | Spielplan unlesbar → Spiel-Last | S1 |
  | Kader Fehler → `[]` | K2 |
  | Kader unsortiert | K1 |
  | Plan-Fehler → leere Menge | K4 |
  | Kaderseite eigene Plan-Regel | K3 |
  | nach Kader-Fehler weiter gefragt | K7 |
  | `loggedOnDate` Fehler → „nicht erfasst“ | LD3 |
  | Export leere Datei | E2 |
  | Cockpit archivierte zählen | C1 |
  | Cockpit Spielplan-Fehler → „kein Spiel“ | C2 (auch C3) |
  | Cockpit „Einheit heute“ trotz unlesbarem Spiel | C2 |
  | Cockpit Schalter unlesbar → „nur ACWR“ | C5 |
  | ACWR-Zeichen ohne Satz | C6 |
  | `betreutTeam` Fehler → „Keine Berechtigung.“ | A1 je Aktion |
  | `betreutTeam` Wurf geht durch | A1 wurf |
  | `activeClubOf` unlesbar → „kein Verein“ | A7 createTeamAsAT |
  | `mannschaftenUndVereine` → `[]` | A7 setPhysioTeams |
  | `setActiveClub` schweigt | A7 setActiveClub |
  | Formular schluckt Absage | A11 (auch A12) |
  | `staffTeamIds` Fehler → `[]` | T4 |
  | `teamLink` Fehler → „nicht betreut“ | T6 |
  | in `test-tracker-umhaengen`: `schreibrecht` `meine ?? []` | B37 Umhängen |
  | in `test-aktiv-schalten` G15: `(clubs ?? [])` | `setPhysioActiveAsAT Vereine nicht lesbar: …` |
  | in `test-briefing-load`: drei Gegenproben | F1 |
  | in `test-hub-ampel`: „archivierte zählen“ | G21 |
  | in `test-hub-ampel`: „liest archived_at nicht“ | G20 |
  | in `test-plan-zugang`: „staff_teams-Lesefehler als fremd“ | die staff_teams-Prüfung |

- **Selbsttest der Gegenproben**: Eine Gegenprobe, die ich zunächst schrieb, blieb grün: „ohne Modell verliert der Verletzte sein ‚verletzt‘“. Grund: `ZONE_VERLETZT.key` ist ohnehin `none`, meine Zeile in `monitoringTeam` war also wirkungslos. Ich habe Zeile und Gegenprobe zurückgenommen. L3 prüft jetzt `acwr: null` und die Zone `none`.
- **Aufrufer mechanisch gesucht** (`grep` nach `getAtClubs(`, `resolveActiveClub(`, `staffTeamIds(`, `teamLink(`, `loggedOnDate(`, `letztesSpiel`, `ownsTeam(`, `hasPlan|mitPlan|ohnePlan|athletenMitPlan`): Jede Aufrufstelle wertet den neuen Zustand aus. Treffer in `teamZugang.ts`, `startseiteBetreuerLaden.ts`, `staff/zuordnung.ts` und `gruppen/schreibenServer.ts` sind Parameter oder Kommentare. Neben `athletenMitPlan` gibt es keine zweite Regel „hat einen Plan“: Hub, Cockpit (Mannschaftsseite, Start von Trainer und Physio) und Kaderseite rufen sie.
- **Bekannte Grenze, laut statt still**: Ein Lesefehler von `daily_loads` oder `training_sessions` in `getLoadMaps` wirft weiter (K5 hält das fest: kein stiller Kaderstatus, sondern die Fehlerseite). Cockpit und Kaderseite zeigen dann die Fehlerseite statt einer Karte.

### Für frontend: Seite → neuer Zustand → was zeigen

Heute zeigt jede dieser Stellen eine schlichte `NichtGeladenKarte` oder ein „?“ mit `title`. Gestaltung, Wortlaut im Satz und Platz gehören frontend; der Satz kommt immer aus `lib/`.

| Seite / Komponente | Neuer Zustand | Was zeigen (heute minimal gebaut) |
|---|---|---|
| `app/page.tsx` (Start) | Vereine nicht lesbar | keine Wahlseite, Umleitung auf `/hub` (dort steht der Satz) |
| `hub/layout.tsx` | `lage.lesbar === false` | kein aktiver Verein, kein Vereinswechsler; nie „alle Vereine“ |
| `admin/layout.tsx` | `atClub.lesbar === false` | kein Verein in der Kopfzeile |
| `hub/page.tsx`, `hub/kadersetting/page.tsx`, `hub/physios/page.tsx` | Vereine nicht lesbar | Überschrift plus Karte „Vereine“ mit `VEREIN_NICHT_LESBAR`; **keine Umleitung** |
| `hub/verein-waehlen/page.tsx` | nicht lesbar; `?fehler=lesen` oder `?fehler=fremd` | Karte mit `VEREIN_NICHT_LESBAR`; nach einer Absage der Satz aus `VEREIN_WAHL_SATZ[fehler]` (heute bernsteinfarben über der Liste); Formular über `setActiveClubForm` |
| `admin/planung/PlansTab.tsx` | `staffTeamIds === null` oder Vereine nicht lesbar | Karte statt Planliste; nie die Pläne aller Mannschaften |
| `admin/templates/[templateId]/page.tsx` | Mannschaften oder Vereine nicht lesbar | Karte über dem Editor; Athletenliste leer, **mit** Satz |
| `admin/live/page.tsx`, `admin/progress/compare/page.tsx` | Vereine nicht lesbar (bei betreuten Mannschaften) | Karte `VEREIN_NICHT_LESBAR` |
| `hub/mannschaft/[teamId]/page.tsx`, `…/kader`, `…/matchday`, `…/conditioning` | `teamLink` nicht lesbar | Karte `MANNSCHAFTEN_NICHT_LESBAR`, **kein 404** |
| `hub/mannschaft/[teamId]/page.tsx` | `fakten.spiel.lesbar === false`; `verfahren === null`; `acwrModellLesbar === false` | Kopf „Spieltag nicht geladen“; Karten `VERFAHREN_NICHT_LESBAR`, `ACWR_MODELL_NICHT_LESBAR`; ACWR-Zeichen „Modell nicht geladen“; „Einheit heute“ offen (`null`) |
| `physio/page.tsx`, `trainer/page.tsx` | wie Mannschaftsseite (Cockpit) | dieselben Karten; Wellness-Kachel steht bei `verfahren === null` noch (siehe Befunde) |
| `hub/mannschaft/[teamId]/kader/page.tsx` + `components/hub/KaderStatusTable.tsx` | `kader === null`; `mitPlan === null`; `heuteErfasst === null`; Modell `null` | Karte Kader (dann nichts weiter); Karten Pläne und „heute erfasst“; in der Tabelle „? Plan“ und „? heute“ mit `title`, nie „ohne Plan“ oder „nicht erfasst“; `problem` nur bei `=== false` |
| `admin/monitoring/uebersicht/page.tsx` | `snap.enabled === null`, `snap.acwrModell === null` | Karten Verfahren und Modell; die Spalten der Verfahren fehlen |
| `admin/monitoring/acwr/page.tsx` | Kader nicht lesbar | Karte `KADER_NICHT_LESBAR` statt leerer Tabelle |
| ACWR-Export (Knopf, ruft `getAcwrExport`) | `{ok:false, message: KADER_NICHT_LESBAR}` | Meldung, keine Datei (der Aufrufer zeigt `message` schon) |
| `admin/plans/[planId]/page.tsx` + `components/plans/PlayerMonitoringInsight.tsx` | `enabled === null`, Modell `null` | „Verfahren nicht geladen“, ACWR „Modell nicht geladen“ |
| `components/blocks/BlockMatrix.tsx` | `enabled === null`, `acwrModellLesbar === false` | bernsteinfarbene Zeile mit dem jeweiligen Satz, keine Zeichen-Spalten |
| `components/briefing/PlayerBriefingModal.tsx` | `readiness.enabled === null`; `load.model === null`; `trackerEnabled === null` | Kachel „Verfahren · nicht geladen“; ACWR „Modell nicht geladen“, akut und chronisch „–“; Satz „Ob das GPS-Modul aktiv ist, konnte gerade nicht geladen werden.“ |
| Hub-Aktionen (Formulare im Hub) | Absage mit `ZUGANG_LESEFEHLER` oder `VEREIN_NICHT_LESBAR` | die vorhandene Fehlerstelle zeigt `message`; neu ist nur der Wortlaut |

### Zeilen für `ARCHITEKTUR.md` (docs-Durchgang, fertig zum Einfügen)

Neu, unter „Welcher Verein ist aktiv?“ (ersetzt Zeile 37):
```
| Welcher Verein ist aktiv, und wohin leitet eine Seite deshalb um? (ath-b1qr) | `lib/vereinWahl` — `vereinLage(clubs \| null, cookie)` → `{ lesbar: false }` oder `{ lesbar: true, clubs, active, needsSelection }`; `vereinUmleitung(seite, lage)` für `start`, `hub`, `verein-waehlen`, `kadersetting`, `physios`: ist der Verein nicht lesbar, leitet keine Seite um (sonst Schleife Hub ↔ Vereinswahl), nur der Start geht auf `/hub`, wo der Satz steht; nie „alle Vereine“. Sätze `VEREIN_NICHT_LESBAR`, `VEREIN_WAHL_SATZ`. Rein, ohne Datenbank. Daten: `lib/hub` — `getAtClubs` → `AtClub[] \| null` (`null` = `staff_clubs` nicht lesbar, Protokoll `Vereine nicht lesbar: staff_clubs Fehler`), `resolveActiveClub` → `VereinLage`. Aktionen: `hub/actions` `setActiveClub` (Satz statt stiller Rückkehr), `setActiveClubForm` (Absage → `/hub/verein-waehlen?fehler=lesen\|fremd`), `activeClubOf`, `mannschaftenUndVereine` lehnen bei `null` mit dem Satz ab. Prüfung: `scripts/test-lesefehler-b1qr.mjs` V (alle Lagen × Seiten, Schleifenfreiheit), H, A |
```

Neu, unter „Darf er auf diese Mannschaft?“ (ersetzt Zeile 29):
```
| Darf er auf **diese** Mannschaft? | `lib/data/teams` — `staffTeamIds` → `string[] \| null`, `teamLink` → `{ lesbar: false } \| { lesbar: true, team \| null }`: `null` bzw. `lesbar: false` heißt `staff_teams` nicht lesbar, nie „betreut nichts“ und nie 404 (`notFound()` nur bei `team: null`); Satz `MANNSCHAFTEN_NICHT_LESBAR`. In `hub/actions` `betreutTeam(admin, profileId, teamId)` → `{ ok } \| { ok: false, message }`, Lesefehler → `ZUGANG_LESEFEHLER` (ath-b1qr; vorher `ownsTeam` → „Keine Berechtigung.“). Prüfung: `test-teams` §7, `test-lesefehler-b1qr` A/T, `test-tracker-umhaengen` B37 |
```

Neu:
```
| Welche Verfahren nutzt die Mannschaft, welches ACWR-Modell, ist GPS an (die Zeile `monitoring_config`)? (ath-b1qr) | `lib/monitoringConfig` — `werteMonitoringConfigAus({ data, error })` (rein) und `ladeMonitoringConfig(supabase, teamId)` → `{ schalter, tracker, acwrModell }`; Fehlerantwort, Wurf, Liste → alles `null` („nicht lesbar“, nie „aus“, nie „gekoppelt“); ohne Zeile → alles aus, Standardmodell; ohne Mannschaft keine Abfrage. Modell über `lib/acwrModel.modellAusZeile` (fehlende Spalte `acwr_model` → `null`). Satz `VERFAHREN_NICHT_LESBAR`, Protokoll `Einstellung nicht lesbar: monitoring_config Fehler`. Gerufen von `lib/monitoringTeam.loadTeamMonitoring`, `lib/briefing/load`; `lib/cockpit` über `loadTeamMonitoring`. Prüfung: `test-lesefehler-b1qr` M/L/C, `test-briefing-load` F. **Grenze:** weitere Leser der Zeile lesen sie noch selbst (siehe Befund-Bead aus ath-b1qr) |
```

Neu:
```
| Hat ein Athlet einen Plan? (ath-8vw2) | `lib/plans/activePlan` — `zaehltAlsPlan(plan)` (`archived_at === null`; wirft, wenn `archived_at` nicht gelesen wurde), `athletenMitPlan(plaene)`; Typ `PlanFuerVersorgung`. Das Datum zählt nicht (offene Frage an HG: abgelaufene und kommende Pläne). Gerufen von `lib/hub.getHubContext` (Kachel), `lib/cockpit` (Mannschaftsseite, Start von Trainer und Physio) und `lib/kaderLaden.ladeKaderStatus` (Kaderseite) — eine Antwort, drei Leser. Prüfung: `test-lesefehler-b1qr` P (300 Zufallsfälle), K3, C1; `test-hub-ampel` G20/G21 |
```

Neu:
```
| Wer ist im aktiven Kader, wer hat einen Plan, wer hat heute erfasst (Kaderseite, ACWR-Seite, CSV-Export)? (ath-b1qr) | `lib/kaderLaden` — `ladeAktivenKader(supabase, spalten, teamId?)` (`selectAll` nach `id`, dann nach Name `de`; `null` = nicht lesbar, nie `[]`), `ladeKaderStatus(supabase, teamId, heute)` → `{ kader: null }` oder `{ kader, mitPlan \| null, heuteErfasst \| null, lasten, acwrModell \| null }` in zwei Runden; Sätze `KADER_NICHT_LESBAR`, `PLAENE_NICHT_LESBAR`, `ERFASST_NICHT_LESBAR`. „Heute erfasst“: `lib/loadData.loggedOnDate` → `Set \| null` (über `selectIn`). Gerufen von `hub/mannschaft/[teamId]/kader`, `admin/monitoring/acwr`, `getAcwrExport`. **Grenze:** `lasten` (`getLoadMaps`) wirft bei einem Lesefehler weiter (Fehlerseite, nicht still). Prüfung: `test-lesefehler-b1qr` K/LD/E (1 203 Athleten) |
```

Neu, bei `lib/heute`:
```
| Wann war das letzte Spiel, wenn eine der beiden Quellen nicht lesbar ist? (ath-b1qr) | `lib/heute` — `letztesSpielDatum(spielplan, spielLast)` mit `Lesung<T>`: Spielplan mit Datum gewinnt; Spielplan nicht lesbar → nicht lesbar (nie „kein Spiel“); Spielplan leer → Spiel-Last, wie sie ist. `lib/cockpit` gibt `fakten.spiel: Lesung<string \| null>`; nicht lesbar → `trainingHeute` `null`. Prüfung: `test-lesefehler-b1qr` S (3 × 3), C2–C4 |
```

Zu ändern:
- **Zeile 38** (Hub-Kachel), Ende von „**Grenzen:**“: den Satz „Der Hub liest Pläne mit archivierten (… zwei Antworten auf ‚hat einen Plan‘, ath-8vw2)“ ersetzen durch „Pläne zählen nach `lib/plans/activePlan` (archivierte nicht, seit ath-b1qr/ath-8vw2 wie Cockpit und Kaderseite)“.
- **Zeile 94** (Belastung): die „**Grenze:**“ („`lib/monitoringTeam` … und `lib/briefing/load` … rechnen bei einem Lesefehler weiter gekoppelt (ath-b1qr)“) streichen und ersetzen durch: „`lib/monitoringTeam` und `lib/briefing/load` lesen das Modell über `lib/monitoringConfig`; nicht lesbar → kein ACWR-Wert (ath-b1qr). Eine Zeile ohne Spalte `acwr_model` heißt jetzt auch in `teamAcwrModel` ‚nicht lesbar‘ (`modellAusZeile`).“

Für `docs/grosses-update.md` (nur Code, keine Migration): nichts an der Datenbank. Die Hub-Aktionen antworten bei einem Lesefehler mit einem anderen Satz; `setActiveClub` gibt jetzt eine Antwort zurück, statt still umzuleiten. Ein Tab mit alter Vereinswahl ruft weiter `setActiveClub`: Die Umleitung bei Erfolg ist gleich, eine Absage kommt als Antwort statt als Umleitung.

### Befunde (außerhalb des Plans, nicht gebaut; Vorschlag für Beads)
1. **class a, Size M**, `Files: src/app/training/wellness/daten.ts, src/app/training/page.tsx` (bestätigt) sowie ungeprüft `src/app/training/acwr/{daten,actions}.ts, src/app/admin/monitoring/{actions.ts, wellness/actions.ts, tracker/actions.ts}, src/app/admin/monitoring/{einstellungen,submax,cmj,wellness,entry,team-wochen,hrv}/page.tsx, src/app/admin/monitoring/tracker/{zuordnung,daten,einrichtung}/page.tsx, src/lib/trackerLoad.ts, src/lib/tracker/konfig.ts`. Diese Leser lesen `monitoring_config` selbst (`grep 'from("monitoring_config")'`: 22 Dateien; davon sind `acwrModel.ts` und `monitoringConfig.ts` die Antwort aus diesem Durchgang, `schalter.ts` richtig, 2 bestätigt falsch, 17 ungelesen). Bestätigt sind zwei: `training/wellness/daten.ts:111-116` und `training/page.tsx:145-147` werten nur `data` aus. Ist die Zeile nicht lesbar, verschwinden für die Athletin Morgen-Check, Wellness und HRV, als wären sie aus. Grund für a: Das erreicht eine Athletin heute, sobald die Lesung scheitert. `lib/monitoring/schalter.ts` macht es richtig (Satz bei `error`). Die übrigen 17 Dateien habe ich nicht gelesen. Vorschlag: `ladeMonitoringConfig` rufen.
2. **class a, Size S**, `Files: src/lib/auth/teamZugangServer.ts`: `betreuteTeamIds` verschluckt Fehler von `staff_teams` (leere Liste). „Sehen“-Absagen begründen dann mit „fremd“ statt mit dem Lesefehler. Das öffnet nichts (eine leere Liste heißt Nein), sagt aber das Falsche.
3. **class h, Size S**, `Files: src/lib/monitoringTeam.ts`: Die Abfragen `cmj` und `submax` in `loadTeamMonitoring` prüfen `error` nicht (leere Liste statt „nicht lesbar“). Gruppe `lesefehler`.
4. **class h, Size S**, `Files: src/lib/cockpit.ts`: Die `profiles`-Abfrage des Cockpits ist nicht geblättert (über 1 000 Spieler einer Mannschaft unrealistisch, aber ohne Riegel). Gruppe `ladezeit-riegel`.
5. **class h, Size S**, `Files: src/app/hub/kadersetting/page.tsx, src/app/hub/physios/page.tsx`: einfache `profiles`-Abfragen ohne Fehlerprüfung (leer statt Karte). Frontend-Gebiet.
6. **class h, Size S**, `Files: src/app/physio/page.tsx`: `WellnessHrvKarte` steht, wenn die Schalter nicht lesbar sind. Die Karte selbst sagt nichts Falsches, die Verfahren-Karte steht darüber; frontend soll entscheiden.
7. **class h, Size S**, `Files: src/app/admin/monitoring/export-actions.ts`: Wirft `getDailyDetails` im Export, wirft die Server-Aktion (laut, kein stilles Leer). Eine Antwort mit Satz wäre sauberer.
8. **class h, Size S**, `Files: src/lib/gruppen/schreibenServer.ts`: Der Kommentar in Zeile 33 sagt „`staffTeamIds` … verwirft den Fehler und gaebe eine leere Liste“. Seit ath-b1qr stimmt das nicht mehr; die eigene Abfrage dort kann bleiben, der Satz muss angepasst werden.
9. **class h**: `lasten` (`getLoadMaps`) wirft bei einem Lesefehler von `daily_loads` oder `training_sessions`. Cockpit und Kaderseite zeigen dann die Fehlerseite statt einer Karte (laut, nicht still; K5 hält das fest).

### Questions raised
- Die offene Frage aus dem Plan bleibt: Zählt ein abgelaufener oder erst kommender Plan als „hat einen Plan“? Gebaut wie heute (das Datum zählt nicht), Regel an **einer** Stelle (`zaehltAlsPlan`). Eine Entscheidung ändert nur diese Funktion und P1–P6.
- Datenschutz: Keine neue Lesung von Gesundheitsdaten. Die Protokollzeilen tragen nur Tabelle und festes Wort; `sauber()` prüft in jedem Fehlerfall, dass weder Meldung noch Kennung im Protokoll stehen. Die neue Adresse `?fehler=lesen|fremd` trägt nur das feste Wort. Kein Bedenken offen.

### Blockers
none

### Blocked tool calls
- `sed -i` auf die Import-Zeilen mehrerer Seiten → vom `worker_guard`-Hook des Team-Plugins abgelehnt („file-writing command on an unresolvable path“) → die Zeilen einzeln mit dem Edit-Werkzeug geändert, nicht wiederholt.

### Leftovers
- Im Scratch-Ordner: `backend/vorher/` (Auszug von `git archive HEAD` für die Vorher-Messung, mit Verweis `node_modules` auf den Worktree) und `backend/vorher.tar`. Laut `team:backend` lösche ich Scratch nicht; das macht der Lead.
- Die Testskripte legen eigene Temp-Ordner unter dem System-`tmpdir` an (`lesefehler-b1qr-*` u. a.), wie die bestehenden Skripte.
- Im Worktree nichts Fremdes. Neu, nicht von Git erfasst: `scripts/test-lesefehler-b1qr.mjs`, `src/lib/kaderLaden.ts`, `src/lib/monitoringConfig.ts`, `src/lib/vereinWahl.ts`.

## Critical review — ath-b1qr (mit ath-1648, ath-8vw2)
Reviewing: diff at c04f829 (`git diff 4104630 HEAD`, 52 Dateien), depth standard, round 1
Verdict: concerns

Kurz: Die Rechte halten. Kein Lesefehler erweitert ein Recht, keine Aufrufstelle liest das neue Objekt als wahr. „Nicht lesbar“ wird nirgends zu „alle Vereine“, und es gibt keine Umleitungsschleife, auch nicht mit altem Cookie. Für „hat einen Plan“ gibt es eine Regel. Ohne Modell entsteht kein ACWR-Wert, und Verletzte bleiben „verletzt“. Die Ladezahlen stimmen. Offen sind zwei Befunde der Klasse a in Dateien dieses Diffs: In `loadTeamMonitoring` werden die Fehler von CMJ und Submax verworfen (Backend-Befund 3, dort als h geführt), und auf vier Seiten des Diffs werden Fehler weiterer Abfragen verworfen (darunter Backend-Befund 5). Backend-Befund 1 ist zur Hälfte falsch belegt.

Findings:
  - src/lib/monitoringTeam.ts:231-245, 333-336, 351-354 — Problem: Die Abfragen `cmj_tests` und `submax_hr_tests` lesen nur `data`, `error` wird verworfen. Bei einem Lesefehler bekommt jeder Spieler `cmjStatus([])` bzw. `submaxStatus([])`, also die Zone „kein Wert“. Der Trend ist leer, und `counts.cmj`/`counts.submax` zählen 0. Das ist dieselbe Familie, die der Diff für `monitoring_config` in derselben Funktion schließt („Leerwert als Messwert“). · Trigger: CMJ oder Submax eingeschaltet, Abfrage scheitert. Monitoring-Übersicht, „Heute“ (Mannschaft, Trainer-Start, Physio-Start), Blockseite und Einzelplan zeigen „kein Test“ statt „nicht geladen“. · Fix: `error` beider Antworten prüfen. Bei Fehler je Verfahren ein eigener Zustand: Marker `null` plus Kennzeichen je Verfahren, z. B. `nichtLesbar: Set<Verfahren>` oder `counts.cmj: null`, Protokoll nur mit Tabelle und festem Wort. Dazu eine Gegenprobe in Teil L von `test-lesefehler-b1qr` · Owner: backend (Lader), frontend (Satz) · Class: a — ein Betreuer sieht heute bei einem Lesefehler „kein CMJ/Submax-Wert“ für alle Spieler, als wäre das das Ergebnis (Backend: h) · In diff: ja (Datei und Funktion sind im Diff umgebaut, diese Zeilen nicht; Größe S)
  - src/app/hub/kadersetting/page.tsx:58-63, src/app/hub/physios/page.tsx:51-56, src/app/admin/planung/PlansTab.tsx:25-44 + 59-73, src/app/admin/templates/[templateId]/page.tsx:193-198 + 201 — Problem: Alle vier Seiten sind im Diff und stehen im Seitenplan von frontend. Neben den umgestellten Lesungen verwerfen sie weitere Fehler: Kadersetting `profiles` (alle Mannschaften ohne Athleten), Physios `profiles` („keine Physios“), Planliste `training_plans` (`plans ?? []` → „keine Pläne“) und `teams` (`teamRows = []`; mit aktivem Verein ist der Bereich dann leer, also wieder „keine Pläne“), Vorlage `profiles` und `teams` (keine wählbaren Athleten ohne Satz). Der neue Kommentar in PlansTab.tsx:47-48 verspricht „nie ‚keine Pläne‘“, das gilt aber nur für `staffTeamIds`. · Trigger: eine dieser Abfragen scheitert · Fix: je Abfrage `error` prüfen und `NichtGeladenKarte` mit dem passenden Satz zeigen, wie in diesem Diff für Vereine und Mannschaften. Im frontend-Durchgang, der diese Seiten ohnehin anfasst · Owner: frontend · Class: a — der Athletiktrainer sieht bei einem Lesefehler eine leere Liste als Ergebnis (Backend-Befund 5 nennt zwei der vier Seiten als h) · In diff: ja (Dateien im Diff, Zeilen nicht geändert; außerhalb der Liste, soweit über die geänderten Funktionen hinaus)
  - Backend-Befund 1 (`Files:` training/wellness/daten.ts, training/page.tsx, …) — Problem: Für `src/app/training/wellness/daten.ts` ist „bestätigt“ falsch. `ladeMorgenCheck` nimmt den Fehler von `monitoring_config` in `ladefehler` auf (daten.ts:110). Beide Leser zeigen dann „Konnte nicht geladen werden“: `training/wellness/page.tsx:12-13` und `training/@blatt/(.)wellness/page.tsx:22-23`. Bestätigt ist nur `src/app/training/page.tsx:120-171`: `{ data: cfg }` verwirft den Fehler, und Wellness- und HRV-Kachel samt `offen.wellness/hrv` verschwinden. · Trigger: `monitoring_config` scheitert auf der Startseite der Athletin · Fix: Befund-Bead mit `Files: src/app/training/page.tsx` (bestätigt, Größe S). Die 17 ungelesenen Leser als eigene Prüfliste oder als Sammelbefund, nicht als „bestätigt“ · Owner: lead (Bead), frontend (Startseite) · Class: a — erreicht heute eine Athletin (Startseite), wenn die Lesung scheitert · In diff: nein
  - src/lib/auth/teamZugangServer.ts:24-32 (Backend-Befund 2) — Problem: Bestätigt. `betreuteTeamIds` verwirft den Fehler von `staff_teams`, und `darfTeam` sagt dann Nein mit der Begründung „fremd“. Das ist eine vierte eigene Lesung von `staff_teams` neben `staffTeamIds`, `teamLink` und `betreutTeam`, also nahe an „zweite Antwort“. Aufrufer: `admin/monitoring/einstellungen/page.tsx:34`, `admin/monitoring/import/page.tsx:30`, `tageswerte-actions.ts:103/165/194`, `physio/termine/actions.ts:387`. · Trigger: Lesefehler `staff_teams` · Fix: `staffTeamIds` rufen oder dieselbe Dreiteilung, Absage mit `ZUGANG_LESEFEHLER` · Owner: backend · Class: a — falsche Absagebegründung für Betreuer auf sechs Wegen (öffnet nichts) · In diff: nein
  - Backend-Bericht, „Alle 12 Aufrufstellen“ (`betreutTeam`) — Problem: Gezählt sind 11 Aufrufe. An 4104630 steht `await ownsTeam(` 11-mal, an HEAD `betreutTeam(` 11-mal plus die Definition. Teil A1 deckt alle 11 Aktionen ab. Die Zahl 12 stammt wohl aus dem Brief und aus dem Plan-Review, das die Definition mitzählt. · Fix: im Bericht und in allen weiteren Texten „11 Aufrufe“ · Owner: backend/docs · Class: h — Behauptung ohne Rechnung, ohne Folge für den Code · In diff: nein (nur Bericht)
  - Backend-Befunde 4, 6, 7, 8, 9 — Klassen h nachvollzogen und bestätigt (4: Cockpit-Kader ohne Blättern, über 1 000 Spieler je Mannschaft unrealistisch; 6: Karte „Verfahren“ steht über der Wellness-Karte; 7 und 9: laut statt still; 8: Kommentar). Keine Änderung.

Class closed: n/a

Evidence:
- Punkt 1, Rechte. `betreutTeam`: 11 Aufrufe in `hub/actions.ts` (222, 245, 273, 319, 391, 442, 624, 709, 847, 885, 932). Jeder liest `zugang.ok`, keiner wertet das Objekt als Wahrheitswert. Fehlerantwort und Wurf geben `ZUGANG_LESEFEHLER`. `deletePlayerAsAT` behält `zeile: "bleibt"`, die Sätze von `createPlayerAsAT` und `createPhysioAsAT` bleiben über `nein` erhalten. `activeClubOf`: zwei Aufrufer (165, 611), beide prüfen `ok`. Es nutzt jetzt `getAtClubs`, das Zeilen ohne Verein im Verbund weglässt; das ist strenger als vorher, nicht weiter. `mannschaftenUndVereine` wirft bei `null` (150-151). `setActiveClub` gibt bei Fehler und bei fremdem Verein einen Satz zurück und setzt kein Cookie. `setActiveClubForm` ist ein neuer Endpunkt, prüft über `setActiveClub` Rolle und Zugehörigkeit, und in der Adresse steht nur `lesen|fremd`. Einziger Aufrufer ist das Formular der Vereinswahl. `staffTeamIds`: drei Aufrufer (PlansTab, Vorlage, `tracker/schreibrecht`), alle prüfen `null` vor jeder Nutzung. In der Vorlage geht nie `null` an `new Set`. `admin/groups/page.tsx` ruft `staffTeamIds` seit ath-pz7.12 nicht mehr (`lib/gruppen/laden` hat einen eigenen Zustand `geladen`). `teamLink`: vier Seiten, alle prüfen `lesbar`, `notFound()` steht nur bei `team: null`. `schreibrecht`: `meine === null` gibt `ZUGANG_LESEFEHLER` vor `darfTeamPlanen`.
- Punkt 2, Verein. Planliste: eine Karte bei `staffTeamIds === null` oder `!lesbar`. Vorlage: `allowed` ist leer, mit Satz. Live und Vergleich: eine Karte, wenn `staff_teams` betreut werden. Trainer ohne staff_teams bleiben unberührt, und ihr Bereich hängt nicht am Verein (`me.team_id`). Umleitungen: Ich habe `vereinUmleitung` für jede Lage × Seite von Hand nachgeprüft. Die Vereinswahl wertet nur die Zahl der Vereine, nicht das Cookie, deshalb trägt das Schleifenmodell aus V8 (gleiche Lage auf allen Seiten) auch die wirkliche Vereinswahl mit `cookie=null`. Altes Cookie, das zu keinem Verein mehr passt: Bei zwei Vereinen geht der Hub zur Wahl, und die Wahl bleibt (zwei Vereine). Bei einem Verein ist dieser aktiv, ohne Umleitung. Bei „nicht lesbar“ bleiben alle Seiten stehen, nur `/` geht auf `/hub`. Start bei zwei Vereinen mit gültigem Cookie geht weiter zur Wahl, wie an 4104630. Die Layouts (Hub, Admin) leiten nicht um.
- Punkt 3, Aufrufer per `git grep` an HEAD: `getAtClubs`, `resolveActiveClub`, `staffTeamIds`, `teamLink`, `loggedOnDate` (nur `kaderLaden`), `loadTeamMonitoring` (Cockpit, Blockseite, Übersicht, Einzelplan), `buildTeamCockpit` (Mannschaft, Trainer, Physio), `ladeMonitoringConfig` (Monitoring, Briefing), `counts.acwr` (nur Cockpit, `?.` → `null`), `enabled` (Übersicht `?? alle aus` nur für die Spalten, dazu die Karte; BlockMatrix, PlayerMonitoringInsight und Briefing mit `=== null`-Zweig). Kein `new Set(null)`, kein `?? []` und kein `!x` auf einem neuen `null` gefunden. Funde außerhalb der geänderten Funktionen stehen oben.
- Punkt 4, „hat einen Plan“: `athletenMitPlan`/`zaehltAlsPlan` werden nur von `hub.ts:183`, `cockpit.ts:160-161` und `kaderLaden.ts:123` gerufen. Eine zweite Regel habe ich nicht gefunden (`grep` nach `hasPlan|mitPlan|ohnePlan|withPlan`). BlockMatrix und `training/startseite` meinen etwas anderes. Der Wurf: Hub und Kaderseite fangen ihn ab („Pläne nicht lesbar“). Im Cockpit ist er nicht abgefangen, aber alle drei `select` wählen `archived_at` (`cockpit.ts:137`, `hub.ts` „player_id, archived_at“, `kaderLaden.ts:118`). Der Wurf ist heute also nicht erreichbar und wäre sonst die Fehlerseite, laut. Alle drei lesen denselben Kader: aktive Spieler der Mannschaft.
- Punkt 5, Statistik: Ohne Modell ist `monitoringTeam` nach `continue` bei `acwr`, `acwrPrev` und `counts.acwr` `null`, `acwrKey` bleibt `"none"`. Verletzte bleiben „verletzt“: im Cockpit-Zeichen (Label zuerst `verletzt`), in der Übersicht (`acwrZone(p.acwr, p.verletzt)`, uebersicht:213), im Einzelplan (`acwrZone(…, pm?.verletzt)`) und im Briefing (`acwrZone(acwrWert, acwrVerletzt)` → Label „Verletzt“). Akut und chronisch im Briefing sind `null`. Auf der Kaderseite gilt `acwrModel !== null && …` (90). „Ø ACWR“ fehlt bei `acwrSchnitt null` (TeamCockpit:90). Die Kaderseite markiert und sortiert nur `hasPlan === false`. „? Plan“ und „? heute“ zählen weder als gut noch als schlecht. Ohne lesbare Schalter werden keine Verfahren gefragt, und `wellnessHeute` ist `null`.
- Punkt 6, Blättern und Ladezahlen: `ladeAktivenKader` nutzt `selectAll` nach `id` und sortiert danach mit `localeCompare(…, "de")`. `loggedOnDate` nutzt `selectIn` nach `id` mit `eq: log_date`; `daily_loads` hat `id` als Primärschlüssel (0004). `ladeMitPlan` nutzt `selectIn` nach `id`. Gezählt mit `scripts/ladezeit/zaehle.mjs` (`analysiereSeite`), Arbeitsbaum gegen 4104630. Den alten Stand habe ich aus `git show`/`git cat-file` in einem Dateisystem im Speicher gelesen, nichts geschrieben. Der erste Versuch las Ordner als Datei und gab falsche Zahlen; ich habe ihn verworfen und mit `cat-file -t` neu gezählt. Kaderseite 7/10/4 → 2/9/0 (Runden/Abfragen/ohne Riegel), ACWR 3/9/1 → 3/9/0. Hub 3/13/3, Mannschaft 4/29/5, Blockseite 8/26/13, `/einwilligung/[token]` 2/12/0 und `/change-password`, `/nickname`, `/consent` mit 0/0/0 stehen an beiden Ständen gleich. Damit stimmt die Aussage des Backends, dass die übrigen Änderungen in `budget.json` (Blockseite 25 → 26, einwilligung 11 → 12, change-password 5 → 0, consent 1 → 0, consent/physio 2 → 0, nickname 3 → 0) aus früheren Merges stammen. Der Bericht nennt `/change-password` und `/nickname` dabei nicht. Die Summen 271 → 266, 746 → 745 und 313 → 308 passen zu den beiden geänderten Seiten (−5/−1/−5). Die Summen selbst habe ich nicht neu gezählt.
- Punkt 7, die neun Befunde: siehe oben. 1 ist für `daten.ts` widerlegt und für `training/page.tsx` bestätigt. 2 ist bestätigt (a). 3 und 5 stufe ich auf a hoch, weil sie in Dateien des Diffs liegen. 4 und 6–9 bleiben h.
- Tests (Stufe standard): `test-lesefehler-b1qr` hat A1 über alle 11 Aktionen × Fehlerantwort/Wurf, mit A13/A14 als Gegenstück „lesbar lässt durch“. V8 ist ein echter Schleifenlauf. Die Gegenproben verlangen je eine benannte Prüfung (`muss`), und eine nicht greifende Ersetzung macht rot. `test-hub-ampel` G21 hat die Vorbedingung G21b, dass Spieler nur mit archivierten Plänen vorkommen, und die Gegenprobe „Hub zählt archivierte“ ist an G21 gebunden. Lücke laut Kopf: Seiten (JSX) prüft kein Test. Für Planliste, Vorlage, Live, Vergleich, Hub, Kadersetting, Physios und Vereinswahl tragen nur `tsc` und Lesen.
- Lauf: `node scripts/check.mjs lesefehler` → `GRUEN – tsc und 2 Testskripte (41.0 s)`.
- Worktree danach: `git status --porcelain --untracked-files=all` → leer.

Not checked:
- Die Summen in `budget.json` über alle Seiten (nur die 13 genannten Seiten gezählt), `test-ladezeit.mjs` nicht gelaufen.
- Die übrigen Testskripte, die der Backend-Bericht nennt (kein voller Lauf laut Brief), und keine Mutation selbst ausgeführt (Stufe standard).
- Die 17 ungelesenen Leser von `monitoring_config` aus Backend-Befund 1.
- Ob RLS dem Athletiktrainer `profiles` fremder Mannschaften zeigt. Die Kaderseite lädt `ladeKaderStatus` jetzt gleichzeitig mit `teamLink`, also auch für eine fremde Mannschaft, bevor `notFound()` greift. Gezeigt wird nichts, aber ein Wurf von `getLoadMaps` gäbe dort die Fehlerseite statt 404.
- Das Aussehen der Fehlerzustände: frontend-Runde 2 und device. Für device bleiben Schritt 2 (gleiche Spieler ohne Plan auf Hub, Mannschaft und Kader) und Schritt 3 (Vereinswechsel ohne Schleife) die einzigen Laufzeitbelege.
- Außerhalb, nur bemerkt: `training/wellness/page.tsx:13` und `@blatt/(.)wellness/page.tsx:23` zeigen der Athletin die rohe Fehlermeldung von PostgREST („Konnte nicht geladen werden (…)“). Keine Gesundheitswerte, aber eine technische Meldung in der Oberfläche; schon vor diesem Diff so.

Blocked tool calls: `git archive --format=tar -o <scratch>/basis-4104630.tar 4104630 src` → vom Hook `critical_readonly.py` (team-Plugin) als schreibender Befehl im Projekt abgelehnt → nicht wiederholt, keine Kopie angelegt. Den alten Stand habe ich stattdessen nur lesend über `git cat-file`/`git show` in ein Dateisystem im Speicher von `zaehle.mjs` gegeben. Es wurde nichts geschrieben; die Absage betraf das Schreiben der Archivdatei, nicht das Lesen.

Files left: keine (nichts in den Scratch-Ordner geschrieben außer diesem Bericht).

## Frontend report — ath-b1qr (mit ath-1648, ath-8vw2), Durchgang 1

Nicht committet (Git gehört dem Lead). 15 Dateien, 158 Zeilen hinzu, 48 weg (`git diff --stat`). Kein neuer Baustein außer **einem** gemeinsamen (`CockpitNichtGeladen`, weil drei Seiten ihn brauchen), kein neues Design, kein Normalzustand umgebaut.

### Did

**Baustein**
- `src/components/start/Bloecke.tsx`: neu `CockpitNichtGeladen({ verfahrenLesbar, acwrModellLesbar, mitVerfahren? })`. Er ruft nur `NichtGeladenKarte` mit den Sätzen aus `lib/` auf. Fehlen Verfahren **und** Modell (kommen aus derselben Zeile `monitoring_config`, fehlen meist zusammen), steht **eine** Karte „Verfahren und ACWR-Modell“ mit beiden Sätzen statt zwei gleicher Karten, die „Heute“ um rund 300 px nach unten schoben. Gerufen von Mannschaftsseite, Start Trainer, Start Physio, Blockseite, Monitoring-Übersicht (vorher je zwei Zeilen Eigenbau).

**Seiten und Komponenten**
- `physio/page.tsx` (Backend-Befund 6): Sind die Schalter nicht lesbar, steht in der Karte „Wellness und HRV“ nicht mehr „… nicht aktiv“ (das wusste die App nicht), sondern `NichtGeladenKarte` mit `VERFAHREN_NICHT_LESBAR`. Die Verfahren-Karte darunter entfällt dort (`mitVerfahren={false}`), das Modell steht weiter als Karte.
- `hub/kadersetting/page.tsx`, `hub/physios/page.tsx` (Backend-Befund 5, Code-Prüfung Befund 2): `profiles` prüft `error`; Karte „Athleten“ mit `KADER_NICHT_LESBAR` bzw. „Physios“. Physios: auch die Zuordnung (`staff_teams`, Admin-Client) prüft `error` (sonst standen alle Physios ohne Mannschaft da). Protokoll je Fall: `console.error("<…> nicht lesbar:", <Tabelle>, "Fehler")`.
- `admin/planung/PlansTab.tsx` (Code-Prüfung Befund 2): `training_plans`, `teams`, `profiles` (Athleten) und `training_days` prüfen `error`; Karte „Pläne“ / „Mannschaften“ / „Athleten“, nie die leere Liste.
- `admin/templates/[templateId]/page.tsx` (Code-Prüfung): `profiles` (Athleten) und `teams` prüfen `error`; die vorhandene Karte „Athleten“ über dem Editor zeigt dann `KADER_NICHT_LESBAR` bzw. `MANNSCHAFTEN_NICHT_LESBAR`. Die Athletenliste bleibt leer, mit Satz.
- `admin/blocks/[blockId]/page.tsx`, `components/blocks/BlockMatrix.tsx`: die zwei bernsteinfarbenen Textzeilen in der Client-Matrix sind weg, die Seite zeigt über der Matrix `CockpitNichtGeladen`. Grund: eine Karte wie überall, und `Bloecke` kommt nicht ins Client-Bundle der Matrix (First Load `/admin/blocks/[blockId]` 131 kB, Build ok).
- `components/briefing/PlayerBriefingModal.tsx`: die Kachel „Verfahren · nicht geladen“ war ein Knopf ohne Wirkung. Sie öffnet jetzt dieselbe Tafel wie die Verfahren, dort steht „Verfahren nicht geladen“.
- `components/hub/KaderStatusTable.tsx`: „? Plan“ und „? heute“ in `text-gray-400`, nicht im Grau von „✗ Plan“ (`gray-600` = kein Plan). Sonst unverändert.
- `components/plans/PlayerMonitoringInsight.tsx`: die neue Zeile „Verfahren nicht geladen“ trug `text-[11px]` und hob die Ratsche in `test-design.mjs` über die Basis (491 > 490, ROT); jetzt `text-stufe-12 text-gray-400`.
- `hub/verein-waehlen/page.tsx`: die Absage nach `?fehler=lesen|fremd` steht als `Feedback type="error"` in einem `role="alert"` (wie jede andere Absage der App) statt als bernsteinfarbener Absatz.
- Ohne Änderung, weil das Bild stimmt: Hub, Kaderseite, Mannschaftsseite (außer Karten-Helfer), `admin/live`, `admin/progress/compare`, ACWR, Einzelplan (`Modell nicht geladen`, `Verfahren nicht geladen`), Layouts.

### Why
- Satz 2: nirgends ein Ersatzwert; was nicht lesbar war, sagt `NichtGeladenKarte` mit dem Satz aus `lib/`. Einzige neue Sätze: `PHYSIOS_NICHT_LESBAR` als Konstante in `hub/physios/page.tsx` (in `lib/` fehlte einer; Vorschlag an backend, ihn dorthin zu ziehen).
- Zwei gleiche Karten übereinander und drei Kopien derselben Zeilen sind die Familie „zweite Antwort“; darum der eine Helfer.
- Die Seiten der Code-Prüfung (Nachricht msg_d1c1cb8ecd02) sind erledigt: kadersetting, physios, PlansTab (`training_plans`, `teams`), Vorlage (`profiles`, `teams`).

### Evidence

Jeder Fehlerfall wurde **erzwungen**: ein temporärer Rahmen in `src/lib/supabase/server.ts` ließ je Seite bestimmte Tabellen als Fehlerantwort antworten (Liste in einer Datei im Scratch). Zurückgenommen, `git diff --exit-code -- src/lib/supabase/server.ts` → Exit 0. Dev-Server auf 3125 gestoppt (`lsof` auf 3125: leer). Es wurden keine Daten geändert (nur lesende Seitenaufrufe; die Vorlage gibt es lokal nicht, ihre Zeile wurde im Rahmen vorgetäuscht, nichts geschrieben). Bilder: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-b1qr-lesefehler/frontend/bilder/<name>.png`. Anmeldung nur über `scripts/ui/sitzung.mjs`.

Staff 1180×820 (`ipad-quer`); „393“ = zusätzlich iPhone 393×852. Erzwungen = Tabelle, die ausfiel.

| Seite | Zustand | erzwungen | Bild |
|---|---|---|---|
| Hub `/hub` | Karte „Vereine“, keine Umleitung, kein „alle Vereine“ | `staff_clubs` | `hub-vereine`, `hub-vereine-390` (393) |
| Start `/` | geht auf `/hub`, dort die Karte | `staff_clubs` | `start-vereine` |
| Vereinswahl | Karte „Vereine“; mit `?fehler=lesen|fremd` der Satz als Fehlermeldung über der Liste (Weiterleitung bei einem Verein dafür kurz abgeschaltet, zurückgenommen) | `staff_clubs`; ohne | `verein-waehlen-vereine`, `wahl-fehler-lesen`, `wahl-fehler-fremd-393` (393) |
| Kadersetting | „Vereine“; „Athleten“ | `staff_clubs`; `profiles` | `kadersetting-vereine`, `kadersetting-vereine-393` (393), `kadersetting-athleten` |
| Physios | „Vereine“; „Physios“ (Liste); „Physios“ (Zuordnung) | `staff_clubs`; `profiles` physio; `staff_teams` | `physios-vereine`, `physios-physios`, `physios-zuordnung` |
| Mannschaft | „Mannschaft“ statt 404 (auch 393); eine Karte „Verfahren und ACWR-Modell“ (auch 393); Kopf „Spieltag nicht geladen“; „Kader“ | `staff_teams`; `monitoring_config`; `match_days`; `profiles` player | `team-link`, `team-link-393`, `team-verfahren-modell`, `team-verfahren-modell-393`, `team-spiel`, `team-kader` |
| Kaderstatus | „Kader“ (auch 393); „Pläne“ mit „? Plan“ (auch 393); „Heute erfasst“; „ACWR-Modell“; „Mannschaft“ | `profiles` player; `training_plans`; `training_sessions` (Tag); `monitoring_config`; `staff_teams` | `kader-kader`, `kader-kader-393`, `kader-plaene`, `kader-plaene-393`, `kader-erfasst`, `kader-modell`, `kader-link` |
| Spieltag, Conditioning | „Mannschaft“ statt 404 | `staff_teams` | `matchday-link`, `conditioning-link` |
| Start Trainer | Karte „Verfahren und ACWR-Modell“ | `monitoring_config` | `trainer-verfahren` (393), `trainer-verfahren-ipad` |
| Start Physio | „Wellness und HRV“ nicht geladen, Karte „ACWR-Modell“ | `monitoring_config` | `physio-verfahren` |
| Monitoring-Übersicht | Karte „Verfahren und ACWR-Modell“ | `monitoring_config` | `uebersicht-verfahren` |
| ACWR | „Kader“ (auch 393) | `profiles` player | `acwr-kader`, `acwr-kader-393` |
| Einzelplan | „Verfahren nicht geladen“, ACWR „Modell nicht geladen“ | `monitoring_config` | `plan-verfahren` |
| Gruppen | drei Sätze mit „Neu laden“: Mannschaften, Kader, Gruppen | `staff_teams`; `profiles` player; `training_groups` | `gruppen-mannschaften`, `gruppen-kader`, `gruppen-gruppen` |
| Vorlage | Karte „Athleten“ mit Satz: Mannschaften, Vereine (auch 393), Kader, `teams` | `staff_teams`; `staff_clubs`; `profiles` player; `teams` | `vorlage-mannschaften`, `vorlage-vereine`, `vorlage-vereine-393`, `vorlage-athleten`, `vorlage-teams` |
| Planliste | „Mannschaften“; „Vereine“ (auch 393); „Pläne“; „Mannschaften“ (`teams`); „Athleten“ | `staff_teams`; `staff_clubs`; `training_plans`; `teams`; `profiles` player | `planliste-mannschaften`, `planliste-vereine`, `planliste-vereine-393`, `planliste-plaene`, `planliste-teams`, `planliste-athleten` |
| Live | „Vereine“ | `staff_clubs` | `live-vereine` |
| Analyse-Vergleich | „Vereine“ | `staff_clubs` | `compare-vereine` |
| Briefing (Modal) | Kachel „Verfahren · nicht geladen“, ACWR „Modell nicht geladen“, „–“ | `monitoring_config` | `briefing-verfahren`, `briefing-verfahren-393` (393) |

Gesehen: die Bilder von Hub (beide Breiten), Mannschaft (Verfahren/Modell, 393), Kader (Pläne), Physio, Briefing, Vorlage (Mannschaften), Vereinswahl (393), Planliste (Mannschaften), Einzelplan. Die übrigen Zeilen: Seitentext der erzwungenen Seite gelesen (Satz steht, 200, kein 404), Bild nicht einzeln angesehen.

**Nicht gesehen**
- **Blockseite**: Es gibt lokal keinen Block, ich ändere keine Daten. Der Fehlerzustand ist derselbe Baustein wie auf der Mannschaftsseite, aber nicht auf dieser Seite angesehen. Das device sollte sie mit einem Block ansehen.
- **Vorlage** nur mit vorgetäuschter Zeile (`Demo-Vorlage`, Tag-Template, Teilen-Hinweis „Geteiltes Template“); der Editor mit echten Übungen nicht.
- „ohne Plan“ im Hub für eine Mannschaft mit nur archivierten Plänen: nicht angesehen (die lokalen Daten haben keinen solchen Spieler, kein Daten ändern); das ist Sache der Gerätedurchgangs mit Startdaten.
- Normalzustand: je Seite einmal geladen (Hub, Mannschaft, Kader, Übersicht, ACWR, Einzelplan, Gruppen, Planliste, Live, Trainer, Physio, Briefing), Status 200, Text wie vorher. Kein Vorher/Nachher-Pixelvergleich.
- Auf 393 px hat die Mannschaftsseite waagerechten Überlauf (`scrollWidth > clientWidth`). Er besteht **auch ohne Fehler** (`team-normal-393`), also nicht von diesem Durchgang. Kein Befund-Bead angelegt, Vorschlag unten.

**Checks**, einzeln, nach dem Stoppen des Dev-Servers:
- `node scripts/check.mjs lesefehler` → `GRUEN – tsc und 2 Testskripte`
- `node scripts/check.mjs design` → erst `ROT` (`text-[…] Vorkommen: 491, Basis 490`, Zeile aus `PlayerMonitoringInsight`, vom Backend-Commit), nach der Änderung `GRUEN – tsc und 2 Testskripte`
- `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte`
- `npx tsc --noEmit` → ohne Ausgabe
- `scripts/stack-env.sh npx next build` → Exit ohne Fehler, 72 Seiten; `/hub` 110 kB, `/hub/mannschaft/[teamId]` 110 kB, `/hub/mannschaft/[teamId]/kader` 115 kB, `/trainer` 110 kB, `/physio` 110 kB, `/admin/blocks/[blockId]` 131 kB, `/admin/planung` 126 kB, `/admin/templates/[templateId]` 132 kB (First Load JS). Keine Vorher-Zahlen gemessen; geändert wurden Seiten, keine neuen Importe mit Gewicht.
- Kein voller `check.mjs`-Lauf.

Neue Abfragen oder Runden: keine. Es kommen nur `error`-Felder aus bestehenden Abfragen dazu.

### Questions raised
- Lib-Satz für Physios fehlt (`PHYSIOS_NICHT_LESBAR`): vorerst als Konstante in `hub/physios/page.tsx`, Vorschlag an backend: nach `lib/` ziehen. Nicht gefragt, weil der Wortlaut folgenlos und leicht zu verschieben ist.
- Datenschutz: keine neue Lesung von Gesundheitsdaten; die Seiten werten nur `error`; Protokollzeilen nennen Tabelle und festes Wort. Kein Bedenken.

### Befunde außerhalb meines Bereichs (nicht gebaut; Vorschlag für Beads)
1. **class a, Size S**, `Files: src/app/admin/monitoring/actions.ts, src/components/monitoring/MonitoringNav.tsx`: `getEnabledMethods` verwirft den Fehler von `monitoring_config` und gibt „alle false“. Gesehen bei erzwungenem Fehler auf `/admin/monitoring/uebersicht`: die Leiste sagt „Für diese Mannschaft ist kein Opt-in-Verfahren aktiv. In der Einrichtung aktivieren“, obwohl die Schalter nur nicht lesbar waren (Reiter Wellness/HRV/CMJ/Submax fehlen für Nicht-AT, beim AT stehen sie mit „aus“). Das erreicht jeden Betreuer, sobald die Lesung scheitert; derselbe Aufruf steht in `hub/mannschaft/[teamId]/page.tsx:88` und `components/start/ErfassenKopf.tsx`. Gehört zu Backend-Befund 1 (17 weitere Leser von `monitoring_config`). Die Lage ist ein „nicht lesbar“-Zustand (z. B. `null`) im Rückgabetyp, die Leiste hat schon `loadFailed`.
2. **class h, Size S**, `Files: src/app/hub/kadersetting/page.tsx`: die Athleten-Abfrage ist ein rohes `.in("team_id", …)` ohne `selectIn`/Blättern (1 000-Zeilen-Grenze). Mit einem Verein bei 82 Athleten unkritisch, nicht angefasst.
3. **class h, Size S**, `Files: src/app/admin/templates/[templateId]/page.tsx`: `profiles` (alle aktiven Spieler) und `training_plans` (`select("player_id")`, Ergebnis wird mit `void planRows` verworfen) werden ohne Riegel gelesen; die zweite Abfrage ist tot.
4. **class h, Size S**, `Files: src/app/hub/mannschaft/[teamId]/page.tsx`: waagerechter Überlauf bei 393 px auch im Normalzustand (`scrollWidth > clientWidth`), nicht untersucht, welches Element.

### Blockers
none

### Blocked tool calls
- `rm` auf `src/app/hub/verein-waehlen/page.tsx.bak` → Hook verweigerte („Nicht loeschen, auch nicht auf anderem Weg. Lass page.tsx.bak liegen …“) → nicht wiederholt, nicht umgangen; Datei bleibt (siehe Leftovers).
- Mehrere `Write`/`Read`-Aufrufe wurden nach Änderung der Datei durch Linter/Hook mit „File has been modified since read“ abgelehnt (`src/lib/supabase/server.ts`) → Datei neu gelesen, dann geschrieben; Endzustand per `git diff --exit-code` bestätigt.
- Ein `cd` in den Scratch-Ordner (Hilfsskript) hat das Arbeitsverzeichnis verschoben → ab dann mit absolutem Pfad zurück in den Worktree; kein Hook-Block.

### Leftovers
- **`src/app/hub/verein-waehlen/page.tsx.bak`** (ich habe sie mit `sed -i.bak` angelegt, um die Umleitung kurz abzuschalten; die Umleitung ist per Edit zurück, `git diff` der Seite zeigt nur die Absage-Änderung). Die Datei ist **nicht** zu committen, der Lead nimmt sie nicht mit.
- `.next/` vom `next build` (vom Projekt erzeugt, nicht von mir entfernt).
- Im Scratch: `frontend/shot.mjs`, `jobs1–5.json`, `fault.txt` (zuletzt leer), `bilder/`.
- Worktree sonst: nur die 15 Dateien oben; keine Fremddateien, `server.ts` unverändert gegenüber Git.

## Backend report — ath-b1qr, Durchgang 2 (Review-Runde 1, Befund 1; dazu der Nachtrag des Leads „Heute niemand“)

Worktree `ath-pz7-12-gruppen`, Branch `task/ath-b1qr-backend`, Basis c04f829. Nicht committet. Geändert sind 7 Dateien (`git diff --stat`: 500 Zeilen hinzu, 63 weg). Keine Datei unter `src/app/**` oder `src/components/**`.

### Did

**1. `src/lib/monitoringTeam.ts`: CMJ und Submax sind je Verfahren ein eigener Zustand**
- Neuer Lader `ladeTests(tabelle, abfrage)`. Fehlerantwort, Wurf und „keine Liste“ geben `null`, nie `[]`. Protokoll: `Tests nicht lesbar: <tabelle> Fehler`.
- Neues Feld `testsNichtLesbar: { cmj: boolean; submax: boolean }`. Es ist nur `true`, wenn das Verfahren an ist und die Abfrage scheiterte. Das jeweils andere Verfahren wird weiter gelesen.
- Neu exportiert:
  - `type TestVerfahren`, `type TestsNichtLesbar`;
  - `MARKER_NICHT_LESBAR = "nicht_lesbar"`;
  - der Satz `TEST_NICHT_LESBAR.{cmj,submax}`: „Die CMJ-Tests konnten gerade nicht geladen werden.“ bzw. „Die Submax-Tests …“.
- Ist ein Verfahren nicht lesbar:
  - Jeder Spieler bekommt den Marker `{ key: "nicht_lesbar", label: "nicht geladen", color: "#6b7280", datum: null }`. Nie `null` (das hieße „kein Wert“), nie eine Zone.
  - `counts.cmj` bzw. `counts.submax` ist `null`, nie 0. Der Typ ist jetzt `MethodCounts | null`; keine Seite liest diese Felder.
  - `trends.cmj` bzw. `trends.submax` bleibt `[]`, damit `uebersicht` weiter baut. Ob der Trend fehlt, sagt `testsNichtLesbar`.
- `lib/heute.zustandMarker("nicht_lesbar")` gibt `"leer"`, nie `"ok"`. Die Sortierung der Übersicht (`markerSev`) zählt den Marker deshalb als 0.

**2. Dieselbe Form in den übrigen Abfragen**
- `monitoringTeam`: Wellness und HRV (`selectInBetween`) sowie die Lasten (`getLoadMaps`) **werfen** bei einem Fehler, die Seite zeigt dann die Fehlerseite. Das ist laut, nicht still, also nicht dieselbe Form; nicht geändert.
- `lib/cockpit.ts`: `teams`, `profiles`, `match_days`, `daily_loads` und `training_exercises` prüfen den Fehler schon; `training_plans` und `training_days` laufen über `selectIn` und werfen. Die Form steckte nur in der Weitergabe der Marker. Geändert:
  - Ein Zeichen mit `MARKER_NICHT_LESBAR` wird **vor** der Altersregel abgefangen und ergibt `{ zustand: "leer", label: "nicht geladen" }`. Ohne diese Weiche hätte es „letzter Test ohne Datum, älter als 14 Tage“ geheißen; die Gegenprobe zeigt das.
  - Neues Feld `testsNichtLesbar` (durchgereicht).
- `lib/blocks/blockMonitoring.ts`: **Hier steckte dieselbe Form zweimal**, jetzt behoben:
  - `match_days` verwarf den Fehler. `lastMatch: null` las die Matrix als „Kein Spieltag erfasst“.
  - Die Minuten-Abfrage (`daily_loads`) verwarf den Fehler. `minutes: null` hieß für alle „Keine Spielbelastung erfasst“.
  - Beide laufen jetzt über `lies()` → `Lesung<T>` (aus `lib/heute`). Fehlerantwort und Wurf gelten gleich; Protokoll: `Blockzustand nicht lesbar: <tabelle> Fehler`.
  - Neue Felder: `testsNichtLesbar`, `spieltagNichtLesbar`, `minutenNichtLesbar`. Ist der Spieltag nicht lesbar, wird nach Minuten nicht gefragt, und `minutenNichtLesbar` ist ebenfalls `true`.
  - Neue Sätze: `SPIELTAG_NICHT_LESBAR` („Der letzte Spieltag konnte gerade nicht geladen werden.“), `MINUTEN_NICHT_LESBAR` („Die Spielminuten konnten gerade nicht geladen werden.“).
  - Die drei Felder sind **optional**. Der Grund: Der Platzhalter `NO_MONITORING: BlockMonitoring` in `BlockMatrix.tsx:311` würde mit Pflichtfeldern nicht mehr bauen. `loadBlockMonitoring` setzt sie immer, auch im Leerfall `EMPTY`.

**3. Für frontend, je Seite: was zeigen.** `tsc` verlangte keine Änderung an einer Seite. Das Bild stimmt ohne Seitenänderung schon zum Teil, weil die Chips `marker.label` als Text bzw. `title` zeigen.

| Seite / Komponente | Feld | Was zeigen |
|---|---|---|
| `admin/monitoring/uebersicht/page.tsx` | `snap.testsNichtLesbar.cmj/.submax` | Karte mit `TEST_NICHT_LESBAR[art]`. Der Trend des Verfahrens (`snap.trends.cmj` ist dann `[]`) nicht als leeres Diagramm zeigen, sondern dieselbe Karte. Der Chip zeigt heute schon `title="nicht geladen"`, der Punkt ist grau. |
| `admin/plans/[planId]/page.tsx` + `PlayerMonitoringInsight.tsx` | Marker-Schlüssel `nicht_lesbar`; der Lader dort ist `loadTeamMonitoring` mit `testsNichtLesbar` | Der Chip zeigt schon „CMJ nicht geladen“. Wer einen Satz will: `TEST_NICHT_LESBAR`. |
| `hub/mannschaft/[teamId]/page.tsx`, `trainer/page.tsx`, `physio/page.tsx` (TeamCockpit) | `data.testsNichtLesbar`; Zeichen mit `label: "nicht geladen"`, `zustand: "leer"` | Zeichen „nicht geladen“ statt „Kein Wert“ (kommt so aus `lib/`). Eine Karte mit `TEST_NICHT_LESBAR[art]`. Ob das Zeichen anders aussehen soll als „leer“, entscheidet frontend; ein neuer `Zustand` würde `SEV: Record<Zustand, …>` in `uebersicht` brechen und ist deshalb nicht gebaut. |
| `components/blocks/BlockMatrix.tsx` | `monitoring.testsNichtLesbar`, `.spieltagNichtLesbar`, `.minutenNichtLesbar` | Zeile in Bernstein wie bei `VERFAHREN_NICHT_LESBAR`, mit `TEST_NICHT_LESBAR[art]`, `SPIELTAG_NICHT_LESBAR`, `MINUTEN_NICHT_LESBAR`. Der Kopf „MD ′“ / „Kein Spieltag erfasst“ und die Zelle „Keine Spielbelastung erfasst“ dürfen dann nicht stehen. `NO_MONITORING` mit den drei Feldern ergänzen; danach können sie Pflichtfelder werden (Hinweis an den Lead). |

**4. `src/lib/gruppen/schreibenServer.ts:31-36`**: Der Kommentar ist berichtigt (mein Befund 8). Die eigene Abfrage stammt aus der Zeit, als `staffTeamIds` den Fehler verwarf. Seit ath-b1qr gibt `staffTeamIds` bei Fehlerantwort und Wurf `null` und könnte sie ersetzen; beide antworten gleich. Am Code ist nichts geändert.

**5. Tests**
- `scripts/test-lesefehler-b1qr.mjs`: 224 → **280 Prüfungen, davon 53 Gegenproben** (vorher 34). Die Attrappe kann jetzt auch `wurfWenn(tabelle, spalten)`.
  - L5/L5b lesbar: p1 mit echter Zone in beiden Verfahren, p2 „none“, gezählt, Trend.
  - **L6/L7 je Verfahren × Fehlerantwort/Wurf**: Feld, Marker beider Spieler `nicht_lesbar` mit „nicht geladen“, Zählung `null`, das andere Verfahren gelesen (`withData` 1), kein Wurf, Protokoll fest und sauber, Trend `[]`.
  - **L8 Gegenstück**: Tabelle leer, aber lesbar → kein Lesefehler, „none“, Zählung 0.
  - L9: die Sätze.
  - **Teil B (neu)**, `blockMonitoring`:
    - B1 lesbar; B4 kein Spieltag, aber lesbar;
    - **B2** `match_days` × Fehlerantwort/Wurf;
    - **B3** Minuten × Fehlerantwort/Wurf (nur diese Abfrage, über Spalten erkannt);
    - **B5** CMJ/Submax × Fehlerantwort/Wurf durchgereicht;
    - B6 die Sätze.
  - **C7** Cockpit je Verfahren × Fehlerantwort/Wurf: jedes Zeichen `leer:nicht geladen`, Feld gesetzt. **C8** lesbar: Zone statt „nicht geladen“.
  - 13 neue Gegenproben, jede rot an der benannten Prüfung (gelesen mit `ZEIGE=1`):

    | Gegenprobe | rot an |
    |---|---|
    | CMJ-Fehler als „keine Tests“ (alte Form) | L6 cmj fehler, L6 cmj wurf |
    | Submax-Fehler als „keine Tests“ (alte Form) | L6 submax fehler, L6 submax wurf |
    | Fehlerantwort der Tests als `[]` | L6/L7 cmj und submax fehler |
    | Wurf der Tests geht durch | L6/L7 cmj und submax wurf |
    | Feld sagt nie „nicht lesbar“ | L6 cmj fehler, L6 cmj wurf |
    | Zählung 0 statt null | L6 submax fehler, L6 submax wurf |
    | Block: Spieltag-Fehler als „kein Spieltag“ | B2/B2b fehler |
    | Block: Wurf geht durch | B2, B3 wurf |
    | Block: Spieltag-Feld nie gesetzt | B2 fehler und wurf |
    | Block: Minuten-Fehler als „keine Spielbelastung“ | B3 fehler und wurf |
    | Block: Tests-Feld nicht durchgereicht | B5 alle vier |
    | Cockpit: „nicht lesbar“ läuft in die Altersregel | C7 alle vier |
    | Cockpit: Tests-Feld nicht durchgereicht | C7 alle vier |
- `scripts/test-lesefehler-teams-acwr.mjs`: Die Attrappe von `loadTeamMonitoring` hat jetzt die neue Form (`testsNichtLesbar`, `MARKER_NICHT_LESBAR`). Ohne sie war C1 rot: `heuteVollstaendig` las `Object.values(undefined)`. Der Code war richtig, die Attrappe veraltet. Danach `OK – 80 Pruefungen gruen (davon 13 Gegenproben)`, wie vorher.

### Nachtrag (Lead): „Heute niemand“, obwohl nichts bewertet ist
- **Regel in `lib/heute.ts`**: `heuteVollstaendig({ schalterLesbar, acwrModellLesbar, testsNichtLesbar })` ist nur `true`, wenn jede Quelle der Einordnung lesbar war. Quellen sind die Schalter, das ACWR-Modell, CMJ und Submax. Wellness, HRV und die Lasten werfen bei einem Fehler und brauchen keinen Eintrag; Spiel und Pläne gehen nicht in die Aufmerksamkeitsliste ein.
- **Feld**: `TeamCockpitData.vollstaendig: boolean` (`lib/cockpit.ts`, ruft `heuteVollstaendig`).
- **Satz**: `heuteNiemandSatz(vollstaendig)` bzw. `HEUTE_NIEMAND.{vollstaendig,unvollstaendig}`. Vollständig: „Heute niemand.“ Sonst: „Soweit geladen: niemand.“
- **Für frontend**: `components/hub/TeamCockpit.tsx:109` statt des festen Texts `heuteNiemandSatz(data.vollstaendig)`. Das gilt für Mannschaftsseite, Trainer-Start und Physio-Start.
- **Tests**:
  - S2 rein, je Quelle einzeln: alles lesbar true; Schalter, Modell, CMJ und Submax je allein false. S3: beide Sätze.
  - C9 über das Cockpit: lesbar true; `monitoring_config` Fehlerantwort und Wurf false; nur Modell nicht lesbar (Zeile ohne Spalte `acwr_model`) false, mit Vorbedingung C9b (Schalter gelesen, Modell nicht); CMJ und Submax je Fehlerantwort und Wurf false.
  - 6 Gegenproben: S2 „Schalter / Modell / Tests zählen nicht“ (3), S3 „immer Heute niemand.“, C9 „ohne Modell“, C9 „ohne Tests“. Alle rot an der benannten Prüfung.
- **Lücke, benannt**: Eine Gegenprobe „Cockpit gibt `schalterLesbar: true`“ blieb grün. Über den Lader sind die Schalter nie allein nicht lesbar, weil `werteMonitoringConfigAus` bei jedem Fehler auch das Modell auf `null` setzt; das Modell verdeckt die Klausel. Ich habe die Gegenprobe gestrichen und im Test begründet. Die Klausel prüft nur S2 (rein). Erreichbar ist der Unterschied heute nicht.

### Why
- „Kein Test“ und „nicht geladen“ müssen unterscheidbar sein (Satz 2, Familie „Leerwert als Messwert“). Ein eigener Marker-Schlüssel trägt das Wort bis in jede Seite, die `marker.label` zeigt, ohne Seitenänderung. Das Feld gibt den Seiten die eine Frage, an der sie den Satz aufhängen.
- Fehlerantwort und Wurf gelten gleich. Vorher riss ein Wurf über `Promise.all` die ganze Übersicht mit; jetzt ist nur das eine Verfahren betroffen.
- In `blockMonitoring` war es dieselbe Familie. Der Brief verlangt, sie in den Aufrufern mitzunehmen.
- Optionale Felder in `BlockMonitoring` und `[]` als Trend sind die Formen, die Brief Punkt 3 verlangt (Seiten bauen weiter). Beide sind dokumentiert; frontend kann sie danach verschärfen.

### Evidence
Einer nach dem anderen, nach der letzten Änderung:
- `node scripts/check.mjs lesefehler` → `GRUEN – tsc und 2 Testskripte (8.7 s)`. Der Lauf davor war ROT an `test-lesefehler-teams-acwr` C1; Ursache und Behebung oben.
- `node scripts/check.mjs block` → `GRUEN – tsc und 2 Testskripte (4.7 s)`
- `node scripts/check.mjs gruppen` → `GRUEN – tsc und 2 Testskripte (47.5 s)`
- `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte (11.1 s)`. `test-ladezeit` ist auch bei *weniger* Abfragen rot (`– besser. Budget nachziehen`). Grün heißt also: Die Zählung der Seiten hat sich durch das Einwickeln der Abfragen nicht verändert. `budget.json` ist unverändert.
- `npx tsc --noEmit` → ohne Ausgabe.
- Zusätzlich, weil `lib/heute` bzw. die Module betroffen sind: `node scripts/check.mjs heute` → `GRUEN … 2 Testskripte`, `node scripts/check.mjs statistik` → `GRUEN … 1 Testskripte`.
- `node scripts/test-lesefehler-b1qr.mjs` → `OK – 280 Pruefungen gruen (davon 53 Gegenproben)`; mit `ZEIGE=1` jede Gegenprobe rot an der benannten Prüfung.
- Aufrufer per `grep` gesucht:
  - `loadTeamMonitoring`: cockpit, blockMonitoring, uebersicht, plans/[planId].
  - `counts.cmj/.submax`: nur `monitoringTeam` selbst.
  - `trends.cmj/.submax`: nur `uebersicht`.
  - `BlockMonitoring` und `TeamCockpitData` als Typ: `BlockMatrix` (`NO_MONITORING`), sonst keiner.
  - Testskripte, die die Module laden oder nachbauen: `test-heute`, `test-statistik`, `test-gruppen-schreiben`, `test-lesefehler-teams-acwr`, `test-lesefehler-b1qr`. Alle sind gelaufen, alle grün.
- Kein voller Lauf, keine App, keine Datenbank.

### Befunde (nicht gebaut; Vorschlag für Beads)
1. **class h, Size S**, `Files: src/lib/monitoringTeam.ts`, Gruppe `ladezeit-riegel`: Die Abfragen `cmj_tests` (120 Tage) und `submax_hr_tests` (180 Tage) sind nicht geblättert. Über 1 000 Zeilen schneidet PostgREST still ab: bei 60 Spielern und wöchentlichem CMJ-Test etwa 17 × 60 = 1 020 (geschätzt, ungeprüft). Heute ohne Riegel, unverändert aus der Zeit vor ath-b1qr. Vorschlag: `selectInBetween` wie bei Wellness/HRV, mit Fehler → `null` wie jetzt.
2. **class h**, `Files: src/lib/blocks/blockMonitoring.ts, src/components/blocks/BlockMatrix.tsx`: Die drei neuen Felder sind optional, nur wegen des Platzhalters in der Matrix. Wenn frontend `NO_MONITORING` ergänzt hat, sollen sie Pflichtfelder werden (Size S).

### Zeilen für `ARCHITEKTUR.md` (docs-Durchgang)
- An die Zeile zu `lib/monitoringTeam` bzw. zur `monitoring_config`-Zeile aus Durchgang 1 anhängen: „CMJ- und Submax-Tests nicht lesbar (Fehlerantwort oder Wurf): je Verfahren `testsNichtLesbar.<art>` `true`, Marker `MARKER_NICHT_LESBAR` („nicht geladen“), `counts.<art>` `null`, Trend `[]`; Satz `TEST_NICHT_LESBAR`. Durchgereicht von `lib/cockpit` (Zeichen ‚nicht geladen‘, Zustand ‚leer‘) und `lib/blocks/blockMonitoring`. Prüfung: `test-lesefehler-b1qr` L5–L9, C7/C8, B5.“
- Neu bei `lib/blocks/blockMonitoring`: „Spieltag/Minuten nicht lesbar → `spieltagNichtLesbar`/`minutenNichtLesbar`, nie ‚kein Spieltag‘ / ‚keine Spielbelastung‘; Sätze `SPIELTAG_NICHT_LESBAR`, `MINUTEN_NICHT_LESBAR`. Prüfung: `test-lesefehler-b1qr` B.“
- Neu bei `lib/heute`: „Ist ‚Heute‘ vollständig bewertet? `heuteVollstaendig` (Schalter, ACWR-Modell, CMJ, Submax); leere Aufmerksamkeitsliste: `heuteNiemandSatz` → ‚Heute niemand.‘ oder ‚Soweit geladen: niemand.‘; Feld `TeamCockpitData.vollstaendig`. Prüfung: `test-lesefehler-b1qr` S2/S3, C9.“

### Questions raised
- Datenschutz: CMJ und Submax sind Gesundheits- bzw. Leistungsdaten. Gelesen wird nichts Neues. Die Protokollzeilen tragen nur Tabelle und festes Wort; `sauber()` prüft in jedem Fehlerfall, dass weder Meldung noch Kennung darin stehen. Kein Bedenken offen.
- An frontend (über den Lead): Soll ein „nicht geladen“-Zeichen auf „Heute“ anders aussehen als „leer“? Ich habe keinen neuen `Zustand` gebaut, weil er `uebersicht` (`SEV: Record<Zustand, …>`) bräche.

### Blockers
none

### Blocked tool calls
none

### Leftovers
- Die Testskripte legen wie bisher Temp-Ordner `lesefehler-b1qr-*` unter dem System-`tmpdir` an.
- Im Worktree nur die 7 geänderten Dateien, nichts Neues, nichts Ungetracktes.
