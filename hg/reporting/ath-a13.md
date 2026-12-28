# Report — ath-a13

## Protocol
### Dispatched
- 28.12.2026: critical Planpruefung (standard), concerns, eingearbeitet
- 28.12.2026: backend 1
- 28.12.2026: frontend 1 (nimmt ath-ry8 mit: Klasse h, Groesse S, dieselbe Datei und Regel)
- 28.12.2026: critical Diff Runde 1 (standard)
- 28.12.2026: storage 1 (Befund 3: Abmelden von der Umleitung der Middleware ausnehmen), danach frontend 2 (Befunde 1, 2, 4, 5, 6)

### Specialist reports

## Backend report — ath-a13
Did:
- **Neu `src/lib/training/entwuerfe.ts`**: die reine Regel (kein React, kein `localStorage`) für die drei Fragen des Plans, Abschnitt „### Backend“:
  1. Welche Schlüssel Entwürfe sind: `istEntwurf`, `entwurfSchluessel`. Genau `atapp:draft:` vorn, mit Doppelpunkt. `atapp:recentExercises`, `atapp:draftX…`, `atapp:abgemeldet` und `import-hersteller:…` zählen nicht. Dazu `entwurfDatum` (Datum aus `<wer>:<Tag>:<YYYY-MM-DD>` über `lib/kalender.istKalenderdatum`, sonst `null`) und `entwurfLesen` (`null` = unlesbar: kein JSON oder kein Objekt).
  2. Echte Eingabe: `traegtEchteEingabe(entwurf)` und `ungespeicherteEntwuerfe(eintraege)`. Echt heißt: Der Entwurf weicht von seiner **eigenen** Basis ab. Eine eigene Bedingung gibt es nicht:
     - Sätze über `satzUnveraendert` und `bekannteSaetzeVon`. Ein gespeicherter Satz, der geändert, geleert oder mit „−“ entfernt wurde, zählt, ebenso ein ungespeicherter mit Inhalt. „Leer“ prüft `gleicherSatz(zeile, {})`; das ist slotStands „leer“, weil ein fehlendes Feld dort wie „“ gilt.
     - Notizen über `notizUnveraendert`.
     - Dauer und Anstrengung über `sitzungAnfrage(sitzungAusEntwurf(d, null))`: Feld ≠ Ausgangswert und kein Vorschlag der Uhr. Mit `gespeichert = null` gibt `sitzungAusEntwurf` genau die Felder zurück, die von ihren Entwurfs-Ausgangswerten abweichen. Ohne gültige `sitzungBasis` liefert es jede nicht leere Angabe. Das ist die Regel des Plans, ohne dass ich die Prüfung `istSitzungsStand` nachbaue.
     - Ohne Basis zählt jede nicht leere Angabe.
     - Lässt sich der Aufbau nicht auswerten (fremder Text, `null` im Satz), zählt der Entwurf als echte Eingabe. Lieber eine Frage zu viel als ein stiller Verlust.
     - `hasInput` und `setHasInput` werden nicht gefragt.
  3. Zeit und Frist: `versatzMessen`, `serverZeit`, `gueltigerStempel`, `naechsterStempel`, `aufraeumen`.
     - Konstanten: `STEMPEL_FELD = "geaendertAm"`, `FRIST_MS = 604 800 000` (168 h), `FRIST_TAGE = 7`.
     - Gelöscht wird erst nach mehr als 168 h seit dem Stempel, gerechnet in Serverzeit.
     - Ein Stempel, der fehlt, keine Zahl ist oder in der Zukunft liegt, wird neu gesetzt (Serverzeit); gelöscht wird dann nichts.
     - Liegt das Datum im Schlüssel weniger als 7 Berliner Kalendertage vor dem heutigen Berliner Tag des Servers (`heuteBerlin(new Date(serverJetzt))`, `daysBetween`), wird nie gelöscht.
     - Unlesbare Entwürfe fallen ohne Datumsschutz weg.
     - Offene Tage (`offen`) bleiben unberührt.
     - Ohne Serverzeit passiert gar nichts.
