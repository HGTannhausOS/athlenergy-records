# Lokal, jede Probe in einer zurueckgerollten Transaktion: python3 probe.py
import subprocess,os
d=os.path.dirname(os.path.abspath(__file__)); L=lambda n:open(f"{d}/{n}").read()
B="""create temp table z as select pl.player_id p, te.id t, date '2026-01-05' d, te.exercise_id e, (select x.id from exercises x where x.id<>te.exercise_id and coalesce(x.category,'strength')='strength' order by x.id limit 1) alt from training_exercises te join training_days td on td.id=te.day_id join training_plans pl on pl.id=td.plan_id join exercises x on x.id=te.exercise_id where not te.is_warmup and coalesce(x.category,'strength')='strength' and not coalesce(x.is_isometric,false) and pl.player_id is not null order by te.id limit 1;
insert into training_logs(player_id,training_exercise_id,log_date,set_nr,weight,reps) select p,t,d,n,80,5 from z, generate_series(1,3) n;
insert into estimated_1rm(player_id,exercise_id,log_date,e1rm_value) select p,alt,d,93.3 from z;
"""
F="insert into training_exercise_alternatives(training_exercise_id,exercise_id) select t,alt from z on conflict do nothing;\n"
ANDERER="insert into training_logs(player_id,training_exercise_id,log_date,set_nr,weight,reps) select z.p,z.t,z.d-1,1,50,5 from z;\n"
ZWEITER="""insert into training_logs(player_id,training_exercise_id,log_date,set_nr,weight,reps) select z.p,te.id,z.d,1,60,5 from z join training_plans pl on pl.player_id=z.p join training_days td on td.plan_id=pl.id join training_exercises te on te.day_id=td.id where te.exercise_id=z.alt and te.id<>z.t limit 1;
"""
N="select 'Wahlen '||count(*)||', davon richtig '||count(*) filter (where s.exercise_id=z.alt) from z join exercise_selections s on s.player_id=z.p and s.training_exercise_id=z.t;\n"
def lauf(n,sql):
    r=subprocess.run(["docker","exec","-i","supabase_db_athlenergy","psql","-U","postgres","-qAt","-v","ON_ERROR_STOP=1"],input="begin;\n"+sql+"\nrollback;\n",capture_output=True,text=True)
    print(f"== {n}: Exit {r.returncode}\n{r.stdout.strip()}\n{r.stderr.strip()[:400]}")
S1,S2=L("1-ansehen.sql"),L("2-korrigieren.sql")
lauf("ohne Fall",S1+S2); lauf("ein Fall",B+F+S1+S2+N+"select 'danach in Schritt 1:';\n"+S1); lauf("zweiter Lauf",B+F+S2+S2.replace("ath_00y on","ath_00y_2 on").replace("from ath_00y","from ath_00y_2")); lauf("Slot auch an anderem Tag",B+F+ANDERER+S2)
lauf("Wert kann aus anderer Uebung stammen",B+F+ZWEITER+"select 'zweiter Satz '||count(*)-1 from (select distinct training_exercise_id from training_logs) q;\n".replace("||count(*)-1","||(count(*)-1)::text")+S2)
