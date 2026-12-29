# Report — ath-qlq

## Task: ath-qlq
Bead: ath-qlq · Branch: folgt nach dem Merge von ath-6h2 (Gate A 29.12.)
Plan: hg/implementation_plan/ath-qlq.md — Nach dem Ende der Sitzung führt jede Aktion zur Anmeldung, statt wie gespeichert auszusehen. Review depth: standard.

### Dispatched
- critical 1 (Plan): dispatch ctx_21361ea96bdf · worktree ath-za8o-plan-r1 → concerns, 2 a und 6 h im Plan, 2 h außerhalb; alle eingearbeitet

### Cross-agent adjustments
- none

### Blocked tool calls
- critical 1 (Plan): none → Audit-Log gelesen (42d78e5d): keine Ablehnung, kein secret_hits

### Review
Plan r1: concerns. Geändert: Der Satz spricht nur über die Zeit seit dem Ende der Sitzung (a); ein Fehler von `getClaims` mit Cookie lässt die Aktion durch (a); Form der Antwort festgelegt; reine Regel mit Test statt Hook-Test; Zyklus-Bauteile genauer; vier Geräteschritte mehr; Vercel als ungeprüft benannt. Die zwei Nebenbefunde zur 307 (Abfrage der alten Adresse, verworfene Cookies) sind aufgenommen, dieselben Zeilen.

### Findings routed
- none

### Autopilot decisions
not under autopilot

### CI

### Documentation

### Specialist reports

## Critical review — ath-qlq
Reviewing: plan at 3d33d0f (Anmeldeseite aus ath-6h2 gelesen an b9f1733), depth standard, round 1
Verdict: concerns

Kurzantworten auf die Fragen des Briefs:
- **Trägt `x-action-redirect` von der Middleware bis zum Seitenwechsel?** Unter `next dev` und `next start`: ja, gelesen auf beiden Seiten (Belege unten). Drei Bedingungen, die der Plan nicht nennt (Befund 1): kein 3xx, kein `text/x-component`, fester Wert. Zwei Dinge lassen sich durch Lesen nicht belegen: der Weg auf Vercel und ob zwischen der leeren Antwort und dem Seitenwechsel eine Fehlerseite erscheint (Befund 8).
- **Ein Aufrufer, für den die leere Antwort heute ein gewollter Erfolg ist?** Keiner. Die einzigen `redirect()` in Aktionsdateien (`hub/actions.ts:46`, `physio/actions.ts:29`) hängen an `<form action>` in Server-Seiten (`hub/verein-waehlen/page.tsx:33`, `physio/page.tsx:51,97`), ohne den Hook. Sonst kommt `undefined` nur aus den Wächtern in `lib/auth.ts` (Rolle, Einwilligung, Passwort, Spitzname, gesperrt), und dann wurde nichts gespeichert. `run` verlangt im Typ `T extends { ok; message }`; ein Aufrufer, der absichtlich `undefined` liefert, bräuchte einen Cast. Die 33 Hook-Dateien habe ich nicht einzeln darauf gelesen.
- **Stimmt „Die letzte Eingabe wurde nicht gespeichert“ immer?** Nein. Die Middleware weiß nicht, ob eine Aktion schreibt. Der Satz erscheint auch nach Aktionen ohne jede Eingabe (Befund 2).
- **Getippter Text:** Nur die Trainingsseiten haben Entwürfe, und die überstehen den Wechsel. Jede andere Eingabemaske verliert, was nicht gespeichert ist; auf einer Trainingsseite mit ungespeicherter Eingabe fragt der Browser beim Verlassen nach (Befund 4).
- **Geht es einfacher?** Nein, nicht für alle Aufrufer. Nur der Hook ließe gut 60 Aufrufer ohne Hook bei `undefined`. Ein Ergebnisobjekt, das die Middleware im RSC-Format selbst baut, hinge am internen Format von Flight und wäre noch empfindlicher. Der Weg des Plans ist der einfachste, der jeden Aufrufer erreicht.

