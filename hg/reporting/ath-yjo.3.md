# Report — ath-yjo.3

Plan: `hg/implementation_plan/ath-yjo.3.md`

### Dispatched
- storage 1 (28.12.2026)
- critical 1 (28.12.2026)

### Specialist reports

## Storage report — ath-yjo.3
Did: Nur `scripts/test-migrations.mjs` geändert (Worktree `ath-yjo3`, Zweig `task/ath-yjo.3-test-migrations-rumpf`, nicht committet). Abschnitt 2/3 ist jetzt die prüfbare Funktion `pruefeFunktionen(dateien, appRuft)` mit Selbsttest bei jedem Lauf (35 Fälle), wie `pruefeAnon`/`pruefeNotNull`. Im Einzelnen, nach Plan-Punkten:
  1. `pruefeFunktionen` + `leseDatei` + Selbsttestblock; der echte Lauf ist eine Sammelprüfung „Funktionen: Rechtepruefung, search_path und Ausfuehrrecht“.
  2. Gelesen wird `nurCodeOhneQuotes` (ohne Kommentare, Zeichenketten, `"`). Anlage = `create [or replace] function [public.]name(` mit `\s+` und `/i`, wie Abschnitt 5; ein anderes Schema zählt nicht. Dollar-Zitate mit Marke (`$fn$`) werden gelesen; der Rumpf endet am schließenden Zitat **derselben** Marke (ein `$$`-Literal darin beendet ihn nicht; Selbsttest „heile Fassung“ enthält genau das).
  3. Rumpf = Text im Dollar-Zitat. Klauseln (`security definer`, `set search_path = public`) aus dem Kopf und hinter dem Rumpf bis zum Semikolon, nie aus einer anderen Anweisung. Kein Dollar-Zitat vor dem nächsten `;` → rot („Rumpf ohne Dollar-Zitat, die Pruefung kann ihn nicht lesen“).
  4. `HILFSFUNKTIONEN` mit genau den fünf Namen (`is_admin`, `is_strict_admin`, `is_trainer`, `is_athletic_trainer`, `can_plan_team`), je mit Grund; befreit nur von der Rechteprüfung, nie vom `search_path`. Das Namensmuster `can_|is_|coaches_` ist weg. `lesbare_spieler` und `betreute_spieler` stehen als `PRUEF_ABGELEITET` in der Prüfnamensliste, **mit Beleg**: Jede Anlage eines abgeleiteten Namens muss im eigenen Rumpf einen Namen aus `PRUEF_GRUND` fragen, sonst rot (0138:85 `can_view_player`, 0153:177 `can_coach_player`; zwei abgeleitete Namen können sich nicht gegenseitig tragen). Damit ist 0138 `lesbare_plaene` ohne Eintrag grün. Prüfnamen werden jetzt mit Wortgrenze gesucht (alt: Teilzeichenkette).
  5. Ausführrecht für `rpc("name")`-Funktionen: Schlüssel Name + Argumenttypen (`argTypen`: ohne Argumentnamen, Vorgaben, `out`-Argumente; Typmods weg; `int`=`integer` u. a.). Zeitleiste über alle Dateien: neue Anlage und `drop function` nehmen jedes Recht; `revoke … from authenticated` nimmt das eigene Recht, `revoke … from public` das über PUBLIC; `create or replace` mit gleicher Argumentliste behält es; am Ende braucht jeder noch vorhandene Schlüssel ein `grant execute|all … to authenticated|public` nach dem letzten Verlust; `… on all functions|routines in schema public` zählt für jeden Schlüssel; gibt es die Funktion am Ende nicht mehr → rot. Abschnitt 5 ist unverändert (einzige Textänderung: `nurCode`/`nurCodeOhneQuotes` stehen jetzt oben bei den Hilfen, weil Abschnitt 2/3 vor Abschnitt 5 läuft; `git diff -U0` hat außerhalb der alten Zeilen 49–171 nur diesen einen Abschnitt bei alt 379).
  6. Kopf „WAS SIE NICHT SIEHT“ mit allen vier Punkten des Plans (fehlende Rollen-/Mannschaftsbedingung in Hilfsfunktion → `angriffe.mjs`; geleerter Rumpf unter einem Listennamen; dynamisches SQL von 0155 und Reihenfolge auf der echten DB; nur von Regeln gerufene Funktionen erst ab 0156 über Abschnitt 5), dazu: Anlage in einem Funktionsrumpf.
  7. Selbsttestfälle mit Meldung: alle zehn des Plans plus „nur hinter dem markierten Rumpf“, „nur in einer Zeichenkette“, abgeleiteter Prüfname ohne Grundprüfung, `security definer` erst hinter dem Rumpf, Rumpf ohne Dollar-Zitat, `search_path` nur in der nächsten Anweisung, `alter function`, drei Triggerfälle, drop ohne Neuanlage, drop/neu/grant danach (Form 0127/0157, still), grant vor dem drop, grant nur an anon/service_role, `revoke … on all functions`, revoke von PUBLIC nach grant an PUBLIC (rot) bzw. an authenticated (still), grant ohne Argumentliste, mit Argumentnamen, int/integer, andere Argumentliste im grant (rot), `revoke grant option` (still).
  8. Mutanten an Kopien: siehe Evidence (M1, M2, M3).

