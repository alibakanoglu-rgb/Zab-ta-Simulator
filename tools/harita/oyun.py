#!/usr/bin/env python3
# v441 Gerçek ölçekli İstanbul — OYUN ÇIKTILARI (uret.py'den sonra çalışır).
# Mekânlar (kimlikler eski İstanbul ile AYNI), hatlar (eski kimliklerle geriye uyumlu: yol*, kopru*, ray*, mb*, vapur*, dis*),
# transit/devriye/seyir, semtler, tiles.png, mapview.png, manifest.json, qa/rapor.json + qa/rapor.md.
# Kural (Ali 13.12): gerçek koordinatlı mekân taşınmaz; hiçbir mekân sessizce düşmez ya da 60 m'den fazla taşınmaz.
import os, sys, json, gzip, math, ast, re, datetime
import numpy as np
import pyarrow.parquet as pq
import shapely
from PIL import Image, ImageDraw
from scipy import ndimage
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import proj

KOK = proj.KOK
os.chdir(KOK)
OUT = 'data/istanbul_gercek'
KAY = json.load(open(OUT + '/kaynak.json', encoding='utf-8'))
KAP = json.load(open(OUT + '/kapsam.json', encoding='utf-8'))
HAM = os.path.join('.harita_ham', KAY['surum'])
IZ = proj.Izgara()
W, H = IZ.w, IZ.h
M = 6.0
WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
WALK = [STREET, PLAZA, PARK, ROAD, RAIL, BRIDGE, QUAY, SAND, PITCH]
T = np.load(os.path.join(HAM, 'T.npy'))
G = np.load(os.path.join(HAM, 'G.npy'))
QA = json.load(open(OUT + '/qa/katman_rapor.json', encoding='utf-8'))
HATA = []


def karo(lon, lat):
	return IZ.karo(lon, lat)


# ---------- elle girilmiş konum tabloları (tools/istanbul_gercek.py'den; tek yerde kalsın diye ast ile okunur) ----------
_src = open('tools/istanbul_gercek.py', encoding='utf-8').read()
_tree = ast.parse(_src)
TAB = {}
for nd in _tree.body:
	if isinstance(nd, ast.Assign) and isinstance(nd.targets[0], ast.Name) and nd.targets[0].id in ('SEMT', 'GERCEK', 'GER_ON'):
		TAB[nd.targets[0].id] = ast.literal_eval(nd.value)
SEMT, GERCEK, GER_ON = TAB['SEMT'], TAB['GERCEK'], TAB['GER_ON']

# ---------- OSM adlı nesne dizini: elle girilen koordinatı aynı adlı OSM nesnesiyle doğrula ----------
ADLI = []
for f, kol in (('buildings_building', ['names', 'sources', 'geometry']), ('base_land_use', ['names', 'sources', 'geometry']),
		('base_infrastructure', ['names', 'sources', 'geometry', 'class'])):
	for r in pq.read_table(os.path.join(HAM, f + '.parquet'), columns=kol).to_pylist():
		n = (r.get('names') or {}).get('primary')
		if not n:
			continue
		g = shapely.from_wkb(r['geometry'])
		c = g.representative_point() if g.geom_type != 'Point' else g
		osm = next((s.get('record_id') for s in (r.get('sources') or []) if s.get('dataset') == 'OpenStreetMap'), None)
		if osm:
			ADLI.append((n.lower(), c.x, c.y, osm, f))


def _norm(s):
	return re.sub(r'[^a-zçğıöşü0-9 ]', ' ', s.lower()).split()


# Parodi/oyun adı ≠ OSM adı: aranacak gerçek OSM adı (konum doğrulaması için; oyun adı değişmez)
OSM_AD = {'T1 Çapa': 'Çapa Şehremini', 'T1 Karaköy': 'Karaköy', 'Kartaltaş Stadı': 'Tüpraş Stadyumu', 'Atabahçe Stadı': 'Şükrü Saracoğlu',
	'Hasköy İskelesi': 'Hasköy', 'Köprü balıkçıları': 'Galata Köprüsü', 'Kadıköy İskelesi': 'Kadıköy İskelesi', 'Üsküdar İskelesi': 'Üsküdar İskelesi',
	'Kadıköy Rıhtım ve Çarşı': '-', 'Topkapı Sarayı': 'Babüsselam',
	'Hipodrom': '-'}   # '-': elle. Kadıköy: ad eşleşmesi bir banka şubesine düşüyordu; Hipodrom: OSM'deki dört anıtın ortası


# Overture'da adı eşleşmeyen ya da aynı adlı başka nesneye (Kız Kulesi → Salacak'taki tekne durağı) düşen simgeler:
# Ali'nin OSM ana API referansındaki (13.12) poligon merkezi. (boylam, enlem, osm, kaynak türü)
OSM_REF = {'Kız Kulesi': (29.004064, 41.021111, 'r4429796@19 (OSM ana API, Ali referansı 13.12)', 'osm_api')}


