# v128 F1: Karakter fabrikası — data/karakterler.json tariflerinden iskeletli .glb üretir.
# Kullanım (proje kökünden): python3 tools/karakter_fabrikasi.py [ad ...]   (ad verilmezse hepsi)
# Çıktı: art/models/karakterler/<ad>.glb  (+ tools/karakter_onizleme.png önden/yandan görünüm)
# Yalnız standart kütüphane + numpy (+ önizleme için PIL).
# Model: düşük poligonlu yuvarlatılmış parçalar (elipsoit, konik silindir, kutu), vertex color ile boyalı, doku yok.
# Yüz -Z yönüne bakar (oyunun yaya kuralı), +Y yukarı, sağ el +X. Ayak tabanı y = 0.
# İskelet (dinlenme dönüşü birim, yalnız öteleme): hips > spine > chest > neck > head, chest > upperarm_L/R >
# forearm_L/R > hand_L/R, hips > thigh_L/R > shin_L/R > foot_L/R. Her köşe tek kemiğe bağlı (rigid skin).
# Kemik X ekseninde + dönüş = uzuv öne (−Z) salınır; Z ekseninde + dönüş = sağ kol dışa (world3d/karakter3d.gd).
import json, math, os, struct, sys
import numpy as np

KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
CIKTI = os.path.join(KOK, 'art', 'models', 'karakterler')

BONES = [  # ad, ebeveyn, dinlenme konumu (1.75 m boy, 1.0 en; ölçeklenir)
	('hips', None, (0.0, 0.95, 0.0)),
	('spine', 'hips', (0.0, 1.08, 0.0)),
	('chest', 'spine', (0.0, 1.26, 0.0)),
	('neck', 'chest', (0.0, 1.47, 0.0)),
	('head', 'neck', (0.0, 1.56, 0.0)),
	('upperarm_L', 'chest', (-0.19, 1.41, 0.0)),
	('forearm_L', 'upperarm_L', (-0.21, 1.12, 0.0)),
	('hand_L', 'forearm_L', (-0.22, 0.87, 0.0)),
	('upperarm_R', 'chest', (0.19, 1.41, 0.0)),
	('forearm_R', 'upperarm_R', (0.21, 1.12, 0.0)),
	('hand_R', 'forearm_R', (0.22, 0.87, 0.0)),
	('thigh_L', 'hips', (-0.095, 0.92, 0.0)),
	('shin_L', 'thigh_L', (-0.1, 0.5, 0.0)),
	('foot_L', 'shin_L', (-0.1, 0.08, 0.0)),
	('thigh_R', 'hips', (0.095, 0.92, 0.0)),
	('shin_R', 'thigh_R', (0.1, 0.5, 0.0)),
	('foot_R', 'shin_R', (0.1, 0.08, 0.0)),
]
BI = {b[0]: i for i, b in enumerate(BONES)}


class Govde:
	def __init__(s):
		s.P, s.N, s.C, s.J, s.I = [], [], [], [], []

	def _add(s, pts, nrm, tris, col, bone):
		base = len(s.P)
		c = tuple(col) + (1.0,) if len(col) == 3 else tuple(col)
		for p, n in zip(pts, nrm):
			s.P.append(p); s.N.append(n); s.C.append(c); s.J.append(BI[bone])
		for t in tris:
			s.I.append((base + t[0], base + t[1], base + t[2]))

	def elipsoit(s, c, r, col, bone, nlat=6, nlon=10, ust=1.0, yuz_ac=False):
		# ust < 1: yalnız üst kısım (saç/başörtüsü kepi): enlem 0..ust*pi
		pts, nrm, tris, dirs = [], [], [], []
		for i in range(nlat + 1):
			th = math.pi * ust * i / nlat
			for j in range(nlon):
				ph = 2 * math.pi * j / nlon
				d = (math.sin(th) * math.cos(ph), math.cos(th), math.sin(th) * math.sin(ph))
				pts.append((c[0] + r[0] * d[0], c[1] + r[1] * d[1], c[2] + r[2] * d[2]))
				dirs.append(d)
				n = np.array((d[0] / r[0], d[1] / r[1], d[2] / r[2])); n /= max(np.linalg.norm(n), 1e-6)
				nrm.append(tuple(n))
		for i in range(nlat):
			for j in range(nlon):
				a = i * nlon + j; b = i * nlon + (j + 1) % nlon
				cc = a + nlon; dd = b + nlon
				if yuz_ac:
					# başörtüsü: yüz açıklığı (önde, alın altında üçgen yok)
					m = [sum(dirs[q][k] for q in (a, b, cc, dd)) / 4 for k in range(3)]
					if m[2] < -0.3 and m[1] < 0.62 and abs(m[0]) < 0.72:
						continue
				tris.append((a, b, dd)); tris.append((a, dd, cc))
		s._add(pts, nrm, tris, col, bone)

	def boru(s, a, b, r0, r1, col, bone, seg=10, kapak=True, sx=1.0, sz=1.0):
		# a'dan b'ye konik silindir (r0 → r1); sx/sz: kesit elipsliği
		a = np.array(a, float); b = np.array(b, float)
		ax = b - a; L = np.linalg.norm(ax); ax /= L
		t = np.array((1.0, 0, 0)) if abs(ax[0]) < 0.9 else np.array((0, 0, 1.0))
		u = np.cross(ax, t); u /= np.linalg.norm(u); v = np.cross(ax, u)
		pts, nrm, tris = [], [], []
		for k, (q, r) in enumerate(((a, r0), (b, r1))):
			for j in range(seg):
				ph = 2 * math.pi * j / seg
				d = u * math.cos(ph) * sx + v * math.sin(ph) * sz
				pts.append(tuple(q + d * r))
				n = u * math.cos(ph) / sx + v * math.sin(ph) / sz; n /= np.linalg.norm(n)
				nrm.append(tuple(n))
		for j in range(seg):
			j2 = (j + 1) % seg
			tris.append((j, seg + j2, seg + j)); tris.append((j, j2, seg + j2))
		s._add(pts, nrm, tris, col, bone)
		if kapak:
			for q, r, sg in ((a, r0, -1), (b, r1, 1)):
				p2, n2, t2 = [tuple(q)], [tuple(ax * sg)], []
				for j in range(seg):
					ph = 2 * math.pi * j / seg
					p2.append(tuple(q + (u * math.cos(ph) * sx + v * math.sin(ph) * sz) * r)); n2.append(tuple(ax * sg))
				for j in range(seg):
					j2 = (j + 1) % seg
					t2.append((0, 1 + j, 1 + j2) if sg > 0 else (0, 1 + j2, 1 + j))
				s._add(p2, n2, t2, col, bone)

	def kutu(s, c, h, col, bone):
		c = np.array(c, float); h = np.array(h, float)
		for ax in range(3):
			for sg in (-1, 1):
				n = np.zeros(3); n[ax] = sg
				u = np.zeros(3); u[(ax + 1) % 3] = 1
				v = np.zeros(3); v[(ax + 2) % 3] = 1
				o = c + n * h[ax]
				uu = u * h[(ax + 1) % 3]; vv = v * h[(ax + 2) % 3]
				pts = [tuple(o - uu - vv), tuple(o + uu - vv), tuple(o + uu + vv), tuple(o - uu + vv)]
				tris = [(0, 1, 2), (0, 2, 3)] if sg > 0 else [(0, 2, 1), (0, 3, 2)]
				s._add(pts, [tuple(n)] * 4, tris, col, bone)


