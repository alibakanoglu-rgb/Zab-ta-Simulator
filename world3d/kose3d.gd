extends RefCounted
# v104 Ö3b: Semt köşeleri ve kaldırım ağaçları (art/referans GOZLEM.md 5., 6., 7. maddelerden kalanlar).
#  - Kavisli köşe balkonu (Moda, Fenerbahçe, Bahariye, Kadıköy, Beşiktaş): pahlı köşeli apartmanlarda köşedeki
#    üçgen balkon yerine köşeyi DÖNEN çeyrek daire balkon; iki cephe balkonuna teğet bağlanır. Moda'da ince ferforje
#    ve beyaz döşeme altı, Beşiktaş'ta çoğu zaman dolu beyaz parapet, saksılar. semtler.json "kavisli_kose" (0..1).
#  - Üsküdar köşe cumbası: köşe karodaki ahşap evde (ahsap_ev3d) köşeyi 45° kesen, iki cepheye taşan ahşap cumba;
#    üç yüzünde beyaz çerçeveli pencere, altında oymalı payandalar.
#  - Çınar sırası (Moda, Bahariye, Fenerbahçe, biraz Kadıköy/Beşiktaş): kaldırımda ağaç çukuru, alacalı çınar gövdesi,
#    yola doğru taşan topak taç. Caddede sık, dar sokakta seyrek. semtler.json "cinar" (0..1).
#  - Mavi branda tezgâh (Beşiktaş, Kadıköy çarşı): boş kaldırım şeridinde manav tezgâhı, kasalar, mavi branda
#    sundurma + yarısı brandayla örtülü mal. semtler.json "branda" (0..1).
# Bağlantılar: buildings3d._apt (köşe balkonu), buildings3d._old (köşe cumbası), street_furniture3d.strip (ağaç, tezgâh).
# KAPATMA: ENABLED = false → v103 görünümü (üçgen köşe balkonu, köşe cumbası/ağaç/tezgâh yok).

const ENABLED: bool = true
const SEMT = preload("res://world3d/semt3d.gd")
const CB = preload("res://world3d/cumba3d.gd")
const CHAMFER: float = 2.1        # parcels3d.CHAMFER
const R: float = 2.35             # kavis merkezinin köşeden uzaklığı = CHAMFER + 0.25 (cephe balkonu buradan başlar)
const DEP: float = 0.95           # balkon derinliği (cepheden)
const SEG: int = 8                # çeyrek daire parça sayısı
const A_RAIL: float = 0.7
const WOOD_P: float = 0.7         # köşe karodaki ahşap evin köşe cumbalı olma olasılığı
const CL: float = 1.35            # köşe cumbasının cephe boyunca uzunluğu (cumba3d U0 = 1.5'e değmez)
const CD: float = 0.65            # köşe cumbası çıkması (üst kat çıkmasının önünden)
const CC: float = 0.8             # köşe pahı (cumbanın 45° yüzü)
const WALK_Y: float = 0.15
const T_ROAD: int = 5
const LEAF: Array = [Color(0.34, 0.48, 0.2), Color(0.4, 0.52, 0.22), Color(0.3, 0.44, 0.19), Color(0.45, 0.55, 0.26)]
const TARP: Color = Color(0.14, 0.34, 0.68)
const FRUIT: Array = [Color(0.92, 0.5, 0.1), Color(0.8, 0.12, 0.1), Color(0.35, 0.6, 0.18), Color(0.95, 0.8, 0.2), Color(0.5, 0.2, 0.35)]


static func _semt(ax: int, ay: int, key: String) -> float:
	var sm: Dictionary = SEMT.at(ax, ay)
	if sm.is_empty():
		return 0.0
	return float(sm.get(key, 0.0))


static func _c1(c: Color, f: float) -> Color:
	return Color(clampf(c.r * f, 0.0, 1.0), clampf(c.g * f, 0.0, 1.0), clampf(c.b * f, 0.0, 1.0), 1.0)


static func _railc(y1: float) -> Color:
	return Color(0.12, 0.0, fposmod(y1, 4.0) / 4.0, A_RAIL)


