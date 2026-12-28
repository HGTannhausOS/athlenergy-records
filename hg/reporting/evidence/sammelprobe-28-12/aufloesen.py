import re
def lies(p): return open(p).read()
p="docs/grosses-update.md"; t=lies(p)
neu="""entfernen. Ausnahmen: 0133, 0136 und der Rückweg von ath-3uw (2.7, Schritt
2a) gehören zu 2.7 selbst; 0148, 0153, 0154, 0155, 0156, 0157 und 0158
brauchen keinen bestimmten Code. Fünf Paare haben eine feste Reihenfolge, und
"""
t,n=re.subn(r"<<<<<<< [^\n]*\n.*?=======\n.*?>>>>>>> [^\n]*\n",lambda m:neu,t,flags=re.S); assert n<=1,n; open(p,"w").write(t)
for p in ["ARCHITEKTUR.md","docs/aenderungen.md","docs/fehlerarchiv.md"]:
    z=[l for l in lies(p).split("\n") if not re.match(r"(<<<<<<< |>>>>>>> |=======$)",l)]
    open(p,"w").write("\n".join(z))
