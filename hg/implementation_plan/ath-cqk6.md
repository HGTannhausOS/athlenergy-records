# Implementation Plan — ath-cqk6

## Task
Die Zyklus-Ampel in Hub und Mannschaftsübersicht liest alle Blutungstage aller freigegebenen Spielerinnen in einer Abfrage. Ab 1 000 Zeilen fehlen still die jüngsten Tage. Sie soll immer aus allen Tagen rechnen oder sagen, dass sie es nicht konnte.

## Context
- HG 29.12. (Dialog): „In den Sprint (Recommended)“.
- `freigegebeneAmpeln` (`src/lib/cycle/freigabeServer.ts`): `cycle_checkins` mit `.in(...)`, aufsteigend nach Datum, ohne Blättern. Abgeschnitten werden die jüngsten Tage.
- Dieselbe Funktion verwirft vier Lesefehler (Freigaben, Profile, Verhütung, Tage). Folgen: Bei gescheiterter Verhütungs-Abfrage bekommt eine hormonell verhütende Spielerin eine Ampel, die sie nie haben darf, weil schon die Farbe den Status verrät. Bei den anderen dreien fehlt die Ampel still. Gehört dazu, weil `selectIn` ohnehin wirft und der Aufrufer damit umgehen muss.
- Aufrufer: `src/lib/hub.ts` (hebt das Flag der Mannschaft) und `src/app/hub/mannschaft/[teamId]/page.tsx` (Hinweise mit Namen).
- `selectIn` (`src/lib/supabase/selectIn.ts`) zerlegt und blättert, eine Anfrage im Normalfall.
- `scripts/test-zyklus-freigabe.mjs` prüft die Auswahlregel, nicht diesen Lader.
- ath-kks (Ampel nur mit Freigabe) baut später auf diesen Dateien auf.
- Dieselbe Datei `lib/hub.ts` verwirft zwei weitere Lesefehler: `profiles` (jede Mannschaft „0 Athleten, unauffällig“) und `training_plans` (jede Mannschaft fälschlich markiert). Mit derselben Anzeige auf der Kachel zu beheben (Planprüfung, Klasse a).
- Nicht Teil der Aufgabe: `getStaffCycleFlag`, `cyclePhaseInsights` und `cycleWellness` haben denselben Fehler bei der Verhütungs-Abfrage für eine Spielerin (Akte, Briefing). Eigener Befund ath-jlga, weil ath-9t7 die Datei gerade ändert.
- ath-9t7 (noch nicht in entwicklung) nennt denselben Zustand `unreadable` und schreibt ins Protokoll Tabelle und ein festes Wort. Gleiche Namen und gleiches Format hier; Zusammenlegen später (h, `group:zyklus-lesefehler`).
- Die Mannschaftsseite öffnet nur für Athletiktrainer. „Nicht lesbar“ entsteht nur, wenn die Freigaben nicht lesbar sind oder es welche gibt; der Satz nennt niemanden.
- Keine Migration. Ausnahme vom Ledger: Klasse a.

## Overall goal
Eine Ampel in der Übersicht stammt immer aus dem vollständigen Stand.