- **Neu `scripts/test-entwuerfe.mjs`**: 117 Prüfungen. Sie decken Schlüssel ab (auch fremde mit gleichem Anfang) und die echte Eingabe:
  - nach dem Speichern: keine;
  - nur Dauer, nur Anstrengung, nur Notiz: zählt;
  - Vorschlag der Uhr zählt nicht, mit 2 Gegenproben;
  - Entwurf ohne Ausgangswerte und ohne Basis;
  - unauswertbarer Aufbau.

  Zum Stempel: Öffnen ohne Änderung, Speichern und Zurückändern stempeln nicht neu, Tippen schon; ohne Stempel, mit Stempel in der Zukunft und ohne Serverzeit. Außerdem prüft der Test, dass `slotStand.entwurfOhneSlots` das Feld `geaendertAm` stehen lässt (Planprüfung Befund 5). Den Fall habe ich hier eingetragen statt in `test-slot-stand.mjs`, damit ich keine fremde Testdatei ändere.

  Zum Aufräumen:
  - ohne Serverzeit;
  - genau 7 Tage und 7 Tage + 1 ms;
  - uralter Stempel bei einem Datum vor 6 Tagen; Gegenprobe mit einem Datum vor genau 7 Tagen;
  - Datum in der Zukunft, Datum unlesbar;
  - unlesbarer Entwurf, auch bei frischem Datum;
  - ohne Stempel: neu gestempelt, alles andere gleich, nach 7 Tagen weg;
  - Stempel in der Zukunft;
  - offene Tage;
  - fremde Schlüssel;
  - Zeitumstellung März (167 h bleibt, 168 h bleibt, 168 h + 1 ms weg) und Oktober (168 h bleibt, +1 ms weg, 169 h weg);
  - Datumsschutz nach dem Berliner Tag statt dem Tag der Uhr: 31.03.2027 22:30 Z ist in Berlin der 01.04. Es gibt je eine Gegenprobe im März und im Oktober.

  Dazu kommt eine Quelltextprüfung, dass die Regel die slotStand-Funktionen, `heuteBerlin` und `daysBetween` ruft und weder `hasInput` noch `Date.now()` benutzt. Sie belegt nur den Aufruf, nicht die Verdrahtung. Über `ENTWUERFE_MODUL` lässt sich der Test gegen eine andere Fassung richten; die Gegenprobe läuft so.
- **`ARCHITEKTUR.md`**: eine Zeile „Welche localStorage-Schlüssel sind Trainingsentwürfe …“ direkt unter slotStand (Zeile 75).
- Keine bestehende Datei unter `src/` geändert. Aufrufer der neuen Regel gibt es noch keine; die baut frontend. `grep -rn "training/entwuerfe" src` findet nur die Datei selbst.

**Vertrag für frontend** (genau diese Aufrufe; alle Zeiten in ms seit 1970, UTC-Epoche):
1. **Serverzeit**: Das Layout gibt `serverJetzt: number = Date.now()` **auf dem Server beim Zeichnen** als Prop mit (eine Zahl, serialisierbar). Einmal je Laden, beim ersten Effekt auf dem Client: `const versatz = versatzMessen({ serverJetzt, geraetJetzt: Date.now() })` → `number | null` (Server minus Gerät). Den Wert in einem Modul oder Kontext halten und später **nicht** mit demselben, inzwischen alten `serverJetzt` neu messen: Bei Navigation im Client zeichnet das Layout nicht neu. Danach gilt jederzeit `serverZeit({ geraetJetzt: Date.now(), versatz })` → `number | null`.
2. **Stempel im Schreiber** (der Entwurfs-Effekt in `TrainingDayView.tsx`):
   - Zwei Refs: `letzter` (der zuletzt geschriebene oder wiederhergestellte Entwurf, ohne Stempel) und `stempel`.
   - Beim Wiederherstellen: `letzter.current = d` (das geparste Objekt), `stempel.current = d.geaendertAm`.
   - Im Schreiber:
     `const neu = { v, form, notes, duration, sessionRpe, curIdx, startzeit, basis, sitzungBasis, vorschlag };`
     `stempel.current = naechsterStempel({ vorher: letzter.current, nachher: neu, stempel: stempel.current, jetzt: serverZeit({ geraetJetzt: Date.now(), versatz }) });`
     dann `JSON.stringify({ ...neu, ...(stempel.current === null ? {} : { [STEMPEL_FELD]: stempel.current }) })` schreiben und `letzter.current = neu` setzen.
   - Ergebnis `number | null`. Neu gesetzt wird der Stempel nur bei einer Abweichung, die `vorher` nicht trug. Öffnen, Speichern und Zurückändern behalten den alten Stempel. Fehlt ein Stempel oder liegt er in der Zukunft, kommt die Serverzeit hinein, wie beim Aufräumen.
