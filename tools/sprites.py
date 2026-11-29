# Üstten görünüm piksel art: zabıta (4 yön x 3 kare) + scooter + yaya tipleri.
from PIL import Image, ImageDraw
S=24
NAVY=(28,42,78);NAVY2=(40,60,110);SKIN=(224,180,138);HAIR=(40,28,20);CAP=(22,30,58);BADGE=(240,200,60);SHOE=(20,20,20);OUT=(8,8,12)
def body(d,ox,oy,uni,uni2,cap=True,hair=HAIR,step=0,face='down',scoot=False):
    # bacaklar (yürüme fazına göre)
    lo={0:(0,0),1:(-2,2),2:(2,-2)}[step]
    if face in('down','up'):
        d.rectangle([ox+8,oy+15+lo[0],ox+10,oy+20+lo[0]],fill=SHOE)
        d.rectangle([ox+13,oy+15+lo[1],ox+15,oy+20+lo[1]],fill=SHOE)
    else:
        d.rectangle([ox+9+lo[0],oy+14,ox+13+lo[0],oy+16],fill=SHOE)
        d.rectangle([ox+10+lo[1],oy+17,ox+14+lo[1],oy+19],fill=SHOE)
    if scoot:
        d.rectangle([ox+10,oy+2,ox+13,oy+22],fill=(30,190,170),outline=OUT)
        d.rectangle([ox+7,oy+3,ox+16,oy+4],fill=(60,60,60))
    # gövde (omuzlar)
    d.rounded_rectangle([ox+5,oy+8,ox+18,oy+16],radius=3,fill=uni,outline=OUT)
    d.rectangle([ox+7,oy+9,ox+16,oy+10],fill=uni2)
    # kollar
    a={0:0,1:2,2:-2}[step]
    d.rectangle([ox+3,oy+9+a,ox+5,oy+14+a],fill=uni,outline=OUT)
    d.rectangle([ox+18,oy+9-a,ox+20,oy+14-a],fill=uni,outline=OUT)
    if face!='up': d.point([(ox+15,oy+11)],fill=BADGE)
    # kafa
    d.ellipse([ox+7,oy+2,ox+16,oy+11],fill=SKIN,outline=OUT)
    if cap:
        d.chord([ox+7,oy+2,ox+16,oy+11],180,360,fill=CAP)
        if face=='down': d.rectangle([ox+8,oy+6,ox+15,oy+7],fill=CAP)
        if face=='up': d.chord([ox+7,oy+2,ox+16,oy+11],0,360,fill=CAP); d.point([(ox+11,oy+4)],fill=BADGE)
        if face=='left': d.rectangle([ox+5,oy+6,ox+8,oy+7],fill=CAP)
        if face=='right': d.rectangle([ox+15,oy+6,ox+18,oy+7],fill=CAP)
    else:
        d.chord([ox+7,oy+2,ox+16,oy+11],180,360,fill=hair)
    if face=='down': d.point([(ox+10,oy+8),(ox+13,oy+8)],fill=OUT)
    if face=='left': d.point([(ox+9,oy+8)],fill=OUT)
    if face=='right': d.point([(ox+14,oy+8)],fill=OUT)
faces=['down','left','right','up']
def sheet(uni,uni2,cap,hair,scoot=False):
    im=Image.new('RGBA',(S*3,S*4),(0,0,0,0)); d=ImageDraw.Draw(im)
    for r,f in enumerate(faces):
        for c,st in enumerate([0,1,2]):
            body(d,c*S,r*S,uni,uni2,cap,hair,0 if scoot else st,f,scoot)
    return im
sheet(NAVY,NAVY2,True,HAIR).save('art/zabita.png')
sheet(NAVY,NAVY2,True,HAIR,True).save('art/zabita_scooter.png')
# Emre (Bölüm 2): şapkasız, kıvırcık siyah saç, biraz daha açık üniforma
E1=(36,52,96);E2=(52,74,128);EH=(18,14,12)
sheet(E1,E2,False,EH).save('art/emre.png'); sheet(E1,E2,False,EH,True).save('art/emre_scooter.png')
# Salih (Bölüm 3, Bodrum): yazlık açık mavi gömlek, lacivert şapka
S1=(120,170,215);S2=(160,200,235)
sheet(S1,S2,True,HAIR).save('art/salih.png'); sheet(S1,S2,True,HAIR,True).save('art/salih_scooter.png')
# Elif (Bölüm 4, Antalya): yazlık üniforma, şapka + at kuyruğu (kahverengi)
EL1=(110,160,205);EL2=(150,190,228);EHR=(110,62,30)
for nm,sc in (('elif',False),('elif_scooter',True)):
    im=sheet(EL1,EL2,True,EHR,sc); dd=ImageDraw.Draw(im)
    for r,f in enumerate(faces):
        for c in range(3):
            ox,oy=c*S,r*S
            if f=='down': dd.rectangle([ox+16,oy+5,ox+17,oy+10],fill=EHR)
            if f=='up': dd.rectangle([ox+10,oy+10,ox+13,oy+14],fill=EHR)
            if f=='left': dd.rectangle([ox+15,oy+6,ox+17,oy+11],fill=EHR)
            if f=='right': dd.rectangle([ox+6,oy+6,ox+8,oy+11],fill=EHR)
    im.save('art/%s.png'%nm)
# yaya tipleri: 8 renk x 3 kare (sadece aşağı bakış yeter, döndürülerek kullanılmaz)
peds=Image.new('RGBA',(S*3,S*8),(0,0,0,0)); d=ImageDraw.Draw(peds)
cols=[((200,70,50),(230,110,80),(40,28,20)),((50,110,200),(90,150,230),(20,20,20)),((40,150,90),(80,190,120),(120,80,40)),((210,70,100),(240,120,150),(200,160,60)),
      ((230,230,230),(250,250,250),(30,30,30)),((60,60,60),(90,90,90),(150,150,150)),((130,80,200),(170,120,230),(60,40,30)),((220,180,40),(250,210,90),(40,28,20))]
for r,(u,u2,h) in enumerate(cols):
    for c in range(3): body(d,c*S,r*S,u,u2,False,h,c,'down')
peds.save('art/peds.png')
big=Image.new('RGBA',(S*3*6,S*4*6));
prev=sheet(NAVY,NAVY2,True,HAIR).resize((S*3*6,S*4*6),Image.NEAREST); prev.save('tools/sprite_preview.png')
print('ok')

# Yusuf (Bölüm 5, Adana): koyu yeşil-lacivert üniforma, şapka, bıyık
Y1=(34,62,70);Y2=(50,88,96)
for nm,sc in (('yusuf',False),('yusuf_scooter',True)):
    im=sheet(Y1,Y2,True,HAIR,sc); dd=ImageDraw.Draw(im)
    for c in range(3): dd.line([c*S+9,10,c*S+14,10],fill=(40,28,20))
    im.save('art/%s.png'%nm)