def osm_dogrula(ad, lon, lat):
	ad = OSM_AD.get(ad, ad)
	"""Elle girilmiş konumun 400 m çevresinde adı eşleşen OSM nesnesi varsa onun konumu (gerçek)."""
	anah = [w for w in _norm(ad.replace('Camii', 'Cami').replace('İskelesi', 'iskele')) if len(w) > 3][:2]
	if not anah:
		return None
	en, eb = None, 1e9
	e0, n0 = proj.metre(lon, lat)
	for n, x, y, osm, f in ADLI:
		n = n.replace('â', 'a').replace('û', 'u').replace('î', 'i')
		if all(a[:5] in n for a in anah):
			e, nn = proj.metre(x, y)
			d = math.hypot(e - e0, nn - n0)
			if d < 400 and d < eb:
				en, eb = (x, y, osm, f), d
	return en


# ---------- mekânlar ----------
SJ = json.load(open('data/semtler.json', encoding='utf-8'))
V0 = json.load(open('data/venues.json', encoding='utf-8'))
VW, VH = 1408, 768
semt_rect = {}
for k, (a0, a1, o0, o1) in SEMT.items():
	xa, yb = karo(o0, a0)
	xb, ya = karo(o1, a1)
	semt_rect[k] = [max(0, int(xa)), max(0, int(ya)), min(W, int(xb)), min(H, int(yb))]
V = []
for v in V0:
	ox, oy = v['x'] / 100 * VW, v['y'] / 100 * VH
	sk = None
	for k in SEMT:
		x0, y0, x1, y1 = SJ['istanbul'][k]['rect']
		if x0 <= ox < x1 and y0 <= oy < y1:
			sk = k
			break
	g, kay = None, None
	for ad, (la, lo) in sorted(GERCEK.items(), key=lambda e: -len(e[0])):
		if v['n'] == ad or ((v['n'].startswith(ad) or (ad in v['n'] and ad in GER_ON)) and v['c'] in ('landmark', 'ulasim', 'park')):
			g, kay = (la, lo), ad
			break
	e = dict(v)
	e.pop('pier', None)
	e['kaynak'] = v['id']
	if g is not None:
		dg = osm_dogrula(kay, g[1], g[0])
		if kay in OSM_REF:
			dg = OSM_REF[kay]
		if dg:
			e['_x'], e['_y'] = karo(dg[0], dg[1])
			e['konum'] = {'durum': 'gercek', 'kaynak': 'OpenStreetMap', 'osm': dg[2]}
		else:
			e['_x'], e['_y'] = karo(g[1], g[0])
			e['konum'] = {'durum': 'elle', 'kaynak': 'elle girilmiş enlem/boylam (tools/istanbul_gercek.py GERCEK)', 'osm': None}
		e['_sabit'] = True
	elif sk is not None:
		x0, y0, x1, y1 = SJ['istanbul'][sk]['rect']
		u, w2 = (ox - x0) / (x1 - x0), (oy - y0) / (y1 - y0)
		X0, Y0, X1, Y1 = semt_rect[sk]
		e['_x'], e['_y'] = X0 + u * (X1 - X0), Y0 + w2 * (Y1 - Y0)
		e['konum'] = {'durum': 'turetilmis', 'kaynak': 'kurgusal mekân: eski şematik semt içindeki göreli yeri gerçek semt kutusuna (%s)' % sk}
		e['_sabit'] = False
	else:
		# eski şematik haritada semt kutusu dışında kalmış kurgusal mekân: en yakın semt kutusu (kenara uzaklık)
		def _uz(k):
			x0, y0, x1, y1 = SJ['istanbul'][k]['rect']
			return math.hypot(max(x0 - ox, 0, ox - x1), max(y0 - oy, 0, oy - y1))
		sk = min(SEMT, key=_uz)
		x0, y0, x1, y1 = SJ['istanbul'][sk]['rect']
		u, w2 = min(1, max(0, (ox - x0) / (x1 - x0))), min(1, max(0, (oy - y0) / (y1 - y0)))
		X0, Y0, X1, Y1 = semt_rect[sk]
		e['_x'], e['_y'] = X0 + u * (X1 - X0), Y0 + w2 * (Y1 - Y0)
		e['konum'] = {'durum': 'turetilmis', 'kaynak': 'kurgusal mekân: eski haritada semt dışı, en yakın semt (%s) kenarına' % sk}
		e['_sabit'] = False
	V.append(e)

# T1 durakları: OSM tramvay durağına (Overture infrastructure stop_position/platform, ad eşleşmesi) otur
ULAS = json.load(gzip.open(os.path.join(HAM, 'ulasim.json.gz'), 'rt', encoding='utf-8'))

