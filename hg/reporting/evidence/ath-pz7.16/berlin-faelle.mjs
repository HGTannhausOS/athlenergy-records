// Rechnet die Testfaelle des Plans (ath-pz7.16, Backend 1) als UTC-Zeitpunkte nach.
// Aufruf je einmal mit TZ=UTC und TZ=Europe/Berlin: die Berliner Spalte muss gleich bleiben,
// die "alt"-Spalten zeigen, wann die heutigen Formen abweichen.
const berlin = (d) => {
  const p = Object.fromEntries(
    new Intl.DateTimeFormat("en-CA", { timeZone: "Europe/Berlin", year: "numeric", month: "2-digit", day: "2-digit" })
      .formatToParts(d)
      .map((x) => [x.type, x.value])
  );
  return `${p.year}-${p.month}-${p.day}`;
};
const lokal = (d) =>
  `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
const utc = (d) => d.toISOString().slice(0, 10);

const faelle = [
  ["Winter 23:30 Berlin", "2026-12-27T22:30:00Z"],
  ["Winter 00:30 Berlin", "2026-12-27T23:30:00Z"],
  ["Sommer 00:30 Berlin", "2026-07-01T22:30:00Z"],
  ["Sommer 01:30 Berlin", "2026-07-01T23:30:00Z"],
  ["Umstellung Maerz 00:30 Berlin (So 29.03.)", "2026-03-28T23:30:00Z"],
  ["Umstellung Maerz 01:59 Berlin", "2026-03-29T00:59:00Z"],
  ["Umstellung Maerz 03:00 Berlin (=01:00Z)", "2026-03-29T01:00:00Z"],
  ["Umstellung Okt 00:30 Berlin (So 25.10.)", "2026-10-24T22:30:00Z"],
  ["Umstellung Okt 02:30 Berlin, erstes Mal (CEST)", "2026-10-25T00:30:00Z"],
  ["Umstellung Okt 02:30 Berlin, zweites Mal (CET)", "2026-10-25T01:30:00Z"],
  ["Jahreswechsel 00:30 Berlin", "2026-12-31T23:30:00Z"],
  ["Jahreswechsel 23:59 Berlin 31.12.", "2026-12-31T22:59:00Z"],
];
console.log(`TZ=${process.env.TZ ?? "(unset)"} | Intl-Zone des Prozesses: ${Intl.DateTimeFormat().resolvedOptions().timeZone}`);
for (const [name, iso] of faelle) {
  const d = new Date(iso);
  const b = berlin(d), l = lokal(d), u = utc(d);
  console.log(`${name.padEnd(48)} ${iso}  berlin=${b}  lokal(dateKey/todayISO)=${l}${l !== b ? " ABW" : ""}  utc=${u}${u !== b ? " ABW" : ""}`);
}
// Falle: "0:30 Berlin" ohne Zone gebaut -> haengt von TZ ab
const ohneZone = new Date("2026-12-28T00:30:00");
console.log(`Falle: new Date("2026-12-28T00:30:00") = ${ohneZone.toISOString()} -> berlin=${berlin(ohneZone)}`);
// Winter- und Sommerzeit-Umstellung 2026 bestaetigen: Offset vor/nach
const off = (iso) => {
  const d = new Date(iso);
  const t = new Intl.DateTimeFormat("en-GB", { timeZone: "Europe/Berlin", hour: "2-digit", minute: "2-digit", hourCycle: "h23" }).format(d);
  return `${iso} -> ${t} Berlin`;
};
for (const iso of ["2026-03-29T00:59:00Z", "2026-03-29T01:00:00Z", "2026-10-25T00:59:00Z", "2026-10-25T01:00:00Z"]) console.log(off(iso));
