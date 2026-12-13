extends RefCounted
# v96 Ö3-1: Balat eski evi (art/referans/balat + GOZLEM.md 1. madde).
#  - Doygun, hafif solmuş Balat paleti (terrakota, hardal, gök mavisi, çam yeşili, gri-mavi, turkuaz, somon).
#  - Koyu ahşap cumba: 1. kattan başlar, 0.8 m dışa çıkar, ya en üst kata kadar (üstünde küçük kiremit sundurma)
#    ya da 1-2 kat (üstünde ferforje korkuluklu balkon); altında oymalı ahşap payandalar, katlarda ahşap bant.
#  - Zemin kat elle çizilir: taş subasman, ahşap çift kanat kapı + camlı tepe penceresi, krem söveli iki pencere,
#    önünde göbekli (dışa bombeli) demir parmaklık; bazen pencerenin yerinde gri kepenkli küçük dükkân; kapı lambası.
#  - Üst katlarda krem kat silmeleri; tuğla baca daha sık.
#  - Apartman cumbalarına da payanda (buildings3d _apt).
# Cumbanın ön yüzü eski ev duvar türüyle (A_OLD) boyanır; pencereler ve gece ışıkları city.gdshader'dan gelir
# (1.5 m pencere modülü karo köşesine hizalı olduğu için cumba u = 1.5..4.5 tam iki pencere alır).
# KAPATMA: ENABLED = false → v31 eski ev (tam cephe çıkma, shader zemin katı, eski palet).

const ENABLED: bool = true

const PAL: Array = [Color(0.75, 0.34, 0.25), Color(0.89, 0.70, 0.25), Color(0.39, 0.58, 0.76),
	Color(0.45, 0.63, 0.39), Color(0.46, 0.54, 0.63), Color(0.39, 0.64, 0.60), Color(0.89, 0.58, 0.44)]
const CREAM: Color = Color(0.93, 0.90, 0.84)
const WOOD: Color = Color(0.48, 0.33, 0.20)
const WOOD_DK: Color = Color(0.33, 0.22, 0.13)
const GLASS: Color = Color(0.17, 0.22, 0.27)
const IRON: float = 0.12
const U0: float = 1.5            # cumba aralığı (pencere modülüne hizalı)
const U1: float = 4.5
const DEPTH: float = 0.8
const A_OLD: float = 0.15        # buildings3d.A_OLD
const A_RAIL: float = 0.7        # buildings3d.A_RAIL
const A_TILE: float = 0.8
const NRM: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
const KD = preload("res://world3d/kaide3d.gd")


static func wall_color(g: int, tx: int) -> Color:
	return PAL[(g + tx) % PAL.size()]


# Bu cephede cumba kaç kat sürer (0 = cumba yok). b.rng ile; karo başına aynı sonuç.
static func plan(b, n: int) -> int:
	if not ENABLED or n < 1:
		return 0
	if b.rng.randf() > 0.72:
		return 0
	if n == 1 or b.rng.randf() < 0.5:
		return n                                    # en üst kata kadar
	return 1 + b.rng.randi() % (n - 1)             # 1..n-1 kat, üstünde balkon


