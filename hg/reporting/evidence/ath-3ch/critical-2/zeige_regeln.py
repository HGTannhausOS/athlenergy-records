import json, sys
d = json.load(open(sys.argv[1]))
for k, v in d.items():
    if not isinstance(v, list):
        print(k, "=", repr(v)[:200])
        continue
    print("==", k, len(v))
    for i, e in enumerate(v):
        if isinstance(e, dict):
            kind = e.get("kind")
            pat = e.get("pattern", "")
            if kind == "value":
                pat = "<value, %d Zeichen>" % len(pat)
            print(" #%d kind=%s label=%r" % (i, kind, e.get("label")))
            print("    ", pat)
        else:
            print(" #%d str" % i, e)
