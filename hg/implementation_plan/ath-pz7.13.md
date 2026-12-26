# Implementation Plan — ath-pz7.13

## Task
Der gemeinsame Unterbau lädt schneller, ohne sichtbare Änderung: Abfragen in den Layouts der Betreuerseiten laufen nebeneinander, das Profil wird je Seitenaufbau einmal geladen, die PDF-Bibliothek kommt erst beim Klick.

## Context
- Bead `ath-pz7.13`, von HG am 26.12.2026 beauftragt. Nicht Teil: einzelne Seiten. Sie werden nach den Design-Abnahmen neu gebaut.
- Skill `ladezeit` §1 (Runden), §3 (`React.cache()` für das, was Layout und Seite brauchen), §4 (`jspdf` hinter den Klick).
- `ARCHITEKTUR.md` Zeilen 24, 28, 29, 529, 530: `lib/auth`, `lib/hub`, `lib/rail`, Zählwerkzeug, Browser-Messung.
- `docs/fehlerarchiv.md` v1.99.0 und v2.0.0: Das Zählwerkzeug war mehrfach falsch, gefunden nur an einer bekannten Änderung. Familie „Prüfwerkzeug ohne Zähne".
- `node_modules/react` 18.3.1 kennt kein `cache`, nur das mit Next.js gelieferte React. In einem Modul, das ein Testskript kompiliert, scheitert `cache()` beim Laden. Darum nie in `lib/rail.ts` (kompiliert von `test-rail`, `test-navigation`).
- Kein Testskript kompiliert `lib/auth.ts` oder `lib/hub.ts`. Die Weiterleitungen des Zugangswächters haben heute keinen Test.
- `React.cache()` in Next 14.2.35 (von critical im Quelltext gelesen): merkt je Anfrage; in Server-Aktionen und Route-Handlern gar nicht; ein geworfenes `redirect` wirft auch beim zweiten Aufruf.
- Vorbild für die PDF: `src/components/analytics/ReportPdfButton.tsx` lädt `jspdf` mit `await import`.

**Gelesen am 26.12.2026 (a3febb3)**
- `hub/layout.tsx`: Profil → Vereine → Mannschaften → Spieler, 4 Abfragen nacheinander.
- `admin/layout.tsx`, Athletiktrainer: dieselben 4, dazu `getClubBranding`, wenn `team_id` gesetzt ist. Dessen Ergebnis braucht der Athletiktrainer nicht, `railClubName` kommt aus `atClub`.
- `admin/layout.tsx`, Trainer: Profil → Verein → Spieler. `trainer/layout.tsx`: ebenso, 3 nacheinander.
- Die Spielerliste braucht nur `CommandPalette`; sie steht schon in einem `Suspense`, wird aber oben im Layout abgewartet.
- `requireUser` ist nicht gemerkt: Layout und Seite laden dasselbe Profil getrennt.

**Gemessen am 26.12.2026**
- `next build`: `/admin/progress` 345 kB First Load JS, `/admin/progress/compare` 206 kB, gemeinsam 87,7 kB.
- Ratsche: 88 Seiten, 274 Runden, 742 Abfragen, 340 ohne Riegel. Layouts zählt sie nicht.
- Das Zählwerkzeug folgt weder `cache(…)` in derselben Datei noch Lader-Komponenten als JSX-Kind (Proben von critical): Mit dem Merken direkt in `auth.ts` fielen 70 Runden auf 70 Seiten weg, ohne dass etwas schneller wäre. Diese Aufgabe umgeht das (eigenes Modul, eigene Prüfung der Layouts) und baut das Werkzeug nicht um; der blinde Fleck ist ein eigener Befund.

**Grenze des Nutzens:** Next.js baut ein gemeinsames Layout beim Wechsel zwischen seinen Unterseiten nicht neu auf. Punkt 1 und 2 wirken also beim ersten Öffnen, beim Neuladen und beim Wechsel zwischen den Bereichen (Hub, Admin), nicht bei jedem Klick. Die PDF-Änderung wirkt auf genau eine Seite.

**Ledger:** N 5/60 · G 5/15. Zurückgestellte Befunde an Dateien dieser Aufgabe: keine.

**Planprüfung critical, Runde 1 (26.12.2026, an a3febb3): concerns**, 5 b und 6 h. F3 bis F9 und F11 eingearbeitet. F1 über das eigene Modul gelöst. F2: Layout-Zählung gestrichen, stattdessen Quellprüfung. F10 entfällt damit.

