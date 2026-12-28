-- F2: Was koennen ein Physio (angemeldet; lokal hat kein Trainer eine staff_teams-Zeile, fuer den Link gelten beide gleich) und anon nach dem Stand davor
-- wirklich? Nur in einer zurueckgerollten Probetransaktion. Legt als postgres
-- eine offene Einwilligung fuer einen Athleten der Mannschaft des Trainers an.
select 'SICHERUNG_0155|' || objekt || '|' || coalesce(acl::text, '(null)') from rechte_sicherung.vor_0155
 where art = 'rel' and objekt in ('public.vbg_consents', 'public.vbg_export_log') order by 1;
select 'ACL|' || c.relname || '|' || coalesce(c.relacl::text, '(standard)') from pg_class c
 where c.oid in ('public.vbg_consents'::regclass, 'public.vbg_export_log'::regclass) order by 1;
select set_config('f2.betreuer', st.profile_id::text, true), set_config('f2.spieler', p.id::text, true)
  from staff_teams st join profiles s on s.id = st.profile_id and s.role = 'physio'
  join profiles p on p.team_id = st.team_id and p.role = 'player'
 order by st.profile_id, p.id limit 1;
insert into public.vbg_consents (player_id, scope, status, token, token_expires_at, revoke_token, created_by)
values (current_setting('f2.spieler')::uuid, 'self', 'pending', 'f2probe-link-' || md5(random()::text),
        now() + interval '30 days', 'f2probe-widerruf-' || md5(random()::text), current_setting('f2.betreuer')::uuid);
do $f2$
declare n int;
begin
  perform set_config('request.jwt.claims', json_build_object('sub', current_setting('f2.betreuer'), 'role', 'authenticated')::text, true);
  set local role authenticated;
  begin
    select count(status) into n from public.vbg_consents;
    raise notice 'F2|Physio liest status: % Zeilen', n;
  exception when insufficient_privilege then raise notice 'F2|Physio liest status: permission denied';
  end;
  begin
    select count(token) into n from public.vbg_consents;
    raise notice 'F2|Physio liest token: % Zeilen', n;
  exception when insufficient_privilege then raise notice 'F2|Physio liest token: permission denied';
  end;
  begin
    update public.vbg_consents set status = 'granted';
    get diagnostics n = row_count;
    raise notice 'F2|Physio setzt auf erteilt: % Zeilen', n;
  exception when insufficient_privilege then raise notice 'F2|Physio setzt auf erteilt: permission denied';
  end;
  begin
    truncate public.vbg_export_log;
    raise notice 'F2|Physio leert vbg_export_log: geht';
  exception when insufficient_privilege then raise notice 'F2|Physio leert vbg_export_log: permission denied';
  end;
  reset role;
  perform set_config('request.jwt.claims', '', true);
  set local role anon;
  begin
    select count(token) into n from public.vbg_consents;
    raise notice 'F2|anon liest token: % Zeilen', n;
  exception when insufficient_privilege then raise notice 'F2|anon liest token: permission denied';
  end;
  begin
    truncate public.vbg_export_log;
    raise notice 'F2|anon leert vbg_export_log: geht';
  exception when insufficient_privilege then raise notice 'F2|anon leert vbg_export_log: permission denied';
  end;
  reset role;
end
$f2$;
select 'ROLLE|' || current_user;
