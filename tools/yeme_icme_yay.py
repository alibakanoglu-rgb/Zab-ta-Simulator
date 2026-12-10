#!/usr/bin/env python3
# v373 E7a-4: Yeme-içme mekânlarını haritaya yayar (kullanıcı 10.12: "girilebilir binalar haritaya iyi yayılsın,
# özellikle kafe, restoran, çay bahçesi"). Yarımadada 44 yeme-içme mekânı vardı, çoğu Eminönü-Karaköy-Kumkapı'da.
# Aday: bina karosuna (3) bitişik sokak/meydan karosu (1/2) ve 3 karo içinde cadde (5) — işlek sokak cephesi.
# Kurallar: başka yeme-içme mekânından >= ARA karo, herhangi bir mekândan >= 4 karo, camiden >= 9 karo;
# semt başına hedef sayı (çarşı semtleri daha yoğun). Ad, mekan_ici3d / mekan_ici_ek tür anahtarlarını içerir →
# hepsine girilebilir. Belirlenimli (tohum sabit); yeniden çalıştırınca önceki eklemeleri (id >= ID0) silip yeniden yazar.
import json, random, math
import numpy as np
from PIL import Image

BOLGE = 'yarimada'
ID0 = 6001
ARA = 16
HEDEF = {'Eminönü': 9, 'Sirkeci': 7, 'Sultanahmet': 9, 'Beyazıt': 8, 'Süleymaniye-Vefa': 8, 'Aksaray-Laleli': 10,
	'Kumkapı-Yenikapı': 9, 'Fener-Balat': 10, 'Çapa-Şehremini': 10, 'Samatya-Yedikule': 10, 'Edirnekapı-Karagümrük': 9,
	'Karaköy-Galata': 9}
TUR = [  # (tür, c, ağırlık, ad kalıpları, açıklamalar)
	('kahvehane', 'kahve', 24, ['{s} Kıraathanesi', 'Emekliler Kahvehanesi', 'Köşebaşı Kahvesi', 'Çınaraltı Kıraathanesi', 'Dostlar Okey Salonu',
		'Mahalle Kahvesi', 'Tavla & Çay Kahvehanesi', 'Muhtarın Kahvesi'],
		['Okey masası hiç boşalmaz; çaycı müşterinin çayını sormadan getirir.', 'Maç akşamı sandalye dışarı taşar, yorumcular içeride.',
		'Duvarda 1987 şampiyonluk posteri; çay hâlâ o yılın fiyatına yakın.']),
	('lokanta', 'yemek', 18, ['{s} Esnaf Lokantası', 'Hacı Usta Lokanta', 'Ana Eli Ev Yemekleri', 'Bereket Lokanta', 'Tencere Yemek Sofrası',
		'Öğlen Menü Evi', 'Pilavcı Hüseyin'],
		['Öğlen kuyruk kapıya kadar; kuru fasulye 11.30\'da biter.', 'Usta tencerenin kapağını açar, sen seçmeden tabak hazır.',
		'Esnafın öğle durağı; veresiye defteri kasanın altında.']),
	('ocakbasi', 'yemek', 16, ['{s} Kebapçısı', 'Köz Ocakbaşı Kebap', 'Dürümcü Kardeşler Döner', 'Izgara Köfte Evi', 'Gece Kokoreç',
		'Ustam Tantuni', 'Adanalı Kebap Salonu'],
		['Köz kokusu sokağın başından duyulur; usta şişi çevirirken laf yetiştirir.', 'Gece yarısından sonra en kalabalık saati.',
		'Davlumbaz komşuyla dargın; duman şikâyeti dosyası kalın.']),
	('borekci', 'yemek', 14, ['{s} Börekçisi', 'Sabah Fırını', 'Taş Fırın Pide', 'Simitçi Fırın', 'Kol Börek Evi', 'Köşe Pide Salonu'],
		['Sabah 6\'da tepsi çıkar, 9\'da su böreği kalmaz.', 'Fırının camı buğulu; simit 100 gram mı, tartı orada.',
		'Pide sırası fırın kapısında; ustanın küreği hiç durmaz.']),
	('kafe', 'kahve', 16, ['{s} Kafe', 'Kahve Durağı Kafe', 'Bisküvi Pastane', 'Arka Sokak Kafe', 'Kitap & Kahve Kafe',
		'Tavan Arası Kafe', 'Fincan Kafe'],
		['Laptop sayısı müşteri sayısından fazla; şifre kasada yazıyor.', 'Pasta vitrini akşamüstü boşalır, tebeşir menü her gün değişir.',
		'Öğrenciler bir filtre kahveyle üç saat oturur; garson sabırlı.']),
	('meyhane', 'yemek', 12, ['{s} Meyhanesi', 'Eski Dostlar Meyhane', 'Lüfer Balıkçısı', 'Ağ Balık Lokantası', 'Fasıl Meyhane',
		'Usta Balıkçı', 'Mahalle Meyhanesi'],
		['Beyaz örtülü masalar, meze dolabı kapıda; perşembe akşamı fasıl.', 'Balık sabah tezgâha gelir, akşam tabağa.',
		'Müdavimler otuz yıldır aynı masada; garson siparişi sormaz.'])]
