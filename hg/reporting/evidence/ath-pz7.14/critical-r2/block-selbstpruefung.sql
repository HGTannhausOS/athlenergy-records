-- Woertlich aus supabase/migrations/0153_leserechte_messwerte.sql Z. 162-226 an 96fd5f1 (ohne Kommentare)
do $pruefung$
declare
  k record;
  f_sicht int;
  f_kraft int;
  f_betreut int;
  konten int := 0;
begin
  for k in
    (select id from public.profiles where role::text <> 'player')
    union
    (select v.id from (select distinct on (p.team_id) p.team_id, p.id from public.profiles p order by p.team_id, p.id) v)
    union
    (select requester_id from public.friendships where status = 'accepted')
    union
    (select addressee_id from public.friendships where status = 'accepted')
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
    if exists (select 1 from public.profiles) then
      raise exception '0153 abgebrochen: Selbstpruefung ohne ein einziges Konto, obwohl es Profile gibt. Nichts wurde geaendert.';
    end if;
    raise notice '0153: keine Profile, die Selbstpruefung hat nichts zu pruefen.';
  else
    raise notice '0153: Selbstpruefung, % Konten geprueft, keine Abweichung.', konten;
  end if;
end
$pruefung$;
