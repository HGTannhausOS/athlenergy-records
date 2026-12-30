# Report — ath-pz7.12

## Task: ath-pz7.12
Bead: ath-pz7.12 · Branch: task/ath-pz7.12-gruppen
Plan: hg/implementation_plan/ath-pz7.12.md — Gruppen-Seite nach dem abgenommenen Entwurf. Review depth: standard.

### Dispatched
- critical (Plan, Runde 1): Entwurf gegen den Code a7ac00d · dispatch ctx_56dbdf15e064 → concerns, 11 Befunde, eingearbeitet. Bericht: evidence/ath-pz7.12/critical-plan-1.md
- backend: Durchgang 1: reine Regeln, Briefing, Absage (ohne Datenbank) · dispatch ctx_99cab5fa5c29 · worktree /Users/lukaslue/orca/workspaces/athlenergy/ath-pz7-12-gruppen → fertig, check.mjs grün (161 Testskripte)
- frontend: Durchgang 1: Live und Athleten-Startseite · dispatch ctx_6fb979578424 · derselbe Worktree → fertig; test-ladezeit rot, weil besser als Budget
- frontend: Durchgang 2: Live – Tageswechsel, Brett immer sichtbar, Lesefehler · dispatch ctx_c8eae5af0d41 · derselbe Worktree → fertig; nur das Ladezeit-Budget noch rot
- storage: Durchgang 1: Migration 0175, zuerst ohne Datenbank · dispatch ctx_8a344cb6fced · derselbe Worktree → fertig; angriffe.mjs grün (1324 Proben), 11 Mutanten rot, 0175 lokal eingespielt; Fahrplan-Teile für docs in evidence/ath-pz7.12/storage-1/
- backend: Durchgang 2: Server-Aktion, Lader, Warteschlange, Budget · dispatch ctx_422b3be639a8 · derselbe Worktree → fertig; check.mjs rot nur test-migrations (Fahrplanzeile 0175, docs)
- frontend: Durchgang 3: die neue Seite Gruppen · dispatch ctx_75fa82941044 · derselbe Worktree → läuft

### Cross-agent adjustments
- Gate A am 30.12.2026 durch HG (Dialog); Antworten stehen im Plan. Die überarbeitete Fassung wurde nicht erneut geprüft.
- backend fragte: `tippeSpieler` behalten? Entscheidung Lead: ja, die Regel „niemand steht doppelt“ gehört nach `lib/` und in den Test.
- frontend fragte (30.12.2026), Entscheidungen Lead: (1) Das Brett auf Live steht immer; an Tagen ohne Gruppe sagt es „Heute kein Training“, auch bei Mannschaften ganz ohne Gruppen (sichtbare Änderung, wird HG an Gate B genannt). (2) Tageswechsel und Zeitzone werden behoben, weil die Seite sonst nach Mitternacht etwas Falsches behauptet. (3) Der Lesefehler der Gruppen und des Kaders auf Live wird mitbehoben, sonst sähe er mit (1) wie „kein Training“ aus. (4) Das Ladezeit-Budget zieht backend in Durchgang 2 nach.
- frontend 2 fragte: neue Regel für den Berliner Tag im Brett? Entscheidung Lead: nein, `jetztBerlin` genügt. Nur der Wochentag kommt vom Server (dritter Parameter von `buildDaySchedule`, Ausnahme: frontend ändert diese eine Funktion samt Test); die Uhrzeit bleibt bewusst Gerätezeit.
- storage 1: `gm_write` ist enger als geplant (Rolle Spieler und aktiv), Lead einverstanden. Nach 0175 brechen 0158 und der Rückweg 0158 ab; der Fahrplan bekommt die Reihenfolge.

### Blocked tool calls
- storage 1: Lesen und Bearbeiten von `scripts/sicherheit/angriffe.mjs` gab die Verbindungsadresse des lokalen Stacks aus (nur Demodaten), nicht wiederholt.

### Review

### Findings routed
- ath-8hsg (h): zweite Wochentag-Regel in `startseiteBetreuer.ts`; Hygiene-Ledger.
- ath-2gpp (h), ath-lp6u (h): veraltete Abfragenzahlen im Budget; `staffTeamIds` verwirft den Lesefehler; Hygiene-Ledger.
- ath-mly3 (h): leere Gruppen zählen auf der Betreuer-Startseite als Mannschaftstraining; Hygiene-Ledger.
- ath-lkdd (h): Lesefehler bei Einheiten und Absagen auf Live sieht leer aus; Hygiene-Ledger.

### Autopilot decisions
not under autopilot

### CI
GitHub Actions ruht bis Januar 2027 (Kontingent aufgebraucht); lokale Prüfungen zählen (HG 30.12.2026).

### Documentation

### Specialist reports

## Backend report — ath-pz7.12 (Durchgang 1: ohne 0175 und ohne Datenbank)

Did:
1. **Reine Regeln, neues Modul `src/lib/gruppen/regeln.ts`** (ohne Datenbank, React, `Math.random` oder `crypto`; Zufall und neue Kennungen kommen herein; jede Regel gibt neue Listen zurück und ändert ihre Eingabe nicht):
   - `verteileTag({ tag, spieler, zufall })` (Z. 203): Verletzte (`istVerletzt`, lib/acwr) werden nicht zugeteilt und bleiben, wo sie sind. Jeder andere Spieler aus `spieler` steht danach in genau einer Gruppe. Fünf Töpfe über `positionGroup`, „Sonstige“ ist ein eigener. Je Topf höchstens 1 Unterschied, **gezählt über die neu Verteilten** (F10). Bei Gleichstand gewinnt die kleinere Gruppe, dann der Zufall. Tage mit weniger als 2 Gruppen bleiben unverändert. Kennungen, die nicht in `spieler` stehen (Gewechselte, Inaktive, F3), bleiben unberührt, wo sie sind.
   - `verteileWoche({ gruppen, spieler, zufall })` (Z. 253): jeder Tag mit mindestens 2 Gruppen für sich, dazu `neuVerteilt` (die gelosten Wochentage, aufsteigend) für den Satz „Neu verteilt: …“.
   - `wieTag({ quelle, zielWochentag, neueId, aktiveSpielerIds })` (Z. 158): eigene Kopie mit neuen Kennungen aus dem Browser. Mitkopiert werden nur aktive Spieler der Mannschaft; ein Gewechselter wäre am Zieltag neu zugeteilt, und 0175 lehnte den ganzen Aufruf ab (F3c). Steht einer im Altbestand doppelt, kommt er nur in die erste Gruppe.
   - `naechsterGruppenname` (Z. 102): „Gruppe k“, k = Anzahl + 1, weiter hochgezählt, solange der Name am Tag schon vergeben ist.
   - `startzeitNeueGruppe` (Z. 120): Die neue Gruppe beginnt, wenn die zuletzt endende Gruppe endet, höchstens um 23:00; ohne Gruppe mit Uhrzeit um 17:00. Uhrzeiten über `parseTime`/`formatMinutes`, eine fehlende Dauer über `DEFAULT_DURATION_MIN` aus `lib/live/schedule`: keine zweite Regel.
   - `neueGruppe({ tag, weekday, id })` (Z. 132), Dauer `NEUE_GRUPPE_DAUER_MIN` = 60 wie im Entwurf.
   - **Zusätzlich, nicht in der Liste des Auftrags:** `tippeSpieler({ tag, gruppeId, spielerId })` (Z. 76), der Tipp auf einen Spieler. Das sind 10 Zeilen, sie tragen den Leitsatz „niemand steht doppelt“: Der Spieler wird aus **allen** Gruppen des Tages genommen, der Entwurf nahm ihn nur aus der ersten. Ohne sie baute frontend diese Regel in einer Komponente, die kein Test erreicht. Wenn der Lead sie nicht will, kann sie ersatzlos gestrichen werden.
   - `gruppeVonHeute({ zeilen, teamId, wochentag })` (Z. 295), für das Briefing.
2. **Briefing** (`src/lib/briefing/load.ts`): Die Abfrage liest `training_groups(name, team_id, weekday)` statt nur `name`. `groupName` kommt jetzt aus `gruppeVonHeute`, mit `player.team_id` und `weekdayOf(todayK)` (lib/kalender, Berliner Tag wie auf der Athleten-Startseite). Gibt es heute keine Gruppe in der jetzigen Mannschaft, ist der Wert `null` und die Meta-Zeile im Briefing lässt den Namen weg. Stehen im Altbestand zwei Gruppen, gewinnt der alphabetisch erste Name. Weiter keine Rundenänderung: dieselbe Abfrage im selben `Promise.all`.
3. **Absage zurücknehmen ohne Gruppe:**
   - Regel: `absageZeile({ mannschaft, gruppenGelesen, abgesagt })` in `src/lib/training/startseite.ts:190`, dazu zwei Sätze (Z. 157, 159). Sie gibt `{ zeit, knopf: "absagen" | "dochDabei" | null, satz }` oder `null` zurück:
     - Termin heute: wie bisher.
     - Kein Termin, aber abgesagt: nur „Doch dabei“, mit dem Satz `ABSAGE_OHNE_GRUPPE_SATZ`. Neu absagen geht ohne Termin nicht, weil die Absage nur dem Mannschaftstraining gilt (HG 06.12.2026).
     - Gruppen nicht gelesen: der Satz `MANNSCHAFTSTRAINING_NICHT_GELADEN` statt Schweigen; eine eingetragene Absage bleibt zurücknehmbar.
     - Kein Termin und nicht abgesagt: keine Zeile.
     Die Regel ist rein, damit `AbsageZeile` sie auch mit dem eigenen, gerade umgeschalteten Stand rufen kann: Nach „Doch dabei“ ohne Termin fällt die Zeile weg.
   - Aktion: `setAbsage` (`src/app/training/actions.ts:1110`) braucht keine Änderung im Verhalten. Sie liest keine Gruppe, und die Löschregel `training_absences_delete` ist `player_id = auth.uid()` (0135 Z. 93-95), ohne Bezug zur Gruppe. Die Aktion nimmt eine Absage also schon heute auch ohne Gruppe zurück; nur der Knopf fehlte. Ich habe einen Kommentar ergänzt, damit niemand das Zurücknehmen wieder an die Gruppe hängt; das Testskript prüft das im Quelltext.
4. **Testskript `scripts/test-gruppen.mjs`** (neu, `check.mjs` findet es selbst): feste Fälle für jede Regel, dazu **3 000 gesäte Läufe** der Verteilregel über zufällige Kader. Variiert werden 2–6 Gruppen, 0–40 Spieler, Positionen auch leer, `null` und Freitext, Verletzte auch ungleich vorverteilt, Gewechselte, ein doppelter Kadereintrag. Dazu kommt eine Zufallsprobe mit festem Kader über 300 Samen und Grenzquellen des Zufalls (immer 0, immer 0,9999999, immer 1).
5. **Dateien außerhalb meiner Pfade, die frontend ändern muss** (nur gelesen, nicht geändert):
   - **Live** `src/app/admin/live/page.tsx:73-78, 106-117`:
     - `training_groups` mit `.eq("weekday", weekdayOf(todayKey))` (lib/kalender) laden. `todayKey = heuteBerlin()` muss dafür vor das erste `Promise.all` wandern (heute steht es in Z. 106, danach).
     - Die Mitglieder dann nur noch für die Gruppen von heute holen, über `selectIn` (lib/supabase/selectIn) mit Sortierung oder mit einem Riegel. Bei einer Gruppe je Spieler und Tag sind es höchstens so viele Zeilen wie Spieler im Kader, alte Zeilen Gewechselter kommen dazu.
     - Folge, als Hinweis: Eine Live-Seite, die über Mitternacht offen bleibt, zeigt nach Mitternacht keine Gruppen, bis sie neu lädt. `buildDaySchedule` filtert im Browser auf den Wochentag des Geräts, vorher hatte die Seite alle Tage geladen.
   - **Athleten-Startseite** `src/app/training/page.tsx:54`: Dort steht `{ data: gm }`; der Fehler muss mitgelesen werden (`error`), daraus wird `gruppenGelesen = !error`, das an `StartAnsicht` geht.
   - **`StartAnsicht.tsx:133, 282-285`**: Statt `mannschaftTermin && <AbsageZeile …>` entscheidet `absageZeile(...)`.
   - **`AbsageZeile.tsx`**: ruft `absageZeile` mit dem eigenen `abgesagt`-Stand, zeigt `knopf` und `satz`. Die festen Texte der Absage bleiben (HG, Gate A 1). Die **zwei neuen Sätze** sind sichtbarer Text und werden vorher angesagt (design-system); die Wortwahl kann der Lead ändern, sie steht nur in `lib/training/startseite.ts`.
   - Gruppen-Seite (`src/app/admin/groups/page.tsx`, `GroupsManager`): erst im nächsten Durchgang, mit dem Lader.

