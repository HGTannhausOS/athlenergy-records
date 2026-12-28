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

## Storage report — ath-a13 (Durchgang 1: Middleware, Befunde 2 und 3 aus critical Runde 1)

Did:
- `src/lib/supabase/middleware.ts:99-107`: `const isSignOutRoute = path === "/auth/signout";` (genauer Vergleich, kein Präfix) und `&& !isSignOutRoute` in der Bedingung „nicht angemeldet → /login“. Sonst nichts geändert: Frist, Cookie-Weiche, Einwilligungsrouten und „angemeldet auf /login → /“ sind unverändert. Kommentar auf Deutsch, nennt ath-a13 / critical Runde 1 Befund 3.
- Neu: `scripts/test-middleware-abmelden.mjs` (wird von `check.mjs` über `test-*.mjs` automatisch mitgenommen). Er lädt das **echte** `updateSession` (per `ts.transpileModule`, wie die anderen Testskripte) mit dem **echten** `NextRequest`/`NextResponse` aus `next/server` 14.2.35. Ersetzt ist nur `@supabase/ssr`: `createServerClient` gibt ein `getClaims()` zurück, das je Fall antwortet. Die Frist von 3000 ms läuft im Test sofort ab (`setTimeout` auf 0). Abweichung vom Auftrag: Der Auftrag sagte „Supabase- und Next-Teile ersetzt“. Ich habe Next echt gelassen, weil sich nur so prüfen lässt, welche Cookies die Route sieht (`x-middleware-request-cookie`) und welche die Antwort setzt (`set-cookie`). Der Teil ist leicht, es startet kein Server.
- Nicht angefasst: `src/components/**`, `src/app/**`, `test-entwurf-*.mjs`, `test-entwuerfe.mjs`, die lokale Datenbank.

Why:
- **Die Behauptung des Reviews, nachgelesen in auth-js 2.108.1** (`node_modules/@supabase/auth-js/dist/main/GoTrueClient.js`, supabase-js 2.108.1, @supabase/ssr 0.5.2):
  - `getClaims()` gibt den Fehler von `getSession()` zurück (`:5087-5090`): `const { data, error } = await this.getSession(); if (error || !data.session) { return this._returnResult({ data: null, error }); }`
  - `__loadSession` erneuert eine ablaufende Sitzung und gibt dessen Fehler weiter (`:2465-2468`): `const { data: session, error } = await this._callRefreshToken(currentSession.refresh_token); if (error) { return this._returnResult({ data: { session: null }, error }); }`
  - `_callRefreshToken` entfernt die Sitzung nur bei Fehlern, die nicht wiederholt werden (`:4097-4101`): `if (!(0, errors_1.isAuthRetryableFetchError)(error)) { await this._removeSession(); }`
  - `_signOut` ohne Sitzung (`:3293-3313`): Ein Sitzungsfehler, der kein `AuthSessionMissingError` ist, kommt als `{ error: sessionError }` zurück, **bevor** etwas entfernt wird. Ohne Sitzung gibt es `{ error: null }` nach `_removeSession()`.
- **Korrektur am Mechanismus (wichtig für Befund 2 und 3):** Netz- und 502/503/504/52x/530-Fehler kommen **nicht** schnell als Fehler zurück. `lib/fetch.js:32-41,122` macht daraus `AuthRetryableFetchError`, und `_refreshAccessToken` (`:3865-3881`) wiederholt mit Backoff, solange `Date.now() + 200·2^attempt - startedAt < 30000` gilt. Gerechnet mit `node -e`: Scheitert jede Anfrage sofort, laufen die Versuche bei 0, 200, 600, 1400, 3000, 6200, 12600 und 25400 ms, und der Fehler kommt nach 25400 ms. Bei 50 ms je Anfrage nach 25800 ms, bei 500 ms nach 29400 ms. Die Middleware bricht nach 3000 ms ab (`claims === null`). Mit Cookie lässt sie dann **schon vor dieser Änderung** durch (`middleware.ts:86`). Schnell zurück kommt dagegen ein Fehler, den auth-js **nicht** wiederholt: HTTP 500 oder 429 (`AuthApiError`, `fetch.js:82`) oder eine Fehlerantwort ohne JSON (`AuthUnknownError`, `fetch.js:47`). Dann gilt:
  - `_removeSession()` läuft, und über `SIGNED_OUT` ruft `@supabase/ssr` `setAll` mit dem geleerten Cookie auf (`createServerClient.js:36-53`). Das geschieht **vor** der Rückgabe, weil `_notifyAllSubscribers` auf die Rückrufe wartet (`GoTrueClient.js:4121-4129`).
  - `setAll` schreibt das Löschen in `supabaseResponse`. Die alte Umleitung gab aber ein neues `NextResponse.redirect` zurück, und das Löschen ging verloren.
  - Das Refresh-Token blieb also im Cookie, `signOut()` lief nie. War der 500/429 vorübergehend, gilt das Token auf dem Server weiter, und der nächste Aufruf nach der Erholung erneuert die Sitzung.
  - Befund 3 ist also erreichbar, Klasse a bleibt, nur der Auslöser ist ein anderer: 500, 429 oder eine Antwort ohne JSON beim Erneuern statt „Netz oder 5xx“. Dasselbe gilt für den Auslöser von Befund 2 (`opaqueredirect`).
- **Cookies auf diesem Weg** (im Test geprüft, mit dem echten Next-Response-Objekt):
  - Fehler mit Entfernen: Die Route sieht `sb-…-auth-token=` (geleert), und die Antwort trägt `Set-Cookie` mit `Max-Age=0`.
  - Erneuerung: Die Route sieht das neue Cookie, und die Antwort setzt es.
  - Fehler ohne Entfernen: Die Route sieht das alte Cookie unverändert. `signOut()` kann es also lesen und versucht selbst zu erneuern.
  - Wie Next die überschriebenen Request-Köpfe an die Route gibt und `set-cookie` in die Antwort übernimmt, habe ich gelesen, nicht laufen lassen: `next/dist/server/lib/router-utils/resolve-routes.js:353-378` (Request-Köpfe, auch `cookie`) und `:397-403` (Antwortköpfe). Das ist der Weg des eigenen Next-Servers. Für Vercels Edge-Laufzeit ist es nicht nachgelesen.
- **Was ohne Anmeldung neu erreichbar wird:** nur die Route `/auth/signout`.
  - Sie exportiert nur `POST`. Next beantwortet jede andere Methode mit 405 und leerem Körper (`next/dist/server/future/route-modules/app-route/helpers/auto-implement-methods.js:20-25`: `handlers[method] ?? handleMethodNotAllowedResponse`). OPTIONS beantwortet Next mit 204 und `Allow: OPTIONS, POST` (`:45-67`).
  - Ein POST ohne Sitzung führt zu `signOut()` mit `{ error: null }`: 303 auf /login oder `{ ok: true }`. Daten liest die Route nicht.
  - Ein fremdes Formular schickt mit SameSite=Lax keine Cookies mit, also gibt es nichts abzumelden. Das war vorher genauso.
  - Kein Präfix: `/auth/signoutx`, `/auth/signout/x` und `/auth` leiten weiter auf /login um (im Test). `next.config` setzt weder `trailingSlash` noch `basePath` (grep, keine Treffer).