def karakter(t):
	H = float(t.get('boy', 1.75)); sy = H / 1.75
	W = float(t.get('en', 1.0)); K = float(t.get('kilo', 1.0)); BO = float(t.get('bas_oran', 1.0))
	if BO > 1.0:
		sy = H / (1.75 + 0.2 * (BO - 1.0))      # çocuk: baş büyük, gövde kısa
	def P(x, y, z=0.0):
		return (x * W, y * sy, z * W)
	ten = t['ten']; sac = t.get('sac', [0.1, 0.1, 0.1]); ust = t['ust']; ust2 = t.get('ust2', ust)
	alt = t['alt']; ayk = t.get('ayakkabi', [0.1, 0.1, 0.1]); tip = t.get('ust_tip', 'gomlek')
	kol = ust2 if tip in ('ceket', 'palto', 'mont', 'hirka') else ust
	g = Govde()
	# bacaklar
	for sd, L in ((-1, 'L'), (1, 'R')):
		x = 0.1 * sd
		g.boru(P(x * 0.95, 0.93), P(x, 0.52), 0.085 * W * (0.9 + 0.1 * K), 0.062 * W, alt, 'thigh_' + L)
		bc = ten if t.get('sort') else alt      # v216: şort — diz altı çıplak bacak
		if t.get('tayt'):
			bc = t['tayt']
		g.elipsoit(P(x, 0.51), (0.064 * W, 0.06 * sy, 0.066 * W), bc, 'shin_' + L, 4, 8)
		g.boru(P(x, 0.5), P(x, 0.1), 0.06 * W, 0.045 * W, bc, 'shin_' + L)
		g.kutu(P(x, 0.045, -0.04), (0.055 * W, 0.045 * sy, 0.13 * W), ayk, 'foot_' + L)
	# kalça + gövde
	g.elipsoit(P(0, 0.95), (0.19 * W * (0.9 + 0.1 * K), 0.12 * sy, 0.13 * W * K), alt, 'hips')
	g.elipsoit(P(0, 1.1, -0.01 * K), (0.18 * W * (0.85 + 0.15 * K), 0.15 * sy, 0.12 * W * (0.75 + 0.3 * K)), ust, 'spine')
	g.elipsoit(P(0, 1.3), (0.2 * W, 0.17 * sy, 0.12 * W), ust, 'chest')
	if tip in ('ceket', 'palto', 'mont', 'hirka', 'yelek'):
		# üst giysi kabuğu (önde açık görünsün diye gömlek şeridi ayrı)
		g.elipsoit(P(0, 1.29, 0.004), (0.215 * W, 0.18 * sy, 0.13 * W), ust2, 'chest')
		g.elipsoit(P(0, 1.1, -0.005 * K), (0.19 * W * (0.85 + 0.15 * K), 0.16 * sy, 0.128 * W * (0.75 + 0.3 * K)), ust2, 'spine')
		g.kutu(P(0, 1.22, -0.123 * (0.75 + 0.3 * K)), (0.035 * W, 0.17 * sy, 0.01), ust, 'chest')
		if tip in ('palto', 'hirka', 'mont'):
			boy_alt = {'palto': 0.48, 'hirka': 0.82, 'mont': 0.9}[tip]
			g.boru(P(0, 1.0), P(0, boy_alt), 0.2 * W * (0.9 + 0.1 * K), 0.23 * W * (0.9 + 0.1 * K), ust2, 'hips', 12, True, 1.0, 0.7 * K)
	if 'etek' in t:
		g.boru(P(0, 0.98), P(0, 0.28), 0.19 * W * (0.9 + 0.1 * K), 0.25 * W, t['etek'], 'hips', 12, True, 1.0, 0.72 * K)
	# kollar
	for sd, L in ((-1, 'L'), (1, 'R')):
		g.elipsoit(P(0.2 * sd, 1.4), (0.07 * W, 0.07 * sy, 0.07 * W), kol, 'upperarm_' + L, 4, 8)
		g.boru(P(0.205 * sd, 1.4), P(0.215 * sd, 1.13), 0.062 * W, 0.052 * W, kol, 'upperarm_' + L)
		g.elipsoit(P(0.213 * sd, 1.12), (0.052 * W, 0.05 * sy, 0.052 * W), kol, 'forearm_' + L, 4, 8)
		g.boru(P(0.215 * sd, 1.12), P(0.22 * sd, 0.9), 0.05 * W, 0.04 * W, kol, 'forearm_' + L)
		g.elipsoit(P(0.222 * sd, 0.83), (0.04 * W, 0.075 * sy, 0.05 * W), ten, 'hand_' + L, 4, 8)
	# boyun + baş (baş BO ile büyür, kendi merkezinde)
	g.boru(P(0, 1.45), P(0, 1.56), 0.05 * W, 0.048 * W, ten, 'neck')
	hc = np.array(P(0, 1.665)); hr = np.array((0.095, 0.115, 0.105)) * BO
	hc[1] = 1.56 * sy + hr[1] * 0.92
	g.elipsoit(tuple(hc), tuple(hr), ten, 'head', 7, 12)
	g.elipsoit((hc[0], hc[1] - 0.01 * BO, hc[2] - hr[2] * 0.95), (0.018 * BO, 0.03 * BO, 0.022 * BO), ten, 'head', 3, 6)   # burun
	goz = (0.05, 0.04, 0.04)
	for sd in (-1, 1):
		g.kutu((hc[0] + 0.036 * BO * sd, hc[1] + 0.02 * BO, hc[2] - hr[2] * 0.9), (0.012 * BO, 0.008 * BO, 0.012), goz, 'head')
		g.elipsoit((hc[0] + hr[0] * 0.97 * sd, hc[1], hc[2] + 0.005), (0.016, 0.03 * BO, 0.022), ten, 'head', 3, 6)      # kulak
	if t.get('biyik'):
		g.kutu((hc[0], hc[1] - 0.042 * BO, hc[2] - hr[2] * 0.86), (0.035 * BO, 0.009 * BO, 0.014), sac, 'head')
	if t.get('kirli_sakal'):
		# v163: üç günlük sakal — çene/yanak altında koyulaşmış ince kabuk (bıyığı örtmez)
		ks = [ten[i] * 0.55 + sac[i] * 0.45 for i in range(3)]
		g.elipsoit((hc[0], hc[1] - 0.06 * BO, hc[2] - hr[2] * 0.4), (hr[0] * 0.94, 0.045 * BO, hr[2] * 0.55), ks, 'head', 4, 8)
	if t.get('sakal'):
		g.elipsoit((hc[0], hc[1] - 0.07 * BO, hc[2] - hr[2] * 0.45), (hr[0] * 0.85, 0.05 * BO, hr[2] * 0.6), sac, 'head', 4, 8)
	st = t.get('sac_tip', 'kisa')
	bas = t.get('bas', 'yok')
	if bas == 'basortu':
		bc = t.get('bas_renk', [0.5, 0.2, 0.2]); dc = t.get('bas_desen', bc)
		g.elipsoit((hc[0], hc[1] + 0.012, hc[2] + 0.012), tuple(hr * np.array((1.12, 1.1, 1.1))), bc, 'head', 8, 14, 0.7, True)
		g.boru((hc[0], hc[1] - 0.075, hc[2] + 0.045), (hc[0], 1.38 * sy, 0.04 * W), hr[0] * 0.95, 0.2 * W, bc, 'neck', 12, True, 1.0, 0.62)
		for k in range(5):   # desen: küçük benekler
			a = -0.9 + 0.45 * k
			g.kutu((hc[0] + math.sin(a) * hr[0] * 1.13, hc[1] + 0.05 * BO, hc[2] + math.cos(a) * hr[2] * 1.1), (0.012, 0.012, 0.012), dc, 'head')
	else:
		if st == 'kisa':
			g.elipsoit((hc[0], hc[1] + 0.012, hc[2] + 0.01), tuple(hr * np.array((1.04, 1.02, 1.05))), sac, 'head', 5, 12, 0.48)
		elif st == 'dagnik':
			g.elipsoit((hc[0], hc[1] + 0.02, hc[2] + 0.008), tuple(hr * np.array((1.1, 1.06, 1.1))), sac, 'head', 5, 12, 0.5)
			for k in range(6):
				a = 2 * math.pi * k / 6
				g.elipsoit((hc[0] + math.cos(a) * hr[0] * 0.6, hc[1] + hr[1] * 0.95, hc[2] + math.sin(a) * hr[2] * 0.6), (0.035 * BO, 0.03 * BO, 0.035 * BO), sac, 'head', 3, 6)
		elif st == 'uzun':
			# v129: omuza inen saç (genç kadın): kep + ense arkasından inen yassı boru
			g.elipsoit((hc[0], hc[1] + 0.015, hc[2] + 0.012), tuple(hr * np.array((1.08, 1.05, 1.08))), sac, 'head', 5, 12, 0.55)
			g.boru((hc[0], hc[1] + 0.02, hc[2] + hr[2] * 0.45), (hc[0], hc[1] - 0.2 * BO, hc[2] + hr[2] * 0.7), hr[0] * 1.0, hr[0] * 0.9, sac, 'head', 10, True, 1.0, 0.55)
		elif st == 'kel':
			g.elipsoit((hc[0], hc[1] - 0.01, hc[2] + 0.02), tuple(hr * np.array((1.04, 0.6, 1.05))), sac, 'head', 4, 12, 0.3)
		if bas == 'bere':
			g.elipsoit((hc[0], hc[1] + 0.025, hc[2] + 0.005), tuple(hr * np.array((1.1, 1.05, 1.1))), t.get('bas_renk', [0.3, 0.3, 0.3]), 'head', 5, 12, 0.45)
		elif bas == 'kasket':
			kc = t.get('bas_renk', [0.3, 0.3, 0.3])
			g.elipsoit((hc[0], hc[1] + 0.04, hc[2] + 0.005), tuple(hr * np.array((1.12, 0.85, 1.14))), kc, 'head', 5, 12, 0.45)
			g.kutu((hc[0], hc[1] + 0.045, hc[2] - hr[2] * 1.12), (hr[0] * 0.9, 0.006, 0.045), kc, 'head')
			if t.get('arma'):   # v163: kasket önünde altın arma
				g.kutu((hc[0], hc[1] + 0.078, hc[2] - hr[2] * 1.07), (0.018 * BO, 0.016 * BO, 0.004), (0.85, 0.68, 0.22), 'head')
		elif bas == 'ters_kep':
			# v129: siperi arkada spor kep
			kc = t.get('bas_renk', [0.8, 0.2, 0.2])
			g.elipsoit((hc[0], hc[1] + 0.035, hc[2]), tuple(hr * np.array((1.08, 0.95, 1.08))), kc, 'head', 5, 12, 0.45)
			g.kutu((hc[0], hc[1] + 0.03, hc[2] + hr[2] * 1.15), (hr[0] * 0.75, 0.006, 0.05), kc, 'head')
		elif bas == 'gunes_sapkasi':
			kc = t.get('bas_renk', [0.92, 0.88, 0.72])
			g.boru((hc[0], hc[1] + 0.035, hc[2]), (hc[0], hc[1] + 0.045, hc[2]), hr[0] * 2.3, hr[0] * 2.3, kc, 'head', 14, True)
			g.elipsoit((hc[0], hc[1] + 0.05, hc[2]), tuple(hr * np.array((1.08, 0.75, 1.08))), kc, 'head', 5, 12, 0.5)
			g.boru((hc[0], hc[1] + 0.045, hc[2]), (hc[0], hc[1] + 0.07, hc[2]), hr[0] * 1.1, hr[0] * 1.08, t.get('bas_desen', (0.3, 0.2, 0.15)), 'head', 12, False)
		elif bas == 'baret':
			# v210: inşaat bareti — yarım küre kabuk, ortada sırt, çevrede dar siper
			kc = t.get('bas_renk', [0.98, 0.8, 0.1])
			g.elipsoit((hc[0], hc[1] + 0.045, hc[2]), tuple(hr * np.array((1.16, 1.0, 1.18))), kc, 'head', 5, 12, 0.5)
			g.boru((hc[0], hc[1] + 0.03, hc[2]), (hc[0], hc[1] + 0.04, hc[2]), hr[0] * 1.32, hr[0] * 1.3, kc, 'head', 14, True)
			g.kutu((hc[0], hc[1] + 0.045 + hr[1] * 0.98, hc[2]), (0.012, 0.012, hr[2] * 0.9), tuple(np.array(kc) * 0.85), 'head')
		elif bas == 'kapuson':
			kc = t.get('bas_renk', t.get('ust2', ust))
			g.elipsoit((hc[0], hc[1] + 0.01, hc[2] + 0.02), tuple(hr * np.array((1.2, 1.15, 1.18))), kc, 'head', 8, 14, 0.72, True)
			g.boru((hc[0], hc[1] - 0.06, hc[2] + 0.06), (hc[0], 1.4 * sy, 0.06 * W), hr[0] * 1.05, 0.17 * W, kc, 'neck', 12, True, 1.0, 0.6)
	# aksesuarlar (ellerde: dinlenme konumunda el ucu y≈0.79·sy)
	hy = 0.8 * sy
	for a in t.get('aksesuar', []):
		if a == 'kupa':
			g.boru((0.222 * W, hy - 0.03, -0.06), (0.222 * W, hy + 0.07, -0.06), 0.04, 0.045, (0.92, 0.9, 0.85), 'hand_R')
		elif a == 'mendil':
			for k in range(3):
				g.kutu((-0.222 * W, hy + 0.02, -0.07 - 0.035 * k), (0.012, 0.05, 0.045), (0.95, 0.95, 0.97) if k % 2 == 0 else (0.35, 0.6, 0.9), 'hand_L')
		elif a in ('poset', 'poset_sol'):
			sd = 1 if a == 'poset' else -1
			L = 'R' if sd > 0 else 'L'
			g.kutu((0.24 * W * sd, hy - 0.17, 0.0), (0.03, 0.15, 0.13), (0.92, 0.94, 0.95), 'hand_' + L)
			g.kutu((0.24 * W * sd, hy - 0.13, 0.0), (0.033, 0.03, 0.06), (0.3, 0.65, 0.3), 'hand_' + L)
		elif a == 'su_kasasi':
			g.kutu((0.0, 1.02 * sy, -0.24 * W), (0.17, 0.06, 0.12), (0.8, 0.2, 0.15), 'chest')
			for k in range(6):
				g.boru((-0.1 + 0.1 * (k % 3), 1.08 * sy, -0.2 * W - 0.08 * (k // 3)), (-0.1 + 0.1 * (k % 3), 1.25 * sy, -0.2 * W - 0.08 * (k // 3)), 0.032, 0.03, (0.6, 0.82, 0.98), 'chest', 6, True)
		elif a == 'simit_tablasi':
			ty = hc[1] + hr[1] + 0.03
			g.boru((0, ty, 0), (0, ty + 0.03, 0), 0.32, 0.34, (0.55, 0.38, 0.22), 'head', 16, True)
			for k in range(10):
				ang = 2 * math.pi * k / 10
				rr = 0.22 if k % 2 == 0 else 0.1
				g.elipsoit((math.cos(ang) * rr, ty + 0.06, math.sin(ang) * rr), (0.07, 0.025, 0.07), (0.72, 0.45, 0.2), 'head', 3, 8)
		elif a == 'cicek':
			g.boru((-0.24 * W, hy - 0.2, -0.02), (-0.24 * W, hy + 0.02, -0.02), 0.09, 0.11, (0.45, 0.47, 0.5), 'hand_L', 10, True)
			cols = [(0.85, 0.1, 0.15), (0.95, 0.85, 0.2), (0.95, 0.5, 0.65), (0.95, 0.95, 0.95), (0.85, 0.1, 0.15)]
			for k in range(5):
				ang = 2 * math.pi * k / 5
				g.elipsoit((-0.24 * W + math.cos(ang) * 0.05, hy + 0.12, -0.02 + math.sin(ang) * 0.05), (0.045, 0.035, 0.045), cols[k], 'hand_L', 3, 6)
		elif a == 'tespih':
			for k in range(8):
				g.elipsoit((0.222 * W + 0.03 * math.cos(k), hy - 0.05 - 0.018 * k, -0.02), (0.012, 0.012, 0.012), (0.55, 0.2, 0.15), 'hand_R', 2, 4)
		elif a == 'kamera':
			g.kutu((0.0, 1.2 * sy, -0.14 * W), (0.07, 0.045, 0.035), (0.12, 0.12, 0.13), 'chest')
			g.boru((0.0, 1.2 * sy, -0.17 * W), (0.0, 1.2 * sy, -0.22 * W), 0.03, 0.03, (0.08, 0.08, 0.09), 'chest', 8, True)
		elif a == 'canta':
			g.kutu((0.0, 1.22 * sy, 0.17 * W), (0.15, 0.18, 0.06), (0.2, 0.22, 0.28), 'chest')
		elif a == 'kulaklik':
			kc = (0.1, 0.1, 0.11)
			for sd in (-1, 1):
				g.elipsoit((hc[0] + hr[0] * 1.12 * sd, hc[1], hc[2] + 0.005), (0.025, 0.04 * BO, 0.04 * BO), kc, 'head', 3, 8)
			g.kutu((hc[0], hc[1] + hr[1] * 1.12, hc[2] + 0.005), (hr[0] * 1.05, 0.008, 0.014), kc, 'head')
		elif a == 'baston':
			g.boru((0.235 * W, hy + 0.04, -0.07), (0.25 * W, 0.0, -0.13), 0.013, 0.012, (0.35, 0.22, 0.12), 'hand_R', 6, True)
			g.boru((0.235 * W, hy + 0.04, -0.07), (0.235 * W, hy + 0.04, -0.01), 0.014, 0.014, (0.35, 0.22, 0.12), 'hand_R', 6, True)
		elif a == 'onluk':
			oc = t.get('onluk_renk', (0.93, 0.93, 0.9))
			on = -0.125 * W * (0.75 + 0.3 * K) - 0.012
			g.kutu((0.0, 1.12 * sy, on), (0.15 * W, 0.17 * sy, 0.008), oc, 'spine')
			g.kutu((0.0, 0.8 * sy, on - 0.02 * K), (0.17 * W, 0.17 * sy, 0.008), oc, 'hips')
			g.kutu((0.0, 0.97 * sy, 0.0), (0.2 * W * (0.9 + 0.1 * K), 0.012, 0.135 * W * K), oc, 'hips')
		elif a == 'telefon':
			g.kutu((0.215 * W, hy + 0.06, -0.06), (0.035, 0.065, 0.008), (0.06, 0.06, 0.07), 'hand_R')
		elif a == 'gozluk':
			for sd in (-1, 1):
				g.kutu((hc[0] + 0.036 * BO * sd, hc[1] + 0.02 * BO, hc[2] - hr[2] * 0.96), (0.026 * BO, 0.014 * BO, 0.006), (0.05, 0.05, 0.06), 'head')
		elif a == 'kemer':
			# v163: siyah kemer + gümüş toka + iki yanda arkaya yakın kılıf
			kr = 0.182 * W * (0.9 + 0.1 * K); kz = 0.13 * K / (0.19 * (0.9 + 0.1 * K))
			g.boru(P(0, 1.025), P(0, 0.985), kr, kr, (0.04, 0.04, 0.045), 'hips', 14, True, 1.0, kz)
			g.kutu((0, 1.005 * sy, -kr * kz - 0.004), (0.028 * W, 0.022 * sy, 0.006), (0.72, 0.72, 0.75), 'hips')
			for sd in (-1, 1):
				g.kutu((0.165 * W * sd, 0.97 * sy, 0.085 * W), (0.022 * W, 0.05 * sy, 0.035 * W), (0.05, 0.05, 0.055), 'hips')
		elif a == 'telsiz':
			g.kutu((-0.17 * W, 1.32 * sy, -0.11 * W), (0.025, 0.05, 0.015), (0.08, 0.08, 0.08), 'chest')
		# v191 D6 sokak tipleri
		elif a == 'semer':
			# hamal semeri: sırtta deri yastık + üstünde iplerle bağlı iki koli
			g.kutu((0.0, 1.2 * sy, 0.17 * W), (0.17 * W, 0.2 * sy, 0.05), (0.42, 0.28, 0.16), 'chest')
			g.kutu((0.0, 1.32 * sy, 0.32 * W), (0.22 * W, 0.16 * sy, 0.13), (0.72, 0.56, 0.36), 'chest')
			g.kutu((0.0, 1.6 * sy, 0.3 * W), (0.19 * W, 0.13 * sy, 0.12), (0.66, 0.5, 0.32), 'chest')
			g.kutu((0.0, 1.46 * sy, 0.32 * W), (0.225 * W, 0.008, 0.135), (0.85, 0.82, 0.7), 'chest')
		elif a == 'supurge':
			g.boru((0.222 * W, hy + 0.12, -0.08), (0.24 * W, 0.08, -0.32), 0.014, 0.014, (0.55, 0.42, 0.25), 'hand_R', 6, True)
			g.kutu((0.24 * W, 0.05, -0.34), (0.16, 0.05, 0.04), (0.2, 0.55, 0.3), 'hand_R')
		elif a == 'reflektor':
			for yy in (1.12, 1.26):
				g.kutu((0.0, yy * sy, -0.145 * W * (0.8 + 0.2 * K)), (0.15 * W, 0.016 * sy, 0.006), (0.92, 0.92, 0.5), 'chest' if yy > 1.2 else 'spine')
				g.kutu((0.0, yy * sy, 0.13 * W), (0.15 * W, 0.016 * sy, 0.006), (0.92, 0.92, 0.5), 'chest' if yy > 1.2 else 'spine')
		elif a == 'midye_tepsi':
			ty = hy + 0.08
			g.boru((0.0, ty, -0.3 * W), (0.0, ty + 0.02, -0.3 * W), 0.2, 0.21, (0.75, 0.75, 0.78), 'hand_R', 14, True)
			for k in range(9):
				ang = 2 * math.pi * k / 9
				g.elipsoit((math.cos(ang) * 0.13, ty + 0.035, -0.3 * W + math.sin(ang) * 0.13), (0.035, 0.015, 0.022), (0.08, 0.07, 0.1), 'hand_R', 2, 6)
			g.elipsoit((0.0, ty + 0.04, -0.3 * W), (0.03, 0.025, 0.03), (0.95, 0.88, 0.2), 'hand_R', 3, 6)
		elif a == 'gugum':
			# bozacı: sırtta bakır güğüm + elde çan kap
			g.boru((0.0, 1.05 * sy, 0.22 * W), (0.0, 1.45 * sy, 0.22 * W), 0.12, 0.09, (0.72, 0.4, 0.2), 'chest', 12, True)
			g.boru((0.0, 1.45 * sy, 0.22 * W), (0.0, 1.55 * sy, 0.22 * W), 0.05, 0.04, (0.6, 0.33, 0.16), 'chest', 10, True)
			g.boru((-0.222 * W, hy - 0.02, -0.04), (-0.222 * W, hy + 0.08, -0.04), 0.04, 0.05, (0.75, 0.42, 0.2), 'hand_L', 10, True)
		elif a == 'boya_sandigi':
			g.kutu((0.24 * W, hy - 0.14, -0.02), (0.07, 0.13, 0.16), (0.55, 0.3, 0.15), 'hand_R')
			g.kutu((0.24 * W, hy - 0.0, -0.02), (0.075, 0.02, 0.17), (0.8, 0.65, 0.25), 'hand_R')
			for k in range(3):
				g.boru((0.24 * W, hy + 0.02, -0.12 + 0.1 * k), (0.24 * W, hy + 0.09, -0.12 + 0.1 * k), 0.018, 0.018, (0.7, 0.55, 0.2), 'hand_R', 6, True)
		elif a == 'saz':
			g.elipsoit((0.05 * W, 1.12 * sy, -0.16 * W), (0.11, 0.15, 0.06), (0.55, 0.32, 0.15), 'chest', 4, 10)
			g.boru((0.05 * W, 1.12 * sy, -0.17 * W), (-0.3 * W, 1.48 * sy, -0.2 * W), 0.02, 0.016, (0.35, 0.2, 0.1), 'chest', 6, True)
		elif a == 'bayrak':
			g.boru((0.222 * W, hy - 0.05, -0.06), (0.24 * W, hy + 0.75, -0.06), 0.012, 0.01, (0.75, 0.75, 0.78), 'hand_R', 6, True)
			g.kutu((0.24 * W + 0.1, hy + 0.68, -0.06), (0.1, 0.07, 0.006), t.get('bayrak_renk', (0.95, 0.75, 0.1)), 'hand_R')
		# v203 D5 hizmet tipleri
		elif a == 'yaka_karti':
			# boyun ipi + göğüste beyaz kart (banka, okul, eczane personeli)
			kz = -0.125 * W - 0.008
			g.kutu((0.0, 1.43 * sy, kz + 0.01), (0.07 * W, 0.006, 0.006), t.get('ip_renk', (0.15, 0.3, 0.7)), 'chest')
			g.kutu((0.0, 1.26 * sy, kz), (0.035, 0.05, 0.004), (0.96, 0.96, 0.95), 'chest')
			g.kutu((0.0, 1.29 * sy, kz - 0.002), (0.035, 0.01, 0.003), t.get('ip_renk', (0.15, 0.3, 0.7)), 'chest')
		elif a == 'kravat':
			kz = -0.124 * W - 0.006
			g.kutu((0.0, 1.32 * sy, kz), (0.022, 0.14 * sy, 0.006), t.get('kravat_renk', (0.55, 0.1, 0.12)), 'chest')
			g.kutu((0.0, 1.45 * sy, kz + 0.004), (0.026, 0.02, 0.008), t.get('kravat_renk', (0.55, 0.1, 0.12)), 'chest')
		elif a == 'dosya':
			g.kutu((-0.25 * W, hy - 0.02, -0.04), (0.012, 0.15, 0.11), t.get('dosya_renk', (0.2, 0.45, 0.75)), 'hand_L')
		elif a == 'duduk':
			kz = -0.125 * W - 0.008
			for k in range(4):
				g.kutu((0.0, (1.44 - 0.04 * k) * sy, kz + 0.006), (0.05 * W * (1.0 - 0.2 * k), 0.004, 0.004), (0.85, 0.15, 0.12), 'chest')
			g.boru((0.0, 1.27 * sy, kz - 0.01), (0.0, 1.27 * sy, kz - 0.05), 0.012, 0.016, (0.8, 0.8, 0.82), 'chest', 6, True)
		elif a == 'anahtarlik':
			g.elipsoit((0.235 * W, hy - 0.06, -0.03), (0.02, 0.02, 0.006), (0.8, 0.7, 0.3), 'hand_R', 2, 6)
			for k in range(3):
				g.kutu((0.235 * W + 0.01 * (k - 1), hy - 0.1, -0.03), (0.004, 0.03, 0.002), (0.75, 0.75, 0.78), 'hand_R')
		elif a == 'muhur':
			g.boru((0.222 * W, hy - 0.04, -0.06), (0.222 * W, hy + 0.06, -0.06), 0.02, 0.03, (0.3, 0.18, 0.1), 'hand_R', 8, True)
			g.kutu((0.222 * W, hy - 0.05, -0.06), (0.04, 0.01, 0.04), (0.15, 0.15, 0.4), 'hand_R')
		elif a == 'kalkan_logo':
			# yelek sırtında ve göğsünde renkli şerit (servis hostesi, güvenlik)
			lc = t.get('logo_renk', (0.95, 0.8, 0.1))
			g.kutu((0.0, 1.3 * sy, 0.132 * W), (0.14 * W, 0.04 * sy, 0.006), lc, 'chest')
			g.kutu((0.1 * W, 1.34 * sy, -0.135 * W), (0.035, 0.02, 0.005), lc, 'chest')
		elif a == 'serit':
			# eşofman yan şeridi (kollar + bacaklar)
			sc = t.get('serit_renk', (0.95, 0.95, 0.95))
			for sd, L in ((-1, 'L'), (1, 'R')):
				g.kutu((0.27 * W * sd, 1.28 * sy, 0.0), (0.006, 0.12 * sy, 0.012), sc, 'upperarm_' + L)
				g.kutu((0.173 * W * sd, 0.72 * sy, 0.0), (0.006, 0.18 * sy, 0.012), sc, 'thigh_' + L)
		# v216 D6 mahalle/şehirli tipleri
		elif a == 'kahve':
			# sol elde karton kahve bardağı (beyaz, kahverengi kılıf, siyah kapak)
			g.boru((-0.222 * W, hy - 0.04, -0.06), (-0.222 * W, hy + 0.1, -0.06), 0.032, 0.04, (0.96, 0.95, 0.92), 'hand_L', 8, True)
			g.boru((-0.222 * W, hy + 0.0, -0.06), (-0.222 * W, hy + 0.05, -0.06), 0.037, 0.04, (0.5, 0.32, 0.18), 'hand_L', 8, True)
			g.boru((-0.222 * W, hy + 0.1, -0.06), (-0.222 * W, hy + 0.115, -0.06), 0.042, 0.04, (0.08, 0.08, 0.08), 'hand_L', 8, True)
		elif a == 'laptop_canta':
			# omuzdan çapraz askılı ince laptop çantası (sol kalçada)
			cc = t.get('canta_renk', (0.12, 0.12, 0.14))
			g.kutu((-0.24 * W, 0.98 * sy, 0.0), (0.03, 0.15, 0.2), cc, 'hips')
			g.kutu((0.0, 1.3 * sy, -0.128 * W - 0.004), (0.012, 0.26 * sy, 0.004), cc, 'chest')
			g.kutu((0.0, 1.3 * sy, 0.128 * W + 0.004), (0.012, 0.26 * sy, 0.004), cc, 'chest')
		elif a == 'bel_cantasi':
			g.kutu((0.0, 0.98 * sy, -0.14 * W * K), (0.09, 0.04, 0.035), t.get('canta_renk', (0.1, 0.1, 0.12)), 'hips')
		elif a == 'tote':
			g.kutu((0.25 * W, 1.05 * sy, 0.04), (0.02, 0.17, 0.15), t.get('canta_renk', (0.88, 0.84, 0.72)), 'chest')
		elif a == 'kurye_kutu':
			g.kutu((0.0, 1.3 * sy, 0.3 * W), (0.2, 0.2, 0.15), t.get('kutu_renk', (0.85, 0.15, 0.12)), 'chest')
			g.kutu((0.0, 1.3 * sy, 0.455 * W), (0.12, 0.08, 0.004), (0.95, 0.95, 0.92), 'chest')
	return g, sy


def _pad(b):
	return b + b'\x00' * ((4 - len(b) % 4) % 4)


def glb_yaz(g, sy, yol):
	P = np.array(g.P, np.float32); N = np.array(g.N, np.float32); C = np.array(g.C, np.float32)
	J = np.zeros((len(g.J), 4), np.uint16); J[:, 0] = g.J
	Wt = np.zeros((len(g.J), 4), np.float32); Wt[:, 0] = 1.0
	I = np.array(g.I, np.uint16 if len(g.P) < 65535 else np.uint32).reshape(-1)
	glob = {}
	for ad, eb, pos in BONES:
		glob[ad] = np.array((pos[0], pos[1] * sy, pos[2]), np.float32)
	ibm = []
	for ad, _, _ in BONES:
		m = np.eye(4, dtype=np.float32); m[:3, 3] = -glob[ad]
		ibm.append(m.T.reshape(-1))      # sütun öncelikli
	ibm = np.concatenate(ibm).astype(np.float32)
	parcalar = [P.tobytes(), N.tobytes(), C.tobytes(), J.tobytes(), Wt.tobytes(), I.tobytes(), ibm.tobytes()]
	views, buf, off = [], b'', 0
	for k, p in enumerate(parcalar):
		v = {'buffer': 0, 'byteOffset': off, 'byteLength': len(p)}
		if k < 5:
			v['target'] = 34962
		elif k == 5:
			v['target'] = 34963
		views.append(v)
		buf += _pad(p); off = len(buf)
	n = len(P)
	acc = [
		{'bufferView': 0, 'componentType': 5126, 'count': n, 'type': 'VEC3', 'min': P.min(0).tolist(), 'max': P.max(0).tolist()},
		{'bufferView': 1, 'componentType': 5126, 'count': n, 'type': 'VEC3'},
		{'bufferView': 2, 'componentType': 5126, 'count': n, 'type': 'VEC4'},
		{'bufferView': 3, 'componentType': 5123, 'count': n, 'type': 'VEC4'},
		{'bufferView': 4, 'componentType': 5126, 'count': n, 'type': 'VEC4'},
		{'bufferView': 5, 'componentType': 5123 if I.dtype == np.uint16 else 5125, 'count': int(I.size), 'type': 'SCALAR'},
		{'bufferView': 6, 'componentType': 5126, 'count': len(BONES), 'type': 'MAT4'},
	]
	nodes = [{'name': 'Karakter', 'children': [1, 2 + len(BONES)]}, {'name': 'Armature', 'children': [2]}]
	for ad, eb, pos in BONES:
		loc = glob[ad] - (glob[eb] if eb else 0)
		nd = {'name': ad, 'translation': [float(x) for x in loc]}
		ch = [2 + i for i, b in enumerate(BONES) if b[1] == ad]
		if ch:
			nd['children'] = ch
		nodes.append(nd)
	nodes.append({'name': 'Govde', 'mesh': 0, 'skin': 0})
	gl = {
		'asset': {'version': '2.0', 'generator': 'Zabita karakter_fabrikasi.py'},
		'scene': 0, 'scenes': [{'name': 'Karakter', 'nodes': [0]}],
		'nodes': nodes,
		'meshes': [{'name': 'Govde', 'primitives': [{'attributes': {'POSITION': 0, 'NORMAL': 1, 'COLOR_0': 2, 'JOINTS_0': 3, 'WEIGHTS_0': 4},
			'indices': 5, 'material': 0}]}],
		'materials': [{'name': 'Boya', 'pbrMetallicRoughness': {'baseColorFactor': [1, 1, 1, 1], 'metallicFactor': 0.0, 'roughnessFactor': 0.9}}],
		'skins': [{'name': 'Iskelet', 'inverseBindMatrices': 6, 'joints': [2 + i for i in range(len(BONES))], 'skeleton': 2}],
		'accessors': acc, 'bufferViews': views, 'buffers': [{'byteLength': len(buf)}],
	}
	js = json.dumps(gl, separators=(',', ':')).encode()
	js += b' ' * ((4 - len(js) % 4) % 4)
	tot = 12 + 8 + len(js) + 8 + len(buf)
	with open(yol, 'wb') as f:
		f.write(struct.pack('<III', 0x46546C67, 2, tot))
		f.write(struct.pack('<II', len(js), 0x4E4F534A)); f.write(js)
		f.write(struct.pack('<II', len(buf), 0x004E4942)); f.write(buf)
	return n, int(I.size) // 3


def onizleme(govdeler, yol):
	from PIL import Image, ImageDraw
	S = 160; img = Image.new('RGB', (S * len(govdeler), S * 2 + 20), (205, 208, 212)); d = ImageDraw.Draw(img)
	for k, (ad, g) in enumerate(govdeler):
		P = np.array(g.P); C = np.array(g.C); N = np.array(g.N)
		for row, (ax, sg) in enumerate(((0, 1), (2, 1))):      # önden (x,y), yandan (z,y)
			tris = sorted(g.I, key=lambda t: -(P[list(t), 2 - ax].mean()) * (1 if ax == 0 else -1))
			for t in tris:
				q = P[list(t)]
				pts = [(k * S + S / 2 + p[ax] * 75 * (1 if ax == 0 else -1), row * S + S - 8 - p[1] * 75) for p in q]
				light = 0.55 + 0.45 * max(0.0, float(N[t[0]] @ np.array((0.3, 0.6, -0.75))))
				c = tuple(int(min(255, x * 255 * light)) for x in C[t[0]][:3])
				d.polygon(pts, fill=c)
		d.text((k * S + 4, S * 2 + 4), ad, fill=(20, 20, 20))
	img.save(yol)


def main():
	js = json.load(open(os.path.join(KOK, 'data', 'karakterler.json')))
	tar = dict(js['karakterler'])
	# v129 F1b: yaya tarifleri — taban + "varyant" listesi (renk/saç/aksesuar üzerine yazar) → yaya_<ad>_<n>
	for ad, t in js.get('yayalar', {}).items():
		if not isinstance(t, dict):
			continue
		taban = {k: v for k, v in t.items() if k != 'varyant'}
		for n, ov in enumerate(t.get('varyant', [{}])):
			r = dict(taban); r.update(ov)
			tar['yaya_%s_%d' % (ad, n + 1)] = r
	adlar = [a for a in sys.argv[1:] if not a.startswith('-')] or list(tar)
	os.makedirs(CIKTI, exist_ok=True)
	gs = []
	for ad in adlar:
		g, sy = karakter(tar[ad])
		yol = os.path.join(CIKTI, ad + '.glb')
		n, nt = glb_yaz(g, sy, yol)
		print('%-18s köşe %5d  üçgen %5d  %6.1f KB' % (ad, n, nt, os.path.getsize(yol) / 1024))
		gs.append((ad, g))
	if '--onizleme' in sys.argv:
		onizleme(gs, os.path.join(KOK, 'tools', 'karakter_onizleme.png'))


if __name__ == '__main__':
	main()
