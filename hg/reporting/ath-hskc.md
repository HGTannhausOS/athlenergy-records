# Report — ath-hskc

## Task: ath-hskc
Bead: ath-hskc · Branch: task/ath-hskc-offene-saetze
Plan: hg/implementation_plan/ath-hskc.md — mit ath-m4o. Freigabe: HG 30.12., Nachtdialog (bauen und prüfen). Review depth: deep.

### Dispatched
- backend 1 · ctx_553cb5722dde → 985a42d
- frontend 1 · ctx_6251bc03f8d4 → aa0f04d
- critical 1 (deep) · ctx_e0ebf2f1d5fc → concerns, 1 a, 4 h
- frontend 2 · ctx_4ebcab84385c → 0ce0d5f
- docs 1 · ctx_77e24825163c → aaaa6c2
- critical 2 · ctx_75862702e956 → pass, 1 h
- device 1 · ctx_5d29e0d81681 (aaaa6c2, Port 3124) → mismatch in Schritt 1 (Ort des Hinweises), sonst match

### Cross-agent adjustments
- device 1, Schritt 1: Die Werte standen wieder da. Der Hinweis steht in der Übersicht des Trainings, wo er auch vor der Aufgabe stand; der Brief des Leads nannte „auf der Seite“. Kein Fehler dieser Aufgabe.
- device 1, Schritt 7: Die Aussage „Sprint-Werte sind auf dem Server gesichert“ stimmt nicht. Der Lead hat in der lokalen Datenbank nachgesehen: Es standen nur die zwei Sätze aus Schritt 6 da. „gesichert“ meint das Gerät. Der gleiche Wert in Satz 2 ist der übliche Vorschlag aus Satz 1 (abgeleitet, nicht eigens gemessen).
- Belege von device: Baumdateien nur zu den Schritten 1, 5 und 7, ein Bild; Schritte 2, 3, 4 und 6 stützen sich auf den Bericht und auf die Browserläufe von frontend 1 und 2. iPad nur im Hochformat, Querformat ließ sich nicht einstellen.
- Demo-Daten vom Lead zurückgesetzt (2 Sätze, 1 Maximalwert, Datum der Einheit; gezählt: 0 · 1080 · 1969 wie vorher). Der eine gemeldete Beginn (`training_starts`) des Tages ist durch das Speichern weg und nicht wiederhergestellt.

### Blocked tool calls
- frontend 1: `sed -i` auf ein eigenes Skript im Scratchpad vom Worker-Guard abgelehnt → danach mit Edit geändert. Harmlos; genannt, weil es dasselbe auf anderem Weg war.
- backend 1, frontend 2, critical 1, 2, docs 1, device 1: keine → Audit-Log gelesen: keine Ablehnung

### Review
Diff r1 (deep): concerns, 1 a (SetFocus zeigte nach Korrektur den alten Wert, der nächste Tipp schrieb ihn zurück) → im Browser nachgestellt und behoben; 4 h → zwei behoben, zwei in ath-iij6. r2: pass, 1 h → ath-iij6.

### Findings routed
- ath-iij6 (h). ath-m4o geschlossen (nicht erreichbar), ath-ry8 geschlossen (schon mit ath-a13 behoben).

### Autopilot decisions
not under autopilot

### CI
- GitHub gesperrt (ath-ruq). Lokal an aaaa6c2: tsc, 155 von 155 Testskripten; `next build` exit 0. Danach nur eine Zeile in docs/aenderungen.md. Belege: evidence/ath-hskc/lead.
- Gate B: offen, wartet auf HG (Kleinigkeiten: kein Merge ohne Ja).

### Documentation
- docs 1; Geräteergebnis vom Lead nachgetragen.

### Specialist reports

## Backend report — ath-hskc (Durchgang 1)

Did:
- `src/lib/training/entwuerfe.ts`: neuer Kopfpunkt 5 „Offene Saetze“; neues Feld `OFFENE_SAETZE_FELD = "offeneSaetze"`, Typ `OffeneSaetze = Record<string, Partial<SetState>>`; neue Funktionen:
  - `offeneSaetzeLesen(roh: unknown): OffenerEntwurf[]`: die eine Lesart des Schluessels `"<uebung>:<satz ab 0>"` (getrennt am letzten Doppelpunkt, Satz ohne fuehrende Null, `Number.isSafeInteger`). Fremder Inhalt faellt weg, wirft nie: kein Objekt → `[]`; kaputter Schluessel, Wert kein Objekt → Eintrag weg; nur die zehn Felder von `SetState` (Liste mit `satisfies readonly (keyof SetState)[]`), nur Text; bleibt kein Feld → Eintrag weg.
  - `offeneSaetzeDieGelten(offeneSaetze: unknown, form: unknown): OffeneSaetze`: genau die offenen Saetze, die `mitOffenenEntwuerfen` in DIESES Formular holte (Zeile da, traegt noch nichts, danach etwas drin). Wirft nie.
  - privat `anZeilen` (nur Eintraege, deren Zeile eine Liste mit Objekt an der Stelle ist: fremder Aufbau) und `formMitOffenen` (ruft `mitOffenenEntwuerfen`).
  - `abweichungenDerUebungen` nimmt optional `offeneSaetze`: erst `formMitOffenen`, dann gezaehlt wie bisher. `abweichungen` (→ `traegtEchteEingabe`, `ungespeicherteEntwuerfe`, `naechsterStempel`) und `fruehererEntwurf` geben `d.offeneSaetze` weiter.
- `src/lib/training/beginn.ts`: `begonneneUebungen` nimmt optional `offeneSaetze` und gibt es an `abweichungenDerUebungen` weiter (Doku im Funktionskopf).
- `scripts/test-entwuerfe.mjs`: Abschnitt 7 (Lesen fremden Inhalts, echte Eingabe, eine Rechnung mit `mitOffenenEntwuerfen`, `offeneSaetzeDieGelten`, Abweichungen je Uebung, Warnung, Stempel, Angebot, Aufraeumen); Quelltextpruefung in Abschnitt 5 verlangt jetzt auch den Aufruf `mitOffenenEntwuerfen(`.
- `scripts/test-beginn.mjs`: Block „Offene Saetze“ in Abschnitt 1 (begonnen, erfasster Satz gewinnt, Pace, Warm-up, fremder Inhalt, gleiche Antwort wie `traegtEchteEingabe` in 7 Faellen, die sich trennen).
- Nicht geaendert: `src/lib/training/day.ts` (`mitOffenenEntwuerfen` bleibt die eine Regel), `scripts/test-satz.mjs` (nichts an `lib/training/satz` beruehrt), alle Dateien von frontend.

Why:
- Plan Regel „Als echte Eingabe zaehlt genau das, was `mitOffenenEntwuerfen` beim Speichern ins Formular holte“: Darum ruft `entwuerfe.ts` diese Funktion selbst, statt die Bedingung (Zeile leer nach `setHasInput`, danach etwas drin) nachzubauen. Der offene Satz geht in das Formular, und ab da laeuft dieselbe Rechnung wie fuer jeden Satz (`satzUnveraendert`, `gleicherSatz`). Damit tragen Warnung, Stempel, Angebot und Beginn automatisch dieselbe Antwort (Fehlerfamilie „Zweite Antwort auf dieselbe Frage“).
- `offeneSaetzeDieGelten` gibt es, damit Wiederherstellen und Zaehlen sich nicht widersprechen (Risiko im Plan „Zahl und Hinweis widersprechen sich“): Was die Seite zurueck in die Ablage legt, ist genau, was gezaehlt wird (Test „dieGelten nicht leer = echte Eingabe“). Zugleich deckt sie „ein alter offener Satz ueberdeckt einen inzwischen gespeicherten“: Ein Satz, der im wiederhergestellten Formular schon etwas traegt, faellt heraus.
- Fremder Inhalt im Feld zaehlt NICHT als „unauswertbar“ (anders als fremder Aufbau in `form`): Plan „fallen weg, nie ein Absturz“, und was die Seite nicht wiederherstellen kann, soll keine Frage ausloesen, die sie nicht einloesen kann (wie der Kopf fuer unlesbare Entwuerfe sagt).
- Ein Entwurf ohne das Feld: `offeneSaetzeLesen(undefined)` = `[]`, `formMitOffenen` gibt dasselbe Objekt zurueck; alle bisherigen 226 minus Abschnitt 7 Pruefungen unveraendert gruen.

**Was sich bei `lib/training/beginn` aendert (Plan, Backend Punkt 3):** Eine Uebung, an der ein Satz getippt ist (Gewicht oder Wiederholungen, ohne RIR), gilt ab dem ersten Wert als begonnen, sobald frontend `offeneSaetze` an `begonneneUebungen` gibt. Vorher erst nach dem Tipp auf RIR (erst dann stand der Satz im Formular). Folge: Das Geraet des Athleten meldet die Uebung frueher an `training_starts`; ein Betreuer kann sie bis Speichern, Verwerfen oder Mitternacht nicht entfernen, tauschen oder leeren. Nur der Athlet meldet (`beginnMeldet = !coachMode && startAb == null`), die Betreuer-Erfassung nicht. Nicht begonnen macht: ein offener Satz an einem schon erfassten Satz, nur Pace, nur leere Felder, Warm-up. Gewollt laut Plan; ob die fruehere Meldung mehr Anfragen erzeugt, haengt an der Warteschlange (`components/training/beginnWarteschlange`, frontend), nicht gemessen.

**Alle Leser des Entwurfs (Fehlerfamilie „Halb umgestellt“).** Gesucht mit `grep -rn "mitOffenenEntwuerfen\|offeneSaetze\|offenenEntw" src scripts docs ARCHITEKTUR.md`, `grep -rn "restauriertIstEcht\|entwurfOhneSlots\|begonneneUebungen\|traegtEchteEingabe\|ungespeicherteEntwuerfe\|abweichungenDerUebungen\|naechsterStempel\|fruehererEntwurf(" src scripts -l`, `grep -rn "entwurfOhneSlots\|entwuerfeOhneSlots\|ungespeicherteEntwuerfe\|uebungenDesAngebots\|entwurfLesen" src`, `grep -rn 'entwuerfe"' src`, `grep -n "entwuerfe.current" TrainingDayView.tsx`:

