#!/usr/bin/env python3
# v441 Gerçek ölçekli İstanbul — HAM VERİ İNDİRİCİ (tekrarlanabilir, sürümü sabit).
# Kaynak: Overture Maps Foundation, sabit sürüm SURUM (herkese açık S3, hesapsız, ücretsiz). Overture bu temalarda
# OpenStreetMap verisini dağıtır; her kaydın "sources" alanı OSM nesne kimliğini (ör. w123@7 = yol/bina 123, sürüm 7)
# ve veri kümesini taşır. OSM dışı kaynaklı kayıtlar (ör. makine öğrenmesi bina izleri) ayrı işaretlenir, OSM sayılmaz.
# Not: openstreetmap.org, Overpass ve Geofabrik bu geliştirme ortamının ağından erişilemiyor (13.12 denendi, 403).
# Kullanım (proje kökünden): python3 tools/harita/indir.py
# Çıktı: .harita_ham/<SURUM>/*.parquet (depoya girmez; aynı komut aynı veriyi indirir), data/istanbul_gercek/kapsam.json,
#        data/istanbul_gercek/kaynak.json (sürüm, indirme tarihi, sorgu kutusu, satır sayıları, lisans).
import io, os, re, sys, ssl, json, datetime, urllib.request
from concurrent.futures import ThreadPoolExecutor
import pyarrow as pa, pyarrow.parquet as pq, pyarrow.compute as pc
import shapely
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import proj

SURUM = '2026-11-18.0'
KOVA = 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com'
ILCELER = ['Fatih', 'Beyoğlu', 'Beşiktaş', 'Şişli', 'Üsküdar', 'Kadıköy']   # Ali 13.12: altı ilçenin tamamı
PAY_M = 600.0                                   # kapsam çevre payı (kıyı ve ulaşım bağlantıları için)
HAM = os.path.join(proj.KOK, '.harita_ham', SURUM)
OUT = os.path.join(proj.KOK, 'data', 'istanbul_gercek')
_ca = os.path.expanduser('~/.ccr/ca-bundle.crt')
CTX = ssl.create_default_context(cafile=_ca) if os.path.exists(_ca) else None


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
		for den in range(4):
			try:
				r = urllib.request.Request(s.url, headers={'Range': 'bytes=%d-%d' % (s.pos, e)})
				d = urllib.request.urlopen(r, context=CTX, timeout=300).read()
				break
			except Exception:
				if den == 3:
					raise
		s.pos += len(d)
		return d
	def readinto(s, b):
		d = s.read(len(b)); b[:len(d)] = d
		return len(d)


def dosyalar(tema, tur):
	out, tok = [], ''
	while True:
		u = KOVA + '/?list-type=2&prefix=release/%s/theme=%s/type=%s/' % (SURUM, tema, tur) + ('&continuation-token=' + urllib.parse.quote(tok) if tok else '')
		x = urllib.request.urlopen(u, context=CTX).read().decode()
		out += [(k, int(sz)) for k, sz in re.findall(r'<Key>([^<]+)</Key>.*?<Size>(\d+)</Size>', x)]
		m = re.search(r'<NextContinuationToken>([^<]+)</NextContinuationToken>', x)
		if not m:
			return out
		tok = m.group(1)


def oku(tema, tur, bb, kolonlar=None):
	"""Kutuya (lon0, lat0, lon1, lat1) değen satırlar; yalnız ilgili satır grupları indirilir."""
	def tek(ks):
		k, sz = ks
		f = pq.ParquetFile(Uzak(KOVA + '/' + k, sz))
		md = f.metadata
		ix = {md.schema.column(i).path: i for i in range(md.num_columns)}
		sec = []
		for rg in range(md.num_row_groups):
			g = md.row_group(rg)
			st = lambda n: g.column(ix[n]).statistics
			if st('bbox.xmin').min > bb[2] or st('bbox.xmax').max < bb[0] or st('bbox.ymin').min > bb[3] or st('bbox.ymax').max < bb[1]:
				continue
			sec.append(rg)
		if not sec:
			return None
		kol = [c for c in (kolonlar or f.schema_arrow.names)] 
		kol = [c for c in kol if c in f.schema_arrow.names]
		if 'bbox' not in kol:
			kol.append('bbox')
		tb = f.read_row_groups(sec, columns=kol)
		b = tb.column('bbox')
		m = pc.and_(pc.and_(pc.less_equal(pc.struct_field(b, 'xmin'), bb[2]), pc.greater_equal(pc.struct_field(b, 'xmax'), bb[0])),
			pc.and_(pc.less_equal(pc.struct_field(b, 'ymin'), bb[3]), pc.greater_equal(pc.struct_field(b, 'ymax'), bb[1])))
		return tb.filter(m)
	with ThreadPoolExecutor(8) as ex:
		parca = [t for t in ex.map(tek, sorted(dosyalar(tema, tur))) if t is not None and t.num_rows]
	if not parca:
		return None
	tb = pa.concat_tables(parca, promote_options='permissive')
	return tb.sort_by('id')                         # deterministik sıra