## Agent tasks
### Frontend
- `hub/mannschaft/[teamId]/page.tsx`: Sind die Ampeln nicht lesbar, steht in der Karte „Zyklus“ immer „Zyklus-Hinweise konnten gerade nicht geladen werden.“
- `hub/page.tsx`: Fehlt einer Mannschaft etwas (Zyklus, Kader oder Pläne), steht auf ihrer Kachel „Nicht alles geladen“, und der Punkt sagt nicht „unauffällig“. Eine bekannte Auffälligkeit bleibt gelb. Ist der Kader nicht lesbar, steht keine Zahl da. Ohne Fehler sieht alles aus wie vorher.
- Beide Zustände einmal mit erzwungenem Fehler gezeichnet ansehen (Bild und Baum im Scratch).
### Backend
- `freigegebeneAmpeln`: Tage über `selectIn`, Sortierung `player_id, entry_date`; Profile (`id`) und Verhütung (`player_id`) ebenso. Freigaben mit einer Abfrage je Betreuer (`selectAll`, Sortierung `id`), in JS mit den Spielerinnen geschnitten. Scheitert eine davon: `unreadable`, ohne Teil-Ampeln. Rückgabe als Union, damit `tsc` beide Aufrufer zwingt. Ins Protokoll Tabelle und ein festes Wort, nie die Meldung.
- `lib/hub.ts`: „Nicht lesbar“ hebt kein Flag, reißt die Startseite nicht und steht als eigener Zustand an der Mannschaft; ebenso bei `profiles` (Zahl leer statt 0) und `training_plans` (nicht „ohne Plan“).
- Neuer Test für Lader und Hub-Zustand. Die Attrappe schneidet bei 1 000 Zeilen in der angefragten Sortierung ab, liefert nur gewählte Spalten, beantwortet Zählung und Seite hinter dem Ende und vertauscht Gleichstände.
  - 1 001 Blutungstage über mehrere Spielerinnen; der jüngste Tag ändert eine Farbe, geprüft wird die Farbe.
  - Jede Abfrage scheitert einzeln: Ergebnis `unreadable`, kein Wurf, keine Teil-Ampel. Bei einem Fehler der Freigaben läuft keine Abfrage über den Dienstzugang.
  - Hormonell verhütende Spielerin mit Blutungstagen, die sonst rot wären: nie eine Ampel, auch wenn nur `cycle_settings` scheitert.
  - Protokoll ohne Meldung und ohne Kennung.
  - Kaputte Fassungen, je rot an einer benannten Prüfung: ohne Blättern, Sortierung nur nach Datum, Fehler der Verhütung verschluckt, Fehler der Freigaben gibt alle frei, Fehler im Hub zählt als unauffällig.
- `scripts/ladezeit/budget.json`: nur die betroffenen Zeilen, gemessen.
### Storage
not needed for this task
### Critical
Review depth: standard — Gesundheitsdaten über den Dienstzugang.
Look at:
- hormonelle Verhütung — in keinem Fehlerfall entsteht eine Ampel.
- Freigabe — keine Spielerin ohne Freigabe erscheint, auch nicht über den Fehlersatz.
- beide Aufrufer — „nicht lesbar“ sieht nie wie „alles unauffällig“ aus, auch bei Kader und Plänen im Hub.
- Test — jede Prüfung kann rot werden.
### Device check
Lanes: web, Port 3118.
Start data: Demo-Athletiktrainer mit einer Mannschaft, deren Markierung nur vom Zyklus kommt; zwei freigegebene Spielerinnen, eine mit roter Ampel, eine hormonell verhütend mit Blutungstagen, die sonst rot wären.
Steps (iPad quer, als Athletiktrainer):
  1. Startseite → Mannschaft ist gelb markiert, keine Kachel sagt „Nicht alles geladen“.
  2. Mannschaft öffnen → Hinweis für die rote Ampel, keiner für die andere.
### Documentation
`ARCHITEKTUR.md` (Zeile `freigegebeneAmpeln`), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Lader:** Der Test fängt Abschneiden und verschluckte Fehler.
- **Oberfläche:** device fängt fehlende Hinweise. Die Fehlerzustände sieht frontend einmal erzwungen; device nicht.

## Sequencing
backend → frontend → critical (Diff) → device → docs bei `/team:close-task`. Gemeinsam mit laufenden Aufgaben ist nur `budget.json` (andere Zeilen). Vor ath-kks.

## Acceptance criteria
- [ ] Mit mehr als 1 000 Blutungstagen rechnet jede Ampel aus dem jüngsten Stand.
- [ ] Ein Lesefehler ergibt nie eine Ampel für eine hormonell verhütende Spielerin und nie Stille, weder auf der Startseite noch auf der Mannschaftsseite.
- [ ] Scheitert Kader oder Plan, steht im Hub weder „0 Athleten“ noch eine falsche Markierung.
- [ ] Ohne Fehler zeigen Hub und Mannschaft dasselbe wie vorher.
- [ ] `check.mjs`, `tsc`, `next build` grün.

## Gate A decisions
- HG 29.12.2026, Dialog: Kachel „„Nicht alles geladen“ (Recommended)“, für Zyklus, Kader und Pläne.
- HG 29.12.2026, Dialog: ath-jlga „In den Sprint, nach ath-9t7 (Recommended)“, eigener Plan.
- HG 29.12.2026, Dialog „Gate A für ath-cqk6 freigeben?“: „Freigeben (Recommended)“.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs` und `next build`, dazu die Prüfungen im Plan.
