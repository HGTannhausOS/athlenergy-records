## Critical review — ath-yjo.2
Reviewing: diff at c7202c22c0b0762415fbdaf96702136ecf68ac00, depth standard (auf die Fixes), round 2
Verdict: concerns. Kein Befund der Klasse a, nichts blockiert. Die Fixes F1, F2, F3 halten, F4 und F5 stimmen. Bei F6 und bei 0164 stimmt je ein Satz über das Schreiben nicht (N1). Der neue Vergleich hat eine Achse, die offen bleibt (N2).

Findings:
  - docs/grosses-update.md:2469–2483 (Abfrage `0164`: Spalte `ab_0164` und der Erwartungstext „0164 … stellt nur das Schreiben richtig“), :2439–2440 („Was bleibt: Der Trainer legt weiter Akte-Notizen an“); supabase/migrations/0164_akte_nur_behandelnde.sql Kopf Abfrage 1 (gleicher Satz) und Schlussmeldung :474 — Problem: Ein Konto `player` mit staff_teams-Zeile seiner Mannschaft **schreibt** nach 0164 weiter in die Akte der Mitspieler. Es legt Akte-Notizen an über `injury_notes_insert` → `can_coach_player` → `coaches_team`, ohne Rolle (`can_coach_player`-Rumpf aus `pg_proc` gelesen: zweiter Zweig `coaches_team(pl.team_id)` ohne Rollenprüfung). Gemessen auf Stand 0164, zurückgerollt, nur Zeilenzahlen (`athlet-notiz.sql`): derselbe Athlet auf die Verletzung eines Mitspielers, ohne Zuordnung „new row violates row-level security policy“, mit Zuordnung `INSERT 0 1`. Der Fahrplan nennt für eine Zeile `player` „schreibt die Akte nicht mehr“ und „stellt nur das Schreiben richtig“. Kopf und Schlussmeldung von 0164 sagen „Akte schreiben nur Physio, Athletiktrainer und Admin“ und nennen als Ausnahme nur die Notiz des Trainers. Abschnitt 11 prüft `injury_notes` anlegen nur als erlaubt für den Trainer, nie als Angriff · Trigger: ein Athlet mit übriggebliebener Zuordnung, derselbe Fall wie F6 · Fix: Den Satz zur Zeile `player` in Fahrplan und Kopf (Abfrage 1) ergänzen: „… und legt weiter Akte-Notizen zu Mitspielern an (injury_notes_insert über can_coach_player → coaches_team, ohne Rolle); 0164 schließt das nicht.“ In der Spalte `ab_0164` oder im Text kenntlich machen, dass „schreibt die Akte nicht mehr“ für `player` nicht ganz gilt. Den Befund-Bead aus F6 um das Schreiben der Notiz erweitern. Eine Angriffsprobe in Abschnitt 11 erst, wenn der Weg zu ist (heute wäre sie rot) · Owner: storage (Text), lead (Bead) · Class: h — heute nur mit übriggebliebenen Daten erreichbar, lokal gibt es keine (staff_teams: 10 Zeilen, nur Physio und Athletiktrainer). Zeigt die Abfrage `0164` auf der echten Datenbank eine Zeile `player`, ist es a: Gesundheitsdaten Minderjähriger, über eine Rechtegrenze geschrieben. Ob es diese Zeile gibt, ist eine Vermutung, ich kann sie nicht prüfen. Die Abfrage `0164` im Fahrplan bestätigt oder widerlegt sie · In diff: yes (der Text), die Ursache no
  - supabase/migrations/0164_akte_nur_behandelnde.sql:296–314 (Vorprüfung), :424–437 (Selbstprüfung 3); docs/grosses-update.md `0164-schreibregeln` — Problem: Beide Vergleiche sehen Name und Befehl. Die Bedingung sehen sie nicht. Eine Regel, die gleich heißt und denselben Befehl hat, aber außerhalb des Repos eine andere Bedingung bekam, kommt durch. Die Vierzehn werden nur darauf geprüft, dass ihr Text `can_treat_player(` enthält. „Alle Regeln unveraendert“ vergleicht vor und nach 0164, nicht mit dem Repo. Gemessen, zurückgerollt (`fall-qual.mjs qual`): `alter policy injury_notes_insert … with check (true)`, danach der Rumpf von 0164 (zweiter Lauf), Exit 0, Schlussmeldung „Akte schreiben nur Physio, Athletiktrainer und Admin …; 15 Schreibregeln auf den Akte-Tabellen wie erwartet …“. Gegenprobe (`fall-qual.mjs fremd`): fremde `for delete using (true)` auf injury_todos, Exit 3, „Unerwartet: injury_todos.zz_fremd (DELETE); fehlt: -“ · Trigger: eine Regel der 13 Tabellen, die auf der echten Datenbank außerhalb des Repos geändert wurde. Dass es eine gibt, ist eine Vermutung, ich kann sie nicht prüfen · Fix, das kleinste: unter „WAS DIE SELBSTPRUEFUNG NICHT SIEHT“ und beim Punkt `0164-schreibregeln` nennen, dass nur Name und Befehl verglichen werden. Stärker: je Regel den md5 von `coalesce(qual,'')||'|'||coalesce(with_check,'')`, wie pg_policies es zeigt, mit dem Stand des Repos vergleichen, wie es 0161 für seine Regeln tut („Zeichen fuer Zeichen“) · Owner: storage · Class: h — eine stärkere Kontrolle; erreichbar ist heute nichts belegt · In diff: yes

