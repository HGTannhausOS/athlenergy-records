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


## Storage report — ath-yjo.3 (Durchgang 2, Befunde aus Review Runde 1)
Did: Nur `scripts/test-migrations.mjs` geändert (Worktree `ath-yjo3`, Zweig `task/ath-yjo.3-test-migrations-rumpf`, auf 4deeba8, nicht committet). Je Befund:
  - **F1 (Selbsttest ohne Zähne):** neue Fälle, je mit der Meldung, die kommen muss: „drop … cascade, neu angelegt ohne grant“ → „kein Ausfuehrrecht“; „grant auf anderes Schema (x.f_app)“ → „kein Ausfuehrrecht“; „grant on all functions in schema x“ → „kein Ausfuehrrecht“ (dazu heil: „… in schema public“ → still); „Pruefname als Teil eines laengeren Namens (v_is_admin)“ → „prueft die Rechte nicht selbst“; „Pruefname, der nur sich selbst ruft“ (`can_coach_player` ruft nur sich) → „prueft die Rechte nicht selbst“; „Dollar-Zitat $fn$ schliesst nicht“ → „schliesst nicht“. S1 bis S5 und S7 werden jetzt **allein durch den Selbsttest** rot (Evidence, Teil B), S6 inzwischen auch.
  - **F2 (Triggerzweig):** Der Zweig läuft jetzt auf der Zeitleiste von Abschnitt 2 (nach der Schleife, je Schlüssel Name+Argumenttypen). Gezählt werden nur revoke **nach der letzten Neuanlage**; ein revoke im Funktionsrumpf zählt dafür nicht; ein globaler Entzug (`… on all routines in schema public`) zählt nur für Funktionen, die es da schon gibt; `create or replace` mit gleicher Argumentliste behält die gezählten revoke (wie Postgres die Rechte). Der grant-Teil bleibt so streng wie vorher: jeder grant, der die Funktion trifft, wo immer er steht, auch im Rumpf. Neue Fälle: „globaler Entzug vor der Anlage“ → rot; „drop und Neuanlage nach dem revoke“ → rot; „revoke nur im Rumpf einer Funktion“ → rot; „drop nur im Rumpf einer Funktion“ → rot; „globaler Entzug nach der Anlage“ (Form 0142/0155) → still. Die Meldung nennt jetzt die Datei der letzten Anlage und die der letzten Neuanlage und kommt einmal je Schlüssel statt einmal je Anlage.
  - **F3 (procedure):** Anlage `create [or replace] function|procedure`, `alter function|routine|procedure` rot, `drop … procedure`, grant/revoke `on procedure` und `on all procedures in schema`. Wie in Postgres trifft `all functions` keine Prozedur und `all procedures` keine Funktion (`all routines` beide); ohne diese Unterscheidung hätte `grant … on all procedures in schema public` einer App-Funktion das Recht gegeben, also gelockert. Neue Fälle: „procedure security definer ohne Pruefung“, „procedure ohne search_path“, „security definer per alter procedure“, „grant on all procedures trifft keine Funktion“. Die alter-Meldung heißt jetzt „alter function/procedure liest die Pruefung nicht“.
  - **F4:** (1) als Zeile im Kopf „WAS SIE NICHT SIEHT“ (perform mit verworfenem Ergebnis, Spaltenalias `as is_admin`, toter Zweig; dafür steht `angriffe.mjs`). (2) im Code: ein grant im Rumpf einer Funktion zählt für das Ausführrecht nicht. Ein revoke im Rumpf nimmt das Recht weiter (vorsichtige Richtung), zählt aber nicht als Trigger-Entzug. Ein drop im Rumpf nimmt die Rechte und die gezählten revoke, lässt die Funktion aber bestehen; sonst hätte er die Triggerprüfung still abgeschaltet. Im do-Block zählt alles. Dafür laufen die Muster für drop/revoke/grant jetzt auf dem rohen Stück mit `\s+` statt auf der normalisierten Zeile, damit die Stelle die des Schlüsselworts ist; vorher begann das erste Stück eines Rumpfs vor der Anlage und wäre vor ihr einsortiert worden. Fälle: „grant nur im Rumpf einer Funktion“ → rot, „grant im do-Block zaehlt“ → still. (3) war nur ein `\s*`: `(?:public\s*\.\s*)?` jetzt in Abschnitt 2/3 und in Abschnitt 5 (Anlage und das grant-Muster dort), Kopf ergänzt. Fälle: „Anlage mit Leerraum nach public.“, „Anlage mit Leerraum um den Punkt, ohne search_path“, in Abschnitt 5 „neue Funktion mit Leerraum um den Punkt, ohne grant“ (rot) und „… mit grant“ (still).
  - **F5:** `lesbare_spieler_kraft` aus EXEMPT gestrichen, mit Kommentar, warum. Echter Lauf bleibt grün.
  - **F6:** `teileOben` zählt `[`/`]` mit; `["char", "character"]` in TYP_ALIAS. Fälle „Vorgabe mit Array-Literal“, „char und character sind ein Typ“ (beide still; vorher falscher Alarm).
  - **F7:** siehe unten unter „Berichtigung zu Durchgang 1“.

