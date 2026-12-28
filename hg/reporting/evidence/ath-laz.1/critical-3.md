## Critical review — ath-laz.1
Reviewing: diff at 5250ded6fca474cda95f3b6a37b48a1d5a61ca42 (`git diff c5c9fec...HEAD`, 3 Dateien), depth standard, round 3 (nur die Fixes zu Befund 1 und 2 aus Runde 2)
Verdict: pass

Findings: none (keine neuen Befunde der Klasse a)

Befund 1 (Runde 2, a), „Ungespeicherte Eingaben“ neben der Meldung: **geschlossen.**
- `TrainingDayView.tsx:3546-3553`: `{result && <Feedback …/>}` und direkt darunter `{dirty && (<p …>Ungespeicherte Eingaben</p>)}`. Die Zeile hängt nur noch an `dirty`.
- Wenn etwas offen ist: `handleSave` setzt `setResult(r)` (1837) und im Zweig `r.ok` `setDirty(offen)` (1874). Bei `offen = true` stehen „Training gespeichert.“ und „Ungespeicherte Eingaben“ untereinander.
- Wenn nichts offen ist: `setDirty(false)`, die Zeile ist weg. Gesucht habe ich auch nach etwas, das `dirty` nach einem sauberen Speichern wieder auf true setzt. `setDirty(true)` kommt nur aus Eingaben vor (`commitSet`, `update`, `addSet`, `removeSet`, `onDauer`/`onRpe`, die beiden `onChange` 3518/3533), aus `askBeforeSave` vor dem Senden und aus dem Wiederherstellen eines Entwurfs. Weder das Neuladen nach dem Speichern noch die Vorbelegung der Dauer (1445-1457) setzen es.
- Nebenfolge: Nach einem fehlgeschlagenen Speichern stehen jetzt die Fehlermeldung und „Ungespeicherte Eingaben“ zusammen da. Das stimmt, denn die Eingaben sind wirklich nicht gespeichert.
- „Ungespeicherte Eingaben“ kommt in der Datei genau einmal vor (grep). Die Textprüfung (`indexOf` → `lastIndexOf("{dirty")`) liest also die richtige Stelle. Ihre Gegenproben „Zeile nur ohne Meldung“ und „Zeile nie“ ersetzen genau diese Bedingung. Laut Frontend-Bericht laufen sie rot; das habe ich nicht selbst laufen lassen.

Befund 2 (Runde 2, a), Entwurf nach einem Speichern mit Offenem: **geschlossen.**
- Reihenfolge: Im Block `if (r.ok)` setzt der Code zuerst `basis.current = basisNachSpeichern(…)` (1848), dann über `setzeSitzung(nach.felder)` `sitzungBasis.current = f.basis` (1871 → 1334). Beides sind Refs und wirkt sofort. Erst danach kommt `setEntwurfNeu((n) => n + 1)` (1881). Der Entwurfs-Effekt (1422-1441, `entwurfNeu` steht in den Abhängigkeiten) läuft nach dem nächsten Zeichnen. Er liest also `basis.current` und `sitzungBasis.current` vom Stand nach dem Speichern, und `duration`/`sessionRpe` aus genau diesem Zeichnen (= `nach.felder`). Die Wache `!dirty && curIdx === 0` greift nicht, weil `dirty` = `offen` = true ist.
- Dauer/Anstrengung, nachgerechnet am Fall aus Runde 2 mit dem Code von `sitzungNachSpeichern` (slotStand.ts:685-705) und `sitzungAusEntwurf` (595-626):
  - Ausgangslage: gespeichert {leer, leer}, geschickt „60“/„“, während des Speicherns „7“ getippt, Endstand {60, null}.
  - Ergebnis: `dauerOffen` = false („60“ = „60“), `rpeOffen` = true. Felder {„60“, „7“, Basis {60, null}}. Der Entwurf wird mit `sitzungBasis` {60, null} geschrieben.
  - Danach gespeichert {45, null} (die Athletin) und wieder geöffnet: Dauer 60 = Basis 60, gilt also als unberührt, und der frische Stand 45 kommt. Anstrengung „7“ ≠ null bleibt, ihr Ausgangswert ist null. Die 45 bleibt erhalten.
  - Die Kettenprüfung in `test-slot-stand.mjs` (Abschnitt 11) rechnet genau das, mit Gegenbild (alte Basis → 60).
