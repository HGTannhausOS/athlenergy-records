# Zeile "Die Ampeln eines Kaders holen": kks und 9i8e haben sie beide geaendert -> kks-Fassung ohne die von 9i8e behobene Grenze.
import subprocess,sys
r=sys.argv[1]; g=lambda *a: subprocess.run(['git','-C',r,*a],capture_output=True,text=True,check=True).stdout
mb=g('merge-base','HEAD','MERGE_HEAD').strip(); K='| **Die Ampeln eines Kaders holen** (ath-cqk6'
z=lambda ref:[l for l in g('show',f'{ref}:ARCHITEKTUR.md').split('\n') if l.startswith(K)][0]
b,o,t=z(mb),z('HEAD'),z('MERGE_HEAD')
weg='die Mannschaftsseite zeigt bei nicht lesbarem Kader eine leere Mannschaft, und `freigegebeneAmpeln` bekommt dann eine leere Liste (ath-9i8e); '
assert o.count(weg)==1 and b.count(weg)==1 and b.replace(weg,'')==t
p=r+'/ARCHITEKTUR.md'; s=open(p).read(); assert s.count(o+'\n')==1 and s.count(t+'\n')==1
s=s.replace(t+'\n',b+'\n').replace(o+'\n',o.replace(weg,'')+'\n'); open(p,'w').write(s); print('Ampelzeile ok')
