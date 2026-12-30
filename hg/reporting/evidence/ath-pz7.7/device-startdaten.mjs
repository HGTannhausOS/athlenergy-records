// Startdaten fuer den Geraetetest ath-pz7.7 (nur lokale Demo-Datenbank): setzen <sicherung> | zurueck <sicherung>
import {createClient} from "@supabase/supabase-js"; import {readFileSync,writeFileSync,existsSync} from "node:fs";
if(!/127\.0\.0\.1|localhost/.test(process.env.SUPABASE_URL)) throw new Error("nicht lokal");
const db=createClient(process.env.SUPABASE_URL,process.env.SUPABASE_SERVICE_ROLE_KEY,{auth:{persistSession:false}});
const ok=async(p,w)=>{const {data,error}=await p; if(error) throw new Error(w+": "+error.message); return data;};
const [,,was,d]=process.argv; const AT="50de24eb-4b79-41d4-acf1-9c04f01a2944";
const PLAENE=["3f30d5fe-e752-45ba-a945-0c7281aaa7d6","8cff7b9b-1bc7-4c10-98ec-9f74227ef377"];
const UNTEN=["Kniebeuge","Kreuzheben","Hip Thrust","Wall Sit","Nordic Hamstring Curl"], OBEN=["Bankdrücken","Schulterdrücken"];
const lese=async()=>({ex:await ok(db.from("exercises").select("id,name,body_region").in("name",[...UNTEN,...OBEN]).order("id"),"ex"),tage:await ok(db.from("training_days").select("*").in("plan_id",PLAENE).order("id"),"tage"),plaene:(await ok(db.from("training_plans").select("id").order("id").limit(1000),"plaene")).map(x=>x.id),vorlagen:(await ok(db.from("templates").select("id").order("id"),"vorlagen")).map(x=>x.id)});
const zahl=async(s)=>{const ids=s.tage.map(t=>t.id); const {count,error}=await db.from("training_exercises").select("id",{count:"exact",head:true}).in("day_id",ids); if(error) throw new Error(error.message); return count;};
if(was==="setzen"){ if(existsSync(d)) throw new Error("Sicherung besteht schon"); const s=await lese(); s.zahl=await zahl(s); writeFileSync(d,JSON.stringify(s));
 await ok(db.from("exercises").update({body_region:"lower"}).in("name",UNTEN),"unten"); await ok(db.from("exercises").update({body_region:"upper"}).in("name",OBEN),"oben");
 const id=n=>s.ex.find(e=>e.name===n).id; const v=await ok(db.from("templates").insert({name:"Probe Zeichen",kind:"block",weeks_count:2,owner_id:AT}).select().single(),"vorlage");
 for(const week of [1,2]) for(const [weekday,namen] of [[1,["Kniebeuge","Hip Thrust","Nordic Hamstring Curl"]],[3,["Bankdrücken","Schulterdrücken"]]]){ const t=await ok(db.from("template_days").insert({template_id:v.id,week,weekday}).select().single(),"tag"); await ok(db.from("template_exercises").insert(namen.map((n,i)=>({template_day_id:t.id,exercise_id:id(n),sort_order:i,sets:3,reps_target:"8"}))),"ue"); }
 const tv=await ok(db.from("templates").insert({name:"Probe Tag",kind:"day",owner_id:AT}).select().single(),"tagesvorlage"); const t=await ok(db.from("template_days").insert({template_id:tv.id,weekday:1}).select().single(),"tag"); await ok(db.from("template_exercises").insert(["Kniebeuge","Hip Thrust"].map((n,i)=>({template_day_id:t.id,exercise_id:id(n),sort_order:i,sets:3,reps_target:"8"}))),"ue");
 console.log("gesetzt",JSON.stringify({block:v.id,tag:tv.id,tage:s.tage.length,uebungen:s.zahl})); }
if(was==="zurueck"){ const s=JSON.parse(readFileSync(d,"utf8")); const n=await lese();
 for(const e of s.ex) await ok(db.from("exercises").update({body_region:e.body_region}).eq("id",e.id),"ex");
 const neuV=n.vorlagen.filter(x=>!s.vorlagen.includes(x)), neuP=n.plaene.filter(x=>!s.plaene.includes(x)); if(neuV.length) await ok(db.from("templates").delete().in("id",neuV),"v weg");
 const alt=new Set(s.tage.map(t=>t.id)); const neuT=n.tage.filter(t=>!alt.has(t.id)).map(t=>t.id); if(neuT.length) await ok(db.from("training_days").delete().in("id",neuT),"t weg");
 for(const t of s.tage) await ok(db.from("training_days").update({unit_symbol:t.unit_symbol,note:t.note,unit_label:t.unit_label,start_time:t.start_time}).eq("id",t.id),"tag");
 const g=await lese(); console.log("wie Sicherung:",JSON.stringify(g.ex)===JSON.stringify(s.ex)&&JSON.stringify(g.tage)===JSON.stringify(s.tage)&&g.vorlagen.length===s.vorlagen.length,"Uebungen",await zahl(s),"von",s.zahl,"neue Plaene (nicht geloescht):",neuP.length); }