3. **Warnung beim Abmelden**: `ungespeicherteEntwuerfe(eintraege)` mit `eintraege = [{ schluessel, text: localStorage.getItem(schluessel) }]` für alle Schlüssel → `string[]`. Seine Länge ist n in „Auf diesem Gerät sind n Trainings nicht gespeichert“. Bei 0 ohne Frage abmelden. Unlesbare Entwürfe zählen nicht.
4. **Nach erfolgreichem Abmelden**: `entwurfSchluessel(alleSchluessel)` → `string[]`, alle entfernen, auch unlesbare.
5. **Aufräumen** (einmal je Laden, `setTimeout`): `aufraeumen({ eintraege, serverJetzt: serverZeit(...), offen: [...offeneSchluessel] })` → `{ loeschen: string[]; stempeln: { schluessel: string; text: string }[] }`. `loeschen` entfernen, `stempeln` schreiben, der Text ist fertig. Soll der mechanische Test „ein einziger Schreiber“ halten, gehört dieses Schreiben über dasselbe Modul wie der Entwurfs-Schreiber.
6. Einzelfragen: `istEntwurf`, `entwurfLesen`, `traegtEchteEingabe` (auf dem geparsten Objekt), `entwurfDatum`.

Why:
- Planprüfung Befund 1:
  - Ein Entwurf nur mit Dauer, Anstrengung oder Notiz gilt als ungespeichert. Belegt durch die Fälle „nur die Dauer“, „nur die Anstrengung“ und „nur die Notiz“.
  - Nach einem normalen Speichern kommt keine Frage. Belegt durch „nach dem Speichern (Formular = Basis, curIdx 2)“.
  - „Echt“ ist für Sätze, Notizen und Dauer/Anstrengung dieselbe Frage, die das Speichern stellt (`satzUnveraendert`, `notizUnveraendert`, `sitzungAnfrage`). Eine Eingabe gilt damit genau dann als echt, wenn das Speichern sie als Änderung schicken würde.
- Befund 5: Der Stempel richtet sich nach den Abweichungen, nicht nach dem Schreiben. Ein nur geöffneter Entwurf läuft so nach 7 Tagen ab.
- Befund 6: Es gilt die Serverzeit, mit Versatz, damit das auch ohne Netz im Training geht. Ein Stempel in der Zukunft wird neu gesetzt statt nie zu altern. Der Datumsschutz nach dem Berliner Tag des Servers bewahrt eine frische Eingabe, auch wenn die Uhr beim Schreiben nachging.
- Befund 7: Unlesbares fällt weg und zählt nicht in der Warnung.
- Die Befunde zu den Kontrollen: Fremde Schlüssel mit gleichem Anfang sind Gegenproben, und die Gegenprobe (Mutation) ist gelaufen, siehe Evidence.
- `lib/` darf aus `components/` importieren: Next und `tsc` lösen `@/components/...` auf, das Testskript über seinen Auflöser. Eine Kopie gibt es nicht. Bisher importierte `lib/` aus `components/` nur Typen (`lib/trainingDay.ts`). Dies ist der erste Import eines Werts aus `components/`. Sauberer wäre slotStand unter `lib/training/`, aber das liegt außerhalb meiner Pfade (Befund h, unten).

Evidence:
- `TZ=UTC node scripts/test-entwuerfe.mjs` → `GRUEN test-entwuerfe: 117/117 (TZ=UTC)`, Exit 0.
- `TZ=Europe/Berlin node scripts/test-entwuerfe.mjs` → `GRUEN test-entwuerfe: 117/117 (TZ=Europe/Berlin)`, Exit 0.
- Der erste Lauf war rot (3 von 117). Der Fehler lag im Test selbst: Der Vorgabewert `stempel = alt` griff auch bei übergebenem `undefined`. Danach grün.
- **Gegenprobe**: 15 mutierte Kopien der Regel im Scratch-Ordner (`mutanten.mjs` erzeugt sie, `mutanten-lauf.mjs` lässt sie nacheinander laufen), in beiden Zeitzonen. Alle 15 laufen rot mit Exit 1 und der gemeinten Prüfung, die heile Fassung grün mit Exit 0:

  | Mutante | rote Prüfung(en) |
  |---|---|
  | m01 `>=` statt `>` | „genau 7 Tage“, „168 h bleibt“ (März und Oktober) |
  | m02 ohne Datumsschutz | „uralter Stempel bei frischem Datum“ und weitere |
  | m03 UTC-Tag statt `heuteBerlin` | „Datumsschutz nach dem Berliner Tag“ (März und Oktober) |
  | m04 Vorschlag zählt | „Vorschlag der Uhr, nicht angefasst“ |
  | m05 ohne Notiz | „nur die Notiz getippt“ |
  | m06 Zukunft gilt | „Stempel in der Zukunft“ |
  | m07 Stempel bei jedem Schreiben | „Öffnen ohne Änderung: Stempel bleibt“ |
  | m08 Unlesbares bleibt | „unlesbar: weg“ |
  | m09 offene Tage ignoriert | „offener Tag: unberührt“ |
  | m10 Präfix ohne Doppelpunkt | „atapp:draftX ist keiner“ |
  | m11 ohne Dauer | „nur die Dauer getippt“ |
  | m12 entfernte Zeile zählt nicht | „gespeicherter Satz mit − entfernt“ |
  | m13 geleerte Zeile zählt nicht | „gespeicherter Satz geleert“ |
  | m14 unauswertbar → leer | „unauswertbarer Aufbau“ |
  | m15 ohne Stempel löschen | „ohne Stempel …: nicht weg, gestempelt“ |

  Im UTC-Lauf stürzte m15 nach dem richtigen FAIL noch ab (`r.stempeln[0]` fehlte). Das habe ich im Test abgefangen; im Lauf unter Europe/Berlin ist m15 sauber rot (111/117).
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- `node scripts/test-slot-stand.mjs` → `OK – 390 Pruefungen gruen`.
- `node scripts/test-heute-berlin.mjs` (durchsucht `src/` nach verbotenen Tagesformen) → `heute-berlin: 48 Prüfungen bestanden`.
- `node scripts/test-belege.mjs` (liest `ARCHITEKTUR.md`) → `ok – Belege-Ratsche haelt (unbelegt 0 von 61 Quellenangaben, 46 gelesene Quellen)`.
- `check.mjs` findet das neue Skript von selbst (`readdirSync`, `test-*.mjs`).
- Nicht gelaufen (laut Auftrag): `check.mjs`, `next build`, die lokale Datenbank, der Browser. Wie die Regel in der Ansicht verdrahtet ist, belegt dieser Test nicht; das prüfen frontend und der Device check.

