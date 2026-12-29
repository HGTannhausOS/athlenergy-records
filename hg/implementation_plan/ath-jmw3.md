# Implementation Plan — ath-jmw3

## Task
Auf einem geteilten Gerät wirkt ein Tipp auf der Zyklus-Seite für das gerade angemeldete Konto, nicht für das, dessen Seite offen ist: Freigeben, Entziehen und der VBG-Schalter treffen die andere Spielerin. Die Seite gibt künftig ihre Kontokennung mit, und die Aktion vergleicht sie mit der Sitzung.

## Context
- HG 29.12. (Gate B ath-e3y): als Nächstes, Plan vor dem Bau zeigen. Sprint `sprint-2912`, Spur A.
- Vorbild: `src/app/expired/actions.ts` (`kontoId` als erstes Argument, `ANDERES_KONTO`) und `components/cycle/FreigabenZuruecknehmen.tsx` (Kontowechsel beim Zeichnen erkannt, Meldung bleibt).
- `docs/fehlerarchiv.md`, letzte Zeile ath-e3y: „Eine Aktion handelt für das Konto der aktuellen Sitzung …“. Hier dieselbe Form; Familie „Halb umgestellt“.
- `CycleAccessManager` hält `granted` in `useState(initial)` und folgt der Seite nicht. Nach einem `router.refresh()` stünden alte Schalter neben neuer Kennung: Der Vergleich ginge durch und der Fehler wäre wieder da.
- `CycleVbgConsent` folgt über `useFolgtProp`; bei gleichem Wert beider Konten ändert sich nichts Sichtbares. `CycleSettings` hält `use` und `type` in `useState`.
- `saveCycleSettings` (Verhütung) steht nicht im Bead, hat aber denselben Fehler in derselben Datei und auf derselben Seite. Mitnehmen: HG 29.12.
- `addCustomSymptom` und `saveTagescheckin` haben ihn auch, hängen aber an der Wellness-Seite (`MorgenCheck`). Eigener Befund, Klasse a: HG 29.12.
- `scripts/test-zyklus-zuruecknehmen-vorher.mjs` und `scripts/test-zuruecknehmen.mjs` (Teil H) rufen die Aktionen mit der alten Signatur.
- Ledger: N 102/60 · G 55/15. Ausnahme: Klasse a.
- **Hygiene:** ath-94j (h, S) nennt beide Dateien. Teil 1 (Protokollfehler wird ungefangen geworfen) eingefaltet. Teil 2 (doppelte Abfrage auf der Zyklus-Seite) nicht: ath-kks baut dieselbe Seite und dieselben Freigaben als Nächstes um.
- Eine falsche Verhütungsangabe bei B nimmt den Betreuern deren Ampel weg (`cycleFlagsServer.ts`, hormonell → `null`).
- Der Abmelde-Knopf in Tab 2 lädt Tab 1 über den Wächter sofort neu (`entwuerfe/Waechter.tsx`). Der Fehler zeigt sich nur, wenn die Sitzung anders endet oder ein Tab das Signal nicht bekommt (Safari im Hintergrund: ungemessen).
- `design-system` Zeile 131: Eine Freigabe wird nie optimistisch angezeigt. `CycleAccessManager` tut es heute.
- **Planprüfung critical 1 (concerns, 6 Befunde):** alle eingearbeitet, unten „c1-n“.
- Alles aus dem Quelltext gelesen, nicht in der App nachgestellt. Keine Migration.

## Overall goal
Kein Tipp auf der Zyklus-Seite liest oder ändert Daten eines anderen Kontos als dessen, dessen Seite offen ist. Die Spielerin erfährt, warum nichts passiert ist.

