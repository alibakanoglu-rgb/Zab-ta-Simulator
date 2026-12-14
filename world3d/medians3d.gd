extends Node3D
# v36 H4b: Geniş caddelerde orta refüj + kaldırım köşe rampaları.
# Refüj, araçların izlediği yol çizgisinin (world/vehicles.gd paths, "yol") tam ortasına oturur: araçlar
# ±1.75 m şeritte gider (en geniş araç otobüs 2.55 m → refüje 7 cm pay kalır), yani içinden geçmez.
# Kavşakta, yaya geçidinde, başka hatla (tramvay, köprü) çakışan yerde, keskin dönemeçte ve araçların
# geri döndüğü hat uçlarında refüj kesilir. Refüjde siyah-sarı ya da granit bordür, çim, alt yarısı
# kireçlenmiş ağaçlar, çift kollu aydınlatma direkleri, şimşir çalıları.
# Rampa: kaldırım şeridi bittiği yerde 1.2 m eğimli iniş + sarı hissedilebilir (kabartmalı) yüzey;
# blok köşesinde kaldırım köşeyi döner, rampalar iki yöne iner. city3d._build_chunk çağırır (ramps).
# v41 H4c: refüj katı: her düz refüj parçası Game.set_solids("refuj") kapsülü olur; oyuncu yürürken ve
# sürerken refüjden (ve üstündeki ağaç/direkten) geçemez. Trafik ve yayalar etkilenmez (zaten geçmezler / geçitten geçerler).
# KAPATMA: ENABLED = false → refüj ve rampa yok (v35 görünümü). SOLID = false → refüj yalnız görsel (v40).

const TAC = preload("res://world3d/agac_tac.gd")   # v465 yuvarlak ağaç tacı
const AR = preload("res://world3d/agac_ruzgar3d.gd")       # v242 refüj ağacı tacı salınımı (AR.ENABLED)
const ENABLED: bool = true
const SOLID: bool = true              # v41: refüj oyuncuya engel
const PX: float = 8.0                 # 8 px = 1 m
const HALF_W: float = 0.4             # refüj yarı genişliği (m)
const CURB_H: float = 0.18
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const PIECE_PX: float = 8.0           # 1 m'lik parçalar (bordür boyası 1 m'de bir döner)
const CELL_M: float = 96.0
const MAIN_RANGE: float = 520.0
const DET_RANGE: float = 150.0
const CONFLICT_PX: float = 112.0      # 14 m içinde başka hat / yaya geçidi varsa kes
const SELF_PX: float = 320.0          # aynı hattın 40 m ötesi "başka hat" sayılır (kendini kesen yol)
const END_PX: float = 120.0           # hat uçlarında 15 m boş (araçlar orada geri döner)
const WIDE_PX: float = 40.0           # ortadan 5 m iki yana yol olmalı
const BEND_PX: float = 72.0           # keskin dönemeçte 9 m boş
const T_STREET: int = 1
const T_PLAZA: int = 2
const T_ROAD: int = 5
const T_BRIDGE: int = 7
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const WALK: Color = Color(0.66, 0.64, 0.60)
const TACTILE: Color = Color(0.90, 0.74, 0.16)
const GRASS: Color = Color(0.34, 0.42, 0.22)
const STRIPE_A: Color = Color(0.86, 0.72, 0.16)
const STRIPE_B: Color = Color(0.13, 0.13, 0.13)
const GRANITE: Color = Color(0.72, 0.71, 0.69)
const GRANITE_S: Color = Color(0.62, 0.61, 0.59)
const POLE: Color = Color(0.45, 0.47, 0.5)
const LAMP: Color = Color(1.0, 0.95, 0.8, 0.9)   # alfa 0.9 → shader "sokak lambası" (gece yanar)

var w3d                               # world3d.gd
var _key: String = ""
var _wait: float = -1.0
var _root: Node3D = null
var _caps: Array = []                 # v41: [a, b, r] piksel kapsülleri (Game.set_solids)
var _ca: Vector2 = Vector2.ZERO
var _cb: Vector2 = Vector2.ZERO
var _has: bool = false
static var lamps: Array = []          # v46 H8b: refüj direği tepe noktaları (Vector3, metre) → atmosphere3d ışık havuzu
static var lamp_heads: Array = []     # v268: çift kollu direğin iki lamba başı (Vector3, metre, y arazisiz) → ışık konisi + parıltı


