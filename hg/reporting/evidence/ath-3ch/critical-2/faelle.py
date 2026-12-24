# Einzelfaelle gegen die prints-Muster der Regeldatei (nur Abgleich, nichts ausgefuehrt).
import json, re, sys
pol = json.load(open(sys.argv[1] if len(sys.argv) > 1 else "team/stateful-commands.json"))
pats = [(i, e["label"], re.compile(e["pattern"])) for i, e in enumerate(pol["secret"], 1) if e.get("kind") == "prints"]
S = "supa" + "base"
faelle = [
    # Start: Ausgabe bleibt im Terminal, Ausnahme greift trotzdem?
    S + " start # >/dev/null",
    S + " start & echo x >/dev/null",
    S + " start 2>&1 >/dev/null",
    S + " start --ignore-health-check >/dev/null",
    S + " start -x studio > /dev/null 2>&1",
    # gewoehnliche Befehle, die nicht gesperrt sein sollten
    S + " start --help",
    S + " status --help",
    "git -C " + S + " status",
    "git diff --stat c096bbf..c6bff1a -- " + S + "/ scripts/stack-status.sh",
    "bd list --label " + S + " --status open",
    "grep -rn " + S + " docs/grosses-update.md",
    "node scripts/check.mjs stack-skripte",
    "scripts/stack-env.sh node scripts/test-env-vorrang.mjs",
    "scripts/stack-env.sh node scripts/seed-demo.mjs",
    "ls -la scripts/stack-env.sh .env",
    "scripts/stack-env.sh npx next build",
    "scripts/stack-env.sh node scripts/ladezeit/messe-browser.mjs --basis http://localhost:3101",
    "git diff c096bbf..c6bff1a -- scripts/stack-env.sh scripts/test-env-vorrang.mjs",
    "scripts/stack-env.sh node -e 'console.log(Object.keys(process.env).length)'",
    "orca orchestration send --body \"Stack laeuft (" + S + " mit Ausgabe verworfen gestartet)\"",
]
for f in faelle:
    h = [("#%d" % i) for i, l, rx in pats if rx.search(f)]
    print("%-12s %s" % (",".join(h) or "durch", f))