## Agent tasks
### Frontend
- `src/app/training/zyklus/page.tsx`: `profile.id` als `kontoId` an `CycleAccessManager`, `CycleVbgConsent`, `CycleSettings`.
- Die drei Bauteile geben `kontoId` an ihre Aktion. Es gilt der Wert, für den die Seite beim Tippen gelesen hat.
- Ändert sich `kontoId` (Neuladen, `revalidatePath`), beginnen Schalter, Plakette, Auswahl **und `open` in `CycleSettings`** neu aus den Props (c1-2). Sonst stünde bei B „Kontrazeptiva: Nein“, obwohl B nie etwas angegeben hat. Die Meldung bleibt stehen. Kein `key={kontoId}`, weil er die Meldung verwirft. Eine Antwort, die nach dem Wechsel eintrifft, ändert die Anzeige nicht.
- Nach der Absage liest die Seite neu (`router.refresh()`). Der Satz muss auch dann sichtbar bleiben, wenn B noch keine Verhütungsangabe hat und Freigaben und VBG deshalb verschwinden (c1-2): Die Meldung steht oberhalb der Bedingung `onboarded`.
- **Leere Antwort bestätigt nichts** (c1-1): In allen drei Bauteilen gilt nur `ok` mit Text als gespeichert, sonst „Ergebnis unbekannt“ und neu lesen, wie in `FreigabenZuruecknehmen.tsx`. Der Hook selbst bleibt unverändert, das ist ath-qlq.
- `CycleAccessManager` wird **nicht optimistisch** (c1-6): Der Schalter kippt erst nach der Bestätigung, bis dahin Wartezustand am Knopf. Ein Wurf (kein Netz) lässt ihn stehen und gibt ihn wieder frei. `useActionResult` benutzen, nicht nachbauen.
- Aussehen sonst unverändert.
### Backend
- `src/app/training/zyklus/actions.ts`: `setCycleAccess(kontoId, …)`, `setVbgExportConsent(kontoId, on)`, `saveCycleSettings(kontoId, …)`. `me = await requireUser()` bleibt die eine Quelle der Sitzung; seine Umleitungen schreiben nichts (c1-4). Direkt danach `kontoId` gegen `me.id`, vor der Prüfung auf Rolle und Geschlecht und vor jeder Zyklustabelle. Fehlt der Wert oder ist er kein String: Absage. Er ist nie Quelle der Kennung.
- Der Vergleich steht einmal in `lib/` (rein, mit Satz ohne „zurückgenommen“, der für Freigeben und Entziehen stimmt); `src/app/expired/actions.ts` ruft dieselbe Regel und behält seinen Satz.
- ath-94j Teil 1: Freigabe oder Entzug gespeichert, Protokoll gescheitert → Erfolg mit Hinweis wie `mitProtokollHinweis`, kein Wurf, nie „Nicht gespeichert“.
- Tests: neue Signatur in den zwei vorhandenen Skripten. Die Erwartung „Protokoll scheitert: die Aktion wirft“ ändert sich bewusst; der Bericht nennt jede geänderte Erwartung.
- Neu, je Aktion: fremde Kennung, fehlende Kennung, richtige Kennung. Bei Absage null Zugriffe auf Zyklustabellen (das Profil in `requireUser` ist ersetzt und zählt nicht). Kaputte Fassungen **je Aufrufstelle** (zwei in `expired`, drei in `zyklus`, c1-5): Regel nicht gerufen, nach dem ersten Schreiben gerufen, Kennung aus der Eingabe benutzt. In der Regel selbst: locker, fehlender Wert passt, verkehrt.
- Die Gegenproben G17 bis G23 in `test-zuruecknehmen.mjs` ersetzen die alte Zeile wörtlich: umschreiben, ohne eine Zusage zu verlieren. `test-zugang-gesperrt.mjs` (kein Wächter, keine Umleitung) um das neue Modul erweitern, mit kaputter Fassung.
- `ARCHITEKTUR.md`-Zeile für das neue Modul vorschlagen (docs trägt ein).
### Storage
not needed for this task
### Critical
Review depth: deep — Einwilligungen nach Art. 9, Handeln für ein Konto.
Look at:
- `zyklus/actions.ts` — der Vergleich steht vor jedem Zugriff; die Kennung zum Schreiben kommt nur aus der Sitzung.
- alle exportierten Aktionen der Datei — jede vergleicht oder ist als offener Befund benannt.
- `CycleAccessManager`, `CycleVbgConsent`, `CycleSettings` — nach einem Kontowechsel steht nie alter Stand neben neuer Kennung; eine Absage kippt keinen Schalter.
- `expired/actions.ts` — Verhalten und Sätze unverändert.
- Protokollfehler — Teilerfolg wird als solcher gemeldet.
- Tests — jede neue Prüfung kann rot werden.
### Device check
Lanes: web, Port 3111.
Start data: drei Demo-Athletinnen derselben Mannschaft, nur für diese Aufgabe: A mit Verhütungsangabe und einer Freigabe, B mit Verhütungsangabe ohne Freigabe, C ohne Verhütungsangabe. Der Lead liest danach den Stand aller drei in der lokalen Datenbank.
Gegenprobe zuerst: Schritte 1 bis 3 auf `entwicklung` vor dem Fix müssen den Fehler zeigen, sonst beweist der Durchgang nichts (c1-3).
Steps (web, iPhone-Ansicht):
  1. Als A anmelden, `/training/zyklus` öffnen → A's Schalter, einer an.
  2. A's Sitzung **ohne den Abmelde-Knopf** beenden: die Anmelde-Cookies des Browserkontexts löschen (nach Namen, nie Werte lesen). Zweiter Tab: als B anmelden → Startseite von B.
  3. Zurück im ersten Tab ohne Neuladen eine Freigabe antippen → Satz „anderes Konto“, danach B's Schalter, alle aus, Satz bleibt stehen.
  4. Schritte 1 bis 3 mit Entziehen, VBG-Schalter und Verhütung → jedes Mal der Satz, nie „Gespeichert“.
  5. Schritte 1 bis 3 mit C statt B → der Satz ist lesbar, die Verhütungsfrage steht offen da, nirgends „Nein“.
  6. Als A angemeldet, Cookies löschen, ohne neue Anmeldung einen Schalter antippen → er kippt nicht, es steht nie „Freigegeben“ da.
  7. Als B eine Freigabe setzen und wieder entziehen → beides wirkt wie heute.
