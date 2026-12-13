#!/usr/bin/env python3
# v441 Gerçek ölçekli İstanbul — KATMAN ÜRETİCİ (Ali 13.12 uygulama promptu; kurallar docs/harita-sartnamesi.md).
# Girdi: .harita_ham/<SURUM>/*.parquet (tools/harita/indir.py), data/istanbul_gercek/kapsam.json
# Akış: her katman önce AYRI maske olarak üretilir (data/istanbul_gercek/qa/maske_*.png), sonra öncelik ve koruma
# kurallarıyla oyun karosuna birleştirilir. Koruma maskesine (su, yol, ray, ulaşım yaklaşımı, landmark modeli,
# Kapalıçarşı) hiçbir sonraki adım bina yazamaz; bu, sonda assert ile denetlenir.
# Çıktı: tiles.png (R tür, G parsel, B semt stili), bina.png (R kat, G sınıf, B durum bayrakları), mapview.png,
#        kapalicarsi.json, rezerv.json, manifest.json, qa/rapor.json + qa/rapor.md + qa/maske_*.png
# Kullanım: python3 tools/harita/uret.py   (deterministik: aynı ham veri → aynı çıktı)
import os, sys, json, gzip, math, hashlib, datetime
import numpy as np
import pyarrow.parquet as pq
import shapely
from PIL import Image, ImageDraw
from scipy import ndimage
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import proj

KOK = proj.KOK
OUT = os.path.join(KOK, 'data', 'istanbul_gercek')
QA = os.path.join(OUT, 'qa')
KAP = json.load(open(os.path.join(OUT, 'kapsam.json'), encoding='utf-8'))
KAY = json.load(open(os.path.join(OUT, 'kaynak.json'), encoding='utf-8'))
HAM = os.path.join(KOK, '.harita_ham', KAY['surum'])
IZ = proj.Izgara()
W, H = IZ.w, IZ.h
SS = 3                                         # alt örnekleme (2 m çözünürlük)
WATER, STREET, PLAZA, BUILD, PARK, ROAD, RAIL, BRIDGE, QUAY, LOCKED, STAND, LANDMARK, PITCH, SAND = range(14)
os.makedirs(QA, exist_ok=True)
QAR = {'uyari': [], 'sayim': {}, 'kaynak_disi': {}, 'atlanan': []}


def uyar(m):
	QAR['uyari'].append(m)
	print('UYARI', m, flush=True)


# ---------- geometri ----------
def karo_geom(wkb):
	g = shapely.from_wkb(wkb)
	def f(c):
		e, n = proj.metre(c[:, 0], c[:, 1])
		return np.column_stack(((np.asarray(e) - IZ.e0) / 6.0, (IZ.n0 - np.asarray(n)) / 6.0))
	return shapely.transform(g, f)


def oku(ad, kol=None):
	return pq.read_table(os.path.join(HAM, ad + '.parquet'), columns=kol).to_pylist()


def osm_id(r):
	for s in r.get('sources') or []:
		if s.get('dataset') == 'OpenStreetMap':
			return s.get('record_id')
	return None


def veri_kumesi(r):
	return sorted(set(s.get('dataset') for s in (r.get('sources') or [])))


def tags(r):
	return dict(r.get('source_tags') or [])


class Tuval:
	"""SS kat alt örneklemeli çizim; kaplama oranı döner."""
	def __init__(s):
		s.im = Image.new('L', (W * SS, H * SS))
		s.d = ImageDraw.Draw(s.im)

	def _q(s, cs):
		return [(x * SS, y * SS) for x, y in cs]

	def alan(s, g, deger=255):
		for p in getattr(g, 'geoms', [g]):
			if p.geom_type == 'Polygon' and not p.is_empty:
				s.d.polygon(s._q(p.exterior.coords), fill=deger)
				for h in p.interiors:
					s.d.polygon(s._q(h.coords), fill=0)
			elif p.geom_type in ('MultiPolygon', 'GeometryCollection'):
				s.alan(p, deger)

	def cizgi(s, g, gen_m, deger=255):
		w = max(1, int(round(gen_m / 6.0 * SS)))
		for c in getattr(g, 'geoms', [g]):
			if c.geom_type == 'LineString' and not c.is_empty:
				q = s._q(c.coords)
				s.d.line(q, fill=deger, width=w, joint='curve')
				r = w / 2.0
				for a, b in (q[0], q[-1]):
					s.d.ellipse((a - r, b - r, a + r, b + r), fill=deger)
			elif c.geom_type in ('Polygon', 'MultiPolygon'):
				s.alan(c, deger)

	def nokta(s, x, y, r_m, deger=255):
		r = r_m / 6.0 * SS
		s.d.ellipse((x * SS - r, y * SS - r, x * SS + r, y * SS + r), fill=deger)

	def kaplama(s):
		return np.asarray(s.im, np.float32).reshape(H, SS, W, SS).mean(axis=(1, 3)) / 255.0