Findings:
  - src/lib/supabase/middleware.ts:107-111 (geplante Antwort) — Problem: Der Plan sagt nur „so antworten, dass der Browser wechselt“. Der Weg trägt nur bei dieser Form der Antwort:
    (a) Der Status ist kein 3xx, denn `fetch("")` folgt einem 3xx selbst (`server-action-reducer.js:33`), und gelesen würde dann der Kopf der Antwort von /login.
    (b) Kein `content-type: text/x-component`, sonst läuft `createFromFetch` über einen leeren Körper (`:66-68`). Ohne diesen Typ landet die Antwort im Zweig ohne Flight-Daten (`:89-92` → `:114-119` → `handleExternalUrl`).
    (c) Der Wert ist ein fester Text `/login?<param>=<fest>`, nicht aus `request.nextUrl.clone()` gebaut. `clone()` nimmt die Abfrage der Seite mit; so steht es heute schon in Zeile 108-110.
    (d) Die Bedingung ist `POST` und `Next-Action`, wie Nexts `isFetchAction` (`server-action-request-meta.js:39`).
    (e) Die Prüfung steht hinter der Frist-Ausnahme (Zeile 86) und innerhalb der bestehenden Bedingung von Zeile 107. Die Einwilligungsseiten rufen Aktionen ohne Anmeldung (`ConsentForm.tsx:4` `grantConsent`, ebenso der Widerruf), und eine Prüfung davor bräche sie (Art. 7 Abs. 3).
    (f) Jedes `Set-Cookie` von `supabaseResponse` wird übernommen (Grund: Befund 3).
    · Trigger: Die storage-Rolle wählt eine 303, setzt den RSC-Typ oder baut den Wert aus `nextUrl` · Fix: (a) bis (f) in den Storage-Abschnitt schreiben, dazu je Punkt einen Fall im Testskript, auch POST mit `Next-Action` auf `/einwilligung/x` und `/widerruf/x` ohne Sitzung → durch · Owner: lead (Plan), storage · Class: h — Präzisierung, heute nicht erreichbar; ein falscher Bau wäre a (Einwilligung bricht) · In diff: yes (geplant)
  - Satz auf der Anmeldeseite (Plan Frontend 1) — Problem: Der Satz behauptet etwas über „die letzte Eingabe“. Die Middleware leitet aber jede Aktion um, auch solche, die nichts schreiben und vom Nutzer nicht ausgelöst wurden:
    - `BriefingProvider.tsx:203-204` ruft die Aktion `getPlayerBriefing` beim **Überfahren** und beim **Fokus** eines Namens (Übersicht, Cockpit, GPS-Triage, Heatmap);
    - `MonitoringNav.tsx:148-152` ruft `getEnabledMethods` beim Einhängen und beim Teamwechsel;
    - dazu Lese-Aktionen für PDF und Berichte (`ReportPdfButton`, `PdfExportButton`, `DiagnosticReportButton`).
    · Trigger: Ein Trainer speichert einen Wert, die Sitzung endet, er fährt mit der Maus über einen Namen. Dann steht da „Die letzte Eingabe wurde nicht gespeichert“, obwohl sie gespeichert ist, und er trägt sie womöglich ein zweites Mal ein (Satz 2: ein Ersatzwert sieht aus wie ein Ergebnis) · Fix: ein Wortlaut, der in jedem Fall stimmt. Wahr ist genau: Seit dem Ende der Sitzung ist nichts angekommen. Etwa „Deine Sitzung war beendet. Seitdem wurde nichts gespeichert – prüfe nach der Anmeldung deinen letzten Eintrag.“ Den Wortlaut entscheidet HG · Owner: lead/HG, frontend · Class: a — sobald gebaut, erreicht jeder Betreuer den falschen Satz mit einer Mausbewegung · In diff: yes (geplant)
  - src/lib/supabase/middleware.ts:75-86 mit login/page.tsx (b9f1733) `ohneAnmeldeCookie` — Problem: Ob der Satz im echten Fall erscheint, hängt an zwei Dingen, die der Plan nicht prüfen lässt.
    (1) Wenn auth-js die Sitzung beim Erneuern entfernt (500, 429, Antwort ohne JSON; `test-middleware-abmelden.mjs:10-12`), landen die löschenden Cookies auf `supabaseResponse`. Trägt die Antwort auf die Aktion sie nicht, schickt der Browser das Cookie beim GET /login noch mit. Der Name steht dann auch mit leerem Wert in `cookies().getAll()`, weil `setAll` in Zeile 47-49 die Anfrage-Cookies überschreibt. `zuLoeschendeCookies` vergleicht nur Namen, also erscheint kein Satz. Der geplante Gerätetest löscht Cookies nach Namen und durchläuft diesen Weg nie.
    (2) Liefert `getClaims()` einen Fehler, ohne die Sitzung zu entfernen, ist `claims` nicht null; `user` ist null, und die Middleware leitet um, obwohl die Sitzung gültig ist. Das passiert, wenn `fetchJwk` auf einer frischen Instanz scheitert (`GoTrueClient.js:5109`, Wurf → `{data:null,error}`); ohne Signaturschlüssel prüft `getUser` übers Netz (`:5111-5115`). Die Seite wechselt auf /login, das Cookie ist da, also kein Satz. Antwortet der Dienst beim GET /login wieder, leitet die Middleware nach `/` weiter (Zeile 114-117). Der Athlet steht auf der Startseite, nichts ist gespeichert, kein Satz erklärt es, und die Eingabe ist weg. Das ist der Fehler, den die Aufgabe beheben soll, nur anders verpackt. Wie oft `fetchJwk` scheitert und welchen Schlüsseltyp das echte Projekt nutzt: Vermutung, ich kann es nicht prüfen. HG sieht es im Supabase-Dashboard unter JWT Signing Keys.
    · Trigger: (1) jedes echte Sitzungsende über einen Fehler beim Erneuern; (2) ein Fehler beim Holen der JWKS mit gültiger Sitzung · Fix: (1) Im Testskript für den Fall `refreshFehlerEntfernt` plus `Next-Action` prüfen: Antwort mit dem Kopf **und** löschendem `Set-Cookie` (`Max-Age=0`). Gegenprobe: Antwort ohne die Cookies → rot. (2) Bei `Next-Action` einen Fehler von `getClaims` mit Sitzungs-Cookie behandeln wie die Frist (Zeile 86: durchlassen). Die Aktion prüft die Anmeldung selbst (`lib/auth`). Dazu ein Testfall · Owner: storage · Class: a — (2) erreicht nach dem Bau jeder angemeldete Nutzer bei diesem Fehler, und heute endet derselbe Fall still als Erfolg · In diff: yes (geplant)
  - Plan Storage/Frontend; TrainingDayView.tsx:1870-1882, app-router.js:396-408 — Problem: Der Wechsel ist ein **harter** Seitenwechsel (`location.assign`). Nexts eigene Umleitung aus einer Aktion schickt dagegen Flight-Daten mit und wechselt weich (`action-handler.js:166-210`). Der Plan nennt keine Folgen; „dasselbe wie die Wächter“ (Context Satz 5) stimmt so nicht.
    - Trainingsseiten: Die Entwürfe überstehen den Wechsel. Der Entwurf-Effekt schreibt bei jeder Änderung sofort (`TrainingDayView.tsx:1600`), und das Aufräumen auf /login löscht nur, was älter als 7 Tage ist (`Waechter.tsx:30-35`, `ablauf.ts:164-171`). Verloren gehen nur Satz-Entwürfe im geöffneten Blatt (`entwuerfe.current`, `:1270`, nur im Speicher). Ist die Seite `dirty`, zeigt der Browser auf Desktop und Android vorher die Frage „Seite verlassen?“; iOS-Safari zeigt sie nicht. Nach „Bleiben“ ist `pendingMpaPath` gesetzt, jede weitere Aktion wechselt nicht mehr (`app-router.js:398`), und Speichern meldet nur noch „Speichern fehlgeschlagen (Verbindungsproblem?)“ (`:2138-2144`).
    - Alle anderen Masken haben keine Entwürfe (localStorage nur für Einstellungen: `WeekSheet`, `ImportSeite`). Plan-Editor, Akte und Verletzung, `ReportNote`, `TageswertModal`, `IntakeWizard` und `AnamnesisPanel` verlieren ungespeicherten Text. Neu verloren geht nichts: Heute geht derselbe Text still verloren, weil der Erfolg nur vorgetäuscht ist.
    · Trigger: lange Physio-Notiz, Sitzung abgelaufen, Speichern · Fix: als sichtbare Folge in den Plan schreiben, nach der Regel „Ändert sich etwas Sichtbares → vorher ansagen“. Im Gerätetest: ein Schritt auf dem Desktop mit ungespeicherter Eingabe in der Trainingsseite (Frage „Seite verlassen?“, Entwurf nach erneuter Anmeldung wieder da) · Owner: lead · Class: h — gegenüber heute geht nichts zusätzlich verloren; die Folge muss nur genannt werden · In diff: yes (geplant)
  - Plan Frontend 4 „Test für den Hook“ — Problem: `useActionResult` ist ein React-Hook. Die Testskripte kompilieren kein JSX und rendern keinen Hook (`scripts/` hat keinen Test, der `useActionResult` nennt). Ohne Angabe, wie getestet wird, bleibt nur ein Textvergleich, und der kann nicht scheitern (Familie Prüfwerkzeug ohne Zähne) · Trigger: Die frontend-Rolle prüft per grep, ob `res == null` im Quelltext steht · Fix: Die Entscheidung „Antwort → Meldung und Rückgabe“ (leer, `still`, Hinweis) wird eine reine Funktion in `lib/` mit Testskript, und der Hook ruft sie. Dann braucht der Plan backend (`lib/` gehört backend), nicht „Backend not needed“. Gegenprobe: alte Regel `{ ok: true }` → rot · Owner: lead (Plan), backend und frontend · Class: h — Stärke eines Prüfwerkzeugs · In diff: yes (geplant)
  - Plan Storage 4 „Prüfung, die bei einer neuen Next-Fassung rot wird“ — Problem: Ein Test am echten `updateSession` sieht nur die Antwort der Middleware. Ob Next den Kopf durchreicht (`resolve-routes.js:380-405, 460-467`) und der Browser wechselt (`server-action-reducer.js:114-119`), sieht er nicht. Der Plan nennt kein Werkzeug, das scheitern kann. Vercel führt die Middleware außerhalb von `router-server` aus; dieser Weg ist hier nicht gelesen und nicht lesbar · Trigger: Update auf Next 14.2.x+1 oder 15, Test bleibt grün · Fix: (1) Der Test ist rot, sobald die installierte Next-Fassung nicht 14.2.35 ist (`node_modules/next/package.json`), mit dem Satz „Weg neu belegen“. (2) Unter „Controls per layer“: Vercel ungeprüft. Nach dem großen Update prüft HG einmal in Produktion: Sitzung beenden, tippen → Anmeldung mit Satz. Gehört in `docs/grosses-update.md` · Owner: lead, storage · Class: h — Prüfwerkzeug; die Lücke bei Vercel steht bisher nirgends · In diff: yes (geplant)
  - useActionResult.ts:122, actionGuard.ts:113, ZyklusAktionen.tsx:198, FreigabenZuruecknehmen.tsx:260 — Problem: „Eine leere Antwort ist nie ein Erfolg“ ist mehrdeutig.
    - Gemeint ist `res == null`. `STILL = { ok: true, message: "" }` ist der normale Erfolg von gut 50 früheren `void`-Aktionen und muss Erfolg bleiben.
    - Die Zyklus-Bauteile bestätigen zusätzlich nur `ok` **mit** Text (ath-jmw3). Diese Regel ist eine andere als die leere Antwort; „die eigene Behandlung entfernen“ darf sie nicht mitnehmen.
    - Der Plan sagt nicht, was `run` bei leerer Antwort zurückgibt. Aufrufer wie `PlanList.tsx:199` lesen `r.ok`.
    · Trigger: Die frontend-Rolle macht aus „leer“ `message === ""` (bricht jeden stillen Erfolg) oder streicht Zeile 198 und 260 ganz · Fix: in den Plan schreiben: `res == null` → `setMsg(ERGEBNIS_UNBEKANNT)`, Rückgabe `{ ok: false, message: ERGEBNIS_UNBEKANNT }`. In den Zyklus-Bauteilen fällt nur der doppelte Zustand `unbekannt` mit seiner Zeile weg; „bestätigt nur mit Text“ bleibt. Kein Aufrufer wertet `Ausgang` `"unbekannt"` gesondert aus (`CycleSettings.tsx:63,67`, `CycleAccessManager.tsx:80,86`, `CycleVbgConsent.tsx:45-46`), der Wert kann also entfallen · Owner: lead, frontend · Class: h — Klarheit; falsch gebaut würde es a · In diff: yes (geplant)
  - Zwischen leerer Antwort und Seitenwechsel — Problem: Next löst das Versprechen **vor** dem Wechsel mit `undefined` auf (`server-action-reducer.js:115` hart, `:174` weich). Bis /login geladen ist, steht die alte Seite. Was dort erscheint:
    - nach dem Plan bei jedem Hook-Aufrufer „Ergebnis unbekannt. Bitte prüfen.“;
    - auf der Trainingsseite „Speichern fehlgeschlagen (Verbindungsproblem?)“ (TypeError → `catch`, `:2138`);
    - in `AbsageZeile.tsx:21` der optimistisch umgeschaltete Zustand „abgesagt“, also ein Erfolg;
    - ein TypeError in `useTransition`-async bei `AbsageZeile.tsx:24-26`, `FriendsManager.tsx:34-37`, `ReportNote.tsx:83-86`, `TageswertModal.tsx:94-96`. React wirft ihn beim nächsten Zeichnen in die Fehlergrenze (`react-dom.development.js:12752`, `chainThenableValue` `:8145-8158`; gelesen in der Entwicklungsfassung).
    Ob die Fehlerseite (`app/training/error.tsx`, `app/error.tsx`) sichtbar wird, hängt daran, ob React diesen Übergang mit dem Wechsel des Routers verschränkt; der Router hängt an `use(unresolvedThenable)` (`app-router.js:396-408`). Durch Lesen nicht entscheidbar · Trigger: Athletin tippt nach Sitzungsende „Absage“ auf der Startseite · Fix: zwei Schritte in den Gerätetest: (a) Handy, Startseite, Sitzung beenden, Absage antippen → was erscheint vor der Anmeldung (Absage-Zustand, Fehlerseite?), Absage danach unverändert; (b) iPad, Tageswerte, ein Wert im `TageswertModal`, dasselbe. Dazu ein Schritt für den Satz aus Befund 2: Übersicht, Sitzung beenden, über einen Namen fahren · Owner: lead (Gerätetest), device · Class: h — kurzer Zwischenzustand vor dem Wechsel; eine Fehlerseite wäre nur bis zum Laden von /login zu sehen · In diff: yes (geplant)

