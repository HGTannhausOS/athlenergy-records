// ath-pz7.15, Durchgang 2: Was geschieht mit dem Ergebnis einer Server-Aktion bei
// jedem Aufrufer in Komponenten und Seiten? Auf dem Syntaxbaum UND mit dem
// Typprüfer, nicht mit Textsuche. Aufruf: node aufrufer-ast.mjs <Wurzel des Repos>
//
// Je Aufruf einer exportierten Funktion aus einer `*actions*.ts` (ausserhalb der
// Aktionsdateien):
//   Rückgabetyp  – `ergebnis` (hat ein Feld `ok`), `daten` (alles andere), `void`.
//   Schicksal    – `verworfen` (Anweisung ohne Auswertung, void, Rückgabe ins Leere,
//                  gebundene Variable nie gelesen, `.then` ohne Auswertung),
//                  `hook` (als Funktion an run/melde des Hooks), `gelesen:<w>`
//                  (die Variable wird gelesen: `ok`/`message`/…),
//                  `weitergereicht` (Rückgabe der umgebenden Funktion, Ziel von Hand
//                  zu prüfen), `unklar:<Art>`.
// Dazu: Verweise auf eine Aktion ohne Aufruf (z. B. `action={fn}`), Art `verweis`.
import { createRequire } from "node:module";
import { join, relative } from "node:path";

const wurzel = process.argv[2];
const require = createRequire(join(wurzel, "package.json"));
const ts = require("typescript");

const cfgPfad = join(wurzel, "tsconfig.json");
const cfg = ts.readConfigFile(cfgPfad, ts.sys.readFile);
const geparst = ts.parseJsonConfigFileContent(cfg.config, ts.sys, wurzel);
const programm = ts.createProgram(geparst.fileNames, geparst.options);
const pruefer = programm.getTypeChecker();

// `*actions*.ts` wörtlich; "actionGuard.ts" gehört NICHT dazu (erste Fassung
// nahm es mit und zeigte Hilfsfunktionen als Aktionen).
const istAktionsdatei = (p) => /actions[^/]*\.ts$/.test(p);
const rel = (p) => relative(wurzel, p);

// Hook-Funktionen, die ihr Argument selbst auswerten (useActionResult.run).
const HOOK = new Set(["run", "melde", "ausfuehren"]);

function rueckgabeArt(call) {
  let t = pruefer.getTypeAtLocation(call);
  // Promise<T> -> T
  const aw = pruefer.getAwaitedType ? pruefer.getAwaitedType(t) : null;
  if (aw) t = aw;
  if (t.flags & ts.TypeFlags.Void || t.flags & ts.TypeFlags.Undefined) return "void";
  const teile = t.isUnion() ? t.types : [t];
  const hatOk = teile.some((x) => x.getProperty && x.getProperty("ok"));
  return hatOk ? "ergebnis" : "daten";
}

function ohneHuelle(n) {
  let p = n.parent;
  let k = n;
  while (
    p &&
    (ts.isParenthesizedExpression(p) ||
      ts.isAwaitExpression(p) ||
      ts.isAsExpression(p) ||
      ts.isNonNullExpression(p) ||
      // `bedingung ? a() : b()`: das Schicksal des Zweigs ist das der ganzen Bedingung
      (ts.isConditionalExpression(p) && p.condition !== k))
  ) {
    k = p;
    p = p.parent;
  }
  return [k, p];
}

function lesen(name, ausser, scope) {
  const arten = new Set();
  let refs = 0;
  const gehe = (n) => {
    if (ts.isIdentifier(n) && n.text === name && n !== ausser) {
      refs++;
      const p = n.parent;
      if (ts.isPropertyAccessExpression(p) && p.expression === n) arten.add(p.name.text);
      else arten.add("<ganz>");
    }
    ts.forEachChild(n, gehe);
  };
  gehe(scope);
  return { refs, arten };
}

function umgebende(n) {
  let p = n.parent;
  while (p && !ts.isSourceFile(p)) {
    if (
      ts.isFunctionDeclaration(p) ||
      ts.isArrowFunction(p) ||
      ts.isFunctionExpression(p) ||
      ts.isMethodDeclaration(p)
    )
      return p;
    p = p.parent;
  }
  return null;
}

