# Implementation Plan — ath-a13

## Task
Trainingsentwürfe (Sätze, Notiz, Dauer, Anstrengung) verschwinden beim Abmelden vom Gerät, nicht gespeicherte erst nach einer Warnung. Alte Entwürfe löscht die App nach 7 Tagen.

## Context
- **HG 27.12.2026:** „Ja, beim Abmelden löschen (Recommended)“, mit Warnung bei nicht gespeicherten Eingaben. **HG 28.12.2026:** „Nach 7 Tagen löschen (Recommended)“. **Nachtlauf:** „Ja, nach der Gegenprüfung (Recommended)“; Gate B bei HG.
- **Gelesen:** Entwürfe stehen in `localStorage` unter `atapp:draft:<Athlet oder self>:<Tag>:<Datum>` (`TrainingDayView.tsx`), ohne Zeitstempel. Sonst stehen dort nur Einstellungen, keine Gesundheitswerte.
- **Abmelden** ist ein Formular auf `/auth/signout` an fünf Stellen: `SignOutButton`, `SideRail`, `consent/page`, `consent/physio/page`, `expired/page`.
- **Falle:** Die offene Trainingsseite schreibt den Entwurf laufend neu; nach dem Löschen darf sie das nicht mehr.
- **Grenze, benannt:** Läuft nur die Sitzung ab, ohne Abmelden, bleibt der Entwurf bis zu 7 Tage (gewollt, sonst verlöre der Athlet sein Training). Wird die App nie wieder geöffnet, löscht auch nichts: Nur die App selbst kann im Browser aufräumen.
- **Grenzen, in die Doku:** Konto gelöscht oder gesperrt leitet um, ohne abzumelden (bis 7 Tage); heruntergeladene PDF und CSV bleiben in den Downloads; ein stellvertretender Entwurf hängt am Athleten, nicht am Betreuer; ohne JavaScript löscht das Abmelden nichts.
- HGs Antwort zu den 7 Tagen galt der Frage nach „alten, nie gespeicherten Entwürfen“: Das Aufräumen löscht also auch ungespeicherte Eingaben ohne Frage.
- **Planprüfung** (critical, concerns, `evidence/ath-a13/planpruefung-1.md`): alle Befunde übernommen; der zu Einheiten-Plänen (Entwurf von gestern unerreichbar) wird ein eigener Befund. **Gate A: vom Lead freigegeben am 28.12.2026 nach HGs Nachtlauf-Antwort.**
- Baut auf ath-laz.1 und ath-pz7.20 auf (dieselbe Datei).

## Overall goal
Auf einem gemeinsam benutzten Gerät bleiben keine Gesundheitswerte des Vorgängers liegen.