- **Folge für den Frontend-Durchgang (Befund 2):** Ein POST auf `/auth/signout` bekommt von der Middleware keine Weiterleitung mehr. Die einzige verbleibende Umleitung der Middleware betrifft `/login` mit Sitzung. Eine Weiterleitung kann nur noch der Nicht-JSON-Zweig der Route schicken, und den erreicht `fetch` mit `Accept: application/json` nicht. `opaqueredirect` kann also als Misserfolg gelten.

Interface:
- `updateSession(request)` (`src/lib/supabase/middleware.ts`): gleiche Signatur. Neu: Für `pathname === "/auth/signout"` gibt es nie die Umleitung „nicht angemeldet → /login“. Die Middleware gibt `supabaseResponse` zurück, mit allen Cookies, die sie beim Erneuern gesetzt oder geleert hat, in der Anfrage an die Route und in der Antwort.
- Für frontend: `abmeldungGelungen` in `src/components/entwuerfe/ablauf.ts` kann `opaqueredirect` als `false` werten. Test und Gegenprobe in `scripts/test-entwurf-ablauf.mjs:462,569` drehen sich um (Befund 2). Bleibt die Auth-Störung bestehen, antwortet die Route auf dem JSON-Weg mit 502, nachdem `signOut()` bis rund 25 s erneuert hat (gerechnet, siehe oben). Ob Vercel die Funktion vorher abbricht (dann 504), habe ich nicht geprüft (Vermutung: hängt von der eingestellten `maxDuration` ab). Beides ist „nicht ok“, und die Seite löscht nichts.

Evidence:
- `node scripts/test-middleware-abmelden.mjs` → `middleware-abmelden: 36 Prüfungen bestanden (davon 7 Gegenproben).` Exitcode 0.
- `node scripts/test-middleware-abmelden.mjs --zeige` listet, was je Gegenprobe rot wurde. In keiner Gegenprobe wurde etwas als „Ausnahme“ rot:
  - „ohne Ausnahme“ (`isSignOutRoute = false`): 9 rot, alle 9 Prüfungen „/auth/signout geht durch“ und die Cookie-Prüfungen an der Route, darunter „Refresh-Fehler mit Cookie: POST /auth/signout geht durch“ und „Refresh-Fehler ohne Cookie: …“.
  - „Ausnahme nicht in der Bedingung“: dieselben 9.
  - „Präfix statt genauer Pfad“ (`startsWith`): genau 4 rot, nämlich `/auth/signoutx` und `/auth/signout/x`, je mit und ohne Cookie.
  - „Ausnahme für alles“ (`true`): 11 rot, alle Fälle mit geschützter Seite und Präfix.
  - Route-Exporte: Die Prüfung „route.ts exportiert nur POST“ (TypeScript-AST) wird bei jeder der drei eingepflanzten GET-Formen rot (Funktion, Konstante, `export { G as GET }`).
- Fälle im Test: Fehler mit und ohne Cookie, Fehler mit Entfernen, keine Sitzung, Frist mit und ohne Cookie, angemeldet, erneuert. Jeder Fall läuft gegen `/auth/signout` (POST, ein GET), `/training`, `/auth/signoutx`, `/auth/signout/x`, `/auth` und `/login`.
- `npx tsc --noEmit` → keine Ausgabe, Exitcode 0.
- Nicht gelaufen (laut Auftrag): `check.mjs`, `next build`, Dev-Server, Datenbank, `angriffe.mjs`, `pruefe.mjs`. Es ändert sich kein Recht in der Datenbank, deshalb gibt es keine Live-Probe gegen Rollen. Die Route selbst lief nicht in einem Server: ihr 405 auf GET steht im Next-Quelltext, nicht in einer Messung. Ein Durchgang im Browser (Auth-Server liefert beim Erneuern 500 oder 429, dann „Abmelden“) wäre der Beleg am laufenden System. Er gehört zum Device-Check.
- `ARCHITEKTUR.md`: kein neues `lib/`-Modul, also keine Zeile. Ob das neue Testskript dort genannt werden soll, entscheidet der Docs-Durchgang.

Nennen, nicht bauen — das Formular ohne JavaScript bei Fehler von `signOut()`:
- `src/app/auth/signout/route.ts:24-27` ruft `await supabase.auth.signOut()`, übergeht das Ergebnis und leitet immer mit 303 auf /login.
- Fall „Auth-Server nicht erreichbar oder 502–504“:
  - Die Middleware lässt mit Cookie durch (Frist). In der Route versucht `signOut()` bis rund 25 s lang zu erneuern und bekommt dann `{ error }`, ohne dass etwas entfernt wurde (`GoTrueClient.js:3293-3294`).
  - Die Route leitet trotzdem auf /login. Dort läuft die Middleware wieder in die Frist und lässt mit Cookie durch, und die Anmeldeseite erscheint.
  - **Der Nutzer sieht das normale Anmeldeformular und hält sich für abgemeldet.** Das Refresh-Token liegt aber weiter im Cookie. Erholt sich der Auth-Server, erneuert der nächste Aufruf auf dem Gerät die Sitzung: Wer dann /login öffnet oder eine Seite der Leiste antippt, ist wieder angemeldet, auf einem gemeinsam genutzten Gerät auch der nächste Nutzer (Art. 9: Gesundheitsdaten der Mannschaft).
  - Ob Vercel die Route vorher abbricht und eine eigene Fehlerseite zeigt: Vermutung, nicht geprüft.
- Kleiner Fix, zwei Teile, beide in der Route:
  - (a) Meldet `signOut()` einen Fehler, löscht die Route die `sb-…-auth-token*`-Cookies trotzdem selbst. Das geht über `cookies()` aus `next/headers` mit Löschen je Name, die Namen aus `cookies().getAll()`. So verlässt das Refresh-Token das Gerät, auch wenn der Server nicht erreichbar ist. Auf dem Server bleibt die Sitzung bis zu ihrem Ablauf gültig, das gehört in den Satz.
  - (b) Statt stumm auf `/login` leiten: auf `/login?abmelden=fehler` mit einem Satz auf der Anmeldeseite („Abmelden auf dem Server ist nicht gelungen. Auf diesem Gerät bist du abgemeldet.“). Ohne (a) lautete der Satz „…du bist noch angemeldet, bitte erneut abmelden“, mit Knopf.
  - (a) hilft dem JSON-Weg genauso. Er meldet heute ehrlich 502, lässt das Token aber ebenfalls liegen.
  - Ob (a) gewollt ist, also lokal abmelden, ohne auf dem Server zu widerrufen, ist eine Entscheidung für HG. Owner: frontend (Route in `src/app/**`) und Anmeldeseite. Vorschlag Klasse a: heute erreichbar während einer Auth-Störung, auch nach dieser Änderung.

Questions raised:
- Datenschutz (Art. 9), damit es schriftlich steht: Das stehengebliebene Refresh-Token nach einem gescheiterten Abmelden (siehe oben) bleibt auch nach diesem Durchgang auf dem Weg „Server nicht erreichbar“ bestehen. Die Seite meldet es mit JavaScript inzwischen ehrlich (502), ohne JavaScript nicht. → an den Lead, Befund für frontend.
- Der Auslöser in Befund 2 und 3 („Netz oder 5xx“) stimmt für auth-js 2.108.1 nur für 500, nicht für 502/503/504 und nicht für Netzfehler. Die greifen über die Frist und gingen schon vorher durch. Erreichbar bleibt der Defekt über 500, 429 und Antworten ohne JSON. Bitte den Befundtext beim Eintragen anpassen. Die Klasse ändert sich nicht.

