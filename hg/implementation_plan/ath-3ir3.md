# Implementation Plan — ath-3ir3

## Task
Die Zustimmung prüft die Rolle nicht: Ein Athlet kann über die getippte Adresse `/consent/physio` zustimmen und überspringt die allgemeinen Bedingungen samt Bestätigung der Erziehungsberechtigten; ein Physio kommt über `/consent` ohne Physio-Nachweis hinein.

## Context
- HG 30.12.2026: „sperren. Rolle in beiden Aktionen prüfen und in der Datenbank erzwingen.“
- `src/app/consent/actions.ts`: `stimmeZu` und `stimmePhysioZu` schreiben mit dem Client des Nutzers, ohne Rolle. Die Weiche (`app/page.tsx:38`, `lib/auth.ts:86`) schickt Physios auf `/consent/physio`, alle anderen auf `/consent`.
- Rechte: 0139 erlaubt `authenticated` die Spalte `consent_accepted_at` am eigenen Profil; `consent_records_insert` (0077) prüft nur `profile_id = auth.uid()`.
- Grenze, die bleibt: Wer die Schnittstelle selbst bedient, kann für sein **eigenes** Konto immer behaupten, die allgemeinen Bedingungen gelesen zu haben. Erzwingen lässt sich: kein Physio ohne Physio-Nachweis, kein Physio-Nachweis für andere Rollen.
- Die Datenbank belegt nur, dass ein Nachweis da ist, nicht dass ein Text gezeigt wurde: Ein Physio kann seinen eigenen Nachweis über die Schnittstelle selbst anlegen.
- Ohne Nachweis drin bleiben: bestehende Physios mit altem Zeitpunkt, Konten, die per Dienstweg zum Physio werden, und alles, was der Dienstschlüssel schreibt.
- Migration 0176 (0173 bis 0175 sind vergeben).

## Overall goal
Jede Rolle kann nur ihrer eigenen Fassung zustimmen, in der App und in der Datenbank.

## Agent tasks
### Frontend
`/consent` und `/consent/physio`: Wer die falsche Rolle hat, wird auf die richtige Seite geleitet. Keine Schleife, auch nicht bei einem Lesefehler (dann ein Satz, keine Weiterleitung). Kein Wort der Bedingungen ändert sich.
- Die Rolle kommt nur aus `profiles.role`, nie aus dem Token (`user_metadata` kann jeder selbst ändern).
- Eine Zustimmungsseite leitet nur auf die andere Zustimmungsseite, nie auf `/`. Gesperrt (PT403) → `/expired` wie in `lib/auth.ts`. Jeder andere Lesefehler und „keine Zeile“ → ein Satz.
- `app/page.tsx:38` ruft die Regel aus `lib/`.
### Backend
Beide Aktionen lesen die Rolle des angemeldeten Kontos und lehnen die falsche Fassung mit einem Satz ab; ein Lesefehler lehnt ab. Die Regel „welche Rolle, welche Fassung“ steht einmal in `lib/` und wird von der Weiche, den Seiten und den Aktionen gerufen. Rolle nur aus `profiles.role`; `lib/auth.ts:86` ruft die Regel. Das vorhandene `scripts/test-konto-der-seite.mjs` wird erweitert (Rolle in der Attrappe je Fall, jede Rolle mal jede Fassung, Lesefehler lehnt ab, ohne zu schreiben), kein zweites Skript daneben. Kaputte Fassungen.
### Storage
Migration 0176 mit Rückweg, Zählabfrage und Proben in `angriffe.mjs`:
- **Nachweis** heißt an beiden Stellen dasselbe: eine Zeile in `consent_records` mit `role_scope = 'physio'`, jede Fassung.
- `consent_records_insert`: nur `profile_id = auth.uid()` **und** `role_scope = 'physio'` **und** eigene Rolle laut `profiles` = `physio`. (Nur `stimmePhysioZu` schreibt dort mit dem Client des Nutzers.)
- `profiles`: Trigger, der mit `raise` ablehnt, **nur wenn** `auth.uid() = new.id` und `new.consent_accepted_at is distinct from old.consent_accepted_at` und `new.consent_accepted_at is not null` und die Rolle `physio` ist und kein Nachweis da ist.
- Proben „erlaubt“, je mit Gegenprobe: Physio mit alter Zustimmung ohne Nachweis setzt `must_change_password = false`; der Dienstschlüssel setzt den Zeitpunkt eines Physios ohne Nachweis; ein Physio setzt seinen Zeitpunkt auf null; erst Nachweis, dann Zeitpunkt.
- Proben „abgelehnt“: Physio ohne Nachweis setzt den Zeitpunkt; Spieler, Trainer, Athletiktrainer legen einen Nachweis an, auch mit `role_scope` null und `version = 'physio-v2'`.
- Zählabfrage für HG: Nachweise je Rolle, `role_scope` und Fassung; Physios mit Zustimmung ohne Nachweis.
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
  (Vor Schritt 2 löscht der Lead lokal den Nachweis von `testerphysio` und setzt den Zeitpunkt auf null, sonst wäre der Schritt immer grün.)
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
- [ ] Kein Konto setzt **sich selbst** die Zustimmung als Physio ohne Nachweis, und kein Nicht-Physio legt einen Nachweis an. (Neu gefasst nach critical Plan-Runde 1: Das alte Kriterium konnte kein Bau erfüllen.)
- [ ] Bestehende Konten kommen unverändert hinein.

## Offen, nicht Teil der Aufgabe
Wechselt ein Konto später die Rolle zu Physio, gilt die alte Zustimmung weiter. Nur benennen, als Befund ablegen, falls es so ist.

## Gate A decisions
Richtung von HG entschieden („sperren“, in Aktionen und Datenbank). Plan und Übernahme: HG 30.12.2026 „Yes darfst du“, bis 31.12. 01:00.

critical Plan-Runde 1 (30.12.2026): concerns, 5 Befunde, alle übernommen.