| Leser | Datei (Rolle) | Was er mit `offeneSaetze` tut |
|---|---|---|
| `traegtEchteEingabe` / `abweichungen` | lib/training/entwuerfe (backend) | zaehlt sie, ueber `mitOffenenEntwuerfen` (Test Abschnitt 7) |
| `ungespeicherteEntwuerfe` → `ungespeicherteAnzahl` (Frage beim Abmelden) | entwuerfe / components/entwuerfe/ablauf (frontend) | zaehlt automatisch mit; ablauf unveraendert (Test „Warnung: Entwurf nur mit offenem Satz zaehlt“) |
| Abmelden (`entwurfSchluessel`, alle Schluessel weg) | entwuerfe / ablauf | liest keinen Inhalt; Feld geht mit dem Schluessel weg. Nichts zu tun |
| `aufraeumen` (7 Tage) | entwuerfe | liest nur den Stempel; beim Neustempeln `{...d}`: Feld bleibt (Test „Aufraeumen stempelt, offeneSaetze bleiben“); beim Loeschen ganz weg |
| `naechsterStempel` | entwuerfe, gerufen von `schreiber.schreibe` | jede Ziffer im offenen Satz stempelt neu, Oeffnen nicht, Uebernahme mit RIR plus Speichern nicht (Tests „Stempel: …“). Nur, wenn frontend das Feld in `neu` mitgibt |
| `fruehererEntwurf` | entwuerfe, gerufen von components/training/nachtrag `angebotFuerSeite` | zaehlt sie je Uebung; nur an einer inzwischen entfernten Uebung: kein Angebot, als entfernt gezaehlt (Tests „Angebot: …“) |
| `begonneneUebungen` | lib/training/beginn (backend) | neuer Parameter `offeneSaetze`; frontend muss ihn an BEIDEN Aufrufen geben (Effekt Z. ~1659 und `angebotVerwerfen` Z. ~1471) |
| `restauriertIstEcht` | components/entwuerfe/schreiber (frontend) | breitet `...a.entwurf` aus, also das rohe Feld, zusammen mit dem uebergebenen `form`: zaehlt genau `offeneSaetzeDieGelten(d.offeneSaetze, form)`. Keine Aenderung noetig, solange die Seite die Ablage mit demselben `form` fuellt |
| `schreiber.schreibe` (`echt`, „gesichert“) | schreiber (frontend) | `traegtEchteEingabe(neu)`: zaehlt das Feld, sobald frontend es in `neu` schreibt |
| `entwurfOhneSlots` („Eintraege loeschen“ durch den Betreuer) | components/training/slotStand (frontend) | **liest das Feld nicht und laesst es stehen.** Folge ohne Aenderung: form/notes/basis der Uebung fallen aus dem Entwurf, beim Wiederherstellen kommt `baseForm` (leer), und der alte offene Satz kaeme ueber `mitOffenenEntwuerfen` zurueck und zaehlte. Frontend muss hier die Schluessel der `ids` aus `offeneSaetze` streichen (Vertrag unten, Punkt 6) |
| `entwurfSaetzeGelten` | slotStand | liest nur `basis`; ein Entwurf mit `offeneSaetze` ist neu und traegt immer eine Basis (`basis.current` wird beim ersten Zeichnen gesetzt, Z. 1206) |
| `askBeforeSave` | TrainingDayView (frontend) | liest die Ablage im Speicher, nicht den Entwurf; zerlegt den Schluessel selbst (Z. ~1989): eine zweite Lesart neben `offeneSaetzeLesen` (Vertrag, Punkt 7) |
| Wiederherstellen (`hasInput` fuer „Start ueberspringen“) | TrainingDayView | zaehlt nur `restForm`; `echteEingabe` (ueber `restauriertIstEcht`) schliesst die offenen Saetze ein, der Start wird also auch nur mit offenem Satz uebersprungen |
| `uebungenDesAngebots`, `entwurfTeile`, `entwurfDatum`, `entwurfLesen`, `istEntwurf` | nachtrag / entwuerfe | lesen keinen Satzinhalt. Nichts zu tun |

