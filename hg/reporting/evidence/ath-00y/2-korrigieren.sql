-- ath-00y, Schritt 2: traegt die fehlende Uebungswahl nach (eine Zeile in exercise_selections).
-- Saetze und Maximalwerte bleiben unveraendert. Bricht ohne Aenderung ab, wenn es nicht genau ein eindeutiger Fall ist.
do $$
declare faelle int; neu int; mehrdeutig int;
begin
  create temp table ath_00y on commit drop as
  select distinct l.player_id, l.training_exercise_id, l.log_date, a.exercise_id
  from public.training_logs l
  join public.training_exercises te on te.id = l.training_exercise_id
  join public.exercises pe on pe.id = te.exercise_id
  join public.training_exercise_alternatives a on a.training_exercise_id = l.training_exercise_id
  join public.estimated_1rm e2 on e2.player_id = l.player_id and e2.log_date = l.log_date and e2.exercise_id = a.exercise_id
  where not te.is_warmup and l.weight > 0 and l.reps > 0
    and coalesce(pe.category, 'strength') = 'strength' and not coalesce(pe.is_isometric, false)
    and not exists (select 1 from public.exercise_selections s where s.training_exercise_id = l.training_exercise_id and s.player_id = l.player_id)
    and not exists (select 1 from public.estimated_1rm e where e.player_id = l.player_id and e.log_date = l.log_date and e.exercise_id = te.exercise_id);
  select count(*) into faelle from ath_00y;
  if faelle <> 1 then
    raise exception 'ath-00y abgebrochen: % Faelle statt genau 1. Nichts wurde geaendert.', faelle;
  end if;
  select count(*) into mehrdeutig from ath_00y f
  where exists (select 1 from public.training_logs l2
                join public.training_exercises t2 on t2.id = l2.training_exercise_id
                left join public.exercise_selections s2 on s2.training_exercise_id = l2.training_exercise_id and s2.player_id = l2.player_id
                where l2.player_id = f.player_id and l2.log_date = f.log_date and l2.training_exercise_id <> f.training_exercise_id
                  and coalesce(s2.exercise_id, t2.exercise_id) = f.exercise_id)
     -- Die Wahl gilt fuer den ganzen Slot: Steht er an einem anderen Tag unter der Plan-Uebung, waere sie dort falsch.
     or exists (select 1 from public.training_logs l3 where l3.player_id = f.player_id
                and l3.training_exercise_id = f.training_exercise_id and l3.log_date <> f.log_date);
  if mehrdeutig > 0 then
    raise exception 'ath-00y abgebrochen: Der Fall ist nicht eindeutig. Nichts wurde geaendert, Ausgabe von Schritt 1 an Claude.';
  end if;
  insert into public.exercise_selections (player_id, training_exercise_id, exercise_id)
  select player_id, training_exercise_id, exercise_id from ath_00y;
  get diagnostics neu = row_count;
  raise notice 'ath-00y: % Uebungswahl nachgetragen.', neu;
end $$;
