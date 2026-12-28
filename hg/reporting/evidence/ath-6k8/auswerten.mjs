// Wertet die Ausgabe einer Kette aus.
//   node auswerten.mjs <ausgabe.txt> [a=b ...]
// - Katalogbloecke KAT-<name>: Paare a=b gleich? Sonst die Unterschiede.
// - Schritt 1 S1-<name>: Zeilen 0153, 0155, 0156, 0161, 0164, 0165, Zahl true/Zeilen.
// - Abbrueche, ERROR-Zeilen, Meldungen mit 0161/0165.
import { readFileSync } from "node:fs";
const [datei, ...paare] = process.argv.slice(2);
const z = readFileSync(datei, "utf8").split("\n");
const kat = new Map(), s1 = new Map();
for (const l of z) {
  let m = l.match(/^KAT-([^|]+)\|(.*)$/);
  if (m) { if (!kat.has(m[1])) kat.set(m[1], []); kat.get(m[1]).push(m[2]); continue; }
  m = l.match(/^S1-([^|]+)\|(\d{4})\|(true|false|t|f)$/);
  if (m) { if (!s1.has(m[1])) s1.set(m[1], new Map()); s1.get(m[1]).set(m[2], m[3].startsWith("t")); }
}
for (const l of z) if (!/current transaction is aborted/.test(l) && /^(=== |ABBRUCH|psql:.*ERROR|ERROR)/.test(l) || /NOTICE:.*(0161|0165)/.test(l)) console.log(l.length > 260 ? l.slice(0, 260) + " …" : l);
for (const [name, m] of s1) {
  const t = [...m.values()].filter(Boolean).length;
  console.log(`Schritt 1 ${name}: ${["0153", "0155", "0156", "0161", "0164", "0165"].map((k) => `${k}=${m.get(k) ? "t" : "f"}`).join(" ")}; true ${t} von ${m.size}`);
}
for (const p of paare) {
  const [a, b] = p.split("=");
  // Ein Teil mit "/" vorn ist eine Katalogdatei (katalog.sql als psql -At,
  // eine Zeile je Objekt), z. B. katalog-vor-0165.txt.
  // Mehrzeilige Eintraege (Rumpf eines Kommentars o. ae.) stehen in der Datei
  // ueber mehrere Zeilen; in der Kette sind Zeilenumbrueche durch " ~ "
  // ersetzt. Eine Zeile ohne Kennung F|/P|/T|/G| vorn setzt die vorige fort.
  const datei = (f) => {
    const aus = [];
    for (const l of readFileSync(f, "utf8").replace(/\n$/, "").split("\n")) {
      if (/^[FPTG]\|/.test(l) || aus.length === 0) aus.push(l); else aus[aus.length - 1] += " ~ " + l;
    }
    return aus;
  };
  const lies = (x) => (x.startsWith("/") ? datei(x) : kat.get(x));
  const A = lies(a), B = lies(b);
  if (!A || !B) { console.log(`Katalog ${p}: Block fehlt (${a}: ${A?.length}, ${b}: ${B?.length})`); continue; }
  const sa = new Set(A), sb = new Set(B);
  const nurA = A.filter((x) => !sb.has(x)), nurB = B.filter((x) => !sa.has(x));
  console.log(`Katalog ${a} = ${b}: ${nurA.length + nurB.length === 0 ? "GLEICH" : "ANDERS"} (${A.length}/${B.length} Zeilen)`);
  for (const x of nurA) console.log(`   nur ${a}: ${x.slice(0, 200)}`);
  for (const x of nurB) console.log(`   nur ${b}: ${x.slice(0, 200)}`);
}
