## Critical review — ath-j84
Reviewing: plan `../athlenergy-records/hg/implementation_plan/ath-j84.md` gegen den Code auf `review/ath-j84-plan` an 0845843 (Branch von ath-a3f, Migrationen bis 0166 ohne 0162/0163), depth deep, round 1
Verdict: concerns

Kurz: Die Liste der sieben Fremdschlüssel stimmt. Es fehlt keine Betreuerspalte mit Athletenbezug, und keine steht falsch darin. Drei Punkte tragen den Plan aber nicht:
(1) Eine Athletin schreibt `cycle_access_log` selbst, mit beliebiger `staff_id`. Nach 0167 kann sie damit jedes Konto unlöschbar machen.
(2) Die Begründung von Regel 2 („no action, nicht restrict“) sichert die Reihenfolge innerhalb einer Anweisung nicht. Das ist eine Vermutung, unten belegt bis auf die Quelle.
(3) Regel 3 widerspricht HGs Satz. Es gibt eine kleinere Lösung, die zugleich einen zweiten Weg zum selben Datenverlust schließt (Vorlage löschen).

Findings:

  - F1 · `supabase/migrations/0086_cycle_access.sql:48-49` (Policy `cycle_access_log_player`, `for all`, Bedingung nur `player_id = auth.uid()`). Keine spätere Migration ändert sie (grep über alle Migrationen).
    Problem: Das Zyklus-Protokoll schreibt die Athletin selbst. Sie wählt jede `staff_id`, die ein Profil ist, und darf ihre Zeilen auch ändern und löschen. Mit `cycle_access_log.staff_id` auf `no action` wird so jedes Konto unlöschbar: ein anderer Athlet (gegen Regel 2), ein leeres oder falsch angelegtes Betreuerkonto (gegen HGs Satz), der Admin. Lösen kann es nur die Athletin, indem sie ihre Zeile wieder löscht. Das Protokoll, das Regel 1 bewahren soll, kann sie ebenso löschen oder umschreiben.
    Zwei Folgen auch ohne Missbrauch: `setCycleAccess` schreibt bei jeder Freigabe eine Logzeile (`src/app/training/zyklus/actions.ts:84-89`). Jedes Konto, dem je eine Athletin etwas freigegeben hat, bleibt dann für immer. Regel 5 („Freigaben an die Person gehen mit dem Konto“) läuft damit praktisch leer. Dazu schreibt der Auslöser aus 0133 (`0133_cycle_freigabe_wechsel.sql:101-126`) beim Löschen eines Betreuers mit `staff_teams`-Zeile `auto_revoke`-Zeilen mit `staff_id` = genau diesem Konto, in derselben Anweisung. Vermutung, ungeprüft: Schon heute scheitert so das Löschen eines Betreuers, der noch eine Freigabe hat. Die eingefügte Zeile verweist auf das gerade gelöschte Profil. Dabei ist laut HGs Abfrage vom 27.12. 0133 in der echten Datenbank noch nicht eingespielt.
    Trigger: Athletin A ruft `insert into cycle_access_log (player_id, staff_id, category, action) values (A, B, 'detail', 'grant')` direkt über PostgREST auf. B ist ein anderer Athlet oder ein leeres Konto. Danach liefert `deleteUser(B)` 500.
    Fix (Plan, Storage 1): In 0167 die Policy `for all` ersetzen. Lesen bleibt `player_id = auth.uid()`. Einfügen nur mit `player_id = auth.uid() and action in ('grant','revoke')` und einer `staff_id` mit Betreuerrolle (oder für `grant`: die Freigabe besteht). Dazu `revoke update, delete on public.cycle_access_log from authenticated`. Alternativ: `cycle_access_log.staff_id` aus der Liste nehmen; das entscheidet HG. Die Probe bekommt den Angriff „Athletin schreibt Logzeile auf fremdes Konto → abgelehnt“. Regel 5 und das Kriterium „leeres Konto“ nennen ausdrücklich, dass jede je erteilte Freigabe das Konto hält.
    Owner: storage · Class: a — nach Auslieferung des Plans erreicht jede angemeldete Athletin es über PostgREST, ohne die App · In diff: yes (Plan, Storage 1)

  - F2 · Plan, Regel 2 und Storage 2. Belegstellen: `0094_physio_appointments.sql:106-117`, `0141_zyklus_zustaendig.sql:87-89`.
    Problem: Die Begründung „`no action`, nicht `restrict`: Athletenzeilen gehen über `player_id` mit, auch wenn dieselbe Anweisung den Autor berührt“ trägt nicht.
    Aus dem Gedächtnis, nicht in der PostgreSQL-Quelle gelesen (also „zitiert nach Erinnerung“, ungeprüft): Laut Postgres-Doku unterscheiden sich `NO ACTION` und `RESTRICT` im Wesentlichen nur darin, dass `NO ACTION` sich aufschieben lässt. Ohne `deferrable` laufen beide als AFTER-ROW-Auslöser auf `profiles`. Sie feuern in der Namensfolge `RI_ConstraintTrigger_a_<oid>`, als Zeichenkette verglichen, gemischt mit den Kaskaden-Auslösern der `player_id`-Schlüssel. 0167 legt die sieben Schlüssel neu an, also mit neuen OIDs. Ob die Prüfung vor oder nach der Kaskade über `player_id` läuft, hängt dann an der Stellenzahl der OIDs. „…_a_100523“ sortiert vor „…_a_29871“.
    Betroffen ist ein Athlet, der selbst Akteur oder Autor ist. Die Insert-Policy `akte_access_log` (0141:87-89) erlaubt einer Athletin die Zeile `actor_id = player_id = sie selbst`, weil `can_view_player` die eigene Person einschließt. Dasselbe gilt für ein Konto mit `staff_teams`-Zeile und Rolle player über `can_coach_player` bei `injury_notes`. Feuert die Prüfung zuerst, wird das Löschen dieses Athleten abgelehnt. Das Muster gibt es heute schon: `physio_appointments.booked_by` (0094:117, ohne Löschregel) steht hinter `player_id` (0094:108) in derselben Tabelle und bekam damals die höhere OID. Dass das Löschen bisher klappt, belegt also nur die alte Reihenfolge.
    Eine lokale grüne Probe sagt nichts über die echte Datenbank, deren OID-Zähler ein anderer ist.
    Trigger: Athlet mit eigener Zeile in `akte_access_log` löschen, in einer Datenbank, in der der neue Auslöser vor dem `player_id`-Kaskadenauslöser sortiert.
    Fix: Die sieben Schlüssel als `deferrable initially deferred` anlegen. Dann wird erst beim Commit geprüft, nach allen Kaskaden, unabhängig von der Reihenfolge. Alternativ prüft 0167 im Katalog die Namensfolge je Tabelle und bricht ab, wenn sie falsch steht. Storage 2 prüft in **beiden** Reihenfolgen: In einer zurückgerollten Probe nach 0167 den `player_id`-Schlüssel der Tabelle neu anlegen, damit er hinter den neuen sortiert. Regel 2 bekommt die richtige Begründung.
    Owner: storage · Class: a — nach Auslieferung reachable: Ein Athletenkonto lässt sich nicht mehr löschen. Die Reihenfolge ist Vermutung und wird durch die Probe in beiden Reihenfolgen bestätigt oder widerlegt · In diff: yes

  - F3 · Plan, Regel 3. Belegstellen: `0078_physio_akte.sql:176,195,237,258`.
    Problem: „Eine unbenutzte eigene Vorlage hält das Konto auch auf“ widerspricht HGs „leere oder falsch angelegte Konten bleiben löschbar“. Ein falsch angelegter Physio, der eine Testvorlage gebaut hat, bleibt für immer. Dazu deckt Regel 3 nur das Löschen des Kontos ab. Die Bögen und Ergebnisse verschwinden genauso, wenn die Vorlage selbst gelöscht wird (F4), weil `anamnesis_records.template_id` (0078:195) und `rehab_test_results.test_def_id` (0078:258) `on delete cascade` sind.
    Trigger: Physio legt eine Vorlage an, nutzt sie nie, Admin löscht das Konto → abgelehnt.
    Fix, kleinste Alternative: `anamnesis_templates.owner_id` und `rehab_test_defs.owner_id` bleiben `cascade`. Statt ihrer kommen die beiden Kindschlüssel `anamnesis_records.template_id` und `rehab_test_results.test_def_id` auf `no action`, besser `deferrable initially deferred` wie in F2. Dann geht eine unbenutzte Vorlage mit dem Konto. Eine benutzte hält über die Kette das Konto und lässt sich auch einzeln nicht mehr löschen, weder vom Eigentümer noch vom Admin. Das ist sichtbar: `deleteAnamnesisTemplate` und `deleteTestDef` (`src/app/akte/actions.ts:527-588`) melden dann eine Ablehnung, und die Rückfrage in `AnamnesisTemplateBuilder.tsx:131` („Bereits ausgefüllte Bögen dieser Vorlage werden mit entfernt.“) wird falsch. Ob Vorlagen mit Bögen unlöschbar werden, entscheidet HG.
    Owner: storage (Schlüssel), frontend und backend (Meldung, Rückfrage) · Class: b — „Ablehnen, dafür deaktivieren“ baut auf dieser Regel auf; heute nicht erreichbar, erst mit 0167 · In diff: yes

  - F4 · `src/components/akte/TestDefsManager.tsx:97`, `src/app/akte/actions.ts:576-588`, `0078_physio_akte.sql:258` (outside the list)
    Problem: Ein Physio löscht eine eigene Testdefinition. Die Rückfrage lautet nur „„X“ löschen?“. Alle `rehab_test_results` aus Athletenakten mit diesem Test verschwinden per Kaskade, ohne Hinweis. 0166 hat `DELETE` auf Aktentabellen entzogen, aber die Kaskade läuft mit den Rechten des Tabelleneigentümers. Bei Anamnesevorlagen warnt die Rückfrage wenigstens. Das ist ein zweiter Weg zum Verlust, den das Overall goal („was dokumentiert ist, verschwindet nicht“) meint, und der Plan nennt ihn nicht.
    Trigger: Physio löscht auf /physio/tests einen eigenen Test, zu dem es Ergebnisse gibt.
    Fix: über F3 einfalten (Kindschlüssel `no action`), sonst ein eigener Befund-Bead.
    Owner: storage · Class: a — ein Physio erreicht es heute: Testergebnisse in Athletenakten gehen ohne Hinweis verloren · In diff: no

  - F5 · Plan, Regel 4, Backend 1. Belegstelle: `src/lib/staff/loeschen.ts:69-75, 368-374`.
    Problem: Der Satz „Es hat Einträge … hinterlassen“ soll nur stehen, „wo die Datenbank wegen vorhandener Einträge abgelehnt hat“. Der Code erkennt das allein am Status 500 (`ursacheVon`). GoTrue meldet 500 aber für jeden Datenbankfehler beim Löschen: Zeitgrenze der Anweisung, Deadlock, und die Auslöser-Einfügung aus F1. Heute steht deshalb „Vermutlich …“. Der neue Satz streicht das „vermutlich“ und behauptet einen Befund, den die Antwort nicht hergibt (Satz 2/3).
    Trigger: deleteUser scheitert aus einem anderen Datenbankgrund mit 500 → der Admin liest „hat Einträge hinterlassen“.
    Fix: Nach einer 500 nachmessen. Eine `security definer`-Funktion, nur für Admin und Dienstzugang, liest die haltenden Schlüssel aus dem Katalog (`pg_constraint` auf `profiles` mit `confdeltype in ('a','r')`), zählt je Tabelle die Zeilen und liefert Tabellennamen. Der feste Satz kommt nur bei mehr als 0, sonst der neutrale. Die Spaltenliste entsteht so nicht ein zweites Mal (Satz 1). Kleinste Alternative: das „vermutlich“ behalten.
    Owner: backend (und storage für die Funktion) · Class: h — irreführender Satz, keine Daten betroffen · In diff: yes

  - F6 · Plan, Acceptance criterion 4 „Athlet, Mannschaft und Verein löschen verhalten sich wie vorher“, auch Regel 2. Belegstellen: `src/app/admin/players/actions.ts:268-270, 315-337`, `src/app/hub/actions.ts:806-825`.
    Problem: Das Kriterium verbietet die richtige Antwort. `updatePlayer` erlaubt jeden Rollenwechsel (Physio mit Notizen → player). Ein Konto mit Rolle player und `staff_teams`-Zeile kann über `can_coach_player` Notizen in fremden Akten schreiben (`injury_notes_insert`, 0166:404). Hinzu kommen F1 und F2. Solche „Athleten“ sollen nach Regel 1 gerade nicht mehr löschbar sein. `deleteTeam` mit Spielern lässt die Mannschaft dann stehen (`loeschen.ts:232-255`). In der echten Datenbank hat `staff_teams` laut HGs Abfrage vom 28.12. keine Zeilen mit Rolle player oder trainer. Ob es Konten mit gewechselter Rolle gibt, ist Vermutung und nicht geprüft. Klären würde es eine Abfrage: `select p.role, count(*) from public.profiles p where p.role = 'player' and (exists (select 1 from public.injury_notes n where n.author_id = p.id) or exists (select 1 from public.akte_access_log l where l.actor_id = p.id and l.player_id <> p.id) or exists (select 1 from public.physio_appointments a where a.physio_id = p.id) or exists (select 1 from public.anamnesis_templates t where t.owner_id = p.id) or exists (select 1 from public.rehab_test_defs d where d.owner_id = p.id) or exists (select 1 from public.vbg_export_log v where v.actor_id = p.id) or exists (select 1 from public.cycle_access_log c where c.staff_id = p.id)) group by p.role;`
    Trigger: Admin wechselt einen Physio mit Notiz auf player und löscht später die Mannschaft samt Spielern.
    Fix: Kriterium und Regel 2 neu fassen: „Ein Athlet ohne Einträge als Autor oder Akteur in fremden Akten wird wie vorher gelöscht; einer mit solchen Einträgen wird abgelehnt wie ein Betreuer.“ Mannschaft und Verein ohne Kontolöschung bleiben wie vorher. Die obige Zählabfrage geht an HG (Storage 3).
    Owner: lead (Plan) · Class: h — Kriterium, kein Defekt im Code · In diff: yes

  - F7 · Plan, Storage 4 und Acceptance criterion 5 („eine neue kaskadierende Betreuerspalte macht einen Test rot“)
    Problem: Ob eine Spalte zu einem Betreuer gehört, sieht kein Test am Namen. Eine Sperrliste nach Namen (`author`, `actor`, `owner`) übersieht `therapist_id`. Ein Test, der die Migrationen liest, muss außerdem den **Endzustand** bilden. 0078:89 bleibt als Text `on delete cascade` stehen, bis 0167 den Schlüssel ändert. Liest der Test zeilenweise, wird er nie grün, oder der Schreiber trägt eine Ausnahme ein, und der Test hat keine Zähne mehr. Dazu kommen die Formen, die mein Zählskript nur teilweise sieht: inline `references`, `alter table … add constraint … foreign key` (wie 0029:12-19) und `references` über mehrere Zeilen.
    Trigger: Eine neue Migration legt `x_id uuid references public.profiles (id) on delete cascade` an, oder sie macht einen der sieben über `drop/add constraint` wieder zu `cascade`.
    Fix: Eine Erlaubnisliste **jeder** (Tabelle, Spalte) auf `profiles` mit `cascade` oder `set null`, den heutigen Stand aus dem Katalog. Jeder Schlüssel, der nicht darin steht, wird rot. Endzustand über alle Migrationen, alle drei Schreibweisen. Selbsttest mit kaputter und heiler Fassung, darunter eine neue Spalte unter fremdem Namen und das Zurückdrehen eines der sieben per `alter table`. Dazu dieselbe Liste als Katalogprüfung gegen die lokale Datenbank.
    Owner: storage · Class: h — Stärke einer Kontrolle · In diff: yes

  - F8 · Plan, Regel 1 und Acceptance criterion 1 („auf keinem Weg“, „kein Weg der App oder von Supabase“). Belegstelle: `0006_trainer_permissions.sql:69-71`.
    Problem: „Auf keinem Weg“ lässt sich nicht messen. Die Wege sind:
    - GoTrue `deleteUser` über `deleteAccount` (`admin/players/actions.ts:212`), `deleteTeam` (`admin/teams/actions.ts:248`), `deletePlayerAsAT` (`hub/actions.ts:821`) und die Rücknahme beim Anlegen (`hub/actions.ts:625`);
    - PostgREST `DELETE` auf `profiles` als strikter Admin (`profiles_delete`, 0006:70-71);
    - `delete from auth.users` im SQL-Editor oder in Studio.
    `postgres` kommt mit `session_replication_role = replica` oder `drop constraint` an jedem Schlüssel vorbei. „Kein Weg von Supabase“ ist darum zu weit gefasst.
    Fix: Im Kriterium die Wege aufzählen, die Probe misst jeden einzeln. Regel 1 auf „kein Weg der App, des Anmeldedienstes und kein Löschen in Studio ohne Änderung am Schema“ eingrenzen.
    Owner: lead · Class: h · In diff: yes

  - F9 · Plan, Sequencing und Storage 5 (Reihenfolge zum Code offen). Belegstellen: `src/lib/staff/loeschen.ts:247, 368-374`, `src/app/hub/actions.ts:625, 821-822`, `0166_akte_nur_was_die_app_anbietet.sql:945-946`.
    Problem: Die Reihenfolge ist nicht festgelegt.
    Gelesen, was der alte Code mit der neuen Ablehnung tut:
    - `deleteAccount` meldet „Konto „X“ nicht gelöscht. Vermutlich hat es eigene Einträge …“;
    - `deleteTeam` listet die Konten unter „vermutlich eigene Einträge“;
    - `deletePlayerAsAT` meldet roh „Fehler: <GoTrue-Text>“;
    - die Rücknahme beim Anlegen eines Physios ist nicht betroffen: Das neue Konto hat noch keine Zeile in den sieben Tabellen, nur Profil und `staff_teams`.
    Migration zuerst ist also sicher. Code zuerst wäre falsch: Die neue Rückfrage („ein Konto mit Einträgen wird nicht gelöscht“) stimmt erst nach 0167. Zu 0166 gibt es keinen Konflikt. Deren Selbstprüfungen zählen nur Auslöser mit `not tgisinternal`, Fremdschlüssel-Auslöser sind intern.
    Fix: Im Plan und im Fahrplan „Migration vor dem Code (oder gleichzeitig), nie Rückfrage vor Migration“ festschreiben. Ebenso: 0167 hängt nicht an 0133, 0155, 0160 oder 0164–0166. Die Policy-Änderung aus F1 hängt an 0086.
    Owner: storage, lead · Class: h · In diff: yes

  - F10 · `src/app/hub/actions.ts:821-822`
    Problem: `deletePlayerAsAT` gibt bei der neuen Ablehnung nur „Fehler: Database error …“ aus, ohne Grund und ohne Ausweg. Backend 2 sagt nur „mitprüfen“.
    Fix: über `kontoLoeschen` laufen lassen (dieselbe Regel, derselbe Satz) oder den Satz aus Regel 4 übernehmen. Im Plan als Schritt benennen.
    Owner: backend · Class: h · In diff: yes

  - F11 · Plan, Regel 5 und Storage 1 (Einordnung). Belegstellen: `0094_physio_appointments.sql:20,63`, `0077_physio_foundation.sql:16`, `0112_report_foundation.sql:148,203`, `0152_gps_einheiten.sql:121`.
    Problem: Regel 5 nennt nicht alles, was mit dem Konto geht: `physio_availability_rules.physio_id`, `physio_availability_exceptions.physio_id`, `consent_records.profile_id` (die eigene Einwilligung des Betreuers). Andere Spalten setzen den Autor auf null, nehmen also die Zuordnung mit, nicht die Zeile: `report_notes.updated_by` (Notiz zu einem Athleten), `report_snapshots.created_by`, `monitoring_config.gps_einstellung_geaendert_von`. Für das Goal zählt „wer hat das über den Athleten geschrieben“.
    Fix: In der Einordnungstabelle (Storage 1) nennen. Ob `report_notes.updated_by` ebenfalls hält, entscheidet HG.
    Owner: storage, lead · Class: h · In diff: yes

  - F12 · `../athlenergy-records/hg/reporting/evidence/ath-j84/` (2 Dateien, nur SQL)
    Problem: Der Context sagt „gemessen (1 → 0)“, im Ordner liegen aber nur die Abfragen, keine Ausgabe (Konvention D: Das Belegstück muss im Zustand bleiben, in dem es seine Arbeit tat). Dazu zählt B-06 in `docs/befunde.md:45` „26 Autor-Fremdschlüssel ohne Löschregel“. In den Migrationen finde ich 23 Spalten auf `profiles` ohne Löschregel (Liste unten, aus der Ausgabe von `fk.mjs` von Hand ausgezählt).
    Fix: Die Ausgabe der beiden Läufe mit ablegen. Storage 1 klärt die Zahl am Katalog.
    Owner: lead, storage · Class: h · In diff: no

  - F13 · `src/lib/auth.ts:38-41`, `supabase/config.toml:169`, Hilfsfunktionen der RLS (outside the list; laut Plan nur feststellen)
    Problem: Ein deaktiviertes Konto ist in der App sofort gesperrt: `requireUser` leitet bei `active === false` um. An der App vorbei bleibt sein Zugangstoken gültig, bis es abläuft, lokal `jwt_expiry = 3600` Sekunden; den Wert der echten Datenbank habe ich nicht geprüft. Keine Policy und keine Hilfsfunktion fragt `profiles.active` ab (grep über alle Migrationen: `active` steht nur in Inserts, Indizes und fremden Spalten). Ein deaktivierter Physio liest also mit dem Token aus seinem Cookie über PostgREST weiter Akten, die ihm RLS zeigt, bis das Token abläuft. Ob GoTrue das Erneuern eines gesperrten Kontos verweigert, habe ich nicht in der Quelle gelesen. Der Kommentar in `auth.ts` nennt den Penetrationstest vom 02.12.2026. B-108 (`docs/befunde.md:145`) ist ein verwandter Einzelfall.
    Trigger: Admin deaktiviert einen Physio. Der liest innerhalb der restlichen Gültigkeit seines Tokens `injury_notes` direkt über die REST-Schnittstelle.
    Fix: eigener Befund-Bead. Möglichkeiten: beim Deaktivieren die Sitzungen des Kontos beenden (Sitzungen in `auth` löschen, über eine Funktion nur für den Dienstzugang); eine kurze `jwt_expiry`; oder `active` in den zentralen Hilfsfunktionen (`lesbare_spieler`, `can_treat_player`, …) prüfen. Was davon, entscheidet HG.
    Owner: storage · Class: a — erreichbar heute: Gesundheitsdaten nach dem Deaktivieren bis zum Ablauf des Tokens · In diff: no

  - F14 · `0006_trainer_permissions.sql:69-71` (outside the list)
    Problem: „Halb gelöscht“ gibt es heute schon auf einem zweiten Weg. Der strikte Admin darf eine `profiles`-Zeile über PostgREST löschen. Der Nutzer in `auth.users` bleibt dann ohne Profil. 0167 sperrt das nur für Konten, die Einträge haben. Die App nutzt diesen Weg nicht (grep: kein `.from("profiles").delete`).
    Fix: eigener h-Eintrag, etwa `profiles_delete` streichen.
    Owner: storage · Class: h — App erreicht es nicht · In diff: no

  - F15 · `0141_zyklus_zustaendig.sql:87-89`, `0091_vbg_consent.sql:80-81` (ohne 0160)
    Problem: Eine Athletin kann eine eigene Zeile in `akte_access_log` (Akteur = sie, Spieler = sie oder ein Freund) einfügen. Nach 0167 hält sie damit ihr eigenes Konto fest. Dasselbe gilt für `vbg_export_log`, wo 0160 noch fehlt. Das trifft nur die Person selbst und hängt an F2.
    Fix: in der Probe nennen. Die Insert-Policy von `akte_access_log` auf Betreuerrollen eingrenzen, als h-Eintrag.
    Owner: storage · Class: h · In diff: no

