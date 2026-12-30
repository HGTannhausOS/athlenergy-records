# Implementation Plan — ath-pz7.5

Stand: 30.12.2026, nach Planprüfung critical 1 (concerns, 10 Befunde, eingearbeitet), freigegeben (Gate A).

## Task
`/admin/planung` wird der Planungs-Hub: laufender Block mit Wochenleiste, die gewählte Woche groß, darunter die Wege zu Einzelplänen, Vorlagen, Übungen und Gruppen.

## Context
- HG 25.12.2026: Design abgenommen. HG 30.12.2026: Es zählt nur, was im Block der Mannschaft geplant ist. Regeln: `bd show ath-pz7.5`.
- Entwurf: `.lokal/aus-team-init/planungs-hub/seite` im Haupt-Checkout (`hub.js` Variante k2, `sym.js` Satz „bilder“, `hub.css`). Nicht in git.
- Zeichen, Bilder, Paar und Batterie gibt es schon (ath-pz7.7, ath-pz7.6): `lib/plans/zeichen.ts`, `components/zeichen/ZeichenBild.tsx`.
- Der Block selbst enthält keine Übungen; der Inhalt steht in den Plänen der Spieler (`training_plans.block_id`). `block_week_cells` liefert je Spieler, Tag und Einheit eine Zeile, auch für leere Tage.
- Zeilengrenze 1 000: 28 Spieler × 5 Tage × 8 Wochen wären 1 120 Zeilen, ein Aufruf für den ganzen Block würde still abgeschnitten.
- „Heute“, Woche und „läuft der Block“: `lib/blocks/calendar.ts` (`isInBlock`, `blockWeekOf`, `weekDates`). `loadBlock` klemmt künftige und beendete Blöcke auf eine Randwoche, daraus darf kein „jetzt“ werden.
- Mannschaftstraining ist ein Wochenmuster ohne Datum (`training_groups.weekday`); vergangene Wochen zeigen also das heutige Muster.
- Vorbild für „freier Tag“: `startWoche` (`lib/training/startseite.ts`): Ist eine Quelle nicht lesbar, heißt der Tag nie Ruhetag.
- `/admin/planung` hat heute drei Reiter über `?t=`; mindestens acht Stellen verlinken darauf.
- Ein Blockmitglied kann an einem anderen offenen Plan arbeiten; `loadBlock` erkennt das über `pickActivePlan`. Neue Mitglieder bekommen leere Tage über den ganzen Block, auch rückwirkend.
- Archivieren beendet einen Block nicht: Die Pläne laufen weiter.
- `block_week_cells` liefert weder Plan noch Archivstand; beides muss der Lader selbst lesen.
- Ledger: N 175/60 · G 128/15, von HG auf den 31.12. verschoben (ath-9b1). GitHub-Tests ruhen bis Januar 2027.

## Overall goal
Der Athletiktrainer sieht beim Öffnen, wo der Block steht, was die Mannschaft diese Woche macht und bei wem etwas fehlt, und ist mit einem Tipp dort, wo er es ändert.

## Agent tasks
### Storage
not needed for this task. Die Zellen kommen je Woche aus der vorhandenen `block_week_cells`.
### Backend
- Neues `lib/`-Modul: aus den Zellen die Einheiten der **Mannschaft** je Datum und Platz (`unit_no`).
  - „Hat die Einheit“ heißt `exercise_count > 0`, wie in der Matrix. Aufwärmen allein zählt nicht.
  - Bezugsgruppe: aktive Spieler, nicht `istVerletzt` (`lib/acwr`), deren aktiver Plan der Blockplan ist (`pickActivePlan`). Sind alle Blockpläne eines Spielers archiviert, fällt er heraus; bei gemischtem Stand ist er „unbekannt“, mit Satz.
  - Hat mindestens die Hälfte die Einheit, ist sie Einheit der Mannschaft und die übrigen sind gelb „n ohne Einheit“. Sonst steht sie grau mit „nur bei k“, zählt nicht als Einheit der Woche und löst kein Gelb aus.
  - „n ohne Einheit“ nur in der laufenden und in künftigen Wochen: Status und Kader sind Werte von heute.
  - Zeichen: das häufigste; `null` (nicht geladen) ist nie Kandidat. Der Name kommt von denselben Spielern. Mehr als eine Variante wird mit „+1 Variante“ genannt. Gleichstand entscheidet eine feste Reihenfolge.