**Zeilen für `ARCHITEKTUR.md`** (für den docs-Durchgang, einfügbar):

```
| **Wie werden die Spieler eines Tages auf seine Gruppen verteilt, was tut ein Tipp auf einen Spieler, wie heißt und wann beginnt eine neue Gruppe, was kopiert „Wie Montag“?** (ath-pz7.12) | `lib/gruppen/regeln` — rein, Zufall und Kennungen hereingereicht: `verteileTag`, `verteileWoche` (Verletzte über `istVerletzt` bleiben, wo sie sind; fünf Töpfe über `positionGroup`, „Sonstige“ eigener; je Topf höchstens 1 Unterschied über die neu Verteilten; Tage mit weniger als 2 Gruppen unverändert; Kennungen außerhalb des Kaders unberührt), `tippeSpieler` (aus allen Gruppen des Tages, dann höchstens in eine), `wieTag` (neue Kennungen, nur aktive Spieler), `naechsterGruppenname`, `startzeitNeueGruppe` und `neueGruppe` (Zeiten über `lib/live/schedule`, keine zweite Regel). Prüfung: `scripts/test-gruppen.mjs` (3 000 gesäte Läufe, Zufallsprobe über 300 Samen). **Wovon es sich unterscheidet:** Dass eine Gruppe je Spieler und Tag in der Datenbank gilt, sagt 0175 (storage); diese Regeln halten es nur im Browser ein. |
| **In welcher Gruppe steht ein Spieler heute (Briefing)?** (ath-pz7.12; vorher der erste Gruppenname ohne Tag und Mannschaft) | `lib/gruppen/regeln.gruppeVonHeute` — nur die jetzige Mannschaft (`profiles.team_id`) und der heutige Wochentag; keine Gruppe = `null` (keine Angabe). Gerufen von `lib/briefing/load`. |
| **Wann steht die Absage-Zeile auf der Athleten-Startseite, mit welchem Knopf und welchem Satz?** (ath-pz7.12; vorher verschwand sie mit der Gruppe, eine eingetragene Absage war nicht mehr zurückzunehmen) | `lib/training/startseite.absageZeile` — Termin heute: absagen/doch dabei; kein Termin, aber abgesagt: nur „doch dabei“ mit `ABSAGE_OHNE_GRUPPE_SATZ`; Gruppen nicht gelesen: `MANNSCHAFTSTRAINING_NICHT_GELADEN`, Absage zurücknehmbar. Die Aktion `training/actions.setAbsage` liest bewusst keine Gruppe (`test-gruppen.mjs` prüft den Quelltext). |
```

Why:
- Die Verteilregel zählt den Ausgleich nur über die neu Verteilten. Mit vorverteilten Verletzten wäre „höchstens 1 Unterschied“ sonst nicht erfüllbar (F10). Die Mutation M2 unten zeigt, dass diese Fassung rot wird.
- Kennungen außerhalb des Kaders bleiben unberührt, und „Wie Montag“ kopiert nur aktive Spieler. Damit passen die Regeln zum Umfang von 0175 laut Plan: Gewechselte und Inaktive bleiben unberührt, ein neu zugeteilter Gewechselter wird abgelehnt (F3). Sonst würde ein Tipp auf „Wie Montag“ den ganzen Aufruf scheitern lassen.
- `startzeitNeueGruppe` nimmt die zuletzt **endende** Gruppe, nicht die letzte der Liste wie der Entwurf. Beide sind gleich, bis eine lange Gruppe eine spätere überdeckt; dann käme die neue Gruppe mitten in die lange.
- `absageZeile` steht neben `tagesTermine`, in dem Modul, das die Termine der Startseite schon beantwortet. Rein ist sie, weil die Testskripte kein JSX kompilieren.

Evidence:
- `node scripts/test-gruppen.mjs` an der heilen Fassung: `83730/83730 gruen`, Exitcode 0. Die Zahl der Prüfungen ist kein Beleg, die Mutationen sind es.
- Mutationen, je einzeln an der Arbeitskopie gesetzt und mit Edit zurückgenommen. Jede wurde rot, und zwar an der gemeinten Prüfung:
  - M1: Topf „Sonstige“ entfällt (`POSITION_GROUPS.slice(0, 4)`) → rot an „Lauf N: sX in genau einer Gruppe“ (16 486-mal), „ohne Position (Sonstige) je einer“, den drei Grenzquellen, „alle außer dem Verletzten verteilt“ und „Woche: Tag 1/4 alle verteilt“. Der erste Lauf stürzte in Zeile 215 ab, statt FAIL zu melden; Zeile 215 ist dann robust gemacht.
  - M2: Ausgleich zählt die Verletzten mit → `82709/83730 gruen, 1021 ROT`, alle an „Topf … höchstens 1 Unterschied“, z. B. „je Gruppe 0,1,2,2,1“.
  - M3: Verletzte fliegen heraus wie alle anderen → rot an „Lauf N: Verletzter sX bleibt, wo er war“, „Verletzter bleibt in seiner Gruppe“ und „alle außer dem Verletzten verteilt …“.
  - M4: Antippen nimmt den Spieler nur aus der ersten Gruppe (wie der Entwurf) → `2 ROT`, genau die beiden Altbestand-Fälle.
  - M5: `misch` mischt nicht → **zuerst grün.** Die erste Zufallsprobe zählte über die verschiedenen Kader der vielen Läufe und hatte damit keine Zähne. Ersetzt durch einen festen Kader mit 300 Samen; danach rot mit „je Gruppe 300,0,0“, `1 ROT`.
  - M6: `absageZeile` ohne den Fall „abgesagt ohne Termin“ (also wie vorher) → `1 ROT` an „Gruppe weg, abgesagt → zurücknehmbar“.
  - M7: `setAbsage` liest beim Zurücknehmen `group_members` → `1 ROT` an „setAbsage liest nicht group_members“.
- Danach ist `git diff --stat` an `src/app/training/actions.ts` nur noch der Kommentar (+6 Zeilen).
- `npx tsc --noEmit`: keine Ausgabe, Exitcode 0.
- `node scripts/check.mjs startseite`: `GRUEN – tsc und 2 Testskripte (7.1 s)`.
- `node scripts/check.mjs briefing`: `GRUEN – tsc und 2 Testskripte (6.9 s)`.
- `node scripts/check.mjs ladezeit`: `GRUEN – tsc und 1 Testskripte (7.9 s)`.
- Voller Lauf `node scripts/check.mjs -q`: `GRUEN – tsc und 161 Testskripte (669.9 s)`, Exitcode 0. Er lief einmal und am Ende, nach allen Mutationen und ihrer Rücknahme.
- Leser und Aufrufer mechanisch gesucht:
  - `grep -rn "training_groups\|group_members" src scripts`: `src/app/training/page.tsx`, `src/app/admin/groups/{actions.ts,page.tsx}`, `src/app/admin/live/page.tsx`, `src/lib/startseiteBetreuer{,Laden}.ts`, `src/lib/briefing/load.ts`, `scripts/seed-demo.mjs`, `scripts/test-startseiten-rollen.mjs`, `scripts/sicherheit/{messwerte-rechte,loeschregeln,angriffe}.mjs`. Live und Startseite stehen unter Punkt 5. Gruppen-Seite und Aktionen folgen im nächsten Durchgang. Die Skripte gehören storage.
  - `grep -rn groupName src`: einziger Leser ist `components/briefing/PlayerBriefingModal.tsx:223` (Meta-Zeile, `filter(Boolean)`). Ein `null` fällt dort weg; der Typ `string | null` bleibt gleich.
- **Nicht geprüft:**
  - Ob das Briefing die Regel im Lauf wirklich ruft: Ein getesteter Helfer beweist nicht, dass sein Aufrufer angeschlossen ist. `test-briefing-load.mjs` berührt Gruppen nicht, und die lokale Datenbank war für diesen Durchgang gesperrt. Die Verdrahtung ist gelesen und von `tsc` geprüft, nicht im Lauf beobachtet.
  - `next build`: nicht gelaufen.
  - Aussehen: gehört zu device.

Questions raised: none. Für den Lead zur Entscheidung, nicht blockierend:
- (a) `tippeSpieler` behalten oder streichen (Did 1).
- (b) Die Wortwahl der zwei neuen Sätze der Absage-Zeile.

Findings (für den Lead, als Befund-Beads vorgeschlagen; nicht behoben, weil nicht in diesem Auftrag):
- `src/lib/startseiteBetreuer.ts:141` `isoWochentag` beantwortet dieselbe Frage wie `lib/kalender.weekdayOf`: eine zweite Antwort, bisher gleichlautend. Class h. Grund: Beide rechnen heute gleich, kein geplantes Merkmal baut darauf. Size S.
- `src/lib/startseiteBetreuerLaden.ts:62-66` `ladeMannschaftstrainingHeute` zählt auch leere Gruppen als „heute Mannschaftstraining“ (critical F7d, im Plan schon h). Mit „+ Gruppe“, das leere Gruppen anlegt, wird das häufiger. Class h. Size S. Die Datei liegt in meinen Pfaden, war aber nicht beauftragt; ich habe sie nicht geändert.

Blockers: none.

Blocked tool calls: none. Ein `grep -o -E` mit `.{0,160}` auf `ARCHITEKTUR.md` scheiterte an der Komplexitätsgrenze von ugrep (Werkzeugfehler, keine Sperre); ersetzt durch ein kurzes `node -e`, das nur liest. Der erste volle Lauf überschritt die 600-s-Grenze des Werkzeugs und lief im Hintergrund weiter (kein zweiter Start).

## Frontend report — ath-pz7.12 (Durchgang 1: Live und Athleten-Startseite)

Did:
1. **Live** `src/app/admin/live/page.tsx`:
   - `todayKey = heuteBerlin()` steht jetzt vor der Abfrage von Kader und Gruppen (Z. 64–67); `weekdayOf` kommt aus `lib/kalender`.
   - `training_groups` wird mit `.eq("weekday", weekdayOf(todayKey))` geladen. Das ersetzt `.not("weekday", "is", null)`, weil „gleich heute“ „nicht leer“ einschließt.
   - Die Mitglieder holt `selectIn` (`lib/supabase/selectIn`) für genau diese Gruppen, sortiert nach dem Schlüssel `group_id, player_id` (Primärschlüssel laut 0030). Das ersetzt das rohe `.in()` ohne Riegel. Der Aufruf steht als Element im bestehenden `Promise.all` mit Einheiten und Absagen.
   - Danach kommt kein Cast mehr: `selectIn` liefert die Zeilen direkt.