Class closed: n/a

Evidence:
- **Liste der Schlüssel:** Mit einem eigenen Leseskript (`/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-j84-plan/critical/fk.mjs`) jede Zeile `references (public.)?profiles|auth.users` in `supabase/migrations/*.sql` mit Tabelle, Spalte und Löschregel gelistet. Ergebnis: 80 Verweise, davon 1 auf `auth.users` (`profiles.id`, 0001:14, `on delete cascade`). Dazu `foreign key|add constraint|drop constraint|on delete` gesucht: Keine spätere Migration ändert einen Schlüssel auf `profiles`; 0029 ändert nur Schlüssel auf `exercises`.
  - Betreuerseitig mit `cascade` und Athletenbezug sind genau die sieben aus dem Plan: `injury_notes.author_id` 0078:89, `akte_access_log.actor_id` 0077:36, `cycle_access_log.staff_id` 0086:38, `vbg_export_log.actor_id` 0091:65, `physio_appointments.physio_id` 0094:106, `anamnesis_templates.owner_id` 0078:176, `rehab_test_defs.owner_id` 0078:237.
  - Betreuerseitig mit `cascade`, ohne Athletenbezug: `staff_teams` 0015:13, `staff_clubs` 0033:11, `hub_notes` 0035:10, `hub_events` 0036:10, `cycle_access_grants.staff_id` 0086:16, `physio_availability_rules` 0094:20, `physio_availability_exceptions` 0094:63, `consent_records.profile_id` 0077:16.
  - Mit `set null`: `templates.owner_id` 0042:8, `report_notes.updated_by` 0112:148, `report_snapshots.created_by` 0112:203, `monitoring_config.gps_einstellung_geaendert_von` 0152:121.
  - Ohne Löschregel (23): `topup_runs.completed_by`; `injuries`, `physio_sessions`, `injury_phases`, `injury_history`, `rehab_test_results`, `rehab_plan_items`, `physio_recommendations`, `injury_todos`, `rehab_goals`, `load_entries`, `vbg_consents`, `vbg_consent_texts`, `training_blocks` und `match_days`, jeweils `.created_by`; `injury_notes.read_by`; `anamnesis_records.filled_by`; `tracker_uploads.uploaded_by`; `vbg_controller_settings.updated_by`; `physio_appointments.booked_by` und `.cancelled_by`; `tracker_name_map.confirmed_by`; `tracker_profiles.confirmed_by`.
  - Mittelbare Ketten: `anamnesis_records.template_id` 0078:195 `cascade`, `rehab_test_results.test_def_id` 0078:258 `cascade`, `rehab_goals.test_def_id` 0080:51 `set null`. `injury_notes.injury_id` hängt an Verletzungen, nicht am Betreuer.