- Tagesart: Spieltag, Einheit, Mannschaftstraining, frei, noch offen, unbekannt. Reihenfolge und Sätze von `startWoche` wiederverwenden.
  - „Frei“ (Batterie) nur, wenn alle Quellen gelesen sind und **kein** laufender Block der Mannschaft, auch kein archivierter, dort eine Einheit hat, auch nicht bei Einzelnen.
  - Ein leerer üblicher Trainingstag (`training_blocks.weekdays`) ist „noch offen“, keine Batterie. In leeren und in vergangenen Wochen keine Batterie; in vergangenen auch kein „Mannschaftstraining“, weil das Muster nur das heutige ist.
  - Eine Einheit am Spieltag zählt in der Woche und steht am Spieltag als kleines zweites Zeichen. Wochenleiste und Woche rechnen mit derselben Funktion.
- Blockwahl: der laufende, bei mehreren der zuletzt begonnene mit Satz „Block X läuft daneben“; sonst der nächste künftige, sonst der letzte beendete. Archivierte werden nie von selbst gewählt.
- Mannschaft über `lib/data/teams.teamContext`; nicht lesbar heißt nicht „kein Block“.
- Lader: Blöcke, Kader, Blockpläne, Spieltage, Gruppentage, Katalog, Kacheln; dann die Zellen der gewählten Woche und der sichtbaren Wochenleiste, höchstens zwölf Wochen auf einmal. 1 000 Zeilen in einem Aufruf sind ein Lesefehler mit Satz, nie ein Ergebnis. `injury_status` geht nicht an den Browser, nur Zahlen.
- Kachelzahlen über `lib/blocks/zaehlung`; Einzelpläne als bloße Anzahl nach `zaehltAlsPlan`.
- `lib/rail.ts`: „Übungen“ aus der Leiste, aber ausdrücklich in `paletteZiele`; `/admin/exercises` markiert „Planung“. `test-rail` prüft beides.
- Testskript und Zeilen in `ARCHITEKTUR.md`.
### Frontend
- Skills `design-system`, `bewegung`, `ladezeit`. Kein neuer Entwurf.
- `page.tsx` ruft den Lader selbst, damit der Ladezeit-Zähler ihn sieht; eigenes `loading.tsx` in der Form der Seite.
- Bisheriges bleibt erreichbar: Blockliste mit Archiv und „Block anlegen“ über ein Menü am Blocknamen; Vorlagen und Einzelpläne über ihre Kacheln auf die heutigen Reiter. `?t=bloecke` und kein `t` zeigen den Hub, die beiden anderen Reiter bleiben. Alle zwölf Links mit `?t=` funktionieren weiter. Das Menü zeigt je Block Athleten und geplante Einheiten wie heute.
- Übungen verlässt die linke Leiste, bleibt in der Suche (⌘K) und bekommt die Kachel. Gruppen und Conditioning bleiben als Reiter.
- Ab der siebten Woche wird die Wochenleiste seitlich geschoben und öffnet bei der laufenden Woche. Drei und mehr Einheiten: zwei Zeichen und „+1“.
- Ohne Block: ein Satz und „Block anlegen“.
- „Ruhetag“ in `PlanEditor.tsx` nicht anfassen, ath-pz7.10 ersetzt die Seite.
- Handy und iPad hochkant sind nicht gestaltet: bedienbar ohne Überlauf.
### Critical
Review depth: standard — nur Lesen, aber neue Zählregel.
Look at:
- Bezugsgruppe — Einzelspieler-Vorlage, Kleingruppe, spät Hinzugekommene und Spieler mit anderem Plan lösen kein falsches Gelb aus.
- Einheiten je Mannschaft — keine Summe über Spieler; leere Tage, Aufwärmtage und archivierte Pläne zählen nicht.
- Zeilengrenze — kein Aufruf kann 1 000 Zeilen erreichen, ohne es zu merken.
- Tagesart — kein Lesefehler führt zu Batterie oder „leer“.
- Blockwahl — künftiger und beendeter Block zeigen nie „jetzt“.
- Links auf `/admin/planung?t=` und Zugriff je Rolle — mechanisch gesucht, unverändert.
### Device check
Lanes: web, Port vergibt der Lead.
Start data: laufender Block mit einem Tag mit zwei Einheiten, einem Spieltag, einem Tag Mannschaftstraining, einer leeren Woche sowie je einem gesunden und einem verletzten Spieler ohne die Montagseinheit und einer Einheit nur für zwei Spieler; zweite Mannschaft mit künftigem, dritte ohne Block.
Steps (iPad quer, danach Desktop):
  1. Planung öffnen → Blockname, „Woche n von m“, laufende Woche markiert und groß.
  2. Montag → gelb „1 ohne Einheit“; der verletzte Spieler zählt nicht mit.
  3. Tag mit zwei Einheiten → zwei Zeichen mit Schrägstrich.
  4. Freier Tag → Batterie; Tag mit Gruppen → „Mannschaftstraining“; Spieltag → Spielfeld.
  5. Leere Woche antippen → „leer“, keine Batterie.
  6. „Block öffnen“ → die Blockansicht in der gewählten Woche.
  7. Jede der vier Kacheln → die richtige Seite; Zurück führt zum Hub.
  8. Menü am Blocknamen → alle Blöcke, Archiv, „Block anlegen“.
  9. Zweite Mannschaft → künftiger Block ohne „jetzt“; dritte → Satz und „Block anlegen“.
  10. Einheit nur für zwei Spieler → grau „nur bei 2“, kein Gelb.
  11. Vergangene Woche → keine Batterie.
  12. Aus der Blockansicht „Zur Planung“ → der Hub derselben Mannschaft.
  13. Handy → kein waagerechter Überlauf.