KISA = {'Eminönü': 'Tahtakale', 'Sirkeci': 'Sirkeci', 'Sultanahmet': 'Cankurtaran', 'Beyazıt': 'Çarşıkapı', 'Süleymaniye-Vefa': 'Vefa',
	'Aksaray-Laleli': 'Laleli', 'Kumkapı-Yenikapı': 'Kumkapı', 'Fener-Balat': 'Balat', 'Çapa-Şehremini': 'Şehremini',
	'Samatya-Yedikule': 'Samatya', 'Edirnekapı-Karagümrük': 'Karagümrük', 'Karaköy-Galata': 'Galata'}

T = np.array(Image.open('data/%s/tiles.png' % BOLGE).convert('RGB'))[:, :, 0]
H, W = T.shape
V = [v for v in json.load(open('data/%s/venues.json' % BOLGE)) if int(v['id']) < ID0]
SEMT = json.load(open('data/semtler.json'))[BOLGE]
rects = [(s['ad'], s['rect']) for s in SEMT.values() if isinstance(s, dict) and 'rect' in s]


def semt_of(x, y):
	for ad, r in rects:
		if r[0] <= x <= r[2] and r[1] <= y <= r[3]:
			return ad
	return ''


def tile_of(v):
	return v['x'] / 100 * W, v['y'] / 100 * H


yemek = [tile_of(v) for v in V if v['c'] in ('yemek', 'kahve')]
hepsi = [tile_of(v) for v in V]
cami = [tile_of(v) for v in V if 'Camii' in v['n'] or v['n'].startswith('Ayasofya')]
rng = random.Random(1010)
road = (T == 5)
from scipy import ndimage
yakin_cadde = ndimage.binary_dilation(road, iterations=3)
bina_kom = ndimage.binary_dilation(T == 3, structure=np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]]))
aday = np.argwhere(np.isin(T, [1, 2]) & bina_kom & yakin_cadde)
rng.shuffle(aday := [tuple(a) for a in aday])
sayac = {k: 0 for k in HEDEF}
for v in V:
	if v['c'] in ('yemek', 'kahve') and v.get('z') in sayac:
		sayac[v['z']] += 0   # mevcutlar hedefe sayılmaz: hedef = yeni eklenecek sayı
yeni = []
agirlik = [t[2] for t in TUR]
kullanilan = set()
for (y, x) in aday:
	s = semt_of(x, y)
	if s not in HEDEF or sayac[s] >= HEDEF[s]:
		continue
	p = (x + 0.5, y + 0.5)
	if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < ARA * ARA for q in yemek):
		continue
	if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < 16 for q in hepsi):
		continue
	if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < 81 for q in cami):
		continue
	tur = rng.choices(TUR, weights=agirlik)[0]
	for _ in range(20):
		ad = rng.choice(tur[3]).format(s=KISA.get(s, s))
		if ad not in kullanilan:
			break
	if ad in kullanilan:
		ad = ad + ' ' + KISA.get(s, s)
	kullanilan.add(ad)
	nid = ID0 + len(yeni)
	yeni.append({'id': nid, 'c': tur[1], 't': 3, 'n': ad, 'd': rng.choice(tur[4]), 'z': s, 'r': 0,
		'x': round(p[0] / W * 100, 3), 'y': round(p[1] / H * 100, 3), 'yay': 1})
	yemek.append(p)
	hepsi.append(p)
	sayac[s] += 1
json.dump(V + yeni, open('data/%s/venues.json' % BOLGE, 'w'), ensure_ascii=False, separators=(',', ':'))
from collections import Counter
print('eklenen', len(yeni), dict(sayac))
print(Counter(v['n'].split()[-1] for v in yeni).most_common(8))
