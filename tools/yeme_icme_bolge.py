#!/usr/bin/env python3
# v379 E7a-4: Yeme-içme mekânlarını yarımada DIŞINDAKİ haritalara da yayar (eski İstanbul, Antalya, Bodrum, Adana).
# Yarımada için tools/yeme_icme_yay.py (v373) ve tools/cay_bahcesi_yay.py (v375) kullanılır; bu betik onlara dokunmaz.
# Aday: bina karosuna (3) bitişik sokak/meydan karosu (1/2), 3 karo içinde cadde (5); ana yürüme ağına bağlı (H3).
# Kurallar: başka yeme-içme mekânından >= ARA karo, herhangi bir mekândan >= 3 karo; semt başına HEDEF kadar.
# Adlar mekan_ici3d / mekan_ici_ek tür anahtarlarını içerir → hepsine girilir; şehre özgü ad kalıpları eklenir.
# Kullanım: python3 tools/yeme_icme_bolge.py [istanbul antalya bodrum adana]
# Belirlenimli; yeniden çalıştırınca o bölgenin önceki eklemelerini ("yay": 3) silip yeniden yazar.
import json, random, sys
import numpy as np
from PIL import Image
from scipy import ndimage

AYAR = {  # bölge: (ID0, ARA karo, semt başına hedef, tohum)
	'istanbul': (7001, 12, 4, 2001),
	'antalya': (2601, 14, 5, 2002),
	'bodrum': (1601, 12, 5, 2003),
	'adana': (3601, 14, 5, 2004)}
TUR = [  # (tür, c, ağırlık, ad kalıpları, açıklamalar)
	('kahvehane', 'kahve', 22, ['{s} Kıraathanesi', 'Emekliler Kahvehanesi', 'Köşebaşı Kahvesi', 'Dostlar Okey Salonu', 'Mahalle Kahvesi'],
		['Okey masası hiç boşalmaz; çaycı çayı sormadan getirir.', 'Maç akşamı sandalyeler kaldırıma taşar.']),
	('lokanta', 'yemek', 18, ['{s} Esnaf Lokantası', 'Hacı Usta Lokanta', 'Ana Eli Ev Yemekleri', 'Tencere Yemek Sofrası'],
		['Öğlen kuyruk kapıya kadar; kuru fasulye erken biter.', 'Esnafın öğle durağı; veresiye defteri kasanın altında.']),
	('ocakbasi', 'yemek', 16, ['{s} Kebapçısı', 'Köz Ocakbaşı Kebap', 'Dürümcü Döner', 'Izgara Köfte Evi', 'Gece Kokoreç'],
		['Köz kokusu sokağın başından duyulur.', 'Gece yarısından sonra en kalabalık saati.']),
	('borekci', 'yemek', 12, ['{s} Börekçisi', 'Sabah Fırını', 'Taş Fırın Pide', 'Köşe Pide Salonu'],
		['Sabah 6\'da tepsi çıkar, 9\'da börek kalmaz.', 'Fırının camı buğulu; simit tartısı orada.']),
	('kafe', 'kahve', 16, ['{s} Kafe', 'Kahve Durağı Kafe', 'Bisküvi Pastane', 'Arka Sokak Kafe', 'Fincan Kafe'],
		['Laptop sayısı müşteri sayısından fazla.', 'Pasta vitrini akşamüstü boşalır.']),
	('meyhane', 'yemek', 10, ['{s} Meyhanesi', 'Eski Dostlar Meyhane', 'Usta Balıkçı', 'Mahalle Meyhanesi'],
		['Beyaz örtülü masalar, meze dolabı kapıda.', 'Müdavimler yıllardır aynı masada.'])]
YEREL = {  # şehre özgü ek kalıplar (tür, ad, açıklama)
	'adana': [('ocakbasi', 'Ciğer Kebap Salonu ({s})', 'Sabah ciğeri, yanında şalgam; usta "acılı mı" diye sormaz, bilir.'),
		('ocakbasi', 'Adana Kebap Ocağı ({s})', 'Zırhla çekilmiş kıyma, kömür ateşi; duman sokağın sigortası.'),
		('kafe', 'Bici Bici Kafe ({s})', 'Yazın buzlu bici bici, kışın sahlep; tezgâhta gülsuyu şişesi.')],
	'antalya': [('ocakbasi', 'Piyazlı Şiş Köfte ({s})', 'Tahinli piyaz yanında şiş köfte; Antalya\'da sorulmaz, gelir.'),
		('borekci', 'Tandır Pide Fırını ({s})', 'Fırından çıkan pide kâğıda sarılır, sıcak sıcak.'),
		('kafe', 'Kaleiçi Kahve Kafe ({s})', 'Begonvil altında kahve; turist ile mahalleli aynı masada.')],
	'bodrum': [('meyhane', 'Ege Meyhanesi ({s})', 'Otlu mezeler, Ege usulü zeytinyağlılar; gün batımında masa bulunmaz.'),
		('meyhane', 'Ahtapot Balıkçısı ({s})', 'Izgara ahtapot, deniz börülcesi; balıkçı sabah tekneden indirir.'),
		('kafe', 'Beyaz Ev Kafe ({s})', 'Mavi pencereli beyaz ev; sabah kahvesi, akşam limonata.')],
	'istanbul': []}

