# Implementation Plan — ath-pz7.9

Stand: 30.12.2026, nach Planprüfung critical 1 (concerns, 13 Befunde, eingearbeitet), freigegeben (Gate A). Dieser Plan legt Schnitt und Entscheidungen fest. Teil 1 und 2 sind baufertig beschrieben, Teil 3 und 4 bekommen vor ihrem Bau einen eigenen Plan.

## Task
Die Vorlagen-Seite samt Tageseditor nach dem abgenommenen Entwurf neu bauen (Version C). Blockansicht (ath-pz7.8) und Einzelpläne (ath-pz7.10) verwenden denselben Tageseditor.

## Context
- HG 25.12.2026: Design abgenommen. Regeln: `bd show ath-pz7.9`. Entwurf: `.lokal/aus-team-init/vorlagen` im Haupt-Checkout (`vor_kern.js`, `vor.css`, Fassung c). Nicht in git.
- Setzt ath-srtz voraus: eine Stelle fürs Kopieren, eigene Gruppenschlüssel je Tag.
- Heute speichert jede Zeile beim Verlassen alle 16 Felder in mehreren Einzelaufrufen, ohne Abgleich zwischen zwei Trainern und ohne Rückgängig.
- Vorbild: ath-pz7.12 mit Migration 0175 (bekannter Stand gegen Sollstand in einer Transaktion) und `lib/gruppen/warteschlange.ts`. Die Regeln sind übertragbar, die Typen nicht.
- Pläne haben zusätzliche Sperren: Mannschaft, erfasste und begonnene Tage, e1RM beim Tauschen. Der Schreibweg der Vorlagen darf nie für Pläne benutzt werden.
- Löschen einer Vorlage setzt `training_days.template_id` auf leer (0105); Wiederherstellen bringt die Verbindung nicht zurück.
- Eine Gruppe ist heute nur ein gleicher `group_key`; Art, Runden, Pause und Name stehen auf jeder Mitgliedszeile. Alte Kopien teilen sich Schlüssel über Tage hinweg.
- An `training_exercises` hängen die Sätze der Athleten mit Kaskade (0001): Entfernen und neu Anlegen statt Tauschen würde sie im Plan löschen.
- Zwischen den Wochen einer Blockvorlage gibt es keinen Bezug „dieselbe Übung“.
- ath-f8ie (Lesen ab 1 000 Zeilen) gehört hierher; ath-1cxe hat diese Seite ausgenommen, stille Lesefehler werden hier gelöst.
- Ledger: N 175/60 · G 128/15, von HG auf den 31.12. verschoben (ath-9b1).

## Overall goal
Ein Tag lässt sich mit wenigen Tippern bauen und ändern, nichts muss gespeichert werden, alles lässt sich zurücknehmen, und zwei Trainer überschreiben einander nie still.

## Schnitt
| Teil | Inhalt | Prüfbar | Braucht |
|---|---|---|---|
| 1 | Tagesmodell in `lib/`, Schreibfunktion mit bekanntem Stand, Rückgängig | Tests und Lebendprobe | ath-srtz |
| 2 | Tageseditor und neue Seite für Tag und Aufwärmen, auch nur lesend | Gerätetest | 1, ath-pz7.11 |
| 3 | Woche und Block: Raster, Tagesblatt mit Griff, Änderung wandert als Unterschied weiter | Gerätetest | 2 |
| 4 | Suche über Übungen, restliche alte Funktionen, alte Seite entfernen | Gerätetest | 3 |

ath-pz7.8 und ath-pz7.10 brauchen Teil 1 bis 3.

