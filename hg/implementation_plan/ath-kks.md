# Implementation Plan — ath-kks (mit ath-jlga und ath-7pgx)

## Task
Betreuer sehen die Zyklus-Ampel in Akte und Briefing nur noch mit Freigabe der Athletin, Admins gar nicht. Kann die App die Verhütungsangabe nicht lesen, zeigt sie keine Ampel, sondern sagt das.

## Context
- HG 29.12.: „Betreuer sehen die Zyklus-Ampel nur mit Freigabe, Admins gar nicht.“ Offen war, welche Freigabe zählt (Gate A unten).
- Heute rechnet `getStaffCycleFlag(playerId)` (`src/lib/cycleFlagsServer.ts`) mit dem Dienstzugang und fragt nach keiner Freigabe. Leser: `/physio/akte`, `/admin/akte`, `lib/briefing/load.ts` (gelesen).
- Dieselbe Funktion verwirft jeden Lesefehler. Scheitert nur `cycle_settings`, bekommt eine hormonell Verhütende eine Ampel (ath-jlga).
- Für Hub und Mannschaft gibt es die richtige Antwort schon: `freigegebeneAmpeln` (`lib/cycle/freigabeServer.ts`, ath-cqk6) prüft die Freigabe, liest alle Tage und kennt „nicht lesbar“. Eine der drei Kategorien genügt dort (HG 16.10.).
- `lib/cyclePhaseInsights.ts` und `lib/cycleWellness.ts` verwerfen den Fehler von `cycle_settings` ebenso (laut ath-jlga, vom Bau zu bestätigen).
- Keine Migration: Die Zeilenregeln verlangen die Freigabe schon, nur der Dienstzugang umgeht sie.
- Klasse a, ausgenommen vom Ledger.

## Overall goal
Der Satz „Es sieht nur, wen du freigibst“ auf der Zyklus-Seite stimmt.

## Agent tasks
### Backend
- `getStaffCycleFlag` bekommt Sitzung und Betreuer und fragt `freigegebeneAmpeln` für diese eine Athletin. Die eigene Rechnung mit dem Dienstzugang entfällt. Ergebnis: Farbe, keine Ampel oder „nicht lesbar“.
- Admins bekommen nie eine Ampel, auch nicht mit einer übrig gebliebenen Freigabe.
- Auswertung und „Zyklus × Wellness“: Fehler der Einstellungen ergibt „nicht lesbar“ statt einer Rechnung. Vorher prüfen, dass Betreuer beide nur mit Freigabe bekommen.
- `zyklusFehler`: „Regel ohne Wert“ steht im Protokoll als `ohne_Wert` (aus ath-9t7).
- Kopf von `lib/cycle/freigabe.ts` nachziehen: Er begründet heute, warum die Akte keine Freigabe braucht.
- Tests mit kaputter Fassung: Freigabe nicht geprüft, Admin mit Ampel, Einstellungsfehler wird zur Ampel.
### Frontend
- Beide Akten und das Briefing: ohne Freigabe steht nichts zur Ampel; bei „nicht lesbar“ ein kurzer Satz wie im Hub.
- Zyklus-Seite: Scheitert das Lesen der Einstellungen, steht der vorhandene Satz „konnten nicht geladen werden“ statt der Bitte um die Verhütungsangabe (ath-7pgx).
- Der Vertraulichkeitssatz bleibt; bei den Freigaben steht, dass jede davon auch die Ampel zeigt.
### Storage
not needed for this task
### Critical
Review depth: standard — Gesundheitsdaten, Leserecht.
Look at:
- Leser — kein Weg mehr zu Farbe, Auswertung oder Tabelle ohne Freigabe; mechanisch gesucht, auch Exporte und Texte des Briefings.
- Rückschluss — weder „nichts“ noch „nicht lesbar“ verrät Verhütung oder vorhandene Einträge.
- Neue Fehlerzustände — keiner sieht aus wie „alles in Ordnung“.
### Device check
Lanes: web, Port 3120.
Start data: Athletin mit roter Ampel ohne Freigabe; dieselbe später mit Freigabe an den Physio.
Steps (iPad quer):
  1. Physio, Akte und Briefing ohne Freigabe → keine Ampel, kein Hinweis darauf.
  2. Athletin gibt frei → Physio sieht die Ampel in Akte und Briefing.
  3. Admin, dieselbe Akte → keine Ampel.
  4. Handy, Athletin, Zyklus-Seite → Satz zu Vertraulichkeit und Freigaben lesbar.
### Documentation
`ARCHITEKTUR.md`, `docs/datenschutz/gesundheitsdaten.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Regel:** Der Test fängt fehlende Freigabe und Lesefehler.
- **Leser:** Eine Suche im Test wird rot, sobald eine Datei die Ampel am gemeinsamen Weg vorbei rechnet.
- **Bild:** nur device.

## Sequencing
Nach dem Merge von ath-9t7 und ath-dc3 (dieselben Dateien). backend → frontend → critical (Diff) → device → docs. Keine eigene Planprüfung (HG 30.12.: „schneller“).

## Acceptance criteria
- [ ] Ohne Freigabe sieht kein Betreuer die Ampel, ein Admin nie.
- [ ] Ein Lesefehler ergibt nie eine Ampel.
- [ ] Der Satz auf der Zyklus-Seite stimmt.
- [ ] `check.mjs`, `tsc`, `next build` grün.

## Gate A decisions
- HG 30.12.2026, Antwort „Ja“ auf „Gibst du die drei Pläne … mit meinen beiden Vorschlägen zum Bau frei?“: freigegeben. Jede der drei Freigaben zeigt die Ampel, wie im Hub; Admins nie.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal voller Test und `next build`, dazu die Prüfungen im Plan.