Why: Die drei Klassen aus der Planprüfung (Prüfname außerhalb des Rumpfs, ungeprüfte Anlagen/Namen beim `search_path`, Ausführrecht ohne Reihenfolge) sind nur über eine echte Rumpfgrenze und eine Zeitleiste zu schließen. Vier Entscheidungen über den Wortlaut des Plans hinaus, bitte prüfen:
  a) **`revoke … from public` nimmt nur das Recht über PUBLIC**, nicht das eigene von authenticated (Postgres-Semantik). Wörtlich „revoke … from authenticated|public ist ein Verlust“ würde 0155:419 (`revoke all on all routines in schema public from anon, public`) jede vor 0155 freigegebene App-Funktion rot machen, obwohl authenticated sein eigenes Recht behält. Selbsttest deckt beide Seiten (an PUBLIC vergeben + entzogen → rot; an authenticated vergeben + PUBLIC entzogen → still).
  b) **Ein grant zählt nur an `authenticated` oder `public`** (alt: an irgendwen). Strenger; die echten Migrationen bleiben grün.
  c) **`alter function` ist jetzt rot** (nicht im Plan). Grund: Klauseln zählen nur aus der Anlage; die alte Fassung sah ein späteres `alter function … security definer` noch, wenn es im selben Block stand. Ohne diese Regel wäre die neue Prüfung dort schwächer. Keine Migration enthält `alter function` (grep).
  d) **Rumpf ohne Dollar-Zitat ist rot**, weil die Prüfung ihn sonst still nicht liest (Satz 4). Keine Migration betroffen (Zählung unten).

Interface: Für App und andere Rollen keins (kein Schema, keine Migration, keine Funktion der DB). Im Prüfskript: `pruefeFunktionen(dateien: {f,s}[], appRuft: (name) => boolean): string[]`, `leseDatei(f, s)`, `argTypen(liste)`, Listen `EXEMPT` (unverändert), `HILFSFUNKTIONEN`, `PRUEF_GRUND`, `PRUEF_ABGELEITET`. Wer eine neue Prüffunktion (`can_…`) baut, trägt sie in `PRUEF_GRUND` ein; eine neue Mengen-Funktion in `PRUEF_ABGELEITET` (ihr Rumpf muss dann einen Grundnamen fragen).