## Agent tasks
### Storage
Teil 1:
- Migration 0179: Big X (`is_key`) an `template_exercises`; die Ausnahme in der Spaltenliste von ath-srtz entfällt damit, Big X wandert beim Eintragen in den Plan. Leser in der Fortschritts-Auswertung im Bericht nennen.
- Migration 0180: Funktion, die für eine Vorlage die genannten Tage samt Übungen, Gruppen und Alternativen auf den Sollstand bringt, in einer Transaktion. Sie sperrt je Vorlage vor dem Lesen, vergleicht mit dem bekannten Stand und schreibt bei Abweichung nichts.
- Eingabe: jede Nutzspalte aus der Liste von ath-srtz, für Übung und Tag, auch `note` und `md_offset`, die keine Oberfläche haben. Ein fehlender oder fremder Schlüssel wird abgelehnt, nie still zu leer (0175 lässt das durch, hier nicht übernehmen).
- Eine Gruppe gilt je Tag und Schlüssel. Abweichende Gruppenfelder innerhalb einer Gruppe werden abgelehnt, Aufwärm- und Hauptteil nie in einer Gruppe.
- Alternativen: Übung steht im Sollstand derselben Vorlage, Kennung ist neu oder gehört schon dieser Übung.
- Nach der Vorlagensperre zusätzlich Tage und Übungen `for update`, weil die alten Aktionen die Vorlagensperre nicht nehmen.
- Plätze tauschen und nachrücken geht (zweistufig wegen des eindeutigen Platzes aus 0087); ein Zusammenstoß heißt „Konflikt“, nicht roher Fehler. Höchstens zwei Einheiten gilt nur für neue.
- Rechte wie die heutige Zeilenregel: Besitzer und strenger Admin. Kennungen kommen aus dem Browser; eine vorhandene fremde wird abgelehnt, kein Upsert.
- Aufruf mit der Sitzung des Nutzers, Ausführrecht nur `authenticated`. Rückweg, Zählabfrage (Tage mit mehr als zwei Einheiten, doppelte `sort_order`), Lebendprobe gegen alle Rollen, fester Abschnitt in `angriffe.mjs`.
### Backend
Teil 1:
- Reines Tagesmodell: Einheiten, Übungen, Gruppen; einfügen, tauschen, ordnen, in Gruppen hinein und heraus, gruppieren, entfernen.
- Tauschen gegen eine Übung mit anderer Einheit nimmt deren Vorgaben; was es dafür nicht gibt, bleibt leer statt alt. Was eine Übung misst, sagt allein `lib/training/versuch.messfelder`. Alternativen fallen dann weg, bei gleicher Einheit bleiben sie; Tausch gegen eine eigene Alternative vertauscht beide (Annahme des Leads).
- Die Kennung jeder Zeile bleibt beim Tauschen, Ordnen und Gruppieren erhalten.
- Laden gleicht nichts an: Laden und unverändert zurückgeben ergibt Feld für Feld den gespeicherten Stand.
- Reine Funktion `unterschied(alt, neu)`: getauscht, neu, entfernt, Felder, Reihenfolge, Gruppen. ath-pz7.8, ath-pz7.10 und Teil 3 nehmen sie.
- Texte wie „6-8“, „80% 1RM“ bleiben erhalten; gelesen nur über `parsePrescription` und `parseRepsTarget`; nicht als Zahl Lesbares lässt sich nur als Text ändern, nie still ersetzen.
- Warteschlange und Rückgängig nach dem Muster der Gruppen; gemeinsames herausziehen, nicht abschreiben.
- Schnittstelle des Editors: Einheit, Rückruf mit neuer Einheit, Sperren je Zeile und Einheit, nur lesen, und ein Weg zurück: Konflikt oder Absage ersetzt die Einheit und leert den Verlauf. Die Warteschlange ist ein allgemeines Modul mit eingereichtem `senden(bekannt, soll)`. Speichern liegt außerhalb, damit ath-pz7.8 (Entwurf) und ath-pz7.10 (Plan) eigene Wege anschließen.
Teil 2: Lader mit `selectAll` und Lesefehlern; Aktion mit Rollenprüfung.
### Frontend
Teil 2, Skills `design-system`, `bewegung`, `ladezeit`; kein neuer Entwurf:
- Kopf mit Art und Suche, Band der Vorlagen, offene Vorlage, dauerhafte Übungsauswahl. Woche und Block öffnen bis Teil 3 die heutige Seite.
- Die alte Adresse leitet Tag und Aufwärmen auf die neue Seite um; Teil 3 ebenso für Woche und Block. Benannte Grenze bis dahin: Eine offene alte Seite kann mit veralteten Werten überschreiben.
- Löschen verzögert im Browser, ohne neue Spalte; beim Verlassen der Seite wird es gesendet.
- Alles, was der heutige Editor kann und der Entwurf nicht zeigt, bleibt im Einzelheiten-Bereich: Startart, Prozent der Höchstgeschwindigkeit, Zone, Intensität, Fallhöhe, Tempo, Winkel, Notiz, Alternativen, Gruppenname.
- Fremde Vorlagen nur lesend, mit „Duplizieren“. Tage mit drei und mehr Einheiten werden gezeigt; neue nur bis zwei.
- Handy und iPad hochkant: bedienbar ohne Überlauf.
### Critical
Review depth: standard je Teil — neue Schreibfunktion, keine Gesundheitsdaten.
Look at:
- Schreibfunktion — keine fremde Vorlage, alles oder nichts, zwei Trainer überschreiben einander nie still.
- Tagesmodell — nichts geht verloren außer dem, was die Tauschregel ausdrücklich verwirft.
- Texte — kein vorhandener Wert ändert sich durch bloßes Öffnen.
- Schnittstelle — der Editor erzeugt keine Einheit, die eine gemeldete Sperre verletzt; durchsetzen tut es der Server von ath-pz7.10.
- Alte und neue Seite gleichzeitig — kein stilles Überschreiben außer der benannten Grenze.
- Bestandsliste — jede Zeile steht im genannten Teil.
### Bestandsliste der alten Seite
| Teil | Funktion |
|---|---|
| 2 | Anlegen mit Name, Art, Sichtbarkeit; Umbenennen; Duplizieren auch aus der Liste; Löschen; Filter nach Art mit Anzahl; Zeichen und Name der Einheit; zweite Einheit; Alternativen; alle Einzelheiten samt Tempo-Ziel; Aufwärmen einfügen, Zeilen ändern und entfernen; Aufwärmvorlage zeigt nur passende Übungen; Tag in andere eigene Vorlage kopieren; „Auf Athleten anwenden“ für Tage |
| 3 | Wochen anfügen, entfernen, in eine beliebige oder alle folgenden kopieren; „Auf Athleten anwenden“ für Woche (Titel, Start, Wochen) und Block (Rückfrage zum Archivieren) |
| 4 | Suche über Übungen; alte Seite und ihre Aktionen entfernen |

