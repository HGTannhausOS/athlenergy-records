-- critical ath-pz7.14 r1: Regelvergleich mit anderem search_path der Sitzung, zurueckgerollt
begin;
show search_path;
set local search_path = pg_catalog;
set local lock_timeout = '5s';
lock table public.training_sessions, public.training_logs, public.wellness_entries, public.hrv_entries,
  public.daily_loads, public.cmj_tests, public.submax_hr_tests, public.diagnostics, public.load_entries
  in access exclusive mode;

-- ---------- 4. Regelvergleich, dann die Regeln ----------
do $regeln$
declare
  tabellen text[] := array['training_sessions', 'training_logs', 'wellness_entries', 'hrv_entries', 'daily_loads',
                           'cmj_tests', 'submax_hr_tests', 'diagnostics', 'load_entries'];
  -- Je Regel: Tabelle|Name|Befehl|permissive|Rollen|using|with check, wie pg_policies sie zeigt.
  soll_vorher text[] := array[
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'cmj_tests|cmj_write|ALL|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'daily_loads|daily_loads_write|ALL|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'diagnostics|diagnostics_select|SELECT|PERMISSIVE|{public}|(can_view_player(player_id) OR are_friends(player_id, auth.uid()))|',
    'diagnostics|diagnostics_write|ALL|PERMISSIVE|{public}|can_manage_player(player_id)|can_manage_player(player_id)',
    'hrv_entries|hrv_delete|DELETE|PERMISSIVE|{public}|(player_id = auth.uid())|',
    'hrv_entries|hrv_insert|INSERT|PERMISSIVE|{public}||(player_id = auth.uid())',
    'hrv_entries|hrv_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'hrv_entries|hrv_update|UPDATE|PERMISSIVE|{public}|(player_id = auth.uid())|(player_id = auth.uid())',
    'load_entries|load_entries_select|SELECT|PERMISSIVE|{public}|can_coach_player(player_id)|',
    'load_entries|load_entries_write|ALL|PERMISSIVE|{public}|can_manage_player(player_id)|can_manage_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'submax_hr_tests|submax_write|ALL|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'training_logs|logs_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_logs|logs_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_logs|logs_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'training_logs|logs_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_sessions|sessions_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_sessions|sessions_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_sessions|sessions_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'training_sessions|sessions_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'wellness_entries|wellness_delete|DELETE|PERMISSIVE|{public}|(player_id = auth.uid())|',
    'wellness_entries|wellness_insert|INSERT|PERMISSIVE|{public}||(player_id = auth.uid())',
    'wellness_entries|wellness_select|SELECT|PERMISSIVE|{public}|can_view_player(player_id)|',
    'wellness_entries|wellness_update|UPDATE|PERMISSIVE|{public}|(player_id = auth.uid())|(player_id = auth.uid())'
  ];
  soll_nachher text[] := array[
    'cmj_tests|cmj_delete|DELETE|PERMISSIVE|{public}|can_coach_player(player_id)|',
    'cmj_tests|cmj_insert|INSERT|PERMISSIVE|{public}||can_coach_player(player_id)',
    'cmj_tests|cmj_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'cmj_tests|cmj_update|UPDATE|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'daily_loads|daily_loads_delete|DELETE|PERMISSIVE|{public}|can_coach_player(player_id)|',
    'daily_loads|daily_loads_insert|INSERT|PERMISSIVE|{public}||can_coach_player(player_id)',
    'daily_loads|daily_loads_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'daily_loads|daily_loads_update|UPDATE|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'diagnostics|diagnostics_delete|DELETE|PERMISSIVE|{public}|can_manage_player(player_id)|',
    'diagnostics|diagnostics_insert|INSERT|PERMISSIVE|{public}||can_manage_player(player_id)',
    'diagnostics|diagnostics_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler_kraft() AS lesbare_spieler_kraft)))|',
    'diagnostics|diagnostics_update|UPDATE|PERMISSIVE|{public}|can_manage_player(player_id)|can_manage_player(player_id)',
    'hrv_entries|hrv_delete|DELETE|PERMISSIVE|{public}|(player_id = auth.uid())|',
    'hrv_entries|hrv_insert|INSERT|PERMISSIVE|{public}||(player_id = auth.uid())',
    'hrv_entries|hrv_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'hrv_entries|hrv_update|UPDATE|PERMISSIVE|{public}|(player_id = auth.uid())|(player_id = auth.uid())',
    'load_entries|load_entries_delete|DELETE|PERMISSIVE|{public}|can_manage_player(player_id)|',
    'load_entries|load_entries_insert|INSERT|PERMISSIVE|{public}||can_manage_player(player_id)',
    'load_entries|load_entries_select|SELECT|PERMISSIVE|{public}|(player_id IN ( SELECT betreute_spieler() AS betreute_spieler))|',
    'load_entries|load_entries_update|UPDATE|PERMISSIVE|{public}|can_manage_player(player_id)|can_manage_player(player_id)',
    'submax_hr_tests|submax_delete|DELETE|PERMISSIVE|{public}|can_coach_player(player_id)|',
    'submax_hr_tests|submax_insert|INSERT|PERMISSIVE|{public}||can_coach_player(player_id)',
    'submax_hr_tests|submax_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'submax_hr_tests|submax_update|UPDATE|PERMISSIVE|{public}|can_coach_player(player_id)|can_coach_player(player_id)',
    'training_logs|logs_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_logs|logs_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_logs|logs_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'training_logs|logs_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_sessions|sessions_delete|DELETE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|',
    'training_sessions|sessions_insert|INSERT|PERMISSIVE|{public}||((player_id = auth.uid()) OR can_manage_player(player_id))',
    'training_sessions|sessions_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'training_sessions|sessions_update|UPDATE|PERMISSIVE|{public}|((player_id = auth.uid()) OR can_manage_player(player_id))|((player_id = auth.uid()) OR can_manage_player(player_id))',
    'wellness_entries|wellness_delete|DELETE|PERMISSIVE|{public}|(player_id = auth.uid())|',
    'wellness_entries|wellness_insert|INSERT|PERMISSIVE|{public}||(player_id = auth.uid())',
    'wellness_entries|wellness_select|SELECT|PERMISSIVE|{public}|((player_id = ( SELECT auth.uid() AS uid)) OR (player_id IN ( SELECT lesbare_spieler() AS lesbare_spieler)))|',
    'wellness_entries|wellness_update|UPDATE|PERMISSIVE|{public}|(player_id = auth.uid())|(player_id = auth.uid())'
  ];
  tab text;
  ist text[];
  sv text[];
  sn text[];
  stand_je text[] := '{}';
  meldung text := '';