bolgeler = sys.argv[1:] or list(AYAR)
SEMT = json.load(open('data/semtler.json'))
for B in bolgeler:
	ID0, ARA, HEDEF, TOHUM = AYAR[B]
	kok = 'data/' if B == 'istanbul' else 'data/%s/' % B
	T = np.array(Image.open(kok + 'tiles.png').convert('RGB'))[:, :, 0]
	H, W = T.shape
	TUM = json.load(open(kok + 'venues.json'))
	V = [v for v in TUM if v.get('yay') != 3]
	rects = [(s['ad'], s['rect']) for s in SEMT[B].values() if isinstance(s, dict) and 'rect' in s]

	def semt_of(x, y):
		for ad, r in rects:
			if r[0] <= x <= r[2] and r[1] <= y <= r[3]:
				return ad
		return ''

	def tile_of(v):
		return v['x'] / 100 * W, v['y'] / 100 * H

	yemek = [tile_of(v) for v in V if v['c'] in ('yemek', 'kahve')]
	hepsi = [tile_of(v) for v in V]
	cami = [tile_of(v) for v in V if 'Camii' in v['n']]
	lab, _n = ndimage.label(np.isin(T, [1, 2, 4, 5, 6, 7, 8, 13]))
	ana = np.argmax(np.bincount(lab.ravel())[1:]) + 1
	yakin_cadde = ndimage.binary_dilation(T == 5, iterations=3)
	bina_kom = ndimage.binary_dilation(T == 3, structure=np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]]))
	aday = [tuple(a) for a in np.argwhere(np.isin(T, [1, 2]) & bina_kom & yakin_cadde & (lab == ana))]
	rng = random.Random(TOHUM)
	rng.shuffle(aday)
	kisa = {ad: ad.split(' ')[0].split('-')[0] for ad, _r in rects}
	kisa.update({'Yel Değirmenleri Tepesi': 'Değirmen', 'Müze ve Falez': 'Falez', 'Kuzey Mahalleler': 'Mahalle'})
	sayac = {}
	yeni = []
	kullanilan = set(v['n'] for v in V)
	agirlik = [t[2] for t in TUR]
	yerel = list(YEREL.get(B, []))
	for (y, x) in aday:
		s = semt_of(x, y)
		if s == '' or sayac.get(s, 0) >= HEDEF:
			continue
		p = (x + 0.5, y + 0.5)
		if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < ARA * ARA for q in yemek):
			continue
		if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < 9 for q in hepsi):
			continue
		if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < 49 for q in cami):
			continue
		ad = None
		if yerel and rng.random() < 0.45:
			t, kalip, acik = yerel[rng.randrange(len(yerel))]
			c = 'kahve' if t in ('kahvehane', 'kafe') else 'yemek'
			ad = kalip.format(s=kisa[s])
		if ad is None or ad in kullanilan:
			tur = rng.choices(TUR, weights=agirlik)[0]
			c = tur[1]
			acik = rng.choice(tur[4])
			for _ in range(20):
				ad = rng.choice(tur[3]).format(s=kisa[s])
				if ad not in kullanilan:
					break
			if ad in kullanilan:
				ad = ad + ' ' + kisa[s]
			if ad in kullanilan:
				continue
		kullanilan.add(ad)
		yeni.append({'id': ID0 + len(yeni), 'c': c, 't': 3, 'n': ad, 'd': acik, 'z': s, 'r': 0,
			'x': round(p[0] / W * 100, 3), 'y': round(p[1] / H * 100, 3), 'yay': 3})
		yemek.append(p)
		hepsi.append(p)
		sayac[s] = sayac.get(s, 0) + 1
	json.dump(V + yeni, open(kok + 'venues.json', 'w'), ensure_ascii=False, separators=(',', ':'))
	print(B, 'eklenen', len(yeni), sayac)
