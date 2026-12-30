# Fahrplan-Teile für 0173 und 0174 (storage ath-pz7.7, zum Einfügen durch den Docs-Durchgang)

Jeder Teil steht zwischen `<!-- teil: … -->` und `<!-- ende -->`; die Marken
gehören nicht in den Fahrplan. Wo ein Teil eine bestehende Stelle ändert,
steht „ersetzt“ dabei. Geprüft: Die vier Teile `uebersicht-0173`,
`uebersicht-0174`, `haken-0173`, `haken-0174` in eine Kopie des Fahrplans
eingesetzt, `FAHRPLAN=<kopie> node scripts/test-migrations.mjs` grün
(Bericht storage-1.md, Evidence). Alle erwarteten Werte „lokal“ sind am
30.12.2026 auf dem lokalen Stack gemessen (Stand nach 0174).

## 2. Einleitung (ersetzt Zahlen)

Zeile 45 f.: „**33 Migrationen** … (gezählt: 0133–0172 …; die Übersicht unten
hat 33 Zeilen …)“ → **35 Migrationen**, „0133–0174“, „35 Zeilen“.
Zeile 61: „Die 32 kommen nicht in Nummernfolge an“ — steht schon heute neben
„33“; der Docs-Durchgang prüft die Zahl (Befund am Rand, nicht von mir
nachgezählt).
Zeile 63, in die Aufzählung: „…, 0171 vor dem Code nach 0167, **0173 vor dem
Code nach 0171**, 0162 als letzte vor dem Code (nach **0173**), 0157 erst nach
dem Code, 0163 direkt nach 0157, **0174 direkt nach 0163**, …“
Absatz „kam danach dazu“ ergänzen:

<!-- teil: einleitung-probe -->
**0173 und 0174 kamen danach dazu** (ath-pz7.7), ebenfalls nicht im Ablauf
geprobt: lokal auf dem Stand nach 0172 eingespielt (alle 172 davor in
Nummernfolge); zurückgerollt geprobt: beide ein zweites Mal (nichts
geändert), Rückweg 0174 zweimal, Rückweg 0173 zweimal (Wahl in drei
Einheiten gesetzt, gemeldet als verloren), 0173 und 0174 wieder (Katalog von
Funktion, Spalten, Prüfregeln, Rechten und Kommentaren gleich dem Stand
vorher); 0174 mit einem Testblock (289 Zellen, alte Spalten Zeile für Zeile
gleich); Abbrüche ohne Änderung: erneutes 0163, Rückweg 0163, Rückweg 0157,
Rückweg 0162 und Rückweg 0173 nach 0174; 0174 ohne 0173; 0174 auf dem Stand
nach 0157 (Abschnitte „0173“ und „0174“).
<!-- ende -->

## 2.1 Übersicht — neue Zeilen

Direkt unter der Zeile `| 0171 |`:

<!-- teil: uebersicht-0173 -->
| 0173 | Gewähltes Zeichen je Einheit: Spalte `unit_symbol` (Text, leer erlaubt, ohne Vorgabe) an `training_days` und `template_days`, Prüfregel mit acht Werten (`lower`, `upper`, `full`, `power`, `sprint`, `conditioning`, `mobility`, `neutral`); leer heißt „die App schlägt vor“. Keine eigenen Rechte, die Spalten folgen den Tabellen | **vor dem Code** (ath-pz7.7), in Schritt 2 nach 0171, vor 0162 | 0001, 0003, 0046, 0047 (auf `main`) | nein, zwei leere Spalten | `0173_rueckweg.sql` (Abschnitt „0173“), **nach dem alten Code und nach dem Rückweg 0174**; **löscht jede getroffene Wahl** |
<!-- ende -->

Direkt unter der Zeile `| 0163 |`:

