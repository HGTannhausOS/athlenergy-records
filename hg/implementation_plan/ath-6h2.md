# Implementation Plan — ath-6h2

## Task
Ist der Anmeldedienst nicht erreichbar, bleibt das Anmelde-Cookie nach „Abmelden“ auf dem Gerät. Die Route soll das Gerät auch dann abmelden, und die Anmeldeseite sagt es in einem Satz.

## Context
- HG 28.12. (Dialog): „Ja, eigene Aufgabe (Recommended)“, das Gerät meldet auch ohne Server ab. Sprint `sprint-2912`, Spur B.
- `src/app/auth/signout/route.ts`: heute JSON 502 bei Fehler, Formular ohne JavaScript 303 auf `/login` ohne Hinweis. Wirft `signOut()` auf dem Formularweg, ist das ungefangen.
- auth-js 2.108.1 `_signOut`: Bei Netz- oder 5xx-Fehlern wird die Sitzung **nicht** entfernt; 401, 403 und 404 entfernen sie.
- `@supabase/ssr` 0.5.2 teilt große Cookies auf (`<name>.0`, `.1` …). Alle Teile müssen weg.
- `src/lib/supabase/middleware.ts`: läuft vor der Route und kann selbst ein erneuertes Cookie setzen; Frist 3 s. `/login` ohne Cookie leitet nicht um. Die Datei bleibt unverändert.
- `components/entwuerfe/ablauf.ts`: Nur `{ ok: true }` mit 2xx gilt als abgemeldet, dann löscht die Seite die Entwürfe. `ABMELDEN_FRIST_MS` 30 s.
- Bericht und Plan ath-a13: Reihenfolge Abmelden, dann Löschen, dann Anmeldeseite.
- Tests mit heutiger Erwartung 502: `test-entwurf-ablauf.mjs` (Abschnitt Route), `test-entwurf-verdrahtung.mjs` (R4).
- Ledger: N 102/60 · G 55/15. Ausnahme: Klasse a. Kein Hygiene-Eintrag nennt diese Dateien.
- **Grenze:** Die Sitzung auf dem Server bleibt bestehen; wer das Cookie vorher kopiert hat, kann es weiter benutzen. Ohne Netz zwischen Gerät und App bleibt es beim heutigen Satz.
- Critical 1 hat die Kette in Next 14.2.35 belegt: Die Route hängt ihr `Set-Cookie` hinter das der Middleware, bei gleichem Namen und `Path=/` ohne `Domain` gewinnt das Löschen. Das gilt lokal; auf Vercel ist die Reihenfolge ungeprüft.
- `signOut()` kann vor dem Scheitern selbst erneuern und neue Teile schreiben, die die Anfrage nicht mitbrachte.
- `route.ts` darf nur `POST` exportieren (zwei Tests verlangen es), und `test-zugang-gesperrt.mjs` stößt sich an jedem `.from(` darin.
- **Planprüfung critical 1 (concerns, 5 Befunde):** alle eingearbeitet, unten „c1-n“.
- Ein Satz, kein neues Layout: keine Varianten-Runde. Den Wortlaut hat HG bei Gate A gewählt.

## Overall goal
Erreicht „Abmelden“ die App, ist das Gerät danach abgemeldet, egal wie es dem Anmeldedienst geht, und niemand liest eine falsche Aussage darüber.

## Agent tasks
### Frontend
- `src/app/auth/signout/route.ts`:
  - `signOut()` mit Frist 5 s (Annahme: deutlich unter den 30 s der Seite). Fehler, Wurf und Frist sind derselbe Fall.
  - In diesem Fall löscht die Route alle Anmelde-Cookies mit der Regel des Backends. Die Namen nimmt sie erst beim Bauen der Antwort aus `cookies().getAll()` (c1-2): Darin stehen Anfrage, Middleware und eigene Schreibvorgänge.
  - Ein spätes Ende von `signOut()` nach der Frist darf nichts mehr setzen und keinen ungefangenen Fehler werfen.
  - Antwort JSON: 200 `{ ok: true, nurGeraet: true }`. Formular: 303 auf `/login?abgemeldet=geraet`. Erfolg wie heute.
  - Kommentar der Route und in `ablauf.ts`/`texte.ts` richtigstellen, wo er die 502 beschreibt.
