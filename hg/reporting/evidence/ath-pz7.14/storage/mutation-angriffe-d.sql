-- Mutation D (ath-pz7.14 Durchgang 2): load_entries fuer niemanden lesbar. WIRD
-- COMMITTET, nur fuer einen angriffe.mjs-Lauf; danach Rueckweg 0153 und 0153 erneut.
begin;
drop policy load_entries_select on public.load_entries;
create policy load_entries_select on public.load_entries for select using (false);
commit;
