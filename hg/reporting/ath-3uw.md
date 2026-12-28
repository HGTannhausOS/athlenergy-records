# Report — ath-3uw

Plan: `hg/implementation_plan/ath-3uw.md` · Branch: `task/ath-3uw-zusage-physio` (ab b6546b7)

### Dispatched
- Planprüfung (critical, b6546b7): concerns, eingearbeitet

### Cross-agent adjustments

### Specialist reports

#### Backend 1

## Backend report — ath-3uw

Did:
- **Neu `src/lib/akteProtokoll.ts`**: die eine Hilfe für das Protokollieren einer Ansicht. `ansichtProtokollieren(client | () => client, ansicht)` → `Promise<{ protokolliert: boolean }>`, dazu `PROTOKOLL_FEHLT_SATZ` = „Dieser Zugriff konnte nicht protokolliert werden.“ (HGs Wortlaut, einzige Stelle in `src`). Der Ort ist eine feste Liste (`"physio/akte" | "admin/akte" | "physio/verletzung" | "admin/verletzung" | "kurzakte"`) und bestimmt den `subject` (`akte` / `injury` / `kurzakte`); eine Verletzung verlangt `injuryId` (Typ), der als `subject_id` geschrieben wird. Die Zeile ist genau die von heute (`actor_id`, `player_id`, `action: "view"`, `subject`, bei Verletzung `subject_id`). Die Hilfe wirft nie: Fehler, keine Antwort (`code: ""`), Wurf bei `insert`, verworfenes Versprechen, Wurf bei `from` und Wurf beim Holen des Clients (Fabrik) ergeben `{ protokolliert: false }` und **eine** Zeile `console.error("Aktenprotokoll fehlgeschlagen:", "view/<subject>", <ort>, <code>)`. Code nur, wenn er wie einer aussieht (`/^[A-Za-z0-9_]{1,20}$/`), sonst „unbekannt“; „ohne Code“ bei keiner Antwort; „Wurf“ bei einem Wurf. Keine Person, keine Kennung, keine Datenbankmeldung im Protokoll.
- **`src/app/admin/briefing-actions.ts`** (`getPlayerBriefing`): ruft die Hilfe mit `createAdminClient` als Fabrik (Admin-Client wie bisher) und gibt bei gescheitertem Eintrag `{ ok: true, data, hinweis: true, message: PROTOKOLL_FEHLT_SATZ }` zurück, sonst `{ ok: true, data }` wie bisher. Ohne Zugriff (`data` null) weiter kein Eintrag, `ok: false`. Die eigene `console.error`-Zeile ist weg (steht jetzt in der Hilfe).
- **`src/lib/briefing/types.ts`**: `BriefingResult` mit `hinweis: true` **und** `message: string` zusammen oder beide fehlen (Unterscheidungstyp, nach `r.ok && r.hinweis` ist `r.message` ein `string`).
- **Neu `scripts/test-akte-protokoll.mjs`** (A Hilfe gegen Attrappe, B echte `getPlayerBriefing` gegen Attrappen, C Textprüfung der fünf Wege, D neun Gegenproben).
- **`ARCHITEKTUR.md`**: eine Zeile unter „Löschen und Meldungen“ (Frage → `lib/akteProtokoll`), eine unter „Prüfwerkzeuge“ (`test-akte-protokoll.mjs` mit Grenzen). Steht so im Skill `athlenergy-backend` („Every new or changed rule gets … its row in ARCHITEKTUR.md“); der Lead entscheidet, ob docs sie übernimmt.

**Schnittstelle für den Frontend-Durchgang (die vier Seiten und der Provider):**
```ts
import { ansichtProtokollieren, PROTOKOLL_FEHLT_SATZ } from "@/lib/akteProtokoll";

// /physio/akte/[playerId]/page.tsx – im vorhandenen Promise.all, drittes Element entpacken:
const [cycleInsights, cycleWellness, { protokolliert }] = await Promise.all([
  …,
  ansichtProtokollieren(supabase, { ort: "physio/akte", actorId: me.id, playerId: params.playerId }),
]);
// /admin/akte/[playerId]/page.tsx: gleich, ort: "admin/akte"
// …/verletzung/[injuryId]/page.tsx (physio und admin):
const { protokolliert } = await ansichtProtokollieren(supabase, {
  ort: "physio/verletzung", // bzw. "admin/verletzung"
  actorId: me.id, playerId: data.player.id, injuryId: injury.id,
});
// Anzeige oben, vorhandenes Hinweis-Bauteil:
{!protokolliert && <…>{PROTOKOLL_FEHLT_SATZ}</…>}
```
- `supabase` ist der Nutzer-Client, mit dem die Seiten heute schreiben (`createClient()`); passt zum Parametertyp (Typprobe unten). Die Hilfe wirft nie, ein `try` um den Aufruf ist unnötig. Die Akte öffnet in jedem Fall.
- Kurzakte (`BriefingProvider.tsx`): `if (res.ok && res.hinweis)` → `res.message` zeigen. **Achtung:** Der Provider legt nur `res.data` in den Cache (`cache.current.set(id, res.data)`, Z. 73), und `prefetch` beim Überfahren (Z. 188–189) holt die Kurzakte schon vorher. Der Hinweis muss mit dem Cache-Eintrag mitwandern, sonst geht er bei jeder vorab geladenen Kurzakte verloren.
- Was die Textprüfung (Teil C) je Seite verlangt: `ansichtProtokollieren(` und wörtlich `ort: "<ort>"` (doppelte Anführungen, ein Leerzeichen nach dem Doppelpunkt), `PROTOKOLL_FEHLT_SATZ` in der Datei, kein `.from("akte_access_log")`; nirgends in `src` außer der Hilfe der Text „konnte nicht protokolliert werden“. **Wer eine Seite umstellt, streicht sie aus `NOCH_OFFEN` in `scripts/test-akte-protokoll.mjs`**, sonst wird die Prüfung rot (Ratsche, siehe unten).

Why:
- Eine Stelle statt fünf (Satz 1): Vier Seiten schrieben selbst und lasen den Fehler nicht (Planprüfung, Weg 1–4). Der Satz steht als Konstante in der Hilfe, damit keine zweite Fassung des Wortlauts entsteht.
- Den Client gibt der Aufrufer mit, damit sich keine Berechtigung ändert: Die Seiten schreiben weiter mit dem Nutzer-Client unter der Insert-Policy `actor_id = auth.uid() and can_view_player(player_id)` (0141), die Kurzakte weiter mit dem Admin-Client (Begründung im Kopf von `briefing-actions.ts`). Zweiter Grund: Die Hilfe importiert nichts aus Next und lässt sich so in Node gegen eine Attrappe prüfen.
- Fabrik statt Client bei der Kurzakte: `createAdminClient()` wirft bei fehlendem Schlüssel. Vorher hätte das die Kurzakte verhindert, jetzt zählt es als gescheiterter Eintrag.
- Fester Ort statt freiem Vorgangstext: Ins Server-Protokoll kann so kein Name und keine Kennung geraten (Brief: „never a person“). Ein unbekannter Ort ist nur ohne Typprüfung erreichbar und wird nicht ins Protokoll übernommen.
- Ergebnis als `{ protokolliert }` statt `boolean`: `true = gescheitert` ließe sich an vier Seiten leicht verkehrt herum lesen.

Evidence:
- **Zuerst rot gegen den heutigen Code** (Testskript geschrieben, bevor Hilfe und Aktion geändert waren): `node scripts/test-akte-protokoll.mjs` → Exit 1, „12 von 30 Prüfungen fehlgeschlagen“. Darunter: `Kurzakte fehler: Daten MIT Hinweis` (erhalten `{"ok":true,"data":…}` ohne Hinweis), ebenso `netz`; `Kurzakte wirft: Daten MIT Hinweis` → `{"ausnahme":"insert: kaputt"}`; `Kurzakte verwirft` → `{"ausnahme":"fetch failed"}`; `Kurzakte Admin-Client wirft` → `{"ausnahme":"supabaseKey is required."}`, also öffnete die Kurzakte heute bei einem Wurf gar nicht. Dazu `Hilfe ladbar` (Modul fehlte) und die Verdrahtung der Kurzakte (`schreibtDirekt: true`).
- **Danach grün:** `node scripts/test-akte-protokoll.mjs` → „akte-protokoll: 71 Prüfungen bestanden (davon 9 Gegenproben).“ (letzter Lauf nach der letzten Änderung an Code und Test).
- **Gegenproben** (je eine Änderung am echten Text, die genau die genannte Prüfung rot machen muss; sonst ist der Test rot): Fehler nicht gelesen (wie die vier Seiten bisher) → `fehler: wirft nicht und meldet „nicht protokolliert“`; Wurf nicht gefangen (`catch` → `finally`) → `wirft: …`; Meldung statt Code im Protokoll → `fehler: keine Person …`; Code ungeprüft → `code-mit-text: keine Person …`; Verletzung ohne `subject_id` → `gelungen: Zeile für physio/verletzung`; Kurzakte ohne Hinweis (alter Rückgabewert) → `Kurzakte fehler: Daten MIT Hinweis`; Admin-Client vor der Hilfe geholt → `Kurzakte Admin-Client wirft: Daten MIT Hinweis`; Eintrag ohne Zugriff → `Kurzakte ohne Zugriff: kein Eintrag`; Kurzakte schreibt am Helfer vorbei → Verdrahtungsprüfung der Kurzakte. Dass die Gegenproben-Mechanik selbst scheitern kann, hat sich nebenbei gezeigt: Meine erste Fassung der Gegenprobe „Verletzung ohne Kennung“ ergab einen Syntaxfehler statt der gemeinten Prüfung und wurde als `FAIL Gegenprobe … blieb grün (rot: ["Ausnahme: Unexpected token 'const'"])` gemeldet, Exit 1. Danach korrigiert.
- **Typprobe** (Scratch, eigene tsconfig mit `extends` auf die des Projekts, nichts im Repo): `typprobe/probe.ts` mit `createClient()` (Nutzer-Client der Seiten), `createAdminClient()` und `createAdminClient` als Fabrik sowie `r.ok && r.hinweis ? r.message` → `npx tsc -p …/tsconfig.probe.json` ohne Ausgabe, Exit 0. `typprobe/falsch.ts` → Exit 2 mit genau vier Fehlern: Verletzung ohne `injuryId` (TS2345), freier Ort `"irgendwo"` (TS2322), Ergebnis als `boolean` (TS2322), `hinweis: true` ohne `message` (TS2322).
- `npx tsc --noEmit` → ohne Ausgabe, Exit 0 (nach der letzten TS-Änderung; ein erster Lauf war rot, weil ein bedingtes Einspreizen den Unterscheidungstyp verlor: TS2322 in `briefing-actions.ts:61`; behoben durch zwei ausgeschriebene Rückgabezweige).
- Weitere Testskripte, die `ARCHITEKTUR.md`, Aktionsdateien oder ganz `src` lesen, einzeln mit `node`: `test-belege` „ok – … unbelegt 0 von 61“; `test-zyklusflaggen` „OK – 37 Pruefungen gruen.“; `test-schreibpruefung` „OK – 49 Pruefungen gruen (583 Dateien, 1704 Funktionen; 48 Aktionsdateien, 0 Ausnahmen).“; `test-actionguard` „OK – 99 Pruefungen gruen“; `test-statistik` „ok – … (helfer 9, inline 22)“; `test-ladezeit` „ok – Ladezeit-Ratsche haelt (88 Seiten, 274 Runden, 741 Abfragen, 337 ohne Riegel; …)“.
- Leser und Aufrufer (grep über `src`, `scripts`, `docs`, `ARCHITEKTUR.md` nach `getPlayerBriefing`, `BriefingResult`, `briefing-actions`, der alten Protokollzeile): nur `briefing-actions.ts`, `briefing/types.ts`, `BriefingProvider.tsx` (frontend) und der neue Test. Schreiber von `akte_access_log` in `src`: die vier Seiten (frontend, `NOCH_OFFEN`), `app/akte/actions.ts` (`audit`, schreibende Aktionen, unverändert) und die Hilfe.
- Nicht gelaufen (Brief): `check.mjs`, `next build`, keine Datenbank, kein Browser. Ob die Seiten den Hinweis zeigen, prüft erst der Bildschirm (device). Ob der Insert an einem Weg unter RLS systematisch scheitert, ist ungeprüft (keine Probe am Stack).

**Abweichung vom Brief, zur Entscheidung des Leads:** Der Brief erlaubt, die Textprüfung der Seiten bis zum Frontend-Durchgang aus dem Lauf zu nehmen. Ich habe sie stattdessen als **Ratsche** im Lauf gelassen: Die vier Seiten stehen in `NOCH_OFFEN`, und für sie verlangt die Prüfung den heutigen Zustand (schreibt direkt, ruft die Hilfe nicht). Sie ist heute grün und wird rot, sobald eine Seite umgestellt ist und noch in der Liste steht. So kann eine abgeschaltete Prüfung nicht vergessen werden. Will der Lead die einfache Form, genügt es, `NOCH_OFFEN` zu leeren: Dann ist sie bis zum Frontend-Durchgang rot (4 Seiten plus „Niemand sonst schreibt“).