def maske_kaydet(ad, m):
	Image.fromarray((m.astype(np.uint8) * 255)).save(os.path.join(QA, 'maske_%s.png' % ad), optimize=True)
	QAR['sayim']['maske_' + ad] = int(m.sum())


KUTU = shapely.box(0, 0, W, H)

# ================= 1-2) su, kara, kıyı =================
kara_t = Tuval()
n_kara = 0
for r in oku('base_land', ['subtype', 'class', 'geometry', 'sources']):
	if r['subtype'] == 'land':
		kara_t.alan(karo_geom(r['geometry']).intersection(KUTU))
		n_kara += 1
kara = kara_t.kaplama() >= 0.5
ic_su_t = Tuval()
n_su = 0
for r in oku('base_water', ['subtype', 'class', 'geometry']):
	if r['subtype'] in ('lake', 'pond', 'reservoir', 'river', 'canal', 'water') and r['class'] not in ('wastewater', 'drain', 'ditch'):
		g = karo_geom(r['geometry']).intersection(KUTU)
		if g.geom_type in ('Polygon', 'MultiPolygon') and g.area * 36 > 150:
			ic_su_t.alan(g)
			n_su += 1
ic_su = ic_su_t.kaplama() >= 0.5
if n_kara == 0 or kara.mean() < 0.2:
	raise SystemExit('HATA: kara poligonu yok ya da kara oranı %.2f (beklenen ~0.55)' % kara.mean())
kara &= ~ic_su
maske_kaydet('kara', kara)
QAR['sayim']['kara_poligon'] = n_kara
print('kara oranı %.2f, iç su %d' % (kara.mean(), n_su), flush=True)

# Kapalıçarşı poligonu (OSM w303807317) yollardan önce bilinmeli: içindeki kapalı/iç mekân sokaklar korunur
KC_ON = None
for _r in oku('base_land_use', ['sources', 'geometry']):
	if any(str(x.get('record_id', '')).startswith('w303807317@') for x in (_r.get('sources') or [])):
		KC_ON = karo_geom(_r['geometry'])
if KC_ON is None:
	raise SystemExit('HATA: Kapalıçarşı poligonu (OSM w303807317) ham veride yok')
# ================= 3) yollar, yaya ağı, kaldırım =================
ARAC = {'motorway': 24, 'trunk': 22, 'primary': 16, 'secondary': 13, 'tertiary': 10}           # taşıt yolu genişliği (m), türetilmiş
SOKAK = {'residential': 7, 'unclassified': 7, 'living_street': 6, 'service': 5, 'unknown': 6}
YAYA = {'footway': 4, 'pedestrian': 7, 'steps': 4, 'path': 3, 'cycleway': 3, 'track': 4, 'bridleway': 3}
KALDIRIM = {'motorway': 0, 'trunk': 2.5, 'primary': 3.0, 'secondary': 2.5, 'tertiary': 2.0}  # her yan, türetilmiş (OSM'de yok)
SEG = oku('transportation_segment', ['id', 'subtype', 'class', 'subclass', 'road_flags', 'rail_flags', 'width_rules', 'level_rules', 'names', 'routes', 'sources', 'geometry'])


def bayrak(r, ad, alan='road_flags'):
	"""Tüm parçada geçerli bayrak (between yoksa ya da [0,1]); kısmi bayraklar 'kismi' döner."""
	for f in r.get(alan) or []:
		if ad in (f.get('values') or []):
			b = f.get('between')
			if not b or (b[0] <= 0.01 and b[1] >= 0.99):
				return True
			return 'kismi'
	return False


def bolumler(r, g, alan='road_flags'):
	"""Segmenti bayrak aralıklarına (between, 0-1 kesir) böler: [(parça, tünel, köprü)]. Kısmi tünel (Avrasya Tüneli) yüzeye
	yalnız tünel dışı kısmıyla, kısmi köprü yalnız köprü kısmıyla köprü olur."""
	from shapely.ops import substring
	kes = {0.0, 1.0}
	for f in (r.get(alan) or []):
		b = f.get('between')
		if b and ('is_tunnel' in (f.get('values') or []) or 'is_bridge' in (f.get('values') or [])):
			kes |= {max(0.0, min(1.0, b[0])), max(0.0, min(1.0, b[1]))}
	for l in r.get('level_rules') or []:
		b = l.get('between')
		if b:
			kes |= {max(0.0, min(1.0, b[0])), max(0.0, min(1.0, b[1]))}
	kes = sorted(kes)
	out = []
	if g.geom_type != 'LineString':
		return [(g, bayrak(r, 'is_tunnel', alan) is True, bayrak(r, 'is_bridge', alan) is True)]
	for a0, a1 in zip(kes, kes[1:]):
		if a1 - a0 < 1e-6:
			continue
		m = (a0 + a1) / 2
		def var(ad):
			for f in (r.get(alan) or []):
				if ad in (f.get('values') or []):
					b = f.get('between')
					if not b or b[0] <= m <= b[1]:
						return True
			return False
		lv = 0
		for l in r.get('level_rules') or []:
			b = l.get('between')
			if not b or b[0] <= m <= b[1]:
				lv = int(l['value'])
		out.append((substring(g, a0, a1, normalized=True), var('is_tunnel') or lv < 0, var('is_bridge') or lv > 0))
	return out