begin
  foreach tab in array tabellen loop
    ist := array(
      select tablename || '|' || policyname || '|' || cmd || '|' || permissive || '|' || roles::text || '|'
             || coalesce(qual, '') || '|' || coalesce(with_check, '')
      from pg_policies where schemaname = 'public' and tablename = tab);
    sv := array(select x from unnest(soll_vorher) x where split_part(x, '|', 1) = tab);
    sn := array(select x from unnest(soll_nachher) x where split_part(x, '|', 1) = tab);
    if ist @> sv and sv @> ist then
      stand_je := stand_je || ('vorher:' || tab);
    elsif ist @> sn and sn @> ist then
      stand_je := stand_je || ('nachher:' || tab);
    else
      meldung := meldung || format(E'\n  %s: unerwartet %s; fehlt gegenueber vorher %s; fehlt gegenueber nachher %s',
        tab,
        coalesce((select string_agg(x, ' ; ') from unnest(ist) x where x <> all(sv) and x <> all(sn)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sv) x where x <> all(ist)), '-'),
        coalesce((select string_agg(split_part(x, '|', 2), ', ') from unnest(sn) x where x <> all(ist)), '-'));
    end if;
  end loop;

  if meldung <> '' then
    raise exception '0153 abgebrochen: Die Regeln entsprechen weder dem Stand vor noch dem nach 0153. Nichts wurde geaendert.%', meldung;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'nachher:%') = array_length(tabellen, 1) then
    raise notice '0153 ist schon eingespielt: Regeln wie nach 0153, nichts geaendert.';
    return;
  end if;
  if (select count(*) from unnest(stand_je) x where x like 'vorher:%') <> array_length(tabellen, 1) then
    raise exception '0153 abgebrochen: gemischter Stand (%). Nichts wurde geaendert.', array_to_string(stand_je, ', ');
  end if;

  -- ---------- Leseregeln ----------
  drop policy sessions_select on public.training_sessions;
  create policy sessions_select on public.training_sessions for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy logs_select on public.training_logs;
  create policy logs_select on public.training_logs for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy wellness_select on public.wellness_entries;
  create policy wellness_select on public.wellness_entries for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy hrv_select on public.hrv_entries;
  create policy hrv_select on public.hrv_entries for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy daily_loads_select on public.daily_loads;
  create policy daily_loads_select on public.daily_loads for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy cmj_select on public.cmj_tests;
  create policy cmj_select on public.cmj_tests for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy submax_select on public.submax_hr_tests;
  create policy submax_select on public.submax_hr_tests for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler())
  );
  drop policy diagnostics_select on public.diagnostics;
  create policy diagnostics_select on public.diagnostics for select using (
    player_id = (select auth.uid()) or player_id in (select public.lesbare_spieler_kraft())
  );
  -- Ohne „ich selbst“: can_coach_player kennt es nicht (0147: GPS fuer den
  -- Athleten nur ueber den Schalter, nicht ueber diese Tabelle).
  drop policy load_entries_select on public.load_entries;
  create policy load_entries_select on public.load_entries for select using (
    player_id in (select public.betreute_spieler())
  );

  -- ---------- Schreibregeln: nur noch beim Schreiben, Bedingungen woertlich ----------
  drop policy cmj_write on public.cmj_tests;
  create policy cmj_insert on public.cmj_tests for insert with check (public.can_coach_player(player_id));
  create policy cmj_update on public.cmj_tests for update using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
  create policy cmj_delete on public.cmj_tests for delete using (public.can_coach_player(player_id));

  drop policy daily_loads_write on public.daily_loads;
  create policy daily_loads_insert on public.daily_loads for insert with check (public.can_coach_player(player_id));
  create policy daily_loads_update on public.daily_loads for update using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
  create policy daily_loads_delete on public.daily_loads for delete using (public.can_coach_player(player_id));

  drop policy submax_write on public.submax_hr_tests;
  create policy submax_insert on public.submax_hr_tests for insert with check (public.can_coach_player(player_id));
  create policy submax_update on public.submax_hr_tests for update using (public.can_coach_player(player_id)) with check (public.can_coach_player(player_id));
  create policy submax_delete on public.submax_hr_tests for delete using (public.can_coach_player(player_id));

  drop policy diagnostics_write on public.diagnostics;
  create policy diagnostics_insert on public.diagnostics for insert with check (public.can_manage_player(player_id));
  create policy diagnostics_update on public.diagnostics for update using (public.can_manage_player(player_id)) with check (public.can_manage_player(player_id));
  create policy diagnostics_delete on public.diagnostics for delete using (public.can_manage_player(player_id));

  drop policy load_entries_write on public.load_entries;
  create policy load_entries_insert on public.load_entries for insert with check (public.can_manage_player(player_id));
  create policy load_entries_update on public.load_entries for update using (public.can_manage_player(player_id)) with check (public.can_manage_player(player_id));
  create policy load_entries_delete on public.load_entries for delete using (public.can_manage_player(player_id));

  raise notice '0153: Regeln der neun Tabellen umgestellt.';
end
$regeln$;

rollback;
