# Implementation Plan — ath-0qsa (mit ath-i01o)

## Task
Meldet sich im selben Browser ein anderes Konto an, kann ein alter Tab dessen Passwort, Benutzernamen und Zustimmungen ändern und zeigt dessen Trainingswerte. Künftig lehnt die App das ab.

## Context
- HG 29.12.: in den Sprint nach ath-0ntu, ath-i01o zusammen damit.
- Die drei Seiten schreiben im Browser: `updateUser`, `profiles`, `consent_records` (gelesen). Jede holt die Kennung erst beim Tippen, also die des neuen Kontos.
- Sitzung und Cookies teilen sich alle Tabs. Ein Vergleich im Browser kurz vor dem Schreiben lässt eine kleine Lücke; eine Server-Aktion liest die Sitzung einmal und schreibt mit ihr.
- `setOwnUsername` ist schon eine Server-Aktion, ihr fehlt nur der Vergleich.
- Regel und Satz gibt es: `lib/auth/kontoDerSeite` (ath-jmw3), Tab-Konto aus ath-0ntu.
- Leseaktionen (ath-i01o): `ladeUebungEinheiten`, `ladeAeltereBelastung`, `ladeTagDetail` (`training/fortschritt/actions.ts`), `loadBookedSlots` (`physio/termine/actions.ts`).
- Klasse a, ausgenommen vom Ledger. Keine Migration.

## Overall goal
Aus einem alten Tab lässt sich weder ein fremdes Konto übernehmen noch in fremdem Namen zustimmen.

## Agent tasks
### Backend
- Passwort setzen samt `must_change_password`, Zustimmung und Physio-Einwilligung werden Server-Aktionen mit `kontoId` als erstem Pflichtparameter. Sie vergleichen direkt nach dem Lesen der Sitzung und schreiben nur mit deren Kennung und Zugang, nie mit dem Dienstschlüssel.
- Sie benutzen nicht `requireUser`: Diese Konten haben noch nicht zugestimmt oder müssen erst das Passwort ändern, sonst entsteht eine Umleitungsschleife.
- Unverändert bleiben: Passwortregeln (jetzt zusätzlich auf dem Server geprüft), Reihenfolge „erst Nachweis, dann Schalter“, die Sätze zu gesperrtem Zugang, das Verhalten bei Teilerfolg.
- `setOwnUsername` und die vier Leseaktionen bekommen denselben Vergleich.
- Die Ausnahmeliste der Importprüfung aus ath-0ntu verliert diese Einträge.
- Tests mit kaputter Fassung je Aktion. Das Passwort steht nie in Protokoll oder Meldung.
### Frontend
- Die drei Seiten bekommen die Kennung vom Server beim Zeichnen und rufen die Aktionen. Aussehen unverändert.
- Leistungsseite und Terminliste zeigen bei Absage den Satz, nie fremde Werte.
### Storage
not needed for this task
### Critical
Review depth: deep — Anmeldung und Einwilligung.
Look at:
- Passwortweg — Sitzung bleibt nach dem Wechsel gültig wie vorher; kein Weg, das Passwort eines anderen Kontos zu setzen.
- Erste Anmeldung — keine Schleife für jede Rolle.
- Einwilligung — Nachweis und Schalter wie vorher, zweiter Klick gelingt.
### Device check
Lanes: web, Port 3121.
Start data: zwei Demo-Konten mit erzwungenem Passwortwechsel, ein Physio ohne Zustimmung; der Lead zählt vorher und nachher.
Steps (Handy, Tab 1 als A, in Tab 2 meldet sich B an):
  1. Benutzernamen und Zustimmung absenden → Absage, B unverändert. Das Passwort tippt device nie; dafür läuft ein Skript des Leads gegen den lokalen Stack.
  2. Leistungsseite in Tab 1, Übung antippen → Absage, keine Werte von B.
  3. A allein: erste Anmeldung bis zur Startseite → wie vorher.
  4. Physio: Einwilligung bis zum Hub → wie vorher.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Aktionen:** Test und Importprüfung aus ath-0ntu.
- **Passwort:** ein Skript mit zwei Sitzungen gegen den lokalen Stack; ohne den Vergleich muss es rot werden.
- **Erste Anmeldung:** nur device.

## Sequencing
Nach dem Merge von ath-0ntu. backend → frontend → critical (Diff) → device → docs. Keine eigene Planprüfung (HG 30.12.: „schneller“).

## Acceptance criteria
- [ ] Kein Schreib- oder Leseweg der genannten Stellen wirkt für ein anderes Konto.
- [ ] Erste Anmeldung und Einwilligung laufen für jede Rolle wie vorher.
- [ ] `check.mjs`, `tsc`, `next build` grün.

## Gate A decisions
- HG 30.12.2026, Antwort „Ja“ auf „Gibst du die drei Pläne … mit meinen beiden Vorschlägen zum Bau frei?“: freigegeben, samt ath-i01o.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal voller Test und `next build`, dazu die Prüfungen im Plan.