Außerhalb der Liste (genannt, nicht eingefaltet):
  - src/lib/supabase/middleware.ts:108-110 (outside the list) — Problem: Die Umleitung einer Seite nimmt die Abfrage mit. Ohne Sitzung führt `/training?abgemeldet=geraet` nach `/login?abgemeldet=geraet`; mit ath-6h2 (b9f1733 `login/page.tsx`) erscheint dann „nur auf diesem Gerät abgemeldet“, ohne dass jemand abgemeldet hat · Fix: Ziel ohne `search` bauen · Owner: storage · Class: h — braucht eine präparierte Adresse, zeigt nur einen falschen Hinweis · In diff: no. Kandidat zum Einfalten (Größe S), weil storage genau diese Zeilen ändert.
  - src/lib/supabase/middleware.ts:107-111 (outside the list) — Problem: Die bestehende 307 für Seiten verwirft die löschenden Cookies von `supabaseResponse`, wie beim Abmelden in ath-a13. Der Test prüft nur das Ziel (`test-middleware-abmelden.mjs:124`) · Fix: Cookies auch auf die 307 übernehmen · Owner: storage · Class: h — beim nächsten Aufruf löscht die Middleware erneut · In diff: no. Kandidat zum Einfalten (S).

Class closed: n/a

Evidence:
  - Next 14.2.35 (`node_modules/next/package.json`).
  - Client: `client/components/router-reducer/reducers/server-action-reducer.js:30-93` (`fetch("")` ohne `redirect`-Option, Kopf `x-action-redirect`, Flight nur bei `content-type === text/x-component`), `:106-121` (ohne Flight-Daten: erst `resolve(undefined)`, dann `handleExternalUrl` mit `pendingPush`); `navigate-reducer.js:38-44`; `app-router.js:385-408` (`location.assign`, `pendingMpaPath`, dann Hängen).
  - Server: `server/lib/router-utils/resolve-routes.js:309-330` (Antwort der Middleware mit Status ohne Körper → leerer Strom), `:380-405` (eigene Köpfe nach `resHeaders`; verboten nur `ipcForbiddenHeaders`, `server-ipc/utils.js:31-41`, ohne `x-action-redirect` und ohne `set-cookie`), `:460-467` (Antwort mit Status zurück); `router-server.js:234-274` (Köpfe gesetzt, Strom geleitet); `server/web/adapter.js:201-268` (keine Kopfzeile entfernt, außer `Location` bei Datenanfragen).
  - Nexts eigene Umleitung aus Aktionen: `app-render/action-handler.js:166-222, 544-559`. `isFetchAction`: `server-action-request-meta.js:28-40`.
  - React (Fehler eines async-Übergangs): `compiled/react-dom/cjs/react-dom.development.js:12713-12786, 8120-8160`.
  - auth-js `getClaims`: `@supabase/auth-js/dist/main/GoTrueClient.js:5083-5143`.
  - App: `src/lib/supabase/middleware.ts` ganz, `src/middleware.ts` (Matcher), `src/components/useActionResult.ts` ganz, `src/lib/actionGuard.ts:1-140`, `ZyklusAktionen.tsx:20-207`, `FreigabenZuruecknehmen.tsx:60-71, 145-282`, `TrainingDayView.tsx` (Entwurf, `beforeunload`, `handleSave` 2024-2148), `components/entwuerfe/Waechter.tsx`, `ablauf.ts`, `schreiber.ts:1-80`, `beginnWarteschlange.ts:472-501` (Route, keine Aktion: nicht betroffen), `BriefingProvider.tsx`, `MonitoringNav.tsx:140-175`, `AbsageZeile.tsx`, `PlayersManager.tsx:222-246`, `KadersettingManager.tsx:245-262`, `BodyMetricsForm.tsx` (`useFormState`), `scripts/test-middleware-abmelden.mjs:1-135`; aus b9f1733 `src/app/login/page.tsx`, `src/app/auth/signout/route.ts`, `src/lib/auth/geraetAbmelden.ts`.
  - Mechanisch gesucht: `redirect(` in `src` (alle Treffer gelesen), Aufrufer von `useActionResult` (33 Dateien), Client-Dateien mit Import aus `*actions` (rund 100), `startTransition(`, `useTransition()`, `useFormState`, `?.ok`, Aufrufe mit verworfenem Ergebnis, `setInterval`, `prefetch(`, `localStorage` in den Betreuer-Bauteilen.
  - Nichts gelaufen, nichts verändert. Keine Mutation; der Plan ist ein Dokument, und Kopien gab es keine.

