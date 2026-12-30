# Report — ath-0qsa

## Task: ath-0qsa
Bead: ath-0qsa · Branch: task/ath-0qsa-anmeldung-konto
Plan: hg/implementation_plan/ath-0qsa.md — mit ath-i01o. Gate A: HG 30.12. „Ja“. Review depth: tief.

### Dispatched
- backend 1 · ctx_b62b02535f74 → 6f8ed75
- frontend 1 · ctx_cafaabcbeb6e → 0376611
- `entwicklung` (a49c9bb) hineingeholt: f9b058d
- critical 1 (tief) · ctx_84beed070572 → concerns, 1 a, 7 h
- backend 2 · ctx_21a94be6eb39 → 0edc820
- frontend 2 · ctx_fbe4c445c4b4 → 6a7bf1c
- critical 2 · ctx_c39b93446b63 → concerns, kein a, 3 h
- device 1 · ctx_6a9685b260bc (6a7bf1c, Port 3121) → 5 Schritte match, Schritt 4 mismatch gemeldet
- docs 1 · ctx_ae692cc7c183 → c94f6b4, e02fba5

### Cross-agent adjustments
- **Über den Plan hinaus sichtbar:** die Sperrschicht aus ath-0ntu auf drei weiteren Seiten, neue Sätze („Ergebnis unbekannt“ u. a.), das Namensfeld nach dem Speichern nur lesbar. Darum gilt die Nachtfreigabe nicht.
- Der Lead hat nach frontend 2 einen veralteten Anker in `scripts/test-konto-der-seite.mjs` (Datei von backend) selbst angepasst: eine Zeile, `konto` danach grün.
- device 1, Schritt 4: Der Beleg trägt den Befund nicht, das Bild zeigt die Liste statt des Tages; die Bäume sind gekürzt. Der Lead hat den Schritt am selben Code mit `leistung-0qsa.mjs` wiederholt: Hinweis bei Übung und Tag, grün. Zwei Demo-Sätze dafür angelegt und wieder entfernt.
- **Fehler des Leads:** `formular-0qsa.mjs` setzte beim Demo-Konto die Anmeldeadresse nicht zurück. device 1 kam deshalb zuerst nicht hinein. Adresse repariert, Skript korrigiert (die korrigierte Fassung lief nicht noch einmal).

### Blocked tool calls
- backend 1, 2, frontend 1, 2, critical 1, 2, docs 1: none → Audit-Log gelesen: keine Ablehnung
- device 1: `tab create` mit noch nicht angelegtem Profil fehlgeschlagen, keine Sperre

### Review
Diff r1: concerns, 1 a (Passwortregel gegen den alten Namen) → behoben, r2 geschlossen. r2: kein a, 3 h → ath-pduq.

### Findings routed
- ath-pduq, ath-rlx8, ath-4yfu (h).
- Frage an HG: ath-3ir3 (Rolle bei der Zustimmung).

### Autopilot decisions
not under autopilot

### CI
- GitHub gesperrt (ath-ruq). Lokal an c94f6b4: tsc, 155 von 155 Testskripten. `next build` an c94f6b4: exit 0. Danach nur eine Zeile in docs/aenderungen.md (e02fba5), `migrations` und `belege` grün. Belege: evidence/ath-0qsa/lead.
- Gate B: offen, wartet auf HG.

### Documentation
- docs 1; Geräteergebnis vom Lead nachgetragen.

### Specialist reports

## Backend report — ath-0qsa (mit ath-i01o), Durchgang 1

### Did

**1. Bisheriges Verhalten der drei Seiten (gelesen vor dem Umbau, bleibt erhalten)**

`/change-password` (`src/app/change-password/page.tsx`, Client):
- Beim Öffnen: `auth.getUser()`, dann `profiles.select("can_set_username, username, name").eq(id).maybeSingle()`. `eigenesProfil`: `gesperrt` → `router.replace("/expired")`; `fehler` → Merker `profilFehler` und Satz „Dein Profil konnte nicht gelesen werden. Bitte lade die Seite neu.“; sonst `person {name, username}`, und bei `can_set_username` wird das Feld Anmeldename vorbelegt.
- Absenden, in dieser Reihenfolge: (a) `profilFehler` → derselbe Satz, Abbruch. (b) `passwortFehler(pw1, person)` → Satz der Regel. (c) pw1 ≠ pw2 → „Die Passwörter stimmen nicht überein.“ (d) Wenn `canSetUsername` und Feld nicht leer: `setOwnUsername(username)`; bei `!ok` dessen `message`, Abbruch. (e) `supabase.auth.updateUser({ password: pw1 })`; Fehler → `speicherFehler(pwErr)`. (f) `getUser()` erneut, dann `profiles.update({ must_change_password: false }).eq(id)`; `zugangGesperrt` → `router.replace("/expired")`; jeder andere Fehler wird still übergangen. (g) `router.push("/")` + `refresh()`.
- Teilerfolge: Ist der Anmeldename gespeichert und scheitert das Passwort, bleibt der neue Anmeldename. Ist das Passwort geändert und scheitert der Merker (nicht PT403), geht es trotzdem auf „/“; dort entscheidet die Weiche. Ein zweites `updateUser` würde als „bisheriges Passwort“ abgelehnt.

`/consent` (`src/app/consent/page.tsx`):
- Nur mit Haken. `getUser()`; ohne Nutzer `router.push("/login")` (der Ladezustand wird nicht zurückgesetzt). `profiles.update({ consent_accepted_at: <jetzt ISO> }).eq(id)`. Fehler: bei `zugangGesperrt` „Dein Zugang ist abgelaufen oder gesperrt. Bitte wende dich an deinen Trainer oder Administrator. Unten kannst du dich abmelden.“, sonst „Konnte nicht gespeichert werden. Bitte erneut versuchen.“ Erfolg → `push("/")` + `refresh()`.

`/consent/physio` (`src/app/consent/physio/page.tsx`):
- Beide Haken nötig. `getUser()`; ohne Nutzer → `/login`.
- Schritt 1: `consent_records.upsert({ profile_id, version: "physio-v2", role_scope: "physio" }, { onConflict: "profile_id,version", ignoreDuplicates: true })` (ON CONFLICT DO NOTHING, weil es nur Policies für select und insert gibt, 0077). Fehler → GESPERRT-Text bei PT403, sonst FEHLER_SPEICHERN; der Schalter wird nicht angefasst.
- Schritt 2: `profiles.update({ consent_accepted_at }).eq(id).select("id")`. Fehler oder 0 Zeilen → GESPERRT-Text (PT403) bzw. FEHLER_SPEICHERN.
- Teilerfolg: Der Nachweis steht, der Zugang bleibt zu. Ein zweiter Klick holt den Schalter nach, ohne zweiten Nachweis. Erfolg → „/“.

**2. Server-Aktionen** (jeweils `kontoId` als erstes Pflichtargument, direkt nach dem Lesen der Sitzung mit `kontoDerSeitePasst` verglichen, vor jeder Tabelle; geschrieben wird mit dem Client der Sitzung, nicht mit dem Dienstschlüssel; kein `requireUser`):
- `src/app/change-password/actions.ts`
  - `setOwnUsername(kontoId, newUsername)`: Der Vergleich steht nach `auth.getUser()`/`if (!user)`. Der Rest ist unverändert (er schreibt wie bisher mit dem Admin-Client, nach der eigenen Prüfung).
  - **neu** `setzePasswort(kontoId, passwort): Promise<{ ok; message; ziel?: "/" | "/expired" }>`. Er ist in `guard` gehüllt (`vorgang: "setzePasswort"`), mit festem Satz bei einem Wurf („Ergebnis unbekannt. Bitte lade die Seite neu und prüfe, ob das neue Passwort gilt.“). Ablauf: `getUser` (ohne Nutzer → `speicherFehler(...)` = „Deine Anmeldung ist abgelaufen …“) → Vergleich → eigenes Profil `name, username` (PT403 → „Dein Zugang ist abgelaufen oder gesperrt. Nichts geändert.“ + `ziel: "/expired"`; Fehler → PROFIL_FEHLER wie bisher) → `passwortFehler(pw, person)` auf dem Server (ein Nicht-Text wird zu „“ und bekommt den Längensatz) → `auth.updateUser({ password })`, Fehler → `speicherFehler` → Merker `must_change_password = false`. Bei einem Fehler des Merkers: `ziel: "/expired"` bei PT403, sonst `ziel: "/"`, `ok: true`, wie bisher. Die Aktion leitet nicht um, sie gibt `ziel` zurück (eine Umleitung käme im Client als `undefined` an, `lib/aktionsAntwort`).
- **neu** `src/app/consent/actions.ts`: `stimmeZu(kontoId)` und `stimmePhysioZu(kontoId)`, beide in `guard`. Ohne Nutzer → `{ ok:false, message:"Nicht angemeldet.", ziel:"/login" }`. Danach der Vergleich, dann die Schritte, Sätze und Teilerfolge wie oben. Erfolg `{ ok:true, message:"", ziel:"/" }`. Die Fassung `"physio-v2"` steht jetzt hier (`PHYSIO_FASSUNG`).
- `src/app/training/fortschritt/actions.ts`: `ladeUebungEinheiten(kontoId, exerciseId, art)`, `ladeAeltereBelastung(kontoId, vorDatum)`, `ladeTagDetail(kontoId, datum)`. Direkt nach `requireUser()` steht `if (!kontoDerSeitePasst(kontoId, profil.id)) return { fehler: ANDERES_KONTO_LESEN_SATZ }`. Das ist dieselbe `{ fehler }`-Form, die die Ansicht schon zeigt, also unterscheidbar von leeren Daten.
- `src/app/physio/termine/actions.ts` `loadBookedSlots(kontoId, teamId, fromDate, toDate)` gibt jetzt `{ belegt: BelegterSlot[] } | { fehler: string }` zurück. Der Vergleich steht nach `requireUser()`, vor `darfTeam`. **Absichtliche Änderung:** Eine Absage von `darfTeam` („Keine Berechtigung für diese Mannschaft.“) und ein Lesefehler („Belegte Termine konnten nicht geladen werden.“) waren vorher still `[]`. Sonst wäre die Absage nicht von „keine Termine“ zu unterscheiden. Aufrufer gelesen (`grep -rn loadBookedSlots src`): **keiner**, nur die Definition. Die Form zu ändern kostet also nichts; ob die Aktion weg kann, siehe Tracker. Staff-Nutzung: Sie ist für jede Rolle mit `darfTeam` offen, der Vergleich mit dem eigenen Konto gilt für Staff genauso (Seite gehört zum angemeldeten Konto).
- `src/lib/auth/kontoDerSeite.ts`: neu `ANDERES_KONTO_LESEN_SATZ` = „Inzwischen ist ein anderes Konto angemeldet. Bitte lade die Seite neu.“ (eine lesende Aktion hat nichts geändert, der Satz sagt, was zu tun ist), dazu die Liste der Aufrufer im Kopf.
- `src/lib/training/fortschrittLaden.ts`: `FortschrittDaten.kontoId` (= `profil.id` aus demselben Lauf) in beiden Rückgaben.
- `src/lib/zugang/passwort.ts`: nur der Kopfkommentar (die Regel wird jetzt auch beim Passwortsetzen auf dem Server geprüft).

**3. Passwort: Was nie hinausgeht, und was nach der Änderung mit Sitzung und Cookie passiert**
- In keiner Antwort, keiner Meldung, keinem Wurf und keiner Protokollzeile steht das Passwort. Die Antworten sind nur feste Sätze (`passwortFehler`, `speicherFehler`, eigene Konstanten). `guard` protokolliert nur `("Server-Action fehlgeschlagen:", vorgang, codeVon(e))`, also Code oder Fehlername. Der `onError`-Rückruf bekommt die Meldung, nimmt sie aber nicht (fester Satz). Getestet mit einem Anmeldedienst, der das Passwort in seine Fehlermeldung schreibt, und einem, der mit dem Passwort in der Meldung wirft (P-Teil unten).
- Gelesen in auth-js 2.108.1 (`node_modules/@supabase/auth-js/dist/main/GoTrueClient.js`, `_updateUser`, Z. 2724–2774): `_useSession` liest die Sitzung aus dem Speicher, hier den Cookies dieser Anfrage (abgelaufen → erst erneuert). Dann `PUT /user` mit `jwt: session.access_token`. Danach `session.user = data.user; await this._saveSession(session)` mit **denselben Tokens**, Ereignis `USER_UPDATED`. Auth-Fehler werden zurückgegeben, andere geworfen. `_saveSession` schreibt über `@supabase/ssr` `setAll` → `src/lib/supabase/server.ts` `cookieStore.set(...)` (im try/catch). In einer Server-Aktion geht das als Set-Cookie in die Antwort. **Folge:** Das Cookie wird neu geschrieben, mit demselben Zugangs- und Erneuerungstoken und dem aktualisierten Nutzerobjekt. Die Sitzung dieses Browsers bleibt dieselbe.
- **Andere Sitzungen:** Das entscheidet der Anmeldedienst (GoTrue), nicht auth-js. Aus dem Gedächtnis an die GoTrue-Quelle, **ungeprüft**: Bei Passwortänderung werden die anderen Sitzungen abgemeldet (Erneuerungstoken widerrufen), schon ausgestellte Zugangstoken gelten bis zum Ablauf. Die Probe misst es (siehe 7, Zeile „gemessen: Erneuern danach – Sitzung B1 → …, zweites Gerät B2 → …“). Lokal steht `secure_password_change = false` in `supabase/config.toml` (Z. 235), es wird also keine Bestätigung verlangt. Den Wert der echten Instanz kenne ich nicht.

**4. Fortschritt und Termine:** wie in 2.

**5. `scripts/test-konto-der-seite.mjs`**
- `AUSNAHMEN`: die fünf Einträge von ath-i01o und ath-0qsa entfernt. Übrig ist nur ath-at3d. Neue Prüfung „I: keine Ausnahme mehr für die erledigten Befunde (ath-i01o, ath-0qsa)“.
- Neue Fälle (alle Varianten falscher Kennung, Erfolg mit richtiger Kennung, Wirkung nur für SIE): `setOwnUsername`, `setzePasswort`, `stimmeZu`, `stimmePhysioZu` (schreibend) sowie `ladeUebungEinheiten`, `ladeAeltereBelastung`, `ladeTagDetail`, `loadBookedSlots` (lesend: Absage ist `{ fehler: ANDERES_KONTO_LESEN_SATZ }`, kein Zugriff vor dem Vergleich).
- **Teil P** (neu): Passwortregel auf dem Server (zu einfach, zu kurz, kein Text, fehlt), Ablehnung des Anmeldedienstes (schwach, bisheriges Passwort), Wurf des Anmeldedienstes, Merker PT403 und anderer Fehler, glatter Lauf, Profil PT403 und unlesbar. Zustimmung PT403 und anderer Fehler. Physio: 0 Zeilen (Teilerfolg) samt zweitem Klick, Nachweis PT403/anderer Fehler, Schalter PT403/anderer Fehler, Reihenfolge Nachweis → Schalter.
- Gegenproben (Teil G): je neue Aufrufstelle „Regel nicht gerufen“, „Kennung aus der Eingabe statt aus der Sitzung“, bei den schreibenden „erst nach dem ersten Schreiben“ (N), bei zwei lesenden „Vergleich nach dem Lesen“ (E), bei `loadBookedSlots` „Vergleich nach dem Schalter“ (S). Dazu P1–P7: Regel nur im Browser, Meldung des Wurfs an den Browser, `guard` protokolliert die Meldung, Merker-Sperre übergangen, Zustimmungssperre als gewöhnlicher Fehler, Physio 0 Zeilen als Erfolg, Nachweis ohne `ignoreDuplicates`. Teil I: „erledigter Befund wieder in den Ausnahmen“, „Leseaktion weder Fall noch Ausnahme“.