<!-- teil: uebersicht-0174 -->
| 0174 | Blockansicht liefert Wahl und Übungen für das Zeichen (`block_week_cells`, neue Spalten `unit_symbol` und `exercise_ids`; welches Zeichen, rechnet nur die App) | **nach** dem Code (ath-pz7.7), **direkt nach 0163**; soll 0163 oder 0157 noch einmal laufen: erst Rückweg 0174 (Abschnitt „0174“) | 0163, 0173 | nein | `0174_rueckweg.sql` (Abschnitt „0174“), **vor den Rückwegen 0163, 0157, 0162 und 0173** |
<!-- ende -->

Zeile `| 0163 |` ändern (ersetzt): Spalte „Wann“: „… soll 0157 noch einmal
laufen: erst Rückweg **0174, dann Rückweg** 0163, dann 0157, dann 0163**, dann
0174**“; Spalte „Rückweg“: „`0163_rueckweg.sql` (Abschnitt „0163“), **nach dem
von 0174**, vor dem von 0157 und vor dem von 0162“.

Zeile `| 0162 |`, Spalte „Wann“: „als letzte in Schritt 2“ bleibt (0173 steht
davor); Spalte „Rückweg“: „… nach dem von 0163 (**und damit nach dem von
0174**) und nach dem alten Code …“.

## 2.2 Schritt 1 — Zeilen

In der Abfrage `schritt-1` die Zeile `('0163', …)` ersetzen und zwei Zeilen
anhängen (vor `('0172', …)` bzw. nach ihr; die Abfrage sortiert selbst).
Achtung Komma: `('0172', …)` ist heute die letzte Zeile ohne Komma.

<!-- teil: schritt-1-zeilen -->
  ('0163', coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) in ('7a511276dbbc517c39e6c5216be08320', '85829d8f6453f46e702667d2a67440cc') from pg_proc where oid = to_regprocedure('public.block_week_cells(uuid, date, date)')), false)),
  ('0173', (select count(*) from pg_constraint where conname in ('training_days_unit_symbol_check', 'template_days_unit_symbol_check')) = 2 and (select count(*) from information_schema.columns where table_schema = 'public' and table_name in ('training_days', 'template_days') and column_name = 'unit_symbol') = 2),
  ('0174', coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = '85829d8f6453f46e702667d2a67440cc' from pg_proc where oid = to_regprocedure('public.block_week_cells(uuid, date, date)')), false))
<!-- ende -->

Erwartung darunter (ersetzt): „39 Zeilen, **9 true, 30 false** (… 0133–0170
und 0172 …)“ → **41 Zeilen, 9 true, 32 false** (0133–0170, 0172–0174);
„false bei … 0151–0170 und 0172“ → „… 0151–0170 und 0172–0174“. Absatz zur
Zeile 0163 (ersetzt):

<!-- teil: schritt-1-text -->
      Die Zeile 0163 ist nur true, wenn `block_week_cells` Zeichen für Zeichen
      (Leerraum zusammengefasst) den Rumpf aus 0163 **oder aus 0174** hat (0174
      trägt `begonnen` weiter). Nach dem Rückweg 0163 ist sie false, die Zeile
      0157 bleibt true (der Rumpf aus 0157 liest weiter `training_sessions`);
      nach 0163 sind beide true.

      Die Zeile 0173 ist nur true, wenn beide Spalten `unit_symbol` und beide
      Prüfregeln da sind; die Zeile 0174 nur, wenn `block_week_cells` Zeichen
      für Zeichen den Rumpf aus 0174 hat. Lokal belegt, zurückgerollt: nach
      0174 alle drei true; nach Rückweg 0174: 0163 true, 0173 true, 0174
      false; dazu nach Rückweg 0173: 0173 false; dazu nach Rückweg 0163: alle
      drei false.
<!-- ende -->

## 2.3 Schritt 2 — Haken und Struktur

„**Die sechzehn Migrationen**“ → „**Die siebzehn Migrationen**“. Haken direkt
vor dem Haken `0162_beginn_je_uebung.sql`:

<!-- teil: haken-0173 -->
- [ ] `supabase/migrations/0173_zeichen_je_einheit.sql` – je eine leere
      Spalte `unit_symbol` für das gewählte Zeichen einer Einheit an Plan und
      Vorlage (ath-pz7.7). **Vor dem Code**; davor die Abfragen aus Abschnitt
      „0173“ unten (Schritt 0173-A), danach 0173-C.
<!-- ende -->

In der Abfrage `schritt-2-struktur` zwei Zeilen (vor der letzten Zeile der
`values`-Liste, Komma beachten):

<!-- teil: struktur-zeilen -->
  ('0173 Spalten Zeichen je Einheit',
     (select count(*) from information_schema.columns where table_schema = 'public' and table_name in ('training_days', 'template_days') and column_name = 'unit_symbol' and data_type = 'text' and is_nullable = 'YES' and column_default is null)::text, '2'),
  ('0173 Pruefregeln Zeichen (acht Werte)',
     (select count(*) from pg_constraint where conname in ('training_days_unit_symbol_check', 'template_days_unit_symbol_check') and position('''mobility''' in pg_get_constraintdef(oid)) > 0)::text, '2'),
<!-- ende -->

Lokal: beide `2`, `ok` t.

## 2.5 Schritt 4

Überschrift und Reihenfolge: hinter „0163“ jeweils „**0174**“ einfügen
(„0133, 0172, 0157, 0163, 0174, 0153, …“; „0163 direkt nach 0157, **0174
direkt nach 0163**“). Satz „Soll 0157 später noch einmal laufen: erst Rückweg
0163, dann 0157, dann 0163“ → „erst Rückweg 0174, dann Rückweg 0163, dann
0157, 0163, 0174 (ein erneutes 0157 nach 0163 und ein erneutes 0163 nach 0174
brechen ohne Änderung ab)“. Haken direkt vor dem Haken „0153 nach Abschnitt
„0153““:

<!-- teil: haken-0174 -->
- [ ] 0174 nach Abschnitt „0174“ unten, Schritte 0174-A bis 0174-C, **direkt
      nach 0163**: `supabase/migrations/0174_block_zeigt_zeichen.sql`. Erst,
      wenn der Code von ath-pz7.7 läuft (Schritt 3) und 0173 da ist.
<!-- ende -->

## 2.6 Rückwege

Satz „0161, 0163, 0164, … brauchen keinen bestimmten Code“: **0174** dazu
(„0174: Der Code von ath-pz7.7 zeigt ohne die Spalten in der Blockansicht
kein Zeichen, nie ein falsches“). Satz „Der Rückweg 0162 braucht den alten
Code“: „Die Rückwege 0162 **und 0173** brauchen den alten Code.“
„Dreizehn Paare“ → **siebzehn** (vier neue, alle mit Vorprüfung): in der
ersten Aufzählung „In acht Paaren“ → „In zwölf Paaren“ und dazu „Rückweg 0163,
Rückweg 0157 und Rückweg 0162 (je vor dem von 0174), Rückweg 0173 (vor dem von
0174)“. Neue Paare in der Liste, vor dem Paar 0163/0157:

<!-- teil: rueckweg-paare -->
- erst `0174_rueckweg.sql`, dann `0163_rueckweg.sql` (der Rückweg 0163 findet
  nach 0174 einen fremden Rumpf und bricht ohne Änderung ab: „Der Rumpf von
  block_week_cells (md5 85829d8f…) ist weder der aus 0163 noch der aus
  0157“; ebenso der Rückweg 0157 und ein erneutes 0163; lokal belegt,
  zurückgerollt);
- erst `0174_rueckweg.sql`, dann `0162_rueckweg.sql` (der Rückweg 0162 bricht
  ab, solange `block_week_cells` `training_starts` liest; seine Meldung sagt
  „Erst Rueckweg 0163“, nach 0174 heißt das: erst Rückweg 0174, dann Rückweg
  0163, dann dieser; lokal belegt);
