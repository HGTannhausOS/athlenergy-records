# Gibt eine Datei oder einen git diff aus, mit den value-Mustern der Regeldatei und jedem
# String-Literal neben "passwort"/"PW" maskiert. Aufruf: maskiert.py datei <pfad> | maskiert.py diff <a..b> <pfad>
import json, re, subprocess, sys
pol = json.load(open("team/stateful-commands.json"))
vals = [re.compile(e["pattern"]) for e in pol["secret"] if isinstance(e, dict) and e.get("kind") == "value"]
if sys.argv[1] == "datei":
    text = open(sys.argv[2], encoding="utf-8").read()
    lines = text.split("\n")
    a = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    b = int(sys.argv[4]) if len(sys.argv) > 4 else len(lines)
    out = "\n".join("%5d  %s" % (i, lines[i - 1]) for i in range(a, min(b, len(lines)) + 1))
else:
    out = subprocess.run(["git", "diff", sys.argv[2], "--", sys.argv[3]], capture_output=True, text=True).stdout
for rx in vals:
    out = rx.sub("<WERT>", out)
out = re.sub(r'((?i:passwort|_PW|pw)\w*\s*[:=]\s*)(["\'`])[^"\'`]*\2', r"\1\2<maskiert>\2", out)
print(out)