# iskeleler: OSM ferry_terminal (aynı semt adı, 1.5 km içinde en yakın) — vapur yanaşması gerçek iskeleye
for v in V:
	if 'İskele' not in v['n']:
		continue
	kelime = v['n'].split()[0].lower()[:5]
	ad_, eb = None, 250.0
	for u in ULAS:
		if u['sinif'] in ('ferry_terminal', 'pier') and u['ad'] and kelime in u['ad'].lower() and 'araba' not in u['ad'].lower():
			d = math.hypot(u['x'] - v['_x'], u['y'] - v['_y'])
			if d < eb:
				ad_, eb = u, d
	if ad_ is not None:
		v['_x'], v['_y'] = ad_['x'], ad_['y']
		v['konum'] = {'durum': 'gercek', 'kaynak': 'OpenStreetMap (ferry_terminal: %s)' % ad_['ad'], 'osm': ad_['osm']}
		v['_sabit'] = True
	else:
		QA.setdefault('iskele_osm_yok', []).append(v['n'])

# simge yapı model ayak izi: bina karoları meydan olur (3D model kendi yapısını çizer). Kapalıçarşı hariç (poligon).
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(KOK, 'tools'))
from carpisma_denetim import ayak_izi, karolar
temiz = 0
for v in V:
	iz_, _ = ayak_izi(v['n'], int(v.get('t', 2)))
	v['_kontrol'] = bool(v.get('_sabit')) and ((v['c'] == 'landmark' and (bool(iz_) or v['n'] in ('Kapalıçarşı', 'Kız Kulesi', 'Galata Kulesi'))) or v['n'].endswith('Stadı'))
for v in V:
	if v['c'] != 'landmark' or v['n'] == 'Kapalıçarşı':
		continue
	iz, _ = ayak_izi(v['n'], int(v.get('t', 2)))
	x, y = int(v['_x']), int(v['_y'])
	for parca in iz or []:
		for (kx, ky) in karolar(parca, (x + 0.5) * M, (y + 0.5) * M):
			if 0 <= kx < W and 0 <= ky < H and T[ky, kx] == BUILD:
				T[ky, kx] = PLAZA
				temiz += 1
QA['sayim']['landmark_model_alti_bina_meydan'] = temiz

# statlar: OSM stat binası (BUILD) → tribün (STAND) halkası + saha (PITCH), iki giriş tüneli (PLAZA).
# Konum gerçek (kontrol noktası), biçim gerçek bina izinden; tribün derinliği 30 m türetilmiş.
for v in V:
	if not v['n'].endswith('Stadı') or not v.get('_sabit'):
		continue
	x, y = int(v['_x']), int(v['_y'])
	y0, x0 = max(0, y - 40), max(0, x - 40)
	sub = T[y0:y + 41, x0:x + 41]
	bl, _n = ndimage.label(sub == BUILD)
	cy, cx = y - y0, x - x0
	k = int(bl[cy, cx])
	if k == 0:
		dd, (iy, ix) = ndimage.distance_transform_edt(bl == 0, return_indices=True)
		if dd[cy, cx] > 10:
			QA.setdefault('stat_bina_yok', []).append(v['n'])
			continue
		k = int(bl[iy[cy, cx], ix[cy, cx]])
	alan = ndimage.binary_fill_holes(bl == k)
	ic = ndimage.distance_transform_edt(alan) > 5
	sub[alan] = STAND
	sub[ic] = PITCH
	yollar = []
	for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
		px, py, yol_ = cx, cy, []
		while 0 <= px < sub.shape[1] and 0 <= py < sub.shape[0] and alan[py, px]:
			yol_.append((px, py))
			px += dx
			py += dy
		yollar.append((len(yol_), dx, dy, yol_))
	yollar.sort(key=lambda a: a[0])
	for _l, dx, dy, yol_ in yollar[:2]:
		for (px, py) in yol_:
			for e in (0, 1):
				qx, qy = px + e * abs(dy), py + e * abs(dx)
				if 0 <= qx < sub.shape[1] and 0 <= qy < sub.shape[0] and sub[qy, qx] == STAND:
					sub[qy, qx] = PLAZA
	QA['sayim']['stat_' + v['n']] = {'tribun': int((sub == STAND).sum()), 'saha': int(ic.sum())}