- erst `0174_rueckweg.sql`, dann `0173_rueckweg.sql` (der Rückweg 0173 bricht
  ohne Änderung ab, solange eine Funktion `unit_symbol` nennt: „block_week_cells
  (uuid,date,date) nennt unit_symbol noch. Erst Rueckweg 0174.“ Ohne diese
  Vorprüfung liefe er durch, denn ein SQL-Rumpf hängt nicht an der Spalte, und
  die Blockansicht scheiterte danach bei jedem Aufruf; lokal belegt).
<!-- ende -->

Tabelle „Rückweg | Setzt voraus | Was verloren geht“, zwei Zeilen:

<!-- teil: rueckweg-tabelle -->
| 0173 | alter Code (2.7), Rückweg 0174; sonst bricht die Datei ohne Änderung ab („Erst Rueckweg 0174“) | **jede getroffene Wahl eines Zeichens**, in Plänen und Vorlagen (die Schlussmeldung vorher nennt die Zahl: „Wahl gesetzt in N Plan-Einheiten und M Vorlagen-Einheiten; sie geht verloren“). Nach einem erneuten 0173 schlägt die App für jede Einheit wieder aus den Übungen vor. Spalten und Prüfregeln weg; sonst nichts (lokal belegt: nach Rückweg 0174, Rückweg 0173, 0173, 0174 Katalog gleich dem Stand vorher) |
| 0174 | – (Abschnitt „0174“); vor Rückweg 0163, 0157, 0162 und 0173 | nichts, keine Daten; die Wahl bleibt in `training_days`. Die Blockansicht zeigt kein Zeichen mehr („nicht geladen“, nie neutral). `block_week_cells` danach Zeichen für Zeichen wie nach 0163; Ausführrecht nur `authenticated` und `service_role` |
<!-- ende -->

## Abschnitte (nach „## 0172 …“, vor „## ath-e3y …“)

<!-- teil: abschnitt-0173 -->
## 0173 – Gewähltes Zeichen je Einheit (ath-pz7.7)

Was sich ändert: `training_days` (Einheit im Spielerplan) und `template_days`
(Einheit in der Vorlage) bekommen je eine Spalte `unit_symbol`. Sie hält das
Zeichen, das der Trainer **gewählt** hat: `lower` (Unterkörper), `upper`
(Oberkörper), `full` (Ganzkörper), `power` (Schnellkraft), `sprint`,
`conditioning`, `mobility` oder `neutral`; eine Prüfregel weist jeden anderen
Wert ab. Leer heißt „keine Wahl, die App schlägt aus den Übungen vor“; der
Vorschlag wird nie gespeichert. Keine Zeile ändert sich (Spalte ohne
Vorgabe). Keine neuen Rechte: Die Spalten folgen den Tabellen (Plan: lesen,
wer den Plan liest, auch der Athlet; schreiben nur, wer den Spieler verwaltet.
Vorlage: lesen, wer die Vorlage sieht; schreiben nur Besitzer und Admin).

Reihenfolge: **vor dem Code von ath-pz7.7**, in Schritt 2 nach 0171 und vor
0162. Der neue Code schreibt die Spalte bei jedem Kopieren; fehlt sie,
scheitert jedes Kopieren und Vorlage-Anwenden. Der alte Code merkt nichts von
ihr. Rückweg: `supabase/rueckweg/0173_rueckweg.sql`, **nur nach dem alten
Code und nach dem Rückweg 0174; er löscht jede getroffene Wahl.**

### Schritt 0173-A – Abfragen vor dem Einspielen (HG, ändern nichts)

Dieselben Abfragen stehen im Kopf der Migration.

<!-- abfrage: 0173-a -->
```sql
select
  (select count(*) from information_schema.columns
    where table_schema = 'public' and table_name in ('training_days', 'template_days')
      and column_name = 'unit_symbol')                                    as spalten_schon_da,
  (select count(*) from public.training_days)                             as einheiten_plan,
  (select count(*) from public.template_days)                             as einheiten_vorlage,
  (select count(*) from pg_attribute
    where attrelid in ('public.training_days'::regclass, 'public.template_days'::regclass)
      and attacl is not null)                                             as spaltenrechte;
```

