# Implementation Plan — ath-9t7

## Task
Hat eine Athletin einem Betreuer nur die Verhütungsangabe freigegeben, schreibt die Akte „Keine Einträge in den letzten 60 Tagen“. Richtig ist: nicht freigegeben.

## Context
- HG 29.12.: in den Sprint, Spur C, vor ath-dvy, ath-dc3 und ath-kks.
- `src/lib/cycleFlagsServer.ts` `getStaffCycleDetail`: Null Zeilen heißt heute dreierlei (nicht freigegeben, nichts eingetragen, Lesefehler; `error` wird nirgends gelesen). Familie „Leerwert als Messwert“.
- Migration 0141 `cycle_can_see(p_player, p_category)`: die eine Regel (Freigabe **und** zuständig), dieselbe, die die Zeilenregeln benutzen. Fragen statt nachbauen: Die Freigabezeile allein sagt nichts über „zuständig“.
- Rufen darf `authenticated` sie: Die Zeilenregeln führen sie unter der Rolle des Fragenden aus, sonst scheiterte jedes Lesen schon heute; 0155 gibt das Recht ausdrücklich zurück. Für die echte Datenbank bleibt es eine Vermutung, siehe Documentation. Admins bekommen immer `false`, wie bisher.
- **Planprüfung critical 1 (pass, 3 Hinweise):** eingearbeitet. Dazu neu eingefaltet (h, S): Symptome werden ohne `selectIn` gelesen; ab 17 Symptomen an jedem der 61 Tage (1 037 Zeilen) schnitte PostgREST still ab.
- Nicht eingefaltet (h, S): Die Auswertungen (`insights`) hängen an der bloßen Freigabezeile statt an `cycle_can_see`. Eigener Befund, weil ath-kks genau diese Freigaben umbaut.
- Aufrufer: `src/app/physio/akte/[playerId]/page.tsx` und `src/app/admin/akte/[playerId]/page.tsx`, sonst keine (grep).
- `scripts/test-briefing-load.mjs` ersetzt das Modul, ist aber nicht betroffen. Für `getStaffCycleDetail` gibt es keinen Test.
- **Sichtbare Folge:** Mit Detail-Freigabe, ohne Einträge und ohne Verhütungs-Freigabe liefert die Funktion heute `null`, und die Karte fehlt ganz. Künftig steht dort „Keine Einträge“.
- ath-kks (Ampel nur mit Freigabe) ändert später `getStaffCycleFlag` in derselben Datei; hier unberührt.
- Ledger: N 102/60 · G 55/15. Ausnahme: Klasse a. Kein Hygiene-Eintrag nennt diese Dateien. Keine Migration.

## Overall goal
Der Betreuer liest in der Akte nie eine Aussage über Einträge, die er gar nicht sehen darf oder die nicht geladen wurden.

## Agent tasks
### Frontend
- `src/components/cycle/CycleDetailCard.tsx`, drei Zustände statt einer leeren Liste:
  - nicht freigegeben: „Zyklustage sind für dich nicht freigegeben.“
  - freigegeben, leer: „Keine Einträge in den letzten 60 Tagen.“ (wie heute)
  - nicht lesbar: „Zyklusdaten konnten gerade nicht geladen werden.“
