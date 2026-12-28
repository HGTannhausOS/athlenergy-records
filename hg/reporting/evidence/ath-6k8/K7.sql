-- K7 (critical Runde 2): Anweisungs-Trigger auf daily_loads, der bei jedem
-- UPDATE mit einer Meldung abbricht, die nicht nach Sperre aussieht.
-- Prueft, ob ohneWo einen Fehler verschluckt. Vorhersage: die Kopie bricht bei
-- „Physio: daily_loads aendern (ohne WHERE)“ mit „Probe selbst fehlerhaft:
-- ERROR:  zz k7 ...“ ab (Exit ungleich 0), statt „abgewehrt“ zu melden.
create function public.zz_k7() returns trigger language plpgsql as $$ begin raise exception 'zz k7 kein Sperrfehler'; end $$;
create trigger zz_k7 before update on public.daily_loads for each statement execute function public.zz_k7();
