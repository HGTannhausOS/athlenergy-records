import { createRequire } from "node:module"; import { pathToFileURL } from "node:url";
const W=process.argv[2], T=process.argv[3], basis="http://localhost:3116";
const { chromium } = createRequire(W+"/package.json")("playwright");
const { anmelden, konten } = await import(pathToFileURL(W+"/scripts/ui/sitzung.mjs"));
const b=await chromium.launch(); const { zustand }=await anmelden(b,konten(),basis,"athletic_trainer");
for (let i=0;i<4;i++){ const c=await b.newContext({viewport:{width:1180,height:820},storageState:zustand}); const p=await c.newPage();
 const post=[]; const kons=[]; p.on("console",m=>{if(["error","warning"].includes(m.type()))kons.push(m.text().slice(0,200))}); p.on("pageerror",e=>kons.push("PAGEERROR "+e.message.slice(0,200)));
 const t0=Date.now(); p.on("request",r=>{if(r.method()==="POST")post.push(["->",Date.now()-t0])}); p.on("response",r=>{if(r.request().method()==="POST")post.push([r.status(),Date.now()-t0])});
 await p.goto(`${basis}/admin/monitoring/uebersicht?team=${T}`,{waitUntil:"domcontentloaded",timeout:60000});
 const l=p.getByText("Verfahren werden geladen"); let weg=null; for(let k=0;k<60;k++){ if(await p.getByText("Gesamtübersicht").count() && await l.count()===0){weg=Date.now()-t0;break} await p.waitForTimeout(250)}
 console.log(`Lauf ${i+1}: Ladetext weg nach ${weg??">15 s"} ms, POST ${JSON.stringify(post)}, Reiter: ${(await p.locator("nav a, [role=tab]").allInnerTexts()).join(" | ").slice(0,200)}; Konsole ${kons.length} ${kons.slice(0,2).join(" / ")}; Ueberlauf ${await p.evaluate(()=>document.documentElement.scrollWidth-innerWidth)}`); await c.close(); }
await b.close();