### Documentation
`ARCHITEKTUR.md` (Navigation, Einheiten je Mannschaft, Tagesart), `docs/aenderungen.md`; Zeichenregel in `design-system` schlägt der Lead gesondert vor.

## Controls per layer
- **Regel:** Testskript mit Fällen für zwei Einheiten, abweichende Spieler, Verletzte, leere Tage, nur Aufwärmen, archivierte Pläne, anderer aktiver Plan, vergangene Wochen, Blockwahl (überlappend, künftig, beendet, archiviert), genau 1 000 Zeilen und jede ausgefallene Quelle; je eine kaputte Fassung wird rot.
- **Lader:** Test lässt jede Abfrage scheitern, als Fehler und als Ausnahme.
- **Navigation:** `test-rail`. **Ladezeit:** `test-ladezeit` mit neuem Budget.
- **Bild:** nur device. Echtes iPad bleibt offen (ath-pz7.22).

## Sequencing
backend → frontend → critical (Diff) → device → docs.

## Acceptance criteria
- [ ] Die Seite entspricht dem Entwurf auf iPad quer, hell und dunkel.
- [ ] Einheiten sind je Mannschaft gezählt, nie als Summe über Spieler.
- [ ] Die Batterie steht nur an Tagen, die nachweislich frei sind.
- [ ] Alles, was die drei Reiter konnten, ist weiter erreichbar.

## Gate A decisions
HG 31.12.2026 (Dialog): alle Empfehlungen übernommen. **Gate A: freigegeben von HG am 31.12.2026**. Die Empfehlungen unten sind damit die Entscheidungen.
1. Ab wann ist es eine Einheit der Mannschaft? Empfehlung: wenn mindestens die Hälfte sie hat; sonst grau „nur bei k“. Sonst stünde bei einer Vorlage für einen Spieler gelb „21 ohne Einheit“.
2. Laufen zwei Blöcke nebeneinander? Empfehlung: der zuletzt begonnene mit Hinweis auf den anderen; die Batterie prüft alle.
3. Vergangene Wochen? Empfehlung: nur, was geplant war, ohne Batterie und ohne „ohne Einheit“; Kader und Gruppen sind nur von heute bekannt.