Evidence:
- `npx tsc --noEmit`: ohne Ausgabe (zweimal, vor und nach den Tests).
- `node scripts/check.mjs entwurf`: „GRUEN – tsc und 2 Testskripte (56.9 s)“ (test-entwurf-ablauf, test-entwurf-verdrahtung; der Filter „entwurf“ trifft test-entwuerfe NICHT, darum eigens:)
- `node scripts/check.mjs entwuerfe`: „GRUEN – tsc und 1 Testskripte“; direkt `node scripts/test-entwuerfe.mjs`: „GRUEN test-entwuerfe: 226/226 (TZ=System)“, `TZ=Europe/Berlin …`: „GRUEN test-entwuerfe: 226/226 (TZ=Europe/Berlin)“.
- `node scripts/check.mjs beginn`: „GRUEN – tsc und 2 Testskripte“; `node scripts/test-beginn.mjs`: „beginn: 116 Prüfungen bestanden“.
- `node scripts/check.mjs trainingday` (mitOffenenEntwuerfen): GRUEN, 1 Skript. `node scripts/check.mjs nachtrag`: GRUEN, 2 Skripte. `node scripts/check.mjs slot`: GRUEN, 2 Skripte.
- Gegenproben `entwuerfe.ts`: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-hskc-offene-saetze/backend/mutanten.mjs` legt je Mutant eine Kopie (`mutant-M1.ts` … `mutant-M9.ts`, ebenda) an und laesst `test-entwuerfe.mjs` mit `ENTWUERFE_MODUL` dagegen laufen; gezaehlt ist ein Mutant nur, wenn der Exitcode ≠ 0 ist UND die benannte Pruefung FAIL meldet. Ergebnis „9/9 Mutanten rot an der erwarteten Pruefung“:
  - M1 `abweichungenDerUebungen` ohne `formMitOffenen`: ROT 213/226, „offener Satz an leerer Zeile: echte Eingabe“.
  - M2 `abweichungen` gibt das Feld nicht weiter: ROT 216/226, „Warnung: Entwurf nur mit offenem Satz zaehlt“.
  - M3 Lesen behaelt unbekannte Felder: ROT 225/226, „lesen: unbekanntes Feld weg“.
  - M4 eigene Zusammenfuehrung statt `mitOffenenEntwuerfen` (auch in erfasste Saetze): ROT 221/226, „an einem erfassten Satz: zaehlt nicht“, dazu „nur Pace“ und „gleiche Antwort wie mitOffenenEntwuerfen vorab“.
  - M5 `offeneSaetzeDieGelten` nimmt jeden: ROT 223/226, „dieGelten: nur die, die mitOffenenEntwuerfen nimmt“.
  - M6 Schluessel mit fuehrender Null: ROT 225/226, „kaputter Schluessel „a:01““.
  - M7 Angebot ohne Feld: ROT 224/226, „Angebot: nur ein offener Satz an a: angeboten“.
  - M8 Lesen wirft bei fremdem Inhalt: im ersten Lauf brach das Skript ab (rot nur durch Ausnahme, ohne benannte Pruefung). Darum laufen die direkten Aufrufe jetzt ueber `sicher(...)` (Wurf wird Wert); danach ROT 219/226, „lesen: kein Objekt („kaputt“) -> keine: ist "wirft: fremd"“.
  - M9 Zeilenfilter `anZeilen` fehlt: ROT 225/226, „Formular-Liste fehlt (b kein Array)“.
- Gegenprobe `beginn.ts`: Zeile `offeneSaetze: a.offeneSaetze,` mit Edit entfernt → „beginn: 5 von 116 Prüfungen fehlgeschlagen“ (u. a. „1 offener Satz an b: begonnen“, „1 offene Sätze: gleiche Antwort wie traegtEchteEingabe (7 Fälle)“), mit Edit wiederhergestellt, danach wieder 116 bestanden; `git diff --stat` zeigt nur die vier Dateien oben.
- Nicht gelaufen: der volle `check.mjs` (Brief), `next build`, `test-satz.mjs` (satz.ts nicht beruehrt), nichts im Browser. Ob die Seite das Feld schreibt, fuellt und mitgibt, belegt erst frontend und der Device-Durchgang.

**Vertrag für frontend:**
1. **Feld:** im Entwurf (der Text, den `schreiber.schreibe` schreibt) `offeneSaetze: Record<"<training_exercise_id>:<satzIndex ab 0>", Partial<SetState>>`, genau die Ablage `entwuerfe.current`. Name als Konstante `OFFENE_SAETZE_FELD` aus `@/lib/training/entwuerfe`, Typ `OffeneSaetze`.
2. **Sicher lesen:** `offeneSaetzeDieGelten(roh, form)` (wirft nie, fremder Inhalt faellt weg). Zum Wiederherstellen: `entwuerfe.current = offeneSaetzeDieGelten(d.offeneSaetze, restForm ?? baseForm)` mit GENAU dem Formular, das die Seite setzt und an `restauriertIstEcht` gibt; nur dann sind Hinweis und Zahl dieselbe Antwort. `offeneSaetzeLesen(roh)` gibt die Liste fuer `mitOffenenEntwuerfen`.
3. **„Echte Eingabe“ sagt** `traegtEchteEingabe` (Entwurf: Abmelden, `schreibe().echt`, `restauriertIstEcht`) und je Uebung `begonneneUebungen({ …, offeneSaetze: entwuerfe.current })`. Nichts in der Seite zaehlt selbst.
4. **Reihenfolge beim Oeffnen:** im Wiederherstellen-Effekt, synchron, BEVOR `hydrated.current = true` gesetzt wird und bevor die Satzansicht `anfangsEntwurf` liest: erst `restForm` bestimmen, dann `entwuerfe.current` aus dem Entwurf fuellen (Punkt 2), dann `restauriertIstEcht`. Vorher leeren (`{}`), wenn der Schluessel wechselt (`draftKey`), auch wenn kein Entwurf da ist; sonst traegt ein anderer Tag die Ablage des vorigen. Schreibt der Schreibe-Effekt vor dem Fuellen, steht ein Entwurf ohne `offeneSaetze` im Speicher, und die Werte sind weg.
5. **Schreiben:** `schreibe(draftKey, { …, offeneSaetze: offeneSaetzeDieGelten(entwuerfe.current, form) })` mit dem aktuellen `form`. Gefiltert, nicht die rohe Ablage: Der Entwurf traegt dann keine Werte, die nicht zaehlen und nicht zurueckkaemen (etwa Eintraege an inzwischen erfassten Saetzen, die die Ablage nach dem Speichern behaelt, „Nicht leeren“ in `askBeforeSave`); Stempel und „echt“ aendern sich dadurch nicht, weil nicht zaehlende Eintraege keine Abweichung erzeugen. Geschrieben werden muss auch, wenn sich NUR die Ablage aendert (`onEntwurf`), also ohne `form`-Aenderung: Der Effekt haengt heute an `[form, notes, …]`, und `(!dirty && curIdx === 0)` haelt ihn auf Satz 1 ohne `dirty` an. Ebenso muss `begonneneUebungen` mit dem Feld neu laufen, wenn sich die Ablage aendert.
6. **Leeren, wann:**
   - Verwerfen (`discardDraft`): schon heute `entwuerfe.current = {}`; der Entwurf ist weg. Ebenso `angebotVerwerfen` fuer den eigenen Tag, falls die Seite die Ablage fuer diesen Schluessel haelt.
   - Satz mit „−“ entfernt (`removeSet`): schon heute `delete`; danach muss der Entwurf neu geschrieben werden (laeuft ueber `form`).
   - Loeschen durch den Betreuer: schon heute `entwuerfeOhneSlots(entwuerfe.current, weg)`. **Neu noetig:** `entwurfOhneSlots` (slotStand) muss aus `offeneSaetze` des gespeicherten Entwurfs die Schluessel der `ids` streichen (etwa mit `entwuerfeOhneSlots`), sonst kommt der alte Satz nach dem Neuladen zurueck (Leser-Tabelle).
   - Uebernahme mit RIR und Speichern: nichts zwingend, `offeneSaetzeDieGelten` laesst Eintraege an erfassten Saetzen weg. Wer die Ablage nach dem Speichern leert, verliert den Korrektur-Entwurf, den `askBeforeSave` bewusst behaelt.
7. **Empfohlen (eine Lesart):** In `askBeforeSave` statt der eigenen Zerlegung `k.lastIndexOf(":")` die Liste aus `offeneSaetzeLesen(entwuerfe.current)` nehmen. Fuer gueltige Eintraege dasselbe Ergebnis, aber nur eine Stelle, die den Schluessel liest.

Questions raised:
- Sensible Daten: Der Entwurf traegt jetzt auch nicht abgeschlossene Satzwerte (Gewicht, Wiederholungen; Leistungswerte, im Entwurf neben RIR, Notizen, Anstrengung schon heute). Gleiche Ablage, gleiches Loeschen (Abmelden, 7 Tage, Verwerfen); keine neue Kategorie. Mit Punkt 5 (gefiltert schreiben) und Punkt 6 (`entwurfOhneSlots`) bleibt nichts liegen, was die Seite nicht mehr zeigt. Ohne Punkt 6 bliebe nach „Eintraege loeschen“ ein alter Wert auf dem Geraet.
- An den Lead: keine Frage offen.

Blockers: none

Blocked tool calls: none

Vorschlaege fuer den Lead (kein Tracker-Schreiben durch mich):
- `ARCHITEKTUR.md` Zeile 85 (docs): nach `abweichungenDerUebungen (…)` ergaenzen: „`offeneSaetzeLesen`/`offeneSaetzeDieGelten` (ath-hskc: Feld `offeneSaetze` = getippte Saetze ohne RIR, `"<uebung>:<satz ab 0>"`; zaehlen genau wie `day.mitOffenenEntwuerfen` sie beim Speichern holte, fremder Inhalt faellt weg; dieselben kommen beim Oeffnen zurueck)“; in der Zeile zu `lib/training/beginn` den Parameter `offeneSaetze` nennen.
- Befund Klasse h fuer den Fall, dass frontend Punkt 7 nicht mitmacht: `askBeforeSave` zerlegt den Ablage-Schluessel neben `offeneSaetzeLesen` ein zweites Mal (Files: src/components/training/TrainingDayView.tsx; Size: S).
- Artefakte im Scratch (meine, nicht geloescht): `mutanten.mjs`, `mutant-M1.ts` … `mutant-M9.ts`.

## Frontend report — ath-hskc

### Did
Getippte Sätze ohne RIR (die Ablage `entwuerfe`) gehen jetzt mit in den Geräte-Entwurf (Feld `offeneSaetze`) und kommen beim Öffnen zurück. Alle sieben Punkte des Backend-Vertrags sind verdrahtet.

**`src/components/training/TrainingDayView.tsx`**
- Öffnen (Effekt `[draftKey]`): Ablage und `offeneZuletzt` werden vor dem Lesen geleert (Schlüsselwechsel). Gefüllt wird synchron mit `offeneSaetzeDieGelten(d[OFFENE_SAETZE_FELD], restForm ?? baseForm)`. Das ist genau das Formular, das auch an `restauriertIstEcht` geht, und es geschieht vor dem Hinweis und vor `hydrated.current = true`. Danach `setAblageStand(n+1)`, damit bereits gebaute Satzansichten neu entstehen und `anfangsEntwurf` neu lesen.
- Schreiben: Der alte Schreibe-Effekt ist jetzt `entwurfSichern(ausAblage)`. Er schreibt `offeneSaetze: offeneSaetzeDieGelten(entwuerfe.current, form)` (Feld fehlt, wenn leer). Er wird auch von `ablageSetzen` aufgerufen (nur die Ablage ändert sich, `form` nicht). Aus der Ablage wird nur geschrieben, wenn sich der gefilterte Inhalt geändert hat (`offeneZuletzt`).
- Kein Neuzeichnen je Ziffer: Der Ablage-Pfad setzt keinen State. `savedAt` wird dort höchstens alle 20 s neu gesetzt (Ref `savedAtRef`). Es wird je Änderung geschrieben und nicht gesammelt, daher geht die letzte Ziffer beim Schließen nicht verloren.
- Neue Sperre `nachOeffnen`: Im Durchgang, in dem das Öffnen die Ablage gefüllt hat, sieht der Schreibe-Effekt noch das Formular vor dem Wiederherstellen. Ohne die Sperre schrieb er das leere Formular über den Entwurf (Satz 1 mit RIR wäre weg). Der Durchgang schreibt deshalb nichts.
- `beginnMelden()` (eine Stelle) und `offeneSaetze: entwuerfe.current` an allen 3 Aufrufen von `begonneneUebungen` (Effekt, `angebotVerwerfen`, `handleSave`).
- Löschen: `discardDraft` leert die Ablage und baut die Satzansichten neu (`setAblageStand`). `clearDraft` setzt `offeneZuletzt` und `savedAtRef` zurück. Der Pfad `removeSet` läuft über `entwurfOhneSlots`.
- `askBeforeSave`: `mitOffenenEntwuerfen(form, offeneSaetzeLesen(entwuerfe.current))`. Das eigene `lastIndexOf(":")`-Parsen ist weg.
- Satzansichten: Der Schlüssel der `SatzEingabe` und der `SetFocus` trägt `${ablageStand}`. `SetFocus` bekam `anfangsEntwurf` (vorher gab es dort keinen Weg zurück) und meldet über `ablageSetzen`.

**`src/components/training/satz/SatzEingabe.tsx`** (nur dieser eine Effekt): meldet `onEntwurf` nicht mehr beim Bauen, sondern nur bei Änderung (`zuletztGemeldet`). Fund aus dem Betreuer-Lauf: Eine eben gebaute, noch leere Instanz meldete `{}` und löschte den wiederhergestellten Satz wieder aus Ablage und Entwurf. Die Athlet-Ansicht blieb davon verschont, weil dort die Satzansicht erst nach dem Wiederherstellen entsteht. In der Betreuer-Erfassung `/admin/live/[dayId]` ist sie schon beim ersten Zeichnen da.

**`src/components/training/slotStand.ts`**: `entwurfOhneSlots` entfernt auch die `offeneSaetze`-Schlüssel der gelöschten Übungen (Trennung am letzten Doppelpunkt, ein Feld anderer Form bleibt unberührt).

**Tests** (jeweils mit Gegenprobe, die rot wird):
- `scripts/test-entwurf-verdrahtung.mjs`: Regel R11 mit 12 + 4 Gegenproben (Öffnen-Reihenfolge, Schreiber, 3× `ablageSetzen`, `anfangsEntwurf`-Stellen, `ablageStand` im Schlüssel, Sperre `nachOeffnen`, `zuletztGemeldet` in `SatzEingabe`, `askBeforeSave`).
- `scripts/test-slot-stand.mjs`: `regelnOffeneSaetze` (funktional) mit Mutant ohne den Block.
- `scripts/test-beginn-warteschlange.mjs` (V2 neu, V12, S17–S20) und `scripts/test-nachtrag.mjs` (W5, W3b): an die neue Form von Effekt und `begonneneUebungen`-Aufrufen angepasst.

### Why
Satz 2 des Leitplans: Ein stiller Verlust darf nicht wie ein Ergebnis aussehen. Vorher lebten Gewicht und Wiederholungen ohne RIR nur im Speicher der Seite und waren nach Verlassen, Neuladen oder Abmelden weg. Die Zählregel liegt im Backend (`mitOffenenEntwuerfen`, `offeneSaetzeDieGelten`). Das Frontend ruft sie nur und baut keine zweite.

### Evidence
Checks im Endstand, alle GRUEN:
- `node scripts/check.mjs entwurf` (2 Skripte, 64,8 s)
- `node scripts/check.mjs entwuerfe`
- `node scripts/check.mjs slot`
- `node scripts/check.mjs beginn`
- `node scripts/check.mjs nachtrag`
- `node scripts/check.mjs design`
- jeweils inklusive `tsc --noEmit`
- `test-entwurf-verdrahtung` einzeln: 119/119

Nicht gelaufen: kompletter `check.mjs`, `next build`, Device-Durchgang. Anweisung der Aufgabe.

Browser (Dev-Server Port 3134 von mir gestartet und beendet; Handy iPhone 13 als Athletin, iPad quer als Athletiktrainer; Anmeldung nur über `scripts/ui/sitzung.mjs`):
- **Athlet (lauf1–3, 5, 10):**
  - Gewicht und Wiederholungen ohne RIR tippen, dann Neuladen: Werte stehen im Feld ("7 Wdh." / "62 kg"). Der Startschirm wird übersprungen (Satzansicht), der Hinweis "Nicht gespeicherte Eingaben wiederhergestellt" erscheint.
  - Verlassen über "Training verlassen" und Wiedereinstieg über den Link: Werte da.
  - Letzte Ziffer: `page.close` sofort nach dem Tippen, neue Seite zeigt den Wert und der Entwurf trägt ihn.
  - Abmelden-Frage zählt den offenen Satz ("1 Training nicht gespeichert").
  - Verwerfen: Entwurf leer, Seite zeigt wieder die Vorschläge (5 Wdh. / 122,5 kg), nach neuem Tippen trägt der Entwurf nur den neuen Wert.
  - RIR dazu und Speichern: `offeneSaetze` wird null, Satz im Formular, nach Speichern Entwurf leer.
  - Satz 1 mit RIR im Formular und Satz 2 offen: nach Neuladen steht beides (Formular `{"b8a5":1}` und offene Sätze).
- **Betreuer `/admin/live/<Tag>` (lauf7, 8, 11):**
  - `SatzEingabe` (Gewicht 88) und `SetFocus` (Dauer 5:30, Strecke 30) kommen nach Neuladen zurück.
  - Verwerfen leert Ablage und Feld.
- **Laufzeit-Mutanten, alle zurückgenommen:**
  1. Ohne `setAblageStand` im Öffnen: Betreuer-Erfassung zeigt nach Neuladen wieder 122,5 kg (rot, die Zählung ist dort nötig). Der Athlet-Pfad blieb grün, weil dort die Satzansicht nach dem Wiederherstellen gebaut wird. Ehrlich: Dieser Mutant beweist die Zählung nur für die Betreuer-Erfassung.
  2. `SatzEingabe` meldete beim Bauen (alter Zustand): löschte den Entwurf, die Betreuer-Erfassung zeigte nichts. Das war der gefundene Fehler.
  3. Ohne Sperre `nachOeffnen`: Satz 1 mit RIR ging nach Neuladen aus dem Formular verloren (`{}`), Satz 2 stand falsch auf 122,5 kg.
  4. Ohne `setAblageStand` in `discardDraft`: das Getippte stand nach Verwerfen weiter im Feld (88 kg). Mit Zählung steht dort 122,5 kg.
- **Beginn-Meldung (lauf12):** Ein Satz nur mit Gewicht (kein RIR) meldet die Übung als begonnen (`melden`, Zeilen in `training_starts` 1, Bestand von einem früheren Lauf). Verwerfen nimmt alle zurück (`zuruecknehmen`, 0 Zeilen). Das entspricht `begonneneUebungen` mit `offeneSaetze`.
- **Schreibzugriffe:** Ein Schreibzugriff je Änderung (Zähler `Storage.setItem`). Kein Profiler, "kein Neuzeichnen je Ziffer" ist durch Bauweise belegt (kein State im Ablage-Pfad, `savedAt` höchstens alle 20 s), nicht gemessen.
- **Hinweis zu `beforeunload`:** Der Hinweis erscheint erst nach einem Wiederherstellen (`dirty`), nicht beim ersten Tippen. Der Entwurf ist trotzdem gesichert. Das war schon vorher so.

**ath-m4o** (geplante Pace als gelaufene gespeichert?): nicht erreichbar, nichts geändert. `SatzEingabe` rendert nur für `isStrengthType` (`!conditioning && !speed && !jump && !throwCat`). Das Feld `pace` liefert `fieldsFor` nur für `conditioning` und `speed`, und die laufen über `SetFocus`. Dort ist `vorschlagSpeichern("pace") === false` (B-48), und `SatzEingabe.alleWerte` läuft nur über die Felder und RIR (und Seiten), Pace kann nie hinein. Probe `frontend/m4o.mjs`: 44 Kombinationen aus Kategorie × isometrisch × einseitig, davon 0 mit Pace in einer von `SatzEingabe` gerenderten Kategorie; Pace in `conditioning` und `speed`.
Tracker-Vorschlag an den Lead: ath-m4o schließen als "dropped — unreachable". Ich schreibe nichts in Beads.

**Demo-Daten (lokal):** Vom Speichern-Lauf angelegt und zurückgenommen: 1 `training_logs`, 1 `estimated_1rm`, `training_days.logged_date` (vorher null, bei der Anlage gestützt auf die Tagesliste ohne "erledigt") wieder auf null. `training_starts`: 0 Zeilen, wie zu Beginn. Alles andere (Entwürfe) lag nur im lokalen Speicher meiner Wegwerf-Kontexte.

### Questions raised
- Gesundheitsdaten (Art. 9): Der Geräte-Entwurf trägt jetzt auch unfertige Satzwerte (Gewicht, Wiederholungen, Dauer, Strecke). Gleicher Speicher, gleiche Löschwege (Verwerfen, Abmelden, Speichern, `entwurfOhneSlots`), keine neue Kategorie. Für critical zur Kenntnis: Schreibt man als Betreuer für eine andere Person, liegen deren unfertige Werte im Geräte-Entwurf des Betreuers, wie schon das Formular.
- Vorschlag Lead/docs: eine Zeile in `ARCHITEKTUR.md` (Frage "was zählt als echte Eingabe im Entwurf?" → `offeneSaetze` / `mitOffenenEntwuerfen`) und in `docs/aenderungen.md`.
- Frage, ob `SatzEingabe.tsx` im Umfang war: Die Aufgabe nennt die Datei, die Änderung ist ein Effekt und war nötig (siehe oben).

### Blockers
none

### Blocked tool calls
- `sed -i` auf meine Scratch-Datei `frontend/lauf7.mjs` → Hook `worker_guard.py` ("file-writing command on an unresolvable path") → ich habe die Zeile mit dem Edit-Werkzeug geändert. Nichts weiter umgangen.
- (Kein weiteres Hook-Nein. Ein früherer `sed -i` scheiterte nur an der BSD-Syntax, ersetzt durch Edit.)

### Übrig (nicht gelöscht)
Scratch in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-hskc-offene-saetze/frontend/`: `erkunden*.mjs`, `hilfen.mjs`, `lauf1–12.mjs`, `m4o.mjs`, `db-*.mjs`, Screenshots (`*.png`, enthalten nur Demo-Daten, nicht ins Repo) und `zustand.json` (Sitzungsdatei eines Demo-Kontos, nicht ausgegeben, nicht ins Repo). Im Repo nichts Erzeugtes außer den 7 geänderten Dateien. Dev-Server (Task `bsi7ykci0`, Port 3134) beendet.

