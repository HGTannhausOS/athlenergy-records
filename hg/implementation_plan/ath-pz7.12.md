# Implementation Plan — ath-pz7.12

## Task
Die Seite Gruppen (`/admin/groups`) nach dem abgenommenen Entwurf neu bauen: Tag wählen, Gruppen anlegen, Spieler antippen, Tag oder Woche zufällig verteilen, einen anderen Tag übernehmen, Rückgängig.

## Context
- HG 26.12.2026: Version A abgenommen; „Woche zufällig“ mischt jeden Tag einzeln. HG 30.12.2026: Bau im Sprint sprint-3012 freigegeben.
- Entwurf: `.lokal/aus-team-init/gruppen3` im Haupt-Checkout (`gru.src.js`, `neu.css`, `seite/a.html`), Fassung **a**. Nicht in git; die Pfade seiner Skripte zeigen auf ein altes Worktree.
- „Höchstens eine Gruppe je Spieler, Mannschaft und Tag“ erzwingt heute nur `setMembership` (`src/app/admin/groups/actions.ts`): erst löschen, dann einfügen, ohne Transaktion. Dazwischen ist der Spieler in keiner Gruppe.
- `gm_write` (0158) prüft die Mannschaft der Gruppe, nicht die des Spielers.
- Die Tabellen reichen ohne neue Spalten. Ganze Tage auf einmal zu schreiben braucht aber eine Transaktion, also eine SQL-Funktion.
- Leser von `training_groups`: Athleten-Startseite (`lib/training/startseite.tagesTermine`, Text fest „Mannschaftstraining“), Live, Briefing (nimmt den ersten Gruppennamen ohne Tag), Betreuer-Startseite (`ladeMannschaftstrainingHeute`: irgendeine Gruppe heute).
- Positionen: `lib/position.positionGroup` kennt auch „Sonstige“, der Entwurf nicht. Verletzt: `lib/acwr.istVerletzt`.
- Planprüfung critical 1 (30.12.2026, concerns, 11 Befunde): eingearbeitet. Die SQL-Funktion ist nötig, PostgREST hält keine Transaktion über mehrere Aufrufe.
- Die Absage des Athleten hängt an der Gruppe (`StartAnsicht.tsx:282`): Ohne Gruppe verschwindet der Knopf, eine eingetragene Absage bleibt aber stehen und zählt in Live.
- Einen Gruppenfilter in der Blockansicht gibt es im Code nicht; er gehört zu ath-pz7.8.
- Migrationen dieses Sprints: 0173 und 0174 ath-pz7.7, **0175 diese Aufgabe**, 0176 ath-3ir3.
- Befund in denselben Dateien: ath-1p4 (h, Löschen ohne Fehlermeldung; `deleteGroup` meldet 0 Zeilen schon). Beim Bau prüfen, ob für Gruppen etwas übrig ist.
- Ledger: N 141/60 · G 94/15. Von HG am 30.12.2026 bis nach Welle 1 verschoben (ath-9b1).
- GitHub-Tests ruhen bis Januar 2027; bis dahin zählen lokale Prüfungen (HG 30.12.2026).

## Overall goal
Der Trainer verteilt den Kader für einen Tag oder die Woche mit wenigen Tippern, und kein Spieler verschwindet dabei oder steht doppelt.

