#!/usr/bin/env python3
# v437 E7: Berber ve kuaförleri istanbul ve yarımada haritalarına yayar (girilebilir: world3d/ic_sablon/berber_ici3d.gd).
# Aday: bina karosuna (3) bitişik sokak/meydan karosu (1/2), 3 karo içinde cadde (5), ana yürüme ağına bağlı (H3).
# Kurallar: başka berberden >= ARA karo, herhangi bir mekândan >= 3 karo, camiden >= 7 karo; semt başına HEDEF kadar.
# Kullanım: python3 tools/berber_yay.py [istanbul yarimada]
# Belirlenimli; yeniden çalıştırınca yalnız kendi eklemelerini ("yay": 4) silip yeniden yazar (öteki yay türlerine dokunmaz).
import json, random, sys
import numpy as np
from PIL import Image
from scipy import ndimage

AYAR = {'istanbul': (7101, 11, 2, 4101), 'yarimada': (6301, 10, 2, 4102)}   # ID0, ARA, HEDEF, tohum
ERKEK = ['{s} Berberi', 'Usta Makas Berber', 'Ustura Erkek Kuaförü', 'Jilet Berber Salonu', 'Kral Makas Erkek Kuaförü',
	'Ense Tıraş Berber', 'Mahalle Berberi ({s})', 'Bıyık Usta Berber']
KADIN = ['Işıltı Bayan Kuaförü', 'Fön & Fırça Kuaför', 'Gelin Başı Kuaför ({s})', 'Saç Tasarım Kuaför', 'Bukle Bayan Kuaförü']
ACIK_E = ['Koltukta sıra beklenmez, çay beklenir; mahallenin bütün haberi önce buraya gelir.',
	'Usta ense tıraşından sonra sormadan kolonya döker; televizyonda maç özeti hiç bitmez.',
	'Cumartesi öğleden sonra bekleme koltuğu dolar; aynanın kenarında eski futbolcu fotoğrafları.']
ACIK_K = ['Fön makinesinin uğultusu sokağa taşar; düğün sezonunda randevusuz girilmez.',
	'Boya kokusu, sohbet ve dedikodu; kalfa çayları tepsiyle getirir.']

bolgeler = sys.argv[1:] or list(AYAR)
SEMT = json.load(open('data/semtler.json'))
for B in bolgeler:
	ID0, ARA, HEDEF, TOHUM = AYAR[B]
	kok = 'data/' if B == 'istanbul' else 'data/%s/' % B
	T = np.array(Image.open(kok + 'tiles.png').convert('RGB'))[:, :, 0]
	H, W = T.shape
	V = [v for v in json.load(open(kok + 'venues.json')) if v.get('yay') != 4]
	rects = [(s['ad'], s['rect']) for s in SEMT[B].values() if isinstance(s, dict) and 'rect' in s]

	def semt_of(x, y):
		for ad, r in rects:
			if r[0] <= x <= r[2] and r[1] <= y <= r[3]:
				return ad
		return ''

	def tile_of(v):
		return v['x'] / 100 * W, v['y'] / 100 * H

	berber = [tile_of(v) for v in V if 'Berber' in v['n'] or 'Kuaför' in v['n']]
	hepsi = [tile_of(v) for v in V]
	cami = [tile_of(v) for v in V if 'Camii' in v['n'] or 'Cami' in v['n']]
	lab, _n = ndimage.label(np.isin(T, [1, 2, 4, 5, 6, 7, 8, 13]))
	ana = np.argmax(np.bincount(lab.ravel())[1:]) + 1
	yakin_cadde = ndimage.binary_dilation(T == 5, iterations=3)
	bina_kom = ndimage.binary_dilation(T == 3, structure=np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]]))
	aday = [tuple(a) for a in np.argwhere(np.isin(T, [1, 2]) & bina_kom & yakin_cadde & (lab == ana))]
	rng = random.Random(TOHUM)
	rng.shuffle(aday)
	kisa = {ad: ad.split(' ')[0].split('-')[0] for ad, _r in rects}
	sayac = {}
	yeni = []
	kullanilan = set(v['n'] for v in V)
	for (y, x) in aday:
		s = semt_of(x, y)
		if s == '' or sayac.get(s, 0) >= HEDEF:
			continue
		p = (x + 0.5, y + 0.5)
		if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < ARA * ARA for q in berber):
			continue
		if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < 9 for q in hepsi):
			continue
		if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < 49 for q in cami):
			continue
		kadin = rng.random() < 0.3
		kalip = KADIN if kadin else ERKEK
		ad = None
		for _ in range(20):
			ad = rng.choice(kalip).format(s=kisa[s])
			if ad not in kullanilan:
				break
		if ad in kullanilan:
			ad = ad + ' ' + kisa[s]
		if ad in kullanilan:
			continue
		kullanilan.add(ad)
		yeni.append({'id': ID0 + len(yeni), 'c': 'esnaf', 't': 3, 'n': ad, 'd': rng.choice(ACIK_K if kadin else ACIK_E), 'z': s, 'r': 0,
			'x': round(p[0] / W * 100, 3), 'y': round(p[1] / H * 100, 3), 'yay': 4})
		berber.append(p)
		hepsi.append(p)
		sayac[s] = sayac.get(s, 0) + 1
	json.dump(V + yeni, open(kok + 'venues.json', 'w'), ensure_ascii=False, separators=(',', ':'))
	print(B, 'eklenen', len(yeni), sayac)
