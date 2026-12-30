# Dreiwege-Merge auf Zeilenebene in Konfliktbloecken von Tabellen: Eine Zeile faellt weg, wenn sie in der Basis steht
# und eine Seite sie geaendert oder entfernt hat. Haben beide dieselbe Zeile (gleicher Anfang) geaendert: Abbruch.
# Abschnitte in grosses-update.md: "ihre" zuerst, dann "unsere".
import sys,subprocess,re
root,basis=sys.argv[1:3]
fertig={}
for f in sys.argv[3:]:
    p=root+'/'+f; s=open(p,encoding='utf-8').read()
    B=set(subprocess.run(['git','-C',root,'show',f'{basis}:{f}'],capture_output=True,text=True,check=True).stdout.split('\n'))
    def l(m):
        a,b=m[1],m[2]
        if f.endswith('grosses-update.md'):
            assert a.startswith('## ') and b.startswith('## '),'kein ganzer Abschnitt'
            return b.rstrip('\n')+'\n\n'+a.rstrip('\n')+'\n'
        a=[x for x in a.split('\n') if x]; b=[x for x in b.split('\n') if x]
        weg=[x for x in a if x in B and x not in b]+[x for x in b if x in B and x not in a]
        na=[x for x in a if x not in weg]; nb=[x for x in b if x not in weg and x not in a]
        k=[x[:45] for x in na+nb]; d={x for x in k if k.count(x)>1}
        neuA=[x[:45] for x in na if x not in B]; neuB=[x[:45] for x in nb if x not in B]
        if set(neuA)&set(neuB) and f=='ARCHITEKTUR.md': sys.exit(f'{f}: beide geaendert {set(neuA)&set(neuB)}')
        print(f,'raus:',[x[:60] for x in weg],'doppelter Anfang:',d)
        return '\n'.join(nb+na if 'docs/' in f else na+nb)+'\n'
    fertig[p]=re.sub(r'<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n',l,s,flags=re.S)
for p,t in fertig.items():
    assert not re.search(r'^(<<<<<<<|=======|>>>>>>>)',t,re.M); open(p,'w',encoding='utf-8').write(t); print(p.split('/')[-1],'ok')
