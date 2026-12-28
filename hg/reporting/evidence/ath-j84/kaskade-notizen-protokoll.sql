begin;
insert into auth.users (id, email) values ('00000000-0000-4000-8000-0000000000a2','kaskade-t@example.invalid');
insert into public.profiles (id, name, username, role) values ('00000000-0000-4000-8000-0000000000a2','Kaskade T','kaskade_t','trainer') on conflict (id) do update set role='trainer';
insert into public.injury_notes (injury_id, author_id, kind, text) select i.id,'00000000-0000-4000-8000-0000000000a2',(select kind from public.injury_notes limit 1),'x' from public.injuries i limit 1;
insert into public.akte_access_log (actor_id, player_id, action) select '00000000-0000-4000-8000-0000000000a2', player_id, 'view' from public.injuries limit 1;
select 'vorher',(select count(*) from public.injury_notes where author_id::text like '%0a2'),(select count(*) from public.akte_access_log where actor_id::text like '%0000a2');
delete from auth.users where id='00000000-0000-4000-8000-0000000000a2';
select 'nachher',(select count(*) from public.injury_notes where text='x'),(select count(*) from public.akte_access_log where actor_id::text like '%0000a2');
rollback;
