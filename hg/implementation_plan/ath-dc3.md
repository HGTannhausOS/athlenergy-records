# Implementation Plan — ath-dc3

## Task
Vergisst eine Athletin mitten in der Blutung einen Tag, zählt die App danach einen neuen Zyklus und färbt die Ampel rot. Sie soll vergessene Tage nachtragen und frühere Einträge sehen können.

## Context
- HG 29.12.: „Athletin darf vergessene Tage nachtragen und frühere Einträge sehen“, statt kurze Lücken still zu überbrücken. Sprint `sprint-2912`, Spur C.
- `deriveCycleStarts` (`src/lib/cycleFlags.ts`): jeder Blutungstag ohne Blutung am Vortag ist ein Zyklusstart. Unter 21 Tagen färbt `evalCycleLength` rot. Die Regel kann „keine Blutung“ nicht von „nichts eingetragen“ unterscheiden.
- **Eine alte Lücke wirkt lange nach:** Regel 2 nimmt alle Zykluslängen. Mit [3, 25, 28] ist die Ampel rot, obwohl der jüngste Zyklus 28 Tage hat (gerechnet). Das sind 53 Tage nach der Lücke.
- `saveTagescheckin` schreibt immer für heute. Einen anderen Schreibweg für `cycle_checkins` gibt es in der App nicht.
- `ladeZyklusCheckin` (`wellness/daten.ts`) verwirft jeden Lesefehler. Scheitert das Lesen, öffnet das Formular leer, und Speichern **löscht** die gespeicherten Symptome und Mengen. Das ist heute im Morgen-Check erreichbar (Klasse a) und wird hier mit behoben, weil diese Aufgabe denselben Lader für frühere Tage benutzt.
- Leser der Blutungstage: Zyklus-Seite, Akte, Briefing, Hub-Ampel (`freigegebeneAmpeln`), VBG-Export, Auswertungen (`cyclePhaseInsights`, `cycleWellness`). Alle lesen direkt und ohne Zwischenspeicher, ein Nachtrag erreicht sie. Ausnahme ath-cqk6: Die Hub-Ampel schneidet über 1 000 Zeilen still ab; eigener Befund.
- Eine Zeile je Spielerin und Tag, eigene Zeilen darf sie schreiben (0085). Keine Migration.
- **Baut auf ath-za8o auf:** dieselbe Datei `tages-actions.ts` und die Kennung der Seite.
- Die Zyklus-Seite wird mit ath-pz7.35 (Jahresringe) neu gestaltet; HG will Design-Umsetzung später. Darum eine schlichte Liste aus vorhandenen Bauteilen. Aktion und Regeln bleiben für das neue Design.
- Ledger: N 113/60 · G 66/15 (gezählt aus den angelegten Befunden, beim Bau neu messen). Ausnahme: Klasse a.
- **Planprüfung critical 1 (concerns, 13 Befunde):** eingearbeitet, unten „c1-n“.

## Overall goal
Entsteht eine rote Ampel nur aus einem fehlenden Eintrag, sieht die Athletin das und kann es beheben.

## Agent tasks
### Frontend
- Zyklus-Seite, neuer Abschnitt „Deine Einträge“: die Tage des Zeitraums, neueste zuerst, je Tag „Blutung“, „keine Blutung“ oder „kein Eintrag“. Zuerst 14 Tage, der Rest auf Tippen. Heute führt zum Morgen-Check.
- Tippen auf einen Tag öffnet `CycleFields` mit seinem gespeicherten Stand, als neue Instanz je Tag (`key` aus Konto und Datum, c1-7). Speichern schreibt nur diesen Tag.
- Hinweis über der Liste aus der Regel des Backends: „Hast du am 12.12. geblutet? Ohne Eintrag zählt die App ab dem 13.12. einen neuen Zyklus.“ Mehrere Tage als Zeitraum. Nicht bei hormoneller Verhütung, dort bewertet die App nichts (c1-8).
- Lesefehler: ein Satz statt leerer Felder, auch im Morgen-Check (`daten.ts` gibt Fehler zurück, c1-3).
- `revalidatePath("/training/zyklus")` prüfen; Meldungen über `ZyklusAktionen`. Skills `design-system`, `ladezeit`.
### Backend
- Eine Konstante `NACHTRAG_TAGE` = 120 in `lib/` für Liste, Aktion und Regel (c1-5). Erlaubt ist gestern bis heute − `NACHTRAG_TAGE`, nach Berliner Tag und `lib/kalender.istKalenderdatum`.
- `saveZyklusTag(kontoId, datum, zyklus)` in `tages-actions.ts`: Konto-Vergleich vor jedem Zugriff, dann dieselbe Sperre wie der Morgen-Check, weiblich, eingerichtet, Datum. „Weiblich“ und „eingerichtet“ je einmal in `lib/cycle`, von allen Aufrufern gerufen (c1-6). Ein Lesefehler heißt nie „nicht eingerichtet“.
- Aus `saveTagescheckin` herausziehen, als **zwei** Teile (c1-4): `pruefeZyklusTag` (rein, in `lib/`) und `schreibeZyklusTag` (nicht als Server-Aktion exportiert). Alle Prüfungen bleiben vor dem ersten Schreiben.
- **Vorher**, eigener Commit: Test, der `saveTagescheckin` festhält: Meldungen und ihre Reihenfolge, kein Schreiben bei ungültigem Zyklusteil, Berliner Tag um 22:30 und 23:30 UTC, ohne Zyklusteil, ohne Blutung mit Mengen, zweites Speichern ersetzt, Teilprotokoll, `revalidatePath`. Der Umbau ändert diesen Test nicht.
- Lücken-Regel in `lib/` (c1-1, c1-2): Zu jedem Zyklusstart mit weniger als 21 Tagen Abstand zum vorigen: Nur wenn **jeder** Tag seit dem letzten Blutungstag ohne Eintrag ist, und es höchstens 7 sind (`MAX_BLUTUNGSTAGE`), werden genau diese Tage genannt. Starts aus der ganzen Vorgeschichte wie die Ampel, nie nur aus dem Zeitraum. Genannt werden nur Tage, die die Aktion annimmt. Die 21 kommt aus einer Konstante mit `evalCycleLength`.
- Lader für den Zeitraum in `lib/`, im vorhandenen `Promise.all`, mit Riegel; Symptome und Mengen über `selectIn`. Umrechnung der Formularwerte für die Aktion als eine Funktion, auch vom Morgen-Check gerufen.
- `deriveCycleStarts` und die Ampel bleiben unverändert.
### Storage
not needed for this task
### Critical
Review depth: standard — Gesundheitsdaten der eigenen Person, neue Aktion.
Look at:
- `saveZyklusTag` — Konto, Sperre, Datum an beiden Rändern; kein Weg in fremde Tage.
- `git diff` des Festhalte-Tests über den Umbau — leer.
- Bearbeiten — kein Lesefehler führt dazu, dass Speichern etwas löscht, auch im Morgen-Check.
- Lücken-Regel — der Satz stimmt in jedem Fall; echte kurze Zyklen bleiben rot und bekommen keinen Hinweis.
- Liste — „kein Eintrag“ nur, wenn wirklich keiner da ist.
### Device check
Lanes: web, Port 3117.
Start data: Demo-Athletin mit zwei Zyklen, in der letzten Blutung fehlt ein Tag; Freigabe an den Physio.
Steps:
  1. iPhone-Ansicht, Zyklus-Seite → Ampel rot, Hinweis nennt den Tag, Liste zeigt „kein Eintrag“.
  2. Tag antippen, Blutung mit Menge und Symptom eintragen, speichern → Ampel nicht mehr rot, Hinweis weg.
  3. Denselben Tag wieder öffnen → alles steht da; Notiz ändern, speichern → Symptome und Menge bleiben.
  4. Direkt danach einen anderen Tag öffnen → keine Werte des vorigen Tages.
  5. iPad quer, Physio, Akte → derselbe Tag mit Blutung, Ampel nicht mehr rot.
