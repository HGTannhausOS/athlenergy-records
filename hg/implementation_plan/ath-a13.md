# Implementation Plan — ath-a13

## Task
Trainingsentwürfe (Sätze, Notiz, Dauer, Anstrengung) verschwinden beim Abmelden vom Gerät, nicht gespeicherte erst nach einer Warnung. Alte Entwürfe löscht die App nach 7 Tagen.

## Context
- **HG 27.12.2026:** „Ja, beim Abmelden löschen (Recommended)“, mit Warnung bei nicht gespeicherten Eingaben. **HG 28.12.2026:** „Nach 7 Tagen löschen (Recommended)“. **Nachtlauf:** „Ja, nach der Gegenprüfung (Recommended)“; Gate B bei HG.
- **Gelesen:** Entwürfe stehen in `localStorage` unter `atapp:draft:<Athlet oder self>:<Tag>:<Datum>` (`TrainingDayView.tsx`), ohne Zeitstempel. Sonst stehen dort nur Einstellungen, keine Gesundheitswerte.
- **Abmelden** ist ein Formular auf `/auth/signout` an fünf Stellen: `SignOutButton`, `SideRail`, `consent/page`, `consent/physio/page`, `expired/page`.
- **Falle:** Die offene Trainingsseite schreibt den Entwurf laufend neu; nach dem Löschen darf sie das nicht mehr.
- **Grenze, benannt:** Läuft nur die Sitzung ab, ohne Abmelden, bleibt der Entwurf bis zu 7 Tage (gewollt, sonst verlöre der Athlet sein Training). Wird die App nie wieder geöffnet, löscht auch nichts: Nur die App selbst kann im Browser aufräumen.
- Baut auf ath-laz.1 und ath-pz7.20 auf (dieselbe Datei).

## Overall goal
Auf einem gemeinsam benutzten Gerät bleiben keine Gesundheitswerte des Vorgängers liegen.

## Agent tasks
### Backend
Reine Regel in `lib/training/entwuerfe.ts`: welche Schlüssel sind Entwürfe, welcher trägt echte Eingaben (dieselbe Antwort wie `hasInput` in `TrainingDayView`, nicht nachgebaut), welcher ist älter als 7 Tage seit der letzten Änderung. Entwurf ohne Zeitstempel (von vorher): bekommt beim ersten Aufräumen einen, wird also nicht sofort gelöscht. Unlesbarer Entwurf: beim Abmelden weg, beim Aufräumen wie ohne Stempel. Test mit Gegenproben und Grenzfall genau 7 Tage.
### Frontend
1. Zeitstempel im Entwurf bei jeder echten Änderung.
2. Ein Bauteil fürs Abmelden, an allen fünf Stellen: ohne echte Eingaben sofort abmelden; mit Eingaben fragen, mit dem vorhandenen Dialog-Muster der App: Zahl der Trainings, „Abmelden und löschen“, „Abbrechen“. Ohne JavaScript geht das Formular weiter wie heute.
3. Löschen vor dem Absenden; die offene Trainingsseite schreibt danach nichts mehr. Scheitert das Abmelden, sagt die Seite es.
4. Aufräumen beim Öffnen der App für Athleten und Betreuer (auch deren stellvertretende Entwürfe), einmal je Laden, ohne die Seite zu bremsen. Der Entwurf des gerade offenen Tages wird nicht unter der Seite weggezogen.
5. Wer sich mit laufendem Training abmeldet, nimmt den Beginn (ath-pz7.20) mit zurück, wenn das ohne Umweg geht; sonst gilt die Sperre bis Tagesende.
### Storage
not needed for this task
### Critical
Review depth: standard — Gesundheitsdaten auf dem Gerät, Gefahr von Datenverlust.
Look at:
- Alle Wege, auf denen sich jemand abmeldet; keiner löscht ohne Warnung echte Eingaben, keiner lässt Entwürfe liegen.
- Nach dem Löschen schreibt kein Effekt, Zeitgeber oder zweiter Tab neu.
- 7 Tage ab der letzten Änderung; ein bloßes Öffnen verlängert nicht, löscht aber auch nichts Frisches.
### Device check
Lanes: web, Athlet (iPhone) und Betreuer (iPad quer), vom Lead gemessen: ohne Eingaben abmelden; mit Eingaben → Frage, Abbrechen lässt alles stehen, Bestätigen löscht; 8 Tage alter Entwurf weg, 6 Tage alter bleibt.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/datenschutz/gesundheitsdaten.md`.

## Controls per layer
- **Regel:** Test. **Oberfläche:** Browser; mechanisch: keine Stelle in `src` schickt `/auth/signout` am Bauteil vorbei (Test).

## Sequencing
Nach ath-pz7.20. Backend, frontend, critical, Messung, docs.

## Acceptance criteria
- [ ] Nach dem Abmelden liegt kein Trainingsentwurf mehr auf dem Gerät.
- [ ] Nicht gespeicherte Eingaben gehen nie ohne vorherige Frage verloren.
- [ ] Entwürfe, die 7 Tage nicht geändert wurden, sind nach dem nächsten Öffnen der App weg.
- [ ] tsc, alle Testskripte und next build grün.