# ---------------------------------------------------------------- kavisli köşe balkonu
static func is_round(city, ax: int, ay: int) -> bool:
	if not ENABLED:
		return false
	var p: float = _semt(ax, ay, "kavisli_kose")
	return p > 0.0 and city._hash(ax * 11 + 5, ay * 7 + 29) < p


# (u, v): köşeden bina içine doğru iki eksen; u = 0 doğu/batı cephesi (pc.cs), v = 0 kuzey/güney cephesi (pc.cz).
static func _uv(pc, u: float, v: float, y: float) -> Vector3:
	var c: Vector3 = pc._pc(y)
	var ix: float = 1.0 if pc.cs == 0 else -1.0
	var iz: float = 1.0 if pc.cz == 2 else -1.0
	return Vector3(c.x + ix * u, y, c.z + iz * v)


static func _wn(pc, wu: float, wv: float) -> Vector3:
	var ix: float = 1.0 if pc.cs == 0 else -1.0
	var iz: float = 1.0 if pc.cz == 2 else -1.0
	return Vector3(ix * wu, 0.0, iz * wv).normalized()


# Merkezden (R, R) a açısıyla çıkan ışının pahlı bina kenarına uzaklığı.
static func _ri(a: float) -> float:
	var ca: float = cos(a)
	var sa: float = sin(a)
	var t: float = (2.0 * R - CHAMFER) / maxf(ca + sa, 0.001)
	if ca > 0.001:
		t = minf(t, R / ca)
	if sa > 0.001:
		t = minf(t, R / sa)
	return t


# v294 D-GRAFİK (c) kalan "köşe/yuvarlak balkonlar": kavisli köşe balkonlarının altında pahlı köşe duvarına temas gölgesi
#  (balkon_golge3d ile aynı yöntem: duvar rengi ve alfası, üst kenar koyu). Birinci kattan itibaren (zemin kat dükkân bandı
#  hariç) her döşemenin ve en üstteki örtü döşemesinin altında. Çağıran: buildings3d (_round dalı). KAPATMA: BG.KOSE_ON.
static func round_shadow(b, st: SurfaceTool, gh: float, fh: float, n: int, wall: Color, hh: float, k: float) -> void:
	var pc = b._pc
	if not pc.on:
		return
	var dk: Color = Color(wall.r * k, wall.g * k, wall.b * k, wall.a)
	for i in range(1, n + 1):
		var yb: float = gh + float(i) * fh
		var lo: Vector3 = Vector3(0, yb - hh, 0)
		var hi: Vector3 = Vector3(0, yb, 0)
		for kk in SEG:
			var a0: float = float(kk) / float(SEG) * PI * 0.5
			var a1: float = float(kk + 1) / float(SEG) * PI * 0.5
			var r0: float = _ri(a0)
			var r1: float = _ri(a1)
			var nr: Vector3 = _wn(pc, -cos((a0 + a1) * 0.5), -sin((a0 + a1) * 0.5))
			var i0: Vector3 = _uv(pc, R - cos(a0) * r0, R - sin(a0) * r0, 0.0) + nr * 0.012
			var i1: Vector3 = _uv(pc, R - cos(a1) * r1, R - sin(a1) * r1, 0.0) + nr * 0.012
			for e in [[i0 + lo, wall], [i1 + lo, wall], [i1 + hi, dk], [i0 + lo, wall], [i1 + hi, dk], [i0 + hi, dk]]:
				st.set_color(e[1])
				st.set_normal(nr)
				st.add_vertex(e[0])