**6. Mindeständerungen in Dateien von frontend (damit `tsc` grün wird):** `src/components/training/fortschritt/FortschrittAnsicht.tsx` (`kontoId` als Prop an `BelastungReiter`, `TagDetail`, `HistorieDetail`, aus `daten.kontoId`) und `src/app/change-password/page.tsx` (Zwischenstand, siehe Abschnitt für frontend).

**7. `scripts/sicherheit/passwort-konto.mjs`** (neu, für den Lead, `scripts/stack-env.sh node scripts/sicherheit/passwort-konto.mjs`):
- Sie ruft **die echte Aktion** ohne laufende App: Die Probe lädt `src/app/change-password/actions.ts` mit allen Importen und ersetzt nur `next/headers` (`cookies()` gibt die Sitzungs-Cookies, die `@supabase/ssr` selbst geschrieben hat). Das ist das Muster von `scripts/sicherheit/zuruecknehmen.mjs`, keine Nachbildung.
- Zwei Wegwerfkonten (`passwort-probe-…@probe.invalid`, Zufallspasswort, `must_change_password = true`), Reste früherer Läufe werden zuerst gelöscht, Aufräumen am Ende und bei SIGINT/SIGTERM.
- 1. Sitzung B, Seite von A: Absage mit dem Satz, B und A melden sich mit dem alten Passwort an, nicht mit dem versuchten; beide Merker true; kein Cookie geschrieben; Passwort nicht in Antwort oder Konsole.
- 2. Gegenstück (Sitzung B, Seite B): Erfolg, `ziel "/"`, B nur noch mit dem neuen Passwort, Merker B false, A unverändert. **Gemessen, nicht geprüft:** Zahl der geschriebenen Cookies, ob das Zugangstoken danach dasselbe ist, Status beim Erneuern von Sitzung B1 und einem zweiten Gerät B2.
- 3. Gegenprobe: dieselbe Datei im Speicher, nur die Vergleichszeile in `passwortSetzen` gestrichen. Diese Fassung **muss** A's Passwort ändern, sonst Exitcode 1. Steht die Zeile nicht genau einmal wörtlich dort, Exitcode 2.
- `--aktionen <datei>` lädt eine andere Fassung für Schritt 1 und 2. Exitcode 0/1/2. Sie lehnt jede URL außer `http://127.0.0.1|localhost|[::1]` ab, bevor etwas angelegt wird, und gibt kein Passwort, Token, Schlüssel, Cookie und keine E-Mail aus.
- **Nicht gegen den Stack gelaufen** (zustandsbehaftet, Sache des Leads). Gelaufen sind nur die Wege, die nichts anlegen (siehe Evidence).
- Die Datei liegt unter `scripts/sicherheit/**`, laut Teamkarte der Pfad von storage. Der Brief hat sie ausdrücklich mir zugewiesen, deshalb hier gebaut.

### Why
- Eine Server-Aktion ist ein HTTP-Endpunkt. Solange Passwort und Zustimmung im Browser geschrieben wurden, sah die Importprüfung (Teil I) sie nicht, und ein alter Tab wirkte für das inzwischen angemeldete Konto. Beim Passwort ist das eine Kontoübernahme. Jetzt läuft jeder dieser Wege über eine Aktion, die vergleicht, und Teil I sieht sie, sobald die Seiten sie importieren.
- Die Passwortregel steht in `lib/zugang/passwort` und wird gerufen, nicht nachgebaut (keine zweite Antwort).
- Lesende Aktionen geben die Absage als `{ fehler }`, weil `[]` oder `null` wie „keine Daten“ aussähe (Satz 2).
- Das Verhalten der Seiten bleibt mit allen Sätzen und Teilerfolgen erhalten. Die einzige sichtbare Abweichung kommt später: frontend ruft dann die Aktion. Neu sind nur der Satz bei Kontowechsel und bei `setzePasswort` der Satz bei gesperrtem Profil („… Nichts geändert.“ mit Weiterleitung auf `/expired`, vorher nur die Weiterleitung beim Öffnen).

### Evidence
- `npx tsc --noEmit` → keine Ausgabe, Exit 0 (auch in jedem `check.mjs`-Lauf: „Typen … ok“).
- `node scripts/check.mjs konto` → `GRUEN – tsc und 1 Testskripte (159.2 s)`; direkt: `OK – 2359 Pruefungen gruen`.
- Zähne der neuen Gegenproben (`ZEIGE=1`, Auszug, jede rot an den gemeinten Prüfungen):
  - „P1 Passwortregel nur im Browser“ rot (4): die vier „P Passwort …: Satz der Regel, nichts geschrieben“.
  - „P2 Meldung des Wurfs an den Browser“ rot (1): „P Wurf: „Ergebnis unbekannt“, Passwort nicht in der Antwort“.
  - „P3 guard protokolliert die Meldung“ rot (1): „P Wurf: Protokoll nur Vorgang und Fehlername, ohne Passwort“.
  - „P4 Merker: Sperre übergangen“ rot (1); „P5 Zustimmung …“ rot (1); „P6 Physio: null Zeilen gelten als Erfolg“ rot (1); „P7 Physio: Nachweis ohne ignoreDuplicates“ rot (1): jeweils die gemeinte Zeile.
  - „Z setzePasswort: Regel nicht gerufen“ rot (32), „Z … Kennung aus der Eingabe“ rot (11), „N Passwort: nach updateUser“ rot (22). Für alle acht neuen Aufrufstellen entsprechend (Z/N/E/S rot, 8–32 Prüfungen).
  - Teil I: „erledigter Befund wieder in den Ausnahmen“ rot (2), „Leseaktion weder Fall noch Ausnahme“ rot (1).
- `node scripts/check.mjs schreibpruefung`: Erster Lauf ROT: `src/app/change-password/actions.ts:184 passwortSetzen – gebunden, error nie gelesen`. Das Ergebnis des Merkers wurde nur über `zugangGesperrt` gelesen. Umgebaut auf `if (merker.error) { … ziel: zugangGesperrt(merker) ? "/expired" : "/" }` (gleiches Verhalten, P4 angepasst) → `GRUEN – tsc und 1 Testskripte`.
- `node scripts/check.mjs belege` → GRUEN (1 Skript).
- Skripte, die geänderte Dateien lesen: `zugang` (5 Skripte, darunter test-zugang-gesperrt 3c/3d und test-zugang-frist) GRUEN; `entwurf` (2, darunter test-entwurf-verdrahtung) GRUEN; `passwort` GRUEN; `team-zugang` GRUEN; `fortschritt` GRUEN; `ladezeit` GRUEN; `sicherheit` GRUEN; `stack-skripte` GRUEN; `aktion` (2) GRUEN; `physio` GRUEN. `konto` lief nach der letzten Codeänderung.
- Probe `passwort-konto.mjs` ohne Stack: `node --check` ok. Ohne Umgebung → „Umgebung fehlt …“, Exit 2. `https://beispiel.invalid` → „Verweigert: https://beispiel.invalid ist nicht der lokale Stack.“, Exit 2. Nur `NEXT_PUBLIC_SUPABASE_URL` fremd → verweigert, Exit 2. `http://127.0.0.1:9` (kein Dienst) → Module und Gegenprobe gebaut, „Probe wertlos: fetch failed“, Aufräumen meldet 2 Fehler, Exit 2. Der erste Lauf dieses Wegs fand einen echten Fehler der Probe (die Vergleichszeile steht auch in `setOwnUsername`, also zweimal) und brach mit Exit 2 ab. Behoben: Gestrichen wird nur die Zeile im Rumpf `passwortSetzen`.
- **Nicht gelaufen:** die Probe gegen den lokalen Stack (für den Lead), das ganze `check.mjs`, `next build`, `next lint`, das Gerät. Kein Skript prüft `passwort-konto.mjs` statisch (`grep sicherheit/` in test-stack-skripte, test-sicherheit, test-hooks: nur ein Kommentar zu angriffe.mjs).

### Questions raised
- **Datenschutz (Art. 9), Physio-Einwilligung ohne Rollenprüfung:** `stimmePhysioZu` prüft keine Rolle, wie die Seite vorher. Jedes angemeldete Konto kann für sich selbst einen Nachweis `physio-v2` anlegen und `consent_accepted_at` setzen, vorher genauso direkt über PostgREST. Ich habe das Verhalten nicht geändert (Auftrag: Verhalten bleibt). Bitte an critical: Soll nur `role = 'physio'` zustimmen dürfen? Das wäre eine eigene Entscheidung, möglicherweise auch RLS (storage).
- **Andere Sitzungen nach der Passwortänderung:** ungeprüft (GoTrue). Die Probe misst den Erneuerungsstatus einer zweiten Sitzung. Bitte die Zahl aus dem Lauf des Leads in den Bericht.
- **`loadBookedSlots` hat keinen Aufrufer:** Rückgabeform geändert, nichts bricht. Weg damit? (Vorschlag unten als Befund.)
- **Pfadhoheit:** `scripts/sicherheit/passwort-konto.mjs` liegt bei storage. Laut Brief gebaut. Bitte bestätigen oder storage zur Durchsicht geben.

### Blockers
none

### Blocked tool calls
none

### Für frontend (was bleibt, Zeile für Zeile)
- `src/app/change-password/page.tsx`
  - Z. 26–28 und 38 (von backend eingefügter Zwischenstand: `const [kontoId, setKontoId] = useState("")`, `setKontoId(user.id)`): ersetzen durch die vom Server gezeichnete Kennung (Seite als Server-Komponente, `getClaims().sub` oder wie bei `app/nickname/NicknameFormular`), als Prop ans Formular.
  - Z. 88 `setOwnUsername(kontoId, username)`: bleibt so, mit der gezeichneten Kennung.
  - Z. 96–98 (`supabase.auth.updateUser`, `speicherFehler`) und Z. 105–123 (zweites `getUser`, `profiles.update must_change_password`, `router.replace("/expired")`, `router.push("/")`): ersetzen durch `const r = await setzePasswort(kontoId, pw1)`. Bei `!r.ok` `r.message` zeigen und bei `r.ziel` dorthin (`/expired`). Bei `r.ok` `router.push(r.ziel ?? "/")` + `refresh()`. Eine leere Antwort ist „Ergebnis unbekannt“ (`lib/aktionsAntwort`).
  - Z. 75 (`passwortFehler`) und der pw1/pw2-Vergleich dürfen als sofortige Rückmeldung bleiben, der Server prüft dieselbe Regel noch einmal. Das Lesen des Profils beim Öffnen (Z. 36–51) bleibt für Vorbelegung und `/expired`.
- `src/app/consent/page.tsx`: Z. 26–48 (`getUser`, `/login`, `profiles.update`, Fehlertexte, `push("/")`) ersetzen durch `stimmeZu(kontoId)`, dann `message` zeigen oder `router.push(r.ziel)` (`"/login"` oder `"/"`) + `refresh()`. Dazu die gezeichnete `kontoId`.
- `src/app/consent/physio/page.tsx`: Z. 21 `CONSENT_VERSION` löschen (steht jetzt in der Aktion). Z. 42–93 (beide Schritte im Browser) ersetzen durch `stimmePhysioZu(kontoId)`, sonst wie oben.
- `src/components/training/fortschritt/FortschrittAnsicht.tsx`: schon verdrahtet (Z. 341/343, 371, 435/440/450, 1033/1040/1050, 1343, 1345, 1386; `kontoId` aus `daten.kontoId`). Bitte gegenlesen. Die Absage erscheint an den vorhandenen `"fehler" in r`-Stellen. Lint: `kontoId` steht in den Abhängigkeiten der beiden Effekte.
- `scripts/test-konto-der-seite.mjs` Teil I, Liste „die Prüfung sieht die Aktionen dieser Aufgabe“: Sobald die Seiten sie importieren, `src/app/change-password/actions.ts#setzePasswort`, `src/app/consent/actions.ts#stimmeZu` und `#stimmePhysioZu` ergänzen. `setOwnUsername` und `ladeTagDetail` stehen schon drin. Die Datei gehört backend: Bitte als Wunsch an den Lead, ich trage sie im nächsten Durchgang ein.
- `scripts/test-entwurf-verdrahtung.mjs` liest die Consent-Seiten: Nach dem Umbau `node scripts/check.mjs entwurf` laufen lassen.
- Termine: `loadBookedSlots` hat keinen Aufrufer, nichts zu tun.

### Für docs (nicht von mir geändert)
- `ARCHITEKTUR.md` Z. 295: In der Liste der Aufrufer fehlen `setOwnUsername`, `setzePasswort`, `stimmeZu`, `stimmePhysioZu`, die drei Leseaktionen in `app/training/fortschritt/actions` und `loadBookedSlots` (lesend mit `ANDERES_KONTO_LESEN_SATZ`). Unter „noch ohne Vergleich“ entfallen die Einträge zu ath-i01o und ath-0qsa, übrig bleibt ath-at3d. Die Probe `scripts/sicherheit/passwort-konto.mjs` neben `zuruecknehmen.mjs` nennen.
- Die Zeile zu `lib/zugang/passwort`: Die Regel wird jetzt auch in `setzePasswort` auf dem Server geprüft.

### Tracker-Vorschläge für den Lead
- ath-0qsa und ath-i01o: erst schließen, wenn frontend die Seiten umgestellt hat und die Probe am Stack grün ist.
- Neuer Befund, class h (S), `Files: src/app/physio/termine/actions.ts`: `loadBookedSlots` hat keinen Aufrufer (tote Aktion, aber ein offener HTTP-Endpunkt). Grund: von keiner Seite erreichbar, also kein a.
- Frage an HG oder critical (Datenschutz): Rollenprüfung für die Physio-Einwilligung (siehe Questions raised). Klasse entscheidet critical.

