# Implementation Plan — ath-pz7.7

## Task
Jede Einheit in Vorlage und Spielerplan bekommt ein Zeichen: Die App schlägt es aus den Übungen vor, der Trainer kann es ändern, und es wandert bei jedem Kopieren mit. Grundlage für Planungs-Hub, Vorlagen, Blockansicht, Einzelpläne, Übungen und Athleten-Startseite.

## Context
- HG 27.12.2026: Die App schlägt vor, der Trainer kann ändern, „nicht eindeutig = neutrales Zeichen“. HG 30.12.2026: Bau im Sprint sprint-3012 freigegeben.
- Zeichen: Unterkörper, Oberkörper, Ganzkörper, Schnellkraft, Sprint, Conditioning, Mobility; abgenommener Satz „bilder“ in `.lokal/aus-team-init/planungs-hub/seite/sym.js` (Haupt-Checkout, nicht in git).
- Regel des Entwurfs: `vorschlag` in `.lokal/aus-team-init/vorlagen/vor_kern.js:18`. Bei Gleichstand rät sie; HGs Satz vom 27.12. geht vor.
- Eine Zeile je Einheit gibt es auf beiden Seiten: `training_days` und `template_days` (unterschieden durch `unit_no`).
- Der Athlet kann private Vorlagen nicht lesen (0042): Das Zeichen muss an `training_days` stehen, nicht über `template_id`.
- `unit_label` ist die Warnung: auch eine Angabe je Einheit, geht aber auf den meisten Kopierwegen verloren.
- Alle Kopierwege sind TypeScript. Aus SQL liest nur `block_week_cells` (zuletzt 0163) die Einheiten für die Blockansicht.
- `exercises.category` trägt Kraft, Sprint, Conditioning, Sprung, Wurf, Warm-up; `body_region` nur upper, lower, other oder leer. Mobility und Ganzkörper je Übung gibt es nicht. Das Feld dafür kommt mit ath-pz7.11.
- Planprüfung critical 1 (30.12.2026, concerns, 14 Befunde): eingearbeitet.
- **ath-srtz** (a, Kopieren verliert Angaben der Übung) kommt **später** (HG 30.12.2026). Diese Aufgabe trägt nur die Wahl des Zeichens und ändert an den kopierten Angaben der Übung und an `unit_label` nichts.
- ath-6q1 (b) und die h-Befunde ath-cbe, ath-6j0, ath-4dy, ath-1p4, ath-6vc, ath-c64, ath-6q2 betreffen Rechte alter Aktionen, Sperren, Meldungen und Ladezeit: nicht mitgenommen.
- Migrationen dieses Sprints: **0173 und 0174 diese Aufgabe**, 0175 ath-pz7.12, 0176 ath-3ir3.
- Ledger: N 141/60 · G 94/15. Von HG am 30.12.2026 bis nach Welle 1 verschoben (ath-9b1).
- GitHub-Tests ruhen bis Januar 2027; bis dahin zählen lokale Prüfungen (HG 30.12.2026).

## Overall goal
Dieselbe Einheit zeigt überall dasselbe Zeichen, und ein gewähltes Zeichen geht nirgends verloren. Die Seiten danach fragen nur noch `lib/`.