- [ ] Die Zahlen an mich. Erwartet: `spalten_schon_da` 0 (2 nach einem
      ersten Lauf), `spaltenrechte` 0, sonst **Halt** (dann bekäme die neue
      Spalte andere Rechte als die alten). `einheiten_plan` und
      `einheiten_vorlage` notieren. Lokal (nach 0173, also 2): 2, 1476, 0, 0.

<!-- abfrage: 0173-b -->
```sql
select q.quelle, coalesce(e.body_region, '(leer)') as region,
       count(*) as zeilen, count(distinct e.id) as uebungen
from (select 'plan' as quelle, te.exercise_id from public.training_exercises te where not te.is_warmup
      union all
      select 'vorlage', tx.exercise_id from public.template_exercises tx where not tx.is_warmup) q
join public.exercises e on e.id = q.exercise_id
where e.category = 'strength'
group by 1, 2 order by 1, 2;
```

- [ ] Ergebnis an mich. Es ändert nichts an 0173, sagt aber, wie oft der
      Vorschlag „neutral“ wird: Kraft ohne Körperregion ist für die Regel
      unbekannt. Lokal: eine Zeile `plan | (leer) | 5904 | 8` (die
      Demodaten haben keine Körperregion).

### Schritt 0173-B – Einspielen (HG)

- [ ] Inhalt von `supabase/migrations/0173_zeichen_je_einheit.sql` komplett
      in den SQL-Editor, in Schritt 2 nach 0171. Erwartete Meldungen (lokal):
      „0173: training_days.unit_symbol vorher nicht da“, dasselbe für
      `template_days`, harmlose „constraint … does not exist, skipping“,
      Schluss „0173: unit_symbol an training_days und template_days, acht
      Werte, Rechte wie die Tabellen; 0 Plan-Einheiten und 0
      Vorlagen-Einheiten mit Wahl; Selbstpruefung ohne Abweichung.“ Ein
      zweiter Lauf meldet „vorher schon da (zweiter Lauf)“ und denselben
      Schluss. **Fehlt der Schluss:** „0173 abgebrochen …“, nichts geändert,
      Meldung vollständig an mich. Kommt „lock timeout“: nichts geändert,
      noch einmal.

### Schritt 0173-C – Prüfen (HG, direkt danach)

<!-- abfrage: 0173-c -->
```sql
select c.table_name,
       c.data_type,
       c.is_nullable,
       c.column_default,
       (select pg_get_constraintdef(k.oid) from pg_constraint k
         where k.conrelid = ('public.' || c.table_name)::regclass
           and k.conname = c.table_name || '_unit_symbol_check')                          as pruefregel,
       has_column_privilege('authenticated', ('public.' || c.table_name)::regclass, 'unit_symbol', 'update') as authenticated_schreibt,
       has_column_privilege('anon', ('public.' || c.table_name)::regclass, 'unit_symbol', 'select')          as anon_liest
from information_schema.columns c
where c.table_schema = 'public' and c.column_name = 'unit_symbol'
order by 1;
```

- [ ] Zwei Zeilen, `template_days` und `training_days`, je: `text`, `YES`,
      leer, Prüfregel mit den acht Werten, `authenticated_schreibt` t (die
      Zeilenregeln entscheiden, wer wirklich darf), `anon_liest` f. Weicht
      etwas ab: Ausgabe an mich.
- [ ] Schritt 1, Zeile 0173: true.