### Reste
In der Sitzungsablage (nicht im Repo): `/private/tmp/claude-501/s/025390512318/scratchpad/kopf.ts` (unbenutzt) und `/private/tmp/claude-501/s/025390512318/scratchpad/zeige.txt` (Ausgabe `ZEIGE=1`). Im Worktree ist nichts liegen geblieben. Neu ist nur, was oben steht (`src/app/consent/actions.ts`, `scripts/sicherheit/passwort-konto.mjs`).

## Backend report — ath-0qsa, Durchgang 2 (Befunde 1, 2, 7 aus critical-1)

### Did

**Befund 1: Regel-Person beim Absenden** (`src/lib/zugang/passwort.ts`)
- Neu `regelPersonBeimAbsenden(gelesen: PasswortPerson, eingabe: string, darfAendern: boolean): PasswortPerson`. Bei `!darfAendern` oder leerem Feld (auch nur Leerzeichen) kommt `gelesen` unverändert zurück. Das ist dieselbe Bedingung, unter der das Formular `setOwnUsername` gar nicht ruft (`canSetUsername && username.trim()`). Sonst kommt `{ ...gelesen, username: normalizeUsername(eingabe) }` zurück: der Name, wie `setOwnUsername` ihn speichert (`const username = normalizeUsername(newUsername)` → `.update({ username, can_set_username: false })`). Der Name der Person bleibt.
- Import `normalizeUsername` aus `../username` (relativ). `lib/username.ts` hat selbst keine Importe, die Datei bleibt also im Browser nutzbar. Der relative Pfad ist gewählt, weil `test-passwort.mjs` mit `tsc` ohne Pfad-Alias übersetzt. Die Lader von `test-konto-der-seite.mjs` und `sicherheit/passwort-konto.mjs` lösen ihn ebenfalls auf (beide Läufe unten).
- Grenzfall, bewusst so gelassen: Die Eingabe „!!!“ wird zu „“ normalisiert, die Regel prüft dann ohne Anmeldenamen. Das Absenden endet in diesem Fall ohnehin bei `setOwnUsername` („Benutzername zu kurz“), bevor `setzePasswort` läuft. Dasselbe gilt für eine Eingabe unter 3 Zeichen oder einen vergebenen Namen: Dann wird nichts gespeichert, und der Server prüft nie.

**Befund 2: Kopfkommentar** (`passwort.ts`, Z. 9–20)
- Neu: Für Passwörter, die Betreuer für andere vergeben (admin/players, hub), bindet die Regel auf dem Server. Für das eigene Passwort prüft `setzePasswort` sie seit ath-0qsa ebenfalls, aber „das hilft, es SPERRT NICHT“: Jede Sitzung kann mit dem öffentlichen Schlüssel `auth.updateUser` bzw. `PUT /auth/v1/user` direkt rufen. Verbindlich bleibt dort die Mindestlänge im Dashboard, die zu `PASSWORT_MIN` passen muss. Gelesen: `admin/players/actions.ts:58,227` und `hub/actions.ts:395,563` rufen `passwortFehler(…, true)` vor dem Schreiben.

**Test zu Befund 1** (`scripts/test-passwort.mjs`)
- Laden: `rootDir` auf `src/lib` gesetzt (wegen des neuen Imports liegt die Ausgabe jetzt unter `out/zugang/passwort.js` und `out/username.js`).
- Abschnitt „Absenden mit neuem Anmeldenamen“: alter Name `demo_aaron.mayer48`, Name „Aaron Mayer“, neuer Name „kiesel“, wie in der Review. Für die drei Passwörter `kieselstein7`, `kiesel-birke-fluss` und `kiesel2024abc` gilt: Browser (`passwortFehler(pw, regelPersonBeimAbsenden(…))`) = Server (`passwortFehler(pw, { name, username: normalizeUsername(eingabe) })`). Das Urteil gleicht der Rechnung der Review (Namenssatz, `null`, Namenssatz). Dazu: Der Haken „nicht dein Name“ bleibt bei `kieselstein7` offen, „ Kie sel “ wird zu `kiesel`, ein leeres Feld (auch nur Leerzeichen) und fehlendes Recht geben die Person wie gelesen zurück, und ohne Recht gilt der alte Name (`aaronmayer2024` → Namenssatz, `kieselstein7` → `null`).
- Die Seite des Servers ist **nachgebaut**, nicht gelaufen. Dass die Aktion es so macht, belegen zwei Textprüfungen an `change-password/actions.ts`: `setOwnUsername` speichert `normalizeUsername(newUsername)`, und `passwortSetzen` liest `name, username` frisch und ruft `passwortFehler(pw, person)`.
- Gegenproben am echten Text (Ersetzung, übersetzt mit `ts.transpileModule`, geladen), jede „rot genau an“:
  - „alter Name“ (`return gelesen;`) → rot an 6: Browser=Server und Urteil für `kieselstein7` und `kiesel2024abc`, Haken, Form.
  - „Eingabe ungeformt“ (`username: eingabe`) → rot an 1: Form.
  - „Recht übergangen“ (`!darfAendern ||` gestrichen) → rot an 2: beide „ohne Recht“.
  - Trifft ein Anker nicht genau eine Stelle, wird eine eigene Prüfung rot.

**Befund 7: Teil I2** (`scripts/test-konto-der-seite.mjs`)
- `formularPruefung` am Syntaxbaum je Formular (`PasswortFormular`, `ConsentFormular`, `PhysioFormular`), vier Prüfungen je Formular:
  1. Der Standardexport nimmt die Prop `kontoId` (Objektmuster des ersten Parameters).
  2. `kontoId` ist sonst nirgends deklariert (Variable, Zustand, Parameter, Import) und wird nie zugewiesen (`=`, `??=`, `++` …).
  3. Jede Aktion ist aus ihrer Aktionsdatei importiert und wird mindestens einmal gerufen. Jeder Aufruf hat den Bezeichner `kontoId` als erstes Argument, und der Name wird sonst nirgends benutzt (nicht weitergereicht, nicht gebunden).
  4. Im Text ohne Kommentare (TS-Printer, `removeComments`) steht kein `.update(`, `.upsert(` oder `.insert(` (auch nicht als `["insert"]`) und kein `updateUser`.
- Gegenproben, jede rot genau an der genannten Prüfung:
  - Art 1 (Kennung nicht aus der Prop): `setzePasswort(user.id, …)` → Aufruf. Zwischenstand backend-1 (`useState("")` statt Prop) → Prop + Einzig. `stimmeZu((await …getUser()).data.user!.id)` → Aufruf. `kontoId = localStorage…` → Einzig. `const f = stimmeZu; f(kontoId)` → Aufruf. Aufruf entfernt → Aufruf.
  - Art 2 (Schreiben im Browser): `supabase.auth.updateUser` → Schreiben (Passwort). `profiles.update` → Schreiben (Consent). `consent_records.upsert` → Schreiben (Physio). `["insert"]` → Schreiben (Physio).
  - Gegenstücke, die an nichts rot werden dürfen: frontend prüft mit `passwortFehler(pw1, regelPersonBeimAbsenden(person, username, canSetUsername))`; ein Kommentar nennt `updateUser` und `.update(`. Bleibt frontend bei diesem Muster, bleibt I2 grün.
- Kopf der Datei („Teile“) und Kopf von Teil I („sieht nicht: Schreiben über den Browser-Client“) angepasst. Was I2 nicht sieht, steht in ihrem Kopf: ob page.tsx die Prop aus der Sitzung zeichnet (kein Test, nur in der Review gelesen), `.delete(`, `.rpc(`, `fetch` an PostgREST, Schreiben in einem importierten Hilfsbauteil, und was zur Laufzeit wirklich geschickt wird.

### Why
- Befund 1: Die Ursache war eine zweite Antwort auf die Frage „welcher Name gilt für die Regel“: im Browser der Name beim Öffnen, auf dem Server der gespeicherte. Die Antwort steht jetzt als reine Funktion neben der Regel in `lib/`. Sie nimmt die eine Normalisierung (`normalizeUsername`), die auch `setOwnUsername` nimmt, und ist testbar (die Skripte kompilieren kein JSX). Das Formular baut sie nicht nach.
- Befund 2: Ein Kommentar, der eine Sperre behauptet, lädt dazu ein, die Mindestlänge im Dashboard wegzulassen.
- Befund 7: Die Verdrahtung der Seite war die einzige Schicht ohne Kontrolle zwischen „Prop gezeichnet“ und „Aktion vergleicht“.

### Evidence
- `ZEIGE=1 node scripts/test-passwort.mjs` → `OK – 54 Pruefungen gruen`. Die drei Gegenproben rot (6), (1), (2) an den oben genannten Prüfungen (Ausgabe gelesen).
- `ZEIGE=1 node scripts/test-konto-der-seite.mjs` → `OK – 2395 Pruefungen gruen` (vorher 2359, +36 = 12 I2-Prüfungen + 12 Gegenproben + 12 Ankerprüfungen). Alle Zeilen „Gegenprobe I2“ gelesen: Zehn sind rot (je 1, der Zwischenstand 2) genau an den gemeinten Prüfungen, die zwei Gegenstücke rot (0). Ausgabe: `/private/tmp/claude-501/s/131675295891/scratchpad/zeige-konto.txt`.
- `npx tsc --noEmit` → keine Ausgabe.
- `node scripts/check.mjs passwort` → `GRUEN – tsc und 1 Testskripte (6.0 s)`.
- `node scripts/check.mjs zugang` → `GRUEN – tsc und 5 Testskripte (14.6 s)`.
- `node scripts/check.mjs konto` → `GRUEN – tsc und 1 Testskripte (90.0 s)`.
- `scripts/sicherheit/passwort-konto.mjs` gegen einen toten lokalen Port (`http://127.0.0.1:9`, Platzhalterschlüssel) → „Probe wertlos: fetch failed“, Exit 2. Die Module sind also mit dem neuen relativen Import gebaut und geladen, wie in backend-1. Gegen den Stack nicht gelaufen.
- Nicht gelaufen: das ganze `check.mjs`, `next build`, Gerät.

### Questions raised
none

### Blockers
none

### Blocked tool calls
none

### Für frontend
- `src/app/change-password/PasswortFormular.tsx`: `import { …, regelPersonBeimAbsenden } from "@/lib/zugang/passwort"`. Dann `const regelPerson = regelPersonBeimAbsenden(person, username, canSetUsername);` und diese Person in **beiden** Aufrufen verwenden: Z. 43 `passwortPunkte(pw1, regelPerson)` (die Haken) und Z. 97 `passwortFehler(pw1, regelPerson)` (der Satz beim Absenden). Bleibt einer der beiden beim alten `person`, widersprechen Haken und Ablehnung sich weiter.
- Teil I2 in `test-konto-der-seite.mjs` prüft das Formular jetzt am Text. Grün bleibt es, solange die Prop `kontoId` heißt, jede Aktion direkt mit `kontoId` als erstem Argument gerufen wird, `kontoId` nirgends sonst deklariert oder zugewiesen wird und im Code (nicht in Kommentaren) kein `.update(`, `.upsert(`, `.insert(` und kein `updateUser` steht. Nach dem Umbau `node scripts/check.mjs konto` laufen lassen.
- Nicht von mir (h-Befund 4 der Review, pre-existing): `setCanSetUsername(false)` nach einem gelungenen `setOwnUsername`. Mit Befund 1 wird der Fall seltener (die Regel lehnt jetzt schon im Browser ab), GoTrue kann aber weiter ablehnen.

### Für docs
- `ARCHITEKTUR.md` hat keine Zeile für `lib/zugang/passwort` (`grep passwortFehler|PASSWORT_MIN|Passwortregel` → 0). Vorschlag für eine Zeile: „Wie muss ein Passwort aussehen, und für welchen Namen gilt die Regel?“ → `lib/zugang/passwort`. Inhalt: `passwortFehler`/`passwortPunkte`; `regelPersonBeimAbsenden` (Name, wie `setOwnUsername` ihn speichert); bindet auf dem Server für Betreuer-Aktionen; `setzePasswort` prüft, sperrt aber nicht (Anmeldedienst direkt erreichbar, Mindestlänge im Dashboard). Prüfung: `scripts/test-passwort.mjs`.
- `ARCHITEKTUR.md` Z. 295, Prüfung von `test-konto-der-seite.mjs`: Teil I2 ergänzen. Die Grenze „die Importprüfung sieht kein Schreiben über den Browser-Client“ gilt für die drei Formulare nicht mehr (I2), sonst weiter.

### Tracker-Vorschläge für den Lead
- Befunde 2 und 7: mit diesem Durchgang erledigt (`fixed → ath-0qsa`), sobald committet.
- Befund 1: Die Regel ist erledigt, der Einbau im Formular liegt bei frontend. Danach Runde 2 nur dafür und ein Geräteschritt: erste Anmeldung, neuer Name „kiesel“, Passwort `kieselstein7` → Ablehnung schon im Browser, Haken offen, nichts gespeichert.

### Reste
Im Worktree nur die drei geänderten Dateien (`git status`: `scripts/test-konto-der-seite.mjs`, `scripts/test-passwort.mjs`, `src/lib/zugang/passwort.ts`). In der Sitzungsablage, nicht im Repo, liegt `/private/tmp/claude-501/s/131675295891/scratchpad/zeige-konto.txt` (ZEIGE-Ausgabe, ohne Daten). Die Mutanten von `test-passwort.mjs` schreibt das Skript in sein eigenes Temp-Verzeichnis (`mkdtemp`), wie schon die übersetzte Datei vorher.

## Frontend report — ath-0qsa (mit ath-i01o), Durchgang 1

### Did

**1. Die drei Seiten (Server zeichnet mit der Kennung der Sitzung, das Formular ruft die Aktion).** Muster `nickname/page.tsx`: `getClaims().sub`, ohne Sitzung `redirect("/login")`, kein `requireUser` (Schleife).
- `src/app/change-password/page.tsx` (jetzt Server) → neu `src/app/change-password/PasswortFormular.tsx` (Client, der alte Seitenkörper). Ruft `setOwnUsername(kontoId, …)` und `setzePasswort(kontoId, pw1)`. Kein `updateUser`, kein `profiles.update`, kein zweites `getUser` mehr.
- `src/app/consent/page.tsx` (jetzt Server, Text und `<SignOutForm formClassName …>` bleiben dort) → neu `src/app/consent/ConsentFormular.tsx` (Haken, Meldung, Knopf) → `stimmeZu(kontoId)`.
- `src/app/consent/physio/page.tsx` (jetzt Server, Text und `SignOutForm` bleiben dort; `CONSENT_VERSION` gelöscht, steht in der Aktion) → neu `src/app/consent/physio/PhysioFormular.tsx` → `stimmePhysioZu(kontoId)`.
- Die Aufteilung ist so gewählt, dass `scripts/test-entwurf-verdrahtung.mjs` unverändert gilt: Es liest `src/app/consent/page.tsx` und `…/physio/page.tsx` und verlangt dort `<SignOutForm formClassName`. Dazu bleibt der lange Text auf dem Server (weniger Client-JS), das Markup ist dasselbe (Formular als Fragment, kein Wrapper).
- Jedes Formular hängt `<TabKonto kontoId={…} />` ein (die Schicht aus ath-0ntu, wie `NicknameFormular`).
- Browser-Zugriff, der bleibt: nur Lesen. `PasswortFormular` liest beim Öffnen `profiles` (Vorbelegung Anmeldename, Regel „nicht dein Name“, `/expired` bei gesperrt, Satz bei Lesefehler), wie vorher. Kein Schreiben aus dem Browser auf den drei Seiten (`grep -n "\.update(\|\.upsert(\|\.insert(\|updateUser" src/app/change-password src/app/consent` → nur Kommentare in den Aktionen).
- Antwort ohne Ergebnis: jeder Aufruf ist `aktionsAntwort(await aktion(...).catch(() => null))` (Muster `AbsageZeile`). Eine leere Antwort (Sitzung beendet, Netz weg) wird `ok:false` mit „Ergebnis unbekannt. Bitte prüfen.“, nie Erfolg.

