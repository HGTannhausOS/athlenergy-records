-- critical ath-pz7.14 r1: Laufzeit der Selbstpruefung aus 0153, nur lesend, zurueckgerollt.
\timing on
begin read only;
select count(*) as profile, (select count(*) from public.profiles where role::text <> 'player') as betreuer,
       (select count(distinct team_id) + (case when bool_or(team_id is null) then 1 else 0 end) from public.profiles) as gruppen
  from public.profiles;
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