## Frontend report — ath-hskc (Pass 2)

### Did
Drei Befunde aus `critical-1.md` (Runde 1) geschlossen. Geändert: 3 Dateien, nichts Neues im Repo.

**1. (a) `SetFocus` zeigte den alten Wert eines korrigierten Satzes** — `src/components/training/TrainingDayView.tsx`
- Zuerst im Browser nachgestellt (siehe Evidence), dann behoben mit BEIDEN Wegen aus dem Review:
  - **Kein Rest in der Ablage:** Der Tipp auf RPE/RIR in `SetFocus` meldet jetzt `onEntwurf(idx, null)` vor `onCommit` (wie das Häkchen schon); die Korrektur eines erfassten Satzes meldet nach `onWrite` ebenfalls `onEntwurf(idx, null)`. Der Satz steht dann im Formular, die Ablage hält nichts mehr von ihm.
  - **Lesen nie über einen Satz, der etwas trägt:** `SetFocus` bekommt `anfangsEntwurf` nur, wenn `korrekturSchreibtSofort(sets[…])` falsch ist (dieselbe Frage, die `SetFocus` selbst für die Korrektur stellt, behandelt `undefined`). Das deckt, was das Leeren nicht erreicht: einen Rest aus dem Weg `askBeforeSave` (übernommener offener Satz bleibt absichtlich in der Ablage) und einen Satz, den inzwischen jemand anderes erfasst hat.
- **`SatzEingabe` bleibt unverändert:** Der Korrektur-Entwurf ist dort gewollt (B-45) und wird weiter aus der Ablage gelesen. Im Browser geprüft (Evidence).
- **R11** in `scripts/test-entwurf-verdrahtung.mjs`: die alte Prüfung „zwei Stellen `anfangsEntwurf={entwuerfe.current[`“ verlangte genau den Fehler und ist ersetzt:
  - `SatzEingabe` liest die Ablage (genau eine Stelle), `SetFocus` liest sie nur hinter der Bedingung (genau eine Stelle, ganzer Ausdruck festgelegt).
  - Tipp auf die Anstrengung und Korrektur in `SetFocus` leeren den Eintrag (an die Funktion `SetFocus` gebunden).
  - Gegenproben, die genau diesen Fehler rot machen: (1) die alte Zeile ohne Bedingung (der Stand vor dem Befund), (2) die Bedingung weg, (3) die Bedingung umgedreht, (4) `SatzEingabe` liest die Ablage nicht mehr, (5) RPE-Tipp ohne `onEntwurf(idx, null)`, (6) Korrektur ohne `onEntwurf(idx, null)`.

**2. (h) W5 in `scripts/test-nachtrag.mjs`**
- Ausdruck am Funktionsanfang festgelegt: `function entwurfSichern\(ausAblage: boolean\) \{\s*(\/\/[^\n]*\n\s*)*if \(gehtWeg\.current \|\| !hydrated\.current\) return;` (nur Kommentarzeilen davor).
- Zwei Gegenproben, beide rot an der W5-Meldung: „Sperre nach dem Schreiben“ (Zeile entfernt, hinter `if (!r.geschrieben) return;` eingesetzt = Mutante A des Reviews) und „Sperre in anderer Funktion“ (hinter `function clearDraft() {` = Mutante B). Beide bauen die Mutante aus dem echten Quelltext, nicht aus einem festen Text.

**3. (h) R11 b: die zwei Bedingungen des Sicherns** (`scripts/test-entwurf-verdrahtung.mjs`)
- Beide werden in `entwurfSichern` vor `schreiber.current.schreibe(` verlangt: `if (ausAblage && offeneText === offeneZuletzt.current) return;` und `if (!dirty && curIdx === 0 && offeneText === "{}" && offeneZuletzt.current === "{}") return;`.
- Gegenproben, je rot an der eigenen Meldung: Abgleich entfernt; Abgleich ohne `ausAblage &&`; Ausstieg wie vor dem Diff (`if (!dirty && curIdx === 0) return;`); Ausstieg ohne `offeneText`; Ausstieg ohne `offeneZuletzt`.

### Why
Befund 1 ist Klasse a: Ein Betreuer sah nach Satzwechsel und Zurück einen falschen Wert im Feld, der nächste Tipp schrieb ihn ins Formular, „Training speichern“ speicherte ihn. Der Grund war nicht das Lesen allein, sondern dass die Ablage einen Eintrag behielt, dessen Satz längst erfasst war. Darum beide Wege: Das Leeren hält die Ablage wahr, die Lesebedingung schützt `SetFocus`, auch wenn ein Rest aus einem anderen Weg stammt. Satz 4 (Wahrheit zweimal beantwortet) bleibt gewahrt: Die Bedingung ruft `korrekturSchreibtSofort` aus `lib`, keine neue Regel.

### Evidence
**Vorher (Befund 1 nachgestellt, Betreuer `/admin/live`, iPad quer, Übung Sprint = Distanz/Dauer/Pace/RPE; Skript `f2-repro.mjs`):**
Distanz 400 getippt (Ablage trägt `{distance:"400"}`), RPE 8 getippt (Satz 2 erscheint, die Ablage trägt weiter 400), zurück auf Satz 1 (Feld 400), korrigiert auf 450, Satz 2, wieder Satz 1 → Feld zeigt **400** (Formular 450); ein Tipp auf „Mehr“ ergab **410**, also den alten Wert zurückgeschrieben. Reproduziert, wie beschrieben.

**Nachher (derselbe Lauf):** wieder Satz 1 → **450**, Tipp auf „Mehr“ → **460**.

**Weitere Läufe nach dem Fix (Port 3134):**
- Neuladen, Verlassen und Zurück, Abmelden-Frage (`lauf1`): Werte 62 kg / 7 Wdh. kommen zurück, Frage zählt „1 Training nicht gespeichert“.
- Verwerfen (`lauf3`): Entwurf leer, Seite zeigt Vorschläge, neues Tippen schreibt nur den neuen Wert.
- Satz 1 mit RIR, Satz 2 offen (`lauf10`): nach Neuladen `{"b8a5":1}` im Formular und Satz 2 (64 kg / 5 Wdh.) in der Ablage.
- Betreuer-Erfassung (`lauf7`): `SatzEingabe` (88 kg / 3 Wdh.) und `SetFocus` (Dauer 5:30) kommen zurück; Verwerfen (`lauf11`) leert Ablage und Feld.
- **`SatzEingabe`, Korrektur-Entwurf (neu, `f2-satzeingabe.mjs`, Athlet, Handy):** Satz 1 mit 60 kg/6/RIR 2 erfasst, auf 65 kg korrigiert → „Geändert“; Satz 2, wieder Satz 1: **65 kg und „Geändert“ bleiben** (B-45 gewollt); RIR-Tipp speichert 65 (Formular `{"b8a5":1}`, `offeneSaetze` null). Nach Neuladen steht 65 (in diesem Lauf war die Korrektur schon mit RIR gespeichert; das alte Verhalten „Korrektur-Entwurf überlebt das Neuladen nicht“ ändere ich nicht).
- **Änderung des Betreuers kommt durch Neuladen an (neu, `f2-reload.mjs`):** A tippt Distanz 400 in Satz 1 (offen); B (zweites Gerät, gleicher Betreuer) setzt Satz 1 auf 450 + RPE 8 und speichert; A lädt neu → Satz 1 zeigt **450**, der Entwurf trägt den Satz nicht mehr als offen (`offeneSaetze` null), nach Satzwechsel und Zurück weiter 450. Das ist der Vollneuladen-Weg: `offeneSaetzeDieGelten` sortiert den Satz beim Öffnen aus. **Nicht abgedeckt:** der Weg „Rest in der Ablage, Seite wird ohne neues Bauen der Satzansicht aktualisiert“ (z. B. `router.refresh()` nach eigenem Speichern, dann Satzwechsel). Ihn schützt die Lesebedingung; sie ist über die Gegenprobe im Quelltext gesichert, im Browser ohne zweites Gerät mit Zwischen-Refresh nicht nachzustellen.
- Ehrlich zur Rolle der zwei Wege: In meinem Browserlauf deckt jeder der beiden Wege den Fehler allein. Ich habe das Weglassen je eines Weges nicht im Browser nachgefahren; je Weg steht eine Gegenprobe im Test.

