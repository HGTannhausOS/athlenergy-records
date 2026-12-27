# Implementation Plan — ath-laz

## Task
Was auf einer offenen Seite seit dem Laden nicht angefasst wurde, schreibt das Speichern nicht mehr: Sätze, Notiz, Übungswahl und Maximalwert. Heute schreibt `coreSave` alles aus dem Formular zurück und überschreibt damit, was ein Betreuer oder ein zweites Gerät inzwischen geändert hat.

## Context
- **HG 27.12.2026 (Dialog, Gate B von ath-pz7.18):** „Als Nächstes (Recommended)“.
- **HG 27.12.2026 (Gate A, freigegeben):** alle Sätze geleert → „Sätze löschen (Recommended)“; Dauer und Anstrengung → „Ja, direkt danach (Recommended)“.
- Bericht `hg/reporting/ath-pz7.18.md`, critical Runde 3, Befunde 2b und 3. Die Grundlage steht seit b6546b7: Die Seite kennt ihre Basis (`components/training/slotStand`) und kennzeichnet unveränderte Sätze und Notizen; `lib/training/geloeschtBleibt` legt Gelöschtes nicht neu an.
- `ARCHITEKTUR.md`, Zeilen zu `geloeschtBleibt`, `slotStand`, `e1rmNachTausch` (Zeile 41, benannte Grenze).
- Fehlerfamilien: „Halb umgestellt“, „Zweite Antwort auf dieselbe Frage“.

**Was heute überschrieben wird** (gelesen in `src/app/training/actions.ts` an b6546b7, von critical bestätigt):

| Inzwischen geändert | Speichern der offenen Seite | Aufgabe |
|---|---|---|
| Satz korrigiert | schreibt den alten Wert zurück, samt Maximalwert | diese |
| Satz dazugekommen | löscht ihn | diese |
| Notiz geändert oder neu | ersetzt sie durch den Stand der Seite | diese |
| Übungswahl geändert | nimmt sie zurück, der Maximalwert zieht mit | diese |
| Plan-Übung getauscht | lehnt das ganze Speichern ab, auch wenn nur eine andere Übung angefasst wurde | diese |
| Dauer oder Anstrengung geändert | ersetzt beide durch den Stand der Seite | **ath-laz.1** |

**Planprüfung 27.12.2026** (critical, concerns, `evidence/ath-laz/planpruefung-1.md`): alle Befunde übernommen. Die erste Fassung des Kriteriums „Eine Seite ohne Kennzeichen speichert wie vorher“ ist **gestrichen**: Eine neue Seite an einem leeren Tag hat keine Kennzeichen und darf gerade nicht wie vorher löschen.

**Schnitt (HG, Gate A):** Dauer und Anstrengung werden **ath-laz.1**: Kennzeichen je Feld, Basis im Entwurf, Vorschlag der Uhr, Prüfung am zusammengesetzten Stand.

**Bewusst nicht Teil:** Zwischen Lesen und Schreiben bleibt ein kurzes Fenster (keine Sperre in der Datenbank). Eine Anfrage ohne das neue Feld speichert wie vorher. Beim Einheiten-Plan setzt jedes Speichern `logged_date`; eine über Mitternacht offene Seite kann es zurückstellen (eigener Befund).

Ledger: N 28/60 · G: Durchgang ist auf den 28.12.2026 geplant (HG). Hygiene-Einträge an denselben Dateien: keine. ath-kay (a) gehört zu ath-pz7.20.

## Overall goal
Speichern schreibt nur, was auf dieser Seite geändert wurde. Alles andere bleibt, wie es in der Datenbank steht, und der Maximalwert passt zu dem, was danach dasteht.