2. **Athleten-Startseite**:
   - `src/app/training/page.tsx`: Die Gruppenabfrage liest jetzt `error` mit. `gruppenGelesen={!gruppenFehler}` geht an `StartAnsicht`.
   - `src/components/training/start/StartAnsicht.tsx`: neue Eigenschaft `gruppenGelesen` (Vorgabe `true`). `<AbsageZeile>` steht nicht mehr hinter `mannschaftTermin &&`, sondern bekommt `mannschaft={mannschaftTermin}` und `gruppenGelesen`.
   - `src/components/training/start/AbsageZeile.tsx`: ruft `absageZeile({ mannschaft, gruppenGelesen, abgesagt })` mit dem eigenen, gerade umgeschalteten Stand. Das Ergebnis steuert Zeit, Knopf und Satz:
     - kein Knopf (Lesefehler, nicht abgesagt): nur der Satz.
     - Knopf „Doch dabei“ ohne Termin: Zeile mit dem Satz darunter.
     - `null`: die Zeile fällt weg, auch nach „Doch dabei“ ohne Termin.
   - Beide neuen Sätze stehen nur in `lib/training/startseite.ts`; die Komponente zeigt `stand.satz` unverändert. Sonst kein neuer Text: Beschriftung „Mannschaftstraining“, „Du bist dabei“, „Du hast abgesagt“, „Absagen“, „Doch dabei“ und die `aria-label`s sind die alten.
   - Auszeichnung: `ABSAGE_OHNE_GRUPPE_SATZ` ist ein Hinweis (`text-stufe-12 text-gray-400`). `MANNSCHAFTSTRAINING_NICHT_GELADEN` ist ein Lesefehler (`text-stufe-12 text-red-300`, `role="alert"`, wie der Fehlersatz darunter). Keine neue Schriftgröße, keine neue Farbe, keine Animation.
3. `src/app/admin/groups/**` nicht angefasst.

Why:
- **Runden Live, vorher und nachher gleich: 3.** (1) `resolveActiveClub` ‖ `staffTeams`, (2) Kader ‖ Gruppen, (3) Mitglieder ‖ Einheiten ‖ Absagen. `todayKey` zu verschieben kostet keine Runde, `selectIn` steht im selben `Promise.all`. Gezählt mit `scripts/ladezeit/zaehle.mjs → analysiereSeite`: **Runden 9, Abfragen 13, ohne Riegel 9** (Budget bisher 9 / 13 / 10). Die 9 gelten für die ganze Seite einschließlich des Plan-Zweigs. Nur „ohne Riegel“ sinkt, um 1. Das Zeilenlimit der Mitglieder war die Lücke: Vorher holte die Seite alle Gruppen aller Tage der Mannschaften und deren Mitglieder in einer Abfrage ohne Blättern. Bei einer Gruppe je Spieler und Tag sind es bis 7 × Kader Zeilen. Der Plan nennt 143 Spieler an 7 Tagen als Grenze zu 1 000; nachgerechnet 143 × 7 = 1 001.
- **Seite über Mitternacht offen: schlechter als heute, nicht schlimmer als „veraltet“.** Zwei Fälle:
  1. Das Brett (`NowTrainingBoard`) rechnet den Wochentag im Browser neu, alle 60 s (Z. 65–66, `buildDaySchedule` → `wochentagLokal`). Nach Mitternacht sind nur die Gruppen von gestern geladen. Das Brett zeigt dann „Heute kein Training – Für diesen Wochentag ist keine Gruppe eingeteilt“, obwohl es Gruppen gibt, bis die Seite neu lädt. Vorher stimmte das Brett nach Mitternacht, weil alle Tage geladen waren. Einheiten und Absagen von heute (`todayKey`) waren schon vorher bis zum Neuladen von gestern; nur die Gruppen kommen neu dazu.
  2. Gleiche Lücke, wenn das Gerät eine andere Zeitzone als Berlin hat, nahe Mitternacht: Server lädt den Berliner Wochentag, das Brett filtert auf den des Geräts. Betrifft Betreuer im Ausland oder falsch eingestellte Geräte. Nicht gemessen, aus dem Code gelesen.
  Eine Abhilfe ohne neue Runde wäre, den Wochentag des Servers an das Brett zu geben (`components/live/**` gehört mir, das Brett selbst nicht angefasst, weil der Auftrag es nicht nannte). Entscheidung beim Lead, siehe Fragen.
- **Sichtbare Folge, die der Plan nicht nennt:** Die Seite zeigt das Brett nur, wenn `scheduleGroups.length > 0` (Z. 320). Mit nur den Gruppen von heute fehlt das Brett an Tagen ohne Gruppe ganz. Vorher stand dort bei einer Mannschaft mit Gruppen an anderen Tagen die Karte „Heute kein Training“. Die Karte für Mannschaften ganz ohne Gruppen gab es auch vorher nicht. Gleiches Wort, gleiche Karten, nur seltener. Ich habe die Bedingung nicht verändert: Immer anzeigen ließe Mannschaften ganz ohne Gruppen neu die Karte „Heute kein Training“ sehen, und das wäre eine Entscheidung zur Anzeige, nicht zur Datenmenge.
- **Lesefehler der Mitglieder (Verhaltensänderung):** `selectIn` wirft bei einem Lesefehler. Vorher lieferte ein Fehler „keine Mitglieder“ und sah wie leere Gruppen aus (Satz 2). Jetzt gibt es die Fehlerseite von Next statt eines Bretts ohne Namen. Der Fehler der Gruppen selbst (`groupRows`) wird weiter wie vorher nicht gelesen; das ist nicht Teil dieses Auftrags (Befund unten).
- Athleten-Startseite, Runden: unverändert. `error` kommt aus derselben Abfrage in Runde 1.