Selbsttestfälle, gezählt mit `zaehle-faelle.mjs` (Zeilen mit `["` zwischen `const faelle = [` und `];`): Abschnitt 2/3 **34 → 56**, Abschnitt 5 **24 → 26**, Abschnitt 4 und 6 unverändert (15, 15). Prüfungen im echten Lauf 415 → 439 (+22 +2).

Berichtigung zu Durchgang 1 (F7, der alte Bericht bleibt, wie er ist):
  - „Selbsttest bei jedem Lauf (35 Fälle)“ ist falsch: An 4deeba8 waren es **34** Fälle (gezählt mit `zaehle-faelle.mjs` an `test-migrations.v1.mjs`, deckt sich mit critical).
  - „Sonst keine Mutante, bei der alt rot und neu grün ist“ ist falsch. Gegenüber der Fassung **vor** der Aufgabe sind auch diese alt rot und neu grün: R1 (0142 ohne anon im revoke von `handle_new_user`) und R2 (0133, `cycle_freigaben_aufraeumen`, ebenso). In Dateireihenfolge stimmt das Ergebnis, weil 0155 global anon entzieht, nachdem es beide gibt; jetzt steht es auf der Zeitleiste (F2). Ebenso R11 (`grant all on function`), R12 (grant ohne Schema) und `grant … on all functions in schema public`: Dort alarmierte die alte Fassung falsch. R1, R2, R11, R12 habe ich gegen „vor“ laufen lassen (vor exit 1, v2 exit 0). Den Fall `on all functions in schema public` habe ich gegen „vor“ **nicht** an einer echten Datei laufen lassen; das alte Verhalten dort ist critical's Befund, im neuen Selbsttest ist er still. Vollständige Liste der bewussten Lockerungen gegenüber „vor“: D1, D2, R1, R2, R11, R12, `on all functions in schema public`.

Why: Die Entscheidungen des Leads im Wortlaut umgesetzt. Drei Stellen gehen darüber hinaus, bitte prüfen:
  a) **`nur` bei `all functions|procedures`** (F3): Ohne sie wäre das Lesen von Prozeduren eine Lockerung gewesen (Mutante U5 zeigt es).
  b) **drop im Rumpf** (F4-2) lässt die Funktion bestehen, nimmt aber Rechte und gezählte revoke. Ein echter drop dort hätte die Funktion für die Prüfung verschwinden lassen und die Triggerprüfung abgeschaltet (Mutante U3).
  c) **Muster auf dem rohen Stück** statt auf der normalisierten Zeile, damit die Stelle stimmt (F4-2). Sonst gleiche Semantik; der Vergleich v1/v2 zeigt außerhalb der gewollten Stellen keinen Unterschied.

Interface: Für App und andere Rollen keins (kein Schema, keine Migration). Im Prüfskript: `pruefeFunktionen(dateien, appRuft)` unverändert in der Form; Funktionseinträge tragen jetzt `routine` (`function`|`procedure`), `rumpfStart`, `rumpfEnde`; Anweisungen tragen `imRumpf`; `rechteZiele` liefert bei `all …` `{ alle: true, nur }`. Listen: `EXEMPT` ohne `lesbare_spieler_kraft` (sieben Einträge), `HILFSFUNKTIONEN`, `PRUEF_GRUND`, `PRUEF_ABGELEITET` unverändert.

