#!/usr/bin/env python3
# v441 K3a-6: Gerçek ölçekli İstanbul için ek veri (kıyı, park/yeşil, mezarlık, orman, ibadet yeri, ray, iskele).
# Kaynak: Overture Maps "base" ve "transportation" temaları (OpenStreetMap türevi, ODbL; oyunda "© OpenStreetMap
# katkıcıları" yazısı zaten var). Ücretsiz, hesapsız: herkese açık S3 kovası, HTTP aralık okumasıyla yalnız kutuya
# düşen satır grupları indirilir (~15 MB). Çıktı tools/osm_bolge.py'nin "ek" biçiminde: {"ogeler": [{etiketler..., "p": [[lon, lat]...]}]}.
# Kullanım: python3 -I tools/overture_cek.py [cikti.json.gz]   (pyarrow + shapely gerekir: pip install pyarrow shapely)
import io, os, re, sys, ssl, gzip, json, urllib.request
import pyarrow.parquet as pq, pyarrow.compute as pc
import shapely
from shapely.geometry import box

SURUM = '2026-11-18.0'
KOVA = 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com'
BB = (28.905, 40.958, 29.075, 41.092)          # lon0, lat0, lon1, lat1: Yedikule–Esentepe–Üsküdar–Caddebostan
CIKTI = sys.argv[1] if len(sys.argv) > 1 else 'art/referans/osm/istanbul_ek.json.gz'
_ca = os.path.expanduser('~/.ccr/ca-bundle.crt')
CTX = ssl.create_default_context(cafile=_ca) if os.path.exists(_ca) else None
KUTU = box(*BB)


class Uzak(io.RawIOBase):
	def __init__(s, url, size):
		s.url, s.size, s.pos = url, size, 0
	def seekable(s): return True
	def readable(s): return True
	def tell(s): return s.pos
	def seek(s, o, w=0):
		s.pos = o if w == 0 else (s.pos + o if w == 1 else s.size + o)
		return s.pos
	def read(s, n=-1):
		if n < 0: n = s.size - s.pos
		if n == 0 or s.pos >= s.size: return b''
		e = min(s.size, s.pos + n) - 1
		r = urllib.request.Request(s.url, headers={'Range': 'bytes=%d-%d' % (s.pos, e)})
		d = urllib.request.urlopen(r, context=CTX, timeout=180).read()
		s.pos += len(d)
		return d
	def readinto(s, b):
		d = s.read(len(b)); b[:len(d)] = d
		return len(d)


def oku(tema, tur, kolonlar):
	x = urllib.request.urlopen(KOVA + '/?list-type=2&prefix=release/%s/theme=%s/type=%s/' % (SURUM, tema, tur), context=CTX).read().decode()
	satir = []
	for k, sz in re.findall(r'<Key>([^<]+)</Key>.*?<Size>(\d+)</Size>', x):
		f = pq.ParquetFile(Uzak(KOVA + '/' + k, int(sz)))
		md = f.metadata
		ix = {md.schema.column(i).path: i for i in range(md.num_columns)}
		sec = []
		for rg in range(md.num_row_groups):
			g = md.row_group(rg)
			s = lambda n: g.column(ix[n]).statistics
			if s('bbox.xmin').min > BB[2] or s('bbox.xmax').max < BB[0] or s('bbox.ymin').min > BB[3] or s('bbox.ymax').max < BB[1]:
				continue
			sec.append(rg)
		if not sec:
			continue
		kol = [c for c in kolonlar + ['geometry', 'bbox'] if c in f.schema_arrow.names]
		tb = f.read_row_groups(sec, columns=kol)
		bb = tb.column('bbox')
		m = pc.and_(pc.and_(pc.less_equal(pc.struct_field(bb, 'xmin'), BB[2]), pc.greater_equal(pc.struct_field(bb, 'xmax'), BB[0])),
			pc.and_(pc.less_equal(pc.struct_field(bb, 'ymin'), BB[3]), pc.greater_equal(pc.struct_field(bb, 'ymax'), BB[1])))
		satir += tb.filter(m).drop_columns(['bbox']).to_pylist()
	print(tema, tur, len(satir), flush=True)
	return satir


def ad(r):
	n = r.get('names') or {}
	return (n.get('primary') or '') if isinstance(n, dict) else ''


def yuvarla(cs):
	return [[round(x, 6), round(y, 6)] for x, y in cs]


O = []


