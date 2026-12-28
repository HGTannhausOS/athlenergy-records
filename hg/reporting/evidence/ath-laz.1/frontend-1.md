## Frontend report — ath-laz.1
Did:
- `src/components/training/slotStand.ts`: neuer Abschnitt „DAUER UND ANSTRENGUNG DER EINHEIT (ath-laz.1)“ mit Kopf (Anlass, Regel, Grenzen). Alle Regeln als reine Funktionen, ohne Import aus `@/`:
  - `dauerLesen`, `anstrengungLesen`: leer oder unlesbar ist `null`, nicht 0 (parseInt/parseFloat, Komma wie Punkt). `sitzungText`: Feldtext aus dem Stand.
  - `sitzungVonGespeichertem`: Feld, Ausgangswert und kein Vorschlag aus dem gespeicherten Stand (Start, Verwerfen, Nachziehen).
  - `sitzungAnfrage`: Wert und Ausgangswert je Feld (immer beide Schlüssel in `basis`), `vorschlag: true` nur, wenn der Ausgangswert der Dauer leer ist und das Feld noch genau dem gemerkten Vorschlag gleicht (F9). `sitzungIstVorschlag` ist dieselbe eine Antwort.
  - `sitzungAusEntwurf`: Entwurf MIT `sitzungBasis`: ein Feld gilt nur, wenn es von der Entwurfs-Basis abweicht, sonst der frische Stand; ein abweichendes bleibt mit der Entwurfs-Basis als Ausgangswert (so kann der Server „auch eingetragen“ sagen, F8). Ein Vorschlag im Entwurf fällt weg, wenn inzwischen eine Dauer gespeichert ist (F9-1). Entwurf OHNE (alle, die heute auf Geräten liegen): Dauer und Anstrengung nur, wenn beides nicht gespeichert ist, sonst der gespeicherte Stand (F1).
  - `sitzungNachNeuladen`: unberührte Felder ziehen nach, angefasste bleiben samt altem Ausgangswert, ein Vorschlag weicht einer inzwischen gespeicherten Dauer (F10, F9).
  - `sitzungNachSpeichern`: Feld und Ausgangswert aus dem Endstand `r.sitzung` des Servers, `null` ohne `sitzung` (dann nichts anfassen), nie der geschickte Wert (F3).
- `src/components/training/TrainingDayView.tsx` ruft sie:
  - Zwei Refs `sitzungBasis` und `vorschlagWert` (wie `basis`), Hilfen `sitzungFelder()` und `setzeSitzung()` (setzt Felder, Refs und `dauerAusUhr`).
  - `handleSave`: `const session = sitzungAnfrage(sitzungFelder())` statt `parseInt`/`num`; nach `ok`: `sitzungNachSpeichern(r.sitzung)` und `setzeSitzung`.
  - Entwurf: wiederherstellen mit `setzeSitzung(sitzungAusEntwurf(d, initialSession))` (ersetzt die zwei ungeprüften `typeof … === "string"`-Zeilen); schreiben mit `sitzungBasis` und `vorschlag` zusätzlich (`DRAFT_VERSION` bleibt 2: die Felder sind additiv, ein alter Entwurf geht den Weg ohne Ausgangswerte).
  - Neuer Effekt an `[initialSession.duration_min, initialSession.session_rpe]` (Werte, nicht Objekt), läuft nicht beim ersten Zeichnen (`vorigeSitzung`-Ref), sonst überschriebe er den Entwurf.
  - `discardDraft`: `setzeSitzung(sitzungVonGespeichertem(initialSession))`, Feld und Ausgangswert.
  - Uhr-Effekt merkt den Wert (`vorschlagWert.current = m`); `onDauer` im Abschluss und das Betreuerfeld vergessen ihn, sobald die Dauer angefasst wird (F9-3).
- `scripts/test-slot-stand.mjs`: neuer Abschnitt `regelnAthLaz1` mit 56 Prüfungen und 31 Gegenproben (`gegenproben1`), im selben Muster wie ath-laz (Kopie des Quelltextes mit genau einer Ersetzung, die genannte Prüfung MUSS rot werden). Die Seitenregel läuft zusammen mit der echten Serverregel `planeSitzung` (`laden(offeneSeite.ts)`), nicht gegen einen Nachbau.

Why:
- Der Plan verlangt alle Regeln als reine Funktionen in `slotStand.ts` und eine Textprüfung, dass die Ansicht sie ruft (F11). Der Vertrag im Bericht (Backend) gibt Form und Antwort vor; er hat gepasst, ich habe nichts am Server verlangt.
- Entwurf in der heutigen Form (F1): `entwurfSaetzeGelten(d.basis, …)` bejaht jeden Entwurf, darum eine eigene Regel für Dauer und Anstrengung. Der Test baut den Entwurf in genau der Form `{v:2, form, notes, duration, sessionRpe, curIdx, startzeit, basis}`.
- Beide Wege (Athlet, Betreuer `saveDayLogsForPlayer`) gehen durch dasselbe `handleSave`, beide schicken `basis`.

