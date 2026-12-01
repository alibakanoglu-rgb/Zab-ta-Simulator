extends Node3D
# v81 U3m(a): Haliç Metro Köprüsü (M2). Eskiden M2 çizgisi suda 3-4 karoluk sahipsiz "köprü" parçaları bırakıyordu;
# artık o karolar su (Haliç vapurları serbest geçer) ve köprü yalnız 3D: 13 m yüksekte iki hatlı tabliye,
# iki H-pilon (65 m) ve yelpaze askı halatları, suya inen ayaklar (vapur rotalarından uzak), iki uçta tünel ağzı
# (M2 yer altına girer), arada bir köprüden geçen M2 treni. Yürünmez (gerçekte de yaya yolu var ama karo yok).
# Konum otomatik: routes.json "ray2" çizgisinin en uzun su geçişi (kara ucundan kara ucuna).
# Uzak: pilon + halat silueti (2.4 km); yakın: ray, katener direkleri, korkuluk; gece: korkuluk lambaları,
# pilon tepesinde kırmızı ikaz ışığı.
# KAPATMA: ENABLED = false → köprü çizilmez (su karoları kalır; Haliç'te köprü görünmez).

const ENABLED: bool = true
const LINE_ID: String = "ray2"
const DECK_Y: float = 13.0
const GIRDER: float = 2.2
const HALF_W: float = 6.3
const PYLON_H: float = 64.0
const CAR_Z: Array = [-30.0, -10.0, 10.0, 30.0]   # vagon merkezleri (yerel z, ileri +)
const CYCLE: float = 150.0                   # tren turu (sn): gidiş, bekleme, dönüş, bekleme
const TR = preload("res://world3d/terrain3d.gd")

var _wd = null
var _key: String = ""
var _root: Node3D
var _train: Node3D
var _a: Vector3 = Vector3.ZERO               # batı/güney kara ucu (m, y=0)
var _u: Vector3 = Vector3.FORWARD
var _v: Vector3 = Vector3.RIGHT
var _len: float = 0.0
var _lamp: StandardMaterial3D
var _red: StandardMaterial3D
var _t: float = 0.0


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)


func _process(delta: float) -> void:
	if _wd == null or _wd.main == null:
		return
	var key: String = "%s|%d" % [Game.region, Game.routes.size()]
	if key != _key:
		_key = key
		_rebuild()
	if _train == null:
		return
	_t = fmod(_t + delta, CYCLE)
	var span: float = _len + 120.0
	var tt: float = -60.0
	var side: float = 2.2
	var dirn: float = 1.0
	var vis: bool = true
	if _t < 50.0:
		tt = -60.0 + span * (_t / 50.0)
	elif _t >= 75.0 and _t < 125.0:
		tt = _len + 60.0 - span * ((_t - 75.0) / 50.0)
		side = -2.2
		dirn = -1.0
	else:
		vis = false
	_train.visible = vis
	if vis:
		var w: Vector3 = _a + _u * tt + _v * side + Vector3.UP * (DECK_Y + 0.15)
		_train.transform = Transform3D(Basis(_v * dirn, Vector3.UP, _u * dirn), w)
		# vagon, merkezi tünel ağzını (16 m'lik blok) geçince görünür: kara üstünde havada vagon kalmaz
		for ci in _train.get_child_count():
			var tc: float = tt + dirn * float(CAR_Z[ci])
			(_train.get_child(ci) as Node3D).visible = tc > -6.0 and tc < _len + 6.0
	if _lamp != null:
		_lamp.emission_energy_multiplier = lerpf(0.2, 3.0, float(_wd.night_k))


func _rebuild() -> void:
	if _root != null:
		_root.queue_free()
		_root = null
		_train = null
	Game.set_solids("halic_metro", [])
	var line: Array = []
	for r in Game.routes:
		if String(r.get("id", "")) == LINE_ID:
			line = r["pts"]
	if line.size() < 2:
		return
	# en uzun su geçişi: çizgi boyunca 0.25 karo adımla
	var best_a: Vector2 = Vector2.ZERO
	var best_b: Vector2 = Vector2.ZERO
	var best_l: float = 0.0
	var run_a: Vector2 = Vector2.ZERO
	var in_water: bool = false
	var last_land: Vector2 = Vector2.ZERO
	for i in range(1, line.size()):
		var p0: Vector2 = Vector2(float(line[i - 1][0]), float(line[i - 1][1]))
		var p1: Vector2 = Vector2(float(line[i][0]), float(line[i][1]))
		var n: int = maxi(1, int(p0.distance_to(p1) * 4.0))
		for k in n + 1:
			var q: Vector2 = p0.lerp(p1, float(k) / float(n))
			var t: int = Game.tile_type(q * Game.WORLD_SCALE)
			var wet: bool = t == 0 or t == 7
			if wet and not in_water:
				in_water = true
				run_a = last_land
			elif not wet:
				if in_water:
					in_water = false
					if run_a.distance_to(q) > best_l:
						best_l = run_a.distance_to(q)
						best_a = run_a
						best_b = q
				last_land = q
	if best_l < 20.0:
		return                                         # 120 m'den kısa: köprü yok
	_a = Vector3(best_a.x * 6.0, 0.0, best_a.y * 6.0)
	var b: Vector3 = Vector3(best_b.x * 6.0, 0.0, best_b.y * 6.0)
	_len = _a.distance_to(b)
	_u = (b - _a) / _len
	_v = Vector3.UP.cross(_u).normalized()
	_build()


