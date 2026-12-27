import { createRequire } from "node:module"; import { pathToFileURL } from "node:url"; import { execFileSync } from "node:child_process";
const [,,W,S]=process.argv, basis="http://localhost:3122", SATZ="Dieser Zugriff konnte nicht protokolliert werden.";
const { chromium } = createRequire(W+"/package.json")("playwright");
const { anmelden, konten } = await import(pathToFileURL(W+"/scripts/ui/sitzung.mjs"));
const sql=q=>execFileSync("docker",["exec","supabase_db_athlenergy","psql","-U","postgres","-qAt","-c",q]).toString().trim();
const [inj,pl]=sql("select id||' '||player_id from injuries order by created_at limit 1").split(" ");
const b=await chromium.launch(); const log=()=>+sql("select count(*) from akte_access_log");
const auf=async r=>{const { zustand }=await anmelden(b,konten(),basis,r); const c=await b.newContext({viewport:{width:1180,height:820},storageState:zustand}); c.setDefaultTimeout(12000); const p=await c.newPage(); p.on("pageerror",e=>console.log("   FEHLER "+e.message.slice(0,200))); return p};
const at=await auf("athletic_trainer");
const kurz=async(t)=>{await at.goto(basis+"/admin/monitoring/uebersicht",{waitUntil:"networkidle",timeout:60000}); const k=at.getByTitle(/Kurzakte/); const n=await k.count(); if(!n){console.log(t+": keine Kurzakte auf der Seite, "+at.url()); return} const v=log(); await k.first().hover(); await at.waitForTimeout(3500); const nach=log()-v; await k.first().click(); await at.waitForTimeout(1500); const txt=await at.locator("body").innerText(); console.log(`${t} Kurzakte (vorgeladen, dann Klick): Hinweis ${txt.includes(SATZ)}, neue Eintraege nach Ueberfahren ${nach}, nach Klick ${log()-v}`); await at.screenshot({path:`${S}/u2-${t}.png`})};
await kurz("heil");
sql("create function public.zz_probe_wurf() returns trigger language plpgsql as $f$ begin raise exception 'probe'; end $f$; create trigger zz_probe before insert on public.akte_access_log for each row execute function public.zz_probe_wurf()");
try{ await kurz("kaputt") } finally { sql("drop trigger zz_probe on public.akte_access_log; drop function public.zz_probe_wurf()") }
const ph=await auf("physio"); const id=sql("select id from profiles where role='physio'"), alt=sql("select consent_accepted_at from profiles where role='physio'");
const st=()=>sql(`select (consent_accepted_at is not null)::text||' '||(select string_agg(version,',' order by version) from consent_records where profile_id=p.id) from profiles p where id='${id}'`);
const zu=async t=>{await ph.goto(basis+"/physio",{waitUntil:"networkidle",timeout:60000}); const wo=ph.url().replace(basis,""); const satz=(await ph.locator("body").innerText()).includes("Das Öffnen und das Exportieren einer Verletzungsakte werden protokolliert."); for(const c of await ph.locator("input[type=checkbox]").all()) await c.check(); await ph.getByRole("button",{name:/Zustimmen/}).click(); await ph.waitForURL(/\/physio$/,{timeout:15000}).catch(()=>{}); await ph.waitForTimeout(800); console.log(`${t}: Start auf ${wo}, Satz ${satz}, danach ${ph.url().replace(basis,"")}, Zustimmung+Nachweise ${st()}`)};
try{ console.log("vorher "+st()); sql(`update profiles set consent_accepted_at=null where id='${id}'`); await zu("geleert, nur physio-v1"); sql(`update profiles set consent_accepted_at=null where id='${id}'`); await zu("Teilerfolg: physio-v2 steht schon") }
finally{ sql(`update profiles set consent_accepted_at='${alt}' where id='${id}'; delete from consent_records where profile_id='${id}' and version='physio-v2'`); console.log("wiederhergestellt "+st()) }
await b.close();