func setup(w) -> void:
	w3d = w


func _process(delta: float) -> void:
	if not ENABLED or w3d == null or w3d.main == null or w3d.city == null:
		return
	var m = w3d.main
	if m.traffic == null:
		return
	var rev: int = 0
	if m.crossings != null:
		rev = int(m.crossings.revision)
	var paths: Array = m.traffic.paths
	var key: String = "%s|%d|%d" % [Game.region, rev, paths.size()]
	if key != _key:
		_key = key
		_wait = 0.5                       # bölge değişince yollar ve geçitler bir karede oturmayabilir
	if _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_rebuild()


# --- geometri yardımcıları ---
static func _q(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


# Yönlü kutu: c taban ortası, f ileri, r sağ (birim), hl/hw yarı boy/en.
static func _obox(st: SurfaceTool, c: Vector3, f: Vector3, r: Vector3, hl: float, hw: float, y0: float, y1: float, top: Color, side: Color) -> void:
	var a: Vector3 = c - f * hl - r * hw
	var b: Vector3 = c + f * hl - r * hw
	var d: Vector3 = c + f * hl + r * hw
	var e: Vector3 = c - f * hl + r * hw
	var up0: Vector3 = Vector3(0, y0, 0)
	var up1: Vector3 = Vector3(0, y1, 0)
	_q(st, a + up1, b + up1, d + up1, e + up1, Vector3.UP, top)
	_q(st, a + up0, b + up0, b + up1, a + up1, -r, side)
	_q(st, e + up0, d + up0, d + up1, e + up1, r, side)
	_q(st, a + up0, e + up0, e + up1, a + up1, -f, side)
	_q(st, b + up0, d + up0, d + up1, b + up1, f, side)


func _road(p: Vector2) -> bool:
	var t: int = Game.tile_type(p)
	return t == T_ROAD or t == T_BRIDGE


func _sharp(pts: PackedVector2Array, i: int) -> bool:
	if i <= 0 or i >= pts.size() - 1:
		return false
	var d0: Vector2 = (pts[i] - pts[i - 1]).normalized()
	var d1: Vector2 = (pts[i + 1] - pts[i]).normalized()
	return d0.dot(d1) < 0.87                  # ~30°'den keskin


func _conflict(grid: Dictionary, q: Vector2, pi: int, s: float) -> bool:
	var gx: int = int(floor(q.x / 128.0))
	var gy: int = int(floor(q.y / 128.0))
	var r2: float = CONFLICT_PX * CONFLICT_PX
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var gk: Vector2i = Vector2i(gx + dx, gy + dy)
			if not grid.has(gk):
				continue
			var arr: Array = grid[gk]
			for e in arr:
				var v: Vector4 = e
				if (v.x - q.x) * (v.x - q.x) + (v.y - q.y) * (v.y - q.y) > r2:
					continue
				if int(v.z) != pi or absf(v.w - s) > SELF_PX:
					return true
	return false


func _cell(sts: Dictionary, p: Vector3) -> Array:
	var k: Vector2i = Vector2i(int(floor(p.x / CELL_M)), int(floor(p.z / CELL_M)))
	if sts.has(k):
		return sts[k]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if AR.ENABLED:
		st.set_uv2(Vector2.ZERO)                     # v242: UV2 biçimi ilk köşeden önce (ağaç tacı işareti)
	var sd: SurfaceTool = SurfaceTool.new()
	sd.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair: Array = [st, sd, false]
	sts[k] = pair
	return pair


func _flush() -> void:
	if _has:
		_caps.append([_ca, _cb, HALF_W * PX])
	_has = false


func _rebuild() -> void:
	if _root != null:
		_root.queue_free()
		_root = null
	_caps = []
	_has = false
	lamps = []
	lamp_heads = []
	Game.set_solids("refuj", [])
	var mat = w3d.city.material
	if mat == null:
		return
	var paths: Array = w3d.main.traffic.paths
	# 1) tüm hatların ve yaya geçitlerinin örnek noktaları (4 m'de bir) → ızgara
	var grid: Dictionary = {}
	for pi in paths.size():
		var p: Dictionary = paths[pi]
		var pts: PackedVector2Array = p["pts"]
		var cum: PackedFloat32Array = p["cum"]
		for i in range(1, pts.size()):
			var seg: float = cum[i] - cum[i - 1]
			var nstep: int = maxi(1, int(seg / 32.0))
			for j in nstep + 1:
				var t: float = float(j) / float(nstep)
				var q: Vector2 = pts[i - 1].lerp(pts[i], t)
				_put(grid, Vector4(q.x, q.y, float(pi), cum[i - 1] + seg * t))
	if w3d.main.crossings != null:
		for c in w3d.main.crossings.crossings:
			var cc: Vector2 = c["c"]
			_put(grid, Vector4(cc.x, cc.y, -1.0, 0.0))
	# 2) "yol" hatları boyunca 1 m'lik refüj parçaları
	var sts: Dictionary = {}
	for pi in paths.size():
		var p: Dictionary = paths[pi]
		if String(p["kind"]) != "yol" or bool(p.get("mb", false)) or bool(p.get("tek", false)):   # v172: tek yönlü yolda refüj yok
			continue                                            # v80: D-100 koridorunun ortası metrobüs yolu (world/metrobus.gd)
		_path(sts, grid, pi, p)
	if SOLID:
		Game.set_solids("refuj", _caps)
	_caps = []
	if sts.is_empty():
		return
	_root = Node3D.new()
	add_child(_root)
	for k in sts:
		var pair: Array = sts[k]
		var st: SurfaceTool = pair[0]
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = mat
		mi.visibility_range_end = MAIN_RANGE
		mi.visibility_range_end_margin = 30.0
		TR.cull(mi)                                             # v56: shader yokuşa kaldırır
		_root.add_child(mi)
		if bool(pair[2]):
			var sd: SurfaceTool = pair[1]
			var dm: MeshInstance3D = MeshInstance3D.new()
			dm.mesh = sd.commit()
			dm.material_override = mat
			dm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			dm.visibility_range_end = DET_RANGE
			dm.visibility_range_end_margin = 20.0
			TR.cull(dm)
			_root.add_child(dm)


func _put(grid: Dictionary, v: Vector4) -> void:
	var gk: Vector2i = Vector2i(int(floor(v.x / 128.0)), int(floor(v.y / 128.0)))
	if not grid.has(gk):
		grid[gk] = []
	var arr: Array = grid[gk]
	arr.append(v)


func _path(sts: Dictionary, grid: Dictionary, pi: int, p: Dictionary) -> void:
	var pts: PackedVector2Array = p["pts"]
	var cum: PackedFloat32Array = p["cum"]
	var total: float = float(p["len"])
	var stripes: bool = pi % 3 != 2           # çoğu refüj siyah-sarı boyalı, kimi granit
	var prev_ok: bool = false
	var last_res: bool = false
	var piece: int = 0
	var run: int = 0
	var end_p: Vector3 = Vector3.ZERO
	var end_f: Vector3 = Vector3.FORWARD
	var end_r: Vector3 = Vector3.RIGHT
	for i in range(1, pts.size()):
		var a2: Vector2 = pts[i - 1]
		var b2: Vector2 = pts[i]
		var seg: float = cum[i] - cum[i - 1]
		if seg < PIECE_PX:
			continue
		var fwd2: Vector2 = (b2 - a2) / seg
		var right2: Vector2 = Vector2(-fwd2.y, fwd2.x)
		var f3: Vector3 = Vector3(fwd2.x, 0.0, fwd2.y)
		var r3: Vector3 = Vector3(right2.x, 0.0, right2.y)
		var sharp0: bool = _sharp(pts, i - 1)
		var sharp1: bool = _sharp(pts, i)
		var n: int = int(seg / PIECE_PX)
		for k in n:
			var s0: float = float(k) * PIECE_PX
			var s1: float = s0 + PIECE_PX
			var s: float = cum[i - 1] + s0 + PIECE_PX * 0.5
			var q: Vector2 = a2 + fwd2 * (s0 + PIECE_PX * 0.5)
			var ok: bool = s > END_PX and s < total - END_PX
			if ok and sharp0 and s0 < BEND_PX:
				ok = false
			if ok and sharp1 and seg - s1 < BEND_PX:
				ok = false
			if ok:
				if piece % 4 == 0 or not prev_ok:
					last_res = _road(q) and _road(q + right2 * WIDE_PX) and _road(q - right2 * WIDE_PX) and not _conflict(grid, q, pi, s)
				ok = last_res
			piece += 1
			var p0: Vector3 = Vector3((a2.x + fwd2.x * s0) / PX, 0.0, (a2.y + fwd2.y * s0) / PX)
			var p1: Vector3 = p0 + f3 * (PIECE_PX / PX)
			if not ok:
				_flush()
				if prev_ok:
					_cap(sts, end_p, end_f, end_r, stripes)
				prev_ok = false
				run = 0
				continue
			if not prev_ok:
				_cap(sts, p0, -f3, -r3, stripes)
			_piece(sts, p0, p1, f3, r3, stripes, piece, run)
			var q0: Vector2 = a2 + fwd2 * s0
			if not _has:
				_ca = q0
				_has = true
			_cb = q0 + fwd2 * PIECE_PX
			prev_ok = true
			run += 1
			end_p = p1
			end_f = f3
			end_r = r3
		_flush()                              # dönemeçte yeni kapsül
	_flush()
	if prev_ok:
		_cap(sts, end_p, end_f, end_r, stripes)


# Refüjün 1 m'lik parçası: bordür yanları (boyalı), bordür üstü, çim; arada ağaç / direk / çalı.
func _piece(sts: Dictionary, p0: Vector3, p1: Vector3, f: Vector3, r: Vector3, stripes: bool, idx: int, run: int) -> void:
	var pair: Array = _cell(sts, p0)
	var st: SurfaceTool = pair[0]
	var side: Color = GRANITE_S
	var ctop: Color = GRANITE
	if stripes:
		side = STRIPE_A if idx % 2 == 0 else STRIPE_B
		ctop = side
	var h: float = HALF_W
	var y: float = CURB_H
	var l0: Vector3 = p0 - r * h
	var l1: Vector3 = p1 - r * h
	var r0: Vector3 = p0 + r * h
	var r1: Vector3 = p1 + r * h
	var yv: Vector3 = Vector3(0, y, 0)
	_q(st, l0, l1, l1 + yv, l0 + yv, -r, side)
	_q(st, r0, r1, r1 + yv, r0 + yv, r, side)
	var cw: Vector3 = r * 0.14
	var yt: Vector3 = Vector3(0, y + 0.004, 0)
	_q(st, l0 + yt, l1 + yt, l1 + cw + yt, l0 + cw + yt, Vector3.UP, ctop)
	_q(st, r0 - cw + yt, r1 - cw + yt, r1 + yt, r0 + yt, Vector3.UP, ctop)
	var hs: float = 0.5 + 0.5 * sin(float(idx) * 0.37)
	_q(st, l0 + yv, l1 + yv, r1 + yv, r0 + yv, Vector3.UP, GRASS.lerp(Color(0.42, 0.38, 0.26), hs * 0.35))
	var c: Vector3 = (p0 + p1) * 0.5
	var slot: int = run % 36
	if slot == 6 or slot == 18:
		_tree(st, c, f, r, idx)
	elif slot == 30:
		_lamp(st, c, f, r)
	elif run % 2 == 0 and slot != 5 and slot != 7 and slot != 17 and slot != 19:
		var sd: SurfaceTool = pair[1]
		pair[2] = true
		var g: Color = Color(0.2, 0.36, 0.16).lerp(Color(0.28, 0.4, 0.18), hs)
		_obox(sd, c, f, r, 0.42, 0.28, y, y + 0.5 + 0.12 * hs, g, g.darkened(0.15))


func _cap(sts: Dictionary, p: Vector3, f: Vector3, r: Vector3, stripes: bool) -> void:
	var pair: Array = _cell(sts, p)
	var st: SurfaceTool = pair[0]
	var col: Color = STRIPE_A if stripes else GRANITE_S
	var a: Vector3 = p - r * HALF_W
	var b: Vector3 = p + r * HALF_W
	var yv: Vector3 = Vector3(0, CURB_H, 0)
	_q(st, a, b, b + yv, a + yv, f, col)


# Alt 1 m'si kireç badanalı genç çınar.
func _tree(st: SurfaceTool, c: Vector3, f: Vector3, r: Vector3, idx: int) -> void:
	var y: float = CURB_H
	var hv: float = 0.5 + 0.5 * sin(float(idx) * 1.7)
	_obox(st, c, f, r, 0.11, 0.11, y, y + 1.0, Color(0.93, 0.93, 0.9), Color(0.9, 0.9, 0.87))
	_obox(st, c, f, r, 0.09, 0.09, y + 1.0, 3.7, Color(0.38, 0.3, 0.2), Color(0.36, 0.27, 0.18))
	var leaf: Color = Color(0.2, 0.38, 0.15).lerp(Color(0.33, 0.46, 0.18), hv)
	var rr: float = 1.05 + 0.25 * hv
	if AR.ENABLED:
		st.set_uv2(Vector2(-9999.0, -4.0))         # v242: taç rüzgârda salınır + mevsim (agac_ruzgar3d)
	if TAC.ENABLED:
		# v465: yuvarlak düzensiz taç (agac_tac.gd)
		TAC.topak(st, Vector3(c.x, 4.55 + hv * 0.3, c.z), rr * 1.15, 1.3 + hv * 0.3, leaf, idx * 7 + 3)
		TAC.topak(st, Vector3(c.x, 0.0, c.z) + f * 0.25 + Vector3(0.0, 5.75 + hv * 0.7, 0.0), rr * 0.7, 0.75, leaf.lightened(0.06), idx * 11 + 1)
	else:
		_obox(st, c, f, r, rr, rr, 3.5, 5.3 + hv * 0.6, leaf, leaf.darkened(0.12))
		_obox(st, c + f * 0.2, f, r, rr * 0.65, rr * 0.65, 5.3 + hv * 0.6, 6.3 + hv * 0.8, leaf.lightened(0.06), leaf.darkened(0.08))
	if AR.ENABLED:
		st.set_uv2(Vector2.ZERO)


# Çift kollu refüj aydınlatma direği: kollar iki yöndeki şeritlerin üstüne uzanır.
func _lamp(st: SurfaceTool, c: Vector3, f: Vector3, r: Vector3) -> void:
	var y: float = CURB_H
	lamps.append(c + Vector3(0.0, 7.2, 0.0))
	_obox(st, c, f, r, 0.16, 0.16, y, y + 0.5, POLE.darkened(0.2), POLE.darkened(0.2))
	_obox(st, c, f, r, 0.07, 0.07, y + 0.5, 8.0, POLE, POLE)
	_obox(st, c, r, f, 2.3, 0.05, 7.78, 7.88, POLE, POLE)
	for sgn in [-1.0, 1.0]:
		var sv: float = sgn
		var hc: Vector3 = c + r * (2.15 * sv)
		lamp_heads.append(Vector3(hc.x, 7.55, hc.z))
		_obox(st, hc, r, f, 0.32, 0.16, 7.62, 7.8, POLE.darkened(0.1), POLE.darkened(0.1))
		_q(st, hc + (-r * 0.28 - f * 0.12) + Vector3(0, 7.6, 0), hc + (r * 0.28 - f * 0.12) + Vector3(0, 7.6, 0),
			hc + (r * 0.28 + f * 0.12) + Vector3(0, 7.6, 0), hc + (-r * 0.28 + f * 0.12) + Vector3(0, 7.6, 0), Vector3.DOWN, LAMP)


# --- kaldırım rampaları (city3d çağırır, ayrıntı mesh'ine) ---
# s = binanın olduğu kenar; (sx0, sz0)-(sx1, sz1) kaldırım şeridi.
static func ramps(city, sd: SurfaceTool, tx: int, ty: int, s: int, sx0: float, sz0: float, sx1: float, sz1: float) -> void:
	if not ENABLED:
		return
	var bv: Vector2i = NB[s]
	var along: Array = [Vector2i(0, -1), Vector2i(0, 1)] if s < 2 else [Vector2i(-1, 0), Vector2i(1, 0)]
	for e in along:
		var a: Vector2i = e
		var nx: int = tx + a.x
		var ny: int = ty + a.y
		var nt: int = city.t_at(nx, ny)
		if nt != T_STREET and nt != T_ROAD and nt != T_PLAZA:
			continue
		var mt: int = city.t_at(nx + bv.x, ny + bv.y)
		if city._is_build(mt):
			continue                                    # şerit komşu karoda sürüyor
		var corner: bool = mt == T_STREET or mt == T_ROAD
		var g: float = float(a.x + a.y)                 # şerit yönü (+1 / -1)
		var c0: float = sx0 if s < 2 else sz0
		var c1: float = sx1 if s < 2 else sz1
		var edge: float
		if s < 2:
			edge = sz1 if a.y > 0 else sz0
		else:
			edge = sx1 if a.x > 0 else sx0
		var r0: float = edge
		if corner:
			r0 = edge + g * (c1 - c0)                     # köşe karesi kadar ileride iner
			if s < 2:
				# köşe karesi bir kez (doğu/batı şeridi) çizilir: kaldırım köşeyi döner
				city._box(sd, c0, minf(edge, r0), c1, maxf(edge, r0), 0.0, 0.15, WALK, Color(0.5, 0.5, 0.5))
		var r1: float = r0 + g * 1.2
		_ramp(sd, s < 2, c0, c1, r0, r1, g)


static func _rp(xs: bool, cr: float, al: float, y: float) -> Vector3:
	return Vector3(cr, y, al) if xs else Vector3(al, y, cr)


static func _ramp(sd: SurfaceTool, xs: bool, c0: float, c1: float, r0: float, r1: float, g: float) -> void:
	var top: float = 0.15
	var n: Vector3 = _rp(xs, 0.0, -g * 0.12, 1.0).normalized()
	_q(sd, _rp(xs, c0, r0, top), _rp(xs, c1, r0, top), _rp(xs, c1, r1, 0.005), _rp(xs, c0, r1, 0.005), n, WALK.darkened(0.04))
	var sn: Vector3 = _rp(xs, 1.0, 0.0, 0.0)
	_tri(sd, _rp(xs, c0, r0, 0.0), _rp(xs, c0, r0, top), _rp(xs, c0, r1, 0.0), -sn, Color(0.5, 0.5, 0.5))
	_tri(sd, _rp(xs, c1, r0, 0.0), _rp(xs, c1, r0, top), _rp(xs, c1, r1, 0.0), sn, Color(0.5, 0.5, 0.5))
	# sarı kabartmalı yüzey: rampa başında, kaldırım üstünde 0.6 m; üstünde iki koyu çizgi doku hissi verir
	var p0: float = r0 - g * 0.6
	var ca: float = minf(c0, c1) + 0.12
	var cb: float = maxf(c0, c1) - 0.12
	_q(sd, _rp(xs, ca, p0, top + 0.006), _rp(xs, cb, p0, top + 0.006), _rp(xs, cb, r0, top + 0.006), _rp(xs, ca, r0, top + 0.006), Vector3.UP, TACTILE)
	for li in 2:
		var lm: float = p0 + g * (0.18 + 0.24 * float(li))
		_q(sd, _rp(xs, ca, lm, top + 0.009), _rp(xs, cb, lm, top + 0.009), _rp(xs, cb, lm + g * 0.05, top + 0.009), _rp(xs, ca, lm + g * 0.05, top + 0.009), Vector3.UP, TACTILE.darkened(0.25))