Questions raised:
- **Bündelgröße (für critical/ladezeit)**: `entwuerfe.ts` zieht `components/training/slotStand.ts` (rein, 819 Zeilen; Zeilenzahl gezählt, Bytes nicht gemessen), `lib/format` und `lib/kalender` in jedes Client-Paket, das es importiert. Das Abmelde-Bauteil steht in `SideRail` auf jeder Betreuer-Seite. Wie viel das ausmacht, habe ich nicht gemessen.
- **Übergangsweise eine Frage zu viel**: Alle Entwürfe, die heute auf Geräten liegen, haben keine `sitzungBasis` (erst ath-laz.1). Steht dort eine gespeicherte Dauer, zählt sie als ungespeichert, und einmal kommt die Frage zu oft. Eine Frage zu wenig gibt es nicht. Das steht als Grenze im Kopf der Datei.
- **Für frontend und critical**: Die Liste offener Tage gilt je Tab. Das Aufräumen in Tab B kann den offenen, abgelaufenen Entwurf von Tab A löschen; Tab A hat die Werte weiter im Speicher und schreibt sie beim nächsten Zustandswechsel samt altem Stempel neu. Das ist eine Randlage, aber Teil der Frage „zweiter Tab“ im Plan.
- **Befund h (vorgeschlagen, nicht angelegt)**: `Files: src/components/training/slotStand.ts, src/lib/training/entwuerfe.ts`. Die reine Regel slotStand liegt unter `components/`, und `lib/training/entwuerfe` importiert jetzt einen Wert daraus. Gehört nach `lib/training/` (Umzug, Aufrufer und Tests umstellen). Quelle: ath-a13 backend pass 1, 28.12.2026. Class h: keine geplante Funktion baut darauf, es funktioniert. Size: S. `group:struktur`.
- Gesundheitsdaten: Die Regel liest Entwürfe nur und loggt nichts; Stempel und Schlüssel sind keine Gesundheitswerte. Kein neuer Datenweg, keine Bedenken.

Blockers: none

Blocked tool calls: none

## Frontend report — ath-a13

### Did

**Neue Dateien (alle unter `src/components/entwuerfe/`, weil `src/lib/**` Backend gehört):**
- `speicher.ts` — leichtes Modul, importiert weder `lib/training/entwuerfe` noch `slotStand`. **Der eine Schreiber** (`entwurfSchreiben`: schreibt nichts nach „abgemeldet“, ohne Speicher oder bei Wurf; Rückgabe false) und **die eine Stelle zum Entfernen** (`entwurfEntfernen`). Dazu der Zustand „abgemeldet“, der Merker `atapp:abgemeldet` (bei jedem Abmelden ein neuer Wert), `beimLaden` (Versatz einmal je Laden), `beiStorage`, `beiPageshow`, `offenAnmelden`/`offeneSchluessel` (gezählt, Strict-Mode-fest) und die Vorabfrage `liegenEntwuerfe`.
- `schreiber.ts` — `neuerSchreiber()` (Stempel in Serverzeit über `naechsterStempel`, Rückgabe `{geschrieben, echt}`) und `restauriertIstEcht`. Statisch von `TrainingDayView` importiert; zieht `entwuerfe.ts` und damit `slotStand` mit (die Seite lädt `slotStand` ohnehin).
- `ablauf.ts` — **nur per `import()` geladen** (außer in Tests): `ungespeicherteAnzahl`, `abmeldenUndLoeschen`, `fremdAbgemeldet`, `aufraeumenLaufen`.
- `Waechter.tsx` — Client-Bauteil im Wurzel-Layout (misst, hört auf `storage`/`pageshow`, räumt verzögert auf).
- `texte.ts` — alle Sätze des Dialogs und der Fehlermeldung.
- `src/components/SignOutForm.tsx` — die **eine** Stelle mit `/auth/signout`: Formular wie bisher, Frage, Nachladen des Ablaufs.

