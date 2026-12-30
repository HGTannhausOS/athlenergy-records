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
- frontend: Durchgang 3: die neue Seite Gruppen · dispatch ctx_75fa82941044 · derselbe Worktree → fertig (99241da), Build grün; U21-Gruppen zurückgesetzt, gleich der Sicherung (15 Gruppen, 246 Mitglieder)
- critical: Diff, Runde 1, an 99241da · dispatch ctx_32ff80e295fc · worktree ath-pz7-12-diff-r1 → **concerns** (1× a, 5× h)
- backend: Durchgang 3: Befunde 2, 3, 5 · dispatch ctx_6c4f135e9447 · worktree ath-pz7-12-gruppen → fertig (4cb18fa)
- frontend: Durchgang 4: Befunde 1 (a), 2, 4, 5, 6 · dispatch ctx_3bfb9226dd38 · derselbe Worktree, Port 3112 → fertig (0038cb9), Build grün; U21 zurückgesetzt
- frontend: Durchgang 5: Rest von Befund 1 („Zurück“, ⌘K) · dispatch ctx_88d0a7474c70 · derselbe Worktree → fertig (4720d33), Build grün; U21 zurückgesetzt
- backend: Durchgang 4: `leereRest` mit Test (Frage von frontend 5) · dispatch ctx_25ec79157a51 · derselbe Worktree → fertig (bb84251), check gruppen grün
- critical: Diff, Runde 2, 99241da..4720d33 · dispatch ctx_bd3e4708aeae · worktree ath-pz7-12-diff-r1 → **pass**, 6× h → kleiner Durchgang frontend 6 nach dem Gerätetest. Bericht: evidence/ath-pz7.12/critical-diff-2.md
- docs: Durchgang 1 (parallel zu Runde 2) · dispatch ctx_4b897723b380 · worktree ath-pz7-12-gruppen → fertig (a4db94e)
- device: Runde 1, an a4db94e, Port 3112 · dispatch ctx_b8e4810eeacd · worktree ath-pz7-12-gruppen → 16 von 17 wie erwartet, 14b **mismatch** (Lead, siehe unten); Daten zurückgesetzt (Mats Busch ohne Position, danach zurück)
- backend: Durchgang 5, Art des Endes von `leereRest`, Kommentare · dispatch ctx_de69c54e6a8d · worktree ath-pz7-12-gruppen → fertig, vom Lead am Diff geprüft
- frontend: Durchgang 6, fünf h-Befunde und die Rückfrage beim Neuladen nach „Zurück“ · dispatch ctx_bfce23436502 · worktree ath-pz7-12-gruppen → fertig (15be689), vom Lead am Diff geprüft
- device: Runde 2, an d7c298c (mit `entwicklung` 63ee8ab), Port 3112 · dispatch ctx_1cc45bfd2978 · worktree ath-pz7-12-gruppen → 4 von 7 Schritten sauber, Punkte 2, 4b und 6 vom Lead nachgeprüft: bestanden
- docs: Durchgang 2 · dispatch ctx_41f697b6d250 · worktree ath-pz7-12-gruppen → fertig, 81c4915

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
- critical Diff r1: alle sechs im Diff, werden in der Aufgabe behoben: 2, 3, 5 → backend 3; danach 1 (a), 4, 6 und die Oberfläche zu 2 → frontend 4. Entscheidung Lead zu 6: Der Satz zur leeren Dauer kommt zurück („Live rechnet mit 45 Minuten“, aus `DEFAULT_DURATION_MIN`), weil die alte Seite ihn hatte. Satz für Gruppen ohne Wochentag wie von frontend vorgeschlagen.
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

## Frontend report — ath-pz7.12 (Durchgang 3: die neue Seite Gruppen)

Did:
1. **`GroupsManager` ersetzt** durch drei Client-Bauteile und eine neue Server-Seite:
   - `src/components/groups/GruppenSeite.tsx` (neu): Zustand, Warteschlange, Kopf, Tage, Gruppen, Meldungen. Keine Regel steht darin; alles kommt aus `lib/gruppen/{regeln,schreiben,warteschlange}`. Aufbau wie in der „Schnittstelle für frontend“: `startZustand` → `aendere`/`rueckgaengig` → `starte` (Effekt, ein Schreiben zur Zeit) → `beantwortet`; `neuGeladen` bei neuen Props; `neuLesen` ruft `router.refresh()`.
   - `src/components/groups/GruppeBearbeiten.tsx` (neu): Name, Uhrzeit, Dauer, Löschen.
   - `src/components/groups/SpielerRaster.tsx` (neu): Kacheln nach Mannschaftsteil, „Sonstige“ als eigener Teil.
   - `src/app/admin/groups/page.tsx`: `ladeGruppenSeite(createClient(), me, searchParams.team)`; `key={teamId}` an der Komponente. Nur die Felder, die die Komponente liest, gehen hin.
   - `src/app/admin/groups/loading.tsx` (neu): Platzhalter in der Form der Seite.
   - `tailwind.config.ts` + `src/app/globals.css`: eine Animation `wuerfel` (opacity/transform, 240 ms, die eine Kurve, `backwards`), im `prefers-reduced-motion`-Block ausgeschaltet. Keine neue Schriftgröße (nur `stufe-12/15/22`, `text-sm`), kein `transition-all`.
2. **Alte Aktionen entfernt** (`src/app/admin/groups/actions.ts`): `createGroup`, `updateGroup`, `deleteGroup`, `setMembership`, danach `grep` auf die vier Namen und `GroupsManager` in `src scripts`: 0 Treffer. Übrig ist `setzeGruppenTage`. `setMembership` schrieb mit dem Dienstschlüssel an 0175 vorbei; diesen Weg gibt es nicht mehr.
3. **Budget** `scripts/ladezeit/budget.json`: nur der Eintrag `/admin/groups` (5/7/6 → 2/6/1 Runden/Abfragen/ohne Riegel). Das Werkzeug schrieb dazu `abfragen` von vier anderen Seiten und die Summe um; mit Edit zurückgenommen (`git diff --stat`: 3 Zeilen).
4. **Sichtbar anders (vorher/nachher):**
   - Seite öffnet am **heutigen Tag** (Server, Berlin), nicht mehr am Montag. Gesehen: Mittwoch, 30.12.2026.
   - Ein Tipp auf einen Spieler teilt ihn zu, ein Tipp in derselben Gruppe nimmt ihn heraus; „<Tag> zufällig“, „Woche zufällig“ (Satz „Neu verteilt: Montag und Mittwoch“), „Wie Dienstag“ (nur an einem Tag ohne Gruppe), Rückgängig, „+ Gruppe“.
   - Verletzte stehen mit dem **Wort** „verletzt“ (und „eingeschränkt“) in der Kachel, zusätzlich zum Punkt.
   - Löschen ohne Rückfrage, dafür Rückgängig.
   - Meldungen als feste Leiste unten (vorhandene `FesteMeldung`), Satz bleibt bis „×“.
   - Zahlen, gemessen mit `next build`, Vorher-Stand per `git archive HEAD` in den Scratch gebaut (dasselbe Werkzeug):

     | `/admin/groups` | vorher | nachher |
     |---|---|---|
     | Seite | 4.77 kB | 7.82 kB (+3.05 kB) |
     | First Load JS | 103 kB | 110 kB (+7 kB) |
     | Runden / Abfragen / ohne Riegel (`analysiereSeite`, laut backend und Budget) | 5 / 7 / 6 | 2 / 6 / 1 |

     Das JS wird **größer**: Verteilregel, Warteschlange und Regeln laufen im Browser. Die Seite ist dafür zwei statt fünf Runden entfernt. Geteiltes JS: 87.9 → 87.8 kB.

Abweichungen vom Entwurf (Fassung a) und Gründe:
- **Verletzt als Wort**, nicht nur als Punkt (design-system: Farbe trägt nie allein).
- **„+ Gruppe“ ohne Grenze von 6** (Plan: mehr als 6 Gruppen bleiben möglich); die Kacheln umbrechen. Gesehen mit 8 Gruppen an einem Tag.
- **Kein „‹ Zur Planung“**: Der Bereichsreiter `BereichReiter` (Planung · Gruppen · Conditioning) steht wie auf der alten Seite darüber.
- **Handy:** Tage heißen „Mo“, „Di“ … mit der Zahl der Gruppen; Kacheln zwei je Zeile; keine eigene Gestaltung.
- **Mannschaftswahl:** Auswahlfeld in der Kopfzeile, wenn mehr als eine Mannschaft planbar ist (wie die alte Seite); gesperrt, solange etwas aussteht. Sonst nur der Name.
- **Gruppe ohne Uhrzeit / Dauer „offen“** hat ein Feld (Entwurf: nur −/+).
- **Rückgängig wechselt den Tag**, wenn der zurückgenommene Schritt auf einem anderen liegt (sonst sähe man nichts geschehen).
- Gruppen sind nach Uhrzeit sortiert (ohne Uhrzeit zuletzt), nicht in Anlegereihenfolge.
- Gewählter Reiter und Fläche darunter sind eins (Entwurf), mit der Fläche `bg-bg-card`; die Farbe der gewählten Gruppe ist `accent` mit `text-bg` (eine Signalfarbe, ein Element). Hauptknopf neutral (`bg-white text-bg`).

Was die alte Seite erlaubte und wo es jetzt ist (Plan verlangt die Liste):
| Alt | Neu |
|---|---|
| Mannschaft wählen (`?team=`, Auswahl bei > 1) | Auswahl in der Kopfzeile, `?team=` bleibt; fremde Mannschaft → erste (Lader) |
| Wochentag wählen mit Zahl der Gruppen | sieben Reiter mit Zahl/Zeiten; öffnet am heutigen Tag |
| Neue Gruppe: Name und Uhrzeit **vor** dem Anlegen eintippen | „+ Gruppe“ legt „Gruppe k“ mit der Startzeit nach der letzten Gruppe an (`neueGruppe`); Name und Zeit danach im Feld. **Das Vorab-Eintippen entfällt** (Entwurf) |
| Name ändern | Feld „Name“ (≤ 100 Zeichen; leerer Name wird vor dem Senden abgefangen) |
| Uhrzeit ändern, auch leer | `type=time`-Feld und −/+ (15 min); leer = keine feste Zeit |
| Dauer 15–480 min oder leer | Zahlenfeld und −/+; leer = „offen“; außerhalb 15–480 wird vor dem Senden abgewiesen. **Der Hinweis „leer = 45 Minuten angenommen“ (Tooltip) ist weg**, die Seite sagt nur „offen“ — Lücke, s. Fragen |
| Löschen mit Browser-Rückfrage | Löschen ohne Rückfrage, Rückgängig |
| Zuordnung je Athlet je Tag per Auswahl, auch mehrere Tage nebeneinander | **entfällt** (Gate A 2); ersetzt durch Antippen je Tag, „Wie Montag“ und Zufall |
| Inaktive Spieler zuteilbar | **entfällt** (Kader = aktiv, wie 0175; sonst `spieler_fremd`) |
| Spieler ohne Position („—“) | Teil „Sonstige“ |
| Keine Mannschaft: Satz | derselbe Satz |
| Misserfolg als feste Meldung, Erfolg still | Misserfolg, Konflikt, unbekannt, fremder Stand als feste Meldung; Erfolg still, außer dem Hinweis zu mitgelöschten Zuteilungen |
| Gruppen ohne Wochentag: unsichtbar | Satz über den Reitern (siehe unten) |
| Schreiben mit Dienstschlüssel, zwei Aufrufe ohne Transaktion | eine Aktion, 0175 |

Zu Punkt 3 und 4 des Auftrags:
- **Warteschlange:** Jedes Tippen schreibt die Anzeige sofort um; ein Schreiben läuft zur Zeit (`gesendet`-Merker gegen doppeltes Senden im Effekt). Antworten gehen über `gruppenAntwort`; ein Wurf (Netz weg) heißt `undefined` → „Ergebnis unbekannt“. Der Satz steht in `FesteMeldung` bis „×“; solange etwas aussteht: „Speichert …“ in der Zeile, `beforeunload` fragt nach, Mannschaftsauswahl gesperrt.
- **Leerer Name** wird im Feld abgefangen, ebenso Dauer außerhalb 15–480 und eine halb getippte Uhrzeit (`validity.badInput`; Safari liefert dafür „“, das wäre „Uhrzeit gelöscht“). In allen drei Fällen steht der gespeicherte Wert wieder im Feld und ein Satz darunter; nichts wird gesendet, der Verlauf bleibt.
- **Drei Zustände sehen verschieden aus:** nicht geladen (Karte mit dem Satz des Laders, je Teil, „Neu laden“), keine Mannschaft (alter Satz), keine Gruppen an einem Tag („Noch keine Gruppen am Montag. Lege eine an oder übernimm einen anderen Tag.“), keine Spieler („Keine aktiven Spieler in dieser Mannschaft.“).
- **Satz für `ohneWochentag` > 0 (Vorschlag):** „Eine Gruppe dieser Mannschaft hat keinen Wochentag. Sie gilt an keinem Tag und wird hier nicht gezeigt. Lege die Gruppe an dem Tag, an dem sie trainiert, neu an.“ (Mehrzahl: „n Gruppen … haben … Sie gelten …“). Als `role=status` über den Reitern. Wortlaut zur Entscheidung des Lead.

Why:
- Entwurf nachgebaut aus den Bauteilen der App (`card`-Farben, `stufe-*`, `FesteMeldung`, `BereichReiter`), nicht als kopiertes HTML. Wo der Entwurf `design-system` bricht, gilt `design-system` (siehe Abweichungen).
- `aendere` nimmt den fertigen Sollstand der Tage; die Seite berechnet nichts, was ein Test prüfen müsste. Ausnahmen, die in der Komponente stehen und nur zählen oder anzeigen: „n ohne Gruppe, davon k verletzt“, die Zeitzeile der Kachel („17:30 bis 19:00“, „Dauer offen“, „bis nach Mitternacht“), Sortierung nach Uhrzeit. Verletzt/„eingeschränkt“ liest `s.verletzt` und `s.status === "limited"` (der zweite Vergleich ist die einzige Statusregel in der Komponente).

Gefunden und behoben beim eigenen Durchlauf (alle drei am Gerät gesehen, nicht nur gelesen):
1. **Veraltete Gruppe überschrieb Mitglieder.** Erste Fassung: Name/Zeit/Dauer änderten die Gruppe aus dem letzten Zeichnen. Fünf Zuteilungen und vier „später“ in einem Zug (ohne Zeichnen dazwischen) ließen die Gruppe mit 0 Mitgliedern in die Datenbank gehen, die fünf Spieler standen in keiner Gruppe. Jetzt bekommt die Änderung die Gruppe, wie sie im Zustand **jetzt** steht (`aendern(teil: (jetzt) => …)`), auch die −/+-Schritte rechnen von der aktuellen Uhrzeit/Dauer. Danach dieselbe Folge: 5 Mitglieder, Zeit +60 min, kein Satz.
2. **Netz aus: die Seite wurde durch die Fehlerseite des Browsers ersetzt.** Nach „unbekannt“ ruft die Warteschlange `neuLesen` → `router.refresh()`; scheitert das ohne Netz, fällt Next auf eine Browser-Navigation zurück. Jetzt wird nur bei `navigator.onLine` neu gelesen, sonst beim Ereignis `online`. Danach: Netz aus, Tipp → Anzeige springt auf den gespeicherten Stand, Satz „Ergebnis unbekannt. Bitte prüfen.“ steht; Netz an → Seite bleibt, kein Fehler.
3. **Der Editor sprang zu einer anderen Gruppe**, nachdem die Uhrzeit geleert war (die Gruppe rückte nach hinten, „die erste“ war eine andere). Die Standardwahl wird jetzt zur Wahl (`wahl`).
(4. Zwischen Reiter und Fläche lag ein Abstand von 16 px, `space-y-4` hatte `-mb-4` überstimmt; eigene Hülle.)

