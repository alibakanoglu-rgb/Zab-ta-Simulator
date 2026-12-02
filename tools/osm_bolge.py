# v172 K3: Gerçek ölçekli bölge üretici (OpenStreetMap → oyun karo haritası).
# Kullanım (proje kökünden): python3 tools/osm_bolge.py
# Girdi:  art/referans/osm/yollar.json.gz (yollar), art/referans/osm/yarimada_ek.json.gz (kıyı, park, cami, ray, iskele)
#         data/venues.json, data/semtler.json, tools/zones.json, data/devriye.json, data/transit.json (İstanbul kaynakları)
# Çıktı:  data/yarimada/{tiles.png, mapview.png, venues.json, routes.json, transit.json, devriye.json, seyir.json},
#         data/semtler.json "yarimada" girdisi, tools/osm_onizleme.png
# Ölçek: 1 karo = 6 m (oyunun kuralı). Eşdikdörtgen izdüşüm (enlem 41.015'te), kuzey yukarı.
# Harita verisi © OpenStreetMap katkıcıları (ODbL) — oyunda kaynak yazısı gerekir.
import json, gzip, math, os, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(KOK)
OUT = 'data/yarimada'
os.makedirs(OUT, exist_ok=True)

LAT0, LAT1 = 40.995, 41.036
LON0, LON1 = 28.918, 28.996
M = 6.0
KX = 111320.0 * math.cos(math.radians((LAT0 + LAT1) / 2)) / M
KY = 110950.0 / M
W = int(round((LON1 - LON0) * KX))
H = int(round((LAT1 - LAT0) * KY))
SS = 4                                       # alt örnekleme (çizgi kalınlığı doğru olsun)
ID_OFS = 5000                                # İstanbul mekân kimliği + 5000 (deneme bölgesi; "kaynak" alanında asıl id)

WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
WALK = [STREET, PLAZA, PARK, ROAD, RAIL, BRIDGE, QUAY, SAND]


def tx(lon, lat):
	return ((lon - LON0) * KX, (LAT1 - lat) * KY)


def ll(x, y):
	return (LON0 + x / KX, LAT1 - y / KY)


def icinde(lon, lat, pay=0.004):
	return LON0 - pay <= lon <= LON1 + pay and LAT0 - pay <= lat <= LAT1 + pay


# ---------- veri ----------
Y = json.load(gzip.open('art/referans/osm/yollar.json.gz', 'rt'))['yollar']
for r in Y:
	c = r['c']
	r['p'] = [((c[i] + 2800000) / 1e5, (c[i + 1] + 4090000) / 1e5) for i in range(0, len(c), 2)]
Y = [r for r in Y if any(icinde(lo, la) for lo, la in r['p'])]
EK = json.load(gzip.open('art/referans/osm/yarimada_ek.json.gz', 'rt'))['ogeler']
print('boyut %dx%d karo (%.1f x %.1f km), yol %d, ek %d' % (W, H, W * M / 1000, H * M / 1000, len(Y), len(EK)))


def maske(cizgiler=None, alanlar=None, esik=0.4):
	"""Alt örneklemeli maske: cizgiler [(pts lon/lat, kalınlık m)], alanlar [pts]. Döner: karo bool (kaplama ≥ %40)."""
	im = Image.new('L', (W * SS, H * SS))
	d = ImageDraw.Draw(im)
	for pts in (alanlar or []):
		q = [(tx(lo, la)[0] * SS, tx(lo, la)[1] * SS) for lo, la in pts]
		if len(q) >= 3:
			d.polygon(q, fill=255)
	for pts, km in (cizgiler or []):
		q = [(tx(lo, la)[0] * SS, tx(lo, la)[1] * SS) for lo, la in pts]
		w = max(1, int(round(km / M * SS)))
		if len(q) >= 2:
			d.line(q, fill=255, width=w, joint='curve')
			r = w / 2.0
			for (a, b) in (q[0], q[-1]):
				d.ellipse((a - r, b - r, a + r, b + r), fill=255)
	a = np.asarray(im, np.float32).reshape(H, SS, W, SS).mean(axis=(1, 3)) / 255.0
	return a >= esik


# ---------- kara / deniz: kıyı çizgisi bariyer, denizden tohumla taşma ----------
kiyi = [(o['p'], 2.0) for o in EK if o.get('natural') == 'coastline']
bar = Image.new('L', (W, H))
db = ImageDraw.Draw(bar)
uclar = []
for pts, _ in kiyi:
	q = [tx(lo, la) for lo, la in pts]
	db.line(q, fill=255, width=2)
	uclar += [q[0], q[-1]]
# parçaların uçları arasındaki küçük boşlukları kapat (deniz karaya sızmasın)
for i, a in enumerate(uclar):
	for b in uclar[i + 1:]:
		if 0.0 < math.hypot(a[0] - b[0], a[1] - b[1]) < 8.0:
			db.line([a, b], fill=255, width=2)
bar = np.asarray(bar) > 0
TOHUM = [(28.955, 40.997), (28.96, 41.027), (28.99, 41.018), (28.994, 41.03)]
lab, n = ndimage.label(~bar)
deniz = np.zeros((H, W), bool)
for lo, la in TOHUM:
	x, y = tx(lo, la)
	x, y = int(x), int(y)
	if 0 <= x < W and 0 <= y < H and lab[y, x] > 0:
		deniz |= lab == lab[y, x]
