# Wo treffen die value-Muster? Nur Dateinamen und Zaehlungen, nie ein Wert.
import json, re, subprocess, sys
pol = json.load(open("team/stateful-commands.json"))
vals = [(i, e["label"], re.compile(e["pattern"])) for i, e in enumerate(pol["secret"], 1) if e.get("kind") == "value"]
for i, l, rx in vals:
    p = rx.pattern
    print("#%d %s: Metazeichen ausser Backslash-Escapes: %s; re.escape-Form: %s" % (
        i, l, bool(re.search(r"(?<!\\)[.*+?()\[\]{}|^$]", p)), p == re.escape(re.sub(r"\\(.)", r"\1", p))))
files = subprocess.run(["git", "ls-files"], capture_output=True, text=True).stdout.split("\n")
for i, l, rx in vals:
    hit = []
    for f in files:
        if not f:
            continue
        try:
            t = open(f, encoding="utf-8", errors="ignore").read()
        except OSError:
            continue
        n = len(rx.findall(t))
        if n:
            hit.append((f, n))
    print("#%d %s: %d Dateien" % (i, l, len(hit)))
    for f, n in hit:
        print("    %s: %d" % (f, n))
gewoehnlich = ["git status", "git log --oneline -1", "node scripts/check.mjs", "npx next build", "bd ready",
               "cd /Users/lukaslue/.localgit/athlenergy", "scripts/stack-env.sh npm run dev -- -p 3101",
               "scripts/device-sign-in.sh web --page p1 --url http://localhost:3101/login --rolle trainer",
               "node scripts/ui/pruefe.mjs --basis http://localhost:3101", "athlenergy athlenergy-records",
               "demo demo_ Demo Testverein Trainer Spieler Passwort"]
for i, l, rx in vals:
    print("#%d trifft gewoehnliche Befehle:" % i, [g[:20] for g in gewoehnlich if rx.search(g)])