Blockers: none

Blocked tool calls: none

Hinterlassenes: Jeder Lauf des Testskripts legt, wie die anderen Testskripte (`test-akte-leer.mjs` u. a.), einen Ordner `middleware-abmelden-*` im Temp-Verzeichnis des Systems an (`os.tmpdir()`). Fünf Läufe ergaben fünf Ordner. Sie sind nicht entfernt, weil `rm` laut Auftrag nicht erlaubt ist. Im Worktree stehen nur die zwei Dateien des Diffs (`git status`: `M src/lib/supabase/middleware.ts`, `?? scripts/test-middleware-abmelden.mjs`).

### Review
Runde 1 (standard) an 59616e5: concerns, 3 Klasse a, 4 Klasse h. Voller Bericht: `evidence/ath-a13/critical-1.md`.
- Befund 1 (a, im Diff): nach einem Deployment laesst sich der nachgeladene Teil nicht holen, Abmelden geht nicht → frontend 2.
- Befund 2 (a, im Diff): eine Weiterleitung galt als gelungenes Abmelden → frontend 2.
- Befund 3 (a, ausserhalb des Diffs): die Middleware leitet das Abmelden um, wenn das Erneuern der Sitzung scheitert → storage 1. Aufgenommen, weil Befund 2 ohne ihn nicht zu beheben ist (Entscheidung des Leads).
- Befunde 4, 5, 6 (h) → frontend 2. Befund 7 (h, offene Tabs beim Ausrollen neu laden) → docs.
- Berichtigung zu Befund 2 und 3 (storage 1): Ausloeser sind 500, 429 oder eine Antwort ohne JSON beim Erneuern, nicht Netzfehler oder 502 bis 504; die Klasse bleibt.


## Frontend report — ath-a13 (Durchgang 2: Befunde 1, 2, 4, 5, 6 und Kommentar der Route)

Did:
- **Befund 1 (a), Chunk lässt sich nicht laden** — `src/components/SignOutForm.tsx`:
  - `beimAbsenden` hält das Formular **vor** dem ersten `await` fest (`const form = e.currentTarget`).
  - Schlägt `import("@/components/entwuerfe/ablauf")` fehl, entscheidet `liegenEntwuerfe()` aus `./speicher`:
    - **Kein Entwurfsschlüssel auf dem Gerät:** `form.submit()` (nativ, wie ohne JavaScript; löst kein `submit`-Ereignis aus, keine Schleife). Das ist die einzige Stelle mit `.submit(`.
    - **Entwürfe liegen da:** nicht abmelden, nichts löschen. Neuer Dialog im vorhandenen Dialog-Muster (Portal, `alertdialog`): Titel „Nicht abgemeldet“, ein Satz, Knopf `btn-primary` „Seite neu laden“ (`window.location.reload()`, rührt den Speicher nicht an, die Entwürfe bleiben) und `btn-secondary` „Schließen“. Escape und Hintergrund-Tipp schließen.
  - Zwei verschiedene Sätze (`texte.ts`): `FEHLER_ABMELDEN` („Abmelden fehlgeschlagen (Verbindungsproblem?), es wurde nichts gelöscht.“, unverändert) für ein gescheitertes Abmelden; neu `FEHLER_TEIL_LADEN` („Ein Teil der Seite ließ sich nicht laden: Bitte die Seite neu laden und noch einmal abmelden, es wurde nichts gelöscht.“) für den fehlenden Teil. Zustand `fehler: "abmelden" | "teil" | null`.
  - **Liegt die leichte Vorabfrage im schon geladenen Bundle? Ja, belegt am Importgraphen, nicht an einer Messung.** `SignOutForm` importiert `liegenEntwuerfe` **statisch** aus `@/components/entwuerfe/speicher`; `speicher.ts` hat selbst keine Importe. Was ein Client-Bauteil statisch importiert, gehört zu seiner Chunk-Gruppe und wird mit ihm geladen (so arbeitet webpack; hier nicht gebaut, also nicht an `.next` gesehen). R3 prüft drei Dinge, jedes mit Gegenprobe: statischer Import aus `./speicher` (Gegenprobe: Import auf `texte` umgebogen), `speicher.ts` im statischen Importgraphen des Bauteils (Gegenprobe: dynamisches `import()` statt Import), kein `import("…speicher")` im Bauteil. R9 hält zusätzlich, dass `speicher.ts` weder Regel noch `slotStand` zieht.
- **Befund 2 (a), `opaqueredirect`** — `ablauf.ts` `abmeldungGelungen`: `opaqueredirect` und `opaque` sind **kein Erfolg** mehr. Nur Status 2xx **und** `{ ok: true }` im Körper löscht. Test und Gegenprobe drehen sich um (siehe unten).
- **Frist (Storage 1: bis ~25 s bis zum 502)** — `abmeldenUndLoeschen`: `AbortController` plus `Promise.race` gegen einen Zeitgeber, `ABMELDEN_FRIST_MS = 30_000`. Aufgeben zählt als „fehler“: nichts löschen, „abgemeldet“ nicht setzen, Satz. Eine spätere Antwort ändert nichts mehr; der Zeitgeber wird nach dem Ende beendet.
  - Warum 30 s: Ich habe das Wiederholungsmodell von auth-js (Versuch 0, 200, 600, 1400, 3000, 6200, 12600, 25400 ms bei 0 ms je Anfrage) mit `node -e` nachgerechnet: letzter Versuch bei 25 400 ms, Ende 25 400 ms (0 ms je Anfrage), 25 800 ms (50 ms), 29 400 ms (500 ms). Das Modell ist Storage 1s Lesart des Quelltexts, nicht von mir am Quelltext oder im Betrieb gemessen. 30 s liegen darüber; erholt sich der Server unterwegs, gelingt das Abmelden beim ersten Tippen.
  - Was die Seite währenddessen zeigt: der Abmelden-Knopf ist **gesperrt und abgedunkelt** (`disabled`, `disabled:opacity-50`, `disabled:cursor-progress`, `aria-busy`). Ein zweites Tippen löst nichts aus (`disabled` und `belegt`). Sonst nichts, kein Text. Nach 30 s (oder früher bei 504 von Vercel) erscheint der Satz.
- **Befund 4 (h), Speicher voll** — `speicher.ts`: neuer Zustand `ungesichert` (Menge von Tag-Schlüsseln) mit `ungesichertMelden`/`ungesicherteSchluessel`; `schreiber.ts`: scheitert `schreiben` bei echter Eingabe, wird der Tag gemeldet; ein gelungenes Schreiben, `vergessen()` (Speichern/Verwerfen) und das Verlassen der Seite (Abmeldung von `offenAnmelden`) nehmen ihn heraus; nach dem Abmelden wird nichts mehr gemerkt. `ablauf.ts` `ungespeicherteAnzahl` zählt die Vereinigung beider Listen (ein Tag in beiden zählt einmal).
- **Befund 6 (h)** — `fremdAbgemeldet` steht jetzt in `speicher.ts` (Anfang `ENTWURF_VORABFRAGE`), `Waechter.reagieren()` ruft es **synchron** und lädt dann neu; kein `import("./ablauf")` mehr dort. In `ablauf.ts` ist die Funktion weg (R6 verbietet eine zweite).
- **Befund 5 (h)** — `scripts/test-entwurf-verdrahtung.mjs`: `code()` entfernt Kommentare mit dem TypeScript-Parser (Trivia zwischen Token, JSX-Text ausgenommen, Länge und Zeilen bleiben, je Text gemerkt). R1 ist auf `auth.signOut(` eingeengt (auch über mehrere Zeilen) plus die Herauslösung `const { signOut } = …auth`, damit das Einengen keine Lücke wird; `auth.admin.signOut(` bleibt grün.
- **Route-Kommentar** — `src/app/auth/signout/route.ts`: „ein Formular kann den Kopf nicht setzen“ gilt für Formulare, nicht für `fetch`; `Accept` unterscheidet die Wege, schützt nichts; warum ein fremder `fetch` nichts anrichtet (SameSite=Lax, undurchsichtige Antwort — so aus critical Runde 1 und Storage 1 übernommen, hier nicht erneut geprüft). Dazu der Satz zu ~25 s und der Frist. Kein Code geändert.

