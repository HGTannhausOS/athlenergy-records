## Critical review — ath-z8i
Reviewing: diff at 349aa85 (`git diff 630e8a5..HEAD`, ein Commit: Korrekturen zu Runde 2, Befunde 1–3), depth standard, round 3
Verdict: pass. Kein Befund der Klasse a. Zwei Befunde der Klasse h zum Wortlaut, beide nicht blockierend.

Findings:
  - src/lib/vbgConsent.ts:350 (`NEUERE_GILT`, geteilt von `WIDERRUFEN_LINK` und `WIDERRUFEN_ERTEILT`) — Problem: „Falls du danach eine neue erteilt hast, gilt die neue.“ ist falsch, wenn die neuere Einwilligung danach selbst nicht mehr zählt. Das ist der Fall, wenn der Verein sie widerrufen hat (`revokeConsent`) oder wenn der Text danach wesentlich geändert wurde (`outdated`). · Trigger: A wird über den Widerrufslink widerrufen, B wird danach erteilt, der Verein widerruft B. Die Familie öffnet A (Zeile `revoked`) und liest „gilt die neue“. Bei einem erteilten Link G von vor dem ersten Widerruf ist es dasselbe mit `WIDERRUFEN_ERTEILT`. Diesen Satz hatte der Lead schon vor diesem Diff entschieden, also ist das nicht neu durch den Fix. · Fix: `NEUERE_GILT` = „Falls du danach eine neue erteilt hast, gilt die neue, solange sie nicht ebenfalls widerrufen wurde.“ Das ist eine Zeile, dazu J4, J5, W_TOT und W_ERTEILT. Oder HG nimmt den Wortlaut an Gate B so ab. · Owner: backend · Class: h — Der falsche Zweig braucht zwei Widerrufe hintereinander, und der zweite kommt vom Verein. Den Knopf dafür gibt es nur bei einer gültigen Einwilligung (ConsentManager.tsx:206), und laut Kopf von `revokeConsent` drückt ihn der Verein in der Regel auf Zuruf der Familie. Der Export folgt `evaluateConsent` und gibt nichts ohne Einwilligung weiter. Grenzfall: Wenn der Lead „falsche Zusage auf der öffentlichen Seite“ so streng nimmt wie Befund 1 aus Runde 2, ist es a. Ich stufe h, weil die Familie den falschen Zweig nur nach einem Schritt erreicht, den sie selbst veranlasst oder vom Verein erfährt. · In diff: ja (Konstante neu, der Satz selbst stand schon in `WIDERRUFEN_ERTEILT`)

  - src/app/admin/progress/vbg/consent-actions.ts:466-472 vor 493-500 (`getConsentByToken`) und 654-656 vor 725-726 (`grantConsent`) — Problem: Ein offener Eltern-Link von vor dem Widerruf, dessen Person inzwischen 18 ist, bekommt jetzt `WIDERRUFEN_LINK`: „… Sonst schickt dir der Verein auf Nachfrage einen neuen Link.“ Den Eltern hilft ein neuer Link aber nicht mehr. `requestConsent` legt für eine volljährige Person einen Link der Art `self` an (`artDerPerson`), und Eltern dürfen nicht mehr zeichnen. Vor ath-z8i (a7ac00d) stand dort `ZEICHNEN_SAETZE.eltern_volljaehrig` („… einen neuen Link für sie anfordern“), denn die Prüfung auf den Widerruf kommt vor der Altersprüfung. An 630e8a5 war es mit „Bitte beim Verein einen neuen Link anfordern“ genauso. Der Fix macht nur das „dir“ deutlicher. „gilt die neue“ stimmt dort: Eine Eltern-Einwilligung, die vor dem 18. Geburtstag unterschrieben wurde, zählt weiter (vbgConsent.ts:426-427). · Trigger: Eltern-Link L, danach ein Widerruf, die Person wird 18, die Eltern öffnen L oder schicken das Formular ab. · Fix: In `getConsentByToken` für `pending` die Altersprüfung (Profil lesen, `zeichnenAbsage`) vor die Prüfung auf den Widerruf ziehen, in `grantConsent` ebenso. Oder den Wortlaut so lassen und HG an Gate B zeigen. · Owner: backend · Class: h — Ein Umweg im Wortlaut. Keine Unterschrift wird falsch gezählt, denn `zeichnenAbsage` beim Absenden und `evaluateConsent` halten. · In diff: ja (Reihenfolge aus Durchgang 1, durch den Fix nicht schlechter)

Class closed: Befund 2 (Personenfilter in der Attrappe): ja, M56 hat jetzt Zähne. Befund 1: an allen vier Stellen geschlossen.

Evidence:
- **Befund 1 an allen vier Stellen:**
  - `getConsentByToken` `revoked` (consent-actions.ts:449-450)
  - `getConsentByToken` toter offener Link (:471)
  - `absageNachStand` (:600). Das deckt das Lesen vor dem Schreiben und den Stand nach 0 geänderten Zeilen (:789) ab.
  - `grantConsent` toter offener Link (:656)
  - `grep "WIDERRUFEN_NEU_ANFORDERN|inzwischen widerrufen|neuen Link anfordern"` über `src`, `ARCHITEKTUR.md` und `docs/aenderungen.md` findet nur zwei Kommentare und `ZEICHNEN_SAETZE.selbst_minderjaehrig`, der nicht betroffen ist. Keine aufrufende Stelle ist übrig.
