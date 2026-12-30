## Critical review — ath-t4kx
Reviewing: diff at c35946e (`git diff bb33dba..c35946e`), depth standard, round 2
Verdict: pass

Findings:
  - `src/lib/staff/aktivSchalten.ts:145` — Problem: **Die Gatewayseite kommt ungekürzt in die Meldung.** `versuche` gibt `messageOf(a.error.message)` weiter, und bei einem 504 ohne JSON ist `message` die ganze HTML-Seite (postgrest-js `:432`). `actionGuard` kürzt genau diesen Fall auf 200 Zeichen (`technik`, `MAX_TECHNIK`, `:153-158`: „eine Gatewayseite kommt ganz als `message`“). `aktivSchalten` kürzt nicht. Vorher stand dieselbe Seite in der Meldung „abgelehnt“, neu ist also nur der Zweig. Der Test schreibt aber jetzt die ungekürzte Seite als Erwartung fest (`GATEWAY_SEITE` in Teil B). · Trigger: 502/504 mit HTML-Seite beim Profil-UPDATE. Die Meldung zeigt dann die ganze Seite; eine Seite von Cloudflare hat einige KB (geschätzt, ungeprüft). · Fix: `technik` exportieren und in `versuche` auf den Text anwenden; die Erwartung im Test anpassen. · Owner: backend · Class: h — es geht nur um die Länge einer Fehlermeldung, kein Zustand ist falsch und keine Daten kommen zu jemandem · In diff: yes (Zeile 145 und Test), Ursache vor dem Diff

Class closed: yes. Die Achsen von Befund 1 bis 3 sind abgedeckt: Status, Satz beim Deaktivieren, Satz beim Aktivieren, Reihenfolge Mannschaft/Rolle und ein Aufrufer, der den Status verliert. Offen bleibt nur eine Laufzeitfrage, die keine Kontrolle im Code klären kann: ob GoTrue eine bestehende Sperre bei einer gescheiterten erneuten Sperre stehen lässt (siehe Evidence, Satz).

