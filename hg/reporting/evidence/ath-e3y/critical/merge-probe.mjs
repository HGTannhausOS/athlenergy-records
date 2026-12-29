// Abschrift von zusammenfuehren (FreigabenZuruecknehmen.tsx:71-94, Stand 835047a), nur zum Nachrechnen.
const FREIGABE_KATEGORIEN = ["detail", "contraceptive", "insights"];
const keyVon = (s, c) => `${s}:${c}`;
function zusammenfuehren(alt, neu, behalten) {
  const ergebnis = neu.map((p) => ({ ...p, kategorien: [...p.kategorien] }));
  for (const p of alt) {
    const da = ergebnis.find((e) => e.staffId === p.staffId);
    const fehlt = p.kategorien.filter((c) => behalten(keyVon(p.staffId, c)) && !da?.kategorien.includes(c));
    if (fehlt.length === 0) continue;
    if (da) {
      da.kategorien = FREIGABE_KATEGORIEN.filter((c) => da.kategorien.includes(c) || fehlt.includes(c));
    } else {
      const stelle = ergebnis.findIndex((e) => e.staffId.localeCompare(p.staffId) > 0);
      ergebnis.splice(stelle === -1 ? ergebnis.length : stelle, 0, { ...p, kategorien: FREIGABE_KATEGORIEN.filter((c) => fehlt.includes(c)) });
    }
  }
  return ergebnis;
}
const P = (id, ...k) => ({ staffId: id, name: "Gleich", rolle: "physio", kategorien: k });
const flach = (l) => l.flatMap((p) => p.kategorien.map((c) => keyVon(p.staffId, c))).join(" ");
const faelle = [
  ["Person mit drei, mittlere zurueck", [P("a", "detail", "contraceptive", "insights")], [P("a", "detail", "insights")], ["a:contraceptive"]],
  ["erste Person ganz zurueck", [P("a", "detail"), P("b", "detail")], [P("b", "detail")], ["a:detail"]],
  ["erste und letzte zurueck, nur mittlere geliefert", [P("a", "detail"), P("b", "detail"), P("c", "insights")], [P("b", "detail")], ["a:detail", "c:insights"]],
  ["alles zurueck, nichts geliefert", [P("a", "detail"), P("b", "insights")], [], ["a:detail", "b:insights"]],
  ["unbestaetigte Zeile nicht mehr geliefert", [P("a", "detail", "insights")], [P("a", "insights")], []],
  ["zurueckgenommen UND wieder geliefert (neu erteilt)", [P("a", "detail")], [P("a", "detail")], ["a:detail"]],
  ["neue Zeile am Limit, erscheint vor vorhandener", [P("b", "contraceptive")], [P("b", "detail", "contraceptive")], []],
];
for (const [name, alt, neu, zur] of faelle) {
  const z = new Set(zur);
  const r1 = zusammenfuehren(alt, neu, (k) => z.has(k));
  const r2 = zusammenfuehren(r1, neu, (k) => z.has(k));
  console.log(name.padEnd(52), "|", flach(alt).padEnd(40), "->", flach(r1).padEnd(40), "| idempotent:", flach(r1) === flach(r2));
}
// UUID-Reihenfolge: localeCompare gegen Bytefolge (Postgres uuid-Ordnung = Hex-Bytes)
const ids = Array.from({ length: 2000 }, () => crypto.randomUUID());
const a = [...ids].sort((x, y) => x.localeCompare(y));
const b = [...ids].sort();
console.log("localeCompare == Bytefolge fuer 2000 UUIDs:", a.every((x, i) => x === b[i]));
