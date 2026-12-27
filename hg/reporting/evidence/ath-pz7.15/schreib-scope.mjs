// ============================================================
// KEIN SCHREIBVORGANG DARF STILL SCHEITERN.
//
// Zwei Teile:
//
//   TEIL 1  Erst loeschen, dann ungeprueft schreiben – in ganz src/.
//   TEIL 2  Kein verworfener Schreibaufruf in den Server-Aktionen
//           (src/**/*actions*.ts), auf dem Syntaxbaum.
//
// ------------------------------------------------------------
// TEIL 1 – DER VORFALL (v1.87.0). Im Massenauftrag der Blockansicht stand
//
//   await supabase.from("training_exercises").insert(rows);
//
// ohne Fehlerpruefung — und die Zieltage waren an dieser Stelle bereits
// GELEERT. Schlug das Schreiben fehl, sah der Trainer leere Tage und eine
// Erfolgsmeldung. Genau derselbe Fall stand seit v1.79.0 in
// `lib/plans/applyTemplate` als „der gefaehrlichste" vermerkt.
//
// Beim Check-up im September 2026 fanden sich zwoelf weitere Stellen dieser
// Art. Sie sind behoben; Teil 1 sorgt dafuer, dass die dreizehnte auffaellt,
// bevor sie live geht. Er gilt fuer ganz src/, auch lib/.
//
// ------------------------------------------------------------
// TEIL 2 – DIE GRENZE IST VERSCHOBEN (ath-pz7.15, 27.12.2026).
//
// Bis hierhin stand an dieser Stelle die bewusste Entscheidung, NICHT jeden
// ungeprueften Schreibvorgang zu pruefen: „ein fehlgeschlagenes `update`
// laesst den alten Wert stehen". Das stimmt fuer die Daten, aber nicht fuer
// den Menschen davor: Die Aktion meldete Erfolg, die Oberflaeche zeigte den
// neuen Wert, und nach dem Neuladen stand der alte da (ath-o4h: Umbenennen
// einer Mannschaft, ath-1p4). Vor dem Umbau zaehlte dieses Werkzeug in den
// Aktionsdateien die Zahl, die im Bericht von ath-pz7.15 steht.
//
// VERWORFEN heisst (Planpruefung ath-pz7.15, F4): das Ergebnis eines
// Schreibaufrufs – `.insert/.update/.upsert/.delete` auf einer Kette mit
// `.from(…)`, ausserdem `auth.admin.updateUserById/deleteUser/createUser` –
//   (a) wird nicht gebunden (`await sb.from(…).update(…)` als Anweisung),
//   (b) wird gebunden, aber sein `error` wird danach in der Funktion nie
//       gelesen (`const { data } = …`, `const { error } = …` ohne Leser,
//       `const r = …` ohne `r.error`),
//   (c) steht in einem `Promise.all`, dessen Ergebnis nicht geprueft wird.
// NICHT verworfen: per `return` oder Pfeil weitergereicht, in `mussKlappen`,
// `pruefe` oder `ersterFehler` gesteckt, in einen Schritt des Protokolls aus
// lib/actionGuard (`s.muss/lies/angelegt/geloescht/alle`), `.error` direkt
// gelesen. Ein Abfrage-Bauer in einer Variable (`let q = sb.from(…).delete();
// q = q.eq(…)`) wird ueber seine Leser weiterverfolgt.
//
// Warum Syntaxbaum und nicht Zeilen: Die Zeilenlogik von Teil 1 hat sich
// schon einmal selbst geblendet (siehe `anweisung` unten). Ein Schreibaufruf
// ueber sechs Zeilen mit anderem Client-Namen ist fuer den Baum derselbe.
//
// GRENZEN, BEWUSST: Bezeichner werden ueber den NAMEN innerhalb der Funktion
// verfolgt, nicht ueber Gueltigkeitsbereiche; ein gleichnamiger zweiter
// `error` in derselben Funktion zaehlt als Leser. Ein Ergebnis, das an eine
// andere als die drei Pruefhelfer uebergeben wird, gilt als verworfen – dann
// gehoert die Funktion in PRUEFER oder die Stelle in AUSNAHMEN.
// ============================================================

