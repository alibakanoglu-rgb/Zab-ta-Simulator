extends Node3D
# v43 H7b: Kıyı hayatı. water3d.gd kurar ve rıhtım karolarını çizerken decorate() çağırır.
#  - Rıhtım: oltacılar (olta, misina, kova, tabure), martıya simit atan yolcu (martılar onun önünde döner),
#    denize bakan banklar (bazen oturan amca), çay bahçesi (masa, tabure, şemsiye, ince belli bardak).
#  - Uzakta (300-600 m) yavaşça geçen tanker ve konteyner gemisi siluetleri.
#  - Vapurların arkasında V biçimli köpük izi (yalnız hareket ederken).
# KAPATMA: ENABLED = false → v42 kıyısı (yalnız tekne, baba ve martı).
# v144: world3d/kopru_insan3d.gd açıkken oltacı, simit atan, bank amcası ve çay bahçesi müşterileri kutu gömülmez;
# yerleri water3d.kspots'a yazılır, kopru_insan3d uzakta MultiMesh, yakında iskeletli model olarak çizer.

const ENABLED: bool = true
const KI = preload("res://world3d/kopru_insan3d.gd")
const FISH_P: float = 0.28
const FEED_P: float = 0.08
const BENCH_P: float = 0.22
const TEA_P: float = 0.07
const WATER: int = 0
const WATER_Y: float = -0.7
const SHIPS: int = 4
const WAKES: int = 8
const SKIN: Color = Color(0.86, 0.66, 0.5)
const JACKETS: Array = [Color(0.25, 0.3, 0.22), Color(0.2, 0.22, 0.3), Color(0.42, 0.3, 0.2), Color(0.55, 0.12, 0.1), Color(0.3, 0.3, 0.32)]
const WOOD: Color = Color(0.5, 0.33, 0.2)
const IRON: Color = Color(0.12, 0.12, 0.13)

static var feeders: Array = []             # simit atanın önündeki su noktası (Vector3, metre)

var wt                                      # water3d.gd
var _ship_mm: Array = []                    # [tanker, şilep] MultiMesh
var _ships: Array = []                      # [konum, yön açısı, tür]
var _ship_seed_at: Vector3 = Vector3(1e9, 0, 0)
var _wake_mm: MultiMesh
var _last: Dictionary = {}                  # araç dizini → önceki 2D konum
var _vap: Array = []                        # vapur araç dizinleri
var _vap_n: int = -1
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


static func reset() -> void:
	feeders = []


func _init() -> void:
	_rng.seed = 919
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.vertex_color_use_as_albedo = true
	sm.roughness = 0.8
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	for k in 2:
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _ship_mesh(k)
		mm.instance_count = SHIPS
		mm.visible_instance_count = 0
		var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = sm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_ship_mm.append(mm)
	_wake_mm = MultiMesh.new()
	_wake_mm.transform_format = MultiMesh.TRANSFORM_3D
	_wake_mm.mesh = _wake_mesh()
	_wake_mm.instance_count = WAKES
	_wake_mm.visible_instance_count = 0
	var wm: StandardMaterial3D = StandardMaterial3D.new()
	wm.vertex_color_use_as_albedo = true
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wm.cull_mode = BaseMaterial3D.CULL_DISABLED
	wm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var wmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	wmi.multimesh = _wake_mm
	wmi.material_override = wm
	wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wmi)


# --- rıhtım süsleri (water3d.quay, _s ayarlıyken; c = 0 su kenarı, karaya doğru artar) ---
static func decorate(w, sd: SurfaceTool, tx: int, ty: int, s: int, boat: bool) -> void:
	if not ENABLED:
		return
	var h1: float = w.city._hash(tx * 13 + s, ty * 17 + 3)
	if not boat and h1 < FISH_P:
		_fishers(w, sd, tx, ty, s)
	elif h1 > 1.0 - FEED_P:
		_feeder(w, sd, tx, ty, s)
	var h2: float = w.city._hash(tx * 5 + s * 3, ty * 11 + 7)
	if h2 < TEA_P:
		_tea_garden(w, sd, tx, ty, s)
	elif h2 < TEA_P + BENCH_P:
		_bench(w, sd, tx, ty, s)


