# Implementation Plan — ath-0ntu

## Task
Meldet sich im selben Browser ein anderes Konto an, schreibt ein alter Tab Training, Belastung, Körpermaße, Schmerzmeldung und Weiteres in das falsche Konto. Künftig lehnt jede Aktion der Athleten-Seiten das ab, wie auf der Zyklus-Seite (ath-jmw3) und im Morgen-Check (ath-za8o).

## Context
- HG 29.12. (Dialog): „In den Sprint, nach ath-za8o“, eigener Gate A.
- Die Regel gibt es: `kontoDerSeitePasst` und `ANDERES_KONTO_SATZ` in `src/lib/auth/kontoDerSeite.ts`. Keine neue Regel.
- Aktionen, die das Konto nur aus der Sitzung nehmen (gelesen an 3d33d0f):
  - `training/acwr/actions.ts`: acht, von `saveAcwrRpe` bis `spielUndLaeufeZuruecknehmen`.
  - `training/actions.ts`: `saveDayLogs`, `setWarmupDone`, `setExerciseSelection`, `saveExerciseSetting`, `setAbsage`.
  - `training/profil/actions.ts`: `saveBodyMetrics` (Formular mit `useFormState`).
  - `training/freunde/actions.ts`: Anfrage, Annehmen, Entfernen.
  - Nicht im Befund genannt: `savePainReport`, `checkRehabToday` (`akte/actions.ts`), `bookSlot` (`physio/termine/actions.ts`) und die Route `/training/beginn`.
- Einige prüfen die Zeile gegen das Konto (Warm-up, Annehmen, Schmerz, Reha). Sie schreiben nicht falsch, antworten aber mit einem irreführenden Satz. Sie bekommen denselben Vergleich, damit es eine Antwort gibt.
- `setWarmupDone` und `saveExerciseSetting` dienen auch Betreuern (mit Zielperson). Für diesen Weg gilt der Vergleich nicht; dort prüfen Rolle und Mannschaft.
- Die Trainingsseite behält die Eingaben nach einer Absage; der Entwurf liegt auf dem Gerät. Nach einer Absage wird nicht neu gezeichnet (ath-9bs).
- Akte und Physio-Seiten der Betreuer nehmen ebenfalls die Sitzung, schreiben aber auf eine genannte Person. Nicht Teil der Aufgabe.
- Keine Migration. Ausnahme vom Ledger: Klasse a.

## Overall goal
Kein Tipp in einem alten Tab ändert die Daten eines anderen Athleten.

## Agent tasks
### Backend
- Alle genannten Aktionen und die Route bekommen die Kennung der Seite und vergleichen sie direkt nach der Anmeldung, vor Rolle, Schalter und jedem Lesen. Geschrieben wird weiter nur mit der Kennung der Sitzung.
- `saveDayLogs`: Absage vor dem Datumsanspruch, ohne Neuzeichnen.
- Aktionen für beide Rollen: Die Zielperson entscheidet über den Weg; ohne Zielperson gilt der Vergleich. Kein Weg, ihn durch eine leere Zielperson zu umgehen.
- Route `/training/beginn`: bei anderem Konto eine eigene, stille Absage; die Warteschlange im Browser verwirft die Meldung, statt sie zu wiederholen.
- `scripts/test-konto-der-seite.mjs`: jede Aktion mit den vorhandenen Fällen (richtig, anders, leer, fehlend; beide Konten unverändert) und den kaputten Fassungen. Dazu eine Prüfung, die rot wird, wenn eine neue Aktion unter `src/app/training` ohne Vergleich dazukommt.
- Vorher mechanisch suchen, wer die Aktionen ruft und welche Schreibwege der Athleten hier fehlen.
### Frontend
- Die Seiten geben die Kennung mit, für die sie gelesen haben, bis zu jedem Aufruf. Nie aus dem Browser neu bestimmt.
- Nach der Absage steht der Satz da, wo heute Fehler stehen. Eingaben bleiben. Ohne anderes Konto sieht alles aus wie vorher.
- `AbsageZeile`, `Start`: Der umgeschaltete Zustand geht zurück und der Satz ist zu lesen.
- Seiten beginnen bei anderem Konto neu (`key`), wo sonst Eingaben des alten Kontos stehen blieben; nie so, dass die Absage verschwindet.
### Storage
not needed for this task
### Critical
Review depth: standard — ein Muster, viele Stellen.
Look at:
- Vollständigkeit — jeder Schreibweg eines Athleten vergleicht, auch Routen und Formulare.
- Betreuerweg — unverändert, nicht als Umgehung nutzbar.
- Trainingsseite — Entwurf, Datumsregel und Warteschlange nach einer Absage.
- Seiten — die Kennung kommt aus dem Lesen der Seite.
### Device check
Lanes: web, Port 3116.
Start data: zwei Demo-Athleten einer Mannschaft mit Training heute; der Lead zählt die Tabellen vorher und nachher.
Steps (Handy; Tab 1 als A, Tab 2 wechselt auf B):
  1. Training: Satz eintragen, speichern → Absage, Eingabe steht noch, nichts bei B.
  2. Belastung eintragen → Absage.
  3. Startseite: Mannschaftstraining absagen → Absage lesbar, Zustand unverändert.
  4. Körpermaße speichern → Absage.
  5. Freundschaftsanfrage senden → Absage.
  6. Tab 1 neu laden → Seite von B, nichts von A.
  7. Als A angemeldet: Training und Belastung speichern → geht durch wie vorher.
  8. Gegenprobe am alten Stand mit Schritt 2 → Eintrag landet bei B.
### Documentation
`ARCHITEKTUR.md` (Zeile `kontoDerSeite`), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Aktionen und Route:** Der Test fängt fehlenden oder zu späten Vergleich.
- **Seiten:** Welche Kennung die Seite mitgibt, sehen `tsc` (Pflichtfeld), critical und device.
- **Browser:** Safari und ein echtes iPhone bleiben ungeprüft, wenn keins dabei ist.

## Sequencing
Nach dem Merge von ath-za8o. backend → frontend → critical (Diff) → device → docs bei `/team:close-task`. Nicht gleichzeitig mit ath-dc3 oder ath-qlq in denselben Dateien.

## Acceptance criteria
- [ ] Jede Aktion der Athleten-Seiten lehnt ein anderes Konto ab, ohne etwas zu lesen oder zu schreiben.
- [ ] Der Satz ist überall lesbar, Eingaben bleiben stehen.
- [ ] Betreuer tragen weiter für andere ein wie vorher.
- [ ] `check.mjs`, `tsc`, `next build` grün.
