# Report — ath-dc3

## Task: ath-dc3
Bead: ath-dc3 · Branch: task/ath-dc3-blutungstag-nachtragen (setzt auf 930e20b auf, dem fertigen Stand von ath-za8o)
Plan: hg/implementation_plan/ath-dc3.md — vergessene Zyklustage nachtragen. Review depth: standard.

### Dispatched
- critical 1 (Plan): ctx_26010e8de878, claude-opus-5-5 high, 29.12.2026, worktree ath-za8o-plan-r1 → concerns, 13 Befunde, eingearbeitet
- backend 1: nur der Festhalte-Test · dispatch ctx_b67e6ed55a54 → fertig, 298 Prüfungen, 23 Gegenproben; eigener Commit 57ebc8a vor dem Umbau
- backend 2: Umbau, neue Aktion, Lücken-Regel, Lader · dispatch ctx_16c508fdc7ca → fertig, 185 neue Prüfungen, Commit cfde97d; Festhalte-Test unverändert
- frontend 1: Abschnitt „Deine Einträge“, Hinweis, Morgen-Check · dispatch ctx_9c15b0e0a211 → fertig, Commit f3a90c6
- backend 3: Lesefehler sperrt nur den Zyklusteil · ctx_b2fa0bba36e5 → fertig, noch nicht committet (tsc bis frontend 2 absichtlich rot)
- frontend 2: Satz am Zyklusteil, Liste offen bei älterem vergessenem Tag · ctx_2969d1e75c97 → fertig, Commit 65b2201 (mit backend 3). Änderte `page.tsx` ohne Antwort des Leads, die zu spät kam; nachträglich angenommen
- critical 1 (Diff 930e20b...65b2201, standard) · Worktree ath-dc3-r1 · ctx_8d19a6aefa73 → concerns, 1 a, 2 h
- frontend 3: Befund 1 (a) · ctx_fb9271405c49 → fertig, Commit 6521a94, vorher im Browser nachgestellt
- `entwicklung` (8a8d01a) hineingeholt: 6be6b90, Konflikt nur in `ARCHITEKTUR.md`
- critical 2 (nur 6521a94 und der Merge) · ctx_6f931f549bd7 → Befund 1 geschlossen, Merge sauber; ein neuer a (Anzeige: neues eigenes Symptom fehlt nach „← Tageswerte“)
- frontend 4: der Einzeiler dazu · ctx_2b4f001aa829 → fertig, Commit 4544c44. Keine dritte critical-Runde: device prüft genau diese Stelle (Schritt 5)
- device 1 (4544c44, Port 3117) · Worktree ath-dc3-r1, ctx_222077846b8d → match, 6 von 6 (iPad hochkant statt quer). Der Lead entfernte dafür lokal den Eintrag vom 22.12. bei Alina Krause (gesichert)
- docs 1 · ctx_fb5acb712bd0 → fertig, Commit 1e6a245. Der Lead hat die Abfrage des Fahrplans lokal nur lesend laufen lassen (0 Treffer, kein Fehler). Die Aufruferliste zu `kontoDerSeite` ergaenzt ath-0ntu um `saveZyklusTag`

### Cross-agent adjustments
- 29.12.2026, backend 2 (ctx_16c508fdc7ca) fragt: private Kopie `zyklusFreigeschaltet` in `src/app/training/zyklus/actions.ts` durch den Import aus `@/lib/cycle` ersetzen? Lead: ja. Plan c1-6 verlangt eine Fassung, gleiche Regel, Datei gehört zu backend, kein anderer laufender Branch ändert sie. Sonst nichts in der Datei; `zyklus/page.tsx` bleibt für frontend.

- 29.12.2026, Lead zu den Fragen aus backend 2: Speichern eines früheren Tages bleibt gesperrt, bis die Blutungsfrage beantwortet ist (sonst würde „kein Eintrag“ still zu „keine Blutung“). Lesefehler im Zyklusteil des Morgen-Checks: HG 29.12.2026, Dialog: „Nur der Zyklusteil (Recommended)“ statt „Der ganze Morgen-Check“. Folgt als backend 3 und ein kleiner Frontend-Durchgang.

### Blocked tool calls
- backend 2: `git stash list` in einer Befehlskette vom Wächter `git_lead_only` abgelehnt, nicht wiederholt → Audit-Log gelesen (c5a507c9): genau diese Ablehnung, kein secret_hits
- backend 1: none → Audit-Log gelesen (b632ffdd): keine Ablehnung, kein secret_hits
- critical 1 (Plan): none → Audit-Log gelesen (762ba157): keine Ablehnung, kein secret_hits
- critical 2, frontend 4, device 1, docs 1: none → Audit-Log gelesen: keine Ablehnung (997ce06e, 529e1c97, 390f2405, ae1e3fb8)

### CI
- GitHub gesperrt (ath-ruq). Lokal an 1e6a245: tsc, 152 von 152, `next build` exit 0. Nach dem Zusammenführen mit ath-9t7 (8a9f393): tsc, 153 von 153, `next build` exit 0. Belege: evidence/ath-dc3/lead.
- Gate B: HG 30.12.2026 „Ja“ (ath-dc3 nach grünem Test). Merge 2d1aafc, Baum gleich 8a9f393.

### Findings routed
- ath-8hpp (h): zwei Prüflücken im Zyklusteil des Morgen-Checks; bleiben in dieser Aufgabe unverändert.
- ath-cqk6 (a): Hub-Ampel rechnet ab 1 000 Blutungstagen aus altem Stand. HG 29.12.: in den Sprint.
- ath-w9fe (h): Datenbank prüft die Besitzerin des eigenen Symptoms nicht (schon aus ath-za8o bekannt).
- ath-bpsx, ath-hb9t, ath-zeho (h): aus critical und frontend. ath-7pgx (h): mit ath-kks.
- `budget.json` veraltet auf drei Seiten: nicht einzeln abgelegt, die Ratsche in `test-ladezeit` ist grün.

### critical 1 (Plan)

## Critical review — ath-dc3
Reviewing: plan at 3d33d0f (entwicklung), depth standard, round 1
Verdict: concerns

