# Implementation Plan — ath-qlq

## Task
Endet die Sitzung, während eine Seite offen ist, sieht ein Eintrag aus wie gespeichert, obwohl nichts ankam. Künftig führt der Tipp zur Anmeldung, und dort steht, dass die letzte Eingabe nicht gespeichert wurde.

## Context
- HG 29.12. (Gate B ath-e3y): „als Nächstes“, Plan vor dem Bau zeigen.
- Ursache: Ohne Sitzung leitet `src/lib/supabase/middleware.ts` auch den Aufruf einer Server-Aktion mit 307 auf /login. Next 14.2.35 gibt der Seite dann `undefined` zurück (gemessen in ath-e3y an /expired; in `server-action-reducer.js` gelesen: ohne RSC-Antwort und ohne `x-action-redirect` wird mit leerem Ergebnis aufgelöst).
- `useActionResult` macht daraus `{ ok: true, message: "" }`. Bei `still` sieht niemand etwas.
- Betroffen sind auch Bauteile ohne diesen Hook. Formulare mit `useFormState` bekommen `undefined` als Zustand und zeigen nichts; andere lesen `res.ok` von `undefined` und werfen. Darum reicht der Hook allein nicht.
- Die Wächter in `lib/auth.ts` leiten innerhalb einer Aktion selbst auf /login oder /expired um; Next schickt dann `x-action-redirect`, und der Browser wechselt die Seite. Die Middleware soll dasselbe tun.
- In diesem Fall ist sicher, dass nichts gespeichert wurde: Die Anfrage kam nie bei der Aktion an.
- Läuft nur die Frist zum Anmeldedienst ab, lässt die Middleware mit Cookie weiter durch. Das bleibt.
- `redirect()` in den Aktionsdateien selbst gibt es zweimal (`physio/actions.ts:29`, `hub/actions.ts:46`), beide aus Seiten-Formularen, nicht über den Hook.
- Seit ath-e3y und ath-jmw3 fangen `FreigabenZuruecknehmen.tsx` und `ZyklusAktionen.tsx` die leere Antwort selbst ab. Mit der Regel im Hook fällt das dort weg.
- `scripts/test-middleware-abmelden.mjs` lässt das echte `updateSession` laufen und kann erweitert werden.
- ath-6h2 ändert gerade die Anmeldeseite und `texte.ts`. Gebaut wird erst nach dessen Merge.
- Keine Migration. Ausnahme vom Ledger: Klasse a.

## Overall goal
Wer nach dem Ende der Sitzung etwas einträgt, erfährt sofort, dass es nicht gespeichert ist.

## Agent tasks
### Storage
- `src/lib/supabase/middleware.ts`: Ist es der Aufruf einer Server-Aktion (`Next-Action`) ohne Sitzung, antwortet die Middleware so, dass der Browser auf `/login` mit festem Grund wechselt, statt mit 307. Zuerst an Next 14.2.35 belegen, dass der Weg trägt; trägt er nicht, anhalten und fragen.
- Alles andere bleibt: normale Seiten 307, /login, Einwilligung, Abmelden, Frist mit Cookie. Gelöschte oder erneuerte Cookies gehen nicht verloren.
- Formulare ohne JavaScript schicken kein `Next-Action`; für sie bleibt 307.
- `scripts/test-middleware-abmelden.mjs` oder ein eigenes Skript: jeder dieser Fälle, dazu eine Prüfung, die bei einer neuen Next-Fassung ohne diesen Weg rot wird. Kaputte Fassungen: wieder 307 für Aktionen, Umleitung auch mit Sitzung.
### Frontend
- Anmeldeseite: fester Satz „Deine Sitzung war beendet. Die letzte Eingabe wurde nicht gespeichert.“, nur bei diesem Grund und nur ohne Anmelde-Cookie, wie der Hinweis aus ath-6h2.
- `useActionResult`: Eine leere Antwort ist nie ein Erfolg, sondern „Ergebnis unbekannt. Bitte prüfen.“; kein `onSuccess`, das Feld zeigt wieder den gespeicherten Stand.
- `FreigabenZuruecknehmen.tsx`, `ZyklusAktionen.tsx`: die eigene Behandlung der leeren Antwort entfernen, sichtbar gleiches Verhalten.
- Test für den Hook mit leerer Antwort, mit und ohne `still`.
### Backend
not needed for this task
### Critical
Review depth: standard — Anmeldeweg, den jede Aktion nimmt.
Look at:
- Middleware — kein Weg an der Anmeldung vorbei, keine Schleife, keine verlorenen Cookies, kein Ziel aus der Anfrage übernommen.
- Hook — jeder Aufrufer, bei dem eine leere Antwort bisher gewollt war.
- Zyklus-Bauteile — Absage, Hinweis und Kontowechsel wie nach ath-jmw3.
- Bauteile ohne den Hook — keines zeigt nach der leeren Antwort noch einen Erfolg oder eine Fehlerseite, bevor die Anmeldung erscheint.
### Device check
Lanes: web, Port 3119.
Start data: Demo-Athletin und Demo-Athletiktrainer; die Sitzung endet, indem die Auth-Cookies nach Namen gelöscht werden.
Steps:
  1. Handy, Zyklus-Seite, Sitzung beenden, Freigabe antippen → Anmeldung mit dem Satz; Freigabe unverändert.
  2. Handy, Körpermaße (Formular), Sitzung beenden, speichern → Anmeldung mit dem Satz; Werte unverändert.
  3. iPad quer, Plan-Editor, Sitzung beenden, Wert ändern → Anmeldung mit dem Satz; Plan unverändert.
  4. Wieder anmelden → Startseite ohne den Satz; derselbe Eintrag geht durch.
### Documentation
`ARCHITEKTUR.md` (Middleware, `useActionResult`), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Middleware:** Der Test am echten `updateSession` fängt falsche Antworten, nicht das Verhalten des Browsers.
- **Hook:** Sein Test fängt die leere Antwort als Erfolg.
- **Browser:** Nur device zeigt, dass Seite und Satz erscheinen. Safari bleibt ungeprüft, wenn kein iPhone dabei ist.

## Sequencing
Nach dem Merge von ath-6h2. storage → frontend → critical (Diff) → device → docs bei `/team:close-task`.

## Acceptance criteria
- [ ] Nach dem Ende der Sitzung führt jede Aktion zur Anmeldung, und der Satz steht da.
- [ ] Keine Stelle zeigt eine leere Antwort als Erfolg.
- [ ] Mit gültiger Sitzung ist alles wie vorher.
- [ ] `check.mjs`, `tsc`, `next build` grün.