Evidence:
  - `node scripts/test-migrations.mjs` im Worktree: „OK – 439 Pruefungen gruen (161 Migrationen)“, Exit 0.
  - `npx tsc --noEmit`: ohne Ausgabe, Exit 0.
  - `git status --short --untracked-files=all`: nur ` M scripts/test-migrations.mjs`.
  - **Teil A: drei Fassungen gegen dieselben kaputten Kopien** (`vergleich-2.mjs`; Kopie der 161 Migrationen, `src`, Fahrplan in Scratch; „vor“ = Fassung vor der Aufgabe, „v1“ = 4deeba8, „v2“ = dieser Durchgang; je Mutante Datei geändert, drei Läufe nacheinander, Datei danach zurück; danach `diff -rq` Kopie gegen Worktree: keine Ausgabe). Basis: vor exit 0 (493), v1 exit 0 (415), v2 exit 0 (439). Mutanten: M1–M12, O1–O5, D1–D2 aus Durchgang 1, R1–R12 von critical, neu N1–N9. **Jeder Unterschied zwischen v1 und v2** (`unterschiede.mjs` vergleicht die FAIL-Meldungen einzeln, ohne den Zähler):
    · M12 (`alter function` in 0153): beide rot, nur der Wortlaut: „alter function liest …“ → „alter function/procedure liest …“.
    · O4 (revoke `handle_new_user` 0142 entfernt): beide rot; v1 meldet je Anlage (0001, 0003, 0139, 0140), v2 einmal: „0140…: handle_new_user (Trigger) entzieht execute nicht fuer anon und authenticated nach der letzten Neuanlage (0001_init.sql)“.
    · O5 (grant `handle_new_user` zurück): beide rot; v1 zusätzlich je Anlage 0001, 0003, 0139; die Meldung mit 0140 haben beide.
    · R5 (procedure definer ohne Prüfung, ohne search_path): v1 grün, **v2 rot** („neu_p prueft die Rechte nicht selbst“, „neu_p nagelt den search_path nicht fest“).
    · R8 (grant nur im Rumpf von `wartung_y`): v1 grün, **v2 rot** („exercise_in_use(uuid): … kein Ausfuehrrecht … nach „0161…: neu angelegt““).
    · R10 (`create function public. neu_w(`): v1 grün, **v2 rot** (Prüfung und search_path).
    · N1 (0161: drop und Neuanlage `handle_new_user` ohne revoke): v1 grün, **v2 rot** („… nach der letzten Neuanlage (0161…)“).
    · N2 (0142-revoke entfernt, globaler Entzug an anon und authenticated am Anfang von 0001, vor der ersten Anlage): vor rot, v1 grün, **v2 rot**.
    · N3 (0161 `alter procedure … security definer`): v1 grün, **v2 rot**.
    · N4 (0161 procedure definer mit search_path, ohne Prüfung): v1 grün, **v2 rot**.
    · N5 (0161 `lesbare_spieler_kraft` mit geleertem Rumpf): v1 grün, **v2 rot** (F5).
    · N6 (0161 `exercise_in_use` neu mit `char(3)`, grant mit `character`): **v1 rot** (falscher Alarm, Schlüssel `uuid, char`), v2 grün (richtig).
    · N7 (dasselbe mit `int[] default array[1,2]`): **v1 rot** (falscher Alarm, Schlüssel `uuid, integer[], 2]`), v2 grün (richtig).
    · N8 (0161 `public . neu_s(` definer ohne search_path): v1 grün, **v2 rot**.
    · N9 (0142: revoke ersetzt durch Funktion `w_t`, die ihn nur im Rumpf enthält): v1 grün, **v2 rot**. (In `vergleich-2.mjs` steht in der Beschreibung fälschlich „0161“, geändert wird 0142.)
    · Sonst v1 = v2, Meldung für Meldung: M1–M11, O1–O3, D1, D2, R1–R4, R6, R7, R9, R11, R12, N2b (0142 ohne anon, globaler Entzug nur an anon am Ende von 0139: vor rot, v1 und v2 grün, richtig: Die Funktion gibt es seit 0001, 0140 ist `create or replace`). **Damit ist v2 bei keiner Mutante grün, wo v1 rot war, außer N6 und N7, und dort war v1 falsch.** R9 (perform) bleibt in allen Fassungen grün, die benannte Grenze F4-1.
    · Erster Entwurf von N2b entzog global auch authenticated: v1 und v2 waren beide rot, aber über Abschnitt 2 (jede App-Funktion verlor ihr Recht, zu Recht). Die Mutante sagte damit nichts über den Triggerzweig; umgebaut auf „nur anon“ und neu gelaufen.
  - **Teil B: Mutanten der neuen Prüfung** (echte Migrationen unverändert, je ein Lauf; S1–S7 sind critical's Mutanten, an den neuen Wortlaut angepasst, U1–U12 neu). Ich habe jeweils die FAIL-Zeile gelesen, nicht nur den Exitcode:
    · S1 drop … cascade ungelesen → rot nur „Selbsttest Funktionen: drop … cascade, neu angelegt ohne grant“ (Meldungen: keine).
    · S2 grant auf anderes Schema zählt → rot nur „grant auf anderes Schema (x.f_app)“.
    · S3 `all functions` in jedem Schema → rot „grant on all functions in schema x“ (die erwartete f_app-Meldung fehlt), dazu wie vorher der echte Lauf über 0159 (`… in schema cron`).
    · S4 eigener Name zählt → rot nur „Pruefname, der nur sich selbst ruft“.
    · S5 ohne Wortgrenze → rot nur „Pruefname als Teil eines laengeren Namens (v_is_admin)“.
    · S6 Trigger: globaler Entzug zählt nicht → rot nur „Trigger: globaler Entzug nach der Anlage“ (vorher grün, critical).
    · S7 nicht schließendes Marken-Zitat ungelesen → rot nur „Dollar-Zitat $fn$ schliesst nicht“.
    · U1 grant im Rumpf zählt wieder → rot „grant nur im Rumpf einer Funktion“. U2 revoke im Rumpf zählt für den Trigger → rot „Trigger: revoke nur im Rumpf“. U3 drop im Rumpf wie echter drop → rot „Trigger: drop nur im Rumpf“. U4 Trigger zählt jeden revoke wie v1 → rot „globaler Entzug vor der Anlage“, „drop und Neuanlage nach dem revoke“, „drop nur im Rumpf“. U5 `all procedures` trifft Funktionen → rot „grant on all procedures trifft keine Funktion“. U6 procedure ungelesen → rot die zwei procedure-Fälle. U7 `alter procedure` ungelesen → rot „security definer per alter procedure“. U8 Abschnitt 2/3 ohne `\s*` um den Punkt → rot die zwei Leerraum-Fälle. U9 dasselbe in Abschnitt 5 → rot „Selbsttest anon: neue Funktion mit Leerraum um den Punkt, ohne grant“. U10 eckige Klammern nicht gezählt → rot „Vorgabe mit Array-Literal“. U11 char ohne Alias → rot „char und character sind ein Typ“.
    · **U12 `drop procedure` ungelesen → grün.** Gleichwertige Mutante: Ein drop einer Prozedur ändert nur deren eigenen Schlüssel, und keine Prüfung liest das Ausführrecht einer Prozedur (die App ruft per rpc nur Funktionen, eine Prozedur kann kein Trigger sein; `drop procedure` auf eine Funktion ist in Postgres ein Fehler). Kein Selbsttestfall dafür.
    · Nachher: v2 an der Kopie exit 0, 439.
    · Ein Zwischenstand: Der heile Fall „grant on all functions in schema public“ war mit der Triggerdatei rot, weil der globale grant `handle_new_user` das Recht zurückgibt, zu Recht. Der Fall läuft jetzt ohne die Triggerdatei. Ebenso lief „Trigger: globaler Entzug vor der Anlage“ zuerst mit der App-Datei und trug dadurch eine zweite Meldung (f_app verlor sein Recht); jetzt ohne sie, U4 danach neu gelaufen: Meldungen keine, erwartet die Triggermeldung.
  - Artefakte (Scratch, `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yjo3/storage/`): `vergleich-2.mjs`, `vergleich-2-ausgabe.txt` (vollständige Ausgabe des letzten Laufs), `unterschiede.mjs`, `zaehle-faelle.mjs`, `test-migrations.v1.mjs` (4deeba8, per `git show`), in `kopie/scripts/` die Fassungen `vor.mjs`, `v1.mjs`, `v2.mjs` und die letzte Mutante `s.mjs`. Aus Durchgang 1 liegen dort noch `vergleich.mjs`, `vergleich-ausgabe.txt`, `test-migrations.alt.mjs` u. a.
  - Nicht gelaufen (Auftrag): `node scripts/check.mjs`, `next build`. Die lokale Datenbank nicht berührt.

Offen, benannt (nicht in diesem Durchgang, je Klasse h):
  - Abschnitt 5 liest Prozeduren nicht (`create procedure` nach 0155 ohne `grant execute` bleibt dort grün). Nicht beauftragt; eine Prozedur ruft die App nicht. Wenn gewünscht: eine Kopfzeile in Abschnitt 5 oder `function|procedure` im Muster dort.
  - critical's übrige offene Achsen unverändert: `revoke usage on schema public from authenticated`, Abbau über `drop type … cascade`, dynamisches SQL, Reihenfolge auf der echten DB (benannt); S8 (`with grant option` bleibt in der Rolle) laut critical gleichwertig bzw. nur laut.
  - Mein Befund aus Durchgang 1 (`--` in einer Zeichenkette in `nurCode`) besteht weiter.

Questions raised: none an den Lead während des Durchgangs. Zur Prüfung: a) bis c) unter „Why“. Gesundheitsdaten: keine berührt.