Questions raised:
- (Datenschutz, an critical) Kurzakte: `prefetch` beim Überfahren schreibt einen Eintrag „view/kurzakte“, auch wenn der Betreuer sie nie öffnet. Ein erneutes Öffnen aus dem Cache des Providers schreibt keinen. Der Eintrag stimmt insofern, als die Daten beim Überfahren schon an den Browser gehen. Als „Öffnen“ ist er ungenau. Die Kurzakte ist keine „Verletzungsakte“ im Wortlaut der Zusage; trotzdem sollte die Antwort an die Rechtsberatung das nennen. Vorschlag: Befund-Bead, class h. Grund: Niemand bekommt dadurch Daten, nur der Protokolleintrag ist ungenau. `group:protokolle`.
- (Vorschlag, nicht gebaut) `audit` in `src/app/akte/actions.ts` schreibt weiter selbst in `akte_access_log`, mit gleicher Fehlerbehandlung (Code, „Wurf“), aber eigenem Satz. Das ist der zweite Schreiber derselben Tabelle. Eine gemeinsame Kernfunktion für Ansicht und Aktion wäre eine Datei mehr, als der Plan nennt. Vorschlag: Befund-Bead, class h, Size S, `group:protokolle`.
- (Grenze der vorhandenen Kontrolle) `test-schreibpruefung.mjs` prüft verworfene Schreibergebnisse nur in `*actions*.ts`. Die vier Seiten fielen deshalb durch. Teil C des neuen Tests deckt nur `akte_access_log` ab. Vorschlag: Befund-Bead, class h. Grund: Seiten (`page.tsx`) mit Schreibaufrufen sieht keine Prüfung.
- (Wortlaut) Bei „keine Antwort“ der Datenbank (`code: ""`) meldet die Hilfe `protokolliert: false`. Der Eintrag kann trotzdem geschrieben worden sein. „konnte nicht protokolliert werden“ ist dann vorsichtig, nicht falsch belegt. Bewusst so: unbestätigt zählt nicht als protokolliert.

Blockers: none

Blocked tool calls: none