**2. Sitzung beendet, gesperrt, Profilzeile fehlt.**
- Sitzung beendet: Die Middleware schickt Seitenaufrufe auf `/login`; ein Aktionsaufruf bekommt 401 mit `x-action-redirect` → Next wechselt hart auf `/login` (die Antwort kommt als `undefined` an, also kurz „Ergebnis unbekannt“, dann `/login`). Die Aktionen liefern bei fehlendem Nutzer `ziel:"/login"` (Consent), die Seite folgt dem Ziel.
- Gesperrt: `/change-password` ersetzt beim Öffnen durch `/expired` (unverändert); beim Absenden gibt die Aktion `ziel:"/expired"` (Profil oder Merker PT403), die Seite folgt (`router.replace`). Consent: Satz „Dein Zugang ist abgelaufen …“ aus der Aktion, wie vorher.
- Profilzeile fehlt: Die Server-Seiten lesen kein Profil, also keine neue Umleitung. `/change-password` ohne Zeile zeigt wie vorher das Formular ohne Namensfeld; Absenden → `setzePasswort` „keine Zeile → weiter“ → `/` → Weiche → `/login` (bestehendes Verhalten der Weiche, nicht verändert).
- Keine Schleife: Keine der drei Seiten leitet auf `/` oder auf eine Seite um, die auf sie zurückführt; die einzige Umleitung ist `/login` bei fehlender Kennung (Middleware hat denselben Fall schon vorher abgefangen; bei ihrer Frist-Ausnahme landet man auf `/login`, das sie dann durchlässt). Gelesen gegen `src/app/page.tsx` (Weiche), `src/lib/auth.ts`, `src/lib/supabase/middleware.ts`.

**3. Passwort.** Es steht nur im Zustand von `PasswortFormular` (`pw1`, `pw2`). Nicht in Adresse (die Felder haben kein `name`; ein Absenden vor dem Laden des Skripts schickt nichts mit), Protokoll (kein `console.*` in den neuen Dateien), Entwurf (die Seite benutzt `components/entwuerfe` nicht), data-Attribut, Fehlermeldung (Sätze kommen von `passwortFehler` oder aus der Aktion). `autoComplete` unverändert: Anmeldename `username`, beide Passwortfelder `new-password`. Keine Felder geleert, kein Schreiben in `localStorage`.

**4. `FortschrittAnsicht.tsx` gegengelesen** (von backend verdrahtet). Jeder Aufruf übergibt `daten.kontoId`: `ladeAeltereBelastung(kontoId, …)` Z. 371 (aus Prop `kontoId={daten.kontoId}` Z. 1386), `ladeTagDetail(kontoId, …)` Z. 440 (Z. 1343), `ladeUebungEinheiten(kontoId, …)` Z. 1040 (Z. 1345). `daten.kontoId` kommt aus `profil.id` desselben Laufs (`fortschrittLaden.ts` Z. 214, 494). Die Absage `{ fehler }` erscheint an den drei `"fehler" in r`-Stellen als Satz: Tag-Detail und Historie als Karte mit dem Satz (Platzhalter und „Die Sätze … lassen sich nicht anzeigen“ stehen dabei nicht: `fehler` blendet den Platzhalter aus, und `daten` bleibt `null`), „Ältere Tage“ als Zeile unter der Liste. Es erscheint nirgends ein leeres Diagramm oder „keine Daten“; was darüber steht (Wert, Verlauf), stammt aus den Seiten-Eigenschaften der Seite (Konto der Seite), nicht aus der abgelehnten Aktion. Die Typen stimmen (`tsc`). **Offene Lücke, nicht geändert** (siehe Questions): `BelastungReiter.aeltere` ruft ohne `.catch`.

**5. `scripts/test-konto-der-seite.mjs`, Teil I:** in der Liste „die Prüfung sieht die Aktionen dieser Aufgabe“ drei Einträge ergänzt: `src/app/change-password/actions.ts#setzePasswort`, `src/app/consent/actions.ts#stimmeZu`, `…#stimmePhysioZu` (sonst nichts an der Datei).

### Why
- Beim Passwort ist ein Schreiben aus dem Browser mit der Kennung „von gerade eben“ eine Kontoübernahme (Plan). Eine Server-Aktion liest die Sitzung einmal und vergleicht; das Formular trägt nur die Kennung der Zeichnung. TabKonto ergänzt, was ein Vergleich in der Aktion nicht kann: Zeichnet der Server den Baum im alten Tab für das neue Konto, lädt der Tab neu.
- Im Formular zusätzlich: Liest `PasswortFormular` beim Öffnen die Sitzung und sie gehört nicht zur gezeichneten Kennung (`kontoDerSeitePasst`), steht `ANDERES_KONTO_SATZ`, und das Profil des anderen Kontos (Name, Anmeldename) wird nicht ins Formular gelesen. Ohne das bekäme ein alter Tab den Anmeldenamen des neuen Kontos vorbelegt.

### Vorher / Nachher der sichtbaren Sätze

Aussehen, Reihenfolge, Texte der Seiten, Haken, Knöpfe, Autocomplete und Meldungs-Karten sind unverändert (Phone 390×844 und iPad-Pro-Fenster angesehen). Sätze:

| Stelle | Vorher | Nachher |
|---|---|---|
| Passwort, Profil nicht lesbar | „Dein Profil konnte nicht gelesen werden. Bitte lade die Seite neu.“ | unverändert (Browser, beim Öffnen und Absenden) |
| Passwort: Regel, ungleich | Sätze von `passwortFehler`, „Die Passwörter stimmen nicht überein.“ | unverändert (Browser, sofort; der Server prüft die Regel zusätzlich) |
| Passwort, `updateUser` scheitert | `speicherFehler(...)` | derselbe Satz, jetzt aus der Aktion |
| Passwort, Merker scheitert, nicht gesperrt | still weiter auf `/` | unverändert (Aktion: `ok:true, ziel:"/"`) |
| Passwort, Merker oder Profil gesperrt (PT403) | Weiterleitung `/expired`, kein Satz | Weiterleitung `/expired`; bei gesperrtem Profil beim Absenden **neu** kurz davor: „Dein Zugang ist abgelaufen oder gesperrt. Nichts geändert.“ (Satz der Aktion) |
| Anmeldename gespeichert, Passwort scheitert | Satz des Fehlers, Name bleibt geändert | unverändert |
| **neu** Absage, anderes Konto angemeldet (alle drei Seiten, Anmeldename und Passwort) | — | „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“ (am Fehlerplatz der Seite) |
| **neu** bei Öffnen, Sitzung gehört schon einem anderen Konto (nur `/change-password`) | — | derselbe Satz, Profil des anderen Kontos wird nicht gelesen |
| **neu** Antwort ohne Ergebnis (Netz weg, Sitzung beendet) bei `setzePasswort` | (Browser: `updateUser`-Fehler oder Wurf) | „Ergebnis unbekannt. Bitte prüfen. Das Passwort kann schon geändert sein.“ |
| **neu** Antwort ohne Ergebnis bei `setOwnUsername` | — | „Ergebnis unbekannt. Bitte prüfen. Der Benutzername kann schon geändert sein.“ |
| **neu** Antwort ohne Ergebnis bei Zustimmung (beide Seiten) | (Browser: Fehler oder still) | „Ergebnis unbekannt. Bitte prüfen. Du kannst es noch einmal versuchen.“ |
| Consent, gesperrt | „Dein Zugang ist abgelaufen oder gesperrt. Bitte wende dich … Unten kannst du dich abmelden.“ | unverändert (aus der Aktion) |
| Consent / Physio, nicht gespeichert, 0 Zeilen | „Konnte nicht gespeichert werden. Bitte erneut versuchen.“ | unverändert (aus der Aktion) |
| Consent ohne Nutzer | Weiter auf `/login`, kein Satz, Knopf bleibt gesperrt | „Nicht angemeldet.“ steht kurz, dann `/login`; Knopf bleibt gesperrt |
| Physio, Teilerfolg, zweiter Klick | Nachweis steht, Schalter nach | unverändert (in der Aktion, backend-Tests) |

### Evidence
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- `node scripts/check.mjs konto` → `GRUEN – tsc und 1 Testskripte (131.2 s)`. `entwurf` → `GRUEN … 2 Testskripte (62.7 s)`. `zugang` → `GRUEN … 5 (11.5 s)`. `passwort` → `GRUEN … 1 (5.5 s)`. `aktion` → `GRUEN … 2 (5.5 s)`. `ladezeit` → `GRUEN … 1 (4.7 s)`. `design` → `GRUEN … 2 (6.6 s)`. `ladezeit` wurde nicht rot, also keine Zeile für das Budget zu melden. `node scripts/ladezeit/zaehle.mjs` lief ohne Ausgabe, Exit 0 (ob das „bestanden“ heißt, ist Sache von critical; ich habe die Ausgabe nicht gedeutet).
- Gegenprobe zu Teil I nicht selbst gemacht (die Datei gehört backend; nur die Liste wurde ergänzt, `konto` bleibt grün).
- **Nicht gelaufen:** `npx next build` (nicht gefordert), `npx next lint` (`next lint --dir …` startet nur den Einrichtungsdialog „How would you like to configure ESLint?“, es gibt keine ESLint-Konfiguration im Repo; ich habe ihn abgebrochen, Exit 1, es wurde nichts angelegt: `git status` zeigt nur die unten genannten Dateien).
- **Eigener Blick** (Dev-Server `scripts/stack-env.sh npm run dev -- -p 3131`, Anmeldung nur über `scripts/device-sign-in.sh`, kein Passwort getippt oder gelesen, `.lokal/konten.json` nicht geöffnet; kein Beweis, den gibt device):
  - `/change-password` (iPhone 12): Seite zeichnet, Regeln, Felder, Knopf wie vorher.
  - `/consent` (iPhone 12): Text, Haken, Knopf, „Ablehnen & abmelden“ wie vorher. **Absage geprüft:** Tab 1 auf `/consent` für Konto B (Athletin) gezeichnet und Haken gesetzt; in Tab 2 die Sitzungs-Cookies gelöscht (kein Abmelden) und als Konto A (Athlet) angemeldet; „Zustimmen“ in Tab 1 → am Fehlerplatz „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“, Knopf wieder frei.
  - `/consent/physio` (iPhone 12, dann iPad Pro): Text, zwei Haken, Knopf wie vorher. **Absage geprüft** wie oben (gezeichnet für `testerphysio`, Sitzung dann Athlet): derselbe Satz, Knopf wieder frei.
  - **Nicht geprüft:** Anmeldename und Passwort über die UI (hätte ein Passwort verlangt; das Skript des Leads deckt es ab); der Fall „Sitzung beendet → `/login`“ und „gesperrt“ nur aus dem Code gelesen, nicht im Browser; breites Fenster nur als „iPad Pro“ (die Liste der Geräte kennt keinen Desktop).

### Zustand der Demo-Daten
Keine Zeile geschrieben: Beide Absagen kamen zurück, bevor die Aktion eine Tabelle anfasste (der Satz erschien, `consent_accepted_at` und `consent_records` habe ich nicht gelesen, die Aktion lehnt vor jedem Zugriff ab, backend Teil Z/N). Geändert hat sich nur Anmeldedienst-Zustand durch meine Anmeldungen (Konten `demo_aaron.mayer48`, `demo_alina.krause81`, `testerphysio`: letzte Anmeldung, Sitzungen; eine Abmeldung von `demo_aaron.mayer48` über „Ablehnen & abmelden“). Das lässt sich nicht zurücknehmen und ist für das Zählen des Leads (`must_change_password`, `consent_accepted_at`, `consent_records`) ohne Wirkung. Dev-Server beendet (Port 3131 frei), beide Browser-Tabs geschlossen.

### Questions raised
- **Sitzung beendet in alten Tabs / Device-Schritt 1:** Meldet man sich in Tab 2 ab, lädt der Wächter (`components/entwuerfe/Waechter.tsx`, `storage`-Ereignis) Tab 1 neu und führt ihn auf `/login`: Der alte Tab mit dem Konto A bleibt so nicht stehen. Für den Device-Schritt „Tab 1 als A, in Tab 2 meldet sich B an“ taugt „Abmelden in Tab 2“ also nicht. Es ging (von mir so gemacht), indem in Tab 2 nur die Sitzungs-Cookies (`sb-…-auth-token`) per `orca eval` gelöscht und dann angemeldet wurde, ohne den Abmelden-Merker. Bitte in den Device-Schritten so benennen.
- **Lücke im Bestand, nicht angefasst (Umfang):** `FortschrittAnsicht.tsx` `BelastungReiter.aeltere` (Z. 367–375) ruft `ladeAeltereBelastung` ohne `.catch`; kommt `undefined` (Sitzung beendet) oder ein Wurf, wirft `"fehler" in r` bzw. der Aufruf, „Ältere Tage“ wird wieder frei, und es steht kein Satz da (Tag-Detail und Historie fangen das mit `.catch` ab). Die Absage `{ fehler }` selbst erscheint richtig. Vorschlag: Befund, Klasse h (S), `Files: src/components/training/fortschritt/FortschrittAnsicht.tsx`, Grund: nur bei beendeter Sitzung erreichbar, und die endet ohnehin auf `/login`.
- **Datenschutz (Art. 9) → critical:** Die Seite `/consent/physio` zeichnet für jedes angemeldete Konto (gesehen: Athlet), ohne Rollenprüfung, und `stimmePhysioZu` legt für jedes Konto einen Nachweis `physio-v2` an (bekannt aus backend). Verhalten wie vorher, nicht geändert.
- **Kommentar im Bestand:** `scripts/seed-demo.mjs` Z. 907 sagt „Fassung wie src/app/consent/physio/page.tsx“; die Fassung steht jetzt in `src/app/consent/actions.ts` (`PHYSIO_FASSUNG`). Pfad von storage; Wunsch an den Lead.
- **TabKonto auf den drei Seiten:** hinzugefügt (Plan nennt es als Muster). Ein Tab, der ohne Neuladen von einem Konto zum anderen wechselt (Abmelden und Anmelden in demselben Tab), lädt auf diesen Seiten einmal hart neu; das gilt schon für `/nickname` und `/training`. Wenn das auf diesen drei Seiten nicht gewollt ist, ist es die Zeile `<TabKonto …/>` in den drei Formularen.