def seviye(r):
	for l in r.get('level_rules') or []:
		if not l.get('between'):
			return int(l['value'])
	return 0


def genislik(r, varsay):
	for w in r.get('width_rules') or []:
		if not w.get('between') and w.get('value'):
			return float(w['value']), 'gercek'
	return float(varsay), 'turetilmis'


yol_t, sokak_t, yaya_t, kald_t, kopru_t, tunel_say = Tuval(), Tuval(), Tuval(), Tuval(), Tuval(), 0
yol_kayit = []
for r in SEG:
	if r['subtype'] != 'road':
		continue
	c = r['class']
	tun = bayrak(r, 'is_tunnel')
	kop = bayrak(r, 'is_bridge')
	lv = seviye(r)
	# Kapalıçarşı'nın kubbeli iç sokakları OSM'de tunnel/covered: çarşı poligonundaki yaya sokakları yüzeyde kalır
	kc_sokak = lv >= 0 and c in ('pedestrian', 'footway', 'living_street', 'residential', 'unclassified', 'service') and karo_geom(r['geometry']).intersects(KC_ON)
	if kc_sokak and tun is True:
		tun = False
		QAR.setdefault('sayim', {})
		QAR['sayim']['kc_kapali_sokak'] = QAR['sayim'].get('kc_kapali_sokak', 0) + 1
	if tun is True or lv < 0 or (bayrak(r, 'is_indoor') is True and not kc_sokak):
		tunel_say += 1
		continue                                 # yer altı: yüzeyde iz bırakmaz
	if bayrak(r, 'is_under_construction') is True:
		continue
	if r.get('subclass') in ('parking_aisle', 'driveway'):
		continue
	g0 = karo_geom(r['geometry'])
	if tun == 'kismi' or kop == 'kismi':
		# kısmi tünel/köprü: parçalara böl, tünel parçası atılır, köprü parçası köprü
		_p = bolumler(r, g0)
		g = shapely.MultiLineString([x[0] for x in _p if not x[1] and x[0].geom_type == 'LineString' and not x[0].is_empty]) if any(not x[1] for x in _p) else None
		if g is None or g.is_empty:
			tunel_say += 1
			continue
		_kp = [x[0] for x in _p if x[2] and not x[1] and x[0].geom_type == 'LineString']
		kop = True if _kp else False
		if _kp:
			kopru_t.cizgi(shapely.MultiLineString(_kp), 8.0)
		kop = False                              # yalnız köprü parçası köprü (yukarıda çizildi)
	else:
		g = g0
	if c in ARAC or (r.get('subclass') == 'link' and c in ('motorway', 'trunk', 'primary', 'secondary', 'tertiary')):
		gen, dur = genislik(r, ARAC.get(c, 8) if r.get('subclass') != 'link' else 8)
		yol_t.cizgi(g, gen)
		if KALDIRIM.get(c, 0):
			kald_t.cizgi(g, gen + 2 * KALDIRIM[c])
		if kop:
			kopru_t.cizgi(g, gen)          # köprü (tam ya da kısmi): su üstünde yalnız bunlar
	elif c in SOKAK:
		gen, dur = genislik(r, SOKAK[c])
		sokak_t.cizgi(g, gen)
		if kop:
			kopru_t.cizgi(g, gen)          # köprü (tam ya da kısmi): su üstünde yalnız bunlar
	elif c in YAYA or r.get('subclass') in ('sidewalk', 'crosswalk'):
		gen, dur = genislik(r, YAYA.get(c, 3))
		yaya_t.cizgi(g, gen)
		if kop:
			kopru_t.cizgi(g, gen)          # köprü (tam ya da kısmi): su üstünde yalnız bunlar
yol = yol_t.kaplama() >= 0.3
sokak = sokak_t.kaplama() >= 0.22
yaya = yaya_t.kaplama() >= 0.3
kaldirim = (kald_t.kaplama() >= 0.25) & ~yol
kopru = kopru_t.kaplama() >= 0.3
# yaya alanları (OSM area:highway / pedestrian alan) land_use'tan
LU = oku('base_land_use', ['id', 'subtype', 'class', 'names', 'source_tags', 'sources', 'geometry'])
meydan_t = Tuval()
for r in LU:
	if r['subtype'] == 'pedestrian':
		meydan_t.alan(karo_geom(r['geometry']))