### Was kann jetzt eintreffen, und was tut die Seite

Nur `{ ok: true }` (Status 2xx) löscht und leitet nach `/login`. Alles andere: nichts gelöscht, „abgemeldet“ nicht gesetzt, Schreiber arbeitet weiter, Satz `FEHLER_ABMELDEN`, Knopf wieder frei.

| Antwort | Seite |
|---|---|
| 200 `{ ok: true }` | löschen, `/login` |
| 200 `{ ok: false }`, 200 `{}`, 200 `null` | Fehler |
| 502 `{ ok: false }` (Route: `signOut()` meldet Fehler oder wirft) | Fehler |
| 502/500/504 mit `{ ok: true }` im Körper (Zwischenstation) | Fehler (erst Status) |
| Weiterleitung (`opaqueredirect`, auch wenn `ok` gesetzt wäre) | **Fehler (vorher: Erfolg, löschte)** |
| undurchsichtig (`opaque`, auch wenn `ok` gesetzt wäre) | Fehler |
| 401, 404 | Fehler |
| 200 mit HTML statt JSON (`json()` wirft) | Fehler |
| Netzfehler (`fetch` wirft, auch `AbortError`) | Fehler |
| keine Antwort in 30 s | Abbruch, Fehler; spätere Antwort wirkungslos |

### Sichtbare Änderungen (vorher → nachher)

1. **Abmelden-Knopf, alle fünf Stellen, während des Abmeldens:** vorher bei Abmelden ohne Frage keine Rückmeldung (ein zweites Tippen wurde still verschluckt); nachher gesperrt und auf 50 % abgedunkelt, Zeigerform „Fortschritt“, bis zu 30 s. Gleiche Klassen sonst.
2. **Fehlender Teil der Seite, Entwürfe liegen da:** vorher „Abmelden fehlgeschlagen (Verbindungsproblem?) …“ ohne Ausweg, jedes weitere Tippen scheiterte gleich; nachher Dialog „Nicht abgemeldet“ mit dem Satz zum Neuladen und Knopf „Seite neu laden“ (+ „Schließen“). Neu geladen bleiben die Entwürfe.
3. **Fehlender Teil, kein Entwurf auf dem Gerät:** vorher derselbe Satz ohne Ausweg; nachher wird abgemeldet (nativ, Weiterleitung auf `/login`), kein Satz.
4. **Weiterleitung als Antwort:** vorher „abgemeldet“ und Entwürfe gelöscht; nachher Satz, nichts gelöscht.
5. **Keine Antwort:** vorher wartete die Seite ohne Ende; nachher nach 30 s Satz, nichts gelöscht.
6. **Frage beim Abmelden:** vorher bei vollem Speicher keine Frage (n = 0); nachher zählt n die Eingaben dieses Tabs mit, die nur im Zustand der Seite stehen („Auf diesem Gerät sind n Trainings nicht gespeichert …“).
7. Kein sichtbarer Unterschied: anderer Tab/Zurück-Cache löscht ohne den nachgeladenen Teil.
Keine neue `text-[…]`-Größe, Ratsche grün.

Why:
- Befund 1: Wer nichts zu löschen hat, braucht die Regel nicht; ihn mit einem Satz festzuhalten ist eine Sackgasse auf einem gemeinsamen Gerät. Wer Entwürfe hat, soll nie ohne die Frage abgemeldet werden, also Neuladen statt Abmelden.
- Befund 2: Storage 1 hat die Middleware-Umleitung von `/auth/signout` entfernt; eine Weiterleitung kann also nicht mehr von der Middleware kommen und bedeutet „irgendetwas Fremdes antwortet“.
- Frist: Ohne sie wartet die Seite beliebig lange auf eine Route, die bei Störung ~25 s braucht; mit ihr gilt aufgeben als fehlgeschlagen, wie angewiesen.
- Befund 4: Vor ath-a13 fragte der Browser bei `dirty`; ohne diese Zählung ginge die Eingabe bei vollem Speicher ohne Frage verloren.

Evidence:
- `node scripts/test-entwurf-ablauf.mjs` → `GRUEN test-entwurf-ablauf: 273/273` (vorher 179). Jede Gegenprobe „rot wie gewollt“ mit der gemeinten ersten Meldung gelesen; eine Gegenprobe (kein Abbruchzeichen) war zuerst nur mit „Ausnahme“ rot und wurde mit `?.` auf eine saubere Prüfung gestellt. Neue Gegenproben, je mit gemeinter Meldung:
  - Befund 2, **umgedreht**: „eine Weiterleitung gilt als abgemeldet“ → rot an „Weiterleitung (opaqueredirect, status 0): fehler“; je eine ohne `opaqueredirect`- und ohne `opaque`-Zweig (Fälle mit gesetztem `ok`, sonst fängt `!res.ok` sie schon).
  - Frist: keine Frist (die Wache der Prüfung wertet „hängt“ als rot), Frist als Erfolg, Abbruch nicht ausgelöst, kein Abbruchzeichen mitgegeben, Zeitgeber läuft weiter (spät ausgelöster Abbruch nach Erfolg).
  - Neue Fehlerfälle als Prüfungen: 401, 401 mit `ok:true`, 404 HTML, 504 HTML, `opaque`, keine Antwort, Antwort erst nach der Frist, `AbortError`; und rechtzeitige Antwort gilt.
  - Befund 4: Schreiber meldet nicht, meldet auch ohne echte Eingabe, nimmt bei Erfolg/`vergessen` nicht heraus, lässt alte Meldung stehen; Speicher: nicht gemerkt, nach Abmelden gemerkt, `false` nimmt nichts heraus, weggegangene Seite nimmt nicht mit; Ablauf: Frage zählt Ungesichertes nicht / doppelt.
  - Befund 6: `fremdAbgemeldet` löscht nichts / löscht auch Fremdes (jetzt in der Speicher-Prüfung).