static func round_balconies(b, sd: SurfaceTool, gh: float, fh: float, n: int, slab: Color, moda: bool) -> void:
	var pc = b._pc
	if not pc.on:
		return
	var ax: int = int(b._x0 / 6.0)
	var ay: int = int(b._z0 / 6.0)
	var solid: bool = (not moda) and b.city._hash(ax * 3 + 1, ay * 5 + 2) < 0.55
	var top_c: Color = Color(0.93, 0.92, 0.9) if moda else slab
	var under: Color = Color(0.95, 0.95, 0.93) if moda else b._dk(slab, 0.75)
	var edge: Color = b._dk(top_c, 0.9)
	var para: Color = Color(0.9, 0.89, 0.86)
	var ro: float = R + DEP
	for i in n + 1:
		var yb: float = gh + float(i) * fh
		var th: float = 0.15 if i < n else 0.12
		var y1: float = yb + th
		var top: float = y1 + 0.95
		for k in SEG:
			var a0: float = float(k) / float(SEG) * PI * 0.5
			var a1: float = float(k + 1) / float(SEG) * PI * 0.5
			var r0: float = _ri(a0)
			var r1: float = _ri(a1)
			var i0: Vector3 = _uv(pc, R - cos(a0) * r0, R - sin(a0) * r0, 0.0)
			var i1: Vector3 = _uv(pc, R - cos(a1) * r1, R - sin(a1) * r1, 0.0)
			var o0: Vector3 = _uv(pc, R - cos(a0) * ro, R - sin(a0) * ro, 0.0)
			var o1: Vector3 = _uv(pc, R - cos(a1) * ro, R - sin(a1) * ro, 0.0)
			var am: float = (a0 + a1) * 0.5
			var nr: Vector3 = _wn(pc, -cos(am), -sin(am))
			var up: Vector3 = Vector3(0, y1, 0)
			var dn: Vector3 = Vector3(0, yb, 0)
			b._q(sd, i0 + up, o0 + up, o1 + up, i1 + up, Vector3.UP, top_c)
			b._q(sd, i0 + dn, o0 + dn, o1 + dn, i1 + dn, Vector3.DOWN, under)
			b._q(sd, o0 + dn, o1 + dn, o1 + up, o0 + up, nr, edge)
			if i == n:
				continue
			var q0: Vector3 = _uv(pc, R - cos(a0) * (ro - 0.04), R - sin(a0) * (ro - 0.04), 0.0)
			var q1: Vector3 = _uv(pc, R - cos(a1) * (ro - 0.04), R - sin(a1) * (ro - 0.04), 0.0)
			if solid:
				# dolu beyaz parapet + üstte ince küpeşte
				b._q(sd, q0 + up, q1 + up, q1 + Vector3(0, top, 0), q0 + Vector3(0, top, 0), nr, para)
				b._q(sd, q0 + Vector3(0, top, 0), q1 + Vector3(0, top, 0), q1 - nr * 0.12 + Vector3(0, top, 0), q0 - nr * 0.12 + Vector3(0, top, 0), Vector3.UP, b._dk(para, 0.9))
			else:
				b._q(sd, q0 + up, q1 + up, q1 + Vector3(0, top, 0), q0 + Vector3(0, top, 0), nr, _railc(top))
		if i == n:
			break
		# iki uçta kapatan korkuluk (cephe balkonu yoksa açık kalmasın)
		var ends: Array = [[Vector2(0.0, R), Vector2(R - ro, R)], [Vector2(R, 0.0), Vector2(R, R - ro)]]
		for e in ends:
			var ea: Vector2 = e[0]
			var eb: Vector2 = e[1]
			var pa: Vector3 = _uv(pc, ea.x, ea.y, y1)
			var pb: Vector3 = _uv(pc, eb.x, eb.y, y1)
			var en: Vector3 = (pb - pa).cross(Vector3.UP).normalized()
			b._q(sd, pa, pb, pb + Vector3(0, 0.95, 0), pa + Vector3(0, 0.95, 0), en, para if solid else _railc(top))
		# saksılar (sabit karma; rng'ye dokunmaz)
		var hp: float = b.city._hash(ax * 13 + i * 7, ay * 3 + i)
		if hp < 0.6:
			var pot: Color = Color(0.66, 0.34, 0.22)
			var lf: Color = Color(0.86, 0.22, 0.3) if hp < 0.25 else Color(0.3, 0.55, 0.22)
			for j in 2:
				var aj: float = (0.3 + 0.4 * float(j)) * PI * 0.5
				var rr: float = ro - 0.3
				var p: Vector3 = _uv(pc, R - cos(aj) * rr, R - sin(aj) * rr, 0.0)
				b._box(sd, p.x - 0.14, p.z - 0.14, p.x + 0.14, p.z + 0.14, y1, y1 + 0.3, pot, b._dk(pot, 0.85), false)
				b._box(sd, p.x - 0.2, p.z - 0.2, p.x + 0.2, p.z + 0.2, y1 + 0.3, y1 + 0.58, lf, b._dk(lf, 0.8), false)


