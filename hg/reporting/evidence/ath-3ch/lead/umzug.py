"""Jeder Absatz/Listenpunkt/jede Tabellenzeile des alten CLAUDE.md: groesste Wortfolgen-Deckung in Profil, Paketen, Skills."""
import subprocess, sys, re, glob
repo = sys.argv[1]
alt = subprocess.run(["git", "-C", repo, "show", "af3bf85:CLAUDE.md"], capture_output=True, text=True).stdout
w = lambda t: re.findall(r"[a-zäöüß0-9]+", t.lower())
ziele = [repo + "/team/profile.md", repo + "/CLAUDE.md"] + glob.glob(repo + "/.claude/skills/*/SKILL.md")
def gramme(x, n=4): return {tuple(x[i:i+n]) for i in range(len(x)-n+1)}
G = {z.replace(repo + "/", ""): gramme(w(open(z, encoding="utf8").read())) for z in ziele}
bloecke, akt, kopf = [], [], ""
for z in alt.split("\n"):
    if z.startswith("#"):
        if akt: bloecke.append((kopf, " ".join(akt))); akt = []
        kopf = z.strip("# "); continue
    if re.match(r"\s*(-|\d+\.|\|)\s?", z) or not z.strip():
        if akt: bloecke.append((kopf, " ".join(akt))); akt = []
    if z.strip() and not re.match(r"^[\s|:-]+$", z): akt.append(z.strip())
if akt: bloecke.append((kopf, " ".join(akt)))
hoch = 0
for k, b in bloecke:
    g = gramme(w(b))
    if not g: continue
    best = max(G, key=lambda z: len(g & G[z])); q = len(g & G[best]) / len(g)
    if q >= 0.8: hoch += 1
    else: print(f"{q:.0%} | {k[:32]} | {best} | {b[:230]}")
print("Bloecke:", len(bloecke), "davon >= 80 % wortgleich:", hoch)