**Geändert:**
- `src/app/auth/signout/route.ts` — nur `POST`; Unterscheidung der Aufrufer am `Accept`-Header (siehe unten).
- `SignOutButton.tsx`, `SideRail.tsx`, `consent/page.tsx`, `consent/physio/page.tsx`, `expired/page.tsx` — rendern `SignOutForm` mit denselben Klassen wie vorher (alle fünf Stellen).
- `src/app/layout.tsx` — `<Waechter serverJetzt={Date.now()} />` vor den Seiten.
- `src/components/training/TrainingDayView.tsx` — alle Zugriffe auf `localStorage` weg; Schlüssel aus `ENTWURF_PRAEFIX`; Schreiben über `schreiber.current.schreibe`, Entfernen über `entwurfEntfernen`; offener Tag trägt sich ein; `beforeunload` beginnt mit `if (istAbgemeldet()) return;`; ath-ry8 Teil 1–3.

**Neue Tests:**
- `scripts/test-entwurf-ablauf.mjs` — 179 Prüfungen, davon rund 35 Mutanten (Quelltext-Kopie mit einer Abweichung, geladen unter dem echten Pfad). Jeder Mutant muss rot werden; ein Wurf zählt als rot. Deckt Speicher, Schreiber, `restauriertIstEcht`, Ablauf (Reihenfolge Abmelden → Entfernen → Weiterleiten, acht Fehlerfälle, `opaqueredirect`), Aufräumen und die Route (Stub für `next/server` und `@/lib/supabase/server`).
- `scripts/test-entwurf-verdrahtung.mjs` — 57 Prüfungen, R1–R10 als Texttest auf `src` ohne Kommentare. Je Regel mindestens eine Gegenprobe; eingepflanzte Umgehungen als zusätzliche Datei: `setItem`, `removeItem`, `localStorage.clear()`, zweiter Anfang `atapp:draft:`, `/auth/signout` per Formular, per `fetch`, `signOut(`; ferner fehlende Frage, fehlendes `istAbgemeldet`, statischer Import des Ablaufs und mehr.

### Antworten auf die Punkte der Vorgabe

**1. Wie die Route die Aufrufer unterscheidet.** Am `Accept`-Header. Ein Formular ohne JavaScript schickt `text/html…` und bekommt wie heute `303 → /login`. `fetch` mit `Accept: application/json` bekommt `200 {ok:true}` oder `502 {ok:false}` ohne Weiterleitung. Ein `<form>` kann `Accept` nicht setzen, also kann ein Formular nie die JSON-Antwort auslösen. Nur `POST` ist exportiert. Gegenproben: GET, immer-JSON, nie-JSON, 307 statt 303, Fehler als Erfolg, Wurf als Erfolg.

**2. Reihenfolge und Fehler.** Auf dem Server abmelden → erst bei Erfolg „abgemeldet“ markieren und Entwürfe nach der **aktuellen** Schlüsselliste entfernen (ohne `await` dazwischen) → `/login`. Bei Fehlerstatus, `{ok:false}`, leerem Objekt oder Netzfehler (`fetch` wirft) wird nichts verändert und es erscheint ein Satz: „Abmelden fehlgeschlagen (Verbindungsproblem?), es wurde nichts gelöscht.“ Eine Middleware-Weiterleitung (`opaqueredirect`, keine Sitzung mehr) zählt als abgemeldet.

**3. Nach „abgemeldet“ schreibt nichts mehr.** Der einzige Schreiber prüft den Zustand; Effekt, Zeitgeber, Unmount-Pfad und der `entwurfNeu`-Zähler laufen alle durch ihn (R5/R6). Zweiter Tab: `storage`-Ereignis mit **neuem** Wert (nicht „Merker vorhanden“; Merker entfernt oder unverändert zählt nicht). Zurück-Taste: `pageshow` mit `persisted` lädt nur neu, wenn sich der Merker seit dem Laden geändert hat. Der Inhalt wird vorher verborgen (`visibility:hidden`).