# v144: rıhtım insanının yerini water3d.kspots'a yaz (p: ayakta → ayak, oturan → kalça).
static func _kayit(w, key: String, tur: String, p: Vector3, face: Vector3, tip: Vector3, h: float, el: String) -> void:
	if not w.kspots.has(key):
		w.krev += 1
	w.kspots[key] = {"tur": tur, "p": p, "yaw": atan2(-face.x, -face.z), "tip": tip, "h": h, "el": el}


static func _yon(_w, a: Vector3, b: Vector3) -> Vector3:
	var d: Vector3 = b - a
	d.y = 0.0
	return d.normalized() if d.length() > 0.001 else Vector3(0.0, 0.0, -1.0)


# Ayakta, suya (−c) bakan kişi. u = merkez, c = gövde ön yüzü.
static func _person(w, sd: SurfaceTool, c: float, u: float, jacket: Color, cap: bool) -> void:
	var pants: Color = Color(0.18, 0.18, 0.2)
	w._bx(sd, w._w(c + 0.05, u - 0.17, 0.1), w._w(c + 0.3, u - 0.02, 0.95), pants)
	w._bx(sd, w._w(c + 0.05, u + 0.02, 0.1), w._w(c + 0.3, u + 0.17, 0.95), pants)
	w._bx(sd, w._w(c, u - 0.23, 0.95), w._w(c + 0.34, u + 0.23, 1.6), jacket)
	w._bx(sd, w._w(c + 0.06, u - 0.11, 1.6), w._w(c + 0.28, u + 0.11, 1.86), SKIN)
	if cap:
		w._bx(sd, w._w(c + 0.04, u - 0.13, 1.84), w._w(c + 0.3, u + 0.13, 1.92), jacket.darkened(0.4))
		w._bx(sd, w._w(c - 0.08, u - 0.12, 1.84), w._w(c + 0.04, u + 0.12, 1.87), jacket.darkened(0.4))
	else:
		w._bx(sd, w._w(c + 0.05, u - 0.12, 1.82), w._w(c + 0.3, u + 0.12, 1.9), Color(0.75, 0.75, 0.73))


# İnce çubuk (olta, misina): a→b arasında çapraz iki şerit.
static func _stick(w, sd: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color) -> void:
	var d: Vector3 = b - a
	var s1: Vector3 = d.cross(Vector3.UP)
	if s1.length() < 0.001:
		s1 = Vector3(1, 0, 0)
	s1 = s1.normalized() * r
	var s2: Vector3 = d.cross(s1).normalized() * r
	w._qd(sd, a - s1, b - s1, b + s1, a + s1, s2.normalized(), col)
	w._qd(sd, a - s2, b - s2, b + s2, a + s2, s1.normalized(), col)


static func _fishers(w, sd: SurfaceTool, tx: int, ty: int, s: int) -> void:
	var n: int = 1 + int(w.city._hash(tx + s * 7, ty * 3 + 5) * 2.99)
	var us: Array = [3.0, 0.75, 5.35]
	for i in n:
		var u: float = us[i]
		var jc: Color = JACKETS[(tx + ty * 3 + i) % JACKETS.size()]
		var hand: Vector3 = w._w(0.7, u + 0.2, 1.25)
		var tip: Vector3 = w._w(-3.6, u + 0.6 - 1.2 * float(i % 2), 3.4)
		if KI.ENABLED:
			hand = w._w(0.57, u, 1.12)                     # v144: model iki eliyle önünde tutar (gövde 0.38 m geride)
			_kayit(w, "q%d,%d,%d,o%d" % [tx, ty, s, i], "olta", w._w(0.95, u, 0.0), _yon(w, w._w(0.0, u, 0.0), w._w(-1.0, u, 0.0)),
				tip, w.city._hash(tx * 5 + i, ty * 9 + s + 7), "")
		else:
			_person(w, sd, 0.75, u, jc, (tx + i) % 2 == 0)
		# olta: elden suya doğru eğik, ucundan misina
		_stick(w, sd, hand, tip, 0.025, Color(0.15, 0.15, 0.16))
		_stick(w, sd, tip, Vector3(tip.x, WATER_Y + 0.02, tip.z), 0.006, Color(0.9, 0.9, 0.9))
		# kova (yem/balık) + tabure
		var bc: Color = Color(0.2, 0.45, 0.8) if i % 2 == 0 else Color(0.9, 0.5, 0.12)
		w._bx(sd, w._w(1.2, u + 0.25, 0.1), w._w(1.5, u + 0.55, 0.42), bc)
		w._bx(sd, w._w(1.24, u + 0.29, 0.42), w._w(1.46, u + 0.51, 0.43), Color(0.35, 0.4, 0.42))
		w._bx(sd, w._w(1.2, u - 0.6, 0.1), w._w(1.55, u - 0.25, 0.42), Color(0.75, 0.15, 0.12))