Class closed:
  - **Abschnitt 11 (wer die Akte schreibt), gegen Mutanten von `can_treat_player`:** geschlossen. Es bleiben nur die beabsichtigten Ausnahmen, alle im Code benannt:
    - die 2 „… liest die eigene injury_notes“ (sie hängen an injury_notes_select);
    - die 6 Proben unter „Was bleibt“;
    - die 6 Erlaubt-Leseproben der BLEIBT-Tabellen. Eine `for all`-Regel mit der Funktion kann das Lesen nur erweitern, eine Mutante der Funktion macht sie also nicht rot.
    - Von 259 Proben des Abschnitts (mit node gerechnet) hängen damit alle übrigen an der Funktion. Belegt ist das durch M1–M6 und K1–K4 von storage und durch meine R1 und R2.

    Offen bleiben diese Achsen:
    - (1) Befehle, für die heute keine Regel besteht, prüft keine Probe: `pain_reports` löschen, `injury_notes` löschen, `injury_notes` anlegen durch Nicht-Trainer. Eine später angelegte Regel fiele nur auf, wenn 0164 noch einmal liefe.
    - (2) Dazu gehört der heute offene Weg aus N1: Ein Athlet mit Zuordnung legt eine Notiz an.
    - (3) Ob PostgREST ein PATCH ohne Filter als UPDATE ohne WHERE schickt, ist weiter ungeprüft und als ungeprüft genannt.
    - (4) Die Proben laufen nur lokal und in CI.
  - **Abschnitt 12 (Zeilenrechte):** c7202c2 ändert ihn nicht (Diff-Hunks enden bei Zeile 951, Abschnitt 12 beginnt bei 985). Das Urteil aus Runde 1 gilt unverändert: Für die Klasse ist er geschlossen. Offen bleiben die Achsen (1)–(6) aus critical-1.md: offene Regel, TRUNCATE, nur `public`, die echte Datenbank, `security definer`, Spaltenrechte.
  - **Vor- und Selbstprüfung von 0164 (F3):** geschlossen für „fremde Regel außer SELECT auf den 13 Tabellen“. Belegt ist das durch die Fälle b–e und g–i von storage und durch meinen Fall „fremd“. Offen bleiben:
    - eine geänderte Bedingung bei gleichem Namen und Befehl (N2);
    - eine fremde Leseregel (von storage genannt, als Befund notiert);
    - die im Kopf genannten Wege an den Regeln vorbei (truncate, merge, dynamisches SQL, das TRUNCATE-Recht, ath-88g).