### Device check
Lanes: web, Port vergibt der Lead. Nur Teil 2.
Start data: Tagesvorlage mit Supersatz, Alternative und „80% 1RM“; eine fremde geteilte Vorlage; eine Tagesvorlage mit drei Einheiten.
Steps (iPad quer, danach Desktop):
  1. Vorlagen öffnen, Tag wählen → Band, offene Vorlage, Übungsauswahl.
  2. Übung antippen → sie steht mit Vorgaben am Ende.
  3. Übung am Griff in den Supersatz ziehen, wieder heraus → Reihenfolge und Gruppe stimmen, auch nach Neuladen.
  4. Kraftübung gegen Sprint tauschen → Vorgaben des Sprints, kein altes Gewicht.
  5. Drei Schritte, dreimal „Rückgängig“ → Ausgangsstand, auch nach Neuladen.
  6. Zweiter Tab ändert, erster Tab tippt danach → Satz, die Änderung des zweiten bleibt.
  7. „80% 1RM“ → steht unverändert da.
  8. Fremde Vorlage → nur lesen, „Duplizieren“ geht.
  9. Handy → kein waagerechter Überlauf.
### Documentation
Je Teil: `ARCHITEKTUR.md`, `docs/aenderungen.md`; Teil 1 dazu `docs/grosses-update.md`.

## Controls per layer
- **Datenbank:** Lebendprobe je Rolle; Abbruch mitten im Schreiben; zwei Sitzungen mit demselben bekannten Stand. Je eine kaputte Fassung wird rot.
- **Regel:** Laden und Zurückgeben mit Grenzdaten (doppelte `sort_order`, Gruppe aus einer Übung, abweichende Gruppenfelder, „80% 1RM“, `md_offset`); eine Fassung, die beim Laden ordnet, wird rot. Zufallsfolgen von Schritten: Menge der Übungen bleibt erhalten, Rückgängig führt zum Ausgangsstand.
- **Aktion:** Tests für falsche Rolle, fremde Vorlage, veralteten Stand.
- **Bild:** nur device. Ziehen mit dem Finger auf echtem iPad bleibt offen (ath-pz7.22).

## Sequencing
Teil 1 nach ath-srtz: storage → backend → critical. Teil 2 nach ath-pz7.11, mit Ladezeit-Budget der neuen Route: backend → frontend → critical → device. Teil 3 und 4 nach eigenem Plan.

## Acceptance criteria
- [ ] Teil 1 und 2: Schritte des Gerätetests bestehen, Rückgängig und Abgleich halten.
- [ ] Keine Angabe einer vorhandenen Vorlage geht durch Öffnen oder Ändern verloren.
- [ ] Alles, was die alte Seite konnte, geht noch oder ist von HG gestrichen.

## Gate A decisions
HG 31.12.2026 (Dialog): alle Empfehlungen übernommen. **Gate A: freigegeben von HG am 31.12.2026**, für Teil 1 und 2. Die Empfehlungen unten sind damit die Entscheidungen.
1. Aufteilung in vier Teile, jeder mit eigenem Gate B. Empfehlung: ja.
2. „Vorlage auf Athleten anwenden“: Der Entwurf führt dafür in die Blockansicht, dort fehlen Athleten ohne Block. Empfehlung: Knopf bleibt, bis ath-pz7.10 das Beginnen eines eigenen Plans kann.
3. Big X auch in Vorlagen? Braucht eine neue Spalte und wandert beim Eintragen in die Pläne; damit zählen dort mehr Übungen in der Fortschritts-Auswertung. Empfehlung: ja, der Entwurf zeigt es.
4. Runden im Supersatz: Empfehlung: Runden der Gruppe zählen, wie heute, nicht die Sätze der Übungen.
5. Vorlage löschen: Empfehlung: Rückgängig bleibt möglich, solange die Seite offen ist, gelöscht wird erst danach.
6. „Unilateral“ je Zeile: Heute ist es eine Eigenschaft der Übung, der Schalter bräuchte neue Spalten in Vorlage und Plan. Empfehlung: im Tageseditor nur anzeigen, geändert wird es bei der Übung.
7. Aufwärmen als benannter Block: Gespeichert sind nur die Übungen, kein Name. Empfehlung: ohne Namen; Einsetzen ersetzt das vorhandene, einzelne Übungen bleiben änderbar.