## Agent tasks
### Storage
- Migration 0175: eine Funktion, die für eine Mannschaft und die genannten Wochentage den **Sollstand** (Gruppen samt Mitgliedern) in einer Transaktion herstellt. Sie trägt Antippen, Zufall, Übernehmen, Löschen und Rückgängig.
- Sie sperrt je Mannschaft, **bevor** sie den Ist-Stand liest.
- Sie bekommt auch den Stand, den der Browser zuletzt kannte: Name, Uhrzeit, Dauer, Wochentag und Mitglieder der geschriebenen Tage, bei „Wie Montag“ auch den Quelltag. Weicht die Datenbank ab, schreibt sie nichts und meldet das.
- Abgleich und Ersetzen umfassen nur aktive Spieler dieser Mannschaft. Zeilen von Gewechselten und Inaktiven bleiben unberührt.
- Sie prüft selbst: `can_plan_team`, jede bestehende Gruppe gehört zu Mannschaft und Tag, jeder neu zugeteilte Spieler gehört zur Mannschaft, je Tag höchstens eine Gruppe. Dazu: Zugeteilte haben die Rolle Spieler; Wochentag 1 bis 7 und unter den genannten; keine doppelten Kennungen; Name nicht leer und begrenzt; Uhrzeit `HH:MM` oder leer.
- Neue Gruppen bringen ihre Kennung aus dem Browser mit. Eingefügt wird nur, wenn es sie nirgends gibt; gehört sie einer anderen Mannschaft, wird abgelehnt. Kein Upsert über `id`. So kommt eine gelöschte Gruppe mit Rückgängig unter derselben Kennung zurück.
- `gm_write` verlangt zusätzlich, dass der Spieler zur Mannschaft der Gruppe gehört.
- Aufruf mit der Sitzung des Nutzers, nicht mit dem Dienstzugang; Ausführrecht nur für `authenticated`. Rückweg. Zählabfrage ohne Platzhalter: Spieler mit zwei Gruppen am selben Tag, Mitglieder aus fremder Mannschaft, Inaktive und Nicht-Spieler, Gruppen ohne Wochentag.
- Lebendprobe lokal gegen alle Rollen, auch Trainer, Physio, Athlet, anon und Athletiktrainer einer fremden Mannschaft; jede Ablehnung einzeln. Als fester Abschnitt in `scripts/sicherheit/angriffe.mjs`.
### Backend
- `lib/`: Verteilregel rein und mit hereingereichtem Zufall. Je Position höchstens 1 Unterschied, gezählt über die neu Verteilten; Verletzte werden nicht zugeteilt und bleiben, wo sie sind; „Sonstige“ ist ein eigener Topf; Tage mit nur einer Gruppe bleiben unverändert.
- Dazu rein: „Wie Montag“ (eigene Kopie), nächster Gruppenname, Startzeit einer neuen Gruppe. Zeiten über `lib/live/schedule`, keine zweite Regel.
- Eine Server-Aktion, die den Sollstand über 0175 schreibt; Rolle und Mannschaft prüfen (`darfTeamPlanen`). Alte Aktionen ohne Aufrufer entfernen.
- Lader der Seite: nur aktive Spieler, mit Status; ein Lesefehler heißt „nicht geladen“, nicht „keine Gruppen“.
- Mannschaftswahl über `?team=` bleibt wie heute.
- Briefing: Gruppe von heute **in der jetzigen Mannschaft** statt der ersten gefundenen; keine heute = keine Angabe.
- Live: nur die Gruppen des heutigen Tages laden. Heute holt es alle Tage ohne Zeilenriegel; ab 143 Spielern an 7 Tagen schnitte die Grenze von 1 000 Zeilen still ab.
- Absage: Eine eingetragene Absage lässt sich zurücknehmen, auch wenn die Gruppe inzwischen weg ist. Ein Lesefehler der Gruppen heißt auf der Startseite nicht „kein Mannschaftstraining“.
- Athleten-Startseite: Jede Gruppe heißt weiter „Mannschaftstraining“, die Texte der Absage bleiben.
- Testskript und Zeile in `ARCHITEKTUR.md`.
### Frontend
- Skills `design-system`, `bewegung`, `ladezeit`. Kein neuer Entwurf: Fassung a ist abgenommen.
- `GroupsManager` ersetzen. Start am heutigen Tag statt immer am Montag.
- Was der Entwurf nicht zeigt, aber heute geht, bleibt möglich: Gruppe ohne Uhrzeit oder Dauer, freie Eingabe von Uhrzeit und Dauer (15 bis 480 Minuten), mehr als 6 Gruppen, langer Name, Spieler ohne Position.
- Entfällt mit dem Entwurf: die Wochenübersicht je Spieler, das Zuteilen inaktiver Spieler und die Rückfrage beim Löschen (dafür Rückgängig).
- Schnelles Tippen: Der bekannte Stand jedes Schreibens ist der Sollstand des vorigen, auch wenn der noch unterwegs ist. Solange etwas aussteht, setzt kein Neuladen die Anzeige zurück. Scheitert ein Schreiben, verfallen die folgenden: ein Satz, ein Sprung auf den gespeicherten Stand.
- Rückgängig schickt als bekannten Stand den, den der zurückgenommene Schritt selbst geschrieben hat. Übernimmt die Seite einen fremden Stand, wird der Verlauf geleert.
- Scheitert das Speichern, springt die Anzeige auf den gespeicherten Stand und sagt es.
- Handy und iPad hochkant sind nicht gestaltet: bedienbar ohne Überlauf, ohne eigenes neues Design.
### Critical
Review depth: standard — neue Schreibfunktion in der Datenbank, keine Gesundheitsdaten außer dem Status.
Look at:
- Funktion 0175 — keine fremde Gruppe, kein fremder Spieler, keine fremde Mannschaft; alles oder nichts.
- Abgleich mit dem bekannten Stand — zwei Trainer gleichzeitig überschreiben einander nie still.
- Verteilregel — niemand fällt heraus: „Sonstige“, Verletzte, ungleich vorverteilte Verletzte.
- Leser — Startseite, Live, Briefing, Betreuer-Startseite nach der Änderung mechanisch gesucht.
- Aufzählung im Bericht, was die alte Seite erlaubt hat und wo es geblieben ist.
### Device check
Lanes: web, Port 3112.
Start data: Demo-Mannschaft mit Athletiktrainer; ein verletzter und ein Spieler ohne Position; montags zwei Gruppen; dienstags die Demo-Gruppe „Mannschaft“ entfernt.
Steps (iPad quer, danach Desktop):
  1. Gruppen öffnen → der heutige Tag ist gewählt.
  2. Montag, Gruppe antippen, Spieler antippen → er steht in der Gruppe, die Zahl steigt um 1.
  3. Denselben Spieler für die andere Gruppe antippen → er wechselt, steht nur dort.
  4. „Montag zufällig“ → alle außer dem Verletzten sind verteilt, auch der Spieler ohne Position.
  5. „Rückgängig“ → der Stand vor Schritt 4.
  6. Dienstag, „Wie Montag“ → gleiche Gruppen und Spieler; eine Änderung dort lässt Montag unverändert.
  7. Neu laden → alles steht noch da.
  8. Zweiter Tab ändert, erster Tab tippt danach → Satz, die Änderung des zweiten Tabs bleibt; „Rückgängig“ im ersten Tab ändert daran nichts.
  9. Viermal zügig „später“, dann neu laden → die Zeit ist 60 Minuten später, kein Konfliktsatz.
  10. Gruppe umbenennen, löschen, zweimal „Rückgängig“ → Gruppe und Spieler mit altem Namen wieder da, auch nach Neuladen.
  11. Athlet sagt ab, Trainer löscht dessen Gruppe → der Athlet kann die Absage noch zurücknehmen.
  12. Zweite Mannschaft über die Leiste öffnen → deren Gruppen.
  13. Handy → kein waagerechter Überlauf, Zuteilen geht.