func _p(t: float, x: float, y: float) -> Vector3:
	return _a + _u * t + _v * x + Vector3.UP * y


# Vapur rotalarına (px) en yakın mesafe (m).
func _ferry_gap(t: float) -> float:
	var q: Vector3 = _p(t, 0.0, 0.0)
	var qp: Vector2 = Vector2(q.x, q.z) * 8.0
	var best: float = 1e9
	for p in _wd.main.traffic.paths:
		if String(p["kind"]) != "vapur":
			continue
		var pts: PackedVector2Array = p["pts"]
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var ab: Vector2 = pts[i] - a
			var l2: float = maxf(ab.length_squared(), 0.001)
			var tt: float = clampf((qp - a).dot(ab) / l2, 0.0, 1.0)
			best = minf(best, qp.distance_to(a + ab * tt) / 8.0)
	return best


func _clear_spot(t0: float) -> float:
	for off in [0.0, 18.0, -18.0, 36.0, -36.0, 54.0, -54.0]:
		var t: float = clampf(t0 + float(off), 40.0, _len - 40.0)
		if _ferry_gap(t) > 34.0:
			return t
	return t0


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
	var bb: Vector3 = b
	var cc: Vector3 = c
	if (b - a).cross(c - a).dot(n) > 0.0:
		bb = c
		cc = b
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(bb)
	st.add_vertex(cc)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	_tri(st, a, b, c, n, col)
	_tri(st, a, c, d, n, col)


func _obox(st: SurfaceTool, c: Vector3, ax: Vector3, ay: Vector3, az: Vector3, col: Color) -> void:
	var sx: Color = Color(col.r * 0.82, col.g * 0.82, col.b * 0.82)
	var sz: Color = Color(col.r * 0.9, col.g * 0.9, col.b * 0.9)
	_quad(st, c + ay - ax - az, c + ay + ax - az, c + ay + ax + az, c + ay - ax + az, ay.normalized(), col)
	_quad(st, c - ay - ax - az, c - ay + ax - az, c - ay + ax + az, c - ay - ax + az, -ay.normalized(), sx)
	for g in [-1.0, 1.0]:
		var f: float = float(g)
		_quad(st, c + ax * f - ay - az, c + ax * f + ay - az, c + ax * f + ay + az, c + ax * f - ay + az, ax.normalized() * f, sx)
		_quad(st, c + az * f - ay - ax, c + az * f + ay - ax, c + az * f + ay + ax, c + az * f - ay + ax, az.normalized() * f, sz)


# Köprü çerçevesinde kutu: t (boy), x (en), y (yükseklik) aralıkları.
func _seg(st: SurfaceTool, t0: float, t1: float, x0: float, x1: float, y0: float, y1: float, col: Color) -> void:
	var c: Vector3 = _p((t0 + t1) * 0.5, (x0 + x1) * 0.5, (y0 + y1) * 0.5)
	_obox(st, c, _v * ((x1 - x0) * 0.5), Vector3.UP * ((y1 - y0) * 0.5), _u * ((t1 - t0) * 0.5), col)


func _beam(st: SurfaceTool, a: Vector3, b: Vector3, w: float, col: Color) -> void:
	var d: Vector3 = b - a
	var ln: float = d.length()
	if ln < 0.001:
		return
	var az: Vector3 = d / ln
	var up: Vector3 = Vector3.UP if absf(az.y) < 0.95 else _u
	var ax: Vector3 = up.cross(az).normalized()
	var ay: Vector3 = az.cross(ax).normalized()
	_obox(st, (a + b) * 0.5, ax * (w * 0.5), ay * (w * 0.5), az * (ln * 0.5), col)