static func _feeder(w, sd: SurfaceTool, tx: int, ty: int, s: int) -> void:
	var u: float = 3.0
	feeders.append(w._w(-3.0, u, 0.0))
	if KI.ENABLED:
		_kayit(w, "q%d,%d,%d,s" % [tx, ty, s], "simit", w._w(0.97, u, 0.0), _yon(w, w._w(0.0, u, 0.0), w._w(-1.0, u, 0.0)),
			Vector3.ZERO, w.city._hash(tx * 3 + s, ty * 13 + 2), "")
		return
	_person(w, sd, 0.8, u, JACKETS[(tx * 3 + ty) % JACKETS.size()], false)
	# uzatılmış kol + elde simit
	w._bx(sd, w._w(0.35, u + 0.2, 1.38), w._w(0.85, u + 0.32, 1.5), JACKETS[(tx * 3 + ty) % JACKETS.size()])
	var sim: Color = Color(0.72, 0.42, 0.2)
	w._bx(sd, w._w(0.18, u + 0.14, 1.42), w._w(0.36, u + 0.38, 1.5), sim)
	w._bx(sd, w._w(0.18, u + 0.22, 1.43), w._w(0.36, u + 0.3, 1.49), Color(0.35, 0.22, 0.12))
	# elinde simit poşeti
	w._bx(sd, w._w(0.95, u - 0.42, 0.9), w._w(1.15, u - 0.26, 1.2), Color(0.95, 0.95, 0.93))