Blockers: none

Blocked tool calls: none. Ein Aufruf scheiterte ohne Wächter: `grep -ln … supabase/migrations/` ohne `-r` („is a directory“); mit `-r` neu gelaufen.


Lead: uebernommen, auch a) bis c). Abschnitt 5 ohne Prozeduren bleibt so: Die App ruft keine.


### Review Runde 2
An 3a81159: pass, 0 a, 2 h. Voller Bericht: `evidence/ath-yjo.3/critical-2.md`. Ein kleiner Durchgang (Storage 3), vom Lead am Diff geprueft, keine Runde 3.


## Storage report — ath-yjo.3 (Durchgang 3)
Did: Nur `scripts/test-migrations.mjs`, 12 Zeilen hinzu, keine geändert oder gelöscht (`git diff --stat`).
  - Befund 1: drei Selbsttestfälle mit Zeilenumbruch und Tab zwischen jedem Wort, jeder mit seiner Meldung:
    - „alter function ueber Zeilen“ (`alter\n\tfunction\n  public.g_invoker(uuid)\n\tsecurity definer`) → „0004_neu.sql: „alter function public.g_invoker(uuid) security definer“ – alter function/procedure liest die Pruefung nicht“. Der Fall prüft damit auch, dass das Zitat in der Meldung normalisiert ist. Er steht hinter „security definer per alter procedure“.
    - „drop ueber Zeilen, neu angelegt ohne grant“ (`drop\n\tfunction\n  if\n\texists\n  public.f_app(\n\tuuid,\n  date\n)`, danach Neuanlage ohne grant) → „f_app(uuid, date): … kein Ausfuehrrecht“.
    - „revoke ueber Zeilen von authenticated“ (`revoke\n\texecute\n  on\n\tfunction\n  public.f_app(\n\tuuid,\n  date\n)\n\tfrom\n  authenticated`) → dieselbe Meldung.
    - Beide stehen vor „grant mit anderer Argumentliste trifft nicht“.
  - Befund 2: ein Punkt im Kopf unter „WAS SIE NICHT SIEHT“. Ein grant oder revoke im Rumpf einer Funktion außerhalb von `public` zählt, als liefe er beim Einspielen, weil nur Anlagen in `public` Rumpfgrenzen haben. Dazu der Verweis auf Runde 2, Befund 2, und dass keine der 161 Migrationen so eine Funktion anlegt.