meydan = meydan_t.kaplama() >= 0.4
for ad_, m in (('yol_tasit', yol), ('yol_sokak', sokak), ('yol_yaya', yaya), ('kaldirim_turetilmis', kaldirim), ('kopru', kopru), ('meydan', meydan)):
	maske_kaydet(ad_, m)
QAR['sayim']['tunel_ya_da_yeralti_yol_segmenti'] = tunel_say
print('yollar tamam', flush=True)

# ================= 4) raylı sistem (yüzey / yer altı / yükseltilmiş) =================
ray_t, ray_kopru_t = Tuval(), Tuval()
RAY_HAT = []
for r in SEG:
	if r['subtype'] != 'rail':
		continue
	if bayrak(r, 'is_abandoned', 'rail_flags') is True or bayrak(r, 'is_disused', 'rail_flags') is True:
		continue
	if bayrak(r, 'is_under_construction', 'rail_flags') is True or r['class'] == 'unknown':
		QAR['atlanan'].append({'id': r['id'], 'osm': osm_id(r), 'neden': 'ray: yapım aşamasında/proje (Overture class unknown)', 'ad': (r.get('names') or {}).get('primary')})
		continue
	tun = bayrak(r, 'is_tunnel', 'rail_flags')
	lv = seviye(r)
	katm = 'yeralti' if (tun is True or lv < 0) else ('yukseltilmis' if bayrak(r, 'is_bridge', 'rail_flags') is True or lv > 0 else 'yuzey')
	g = karo_geom(r['geometry'])
	RAY_HAT.append({'id': r['id'], 'osm': osm_id(r), 'sinif': r['class'], 'katman': katm, 'ad': (r.get('names') or {}).get('primary'),
		'hat': [x.get('ref') or x.get('name') for x in (r.get('routes') or [])], 'g': g})
	if katm == 'yuzey':
		ray_t.cizgi(g, 3.0 if r['class'] == 'tram' else 5.0)
	elif katm == 'yukseltilmis':
		ray_kopru_t.cizgi(g, 8.0)
ray = ray_t.kaplama() >= 0.3
ray_kopru = ray_kopru_t.kaplama() >= 0.3
maske_kaydet('ray_yuzey', ray)
maske_kaydet('ray_yukseltilmis', ray_kopru)
QAR['sayim']['ray_segment'] = {k: sum(1 for x in RAY_HAT if x['katman'] == k) for k in ('yuzey', 'yeralti', 'yukseltilmis')}

# ================= 5) açık alanlar =================
YESIL_LU = {('park', 'park'), ('park', 'dog_park'), ('managed', 'grass'), ('horticulture', 'garden'), ('horticulture', 'flowerbed'),
	('cemetery', 'cemetery'), ('cemetery', 'grave_yard'), ('recreation', 'playground'), ('recreation', 'recreation_ground'),
	('agriculture', 'meadow'), ('horticulture', 'allotments'), ('horticulture', 'plant_nursery'), ('agriculture', 'farmland')}
yesil_t, saha_t, acik_t = Tuval(), Tuval(), Tuval()
for r in LU:
	k = (r['subtype'], r['class'])
	g = karo_geom(r['geometry'])
	if k in YESIL_LU:
		yesil_t.alan(g)
	elif k in (('recreation', 'pitch'), ('recreation', 'track')):
		saha_t.alan(g)
	elif k in (('pedestrian', 'plaza'),):
		acik_t.alan(g)
for r in oku('base_land', ['subtype', 'class', 'geometry']):
	if r['subtype'] in ('forest', 'grass', 'shrub', 'wetland'):
		g = karo_geom(r['geometry'])
		if g.geom_type in ('Polygon', 'MultiPolygon'):
			yesil_t.alan(g)
yesil = yesil_t.kaplama() >= 0.5
saha = saha_t.kaplama() >= 0.5
meydan |= acik_t.kaplama() >= 0.4
maske_kaydet('yesil', yesil)
maske_kaydet('saha', saha)

# ================= 6) ulaşım: terminal, iskele, istasyon, peron, durak =================
# Tampon (m, metre cinsinden, türe göre; Ali 13.12 "her durağa aynı tampon uygulama"):
TAMPON = {'bus_stop': 4.0, 'platform': 3.0, 'bus_station': 8.0, 'ferry_terminal': 15.0, 'railway_station': 12.0,
	'subway_station': 10.0, 'pier': 0.0}
