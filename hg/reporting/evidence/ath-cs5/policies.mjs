// Replays create/drop policy and create function across migrations (approximate parser)
// and prints the final policies/functions that reference the staff helpers.
import fs from 'node:fs';
import path from 'node:path';
const dir = process.argv[2];
const upto = process.argv[3] || '9999';
const files = fs.readdirSync(dir).filter(f => f.endsWith('.sql') && f.slice(0, 4) <= upto).sort();
function splitStatements(sql) {
  // strip line comments
  sql = sql.split('\n').map(l => { const i = l.indexOf('--'); return i >= 0 ? l.slice(0, i) : l; }).join('\n');
  const out = []; let cur = ''; let inDollar = null; let inQuote = false;
  for (let i = 0; i < sql.length; i++) {
    const c = sql[i];
    if (!inQuote && sql[i] === '$') {
      const m = sql.slice(i).match(/^\$[A-Za-z_]*\$/);
      if (m) {
        if (inDollar === null) inDollar = m[0];
        else if (inDollar === m[0]) inDollar = null;
        cur += m[0]; i += m[0].length - 1; continue;
      }
    }
    if (inDollar === null && c === "'") inQuote = !inQuote;
    if (c === ';' && inDollar === null && !inQuote) { out.push(cur.trim()); cur = ''; continue; }
    cur += c;
  }
  if (cur.trim()) out.push(cur.trim());
  return out;
}
const policies = new Map(); // key table.name -> {file, cmd, text}
const funcs = new Map();
const H = /can_manage_player|can_coach_player|coaches_team|can_treat_player|manages_team|is_strict_admin|is_manager/;
for (const f of files) {
  const sql = fs.readFileSync(path.join(dir, f), 'utf8');
  const stmts = [];
  for (const st of splitStatements(sql)) {
    const dm = st.match(/^do\s*(\$[A-Za-z_]*\$)([\s\S]*)\1/i);
    if (dm) {
      for (const inner of splitStatements(dm[2])) stmts.push(inner.replace(/^(begin|declare[\s\S]*?begin)\s+/i, '').replace(/^(if [\s\S]*? then|else|elsif [\s\S]*? then)\s+/i, ''));
    } else stmts.push(st);
  }
  for (const st of stmts) {
    const s = st.replace(/\s+/g, ' ');
    let m;
    if ((m = s.match(/^create policy "?([\w]+)"? on (?:public\.)?"?(\w+)"?(.*)$/i))) {
      const cmdm = m[3].match(/\bfor (all|select|insert|update|delete)\b/i);
      policies.set(m[2] + '.' + m[1], { file: f, cmd: cmdm ? cmdm[1].toLowerCase() : 'all', text: m[3] });
    } else if ((m = s.match(/^drop policy (?:if exists )?"?([\w]+)"? on (?:public\.)?"?(\w+)"?/i))) {
      policies.delete(m[2] + '.' + m[1]);
    } else if ((m = s.match(/^drop table (?:if exists )?(?:public\.)?(\w+)/i))) {
      for (const k of [...policies.keys()]) if (k.startsWith(m[1] + '.')) policies.delete(k);
    } else if ((m = s.match(/^alter policy "?(\w+)"? on (?:public\.)?(\w+) (.*)$/i))) {
      const k = m[2] + '.' + m[1];
      if (policies.has(k)) policies.get(k).text += ' [ALTER in ' + f + '] ' + m[3]; else policies.set(k, { file: f, cmd: '?', text: '[ALTER only] ' + m[3] });
    } else if ((m = s.match(/^create (?:or replace )?function (?:public\.)?(\w+)\s*\(/i))) {
      funcs.set(m[1], { file: f, text: s });
    } else if ((m = s.match(/^drop function (?:if exists )?(?:public\.)?(\w+)/i))) {
      funcs.delete(m[1]);
    }
  }
}
const mode = process.argv[4] || 'policies';
if (mode === 'policies') {
  for (const [k, v] of [...policies].sort()) {
    const hm = v.text.match(/can_manage_player|can_coach_player|coaches_team|can_treat_player/g);
    if (!hm) continue;
    console.log(`${k}\t${v.cmd}\t${v.file}\t${[...new Set(hm)].join(',')}`);
  }
} else if (mode === 'funcs') {
  for (const [k, v] of [...funcs].sort()) {
    const hm = v.text.replace(/^create (or replace )?function \w+/i, '').match(/can_manage_player|can_coach_player|coaches_team|can_treat_player/g);
    if (!hm) continue;
    console.log(`${k}\t${v.file}\t${[...new Set(hm)].join(',')}`);
  }
} else if (mode === 'show') {
  const k = process.argv[5];
  console.log(JSON.stringify(policies.get(k) || funcs.get(k), null, 1));
} else if (mode === 'all') {
  for (const [k, v] of [...policies].sort()) console.log(`${k}\t${v.cmd}\t${v.file}\t${v.text.slice(0, 300)}`);
}
