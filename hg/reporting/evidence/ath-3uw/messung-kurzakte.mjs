import { createRequire } from "node:module"; import { pathToFileURL } from "node:url"; import { execFileSync } from "node:child_process";
const [,,W,S]=process.argv, basis="http://localhost:3122", SATZ="Dieser Zugriff konnte nicht protokolliert werden.";
const { chromium } = createRequire(W+"/package.json")("playwright");
const { anmelden, konten } = await import(pathToFileURL(W+"/scripts/ui/sitzung.mjs"));
const sql=q=>execFileSync("docker",["exec","supabase_db_athlenergy","psql","-U","postgres","-qAt","-c",q]).toString().trim();
const [inj,pl]=sql("select id||' '||player_id from injuries order by created_at limit 1").split(" ");
const b=await chromium.launch(); const log=()=>+sql("select count(*) from akte_access_log");
const auf=async r=>{const { zustand }=await anmelden(b,konten(),basis,r); const c=await b.newContext({viewport:{width:1180,height:820},storageState:zustand}); c.setDefaultTimeout(12000); const p=await c.newPage(); p.on("pageerror",e=>console.log("   FEHLER "+e.message.slice(0,200))); return p};
const at=await auf("athletic_trainer");
const kurz=async(t)=>{await at.goto(basis+"/hub/mannschaft/c4c2a4d9-927f-470d-97d3-ea44ab1dcef9",{waitUntil:"networkidle",timeout:60000}); const k=at.locator("button[title*=urzakte]:visible"); const n=await k.count(); if(!n){console.log(t+": keine Kurzakte auf der Seite, "+at.url()); return} const v=log(); await k.first().hover(); await at.waitForTimeout(3500); const nach=log()-v; await k.first().click(); await at.waitForTimeout(1500); const txt=await at.locator("body").innerText(); console.log(`${t} Kurzakte (vorgeladen, dann Klick): Hinweis ${txt.includes(SATZ)}, neue Eintraege nach Ueberfahren ${nach}, nach Klick ${log()-v}`); await at.screenshot({path:`${S}/u2-${t}.png`})};
await kurz("heil");
sql("create function public.zz_probe_wurf() returns trigger language plpgsql as $f$ begin raise exception 'probe'; end $f$; create trigger zz_probe before insert on public.akte_access_log for each row execute function public.zz_probe_wurf()");
try{ await kurz("kaputt") } finally { sql("drop trigger zz_probe on public.akte_access_log; drop function public.zz_probe_wurf()") }
await b.close();