**Checks, alle GRÜN:**
- `npx tsc --noEmit`: keine Ausgabe, Exitcode 0.
- `node scripts/check.mjs entwurf` (2 Skripte, 59,8 s); `nachtrag` (5,3 s); `beginn` (5,1 s); `slot` (4,4 s). Jeweils mit `tsc`.
- Einzeln: `test-entwurf-verdrahtung` 129/129 (vorher 119), `test-nachtrag` 153/153. Jede neue Gegenprobe meldet „rot wie gewollt“ an der benannten Meldung, gelesen, nicht nur der Exitcode.

**Demo-Daten zurückgesetzt:** Mein Speichern in `f2-reload.mjs` legte 1 `training_logs`-Zeile an und setzte `training_days.logged_date` auf 2026-12-30. Stand vorher: `logged_date` null, logs 0, sessions 0, starts 1, `estimated_1rm` 1969 Zeilen. Zurückgenommen mit `f2-db.mjs`, danach gelesen: identisch (null, 0, 0, 1, 1969). `training_sessions` und `estimated_1rm` blieben unverändert und wurden nicht angefasst. `lokal-aufsetzen.mjs` nicht gelaufen. Die Entwürfe lagen nur im lokalen Speicher meiner Wegwerf-Kontexte.

**Nicht gelaufen:** voller `check.mjs`, `next build`, Device-Durchgang (Auftrag).

### Questions raised
- **Beobachtung außerhalb dieses Auftrags, nicht geändert:** Ein von `askBeforeSave` übernommener offener Satz bleibt in der Ablage („Nicht leeren“). Bei `SatzEingabe` zeigt er danach „Geändert“, obwohl er dem gespeicherten Satz gleicht (in `critical-1.md` Punkt 4 als Beobachtung genannt). Der Eintrag lässt sich dort nicht von einem gewollten Korrektur-Entwurf unterscheiden, ohne die Ablage mit der Zeile zu vergleichen. Vorschlag für den Lead: Befund-Bead `class:h`, Files `src/components/training/TrainingDayView.tsx` (`askBeforeSave`, `handleSave`), Size S.
- Gesundheitsdaten: keine neue Frage. Der Entwurf trägt unverändert dieselben Felder; es wird nur weniger geschrieben (erfasste Sätze verschwinden aus der Ablage).

### Blockers
none

### Blocked tool calls
none

### Übrig (nicht gelöscht)
Scratch in `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-hskc-offene-saetze/frontend/`: neu `f2-erkunden.mjs`, `f2-erkunden2.mjs`, `f2-repro.mjs`, `f2-satzeingabe.mjs`, `f2-reload.mjs`, `f2-db.mjs` und Screenshots `f2-*.png` (nur Demo-Daten, nicht ins Repo). Im Repo nichts Erzeugtes außer den 3 geänderten Dateien (`git status --short`: `scripts/test-entwurf-verdrahtung.mjs`, `scripts/test-nachtrag.mjs`, `src/components/training/TrainingDayView.tsx`). Dev-Server (Task `bkt1rk87g`, Port 3134) beendet, Port frei (`lsof` ohne Treffer).

## Documentation report — ath-hskc

Did:
- `ARCHITEKTUR.md`: drei Zeilen in place erweitert. (1) Frage „Welche localStorage-Schlüssel sind Trainingsentwürfe …“: `offeneSaetzeLesen`/`offeneSaetzeDieGelten`/`OFFENE_SAETZE_FELD`, optionaler Parameter von `abweichungenDerUebungen`. (2) Frage „Welche Übung hat der Athlet begonnen“: Parameter `offeneSaetze` von `begonneneUebungen`. (3) Frage zu `slotStand`: `entwurfOhneSlots` streicht auch die `offeneSaetze`-Schlüssel.
- `docs/aenderungen.md`: eine Zeile am Ende der Tabelle (ca. 900 Zeichen, Wortlaut nicht gezählt). Marker „Gerät: folgt“ steht in der Zeile, der Lead füllt ihn.
- `docs/fehlerarchiv.md`: eine Zeile am Ende, Befund 1 aus critical 1 (400 → 450, Feld zeigte 400, „Mehr“ gab 410; danach 450 / 460, Zahlen aus frontend-2), dazu die zwei schwach gewordenen Wächter (W5, Bedingungen des Sicherns). Muster: „Halb umgestellt“.
- `docs/grosses-update.md`: neuer kurzer Abschnitt „ath-hskc“ vor „3. Nach dem Update“: keine Migration, keine Abfrage; was Athleten und Betreuer merken; alter Entwurf bleibt lesbar; eine Prüfzeile; Grenzen.

Why:
- Diff und Berichte backend-1, frontend-1, frontend-2, critical-1. Alle Namen gegen den Code geprüft (`git grep`: `offeneSaetze*` und `OFFENE_SAETZE_FELD` in `src/lib/training/entwuerfe.ts` (7 Treffer), `offeneSaetze` in `beginn.ts` und `slotStand.ts`).
- Checks: `node scripts/check.mjs migrations` GRUEN, `node scripts/check.mjs belege` GRUEN (je mit tsc).
- ath-iij6 laut `bd show` (nur gelesen): Reste bei offenen Sätzen, schon vorher so; so benannt. ath-m4o nur als „nicht erreichbar“ erwähnt (aus frontend-1).

Left for the lead:
- „Gerät: folgt“ in der Zeile von `docs/aenderungen.md` (Gerätedurchgang nicht gelaufen), mit dem Ergebnis ersetzen.
- Kein Wort zu CI, Freigabe oder Merge geschrieben. critical-2 nicht eingearbeitet (lag noch nicht vor); falls es etwas ändert, Fehlerarchiv-Zeile und aenderungen-Zeile prüfen.
- `docs/befunde.md`: nicht angefasst, keine B-Zeile durch diese Aufgabe erkennbar gesetzt (frontend-1 nennt B-45/B-48 nur als bestehendes Verhalten).

Task summary (draft for the user):
- Getippte Werte (Gewicht, Wiederholungen) eines Satzes ohne RIR gehen beim Verlassen, Neuladen und Abmelden nicht mehr verloren: Sie kommen im Entwurf zurück, mit dem Hinweis „Nicht gespeicherte Eingaben wiederhergestellt“; die Frage beim Abmelden zählt sie mit.
- Sie zählen genau wie beim Speichern (`mitOffenenEntwuerfen`); ein erfasster Satz gewinnt. Alte Entwürfe bleiben lesbar.
- Neu und gewollt: Eine Übung mit getipptem Satz gilt schon als begonnen, der Betreuer kann sie dann nicht entfernen, tauschen oder leeren.
- Critical 1 fand einen Fehler der ersten Fassung (korrigierter Satz zeigte in der Ausdauer-Ansicht den alten Wert); behoben und im Browser gesehen.
- ath-m4o (Pace) ist nicht erreichbar, nichts geändert. Offen: ath-iij6, kein GitHub-Lauf (ath-ruq), Gerätedurchgang folgt.
- Zum Klicken: Athlet, Handy, Testkonto: Gewicht und Wiederholungen tippen, kein RIR, Seite neu laden; Betreuer, iPad quer, `/admin/live/<Tag>`: dasselbe.

Questions raised: none (Gesundheitsdaten: der Entwurf trägt jetzt auch unfertige Satzwerte, gleiche Ablage und Löschwege laut backend, frontend und critical; keine neue Kategorie).

Blocked tool calls: none

## Critical review — ath-hskc
Reviewing: diff `git diff entwicklung...HEAD` at aa0f04df3088c11fc216ed9ffb39731f292ee97f, depth deep (laut Brief; der Plan hat keinen Abschnitt `### Critical`), round 1
Verdict: concerns

