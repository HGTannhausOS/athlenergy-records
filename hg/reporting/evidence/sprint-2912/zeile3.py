# zeile3.py <root> <Zeilenanfang>: Haben beide Seiten dieselbe Tabellenzeile geaendert, wortweise dreiwegig zusammenfuehren (git merge-file). Bricht bei echtem Widerspruch ab.
import subprocess,sys,tempfile,os
r,K=sys.argv[1:3]; g=lambda *a: subprocess.run(['git','-C',r,*a],capture_output=True,text=True,check=True).stdout
def z(ref):
    l=[x for x in g('show',f'{ref}:ARCHITEKTUR.md').split('\n') if x.startswith(K)]; assert len(l)==1,(ref,len(l)); return l[0]
b,o,t=z(g('merge-base','HEAD','MERGE_HEAD').strip()),z('HEAD'),z('MERGE_HEAD'); assert len({b,o,t})==3
d=tempfile.mkdtemp(); ps=[]
for n,x in zip('obt',(o,b,t)): ps.append(os.path.join(d,n)); open(ps[-1],'w').write('\n'.join(x.split(' '))+'\n')
m=subprocess.run(['git','merge-file','-p',*ps],capture_output=True,text=True)
if m.returncode: sys.exit(f'Widerspruch in {m.returncode} Stellen:\n'+'\n'.join(m.stdout.split('\n<<<<<<<')[1][:900].split('\n')).replace('\n',' '))
neu=' '.join(m.stdout.rstrip('\n').split('\n')); p=r+'/ARCHITEKTUR.md'; s=open(p).read(); assert s.count(o+'\n')==1 and s.count(t+'\n')==1
open(p,'w').write(s.replace(t+'\n',b+'\n').replace(o+'\n',neu+'\n')); print('zusammengefuehrt',len(b),len(o),len(t),'->',len(neu), 'Summe stimmt' if len(neu)-len(b)==len(o)+len(t)-2*len(b) else 'SUMME PRUEFEN')