- Sätze: Der Entwurf trägt `basis.current` aus `basisNachSpeichern`. Beim Wiederherstellen gilt für einen Satz, der seiner Basis gleicht, immer der frische Stand: `saetzeOhneGeloeschtes`, slotStand.ts:318-325, also korrigiert → neuer Wert, gelöscht → leer. Ein eben gespeicherter und inzwischen von jemand anderem korrigierter Satz kommt also nicht mehr in der alten Fassung zurück. Eine Kettenprüfung über `saetzeOhneGeloeschtes` mit dem neuen Entwurf gibt es dafür nicht. Gedeckt ist das nur durch die Textprüfung (der Zähler schreibt denselben Effekt neu, der `basis: basis.current` schreibt) und durch die vorhandenen Prüfungen von `saetzeOhneGeloeschtes`.
- Kein endloses Neuschreiben:
  - `setEntwurfNeu` steht genau einmal im Code, nur in `handleSave`; die Textprüfung zählt das.
  - Der Effekt setzt nur `savedAt`, und das steht nicht in seinen Abhängigkeiten.
  - Auch das `router.refresh` danach erhöht nichts. Der Neulade-Effekt (1574-1620) setzt `basis.current` neu, gibt das Formular ohne Änderung aber als dasselbe Objekt zurück. Der Nachzieh-Effekt (1628-1634) setzt dieselben Texte. Gleiche Basis, kein neues Schreiben nötig.
- Ohne Offenes: der `else`-Zweig ruft `clearDraft()` (1882-1884), wie in Runde 2. Siehe aber die Beobachtung unten, sie ist älter als ath-laz.1.
- `nachDemSpeichern` (slotStand.ts:758-773) verhält sich wie die Verdrahtung aus Runde 2. `jetzt ?? geschickt` entspricht dem früheren `jetzt?.duration ?? felderGeschickt.duration`, denn die Felder in `eingabenJetzt` sind immer Strings. `eingabenGeaendert` ergibt mit `jetzt = geschickt` false, das entspricht dem früheren `jetzt !== null && …`.

Regressionen (Abschlussbildschirm, automatisches zweites Speichern, Hinweis der ersten Antwort): **keine gefunden.**
- Abschlussbildschirm: `Fertig` erscheint nur bei `gespeichert` (Abschluss.tsx:116-117). `gespeichert` wird nur im Zweig `r.ok` true (`setGespeichert(!offen)`), und im selben Zweig wird `hinweisText` neu berechnet (1886-1888). Ein alter Hinweis kann deshalb nicht in einem `Fertig` stehen, das zu keinem frischen Speichern gehört.
  - Einziges Speichern mit Hinweis: `hinweisNachSpeichern(null, msg, false)` → `anzeige` msg, wie vorher `result && hatHinweis(result) ? result.message : null`.
  - Einziges Speichern ohne Hinweis: null, auch wie vorher. `hatHinweis` (Feedback.tsx:33-35) verlangt `ok`, das gilt hier.
  - Selbstlauf ohne Hinweis und „Weiter“ mit Hinweis (Abschluss.tsx:306-310, 362-370) sind unverändert.
- Automatisches zweites Speichern: Die Bedingung des Selbstauslösers (Abschluss.tsx:104-108) hängt an `gespeichert`, `speichert`, `fehler` und `ausloeser`. Nach einem offenen Speichern bleibt `gespeichert` false, und nichts in diesem Diff ändert diese Eingänge. Bei `offen` sind `fehler` (`result && !result.ok`) und `mitWarnung` unverändert null bzw. false.
- Hinweis der ersten Antwort: Ist die erste Antwort offen mit Hinweis, bekommt `hinweisMit` den Hinweis. Die zweite Antwort ohne Hinweis und ohne Offenes ergibt `anzeige` = erster Hinweis und `mit` = null, „Fertig“ zeigt ihn mit „Weiter“. Der nächste Abschluss beginnt leer.
- Nur am Rand, keine Klasse a: Ein fehlgeschlagenes Speichern lässt `hinweisMit` stehen. Ein späteres erfolgreiches Speichern zeigt dann den Hinweis der ersten offenen Antwort. Das ist eine Meldung, die noch nicht gesehen wurde, und betrifft keinen Wert. Den Fall mit „Verwerfen“ hat der Frontend-Bericht selbst genannt (Z. 43).

