#!/usr/bin/env python3
# v447 Dinî yapı yüksekliği düzeltmesi (bina.png üstünde, yerinde; tekrar çalıştırmak zararsız).
# Sorun: OSM/Overture'da camilerin "height" alanı kubbe ya da minare tepesidir (Sultanahmet 64 m, Beyazıt 44 m).
# uret.py v443'te bunu kata çevirip (64 / 3 = 22 kat) yapıyı "gökdelen" sınıfına koyuyordu; oyunda caminin
# kenarında iki cam kule, Beyazıt Camii'nin ortasında 15 katlık cam blok çıkıyordu.
# Kural (uret.py ile aynı, v447): dinî yapıda yükseklikten kat türetilmez. Bu araç mevcut bina.png'yi aynı kurala getirir:
#  1) yüksekliği türetilmiş (B & 3 == 2) gökdelen/yüksek (G 5/6) bileşen, dinî karoya (G 8) 2 karo içinde değiyorsa
#     ya da bir "Camii" mekânına 60 m'den yakınsa → dinî (G 8), kat bilinmiyor (R 0), türetilmiş bayrağı silinir.
#  2) yüksekliği türetilmiş dinî karo → kat bilinmiyor (R 0).
# Kullanım (proje kökünden): python3 tools/harita/dini_duzelt.py istanbul_gercek [--yaz]
import sys, os, json
import numpy as np
from PIL import Image
from scipy import ndimage

bolge = sys.argv[1] if len(sys.argv) > 1 else 'istanbul_gercek'
yaz = '--yaz' in sys.argv
kok = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
d = os.path.join(kok, 'data', bolge)
yol = os.path.join(d, 'bina.png')
b = np.array(Image.open(yol).convert('RGB')).astype(np.int32)
R, G, B = b[..., 0], b[..., 1], b[..., 2]
H, W = R.shape
V = json.load(open(os.path.join(d, 'venues.json'), encoding='utf-8'))
cami = [(v['x'] / 100.0 * W, v['y'] / 100.0 * H, v['n']) for v in V if 'Camii' in v['n'] or v['n'].startswith('Ayasofya')]

turet = (B & 3) == 2
dini = G == 8
dini_yakin = ndimage.binary_dilation(dini, iterations=2)
aday = turet & ((G == 5) | (G == 6))
lab, n = ndimage.label(aday)
duzelt = np.zeros_like(aday)
for i, sl in enumerate(ndimage.find_objects(lab)):
	sel = lab[sl] == i + 1
	ys, xs = np.where(sel)
	cx, cy = xs.mean() + sl[1].start, ys.mean() + sl[0].start
	neden = ''
	if (dini_yakin[sl] & sel).any():
		neden = 'dinî karoya bitişik'
	else:
		for x, y, ad in cami:
			if ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5 * 6.0 < 60.0:
				neden = ad
				break
	if neden:
		duzelt[sl] |= sel
		print('gökdelen→dinî: karo (%d,%d) %d karo, kat %d (%s)' % (cx, cy, len(ys), R[sl][sel].max(), neden))
G2 = np.where(duzelt, 8, G)
dini_tur = (G2 == 8) & turet
print('yüksekliği türetilmiş dinî karo (kat silinir): %d, gökdelen→dinî karo: %d' % (int(dini_tur.sum()), int(duzelt.sum())))
R2 = np.where(dini_tur, 0, R)
B2 = np.where(dini_tur, B & ~3, B)
if yaz:
	Image.fromarray(np.dstack([R2, G2, B2]).astype(np.uint8), 'RGB').save(yol, optimize=True)
	print('yazıldı:', yol)