Evidence:
- `npx tsc --noEmit`: keine Ausgabe (nach der letzten Änderung).
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte` (Endstand; einmal 12.9 s, der letzte Lauf brauchte wegen der belasteten Maschine über 300 s und endete mit Exit 0).
- `node scripts/check.mjs ladezeit`: `GRUEN – tsc und 1 Testskripte (8.2 s)`.
- `node scripts/check.mjs design`: **ROT, nur** `FAIL text-[…] Vorkommen: 490, Basis 491 – besser geworden. Basis nachziehen: node scripts/test-design.mjs --basis`. Die alte Seite hatte ein `text-[11px]`. `scripts/design-ratsche.json` gehört nicht zu meinen Pfaden: **der Lead zieht sie nach** (491 → 490).
- `scripts/stack-env.sh npx next build`: Exit 0, `✓ Compiled successfully`, 72 Seiten, `/admin/groups` 7.82 kB, First Load 110 kB (Endstand, nach den Fehlerbehebungen; der erste Build nach dem Umbau hatte 7.67 kB / 109 kB).
- **Gegen die echte Funktion 0175** (lokale Datenbank, Mannschaft **U21 nur**, Konto `lokal.at`, eigener Browser, Port 3112; eigenes Profil `frontend-gruppen-3112`). Was die Funktion antwortete, gelesen an dem, was die Seite zeigte:
  - **gespeichert**, ohne Satz, bei: neue Gruppe; Tippen von fünf Spielern in einem Zug; „Mittwoch zufällig“ (13 Nicht-Verletzte → 7/6 plus der verletzte Linus Winter blieb in seiner Gruppe → 7/7 in der Anzeige); Rückgängig; „Woche zufällig“ (Satz „Neu verteilt: Montag und Mittwoch“, Dienstag und Donnerstag mit einer Gruppe blieben); „Wie Mittwoch“ am leeren Montag (mit Quelltag); Umbenennen (auch ein Name mit 58 Zeichen, bricht um, kein Überlauf); Uhrzeit −/+ viermal in einem Zug (+60 min); Uhrzeit und Dauer leeren (Kachel „ohne Uhrzeit“); Löschen; zweimal Rückgängig; sieben Gruppen an einem Tag.
  - **konflikt** (Plan-Schritt 8): zweiter Tab (gleiches Profil) teilt Tim Gruber der Gruppe 2 zu und speichert. Erster Tab teilt danach Theo Lang zu → Satz „Nicht gespeichert: Diese Gruppen wurden inzwischen woanders geändert. Hier steht jetzt der gespeicherte Stand.“ (`role=alert`), Anzeige zeigt Tim in Gruppe 2 und Theo unverändert, **Rückgängig ist deaktiviert**.
  - **Überstehen ein Neuladen:** nach „Rückgängig“ (Montag/Mittwoch), nach Umbenennen + Löschen + zweimal Rückgängig (alter Name „Gruppe 2“ mit 6 Mitgliedern wieder da), nach „Wie Mittwoch“ + Umbenennen auf Montag (Mittwoch blieb „Mannschaft“), nach „Woche zufällig“.
  - **Nicht gesehen:** eine **Ablehnung** (`abgelehnt` mit einem Code der Funktion); sie ließ sich über die Seite nicht auslösen (die Seite fängt leeren Namen, falsche Dauer und halbe Uhrzeit vorher ab). Ebenso **nie `unbekannt` aus der Funktion**: das „unbekannt“ unten kam vom Netz, nicht von einer Antwort der Funktion.
  - **Netz aus** (Plan nennt es nicht, aber „nichts verschwindet stumm“): Satz „Ergebnis unbekannt. Bitte prüfen.“ (`ERGEBNIS_UNBEKANNT` aus `lib/aktionsAntwort`, weil das Versprechen als `undefined` ankommt; **nicht** `UNBEKANNT_SATZ` aus `lib/gruppen/schreiben`). Zwei verschiedene Wortlaute für denselben Fall — siehe Fragen.
- Browser-Zustände am Gerät gesehen: iPad Pro (Hochformat 1024 × 1366, **nicht quer**), iPhone 16 (393 px: `scrollWidth` 393 = `clientWidth` 393, auch mit acht Gruppen), dunkel und hell. Screenshots liegen im Scratch (`entwurf-ipad.png` ist der Entwurf; eigene Aufnahmen im Orca-Temp, nicht abgelegt).
- Mutation / Gegenprobe: **keine** für die Bauteile (JSX, kein Testskript kompiliert sie). Eine Fassung mit `return null` in `GruppenSeite` würde keines der Testskripte rot machen; belegt ist die Verdrahtung nur durch den Durchlauf oben und später durch device. Die Regeln dahinter (`test-gruppen*.mjs`) sind unverändert grün. Die Fehler 1 bis 3 habe ich nicht als Test festgehalten.

Questions raised:
- **Dauer „offen“:** Die alte Seite sagte im Tooltip „leer = 45 Minuten angenommen“ (die Aktion nannte 90, `DEFAULT_DURATION_MIN` ist 45). Die neue zeigt nur „offen“ und „Dauer offen“. Soll ein Satz dazu („Live rechnet dann mit 45 Minuten“), den die Seite aus `DEFAULT_DURATION_MIN` bildet? Von mir nicht gebaut (neuer sichtbarer Text, nicht im Auftrag).
- **Zwei Wortlaute für „unbekannt“** (`UNBEKANNT_SATZ` aus der Funktion/Aktion, `ERGEBNIS_UNBEKANNT` bei einem Wurf im Browser). Gleiche Lage, verschiedene Sätze; vereinheitlichen? (backend)
- `ausserhalbKader` (Zuteilungen Gewechselter/Inaktiver, nicht gezeigt) zeigt die Seite **nicht**; Auftrag nannte nur `ohneWochentag`. Satz-Vorschlag, falls gewünscht: „n Zuteilungen von Spielern, die nicht mehr im Kader sind, werden hier nicht gezeigt.“
- Datenschutz: Die Komponente erhält `position` und `status` (verletzt/fit/eingeschränkt) des Kaders; keine weiteren Gesundheitsdaten. Das steht schon im Bericht von backend 2; critical bitte gegenlesen.
- Befund (Klasse h, Größe S, Vorschlag für den Lead): Überall, wo eine Seite nach einem Fehlschlag `router.refresh()` ohne Netz ruft, ersetzt Next die Seite durch die Fehlerseite des Browsers (hier gesehen, nicht an anderen Stellen). Grund: Kein Nutzer verliert Daten, nur die Seite ist weg.

Blockers: none.

Blocked tool calls: none. Hinweise ohne Sperre: `scripts/device-sign-in.sh` ging beim ersten Versuch durch; ein direktes `goto` direkt nach „Anmelden“ landete auf `/hub` (Anmeldung noch nicht fertig), ein zweites ging durch. `orca eval` mit einem Netz-aus-Aufruf lief über die 60-s-Grenze und wurde vom Werkzeug in den Hintergrund gelegt (kein zweiter Start). Mehrere meiner Befehle verbanden zwei Aufrufe mit `&&` oder `;` (statt je ein Befehl je Aufruf); keiner wurde abgewiesen.

Leftovers / was niemand gesehen hat:
- **Gesehen von niemandem:** echtes iPad (ath-pz7.22), iPad **quer** (1180 × 820), Android; das Verhalten der Uhrzeit-Eingabe in iOS-Safari (`badInput` ist aus dem Code, am Gerät nur in Chromium geprüft); `prefers-reduced-motion`; die Karten „nicht geladen“ (Lesefehler ließ sich lokal nicht erzeugen); der Satz für Gruppen ohne Wochentag (keine solche Gruppe in U21); Spieler ohne Position und im Teil „Angriff“ (U21 hat keine; der Teil „Sonstige“ ist nur aus dem Code); die zweite Mannschaft über die Leiste (Plan-Schritt 12; nur das Auswahlfeld steht, nicht durchlaufen); `scripts/ui/pruefe.mjs`/`messe-browser.mjs` (device).
- **Daten, die ich in U21 geändert habe** (nur U21, `2c4fe0ba-0c39-42bd-aeda-8cbdc3146182`; Lead stellt aus dem Backup wieder her): Montag hat jetzt sieben Gruppen („Gruppe 2“ bis „Gruppe 7“ und „Mo Früh“ ohne Uhrzeit und Dauer), Mittwoch zwei Gruppen („Mannschaft“ und „Gruppe 2“) mit zufälliger 7/7-Verteilung; Dienstag und Donnerstag unberührt. Die Probe „Netz aus“ hat nichts geschrieben.
- **Aufgeräumt:** Tabs geschlossen, mein Browserprofil gelöscht, der Server (Port 3112) gestoppt. Nichts läuft mehr.
- **Im Scratch geblieben** (nicht gelöscht): `vorher.tar` und `vorher/` (Kopie von HEAD für die Vorher-Zahlen, darin ein `node_modules`-Link auf den Worktree und ein `.next`), `shot-entwurf.mjs`, `entwurf-ipad.png`, `entwurf-phone.png`.
- **Im Worktree geändert / neu**, nichts committet: `scripts/ladezeit/budget.json` (eine Seite), `src/app/admin/groups/{actions.ts,page.tsx}`, `src/app/globals.css`, `tailwind.config.ts`, gelöscht `src/components/groups/GroupsManager.tsx`, neu `src/app/admin/groups/loading.tsx` und `src/components/groups/{GruppenSeite,GruppeBearbeiten,SpielerRaster}.tsx`. `.next/` im Worktree vom Build (nicht in git).
- **Für den Lead zu tun:** `scripts/design-ratsche.json` auf 490 ziehen (`node scripts/test-design.mjs --basis`), sonst bleibt `check.mjs design` rot; die Zeile `/admin/groups` in `ARCHITEKTUR.md` und `docs/aenderungen.md` (docs); der Satz für `ohneWochentag` und „Dauer offen“ vor HG (sichtbarer Text).

## Critical review — ath-pz7.12
Reviewing: diff a7ac00d..99241da (6 Commits) at 99241da, depth standard, round 1
Verdict: concerns

Findings:
  - src/components/groups/GruppenSeite.tsx:160-167 (dazu der Kopfkommentar Z. 46-50) — Problem: Wechselt der Trainer innerhalb der App die Seite, solange noch Schreiben in der Warteschlange stehen, gehen die noch nicht gesendeten Schreiben still verloren. `beforeunload` greift nur beim Verlassen des Browser-Dokuments (Neuladen, Tab schließen), nicht bei einer Navigation von Next (Link in der Seitenleiste, `BereichReiter`, die Mannschaft über die Leiste, Plan-Schritt 12). Die Komponente hängt sich aus (bei gleicher Route über `key={teamId}`), `ausstehend` verschwindet mit ihrem Zustand. Das eine Schreiben, das schon unterwegs ist, landet noch; seine Antwort trifft ins Leere. Der Kopfkommentar verspricht „das Verlassen der Seite fragt nach“, gesperrt ist aber nur das Auswahlfeld der Mannschaft. · Trigger: Vier Spieler zügig antippen (jedes Schreiben kostet Aufruf plus Neuzeichnen der Seite durch `revalidatePath`), dann sofort „Live“ oder eine andere Mannschaft in der Seitenleiste. Der Trainer hat vier Zuteilungen gesehen, gespeichert ist eine, und kein Satz sagt es. · Fix: Solange `ausstehend` nicht leer ist, In-App-Navigation abfangen. Die kleinste Form: ein Klick-Lauscher in der Capture-Phase auf `a[href]`, der die Navigation anhält und „Speichert noch …“ sagt (oder nachfragt) und sie nach dem Abarbeiten freigibt. Den Kopfkommentar auf das richtigstellen, was wirklich gilt. · Owner: frontend · Class: a — Ein Trainer erreicht es mit ein paar schnellen Tippern und einem Tipp in die Seitenleiste: angezeigte Zuteilungen werden nie gespeichert, ohne Satz (Daten verloren). Nur device kann es zeigen, am besten mit gedrosseltem Netz. · In diff: yes
  - src/components/groups/GruppenSeite.tsx:258-263 — Problem: „Woche zufällig“ lost auf `z.anzeige` aus dem letzten Zeichnen und setzt das Ergebnis mit `aendere(cur, …)` auf den aktuellen Zustand. Das ist dieselbe Form, die frontend für Name, Zeit und Dauer behoben hat. Ein Schritt, der noch nicht gezeichnet ist, wird für die gelosten Tage überschrieben. Das gilt etwa für eine gerade angelegte Gruppe (sie wird mitgelöscht) oder einen gerade per Blur übernommenen Namen (der alte Name geht in die Datenbank). Alle anderen Handlungen bauen auf `cur` auf. `tippe` und `loesche` nehmen aus dem Zeichnen nur die Kennung der Gruppe, das ist harmlos. `zurueck` nimmt `z.verlauf` nur für den Tageswechsel, das ist nur kosmetisch. · Trigger: zwei Ereignisse ohne Zeichnen dazwischen, wie in frontends eigenem Durchlauf (dort per Skript ausgelöst). Bei einzelnen menschlichen Tippern zeichnet React zwischen zwei Ereignissen (Mikroaufgabe nach einem diskreten Ereignis); erreichbar ist es dann nur noch in diesem Grenzfall. · Fix: Im Updater losen, mit einem Zufall, der außerhalb gesät wird, damit der doppelte Aufruf im StrictMode dasselbe Ergebnis gibt. Etwa `const samen = Math.random()` außerhalb und darin ein gesäter Generator. Den Satz „Neu verteilt: …“ bildet man aus den Tagen von `cur` mit mindestens zwei Gruppen. · Owner: frontend · Class: h — Mit Tippern von Hand zeichnet React vorher; die Form gehört aber zur selben Klasse wie der behobene Fehler und liegt im Diff. · In diff: yes
  - src/lib/gruppen/schreiben.ts:372 und :378 (gegen :241) — Problem: Dieselbe Lage bekommt zwei Sätze. „Ergebnis unbekannt“ aus Server oder Funktion heißt `UNBEKANNT_SATZ` („Ergebnis unbekannt: Ob gespeichert wurde, ließ sich nicht feststellen. Bitte nach dem Neuladen prüfen.“). Ein Wurf im Browser (Netz weg, `.catch(() => undefined)` in GruppenSeite.tsx:130) heißt über `gruppenAntwort` dagegen `ERGEBNIS_UNBEKANNT` („Ergebnis unbekannt. Bitte prüfen.“). frontend hat das unter Fragen gemeldet, offen ist es noch. · Trigger: einmal Netz aus beim Tippen, einmal eine Antwort ohne Form vom Server. · Fix: `gruppenAntwort` gibt in beiden Rückfallzweigen `UNBEKANNT` (bzw. `UNBEKANNT_SATZ`) zurück. Die Prüfung „A Antwort der Aktion undefined → unbekannt“ in `scripts/test-gruppen-schreiben.mjs` dann auf den Satz mit festhalten. · Owner: backend · Class: h — Beide Sätze sagen „unbekannt“, keiner sagt „nicht gespeichert“; nur der Wortlaut ist doppelt. · In diff: yes
  - src/components/groups/GruppeBearbeiten.tsx:43-47, 161-169 (ebenso Uhrzeit und Dauer) — Problem: Eine Antwort, die eintrifft, während jemand tippt, wird im Feld nicht sichtbar. Ein Feld mit Fokus behält den getippten Text, auch wenn ein Konflikt die Gruppe auf den gespeicherten Stand eines anderen Trainers gesetzt hat. Beim Verlassen vergleicht `nameUebernehmen` mit dem neuen gespeicherten Namen und schreibt den getippten darüber. Der bekannte Stand ist da schon der übernommene, also meldet 0175 keinen zweiten Konflikt. Die Umbenennung des anderen Trainers an derselben Gruppe ist damit weg, und das Feld hat sie nie gezeigt. · Trigger: Tab A tippt im Namensfeld, dabei läuft ein Schreiben von A in einen Konflikt, weil Tab B dieselbe Gruppe umbenannt hat. Danach verlässt A das Feld. · Fix: `Feld` merkt sich den gespeicherten Wert beim Fokus. Hat er sich bis zum Blur geändert, wird nicht geschrieben: der gespeicherte Wert kommt ins Feld und dazu ein Satz („inzwischen woanders geändert“). · Owner: frontend · Class: h — Betroffen ist nur dasselbe Feld derselben Gruppe, und kurz vorher stand der Konfliktsatz sichtbar da; der Rest des Tages bleibt geschützt. · In diff: yes
  - src/lib/gruppen/warteschlange.ts:128 und :160 (Kommentar GruppenSeite.tsx:46-48) — Problem: `aendere` und `rueckgaengig` setzen `satz: null`. Damit schließt jeder nächste Tipper die feste Meldung (`meldungOffen && z.satz`). Der Kommentar sagt, sie „bleibt … stehen, bis sie geschlossen wird“. · Trigger: Nach einem Konfliktsatz tippt der Trainer sofort weiter, und der Satz ist weg, bevor er gelesen ist. · Fix: Entweder den Kommentar richtigstellen (der Satz weicht dem nächsten Tipper) oder den letzten Satz in der Komponente bis „×“ halten. · Owner: frontend · Class: h — Der Satz wurde gezeigt; es geht um Wortlaut und Verweildauer. · In diff: yes
  - src/components/groups/GruppeBearbeiten.tsx:231-243 — Problem: Mit dem Tooltip „leer = 45 Minuten angenommen“ ist auch die einzige Stelle weg, an der die Planungsseite sagte, womit Live bei leerer Dauer rechnet (`DEFAULT_DURATION_MIN` = 45). Die neue Seite sagt nur „offen“ bzw. „Dauer offen“. Live selbst weist die Annahme aus (`NowTrainingBoard.tsx:240`, `durationAssumed`), ein falscher Wert entsteht also nicht. In frontends Liste steht der Punkt als offene Frage. · Trigger: Gruppe mit leerer Dauer. · Fix: HG entscheidet über einen Satz, der aus `DEFAULT_DURATION_MIN` gebildet wird (etwa „Live rechnet mit 45 Minuten“), oder streicht den Punkt bewusst. · Owner: frontend · Class: h — Live kennzeichnet die Annahme selbst; der Planungsseite fehlt nur der Hinweis. · In diff: yes

Class closed: n/a

Evidence:
- **0175** (`supabase/migrations/0175_gruppen_tage_setzen.sql`, ganz gelesen):
  - Rechte: `can_plan_team(p_team)` mit `auth.uid()` als erste Prüfung (Z. 196). `security definer` mit `search_path = public`. `revoke … from public, anon, service_role`, `grant … to authenticated` (Z. 425f). Die Selbstprüfung prüft alle drei Rechte und PUBLIC über `aclexplode`.
  - Die Sperre `pg_advisory_xact_lock(175, hashtext(team))` (Z. 268) kommt vor dem ersten Lesen des Ist-Stands. Davor stehen nur `can_plan_team`, die Existenz der Mannschaft und Prüfungen der Eingabe ohne Tabelle. Den Kader liest die Funktion erst danach (Z. 271).
  - Fremde Gruppe: Im bekannten Stand führt sie zum Konflikt, der nur den Stand der eigenen Mannschaft liefert, also kein Leck. Im Sollstand endet sie in `gruppe_fremd` (Z. 325), und `update`/`insert` sind zusätzlich auf `team_id = p_team` bzw. „gibt es nirgends“ beschränkt. Kein Upsert über `id`.
  - Fremder Spieler: Eingefügt werden nur Mitglieder aus `v_kader` (aktive Spieler dieser Mannschaft). Ein Mitglied außerhalb des Kaders ohne bestehende Zeile endet in `spieler_fremd`. Gelöscht wird nur, wer im Kader ist. gm_write verlangt im WITH CHECK zusätzlich einen aktiven Spieler der Mannschaft der Gruppe, USING bleibt wörtlich, die Selbstprüfung vergleicht es.
  - Alles oder nichts: eine plpgsql-Funktion in einer PostgREST-Transaktion; jede Ausnahme rollt alles zurück. Die Probe F in `angriffe.mjs` (Z. 2582-2591) bricht beim letzten Mitglied bzw. bei der neuen Gruppe ab, nachdem Löschen und Umbenennen schon gelaufen sind, und prüft den Stand danach.
  - Eine Gruppe je Spieler und Tag: Das Ergebnis ist genau der Sollstand der genannten Tage (Gruppen, die nicht im Soll stehen, werden gelöscht; Mitglieder des Kaders werden ersetzt). `spieler_doppelt` prüft je Wochentag.
- **Abgleich, zwei Trainer:**
  - Verglichen wird EXCEPT in beide Richtungen über id, name, time, duration_min und weekday, dazu die Mitglieder des Kaders, auf den genannten Tagen und dem Quelltag. Gelesen wird nach der Sperre, und als `volatile` unter READ COMMITTED sieht jede Anweisung, was festgeschrieben ist.
  - Die Probe G (Z. 2593-2653) hält Sitzung A mit `pg_sleep(2)` nach dem Schreiben offen. Sitzung B mit demselben bekannten Stand muss danach „konflikt“ mit dem Stand von A melden. Ohne Sperre läse B vor dem Festschreiben von A und meldete „gespeichert“. Die Probe hat damit Zähne gegen eine fehlende Sperre; laut Bericht storage war die Mutante dazu rot.
  - In der Warteschlange gilt: bekannt = Anzeige (Regel 1), Rückgängig schickt `nachher` als bekannt, nach einem Konflikt wird der Verlauf geleert. `test-gruppen-schreiben.mjs` hält das mit den Gegenproben „Regel 1/3/4/5“ und der Simulation über 300 Läufe gegen die Nachbildung von 0175 fest; die Gegenproben habe ich gelesen.
  - Nicht als Befund geführt: `groups_write` (0158, `for all`) lässt einen Athletiktrainer weiter direkt über PostgREST in `training_groups` seiner Mannschaft schreiben, an Sperre und Abgleich vorbei. Die App tut das nicht mehr (`grep` unten). Erreichbar wäre es nur mit einem eigenen Client gegen die eigene Mannschaft, also „könnte“, nicht „kann“.
- **Warteschlange in GruppenSeite.tsx:**
  - Ganz gelesen. Jede Handlung außer `zufallWoche` baut im Updater auf `cur` auf (Befund 2).
  - Mannschaftswechsel: `key={teamId}` (page.tsx), das Auswahlfeld ist gesperrt, solange etwas aussteht. Die Seitenleiste ist nicht gesperrt (Befund 1).
  - Gesendet wird ein Schreiben zur Zeit (`starte`, `gesendet`-Merker); eine veraltete Antwort ändert nichts (`beantwortet` prüft `nr`).
  - Neue Props vom Server werden ignoriert, solange etwas aussteht; das gilt in beiden möglichen Reihenfolgen von Props und Antwort.
  - Rückgängig eines Schritts, der noch unterwegs ist, und Scheitern davor verlaufen richtig: `verfallen` wirft auch das ausstehende Rückgängig weg.
  - Antwort, während jemand tippt: Befund 4.
- **Verteilregel** (`lib/gruppen/regeln.ts`, ganz gelesen):
  - „Sonstige“ steht in `POSITION_GROUPS`, und `positionGroup` gibt für leer, null und unbekannten Freitext „Sonstige“ zurück. Kein Topf geht verloren.
  - Verletzte und unbekannte Kennungen (`bleibt`) bleiben, wo sie sind; der Ausgleich zählt nur die neu Verteilten. Tage mit weniger als zwei Gruppen bleiben unverändert.
  - `scripts/test-gruppen.mjs` (gelesen): 3 000 gesäte Läufe mit ungleich vorverteilten Verletzten (Z. 188), Gewechselten, doppeltem Kadereintrag und Grenzquellen des Zufalls. Die Mutationen M1 bis M7 im Bericht backend zeigen, dass die gemeinten Prüfungen rot werden; M5 hatte zuerst keine Zähne und ist ersetzt.
- **Leser, mechanisch:** `grep -rn "training_groups\|group_members\|group_id" src` ergab `training/page.tsx`, `admin/live/page.tsx`, `startseiteBetreuerLaden.ts`, `briefing/load.ts`, `gruppen/laden.ts` und `types.ts` (das Feld `group_id`, ohne Leser).
  - Die alten Aktionen haben keinen Aufrufer mehr, `actions.ts` hat nur noch `setzeGruppenTage`.
  - Athleten-Startseite: Sie liest `group_members → training_groups(time, weekday)` ohne Filter auf die Mannschaft. Eine Gruppe der alten Mannschaft nach einem Wechsel sperrt aber die Leseregel `groups_select` (0020: `team_id = current_team()`); die eingebettete Zeile kommt als null an und fällt heraus. Zwei Gruppen am selben Tag (Altbestand) bei gleicher Uhrzeit fasst `tagesTermine` zusammen.
  - Briefing: über `gruppeVonHeute` (Mannschaft und Tag).
  - Live: nur der heutige Wochentag, Mitglieder über `selectIn`.
  - Betreuer-Startseite: irgendeine Gruppe heute, schon als ath-mly3 geführt.
  - Nichts verlässt sich noch auf mehr als eine Gruppe je Tag oder auf die alten Aktionen.
- **Daten an den Browser:** Die Seite verlangt `requireManagerWriteNonAdmin`, also nur den Athletiktrainer. Der Lader verwirft eine nicht planbare Mannschaft auf dem Server (`erlaubt`); nur die Daten der erlaubten `teamId` gehen an die Komponente.
  - Je Spieler gehen hin: `id`, `name`, `position`, `status` (`injury_status` roh) und `verletzt`. `status` braucht die Kachel für „eingeschränkt“ (`limited`), sichtbar ist also beides. Mehr als die Seite zeigt geht nicht hin, bis auf den Wert „fit“, den keine Kachel zeigt.
  - Aus `?team=` vorab gelesene Daten einer fremden Mannschaft liest die Sitzung des Nutzers unter seinen Zeilenrechten. Sie werden verworfen und nicht ausgeliefert.
- **Liste „was die alte Seite erlaubte“:** gegen `git show a7ac00d:src/components/groups/GroupsManager.tsx` gelesen. Vollständig, bis auf Kleinigkeiten ohne Funktion (die Zählzeile „Zuordnung (n Athleten)“, Schrittweite 5 im Dauerfeld; die freie Eingabe deckt das ab). Der Tooltip ist Befund 6.
- **Ladezeit aus dem Quelltext:**
  - `node scripts/check.mjs ladezeit`: `GRUEN – tsc und 1 Testskripte (6.2 s)`. Die Ratsche vergleicht mit `budget.json` (`/admin/groups` 5/7/6 → 2/6/1, `/admin/live` ohne Riegel 10 → 9).
  - Die zwei Runden sind die Zählweise des Werkzeugs: Runden in einem Lader gehen in die Abfragen ein. Ohne `?team=` wartet `ladeGruppenSeite` intern zweimal nacheinander. Vorher und nachher zählt dasselbe Werkzeug, der Vergleich hält also.
  - +7 kB First Load ist angesagt; die Browserzahl misst device.
  - Hinweis für device: Jede Antwort der Aktion zeichnet `/admin/groups` neu (`revalidatePath` in `actions.ts`, mit Anmeldung, `staff_teams`, Gruppen und Kader). Wie lange „Speichert …“ bei mehreren Tippern steht, ist nicht gemessen; davon hängt das Fenster von Befund 1 ab.
- **Prüfungen:**
  - `node scripts/check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte (31.1 s)`.
  - `node scripts/check.mjs design`: `GRUEN – tsc und 2 Testskripte (6.3 s)`; die Ratsche steht im Diff auf 490.
  - Die Gegenproben in `test-gruppen-schreiben.mjs` (23, je eine Ersetzung im echten Quelltext; eine Ersetzung, die nicht genau einmal vorkommt, ist selbst rot) habe ich gelesen, nicht einzeln neu gelaufen; ihr Lauf steckt im grünen `check.mjs gruppen`.
- **Was nur device zeigen kann** (keine Komponentenprüfung; eine `GruppenSeite` mit `return null` bliebe in allen Skripten grün):
  - die Verdrahtung der Warteschlange: ein Schreiben zur Zeit, `gesendet`, Neuladen während etwas aussteht;
  - Befund 1 mit gedrosseltem Netz;
  - `beforeunload` beim Neuladen;
  - Netz aus mit dem Lauscher `online`;
  - die Übernahme beim Blur und `badInput` in iOS-Safari;
  - die Verdrahtung von `AbsageZeile` (Plan-Schritt 11);
  - `NowTrainingBoard`: „veraltet“ und `router.refresh` nach Mitternacht, und das Brett steht immer;
  - die Animation `wuerfel` bei `prefers-reduced-motion`;
  - iPad quer 1180×820.
- Repo unberührt (keine Mutation, nur gefilterte Prüfungen): `git status --short --untracked-files=all` ohne Ausgabe.

Not checked:
- `scripts/sicherheit/angriffe.mjs` Abschnitt 16 nicht laufen lassen (lokale Datenbank laut Brief tabu). Die Ergebnisse je Rolle und die 11 Mutanten von storage sind gelesen, nicht nachgeprüft.
- Die Zählabfrage von 0175 nicht gegen eine Datenbank laufen lassen.
- `test-live-schedule.mjs` und `NowTrainingBoard` nur im Diff gelesen, nicht gegen den Plan vertieft (nicht in der Liste).
- `GruppeBearbeiten` und `SpielerRaster` auf Gestaltung nicht geprüft (device und design-kritiker).
- Keine vollständige `check.mjs`-Runde (laut Brief).

Blocked tool calls: none

## Backend report — ath-pz7.12 (Durchgang 3: Befunde 2, 3 und 5 aus critical-diff-1)

Did:
- **Befund 3, ein Satz für „Ergebnis unbekannt“** — `src/lib/gruppen/schreiben.ts`, `gruppenAntwort`: Beide Rückfälle (Antwort ohne Form, also `undefined` nach einem Wurf im Browser; Antwort mit Form, aber ohne passende Art) geben jetzt `UNBEKANNT` zurück, mit demselben Satz wie der Serverweg (`UNBEKANNT_SATZ`: „Ergebnis unbekannt: Ob gespeichert wurde, ließ sich nicht feststellen. Bitte nach dem Neuladen prüfen.“). Der Import von `ERGEBNIS_UNBEKANNT` aus `lib/aktionsAntwort` ist weg, weil er keinen Leser mehr hat.
- **Befund 5, der Satz bleibt stehen** — `src/lib/gruppen/warteschlange.ts`:
  - `aendere` und `rueckgaengig` setzen `satz` nicht mehr auf `null`.
  - `beantwortet` (gespeichert): `satz: ergebnis.message || z.satz`. Ein schlichtes „gespeichert“ ohne eigenen Satz schließt den vorigen also auch nicht mehr. Das war eine dritte Stelle mit derselben Wirkung, die der Befund nicht nennt: Ohne diese Änderung schlösse das stille „gespeichert“ des nächsten Tipps den Konfliktsatz eine Antwort später.
  - Neues Feld `satzArt: "fehler" | "hinweis"` im Zustand. Konflikt, abgelehnt und unbekannt ergeben „fehler“, gespeichert mit Satz (einschließlich `STAND_ABWEICHEND`) ergibt „hinweis“, ein gespeichert ohne Satz lässt die Art stehen. Nötig, weil die Seite die Art bisher in `satzArt.current` aus dem **letzten** Ergebnis ableitet. Bleibt ein Konfliktsatz stehen und kommt danach ein stilles „gespeichert“, würde der Konflikt sonst als Hinweis gefärbt.
  - Neu ist `schliesseSatz(z)`: `satz` wird `null`, sonst ändert sich nichts. Ohne Satz gibt es denselben Zustand zurück.
- **Befund 2, gesät losen auf dem aktuellen Stand**:
  - `src/lib/gruppen/regeln.ts`: `gesaeterZufall(samen): Zufall` (mulberry32). Im Repo gab es mulberry32 nur in Testskripten (`test-gruppen.mjs`, `test-gruppen-schreiben.mjs`, `test-analyse-nullkader.mjs`, erwähnt in `lib/analytics/noise.ts`), in `src/` keinen gesäten Generator; `ARCHITEKTUR.md` nennt keinen. Die Formel ist die der Testskripte. `test-gruppen.mjs` nimmt jetzt die lib-Funktion statt seiner eigenen Kopie, eine Kopie ist damit weg und keine dazugekommen.
  - `src/lib/gruppen/warteschlange.ts`: `losWoche(z, { spieler, zufall })` ruft die vorhandene Regel `verteileWoche` (keine zweite Verteilregel) auf `z.anzeige` auf, dann `aendere` über die gelosten Tage. Danach stehen die gelosten Tage in einem neuen Zustandsfeld `neuVerteilt: number[] | null`. Gibt es keinen Tag mit mindestens zwei Gruppen, kommt derselbe Zustand (`===`) zurück. `neuVerteilt` wird `null` bei jeder nächsten Änderung (`aendere`), bei Rückgängig, beim Verfallen (Konflikt, abgelehnt, unbekannt, abweichender Stand) und beim Übernehmen eines fremden Stands durch Neuladen. Dann wäre „Neu verteilt: …“ falsch. Ein „gespeichert“ lässt es stehen.
  - Warum die Tage im Zustand stehen: Im Updater gelost kann die Seite das Ergebnis nicht herausreichen, ein Ref im Updater wäre ein Nebeneffekt, und React ruft Updater oft erst beim nächsten Zeichnen. Aus `z.anzeige` des letzten Zeichnens gebildet, wiche der Satz im Grenzfall von Befund 2 ab, etwa bei einem neuen zweiten Gruppentag, der noch nicht gezeichnet ist.
- **Tests:**
  - `scripts/test-gruppen.mjs`: feste Folgen von `gesaeterZufall` für die Samen 0, 42 und 4294967295, mit Node aus der bisherigen Kopie gerechnet; zweiter Generator mit gleichem Samen gibt dieselbe Folge; NaN gilt als 0; 10 000 Werte in [0, 1).
  - `scripts/test-gruppen-schreiben.mjs`:
    - A, Befund 3: Satz wörtlich ausgeschrieben, nicht über die Konstante, für den Server ohne Antwort und für alle drei Rückfallprüfungen von `gruppenAntwort`;
    - E, Befund 5: sieben Prüfungen „E Satz: …“;
    - E, Befund 2: 14 Prüfungen „E Wochenlos: …“, dazu „E Startzustand“;
    - eine geänderte Erwartung (siehe Why);
    - 12 neue Gegenproben; zwei vorhandene Gegenproben auf den neuen Text umgestellt (`verfallen` hat einen Parameter mehr), ihre Zähne sind unverändert.

Why:
- Befund 3 (h): Dieselbe Lage soll denselben Satz bekommen, und der Satz des Servers ist der genauere. `UNBEKANNT` ist ein eingefrorenes Objekt. `beantwortet` und die Seite lesen es nur.
- Befund 5 (h): Der Kopfkommentar der Seite verspricht „bleibt stehen, bis sie geschlossen wird“. Die Warteschlange ist die Stelle, die den Satz hält, also wird es dort wahr. Dass Schließen eine Funktion braucht, folgt aus der Änderung selbst: Bleibt `z.satz` nach dem Schließen nur in der Seite verborgen (`meldungOffen = false`), ändert ein zweiter Konflikt mit demselben Wortlaut `z.satz` nicht. Der Effekt `[z.satz]` feuert dann nicht, und der zweite Konflikt bliebe **stumm**. Mit `schliesseSatz` steht nach dem Schließen `null` im Zustand, und jeder neue Satz ist eine Änderung (Prüfung „E Satz: derselbe Wortlaut nach dem Schließen steht wieder da“).
- Geänderte Erwartung „E zwei Tabs: B mit uebernommenem Stand speichert“: Bisher erwartete sie nach Konflikt, Tipp und Speichern `satz: null`, also genau das Verhalten, das Befund 5 als Fehler meldet. Sie ist auf `KONFLIKT_SATZ` umgestellt (das Kriterium widersprach der verlangten Änderung, gestrichen und hier vermerkt). Mit der alten Fassung von `aendere` wird sie rot (Gegenprobe „Befund 5: Tipp schliesst den Satz“).
- Befund 2 (h): Losen gehört auf den Stand, auf den auch geschrieben wird (`cur`). Gesät, weil ein Updater rein sein muss. Den Samen zieht die Seite außerhalb, jeder Aufruf des Updaters baut einen frischen Generator, also gibt der doppelte Aufruf im StrictMode dieselbe Woche.

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exitcode 0.
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte (22.3 s)`.
- `node scripts/test-gruppen-schreiben.mjs` (mit `ZEIGE=1`): `OK – 273 Pruefungen gruen (34 Gegenproben rot wie erwartet)`. Der erste Lauf war rot an genau einer Stelle, in meiner eigenen Gegenprobe: „Befund 3: Rueckfall ohne Form“ sollte auch „A Antwort STILL ohne Art“ rot machen. `{ ok: true, message: "" }` hat aber die Form und läuft in den **zweiten** Rückfall. Die Erwartung war falsch, nicht der Code. Die Prüfung steht jetzt bei der Gegenprobe des zweiten Rückfalls und wird dort rot.
- `node scripts/test-gruppen.mjs`: `83736/83736 gruen`.
- Kontrollen, je Änderung die Prüfung, die ohne sie rot wird (gelesen in der `ZEIGE=1`-Ausgabe, nicht nur am Exitcode):

  | Änderung | Gegenprobe (Ersetzung im echten Quelltext) | rot an |
  |---|---|---|
  | B3: erster Rückfall = `UNBEKANNT` | „Befund 3: Rueckfall ohne Form mit dem alten Satz“ | „A Antwort der Aktion undefined → unbekannt“ |
  | B3: zweiter Rückfall = `UNBEKANNT` | „Befund 3: Rueckfall falsche Art mit dem alten Satz“ | „A Antwort STILL ohne Art → unbekannt“, „A Antwort ok, aber Art konflikt → unbekannt“ |
  | B5: `aendere` ohne `satz: null` | „Befund 5: Tipp schliesst den Satz“ | „E Satz: bleibt nach dem naechsten Tipp“, „E zwei Tabs: B mit uebernommenem Stand speichert“ (und zwei weitere) |
  | B5: `rueckgaengig` ohne `satz: null` | „Befund 5: Rueckgaengig schliesst den Satz“ | „E Satz: bleibt nach Rueckgaengig“ |
  | B5: stilles gespeichert schließt nicht | „Befund 5: gespeichert ohne Satz schliesst den Satz“ | „E Satz: bleibt nach gespeichert ohne Satz“ |
  | B5: `satzArt` bleibt beim stillen gespeichert | „Befund 5: Art des Satzes vom letzten Ergebnis statt vom Satz“ | „E Satz: bleibt nach gespeichert ohne Satz“ |
  | B5: `schliesseSatz` | „Befund 5: schliesseSatz schliesst nicht“ | „E Satz: schliesseSatz raeumt nur den Satz“ |
  | B2: `losWoche` auf `z.anzeige` | „Befund 2: Wochenlos auf dem gespeicherten statt dem aktuellen Stand“ (Form des Befunds: Los auf einem älteren Stand) | „E Wochenlos: lost auf dem aktuellen Stand, die neue Gruppe bleibt“, „… gelost Montag und der neue Dienstag“ |
  | B2: gesät | „Befund 2: Zufall nicht gesaet“ (`Math.random` im Generator) | „E Wochenlos: zweimal mit demselben Samen auf demselben Stand = dasselbe (StrictMode)“ |
  | B2: `neuVerteilt` geräumt | „… naechste Aenderung laesst neuVerteilt stehen“, „… Verfallen laesst neuVerteilt stehen“ | „E Wochenlos: naechste Aenderung raeumt neuVerteilt“, „… Verfallen raeumt neuVerteilt“ |
  | Formel von `gesaeterZufall` | Mutation von Hand: `0x6d2b79f5` → `0x6d2b79f4` in `regeln.ts`, gelaufen, mit Edit zurückgesetzt | `test-gruppen.mjs`: `83763/83766 gruen, 3 ROT`, genau „gesaeterZufall(0/42/4294967295): feste Folge“; heil danach `83736/83736 gruen`. Die Gesamtzahl unterscheidet sich, weil die 3 000 Läufe ihre Kader mit dem Generator ziehen |

