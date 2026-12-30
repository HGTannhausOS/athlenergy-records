## Critical review — ath-pz7.7
Reviewing: diff 74de093..bf53287 (d452643 backend, bf53287 frontend), depth standard, round 2
Verdict: pass (kein Befund der Klasse a; drei h)

Findings:

  - N1 · `scripts/test-zeichen-kopierwege.mjs:110-118, 150-162` (Scan Teil A) — Problem: Ein Abfrage-Builder in einer Variablen ist für den Scan unsichtbar. `kette(n)` steigt nur über die Elternkette von `.from(…)` auf. Bei `const u = supabase.from("training_exercises"); await u.insert(…)` hat `.from` keine Kette, und die Einfügestelle fehlt in `uebungStellen`. Ebenso unsichtbar bleibt ein dritter Aufrufer von `copyDayExercises(…, wahl)`, der `null` übergibt: Die Wahl ist dort ein Parameter, und der Aufrufer hat selbst keine Einfügestelle. · Trigger: Mutation m3 (unten): ein neuer Kopierweg `kopiereEinheitUeberVariable` holt das Ziel über `getOrCreateDay` und fügt über eine Builder-Variable ein, ohne Wahl. Ergebnis „OK – 77 Pruefungen gruen“, und `--liste` nennt die Funktion nicht. · Fix: In `schreibstellen` auch `.from("<Übungs- oder Tagestabelle>")` ohne Schreibkette melden, wenn das Ergebnis einer Variablen zugewiesen wird (oder jede `.from(<Tabelle>)` ohne Kette in einer Liste verlangen), dazu m3 als Selbsttest. Aufrufer von `copyDayExercises` aufzählen und ihre Zahl prüfen. · Owner: backend · Class: h — heute schreibt kein Weg so (die `--liste` der Kopie zeigt alle Einfügestellen mit Kette); wird b, falls der Plan von ath-pz7.5 einen neuen Kopierweg bringt. · In diff: yes

  - N2 · `src/app/admin/plans/actions.ts:1918-1923` (`kopiereTage`) — Problem: Durch die Umstellung steht die Notiz der Quelle jetzt VOR dem Leeren am Ziel (vorher danach). Scheitert „Zieltag leeren“, trägt das Ziel seine alten Übungen und die Notiz der Quelle. Die Meldung sagt das ehrlich („Teilweise gespeichert: Notiz des Zieltages schreiben. Nicht: Zieltag leeren“). Es ist trotzdem ein neuer Mischzustand. `copyTemplateDay` schrieb die Notiz schon vorher vor dem Leeren, dort ist nichts neu. · Trigger: Datenbankfehler beim Löschen in „Tag kopieren“ oder „Woche kopieren“. · Fix: Im ersten Update nur `unit_symbol: null` setzen und die Notiz mit der neuen Wahl nach den Übungen schreiben. Oder es so lassen und den Mischzustand im Kommentar nennen. · Owner: backend · Class: h — tritt nur nach einem Datenbankfehler auf, die Meldung stimmt, und keine Wahl ist falsch. · In diff: yes

  - N3 · `src/app/admin/blocks/actions.ts:1079-1082` (`uebernehmenSchritte`) — Problem: Den Schutz „zwei Quelltage mit gleichem Datum und gleicher Einheit“ erreicht kein Lauf. Die Quelle ist ein einziger Plan, und `uq_training_days_plan_date_unit` (0102:41-43, `(plan_id, date, coalesce(unit_no,1)) where date is not null`) verbietet genau diese zwei Zeilen. Der Kommentar beschreibt einen Fall, den das Schema ausschließt. Ein Test dafür fehlt, aber er wäre auch nur gegen die Attrappe möglich. · Trigger: keiner im heutigen Schema. · Fix: Im Kommentar den Index nennen („vom Schema ausgeschlossen, Schutz für den Fall ohne 0102“). Die Bedingung kann stehen bleiben. · Owner: backend · Class: h — Wortlaut, nichts erreichbar. · In diff: yes

Class closed:
- F1 (Anzeige der Auswahl): **closed**.
- F2 (Scan): **nicht geschlossen**. Offen sind diese Achsen:
  1. `.rpc(…)`, bereits ath-xrmd;
  2. ein Builder in einer Variablen und die Wahl als Parameter eines Helfers (N1);
  3. ein Muster deckt nur eine von mehreren Schreibstellen eines Rumpfs. Seit diesem Pass erfüllt auch der neue `schreibeWahlen(…null…)`-Aufruf das Muster `WAHL`. Mutation m4 zeigt, dass Teil B diese Lücke für die gelisteten Wege fängt;
  4. „14 Kopierwege und 3 Leerwege“ zählt weiter die eigene Liste.
  Geschlossen ist die Achse aus Runde 1 (Kopierweg über einen Helfer mit Einfügestelle, m1), ebenso Kommentare im Muster und `.from(<Variable>)`.
