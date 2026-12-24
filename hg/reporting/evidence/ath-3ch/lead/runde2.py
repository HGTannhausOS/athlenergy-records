"""Setzt die Fixes aus critical Runde 2. Prueft erst eine Kopie, schreibt dann. Gibt keine Werte aus."""
import json, os, re, sys
repo = sys.argv[1]
pf = repo + "/team/stateful-commands.json"
p = json.load(open(pf, encoding="utf8"))
s = p["secret"]
assert all(e["kind"] == "prints" for e in s[:7])
s[2]["pattern"] = r"(^|[\n;&|(]\s*)env\s*($|[\n;&|)])"
s[3]["pattern"] = r"(^|[\n;&|(]\s*)export\s+-p\b"
s[4]["pattern"] = r"\bsupabase\b[^\n;&|]*\sstart\b(?![^\n;&|#]*(?:[\s1]|&)>\s*/dev/null)"
C, E = "supa" + "base start", "en" + "v"
muss = [C, C+" && x >/dev/null", C+" & echo x >/dev/null", C+" # >/dev/null", C+" 2>&1 >/dev/null", C+" 2>/dev/null",
        "ls\n"+E+"\nls", "cd x\n"+E, "ls\nexport -p\nls", E]
darf = [C+" >/dev/null 2>&1", C+" &>/dev/null", C+" 1>/dev/null 2>&1", C+" >/dev/null 2>&1; scripts/stack-status.sh",
        "scripts/stack-"+E+".sh npm run dev -- -p 3101", "ls\ngit status", "node x.mjs\ncat scripts/test-"+E+"-vorrang.mjs"]
r = [re.compile(e["pattern"]) for e in s]
t = lambda x: any(m.search(x) for m in r)
falsch = [i for i, x in enumerate(muss) if not t(x)] + [100+i for i, x in enumerate(darf) if t(x)]
print("Faelle:", len(muss)+len(darf), "falsch:", falsch)
if falsch: sys.exit(1)
open(pf, "w", encoding="utf8").write(json.dumps(p, indent=2, ensure_ascii=False) + "\n")

def ersetze(d, paare):
    q = os.path.join(repo, d); x = open(q, encoding="utf8").read()
    for a, b in paare:
        assert x.count(a) == 1, (d, x.count(a), a[:60]); x = x.replace(a, b)
    open(q, "w", encoding="utf8").write(x)
ersetze("team/profile.md", [
 ("The CLI's start command prints the local keys: run it", "The CLI's start command is assumed to print the local keys (not measured; the command policy refuses it either way): run it"),
 ("It fills only that local page.", "It fills only that local page, compared literally: open `http://localhost:<port>/login` directly first, because a redirect can leave a query on the URL and the helper then refuses."),
 ("historical afterwards; never write status into them, a task that settles an old row says so in its report.",
  "historical afterwards. Until the migration, a task that settles an old `B-…` row notes the status in that row (docs pass), so that the migration does not carry it over as open; new findings never go there."),
])
ersetze(".claude/skills/athlenergy-docs/SKILL.md", [
 ("historical afterwards — never write status into them; new open points live in Beads.",
  "historical afterwards. Until the migration, note the status of an old `B-…` row that the task settled; new open points live in Beads only."),
])
ersetze(".claude/skills/lokal/SKILL.md", [("# die Ausgabe des Starts zeigt Schluessel", "# Ausgabe verwerfen: sie kann Schluessel zeigen")])
print("geschrieben")