static func _bench(w, sd: SurfaceTool, tx: int, ty: int, s: int) -> void:
	var u0: float = 1.9
	var u1: float = 4.1
	w._bx(sd, w._w(1.85, u0, 0.45), w._w(2.3, u1, 0.52), WOOD)
	w._bx(sd, w._w(2.25, u0, 0.6), w._w(2.32, u1, 0.95), WOOD)
	for uu in [u0 + 0.1, u1 - 0.18]:
		var uf: float = uu
		w._bx(sd, w._w(1.9, uf, 0.0), w._w(2.3, uf + 0.08, 0.45), IRON)
		w._bx(sd, w._w(2.25, uf, 0.45), w._w(2.32, uf + 0.08, 0.95), IRON)
	if w.city._hash(tx * 9 + s, ty + 41) >= 0.45:
		# v298: boş bank → sahil_mola3d (simit-çay molası) iki oturak + ön boşluk
		var bk: String = "q%d,%d,%d,m" % [tx, ty, s]
		if not w.bspots.has(bk):
			w.brev += 1
		w.bspots[bk] = {"p1": w._w(2.05, 2.45, 0.6), "p2": w._w(2.05, 3.55, 0.6), "orta": w._w(2.02, 3.0, 0.52),
			"on": w._w(0.85, 3.0, 0.0), "face": _yon(w, w._w(0.0, 3.0, 0.0), w._w(-1.0, 3.0, 0.0)),
			"h": w.city._hash(tx * 5 + s, ty * 3 + 77)}
	if w.city._hash(tx * 9 + s, ty + 41) < 0.45:
		# oturan amca: kasket, gri ceket, elinde tespih
		var u: float = 2.6 + w.city._hash(tx, ty * 7 + s) * 0.9
		if KI.ENABLED:
			_kayit(w, "q%d,%d,%d,b" % [tx, ty, s], "bank", w._w(2.05, u, 0.6), _yon(w, w._w(0.0, u, 0.0), w._w(-1.0, u, 0.0)),
				Vector3.ZERO, w.city._hash(tx * 9 + s, ty + 43), "tespih")
			return
		var jc: Color = Color(0.42, 0.42, 0.4)
		w._bx(sd, w._w(1.55, u - 0.17, 0.0), w._w(1.75, u + 0.17, 0.5), Color(0.2, 0.2, 0.22))
		w._bx(sd, w._w(1.6, u - 0.18, 0.45), w._w(2.15, u + 0.18, 0.62), Color(0.22, 0.22, 0.24))
		w._bx(sd, w._w(1.85, u - 0.23, 0.62), w._w(2.2, u + 0.23, 1.22), jc)
		w._bx(sd, w._w(1.9, u - 0.11, 1.22), w._w(2.12, u + 0.11, 1.46), SKIN)
		w._bx(sd, w._w(1.88, u - 0.13, 1.44), w._w(2.14, u + 0.13, 1.52), Color(0.25, 0.22, 0.2))
		w._bx(sd, w._w(1.76, u - 0.12, 1.44), w._w(1.88, u + 0.12, 1.47), Color(0.25, 0.22, 0.2))
		w._bx(sd, w._w(1.78, u + 0.12, 0.75), w._w(1.84, u + 0.16, 0.92), Color(0.55, 0.1, 0.12))


static func _tea_garden(w, sd: SurfaceTool, tx: int, ty: int, s: int) -> void:
	var red: Color = Color(0.78, 0.14, 0.12)
	var white: Color = Color(0.93, 0.92, 0.88)
	for k in 2:
		var u: float = 1.5 + 3.0 * float(k)
		var c: float = 3.6
		# masa
		w._bx(sd, w._w(c - 0.35, u - 0.35, 0.62), w._w(c + 0.35, u + 0.35, 0.66), white)
		w._bx(sd, w._w(c - 0.04, u - 0.04, 0.0), w._w(c + 0.04, u + 0.04, 0.62), IRON)
		# tabureler
		for e in [[-0.65, 0.0], [0.65, 0.0], [0.0, -0.65], [0.0, 0.65]]:
			var ea: Array = e
			var dc: float = float(ea[0])
			var du: float = float(ea[1])
			w._bx(sd, w._w(c + dc - 0.16, u + du - 0.16, 0.38), w._w(c + dc + 0.16, u + du + 0.16, 0.43), WOOD)
			w._bx(sd, w._w(c + dc - 0.12, u + du - 0.12, 0.0), w._w(c + dc + 0.12, u + du + 0.12, 0.38), WOOD.darkened(0.25))
			var hm: float = w.city._hash(tx * 7 + k * 3 + int(dc * 10.0), ty * 5 + s + int(du * 10.0))
			if KI.ENABLED and hm < 0.55:
				# v144: tabureye oturmuş çay içen, yüzü masaya
				_kayit(w, "q%d,%d,%d,c%d%d%d" % [tx, ty, s, k, int(dc * 10.0) + 10, int(du * 10.0) + 10], "bank",
					w._w(c + dc, u + du, 0.5), _yon(w, w._w(c + dc, u + du, 0.0), w._w(c, u, 0.0)), Vector3.ZERO, fmod(hm * 13.7, 1.0), "cay")
		# ince belli çay bardakları + şekerlik
		for g in 3:
			var gu: float = u - 0.2 + 0.2 * float(g)
			w._bx(sd, w._w(c - 0.12, gu - 0.03, 0.66), w._w(c - 0.06, gu + 0.03, 0.75), Color(0.62, 0.2, 0.1))
		w._bx(sd, w._w(c + 0.08, u - 0.06, 0.66), w._w(c + 0.2, u + 0.06, 0.74), white)
		# şemsiye: direk + iki renkli dört eğik yüz
		w._bx(sd, w._w(c - 0.03, u - 0.03, 0.66), w._w(c + 0.03, u + 0.03, 2.4), Color(0.85, 0.85, 0.82))
		var top: Vector3 = w._w(c, u, 2.55)
		var cs: Array = [w._w(c - 1.1, u - 1.1, 2.05), w._w(c + 1.1, u - 1.1, 2.05), w._w(c + 1.1, u + 1.1, 2.05), w._w(c - 1.1, u + 1.1, 2.05)]
		for i in 4:
			var a: Vector3 = cs[i]
			var b: Vector3 = cs[(i + 1) % 4]
			sd.set_color(red if i % 2 == 0 else white)
			sd.set_normal(Vector3.UP)
			sd.add_vertex(a)
			sd.add_vertex(b)
			sd.add_vertex(top)


