# Implementation Plan — ath-6b9

## Task
Löscht ein Admin eine Mannschaft, einen Verein oder ein Konto und das scheitert ganz oder teilweise, erfährt er es. Eine Mannschaft verschwindet nicht, solange eines ihrer Spielerkonten, die mitgelöscht werden sollten, noch besteht.

## Context
- Bead `ath-6b9`, Klasse a, Größe S; HG 26.12.2026: „Notieren, danach beheben", vor `ath-pz7.13` gezogen.
- `docs/fehlerarchiv.md`, Familien „Halb umgestellt" (zweite Aufrufstelle) und „Leerwert als Messwert" (Scheitern sieht aus wie Erfolg). Vorbilder im Code: B-32 in `src/app/hub/actions.ts:562-584` (halb Angelegtes wird gemeldet), `deletePlayerAsAT` (`hub/actions.ts:738`) wertet den Fehler schon aus.
- Skill `datenschutz` (Löschen), Skill `neue-regel` (prüfbare Regel nach `lib/`), Skill `design-system` §1b (Meldung) und „Antwort in 400 ms".
- `docs/befunde.md` B-06: Betreuerkonten mit eigenen Einträgen lassen sich nicht löschen (Autor-Fremdschlüssel ohne Löschregel). B-06 bleibt offen; hier wird das Scheitern nur sichtbar.

**Gelesen am 26.12.2026 (41c0694)**
- `src/app/admin/teams/actions.ts:138-159` `deleteTeam`: Der Fehler beim Lesen der Spieler, der von `deleteUser` und der von `teams.delete` werden verworfen. Schlägt schon das Lesen fehl, wird kein Konto gelöscht, die Mannschaft trotzdem.
- `:161-166` `deleteClub`: ohne Auswertung und mit dem Client des Nutzers. Eine Ablehnung durch RLS ist dort kein Fehler, sondern 0 Zeilen.
- `src/app/admin/players/actions.ts:168-173` `deleteAccount`: verwirft den Fehler; `PlayersManager.tsx:780` schließt danach den Dialog. Bei einem Betreuerkonto mit eigenen Einträgen sieht das Scheitern (B-06) also aus wie Erfolg.
- `TeamsManager.tsx:175` und `:391`: rufen auf, ohne zu warten oder etwas zu zeigen.
- `teams` löschen setzt `profiles.team_id` auf null (0007); `teams` hängen am Verein (Löschen des Vereins nimmt sie mit).