- **Andere Wege, die dieselben Zeilen löschen:**
  - kein `delete from profiles` oder `auth.users` in Migrationen oder Skripten;
  - pg_cron (0159) leert nur Nachweisspalten der VBG-Einwilligung;
  - Löschen eines Vereins oder einer Mannschaft löscht keine Profile (`loeschen.ts:272-301`). Mannschaft samt Spielern geht über GoTrue je Konto (`loeschen.ts:185-198`);
  - Auslöser 0133 auf `staff_teams` und `profiles` schreibt Logzeilen (F1);
  - Vorlage oder Test löschen (F3, F4);
  - `profiles_delete` für den Admin (F14).
- **Regel 2:** Ob das Profil mit Kaskade an `auth.users` hängt: ja, 0001:14. Eine Ablehnung in der Kaskade bricht also die ganze Anweisung `delete from auth.users` ab. Ob GoTrue Sitzungen, Identitäten und Prüfeintrag in derselben Transaktion zurückrollt, habe ich nicht gelesen (siehe Not checked). Zur Reihenfolge F2; Vergleichsfall `booked_by` 0094:108/117.
- **Gelesene Policies:** `cycle_access_log` 0086:46-49; `cycle_access_grants` 0086:24-32; `akte_access_log_insert` 0141:87-89; `vbg_export_log` 0091:79-84 und 0160:266-282; `physio_appt_insert` 0139:101-111 (eine Athletin bucht nur bei einem Physio, der in ihrer Mannschaft Zeiten anbietet, also kein Missbrauch wie in F1); `injury_notes_insert` 0166:404; Vorlagen 0166:721-736 und 0078:186-187, 249-250.
- **Gelesener Code:**
  - `src/lib/staff/loeschen.ts` ganz;
  - `src/app/admin/players/actions.ts:193-391` (`deleteAccount`, `updatePlayer` Rollenwechsel, `toggleActive`);
  - `src/app/hub/actions.ts:589-635` (Rücknahme beim Anlegen) und `:806-825`;
  - `src/lib/staff/aktivSchalten.ts`, `src/lib/auth.ts`, `src/lib/akteProtokoll.ts`;
  - `src/app/training/zyklus/actions.ts:33-95`;
  - `src/app/akte/actions.ts:492-588`;
  - Rückfragen in `PlayersManager.tsx:877-878`, `KadersettingManager.tsx:240-241`, `TeamsManager.tsx:218-225`, `AnamnesisTemplateBuilder.tsx:131`, `TestDefsManager.tsx:97`.
