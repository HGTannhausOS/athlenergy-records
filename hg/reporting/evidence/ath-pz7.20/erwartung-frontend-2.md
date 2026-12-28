# Vorhersage frontend 2 (ath-pz7.20, critical 1 F1/F2), geschrieben VOR dem ersten Lauf

Neue Prüfungen (nur Schlange):
- T23 Verlassen mit Meldung unterwegs: wartendes Zurücknehmen sofort, keepalive, nicht doppelt; danach lebt die Seite weiter: alte Antwort trägt nichts ein, neue Meldung wartet auf die Antwort des Zurücknehmens
- T24 das eilige Zurücknehmen scheitert: geht mit der nächsten Anfrage voran
- T25 Verlassen: Stücke zu 100, wartende Meldung geht nicht mit
- T26 eiliges Zurücknehmen ohne Antwort: Frist, Abbruch, danach weiter
- T27 Verlassen, während schon ein eiliges Zurücknehmen unterwegs ist (nichts unterwegs, `eilig` > 0)
- T28 Merkliste vergisst nach MERKEN_MS (Grenze auf die Millisekunde, höchstens eine zusätzliche Anfrage in 5 Minuten Tippen)
- T29 ohne Tippen meldet nichts von selbst, auch nach dem Verfall

Neue Quelltext-Prüfung V11: die vier Texte zu „begonnen bleibt unverändert“ nehmen den einen Satz aus `begonnenHinweis.ts`.

Heil: alles grün.

Mutanten der Schlange. „alt“ = Vorhersage aus Durchgang 1 (unverändert), „+“ = dazu wegen der neuen Prüfungen.
- M1 ohne „schon in der Schlange“: T3, T5 (neue Prüfungen rufen je Übung nur einmal `begonnen`)
- M2 Antwort nach Zurücknehmen trägt in die Merkliste ein: T6, T8 + T23 (A gilt dann als gemeldet, die Neumeldung bleibt aus)
- M3 Zurücknehmen wartet auf die Sammelfrist: T6b, T7, T9, T14, T16, T18 (neue Prüfungen: `planen(true)` kehrt dort früh zurück, nichts ändert sich)
- M4 beide Haltebedingungen weg (unterwegs und eilig): T3, T6, T7, T8 + T23, T24, T25, T26, T27
- M5 Zurücknehmen verwirft Wartendes nicht: T9
- M6 Tag bei der Antwort: T12b
- M7 keine Pause nach Fehler: T13, T17, T19
- M8 gescheitertes (normales) Zurücknehmen nicht nachgeholt: T14 (die neuen gehen über die eilige Zeile, eigene Mutante M31)
- M9 keine Antwortfrist in `senden`: T15 + T26 (die Meldung bleibt unterwegs, die Schlange steht)
- M10 / M10b: T11b, T11c / T11a
- M11 Verlassen ohne keepalive (nichts unterwegs): T10
- M12 keine Stücke in `senden`: T18
- M14 erste Antwort gewinnt nicht: T15
- M15 abgelehnt zählt nicht: T16
- M16 alle Kennungen der Anfrage gelten als gemeldet: T17
- M17 Zurücknehmen leert die Merkliste nicht: T6b
- M18 Merkliste ohne Tag und ohne Verfall: T12a, T12b + T28, T29
- M19 (neu gefasst) Verlassen prüft nur „unterwegs“, nicht „eilig“: T27 (sonst keine)
- M20, M21: T21
- M22, M23: T22
- M25 nach einer Antwort geht die nächste nicht weiter: T3, T6, T7, T8, T10, T14, T18 + T23, T24
  (T26 bleibt grün: dort geht die Meldung über den Sammel-Zeitgeber, nicht über `weiter`)

Neue Mutanten:
- M26 kein Verfall (`jetzt - g.um < MERKEN_MS` → `true`): T28, T29
- M27 Grenze `<=` statt `<`: T28 (nur die Millisekunde; T29 liegt weit hinter der Grenze und bleibt grün)
- M28 der ursprüngliche Fehler: Verlassen schickt nichts, solange eine Anfrage unterwegs ist: T23, T24, T25, T26, T27
- M29 das eilige Schicken nimmt auch wartende Meldungen mit: T10, T25 (T23/T24/T27 haben nur Zurücknehmen in der Reihe)
- M30 das eilig Geschickte bleibt in der Reihe stehen: T23 (zweites Verlassen schickt noch einmal), T25 (Reihe), T26 (geht von selbst noch einmal hinaus); T24 und T27 bleiben grün (gleiche Anfragen, weil gleiche Arten verschmelzen)
- M31 gescheitertes eiliges Zurücknehmen wird nicht nachgeholt: T24, T26
- M32 `eilig` wird nie heruntergezählt: T23, T24, T26
- M33 eiliges Zurücknehmen ohne keepalive: T23, T25, T26, T27
- M34 eilige Anfrage ohne Antwortfrist (`abbruch.abort(); fertig(...)` im Zeitgeber weg): T26
- M35 eiliges Schicken ohne Stücke (`schickeEilig(alle)`): T25

Berichtigung, noch VOR dem ersten Lauf (nach dem Schreiben des Tests T30 und dem Umbau von `begonnen`, damit alle Einträge gleich alt bleiben):
- Neue Prüfung T30: verfällt eine Meldung, gehen die frischen mit (höchstens eine zusätzliche Anfrage je MERKEN_MS, nicht eine je Übung).
- M18 (jetzt: `g.tag === heute` → `true`, der Zeitteil bleibt): T12a, T12b. NICHT T28/T29 (oben war eine andere Fassung der Mutante gemeint).
- M26 kein Verfall: T28, T29, T30. M27 `<=`: T28, T30.
- M36 verfallen: die frischen gehen nicht mit (`if (verfallen) neu.push(...frische);` weg): T30.
- Die Quelltext-Mutanten heißen S12 (PlanEditor), S13 (RosterWeekCopy), S14 (RosterDayClear), S15 (TemplateEditor).
- M15 ist jetzt die Zeile `if (abgelehnt.get(id) === heute) continue;` gestrichen: T16 (wie vorher).

Quelltext-Mutanten (je V11 rot): S12 PlanEditor, S13 RosterWeekCopy, S14 RosterDayClear, S15 TemplateEditor: Satz fehlt bzw. Import fehlt.
Alle früheren S1–S11 und S7: wie vorher.