def alan(g, et):
	g = g.intersection(KUTU)
	for p in getattr(g, 'geoms', [g]):
		if p.geom_type == 'Polygon' and not p.is_empty and p.area > 0:
			e = dict(et); e['alan'] = 1; e['p'] = yuvarla(p.exterior.coords)
			O.append(e)


def cizgi(g, et):
	g = g.intersection(KUTU.buffer(0.003))
	for c in getattr(g, 'geoms', [g]):
		if c.geom_type == 'LineString' and not c.is_empty:
			e = dict(et); e['p'] = yuvarla(c.coords)
			O.append(e)


# kıyı: kara çokgenlerinin halkaları (kutuya kırpılmış)
for r in oku('base', 'land', ['subtype', 'class']):
	if r['subtype'] != 'land':
		continue
	g = shapely.from_wkb(r['geometry']).intersection(KUTU)
	for p in getattr(g, 'geoms', [g]):
		if p.geom_type == 'Polygon':
			for ring in [p.exterior] + list(p.interiors):
				cizgi(shapely.LineString(ring.coords), {'natural': 'coastline'})
	# ağaçlık/orman da kara temasında
for r in oku('base', 'land', ['subtype', 'class']):
	if r['subtype'] == 'forest':
		alan(shapely.from_wkb(r['geometry']), {'landuse': 'forest'})
LU = {('park', 'park'): {'leisure': 'park'}, ('horticulture', 'garden'): {'leisure': 'garden'}, ('managed', 'grass'): {'landuse': 'grass'},
	('cemetery', 'cemetery'): {'landuse': 'cemetery'}, ('recreation', 'pitch'): {'leisure': 'pitch'}, ('cemetery', 'grave_yard'): {'landuse': 'cemetery'}}
for r in oku('base', 'land_use', ['subtype', 'class', 'names']):
	g = shapely.from_wkb(r['geometry'])
	if g.geom_type not in ('Polygon', 'MultiPolygon'):
		continue
	k = (r['subtype'], r['class'])
	if k in LU:
		e = dict(LU[k]); n = ad(r)
		if n: e['name'] = n
		alan(g, e)
	elif r['subtype'] == 'religious':
		n = ad(r)
		e = {'amenity': 'place_of_worship', 'religion': 'muslim' if re.search(r'Cami|Mescid|Mescit|Külliye', n) else ('christian' if re.search(r'Kilise|Church|Ayios|Aya ', n) else '')}
		if n: e['name'] = n
		alan(g, e)
for r in oku('base', 'water', ['subtype', 'class']):
	if r['subtype'] in ('water', 'pond', 'reservoir', 'lake'):
		g = shapely.from_wkb(r['geometry'])
		if g.geom_type in ('Polygon', 'MultiPolygon'):
			alan(g, {'natural': 'water'})
for r in oku('base', 'infrastructure', ['subtype', 'class']):
	if r['class'] in ('pier', 'breakwater', 'quay'):
		g = shapely.from_wkb(r['geometry'])
		if g.geom_type in ('Polygon', 'MultiPolygon'):
			alan(g, {'man_made': 'pier' if r['class'] != 'breakwater' else 'breakwater'})
		else:
			cizgi(g, {'man_made': 'pier' if r['class'] != 'breakwater' else 'breakwater'})
RAY = {'tram': 'tram', 'standard_gauge': 'rail', 'light_rail': 'light_rail', 'subway': 'subway', 'funicular': 'funicular', 'narrow_gauge': 'rail'}
for r in oku('transportation', 'segment', ['subtype', 'class', 'rail_flags', 'names']):
	if r['subtype'] != 'rail' or r['class'] not in RAY:
		continue
	fl = json.dumps(r.get('rail_flags') or '')
	e = {'railway': RAY[r['class']]}
	if 'is_tunnel' in fl or r['class'] == 'subway': e['tunnel'] = 'yes'
	if 'is_bridge' in fl: e['bridge'] = 'yes'
	cizgi(shapely.from_wkb(r['geometry']), e)
json.dump({'_not': 'Overture Maps %s (OpenStreetMap türevi, © OpenStreetMap katkıcıları, ODbL), kutu %s: kıyı, park/yeşil, mezarlık, orman, ibadet yeri, ray, iskele. tools/overture_cek.py üretir; p: [[lon, lat], ...]; alan: kapalı çokgen.' % (SURUM, BB),
	'ogeler': O}, gzip.open(CIKTI, 'wt', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
print('öğe', len(O), CIKTI, os.path.getsize(CIKTI) // 1024, 'KB')