# ---------------------------------------------------------------- Üsküdar köşe cumbası
# street: buildings3d cephe dizisi; od: üst kat çıkması; h: duvar üstü (çatı başlangıcı).
static func wood_corner(b, st: SurfaceTool, sd: SurfaceTool, street: Array, gh: float, fh: float, n: int, h: float, od: float, wall: Color) -> void:
	if not ENABLED or n < 1:
		return
	var es: int = 0 if street[0] else (1 if street[1] else -1)
	var ns: int = 2 if street[2] else (3 if street[3] else -1)
	if es < 0 or ns < 0:
		return
	if b.city._hash(int(b._x0) + 7, int(b._z0) + 13) > WOOD_P:
		return
	var cx: float = b._x0 if es == 0 else b._x0 + 6.0
	var cz: float = b._z0 if ns == 2 else b._z0 + 6.0
	var ix: float = 1.0 if es == 0 else -1.0
	var iz: float = 1.0 if ns == 2 else -1.0
	var k: float = -(od + CD)
	var y0: float = gh
	var y1: float = h - 0.2
	var body: Color = Color(wall.r, wall.g, wall.b, 1.0)
	if wall.a > 0.14:                                  # sıvalı ev: cumba yine ahşap
		body = CB.WOOD
	body = _c1(body, 0.92)
	var dark: Color = _c1(CB.WOOD_DK, 1.0)
	# plan (u, v) noktaları, köşeden içeri
	var poly: Array = [Vector2(-od, CL), Vector2(k, CL), Vector2(k, k + CC), Vector2(k + CC, k), Vector2(CL, k), Vector2(CL, -od), Vector2(-od, -od)]
	var wp: Array = []
	for p in poly:
		var pv: Vector2 = p
		wp.append(Vector3(cx + ix * pv.x, 0.0, cz + iz * pv.y))
	# dış yüzler: 0 yan, 1 doğu/batı ön, 2 köşegen, 3 kuzey/güney ön, 4 yan
	for f in 5:
		var a: Vector3 = wp[f]
		var c: Vector3 = wp[f + 1]
		var nr: Vector3 = (c - a).cross(Vector3.UP).normalized()
		var mid: Vector3 = (a + c) * 0.5
		var cen: Vector3 = Vector3(cx + ix * 0.3, 0.0, cz + iz * 0.3)
		if nr.dot(mid - cen) < 0.0:
			nr = -nr
		var shade: float = 1.0 if f >= 1 and f <= 3 else 0.82
		b._q(st, a + Vector3(0, y0, 0), c + Vector3(0, y0, 0), c + Vector3(0, y1, 0), a + Vector3(0, y1, 0), nr, _c1(body, shade))
		if f < 1 or f > 3:
			continue
		# her katta beyaz çerçeveli pencere + kat bandı
		var ln: float = a.distance_to(c)
		var al: Vector3 = (c - a) / ln
		for i in n:
			var yb: float = gh + float(i) * fh
			var wy0: float = yb + 0.75
			var wy1: float = minf(yb + fh - 0.45, y1 - 0.15)
			var pad: float = 0.22 if ln > 1.4 else 0.16
			var fa: Vector3 = a + al * pad + nr * 0.015
			var fc: Vector3 = c - al * pad + nr * 0.015
			b._q(sd, fa + Vector3(0, wy0 - 0.07, 0), fc + Vector3(0, wy0 - 0.07, 0), fc + Vector3(0, wy1 + 0.07, 0), fa + Vector3(0, wy1 + 0.07, 0), nr, CB.CREAM)
			var ga: Vector3 = fa + al * 0.07 + nr * 0.01
			var gc: Vector3 = fc - al * 0.07 + nr * 0.01
			b._q(sd, ga + Vector3(0, wy0, 0), gc + Vector3(0, wy0, 0), gc + Vector3(0, wy1, 0), ga + Vector3(0, wy1, 0), nr, CB.GLASS)
			var gm: Vector3 = (ga + gc) * 0.5 + nr * 0.008
			b._q(sd, gm - al * 0.03 + Vector3(0, wy0, 0), gm + al * 0.03 + Vector3(0, wy0, 0), gm + al * 0.03 + Vector3(0, wy1, 0), gm - al * 0.03 + Vector3(0, wy1, 0), nr, CB.CREAM)
			var bm: Vector3 = nr * 0.05
			b._q(sd, a + bm + Vector3(0, yb - 0.06, 0), c + bm + Vector3(0, yb - 0.06, 0), c + bm + Vector3(0, yb + 0.06, 0), a + bm + Vector3(0, yb + 0.06, 0), nr, dark)
	# alt ve üst kapak (yelpaze, son nokta iç köşe)
	var pc0: Vector3 = wp[6]
	for f in 5:
		var a2: Vector3 = wp[f]
		var c2: Vector3 = wp[f + 1]
		b._tri(st, pc0 + Vector3(0, y0, 0), a2 + Vector3(0, y0, 0), c2 + Vector3(0, y0, 0), Vector3.DOWN, dark)
		b._tri(st, pc0 + Vector3(0, y1, 0), a2 + Vector3(0, y1, 0), c2 + Vector3(0, y1, 0), Vector3.UP, dark)
	# payandalar: köşegende büyük, iki yanda küçük (iç köşe = zemin kat köşesi)
	var g0: Vector3 = Vector3(cx, 0.0, cz)
	var dg: Vector3 = Vector3(cx + ix * (k + CC * 0.5), 0.0, cz + iz * (k + CC * 0.5))
	_brace(b, sd, g0, dg, y0, 1.0, dark)
	_brace(b, sd, Vector3(cx, 0.0, cz + iz * (CL - 0.25)), Vector3(cx + ix * k, 0.0, cz + iz * (CL - 0.25)), y0, 0.7, dark)
	_brace(b, sd, Vector3(cx + ix * (CL - 0.25), 0.0, cz), Vector3(cx + ix * (CL - 0.25), 0.0, cz + iz * k), y0, 0.7, dark)
	# alt pervaz
	for f in 5:
		var a3: Vector3 = wp[f]
		var c3: Vector3 = wp[f + 1]
		var n3: Vector3 = (c3 - a3).cross(Vector3.UP).normalized() * 0.04
		if n3.dot((a3 + c3) * 0.5 - Vector3(cx + ix * 0.3, 0.0, cz + iz * 0.3)) < 0.0:
			n3 = -n3
		b._q(sd, a3 + n3 + Vector3(0, y0 - 0.1, 0), c3 + n3 + Vector3(0, y0 - 0.1, 0), c3 + n3 + Vector3(0, y0 + 0.12, 0), a3 + n3 + Vector3(0, y0 + 0.12, 0), n3.normalized(), dark)