kara = ~deniz
kara = ndimage.binary_opening(kara, iterations=1) | (kara & bar)
# göl/havuz (natural=water) küçük su
gol = maske(alanlar=[o['p'] for o in EK if o.get('natural') == 'water' and o.get('alan')])
print('kara oranı %.2f' % kara.mean())

# ---------- karolar ----------
T = np.full((H, W), WATER, np.uint8)
T[kara] = BUILD

YESIL = {('leisure', 'park'), ('leisure', 'garden'), ('landuse', 'grass'), ('landuse', 'cemetery'), ('landuse', 'forest'), ('natural', 'wood')}
yesil = maske(alanlar=[o['p'] for o in EK if o.get('alan') and any(o.get(k) == v for k, v in YESIL)])
saha = maske(alanlar=[o['p'] for o in EK if o.get('alan') and o.get('leisure') == 'pitch'])
T[kara & yesil] = PARK
T[kara & saha] = PITCH

# yaya alanları (area:highway / pedestrian alan) → meydan
meydan = maske(alanlar=[r['p'] for r in Y if r.get('a') and r['h'] in ('pedestrian', 'footway', 'service', 'residential')])
T[kara & meydan] = PLAZA

ARAC = {'motorway': 24, 'trunk': 22, 'primary': 16, 'secondary': 13, 'tertiary': 10, 'motorway_link': 9, 'trunk_link': 9,
	'primary_link': 8, 'secondary_link': 8, 'tertiary_link': 7}
SOKAK = {'residential': 7, 'unclassified': 7, 'living_street': 6.5, 'busway': 7, 'pedestrian': 7, 'service': 6}
YAYA = {'footway': 5, 'steps': 5, 'path': 4}


def kullan(r):
	if r.get('a') or r.get('t') in ('yes', 'building_passage') or str(r.get('y', '0')).startswith('-'):
		return False                             # alan, tünel, yer altı
	if r['h'] == 'service' and r.get('sv') in ('parking_aisle', 'driveway', 'drive-through'):
		return False
	if r['h'] in YAYA and r.get('fw') in ('sidewalk', 'crossing'):
		return False                             # kaldırım ve geçit çizgisi zaten yolun parçası
	return True


yol_m = maske([(r['p'], ARAC[r['h']]) for r in Y if r['h'] in ARAC and kullan(r)], esik=0.3)
sok_m = maske([(r['p'], SOKAK[r['h']]) for r in Y if r['h'] in SOKAK and kullan(r)], esik=0.22)
yaya_m = maske([(r['p'], YAYA[r['h']]) for r in Y if r['h'] in YAYA and kullan(r)], esik=0.3)
kopru_m = maske([(r['p'], ARAC.get(r['h'], SOKAK.get(r['h'], 5))) for r in Y if r.get('b') and (r['h'] in ARAC or r['h'] in SOKAK) and not r.get('a')])
T[kara & yaya_m & ~np.isin(T, [PARK, PITCH])] = STREET
T[kara & sok_m & (T != PITCH)] = STREET
T[kara & yol_m] = ROAD
T[~kara & (kopru_m | (yol_m & ndimage.binary_dilation(kara, iterations=2)))] = BRIDGE
T[~kara & kopru_m] = BRIDGE

# tramvay: hattın karoları RAIL, çevresi (≈1 karo) meydan (raylar binadan geçmesin)
tram = [o for o in EK if o.get('railway') == 'tram']
rail = [o for o in EK if o.get('railway') in ('rail', 'light_rail') and o.get('tunnel') != 'yes']
ray_m = maske([(o['p'], 3.0) for o in tram])
ray_k = maske([(o['p'], 9.0) for o in tram])
T[kara & ray_k & (T == BUILD)] = PLAZA
T[kara & ray_m & ~np.isin(T, [ROAD])] = RAIL
T[kara & ray_m & (T == ROAD)] = ROAD
tren_m = maske([(o['p'], 5.0) for o in rail])
T[kara & tren_m & np.isin(T, [BUILD, STREET, PARK])] = RAIL

# camiler ve büyük ibadet yerleri: avlu meydan, ortada simge karo (venues'a da eklenir)
camiler = []
for o in EK:
	if o.get('amenity') != 'place_of_worship' or not o.get('alan'):
		continue
	xs = [tx(lo, la) for lo, la in o['p']]
	A = 0.0
	for (x0, y0), (x1, y1) in zip(xs, xs[1:] + xs[:1]):
		A += x0 * y1 - x1 * y0
	A = abs(A) / 2 * M * M
	if A < 500:
		continue
	cx = sum(p[0] for p in xs) / len(xs)
	cy = sum(p[1] for p in xs) / len(xs)
	camiler.append({'n': o.get('name', ''), 'x': cx, 'y': cy, 'A': A, 'p': o['p'], 'din': o.get('religion', '')})
avlu = maske(alanlar=[c['p'] for c in camiler])
T[kara & avlu & np.isin(T, [BUILD, STREET])] = PLAZA

# iskele ve dalgakıran: su üstünde rıhtım
isk = maske([(o['p'], 8.0) for o in EK if o.get('man_made') in ('pier', 'breakwater') and not o.get('alan')],
	alanlar=[o['p'] for o in EK if o.get('man_made') in ('pier', 'breakwater') and o.get('alan')])
T[~kara & isk] = QUAY

