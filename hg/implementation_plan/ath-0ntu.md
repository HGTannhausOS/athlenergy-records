# Implementation Plan — ath-0ntu

## Task
Meldet sich im selben Browser ein anderes Konto an, schreibt ein alter Tab Belastung, Absagen, Körpermaße, Spitzname, Termine und Weiteres in das falsche Konto. Künftig lehnt die App das ab, wie im Morgen-Check (ath-za8o).

## Context
- HG 29.12. (Dialog): „In den Sprint, nach ath-za8o“, eigener Gate A.
- Regel und Satz gibt es: `src/lib/auth/kontoDerSeite.ts`. Keine neue Regel.
- Heute falsch schreiben (Planprüfung r1, gelesen):
  - `training/acwr/actions.ts`: alle acht Aktionen;
  - `setAbsage`, `setExerciseSelection`, `saveExerciseSetting` (`training/actions.ts`);
  - `saveBodyMetrics`, `sendFriendRequest`, `removeFriendship`;
  - `setNickname` (`nickname/actions.ts`) und `bookSlot` (`physio/termine/actions.ts`, der Grund ist Freitext).
- **Geteilt (Planprüfung):** Training speichern, Warm-up, Anfrage annehmen, Schmerz, Reha und die Route `/training/beginn` lehnen heute schon ab, nur mit falschem Satz. Das ist ath-at3d (h).
- **Lücke im bisherigen Muster (Klasse a, gelesen, nicht gemessen):** Die Kennung hängt am Zeichnen der Seite, nicht am Tab. Öffnet jemand im alten Tab ein Blatt neu, zeichnet es der Server für B, und der Vergleich passt. Das betrifft auch den Morgen-Check aus ath-za8o. Darum merkt sich der Tab sein Konto.
- Eigene Befunde, nicht Teil der Aufgabe: ath-0qsa (Passwort und Einwilligung, a), ath-i01o (Leseaktionen, a).
- Betreuer, die für andere eintragen, sind nicht betroffen.
- Keine Migration. Klasse a, ausgenommen vom Ledger.

## Overall goal
Kein Tipp in einem alten Tab ändert die Daten eines anderen Athleten.

## Agent tasks
### Backend
- Jede genannte Aktion bekommt `kontoId` als ersten Pflichtparameter und vergleicht direkt nach der Anmeldung, vor Rolle, Schalter und jedem Lesen. Geschrieben wird nur mit der Kennung der Sitzung.
- `saveExerciseSetting` wird geteilt: Athlet mit `kontoId`, Betreuer als `saveExerciseSettingForPlayer`, nach dem Muster von `saveDayLogsForPlayer`. `setNickname` behält `getUser()` (Umleitungsschleife).
- Reine Regel in `lib/`: erstes Konto der Seitenladung gegen das Konto des neuen Zeichnens → weiter oder neu laden.
- `scripts/test-konto-der-seite.mjs`: alle Aktionen mit den vorhandenen Fällen und kaputten Fassungen. Dazu eine Prüfung über die Importe: Jede Server-Aktion, die ein Athleten-Bauteil importiert, vergleicht oder steht mit Grund in einer Ausnahmeliste. Gegenprobe: Aktion ohne Eintrag → rot. Offene Befunde stehen dort mit Bead-ID.
### Frontend
- Seiten und Blätter geben die Kennung mit, für die sie gelesen haben.
- Der Tab merkt sich das Konto der ersten Seite dieser Ladung. Zeichnet der Server ein Blatt oder eine Seite für ein anderes, lädt der Tab ganz neu. Das gilt für alle Athleten-Seiten, auch für Morgen-Check und Zyklus.
- Nach der Absage steht der Satz da, wo heute Fehler stehen. Eingaben bleiben. `AbsageZeile` zeigt ihn ohne „Nicht gespeichert –“ davor.
- `BodyMetricsForm`: Aktion mit `bind(null, kontoId)` und `key`, damit `tsc` ein Vergessen sieht.
- `TrainingDayView`: nur die zwei Aufrufe und die Prop. Speichern und Warteschlange bleiben, wie sie sind.
### Storage
not needed for this task
### Critical
Review depth: standard — ein Muster, viele Stellen.
Look at:
- Vollständigkeit — die Importprüfung findet jede Aktion; Ausnahmen haben einen Grund.
- Tab-Konto — kein Weg, auf dem ein neu gezeichnetes Blatt B's Kennung trägt und schreibt; keine Schleife beim Neuladen.
- Neuladen — ungespeicherte Trainingseingaben bleiben als Entwurf auf dem Gerät.
- Betreuerweg — unverändert, nicht als Umgehung nutzbar.
### Device check
Lanes: web, Port 3116.
Start data: zwei Demo-Athleten einer Mannschaft, Terminbuchung freigeschaltet; der Lead zählt die Tabellen vorher und nachher.
Steps (Handy; Tab 1 als A, in Tab 2 meldet sich B an):
  1. Belastung im offenen Blatt eintragen → Absage.
  2. Startseite in Tab 1, über 30 s warten, dann „Belastung eintragen“ öffnen → ganzer Tab lädt neu und zeigt B, oder Absage. Nie ein Eintrag bei B.
  3. Dasselbe mit dem Morgen-Check.
  4. Mannschaftstraining absagen → Absage lesbar, Zustand unverändert.
  5. Körpermaße, Spitzname, Freundschaftsanfrage, Termin buchen → je Absage.
  6. Als A angemeldet: Schritte 1, 4 und 5 → gehen durch wie vorher.
  7. Gegenprobe am alten Stand mit Schritt 1 → Eintrag landet bei B.
### Documentation
`ARCHITEKTUR.md` (Zeile `kontoDerSeite`), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Aktionen:** Der Test fängt fehlenden oder zu späten Vergleich, die Importprüfung eine vergessene Aktion.
- **Tab-Konto:** Der Test prüft die Regel. Dass Seiten und Blätter sie benutzen, sehen critical und device.
- **Browser:** Safari und ein echtes iPhone bleiben ungeprüft, wenn keins dabei ist.

## Offen
- A's Entwurf bleibt auf dem Gerät und zählt in B's Frage beim Abmelden mit („1 Training ungespeichert“). So ist es heute; bleibt so.

## Sequencing
Nach ath-dc3 (gleiches Testskript), vor ath-qlq im Frontend (`AbsageZeile`, `BodyMetricsForm`). backend → frontend → critical (Diff) → device → docs bei `/team:close-task`.

## Acceptance criteria
- [ ] Jede genannte Aktion lehnt ein anderes Konto ab, ohne etwas zu lesen oder zu schreiben.
- [ ] Auch ein erst nach dem Wechsel geöffnetes Blatt schreibt nichts in das andere Konto.
- [ ] Der Satz ist überall lesbar, Eingaben bleiben stehen.
- [ ] Betreuer tragen weiter für andere ein wie vorher.
- [ ] `check.mjs`, `tsc`, `next build` grün.

## Gate A decisions
- HG 29.12.2026, Dialog: ath-0qsa „In den Sprint, gleich nach ath-0ntu (Recommended)“; ath-i01o „Zusammen mit ath-0qsa (Recommended)“.
- HG 29.12.2026, Dialog „Gate A für ath-0ntu freigeben?“: „Freigeben (Recommended)“.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs` und `next build`, dazu die Prüfungen im Plan.