### Documentation
`ARCHITEKTUR.md` (auch die Notiz, dass Einträge nur im Morgen-Check liegen), `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/datenschutz/gesundheitsdaten.md`, `docs/grosses-update.md` (nur Code).

## Controls per layer
- **Aktion:** Test mit kaputten Fassungen: Vergleich fehlt oder erst nach dem Lesen der Einrichtung, Grenze an beiden Rändern um einen Tag falsch, Tag aus der UTC-Uhr.
- **Morgen-Check:** Der Festhalte-Test fängt geändertes Verhalten; kaputte Fassung „Zyklusprüfung nach dem Schreiben der Wellness“.
- **Lücken-Regel:** kaputte Fassungen: jeder Tag ohne Eintrag zwischen zwei Starts, „keine Blutung“ als Lücke, Starts nur aus dem Zeitraum, hormonell nicht ausgenommen.
- **Lader:** ein Fehler je Abfrage; kaputte Fassung „Fehler wird zu kein Eintrag“.
- **Oberfläche:** nur device. Den Neubeginn je Tag zeigt Schritt 4.
- **Offen (benannt):**
  - Trägt niemand nach, bleibt die Ampel rot, auch bei den Betreuern. Lücken vor dem Zeitraum lassen sich nicht mehr beheben.
  - Ein Nachtrag färbt die Ampel rückwirkend um; der alte Wert ist weg. Ein schon erzeugter VBG-Export bleibt, wie er war.

## Sequencing
Nach ath-za8o. backend (Festhalte-Test, Stopp, Commit, dann Umbau) → frontend → critical (Diff) → device → docs bei `/team:close-task`. Danach ath-kks.

## Acceptance criteria
- [ ] Ein vergessener Tag lässt sich nachtragen; danach zählt die App keinen neuen Zyklus.
- [ ] Die Athletin sieht die Einträge des Zeitraums und welche Tage fehlen.
- [ ] Der Hinweis nennt nur Tage, deren Nachtrag etwas ändern kann.
- [ ] Ein früherer Tag lässt sich ändern, ohne Angaben zu verlieren, auch nach einem Lesefehler.
- [ ] Heute, Zukunft und Tage vor dem Zeitraum lehnt die Aktion ab.
- [ ] Der Morgen-Check verhält sich wie vorher, außer dem Satz bei einem Lesefehler; `check.mjs`, `tsc`, `next build` grün.

## Gate A decisions
- HG 29.12.2026, Dialog Zeitraum: „120 Tage (Recommended)“ statt 60.
- HG 29.12.2026, Dialog Markierung „nachgetragen am …“ in der Akte: „Später, mit dem neuen Zyklus-Design (Recommended)“, bei ath-pz7.35 festgehalten.
- HG 29.12.2026, Dialog ath-cqk6: „In den Sprint (Recommended)“, eigene Aufgabe.
- HG 29.12.2026, Dialog „Gate A für ath-dc3 freigeben?“: „Freigeben (Recommended)“, mit schlichter Liste, Hinweis nur auf der Zyklus-Seite und höchstens 7 fehlenden Tagen.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs` und `next build`, dazu die Prüfungen im Plan.
