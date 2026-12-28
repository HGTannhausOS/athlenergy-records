// Wie lange lebt ein Beginn hoechstens? Gemeldet am Berliner Tag D (fruehestens
// 00:00 Berlin), geloescht beim ersten Lauf um 00:05 UTC, an dem der Berliner
// Tag nach D liegt. Ueber zwei Jahre, je Tag; Minimum und Maximum, Winter und
// Sommer getrennt (ath-pz7.20, storage 2).
const berlinTag = (t) => new Intl.DateTimeFormat("sv-SE", { timeZone: "Europe/Berlin" }).format(t);
const offsetMin = (t) => { // Berlin minus UTC in Minuten
  const p = Object.fromEntries(new Intl.DateTimeFormat("en-US", { timeZone: "Europe/Berlin", hourCycle: "h23", year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit" }).formatToParts(t).map((x) => [x.type, x.value]));
  return (Date.UTC(+p.year, +p.month - 1, +p.day, +p.hour, +p.minute) - t) / 60000;
};
const erg = { winter: [], sommer: [] };
for (let d = Date.UTC(2026, 0, 1); d < Date.UTC(2028, 0, 1); d += 86400000) {
  const tag = new Date(d).toISOString().slice(0, 10); // Kalendertag D
  // Beginn des Berliner Tages D in UTC: suchen
  let start = d - 3 * 3600000;
  while (berlinTag(start) !== tag) start += 60000;
  // erster Lauf 00:05 UTC mit Berliner Tag > D
  let lauf = Date.UTC(new Date(start).getUTCFullYear(), new Date(start).getUTCMonth(), new Date(start).getUTCDate(), 0, 5);
  while (lauf <= start || berlinTag(lauf) <= tag) lauf += 86400000;
  const min = (lauf - start) / 60000;
  erg[offsetMin(start) === 60 ? "winter" : "sommer"].push([tag, min]);
}
const fmt = (m) => `${Math.floor(m / 60)} h ${String(m % 60).padStart(2, "0")} min`;
for (const [k, l] of Object.entries(erg)) {
  const ms = l.map((x) => x[1]);
  const max = Math.max(...ms), mn = Math.min(...ms);
  console.log(`${k}: ${l.length} Tage, laengste ${fmt(max)} (${l.filter((x) => x[1] === max).length} Tage, z. B. ${l.find((x) => x[1] === max)[0]}), kuerzeste ${fmt(mn)} (z. B. ${l.find((x) => x[1] === mn)[0]})`);
}
