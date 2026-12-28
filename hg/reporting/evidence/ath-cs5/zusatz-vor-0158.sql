-- Rueckweg zu 0158: Planen wieder ueber coaches_team (jeder mit
-- staff_teams-Zeile, also auch der Physio), wie nach 0015/0151.
--   - can_manage_player wie in 0015 (Rumpf woertlich);
--   - die 13 Schreibregeln wieder mit coaches_team (wie in 0020, 0030, 0059,
--     0081, 0096, 0101, 0103, 0112);
--   - setze_tageswerte_einrichtung wie in 0151 (Rumpf woertlich);
--   - can_plan_team entfernt (danach ruft sie niemand mehr).
--
-- SETZT VORAUS: beide Funktionen da, ihr Rumpf der aus 0158 oder schon der
-- alte (zweiter Lauf). Sonst bricht die Datei ohne Aenderung ab. Darum VOR
-- einem Rueckweg 0151: Der entfernt setze_tageswerte_einrichtung, und diese
-- Datei bricht danach ab, bis 0151 wieder eingespielt ist. Code: keiner
-- noetig, die App fragt keine dieser Funktionen nach dem Planungsrecht.
--
-- VERLOREN: nichts, keine Daten. Der Physio (und jede andere Rolle mit
-- staff_teams-Zeile) darf danach wieder ueber die Schnittstelle planen. Rechte
-- der beiden Funktionen bleiben, wie sie sind (CREATE OR REPLACE behaelt die
-- Rechteliste; die Selbstpruefung prueft es). Darf zweimal laufen. 0158 ist
-- danach erneut einspielbar; 0155 muss danach nicht noch einmal laufen.
set local lock_timeout = '5s';

do $pruef$
declare
  rumpf text;
begin
  if to_regprocedure('public.can_manage_player(uuid)') is null
     or to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)') is null then
    raise exception '0158-Rueckweg abgebrochen: can_manage_player oder setze_tageswerte_einrichtung fehlt. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into rumpf from pg_proc
   where oid = to_regprocedure('public.can_manage_player(uuid)');
  if rumpf not in ('fc0fb763b01a64101cdbf84369de513e', '858326d4e8d3c41c45551a8d5ee2b64f') then
    raise exception '0158-Rueckweg abgebrochen: Der Rumpf von can_manage_player (md5 %) ist weder der aus 0158 noch der aus 0015. Nichts wurde geaendert, Ausgabe an Claude.', rumpf;
  end if;
  raise notice '0158-Rueckweg: can_manage_player vorher %', case rumpf when 'fc0fb763b01a64101cdbf84369de513e' then 'wie 0158' else 'schon wie 0015' end;
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into rumpf from pg_proc
   where oid = to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)');
  if rumpf not in ('bc78137658be2c94cef891fb9cc7bddb', '258ff4994630f73f7061eb375d4c2dab') then
    raise exception '0158-Rueckweg abgebrochen: Der Rumpf von setze_tageswerte_einrichtung (md5 %) ist weder der aus 0158 noch der aus 0151. Nichts wurde geaendert, Ausgabe an Claude.', rumpf;
  end if;
  raise notice '0158-Rueckweg: setze_tageswerte_einrichtung vorher %', case rumpf when 'bc78137658be2c94cef891fb9cc7bddb' then 'wie 0158' else 'schon wie 0151' end;

  drop table if exists pg_temp.vor_0158_rueckweg_funktionen;
  create temp table vor_0158_rueckweg_funktionen on commit drop as
  select p.oid, concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                   p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                   p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                   pg_get_function_arguments(p.oid), pg_get_function_result(p.oid)) as merkmale
  from pg_proc p
  where p.oid in (to_regprocedure('public.can_manage_player(uuid)'),
                  to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)'));

  drop table if exists pg_temp.vor_0158_rueckweg_regeln;
  create temp table vor_0158_rueckweg_regeln on commit drop as
  select tablename::text as tabelle, policyname::text as regel, permissive, roles::text as rollen, cmd,
         coalesce(qual, '') as qual, coalesce(with_check, '') as with_check
  from pg_policies where schemaname = 'public';
end
$pruef$;

-- setze_tageswerte_einrichtung wie in 0151 (Rumpf woertlich)
create or replace function public.setze_tageswerte_einrichtung(
  p_team uuid,
  p_spieler_app boolean default null,
  p_rpe_verdeckt boolean default null
) returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_team is null or (p_spieler_app is null and p_rpe_verdeckt is null) then
    raise exception 'Mannschaft und mindestens eine Antwort sind noetig.';
  end if;
  -- Athletiktrainer/Admin ueber staff_teams (wie die Policy), Trainer nur
  -- fuer die eigene Mannschaft aus profiles.team_id.
  if not (
    public.coaches_team(p_team)
    or exists (
      select 1 from public.profiles me
      where me.id = auth.uid()
        and me.role::text = 'trainer'
        and me.team_id = p_team
    )
  ) then
    raise exception 'Keine Berechtigung fuer diese Mannschaft.';
  end if;

  -- Neue Zeile: fehlende Antwort = Spaltenstandard (Kiosk, verdeckt).
  insert into public.monitoring_config (team_id, acwr_player_entry, rpe_verdeckt, updated_at)
  values (p_team, coalesce(p_spieler_app, false), coalesce(p_rpe_verdeckt, true), now())
  on conflict (team_id) do update
    set acwr_player_entry = coalesce(p_spieler_app, monitoring_config.acwr_player_entry),
        rpe_verdeckt      = coalesce(p_rpe_verdeckt, monitoring_config.rpe_verdeckt),
        updated_at        = now();
end;
$$;

