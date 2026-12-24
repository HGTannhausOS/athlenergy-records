"""Zaehlt Treffer der value-Muster. Gibt nie ein Muster oder einen Treffer aus."""
import json, re, subprocess, sys
repo = sys.argv[1]
pol = json.load(open(repo + "/team/stateful-commands.json"))["secret"]
werte = [(i, e["label"], re.compile(e["pattern"])) for i, e in enumerate(pol, 1) if isinstance(e, dict) and e.get("kind") == "value"]
dateien = subprocess.run(["git", "-C", repo, "ls-files"], capture_output=True, text=True).stdout.split("\n")
for i, label, r in werte:
    treffer = {}
    for d in dateien:
        try: n = len(r.findall(open(repo + "/" + d, encoding="utf8").read()))
        except Exception: continue
        if n: treffer[d] = n
    print(f"#{i} {label}: Dateinamen {sum(bool(r.search(d)) for d in dateien)}, Dateien mit Treffer {len(treffer)}: {treffer}")
for d in sys.argv[2:]:
    t = open(d, encoding="utf8").read()
    print(d.rsplit("/", 1)[-1], [len(r.findall(t)) for _, _, r in werte])