Evidence:
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 1 Testskripte (10.2 s)`.
- `node scripts/check.mjs startseite`: `GRUEN – tsc und 2 Testskripte (8.4 s)`.
- `node scripts/check.mjs ladezeit`: **ROT**, aber nur die Ratsche „besser als das Budget“: `FAIL /admin/live: ohneRiegel 9, Budget 10 – besser. Budget nachziehen: node scripts/test-ladezeit.mjs --budget`. Das ist die gewollte Verbesserung, kein Rückschritt. `scripts/ladezeit/budget.json` gehört nicht zu meinen Pfaden: nachziehen muss der Lead oder backend (`/admin/live` ohneRiegel 10 → 9; Runden 9 und Abfragen 13 bleiben). Bis dahin bleibt `check.mjs ladezeit` rot.
- `npx next lint`: **nicht ausgeführt.** Das Projekt hat keine ESLint-Konfiguration; der Aufruf fragt interaktiv nach einer und bricht ab (Exitcode 1). Er hat keine Datei angelegt (`git status` zeigt nur meine vier Dateien). Der Build sagt „Skipping linting“.
- `scripts/stack-env.sh npx next build`: Exitcode 0, `✓ Compiled successfully`, 72 Seiten. Zahlen für die berührten Routen (nach dem Umbau; **Vorher-Zahlen habe ich nicht gemessen**, also kein Vergleich möglich): `/admin/live` 5.71 kB, First Load JS 114 kB; `/training` 7.39 kB, 106 kB; geteilt 87.8 kB. Warnung zur Edge Runtime kommt aus `supabase-js` in der Middleware, nicht aus meinen Dateien.
- Mutationen: keine. Die Komponenten sind JSX, kein Testskript kompiliert sie. Was die Regel prüft, tut `test-gruppen.mjs` (backend, M6: ohne den Fall „abgesagt ohne Termin“ rot). **Verdrahtung nicht belegt:** Dass `AbsageZeile` die Regel ruft und `StartAnsicht` sie ohne `mannschaftTermin &&` einhängt, ist gelesen und von `tsc` geprüft, nicht gelaufen. Eine Ersetzung von `AbsageZeile` durch `return null` würde keine der Prüfungen rot machen; nur der device-Schritt 11 des Plans fängt das.
- **Nicht gesehen:** Ich habe weder die Seiten noch die App gestartet (Datenbank von einer anderen Aufgabe belegt, laut Auftrag). Aussehen, die drei Zustände der Absage-Zeile und das Brett über Mitternacht sind ungeprüft.

Questions raised:
- Brett an Tagen ohne Gruppe: Das Brett fehlt jetzt dort ganz (siehe Why). Soll die Seite es immer zeigen („Heute kein Training“ auch für Mannschaften ganz ohne Gruppen), oder bleibt es so? Von mir nicht entschieden; das ist eine Entscheidung zur Anzeige, nicht zur Datenmenge.
- Mitternacht und Zeitzone: soll `NowTrainingBoard` den Wochentag des Servers bekommen (kleine Änderung in `components/live/**`, keine Runde)? Sonst steht es als bekannte Lücke im Bericht.
- Budget nachziehen (`/admin/live` ohneRiegel 9): wer?

Findings (nicht behoben, nicht im Auftrag):
- `src/app/admin/live/page.tsx` ignoriert den Lesefehler von `training_groups` und `profiles` (`{ data: groupRows }`, `{ data: players }`): ein Fehler sieht aus wie „keine Gruppen“ bzw. „kein Kader“ (Satz 2). Klasse h, Größe S. Hinweis: ath-9i8e hat dasselbe für die Mannschaftsliste dieser Seite schon behoben.

Blockers: none.

Blocked tool calls: none. Hinweis: `npx next lint` fragte nach einer Konfiguration und endete mit Exitcode 1; das war keine Sperre, sondern fehlendes ESLint-Setup (oben). Der Build lief mit `scripts/stack-env.sh`, ohne die Datenbank zu benutzen.

Leftovers: `.next/` vom Build liegt im Worktree (kein Teil von git, vom Build erzeugt); sonst habe ich nichts angelegt. Keine Server gestartet.

## Frontend report — ath-pz7.12 (Durchgang 2: Live – Tageswechsel, Brett immer sichtbar, Lesefehler)

Did:
1. **Brett** `src/components/live/NowTrainingBoard.tsx`
   - Neue Eigenschaft `ladeTag` (der Berliner Tag, für den der Server die Gruppen geladen hat). Der **Tag** des Bretts ist `weekdayOf(ladeTag)` (lib/kalender), nicht mehr der Wochentag des Geräts: `buildDaySchedule(groups, now, weekdayOf(ladeTag))`. Die **Uhrzeit** bleibt Gerätezeit (Entscheidung Lead, Kommentar über `wochentagLokal`: Trainingslager im Ausland).
   - Veraltet = `jetztBerlin(now).datum !== ladeTag` (lib/format, keine neue Regel). Dann zeigt das Brett statt der Gruppen von gestern eine Platzhalterkarte (Satz „Neuer Tag – Gruppen werden geladen“, `role="status"`, die vorhandenen Skeleton-Balken) und ruft `router.refresh()`: **einmal beim Wechsel, danach höchstens alle 5 Minuten**, solange es veraltet bleibt (`NEUER_TAG_WIEDERHOLUNG_MS`; ein fehlgeschlagenes Neuladen ohne Netz lässt den Platzhalter nicht für immer stehen). Das Intervall endet, sobald `veraltet` wieder `false` ist (neues `ladeTag` nach dem Neuladen) und beim Verlassen der Seite. Der 60-Sekunden-Takt für die Uhr ruft kein Neuladen auf.
   - Kein neuer Text außer dem einen Satz, keine neue Schriftgröße, keine neue Farbe, keine Animation (der Skeleton war schon da).
2. **Seite** `src/app/admin/live/page.tsx`
   - `ladeTag={todayKey}` (derselbe `heuteBerlin()`-Wert, der die Gruppen von heute lädt).
   - **Das Brett steht immer.** Die Bedingung `scheduleGroups.length > 0` ist weg. Ohne Gruppe an diesem Tag, auch bei einer Mannschaft ganz ohne Gruppen, sagt es „Heute kein Training“ (die vorhandene Überschrift des Bretts mit der Zeile „Für diesen Wochentag ist keine Gruppe eingeteilt“).
   - **Lesefehler sind Sätze:**
     - Kader nicht gelesen (`error` aus `profiles`): `NichtGeladenKarte` „Kader“ mit `KADER_NICHT_LESBAR` (lib/cockpit, derselbe Wortlaut wie auf `/trainer`, `/physio`, Hub). Auch in „Anderen Athleten wählen“ steht dann dieser Satz statt einer leeren Auswahl.
     - Gruppen nicht gelesen (`error` aus `training_groups`) **oder** Mitglieder nicht gelesen: `NichtGeladenKarte` „Training heute“ mit `MANNSCHAFTSTRAINING_NICHT_GELADEN` (lib/training/startseite, der Wortlaut der Athleten-Startseite: „Mannschaftstraining konnte nicht geladen werden.“). Kein Brett, kein „Heute kein Training“.
     - Die Mitglieder holt weiter `selectIn`, der bei einem Lesefehler wirft. Das wird hier mit `.catch(() => null)` zum Satz statt zur Next-Fehlerseite (Durchgang 1 hatte die Fehlerseite). Ohne gelesene Gruppen oder ohne Gruppen läuft die Mitglieder-Abfrage nicht.
3. **`lib/` (backend-Pfad, auf Anweisung des Lead, siehe Questions raised):** `src/lib/live/schedule.ts` — nur `buildDaySchedule` bekommt einen dritten, optionalen Parameter `wochentag` (Vorgabe `wochentagLokal(now)`); dazu ein Absatz im Kommentar über `wochentagLokal`. Nichts sonst in `lib/`. Testfälle in `scripts/test-live-schedule.mjs` (ebenfalls backend-Pfad, auf Anweisung): Gerät = Mittwoch, hereingereicht Donnerstag → nur die Donnerstagsgruppe, `weekday` 4; hereingereicht Sonntag → 0 Plätze, obwohl das Gerät Mittwoch hat; ohne Parameter bleibt es der Gerätetag; hereingereicht = Gerätetag gleicht der Fassung ohne Parameter.
4. `src/app/admin/groups/**` nicht angefasst.

Why:
- Das Brett behauptete „Heute kein Training“, weil es den Wochentag des Geräts gegen Gruppen eines anderen Tages rechnete (nach Mitternacht, oder Gerät in anderer Zeitzone). Jetzt rechnet es mit dem Tag, den der Server geladen hat, und holt den neuen Tag selbst, statt gestern als heute zu zeigen.
- Das erste Gerät-Zeitzonen-Problem ist damit nur beim **Tag** behoben. Die **Uhrzeit** bleibt Gerätezeit; ein Gerät in anderer Zeitzone zeigt weiter „läuft/beginnt in …“ nach Gerätezeit. Das ist die Entscheidung des Lead, hier nicht geändert.
- Brett immer da, Lesefehler als Satz: sonst hätte der Fehler mit „Brett immer sichtbar“ wie „Heute kein Training“ ausgesehen (Satz 2).

Runden und Abfragen `/admin/live` (gezählt mit `analysiereSeite`), vorher (Stand nach Durchgang 1) und nachher gleich: **Runden 9, Abfragen 13, ohne Riegel 9.** Keine neue Runde und keine neue Abfrage. Der einzige zusätzliche Aufruf ist `router.refresh()` im Browser bei einem Tageswechsel (die Seite lädt dann einmal neu, also dieselben 9 Runden einmal), bei Fehlschlag höchstens alle 5 Minuten. Vorher-Zahlen von Durchgang 1 stammen aus dem Bericht, nachher habe ich sie neu gezählt (`{"runden":9,"abfragen":13,"ohneRiegel":9}`).

Evidence:
- `node scripts/test-live-schedule.mjs`: `64 Tests OK` (mit den fünf neuen Prüfungen).
- **Mutation:** `weekday = wochentagLokal(now)` statt `wochentag` in `buildDaySchedule` → `3 von 64 Tests fehlgeschlagen`, genau an „Tag hereingereicht: Wochentag“ (erwartet 4, erhalten 3), „… nur Gruppen dieses Tages“ und „… Sonntag ohne Gruppen, obwohl das Gerät Mittwoch hat“. Zurückgenommen, wieder `64 Tests OK`.
- `npx tsc --noEmit`: keine Ausgabe, Exitcode 0.
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 1 Testskripte (4.5 s)`.
- `node scripts/check.mjs ladezeit`: **ROT**, ausschließlich `FAIL /admin/live: ohneRiegel 9, Budget 10 – besser. Budget nachziehen: node scripts/test-ladezeit.mjs --budget`. Wie angekündigt, backend zieht das Budget nach. Sonst ist nichts rot.
- `scripts/stack-env.sh npx next build`: Exitcode 0, `✓ Compiled successfully`, 72 Seiten. `/admin/live` **5.87 kB, First Load JS 114 kB** (Durchgang 1: 5.71 kB, 114 kB; die +0.16 kB sind das Brett mit Neuladen). Geteilt 87.8 kB. `/training` 7.44 kB, 106 kB.
- **Das Brett (Veralten, Neuladen, Platzhalter) und die Karten für Lesefehler sind JSX; kein Testskript kompiliert sie.** Eine Brett-Fassung ohne `router.refresh()`, ohne Platzhalter oder ein `return null` würde keine Prüfung rot machen. Belegt ist nur die Regel (`buildDaySchedule` mit hereingereichtem Tag). Die Verdrahtung ist gelesen und von `tsc` und `next build` geprüft, nicht gelaufen.
- **Nicht gesehen:** Ich habe die Seite und die App nicht gestartet und die lokale Datenbank nicht benutzt (belegt durch eine andere Aufgabe). Aussehen der Platzhalterkarte und der zwei „nicht geladen“-Karten, der Tageswechsel über Mitternacht und das Wiederholen alle 5 Minuten sind ungesehen und ungeprüft. Für device: Tageswechsel lässt sich nur mit gestellter Uhr oder einem `ladeTag` von gestern beobachten.
- `npx next lint` nicht gelaufen (keine ESLint-Konfiguration, wie in Durchgang 1).

Questions raised:
- Soll `berlinTag` in `lib/live/schedule.ts`? → Lead: nein. Stattdessen dritter Parameter `wochentag` in `buildDaySchedule`, Uhrzeit bleibt Gerätezeit; Veralten über `jetztBerlin(now).datum !== ladeTag`; Wiederholen alle 5 Minuten. Die Antwort kam nach meiner ersten Rückmeldung; in der Zwischenzeit hatte ich `berlinTag` schon angefangen und **wieder entfernt, nichts davon ist im Diff**.
- Zur Entscheidung beim Lead, nicht blockierend: die Wortwahl „Neuer Tag – Gruppen werden geladen“ (neu) und der Titel „Training heute“ der Gruppen-Karte (neu; der Satz darunter ist der vorhandene).

Blockers: none.

Findings (nicht behoben, nicht im Auftrag):
- `src/app/admin/live/page.tsx`: die Abfragen von `training_sessions` und `training_absences` (heute erfasst, heute abgesagt) werden ohne `error` gelesen; ein Lesefehler sieht aus wie „heute nichts erfasst“, „niemand abgesagt“ (Satz 2). Klasse h, Größe S.
- Das Brett rechnet die Uhrzeit weiter auf der Gerätezeit (Entscheidung Lead), die Kopfzeile zeigt den Berliner Wochentag mit der Geräteuhr daneben. Bei einem Gerät in einer anderen Zeitzone stimmen Tag und Uhr nicht überein. Bekannt, kein Befund, nur der Vollständigkeit halber genannt.

Blocked tool calls: Ein `orca orchestration ask` mit Backticks im Text scheiterte an der Shell (Anführungszeichen, kein Sperrung); ich habe die Frage in Einfachanführungszeichen neu gesendet. Sonst none. `node scripts/ladezeit/zaehle.mjs` direkt ohne Aufruf gibt nichts aus (reine Bibliothek); ich habe `analysiereSeite` mit einem Hilfsskript im Scratch aufgerufen.

Leftovers: `.next/` im Worktree (vom Build, nicht in git). Im Scratch: `frage.txt` und `zaehle-live.mjs` (meine, nicht gelöscht). `git status`: geändert sind `scripts/test-live-schedule.mjs`, `src/app/admin/live/page.tsx`, `src/components/live/NowTrainingBoard.tsx`, `src/lib/live/schedule.ts`. Nichts committet. **Änderung in `lib/` und in einem backend-Testskript ausdrücklich: siehe Did 3.**

## Storage report — ath-pz7.12

**Die lokale Datenbank ist wieder frei.** Eingespielt sind 0173, 0174 (ath-pz7.7) und 0175. Es gab keinen Reset. Probedaten sind keine übrig (Probegruppen, Probeprofile und Prüfregeln `zz_probe16%` gezählt: je 0).

Did:
- `supabase/migrations/0175_gruppen_tage_setzen.sql` (neu):
  - Funktion `public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)`: `security definer`, `search_path = public`, `volatile`, gibt `jsonb` zurück. Ausführen darf nur `authenticated`, entzogen ist es `public`, `anon` und `service_role`.
  - `gm_write` auf `group_members`: Nur WITH CHECK ist enger. Der Spieler muss zur Mannschaft der Gruppe gehören, `role = 'player'` haben und aktiv sein. USING bleibt Zeichen für Zeichen wie in 0158.
  - Vorprüfung: Fehlen 0158 oder `can_plan_team` in `gm_write`, bricht die Datei ohne Änderung ab. Selbstprüfung danach: Merkmale, Rechte, USING unverändert, WITH CHECK mit Spielerprüfung.
  - Im Kopf stehen Zählabfrage, Reihenfolge, Lesart und das Verhalten gegenüber 0158 (siehe unten, nach den Ketten ergänzt).
- `supabase/rueckweg/0175_rueckweg.sql` (neu): entfernt die Funktion und setzt WITH CHECK von `gm_write` auf den Text von 0158 zurück, mit Selbstprüfung. Er läuft erst nach dem alten Code und **vor dem Rückweg 0158**.
- `scripts/sicherheit/angriffe.mjs`: neuer Abschnitt **16** mit 85 Proben, dazu der Import von `spawn` und die Option `--mutante-gruppen <datei>`. Die Teile:
  - A Katalog
  - B Rechte je Rolle
  - C 32 Ablehnungen, je mit Code und unverändertem Stand
  - D Konflikte
  - E Verhalten: Löschen, Rückgängig, Kette, Woche, Altbestand
  - F Abbruch mitten im Schreiben
  - G Sperre mit zwei Sitzungen
  - H direkter Tabellenweg über `gm_write`
- Einspielen: Ich habe `supabase/` in den Scratch kopiert (`arbeit/supabase/`) und 0173 und 0174 mit `git show task/ath-pz7.7-zeichen-je-einheit:…` dorthin gelegt; im Worktree liegen sie nicht. Dann `scripts/stack-env.sh supabase migration up --workdir <scratch>/arbeit` → „Applying migration 0175_gruppen_tage_setzen.sql… Migrations applied“. Danach habe ich nur Kommentare im Kopf von 0175 und im Rückweg geändert; der Rumpf ist unverändert (md5 der Funktion gleich der eingespielten, siehe 0175-C).
- Für docs, einfügefertig: `fahrplan-einfuegen-0175.md` (Liste mit 6 Stellen), `fahrplan-zeile-0175.txt` (Übersicht), `fahrplan-haken-0175.txt` (Schritt 4), `fahrplan-abschnitt-0175.md` (Abschnitt „0175“ mit 0175-A, -B, -C und Rückweg). Alle liegen im Scratch.

Why:
- **Eine Transaktion statt zwei Aufrufen.** `setMembership` löscht und fügt in zwei Aufrufen ohne Transaktion ein. Ganze Tage alles oder nichts zu schreiben geht über PostgREST nur mit einer Funktion (critical F1).
- **Sperre vor dem Lesen** (critical F2 (5)). `pg_advisory_xact_lock(175, hashtext(team))` steht vor dem Abgleich. Unter READ COMMITTED liest der zweite Aufruf danach den festgeschriebenen Stand des ersten. M3 (Sperre nach dem Abgleich) macht die Sperrprobe rot, M2 (ohne Sperre) ebenso.
- **Abgleich auf alle Felder, die die Funktion schreibt** (Name, Uhrzeit, Dauer, Wochentag, Mitglieder des Kaders), in beiden Richtungen per EXCEPT. Mit Quelltag ist auch „Wie Montag“ auf veralteter Vorlage ein Konflikt.
- **Kader = role `player`, `team_id = p_team`, `active`** (Plan, critical F3). Zeilen außerhalb des Kaders zählen im Abgleich nicht, und die Funktion löscht oder setzt sie nicht. Löscht der Sollstand ihre Gruppe, gehen sie mit; die Zahl steht in `mitgeloescht_ausserhalb`.
- **Kennung aus dem Browser beim Einfügen, kein Upsert.** Rückgängig bringt eine gelöschte Gruppe unter derselben Kennung zurück (critical F6). Eine fremde oder anders-tägige Kennung wird abgelehnt (F4 (1)).
- **Abweichungen vom Plan:**
  1. `gm_write` verlangt zusätzlich `role = 'player'` und `active`. Der Plan nannte nur die Mannschaft; critical F5 schlug „und ist Spieler“ vor. Lesen und Löschen bleiben, wie sie waren.
  2. Dauer, Name und Uhrzeit werden vor dem Schreiben geprüft (`dauer_ungueltig`, `name_ungueltig`, `zeit_ungueltig`). Den Abbruch mitten im Schreiben erzwingt die Probe darum mit einer probe-eigenen Prüfregel (`check … not valid`, zurückgerollt), nicht über eine ungültige Dauer.
  3. Das Ausführrecht ist auch `service_role` ausdrücklich entzogen (dort ist `auth.uid()` null).
  4. Name höchstens 100 Zeichen: ein gewählter Wert, keiner aus dem Plan.
- **Gefunden beim Proben, im Plan nicht vorgesehen:** Nach 0175 brechen ein erneutes 0158 und der Rückweg 0158 ohne Änderung ab. Kopf, Rückweg und Fahrplantexte sagen das jetzt (Evidence, Ketten K3 und K6).

Interface:
- **Aufruf** (Server-Aktion, **Nutzer-Client `createClient`**, nicht `createAdminClient`; mit dem Dienstschlüssel: 42501 permission denied):
  `supabase.rpc("gruppen_tage_setzen", { p_team, p_tage, p_bekannt, p_soll, p_quelltag })`
- **Parameter:**
  - `p_team: uuid`: die Mannschaft.
  - `p_tage: int[]`: die Wochentage, die geschrieben werden, 1..7 (1 = Montag wie `training_groups.weekday`), nicht leer, ohne Doppel.
  - `p_bekannt: Gruppe[]`: der Stand, den der Browser zuletzt kannte. Alle Gruppen der Mannschaft auf `p_tage` **und** auf `p_quelltag`, mit den Mitgliedern, wie geladen. Nicht-Kader-Kennungen darin werden ignoriert, schaden also nicht.
  - `p_soll: Gruppe[]`: der gewünschte Stand der Tage in `p_tage`. Jede Gruppe liegt auf einem dieser Tage. Was fehlt, wird gelöscht; eine neue Gruppe trägt eine im Browser erzeugte UUID.
  - `p_quelltag: int | null` (Vorgabe null): nur für „Wie <Tag>“. Er wird mitgelesen und mitverglichen, aber nicht geschrieben; er darf nicht unter `p_tage` sein.
  - `Gruppe = { id: uuid, name: string, time: "HH:MM" | null, duration_min: number | null, weekday: 1..7, members: uuid[] }`. Genau diese sechs Schlüssel (jeder andere: `format_ungueltig`), `weekday` und `duration_min` als JSON-Zahl, keine Zeichenkette.
- **Rückgabe** (`data`, jsonb, kein Fehler):
  - `{ status: "gespeichert", stand: Gruppe[], mitgeloescht_ausserhalb: number }`
  - `{ status: "konflikt", stand: Gruppe[] }`: nichts geschrieben; `stand` ist der gespeicherte Stand zum Neuzeichnen.
  - `stand` enthält die Gruppen von `p_tage` und `p_quelltag`, wie sie nach dem Aufruf in der Datenbank stehen, `members` nur Kader und sortiert. Geordnet nach weekday, time, name, id. `mitgeloescht_ausserhalb` zählt die Nicht-Kader-Zeilen, die mit gelöschten Gruppen gingen. Rückgängig holt sie nicht zurück.
- **Ablehnungen** (`error`, nichts geschrieben). PostgREST: 42501 → HTTP 403, 22023 → HTTP 400 (Zuordnung nach PostgREST-Konvention, ungeprüft). `error.code`, `error.message` und `error.details`:
  - `42501` „Keine Berechtigung fuer diese Mannschaft.“: nicht Admin und nicht zugeordneter Athletiktrainer (`can_plan_team`), oder `p_team` null.
  - `42501` „permission denied for function gruppen_tage_setzen“: anon oder Dienstschlüssel.
  - `22023`, Meldung `gruppen_tage_setzen: <code>`, Satz in DETAIL:

    | code | DETAIL |
    |---|---|
    | `mannschaft_unbekannt` | Diese Mannschaft gibt es nicht. (nur für Admin erreichbar) |
    | `tage_ungueltig` | Die Wochentage muessen 1 bis 7 sein, ohne Doppel; der Quelltag nicht unter ihnen. |
    | `format_ungueltig` | p_bekannt/p_soll ist keine Liste · Eintrag kein Objekt · fremder Schlüssel · nicht die Form {…} · Mitglied keine Kennung |
    | `gruppe_doppelt` | Eine Gruppe steht in p_bekannt/p_soll doppelt. |
    | `tag_nicht_genannt` | Eine Gruppe liegt auf einem Tag, der nicht geschrieben (oder als Quelltag gelesen) wird. |
    | `spieler_doppelt` | Ein Spieler steht in einer Gruppe doppelt. / Ein Spieler steht an einem Tag in zwei Gruppen. |
    | `gruppe_fremd` | Eine Gruppe gehoert zu einer anderen Mannschaft. |
    | `gruppe_anderer_tag` | Eine bestehende Gruppe liegt auf einem anderen Tag. |
    | `name_ungueltig` | Name leer (nach Trimmen) oder länger als 100 Zeichen. Gilt nur für neue oder geänderte Namen. |
    | `zeit_ungueltig` | Uhrzeit nicht HH:MM (00:00–23:59) und nicht null. Gilt nur für neue oder geänderte Uhrzeiten. |
    | `dauer_ungueltig` | Dauer nicht zwischen 15 und 480 Minuten (null erlaubt). |
    | `spieler_fremd` | Ein zugeteilter Spieler ist kein aktiver Spieler dieser Mannschaft. Ausnahme: Seine Zeile in genau dieser Gruppe steht schon. |

  - Jeder andere Fehler beim Schreiben (z. B. 23514, 23503) kommt unverändert durch. Die ganze Transaktion ist dann zurückgerollt (Probe F).
- **Prüfreihenfolge:** Berechtigung, Mannschaft, Tage, Format, Doppel und Tage, **Sperre**, Abgleich (Konflikt), dann die Prüfungen gegen die Datenbank. Ein veralteter Stand mit zugleich ungültigem Sollstand gibt also `konflikt`, nicht die Ablehnung.
- **Vertrag für den Code (Halb-umgestellt-Gefahr):** Die Spielerliste der Seite muss derselbe Kader sein: `role = 'player'`, `team_id`, **`active = true`**. Die heutige `src/app/admin/groups/page.tsx:61-64` lädt `.eq("role", "player").eq("team_id", selectedTeam)` **ohne** `active`. Ein inaktiver Spieler, den die Seite zeigt und der zugeteilt wird, gibt `spieler_fremd`. Das ist backend/frontend, nicht storage.
- **`gm_write` danach:** Der direkte Tabellenweg schreibt nur Kaderspieler in Gruppen der eigenen Mannschaft. Lesen und Löschen bleiben wie in 0158. `setMembership` (Dienstschlüssel) trifft die Regel nicht.

Evidence:
- **Zählabfrage vorher** (`zaehlabfrage-0175.sql`, wörtlich im Kopf der Migration), lokal vor 0175: `spieler_zwei_gruppen_am_tag` 0, `mitglieder_fremde_mannschaft` 0, `mitglieder_keine_spieler` 0, `mitglieder_inaktiv` 0, `mitglieder_alle` 246, `gruppen_ohne_wochentag` 0, `gruppen_wochentag_ausserhalb` 0, `gruppen_uhrzeit_anders` 0, `gruppen_name_ausserhalb` 0. Über die echte Datenbank sagt das nichts: Vermutung, ich kann sie nicht prüfen; dieselbe Abfrage (0175-A) bestätigt oder widerlegt sie.
- **Live-Probe vor 0175** (`lauf-vor-0175.txt`): exit 1. Abschnitte 0–15 ohne FALSCH/OFFEN, Abschnitt 16 rot (Funktion fehlt, 42883; `gm_write` WITH CHECK ohne Spielerprüfung). Damals brach das Skript in G ab. Danach habe ich G robust gemacht: Kommt Sitzung A nicht an, ist die Probe rot, und das Skript läuft weiter.
- **Live-Probe nach 0175**, `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs` (`lauf-nach-0175.txt`): **exit 0, „OK – 1324 Proben“**. Abschnitt 16 hat 85 Zeilen, 76 „geht“ und 9 „abgewehrt“, gegen jede Rolle:
  - A1 und Admin schreiben.
  - A2, TR, PH, P1, A1 für T2 und A1 mit null erhalten 42501 „Keine Berechtigung“.
  - anon und Dienstschlüssel erhalten 42501 permission denied.
  - Über `gm_write` dürfen A1 und Admin P4 zuteilen. Abgewehrt: P6, TR, P5, die fremde Gruppe GF, Physio, Trainer, Athlet für sich selbst, anon und Update P1→P6.
  - Löschen der Zeile P7 und Lesen von P5/P7 gehen weiter.
- **Mutation** (Erwartung vor der Messung festgelegt: `mutanten/erwartung.md`; erzeugt aus der Migration mit `mutanten/erzeuge.mjs`, jede Ersetzung genau einmal; je Lauf `--mutante-gruppen`, nacheinander). Alle 11 wie erwartet, vor Abschnitt 16 nie rot:
  - M1 ohne `can_plan_team` → 5 rot: A2, TR, PH, P1, A1 für T2. anon und Dienstschlüssel bleiben grün, weil ihnen das Ausführrecht fehlt.
  - M2 ohne Sperre → 1 rot: die Sperrprobe.
  - M3 Sperre nach dem Abgleich → 1 rot: die Sperrprobe.
  - M4 Abgleich ohne Mitglieder → 2 rot: Konflikt „ohne P2“ und „mit P4“. Der erste Lauf stürzte ab, weil die Mutantendatei eine Klammer zu viel hatte (Syntaxfehler, keine Probe rot). Nach der Korrektur des Generators lief sie neu.
  - M5 Abgleich ohne Uhrzeit und Dauer → 3 rot: Konflikt Uhrzeit, Dauer, Dauer leer.
  - M6 Schreibfehler verschluckt → 2 rot: beide Abbruchproben F.
  - M7 ohne `gruppe_fremd` → 1 rot.
  - M8 Kader ohne `active` → 33 rot (Folgefehler wie erwartet, darunter B1 und die P5-Proben).
  - M9 `gm_write` WITH CHECK wie 0158 → 5 rot: Katalog sowie OFFEN bei P6, TR, P5 und P1→P6. P4, Admin, Löschen und Lesen bleiben grün.
  - M10 ohne `gruppe_anderer_tag` → 1 rot.
  - M11 ohne `spieler_fremd` → 6 rot: die 5 Ablehnungen und „Rückgängig mit P5“.
- **Ketten**, jede in einer Transaktion und zurückgerollt (`kette.mjs`; Stand danach mit der Prüfabfrage 0175-C):
  - K1 0175 zweites Mal: läuft, Stand gleich.
  - K9 Rückweg: Funktion weg, `gm_write_prueft_spieler` f.
  - K10 Rückweg zweimal: läuft.
  - K2 Rückweg, Rückweg, 0175: Stand wie vorher.
  - **K3 0158 erneut nach 0175: bricht ab** („0158 abgebrochen: Regeln anders als erwartet: group_members.gm_write …“), nichts geändert.
  - **K6 Rückweg 0158 nach 0175: bricht ab** (gleiche Meldung).
  - K4 Rückweg 0175, 0158, 0175: läuft.
  - K5 Rückweg 0175, Rückweg 0158, 0175: 0175 bricht ab („can_plan_team fehlt (erst 0158)“).
  - K7 Rückweg 0175, Rückweg 0158, 0158, 0175: läuft.
  - K8 0151, Rückweg 0175, 0158, 0175: läuft.
  - K11 0155, K12 Rückweg 0155, K13 Rückweg 0155 mit 0155: 0175 unberührt, `anon_darf` f. Die Meldungen von 0155 zu 33 alten Funktionen in K13 sind dessen eigene, nicht 0175.
  - Nach den Kommentaränderungen K1, K9 und K2 erneut: gleich.
- **Prüfabfrage 0175-C** (`pruefabfrage-0175-c.sql`), lokal nach 0175: `funktion_da` t, `rumpf_wie_repo` t (md5 `6368c0e5b6418dcd2acbb9e04707ec0c`), `authenticated_darf` t, `anon_darf` f, `dienstschluessel_darf` f, `gm_write_prueft_spieler` t. Die Zeile 0175 der Strukturabfrage Schritt 1 lokal: true.
- `node scripts/check.mjs migrations`: **ROT, 1 von 540**, nur „0175_gruppen_tage_setzen.sql steht weder in der Marke „auf main“ noch in der Übersicht“. Die Fahrplanzeile gehört dem docs-Durchgang. Mit der Fahrplan-Kopie samt Zeile und Haken: `FAHRPLAN=…/fahrplan-mit-0175.md node scripts/test-migrations.mjs` → „OK – 540 Pruefungen gruen (173 Migrationen)“.
- `node --check scripts/sicherheit/angriffe.mjs`: ok.
- **Nicht gelaufen:** der volle `node scripts/check.mjs` (laut Brief), `scripts/datenschutz/pruefe.mjs` (keine Gesundheitstabelle berührt), `explain`/Laufzeit der Funktion, `next build`.
- **Hinweis zu CI:** Abschnitt 16 G schreibt kurz fest. Sitzung A legt als Demo-Athletiktrainer `at` eine leere Gruppe an einem freien Wochentag seiner Mannschaft an; die Probe räumt sie davor und danach weg. Es ist die einzige festschreibende Probe. Ein Lauf dauerte hier 2 bis 4 Minuten (gemessen 118 bis 259 s je Lauf, belastete Maschine).

Questions raised:
- Keine an den Lead gestellt (die Datenbank hat er ungefragt freigegeben).
- **Für Plan und Backend:** Der Kader verlangt `active`. Die heutige Gruppen-Seite lädt ohne `active` (siehe Interface). Der neue Lader muss denselben Kader laden, sonst trifft ein angezeigter Inaktiver `spieler_fremd`.
- **Für den Fahrplan:** Die neue Abhängigkeit „nach 0175 nie 0158 allein erneut, Rückweg 0175 vor Rückweg 0158“ ändert die Absätze zu 0151/0158 in 2.1 und 2.5 und die Paare in 2.6. Alles steht einfügefertig in `fahrplan-einfuegen-0175.md`.
- Datenschutz: keine Gesundheitsdaten berührt (Gruppen und Mitglieder). Die Funktion gibt nur Gruppen und Kennungen des Kaders zurück, die der Athletiktrainer ohnehin liest.

Blockers: none.

Tracker (Vorschläge, nichts geschrieben):
- Möglicher Befund (h): `docs/grosses-update.md` Abschnitt 2 nennt „33 Migrationen“ und „Die 32 kommen …“; die beiden Zahlen widersprechen sich schon heute.
- Möglicher Merge-Konflikt: `scripts/sicherheit/angriffe.mjs` bekommt hier Abschnitt 16 vor der Schlusszeile. Fügt ein anderer Branch (z. B. ath-pz7.7) dort ebenfalls einen Abschnitt an, muss jemand die Nummer abstimmen.

Reste im Scratch (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7-12-gruppen/storage/`): `q.mjs`, `kette.mjs`, `zaehlabfrage-0175.sql`, `pruefabfrage-0175-c.sql`, `lauf-vor-0175.txt`, `lauf-nach-0175.txt`, `mutanten/` (Erwartung, Generator, 11 SQL-Dateien, 11 Ausgaben, 2 Zusammenfassungen), `arbeit/supabase/` (Kopie mit 0173/0174 zum Einspielen), `fahrplan-*.{md,txt,mjs}`. Im Worktree nichts außer den drei Dateien oben; nichts läuft mehr.

Blocked tool calls:
- `grep -n "Abschnitt|…" scripts/sicherheit/angriffe.mjs` (Bash) → its output held a credential (connection URL with a password, lokaler Stack, Zeile 21 von angriffe.mjs) → not repeated.
- `Read scripts/sicherheit/angriffe.mjs` (offset 20, limit 10) → its output held a credential (connection URL with a password, lokaler Stack) → not repeated.
- 6 × `Edit scripts/sicherheit/angriffe.mjs` (Import, Abschnitt 16, zwei Aufräum-Edits, zwei Edits für die Robustheit von G) → their output held a credential (connection URL with a password, lokaler Stack) → not repeated.
- Danach erreichte ich die Datenbank nur noch über den Scratch-Helfer `q.mjs` bzw. `kette.mjs`, die die Verbindung aus angriffe.mjs lesen, ohne sie zu drucken. Sonst wurde nichts abgewiesen.

## Backend report — ath-pz7.12 (Durchgang 2: Aktion und Lader auf 0175)

Did:
1. **Reine Hilfen `src/lib/gruppen/schreiben.ts`** (neu, ohne Datenbank und React):
   - `RpcGruppe` (Z. 39), `alsRpcGruppe` / `ausRpcGruppe` (Z. 49/61): `Gruppe` der Seite ↔ genau die sechs Schlüssel von 0175 (`id, name, time, duration_min, weekday, members`).
   - `gruppenDerTage` (Z. 77), `gleicherStand` (Z. 86): Stand eines Tages, Vergleich ohne Reihenfolge (wie das EXCEPT in 0175).
   - `leseTageEingabe` (Z. 171): prüft den HTTP-Körper der Aktion auf die **Form** `{team, tage, quelltag?, bekannt, soll}`. Geprüft werden genaue Schlüssel, UUIDs, ganze Zahlen, `time` Text oder null, `durationMin` ganze Zahl oder null, Obergrenzen (200 Gruppen, 500 Mitglieder, 1 000 Zeichen). Die **Regeln** (Tag 1..7, Dauer 15–480, HH:MM, Doppel, Mannschaft) prüft 0175 selbst, damit es keine zweite Antwort gibt.
   - `deuteRpcAntwort` (Z. 330): Antwort der RPC → `GruppenErgebnis` (Z. 231), eine von vier Arten, jede mit `ok` und `message`:
     - `gespeichert`: mit `stand` und `mitgeloeschtAusserhalb`. Bei > 0 kommen ein Satz und `hinweis` dazu.
     - `konflikt`: mit `stand`.
     - `abgelehnt`: mit `code`.
     - `unbekannt`.
     Wie die Antwort gedeutet wird:
     - Ohne Antwort zählt `ohneAntwort` aus `lib/actionGuard`, nicht nachgebaut. Dazu jeder Fehler ohne Code: unbekannt.
     - `42501` → `berechtigung`.
     - `22023` mit `gruppen_tage_setzen: <code>` → dieser Code.
     - Jeder andere Code → `fehler` mit dem Code im Satz, nie mit der Meldung.
     - Eine Antwort ohne verständliche Form → unbekannt.
   - `ablehnungsSatz` (Z. 247): ein deutscher Satz je Code. `berechtigung`, `mannschaft_unbekannt` und `gruppe_fremd` nehmen `PLAN_ABSAGE` (lib/auth/teamZugang), sonst sagt jeder Satz „Nicht gespeichert: …“. `KONFLIKT_SATZ`, `UNBEKANNT_SATZ` (sagt nie „nicht gespeichert“), `mitgeloeschtSatz`.
   - `gruppenAntwort` (Z. 370): die Seite liest damit die Antwort der Aktion. `undefined` (Sitzung abgelaufen, ath-qlq) oder eine Form ohne passende `art` → `unbekannt` mit `ERGEBNIS_UNBEKANNT` aus lib/aktionsAntwort.
   - `DAUER_MIN_MINUTEN` 15, `DAUER_MAX_MINUTEN` 480, `NAME_MAX_ZEICHEN` 100: nur für Sätze und Eingabefelder. Entscheiden tun 0097 und 0175.
2. **Server-Kern `src/lib/gruppen/schreibenServer.ts`** `setzeTage(sb, profil, roh)` (Z. 46), in dieser Reihenfolge:
   - Form prüfen.
   - Nur der Athletiktrainer liest `staff_teams` über den **hereingereichten Client**. Lesefehler oder Wurf → `lesefehler`, nichts geschrieben. `staffTeamIds` verwirft Fehler, deshalb eine eigene Abfrage.
   - `darfTeamPlanen` (dieselbe Antwort wie `can_plan_team`).
   - **ein** `sb.rpc("gruppen_tage_setzen", {p_team, p_tage, p_bekannt, p_soll, p_quelltag})`.
   - Wirft nie; ein Wurf aus dem Aufruf → `unbekannt`.
3. **Aktion** `setzeGruppenTage(eingabe: unknown)` in `src/app/admin/groups/actions.ts:30`:
   - `guard` aus lib/actionGuard, `requireUser`, `setzeTage(createClient(), …)`. **Nie** `createAdminClient`.
   - Wer nicht planen darf, bekommt einen Satz statt einer Umleitung, wie `lib/tracker/schreibrecht`.
   - Nach `gespeichert`, `konflikt` und `unbekannt` gibt es `revalidatePath("/admin/groups")` und `("/admin/live")`. Bei `abgelehnt` nicht, denn dann ist nichts geschrieben.
   - Profil nicht lesbar (`SchrittFehler`, `unbekannt=false`) → `lesefehler`. Jeder andere Wurf → `unbekannt`. Umleitungen fliegen weiter.
4. **Lader `src/lib/gruppen/laden.ts`** `ladeGruppenSeite(supabase, profil, wunsch, jetzt?)` (Z. 252), mit dem reinen Teil `baueGruppenSeite` (Z. 129). Was er liefert:
   - **Mannschaften** = `staffTeams` (lib/data/teams), gefiltert mit `darfTeamPlanen`, alphabetisch, mit Vereinsname.
   - `?team=` gilt nur, wenn es unter diesen Mannschaften ist; sonst die erste.
   - **Kader** = `profiles` mit `team_id`, `role = 'player'`, `active = true`, genau wie bei 0175. Feld `verletzt` über `istVerletzt`.
   - **Gruppen** mit Wochentag 1..7, Mitglieder eingebettet (`group_members(player_id)`) und **auf den Kader beschränkt**, wie 0175 `stand` liefert. `ausserhalbKader` zählt die weggelassenen Zeilen, `ohneWochentag` die nicht gezeigten Gruppen (auch Wochentage außerhalb 1..7).
   - Lesefehler je Teil: `{geladen:false, satz}` mit `MANNSCHAFTEN_NICHT_LESBAR`, `GRUPPEN_NICHT_GELADEN` (neu) und `KADER_NICHT_LESBAR` (lib/cockpit). Nie eine leere Liste.
   - `bearbeitbar` nur, wenn Gruppen **und** Kader geladen sind.
   - Gruppen und Kader über `selectAll` (blättert, nach id sortiert).
   - Mit erlaubtem `?team=` liest eine Runde Mannschaften, Gruppen und Kader zugleich (vorab gelesen, verworfen, wenn nicht erlaubt; gelesen mit der Sitzung, also nur, was die Zeilenrechte zeigen). Sonst zwei Runden.
   - `heute` = `heuteBerlin()`, `wochentag` = `weekdayOf(heute)`.
5. **Warteschlange `src/lib/gruppen/warteschlange.ts`** (rein): Zustand `GruppenZustand` mit den Übergängen `startZustand`, `aendere`, `rueckgaengig`, `kannRueckgaengig`, `starte`, `alsEingabe`, `beantwortet`, `neuGeladen` und dem Satz `STAND_ABWEICHEND`. Die Regeln des Plans, wie sie eingebaut sind:
   - „bekannt = Soll des vorigen“: `bekannt` ist die Anzeige.
   - Nur **ein** Schreiben ist unterwegs.
   - Neuladen bei Ausstehendem → nichts.
   - Fehlschlag → Rest verfällt, Sprung auf `gespeichert`, Verlauf leer, `neuLesen`.
   - Rückgängig: bekannt = `nachher` des Schritts, soll = `vorher`, ohne Quelltag.
   - Fremder Stand (Konflikt, Neuladen mit anderem Inhalt, `stand` ≠ Soll) → Verlauf leer.
6. **Ladezeit-Budget**: `node scripts/test-ladezeit.mjs --budget` geschrieben. Der Diff hatte **mehr** als `/admin/live`, siehe Evidence. Behalten ist nur `/admin/live` `ohneRiegel` 10 → 9.
7. **Testskript `scripts/test-gruppen-schreiben.mjs`** (neu): Teile A–E und **23 eingebaute Gegenproben**, siehe Evidence.
8. **Alte Aktionen** `createGroup`, `updateGroup`, `deleteGroup`, `setMembership`: unverändert, noch gerufen von `src/components/groups/GroupsManager.tsx:10-13, 158, 190, 202, 224, 237, 282`. **Offen für frontend**: mit `GroupsManager` entfernen. `setMembership` schreibt mit dem Dienstschlüssel, also an 0175 und `gm_write` vorbei. Erst die neue Seite beendet das.

Why:
- Aktion als dünne Hülle, Kern in `lib/`: Die Testskripte kompilieren kein JSX. So lassen sich Rolle, Mannschaft, Lesefehler und jeder Code ohne Next prüfen, und die Aktion selbst mit Attrappe (`createAdminClient` wirft dort).
- `requireUser` statt `requireManagerWrite`: Eine Umleitung mitten in schnellem Tippen käme bei der Seite als `undefined` an, also „Ergebnis unbekannt“, obwohl sicher nichts geschrieben ist. Rolle und Mannschaft prüft `darfTeamPlanen`.
  - Der **Admin** darf schreiben wie in 0175 (`can_plan_team`) und wie die alten Aktionen (`requireManagerWrite`). Die Seite hält ihn mit `requireManagerWriteNonAdmin` fern.
- Eine erste Fassung hatte vor `darfTeamPlanen` noch eine eigene Rollenzeile. Die Gegenprobe zeigte, dass sie nichts ändert (dieselbe Antwort ohne Abfrage); gestrichen, die Regel steht nur in `darfTeamPlanen`.
- `ohneAntwort` zuerst, dann „ohne Code → unbekannt“. Ein Code heißt, PostgREST oder Postgres hat geantwortet und die Transaktion ist zurückgerollt (storage, Probe F). Darum ist das „nicht gespeichert“ mit Code; bei PGRST003 mit 504 ist das dieselbe Regel wie in actionGuard.
- Mitglieder auf den Kader beschränkt: 0175 gibt in `stand` nur Kader zurück. Sonst wiche die erste Antwort von der Anzeige ab und leerte jedes Mal den Verlauf. Zeilen Gewechselter oder Inaktiver bleiben in der Datenbank unberührt, 0175 fasst sie nicht an.
- Mitglieder eingebettet statt eigener Abfrage: spart die vierte Runde der alten Seite. Je Gruppe sind es höchstens Kader plus Altbestand.
- Vorab-Lesen bei `?team=`: Die Seite wird fast immer mit `?team=` aus der Leiste geöffnet. Was nicht erlaubt ist, wird verworfen.
- Verlauf leer nach jedem Fehlschlag, auch nach einer Ablehnung: Die Schritte setzen Stände voraus, die nicht gespeichert wurden; ein Rückgängig darauf liefe in einen Konflikt. Folge: Eine Ablehnung (etwa ein leerer Name, den frontend nicht abfängt) leert das Rückgängig. Das ist bewusst die einfache, sichere Fassung.

**Runden `/admin/groups`** (gezählt mit `scripts/ladezeit/zaehle.mjs → analysiereSeite`; das Hilfsskript liegt im Scratch, `zaehle-gruppen.mjs`):
- Heute: **5 Runden, 7 Abfragen, 6 ohne Riegel.**
- Eine gedachte Seite, die nur `requireManagerWriteNonAdmin` und `ladeGruppenSeite` ruft: **2 Runden, 6 Abfragen, 1 ohne Riegel.** Die eine ist die `staff_teams`-Abfrage in `staffTeams`.
- Zur Laufzeit nach der Anmeldung: 1 Runde mit erlaubtem `?team=`, sonst 2.
- Das Budget von `/admin/groups` habe ich nicht angefasst, denn die Seite ändert frontend. Danach ist die Ratsche rot mit „besser“, und das Budget wird nachgezogen.

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exitcode 0 (am Endstand, nach der Umbenennung unten).
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte (30.2 s)`, am Endstand.
- `node scripts/check.mjs ladezeit`: `GRUEN – tsc und 1 Testskripte (5.0 s)`.
- `node scripts/test-gruppen-schreiben.mjs`: `OK – 225 Pruefungen gruen (23 Gegenproben rot wie erwartet)`. Die Zahl ist kein Beleg; die Gegenproben sind es.
- Die Pruefungen nach Auftrag:
  - **falsche Rolle**: B trainer, physio, player, jeweils ohne Lesen und Schreiben; C Trainer ohne Neuladen.
  - **fremde Mannschaft**: B T3; dazu eigene `team_id` ohne `staff_teams` (planen nein).
  - **veralteter Stand**: B konflikt; E zwei Tabs gegen eine Nachbildung von 0175, siehe unten.
  - **jeder Ablehnungscode** (12 von 0175, dazu `berechtigung`, `lesefehler`, `eingabe`, `fehler`): A und B. Kein Satz enthält `gruppen_tage_setzen`, den DETAIL-Text oder `_`.
  - **keine Antwort**: `code ""`, 502 ohne Code, Fehler ohne Code, Status 503 am Fehler, `AuthRetryableFetchError`, Wurf aus `rpc`. Jedes Mal `unbekannt`, nie „Nicht gespeichert“.
  - **kaputte Eingabe**: 21 Formen.
  - **Lesefehler des Laders**: Mannschaften, Gruppen (Fehler und Wurf) und Kader, je mit Satz, nie leer.
  - **Inaktiver nicht im Kader**: dazu die Filterliste der Abfrage `[team_id, role=player, active=true]`.
  - **1 200 Spieler** ohne Schnitt; die Attrappe kappt ohne `range` bei 1 000 wie PostgREST.
  - **Wellen**: mit `?team=` alle Abfragen in Welle 0, ohne `?team=` zwei Wellen.
  - **Warteschlange mit Rückgängig**: Regeln 1–5 einzeln.
  - **Simulation**: 300 gesäte Läufe mit je 25 zufälligen Aktionen: Tippen, Tag zufällig, neue Gruppe, Gruppe löschen, „Wie Tag“, Rückgängig. Antworten kommen verspätet, der Weg ist Warteschlange → `setzeGruppenTage` (echte Datei) → Nachbildung 0175. Ergebnisse:
    - 0 Konflikte im eigenen Tab
    - 0 Ablehnungen
    - Anzeige = Datenbank
    - niemand an einem Tag doppelt
    - nach „alles Rückgängig“ wieder der Anfangsstand
  - **zwei Tabs**: B trifft den Stand von A nicht und bekommt einen Konflikt. Danach zeigt B den Stand von A, Rückgängig ist leer, B speichert dann normal. Rückgängig in A nach der Änderung von B gibt einen Konflikt, die Änderung von B bleibt (device-Schritt 8 als Regel).
- **Gegenproben** (Teil G, im Skript; je eine Ersetzung im echten Quelltext, je Lauf nacheinander; steht der Text nicht genau einmal da, ist das selbst rot). Alle 23 wurden rot an der genannten Prüfung (`ZEIGE=1` zeigt die Listen):
  - Aufruf mit Dienstschlüssel → „C gespeichert über die Sitzung des Nutzers“.
  - `darfTeamPlanen` entfernt → „B fremde Mannschaft“, „B eigene team_id ohne staff_teams“ und die drei Rollen.
  - `staff_teams` auch für andere Rollen gelesen → „B trainer/physio/player … liest nichts“.
  - Lesefehler `staff_teams` als leere Liste (wie `staffTeamIds`) → „B staff_teams Lesefehler“.
  - Eingabe ungeprüft → „B kaputte Eingabe“.
  - Fremder Schlüssel in einer Gruppe durchgelassen → „A eingabe kaputt: Gruppe fremder Schluessel“.
  - `ohneAntwort` entfernt → „A Status 503 am Fehler“, „A auth-js ohne Antwort“.
  - „ohne Code → unbekannt“ entfernt → „A Fehler ohne Code, 400“.
  - 42501 nicht erkannt → beide 42501-Prüfungen.
  - Roher Text im Satz → „A 23514 … ohne rohen Text“, „A 22023 unbekannter Code“.
  - `gruppenAntwort` nimmt jede Form → „A Antwort der Aktion undefined“.
  - Kader ohne `active` → 5 D-Prüfungen.
  - Mitglieder nicht auf den Kader beschränkt → 2 D-Prüfungen.
  - Lesefehler der Gruppen als `[]` → „D Gruppen nicht lesbar: nicht geladen, nie leer“ und 2 weitere.
  - Kader ohne Blättern (rohe Abfrage) → „D 1 200 Spieler“.
  - `?team=` nicht vorab gelesen → „D mit ?team=: alles in einer Welle“.
  - `?team=` nicht geprüft → „D fremde Mannschaft in ?team=“.
  - Regel 1 mit `gespeichert` statt Anzeige → Regel-1-Prüfungen und die Simulation (Konflikte im eigenen Tab).
  - Regel 4 mit `vorher` als bekannt → Rückgängig-Prüfungen und die Simulation.
  - Verlauf bleibt nach einem Fehlschlag → 6 E-Prüfungen, darunter „B nach Konflikt ohne Rückgängig“.
  - Regel 2: Neuladen setzt zurück → „E Neuladen während ausstehend“ und die Simulation.
  - Zwei Schreiben gleichzeitig → „E nur eines unterwegs“.
  - Folgende Schreiben verfallen nicht → „E Fehlschlag: das dritte verfällt …“.
- **Erster voller Lauf** am vorletzten Stand: `ROT – 2 von 163 Pruefungen fehlgeschlagen (936.0 s)`.
  - `test-migrations`: 0175 fehlt im Fahrplan, erwartet laut Brief; die Zeile schreibt docs.
  - `test-heute-berlin`: „src/lib/gruppen/laden.ts: Vorgabe = new Date() 1× (erlaubt 0)“. Mein Parameter `jetzt: Date = new Date()` war die alte Form von „heute“. Jetzt heißt er `jetzt?: Date`, und `heuteBerlin(jetzt)` setzt die Uhr selbst. Danach `node scripts/check.mjs heute`: `GRUEN – tsc und 2 Testskripte (21.2 s)`, `check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte (30.2 s)`.
- **Unterwegs gefunden, beides behoben:**
  - Die erste Fassung der Prüfung „Neuladen während ausstehend“ lud denselben Stand und konnte nicht rot werden: Die Gegenprobe war nur in der Simulation rot. Jetzt lädt sie einen anderen Stand.
  - Die Gegenprobe zur Rollenzeile zeigte, dass die Zeile überflüssig war (siehe Why).
- **Budget-Diff**: Der Lauf mit `--budget` änderte außer `/admin/live` (`ohneRiegel` 10 → 9) auch `abfragen` bei `/change-password` (5 → 0), `/consent` (1 → 0), `/consent/physio` (2 → 0), `/nickname` (3 → 0) und die Summe (756/321 → 745/318). `abfragen` prüft die Ratsche nicht; die Abweichung stammt aus früheren Aufgaben (zuletzt ath-0qsa/ath-03c an diesen Seiten). Ich habe sie mit Edit zurückgenommen. `git diff scripts/ladezeit/budget.json` zeigt jetzt nur `/admin/live` `"ohneRiegel": 10` → `9`. Danach `check.mjs ladezeit` grün (oben).
- Voller Lauf `node scripts/check.mjs -q` am Endstand: `ROT – 1 von 163 Pruefungen fehlgeschlagen (606.5 s)`, Exitcode 1. Rot ist **nur** `test-migrations` mit „0175_gruppen_tage_setzen.sql steht weder in der Marke „auf main“ noch in der Übersicht“. Das erwartet der Brief; die Fahrplanzeile schreibt docs.
- Leser und Aufrufer mechanisch gesucht (`grep -rn "createGroup|updateGroup|deleteGroup|setMembership|setzeGruppenTage|lib/gruppen/" src`): Die neue Aktion ruft noch niemand. Die alten ruft nur `GroupsManager`. `lib/gruppen/regeln` liest außer den neuen Modulen nur `lib/briefing/load`. Den Typnamen `GruppenZeile` gab es schon in `regeln.ts` (Briefing); meiner heißt darum `GruppenLeseZeile`.
- **Nicht geprüft:**
  - kein Lauf gegen die lokale Datenbank, laut Brief. Ob 0175 genau so antwortet, wie `deuteRpcAntwort` annimmt (Codes, `status`, Form von `stand`), stützt sich auf den Storage-Bericht und dessen Proben. Die Nachbildung im Test bildet nur Abgleich und Schreiben nach.
  - ob die Einbettung `group_members(player_id)` und `teams(id, name, clubs(name))` unter den Zeilenrechten des Athletiktrainers ankommt.
  - `next build`.
  - Ob die Seite die Warteschlange richtig anschließt: frontend und device.

Schnittstelle für frontend:
- **Laden** (Server-Komponente):
  ```ts
  const me = await requireManagerWriteNonAdmin();
  const seite = await ladeGruppenSeite(createClient(), me, searchParams.team);
  ```
  Das sind zwei Runden statt fünf. `seite: GruppenSeite`:
  - `heute`, `wochentag`: die Seite öffnet an `wochentag`.
  - `mannschaften: Teil<MannschaftWahl[]>`, `teamId` (`""` = keine).
  - `gruppen: Teil<Gruppe[]> | null`, `kader: Teil<KaderSpieler[]> | null`; `null` heißt keine Mannschaft.
  - `ohneWochentag: number | null`: Gruppen ohne Wochentag, nicht gezeigt; > 0 → ein Satz.
  - `ausserhalbKader: number | null`: Zuteilungen Gewechselter oder Inaktiver, nicht gezeigt.
  - `bearbeitbar`: ohne `true` kein Antippen, Zufall oder Löschen.
  - `Teil` = `{geladen:true, wert}` oder `{geladen:false, satz}`; den `satz` anzeigen, nie „keine Gruppen“.
  - `KaderSpieler` = `{id, name, position, status, verletzt}`. Er passt direkt als `spieler` in `verteileTag` und `verteileWoche`; `verletzt` für die Anzeige, ohne eigene Regel.
  - Nur die Felder an die Client-Komponente geben, die sie liest (Skill ladezeit §4).
- **Zustand** (Client, z. B. `useState`):
  ```ts
  z = startZustand(teamId, gruppen.wert)
  ```
  Angezeigt wird `z.anzeige`.
  - Jede Bedienung: `z = aendere(z, { tage: [tag], neu })`. `neu` ist das Ergebnis der Regeln aus `lib/gruppen/regeln`: `tippeSpieler`, `verteileTag`, `neueGruppe` dazugefügt, Gruppe herausgefiltert, umbenannt (Name, Uhrzeit, Dauer geändert).
  - „Woche zufällig“: `tage: [1..7]` (oder `neuVerteilt`), `neu: verteileWoche(...).gruppen`.
  - „Wie Montag“: `aendere(z, { tage: [ziel], neu: wieTag({...}), quelltag: 1 })`.
  - Rückgängig: `z = rueckgaengig(z)`; den Knopf mit `kannRueckgaengig(z)` steuern.
- **Senden** (ein Effekt, der läuft, wenn `z` sich ändert):
  ```ts
  const s = starte(z);
  if (s) {
    setZ(s.zustand);
    const r = gruppenAntwort(await setzeGruppenTage(alsEingabe(s.schreiben)).catch(() => undefined));
    setZ((z) => beantwortet(z, s.schreiben.nr, r));
  }
  ```
  - Funktionale Updates verwenden: Die Antwort kommt, während schon weitergetippt wird.
  - Ein Wurf (Netz weg) ist `undefined`, daraus macht `gruppenAntwort` „Ergebnis unbekannt“.
- **Neue Props** (nach `revalidatePath` oder `router.refresh()`): `z = neuGeladen(z, gruppen.wert)`. Sie ändern nichts, solange etwas aussteht.
- **Danach anzeigen**:
  - `z.satz` (≠ null): Fehlschlag oder Hinweis. `gespeichert` mit `mitgeloeschtAusserhalb` > 0 hat einen Satz; `STAND_ABWEICHEND` gibt es auch.
  - `z.neuLesen`: einmal `router.refresh()` rufen.
- **Neue sichtbare Sätze**, vorher anzusagen (design-system); Wortlaut entscheidet der Lead, er steht nur in `lib/gruppen`:
  - `KONFLIKT_SATZ`, `UNBEKANNT_SATZ`, `STAND_ABWEICHEND`, `GRUPPEN_NICHT_GELADEN`.
  - `mitgeloeschtSatz(n)`.
  - die Sätze von `ablehnungsSatz` je Code.
  - einen Satz für `ohneWochentag` muss frontend selbst formulieren; im Lader steht keiner.
- **Grenzen für Eingabefelder**: `DAUER_MIN_MINUTEN`, `DAUER_MAX_MINUTEN`, `NAME_MAX_ZEICHEN` aus `lib/gruppen/schreiben`. Frontend fängt leere Namen vorher ab; sonst leert eine Ablehnung den Verlauf.
- **Neue Gruppen** brauchen eine Kennung aus dem Browser: `crypto.randomUUID()`, als `id` an `neueGruppe` und `wieTag.neueId`.
- **Alte Aktionen** `createGroup`, `updateGroup`, `deleteGroup` und `setMembership` gehen mit `GroupsManager`. Danach `grep` auf ihre Namen: 0 Treffer.

**Zeilen für `ARCHITEKTUR.md`** (für docs, einfügbar):

```
| **Wie schreibt die Seite Gruppen ganze Tage, und was heißt die Antwort?** (ath-pz7.12) | `lib/gruppen/schreiben` (rein) — `leseTageEingabe` (nur die Form des HTTP-Körpers; die Regeln prüft 0175), `alsRpcGruppe`/`ausRpcGruppe` (genau die sechs Schlüssel von 0175), `deuteRpcAntwort` (gespeichert / konflikt / abgelehnt mit Satz je Code / unbekannt; ohne Antwort über `lib/actionGuard.ohneAntwort`, nie roher Datenbanktext), `gruppenAntwort` (fehlende Antwort = unbekannt, wie `lib/aktionsAntwort`). **Server:** `lib/gruppen/schreibenServer.setzeTage` (Form, `darfTeamPlanen`, `staff_teams` mit Lesefehler, ein Aufruf `gruppen_tage_setzen` mit der Sitzung, nie dem Dienstschlüssel), Aktion `app/admin/groups/actions.setzeGruppenTage`. Prüfung: `scripts/test-gruppen-schreiben.mjs` (mit Gegenproben). **Wovon es sich unterscheidet:** Was gilt (Tag, Dauer, Uhrzeit, eine Gruppe je Spieler und Tag, Mannschaft, Konflikt), entscheidet 0175 (storage). |
| **In welcher Reihenfolge schickt die Seite Gruppen ihre Änderungen, was nimmt Rückgängig zurück, wann gilt ein fremder Stand?** (ath-pz7.12) | `lib/gruppen/warteschlange` (rein) — bekannt = Anzeige (Soll des vorigen Schreibens), ein Schreiben zur Zeit, Neuladen ändert nichts, solange etwas aussteht, Fehlschlag: Rest verfällt, Sprung auf den gespeicherten Stand, Verlauf leer; Rückgängig schickt als bekannt, was der Schritt schrieb; fremder Stand leert den Verlauf. Prüfung: `test-gruppen-schreiben.mjs` (Simulation gegen eine Nachbildung von 0175, zwei Tabs). |
| **Was lädt die Seite Gruppen (/admin/groups)?** (ath-pz7.12) | `lib/gruppen/laden.ladeGruppenSeite` — Mannschaften über `staffTeams` und `darfTeamPlanen`, `?team=` nur aus diesen; Kader = 0175 (`role = player`, `team_id`, `active`), Mitglieder auf den Kader beschränkt (`ausserhalbKader` gezählt), Gruppen ohne Wochentag nicht gezeigt (`ohneWochentag` gezählt), Lesefehler je Teil als Satz, `selectAll`; heute = `heuteBerlin`. Mit `?team=` eine Runde. |
```

Questions raised:
- Keine an den Lead gestellt.
- Eine Lebendprobe der Aktion als angemeldeter Demo-Athletiktrainer gegen den lokalen Stack habe ich **nicht** gemacht: Der Stack war laut Brief belegt, und eine Anfrage hätte ich erst am Ende stellen sollen. Empfehlung: einmal laufen lassen, sobald frontend die Seite gebaut hat, im device-Durchgang (Schritte 2, 8, 9, 10).
- Datenschutz: Der Lader liest `injury_status` (Status verletzt/fit) für den Kader der eigenen Mannschaft, wie die alte Seite es nicht tat. Der Plan nennt den Status ausdrücklich, und der Athletiktrainer sieht ihn ohnehin im Kader. Nur `verletzt` und `status` gehen an die Seite, keine weiteren Gesundheitsdaten. Den Lead bitte ich, das critical zu zeigen.

Findings (für den Lead, als Befund-Beads vorgeschlagen; nicht behoben, nicht im Auftrag):
- `scripts/ladezeit/budget.json`: `abfragen` stimmt bei 4 Seiten und in der Summe nicht mehr mit dem Werkzeug überein (Zahlen oben). Die Ratsche prüft `abfragen` nicht, also fällt es niemandem auf. Klasse h. Grund: kein Nutzer erreicht es; es geht nur um die Aussagekraft des Budgets. Größe S. Gruppe ladezeit.
- `src/lib/data/teams.ts:206` `staffTeamIds` verwirft den Lesefehler und gibt `[]` zurück. Darauf bauende Aktionen (etwa `lib/tracker/schreibrecht`) melden dann „gehört nicht zu deinem Betreuungsbereich“ statt „nicht prüfbar“ (Satz 2). Klasse h. Grund: Es wird nichts erlaubt, was verboten ist, nur der Satz ist falsch. Größe S.

Blockers: none.

Blocked tool calls: none. Zwei Hinweise:
- `sed -i '' 's/\bGruppenZeile\b/…/'` ersetzte unter BSD-sed nichts (kein `\b`); danach ohne `\b` wiederholt. Keine Sperre.
- Den ersten vollen `check.mjs -q` habe ich nach dem Start selbst angehalten (TaskStop, eigener Prozess), weil ich danach noch umbenannt habe. Danach lief er zweimal: einmal am vorletzten Stand (rot, siehe Evidence) und einmal am Endstand.

Leftovers:
- Im Worktree nur meine Dateien:
  - `scripts/test-gruppen-schreiben.mjs` (neu)
  - `src/lib/gruppen/{schreiben,schreibenServer,warteschlange,laden}.ts` (neu)
  - `src/app/admin/groups/actions.ts` (+ `setzeGruppenTage`)
  - `scripts/ladezeit/budget.json` (eine Zeile)
- Im Scratch: `zaehle-gruppen.mjs` (Zählung der Runden, nur lesend) und dieser Bericht.
- Nichts läuft mehr. Nichts committet.
