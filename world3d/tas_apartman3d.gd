extends RefCounted
# v98 Ö3-3: Beyoğlu / Cihangir taş apartmanı (art/referans/cihangir + GOZLEM.md 3. madde).
#  - Orta aks balkonu: parselin giriş karosunda, cephenin ortasındaki (u = 3) pencere aksında her katta
#    0.9 m konsollu ferforje balkon; altında iki taş konsol (payanda) ve sarkan topuz.
#  - Diğer pencereler: Fransız balkon (sığ döşeme + korkuluk), en çok birinci katta.
#  - Pahlı köşe: 1. ve 2. katta köşeyi dolaşan dökme demir balkon kuşağı (iki cepheye 1.3 m taşar),
#    üst katlarda yalnız köşegen yüzde balkon; çatıda köşe kulesi başlığı (yükseltilmiş atika + korniş).
#  - Zemin: bodrum ışıklığı (dar koyu pencere + parmaklık).
# buildings3d._stone çağırır. KAPATMA: ENABLED = false → v31/v40 taş apartman (Fransız balkonlar, üçgen köşe balkonları).

const ENABLED: bool = true
const A_RAIL: float = 0.7
const NRM: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
const WRAP: float = 1.3          # köşe kuşağının yan cepheye taşması
const BAL_D: float = 0.9
const PC = preload("res://world3d/parcels3d.gd")


static func _railc(y1: float) -> Color:
	return Color(0.12, 0.0, fposmod(y1, 4.0) / 4.0, A_RAIL)


# Cephe balkonları. axis = bu karoda orta aks balkonu olsun mu (parselin giriş karosu).
static func floors(b, sd: SurfaceTool, s: int, gh: float, fh: float, n: int, ul: float, uh: float, cumba: bool, axis: bool, slab: Color) -> void:
	var pc = b._pc
	var cu_c: float = pc._cu(s)                   # köşe bu cephede mi (0 / 6, yoksa -1)
	for i in n:
		if cumba and i > 0:
			break
		var yb: float = gh + float(i) * fh
		var wb: float = yb + 0.18 * fh
		for kk in 3:
			var cu: float = 1.0 + 2.0 * float(kk)
			if cu - 0.55 < ul or cu + 0.55 > uh:
				continue
			if cu_c >= 0.0 and absf(cu - cu_c) < 3.6:
				continue                           # köşe kuşağının yanı
			if kk == 1 and axis and not cumba and (i == 0 or b.rng.randf() < 0.85):
				_axis_balcony(b, sd, s, yb, slab)
				continue
			var p: float = 0.55 if i == 0 else 0.25
			if b.rng.randf() > p:
				continue
			b._fb(sd, s, cu - 0.55, cu + 0.55, 0.0, 0.32, wb - 0.14, wb, slab, b._dk(slab, 0.85), true)
			b._rail(sd, s, cu - 0.5, cu + 0.5, 0.3, wb, wb + 0.85)


static func _axis_balcony(b, sd: SurfaceTool, s: int, yb: float, slab: Color) -> void:
	var u0: float = 2.0
	var u1: float = 4.0
	b._fb(sd, s, u0, u1, 0.0, BAL_D, yb - 0.06, yb + 0.12, slab, b._dk(slab, 0.85), true)
	b._fb(sd, s, u0 - 0.04, u1 + 0.04, BAL_D - 0.04, BAL_D + 0.04, yb - 0.1, yb - 0.04, b._dk(slab, 0.9), b._dk(slab, 0.75), true)
	b._rail(sd, s, u0 + 0.03, u1 - 0.03, BAL_D - 0.03, yb + 0.12, yb + 1.08)
	for u in [u0 + 0.12, u1 - 0.34]:
		_console(b, sd, s, u, 0.22, BAL_D - 0.1, yb - 0.06, slab)


