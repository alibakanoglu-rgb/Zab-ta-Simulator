#!/usr/bin/env python3
# v375 E7a-2: Park, sahil ve meydan kenarına yeni çay bahçeleri (kullanıcı 10.12: "kafe, restoran, çay bahçesi
# tarzı yeme içme mekânlarına girebilmemiz lazım"). Yarımadada yalnız 3 çay bahçesi vardı (Güvercin, Gülhane, Samatya).
# Aday karolar (açık alan kenarı, yürünebilir):
#   sahil : rıhtım/meydan/sokak karosu (8/2/1), 3 karo içinde su (0) → adında "Sahil" (cay_bahcesi3d deniz manzarası)
#   park  : sokak/meydan karosu (1/2), park (4) karosuna bitişik ve çevresinde >= 6 park karosu
#   meydan: meydan karosu (2), 5x5 çevresinin >= 14'ü meydan/park (geniş açık alan)
# Kurallar: başka çay bahçesinden >= ARA karo, herhangi bir mekândan >= 3 karo, camiden >= 7 karo, semt başına <= 2.
# Adında "Çay Bahçesi" geçer → cay_bahcesi3d.gd ile içine girilir; dış görünümü world3d/cay_bahcesi_dis3d.gd kurar.
# Belirlenimli; yeniden çalıştırınca önceki eklemeleri (ID0 <= id < ID0 + 100) silip yeniden yazar.
import json, random
import numpy as np
from PIL import Image
from scipy import ndimage

BOLGE = 'yarimada'
ID0 = 6201
ARA = 22
SEMT_MAX = 2
KISA = {'Eminönü': 'Eminönü', 'Sirkeci': 'Sarayburnu', 'Sultanahmet': 'Sultanahmet', 'Beyazıt': 'Beyazıt', 'Süleymaniye-Vefa': 'Vefa',
	'Aksaray-Laleli': 'Aksaray', 'Kumkapı-Yenikapı': 'Kumkapı', 'Fener-Balat': 'Fener', 'Çapa-Şehremini': 'Çapa',
	'Samatya-Yedikule': 'Yedikule', 'Edirnekapı-Karagümrük': 'Edirnekapı', 'Karaköy-Galata': 'Karaköy'}
AD = {'sahil': ['{s} Sahil Çay Bahçesi', 'Rıhtım Çay Bahçesi ({s} Sahil)'],
	'park': ['{s} Parkı Çay Bahçesi', 'Çınaraltı Çay Bahçesi', 'Aile Çay Bahçesi ({s})'],
	'meydan': ['{s} Meydan Çay Bahçesi', 'Şadırvan Çay Bahçesi ({s})']}
ACIK = {'sahil': ['Rıhtım kenarı, deniz manzarası; çaycı tepsiyle masa arasında koşar.', 'Vapur düdüğü, tavla şakırtısı; çay ince belli bardakta, demli.'],
	'park': ['Çınar gölgesinde ekose örtülü masalar; aileler semaverli çay söyler.', 'Park kenarı, salıncak sesi; emekliler tavla, gençler okey.'],
	'meydan': ['Meydanın köşesinde tabureli çay bahçesi; güvercinler masa altında.', 'Çarşı molası: esnaf ayakta bir çay, turist oturup üç çay.']}

T = np.array(Image.open('data/%s/tiles.png' % BOLGE).convert('RGB'))[:, :, 0]
H, W = T.shape
TUM = json.load(open('data/%s/venues.json' % BOLGE))
V = [v for v in TUM if not (ID0 <= int(v['id']) < ID0 + 100)]
SEMT = json.load(open('data/semtler.json'))[BOLGE]
rects = [(s['ad'], s['rect']) for s in SEMT.values() if isinstance(s, dict) and 'rect' in s]


def semt_of(x, y):
	for ad, r in rects:
		if r[0] <= x <= r[2] and r[1] <= y <= r[3]:
			return ad
	return ''


def tile_of(v):
	return v['x'] / 100 * W, v['y'] / 100 * H


bahce = [tile_of(v) for v in V if 'Çay Bahçesi' in v['n']]
hepsi = [tile_of(v) for v in V]
cami = [tile_of(v) for v in V if 'Camii' in v['n'] or v['n'].startswith('Ayasofya')]
su3 = ndimage.binary_dilation(T == 0, iterations=3)
park_say = ndimage.uniform_filter((T == 4).astype(float), size=5) * 25
acik_say = ndimage.uniform_filter(np.isin(T, [2, 4]).astype(float), size=5) * 25
park_kom = ndimage.binary_dilation(T == 4, structure=np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]]))
tur = np.full(T.shape, '', dtype=object)
tur[np.isin(T, [1, 2, 8]) & su3] = 'sahil'
m = np.isin(T, [1, 2]) & park_kom & (park_say >= 6) & (tur == '')
tur[m] = 'park'
m = (T == 2) & (acik_say >= 14) & (tur == '')
tur[m] = 'meydan'
lab, _n = ndimage.label(np.isin(T, [1, 2, 4, 5, 6, 7, 8, 13]))   # yürünebilir; yalnız ana ağa bağlı karolar (H3)
ana = np.argmax(np.bincount(lab.ravel())[1:]) + 1
tur[lab != ana] = ''
aday = [tuple(a) for a in np.argwhere(tur != '')]
rng = random.Random(1011)
rng.shuffle(aday)
sayac = {}
tur_say = set()                                   # semt başına her türden en çok bir (sahil + park/meydan karışık)
yeni = []
kullanilan = set(v['n'] for v in V)
for (y, x) in aday:
	s = semt_of(x, y)
	if s not in KISA or sayac.get(s, 0) >= SEMT_MAX or (s, tur[y, x]) in tur_say:
		continue
	p = (x + 0.5, y + 0.5)
	if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < ARA * ARA for q in bahce):
		continue
	if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < 9 for q in hepsi):
		continue
	if any((p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < 49 for q in cami):
		continue
	t = tur[y, x]
	ad = None
	for k in rng.sample(AD[t], len(AD[t])):
		a = k.format(s=KISA[s])
		if a not in kullanilan:
			ad = a
			break
	if ad is None:
		continue
	kullanilan.add(ad)
	yeni.append({'id': ID0 + len(yeni), 'c': 'kahve', 't': 2, 'n': ad, 'd': rng.choice(ACIK[t]), 'z': s, 'r': 0,
		'x': round(p[0] / W * 100, 3), 'y': round(p[1] / H * 100, 3), 'yay': 2})
	bahce.append(p)
	hepsi.append(p)
	sayac[s] = sayac.get(s, 0) + 1
	tur_say.add((s, t))
json.dump(V + yeni, open('data/%s/venues.json' % BOLGE, 'w'), ensure_ascii=False, separators=(',', ':'))
print('eklenen', len(yeni), sayac)
for v in yeni:
	print(' ', v['n'], v['z'])