- F6 (Zählung der Setz-Aktionen): **closed** (die Gegenproben m2 von backend wurden je genau an der erwarteten Prüfung rot).

Evidence:
- **F1, `ZeichenWahl.tsx` ganz gelesen.**
  - Wochenwechsel: `key={einheitKey}` (`:110`), in beiden Editoren `${week}-${weekday}-${unitNo}` (`PlanEditor.tsx:796`, `TemplateEditor.tsx:865`). Die Woche ist Komponentenzustand (`PlanEditor.tsx:98`, `TemplateEditor.tsx:456`), keine Navigation.
  - Gleicher Stand kommt zurück: `lokal` wird nach dem letzten Speichern verworfen (`:149-151`). Danach holt ihn kein späterer gleicher Stand zurück, weil er nicht mehr existiert.
  - Die Seite antwortet vor oder nach dem Speichern: `zeichen` kommt vom Server (`page.tsx`) und ist zwischen zwei Lieferungen dasselbe Objekt. Der Client baut es nicht neu, `grep zeichen` in beiden Editoren findet nur die Weitergabe. Jede Lieferung nach `fertig` beendet das Getippte (`:143`). Ob eine Lieferung vor dem Schreiben gestartet sein und nach der Antwort ankommen kann, habe ich in Next 14.2.35 nachgelesen (`node_modules/next/dist/shared/lib/router/action-queue.js:111-143`): Server-Aktionen und `router.refresh` laufen in einer Warteschlange, eins nach dem anderen. Ein vor der Aktion eingereihtes Neulesen endet vor ihr, ein späteres liest den geschriebenen Stand.
  - Abbau während eines Speicherns: Das alte Exemplar ruft noch `onChange`, `setLokal` am abgebauten Exemplar tut nichts, und das neue zeigt den Stand der Seite.
  - Eine Speicherung, die nie antwortet: Next löst eine Aktion nicht auf, die eine Navigation verworfen hat (`action-queue.js:60-63`, `:121-135`). Das passiert nur beim Verlassen der Seite, also mit Abbau, und danach folgt ein Neulesen (`needsRefresh`). Eine hängende Aktion blockiert ohnehin die ganze Warteschlange von Next; die eigene `kette` sperrt nichts zusätzlich. Bis zur Zeitgrenze des Servers steht das Getippte, das ist die gewollte optimistische Anzeige. `melde` wirft nur Next-Steuerfluss weiter (`useActionResult.ts:144-161`), sonst liefert es `ok:false`.
  - Kein Weg zeigt dauerhaft eine nicht gespeicherte Wahl.
- **F5, je Weg die `null`-Menge gegen die Menge verglichen, die geleert bzw. beschrieben wird:**
  - `applyDayTemplateForRoster` (`:1614-1620` gegen die Schleife `:1622-1655`): freie Wochentage × Einheiten der Vorlage. Das ist genau die Menge, die die Schleife leert. `tage` kommt aus `tageDerPlaene`, also alle Tage, nicht nur belegte (`belegung.ts:760`).
  - `zieleSchreibenSchritte`: `writableDayIds` für `null` und Löschen; „nur Lücken“ und gesperrte stehen nicht in `writable` (`:2264-2269`).
  - `uebernehmenSchritte`: nur Ziele mit 0 Übungen; belegte und Ziele außerhalb des Blocks bleiben unberührt.
  - `kopiereTage`: fehlende Quelle und Sperre mit `continue` vor jedem Schreiben (`:1902-1909`).
  - `copyTemplateDay`: fehlende Quelle mit `return` vor `schreibAktion` (`:516`).
  - `applyTemplateToDayId`: `null` erst nach allen Lesungen, unmittelbar vor dem Löschen.
  - Leerwege: `null` und Löschen auf derselben Menge.
  - Kein Ziel, das unberührt bleiben muss, verliert seine Wahl. Den Preis bei den Leerwegen (eine volle Einheit verliert die Wahl, wenn das Löschen danach scheitert) hat backend benannt; er folgt der Entscheidung des Leads.
  - Dritte Phase in `uebernehmenSchritte`: `ziele` hat eindeutige `destId`s, also kein Ziel mit zwei Wahlen (N3).
- **F2:**
  - Mutation **m4** (Kopie, letzter `schreibeWahlen` in `uebernehmenSchritte` entfernt) → „ROT – 1 von 77“, und zwar genau an „FAIL uebernehmenSchritte: übertragene Einheit trägt die Wahl, erwartet [true,"full"] erhalten [true,null]“. Teil A blieb grün. Danach mit Edit zurückgesetzt.
  - Mutation **m3** (Kopie, `kopiereEinheitUeberVariable` am Ende von `plans/actions.ts`, `grep -c` → 1) → „OK – 77 Pruefungen gruen“; `--liste` der Kopie ohne die Funktion.
