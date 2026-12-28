// Rumpf einer Funktion aus einer bestimmten Migrationsdatei ziehen und den md5
// so bilden wie 0161: md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')).
// btrim(text) entfernt in Postgres nur Leerzeichen (nicht Zeilenumbrueche).
// Aufruf: node rumpf.mjs <datei> <funktion> [tausch]   (tausch: can_enter_player -> can_coach_player)
import fs from 'node:fs';
import crypto from 'node:crypto';
const [file, name, tausch] = process.argv.slice(2);
const sql = fs.readFileSync(file, 'utf8');
const re = new RegExp(`create\\s+(?:or\\s+replace\\s+)?function\\s+public\\.${name}\\s*\\([\\s\\S]*?\\bas\\s+(\\$[A-Za-z_]*\\$)([\\s\\S]*?)\\1`, 'gi');
let m, last = null;
while ((m = re.exec(sql))) last = m[2];
if (last === null) { console.log('nicht gefunden'); process.exit(1); }
let src = last;
if (tausch) src = src.split('can_enter_player').join('can_coach_player');
const norm = src.replace(/^ +| +$/g, '').replace(/\s+/g, ' ');
console.log(crypto.createHash('md5').update(norm).digest('hex'));