**4. Genau eine Frage.** `beforeunload` bricht bei „abgemeldet“ sofort ab. Der Dialog steht im Portal (SideRail hat `backdrop-blur`, design-system 6).

**5. Rennen zwischen Frage und Klick (zweiter Tab).** Gelöscht wird nach der Schlüsselliste **im Moment des Klicks**. Was in einem anderen Tab zwischen Frage und Klick getippt wurde, wird **ohne zweite Frage** mitgelöscht; die Zahl im Dialog stammt vom Öffnen. Das Gleiche gilt für Eingaben während des laufenden Abmelde-`fetch`. Der andere Tab lädt per `storage`-Ereignis neu und verliert seine Werte im Speicher. Das ist die Folge der Entscheidung „beim Abmelden alles weg“.

**6. Serverzeit.** Aus dem **Wurzel-Layout**, `Date.now()`, einmal je Laden gemessen. Das Wurzel-Layout bedient Athlet (`/training`), Betreuer (`/hub /admin /trainer`), Physio, Login, Consent und `/expired`; es ist wegen `getLocale()` (Cookies/Header) ohnehin dynamisch, es entsteht also keine zusätzliche Runde und keine Seite wird dynamisch. Die Unterlayouts `training`, `hub`, `trainer`, `admin` und `physio` bleiben unberührt (R7 prüft: nur dort, nicht doppelt, und vor den Seiten).

**7. Aufräumen.** Einmal je Laden, 5 s verzögert (`setTimeout`; `requestIdleCallback` fehlt in iOS-Safari). Es lädt den Ablauf nur, wenn überhaupt ein Entwurfsschlüssel da liegt (`liegenEntwuerfe`), sonst bleibt das Bundle unberührt. **Auch auf `/login`**: Es hängt nur am Alter, nicht an einer Person. Eine abgelaufene Sitzung landet dort, und nach 7 Tagen sollen keine alten Entwürfe mehr auf der Platte liegen, auch wenn sich niemand anmeldet. Frische Entwürfe bleiben (Frist 7 Tage, Datum im Schlüssel). Offene Tage (`offenAnmelden`) werden übersprungen.

**8. Bundle.** `ablauf.ts` (und damit Regel und `slotStand`) lädt nur über `import()` beim Absenden und im verzögerten Aufräumen. `speicher.ts`, `texte.ts`, `Waechter.tsx` und `SignOutForm.tsx` ziehen weder Regel noch `slotStand` statisch (R9 geht den Importgraphen ab, mit Gegenproben). **Lässt sich der Chunk nicht laden, wird nicht abgemeldet:** ein Satz, Ende. Sonst ließe sich das Abmelden ohne die Frage vollziehen, die ohne die Regel nicht gestellt werden kann. Nach dem ersten Aufräumen liegt der Chunk im Browser-Cache; wer vorher offline ist, kann sich nicht abmelden, das ist gewollt. Wer ganz ohne JS abmeldet, löscht nichts (siehe Grenzen).

**9. ath-ry8 (alle drei Teile umgesetzt, keiner gestrichen):**
1. Nach dem Speichern zeigt `clearDraft()` auch `setSavedAt(null)`: „gesichert“ verschwindet.
2. Hinweis und `dirty` folgen der Regel auf dem **wiederhergestellten** Zustand (`restauriertIstEcht`), nicht mehr `hasInput`: auch Notiz, Dauer, Anstrengung lösen ihn aus. Die Startphase wird weiter übersprungen bei `hasInput || echteEingabe`.
3. Ein Entwurf nur mit Position (nach sauberem Speichern mit `curIdx≠0`) wird weiter geschrieben, zeigt aber kein „gesichert“ und zählt nicht als echte Eingabe.

### Sichtbare Änderungen (vorher → nachher)

1. **„✓ gesichert …“** (Kopf der Trainingsseite) und **„Auf dem Gerät gesichert“** (☰-Übersicht): vorher blieben beide nach dem Speichern stehen und erschienen auch für einen reinen Positions-Entwurf. Nachher verschwinden sie beim Speichern und erscheinen nur bei echter Eingabe.
2. **Banner „Nicht gespeicherte Eingaben wiederhergestellt“, Zeile „Ungespeicherte Eingaben“ und die `beforeunload`-Warnung:** vorher nur bei erfassten Sätzen. Nachher auch bei Notiz-, Dauer- oder Anstrengungs-Entwurf; nicht mehr bei einem Entwurf, der nur gespeicherte Werte enthält.
3. **Neuer Dialog vor dem Abmelden** (nur wenn echte ungespeicherte Eingaben da sind): Titel „Nicht gespeicherte Eingaben“, Satz „Auf diesem Gerät ist 1 Training nicht gespeichert. Beim Abmelden wird es gelöscht.“ / „…sind n Trainings…“, Knöpfe `btn-danger` „Abmelden und löschen“ und `btn-secondary` „Abbrechen“ (Fokus auf Abbrechen, Escape und Hintergrund-Tipp brechen ab). Vorher: sofort abgemeldet, ohne Frage. Bestehende Klassen, keine neue Schriftgröße (Ratsche grün).
4. **Neue Fehlermeldung** (`FesteMeldung`, ein Satz), wenn das Abmelden scheitert. Vorher: Seite lud neu oder zeigte einen Fehler der Route.
5. **Andere Tabs und Zurück-Taste:** nach dem Abmelden wird der Inhalt verborgen und die Seite lädt neu → Login. Vorher: der andere Tab blieb mit den Entwurfsdaten stehen.
6. Die **fünf Abmelde-Knöpfe** (Seitenleiste, `SignOutButton` in physio/admin/profil, Consent, Consent-Physio, `/expired`) sehen aus wie vorher: gleiche Klassen, gleicher Text.

