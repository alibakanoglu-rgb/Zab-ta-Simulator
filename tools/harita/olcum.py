# v441 Kabul ölçütü 2: projeksiyonun ileri/geri hatası ve gerçek mesafe doğrulaması (çapa noktaları).
# Çapalar OSM nesneleri (Overture 2026-11-18.0 üzerinden kimlikleriyle). Sonuç: data/istanbul_gercek/qa/olcum.json
# Kullanım: python3 tools/harita/olcum.py
import os, sys, json, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import proj
from pyproj import Geod

G = Geod(ellps='WGS84')
I = proj.Izgara()
# ad: (enlem, boylam, osm kaynak)
CAPA = {
	'Kapalıçarşı (poligon iç noktası)': (41.0107, 28.9680, 'w303807317'),
	'Galata Kulesi': (41.025652, 28.974163, 'w32791932'),
	'Kız Kulesi': (41.021123, 29.004105, 'w23395349'),
	'Bâb-ı Hümâyûn': (41.008613, 28.981464, 'bina'),
	'Arz Odası': (41.012774, 28.984533, 'bina'),
	'Alman Çeşmesi': (41.007113, 28.976676, 'bina'),
	'Örme Dikilitaş': (41.00533, 28.974771, 'nokta'),
	'Kapsam KB köşesi': (41.112076, 28.912562, 'kapsam'),
	'Kapsam GD köşesi': (40.944535, 29.118652, 'kapsam'),
}
sonuc = {'proj': proj.PROJ, 'karo_m': proj.M, 'capa': {}, 'mesafe': {}}
en_kotu = 0.0
for ad, (la, lo, kay) in CAPA.items():
	x, y = I.karo(lo, la)
	lo2, la2 = I.lonlat(x, y)
	_, _, d = G.inv(lo, la, lo2, la2)
	# yerel ölçek ve grid yakınsaması (gerçek kuzeye açı)
	e, n = proj.metre(lo, la)
	e2, n2 = proj.metre(lo, la + 1e-4)
	yak = math.degrees(math.atan2(e2 - e, n2 - n))
	_, _, d_gercek = G.inv(lo, la, lo, la + 1e-4)
	olcek = math.hypot(e2 - e, n2 - n) / d_gercek
	en_kotu = max(en_kotu, d)
	sonuc['capa'][ad] = {'enlem': la, 'boylam': lo, 'kaynak': kay, 'karo': [round(x, 3), round(y, 3)],
		'ileri_geri_hata_m': float('%.2e' % d), 'olcek': round(olcek, 7), 'kuzey_aci_derece': round(yak, 4)}
# gerçek (jeodezik) mesafe ile oyun (karo) mesafesi
CIFT = [('Galata Kulesi', 'Kız Kulesi'), ('Bâb-ı Hümâyûn', 'Arz Odası'), ('Alman Çeşmesi', 'Örme Dikilitaş'), ('Kapsam KB köşesi', 'Kapsam GD köşesi')]
en_kotu_oran = 0.0
for a, b in CIFT:
	la1, lo1, _ = CAPA[a]
	la2, lo2, _ = CAPA[b]
	_, _, dg = G.inv(lo1, la1, lo2, la2)
	x1, y1 = I.karo(lo1, la1)
	x2, y2 = I.karo(lo2, la2)
	do = math.hypot(x2 - x1, y2 - y1) * proj.M
	en_kotu_oran = max(en_kotu_oran, abs(do / dg - 1))
	sonuc['mesafe'][a + ' – ' + b] = {'jeodezik_m': round(dg, 2), 'oyun_m': round(do, 2), 'fark_m': round(do - dg, 3), 'oran_hata': float('%.2e' % (do / dg - 1))}
sonuc['ozet'] = {'en_kotu_ileri_geri_m': float('%.2e' % en_kotu), 'en_kotu_mesafe_oran_hata': float('%.2e' % en_kotu_oran),
	'gecti': en_kotu < 0.01 and en_kotu_oran < 1e-4}
json.dump(sonuc, open(os.path.join(proj.KOK, 'data/istanbul_gercek/qa/olcum.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps(sonuc['ozet'], ensure_ascii=False))
for k, v in sonuc['mesafe'].items():
	print(k, v)