# Üçgen ahşap payanda: duvar dibinden (p, y - hgt) cumba altına (q, y).
static func _brace(b, sd: SurfaceTool, p: Vector3, q: Vector3, y: float, hgt: float, col: Color) -> void:
	var al: Vector3 = q - p
	al.y = 0.0
	if al.length() < 0.01:
		return
	var side: Vector3 = al.normalized().cross(Vector3.UP) * 0.09
	var a: Vector3 = p + Vector3(0, y - hgt, 0)
	var c: Vector3 = p + Vector3(0, y, 0)
	var e: Vector3 = q + Vector3(0, y, 0)
	b._tri(sd, a - side, c - side, e - side, -side.normalized(), col)
	b._tri(sd, a + side, c + side, e + side, side.normalized(), col)
	b._q(sd, a - side, e - side, e + side, a + side, (al.normalized() + Vector3.DOWN).normalized(), b._dk(col, 0.85))


# ---------------------------------------------------------------- kaldırım: çınar + branda tezgâh
# street_furniture3d.strip sonunda çağrılır. kind = şeridin ana eşyası ("" yok), u0 = eşyanın başladığı yer.
static func strip(sf, st: SurfaceTool, sd: SurfaceTool, tx: int, ty: int, t: int, kind: String, u0: float, lamp: bool) -> void:
	if not ENABLED:
		return
	var city = sf.city
	var pt: float = _semt(tx, ty, "cinar")
	if t != T_ROAD:
		pt *= 0.45
	var tree_u: float = -1.0
	if pt > 0.0 and kind != "durak" and city._hash(tx * 17 + sf._s * 5, ty * 13 + 3) < pt:
		if kind == "":
			tree_u = 1.5 if city._hash(tx + 3, ty * 7 + sf._s) < 0.5 else 4.5
		else:
			tree_u = 4.5 if u0 < 2.0 else 1.5
		_tree(sf, st, sd, tree_u)
	var pb: float = _semt(tx, ty, "branda")
	if kind == "" and pb > 0.0 and city._hash(tx * 5 + sf._s * 3, ty * 11 + 9) < pb:
		var su: float = 0.5 if tree_u < 0.0 or tree_u > 3.0 else 3.6
		if lamp and su > 2.0:
			return                                         # lamba u = 3'te; tezgâh sığmaz
		_stall(sf, sd, su)