Why: Die Muster laufen seit Durchgang 2 auf dem rohen Stück. Bisher hielt kein Fall fest, dass sie `\s+` und `[\s\S]` über Zeilen lesen (Befund 1). Zwischen jedes Wort und in die Argumentliste habe ich einen Umbruch gesetzt. So wird jedes einzelne `\s+` rot, das jemand durch ein festes Leerzeichen ersetzt, nicht nur das erste. Befund 2 ist laut Brief nur die Kopfzeile. Die Rumpfgrenzen für andere Schemata baue ich nicht.
Interface: unverändert. Keine Tabelle, Funktion, Migration oder Prüfregel geändert, nur Selbsttestfälle und Kommentar.
Evidence:
  - `node scripts/test-migrations.mjs`: „OK – 442 Pruefungen gruen (161 Migrationen)“, vorher 439, also +3.
  - `npx tsc --noEmit`: keine Ausgabe, Exit 0.
  - Mutanten: `mutanten-3.mjs` in diesem Scratch-Verzeichnis. Es schreibt je Mutante eine Kopie `mut-*.mjs` nur hierher. In der Kopie zeigt nur `root` auf den Worktree, und jedes ersetzte Muster muss genau einmal vorkommen.
    - Basis: Exit 0, 442 grün.
    - C2 (drop-Ziel `.+?`), C4 (drop, alle `\s+` fest), C4a (nur hinter `drop`), C4b (nur `if exists`): Exit 1 mit „1 von 442 Pruefungen fehlgeschlagen“. Rot ist genau „Selbsttest Funktionen: drop ueber Zeilen, neu angelegt ohne grant“.
    - C3 (revoke-Ziel und Rollen `.+?`), C3a (nur Ziel), C5 (revoke, alle `\s+` fest), C5a (nur `on`), C5b (nur `from`): Exit 1, rot ist genau „… revoke ueber Zeilen von authenticated“.
    - C6 (alter, alle `\s+` fest), C6a (nur hinter `alter`): Exit 1, rot ist genau „… alter function ueber Zeilen“.
    - Jede Mutante wird also allein durch ihren Selbsttestfall rot, und zwar durch den beabsichtigten. Die echten Migrationen bleiben dabei still, wie critical es beschrieben hat.
  - Zahl in der Kopfzeile nachgerechnet (node über `supabase/migrations`): 161 Dateien. 0 Anlagen `create [or replace] function|procedure <schema>.name` mit einem anderen Schema als `public`.
  - Nicht gelaufen, laut Auftrag: `check.mjs`, `next build`, die lokale Datenbank (nicht berührt).