- **F3:**
  - `loadBlock` setzt `katalogFehler = ZEICHEN_KATALOG_FEHLT` bei Fehler oder fehlendem Katalog (`blocks/actions.ts:363`), sonst `null`.
  - 14b in `test-belegung` prüft Satz, kein Datenbanktext, `zeichen` null, Zelle bleibt „filled“. Die beiden Gegenproben hat backend gemacht.
  - Der Wortlaut stimmt. Die Blockansicht zeigt das Feld noch nicht; das gehört zu ath-pz7.5 (backend, Questions raised).
- **F4:**
  - Beide Sätze nur bei `zeichenProblem`, gespeist aus derselben Lesung (`page.tsx`); die Warm-up-Vorlage bekommt keinen.
  - `dayIds` sind alle Tage des Plans bzw. der Vorlage (`page.tsx:177`, `:119`), „Hier liegen 1 000 oder mehr Übungszeilen“ stimmt also. Bei genau 1 000 Zeilen ist „so viele liest die Seite nicht auf einmal“ streng genommen zu viel gesagt. Die Seite kann den Fall nicht unterscheiden; kein Befund.
  - **Closed.**
- **F6:** Alle drei Aktionen rufen `s.geaendert`. `ZEICHEN_KEIN_RECHT` hat keinen Leser mehr (`grep`). Die Wortlaute „Zeichen wurde nicht gespeichert/zurückgenommen …“ stimmen. **Closed.**
- **F7:**
  - `aria-haspopup="dialog"` und `aria-controls` nur bei offener Auswahl, `role="dialog"` mit `id`.
  - `onBlur` schließt nur, wenn der Fokus auf ein Element außerhalb geht. Die feste Klickfläche ist nicht fokussierbar und liegt in der Wurzel.
  - Das Portal ist nicht gebaut, sichtbar geprüft bei 1024×1366 und 502×1088. 1180×820 quer, die rechte Spalte und echtes VoiceOver bleiben für device.
  - Der Satz „Safari gibt einem angetippten Knopf keinen Fokus“ ist im Bericht als ungeprüft gekennzeichnet. Code: **closed**; das Gerät steht aus.
- `node scripts/check.mjs zeichen` → „GRUEN – tsc und 2 Testskripte (25.0 s)“; `node scripts/check.mjs belegung` → „GRUEN – tsc und 1 Testskripte (8.0 s)“.
- **Projekt unberührt:** `git diff --exit-code` → keine Ausgabe, Exit 0; `git status --untracked-files=all` → „On branch review/ath-pz7.7-diff-r2 / nothing to commit, working tree clean“.
- Die Berichte backend-2 und frontend-2 tragen `Blocked tool calls:`; die „Blockers: none“ halten. Gesundheitsdaten: keine berührt.

Nur der device-Durchgang kann zeigen: F1 am Gerät (Wochenwechsel, zwei schnelle Tipps, Einheiten-Plan `mode = unit`, nicht gesehen); F7 bei 1180×820, rechte Spalte, VoiceOver und echte Tabulatortaste; die Sätze aus F4 sieht man nur mit erzwungener Ursache.

Not checked: `copyBlockWeek` und die neuen Zeilen (ath-xrmd); `DayCard` mit Notiz, Uhrzeit und Name sowie die Editoren ohne `selectAll` (legt der Lead an); Teil B der Attrappe Fall für Fall im Wortlaut (nur die Tabelle von backend und m4); `applyTemplateToPlan` und die Aufrufer von `applyTemplateToDayId` über das Weiterwerfen hinaus; `test-migrations` (laut Brief rot bis zum docs-Durchgang); Ladezeit (keine Seite und kein Lader in diesem Diff berührt, außer `loadBlock` ohne neue Abfrage).

Blocked tool calls: none. Die einzelnen `Edit`-Versuche an der Kopie mit nicht eindeutigem Text hat das Werkzeug abgelehnt (keine Sperre). Danach habe ich mit mehr Kontext wiederholt.

Leftovers (Scratch, nicht gelöscht): `kopie/` (rsync des Worktrees ohne `node_modules`, `.git`, `.next`, `.lokal`; `node_modules` als Link auf den Worktree). Darin trägt `src/app/admin/plans/actions.ts` die Mutante m3; `blocks/actions.ts` ist auf den Stand des Projekts zurückgesetzt. Im Projekt nichts.

Tracker-Vorschlag (ich schreibe nichts): N1 an ath-xrmd anhängen oder als eigener h-Befund (`group:` wie F2), Files `scripts/test-zeichen-kopierwege.mjs`, Size S. N2 und N3 sind Kleinigkeiten im Diff, fixierbar in einem kleinen Durchgang ohne neue Runde, sonst h mit Files `src/app/admin/plans/actions.ts` bzw. `src/app/admin/blocks/actions.ts`.
