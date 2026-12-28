// ath-laz.1 im Browser: node v1.mjs <worktree> <scratch> <port>
import { createRequire } from "node:module"; import { pathToFileURL } from "node:url"; import { execFileSync } from "node:child_process";
const [,,W,S,PORT]=process.argv, basis=`http://localhost:${PORT}`;
const { chromium } = createRequire(W+"/package.json")("playwright");
const { anmelden, konten } = await import(pathToFileURL(W+"/scripts/ui/sitzung.mjs"));
const sql=q=>execFileSync("docker",["exec","supabase_db_athlenergy","psql","-U","postgres","-qAt","-F","/","-c",q]).toString().trim();
const NAME="demo_aaron.mayer48";
const [P,T,D]=sql(`select p.id,d.id,(pl.start_date+(d.week-1)*7+(d.weekday-1))::date from training_days d join training_plans pl on pl.id=d.plan_id join profiles p on p.id=pl.player_id where p.username='${NAME}' and pl.archived_at is null and (pl.start_date+(d.week-1)*7+(d.weekday-1))<=current_date order by 3 desc limit 1`).split("/");
console.log("Tag",D);
const setz=(d,r)=>sql(`delete from training_sessions where day_id='${T}'; ${d==null&&r==null?"":`insert into training_sessions(player_id,day_id,log_date,duration_min,session_rpe) values('${P}','${T}','${D}',${d??"null"},${r??"null"});`}`);
const stand=()=>sql(`select coalesce(string_agg(coalesce(duration_min::text,'-')||' min / RPE '||coalesce(session_rpe::float::text,'-'),' ; '),'keine Zeile') from training_sessions where day_id='${T}'`);
const vorher=sql(`select collect_acwr from profiles where id='${P}'`); sql(`update profiles set collect_acwr=true where id='${P}'`);
let rot=0; const soll=(n,ist,s)=>{const ok=ist===s; if(!ok)rot++; console.log(`   ${ok?"ok ":"ROT"} ${n}: ${ist}${ok?"":` (soll ${s})`}`)};
const b=await chromium.launch(); const k=konten(); k.rollen={...k.rollen,athlet:NAME};
const [at,sp]=await Promise.all([anmelden(b,k,basis,"athletic_trainer"),anmelden(b,k,basis,"athlet")]);
const seite=async(z,vp,url)=>{const c=await b.newContext({viewport:vp,storageState:z}); c.setDefaultTimeout(9000); const p=await c.newPage(); p.on("dialog",d=>d.accept().catch(()=>{})); p.on("pageerror",e=>{rot++;console.log("   FEHLER "+e.message.slice(0,200))}); await p.goto(basis+url,{waitUntil:"networkidle",timeout:90000}); await p.waitForTimeout(800); return p};
const live=()=>seite(at.zustand,{width:1180,height:820},`/admin/live/${T}`);
const dauer=p=>p.getByPlaceholder("z.B. 75"), rpe=p=>p.getByPlaceholder("z.B. 7",{exact:true});
const knopf=p=>p.getByRole("button",{name:"Training speichern"});
const melde=async p=>(await p.locator("body").innerText()).split("\n").filter(z=>/gespeichert|Dauer .*(wurde|aus der Uhr)|Anstrengung (wurde|ist)|geändert|eingetragen;/i.test(z)).join(" / ");
const speichern=async p=>{await knopf(p).click(); await p.waitForTimeout(3000); return melde(p)};
const fall=async(t,f)=>{console.log(t); try{await f()}catch(e){rot++;console.log("   ABBRUCH "+e.message.slice(0,250))}};