Findings:

  - Plan Backend „Neue Regel in lib/" (Lücken-Regel) — Problem: Die Regel „Tage ohne jeden Eintrag, die zwischen zwei Zyklusstarts mit weniger als 21 Tagen Abstand liegen" nennt Tage, deren Nachtrag die Teilung gar nicht aufhebt. (1) Eingetragenes „keine Blutung" zwischen den beiden Starts: Blutung 1.–5., 6.–8. kein Eintrag, 9. „keine Blutung", 10.–11. kein Eintrag, 12. Blutung. Der Plan nennt 6., 7., 8., 10. und 11. Richtig ist: kein Tag, denn der 9. trennt tatsächlich, und der Start am 12. (oder am 10.) bleibt bei jedem Nachtrag bestehen. Der Satz „Trag ihn nach, sonst zählt die App einen neuen Zyklus" ist dann falsch. Dasselbe gilt, nachdem die Athletin einen von mehreren fehlenden Tagen ehrlich mit „keine Blutung" nachgetragen hat: Der Hinweis nennt die übrigen Tage weiter, aber kein Nachtrag hilft mehr. (2) Ein echter kurzer Zyklus (zum Beispiel 18 Tage) bei einer Athletin, die nicht täglich einträgt: Genannt werden alle Tage ohne Eintrag zwischen dem Ende der Blutung und dem nächsten Start, zum Beispiel zwölf Tage. Diese Tage liegen nicht „zwischen zwei Blutungstagen" im Sinn des Satzes, und der Satz lädt dazu ein, Blutung nachzutragen, nur damit Rot verschwindet. · Trigger: siehe die Beispiele. · Fix: Zu jedem Start B mit Vorgänger-Start A und B − A < MIN_ZYKLUSLAENGE: L = letzter Blutungstag vor B. Nur wenn **jeder** Tag in (L, B) ohne Zeile ist, werden genau diese Tage genannt, sonst keiner. Die Zahl der Tage festlegen, ab der der Hinweis nicht mehr „vergessen" heißt (Vorschlag: höchstens MAX_BLUTUNGSTAGE, Entscheidung von HG), dazu das Format für mehrere Tage („06.12.–08.12.") und eine Satzform, die nicht zum Eintragen von Blutung drängt („Hast du am 12.12. geblutet? Ohne Eintrag zählt die App ab dem 13.12. einen neuen Zyklus."). Tests mit allen drei Fällen, dazu eine kaputte Fassung „Plan-Regel wörtlich", die rot werden muss. · Owner: backend (Regel), frontend (Satz) · Class: a, wenn so gebaut — die Athletin bekäme auf ihrer Seite einen falschen Satz über ihre Gesundheitsdaten · In diff: ja (Plan)

  - Plan Backend „Lader für die 60 Tage" und Lücken-Regel; `src/lib/cycleFlags.ts:108-124` — Problem: Der Plan legt nicht fest, woraus die Regel rechnet. Rechnet sie nur aus den 60 geladenen Tagen, entsteht am Rand des Fensters ein künstlicher Start. Beispiel: echter Start am Tag −62, Blutung bis −56, das Fenster beginnt bei −59, der nächste echte Start ist −40. Die echte Länge ist 22 (ok), die Regel sieht aber −59 → −40 = 19 Tage und nennt die Tage −55 bis −41, während die Ampel nicht rot ist (sie rechnet aus der ganzen Vorgeschichte, `zyklus/page.tsx:103-117`, `cycleFlagsServer.ts:96-109`). Umgekehrt bleibt eine Teilung vor dem Fenster unsichtbar **und lässt sich nicht mehr beheben**, und trotzdem hält sie die Ampel rot. Regel 2 nimmt alle Längen, die Rechnung nach `evalVariability` (in Node ausgerechnet): Längen [3, 25, 28] → Mittel 18,67, Abstand 9,33 ≥ 7 → **rot**, obwohl der jüngste Zyklus 28 Tage hat. [28, 3, 25, 28] → Abstand genau 7,00 → rot. [28, 27, 3, 26, 28] → ok. Eine Teilung im ersten erfassten Zyklus färbt also noch zwei volle Zyklen später rot, rund 53 Tage (25 + 28, gerechnet), oft über die 60 Tage hinaus. Genau hier lässt HGs Entscheidung etwas falsch stehen: Jede Lücke, die beim Ausrollen älter als das Fenster ist, bleibt bei Athletin und Betreuern rot, ohne dass jemand sie beheben kann. Ob es solche Lücken in der echten Datenbank gibt, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage zeigt es (zählt Starts nach genau einem Tag ohne Zeile hinter einem Blutungstag, älter als 60 Berliner Tage; ändert nichts): `select count(*) as starts, count(distinct c.player_id) as spielerinnen from cycle_checkins c where c.menstruation and c.entry_date < (now() at time zone 'Europe/Berlin')::date - 60 and not exists (select 1 from cycle_checkins p where p.player_id = c.player_id and p.entry_date = c.entry_date - 1) and exists (select 1 from cycle_checkins q where q.player_id = c.player_id and q.menstruation and q.entry_date = c.entry_date - 2);` · Trigger: Lücke am Rand des Fensters oder davor. · Fix: Starts aus denselben Blutungstagen wie die Ampel (ganze Vorgeschichte), Einträge (auch „keine Blutung") für das Fenster plus 21 Tage davor. Genannt werden nur Tage, die die Aktion annimmt. Für Teilungen davor sagt der Hinweis, dass sie nicht mehr nachzutragen sind, oder HG entscheidet über ein längeres Fenster. Die Grenze gehört unter „Offen" im Plan, mit dem Ergebnis der Abfrage. · Owner: backend · Class: a, wenn so gebaut (falscher Hinweis); die unbehebbare alte Teilung ist ein benannter Rest der Entscheidung, HG entscheidet · In diff: ja (Plan)

  - `src/app/training/wellness/daten.ts:137-216` (`ladeZyklusCheckin`), Plan Context Punkt 4 — Problem: Der Lader wirft jeden Lesefehler weg (`{ data: checkin }`, `{ data: syms }`, `{ data: items }`, kein `error`). Scheitert das Lesen von Symptomen oder Mengen, öffnet das Formular mit `symptome: []`, `posten: []`. Das Speichern löscht dann die gespeicherten (`tages-actions.ts:189-225`: erst löschen, dann die leere Liste einfügen). Scheitert das Lesen des Check-ins selbst, sieht der Tag leer aus („kein Eintrag"-Stand), und Speichern überschreibt ihn. Damit verfehlt der Plan sein Look-at-Ziel „Bearbeiten verliert keine Symptome oder Mengen". Für den heutigen Tag im Morgen-Check besteht das schon heute. · Trigger: ein Lesefehler (Netz, Zeitüberschreitung) beim Öffnen eines Tages mit Eintrag, danach Speichern. · Fix: Der Lader gibt Lesefehler zurück, und das Formular öffnet bei einem Fehler nicht (Satz statt leerer Felder), auch im Morgen-Check. Dazu ein Test des Laders gegen eine Attrappe mit Fehler je Abfrage. · Owner: frontend (Datei unter `src/app`), Test backend · Class: a — heute erreichbar im Morgen-Check, sobald ein Lesefehler auftritt, und der Plan weitet es auf 60 Tage aus · In diff: ja (der Plan benutzt den Lader)

  - Plan Backend „Prüfen und Schreiben des Zyklusteils aus `saveTagescheckin` herausziehen" — Problem: Wird „Prüfen und Schreiben" als **ein** Kern herausgezogen, rückt die Prüfung des Zyklusteils hinter das Schreiben der Wellness (`tages-actions.ts:88-117`, Kopf 62-75: „saemtliche Pruefungen VOR dem ersten Schreibzugriff"). Wellness gültig, Zyklus ungültig ergäbe dann Wellness gespeichert plus eine Fehlermeldung, genau der halbe Tag aus v1.99.1. Liegt der Kern exportiert in der `"use server"`-Datei, ist er ein HTTP-Endpunkt ohne Konto- und Rollenprüfung. Die Exportprüfung aus ath-za8o (`test-konto-der-seite.mjs` Teil C) fängt das nur in `tages-actions.ts`, nicht in einer anderen `"use server"`-Datei. Gehören Geschlecht, „eingerichtet" oder Datum in den Kern, ändert sich der Morgen-Check: Er nimmt heute einen Zyklusteil ohne diese Prüfungen an. Der Charakterisierungstest ist nur als „ein Test, der das heutige Verhalten festhält" beschrieben. · Trigger: naheliegender Umbau. · Fix: zwei Teile, `pruefeZyklusTag(z)` (rein, ohne Schreiben, in `lib/`) und `schreibeZyklusTag(s, playerId, datum, z)` (nicht exportiert aus einer `"use server"`-Datei, oder in `lib/` ohne `"use server"`). Geschlecht, Einrichtung und Datum nur in `saveZyklusTag`. Der Charakterisierungstest ruft `saveTagescheckin` über den Export gegen die Zustandsattrappe von ath-za8o und hält fest: jede Meldung wörtlich und in ihrer Reihenfolge (Wellness ungültig **und** Zyklus ungültig → die Wellness-Meldung; Wellness gültig, Zyklus ungültig → **kein** Schreibzugriff auf eine der sechs Tabellen), `entry_date` = Berliner Tag bei 22:30 und 23:30 UTC, `zyklus: null` → keine Zyklustabelle angefasst, `menstruation: false` mit Posten → keine Posten und `bleeding_intensity` null, zweites Speichern ersetzt Symptome und Posten, das Teilprotokoll bei scheiterndem Schritt, die drei `revalidatePath`. Gegenprobe: eine Fassung mit „Zyklusprüfung nach dem Wellness-Schreiben" muss rot werden. Eigener Commit, danach `git diff <test>..<umbau> -- <test>` leer. · Owner: backend · Class: h als Kontrolle; a, wenn der Kern so gebaut würde · In diff: ja (Plan)

  - Plan Backend `saveZyklusTag` „gestern bis 60 Tage zurück"; Frontend „die letzten 60 Tage"; `cycleFlagsServer.ts:138` — Problem: drei Fassungen desselben Fensters. Mit heute zeigt die Liste heute bis heute−59. Die Aktion nimmt gestern bis heute−60, also einen Tag, den die Liste nicht zeigt. Die Akte liest `gte(heute−60)` = 61 Tage einschließlich heute. „Echtes Kalenderdatum" ist nicht benannt; es gibt zwei Antworten (`lib/kalender.istKalenderdatum` und `lib/import/leser.istKalenderdatum`, ARCHITEKTUR.md:86 „offen"). · Trigger: Tag heute−60 oder heute−61; `2026-02-30`; ein Speichern zwischen 0 und 2 Uhr Berliner Zeit (UTC-Tag ≠ Berliner Tag). · Fix: eine Konstante (zum Beispiel `NACHTRAG_TAGE`) in `lib/` für Liste, Aktion und Regel, die Grenzen als Funktion in `lib/` mit `heuteBerlin()`, `addDays`, `lib/kalender.istKalenderdatum`. Testfälle heute, gestern, heute−60, heute−61, morgen, kaputt, kein Text, mit Uhrzeit, bei 22:30 und 23:30 UTC. Kaputte Fassungen „`<=` statt `<`" am oberen und unteren Rand und „Tag aus `toISOString`". · Owner: backend · Class: h — ein Tag am Rand, gefangen mit einer Meldung · In diff: ja (Plan)

  - Plan Backend `saveZyklusTag` „nur weiblich und eingerichtet"; `tages-actions.ts:84`, `zyklus/actions.ts:30-32`, `daten.ts:157-160` — Problem: (1) Der Morgen-Check sperrt jeden Eintrag, wenn Wellness für die Mannschaft aus ist oder kein Team da ist (`verfahrenSperre`). Der Plan sagt nicht, ob `saveZyklusTag` das auch tut. Ohne Sperre trägt die Athletin gestern ein, heute aber nicht. (2) „Weiblich" (`zyklusFreigeschaltet`, privat in `zyklus/actions.ts`) und „eingerichtet" (`contraceptive_use != null`, in `daten.ts` und `zyklus/page.tsx:43`) gibt es schon. Eine dritte Fassung in `tages-actions.ts` ist eine zweite Antwort. (3) Das Lesen von `cycle_settings` für „eingerichtet" ist ein Tabellenzugriff. Der Kontovergleich muss davor stehen, und ein Lesefehler darf nicht „nicht eingerichtet" heißen. · Trigger: Mannschaft mit Wellness aus; neue Aktion mit eigener Kopie der Regel. · Fix: HG entscheidet (1) an Gate A. `zyklusFreigeschaltet` und `istEingerichtet` nach `lib/cycle`, von allen Aufrufern gerufen. In `test-konto-der-seite.mjs` Teil G die kaputte Fassung „Vergleich nach dem Lesen der Einrichtung". · Owner: backend · Class: h · In diff: ja (Plan)

  - Plan Frontend „Tippen auf einen Tag öffnet die vorhandenen `CycleFields` mit dem gespeicherten Stand"; `MorgenCheck.tsx:98, 208-214` — Problem: Wie der gespeicherte Stand eines Tages geladen wird, ist offen. Entweder alle 60 Tage mit Symptomen und Posten im Seitenlader (eine Runde mehr auf einer Seite mit Budget 6 Runden, `budget.json`) oder eine lesende Server-Aktion je Tag. Die wäre ein neuer Endpunkt für Gesundheitsdaten mit eigener Konto- und Rollenprüfung, und sie steht nicht unter „Look at". Der Zustand des Formulars liegt in `useState`. Ohne Neubeginn je Tag (`key={datum}`) trägt ein Wechsel von Tag X zu Tag Y die Werte von X unter dem Datum Y, dieselbe Falle wie ath-za8o Context Punkt 7. Die Umrechnung `ZyklusWerte` → `TagesZyklus` steht heute nur im JSX des Morgen-Checks (Posten nur bei Blutung, Notiz getrimmt). Eine zweite im neuen Formular ist „halb umgestellt" in Wartestellung. · Trigger: zwei Tage nacheinander öffnen; späterer Umbau einer der beiden Umrechnungen. · Fix: im Plan festlegen, wie geladen wird (eine Funktion des Laders in `lib/`, im vorhandenen `Promise.all`, mit Riegel). Bei einer lesenden Aktion kommt sie unter „Look at" und in `test-konto-der-seite`. `key={datum}` für das Formular, die Umrechnung als eine Funktion in `lib/cycle`, von beiden gerufen. · Owner: frontend, backend · Class: h · In diff: ja (Plan)

  - Plan Frontend „Hinweis über der Liste"; `ARCHITEKTUR.md:295-297`; `zyklus/page.tsx:148-162` — Problem: (1) Der Hinweis steht auf der Seite, die laut ARCHITEKTUR und Seitenkommentar für das ist, „was man EINMAL macht". Täglich sieht die Athletin den Morgen-Check, dort erfährt sie von der Lücke nichts. Das Ziel „ohne dass die Athletin es sieht" ist damit nur halb erreicht. Der billigste Moment ist der Morgen-Check, der heute Blutung speichert, wenn gestern keine Zeile hat und vorgestern Blutung war. (2) Bei hormoneller Verhütung bewertet die App nichts (`overall: not_applicable`). Der Satz „sonst zählt die App einen neuen Zyklus" ist dort sinnlos; der Plan sagt nicht, dass der Hinweis dann fehlt. (3) Die neue Liste ist ein zweiter Ort für Zyklus-Einträge, entgegen der Notiz in ARCHITEKTUR.md:295. · Fix: (2) Hinweis nur bei `applicable`. (1) als Frage an HG an Gate A (Hinweis im Morgen-Check jetzt oder mit ath-pz7.35). (3) Docs-Durchgang: Notiz anpassen („frühere Tage auch unter Zyklus"). · Owner: frontend, docs · Class: h · In diff: ja (Plan)

  - Betreuer, Protokoll, VBG nach einem späten Eintrag (Plan „Offen" schweigt) — Problem: Ein Nachtrag oder eine Änderung färbt die Ampel bei den Betreuern rückwirkend um, in beide Richtungen. Wer Blutung an einem früheren Starttag auf „keine Blutung" setzt, teilt eine Blutung und erzeugt Rot. Wer eine Lücke füllt, nimmt ein Rot weg, auf das ein Physio vielleicht schon gehandelt hat. Weder Akte noch Hub zeigen das an. Der alte Wert ist überschrieben (Symptome und Posten werden gelöscht und neu angelegt), und eine Änderungsspur gibt es nur in `updated_at`. `created_at` und `updated_at` stehen schon in `cycle_checkins` (Migration 0085, Zeilen 52-53). Ein „nachgetragen am …" in der Akte (`created_at` Berliner Tag > `entry_date`) ginge ohne Migration. VBG: Der Status wird beim Export für **jetzt** berechnet (`export-actions.ts:326-347`), ein schon erzeugter Export bleibt, wie er war. Ein erneuter Export für denselben Zeitraum zeigt nach einem Nachtrag einen anderen Status, und das war schon vorher so (Status zum Exportzeitpunkt, nicht zum Ende des Zeitraums). · Fix: unter „Offen" benennen. Frage an HG: Markierung „nachgetragen/geändert am" in der Akte jetzt oder später. · Owner: lead (Plan), frontend · Class: h — nichts wird falsch gezeigt, nur ohne Herkunft; als Frage zu Art. 9 unter `Questions raised` · In diff: ja (Plan)

  - Plan Context Punkt 6 „`computeCycleStatus` rufen Zyklus-Seite, Akte und Ampel der Betreuer" — Problem: unvollständig. Dazu kommen `lib/briefing/load.ts:447` (`getStaffCycleFlag`), `hub/mannschaft/[teamId]/page.tsx:54` (`freigegebeneAmpeln`), `admin/progress/vbg/export-actions.ts:339`, und `deriveCycleStarts` in `cyclePhaseInsights.ts:71` und `cycleWellness.ts:92` (100-Tage-Fenster, also mit demselben künstlichen Randstart; das war schon vorher so). Alle lesen `cycle_checkins` direkt, und alle Seiten sind `force-dynamic` (grep). Ein später Eintrag erreicht sie also, mit Ausnahme des nächsten Befunds. Die neue Aktion braucht `revalidatePath("/training/zyklus")`, damit die eigene Seite ihn zeigt. · Fix: Liste im Plan vervollständigen. · Owner: lead · Class: h · In diff: ja (Plan)

  - `src/lib/cycle/freigabeServer.ts:83-88` (outside the list) — Problem: `freigegebeneAmpeln` lädt die Blutungstage **aller** freigegebenen Spielerinnen in einer Abfrage, ohne `selectIn`/`selectAll` und aufsteigend nach Datum. Über 1 000 Zeilen schneidet PostgREST still ab, und zwar die **jüngsten** Tage. Die Hub-Ampel rechnet dann aus altem Stand, und ein Nachtrag kommt dort nicht an. Geschätzt, ungeprüft: bei rund 5 Blutungstagen je Zyklus und 13 Zyklen im Jahr (Annahme) reichen etwa 15 Spielerinnen-Jahre für einen Betreuer. Ob die echte Datenbank das erreicht, ist eine Vermutung, ich kann sie nicht prüfen. Diese Abfrage zeigt es (ändert nichts): `select g.staff_id, count(*) as zeilen from (select distinct staff_id, player_id from cycle_access_grants) g join cycle_checkins c on c.player_id = g.player_id and c.menstruation group by g.staff_id order by zeilen desc limit 5;` · Trigger: mehr als 1 000 Blutungstage über die freigegebenen Spielerinnen eines Betreuers. · Fix: `selectIn` je Spielerin oder Riegel nach Datum (die Ampel braucht die Vorgeschichte, also `selectIn`), Test gegen eine Attrappe mit 1 001 Zeilen. Gehört zur Gruppe `group:zeilengrenze` (ath-4dy). · Owner: backend · Class: a — Betreuer sehen eine falsche Ampel, sobald die Zeilen reichen; das war schon vorher so · In diff: nein

  - Plan „Controls per layer" — Problem: Die drei genannten kaputten Fassungen (Datum ungeprüft, Vergleich fehlt, „keine Blutung" als Lücke) fangen nicht: den Berliner Tag (ohne verstellte Uhr fängt „Datum ungeprüft" ein `toISOString` nicht), die Ränder heute und heute−60/−61, die Prüfung nach dem Schreiben im Kern, die Lücken-Fälle aus den Befunden 1 und 2, die hormonelle Verhütung, „Lesefehler wird zu kein Eintrag" im 60-Tage-Lader (im Plan versprochen, ohne Kontrolle; der Lader liegt in `lib/` und ist testbar), den Lesefehler in `ladeZyklusCheckin`, und „Vergleich nach dem Lesen der Einrichtung". Positiv: Der Exporttest aus ath-za8o (Teil C ohne Ausnahme für `tages-actions.ts`) macht eine neue Aktion ohne Vergleich rot. Das trägt aber nur, wenn `saveZyklusTag` in dieser Datei steht. · Fix: diese Fassungen unter „Controls per layer" aufnehmen, je mit der Prüfung, die rot werden muss. · Owner: lead (Plan), backend · Class: h · In diff: ja (Plan)

  - `supabase/migrations/0085_cycle_tracking.sql:84-95`, `tages-actions.ts:103-114` (outside the list) — Problem: `custom_symptom_id` wird nicht auf die eigene Spielerin geprüft. Die Policy prüft nur, wem der Check-in gehört, und der Fremdschlüssel greift an RLS vorbei. Damit lässt sich die Kennung des eigenen Symptoms einer anderen Spielerin in den eigenen Tag schreiben (dieselbe Form fragt die Abfrage in ath-za8o, Context Punkt 18 ab). Die neue Aktion erbt das, und der Charakterisierungstest hält es fest, ebenso, dass `saveTagescheckin` einen Zyklusteil von nicht weiblichen oder nicht eingerichteten Konten annimmt. Die Kennungen sind UUIDs, und das Label bleibt per RLS unsichtbar. Folge: Löscht die andere Spielerin ihr Symptom, verschwindet es per cascade aus dem fremden Tag. · Fix: In `pruefeZyklusTag` die `customId` gegen die eigenen Symptome prüfen (eine Abfrage) oder in der Policy. Als Befund-Bead, nicht nebenbei. · Owner: backend/storage · Class: h — eigene Daten, kein Lesen über die Grenze · In diff: nein

Class closed: n/a

Evidence:
- Plan ath-dc3 und ath-za8o ganz gelesen. Code auf 3d33d0f: `src/lib/cycleFlags.ts` (ganz), `src/app/training/wellness/tages-actions.ts` (ganz), `src/app/training/wellness/daten.ts` (ganz), `src/app/training/zyklus/page.tsx` (ganz), `src/app/training/zyklus/actions.ts` (ganz), `src/lib/cycleFlagsServer.ts` (ganz), `src/lib/cycle/freigabeServer.ts` (ganz), `src/lib/cyclePhaseInsights.ts` 1-110, `src/lib/cycleWellness.ts` 1-120, `export-actions.ts` 290-379, `src/lib/monitoring/schalter.ts`, Migration 0085 (Tabellen und Policies), `MorgenCheck.tsx` (grep der Zyklus-Stellen), `scripts/test-konto-der-seite.mjs` Kopf, ARCHITEKTUR.md Zeilen 86, 285-297.
- Leser per grep: `computeCycleStatus|deriveCycleStarts|cycleLengths|cycle_checkins` in `src`; `getStaffCycleFlag|freigegebeneAmpeln` in briefing, hub, Akte; `force-dynamic` und `unstable_cache` an allen Leserseiten (kein Cache gefunden).
- Kein anderer schreibender Weg für `cycle_checkins` in `src` (grep). Den Plan-Satz „einen anderen Weg gibt es nicht" bestätigt das für Schreibstellen.
- Regel 2 in Node nachgerechnet, mit derselben Formel wie `evalVariability` (SD mit n, rot bei Abstand ≥ 7 oder ≥ SD): [28,28,28] ok; [3,25,28] rot (Mittel 18,67, SD 11,15, Abstand 9,33); [28,3,25,28] rot (Abstand 7,00); [28,27,3,26,28] ok; [3,25,28,27,29,28,28] ok.
- `bd search freigegebeneAmpeln` → kein Befund; `bd list --label group:zeilengrenze --all` → ath-mup (geschlossen), ath-4dy (aufgeschoben, nennt die Zyklus-Ampel nicht).
- `node scripts/ladezeit/zaehle.mjs` ohne und mit `--help`: keine Ausgabe, Exitcode 0. Nicht ausgewertet; das Budget für `/training/zyklus` (6 Runden, 17 Abfragen, 12 ohne Riegel) habe ich aus `scripts/ladezeit/budget.json` gelesen.
- Keine Mutation (Planprüfung), keine Datei im Projekt geändert, nichts gestartet.

Not checked: App, Datenbank und Stack (laut Auftrag), kein `check.mjs` und kein `tsc` (die Maschine ist ausgelastet). `CycleFields`, `CycleInsight` und `ZyklusAktionen` habe ich nicht im Ganzen gelesen. Ob die Akte die Ampel ohne Freigabe zeigt, liegt außerhalb des Auftrags. Die Rechtsfrage zur Änderungsspur (Art. 5 Abs. 1 lit. d, Art. 16 DSGVO) gehört zu compliance und HG. Die echte Datenbank habe ich nicht gesehen: Beide Abfragen oben sind Vermutungen, die HG laufen lassen kann.

Questions raised:
- Art. 9: Soll ein nachgetragener oder geänderter Zyklustag für freigegebene Betreuer als „nachgetragen/geändert am" erkennbar sein? Heute ändert sich die Ampel rückwirkend und ohne Spur.
- Gate A: Fenster (eine Konstante für Liste, Aktion und Regel, und ob Teilungen vor dem Fenster still rot bleiben sollen), Sperre bei ausgeschaltetem Wellness-Check, größte Lücke, die noch als „vergessen" gilt, Hinweis zusätzlich im Morgen-Check.

Blocked tool calls: none (ein `grep` mit `[teamId]` im Pfad scheiterte an zsh: „no matches found“, ein Fehler der Shell, keine Sperre. Ich habe ihn mit dem Ordner als Pfad wiederholt.)

## Backend report — ath-dc3 (Durchgang 1: Festhalte-Test)

Did:
- Neu: `scripts/test-zyklus-morgencheck-vorher.mjs` (ungetrackt im Worktree, auf 930e20b; nichts unter `src/` geändert). Er ruft `saveTagescheckin` über den Export der ECHTEN `src/app/training/wellness/tages-actions.ts` auf. Echt laufen auch `lib/monitoring/schalter`, `lib/cycle`, `lib/cycle/menge`, `lib/wellness`, `lib/actionGuard` und `heuteBerlin`. Ersetzt sind Datenbank (Tabellen als Zustand, jeder Zugriff im Log, Fehler je Tabelle und Vorgang einspeisbar), `requireUser`, `revalidatePath` und die Uhr (`new Date()`/`Date.now()`; Intl bleibt echt). 298 Prüfungen in acht Gruppen:
  - A: jede Absage wörtlich und ihre Reihenfolge. Die Kette ist Rolle → Schalter → Pflichtwerte → Stimmung → Mengenposten → Blutungsangabe → Symptome. In einem Symptom gilt Quelle → Standard → Stärke → Dauer, und das erste Symptom wird ganz geprüft, bevor das zweite drankommt. Bei jeder Absage gilt: kein Schreibzugriff, gelesen höchstens `monitoring_config`, die Welt unverändert, kein Neuladen. Dazu Wellness gültig mit ungültigem Zyklusteil: kein Schreibzugriff auf irgendeine Tabelle.
  - B: Erfolg. Wellness-Zeile Wort für Wort (Summe 16, Notiz getrimmt), Zyklustag (Stärke null ohne Angabe, Notiz getrimmt, `updated_at` = Uhr), Symptome und Mengenposten. Sonst ändert sich nichts, auch nicht der Eintrag einer anderen Spielerin am selben Tag. Die drei Pfade werden neu geladen, das Server-Protokoll bleibt leer. Dazu fehlende Felder (`mood`, `note`, `dauer` undefined → null).
  - C: Berliner Tag. 22:30 und 23:30 UTC im Winter, 21:30 und 22:30 UTC im Sommer, Jahreswechsel 31.12. 23:30 UTC → 2027-01-01. `updated_at` ist der Zeitpunkt.
  - D: `zyklus: null` und `undefined`. Keine Zyklustabelle wird angefasst, auch nicht gelesen.
  - E: `menstruation: false` mit Posten und Stärke 3 → `bleeding_intensity` null, keine Posten, Symptome werden geschrieben.
  - F: zweites Speichern ersetzt Wellness, Zyklustag (dieselbe Zeile), Symptome und Posten. Ein drittes Speichern ohne Blutung räumt Posten und Symptome ab. Speichern ohne Zyklusteil lässt den Zyklustag von heute stehen.
  - G: Teilprotokoll. Jeder der sechs Schritte scheitert einmal mit Antwort, die Meldung steht wörtlich da, ebenso der Stand danach, das Neuladen auch nach dem Fehler und das Server-Protokoll `["Server-Action fehlgeschlagen:", "saveTagescheckin", "XX000"]`. Ohne Antwort (`code: ""`): Wellness → „Ergebnis unbekannt …“, Zyklustag → „… Ob dieser Schritt ausgeführt wurde, ist unbekannt …“.
  - H: hingenommen, wie es ist (siehe unten).
- Neu im Scratch-Ordner: `gegenproben.mjs` (Läufer), `fassungen/00-unveraendert.ts` und `fassungen/01-…` bis `23-….ts` (je eine eigene verdorbene Kopie), dazu `gegenproben-ergebnis.txt` (Ausgabe des letzten Laufs, mit allen roten Prüfungsnamen).

Why:
- Der Test prüft die WIRKUNG (Antwort, Zeilen danach, Neuladen, Server-Protokoll), nicht die Form der Abfragen. Er enthält keinen Text aus `tages-actions.ts`. So soll er den Umbau (`pruefeZyklusTag` in lib, `schreibeZyklusTag` ohne Export) ohne Änderung überstehen: `git diff <Test-Commit>..<Umbau-Commit> -- scripts/test-zyklus-morgencheck-vorher.mjs` leer.
- Die Gegenproben liegen deshalb AUSSERHALB der Testdatei. Ihre Anker passen nur auf den Text von 930e20b. So hält es schon `test-zyklus-zuruecknehmen-vorher.mjs` mit `ZYKLUS_AKTIONEN_DATEI`. Hier heißt die Variable `TAGES_AKTIONEN_DATEI`; sie tauscht nur die Aktionsdatei, nie eine lib-Datei.
- Folgendes legt der Test für den Umbau fest, und das ist gewollt: Bei einer Absage wird nur der Schalter gelesen (die Prüfung bleibt rein). Die Schrittnamen im Teilprotokoll („Zyklus-Check-in schreiben“, „alte Symptome entfernen“, „Symptome schreiben“, „alte Mengenangaben entfernen“, „Mengenangaben schreiben“) muss `schreibeZyklusTag` wörtlich behalten. Der Vorgangsname im Server-Protokoll bleibt `saveTagescheckin`. Neu geladen wird auch nach einem Fehler.
- Die Kontokennung prüft der Test nicht. Er übergibt immer die Kennung der Sitzung; fremde Kennungen prüft `test-konto-der-seite.mjs`.

Evidence:
- `node scripts/test-zyklus-morgencheck-vorher.mjs` → `OK – 298 Pruefungen gruen (echte Aktionsdatei)`, Ausgang 0. Erste Fassung, alle Erwartungen aus dem gelesenen Code, keine angepasst.
- `TZ=Pacific/Kiritimati node scripts/test-zyklus-morgencheck-vorher.mjs` → `OK – 298 Pruefungen gruen`. Der Test hängt nicht an der Zeitzone des Prozesses.
- `node scripts/check.mjs zyklus` → `Typen … ok`, `Tests (4) … ····`, `GRUEN – tsc und 4 Testskripte (82.9 s)`. Der Filter findet die neue Datei.
- `node …/backend/gegenproben.mjs <worktree>`: Die unveränderte Kopie ist grün (Ausgang 0, über `TAGES_AKTIONEN_DATEI`). Alle 23 verdorbenen Fassungen enden mit Ausgang 1, und zwar an den genannten Prüfungen (FAIL-Zeilen gelesen, nicht nur der Ausgang). Je Fassung die Prüfung, die rot wird:
  - 01 „Zyklusprüfung nach dem Schreiben der Wellness“ (Prüfblock hinter das Wellness-Upsert verschoben) → 93 rot. Für jede Zyklus-Absage gilt: „kein Schreibzugriff, gelesen höchstens der Schalter“, „Welt unverändert“, „nichts neu geladen“, z. B. `A Posten Anzahl 0: …`. Die Meldungen selbst bleiben grün, wie zu erwarten.
  - 02 „Tag aus der UTC-Uhr“ (`toISOString().slice(0,10)`) → 6 rot: `C Winter 23:30 UTC (00:30 MEZ): Wellness und Zyklustag am Berliner Tag 2026-12-30`, ebenso Sommer 22:30 und Jahreswechsel, dazu deren `updated_at`-Prüfung (die Zeile liegt am falschen Tag). Winter 22:30 bleibt grün, wie zu erwarten.
  - 03 Zyklus vor Wellness geprüft → `A Wellness ungültig und Zyklus ungültig: Absage wörtlich`, `A Stimmung ungültig und Zyklus ungültig: Absage wörtlich` (genau diese 2).
  - 04 Schalter nach der Eingabeprüfung → `A Schalter aus, Wellness und Zyklus ungültig: Absage wörtlich` und je Absage `kein Schreibzugriff …` (45).
  - 05 Rolle nach dem Schalter → `A Betreuerin mit ungültiger Wellness, Schalter aus: Absage wörtlich`, `A Betreuerin: kein Schreibzugriff …` (3).
  - 06 Blutungsangabe vor den Posten → `A ungültiger Posten und Blutung ohne Angabe: Absage wörtlich` (11).
  - 07 Posten nur bei Blutung geprüft → die 4 Prüfungen von `A ungültiger Posten ohne Blutung`.
  - 08 Dauer vor Symptomstärke → `A Symptom: Stärke und Dauer ungültig: Absage wörtlich` (genau 1).
  - 09 Quelle zuletzt → `A Symptom: beide Quellen und Stärke ungültig: Absage wörtlich` (genau 1).
  - 10 ohne Zyklusteil „keine Blutung“ erfunden → `D zyklus null: keine Zyklustabelle angefasst, auch nicht gelesen`, `… Zyklustabellen unverändert`, `F Speichern ohne Zyklusteil nach einem Zyklustag: …` (5).
  - 11 Stärke ohne Blutung geschrieben → `E ohne Blutung: Zyklustag mit menstruation false und Stärke null`, `F drittes Speichern ohne Blutung: …` (2).
  - 12 Posten ohne Blutung geschrieben → `E ohne Blutung: keine Mengenposten, Symptome geschrieben` (2).
  - 13 Symptome angehängt statt ersetzt → `F zweites Speichern: nur die neuen Symptome` und G-Meldungen (8).
  - 14 Posten angehängt statt ersetzt → `F zweites Speichern: nur die neuen Mengenposten` (6).
  - 15 Symptome ungeprüft geschrieben (`void (…)`) → `G Symptome schreiben scheitert: Meldung` (5).
  - 16 Wellness nicht im Teilprotokoll (`s.lies`) → `G Zyklus-Check-in schreiben scheitert: Meldung`, `G Zyklustag ohne Antwort: …` (7).
  - 17 ein Pfad nicht neu geladen → `B neu geladen: die drei Pfade`, `D … neu geladen`, `G … trotzdem neu geladen` (10).
  - 18 Neuladen nur nach Erfolg → nur die 7 `G … trotzdem neu geladen` / `… neu geladen`.
  - 19 `updated_at` nicht gesetzt → `B Zyklustag: …`, `C …: updated_at ist der Zeitpunkt` (7).
  - 20 Wellness-Notiz ungetrimmt → `B Wellness: …`, `B Stärke statt Posten: Wellness …` (4).
  - 21 Zyklusnotiz ungetrimmt → `B Zyklustag: …`, `B Stärke statt Posten: Zyklustag …` (3).
  - 22 Summe mit Stimmung → `B Wellness: …` (3).
  - 23 Zyklusteil nur für Weibliche → `H Spieler mit Zyklusteil: angenommen und geschrieben` (genau 1).
- Bewusst nicht abgedeckt: eine Prüfung gegen eine Fassung „Tag aus der Uhr des Servers, lokal“ (`dateKey(new Date())`). Sie hinge an der Zeitzone des Prozesses; abgedeckt ist nur „UTC-Uhr“. Nicht gelaufen: der volle `check.mjs` (laut Auftrag), `next build`, Datenbank, App.

Hingenommen, wie es ist (Gruppe H; sieht nach Fehlern aus, im Test so festgehalten, nicht behoben):
1. **Stärke wird nicht geprüft, sobald gültige Posten da sind.** `blutungAngabeFehlt` verlangt Stufe ODER Menge, die Stufe allein prüft niemand. `staerke: 9` (oder 2.5) neben gültigen Posten geht unverändert ins Upsert (`H Stärke 9 …`). In der echten Datenbank lehnt die Prüfbedingung aus 0085 (Zeile 57: `bleeding_intensity between 1 and 4`) das ab, aber erst NACH dem Wellness-Schreiben. Die Folge ist ein halber Tag: „Teilweise gespeichert: Wellness schreiben. Nicht: Zyklus-Check-in schreiben …“. Erreichbar nur über eine selbst gebaute Anfrage, falls die Oberfläche nur 1–4 anbietet (ungeprüft, `CycleFields` nicht gelesen). Vorschlag: Befund-Bead, Klasse h. Die neue Aktion erbt das, wenn `pruefeZyklusTag` die Regel unverändert übernimmt.
2. **Standard-Symptom „toString“ gilt als bekannt.** `STANDARD_SYMPTOM_LABEL[s.key]` ist ein gewöhnliches Objekt, also besteht jeder Schlüssel des Objekt-Prototyps die Prüfung (`toString`, `constructor`, …). Er wird als `symptom_key` geschrieben (`H Standard-Symptom „toString“ …`). Die Datenbank prüft `symptom_key` nicht gegen die Liste (nur 0085 erwähnt die Spalte, grep). Eigene Daten, nur über eine selbst gebaute Anfrage. Vorschlag: Befund-Bead, Klasse h.
3. Bekannt und nur festgehalten: Ein Zyklusteil wird angenommen von einem Spieler (männlich) und ohne Einrichtung (`cycle_settings` wird nicht gelesen; Planprüfung c1-4/c1-6). Ein eigenes Symptom einer anderen Spielerin wird angenommen (ath-w9fe).
4. Kein Fehler, nur zur Kenntnis: Ungültige Mengenposten führen auch bei `menstruation: false` zur Absage, obwohl sie dann gar nicht geschrieben würden.
- `ladeZyklusCheckin` verwirft Lesefehler (bekannt). Das liegt im Lader und ist nicht Teil dieses Tests.

Questions raised: none. Die Gesundheitsdaten im Test sind erfunden (Demo-Kennungen, keine echten Werte). Vorschlag für das Tracking (der Lead entscheidet): Befund-Beads für die Punkte 1 und 2 oben, Klasse h, `Files: src/app/training/wellness/tages-actions.ts`.

Blockers: none

Blocked tool calls: none

Leftovers: `scripts/test-zyklus-morgencheck-vorher.mjs` ist ungetrackt und bleibt für den Commit des Leads liegen. Sonst ist im Worktree nichts geändert (`git status --short` zeigt nur diese Datei). Die Scratch-Dateien oben bleiben für den Lead.

## Backend report — ath-dc3 (Durchgang 2: Umbau und neue Aktion)

Did:
- Neu `src/lib/cycle/tag.ts` (rein):
  - `pruefeZyklusTag(z)`: die Prüfung des Zyklusteils, aus `saveTagescheckin` herausgezogen. Reihenfolge und Sätze sind Wort für Wort die des Morgen-Checks.
  - `zyklusTagFormFehler(z)`: Formprüfung, nur für die neue Aktion. Sie verlangt ein Objekt, `menstruation` als echtes boolean und Listen.
  - `zyklusAusFormular(werte)`: die eine Umrechnung `ZyklusWerte` → `TagesZyklus` (c1-7).
  - `zyklusWerteAusZeilen(checkin, symptome, posten)`: die eine Umrechnung der Zeilen in Formularwerte, von beiden Ladern gerufen.
  - Die Typen `TagesZyklus` und `TagesSymptom` stehen jetzt hier und nicht mehr in `tages-actions.ts`. Es gab keinen Importeur, der sie aus `tages-actions.ts` holte (grep).
- Neu `src/lib/cycle/nachtrag.ts` (rein):
  - `NACHTRAG_TAGE` = 120.
  - `nachtragFenster(heute)`: von heute − 120 bis gestern.
  - `nachtragDatumFehler(datum, heute)`: nimmt nur ein echtes Kalenderdatum über `lib/kalender.istKalenderdatum`, nicht heute, nicht die Zukunft, nicht älter als 120 Tage.
  - `vergesseneTage({ blutungstage, eintragstage, heute, hormonal })`: die Lücken-Regel nach c1-1 und c1-2. Die Starts kommen aus allen Blutungstagen über `deriveCycleStarts` selbst. Genannt werden die Tage, wenn jeder ohne Eintrag ist, es höchstens `MAX_BLUTUNGSTAGE` sind und alle im Zeitraum liegen. Bei hormoneller Verhütung gibt es keinen Hinweis (c1-8).
  - `vergesseneTageSatz(v)` und `nachtragListe(heute, tage)` (121 Tage, neueste zuerst).
- Neu `src/lib/cycle/nachtragServer.ts`: `ladeZyklusTage(client, playerId, heute)` lädt in zwei Runden:
  - alle Blutungstage über `selectAll`, sortiert;
  - die Einträge des Zeitraums mit `gte`/`lte` und `limit(NACHTRAG_TAGE + 1)`;
  - die eigenen Symptome über `selectAll`, nach `id`, dann nach `created_at` sortiert;
  - danach Symptome und Posten der Tage über `selectIn`.

  Jeder Lesefehler führt zu `{ fehler }`, nie zu einer halben Liste.
- `src/lib/cycleFlags.ts`: neue Konstante `MIN_ZYKLUSLAENGE` = 21, die `evalCycleLength` jetzt liest. Der Wert ist gleich; `deriveCycleStarts` und die Ampel sind sonst unverändert.
- `src/lib/cycle.ts`: `zyklusFreigeschaltet(p)` (Rolle player und weiblich) und `istEingerichtet(settings)` (c1-6).
- `src/app/training/wellness/tages-actions.ts`:
  - `saveTagescheckin` ruft `pruefeZyklusTag` vor `schreibAktion`.
  - Den Zyklusteil schreibt das neue, nicht exportierte `schreibeZyklusTag(s, supabase, playerId, datum, z)`, mit denselben Schrittnamen wie vorher. Die Wellness wird weiter zuerst geschrieben, die Wirkung ist gleich.
  - Neu ist die Aktion `saveZyklusTag(kontoId, datum, zyklus)`. Ihre Reihenfolge: `requireUser`, dann Kontovergleich, `zyklusFreigeschaltet`, die Sperre wie im Morgen-Check (`verfahrenSperre`, gleiche Textform), Datum, Form, `pruefeZyklusTag`, Einrichtung lesen (ein Lesefehler wird als Lesefehler gesagt), dann `schreibAktion("saveZyklusTag", …)`.
  - Geschrieben wird mit `me.id`. Danach wird nur `/training/zyklus` neu geladen.
- `src/app/training/wellness/daten.ts`:
  - `ladeZyklusCheckin(supabase, profile, today)` gibt jetzt `{ daten: ZyklusCheckin | null, fehler: string | null }` zurück. Es prüft jedes `error` (Einrichtung, Check-in, eigene Symptome, Symptome, Posten) und nutzt `zyklusFreigeschaltet` und `istEingerichtet`.
  - `ladeMorgenCheck` braucht jetzt `role` im Profil (beide Aufrufer übergeben das Profil aus `requireUser`). Es reicht `zyklus.fehler` als `ladefehler` weiter.
  - `MorgenCheckDaten.zyklus` hat dieselbe Form wie vorher (`ZyklusCheckin | null`), und `morgenCheckProps` ist unverändert.
- `src/app/training/zyklus/actions.ts`: Die private Kopie von `zyklusFreigeschaltet` ist gelöscht und wird jetzt aus `@/lib/cycle` importiert. Der unbenutzte Import von `Profile` ist entfernt, sonst nichts geändert. **Pfad-Erweiterung:** Der Lead hat sie auf meine Frage freigegeben (msg_8f979986dc25).
- `scripts/test-konto-der-seite.mjs`: neuer Fall `saveZyklusTag` (gestern nach Berliner Tag) in B, B2 und C, dazu die Gegenproben Z, S, N und M2.
  - Neue Gegenprobe „E saveZyklusTag: Vergleich nach dem Lesen der Einrichtung“, laut Plan „Controls per layer“.
  - Der Kopf nennt die neue Aktion.
  - An den bestehenden Erwartungen ist nichts geändert.
- Neu `scripts/test-zyklus-nachtrag.mjs`, 185 Prüfungen in vier Teilen plus 25 Gegenproben im Speicher:
  - R: Regeln.
  - A: die Aktion, gegen eine Zustands-Attrappe mit Uhr.
  - L: der Lader des Zeitraums.
  - D: der Lader des Morgen-Checks.
- `ARCHITEKTUR.md`: zwei Zeilen im Abschnitt Zyklus („Ein Zyklustag …“ und „Welche früheren Zyklustage …“).
- Scratch: `gegenproben-2.mjs`, `fassungen-2/00…03-*.ts` (je eine eigene Kopie), `gegenproben-2-ergebnis.txt`.

Why:
- Prüfung und Schreiben sind zwei Teile (c1-4). `pruefeZyklusTag` ist rein und steht in beiden Aktionen vor dem ersten Schreiben. `schreibeZyklusTag` steht nicht exportiert in der `"use server"`-Datei; dort fängt Teil C von `test-konto-der-seite` jeden weiteren Export.
- Geschlecht, Einrichtung und Datum prüft nur `saveZyklusTag`. Der Morgen-Check nimmt weiter einen Zyklusteil ohne diese Prüfungen an; das hält Teil H des Festhalte-Tests fest. Die beiden Eigenheiten aus Durchgang 1 (Stärke neben gültigen Posten, „toString“) übernimmt `pruefeZyklusTag` unverändert, so wie es der Auftrag festlegt.
- Ein Lesefehler im Morgen-Check wird zum `ladefehler`. Seite und Blatt zeigen dann schon heute den Satz „Konnte nicht geladen werden (Zyklus: …)“ statt des Formulars. Damit kann Speichern nichts löschen, ohne Änderung an `MorgenCheck.tsx` (c1-3). Den Preis dafür nenne ich unter Questions raised.
- Der Lader des Zeitraums liefert alle Blutungstage mit. Ampel und Hinweis können dadurch aus derselben Menge rechnen (c1-2), und die eigene Abfrage `mens` der Seite kann wegfallen.
- Für die Lücken-Regel reichen die Einträge des Zeitraums. Ein Hinweis entsteht nur, wenn alle Lückentage im Zeitraum liegen, und dann sind ihre Einträge bekannt. Die Abfrage „Fenster plus 21 Tage davor“ aus c1-2 ist deshalb nicht nötig.

Evidence:
- `npx tsc --noEmit`: Ausgang 0, keine Meldung, auch nach der Änderung an `zyklus/actions.ts`. **Am Frontend wird `tsc` nicht rot:** Die Form von `MorgenCheckDaten` und `morgenCheckProps` ist gleich geblieben, und beide Aufrufer von `ladeMorgenCheck` übergeben das ganze Profil (mit `role`).
- `node scripts/test-zyklus-morgencheck-vorher.mjs`: `OK – 298 Pruefungen gruen (echte Aktionsdatei)`. `git diff --stat 57ebc8a -- scripts/test-zyklus-morgencheck-vorher.mjs` gibt nichts aus, die Datei ist unverändert.
- Kaputte Fassungen der umgebauten Aktionsdatei gegen den Festhalte-Test, über `TAGES_AKTIONEN_DATEI` (`gegenproben-2.mjs`; die FAIL-Zeilen sind gelesen):
  - 00 unverändert → Ausgang 0, `OK – 298`.
  - 01 „Zyklusprüfung nach dem Schreiben der Wellness“ → Ausgang 1, 93 rot. Rot werden „kein Schreibzugriff, gelesen höchstens der Schalter“, „Welt unverändert“ und „nichts neu geladen“ bei jeder Absage des Zyklusteils, zum Beispiel `A Posten Produkt unbekannt: …` und `A Symptomstärke 0: …`. Das ist dieselbe Zahl wie in Durchgang 1. Meine erste Erwartung, dass auch `A Wellness ungültig und Zyklus ungültig` rot wird, war falsch: Ungültige Wellness bricht vor jedem Schreiben ab. Ich habe die Erwartung korrigiert, nicht den Code.
  - 02 Schrittname „Symptome schreiben“ geändert → genau 1 rot: `G Symptome schreiben scheitert: Meldung`.
  - 03 Zyklusteil ohne `await` geschrieben → 21 rot, darunter `B Symptome des Tages` und `G Zyklus-Check-in schreiben scheitert: Meldung`.
- `node scripts/test-konto-der-seite.mjs`: `OK – 749 Pruefungen gruen` (vorher 676, vier davon rot wegen des neuen Exports, wie erwartet). Mit ZEIGE=1 gelesen:
  - „Z saveZyklusTag: Regel nicht gerufen“: 42 rot.
  - „Z … Kennung aus der Eingabe“: 10 rot, darunter `saveZyklusTag fremde Kennung: beide Konten unverändert`.
  - „S … Vergleich nach dem Schalter“ und „E … Vergleich nach dem Lesen der Einrichtung“: je 12 rot, nur „keine Tabelle angefasst, kein Client …“.
  - „N Nachtrag: nach dem Schreiben“: 32 rot.
  - „M2 saveZyklusTag: Schalter gelesen, Sperre übergangen“: genau die 4 Prüfungen „Schalter aus“.
- `node scripts/test-zyklus-nachtrag.mjs`: `OK – 185 Pruefungen gruen`, Ausgang 0, auch mit `TZ=Pacific/Kiritimati` und `TZ=America/Los_Angeles`. Je Gegenprobe die Prüfung, die rot wird (ZEIGE=1, Namen gelesen):
  - Plan-Regel wörtlich („jeder Tag ohne Eintrag zwischen zwei Starts“) → `R Lücke: „keine Blutung“ dazwischen → kein Hinweis`, `R Lücke: echter kurzer Zyklus, 13 Tage ohne Eintrag → kein Hinweis` (7 rot).
  - „keine Blutung“ als Lücke → die drei Prüfungen mit „keine Blutung“ und „Eintrag am Vortag“.
  - Starts nur aus dem Zeitraum → `R Lücke: Start vor dem Zeitraum zählt (Länge 22) → kein Hinweis`.
  - hormonell nicht ausgenommen → `R Lücke: hormonell → kein Hinweis` (genau 1).
  - mehr als 7 Tage → `R Lücke: Lücke 8 Tage …`, `… 13 Tage …`.
  - Tage vor dem Zeitraum → `R Lücke: Lücke ganz vor …`, `… beginnt vor …`.
  - Abstand 21 als kurz → `R Lücke: Abstand genau 21 → kein Hinweis` (genau 1).
  - unterer Rand, heute − 120 abgelehnt → `R Datum heute−120`, `A unterer Rand heute−120: angenommen`.
  - unterer Rand, heute − 121 angenommen → `R Datum heute−121`, `A heute−121: Absage`.
  - oberer Rand, heute angenommen → `R Datum heute`, `A heute: Absage`.
  - oberer Rand, gestern abgelehnt → `R Datum gestern`, `A Erfolg gestern: Antwort`.
  - nur das Muster geprüft → `R Datum 30. Februar`, `A kaputtes Datum: Absage`.
  - Tag aus der UTC-Uhr → `A Berliner Tag, Winter 23:30 UTC (00:30 MEZ): der 29. ist gestern`, `… der 31.08. ist zu alt`, `… Sommer 22:30 UTC …` (4 rot). Bei 22:30 UTC im Winter bleibt es grün, wie zu erwarten.
  - Geschlecht nicht geprüft → `A Spieler: …`, `A Betreuerin: „Nicht verfügbar.“, kein Zugriff`.
  - Lesefehler der Einrichtung als „nicht eingerichtet“ → `A Einrichtung nicht lesbar: …` (genau 1).
  - Einrichtung nicht geprüft → die beiden Prüfungen „nicht eingerichtet“.
  - Prüfung des Zyklusteils erst beim Schreiben → `A Symptomstärke 9: kein Schreibzugriff, gelesen nur der Schalter`, `A Blutung ohne Angabe: kein Schreibzugriff …`. Die Absage selbst kommt hier auch nach dem Schreiben noch, darum ist `A Symptomstärke 9: Absage` grün. Meine erste Erwartung dazu war falsch und ist korrigiert.
  - Form nicht geprüft → `A kein Zyklusteil: Absage`, `A menstruation als Text: Absage`.
  - Datum nicht benutzt → `A Erfolg gestern: Zyklustag am Datum …`.
  - Lader, „Fehler wird zu kein Eintrag“ → `L Fehler beim Lesen: Tage des Zeitraums → Fehler, keine Liste` (genau 1).
  - Lader, Symptomfehler verschluckt → `L … Symptome der Tage …` (genau 1).
  - Lader ohne untere Grenze → `L Tage: nur der Zeitraum …`.
  - Morgen-Check, Lesefehler der Einrichtung als „nicht eingerichtet“ → `D Fehler beim Lesen: Einrichtung …` (genau 1).
  - Morgen-Check, Symptomfehler verschluckt → `D … Symptome …`, `D Morgen-Check: Lesefehler … wird zum Ladefehler der Seite`.
  - Fehler nicht an die Seite weitergegeben → `D Morgen-Check: …` (genau 1).
- `node scripts/test-zuruecknehmen.mjs`: `OK – 287 Pruefungen gruen`, Ausgang 0. `node scripts/test-zyklus-zuruecknehmen-vorher.mjs`: `OK – 50 Pruefungen gruen`, Ausgang 0. Beide liefen nach der Änderung an `zyklus/actions.ts`. Keiner sucht den Text der privaten Funktion. Die zwei Zeilen „Server-Action Nebenschritt fehlgeschlagen: setCycleAccess …“ sind Protokollausgaben der Fälle mit scheiterndem Protokoll; der Ausgang ist trotzdem 0.
- `node scripts/check.mjs zyklus` → `GRUEN – tsc und 5 Testskripte` (zyklus-freigabe, zyklus-morgencheck-vorher, zyklus-nachtrag, zyklus-zuruecknehmen-vorher, zyklusflaggen).
- `node scripts/check.mjs konto-der-seite` → `GRUEN – tsc und 1 Testskripte`.
- `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte`. Kein Budget hat sich geändert: Keine Seite ruft den neuen Lader schon, und `daten.ts` stellt dieselben Abfragen.
- `node scripts/check.mjs nachtrag` → GRUEN, 2 Skripte. Das sind `test-zyklus-nachtrag.mjs` und das ältere `test-nachtrag.mjs` (Training von gestern, ath-9bs, ein anderes Thema).
- `node scripts/check.mjs zuruecknehmen` → GRUEN, 2 Skripte.
- Nicht gelaufen: der volle `check.mjs` (laut Auftrag), `next build`, Datenbank, App, device.
- Leser und Aufrufer, mechanisch gesucht (Familie „halb umgestellt“):
  - `saveTagescheckin` ruft nur `MorgenCheck.tsx:220`.
  - `ladeMorgenCheck` rufen `wellness/page.tsx:11` und `@blatt/(.)wellness/page.tsx:19`; beide übergeben das Profil aus `requireUser`.
  - `ladeZyklusCheckin` ruft nur `daten.ts`.
  - `zyklusFreigeschaltet` steht jetzt einmal, in `lib/cycle`, gerufen von `zyklus/actions.ts` (4×), `tages-actions.ts` und `daten.ts`.
  - **Offen für frontend:** `zyklus/page.tsx:26` (`profile.gender !== "female"`; Rolle davor in Zeile 24, gleichwertig) und `zyklus/page.tsx:43` (`s?.contraceptive_use != null` → `istEingerichtet(s)`).
  - Nicht dieselbe Frage, nicht geändert: `app/training/layout.tsx:30` (Reiter nur nach Geschlecht), `lib/cycleFlagsServer.ts:79`, `lib/cycle/freigabeServer.ts:93`, `admin/progress/vbg/export-actions.ts:302,560`. Dort geht es um das Geschlecht einer anderen Person, gelesen von den Betreuern.

Schnittstelle für frontend:
- **Zyklus-Seite** (`src/app/training/zyklus/page.tsx`):
  - `ladeZyklusTage(supabase, profile.id, today)` aus `@/lib/cycle/nachtragServer` ins vorhandene `Promise.all` nehmen. Die Antwort: `{ fehler: string }` oder `{ fehler: null, blutungstage: string[], tage: { datum, werte: ZyklusWerte }[], customSymptoms: { id, label }[] }`. Bei `fehler` einen Satz zeigen, keine Liste, keinen Hinweis.
  - **Vorschlag:** `computeCycleStatus({ menstruationDates: blutungstage, … })` aus derselben Antwort rechnen und die eigene Abfrage `mens` (Zeile 103) streichen. Dann rechnen Ampel und Hinweis aus derselben Menge, und die Seite spart eine Runde. Heute verwirft diese Abfrage ihren Fehler (`{ data: mens }`).
  - Liste: `nachtragListe(today, tage)` aus `@/lib/cycle/nachtrag` liefert 121 Einträge `{ datum, status: "blutung" | "keine_blutung" | "kein_eintrag", istHeute, werte }`. Der Eintrag mit `istHeute` führt zum Morgen-Check; die ersten 14 Einträge zeigen, den Rest auf Tippen.
  - Hinweis: `vergesseneTage({ blutungstage, eintragstage: tage.map((t) => t.datum), heute: today, hormonal })`, wobei `hormonal` derselbe Wert ist wie für die Ampel. Je Eintrag den Satz aus `vergesseneTageSatz(v)` zeigen, z. B. „Hast du vom 04.12. bis 06.12. geblutet? Ohne Eintrag zählt die App ab dem 07.12. einen neuen Zyklus.“. Bei hormoneller Verhütung ist die Liste schon leer.
  - Zeile 26/43: `zyklusFreigeschaltet(profile)` und `istEingerichtet(s)` aus `@/lib/cycle` statt der eigenen Bedingungen.
- **Formular je Tag:** `CycleFields` mit `key={`${kontoId}-${datum}`}` und den Werten `werte ?? LEERE_ZYKLUSWERTE`; die eigenen Symptome kommen aus `customSymptoms`. Gespeichert wird mit `saveZyklusTag(kontoId, datum, zyklusAusFormular(werte))` aus `@/app/training/wellness/tages-actions` und `@/lib/cycle/tag`. Antwort `{ ok, message }`. Die Sätze:
  - Erfolg: „Eintrag für TT.MM. gespeichert.“
  - Datum: „Den heutigen Tag trägst du im Morgen-Check ein.“, „Ein Tag in der Zukunft lässt sich nicht eintragen.“, „Nachtragen geht nur für die letzten 120 Tage.“, „Ungültiges Datum.“
  - Zugang: „Nicht verfügbar.“, „Bitte zuerst unter „Zyklus“ deine Verhütung angeben.“, „Einrichtung konnte nicht geladen werden (…). Nichts wurde gespeichert.“
  - Form: „Kein Zyklus-Eintrag übergeben.“, „Der Zyklus-Eintrag ist unvollständig.“
  - die Sätze von `pruefeZyklusTag`, der Satz der Sperre, `ANDERES_KONTO_SATZ` und das Teilprotokoll (`Teilweise gespeichert: …`).

  Neu geladen wird `/training/zyklus` auch nach einem Fehler.
- **Morgen-Check** (`MorgenCheck.tsx:229-237`): Die Umrechnung im JSX durch `zyklusAusFormular(zyklus)` ersetzen, mit `p.zyklus ? … : null` drumherum. Die Wirkung ist gleich, der Festhalte-Test bewacht sie über die Aktion. Für den Lesefehler ist nichts zu tun, die Seiten zeigen `d.ladefehler` schon.
- **Ladezeit:** Der Lader hat intern zwei Runden und fünf Abfragen (2× `selectAll`, 1× `.from` mit `limit`, 2× `selectIn`). Das Budget `/training/zyklus` (6 Runden, 17 Abfragen, 12 ohne Riegel) ändert sich mit dem Einbau. Die Zeile in `scripts/ladezeit/budget.json` zieht nach, wer die Seite ändert, mit Begründung.

Questions raised:
- Ein Lesefehler im Zyklusteil sperrt jetzt den ganzen Morgen-Check, auch die Wellness: Es gibt einen Satz statt des Formulars, und nichts lässt sich speichern. Vorher öffnete das Formular leer, und Speichern konnte Symptome und Posten löschen. Möchte HG nur den Zyklusteil gesperrt haben? Dann brauchen `MorgenCheckDaten` ein eigenes Feld und `MorgenCheck.tsx` einen Zweig (frontend). → offen, für den Lead.
- `zyklusAusFormular` macht aus „nicht beantwortet“ (`menstruation: null`) „keine Blutung“, wie der Morgen-Check seit v1.99.1. Beim Nachtragen würde ein Tag „kein Eintrag“, der ohne Antwort gespeichert wird, zu „keine Blutung“. Danach nennt der Hinweis ihn zu Recht nicht mehr, aber die Angabe hat niemand gemacht. Vorschlag: Das Formular sperrt Speichern, bis die Blutungsfrage beantwortet ist (frontend). → offen.
- Art. 9: Die Zyklus-Seite gibt die Einträge der letzten 120 Tage samt Symptomen und Mengen an eine Client-Komponente der Athletin selbst. Es geht keine fremde Person, keine neue Leseberechtigung. Ein Nachtrag färbt die Ampel bei den freigegebenen Betreuern rückwirkend um, ohne Spur außer `updated_at`. Das steht schon im Plan unter „Offen“ (HG: Markierung später, ath-pz7.35).

Blockers: none

Blocked tool calls:
- Ein Bash-Aufruf mit mehreren Befehlen, darunter `git stash list` → vom Plugin-Hook `git_lead_only` abgelehnt („git is reserved for the team lead … stash“). Ich hatte `git stash list` ohne Not angehängt; der Aufruf lief gar nicht. → Danach habe ich die Testläufe, `git diff --stat 57ebc8a -- …` und `git status --short` einzeln laufen lassen, ohne stash. Ich habe nichts zurückgesetzt und nichts über git geschrieben.
- Sonst none.

Tracker (Vorschlag, der Lead entscheidet):
- Befund h, `Files: src/app/training/zyklus/actions.ts`: `STANDARD_SYMPTOM_LABEL` wird importiert, aber nicht benutzt, seit `saveCycleCheckin` in v1.99.1 entfernt wurde. Ich habe es nicht angefasst; der Lead hatte „sonst nichts in dieser Datei“ vorgegeben.
- Keine neuen Befunde der Klassen a, b oder c.

Leftovers: Im Worktree sind die Dateien oben geändert bzw. neu (ungetrackt `scripts/test-zyklus-nachtrag.mjs`, `src/lib/cycle/nachtrag.ts`, `src/lib/cycle/nachtragServer.ts`, `src/lib/cycle/tag.ts`); sonst ist nichts gelaufen und nichts übrig. Im Scratch-Ordner bleiben `gegenproben-2.mjs`, `gegenproben-2-ergebnis.txt` und `fassungen-2/` für den Lead.

## Frontend report — ath-dc3 (Durchgang 1)

Did:
- **Neu `src/components/cycle/DeineEintraege.tsx`** (Client-Komponente, schlichte Liste aus vorhandenen Bauteilen: `card`, `Feedback`, `CycleFields`, `btn-primary`/`btn-secondary`):
  - Überschrift „Deine Einträge“, darunter die Hinweise (amber, `Feedback type="hinweis"`), dann die Tage neueste zuerst, je Tag „Blutung“, „keine Blutung“ oder „kein Eintrag“.
  - Zuerst 14 Tage, darunter „Ältere Tage anzeigen (107)“. Die 107 sind die Länge der Liste (121) minus 14, aus dem Browser gelesen.
  - „Heute“ ist ein Link zum Morgen-Check (`/training/wellness`), kein Formular.
  - Tippen auf einen anderen Tag klappt darunter `CycleFields` mit dem gespeicherten Stand auf. Es ist immer nur ein Tag offen. `TagFormular` hat `key={kontoId-datum}`, also eine neue Instanz je Konto und Tag.
  - Speichern: `saveZyklusTag(konto, datum, zyklusAusFormular(werte))` über `useZyklusAktion` aus `ZyklusAktionen`, also dieselbe Meldungsleiste am unteren Rand wie bei den anderen Bauteilen der Seite. Das Formular schließt nur bei `bestaetigt`. Bei einer Absage bleiben die Angaben stehen. Bei Erfolg steht der Satz der Aktion („Eintrag für 27.12. gespeichert.“) grün über der Liste.
  - **Speichern bleibt gesperrt, bis die Blutungsfrage beantwortet ist** (Entscheidung Lead). Neben dem Knopf steht, was fehlt: „Es fehlt: Menstruation“ oder „Es fehlt: Tagesmenge“, mit derselben Prüfung wie im Morgen-Check (`blutungAngabeFehlt`). Danach heißt der Knopf „Eintrag für TT.MM. speichern“.
- **`src/components/training/CycleFields.tsx`**: neue optionale Eigenschaft `frage`, Vorgabe „Menstruation heute?“. Beim Nachtragen steht dort „Menstruation am 24.12.?“. Der Morgen-Check ist unverändert.
- **`src/app/training/zyklus/page.tsx`**:
  - `zyklusFreigeschaltet(profile)` und `istEingerichtet(s)` statt der eigenen Bedingungen. Die Rollenprüfung davor (Umleitung auf `/admin/monitoring`) bleibt, ihr Ziel ist ein anderes.
  - `ladeZyklusTage` steht im vorhandenen `Promise.all`, nur wenn die Spielerin eingerichtet ist. Die eigene Abfrage `mens` ist gestrichen.
  - Ampel (`computeCycleStatus`), Liste (`nachtragListe`) und Hinweis (`vergesseneTage` → `vergesseneTageSatz`) rechnen aus derselben Antwort.
  - Bei einem Lesefehler steht nur ein Satz („Dein Zyklus und deine Einträge konnten nicht geladen werden. Es wurde nichts verändert. Bitte lade die Seite neu.“). Es gibt dann keine Ampel, keine Liste, keinen Hinweis. Der Fehlertext geht mit `console.error` ins Serverprotokoll, ohne Werte (Tabellenname und Meldung des Servers).
- **`src/components/training/check/MorgenCheck.tsx`**: die Umrechnung im JSX ist durch `p.zyklus ? zyklusAusFormular(zyklus) : null` ersetzt. Sonst nichts geändert, auch kein Zweig für den Lesefehler. Dort bleibt es beim `ladefehler` des Backends, wie vom Lead entschieden.
- **`scripts/ladezeit/budget.json`**, nur die Zeilen von `/training/zyklus`: Runden 6 → 5, Abfragen 17 → 21, ohne Riegel 12 → 11. Begründung: die Abfrage `mens` fällt weg (−1 Runde, −1 Abfrage, −1 ohne Riegel); der Lader bringt 5 Abfragen (2× `selectAll`, 1× `.from` mit `limit`, 2× `selectIn`) und 0 ohne Riegel, innerhalb des vorhandenen `Promise.all`. Gerechnet: 17 − 1 + 5 = 21.

Why:
- Plan „Frontend“: schlichte Liste, Hinweis über der Liste, ein Formular je Tag, ein Satz bei Lesefehler. Die Seite bekommt mit ath-pz7.35 ein neues Design. Darum keine eigene Gestaltung, kein Varianten-Durchgang (HG hat die schlichte Liste bei Gate A freigegeben).
- Der Hinweis steht nur, wenn der Lader ohne Fehler geantwortet hat. Eine Ampel aus einer halben Menge sähe aus wie ein Ergebnis (Satz 2).

Evidence:
- `npx tsc --noEmit`: Ausgang 0, keine Meldung.
- `node scripts/check.mjs zyklus`: `GRUEN – tsc und 5 Testskripte`.
- `node scripts/check.mjs ladezeit`: erst ROT, mit genau diesen zwei Zeilen: `/training/zyklus: runden 5, Budget 6 – besser` und `ohneRiegel 11, Budget 12 – besser`. Nach `node scripts/test-ladezeit.mjs --budget` und Zurücksetzen der fremden Zeilen (siehe unten) `GRUEN – tsc und 1 Testskripte`.
- `npx next build`: Ausgang 0, kein Typfehler, `/training/zyklus` 5.14 kB / **First Load JS 108 kB**. Den Wert vor der Änderung habe ich nicht gemessen (kein Vorher-Bau), also keine Vorher/Nachher-Zahl dafür.
- `npx next lint`: **nicht gelaufen.** Das Projekt hat keine ESLint-Konfiguration. Der Befehl fragt interaktiv „How would you like to configure ESLint?“, ich habe ihn abgebrochen. Er hat nichts angelegt (`git status`: nur meine vier Änderungen und die neue Datei). Der Build meldet „Skipping linting“.
- Meine eigene Ansicht (Dev-Server auf 3117, eigenes Browserprofil, iPhone-12-Ansicht, Konto `athletin` über `scripts/device-sign-in.sh`):
  - Die Seite lädt, die Ampel zeigt wie zuvor „Unauffällig“, 28 Tage Letzte Länge. Ob sie auf den Tag genau wie vor der Änderung rechnet, habe ich nicht gegen den alten Stand gelegt. Die Menge der Blutungstage ist dieselbe Abfrage-Art, aber ich habe sie nicht verglichen.
  - Die Liste zeigt 14 Tage, „Ältere Tage anzeigen (107)“, Heute mit Link „Morgen-Check“.
  - Do 24.12. (Blutung) öffnet mit Ja gesetzt und dem gespeicherten Stand. Die Frage heißt „Menstruation am 24.12.?“.
  - Mo 28.12. (kein Eintrag) öffnet mit „Es fehlt: Menstruation“, der Knopf ist gesperrt. Nach „Ja“ steht dort „Es fehlt: Tagesmenge“.
  - Neubeginn je Tag: Mo 28.12. mit „Ja“ angetippt, dann So 27.12. geöffnet → leeres Formular, „Es fehlt: Menstruation“. Kein Wert des vorigen Tages.
  - Speichern: So 27.12. mit „Nein“ gespeichert → Zeile zeigt „keine Blutung“, grüne Zeile „Eintrag für 27.12. gespeichert.“, Formular zu.
- **Nicht gesehen:**
  - Den Hinweis „Hast du am … geblutet?“. Die Start-Daten für einen vergessenen Tag gibt es nicht, und ich darf keine Einträge löschen. Die Demo-Athletin hat an Fr 18.12. „kein Eintrag“, aber am Tag davor und danach „keine Blutung“. Das ist richtig kein Hinweis (die Regel nennt solche Tage nicht).
  - Den Lesefehlersatz (kein Weg, den Lader lokal zu zerbrechen, ohne die Datenbank anzufassen).
  - iPad, Desktop, Android, Hell-Ansicht, Bernsteinfarbe des Hinweises im Bild.
  - Den Morgen-Check im Browser. Seine Änderung ist die eine Zeile `zyklusAusFormular`; das Verhalten bewacht `test-zyklus-morgencheck-vorher` (in `check.mjs zyklus` grün).
- Mechanische Suche nach Lesern (Familie „halb umgestellt“):
  - `contraceptive_use != null` kommt in `src/` nur noch in `lib/cycle.ts` vor (`istEingerichtet` und ein Kommentar des Backends).
  - `gender === "female"` / `!== "female"` bleibt in `training/layout.tsx:30` (Reiter nur nach Geschlecht), `cycleFlagsServer.ts:79`, `freigabeServer.ts:93`, `export-actions.ts:302,560`: andere Frage, wie vom Backend schon festgestellt, nicht geändert.
  - Die Umrechnung `menstruation: zyklus.menstruation === true` aus dem Morgen-Check steht nirgends mehr (nur noch in `lib/cycle/tag.ts`).
  - `CycleFields` rufen nur `MorgenCheck.tsx` und `DeineEintraege.tsx`. Die neue Eigenschaft `frage` hat eine Vorgabe, der Morgen-Check merkt nichts.
  - Die gestrichene Abfrage `mens`: Keine andere Stelle der Seite las sie.
- Vom Lauf in die Datenbank (siehe auch „geschrieben“ unten): ein Eintrag.

Geschrieben in die lokale Datenbank, über die App, nur das Konto `demo_alina.krause81` (Rolle athletin):
- `cycle_checkins`: ein Eintrag für **27.12.2026, „keine Blutung“** (Menstruation nein, keine Menge, keine Symptome, keine Notiz). Vorher war dieser Tag „kein Eintrag“. Das ändert Ampel und Hinweis dieser Athletin nicht; der Lead sollte es wissen, wenn er sie für den Device-Durchgang zurücksetzt.
- Sonst nichts. Do 24.12. habe ich nur geöffnet und mit „Abbrechen“ geschlossen (das Formular war nie gespeichert).

Questions raised:
- Zur Ladezeit: Der Lauf von `node scripts/test-ladezeit.mjs --budget` hat auch die Zeilen **dreier fremder Seiten** geändert, die ich nicht angefasst habe: `/admin/live/[dayId]` Abfragen 22 → 24, `/nickname` 2 → 3, `/training/[dayId]` 17 → 18, dazu die Summen (Abfragen 741 → 751). Runden und ohne Riegel dieser Seiten sind gleich geblieben, darum wird `check.mjs ladezeit` nicht rot. Das liegt an Code, den ich nicht geändert habe (vermutlich schon vor meinem Durchgang auf dem Zweig). Ich habe diese Zeilen auf den alten Stand zurückgesetzt, damit nur `/training/zyklus` in meinem Diff steht. Eine Frage an den Lead: Wer zieht die drei Seiten und die Summen nach? Vorschlag: der Lead einmal am Ende mit `--budget`, und der Grund steht in der Antwort.
- Das gemeinsame Zeichnen: `CycleFields` merkt sich seine eigenen Symptome (`customs`) nur beim Aufklappen. Legt die Athletin in einem nachgetragenen Tag ein eigenes Symptom an und öffnet danach einen anderen Tag, steht es dort erst nach dem Neuladen der Seite. Das Symptom selbst ist gespeichert (`addCustomSymptom`). Für den MVP so gelassen; wenn es stört, eine Zeile im Lader der Seite (`router.refresh()` nach dem Anlegen), nicht mein Pfad.
- Gedacht, aber nicht gebaut (Umfang): Ein Knopf am Hinweis, der den ersten genannten Tag aufklappt. Liegt der Tag weiter als 14 Tage zurück, muss die Athletin heute zuerst „Ältere Tage anzeigen“ tippen. Der Hinweis nennt das Datum, die Liste ist nach Datum sortiert. Als Befund h oder zu ath-pz7.35.
- Art. 9 / Datenschutz: Die Komponente bekommt die Einträge der letzten 120 Tage samt Symptomen und Mengen (nur der eigenen Athletin, schon im Backend-Bericht benannt). Im Protokoll steht nur der Fehlertext des Laders (Tabellenname, Meldung), keine Werte. Kein neues Anliegen.

Blockers: none

Blocked tool calls:
- `npx next lint` → keine Hinweis-Sperre, sondern eine interaktive Rückfrage (ESLint nicht eingerichtet); ich habe ihn dort abgebrochen und nichts angelegt. Nicht umgangen, nicht ersetzt.
- Sonst none. Mein Aufruf `python3 - <<'EOF' … EOF` für zwei Textersetzungen in `zyklus/page.tsx` wurde nicht blockiert, ich hätte aber `Edit` nehmen sollen; die Änderung steht im Diff und ist geprüft (`tsc` grün).

Tracker (Vorschlag, der Lead entscheidet):
- Befund h, `Files: scripts/ladezeit/budget.json` — Abfragen von `/admin/live/[dayId]`, `/nickname`, `/training/[dayId]` und die Summen stehen nicht mehr richtig im Budget; `test-ladezeit` prüft nur Runden und ohne Riegel.
- Befund h, `Files: package.json, .eslintrc*` — `next lint` ist nicht eingerichtet, `next build` überspringt Linting.
- Befund h, `Files: src/components/training/CycleFields.tsx` — eigene Symptome eines Tages erscheinen in einem anderen Tag erst nach dem Neuladen (siehe oben).
- Keine Klasse a, b oder c.

Leftovers:
- Geändert: `scripts/ladezeit/budget.json` (nur `/training/zyklus`), `src/app/training/zyklus/page.tsx`, `src/components/training/CycleFields.tsx`, `src/components/training/check/MorgenCheck.tsx`. Neu, ungetrackt: `src/components/cycle/DeineEintraege.tsx`.
- Server auf Port 3117 gestoppt (Port frei, mit `lsof` geprüft), Tab geschlossen, mein Browserprofil gelöscht. In der lokalen Datenbank bleibt der Eintrag vom 27.12. (siehe oben). Im Scratch-Ordner liegt nur dieser Bericht.

## Backend report — ath-dc3 (Durchgang 3: Lesefehler sperrt nur den Zyklusteil)

Did:
- `src/app/training/wellness/daten.ts`:
  - `MorgenCheckDaten` hat das neue Feld `zyklusLadefehler: string | null`. Es steht neben `ladefehler` und neben `zyklus`. `zyklus: null` heißt weiter „nicht freigeschaltet oder nicht eingerichtet“. Bei einem Lesefehler ist `zyklus` ebenfalls null, und `zyklusLadefehler` sagt dann den Grund (Text `"Zyklus: <Meldung des Servers>"`).
  - `ladeMorgenCheck`: `ladefehler` = Fehler von Schalter (`monitoring_config`), Tageswerten (`wellness_entries`) oder HRV von heute. Wie vorher sperrt er das ganze Formular. `zyklus.fehler` geht nicht mehr in `ladefehler`, sondern in `zyklusLadefehler`, mit `zyklus: null`.
  - `morgenCheckProps` hat jetzt den Rückgabetyp `Omit<MorgenCheckProps, "imBlatt">` (Typ-Import aus `MorgenCheck.tsx`) und gibt `zyklusLadefehler` mit. **Deshalb ist `tsc` bis zum Frontend-Durchgang rot, an genau einer Stelle, und das ist gewollt** (siehe Evidence). Ohne die Typangabe fiele das neue Feld im Spread `{...morgenCheckProps(d)}` still weg, denn TypeScript prüft überzählige Felder in einem JSX-Spread nicht.
  - Kommentare an `MorgenCheckDaten`, `ladeMorgenCheck` und `ladeZyklusCheckin` sind nachgezogen. `ladeZyklusCheckin` selbst ist unverändert.
- `src/app/training/wellness/tages-actions.ts`: **nicht geändert.** Es war nicht nötig: `checkinSchreiben` schreibt den Zyklusteil nur bei `if (z)`. Mit `zyklus: null` fasst `saveTagescheckin` keine Zyklustabelle an.
- `scripts/test-zyklus-nachtrag.mjs`, Teil D: Der alte Fall „Lesefehler wird zum Ladefehler der Seite“ ist ersetzt. Die neuen Fälle:
  - Ohne Fehler: kein `ladefehler`, kein `zyklusLadefehler`, Zyklusteil da. Die Props haben einen Zyklusteil und `zyklusLadefehler: null`.
  - Spieler und „nicht eingerichtet“: `{ ladefehler: null, zyklus: null, zyklusLadefehler: null }`. So bleibt „nicht eingerichtet“ vom Lesefehler unterscheidbar.
  - Je ein Lesefehler in den fünf Zyklus-Abfragen (Einrichtung, Check-in, eigene Symptome, Symptome, Mengenposten) ergibt `{ ladefehler: null, zyklus: null, zyklusLadefehler: "Zyklus: kaputt" }`. Die Props bekommen `zyklus: null` und `zyklusLadefehler: "Zyklus: kaputt"`.
  - Je ein Lesefehler in Schalter, Tageswerten und HRV von heute ergibt `ladefehler: "kaputt"` und `zyklusLadefehler: null`.
  - **Speichern nach einem Zyklus-Lesefehler**, gegen dieselbe Welt. Der Zyklustag von heute ist dort Blutung mit Stärke 2, Notiz, einem Symptom und einem Mengenposten. Erst lädt `ladeMorgenCheck` (das Lesen der Symptome scheitert), dann wird `morgenCheckProps` gebildet. Dann ruft der Test `saveTagescheckin` mit dem Zyklusteil auf, so wie `MorgenCheck.tsx` ihn bildet (`p.zyklus ? zyklusAusFormular(...) : null`). Das ist nachgestellt, das Bauteil selbst läuft nicht (JSX). Geprüft: Die Antwort ist „Check-in gespeichert. Danke!“, die Wellness ist gespeichert (Summe 14 = 4+5+3+2, mit Node gerechnet). Der Zyklustag samt Symptom und Posten ist unverändert. Seit dem Speichern gibt es im Log keinen einzigen Zugriff auf eine `cycle_*`-Tabelle, und alle drei Zyklustabellen sind gleich wie vorher.
  - Fünf neue Gegenproben, eine alte („Fehler nicht an die Seite weitergegeben“) ist entfernt, weil sie das alte Verhalten verlangte. Der Kopf der Datei ist nachgezogen.
- `ARCHITEKTUR.md`, Zeile „Welche früheren Zyklustage …“: Der Satz „`ladeMorgenCheck` macht ihn zum `ladefehler`“ war falsch geworden. Jetzt steht dort das neue Verhalten, die Typbindung von `morgenCheckProps` und „29 Gegenproben“ statt 25 (gezählt mit Node aus dem Array `GEGENPROBEN`).

Why:
- HG 29.12.2026: Nur der Zyklusteil wird gesperrt. Die Sicherheit entsteht durch die Bauweise, nicht durch das Frontend: Bei einem Lesefehler ist `zyklus` null, und `MorgenCheck.tsx` schickt schon heute `zyklus: null`, wenn `p.zyklus` null ist. Auch ein Frontend, das das neue Feld übersieht, kann also nichts löschen. Es zeigt dann nur den Satz nicht.
- Ein eigenes Feld statt nur `zyklus: null`: Sonst sähe ein Lesefehler aus wie „nicht eingerichtet“ (Satz 2).
- Ein Feld statt eines Zweigs in der Vereinigung `zyklus` (etwa `{ ladefehler }`): Ein wahres Fehlerobjekt in `p.zyklus` ließe `p.zyklus ? zyklusAusFormular(zyklus) : null` einen Zyklusteil aus den leeren Werten bilden, also „keine Blutung“, und das würde Symptome und Posten löschen. `tsc` hätte nur die Lesestellen (`.initial`, `.customSymptoms`) gemeldet, nicht diese Zeile. Die gewählte Form ist sicher, auch wenn das Frontend unvollständig umstellt.
- `tsc` zwingt das Frontend über `morgenCheckProps`. Mehr geht ohne größeren Umbau nicht: Die Testskripte kompilieren kein JSX.

Evidence:
- `npx tsc --noEmit` → Ausgang 2, genau eine Meldung: `src/app/training/wellness/daten.ts(154,5): error TS2353: Object literal may only specify known properties, and 'zyklusLadefehler' does not exist in type 'Omit<MorgenCheckProps, "imBlatt">'.` Gegenprobe dazu: Ohne die Zeile `zyklusLadefehler: d.zyklusLadefehler,` läuft `tsc` mit Ausgang 0 und ohne Meldung. Die Typangabe selbst passt also zu allen übrigen Feldern. Danach habe ich die Zeile mit Edit wiederhergestellt, und `tsc` zeigt wieder dieselbe eine Meldung. **Grün wird es, sobald `MorgenCheckProps` das Feld `zyklusLadefehler: string | null` hat** (frontend).
- `node scripts/check.mjs zyklus` → `Typen … ROT`, `Tests (5) … ·····`, `ROT – 1 von 6 Pruefungen fehlgeschlagen`. Rot ist nur `tsc`, mit der Meldung oben. Alle fünf Testskripte sind grün: zyklus-freigabe, zyklus-morgencheck-vorher, zyklus-nachtrag, zyklus-zuruecknehmen-vorher, zyklusflaggen. Zweimal gelaufen, einmal vor und einmal nach der Änderung an ARCHITEKTUR.md.
- `node scripts/check.mjs konto-der-seite` → `Typen … ROT`, `Tests (1) … ·`, `ROT – 1 von 2`. Rot ist nur `tsc` mit derselben Meldung, das Testskript ist grün.
- `node scripts/test-zyklus-nachtrag.mjs` → `OK – 213 Pruefungen gruen`, Ausgang 0. Dasselbe mit `TZ=Pacific/Kiritimati`. Laut Bericht zu Durchgang 2 waren es vorher 185; die Zahl ist aus dem Bericht übernommen, nicht neu gezählt.
- `scripts/test-zyklus-morgencheck-vorher.mjs` ist unverändert: `git status --short` zeigt nur `ARCHITEKTUR.md`, `scripts/test-zyklus-nachtrag.mjs` und `src/app/training/wellness/daten.ts`. Grün lief es in `check.mjs zyklus`.
- `node scripts/test-belege.mjs` (liest ARCHITEKTUR.md) → `ok – Belege-Ratsche haelt (unbelegt 0 von 61 …)`.
- Gegenproben (Satz 4). Die Namen sind mit `ZEIGE=1` gelesen, nicht nur gezählt:
  - „Zyklus-Lesefehler wird zu `zyklus: null` ohne Fehlerfeld“ (`zyklusLadefehler: null`) → 10 rot: je Zyklus-Abfrage „… nur der Zyklusteil gesperrt, kein Ladefehler der Seite“ und „… Props ohne Zyklusteil, mit Zyklus-Ladefehler“.
  - „Zyklus-Lesefehler wird wieder zum Ladefehler der Seite“ (`?? zyklus.fehler` zurück in `ladefehler`) → 5 rot: je Zyklus-Abfrage „… nur der Zyklusteil gesperrt, kein Ladefehler der Seite“.
  - „Wellness-Lesefehler verschluckt“ (`fehlerVon(wellRes)` entfernt) → genau 1 rot: `D Morgen-Check, Lesefehler Wellness (Tageswerte): Ladefehler der Seite, nicht des Zyklus`.
  - „Props ohne Zyklus-Ladefehler“ (Zeile in `morgenCheckProps` entfernt) → 5 rot: je Zyklus-Abfrage „… Props ohne Zyklusteil, mit Zyklus-Ladefehler“.
  - „saveTagescheckin: ohne Zyklusteil ‚keine Blutung‘ geschrieben“ (`if (z)` entfernt, null wird zu „keine Blutung“) → genau 2 rot: `D Speichern nach Lesefehler Zyklus: Zyklustag von heute samt Symptom und Posten unverändert` und `… keine Zyklustabelle angefasst, alle Zyklusdaten wie vorher`.
  - Nebenbefund, ohne Zutun: Die alte Gegenprobe „Fehler der Symptome verschluckt“ (der ursprüngliche Fehler c1-3) macht jetzt auch die beiden Speicher-Prüfungen rot. Der Test sieht das Löschen also von Anfang bis Ende: Lesefehler verschluckt, leeres Formular, Speichern löscht Symptom und Posten.
  - Alle 24 übrigen Gegenproben werden weiter an ihren genannten Prüfungen rot (Ausgabe gelesen).
- Leser und Aufrufer, mechanisch gesucht (`grep ladefehler|ladeMorgenCheck|morgenCheckProps|ladeZyklusCheckin` in `src`):
  - `ladeMorgenCheck` und `morgenCheckProps` rufen nur `training/wellness/page.tsx` und `training/@blatt/(.)wellness/page.tsx`. Beide lesen `d.ladefehler` und brauchen keine Änderung: Er heißt jetzt nur noch „Wellness-Teil gescheitert“.
  - `ladeZyklusCheckin` ruft nur `daten.ts`.
  - `MorgenCheckProps` ist nur in `MorgenCheck.tsx` definiert, jetzt auch als Typ in `daten.ts` importiert.
- Nicht gelaufen: `next build`, der volle `check.mjs` (laut Auftrag), App, device, Datenbank.

Schnittstelle für frontend (`src/components/training/check/MorgenCheck.tsx`):
- **Lesen:** In `MorgenCheckProps` ein neues Pflichtfeld `zyklusLadefehler: string | null`. Danach ist `tsc` wieder grün. Seite und Blatt geben es über `{...morgenCheckProps(d)}` schon mit, dort ist nichts zu tun.
- **Zeigen:** Ist `p.zyklusLadefehler` gesetzt, dann ist `p.zyklus` immer null. Im Schritt „tageswerte“ steht dann an der Stelle der Zyklusfelder der Satz „Zyklus konnte nicht geladen werden. Der Rest lässt sich speichern, am Zyklus ändert sich nichts.“ Den Text des Feldes (`"Zyklus: <Meldung>"`) nicht zeigen. Er ist technisch, und der Satz sagt, was zählt. Ob er doch in Klammern dazukommt wie beim `ladefehler` der Seite, entscheidet frontend oder Lead.
- **Senden:** nichts ändern. `zyklus: p.zyklus ? zyklusAusFormular(zyklus) : null` schickt bei einem Lesefehler schon `null`. **Nicht** aus `LEERE_ZYKLUSWERTE` einen Zyklusteil bilden, sonst wird „keine Blutung“ geschrieben, und Symptome und Posten wären weg. „Menstruation“ und „Tagesmenge“ kommen bei einem Lesefehler nicht in `fehlt`, das gilt schon jetzt durch `if (p.zyklus)`.
- **Was tsc nicht erzwingt:** dass der Satz wirklich erscheint. Ein ungenutztes Prop meldet niemand. Das sieht nur device. Den Fehler lokal zu erzeugen ginge nur über die Datenbank. Das ist gemessen nicht möglich, ohne sie anzufassen; so hat es auch frontend 1 berichtet.
- **Kleine Folge, benannt:** „Heute schon erfasst – du kannst ändern.“ (`schonHeute`) fehlt, wenn heute nur ein Zyklus-Eintrag besteht, keine Wellness, und der Zyklusteil nicht lesbar war, denn `alreadyToday` ist unbekannt. Es geht nur um einen Hinweissatz, keine Daten sind betroffen.

Questions raised:
- An den Lead: Bis der Frontend-Durchgang `MorgenCheckProps` ergänzt, sind `tsc` und damit `check.mjs` auf dem Zweig rot, und zwar mit Absicht (Auftrag: „tsc oder der Test zwingt das Frontend“). Wird dieser Durchgang einzeln committet, liegt ein roter Stand in der Geschichte. Vorschlag: zusammen mit dem Frontend-Durchgang committen oder ihn direkt danach. Die Alternative wäre die Typangabe ohne das Feld. Dann wäre `tsc` grün, aber es gäbe keinen Zwang mehr; das empfehle ich nicht.
- Art. 9: kein neues Anliegen. Die Gesundheitsdaten im Test sind erfunden.

Blockers: none

Blocked tool calls: none. Zwei Shell-Fehler ohne Sperre: Ein `grep` mit unpassendem Anführungszeichen scheiterte an zsh („unmatched \"“), und `grep -ln` auf einen Ordner ohne `-r` meldete „scripts is a directory“. Beide habe ich korrigiert wiederholt.

Tracker (Vorschlag, der Lead entscheidet): keine neuen Befunde. Die `schonHeute`-Folge oben halte ich für zu klein für einen Befund; sie steht hier benannt.

Leftovers: Geändert sind `src/app/training/wellness/daten.ts`, `scripts/test-zyklus-nachtrag.mjs` und `ARCHITEKTUR.md`, nichts ist committet. Nichts gestartet, nichts läuft. Im Scratch-Ordner liegt nur dieser Bericht neu.

## Frontend report — ath-dc3 (Durchgang 2: Lesefehler sperrt nur den Zyklusteil)

Did:
- `src/components/training/check/MorgenCheck.tsx`:
  - `MorgenCheckProps` hat das Pflichtfeld `zyklusLadefehler: string | null` (mit Kommentar: bei gesetztem Feld ist `zyklus` immer null; nie einen Zyklusteil aus leeren Werten bilden).
  - Ist es gesetzt, steht an der Stelle der Zyklusfelder (Schritt „tageswerte“, nach den vier Pflichtfragen) ein `Feedback type="hinweis"` (das vorhandene Hinweis-Bauteil, bernstein) in einem `<div role="status">`, damit ein Screenreader es ansagt. Text genau: „Zyklus konnte nicht geladen werden. Der Rest lässt sich speichern, am Zyklus ändert sich nichts.“ Der technische Text aus dem Feld („Zyklus: …“) wird nicht gezeigt.
  - Senden unverändert: `zyklus: p.zyklus ? zyklusAusFormular(zyklus) : null`. `fehlt` (Knopftext) fragt „Menstruation“ und „Tagesmenge“ weiter nur bei `p.zyklus`, bei einem Lesefehler also nicht.
  - Neuer Import `Feedback`.
- `src/components/cycle/DeineEintraege.tsx`: neues Pflicht-Prop `hinweisTage: string[]` (Datum, `YYYY-MM-DD`). `alle` startet mit `true`, wenn einer dieser Tage in `tage.slice(ZUERST)` liegt, sonst `false` wie bisher. Sonst nichts geändert.
- **`src/app/training/zyklus/page.tsx` (nicht in den Pfaden dieses Durchgangs, siehe Questions raised):** `vergesseneTage(...)` wird einmal in `vergessene` gerechnet; `hinweise` = `vergessene.map(vergesseneTageSatz)` wie vorher, neu `hinweisTage = vergessene.flatMap((v) => v.tage)` und `hinweisTage={hinweisTage}` an `DeineEintraege`. Vier Zeilen, keine neue Regel (die Tage kommen aus derselben Funktion wie der Satz).

Why:
- Punkt 1: HG 29.12.2026, nur der Zyklusteil ist gesperrt. Der Satz steht an der Stelle der Felder, damit klar ist, was fehlt; der Rest bleibt bedienbar. Dass nichts gelöscht werden kann, hängt nicht an dieser Anzeige, sondern an `zyklus: null` im Senden (Backend 3).
- Punkt 2: Die Komponente bekam vom Hinweis nur fertige Sätze. Ob ein genannter Tag jenseits der ersten 14 liegt, hätte sie nur durch Parsen des Satzes (kurzes Datum ohne Jahr) entscheiden können: eine Regel in einer Komponente, die still bricht, wenn der Satz umformuliert wird. Darum die Tage als Daten durchreichen.

Evidence:
- `npx tsc --noEmit`: Ausgang 0, keine Meldung (vorher, mit Backends Absicht, genau eine Meldung in `daten.ts`; sie ist mit dem Feld weg).
- `node scripts/check.mjs zyklus`: `GRUEN – tsc und 5 Testskripte (7.7 s)`.
- `node scripts/check.mjs design`: `GRUEN – tsc und 2 Testskripte (5.3 s)`.
- `npx next build`: Ausgang 0, „Compiled successfully“, 72 Seiten. `/training/zyklus` 5.17 kB / First Load JS 108 kB (Durchgang 1: 5.14 kB / 108 kB). `/training/wellness` 179 B / 98.3 kB; vorher nicht gemessen, also kein Vorher.
- `next lint`: nicht gelaufen (nicht eingerichtet, laut Auftrag übersprungen).
- Meine eigene Ansicht (Dev-Server auf 3117, eigenes Browserprofil, iPhone-12-Ansicht 390×844, Konto `demo_alina.krause81` über `scripts/device-sign-in.sh … --rolle athletin`). Beide Fälle nur über eine **vorübergehende** Änderung in meinen Bauteilen erzeugt, nicht über die Datenbank:
  - Morgen-Check: in `MorgenCheck` die Zeile `p = { ...p, zyklus: null, zyklusLadefehler: "Zyklus: TEMP" }`. Ergebnis: Unter „Stress“ steht der bernsteinfarbene Kasten mit dem Satz (Höhe 83 px, Breite voll). Im Baum ein `status` mit dem Satz. Keine Zyklusfelder, kein „TEMP“ sichtbar (der technische Text erscheint nicht). Knopf: „Es fehlt: 4 von 4 Fragen“, also ohne „Menstruation“. Nichts gespeichert.
  - Deine Einträge: in `DeineEintraege` die Zeile `hinweisTage = [tage[20].datum]; hinweise = ["TEMP Hast du am 10.12. geblutet?"]`. Ergebnis: Die Liste hat 121 Zeilen, es gibt keinen Knopf „Ältere Tage anzeigen“ (per `eval` gelesen: `{"li":121,"aeltere":false}`), der Tag 10.12. steht in der Liste. Ohne die Änderung zeigt dieselbe Seite 14 Tage und den Knopf (Durchgang 1, „Ältere Tage anzeigen (107)“); das habe ich in diesem Durchgang nicht noch einmal gelesen.
  - Dateien im Scratch: `frontend-2-morgencheck-zyklus-ladefehler.png` und `…-baum.txt`; `frontend-2-zyklus-eintraege-hinweis-oben.png`, `frontend-2-zyklus-eintraege-genannter-tag.png` und `frontend-2-zyklus-eintraege-baum.txt`. Das „TEMP“ steht auf den Bildern der Einträge im Hinweis; das ist der erzwungene Satz, nicht der echte.
  - **Zurückgenommen** mit Edit, danach `grep -rn TEMP` über die drei Dateien: kein Treffer; `git diff -- src/components src/app/training/zyklus` zeigt nur die oben beschriebenen Änderungen, nichts von den beiden Zeilen.
- Nicht gesehen: der echte Hinweis „Hast du am … geblutet?“ mit einem Tag jenseits der 14 (die Demo-Daten haben ihn nicht, und ich lösche keine Einträge); der Fall „Tag innerhalb der ersten 14“ (dort bleibt `alle` false, Logik zwei Zeilen, im Browser nicht gesehen); der Morgen-Check mit echtem Lesefehler; iPad, Desktop, Android, Hell-Ansicht; der Wortlaut auf kleinem Handy (SE, 375×667).

Questions raised:
- An den Lead (Orca `ask`, msg_657b76c5ab48): Darf ich für Punkt 2 `page.tsx` anfassen? Die Antwort kam nicht (der Lead hatte gestoppt, die Nachricht sagte: selbst entscheiden). **Ich habe es getan**: Laut Team-Map gehört `src/app/**` ohnehin frontend, nur die Pfade dieses Durchgangs nannten es nicht. Die Änderung ist klein und steht oben; wenn der Lead sie nicht will, ist sie getrennt zurückzunehmen (dann fehlt Punkt 2 oder er braucht eine andere Zuführung der Tage).
- `schonHeute`-Folge aus Backend 3 (der Satz „Heute schon erfasst“ fehlt, wenn nur ein Zyklus-Eintrag besteht und der Zyklus nicht lesbar war): nicht angefasst, steht dort schon benannt.
- Art. 9 / Datenschutz: kein neues Anliegen. Es werden keine Werte geloggt; die Tage in `hinweisTage` sind Daten der eigenen Athletin, die schon in `tage` an dieselbe Komponente gehen.

Blockers: none

Blocked tool calls: none. `orca tab profile create --name …` scheiterte an einem falschen Schalter (`--label` ist richtig), ohne Sperre; ich habe es korrigiert wiederholt. Die Antwort des Leads auf meine Frage blieb aus (siehe oben).

Tracker (Vorschlag, der Lead entscheidet): keine neuen Befunde. Die Befunde aus Durchgang 1 gelten unverändert.

Leftovers:
- Geändert (nicht committet): `src/components/training/check/MorgenCheck.tsx`, `src/components/cycle/DeineEintraege.tsx`, `src/app/training/zyklus/page.tsx`; dazu die Änderungen des Backends in `ARCHITEKTUR.md`, `scripts/test-zyklus-nachtrag.mjs`, `src/app/training/wellness/daten.ts` (unberührt).
- Dev-Server auf 3117 gestoppt (`lsof` zeigt keinen Listener), Tab geschlossen, mein Browserprofil gelöscht. In die lokale Datenbank habe ich in diesem Durchgang nichts geschrieben (der Eintrag vom 27.12. stammt aus Durchgang 1). Im Scratch-Ordner liegen nur dieser Bericht, die zwei Bäume und drei Bilder neu.
- `next build` hat `.next` neu erzeugt (ignoriert von git).

## Critical review — ath-dc3
Reviewing: diff at 65b2201 (Basis 930e20b), depth standard, round 1
Verdict: concerns
Findings:
  - src/components/training/check/MorgenCheck.tsx:128, :172, :239, :305 — Problem: Der Zyklusteil des Formulars wird nur beim ersten Zeichnen aus den Props übernommen (`useState(p.zyklus?.initial ?? LEERE_ZYKLUSWERTE)`, Zeile 128). Ob Felder gezeigt, in `fehlt` geprüft und gesendet werden, entscheidet dagegen das **aktuelle** `p.zyklus` (Zeilen 172, 239, 305). `MorgenCheckInhalt` bekommt nur bei anderer `kontoId` eine neue Instanz (Zeile 121). Kommen nach einem Lesefehler neue Props mit geladenem Zyklus, bleibt der Zustand leer, und der Morgen-Check sendet einen Zyklusteil aus leeren Werten. · Trigger: Die Athletin hat heute schon einen Zyklusteil gespeichert (Blutung, Symptome, Posten, Notiz) und öffnet den Morgen-Check noch einmal. Beim Öffnen scheitert eine Zyklus-Abfrage (Satz „Zyklus konnte nicht geladen werden …“), Zustand `zyklus` = leer. Sie speichert die Wellness → `saveTagescheckin` ruft `revalidatePath("/training/wellness")`. Next 14.2 schickt dann den neu gezeichneten Baum der aktuellen Seite mit (`node_modules/next/dist/server/app-render/action-handler.js:321/534/625`: `skipFlight: !pathWasRevalidated`). Liest der Zyklus diesmal fehlerfrei, ist `p.zyklus` gesetzt, die Instanz bleibt. Mit HRV an geht es zum HRV-Schritt, sie tippt „← Tageswerte“ (Zeile 415). Jetzt stehen leere Zyklusfelder da, obwohl ein Eintrag gespeichert ist (Satz 2), und der Knopf verlangt „Es fehlt: Menstruation“. Sie beantwortet die Frage und speichert → `zyklusAusFormular(leer + Antwort)` → `schreibeZyklusTag` überschreibt Blutung, Stärke und Notiz und **löscht** Symptome und Mengenposten von heute. Das ist der Fehler c1-3 auf einem zweiten Weg, genau die Frage aus dem Auftrag („auch über den Zustand des Formulars nach einem Neuladen“). Ein vollständiges Neuladen (Reload) ist sicher, weil es neu einhängt. In umgekehrter Richtung ist es ebenfalls sicher: erst geladen, dann Lesefehler → `p.zyklus` null → gesendet wird `null`. · Fix: Die Entscheidung über den Zyklusteil beim Einhängen festhalten, wie die Werte selbst, zum Beispiel `const [zyklusBeimLaden] = useState(p.zyklus)` und `const [zyklusGesperrt] = useState(p.zyklusLadefehler != null)`. Diese beiden statt `p.zyklus` und `p.zyklusLadefehler` in Zeile 172, 239, 305–313 benutzen (auch `customSymptoms`). Damit sendet eine Instanz, die mit Lesefehler begann, bis zum nächsten Einhängen immer `zyklus: null`. Kein useEffect zum Zurücksetzen, denn das hat ath-za8o bewusst ausgeschlossen. Kontrolle: Die Testskripte kompilieren kein JSX, und device kann lokal keinen Lesefehler erzeugen. Wer die Regel prüfbar haben will, zieht „was wird gesendet, gegeben Stand beim Laden und jetzt“ als reine Funktion nach `lib/cycle/tag` und prüft sie in `test-zyklus-nachtrag.mjs` mit der Folge Fehler → geladen. Sonst bleibt die Stelle ohne Kontrolle, und das gehört dann in den Bericht. · Owner: frontend · Class: a — Eine Athletin erreicht es mit dem Merge über die beschriebene Folge (Lesefehler beim Öffnen, erfolgreiches Lesen beim Neuzeichnen nach dem Speichern, HRV an, zurück zu den Tageswerten), und es löscht Art.-9-Daten. Selten wie c1-3, das ebenfalls als a lief. · In diff: yes
  - ARCHITEKTUR.md:293 — Problem: Beide Zweige fügen an derselben Stelle Zeilen ein. ath-dc3 `@@ -293,0 +294,2 @@`, entwicklung (ath-dvy) `@@ -293,0 +295 @@`, gelesen mit `git diff -U0` beider Seiten. Der Merge in `entwicklung` gibt dort voraussichtlich einen Konflikt. Das habe ich nur aus den Hunk-Köpfen geschlossen, nicht durch einen Merge belegt (`git merge`/`merge-tree` sind mir nicht erlaubt). Der Code merged ohne Konflikt: Die Dateien unter `src/` überschneiden sich nicht, `budget.json` hat getrennte Hunks. · Trigger: Merge von ath-dc3 nach e71a787 · Fix: Beim Merge beide Zeilen behalten (dc3: zwei Zeilen „Ein Zyklustag …“, „Welche früheren Zyklustage …“; dvy: „Wie steht Wellness je Zyklusphase …“). · Owner: lead (beim Merge) · Class: h — nur Dokumentation, keine Wirkung auf die App · In diff: yes
  - src/app/training/zyklus/page.tsx:35 (outside the list) — Problem: `const { data: settings } = await supabase.from("cycle_settings")…` verwirft den Lesefehler. Scheitert diese Abfrage, sieht die eigene Zyklus-Seite aus wie „nicht eingerichtet“ und bittet um die Verhütungsangabe. Liste, Hinweis und Nachtragen fehlen dann ohne Satz. Das ist die Familie „Leerwert als Messwert“, das Gegenstück zu dem, was die Aktion jetzt richtig macht („Ein Lesefehler heißt nie ‚nicht eingerichtet‘“). Die Zeile hat der Diff nicht geändert. ath-jlga deckt nur Akte, Briefing und Auswertungen ab (`bd show ath-jlga`), nicht diese Seite. · Trigger: Lesefehler `cycle_settings` beim Laden von `/training/zyklus` · Fix: `error` lesen und denselben Satz wie bei `zyklus.fehler` zeigen. · Owner: frontend · Class: h — Die Athletin sieht eine falsche Aufforderung, gibt aber nur selbst gewählte Werte ein. Nichts geht still verloren, und keine fremde Person ist betroffen. · In diff: no
Class closed: n/a
Evidence:
  - **saveZyklusTag** (`tages-actions.ts` @65b2201): `requireUser` → `kontoDerSeitePasst` als erste Prüfung, vor `verfahrenSperre` (die `monitoring_config` liest) und vor `cycle_settings`. Dann `zyklusFreigeschaltet`, Sperre `wellness_enabled` wie im Morgen-Check, `nachtragDatumFehler(datum, heuteBerlin())`, `zyklusTagFormFehler`, `pruefeZyklusTag`, Einrichtung mit eigenem Lesefehler-Satz, erst dann `schreibAktion`. Geschrieben wird nur mit `me.id`. `upsert onConflict player_id,entry_date`, Symptome und Posten nur über die `checkinId` dieses Upserts. Kein Weg in fremde Tage. Datum: `istKalenderdatum` verlangt das Muster und einen Rundlauf über `addDays` (`lib/kalender.ts:64-66`). Damit fallen 30.02., Nicht-Strings und Zeitanteile weg, und der String-Vergleich in `nachtragDatumFehler` ist sicher. Ränder: angenommen heute−120 bis gestern. Die Liste zeigt heute bis heute−120 (121 Zeilen), heute führt zum Morgen-Check. Liste, Aktion und Regel stimmen also überein. `vergesseneTage` nennt nur Tage vor B, also höchstens gestern, und mit `tage[0] < von` keine zu alten.
  - Eigener Lauf `ZEIGE=1 node scripts/test-zyklus-nachtrag.mjs` → `OK – 213 Pruefungen gruen`. Alle 29 Gegenproben habe ich gelesen, nicht nur gezählt: Jede wird an ihren genannten Prüfungen rot. Beispiele: „unterer Rand: heute−120 abgelehnt“ an `R Datum heute−120 (unterer Rand)` und `A unterer Rand heute−120: angenommen`. „Tag aus der UTC-Uhr“ an den vier Berliner-Tag-Fällen. „Lader: Fehler der Tage wird zu ‚kein Eintrag‘“ an genau `L Fehler beim Lesen: Tage des Zeitraums → Fehler, keine Liste`. „Morgen-Check: Fehler der Symptome verschluckt“ an beiden `D Speichern nach Lesefehler Zyklus: …`. Das bestätigt die Angaben aus Backend 2/3 unabhängig von deren Prosa. **Grenze dieser Kontrolle:** Teil D bildet das Senden aus den Props des ersten Ladens nach (`p.zyklus ? zyklusAusFormular(...) : null`). Das Neuzeichnen mit neuen Props bei bleibender Instanz (Befund 1) sieht er nicht, weil das Bauteil selbst nicht läuft.
  - **Festhalte-Test:** `git diff --stat 57ebc8a 65b2201 -- scripts/test-zyklus-morgencheck-vorher.mjs` → leer. Er wurde in einem eigenen Commit vor dem Umbau eingecheckt (57ebc8a vor cfde97d).
  - **Bearbeiten ohne Löschen:** `ladeZyklusCheckin` gibt jeden Fehler der fünf Abfragen zurück. `ladeMorgenCheck` macht daraus `zyklus: null` plus `zyklusLadefehler`, und `checkinSchreiben` fasst bei `z == null` keine Zyklustabelle an. Auf der Zyklus-Seite liefert `ladeZyklusTage` alles oder `{ fehler }` (`selectAll`/`selectIn` werfen, `lib/supabase/selectIn.ts:163,228,352`, im `try` gefangen). Bei `fehler` gibt es weder Liste noch Formular. `TagFormular` hat `key` aus Konto und Datum, Speichern ist bis zur Blutungsantwort gesperrt, bei einer Absage bleiben die Eingaben stehen. Einziger gefundener Löschweg: Befund 1.
  - **Lücken-Regel:** `vergesseneTage` gelesen, Starts aus allen Blutungstagen über `deriveCycleStarts`, `MIN_ZYKLUSLAENGE` gemeinsam mit `evalCycleLength`. Der Satz „Ohne Eintrag zählt die App ab dem B …“ stimmt, weil B per Definition ein Start ist. Echte kurze Zyklen: Ein Hinweis entsteht nur bei höchstens 7 Tagen ohne Eintrag. Gerechnet mit Node: bei 3/5/7 Blutungstagen höchstens 10/12/14 Tage Abstand. Ein Zyklus von 13 bis 20 Tagen mit Blutung bis 5 Tage bekommt also keinen Hinweis und bleibt rot. Darunter ist die Lage aus den Daten nicht zu unterscheiden, der Satz ist als Frage formuliert (Plan c1-1).
  - **Liste „kein Eintrag“:** Den Status gibt es nur ohne geladene Zeile. `menstruation boolean not null` (`0085_cycle_tracking.sql:50`), also gibt es keinen Zwischenzustand. Der Riegel `limit(NACHTRAG_TAGE + 1)` = 121 entspricht genau dem Fenster heute−120 bis heute, mit einer Zeile je Tag (Schlüssel aus 0085). Abschneiden ist damit unmöglich.
  - **Merge mit entwicklung (e71a787):** `git merge-base 65b2201 e71a787` = 930e20b. `git show --stat 2a52d6c`: Das ist der Merge von 930e20b selbst, ath-za8o steckt also schon ganz in der Basis von dc3. `git diff 930e20b...e71a787 -- src/app/training src/components/training src/lib` ändert nur `lib/cycle/freigabeServer.ts`, `lib/cycleWellness.ts`, `lib/hub.ts`, `lib/hubKachel.ts` (ath-cqk6, ath-dvy). Morgen-Check, Kontoprüfung und Fehlerzustand bleiben auf entwicklung unverändert. Die Zyklus-Leser lesen `cycle_checkins` direkt. Seit cqk6 liest die Hub-Ampel alle Tage in Seiten, ein Nachtrag erreicht sie also (die Ausnahme aus dem Plan ist erledigt). Merge-Kopie im Scratch: Baum von 65b2201 plus die 7 `src`-Dateien und 2 Testskripte aus e71a787, `budget.json` aus e71a787 mit der Zeile `/training/zyklus` aus dc3. Darin `npx tsc --noEmit -p <kopie>` Ausgang 0, `check.mjs zyklus` GRUEN (6 Skripte, mit test-zyklus-wellness), `check.mjs hub` GRUEN, `check.mjs ladezeit` GRUEN, `check.mjs konto` GRUEN.
  - **Ladezeit /training/zyklus:** `analysiereSeite` aus `scripts/ladezeit/zaehle.mjs` über `zaehle-zyklus.mjs` (Scratch) → `{"runden":5,"abfragen":21,"ohneRiegel":11}`, gleich dem Budget 5 / 21 / 11. Vorher stand das Budget bei 6 / 17 / 12. `mens` fällt weg, der Lader bringt 5 Abfragen im vorhandenen `Promise.all`. `node scripts/check.mjs ladezeit` im Worktree: GRUEN. Wellness-Seite und Blatt je 2 / 13 / 3, unverändert gegenüber dem Budget-Stand.
  - **Datenschutz:** Keine Migration, keine neue Leseberechtigung. Die Athletin liest nur eigene Zeilen über den Nutzer-Client. `console.error` auf der Seite protokolliert nur „Tabelle: Meldung“, keine Werte. Die Testdaten sind erfunden.
  - **Berichte:** Backend 1–3, Frontend 1 und Frontend 2 tragen alle `Blocked tool calls:`.
  - **Repo unberührt:** `git diff --exit-code` → keine Ausgabe, Ausgang 0. `git status --untracked-files=all` → „On branch review/ath-dc3-r1 / nothing to commit, working tree clean“.
Not checked: Aussehen und Ablauf im Browser (device, auch Befund 1 lässt sich lokal nicht erzeugen); `next build`, voller `check.mjs`; ob der Konflikt in ARCHITEKTUR.md wirklich entsteht (nur aus Hunks geschlossen); `scripts/datenschutz/pruefe.mjs` und `angriffe.mjs` (keine Schema- oder Rechteänderung); die geerbten Eigenheiten von `pruefeZyklusTag` (Stärke neben Posten, „toString“, fremde eigene Symptome, ath-w9fe), die schon benannt sind; Statistik der Ampel selbst (unverändert).
Blocked tool calls: none
Leftovers (Scratch, für den Lead): `merge-kopie/` (Kopie mit Symlink `node_modules` auf den Worktree), `zaehle-zyklus.mjs`, dieser Bericht. Nichts gelöscht.
Tracker (Vorschlag, der Lead entscheidet): Befund 1 wird im Task behoben (Runde 1, im Diff). Befund 3 als h-Bead, `Files: src/app/training/zyklus/page.tsx`, `Size: S`. Befund 2 erledigt sich beim Merge.

## Frontend report — ath-dc3 (Durchgang 3: Zyklusteil wird beim Einhängen festgelegt, critical-1 Befund 1, Klasse a)

Did:
- `src/components/training/check/MorgenCheck.tsx`, nur diese Datei (`git diff`: ein Hunk-Satz in dieser Datei, nichts sonst):
  - Neu `const [zyklusStand] = useState({ zyklus: p.zyklus, ladefehler: p.zyklusLadefehler })` (Zeile 143), direkt vor dem Zyklus-Zustand. Der Anfangswert der Zyklus-Eingaben kommt aus `zyklusStand.zyklus?.initial` (Zeile 144).
  - Alle Stellen, die `p.zyklus` oder `p.zyklusLadefehler` lasen, lesen jetzt `zyklusStand`: `fehlt` (Menstruation/Tagesmenge, Zeile 188), das Senden in `speichereTageswerte` (Zeile 255), das Zeigen der `CycleFields` samt `customSymptoms` (Zeilen 321/323), der Satz bei Lesefehler (Zeile 329). `grep -n "p\.zyklus"` findet danach nur noch die Zeile 143 (das Festhalten) und Kommentare.
  - Kein `useEffect`, kein neues Prop, keine neue Datei. Ein Kommentarblock an Zeile 128–142 nennt den Vorfall und die Regel.
- Was gesendet wird:
  - **Fehler beim Einhängen, später geladen** (der Fall des Befunds): `zyklusStand.zyklus` ist null → es wird `zyklus: null` gesendet, bis die Instanz neu einhängt (Neuladen, anderes Konto). Satz bleibt, keine Felder, der Knopf fragt nicht nach „Menstruation“. Am Zyklus ändert sich nichts, `checkinSchreiben` fasst bei `null` keine Zyklustabelle an (laut critical-1).
  - **Geladen beim Einhängen, später Lesefehler beim Neuzeichnen** (Gegenrichtung): `zyklusStand.zyklus` bleibt der geladene Stand, die Felder bleiben mit den Werten stehen, die die Athletin sieht und geändert hat, und gesendet wird `zyklusAusFormular(zyklus)` aus genau diesen Werten. Verloren geht nichts Gespeichertes: Die Werte stammen aus dem Laden beim Einhängen (`initial`), nicht aus leeren Feldern, und `schreibeZyklusTag` überschreibt heute mit dem, was die Athletin vor sich hat. Der Lesefehler des Neuzeichnens wird in dieser Instanz nicht angezeigt (`zyklusStand.ladefehler` ist null). Das ist ein Grenzfall: Sie sieht Felder, kein Satz, und der Stand ist der vom Einhängen. Wer zwischendurch in einem anderen Tab nachgetragen hat, würde damit denselben Tag überschreiben; das war vorher auch so und ist nicht Teil des Befunds.

Why:
- Die Entscheidung „zeigen, verlangen, senden“ und die Werte müssen aus demselben Zeichnen stammen, sonst gilt Satz 2 verkehrt: leere Felder sehen aus wie „keine Blutung“. Genau das macht der Befund auf einem zweiten Weg zu c1-3. `revalidatePath` in `saveTagescheckin` zeichnet die Seite neu, die Instanz bleibt (gleiche `kontoId`), also müssen Entscheidung und Werte beim Einhängen zusammen festgehalten werden. Ein `useEffect` zum Zurücksetzen hat ath-za8o ausgeschlossen.
- Ein Objekt statt zwei getrennter `useState` (der Vorschlag im Befund): ein Aufruf, beide Teile stammen sicher aus demselben Zeichnen, nicht zu verwechseln.

Evidence:
- **Browser, vorher** (Dev-Server 3117 mit `scripts/stack-env.sh`, eigenes Browserprofil, iPhone-12-Ansicht, Anmeldung nur über `scripts/device-sign-in.sh web … --rolle athletin`, Konto `demo_alina.krause81`). Den Lesefehler habe ich nur mit einer vorübergehenden Änderung im Wrapper `MorgenCheck` erzwungen: erste Props von `p.zyklus` → `zyklus: null` + `zyklusLadefehler: "Zyklus: TEMP"`, spätere Props (neues Zeichnen, neues Objekt) → echte Daten. Folge wie im Befund: vier Fragen beantwortet, „Speichern, weiter zu HRV“, HRV-Schritt („Schritt 2 von 2“), „← Tageswerte“. Gemessen (Baum): Der Satz „Zyklus konnte nicht geladen werden …“ stand beim ersten Laden da (Knopf „Es fehlt: 4 von 4 Fragen“, keine Zyklusfelder). Nach der Folge stand er nicht mehr da; stattdessen „Menstruation heute?“ mit Ja/Nein, die elf Symptome, „Eigenes Symptom hinzufügen …“ und „Notiz zum Zyklus“, der Knopf „Es fehlt: Menstruation“. Der Befund ist also so reproduziert.
- **Browser, nachher** (gleiche Änderung, dazu der Fix): Seite neu geladen, sie beginnt beim HRV-Schritt (Tageswerte waren schon gespeichert), „← Tageswerte“: Satz steht, keine Zyklusfelder, Knopf „Speichern, weiter zu HRV“ ohne „Menstruation“. Dann „Speichern, weiter zu HRV“ (das löst das Neuzeichnen mit echten Daten aus, wie vorher), HRV-Schritt, „← Tageswerte“: **Der Satz steht weiter, es gibt keine Zyklusfelder, der Knopf fragt nicht nach „Menstruation“** (Text per `eval` gelesen: „… Stress 1 … Zyklus konnte nicht geladen werden. Der Rest lässt sich speichern, am Zyklus ändert sich nichts. Stimmung, Notiz optional ＋ Speichern, weiter zu HRV“).
- Grenze: dass das Neuzeichnen im „nachher“-Lauf wirklich echte Props lieferte, habe ich nicht an den Props gelesen, sondern aus dem „vorher“-Lauf geschlossen (gleiche Folge, gleiche Änderung, dort erschienen die Felder erst durch die echten Props). Die Gegenrichtung (geladen, dann Lesefehler beim Neuzeichnen) habe ich nicht im Browser gesehen, nur durchgedacht (oben).
- **Zurückgenommen** mit Edit (nur der Demo-Block im Wrapper), danach `grep -n TEMP` über die Datei: kein Treffer. `git diff` zeigt nur den Fix: der Festhalte-Zustand mit Kommentar und die fünf Ersetzungen `p.zyklus`/`p.zyklusLadefehler` → `zyklusStand…`; keine Zeile der Demo, kein neuer Import (`useRef` wird weiter vom Scroller benutzt).
- `npx tsc --noEmit`: Ausgang 0, keine Meldung.
- `node scripts/check.mjs zyklus`: `GRUEN – tsc und 5 Testskripte (7.2 s)`.
- `node scripts/check.mjs konto`: `GRUEN – tsc und 1 Testskripte (7.0 s)`.
- `npx next build` (nach den anderen, einzeln): Ausgang 0, „Compiled successfully“, 72 Seiten. `/training/wellness` 179 B / First Load JS 98.3 kB (Durchgang 2: 179 B / 98.3 kB), `/training/(.)wellness` 1.41 kB / 99.5 kB (vorher nicht gemessen). Das Bauteil selbst ist in den geteilten Chunks; kein sichtbarer Unterschied. `next lint` nicht gelaufen (der Build meldet „Skipping linting“, nicht eingerichtet).
- **Kontrolle durch Skripte:** Die Testskripte kompilieren kein JSX, also schützt kein Skript diese Stelle; `test-zyklus-nachtrag.mjs` Teil D bildet nur das Senden aus den Props des ersten Ladens nach. Wer sie prüfbar haben will: die kleinste reine Funktion wäre `zyklusSendung(standBeimEinhaengen, jetzt)` in `lib/cycle/tag` mit „was wird gesendet, gegeben Stand beim Laden und jetzt“ (Eingabe: Stand beim Einhängen und Formularwerte; Ausgabe: `null` oder den Zyklusteil), geprüft mit der Folge Fehler → geladen. Nicht gebaut (nicht beauftragt); die Wirkung hier bleibt ohne Skriptkontrolle, nur der Browserlauf oben belegt sie, und der ist nicht wiederholbar ohne temporäre Änderung.

Questions raised:
- none. Art. 9: kein neues Anliegen; nichts wird geloggt. Das Gefährliche war das Löschen von Symptomen und Posten durch den leeren Zyklusteil; der Fix schließt genau diesen Weg.

Blockers: none

Blocked tool calls: none. Zwei Aufrufe schlugen an meinen Parametern fehl, ohne Sperre: `orca find` ohne `--action` (korrigiert wiederholt) und die Browser-Ausgabe war groß (ich las danach kompakt per `eval`).

Tracker (Vorschlag, der Lead entscheidet): Befund 1 aus critical-1 ist im Task behoben. Optional ein h-Bead für die reine Funktion `zyklusSendung` (Files: `src/lib/cycle/tag.ts`, `scripts/test-zyklus-nachtrag.mjs`, Size: S), falls die Stelle prüfbar werden soll. Befunde 2 und 3 sind nicht meine.

Leftovers:
- Geändert, nicht committet: `src/components/training/check/MorgenCheck.tsx`.
- In die lokale Datenbank geschrieben: **zweimal der Wellness-Teil** der Demo-Athletin `demo_alina.krause81` für heute (`saveTagescheckin`, Schlaf 1, Ermüdung 2, Muskelkater 2, Stress 2, `zyklus: null`, also kein Zyklusteil; gleiche Zeile über Upsert, beim zweiten Mal unverändert). Dazu nichts sonst. Synthetische Demo-Daten.
- Dev-Server auf 3117 gestoppt (`lsof` zeigt keinen Listener), Tab geschlossen, mein Browserprofil gelöscht. Im Scratch habe ich nur diesen Bericht angelegt, nichts gelöscht, keine Bilder gespeichert.
- `next build` hat `.next` neu erzeugt (von git ignoriert).

## Critical review — ath-dc3
Reviewing: diff at 6be6b90 (Fix 6521a94, Merge mit entwicklung 8a8d01a), depth standard, round 2
Verdict: concerns
Findings:
  - src/components/training/check/MorgenCheck.tsx:318 — Problem: Der Fix hält auch die Liste der eigenen Symptome beim Einhängen fest (`customSymptoms={zyklusStand.zyklus.customSymptoms}`). Vorher kam sie aus dem aktuellen `p.zyklus.customSymptoms` (Basis 930e20b, gleiche Zeile). `CycleFields` wird beim Wechsel zum HRV-Schritt ausgehängt (`schritt === "tageswerte" ? … : …`, Zeile 310) und bei „← Tageswerte“ neu eingehängt. Dann übernimmt es `customs` aus diesem Prop (`CycleFields.tsx:82`) und zeichnet nur Symptome aus `STANDARD_SYMPTOMS` und `customs` (`:312–317`). Ein im Check neu angelegtes eigenes Symptom ist danach gewählt, wird aber nicht gezeigt. · Trigger: Zyklus beim Öffnen geladen, HRV an. Die Athletin legt im Morgen-Check „Eigenes Symptom hinzufügen …“ an (`addCustomSymptom`, es wird gleich gewählt), tippt „Speichern, weiter zu HRV“ (`saveTagescheckin` speichert es mit, `revalidatePath("/training/wellness")`, tages-actions.ts:104). Der Lader liest die eigenen Symptome dabei neu (`wellness/daten.ts:240`), aber der Fix verwirft diese Liste. Dann tippt sie „← Tageswerte“: Das Symptom fehlt in der Liste, obwohl es gespeichert ist und in `zyklus.symptome` steht. Abwählen oder die Stärke ändern kann sie erst nach einem Neuladen, und beim nächsten Speichern wird es unsichtbar wieder mitgesendet. Es geht nichts verloren, und nichts Falsches wird geschrieben. Gezeigt wird aber weniger, als gespeichert ist. Vor dem Fix erschien es, weil das Neuzeichnen die frische Liste lieferte. · Fix: Nur die Entscheidung beim Einhängen festhalten, nicht die Beschriftungen, also `customSymptoms={p.zyklus?.customSymptoms ?? zyklusStand.zyklus.customSymptoms}`, mit einem Satz im Kommentar dazu. Bleibt ein Rest: Kommt beim Neuzeichnen ein Lesefehler, gilt wieder die Liste vom Einhängen, und das neue Symptom fehlt erneut. Dafür müssen zwei Dinge zusammenkommen: ein eigenes Symptom angelegt und danach ein Lesefehler. Ganz schließt die Lücke nur ein `CycleFields`, das beim Schrittwechsel eingehängt bleibt, oder eine Liste in `MorgenCheckInhalt`, die neue Symptome über einen Rückruf ergänzt. Das ist größer, die Wahl liegt bei frontend und dem Lead. · Owner: frontend · Class: a — Eine Athletin erreicht es mit dem Merge über die beschriebene Folge (eigenes Symptom im Check angelegt, HRV an, zurück zu den Tageswerten), und das Formular zeigt einen ihrer gespeicherten Gesundheitswerte nicht. Der Schaden ist klein: keine Löschung, keine fremde Person. Der Lead kann HG eine Einstufung als h vorschlagen. · In diff: yes
Class closed: Befund 1 aus Runde 1 (leerer Zyklusteil löscht Symptome und Posten): ja, geschlossen. Neu offen ist nur der Befund oben, eine Anzeigefolge des Fixes selbst. Er löscht nichts.
Evidence:
  - **Frage 1, entscheidet noch ein aktuelles Prop über den Zyklusteil?** Nein. Gesucht mit `grep -n "p\.\(zyklus\|…\)"` über `MorgenCheck.tsx` @HEAD. `p.zyklus` und `p.zyklusLadefehler` stehen nur noch in Zeile 138 (das Festhalten) und in Kommentaren. Gezeigt (316), verlangt (183), gesendet (250) und der Satz bei Lesefehler (324) hängen alle an `zyklusStand`. Die übrigen Props (`wellnessAn`, `hrvAn`, `hrvHeute`, `schonHeute`, `imBlatt`, `kontoId` mit `key`) entscheiden nicht über den Zyklusteil. `zyklusStand.zyklus.initial` wird nur im Initialwert von `useState` gelesen (139). Nach dem Einhängen liest der Snapshot nur noch `customSymptoms`, das ist der Befund oben.
  - **Frage 2, Gegenrichtung (geladen beim Einhängen, Lesefehler beim Neuzeichnen):** sicher. Felder und Senden bleiben bei `zyklusStand`, die Werte stammen aus `initial` und den eigenen Eingaben, und gesendet wird `zyklusAusFormular(zyklus)`, also genau das Gezeigte. Kein leerer Zyklusteil ist möglich, weil der Zustand nie auf `LEERE_ZYKLUSWERTE` zurückfällt, solange die Instanz lebt. Den neuen Lesefehler zeigt diese Instanz nicht. Das ist richtig, denn sie sendet keinen Zyklusteil aus leeren Werten. Grenze wie im Bericht von frontend: nicht im Browser gesehen, nur gelesen.
  - **Frage 3, neue falsche Anzeige nach dem Speichern und Neuzeichnen?** Werte: nein. `zyklus` ist eigener Zustand, `CycleFields` bekommt `werte={zyklus}` und zeigt nach dem Wiedereinhängen den gespeicherten Stand. Für die Werte ist es also egal, dass `initial` im Snapshot veraltet. Beschriftungen: ja, eigene Symptome (Befund oben). Fall aus Runde 1 (Fehler beim Öffnen, dann geladen): Der Satz „Zyklus konnte nicht geladen werden …“ bleibt bis zum Neuladen stehen, obwohl inzwischen geladen wurde. Das ist hingenommen und richtig, denn „am Zyklus ändert sich nichts“ stimmt, gesendet wird `null`. Kein Befund.
  - **Merge 6be6b90:** Eltern `6521a94 8a8d01a`, `git merge-base 6521a94 8a8d01a` = 930e20b. `git diff --stat 930e20b 6521a94 -- <Pfade>` und `git diff --stat 8a8d01a HEAD -- <Pfade>` sind gleich: 12 Dateien, +1061/−239. Die dc3-Seite ist also vollständig drin. `git diff --stat 930e20b 8a8d01a -- <Pfade>` (entwicklung: `freunde/[friendId]/page.tsx`, `CycleWellnessMatrix.tsx`, `lib/cycle/freigabeServer.ts`, ARCHITEKTUR.md, budget.json) taucht in `8a8d01a..HEAD` nur mit den dc3-Hunks auf. Die drei Code-Dateien fehlen dort ganz, HEAD hat also die Fassung von entwicklung. ARCHITEKTUR.md: Beide dc3-Zeilen stehen nach der Zeile „Die Ampel EINER Athletin“, danach folgt die dvy-Zeile „Wie steht Wellness je Zyklusphase …“ als Kontext. Damit ist Befund 2 aus Runde 1 richtig aufgelöst. budget.json: `8a8d01a..HEAD` zeigt nur `/training/zyklus` 6/17/12 → 5/21/11 (dc3), und `6521a94..HEAD` nur die Zeilen von entwicklung (`/hub/mannschaft/[teamId]` und `/hub` ohneRiegel 9 → 5, `/training/freunde/[friendId]` abfragen 6 → 7). Beide Seiten sind erhalten.
  - `node scripts/check.mjs zyklus` → `GRUEN – tsc und 6 Testskripte (19.4 s)`. `node scripts/check.mjs ladezeit` → `GRUEN – tsc und 1 Testskripte (6.3 s)`. Beide decken den Befund nicht ab, denn die Skripte kompilieren kein JSX. Eine Kontrolle für diese Stelle gibt es weiter nicht (siehe frontend-3, Vorschlag `zyklusSendung`). Das gilt auch für den Befund oben: Sehen kann ihn nur das Gerät (eigenes Symptom anlegen, HRV an, Speichern, „← Tageswerte“). Das geht lokal ohne erzwungenen Lesefehler, also kann der Lead es in den Geräte-Check aufnehmen.
  - **Repo unberührt:** `git status --untracked-files=all` → „On branch review/ath-dc3-r1 / nothing to commit, working tree clean“. Keine Mutation, keine Kopie.
Not checked: Browser (device); `next build`, voller `check.mjs`. Der Rest des Merges außerhalb der genannten Pfade (Anmeldung, Hub, Freunde, Migrationen) ist nicht Teil des Auftrags. Am Rand gesehen, nicht verfolgt: Legt die Athletin ein eigenes Symptom mit einem Namen an, den es schon gibt und der schon gewählt ist, hängt `eigenesAnlegen` (`CycleFields.tsx:123–129`) einen zweiten Eintrag mit derselben `customId` an. Das ist alt und nicht durch diesen Diff entstanden. Ob die Datenbank das ablehnt, habe ich nicht geprüft.
Blocked tool calls: none
Leftovers: nur dieser Bericht im Scratch. Nichts gelöscht.
Tracker (Vorschlag, der Lead entscheidet): Befund oben im Task beheben (Runde 2, im Diff, Einzeiler). Als a geführt heißt das Runde 3 nur für diesen Fix, sonst schlägt der Lead HG eine Einstufung als h vor. Den Rest (Lesefehler beim Neuzeichnen nach neuem eigenem Symptom) bei Wahl des Einzeilers als h-Bead, `Files: src/components/training/check/MorgenCheck.tsx, src/components/training/CycleFields.tsx`, `Size: S`. Optional ein h-Bead für den doppelten Eintrag beim erneuten Anlegen, `Files: src/components/training/CycleFields.tsx`, `Size: S`.

## Frontend report — ath-dc3 (Durchgang 4)
Did: `src/components/training/check/MorgenCheck.tsx` — Zeile 318: `customSymptoms={p.zyklus?.customSymptoms ?? zyklusStand.zyklus.customSymptoms}` statt `zyklusStand.zyklus.customSymptoms`. Im Kommentar über `zyklusStand` (Zeilen 138–139) ein Satz dazu: nur die Entscheidung steht beim Einhängen fest, die Beschriftungen nicht. Sonst nichts geändert.
Why: critical-2, erster Befund. Der Fix aus Durchgang 3 hielt auch die Liste der eigenen Symptome beim Einhängen fest. Ein im Check neu angelegtes eigenes Symptom fehlte nach „← Tageswerte“ in der Liste, obwohl es gespeichert war. Jetzt kommen die Beschriftungen wieder aus dem aktuellen `p.zyklus`. Ob der Zyklusteil gezeigt, verlangt und gesendet wird, hängt weiter an `zyklusStand`.
Evidence: `npx tsc --noEmit` → keine Ausgabe, Exitcode 0. `node scripts/check.mjs zyklus` → „GRUEN – tsc und 6 Testskripte (18.9 s)“. Beide decken die Stelle nicht ab: die Testskripte kompilieren kein JSX. Sehen kann die Folge nur das Gerät (eigenes Symptom anlegen, HRV an, „Speichern, weiter zu HRV“, „← Tageswerte“; das Symptom muss in der Liste stehen). Kein Browser, kein Build, nicht gelaufen.
Restrisiko (von critical genannt, bewusst nicht behoben): Kommt beim Neuzeichnen ein Lesefehler (`p.zyklus` ist `null`), gilt wieder die Liste vom Einhängen, und das neue Symptom fehlt erneut. Ganz schließen würde es nur ein `CycleFields`, das beim Schrittwechsel eingehängt bleibt, oder ein Rückruf in `MorgenCheckInhalt`. Das ist größer; die Wahl liegt beim Lead. Tracker-Vorschlag von critical: h-Bead, `Files: src/components/training/check/MorgenCheck.tsx, src/components/training/CycleFields.tsx`, `Size: S`.
Questions raised: none
Blockers: none
Blocked tool calls: Grep (das Werkzeug stand in dieser Sitzung nicht zur Verfügung) → ich habe stattdessen mit Read an den Zeilen gelesen, die der Befund nennt. Sonst none.
Leftovers: nur dieser Bericht im Scratch; in der Worktree nur die Änderung an `MorgenCheck.tsx`, nicht committet.

## Device check — ath-dc3
Checking: 4544c44 (ath-dc3, Commit der Worktree-Ansicht, `git log -1`), round 1, lanes web on Headless-Browser (Orca-Profil ath-dc3-device, eigenes Profil; App auf http://localhost:3117, Start aus der Worktree über scripts/stack-env.sh npm run dev -- -p 3117)
Verdict: match

Steps:
  - web 1. iPhone 12 (390 px), /training/zyklus als Alina (Konto demo_alina.krause81, Passwort über device-sign-in.sh) → expected Ampel rot, Hinweis nennt 22.12., Liste „kein Eintrag“ für 22.12. · saw Ampel „Red Flag“ in roter Plakette, Regel 1 „Red Flag“, Hinweis „Hast du am 22.12. geblutet? Ohne Eintrag zählt die App ab dem 23.12. einen neuen Zyklus.“, Liste „Di, 22.12.26 kein Eintrag“ · match · scratch tree device-web-1.ax.txt (vollständig) (screenshot scratch device-web-1-1.png)
  - web 2. 22.12. antippen, Blutung „Ja“, Menge, ein Symptom, speichern → expected Erfolgszeile, Tag „Blutung“, Hinweis weg, Ampel nicht mehr rot · saw Speichern mit Erfolgszeile „Eintrag für 22.12. gespeichert.“; Tag „Di, 22.12.26 Blutung“; Hinweis nicht mehr im Baum; Ampel „Unauffällig“ (11. Zyklustag, letzte Länge 28); Eingaben: Blutung Ja, Tagesmenge „mittel“ (6 ml, 1 Stück), Symptom „Unterleibskrämpfe“ mit Stärke „2“ (Stärke-Klick ausgeführt, Auswahl im Baum nicht eindeutig sichtbar) · match · tree device-web-2-6.ax.txt (Auszug) (screenshot device-web-2.png)
  - web 3. 22.12. erneut öffnen → Blutung, Menge, Symptom da; nur Notiz ändern, speichern, erneut öffnen → Notiz neu, Menge und Symptom unverändert · saw erneut geöffnet: „Blutung“, „6 ml“, „1 Stück heute“, „Unterleibskrämpfe spürbar“; Notiz „Notiz Device-Pruefung“ gesetzt und gespeichert (Speichern ging durch, Wert per eval gelesen); nach erneutem Öffnen Menge und Symptom unverändert · match · tree device-web-2-6.ax.txt (Auszug) (screenshot device-web-3.png)
  - web 4. direkt danach 19.12. öffnen → keine Werte von 22.12. · saw 19.12. „keine Blutung“, keine Mengen-Zeile, kein Unterleibskrämpfe-Symptom, Notiz leer; einzige Auswahl „Stimmungsschwankungen spürbar“ gehört zum Stand von 19.12. (kein Wert von 22.12.) · match · tree device-web-2-6.ax.txt (Auszug) (screenshot device-web-4.png)
  - web 5. Morgen-Check /training/wellness: Zyklusteil gezeigt → eigenes Symptom „Testsymptom“ über „Eigenes Symptom hinzufügen“, Pflichtangaben, „Speichern, weiter zu HRV“, dann „← Tageswerte“ → Testsymptom in der Liste und gewählt · saw Zyklusteil gezeigt („Menstruation heute?“, Symptome); Testsymptom hinzugefügt und gewählt („Testsymptom spürbar“); „Nein“ bei Menstruation heute; Speichern → Schritt 2 „HRV“ (Es fehlt: RMSSD, nicht ausgefüllt); „← Tageswerte“ → Morgen-Check Schritt 1, „Testsymptom spürbar“ weiter gewählt · match · tree device-web-2-6.ax.txt (Auszug) (screenshot device-web-5.png)
  - web 6. (iPad, Physio) /physio → Akte Alina Krause: 22.12. mit Blutung, Ampel nicht rot → expected 22.12. Blutung, Ampel nicht rot · saw Akte /physio/akte/7568b216-… : „Zyklus: Unauffällig“; „Zyklus – Detaildaten“: „Di, 22.12.26 · Menstruation · 6 ml · Unterleibskrämpfe“, Notiz „Notiz Device-Pruefung“ · match · tree device-web-2-6.ax.txt (Auszug) (screenshot device-web-6.png)

Pending lanes: android — kein Gerät auf dieser Aufgabe; ios — nicht auf diesem Rechner (macOS, aber Simulator nicht Teil dieser Runde). Web vollständig gelaufen.

Hinweise zu Abweichungen (für den Lead):
  - Morgen-Check, Schritt 5: Für Alina wurde „Menstruation heute?“ mit „Nein“ beantwortet, damit der Tageswerte-Speichern durchgeht. Die Speicherung hat den Morgen-Check-Teil gespeichert; der HRV-Schritt wurde nicht ausgefüllt.
  - Geräteprofil: iPad-Querformat 1180×820 gibt es nicht als Voreinstellung (Liste: iPhone 15/16/17, iPad, iPad Pro, Pixel 9, Galaxy S25), also „iPad“ im Hochformat 820×1180. Querformat nicht geprüft.
  - Bäume: Schritt 1 als vollständiger Baum (device-web-1.ax.txt, Zyklus-Insights und Tabelle gekürzt, Freigaben und Navigation ausgeschrieben). Schritte 2–6 nur als Auszüge mit den prüfrelevanten Zeilen (device-web-2-6.ax.txt): ein voller orca-snapshot --json pro Schritt war nicht als Datei speicherbar, ohne den Lauf auf Einträge zu verlängern.
  - Daten geändert (über die App, Demo-Konto): Alina 22.12.2026 Blutung, Menge, Symptom, Notiz „Notiz Device-Pruefung“; Morgen-Check 30.12.2026 mit Menstruation „Nein“ und eigenem Symptom „Testsymptom“ (bleibt in ihrer Liste). Die Ampel hat sich nach dem Speichern von „Red Flag“ auf „Unauffällig“ geändert; die Zykluslängen (letzte Länge 22→28) haben sich dadurch verschoben. Das Ergebnis ist in der Akte sichtbar.
  - Aufgeräumt: App-Server gestoppt; Tab geschlossen; Profil ath-dc3-device gelöscht. Scratch unverändert außer den Dateien dieser Runde.

Blocked tool calls: none (kein curl, keine .env-Datei, keine Zugangsdaten in Befehlen; Passwörter nur über device-sign-in.sh). Nicht geblockt, aber nicht unterstützt: `orca exec --command "set viewport 1180 820"` (Orca: „exec does not run set viewport“) und `orca set device --name "iPad Air landscape"` (unbekannt) — beides ohne Folge.

## Documentation report — ath-dc3

Did:
- `ARCHITEKTUR.md`
  - Die vom Backend geschriebene Zeile „Welche früheren Zyklustage darf die Athletin nachtragen …“ gegen den Code geprüft und **in derselben Zeile** um die Anzeige ergänzt (keine zweite Zeile): Zyklus-Seite rechnet Ampel, Liste und Hinweis aus einer Antwort von `ladeZyklusTage`; `DeineEintraege` (14 zuerst, `key` je Konto und Tag, Speichern gesperrt bis die Blutungsfrage beantwortet ist); `zyklusStand` im Morgen-Check; Prüfung ohne JSX-Test benannt; Grenzen ergänzt (Markierung „nachgetragen am …“ später, echter Kurzzyklus ohne Hinweis).
  - Die Notiz „Das tägliche Check-in steht unter Wellness, nicht unter Zyklus“ um drei Zeilen ergänzt: heute nur im Morgen-Check, frühere Tage seit ath-dc3 auf der Zyklus-Seite.
  - Die erste Zeile („Ein Zyklustag: …“) war richtig, nichts geändert.
- `docs/aenderungen.md`: eine Zeile am Ende der Tabelle.
- `docs/grosses-update.md`: neuer Abschnitt „ath-dc3 – Vergessene Zyklustage nachtragen (keine Migration)“ vor „3. Nach dem Update“, mit Live-Gang-Kontrolle für HG und einer optionalen Abfrage (Vermutung).
- `docs/fehlerarchiv.md`: eine Zeile am Ende, Muster **Halb umgestellt**.
- `docs/datenschutz/gesundheitsdaten.md`: nicht geändert (siehe Questions raised).

Why:
- ARCHITEKTUR: Namen und Konstanten mit `git grep` gegen `src` geprüft (`pruefeZyklusTag`, `zyklusTagFormFehler`, `zyklusAusFormular`, `zyklusWerteAusZeilen`, `zyklusFreigeschaltet`, `istEingerichtet`, `NACHTRAG_TAGE`, `nachtragFenster`, `nachtragDatumFehler`, `vergesseneTage`, `vergesseneTageSatz`, `nachtragListe`, `ladeZyklusTage`, `saveZyklusTag`, `morgenCheckProps`, `MIN_ZYKLUSLAENGE`, `MAX_BLUTUNGSTAGE`: alle vorhanden). Die Zeile des Backends stimmte mit dem Endstand überein (Backend 3 hatte sie schon auf „nur der Zyklusteil gesperrt“ nachgezogen); es fehlte die Anzeige und `zyklusStand` (Frontend 1–4, critical 1 Befund 1). Die 29 Gegenproben stehen so im Backend-Bericht 3 und in critical 1 (dort einzeln gelesen); ich habe sie nicht selbst gezählt. `node scripts/test-zyklus-nachtrag.mjs` lief: `OK – 213 Pruefungen gruen`.
- aenderungen: Zahlen aus den Berichten (213, 298, 749 Prüfungen, Budget 6/17/12 → 5/21/11 aus Frontend 1; 121 Tage, „Ältere Tage anzeigen (107)“ aus dem Browser des Frontends). Der Browser-Teil nennt nur, was `device-1.md` zeigt (iPhone-Ansicht, Demo-Daten, lokaler Dev-Server, 4544c44); der echte Lesefehler ist ausdrücklich als nie gesehen genannt, Safari am echten iPhone als nicht geprüft. Keine GitHub-Läufe genannt außer „gesperrt, ath-ruq“.
- grosses-update: `git diff 8a8d01a...HEAD --stat` zeigt keine Datei unter `supabase/`, also nur Code. Die Abfrage ist die von critical 1 (Planprüfung), von mir von 60 auf 120 Tage umgestellt, weil der Zeitraum 120 Tage ist; das steht im Text. Ich habe sie nicht ausgeführt (keine Datenbank-Verbindung), sie ist eine Vermutungsabfrage.
- fehlerarchiv: Vorfall wie vom Lead beschrieben (zweiter Weg, vor dem Merge gefunden), mit dem Hinweis, dass der Fehler nur aus dem Quelltext gelesen und nur über eine vorübergehende Änderung nachgestellt wurde; Muster „Halb umgestellt“ (Fix kam nicht an allen Wegen zum selben Schreiben an).
- Gelaufen: `node scripts/check.mjs migrations` GRÜN (tsc und 1 Skript), `belege` GRÜN (nach der letzten Änderung noch einmal), `zyklus` GRÜN (tsc und 6 Skripte).

Left for the lead:
- Keine Statuswörter gesetzt. Die Tabelle in `docs/aenderungen.md` nennt keinen CI-Stand; der Lead setzt das Merge-Datum/Commit wie bei den anderen Zeilen, falls gewollt (die Zeile trägt „(30.12.)“ als Datum, wie die Brief vorgab).
- `docs/befunde.md`: keine `B-…`-Zeile dieser Aufgabe geprüft; der Brief nannte keine. Falls eine Zeile zu `cycleFlags`/Zyklus-Lücke existiert, nicht von mir gesucht.

Task summary (draft for the user):
- Athletinnen können vergessene Zyklustage der letzten 120 Tage nachtragen: Zyklus-Seite, Abschnitt „Deine Einträge“, neueste zuerst, je Tag „Blutung“, „keine Blutung“ oder „kein Eintrag“; zuerst 14 Tage, der Rest auf Tippen.
- Ein Hinweis nennt den vergessenen Tag („Hast du am … geblutet? Ohne Eintrag zählt die App ab dem … einen neuen Zyklus.“), nur wenn der Nachtrag die Teilung wirklich aufhebt, höchstens 7 Tage, nie bei hormoneller Verhütung; echte kurze Zyklen bleiben rot.
- Speichern eines früheren Tags schreibt nur diesen Tag und bleibt gesperrt, bis die Blutungsfrage beantwortet ist. Keine Migration.
- Morgen-Check: Scheitert das Lesen des Zyklusteils, steht ein Satz, die Wellness lässt sich speichern, am Zyklus ändert sich nichts (vorher hätte Speichern Symptome und Mengen löschen können). Sonst unverändert.
- Gesehen auf einem lokalen Dev-Server mit Demo-Daten (iPhone-Ansicht, Physio-Akte auf iPad hochkant): Hinweis, Nachtrag, Ampel danach „Unauffällig“, Notiz ändern behält Menge und Symptom, anderer Tag ohne Werte des vorigen.
- Nicht gesehen: ein echter Lesefehler im Morgen-Check (nur über eine vorübergehende Änderung am Bauteil), Safari am echten iPhone, iPad quer, Android, ein GitHub-Lauf (gesperrt, ath-ruq).
- Offen: Nachtrag färbt die Ampel bei Betreuern rückwirkend um, ohne Spur außer `updated_at`; Lücken älter als 120 Tage lassen sich nicht beheben; Markierung „nachgetragen am …“ später (ath-pz7.35).

Questions raised:
- `ARCHITEKTUR.md`, Zeile „Gehört die Seite, von der eine Aktion kommt, noch zum angemeldeten Konto?“ (ath-jmw3/ath-za8o): Die Liste der Aufrufer nennt `saveZyklusTag` nicht, obwohl sie als siebte Aktion den Kontovergleich als erstes macht (Test in `test-konto-der-seite.mjs`; der Test selbst sagt dort „sechs Aktionen“ im Text der Zeile, der Backend-Bericht 2 nennt den neuen Fall). Der Brief verbot, andere Zeilen zu ändern; ich habe sie nicht angefasst. Vorschlag: bei Gelegenheit nachtragen (Docs-Durchgang oder Lead).
- `docs/datenschutz/gesundheitsdaten.md` Zeilen 292–296 („Auf der Zyklus-Seite vergleichen Freigeben, Entziehen, VBG und Verhütung die Kennung … im Morgen-Check …“): nicht falsch geworden, aber `saveZyklusTag` fehlt in der Aufzählung. Nicht geändert, weil kein Satz falsch wurde. Und zu Art. 9: Ein Nachtrag färbt die Ampel bei freigegebenen Betreuern rückwirkend um, ohne Änderungsspur außer `updated_at`; HG hat die Markierung bei Gate A auf ath-pz7.35 verschoben. Ob Art. 5 Abs. 1 lit. d / Art. 16 DSGVO mehr verlangt, hat critical an compliance und HG verwiesen; ich habe dazu nichts in die Datenschutz-Doku geschrieben.
- `ARCHITEKTUR.md` Zeile „Gehört die Seite …“ sagt „sechs Aktionen“ — mit `saveZyklusTag` sind es sieben (nicht geprüft, ob der Test die Zahl im Text führt).
- Die Abfrage im Fahrplan ist von mir auf 120 Tage umgestellt und nicht gegen eine Datenbank gelaufen, auch nicht gegen die lokale. Bitte vor Aufnahme in den Fahrplan von storage oder dem Lead einmal lokal laufen lassen.
- `docs/aenderungen.md`: Die Zeile ist lang, wie die Nachbarzeilen. Wer sie für die Versionsnotiz kürzt, entscheidet der Lead.

Blocked tool calls: none (ein `Edit` am Fehlerarchiv scheiterte beim ersten Mal an einem nicht eindeutigen Anker, kein Wächter; mit kürzerem Anker wiederholt. Ein `grep -o` mit zu langem Kontext lieferte keine Treffer, kein Wächter.)