# kıyı şeridi: denize bakan kara karosu rıhtım (yol ve ray değilse)
kiy = kara & ndimage.binary_dilation(~kara, iterations=1) & ~np.isin(T, [ROAD, RAIL, BRIDGE])
T[kiy] = QUAY
T[kara & gol & (T == PARK)] = WATER

# ---------- mekânlar ----------
SEMT = {   # gerçek enlem/boylam kutuları (lat0, lat1, lon0, lon1); sıra önemli: ilk eşleşen
	'eminonu': (41.0145, 41.0200, 28.962, 28.975),
	'sirkeci': (41.0110, 41.0185, 28.974, 28.988),
	'sultanahmet': (40.9990, 41.0115, 28.970, 28.990),
	'beyazit': (41.0060, 41.0145, 28.955, 28.972),
	'suleymaniye': (41.0145, 41.0230, 28.948, 28.966),
	'aksaray': (41.0030, 41.0160, 28.938, 28.956),
	'kumkapi': (40.9980, 41.0070, 28.945, 28.972),
	'balat': (41.0220, 41.0360, 28.935, 28.956),
	'capa': (41.0080, 41.0230, 28.918, 28.940),
	'samatya': (40.9950, 41.0080, 28.918, 28.945),
	'edirnekapi': (41.0230, 41.0360, 28.918, 28.935),
	'karakoy': (41.0200, 41.0360, 28.966, 28.996),
}
SJ = json.load(open('data/semtler.json'))
ZJ = json.load(open('tools/zones.json'))
semt_rect = {}
for k, (a0, a1, o0, o1) in SEMT.items():
	x0, y1 = tx(o0, a0)
	x1, y0 = tx(o1, a1)
	semt_rect[k] = [max(0, int(x0)), max(0, int(y0)), min(W, int(x1)), min(H, int(y1))]
B = np.zeros((H, W), np.uint8)
for k, (x0, y0, x1, y1) in reversed(list(semt_rect.items())):
	B[y0:y1, x0:x1] = int(ZJ.get(k, {}).get('stil', 0))
yeni = {}
for k, rc in semt_rect.items():
	e = dict(SJ['istanbul'][k])
	e['rect'] = rc
	yeni[k] = e
SJ['yarimada'] = yeni
json.dump(SJ, open('data/semtler.json', 'w'), ensure_ascii=False, indent=1)

# İstanbul mekânları: eski haritadaki yeri eski semt dikdörtgeninde göreli konum → yeni semt dikdörtgeni.
# Bilinen yapılar gerçek koordinatla; camiler OSM'deki aynı adlı yapıya oturur.
GERCEK = {
	'Ayasofya': (41.0086, 28.9802), 'Sultanahmet Meydanı': (41.0058, 28.9752), 'Sultanahmet Camii': (41.0054, 28.9768),
	'Topkapı Sarayı': (41.0115, 28.9834), 'Süleymaniye Camii': (41.0162, 28.9639), 'Yeni Camii': (41.0170, 28.9714),
	'Mısır Çarşısı': (41.0165, 28.9706), 'Kapalıçarşı': (41.0107, 28.9681), 'Beyazıt Meydanı': (41.0103, 28.9640),
	'Sirkeci Garı': (41.0150, 28.9773), 'Eminönü İskelesi': (41.0177, 28.9740), 'Galata Kulesi': (41.0256, 28.9741),
	'Karaköy İskelesi': (41.0213, 28.9768), 'Karaköy Meydanı': (41.0222, 28.9757), 'Yenikapı Aktarma': (41.0047, 28.9513),
	'Yenikapı İskelesi': (41.0002, 28.9530), 'Gülhane': (41.0132, 28.9812), 'Kumkapı Meydanı': (41.0038, 28.9650),
	'Kabataş İskelesi': (41.0332, 28.9935), 'Galataport': (41.0270, 28.9825), 'Yerebatan': (41.0084, 28.9779),
	'Çemberlitaş': (41.0085, 28.9715), 'Laleli': (41.0092, 28.9560), 'Aksaray': (41.0075, 28.9505), 'Balat': (41.0292, 28.9486),
	'Fener': (41.0290, 28.9515), 'Samatya': (41.0008, 28.9328), 'Yedikule': (40.9945, 28.9230), 'Bozdoğan': (41.0157, 28.9555),
	'Tophane': (41.0265, 28.9805), 'Rüstem Paşa': (41.0177, 28.9690), 'Hobyar': (41.0160, 28.9750),
	# T1 tramvay durakları (gerçek istasyon yerleri; tramvay.gd durağı rayın üstüne izdüşürür)
	'T1 Karaköy': (41.0225, 28.9762), 'T1 Eminönü': (41.0172, 28.9728), 'T1 Sirkeci': (41.0148, 28.9768),
	'T1 Gülhane': (41.0128, 28.9798), 'T1 Sultanahmet': (41.0083, 28.9773), 'T1 Çemberlitaş': (41.0086, 28.9716),
	'T1 Beyazıt': (41.0099, 28.9656), 'T1 Laleli': (41.0093, 28.9568), 'T1 Aksaray': (41.0076, 28.9503),
	'T1 Yusufpaşa': (41.0086, 28.9445), 'T1 Haseki': (41.0101, 28.9373), 'T1 Çapa': (41.0128, 28.9300),
	'T1 Tophane': (41.0265, 28.9822),
	# v175 K4 kıyı mantığı (harita_denetim H4): iskele ve sahil mekânları gerçek kıyı noktasında
	'Balat İskelesi': (41.0303, 28.9488), 'Kasımpaşa İskelesi': (41.0318, 28.9655),
	'Samatya Sahil Çay Bahçesi': (40.9993, 28.9340), 'Rıhtım Usta Balık Lokantası': (41.0215, 28.9735),
	'Şel Benzin İstasyonu (Sahil Yolu)': (41.0022, 28.9600),
}
GER_ON = ['Karaköy Meydanı', 'Yenikapı Aktarma', 'Yenikapı İskelesi', 'Kabataş İskelesi']
V0 = json.load(open('data/venues.json'))
VW, VH = 1408, 768
osm_cami = {c['n']: c for c in camiler if c['n']}
DISARI_SEMT = {'Fenerbahçe'}     # v175: eski haritada yarımada semt kutusuna düşen Anadolu yakası mekânları
V = []
kaynak_semt = {}
for v in V0:
	if v.get('z') in DISARI_SEMT:
		continue
	ox, oy = v['x'] / 100 * VW, v['y'] / 100 * VH
	sk = None
	for k in SEMT:
		x0, y0, x1, y1 = SJ['istanbul'][k]['rect']
		if x0 <= ox < x1 and y0 <= oy < y1:
			sk = k
			break
	g = None
	for ad, (la, lo) in sorted(GERCEK.items(), key=lambda e: -len(e[0])):     # v175: en uzun ad önce (Balat İskelesi ≠ Balat)
		if v['n'].startswith(ad) or (ad in v['n'] and ad in GER_ON) or v['n'] == ad:
			g = (la, lo)
			break
	if g is None and v['n'] in osm_cami:
		c = osm_cami[v['n']]
		g = (ll(c['x'], c['y'])[1], ll(c['x'], c['y'])[0])
	if sk is None and g is None:
		continue
	if g is not None:
		if not icinde(g[1], g[0], 0.0):
			continue
		nx, ny = tx(g[1], g[0])
	else:
		x0, y0, x1, y1 = SJ['istanbul'][sk]['rect']
		u, w2 = (ox - x0) / (x1 - x0), (oy - y0) / (y1 - y0)
		X0, Y0, X1, Y1 = semt_rect[sk]
		nx, ny = X0 + u * (X1 - X0), Y0 + w2 * (Y1 - Y0)
	e = dict(v)
	e.pop('pier', None)            # v176: İstanbul haritasının iskele kökü (m) burada yanlış yerde; iskele_yerlestir yeniden bulur
	e['kaynak'] = v['id']
	e['id'] = v['id'] + ID_OFS
	e['_x'], e['_y'] = nx, ny
	e['_gercek'] = g is not None
	V.append(e)