Evidence:
- `node scripts/test-slot-stand.mjs`: „OK – 285 Pruefungen gruen“, mit `TZ=UTC` und mit `TZ=Europe/Berlin`. Vorher 198 (Bericht Backend), die bestehenden Prüfungen und Gegenproben laufen unverändert grün.
- Gegenproben: Mit `SLOT_STAND_VERBOSE=1` die Liste der roten Prüfungen je Ersetzung gelesen, nicht nur den Exitcode. Jede der 31 neuen trifft die genannte Prüfung (198 + 56 + 31 = 285). Beispiele:
  - „Entwurf ohne Ausgangswerte: immer übernehmen“ (Zeile `return stand` gestrichen) → rot: „Entwurf heute, Dauer gespeichert …“, „Entwurf heute (leere Felder), 60 gespeichert, Athletin speichert: die 60 bleiben“, „… mit 45/7 …“, „… nur Anstrengung gespeichert …“, „Entwurf mit unlesbarer Basis …“.
  - „… nur an der Dauer geprüft“ → nur „Entwurf heute, nur Anstrengung gespeichert: Dauer aus dem Entwurf kommt nicht“.
  - „Vorschlag ohne Prüfung des Ausgangswerts“ → nur „Dauer vorher gespeichert, geleert, dann setzt die Uhr 47 …“ (F9-2).
  - „nach dem Speichern der geschickte Wert“ (gibt `null`) → „Kette: Vorschlag 47, inzwischen 60, Speichern, zweites Speichern …“ plus zwei weitere.
  - „Neuladen: Vorschlag weicht nicht“ → nur „Neuladen: Vorschlag neben inzwischen gespeicherter Dauer weicht ihr“.
  - „Anfrage ohne Ausgangswert“ (Schlüssel `basis` gestrichen) → zehn Prüfungen rot, u. a. „unberührt: der Server behält … (30 -> 60)“. Vier Prüfungen brachen an der kaputten Kopie zunächst ab (`undefined.duration_min`): Eine abgestürzte Prüfung zählt als nicht rot und meldet sich im Lauf („ABSTURZ in Gegenprobe“); ich habe die betroffenen Prüfungen nullsicher gemacht, bis alle Gegenproben ihre Prüfung rot sahen.
  - Ansicht: je eine Gegenprobe pro Textstelle (Speichern, Nachsetzen nach dem Speichern, Entwurf lesen, Entwurf schreiben, Nachziehen, Verwerfen, Vorschlag merken, Betreuerfeld vergisst ihn).
- Der Kettenfall aus F3 (Vorschlag 47, inzwischen 60, Speichern, zweites Speichern ohne Neuladen) läuft gegen `planeSitzung`: 60 bleibt, das zweite Speichern schreibt nichts (`schreiben: false`), keine zweite Meldung.
- `TZ=UTC node scripts/test-einheit-datum.mjs` → „342 Prüfungen bestanden (TZ=UTC)“; `TZ=Europe/Berlin …` → „342 Prüfungen bestanden (TZ=Europe/Berlin)“. Die Zeilen „Server-Action fehlgeschlagen: saveDayLogs lesen / ohne-code“ in der Ausgabe sind das Protokoll der Fehlerfälle des Tests, kein Fehler.
- `node scripts/test-actionguard.mjs` → „OK – 99 Pruefungen gruen“.
- `node scripts/test-design.mjs` → „ok – Design-Ratsche haelt … alle 277 Farbklassen haben eine CSS-Regel“ (keine neuen Klassen, keine neuen Styles).
- `npx tsc --noEmit` → ohne Ausgabe (grün).
- Nicht gelaufen (laut Auftrag): `check.mjs`, `next build`, Dev-Server, lokale Datenbank. Nur Textprüfungen zeigen, dass die Ansicht die Regeln ruft; ob Formular, Entwurf, Neuladen und Server in der Seite wirklich zusammenspielen, zeigt nur die Messung im Browser (Device-Check 1 bis 4). Bewusst nicht abgedeckt: ein Eintippen zwischen Absenden und Antwort (siehe unten).

Verhalten, das sich gegenüber heute unterscheidet (alles klein, bitte bei der Messung ansehen):
- Ein unlesbares Anstrengungsfeld („abc“) schickt jetzt `null` statt `0` (`num` gab 0). Das Feld ist ein Dezimal-Eingabefeld; die Folge ist kleiner als vorher, weil 0 nie ein Wert war (Satz 2).
- Nach dem Neuladen zeigt ein wiederhergestellter, nicht angefasster Vorschlag der Uhr wieder den Hinweis „aus der Zeit im Training“ (`dauerAusUhr` wird aus dem gemerkten Vorschlag gesetzt, nicht mehr nur im Abschluss). Das ist der bereits vorhandene Hinweis, kein neuer Text und kein neuer Stil; vorher sah der Vorschlag nach dem Neuladen wie eine Eingabe aus (Plan, Context). Sonst ändert sich nichts Sichtbares außer der Meldung des Servers.
- Der Endstand des Servers ersetzt nach dem Speichern Feld und Ausgangswert. Hat jemand zwischen Absenden und Antwort in Dauer oder Anstrengung getippt, wird das mit dem Endstand überschrieben (dirty ist danach ohnehin false, so war es schon für die Sätze). Benannt, nicht gebaut.
- Ein Feld mit unlesbarem Text neben einer gespeicherten Dauer (z. B. „abc“ statt 60) gilt als geleert und löscht sie, wie jedes angefasste Feld; im Eingabefeld (`inputMode="numeric"`) ist das schwer zu erreichen.

Questions raised:
- Keine an den Lead. Zu F5b (Betreuer leert die Dauer neben einer neuen Anstrengung: ablehnen oder mitlöschen) hat die Seite nichts zu entscheiden; der Server lehnt mit dem Satz aus F5a ab, die Seite zeigt ihn über das vorhandene `Feedback`.
- Datenschutz: Dauer und Anstrengung sind Belastungsdaten von Athleten. Der Entwurf im localStorage trägt jetzt zusätzlich deren Ausgangswerte (`sitzungBasis`), also dieselben Werte, die er als Feldtext schon trug, auf demselben Gerät. Kein Test, keine Meldung und kein Protokoll trägt reale Werte. Kein neues Bedenken.

Blockers: none

Blocked tool calls: none