### Documentation
`ARCHITEKTUR.md` (Verteilregel, eine Gruppe je Tag), `docs/aenderungen.md`, `docs/grosses-update.md` (0175: Reihenfolge, Zählabfrage, Rückweg).

## Controls per layer
- **Datenbank:** Lebendprobe je Rolle fängt fehlende Rechteprüfung; ein Abbruch **mitten im Schreiben** (zwei Tage, die letzte Gruppe mit 500 Minuten verletzt 0097) fängt halbes Schreiben; zwei Sitzungen mit demselben bekannten Stand fangen eine fehlende Sperre. Je eine kaputte Fassung der Funktion wird rot.
- **Regel:** Testskript mit vielen Läufen und kaputter Fassung fängt verlorene Spieler und Schieflage je Position.
- **Aktion:** Test für falsche Rolle, fremde Mannschaft und veralteten Stand.
- **Bild:** nur device. Echtes iPad bleibt offen (ath-pz7.22).

## Sequencing
storage → backend → frontend → critical (Diff) → device → docs. Migration vor dem Code.

## Acceptance criteria
- [ ] Antippen, Zufall für Tag und Woche, Übernehmen und Rückgängig arbeiten wie im Entwurf und überstehen ein Neuladen.
- [ ] Nach jedem Schreiben steht kein Spieler an einem Tag in zwei Gruppen, und keiner geht durch einen Abbruch verloren.
- [ ] Zwei gleichzeitige Änderungen überschreiben einander nicht still.
- [ ] An Tagen mit mindestens zwei Gruppen lässt der Zufall niemanden aus außer Verletzten.
- [ ] Alles, was die alte Seite konnte, geht noch oder ist im Bericht mit Grund genannt.

## Gate A decisions
1. Was steht beim Athleten? HG: „Immer Mannschaftstraining“ (Empfehlung war: Name der Gruppe).
2. Die Wochenübersicht je Spieler entfällt. HG: ja.
Gate A: von HG freigegeben am 30.12.2026 (Dialog).
