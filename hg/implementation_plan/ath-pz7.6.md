# Implementation Plan — ath-pz7.6 (mit ath-1aam)

## Task
Die Startseite der Athleten bekommt das von HG abgenommene Design (Version D, Hinweis 2). Zugleich verschwinden Wellness und HRV nicht mehr, wenn die Einstellungen der Mannschaft nicht lesbar sind (ath-1aam).

## Context
- Abgenommen von HG am 25.12.2026. Entwurf: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz7-6-startseite/entwurf/` (`start.js` Funktion `BAU.d` mit `H==="2"`, `start.css` Klassen `.v-d`, `sym.js` Satz `bilder`). Maße, Abstände, Zeichen kommen von dort, Farben und Schriftstufen aus der App. `app.css` ist ein Abzug der App von damals.
- Heute: `src/app/training/page.tsx` lädt, `components/training/start/StartAnsicht.tsx` zeichnet, `lib/training/startseite` entscheidet. `StartAnsicht` ist eine Serverkomponente ohne Zustand; der neue Tageswechsel braucht einen kleinen Client-Teil.
- Zeichen je Einheit gibt es seit ath-pz7.7: `lib/plans/zeichen` (Regel), `lib/plans/zeichenServer.ladeZeichenDesPlans`. Keine zweite Regel, keine zweite Zeichnung der Symbole.
- ath-1aam: `page.tsx` liest `monitoring_config` selbst und verwirft den Fehler, ebenso `wellness_entries` und `hrv_entries`. `lib/monitoringConfig.ladeMonitoringConfig` gibt es.
- `match_days`, `training_absences`, `physio_appointments`: Fehler wird heute ebenfalls verworfen.

## Overall goal
Der Athlet sieht oben seine Woche mit Zeichen, tippt einen Tag an und sieht ihn groß; der Hauptknopf unten ist immer der nächste offene Schritt von heute.

## Aussehen und Verhalten (abgenommen)
- Kopf „Dezember · KW 51“, die Legende entfällt. Woche als Reiter: Kürzel, Tag, kleines Zeichen, Haken bei erledigt. Heute bleibt eingerahmt, auch wenn ein anderer Tag gewählt ist. Antippen wechselt den Tag im Feld, es öffnet kein Training mehr.
- Tagesfeld: Heute/Morgen/„Donnerstag, 17.12.“, großes Zeichen, Name, Uhrzeit, „erledigt“. Zwei Einheiten: erstes Zeichen oben links, zweites unten rechts, Schrägstrich. Einheit und Mannschaftstraining am selben Tag: Liste der Termine. Nur Mannschaftstraining: Uhrzeit groß, heute mit „Absagen“. Spiel: Zeichen in Akzentfarbe, Uhrzeit (falls vorhanden), Gegner, Ort. Ruhetag: Batterie, füllt sich einmal unter 300 ms.
- Unten im Feld: anderer Tag mit Training → „Training ansehen“; anderer Tag ohne → „Zurück zu heute“; heute mit offenem Fragebogen und Training → „Training ansehen“; heute ohne Hauptknopf → „Nächstes: …“.
- Kacheln flach: „n Tage bis Spiel“ und Physio (mit Termin: Tag und Uhrzeit).
- Hauptknopf fest unten über der Leiste: aus `startAufgabe`. Offener Fragebogen: kleine Zeile „Noch offen“ und violetter Punkt 12 px, dessen Welle pulsiert (bis 4,4-fach, Ausnahme von Skill `bewegung`, von HG gewählt; bei reduzierter Bewegung steht er still). Zwei Einheiten: „Sprint starten“ nennt die nächste. Nichts offen: kein Knopf. Fragebögen öffnen wie bisher als Blatt.

## Nicht gestaltet: es bleibt beim heutigen Inhalt, im neuen Rahmen
Kein Plan („Noch kein Plan“, „Leistung ansehen“); Einheiten-Plan ohne Wochentage (Liste der Einheiten im Tagesfeld von heute); Ladefehler (Satz statt Zeichen, nie „Ruhetag“); drei Einheiten oder Einheit am Spieltag (Liste der Termine); abgesagt und zurücknehmen (`absageZeile`). Die Reha-Ansicht bleibt unverändert, außer dem Lesefehler-Satz. HG bekommt diese Fälle im Abschlussbericht genannt.

## Agent tasks
### Frontend
1. Ansicht nach dem Entwurf, Client-Teil nur für die Tageswahl. Zeichen, die im Bestand fehlen (Batterie, Spielfeld), aus `sym.js` in den vorhandenen Zeichen-Baustein.
2. `page.tsx`: die Wochendaten laden und an die Regel geben, höchstens so viele Runden wie heute; `node scripts/check.mjs ladezeit`, Budget nur mit Begründung ändern.
3. Leisten- und Knopfhöhe: 393×852 und 375×667 ohne Überlappung mit Reiterleiste und Startstrich, langer Inhalt rollt unter dem Knopf durch.
4. Skill `bewegung`: Ausnahme eintragen (Datei nennen, der Lead übernimmt sie, falls der Pfad gesperrt ist).
### Backend
1. `lib/training/startseite`: reine Regel „Was zeigt dieser Tag“ für alle sieben Tage (Zeichen, Namen, Zeiten, erledigt, Spiel, Mannschaftstraining, Ruhetag, unbekannt) und „Welcher Knopf steht im Feld“. Sieben Tage aus denselben Daten wie heute.
2. Ruhetag nur, wenn Plan, Gruppen **und** Spiele gelesen sind und nichts davon auf dem Tag liegt. Ohne Plan steht nie „Ruhetag“.
3. Hauptknopf bei zwei Einheiten: die erste nicht erledigte, mit ihrem Namen.
4. ath-1aam: drei Zustände je Fragebogen (offen, erledigt, nicht lesbar). Nicht lesbar: ein Satz, und der Weg zum Fragebogen bleibt offen. Nie „nichts offen“.
5. Testskript mit Gegenproben je Regel, Zeile in `ARCHITEKTUR.md` vorschlagen.
### Storage
not needed for this task
### Critical
Review depth: standard — Seite mit Gesundheitsbezug, jeder Athlet nutzt sie täglich.
Look at: Ruhetag/„nichts offen“ nie bei Lesefehler; Tagesgrenze Berlin; Plan mit Start am Mittwoch; geteiltes Gerät (`TabKonto`, `kontoId` an der Absage) unverändert; Absage nur für heute; keine Gesundheitswerte an den Client; Runden und Riegel.
### Device check
Lanes: web, Port 3121, 393×852 und 375×667, hell und dunkel. Schritte mit fertigen Startdaten legt der Lead an:
  1. Heute eine Einheit, nichts offen → großes Zeichen, „… starten“ öffnet das Training.
  2. Morgen-Check offen → Punkt pulsiert, Blatt öffnet, danach nächster Schritt.
  3. Jeden Wochentag antippen → Feld wechselt, heute bleibt eingerahmt, zurück zu heute.
  4. Tag mit zwei Einheiten; Tag mit Mannschaftstraining (Absagen und zurücknehmen); Ruhetag; Spieltag.
  5. Ohne Plan; Einheiten-Plan.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`.

## Controls per layer
- **Regel:** Testskript, je Fall eine kaputte Fassung, die rot wird.
- **Anzeige:** kein Test prüft JSX; Blick des frontend mit erzwungenen Lesefehlern, dann Device.
- **Ladezeit:** `check.mjs ladezeit` gegen das Budget.

## Sequencing
backend → frontend → critical → device → docs. Berührt `app/training/page.tsx`, `components/training/start/**`, `lib/training/startseite`.

## Acceptance criteria
- [ ] Die Seite entspricht dem Entwurf auf 393×852 und 375×667, hell und dunkel.
- [ ] Der Hauptknopf zeigt immer den nächsten offenen Schritt von heute.
- [ ] Ein Lesefehler sieht nie aus wie Ruhetag, „kein Plan“ oder „nichts offen“.
- [ ] Alles, was die Seite heute kann, geht weiter.

## Gate A decisions
HG 30.12.2026 (Dialog): Sprint 3 mit dieser Seite; „Ja, bis 01:00“ zu Bau und Übernahme nach geprüftem Plan ohne weitere Rückfrage.