- Leser mechanisch gesucht (`grep -rn "gruppenAntwort|verteileWoche|losWoche|schliesseSatz|gesaeterZufall|satzArt|neuVerteilt|\.satz\b|meldungOffen" src`):
  - Die einzige Seite, die die Warteschlange und `gruppenAntwort` liest, ist `src/components/groups/GruppenSeite.tsx` (Z. 115/116/130/131/157/261–264/296/459/461).
  - Sonst kommt `gruppenAntwort` nur in einem Kommentar in `app/admin/groups/actions.ts` vor. Alle anderen Treffer auf `.satz` gehören zu fremden Typen.
  - `GruppenZustand` wird außer in `startZustand` nirgends als Literal gebaut; die Seite spreizt nur (`{ ...cur, unterwegs: true }`). Die neuen Pflichtfelder brechen also nichts, und tsc ist grün.
- `git status --short --untracked-files=all`: nur die fünf eigenen Dateien geändert (`scripts/test-gruppen{,-schreiben}.mjs`, `src/lib/gruppen/{regeln,schreiben,warteschlange}.ts`), nichts Neues im Repo.

**Für frontend** (`src/components/groups/GruppenSeite.tsx`). Bis dieser Durchgang da ist, bleiben die alten Zeilen in Betrieb; die Lücken stehen unter Punkt 4.

