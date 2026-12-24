# Prueft die secret- und stateful-Muster der Regeldatei gegen alle Bash-Befehle im Audit-Log
# (gewoehnliche Befehle, die Lead und Worker wirklich abgesetzt haben). Gibt fuer prints-Muster die
# getroffenen Befehle aus (gekuerzt), fuer value-Muster nur Zaehlungen. Fuehrt nichts aus.
import json, re, sys
pol = json.load(open(sys.argv[1]))
log = sys.argv[2]
pats = []
for i, e in enumerate(pol["secret"], 1):
    pats.append((i, e.get("kind"), e.get("label"), re.compile(e["pattern"])))
stall = re.compile("|".join("(?:%s)" % p for p in pol["stateful"]))
keys = {}
cmds = []
for line in open(log):
    try:
        r = json.loads(line)
    except Exception:
        continue
    for k in r:
        keys[k] = keys.get(k, 0) + 1
    if r.get("tool") == "Bash":
        c = r.get("what") or r.get("cmd_head")
        if isinstance(c, str):
            cmds.append((r.get("role"), r.get("event"), r.get("decision"), c))
if "--keys" in sys.argv:
    print(sorted(keys.items(), key=lambda x: -x[1])[:40])
    sys.exit()
uniq = {}
for role, ev, dec, c in cmds:
    uniq.setdefault(c, (role, ev, dec))
print("Bash-Zeilen:", len(cmds), "verschiedene Befehle:", len(uniq))
for i, kind, label, rx in pats:
    hits = [c for c in uniq if rx.search(c)]
    print("#%d %s (%s): %d Befehle" % (i, kind, label, len(hits)))
    if kind == "prints":
        for c in hits[:40]:
            print("    ", uniq[c], repr(c[:160]))
hits = [c for c in uniq if stall.search(c)]
print("stateful (alle): %d Befehle" % len(hits))
for c in hits[:60]:
    print("    ", uniq[c], repr(c[:160]))
