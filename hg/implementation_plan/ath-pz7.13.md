# Implementation Plan — ath-pz7.13

## Task
Die PDF-Bibliothek (`jspdf`, `jspdf-autotable`) lädt erst beim Klick auf den Export, nicht mehr beim Öffnen der Fortschrittsseite.

## Context
- Bead `ath-pz7.13`. HG am 26.12.2026: Umfang „Nur PDF". Profil, Vereine und Spielerliste der Layouts sind gestrichen: Die Messungen vom selben Tag zeigten dort keinen Nutzen (Zahlen in den Notizen des Beads). Die erste Fassung dieses Plans steht in der Git-Historie.
- Skill `ladezeit` §4: `jspdf` gehört hinter den Klick. Vorbild: `src/components/analytics/ReportPdfButton.tsx`.
- Gelesen am 26.12.2026 (d2e0c0a): `jspdf` hängt statisch nur an `PdfExportButton.tsx` und `DiagnosticReportButton.tsx`, beide im Baum von `/admin/progress`. `lib/analytics/{pdfChart,reportPdf}.ts` importieren nur den Typ.
- Beide Knöpfe fangen heute keinen Fehler: Scheitert der Export, springt die Beschriftung zurück, und niemand erfährt es. Mit dem Nachladen kommt ein neuer Fehlerfall dazu (Netz weg, oder die Seite ist seit einem Update offen und die Datei gibt es nicht mehr). Darum gehört eine Fehlermeldung dazu.
- Gemessen am 26.12.2026 (`next build`, a3febb3): `/admin/progress` 345 kB First Load JS, `/admin/progress/compare` 206 kB (ohne PDF-Knopf, zum Vergleich), gemeinsam 87,7 kB. Wie viel die Bibliothek ausmacht, zeigt erst der Build danach.
- Grenze: wirkt auf genau eine Seite.
- **Ledger:** N 8/60 · G 8/15 (ohne ath-90a, in ath-6b9 behoben). Zurückgestellte Befunde an Dateien dieser Aufgabe: nur ath-nru (b, `scripts/test-ladezeit.mjs`: der Zähler sieht `cache()` und Layouts nicht), von HG am 26.12. zurückgestellt; nicht aufgenommen, andere Ursache.

## Overall goal
`/admin/progress` öffnet mit weniger JavaScript, beide Exporte liefern dieselben Dateien wie vorher.

## Agent tasks
### Frontend
- `PdfExportButton.tsx`, `DiagnosticReportButton.tsx`: `jspdf` und `jspdf-autotable` per `await import` im Klick, gleichzeitig mit den Daten (`Promise.all`); statisch nur `import type`. Inhalt und Dateinamen der PDFs bleiben gleich.
- Wartezustand wie heute, sofort beim Klick.
- Fehler: sichtbare Meldung am Knopf bzw. im Dialog, der Knopf bleibt benutzbar. Kam die Bibliothek nicht an, sagt die Meldung „Seite neu laden". Vorhandenes `Feedback` nutzen, keine neue Schriftgröße (Skill `design-system`).
- `scripts/test-ladezeit.mjs`: Quellprüfung, dass keine Datei unter `src` `jspdf` oder `jspdf-autotable` statisch importiert (`import type` ist erlaubt). Selbsttest mit kaputter und heiler Fassung.

### Backend
not needed for this task

### Storage
not needed for this task

### Critical
Review depth: quick — zwei Knöpfe, Muster ist im Projekt vorhanden. Keine Planprüfung.
Look at:
- beide Knöpfe: Fehlerweg, Wartezustand endet immer, `autoTable` kommt richtig aus dem nachgeladenen Modul
- die Quellprüfung: kann rot werden, erkennt mehrzeilige Importe

### Device check
Lanes: web, iPad quer (1180×820).
Start data: lokaler Stack mit Demo-Daten, Konto Athletiktrainer; der Lead nennt im Brief einen Spieler mit Kraftwerten und Diagnostik.
Steps (web):
  1. Als Athletiktrainer anmelden, `/admin/progress` öffnen, den genannten Spieler wählen → Seite mit „PDF-Export" und „PDF-Bericht".
  2. „PDF-Export" antippen → kurz „Erstelle PDF…", danach wieder „PDF-Export", keine Fehlermeldung.
  3. „PDF-Bericht", dann „PDF erstellen" → Dialog schließt sich, keine Fehlermeldung.

### Documentation
`docs/aenderungen.md` eine Zeile; Skill `ladezeit` §4, falls er die beiden Knöpfe als offen nennt.

## Controls per layer
- **Bündel:** First Load JS von `/admin/progress` aus `next build`, vorher und nachher; die Quellprüfung hält es fest.
- **Datei:** Der Lead löst beide Exporte lokal mit Playwright aus, vorher und nachher, und vergleicht die heruntergeladenen Dateien (Name, Seitenzahl, Text).
- **Fehlerweg:** derselbe Lauf mit gesperrter Bibliotheksdatei → Meldung erscheint, zweiter Klick nach der Freigabe liefert die Datei.
- **Echte Ladezeit bei HG:** kein Mittel.

## Sequencing
Lead: Dateien vorher sichern. Frontend, critical, Lead: Vergleich und Fehlerweg, device, CI, Doku.

## Acceptance criteria
- [x] `/admin/progress` lädt `jspdf` nicht mehr beim Öffnen; Zahl vorher und nachher aus `next build` im Bericht.
- [x] Beide Exporte liefern dieselben Dateien wie vorher.
- [x] Scheitert ein Export, steht eine Meldung da, und der Knopf geht wieder.
- [x] Die Quellprüfung wird an einer kaputten Fassung rot.
- [x] `check.mjs` grün, CI grün mit SHA.

## Gate A decisions
- 26.12.2026, HG, Dialog: Umfang (Nur PDF / …) → **Nur PDF**; Reihenfolge → **Erst der Löschfehler** (ath-6b9).
- 26.12.2026, HG, Dialog: „PDF-Plan, Gate A: Freigeben?“ (Freigeben / Erst besprechen) → **Freigeben**.