1. Wochenlos, im Updater:
   ```ts
   import { gesaeterZufall } from "@/lib/gruppen/regeln";
   import { losWoche, schliesseSatz } from "@/lib/gruppen/warteschlange";

   const zufallWoche = () => {
     vorTipp();
     const samen = Math.random() * 2 ** 32;              // AUSSERHALB des Updaters
     setZ((cur) => losWoche(cur, { spieler: verteilSpieler, zufall: gesaeterZufall(samen) }));
     zeigeWuerfel();
   };
   ```
   - Der Satz kommt aus dem Zustand, nicht aus `wocheSatz`: `z.neuVerteilt` (aufsteigend, `null` = kein Satz), Wortlaut wie bisher: `Neu verteilt: ${namen.length > 1 ? `${namen.slice(0, -1).join(", ")} und ${namen.at(-1)}` : namen[0]}` mit `namen = z.neuVerteilt.map((wd) => TAGE[wd - 1])`.
   - `z.neuVerteilt` geht von selbst weg bei der nächsten Änderung, bei Rückgängig und beim Verfallen. Für die anderen Fälle von `vorTipp` (Tagwechsel, `aendereGruppe`) bleibt es, falls er dort weg soll: `setZ((cur) => (cur.neuVerteilt ? { ...cur, neuVerteilt: null } : cur))`. `aendereGruppe` läuft ohnehin über `aendere` und räumt es dabei.
   - Gibt es keinen Tag mit zwei Gruppen, gibt `losWoche` denselben Zustand zurück, ohne Schreiben und ohne Satz. Die Sperre des Knopfs (`tageMitMehreren.length === 0`) bleibt, wie sie ist.
   - `zufallTag` hat dieselbe Form (`Math.random` im Updater). Empfehlung: ebenso `const samen = Math.random() * 2 ** 32;` außerhalb, im Updater `zufall: gesaeterZufall(samen)`. Ein falsches Ergebnis entsteht dort heute nicht, weil auf `cur` gelost wird; es geht nur um die Reinheit des Updaters.
2. Satz der Warteschlange, ohne eigenen Merker in der Seite:
   - `meldungOffen`, `setMeldungOffen`, den Effekt `[z.satz]` und den Ref `satzArt` streichen.
   - Zeigen, wenn `z.satz` gesetzt ist: `meldung={{ ok: z.satzArt === "hinweis", hinweis: z.satzArt === "hinweis", message: z.satz }}`, Abstand unten `z.satz ? "pb-28" : ""`.
   - „×“ ruft `setZ(schliesseSatz)`.
   - Die Zeile `satzArt.current = antwort.ok ? "hinweis" : "fehler";` im Schreib-Effekt fällt weg.
3. `gruppenAntwort` ruft die Seite unverändert auf. Netz weg zeigt jetzt den Satz des Servers.
4. **Übergang, bis frontend das umgesetzt hat** (aus dem Diff dieses Durchgangs gefolgert, nicht am Gerät gesehen):
   - Ein Tipp schließt den Satz nicht mehr, wie gewollt.
   - Schließt der Trainer einen Satz mit „×“ und kommt danach ein Satz mit **demselben** Wortlaut (zweiter Konflikt), bleibt die Meldung zu, weil sich `z.satz` nicht ändert.
   - Nach einem stillen „gespeichert“ färbt der Ref `satzArt` einen stehenden Konfliktsatz als Hinweis.
   - Beides heilt Punkt 2; bis dahin gehört dieser Stand nicht in einen Merge ohne den frontend-Durchgang.

**`ARCHITEKTUR.md`, nur was von Durchgang 2 abweicht** (für docs):
- Zeile „Wie werden die Spieler eines Tages … verteilt …“ (`lib/gruppen/regeln`): nach `verteileWoche (…)` ergänzen: `, gesaeterZufall (mulberry32; die Seite zieht den Samen außerhalb des Updaters, damit der doppelte Aufruf im StrictMode dasselbe lost)`. Bei „Prüfung“ ergänzen: `feste Folgen von gesaeterZufall`.
- Zeile „Wie schreibt die Seite Gruppen ganze Tage …“ (`lib/gruppen/schreiben`): `gruppenAntwort (fehlende Antwort = unbekannt, wie lib/aktionsAntwort)` ersetzen durch `gruppenAntwort (fehlende oder unverständliche Antwort = UNBEKANNT, derselbe Satz wie der Server)`.
- Zeile „In welcher Reihenfolge schickt die Seite Gruppen ihre Änderungen …“ (`lib/gruppen/warteschlange`): vor „Prüfung“ ergänzen: `; der Satz (satz, satzArt) bleibt, bis schliesseSatz oder ein neuer Satz kommt, kein Tipp, kein Rückgängig und kein stilles „gespeichert“ räumt ihn; losWoche lost über verteileWoche auf dem aktuellen Zustand, die gelosten Tage stehen in neuVerteilt, bis die nächste Änderung, Rückgängig oder ein Verfallen kommt`.

Questions raised: none. Ob `neuVerteilt` beim Tagwechsel stehen bleibt, entscheidet frontend (Punkt 1). Der Befund nennt es nicht.

Nebenbei gesehen, nicht gemacht (Befund für den Lead, Vorschlag class h): `GruppenSeite.tsx:184` `tageMitMehreren` beantwortet „welche Tage werden gelost“ ein zweites Mal neben `verteileWoche` (`tag.length < 2`). Heute gleich, aber eine zweite Antwort. Files: `src/components/groups/GruppenSeite.tsx`, `src/lib/gruppen/regeln.ts`. Size: S. Eine Funktion `tageZumLosen(gruppen)` in `regeln.ts`, von beiden gerufen, wäre die Form.

Blockers: none

Blocked tool calls: none

## Frontend report — ath-pz7.12 (Durchgang 4: Befunde 1, 2, 4, 5, 6 aus critical-diff-1)

Did:
Geändert sind nur `src/components/groups/GruppenSeite.tsx` und `src/components/groups/GruppeBearbeiten.tsx`. Nichts committet.

1. **Befund 1 (Klasse a): In-App-Navigation mit ausstehenden Schreiben** (`GruppenSeite.tsx`)
   - Ein Klick-Lauscher in der Capture-Phase am `document`. Er läuft vor jedem `onClick` der Links, auch vor dem von Next, und hält den Tipp mit `preventDefault` und `stopImmediatePropagation` an, solange `z.ausstehend` nicht leer ist.
   - Die Zeile unten sagt dann „Speichert noch. Danach geht es weiter.“ (statt „Speichert …“).
   - Sobald nichts mehr aussteht, tippt die Seite **dasselbe Element** noch einmal an (`el.click()` mit einem Durchlass-Merker). Das ist dieselbe Wirkung wie ohne Warten: Next-Link, `replace`, Scroll und `onClick` der Seitenleiste bleiben erhalten. Ist das Element inzwischen weg, geht es mit `router.push` zum selben Ziel, bei fremdem Ursprung mit `location.assign`.
   - Scheitert ein Schreiben (Konflikt, abgelehnt, unbekannt, fremder Stand), steht danach `z.neuLesen`. Dann wird der Halt verworfen: Die Seite bleibt, und der Satz der Warteschlange steht da.
   - Ein zweiter Tipp tauscht das Ziel (`setHalt` überschreibt).
   - Es geht ungehindert durch: Tipp mit Strg, Umschalt, Alt oder Befehl; Mitteltaste und alles außer linker Taste; `target` ungleich `_self`; `download`; `mailto:` und `tel:`; ein Link auf dieselbe Adresse (nur ein anderer Anker).
   - Der Lauscher wird mit der Komponente entfernt. Ein Link außerhalb verhält sich wie vorher, sobald nichts aussteht oder die Komponente weg ist.
   - Der Kopfkommentar sagt jetzt, was gilt und was nicht (siehe „Zurück“ unten).
   - `beforeunload` bleibt für Neuladen und Tab schließen.
2. **Befund 2:** `zufallWoche` ruft `losWoche(cur, { spieler, zufall: gesaeterZufall(samen) })` im Updater. `zufallTag` nimmt ebenfalls einen Samen, der außerhalb gezogen wird. Der Satz „Neu verteilt: …“ kommt aus `z.neuVerteilt`; `wocheSatz` als eigener Zustand ist weg. `vorTipp` räumt `neuVerteilt` weg (Tagwechsel, Gruppenwahl). `verteileWoche` wird in der Seite nicht mehr gerufen.
3. **Befund 5:** `meldungOffen`, der Ref `satzArt`, der Effekt auf `z.satz` und die Zeile im Schreib-Effekt sind gestrichen. Die Meldung kommt aus `z.satz` und `z.satzArt`, „×“ ruft `setZ(schliesseSatz)`, der Abstand unten hängt an `z.satz`.
4. **Befund 4:** `Feld` merkt sich `gespeichert` beim Fokus (`beimFokus`). Hat es sich bis zum Verlassen geändert, wird nichts übernommen. Der gespeicherte Wert kommt ins Feld, dazu der Satz „Der Name / Die Uhrzeit / Die Dauer wurde inzwischen woanders geändert. Hier steht jetzt der gespeicherte Wert; deine Eingabe wurde nicht übernommen.“ (über `melde`, also dieselbe Stelle wie die anderen Eingabesätze). Steht im Feld schon der neue gespeicherte Wert, gibt es weder Schreiben noch Satz.
5. **Befund 6:** Bei leerer Dauer steht unter dem Dauerfeld sichtbar „Live rechnet mit 45 Minuten.“. Die Zahl kommt aus `DEFAULT_DURATION_MIN`; der Hinweis hängt am gespeicherten Wert (`dauer == null`). Die Kopfzeile des Editors ist dafür `items-start` statt `items-center`.
6. Der Satz für Gruppen ohne Wochentag bleibt, wie in Durchgang 3 vorgeschlagen.
7. `tageMitMehreren` bleibt (steht als Befund beim Lead).