- **Stimmt der Satz in jedem Zustand, der ihn erreicht?**
  - Widerrufene Zeile ohne neuere Einwilligung: wahr. Ein neuer Link entsteht über `requestConsent`, denn ein Link nach dem Widerruf zählt.
  - Widerrufene Zeile mit neuerer gültiger Einwilligung: wahr. Mit neuerer, die danach selbst nicht mehr zählt: falsch (Befund h 1).
  - Eine Zeile `revoked` erreicht die Familie nur über `revokeByToken` (:901). Die Vereinszeilen haben den Token `revoked:<neu>` (:376, :918), den niemand kennt.
  - Offener Link von vor dem Widerruf: wahr. „Die“ statt „Diese“ ist richtig, denn widerrufen ist die Einwilligung der Person, nicht die dieses Links.
  - Halb unterschriebener Link (zweite Person oder Mitzeichnung): wahr. Er erreicht über dieselbe Stelle :471 bzw. :656 dieselben Fälle (Mitzeichnung, zweite Person), und M46, M48, M57b und M57c werden an ihnen rot.
  - Widerruf durch den Verein statt durch die Familie: wahr. `revokeConsent` ist im UI nur bei `state === "granted"` erreichbar (ConsentManager.tsx:206), also war eine Einwilligung da. „inzwischen“ ist weg, damit passt der Satz für beide Urheber. Ein direkter Aufruf der Aktion ohne gültige Einwilligung ergäbe „wurde widerrufen“ ohne vorherige Erteilung. Das kommt über das UI nicht vor, ich melde es nicht.
  - Person inzwischen 18: Befund h 2.
- **Befund 2, M56:** `ZEIGE=1 node scripts/test-vbg-consent-aktionen.mjs` einmal selbst gelaufen, wörtlich: `Gegenprobe „M56 Widerrufe ohne Personenfilter“ rot: requestConsent Widerruf einer anderen Person: offener Link wiederverwendet | getConsentByToken Widerruf einer anderen Person: Formular, kein Satz | grantConsent Widerruf einer anderen Person: Unterschrift erfasst`, dann `OK – 575 Pruefungen gruen (TZ=System)`.
  - Rot sind genau die drei genannten Prüfungen, keine andere.
  - Der Grund stimmt. Ohne Filter liefert die Attrappe auch den fremden Widerruf (vor 10 Tagen), der jünger ist als der Link (vor 20 Tagen), und der Link ist tot. Mit Filter bleibt nur der eigene ältere Widerruf (vor 30 Tagen), und der Link lebt.
  - Die Ersetzung trifft nur `widerrufeLesen` (:177-178). Das zweite `.eq("player_id", playerId)` in `requestConsent` (:296-297) steht vor `.eq("status", "pending")` und passt deshalb nicht.
  - Weil ein eigener Widerruf im Fall steht, sieht ein Lesen ganz ohne Widerrufe in `getConsentByToken` und `grantConsent` nicht aus wie das richtige Ergebnis.
- **Befund 3, Kommentar** (vbgConsent.ts:334-345), in beide Richtungen nachgerechnet:
  - App-Uhr nach: `revoked_at` liegt zu früh. Ein Link, den die Datenbank kurz vor dem echten Widerruf angelegt hat, liegt dann danach und gilt. Der Kommentar sagt das.
  - App-Uhr vor: `revoked_at` liegt zu spät. Ein Link kurz nach dem echten Widerruf liegt davor und ist tot. Der Kommentar sagt das.
  - Laufzeit bei `revokeConsent` (`nowIso` :364 vor dem Insert :371): Ein Link aus diesem Fenster zählt als danach. Der Kommentar sagt das.
  - „Sicher ist nur die Behandlung unlesbarer Zeitpunkte“ stimmt (`juengsterWiderruf` :388 → Infinity, `nachWiderrufAngefordert` :403-404 → false).
- **Sonst kein Verhalten geändert:**
  - Im Code ist nur die Konstante an vier Stellen getauscht, dazu Kommentare.
  - `WIDERRUFEN_ERTEILT` ergibt wörtlich denselben Text (J5 hält ihn fest, Vergleich mit der alten Zeile im Diff).
  - Die Attrappe ändert nur das Lesen der Widerrufe. Fälle ohne `player_id` gehören der Person des Falls, und alle alten Prüfungen sind grün.
- `node scripts/check.mjs vbg`: `GRUEN – tsc und 6 Testskripte (37.4 s)`.
- Repo unverändert. Ich habe nichts mutiert und nichts angelegt außer diesem Bericht. `git status --untracked-files=all --short` nach den Läufen gab eine leere Ausgabe.

Not checked:
- Der Wortlaut auf der öffentlichen Seite (device).
- Die lokale Datenbank: laut Auftrag nicht benutzt.
- Der volle Lauf und `next build`: laut Auftrag grün an diesem Stand.
- Ob M56 mit der alten Attrappe grün geblieben wäre. Das habe ich in Runde 2 aus dem Code gelesen und hier nicht nachgestellt.
- Die bekannten Punkte ath-x0i9, ath-lv1b, ath-57s3, ath-cas, ath-mac und die Zählabfragen.

Blocked tool calls: none

Vorgeschlagene Tracker-Einträge (für den Lead): Beide Befunde ins Hygiene-Ledger, h, je Size S, `Files:` wie oben, `group:vbg-consent-doku`. Alternativ beide als Wortlautfragen an HG an Gate B, zusammen mit „Die“/„Diese“ aus backend 3.