Evidence:
  - **Befund 1: geschlossen.** Ich habe die installierten Bibliotheken selbst gelesen, beide in Version 2.108.1 (`package.json`).
    - postgrest-js `dist/index.cjs`, `processResponse`:
      - `:380`: `status = res.status`.
      - Nicht ok und kein JSON: `:432` `error = { message: body }`, ohne `code`.
      - `:436-443`: Status und Fehler kommen in derselben Antwort zurück.
      - Netzfehler: `code: ""`, `status: 0` (`:356-367`).
    - Die Aufrufer geben den Builder unverändert zurück (`admin/players/actions.ts:399`, `hub/actions.ts:766`, `:895`). `await` liefert also die ganze Antwort mit `status`.
    - auth-js:
      - `updateUserById` (`GoTrueAdminApi.js:689-703`) gibt `{ data, error }` ohne Status zurück. `a.status` ist dort `undefined`, für den Anmeldedienst ändert sich also nichts.
      - 502/503/504/52x/530 werden zu `AuthRetryableFetchError` (`lib/fetch.js:38-40`), ein Netzfehler auch, mit Status 0 (`:122`).
    - **Kann eine echte Ablehnung jetzt als „offen“ gelten?** Nur bei einem Fehler **ohne** `code` mit Status 0/502/503/504/52x/530 (`actionGuard.ts:146-151`). PostgREST und Postgres antworten immer mit Code: SQLSTATE oder PGRST, auch bei 503/504. Das bleibt „abgelehnt“, Teil A prüft es mit PGRST002. Ohne Code bleibt nur eine Seite des Gateways. Ist das Gateway selbst vor Postgres gescheitert, wurde nichts geschrieben. Die Meldung sagt dann „unbekannt“, und aus Sicht der App stimmt das. Zu einer falschen Aussage führt es nicht.
    - **Kann ein „offen“ als Ablehnung gelten?** Nur bei Antworten ohne Code, deren Status nicht in der Liste steht. Beispiele: ein HTML-500 eines Proxys oder eine 2xx-Antwort mit einem Körper, der kein JSON ist. Ein UPDATE ohne `select` bekommt von PostgREST 204 und einen leeren Körper (`:386-387`), das ist kein Fehler. Beide Fälle verlangen einen Proxy, der sich anders verhält als der von Supabase. Ich kann das nicht prüfen und habe es nicht gemessen. Die Liste gehört `actionGuard` und liegt außerhalb dieses Diffs. Vorschlag: eine Notiz an ath-ksuk, kein eigener Befund.
    - Was der Fix verändert: Beim Aktivieren mit 504 kommt jetzt „Ergebnis unbekannt: Die Anmeldung ist wieder gesperrt …“ statt „Nicht gespeichert … wieder wie vorher“. Das ist richtiger, und den Zweig gab es schon (`:196-200`).
  - **Befund 2: geschlossen.** `mitNachsatz` hängt den Satz nur bei `!aktiv` an, und nur in den beiden Zweigen von Schritt 1 (`:160`, `:165`, `:170`). In keinem anderen Zweig steht er.
    - **„War die Anmeldung schon gesperrt, bleibt sie es.“ stimmt in jedem dieser Fälle:**
      - Abgelehnt: Die Anfrage setzt nur `ban_duration: "876000h"`. `sperre:frei` kommt beim Deaktivieren in keinem Zweig vor (Runde 1, und G16 steht).
      - Offen: Kam die Anfrage an, ist die Person danach gesperrt. Kam sie nicht an, bleibt der alte Stand.
      - Erster Versuch an einem aktiven Konto: Die Anmeldung war nicht gesperrt. Der Satz ist bedingt und bleibt darum wahr.
      - Konto ohne Auth-Nutzer (GoTrue 404): Der Satz ist ebenfalls wahr, denn ohne Auth-Nutzer gibt es keine Anmeldung.
    - Annahme, nicht geprüft (kein Stack): Eine gescheiterte PUT-Anfrage an GoTrue nimmt eine bestehende Sperre nicht zurück.
    - Nicht abgedeckt, und das ist Absicht: Jemand anderes aktiviert dasselbe Konto gleichzeitig. Der Satz spricht nur über diese Anfrage.
    - `satz()` setzt vor den Satz einen Punkt. Ein leerer Text wird über `messageOf` zu „Unbekannter Fehler.“ (`actionGuard.ts:53`), es entsteht also kein „: .“.
  - **Befund 3: geschlossen für `setPlayerActiveAsAT`** (`hub/actions.ts:877-883`).
    - Ohne Profil, ohne `team_id`, fremde Mannschaft: „Keine Berechtigung.“. „Kein Athlet.“ kommt nur bei einem Konto der eigenen Mannschaft.
    - `ownsTeam` (`:66-78`) verwirft einen Lesefehler und gibt `false` zurück. Die Prüfung schlägt also geschlossen fehl, und das war schon vorher so.
    - Für die Oberfläche ändert sich nichts: Die Listen laden nur Athleten der eigenen Mannschaft (Runde 1).
    - Was übrig bleibt: Nur wenn `team_id` gesetzt ist, läuft eine zusätzliche Abfrage. „Keine Mannschaft“ und „fremde Mannschaft“ ließen sich also höchstens an der Laufzeit unterscheiden. Dafür braucht es die UUID, und `deletePlayerAsAT` verrät mehr (ath-m2to). Kein Befund.
  - **Kontrollen G19–G23** (Test-Diff ganz gelesen). Die Gegenproben laufen bei jedem Lauf mit. Sie prüfen, ob die Stelle genau einmal vorkommt, und das Rot an der **genannten** Prüfung (`rot.includes(l)`, `:743-755`).
    - **G20** nimmt den Status weg. Rot erwartet an den Prüfungen „Gateway 504“ in Teil B, also an den echten Aktionen. Teil B liefert über `{ antwort }` die ganze Antwort mit Status (`:337`). Ließe ein Aufrufer den Status fallen, etwa mit `({ error }) => ({ error })`, würde Teil B an allen vier Fällen beim Deaktivieren und allen drei beim Aktivieren rot. Damit ist auch „halb umgestellt“ abgedeckt.
    - **G21 und G22** vergleichen den Wortlaut, im ersten und im zweiten Versuch und für beide Richtungen.
    - **G23** setzt die Rolle wieder vor die Mannschaft und wird rot an „fremde Mannschaft: gleiche Antwort“.
    - **G19** nimmt nur die Rollenzeile heraus. Dann kommt der Trainer der eigenen Mannschaft durch, und es wird geschrieben.
    - Die Bedingung „mit Code bleibt abgelehnt“ prüft Teil A (PGRST002), nicht eine Gegenprobe. Die Logik dafür steht in `actionGuard` und hat sich nicht geändert.
  - **Läufe:**
    - `node scripts/check.mjs aktiv` → „GRUEN – tsc und 1 Testskripte (22.6 s)“. Weil die Gegenproben in jedem Lauf mitlaufen, sind G19–G23 damit an ihren genannten Stellen rot.
    - `git status --untracked-files=all --short` danach: leer.

Not checked:
  - Ob Supabase-Gateways eine Seite mit `code` liefern. Gemessen habe ich nichts: kein Netz, keine Datenbank.
  - Wie GoTrue eine erneute oder gescheiterte Sperre auf einem gesperrten Konto behandelt (kein Stack).
  - Das Bild der längeren Meldungen.
  - Der volle `check.mjs`-Lauf und `next build`: Laut Brief sind beide an diesem Stand grün.
  - Ladezeit und Statistik: Keine Seite, keine Abfrage und keine Kennzahl wurden geändert.

Blocked tool calls: none

Vorschlag für Beads (Lead):
  - Den Befund oben als h-Fund erfassen, Size S, oder in dieser Aufgabe als kleinen Pass beheben, weil er im Diff liegt.
  - Eine Notiz an ath-ksuk: „Status ohne Code außerhalb der Liste (HTML-500 eines Proxys, 2xx ohne JSON) zählt als abgelehnt; nicht gemessen“.
  - Die Befunde 1, 2 und 3 aus Runde 1 können als `fixed → ath-t4kx` gelten. Befund 1 betrifft nur `aktivSchalten`, die anderen Stellen bleiben bei ath-ksuk.