Files (Worktree, unversioniert bzw. geändert): `src/lib/akteProtokoll.ts` (neu), `scripts/test-akte-protokoll.mjs` (neu), `src/app/admin/briefing-actions.ts`, `src/lib/briefing/types.ts`, `ARCHITEKTUR.md`. Scratch: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-3uw/backend/typprobe/` (probe.ts, falsch.ts, zwei tsconfigs). Keine Prozesse laufen.

#### Frontend 1

## Frontend report — ath-3uw

Did:
- **Vier Aktenseiten auf die Hilfe umgestellt** (`ansichtProtokollieren` aus `lib/akteProtokoll`, Ort wörtlich wie die Textprüfung ihn verlangt):
  - `src/app/physio/akte/[playerId]/page.tsx` (`ort: "physio/akte"`) und `src/app/admin/akte/[playerId]/page.tsx` (`ort: "admin/akte"`): Der Eintrag bleibt **im vorhandenen `Promise.all`** (drittes Element, jetzt `{ protokolliert }` entpackt). Keine zusätzliche Runde.
  - `src/app/physio/akte/[playerId]/verletzung/[injuryId]/page.tsx` (`"physio/verletzung"`) und `src/app/admin/akte/[playerId]/verletzung/[injuryId]/page.tsx` (`"admin/verletzung"`): ein einzelnes `await` an der Stelle, an der vorher `insert` stand (dort gab es kein `Promise.all`; der Aufruf steht nach `buildAkte`, weil die Verletzungskennung erst aus dessen Ergebnis geprüft wird). Gleiche Zahl Runden wie vorher.
  - Anzeige bei `!protokolliert`: vorhandenes Bauteil `Feedback type="hinweis"` (`src/components/Feedback.tsx`, bernstein, schon in WeighIn und VbgExportPanel benutzt), in `<div role="status">`, direkt unter dem Zurück-Link, also oben. Text ausschließlich `PROTOKOLL_FEHLT_SATZ`, kein zweiter Wortlaut. Die Akte selbst öffnet in jedem Fall.
  - Server-Protokoll: schreibt die Hilfe (Vorgang `view/<subject>`, Ort, Code; keine Person). Die Seiten haben dafür nichts Eigenes.
- **Kurzakte** (`BriefingProvider.tsx`, `PlayerBriefingModal.tsx`): Der Cache hält jetzt `Eintrag = { data, hinweis }` statt nur `data`. `fetchOne` legt `hinweis: res.hinweis ? res.message : null` mit in den Eintrag; das gilt für den Abruf beim Überfahren (`prefetch`) genauso wie für den beim Klick, weil beide über `fetchOne` laufen. `show` und der Abschluss von `fetchOne` lesen `data` und `hinweis` aus demselben Eintrag, `close` setzt beides zurück. Das Modal bekommt `hinweis` und zeigt es über dem Urteil (`Feedback type="hinweis"`, `role="status"`), nur wenn Daten da sind. Wieder-Öffnen aus dem Cache zeigt den Hinweis erneut, denn zu diesem Abruf fehlt der Eintrag weiterhin.
- **Zustimmung Physio** (`src/app/consent/physio/page.tsx`; das ist die einzige Schreibstelle unter `src/app/consent/**`, keine Datei `actions`; `consent/page.tsx` für andere Rollen unberührt):
  - Satz in Ziff. 2 wörtlich: „Das Öffnen und das Exportieren einer Verletzungsakte werden protokolliert.“ (ohne die äußeren Anführungszeichen, auf einer Zeile im JSX, damit ein Textsuchlauf ihn findet). Fassung `CONSENT_VERSION = "physio-v2"`.
  - Zustimmen nach Teilerfolg: `upsert(..., { onConflict: "profile_id,version", ignoreDuplicates: true })` → `ON CONFLICT DO NOTHING`. Vorher `DO UPDATE`, und `consent_records` hat nur eine `select`- und eine `insert`-Policy (0077), also scheiterte jeder zweite Versuch an der fehlenden Update-Berechtigung.
  - „Ein Fehler bleibt ein Fehler“: Der Schreibschritt auf `profiles` liest jetzt `.select("id")` und zählt **0 geänderte Zeilen als Fehler**. Vorher wäre eine Policy, die die Zeile nicht trifft, kein Fehler gewesen (null Zeilen, `error: null`); die Seite wäre nach „/“ gegangen und die Weiche in `app/page.tsx` hätte den Physio wortlos zurück auf die Zustimmung geschickt.
- **Ratsche** `NOCH_OFFEN` in `scripts/test-akte-protokoll.mjs` ist leer (`new Set([])`, mit Kommentar). Sonst nichts an dem Skript geändert.

Welche Zeile zuerst geschrieben wird, und was der Physio sieht:
1. Zuerst `consent_records` (Nachweis), danach `profiles.consent_accepted_at` (der Schalter, der den Zugang öffnet). Grund: Scheitert Schritt 2, steht ein Nachweis ohne Zugang, und der nächste Klick holt den Zugang nach. Umgekehrt hätte ein Physio Zugang ohne Nachweis.
2. Schritt 1 scheitert (Fehler der Datenbank): nichts geschrieben; roter Kasten „Konnte nicht gespeichert werden. Bitte erneut versuchen.“, Knopf wieder frei. Der nächste Klick beginnt von vorn.
3. Schritt 1 gelingt, Schritt 2 scheitert (Fehler **oder** null Zeilen): Zeile in `consent_records` steht; derselbe rote Kasten, Knopf wieder frei, kein Zugang. Der nächste Klick: Schritt 1 wird still übergangen (`DO NOTHING`, kein Fehler), Schritt 2 läuft erneut. **Das ist der Fall, der vorher nie mehr gelang.** Es gibt nur diese eine Fehlermeldung für beide Schritte; die Physio sieht nicht, welcher Schritt gescheitert ist (bewusst, beide sind „nicht gespeichert“, und der Wiederholungsweg ist derselbe).
4. Beide gelingen: `router.push("/")`, Weiche leitet nach `/physio`.
5. Nicht angemeldet (`getUser` leer): wie vorher Weiterleitung nach `/login`.
- Beides gelingt, aber ein früherer Eintrag mit anderer Fassung (`physio-v1`) liegt da: bleibt unverändert (ein anderer Wert in `version`, kein Konflikt mit `physio-v2`).

Alle Stellen, die das alte Versprechen oder seinen Anlass nennen (grep über `src`, `docs`, `README.md`, `ARCHITEKTUR.md`, `scripts`, `supabase`, nach „Zugriff“, „protokoll“, „Audit“, „Zugriffsprotokoll“, „jeder Zugriff“, `physio-v1`):
- **Geändert (unter `src/app`):** `src/app/consent/physio/page.tsx`, bisher „Jeder Zugriff auf Verletzungsakten wird protokolliert.“ Das ist die **einzige** Bildschirmstelle, die das Versprechen ausspricht. Unter `src/components` fand der Suchlauf keine.
- **Nicht geändert, weil nicht das Versprechen und nicht meins:**
  - `scripts/seed-demo.mjs:907` — Demo-Einwilligung mit `version: "physio-v1"` → Storage („Demodaten auf physio-v2“, Plan).
  - `supabase/migrations/0077_physio_foundation.sql:17` — Kommentar „z. B. 'physio-v1'“ (Beispiel, keine Aussage).
  - `docs/datenschutz/gesundheitsdaten.md:49` — Zeile `akte_access_log`: „Protokoll der Akte: wer hat welchen Teil angesehen oder geändert“. Beschreibt die Tabelle, nicht die Zusage; sie ist **ungenauer als der neue Satz**, denn „angesehen“ gilt nur für Akte, Verletzung und Kurzakte, nicht für jeden Teil (Lesen über die Schnittstelle, siehe Grenze im Plan). → docs entscheidet.
  - `docs/aenderungen.md` — der neue Eintrag für ath-3uw steht noch aus (Plan: docs).
  - `src/app/akte/actions.ts:23,53`, `src/components/akte/IntakeWizard.tsx:135`, `src/lib/actionGuard.ts`, `src/lib/briefing/types.ts:318` — interne Kommentare und der Hinweis „Zugriffsprotokoll nicht gespeichert“ bei schreibenden Aktionen; kein Versprechen an Physios, aber ein **zweiter Satz** für denselben Ausfall (Backend nennt das in seinem Bericht schon als Befund-Vorschlag).
  - `docs/fehlerarchiv.md:102,250` und `docs/vbg-einwilligung-pruefbericht.md` — historische Einträge, Fremdthemen („protokolliert“ im anderen Sinn); nicht angefasst.

Why:
- Plan, Frontend 1–3: Satz wörtlich, Fassung v2, Zustimmen nach Teilerfolg, vier Seiten lesen den Fehler, Kurzakte zeigt denselben Satz, vorhandenes Bauteil, keine Zusatzrunde. Der Hinweis muss mit dem Cache-Eintrag wandern, weil `prefetch` die Kurzakte (und damit den Eintrag) schon beim Überfahren holt (Backend-Bericht, „Achtung“).
- `ignoreDuplicates` statt eines vorherigen `select` auf die Zeile: kein zusätzlicher Datenbankgang, und die Zeile wird nie geändert (eine Einwilligung ist ein Nachweis).
- Das `.select("id")` am Schreibschritt auf `profiles` ist nicht im Plan-Wortlaut, aber nötig für „ein Fehler bleibt ein Fehler“ (Auftrag): ohne es lässt sich ein stiller Nulltreffer nicht von Erfolg unterscheiden. Es braucht die Lese-Policy auf die eigene Profilzeile, und die gibt es (`app/page.tsx` liest sie mit derselben Sitzung).

Evidence:
- `npx tsc --noEmit` → keine Ausgabe, Exit 0 (nach der letzten Änderung, auch nach der Mutation unten und ihrer Rücknahme).
- `node scripts/test-akte-protokoll.mjs` → „akte-protokoll: 71 Prüfungen bestanden (davon 9 Gegenproben).“ Mit leerem `NOCH_OFFEN` laufen jetzt für alle fünf Wege die Prüfungen „ruft die Hilfe mit Ort …, nimmt ihren Satz, schreibt nicht selbst“ und „Niemand sonst schreibt in akte_access_log“. Vor meiner Änderung an den Seiten und mit leerer Liste wäre die Prüfung rot gewesen; das habe ich **nicht** einzeln gefahren (Reihenfolge: erst Seiten, dann Liste), der Backend-Bericht belegt es für den Stand davor („dann rot: 4 Seiten plus Niemand sonst schreibt“). Ungeprüft von mir, aus dem Bericht übernommen.
- `node scripts/test-design.mjs` → „ok – Design-Ratsche haelt (text-[…] Vorkommen 491, text-[…] verschiedene Groessen 19, text-[…] unter 11px 123, transition-all 1, maximumScale 1); alle 277 Farbklassen haben eine CSS-Regel“ (keine neue Größe, keine neue Farbklasse).
- `node scripts/test-ladezeit.mjs` → „ok – Ladezeit-Ratsche haelt (88 Seiten, 274 Runden, 741 Abfragen, 337 ohne Riegel; 583 Quelldateien ohne statisches jspdf, 2 laden es nach)“. Dieselben Zahlen wie im Backend-Bericht vor der Umstellung der Seiten: Der Eintrag lief vorher schon in denselben Runden, die Umstellung ändert weder Runden noch Abfragen.
- **Mutation, bei der die Prüfung grün blieb (Befund, siehe Questions):** In `physio/.../verletzung/[injuryId]/page.tsx` habe ich `message={PROTOKOLL_FEHLT_SATZ}` zu `message="x"` geändert, `node scripts/test-akte-protokoll.mjs` → weiter „71 Prüfungen bestanden“. Der Hinweis zeigt dann nicht mehr den freigegebenen Satz, und die Textprüfung merkt es nicht. Ursache: Die Prüfung `nimmtSatz` sucht nur den Bezeichner `PROTOKOLL_FEHLT_SATZ` irgendwo in der Datei, und der steht schon in der Importzeile. Änderung zurückgenommen (`Edit`), `git diff --stat` zeigt die Datei nur mit meiner gewollten Änderung; tsc und Test danach wieder grün.
- Nicht gelaufen (Brief): `check.mjs`, `next build`, Dev-Server, Browser. Ob der Hinweis oben sichtbar ist, ob er das Zurück-Link-Layout stört und ob das Modal ihn bei gescheitertem Eintrag zeigt, prüft erst der Bildschirm (device). Ob die Zustimmung nach Teilerfolg im Browser gegen die echte RLS gelingt, ist ungeprüft: Das ist Storages Probe („zweimal zustimmen als Physio“).

Questions raised:
- (Kontrolle ohne Zähne, an critical/Lead) `scripts/test-akte-protokoll.mjs`, Prüfung `nimmtSatz`: Sie ist erfüllt, sobald `PROTOKOLL_FEHLT_SATZ` irgendwo in der Seitendatei steht, auch nur im Import. Mutation siehe oben. Das Skript gehört in diesem Durchgang bis auf `NOCH_OFFEN` Backend, ich habe es nicht angefasst. Vorschlag: Prüfen, dass der Bezeichner **außerhalb** der Importzeile vorkommt (z. B. `message={PROTOKOLL_FEHLT_SATZ}`), und eine Gegenprobe dafür. Class h, Size S; `group:protokolle`. Wer erreicht es: niemand heute (die Seiten stimmen); wen es trifft: eine spätere Änderung, die den Satz ersetzt.
- (Datenschutz, an Lead/Rechtsberatung) Der freigegebene Satz verspricht auch das **Exportieren** einer Verletzungsakte. Ich finde in `src` **keinen** Weg, der `action: "export"` in `akte_access_log` schreibt; der VBG-Export schreibt in `vbg_export_log` (`export-actions.ts:589`) und ist ein Kaderexport, kein Export einer einzelnen Akte. Ob es einen Export einer einzelnen Verletzungsakte gibt (z. B. PDF), habe ich nicht gesucht über diesen Befund hinaus: Die Aussage „es gibt keinen“ ist Vermutung, nicht belegt. Wenn es ihn gibt, ist die zweite Hälfte des Satzes ohne Eintrag; gibt es ihn nicht, ist sie leer wahr. Der Plan ordnet das der Frage an die Rechtsberatung zu; sie sollte das benennen.
- (Datenschutz, bekannt aus Backend) Der Hinweis auf der Kurzakte steht nach einem Vorabruf beim Überfahren auch dann, wenn die Kurzakte nie geöffnet wurde und der Betreuer ihn erst beim späteren Öffnen sieht. Das ist richtig (zu diesem Abruf fehlt der Eintrag), aber für den Betreuer womöglich überraschend. Keine Änderung gemacht.
- (Datenschutz) `docs/datenschutz/gesundheitsdaten.md:49` beschreibt `akte_access_log` mit „wer hat welchen Teil angesehen“; ungenauer als der neue Satz → docs-Durchgang.
- Beschluss zur Verdrahtung: `PlayerBriefingModal` hat weitere Aufrufer? `grep` zeigt nur `BriefingProvider` als Nutzer, `hinweis` ist ohnehin optional.

Blockers: none

Blocked tool calls: none

Files (geändert, unversioniert im Worktree): `src/app/physio/akte/[playerId]/page.tsx`, `src/app/physio/akte/[playerId]/verletzung/[injuryId]/page.tsx`, `src/app/admin/akte/[playerId]/page.tsx`, `src/app/admin/akte/[playerId]/verletzung/[injuryId]/page.tsx`, `src/app/consent/physio/page.tsx`, `src/components/briefing/BriefingProvider.tsx`, `src/components/briefing/PlayerBriefingModal.tsx`, `scripts/test-akte-protokoll.mjs` (nur `NOCH_OFFEN`). Keine Prozesse laufen, keine Dateien außerhalb des Berichts neu angelegt.

#### Storage 1

## Storage report — ath-3uw

Did:
- **Demodaten** `scripts/seed-demo.mjs` (Z. 906–910, nur diese Stelle gelesen): die Einwilligung des Demo-Physios schreibt jetzt `version: "physio-v2"`, mit einem Kommentar, der auf `src/app/consent/physio/page.tsx` verweist. `git diff --stat`: 2 Zeilen dazu, 1 weg. `node --check` ohne Ausgabe. Das Skript habe ich **nicht** laufen lassen (zustandsbehaftet, geteilte Datenbank). Die lokale Datenbank hat für den Demo-Physio also weiter nur `physio-v1`.
- **`docs/grosses-update.md`**: neuer Abschnitt **„ath-3uw – Physios bestätigen die Zusage neu (keine Migration)“** direkt nach dem Abschnitt „0133“ (dem anderen Schritt „nach dem Code“) und vor „0153“. Er enthält die Reihenfolge (erst Code, dann Befehl, mit Grund) und was sich ändert und was nicht: nur Rolle `physio`, nur ohne `physio-v2`; Admins, Trainer, Athletiktrainer und Athleten bleiben unberührt; alte Zeilen in `consent_records` bleiben; ein zweiter Lauf ohne den Ausschluss würde Physios mit `physio-v2` noch einmal fragen. Dann die Schritte:
  - Schritt **ath-3uw-A**, Zählabfrage (`<!-- abfrage: ath-3uw-a -->`): eine Zeile je Rolle mit `profile`, `mit_zustimmung`, `wird_geleert`, `mit_physio_v2` und `einwilligungen` (Zahl der Zeilen in `consent_records`). Dazu, was HG sieht und wann er aufhört.
  - Schritt **ath-3uw-B**, Befehl (`ath-3uw-b`): `update profiles set consent_accepted_at = null where role = 'physio' and consent_accepted_at is not null and not exists (… consent_records … version = 'physio-v2')`, als CTE mit `select count(*) as geleert`. So zeigt der SQL-Editor eine Zahl statt nur „Success“.
  - Schritt **ath-3uw-C**, Prüfen: dieselbe Abfrage A noch einmal, dazu die erwarteten Werte und eine spätere Kontrolle.
  - **Rückweg** (`ath-3uw-rueckweg`), nur wenn der Code zurück muss: setzt bei Physios ohne Zustimmung, die eine Zeile `physio-v1` haben, `consent_accepted_at` auf deren `accepted_at` zurück.
  - Ein Absatz „Lokal geprüft“ mit den Zahlen aus den Proben unten.
  - Keine Platzhalter. Mein Skript lehnt `<…>`, `'<` und `${` in jedem Block ab, siehe Evidence.
- **Zeilen in den Übersichten** (nur eigene Zeilen eingefügt, keine fremde Zeile geändert, keine Überschrift angefasst):
  - 2.1 Übersicht: Zeile `ath-3uw` zwischen 0133 und 0157. `test-migrations` liest nur Zeilen der Form `| NNNN |`, die neue Zeile ignoriert es (Lauf grün).
  - 2.5 Schritt 4: ein Punkt nach 0133.
  - 2.6 Rückwege: eine Zeile nach 0133.
  - 2.7 Code zurück: ein Punkt **2a** zwischen Schritt 2 und 3, damit „Die drei Schritte“ nicht umnummeriert werden muss.
  - Die Abschnitte und Zeilen zu 0151 und 0158 habe ich nicht angefasst. Meine Einfügungen stehen nicht direkt hinter der Zeile 0157, sondern hinter 0133, damit sie nicht an Einfügungen für 0158 stoßen (Annahme über den anderen Branch, ungeprüft).
- **`scripts/test-akte-protokoll.mjs`**:
  - `nimmtSatz` sucht nicht mehr als Text in der ganzen Datei, sondern im **Syntaxbaum** (`ts.createSourceFile`, TSX). Erfüllt ist die Prüfung nur, wenn `PROTOKOLL_FEHLT_SATZ` als **Wert von `message`** steht: an den vier Seiten als JSX-Attribut `message={PROTOKOLL_FEHLT_SATZ}`, an der Kurzakte als Eigenschaft `message: PROTOKOLL_FEHLT_SATZ` (`briefing-actions.ts`). `WEGE` hat dafür eine dritte Spalte (`jsx` / `eigenschaft`). Importzeile und Kommentare sind keine solchen Knoten und zählen nicht mehr.
  - Drei neue Gegenproben: an der Seite `physio/…/verletzung/[injuryId]/page.tsx` `message="x"`; dort `message="x" /* message={PROTOKOLL_FEHLT_SATZ} */` (der Satz nur im Kommentar); an der Kurzakte `message: "x"`.
  - Kopf (Teil C) und Kommentar mit GRENZE angepasst.

Why:
- **Ausschluss über `consent_records`**: Nur so trifft ein zweiter Lauf (versehentlich oder bei einem späteren Update) keinen Physio, der `physio-v2` schon bestätigt hat. Die Fassung liest die App nicht, die Datenbank kennt sie aber.
- **Bedingung der App wörtlich übersetzt** (Skill `migration` §1): `src/lib/auth.ts:76–77` und `src/app/page.tsx:22–23`: `if (!p.consent_accepted_at) redirect(p.role === "physio" ? "/consent/physio" : "/consent");`. Das SQL `p.role = 'physio'` trifft genau diese Profile (`role` ist der Enum `user_role`; eine fehlende Rolle trifft es nicht, wie in TS, wo sie nach `/consent` geht).
- **Erst Code, dann Befehl, und der Rückweg vor Code zurück**: Die alte Seite schreibt `physio-v1` mit „DO UPDATE“. Mit vorhandener Zeile scheitert das an der fehlenden Update-Regel (Gegenprobe b unten). Läuft der Befehl vor dem Code, oder geht der Code danach zurück, kommt jeder geleerte Physio mit Zeile `physio-v1` nicht mehr hinein. Deshalb auch die Zeile in 2.7, obwohl der Brief nur „Code zuerst“ nennt: Ohne sie sperrte der dokumentierte Weg „Code zurück“ die Physios aus.
- **AST statt einer zweiten Textsuche**: Eine Suche nach `message={PROTOKOLL_FEHLT_SATZ}` als Text wäre schon durch denselben Text in einem Kommentar erfüllt. Die Gegenprobe „nur im Kommentar“ belegt, dass der Syntaxbaum das unterscheidet.

Interface:
- **Keine Schemaänderung, keine Migration, keine Rechteänderung.** Die Proben lesen den Stand und belegen ihn.
- Schreibweg der Zustimmung, belegt mit den Rechten des Physios: `consent_records` INSERT … `ON CONFLICT (profile_id, version) DO NOTHING` (= supabase-js `upsert(…, { onConflict: "profile_id,version", ignoreDuplicates: true })`), danach `profiles` UPDATE `consent_accepted_at` … RETURNING `id` (= `.update(…).eq("id", …).select("id")`). Beides gelingt zweimal. Die Spaltenberechtigung `UPDATE (consent_accepted_at)` für `authenticated` (0139) und die Regel `profiles_update` (`id = auth.uid() or is_strict_admin()`) tragen den zweiten Schritt.
- `akte_access_log` INSERT (`actor_id = auth.uid() and can_view_player(player_id)`, 0141) gelingt für Physio und Athletiktrainer an beiden Orten (akte, injury). **Wichtig für jeden Schreiber:** Die Leseregel ist `is_strict_admin()`. Ein Insert **mit** `RETURNING`, also supabase-js `.insert(…).select()`, scheitert für Physio und Athletiktrainer (Gegenprobe). Die Hilfe `ansichtProtokollieren` hängt kein `.select()` an und ist damit richtig. Wer das ändert, bricht jeden Eintrag.
- Befehl, Zählabfrage, Prüfabfrage und Rückweg: wörtlich im Abschnitt „ath-3uw“ von `docs/grosses-update.md` (Marker `ath-3uw-a`, `ath-3uw-b`, `ath-3uw-rueckweg`).

Evidence:
Alle Proben laufen gegen die lokale Datenbank (`scripts/stack-status.sh`: „stack: up (athlenergy, API-Port 55321 wie supabase/config.toml)“; letzte Migration 0158, 158 Einträge), über `docker exec -i supabase_db_athlenergy psql -U postgres -X -f /dev/stdin < <Skript in Scratch>`. Jede Probe ist **eine Transaktion mit `rollback`**. „Mit eigenen Rechten“ heißt: `set_config('request.jwt.claims', {"sub": <id>, "role": "authenticated"}, true)` und `set local role authenticated`, so wie PostgREST eine Anfrage ausführt. Der Lauf zeigt `auth.uid() = <id>` → `t` und `current_user` → `authenticated`. Skripte: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-3uw/storage/00-katalog.sql` bis `05-fahrplan-bloecke.mjs`.