# T1 durakları: OSM tramvay çizgisinin en yakın noktasına otur
_ray_nok = np.array([tx(lo, la) for o in tram for lo, la in o['p']] or [(0.0, 0.0)])
for v in V:
	if v['n'].startswith('T1 ') or 'T1 Durağı' in v['n']:
		dd = np.hypot(_ray_nok[:, 0] - v['_x'], _ray_nok[:, 1] - v['_y'])
		i = int(dd.argmin())
		v['_x'], v['_y'] = float(_ray_nok[i, 0]), float(_ray_nok[i, 1])
		v['_gercek'] = True
# OSM'deki büyük camiler mekân listesinde yoksa simge yapı olarak eklenir (gökyüzü silueti)
var_adlar = {v['n'] for v in V}
nid = 5900
for c in sorted(camiler, key=lambda c: -c['A']):
	if c['din'] and c['din'] != 'muslim':
		continue
	n = c['n']
	if not n or n in var_adlar or c['A'] < 900:
		continue
	if min(c['x'], c['y'], W - 1 - c['x'], H - 1 - c['y']) < 15:
		continue                  # v175: harita kenarındaki cami (Taksim, Dolmabahçe) yarısı kilitli şeritte kalıyordu
	if 'Cami' not in n:
		n = n + ' Camii' if 'Mescid' not in n else n
	if not n.endswith('Camii') and 'Camii' not in n:
		continue
	V.append({'id': nid, 'c': 'landmark', 't': 1 if c['A'] > 4500 else 2, 'n': n, 'd': 'Mahallenin camisi; avluda çeşme, kedi ve emekli cemaat.',
		'z': '', 'r': 1, '_x': c['x'], '_y': c['y'], '_gercek': True, 'osm': True})
	var_adlar.add(n)
	nid += 1
	if nid > 5960:
		break

