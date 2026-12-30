# Implementation Plan — ath-yrj

## Task
Wird eine Athletin deaktiviert, enden ihre Zyklus-Freigaben und ihre VBG-Freigabe automatisch. Nach dem Reaktivieren gibt sie sie selbst neu.

## Context
- HG 29.12.: genau so entschieden; muss vor dem großen Update fertig sein.
- Deaktiviert wird an zwei Stellen, beide mit dem Dienstzugang: `admin/players/actions.ts` (`toggleActive`) und `hub/actions.ts` (gelesen). Eine Regel in der Datenbank fängt beide und jede künftige.
- Vorbild: 0133 löscht Freigaben beim Wechsel der Mannschaft per Auslöser.
- Zurücknehmen in der App: `lib/cycle/zuruecknehmen` löscht die Freigabe und protokolliert `revoke`; die VBG-Freigabe wird auf nein gesetzt.
- Abgelaufener Zugang ist nicht gemeint: HG hat nur das Deaktivieren entschieden.
- Klasse a, ausgenommen vom Ledger.

## Overall goal
Nach dem Deaktivieren liest niemand mehr Zyklusdaten aufgrund einer Freigabe, die die Athletin nicht mehr beenden kann.

## Agent tasks
### Storage
- Migration 0172: Auslöser auf `profiles`, wenn `active` von nicht-falsch auf falsch wechselt. In derselben Transaktion: Freigaben löschen, `vbg_export_ok` auf nein, je Freigabe ein Protokolleintrag wie beim Zurücknehmen in der App.
- Schlägt das fehl, scheitert das Deaktivieren mit Meldung. Kein stilles Weiterlaufen.
- Bestand: Schon deaktivierte Athletinnen behandelt die Migration einmal genauso (Gate A). Eine Zählabfrage ohne Platzhalter läuft vorher bei HG.
- Rückweg-Datei, Zeile im Fahrplan, zweimal ausführbar.
- Probe am lokalen Stack: beide Wege in der App, Reaktivieren gibt nichts zurück, andere Änderungen am Profil lösen nichts aus. Kaputte Fassung: ohne Auslöser rot. Fälle in `angriffe.mjs`.
### Backend
- Beide Aktionen: Die Meldung nach dem Deaktivieren sagt, dass die Freigaben beendet sind. Fehler der Datenbank wird als „nicht deaktiviert“ gemeldet.
### Frontend
- Falls vor dem Deaktivieren gefragt wird, steht dort derselbe Hinweis. Sonst nichts.
### Critical
Review depth: deep — Auslöser mit erhöhten Rechten, Löschen von Freigaben.
Look at:
- Auslöser — nur beim Übergang auf inaktiv, nur für diese Athletin, feste `search_path`, kein direkter Aufruf möglich.
- Protokoll — gleiche Form wie in der App, erkennbar als automatisch.
- Bestand — Zählabfrage und Migration treffen dieselbe Menge.
### Device check
Lanes: web, Port 3122.
Start data: Athletin mit zwei Zyklus-Freigaben und VBG-Freigabe.
Steps:
  1. Desktop, Admin deaktiviert sie → Meldung nennt die beendeten Freigaben.
  2. iPad quer, Physio, Akte → keine Zyklusdaten.
  3. Admin reaktiviert; Handy, Athletin → alle Freigaben aus, sie kann neu freigeben.
### Documentation
`ARCHITEKTUR.md`, `docs/datenschutz/gesundheitsdaten.md`, `docs/aenderungen.md`, `docs/grosses-update.md` (0172 mit Reihenfolge und Zählabfrage), `docs/fehlerarchiv.md`.

## Controls per layer
- **Datenbank:** Probe und `angriffe.mjs` am lokalen Stack; `test-migrations` prüft die Datei.
- **Echte Datenbank:** Zählabfrage vor und nach dem Einspielen durch HG.
- **App:** Der Test der Aktionen fängt eine falsche Erfolgsmeldung.

## Sequencing
Sofort möglich. storage → backend und frontend → critical (Diff) → device → docs. 0172 und Code sind unabhängig voneinander einspielbar. Keine eigene Planprüfung (HG 30.12.: „schneller“).

## Acceptance criteria
- [ ] Deaktivieren beendet alle Freigaben, auf jedem Weg.
- [ ] Reaktivieren bringt keine zurück.
- [ ] Jede beendete Freigabe steht im Protokoll.
- [ ] `check.mjs`, `tsc`, `next build`, `angriffe.mjs` grün.

## Gate A decisions
- HG 30.12.2026, Antwort „Ja“ auf „Gibst du die drei Pläne … mit meinen beiden Vorschlägen zum Bau frei?“: freigegeben. Gilt einmalig auch für schon deaktivierte Athletinnen, mit Zählabfrage davor.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal voller Test und `next build`, dazu die Prüfungen im Plan.