# Taş konsol: duvardan aşağıda başlayıp balkon ucuna uzanan üçgen + altında topuz.
static func _console(b, sd: SurfaceTool, s: int, u: float, w: float, dd: float, y: float, col: Color) -> void:
	var ud: Vector3 = b._udir(s)
	var a0: Vector3 = b._p(s, u, 0.0, y - 0.65)
	var a1: Vector3 = b._p(s, u, 0.0, y)
	var a2: Vector3 = b._p(s, u, dd, y)
	var c0: Vector3 = b._p(s, u + w, 0.0, y - 0.65)
	var c1: Vector3 = b._p(s, u + w, 0.0, y)
	var c2: Vector3 = b._p(s, u + w, dd, y)
	var dk: Color = b._dk(col, 0.8)
	b._tri(sd, a0, a1, a2, -ud, dk)
	b._tri(sd, c0, c1, c2, ud, dk)
	b._q(sd, a0, a2, c2, c0, (NRM[s] * 0.65 + Vector3.DOWN * dd).normalized(), b._dk(col, 0.7))
	var m: Vector3 = b._p(s, u + w * 0.5, dd * 0.3, y - 0.5)
	b._box(sd, m.x - 0.06, m.z - 0.06, m.x + 0.06, m.z + 0.06, m.y - 0.14, m.y, dk, dk, true)


# Pahlı köşe balkonları (parcels3d.corner_balconies yerine). 1.-2. kat kuşak, üstte köşegen balkon, en üstte saçak.
static func corner(b, sd: SurfaceTool, gh: float, fh: float, n: int, slab: Color) -> void:
	var pc = b._pc
	if not pc.on:
		return
	var n1: Vector3 = NRM[pc.cs]
	var n2: Vector3 = NRM[pc.cz]
	var dn: Vector3 = pc._dn()
	for i in n:
		var yb: float = gh + float(i) * fh
		var wrap: bool = i < 2
		var d: float = 0.85 if wrap else 0.6
		var y0: float = yb - 0.06
		var y1: float = yb + 0.12
		pc.diag_band(sd, y0, y1, d, slab, b._dk(slab, 0.85), true)
		var pa: Vector3 = pc._pa(0.0)
		var pb: Vector3 = pc._pb(0.0)
		var ra: Vector3 = pa + n1 * (d - 0.03)
		var rb: Vector3 = pa + dn * (d - 0.03)
		var rc: Vector3 = pb + dn * (d - 0.03)
		var rd: Vector3 = pb + n2 * (d - 0.03)
		var top: float = y1 + 0.96
		if wrap:
			# iki yan cepheye taşan kısım: döşeme + ön korkuluk + uç korkuluk
			for s in [pc.cs, pc.cz]:
				var si: int = s
				var cu: float = pc._cu(si)
				var u0: float = PC.CHAMFER if cu == 0.0 else 6.0 - PC.CHAMFER - WRAP
				var u1: float = u0 + WRAP
				b._fb(sd, si, u0, u1, 0.0, d, y0, y1, slab, b._dk(slab, 0.85), true)
				b._q(sd, b._p(si, u0, d - 0.03, y1), b._p(si, u1, d - 0.03, y1), b._p(si, u1, d - 0.03, top), b._p(si, u0, d - 0.03, top), NRM[si], _railc(top))
				var ue: float = u1 if cu == 0.0 else u0
				b._q(sd, b._p(si, ue, 0.0, y1), b._p(si, ue, d - 0.03, y1), b._p(si, ue, d - 0.03, top), b._p(si, ue, 0.0, top), b._udir(si), _railc(top))
				var uc: float = u1 - 0.3 if cu == 0.0 else u0 + 0.08
				_console(b, sd, si, uc, 0.22, d - 0.1, y0, slab)
		else:
			# yalnız köşegen: yanlarda kapatan korkuluk
			b._q(sd, pa + Vector3(0, y1, 0), ra + Vector3(0, y1, 0), ra + Vector3(0, top, 0), pa + Vector3(0, top, 0), b._udir(pc.cs), _railc(top))
			b._q(sd, pb + Vector3(0, y1, 0), rd + Vector3(0, y1, 0), rd + Vector3(0, top, 0), pb + Vector3(0, top, 0), b._udir(pc.cz), _railc(top))
		var segs: Array = [[ra, rb, (n1 + dn).normalized()], [rb, rc, dn], [rc, rd, (n2 + dn).normalized()]]
		for sg in segs:
			var p0: Vector3 = sg[0]
			var p1: Vector3 = sg[1]
			b._q(sd, p0 + Vector3(0, y1, 0), p1 + Vector3(0, y1, 0), p1 + Vector3(0, top, 0), p0 + Vector3(0, top, 0), sg[2], _railc(top))
		# köşegen balkonun altında iki konsol
		var mid: Vector3 = (pa + pb) * 0.5
		var al: Vector3 = (pb - pa).normalized()
		for k in [-0.55, 0.35]:
			var q: Vector3 = mid + al * float(k)
			var qa: Vector3 = q + Vector3(0, y0 - 0.6, 0)
			var qb: Vector3 = q + Vector3(0, y0, 0)
			var qc: Vector3 = q + dn * (d - 0.12) + Vector3(0, y0, 0)
			var w: Vector3 = al * 0.2
			b._tri(sd, qa, qb, qc, -al, b._dk(slab, 0.8))
			b._tri(sd, qa + w, qb + w, qc + w, al, b._dk(slab, 0.8))
			b._q(sd, qa, qc, qc + w, qa + w, (dn * 0.65 + Vector3.DOWN * d).normalized(), b._dk(slab, 0.7))
	# en üstte köşegen saçak
	var yt: float = gh + float(n) * fh
	pc.diag_band(sd, yt, yt + 0.12, 0.6, slab, b._dk(slab, 0.85), true)


