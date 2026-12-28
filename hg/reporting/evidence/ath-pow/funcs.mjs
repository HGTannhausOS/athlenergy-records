// Letzte Fassung jeder Funktion nach Wiedergabe der Migrationen (Naeherung),
// gefiltert: security definer und schreibend (insert/update/delete/truncate im Rumpf).
// Aufruf: node funcs.mjs <migrations-ordner> [name]
import fs from 'node:fs';
import path from 'node:path';
const dir = process.argv[2];
const only = process.argv[3];
const files = fs.readdirSync(dir).filter(f => f.endsWith('.sql')).sort();
const funcs = new Map();
const re = /create\s+(?:or\s+replace\s+)?function\s+(?:public\.)?"?(\w+)"?\s*\(([\s\S]*?)\)\s*returns[\s\S]*?as\s+(\$[A-Za-z_]*\$)([\s\S]*?)\3/gi;
for (const f of files) {
  const sql = fs.readFileSync(path.join(dir, f), 'utf8');
  let m;
  re.lastIndex = 0;
  while ((m = re.exec(sql))) {
    const head = sql.slice(m.index, m.index + m[0].length - m[4].length - 2 * m[3].length);
    const tail = sql.slice(m.index + m[0].length, m.index + m[0].length + 200);
    const secdef = /security\s+definer/i.test(head) || /^\s*[^;]*security\s+definer/i.test(tail);
    const key = m[1] + '(' + m[2].replace(/\s+/g, ' ').trim().slice(0, 80) + ')';
    funcs.set(m[1], { key, file: f, secdef, body: m[4] });
  }
  for (const d of sql.matchAll(/drop\s+function\s+(?:if\s+exists\s+)?(?:public\.)?(\w+)/gi)) {
    // nur loeschen, wenn das drop nach der letzten Definition in dieser Datei steht
    const name = d[1];
    const lastDef = sql.toLowerCase().lastIndexOf('function public.' + name.toLowerCase());
    if (d.index > lastDef) funcs.delete(name);
  }
}
for (const [name, v] of [...funcs].sort()) {
  if (only) { if (name === only) console.log(v.file + '\n' + v.body); continue; }
  const b = v.body.replace(/--.*$/gm, '');
  const writes = [...new Set((b.match(/\b(insert\s+into|update\s+public\.\w+|update\s+\w+\s+set|delete\s+from|truncate)\b[^;(]{0,40}/gi) || []).map(s => s.replace(/\s+/g, ' ').trim()))];
  if (!v.secdef || writes.length === 0) continue;
  const checks = [...new Set(b.match(/can_\w+|coaches_team|is_\w+admin\w*|is_admin|is_athletic_trainer|is_trainer|is_physio|auth\.uid\(\)|role(?:::text)?\s*(?:=|in)\s*[^\n]{0,60}/g) || [])];
  console.log(`${name}\t${v.file}\tschreibt: ${writes.join(' | ')}\tprueft: ${checks.join(', ')}`);
}