Findings:
  - src/components/training/TrainingDayView.tsx:3335 (dazu :687-691 und :496) — Problem: `SetFocus` liest jetzt bei JEDEM Bauen `anfangsEntwurf` aus der Ablage, nicht nur nach dem Wiederherstellen. Die Ablage behält aber den alten Entwurf eines schon erfassten Satzes: Der Tipp auf RPE/RIR in `SetFocus` (Z. 687-691) ruft nur `onCommit`, nie `onEntwurf(idx, null)`, und die Korrektur eines erfassten Satzes (Z. 496, `korrekturSchreibtSofort`) geht über `onWrite`, ebenfalls ohne die Ablage. Die Satzansicht zeigt dann den alten Wert (`shown` = `draft ?? row`), und der nächste Tipp schreibt ihn zurück (`gespeichertWert` liest den Entwurf). Vor dem Diff hatte `SetFocus` keinen `anfangsEntwurf` und zeigte immer die Zeile. · Trigger: Betreuer-Erfassung `/admin/live` (oder Athlet bei einer Ausdauer-/Sprint-Übung im Supersatz), Satz 1 einer Ausdauerübung: Strecke 400 tippen, RPE tippen (Satz steht, Ablage behält `{distance:"400",…}`). Zurück auf Satz 1, Strecke auf 450 korrigieren (geht sofort ins Formular, Ablage bleibt 400). Auf Satz 2 und wieder auf Satz 1: Das Feld zeigt 400, das Formular hat 450. Ein Tipp auf RPE (oder ± an einem anderen Feld) schreibt 400 zurück, „Training speichern“ speichert 400. Ebenso, wenn nach einem Neuladen durch das eigene Speichern der Betreuer den Satz korrigiert hat: Die alte Ablage überdeckt den neuen Wert. Zusätzlich setzt `touched` aus allen Schlüsseln des alten Entwurfs, das Spiegeln fällt aus. · Fix: `anfangsEntwurf` an `SetFocus` nur für einen Satz geben, der noch nichts trägt (`setHasInput(sets[i]) ? undefined : entwuerfe.current[k]`). Eine Korrektur schreibt bei `SetFocus` sofort, ein Korrektur-Entwurf muss dort nicht überleben. Alternativ beim RPE-Tipp und im Korrekturzweig `onEntwurf(idx, null)` melden. R11 in `scripts/test-entwurf-verdrahtung.mjs` verlangt heute genau den fehlerhaften Aufruf (zwei Stellen `anfangsEntwurf={entwuerfe.current[`, Gegenprobe „R11 SetFocus ohne Anfang aus der Ablage“) und muss mit angepasst werden. Eine Device-Stufe dazu: Betreuer, Ausdauerübung, Satz 1 mit RPE, korrigieren, Satz wechseln, zurück → Feld zeigt den korrigierten Wert. · Owner: frontend · Class: a — ein Betreuer an der Live-Erfassung (und ein Athlet mit Ausdauer/Sprint im Supersatz) sieht nach dem Merge einen falschen Wert im Feld und speichert ihn mit dem nächsten Tipp, also falsche Trainingsdaten. · In diff: yes
  - scripts/test-nachtrag.mjs:306 — Problem: W5 wurde an die neue Form angepasst und dabei geschwächt. Vorher stand die Sperre als eine Zeile im Effekt fest. Jetzt sucht `[^]*?` von `function entwurfSichern(` bis zu IRGENDEINEM späteren Vorkommen der Sperre in der Datei. Eine falsche Fassung, die die Sperre hinter `schreiber.current.schreibe(...)` oder in eine spätere Funktion verschiebt, bleibt grün. Nebenbei prüft W5 die Bedingung `(!dirty && curIdx === 0)` nicht mehr; keine andere Prüfung tut es (siehe nächster Befund). · Trigger: Mutante A (Sperre nach `if (!r.geschrieben) return;` verschoben) und Mutante B (Sperre in `clearDraft` verschoben), im Speicher gegen den W5-Ausdruck geprüft: beide `true` (grün). · Fix: den Ausdruck auf den Anfang der Funktion festlegen (`function entwurfSichern\(ausAblage: boolean\) \{\s*(\/\/[^\n]*\n\s*)*if \(gehtWeg\.current \|\| !hydrated\.current\) return;`) und eine Gegenprobe „Sperre nach dem Schreiben“ dazu. · Owner: frontend · Class: h — die Sperre steht heute richtig, nur ihr Wächter ist schwächer geworden. · In diff: yes
  - src/components/training/TrainingDayView.tsx:1683 und :1688 — Problem: Die zwei Bedingungen, die das neue Sichern tragen, prüft kein Testskript: die Ausnahme vom frühen Ausstieg (`offeneText === "{}" && offeneZuletzt.current === "{}"`) und der Abgleich des Ablagewegs (`ausAblage && offeneText === offeneZuletzt.current`). `grep -rln "offeneText\|offeneZuletzt" scripts/` trifft nur `test-entwurf-verdrahtung.mjs`, und dort nur die Leerung beim Öffnen und das Feld im Schreibaufruf. Mutante „alte Bedingung `if (!dirty && curIdx === 0) return;`“: Ein offener Satz an Übung 1, Satz 1, ohne vorheriges `dirty` käme nie in den Entwurf, also der Hauptfall des Plans. Alle textuellen Prüfungen blieben grün (gelesen, nicht gelaufen). · Trigger: siehe Mutante. · Fix: R11 b um beide Bedingungen erweitern, je mit Gegenprobe. Bis dahin deckt Device-Stufe 1 den Fall ab; sie muss an Übung 1, Satz 1, direkt nach dem Öffnen laufen. · Owner: frontend · Class: h — der Code stimmt heute; es fehlt nur ein Wächter, und die Device-Stufe sieht den Fall. · In diff: yes
  - src/components/training/TrainingDayView.tsx:2269-2283 — Problem: `nachDemSpeichern` vergleicht nur `form/notes/duration/sessionRpe` (`eingabenJetzt`), nicht die Ablage. Ein offener Satz, der während der Antwort des Servers getippt wird, gilt als nicht offen: `setGespeichert(true)`, `setDirty(false)`, damit keine Warnung beim Verlassen. Ein Datenverlust ist es nicht: Der Effekt schreibt den Entwurf nach `clearDraft` mit dem offenen Satz neu, „gesichert“ erscheint. Die Seite sagt aber „gespeichert“ neben einem Satz, der es nicht ist. · Trigger: Abschluss speichern, während der Antwort im nächsten Satz Gewicht tippen. · Fix: in `offen` auch `offeneSaetzeDieGelten(entwuerfe.current, eingabenJetzt.form)` nicht leer zählen (slotStand/`nachDemSpeichern` um diesen Stand erweitern). · Owner: frontend · Class: h — vorher war der Satz gar nicht gesichert, jetzt ist er es; falsch ist nur die Anzeige in einem schmalen Fenster. · In diff: no (outside the list, aber Punkt 4)
  - src/components/training/satz/SatzEingabe.tsx:227-235 mit :210 — Problem: Wird die Ansicht innerhalb von `BLATT_MS` (200 ms) nach dem abschließenden „Fertig“ abgebaut (Navigation weg), läuft `los()` im Aufräumen. Dabei meldet `meldeRef.current({})` vor `onCommit`, `entwurfSichern(true)` schreibt den Entwurf ohne den offenen Satz, und `commitSet` trifft eine abgebaute Seite. Der Satz, der eine Sekunde vorher vollständig (mit RIR) als offener Satz im Entwurf stand, ist weg. Vorher war er in diesem Fall ebenfalls verloren, also keine Verschlechterung. · Trigger: „Fertig“ im Nummernfeld des letzten Feldes, innerhalb von 200 ms „Training verlassen“. · Fix: im Aufräumen der Satzansicht nicht `{}` melden, oder `ablageSetzen` nach dem Abbau nicht schreiben lassen. · Owner: frontend · Class: h — Fenster von 200 ms, vorher genauso verloren. · In diff: no (der Meldeweg ist neu verdrahtet, die Stelle selbst nicht geändert)

Class closed: n/a

Evidence:
- Punkt 1 (`nachOeffnen`, Schreibe-Effekt, `ablageStand`): Der Effekt zum Wiederherstellen (Z. 1536-1654) und der Schreibe-Effekt (Z. 1717-1720) laufen in derselben Übergabe, in dieser Reihenfolge; `[draftKey]` steht in beiden Abhängigkeiten. Die Sperre wird also in genau dem Durchgang gesetzt und wieder gelöst, in dem der Schreibe-Effekt noch das alte Formular sieht. Im nächsten Durchgang schreibt `setForm(restForm)` mit dem wiederhergestellten Stand. Ohne offene Sätze wird die Sperre nicht gesetzt, und es gilt die alte Bedingung (`dirty` falsch, `curIdx` 0, beide Texte `{}`). Ich habe keine Reihenfolge gefunden, in der die Sperre einen Satz, eine Notiz, die Dauer oder die Anstrengung verliert. `ablageStand` steigt nur beim Öffnen (wenn offene Sätze kamen) und beim Verwerfen. Zu diesen Zeitpunkten ist kein Nummernfeld offen und kein Feld fokussiert; die Pause liegt in der Seite, nicht in der Satzansicht. `SatzEingabe` meldet beim Bauen nicht mehr (`zuletztGemeldet`, Z. 113-118); `los()` meldet `{}` direkt, der Effekt danach trifft `alt === undefined` und schreibt nichts.
- Punkt 2 (veraltete Closures): `ablageSetzen` → `entwurfSichern` liest Formular, Notizen, Dauer, Anstrengung, Position und `dirty` aus `sicherStand.current` (bei jedem Zeichnen gesetzt, Z. 1659-1660), `draftKey` ist je Ansicht fest (die Seiten setzen `key={ansichtSchluessel(dayId, logDate)}`; der Betreuer wechselt die Person über eine andere `dayId`, geprüft an `src/app/admin/live/[dayId]/page.tsx:125-129`), `meldeRef` wird bei jedem Zeichnen nachgeführt. Nach dem Abmelden und nach dem Kontowechsel (ath-0ntu) schreibt nichts: Jeder Weg geht über `entwurfSchreiben` (`speicher.ts:136-137`, `zustand.abgemeldet`), die Warteschlange prüft `u.abgemeldet()`. Beim Weggehen (`gehtWeg`) und vor `hydrated` steigt `entwurfSichern` aus (Z. 1671). Nach dem Verwerfen ist die Ablage leer, `offeneZuletzt` steht auf `{}`, und die Satzansichten werden neu gebaut. Nach dem Speichern sortiert `offeneSaetzeDieGelten` die übernommenen Sätze aus (die Zeile trägt etwas). Einzige Lücke: siehe Befund 5 (Abbau innerhalb von `BLATT_MS`).
- Punkt 3 (Satz kommt zurück): Ein anderer Tag, eine andere Person: Die Ablage wird beim Öffnen vor dem Lesen geleert (Z. 1540-1542), und ein Wechsel baut die Ansicht neu. Eine geänderte Satzzahl oder eine entfernte Übung: `anZeilen` und das Zusammenführen mit `baseForm` lassen den Satz fallen. Ein inzwischen gespeicherter Satz: `saetzeOhneGeloeschtes` (slotStand Z. 326-330) nimmt für eine leere Zeile ohne Basis den frischen Stand, danach gewinnt der erfasste Satz in `offeneSaetzeDieGelten`. „Einträge löschen“: `entwurfOhneSlots` streicht die Schlüssel der Übung (Test `regelnOffeneSaetze` samt Gegenprobe). Zwei Tabs: Es schreibt wer zuletzt schreibt, wie beim Formular schon vorher; nichts Neues gefunden. Der Fall, der zurückkommt, steht in Befund 1 (gleiche Ursache: Die Ablage behält Einträge erfasster Sätze, `SetFocus` liest sie jetzt).
- Punkt 4 (Korrektur eines erfassten Satzes): `SetFocus` siehe Befund 1. `SatzEingabe` im Vollbild: Der Korrektur-Entwurf („Geändert · RIR antippen speichert“) wird gemeldet. `offeneSaetzeDieGelten` lässt ihn aber fallen, er kommt also nicht in den Entwurf auf dem Gerät. Nach dem Neuladen steht der gespeicherte Wert im Feld, die Korrektur ist ohne Hinweis weg. Das war vorher genauso und folgt der Regel „ein erfasster Satz gewinnt“. Nichts behauptet „gesichert“: Der Ablageweg steigt bei unverändertem Text aus. Umgekehrt meldet nach dem Speichern „gespeichert“, obwohl noch ein offener Satz ungespeichert ist (Befund 4). Schon vorher so und nicht im Diff: Ein von `askBeforeSave` übernommener Satz bleibt in der Ablage (Kommentar „Nicht leeren“). Seine `SatzEingabe` zeigt danach den Entwurf und „Geändert“, obwohl er gleich dem gespeicherten Satz ist. Gemeldet als Beobachtung, nicht als Befund dieses Diffs.
- Punkt 5 (`training_starts`): `beginnMelden` läuft bei jeder Änderung der Ablage. `SetFocus` meldet bei jedem Tastendruck und jedem ±, `SatzEingabe` beim „Fertig“ im Nummernfeld. Eine Übung gilt damit als begonnen, sobald ein Feld bestätigt ist, auch wenn es der unveränderte Vorschlag war (ungeprüft: ob „Fertig“ ohne Änderung `e.wert` mit dem Vorschlag liefert). Der Betreuer kann sie dann bis Speichern, Verwerfen oder Mitternacht nicht entfernen, tauschen oder leeren. Vorher galt das erst ab dem Tipp auf RIR. Zurückgenommen wird bei Speichern (`zuruecknehmen` mit der Neumeldung samt Ablage, Z. 2243-2253), Verwerfen (Z. 1894) und durch den Server um Mitternacht. Leert der Athlet den offenen Satz wieder, wird nicht zurückgenommen; das war vorher genauso gebaut. Anfragen beim Tippen: Die Warteschlange meldet je Übung und Tag höchstens einmal je `MERKEN_MS` = 300 000 ms, Ungemeldetes sammelt sie `SAMMEL_FRIST_MS` = 500 ms (`beginnWarteschlange.ts:122,133,394-419`). Je Tastendruck entsteht also Rechenaufwand, aber keine Anfrage. Die Betreuer-Erfassung meldet nichts (`beginnMeldet = !coachMode && startAb == null`).
- Punkt 6 (zweite Antwort): Gezählt wird über eine einzige Rechnung, `abweichungenDerUebungen` → `formMitOffenen` → `mitOffenenEntwuerfen`, und diese Rechnung liefert alle Antworten: die Frage beim Abmelden, den Stempel, den Hinweis „gesichert“ (`traegtEchteEingabe`), das Angebot (`fruehererEntwurf`) und den Beginn (`begonneneUebungen`). `offeneSaetzeDieGelten` legt nur fest, was abgelegt wird und zurückkommt, mit derselben Funktion je Eintrag. Ein Unterschied in der Rechnung: Ohne Vergleich mit der Basis zählt ein offener Satz, der eine geleerte, gespeicherte Zeile genau mit ihren gespeicherten Werten füllt, als „gilt“, aber nicht als „echt“. Einen Weg in der Oberfläche dorthin habe ich nicht gefunden: Die Basis wird beim Neuladen frisch gesetzt, und `SetFocus` kann RPE nicht leeren. Den Schlüssel lesen zwei Stellen: `offeneSaetzeLesen` (Ausdruck, streng) und `entwuerfeOhneSlots` (letzter Doppelpunkt) in `entwurfOhneSlots`. Für gültige Schlüssel liefern sie dasselbe. Für fremde Schlüssel wie `a:01` streicht die zweite mehr, was dort unschädlich ist. Kein eigener Befund.
- Punkt 7 (geänderte Tests): `test-beginn-warteschlange` V2 legt `beginnMelden` und die Abhängigkeiten `[form, notes, beginnMeldet]` fest. Dass `beginnStand.current = { form, notes };` bei jedem Zeichnen gesetzt wird, prüft V4 (Z. 782). V12 zählt 3 von 3 Aufrufen mit `offeneSaetze`; S17-S20 sind Gegenproben je Regel. Ich habe keine Zähne verloren gefunden. `test-nachtrag` W3b hängt nur den neuen Parameter an, die Gegenprobe ist unverändert scharf. W5 ist geschwächt (Befund 2), im Speicher mit zwei Mutanten belegt: `node -e` auf den Quelltext, Ausgabe „original: true guard count: 1 / Mutant A (Sperre nach schreibe): true / Mutant B (Sperre nach clearDraft verschoben): true“. Ohne Wächter sind die tragenden Bedingungen des Sicherns (Befund 3). Die Gegenproben `mutanten.mjs` aus dem Backend-Bericht (9/9 rot an der benannten Prüfung) habe ich nicht wiederholt.
- Läufe (einzeln, nacheinander): `node scripts/check.mjs nachtrag` → „GRUEN – tsc und 2 Testskripte (18.8 s)“; `beginn` → „GRUEN – tsc und 2 Testskripte (6.5 s)“; `entwurf` → „GRUEN – tsc und 2 Testskripte (56.7 s)“; `entwuerfe` → „GRUEN – tsc und 1 Testskripte (2.7 s)“; `slot` → „GRUEN – tsc und 2 Testskripte (4.1 s)“.
- Keine Mutation auf der Platte, keine Kopie angelegt. Projekt unberührt: `git status --untracked-files=all --short` → leer; `git diff --exit-code --stat` → leer, Exitcode 0.
- Gesundheitsdaten: Der Entwurf auf dem Gerät trägt jetzt auch unfertige Satzwerte. Speicher und Löschwege sind dieselben wie beim Formular (Abmelden, 7 Tage, Verwerfen, Speichern, `entwurfOhneSlots`). Auf dem Gerät des Betreuers liegen sie wie schon das Formular der betreuten Person. Keine neue Kategorie, kein Log, kein Export. Ich trage den Hinweis aus den Berichten mit und habe keinen Befund dazu.