INF = oku('base_infrastructure', ['id', 'subtype', 'class', 'names', 'source_tags', 'sources', 'geometry', 'level'])
ulas_t, iskele_t = Tuval(), Tuval()
ULAS = []
for r in INF:
	c = r['class']
	if r['subtype'] not in ('transit', 'pier') or c not in TAMPON:
		continue
	g = karo_geom(r['geometry'])
	if not g.intersects(KUTU):
		continue
	t = tags(r)
	yer_alti = (r.get('level') or 0) < 0 or t.get('location') == 'underground'
	ULAS.append({'id': r['id'], 'osm': osm_id(r), 'sinif': c, 'ad': (r.get('names') or {}).get('primary'), 'tampon_m': TAMPON[c],
		'yeralti': yer_alti, 'g': g, 'durum': 'gercek' if osm_id(r) else 'kaynak_osm_degil'})
	if yer_alti and c in ('platform',):
		continue                                 # yer altı peronu yüzeyde alan tutmaz
	if c == 'pier':
		if g.geom_type in ('LineString', 'MultiLineString'):
			iskele_t.cizgi(g, 8.0)
		else:
			iskele_t.alan(g)
		continue
	if g.geom_type == 'Point':
		ulas_t.nokta(g.x, g.y, max(TAMPON[c], 3.0))
	elif g.geom_type in ('LineString', 'MultiLineString'):
		ulas_t.cizgi(g, 4.0 + 2 * TAMPON[c])
	else:
		ulas_t.alan(g.buffer(TAMPON[c] / 6.0) if TAMPON[c] else g)
# OSM ana API'den (Ali 13.12) yüzey metro/tramvay girişleri + otobüs terminalleri: Overture'da giriş sınıfı yok
_gp = os.path.join(KOK, 'tools/harita/kaynak/osm_api_girisler.json')
_gs = 0
if os.path.exists(_gp):
	for _r in json.load(open(_gp, encoding='utf-8'))['kayit']:
		_x, _y = IZ.karo(_r['ll'][1], _r['ll'][0])
		if 0 <= _x < IZ.w and 0 <= _y < IZ.h:
			ulas_t.nokta(_x, _y, _r['tampon_m'])
			ULAS.append({'id': _r['osm'], 'osm': _r['osm'], 'sinif': 'osm_api_' + _r['tur'], 'ad': _r['ad'], 'tampon_m': _r['tampon_m'],
				'yeralti': False, 'g': shapely.Point(_x, _y), 'durum': 'gercek'})
			_gs += 1
QAR['sayim']['osm_api_giris_terminal'] = _gs
ulasim = ulas_t.kaplama() >= 0.35
iskele = iskele_t.kaplama() >= 0.35
maske_kaydet('ulasim_rezerv', ulasim)
maske_kaydet('iskele', iskele)
QAR['sayim']['ulasim_nesne'] = dict(sorted({c: sum(1 for u in ULAS if u['sinif'] == c) for c in TAMPON}.items()))

# ================= 7) landmark ve özel parseller =================
# Kapalıçarşı: OSM w303807317 "Kapalı Çarşı" (landuse=retail, historic=district, UNESCO 356bis) — tek kaynak poligon.
KC = None
for r in LU:
	if osm_id(r) and osm_id(r).startswith('w303807317@'):
		KC = r
if KC is None:
	raise SystemExit('HATA: Kapalıçarşı poligonu (OSM w303807317) ham veride yok')
