## 0175 – Gruppen ganzer Tage in einem Zug (ath-pz7.12)

Was sich ändert: Die neue Gruppen-Seite schreibt ganze Tage auf einmal
(Antippen, Tag oder Woche zufällig, „Wie Montag“, Löschen, Rückgängig). Das
macht eine neue Funktion `gruppen_tage_setzen`, alles oder nichts: Sie prüft,
ob der Aufrufer die Mannschaft planen darf (`can_plan_team`, 0158), sperrt die
Mannschaft für die Dauer des Aufrufs, vergleicht den Stand, den der Browser
zuletzt kannte, mit der Datenbank und schreibt nur, wenn beide gleich sind;
sonst meldet sie „Konflikt“ samt gespeichertem Stand. Zwei Betreuer
überschreiben einander so nie still. Dazu verlangt die Schreibregel `gm_write`
von `group_members`, dass der zugeteilte Spieler ein aktiver Spieler der
Mannschaft der Gruppe ist (bisher prüfte sie nur die Mannschaft der Gruppe).
Lesen ändert sich für niemanden, Daten ändern sich nicht; bestehende Zeilen
mit Gewechselten, Inaktiven oder Nicht-Spielern bleiben stehen. Die Migration
prüft sich selbst und bricht sonst ohne Änderung ab.

Reihenfolge: in Schritt 4 **direkt nach 0158** (bricht ohne Änderung ab,
solange 0158 fehlt; setzt 0097 voraus, auf `main`). Der neue Code ruft die
Funktion: Zwischen Schritt 3 und 0175 meldet die Gruppen-Seite beim Speichern
einen Fehler und schreibt nichts. Darum zügig nach 0158. Zum alten Code frei
(er ruft die Funktion nicht und schreibt `group_members` mit dem
Dienstschlüssel, den `gm_write` nicht trifft). Darf ein zweites Mal laufen.
**Nach 0175 brechen ein erneutes 0158 und der Rückweg 0158 ohne Änderung ab**
(„Regeln anders als erwartet: group_members.gm_write“): Beide erwarten
`gm_write` im Wortlaut von 0158. Soll 0158 noch einmal laufen (etwa nach einem
erneuten 0151): Rückweg 0175, 0158, 0175. Lokal zurückgerollt geprobt, auch
mit 0151 davor. 0155 und der Rückweg 0155 lassen 0175 unberührt (lokal
zurückgerollt: danach `anon` weiter ohne Ausführrecht).
Rückweg: `supabase/rueckweg/0175_rueckweg.sql`, **nach dem alten Code** (der
neue ruft die Funktion), **vor dem Rückweg 0158**.

### Schritt 0175-A – Zählabfrage vorher (HG, ändert nichts)

Dieselbe Abfrage steht im Kopf der Migration.

<!-- abfrage: 0175-a -->
```sql
select
  (select count(*) from (
     select gm.player_id, g.team_id, g.weekday
     from public.group_members gm
     join public.training_groups g on g.id = gm.group_id
     where g.weekday is not null
     group by 1, 2, 3 having count(*) > 1) d)            as spieler_zwei_gruppen_am_tag,
  count(*) filter (where p.team_id is distinct from g.team_id) as mitglieder_fremde_mannschaft,
  count(*) filter (where p.role::text <> 'player')      as mitglieder_keine_spieler,
  count(*) filter (where p.active is not true)          as mitglieder_inaktiv,
  count(*)                                              as mitglieder_alle,
  (select count(*) from public.training_groups where weekday is null) as gruppen_ohne_wochentag,
  (select count(*) from public.training_groups
    where weekday is not null and weekday not between 1 and 7) as gruppen_wochentag_ausserhalb,
  (select count(*) from public.training_groups
    where time is not null and time !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$') as gruppen_uhrzeit_anders,
  (select count(*) from public.training_groups
    where btrim(name) = '' or char_length(name) > 100) as gruppen_name_ausserhalb
from public.group_members gm
join public.training_groups g on g.id = gm.group_id
join public.profiles p on p.id = gm.player_id;
```

- [ ] Ergebnis an mich. Eine Zeile. Keine Zahl ist ein Fehler, und keine hält
      0175 auf; sie sagen, wie viele Zeilen außerhalb dessen liegen, was die
      neue Seite schreibt. `spieler_zwei_gruppen_am_tag`: Diese Tage
      repariert der erste Speichern-Aufruf der Seite für den Kader; ein
      Spieler außerhalb des Kaders bleibt doppelt. `mitglieder_fremde_mannschaft`,
      `_keine_spieler`, `_inaktiv`: Zeilen, die `gm_write` ab 0175 nicht mehr
      neu schreiben ließe; sie bleiben stehen, die neue Seite zeigt sie nicht.
      `gruppen_uhrzeit_anders`, `gruppen_name_ausserhalb`: bleiben, bis jemand
      Uhrzeit oder Namen dieser Gruppe ändert. Lokal (Demodaten): alles 0,
      `mitglieder_alle` 246.

### Schritt 0175-B – Einspielen (HG)

- [ ] Inhalt von `supabase/migrations/0175_gruppen_tage_setzen.sql` komplett
      in den SQL-Editor, direkt nach 0158. Erwartete Meldung (lokal): „0175:
      gruppen_tage_setzen steht (security definer, nur authenticated);
      gm_write verlangt beim Schreiben einen aktiven Spieler der Mannschaft
      der Gruppe; Lesen unveraendert.“ **Steht „0175 abgebrochen, nichts
      geaendert …“:** Meldung vollständig an mich („erst 0158“: 0158 fehlt).
- [ ] Kommt „lock timeout“ oder „deadlock detected“, wurde nichts geändert:
      noch einmal ausführen (`lock_timeout` 5 s auf `group_members`).

### Schritt 0175-C – Prüfen (HG, direkt danach)

<!-- abfrage: 0175-c -->
```sql
select
  to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)') is not null as funktion_da,
  coalesce((select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) = '6368c0e5b6418dcd2acbb9e04707ec0c'
            from pg_proc where oid = to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)')), false) as rumpf_wie_repo,
  coalesce(has_function_privilege('authenticated', to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)'), 'execute'), false) as authenticated_darf,
  coalesce(has_function_privilege('anon', to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)'), 'execute'), true) as anon_darf,
  coalesce(has_function_privilege('service_role', to_regprocedure('public.gruppen_tage_setzen(uuid, integer[], jsonb, jsonb, integer)'), 'execute'), true) as dienstschluessel_darf,
  exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'group_members' and policyname = 'gm_write'
          and position('pl.active' in with_check) > 0 and position('can_plan_team(' in qual) > 0 and position('active' in qual) = 0) as gm_write_prueft_spieler;
```

- [ ] Eine Zeile: `funktion_da` t, `rumpf_wie_repo` t, `authenticated_darf`
      t, `anon_darf` f, `dienstschluessel_darf` f, `gm_write_prueft_spieler`
      t. Weicht etwas ab: Ausgabe an mich.
- [ ] Schritt 1, Zeile 0175: true.

Rückweg: `supabase/rueckweg/0175_rueckweg.sql` komplett in den SQL-Editor,
erst nach dem alten Code. Erwartete Meldung „0175-Rueckweg: …“. Danach 0175-C:
`funktion_da` f, die anderen Spalten f bzw. t bei `anon_darf` und
`dienstschluessel_darf` (die Funktion fehlt), `gm_write_prueft_spieler` f.
0175 ist danach erneut einspielbar.