# --- gemi siluetleri (burun −Z: world3d.yaw_of ile aynı) ---
func _ship_mesh(kind: int) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ln: float = 110.0 if kind == 0 else 125.0
	var B: float = 8.0 if kind == 0 else 9.0
	var hb: float = ln * 0.5
	var low: Color = Color(0.5, 0.12, 0.1)
	var up: Color = Color(0.12, 0.12, 0.13) if kind == 0 else Color(0.14, 0.24, 0.42)
	# gövde: su altı kırmızı bant + üst gövde; pruva sivri
	var yw: float = WATER_Y
	var pts: Array = [Vector3(-B, 0, hb - 4.0), Vector3(B, 0, hb - 4.0), Vector3(B, 0, -hb + 14.0), Vector3(0, 0, -hb), Vector3(-B, 0, -hb + 14.0)]
	for i in pts.size():
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[(i + 1) % pts.size()]
		var n: Vector3 = (b - a).cross(Vector3.UP).normalized()
		_q6(st, a + Vector3(0, yw - 0.5, 0), b + Vector3(0, yw - 0.5, 0), b + Vector3(0, yw + 1.2, 0), a + Vector3(0, yw + 1.2, 0), n, low)
		_q6(st, a + Vector3(0, yw + 1.2, 0), b + Vector3(0, yw + 1.2, 0), b + Vector3(0, yw + 7.0, 0), a + Vector3(0, yw + 7.0, 0), n, up)
	var dy: float = yw + 7.0
	var deck: Color = Color(0.35, 0.3, 0.26) if kind == 0 else Color(0.3, 0.32, 0.3)
	for i in range(1, pts.size() - 1):
		st.set_color(deck)
		st.set_normal(Vector3.UP)
		st.add_vertex(pts[0] + Vector3(0, dy, 0))
		st.add_vertex(pts[i] + Vector3(0, dy, 0))
		st.add_vertex(pts[i + 1] + Vector3(0, dy, 0))
	# kıç köşkü (beyaz, pencere bandı) + baca
	var white: Color = Color(0.9, 0.9, 0.88)
	_box(st, Vector3(-B + 0.5, dy, hb - 18.0), Vector3(B - 0.5, dy + 11.0, hb - 6.0), white)
	_box(st, Vector3(-B + 0.4, dy + 8.6, hb - 18.1), Vector3(B - 0.4, dy + 9.6, hb - 17.9), Color(0.15, 0.2, 0.26))
	_box(st, Vector3(-B - 2.0, dy + 10.0, hb - 16.0), Vector3(B + 2.0, dy + 10.6, hb - 12.0), white)
	_box(st, Vector3(-1.4, dy + 11.0, hb - 11.5), Vector3(1.4, dy + 16.0, hb - 8.0), Color(0.75, 0.2, 0.12) if kind == 0 else Color(0.12, 0.12, 0.13))
	if kind == 0:
		# tanker: güvertede boru hattı + manifold
		_box(st, Vector3(-0.6, dy, -hb + 16.0), Vector3(0.6, dy + 1.0, hb - 20.0), Color(0.55, 0.5, 0.2))
		_box(st, Vector3(-B + 1.0, dy, -8.0), Vector3(B - 1.0, dy + 2.4, -4.0), Color(0.55, 0.5, 0.2))
		_box(st, Vector3(-1.0, dy, -hb + 12.0), Vector3(1.0, dy + 6.0, -hb + 14.0), white)
	else:
		# şilep: renkli konteyner yığınları
		var cc: Array = [Color(0.7, 0.15, 0.12), Color(0.15, 0.35, 0.6), Color(0.85, 0.6, 0.15), Color(0.2, 0.45, 0.3), Color(0.55, 0.55, 0.57), Color(0.85, 0.85, 0.82)]
		var z: float = -hb + 16.0
		var bay: int = 0
		while z < hb - 22.0:
			var tiers: int = 2 + (bay * 5 + 3) % 3
			for t in tiers:
				for r in 3:
					var col: Color = cc[(bay * 7 + t * 3 + r * 5) % cc.size()]
					var x0: float = -B + 0.6 + float(r) * (2.0 * B - 1.2) / 3.0
					_box(st, Vector3(x0 + 0.08, dy + float(t) * 2.6, z), Vector3(x0 + (2.0 * B - 1.2) / 3.0 - 0.08, dy + float(t) * 2.6 + 2.5, z + 12.0), col)
			z += 12.4
			bay += 1
	return st.commit()