## Agent tasks
### Backend
Begriffe: **geschrieben** = Satz mit Inhalt ohne Kennzeichen; **Endstand** = Bestand der Datenbank ohne entfernte, mit geschriebenen Sätzen.
1. **Lesen:** in der vorhandenen Runde vor dem ersten Schreiben die Sätze des Athleten an diesem Datum mit Werten, für **alle** Einträge, nicht nur für gekennzeichnete (`selectIn`). Umfang für den Maximalwert wie in `planeUmzug`; ein Lesefehler ändert nichts.
2. **Was zählt wo:** Slot-Prüfung (`traegtEtwas`), Übungsprüfung, Übungswahl und Upsert zählen nur Geschriebenes (und eine nicht gekennzeichnete Notiz). `anyContent` für `logged_date` zählt den Endstand.
3. **Entfernte Sätze:** neues Feld `bekannteSaetze: number[]` je Übung. Gelöscht wird, was die Seite kannte und nicht mehr **mit Inhalt** schickt, nach dem Upsert, auch wenn an der Übung nichts geschrieben wird. Alle bekannten Sätze geleert: **auch dann löschen**, samt Maximalwert daraus (HG, Gate A). Fehlt das Feld (`=== undefined`), gilt der alte Weg; die Ausnahmenummern kommen dort aus allen Sätzen mit Inhalt.
4. **Maximalwert:** je Katalogübung und Datum das Maximum von `wertDesEintrags(Endstand)` über alle Slots, deren gemachte Übung (Wahl, sonst Plan-Übung, **aus der Datenbank**) diese ist und die zählen (`zaehltFuerE1rm`). Geschrieben wird nur bei Abweichung vom gespeicherten Wert (Spaltenrundung), bei 0 entfernt. Die zweite Fassung der Satzauswahl in `coreSave` entfällt. `umzugAmTag` nicht rufen.
5. **Notiz:** gekennzeichnet → weder löschen noch schreiben.
6. **Widerspruch** (derselbe Satz auf beiden Seiten geändert): zuletzt gespeichert gilt, wie heute.
7. **Meldung** ohne Werte: „Training gespeichert. 1 Satz wurde inzwischen geändert; die neuere Fassung bleibt.“ (entsprechend „1 Notiz“, „2 Sätze und 1 Notiz“), neben dem vorhandenen Satz zu Gelöschtem. Verglichen wird nach Normalisierung **und** Spaltenrundung. Notiztexte nur im Speicher vergleichen, nie in Meldung oder Protokoll.
8. **Eine Antwort „trägt dieser Satz etwas“:** `hasContent` zieht nach `lib/training` und wirkt auf den umgerechneten Satz.
9. Modulname, wenn die Regel mehr sagt als „gelöscht bleibt“: umbenennen, dann überall.
10. **Tests** (`test-einheit-datum.mjs`, echte Aktion gegen die Attrappe, **Zustand danach**, je Fall eine Gegenprobe): jede Zeile der Tabelle dieser Aufgabe; nur Satz entfernt, Rest unberührt; alle geleert; `bekannteSaetze` fehlt / `[]` / alle gekennzeichnet; zwei Slots mit derselben Katalogübung, einer geändert; einseitiger Satz mit RPE x,5; zweimal speichern ohne Neuladen; Speichern ohne Änderung schreibt nichts.
### Frontend
1. `bekannteSaetze` an **jeder** Übung immer schicken, auch als `[]` (aus der Basis). `notizUnveraendert` auch für eine leere, nicht angefasste Notiz.
2. Nach dem Neuladen: Eine Zeile **ohne** Basis, die im Formular leer ist oder fehlt, nimmt den frischen Stand (ein ergänzter Satz erscheint). Eine Zeile **mit** Basis, die im Formular fehlt, bleibt weg.
3. `basisNachSpeichern` benutzt die Antwort aus Backend 8, nach derselben Umrechnung wie beim Speichern, statt `setHasInput`.
4. `test-slot-stand.mjs`: je Regel eine Gegenprobe.
### Storage
not needed for this task
### Critical
Review depth: standard — ein gewöhnlicher Speicherweg, aber er entscheidet über Trainingswerte.
Look at:
- `coreSave` — nichts Gekennzeichnetes wird geschrieben oder gelöscht; nichts Getipptes geht verloren; jede der Zählstellen nach Backend 2.
- Entfernte Sätze — nur bekannte Nummern, auch bei `[]`, fehlendem Feld und zweimaligem Speichern.
- Maximalwert — passt zum Endstand bei zwei Slots derselben Katalogübung, gewechselter Übung, einseitigen Sätzen.
- `TrainingDayView`/`slotStand` — Kennzeichen und `bekannteSaetze` nach Laden, Speichern, Neuladen, Entwurf mit und ohne Basis, Betreuer- und Athletensicht.
### Device check
Lanes: web (Messskript des Leads aus ath-pz7.18, erweitert; Datenbankstand nach jedem Schritt)
Start data: lokale Demodaten, Wochentags-Plan, ein Athlet, Übung mit drei gespeicherten Sätzen und Notiz, eine zweite Übung mit Alternative; Konten Athletiktrainer (iPad) und Athlet (Handy).
Steps:
  1. Athlet öffnet den Tag. Betreuer korrigiert in Live Satz 2, ergänzt Satz 4, ändert die Notiz. Athlet ändert nur Satz 1 und speichert → Satz 1 vom Athleten, Rest vom Betreuer, Maximalwert aus diesem Endstand, Meldung „1 Satz und 1 Notiz wurden inzwischen geändert; die neuere Fassung bleibt.“
  2. Seite neu geladen → Satz 4 und die neue Notiz stehen da.
  3. a) Athlet leert die Felder von Satz 3 und speichert → nur Satz 3 ist weg. b) Athlet entfernt mit „−“ den letzten Satz und speichert → nur dieser ist weg.
  4. Betreuer wechselt an der zweiten Übung die Alternative, Athlet ändert auf seiner alten Seite nur die erste Übung und speichert → die Wahl des Betreuers bleibt.
  5. Beide ändern Satz 1, der Athlet speichert zuletzt → Wert des Athleten.
  6. Athlet speichert ohne Änderung → Datenbank unverändert.
