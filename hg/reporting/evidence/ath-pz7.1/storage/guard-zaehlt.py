"""Zaehlt mit secret_hits des secret-guard (team_role.py) je Datei; nur Zahlen. Vergleich mit
scripts/zaehle-geheimnisse.mjs (ath-pz7.1, storage)."""
import sys

sys.path.insert(0, "/Users/lukaslue/Library/Application Support/orca/claude-profiles/3a040220-88ff-4204-ab67-4aa5ea28f2cf/home/plugins/cache/claude-team/team/2.1.6/scripts")
import team_role as t  # noqa: E402

patterns, problems = t.secret_policy(sys.argv[1])
if problems:
    sys.exit("Muster nicht geladen")
for p in sys.argv[2:]:
    with open(p, encoding="utf8") as f:
        print(t.secret_hits(f.read(), patterns), p)
