# Kullanım (proje kökünden): python tools/gdlint.py
import re,sys,glob
game=open('systems/game_state.gd').read()
gmembers=set(re.findall(r'^(?:var|const|func|signal)\s+(\w+)',game,re.M))
sfx=open('systems/sfx.gd').read(); smembers=set(re.findall(r'^(?:var|const|func|signal)\s+(\w+)',sfx,re.M))
problems=[]
for f in glob.glob('**/*.gd',recursive=True):
    lines=open(f).read().split('\n')
    depth=0
    for i,l in enumerate(lines,1):
        if re.match(r'^ +\S',l): problems.append((f,i,'boşlukla girinti (tab olmalı)'))
        code=re.sub(r'"(?:\\.|[^"\\])*"','""',l.split('#')[0] if '"' not in l else re.sub(r'"(?:\\.|[^"\\])*"','""',l).split('#')[0])
        depth+=code.count('(')+code.count('[')+code.count('{')-code.count(')')-code.count(']')-code.count('}')
        m=re.search(r'var \w+ := (.*)',code)
        if m:
            rhs=m.group(1).strip()
            if re.match(r'^\w+\[',rhs) or re.match(r'^[\w.]+\.get\(',rhs) or rhs.startswith('data[') :
                problems.append((f,i,'":=" Variant kaynaktan tip çıkaramaz: '+rhs[:50]))
        for g in re.findall(r'\bSfx\.(\w+)',code):
            if g not in smembers: problems.append((f,i,'Sfx.'+g+' tanımlı değil'))
        for g in re.findall(r'\bGame\.(\w+)',code):
            if g not in gmembers: problems.append((f,i,'Game.'+g+' tanımlı değil'))
    if depth!=0: problems.append((f,0,'parantez dengesi bozuk: %d'%depth))
for p in problems: print(*p)
print('toplam',len(problems))