# simge yapı tabanı ve mekân girişleri
# v177 (kullanıcı testi): SIMGE_KARO = False → simge yapının yeri yalnız meydan olarak açılır, LANDMARK (geçilmez) karo
# çizilmez. Eskiden her t=1 simge mekânına (Sultanahmet Meydanı, Kapalıçarşı, Beyazıt Meydanı dahil, 3D modeli
# olmayanlar da) 20-45 m'lik geçilmez daire konuyordu → modelin çevresinde/yerinde "düz, içinden geçilemeyen boşluk".
# Modeli olan yapıların çarpışmasını v166 world3d/yapi_carpisma.gd kendi parçalarından kuruyor.
SIMGE_KARO = False
img = Image.fromarray(T)
d = ImageDraw.Draw(img)
for v in V:
	x, y = v['_x'], v['_y']
	if 'Stad' in v['n']:
		continue
	if v['c'] == 'landmark' and v['t'] == 1 and v.get('_gercek'):
		r = 3.2 if 'Camii' in v['n'] or v['n'].startswith('Ayasofya') else 1.8
		d.ellipse([x - r - 2.5, y - r - 2.5, x + r + 2.5, y + r + 2.5], fill=PLAZA)
		if SIMGE_KARO:
			d.ellipse([x - r, y - r, x + r, y + r], fill=LANDMARK)
	elif v['c'] == 'landmark' and v.get('osm'):
		d.ellipse([x - 3.5, y - 3.5, x + 3.5, y + 3.5], fill=PLAZA)
		if SIMGE_KARO:
			d.ellipse([x - 1.4, y - 1.4, x + 1.4, y + 1.4], fill=LANDMARK)
T = np.array(img)
T[~kara & ~np.isin(T, [BRIDGE, QUAY])] = WATER
# harita kenarı: 3 karoluk geçilmez şerit (dışarısı uzak şehir silueti)
ker = np.zeros((H, W), bool)
ker[:3, :] = ker[-3:, :] = True
ker[:, :3] = ker[:, -3:] = True
T[ker & kara] = LOCKED

# v174: kara içindeki küçük su parçaları (Sultanahmet/Ayasofya fıskiyeleri, park havuzları; <200 karo) arazide
# krater açıyordu (su = deniz seviyesi) → parkta çim, değilse meydan
_sl, _sn = ndimage.label(T == WATER)
_ss = ndimage.sum(np.ones_like(_sl), _sl, range(1, _sn + 1))
_kucuk = np.isin(_sl, [i + 1 for i, s_ in enumerate(_ss) if s_ < 200]) & kara
_parkli = ndimage.binary_dilation(T == PARK, iterations=2)
T[_kucuk & _parkli] = PARK
T[_kucuk & ~_parkli] = PLAZA

# v173 K5: yol kavşaklarında kalan 1-2 karoluk bina kırıntıları (6-12 m'lik "kule") meydan olur
_kl, _kn = ndimage.label(T == BUILD)
_ks = ndimage.sum(np.ones_like(_kl), _kl, range(1, _kn + 1))
T[np.isin(_kl, [i + 1 for i, s_ in enumerate(_ks) if s_ <= 2]) & kara] = PLAZA

# erişim: yürünebilir büyük bileşen; mekânı en yakın geçerli karoya taşı (bina önü tercih)
walk = np.isin(T, WALK)
lab, n = ndimage.label(walk)
sz = ndimage.sum(np.ones_like(walk), lab, range(1, n + 1))
good = np.isin(lab, [i + 1 for i, s in enumerate(sz) if s >= 3000])
T[walk & ~good & kara & ~np.isin(T, [PARK, PITCH])] = BUILD
on_bina = good & ndimage.binary_dilation(T == BUILD, iterations=1) & np.isin(T, [STREET, PLAZA, ROAD, QUAY])
_, (jy, jx) = ndimage.distance_transform_edt(~on_bina, return_indices=True)
_, (gy, gx) = ndimage.distance_transform_edt(~good, return_indices=True)
tasinan = []
# v175 K4 (harita_denetim H4): adı kıyı diyen mekân (iskele, sahil) suya 4 karodan yakın ana ağ karosuna çekilir
_suz = ndimage.distance_transform_edt(T != WATER)
_kg = good & (_suz <= 4)
_, (ky_, kx_) = ndimage.distance_transform_edt(~_kg, return_indices=True)
KIYI_AD = ('İskele', 'Sahil', 'Rıhtım', 'Plaj')
for v in V:
	x, y = int(min(W - 1, max(0, v['_x']))), int(min(H - 1, max(0, v['_y'])))
	if any(k in v['n'] for k in KIYI_AD) and _suz[y, x] > 6 and not v['n'].startswith('T1 '):
		v['_x'], v['_y'] = float(kx_[y, x]), float(ky_[y, x])
		v['_gercek'] = True
for v in V:
	x, y = int(min(W - 1, max(0, v['_x']))), int(min(H - 1, max(0, v['_y'])))
	if v['c'] == 'landmark' and T[y, x] == LANDMARK:
		pass
	elif v['c'] in ('landmark', 'park', 'ulasim', 'olay', 'scooter') or v.get('_gercek'):
		if not good[y, x]:
			nx2, ny2 = int(gx[y, x]), int(gy[y, x])
			tasinan.append((v['n'], round(math.hypot(nx2 - x, ny2 - y) * M)))
			x, y = nx2, ny2
	else:
		nx2, ny2 = int(jx[y, x]), int(jy[y, x])
		if (nx2, ny2) != (x, y):
			tasinan.append((v['n'], round(math.hypot(nx2 - x, ny2 - y) * M)))
		x, y = nx2, ny2
	v['x'] = round((x + 0.5) / W * 100, 3)
	v['y'] = round((y + 0.5) / H * 100, 3)
uzak = [t for t in tasinan if t[1] > 60]
print('mekân %d (OSM camisi %d), 60 m+ taşınan %d: %s' % (len(V), sum(1 for v in V if v.get('osm')), len(uzak), uzak[:6]))
for v in V:
	for k in ('_x', '_y', '_gercek'):
		v.pop(k, None)
