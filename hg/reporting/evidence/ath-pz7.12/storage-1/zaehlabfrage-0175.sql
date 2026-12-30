select
  (select count(*) from (
     select gm.player_id, g.team_id, g.weekday
     from public.group_members gm
     join public.training_groups g on g.id = gm.group_id
     where g.weekday is not null
     group by 1, 2, 3 having count(*) > 1) d)            as spieler_zwei_gruppen_am_tag,
  count(*) filter (where p.team_id is distinct from g.team_id) as mitglieder_fremde_mannschaft,
  count(*) filter (where p.role::text <> 'player')      as mitglieder_keine_spieler,
  count(*) filter (where p.active is not true)          as mitglieder_inaktiv,
  count(*)                                              as mitglieder_alle,
  (select count(*) from public.training_groups where weekday is null) as gruppen_ohne_wochentag,
  (select count(*) from public.training_groups
    where weekday is not null and weekday not between 1 and 7) as gruppen_wochentag_ausserhalb,
  (select count(*) from public.training_groups
    where time is not null and time !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$') as gruppen_uhrzeit_anders,
  (select count(*) from public.training_groups
    where btrim(name) = '' or char_length(name) > 100) as gruppen_name_ausserhalb
from public.group_members gm
join public.training_groups g on g.id = gm.group_id
join public.profiles p on p.id = gm.player_id;