# erişim: yürünebilir büyük bileşen
walk = np.isin(T, WALK)
lab, n = ndimage.label(walk)
sz = ndimage.sum(np.ones_like(walk), lab, range(1, n + 1))
good = np.isin(lab, [i + 1 for i, s in enumerate(sz) if s >= 3000])
on_bina = good & ndimage.binary_dilation(T == BUILD, iterations=1) & np.isin(T, [STREET, PLAZA, ROAD, QUAY])
_, (jy, jx) = ndimage.distance_transform_edt(~on_bina, return_indices=True)
_, (gy, gx) = ndimage.distance_transform_edt(~good, return_indices=True)
_kiyi = on_bina & (ndimage.distance_transform_edt(T != WATER) <= 10)
_, (kjy, kjx) = ndimage.distance_transform_edt(~_kiyi, return_indices=True)
TASINAN = []
_ray = (T == RAIL) & good
ray_ok, (ry_, rx_) = ndimage.distance_transform_edt(~_ray, return_indices=True)
for v in V:
	x = int(min(W - 1, max(0, v['_x'])))
	y = int(min(H - 1, max(0, v['_y'])))
	if v['_sabit'] and v['_kontrol']:
		nx, ny = x, y                                    # kontrol noktası/simge: taşınmaz (Kız Kulesi suda kalır)
	elif v['_sabit']:
		# gerçek konumlu durak/iskele/park: yürünebilir ağa en çok 60 m (T1 durağı ray karosuna)
		if v['n'].startswith('T1 ') and ray_ok[y, x] * M <= 60:
			nx, ny = int(rx_[y, x]), int(ry_[y, x])
		else:
			nx, ny = (x, y) if good[y, x] else (int(gx[y, x]), int(gy[y, x]))
	elif v['c'] in ('park', 'ulasim', 'olay', 'scooter'):
		nx, ny = (x, y) if good[y, x] else (int(gx[y, x]), int(gy[y, x]))
	elif not v['_sabit'] and any(k in v['n'] for k in ('İskele', 'Sahil', 'Rıhtım', 'Plaj')):
		nx, ny = int(kjx[y, x]), int(kjy[y, x])     # kurgusal kıyı mekânı: suya en çok 60 m cephe karosu
	else:
		nx, ny = int(jx[y, x]), int(jy[y, x])
	d = math.hypot(nx - x, ny - y) * M
	# gerçek/elle konumlu mekân hiç taşınmaz. Kurgusal mekânın gerçek yeri yoktur: semt içi göreli noktaya en yakın
	# cephe karosu onun TÜRETİLMİŞ yerleşimidir (taşıma değil; mesafe QA'da 'yerlesim_m' olarak durur).
	if d > 0.5:
		TASINAN.append({'id': v['id'], 'ad': v['n'], 'yerlesim_m': round(d, 1), 'durum': v['konum']['durum']})
	if v['_sabit'] and v['_kontrol'] and d > 0.5:
		HATA.append('simge yapı taşındı: %d %s (%.0f m)' % (v['id'], v['n'], d))
	if v['_sabit'] and d > 60:
		HATA.append('gerçek konumlu mekân 60 m\'den fazla taşınacaktı: %d %s (%.0f m)' % (v['id'], v['n'], d))
	if v['_sabit'] and not good[ny, nx] and not v['_kontrol']:
		QA.setdefault('ulasilamayan_gercek', []).append({'id': v['id'], 'ad': v['n'], 'karo': int(T[ny, nx])})
	v['x'] = round((nx + 0.5) / W * 100, 4)
	v['y'] = round((ny + 0.5) / H * 100, 4)
	if not good[ny, nx] and not v['_sabit']:
		HATA.append('mekân yürünebilir ağa bağlı değil: %d %s' % (v['id'], v['n']))
for v in V:
	for k in ('_x', '_y', '_sabit', '_kontrol'):
		v.pop(k, None)
if len(V) != len(V0):
	HATA.append('mekân sayısı %d → %d (düşen var)' % (len(V0), len(V)))
