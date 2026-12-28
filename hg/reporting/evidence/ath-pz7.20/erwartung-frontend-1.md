# Vorhersage vor der Messung: Mutanten der Warteschlange (ath-pz7.20, frontend 1)

Geschrieben, bevor `scripts/test-beginn-warteschlange.mjs` zum ersten Mal lief. Je Mutante: EINE Abweichung im Quelltext
(in Speicher geladen, die Datei im Worktree bleibt unberuehrt, also nichts zurueckzunehmen), die Pruefungen, die rot werden muessen.
Pruefungen heissen `T<Nr>`; was ich hier nicht nenne, soll gruen bleiben.

Heil: 0 rot.

| Mutante | Abweichung | Rot (vorhergesagt) |
|---|---|---|
| M1 | `letzteArt(id) === "melden"` entfernt (Doppelte in der Schlange) | T3, T5 |
| M2 | `gen`-Pruefung beim Verbuchen entfernt (Antwort nach Zuruecknehmen traegt in die Merkliste ein) | T6, T8 |
| M3 | Zuruecknehmen wartet auf die Sammelfrist statt sofort zu gehen | T7, T9, T18 |
| M4 | beide Schutzbedingungen „hoechstens eine unterwegs“ entfernt (planen und senden) | T3, T6, T8 |
| M5 | Zuruecknehmen verwirft die noch ungeschickten Meldungen derselben Uebungen nicht | T9 |
| M6 | Tag der Meldung bei der Antwort statt beim Absenden | T12 |
| M7 | Pause nach Fehler entfernt | T13, T17, T19 |
| M8 | gescheitertes Zuruecknehmen wird nicht nachgeholt | T14 |
| M9 | keine Antwortfrist (Abbruch fehlt) | T15 |
| M10 | Abmelden nicht beachtet in `senden` und `weiter` | T11b, T11c |
| M10b | Abmelden nicht beachtet in `begonnen` | T11a (nur die Pruefung `stand().wartend`) |
| M11 | `verlassen` ohne `keepalive` | T10 |
| M12 | keine Stuecke zu 100 | T18 |
| M14 | erste Antwort gewinnt nicht (`fertigGemacht` entfernt) | T15 |
| M15 | `abgelehnt` wird in `begonnen` nicht beachtet | T16 |
| M16 | alle Uebungen der Anfrage gelten als gemeldet, nicht nur die bestaetigten | T17 |
| M17 | Zuruecknehmen leert die Merkliste nicht (`gemeldet.delete`) | T6b |
| M18 | Merkliste ohne Datum (`has` statt Tag-Vergleich) | T12 |
| M19 | `verlassen` ohne eigene Pruefung „Anfrage unterwegs“ | **keine** (Nachtrag vor der Messung: `senden` hat dieselbe Pruefung, die in `verlassen` ist doppelt; ich erwarte eine aequivalente Mutante, T10 bleibt gruen) |
| M20 | `!res.ok` entfernt (Antwort mit Fehlerstatus, aber `{ ok: true }` im Koerper, etwa ein Proxy) | T21 (Nachtrag vor der Messung: die Pruefung auf den Typ `opaqueredirect` habe ich aus dem Quelltext genommen, weil `ok` dort ohnehin `false` ist; sie waere eine Pruefung ohne Zaehne gewesen) |
| M21 | `{ ok: true }` im Koerper wird nicht verlangt | T21 |
| M22 | Umgebung rechnet `heute` mit der Geraeteuhr statt Serverzeit | T22 |
| M23 | Umgebung hat ein eigenes „abgemeldet“ statt `istAbgemeldet` | T22 |
| M25 | nach einer Antwort geht die naechste wartende Anfrage nicht weiter | T3, T6, T7, T8, T14, T18 |

**Nachtrag vor dem ersten Lauf** (nach nochmaligem Durchgehen jeder Pruefung gegen jede Mutante; die Tabelle oben war zu knapp, weil
mehrere Pruefungen „Zuruecknehmen geht sofort“ oder „danach geht die naechste“ als Voraussetzung nutzen). Gilt ab hier:

| Mutante | Rot (vorhergesagt, Nachtrag) | Warum mehr als oben |
|---|---|---|
| M3 | T6b, T7, T9, T14, T16, T18 | T6b, T14, T16 antworten auf die erste Anfrage; die gibt es ohne sofortiges Zuruecknehmen noch nicht (Ausnahme) |
| M4 | T3, T6, T7, T8 | T7: die Neumeldung ginge neben dem Zuruecknehmen hinaus |
| M25 | T3, T6, T7, T8, T10, T14, T18 | T10: B wartet nach der Antwort auf A und geht nie |

