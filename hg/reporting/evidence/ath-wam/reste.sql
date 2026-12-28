select (select count(*) from auth.users where email like 'zugang-probe-%@probe.invalid') as konten,
       (select count(*) from public.profiles p join auth.users u on u.id = p.id where u.email like 'zugang-probe-%@probe.invalid') as profile,
       (select count(*) from public.staff_teams s join auth.users u on u.id = s.profile_id where u.email like 'zugang-probe-%@probe.invalid') as staff_teams,
       (select count(*) from public.teams where name like 'zugang-probe-%') as mannschaften,
       (select count(*) from public.clubs where name like 'zugang-probe-%') as vereine,
       (select count(*) from auth.users) as alle_konten;
