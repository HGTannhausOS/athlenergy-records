import { createRequire } from "node:module"; import { pathToFileURL } from "node:url"; import { execFileSync } from "node:child_process";
const [,,W,S]=process.argv, basis="http://localhost:3122", SATZ="Dieser Zugriff konnte nicht protokolliert werden.";
const { chromium } = createRequire(W+"/package.json")("playwright");
const { anmelden, konten } = await import(pathToFileURL(W+"/scripts/ui/sitzung.mjs"));
const sql=q=>execFileSync("docker",["exec","supabase_db_athlenergy","psql","-U","postgres","-qAt","-c",q]).toString().trim();
const [inj,pl]=sql("select id||' '||player_id from injuries order by created_at limit 1").split(" ");
const b=await chromium.launch(); const log=()=>+sql("select count(*) from akte_access_log");
const auf=async r=>{const { zustand }=await anmelden(b,konten(),basis,r); const c=await b.newContext({viewport:{width:1180,height:820},storageState:zustand}); c.setDefaultTimeout(12000); const p=await c.newPage(); p.on("pageerror",e=>console.log("   FEHLER "+e.message.slice(0,200))); return p};
const [ph,at]=[await auf("physio"),await auf("athletic_trainer")];
const wege=[[ph,"physio"],[at,"admin"]].flatMap(([p,o])=>[[p,`/${o}/akte/${pl}`],[p,`/${o}/akte/${pl}/verletzung/${inj}`]]);
const lauf=async(t)=>{for(const [p,u] of wege){const v=log(); const r=await p.goto(basis+u,{waitUntil:"networkidle",timeout:60000}); const txt=await p.locator("body").innerText(); console.log(`${t} ${u.split("/")[1]}/${u.includes("verletzung")?"verletzung":"akte"}: ${r.status()}, Hinweis ${txt.includes(SATZ)}, Akte da ${(await p.locator("h1").first().innerText())!==""}, neue Eintraege ${log()-v}`); if(t==="kaputt") await p.screenshot({path:`${S}/u1-${u.split("/")[1]}-${u.includes("verletzung")?"v":"a"}.png`})}};
await lauf("heil");
sql("create function public.zz_probe_wurf() returns trigger language plpgsql as $f$ begin raise exception 'probe'; end $f$; create trigger zz_probe before insert on public.akte_access_log for each row execute function public.zz_probe_wurf()");
try{ await lauf("kaputt") } finally { sql("drop trigger zz_probe on public.akte_access_log; drop function public.zz_probe_wurf()") }
await b.close();
