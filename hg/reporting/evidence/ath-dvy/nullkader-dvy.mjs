// Nullkader fuer die Tabelle Zyklus x Wellness (ath-dvy, critical Runde 1, Plan).
// Annahmen (nicht gemessen): Zyklus 28 Tage -> Phasen 5/9/7/7 Tage (lib/cyclePhases),
// 100 Tage Fenster, Person unveraendert: jedes Item = round(N(3, sd)), auf 1..7 begrenzt,
// Items untereinander mit Korrelation r (gemeinsamer Faktor). Eintrag taeglich oder mit
// Wahrscheinlichkeit p je Tag. Schwelle |Phase - Zyklusmittel| >= 0,5 wie tintColor.
// Zyklusmittel enthaelt die Phase selbst (wie der Code).
const PH = (d) => (d <= 5 ? 0 : d <= 14 ? 1 : d <= 21 ? 2 : 3);
let seed = 12345;
const rnd = () => { seed = (seed * 1103515245 + 12345) & 0x7fffffff; return seed / 0x7fffffff; };
const gauss = () => { let u = 0, v = 0; while (u === 0) u = rnd(); v = rnd(); return Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v); };
const clamp = (x) => Math.min(7, Math.max(1, Math.round(x)));

function lauf({ sd, r, p, K = 4000 }) {
  const zaehl = { item: 0, mittel: 0, summe: 0, zellen: 0, tabItemIrgend: 0, tabMittelIrgend: 0, tabSummeIrgend: 0, tabEinzelIrgend: 0 };
  for (let k = 0; k < K; k++) {
    const rows = [];
    for (let t = 0; t < 100; t++) {
      if (rnd() >= p) continue;
      const g = gauss();
      const it = [0, 1, 2, 3].map(() => clamp(3 + sd * (Math.sqrt(r) * g + Math.sqrt(1 - r) * gauss())));
      rows.push({ ph: PH((t % 28) + 1), it });
    }
    if (rows.length === 0) continue;
    const mean = (xs) => xs.reduce((a, b) => a + b, 0) / xs.length;
    const ovItem = mean(rows.map((x) => x.it[0]));
    const ovItems = [0, 1, 2, 3].map((j) => mean(rows.map((x) => x.it[j])));
    const ovMittel = mean(rows.map((x) => mean(x.it)));
    const ovSumme = ovMittel * 4;
    let irgendItem = false, irgendMittel = false, irgendSumme = false, irgendEinzel = false;
    for (let ph = 0; ph < 4; ph++) {
      const pr = rows.filter((x) => x.ph === ph);
      if (pr.length === 0) continue;
      zaehl.zellen++;
      const a = Math.abs(mean(pr.map((x) => x.it[0])) - ovItem) >= 0.5;
      const m = Math.abs(mean(pr.map((x) => mean(x.it))) - ovMittel) >= 0.5;
      const s = Math.abs(mean(pr.map((x) => mean(x.it) * 4)) - ovSumme) >= 0.5;
      const e = [0, 1, 2, 3].some((j) => Math.abs(mean(pr.map((x) => x.it[j])) - ovItems[j]) >= 0.5);
      zaehl.item += a; zaehl.mittel += m; zaehl.summe += s;
      irgendItem ||= a; irgendMittel ||= m; irgendSumme ||= s; irgendEinzel ||= e;
    }
    zaehl.tabItemIrgend += irgendItem; zaehl.tabMittelIrgend += irgendMittel; zaehl.tabSummeIrgend += irgendSumme; zaehl.tabEinzelIrgend += irgendEinzel;
  }
  const pc = (x, n) => (100 * x / n).toFixed(1) + " %";
  return {
    zelle_einzelfrage: pc(zaehl.item, zaehl.zellen),
    zelle_gesamt_mittel: pc(zaehl.mittel, zaehl.zellen),
    zelle_gesamt_summe_heute: pc(zaehl.summe, zaehl.zellen),
    tabelle_min1_gesamt_mittel: pc(zaehl.tabMittelIrgend, K),
    tabelle_min1_gesamt_summe_heute: pc(zaehl.tabSummeIrgend, K),
    tabelle_min1_einzelzelle_der_vier: pc(zaehl.tabEinzelIrgend, K),
  };
}

for (const sd of [0.7, 1.0, 1.5])
  for (const r of [0, 0.5])
    for (const p of [1, 3 / 7])
      console.log(JSON.stringify({ sd, r, eintrag_je_tag: +p.toFixed(2), ...lauf({ sd, r, p }) }));
