// ath-yjo.1, Festlegung 11 / F10: App-Regel gegen can_plan_team, und der echte Lader gegen PostgREST.
// Aufruf: scripts/stack-env.sh node regelvergleich.mjs <worktree> (nur lokal; eigene Zeilen werden wieder entfernt)
import { execFileSync } from "node:child_process"; import { readFileSync } from "node:fs"; import { join } from "node:path"; import Module, { createRequire } from "node:module";
const W=process.argv[2], require=createRequire(W+"/package.json"), ts=require("typescript");
Module._extensions[".ts"]=(m,d)=>m._compile(ts.transpileModule(readFileSync(d,"utf8"),{fileName:d,compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2020,esModuleInterop:true}}).outputText,d);
const { createClient }=require("@supabase/supabase-js"); const url=process.env.NEXT_PUBLIC_SUPABASE_URL;
if(!/^http:\/\/(127\.0\.0\.1|localhost):/.test(url??"")) {console.error("nicht lokal"); process.exit(2)}
const db=createClient(url,process.env.SUPABASE_SERVICE_ROLE_KEY,{auth:{persistSession:false}});
const oR=Module._resolveFilename; Module._resolveFilename=function(r,...a){ if(r.startsWith("@/")) for(const e of [".ts",".tsx","/index.ts"]){try{return oR.call(this,join(W,"src",r.slice(2)+e),...a)}catch{}} return oR.call(this,r,...a)};
const oL=Module._load; Module._load=function(r,...a){return r==="@/lib/supabase/server"?{createAdminClient:()=>db,createClient:()=>{throw new Error("Nutzer-Client")}}:oL.call(this,r,...a)};
const { darfTeamPlanen }=require(join(W,"src/lib/auth/teamZugang.ts")); const { pruefePlanZugang }=require(join(W,"src/lib/auth/planZugang.ts"));
const sql=q=>execFileSync("docker",["exec","-i","supabase_db_athlenergy","psql","-U","postgres","-qAt","-F","|","-v","ON_ERROR_STOP=1"],{input:q,encoding:"utf8"}).trim();
let rot=0,n=0; const soll=(l,a,b)=>{n++; if(a!==b){rot++;console.log("ROT",l,"App",a,"Datenbank",b)}};
const teams=sql("select id from teams order by name").split("\n"), konto=sql("select id from profiles where role='physio' limit 1");
// 1. Regel: jede Rolle, mit/ohne team_id, mit/ohne staff_teams, gegen jede Mannschaft und null; je Fall eine zurueckgerollte Transaktion.
const faelle=[]; for(const role of ["admin","athletic_trainer","trainer","physio","player"]) for(const eigen of [null,teams[0]]) for(const staff of [[],[teams[1]],[teams[0],teams[2]]]) faelle.push({role,eigen,staff});
for(const f of faelle){
 const q=`begin; delete from staff_teams where profile_id='${konto}'; update profiles set role='${f.role}', team_id=${f.eigen?`'${f.eigen}'`:"null"} where id='${konto}'; ${f.staff.map(t=>`insert into staff_teams(profile_id,team_id) values('${konto}','${t}');`).join(" ")} select set_config('request.jwt.claims',json_build_object('sub','${konto}','role','authenticated')::text,true) is null; set local role authenticated; select coalesce(t::text,'null')||'|'||public.can_plan_team(t) from unnest(array[${teams.map(t=>`'${t}'`).join(",")},null]::uuid[]) t; rollback;`;
 let z; try{z=sql(q).split("\n").filter(x=>/\|(true|false|t|f)$/.test(x))}catch(e){rot++;console.log("FEHLER",JSON.stringify({role:f.role,eigen:!!f.eigen,staff:f.staff.length}),String(e.stderr||e.message).slice(0,200));continue}
 if(z.length!==teams.length+1){rot++;console.log("ROT Zeilen",z.length)}
 for(const x of z){const [t,w]=x.split("|"); soll(`${f.role} eigen=${!!f.eigen} staff=${f.staff.length} team=${t.slice(0,8)}`,darfTeamPlanen({id:konto,role:f.role,team_id:f.eigen},f.staff,t==="null"?null:t),w==="true"||w==="t")}
}
console.log(`Regel: ${faelle.length} Rollenlagen, ${n} Vergleiche, ${rot} rot`);
// 2. Echter Lader ueber PostgREST, jede Kennungsart, eigene und fremde Mannschaft, unbekannt.
const at=sql("select id from profiles where role='athletic_trainer' limit 1"), meine=sql(`select team_id from staff_teams where profile_id='${at}'`).split("\n");
const fremd=teams.find(t=>!meine.includes(t));
const kette=t=>{const [spieler,plan,tag,ueb]=sql(`select p.id,pl.id,d.id,e.id from profiles p join training_plans pl on pl.player_id=p.id join training_days d on d.plan_id=pl.id join training_exercises e on e.day_id=d.id where p.team_id='${t}' and p.role='player' limit 1`).split("|"); return {t,spieler,plan,tag,ueb}};
const eigen=kette(meine[0]); if(!eigen.ueb){console.log("keine Kette in eigener Mannschaft");process.exit(1)}
const vorher=sql("select (select count(*) from training_blocks),(select count(*) from training_exercise_alternatives)");
const alt=sql(`insert into training_exercise_alternatives(training_exercise_id,exercise_id) select '${eigen.ueb}',id from exercises limit 1 returning id`);
const block=sql(`insert into training_blocks(team_id,title,start_date,weeks_count) values('${meine[0]}','Vergleich','2026-12-28',1) returning id`);
let umgehaengt=false;
try{
 const me={id:at,role:"athletic_trainer",team_id:null}, frag=async(l,f,s)=>{const r=await pruefePlanZugang(me,f); soll(`Lader ${l}${r.ok?"":" ("+r.message.slice(0,40)+")"}`,r.ok,s)};
 const arten={athleten:eigen.spieler,plaene:eigen.plan,tage:eigen.tag,uebungen:eigen.ueb,alternativen:alt,bloecke:block,mannschaften:meine[0]};
 for(const [a,id] of Object.entries(arten)) await frag(`eigen ${a}`,{[a]:[id]},true);
 await frag("eigene Alternative im Plan",{alternativen:[alt],imPlan:eigen.plan},true);
 for(const a of Object.keys(arten)) await frag(`unbekannt ${a}`,{[a]:["00000000-0000-4000-8000-000000000000"]},false);
 if(fremd){ await frag("fremde Mannschaft",{mannschaften:[fremd]},false); }
 // dieselbe Kette als fremde: Zuordnung des Trainers kurz entfernt
 sql(`delete from staff_teams where profile_id='${at}' and team_id='${meine[0]}'`); umgehaengt=true;
 for(const [a,id] of Object.entries(arten)) await frag(`fremd ${a}`,{[a]:[id]},false);
}finally{ if(umgehaengt) sql(`insert into staff_teams(profile_id,team_id) values('${at}','${meine[0]}') on conflict do nothing`); sql(`delete from training_exercise_alternatives where id='${alt}'; delete from training_blocks where id='${block}'`)}
soll("Zeilen wie vorher",sql("select (select count(*) from training_blocks),(select count(*) from training_exercise_alternatives)"),vorher);
console.log(`Gesamt ${n} Vergleiche, ${rot} rot`); process.exit(rot?1:0);