Evidence:
- **Gelesen:** `git show HEAD` ganz. Den Diff von `angriffe.mjs` habe ich erst nach einer Prüfung der Hunk-Köpfe gezeigt (`hunks.mjs`: vier Hunks ab Zeile 794, keiner im Kopf). `angriffe.mjs` 40–99 und 780–1019. 0164 Zeilen 226–325 und alle Meldungen (grep). `docs/grosses-update.md` 2425–2659. Der Rückweg: Meldungen und Regelvergleich (grep). Die Abschnitte storage 2 und Runde 1 im Bericht, critical-1.md. Mutanten M1–M4 und K3 von storage gelesen, damit ich keine wiederhole.
- **F1 (Zurücklesen):**
  - `aendereNotiz` ändert ohne WHERE und liest danach als postgres genau die Probezeile `id164(k,3)` mit Merkwert zurück. Die Zeilenzahl des UPDATE wertet es nicht aus (psql `-q`).
  - Jede Probe läuft in einer eigenen Transaktion mit rollback. Ein Wert aus einer früheren Probe kann also nicht stehen bleiben.
  - Innerhalb der Probe läuft zwischen `vorher` und dem UPDATE nur die Anmeldung. Die Vorbedingung läuft mit demselben `vorher` und verlangt D=1 und Z=0.
  - Meine Mutanten (Vorhersage vor den Läufen in `vorhersage-runde2.md`, je ein Lauf `scripts/stack-env.sh node scripts/sicherheit/angriffe.mjs --mutante <datei>`):
    - **R1**: Rolle richtig, Mannschaft auch über `profiles.team_id` des Betreuers. Vorhergesagt 13, gemessen „13 von 726“, Exit 1, genau die 13 „Athletiktrainer nur ueber profiles.team_id: …“. Darunter ist „injury_notes aendern (1 Zeilen)“. Damit hat die dritte Grenzprobe eine eigene Mutante, die nicht M6 oder K2 ist.
    - **R2**: Rumpf 0164, aber nie für den Athleten der Probe-Verletzung `…164000001` (pA). Vorhergesagt 85 (Physio 36, Athletiktrainer 36, Admin 13), gemessen „85 von 726“, Exit 1, alle KAPUTT, kein OFFEN. Darunter sind die drei „… injury_notes aendern … (0)“. Das Zurücklesen schaut also auf die Probezeile und nicht darauf, ob überhaupt etwas geschrieben wurde.
    - Zur Einordnung von R2 als Gegenstück, zurückgerollt (`admin-ohne-where.sql`): Das UPDATE ohne WHERE des Admin trifft ohne die Probe-Akte `UPDATE 21` (21 Notizen, 1 Admin). Wie viele es in der Probe selbst sind (21 ohne die von pA), habe ich nicht gemessen.
    - **R3**: keine Mutante der Funktion. R3 setzt den Default von `read_at` auf den Merkwert. Vorhergesagt Exit 2, gemessen Exit 2 mit „Probezeile injury_notes id='…164000003' fehlt oder hat den Merkwert schon – Probe waere wertlos“. Die Vorbedingung hat also Zähne.
  - Nicht gemessen, nur begründet: Der Zweig „gesperrt“ von `aendereNotiz` fängt einen Fehler aus **jeder** Zeile der Tabelle. Eine Angriffsprobe könnte also grün werden, wenn eine fremde Zeile an WITH CHECK scheitert. Bei `injury_notes_update` sind USING und WITH CHECK gleich und lesen `read_at` nicht (pg_policies gelesen). Eine Mutante der Funktion allein erzeugt diesen Fall also nicht.
- **F2:** Die 31 neuen Proben (36 − 2 − 3, mit node gerechnet) hängen an der Funktion. storage hat gemessen: K3 31, K1 31. Für die Ausnahme pain_reports/rehab_plan_checks habe ich die Regeln gelesen: Beide haben den Zweig `player_id = auth.uid()`. Die Ausnahme stimmt also. Löschen der eigenen rehab_plan_checks wird weder als erlaubt noch als Angriff geprüft. Das hängt nicht an der Funktion und ist kein Befund.
- **F3, vier Stellen** (`vergleich-f3.mjs`):
  - Die beiden `soll_schreib`-Arrays sind gleich (15/15), die beiden `akte`-Arrays auch (13/13).
  - Das SQL von Kopfabfrage 4 ist nach Normalisierung der Leerzeichen gleich dem Fahrplan-Block `0164-schreibregeln`, die Tabellenliste gleich `akte`.
  - Die Fahrplan-Abfrage, aus dem Dokument gezogen und lokal ausgeführt, gibt 15 Zeilen, gleich `soll_schreib`. Befehle: 11 ALL, 2 INSERT, 2 UPDATE, wie die Aufzählung in Kopf und Fahrplan. Die 14 liegen in den 15, zusätzlich nur `injury_notes.injury_notes_insert`.