Katalog vorher (`00-katalog.sql`, liest nur):
- Regeln `consent_records`: `insert` mit check `profile_id = auth.uid()`, `select` mit `profile_id = auth.uid() OR is_strict_admin()`. **Keine Regel für update oder delete.**
- Regeln `akte_access_log`: `insert` mit check `(actor_id = auth.uid()) AND can_view_player(player_id)`, `select` `is_strict_admin()`.
- `profiles_update` (w): `(id = auth.uid()) OR is_strict_admin()`. Spaltenrecht UPDATE für `authenticated`: nur `consent_accepted_at` und `must_change_password`.
- Trigger auf `profiles`: nur `cycle_freigaben_profile_wechsel` (`AFTER UPDATE OF team_id, club_id, role`), den der Befehl nicht auslöst (er setzt nur `consent_accepted_at`).
- Profile je Rolle (lokal, Demo): admin 1, athletic_trainer 1, physio 1, player 82, trainer 1, alle mit Zustimmung. `consent_records`: 1 Zeile, `physio-v1` des Physios.

**Probe 1, der Befehl** (`02-probe-befehl.sql`). Physio A ist der Demo-Physio (nur `physio-v1`). Physio B ist der Demo-Trainer, in der Transaktion zum Physio gemacht, mit eingefügter Zeile `physio-v2`.

| Stand | admin | athletic_trainer | physio | player | trainer |
|---|---|---|---|---|---|
| vorher (profile/mit_zustimmung/wird_geleert/mit_physio_v2/einwilligungen) | 1/1/0/0/0 | 1/1/0/0/0 | 1/1/1/0/1 | 82/82/0/0/0 | 1/1/0/0/0 |
| mit A und B | 1/1/0/0/0 | 1/1/0/0/0 | 2/2/1/1/2 | 82/82/0/0/0 | – |
| nach dem 1. Lauf | 1/1/0/0/0 | 1/1/0/0/0 | 2/1/0/1/2 | 82/82/0/0/0 | – |
| nach der Bestätigung von A und dem 3. Lauf | 1/1/0/0/0 | 1/1/0/0/0 | 2/2/0/2/3 | 82/82/0/0/0 | – |
| nach dem rollback | 1/1/0/0/0 | 1/1/0/0/0 | 1/1/1/0/1 | 82/82/0/0/0 | 1/1/0/0/0 |

- Gegenprobe ohne den Ausschluss über `consent_records`: `geleert` **2** (auch B), danach `rollback to savepoint`.
- Mit dem Ausschluss: 1. Lauf `geleert` **1**. Danach A `hat_zustimmung` f, B t.
- 2. Lauf sofort danach: `geleert` **0**.
- A stimmt mit eigenen Rechten zu: `INSERT 0 1`, `UPDATE 1`. Der 3. Lauf danach: `geleert` **0**.
- Rückweg: A ohne Zustimmung, nur `physio-v1` → `zurueck` **1**, `zeit_aus_physio_v1` t.
- Nur die Zeile `physio` ändert sich, die übrigen Rollen bleiben Zahl für Zahl gleich.

**Probe 1b, die Blöcke des Fahrplans wörtlich** (`05-fahrplan-bloecke.mjs <docs/grosses-update.md>`): Das Skript liest die drei Blöcke an ihren Markern aus der Datei (jeder Marker genau einmal, Platzhalterprüfung) und lässt in einer Transaktion A, B, A, B, Rückweg, A laufen, dann `rollback`. Ergebnis: B `geleert` 1. A danach physio 1/0/0/0/1, die übrigen gleich. B noch einmal `geleert` 0. Rückweg `zurueck` 1. A danach wie vorher. Nach dem rollback ist A gleich dem Stand vorher.

**Probe 2, zweimal zustimmen als Physio** (`03-probe-zustimmung.sql`). Vorher: `physio-v1`, `hat_zustimmung` t. In der Transaktion Zustimmung geleert (wie nach dem Befehl), dann mit den Rechten des Physios:
- Klick 1, Schritt 1 (DO NOTHING): `INSERT 0 1`.
- Teilerfolg simuliert (Zustimmung als postgres wieder leer).
- Klick 2, Schritt 1, die Zeile `physio-v2` steht schon: `INSERT 0 0`, **kein Fehler**.
- Klick 2, Schritt 2: `UPDATE 1`, `RETURNING` liefert die eigene Kennung (`ist_physio` t).
- Klick 3, bei schon gesetzter Zustimmung: `INSERT 0 0`, `UPDATE 1`.
- Der Physio sieht `physio-v1`, `physio-v2`.
- **Gegenprobe a**, alte upsert-Form (DO UPDATE) mit `physio-v2`, Zeile steht: `ERROR: new row violates row-level security policy (USING expression) for table "consent_records"` (Skriptzeile 57).
- **Gegenprobe b**, alter Code (`physio-v1`, DO UPDATE), Zeile `physio-v1` steht: dieselbe Meldung (Zeile 65).
- **Gegenprobe c**, Nachweis für ein fremdes Profil: `ERROR: new row violates row-level security policy for table "consent_records"` (Zeile 74).
- Nach dem rollback: `physio-v1`, `hat_zustimmung` t, wie vorher.
- psql schreibt Fehler auf stderr. Darum stehen die drei ERROR-Zeilen in der Ausgabe gesammelt, und ich habe sie über die Skriptzeilen zugeordnet (`grep -n` auf das Skript: 57, 65, 74 sind genau die drei Gegenproben).

**Probe 3, Eintrag beim Öffnen** (`04-probe-protokoll.sql`). Spieler und Verletzung aus den Demodaten; die Verletzung gehört dem Spieler (t). Vorher `log_zeilen` 13.
- Physio: `can_view_player` t. akte `INSERT 0 1`, injury mit `subject_id` `INSERT 0 1`.
- Athletiktrainer: `can_view_player` t. akte `INSERT 0 1`, injury `INSERT 0 1`.
- In der Transaktion `log_zeilen` **17**, je eine Zeile (Physio/AT × akte/injury, injury mit der Verletzungskennung).
- Gegenprobe, Eintrag im Namen eines anderen (AT schreibt mit `actor_id` des Physios): `ERROR: new row violates row-level security policy for table "akte_access_log"` (Zeile 43).
- Gegenprobe mit `RETURNING`: dieselbe Meldung (Zeile 48), siehe Interface.
- Nach dem rollback: 13.
- **Kein Weg wird systematisch abgewiesen** → kein class-a-Befund, darum kein `ask`.

**Test `scripts/test-akte-protokoll.mjs`**:
- Erst die drei neuen Gegenproben gegen die **alte** `nimmtSatz` (Textsuche): Exit 1, „3 von 74 Prüfungen fehlgeschlagen“. Jede meldet genau ihr Ziel: `FAIL Gegenprobe Seite zeigt einen anderen Satz: „src/app/physio/akte/[playerId]/verletzung/[injuryId]/page.tsx: ruft die Hilfe mit Ort „physio/verletzung“, nimmt ihren Satz, schreibt nicht selbst“ blieb grün (rot: [])`, ebenso „nur im Kommentar“ und „Kurzakte gibt einen anderen Satz zurück“.
- Mit der neuen Prüfung: `akte-protokoll: 74 Prüfungen bestanden (davon 12 Gegenproben).` (letzter Lauf nach der letzten Änderung).
- Dass die neue Prüfung nicht immer `false` liefert, zeigen die fünf echten Dateien: Für sie wird `nimmtSatz: true` verlangt, und sie sind grün.

**`node scripts/test-migrations.mjs`**: `OK – 459 Pruefungen gruen (157 Migrationen)` (nach allen Änderungen am Fahrplan).

Nicht gelaufen (Brief): `check.mjs`, `tsc`, `next build`, `angriffe.mjs` und `pruefe.mjs` (keine Rechteänderung), Browser.

Grenze der Proben: Sie laufen als SQL mit Rolle und Anspruch, **nicht als HTTP-Anfrage über PostgREST**. Eine Anmeldung als Physio war nicht möglich, ohne `.lokal/konten.json` anzulegen; das darf nur der Lead (`lokal-aufsetzen.mjs` ist zustandsbehaftet). Die Anweisungen haben die Form, die supabase-js/PostgREST erzeugen (DO NOTHING, UPDATE … RETURNING, INSERT ohne RETURNING bei `return=minimal`), sind aber nicht Byte für Byte dieselben. Regeln, Spaltenrechte und `auth.uid()` sind dieselben Objekte. Ob die Seite im Browser durchkommt, zeigt der device-Durchgang.

Questions raised:
- (An Lead, für den device-Durchgang) Der Demo-Physio hat lokal eine Zustimmung und nur `physio-v1`. Die Zustimmungsseite sieht device erst, wenn sie geleert ist. Das wäre der Befehl `ath-3uw-b`, lokal, durch den Lead oder einen storage-Durchgang. Danach bleibt eine Zeile `physio-v2` stehen, wenn device zustimmt. Ich habe nichts dergleichen getan, nichts von mir ist stehen geblieben.
- (An Lead) Ich habe den Punkt 2a in **2.7 „Code zurück“** ergänzt. Das ist eine Liste von Schritten, aber kein Abschnitt zu 0151 oder 0158. Ohne ihn sperrte „Code zurück“ nach dem Befehl jeden Physio mit Zeile `physio-v1` aus (Gegenprobe b). Falls das über den Auftrag hinausgeht: streichen und den Rückweg nur im eigenen Abschnitt lassen.
- (Hygiene, Vorschlag class h, Size S, `group:fahrplan`) 2.6 sagt im Fließtext „Ausnahmen: 0133 und 0136 gehören zu 2.7 selbst“. ath-3uw gehört jetzt auch dazu. Ich habe den Satz nicht geändert, weil er nicht meine Zeile ist. Grund für h: Die Tabellenzeile und 2.7 sagen es schon, niemand wird dadurch falsch geführt.
- (Vermutung, ich kann sie nicht prüfen) Wie viele Physios die echte Datenbank hat und wie viele davon `physio-v1` haben. Die Zählabfrage `ath-3uw-a` beantwortet es unverändert. Bis dahin baut niemand auf eine Zahl.
- (Geprüft, kein Befund) Ob ein Konto zum Physio werden kann und dabei die allgemeine Zustimmung behält, also die Physio-Bedingungen nie sieht. In `src` setzen nur `hub/actions.ts:616` und `admin/players/actions.ts:104` die Rolle, und beide nur beim **Anlegen** eines Kontos (Zustimmung leer). Über die App nicht erreichbar. Gäbe es solche Profile in der echten Datenbank, zählte sie `wird_geleert` mit, und sie stimmten einmal zu.
- Datenschutz: `consent_records` und `profiles.consent_accepted_at` sind keine Gesundheitsdaten; `docs/datenschutz/gesundheitsdaten.md` bleibt unberührt. In den Proben und im Bericht stehen keine Gesundheitswerte, nur Demo-Kennungen in den Skripten im Scratch.

Blockers: none