### Grenzen (benannt, nicht behoben)

- **Ohne JavaScript oder vor der Hydration** schickt das Formular direkt ab: es meldet ab, löscht aber nichts und fragt nicht. Die Entwürfe bleiben dann bis zum Aufräumen (7 Tage) oder zum nächsten Abmelden.
- **Serverzeit:** gemessen einmal je Laden. Eine lange geöffnete Seite rechnet mit dem Versatz vom Laden; eine gecachte Seite (Zurück-Cache) trägt eine alte Serverzeit. Beides beeinflusst nur Stempel und Frist um die Zeit der offenen Seite.
- **Ein Entwurf ohne `basis`** (älterer Stand) wird vorsichtig als echte Eingabe gezählt: eine Frage zu viel statt eine zu wenig (Satz 2).
- **Aufräumen im Tab B** kann den offenen, abgelaufenen Entwurf von Tab A löschen, denn die Liste offener Tage gilt je Tab; Tab A schreibt ihn bei der nächsten Änderung mit dem alten Stempel zurück (im Backend-Bericht schon vermerkt).
- `lib/training/entwuerfe.ts` importiert einen Wert aus `components/` (`slotStand`): Richtung falsch, im Backend-Bericht als Befund h genannt.
- Der Anfang `atapp:draft:` steht jetzt an zwei Stellen: in der Regel (`ENTWURF_PRAEFIX`) und als `ENTWURF_VORABFRAGE` in `speicher.ts`, weil der leichte Speicher die Regel nicht laden darf. `test-entwurf-ablauf.mjs` hält beide gleich (Prüfung plus Mutant), `test-entwurf-verdrahtung.mjs` erlaubt den Anfang nur in diesen zwei Dateien. Das ist eine bewusste zweite Antwort auf dieselbe Frage mit Test, kein stilles Duplikat.

### Why

Die Vorgabe verlangt, dass nichts den Entwurfsspeicher am Schreiber und am Entferner vorbei anfasst und `/auth/signout` nur an einer Stelle erreicht wird. Beides ist nur durch einen Texttest dauerhaft zu halten, weil die Testskripte kein JSX kompilieren. Die Aufteilung in `speicher.ts` (leicht, auf jeder Seite) und `ablauf.ts` (schwer, nachgeladen) ergibt sich aus dem Bundle: Die Regel zieht `slotStand` mit und gehört nicht in jede Seite. Der `Accept`-Header war die kleinste Lösung, die das Formular ohne JavaScript unverändert lässt und mit zwei Aufrufern auskommt. Das Wurzel-Layout für die Serverzeit, weil es alle Rollen bedient und nichts dynamisch macht, was es nicht schon war.

### Evidence

Alle Läufe am Stand der Ablage zum Zeitpunkt des Berichts. Der erste Lauf von `test-slot-stand.mjs` war **rot** (4 FAIL und eine Ausnahme der Gegenprobe), weil meine Umformatierung zwei Textstellen verschoben hatte, die der Test wörtlich sucht (`sitzungBasis: sitzungBasis.current, vorschlag: vorschlagWert…` in einer Zeile; `setzeSitzung(sitzungAusEntwurf(d, initialSession));`). Ich habe den **Quelltext** angepasst, nicht den Test (die Zeilen sind zusammengelegt, `sitzungWieder` ist weg; `restauriertIstEcht` ruft `sitzungAusEntwurf` selbst, dieselbe reine Rechnung). Danach grün.

