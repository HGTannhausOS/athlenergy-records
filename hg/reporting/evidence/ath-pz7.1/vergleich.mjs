import {readFileSync} from "node:fs";
const [log,lokal]=process.argv.slice(2).map(f=>readFileSync(f,"utf8"));
const norm=t=>t.split("\n").map(l=>l.replace(/^.*?\d{4}-\d\d-\d\dT[\d:.]+Z /,"").replace(/\s+/g," ").trim()).filter(l=>/^(abgewehrt|geht|!!!) /.test(l)).sort();
const a=norm(log),b=norm(lokal);
console.log("CI",a.length,"lokal",b.length,"gleich",a.length>0&&JSON.stringify(a)===JSON.stringify(b));
for(const x of a.filter(x=>!b.includes(x)))console.log("nur CI:",x); for(const x of b.filter(x=>!a.includes(x)))console.log("nur lokal:",x);