Blocked tool calls:
- `Edit` an `scripts/seed-demo.mjs` (Version `physio-v1` → `physio-v2`) → Meldung des Secret-Guards nach dem Aufruf: Die Ausgabe enthielt eine Zugangsangabe (Projektmuster #9, „Demo-Passwort Spieler“) → nicht wiederholt. Die Datei danach nicht mehr gelesen, nur `git diff --stat` und `node --check`.
- `grep -rn "55322\|PGPASS\|DATABASE_URL\|docker exec" scripts/stack-env.sh scripts/datenschutz/pruefe.mjs scripts/sicherheit/angriffe.mjs …` → Meldung des Secret-Guards nach dem Aufruf: Die Ausgabe enthielt eine Verbindungs-URL mit Passwort (eine Zeile aus `scripts/sicherheit/angriffe.mjs`) → nicht wiederholt und nicht benutzt. Für die Proben habe ich den Weg von `scripts/datenschutz/pruefe.mjs` genommen (`docker exec … psql -U postgres`, ohne URL).
- Keine Verweigerung durch einen Guard oder eine Berechtigung.

Files: geändert im Worktree (unversioniert): `scripts/seed-demo.mjs`, `docs/grosses-update.md`, `scripts/test-akte-protokoll.mjs`. Scratch: `00-katalog.sql`, `01-ids.sql`, `02-probe-befehl.sql`, `03-probe-zustimmung.sql`, `04-probe-protokoll.sql`, `05-fahrplan-bloecke.mjs`, dieser Bericht. Datenbank: jede Probe ist zurückgerollt, der Stand danach ist gleich dem Stand vorher (oben je „nach dem rollback“). Es laufen keine Prozesse.

### Review

#### Critical 1 (bdaf13d)

## Critical review — ath-3uw
Reviewing: diff at bdaf13d3369061fe8452edd608d16018160a1952 (`git diff b6546b7...HEAD`, drei Commits), depth standard, round 1
Verdict: concerns — keine erreichbare Lücke. Die fünf Wege, die Zustimmung und der Fahrplan halten. Es fehlen aber Zähne: Der Test sieht nicht, ob der Hinweis an `!protokolliert` hängt. Ein sechster Weg ohne Eintrag bleibt ungesehen, und diese Grenze ist nicht benannt. Am Bildschirm muss noch geprüft werden (Lead, device): /admin/akte und /admin/…/verletzung mit gescheitertem Eintrag; Kurzakte am Desktop erst überfahren (Vorladen), dann klicken, dann mit Pfeiltaste weiter.

Findings:
  - scripts/test-akte-protokoll.mjs:318-347 (`nimmtSatz`, `pruefeVerdrahtung`) — Problem: Die Verdrahtungsprüfung sieht nur, dass `message={PROTOKOLL_FEHLT_SATZ}` als JSX-Attribut dasteht. Sie sieht nicht, unter welcher Bedingung es steht. Für die vier Seiten gibt es damit keine Kontrolle, dass der Hinweis bei gescheitertem Eintrag erscheint. Der Plan sieht den Browser-Durchgang mit gescheitertem Eintrag nur für Physio-Akte, Physio-Verletzung und Kurzakte vor. `src/app/admin/akte/[playerId]/page.tsx:75` und `src/app/admin/akte/[playerId]/verletzung/[injuryId]/page.tsx:42` bleiben ohne Kontrolle (zwei von fünf Einbaustellen, conventions C). · Trigger: Mutation `{!protokolliert && (` → `{protokolliert && (` oder `{false && (` in einer der vier Seiten. `ruftHilfe`, `nimmtSatz` und `schreibtDirekt` bleiben unverändert, alle 74 Prüfungen grün (aus dem Code gelesen, nicht gefahren: der Brief verbietet eine Kopie; die Mutation läuft beim Besitzer). Der Hinweis erschiene nie oder immer. · Fix: In `nimmtSatz` (Form `jsx`) verlangen, dass das Attribut unter einem `&&` steht, dessen linke Seite `!protokolliert` ist, und dass `protokolliert` aus dem Ergebnis von `ansichtProtokollieren(` gebunden wird. Dazu eine Gegenprobe `{protokolliert && (`. Zusätzlich oder ersatzweise im device-Durchgang beide /admin-Seiten mit gescheitertem Eintrag. · Owner: backend (Testskript), Lead (device-Schritte) · Class: h — die Seiten sind heute richtig, niemand erreicht einen Fehler, nur die Kontrolle ist zu schwach · In diff: yes
  - scripts/test-akte-protokoll.mjs:280-371 und ARCHITEKTUR.md (Zeile „Protokolliert jeder Weg …“) — Problem: Ein sechster Weg, der eine Akte öffnet und gar nicht protokolliert, bleibt ungesehen. `WEGE` ist eine feste Liste. „Niemand sonst schreibt“ fängt nur einen Weg, der selbst in `akte_access_log` schreibt, nicht einen, der gar nicht schreibt. Diese Grenze steht weder im Kopf des Skripts noch in den „Grenzen“ der ARCHITEKTUR-Zeile; dort stehen nur der Tabellenname aus einer Variable und die Sichtbarkeit des Hinweises. Heute gibt es keinen sechsten Weg: `buildAkte`, `AkteView`, `InjuryDetailView` und `loadPlayerBriefing`/`getPlayerBriefing` werden nur von den fünf Wegen und ihren eigenen Modulen genutzt (grep, siehe Evidence). · Trigger: eine neue Route, etwa `/trainer/akte/[playerId]`, die `buildAkte` und `AkteView` nutzt, ohne `ansichtProtokollieren` aufzurufen: alles bleibt grün. · Fix: In Teil C verlangen, dass jede Datei unter `src/`, die `buildAkte`, `AkteView`, `InjuryDetailView`, `loadPlayerBriefing` oder `getPlayerBriefing` importiert, in `WEGE` steht oder auf einer Ausnahmeliste mit Grund (die Module selbst, `BriefingProvider`). Dazu eine Gegenprobe mit einer erfundenen Route. Mindestens aber die Grenze im Kopf des Skripts und in ARCHITEKTUR benennen. · Owner: backend (Testskript), docs (ARCHITEKTUR) · Class: h — heute gibt es keinen sechsten Weg; die geplante Neugestaltung von Akte/Kader (Entwürfe, ath-pz7) baut einen solchen Weg nicht nachweislich · In diff: yes
  - ARCHITEKTUR.md (Zeile `test-akte-protokoll.mjs`) — Problem: Die Zeile nennt „neun Gegenproben“ und eine „Textprüfung“ für den Satz. Mein Lauf meldet `akte-protokoll: 74 Prüfungen bestanden (davon 12 Gegenproben).` Der Satz wird seit dem Storage-Durchgang im Syntaxbaum geprüft. Auch der Kopf des Skripts (Teil D: „je eine Änderung an Hilfe und Aktion“) passt nicht zu den drei Gegenproben an Seite und Kurzakten-Verdrahtung. · Trigger: Wer die Zeile liest, hält die Kontrolle für schwächer und anders gebaut, als sie ist (Familie „Behauptung statt Rechnung“). · Fix: „zwölf Gegenproben“; „Satz als Wert von `message` im Syntaxbaum“; Kopf Teil D angleichen. · Owner: docs (ARCHITEKTUR), backend (Kopf des Skripts) · Class: h — Wortlaut · In diff: yes
  - src/components/briefing/BriefingProvider.tsx:74-75, 136, 158 (außerhalb der Änderung, nur gesehen) — Problem: Ein Eintrag für die Kurzakte entsteht einmal je Sitzung und Person, und zwar schon beim Vorladen. Wer dieselbe Kurzakte ein zweites Mal öffnet, bekommt sie aus dem Cache, ohne neuen Eintrag und ohne Hinweis. Überfahren und das Vorladen des übernächsten Athleten (`step` → `after`) schreiben dagegen Einträge für Kurzakten, die nie geöffnet wurden. Das Verhalten ist nicht neu (ath-pz7.15), und die Kurzakte ist keine Verletzungsakte im Sinne des neuen Satzes. Der Hinweis selbst ist richtig gebaut. · Trigger: zweimal dieselbe Kurzakte öffnen → ein Eintrag; Athlet A überfahren, nicht öffnen → ein Eintrag „view/kurzakte“. · Fix: hier keiner. Dazu nehmen, wenn die Frage an die Rechtsberatung klärt, was „Öffnen“ heißt (ledger.md, Lead). · Owner: Lead (Frage), später frontend · Class: h — für die Zusage nicht erheblich; Genauigkeit des Protokolls · In diff: no (Verhalten unverändert)
  - docs/grosses-update.md, Abschnitt „ath-3uw“, Schritt ath-3uw-B — Problem: Der Abschnitt sagt nicht, wann am Tag der Befehl laufen soll. Ein Physio, der gerade ein Formular der Akte ausfüllt, wird bei der nächsten Server-Aktion über `requirePhysio` → `requireUser` (`src/lib/auth.ts:76`) auf `/consent/physio` umgeleitet. Die Eingabe ist dann verloren. · Trigger: Befehl läuft, während ein Physio eine Behandlung einträgt. · Fix: ein Halbsatz „in einer ruhigen Minute“, wie bei 0153. · Owner: storage · Class: h — kleiner Bedienverlust, keine Daten · In diff: yes

Class closed: n/a

Evidence:
- **Fünf Wege.** Gelesen: die vier Seiten im Diff, `src/app/physio/akte/[playerId]/page.tsx` ganz, `src/lib/akteProtokoll.ts`, `briefing-actions.ts`, `BriefingProvider.tsx` ganz, `PlayerBriefingModal.tsx`-Diff, `src/lib/briefing/types.ts`.
  - Jeder Weg ruft die Hilfe nach der Zugriffsprüfung: Seiten nach `notFound()` bei `!data`, Kurzakte nach `if (!data)`.
  - Die Hilfe wirft nie. Sie fängt einen Wurf im Aufbau, beim Holen der Fabrik (`typeof client === "function"`; ein SupabaseClient ist ein Objekt), bei `from` und beim verworfenen Versprechen. Als Erfolg zählt nur `error === null`. Ins Protokoll schreibt sie nur `view/<subject> <ort> <code>`, mit geprüftem Code-Muster, ohne Person.
  - Akten-Seiten: Läuft der Eintrag in `Promise.all` neben Auswertungen, die werfen können, ist er geschrieben, aber die Seite fällt in die Fehlerseite. Das ist nicht neu und Mehrprotokollierung, kein stiller Ausfall.
  - Insert-Regel (0141): `actor_id = auth.uid() and can_view_player(player_id)`. Der Insert hat kein `.select()`; Storage belegt, dass RETURNING für Physio und AT scheitern würde.
  - Kurzakte: Der Hinweis liegt im Cache-Eintrag je `id` (`Eintrag {data, hinweis}`). `show` setzt `data` sofort auf den Treffer der neuen Person oder auf `null`. `fetchOne` übernimmt nur, wenn `wanted.current === id`. Die Fälle Vorladen-läuft-noch, dann Klick (`inFlight`, früher Rücksprung, `finally` setzt) und A angefordert, dann B aus dem Cache (A's `finally` greift nicht) habe ich am Code durchgespielt: Der Hinweis erscheint nie bei der falschen Person.
- **Zustimmung.**
  - `ignoreDuplicates` → ON CONFLICT DO NOTHING. 0077 hat für `consent_records` nur select und insert, `unique (profile_id, version)`. Eine alte Zeile `physio-v1` kollidiert nicht mit `physio-v2`. Nach einem Teilerfolg (Zeile `physio-v2` da, Profil nicht geschrieben) überspringt der zweite Klick die Zeile und schreibt das Profil.
  - `.update(...).select("id")`: Null Zeilen und `updErr` bleiben Fehler. Das Spaltenrecht `update (must_change_password, consent_accepted_at)` stammt aus 0139:65; das Leserecht auf `profiles` ist nicht entzogen.
  - Storage belegt beide Schritte zweimal mit den Rechten des Physios, dazu die alte DO-UPDATE-Form als Gegenprobe (RLS-Fehler).
  - Code zurück: Der alte Code scheitert nur bei vorhandener Zeile `physio-v1` und geleerter Zustimmung. Genau diese Physios setzt `ath-3uw-rueckweg` zurück. Physios mit Teilerfolg (v1 + v2, Zustimmung leer) trifft der Rückweg ebenfalls. Physios ohne v1 kommen mit dem alten Code ohne Konflikt hinein.
- **Fahrplan.**
  - Zeile in 2.1 „nach dem Code“, Haken in 2.5 „erst, wenn Schritt 3 fertig ist“, Rückweg-Tabelle und 2.7 Punkt 2a vor „3. Code zurück“.
  - Die Bedingung `p.role = 'physio' and consent_accepted_at is not null and not exists (… version = 'physio-v2')` stimmt mit den einzigen Weichen überein: `src/lib/auth.ts:76-77` und `src/app/page.tsx:22-23` lesen nur `consent_accepted_at` und leiten `physio` nach `/consent/physio`. Laut grep über `src` liest sonst niemand `consent_accepted_at` oder die Fassung.
  - Ein zweiter Lauf trifft niemanden mit `physio-v2`. Alle drei Blöcke sind ohne Platzhalter. Storage hat sie wörtlich an ihren Markern gegen die lokale Datenbank laufen lassen (A, B, A, B, Rückweg, A; rollback).
  - Die Erwartung „in jeder anderen Zeile 0“ in Schritt A gilt schon durch den Filter `p.role = 'physio'`. Sie ist als Prüfung schwach, die eigentliche Sicherung ist die WHERE-Klausel.
- **Testskript.**
  - `node scripts/test-akte-protokoll.mjs` → `akte-protokoll: 74 Prüfungen bestanden (davon 12 Gegenproben).`; ohne Fehlermeldung, Exitcode nicht gesondert ausgegeben.
  - `node scripts/test-migrations.mjs` → `OK – 459 Pruefungen gruen (157 Migrationen)`.
  - Teile A und B haben echte Zähne: Gegenproben für ungelesenen Fehler, nicht gefangenen Wurf, Meldung im Protokoll, Kurzakte ohne Hinweis, Admin-Client vor der Hilfe. Teil C prüft je Weg Aufruf und Ort, den Satz im Syntaxbaum und kein eigenes Schreiben. Die Lücken stehen in Befund 1 und 2.
- **Sechster Weg (grep).** `buildAkte|AkteView|InjuryDetailView|loadPlayerBriefing|getPlayerBriefing` → nur die fünf Wege plus `akteData`, `briefing/load`, `BriefingProvider` und die Views selbst. Direkte Leser von `injuries`/`injury_notes` (`startseiteBetreuerLaden`, `hub/mannschaft/[teamId]`) zeigen Übersichten, keine einzelne Akte.
- **Exportieren.** Den neuen Satz trägt `vbg_export_log` in `src/app/admin/progress/vbg/export-actions.ts:589` (eigene Tabelle, mit Hinweis bei Fehler), nicht `akte_access_log`.
- **Repo unberührt:** `git status --untracked-files=all --short` → leer. Keine Mutation, keine Kopie.

Not checked:
- Keine Mutation gefahren: Der Brief verbietet eine Kopie des Repos. Befund 1 ist aus dem Code gelesen; die Mutation `{protokolliert && (` fährt backend.
- `check.mjs`, `tsc` und `next build` liefen nicht (Brief, Maschinenlast).
- Keine Datenbank: Die Proben sind die von Storage, nicht wiederholt.
- Ob Admin (`is_strict_admin`) und Trainer auf `/admin/akte` einen Eintrag schreiben dürfen, ist ungeprüft. Storage hat nur Physio und AT geprobt. Scheiterte es für eine Rolle immer, wäre das sichtbar (Hinweis bei jedem Öffnen), aber kein Eintrag.
- Aussehen und Lage des Hinweises (device).
- Die Statistik- und Ladezeit-Checklisten treffen den Diff nicht: keine Kennzahl, kein neuer Lader. Der Eintrag läuft weiter in `Promise.all` bzw. an derselben Stelle wie vorher; `zaehle.mjs` lief nicht.

Leftovers: `test-akte-protokoll.mjs` legt bei jedem Lauf einen Ordner `akte-protokoll-*` im System-tmpdir an und räumt ihn nicht weg; mein Lauf hat einen dort hinterlassen, außerhalb des Repos.

Blocked tool calls: none

### Device check
Lead, 28.12.2026, Browser iPad quer gegen die lokale Demodatenbank (Stand bdaf13d); Skripte `evidence/ath-3uw/messung-*.mjs`. Der gescheiterte Eintrag wurde mit einem voruebergehenden Trigger auf `akte_access_log` erzeugt (danach entfernt, nachgezaehlt 0).
- Akte und Verletzung, je Physio und Athletiktrainer: heil je 1 neuer Eintrag, kein Hinweis; gescheitert 0 Eintraege, Hinweis oben, Akte offen, Server-Protokoll nennt Vorgang, Ort und Code ohne Person: match an allen vier.
- Kurzakte (Mannschaftsseite), erst ueberfahren, dann Klick: heil 1 Eintrag, kein Hinweis; gescheitert Hinweis nach dem Klick da: match.
- Physio mit geleerter Zustimmung landet auf der Zustimmungsseite, Satz woertlich, danach `/physio`; dasselbe, wenn `physio-v2` schon steht (Teilerfolg): match. Demodaten danach wiederhergestellt.
- Nicht gesehen: Hinweis der Kurzakte am Handy, Pfeiltaste zum naechsten Athleten.

#### Backend 2

## Backend report — ath-3uw

Durchgang 2: Befunde aus Critical 1 (bdaf13d), alle class h.

Did:
- **`scripts/test-akte-protokoll.mjs`, Befund 1 (Hinweis an der Bedingung):** Neue Funktion `hinweisBedingung(quelle)` im Syntaxbaum (TSX). Für jede der vier Seiten (Form `jsx` in `WEGE`) gibt es eine eigene Prüfung `<datei>: zeigt den Hinweis nur unter „!protokolliert“, und das kommt aus ansichtProtokollieren(`. Erwartet wird `{ bedingungen: ["!protokolliert"], bindung: "ansichtProtokollieren(" }`:
  - **Bedingung:** Von jedem `message={PROTOKOLL_FEHLT_SATZ}` geht die Prüfung nach oben bis zur nächsten Bedingung (`&&`, `||`, `??`, `? :`). Diese muss ein `&&` sein, das Attribut muss in ihrem rechten Teil stehen, und links muss `!protokolliert` stehen. Eine weitere Bedingung dazwischen (z. B. `!protokolliert && x && (`) ist rot.
  - **Bindung:** `protokolliert` ist in der Datei genau einmal gebunden und nie neu zugewiesen, und zwar als `{ protokolliert }` (ohne Umbenennung, ohne Vorgabewert). Die Quelle ist entweder `await ansichtProtokollieren(…)` oder dieselbe Stelle in `await Promise.all([…])`, an der der Aufruf steht. Das Ergebnis nennt bei Rot die gefundene Bedingung oder Quelle, z. B. `"protokolliert &&"` oder `"Promise.all[1]: …"`.
  - Die Kurzakte (Form `eigenschaft`) bekommt diese Prüfung nicht. Dort zeigt der Provider den Hinweis aus dem Ergebnis der Aktion, und dass die Aktion ihn nur bei gescheitertem Eintrag zurückgibt, prüft Teil B schon (Kommentar an der Stelle).
- **Befund 2 (sechster Weg):** Neue Funktion `importiertAktenbaustein(datei, quelle)` im Syntaxbaum. Dazu die Tabelle `AKTENBAUSTEINE` (Modul → Namen: `src/lib/akteData` `buildAkte`; `src/components/akte/AkteView` und `InjuryDetailView`, beide auch als Standardimport; `src/lib/briefing/load` `loadPlayerBriefing`; `src/app/admin/briefing-actions` `getPlayerBriefing`) und `AUSNAHMEN` mit Grund. Einziger Eintrag dort ist `src/components/briefing/BriefingProvider.tsx`: Er ruft `getPlayerBriefing`, den Weg der Kurzakte, der Eintrag steht in der Aktion. Als Import zählen:
  - benannte Importe, auch umbenannt (`as`);
  - der Standardimport der beiden Ansichten unter beliebigem Namen;
  - `import * as`;
  - `export … from` und `export * from`;
  - dynamisches `import("…")`.
  Jeweils mit `@/` oder relativem Pfad (aufgelöst gegen den Ordner der Datei). `import type` der Zeilentypen (`TestDefRow` …) zählt nicht, weil kein Baustein-Name dabei ist. Daraus zwei Prüfungen:
  - „Jede Datei, die einen Aktenbaustein importiert, steht in WEGE oder in AUSNAHMEN“: unbekannte Importeure = `[]`.
  - Rückrichtung „Jeder Weg und jede Ausnahme wird als Importeur eines Aktenbausteins erkannt“: Sie hält die Erkennung scharf und verhindert veraltete Ausnahmen.
- **Umbau ohne Verhaltensänderung:** Die drei bisherigen Prüfungen auf oberster Ebene („Niemand sonst schreibt“, „Die Hilfe schreibt“, „Der Satz steht nur in der Hilfe“) und `pruefeVerdrahtung` stehen jetzt zusammen in `pruefeTeilC(qs, p)`. So können die Gegenproben den ganzen Teil C über einen veränderten Satz Quellen laufen lassen. Der Wortlaut der Labels ist unverändert.
- **Acht neue Gegenproben** (Teil D):
  - `admin/akte`: `{!protokolliert && (` → `{protokolliert && (`.
  - `admin/verletzung`: dasselbe → `{false && (`. Je eine Mutation steht damit an den beiden /admin-Seiten, die der device-Durchgang nicht mit gescheitertem Eintrag sieht.
  - `physio/verletzung`: `const { protokolliert } = await ansichtProtokollieren(…` → `const protokolliert = true; await ansichtProtokollieren(…`.
  - `physio/akte`: `{ protokolliert }` an die zweite Stelle von `Promise.all` getauscht.
  - Drei erfundene Routen `src/app/trainer/akte/[playerId]/page.tsx`, nur im Speicher: benannter Import `buildAkte as lade`, relativer Standardimport `Ansicht` von `AkteView`, `dynamic(() => import("@/components/akte/InjuryDetailView"))`.
  - `BriefingProvider.tsx` ohne den Import von `getPlayerBriefing` (veraltete Ausnahme).
- **Kopf des Skripts:** Teil C beschreibt jetzt Syntaxbaum, Bedingung, Bindung und Importeure. Teil D nennt die Gegenproben je Ziel (Hilfe 5, Kurzakten-Aktion 3, Verdrahtung 8, Importeure 4) und verweist für die Gesamtzahl auf die Ausgabe. Ein neuer Absatz „WAS BLEIBT“ nennt drei Grenzen: Sichtbarkeit (device), ein Weg über einen anderen Baustein, Tabellenname aus einer Variable. Der Kommentar „GRENZE: ob der Hinweis auch gerendert wird (Bedingung, …)“ an `nimmtSatz` ist ersetzt, denn die Bedingung wird jetzt geprüft. Jede Grenze steht zusätzlich als `GRENZE:` an ihrer Prüfung.
- **`ARCHITEKTUR.md`**, Zeile „Protokolliert jeder Weg …“ (Prüfwerkzeuge): Statt „Textprüfung“ steht jetzt die Verdrahtung im Syntaxbaum (Satz als Wert von `message`, Bedingung `!protokolliert`, Herkunft aus `ansichtProtokollieren(`) und die Liste der Importeure mit `AUSNAHMEN`. „neun“ ist zu „zwanzig Gegenproben“ geworden. Die Grenzen nennen jetzt auch den Weg über einen anderen Baustein. Die Zeile „Wie wird das Öffnen einer Akte protokolliert …“ (Z. 544) habe ich nicht geändert; sie war nicht falsch.
- **`docs/grosses-update.md`**, Abschnitt ath-3uw, Schritt ath-3uw-B: Direkt unter der Überschrift und **vor** dem Marker `<!-- abfrage: ath-3uw-b -->` steht jetzt: „In einer ruhigen Minute, nicht während Physios arbeiten: Wer gerade ein Formular der Akte ausfüllt, wird beim Speichern auf die Zustimmungsseite geschickt, und die Eingabe ist verloren.“ Das ist ein ganzer Satz statt eines Halbsatzes, kürzbar. Den Platz vor dem Marker habe ich gewählt, damit zwischen Marker und SQL-Block nichts steht. Das Probe-Skript von Storage (`05-fahrplan-bloecke.mjs`) liest die Blöcke an den Markern; ob es Text dazwischen vertrüge, habe ich nicht geprüft.

Why:
- Befund 1: Die alte Prüfung sah nur, **dass** das Attribut dasteht. Die Bedingung und die Herkunft von `protokolliert` sind genau das, was zwischen dem Ergebnis der Hilfe und dem Hinweis am Bildschirm liegt (conventions C, „what sits between“). Ich prüfe die Bindung mit, weil `{!protokolliert && (` mit einem festen oder falsch zugeordneten `protokolliert` genauso tot ist wie `{false && (`.
- Die nächste Bedingung **darüber** muss genau `!protokolliert` sein, nicht nur irgendeine weiter oben. Sonst bliebe `{!protokolliert && (<div>{false && <Feedback …/>}</div>)}` grün.
- Befund 2: Die Liste der Importeure ist eine Sperre am Eingang. Eine neue Seite mit Akte muss sich entweder als Weg (mit allen Prüfungen) oder als Ausnahme mit Grund ausweisen. Ich erkenne die Importe über den Syntaxbaum statt über Text, damit Umbenennung, relativer Pfad und dynamischer Import nicht durchfallen. Die Rückrichtung verhindert, dass eine Erkennung, die nie etwas findet, still grün bleibt (Satz 4).
- Die Zählung in Teil D steht im Kopf je Ziel, die Summe nur in der Ausgabe. So wird der Kopf nicht wieder falsch, wenn eine Gegenprobe dazukommt (conventions D: „re-run, never retype“). ARCHITEKTUR nennt die Zahl, weil der Befund sie verlangt. Sie stammt aus dem Lauf unten.

Evidence:
- **Zuerst die acht neuen Gegenproben gegen die alte Prüfung** (Teil C nur in `pruefeTeilC` zusammengefasst, sonst nichts geändert; die Labels der neuen Prüfungen gab es noch nicht): sieben gelaufen, die achte („Ausnahme importiert nichts mehr“) kam erst danach dazu. `node scripts/test-akte-protokoll.mjs` → Exit 1, „7 von 81 Prüfungen fehlgeschlagen“. Jede Zeile hatte die Form `FAIL Gegenprobe <Name>: „<Label>“ blieb grün (rot: [])`, z. B. `FAIL Gegenprobe Hinweis bei gelungenem Eintrag: „src/app/admin/akte/[playerId]/page.tsx: zeigt den Hinweis nur unter „!protokolliert“, …“ blieb grün (rot: [])`. Ebenso „Hinweis nie“, „protokolliert fest statt aus der Hilfe“, „protokolliert aus dem falschen Element von Promise.all“ und die drei erfundenen Routen. `rot: []` heißt: Die alte Prüfung sah keine dieser Mutationen. Das bestätigt Befund 1 und 2 von Critical 1, jetzt gefahren statt gelesen. Keine meldete „greift nicht“, also traf jede Ersetzung genau eine Stelle.
- **Danach mit den neuen Prüfungen**, vorübergehend mit einer Ausgabe der roten Prüfungen je Gegenprobe (Umgebungsvariable; danach entfernt, `grep -c TMPZEIGE` → 0). Jede neue Gegenprobe wird rot an genau der gemeinten Prüfung, mit dem gemeinten Wert:
  - `Hinweis bei gelungenem Eintrag` → `{"bedingungen":["protokolliert &&"],"bindung":"ansichtProtokollieren("}`
  - `Hinweis nie` → `{"bedingungen":["false &&"],…}`
  - `protokolliert fest statt aus der Hilfe` → `{"bedingungen":["!protokolliert"],"bindung":"nicht als { protokolliert }: protokolliert = true"}`
  - `protokolliert aus dem falschen Element von Promise.all` → `"bindung":"Promise.all[1]: insGrant\n      ? getCycleWellnessCorrela"`
  - die drei erfundenen Routen → `["src/app/trainer/akte/[playerId]/page.tsx"]` bei „Jede Datei, die einen Aktenbaustein importiert, …“
  - `Ausnahme importiert nichts mehr` → `["src/components/briefing/BriefingProvider.tsx"]` bei der Rückrichtung
  - Die drei Gegenproben von Storage („Seite zeigt einen anderen Satz“, „nur im Kommentar“) machen jetzt zusätzlich die neue Bedingungsprüfung rot (`bedingungen: []`, kein Attribut gefunden). Die alten zwölf Gegenproben treffen weiter ihr Ziel.
- Die vier neuen Bedingungsprüfungen und die Importeur-Prüfungen sind an den echten Dateien grün. Die neue Prüfung ist also nicht immer rot.
- **Letzter Lauf nach der letzten Änderung:** `node scripts/test-akte-protokoll.mjs` → `akte-protokoll: 88 Prüfungen bestanden (davon 20 Gegenproben).` (Exit 0, keine weitere Ausgabe)
- `node scripts/test-migrations.mjs` → `OK – 459 Pruefungen gruen (157 Migrationen)` (nach der Änderung am Fahrplan)
- **Importeure heute** (grep über `src` nach den fünf Namen und den fünf Modulpfaden): Die fünf Wege und `BriefingProvider.tsx` importieren einen Baustein. Alle übrigen Importe aus `@/lib/akteData` sind `import type` von Zeilentypen oder Typen in `InjuryDetailView.tsx`/`AnamnesisPanel.tsx`, ohne Baustein-Namen. Die Prüfung meldet dasselbe (grün in beiden Richtungen).
- `git diff --stat`: `ARCHITEKTUR.md` 1 Zeile, `docs/grosses-update.md` +4, `scripts/test-akte-protokoll.mjs` +247/−22 (gerechnet aus 253/23 gesamt minus 1/1 und 4/0)
- Nicht gelaufen (Brief, Maschinenlast): `check.mjs`, `tsc`, `next build`. `test-belege` (liest ARCHITEKTUR) lief ebenfalls nicht. Meine Änderung an ARCHITEKTUR enthält keine Quelle und kein Zitat. Keine Datenbank, kein Browser. Unter `src/` habe ich nichts geändert.

Questions raised:
- (Hygiene, an Lead, Vorschlag class h, Size S, `group:protokolle`) Das Skript legt bei jedem Lauf einen Ordner `akte-protokoll-*` im System-tmpdir an (`mkdtempSync`, die Gegenproben-Fassungen von Hilfe und Aktion) und räumt ihn nicht weg; Critical 1 nennt es unter Leftovers. Meine sechs Läufe haben je einen hinterlassen, außerhalb des Repos. Ich habe ihn nicht entfernt (`rm` ist mir verboten) und das Verhalten nicht geändert (nicht im Auftrag). Fix wäre ein `rmSync(out, { recursive: true })` am Ende.
- (An Lead) Der Satz in ath-3uw-B ist ein ganzer Satz, nicht der verlangte Halbsatz. Er nennt den Grund aus dem Befund. Kürzen nach Wunsch.
- (Grenze, an critical für Runde 2) Die Bedingungsprüfung verlangt genau die Form `!protokolliert && …` unmittelbar über dem Hinweis. Richtige andere Formen (`protokolliert ? null : …`, `r.protokolliert`) würden rot gemeldet: ein Fehlalarm in die sichere Richtung. Die Bindungsprüfung geht davon aus, dass `protokolliert` einmal je Datei gebunden ist. Zwei Komponenten in einer Datei mit je eigenem `protokolliert` wären rot (sichere Richtung).
- Datenschutz: In Test und Bericht stehen keine Gesundheitswerte, nur die erfundenen Kennungen und der Name „Mia Muster“ aus den vorhandenen Attrappen.

Blockers: none

Blocked tool calls: none

Files (geändert im Worktree, unversioniert): `scripts/test-akte-protokoll.mjs`, `ARCHITEKTUR.md`, `docs/grosses-update.md`. Scratch: dieser Bericht. Keine Prozesse laufen. Außerhalb des Repos: sechs Ordner `akte-protokoll-*` im System-tmpdir aus meinen Läufen (siehe Questions).

### Documentation

## Documentation report — ath-3uw

Did:
- `docs/aenderungen.md`: eine Zeile `task/ath-3uw-zusage-physio` (28.12.) am Ende der Tabelle: neuer Satz wörtlich, Fassung `physio-v2`, bestehende Physios bestätigen einmal (Befehl nach dem Code, keine Migration, Verweis auf Abschnitt „ath-3uw“ in `docs/grosses-update.md`), Hinweis bei gescheitertem Eintrag, Zustimmen nach Teilerfolg, Grenze „Lesen direkt über die Schnittstelle wird nicht protokolliert“. Sichtbar: ja. Migration: nein.
- `docs/datenschutz/gesundheitsdaten.md`, Zeile `akte_access_log`: genau, was protokolliert wird (Öffnen von Akte, Verletzung, Kurzakte als `view`; schreibende Aktionen der Akte), die Grenze (Lesen an der App vorbei nicht), der Hinweis bei Fehler, Kurzakte schreibt schon beim Vorladen, Export steht nicht in dieser Tabelle (VBG-Export: `vbg_export_log`). `subject`-Liste um `kurzakte` erweitert.
- `docs/fehlerarchiv.md`: eine Zeile am Ende (vier von fünf Wegen lasen das Ergebnis des Eintrags nicht; Zustimmung nach Teilerfolg nie möglich; Kontrolle ohne Zähne in Runde 1). Muster: „Halb umgestellt“ und „Prüfwerkzeug ohne Zähne“ (beide vorhanden).
- `ARCHITEKTUR.md`: nicht geändert. Beide Backend-Zeilen stimmen mit dem Stand überein (geprüft: `lib/akteProtokoll`, `ansichtProtokollieren`, `PROTOKOLL_FEHLT_SATZ`, `BriefingResult`, „zwanzig Gegenproben“ = Lauf „88 Prüfungen, davon 20 Gegenproben“ aus Backend 2).

Why:
- Diff `b6546b7...HEAD`, Plan „Documentation“, Berichte Backend 1/2, Frontend 1, Storage 1, Critical 1, Device check des Leads. Die Frontend-Frage zu `gesundheitsdaten.md:49` („angesehen“ ungenauer als der neue Satz) ist damit beantwortet. Alle Zahlen (88, 20, Fassung, Sätze) stammen aus den Berichten; neu gerechnet habe ich nichts (kein Lauf erlaubt). Die Aussage über das Fehlerarchiv-Datum „am Stand `b6546b7`“ ist die Basis der Planprüfung laut Bericht.
- Aussage „Export einer Verletzungsakte steht nicht in `akte_access_log`“ stützt sich auf Frontend 1 (kein `action: "export"` in `src` gefunden) und Critical 1 (`vbg_export_log`); ob es einen Export einer einzelnen Akte gibt, ist dort Vermutung, nicht belegt.

Left for the lead:
- Kein Statuswort markiert. Die Zeile in `aenderungen.md` nennt keinen Stand von CI oder Freigabe; „Stand `<sha>`“ wie in anderen Zeilen fehlt, der Lead ergänzt ihn, wenn er es will.

Task summary (draft for the user):
- Der Satz in der Zustimmung der Physios lautet jetzt wörtlich „Das Öffnen und das Exportieren einer Verletzungsakte werden protokolliert.“ (Fassung `physio-v2`).
- Bestehende Physios bestätigen einmal neu: ein Befehl nach dem Code beim großen Update, vorher eine Zählabfrage (`docs/grosses-update.md`, Abschnitt „ath-3uw“), keine Migration.
- Scheitert der Protokolleintrag, öffnen Akte, Verletzung und Kurzakte trotzdem und zeigen oben „Dieser Zugriff konnte nicht protokolliert werden.“ (Physio und Athletiktrainer am iPad quer geprüft; Kurzakte am Handy und Pfeiltaste nicht gesehen).
- Zustimmen gelingt auch nach einem Teilerfolg. Grenze: Lesen direkt über die Schnittstelle wird nicht protokolliert.

Questions raised:
- Der Satz verspricht auch das Exportieren einer Verletzungsakte; ob es einen solchen Einzel-Export gibt, ist ungeklärt (Frontend 1, Vermutung). Gehört in die Frage an die Rechtsberatung (Lead, `ledger.md`).
- `docs/grosses-update.md` 2.6 sagt im Fließtext „Ausnahmen: 0133 und 0136 gehören zu 2.7 selbst“; ath-3uw gehört jetzt auch dazu (Storage hat es gemeldet, nicht mein Pfad im Auftrag, nicht geändert).
- `docs/befunde.md`: kein Eintrag des Tasks gefunden, den ich hätte nachtragen müssen; nicht gesucht über die B-Nummern hinaus (der Plan nennt keine).

Blocked tool calls: none

#### Critical 2 (816a4c2)

## Critical review — ath-3uw
Reviewing: diff at 816a4c2e90e3754b342abbdff6142a59d134393a (`git show HEAD`), depth quick, round 2
Verdict: pass — die Korrekturen aus Runde 1 halten. Die neuen Prüfungen werden genau an dem Label rot, das sie nennen. Der Satz in ath-3uw-B ist richtig. Eine Achse bleibt offen und ist nicht ausdrücklich benannt: der Weg des Hinweises in der Kurzakte von der Aktion bis zum Bildschirm. Class h.

Findings:
  - scripts/test-akte-protokoll.mjs:502-505 (Kommentar und `form === "jsx"`), Kopf Z. 18-25 und 35-38, ARCHITEKTUR.md Zeile „Protokolliert jeder Weg …“ — Problem: Bei der Kurzakte prüft der Test nur die Aktion, also dass `getPlayerBriefing` den Hinweis mit `message: PROTOKOLL_FEHLT_SATZ` zurückgibt (Teil B, Gegenproben). Der weitere Weg hat keine Prüfung: Aktion → `BriefingProvider.tsx:86` (`hinweis: res.hinweis ? res.message : null`) → `:168` → `PlayerBriefingModal.tsx:152` → `:293-295` (`{hinweis && <Feedback … message={hinweis} />}`). Der Kommentar an Z. 502 sagt „zeigt den Hinweis im Provider aus dem Ergebnis der Aktion; … prüft Teil B“. Das klingt, als sei die Kurzakte ganz abgedeckt. Teil B prüft aber nur die Aktion. Kopf und ARCHITEKTUR-Zeile nennen als Grenze nur „ob der Hinweis sichtbar ist, prüft nur der Bildschirm“, nicht diese Lücke im Code. · Trigger: Mutation `hinweis: null` in `BriefingProvider.tsx:86` oder `{false && (` in `PlayerBriefingModal.tsx:293`. Die Kurzakte zeigt dann nie einen Hinweis, alle 88 Prüfungen bleiben grün. Das habe ich aus dem Code gelesen und nicht gefahren: Die Tiefe ist quick, und ich habe keine Kopie gemacht. Der device-Durchgang hat den Hinweis nach Überfahren und Klick am Stand bdaf13d gesehen. Heute ist der Weg also richtig. · Fix: entweder (a) die Grenze benennen: im Kopf unter „WAS BLEIBT“, am Kommentar Z. 502 und in ARCHITEKTUR („bei der Kurzakte prüft der Test nur die Aktion; den Weg über Provider und Modal prüft nur der Bildschirm“), oder (b) eine Prüfung im Syntaxbaum: `Feedback message={hinweis}` unter `hinweis && …`, und `hinweis` aus `res.hinweis ? res.message : null`. Dazu eine Gegenprobe. Nach der Regel für Runde 2 reicht (a). · Owner: backend (Kopf, Kommentar), docs (ARCHITEKTUR) · Class: h — heute richtig verdrahtet und am Bildschirm gesehen, nur die Kontrolle fehlt · In diff: yes (Kopf, Kommentar und ARCHITEKTUR-Zeile sind geändert)
  - docs/grosses-update.md, Schritt ath-3uw-B, neuer Satz — Problem: „Wer gerade ein Formular der Akte ausfüllt“ ist enger als richtig. Jede Server-Aktion eines Physios läuft über `requireUser` (`src/lib/auth.ts:76-77`) und leitet nach `/consent/physio` um. Das gilt auch für `src/app/physio/termine/actions.ts` und `src/app/physio/actions.ts`, nicht nur für die Akte. Die Anweisung selbst („in einer ruhigen Minute, nicht während Physios arbeiten“) deckt alle Fälle ab und ist richtig. Sie steht vor dem Marker `<!-- abfrage: ath-3uw-b -->`, Marker und SQL-Block bleiben also unberührt. · Trigger: HG liest „nur die Akte“ und lässt den Befehl laufen, während ein Physio einen Termin einträgt. · Fix: „ein Formular (Akte, Termine …)“ oder „gerade etwas einträgt“. · Owner: docs/storage · Class: h — Wortlaut, die Anweisung davor schützt schon · In diff: yes

Class closed: nein, für „eine Seite öffnet eine Akte, und niemand merkt den fehlenden Eintrag“. Geschlossen sind die vier Seiten (Hilfe, Satz, Bedingung `!protokolliert`, Herkunft aus `ansichtProtokollieren(`), die Kurzakten-Aktion und ein sechster Weg über die fünf bekannten Bausteine. Offen bleiben:
  (1) Kurzakte, Provider und Modal (Befund 1). Nicht ausdrücklich benannt.
  (2) Ein Weg über einen anderen Baustein. Dazu gehören ein Wrapper oder ein Barrel, das als AUSNAHME eingetragen ist und dann von einer Route importiert wird, eine eigene Abfrage auf `injuries` oder ein API-Route. Benannt im Kopf (Z. 36-38), an der Prüfung (Z. 439-441) und in ARCHITEKTUR.
  (3) Sichtbarkeit, also Lage, Farbe oder ein Elternteil, das nie rendert. Dazu gehört auch die Form `{false && (!protokolliert && …)}` mit expliziter Klammer, denn die Prüfung sieht nur die nächste Bedingung. Benannt im Kopf, an der Prüfung (Z. 362-365) und in ARCHITEKTUR.
  (4) Ein Tabellenname aus einer Variable. Benannt an allen drei Stellen.

Evidence:
- Gelesen: `git show HEAD` ganz (ARCHITEKTUR.md, docs/grosses-update.md, scripts/test-akte-protokoll.mjs). Außerdem den Bericht „Critical 1“ und „Backend 2“ in `../athlenergy-records/hg/reporting/ath-3uw.md`, `src/app/{admin,physio}/akte/[playerId]/page.tsx` um `protokolliert`, `src/lib/auth.ts:60-95` und die Hinweis-Kette per grep in `BriefingProvider.tsx` und `PlayerBriefingModal.tsx`.
- `node scripts/test-akte-protokoll.mjs` → `akte-protokoll: 88 Prüfungen bestanden (davon 20 Gegenproben).`, ohne weitere Ausgabe. Den Exitcode habe ich nicht gesondert gelesen. Der Pfad `fail` → `process.exit(1)` steht in Z. 675-678.
- Zählung im Kopf nachgezählt: Hilfe 5 (G[0..4]), Kurzakten-Aktion 3 (G[5..7]), Verdrahtung 8 (1 „am Helfer vorbei“ + 3 Satz + 4 Bedingung/Bindung), Importeure 4 (3 Routen + 1 Ausnahme). Das sind 20 und stimmt mit Ausgabe und ARCHITEKTUR („zwanzig“) überein.
- Rot aus dem genannten Grund: `gegenprobe` verlangt, dass die Ersetzung genau einmal greift (`n !== 1` ist rot) und dass genau das erwartete Label im roten Satz steht (`rot.includes(erwartet)`). Die vier Bedingungs-Gegenproben erwarten `bedingungLabel(datei)`. Dieses Label deckt beide Teilwerte ab (`bedingungen`, `bindung`). Welcher Teil rot wurde, hat Backend 2 mit Werten belegt: `protokolliert &&`, `false &&`, `nicht als { protokolliert }: …`, `Promise.all[1]: …`. Die Importeur-Gegenproben erwarten das eindeutige `IMPORTEURE_LABEL` bzw. die Rückrichtung. Dass die alte Prüfung gegen die sieben neuen Mutationen grün blieb (`rot: []`, Exit 1 mit „7 von 81“), hat Backend 2 gefahren. Ich habe es nicht wiederholt.
- `hinweisBedingung` am Code nachvollzogen. Der Aufstieg endet an der nächsten `&&`/`||`/`??`/`? :`. Verlangt werden `&&`, das Attribut im rechten Teil und links `!protokolliert` (Klammern und `await` werden abgezogen). Ohne Bedingung → rot. Ein Hinweis in einer Hilfskomponente ohne Bedingung → rot, die sichere Richtung. `(false && !protokolliert) && …` ohne Klammer ist linksassoziativ, links steht dann nicht `!protokolliert` → rot. Bindung: genau eine Bindung, keine Neuzuweisung, als `{ protokolliert }` aus `ansichtProtokollieren(` direkt oder an derselben Stelle in `Promise.all([…])`, mit Spread-Schutz. Ein fehlendes `await` vor dem direkten Aufruf würde die Prüfung durchlassen. Das fängt `tsc`, denn die Destrukturierung eines Promise ist ein Typfehler. Hier nicht gefahren.
- `importiertAktenbaustein`: benannt (auch `as`), Standard (nur die Views), `* as`, `export … from` / `export *`, `import("…")`. Die Pfade werden über `@/` oder relativ aufgelöst. Die Rückrichtung schützt davor, dass die Erkennung stumpf wird.
- grosses-update: Der Satz steht vor dem Marker. Die Aussage stimmt mit `src/lib/auth.ts:76-77` überein (Weiche nur über `consent_accepted_at`). Physio-Aktionen außerhalb der Akte stehen in Befund 2.
- Repo unberührt: keine Datei geändert, keine Kopie, keine Mutation.

Not checked:
- Keine Mutation gefahren (Tiefe quick). Die Mutationen zu Befund 1 sind aus dem Code gelesen.
- `check.mjs`, `tsc`, `next build`, `test-migrations.mjs` und `test-belege.mjs` liefen nicht (Brief, Maschinenlast). `test-migrations` liest grosses-update; Backend 2 meldet es grün.
- Keine Datenbank, kein Browser. Statistik und Ladezeit treffen diesen Diff nicht.

Leftovers: Mein Lauf von `test-akte-protokoll.mjs` hat einen Ordner `akte-protokoll-*` im System-tmpdir hinterlassen, außerhalb des Repos. Das ist schon als Hygiene gemeldet (Backend 2, Questions).

Blocked tool calls: none

#### Backend 3

## Backend report — ath-3uw (Durchgang 3, die zwei h-Befunde aus Critical 2 an 816a4c2)
Did:
- Befund 1, Variante (a), ohne neue Prüfung. Die Grenze steht jetzt an drei Stellen: „bei der Kurzakte prüft der Test nur die Aktion; den Weg über Provider und Modal prüft nur der Bildschirm“.
  - `scripts/test-akte-protokoll.mjs`, Kopf „WAS BLEIBT“ (Z. 35-40, dazu den Absatz neu umbrochen, ohne den Wortlaut zu ändern). `BriefingProvider` und `PlayerBriefingModal` sind mit Namen genannt.
  - Derselbe Satz am Kommentar in `pruefeVerdrahtung` (vorher Z. 502-503, jetzt Z. 504-507), nach „prüft Teil B“: „Mehr nicht: …“.
  - `ARCHITEKTUR.md`, Zeile „Protokolliert jeder Weg …“ (Z. 565), als letzte Grenze angehängt.
- Befund 2: In `docs/grosses-update.md`, Schritt ath-3uw-B, heißt der Satz jetzt „Wer gerade etwas einträgt (Akte, Termine …), wird beim Speichern auf die Zustimmungsseite geschickt, und die Eingabe ist verloren.“ Er steht weiter vor dem Marker `<!-- abfrage: ath-3uw-b -->`. Marker und SQL sind unberührt.
- 2.6: „Ausnahmen: 0133, 0136 und der Rückweg von ath-3uw (2.7, Schritt 2a) gehören zu 2.7 selbst; …“.
Why:
- Befund 1: Critical Runde 2 sagt, dass (a) genügt. Der alte Kommentar klang so, als decke Teil B die Kurzakte ganz ab.
- Befund 2: `requireUser` leitet jeden Physio ohne `consent_accepted_at` auf `/consent/physio` um (`src/lib/auth.ts:76-77`, gelesen). Nach meinem grep rufen `src/app/physio/termine/actions.ts`, `src/app/physio/actions.ts` (`requirePhysio`) und `src/app/akte/actions.ts` die Wächter auf. Darum gilt die Umleitung für jeden Eintrag, nicht nur für die Akte. „Tests“ habe ich nicht in die Klammer geschrieben, weil ich keine Speicher-Aktion dazu geprüft habe.
- 2.6: Ich habe den Abschnitt gelesen, der Satz stimmt. Die Tabellenzeile ath-3uw sagt „– (2.7, Schritt 2a …)“. 2.7 Schritt 2a verlangt den Rückweg **vor** „3. Code zurück“. Er gehört also wie 0133 und 0136 zu 2.7 selbst und nicht zu „erst Code zurück, dann Rückweg“.
Evidence:
- `node scripts/test-akte-protokoll.mjs` → `akte-protokoll: 88 Prüfungen bestanden (davon 20 Gegenproben).`
- `node scripts/test-migrations.mjs` → `OK – 459 Pruefungen gruen (157 Migrationen)`
- `node scripts/test-belege.mjs` → `ok – Belege-Ratsche haelt (unbelegt 0 von 61 Quellenangaben, 46 gelesene Quellen)`
- Bei keinem der drei hat das Werkzeug einen Exitcode ungleich 0 gemeldet. Einen gesonderten `echo $?` habe ich nicht gefahren.
- `git diff --stat`: `ARCHITEKTUR.md` 1 Zeile, `docs/grosses-update.md` +5/-4, `scripts/test-akte-protokoll.mjs` +7/-3. Unter `src/` ist nichts geändert.
- Nicht gelaufen (Brief, Maschinenlast): `check.mjs`, `tsc`, `next build`.
Questions raised:
- Ein Hinweis, nicht geändert, weil der Brief „nichts sonst“ sagt: `docs/grosses-update.md`, 2.6, Satz zur Abfrage `rueckweg-vorher` (Z. 419): „(0133 und 0136 tun das nicht)“. Auch der Rückweg von ath-3uw entfernt keine Spalte. Er ändert nur `profiles.consent_accepted_at`, das die Abfrage nicht liest. Die Klammer ist also nicht falsch, aber unvollständig, gleiche Art wie Punkt 3. Ob ich sie nachziehe, entscheidet der Lead. Größe S, h.
- Mein Lauf von `test-akte-protokoll.mjs` hat wie jeder Lauf einen Ordner `akte-protokoll-*` im System-tmpdir hinterlassen, außerhalb des Repos. Das ist schon gemeldet (Backend 2).
Blockers: none
Blocked tool calls: none

### CI
GitHub startet keine Laeufe (Abrechnung), darum lokal am Endstand ed250a4, 28.12.2026: `tsc` 0; Testskripte 42 + 42 + 42 = 126 von 126, 0 rot; `next build` 0. Keine Migration, darum kein neuer Lauf von `angriffe.mjs`.

**Sammelprobe, 28.12.2026:** ath-laz 62d57f6, ath-pz7.19 f52f361, ath-cs5 00d4e5a, ath-3uw ed250a4 und ath-pz7.21 7b15d8a in dieser Reihenfolge auf b6546b7 zusammengefuehrt (Wegwerf-Branch review/sammelprobe, 16eeab3). Konflikte nur in vier Dokumenten (`evidence/sammelprobe-28-12/aufloesen.py`). `tsc` 0, 129 von 129 Testskripten, `angriffe.mjs` 278 Proben, `next build` 0.

### Gate B
HG 28.12.2026 (Dialog): „Alle sechs freigeben (Recommended)“. Merge f64c2a8 in entwicklung, Stand gleich der Sammelprobe 6cd938b (tsc 0, 129/129, angriffe 296, pruefe 0, build 0).
