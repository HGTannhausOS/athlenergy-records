with e as (
  select p.birthdate,
         c.granted_at,
         extract(year from age((c.granted_at at time zone 'Europe/Berlin')::date, p.birthdate)) as alter_bei_erteilung,
         extract(year from age((now() at time zone 'Europe/Berlin')::date, p.birthdate)) as alter_heute
  from public.vbg_consents c join public.profiles p on p.id = c.player_id
  where c.status = 'granted' and c.scope = 'self' and c.token not like 'revoked:%'
)
select count(*) as erteilt_selbst,
       count(*) filter (where birthdate is null) as davon_ohne_geburtsdatum,
       count(*) filter (where granted_at is null) as davon_ohne_erteilungszeitpunkt,
       count(*) filter (where alter_bei_erteilung < 18 and alter_heute < 18) as davon_bei_erteilung_und_heute_minderjaehrig,
       count(*) filter (where alter_bei_erteilung < 18 and alter_heute >= 18) as davon_bei_erteilung_minderjaehrig_heute_volljaehrig
from e;
