# city.gdshader'ın Python kopyası: görünümü Godot olmadan kontrol etmek için (TIME=0).
import numpy as np, math, sys
from PIL import Image
T=np.array(Image.open(sys.argv[8] if len(sys.argv)>8 else 'data/tiles.png'))
PAL=[(0.69,0.36,0.24),(0.75,0.43,0.28),(0.63,0.32,0.23),(0.78,0.67,0.55),(0.59,0.51,0.45),(0.59,0.59,0.61),(0.73,0.69,0.63),(0.67,0.37,0.27),(0.47,0.47,0.50),(0.80,0.76,0.71),(0.78,0.76,0.73),(0.65,0.63,0.63),(0.73,0.43,0.31),(0.55,0.55,0.59),(0.84,0.82,0.78),(0.40,0.40,0.41),(0.42,0.42,0.43),(0.38,0.38,0.40),(0.44,0.43,0.42),(0.40,0.41,0.42),(0.93,0.93,0.90),(0.96,0.96,0.93),(0.89,0.87,0.83),(0.93,0.91,0.87),(0.84,0.82,0.77),(0.77,0.75,0.70),(0.69,0.67,0.65),(0.82,0.78,0.71),(0.63,0.62,0.61),(0.86,0.84,0.78)]
def hsh(x,y): return (math.sin(x*127.1+y*311.7)*43758.5453)%1.0
def ty(cx,cy):
    cy=min(max(cy,0),T.shape[0]-1); cx=min(max(cx,0),T.shape[1]-1); return int(T[cy,cx,0])
isb=lambda t:t in(3,9); isr=lambda t:t in(5,7)
def ed(fx,fy,l,r,u,d):
    e=1.0
    if l:e=min(e,fx)
    if r:e=min(e,1-fx)
    if u:e=min(e,fy)
    if d:e=min(e,1-fy)
    return e