### Documentation
`ARCHITEKTUR.md` (Abschnitt Zyklus: Vergleich des Kontos), `docs/aenderungen.md`, `docs/fehlerarchiv.md` (Zeile ath-jmw3, vorhandenes Muster), `docs/grosses-update.md` (nur Code, keine Migration).

## Controls per layer
- **Regel (lib):** Test fängt lose Vergleiche (leer, undefined, anderer Typ).
- **Server-Aktion:** Test mit Attrappe fängt fehlenden oder zu späten Vergleich. Er sieht nicht, ob Next die Cookies der neuen Sitzung mitschickt: das misst device.
- **Oberfläche:** device fängt alten Stand neben neuer Kennung. Kein JSX-Test möglich; critical liest den Wechsel.
- **Datenbank:** Der Lead liest nach Schritt 3 und 4 den Stand von A und B.
- **Offen:** Wellness-Seite (eigener Befund).

## Sequencing
backend → frontend → critical (Diff) → device → docs bei `/team:close-task`. ath-l31 startet erst nach dem Merge (gemeinsam: `expired/actions.ts`).

## Acceptance criteria
- [ ] Mit fremder Kontokennung ändert keine der drei Aktionen eine Zeile, bei keinem der beiden Konten (Test und Browser).
- [ ] Die Seite sagt es in einem Satz und zeigt danach den Stand des angemeldeten Kontos.
- [ ] Mit richtigem Konto wirken Freigeben, Entziehen, VBG und Verhütung wie vorher.
- [ ] Ein fehlender Protokolleintrag wird gemeldet statt geworfen.
- [ ] `node scripts/check.mjs`, `npx tsc --noEmit`, `npx next build` grün.

## Gate A decisions
- HG 29.12.2026, Dialog „Gate A für ath-jmw3, ath-6h2 und ath-9t7 freigeben?“: „Alle drei freigeben (Recommended)“, samt den sichtbaren Änderungen.
- Verhütungsangabe: „Ja, mitnehmen (Recommended)“ statt „Nein, eigene Aufgabe“.
- HG 29.12.2026, Dialog Befunde: „Alles so übernehmen (Recommended)“. Der Wellness-Fehler ist festgehalten, nicht eingeplant; ath-94j wird nach dieser Aufgabe auf Teil 2 verkleinert.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs` und `next build`, dazu die Prüfungen im Plan.