### Blockers
none

### Blocked tool calls
none (kein Wächter hat einen Aufruf abgelehnt). `npx next lint --dir …` brach selbst ab (kein ESLint eingerichtet), das ist keine Sperre.

### Geänderte und neue Dateien
- geändert: `src/app/change-password/page.tsx`, `src/app/consent/page.tsx`, `src/app/consent/physio/page.tsx`, `scripts/test-konto-der-seite.mjs` (nur die eine Liste)
- neu: `src/app/change-password/PasswortFormular.tsx`, `src/app/consent/ConsentFormular.tsx`, `src/app/consent/physio/PhysioFormular.tsx`
- Reste: Screenshots nur im Temp-Ordner des Browsers (`/var/folders/…/orca-browser-screenshots/`, laufen ab), im Repo nichts.

### Tracker-Vorschläge für den Lead
- ath-0qsa/ath-i01o: erst schließen, wenn critical (Diff), die Probe `passwort-konto.mjs` am Stack und die Device-Schritte durch sind.
- Befund h (S) zu `BelastungReiter.aeltere` (siehe oben).
- Befund h (S) `scripts/seed-demo.mjs` Kommentar (siehe oben), falls nicht in diesem Durchgang mitgenommen.

## Frontend report — ath-0qsa, Durchgang 2 (Befunde 1, 4, 8 aus critical-1)

### Did
**Befund 1** (`src/app/change-password/PasswortFormular.tsx`): Import `regelPersonBeimAbsenden` (aus `@/lib/zugang/passwort`) und `normalizeUsername` (aus `@/lib/username`). Neu `const regelPerson = regelPersonBeimAbsenden(person, username, canSetUsername && !nameGespeichert);`. Diese Person gilt in beiden Stellen: die Haken (`passwortPunkte(pw1, regelPerson)`) und die Prüfung vor dem Absenden (`passwortFehler(pw1, regelPerson)`). Das Formular prüft also gegen den Namen, der gespeichert wird, und lehnt ab, bevor etwas gespeichert ist. Die Regel selbst ist nicht nachgebaut, die Antwort kommt aus `lib/`.

**Befund 4** (selbe Datei): Neuer Zustand `nameGespeichert`. Nach `r.ok` von `setOwnUsername` wird er true, das Feld zeigt den gespeicherten (normalisierten) Namen (`setUsername`), und `person.username` wird auf ihn gesetzt, damit die Regel mit ihm weiterläuft. Der Aufruf lautet jetzt `if (canSetUsername && !nameGespeichert && username.trim())`. Ein zweites Absenden ruft `setOwnUsername` also nicht mehr. Das Feld ist danach `readOnly`. Das ist meine Zutat: sonst würde eine weitere Eingabe still verworfen, und das Feld zeigte einen Namen, der nicht gilt. Das Feld bleibt sichtbar (`canSetUsername` bleibt true), damit es den gespeicherten Namen zeigt.

**Befund 8** (`src/components/konto/TabKonto.tsx`): Im Kopf „WO ER STEHT“ steht ein Eintrag für `change-password/PasswortFormular`, `consent/ConsentFormular` und `consent/physio/PhysioFormular`, mit dem Hinweis, dass sie nur noch über Server-Aktionen schreiben und ausserhalb von /training liegen. Nur Kommentar.

### Why
Befund 1: Haken ✓ im Browser und Absage des Servers widersprachen sich, wenn der neue Anmeldename im Passwort steckt, und der Name war dann schon gespeichert. Befund 4: Ohne das Merken hing das Formular nach einem Teilerfolg bis zum Neuladen auf „Änderung des Benutzernamens nicht erlaubt.“. Befund 8: der Kopf zählte die Einbaustellen nicht vollständig auf.

### Evidence
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- `node scripts/check.mjs passwort` → `GRUEN – tsc und 1 Testskripte (3.0 s)`.
- `node scripts/check.mjs entwurf` → `GRUEN – tsc und 2 Testskripte (56.6 s)`.
- `node scripts/check.mjs design` → `GRUEN – tsc und 2 Testskripte (5.1 s)`.
- **`node scripts/check.mjs konto` → ROT, 1 von 2395 Prüfungen:**
  `FAIL Gegenprobe I2: Anker trifft genau eine Stelle in PasswortFormular (const regel = passwortFehler(pw1, person);)  erwartet 1  erhalten 0`.
  Ursache: `scripts/test-konto-der-seite.mjs` Z. 1809 (backend) bildet das Gegenstück „heiles Formular“ aus dem **alten** Text `const regel = passwortFehler(pw1, person);` und ersetzt ihn durch den Aufruf mit `regelPersonBeimAbsenden(person, username, canSetUsername)`. Diesen Text gibt es nach der Änderung nicht mehr, der Anker trifft keine Stelle, und das Skript wird an der eigenen Ankerprüfung rot, nicht an einer inhaltlichen. Alle anderen 2394 Prüfungen, darunter die echten I2-Prüfungen am neuen Formular (Prop `kontoId`, kein Schreiben im Browser, Aktionen mit `kontoId`), sind grün. Die Datei gehört backend, ich habe sie nicht angefasst. Behebung (backend): Anker und Ersatz in Z. 1809 an den neuen Text anpassen (`passwortFehler(pw1, regelPerson)`; das Gegenstück muss weiter grün bleiben). Ich habe bewusst nicht den alten Text im Formular stehen lassen, denn der prüfte gegen `person` und brächte den Befund 1 zurück.
- Nicht gelaufen: `next build`, Gerät. Aussehen ändert sich nicht (ausser `readOnly` am Namensfeld nach dem Speichern, nicht angesehen).

### Questions raised
- `konto` ist rot wegen des Ankers in `scripts/test-konto-der-seite.mjs` Z. 1809 (backend). Wer passt ihn an, backend in einem kleinen Durchgang? Ich habe nicht mehr gefragt, weil die Frage im Bericht steht und die Datei nicht meine ist.

### Blockers
Der Lauf `check.mjs konto` bleibt rot, bis backend den Anker angepasst hat. Die Änderung am Formular ist sonst fertig.

### Blocked tool calls
none

### Geänderte Dateien
`src/app/change-password/PasswortFormular.tsx`, `src/components/konto/TabKonto.tsx`. Keine neuen Dateien, nichts zu entfernen.

## Documentation report — ath-0qsa (mit ath-i01o), Durchgang 1

Did:
- `ARCHITEKTUR.md`
  - Zeile „Gehört die Seite, von der eine Aktion kommt …“ (Zyklus-Tabelle): neue Aufrufer in der Liste (`setOwnUsername`, `setzePasswort`, `stimmeZu`, `stimmePhysioZu`, die drei Leseaktionen der Leistungsseite, `loadBookedSlots`). Neuer Absatz „Passwort, Anmeldename, Einwilligung und Leistungsseite“ mit Ablauf von `setzePasswort`, Zustimmung (Nachweis vor Schalter, Teilerfolg, zweiter Klick), Leseaktionen mit `ANDERES_KONTO_LESEN_SATZ`, den neuen Server-Seiten mit Prop `kontoId` und `TabKonto`, „Was ein Mensch sieht“ (Absagesätze, „Ergebnis unbekannt“, Sperrschicht, schreibgeschützter Anmeldename, andere Geräte werden abgemeldet wie vorher, lokal gemessen), der Probe `scripts/sicherheit/passwort-konto.mjs` und den Grenzen. „Noch ohne Vergleich“ nennt nur noch ath-at3d; Teil I nennt die drei Formulare als Ausnahme von „Schreiben im Browser“; Prüfung um Teil P, Teil I2 und `test-passwort.mjs` ergänzt.
  - Zeile „Hat die Datenbank dieses Konto gesperrt …“: Aufrufer von `zugangGesperrt` und `eigenesProfil` angepasst (Consent und Passwort jetzt auf dem Server, im Browser nur noch `PasswortFormular`).
  - Neue Zeile am Ende der Tabelle „Wer ist das, und was darf er?“: „Wie muss ein Passwort aussehen, und für welchen Namen gilt die Regel?“ → `lib/zugang/passwort` (wie backend-2 vorschlug; sagt auch, dass die Regel für das eigene Passwort nicht sperrt).
- `docs/aenderungen.md`: eine Zeile für `task/ath-0qsa-anmeldung-konto`, 1223 Zeichen in der Spalte „Was“ (gezählt mit awk), mit der Marke **„Gerät: folgt (Lead ergänzt).“**
- `docs/grosses-update.md`: Abschnitt „ath-0qsa“ vor „3. Nach dem Update“: keine Migration, Code mit Schritt 3, was HG danach prüft (erste Anmeldung eines Testkontos, eine Zustimmung), alter Tab bleibt bis zum Neuladen alt, Grenzen.
- `docs/fehlerarchiv.md`: drei Zeilen am Ende (zweite Antwort: Regel gegen alten/neuen Namen; Prüfwerkzeug ohne Zähne: Verdrahtung der Formulare; Behauptung statt Rechnung: Kommentar „gesperrt“). Musternamen aus der Tabelle der Projektregeln.
- `docs/datenschutz/**`: nicht angefasst; `grep` fand dort keine Stelle, die sagt, wo die Zustimmung geschrieben wird.

Why:
- Diff `entwicklung...HEAD` (18 Dateien) gegen die Berichte backend-1/2, frontend-1/2, critical-1/2 und die Ausgabe der Probe (`probe-0qsa.txt`) gelesen; Namen mit `git grep` geprüft (`regelPersonBeimAbsenden`, `istNamensPasswort`, `istZuEinfach`, `normalizeUsername`, `PHYSIO_FASSUNG`, `nameGespeichert`, `ANDERES_KONTO_LESEN_SATZ`, die Exporte der vier Aktionsdateien).
- Zahlen: nur aus den Berichten übernommen (PASSWORT_MIN 10 im Quelltext gelesen; Cookie, Token und Statuscodes aus der Probe). Keine Prüfungszahlen der Testskripte genannt, weil die Berichte vor den letzten Korrekturen entstanden.
- Punkt 4 des Briefs (Skript des Leads im Browser) steht in `aenderungen.md` als Angabe des Leads; ich habe ihn nicht selbst gesehen.

Evidence:
- `node scripts/check.mjs migrations` → GRUEN – tsc und 1 Testskripte (8.8 s)
- `node scripts/check.mjs belege` → GRUEN – tsc und 1 Testskripte (8.8 s)
- `node scripts/check.mjs konto` → GRUEN – tsc und 1 Testskripte (149.4 s)
- Kein `next build`, kein GitHub-Lauf (ath-ruq), kein Gerät.

Left for the lead:
- `docs/aenderungen.md`: **„Gerät: folgt (Lead ergänzt)“** durch das Ergebnis des Geräte-Durchgangs ersetzen. Die Angabe „Lead (Skript, Browser, lokal)“ ebenfalls vom Lead bestätigen.
- Der Datumsvermerk „(30.12.)“ der Zeile steht; kein Wort wie „gemergt“ oder „CI grün“.
- `docs/grosses-update.md`, Abschnitt „ath-0ntu“: dessen Grenzensatz „… vergleichen noch nicht (ath-0qsa)“ ist durch den neuen Abschnitt überholt. Ich habe ihn als geschichtlichen Stand gelassen.

Task summary (draft for HG):
- Ein alter Tab konnte nach einem Kontowechsel Passwort, Anmeldenamen und Zustimmungen des inzwischen angemeldeten Kontos ändern und zeigte dessen Trainingswerte auf der Leistungsseite. Das lehnt die App jetzt ab: „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert.“ (Leistungsseite: „… Bitte lade die Seite neu.“).
- Die drei Seiten (neues Passwort, Zustimmung, Physio-Zustimmung) schreiben über Server-Aktionen; Aussehen unverändert, die Sperrschicht aus ath-0ntu liegt auch darüber.
- Neu sichtbar: Das Passwort wird auch auf dem Server geprüft (gegen den Namen, der gespeichert wird), eine leere Antwort heißt „Ergebnis unbekannt“, der gespeicherte Anmeldename ist danach schreibgeschützt. Ein geändertes Passwort meldet andere Geräte ab wie vorher (lokal gemessen; die echte Instanz ist ungeprüft).
- Du prüfst nach dem großen Update: erste Anmeldung eines Testkontos (Handy) und eine Zustimmung (Physio auf `/consent/physio`). Keine Migration. Ein vor dem Update geladener Tab bleibt alt bis zum Neuladen.
- Offen: Rolle bei der Zustimmung (ath-3ir3, **Frage an dich**: ein Athlet kann über die getippte Adresse die Physio-Zustimmung geben, nur für sich, wie schon vorher), ath-pduq, ath-rlx8, ath-4yfu, ath-at3d. Geräte-Durchgang läuft noch.

Questions raised:
- `docs/datenschutz/**` nennt nicht, wo die Zustimmung geschrieben wird; nichts zu ändern. ath-3ir3 (Rolle bei der Zustimmung) ist HGs Entscheidung als Compliance-Owner und steht in ARCHITEKTUR, `aenderungen.md` und `grosses-update.md` als offen.
- `scripts/seed-demo.mjs` Z. 907 sagt „Fassung wie src/app/consent/physio/page.tsx“; die Fassung steht jetzt in `src/app/consent/actions.ts` (frontend-1). Pfad von storage, nicht meiner; Wunsch an den Lead (Befund h).
- `docs/befunde.md`: keine Zeile zu diesem Task geprüft, weil ich nicht nach einem `B-…` zu ath-0qsa gesucht habe; falls der Lead eine kennt, gehört der Statusvermerk in die Zeile.

Blocked tool calls: none. (Zwei Edit-Aufrufe ohne Wirkung, weil ich alten und neuen Text gleich geschrieben hatte und ein dritter, dessen Text nicht vorkam: eigener Fehler, nichts geändert.)

## Critical review — ath-0qsa (mit ath-i01o)
Reviewing: diff `entwicklung...HEAD` at f9b058d2337bfa8df3ce73d7dc07f4c437c821d6, depth deep, round 1
Verdict: concerns