- `components/entwuerfe/ablauf.ts`: bei `nurGeraet` nach dem Löschen auf `/login?abgemeldet=geraet`, sonst `/login`. `abmeldungGelungen` bleibt so streng wie heute.
- `src/app/login/page.tsx`: Steht `abgemeldet=geraet` in der Adresse, ein ruhiger Hinweis über dem Formular: „Auf diesem Gerät bist du abgemeldet. Der Anmeldedienst hat es nicht bestätigt: Auf anderen Geräten kannst du noch angemeldet sein.“ (Wortlaut: HG 29.12.) Nur dieser feste Wert, kein Text aus der Adresse. Er muss auch ohne JavaScript erscheinen: Server-Seite mit `searchParams` und Client-Formular, kein `useSearchParams` (c1-4).
- Tests: die 502-Erwartungen bewusst umstellen, im Bericht einzeln nennen. Neu: Fehler, Wurf, Hängen über die Frist, ein Cookie, mehrere Teile, fremdes Cookie bleibt, 401 bleibt normaler Erfolg. Dazu: Namen, die erst Middleware oder `signOut()` gesetzt haben, werden mitgelöscht. Kaputte Fassungen: Namen nur aus dem Kopf der Anfrage, Frist fehlt, `nurGeraet` ohne Löschen gemeldet.
### Backend
- Neues Modul `src/lib/auth/geraetAbmelden.ts` (rein, c1-3): aus einer Liste von Cookie-Namen und der Supabase-URL die zu löschenden Namen (`<Schlüssel>` und `<Schlüssel>.<n>`) samt Attributen (`Path=/`, keine `Domain`). Schlüssel wie supabase-js: `sb-<erster Teil des Hosts>-auth-token`. Auch `-code-verifier` und `-user`, fremde Cookies nie.
- Test in `scripts/test-geraet-abmelden.mjs`, darunter der Vergleich mit dem Namen, den das echte `@supabase/ssr` schreibt. Kaputte Fassungen: nur der erste Teil, Pfad fehlt, Präfix trifft fremde Cookies. Zeile für `ARCHITEKTUR.md` vorschlagen.
### Storage
not needed for this task
### Critical
Review depth: standard — Anmeldung und geteiltes Gerät, kleiner Diff.
Look at:
- `signout/route.ts` — jeder Weg außer dem Erfolg löscht alle Teile; nie `ok: true`, solange ein Anmelde-Cookie bleibt.
- Zusammenspiel mit der Middleware — ihr `Set-Cookie` überlebt das Löschen nicht.
- `ablauf.ts` — Entwürfe werden nur gelöscht, wenn das Gerät wirklich abgemeldet ist.
- `login/page.tsx` — der Hinweis erscheint nur nach diesem Fall und behauptet nichts Falsches, wenn jemand die Adresse von Hand öffnet oder neu lädt.
- Tests — jede Prüfung kann rot werden.
### Device check
Lanes: web, Port 3112.
Start data: Demo-Athlet mit einem ungespeicherten Training auf dem Gerät. Den Ausfall stellt der Lead her: App mit einer unerreichbaren Adresse des Anmeldedienstes, nicht durch Anhalten des gemeinsamen Stacks. Gleicher Host mit geschlossenem Port, denn ein anderer Hostname ändert den Cookie-Namen (c1-5). Die Seite muss vorher offen sein, weil dieselbe Adresse auch die Datenbank trägt. Wie die Sitzung dafür entsteht, prüft frontend und schreibt es in den Bericht.
Steps (web, iPhone-Ansicht):
  1. Angemeldet, Dienst erreichbar: abmelden → Anmeldeseite ohne Hinweis.
  2. Angemeldet, Dienst nicht erreichbar: abmelden, Frage bestätigen → Anmeldeseite mit Hinweis in höchstens rund 10 s.
  3. Dienst wieder erreichbar, `/` öffnen → Anmeldeseite, nicht die Startseite.
  4. Schritt 2 und 3 ohne JavaScript → dasselbe.
  5. Schritt 1 am iPad quer mit einem Betreuer → Anmeldeseite ohne Hinweis.
### Documentation
`ARCHITEKTUR.md` (Zeile 83, Abmelden), `docs/aenderungen.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Route:** Test an der echten Datei fängt fehlende Teile, falschen Pfad, fehlende Frist.
- **Middleware und Route zusammen:** Der Test fängt fehlende Namen. Dass Next die Kopfzeilen in der richtigen Reihenfolge schickt, ist nur gelesen: Der Ausfall im Browser stellt ein erneuertes Cookie nicht her (c1-1).
- **Seite:** Test des Ablaufs fängt Löschen ohne Abmeldung.
- **Offen:** Middleware erneuert und Abmelden scheitert danach, im Browser nicht gemessen; Reihenfolge auf Vercel; Safari am iPhone.

## Sequencing
backend → frontend → critical (Diff) → device → docs bei `/team:close-task`. Unabhängig von den anderen drei Aufgaben.

## Acceptance criteria
- [ ] Bei Fehler, Wurf oder Hängen des Anmeldedienstes ist nach „Abmelden“ kein Anmelde-Cookie mehr auf dem Gerät, mit und ohne JavaScript.
- [ ] Erholt sich der Dienst, ist niemand wieder angemeldet.
- [ ] Die Anmeldeseite sagt es nur in diesem Fall.
- [ ] Normales Abmelden, Rückfrage und Löschen der Entwürfe bleiben gleich.
- [ ] `node scripts/check.mjs`, `npx tsc --noEmit`, `npx next build` grün.

## Gate A decisions
- HG 29.12.2026, Dialog „Gate A für ath-jmw3, ath-6h2 und ath-9t7 freigeben?“: „Alle drei freigeben (Recommended)“, samt den sichtbaren Änderungen.
- Satz auf der Anmeldeseite: „Nicht bestätigt (Recommended)“ statt „Kurz“.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs` und `next build`, dazu die Prüfungen im Plan.