Rückweg: `supabase/rueckweg/0173_rueckweg.sql` komplett in den SQL-Editor,
**erst nach dem alten Code (2.7) und nach dem Rückweg 0174**. Er löscht jede
getroffene Wahl. Erwartete Meldungen (lokal): „0173-Rueckweg: Wahl gesetzt in
N Plan-Einheiten und M Vorlagen-Einheiten; sie geht verloren.“, Schluss
„0173-Rueckweg: unit_symbol an training_days und template_days entfernt;
Selbstpruefung ohne Abweichung.“ Steht 0174 noch: „0173-Rueckweg abgebrochen:
block_week_cells(uuid,date,date) nennt unit_symbol noch. Erst Rueckweg 0174.“,
nichts geändert. Ein zweiter Lauf meldet 0 und 0 und denselben Schluss. 0173
ist danach erneut einspielbar.
<!-- ende -->

<!-- teil: abschnitt-0174 -->
## 0174 – Blockansicht liefert Wahl und Übungen für das Zeichen (ath-pz7.7)

Was sich ändert: `block_week_cells` (Blockansicht) bekommt zwei neue, letzte
Spalten: `unit_symbol` (die Wahl der Einheit aus 0173, leer = keine Wahl) und
`exercise_ids` (die Übungen der Zelle ohne Warm-up-Platzierung, je Zeile
einmal; ohne solche Übung eine leere Liste, nie leer im Sinne von „fehlt“).
Welches Zeichen daraus folgt, rechnet nur die App; die Datenbank ordnet keine
Übung einer Art zu. Alle bisherigen Spalten bleiben Zeichen für Zeichen wie
nach 0163 (die Migration vergleicht vorher und nachher jede Zelle jedes
Blocks und bricht sonst ohne Änderung ab). Die Funktion liest weiter mit dem
Zeilenschutz des Aufrufers. Weil sich die Rückgabe ändert, wird sie entfernt
und neu angelegt; das Ausführrecht steht danach ausdrücklich bei
`authenticated` und `service_role`, nicht bei `anon` und PUBLIC. Daten ändern
sich nicht.

Reihenfolge: **nach dem Code von ath-pz7.7 (Schritt 3), direkt nach 0163** in
Schritt 4. Setzt 0163 und 0173 voraus und bricht sonst ohne Änderung ab. Bis
0174 läuft, zeigt die Blockansicht kein Zeichen (nie ein falsches). 0155 muss
danach nicht noch einmal laufen. **Nach 0174 brechen ein erneutes 0163 und
0157 und die Rückwege 0163, 0157, 0162 und 0173 ohne Änderung ab:** erst
Rückweg 0174. Rückweg: `supabase/rueckweg/0174_rueckweg.sql`.

Lokal gemessen (Bericht storage ath-pz7.7), an einem Testblock (alle Pläne
einer Mannschaft, 289 Zellen) als Athletiktrainer, je 15 Läufe abwechselnd
alt und neu, Median: 29,4 ms (0163) gegen 32,3 ms (0174). Über die echte
Datenbank sagt das nichts.

### Schritt 0174-A – Zählabfrage vor dem Einspielen (HG, ändert nichts)

Dieselbe Abfrage steht im Kopf der Migration.

<!-- abfrage: 0174 -->
```sql
select
  (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
    where oid = to_regprocedure('public.block_week_cells(uuid, date, date)')) as rumpf,
  exists (select 1 from information_schema.columns
           where table_schema = 'public' and table_name = 'training_days'
             and column_name = 'unit_symbol')                              as spalte_0173_da,
  (select count(*) from public.training_days d join public.training_plans p on p.id = d.plan_id
    where p.block_id is not null and d.date is not null)                   as tage_in_bloecken,
  (select count(*) from (select 1 from public.training_days d join public.training_plans p on p.id = d.plan_id
    where p.block_id is not null and d.date is not null
    group by p.block_id, p.player_id, d.date, coalesce(d.unit_no, 1), d.template_id, d.unit_label
    having count(*) > 1) x)                                                as mehrfach_zellen,
  (select count(*) from pg_depend
    where refobjid = to_regprocedure('public.block_week_cells(uuid, date, date)')
      and deptype = 'n')                                                   as haengt_daran,
  (select proacl::text from pg_proc
    where oid = to_regprocedure('public.block_week_cells(uuid, date, date)')) as rechte_vorher;
```