Beobachtung außerhalb der Liste, älter als ath-laz.1, keine Klasse a:
- Nach einem Speichern ohne Offenes entfernt `clearDraft()` den Entwurf. Im selben Durchgang wechselt aber `dirty` von true auf false. Der Entwurfs-Effekt läuft deshalb und schreibt bei `curIdx !== 0` sofort einen neuen Entwurf mit dem gespeicherten Stand (1426: Wache `!dirty && curIdx === 0`).
- Dieselben Zeilen stehen schon an f64c2a8:1378 und 1793-1795, also vor ath-laz.1.
- Gelesene Folge beim nächsten Öffnen: Sätze und Felder gleichen ihrer Basis und nehmen den frischen Stand. Es geht kein Wert verloren und keiner wird überschrieben. `hasInput` (1402-1404) zählt aber auch gespeicherte Sätze, und das setzt vermutlich `restored`/`dirty` ohne echte Eingabe. Am Bildschirm nicht gesehen.
- Vorschlag an den Lead: prüfen, ob es dafür schon einen Bead gibt; sonst als h-Befund festhalten (Datei `TrainingDayView.tsx`, Größe S).

Class closed: n/a (Runde 3)

Evidence:
- Gelesen:
  - `git diff c5c9fec...HEAD` vollständig (`TrainingDayView.tsx`, `slotStand.ts`, `test-slot-stand.mjs`).
  - `TrainingDayView.tsx` Z. 1300-1524, 1560-1910, 3195-3245, 3505-3565.
  - `slotStand.ts` Z. 200-414 und 540-731.
  - `Abschluss.tsx` Z. 86-115 und 296-373.
  - `Feedback.tsx` `hatHinweis`.
  - `git grep` an f64c2a8 für die ältere Wache und das ältere `clearDraft()`.
- Die Fälle in Befund 2 habe ich Zeile für Zeile gegen den Code von `sitzungNachSpeichern`, `sitzungAusEntwurf` und `saetzeOhneGeloeschtes` nachvollzogen. Node habe ich dafür nicht gestartet; die Werte sind Vergleiche, gerechnet wird nichts.
- Testprüfungen (Stufe standard), gegen ihren Text gelesen:
  - Die neuen Ansichtsprüfungen für Befund 1 und 2 und ihre Gegenproben ersetzen genau die geprüften Stellen: „Zeile nur ohne Meldung“, „Zeile nie“, „Entwurf immer/nie verworfen“, „bleibt, aber nicht neu geschrieben“, „immer neu geschrieben“, „Zähler nicht in den Abhängigkeiten“, „Entwurf ohne Ausgangswerte“.
  - Die Kettenprüfung Entwurf läuft gegen die echten `sitzungAusEntwurf` und `planeSitzung` (`server(...)`).
  - Grenze: Ob Zähler, Effekt und localStorage zusammenspielen, zeigen nur Textprüfungen. Zur Laufzeit klärt das der Device-Schritt (unten).
- Nichts ausgeführt, nichts kopiert, nichts verändert. `git status --short` ist leer.

Not checked:
- Laut Auftrag nicht gelaufen: `check.mjs`, `tsc`, `next build`, `node scripts/test-slot-stand.mjs` und eine Gegenprobe. Die Angaben „390 grün“ und „Gegenproben rot“ stammen aus dem Frontend-Bericht und sind nicht von mir bestätigt.
- Lokale Datenbank nicht angefasst.
- Die Fixes zu Befund 3 und 4 (h) habe ich nur gelesen, soweit sie die Regressionsfrage berühren.
- Bildschirm, Device-Schritte:
  - Befund 1: Live, Dauer 60, „Training speichern“, während „Speichern…“ die Anstrengung 7 tippen. Danach müssen „Training gespeichert.“ und „Ungespeicherte Eingaben“ untereinander stehen.
  - Befund 2: danach in der App wegnavigieren, als Athletin 45 eintragen, Live wieder öffnen. Erwartet: Dauer 45, Anstrengung 7.
  - Regression: Athletin, Abschluss mit Hinweis, während „Speichern …“ eine Anstrengung antippen. Erwartet: zweites Speichern, dann „Fertig“ mit dem ersten Hinweis und „Weiter“.
- Statistik und Ladezeit: keine Kennzahl und kein Lader berührt.

Blocked tool calls: none (`git show f64c2a8:… --output=<Datei>` gab den Inhalt auf die Konsole aus statt in die Datei. Das war keine Sperre, nur falsche Benutzung; ich habe stattdessen `git grep` an f64c2a8 benutzt. Die Datei `/private/tmp/claude-501/s/525706228524/scratchpad/tdv-vor.tsx` kann dabei leer im Scratchpad liegen geblieben sein, außerhalb des Projekts.)