function schicksal(call) {
  const [k, p] = ohneHuelle(call);
  if (!p) return "unklar:keinElternteil";
  if (ts.isExpressionStatement(p)) return "verworfen:Anweisung";
  if (ts.isVoidExpression(p)) return "verworfen:void";
  if (ts.isVariableDeclaration(p) && p.initializer === k) {
    if (ts.isIdentifier(p.name)) {
      const fn = umgebende(p) ?? p.getSourceFile();
      const { refs, arten } = lesen(p.name.text, p.name, fn);
      if (refs === 0) return "verworfen:gebunden,nie gelesen";
      // Nur `ok` gelesen: der Misserfolg hat keinen Text, von Hand ansehen.
      if (arten.has("ok") && !arten.has("message") && !arten.has("<ganz>"))
        return `nurOk:${[...arten].join(",")}`;
      return `gelesen:${[...arten].join(",")}`;
    }
    if (ts.isObjectBindingPattern(p.name)) {
      const namen = p.name.elements.map((e) => (e.propertyName ?? e.name).getText());
      return `gelesen:{${namen.join(",")}}`;
    }
    return "unklar:Muster";
  }
  if (ts.isBinaryExpression(p) && p.right === k) {
    if (ts.isIdentifier(p.left)) {
      const fn = umgebende(p) ?? p.getSourceFile();
      const { refs, arten } = lesen(p.left.text, p.left, fn);
      return refs === 0 ? "verworfen:zugewiesen,nie gelesen" : `gelesen:${[...arten].join(",")}`;
    }
    return "unklar:Zuweisung";
  }
  if (ts.isPropertyAccessExpression(p) && p.expression === k) {
    // `(await a()).ok`, `a().then(...)`
    if (p.name.text === "then" || p.name.text === "catch" || p.name.text === "finally")
      return "unklar:then (von Hand)";
    return `gelesen:${p.name.text}`;
  }
  if (ts.isReturnStatement(p) || (ts.isArrowFunction(p) && p.body === k)) {
    const fn = ts.isArrowFunction(p) ? p : umgebende(p);
    const auf = fn?.parent;
    if (auf && ts.isCallExpression(auf) && auf.arguments.includes(fn)) {
      const c = auf.expression;
      const nm = ts.isIdentifier(c) ? c.text : ts.isPropertyAccessExpression(c) ? c.name.text : "";
      if (HOOK.has(nm)) return "hook";
      return `weitergereicht:an ${nm || "?"}(…)`;
    }
    // `() => aktion()` als Attributwert (onClick={() => aktion()}) -> verworfen
    if (auf && (ts.isJsxExpression(auf) || ts.isJsxAttribute(auf)))
      return "verworfen:Ereignisfunktion gibt weg";
    return "weitergereicht:Rückgabe";
  }
  if (ts.isCallExpression(p) && p.arguments.includes(k)) {
    const c = p.expression;
    const nm = ts.isIdentifier(c) ? c.text : ts.isPropertyAccessExpression(c) ? c.name.text : "?";
    if (ts.isPropertyAccessExpression(c) && c.expression.getText() === "Promise" && c.name.text === "all")
      return "unklar:Promise.all";
    return `weitergereicht:Argument von ${nm}`;
  }
  if (ts.isArrayLiteralExpression(p)) return "unklar:Array (Promise.all?)";
  return `unklar:${ts.SyntaxKind[p.kind]}`;
}

// 1. Aktionen sammeln: exportierte Funktionen der Aktionsdateien
const aktionen = new Map(); // Symbol -> {name, datei}
for (const sf of programm.getSourceFiles()) {
  if (sf.isDeclarationFile) continue;
  const p = rel(sf.fileName);
  if (!p.startsWith("src/") || !istAktionsdatei(p) || p.endsWith(".tsx")) continue;
  const modul = pruefer.getSymbolAtLocation(sf);
  if (!modul) continue;
  for (const ex of pruefer.getExportsOfModule(modul)) {
    const echt = ex.flags & ts.SymbolFlags.Alias ? pruefer.getAliasedSymbol(ex) : ex;
    const d = echt.declarations?.[0];
    if (d && (ts.isFunctionDeclaration(d) || ts.isVariableDeclaration(d)))
      aktionen.set(echt, { name: ex.name, datei: p });
  }
}

// 2. Aufrufer durchsuchen
const zeilen = [];
for (const sf of programm.getSourceFiles()) {
  if (sf.isDeclarationFile) continue;
  const p = rel(sf.fileName);
  if (!p.startsWith("src/") || istAktionsdatei(p) && !p.endsWith(".tsx")) continue;
  const gehe = (n) => {
    if (ts.isIdentifier(n)) {
      let sym = pruefer.getSymbolAtLocation(n);
      if (sym && sym.flags & ts.SymbolFlags.Alias) sym = pruefer.getAliasedSymbol(sym);
      const a = sym && aktionen.get(sym);
      const par = n.parent;
      const istImport = ts.isImportSpecifier(par) || ts.isImportClause(par);
      if (a && !istImport) {
        const { line } = sf.getLineAndCharacterOfPosition(n.getStart());
        if (ts.isCallExpression(par) && par.expression === n) {
          zeilen.push({
            ort: `${p}:${line + 1}`,
            name: a.name,
            art: rueckgabeArt(par),
            schicksal: schicksal(par),
          });
        } else {
          zeilen.push({ ort: `${p}:${line + 1}`, name: a.name, art: "?", schicksal: `verweis:${ts.SyntaxKind[par.kind]}` });
        }
      }
    }
    ts.forEachChild(n, gehe);
  };
  gehe(sf);
}

zeilen.sort((x, y) => x.ort.localeCompare(y.ort, "de", { numeric: true }));
for (const z of zeilen) console.log(`${z.ort}\t${z.name}\t${z.art}\t${z.schicksal}`);
const zaehl = {};
for (const z of zeilen) {
  const k = `${z.art}/${z.schicksal.split(":")[0]}`;
  zaehl[k] = (zaehl[k] ?? 0) + 1;
}
console.log(`\n${aktionen.size} Aktionen, ${zeilen.length} Stellen`);
for (const [k, v] of Object.entries(zaehl).sort()) console.log(`  ${k}: ${v}`);