-- Nur authenticated, wie 0151 und 0158 (critical ath-cs5 F1).
grant execute on function public.setze_tageswerte_einrichtung(uuid, boolean, boolean) to authenticated;

-- can_manage_player wie in 0015 (Rumpf woertlich)
create or replace function public.can_manage_player(p uuid)
returns boolean language sql security definer set search_path = public stable as $$
  select exists (
    select 1 from public.profiles pl
    where pl.id = p and public.coaches_team(pl.team_id)
  );
$$;

grant execute on function public.can_manage_player(uuid) to authenticated, service_role;

-- Die 13 Schreibregeln wie in ihren Migrationen
alter policy training_blocks_write on public.training_blocks
  using (public.is_strict_admin() or public.coaches_team(team_id))
  with check (public.is_strict_admin() or public.coaches_team(team_id));
alter policy groups_write on public.training_groups
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy gm_write on public.group_members
  using (exists (select 1 from public.training_groups g
                 where g.id = group_members.group_id and public.coaches_team(g.team_id)))
  with check (exists (select 1 from public.training_groups g
                      where g.id = group_members.group_id and public.coaches_team(g.team_id)));
alter policy match_days_write on public.match_days
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy monitoring_config_write on public.monitoring_config
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy report_config_write on public.report_config
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy report_notes_write on public.report_notes
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy report_snapshots_write on public.report_snapshots
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy team_focus_exercises_write on public.team_focus_exercises
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy team_load_config_write on public.team_load_config
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy tracker_name_map_write on public.tracker_name_map
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy tracker_profiles_write on public.tracker_profiles
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));
alter policy tracker_uploads_write on public.tracker_uploads
  using (public.coaches_team(team_id))
  with check (public.coaches_team(team_id));

-- Danach ruft niemand can_plan_team mehr (die Selbstpruefung unten prueft es
-- vor dem Ende der Transaktion; eine Regel, die sie noch ruft, liesse das
-- drop ohnehin scheitern).
drop function if exists public.can_plan_team(uuid);

do $selbst$
declare
  abw text;
  dreizehn constant text[] := array['training_blocks_write', 'groups_write', 'gm_write', 'match_days_write',
    'monitoring_config_write', 'report_config_write', 'report_notes_write', 'report_snapshots_write',
    'team_focus_exercises_write', 'team_load_config_write', 'tracker_name_map_write',
    'tracker_profiles_write', 'tracker_uploads_write'];
begin
  select string_agg(p.oid::regprocedure::text, ', ') into abw
  from pg_temp.vor_0158_rueckweg_funktionen v join pg_proc p on p.oid = v.oid
  where v.merkmale is distinct from concat_ws(' | ', p.proowner::regrole::text, p.prokind::text, p.prolang::text, p.prosecdef::text,
                     p.provolatile::text, p.proisstrict::text, p.proparallel::text, p.proleakproof::text,
                     p.procost::text, p.prorows::text, p.proconfig::text, p.proacl::text,
                     pg_get_function_arguments(p.oid), pg_get_function_result(p.oid));
  if abw is not null then
    raise exception '0158-Rueckweg abgebrochen: Merkmale geaendert: %. Nichts wurde geaendert.', abw;
  end if;
  if (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.can_manage_player(uuid)')) <> '858326d4e8d3c41c45551a8d5ee2b64f'
     or (select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) from pg_proc
      where oid = to_regprocedure('public.setze_tageswerte_einrichtung(uuid, boolean, boolean)')) <> '258ff4994630f73f7061eb375d4c2dab' then
    raise exception '0158-Rueckweg abgebrochen: Ein Rumpf weicht von 0015/0151 ab. Nichts wurde geaendert.';
  end if;
  if to_regprocedure('public.can_plan_team(uuid)') is not null then
    raise exception '0158-Rueckweg abgebrochen: can_plan_team ist noch da. Nichts wurde geaendert.';
  end if;
  select string_agg(format('%s.%s (%s)', x.tabelle, x.regel, x.seite), ', ') into abw
  from (
    (select tabelle, regel, permissive, rollen, cmd,
            case when regel = any (dreizehn) then replace(qual, 'can_plan_team(', 'coaches_team(') else qual end as qual,
            case when regel = any (dreizehn) then replace(with_check, 'can_plan_team(', 'coaches_team(') else with_check end as with_check,
            'erwartet, fehlt' as seite
       from pg_temp.vor_0158_rueckweg_regeln
     except
     select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'erwartet, fehlt'
       from pg_policies where schemaname = 'public')
    union all
    (select tablename::text, policyname::text, permissive, roles::text, cmd, coalesce(qual, ''), coalesce(with_check, ''), 'unerwartet da'
       from pg_policies where schemaname = 'public'
     except
     select tabelle, regel, permissive, rollen, cmd,
            case when regel = any (dreizehn) then replace(qual, 'can_plan_team(', 'coaches_team(') else qual end,
            case when regel = any (dreizehn) then replace(with_check, 'can_plan_team(', 'coaches_team(') else with_check end,
            'unerwartet da'
       from pg_temp.vor_0158_rueckweg_regeln)
  ) x;
  if abw is not null then
    raise exception '0158-Rueckweg abgebrochen: Regeln anders als erwartet: %. Nichts wurde geaendert.', abw;
  end if;
  if exists (select 1 from pg_policies where schemaname = 'public'
             and position('can_plan_team(' in coalesce(qual, '') || coalesce(with_check, '')) > 0) then
    raise exception '0158-Rueckweg abgebrochen: Eine Regel fragt noch can_plan_team. Nichts wurde geaendert.';
  end if;
  raise notice '0158-Rueckweg: Planen wieder ueber coaches_team wie nach 0015/0151; Selbstpruefung ohne Abweichung.';
end
$selbst$;