Evidence:
  - `node scripts/test-migrations.mjs` im Worktree: „OK – 415 Pruefungen gruen (161 Migrationen)“, Exit 0 (vorher 493; die Zahl sinkt, weil Abschnitt 2/3 jetzt eine Sammelprüfung statt je einer je Funktion meldet; sie sagt nichts über Stärke).
  - `npx tsc --noEmit`: ohne Ausgabe, Exit 0.
  - Was der neue Leser sieht, gezählt mit den Funktionen aus der neuen Datei selbst (`zaehle-parser.mjs`, lädt den Text zwischen den Markern): 80 Anlagen, 58 `security definer`, 0 Lesefehler, 0 definer ohne `search_path`; 51 grant, 32 revoke, 1 drop (nur 0127:78 `block_week_cells`; 0131:180 im Kommentar zählt nicht); einziger Entzug auf alle Funktionen 0155:419; keine Überladung; **kein grant/revoke, dessen Argumenttypen keine Anlage treffen** (Typlesung stimmt für alle). Deckt sich mit critical (80/58, keine Marke, keine Überladung).
  - **Alt gegen neu an denselben kaputten Kopien** (`vergleich.mjs`, Kopie der 161 Migrationen, `src`, Fahrplan in Scratch; je Mutante eine Datei geändert, beide Fassungen nacheinander, Datei danach zurück). Basis: alt Exit 0 (493), neu Exit 0 (415).
    · M1 0157: grant-Zeile `block_week_cells` (0157:208) entfernt — alt rot **nur über Abschnitt 5** („ohne grant execute in derselben Datei“); neu rot über Abschnitt 5 **und** Abschnitt 2: „block_week_cells(uuid, date, date): die App ruft sie, aber authenticated hat kein Ausfuehrrecht – … nach „0127…: neu angelegt““.
    · M2 0015: `search_path` aus `coaches_team` — alt grün; neu rot „coaches_team nagelt den search_path nicht fest“.
    · M3 0115: Prüfaufruf aus `set_player_position` (Prüfname steht hinter dem Rumpf im `comment on`, 0115:66) — alt grün; neu rot „set_player_position prueft die Rechte nicht selbst“. M3b dasselbe an 0144 `exercise_in_use` (is_strict_admin hinter dem Rumpf, 0144:76): alt grün, neu rot.
    · M4 0145: Prüfaufruf `athlet_uebungen` nur im Kommentar — alt grün; neu rot „athlet_uebungen prueft die Rechte nicht selbst“.
    · M5 0127: `block_week_cells` auf `security definer` umgestellt, ohne `search_path` — alt grün (Anlage ohne „or replace“ ungesehen); neu rot (Rechteprüfung und search_path). Erster Entwurf von M5 nahm nur den `search_path` weg und blieb in beiden grün: Die Funktion ist dort `security invoker` (0127:97), braucht also keinen; die neue Fassung schwieg zu Recht.
    · M6 0161: neues `can_x … select true` mit grant — alt grün; neu rot „can_x prueft die Rechte nicht selbst“.
    · M7 0006: `search_path` aus `is_strict_admin` — alt grün; neu rot „is_strict_admin nagelt den search_path nicht fest“.
    · M8 0153: drop `athlet_gps_tag` nach grant, neu ohne grant — alt grün; neu rot „athlet_gps_tag(uuid, date): … kein Ausfuehrrecht“. M8b ohne Neuanlage: neu rot „athlet_gps_tag: die App ruft sie, aber es gibt sie nicht mehr“.
    · M9 0145: grant `athlet_uebungen` nur im Kommentar — alt grün; neu rot.
    · M10 0153: `exercise_in_use(uuid, integer)` ohne grant — alt grün; neu rot „exercise_in_use(uuid, integer): … kein Ausfuehrrecht“.
    · M11 0153: `revoke execute … athlet_uebungen(uuid) from authenticated` nach dem grant — alt grün; neu rot, Meldung nennt das revoke.
    · M12 0153: `alter function … security definer` — alt grün; neu rot.
    · Was alt schon fand, findet neu auch: O1 (Prüfaufruf aus `athlet_uebung_saetze` entfernt), O2 (`search_path` aus `athlet_uebungen`), O3 (einziges grant `exercise_in_use`), O4 (revoke `handle_new_user` 0142 entfernt), O5 (grant für `handle_new_user` zurück): je alt rot und neu rot mit derselben Aussage und demselben Funktionsnamen. (Der erste Entwurf von O1 setzte am Namen im Kopfkommentar an und traf `athlet_uebungen`; berichtigt und neu gelaufen.)
    · **Bewusst lockerer (alt rot, neu grün):** D1 grant für `handle_new_user` nur im Kommentar (alt: falscher Alarm, der Kommentar zählte); D2 definer-Funktion, die nur über `betreute_spieler()` prüft (Plan Storage 4: abgeleitete Prüfnamen). Sonst keine Mutante, bei der alt rot und neu grün ist.
  - **Mutanten der neuen Prüfung selbst** (echte Migrationen unverändert, je ein Lauf): T1 Rumpf bis Dateiende → rot „Pruefname nur hinter dem Rumpf“, „… markierten Rumpf“, „abgeleiteter …“; T2 Kommentare bleiben → rot u. a. „Pruefname nur im Kommentar“, „grant nur im Kommentar“; T3 nur `create or replace` → rot u. a. „create function ohne or replace, ohne search_path“; T4 Namensmuster wieder übersprungen → rot „neues can_x mit select true“, „Hilfsfunktion der Liste ohne search_path“; T5 Hilfsfunktionen vom search_path befreit → rot „Hilfsfunktion der Liste ohne search_path“; T6 Schlüssel nur Name → rot „andere Argumentliste ohne grant“; T7 drop ohne Wirkung → rot die drei drop-Fälle; T8 revoke ungelesen → rot u. a. „revoke nach grant“; T9 Ableitung ungeprüft → rot „abgeleiteter Pruefname ohne Grundpruefung“; T10 Klauseln aus dem Rest der Datei → rot u. a. „search_path nur in der naechsten Anweisung“; T11 grant für jede Rolle (wie alt) → rot „grant nur an anon und service_role“; T12 `alter function` ungelesen → rot „security definer per alter function“. Jede Mutante wird von dem Fall rot, der sie meint.
  - Artefakte (Scratch, `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yjo3/storage/`): `vergleich.mjs`, `vergleich-ausgabe.txt` (vollständige Ausgabe des letzten Laufs), `zaehle-parser.mjs`, `kandidaten-m3.mjs`, `test-migrations.alt.mjs` (alte Fassung), `abschnitt-2-3.txt` (Entwurf), `kopie/` (Kopie von Migrationen, `src`, Fahrplan, beiden Fassungen und der letzten T-Mutante `scripts/t.mjs`).
  - Nicht gelaufen (Auftrag): `node scripts/check.mjs`, `next build`. Die lokale Datenbank nicht berührt.

Questions raised: none an den Lead während des Durchgangs. Zur Entscheidung durch Lead/critical: Punkt a) (`revoke … from public`) und c) (`alter function` rot) unter „Why“. Gesundheitsdaten: keine berührt.

Findings (Vorschlag, h): `nurCode` entfernt `--`-Kommentare **vor** den Zeichenketten; ein `--` in einer Zeichenkette (`'a -- b'`) schneidet den Rest der Zeile ab und kann das Ende der Zeichenkette verschlucken. Gilt für Abschnitt 1, 2/3 und 5 gleich, vor dieser Aufgabe schon so; in den 161 Migrationen ohne Wirkung (alle Abschnitte grün, Zählung oben stimmt mit critical). Files: `scripts/test-migrations.mjs` · Class h — Prüfwerkzeug, kein erreichbarer Fehler · Size S.

Blockers: none

Blocked tool calls: none


Lead: uebernommen, auch Entscheidungen a) bis d).


### Review Runde 1
An 4deeba8: concerns, 0 a, 7 h, alle klein. Voller Bericht: `evidence/ath-yjo.3/critical-1.md`. Alle gehen in Storage 2; F2 mit Zeitleiste im Triggerzweig, F4 (2) im Code.