**Bewusst nicht Teil**
- Die zweite Rückfrage beim Löschen einer Mannschaft („Abbrechen" = nur die Mannschaft löschen). Das ist missverständlich, wird aber mit dem Entwurf „Verwaltung" neu gebaut. Als Befund festgehalten.
- Die übrigen Aktionen derselben Datei, die ebenfalls keinen Fehler melden (`renameTeam`, `setTeamSports`, `setTeamAccessUntil`, `setTeamReference`, `setClubAccessUntil`, `setClubPhysioBooking`). Als Befund festgehalten.

**Planprüfung critical, Runde 1 (26.12.2026, an 41c0694): concerns**, 2 a und 9 h, alle eingearbeitet. Außerhalb des Diffs ein Sammelbefund.
- Gemessen (lokal, zurückgerollt): 82 von 82 Spielerkonten sind heute löschbar; Athletiktrainer- und Physio-Konto nicht (Autor-Fremdschlüssel). Ein Spieler scheitert nur, wenn er Autor einer fremden Zeile ist, oder wenn der Auth-Dienst einen Fehler meldet.

Ledger: N 7/60 · G 7/15. Zurückgestellte Befunde an diesen Dateien: keine.

## Overall goal
Löschen sagt immer, was wirklich passiert ist. Kein Konto bleibt unbemerkt bestehen.

## Agent tasks
### Frontend
`TeamsManager.tsx`, `PlayersManager.tsx`:
- Mannschaft, Verein und Konto löschen: auf das Ergebnis warten, währenddessen Knopf gesperrt mit „Löscht …", danach die Meldung über das vorhandene `Feedback`.
- **Ort der Meldung.** Der Zustand liegt in `TeamsManager` bzw. `PlayersManager`, nie in der Zeile, der Vereinskarte oder dem Dialog: Die werden nach dem Löschen ausgehängt. Erfolg erscheint im sichtbaren Bereich, ohne dass man scrollen muss (z. B. fest am unteren Rand). Misserfolg steht an der Zeile bzw. der Vereinskarte, die ja bleibt.
- **Konto-Dialog:** schließt nur bei Erfolg, danach steht die Meldung über den Listen. Bei Misserfolg bleibt er offen und zeigt sie. Während des Löschens sind „Schließen" und der Klick auf den Hintergrund gesperrt.
- **Aufruf wirft** (Netz weg, Zeitgrenze): Das Ergebnis ist dann unbekannt, Konten können schon gelöscht sein. Text: „Ergebnis unbekannt. Bitte prüfen, was noch da ist.", dazu `router.refresh()`.
- Rückfragen (`confirm`) und Aussehen sonst unverändert. Keine neue Schriftgröße (Ratsche).

### Backend
**1. Regel** in `src/lib/staff/loeschen.ts`, ohne Supabase-Import, die Zugriffe werden hineingereicht. Test `scripts/test-loeschen.mjs`.
- Mannschaft mit Spielern: Spieler lesen → jedes Konto löschen, auch wenn eines scheitert → Spieler der Mannschaft **erneut lesen** → nur bei 0 die Mannschaft löschen. Die Mannschaft kommt zuletzt, damit sie auch bei einem Abbruch mittendrin stehen bleibt.
- Lesen scheitert → nichts löschen, melden.
- Ein Konto scheitert (Fehler oder Ausnahme) → Mannschaft bleibt; die Meldung nennt, wie viele gelöscht sind, und die Namen der übrigen. Kein „erneut versuchen": Gegen einen Autor-Eintrag (B-06) hilft das nie. Stattdessen: Die Konten haben vermutlich eigene Einträge und lassen sich deshalb nicht löschen; die Mannschaft bleibt bestehen.
- Mannschaft oder Verein: 0 gelöschte Zeilen ist kein Erfolg (`.delete().eq().select("id")`). Text: nicht gelöscht, nicht gefunden (schon gelöscht?) oder keine Berechtigung.
- Verein löschen löscht nie Konten. Die Erfolgsmeldung nennt, wie viele Athleten jetzt ohne Mannschaft sind (vorher gezählt); ebenso beim Löschen einer Mannschaft ohne ihre Athleten. Scheitert nur das Zählen, wird nicht gelöscht.
- Konten gelöscht, Mannschaft nicht → beides sagen.
- Spieler lesen ohne stille Grenze bei 1 000 Zeilen (`selectAll` in `lib/supabase/selectIn`; wirft bei Fehlern).

**2. Aktionen** `deleteTeam`, `deleteClub`, `deleteAccount` geben `ActionResult` zurück und nutzen die Regel. Rechteprüfung (`requireAdmin`) bleibt die erste Zeile. `revalidatePath` läuft auch nach einem teilweisen Erfolg, damit die Listen stimmen. Die technische Meldung der Datenbank steht nicht allein: davor ein verständlicher Satz. Keine Namen in Server-Protokolle.

### Storage
not needed for this task

### Critical
Review depth: standard — kleine Änderung, aber endgültiges Löschen von Gesundheitsdaten, auch Minderjähriger.
Look at:
- `src/lib/staff/loeschen.ts` — es gibt keinen Weg, auf dem die Mannschaft verschwindet, solange ein mitzulöschendes Konto besteht; keine Meldung behauptet mehr, als geschehen ist.
- `deleteTeam`, `deleteClub`, `deleteAccount` — `requireAdmin` zuerst; ohne „Spieler mitlöschen" wird kein Konto gelöscht; gelöscht werden nur Konten mit Rolle `player` dieser Mannschaft, nie ein Betreuer.
- `deleteClub` — RLS-Ablehnung (0 Zeilen) wird gemeldet.
- `scripts/test-loeschen.mjs` — wird rot, wenn ein Fehler wieder verschluckt wird.
- `TeamsManager.tsx`, `PlayersManager.tsx` — alle Aufrufer der drei Aktionen werten das Ergebnis aus; die Meldung überlebt das Verschwinden der Zeile.

### Device check
Lanes: web, Desktop (1440×900).
Start data (Lead, lokaler Stack): Verein „Löschprobe". „Probe A": Spieler A1 (löschbar) und A2, dazu eine `match_days`-Zeile von Probe A mit `created_by` = A2 (blockiert, von critical nachgestellt). „Probe B": ein löschbarer Spieler B1 und ein Trainer BT (`team_id` = Probe B). Ein eigener Betreuer „Probe Physio" als Autor einer `match_days`-Zeile einer anderen Demo-Mannschaft. Keine Demo-Konten. Konto: Admin. Aufräumen danach durch den Lead.
Rückfragen des Browsers (`confirm`): `orca dialog accept` bestätigt sie; der Lead probiert es vor dem Durchgang einmal aus.
Steps (web), „Meldung im Bild" heißt: ohne zu scrollen:
  1. Als Admin anmelden, „Vereine & Mannschaften" öffnen → Verein „Löschprobe" mit „Probe A" und „Probe B".
  2. Bei „Probe B" „Löschen", beide Rückfragen mit OK → Erfolgsmeldung im Bild, „Probe B" ist weg.
  3. In der Kontenliste → B1 ist weg, Trainer BT ist noch da, ohne Mannschaft.
  4. Bei „Probe A" „Löschen", beide Rückfragen mit OK → Fehlermeldung im Bild: 1 gelöscht, Name von A2; „Probe A" steht noch da.
  5. Kontenliste, „Probe Physio" öffnen, „Account löschen", OK → Dialog bleibt offen und zeigt eine Fehlermeldung.
  6. Trainer BT öffnen, „Account löschen", OK → Dialog zu, Erfolgsmeldung im Bild, BT weg.
  7. „Verein löschen" bei „Löschprobe", OK → Erfolgsmeldung im Bild nennt 1 Athleten ohne Mannschaft; Verein weg.
  8. Kontenliste → A2 ist da, ohne Mannschaft.

### Documentation
`ARCHITEKTUR.md`: Zeile „Wann darf eine Mannschaft gelöscht werden, und was sagt die Meldung?" → `lib/staff/loeschen`. `docs/aenderungen.md`: eine Zeile. `docs/befunde.md` B-06: Hinweis, dass das Scheitern jetzt gemeldet wird; bleibt offen. `docs/fehlerarchiv.md`: eine Zeile.

## Controls per layer
- **Regel:** `test-loeschen.mjs` mit hineingereichten Zugriffen: Lesen scheitert, ein Konto von dreien scheitert, Ausnahme, Mannschaft scheitert, 0 Zeilen, ohne Spieler, alles gut. Die Attrappe verhält sich wie Supabase: `deleteUser` liefert `{ data, error }` und kann werfen, `.delete().select()` liefert `[]` bei 0 Zeilen. Gegenproben an einer Kopie, je mit der roten Zeile im Bericht: (a) Lesefehler verworfen, (b) Fehler von `deleteUser` verworfen, (c) Ausnahme nicht gefangen, (d) Mannschaft vor den Konten gelöscht, (e) 0 Zeilen als Erfolg, (f) Meldung nennt mehr Gelöschte als gelöscht, (g) kein erneutes Lesen vor dem Löschen der Mannschaft.
- **Aktion:** kein Test; critical liest die Verdrahtung, der Gerätecheck löst Schritt 4 und 5 wirklich aus.
- **Oberfläche:** Gerätecheck. `tsc` findet keinen Aufrufer, der das Ergebnis ignoriert; critical sucht sie mit `grep`.
- **Echte Datenbank:** kein Mittel. Ob dort schon Konten ohne Mannschaft liegen, die gelöscht sein sollten, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage zählt die Kandidaten, gewollte Fälle eingeschlossen: `select count(*) from public.profiles where role = 'player' and team_id is null;`

## Sequencing
Backend, dann Frontend (braucht den Rückgabewert), critical, device, CI, Doku.

## Acceptance criteria
- [ ] Scheitert das Löschen eines Kontos, bleibt die Mannschaft bestehen, und die Meldung nennt Zahl und Namen.
- [ ] Mannschaft, Verein und Konto löschen melden Erfolg und Misserfolg sichtbar.
- [ ] Die Meldung ist im sichtbaren Bereich, auch wenn die Zeile verschwunden ist.
- [ ] 0 gelöschte Zeilen gelten nie als Erfolg.
- [ ] Ohne „Athletenprofile mitlöschen" wird kein Konto gelöscht.
- [ ] Alle sieben Gegenproben werden rot, jede an ihrer Prüfung.
- [ ] `check.mjs` grün, `next build` ok, CI grün mit SHA.

## Gate A decisions
- 26.12.2026, HG, Dialog: Nebenfunde ath-1ow und ath-o4h (Mit neuer Verwaltung / Nur die Rückfrage jetzt / Beide jetzt) → **Mit neuer Verwaltung**.
- 26.12.2026, HG, Dialog: „Gate A für ath-6b9 freigeben?" → **Freigeben**.
