# Ersetzt in der KOPIE das Start-Muster durch den Vorschlag (Ausnahme stoppt an & und #).
import json, sys
p = sys.argv[1]
d = json.load(open(p))
for e in d["secret"]:
    if isinstance(e, dict) and e.get("label", "").startswith("Stack-Start"):
        e["pattern"] = r"\bsupabase\b[^\n;&|]*\sstart\b(?![^\n;&|#]*(?:[\s1]|&)>\s*/dev/null)"
        print("gesetzt")
json.dump(d, open(p, "w"), indent=2, ensure_ascii=False)