# Bir topak: (c, u) düzleminde elips + yükseklik ry; köşe sarsıntısı paylaşılır (çatlak yok).
static func _blob(sf, st: SurfaceTool, cc: float, uc: float, yc: float, rc: float, ru: float, ry: float, col: Color, hs: int) -> void:
	var city = sf.city
	var segs: int = 7
	var lats: Array = [-PI * 0.5, -0.55, 0.35, 1.05, PI * 0.5]
	var pts: Array = []
	for j in lats.size():
		var row: Array = []
		var la: float = lats[j]
		for i in segs:
			var a: float = TAU * float(i) / float(segs) + float(hs % 5) * 0.4
			var jit: float = 1.0
			if j > 0 and j < lats.size() - 1:
				jit = 0.82 + 0.3 * city._hash(hs * 7 + i, j * 13 + hs)
			var cl: float = cos(la) * jit
			row.append(sf._v(cc + cos(a) * rc * cl, uc + sin(a) * ru * cl, yc + sin(la) * ry * (0.9 + 0.1 * jit)))
		pts.append(row)
	var ctr: Vector3 = sf._v(cc, uc, yc)
	for j in lats.size() - 1:
		var r0: Array = pts[j]
		var r1: Array = pts[j + 1]
		for i in segs:
			var i2: int = (i + 1) % segs
			var p00: Vector3 = r0[i]
			var p01: Vector3 = r0[i2]
			var p10: Vector3 = r1[i]
			var p11: Vector3 = r1[i2]
			var nr: Vector3 = ((p00 + p01 + p10 + p11) * 0.25 - ctr).normalized()
			var sh: float = 0.7 + 0.3 * (nr.y * 0.5 + 0.5) + 0.06 * city._hash(hs + i, j)
			city._quad(st, p00, p01, p11, p10, nr, _c1(col, sh))