await fall("1 Seite kennt 30, ein anderer aendert auf 60, Seite aendert nur die Anstrengung",async()=>{setz(30,null); const p=await live(); setz(60,null); await rpe(p).fill("7"); console.log("   "+await speichern(p)); soll("Datenbank",stand(),"60 min / RPE 7"); soll("Feld Dauer",await dauer(p).inputValue(),"60"); await rpe(p).fill("8"); await speichern(p); soll("zweites Speichern",stand(),"60 min / RPE 8"); await p.context().close()});
await fall("2 Seite aendert beides selbst: ihre Werte gelten",async()=>{setz(30,5); const p=await live(); setz(60,5); await dauer(p).fill("45"); console.log("   "+await speichern(p)); soll("Datenbank",stand(),"45 min / RPE 5"); await p.context().close()});
await fall("3 Dauer geleert, inzwischen Anstrengung gespeichert: abgelehnt",async()=>{setz(30,null); const p=await live(); setz(30,6); await dauer(p).fill(""); console.log("   "+await speichern(p)); soll("Datenbank",stand(),"30 min / RPE 6"); await p.context().close()});
await fall("4 waehrend des Speicherns getippt",async()=>{setz(null,null); const p=await live(); await dauer(p).fill("60");
 await p.route("**/*",async r=>{ if(r.request().method()==="POST") await new Promise(x=>setTimeout(x,1500)); await r.continue()});
 await knopf(p).click(); await p.waitForTimeout(400); await rpe(p).fill("7"); await p.waitForTimeout(4500); soll("Datenbank nach erster Antwort",stand(),"60 min / RPE -"); soll("Feld Anstrengung",await rpe(p).inputValue(),"7"); soll("Ungespeicherte Eingaben sichtbar",String(await p.getByText("Ungespeicherte Eingaben").isVisible()),"true"); console.log("   "+await melde(p)); await p.screenshot({path:`${S}/v1-offen.png`});
 await p.unroute("**/*"); setz(45,null); await p.goto(`${basis}/admin/live`,{waitUntil:"networkidle"}); await p.goto(`${basis}/admin/live/${T}`,{waitUntil:"networkidle"}); await p.waitForTimeout(1000); soll("wieder geoeffnet: Dauer",await dauer(p).inputValue(),"45"); soll("wieder geoeffnet: Anstrengung",await rpe(p).inputValue(),"7"); await speichern(p); soll("danach gespeichert",stand(),"45 min / RPE 7"); soll("nichts mehr offen",String(await p.getByText("Ungespeicherte Eingaben").count()),"0"); await p.context().close()});
await fall("5 Entwurf in heutiger Form (ohne Ausgangswerte) neben gespeicherter Dauer",async()=>{setz(null,null); const p=await live(); await dauer(p).fill("50"); await p.waitForTimeout(700); const n=await p.evaluate(()=>{const ks=Object.keys(localStorage).filter(x=>x.startsWith("atapp:draft:")); for(const x of ks){const d=JSON.parse(localStorage[x]); delete d.sitzungBasis; delete d.vorschlag; localStorage[x]=JSON.stringify(d)} return ks.length}); setz(60,null); await p.reload({waitUntil:"networkidle"}); await p.waitForTimeout(900); soll("Entwuerfe",String(n),"1"); soll("Dauer nach dem Neuladen",await dauer(p).inputValue(),"60"); await p.context().close()});
await fall("6 Athletin am Handy: Abschluss, inzwischen 60 eingetragen",async()=>{setz(null,null); const p=await seite(sp.zustand,{width:393,height:852},`/training/${T}`); const zeig=async n=>{console.log(`   ${n}: `+(await p.locator("body").innerText()).replace(/\n+/g," / ").slice(0,260)); await p.screenshot({path:`${S}/v1-${n}.png`})};
 const los=p.getByRole("button",{name:/los geht|training starten|weiter/i}).first(); if(await los.count()){await los.click(); await p.waitForTimeout(900)}
 await zeig("Start"); const m=p.getByRole("button",{name:"Übersicht öffnen"}); if(await m.count()){await m.click(); await p.waitForTimeout(800)} const e=p.getByRole("button",{name:/abschließen|beenden/i}).last(); await e.click(); await p.waitForTimeout(1000); await zeig("Abschluss");
 const d=p.getByLabel("Dauer in Minuten"); console.log("   Vorschlag: "+await d.inputValue()); setz(60,null); if(!(await d.inputValue())){await d.fill("20")} await p.getByRole("button",{name:/^7/}).last().click(); await p.waitForTimeout(4500); const t=p.getByRole("button",{name:/Trotzdem/}); if(await t.count()){await p.waitForTimeout(1500); await t.click(); await p.waitForTimeout(3000)} await zeig("Ende"); console.log("   Datenbank: "+stand()); await p.context().close()});
setz(null,null); sql(`update profiles set collect_acwr=${vorher==="t"} where id='${P}'`); await b.close(); console.log(rot?`${rot} ROT`:"alles wie erwartet"); process.exit(rot?1:0);