- **Mutation:** keine gelaufen. Es gibt noch keine Kontrolle, die man mutieren könnte (Plan), und der Auftrag verbietet Datenbank- und Testläufe. Die Mutationen, die die Probe aus Storage 4 bestehen muss, stehen in F2 (vertauschte Reihenfolge) und F7 (neue Spalte unter fremdem Namen, Zurückdrehen per `alter table`). Projekt unberührt: Ich habe nur in meinem Scratch-Ordner geschrieben.

Not checked:
- GoTrue `deleteUser`: ob Sitzungen, Identitäten und Prüfeintrag in derselben Transaktion zurückrollen, und welcher Status und Text bei einer FK-Ablehnung kommt. Quelle nicht gelesen; das soll Backend 2 messen.
- PostgreSQL-Quelle zur Reihenfolge der RI-Auslöser und zur Gleichzeitigkeit von `NO ACTION` und `RESTRICT` (F2): aus dem Gedächtnis, nicht in Quelle oder Doku gelesen. Kein Webzugriff ohne Hilfsagent, und der Auftrag schließt Hilfsagenten aus.
- Ob GoTrue das Erneuern eines Tokens für ein gesperrtes Konto verweigert (F13).
- Die echte Datenbank: Alle Aussagen über ihren Inhalt sind Vermutung. Die Abfrage für F6 steht oben.
- Keine Tests, keine Proben, kein `tsc`, kein Start der App (Auftrag).
- Statistik und Ladezeit: nicht berührt.
- Wortlaut der neuen Rückfrage (Frontend 1): nur, dass die heutige Rückfrage behauptet, alle Daten gingen verloren (`PlayersManager.tsx:878`).
- `docs/fehlerarchiv.md` habe ich nicht neu gelesen; die Familien aus dem Profil sind angewandt: halb umgestellt (F1, F10), Kontrolle ohne Zähne (F7), Behauptung statt Rechnung (F5, F12), richtiger Einwand mit bequemer Folgerung (F3).
- Beads: `bd show ath-j84` und `bd search "deaktiv"` liefen jeweils über 120 Sekunden ohne Ausgabe und wurden von mir gestoppt. Ob es zu F13 schon einen Befund-Bead gibt, ist deshalb offen.

Blocked tool calls: keine Ablehnung durch eine Sperre oder Regel. `bd search "deaktiv" --limit 20` und `bd show ath-j84` → Zeitgrenze von 120 Sekunden, in den Hintergrund verschoben, ohne Ausgabe → von mir gestoppt (TaskStop), nicht wiederholt; stattdessen `docs/befunde.md` gelesen.

Zurückgelassen: `/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-j84-plan/critical/fk.mjs` (mein Zählskript) und dieser Bericht, beide im Scratch-Ordner.