func _q6(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


func _box(st: SurfaceTool, a: Vector3, b: Vector3, col: Color) -> void:
	var sc: Color = col.darkened(0.15)
	_q6(st, Vector3(a.x, b.y, a.z), Vector3(b.x, b.y, a.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z), Vector3.UP, col)
	_q6(st, Vector3(a.x, a.y, a.z), Vector3(a.x, a.y, b.z), Vector3(a.x, b.y, b.z), Vector3(a.x, b.y, a.z), Vector3.LEFT, sc)
	_q6(st, Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(b.x, b.y, b.z), Vector3(b.x, b.y, a.z), Vector3.RIGHT, sc)
	_q6(st, Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z), Vector3.FORWARD, sc)
	_q6(st, Vector3(a.x, a.y, b.z), Vector3(b.x, a.y, b.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z), Vector3.BACK, col)


# Vapur köpük izi: kıçtan (+Z) geriye açılan V; iki kol + ortada çalkantı, uca doğru saydamlaşır.
func _wake_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y: float = WATER_Y + 0.08
	var segs: int = 8
	var length: float = 46.0
	for i in segs:
		var t0: float = float(i) / float(segs)
		var t1: float = float(i + 1) / float(segs)
		var z0: float = t0 * length
		var z1: float = t1 * length
		var a0: float = 0.75 * (1.0 - t0)
		var a1: float = 0.75 * (1.0 - t1)
		# orta çalkantı
		var w0: float = 2.2 + 4.0 * t0
		var w1: float = 2.2 + 4.0 * t1
		_wq(st, Vector3(-w0, y, z0), Vector3(w0, y, z0), Vector3(w1, y, z1), Vector3(-w1, y, z1), a0 * 0.8, a1 * 0.8)
		# iki kol (dış dalga)
		for sg in [-1.0, 1.0]:
			var sgf: float = sg
			var x0: float = sgf * (3.0 + 11.0 * t0)
			var x1: float = sgf * (3.0 + 11.0 * t1)
			_wq(st, Vector3(x0 - 0.7, y, z0), Vector3(x0 + 0.7, y, z0), Vector3(x1 + 0.7, y, z1), Vector3(x1 - 0.7, y, z1), a0, a1)
	return st.commit()


func _wq(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, al0: float, al1: float) -> void:
	var c0: Color = Color(0.95, 0.97, 0.98, al0)
	var c1: Color = Color(0.95, 0.97, 0.98, al1)
	st.set_normal(Vector3.UP)
	st.set_color(c0)
	st.add_vertex(a)
	st.set_color(c0)
	st.add_vertex(b)
	st.set_color(c1)
	st.add_vertex(c)
	st.set_color(c0)
	st.add_vertex(a)
	st.set_color(c1)
	st.add_vertex(c)
	st.set_color(c1)
	st.add_vertex(d)