# Çatıda köşe kulesi başlığı: köşegen yüzde yükseltilmiş atika + üst korniş + arka yüz.
static func crown(b, st: SurfaceTool, h: float, light: Color) -> void:
	var pc = b._pc
	if not pc.on:
		return
	var dn: Vector3 = pc._dn()
	var pa: Vector3 = pc._pa(0.0)
	var pb: Vector3 = pc._pb(0.0)
	var y0: float = h - 0.42
	var y1: float = h + 1.25
	var col: Color = Color(light.r, light.g, light.b, 1.0)
	var back: Vector3 = -dn * 0.3
	b._q(st, pa + Vector3(0, y0, 0), pb + Vector3(0, y0, 0), pb + Vector3(0, y1, 0), pa + Vector3(0, y1, 0), dn, col)
	b._q(st, pa + back + Vector3(0, h - 0.3, 0), pb + back + Vector3(0, h - 0.3, 0), pb + back + Vector3(0, y1, 0), pa + back + Vector3(0, y1, 0), -dn, b._dk(col, 0.8))
	b._q(st, pa + Vector3(0, y1, 0), pb + Vector3(0, y1, 0), pb + back + Vector3(0, y1, 0), pa + back + Vector3(0, y1, 0), Vector3.UP, b._dk(col, 0.9))
	pc.diag_band(st, y1, y1 + 0.16, 0.22, col, b._dk(col, 0.85), true)
	# ortada oval madalyon / pencere izi
	var mid: Vector3 = (pa + pb) * 0.5 + dn * 0.03
	var al: Vector3 = (pb - pa).normalized()
	b._q(st, mid - al * 0.35 + Vector3(0, h - 0.1, 0), mid + al * 0.35 + Vector3(0, h - 0.1, 0), mid + al * 0.35 + Vector3(0, h + 0.85, 0), mid - al * 0.35 + Vector3(0, h + 0.85, 0), dn, Color(0.2, 0.24, 0.28))


# Bodrum ışıklığı: kaldırım hizasında dar koyu pencere + parmaklık.
static func lightwells(b, sd: SurfaceTool, s: int, ul: float, uh: float, entrance: bool) -> void:
	for u in [0.6, 4.6]:
		var u0: float = u
		if u0 < ul + 0.1 or u0 + 0.8 > uh - 0.1:
			continue
		if entrance and u0 < 2.5:
			continue
		if b.rng.randf() < 0.3:
			continue
		b._fq(sd, s, u0 - 0.06, u0 + 0.86, 0.02, 0.0, 0.45, Color(0.6, 0.58, 0.54))
		b._fq(sd, s, u0, u0 + 0.8, 0.03, 0.06, 0.4, Color(0.1, 0.11, 0.12))
		b._fq(sd, s, u0, u0 + 0.8, 0.05, 0.06, 0.4, _railc(0.4))
