# v441: Ali'nin OSM ana API referansıyla (13.12 16:42-16:57 UTC çekimi) çapraz kontrol. Ham dosya depoda değil:
#   python3 tools/harita/capraz.py <istanbul_osm_referans.json>
# Her landmark için: referans dış sınır poligonunun merkezi ile oyun mekânının uzaklığı ve mekânın poligon içinde olup olmadığı.
# Sonuç: data/istanbul_gercek/qa/capraz_kontrol.json (referans yalnız denetim içindir; harita kendi indirmesinden üretilir).
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import proj
import shapely

I = proj.Izgara()
ref = json.load(open(sys.argv[1], encoding='utf-8'))
V = json.load(open(os.path.join(proj.KOK, 'data/istanbul_gercek/venues.json'), encoding='utf-8'))
ESLE = {'Taksim Meydanı / Gezi Parkı': 'Taksim Meydanı', 'Haydarpaşa Garı': 'Haydarpaşa', 'Sultanahmet Camii': 'Sultanahmet Camii'}
out = {'referans': ref['meta']['kaynak'], 'cekim_utc': ref['meta']['veri_tarihi']['cekim_zamani_utc'], 'landmark': []}
for l in ref['landmarklar']:
	polys = []
	for s in l.get('dis_sinir') or []:
		h = s.get('dis_halka')
		if isinstance(h, str):
			h = json.loads(h)
		for ring in h or []:
			if len(ring) >= 3:
				polys.append(shapely.Polygon([I.karo(p[1], p[0]) for p in ring]).buffer(0))
	ad = ESLE.get(l['ad'], l['ad'])
	v = next((v for v in V if v['n'] == ad), None) or next((v for v in V if v['n'].startswith(ad.split(' /')[0])), None)
	k = {'ad': l['ad'], 'osm': '%s/%s' % (l['dis_sinir'][0]['osm_tur'], l['dis_sinir'][0]['osm_id']) if l.get('dis_sinir') else None}
	if not polys:
		k['durum'] = 'referansta poligon yok'
	elif v is None:
		k['durum'] = 'oyunda mekânı yok'
	else:
		P = shapely.unary_union(polys)
		W, H = 2885, 3101
		pt = shapely.Point(v['x'] / 100 * W, v['y'] / 100 * H)
		k.update({'mekan': v['n'], 'icinde': bool(P.buffer(1).contains(pt)), 'merkeze_m': round(pt.distance(P.centroid) * 6, 1),
			'sinira_m': round(pt.distance(P) * 6, 1), 'alan_m2': round(P.area * 36)})
		k['durum'] = 'uyumlu' if k['icinde'] or k['sinira_m'] <= 30 else 'uzak'
	out['landmark'].append(k)
	print(k)
json.dump(out, open(os.path.join(proj.KOK, 'data/istanbul_gercek/qa/capraz_kontrol.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
