## Critical review — ath-e3y
Reviewing: diff `835047a...249495b` at 249495bbc23dd8a63ae4c4eff394fff208c39cb1 (Korrekturen zu critical Diff 3, Befunde 1–4), depth deep, Runde 2 dieser Änderung
Verdict: pass
Findings: none
Class closed: yes. Befund 1 (Daten schlagen die Marke) und Befund 2 (Konto der Seite) sind auf beiden Knöpfen zu, Befund 3 und 4 auch. Offen ist keine Achse. Zwei Grenzen sind benannt (unten, Punkt 3 und Punkt 5), es sind keine Befunde.
Evidence:
  - Punkt 1, Befunde 1 und 2 auf jedem Weg:
    - Gezeichnet wird nur noch über `zu` (`FreigabenZuruecknehmen.tsx:344` Zyklus-Zeile, `:378` VBG, `:207` `zeigVbg`). `zurueck` hat keinen Leser mehr.
    - Beide Knöpfe gehen durch dasselbe `zuruecknehmen` (`:360-362`, `:389`). `konto` ist das `kontoId` des Zeichnens, dessen Zeilen der Knopf zeigt: Zeilen und Kennung wechseln im selben Zeichnen (`:179-191`). Ein alter Knopf, der noch im DOM steht, schickt das alte Konto und bekommt die Absage.
    - Aktionen (`actions.ts:101-109`, `:132-135`): `playerId` kommt allein aus `kennungAusSitzung()`. `kontoId` steht nur in `geladenFuer !== playerId`, und das vor `createAdminClient()`. Weitere Exporte gibt es nicht (Test „genau zwei Exporte“, `:432`). Der Lader setzt `kontoId: playerId` (`zuruecknehmenServer.ts:77`), die Seite bekommt es über `freigabenZumZuruecknehmen` aus der Sitzung (`:85-93`). Die Kennung der Seite wird also nie zur Quelle dafür, wessen Zeilen gelöscht werden.
    - Aufrufer mit `git grep`: nur das Bauteil und die Probe `scripts/sicherheit/zuruecknehmen.mjs:497-518`. Die Probe ist bekannt, sie wird im storage-Durchgang angepasst.
    - Eine Absage enthält keinen Namen. Kein Antworttext der Aktionen nennt eine Person (`actions.ts:49-50`, `:68-78`, `:112-139`).
  - Punkt 2, Kontowechsel ohne `key`:
    - Keine Schleife. Jeder Zustand, der beim Zeichnen gesetzt wird, macht seine eigene Bedingung im nächsten Zeichnen falsch: `vorKonto`, `vorProps`/`angezeigt`, `gesehen`, `fokus` → null. `zu` und `schluessel` hängen danach nur am Zustand, nicht an neuen Objekten.
    - Nichts vom ersten Konto bleibt stehen:
      - Marken: `zu = new Set()`.
      - Zeilen, Namen und Rollen: `sichtbar = personen` (das neue Konto). Die Refs der alten Zeilen löschen sich über `merke(...)(null)`.
      - Was übrig bleibt, sind `angesagt`, die Hook-Meldung und `unbekannt`. Sie tragen keinen Namen. Praktisch steht dort die Absage des Tippens, das den Wechsel ausgelöst hat: `run` leert die Meldung bei jedem Start, `angesagt` wird bei jedem Start auf "" gesetzt.
    - Reihenfolge nachgelesen (Next 14.2.35, `server-action-reducer.js:105-175`): Ergebnis und Daten kommen in derselben Antwort, und `resolve(actionResult)` läuft vor dem Übergang. Die Fortsetzung nach `await run` sieht also noch Konto A. Sie nimmt den Zweig `!res.ok` und setzt `fokusAuf(A-Schlüssel)`. Danach zeichnet der Übergang Konto B: `setFokus(null)`, `zumTitel` → Fokus auf `h2`. Das hat frontend-4 an der echten Seite auch so gesehen.
    - Der Zweig `kontoJetzt` (`:255-258`) greift nur, wenn die Daten von B vor der Antwort gezeichnet wurden. Das kommt praktisch nicht vor. Nur Absicherung, ungeprüft (frontend sagt das selbst).
    - Nicht dauerhaft gesperrt:
      - `sperren()` beim Wechsel startet die 700-ms-Frist (`:209-216`).
      - Gibt der `kontoJetzt`-Zweig `gesperrt` zu früh frei, sind die Knöpfe über `nachlauf` schon deaktiviert gezeichnet.
      - Selbst ein durchgekommenes Tippen auf einen alten Knopf schickt das alte Konto, und der Server sagt ab. Das Bauteil ist hier nur Darstellung. Die Sperre gegen das falsche Konto ist der Vergleich auf dem Server.
  - Punkt 3, alte Daten nach bestätigter Rücknahme:
    - Im normalen Gebrauch nicht möglich. Die Props ändern sich nur über den Router, und dessen Warteschlange arbeitet `ACTION_REFRESH` und `ACTION_SERVER_ACTION` nacheinander ab (`action-queue.js:111-143`). Der Abruf der Server-Aktion startet erst im Reducer (`server-action-reducer.js:105`).
    - Ein `router.refresh()` aus einem früheren Misserfolg ist also fertig angewandt, bevor die nächste Rücknahme überhaupt abgeschickt wird.
    - Die eigene Antwort wird nach dem Löschen gerendert (`revalidatePath` in `danach`).
    - Zur Reihenfolge innerhalb einer Antwort: Die dringenden Updates der Fortsetzung (`setLaeuft(null)`, `setZurueck(+X)`) werden vor dem Übergang gezeichnet. Danach findet der Filter `:195-201` X nicht in den neuen Daten, und X bleibt markiert.
    - Wieder zum Knopf wird X nur, wenn X tatsächlich neu erteilt wurde (anderes Gerät). Das ist die gewollte Richtung.
    - Grenze: Das gilt für den Router von Next 14.2.35. Bei einem Next-Update gehört diese Annahme wieder geprüft.
  - Punkt 4, Sperre und Fokus:
    - `neuVorGesehenem` (`:298-300`) sperrt genau dann, wenn ein neuer Schlüssel vor einem schon gesehenen steht. Nur Anhängen am Ende sperrt nicht.
    - Eine reine Umordnung ohne neuen oder weggefallenen Schlüssel sperrt nicht. Die gibt es nicht: Personen sind nach `staffId` geordnet, Kategorien nach `FREIGABE_KATEGORIEN`.
    - Fokus: `fokus.key` ist nicht mehr in `schluessel` → `zumTitel`. Der Effekt holt den Fokus nur von `<body>` (`:229-233`), wer auf „Abmelden“ gewechselt ist, bleibt dort. `h2` hat wieder `tabIndex={-1}` und `ref`.
    - Frontend hat beide Regeln an der echten Seite gegengeprobt, frontend-4: Gegenproben rot, heil grün.
  - Punkt 5, `scripts/test-zuruecknehmen.mjs`:
    - Die Gegenproben verlangen, dass jede genannte Prüfung rot wird (`:788`), und die Stelle genau einmal im Text steht (`:777`).
    - Nachgelesen, dass jede am richtigen Grund rot wird:
      - G17/G18: Ohne Vergleich löscht der Dienstzugang die Zeile der Sitzung → Antwort „zurückgenommen“ statt Absage, und „beide unverändert“ wird rot.
      - G19/G20: `!= null &&` lässt `undefined`/`null` durch → „Wert fehlt“/„Wert null“ rot. „Wert leer“ bleibt dort richtigerweise grün.
      - G21/G22: verkehrter Vergleich → „gleiches Konto“ rot.
      - G23: Kennung aus dem Vergleichswert → die Zeile von ANDERE wird gelöscht.
      - G24: Der Laderfall liest für ANDERE bei Sitzung SIE. Ein Lader, der die Sitzung oder eine Personenkennung meldet, wird rot.
    - Die Fälle „Wert mit Leerzeichen“ und „Wert kein String“ decken den strikten Vergleich ab.
    - Grenze, ohne Befund:
      - G4 (Kennung aus der Eingabe) wird seit diesem Diff über die Absage rot und nicht mehr über die gelöschte Zeile. Der Test schickt `kontoId` SIE und `playerId` ANDERE. Die Mutation fängt das trotzdem.
      - „alte Aufrufform“ (`:565-569`) wird von der Eingabeprüfung abgelehnt, nicht vom Vergleich. Der Text behauptet nichts anderes.
      - G23 gibt es nur für die Zyklus-Aktion. Die gleiche Prüfung für VBG steht in der Schleife E2.
  - Nichts gefahren: kein `check.mjs`, keine Mutation, nichts gegen den Stack (kein Befund zu bestätigen; den vollen Lauf fährt der Lead). Repo unberührt: `git status --short --untracked-files=all` → leer, HEAD 249495bbc23dd8a63ae4c4eff394fff208c39cb1.
Not checked:
  - Bildschirmleser, Safari, echtes iPhone. Ob Fokus auf `h2` und Live-Region beim Kontowechsel doppelt klingen, kann nur device klären.
  - Darstellung der Absage unter der Überschrift des neuen Kontos (frontend-4, Questions raised). Das entscheidet der Lead.
  - Verworfene Übergangs-Renderings, bei denen `sperren()` die Ref beim Zeichnen setzt: Das Muster gab es schon vor dem Diff, nicht erzwungen.
  - Die Probe `scripts/sicherheit/zuruecknehmen.mjs` (paralleler storage-Durchgang). Die Zyklus-Seite (ath-jmw3).
Blocked tool calls: none