### Documentation
`ARCHITEKTUR.md` (Zeilen `geloeschtBleibt`, `slotStand`, `e1rmNachTausch`, neue Antwort aus Backend 8), `docs/aenderungen.md`, `docs/fehlerarchiv.md` (eine Zeile „Halb umgestellt“).

## Controls per layer
- **Regel (lib):** Testskript je Fall mit Gegenprobe; fängt eine falsche Entscheidung je Satz und Notiz.
- **Aktion:** echte `saveDayLogs`/`saveDayLogsForPlayer` gegen die Attrappe, Zustand danach; fängt fehlende Verdrahtung. Die Attrappe kennt keine Zeilenrechte.
- **Formular:** `test-slot-stand.mjs` rechnet die Kennzeichen; ob die Komponente sie benutzt, zeigt nur der Browser-Durchgang.
- **Datenbank:** keine Kontrolle für das Zeitfenster zwischen Lesen und Schreiben (benannte Grenze).

## Sequencing
Backend zuerst (Schnittstelle), dann Frontend; critical; Browser-Messung; docs.

## Acceptance criteria
- [ ] Jede Zeile der Tabelle mit „diese“: Die Änderung der anderen Seite bleibt, wenn diese Seite die Stelle nicht angefasst hat.
- [ ] Jede Eingabe dieser Seite wird gespeichert, auch bei Widerspruch (zuletzt gespeichert gilt).
- [ ] Der Maximalwert passt danach zu den gespeicherten Sätzen.
- [ ] Die Meldung nennt, dass etwas stehen blieb, ohne Werte.
- [ ] Eine Zeile ohne speicherbaren Inhalt wird nie als „gelöscht“ gemeldet.
- [ ] Eine Anfrage ohne `bekannteSaetze` speichert wie vorher; eine neue Seite löscht nichts, was sie nicht kannte.
- [ ] tsc, alle Testskripte, next build und Browser-Schritte 1–6 grün.