Not checked: Die App lief nicht, kein Gerät (Befund 1 ist aus dem Code abgeleitet und gehört als Stufe in den Device-Durchgang). Nicht geprüft: `next build`, der volle `check.mjs`. Nicht wiederholt: die Laufzeit-Mutanten des Frontend-Berichts. Nicht in der Tiefe: das Tauschen einer Übung, falls dabei die `training_exercise_id` bleibt (wie beim Formularentwurf schon vorher); Nebenläufigkeit in React (ein verworfenes Zeichnen setzt `sicherStand`). Nicht nachgemessen, nur gelesen: Zahl und Last der `setItem`-Aufrufe je Tastendruck in `SetFocus`. ath-m4o (Pace) habe ich nicht nachgeprüft; es stand nicht auf der Liste.

Blocked tool calls: none

Vorschläge für den Lead (ich schreibe nichts in Beads):
- Befund 1 ist Klasse a und liegt im Diff: vor CI in dieser Aufgabe beheben, R11 anpassen, Device-Stufe ergänzen.
- Befunde 2, 3 liegen im Diff und sind klein (S): in Runde 1 mit beheben. Befunde 4 und 5: als Befund-Beads `class:h` (Files: `src/components/training/TrainingDayView.tsx`, `src/components/training/slotStand.ts` bzw. `src/components/training/satz/SatzEingabe.tsx`; Size: S).
- Beobachtung außerhalb des Diffs, schon vorher so: Von `askBeforeSave` übernommene Sätze bleiben in der Ablage, und `SatzEingabe` zeigt sie danach als „Geändert“. Kandidat für einen `class:h`-Befund.

## Critical review — ath-hskc
Reviewing: diff `git diff aa0f04d HEAD` at 0ce0d5f (Fixes zu Runde 1), depth deep (wie Runde 1, laut Brief), round 2
Verdict: pass

Findings:
  - src/components/training/TrainingDayView.tsx:698 (mit :1716-1722) — Problem: Der Tipp auf RPE/RIR meldet jetzt `onEntwurf(idx, null)` vor `onCommit`. `ablageSetzen` schreibt sofort, mit dem Formular des letzten Zeichnens (`sicherStand`), in dem der Satz noch fehlt. Für einen Augenblick steht also ein Entwurf ohne den Satz im Speicher. Datenverlust ist das nicht (siehe Evidence: der Effekt schreibt im selben Task nach). War dieser offene Satz die einzige echte Eingabe des Tages, ist der Zwischenentwurf nicht `echt`: Der Ablageweg setzt `savedAt` auf `null`, und der Effekt setzt es gleich wieder. Das Setzen im Effekt läuft mit normaler Priorität, so dass „✓ gesichert“ für ein Bild verschwinden kann. Abgeleitet aus dem Code und dem Verhalten von React 18.3, nicht gemessen; nur am Gerät zu sehen, wenn überhaupt. Beim Häkchen (Z. 628-631) war es schon vorher so. · Trigger: erster Satz des Tages in `SetFocus` (Ausdauer/Sprint, oder Betreuer-Erfassung), Strecke tippen („gesichert“ erscheint), RPE tippen. · Fix: entweder das Leeren beim RPE-Tipp weglassen (die Lesebedingung Z. 3350-3354 deckt Befund 1 allein, und `offeneSaetzeDieGelten` sortiert den Rest aus), oder nichts tun. · Owner: frontend · Class: h — höchstens ein Bild ohne Hinweis, kein Wert falsch oder verloren. · In diff: yes

Class closed: Befund 1 (Klasse a): geschlossen im Code; die Laufzeit-Achse (was das Feld nach Korrektur, Satzwechsel und Zurück zeigt) belegen nur die Läufe des Frontend-Berichts, nicht eingecheckt. Sie gehört als Stufe in den Device-Durchgang (wie in Runde 1 vorgeschlagen). Befund 2 (W5): yes. Befund 3 (R11 b2): yes.

Evidence:
- **Befund 1 (a), geschlossen.** Zwei Wege, beide gelesen:
  - Lesen: `TrainingDayView.tsx:3350-3354` gibt `SetFocus` den Anfang nur, wenn `korrekturSchreibtSofort(sets[clampIdx(stop.round, sets.length)])` falsch ist. `SetFocus` rechnet intern `idx = clampIdx(focus, rows.length)` mit `focus={stop.round}`, `rows={sets}` (Z. 440, 3355, 3368): derselbe Satz. `korrekturSchreibtSofort` = `gespeichert != null && setHasInput(gespeichert)` (`src/lib/training/day.ts:77-79`), dieselbe Frage, die `SetFocus` im Korrekturzweig stellt (Z. 496). Keine zweite Regel.
  - Leeren: Korrekturzweig Z. 496-503 (`onWrite` dann `onEntwurf(idx, null)`), RPE-Tipp Z. 694-699 (`onEntwurf(idx, null)` dann `onCommit`).
  - Mein Trigger aus Runde 1 (400 → RPE → zurück, 450 → Satz 2 → zurück): Der Eintrag ist nach dem RPE-Tipp gelöscht, und selbst mit Rest liest `SetFocus` ihn nicht, weil die Zeile etwas trägt. Das Feld zeigt `row` = 450.
- **Kann das Leeren einen offenen Satz verlieren?** Nein, gefunden habe ich keinen Weg.
  - Korrekturzweig: Die Zeile trägt etwas, also hat `offeneSaetzeDieGelten` den Eintrag ohnehin ausgesondert (`mitOffenenEntwuerfen`, `day.ts:110`: `if (!row || setHasInput(row)) continue;`). Das Löschen ändert `offeneText` nicht, `entwurfSichern(true)` steigt bei Z. 1692 aus und schreibt nichts.
  - RPE-Tipp: `vals` nimmt alle Felder aus `gespeichertWert` (Entwurf vor Zeile), `onCommit` = `satzSteht` → `commitSet` (Z. 2554-2558, 2053-2063). `commitSet` weist nur einen Index außerhalb der Zeilen ab (`if (!arr[idx]) return prev;`), und `idx` ist geklemmt. Der Zwischenentwurf ohne den Satz (siehe Befund oben) lebt nur bis zum Effekt `entwurfSichern(false)` nach `setForm`. React 18.3.1 (`package.json:20`) arbeitet ein Rendern aus einem Klick synchron ab und leert die passiven Effekte eines synchronen Renderns am Ende des Commits, also im selben Task wie der Klick. Kein Neuladen und kein Schließen des Tabs passt dazwischen. Gelesen, nicht gemessen.
  - Gelöscht wird nur der Schlüssel `uebung:idx` des gerade gezeigten Satzes, keine anderen Einträge.
- **Startmeldung:** `ablageSetzen` ruft `beginnMelden()` mit dem alten Formular und ohne den Eintrag. Die Menge ist eine Teilmenge der vorigen. `begonnen()` meldet nur hinzu und nimmt nie zurück (`beginnWarteschlange.ts:394-421`); zurückgenommen wird nur bei Speichern und Verwerfen. Danach meldet der Effekt Z. 1768-1771 mit dem Satz im Formular; die Übung ist schon gemeldet (`MERKEN_MS`). Unverändert.
- **Frage beim Abmelden:** Sie zählt die Entwürfe im Speicher (`ungespeicherteEntwuerfe` → `traegtEchteEingabe`, `entwuerfe.ts:374-386`). Der Zwischenstand besteht nur innerhalb des Tasks (oben). Bei der Korrektur wird gar nicht geschrieben. Unverändert.
- **Wiederherstellen nach dem Neuladen hält:** Beim Öffnen kommen nur Einträge in die Ablage, deren Zeile nichts trägt (`offeneSaetzeDieGelten(d[OFFENE_SAETZE_FELD], restForm ?? baseForm)`, Z. 1632-1637). Genau für diese Zeilen ist die Lesebedingung falsch, also liest `SetFocus` sie. `setForm(restForm)` und `setAblageStand` laufen im selben Effekt, und das neue Bauen sieht `sets` = `restForm`. Liegt der offene Satz nicht auf dem Satz, den die Ansicht zeigt, baut der Tipp auf die Satzpille `SetFocus` neu (`key` mit `stop.round`) und liest dann. Die Läufe `lauf7` und `f2-reload` im Frontend-Bericht sagen dasselbe; das ist ihre Prosa, nicht mein Beleg.
- **Gegenproben, rot aus dem richtigen Grund:** `gegenprobe()` verlangt, dass die genannte Meldung unter den Treffern ist, nicht nur irgendein Rot (`test-entwurf-verdrahtung.mjs:465-480`, `test-nachtrag.mjs:360-375`). Sie scheitert auch, wenn die Stelle nicht mehr im Quelltext steht. Die zwei W5-Blöcke bauen ihre Mutanten aus dem echten Quelltext und prüfen dieselbe Meldung. Damit heißt Grün: Jede Gegenprobe ist an ihrer eigenen Meldung rot geworden. Einzeln gelesen:
  - „SetFocus liest die Ablage auch für erfasste Sätze“ ist genau der Stand vor dem Fix (die alte Zeile).
  - „Bedingung umgedreht“: Der Ausdruck verlangt `korrekturSchreibtSofort(` direkt nach `{`, ein `!` macht ihn rot.
  - RPE-Tipp und Korrektur: Die Ausdrücke sind an `function SetFocus` gebunden (Ende bei der ersten `\n}\n` auf Spalte 0, Z. 721), nicht an die Datei.
  - b2-Gegenproben: Die drei Mutanten des Ausstiegs entsprechen dem Stand vor ath-hskc und den zwei Halbformen. Beide Ausdrücke suchen nur im Stück von `function entwurfSichern(` bis zum ersten `schreiber.current.schreibe(`, verlangen sie also vor dem Schreiben.
  - Etwas streng, aber unschädlich: Der RPE-Ausdruck verlangt das Leeren vor `onCommit`; die umgekehrte Reihenfolge wäre ebenso richtig.