import ts from "typescript";
import { readFileSync, readdirSync } from "node:fs";
import { join, resolve } from "node:path";

// `--wurzel <ordner>` prueft eine Kopie statt des Repos (Gegenproben).
const argWurzel = process.argv.indexOf("--wurzel");
const root =
  argWurzel > 0 ? resolve(process.argv[argWurzel + 1]) : resolve(import.meta.dirname, "..");

const dateien = [];
const gehe = (d) => {
  for (const e of readdirSync(join(root, d), { withFileTypes: true })) {
    if (e.isDirectory()) gehe(join(d, e.name));
    else if (/\.(ts|tsx)$/.test(e.name)) dateien.push(join(d, e.name));
  }
};
gehe("src");

// ============================================================
// DIE ANWEISUNGSGRENZE — EINMAL, NICHT ZWEIMAL.
//
// Erster Versuch: rueckwaerts bis zu einer Zeile, die mit `const|let|await|…`
// beginnt. Das ging schief, sobald der Aufruf in `mussKlappen(` steckt: Die
// Zeile `await supabase…` DARIN faengt mit `await` an, der Rueckweg hielt dort
// an und sah das `mussKlappen(` darueber nie. Das Werkzeug meldete elf
// behobene Stellen als offen.
//
// Jetzt: rueckwaerts, solange die VORIGE Zeile die vorherige Anweisung nicht
// abschliesst. Eine Zeile, die auf `(` endet, schliesst nichts ab — also
// laeuft der Weg ueber `mussKlappen(` hinweg bis zur echten Grenze.
//
// Diese Funktion ist der Grund, warum der Selbsttest unten existiert: Sie ist
// die Stelle, an der sich das Werkzeug selbst blenden kann.
// ============================================================
const anweisung = (zeilen, i, von, bis) => {
  let a = i;
  while (a > von) {
    const vorige = zeilen[a - 1].trim();
    if (vorige === "" || /[;{}]$/.test(vorige)) break;
    a--;
  }
  let b = i;
  while (b < bis - 1 && !zeilen[b].trim().endsWith(";")) b++;
  return zeilen.slice(a, b + 1).join("\n");
};