- `node scripts/test-entwurf-verdrahtung.mjs` → `GRUEN test-entwurf-verdrahtung: 86/86` (vorher 57); alle Gegenproben rot wie gewollt, gemeinte Meldung gelesen. Neu:
  - Befund 5: Beleg, dass der alte reguläre Ausdruck die Umgehung hinter `accept="image/*"` verbarg (`codeAlt` → `/auth/signout` nicht mehr zu sehen) und der Parser sie zeigt; R1- und R5-Umgehung dahinter rot; `auth.admin.signOut(` (auch mehrzeilig, auch herausgelöst) bleibt grün; Eigenprüfung von `code` (Länge/Zeilen gleich, vier Kommentarformen weg, String, Vorlage, JSX-Text, Regex-Literal bleiben).
  - Befund 1: „submit trotz Entwurf“ (Bedingung umgedreht), submit ohne Bedingung, submit im Zweig mit Entwurf, kein Satz im Zweig mit Entwurf, `e.currentTarget.submit()`, zweites `submit`, Formular erst nach dem `await` festgehalten, kein Neuladen-Knopf, falscher Satz zum Abmelden, Knopf nicht gesperrt, Vorabfrage per dynamischem Import, ohne statischen Import.
  - Befund 6: Wächter löscht nicht / über den nachgeladenen Ablauf, zweites `fremdAbgemeldet` im Ablauf, fehlt im Speicher.