Findings:
  - src/app/change-password/PasswortFormular.tsx:31,94,99 (zusammen mit src/app/change-password/actions.ts:174–180) — Problem: Der Browser prüft die Passwortregel gegen den Anmeldenamen von vorher (`person` aus dem Lesen beim Öffnen), der Server in `setzePasswort` gegen den Namen, den `setOwnUsername` im selben Absenden gerade gespeichert hat. Ein Passwort aus dem neuen Anmeldenamen besteht im Browser (alle drei Haken ✓) und wird vom Server abgelehnt: „Das Passwort darf nicht aus deinem Namen bestehen.“ Dann ist der Anmeldename schon geändert und `can_set_username` false. Das Formular hält `canSetUsername` aber weiter auf true, also ruft jedes weitere Absenden erst `setOwnUsername`, und das antwortet „Änderung des Benutzernamens nicht erlaubt.“. Das geht so weiter bis zum Neuladen. Vor dem Diff gelang derselbe Fall, weil GoTrue keine Namen prüft. · Trigger: Erste Anmeldung eines Athleten mit `can_set_username`. Er trägt den neuen Anmeldenamen „kiesel“ ein, als Passwort „kieselstein7“ oder „kiesel2024abc“ (alter Name zum Beispiel „demo_aaron.mayer48“). Mit Node nachgerechnet (Ausgabe unter Evidence): Der Browser antwortet `null`, der Server „Das Passwort darf nicht aus deinem Namen bestehen.“ · Fix: Im Formular gilt die Regel für den Namen, der gespeichert wird: `const regelPerson = canSetUsername && username.trim() ? { ...person, username: normalizeUsername(username) } : person;` (aus `lib/username`, rein, ohne Importe), und zwar für `passwortPunkte` und `passwortFehler`. Damit stimmen Haken und Ablehnung überein, bevor etwas gespeichert wird. Verfestigt sich der Zustand nach einem Teilerfolg (pre-existing, siehe h-Befund 3), nicht mitmachen. · Owner: frontend · Class: a — Ein Athlet mit `can_set_username` erreicht das bei der ersten Anmeldung: Haken ✓ und Ablehnung widersprechen sich, der Name ist gespeichert, das Passwort nicht, und das Formular hängt bis zum Neuladen. Das bricht das Kriterium „Erste Anmeldung … läuft für jede Rolle wie vorher“. · In diff: yes

  - src/lib/zugang/passwort.ts:9–15 — Problem: Der neue Kopf sagt „Gesperrt wird auf dem Server: … seit ath-0qsa auch das eigene Passwort“. Das stimmt nicht. Jede angemeldete Sitzung kann mit dem öffentlichen Schlüssel weiter direkt `PUT /auth/v1/user` rufen (der Browser-Client ist da, `supabase.auth.updateUser`), an `setzePasswort` vorbei. Die Regel bindet also nur, wer die Seite benutzt. Verbindlich bleibt die Mindestlänge im Dashboard, wie der alte Kopf sagte („sie SPERRT nicht“). · Trigger: Lesen des Kommentars, und darauf bauen (etwa: keine Mindestlänge im Dashboard nötig). · Fix: Satz zurück auf „hilft, sperrt nicht für Aufrufe am Anmeldedienst vorbei; die Mindestlänge im Dashboard muss zu PASSWORT_MIN passen“, der Hinweis auf die Server-Prüfung in `setzePasswort` darf bleiben. · Owner: backend · Class: h — Ein Kommentar, der eine Sperre behauptet, die es nicht gibt. Erreichbar ist dadurch nichts, nur das eigene Passwort ohne die Regel, wie vorher. · In diff: yes

  - src/components/training/fortschritt/FortschrittAnsicht.tsx:367–375 (`BelastungReiter.aeltere`) — Problem: Klasse bestätigt, nur den Ablauf berichtige ich gegenüber frontend. Wirft der Aufruf (Netz weg), läuft `setLaedt(false)` nie, und der Knopf „Ältere Tage“ bleibt **gesperrt**, ohne Satz (frontend schrieb „wird wieder frei“). Kommt `undefined` (Sitzung beendet), wird der Knopf frei, `"fehler" in r` wirft, auch hier ohne Satz. Keiner der beiden Wege zeigt fremde Werte oder „keine Daten“: Die Liste wächst einfach nicht. Die Absage `{ fehler: ANDERES_KONTO_LESEN_SATZ }` erscheint richtig als Zeile. Der fehlende `.catch` stand schon vor dem Diff da; der Diff hat nur `kontoId` ergänzt. · Trigger: Athlet am Handy mit wackligem Netz tippt „Ältere Tage“. · Fix: `const r = aktionsAntwort`-artig absichern: `await ladeAeltereBelastung(...).catch(() => null)`, dann bei `!r || !("eintraege" in r)` einen Satz zeigen, `setLaedt(false)` in `finally`. · Owner: frontend · Class: h — kein falscher Wert, keine Grenze überschritten, Neuladen behebt es. Der Fall ist alt und nur am Rand der Aufgabe. · In diff: yes (Zeile berührt, Fehler pre-existing)

  - src/app/change-password/PasswortFormular.tsx:107–113 (pre-existing, Ergänzung zu Befund 1) — Problem: Nach einem Teilerfolg (Anmeldename gespeichert, Passwort abgelehnt, auch durch GoTrue: schwach, bekannt aus Datenleck, bisheriges) bleibt `canSetUsername` true. Jedes weitere Absenden scheitert an „Änderung des Benutzernamens nicht erlaubt.“, bis die Seite neu geladen wird. · Trigger: GoTrue lehnt das Passwort ab, nachdem der Name gespeichert ist. · Fix: nach `r.ok` von `setOwnUsername` `setCanSetUsername(false)` (oder den gespeicherten Namen merken und den Aufruf überspringen). · Owner: frontend · Class: h — so schon vor dem Diff (Bericht backend Abschnitt 1, „Teilerfolge“). Wer neu lädt, kommt weiter, und der Plan hält das Verhalten bei Teilerfolg fest. · In diff: yes (Datei neu, Verhalten übernommen)

  - src/lib/zugang/passwort.ts:110–111 (`speicherFehler`, pre-existing) — Problem: Antwortet der Anmeldedienst mit einem Netz- oder Gatewayfehler, nachdem er das Passwort schon geändert hat (502/503/504, `AuthRetryableFetchError`, von auth-js zurückgegeben, nicht geworfen: `GoTrueClient.js` Z. 2767–2771 gelesen), steht da „Speichern hat nicht geklappt (Verbindung?). Bitte noch einmal versuchen.“. Das kann falsch sein, und der Merker bleibt true. Der nächste Versuch mit demselben Passwort sagt „Das ist dein bisheriges Passwort“, mit einem anderen gelingt er. Ausgesperrt wird niemand. Bricht die Strecke Browser↔Server, ist die Antwort ehrlich („Ergebnis unbekannt. Bitte prüfen. Das Passwort kann schon geändert sein.“). · Trigger: Zeitüberschreitung am Gateway vor GoTrue. · Fix: Bei `name === "AuthRetryableFetchError"` (oder Status 0/5xx) einen „unbekannt“-Satz wie im Formular. · Owner: backend · Class: h — derselbe Satz wie vorher im Browser, selten und ohne Folgeschaden. · In diff: no (Funktion unverändert, jetzt vom Server gerufen)

  - src/app/consent/actions.ts:21,113–118 und :73–81 (Frage 2, pre-existing) — Problem: Keine Aktion prüft die Rolle. (a) Jedes angemeldete Konto, auch ein Athlet, U19 möglich, kann über `/consent/physio` zustimmen. Es bekommt einen Nachweis `physio-v2` mit `role_scope: "physio"` (falscher Inhalt: Die Spalte heißt „Rolle zum Zeitpunkt der Zustimmung“, 0077 Z. 18) und `consent_accepted_at`. Damit überspringt es die allgemeinen Bedingungen samt Bestätigung „Volljährigkeit bzw. Einwilligung meiner Erziehungsberechtigten“. (b) Umgekehrt öffnet ein Physio über `/consent` seinen Zugang ohne Physio-Nachweis. `lib/auth.ts:79` und `app/page.tsx` schauen nur auf `consent_accepted_at`, und `consent_records` liest außer der Aktion niemand (grep: nur 0077, 0167, die Aktion). Rechte gibt der Nachweis keine (RLS nur eigene Zeile, kein Leser in einer Policy), es geht also nichts über eine Grenze. Beides ging vorher genauso und geht weiter direkt über PostgREST (eigene Profilzeile). Ein Rollenvergleich nur in der Aktion schlösse es also nicht. · Trigger: Adresse von Hand eintippen. · Fix: HG entscheidet. Technisch: `stimmeZu` lehnt `role = 'physio'` ab, `stimmePhysioZu` alles andere, dazu storage: `consent_accepted_at` nur über eine Funktion oder einen Trigger setzbar, der für Physios den Nachweis verlangt. · Owner: backend + storage (Entscheidung HG, Compliance-Owner) · Class: h — Wer es erreicht, muss es absichtlich tun, und nur für das eigene Konto. Keine Daten über eine Grenze, so schon vor dem Diff. Hält HG den Nachweis für eine Pflicht (Art. 9, Bestätigung der Erziehungsberechtigten), ist es ein Fall für einen Compliance-Durchgang, nicht für diese Aufgabe. · In diff: yes (Aktionen neu, Verhalten übernommen)

  - scripts/test-konto-der-seite.mjs (Teil I) und die drei Formulare — Problem: Kein Test sieht die Verdrahtung der Seiten. (a) Holten die Formulare `kontoId` wieder aus `supabase.auth.getUser()` im Browser (genau der Zwischenstand, den backend in `page.tsx` eingebaut hatte), käme der Befund vollständig zurück: Die Kennung „von gerade eben“ besteht den Vergleich. `check.mjs konto` bliebe grün, und die Probe des Leads ruft die Aktion direkt, nicht die Seite. (b) Käme in ein Formular ein Schreiben über den Browser-Client zurück (`updateUser`, `profiles.update`, `consent_records.upsert`), bliebe ebenfalls alles grün. Teil I sieht nur Server-Aktionen, und „die Prüfung sieht die Aktionen dieser Aufgabe“ wird nur rot, wenn der Import der Aktion ganz wegfällt. Heute ist beides richtig verdrahtet (gelesen: `kontoId` kommt nur aus der Prop, die Prop aus `getClaims().sub` in `page.tsx`, kein Schreibaufruf im Browser). Gerät Schritt 1 deckt Anmeldename und Zustimmung ab, das Passwort teilt sich die Variable mit dem Anmeldenamen. · Trigger: eine spätere Änderung an den Formularen. · Fix: In Teil I eine statische Prüfung je Formular (`PasswortFormular`, `ConsentFormular`, `PhysioFormular`): Aktion mit dem Bezeichner der Prop `kontoId` aufgerufen, kein `.update(`/`.upsert(`/`.insert(`/`auth.updateUser` im Text. Dazu je eine Gegenprobe (Kennung aus `user.id`, `updateUser` eingefügt). · Owner: backend (Testskript) · Class: h — Eine Prüfung, die stärker sein könnte. Heute ist nichts erreichbar. · In diff: yes

  - src/components/konto/TabKonto.tsx:18–28 (outside the list) — Problem: Der Kopf „WO ER STEHT“ zählt die Einbaustellen auf, die drei neuen fehlen: `change-password/PasswortFormular`, `consent/ConsentFormular`, `consent/physio/PhysioFormular`. · Trigger: der nächste, der wissen will, wo die Sperre greift. · Fix: drei Zeilen. · Owner: frontend · Class: h — Wortlaut. · In diff: no (Datei nicht im Diff, Einbau im Diff)

Class closed: n/a