def shade(gx,gy):
    cx,cy=int(gx),int(gy); fx,fy=gx-cx,gy-cy
    t,v,st=[int(a) for a in T[cy,cx]]; st=min(st,5)
    tl,tr,tu,td=ty(cx-1,cy),ty(cx+1,cy),ty(cx,cy-1),ty(cx,cy+1); hc=hsh(cx,cy)
    col=np.array([1,0,1.0])
    if t==0:
        w=math.sin(gx*2.1)*.5+math.sin(gy*1.7+gx*.3)*.5; col=np.array([.16,.35,.5])+w*.025
        e=ed(fx,fy,tl!=0,tr!=0,tu!=0,td!=0); k=min(max(e/0.14,0),1); k=k*k*(3-2*k); col=np.array([.75,.85,.9])*(1-k)+col*k
    elif isb(t):
        col=np.array(PAL[st*5+v%5])*(0.94+0.12*hsh(cx//2,cy//2))
        e=ed(fx,fy,not isb(tl),not isb(tr),not isb(tu),not isb(td))
        if e<.08: col*=.7
        elif e<.12: col*=1.08
        col*= (0.95+0.05*((fy*5)%1>=.5)) if st==0 else (0.97+0.03*(((fx+fy)*4)%1>=.5))
        if hc>.78:
            px,py=.3+.4*hsh(cx+1.7,cy+1.7),.3+.4*hsh(cx+3.1,cy+3.1); qx,qy=abs(fx-px),abs(fy-py)
            if max(qx,qy)<.09: col=np.array([.62,.62,.64]) if not(qx<.02 or qy<.02) else np.array([.45]*3)
        if st==5 and hc>.5:
            qx,qy=fx-.5,fy-.42
            if abs(qx)<.28 and abs(qy)<.13: col=np.array([.16,.22,.36]) if ((fx+.3)*9)%1>=.12 else np.array([.6,.62,.66])
            if abs(qx)<.26 and -.24<qy<-.14: col=np.array([.92,.92,.9])
        if st==4:
            if not isb(td) and hc>.45 and fy>.86 and abs(fx-.5)<.12: col=np.array([.2,.42,.72])
            if (not isb(tl) or not isb(tu)) and hc<.3 and math.hypot(fx-.18,fy-.2)<.17: col=np.array([.78,.22,.55])
        if t==9: col=np.array([col.mean()]*3)*.45
    elif t in(1,5,7):
        col=np.array([.36,.37,.4]) if t==1 else np.array([.25,.26,.29])
        if t==1 and st==0: col=np.array([.42,.4,.38])*(0.86+0.18*hsh(math.floor(gx*6),math.floor(gy*6)))
        if t==1 and st==4: col=np.array([.66,.63,.58])*(0.88+0.14*hsh(math.floor(gx*5),math.floor(gy*5)))
        e=ed(fx,fy,isb(tl),isb(tr),isb(tu),isb(td))
        if e<.2: col=np.array([.66,.64,.6])
        elif e<.23: col=np.array([.5]*3)
        if isb(tu) and fy<.3: col=col*.74
        if isb(tl) and fx<.18: col=col*.84
        if isr(t):
            re=ed(fx,fy,not isr(tl),not isr(tr),not isr(tu),not isr(td))
            if .05<re<.09: col=np.array([.86]*3)
    elif t in(2,8):
        col=(np.array([.76,.72,.65]) if t==2 else np.array([.7,.68,.63]))*(0.94+0.06*hsh(math.floor(gx*4),math.floor(gy*4)))
        if (gx*4)%1<.06 or (gy*4)%1<.06: col=col*.9
    elif t==4:
        col=np.array([.32,.52,.26]); px,py=.25+.5*hsh(cx+.3,cy+.3),.25+.5*hsh(cx+5.3,cy+5.3)
        if hc>.25 and math.hypot(fx-px,fy-py)<.3: col=np.array([.18,.38,.17])
    elif t==6:
        col=np.array([.45,.41,.37]); hz=tl in(6,7) or tr in(6,7); a=fy if hz else fx; b=fx if hz else fy
        if (b*5)%1<.25: col=np.array([.35,.27,.2])
        if abs(a-.35)<.03 or abs(a-.65)<.03: col=np.array([.7,.7,.72])
    elif t==13:
        col=np.array([.89,.81,.59])*(0.95+0.06*hsh(math.floor(gx*7),math.floor(gy*7)))
        if 0 in (tl,tr,tu,td):
            e=ed(fx,fy,tl==0,tr==0,tu==0,td==0); k=min(e/0.3,1); col=np.array([.78,.70,.5])*(1-k)+col*k
    elif t==10: col=np.array([.75,.75,.8])
    elif t==12: col=np.array([.27,.55,.24])
    elif t==11:
        r=math.hypot(fx-.5,fy-.5); col=np.array([.7,.66,.6])
        if r<.42: col=np.array([.45,.52,.58])
    return np.clip(col,0,1)
x0,y0,tw,th,ppt=[int(a) for a in sys.argv[1:6]]
HGT=float(sys.argv[7]) if len(sys.argv)>7 else 0.035
out=np.zeros((th*ppt,tw*ppt,3))
camx,camy=(x0+tw/2)*48,(y0+th/2)*48
for py in range(th*ppt):
    for px in range(tw*ppt):
        gx,gy=x0+(px+.5)/ppt,y0+(py+.5)/ppt
        wx,wy=gx*48,gy*48; rx,ry=(wx-(wx-camx)*HGT)/48,(wy-(wy-camy)*HGT)/48
        if ty(int(rx),int(ry))==3: out[py,px]=shade(rx,ry)
        elif ty(int(gx),int(gy))==3:
            c=shade(gx,gy)*.52
            if (wy/14)%1>.45 and (wx/11)%1>.4: c=c*.45+np.array([.55,.62,.7])*.55
            out[py,px]=c
        else: out[py,px]=shade(gx,gy)
Image.fromarray((out*255).astype(np.uint8)).save(sys.argv[6]); print('ok')