# --- her kare ---
func _process(delta: float) -> void:
	if not ENABLED or wt == null or wt.city == null:
		return
	var f: Vector3 = Vector3(wt.city.focus_px.x / 8.0, 0.0, wt.city.focus_px.y / 8.0)
	_update_ships(f, delta)
	_update_wakes(f)


func _is_water(p: Vector3) -> bool:
	return wt.city.t_at(int(floor(p.x / 6.0)), int(floor(p.z / 6.0))) == WATER


func _update_ships(f: Vector3, delta: float) -> void:
	if _ship_seed_at.distance_to(f) > 350.0:
		_ship_seed_at = f
		_ships.clear()
		for i in SHIPS:
			for _tries in 12:
				var ang: float = _rng.randf() * TAU
				var d: float = _rng.randf_range(300.0, 600.0)
				var p: Vector3 = f + Vector3(cos(ang) * d, 0.0, sin(ang) * d)
				var yaw: float = _rng.randf() * TAU
				var fw: Vector3 = Vector3(-sin(yaw), 0.0, -cos(yaw))
				if _is_water(p) and _is_water(p + fw * 70.0) and _is_water(p - fw * 70.0) and _is_water(p + Vector3(fw.z, 0, -fw.x) * 20.0) and _is_water(p - Vector3(fw.z, 0, -fw.x) * 20.0):
					_ships.append([p, yaw, i % 2])
					break
	var cnt: Array = [0, 0]
	for e in _ships:
		var sh: Array = e
		var p: Vector3 = sh[0]
		var yaw: float = float(sh[1])
		var fw: Vector3 = Vector3(-sin(yaw), 0.0, -cos(yaw))
		if not _is_water(p + fw * 75.0):
			yaw += PI * 0.5 + _rng.randf() * PI       # kıyıya yaklaştı: dönüp açılır
			sh[1] = yaw
		else:
			p += fw * 2.6 * delta
			sh[0] = p
		var k: int = int(sh[2])
		var mm: MultiMesh = _ship_mm[k]
		var roll: Basis = Basis(Vector3.BACK, sin(Time.get_ticks_msec() * 0.0004 + p.x) * 0.006)
		mm.set_instance_transform(cnt[k], Transform3D(Basis(Vector3.UP, yaw) * roll, p))
		cnt[k] = int(cnt[k]) + 1
	for k in 2:
		var mm2: MultiMesh = _ship_mm[k]
		mm2.visible_instance_count = int(cnt[k])


func _update_wakes(f: Vector3) -> void:
	var w3 = wt.city.get_parent()
	if w3 == null:
		return
	var m = w3.get("main")
	if m == null or m.traffic == null:
		return
	var vs: Array = m.traffic.vehicles
	if vs.size() != _vap_n:
		_vap_n = vs.size()
		_vap.clear()
		_last.clear()
		for i in vs.size():
			var v: Dictionary = vs[i]
			var pth: Dictionary = m.traffic.paths[int(v["path"])]
			if String(pth["kind"]) == "vapur":
				_vap.append(i)
	var n: int = 0
	for i in _vap:
		if n >= WAKES:
			break
		var ii: int = i
		if ii >= vs.size():
			continue
		var pose: Array = m.traffic.pose_of(vs[ii])
		var p2: Vector2 = pose[0]
		var lp: Vector2 = _last.get(ii, p2)
		var moved: bool = lp.distance_to(p2) > 0.01
		_last[ii] = p2
		var pos: Vector3 = Vector3(p2.x / 8.0, 0.0, p2.y / 8.0)
		if not moved or pos.distance_to(f) > 400.0:
			continue
		var dv: Vector2 = pose[1]
		var yaw: float = atan2(-dv.x, -dv.y)
		var back: Vector3 = Vector3(sin(yaw), 0.0, cos(yaw))
		_wake_mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, yaw), pos + back * 9.0))
		n += 1
	_wake_mm.visible_instance_count = n
