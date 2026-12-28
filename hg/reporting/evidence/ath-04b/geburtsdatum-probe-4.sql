-- Durchgang 4 (N1): Wer setzt ein Geburtsdatum ueber die Schnittstelle? Nur in
-- der zurueckgerollten Transaktion von trocken.mjs. Je ein Physio und ein
-- Athletiktrainer mit staff_teams-Zeile und ein Athlet ihrer Mannschaft;
-- set_player_meta als der jeweilige Nutzer, dazu der Athlet selbst.
select set_config('n1.physio', st.profile_id::text, true), set_config('n1.spieler', p.id::text, true)
  from staff_teams st join profiles s on s.id = st.profile_id and s.role = 'physio'
  join profiles p on p.team_id = st.team_id and p.role = 'player'
 order by st.profile_id, p.id limit 1;
select set_config('n1.at', st.profile_id::text, true)
  from staff_teams st join profiles s on s.id = st.profile_id and s.role = 'athletic_trainer'
 where st.team_id = (select team_id from profiles where id = current_setting('n1.spieler')::uuid)
 order by st.profile_id limit 1;
select 'PRUEFT_MIT|' || case when prosrc like '%can_enter_player%' then 'can_enter_player'
                              when prosrc like '%can_coach_player%' then 'can_coach_player' else '?' end
  from pg_proc where oid = 'public.set_player_meta(uuid, date, boolean, integer, boolean)'::regprocedure;
do $n1$
declare a text; vorher date; nachher date;
begin
  select birthdate into vorher from public.profiles where id = current_setting('n1.spieler')::uuid;
  perform set_config('request.jwt.claims', json_build_object('sub', current_setting('n1.physio'), 'role', 'authenticated')::text, true);
  set local role authenticated;
  a := public.set_player_meta(current_setting('n1.spieler')::uuid, date '2000-01-01', true, null, false);
  raise notice 'N1|Physio setzt Geburtsdatum eines Athleten seiner Mannschaft: %', a;
  reset role;
  perform set_config('request.jwt.claims', json_build_object('sub', current_setting('n1.at'), 'role', 'authenticated')::text, true);
  set local role authenticated;
  a := public.set_player_meta(current_setting('n1.spieler')::uuid, date '2001-01-01', true, null, false);
  raise notice 'N1|Athletiktrainer setzt Geburtsdatum eines Athleten seiner Mannschaft: %', a;
  reset role;
  perform set_config('request.jwt.claims', json_build_object('sub', current_setting('n1.spieler'), 'role', 'authenticated')::text, true);
  set local role authenticated;
  a := public.set_player_meta(current_setting('n1.spieler')::uuid, date '2002-01-01', true, null, false);
  raise notice 'N1|Athlet setzt eigenes Geburtsdatum ueber set_player_meta: %', a;
  begin
    update public.profiles set birthdate = date '2002-01-01' where id = current_setting('n1.spieler')::uuid;
    raise notice 'N1|Athlet schreibt eigenes Geburtsdatum direkt: geht';
  exception when insufficient_privilege then raise notice 'N1|Athlet schreibt eigenes Geburtsdatum direkt: permission denied';
  end;
  reset role;
  perform set_config('request.jwt.claims', '', true);
  select birthdate into nachher from public.profiles where id = current_setting('n1.spieler')::uuid;
  raise notice 'N1|Geburtsdatum geaendert: % (Jahr nachher %)', vorher is distinct from nachher, extract(year from nachher);
end
$n1$;
select 'ROLLE|' || current_user;