- **F3, korrekte Datenbank, egal in welcher Reihenfolge:**
  - Regeln außer SELECT auf den 13 Tabellen legen nur 0078 und 0080 an (grep über alle Migrationen nach `create|drop|alter policy … on <tabelle>` und nach jeder Datei, die eine der Tabellen nennt).
  - 0154 ersetzt nur `pain_reports_select` (SELECT, nicht im Vergleich).
  - 0158 und 0161 lesen pg_policies bzw. ändern Regeln anderer Tabellen.
  - In 0133–0164 ändert kein dynamisches SQL Regeln: 0155 führt nur grant und revoke aus.
  - 0154, 0158 und 0161 vor oder nach 0164 ändern also nichts an den 15. Der neue Abbruch trifft nur einen Stand außerhalb des Repos.
- **Rückweg unverändert, Begründung stimmt:** Der Rückweg vergleicht alle Regeln in public vor und nach sich (`0164_rueckweg.sql` Zeilen 71 und 109–118). Seine Schlussmeldung (Zeile 120) nennt eine Untergrenze („jedes Konto mit staff_teams-Zeile schreibt die Akte wieder“) und behauptet keine Ausschließlichkeit.
- **Fahrplan, Satz für Satz an den geänderten Stellen:**
  - „Die ersten vier stehen auch im Kopf“: stimmt (Kopf 1–4 = `0164`, `-autoren`, `-subjekte`, `-schreibregeln`).
  - Die neue Schlussmeldung in 0164-B ist wörtlich gleich mit Zeile 474.
  - Der neue Abbruchpunkt zitiert die Meldung der Vorprüfung wörtlich (Zeile 311). Seine Anweisung (nichts ändern, nicht erneut versuchen, Ausgabe und `0164-schreibregeln` an HG) passt.
  - Kleinigkeit, kein Befund: Die Meldung der Selbstprüfung („Nicht genau die fuenfzehn Schreibregeln …“, Zeile 434) zitiert der Fahrplan nicht. Sie fällt unter den allgemeinen Punkt „0164 abgebrochen …“, dessen Klammer die Vierzehn beschreibt. Erreichbar ist sie nur, wenn zwischen Vor- und Selbstprüfung eine Regel entsteht.
  - Der F6-Satz stimmt fürs Lesen. Fürs Schreiben stimmt er nicht (N1).
- `node scripts/test-migrations.mjs`: „OK – 495 Pruefungen gruen (162 Migrationen)“.
- **Projekt unberührt:** `git diff --exit-code` ohne Ausgabe, Exit 0. `git status --untracked-files=all --short` ohne Ausgabe. Kein Edit am Baum, keine Baumkopie: Mutanten nur als SQL über `--mutante`.
- **Lokale Datenbank danach:** `can_treat_player` md5 `d8f8e1fefd9702f64dd6d460f3e89270` (0164), Default von `read_at` „-“, 0 Probezeilen `…000164…` in injuries, 0 Notizen mit Merkwert, 0 `zz%`-Regeln, staff_teams 10. Alle eigenen SQL-Läufe waren Transaktionen mit rollback.

Not checked:
- Die Mutanten M1–M6 und K1–K4 von storage habe ich nicht wiederholt, die Fälle a–j auch nicht (außer meinem eigenen Fall „fremd“ als Gegenprobe).
- Ob PostgREST ein PATCH ohne Filter als UPDATE ohne WHERE schickt.
- Wie viele Notizen das UPDATE des Admin unter R2 in der Probe selbst trifft.
- Ob die App einen Weg anbietet, über den ein `player` mit Zuordnung eine Notiz anlegt. Die Server-Aktion `addInjuryNote` verlangt laut Runde 1 `staffRole`, selbst gelesen habe ich sie nicht. N1 ist ein Weg über die Schnittstelle.
- Laut Brief nicht gelaufen: `check.mjs`, `tsc`, `next build`, device, `supabase`-Befehle, Reset.
- Statistik und Ladezeit: keine Kennzahl, keine Seite im Diff.

Blocked tool calls: none

Reste im Scratch-Ordner (für den Lead, nichts gelöscht): `hunks.mjs`, `vergleich-f3.mjs`, `zaehle-rot.mjs`, `fall-qual.mjs`, `mutante-R1.sql`, `mutante-R2.sql`, `mutante-R3.sql`, `vorhersage-runde2.md`, `angriffe-R1.txt`, `angriffe-R2.txt`, `angriffe-R3.txt`, `admin-ohne-where.sql`, `athlet-notiz.sql`, `test-migrations.txt`. Die `angriffe-R*.txt` enthalten nur Probennamen und Zahlen. Den Kopf von `angriffe.mjs` habe ich nicht kopiert.
