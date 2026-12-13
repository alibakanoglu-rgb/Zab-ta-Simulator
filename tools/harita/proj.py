# v441 Gerçek ölçekli İstanbul: TEK koordinat dönüşümü (Ali 13.12 "kapsamın tamamında tek, açıkça tanımlı dönüşüm").
# Saklama: WGS84 (EPSG:4326, boylam/enlem). Hesap: yerel Transvers Merkatör (WGS84 elipsoidi, k=1, merkez 41.03 K / 29.015 D).
# Kapsamın en uzak köşesinde ölçek hatası < 1e-5 (10 km'de 10 cm); grid kuzeyi ile gerçek kuzey arasındaki açı < 0.1°.
# Oyun karosu: x = (E - E0) / 6, y = (N0 - N) / 6  (1 karo = 6 m, x doğu, y güney; E0/N0 kapsamın sol-üst köşesi).
# Bütün araçlar bu modülü kullanır; derece ile mesafe/alan hesabı yapılmaz.
import json, os
from pyproj import Transformer

PROJ = '+proj=tmerc +lat_0=41.03 +lon_0=29.015 +k=1 +x_0=0 +y_0=0 +ellps=WGS84 +units=m +no_defs'
M = 6.0
_ileri = Transformer.from_crs('EPSG:4326', PROJ, always_xy=True)
_geri = Transformer.from_crs(PROJ, 'EPSG:4326', always_xy=True)
KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAPSAM = os.path.join(KOK, 'data', 'istanbul_gercek', 'kapsam.json')


def metre(lon, lat):
	"""WGS84 → yerel TM metre (E, N). Dizi de alır."""
	return _ileri.transform(lon, lat)


def wgs(e, n):
	return _geri.transform(e, n)


class Izgara:
	"""Kapsam köşesinden karo dönüşümü. kapsam.json yoksa Izgara(e0, n0, w, h) ile kurulur."""
	def __init__(s, e0=None, n0=None, w=None, h=None):
		if e0 is None:
			k = json.load(open(KAPSAM, encoding='utf-8'))
			e0, n0, w, h = k['e0'], k['n0'], k['w'], k['h']
		s.e0, s.n0, s.w, s.h = float(e0), float(n0), int(w), int(h)

	def karo(s, lon, lat):
		e, n = metre(lon, lat)
		return (e - s.e0) / M, (s.n0 - n) / M

	def karo_m(s, e, n):
		return (e - s.e0) / M, (s.n0 - n) / M

	def lonlat(s, x, y):
		return wgs(s.e0 + x * M, s.n0 - y * M)