Questions raised: none. Gesundheitsdaten nicht berührt.
Blockers: none
Blocked tool calls: none

Leftovers: `mutanten-3.mjs` und 12 Kopien `mut-*.mjs` in /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-yjo3/storage/. Im Worktree nichts außer der Änderung an `scripts/test-migrations.mjs` (`git status --short`: nur diese Datei).


Lead: Diff geprueft (12 Zeilen), uebernommen.


### Documentation
## Documentation report — ath-yjo.3
Did: `docs/aenderungen.md` (eine Zeile, 28.12.), `docs/fehlerarchiv.md` (eine Zeile, Muster „Prüfwerkzeug ohne Zähne“). `ARCHITEKTUR.md` nicht geändert.
Why: Der Diff ist nur `scripts/test-migrations.mjs`. Die Zeile in aenderungen nennt, was die Prüfung neu findet (Prüfname nur außerhalb des Rumpfs, Hilfsfunktion/Prozedur ohne `search_path`, verlorenes Ausführrecht, Trigger-Entzug) und was künftige Migrationen beachten (`alter function` gesperrt, `create or replace`; neue Hilfsfunktion → Eintrag in `HILFSFUNKTIONEN` mit Grund, neue `can_…` → `PRUEF_GRUND`; Rumpf in Dollar-Zitat). Fehlerarchiv: Zahlen aus den Berichten (80 Anlagen, 58 definer, 161 Migrationen; 34 → 56 Fälle; 493 → 415 → 439 → 442 Prüfungen; Fundstellen 0115:66, 0144:76, 0145, 0015, 0006, 0127, 0153). `ARCHITEKTUR.md` hat keine Zeile für Abschnitt 2/3 (nur Abschnitt 4, 5, 6 sind genannt), also keine neue.
Left for the lead: nichts (kein Status-Wort geschrieben). Die Migrationsspalte in aenderungen sagt „nein“, keine Migration.
Task summary (draft for the user):
Die Prüfung der Migrationen liest jetzt nur noch den Code im Funktionsrumpf, nicht Kommentare, Zeichenketten oder die nächste Anweisung.
Sie findet damit fehlende Rechteprüfungen, fehlenden `search_path` und verlorene Ausführrechte, die sie vorher durchließ; die 161 Migrationen bleiben grün (442 Prüfungen).
Nichts in der App und keine Migration ändert sich; künftig gilt: `alter function` ist gesperrt, neue Hilfsfunktionen brauchen einen Listeneintrag mit Grund.
Questions raised: none. Hinweis: `test-belege.mjs` und `test-migrations.mjs` laufen grün (442 Prüfungen, 161 Migrationen; unbelegt 0 von 61).
Blocked tool calls: none


### CI (lokaler Ersatz, GitHub startet keine Laeufe)
An f63b5c4, 28.12.2026: `tsc` Exit 0; alle Testskripte in drei Teilen, 0 rot; `next build` Exit 0. Keine Migration. Der Zweig steht auf ath-pow (2d63422).
Bereit fuer Gate B, nach ath-pow.
