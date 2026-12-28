// ath-pz7.20: Wer eine Uebung loeschen darf, liest auch ihren Beginn. Je Demokonto, alles in einer zurueckgerollten Transaktion.  node rollen-beginn.mjs
import { execFileSync } from "node:child_process";
const psql=q=>execFileSync("docker",["exec","-i","supabase_db_athlenergy","psql","-U","postgres","-qAt","-F","|","-v","ON_ERROR_STOP=1"],{input:q}).toString().trim();
const [tex,ath,team]=psql(`select e.id,p.player_id,a.team_id from training_exercises e join training_days d on d.id=e.day_id join training_plans p on p.id=d.plan_id join profiles a on a.id=p.player_id where not e.is_warmup and a.team_id is not null order by e.id limit 1`).split("|");
const kat=psql(`select exercise_id from training_exercises where id='${tex}'`);
const konten=psql(`select p.id,p.role,coalesce(p.team_id='${team}',false),exists(select 1 from staff_teams s where s.profile_id=p.id and s.team_id='${team}'),p.id='${ath}' from profiles p where p.role<>'player' or p.id='${ath}' union all (select p.id,p.role,true,false,false from profiles p where p.role='player' and p.team_id='${team}' and p.id<>'${ath}' limit 1)`).split("\n").map(z=>z.split("|"));
let rot=0,beide=0,ohne=0;
const lauf=(id,ohneTeam)=>psql(`begin; insert into training_starts(training_exercise_id,player_id) values('${tex}','${ath}'); ${ohneTeam?`delete from staff_teams where profile_id='${id}' and team_id='${team}';`:""}
 select set_config('request.jwt.claims',json_build_object('sub','${id}','role','authenticated')::text,true); set local role authenticated;
 select 'L='||count(*) from training_starts where training_exercise_id='${tex}'; with w as (delete from training_exercises where id='${tex}' returning 1) select 'D='||count(*) from w; rollback;`).match(/[LD]=\d/g).join(" ");
const katalog=id=>{try{return psql(`begin; insert into training_starts(training_exercise_id,player_id) values('${tex}','${ath}'); select set_config('request.jwt.claims',json_build_object('sub','${id}','role','authenticated')::text,true); set local role authenticated; with w as (delete from exercises where id='${kat}' returning 1) select 'K='||count(*) from w; rollback;`).match(/K=\d/)[0]}catch(e){return "K=Fehler: "+String(e.stderr).split("\n")[0].slice(0,90)}};
for(const [id,rolle,eigen,staff,selbst] of konten) for(const weg of staff==="t"?[false,true]:[false]){
 const r=lauf(id,weg),l=/L=1/.test(r),d=/D=1/.test(r); if(d&&!l)rot++; if(d&&l)beide++; if(!d)ohne++;
 console.log(`${d&&!l?"ROT":"ok "} ${rolle}${selbst==="t"?" (selbst)":""} eigene Mannschaft ${eigen} betreut ${weg?"f (entzogen)":staff}: liest+loescht ${r} ${katalog(id)}`)}
console.log(`beide ${beide}, loescht nicht ${ohne}, rot ${rot}`); if(!beide||!ohne){console.log("Probe sagt nichts");process.exit(2)} process.exit(rot?1:0);
