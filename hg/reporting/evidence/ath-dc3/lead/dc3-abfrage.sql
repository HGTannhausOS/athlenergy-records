begin transaction read only;
select count(*) as starts, count(distinct c.player_id) as spielerinnen
from cycle_checkins c
where c.menstruation
  and c.entry_date < (now() at time zone 'Europe/Berlin')::date - 120
  and not exists (select 1 from cycle_checkins p
                  where p.player_id = c.player_id and p.entry_date = c.entry_date - 1)
  and exists (select 1 from cycle_checkins q
              where q.player_id = c.player_id and q.menstruation
                and q.entry_date = c.entry_date - 2);

rollback;
