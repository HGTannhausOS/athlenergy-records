-- critical ath-pz7.14 r1: lesbare_spieler_kraft ohne Freunde, eine Freundschaft ausserhalb der Stichprobe, Selbstpruefung, zurueckgerollt
begin;
with a as (select id, team_id from public.profiles where role::text='player' and id not in (select id from public.profiles where role::text='player' order by md5(id::text) limit 20) and id not in (select distinct on (team_id) id from public.profiles order by team_id, id) order by md5(id::text) desc limit 1), b as (select p.id from public.profiles p, a where p.role::text='player' and p.team_id <> a.team_id and p.id not in (select id from public.profiles where role::text='player' order by md5(id::text) limit 20) and p.id not in (select distinct on (team_id) id from public.profiles order by team_id, id) order by md5(p.id::text) desc limit 1) insert into public.friendships(requester_id, addressee_id, status) select a.id, b.id, 'accepted' from a, b returning 1;
create or replace function public.lesbare_spieler_kraft() returns setof uuid language sql stable security definer set search_path = public as $$ select x from public.lesbare_spieler() x $$;
do $pruefung$
declare
  k record;
  f_sicht int;
  f_kraft int;
  f_betreut int;
  konten int := 0;
begin
  -- Dazu je Mannschaft das Konto, das dort Vertreter ist (kleinste id). Nur an
  -- ihm zeigt sich, ob eine Menge das eigene Konto richtig behandelt: Mit
  -- allen Betreuern und 20 zufaelligen Athleten blieb die Pruefung lokal
  -- gruen, als betreute_spieler absichtlich can_view_player fragte (ath-pz7.14,
  -- Gegenprobe Durchgang 2).
  for k in
    (select id from public.profiles where role::text <> 'player')
    union
    (select v.id from (select distinct on (p.team_id) p.team_id, p.id from public.profiles p order by p.team_id, p.id) v)
    union
    (select id from public.profiles where role::text = 'player' order by md5(id::text) limit 20)
  loop
    perform set_config('request.jwt.claim.sub', k.id::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', k.id, 'role', 'authenticated')::text, true);
    with soll as materialized (
      select p.id,
             public.can_view_player(p.id) as sicht,
             public.are_friends(p.id, auth.uid()) as freund,
             public.can_coach_player(p.id) as betreut
      from public.profiles p
    ),
    ist as materialized (select x as id from public.lesbare_spieler() x),
    ist_kraft as materialized (select x as id from public.lesbare_spieler_kraft() x),
    ist_betreut as materialized (select x as id from public.betreute_spieler() x)
    select count(*) filter (where s.sicht is distinct from (s.id in (select id from ist))),
           count(*) filter (where (s.sicht or s.freund) is distinct from (s.id in (select id from ist_kraft))),
           count(*) filter (where s.betreut is distinct from (s.id in (select id from ist_betreut)))
      into f_sicht, f_kraft, f_betreut
    from soll s;
    if f_sicht + f_kraft + f_betreut > 0 then
      raise exception '0153 abgebrochen: Konto % saehe anders als bisher: lesbare_spieler % Athleten, lesbare_spieler_kraft %, betreute_spieler %. Nichts wurde geaendert.',
        k.id, f_sicht, f_kraft, f_betreut;
    end if;
    konten := konten + 1;
  end loop;
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claims', '', true);
  if konten = 0 then
    raise exception '0153 abgebrochen: Selbstpruefung ohne ein einziges Konto. Nichts wurde geaendert.';
  end if;
  raise notice '0153: Selbstpruefung, % Konten geprueft, keine Abweichung.', konten;
end
$pruefung$;

rollback;