# Cumba gövdesi. od = evin üst kat çıkması (0 ya da 0.6), k = kat sayısı.
static func cumba(b, st: SurfaceTool, sd: SurfaceTool, s: int, gh: float, fh: float, n: int, _h: float, od: float, k: int, wall: Color) -> void:
	var d0: float = od
	var dd: float = od + DEPTH
	var y0: float = gh
	var y1: float = gh + float(k) * fh
	var painted: bool = b.rng.randf() < 0.28
	var body: Color = Color(wall.r, wall.g, wall.b).lerp(CREAM, 0.15) if painted else b._dk(WOOD, 0.9 + 0.2 * b.rng.randf())
	var side: Color = b._dk(body, 0.82)
	var ud: Vector3 = b._udir(s)
	# ön yüz (pencereli, A_OLD) + yan yüzler (düz ahşap) + alt yüz
	b._fq(st, s, U0, U1, dd, y0, y1, b._wa(body, A_OLD))
	b._q(st, b._p(s, U0, d0, y0), b._p(s, U0, dd, y0), b._p(s, U0, dd, y1), b._p(s, U0, d0, y1), -ud, b._wa(side, 1.0))
	b._q(st, b._p(s, U1, d0, y0), b._p(s, U1, dd, y0), b._p(s, U1, dd, y1), b._p(s, U1, d0, y1), ud, b._wa(side, 1.0))
	b._q(st, b._p(s, U0, d0, y0 - 0.01), b._p(s, U1, d0, y0 - 0.01), b._p(s, U1, dd, y0 - 0.01), b._p(s, U0, dd, y0 - 0.01), Vector3.DOWN, b._wa(WOOD_DK, 1.0))
	# alt pervaz bandı, kat bantları, köşe dikmeleri
	b._fb(sd, s, U0 - 0.08, U1 + 0.08, d0, dd + 0.08, y0 - 0.12, y0 + 0.1, WOOD_DK, WOOD_DK, true)
	for i in range(1, k):
		var yl: float = y0 + float(i) * fh
		b._fb(sd, s, U0 - 0.03, U1 + 0.03, d0, dd + 0.05, yl - 0.06, yl + 0.06, WOOD_DK, WOOD_DK, true)
	for u in [U0, U1 - 0.1]:
		var uf: float = u
		b._fb(sd, s, uf, uf + 0.1, dd - 0.02, dd + 0.04, y0, y1, WOOD_DK, WOOD_DK, false)
	# oymalı payandalar (üçgen konsol) + aralarında sarkan küçük topuz
	for u in [U0 + 0.1, U1 - 0.32]:
		_bracket(b, sd, s, u, 0.22, dd, y0)
	b._fb(sd, s, 2.92, 3.08, dd - 0.1, dd + 0.02, y0 - 0.32, y0, WOOD_DK, WOOD_DK, true)
	if k >= n:
		# en üst kata kadar: küçük kiremit sundurma (ana saçağın altından dışarı taşar)
		var tile: Color = b._wa(Color(0.66, 0.32, 0.23) * (0.9 + 0.15 * b.rng.randf()), A_TILE)
		var ta: Vector3 = b._p(s, U0 - 0.12, d0, y1 + 0.3)
		var tb: Vector3 = b._p(s, U1 + 0.12, d0, y1 + 0.3)
		var tc: Vector3 = b._p(s, U1 + 0.12, dd + 0.22, y1 - 0.02)
		var td: Vector3 = b._p(s, U0 - 0.12, dd + 0.22, y1 - 0.02)
		b._q(st, ta, tb, tc, td, (NRM[s] * 0.3 + Vector3.UP).normalized(), tile)
		b._fb(sd, s, U0 - 0.05, U1 + 0.05, d0, dd + 0.05, y1 - 0.14, y1, WOOD_DK, WOOD_DK, true)
	else:
		# cumbanın üstü balkon: döşeme + ferforje korkuluk (bir üst kat)
		b._fb(st, s, U0 - 0.08, U1 + 0.08, d0, dd + 0.08, y1, y1 + 0.14, b._dk(CREAM, 0.92), b._dk(CREAM, 0.8), true)
		b._rail(sd, s, U0 - 0.03, U1 + 0.03, dd + 0.04, y1 + 0.14, y1 + 1.05)
		if b.rng.randf() < 0.55:
			var pc: Color = Color(0.66, 0.34, 0.22)
			var lc: Color = Color(0.86, 0.2, 0.3) if b.rng.randf() < 0.5 else Color(0.28, 0.52, 0.22)
			for j in 2:
				var u: float = U0 + 0.4 + float(j) * 1.9 + b.rng.randf() * 0.3
				b._fb(sd, s, u - 0.15, u + 0.15, dd - 0.35, dd - 0.08, y1 + 0.14, y1 + 0.4, pc, b._dk(pc, 0.85), false)
				b._fb(sd, s, u - 0.2, u + 0.2, dd - 0.38, dd - 0.05, y1 + 0.4, y1 + 0.66, lc, b._dk(lc, 0.8), false)