- `node scripts/test-entwuerfe.mjs` → `GRUEN test-entwuerfe: 117/117 (TZ=System)`; `node scripts/test-slot-stand.mjs` → `OK – 390 Pruefungen gruen`; `node scripts/test-design.mjs` → `ok – Design-Ratsche haelt` (491 / 19 Größen / 123 unter 11px, unverändert); `node scripts/test-ladezeit.mjs` → `ok – Ladezeit-Ratsche haelt (88 Seiten, 274 Runden, 741 Abfragen, 336 ohne Riegel …)`, unverändert; `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- Weitere Skripte, die eine geänderte Datei lesen oder `src` absuchen: `test-middleware-abmelden` (liest `route.ts`) 36 Prüfungen; `test-heute-berlin` 48; `test-sicherheit` 10; `test-actionguard` 99 — alle grün. Kein anderes Testskript in `scripts/` nennt die geänderten Dateien (`grep` auf SignOutForm, `components/entwuerfe`, `auth/signout`: nur die drei genannten).
- Nicht gelaufen (laut Auftrag): `check.mjs`, `next build`, Dev-Server, lokale Datenbank. **Das belegt Text und Logik, nicht das Verhalten im Browser.** Insbesondere nicht gesehen: der Dialog „Nicht abgemeldet“, die Abdunklung des Knopfes, `form.submit()` bei gesperrtem Chunk.
- Der Test fing zwei eigene Lücken, die ich behoben habe:
  1. Die neue Kommentar-Entfernung lässt R1 in `src/lib/supabase/middleware.ts` (Storage 1: `path === "/auth/signout"`) anschlagen: Vergleich, kein Senden. R1 nimmt dort nur `=== "/auth/signout"` aus, mit zwei Gegenproben (Middleware sendet selbst / ruft `auth.signOut(`).
  2. Die R5-Prüfung „der Schreiber kennt ‚abgemeldet‘“ suchte im Fenster bis zur **nächsten** Funktion; meine neuen Funktionen in `speicher.ts` nannten „abgemeldet“ und hielten sie fälschlich grün. Die vorhandene Gegenprobe wurde dadurch grün (rot gewollt) und hat es gezeigt. Das Fenster endet jetzt an der schließenden Klammer des Schreibers.

Questions raised:
- Befund 5/Zahl: Die 56 unsichtbaren Zeilen in `TeamsManager.tsx` nach der Rechnung des Reviews habe ich nicht neu gezählt; der Beleg ist die Gegenprobe hinter `accept="image/*"`, rot beim neuen Weg und unsichtbar beim alten.
- Bitte für den Device-Durchgang (nichts davon im Browser gesehen):
  1. Chunk-URL von `ablauf` sperren: einmal **mit** Entwurf (Dialog, „Seite neu laden“, Entwurf danach noch da), einmal **ohne** (landet auf `/login`, abgemeldet).
  2. Auth-Störung (500/429 beim Erneuern): Knopf abgedunkelt, nach Antwort oder 30 s der Satz, nichts gelöscht, Sitzung noch da.
  3. Speicher voll (z. B. localStorage-Kontingent füllen), echte Eingabe, Abmelden: Frage mit n ≥ 1.
- Vermutung, ich kann sie nicht prüfen: Ob Vercel die Route vor 30 s abbricht (`maxDuration`), hängt an der Projekteinstellung; kommt vorher ein 504, endet es ebenfalls mit dem Satz, nichts gelöscht. Prüfen: Vercel-Projekteinstellung „Function Max Duration“.
- Grenzen (benannt, nicht gebaut):
  - Der native Weg (kein Entwurf, Chunk fehlt) benachrichtigt andere Tabs nicht über den Merker (wie ohne JavaScript); ein anderer offener Tab könnte danach einen Entwurf schreiben, der bis zum Aufräumen (7 Tage) liegt.
  - Nach dem nativen Abschicken bleibt der Knopf `disabled`, falls die Seite aus dem Zurück-Cache zurückkommt. Das Abmelden-Bauteil setzt den Zustand dort nicht zurück.
  - `ungesichert` kennt nur die offenen Tage **dieses** Tabs. Eingaben eines anderen Tabs, die nicht geschrieben werden konnten, kennt die Frage nicht.
  - Die Frage nennt n auch dann, wenn ein Tag nur ungesichert und nicht im Speicher steht; das Löschen betrifft nur den Speicher (die Eingabe geht beim Verlassen der Seite verloren). Das steht so im Satz „… werden sie gelöscht“ und ist gewollt.
- Für docs (Befund 7 ist dort, nicht bei mir): `ARCHITEKTUR.md`/`docs` könnten `ABMELDEN_FRIST_MS` (30 s, Herleitung im Kopf von `ablauf.ts`), „`fremdAbgemeldet` im leichten Speicher“ und das Verhalten „fehlender Teil: ohne Entwurf nativ, mit Entwurf Neuladen“ aufnehmen. Die Datenschutz-Seite ändert sich nicht: kein neuer Datenweg, `ungesichert` hält nur Schlüssel im Arbeitsspeicher.
- Sensible Daten: keine Gesundheitswerte gelesen, geloggt oder gesendet; die Tests benutzen synthetische Entwürfe.

Blockers: none

Blocked tool calls: none (keiner meiner Aufrufe wurde abgelehnt). Ein Hinweis zur Genauigkeit: Den Kopfteil von `SignOutForm.tsx` habe ich einmal per `python3`-Heredoc in einem Bash-Aufruf geschrieben statt mit Edit/Write; er lief ohne Beanstandung, steht hier der Vollständigkeit halber.

Hinterlassenes: `test-middleware-abmelden.mjs` legt bei jedem Lauf einen Ordner `middleware-abmelden-*` im Temp-Verzeichnis des Systems an (Storage 1 hat es genannt); mein Lauf hat einen weiteren hinterlassen, nicht entfernt (`rm` nicht erlaubt). Im Worktree liegen nur die neun geänderten Dateien (`git status`: `scripts/test-entwurf-ablauf.mjs`, `scripts/test-entwurf-verdrahtung.mjs`, `src/app/auth/signout/route.ts`, `src/components/SignOutForm.tsx`, `src/components/entwuerfe/{Waechter.tsx,ablauf.ts,schreiber.ts,speicher.ts,texte.ts}`), keine neuen Dateien.


### Review Runde 2
An 5504613: concerns, 0 a, 4 h, alle im Diff. Voller Bericht: `evidence/ath-a13/critical-2.md`. Ein kleiner Durchgang (Frontend 3), vom Lead am Diff geprueft, keine Runde 3.


## Frontend report — ath-a13 (Runde 2, vier Befunde der Klasse h)

Did:
1. **Knopf wieder frei** (Befund 1). Der Code war richtig, die Kontrolle fehlte. `scripts/test-entwurf-verdrahtung.mjs` (R3) prüft jetzt je Zweig, dass nach dem Setzen der Meldung `setLaeuft(false);` und `belegt.current = false;` stehen: „Teil fehlt“ (`setFehler("teil")`, danach `return`), „Frage“ (`setFrage(n)`, danach `return`), „Abmelden gescheitert“ (`setFehler("abmelden")`). Tabelle `FREIGABE_ZWEIGE`, Meldung je Zweig `Der Zweig „…“ gibt den Knopf nicht wieder frei`. Je Zweig drei Gegenproben: beide Zeilen weg, nur `setLaeuft(false)` weg, nur `belegt.current = false` weg (9 Stück). Review-Mutation M1 (beide Zeilen in „Teil fehlt“ und „Abmelden gescheitert“ gestrichen) ist damit zwei der neun Gegenproben-Formen und läuft rot. `SignOutForm.tsx` selbst ist für diesen Punkt unverändert.
2. **Nativer Weg** (Befund 2). `SignOutForm.tsx`: vor `form.submit()` steht `nativAbmeldenVorbereiten();`. Die Funktion steht neu in `src/components/entwuerfe/speicher.ts` (leicht, schon statisch im Bundle des Bauteils) und ruft `abgemeldetMarkieren()`, **außer** es gibt ungesicherte Tage dieses Tabs (`zustand.ungesichert.size > 0`). Sie gibt zurück, ob markiert wurde. Ich habe sie in den Speicher gelegt statt die Bedingung ins Bauteil zu schreiben, weil die Testskripte kein JSX kompilieren: So lässt sich das Verhalten ausführen, nicht nur am Text ablesen.
3. **`FEHLER_ABMELDEN`** (Befund 3). Neuer Wortlaut wie vorgeschlagen: „Abmelden ließ sich nicht bestätigen (Verbindungsproblem?). Bitte noch einmal abmelden; es wurde nichts gelöscht.“ Kommentare berichtigt: `texte.ts` (Satz gilt in jedem Zustand, auch abgemeldet; kein „Sitzung nicht beendet“ mehr), Herleitung von `ABMELDEN_FRIST_MS` in `ablauf.ts` (3 s Middleware + Versuche der Route + keine obere Grenze für eine hängende Anfrage; 30 s bleiben als Abwägung), `src/app/auth/signout/route.ts` (statt „bis rund 25 s“). Der alte Satz stand an genau einer Stelle (`texte.ts`); `grep -rn "Abmelden fehlgeschlagen"` über das Repo ohne `node_modules`, `.git`, `.next`: nur dort. Zitiert wurde er sonst nicht wörtlich, aber `test-entwurf-ablauf.mjs` prüfte „ein Satz“ (`split(/[.!?]\s/).length === 1`): der neue Satz hat zwei; diese Prüfung ist ersetzt (unten).
4. **Kopfkommentar `texte.ts`** (Befund 4): `n` zählt auch die ungesicherten Tage dieses Tabs (`ungespeicherteAnzahl`).

Why:
- **Befund 2, was passiert, wenn der Server das Abmelden nicht schafft.** Im nativen Zweig gibt es keine Antwort, die man lesen könnte: Der Browser folgt dem 303 auf /login, und bei bestehender Sitzung leitet die Middleware auf `/`. Wird der Merker `atapp:abgemeldet` gesetzt und die Sitzung besteht weiter: (a) auf dem Gerät liegt in diesem Zweig kein Entwurfsschlüssel (Bedingung `!liegenEntwuerfe()`), es geht also kein Entwurf verloren; (b) die neue Seite liest den Merker beim Laden als „bekannt“ (`beimLaden`, `gesehen`), `zustand.abgemeldet` bleibt dort false, es sperrt sich nichts; (c) andere Tabs reagieren auf das `storage`-Ereignis wie auf ein erfolgreiches Abmelden: Sie laden neu und werden nicht mehr beschrieben. Das ist dasselbe Verhalten wie bei einem gelungenen Abmelden im Bauteil-Weg, nur dass der Server hier nicht bestätigt hat. Ungesicherte Tage **anderer** Tabs (Speicher voll) sieht dieser Tab nicht und kann sie nicht schützen; sie gingen beim Neuladen ohne Frage verloren. Das ist selten (Speicher voll **und** kein Entwurfsschlüssel auf dem Gerät **und** fehlender Chunk **und** zweiter Tab **und** Serverfehler) und benannt, nicht gebaut.
- **Ungesicherte Tage dieses Tabs** (Speicher voll): Dort markiert `nativAbmeldenVorbereiten` **nicht**. Das `beforeunload` der Trainingsseite (`TrainingDayView`, R6 prüft, dass es `istAbgemeldet()` liest) schweigt nur bei „abgemeldet“; ohne Merker fragt es beim Verlassen der Seite selbst, auch beim nativen `submit()`. Die Seite geht also nicht still weg. Der Preis: Kommt diese Seite aus dem Zurück-Cache, bleibt der Knopf gesperrt, bis man neu lädt (der Befund 2 bleibt in diesem engen Fall offen, jeder Link führt heraus). Das habe ich der Frage „Wert verlieren“ nachgeordnet. Statt abzubrechen, wird also abgeschickt und die Seite fragt selbst; ein Abbruch mit Dialog wäre die Alternative, falls das Wort „nicht still“ strenger gemeint war (Frage an die Leitung unten).
- **Befund 3.** Der neue Satz sagt nur, was in jedem Zustand gilt (nicht bestätigt, nichts gelöscht) und empfiehlt das, was in jedem Zustand richtig ist (noch einmal abmelden: Ohne Sitzung antwortet die Route `{ ok: true }`, die Seite löscht und geht zu /login). Das Wort „fehlgeschlagen“ und jede Aussage über die Sitzung sind weg.

Evidence:
- `node scripts/test-entwurf-verdrahtung.mjs` → `GRUEN test-entwurf-verdrahtung: 98/98` (vorher 86/86). Zwei bestehende Gegenproben („Vorabfrage per dynamischem Import“, „Vorabfrage ohne statischen Import“) nannten die alte Importzeile und sind auf die neue Zeile umgestellt; beide laufen mit der gemeinten Meldung rot. Neue Gegenproben, alle „rot wie gewollt“ mit der gemeinten Meldung: 9 Freigabe-Gegenproben (3 Zweige × 3 Formen) und 3 zum nativen Weg („ohne Merker“, „Merker erst nach dem Abschicken“, „nicht aus ./speicher importiert“).
- `node scripts/test-entwurf-ablauf.mjs` → `GRUEN test-entwurf-ablauf: 291/291` (vorher 273/273). Neu, ausgeführtes Verhalten in `pruefeSpeicher`: ohne ungesicherte Tage → markiert, `istAbgemeldet()` true, Merker im Speicher, `beiPageshow({ persisted: true })` true; mit einem ungesicherten Tag → Rückgabe false, `istAbgemeldet()` false (also fragt `beforeunload` weiter), kein Merker, Tag steht weiter da, `beiPageshow` false; danach gesichert → markiert wieder. Mutationen am echten `speicher.ts`, alle rot: „markiert nicht“, „markiert auch mit ungesichertem Tag“, „Rückgabe sagt nicht, ob markiert wurde“. Satz: Prüfung `pruefeAbmeldenSatz` mit drei Gegenproben (alter Satz, ohne den Rat, behauptet den Zustand der Sitzung), alle rot. Die alte „ein Satz“-Prüfung ist ersetzt.
- `node scripts/test-entwuerfe.mjs` → `GRUEN test-entwuerfe: 117/117 (TZ=System)`.
- `node scripts/test-middleware-abmelden.mjs` → `middleware-abmelden: 36 Prüfungen bestanden (davon 7 Gegenproben).`
- `node scripts/test-design.mjs` → `ok – Design-Ratsche haelt` (text-[…] 491 Vorkommen, 19 Größen, 123 unter 11 px).
- `npx tsc --noEmit` → keine Ausgabe, Exit 0.
- Zahlen in den Kommentaren gerechnet (`node -e`): Route 25 400 + 8 × Dauer je Anfrage, zusammen mit 3 000 ms Middleware: 28 400 (0 ms), 28 800 (50), 30 000 (200), 30 800 (300), 32 400 (500). Das bestätigt die Rechnung von critical; die 29,4 s im alten Kommentar waren die Route allein bei 500 ms (25 400 + 8 × 500).
- Nicht gelaufen (laut Auftrag): `check.mjs`, `next build`, die App, der Browser. Der Zurück-Cache in iOS-Safari und die Reihenfolge `beforeunload` bei `form.submit()` sind nur am Text und am Speicher ausgeführt, nicht am Gerät: Sache des Device-Checks.

Questions raised:
- Nativer Weg mit ungesicherten Tagen dieses Tabs: abschicken und `beforeunload` fragen lassen (so gebaut) oder gar nicht abschicken und den Dialog „Nicht abgemeldet“ zeigen? → Ich habe nach dem Wortlaut des Auftrags („die eigene `beforeunload`-Frage muss weiter wirken“) das Erste gewählt; nicht an die Leitung gefragt. Wenn das Zweite gewünscht ist, ist es ein Zweig im Bauteil und eine Prüfung mehr.

Beobachtungen (nicht angefasst):
- `scripts/test-middleware-abmelden.mjs:9` sagt noch „bis rund 25 s“ für die Wiederholungen von auth-js (das ist die Route-Zeit ohne die 3 s Middleware). Das ist ein Kommentar in einer Datei von storage, außerhalb dieses Auftrags. Bead-Vorschlag: Kommentar angleichen.
- `ARCHITEKTUR.md`: Wenn dort eine Zeile für `entwuerfe/speicher` mit den Funktionen steht, kommt `nativAbmeldenVorbereiten` dazu (docs-Durchgang). Nicht geprüft.
- Das Verhalten „Merker gesetzt, Server hat nicht abgemeldet“ im nativen Zweig (siehe Why) ist neu in der Ränderliste des Plans: Andere Tabs laden neu, ohne dass abgemeldet ist.

Blockers: none

Blocked tool calls: none (ein Lesezugriff scheiterte: Der im Auftrag genannte Pfad `…/ath-a13-crit2/critical/critical-2.md` existiert nicht; ich habe denselben Bericht unter `/Users/lukaslue/.localgit/athlenergy-records/hg/reporting/evidence/ath-a13/critical-2.md` gefunden und gelesen — kein Wächter, nur ein falscher Pfad.)

Hinterlassenes: `test-middleware-abmelden.mjs` legt bei jedem Lauf einen Ordner `middleware-abmelden-*` im Temp-Verzeichnis des Systems an; mein Lauf hat einen weiteren hinterlassen (`rm` ist verboten). Geänderte Dateien: `scripts/test-entwurf-ablauf.mjs`, `scripts/test-entwurf-verdrahtung.mjs`, `src/app/auth/signout/route.ts`, `src/components/SignOutForm.tsx`, `src/components/entwuerfe/ablauf.ts`, `src/components/entwuerfe/speicher.ts`, `src/components/entwuerfe/texte.ts`. Nichts committet.


Lead: Diff geprueft, uebernommen. Nativer Weg mit ungesicherten Tagen: abschicken und die Seite fragen lassen, bleibt so.


### Device check (vom Lead, Chromium, `next build` an b3a44b9)
Skript und Ausgabe: `evidence/ath-a13/browser-abmelden.mjs` / `.txt`, letzter Lauf Exit 0. Athlet am Handy (393x852), Betreuer am Desktop (1440x900).
- Gespeichert: keine Frage, danach /login, Zurueck-Taste zeigt /login.
- Nur Dauer eingetragen: Frage; Abbrechen haelt; 502, fremdes 200, Weiterleitung und kein Netz loeschen nichts und zeigen den Satz; Bestaetigen loescht.
- Zwei Tabs: der andere geht mit. Fehlender Seitenteil: mit Entwurf Hinweis und Neuladen, ohne Entwurf abgemeldet. Entwurf von vor 8 Tagen weg, von vor 6 Tagen da. Live-Erfassung: genau eine Frage. Seite ohne geladene Skriptdateien: Abmelden geht.
- Drei Laeufe davor rot wegen des Skripts (Warm-up nicht abgeschlossen; Browserfrage beim Verlassen der Trainingsseite mitgezaehlt), nicht wegen der App.
- Nicht gemessen: Safari am iPhone (Zurueck-Cache), voller Speicher, die Abmelde-Knoepfe in Physio-Ansicht, auf den Einwilligungsseiten und auf /expired.
- Beobachtet, nicht aus dieser Aufgabe: Bei ganz ausgeschaltetem JavaScript bleibt die Profilseite beim Ladeplatzhalter, Abmelden ist dort nicht erreichbar.


### Documentation
## Documentation report — ath-a13

Did:
- `ARCHITEKTUR.md`: eine neue Zeile direkt unter der Zeile zu `lib/training/entwuerfe` (Abschnitt der slotStand-Fragen). Frage: Was passiert mit nicht gespeicherten Eingaben auf dem Gerät beim Abmelden, wann räumt die App alte Entwürfe weg? Antwort: `components/SignOutForm`, `components/entwuerfe/` (`speicher`, `schreiber`, `ablauf`, `texte`, `Waechter`), Route `POST /auth/signout`. Die Zeile nennt: nur 2xx mit `{ ok: true }` löscht; alles andere (Weiterleitung, undurchsichtig, HTML, kein Netz) löscht nichts; `ABMELDEN_FRIST_MS` = 30 s; fehlender Seitenteil (ohne Entwurf nativ, mit Entwurf „Nicht abgemeldet“ und Neuladen); ohne JavaScript; andere Tabs und Zurück-Taste; die vier Testskripte; die benannten Grenzen.
- `docs/aenderungen.md`: eine Zeile, 28.12., sichtbar **ja**, Migration nein (mit Beleg). Enthält Frage beim Abmelden, Löschen erst nach Bestätigung des Servers, keine Frage ohne ungespeicherte Eingaben, Aufräumen nach 7 Tagen, andere Tabs, neuer Satz bei nicht bestätigtem Abmelden, gesperrter Knopf, ath-ry8 (kurz), Middleware-Ausnahme, Grenzen.
- `docs/datenschutz/gesundheitsdaten.md`: neuer Abschnitt „Auf dem Gerät (localStorage des Browsers)“ am Ende, bewusst **ohne Tabelle** (`pruefe.mjs` liest nur die Abschnitte „Art. 9“, „Gesundheitsspalten“, „Personenbezogen“ und ist von dem neuen nicht berührt): was dort liegt, wie lange, was es entfernt, die benannten Grenzen (Abmelden ohne Skript der Seite, abgelaufene Sitzung, gelöschtes Konto, App nie wieder geöffnet, stellvertretender Entwurf, Downloads, Tab-B-Aufräumen, Gerätezeit).
- `docs/grosses-update.md`: in 2.4 („Code live“) ein Haken: offene Tabs nach dem Ausrollen neu laden (Review-Befund 7), mit dem Beleg, dass kein SQL-Block sich ändert.
- `docs/fehlerarchiv.md`: eine Zeile, Muster „Leerwert als Messwert“ (Weiterleitung auf /login als gelungenes Abmelden gelesen; die Middleware erzeugte sie selbst).

Why:
- Funktionen, Konstanten und Zeiten stehen im Diff `5250ded...HEAD` und in den Berichten; ich habe sie nicht anhand der Pläne übernommen. `git grep` findet jeden in `ARCHITEKTUR.md` genannten Namen in `src` (`entwurfEntfernen`, `entwurfSchreiben`, `nativAbmeldenVorbereiten`, `ungesichertMelden`, `abmeldenUndLoeschen`, `aufraeumenLaufen`, `restauriertIstEcht`, `ABMELDEN_FRIST_MS`, `ENTWURF_VORABFRAGE`, `liegenEntwuerfe`, `fremdAbgemeldet`, …).
- Keine SQL-Änderung, gezeigt: `git diff 5250ded...HEAD --stat -- supabase package.json` gibt nichts aus; die 21 geänderten Dateien des Diffs liegen unter `ARCHITEKTUR.md`, `scripts/`, `src/`. Die Migrationsprobe unten bestätigt es nicht (sie liest den Fahrplan), der Diff-Beleg trägt es.
- Zahlen: 7 Tage = 168 h = 604 800 000 ms (Bericht Backend, `FRIST_MS`); 30 s = `ABMELDEN_FRIST_MS` 30 000; „5 s“ Aufräumverzögerung und „25,4 s“ aus dem Frontend-/Storage-Bericht (storage hat 25 400 ms mit Node gerechnet, frontend nachgerechnet); „3 von 7 Befunden Klasse a, 4 Klasse h“ und „Runde 2: 0 a, 4 h“ aus dem Berichtsabschnitt Review. Keine Zahl neu geschätzt.
- Das Fehlerarchiv trägt nur den Vorfall aus dem Auftrag; die Fassung des Fehlersatzes („fehlgeschlagen“ in jedem Zustand) steht als Teil derselben Zeile. Ich habe kein zweites Muster erfunden.

Prüfläufe (nach den Änderungen):
- `node scripts/test-migrations.mjs` → `OK – 483 Pruefungen gruen (159 Migrationen)`.
- `node scripts/test-belege.mjs` → `ok – Belege-Ratsche haelt (unbelegt 0 von 61 Quellenangaben, 46 gelesene Quellen)`.
- Nicht gelaufen (laut Auftrag): `check.mjs`, `tsc`, `next build`, `pruefe.mjs` (braucht die lokale Datenbank). `test-datenschutz-zitate` und `pruefe.mjs` lesen `gesundheitsdaten.md`; ich habe sie nicht laufen lassen. Der Abschnitt hat keine Tabellenzeile, die das Parsen von `pruefe.mjs` (`## `-Abschnitte, Zeilen mit `| `) treffen könnte, aber das ist an der Datei gelesen, nicht ausgeführt.

Left for the lead:
- Das Wort „sichtbar: ja“ in `docs/aenderungen.md` und der Satz „gemessen im Browser (Chromium, Handy und Desktop), nicht gemessen: Safari am iPhone, voller Speicher, Abmelde-Knöpfe in Physio, Consent, /expired“ folgen dem Stand des Device-Checks im Bericht (b3a44b9). Ändert sich die Messung, bitte die Zeile anpassen. Der Branchname in der Zeile ist `task/ath-a13-entwuerfe-loeschen`, ohne Stand-SHA: Der Lead kann ihn wie bei ath-pz7.19 ergänzen.
- Keine Status-Wörter (CI, Freigabe, Merge) geschrieben.

Task summary (draft for the user):
- Abmelden fragt jetzt, wenn auf dem Gerät ein Training nicht gespeichert ist („Auf diesem Gerät ist 1 Training nicht gespeichert …“, „Abmelden und löschen“ / „Abbrechen“); ohne ungespeicherte Eingaben meldet es sofort ab, ohne Frage.
- Gelöscht wird erst, wenn der Server das Abmelden bestätigt hat; bei Fehler, ohne Netz oder nach 30 s ohne Antwort bleibt alles stehen, und ein neuer Satz erscheint („Abmelden ließ sich nicht bestätigen … es wurde nichts gelöscht“).
- Entwürfe, die 7 Tage nicht geändert wurden, räumt die App beim nächsten Öffnen weg; andere offene Tabs gehen beim Abmelden mit.
- Zum Anklicken: Athlet am Handy und Betreuer am Desktop, Trainingsseite mit nur einer eingetragenen Dauer, dann Abmelden (Frage), nach dem Update offene Tabs einmal neu laden. Grenzen: ohne JavaScript oder bei nur abgelaufener Sitzung bleiben Entwürfe bis zum nächsten Abmelden oder 7 Tage; Safari am iPhone ist nicht gemessen.
- Keine Migration, nichts an der echten Datenbank.

Questions raised:
- `docs/befunde.md` enthält laut Plan keine Zeile, die diese Aufgabe schließt; ich habe dort nichts geändert.
- Offene Befund-Vorschläge aus den Berichten, die der Lead als Beads anlegen kann (ich schreibe keine): (1) `slotStand` unter `lib/training/` (Richtung des Imports), (2) Liste offener Tage je Tab, (3) doppelte Konstante `atapp:draft:`, (4) Einheiten-Entwurf von gestern unerreichbar, aber als ungespeichert gezählt, (5) Kommentar „bis rund 25 s“ in `scripts/test-middleware-abmelden.mjs:9`, (6) das Refresh-Token bleibt nach einem gescheiterten Abmelden ohne JavaScript im Cookie (storage, Art. 9, Klasse a laut Storage-Bericht; Entscheidung für HG, ob lokal abgemeldet werden soll).
- Alte Hinweise des Skills `datenschutz`: Der neue Abschnitt in `gesundheitsdaten.md` ist eine Deklaration ohne Tabelle; ob die Beratung (Frage 02) Geräte-Speicher überhaupt als Teil der Deklaration will, ist offen.
- `test-middleware-abmelden.mjs` hinterlässt je Lauf einen Ordner `middleware-abmelden-*` im System-Temp (aus den Berichten von storage und frontend übernommen; ich habe den Test nicht ausgeführt).

Blocked tool calls: none


Lead: Diff geprueft; im Fahrplan ein Halbsatz gestrichen (die alte Version hat keinen nachgeladenen Teil `ablauf`). Offene Vorschlaege: ath-4mw, ath-9bs, ath-6h2.


### CI (lokaler Ersatz, GitHub startet keine Laeufe)
An 2003f45, 28.12.2026: `tsc` Exit 0; alle Testskripte in drei Teilen, 0 rot; `next build` Exit 0. Keine Migration, darum kein Datenbanklauf. Der Zweig steht auf ath-laz.1 (5250ded), ohne dessen docs-Commit.
Bereit fuer Gate B, nach ath-laz.1.
