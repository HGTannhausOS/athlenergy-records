# Implementation Plan — ath-yjo.3

## Task
`scripts/test-migrations.mjs` erkennt drei Fehler, die es heute durchlässt: eine Funktion ohne eigene Rechteprüfung, wenn der Prüfname nur in ihrer Nähe steht; eine Hilfsfunktion ohne festen `search_path`; ein verlorenes Ausführrecht. Folds: ath-uca, ath-8ue (beide h, Size S).

## Context
- **HG 28.12.2026 (Dialog):** Gruppe „Rechte (Recommended)“. Abgeteilt von ath-yjo.2 nach der Planprüfung (`evidence/ath-yjo.2/planpruefung-1.md`, critical, deep); deren Befunde zu diesem Teil sind hier eingearbeitet. **Gate A: vom Lead freigegeben am 28.12.2026 nach HGs Nachtlauf-Antwort.**
- **Gezählt von critical** über 161 Migrationen (`evidence/ath-yjo.2/analyse-funktionen.mjs`): 80 Funktionsanlagen, 58 `security definer`, keine Überladung, keine markierten Dollar-Zitate.
- **Heute:** Der geprüfte Block reicht bis zur nächsten `create or replace function`. Kommentare zählen mit. `create function` ohne „or replace“ (0127:80, `block_week_cells`) wird in Abschnitt 2/3 nicht geprüft. Namen mit `can_`, `is_`, `coaches_` werden ganz übersprungen. `grant execute` gilt, wenn es irgendwo steht, auch im Kommentar oder vor einem `drop function`.
- **Was mit der richtigen Rumpfgrenze rot wird:** nur 0138 `lesbare_plaene` (prüft über `lesbare_spieler()`, das die Namensliste nicht kennt). Mit der Liste statt des Musters: `is_admin`, `is_strict_admin`, `is_trainer`, `is_athletic_trainer`, `can_plan_team`.
- Zweig: steht auf ath-pow. Keine Migration, keine Datenbank, kein Text der App.

## Agent tasks
### Storage
1. Abschnitt 2/3 als prüfbare Funktion wie `pruefeAnon` und `pruefeNotNull`, mit Selbsttest bei jedem Lauf.
2. Vor jeder Prüfung Kommentare entfernen (`nurCode`); Funktionsanlage mit und ohne „or replace“, jede Schreibweise und jeder Leerraum, mit und ohne Schema `public`, wie Abschnitt 5. Dollar-Zitate mit Marke (`$fn$`) lesen können.
3. **Rumpf** endet am schließenden Dollar-Zitat. Klauseln (`security definer`, `set search_path`) zählen aus dem Kopf und, falls vorhanden, hinter dem Rumpf bis zum Semikolon, nie aus einer anderen Anweisung.
4. **Hilfsfunktionen:** Liste mit genau den fünf Namen und je einem Grund. Befreit wird nur die Rechteprüfung, nie der feste `search_path`. `lesbare_plaene`: `lesbare_spieler` und `betreute_spieler` als Prüfnamen aufnehmen, wenn sie selbst belegt prüfen, sonst Eintrag mit Grund.
5. **Ausführrecht** für Funktionen, die die App ruft: Schlüssel ist Name und Argumenttypen. Verloren geht es durch `drop function` und durch `revoke … from authenticated|public`; danach muss ein `grant` stehen (gleiche oder spätere Datei). `create or replace` mit gleicher Argumentliste behält es. Abschnitt 5 bleibt unverändert.
6. Kopf „WAS SIE NICHT SIEHT“: eine fehlende Rollen- oder Mannschaftsbedingung in einer Hilfsfunktion (genau der Fehler von ath-72i; dafür steht `angriffe.mjs`); ein geleerter Rumpf unter einem Namen der Liste; Rechte aus dynamischem SQL (0155) und die Reihenfolge auf der echten Datenbank; Funktionen, die nur Regeln rufen, vor 0156.
7. Selbsttestfälle, je mit der Meldung, die kommen muss: Prüfname nur hinter dem Rumpf; nur im Kommentar; `create function` ohne „or replace“ ohne `search_path`; neues `can_x` mit `select true`; Hilfsfunktion der Liste ohne `search_path`; `drop` nach `grant`; `grant` nur im Kommentar; andere Argumentliste ohne `grant`; `revoke` nach `grant`; heile Fassungen still.
8. Mutanten an einer Kopie der echten Migrationen: `grant`-Zeile 0157:208 entfernt → rot mit `block_week_cells`; `search_path` aus `coaches_team` (0015) entfernt → rot; Prüfaufruf aus einer `security definer`-Funktion entfernt, deren Prüfname auch hinter dem Rumpf steht → rot.
### Critical
Review depth: standard. Look at: jede der drei Klassen geschlossen oder welche Achsen offen; keine Prüfung schwächer als vorher (alte Fassung und neue Fassung gegen dieselben kaputten Dateien); jede Ausnahme mit belegtem Grund.
### Frontend / Backend
not needed for this task
### Update-docs
`docs/aenderungen.md` (eine Zeile, nicht sichtbar), `docs/fehlerarchiv.md` nur, wenn eine alte Datei dadurch auffiel.

## Acceptance criteria
- [ ] Alle neun Fehlerformen rot mit der gemeinten Meldung, echte Migrationen grün.
- [ ] Alte Migrationen unverändert.
- [ ] `tsc`, alle Testskripte und `next build` grün.