kc_g = karo_geom(KC['geometry'])
kc_t = Tuval()
kc_t.alan(kc_g)
kc = kc_t.kaplama() >= 0.5
maske_kaydet('kapalicarsi', kc)
kc_ll = shapely.from_wkb(KC['geometry'])
json.dump({'_not': 'Kapalıçarşı tek kaynak poligonu (Ali 13.12): 3D tonoz/kubbe alanı, apartman bastırma ve üretim rezervi bunu okur.',
	'kaynak': 'OpenStreetMap', 'osm': osm_id(KC), 'durum': 'gercek', 'etiket': {k: v for k, v in tags(KC).items() if k in ('landuse', 'historic', 'amenity', 'tourism', 'ref:whc', 'wikipedia')},
	'wgs84': [[round(x, 7), round(y, 7)] for x, y in kc_ll.exterior.coords],
	'karo': [[round(x, 2), round(y, 2)] for x, y in kc_g.exterior.coords],
	'alan_m2': round(kc_g.area * 36), 'karo_sayisi': int(kc.sum())},
	open(os.path.join(OUT, 'kapalicarsi.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
# Landmark kampüsleri: OSM'de tarihî/turistik/dinî/kamu alanı olan land_use poligonları (avlu + bahçe + yapı) rezerv
KAMPUS_LU = {('religious', 'religious'), ('education', 'university'), ('education', 'school'), ('education', 'college'),
	('medical', 'hospital'), ('military', 'military'), ('recreation', 'stadium')}
REZ = []
kamp_t = Tuval()
tarihi_t = Tuval()                              # v443: tarihî/turistik parsel (saray, müze, külliye): katı bilinmeyen yapı alçak taş
for r in LU:
	t = tags(r)
	k = (r['subtype'], r['class'])
	_ad = (r.get('names') or {}).get('primary') or ''
	tarihi = 'historic' in t or t.get('tourism') in ('attraction', 'museum') or 'heritage' in t or \
		any(w in _ad for w in ('Sarayı', 'Kasrı', 'Köşkü', 'Külliyesi', 'Hisarı'))   # v443: saray bahçesi OSM'de park (Dolmabahçe)
	if k in KAMPUS_LU or tarihi:
		g = karo_geom(r['geometry'])
		if g.area * 36 < 300:
			continue
		kamp_t.alan(g)
		if tarihi or k == ('religious', 'religious'):
			tarihi_t.alan(g)
		REZ.append({'id': r['id'], 'osm': osm_id(r), 'tur': 'tarihi' if tarihi else k[1], 'ad': (r.get('names') or {}).get('primary'),
			'neden': 'landmark/kampüs parseli: avlu, bahçe ve girişleriyle korunur; prosedürel bina yasak', 'durum': 'gercek',
			'karo_kutu': [round(v, 1) for v in g.bounds]})
kampus = kamp_t.kaplama() >= 0.5
maske_kaydet('landmark_kampus', kampus)
tarihi_m = tarihi_t.kaplama() >= 0.5
maske_kaydet('tarihi_parsel', tarihi_m)

# ================= 8) bina ayak izleri =================
BLD = oku('buildings_building', ['id', 'names', 'sources', 'height', 'num_floors', 'subtype', 'class', 'is_underground', 'geometry'])
KAMU = {'civic', 'education', 'medical', 'religious', 'government', 'transportation', 'public', 'school', 'university', 'hospital',
	'mosque', 'church', 'synagogue', 'library', 'kindergarten', 'train_station', 'public'}
SINIF = {'bilinmiyor': 0, 'konut': 1, 'ticari': 2, 'kamu': 3, 'sanayi': 4, 'gokdelen': 5, 'yuksek': 6, 'ulasim': 7, 'dini': 8, 'yardimci': 9}
osm_t, ml_t = Tuval(), Tuval()
sinif_im = Image.new('L', (W, H))
kat_im = Image.new('L', (W, H))
bay_im = Image.new('L', (W, H))
pid_im = Image.new('I', (W, H))
ds, dk, db, dp = ImageDraw.Draw(sinif_im), ImageDraw.Draw(kat_im), ImageDraw.Draw(bay_im), ImageDraw.Draw(pid_im)
sayim = {'osm': 0, 'ml': 0, 'kat_gercek': 0, 'kat_yukseklikten': 0, 'kat_yok': 0, 'yeralti': 0}
BLOK = 512
bloklar = {}
for r in BLD:
	if r.get('is_underground'):
		sayim['yeralti'] += 1
		continue
	ds_ = veri_kumesi(r)
	osm = osm_id(r)
	g = karo_geom(r['geometry'])
	if not g.intersects(KUTU):
		continue
	kat, bay = 0, 0
	c, st = (r.get('class') or ''), (r.get('subtype') or '')
	dini_ = c in ('mosque', 'church', 'synagogue', 'chapel', 'cathedral', 'religious') or st == 'religious'
	if r.get('num_floors'):
		kat, bay = int(r['num_floors']), 1                      # gerçek: building:levels
		sayim['kat_gercek'] += 1
	elif r.get('height') and not dini_:                          # v447: caminin height'ı kubbe/minare tepesi, kat değil
		kat, bay = max(1, int(round(float(r['height']) / 3.0))), 2   # türetilmiş: gerçek yükseklik / 3 m
		sayim['kat_yukseklikten'] += 1
	else:
		sayim['kat_yok'] += 1
	h = float(r.get('height') or 0)
	if dini_:
		sn = 'dini'                                             # v447: dinî önce (yüksekliği gökdelen saydırmaz)
	elif h >= 60 or kat >= 20:
		sn = 'gokdelen'
	elif kat >= 9 or h >= 27:
		sn = 'yuksek'
	elif c == 'train_station' or st == 'transportation':
		sn = 'ulasim'
	elif c in KAMU or st in KAMU:
		sn = 'kamu'
	elif st == 'industrial' or c in ('industrial', 'warehouse'):
		sn = 'sanayi'
	elif st == 'commercial' or c in ('commercial', 'retail', 'office', 'hotel'):
		sn = 'ticari'
	elif st == 'outbuilding' or c in ('shed', 'roof', 'garage', 'garages', 'shelter', 'service'):
		sn = 'yardimci'
	elif st == 'residential' or c in ('apartments', 'residential', 'house', 'detached', 'dormitory'):
		sn = 'konut'
	else:
		sn = 'bilinmiyor'
	if osm:
		sayim['osm'] += 1
		hedef = osm_t
	else:
		sayim['ml'] += 1
		bay |= 4                                                # OSM dışı (Microsoft ML Buildings, Overture)
		hedef = ml_t
	hedef.alan(g)
	pid = int(hashlib.md5(r['id'].encode()).hexdigest()[:7], 16) + 1
	for p in getattr(g, 'geoms', [g]):
		if p.geom_type != 'Polygon':
			continue
		q = list(p.exterior.coords)
		if len(q) < 3:
			continue
		dk.polygon(q, fill=min(255, kat))
		ds.polygon(q, fill=SINIF[sn])
		db.polygon(q, fill=bay)
		dp.polygon(q, fill=pid)
	# hassas ayak izi yan verisi (blok başına; WGS84 değil, kapsamın TM metresi; dm tamsayı)
	cx, cy = g.centroid.x, g.centroid.y
	bk = '%d_%d' % (int(cx // BLOK), int(cy // BLOK))
	ring = []
	for p in getattr(g, 'geoms', [g]):
		if p.geom_type == 'Polygon':
			ring.append([[int(round(x * 60)), int(round(y * 60))] for x, y in shapely.simplify(p, 0.05).exterior.coords])
	bloklar.setdefault(bk, []).append({'id': r['id'], 'osm': osm, 'k': ds_[0] if ds_ else None, 'kat': kat or None,
		'kd': ['yok', 'gercek', 'turetilmis'][bay & 3], 'h': round(h, 1) or None, 's': sn, 'c': c or None, 'p': ring})
osm_b = osm_t.kaplama() >= 0.5
ml_b = (ml_t.kaplama() >= 0.5) & ~osm_b
maske_kaydet('bina_osm', osm_b)
maske_kaydet('bina_ml', ml_b)
QAR['sayim']['bina'] = sayim
print('bina', sayim, flush=True)

# ================= KAROLARA BİRLEŞTİRME (öncelik + koruma) =================
T = np.full((H, W), WATER, np.uint8)
korunan = np.zeros((H, W), bool)                 # bina YAZILAMAZ (sonradan hiçbir adım çeviremez)
# su üstü: köprü ve iskele
# su üstünde: köprü bayraklı yollar ve yükseltilmiş ray; kıyıya 2 karo yakın yol (kıyı yolu taşması). Bayraksız ve
# kısmen tünel olan deniz geçişi (Avrasya Tüneli, Marmaray) yüzeye çizilmez.
T[~kara & (kopru | ray_kopru | ((yol | sokak | yaya) & ndimage.binary_dilation(kara, iterations=2)))] = BRIDGE
T[~kara & iskele] = QUAY
# kara: varsayılan boş (sonra sınıflanır); 255 = henüz atanmadı
T[kara] = 255
# katman 3: yollar ve yaya
T[kara & yaya] = STREET
T[kara & sokak] = STREET
T[kara & kaldirim] = STREET
T[kara & yol] = ROAD
korunan |= kara & (yol | sokak | kaldirim)
# katman 4: ray yüzeyi
T[kara & ray & (T != ROAD)] = RAIL
korunan |= kara & ray
# katman 5: açık alanlar (gerçek binalar dışında; park içindeki gerçek köşk/kafe yapısı korunur, raporlanır)
T[kara & (T == 255) & meydan] = PLAZA
T[kara & (T == 255) & saha] = PITCH
T[kara & (T == 255) & yesil] = PARK
# katman 6: ulaşım yaklaşım alanları (durak cebi, peron, terminal önü) — yürünebilir meydan, bina yasak
ulas_ac = kara & ulasim & ~np.isin(T, [ROAD, RAIL])
T[ulas_ac & ~osm_b] = PLAZA
korunan |= kara & ulasim & ~osm_b
# katman 7: Kapalıçarşı — çarşı içi: gerçek iç sokaklar (OSM yolları) korunur, geri kalanı tek katlı çarşı dokusu
kc_ic = kara & kc
T[kc_ic & ~korunan & ~np.isin(T, [STREET, ROAD, PLAZA, RAIL])] = BUILD
# katman 8: gerçek bina ayak izleri (yalnız atanmamış ya da açık alan karolarına; korunanlara asla)
bina_yaz = kara & osm_b & ~korunan & ~kc_ic
T[bina_yaz & (T == 255)] = BUILD
park_ici_bina = bina_yaz & np.isin(T, [PARK, PLAZA, PITCH])
T[park_ici_bina] = BUILD                         # parktaki gerçek yapı (köşk, kafe, cami) — raporlanır
ml_yaz = kara & ml_b & ~korunan & ~kc_ic & (T == 255)
T[ml_yaz] = BUILD                                # OSM dışı ML izi (bina.png B bit 4 ile işaretli)
# katman 9: kalan boş kara — prosedürel bina YOK; yola değen şerit yaya alanı, ada içi bahçe/avlu (türetilmiş)
bos = kara & (T == 255)
yola_bakan = bos & ndimage.binary_dilation(np.isin(T, [ROAD, STREET]), iterations=1)
T[yola_bakan] = STREET
T[bos & ~yola_bakan] = PARK
QAR['sayim']['bos_karo_yaya_turetilmis'] = int(yola_bakan.sum())
QAR['sayim']['bos_karo_bahce_turetilmis'] = int((bos & ~yola_bakan).sum())
QAR['sayim']['park_ici_gercek_bina_karo'] = int(park_ici_bina.sum())
QAR['sayim']['prosedurel_bina_karo'] = 0
# harita kenarı
ker = np.zeros((H, W), bool)
ker[:3, :] = ker[-3:, :] = True
ker[:, :3] = ker[:, -3:] = True
T[ker & kara] = LOCKED

# ---------- koruma denetimi (kabul koşulu 3 ve 5) ----------
ihlal = (T == BUILD) & korunan
if ihlal.any():
	raise SystemExit('HATA: korunan alana bina yazılmış: %d karo' % int(ihlal.sum()))
bina_m = T == BUILD
for ad_, m in (('su', ~kara), ('yol', yol & kara), ('ray', ray & kara), ('ulasim', ulasim & kara & ~osm_b)):
	QAR['sayim']['cakisma_bina_' + ad_] = int((bina_m & m & ~kc_ic).sum())

# ---------- G: parsel (her gerçek bina kendi parseli), B: semt stili ----------
pid = np.asarray(pid_im, np.int64)
G = ((pid * 2654435761) >> 7 & 0xff).astype(np.uint8)
G[T != BUILD] = 0
G[(T == BUILD) & (pid == 0)] = 1
kat = np.asarray(kat_im, np.uint8).copy()
sinif = np.asarray(sinif_im, np.uint8).copy()
bay = np.asarray(bay_im, np.uint8).copy()
kat[T != BUILD] = 0
sinif[T != BUILD] = 0
bay[T != BUILD] = 0
bay[kc_ic & (T == BUILD)] |= 16                   # Kapalıçarşı çarşı dokusu (apartman değil)
bay[kampus & (T == BUILD)] |= 8                   # landmark/kampüs parseli içinde
bay[tarihi_m & (T == BUILD)] |= 32                # v443: tarihî/dinî parsel (saray, müze, külliye): 3D alçak taş yapı
np.save(os.path.join(HAM, 'T.npy'), T)
np.save(os.path.join(HAM, 'G.npy'), G)
Image.fromarray(np.dstack([kat, sinif, bay]), 'RGB').save(os.path.join(OUT, 'bina.png'), optimize=True)
json.dump({'_not': 'Landmark/kampüs ve ulaşım rezervleri (bina üretimine kapalı). karo_kutu: x0,y0,x1,y1 karo.', 'landmark': REZ,
	'ulasim': [{'id': u['id'], 'osm': u['osm'], 'sinif': u['sinif'], 'ad': u['ad'], 'tampon_m': u['tampon_m'], 'yeralti': u['yeralti'],
		'durum': u['durum'], 'karo': [round(v, 1) for v in u['g'].bounds]} for u in sorted(ULAS, key=lambda u: u['id'])]},
	open(os.path.join(OUT, 'rezerv.json'), 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
# hassas ayak izleri (~58 MB) depoya girmez: işlenmiş ara veri olarak .harita_ham altında (aynı komut yeniden üretir).
# Oyun şimdilik bina.png'deki 6 m karo yaklaşımını kullanır; hassas izden mesh üretimi sonraki adım (manifestte yazılı).
os.makedirs(os.path.join(HAM, 'islenmis', 'binalar'), exist_ok=True)
for bk, L in sorted(bloklar.items()):
	with gzip.open(os.path.join(HAM, 'islenmis', 'binalar', bk + '.json.gz'), 'wt', encoding='utf-8') as f:
		json.dump({'blok': BLOK, 'birim': 'karo/60 (=0.1 m)', 'binalar': sorted(L, key=lambda b: b['id'])}, f, ensure_ascii=False, separators=(',', ':'))
QAR['sayim']['karo'] = {k: int((T == v).sum()) for k, v in (('su', WATER), ('sokak', STREET), ('meydan', PLAZA), ('bina', BUILD),
	('park', PARK), ('yol', ROAD), ('ray', RAIL), ('kopru', BRIDGE), ('rihtim', QUAY), ('kilitli', LOCKED), ('saha', PITCH))}
json.dump(QAR, open(os.path.join(QA, 'katman_rapor.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps(QAR['sayim'], ensure_ascii=False), flush=True)

# ---------- ray hatları (rota üretimi için ara veri) ----------
with gzip.open(os.path.join(HAM, 'ray_hat.json.gz'), 'wt', encoding='utf-8') as f:
	json.dump([dict({k: v for k, v in x.items() if k != 'g'}, p=[list(c) for c in getattr(x['g'], 'coords', [])]) for x in RAY_HAT], f)
with gzip.open(os.path.join(HAM, 'ulasim.json.gz'), 'wt', encoding='utf-8') as f:
	json.dump([dict({k: v for k, v in u.items() if k != 'g'}, x=u['g'].centroid.x, y=u['g'].centroid.y) for u in ULAS], f, ensure_ascii=False)
print('bitti', flush=True)