- Die Plakette „freigegeben“ im Kopf darf dem Zustand nicht widersprechen: nur zeigen, wenn die Tage freigegeben sind; sonst steht die Freigabe bei der Verhütungsangabe.
- Beide Akten-Seiten nur anpassen, falls sich der Typ ändert. Sonst keine Änderung am Aussehen.
### Backend
- `getStaffCycleDetail`: `cycle_can_see(playerId, 'detail')` in einer Runde mit den Tagen und der Verhütungsangabe (`Promise.all`; heute nacheinander). Ergebnis unterscheidet ausdrücklich freigegeben, nicht freigegeben, nicht lesbar. Kein Dienstzugang.
- Regel sagt nein, aber Zeilen sind da (Freigabe gerade geändert): Zeilen verwerfen, „nicht freigegeben“.
- Symptome und Mengen über `selectIn`.
- Jeder Lesefehler (Regel, Tage, Verhütung, Symptome, eigene Symptome, Mengen) führt zu „nicht lesbar“ für den betroffenen Teil, nie zu leer. Ins Protokoll nur der Code, keine Kennung.
- Weder Detail noch Verhütung freigegeben und kein Fehler: `null`, Karte fehlt wie heute.
- Neues `scripts/test-zyklus-akte.mjs`: alle Kombinationen aus Freigabe (keine, Detail, Verhütung, beide), Einträgen (0, einige) und Fehler je Abfrage. Kaputte Fassungen: Fehler verschluckt, Regel nicht gefragt, Regel umgekehrt, Zeilen trotz „nein“ gezeigt.
- `scripts/ladezeit/budget.json`: nur die zwei Akten-Zeilen, gemessen mit `zaehle.mjs` (erwartet +1 Abfrage, 0 Runden mehr; geschätzt).
### Storage
not needed for this task
### Critical
Review depth: standard — Lesen von Gesundheitsdaten, keine Rechte geändert.
Look at:
- `getStaffCycleDetail` — keine Kombination macht aus „nicht freigegeben“ oder „Fehler“ ein „keine Einträge“; es kommt nichts Neues heraus, das der Betreuer vorher nicht sah.
- „nicht freigegeben“ — die Aussage verrät nicht, ob Einträge existieren.
- `CycleDetailCard` — Kopf und Text passen in jedem Zustand zusammen.
- beide Akten-Seiten — gleiche Antwort in physio und admin.
- Test — jede Prüfung kann rot werden.
### Device check
Lanes: web, Port 3113.
Start data: eigene Demo-Athletinnen, nicht die aus ath-jmw3, drei mit Einträgen bei A und B: A gibt dem Physio nur Verhütung frei, B Detail, C (ohne Einträge) Detail. Dazu D mit Einträgen ohne Freigabe.
Steps (web, iPad quer, Physio; danach dieselben als Athletiktrainer unter `/admin/akte`):
  1. Akte von A → Verhütungsangabe und „Zyklustage sind für dich nicht freigegeben.“
  2. Akte von B → die Tage wie heute.
  3. Akte von C → „Keine Einträge in den letzten 60 Tagen.“
  4. Akte von D → keine Zyklus-Karte.
  5. Schritte 1 und 2 als Trainer unter `/admin/akte` → dasselbe (er ist über einen anderen Zweig zuständig).
### Documentation
`ARCHITEKTUR.md` (Zyklus: was sagt die Akte bei fehlender Freigabe), `docs/aenderungen.md`, `docs/fehlerarchiv.md` (Zeile ath-9t7, Leerwert als Messwert), `docs/grosses-update.md`: nur Code, davor diese Abfrage, erwartet einmal `t`:
`select has_function_privilege('authenticated', 'public.cycle_can_see(uuid, text)', 'EXECUTE') as darf_fragen;`

## Controls per layer
- **Regel (lib):** Test fängt verschluckte Fehler und vertauschte Zustände. Die Attrappe weiß nicht, ob die Datenbank die Funktion herausgibt: das misst device (Schritte 1 bis 3 zeigten sonst überall „nicht geladen“).
- **Oberfläche:** device fängt falschen Satz und fehlende Karte. „Nicht lesbar“ sieht device nicht; frontend zeigt ihn einmal mit erzwungenem Fehler, critical liest ihn.
- **Datenbank:** unverändert.

## Sequencing
backend → frontend → critical (Diff) → device → docs bei `/team:close-task`. Unabhängig von ath-jmw3 und ath-6h2.

## Acceptance criteria
- [ ] Nur Verhütung freigegeben: Die Akte sagt „nicht freigegeben“, nie „keine Einträge“.
- [ ] Detail freigegeben, nichts eingetragen: „Keine Einträge“, auch ohne Verhütungs-Freigabe.
- [ ] Ein Lesefehler wird genannt.
- [ ] Ohne jede Freigabe bleibt die Karte weg; mit Freigabe und Einträgen sieht sie aus wie heute.
- [ ] Beide Akten verhalten sich gleich; `check.mjs`, `tsc`, `next build` grün.

## Gate A decisions
- HG 29.12.2026, Dialog „Gate A für ath-jmw3, ath-6h2 und ath-9t7 freigeben?“: „Alle drei freigeben (Recommended)“, samt den sichtbaren Änderungen.
- HG 29.12.2026, Dialog Befunde: „Alles so übernehmen (Recommended)“. Die Auswertungen ohne Prüfung der Zuständigkeit sind ein eigener Befund.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs` und `next build`, dazu die Prüfungen im Plan.

## Änderung nach Gate A: Migration 0171
- Der Plan sagte „Datenbank: unverändert“ und „0155 gibt das Recht ausdrücklich zurück“. Das stimmt so nicht: Keine Migration nennt `cycle_can_see` in einem `grant`; `test-migrations.mjs` ist darum rot (gefunden vom docs-Durchgang, vom Lead nachgestellt; `entwicklung` ist grün).
- HG 29.12.2026, Dialog: „Kleine Migration 0171 (Recommended)“. Ein ausdrückliches Ausführrecht für `authenticated` und `service_role`, keins für `public` und `anon`. Keine Daten, keine Regel. Einzuspielen vor dem Code, nach 0170.