Why:
- Befund 1: `beforeunload` kennt nur das Verlassen des Dokuments. Ein Link von Next tauscht die Seite, und die Warteschlange ginge mit der Komponente verloren. Der Lauscher am Dokument ist die einzige Stelle, die vor jedem Link-Handler liegt (Seitenleiste, Reiter, Mannschaft in der Leiste, Links in der Seite). Das Wiederholen des Klicks auf dasselbe Element hält das Verhalten gleich, ohne dass die Seite die Ziele der Leiste kennen muss.
- Befund 4: Der Feldtext antwortet auf einen Stand, den es nicht mehr gibt. Würde er geschrieben, wäre die fremde Änderung weg, und 0175 meldete keinen zweiten Konflikt, weil der bekannte Stand schon der übernommene ist.
- Die Wortwahl „woanders geändert“ folgt dem Fix-Vorschlag des Befunds. Im Probelauf kam die Änderung von einem eigenen, gescheiterten Schreiben (siehe Evidence); der Satz ist dann etwas zu weit gefasst, aber nicht falsch („inzwischen geändert“ allein wäre genauer. Entscheidung Lead).

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exit 0.
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte (40.0 s)`.
- `node scripts/check.mjs design`: `GRUEN – tsc und 2 Testskripte (11.0 s)`.
- `node scripts/check.mjs ladezeit`: `GRUEN – tsc und 1 Testskripte (9.3 s)`.
- `scripts/stack-env.sh npx next build`: Exit 0, `✓ Compiled successfully`, 72 Seiten. `/admin/groups`: **8.55 kB, First Load 110 kB** (Durchgang 3: 7.82 kB / 110 kB; +0.73 kB Seite, First Load gleich).
- **Mutationen/Gegenproben für die Bauteile: keine.** Die Skripte kompilieren kein JSX; eine Seite ohne den Lauscher bliebe in allen Skripten grün. Belegt ist die Verdrahtung nur durch den Durchlauf unten. Das Verhalten ist nicht als Test festgehalten.
- **Mein Durchlauf am Gerät** (Port 3112, Konto `lokal.at`, nur Mannschaft U21, eigener Browser, Desktop-Fenster; das Netz wurde **in der Seite** verlangsamt, indem `window.fetch` für Server-Aktionen um 1.5 bis 6 s verzögert bzw. mit `TypeError` abgewiesen wurde, kein echtes Throttling des Browsers):
  - **Vier Tipper, dann Seitenleiste (2.5 s je Schreiben):** „+ Gruppe“, vier Spieler, dann „Monitoring“. Die Seite blieb auf `/admin/groups`, die Zeile sagte „Speichert noch. Danach geht es weiter.“, nach dem letzten Schreiben wechselte sie von selbst zu `/admin/monitoring/uebersicht`. Neu geladen: Gruppe 2 hat 4 Spieler, Mannschaft 10 (vorher 14): **alle vier gespeichert**. Zahl der Schreib-Aufrufe in der Seite: 6 für fünf Schreiben; den sechsten habe ich nicht aufgeklärt (vermutlich ein Aufruf der Monitoring-Seite; in einem späteren Lauf gab es 2 Aufrufe für 2 Tipper).
  - **Zweiter Tipp tauscht das Ziel:** zwei Spieler, „Monitoring“, dann „Analyse“: Ziel `/admin/analyse`, 2 Schreib-Aufrufe für 2 Tipper, beide gespeichert.
  - **Scheiterndes Schreiben:** Netz-Ausfall in der Probe (`TypeError`), ein Tipper, dann „Monitoring“. Die Seite blieb auf `/admin/groups`, Satz „Ergebnis unbekannt: Ob gespeichert wurde, ließ sich nicht feststellen. Bitte nach dem Neuladen prüfen.“ (der eine Satz für beide Wege, Befund 3 von backend), die Anzeige sprang auf den gespeicherten Stand zurück (Samuel Kraus wieder in „Mannschaft“). Der Link wurde nicht nachgeholt.
  - **Durchgelassen** (synthetische Klicks auf eingefügte Links, während ein Schreiben ausstand; ein Zuhörer am `window` zeigte, welche Klicks ankamen): Strg-Klick, Meta-Klick, `target=_blank`, `download`, gleiche Seite mit Anker und `mailto:` kamen sofort an. Nur der normale Link nicht; er kam erst **nach** dem Schreiben an (ein Aufruf, also einmal nachgeholt).
  - **„Zurück“ des Browsers lässt sich nicht halten.** Ablauf: im selben Dokument von der Gruppenseite weg und wieder hin gewechselt (Planung, Gruppen), zwei Spieler angetippt (3 s je Schreiben), dann `history.back()`. Ergebnis: Die Seite ging **sofort** zur vorigen Seite. Es lief genau **1 Schreib-Aufruf** (der schon unterwegs war); das zweite Schreiben wurde nie gesendet. Neu geladen: der erste Tipper (Samuel Kraus) war gespeichert, der zweite (Theo Lang) nicht, **ohne Satz**. Das ist derselbe Verlust wie im Befund, nur über „Zurück“ (und „Vor“). Im Lauf davor war „Zurück“ zu einem **anderen Dokument** (nach einem harten Laden) ein Dokumentwechsel; ob `beforeunload` dort gefragt hätte, ließ sich mit dem Werkzeug nicht erkennen (das Werkzeug beantwortet Dialoge nicht), und ich sage dazu nichts.
  - **Feld mit Fokus (Befund 4):** Name der Gruppe auf „Anna“, Tab (Schreiben unterwegs, 5 s, scheitert). Feld wieder angeklickt, „Bob“ getippt. Nach dem Scheitern stand die Anzeige auf „Mannschaft“, das Feld zeigte weiter „Bob“. Tab: das Feld zeigt „Mannschaft“, **kein neues Schreiben** (Aufrufzähler unverändert), Satz „Der Name wurde inzwischen woanders geändert. Hier steht jetzt der gespeicherte Wert; deine Eingabe wurde nicht übernommen.“ Der Wechsel kam hier von einem eigenen gescheiterten Schreiben, nicht von einem zweiten Tab. **Nicht gesehen:** der Weg mit zwei Tabs und echtem Konflikt, und Uhrzeit sowie Dauer in diesem Fall (derselbe Code in `Feld`, aber nicht einzeln am Gerät).
  - **Hinweis zur Dauer (Befund 6):** Dauer geleert (Backspace, Tab): Feld „offen“, unter dem Feld „Live rechnet mit 45 Minuten.“; mit Dauer 60 war der Hinweis weg. Aussehen im Screenshot gesehen (Desktop, eine Zeile unter dem Dauerfeld, Ausrichtung oben bündig).
  - **Woche zufällig (Befund 2):** Satz „Alle verteilt · Neu verteilt: Mittwoch“ kam aus dem Zustand; beide Gruppen am Mittwoch 7/7, der Verletzte (Linus Winter) blieb, wo er war. Die Gegenprobe zu StrictMode und zu einem noch nicht gezeichneten Schritt (Befund 2 im engen Sinn) habe ich am Gerät nicht erzeugt; das deckt `test-gruppen-schreiben.mjs` bei backend ab.
  - Beim Tastendrücken ging ein Versuch mit `Control+a`, Backspace nicht durch (Dauer blieb 90); mit Klick, zwei Backspace und Tab ging es. Ich führe es auf das Werkzeug zurück (Tastenkürzel am Mac), nicht auf die Seite. Nicht weiter untersucht.
- Gesehen und **nicht geändert:** Im Dauer-Block überdecken die Pfeile des Zahlenfeldes bei Hover das „min“ (Screenshot, Desktop). Das war schon in Durchgang 3 so (Feld `w-16`, „min“ mit `-ml-1`); gehört nicht zu den Befunden, Vorschlag unten.
- Der Server auf Port 3112 ist gestoppt (`lsof` auf 3112: keine Ausgabe), Tab geschlossen, mein Browserprofil gelöscht.

Questions raised:
- „Zurück“ des Browsers (und „Vor“, ⌘K, Abmelden): nicht gehalten. Soll das so bleiben oder ein eigener Befund werden? Das Wiederholen eines Tipps in der History (`pushState` mit Wächter) wäre möglich, ist aber ein Eingriff in die Navigation von Next und gehört nicht in diese Seite allein. Ich habe nichts versprochen und nichts gebaut. → offen, Entscheidung Lead.
- Die Wortwahl „woanders geändert“ bei Befund 4 (siehe Why) → offen.

Blockers: none

Blocked tool calls: none. Hinweise ohne Sperre:
- Ein `orca click` mit Selektor `button:has-text(…)` endete mit Exit 1 ohne Meldung; ich habe denselben Klick per `orca eval` gemacht.
- Mehrere Befehle in diesem Durchgang waren Python-Aufrufe mit Heredoc für die Dateiänderung (`python3 - <<'EOF'`); keiner wurde abgewiesen.

Leftovers / was niemand gesehen hat:
- **Gesehen von niemandem:** echtes iPad und iPad quer, Android, Safari (die Seitenleiste auf Touch: `SideRail` hat eigene `onClick`-Logik für Touch, `isTouch()`; mein Lauscher hält den Tipp davor an. Am Gerät mit Touch **nicht** geprüft: ein Tipp auf einen Eintrag der Leiste, der nur aufklappt, ohne zu navigieren, würde auch gehalten, wenn der Eintrag ein `a[href]` ist und etwas aussteht. Er klappt dann erst nach dem Speichern auf). Ebenso ungeprüft: Link in der Seite selbst (kein solcher in der Seite außer „Neu laden“ in den Fehlerzuständen).
- **Wege, die der Lauscher nicht fängt:** Browser-„Zurück“/„Vor“ (Verlust belegt, s. o.), ⌘K (`router.push` in `CommandPalette`), Abmelden (Formular), Mannschaftsauswahl in der Kopfzeile der Seite (ist gesperrt, solange etwas aussteht). Nicht in meinen Pfaden: Bauteile außerhalb von `src/components/groups/**`.
- **Daten, die ich in U21 geändert habe** (nur U21, `2c4fe0ba-0c39-42bd-aeda-8cbdc3146182`; Lead stellt aus dem Backup wieder her): Mittwoch hat zwei Gruppen („Mannschaft“ mit Dauer leer, „Gruppe 2“ 20:30 bis 21:30), nach „Woche zufällig“ 7/7 verteilt; mehrere Spieler wurden hin und her geschoben (Zwischenstände wie „4 ohne Gruppe“). Dienstag und Donnerstag unberührt.
- **Im Worktree:** nur die zwei Dateien oben (`git status --short`: `M` auf beiden, sonst nichts); `.next/` vom Build ist nicht in git. Im Scratch habe ich nichts abgelegt außer diesem Bericht; der Screenshot lag im Orca-Temp und ist nicht abgelegt.
- **Für den Lead:**
  - Ein Befund (Klasse h, Größe S, Vorschlag): „Zurück“ des Browsers verwirft ausstehende Schreiben still (belegt, s. o.). Dateien: `src/components/groups/GruppenSeite.tsx`.
  - Ein Befund (Klasse h, Größe S, Vorschlag): „min“ im Dauer-Block überdeckt bei Hover die Pfeile des Zahlenfeldes. Datei: `src/components/groups/GruppeBearbeiten.tsx`.
  - `ARCHITEKTUR.md` (docs): keine neue Zeile in `lib/` von mir; die Seite braucht keinen Eintrag.

## Backend report — ath-pz7.12 (Durchgang 4: leereRest)

Did:
- `src/lib/gruppen/warteschlange.ts`: neu `leereRest({ zustand, laufend, senden }): Promise<{ gesendet; fehler }>` und der Typ `Laufendes { nr; antwort: Promise<GruppenErgebnis> }` (dieselbe Form wie im Entwurf des Frontends). Kopfkommentar der Datei um einen Absatz ergänzt. Benutzt nur `starte`, `alsEingabe`, `beantwortet`, `gruppenAntwort` und `UNBEKANNT`; keine eigene Regel daneben.
  - `laufend` wird zuerst abgewartet (Wurf → `gruppenAntwort(undefined)` = „Ergebnis unbekannt“) und mit `beantwortet` eingetragen; es wird nie gesendet.
  - Steht danach noch ein Schreiben als `unterwegs`, oder nennt `laufend` ein Schreiben, das noch aussteht (nicht vorn): Die Antwort ist hier nicht zu haben, also wird nichts gesendet; `fehler` = Satz der Warteschlange nach `beantwortet(z, kopf.nr, UNBEKANNT)` (= „Ergebnis unbekannt …“). Das deckt `laufend = null` bei `unterwegs` und eine falsche Nummer.
  - Eine veraltete Nummer (schon beantwortet) bei nichts unterwegs ändert nichts; dann geht der Rest normal.
  - Schleife: `starte` → `alsEingabe` → `senden` (Wurf = unbekannt) → `beantwortet`. Schluss, sobald `beantwortet` verfallen lässt (`neuLesen`): Konflikt, abgelehnt, unbekannt, Wurf, Antwort ohne Form und „gespeichert“ mit vom Soll abweichendem Stand (Regel 5, Satz `STAND_ABWEICHEND`). `fehler` = `z.satz`. Ein Satz/`neuLesen` von vor dem Leeren zählt nicht.
  - Wirft nie: äußerer Fang für einen kaputten Zustand → `UNBEKANNT_SATZ`.
- `scripts/test-gruppen-schreiben.mjs`: Teil F (19 Prüfungen) und 8 neue Gegenproben; die Gegenprobe „Regel 1“ muss jetzt auch an F (e) rot werden.

Why:
- Frontend-4 belegt den stillen Verlust über „Zurück“. Die Funktion liegt in `lib/`, damit sie ein Testskript hat; die Seite übergibt Zustand, laufendes Schreiben und die Aktion.
- Fall `unterwegs` ohne Antwort: Das nächste Schreiben trägt das Soll des laufenden als bekannten Stand. Kam das laufende nicht an, gibt es einen Konflikt (nichts kaputt, aber unnötig); kam es an, wäre alles gut. Niemand weiß es. Deshalb nichts senden und „Ergebnis unbekannt“ sagen, statt still nichts zu tun oder das laufende erneut zu senden.

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exit 0.
- `node scripts/test-gruppen-schreiben.mjs`: `OK – 321 Pruefungen gruen (42 Gegenproben rot wie erwartet)` (vorher 34 Gegenproben).
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte (36.4 s)`.
- Die Tests aus dem Auftrag und die Gegenprobe, an der jeder rot wird (mit `ZEIGE=1` gelesen):
  - (a) vier in Reihenfolge, höchstens eines zur Zeit: „alle auf einmal gesendet“ (`Promise.all`) → rot an „F (a) hoechstens eines zur Zeit“.
  - (b) laufendes nicht erneut gesendet, sein Konflikt hält den Rest (0 Aufrufe): „Antwort des laufenden nicht abgewartet“ → rot an F (b) Konflikt, F (b) gespeichert (3 übrige), F (b) ohne unterwegs, F (e). „unterwegs ohne Antwort still verworfen“ → rot an den F-(b)-Fällen mit `laufend` null bzw. falscher Nummer. „laufend für ein späteres Schreiben wird gesendet“ → rot an seinem Fall. Laufendes wirft: F (b) prüft 0 Aufrufe und Satz „unbekannt“.
  - (c) konflikt, abgelehnt, unbekannt, Wurf (dazu Antwort ohne Form, fremder Stand) beim zweiten: 2 Aufrufe, Satz. „Fehlschlag nur übersprungen“ → rot an konflikt/abgelehnt/unbekannt/Wurf (4 Aufrufe). „Satz nicht weitergegeben“ → rot an allen sechs.
  - (d) nichts aussteht: 0 Aufrufe, `fehler` null, auch nach einem alten Konflikt mit Satz und `neuLesen`: „alter Satz als Fehler dieses Leerens“ → rot.
  - (e) `bekannt` jedes Schreibens = `stand` der vorigen Antwort (Attrappe gibt `stand` in anderer Reihenfolge zurück; dazu ein Lauf über die echte Aktion gegen die Nachbildung von 0175: 4 Aufrufe insgesamt, kein Konflikt, Datenbank = Anzeige): Gegenprobe „Regel 1: bekannt = gespeichert statt Anzeige“ in `aendere` → rot an beiden F-(e)-Prüfungen.
  - Wirft nie: „wirft an kaputtem Zustand“ → rot.
- **Bewusst nicht abgedeckt:** Entfernt man nur den inneren Fang in `antwortVon`, bleibt alles grün (vorübergehend als Gegenprobe eingetragen, Ergebnis „rot: “ leer, danach wieder entfernt). Der äußere Fang liefert dann dasselbe Ergebnis (`gesendet` wie gehabt, `UNBEKANNT_SATZ`); die beiden Wege sind von außen nicht zu unterscheiden. Die Reihenfolge (a) wird geprüft, aber keine Gegenprobe vertauscht sie (`starte` nimmt immer das vordere).
- Nicht geprüft: ob die Seite `leereRest` richtig anschließt (frontend, device). `leereRest` arbeitet auf einer eigenen Kopie des Zustands; verarbeitet die Seite die Antwort des laufenden Schreibens zusätzlich selbst, ändert das an der Datenbank nichts, aber die Seite darf danach aus ihrem Zustand nichts mehr senden.

Aufrufer (grep `leereRest` in `src`):
- `src/components/groups/GruppenSeite.tsx:8` importiert noch aus `@/components/groups/leereRest` (unversionierter Entwurf des Frontends, nicht von mir). Der Entwurf weicht in zwei Punkten ab: (1) `await opt.laufend.antwort` ohne Fang – wirft die Antwort, wirft `leereRest`; (2) wenn `laufend` null ist oder eine andere Nummer hat, der Zustand aber `unterwegs` sagt, liefert `starte` null und der Entwurf gibt `{ gesendet: 0, fehler: null }` zurück: Der Rest geht still verloren, ohne Satz. Vorschlag an frontend: Import auf `@/lib/gruppen/warteschlange` umstellen (Signatur und `Laufendes` gleich) und den Entwurf löschen.

Zeile für `ARCHITEKTUR.md` (docs-Durchgang; bisher hat `lib/gruppen` dort keine Zeile, sie sollte in die Zeile der Warteschlange, sobald es sie gibt):
| Was geschieht mit ausstehenden Gruppen-Schreiben, wenn die Seite verlassen wird? | `lib/gruppen/warteschlange.leereRest` (ohne React; Aktion als Parameter) — sendet den Rest nacheinander mit `starte`/`alsEingabe`/`beantwortet`/`gruppenAntwort`; das laufende Schreiben geht nie erneut hinaus, seine Antwort entscheidet über das nächste; ist es laut Zustand unterwegs, aber seine Antwort nicht zu haben, wird nichts gesendet („Ergebnis unbekannt“); Schluss beim ersten Ergebnis, das die Warteschlange verfallen lässt (Konflikt, abgelehnt, unbekannt, Wurf, fremder Stand), `fehler` ist ihr Satz; wirft nie. Keine eigene Frist: hängt die Aktion, hängt das Leeren. Test `test-gruppen-schreiben.mjs` Teil F |

Questions raised: none

Blockers: none

Blocked tool calls: none. (Einmal eine Pipe `… 2>&1 | grep …` benutzt, entgegen dem Hinweis „ein Befehl je Aufruf“; sie lief ohne Rückfrage.)

Leftovers: keine Dateien angelegt außer diesem Bericht; geändert nur `src/lib/gruppen/warteschlange.ts` und `scripts/test-gruppen-schreiben.mjs`. Der vorübergehende Gegenprobe-Eintrag „TEMP“ ist wieder entfernt (letzter Lauf ohne ihn: GRUEN). Nichts läuft.

## Frontend report — ath-pz7.12 (Durchgang 5: der Rest von Befund 1)

Did:
Geändert sind nur `src/components/groups/GruppenSeite.tsx` und `src/components/groups/GruppeBearbeiten.tsx`. Nichts committet. Mein Entwurf `src/components/groups/leereRest.ts` ist gelöscht; die Seite importiert `leereRest` und `Laufendes` aus `@/lib/gruppen/warteschlange` (Commit bb84251, backend).

1. **Verlassen auf einem Weg, der sich nicht halten lässt** (Zurück/Vor, ⌘K, jedes `router.push` von aussen), `GruppenSeite.tsx`:
   - `zRef` spiegelt den Zustand sofort (jede Änderung geht über `setzeZ`, das `zRef` setzt und danach `setZ` ruft). Beim Aufräumen des Effekts steht damit der Rest genau so da, wie er ist, auch wenn noch nichts gezeichnet wurde.
   - Der Ref `laufend` hält `{ nr, antwort }` des Schreibens, das unterwegs ist. Die Seite löscht ihn im selben Zug, in dem sie die Antwort einträgt.
   - Beim Aufräumen: Steht etwas aus, ruft die Seite `leereRest({ zustand: zRef.current, laufend: laufend.current, senden: setzeGruppenTage })`. `abgegeben.current = true` verbietet der Seite danach jedes Senden (Sende-Effekt und Antwort-Fortsetzung prüfen es). `abgegeben` wird **nie** zurückgesetzt. Damit ist ein erneutes Einhängen derselben Komponente (StrictMode, Fast Refresh) kein zweiter Absender.
   - StrictMode: Das Aufräumen nach dem ersten Einhängen findet nichts Ausstehendes vor und tut nichts. Eine Gegenprobe im Entwicklungsmodus lief mit (alle Läufe unten sind `next dev`, StrictMode an).
   - **Was ich in Next 14.2.35 gelesen habe** (`node_modules/next/dist/shared/lib/router/action-queue.js`, `client/app-call-server.js`, `router-reducer/reducers/server-action-reducer.js`, `server/app-render/action-utils.js`):
     - Eine Navigation (`ACTION_NAVIGATE`, bei Zurück/Vor `ACTION_RESTORE`) setzt die gerade laufende Server-Aktion auf `discarded` und startet sofort. Der `fetch` der Aktion wird nicht abgebrochen. `serverActionReducer` ruft weiter `resolve(actionResult)`, nur der Router-Zustand wird verworfen. Danach liest Next einmal neu (`needsRefresh`).
     - `callServer` benutzt den globalen Dispatcher des AppRouters, und der bleibt über Seitenwechsel bestehen. Eine nach der Navigation gestartete Aktion läuft also hinter der Navigation, gegen die neue Adresse. Der Server reicht sie über `selectWorkerForForwarding` an die Seite weiter, die die Aktion kennt.
     - Gelesen, nicht erzeugt: Scheitert der `fetch` einer verworfenen Aktion, ruft Next `runRemainingActions` trotzdem. Das ist ein Next-Fehler bei Netzausfall; mein Leeren hält dann ohnehin an.
   - Alles Obige am Gerät bestätigt (Evidence).
2. **Rückkehr, während das Leeren läuft.** Am Gerät gesehen (Zurück, nach 0,6 s Vor, vier Schreiben zu je 3 s): Die Seite liest einen **älteren** Stand. Die Anzeige zeigt zuerst den Stand von vor den vier Tippern, etwa 12 s lang, und springt dann auf den gespeicherten Endstand. Das stand vorher ohne jeden Hinweis da. Neu: Die Zeile sagt „Speichert noch, was du eben angetippt hast …“, solange für diese Mannschaft ein Leeren läuft (modulweiter Zähler `leert`), und wenn es zu Ende ist, liest die Seite neu (`neuLesen`). Ein Tipp in dieser Zeit geht mit dem Stand, den der Trainer sah. Am Gerät: Tipp auf Theo Lang nach 2,5 s ergab „Nicht gespeichert: Diese Gruppen wurden inzwischen woanders geändert. Hier steht jetzt der gespeicherte Stand.“ (Konflikt von 0175, Satz der Warteschlange von backend), der Tipp ist **nicht** gespeichert und die Anzeige zeigt den gespeicherten Stand. Also ein Konflikt mit Satz, kein stilles Überschreiben. Der Satz sagt „woanders“, obwohl die Änderung vom selben Trainer kam (Wortlaut liegt bei backend, nicht in meinen Pfaden).
3. **Scheitert das Leeren nach dem Verlassen.** Es gibt im Projekt keine Stelle ausserhalb der Gruppenseite, die einen Satz zeigen kann (kein Toast, kein Bus; `grep` nach `Toast|BroadcastChannel|sessionStorage` findet nichts Brauchbares). Ich habe **keine neue Stelle gebaut**, aber der Satz wird gemerkt (modulweit je Mannschaft, `verloren`) und steht beim nächsten Öffnen der Gruppenseite dieser Mannschaft da (oder sofort, wenn sie schon wieder offen ist), als feste Meldung: „Beim Verlassen der Seite konnte nicht alles gespeichert werden. <Satz der Warteschlange>“. Am Gerät: Zurück nach drei Tippern, das zweite Schreiben mit `TypeError` abgewiesen: das dritte wurde **nicht** gesendet (2 Aufrufe); bei „Vor“ stand der Satz „… Ergebnis unbekannt: Ob gespeichert wurde, ließ sich nicht feststellen. Bitte nach dem Neuladen prüfen.“ da, die Anzeige war der gespeicherte Stand (Tipper 1 gespeichert, 2 und 3 nicht). **Die Lücke:** Kommt der Trainer nicht zur Gruppenseite zurück, sieht er den Satz nie. Und ein Neuladen des Dokuments löscht ihn (modulweit, nicht gespeichert). Wenn HG das nicht reicht, braucht es eine Stelle im Rahmen der App (ausserhalb `src/components/groups/**`).
4. **Wortlaut Befund 4**, `GruppeBearbeiten.tsx`: „Der Name wurde inzwischen geändert. Hier steht jetzt der gespeicherte Wert; deine Eingabe wurde nicht übernommen.“ (ebenso „Die Uhrzeit“, „Die Dauer“). Die Prüfung heisst jetzt `inzwischenGeaendert`, die Eigenschaft `geaendert` (vorher `woanders…`).
5. **Kopfkommentar** der Seite: sagt jetzt, was gehalten wird (Links der App), was beim Verlassen geleert wird (Zurück/Vor, ⌘K, jedes `router.push`), was Next dazu tut, was bei Scheitern und bei Rückkehr geschieht, und was **nicht** gilt: Neuladen, Tab schliessen, Adresse eintippen, Link nach aussen (`beforeunload` fragt; wer „Verlassen“ sagt, verliert den Rest, kein Weg zum Halten) und der Abmelde-Knopf (Formular, wird nicht gehalten; beendet er die Sitzung vor dem Leeren, scheitert dieses an der Anmeldung).
6. **„min“ und die Pfeile des Zahlenfeldes:** Es war eine Klasse: `-ml-1` am „min“ entfernt. Gemessen bei Hover: rechte Kante des Feldes 829.4, linke Kante von „min“ 829.4 (Abstand 0), im Screenshot (Desktop, Hover) liegen Pfeile und „min“ nebeneinander ohne Überdeckung. Eng, aber lesbar; keine Gestaltungsprüfung durch device.
7. `leereRest` in `lib/`: ja (der Lead hat backend damit beauftragt). Meine Rückfrage kam zunächst ohne Antwort (Koordinator war gestoppt); ich hatte inzwischen einen Entwurf in `src/components/groups/leereRest.ts` gebaut und Zurück/⌘K damit am Gerät geprüft. Der Entwurf ist ersetzt und gelöscht; die Läufe zu Rückkehr, Scheitern und der gehaltene Link mit der lib-Fassung sind unten.

Why:
- Der Verlust über „Zurück“ war in frontend-4 belegt, und `beforeunload` kennt nur das Verlassen des Dokuments. Zurück/Vor/⌘K lassen sich nicht abfangen, ohne in die Navigation von Next einzugreifen (frontend-4, Frage). Also wird nicht gehalten, sondern fertiggeschrieben, mit denselben reinen Funktionen wie die Seite. Next bricht die Aktion bei der Navigation nicht ab und führt eine danach gestartete Aktion aus, daher geht das ohne Eingriff in Next.
- `zRef` statt `z` aus dem Zeichnen: Ein Schreiben, das schon beantwortet ist, deren Zustand aber noch nicht gezeichnet wurde, darf nicht noch einmal hinaus. Darum löscht die Seite `laufend` im selben Zug, in dem sie `zRef` ändert (backends Fall „unterwegs ohne Antwort“ ist deshalb im Betrieb nicht erreichbar: `unterwegs` und `laufend` werden im Sende-Effekt nacheinander ohne Pause gesetzt).
- Die Zeile bei Rückkehr kostet 20 Zeilen und löst die einzige Lage, die ohne sie stumm verwirrend wäre (alter Stand für 12 s ohne Hinweis). Gebaut, weil Punkt 2 „sag, was der Trainer sieht“ ohne sie die Antwort „einen veralteten Stand ohne Hinweis“ gehabt hätte. Wenn der Lead sie nicht will, ist sie klar abgegrenzt (`leert`, `restLaeuft`, Zeile in `zeile`).

Evidence:
- `npx tsc --noEmit`: keine Ausgabe, Exit 0 (nach dem letzten Edit).
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte (49.4 s)`.
- `node scripts/check.mjs design`: `GRUEN – tsc und 2 Testskripte (11.5 s)`.
- `node scripts/check.mjs ladezeit`: `GRUEN – tsc und 1 Testskripte (7.2 s)`.
- `scripts/stack-env.sh npx next build`: Exit 0, `✓ Compiled successfully`, 72 Seiten. `/admin/groups`: **9.22 kB, First Load 111 kB** (Durchgang 4: 8.55 kB / 110 kB; +0.67 kB Seite, +1 kB First Load).
- **Mutationen für die Bauteile: keine.** Die Testskripte kompilieren kein JSX; `leereRest` selbst hat 19 Prüfungen und Gegenproben bei backend (`test-gruppen-schreiben.mjs` Teil F). Dass die Seite es richtig anschliesst, belegt nur der Durchlauf unten, nicht ein Test.
- **Mein Durchlauf am Gerät** (Port 3112, Konto `lokal.at`, nur U21, eigener Browser, Desktop; das Netz wurde in der Seite verlangsamt, indem `window.fetch` für Server-Aktionen (Kopf `Next-Action`) um 2 bis 4 s verzögert bzw. mit `TypeError` abgewiesen wurde, mit Zähler je Aufruf, Aktionskennung und Adresse zum Startzeitpunkt):
  - **Zurück** (Entwurfsfassung, vor der Umstellung): Vier Tipper, `history.back()` sofort. Die vier Aufrufe liefen nacheinander (Aufruf 1 auf der Gruppenseite, 2 bis 4 auf `/admin/planung`, jeweils nach dem Ende des vorigen gestartet), neu geladen: alle vier gespeichert (10 statt 14 in der Mannschaft, „4 ohne Gruppe“). Genau 4 Aufrufe.
  - **⌘K** (Entwurfsfassung): Vier Tipper, ⌘K, „Planung“: Aufrufe 1 und 2 auf der Gruppenseite, 3 und 4 auf `/admin/planung`; neu geladen: alle vier gespeichert. Genau 4 Aufrufe. Ein erster ⌘K-Lauf mit Ziel „Monitoring“ zeigte 5 Aufrufe mit dem Zähler **ohne** Aktionskennung. Der Server-Log zeigte dort pro weitergeleitetem Schreiben zwei Zeilen (`POST /admin/monitoring…` und `POST /admin/groups`); ein späterer Lauf mit Kennung zählte genau 4 gleiche Kennungen. Den fünften Aufruf des ersten Laufs habe ich nicht aufgeklärt (Hypothese, ungeprüft: ein Aufruf der Monitoring-Seite; derselbe Befund wie in frontend-4, dort 6 für 5).
  - **Gehaltener Link** (Entwurfsfassung, Link „Analyse“ angetippt): 4 Aufrufe, alle auf der Gruppenseite, alle dieselbe Kennung, danach ging die Seite zu `/admin/analyse`, neu geladen: gespeichert. Nichts doppelt.
  - **Mit der lib-Fassung** (Import umgestellt, `next dev`):
    - Rückkehr während des Leerens (zweimal): 4 Aufrufe, Zeile „Speichert noch, was du eben angetippt hast …“, nach 13 s der Endstand ohne Satz.
    - Rückkehr mit Tipp dazwischen: 5 Aufrufe (4 + der Tipp), Konfliktsatz, Tipp nicht gespeichert.
    - Scheitern nach dem Verlassen: 2 Aufrufe von 3, Satz bei „Vor“.
    - **Ein reiner Zurück-Lauf mit der lib-Fassung und anschliessendem Neuladen zur Kontrolle habe ich nicht eigens gemacht**: Die Rückkehr-Läufe benutzen `history.back()` mit `history.forward()` nach 0,6 s, und der Scheiter-Lauf benutzt `history.back()` allein; beide Wege rufen dasselbe Aufräumen. Der Gegenlauf „Zurück, Neuladen, alle vier gespeichert“ ist damit nur mit der Entwurfsfassung belegt, nicht mit der lib-Fassung (die Rückkehr-Läufe zeigen den Endstand allerdings nach den vier Schreiben).
  - Ein Lauf wurde durch das Stoppen des Servers abgebrochen (siehe Leftovers); ein ⌘K-Lauf mit Ziel „Monitoring“ blieb in Next stehen (URL schon `/admin/monitoring`, Seite noch Gruppen, die Gruppenseite schickte weiter selbst); das war die langsame Route, nicht das Leeren (die Seite war nie weg). Nicht weiter untersucht.
- Alle Server und das Browserprofil sind weg: `lsof` auf 3112 ohne Ausgabe, Tab geschlossen, Profil gelöscht.

Questions raised:
- `leereRest` nach `lib` → vom Lead entschieden (backend hat es gebaut). Davor blieb meine Rückfrage ohne Antwort, ich habe den Entwurf gebaut und ersetzt.
- Satz bei Scheitern nach dem Verlassen: gemerkt und beim nächsten Öffnen gezeigt (keine neue Stelle ausserhalb meiner Pfade). Ob das reicht oder eine App-weite Stelle gewollt ist → Entscheidung HG/Lead.
- Der Konfliktsatz der Warteschlange sagt „woanders“, auch wenn die Änderung vom selben Trainer kommt (Leeren nach Rückkehr). → backend, falls gewollt.

Blockers: none

Blocked tool calls: none. Hinweise ohne Sperre:
- Meine erste `ask` blieb unbeantwortet („Your coordinator stopped without answering“); ich habe selbst entschieden und danach die Antwort des Leads bekommen.
- Ein Python-Aufruf mit Heredoc für Dateiänderungen (`python3 - <<'EOF'`); keiner wurde abgewiesen.

Leftovers / was niemand gesehen hat:
- **Daten, die ich in U21 geändert habe** (nur U21, `2c4fe0ba-0c39-42bd-aeda-8cbdc3146182`; Lead stellt wieder her): Mittwoch, Gruppe „Mannschaft“: mehrere Spieler wurden hin und her geschoben; der Endstand ist **nicht** der Ausgangsstand (zuletzt „1 ohne Gruppe“: Jonas Jung ohne Gruppe, 13 in der Mannschaft). Ein früherer Lauf wurde durch das Stoppen des Dev-Servers mitten im Leeren abgebrochen (zwei von vier Schreiben waren da); das war meine Handlung, kein Fehler der Seite.
- **Gesehen von niemandem:** echtes iPad und iPad quer, Android, Safari, iOS (Zurück-Wischen auf dem iPad geht über denselben Next-Weg, aber nicht erzeugt); der Abmelde-Knopf beim Leeren; die Seite mit Fast Refresh mit ausstehenden Schreiben (die Seite sendet dann nie mehr, `abgegeben` bleibt; nur im Entwicklungsmodus erreichbar); ein Leeren, das über sehr lange hängt (keine eigene Frist, wie bei backend dokumentiert).
- **Der Satz bleibt nicht über ein Neuladen.** Wer Tab schliesst oder neu lädt, nachdem das Leeren gescheitert ist, sieht ihn nie (modulweit, nicht gespeichert).
- **Im Worktree:** `git status --short`: `M` auf `GruppeBearbeiten.tsx` und `GruppenSeite.tsx`, sonst nichts. `.next/` vom Build ist nicht in git. Im Scratch nur dieser Bericht.
- **Für den Lead:**
  - Ein Befund (Klasse h, Größe S, Vorschlag): Der Satz eines gescheiterten Leerens ist nur beim Öffnen der Gruppenseite sichtbar. Datei: `src/components/groups/GruppenSeite.tsx` (Vorschlag: App-weite Meldestelle, falls HG das will).
  - Ein Befund (Klasse h, Größe S, Vorschlag): Der Abmelde-Knopf wird nicht gehalten und nicht geleert; Abmelden mit ausstehenden Schreiben verliert sie, wenn die Sitzung früher endet. Datei: `SignOutForm` (ausserhalb meiner Pfade).
  - `ARCHITEKTUR.md` (docs): backends Zeile für `leereRest` (backend-4) gehört dazu; die Seite braucht keine eigene Zeile.

## Documentation report — ath-pz7.12 (Durchgang 1)

Did:
- `docs/grosses-update.md`: 0175 so eingefügt, wie storage es vorbereitet hat (`evidence/ath-pz7.12/storage-1/`):
  - Übersichtszeile 2.1 direkt nach 0158 (wörtlich aus `fahrplan-zeile-0175.txt`);
  - Abschnitt „0175“ mit Zählabfrage 0175-A, Einspielen 0175-B, Prüfabfrage 0175-C (vor „ath-e3y“, nach „0172“);
  - Haken in 2.5, Überschrift und Reihenfolge ergänzt („0158, 0175, 0160“), Satz „erst Rückweg 0175, dann 0158, dann 0175“;
  - Strukturabfrage Schritt 1: Zeile 0175 angehängt, 0172 mit Komma. Erwartung 40 Zeilen, 9 true, 31 false; „alle 40 auf true“ am Schluss;
  - Rückwege 2.6: 0175 braucht den alten Code; „Vierzehn Paare“, „neun Paaren“ mit Rückweg 0158 vor dem von 0175; neues Paar 0175/0158; Tabellenzeile 0175 und Zusatz in der Zeile 0158; Absatz „kein erneutes 0155“.
  - Zählung im Text: 33 → 34 Migrationen, 32 → 33 „kommen nicht in Nummernfolge“, „0175 direkt nach 0158“. 0171 bis 0174 nicht angefasst.
- `ARCHITEKTUR.md` (Abschnitt „Trainingsblock und Vorlagen“, nach der Zeile zu `copyDayExercises`): fünf Zeilen.
  - `lib/gruppen/regeln`;
  - 0175 samt `lib/gruppen/schreiben`, `schreibenServer.setzeTage`, Aktion `setzeGruppenTage` (die alten Aktionen und `GroupsManager` sind genannt als entfallen);
  - `lib/gruppen/warteschlange` samt `leereRest` und dem, was beim Verlassen gilt;
  - Seite `/admin/groups` mit Lader und Bauteilen;
  - Leser: Live, Briefing, Athleten-Startseite (`absageZeile`, „Mannschaftstraining“), Betreuer-Startseite.
  - Es gab keine Zeilen zu `GroupsManager` oder den alten Aktionen in `ARCHITEKTUR.md` (grep leer), also nichts zu entfernen.
- `docs/aenderungen.md`: eine Zeile (987 Zeichen, gezählt), mit „Gerät: folgt“ als gekennzeichnete Lücke.
- `docs/fehlerarchiv.md`: eine Zeile, Muster „Prüfwerkzeug ohne Zähne“: `beforeunload` als Schutz, der bei einem Link in der App nie auslöst.

Why:
- Fahrplan: Teile von storage, geprüft mit `node scripts/check.mjs migrations` (vorher rot, nach den Zeilen für 0175 GRÜN, 5,3 s). Die Zahlen 34/33/40 habe ich gezählt (34 Zeilen `| 01xx |` in 2.1; 40 Zeilen der Strukturabfrage = 39 + 1) und nicht übernommen. Die Gesamtabfrage mit 40 Zeilen ist nicht gelaufen (so im Text vermerkt).
- ARCHITEKTUR: Wortlaut aus dem Code (`regeln.ts`, `schreiben.ts`, `schreibenServer.ts`, `warteschlange.ts`, `laden.ts`, `startseite.ts`, `GruppenSeite.tsx`, Live, Briefing). Alle genannten Namen mit `git grep` gefunden. Meine erste Fassung der Zeile „beim Verlassen“ war falsch (ich hatte geschrieben, ein Link in der App halte nichts). Der Code hält ihn über einen Klick-Lauscher; ich habe sie nach `GruppenSeite.tsx` umgeschrieben.
- Fehlerarchiv: critical Runde 1 (Befund 1, Klasse a) und die Probe von frontend 4/5, aus dem Bericht des Leads. Die Zahlen darin (zwei Tipper, 1 Schreib-Aufruf; vier Tipper alle gespeichert) stehen so im Bericht von frontend, nicht von mir nachgemessen.

Left for the lead:
- Das Wort „Gerät: folgt“ in `docs/aenderungen.md` ersetzen, wenn der Gerätedurchgang da ist. Dort steht kein Ergebnis zu CI, Review oder Freigabe.
- Zweite Runde von critical: Ändert sie etwas an `leereRest`, am Halten beim Verlassen oder an 0175, brauchen die ARCHITEKTUR-Zeile „Wie tippt man schnell …“ und das Fehlerarchiv eine Nachführung. Ich habe sie nicht abgewartet.
- Gesamt-Zählung „40 auf true“ in `grosses-update.md` Schritt 4: gilt nur, wenn 0173 und 0174 (ath-pz7.7) und 0176 (ath-3ir3) ihre eigenen Zeilen in der Abfrage nicht schon hinzugefügt haben. Beim Merge die Zahl dort neu zählen (die Zahlen 34/33 ebenso).

Task summary (draft for the user):
- Die Seite Gruppen ist neu: Tag wählen (heute), Spieler antippen, Tag oder Woche zufällig, „Wie Montag“, Rückgängig. Ein Spieler steht je Tag in höchstens einer Gruppe.
- Verletzte bleiben beim Zufall, wo sie sind; wer keine Position hat, wird mitverteilt.
- Ändert ein zweiter Trainer gleichzeitig, steht ein Satz, und nichts wird still überschrieben. Jede Ablehnung hat einen Satz.
- Weg ist die Wochenübersicht je Spieler (so entschieden); statt der Rückfrage beim Löschen gibt es Rückgängig.
- Live zeigt das Brett immer, an einem Tag ohne Gruppe „Heute kein Training“. Athleten lesen immer „Mannschaftstraining“; eine Absage lässt sich auch nach dem Löschen der Gruppe zurücknehmen.
- Zum Durchklicken: Gruppen als Athletiktrainer auf iPad quer und Desktop; Live; Startseite als Athlet am Handy. Gerät: folgt. GitHub-Lauf: keiner (Kontingent bis Januar 2027).
- Migration 0175 kommt in Schritt 4 direkt nach 0158 (Zählabfrage und Rückweg im Fahrplan). Bis dahin speichert die neue Seite nicht, sie sagt es.

Questions raised:
- `docs/grosses-update.md` nennt oben „Seit v2.0.0 sind 33 Migrationen“ und „Die 32 kommen …“: schon vor diesem Durchgang zwei verschiedene Zahlen, die Zählung deckt auch nicht 0173/0174/0176. Ich habe beide um 1 erhöht; ob die Bezugsmenge stimmt, entscheidet der Lead beim Zusammenführen.
- Der Plan („Sequencing“) sagt „Migration vor dem Code“, der Fahrplan von storage setzt 0175 in Schritt 4 nach dem Code. Ich habe dem Fahrplan geschrieben, was storage gemessen hat. Der Widerspruch liegt im Plan; der Fahrplan nennt ihn offen („zwischen Schritt 3 und hier speichert die Seite nicht“).
- Die Verdrahtung der Seite (Halten beim Verlassen, `leereRest` angeschlossen) hat keinen Test; im Fehlerarchiv als offen genannt. Vorschlag: Befund in Beads, falls nicht schon vorhanden.

Blocked tool calls: Zwei `cd`-Wechsel in andere Verzeichnisse blieben zwischen Aufrufen bestehen; ich habe danach mit absoluten Pfaden und `cd` zurück gearbeitet. Sonst keine. Die Python-Skripte für Einfügungen liefen ohne Rückfrage.

## Device check — ath-pz7.12
Checking: a4db94e, round 1, lanes web on browser (headless, profiles ath-pz7.12-device and ath-pz7.12-athlet; Chromium via Orca) on desktop 1440×900, iPad landscape, iPhone 390×844
Verdict: mismatch

Steps:
  - web 1. Trainer signs in (Testverein – U21), Wednesday selected, one group "Mannschaft" 19:00–20:30 with 14 → expected U21 Mittwoch with the Mannschaft group and 14 · saw exactly that · match · device-r1-01.ax.json (screenshot device-r1-01.png, scratch only)
  - web 2. Monday: two groups "Gruppe 1" 17:00 and "Gruppe 2" 18:00; tap Felix Kern into Gruppe 1 → Gruppe 1 count 1 · saw Gruppe 1 = 1 with Felix (screenshot checked) · match · device-r1-02.ax.json (device-r1-02.png)
  - web 3. Tap Felix again into Gruppe 2 → Gruppe 1 = 0, Gruppe 2 = 1 · saw the same · match · device-r1-03.ax.json
  - web 4. "Montag zufällig" → Gruppe 1 = 7, Gruppe 2 = 6, Linus Winter without group · saw Gruppe 1 = 7, Gruppe 2 = 6, "1 ohne Gruppe, davon 1 verletzt" (screenshot checked; Linus Winter marked verletzt, no group) · match · device-r1-04.ax.json (device-r1-04.png; device-r1-04-before.ax.json is the tree before the click)
  - web 5. Rückgängig → back to the state before step 4 · saw Gruppe 1 = 0, Gruppe 2 = 1, Felix in Gruppe 2 · match · device-r1-05.ax.json
  - web 6. Tuesday: delete group, "Wie Montag", then tap Jonas Jung on Tuesday · saw Tuesday = Monday after the copy, Jonas then in Tuesday Gruppe 1 = 1; Monday unchanged · match · device-r1-06.ax.json (device-r1-06.png)
  - web 7. Reload; Monday and Tuesday unchanged · saw the same values · match · device-r1-07.ax.json (device-r1-07.png)
  - web 8. Two tabs on the same device: tab 2 renames Gruppe 1 to "Tab2 Gruppe"; stale tab 1 taps Jonas Jung → expected the conflict sentence and the server state kept · saw after about 4 s "Nicht gespeichert: Diese Gruppen wurden inzwischen woanders geändert. Hier steht jetzt der gespeicherte Stand.", name "Tab2 Gruppe" kept, Rückgängig disabled in tab 1 · match · device-r1-08-tab1.ax.json, device-r1-08.png (screenshot checked). Note: the sentence came about 4 s after the tap, not at once. After reload, Monday shows Tab2 Gruppe 0 and Gruppe 2 1, Jonas without group.
  - web 9. Four quick taps on "später" for "Tab2 Gruppe" → 17:00, 17:15, 17:30, 17:45, 18:00 · saw the steps, no conflict sentence; after reload "18:00 · 18:00" · match · tree not saved to scratch (checked in tool output only)
  - web 10. Rename Gruppe 2 to "Umbenannt", Löschen, Rückgängig twice → "Gruppe 2" 18:00–19:00 with Felix · saw "Gruppe 2 18:00 bis 19:00 1" with Felix after reload · match · tree not saved to scratch (checked in tool output only)
  - web 11. Athlete (demo_aaron.mayer48, iPhone 390×844) on /training: sees "19:00 Mannschaftstraining", "Du bist dabei", button Absage; taps Absage → "Du hast abgesagt" with "Doch dabei"; trainer deletes the Wednesday group; athlete reload still shows "Du hast abgesagt" and "Heute ist kein Mannschaftstraining mehr für dich eingetragen."; tap "Doch beim Mannschaftstraining dabei" → cancellation gone, card shows Jetzt / Morgen-Check without a training line · reported as observed; I have no expected text for the state after the group is deleted, so this is not judged · not run as a match check · device-r1-11-athlet-start.ax.json, device-r1-11-athlet-after.ax.json (screenshot of the after-state taken but not copied to scratch)
  - web 12. Team switch to U19: Wednesday "Mannschaft 19:00–20:30", 16 players · saw that · match · device-r1-12.ax.json (screenshot taken, not copied to scratch)
  - web 13. Phone 390×844, trainer: no horizontal overflow (scrollWidth = clientWidth = 390); tap Colin Kern → out of group (count 15, "1 ohne Gruppe"), tap again → 16 · saw the same · match · device-r1-13.ax.json, device-r1-13.png (screenshot checked)
  - web 14. Pending saves and leaving the page. (a) Four taps into Gruppe 2 (Bruno Schuster, Joel Kraus, Jost Schuster, Samuel Kraus), side-rail "Heute" click → the sentence "Speichert noch. Danach geht es weiter." appeared, navigation after the saves; exactly 4 Next-Action POSTs (counted via window wrapper); reopen after full load: Gruppe 2 = 5, all four stored · match · no tree saved for (a). (b) Second try with four taps into Gruppe 2 (Theo Lang, Theo Vogel, Tim Gruber, Aaron Ott), then browser back → navigation to /hub/mannschaft/… happened; network log shows 4 POSTs to the Gruppen page with status 200; after goto and Monday click, Gruppe 2 = 8 with Felix, Bruno, Joel, Jost, Samuel, Theo Lang, Theo Vogel, Tim Gruber stored, and **Aaron Ott "keine Gruppe"**; status "6 ohne Gruppe, davon 1 verletzt" · mismatch (expected 9 in Gruppe 2 with all four stored). I did not see the "Speichert noch" sentence after the back press; I did not check the screen during the wait. · device-r1-14b-* not saved to scratch (checked in tool output and network log only)
  - web 15. Live page /admin/live: U21 (group Mittwoch 19:00–20:30 today) shows "Mannschaft in 1 Std. 25 Min. 19:00–20:30 · 16 eingeteilt" with the player list; 1. Mannschaft (no group today after step 11) shows the same Mittwoch group with 16 eingeteilt, because the group it counts is still the Wednesday one · saw the two boards · match with the screenshots · device-r1-15-u21.ax.json, device-r1-15-1mannschaft.ax.json (screenshots: U21 and 1. Mannschaft, scratch only in Orca temp, one viewed)
    Note: the step 15 expectation for "no group today" was not written in my brief; I report the observed board as it is. The 1. Mannschaft board still lists a 19:00 group for Wednesday, while the Gruppen page for that team showed "Noch keine Gruppen am Mittwoch" after the deletion in step 11. That is a difference between the two pages that the owner should look at; I have not judged it.
  - web 16. Desktop 1440×900, light colour scheme, Gruppen U21 Monday · saw the page complete: day tabs, group cards, athlete grid, status line "Alle verteilt"; nothing cut off or overlapping in the screenshot (checked) · match · device-r1-16.ax.json (screenshot Orca temp, one viewed; not copied to scratch)
  - web 17. `node scripts/ui/pruefe.mjs --basis http://localhost:3112 --seite /admin/groups` → numbers verbatim below · ran, see the table · recorded (report at .lokal/ui/bericht.json in the worktree)

    Output (verbatim, columns seite | geraet | ueberlauf | ausserhalb | abgeschnitten | ueberlappung | tippflaeche | kleinschrift | axe | js-fehler):
    admin: /admin/groups desktop 0|0|0|0|0|0|1|0 · ipad-quer 0|0|0|0|9|0|–|0
    athletic_trainer: ipad-quer 0|0|0|0|1|1|1|0 · desktop 0|0|0|0|0|1|–|0 · iphone-15 0|0|0|0|12|1|–|0 · ipad-hoch 0|0|0|0|1|1|–|0
    trainer: ipad-quer 0|0|0|0|23|58|2|0 · desktop 0|0|0|0|0|62|–|0 · iphone-15 0|0|0|0|30|47|–|0 · ipad-hoch 0|0|0|0|23|65|–|0
    physio: ipad-quer 0|0|0|0|0|0|1|0 · desktop 0|0|0|0|0|0|–|0 · iphone-15 0|0|0|0|0|0|–|0 · ipad-hoch 0|0|0|0|0|0|–|0
    athlet: iphone-15 0|0|0|0|0|0|1|0 · iphone-se 0|0|0|0|0|0|–|0 · pixel 0|0|0|0|0|0|–|0
    athletin: iphone-15 0|0|0|0|0|0|1|0 · iphone-se 0|0|0|0|0|0|–|0 · pixel 0|0|0|0|0|0|–|0
    (The script's "Start" column read "/admin/groups (-> …)" for some roles because of redirects; the script's own labels are kept.)

Pending lanes: none for web. android, ios: none yet (epic ath-9oj).

Blocked tool calls: (1) First headless tab opened in the default profile by mistake → closed with `orca tab close`, reopened in my profile. (2) `orca click` on a native `<option>` of the team select failed ("Could not compute box model") → used `orca select --value` instead. (3) `orca tab profile delete --id …` refused as an unknown flag → used `--profile <id>`; both profiles deleted. (4) Click on the disabled "Rückgängig" (tab 1 after the conflict) refused by the page ("Element is disabled"); recorded as observed, not retried. No other call was refused; no password typed, no .env or .lokal/konten.json read, no curl/wget, no database command.

Leftovers: the dev server (bdvqaq593) stopped; my three tabs closed; my two browser profiles deleted. `.lokal/ui/bericht.json` in the worktree was written by pruefe.mjs (not removed; generated by the check). Scratch files in device/ kept.

### Lead zu Gerät Runde 1
- **14b:** Nachgestellt (Chromium, 1180×820, U21 Mittwoch, vier Tipps, sofort „Zurück“, danach Datenbank gelesen): 7 von 7 Läufen speichern alle vier (Verzögerung je Aufruf 1,5 s zweimal, 0,3 s zweimal, keine dreimal). Lädt man nach „Zurück“ neu, solange noch gespeichert wird (nach 3,5 s bei 1,5 s je Aufruf), sind 2 von 4 gespeichert, ohne Rückfrage. Das erklärt den Befund wahrscheinlich; der Ablauf des Durchgangs selbst ist nicht belegt. Klasse a, im Diff → frontend 6, Punkt 6.
- **15:** Die Mittwochsgruppe der 1. Mannschaft war in der Datenbank gelöscht. Der abgelegte Baum zeigt Bretter mit 14 und 16 Eingeteilten, die 1. Mannschaft hat 22: also andere Mannschaften. Das Live-Brett ohne Gruppe ist damit **nicht gesehen** → Gerät Runde 2.
- **17:** `pruefe.mjs` zeigt für die Rolle trainer 58 bis 65 kleine Tippflächen/Überlappungen auf der Zielseite einer Umleitung, nicht auf der Gruppenseite.

## Backend report — ath-pz7.12 (Durchgang 5, critical-diff-2 Befunde 1 und 2, lib-Teil)

Did:
- `src/lib/gruppen/warteschlange.ts`:
  - Neuer exportierter Typ `LeerenEnde`. `leereRest` gibt jetzt `{ gesendet, fehler, ende }` zurück. Das Feld kommt nur dazu, `gesendet` und `fehler` sind unverändert.
    - `{ art: "fertig" }`: Nichts stand aus, oder alles ist wie gewollt gespeichert. Genau dann ist `fehler` null.
    - `{ art: "nicht_gespeichert" }`: Konflikt oder abgelehnt. Sicher nicht alles gespeichert.
    - `{ art: "unbekannt" }`: Wurf, Antwort ohne Form, „unbekannt“ vom Server, unterwegs ohne verfügbare Antwort, kaputter Zustand.
    - `{ art: "abweichend", nichtGesendet: n }`: Regel 5. Gespeichert, aber der Stand weicht ab.
  - Die Art kommt aus `endeVon(ergebnis, rest)`, also aus dem Ergebnis, das `beantwortet` übergeben wurde, als `neuLesen` gesetzt wurde. Ob der Rest verfällt, entscheidet weiter allein `beantwortet`. „gespeichert“ mit Verfallen heißt Regel 5, ohne zweiten Vergleich mit `gleicherStand`. Der Pfad „unterwegs ohne Antwort“ läuft über denselben Helfer mit `UNBEKANNT`.
  - Ein früheres unbekanntes Schreiben macht das ganze Ende unbekannt. Das gilt durch den Aufbau: Ein unbekanntes Schreiben beendet das Leeren selbst (Regel 3), danach kommt kein Ergebnis mehr, das die Art überschreiben könnte. So steht es im Kommentar der Funktion.
  - Kommentar zu `losWoche` und im Kopf: Das Beispiel lautet jetzt `setzeZ((cur) => losWoche(…))`. Der Kommentar sagt, dass `setzeZ` die Funktion genau einmal auf `zRef` ruft. Der Samen hält sie rein, er ist kein Schutz gegen einen Doppelaufruf.
- `src/lib/gruppen/regeln.ts`: nur der Kommentar zu `gesaeterZufall` geändert, im selben Sinn.
- `scripts/test-gruppen-schreiben.mjs`, Teil F:
  - Alle `leereRest`-Erwartungen enthalten jetzt `ende`.
  - (c) prüft je Fall die Art; „fremder Stand beim zweiten von vier“ erwartet `ABW(2)`.
  - Neu (f): abweichend am letzten Schreiben (`ABW(0)`), laufendes abweichend (`ABW(3)`, kein Aufruf), laufendes abgelehnt (`nicht_gespeichert`).
  - Teil G: 9 neue Gegenproben, je Art mindestens eine.
    - fertig: Ein alter `neuLesen` gilt als unbekannt.
    - nicht_gespeichert: Konflikt und abgelehnt gelten als unbekannt; abgelehnt wird nicht erkannt.
    - unbekannt: gilt als nicht gespeichert, im Helfer und im catch; ohne verfügbare Antwort wird die Art nicht von `UNBEKANNT` genommen.
    - abweichend: gilt als nicht gespeichert; `nichtGesendet` wird nach dem Verfallen gezählt (immer 0); `nichtGesendet` zählt das beantwortete Schreiben mit.
  - Fünf vorhandene Gegenproben auf den neuen Quelltext umgestellt: alle auf einmal gesendet, laufendes nicht abgewartet, Satz nicht weitergegeben, alter Satz als Fehler, wirft an kaputtem Zustand. Ihre Pflicht-Rot-Listen sind unverändert.

Why:
- Regel 5 und die Schreiben dahinter: `nichtGesendet` steht nur an `abweichend`. Bei 0 kann die Seite schlicht „gespeichert, der Stand weicht ab“ sagen. Bei > 0 kann sie zusätzlich und wahrheitsgemäß sagen, dass n weitere Änderungen nicht gesendet wurden. Bei `nicht_gespeichert` braucht es keine Zahl, „nicht alles gespeichert“ stimmt immer.
- Für frontend: Auch bei `unbekannt` mit Schreiben dahinter ist sicher nicht alles gespeichert, denn die dahinter gingen nicht hinaus. Der Auftrag wollte dafür nur „unbekannt“. Die Seite sollte dort also nicht „nicht alles gespeichert“ behaupten, sondern „nicht sicher, ob alles gespeichert wurde“. Das ist wahr, auch wenn es weniger sagt. Soll die Seite genauer werden, ließe sich `nichtGesendet` auch an `unbekannt` hängen (im catch nicht bestimmbar). Nicht gebaut.
- `GruppenSeite.tsx` liest nur `r.fehler`. Dass `tsc` grün bleibt, zeigt `check.mjs gruppen`.

Evidence:
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte (27.0 s)`.
- `node scripts/test-gruppen-schreiben.mjs` einzeln: `OK – 356 Pruefungen gruen (51 Gegenproben rot wie erwartet)`. Das Skript prüft jede Gegenprobe gegen ihre Liste der Prüfungen, die rot werden müssen. Die neuen (f)-Prüfungen stehen in diesen Listen, laufen also nachweislich.
- `node scripts/check.mjs belege`: `GRUEN – tsc und 1 Testskripte (1.9 s)`.
- `git status`: nur die drei eigenen Dateien geändert, nichts unter `src/components/**`.
- Nicht gelaufen: `next build`, Gerät, Datenbank (laut Auftrag).
- Leser und Aufrufer von `leereRest`: einzig `src/components/groups/GruppenSeite.tsx:217` (dazu der Import in Z. 27). frontend muss `r.ende` in `leerenEnde` noch verdrahten (Befund 1, Teil der Seite).

Questions raised: none
Blockers: none
Blocked tool calls: none

## Frontend report — ath-pz7.12 (Durchgang 6: critical-diff-2 Befunde 1 bis 5, plus Datenverlust bei Zurück und Neuladen)

Did:
Geändert nur `src/components/groups/GruppenSeite.tsx` und `src/components/groups/GruppeBearbeiten.tsx`. `SideRail.tsx` unverändert, nichts committet.

1. **Satz nach gescheitertem Leeren** (`leerenSatz`, `leerenEnde(team, r)`; `r.ende` von backend 5). Die Einleitung sagt nur, was für die Art sicher ist:
   - `nicht_gespeichert` (Konflikt, abgelehnt): „Beim Verlassen der Seite konnte nicht alles gespeichert werden. <Satz>“.
   - `unbekannt`: „Beim Verlassen der Seite waren noch Änderungen offen. Ergebnis unbekannt: …“.
   - `abweichend` (Regel 5): „… waren noch Änderungen offen. Gespeichert. Der gespeicherte Stand weicht … ab …“. Bei `nichtGesendet` > 0 steht dahinter „Eine weitere Änderung wurde / n weitere Änderungen wurden nicht gesendet.“.
   - „Offen“ gilt in jeder Art, sonst liefe kein Leeren. `fertig` hat keinen Satz.
2. **Kommentar zum gesäten Zufall:** Der Samen wird vor `setzeZ` gezogen. `setzeZ` ruft die Funktion genau einmal auf `zRef.current`, React ruft sie nicht (kein Updater, kein StrictMode-Doppelaufruf). Gesät bleibt der Zufall, damit die Funktion rein bleibt, falls sie je zweimal läuft.
3. **Halt nur bei eigenem Fehler:** Ein Zähler `eigeneFehler` zählt in der Antwort-Fortsetzung jede Antwort, die den Rest verfallen ließ (`zRef` hat sich geändert und `neuLesen` steht). Der Halt merkt sich den Zähler beim Tipp (`halt.fehler`). Das Ende des Speicherns lässt den Tipp nur fallen, wenn der Zähler gewachsen ist. `z.neuLesen` ist raus aus der Entscheidung (und aus den Abhängigkeiten des Effekts). Ein Neu-Lesen aus einem fehlerfreien Leeren (`nimm`) zählt nicht.
4. **Touch, zugeklappte Leiste:** Der Lauscher merkt sich den Zeigertyp wie SideRail (`pointerdown` in der Leiste). Ein Tipp auf eine Zeile der zugeklappten Leiste (Touch, Leiste ohne `w-56`, Link nicht direktes Kind der Leiste, also nicht das Wappen) geht durch: `reveal` klappt auf. Gehalten wird erst der Tipp, der wechseln würde. Die Wiederholung nach dem Speichern ist für Leisten-Links `router.push` (oder `location.assign` bei fremder Adresse), nicht `el.click()`, weil `reveal` den Klick sonst wieder verschluckt. Maus und Tastatur: unverändert. Kopplung an SideRail: Leiste = `nav.fixed.left-0.top-0`, offen = Klasse `w-56` (steht als Konstante `LEISTE`, `LEISTE_OFFEN` mit Kommentar). Ändert sich SideRail, muss das mit.
5. **„deine Eingabe wurde nicht übernommen“** nur, wenn der Text im Feld vom Wert beim Fokus (`war`) abweicht und nicht schon der neue gespeicherte Wert ist (`GruppeBearbeiten.tsx`, `Feld`).
6. **Datenverlust beim Neuladen nach Zurück:** `leerenBeginn(team)` hängt beim ersten laufenden Leeren `beforeunload` an `window` (modulweit, unabhängig von der Komponente). `leerenEnde` nimmt es ab, wenn `leert` leer ist. Der Kopfkommentar der Seite sagt jetzt genau, wann `beforeunload` fragt: (1) Seite offen und etwas steht aus, (2) nach dem Weggehen, solange irgendein Leeren läuft. Dazu noch „oder ein neuer ihn ersetzt“ im Satz zum Satz (kleiner Hinweis aus critical-diff-2 Befund 5).

Why:
Befunde 1 bis 5 aus `critical-diff-2.md`, Punkt 6 aus device Runde 1. Die Wiederholung über `router.push` statt Klick folgt dem Fix-Vorschlag von Befund 4 in der Datei (dort als Nummer 4 geführt: Leiste). Der Zähler statt `satzArt` und „neuer Satz“: derselbe Konfliktsatz zweimal hintereinander wäre sonst nicht als neu erkannt worden.

Evidence:
- `npx tsc --noEmit`: keine Ausgabe.
- `node scripts/check.mjs gruppen`: `GRUEN – tsc und 2 Testskripte (26.7 s)`.
- `node scripts/check.mjs design`: `GRUEN – tsc und 2 Testskripte (3.5 s)`.
- `node scripts/check.mjs ladezeit`: `GRUEN – tsc und 1 Testskripte (3.2 s)`.
- `npx next lint --file …`: **nicht gelaufen.** Das Projekt hat keine ESLint-Konfiguration, der Befehl fragt interaktiv nach einer (`How would you like to configure ESLint?`) und bricht ab (Exit 1). Ich habe nichts konfiguriert; `git status` zeigt nur meine zwei Dateien. Der Build sagt `Skipping linting`.
- `scripts/stack-env.sh npx next build` (Dev-Server vorher gestoppt): Exit 0, 72 Seiten. `/admin/groups`: **9.64 kB, First Load 111 kB** (Durchgang 5: 9.22 kB / 111 kB).
- **Mutationen: keine.** Die Testskripte kompilieren kein JSX; diese Änderungen belegt nur der Durchlauf am Gerät (unten). Bekannte Lücke aus critical-diff-2 („Class closed“, Achse 1), nicht geschlossen.
- **Mein Durchlauf** (Chromium, iPad quer 1180×820, Touch-Emulation (`hasTouch`, `tap()`), Dev-Server Port 3112, Konto Athletiktrainer, nur U21; Server-Aktionen über `window.fetch` verzögert oder mit `TypeError` abgewiesen, Konflikt über eine Änderung in der lokalen Datenbank; keine Änderung am Produktcode). Skripte im Scratchpad: `/private/tmp/claude-501/s/138382447070/scratchpad/` (`h.mjs`, `p1.mjs`, `p1c.mjs`, `p3.mjs`, `p4.mjs`, `p5.mjs`, `p6b.mjs`).
  - **Punkt 1**, Zurück, wenige Sekunden warten, Vor, Satz gelesen:
    - Unbekannt (ein einziges Schreiben, Wurf): „Beim Verlassen der Seite waren noch Änderungen offen. Ergebnis unbekannt: Ob gespeichert wurde, ließ sich nicht feststellen. Bitte nach dem Neuladen prüfen.“
    - Konflikt (fremde Änderung in der Datenbank, solange das Schreiben verzögert war): „Beim Verlassen der Seite konnte nicht alles gespeichert werden. Nicht gespeichert: Diese Gruppen wurden inzwischen woanders geändert. Hier steht jetzt der gespeicherte Stand.“
    - Abgelehnt (zugeteilter Spieler inzwischen inaktiv, zwei Tipps dahinter): „Beim Verlassen der Seite konnte nicht alles gespeichert werden. Nicht gespeichert: Ein zugeteilter Spieler ist kein aktiver Spieler dieser Mannschaft mehr. Bitte die Seite neu laden.“
    - **Regel 5 (`abweichend`) am Gerät nicht erzeugt.** Mein Versuch mit einem inaktiven Spieler wird von 0175 abgelehnt, nicht als abweichend gespeichert. Den Satz („… waren noch Änderungen offen. Gespeichert. …“, mit und ohne „nicht gesendet“) habe ich nur aus dem Quelltext geprüft; backends Test A deckt die Art, nicht den Wortlaut der Seite.
  - **Punkt 3** (Touch, zwei Tipps auf „Monitoring“ in der Leiste, Schreiben 2 bis 3 s verzögert):
    - Eigenes Schreiben scheitert (Wurf): Zeile „Speichert noch. Danach geht es weiter.“, am Ende bleibt die Seite `/admin/groups`, Satz „Ergebnis unbekannt: …“ steht da.
    - Eigenes Schreiben gelingt: Seite wechselt zu `/admin/monitoring/uebersicht`.
    - Leeren (zwei Schreiben, Zurück und Vor) läuft, dahinter ein eigenes Schreiben am Donnerstag, Tipp gehalten: nach dem Speichern wechselt die Seite. Ablauf bei 4 Aufrufen insgesamt (erwartet 3 aus 2 + 1; der vierte Aufruf ist nicht aufgeklärt, wie schon in frontend-5 „5 für 4“).
    - **Nicht erzeugt:** das schmale Fenster des alten Fehlers (Leeren-Ende und letzte eigene Antwort ohne Zeichnen dazwischen). Next führt Aktionen nacheinander aus, die Antwort der eigenen Aktion kommt dort nicht gleichzeitig mit dem Leeren-Ende. Belegt ist also: eigener Fehler hält, eigener Erfolg lässt durch, auch mit laufendem Leeren; das Fenster selbst ist nur durch Lesen geschlossen.
  - **Punkt 4** (Touch, zugeklappte Leiste, ein Schreiben 3 s verzögert, Tipp auf „Monitoring“):
    - Lauf A: Leiste 56 → nach dem 1. Tipp 224 px breit (offen), URL unverändert, Zeile „Speichert …“. Nach dem 2. Tipp Zeile „Speichert noch. Danach geht es weiter.“. Danach Seitenwechsel auf `/admin/monitoring…`, Verlauf +1.
    - Lauf B (zwischen den Tipps neben die Leiste getippt, Leiste geht zu: 56 px): am Ende `/admin/monitoring/uebersicht`, Verlauf +1.
    - Ein erster Lauf B-Versuch traf mit dem „daneben“-Tipp versehentlich eine Zeile unter der offenen Leiste; das Ziel wurde getauscht, die Seite wechselte genau einmal dorthin.
  - **Punkt 5** (Name der Gruppe mit Fokus, Konflikt setzt den Namen): ohne Eingabe beim Verlassen kein Satz (Feld zeigt den neuen Namen); mit Eingabe („Meine Eingabe“) Satz „… deine Eingabe wurde nicht übernommen“ da (true), Feld zeigt den neuen Namen.
  - **Punkt 6:** die Probe `zurueck-probe.mjs`, unverändert:
    - Läufe 1 bis 5 (300 ms, 300 ms, 0, 0, 0): je 4 getippt, 4 Aufrufe (alle 200), 4 geändert, OK.
    - Letzter Lauf (1501 ms, Neuladen nach 3,5 s): „Rueckfrage true, gespeichert 2 von 4“. Die Rückfrage kommt jetzt (das Skript nimmt sie an, daher 2 von 4, der Rest geht mit „Verlassen“ verloren, wie im Kommentar der Seite steht).
    - Gegenprobe: Zurück, warten bis alle drei Aufrufe fertig sind, Neuladen: **keine** Rückfrage (0). Der Lauscher hängt also nur für die Dauer des Leerens.
- **Stand der Daten:** `gr.mjs sichern` vor dem ersten Klick (`gr-sicherung-6.json` im Scratch), am Ende `gr.mjs zurueck … U21`: „wie Sicherung: true 15 246“. Den einen von mir geänderten Spieler (inaktiv gesetzt für Punkt 1) habe ich zurückgesetzt: U21, 14 Spieler, 0 inaktiv. **Der Stand entspricht der Sicherung.** Hinweis: Die Sicherung ist der Stand von frontend-5 (3 Gruppen U21, je 14), nicht der ursprüngliche Ausgangsstand.
- Dev-Server gestoppt (`lsof -i :3112` ohne Ausgabe), Browser per Skript geschlossen.

Questions raised: none

Blockers: none

Blocked tool calls: none. Hinweise ohne Sperre: Ein `sed -i` mit macOS-Syntax scheiterte an meiner Schreibweise (nichts geändert), ich habe es mit dem Edit-Werkzeug gemacht. `npx next lint` verlangt eine interaktive ESLint-Einrichtung (siehe Evidence), ich habe abgebrochen.

Leftovers / was niemand gesehen hat:
- Die Kopplung an SideRail (`LEISTE`, `LEISTE_OFFEN`, „Wappen ist direktes Kind“) hat keinen Test; ändert jemand die Klassen der Leiste, wird der Touch-Halt wieder zum alten Verhalten (Tipp auf die zugeklappte Leiste wird gehalten, Leiste öffnet nicht). Vorschlag (Klasse h, Größe S): in `SideRail` ein `data-`-Merkmal für „Leiste, offen/zu“, dann liest die Seite das statt Klassen. Datei außerhalb meiner Pfade.
- Nicht gesehen: echtes iPad und iPhone (nur Touch-Emulation in Chromium), Safari (`beforeunload` mit nur `preventDefault`, ohne `returnValue`; die vorhandene Komponente macht es genauso und wurde so schon im Gerätedurchlauf geprüft, in Safari ungeprüft), Regel-5-Satz am Gerät.
- `docs`: Der Kopfkommentar der Seite nennt jetzt beide Fälle für `beforeunload`; falls `ARCHITEKTUR.md` oder ein Fehlerarchiv-Eintrag den Schutz beschreibt („fragt beim Neuladen“), gehört dort „auch nach dem Weggehen, solange das Leeren läuft“ dazu (docs-Durchgang, nicht geprüft).
- Im Worktree: `git status --short`: `M` auf `GruppeBearbeiten.tsx` und `GruppenSeite.tsx`. `.next/` vom Build ist nicht in git. Im Scratch dieser Bericht und die Sicherung.

### Lead: Endstand d7c298c
- `next build`: Exit 0. `angriffe.mjs`: OK, 1 384 Proben. Voller `check.mjs -q`: GRÜN, tsc und 165 Testskripte (543,6 s).
- Fahrplan neu gezählt: 36 Migrationen, 42 Zeilen in der Gesamtabfrage, 18 Paare von Rückwegen.

## Device check — ath-pz7.12
Checking: HEAD d7c298c (branch task/ath-pz7.12-gruppen), round 2, lanes web on headless Chromium (port 3112, dev server stopped at the end)
Verdict: mismatch

Account: athletic_trainer, already signed in in the headless browser profile when I opened /login directly (nav showed "Lokal Athletiktrainer"); no password typed, the sign-in helper was not needed. Team U21 (2c4fe0ba) changed only in steps 1, 2, 4, 5; team 1. Mannschaft (56b2f7fb) changed in step 6 (Wednesday group deleted). Step 1 was not reached via /admin/planung directly: that page only says "Bitte eine Mannschaft über den Hub öffnen", so I opened the team hub, then Planung, then Gruppen through the rail.

Steps:
  - web 1. iPad landscape 1180×820 touch, Gruppen Wednesday, four taps, back → four calls answered, saved → match · four players toggled to "keine Gruppe" (Felix Kern, Jonas Jung, Bruno Schuster, Joel Kraus), status "Speichert …", counter n=4 done=4 pending=0; after reopening Gruppen the group shows 10 and those four show "keine Gruppe" · tree /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7-12-gruppen/device/device-r2-1.ax.json (screenshot device-r2-1.png in the same folder, scratch only)
  - web 2. same, reload about 3 s after back while calls run → browser asks to leave, choose stay → mismatch · four taps on Jost Schuster, Mats Busch, Samuel Kraus, Theo Lang; back at once; counter read 3 done, 1 pending; reload issued about 1–2 s after back (not 3 s, my timing). The reload went through with no leave question (no dialog returned). After the reload the group showed 6, i.e. all four changes stored. The question was not seen.
  - web 3. after 2, reload → no question → match · reload on Gruppen with status "8 ohne Gruppe", no leave question. Tree device-r2-2.ax.json, screenshot device-r2-2.png (scratch).
  - web 4. touch, rail collapsed: tap one player, then at once a collapsed rail entry → rail opens, page stays → match · Robin Lang tapped, then Erfassen in the collapsed rail: rail labels appeared, page stayed on Gruppen, status "Speichert … · 9 ohne Gruppe".
  - web 4 (second half). tap an open rail entry while the save runs → line "still saving", then the page changes once → mismatch/unproven · Tim Gruber tap and a rail entry (Heute) in parallel; the rail entry navigated at once (page showed /heute content), so no "still saving" line was observed on Gruppen; counter afterwards n=2 done=2. My timing was too slow to hit the window; the check is not clean and needs a rerun.
  - web 5. mouse, desktop 1440×900: tap a player, click a rail entry → the line, then the page changes by itself → match · Felix Kern tapped, Heute clicked at once: status "Speichert noch. Danach geht es weiter. · 9 ohne Gruppe"; page then changed by itself to /hub/mannschaft/2c4fe0ba… (my wait for "/heute" timed out only because the URL was wrong). Trees and screenshot not saved as separate files.
  - web 6. live board for 1. Mannschaft without a group → board there and says no group today → mismatch · Wednesday group of 1. Mannschaft deleted (page then showed "Noch keine Gruppen am Mittwoch…"). /admin/live shows four "Mannschaft" boards for Wednesday, 19:00–20:30: 16 players (Anton Frei …), 16 players (Ben Reinhardt …), 5 players (Aaron Ott, Anton Baumann, Felix Kern, Linus Winter, Theo Vogel; U21), 14 players (Alina Krause …; U21 Frauen). No board for 1. Mannschaft (22 players) and no text "no group today"; the page has no team choice, only "Anderen Athleten wählen". Board names are not labelled by team; the team assignment is by player names. Page text read via exec "read" (not saved as file).
  - web 7. Gruppen U21 Wednesday, plan editor of a U21 player, no error, each unit shows its symbol → match with a caveat · Gruppen U21 opened with Wednesday, no error. Plan editor for Aaron Ott (U21 – Kraft & Athletik, week 6) opened, no error. The symbol ("Zeichen") appears once per training day (Montag, Mittwoch, Freitag: "Neutral, Vorschlag der App"), not on each unit row; I could not see a per-unit symbol in the tree. Tree device-r2-7.ax.json, screenshot device-r2-7.png (scratch).

Pending lanes: none (android and ios not part of this round).
Blocked tool calls: none (no refusals). The first step-4 attempt ran out of sync, see above.

Notes for the lead (not analysis):
- Data changed on U21 (Felix Kern, Jonas Jung, Bruno Schuster, Joel Kraus, Jost Schuster, Mats Busch, Samuel Kraus, Theo Lang, Tim Gruber, Robin Lang toggled; U21 Wednesday group now 5, nine players without group) and on 1. Mannschaft (Wednesday group deleted). Restore is yours.
- Scratch files: device-r2-1.ax.json and .png, device-r2-2.ax.json and .png, device-r2-7.ax.json and .png. Steps 3–6 have no separate tree file.
- Dev server on 3112 stopped; headless tab closed; no emulator used.


### Lead: Nachprüfung der drei offenen Punkte (d7c298c, Port 3112, Chromium, Aufrufe um 2 s verzögert)
- Punkt 2, Neuladen 3 s nach „Zurück“: Rückfrage kam (1), nach „Bleiben“ alle 4 von 4 gespeichert. Danach erneut geladen: keine Rückfrage. Der Tester hatte neu geladen, als vermutlich schon alles gesendet war.
- Punkt 4b, Finger: erster Tipp öffnet die Leiste (56 → 224 px), Seite bleibt. Zweiter Tipp: „Speichert noch. Danach geht es weiter.“, dann genau ein Seitenwechsel, 1 von 1 gespeichert.
- Punkt 6: Mittwochsgruppen aller Mannschaften kurz auf einen anderen Tag gelegt: Die Tafel steht und sagt „Heute kein Training / Für diesen Wochentag ist keine Gruppe eingeteilt“. Die Tafel zeigt alle eigenen Mannschaften zusammen; hat nur eine keine Gruppe, erscheint für sie nichts. So war es auch vorher.
- Testdaten danach wie Sicherung.

## Documentation report — ath-pz7.12 (Durchgang 2)
Did: `docs/aenderungen.md` (Zeile ath-pz7.12: „Gerät: folgt“ ersetzt), `docs/fehlerarchiv.md` (Zeile ath-pz7.12: Neuladen nach „Zurück“, Probe des Lead, „Bleibt offen“ bestätigt), `ARCHITEKTUR.md` (Zeile `lib/gruppen/warteschlange`: Rückgabe von `leereRest`, `LeerenEnde`, Nutzung in `GruppenSeite`).
Why: Fakten aus dem Auftrag und dem Bericht (Zeilen 1135, 1225, 1272); Code gelesen: `leereRest`/`LeerenEnde` in `warteschlange.ts`, `leerenSatz`/`leerenBeginn`/`leerenEnde` in `GruppenSeite.tsx`. Offen-Satz stimmt weiter (Abmelde-Knopf nicht gehalten, Verdrahtung ohne Test); nur „weiter“ ergänzt.
Left for the lead: keine Statuswörter.
Checks: `node scripts/check.mjs gruppen` GRUEN (2 Testskripte), `node scripts/check.mjs belege` GRUEN. Namen in ARCHITEKTUR per Lesen von `warteschlange.ts` und `GruppenSeite.tsx` bestätigt.
Task summary (draft for the user): Gruppen wurden in zwei Runden nur in Headless-Chromium geprüft (iPad quer mit Touch, Desktop mit Maus), nie auf einem echten iPad. Ein Link in der App wartet, bis alles gespeichert ist; „Zurück“ schickt den Rest im Hintergrund; ein Neuladen währenddessen fragt nach, wer „Verlassen“ wählt, verliert den ungesendeten Rest.
Questions raised: Zahlen „2 von 4“ und „7 von 7“ aus Bericht (Lead-Läufe) übernommen, nicht neu gemessen. Zahl „4 von 4“ stammt aus der Probe im Bericht.
Blocked tool calls: none

## Gate B
HG 30.12.2026: „Yes darfst du“ (Freigabe Sprint 2 bis 31.12. 01:00). Übernommen als 4104630, Baum gleich dem des Branches (865f36d), auf GitHub bestätigt. Voller Prüflauf lief an d7c298c; danach nur drei Dokumente geändert (81c4915), die vier Testskripte, die sie lesen, Exit 0. CI ruht bis Januar.