Evidence:
  Gelesen, je Punkt aus Plan und Brief:
  - **Passwort (Plan Punkt 1, Brief 1).** `setzePasswort`/`passwortSetzen` (actions.ts:144–194): `getUser` → Vergleich (Z. 159) → Profil → Regel → `updateUser` → Merker. Geschrieben wird nur mit dem Client dieser Anfrage, kein Dienstschlüssel. Die Kennung kann zwischen `getUser` und `updateUser` nicht wechseln, beide lesen die Cookies derselben Anfrage (auth-js `_updateUser` Z. 2734–2774 gelesen: `_useSession` liest aus dem Speicher dieser Anfrage, `PUT /user` mit dessen Token). Wo das Passwort nicht hingeht: Antworten sind nur feste Sätze (`passwortFehler`, `speicherFehler`, Konstanten). Den Wurf protokolliert `guard` (actionGuard.ts:381) nur mit Vorgang und `codeVon` (Name per Regex, nie die Meldung). `onError` nimmt die Meldung nicht. Das Formular verwirft Würfe mit `.catch(() => null)`. Die Felder haben kein `name`, ein Absenden ohne Skript schickt also nichts in die Adresse, die Ziele `/`, `/expired` sind ohne Abfrage. Kein `components/entwuerfe`, kein Storage; `Waechter`, `DecimalCommaNormalizer` und `TabKonto` lesen keine Feldwerte (grep). Ergebnis: Auf keinem gelesenen Weg kommt das Passwort in Antwort, Protokoll, Fehlerobjekt, Adresse oder Entwurf. Ehrlichkeit bei verlorener Antwort: Browser↔Server ja, Server↔GoTrue nein (h-Befund 5, pre-existing). Kein Weg setzt ein fremdes Passwort: Probe des Leads (`probe-0qsa.txt`), Schritt 1 ok (A und B behalten das alte Passwort, kein Cookie), Gegenprobe 3 erkannt. „Sitzung bleibt gültig wie vorher“: gemessen 1 Cookie geschrieben, Zugangstoken dasselbe, Erneuern B1 → 200. Ein zweites Gerät B2 → 400: Andere Sitzungen fallen beim Passwortwechsel weg. Das entscheidet GoTrue und war mit dem Browser-`updateUser` genauso (lokal gemessen, `secure_password_change = false` lokal, echte Instanz ungeprüft).
  - **Zustimmungen (Plan Punkt 3, Brief 2).** `zustimmen`/`physioZustimmen`: Vergleich vor jeder Tabelle, Nachweis vor Schalter, `ignoreDuplicates` (kein zweiter Nachweis), 0 Zeilen beim Schalter → Satz (kein Erfolg), Teilerfolg → zweiter Klick holt den Schalter nach (Test P, und der Fall „Physio zweiter Klick“ läuft gegen den Zustand des ersten Laufs). Nie für das falsche Konto: `user.id` aus der Sitzung, Absage bei anderer `kontoId`. Eine behauptete, aber nicht gespeicherte Zustimmung zeigt die Seite nie: Sie sagt nirgends „gespeichert“, Erfolg führt auf `/`. Pre-existing, kein Befund: `stimmeZu` ohne `.select` hielte 0 geänderte Zeilen für Erfolg, dann ginge es still zurück auf `/consent`. Wie vorher im Browser, ein Fall, in dem RLS die eigene Zeile nicht trifft, ist nicht bekannt.
  - **Umleitungen (Plan Punkt 2, Brief 3)** gegen `middleware.ts`, `app/page.tsx`, `lib/auth.ts`, `login/`, `expired/` gelesen. Ohne Sitzung: Middleware → `/login`, rendert. Gesperrt: `/` → `/expired`; `/change-password` liest beim Öffnen → `/expired`; Zustimmung → Satz. `/expired` leitet nicht um. Profilzeile fehlt: `/` → `/login` → Middleware → `/` ist eine Schleife, aber eine bekannte (**ath-6aw**, deferred h), die der Diff weder erzeugt noch verschlimmert. Die drei Seiten lesen kein Profil. Lesen gescheitert: `/` wirft auf `error.tsx`, Passwort zeigt den Satz. `getClaims` scheitert kurz (Auth gestört): höchstens ein Sprung nach `/login`. Läuft die Frist der Middleware ab, lässt sie mit Cookie durch, `/login` rendert, eine stabile Schleife habe ich nicht gefunden. Dasselbe Muster hat `nickname/page.tsx` schon. `TabKonto` lädt nur bei einem Kontowechsel neu, der Modulwert verfällt beim Neuladen (ath-0ntu).
  - **Leseaktionen (Brief 4).** Alle vier vergleichen direkt nach `requireUser` und antworten `{ fehler }`. Einzige Einbaustelle `training/fortschritt/page.tsx` (grep). `TagDetail` und `HistorieDetail` zeigen den Satz und blenden die Platzhalter aus. `loadBookedSlots` hat keinen Aufrufer (grep). Eine Absage sieht nie wie „keine Daten“ aus. `BelastungReiter.aeltere`: h bestätigt, Ablauf berichtigt (Befund 3).
  - **Tests (Brief 6).** `node scripts/check.mjs konto` → „Typen … ok · Tests (1) · GRUEN – tsc und 1 Testskripte (59.4 s)“. In diesem grünen Lauf stecken die eingebauten Gegenproben, die rot werden **müssen**, und zwar genau an den genannten Prüfungen („rot genau an …“): Z/N/E/S je neue Aufrufstelle, P1–P7, Teil I „erledigter Befund wieder in den Ausnahmen“ (rot an zwei Prüfungen) und „Leseaktion weder Fall noch Ausnahme“ (rot an UNGEKLAERT). Gegenproben, die nicht rot würden, ließen den Lauf rot werden. Damit hat jede neue Prüfung an der Aktion Zähne. Gelesen und für tragfähig befunden: P „kein Text“ (Zahl) und „fehlt“. Ohne die Zeile `typeof passwort === "string"` würfe `istNamensPasswort` (`pw.toLowerCase`), `guard` gäbe UNBEKANNT, und die Prüfung würde rot (nachgedacht, nicht mutiert). Zähne fehlen an der Seite (Befund 7). Probe `passwort-konto.mjs`: `pruefe` gibt nur Wahrheitswerte und Sätze aus, auch im FAIL-Fall (Z. 308, 318–361 gelesen), kein Passwort und kein Token.
  - Rechnung zu Befund 1, `node --experimental-strip-types <scratch>/regel-neuer-name.mjs src/lib/zugang/passwort.ts`:
    `{"pw":"kieselstein7","browser_alter_name":null,"browser_haken":"laenge:true name:true einfach:true","server_neuer_name":"Das Passwort darf nicht aus deinem Namen bestehen."}`
    `{"pw":"kiesel-birke-fluss","browser_alter_name":null,…,"server_neuer_name":null}`
    `{"pw":"kiesel2024abc","browser_alter_name":null,…,"server_neuer_name":"Das Passwort darf nicht aus deinem Namen bestehen."}`
    Dass `setzePasswort` den neuen Namen liest, folgt aus dem Code: `setOwnUsername` schreibt `profiles.username` mit dem Dienstschlüssel (actions.ts:85–89), bevor das Formular `setzePasswort` ruft (PasswortFormular.tsx:107–122), und `passwortSetzen` liest `name, username` frisch (Z. 164). Das Hängen danach folgt aus `setOwnUsername` Z. 57–59 (`!can_set_username` vor dem Vergleich mit dem gleichen Namen).
  - Repo unberührt: `git status --untracked-files=all --short` → keine Ausgabe. Nicht mutiert (siehe Not checked).

  **Was ein Nutzer sieht und der Plan nicht nennt (Brief 5; der Plan sagt „Aussehen unverändert“, „Leistungsseite und Terminliste zeigen bei Absage den Satz“, „Sätze zu gesperrtem Zugang unverändert“):**
  1. **Sperrschicht und hartes Neuladen von `TabKonto`** auf allen drei Seiten: „Inzwischen ist ein anderes Konto angemeldet.“ mit Knopf „Neu laden“, wenn der Server die Seite in diesem Tab für ein anderes Konto zeichnet. Aus dem Code, nicht ausprobiert: Ohne sie öffnet sich die Kontoübernahme wieder über eine weiche Navigation. Nehmen wir an, im alten Tab von A führt ein Klick zu `requireUser` mit B's Cookies → `redirect("/change-password")` → Seite für B gezeichnet, `kontoId` = B, und der Vergleich besteht. Dann ist sie „zum Erreichen des Ziels nötig“, sie steht aber nicht im Plan.
  2. `/change-password` beim Öffnen: `ANDERES_KONTO_SATZ`, Anmeldename nicht vorbelegt, wenn die Sitzung schon einem anderen Konto gehört.
  3. Neuer Satz bei lesenden Absagen: „Inzwischen ist ein anderes Konto angemeldet. Bitte lade die Seite neu.“ (`ANDERES_KONTO_LESEN_SATZ`). Der Plan kennt nur „den Satz“, den es schon gibt.
  4. Passwort, Profil beim Absenden gesperrt: neu der kurze Satz „Dein Zugang ist abgelaufen oder gesperrt. Nichts geändert.“ vor `/expired`. Das weicht von „Sätze zu gesperrtem Zugang unverändert“ ab.
  5. „Ergebnis unbekannt“ in fünf Fassungen. Im Browser: „Ergebnis unbekannt. Bitte prüfen. Das Passwort kann schon geändert sein.“, „… Der Benutzername kann schon geändert sein.“, „… Du kannst es noch einmal versuchen.“. Vom Server (`guard`): „Ergebnis unbekannt. Bitte lade die Seite neu und prüfe, ob das neue Passwort gilt.“, „Ergebnis unbekannt. Bitte lade die Seite neu.“. Vorher kam bei Netzproblemen `speicherFehler` oder gar nichts.
  6. Zustimmung ohne Sitzung: „Nicht angemeldet.“ steht kurz da, dann `/login` (vorher kein Satz).
  7. Passwortregel auf dem Server: neue Ablehnung nach geändertem Anmeldenamen (Befund 1). „Dein Profil konnte nicht gelesen werden …“ kann jetzt auch beim Absenden kommen, obwohl das Lesen beim Öffnen gelang.
  8. `loadBookedSlots`: „Keine Berechtigung für diese Mannschaft.“, „Belegte Termine konnten nicht geladen werden.“, statt `[]`. Ohne Aufrufer, heute nicht sichtbar.
  9. Die drei Seiten sind jetzt Server-Seiten mit Client-Formular. Laut frontend ist das Markup gleich, das prüft device.

Not checked: Keine Mutation auf einer Kopie. Die eingebauten Gegenproben in `test-konto-der-seite.mjs` liefen im grünen Lauf mit und gelten als Mutationsnachweis der Aktionen. Die Probe gegen den Stack habe ich nur als Ausgabe des Leads gelesen, nicht selbst laufen lassen (Brief: nichts gegen den Stack). Nicht gelaufen sind `next build`, `next lint` (keine ESLint-Konfiguration laut frontend) und `zaehle.mjs`. Für die Ladezeit habe ich nichts geprüft: Die drei Seiten haben jetzt eine `getClaims`-Runde auf dem Server, ohne Frist, wie `/nickname`. Bleibt der Anmeldedienst hängen, hängt die Seite statt zu rendern. Kein Befund, weil `/` in diesem Fall ebenso hängt. Ebenfalls nicht geprüft: Aussehen und Sperrschicht im Browser (device); die GoTrue-Einstellungen der echten Instanz (`secure_password_change`, Mindestlänge, Widerruf anderer Sitzungen); ein vor dem Deploy geöffneter Tab mit dem alten Bundle schreibt bis zum Neuladen weiter über den Browser (jede Behebung im Client hat dieses Fenster). Außerhalb der Liste habe ich ARCHITEKTUR.md und `docs/` nicht gelesen.