/** Ist dieser Ausdruck geprueft? */
// `.muss(` usw.: das Schrittprotokoll aus lib/actionGuard, das per
// mussKlappen prueft (ath-pz7.15).
const geprueft = (stmt) =>
  /\berror\b|\bmussKlappen\b|\bpruefe\b|\bersterFehler\b|\.(muss|angelegt|geloescht)\(/.test(stmt);

const funde = [];
let funktionen = 0;

for (const f of dateien) {
  const zeilen = readFileSync(join(root, f), "utf8").split("\n");

  // Funktionsgrenzen grob: Zeilen, die auf Spaltentiefe 0 eine Funktion
  // eroeffnen. Das genuegt, weil die Fehlerlage IMMER innerhalb einer
  // Funktion liegt – ein delete in der einen und ein insert in der naechsten
  // ist kein Loeschen-dann-Schreiben.
  const starts = [];
  for (let i = 0; i < zeilen.length; i++)
    if (
      /^(export )?(async )?function |^export const \w+ = async|^const \w+ = async/.test(
        zeilen[i]
      )
    )
      starts.push(i);
  starts.push(zeilen.length);

  for (let k = 0; k < starts.length - 1; k++) {
    const von = starts[k];
    const bis = starts[k + 1];
    if (k < starts.length - 1) funktionen++;
    let loeschZeile = -1;

    for (let i = von; i < bis; i++) {
      const z = zeilen[i];
      if (/\.delete\(\)/.test(z)) loeschZeile = i;
      if (loeschZeile < 0) continue;
      if (!/\.(insert|upsert)\(/.test(z) || i <= loeschZeile) continue;

      const stmt = anweisung(zeilen, i, von, bis);

      // Nur Supabase-Aufrufe.
      if (!/\.from\(/.test(stmt)) continue;
      if (geprueft(stmt)) {
        loeschZeile = -1;
        continue;
      }
      funde.push({
        datei: f,
        zeile: i + 1,
        loesch: loeschZeile + 1,
        fn: zeilen[von].trim().slice(0, 64),
      });
      loeschZeile = -1; // je Funktion einmal melden
    }
  }
}

// ------------------------------------------------------------
// DER TEST MUSS SCHEITERN KOENNEN. Ein Skript, das nur ueber echten Code
// laeuft und dort nichts findet, beweist nicht, dass es etwas finden WUERDE.
// Deshalb hier ein Nachbau der Fehlerlage und einer der behobenen Fassung,
// durch dieselbe Erkennung geschickt.
// ------------------------------------------------------------
const erkenne = (quelle) => {
  const zeilen = quelle.split("\n");
  let loesch = -1;
  for (let i = 0; i < zeilen.length; i++) {
    if (/\.delete\(\)/.test(zeilen[i])) loesch = i;
    if (loesch < 0 || !/\.(insert|upsert)\(/.test(zeilen[i]) || i <= loesch) continue;
    const stmt = anweisung(zeilen, i, 0, zeilen.length);
    if (!/\.from\(/.test(stmt)) continue;
    return !geprueft(stmt);
  }
  return false;
};

const KAPUTT = `
async function copy() {
  await supabase.from("training_exercises").delete().eq("day_id", destId);
  await supabase
    .from("training_exercises")
    .insert(rows);
}`;

const BEHOBEN = `
async function copy() {
  mussKlappen(
    await supabase.from("training_exercises").delete().eq("day_id", destId),
    "Zieltag leeren"
  );
  mussKlappen(
    await supabase
      .from("training_exercises")
      .insert(rows),
    "Uebungen schreiben"
  );
}`;

const MIT_ERROR = `
async function copy() {
  await supabase.from("template_exercises").delete().eq("id", x);
  const { error } = await supabase
    .from("template_exercises")
    .insert(rows);
  if (error) return { ok: false, message: error.message };
}`;

let fail = 0;
let total = 0;
const check = (label, got, exp) => {
  total++;
  if (JSON.stringify(got) === JSON.stringify(exp)) return;
  fail++;
  console.error(`FAIL ${label}\n  erwartet ${JSON.stringify(exp)}  erhalten ${JSON.stringify(got)}`);
};

check("die kaputte Fassung wird erkannt", erkenne(KAPUTT), true);
check("die behobene Fassung nicht", erkenne(BEHOBEN), false);
check("eine eigene Fehlerpruefung genuegt ebenso", erkenne(MIT_ERROR), false);
check(
  "das Schrittprotokoll genuegt ebenso",
  erkenne(BEHOBEN.replace(/mussKlappen\(/g, "s.muss(")),
  false
);

// ============================================================
// TEIL 2 – DER SYNTAXBAUM.
// ============================================================

const SCHREIB = new Set(["insert", "update", "upsert", "delete"]);
const AUTH_SCHREIB = new Set(["updateUserById", "deleteUser", "createUser"]);
/** Funktionen, die ein Ergebnis pruefen (lib/db/schreiben). */
const PRUEFER = new Set(["mussKlappen", "pruefe", "ersterFehler"]);
/** Methoden des Schrittprotokolls aus lib/actionGuard (`s.muss(…)`), die per mussKlappen pruefen. */
const SCHRITT_METHODEN = new Set(["muss", "lies", "angelegt", "geloescht", "alle"]);

/** Enthaelt die Kette links vom Aufruf ein `.from(…)`? */
function hatFrom(n) {
  while (n) {
    if (ts.isCallExpression(n)) {
      const c = n.expression;
      if (ts.isPropertyAccessExpression(c) && c.name.text === "from") return true;
      n = c;
    } else if (ts.isPropertyAccessExpression(n) || ts.isParenthesizedExpression(n) || ts.isNonNullExpression(n)) {
      n = n.expression;
    } else return false;
  }
  return false;
}

function istSchreibaufruf(call) {
  const c = call.expression;
  if (!ts.isPropertyAccessExpression(c)) return false;
  const name = c.name.text;
  if (SCHREIB.has(name)) return hatFrom(c.expression);
  if (AUTH_SCHREIB.has(name)) {
    const admin = c.expression;
    return (
      ts.isPropertyAccessExpression(admin) &&
      admin.name.text === "admin" &&
      ts.isPropertyAccessExpression(admin.expression) &&
      admin.expression.name.text === "auth"
    );
  }
  return false;
}

const istFunktion = (n) =>
  ts.isFunctionDeclaration(n) ||
  ts.isFunctionExpression(n) ||
  ts.isArrowFunction(n) ||
  ts.isMethodDeclaration(n);

function umgebendeFunktion(n) {
  let p = n.parent;
  while (p && !istFunktion(p)) p = p.parent;
  return p;
}

/** Name der obersten Funktion der Datei, in der der Knoten steht. */
function aktionsName(n) {
  let p = n;
  let name = "(Datei)";
  while (p && !ts.isSourceFile(p)) {
    if (ts.isFunctionDeclaration(p) && p.name) name = p.name.text;
    else if (ts.isVariableDeclaration(p) && ts.isIdentifier(p.name) && p.initializer && istFunktion(p.initializer))
      name = p.name.text;
    else if (ts.isMethodDeclaration(p) && p.name && ts.isIdentifier(p.name)) name = p.name.text;
    p = p.parent;
  }
  return name;
}

/** Alle Bezeichner `name` im Rumpf von `fn` ausser `ausser`. */
function leser(fn, name, ausser) {
  const out = [];
  // critical-Probe: nur im Block der Deklaration, und keine anderen Deklarationen.
  let bereich = ausser;
  while (bereich && !ts.isBlock(bereich) && !ts.isSourceFile(bereich) && bereich !== fn) bereich = bereich.parent;
  const istDekl = (n) => {
    const p = n.parent;
    return (
      (ts.isBindingElement(p) && p.name === n) ||
      (ts.isVariableDeclaration(p) && p.name === n) ||
      (ts.isParameter(p) && p.name === n)
    );
  };
  const besuche = (n) => {
    if (ts.isIdentifier(n) && n.text === name && n !== ausser && !istDekl(n)) {
      out.push(n);
    }
    ts.forEachChild(n, besuche);
  };
  if (bereich) besuche(ausser ? bereich : fn.body ?? fn);
  else if (fn) besuche(fn.body ?? fn);
  return out;
}

// Schon verfolgte Leser: `q = q.eq(…)` fuehrte sonst im Kreis.
const verfolgt = new Set();

/** Wird der gebundene Name als Ergebnis geprueft? */
function bindungGeprueft(name, fn) {
  if (ts.isIdentifier(name)) {
    for (const r of leser(fn, name.text, name)) {
      if (verfolgt.has(r)) continue;
      verfolgt.add(r);
      const p = r.parent;
      // r.error
      if (ts.isPropertyAccessExpression(p) && p.expression === r && p.name.text === "error") return true;
      // Abfrage-Bauer in einer Variable: `let q = sb.from(…).delete(); q = q.eq(…);
      // const { error } = await q.select(…)` – die Kette geht am Leser weiter.
      if (
        ts.isPropertyAccessExpression(p) &&
        p.expression === r &&
        ts.isCallExpression(p.parent) &&
        p.parent.expression === p &&
        schicksal(p.parent) === null
      )
        return true;
      // mussKlappen(r, …)
      if (ts.isCallExpression(p) && p.arguments.includes(r) && pruefAufruf(p)) return true;
      // return r / () => r
      if (ts.isReturnStatement(p) || (ts.isArrowFunction(p) && p.body === r)) return true;
      // Ergebnisliste aus Promise.all: r.find((x) => x.error) …
      if (
        ts.isPropertyAccessExpression(p) &&
        p.expression === r &&
        /^(find|some|filter|every|map|flatMap|forEach)$/.test(p.name.text) &&
        ts.isCallExpression(p.parent) &&
        /\berror\b/.test(p.parent.arguments.map((a) => a.getText()).join(" "))
      )
        return true;
      // … oder for (const x of r) { if (x.error) … }
      if (ts.isForOfStatement(p) && p.expression === r && /\berror\b/.test(p.statement.getText())) return true;
      // Kurzform-Eigenschaft { antwort: r } in ersterFehler([...])
      if (inPruefAufruf(r)) return true;
    }
    return false;
  }
  if (ts.isObjectBindingPattern(name)) {
    for (const el of name.elements) {
      const prop = el.propertyName && ts.isIdentifier(el.propertyName) ? el.propertyName.text : null;
      const lokal = ts.isIdentifier(el.name) ? el.name.text : null;
      if ((prop ?? lokal) === "error" && lokal) return leser(fn, lokal, el.name).length > 0;
    }
    return false;
  }
  return false;
}

function anweisungVon(n) {
  let p = n;
  while (p && !ts.isSourceFile(p)) {
    if (ts.isStatement(p) && !ts.isBlock(p)) return p;
    p = p.parent;
  }
  return null;
}

const pruefAufruf = (call) =>
  (ts.isIdentifier(call.expression) && PRUEFER.has(call.expression.text)) ||
  (ts.isPropertyAccessExpression(call.expression) && SCHRITT_METHODEN.has(call.expression.name.text));

/** Steckt der Knoten (ueber Objekt- und Listenliterale) in einem Pruefaufruf? */
function inPruefAufruf(n) {
  let p = n.parent;
  let k = n;
  while (p) {
    if (ts.isCallExpression(p)) return p.arguments.includes(k) && pruefAufruf(p);
    if (
      ts.isPropertyAssignment(p) ||
      ts.isShorthandPropertyAssignment(p) ||
      ts.isObjectLiteralExpression(p) ||
      ts.isArrayLiteralExpression(p) ||
      ts.isAwaitExpression(p) ||
      ts.isParenthesizedExpression(p)
    ) {
      k = p;
      p = p.parent;
      continue;
    }
    return false;
  }
  return false;
}

const istPromiseAll = (call) =>
  ts.isCallExpression(call) &&
  ts.isPropertyAccessExpression(call.expression) &&
  ts.isIdentifier(call.expression.expression) &&
  call.expression.expression.text === "Promise" &&
  /^(all|allSettled)$/.test(call.expression.name.text);

/**
 * Wertet aus, was mit dem Ausdruck `n` geschieht. Ergebnis: null (geprueft
 * oder weitergereicht) oder ein Grund, warum er verworfen ist.
 * `index`: Platz in einem Promise.all-Feld, falls bekannt.
 */
function schicksal(n, index = null) {
  // Hoch durch die Kette: .eq(…).select(…), await, Klammern, ?:
  for (;;) {
    const p = n.parent;
    if (!p) return "kein Elternknoten";
    if (
      ts.isParenthesizedExpression(p) ||
      ts.isNonNullExpression(p) ||
      ts.isAsExpression(p) ||
      ts.isAwaitExpression(p) ||
      (ts.isSatisfiesExpression && ts.isSatisfiesExpression(p)) ||
      (ts.isConditionalExpression(p) && p.condition !== n)
    ) {
      n = p;
      continue;
    }
    if (ts.isPropertyAccessExpression(p) && p.expression === n) {
      const name = p.name.text;
      if (name === "error") return null;
      if (name === "throwOnError") return null;
      if (ts.isCallExpression(p.parent) && p.parent.expression === p) {
        if (name === "then") return /\berror\b/.test(p.parent.arguments.map((a) => a.getText()).join(" ")) ? null : "then ohne error";
        n = p.parent;
        continue;
      }
      return `nur .${name} gelesen`;
    }
    break;
  }
  const p = n.parent;
  if (ts.isExpressionStatement(p)) return "Anweisung ohne Auswertung";
  if (ts.isVoidExpression(p)) return "void";
  if (ts.isReturnStatement(p) || (ts.isArrowFunction(p) && p.body === n)) {
    const fn = ts.isArrowFunction(p) ? p : umgebendeFunktion(p);
    // In einem .map(…)/.forEach(…) geht das Ergebnis an die Liste, nicht an den Aufrufer.
    const auf = fn?.parent;
    if (auf && ts.isCallExpression(auf) && auf.arguments.includes(fn) && ts.isPropertyAccessExpression(auf.expression)) {
      const m = auf.expression.name.text;
      if (m === "forEach") return "in forEach";
      if (m === "map" || m === "flatMap") return schicksal(auf, null);
    }
    return null;
  }
  if (ts.isVariableDeclaration(p) && p.initializer === n) {
    let name = p.name;
    if (ts.isArrayBindingPattern(name)) {
      if (index === null) return "Promise.all-Ergebnis zerlegt, Platz unbekannt";
      const el = name.elements[index];
      if (!el || ts.isOmittedExpression(el)) return "Promise.all-Platz nicht gebunden";
      name = el.name;
    }
    return bindungGeprueft(name, umgebendeFunktion(p)) ? null : "gebunden, error nie gelesen";
  }
  if (ts.isBinaryExpression(p) && p.right === n && p.operatorToken.kind === ts.SyntaxKind.EqualsToken) {
    if (ts.isIdentifier(p.left)) return bindungGeprueft(p.left, umgebendeFunktion(p)) ? null : "zugewiesen, error nie gelesen";
    return "Zuweisung an Muster";
  }
  if (ts.isArrayLiteralExpression(p)) {
    const auf = p.parent;
    if (ts.isCallExpression(auf) && istPromiseAll(auf) && auf.arguments[0] === p)
      return schicksal(auf, p.elements.indexOf(n));
    if (inPruefAufruf(n)) return null;
    return "in einer Liste";
  }
  if (ts.isCallExpression(p) && p.arguments.includes(n)) {
    if (pruefAufruf(p)) return null;
    // Promise.all(ids.map(…)): das Feld kommt aus map, der Platz ist unbekannt.
    if (istPromiseAll(p) && p.arguments[0] === n) return schicksal(p, null);
    return `an ${p.expression.getText().slice(0, 30)} uebergeben`;
  }
  if (inPruefAufruf(n)) return null;
  return `unbekannte Lage (${ts.SyntaxKind[p.kind]})`;
}

/** Alle verworfenen Schreibaufrufe einer Quelle. */
export function verworfene(quelle, pfad = "probe.ts") {
  const sf = ts.createSourceFile(pfad, quelle, ts.ScriptTarget.Latest, true, ts.ScriptKind.TS);
  const out = [];
  const besuche = (n) => {
    if (ts.isCallExpression(n) && istSchreibaufruf(n)) {
      verfolgt.clear();
      const grund = schicksal(n);
      if (grund) {
        const { line } = sf.getLineAndCharacterOfPosition(n.getStart(sf));
        out.push({ zeile: line + 1, funktion: aktionsName(n), grund });
      }
    }
    ts.forEachChild(n, besuche);
  };
  besuche(sf);
  return out;
}

// ------------------------------------------------------------
// Selbsttest Teil 2: jede kaputte Form muss erkannt werden, jede heile nicht.
// ------------------------------------------------------------
const KAPUTT2 = {
  einzeilig: `async function a() { await supabase.from("t").update({ x: 1 }).eq("id", id); }`,
  mehrzeilig: `async function a() {
    await supabase
      .from("t")
      .delete()
      .eq("id", id);
  }`,
  fremderClient: `async function a() { await adminDb.from("t").insert(row); }`,
  promiseAll: `async function a() {
    await Promise.all([sb.from("a").update(x).eq("id", 1), sb.from("b").delete().eq("id", 2)]);
  }`,
  promiseAllMap: `async function a() {
    await Promise.all(ids.map((id) => sb.from("a").update({ x: 1 }).eq("id", id)));
  }`,
  gebundenOhneError: `async function a() {
    const { data } = await sb.from("t").insert(row).select("id").single();
    return data?.id;
  }`,
  errorNieGelesen: `async function a() {
    const { error } = await sb.from("t").upsert(row);
    return { ok: true, message: "" };
  }`,
  nameOhneError: `async function a() {
    const res = await sb.from("t").update(x).eq("id", 1).select("id");
    return { ok: true, n: res.data?.length };
  }`,
  authFrei: `async function a() { await admin.auth.admin.updateUserById(id, { ban_duration: "none" }); }`,
  forEach: `async function a() { ids.forEach((id) => sb.from("t").delete().eq("id", id)); }`,
  fremdeMethode: `async function a() { logger.info(await sb.from("t").insert(r)); }`,
  nurData: `async function a() { const x = (await sb.from("t").insert(r).select()).data; return x; }`,
  bauerOhneError: `async function a() {
    let q = sb.from("t").delete().eq("a", 1);
    if (n) q = q.eq("b", n);
    const { data } = await q.select("id");
    return data;
  }`,
};
const HEIL2 = {
  errorGelesen: `async function a() {
    const { error } = await sb.from("t").update(x).eq("id", 1);
    if (error) return { ok: false, message: error.message };
  }`,
  umbenannt: `async function a() {
    const { error: e1 } = await sb.from("t").delete().eq("id", 1);
    if (e1) throw e1;
  }`,
  mussKlappen: `async function a() {
    mussKlappen(
      await sb
        .from("t")
        .insert(rows),
      "schreiben"
    );
  }`,
  schrittprotokoll: `async function a() {
    return schreibAktion("a", async (s) => {
      const { data } = s.angelegt(await sb.from("t").insert(r).select("id").single(), "Mannschaft");
      s.geloescht(await sb.from("t").delete({ count: "exact" }).eq("id", 1), "Vorlage");
      return STILL;
    });
  }`,
  ersterFehler: `async function a() {
    const f = ersterFehler([{ antwort: await sb.from("t").delete().eq("id", 1), was: "x" }]);
  }`,
  zurueckgegeben: `function a() { return sb.from("t").update(x).eq("id", 1); }`,
  pfeil: `const a = () => sb.from("t").update(x).eq("id", 1);`,
  nameMitError: `async function a() {
    const res = await sb.from("t").update(x).eq("id", 1);
    if (res.error) throw new Error(res.error.message);
  }`,
  promiseAllGeprueft: `async function a() {
    const [r1, { error: e2 }] = await Promise.all([sb.from("a").update(x).eq("id", 1), sb.from("b").delete().eq("id", 2)]);
    if (r1.error || e2) return { ok: false, message: "x" };
  }`,
  promiseAllListe: `async function a() {
    const res = await Promise.all(ids.map((id) => sb.from("a").update({ x: 1 }).eq("id", id)));
    const fehler = res.find((r) => r.error);
  }`,
  authGeprueft: `async function a() {
    const { error } = await admin.auth.admin.deleteUser(id);
    if (error) return { ok: false, message: error.message };
  }`,
  keinSupabase: `async function a() { map.delete(k); set.delete(k); }`,
  direktesError: `async function a() { const e = (await sb.from("t").insert(r)).error; if (e) throw e; }`,
  bauerGeprueft: `async function a() {
    let q = sb.from("t").delete().eq("a", 1);
    if (n) q = q.eq("b", n);
    const { data, error } = await q.select("id");
    if (error) return { ok: false, message: error.message };
  }`,
};
for (const [name, q] of Object.entries(KAPUTT2))
  check(`Teil 2 erkennt kaputte Form „${name}"`, verworfene(q).length > 0, true);
for (const [name, q] of Object.entries(HEIL2))
  check(`Teil 2 laesst heile Form „${name}" durch`, verworfene(q), []);
check("Promise.all zaehlt beide Aufrufe", verworfene(KAPUTT2.promiseAll).length, 2);

// ------------------------------------------------------------
// AUSNAHMEN: Datei, Funktion, Anzahl, Grund. Stimmt die Anzahl nicht genau
// (auch: keine Stelle mehr da), ist der Test rot – eine ueberfluessige
// Ausnahme darf nicht stehen bleiben und spaeter eine neue Stelle decken.
// ------------------------------------------------------------
const AUSNAHMEN = [];

const aktionsDateien = dateien.filter((d) => /actions[^/]*\.ts$/.test(d));
const verworfen = [];
for (const d of aktionsDateien) {
  for (const v of verworfene(readFileSync(join(root, d), "utf8"), d)) verworfen.push({ datei: d, ...v });
}

const offen = [];
for (const a of AUSNAHMEN) {
  const treffer = verworfen.filter((v) => v.datei === a.datei && v.funktion === a.funktion);
  total++;
  if (treffer.length !== a.anzahl) {
    fail++;
    console.error(
      `FAIL Ausnahme ${a.datei} ${a.funktion}: erwartet ${a.anzahl} Stelle(n), gefunden ${treffer.length}` +
        `\n  Ausnahme anpassen oder streichen.`
    );
  }
}
for (const v of verworfen) {
  if (!AUSNAHMEN.some((a) => a.datei === v.datei && a.funktion === v.funktion)) offen.push(v);
}

// ------------------------------------------------------------
// UND JETZT DER ECHTE CODE.
// ------------------------------------------------------------
total++;
if (funde.length > 0) {
  fail++;
  console.error(
    `FAIL ${funde.length} Stelle(n) loeschen-dann-ungeprueft-schreiben:`
  );
  for (const x of funde)
    console.error(
      `  ${x.datei}:${x.zeile}  (delete in Z.${x.loesch})\n      ${x.fn}`
    );
  console.error(
    `\n  Behebung: den Schreibvorgang in mussKlappen(...) aus @/lib/db/schreiben` +
      `\n  wickeln, oder { error } lesen und zurueckgeben.`
  );
}

total++;
if (offen.length > 0) {
  fail++;
  const nachDatei = new Map();
  for (const v of offen) nachDatei.set(v.datei, (nachDatei.get(v.datei) ?? 0) + 1);
  console.error(
    `FAIL ${offen.length} verworfene(r) Schreibaufruf(e) in ${nachDatei.size} Aktionsdatei(en):`
  );
  for (const v of offen) console.error(`  ${v.datei}:${v.zeile}  ${v.funktion}  – ${v.grund}`);
  console.error(
    `\n  Behebung: { error } lesen und melden, oder mussKlappen(...) in guard(...)` +
      `\n  aus @/lib/actionGuard; Ausnahme nur mit Grund in AUSNAHMEN.`
  );
}

console.log(
  fail === 0
    ? `OK – ${total} Pruefungen gruen (${dateien.length} Dateien, ${funktionen} Funktionen; ${aktionsDateien.length} Aktionsdateien, ${AUSNAHMEN.length} Ausnahmen).`
    : `${fail} von ${total} Pruefungen fehlgeschlagen.`
);
process.exit(fail === 0 ? 0 : 1);
