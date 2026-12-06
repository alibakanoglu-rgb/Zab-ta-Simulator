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
# Kaçışsız iç tırnak denetimi: "... "alıntı" ..." gibi satırlar Godot'ta parse hatası verir, main.gd hiç açılmaz.
KW={"if","else","in","and","or","not","as","is"}
def tirnak(f):
    s=open(f,encoding='utf-8').read(); n=len(s); i=0; line=1; out=[]
    while i<n:
        c=s[i]
        if c=="\n": line+=1; i+=1; continue
        if c=="#":
            while i<n and s[i]!="\n": i+=1
            continue
        if c in "\"'":
            q=c; start=line
            if s[i:i+3]==q*3:
                j=s.find(q*3,i+3)
                if j<0: out.append((f,start,'kapanmayan üçlü tırnak')); break
                line+=s[i:j].count("\n"); i=j+3
            else:
                i+=1
                while i<n and s[i]!=q:
                    if s[i]=="\\": i+=1
                    elif s[i]=="\n": out.append((f,start,'string satır sonunda kapanmıyor')); break
                    i+=1
                i+=1
            k=i
            while k<n and s[k] in " \t": k+=1
            m=re.match(r"[^\W\d]\w*",s[k:]) if k<n else None
            if m and m.group(0) not in KW: out.append((f,line,'kaçışsız iç tırnak? string sonrası "%s" (\\" kullan)'%m.group(0)))
            elif k<n and s[k] in "\"'": out.append((f,line,'bitişik string (kaçışsız iç tırnak?)'))
            continue
        i+=1
    return out
# Shader'a özgü fonksiyonların GDScript'te çağrılması (step/mix/fract... GDScript'te yok, çalışırken parse hatası).
SHADER_FN=('step','mix','fract','mod','vec2','vec3','vec4','dot','length','normalize','texture','saturate','inversesqrt')
def kod(s):
    out=[];i=0;n=len(s)
    while i<n:
        c=s[i]
        if c=="#":
            while i<n and s[i]!="\n": i+=1
            continue
        if c in "\"'":
            q=c
            if s[i:i+3]==q*3:
                j=s.find(q*3,i+3)
                if j<0: break
                out.append('""'+"\n"*s[i:j].count("\n")); i=j+3; continue
            i+=1
            while i<n and s[i]!=q and s[i]!="\n":
                if s[i]=="\\": i+=1
                i+=1
            i+=1; out.append('""'); continue
        out.append(c); i+=1
    return "".join(out)
for f in glob.glob('**/*.gd',recursive=True):
    problems+=tirnak(f)
    t=kod(open(f,encoding='utf-8').read())
    own=set(re.findall(r'\bfunc\s+(\w+)',t))
    for m in re.finditer(r'(?<![\w.$@])(\w+)[ \t]*\(',t):
        if m.group(1) in SHADER_FN and m.group(1) not in own:
            problems.append((f,t[:m.start()].count("\n")+1,'"%s()" GDScript\'te yok (shader fonksiyonu)'%m.group(1)))
for p in problems: print(*p)
print('toplam',len(problems))