static func _tree(sf, st: SurfaceTool, sd: SurfaceTool, u: float) -> void:
	var city = sf.city
	var rng: RandomNumberGenerator = sf.rng
	var c: float = 0.95
	# ağaç çukuru: koyu toprak + beton çerçeve
	var soil: Color = Color(0.24, 0.19, 0.14)
	var rim: Color = Color(0.56, 0.55, 0.52)
	sf._b(sd, c - 0.5, c + 0.5, u - 0.5, u + 0.5, WALK_Y, WALK_Y + 0.025, rim, rim)
	sf._b(sd, c - 0.42, c + 0.42, u - 0.42, u + 0.42, WALK_Y, WALK_Y + 0.035, soil, soil)
	sf._solid(c - 0.25, c + 0.25, u - 0.25, u + 0.25)
	# gövde: altıgen, yola doğru hafif eğik; alacalı (çınar kabuğu)
	var hb: float = 3.3 + rng.randf() * 0.9
	var lean: float = 0.25 + rng.randf() * 0.25
	var bark: Array = [Color(0.58, 0.56, 0.48), Color(0.78, 0.76, 0.64), Color(0.5, 0.5, 0.43), Color(0.7, 0.68, 0.55)]
	var bot: Vector3 = sf._v(c, u, WALK_Y)
	var topp: Vector3 = sf._v(c + lean, u, hb)
	var mid: Vector3 = sf._v(c + lean * 0.4, u, hb * 0.5)
	for seg in 2:
		var pa: Vector3 = bot if seg == 0 else mid
		var pb: Vector3 = mid if seg == 0 else topp
		var ra: float = 0.2 if seg == 0 else 0.16
		var rb: float = 0.16 if seg == 0 else 0.13
		for i in 6:
			var a0: float = TAU * float(i) / 6.0
			var a1: float = TAU * float(i + 1) / 6.0
			var d0: Vector3 = Vector3(cos(a0), 0, sin(a0))
			var d1: Vector3 = Vector3(cos(a1), 0, sin(a1))
			var bc: Color = bark[(i + seg * 3 + int(u)) % bark.size()]
			city._quad(st, pa + d0 * ra, pa + d1 * ra, pb + d1 * rb, pb + d0 * rb, ((d0 + d1) * 0.5).normalized(), _c1(bc, 1.0))
	# dallar: gövde tepesinden üç topağa
	var col: Color = LEAF[rng.randi() % LEAF.size()]
	var blobs: Array = [[2.35, u, hb + 2.0, 1.55, 2.0, 1.55], [1.95, u - 1.2, hb + 1.2, 1.15, 1.3, 1.1], [2.6, u + 1.15, hb + 2.9, 1.15, 1.35, 1.1]]
	var limb: Color = Color(0.55, 0.53, 0.45)
	for bl in blobs:
		var ba: Array = bl
		var to: Vector3 = sf._v(float(ba[0]) - 0.2, float(ba[1]), float(ba[2]) - 0.4)
		var dv: Vector3 = to - topp
		var sd2: Vector3 = dv.cross(Vector3.UP)
		if sd2.length() < 0.01:
			sd2 = Vector3.RIGHT
		sd2 = sd2.normalized() * 0.07
		var fw: Vector3 = dv.cross(sd2).normalized() * 0.07
		city._quad(sd, topp - sd2, to - sd2 * 0.6, to + sd2 * 0.6, topp + sd2, fw.normalized(), limb)
		city._quad(sd, topp - fw, to - fw * 0.6, to + fw * 0.6, topp + fw, sd2.normalized(), limb)
	var hsd: int = int(absf(topp.x) * 3.0 + absf(topp.z) * 7.0)
	for bi in blobs.size():
		var bb: Array = blobs[bi]
		var cv: Color = col.lerp(LEAF[(bi + hsd) % LEAF.size()], 0.35)
		_blob(sf, st, float(bb[0]), float(bb[1]), float(bb[2]), float(bb[3]), float(bb[4]), float(bb[5]), cv, hsd + bi * 31)