## Overall goal
Der Rahmen einer Betreuerseite wartet nur noch auf das, was er zeigt. Rechte, Weiterleitungen und Aussehen bleiben gleich.

## Agent tasks
### Frontend
**1. Layouts `admin`, `hub`, `trainer`.**
- Das Layout ruft den Lader der Spielerliste nach dem Rollenwächter auf, wartet nicht auf ihn und reicht das Promise an `CommandPalette` weiter. Ein inneres Kind der Palette löst es mit `use()` in einem eigenen `Suspense` auf.
- Die Palette selbst ist von Anfang an gemountet: `SideRail.tsx:315` öffnet sie mit `cmdk-open`, sonst ginge ein Tipp auf „Suche" verloren. Eine offene Palette behält Eingabe und Auswahl, wenn die Liste ankommt.
- Drei Zustände bei den Athleten: „Athleten werden geladen", „Athleten nicht geladen", Treffer oder „Nichts gefunden". Die Seiten sind immer sofort suchbar.
- `admin/layout.tsx`: `getClubBranding` nicht für den Athletiktrainer.
- `scripts/test-rail.mjs`: Quellprüfung, dass keines der drei Layouts den Lader mit `await` abwartet; Gegenprobe mit einer kaputten Fassung.

**2. PDF.** `PdfExportButton.tsx` und `DiagnosticReportButton.tsx`: `jspdf` und `jspdf-autotable` per `await import` im Klick, nur Typen statisch. Wartezustand sofort. Schlägt es fehl: Meldung wie in `ReportPdfButton.tsx`, der Knopf bleibt benutzbar. Skill `design-system`.

### Backend
**1. Ein Profil je Seitenaufbau.** Neues Modul `src/lib/auth/profilLaden.ts`: eine mit `React.cache()` gemerkte Funktion ohne Argumente mit der ganzen Ladefolge (Client, `getClaims`, Abfrage). `requireUserMitMannschaft` ruft sie.
- Alle Prüfungen und Weiterleitungen (heute `auth.ts:37-78`) bleiben wortgleich und außerhalb des Merkens.
- Kein `unstable_cache`, kein Speicher im Modul.

**2. Vereine je Seitenaufbau einmal.** `getAtClubs(sb, id)` bleibt unverändert: `hub/actions.ts:101` ruft es in einer Rechteprüfung bewusst mit dem Admin-Client. Nur `resolveActiveClub` nutzt eine gemerkte Variante mit dem Client des Nutzers, Schlüssel Profil-ID, ebenfalls in einem eigenen Modul.

**3. `lib/rail.ts`.** Der Lader der Spielerliste unterscheidet „nicht geladen" von „leer" und wirft nie. Zeile in `ARCHITEKTUR.md` meldet der Bericht an docs.

### Storage
not needed for this task

### Critical
Review depth: deep — `lib/auth` ist der Zugangswächter.
Look at:
- `src/lib/auth.ts` — der Block der Prüfungen ist im Diff gegen a3febb3 wortgleich; jede Prüfung und Weiterleitung steht noch vor jeder Rückgabe; nichts wird über eine Anfrage hinaus gemerkt; `redirect` wirft auch beim zweiten, gemerkten Aufruf.
- Server-Aktionen, die `requireUser` rufen und danach dieselbe Seite neu aufbauen — kein veraltetes Profil im selben Aufruf (Einwilligung, Nickname, Passwortwechsel).
- `src/lib/hub.ts` — `getAtClubs` unverändert; die Rechteprüfung in `hub/actions.ts` läuft weiter mit dem Admin-Client.
- Die drei Layouts — die Spielerliste lädt erst nach dem Rollenwächter und mit demselben Client (RLS), nie mit dem Admin-Client.
- `scripts/test-rail.mjs` — die neue Quellprüfung kann rot werden; das Budget der Ladezeit-Ratsche sinkt nirgends durch einen blinden Zähler.
- `CommandPalette` — Öffnen während des Ladens geht nicht verloren; Laden sieht nicht aus wie „kein Treffer".
- PDF-Knöpfe — Fehlerweg.