| Prüfung | Ergebnis |
|---|---|
| `npx tsc --noEmit` | Exit 0, keine Ausgabe (nach der letzten Änderung wiederholt) |
| `node scripts/test-entwurf-ablauf.mjs` (System-TZ, UTC, Europe/Berlin) | GRUEN 179/179 (alle drei) |
| `node scripts/test-entwurf-verdrahtung.mjs` | GRUEN 57/57 |
| `test-entwuerfe.mjs` UTC / Europe/Berlin | GRUEN 117/117 / 117/117 |
| `test-slot-stand.mjs` UTC / Europe/Berlin | OK 390 / OK 390 |
| `test-design.mjs` | ok, Ratsche hält (`text-[…]` 491 Vorkommen, 19 Größen, 123 unter 11px) |
| `test-actionguard.mjs` | OK 99 |
| `test-ladezeit.mjs` | ok (88 Seiten, 274 Runden, 741 Abfragen, 336 ohne Riegel) |
| Weitere Skripte, die geänderte Dateien laden: `test-trainingday` 296, `test-einheit-datum` 342, `test-versuch` 60, `test-heute-berlin` 48, `test-rail` 90, `test-navigation` 20, `test-passwort` 35, `test-sicherheit` 10, `test-analyse-rechte` 19, `test-startseite` 58, `test-startseiten-rollen` 49, `test-athlet-leiste` 22, `test-fehlerseite` 12, `test-labels` 22, `test-belege` (unbelegt 0 von 61), `test-csp` 12 | alle grün |

Zur Aussagekraft: Die Gegenproben beider neuen Skripte sind je **eine** eingepflanzte Abweichung, und beim Lauf wird die gemeinte Meldung geprüft, nicht nur „rot“. Beim Bau fielen zwei Gegenproben durch (R4 „Fehlerstatus fehlt“ und R5 „Schreiber ignoriert abgemeldet“ blieben grün, weil die Suchstelle nicht stimmte), außerdem fand der Test von sich aus meine eigene Umgehung in `ablauf.ts` (`/auth/signout` dort ist der nachgeladene Teil des Bauteils und steht jetzt ausdrücklich auf der Liste). Beides ist behoben. `check.mjs`, `next build` und ein Dev-Server sind laut Vorgabe nicht gelaufen. **Das belegt Text und Logik, nicht das Verhalten im Browser.**

### Questions raised

- **Sicht auf offene Fragen an die Zentrale:** Ist `visibility:hidden` mit anschließendem Neuladen (andere Tabs, Zurück-Taste) als kurzes Aufblitzen in Ordnung? Alternative wäre ein Vollbild-Hinweis; das wäre ein neues Element, daher nicht gebaut.
- **Mögliche neue Befund-Beads (Vorschlag, ich schreibe keine):**
  - h/S: Die Liste offener Tage gilt je Tab (Tab B räumt den offenen, abgelaufenen Entwurf von Tab A weg).
  - h/S: Der Einheiten-Entwurf von gestern ist unerreichbar, wird aber als ungespeicherte Eingabe gezählt, die Frage kann also einen Entwurf nennen, den der Athlet nicht mehr öffnen kann.
  - h/S: Doppelte Konstante `atapp:draft:` (Regel und Vorabfrage), nur durch Test gehalten; Backend könnte `ENTWURF_PRAEFIX` aus einem leichten Modul exportieren.
- Sensible Daten: kein neuer Gesundheitswert wird gespeichert, geloggt oder an Dienste geschickt. Der Merker `atapp:abgemeldet` enthält nur Zeit und Zufallszahl.

### Blockers

none

### Blocked tool calls

none

Offen für den Device-Durchgang (nichts davon habe ich im Browser gesehen): zwei Tabs mit Entwurf und Abmelden im ersten; Zurück-Taste nach dem Abmelden; Abmelden ohne Netz (Fehlersatz, nichts gelöscht); Dialog im iPad-Querformat mit Seitenleiste; `beforeunload` in iPad-Safari; die fünf Abmelde-Knöpfe auf Aussehen und Tippfläche; Abmelden mit deaktiviertem JavaScript.

### Review
Runde 1 (standard) an 59616e5: concerns, 3 Klasse a, 4 Klasse h. Voller Bericht: `evidence/ath-a13/critical-1.md`.
- Befund 1 (a, im Diff): nach einem Deployment laesst sich der nachgeladene Teil nicht holen, Abmelden geht nicht → frontend 2.
- Befund 2 (a, im Diff): eine Weiterleitung galt als gelungenes Abmelden → frontend 2.
- Befund 3 (a, ausserhalb des Diffs): die Middleware leitet das Abmelden um, wenn das Erneuern der Sitzung scheitert → storage 1. Aufgenommen, weil Befund 2 ohne ihn nicht zu beheben ist (Entscheidung des Leads).
- Befunde 4, 5, 6 (h) → frontend 2. Befund 7 (h, offene Tabs beim Ausrollen neu laden) → docs.