Quelltext-Pruefungen (V…) mit je einer Abweichung:

| Mutante | Abweichung | Rot |
|---|---|---|
| S1 | Route-Datei haelt mehr als die eine Zeile | V1 |
| S2 | Betreuer-Modus meldet (`!coachMode` weg) | V2 |
| S3 | Verwerfen nimmt nichts zurueck | V3 |
| S4 | Speichern nimmt nichts zurueck | V4 |
| S5 | `await` im Weg des Verwerfens | V5 |
| S6 | Block ohne Hinweis bei `zellenFehler` | V6 |
| S7 | Schlange importiert React | V7 |
| S8 | Effekt haengt nicht an `form` und `notes` | V2 |

Was ich **nicht** abdecke und deshalb nicht vorhersage: ob der Browser `keepalive` bei `pagehide` wirklich ausliefert; ob die
Seite im echten Next die Route erreicht (Middleware, Cookie); wie sich die Warteschlange auf einem iPhone mit schlafender Seite verhaelt.
Das zeigt der Geraetedurchgang.

---

# Messung (nach dem Lauf, `node scripts/test-beginn-warteschlange.mjs`, Endstand GRUEN 120/120)

Erster Lauf: 114/118, vier rote Zeilen. Keine davon war ein Fehler der Schlange:

1. **V5 rot an der heilen Fassung**: die Pruefung `t.includes("/training/beginn")` traf den Importpfad `@/lib/training/beginn`. Pruefung geaendert auf den Pfad in Anfuehrungszeichen; die Mutante S5 (`await` im Verwerfen) blieb davor und danach rot.
2. **M3, M4, M25 weichen von der ersten Tabelle ab**, stimmen aber mit dem **Nachtrag** ueberein, den ich vor dem ersten Lauf geschrieben habe (im Skript stand noch die erste Tabelle). Skript auf den Nachtrag gezogen: M3 → T6b T7 T9 T14 T16 T18; M4 → T3 T6 T7 T8; M25 → T3 T6 T7 T8 T10 T14 T18. Gemessen genau diese Mengen.

Gemessen gleich vorhergesagt (je Mutante genau die Menge, nicht mehr, nicht weniger): M1 T3 T5 · M2 T6 T8 · M5 T9 · M6 T12b (statt T12 allgemein; T12 ist in T12a/T12b geteilt) · M7 T13 T17 T19 · M8 T14 · M9 T15 · M10 T11b T11c · M10b T11a · M11 T10 · M12 T18 · M14 T15 · M15 T16 · M16 T17 · M17 T6b · M18 T12a T12b (statt T12: genauer) · M19 keine (aequivalent, wie vorhergesagt) · M20 T21 · M21 T21 · M22 T22 · M23 T22.

Abweichungen von der Vorhersage im Wortlaut (gerechtfertigt, nicht beschoenigt):
- M6 und M18: ich hatte „T12“ geschrieben; der Test ist in T12a (neuer Tag meldet neu) und T12b (Antwort nach Mitternacht) geteilt. M6 faellt nur in T12b, M18 in beiden. Das ist eine Praezisierung, kein anderes Ergebnis.
- M12: erste Fassung von T18 wurde rot durch eine **Ausnahme** (`sendungen[1]` fehlt), nicht durch die gemeinte Pruefung. T18 umgeschrieben: erst „erstes Stueck hat hoechstens 100“, dann alle offenen Anfragen beantworten; rot jetzt an „und hat höchstens 100“ (die gemeinte).
- M3: die erste rote Meldung von T14 ist eine Ausnahme (`sendungen[0]` fehlt, weil das Zuruecknehmen ohne Frist nicht hinausgeht). Rot ist es trotzdem aus dem richtigen Grund, nur nicht ueber eine Gleichheitspruefung; die uebrigen Tests der Menge wurden nicht einzeln auf Ausnahme/Gleichheit durchgesehen.
- **S11** (Neumeldung nach dem Speichern liest den Stand vor dem `await`) und die zugehoerige V4-Pruefung sind **nach** dem ersten Lauf dazugekommen, als `scripts/test-slot-stand.mjs` meine erste Fassung des Speichern-Zweigs ablehnte (siehe Bericht). Nicht vorhergesagt; die Messung: rot in V4 wie gewollt.
- M24 existiert nicht (Nummer ausgelassen, die Mutante entfiel beim Schreiben des Tests).