Blocked tool calls: none. Rest in meinem Scratch-Ordner: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-0qsa-r1/critical/regel-neuer-name.mjs`, das Rechenskript zu Befund 1, ohne Daten. Im Worktree liegt nichts.

Tracker-Vorschläge für den Lead:
- Befund 1 in dieser Aufgabe beheben (frontend, S). Danach Runde 2 nur dafür, dazu ein Fall im Testskript, wenn die Regel dafür nach `lib/` wandert, sonst ein Device-Schritt: erste Anmeldung mit neuem Anmeldenamen, Passwort aus diesem Namen → Ablehnung schon im Browser, nichts gespeichert.
- h-Befunde 2–8 als deferred `class:h`. Nummer 2 und 8 sind S und lassen sich vor dem Merge in einem kleinen Durchgang mitnehmen.
- Frage 2 (Rolle bei der Zustimmung) HG als Compliance-Owner vorlegen. Vorschlag h, mit dem Hinweis, dass sich nur mit storage (Trigger oder Funktion) wirklich etwas schließt.

## Critical review — ath-0qsa (mit ath-i01o)
Reviewing: diff `f9b058d..HEAD` at 6a7bf1c (Commits 0edc820, 6a7bf1c), depth deep, round 2
Verdict: concerns (kein Befund der Klasse a; drei h, alle nicht blockierend)

Stand der fünf Befunde aus Runde 1:
- **Befund 1 (a) — erledigt.** Haken (`passwortPunkte`) und Absage vor dem Absenden (`passwortFehler`) nehmen dieselbe Person `regelPerson = regelPersonBeimAbsenden(person, username, canSetUsername && !nameGespeichert)` (PasswortFormular.tsx:59–60, 114). Die Bedingung in `regelPersonBeimAbsenden` (`!darfAendern || eingabe.trim() === ""`, passwort.ts:101) ist dieselbe, unter der das Formular `setOwnUsername` ruft (`canSetUsername && !nameGespeichert && username.trim()`, Z. 128). Der Name ist `normalizeUsername(eingabe)`, genau der Wert, den `setOwnUsername` schreibt (actions.ts:62, 90) und den `passwortSetzen` frisch liest (Z. 171). Der Name der Person kommt in beiden Fällen aus derselben Zeile. Der Rechenfall der Runde 1 („kiesel“, `kieselstein7`/`kiesel2024abc` → Namenssatz, `kiesel-birke-fluss` → null) steht jetzt im Test, mit drei Gegenproben, die genau an den gemeinten Prüfungen rot werden.
- **Befund 2 (h) — erledigt.** Der Kopf von passwort.ts:9–20 sagt jetzt „das hilft, es SPERRT NICHT“, nennt den direkten Weg (`auth.updateUser`, `PUT /auth/v1/user`) und die Mindestlänge im Dashboard.
- **Befund 4 (h) — teilweise.** Erledigt für den Auslöser der Runde 1: Name gespeichert, danach lehnt GoTrue oder der Server das Passwort ab. `nameGespeichert` überspringt den zweiten Aufruf, das Feld ist `readOnly` und zeigt den gespeicherten Namen, die Regel läuft weiter mit ihm. Offen bleibt der Fall „Antwort verloren, nachdem der Name gespeichert war“ (Befund A unten).
- **Befund 7 (h, Kontrolle) — für seine Achse erledigt.** I2 sieht die Kennung (Prop, keine zweite Deklaration, keine Zuweisung, jeder Aufruf mit `kontoId` zuerst) und Schreiben im Browser (`.update(`/`.upsert(`/`.insert(`/`updateUser`). Zehn Gegenproben werden genau an der gemeinten Prüfung rot, zwei Gegenstücke bleiben grün. Grenzen nennt der Kopf selbst. Neu offen ist die Achse „Regel und Merker im Formular verdrahtet“ (Befund B).
- **Befund 8 (h) — erledigt.** TabKonto.tsx:30–33 nennt die drei Formulare. Alle drei bauen `<TabKonto` ein (grep).

Findings:
  - src/app/change-password/actions.ts:58–68 (`setOwnUsername`), zusammen mit PasswortFormular.tsx:129–134 — Problem: Gilt die Antwort von `setOwnUsername` als verloren (`.catch(() => null)` → `ERGEBNIS_UNBEKANNT`), obwohl der Name schon gespeichert ist, bleibt `nameGespeichert` false. Das nächste Absenden ruft `setOwnUsername` noch einmal. Die Aktion prüft `can_set_username` (jetzt false) **vor** dem Vergleich `username === profile.username`, antwortet also „Änderung des Benutzernamens nicht erlaubt.“. Das wiederholt sich bei jedem Absenden, bis die Seite neu geladen wird. Nach dem Neuladen ist das Feld weg, und die Regel nimmt den gespeicherten Namen: Man kommt weiter. Der Fall bestand schon vor dem Diff. · Trigger: Erste Anmeldung mit `can_set_username`, die Verbindung bricht nach dem Schreiben von `profiles` ab (oder die Aktion antwortet nicht), dann ein zweites Absenden. · Fix: In `setOwnUsername` den Vergleich `username === profile.username` vor die Prüfung `!profile.can_set_username` ziehen (schreibt nichts, antwortet ok „unverändert“). Dann setzt das Formular `nameGespeichert`, und das Passwort folgt. · Owner: backend · Class: h — Betroffen ist nur das eigene Konto bei einem seltenen Verbindungsabbruch. Nichts geht verloren, nichts wird falsch gespeichert, Neuladen behebt es. So schon vor dem Diff. · In diff: yes (Funktion in diesem Task geändert, die Zeilen nicht)
  - scripts/test-konto-der-seite.mjs I2 (Z. 1678–1820) und scripts/test-passwort.mjs (Z. 49–109) — Problem: Kein Test sieht, ob das Formular die Fixes von Befund 1 und 4 benutzt. `test-passwort` prüft `regelPersonBeimAbsenden` in `lib/` (Kontrolle des Helfers, nicht seines Verbrauchers). I2 schaut auf Kennung und Schreiben, nicht auf die Regel. Grün blieben: (a) `const regelPerson = person;` (Befund 1 vollständig zurück, Haken ✓ und Absage des Servers widersprechen sich wieder); (b) `passwortPunkte(pw1, person)` nur für die Haken (Haken ✓, Absage im Browser); (c) `!nameGespeichert` aus der Bedingung in Z. 128 gestrichen (Befund 4 zurück). Rot würde nur (d), die Rückkehr von Z. 114 zu `passwortFehler(pw1, person)`, und das zufällig: Dann trifft der Anker des Gegenstücks („Gegenprobe I2: Anker trifft genau eine Stelle …“, Z. 1809) nichts mehr. Die Meldung sagt nicht, dass Befund 1 zurück ist. Belegt mit `grep -rn "regelPerson\|nameGespeichert" scripts/`: Treffer nur in test-passwort (Helfer) und an diesem einen Anker. Heute ist das Formular richtig verdrahtet (gelesen). · Trigger: eine spätere Änderung am Formular. · Fix: In I2, nur für PasswortFormular: Prüfung, dass das erste Argument von `passwortPunkte` und `passwortFehler` der Bezeichner einer Konstanten ist, deren Wert ein Aufruf von `regelPersonBeimAbsenden` ist. Und dass der Aufruf von `setOwnUsername` in einem `if` steht, dessen Bedingung `!nameGespeichert` enthält und dessen Rumpf nach `r.ok` `setNameGespeichert(true)` ruft. Dazu Gegenproben (a), (b), (c), jede genau an ihrer Prüfung rot. Als Ersatz ginge ein Device-Schritt: neuer Name „kiesel“, Passwort `kieselstein7`, Haken offen, Absage im Browser, nichts gespeichert. · Owner: backend (Testskript) · Class: h — Eine Prüfung, die stärker sein könnte. Heute ist nichts erreichbar. · In diff: yes
  - src/app/change-password/PasswortFormular.tsx:63–104, 106–123 — Problem: Bis das Lesen beim Öffnen fertig ist, gilt `person = {}` und `canSetUsername = false`. Wer in diesem Fenster absendet, sieht drei Haken ✓, der Server lehnt mit „Das Passwort darf nicht aus deinem Namen bestehen.“ ab (er liest den Namen). Hat das Konto `can_set_username`, ist das Namensfeld noch nicht da, und `setOwnUsername` wird übersprungen. Gespeichert wird nichts Falsches: Entweder lehnt der Server ab, oder das Passwort wird gesetzt ohne neuen Namen. Das Fenster gab es schon vor dem Diff, nur die Absage des Servers ist seit ath-0qsa neu. · Trigger: zwei Felder mit je ≥ 10 Zeichen ausgefüllt, bevor `getUser` + Profil fertig sind, zum Beispiel per Passwortmanager bei langsamem Netz. · Fix: Zustand `geladen`, gesetzt am Ende jedes Zweigs des Effekts (auch Fehler und anderes Konto). Absenden und Knopf warten darauf. · Owner: frontend · Class: h — kurzes Fenster, nichts Falsches gespeichert, nur ein Satz, der den Haken widerspricht. · In diff: yes (Datei neu in diesem Task, Fenster übernommen)

Class closed: Befund 7 (Kontrolle I2): yes für die Achsen „Kennung aus der Prop“ und „kein Schreiben im Browser“ (im Rahmen der im Kopf genannten Grenzen: `.rpc(`/`.delete(`/`fetch`, Hilfsbauteile, page.tsx). Offen: die Achse „Regel und Merker im Formular verdrahtet“ (Befund B, h).

Evidence:
  - Gelesen: `git diff f9b058d HEAD` vollständig (5 Dateien); PasswortFormular.tsx ganz; change-password/actions.ts ganz; lib/zugang/passwort.ts ganz; `normalizeUsername` (lib/username.ts:8–14); frontend-2.md, backend-2.md.
  - Formular in jeder Reihenfolge der Schritte, aus dem Code:
    1. **Name abgelehnt** (zu kurz, vergeben, `authErr`): Die Browser-Regel lief gegen den eingegebenen Namen. Dann sagt `setOwnUsername` nein, `setzePasswort` läuft nicht, nichts gespeichert, `nameGespeichert` bleibt false, das Feld bleibt änderbar. Leert der Nutzer das Feld, gilt wieder der alte Name, wie auf dem Server. Stimmt überein.
    2. **Name gespeichert, Passwort abgelehnt** (GoTrue: schwach, Datenleck, bisheriges): `nameGespeichert` true, Feld `readOnly` mit `normalizeUsername(username)`, `person.username` = derselbe Wert, `regelPerson` = `person` (darfAendern false). Der Server liest denselben Namen. Das zweite Absenden überspringt `setOwnUsername` und ruft nur `setzePasswort`. Erledigt. Eine Absage des Servers durch die Namensregel kann hier nicht mehr kommen: Browser und Server haben dieselbe Person (siehe Befund 1 oben). Ausnahme ist nur das Fenster aus Befund C.
    3. **Antwort verloren nach gespeichertem Namen**: hängt bis zum Neuladen, Befund A.
    4. **Zweites Absenden**: Während `loading` ist der Knopf gesperrt. Ein implizites Absenden per Enter löst bei gesperrtem Standardknopf nichts aus (HTML: implicit submission). Nach dem Teilerfolg siehe 2.
    5. **Kein Recht auf den Namen**: `canSetUsername` false → `regelPerson` = `person` beim Öffnen, kein Aufruf von `setOwnUsername`. Der Server liest dieselbe Zeile. Stimmt überein.
    6. Sonderfälle: Feld unverändert vorbelegt → `setOwnUsername` antwortet ok „unverändert“ (oder schreibt die normalisierte Form), die Regel nimmt in beiden Fällen den normalisierten Namen, dasselbe wie der Server. Eingabe normalisiert zu „“ („!!!“, „äöü“) → `setOwnUsername` antwortet „zu kurz“, bevor der Server prüft. Keine Profilzeile → beide `{}`. Anderes Konto beim Öffnen → Satz, der Server lehnt ab.
  - Ticks, Absage und Server weichen nur noch im Fenster aus Befund C voneinander ab. In jedem Fall ist dann nichts Falsches gespeichert.
  - I2, ob ein falsches Formular besteht: Für ihre eigene Achse habe ich falsche Fassungen durchgedacht (aus dem Code von `formularPruefung`, nicht laufen lassen). Umbenannter Import (`as sp`) → „nicht importiert“. Namespace-Aufruf `A.setzePasswort(user.id, …)` neben einem richtigen Aufruf → „benutzt, nicht gerufen“. Hilfsfunktion `(id) => setzePasswort(id, …)` → erstes Argument. `useState(kontoId)` als Kopie → erstes Argument. Verschatten in innerer Funktion → Deklaration. Alle rot. Grün bleiben nur die im Kopf genannten Grenzen und konstruierte Fälle wie `auth["update" + "User"]`. Außerhalb der Achse bestehen die falschen Formulare aus Befund B.
  - `node scripts/check.mjs passwort` → „Typen … ok · Tests (1) … · GRUEN – tsc und 1 Testskripte (4.2 s)“.
  - `node scripts/check.mjs konto` → „Typen … ok · Tests (1) … · GRUEN – tsc und 1 Testskripte (74.5 s)“. Er enthält die zehn I2-Gegenproben „rot genau an …“ und die zwei Gegenstücke. Eine Gegenprobe, die nicht rot würde, machte den Lauf rot.
  - Repo unberührt: `git status --untracked-files=all --short` → keine Ausgabe. Nicht mutiert (siehe Not checked).

Not checked: Keine Mutation auf einer Kopie. Der Brief erlaubte je einen Lauf von `passwort` und `konto`, und das Projekt sieht vor, dass critical eine Mutation beschreibt und die besitzende Rolle sie laufen lässt. Die Mutanten (a)–(c) aus Befund B sind deshalb beschrieben, nicht gelaufen. Dass sie grün blieben, folgt aus dem grep: Kein Test liest `regelPerson` oder `nameGespeichert` im Formular, außer dem einen Anker. Ebenfalls nicht geprüft: `next build`, das Aussehen von `readOnly` am Namensfeld (device), `page.tsx` (seit Runde 1 unverändert, Diff-Stat), Consent- und Physio-Formular jenseits von I2 (seit Runde 1 unverändert), alles außerhalb der fünf Befunde.

Blocked tool calls: none. Im Worktree liegt nichts von mir, im Scratch nur dieser Bericht.

Tracker-Vorschläge für den Lead:
- Befunde 1, 2, 8: `fixed → ath-0qsa`. Befund 7: `fixed → ath-0qsa` für seine Achse. Befund 4: für den Auslöser der Runde 1 behoben, der Rest als Befund A.
- A, B, C als deferred `class:h`, alle Größe S. A (backend, eine Zeile tauschen) und B (backend, Testskript) lassen sich in einem kleinen Durchgang vor dem Merge mitnehmen. Das prüft der Lead ohne weitere Runde gegen Diff und Lauf. Ersatzweise für B der Device-Schritt aus backend-2 („kiesel“ / `kieselstein7`).

## Device check — ath-0qsa (mit ath-i01o)
Checking: 6a7bf1c (Worktree-HEAD), round 1, lanes web on Port 3121 (headless Browser, eigenes Profil ath-0qsa-device, inzwischen gelöscht)
Verdict: mismatch

Steps:
  - web 1. Tab 1 (Handy 390x844) A → /consent, Haken gesetzt, nicht gesendet; Tab 2 B → /consent; Tab 1 „Zustimmen" → expected Satz „Inzwischen ist ein anderes Konto angemeldet, nichts wurde geändert." · saw genau dieser Satz im Fehlerplatz, Haken blieb gesetzt, Knopf wieder normal · match · scratch device-web-1.ax.txt (screenshot 544c9263-…png, scratch only)
  - web 2. Tab 2, B gibt Zustimmung → Trainingsstartseite · saw /training mit „Dienstag, 29.12., Training", „Morgen-Check", Bereiche · match · scratch device-web-2.ax.txt (screenshot f490e7b6-…png)
  - web 3. Beide Tabs zu, A allein → /consent → Haken, Zustimmen → Startseite · saw /training (A: „HRV eintragen", „Dienstag, 29.12., Training erledigt") · match · scratch device-web-3.ax.txt (screenshot 04baeb69-…png). Vorlauf: /login leitete mit B-Sitzung auf /training; ich habe B im Profil per „Abmelden" beendet (nur ein Tab offen).
  - web 4. Tab 1 als A, Leistung: Übung öffnen, zurück · expected eine Übung · saw für A „Kraft" leer („Noch keine Kraftwerte …"), daher ersatzweise Belastung: Liste der Trainingstage (Dezember/November), ein Tag geöffnet („27. Dezember", Athletik, 7,9 von 10, 76 Min.) · not run als Übung; Ersatzschritt match · scratch device-web-4.ax.txt
  - web 4. Tab 2 auf B; Tab 1 ohne Neuladen: anderen Tag antippen → expected Satz „Inzwischen ist ein anderes Konto angemeldet" oder Deckschicht · saw Tag „Fr, 25. Dez Spiel" mit A-Werten („Keine Einschätzung", 43 Min.), kein Satz · mismatch · scratch device-web-4.ax.txt (screenshot a56ce317-…png)
  - web 4. Tab 1 zurück zur Liste · saw dieselbe A-Liste · mismatch (Folge des vorigen Schritts) · scratch device-web-4.ax.txt
  - web 4. „Ältere Tage" · expected, falls vorhanden, Satz · saw kein Element „Ältere Tage" in der Liste · not run (nicht vorhanden)
  - web 5. Physio, Desktop 1280x800, /consent/physio, beide Haken, Zustimmen → Physio-Startseite · saw /physio „Mannschaft wählen" mit fünf Mannschaftsknöpfen · match · scratch device-web-5.ax.txt (screenshot 95cda7d4-…png)
  - web 6. /change-password als A, Handy, nur ansehen · saw Überschrift „Neues Passwort", Untertitel, Zurück-Link, drei offene Regeln, zwei Felder, Anzeigen-Checkbox, Knopf „Passwort speichern"; im Bild keine Überlappung, kein abgeschnittener Text · match · scratch device-web-6.ax.txt (screenshot c60ef219-…png)

Abweichungen vom Auftrag (ehrlich benannt):
  - Start-Anmeldung A (zwei Versuche) schlug fehl: „Login fehlgeschlagen". Die Ursache lag laut Lead an den Startdaten (falsche Anmeldeadresse eines Lead-Skripts); nach Korrektur gelang die Anmeldung. Kein Fehler der App gesehen.
  - Schritt 2 Übung für A nicht vorhanden; der Ersatz ist oben angegeben.
  - Schritt 3: /login ließ sich mit der B-Sitzung nicht öffnen; B wurde über Profil → Abmelden beendet, nicht über Tab-Wechsel.
  - Schritt 4, Tabwechsel: Das Löschen der `sb-`-Cookies per `orca eval` erfasste nur den einen Cookie, den JavaScript sehen konnte (ein Eintrag, Name nicht ausgegeben). Die übrigen Sitzungs-Cookies sind nicht per JavaScript löschbar; B-Anmeldung über /login hat sie dann ersetzt.
  - Die Scratch-Baumdateien sind bei Schritt 1, 4 und 6 an langen Textstellen gekürzt (Bedingungstext, Liste der Trainingstage); die vollständigen Bäume stehen nur in den Sitzungsergebnissen. Nicht vollständig nachgeholt.
  - Schritte 2 und 5 Vorlauf: nicht alle Bäume als vollständige Dateien; Ausschnitte mit Verweis auf den Screenshot.

Pending lanes: none (android, ios nicht Teil dieses Auftrags)
Blocked tool calls: `orca tab create --profile ath-0qsa-device` → „Browser profile ath-0qsa-device was not found" → Profil zuerst mit `orca tab profile create --label ath-0qsa-device --scope isolated` angelegt, danach mit der ausgegebenen ID geöffnet. Keine Sperre durch Hook oder Guard.

Ausgeräumt: Dev-Server (Task btj77wrlc) gestoppt; beide Tabs geschlossen; das eigene Profil 4f07dace-… gelöscht. Keine Dateien im Projekt verändert, nichts in der Scratch-Ordnung gelöscht. Das Lane-Gerät (headless) ist nicht mehr belegt. Offen, nicht im Auftrag enthalten: die Tree-Dateien sind wie oben gekürzt; der Lead entscheidet, ob ein zweiter Lauf nötig ist.

Befund für den Lead (Schritt 4): Tab 1 zeigte nach dem Wechsel auf Konto B keinen Satz und zeigte A-Werte. Ob das eine Server-Antwort mit der alten Sitzung oder Client-Zwischenspeicher der bereits geladenen Liste war, habe ich nicht geprüft (kein Neuladen erlaubt).

## Nachtrag 30.12.2026: Gate B

HG hat den Merge am 30.12.2026 freigegeben („Ja“), samt der genannten Zusätze. Gemergt nach `entwicklung` als 321498e; Endstand a7ac00d hat denselben Baum wie die gemeinsame Probe (evidence/sprint-2912/probe-zusammen.md).