# Manav tezgâhı: masa + kasalar + mavi branda sundurma; malın yarısı brandayla örtülü. u0..u0+1.9 aralığı.
static func _stall(sf, sd: SurfaceTool, u0: float) -> void:
	var rng: RandomNumberGenerator = sf.rng
	var u1: float = u0 + 1.9
	var c0: float = 0.2
	var c1: float = 1.15
	var metal: Color = Color(0.3, 0.3, 0.32)
	var ply: Color = Color(0.62, 0.5, 0.34)
	for cu in [[c0 + 0.05, u0 + 0.05], [c1 - 0.1, u0 + 0.05], [c0 + 0.05, u1 - 0.1], [c1 - 0.1, u1 - 0.1]]:
		var ca: Array = cu
		var lc: float = float(ca[0])
		var lu: float = float(ca[1])
		sf._b(sd, lc, lc + 0.05, lu, lu + 0.05, WALK_Y, 0.85, metal, metal)
	sf._b(sd, c0, c1, u0, u1, 0.85, 0.9, ply, ply.darkened(0.2))
	sf._solid(c0, c1, u0, u1)
	# kasalar: açık yarıda renkli mal
	var crate: Color = Color(0.72, 0.6, 0.38)
	var half: float = u0 + 0.95
	for j in 2:
		var cu0: float = u0 + 0.08 + float(j) * 0.43
		var fc: Color = FRUIT[rng.randi() % FRUIT.size()]
		sf._b(sd, c1 - 0.55, c1 - 0.08, cu0, cu0 + 0.4, 0.9, 1.08, crate, crate.darkened(0.15))
		sf._b(sd, c1 - 0.52, c1 - 0.11, cu0 + 0.03, cu0 + 0.37, 1.08, 1.16, fc, fc.darkened(0.2))
		var fc2: Color = FRUIT[rng.randi() % FRUIT.size()]
		sf._b(sd, c0 + 0.08, c0 + 0.5, cu0, cu0 + 0.4, 0.9, 1.15, crate, crate.darkened(0.15))
		sf._b(sd, c0 + 0.11, c0 + 0.47, cu0 + 0.03, cu0 + 0.37, 1.15, 1.24, fc2, fc2.darkened(0.2))
	# örtülü yarı: branda kasaların üstünden kaldırıma doğru sarkar
	var tarp_dk: Color = TARP.darkened(0.25)
	sf._b(sd, c0 + 0.05, c1 - 0.05, half, u1 - 0.05, 0.9, 1.22, TARP, tarp_dk)
	var city = sf.city
	var out: Vector3 = sf._out()
	city._quad(sd, sf._v(c1 - 0.05, half, 1.22), sf._v(c1 - 0.05, u1 - 0.05, 1.22), sf._v(c1 + 0.08, u1 - 0.05, 0.55), sf._v(c1 + 0.08, half, 0.55), out, tarp_dk)
	# sundurma: 4 ince direk, binaya doğru yüksek, ortası sarkık mavi branda
	for pu in [u0, u1 - 0.04]:
		var pf: float = pu
		sf._b(sd, c0, c0 + 0.04, pf, pf + 0.04, WALK_Y, 2.25, metal, metal)
		sf._b(sd, c1 + 0.1, c1 + 0.14, pf, pf + 0.04, WALK_Y, 1.9, metal, metal)
	var ya: float = 2.25
	var yb: float = 1.9
	var cm: float = (c0 + c1 + 0.14) * 0.5
	var ym: float = (ya + yb) * 0.5 - 0.1
	var nrm: Vector3 = (Vector3.UP + out * 0.35).normalized()
	city._quad(sd, sf._v(c0 - 0.05, u0 - 0.1, ya), sf._v(c0 - 0.05, u1 + 0.1, ya), sf._v(cm, u1 + 0.1, ym), sf._v(cm, u0 - 0.1, ym), nrm, TARP)
	city._quad(sd, sf._v(cm, u0 - 0.1, ym), sf._v(cm, u1 + 0.1, ym), sf._v(c1 + 0.25, u1 + 0.1, yb), sf._v(c1 + 0.25, u0 - 0.1, yb), nrm, TARP.lightened(0.06))
	# ön sarkan etek + ip
	city._quad(sd, sf._v(c1 + 0.25, u0 - 0.1, yb), sf._v(c1 + 0.25, u1 + 0.1, yb), sf._v(c1 + 0.25, u1 + 0.1, yb - 0.28), sf._v(c1 + 0.25, u0 - 0.1, yb - 0.28), out, tarp_dk)
	sf._cable(sd, sf._v(c1 + 0.25, u0 - 0.1, yb - 0.05), sf._v(c1 + 0.14, u0, 0.3), 0.05)
	# kartondan fiyat tabelası
	var card: Color = Color(0.85, 0.75, 0.55)
	sf._b(sd, c1 - 0.3, c1 - 0.28, u0 + 0.3, u0 + 0.6, 1.16, 1.4, card, card)