json.dump(V, open(OUT + '/venues.json', 'w'), ensure_ascii=False, separators=(',', ':'))
vid = {v['kaynak']: v['id'] for v in V if 'kaynak' in v}

# ---------- v175 K4/K5: simge yapı altındaki binalar ve kapalı kalan simge yapılar ----------
# harita_denetim.py H1: cami/saray/iskele ayak izinin altındaki BİNA karoları meydan olur (3D'de iç içe yapı olmasın).
# H3: çevresi (5 karo) ana ağa değmeyen simge yapıya (Kapalıçarşı: han bloğunun ortası) en yakın ana karoya
# 1 karoluk meydan geçidi açılır (çarşı kapısı).
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(KOK, 'tools'))
from carpisma_denetim import ayak_izi, karolar
temiz = 0
for v in V:
	x, y = int(v['x'] / 100 * W), int(v['y'] / 100 * H)
	iz, _ = ayak_izi(v['n'], int(v.get('t', 2)))
	for parca in iz or []:
		for (kx, ky) in karolar(parca, (x + 0.5) * M, (y + 0.5) * M):
			if 0 <= kx < W and 0 <= ky < H and T[ky, kx] == BUILD:
				T[ky, kx] = PLAZA
				temiz += 1
	if v['c'] == 'landmark' and not good[max(0, y - 5):y + 6, max(0, x - 5):x + 6].any():
		hx, hy = int(gx[y, x]), int(gy[y, x])
		adim = int(max(abs(hx - x), abs(hy - y)))
		ox_, oy_ = x, y
		for i in range(adim + 1):
			px = int(round(x + (hx - x) * i / max(1, adim)))
			py = int(round(y + (hy - y) * i / max(1, adim)))
			for qx, qy in ((px, py), (px, oy_), (px + 1, py), (px, py + 1)):   # 4-bağlı, 2 karo geniş geçit
				if 0 <= qx < W and 0 <= qy < H and T[qy, qx] == BUILD:
					T[qy, qx] = PLAZA
			ox_, oy_ = px, py
		print('simge yapıya geçit:', v['n'], adim * M, 'm')
print('simge yapı altından kaldırılan bina karosu', temiz)

# ---------- v173 K5: iç avlu + yola dönük parseller ----------
# Gerçek yarımada adaları 60-150 m; binalar sokaktan 12-18 m derin, arkada bahçe/avlu. Burada:
#  1) sokaktan 4+ karo (>18 m) içerideki bina karoları iç avlu/arka bahçe olur (PARK: ağaçlı yeşil),
#     4 karodan küçük avlu parçaları yeniden bina olur;
#  2) cephe karolarına 2-3 karo aralıklı tohum atılır; adadaki her bina karosu en yakın tohumun parseline girer
#     → parsel sokağa dik şerit, köşede L biçimli köşe binası; parselin tüm karoları aynı G (kat, renk) alır.
# Kapatma: AVLU = False ve PARSEL = False → v172 görünümü (3x3 ızgara parsel, avlusuz dolu ada).
AVLU = True
PARSEL = True
AVLU_D = 4.0              # sokaktan bu kadar karo (ve fazlası) içeride avlu
TOHUM_R = 2.3             # parsel tohumları arası en az mesafe (karo): cephe 12-18 m
bina = T == BUILD
icd = ndimage.distance_transform_edt(bina)           # en yakın bina-dışı karoya uzaklık (karo)
avlu_m = np.zeros((H, W), bool)
if AVLU:
	avlu_m = bina & (icd >= AVLU_D)
	# çarşı bölgesi (Kapalıçarşı–Mahmutpaşa–Tahtakale hanları) bitişik nizam dolu kalır
	for la0, la1, lo0, lo1 in [(41.0090, 41.0172, 28.9635, 28.9728)]:
		xa, ya = tx(lo0, la1)
		xb, yb = tx(lo1, la0)
		avlu_m[max(0, int(ya)):int(yb) + 1, max(0, int(xa)):int(xb) + 1] = False
	al, an = ndimage.label(avlu_m)
	asz = ndimage.sum(np.ones_like(al), al, range(1, an + 1))
	avlu_m &= np.isin(al, [i + 1 for i, s_ in enumerate(asz) if s_ >= 4])
	T[avlu_m] = PARK
	bina = T == BUILD
bl, nb = ndimage.label(bina)
yy, xx = np.mgrid[0:H, 0:W]
if PARSEL:
	cephe = bina & ndimage.binary_dilation(~bina & ~avlu_m, iterations=1)
	cy_, cx_ = np.nonzero(cephe)
	sira = np.random.default_rng(173).permutation(len(cy_))
	dolu = np.zeros((H, W), bool)
	tohum = np.zeros((H, W), bool)
	r = int(math.ceil(TOHUM_R))
	disk = [(dy, dx) for dy in range(-r, r + 1) for dx in range(-r, r + 1) if dy * dy + dx * dx < TOHUM_R * TOHUM_R]
	for k in sira:
		y0, x0 = int(cy_[k]), int(cx_[k])
		if dolu[y0, x0]:
			continue
		tohum[y0, x0] = True
		for dy, dx in disk:
			yb, xb = y0 + dy, x0 + dx
			if 0 <= yb < H and 0 <= xb < W:
				dolu[yb, xb] = True
	# cephesi olmayan (her yanı bina) adalar da en az bir tohum alsın
	pid = np.zeros((H, W), np.int64)
	for i, sl in enumerate(ndimage.find_objects(bl)):
		if sl is None:
			continue
		m = bl[sl] == i + 1
		t = tohum[sl] & m
		if not t.any():
			ys, xs = np.nonzero(m)
			t = np.zeros_like(m)
			t[ys[0], xs[0]] = True
		_, (iy, ix) = ndimage.distance_transform_edt(~t, return_indices=True)
		gy0, gx0 = sl[0].start, sl[1].start
		p = (iy + gy0) * W + (ix + gx0) + 1
		pid[sl][m] = p[m]