func _new_st() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _mk(st: SurfaceTool, mat: Material, range_m: float, shadow: bool, parent: Node3D) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.visibility_range_end = range_m
	mi.visibility_range_end_margin = 40.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _build() -> void:
	_root = Node3D.new()
	_root.name = "HalicMetroKoprusu"
	add_child(_root)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.75
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_lamp = StandardMaterial3D.new()
	_lamp.albedo_color = Color(1.0, 0.95, 0.85)
	_lamp.emission_enabled = true
	_lamp.emission = Color(1.0, 0.92, 0.75)
	_red = StandardMaterial3D.new()
	_red.albedo_color = Color(0.9, 0.1, 0.08)
	_red.emission_enabled = true
	_red.emission = Color(1.0, 0.1, 0.05)
	_red.emission_energy_multiplier = 2.5
	var white: Color = Color(0.9, 0.9, 0.88)
	var concrete: Color = Color(0.7, 0.69, 0.66)
	var steel: Color = Color(0.5, 0.52, 0.55)
	var dark: Color = Color(0.12, 0.12, 0.13)
	var st: SurfaceTool = _new_st()        # siluet: tabliye, pilon, halat, ayak, portal
	var sd: SurfaceTool = _new_st()        # ayrıntı: ray, katener, korkuluk
	var sl: SurfaceTool = _new_st()        # lambalar
	var sr: SurfaceTool = _new_st()        # kırmızı ikaz
	# tabliye (kutu kiriş) + yan alınlar
	_seg(st, 0.0, _len, -HALF_W, HALF_W, DECK_Y - GIRDER, DECK_Y, white)
	_seg(st, 0.0, _len, -HALF_W - 0.1, -HALF_W + 0.25, DECK_Y - GIRDER - 0.1, DECK_Y + 1.15, Color(0.82, 0.83, 0.84))
	_seg(st, 0.0, _len, HALF_W - 0.25, HALF_W + 0.1, DECK_Y - GIRDER - 0.1, DECK_Y + 1.15, Color(0.82, 0.83, 0.84))
	# raylar ve balast
	for tx in [-2.2, 2.2]:
		_seg(sd, 0.0, _len, float(tx) - 1.4, float(tx) + 1.4, DECK_Y, DECK_Y + 0.12, Color(0.4, 0.38, 0.36))
		for rx in [-0.72, 0.72]:
			_seg(sd, 0.0, _len, float(tx) + float(rx) - 0.04, float(tx) + float(rx) + 0.04, DECK_Y + 0.12, DECK_Y + 0.27, Color(0.55, 0.52, 0.5))
	# katener direkleri ve teller, korkuluk lambaları
	var tk: float = 6.0
	var ki: int = 0
	while tk < _len:
		ki += 1
		for g in [-1.0, 1.0]:
			var gx: float = float(g) * (HALF_W - 0.6)
			if ki % 2 == 1:
				_beam(sd, _p(tk, gx, DECK_Y), _p(tk, gx, DECK_Y + 6.2), 0.22, steel)
				_beam(sd, _p(tk, gx, DECK_Y + 5.9), _p(tk, -gx * 0.15, DECK_Y + 5.9), 0.12, steel)
			_seg(sl, tk - 0.2, tk + 0.2, float(g) * HALF_W - 0.12, float(g) * HALF_W + 0.12, DECK_Y + 1.15, DECK_Y + 1.3, Color.WHITE)
		tk += 15.0
	for tx2 in [-2.2, 2.2]:
		_seg(sd, 0.0, _len, float(tx2) - 0.02, float(tx2) + 0.02, DECK_Y + 5.5, DECK_Y + 5.54, dark)   # katener teli
	# pilonlar (H) + yelpaze halatlar
	var pyl: Array = [_clear_spot(_len * 0.36), _clear_spot(_len * 0.64)]
	for tp in pyl:
		var t0: float = float(tp)
		for g2 in [-1.0, 1.0]:
			var gx2: float = float(g2)
			var base: Vector3 = _p(t0, gx2 * 9.0, -3.0)
			var top: Vector3 = _p(t0, gx2 * 7.2, PYLON_H)
			_beam(st, base, top, 2.4, white)
			_beam(sr, top + Vector3.UP * 1.3, top + Vector3.UP * 1.9, 0.6, Color.WHITE)
			for k in 8:
				var hy: float = PYLON_H - 2.0 - float(k) * 2.4
				var fp: Vector3 = _p(t0, gx2 * lerpf(7.2, 9.0, (PYLON_H - hy) / (PYLON_H + 3.0)), hy)
				for sgn in [-1.0, 1.0]:
					var ta: float = t0 + float(sgn) * (16.0 + float(k) * 11.0)
					if ta < 4.0 or ta > _len - 4.0:
						continue
					_beam(st, fp, _p(ta, gx2 * (HALF_W + 0.05), DECK_Y + 0.6), 0.16, Color(0.95, 0.95, 0.95))
		for yb in [DECK_Y - GIRDER - 0.6, 42.0, PYLON_H - 1.0]:
			_seg(st, t0 - 1.1, t0 + 1.1, -8.4, 8.4, float(yb) - 0.7, float(yb) + 0.7, white)   # kiriş
	# ara ayaklar (pilonlara ve vapur rotalarına uzak)
	var tq: float = 30.0
	while tq < _len - 20.0:
		var near_p: bool = false
		for tp2 in pyl:
			if absf(tq - float(tp2)) < 40.0:
				near_p = true
		if not near_p and _ferry_gap(tq) > 26.0:
			_seg(st, tq - 1.6, tq + 1.6, -4.0, 4.0, -3.0, DECK_Y - GIRDER, concrete)
			_seg(st, tq - 2.4, tq + 2.4, -5.0, 5.0, -3.0, -0.4, Color(0.55, 0.54, 0.5))   # su hattı başlığı
		tq += 42.0
	# tünel ağzı blokları (iki uç, kara tarafında)
	var caps: Array = []
	for en in [0.0, 1.0]:
		var inward: float = -1.0 if en < 0.5 else 1.0
		var te: float = _len * float(en)
		var ta2: float = te + inward * 0.2
		var tb2: float = te + inward * 16.0
		var t_lo: float = minf(ta2, tb2)
		var t_hi: float = maxf(ta2, tb2)
		_seg(st, t_lo, t_hi, -8.0, 8.0, -2.0, DECK_Y + 7.0, concrete)
		_seg(st, t_lo - 0.3, t_hi + 0.3, -8.3, 8.3, DECK_Y + 7.0, DECK_Y + 7.6, Color(0.36, 0.5, 0.3))   # üstü yeşil
		var face: float = te + inward * 0.1
		_seg(st, face - 0.12, face + 0.12, -5.6, 5.6, DECK_Y - 0.2, DECK_Y + 5.6, dark)                   # tünel ağzı
		_seg(sd, face - 0.2, face + 0.2, -6.4, 6.4, DECK_Y + 5.6, DECK_Y + 6.4, Color(0.15, 0.55, 0.3))   # M2 yeşil bant
		var ca: Vector3 = _p(t_lo, 0.0, 0.0)
		var cb: Vector3 = _p(t_hi, 0.0, 0.0)
		caps.append([Vector2(ca.x, ca.z) * 8.0, Vector2(cb.x, cb.z) * 8.0, 8.0 * 8.0])
	Game.set_solids("halic_metro", caps)
	_mk(st, mat, 2600.0, true, _root)
	_mk(sd, mat, 260.0, false, _root)
	_mk(sl, _lamp, 1400.0, false, _root)
	_mk(sr, _red, 2600.0, false, _root)
	# M2 treni (4 vagon, gümüş + yeşil bant), yerel +z ileri
	_train = Node3D.new()
	_root.add_child(_train)
	var stt: SurfaceTool = _new_st()
	var silver: Color = Color(0.78, 0.8, 0.82)
	var green: Color = Color(0.12, 0.6, 0.32)
	var glass: Color = Color(0.16, 0.22, 0.28)
	_box(stt, Vector3(0, 1.0, 0), Vector3(2.8, 1.5, 19.4), silver)
	_box(stt, Vector3(0, 2.25, 0), Vector3(2.8, 1.0, 19.4), glass)
	_box(stt, Vector3(0, 3.0, 0), Vector3(2.8, 0.5, 19.4), silver)
	_box(stt, Vector3(0, 1.55, 0), Vector3(2.82, 0.18, 19.4), green)
	var dz: float = -7.7
	while dz < 9.0:
		_box(stt, Vector3(0, 2.25, dz), Vector3(2.82, 1.0, 0.12), silver)
		dz += 2.6
	_box(stt, Vector3(0, 3.5, 4.0), Vector3(0.6, 0.5, 1.4), dark)                                     # pantograf
	var car_mesh: ArrayMesh = stt.commit()
	for ci in 4:
		var cm: MeshInstance3D = MeshInstance3D.new()
		cm.mesh = car_mesh
		cm.material_override = mat
		cm.visibility_range_end = 1100.0
		cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cm.position = Vector3(0.0, 0.0, CAR_Z[ci])
		_train.add_child(cm)
	_train.visible = false


func _box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	_obox(st, c, Vector3.RIGHT * h.x, Vector3.UP * h.y, Vector3.BACK * h.z, col)