Not checked:
  - Vercel (Middleware am Rand): nicht lesbar, siehe Befund 6.
  - Ob die Fehlerseite vor dem Wechsel erscheint (Verschränkung der Übergänge in React): siehe Befund 8; gehört in den Gerätetest.
  - Die Produktionsfassung von React (minifiziert) gegen die gelesene Entwicklungsfassung: Annahme, dass dieselben Flags gelten.
  - Die gut 60 Aufrufer ohne Hook nicht einzeln. Gelesen habe ich die mit `useTransition`/`startTransition`, `useFormState`, verworfenem Ergebnis und `?.`, außerdem Stichproben. Wer `res.ok` von `undefined` liest, wirft (TypeError) und zeigt keinen Erfolg. Einen Erfolg zeigen nur optimistische Bauteile wie `AbsageZeile`; weitere dieser Art habe ich nicht vollständig gesucht.
  - Zurück-Cache: Kommt die alte Seite nach „Zurück“ aus dem Cache, zeigt sie ihren optimistischen oder ungespeicherten Zustand. Nicht gelesen, wann Chrome und Safari Seiten mit `no-store` dort halten.
  - Formulare ohne JavaScript (307 bleibt): Was Next mit dem wiederholten POST auf /login macht, gehört nicht zum Plan und ist nicht gelesen.
  - `tsc`, `check.mjs`, Build: laut Brief heute nicht (wenig Speicher); für eine Planprüfung nicht nötig.
  - `docs/fehlerarchiv.md` und `ARCHITEKTUR.md` nicht eigens aufgeschlagen; die Familien aus dem Profil angewandt.

Blocked tool calls: none. Zwei Aufrufe schlugen fehl, ohne dass etwas sie verweigert hätte: zsh meldete „no matches found“ für einen Pfad mit `[token]` (mit Anführungszeichen wiederholt), und zwei grep-Aufrufe nannten Dateien, die es an 3d33d0f nicht gibt (`src/lib/use-action-result.ts`, `src/lib/auth/geraetAbmelden.ts`; die zweite aus b9f1733 gelesen).