else:
	rng = np.random.default_rng(7)
	ox = rng.integers(0, 3, nb + 1)
	oy = rng.integers(0, 3, nb + 1)
	pid = bl.astype(np.int64) * 100000 + ((xx + ox[bl]) // 3) * 300 + ((yy + oy[bl]) // 3)
G = ((pid * 2654435761) >> 7 & 0xff).astype(np.uint8)
G[T != BUILD] = 0
if PARSEL:
	_, ps = np.unique(pid[T == BUILD], return_counts=True)
	print('parsel %d, ortalama %.1f karo (%.0f m²), avlu karosu %d, ada %d' % (len(ps), ps.mean(), ps.mean() * 36, int(avlu_m.sum()), nb))
Image.fromarray(np.dstack([T, G, B]).astype(np.uint8), 'RGB').save(OUT + '/tiles.png', optimize=True)


# ---------- hatlar (routes.json) ----------
def zincirle(parcalar, ayni_ad=True):
	"""Uç uca değen yolları birleştir (aynı ad ise). parcalar: [(ad, pts tile)]. Döner: [(ad, pts)]."""
	def key(p):
		return (round(p[0], 1), round(p[1], 1))
	kalan = [list(p) for p in parcalar]
	out = []
	while kalan:
		ad, pts = kalan.pop()
		pts = list(pts)
		degisti = True
		while degisti:
			degisti = False
			for i, (ad2, p2) in enumerate(kalan):
				if ayni_ad and ad2 != ad:
					continue
				if key(p2[0]) == key(pts[-1]):
					pts += p2[1:]
				elif key(p2[-1]) == key(pts[0]):
					pts = p2[:-1] + pts
				elif key(p2[-1]) == key(pts[-1]):
					pts += p2[::-1][1:]
				elif key(p2[0]) == key(pts[0]):
					pts = p2[::-1][:-1] + pts
				else:
					continue
				kalan.pop(i)
				degisti = True
				break
		out.append((ad, pts))
	return out


def sade(pts, eps=0.8):
	if len(pts) < 3:
		return pts
	a, b = np.array(pts[0]), np.array(pts[-1])
	ab = b - a
	L = np.linalg.norm(ab)
	en, ei = 0.0, 0
	for i in range(1, len(pts) - 1):
		p = np.array(pts[i])
		dd = abs(ab[0] * (p - a)[1] - ab[1] * (p - a)[0]) / L if L > 1e-6 else np.linalg.norm(p - a)
		if dd > en:
			en, ei = dd, i
	if en > eps:
		return sade(pts[:ei + 1], eps)[:-1] + sade(pts[ei:], eps)
	return [pts[0], pts[-1]]


def uzunluk(pts):
	return sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]))


R = []


def tek_mi(r):
	return str(r.get('o', 'no')) in ('yes', '-1', 'true', '1') or r.get('j') == 'roundabout'


def yon_pts(r):
	p = [tx(lo, la) for lo, la in r['p']]
	return p[::-1] if str(r.get('o')) == '-1' else p


def zincir_tek(parcalar):
	"""Tek yönlüleri yalnız uç→baş birleştir (yön bozulmasın)."""
	def key(p):
		return (round(p[0], 1), round(p[1], 1))
	kalan = [list(p) for p in parcalar]
	out = []
	while kalan:
		ad, pts = kalan.pop()
		pts = list(pts)
		degisti = True
		while degisti:
			degisti = False
			for i, (ad2, p2) in enumerate(kalan):
				if ad2 != ad:
					continue
				if key(p2[0]) == key(pts[-1]):
					pts += p2[1:]
				elif key(p2[-1]) == key(pts[0]):
					pts = p2[:-1] + pts
				else:
					continue
				kalan.pop(i)
				degisti = True
				break
		out.append((ad, pts))
	return out


SINIF = ('trunk', 'primary', 'secondary', 'tertiary')
ana2 = [(r.get('n', '?%d' % i), yon_pts(r)) for i, r in enumerate(Y) if r['h'] in SINIF and kullan(r) and not tek_mi(r)]
tek2 = [(r.get('n', '?%d' % i), yon_pts(r)) for i, r in enumerate(Y) if r['h'] in SINIF and kullan(r) and tek_mi(r)]
zin = [(a, p, False) for a, p in zincirle(ana2)] + [(a, p, True) for a, p in zincir_tek(tek2)]
zin = [(ad, sade([(round(x, 2), round(y, 2)) for x, y in pts]), t) for ad, pts, t in zin]
zin = [z for z in zin if uzunluk(z[1]) >= 35]
zin.sort(key=lambda z: -uzunluk(z[1]))
for i, (ad, pts, tek) in enumerate(zin[:80]):
	e = {'id': 'yo%d' % (i + 1), 'n': ad if not ad.startswith('?') else 'Ara cadde', 'k': 'yol', 'c': '#ffd54a', 'w': 3,
		'pts': [[round(x, 1), round(y, 1)] for x, y in pts], 'd': 'Gerçek yol (OSM).', 'dash': False}
	if tek:
		e['tek'] = True
	R.append(e)
