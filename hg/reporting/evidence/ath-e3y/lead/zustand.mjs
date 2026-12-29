// Startzustand fuer /expired am LOKALEN Stack: node zustand.mjs setzen|zeigen|heil
import {createRequire} from "node:module";import {readFileSync} from "node:fs";
const W="/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const {createClient}=createRequire(W+"/package.json")("@supabase/supabase-js");
const url=process.env.SUPABASE_URL||process.env.NEXT_PUBLIC_SUPABASE_URL;
if(!/^http:\/\/(127\.0\.0\.1|localhost):/.test(url||""))throw new Error("nur lokal");
const db=createClient(url,process.env.SUPABASE_SERVICE_ROLE_KEY,{auth:{persistSession:false}});
const ja=async(n,p)=>{const r=await p;if(r.error)throw new Error(n+": "+r.error.message);return r.data};
const k=JSON.parse(readFileSync(W+"/.lokal/konten.json")).rollen;
const wer=async u=>(await ja(u,db.from("profiles").select("*").eq("username",u).single()));
const [f,m,s1,s2]=await Promise.all([wer(k.athletin),wer(k.athlet),wer(k.athletic_trainer),wer(k.physio)]);
const g=new Date(Date.now()-864e5).toLocaleDateString("sv",{timeZone:"Europe/Berlin"});
const modus=process.argv[2];
if(modus==="setzen"||modus==="heil"){
  const bis=modus==="setzen"?g:null;
  await ja("bis",db.from("profiles").update({access_until:bis}).in("id",[f.id,m.id]));
  await ja("weg",db.from("cycle_access_grants").delete().in("player_id",[f.id,m.id]));
  if(modus==="setzen"){await ja("frei",db.from("cycle_access_grants").insert([[s1.id,"detail"],[s1.id,"contraceptive"],[s2.id,"insights"]].map(([staff_id,category])=>({player_id:f.id,staff_id,category}))));
   await ja("vbg",db.from("cycle_settings").upsert({player_id:f.id,vbg_export_ok:true,vbg_export_at:new Date().toISOString()},{onConflict:"player_id"}))}
}
// Schritt 8: aktiv mit einer Freigabe, dann deaktiviert wie lib/staff/aktivSchalten; heil hebt die Sperre auf
if(modus==="aktiv"||modus==="heil"){await ja("ban",db.auth.admin.updateUserById(f.id,{ban_duration:"none"}));
  await ja("an",db.from("profiles").update({active:true,access_until:null}).eq("id",f.id));
  if(modus==="aktiv"){await ja("weg",db.from("cycle_access_grants").delete().eq("player_id",f.id));await ja("frei",db.from("cycle_access_grants").insert({player_id:f.id,staff_id:s1.id,category:"detail"}));await ja("vbg0",db.from("cycle_settings").update({vbg_export_ok:false,vbg_export_at:null}).eq("player_id",f.id))}}
if(modus==="deaktivieren"){await ja("ban",db.auth.admin.updateUserById(f.id,{ban_duration:"876000h"}));await ja("aus",db.from("profiles").update({active:false}).eq("id",f.id))}
if(modus==="heil")await ja("demo",db.from("cycle_access_grants").insert(["detail","contraceptive","insights"].map(category=>({player_id:f.id,staff_id:s1.id,category}))));
const st=await ja("lesen",db.from("cycle_access_grants").select("staff_id,category").eq("player_id",f.id));
const v=await ja("vbg",db.from("cycle_settings").select("vbg_export_ok").eq("player_id",f.id).maybeSingle());
const p=await ja("prof",db.from("profiles").select("username,access_until,active").in("id",[f.id,m.id]));
console.log(p,st.map(x=>[x.staff_id===s1.id?s1.name:x.staff_id===s2.id?s2.name:"andere",x.category].join(": ")),"VBG",v?.vbg_export_ok);
