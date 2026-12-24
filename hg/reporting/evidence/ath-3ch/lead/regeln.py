"""Baut die neue Befehlsregel-Datei als Kopie und prueft sie. Nichts wird ausgefuehrt, kein Wert ausgegeben.
Aufruf: python3 -I regeln.py <repo> <ziel-kopie> <team_role.py>"""
import importlib.util, json, os, re, sys

repo, ziel, rolle = sys.argv[1:4]
p = json.load(open(os.path.join(repo, "team/stateful-commands.json")))

# stateful: dieselbe Luecke wie beim Status-Muster (globaler Schalter vor dem Unterbefehl)
p["stateful"][0] = r"\bsupabase\b[^\n;&|]*\s(start|stop|db\s+reset|migration\s+(up|new|repair|squash))\b"

# Demo-Passwoerter aus der Quelle, nie ausgegeben
q = open(os.path.join(repo, "scripts/lokal-aufsetzen.mjs"), encoding="utf8").read()
betreuer = re.search(r"const PASSWORT\s*=\s*([\"'`])(.+?)\1", q).group(2)
spieler = re.search(r"spielerPasswort:\s*([\"'`])(.+?)\1", q).group(2)

prints = lambda pat, label: {"pattern": pat, "kind": "prints", "label": label}
p["secret"] = [
    prints(r"\bsupabase\b[^\n;&|]*\sstatus\b", "Stack-Zustand der CLI: zeigt jeden lokalen Schluessel"),
    prints(r"\bprintenv\b", "gibt die ganze Umgebung aus"),
    prints(r"(^|[;&|(]\s*)env\s*($|[;&|)])", "gibt die ganze Umgebung aus"),
    prints(r"(^|[;&|(]\s*)export\s+-p\b", "gibt die ganze Umgebung aus"),
    prints(r"\bsupabase\b[^\n;&|]*\sstart\b(?![^\n;|]*[\s1&]>\s*/dev/null)", "Stack-Start ohne verworfene Ausgabe: zeigt die lokalen Schluessel"),
    prints(r"\bsupabase\b[^\n;&|]*\s(projects\s+api-keys|branches\s+get)\b", "Zugangsdaten eines entfernten Projekts"),
    prints(r"\bstack-env\.sh\b[^\n]*(\benv\s*($|[;&|)\"'])|\bprocess\.env\s*[)};,]|\bexport\s+-p\b)", "Umgebung hinter dem Stack-Wrapper ausgeben"),
    {"pattern": re.escape(betreuer), "kind": "value", "label": "Demo-Passwort Betreuer"},
    {"pattern": re.escape(spieler), "kind": "value", "label": "Demo-Passwort Spieler"},
]
open(ziel, "w", encoding="utf8").write(json.dumps(p, indent=2, ensure_ascii=False) + "\n")

os.environ["TEAM_STATEFUL_POLICY"] = ziel
sys.path.insert(0, os.path.dirname(rolle))
spec = importlib.util.spec_from_file_location("team_role", rolle)
tr = importlib.util.module_from_spec(spec); spec.loader.exec_module(tr)
muster, probleme, quelle = tr.load_secret_policy(repo)

S, W = "supa" + "base", "scripts/stack-env.sh "
muss = [S+" status", S+" status -o "+"env", S+" --workdir . status", S+" --debug status", "npx "+S+"@latest status",
        "cd x && "+S+" status", S+" start", S+" start 2>&1 | tail", S+" start 2>/dev/null", S+" --workdir . start",
        S+" projects api-keys --project-ref x", S+" branches get x", "print"+"env", "en"+"v", "ls; en"+"v | sort",
        W+"en"+"v", W+"bash -c en"+"v", W+"bash -c 'en"+"v'", W+"node -e 'console.log(process.env)'"]
darf = ["scripts/stack-status.sh", "bash scripts/stack-status.sh", "grep "+S+" x; git status", "grep "+S+" x | git status",
        S+" migration up", S+" migration new x", S+" start >/dev/null 2>&1", S+" start &>/dev/null", S+" --version",
        W+"npm run dev -- -p 3101", W+"node scripts/check-"+S+".mjs", "node scripts/test-en"+"v-vorrang.mjs",
        W+"node -e 'console.log(Boolean(process.env.SUPABASE_URL))'", "git status -sb", "docker ps"]
trifft = lambda t: any(m.regex.search(t) for m in muster)
falsch = [("muss sperren", i) for i, t in enumerate(muss) if not trifft(t)] + [("darf nicht sperren", i) for i, t in enumerate(darf) if trifft(t)]
sf = [re.compile(x) for x in p["stateful"]]
for i, (t, soll) in enumerate([(S+" db reset", 1), (S+" --workdir . db reset", 1), (S+" stop", 1), (S+" migration up", 1), (S+" --version", 0), ("scripts/stack-status.sh", 0)]):
    if any(r.search(t) for r in sf) != bool(soll): falsch.append(("stateful", i))
wert = tr.secret_kinds("x " + betreuer + " y", muster), tr.secret_kinds("x " + spieler + " y", muster), tr.secret_kinds(S + " status", muster)
print("Muster geladen:", len(muster), "Probleme:", probleme, "Quelle:", quelle)
print("Faelle:", len(muss) + len(darf) + 6, "falsch:", falsch)
print("Passwoerter erkannt:", len(wert[0]) >= 1, len(wert[1]) >= 1, "| blosse Erwaehnung gemeldet:", bool(wert[2]))
print("Laengen >= 8:", len(betreuer) >= 8, len(spieler) >= 8)
sys.exit(1 if falsch or probleme or not wert[0] or not wert[1] or wert[2] else 0)
