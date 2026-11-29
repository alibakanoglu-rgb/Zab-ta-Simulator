from PIL import Image, ImageDraw
S=16;OUT=(10,10,10)
im=Image.new('RGBA',(S*5,S),(0,0,0,0));d=ImageDraw.Draw(im)
W=(160,100,50);W2=(200,140,80)
# sandalye (üstten): oturak + sırt
d.rectangle([3,5,12,13],fill=W2,outline=OUT); d.rectangle([3,2,12,4],fill=W,outline=OUT)
# masa: yuvarlak tabla + çay bardağı
o=16; d.ellipse([o+1,1,o+14,14],fill=(230,230,225),outline=OUT); d.rectangle([o+6,5,o+8,8],fill=(180,60,30)); d.point([(o+10,9)],fill=(180,60,30))
# tezgâh: tente çizgili
o=32; d.rectangle([o+1,2,o+14,13],fill=(240,240,240),outline=OUT)
for x in range(o+2,o+14,4): d.rectangle([x,3,x+1,12],fill=(200,40,40))
# ürün kasası: domates
o=48; d.rectangle([o+1,3,o+14,13],fill=(170,120,60),outline=OUT)
for (x,y) in [(4,6),(8,6),(11,7),(5,10),(9,10)]: d.ellipse([o+x-2,y-2,o+x+1,y+1],fill=(220,40,30))
# tabela: A-tipi kaldırım tabelası
o=64; d.rectangle([o+3,1,o+12,14],fill=(30,30,30),outline=OUT); d.line([o+5,5,o+10,5],fill=(240,240,240)); d.line([o+5,8,o+9,8],fill=(240,240,240)); d.line([o+5,11,o+10,11],fill=(240,200,60))
im.save('art/items.png'); im.resize((S*5*8,S*8),Image.NEAREST).save('tools/items_preview.png'); print('ok')
