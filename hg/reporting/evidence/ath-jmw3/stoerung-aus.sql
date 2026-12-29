drop trigger if exists zz_ath_jmw3_stoerung on public.cycle_access_log;
drop function if exists public.zz_ath_jmw3_stoerung();
select count(*) as reste from pg_trigger where tgname = 'zz_ath_jmw3_stoerung';