# T1 tramvay: en uzun zincir (çift hatlıda biri)
tz = zincirle([('T1', [tx(lo, la) for lo, la in o['p']]) for o in tram], ayni_ad=False)
tz = [(a, sade(p, 0.5)) for a, p in tz]
tz.sort(key=lambda z: -uzunluk(z[1]))
if tz:
	R.append({'id': 'ray1', 'n': 'T1 Kabataş–Bağcılar Tramvayı', 'k': 'ray', 'c': '#3a7fe0', 'w': 3,
		'pts': [[round(x, 1), round(y, 1)] for x, y in tz[0][1]], 'd': 'Gerçek güzergâh (OSM).', 'dash': False})
json.dump(R, open(OUT + '/routes.json', 'w'), ensure_ascii=False, indent=1)
print('yol hattı %d (en uzun %.0f m), tramvay %s' % (len([r for r in R if r['k'] == 'yol']), uzunluk(zin[0][1]) * M if zin else 0,
	'%.0f m' % (uzunluk(tz[0][1]) * M) if tz else 'yok'))

# ---------- transit / devriye / seyir ----------
TR = json.load(open('data/transit.json'))
lines = []
for l in TR['lines']:
	st = [vid[s] for s in l['stops'] if s in vid]
	if len(st) >= 2 and l['n'].startswith('T1'):
		e = dict(l)
		e['stops'] = st
		lines.append(e)
json.dump({'_not': 'Tarihi Yarımada (gerçek ölçek) hatları; durak = mekân id (İstanbul id + %d).' % ID_OFS, 'lines': lines,
	'anlar': TR['anlar'], 'vapur_anlar': TR.get('vapur_anlar', []), 'halic_anlar': TR.get('halic_anlar', []),   # v176 Haliç hattı
	'vapur_ucret': next((int(l.get('ucret', 30)) for l in TR['lines'] if l['n'] == 'Vapur'), 30)},
	open(OUT + '/transit.json', 'w'), ensure_ascii=False, indent=1)
DV = json.load(open('data/devriye.json'))
sp = [dict(s, id=vid[s['id']]) for s in DV['spots'] if s['id'] in vid]
json.dump({'_not': DV['_not'], 'spots': sp, 'kinds': DV['kinds']}, open(OUT + '/devriye.json', 'w'), ensure_ascii=False, indent=1)
SEY = []
for ad, (la, lo, dx, dy) in {'Süleymaniye': (41.0168, 28.9640, 0.0, -1.0), 'Galata': (41.0256, 28.9741, -0.3, 0.95),
		'Sarayburnu': (41.0160, 28.9860, 0.6, -0.8), 'Samatya': (41.0000, 28.9330, 0.0, 1.0)}.items():
	x, y = tx(lo, la)
	SEY.append({'x': int(x), 'y': int(y), 'dir': [dx, dy], 'h': 20.0, 'semt': ad})
json.dump(SEY, open(OUT + '/seyir.json', 'w'), ensure_ascii=False, indent=1)

# ---------- önizleme ----------
PAL = [(176, 92, 62), (190, 110, 72), (160, 82, 58), (200, 170, 140), (150, 130, 115)]
col = np.zeros((H, W, 3), np.uint8)
base = {WATER: (40, 88, 128), STREET: (92, 94, 100), PLAZA: (190, 182, 165), PARK: (78, 128, 62), ROAD: (60, 62, 68),
	RAIL: (120, 108, 96), BRIDGE: (70, 72, 78), QUAY: (182, 176, 162), LOCKED: (64, 64, 66), STAND: (210, 210, 215),
	LANDMARK: (120, 130, 140), PITCH: (70, 140, 60), SAND: (226, 206, 150)}
for k, c in base.items():
	col[T == k] = c
pa = np.array(PAL, np.uint8)
col[T == BUILD] = pa[G[T == BUILD] % 5]
Image.fromarray(col).resize((W * 2, H * 2), Image.NEAREST).save(OUT + '/mapview.png', optimize=True)
on = Image.fromarray(col).resize((W, H))
do = ImageDraw.Draw(on)
for r in R:
	do.line([tuple(p) for p in r['pts']], fill=(255, 210, 60) if r['k'] == 'yol' else (60, 140, 255), width=1)
for v in V:
	x, y = v['x'] / 100 * W, v['y'] / 100 * H
	c = (255, 255, 255) if v['c'] == 'landmark' else (255, 80, 200)
	do.ellipse((x - 2, y - 2, x + 2, y + 2), fill=c)
on.save('tools/osm_onizleme.png')
print('karo türleri:', {k: int((T == k).sum()) for k in range(14) if (T == k).any()})

# v174: karo haritası değişince arazi (yedi tepe) yeniden üretilmeli
import subprocess
subprocess.run([sys.executable, 'tools/iskele_yerlestir.py', '--bolge', 'yarimada', '--yaz'], check=True)   # v176 Haliç iskeleleri
subprocess.run([sys.executable, 'tools/vapur_rota.py', 'yarimada', '--yaz'], check=True)                 # v176 Haliç hattı
subprocess.run([sys.executable, 'tools/arazi_uret.py', 'yarimada'], check=True)