- **Läufe** (einzeln, nacheinander):
  - `node scripts/check.mjs nachtrag` → „GRUEN – tsc und 2 Testskripte (47.9 s)“.
  - `node scripts/check.mjs entwurf` → „GRUEN – tsc und 2 Testskripte (95.7 s)“.
  - `check.mjs` zeigt die Zeilen der einzelnen Gegenproben nicht. Ich stütze mich auf den Exitcode zusammen mit der gelesenen Logik von `gegenprobe()`.
- **ath-ry8: im Code behoben** (Teile 1 und 2; Teil 3 nach Entscheidung in ath-a13 nur in seiner Wirkung):
  1. „gesichert“ nach dem Speichern: `clearDraft()` setzt `schreiber.current.vergessen()`, `savedAtRef.current = null`, `setSavedAt(null)` (`TrainingDayView.tsx:1871-1880`). Es wird nach sauberem Speichern gerufen (Z. 2290-2292). Beide Anzeigen hängen an `savedAt` (Kopf; ☰ „Auf dem Gerät gesichert“, Z. 3561).
  2. Wiederhergestellter Entwurf nur mit Notiz, Dauer oder Anstrengung: `restauriertIstEcht` (`src/components/entwuerfe/schreiber.ts:109-126`, mit `notes`, `duration`, `sessionRpe`, Basis) steuert `setRestored`/`setDirty` (Z. 1639-1650). `hasInput` überspringt nur noch den Start (Z. 1651).
  3. Ein Entwurf nur mit Position nach dem Speichern an Übung > 0 wird weiter geschrieben (Z. 1697, gewollt, damit man an derselben Stelle weitermacht). Er zeigt aber kein „gesichert“ (Z. 1716-1718: nur bei `r.echt`) und zählt nicht als echte Eingabe. So steht es als Entscheidung im Bericht ath-a13 (`athlenergy-records/hg/reporting/ath-a13.md:167-170`).
  - Gemergt mit `1a7a97f` (`[ath-a13] done`); `git merge-base --is-ancestor 1a7a97f HEAD` → Exitcode 0. Der Bead steht trotzdem noch auf DEFERRED.
- Keine Mutation auf der Platte, keine Kopie angelegt. Projekt unberührt: `git status --untracked-files=all --short` → leer; `git diff --exit-code --stat` → leer, Exitcode 0.
- Gesundheitsdaten: Durch die Fixes liegt weniger in der Ablage (erfasste Sätze fallen heraus). Keine neue Kategorie, kein Log.

Not checked: Die App lief nicht, kein Gerät. Das Verschwinden von „gesichert“ für ein Bild ist nicht gemessen. Die Browserläufe des Frontend-Berichts (`f2-*.mjs`) habe ich nicht wiederholt. Nicht gelaufen: `next build`, der volle `check.mjs`, die Skripte `beginn` und `slot`. Die Befunde 4 und 5 aus Runde 1 (ath-iij6) wie gewünscht nicht wiederholt. Der Weg „Rest in der Ablage, Seite per `router.refresh()` ohne neues Bauen aktualisiert“ ist nur gelesen; ihn schützt die Lesebedingung.

Blocked tool calls: none

Vorschläge für den Lead (ich schreibe nichts in Beads):
- Die Device-Stufe zu Befund 1 behalten: Betreuer, Ausdauerübung, Satz 1 mit RPE, korrigieren, Satz wechseln, zurück → Feld zeigt den korrigierten Wert, ein ± rechnet von dort.
- Den neuen Befund (h, S) in den Hygiene-Ledger, Files `src/components/training/TrainingDayView.tsx`, oder als kleine Änderung in dieser Aufgabe mitnehmen (RPE-Leeren weglassen), wenn die Device-Stufe ein Flackern zeigt.
- ath-ry8 schließen als `fixed → ath-a13` (Teile 1 und 2 im Code, Teil 3 laut ath-a13 entschieden: Schreiben bleibt, ohne Hinweis).

## Device check — ath-hskc
Checking: aaaa6c2, round 1, lanes web on Chromium (headless, isolated profile ath-hskc-device, deleted after the pass)
Verdict: mismatch

Steps:
  - web 1. Training ad370a12 öffnen, starten, Satz 1 Gewicht 130 und Wdh. 6 eintragen (kein RIR), 2 s warten, neu laden → erwartet: 6 und 130 in Satz 1 und ein Hinweis „Nicht gespeicherte Eingaben wiederhergestellt“ auf der Seite · saw: 6 / 130 in Satz 1 nach dem Reload; der Hinweis steht nicht in der Trainingsansicht, sondern im Überblick („Ablauf“), der nach dem Reload geschlossen ist · mismatch (Hinweis nur im Überblick, nicht sichtbar) · scratch device-web-1a-vor-reload.ax.txt; Screenshot nach Reload (nur im Orca-Temp-Ordner, nicht in scratch)
  - web 2. Training verlassen, zur Startseite, Training wieder öffnen → erwartet: Werte noch da · saw: 130 kg und 6 Wdh. in Satz 1 · match · (Baum im Lauf, nicht gesondert gespeichert)
  - web 3. Profil, Abmelden antippen → erwartet: Frage, dass ein Training nicht gespeichert ist; abbrechen, angemeldet bleiben · saw: Dialog „Nicht gespeicherte Eingaben“ mit „Auf diesem Gerät ist 1 Training nicht gespeichert. Beim Abmelden wird es gelöscht.“; Abbrechen, Profil bleibt sichtbar · match
  - web 4. Hinweis-Steuerung „Verwerfen“, neu laden → erwartet: getippte Werte weg, nur Vorschläge · saw: Verwerfen im Überblick; nach Reload 5 Wdh. und 122,5 kg (Vorschlag) in Satz 1 · match. Hinweis: „Verwerfen“ liegt im Überblick, nicht in der Trainingsansicht; bei Schritt 1 deshalb nur dort auffindbar.
  - web 5. Satz 1 Gewicht 125, Wdh. 4, RIR 1 antippen; Satz 2 Gewicht 120 ohne RIR; zurück zu Satz 1; neu laden → erwartet: Satz 1 und Satz 2 mit eigenen Werten · saw: Satzliste nach Reload „1: 4 × 125 kg · RIR 1“, Satz 2 „jetzt“, Gewicht 120 kg und 4 Wdh. in Satz 2 · match. Hinweis: Tippen auf RIR 1 hat Satz 1 gespeichert und die Pause gestartet (das Pausen-Dialog lief von selbst ab).
  - web 6. Training abschließen, Frage zu offenem Satz bestätigen, neu laden → erwartet: gespeicherte Werte, kein Hinweis · saw: Erster Klick „Training speichern“ führte zu einem Zwischenstand „2 von 32 Einträgen eingetragen · 30 offen“ mit Frage „Ein Satz ist ohne Anstrengung erfasst: Kreuzheben“; gewählt „Trotzdem speichern“ → „Training gespeichert · 2 Einträge · 500 kg bewegt“. Nach dem Öffnen: Satz 3 von 4 mit 2 erledigt, Satz 2 gewertet, kein Hinweis im Überblick · match mit Abweichung: Der Zähler sprang beim ersten Klick von 1 auf 2 erledigte Einträge, ohne dass ich Satz 2 zu diesem Zeitpunkt bestätigt hatte; Satz-1-Werte nach dem Speichern nicht einzeln geprüft (Liste nur bis Satz 2 gesehen). · **SCHREIBT IN DIE DEMO-DATEN: Training 29.12. (ad370a12) ist jetzt gespeichert, lead setzt zurück.**
  - ipad 7. /admin/live/ad370a12, Sprint 30 m: Satz 1 Dauer 4:10 eintragen, RPE 8 antippen, zu Satz 2, zurück zu Satz 1, Dauer auf 4:20 ändern, zu Satz 2 und zurück → erwartet: Satz 1 zeigt den GEÄNDERTEN Wert · saw: Satz 1 „30×4:20 · 8“, Dauer 4:20 nach dem Zurückspringen · match. Verworfen wurde nicht: die Seite zeigt keine Verwerfen-Steuerung und speichert jede Änderung sofort („✓ gesichert gerade eben“, Zähler 2 → 3 nach RPE). · **SCHREIBT IN DIE DEMO-DATEN: Sprint-Werte 4:20 / RPE 8 sind auf dem Server gesichert.** Zudem zeigte Satz 2 dieselbe Dauer 4:20 wie Satz 1 (nicht eigener Wert) — bitte prüfen lassen.

Pending lanes: android, ios — none on this machine (profile: none yet).
Ungefähr: iPad-Querformat 1180×820 war nicht einstellbar; `set device` kennt nur „iPad“ (Hochformat-Voreinstellung).

Notes:
- Die Anmeldung für die Coach-Rolle erfolgte nach Abmelden des Athleten (Profil, Abmelden, kein Dialog mehr, da alles gespeichert war).
- Dev-Server 3124 gestoppt (Task b1tw8ua7z). Tabs geschlossen. Profil ath-hskc-device gelöscht.
- Screenshots: nur ein Screenshot (nach Schritt 1, Reload) liegt im Orca-Temp-Ordner, nicht in scratch; alle anderen Schritte sind als Baumdatei in scratch (device-web-1a-vor-reload.ax.txt, device-web-5-vor-reload.ax.txt, device-web-7-coach-nachher-rpe.ax.txt, device-web-7-coach-satz2.ax.txt).
- Nichts in scratch gelöscht.
Blocked tool calls: keine. Die Verwerfen-Steuerung für den Coach fehlt auf der Seite (kein Versuch, sie anders auszulösen).

## Nachtrag 30.12.2026: Gate B

HG hat den Merge am 30.12.2026 freigegeben („Ja“), samt der genannten Zusätze. Gemergt nach `entwicklung` als b7dd3ec; Endstand a7ac00d hat denselben Baum wie die gemeinsame Probe (evidence/sprint-2912/probe-zusammen.md).