### Device check
Lanes: web, iPad quer (1180×820).
Start data: lokaler Stack mit Demo-Daten; Konten Athletiktrainer, Trainer, Admin; der Lead nennt im Brief einen Spieler mit Kraftwerten und Diagnostik.
Steps (web):
  1. Als Athletiktrainer anmelden → Hub erscheint. Erscheint eine Vereinsauswahl: ersten Verein wählen.
  2. Eine Mannschaftskarte antippen, dann in der Leiste „Monitoring" → Monitoring erscheint, der Vereinsname in der Leiste bleibt.
  3. ⌘K, die ersten drei Buchstaben des genannten Spielers tippen → er steht in der Liste. Mit ↵ öffnen → seine Fortschrittsseite erscheint.
  4. „PDF-Export" antippen → „Erstelle PDF…", danach wieder die alte Beschriftung, keine Fehlermeldung, Download `fortschritt_*.pdf`.
  5. „PDF-Bericht", dann „PDF erstellen" → Download `diagnostik_*.pdf`, keine Fehlermeldung.
  6. Als Trainer anmelden → Startseite mit Leiste; Vereinsname merken; ⌘K findet einen Spieler der eigenen Mannschaft.
  7. Als Trainer „Monitoring" antippen → derselbe Vereinsname in der Leiste, ⌘K findet den Spieler.
  8. Als Admin anmelden → Kopfzeile mit Name, keine Leiste.

### Documentation
`ARCHITEKTUR.md`: Zeilen zu `lib/auth`, `lib/hub`, `lib/rail` und den neuen Modulen; `docs/aenderungen.md` eine Zeile; Skill `ladezeit` §3 und §8.

## Controls per layer
- **Zugang:** Es gibt keinen Test. Geprüft wird (1) von critical am Diff: Block der Prüfungen wortgleich; (2) vom Lead am lokalen Stack: Seite laden, Demo-Konto deaktivieren, im selben Serverprozess neu laden → `/expired`; danach Konto wieder aktivieren. Nur derselbe Prozess deckt ein Merken im Modul auf.
- **Merken wirkt:** Der Lead zählt am lokalen Stack (`npm run dev`) nur die eigene Profilabfrage, vorher und nachher: voller Aufruf `/admin/monitoring`, Wechsel innerhalb von `/admin`, Wechsel `/hub` nach `/admin`; Soll nachher je 1.
- **Layouts:** Quellprüfung in `test-rail.mjs`. Sie sieht nur das `await`, nicht die Zeit.
- **Browser:** First Load JS von `/admin/progress` aus `next build`; `messe-browser.mjs` für Hub und `/admin/progress`, vorher und nachher.
- **PDF:** Gerätecheck Schritte 4 und 5. Der Fehlerweg wird nur gelesen.
- **Echte Ladezeit bei HG:** kein Mittel. Lokale Zeiten enthalten die Netzstrecke nicht. Vercel (dub1) und Supabase (eu-west-1) stehen laut HG beide in Irland.

## Sequencing
1. Lead: Messung vorher am lokalen Stack.
2. Backend.
3. Frontend.
4. Lead: Messung nachher und Probe „deaktiviert"; dann critical, device, CI.

## Acceptance criteria
- [ ] Die Layouts von Hub, Admin und Trainer warten vor dem ersten Anzeigen nicht mehr auf die Spielerliste.
- [ ] Die eigene Profilabfrage läuft je Seitenaufbau einmal, am Stack gezählt in den drei genannten Fällen.
- [ ] `/admin/progress` lädt `jspdf` nicht mehr beim Öffnen; Zahl aus `next build` im Bericht.
- [ ] Beide PDF-Exporte funktionieren.
- [ ] Alle Weiterleitungen in `lib/auth` unverändert; deaktiviertes Konto sofort gesperrt.
- [ ] Keine sichtbare Änderung außer: Lade- und Fehlerhinweis bei den Athleten in der Suche, Fehlermeldung an den beiden PDF-Knöpfen.
- [ ] Die Quellprüfung der Layouts wird an einer kaputten Fassung rot.
- [ ] Das Budget der Ladezeit-Ratsche sinkt nur, wo wirklich eine Abfrage wegfällt.
- [ ] `check.mjs` grün, CI grün mit SHA.

## Gate A decisions
- 26.12.2026, HG, Dialog: „Gate A für ath-pz7.13 freigeben?" (Freigeben / Erst besprechen) → **Freigeben**.
- 26.12.2026, HG, Dialog: Löschfehler bei `deleteTeam` (Notieren, danach beheben / Nur notieren) → **Notieren, danach beheben**, als kleine Aufgabe nach dieser.
- 26.12.2026, HG, Dialog, nach der Messung vorher: `ath-pz7.14` zuerst; diese Aufgabe schrumpft auf Spielerliste und PDF. Backend 1 und 2 entfallen, ihr Nutzen ist durch die Messung widerlegt. **Der Plan oben ist überholt**; er wird vor der Umsetzung gekürzt und neu freigegeben.
