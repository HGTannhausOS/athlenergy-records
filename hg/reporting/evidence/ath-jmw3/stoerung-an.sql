-- Nur lokaler Stack, nur fuer Schritt 9/10 des Geraetetests ath-jmw3:
-- Der Protokolleintrag von A (demo_alina.krause81) scheitert. Danach stoerung-aus.sql.
create or replace function public.zz_ath_jmw3_stoerung() returns trigger language plpgsql as $$
begin
  if new.player_id = (select id from public.profiles where username = 'demo_alina.krause81') then
    raise exception 'ath-jmw3 Geraetetest: Protokoll gestoert' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger zz_ath_jmw3_stoerung before insert on public.cycle_access_log
  for each row execute function public.zz_ath_jmw3_stoerung();