# Üçgen ahşap konsol: duvardan (y - 0.75) başlar, cumbanın dış ucuna (dd, y) uzanır.
static func _bracket(b, sd: SurfaceTool, s: int, u: float, w: float, dd: float, y: float) -> void:
	var ud: Vector3 = b._udir(s)
	var nrm: Vector3 = NRM[s]
	var a0: Vector3 = b._p(s, u, 0.0, y - 0.75)
	var a1: Vector3 = b._p(s, u, 0.0, y)
	var a2: Vector3 = b._p(s, u, dd, y)
	var c0: Vector3 = b._p(s, u + w, 0.0, y - 0.75)
	var c1: Vector3 = b._p(s, u + w, 0.0, y)
	var c2: Vector3 = b._p(s, u + w, dd, y)
	b._tri(sd, a0, a1, a2, -ud, WOOD)
	b._tri(sd, c0, c1, c2, ud, WOOD)
	b._q(sd, a0, a2, c2, c0, (nrm * 0.75 + Vector3.DOWN * dd).normalized(), WOOD_DK)
	# oyma: konsolun ortasında küçük sarkan topuz
	var m: Vector3 = b._p(s, u + w * 0.5, dd * 0.55, y - 0.36)
	b._box(sd, m.x - 0.05, m.z - 0.05, m.x + 0.05, m.z + 0.05, m.y - 0.16, m.y, WOOD_DK, WOOD_DK, true)


# Apartman cumbası için yalnız payandalar (u0..u1 aralığı, 0.9 m çıkma).
static func apt_brackets(b, sd: SurfaceTool, s: int, u0: float, u1: float, dd: float, y: float) -> void:
	if not ENABLED:
		return
	var col: Color = Color(0.78, 0.77, 0.74)
	for u in [u0 + 0.1, u1 - 0.3]:
		var uf: float = u
		b._q(sd, b._p(s, uf, 0.0, y - 0.6), b._p(s, uf, dd, y), b._p(s, uf + 0.2, dd, y), b._p(s, uf + 0.2, 0.0, y - 0.6), (NRM[s] * 0.6 + Vector3.DOWN * dd).normalized(), b._dk(col, 0.85))
		b._tri(sd, b._p(s, uf, 0.0, y - 0.6), b._p(s, uf, 0.0, y), b._p(s, uf, dd, y), -b._udir(s), col)
		b._tri(sd, b._p(s, uf + 0.2, 0.0, y - 0.6), b._p(s, uf + 0.2, 0.0, y), b._p(s, uf + 0.2, dd, y), b._udir(s), col)


