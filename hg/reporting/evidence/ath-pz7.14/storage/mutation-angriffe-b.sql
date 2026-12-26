-- Mutation B fuer die neuen Faelle in angriffe.mjs (ath-pz7.14 Durchgang 2):
-- diagnostics fuer alle lesbar (offene Anfrage muss auffallen). WIRD COMMITTET,
-- nur fuer einen Lauf; danach Rueckweg 0153 und 0153 erneut.
begin;
drop policy diagnostics_select on public.diagnostics;
create policy diagnostics_select on public.diagnostics for select using (true);
commit;
