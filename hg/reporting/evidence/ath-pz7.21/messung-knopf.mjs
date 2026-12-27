import { createRequire } from "node:module"; import { pathToFileURL } from "node:url"; import { execFileSync } from "node:child_process";
const [,,W,S]=process.argv, basis="http://localhost:3123", T="c4c2a4d9-927f-470d-97d3-ea44ab1dcef9", A="667c67f9-868e-4bcf-a0dd-d5dbef72c257", B="6d90837e-021c-414f-920c-fbd685139f4f", N="zz probe";
const { chromium } = createRequire(W+"/package.json")("playwright");
const { anmelden, konten } = await import(pathToFileURL(W+"/scripts/ui/sitzung.mjs"));
const sql=q=>execFileSync("docker",["exec","supabase_db_athlenergy","psql","-U","postgres","-qAt","-c",q]).toString().trim();
const weg=()=>sql(`delete from load_entries where csv_name='${N}' and entry_date='2020-01-01'; delete from tracker_name_map where csv_name='${N}'`);
const st=()=>sql(`select coalesce(string_agg(p.name||' E'||session_no||' '||parameter_key||'='||value,'; ' order by p.name,session_no,parameter_key),'-') from load_entries e join profiles p on p.id=e.player_id where csv_name='${N}'`);
const b=await chromium.launch();
try{
 sql(`insert into load_entries(player_id,entry_date,parameter_key,value,csv_name,session_no) values('${B}','2020-01-01','total_distance',5000,'${N}',1),('${B}','2020-01-01','player_load',400,'${N}',1),('${A}','2020-01-01','total_distance',3000,'${N}',1); insert into tracker_name_map(team_id,csv_name,player_id,confirmed_at) values('${T}','${N}','${A}',now())`);
 const { zustand }=await anmelden(b,konten(),basis,"athletic_trainer");
 for(const [g,w,h] of [["ipad",1180,820],["handy",393,852]]){
  const c=await b.newContext({viewport:{width:w,height:h},storageState:zustand}); c.setDefaultTimeout(15000); const p=await c.newPage(); p.on("pageerror",e=>console.log("   FEHLER "+e.message.slice(0,200)));
  await p.goto(basis+"/admin/monitoring/tracker/zuordnung?team="+T,{waitUntil:"networkidle",timeout:60000});
  const z=p.locator("tr,li").filter({hasText:N}).first(); await z.scrollIntoViewIfNeeded();
  const m=await p.evaluate(()=>({breite:document.documentElement.scrollWidth,fenster:innerWidth}));
  const k=p.getByRole("button",{name:"Werte nachziehen"}); console.log(g,JSON.stringify(m),"Knoepfe",await k.count(),"Mass",JSON.stringify(await k.first().boundingBox()),"Zeile:",(await z.innerText()).split("\n").filter(x=>!/^\s*$/.test(x)).slice(0,1).join("|"));
  await p.screenshot({path:`${S}/t1-${g}.png`});
  if(g==="handy"){ console.log("vorher",st()); let frage; p.once("dialog",async d=>{frage=d.message(); await d.accept()}); await k.first().click(); await p.waitForTimeout(4000); console.log("Frage:",frage); console.log("nachher",st()); console.log("Knoepfe danach",await p.getByRole("button",{name:"Werte nachziehen"}).count()); const t=await p.locator("body").innerText(); console.log("Meldung:",t.split("\n").filter(x=>/umgehängt|Einheit|gespeichert/i.test(x)).slice(0,4).join(" | ")); await p.screenshot({path:`${S}/t1-danach.png`}) }
  await c.close(); }
} finally { weg(); console.log("Reste",sql(`select (select count(*) from load_entries where csv_name='${N}')+(select count(*) from tracker_name_map where csv_name='${N}')`),"gesamt",sql("select count(*) from load_entries")); await b.close(); }