- [ ] Die Zahlen an mich. Erwartet: `rumpf` `7a511276dbbc517c39e6c5216be08320`
      (0163), sonst **Halt** (`bbde40ef…` heißt: 0163 fehlt); `spalte_0173_da`
      t, sonst **Halt** (0173 fehlt); `haengt_daran` 0; `mehrfach_zellen` 0
      erwartet (ist es mehr, läuft 0174, solange diese Tage dieselbe Wahl
      tragen, sonst bricht sie ohne Änderung ab); `rechte_vorher` notieren.
      Lokal (nach 0174): Rumpf `85829d8f6453f46e702667d2a67440cc`, t, 0 Tage
      in Blöcken (der Demobestand hat keinen Block), 0, 0,
      `{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`.

### Schritt 0174-B – Einspielen (HG)

- [ ] Inhalt von `supabase/migrations/0174_block_zeigt_zeichen.sql` komplett in
      den SQL-Editor, direkt nach 0163. Erwartete Meldungen (lokal): „0174:
      block_week_cells vorher wie 0163“, harmlose „… does not exist,
      skipping“, „0174: N Zellen in M Bloecken festgehalten“, Schluss „0174:
      block_week_cells mit unit_symbol und exercise_ids (K Zellen mit Wahl);
      alte Spalten in N Zellen unveraendert; Rechte nur authenticated und
      service_role; Selbstpruefung ohne Abweichung.“ Ein zweiter Lauf meldet
      „vorher schon wie 0174 (zweiter Lauf)“ und denselben Schluss. **Fehlt
      der Schluss:** „0174 abgebrochen …“, nichts geändert, Meldung
      vollständig an mich.

### Schritt 0174-C – Prüfen (HG, direkt danach)

<!-- abfrage: 0174-c -->
```sql
select pg_get_function_result(p.oid) like '%, begonnen boolean, unit_symbol text, exercise_ids uuid[])' as hat_zeichen,
       position('training_sessions' in p.prosrc) > 0 as liest_einheiten,
       position('Europe/Berlin' in p.prosrc) > 0 as heute_berlin,
       p.prosecdef as definer,
       has_function_privilege('authenticated', p.oid, 'execute') as authenticated_darf,
       has_function_privilege('anon', p.oid, 'execute') as anon_darf,
       p.proacl::text as rechte
from pg_proc p
where p.oid = to_regprocedure('public.block_week_cells(uuid, date, date)');
```

- [ ] Eine Zeile: t, t, t, f, t, f,
      `{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}`
      (lokal). Weicht etwas ab: Ausgabe an mich.
- [ ] Schritt 1, Zeilen 0157, 0163 und 0174: true.

Rückweg: `supabase/rueckweg/0174_rueckweg.sql` komplett in den SQL-Editor,
**vor** einem Rückweg 0163, 0157, 0162 oder 0173 und vor einem erneuten 0163
oder 0157. Erwartete Meldungen (lokal): „0174-Rueckweg: block_week_cells
vorher wie 0174“, Schluss „0174-Rueckweg: block_week_cells wie nach 0163 (ohne
unit_symbol und exercise_ids); Selbstpruefung ohne Abweichung.“ Danach 0163-C
wie dort; Schritt 1: 0163 true, 0174 false. Ein zweiter Lauf meldet „vorher
schon wie 0163 (zweiter Lauf)“. 0174 ist danach erneut einspielbar.
<!-- ende -->

## Abschnitt „0163“ (ersetzt einen Satz)

„**Nach 0163 bricht ein erneutes 0157 ab** … erst Rückweg 0163.“ ergänzen:
„Ist 0174 eingespielt, gilt dasselbe für 0163 selbst und den Rückweg 0163:
erst Rückweg 0174 (Abschnitt „0174“).“
