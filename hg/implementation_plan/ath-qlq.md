# Implementation Plan — ath-qlq

## Task
Endet die Sitzung, während eine Seite offen ist, sieht ein Eintrag aus wie gespeichert, obwohl nichts ankam. Künftig führt der Tipp zur Anmeldung, und dort steht, dass seit dem Ende der Sitzung nichts gespeichert wurde.

## Context
- HG 29.12. (Gate B ath-e3y): „als Nächstes“, Plan vor dem Bau zeigen.
- Ursache: Ohne Sitzung leitet `src/lib/supabase/middleware.ts` auch den Aufruf einer Server-Aktion mit 307 auf /login. Next 14.2.35 gibt der Seite dann `undefined` zurück (gemessen in ath-e3y an /expired; in `server-action-reducer.js` gelesen: ohne RSC-Antwort und ohne `x-action-redirect` wird mit leerem Ergebnis aufgelöst).
- `useActionResult` macht daraus `{ ok: true, message: "" }`. Bei `still` sieht niemand etwas.
- Betroffen sind auch Bauteile ohne diesen Hook. Formulare mit `useFormState` bekommen `undefined` als Zustand und zeigen nichts; andere lesen `res.ok` von `undefined` und werfen. Darum reicht der Hook allein nicht.
- Die Wächter in `lib/auth.ts` leiten innerhalb einer Aktion selbst auf /login oder /expired um; Next schickt dann `x-action-redirect`, und der Browser wechselt die Seite. Die Middleware soll ebenfalls zur Anmeldung führen. Anders als dort ist es ein harter Seitenwechsel (Planprüfung).
- Sicher ist nur: Diese Anfrage kam nie bei der Aktion an. Auch reine Leseaufrufe lösen den Wechsel aus, etwa das Überfahren eines Namens. „Die letzte Eingabe wurde nicht gespeichert“ wäre dann falsch (Planprüfung, Klasse a). Der Satz spricht darum nur über die Zeit seit dem Ende der Sitzung.
- `getClaims()` kann scheitern, obwohl die Sitzung gilt. Heute leitet die Middleware dann um. Mit Cookie soll sie die Aktion durchlassen wie bei der Frist; die Aktion prüft die Anmeldung selbst (Planprüfung, Klasse a).
- Ungespeicherter Text: Trainingsseiten behalten ihn als Entwurf. Andere Masken verlieren ihn beim Wechsel; heute geht er genauso verloren, nur ohne Hinweis. Auf Desktop und Android fragt der Browser auf einer Trainingsseite mit offenen Eingaben vorher nach.
- Weg in Next 14.2.35 auf Browser- und Serverseite gelesen und belegt. Vercel ist nicht belegbar, nur nach dem Update zu prüfen.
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
- `src/lib/supabase/middleware.ts`: `POST` mit `Next-Action` ohne Sitzung bekommt eine Antwort, die den Browser auf `/login` mit festem Grund führt. Form: kein 3xx, nicht `text/x-component`, Kopf `x-action-redirect` mit festem Text, nie aus der Anfrage gebaut. Die Prüfung steht innerhalb der heutigen Bedingung, also nach Frist, Einwilligung, Widerruf und Abmelden.
- Jedes löschende oder erneuerte Cookie geht mit, auch bei der 307 für Seiten. Deren Ziel verliert die Abfrage der alten Adresse, sonst erscheint ein falscher Abmelde-Hinweis.
- Fehler von `getClaims` mit Sitzungs-Cookie bei `Next-Action`: durchlassen.
- Seiten bekommen weiter 307, ebenso Formulare ohne JavaScript.
- `scripts/test-middleware-abmelden.mjs` oder ein eigenes Skript: jeder dieser Fälle, auch Einwilligung und Widerruf mit `Next-Action`. Rot, sobald die installierte Next-Fassung nicht 14.2.35 ist („Weg neu belegen“). Kaputte Fassungen: 307 für Aktionen, Umleitung mit Sitzung, Cookies vergessen, Prüfung vor der Einwilligung.
### Backend
- Reine Regel in `lib/`: Antwort einer Aktion → Meldung und Rückgabe. `null` oder `undefined` → „Ergebnis unbekannt. Bitte prüfen.“ und `ok: false`. `{ ok: true, message: "" }` bleibt der stille Erfolg. Mit Test und kaputter Fassung (alte Regel).
### Frontend
- `useActionResult` ruft diese Regel; bei leerer Antwort kein `onSuccess`, das Feld zeigt den gespeicherten Stand.
- Anmeldeseite: „Deine Sitzung war beendet. Seitdem wurde nichts gespeichert. Prüfe bitte deinen letzten Eintrag.“ Nur bei diesem Grund und nur ohne Anmelde-Cookie, wie der Hinweis aus ath-6h2.
- `FreigabenZuruecknehmen.tsx`, `ZyklusAktionen.tsx`: Nur der eigene Zustand „unbekannt“ entfällt. Bestätigt wird dort weiter nur mit Text.
- `AbsageZeile.tsx` zeigt nach einer leeren Antwort nicht „abgesagt“. Andere Bauteile, die vor der Antwort umschalten, mechanisch suchen.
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
  5. Handy, Startseite, Sitzung beenden, Absage antippen → was steht vor der Anmeldung da (Fehlerseite, „abgesagt“)? Absage danach unverändert.
  6. Desktop, Tageswert eines Athleten ändern, dasselbe.
  7. Desktop, Übersicht, Sitzung beenden, über einen Namen fahren → Anmeldung, der Satz stimmt auch hier.
  8. Desktop, Training mit ungespeicherter Eingabe, Sitzung beenden, speichern → Frage des Browsers; nach der Anmeldung ist der Entwurf da.
### Documentation
`ARCHITEKTUR.md` (Middleware, `useActionResult`), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Middleware:** Der Test am echten `updateSession` fängt falsche Antworten, nicht das Verhalten des Browsers.
- **Regel:** Ihr Test fängt die leere Antwort als Erfolg. Dass der Hook sie ruft, lesen critical und device.
- **Vercel:** ungeprüft. HG prüft es einmal nach dem großen Update; steht in `docs/grosses-update.md`.
- **Browser:** Nur device zeigt, dass Seite und Satz erscheinen. Safari bleibt ungeprüft, wenn kein iPhone dabei ist.

## Sequencing
Nach dem Merge von ath-6h2. storage → backend → frontend → critical (Diff) → device → docs bei `/team:close-task`.

## Acceptance criteria
- [ ] Nach dem Ende der Sitzung führt jede Aktion zur Anmeldung, und der Satz steht da.
- [ ] Keine Stelle zeigt eine leere Antwort als Erfolg.
- [ ] Der Satz stimmt auch, wenn der letzte Eintrag schon gespeichert war.
- [ ] Einwilligung und Widerruf ohne Anmeldung gehen wie vorher.
- [ ] Mit gültiger Sitzung ist alles wie vorher.
- [ ] `check.mjs`, `tsc`, `next build` grün.

## Gate A decisions
- HG 29.12.2026, Dialog: Satz „Mit Bitte zu prüfen (Recommended)“: „Deine Sitzung war beendet. Seitdem wurde nichts gespeichert. Prüfe bitte deinen letzten Eintrag.“
- HG 29.12.2026, Dialog „Gate A für ath-qlq freigeben?“: „Freigeben (Recommended)“, samt der genannten Folge für ungespeicherten Text und der Prüfung auf Vercel durch HG nach dem großen Update.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs` und `next build`, dazu die Prüfungen im Plan.
