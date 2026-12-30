# Implementation Plan — ath-3ir3

## Task
Die Zustimmung prüft die Rolle nicht: Ein Athlet kann über die getippte Adresse `/consent/physio` zustimmen und überspringt die allgemeinen Bedingungen samt Bestätigung der Erziehungsberechtigten; ein Physio kommt über `/consent` ohne Physio-Nachweis hinein.

## Context
- HG 30.12.2026: „sperren. Rolle in beiden Aktionen prüfen und in der Datenbank erzwingen.“
- `src/app/consent/actions.ts`: `stimmeZu` und `stimmePhysioZu` schreiben mit dem Client des Nutzers, ohne Rolle. Die Weiche (`app/page.tsx:38`, `lib/auth.ts:86`) schickt Physios auf `/consent/physio`, alle anderen auf `/consent`.
- Rechte: 0139 erlaubt `authenticated` die Spalte `consent_accepted_at` am eigenen Profil; `consent_records_insert` (0077) prüft nur `profile_id = auth.uid()`.
- Grenze, die bleibt: Wer die Schnittstelle selbst bedient, kann für sein **eigenes** Konto immer behaupten, die allgemeinen Bedingungen gelesen zu haben. Erzwingen lässt sich: kein Physio ohne Physio-Nachweis, kein Physio-Nachweis für andere Rollen.
- Migration 0176 (0173 bis 0175 sind vergeben).

## Overall goal
Jede Rolle kann nur ihrer eigenen Fassung zustimmen, in der App und in der Datenbank.

## Agent tasks
### Frontend
`/consent` und `/consent/physio`: Wer die falsche Rolle hat, wird auf die richtige Seite geleitet. Keine Schleife, auch nicht bei einem Lesefehler (dann ein Satz, keine Weiterleitung). Kein Wort der Bedingungen ändert sich.
### Backend
Beide Aktionen lesen die Rolle des angemeldeten Kontos und lehnen die falsche Fassung mit einem Satz ab; ein Lesefehler lehnt ab. Die Regel „welche Rolle, welche Fassung“ steht einmal in `lib/` und wird von der Weiche, den Seiten und den Aktionen gerufen. Test mit kaputten Fassungen.
### Storage
Migration 0176 mit Rückweg, Zählabfrage und Proben in `angriffe.mjs`:
- `consent_records`: Eine Zeile mit `role_scope = 'physio'` kann nur ein Konto mit Rolle `physio` für sich anlegen.
- `profiles`: Setzt ein Physio seinen eigenen `consent_accepted_at`, muss sein Physio-Nachweis vorhanden sein, sonst Ablehnung.
- Bestehende Zustimmungen bleiben gültig, niemand wird ausgesperrt. Admin- und Dienstwege bleiben, wie sie sind.
### Critical
Review depth: standard — Rechte und Einwilligung.
Look at:
- kein bestehendes Konto wird ausgesperrt, keine Weiterleitungsschleife;
- jede Rolle, auch `trainer`, `admin`, anonym, gesperrt;
- Reihenfolge Code und Migration: jede Zwischenlage funktioniert.
### Device check
Lanes: web, Port 3128. Je ein Konto Athlet und Physio ohne Zustimmung:
  1. Athlet öffnet `/consent/physio` → landet auf `/consent`, stimmt zu, kommt hinein.
  2. Physio öffnet `/consent` → landet auf `/consent/physio`, stimmt zu, kommt hinein.
  3. Trainer mit Zustimmung meldet sich an → keine Zustimmungsseite.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (0176).

## Controls per layer
- **Aktionen und Regel:** Testskript, jede Rolle mal jede Fassung, dazu Lesefehler; kaputte Fassungen.
- **Datenbank:** Proben je Rolle am lokalen Stack, mit Gegenprobe ohne 0176.
- **Seiten:** nur device; die Testskripte kompilieren kein JSX.

## Sequencing
storage und backend gleichzeitig → frontend → critical → device → docs.

## Acceptance criteria
- [ ] Kein Weg über die App oder die Schnittstelle gibt einem Nicht-Physio den Physio-Nachweis oder einem Physio Zugang ohne ihn.
- [ ] Bestehende Konten kommen unverändert hinein.

## Offen, nicht Teil der Aufgabe
Wechselt ein Konto später die Rolle zu Physio, gilt die alte Zustimmung weiter. Nur benennen, als Befund ablegen, falls es so ist.

## Gate A decisions
Richtung von HG entschieden („sperren“, in Aktionen und Datenbank). Plan und Übernahme: HG 30.12.2026 „Yes darfst du“, bis 31.12. 01:00.