# Zemin kat: düz sıva duvar (shader deseni yok), taş subasman, ahşap kapı, söveli iki pencere + göbekli parmaklık.
static func ground(b, st: SurfaceTool, sd: SurfaceTool, s: int, gh: float, wall: Color) -> void:
	var plain: Color = b._wa(Color(wall.r, wall.g, wall.b) * 0.97, 1.0)
	b._fq(st, s, 0.0, 6.0, 0.0, 0.0, gh, plain)
	var stone: Color = Color(0.62, 0.59, 0.54)
	b._fb(sd, s, 0.0, 6.0, 0.0, 0.06, 0.0, 0.45, stone, b._dk(stone, 0.85), false)
	# kapı: krem söve, iki kanat koyu ahşap, ortada kayıt, üstte camlı tepe penceresi
	var dc: Color = WOOD if b.rng.randf() < 0.6 else Color(0.27, 0.36, 0.30)
	KD.steps(b, sd, s, 2.3, 3.7)
	b._fq(sd, s, 2.28, 3.72, 0.03, 0.0, 2.82, CREAM)
	b._fq(sd, s, 2.4, 3.6, 0.05, 0.0, 2.25, dc)
	b._fq(sd, s, 2.97, 3.03, 0.06, 0.0, 2.25, b._dk(dc, 0.6))
	for j in 2:
		var pu: float = 2.52 + float(j) * 0.6
		b._fq(sd, s, pu, pu + 0.36, 0.06, 0.25, 0.95, b._dk(dc, 0.8))          # kanat tablası
		b._fq(sd, s, pu, pu + 0.36, 0.06, 1.15, 2.05, b._dk(dc, 0.8))
	b._fq(sd, s, 2.42, 3.58, 0.05, 2.32, 2.72, GLASS)
	b._fq(sd, s, 2.98, 3.02, 0.06, 2.32, 2.72, CREAM)
	if b.rng.randf() < 0.5:
		b._fb(sd, s, 2.95, 3.05, 0.0, 0.16, 2.9, 3.02, Color(1.0, 0.9, 0.6, 0.9), Color(1.0, 0.9, 0.6, 0.9), true)   # kapı lambası
	var shop: int = b.rng.randi() % 4                 # 0: sol pencere yerine kepenkli dükkân
	for j in 2:
		var wu: float = 0.7 if j == 0 else 4.3
		if shop == 0 and j == 0:
			# küçük dükkân: gri oluklu kepenk + üstünde kepenk kutusu
			var kc: Color = Color(0.52, 0.53, 0.55)
			b._fq(sd, s, 0.3, 2.0, 0.04, 0.0, 2.35, kc)
			for r in 6:
				var ry: float = 0.25 + float(r) * 0.36
				b._fq(sd, s, 0.3, 2.0, 0.05, ry, ry + 0.04, b._dk(kc, 0.78))
			b._fb(sd, s, 0.25, 2.05, 0.0, 0.2, 2.35, 2.6, b._dk(kc, 0.9), b._dk(kc, 0.75), true)
			continue
		b._fq(sd, s, wu - 0.12, wu + 1.12, 0.02, 0.78, 2.52, CREAM)
		b._fq(sd, s, wu, wu + 1.0, 0.03, 0.9, 2.4, GLASS)
		b._fq(sd, s, wu + 0.48, wu + 0.52, 0.04, 0.9, 2.4, CREAM)
		b._fb(sd, s, wu - 0.15, wu + 1.15, 0.0, 0.12, 0.72, 0.8, CREAM, b._dk(CREAM, 0.85), true)
		_grille(b, sd, s, wu - 0.05, wu + 1.05, 0.82, 2.48)


# Göbekli parmaklık: alt yarısı dışa bombeli (eğik + düz + eğik üç yüz). Shader parmaklık aralarını deler.
static func _grille(b, sd: SurfaceTool, s: int, u0: float, u1: float, y0: float, y1: float) -> void:
	var col: Color = Color(IRON, 0.0, fposmod(y1, 4.0) / 4.0, A_RAIL)
	var nrm: Vector3 = NRM[s]
	var ya: float = y0 + 0.4
	var yb: float = y1 - 0.45
	var bulge: float = 0.28
	b._q(sd, b._p(s, u0, 0.04, y0), b._p(s, u1, 0.04, y0), b._p(s, u1, bulge, ya), b._p(s, u0, bulge, ya), (nrm + Vector3.DOWN).normalized(), col)
	b._fq(sd, s, u0, u1, bulge, ya, yb, col)
	b._q(sd, b._p(s, u0, bulge, yb), b._p(s, u1, bulge, yb), b._p(s, u1, 0.04, y1), b._p(s, u0, 0.04, y1), (nrm + Vector3.UP).normalized(), col)
	# yatay lamalar (kesintisiz demir: düz koyu şerit)
	var bar: Color = Color(0.13, 0.13, 0.14)
	for yy in [ya, yb]:
		var yf: float = yy
		b._fq(sd, s, u0, u1, bulge + 0.01, yf - 0.025, yf + 0.025, bar)


# Üst katlarda krem kat silmeleri (cumbanın arkasında kalanlar görünmez).
static func bands(b, sd: SurfaceTool, s: int, gh: float, fh: float, n: int, od: float) -> void:
	for i in range(1, n):
		var yl: float = gh + float(i) * fh
		b._fb(sd, s, 0.0, 6.0, od, od + 0.07, yl - 0.04, yl + 0.07, CREAM, b._dk(CREAM, 0.85), true)