def ad(n):
	return (n or {}).get('primary') or ''


def main():
	os.makedirs(HAM, exist_ok=True)
	os.makedirs(OUT, exist_ok=True)
	kaynak = {'kaynak': 'Overture Maps Foundation — OpenStreetMap verisinin dağıtımı', 'surum': SURUM, 'kova': KOVA,
		'indirme_tarihi': datetime.date.today().isoformat(),
		'lisans': {'OpenStreetMap': 'ODbL 1.0 — © OpenStreetMap katkıcıları (openstreetmap.org/copyright)',
			'Overture': 'Overture Maps Foundation; tema lisansları kaydın sources.license alanında (OSM türevleri ODbL)'},
		'tablolar': {}}
	# 1) kapsam: altı ilçenin OSM idari sınırı (Overture divisions → OSM relation kimliği)
	dv = oku('divisions', 'division_area', (28.85, 40.90, 29.20, 41.16))
	ilce = {}
	for r in dv.to_pylist():
		if r.get('subtype') == 'county' and r.get('class') == 'land' and ad(r.get('names')) in ILCELER:
			osm = [s['record_id'] for s in (r.get('sources') or []) if s.get('dataset') == 'OpenStreetMap' and str(s.get('record_id', '')).startswith('r')]
			ilce[ad(r['names'])] = {'geom': shapely.from_wkb(r['geometry']), 'osm': osm[0] if osm else None, 'overture_id': r['id']}
	eksik = [i for i in ILCELER if i not in ilce or ilce[i]['osm'] is None]
	if eksik:
		raise SystemExit('HATA: ilçe sınırı bulunamadı ya da OSM kimliği yok: %s' % eksik)
	birlesik = shapely.union_all([v['geom'] for v in ilce.values()])
	lo0, la0, lo1, la1 = birlesik.bounds
	# metrik kapsam: TM'de ilçe birleşiminin sınırı + PAY_M, 6 m karoya hizalı
	xs, ys = proj.metre([lo0, lo1, lo0, lo1], [la0, la0, la1, la1])
	g = shapely.ops.transform(lambda x, y, z=None: proj.metre(x, y), birlesik) if False else None
	ex, ny = [], []
	for poly in getattr(birlesik, 'geoms', [birlesik]):
		e, n = proj.metre(*zip(*poly.exterior.coords))
		ex += list(e); ny += list(n)
	e0 = (int(min(ex) - PAY_M) // 6) * 6
	e1 = (int(max(ex) + PAY_M) // 6 + 1) * 6
	n1 = (int(max(ny) + PAY_M) // 6 + 1) * 6
	n0 = (int(min(ny) - PAY_M) // 6) * 6
	W, H = (e1 - e0) // 6, (n1 - n0) // 6
	ll = [proj.wgs(a, b) for a, b in [(e0, n0), (e1, n0), (e0, n1), (e1, n1)]]
	BB = (min(p[0] for p in ll), min(p[1] for p in ll), max(p[0] for p in ll), max(p[1] for p in ll))
	kapsam = {'_not': 'Gerçek ölçekli İstanbul kapsamı: altı ilçenin OSM idari sınırı + %d m pay. Dönüşüm tools/harita/proj.py.' % PAY_M,
		'proj': proj.PROJ, 'karo_m': 6, 'e0': e0, 'n0': n1, 'w': W, 'h': H, 'bbox_wgs84': [round(v, 6) for v in BB],
		'ilceler': {k: {'osm': v['osm'], 'overture_id': v['overture_id'], 'durum': 'gercek',
			'p': [[[round(x, 6), round(y, 6)] for x, y in pg.exterior.coords] for pg in getattr(v['geom'], 'geoms', [v['geom']])]} for k, v in ilce.items()}}
	json.dump(kapsam, open(os.path.join(OUT, 'kapsam.json'), 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
	print('kapsam %d x %d karo (%.1f x %.1f km), WGS84 kutu %s' % (W, H, W * 6 / 1000, H * 6 / 1000, BB), flush=True)
	# 2) temalar
	ISLER = [('base', 'land'), ('base', 'water'), ('base', 'land_use'), ('base', 'land_cover'), ('base', 'infrastructure'),
		('transportation', 'segment'), ('transportation', 'connector'), ('buildings', 'building'), ('buildings', 'building_part')]
	for tema, tur in ISLER:
		tb = oku(tema, tur, BB)
		n = 0 if tb is None else tb.num_rows
		if tb is not None:
			pq.write_table(tb.drop_columns(['bbox']) if 'bbox' in tb.column_names else tb, os.path.join(HAM, '%s_%s.parquet' % (tema, tur)), compression='zstd')
		kaynak['tablolar']['%s/%s' % (tema, tur)] = n
		print(tema, tur, n, flush=True)
	kaynak['bbox_wgs84'] = list(BB)
	json.dump(kaynak, open(os.path.join(OUT, 'kaynak.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
	main()