## Agent tasks
### Storage
- Migration 0173, im großen Update **vor** dem Code: je eine Spalte für das **gewählte** Zeichen an `training_days` und `template_days`, leer erlaubt, nur die sieben Werte und „neutral“. Leer heißt „Vorschlag der App“.
- Migration 0174, **nach** dem Code und direkt nach 0163: `block_week_cells` liefert zusätzlich die Wahl und **Rohdaten** zu den Übungen, bevorzugt die Kennungen der Übungen ohne Warm-up. SQL ordnet keine Art zu; das tut nur `lib/`. Vorprüfung auf den Rumpf von 0163, Selbstprüfung der alten Spalten, Rechte wie nach 0163.
- Je Migration ein Rückweg (0174 vor 0163 zurück; der Rückweg von 0173 löscht jede Wahl, das steht im Fahrplan), Zählabfrage ohne Platzhalter: Kraftübungen je `body_region`, leere eingeschlossen.
- Lebendprobe: Der Athlet liest das Zeichen seines Plans und kann es nicht setzen; ebenso wenig Physio, Trainer, anon, ein fremder Athletiktrainer und in einer Vereinsvorlage jeder außer Besitzer und Admin.
### Backend
- Neues Modul in `lib/` mit zwei reinen Regeln: Art einer Übung (die einzige Stelle, die ath-pz7.11 später ändert) und Zeichen einer Einheit.
- Art einer Übung: Kraft mit `upper` → Oberkörper, mit `lower` → Unterkörper, mit `other` oder leer → unbekannte Kraft; Sprint → Sprint; Conditioning → Conditioning; Sprung und Wurf → Schnellkraft; Warm-up (Kategorie oder `is_warmup`) zählt nicht; nicht lesbare Übung → unbekannt, nie „Kraft“.
- Zeichen: gewählt geht vor. Sonst Vorschlag mit den Schwellen des Entwurfs. Neutral, wenn keine Übung zählt, wenn zwei Nicht-Kraft-Arten gleich stark vorn liegen, wenn Kraft gleich stark ist wie die stärkste Nicht-Kraft-Art, oder wenn die Unbekannten das Ergebnis kippen könnten (über jede mögliche Verteilung gerechnet).
- Erwartungen für den Test: Sprint+Conditioning → neutral; Unterkörper+Sprint → neutral; Unter+Ober → Ganzkörper; Unter, Unter, Ober → Ganzkörper; dreimal Unter, einmal Ober → Unterkörper; Unter + eine unbekannte Kraft → neutral; nur Warm-up → neutral.
- Fehlen die Daten (Funktion noch alt, Lesefehler), ist das Zeichen `null` und wird als „kein Zeichen“ gezeigt, nie als neutral.
- Je Leser ein Lader in `lib/`: Startseite nur die angezeigte Woche, Hub und Vorlagenliste mit Zeilenriegel; Runden gegen `scripts/ladezeit/budget.json`.
- Der Vorschlag wird beim Lesen gerechnet und nie gespeichert. So veraltet er nicht, wenn sich Übungen ändern.
- Alle 14 Kopierwege tragen die Wahl: `applyTemplateToDayId` (Vorlage laden, Wochenvorlage laden, auf Athleten anwenden), `applyDayTemplateForRoster`, `vorlageAnwenden`, `createPlansFromWeekTemplate`, `createPlansFromBlockTemplate`, `kopiereTage`, `copyBlockWeek`, `uebernehmenSchritte`, `ensureRollingWeeks`, `savePlanAsBlockTemplate`, `createDayTemplateFromPlanDay`, `copyTemplateDay`, `doCopyWeek`, `duplicateTemplate`.
- Kopieren überträgt die **Wahl**; ohne Wahl wird das Ziel wieder auf „Vorschlag“ gesetzt, damit kein altes Zeichen stehen bleibt. `clearDay`, `clearDayForRoster` und `clearCells` löschen die Wahl. Gesperrte Ziele, „nur Lücken füllen“ und ein fehlender Quelltag lassen das Ziel unberührt.
- Eine Einheit ohne Übungen zeigt nie ein gewähltes Zeichen, und dort lässt sich keins setzen.
- Zwei Aktionen zum Setzen und Zurücknehmen (Plan, Vorlage), im Plan mit `pruefePlanZugang`, in der Vorlage mit Prüfung des Besitzers; null geschriebene Zeilen sind eine Absage. `setTemplateUnitLabel` hat denselben Fehler und wird mitgenommen (S).
- Testskripte, Zeilen in `ARCHITEKTUR.md`.
### Frontend
- Zeichen als gemeinsame Komponente aus dem Satz „bilder“ (groß und klein), mit Namen für Vorleseprogramme.
- Auswahl der sieben, „Neutral“ und „Aus den Übungen vorschlagen“ als gemeinsame Komponente; eingebaut im heutigen Vorlagen- und Plan-Editor.
- Die neuen Seiten selbst sind nicht Teil dieser Aufgabe.
### Critical
Review depth: standard — neue Spalte auf Plänen und viele Kopierwege.
Look at:
- Kopierwege — vollständig, mechanisch gegen die Schreibstellen von `training_days` und `template_days` geprüft; auch `ensureRollingWeeks` beim Seitenaufruf.
- Vorschlag — nie geraten; leere und unbekannte `body_region`.
- `block_week_cells` — Rechte und bisherige Spalten unverändert, alle Leser nachgezogen.
- Setz-Aktionen — Rolle und Mannschaft.
### Device check
Lanes: web, Port 3107.
Start data: Demo-Mannschaft mit Athletiktrainer und einer eigenen Tagesvorlage mit Unterkörper-Übungen. Der Lead setzt deren `body_region`; die Demodaten lassen sie leer.
Steps (iPad quer):
  1. Vorlage öffnen → Zeichen Unterkörper, als Vorschlag erkennbar.
  2. Auf Sprint ändern, neu laden → Sprint steht noch da.
  3. „Aus den Übungen vorschlagen“ → wieder Unterkörper.
  4. Sprint wählen, Vorlage auf einen Spieler anwenden, dessen Plan öffnen → Sprint.
  5. Den Tag im Plan auf einen anderen kopieren → auch dort Sprint.
  6. Tag leeren → neutrales Zeichen.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/grosses-update.md` (0173: Reihenfolge, Zählabfrage, Rückweg), Skill `design-system` (Zeichen und Bedeutung).

## Controls per layer
- **Regel:** Testskript mit Gleichstand, nur Warm-up, unbekannter Art und kaputter Fassung.
- **Kopierwege:** Ein Scan liest jede Schreibstelle der zwei Tabellen und verlangt die Wahl oder einen Eintrag in einer benannten Ausnahmeliste; Selbsttest mit kaputter und heiler Fassung. Dazu ein Lauf je Weg gegen die lokale Datenbank.
- **Datenbank:** Lebendprobe je Rolle.
- **Bild:** nur device.

## Sequencing
storage → backend → frontend → critical (Diff) → device → docs. 0173 vor, 0174 nach dem Code.

## Acceptance criteria
- [ ] Ein gewähltes Zeichen übersteht jeden Kopierweg und ein Neuladen.
- [ ] Eine Einheit ohne Wahl setzt beim Kopieren auch das Ziel auf „Vorschlag“; eine geleerte hat keine Wahl; ein gesperrtes Ziel bleibt unverändert.
- [ ] Ohne Wahl folgt das Zeichen den Übungen; ist es nicht eindeutig, steht das neutrale.
- [ ] Der Athlet kann das Zeichen seiner Einheit lesen.
- [ ] Genau eine Stelle in `lib/` beantwortet „welches Zeichen“.

## Gate A decisions
1. ath-srtz vorher, zusammen oder später? HG: „Später“ (Empfehlung war: vorher).
2. Mobility bis ath-pz7.11 nur von Hand wählbar, Ganzkörper aus der Mischung. HG: ja.
3. Neutral ist ein durchgezogener Kreis, der gestrichelte bleibt für „leere Woche“. HG: ja.
Offen bei HG: Zählung der Kraftübungen je Körperregion (`hg/reporting/evidence/abfragen-sprint-3012/kraftuebungen-region.sql`). Sind viele leer, ath-pz7.11 vorziehen.
Gate A: von HG freigegeben am 30.12.2026 (Dialog).