## Agent tasks
### Backend
Reine Regel in `lib/training/entwuerfe.ts` mit Test:
1. Welche Schlüssel sind Entwürfe (`atapp:draft:`, nicht `atapp:recentExercises`, nicht `import-hersteller:`).
2. **Trägt er eine echte Eingabe?** = weicht von seiner eigenen Basis ab: Sätze und Notizen über `satzUnveraendert`/`notizUnveraendert` (slotStand), Dauer und Anstrengung über die Ausgangswerte aus ath-laz.1, ein Vorschlag der Uhr zählt nicht. Ohne Basis zählt jede nicht leere Angabe. **Nicht `hasInput`**: Das übersieht Notiz und Dauer und zählt Gespeichertes mit.
3. Abgelaufen: mehr als 7 Tage seit der letzten echten Änderung, gerechnet mit der **Serverzeit**; Stempel = Gerätezeit plus Versatz. Stempel in der Zukunft oder keiner → neu stempeln. Nie, solange das Datum im Schlüssel weniger als 7 Tage zurückliegt. Unlesbar → weg, zählt nicht in der Warnung.
4. Fälle: genau 7 Tage, Zeitumstellung, Zukunft, uralt bei frischem Datum; Gegenproben je Regel.
### Frontend
1. Stempel: aus dem wiederhergestellten Entwurf übernehmen, neu nur bei echter Änderung, nicht beim Öffnen und nicht nach dem Speichern. Ein einziger Schreiber für Entwürfe (mechanischer Test).
2. Ein Bauteil fürs Abmelden an allen fünf Stellen. Ohne echte Eingaben: abmelden. Mit: fragen, mit dem vorhandenen Dialog-Muster; der Satz meint das Gerät („Auf diesem Gerät sind n Trainings nicht gespeichert“), „Abmelden und löschen“, „Abbrechen“. Ohne JavaScript wie heute.
3. **Erst abmelden, dann löschen:** `fetch` an `/auth/signout`; die Route meldet einen Fehler von `signOut()` als Fehlerstatus statt immer weiterzuleiten. Scheitert es oder fehlt das Netz: nichts löschen, ein Satz auf der Seite. Nach Erfolg löschen, dann zur Anmeldung.
4. Ein gemeinsamer Zustand „abgemeldet“, den der Entwurfs-Schreiber und `beforeunload` lesen: nur eine Frage, danach schreibt nichts mehr.
5. Andere Tabs: Ereignis über einen eigenen Schlüssel → nichts mehr schreiben, neu laden. Zurück-Taste (`pageshow`, `persisted`) → neu laden. Nur auf das Ereignis reagieren, nicht auf das Vorhandensein.
6. Aufräumen einmal je Laden für Athleten und Betreuer, verzögert (`setTimeout`); offene Tage tragen ihren Schlüssel in eine Liste ein und werden übersprungen.
7. „Abmelden und löschen“ nimmt vorher den eigenen Beginn von heute zurück (ath-pz7.20), mit kurzer Frist; scheitert das, geht es trotzdem weiter und die Sperre gilt bis Tagesende.
### Storage
not needed for this task
### Critical
Review depth: standard — Gesundheitsdaten auf dem Gerät, Gefahr von Datenverlust.
Look at:
- Alle Wege, auf denen sich jemand abmeldet; keiner löscht ohne Warnung echte Eingaben, keiner lässt Entwürfe liegen.
- Nach dem Löschen schreibt kein Effekt, Zeitgeber oder zweiter Tab neu; ein gescheitertes Abmelden löscht nichts.
- 7 Tage ab der letzten Änderung; ein bloßes Öffnen verlängert nicht, löscht aber auch nichts Frisches.
### Device check
Lanes: web, Athlet (iPhone) und Betreuer (iPad quer), vom Lead gemessen: im Trainingsmodus speichern, abmelden → keine Frage; nur Dauer eingetragen → Frage; Abbrechen lässt alles stehen, Bestätigen löscht; zwei Tabs; Zurück nach dem Abmelden; ohne Netz → nichts gelöscht, Satz sichtbar; Betreuer am Desktop → nur eine Frage; 8 Tage alter Entwurf weg, 6 Tage alter bleibt.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/datenschutz/gesundheitsdaten.md`.

## Controls per layer
- **Regel:** Test. **Oberfläche:** Browser; mechanisch: keine Stelle in `src` schickt `/auth/signout` am Bauteil vorbei, mit eingepflanzter Umgehung als Selbsttest.

## Sequencing
Nach ath-pz7.20. Backend, frontend, critical, Messung, docs.

## Acceptance criteria
- [ ] Nach erfolgreichem Abmelden (mit JavaScript) liegt kein Trainingsentwurf mehr auf dem Gerät, auch ein zweiter Tab zeigt keinen.
- [ ] Beim Abmelden gehen nicht gespeicherte Eingaben nie ohne vorherige Frage verloren, bei einem Fehler gar nicht.
- [ ] Entwürfe, die 7 Tage nicht geändert wurden, sind nach dem nächsten Öffnen der App weg.
- [ ] tsc, alle Testskripte und next build grün.
