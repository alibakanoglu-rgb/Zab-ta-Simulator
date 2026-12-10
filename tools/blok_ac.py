#!/usr/bin/env python3
# v371 L2: koca bina bloklarının içini açar (çalışma anında uygulanır: world3d/buyuk_blok.gd).
# Bina karolarının (R=3) bağlı bileşenlerinden en derin noktası sokaktan >= DERIN karo olanlar için:
#  * bileşen kutusunda her ARALIK karoda bir yatay/dikey ara sokak: derin bölgeden geçen kesintisiz bina koşusu
#    sokak (R=1) olur → içeriye yürünebilir pasaj ağı (çarşı/han sokakları), uçları dış sokağa bağlanır;
#  * ara sokakların çevirdiği her hücrenin ortasında, sokaktan >= 2 karo içeride kalan 2x2 karo han avlusu (R=2).
# Çıktı: data/<bölge>/blok_ac.json {"sokak": [[x,y],...], "avlu": [[x,y],...]}. tiles.png değişmez.
import json, sys
import numpy as np
from PIL import Image
from scipy import ndimage

DERIN = 5
ARALIK = 6
bolge = sys.argv[1] if len(sys.argv) > 1 else 'yarimada'
T = np.array(Image.open('data/%s/tiles.png' % bolge).convert('RGB'))[:, :, 0].copy()
b = T == 3
lab, n = ndimage.label(b)
dist = ndimage.distance_transform_cdt(b, metric='chessboard')
sokak, avlu = set(), set()
for i, sl in enumerate(ndimage.find_objects(lab)):
	m = lab[sl] == i + 1
	if dist[sl][m].max() < DERIN:
		continue
	y0, x0 = sl[0].start, sl[1].start
	H, W = m.shape
	d = np.where(m, dist[sl], 0)
	derin = d >= 4
	def kos(cizgi_m, cizgi_derin):
		# cizgi boyunca derin karo içeren kesintisiz bina koşuları
		out, j = [], 0
		while j < len(cizgi_m):
			if not cizgi_m[j]:
				j += 1
				continue
			k = j
			while k < len(cizgi_m) and cizgi_m[k]:
				k += 1
			if cizgi_derin[j:k].any():
				out.append((j, k))
			j = k
		return out
	for yy in range(ARALIK // 2, H, ARALIK):
		for (a, c) in kos(m[yy], derin[yy]):
			for xx in range(a, c):
				sokak.add((x0 + xx, y0 + yy))
	for xx in range(ARALIK // 2, W, ARALIK):
		for (a, c) in kos(m[:, xx], derin[:, xx]):
			for yy in range(a, c):
				sokak.add((x0 + xx, y0 + yy))
	for yy in range(ARALIK // 2 + 3, H - 1, ARALIK):
		for xx in range(ARALIK // 2 + 3, W - 1, ARALIK):
			hucre = [(xx - 1, yy - 1), (xx, yy - 1), (xx - 1, yy), (xx, yy)]
			if all(m[q[1], q[0]] and d[q[1], q[0]] >= 3 for q in hucre):
				for q in hucre:
					avlu.add((x0 + q[0], y0 + q[1]))
avlu -= sokak
json.dump({'_not': 'v371 L2 tools/blok_ac.py çıktısı: koca bina bloklarında ara sokak ve han avlusu karoları (çalışma anında world3d/buyuk_blok.gd uygular).',
	'sokak': sorted(map(list, sokak)), 'avlu': sorted(map(list, avlu))}, open('data/%s/blok_ac.json' % bolge, 'w'), separators=(',', ':'))
T2 = T.copy()
for (x, y) in sokak:
	T2[y, x] = 1
for (x, y) in avlu:
	T2[y, x] = 2
b2 = T2 == 3
d2 = ndimage.distance_transform_cdt(b2, metric='chessboard')
print('%s: ara sokak %d karo, avlu %d karo; en derin bina %d -> %d karo' % (bolge, len(sokak), len(avlu), dist.max(), d2.max()))
