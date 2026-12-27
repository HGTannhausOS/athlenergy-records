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