json.dump(V, open(OUT + '/venues.json', 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
vid = {v['kaynak']: v['id'] for v in V}
print('mekân %d, taşınan %d (en çok %.0f m)' % (len(V), len(TASINAN), max([t['yerlesim_m'] for t in TASINAN] or [0])), flush=True)


# ---------- sabit.json: simge modüllerinin eksen/merkezleri (world3d/bolge_sabit.gd okur) ----------
# Noktalar OSM'den (Overture 2026-11-18.0 üzerinden; osm kimliği yanında), Theodosius Dikilitaşı OSM'de adlı değil → elle.
def _kp(lat, lon):
	x, y = karo(lon, lat)
	return np.array([x, y], float)
_bh, _arz = _kp(41.008613, 28.981464), _kp(41.012774, 28.984533)          # Bâb-ı Hümâyûn, Arz Odası (OSM bina)
_d = _arz - _bh
_hp = {'alman': _kp(41.007113, 28.976676), 'dikilitas': _kp(41.005861, 28.975222),   # Alman Çeşmesi (OSM), Dikilitaş (elle)
	'yilanli': _kp(41.005632, 28.975007), 'orme': _kp(41.00533, 28.974771)}           # Yılanlı Sütun, Örme Dikilitaş (OSM nokta)
_ex = _hp['orme'] - _hp['alman']
_ex = _ex / np.linalg.norm(_ex)
_hm = sum(_hp.values()) / 4.0
SABIT = {'_not': 'v441 gerçek ölçek: simge modüllerinin konum/eksenleri OSM koordinatlarından (tools/harita/oyun.py). Karo = 6 m.',
	'topkapi': {'yaw': round(math.atan2(-_d[1], _d[0]), 4), 'kaynak': 'OSM: Bâb-ı Hümâyûn → Arz Odası ekseni'},
	'hipodrom': {'merkez': [round(float(_hm[0]), 2), round(float(_hm[1]), 2)], 'eksen': round(math.atan2(_ex[1], _ex[0]), 4),
		'u': [round(float(np.dot(_hp[k] - _hm, _ex)) * M, 1) for k in ('alman', 'dikilitas', 'yilanli', 'orme')],
		'kaynak': 'OSM: Alman Çeşmesi, Yılanlı Sütun, Örme Dikilitaş; Theodosius Dikilitaşı elle'},
	'kuzey': {'levent_x': round(float(_kp(41.110, 29.0175)[0]), 1), 'kaynak': 'elle: Büyükdere Cd. Maslak ucu'}}
json.dump(SABIT, open(OUT + '/sabit.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('sabit', json.dumps(SABIT, ensure_ascii=False))


# ---------- hatlar ----------
def zincirle(parcalar):
	def key(p):
		return (round(p[0], 1), round(p[1], 1))
	kalan = [list(p) for p in parcalar]
	out = []
	while kalan:
		pts = list(kalan.pop())
		degisti = True
		while degisti:
			degisti = False
			for i, p2 in enumerate(kalan):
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
		out.append(pts)
	return out


def uzunluk(p):
	return sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(p, p[1:]))


def sade(pts, eps=0.6):
	if len(pts) < 3:
		return pts
	g = shapely.simplify(shapely.LineString(pts), eps)
	return [list(c) for c in g.coords]


SEG = pq.read_table(os.path.join(HAM, 'transportation_segment.parquet'), columns=['id', 'subtype', 'class', 'names', 'road_flags', 'rail_flags', 'geometry', 'sources']).to_pylist()
for r in SEG:
	r['_ad'] = ((r.get('names') or {}).get('primary') or '')
	r['_k'] = None


def kseg(r):
	if r['_k'] is None:
		g = shapely.from_wkb(r['geometry'])
		e, nn = proj.metre(*zip(*g.coords))
		r['_k'] = [[(a - IZ.e0) / M, (IZ.n0 - b) / M] for a, b in zip(e, nn)]
	return r['_k']


def hat(secici, en_uzun=True):
	parca = [kseg(r) for r in SEG if secici(r)]
	if not parca:
		return None
	z = sorted(zincirle(parca), key=lambda p: -uzunluk(p))
	return [[round(x, 1), round(y, 1)] for x, y in sade(z[0])] if en_uzun else z


ESKI = {r['id']: r for r in json.load(open('data/routes.json', encoding='utf-8'))}
R = []
EKSIK_HAT = []


def ekle(rid, pts, kaynak):
	if not pts or len(pts) < 2:
		EKSIK_HAT.append(rid)
		return
	e = dict(ESKI[rid])
	e['pts'] = pts
	e['kaynak'] = kaynak
	for k in ('lbl',):
		e.pop(k, None)
	R.append(e)


ad = lambda *ws: (lambda r: r['subtype'] == 'road' and any(w in r['_ad'] for w in ws))
ekle('yol1', hat(ad('Kennedy Caddesi')), 'OSM yol adı')
ekle('kopru1', hat(ad('Galata Köprüsü')), 'OSM yol adı')
ekle('yol2', hat(ad('Meclis-i Mebusan', 'Necatibey', 'Kemeraltı')), 'OSM yol adı')
ekle('yol3', hat(ad('Atatürk Bulvarı')), 'OSM yol adı')
ekle('kopru2', hat(ad('Atatürk Köprüsü')), 'OSM yol adı')
ekle('yol4', hat(ad('Tarlabaşı Bulvarı')), 'OSM yol adı')
ekle('yol5', hat(ad('Ordu Caddesi', 'Divanyolu')), 'OSM yol adı')
ekle('yol6', hat(ad('Millet Caddesi')), 'OSM yol adı')
ekle('yol7', hat(ad('İnönü Caddesi', 'Gümüşsuyu')), 'OSM yol adı')
ekle('yol8', hat(ad('Rıhtım Caddesi')), 'OSM yol adı')
ekle('yol9', hat(ad('Bağdat Caddesi')), 'OSM yol adı')
ekle('yol10', hat(ad('Fener Kalamış', 'Moda Caddesi')), 'OSM yol adı')
ekle('yol11', hat(ad('Büyükdere Caddesi')), 'OSM yol adı')
ekle('yol12', hat(ad('Barbaros Bulvarı')), 'OSM yol adı')
ekle('yol13', hat(ad('Halaskargazi')), 'OSM yol adı')
rail = lambda f: (lambda r: r['subtype'] == 'rail' and f(r))
ekle('ray1', hat(rail(lambda r: r['class'] == 'tram' and 'T2' not in r['_ad'] and 'T4' not in r['_ad'] and 'T5' not in r['_ad'])), 'OSM tramvay hattı (en uzun bağlı zincir)')
ekle('ray2', hat(rail(lambda r: 'M2' in r['_ad'] or ('Hacıosman' in r['_ad']))), 'OSM metro hattı (yer altı)')
ekle('ray3', hat(rail(lambda r: 'Marmaray' in r['_ad'] or 'Sirkeci - Kazlıçeşme' in r['_ad'])), 'OSM banliyö hattı')
ekle('ray4', hat(rail(lambda r: 'F1' in r['_ad'])), 'OSM füniküler (yer altı)')
ekle('ray5', hat(rail(lambda r: 'Tünel' in r['_ad'])), 'OSM füniküler (yer altı)')
ekle('ray6', hat(rail(lambda r: 'T2' in r['_ad'])), 'OSM tramvay')
# T3 Kadıköy–Moda: Anadolu yakasındaki yüzey tramvay segmentleri (OSM adı yok; konumla seçilir)
_kx, _ky = karo(29.025, 40.988)
ekle('ray7', hat(rail(lambda r: r['class'] == 'tram' and abs(kseg(r)[0][0] - _kx) < 250 and abs(kseg(r)[0][1] - _ky) < 250)), 'OSM tramvay (Kadıköy–Moda, konumla seçildi)')
mbp = hat(lambda r: r['subtype'] == 'road' and r['class'] in ('motorway', 'trunk') and ('D-100' in r['_ad'] or 'D100' in r['_ad'] or '15 Temmuz' in r['_ad'] or 'Boğaziçi Köprüsü' in r['_ad']), False)
if mbp:
	ekle('mb1', [[round(x, 1), round(y, 1)] for x, y in sade(mbp[0])], 'OSM D-100 güzergâhı (metrobüs koridoru)')
	ekle('mb2', [[round(x, 1), round(y, 1)] for x, y in sade(mbp[1 if len(mbp) > 1 else 0])], 'OSM D-100 güzergâhı (metrobüs koridoru)')
for rid in ('dis1', 'dis2', 'dis3', 'dis4'):
	EKSIK_HAT.append(rid)                        # şematik dış bağlantılar: vapur_rota/harita kenarı sonraki adım
for k in [r for r in ESKI if ESKI[r]['k'] == 'vapur']:
	pass                                         # vapur hatları tools/vapur_rota.py istanbul_gercek ile suyun üstünden
for rid, e in ESKI.items():
	if e['k'] == 'vapur':
		e2 = dict(e)
		e2['pts'] = []
		R.append(e2)
# ana cadde ağı (sokak adlarıyla, oyun içi trafik/harita etiketi)
SINIF = ('trunk', 'primary', 'secondary')
ana = {}
for r in SEG:
	if r['subtype'] == 'road' and r['class'] in SINIF and r['_ad'] and not any(f for f in (r.get('road_flags') or []) if 'is_tunnel' in (f.get('values') or [])):
		ana.setdefault(r['_ad'], []).append(kseg(r))
zin = []
for a, ps in ana.items():
	for p in zincirle(ps):
		if uzunluk(p) * M >= 200:
			zin.append((a, p))
zin.sort(key=lambda z: (-uzunluk(z[1]), z[0]))
for i, (a, p) in enumerate(zin[:160]):
	R.append({'id': 'yo%d' % (i + 1), 'n': a, 'k': 'yol', 'c': '#ffd54a', 'w': 3, 'pts': [[round(x, 1), round(y, 1)] for x, y in sade(p)],
		'd': 'Gerçek yol (OSM).', 'dash': False, 'kaynak': 'OSM yol adı'})
json.dump(R, open(OUT + '/routes.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('hat %d, eksik %s' % (len(R), EKSIK_HAT), flush=True)

# transit / devriye / seyir: kimlikler aynı
TR = json.load(open('data/transit.json', encoding='utf-8'))
lines = []
for l in TR['lines']:
	st = [vid[s] for s in l['stops'] if s in vid]
	if len(st) != len(l['stops']):
		HATA.append('hat durağı eksik: %s' % l['n'])
	lines.append(dict(l, stops=st))
T2 = dict(TR)
T2['lines'] = lines
T2['_not'] = 'Gerçek ölçekli İstanbul hatları; durak = mekân id (eski İstanbul ile aynı).'
json.dump(T2, open(OUT + '/transit.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
DV = json.load(open('data/devriye.json', encoding='utf-8'))
json.dump(DV, open(OUT + '/devriye.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
SEY = []
for a, (la, lo, dx, dy) in {'Süleymaniye': (41.0168, 28.9640, 0.0, -1.0), 'Galata': (41.0256, 28.9741, -0.3, 0.95),
		'Sarayburnu': (41.0160, 28.9860, 0.6, -0.8), 'Cihangir': (41.0315, 28.9845, 0.7, 0.7), 'Salacak': (41.0230, 29.0075, -0.8, -0.3),
		'Moda': (40.9790, 29.0250, -0.6, 0.8), 'Çamlıca': (41.0270, 29.0690, -0.9, -0.1), 'Yıldız': (41.0490, 29.0120, 0.8, 0.2)}.items():
	x, y = karo(lo, la)
	if 0 <= x < W and 0 <= y < H:
		SEY.append({'x': int(x), 'y': int(y), 'dir': [dx, dy], 'h': 20.0, 'semt': a})
json.dump(SEY, open(OUT + '/seyir.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# semtler.json: istanbul_gercek girdisi (satır olarak; dosyanın biçimi korunur)
ZJ = json.load(open('tools/zones.json', encoding='utf-8'))
B = np.zeros((H, W), np.uint8)
for k, (x0, y0, x1, y1) in reversed(list(semt_rect.items())):
	B[y0:y1, x0:x1] = int(ZJ.get(k, {}).get('stil', 0))
yeni = {}
for k, rc in semt_rect.items():
	e = dict(SJ['istanbul'][k])
	e['rect'] = rc
	yeni[k] = e
_st = open('data/semtler.json', encoding='utf-8').read()
_st = re.sub(r'\n "istanbul_gercek": .*', '', _st)
_k = _st.rstrip().rfind('}')
_st = _st[:_k].rstrip().rstrip(',') + ',\n "istanbul_gercek": %s\n}\n' % json.dumps(yeni, ensure_ascii=False, separators=(',', ':'))
json.loads(_st)
open('data/semtler.json', 'w', encoding='utf-8').write(_st)

# son konumla (harita_denetim H1 ile aynı formül) model ayak izi altındaki bina karoları meydan olur: ulaşım yapıları dahil
temiz2 = 0
for v in V:
	if v['n'] == 'Kapalıçarşı' or 'pier' in v or 'Camii' in v['n'] or v['n'].startswith('Ayasofya'):
		continue
	iz, _ = ayak_izi(v['n'], int(v.get('t', 2)))
	for parca in iz or []:
		for (kx, ky) in karolar(parca, v['x'] / 100.0 * W * M, v['y'] / 100.0 * H * M):
			if 0 <= kx < W and 0 <= ky < H and T[ky, kx] == BUILD:
				T[ky, kx] = PLAZA
				temiz2 += 1
QA['sayim']['model_alti_bina_meydan_son'] = temiz2
# Kapalıçarşı: 3D'nin kullandığı ölçüyle (karo merkezi poligon içinde, kapalicarsi_dis3d._ic) içerideki her bina karosu
# çarşı dokusu (bina.png B bit 16, kat 0): uret.py'nin örtü maskesiyle kenarda kalan farkı kapatır → poligonda apartman 0.
_kc = json.load(open(OUT + '/kapalicarsi.json', encoding='utf-8'))
_kp = shapely.Polygon(_kc['karo'])
_bimg = np.array(Image.open(OUT + '/bina.png'))
_x0, _y0, _x1, _y1 = [int(v) for v in _kp.bounds]
_kcn = 0
for _ty in range(max(0, _y0 - 1), min(H, _y1 + 2)):
	for _tx in range(max(0, _x0 - 1), min(W, _x1 + 2)):
		if T[_ty, _tx] == BUILD and _kp.contains(shapely.Point(_tx + 0.5, _ty + 0.5)) and not (_bimg[_ty, _tx, 2] & 16):
			_bimg[_ty, _tx, 2] |= 16
			_bimg[_ty, _tx, 0] = 0
			_kcn += 1
Image.fromarray(_bimg).save(OUT + '/bina.png', optimize=True)
QA['sayim']['kc_kenar_bina_carsi_yapildi'] = _kcn
# tiles.png
Image.fromarray(np.dstack([T, G, B]).astype(np.uint8), 'RGB').save(OUT + '/tiles.png', optimize=True)
# mapview.png (1 piksel = 1 karo; minimap ölçeği tex/map_size'dan okunur)
PAL = [(176, 92, 62), (190, 110, 72), (160, 82, 58), (200, 170, 140), (150, 130, 115)]
base = {WATER: (40, 88, 128), STREET: (150, 150, 155), PLAZA: (190, 182, 165), PARK: (78, 128, 62), ROAD: (60, 62, 68),
	RAIL: (120, 108, 96), BRIDGE: (70, 72, 78), QUAY: (182, 176, 162), LOCKED: (64, 64, 66), STAND: (210, 210, 215),
	LANDMARK: (120, 130, 140), PITCH: (70, 140, 60), SAND: (226, 206, 150)}
col = np.zeros((H, W, 3), np.uint8)
for k, c in base.items():
	col[T == k] = c
pa = np.array(PAL, np.uint8)
col[T == BUILD] = pa[G[T == BUILD] % 5]
Image.fromarray(col).save(OUT + '/mapview.png', optimize=True)

# kampüs çitleri (world3d/kampus_cit3d.gd): eski kampüs mekânlarının gerçek OSM kampüs poligonu (rezerv.json) dikdörtgeni
REZ = json.load(open(OUT + '/rezerv.json', encoding='utf-8'))['landmark']
KMP = []
for k in json.load(open('data/kampus.json', encoding='utf-8')):
	v = next((x for x in V if x['id'] == k['id']), None)
	if v is None:
		continue
	px, py = v['x'] / 100 * W, v['y'] / 100 * H
	tur = ('hospital',) if 'Hastane' in k['n'] else (('university', 'college', 'hospital') if ('Üniversite' in k['n'] or 'Fakülte' in k['n']) else ('school',))
	aday = [r for r in REZ if r['tur'] in tur and r['karo_kutu'][0] - 3 <= px <= r['karo_kutu'][2] + 3 and r['karo_kutu'][1] - 3 <= py <= r['karo_kutu'][3] + 3]
	if not aday and v['konum']['durum'] == 'turetilmis':
		# kurgusal okul/hastane: türetilmiş yerine 400 m içindeki en yakın gerçek OSM kampüsü (kapısına yerleşir)
		yak = [r for r in REZ if r['tur'] in tur and math.hypot((r['karo_kutu'][0] + r['karo_kutu'][2]) / 2 - px, (r['karo_kutu'][1] + r['karo_kutu'][3]) / 2 - py) * M < 400]
		if yak:
			r = min(yak, key=lambda r: math.hypot((r['karo_kutu'][0] + r['karo_kutu'][2]) / 2 - px, (r['karo_kutu'][1] + r['karo_kutu'][3]) / 2 - py))
			cx, cy = int((r['karo_kutu'][0] + r['karo_kutu'][2]) / 2), int((r['karo_kutu'][1] + r['karo_kutu'][3]) / 2)
			gx2, gy2 = int(jx[cy, cx]), int(jy[cy, cx])
			v['x'], v['y'] = round((gx2 + 0.5) / W * 100, 4), round((gy2 + 0.5) / H * 100, 4)
			v['konum']['kaynak'] += '; kampüsü gerçek OSM okul/hastane alanı (%s)' % r['osm']
			aday = [r]
	if not aday:
		QA.setdefault('kampus_osm_yok', []).append(k['n'])
		continue
	r = min(aday, key=lambda r: (r['karo_kutu'][2] - r['karo_kutu'][0]) * (r['karo_kutu'][3] - r['karo_kutu'][1]))
	b = r['karo_kutu']
	KMP.append({'n': k['n'], 'id': k['id'], 'rect': [int(b[0]), int(b[1]), int(math.ceil(b[2])), int(math.ceil(b[3]))], 'osm': r['osm']})
json.dump(KMP, open(OUT + '/kampus.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
json.dump(V, open(OUT + '/venues.json', 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))

# manifest + QA
n_dur = {}
for v in V:
	k = v['konum']['durum']
	n_dur[k] = n_dur.get(k, 0) + 1
MAN = {'bolge': 'istanbul_gercek', 'uretim_tarihi': datetime.date.today().isoformat(), 'kaynak': KAY, 'kapsam': {k: KAP[k] for k in ('proj', 'karo_m', 'e0', 'n0', 'w', 'h', 'bbox_wgs84')},
	'ilceler': {k: v['osm'] for k, v in KAP['ilceler'].items()},
	'atif': 'Harita verisi © OpenStreetMap katkıcıları (ODbL 1.0), Overture Maps Foundation üzerinden. Bazı bina izleri Microsoft ML Buildings (Overture, OSM dışı; bina.png B bit 4).',
	'uretim': ['python3 tools/harita/indir.py', 'python3 tools/harita/uret.py', 'python3 tools/harita/oyun.py',
		'python3 tools/iskele_yerlestir.py --bolge istanbul_gercek --yaz', 'python3 tools/vapur_rota.py istanbul_gercek --yaz', 'python3 tools/arazi_uret.py istanbul_gercek',
		'python3 tools/harita/olcum.py', 'python3 tools/harita/capraz.py <Ali OSM referans json>', 'python3 tools/harita/rapor.py'],
	'kurallar': {'kaldirim': 'OSM\'de genişlik yok: yol sınıfından türetildi (uret.py KALDIRIM)', 'yol_genisligi': 'OSM width varsa gerçek, yoksa sınıftan türetilmiş (uret.py ARAC/SOKAK/YAYA)',
		'kat': 'bina.png R: building:levels (gerçek) ya da height/3 (türetilmiş); 0 = bilinmiyor → 3D semt stiline göre tahmini kat çizer',
		'prosedurel_bina': 'yok — boş kara yola bakan şerit yaya alanı, ada içi bahçe (türetilmiş, QA sayımında)',
		'hassas_ayak_izi': '.harita_ham/<surum>/islenmis/binalar (depoda değil, aynı komutla üretilir); 3D şimdilik 6 m karo yaklaşımı kullanır',
		'ulasim_tampon_m': 'uret.py TAMPON'},
	'mekan_konum': n_dur, 'cikti': ['tiles.png', 'bina.png', 'mapview.png', 'height.png', 'venues.json', 'routes.json', 'transit.json', 'devriye.json', 'seyir.json', 'kapalicarsi.json', 'rezerv.json', 'qa/']}
json.dump(MAN, open(OUT + '/manifest.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
QA['mekan'] = {'toplam': len(V), 'eski_toplam': len(V0), 'konum_durumu': n_dur, 'tasinan': TASINAN}
QA['hat'] = {'eksik': EKSIK_HAT, 'toplam': len(R)}
QA['hata'] = HATA
json.dump(QA, open(OUT + '/qa/rapor.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('HATA %d' % len(HATA), HATA[:8], flush=True)
print('konum', n_dur)
