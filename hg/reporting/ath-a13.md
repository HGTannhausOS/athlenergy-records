# Report — ath-a13

## Protocol
### Dispatched
- 28.12.2026: critical Planpruefung (standard), concerns, eingearbeitet
- 28.12.2026: backend 1
- 28.12.2026: frontend 1 (nimmt ath-ry8 mit: Klasse h, Groesse S, dieselbe Datei und Regel)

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
