extends Node3D
# v83 U4c (a)+(d) metrobüs ayrıntıları:
#   * Yakındaki (≤ RANGE_M) en çok POOL metrobüsün camlarında tıklım tıklım yolcu siluetleri, tutunma kayışları,
#     gece tavan lambası şeridi.
#   * İstasyonda (vehicles "hold" + metrobus "at") yalnızca PERONA bakan taraftaki 3 çift kapı açılır; kapı
#     boşluğunda içerisi ve kapıya yığılmış yolcular görünür.
#   * Ada peronlarda bekleyen kalabalık: kapı açılınca önce inenler çıkıp orta merdivenden üst geçide tırmanır,
#     sonra bekleyenler en yakın kapıya koşturur; kapı kapanırken yetişemeyen peronda kalır. Boşalan peron,
#     üst geçitten inen yeni yolcularla yavaş yavaş dolar.
# Mantık world/metrobus.gd'nin istasyon listesini (_st) ve araç durumunu okur; hiçbir şeyi değiştirmez.
# KAPATMA: ENABLED = false → v82'deki gibi düz gövde, boş peron.

const ENABLED: bool = true
const MB = preload("res://world/metrobus.gd")
const TR = preload("res://world3d/terrain3d.gd")
const PT = preload("res://world3d/people_types.gd")
const POOL: int = 3
const RANGE_M: float = 120.0
const CROWD_RANGE_M: float = 230.0
const W: float = 2.55                         # vehicle_mesh.metrobus genişliği
const DOORS: Array = [-6.6, -1.6, 4.2]
const HALF: float = 0.65
const DOOR_Y0: float = 0.35
const DOOR_Y1: float = 2.65
const OPEN_T: float = 0.7
const BODIES: Array = [[-9.1, 0.15], [1.65, 9.1]]
const CROWD_N: int = 14                       # ara istasyon
const CROWD_END: int = 20                     # uç istasyonlar (Söğütlüçeşme, Altunizade)
const VARS: Array = [4, 2, 3, 5, 6, 0, 4, 2, 1, 3, 6, 4]   # genç, teyze, amca, turist, asosyal, hödük, afacan
const STAIR_FOOT: float = 11.0
const STAIR_TOP: float = 1.5
const PILLARS: Array = [-19.0, -11.0, -3.0, 5.0, 13.0, 19.5]
enum { IDLE, WALK, BOARD, LEAVE, CLIMB, GONE, DESC }
const LAF_OPEN: Array = [
	"Kapı açıldı. 'Önce inenler' kuralı bu istasyona henüz ulaşmamış.",
	"Kapıda yüzünü cama yapıştırmış bir amca var; o inmiyor, manzaraya bakıyor.",
	"Metrobüs geldi; peron tek vücut olup aynı kapıya yöneldi.",
	"Kapıdan biri sesleniyor: \"Arkadaşlar ilerleyin, içerisi bomboş!\" İçerisi bomboş değil.",
]
const LAF_MISS: Array = [
	"Biri son anda yetişemedi; kapı burnunun dibinde kapandı. Peronda derin bir iç çekiş.",
	"Kapı kapandı, koşan amca durdu: \"Zaten bir sonrakine binecektim.\"",
	"Yetişemeyen genç telefonuna döndü: \"Abi 5 dk geç kalıcam, metrobüs...\"",
]

var _wd = null
var _slots: Array = []                        # [kök, iç görünüm (2 taraf), kanatlar, lamba]
var _mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _leaf_mesh: BoxMesh
var _leaf_mat: StandardMaterial3D
var _pmat: ShaderMaterial
var _key: String = ""
var _crowd_root: Node3D = null
var _ppl: Dictionary = {}                     # varyant → MultiMesh
var _people: Array = []
var _sxf: Array = []                          # istasyon dönüşümü (metrobus._build_station ile aynı)
var _sinv: Array = []
var _open: Dictionary = {}                    # Vector2i(istasyon, taraf) → {doors, assigned}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _laf_t: float = 0.0


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 8311
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.albedo_color = Color(0.9, 0.9, 0.85)
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(1.0, 0.95, 0.85)
	_lamp_mat.emission_energy_multiplier = 0.0
	_leaf_mesh = BoxMesh.new()
	_leaf_mesh.size = Vector3(0.05, DOOR_Y1 - DOOR_Y0, HALF)
	_leaf_mat = StandardMaterial3D.new()
	_leaf_mat.albedo_color = Color(0.2, 0.24, 0.28)
	_leaf_mat.roughness = 0.2
	_leaf_mat.metallic = 0.25
	_pmat = ShaderMaterial.new()
	_pmat.shader = preload("res://world3d/people.gdshader")
	for i in POOL:
		var root: Node3D = Node3D.new()
		root.visible = false
		add_child(root)
		var pas: MeshInstance3D = MeshInstance3D.new()
		pas.mesh = _passengers(i)
		pas.material_override = _mat
		pas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(pas)
		var inners: Array = []
		for side in [-1.0, 1.0]:
			var inner: MeshInstance3D = MeshInstance3D.new()
			inner.mesh = _inside(i, float(side))
			inner.material_override = _mat
			inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			inner.visible = false
			root.add_child(inner)
			inners.append(inner)
		var lamp: MeshInstance3D = MeshInstance3D.new()
		lamp.mesh = _lamps()
		lamp.material_override = _lamp_mat
		lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(lamp)
		var leaves: Array = []
		for side2 in [-1.0, 1.0]:
			for dz in DOORS:
				for half in [-1.0, 1.0]:
					var lf: MeshInstance3D = MeshInstance3D.new()
					lf.mesh = _leaf_mesh
					lf.material_override = _leaf_mat
					lf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					lf.visible = false
					lf.set_meta("k", Vector3(float(side2), float(dz), float(half)))
					root.add_child(lf)
					leaves.append(lf)
		_slots.append([root, inners, leaves])


# ---------------------------------------------------------------- araç üstü katman

func _quad(st: SurfaceTool, side: float, z0: float, z1: float, y0: float, y1: float, out: float, col: Color) -> void:
	var x: float = side * (W * 0.5 + out)
	st.set_color(col)
	st.set_normal(Vector3(side, 0.0, 0.0))
	st.add_vertex(Vector3(x, y0, z0))
	st.add_vertex(Vector3(x, y0, z1))
	st.add_vertex(Vector3(x, y1, z1))
	st.add_vertex(Vector3(x, y0, z0))
	st.add_vertex(Vector3(x, y1, z1))
	st.add_vertex(Vector3(x, y1, z0))


# Cam bandında (y 1.3-2.7): arkada ayakta sıkışmış kalabalık, önde cam kenarında oturanlar, tavanda kayışlar.
func _passengers(seed_i: int) -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5209 + seed_i * 131
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shirts: Array = [Color(0.2, 0.25, 0.4), Color(0.45, 0.15, 0.15), Color(0.25, 0.35, 0.25), Color(0.5, 0.45, 0.4),
		Color(0.12, 0.12, 0.14), Color(0.6, 0.5, 0.2), Color(0.35, 0.2, 0.4), Color(0.7, 0.7, 0.68)]
	var skins: Array = [Color(0.8, 0.62, 0.5), Color(0.68, 0.5, 0.38), Color(0.56, 0.41, 0.3)]
	var hair: Array = [Color(0.1, 0.08, 0.07), Color(0.3, 0.2, 0.12), Color(0.55, 0.55, 0.55)]
	var strap: Color = Color(0.9, 0.72, 0.12)
	for side in [-1.0, 1.0]:
		for b in BODIES:
			var z0: float = float(b[0])
			var z1: float = float(b[1])
			# tavan tutamak borusu + kayışlar
			_quad(st, side, z0 + 0.2, z1 - 0.2, 2.58, 2.62, 0.008, Color(0.7, 0.72, 0.75))
			var zs: float = z0 + 0.4
			while zs < z1 - 0.3:
				_quad(st, side, zs - 0.03, zs + 0.03, 2.4, 2.58, 0.009, strap)
				zs += 0.7
			# ayakta duranlar (arka sıra, sık)
			var z: float = z0 + 0.15
			while z < z1 - 0.4:
				if rng.randf() < 0.82:
					var sh: Color = shirts[rng.randi() % shirts.size()]
					var sk: Color = skins[rng.randi() % skins.size()]
					var hy: float = rng.randf_range(-0.08, 0.06)
					_quad(st, side, z, z + 0.46, 1.3, 2.0 + hy, 0.01, sh)
					_quad(st, side, z + 0.11, z + 0.35, 2.02 + hy, 2.3 + hy, 0.011, sk)
					_quad(st, side, z + 0.11, z + 0.35, 2.24 + hy, 2.34 + hy, 0.012, hair[rng.randi() % hair.size()])
					if rng.randf() < 0.45:
						_quad(st, side, z + 0.36, z + 0.44, 2.0 + hy, 2.5, 0.012, sh)     # kayışa uzanan kol
				z += rng.randf_range(0.42, 0.58)
			# oturanlar (camın dibinde, kapı önleri boş)
			var zq: float = z0 + 0.3
			while zq < z1 - 0.5:
				var near_door: bool = false
				for dz in DOORS:
					if absf(zq + 0.25 - float(dz)) < HALF + 0.3:
						near_door = true
				if not near_door and rng.randf() < 0.75:
					var sh2: Color = shirts[rng.randi() % shirts.size()]
					var sk2: Color = skins[rng.randi() % skins.size()]
					_quad(st, side, zq + 0.03, zq + 0.5, 1.3, 1.68, 0.016, sh2)
					_quad(st, side, zq + 0.14, zq + 0.39, 1.7, 1.96, 0.017, sk2)
					if rng.randf() < 0.7:
						_quad(st, side, zq + 0.14, zq + 0.39, 1.9, 2.0, 0.018, hair[rng.randi() % hair.size()])
					if rng.randf() < 0.45:
						_quad(st, side, zq + 0.3, zq + 0.44, 1.55, 1.76, 0.019, Color(0.07, 0.07, 0.09))   # telefon
				zq += 0.8
	return st.commit()


# Gece yanan tavan lambası şeridi (camın üst kenarı).
func _lamps() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		for b in BODIES:
			_quad(st, float(side), float(b[0]) + 0.3, float(b[1]) - 0.3, 2.63, 2.68, 0.007, Color.WHITE)
	return st.commit()


# Kapı boşluğundan görünen iç (yalnız bir taraf): koyu iç, zemin, sarı direk, kapıya yığılmış yolcular.
func _inside(seed_i: int, side: float) -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 977 + seed_i * 41 + int(side > 0.0) * 7
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for dz in DOORS:
		var zc: float = float(dz)
		_quad(st, side, zc - HALF, zc + HALF, DOOR_Y0, DOOR_Y1, 0.02, Color(0.09, 0.1, 0.11))
		_quad(st, side, zc - HALF, zc + HALF, DOOR_Y0, DOOR_Y0 + 0.1, 0.024, Color(0.4, 0.4, 0.4))       # zemin
		_quad(st, side, zc - HALF, zc + HALF, DOOR_Y0 - 0.05, DOOR_Y0, 0.03, Color(0.95, 0.78, 0.12))    # sarı eşik
		_quad(st, side, zc - 0.03, zc + 0.03, DOOR_Y0 + 0.1, DOOR_Y1, 0.026, Color(0.9, 0.72, 0.12))     # orta direk
		var n: int = 1 + rng.randi() % 2
		for k in n:
			var zp: float = zc - 0.55 + float(k) * 0.6 + rng.randf_range(0.0, 0.08)
			var sh: Color = Color(rng.randf_range(0.1, 0.6), rng.randf_range(0.1, 0.5), rng.randf_range(0.1, 0.5))
			_quad(st, side, zp, zp + 0.42, DOOR_Y0 + 0.92, DOOR_Y0 + 1.62, 0.028, sh)
			_quad(st, side, zp + 0.04, zp + 0.38, DOOR_Y0 + 0.1, DOOR_Y0 + 0.92, 0.028, Color(0.14, 0.15, 0.2))
			_quad(st, side, zp + 0.09, zp + 0.33, DOOR_Y0 + 1.65, DOOR_Y0 + 1.92, 0.028, Color(0.72, 0.55, 0.42))
			_quad(st, side, zp + 0.09, zp + 0.33, DOOR_Y0 + 1.87, DOOR_Y0 + 1.96, 0.029, Color(0.1, 0.08, 0.07))
		_quad(st, side, zc - HALF - 0.06, zc - HALF, DOOR_Y0, DOOR_Y1 + 0.05, 0.032, Color(0.2, 0.2, 0.22))   # conta
		_quad(st, side, zc + HALF, zc + HALF + 0.06, DOOR_Y0, DOOR_Y1 + 0.05, 0.032, Color(0.2, 0.2, 0.22))
	return st.commit()


# Metrobüsün hangi yanı perona bakıyor (+1/-1) — dünya konumundan, istasyon yerel x'ine göre.
func _face_side(bxf: Transform3D, si: int) -> float:
	var inv: Transform3D = _sinv[si]
	var a: Vector3 = inv * (bxf * Vector3(1.3, 0.0, 0.0))
	var b: Vector3 = inv * (bxf * Vector3(-1.3, 0.0, 0.0))
	return 1.0 if absf(a.x) < absf(b.x) else -1.0


func _process(delta: float) -> void:
	if _wd == null or _wd.main == null or _wd.main.traffic == null:
		return
	var mb = _wd.main.metrobus
	if mb == null or not MB.ENABLED or int(mb._pi) < 0 or mb._st.is_empty():
		for sl0 in _slots:
			(sl0[0] as Node3D).visible = false
		return
	if String(mb._key) != _key:
		_rebuild(mb)
	var tr0 = _wd.main.traffic
	var me: Vector3 = _wd.p3(_wd.main.player.position, 0.0)
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam != null:
		me = cam.global_position
	_lamp_mat.emission_energy_multiplier = lerpf(0.0, 2.4, float(_wd.night_k))
	var cands: Array = []
	var now: Dictionary = {}
	var inside_v: Dictionary = _wd.metrobus_ici.hidden_vehicle() if _wd.metrobus_ici != null else {}   # v106
	for v in preload("res://world/trafik_lod.gd").ozel(tr0):   # v461 kısa liste
		if int(v["path"]) != int(mb._pi):
			continue
		var pose: Array = tr0.pose_of(v)
		var w: Vector3 = _wd.p3(pose[0], 0.0)
		var bxf: Transform3D = Transform3D(TR.tilt(w, _wd.yaw_of(pose[1]), 2.0), w)
		var hold: float = float(v.get("hold", 0.0))
		var si: int = int(v.get("at", -1)) if hold > 0.0 else -1
		var face: float = 0.0
		if si >= 0 and si < _sinv.size():
			face = _face_side(bxf, si)
			if hold > 1.1:
				var wl: Vector3 = (_sinv[si] as Transform3D) * w
				var g: float = signf(wl.x)
				var key: Vector2i = Vector2i(si, 1 if g > 0.0 else 0)
				var doors: Array = []
				for dz in DOORS:
					var dl: Vector3 = (_sinv[si] as Transform3D) * (bxf * Vector3(face * W * 0.5, 0.0, float(dz)))
					doors.append(Vector2(dl.x, dl.z))
				now[key] = {"doors": doors, "el": MB.DWELL - hold}
		var d: float = w.distance_to(me)
		if d < RANGE_M and not (not inside_v.is_empty() and is_same(v, inside_v)):
			cands.append([d, bxf, hold, face])
	cands.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for i in _slots.size():
		_show_slot(_slots[i], cands[i] if i < cands.size() else [])
	if not Game.paused:
		_laf_t = maxf(0.0, _laf_t - delta)
		_doors_events(now, mb)
		_step_people(delta, me)


func _show_slot(sl: Array, c: Array) -> void:
	var root: Node3D = sl[0]
	if c.is_empty():
		root.visible = false
		return
	root.visible = true
	root.transform = c[1]
	var hold: float = c[2]
	var face: float = c[3]
	var op: float = 0.0
	if hold > 0.0 and face != 0.0:
		op = clampf((MB.DWELL - hold) / OPEN_T, 0.0, 1.0) * clampf((hold - 0.3) / OPEN_T, 0.0, 1.0)
	var inners: Array = sl[1]
	(inners[0] as MeshInstance3D).visible = op > 0.0 and face < 0.0
	(inners[1] as MeshInstance3D).visible = op > 0.0 and face > 0.0
	for lf in sl[2]:
		var m: MeshInstance3D = lf
		var k: Vector3 = m.get_meta("k")
		m.visible = op > 0.0 and k.x == face
		if not m.visible:
			continue
		var slide: float = HALF * 0.5 + op * (HALF - 0.08)
		m.position = Vector3(k.x * (W * 0.5 + 0.06), (DOOR_Y0 + DOOR_Y1) * 0.5, k.y + k.z * slide)


# ---------------------------------------------------------------- peron kalabalığı

func _rebuild(mb) -> void:
	_key = String(mb._key)
	if _crowd_root != null:
		_crowd_root.queue_free()
	_crowd_root = Node3D.new()
	_crowd_root.name = "MetrobusPeron"
	add_child(_crowd_root)
	_ppl = {}
	_people = []
	_sxf = []
	_sinv = []
	_open = {}
	var counts: Dictionary = {}
	var ns: int = mb._st.size()
	for si in ns:
		var e: Dictionary = mb._st[si]
		var xf: Transform3D = _station_xf(e)
		_sxf.append(xf)
		_sinv.append(xf.affine_inverse())
		var n: int = CROWD_END if si == 0 or si == ns - 1 else CROWD_N
		for i in n:
			var v: int = int(VARS[(i + si * 5) % VARS.size()])
			var slot: int = int(counts.get(v, 0))
			counts[v] = slot + 1
			var g: float = 1.0 if _rng.randf() < 0.5 else -1.0
			var q: Dictionary = {"si": si, "v": v, "slot": slot, "sd": _rng.randi_range(0, 99999), "g": g,
				"p": Vector3.ZERO, "d": Vector2(g, 0.0), "way": [], "spd": _rng.randf_range(0.9, 1.25),
				"pause": 0.0, "m": IDLE, "t": 0.0, "shown": true}
			if _rng.randf() < 0.75:
				var sp: Vector2 = _spot(g)
				q["p"] = Vector3(sp.x, MB.PLAT_H, sp.y)
				q["t"] = _rng.randf_range(3.0, 12.0)
			else:
				q["m"] = GONE
				q["t"] = _rng.randf_range(2.0, 25.0)
			_people.append(q)
	for vk in counts.keys():
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = PT.build(int(vk))
		mm.instance_count = int(counts[vk])
		for j in mm.instance_count:
			mm.set_instance_transform(j, Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0)))
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = _pmat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_crowd_root.add_child(mmi)
		_ppl[int(vk)] = mm
	for q2 in _people:
		(q2 as Dictionary)["shown"] = true      # ilk karede bir kez yerine konsun / gizlensin


# world/metrobus.gd _build_station ile aynı çerçeve (peron eğimi dahil).
func _station_xf(e: Dictionary) -> Transform3D:
	var c2: Vector2 = e["c"]
	var f2: Vector2 = e["f"]
	var z3: Vector3 = Vector3(f2.x, 0.0, f2.y).normalized()
	var x3: Vector3 = Vector3.UP.cross(z3).normalized()
	var c3: Vector3 = Vector3(c2.x / 8.0, TR.at(c2.x / 8.0, c2.y / 8.0), c2.y / 8.0)
	var slope: float = atan2(TR.at(c3.x + z3.x * 15.0, c3.z + z3.z * 15.0) - TR.at(c3.x - z3.x * 15.0, c3.z - z3.z * 15.0), 30.0)
	var bas0: Basis = Basis(x3, Vector3.UP, z3).rotated(x3, -slope)
	return Transform3D(bas0, c3)


# Peron kenarında (sarı çizginin gerisi) bekleme yeri; saçak direklerinin dibine düşmez.
func _spot(g: float) -> Vector2:
	var p: Vector2 = Vector2(g * 1.5, 15.0)
	for k in 10:
		var x: float = g * _rng.randf_range(1.2, 1.9)
		var z: float = _rng.randf_range(-20.5, 20.5)
		var ok: bool = true
		if absf(absf(x) - 1.75) < 0.3:
			for pz in PILLARS:
				if absf(z - float(pz)) < 0.35:
					ok = false
		if ok:
			return Vector2(x, z)
		p = Vector2(x, z)
	return p


func _stair_y(z: float) -> float:
	return MB.PLAT_H + (MB.DECK_Y + 0.22 - MB.PLAT_H) * clampf((STAIR_FOOT - z) / (STAIR_FOOT - STAIR_TOP), 0.0, 1.0)


func _player_on(mb, si: int) -> bool:
	return not bool(mb.riding) and int(mb._plat_i) == si


func _laf(lines: Array) -> void:
	if _laf_t > 0.0:
		return
	_laf_t = 40.0
	if _rng.randf() < 0.6:
		_wd.main._on_toast(String(lines[_rng.randi() % lines.size()]))


# Kapı açılınca inenler, 1.2 sn sonra binenler; kapı kapanırken yetişemeyenler peronda kalır.
func _doors_events(now: Dictionary, mb) -> void:
	for key in now.keys():
		var k: Vector2i = key
		var st: Dictionary = now[key]
		var prev: Dictionary = _open.get(k, {})
		var doors: Array = st["doors"]
		var g: float = 1.0 if k.y == 1 else -1.0
		if prev.is_empty():
			st["assigned"] = false
			_alight(k.x, g, doors)
		else:
			st["assigned"] = bool(prev["assigned"])
		if not bool(st["assigned"]) and float(st["el"]) > OPEN_T + 1.2:
			st["assigned"] = true
			var any: bool = false
			for q in _people:
				if int(q["si"]) != k.x or int(q["m"]) != IDLE or float(q["g"]) != g:
					continue
				if _rng.randf() < 0.12:
					continue                                     # başka hattı bekliyor (34A, 34Z…)
				var p: Vector3 = q["p"]
				var best: Vector2 = doors[0]
				for dv in doors:
					if absf((dv as Vector2).y - p.z) < absf(best.y - p.z):
						best = dv
				var ex: float = g * (MB.PLAT_W - 0.1)
				q["m"] = BOARD
				q["way"] = [Vector2(g * 1.55, best.y + _rng.randf_range(-0.3, 0.3)), Vector2(ex, best.y + _rng.randf_range(-0.25, 0.25))]
				q["pause"] = _rng.randf_range(0.0, 1.6)
				q["spd"] = _rng.randf_range(1.7, 2.6)              # koşturma
				any = true
			if any and _player_on(mb, k.x):
				_laf(LAF_OPEN)
		now[key] = st
	for key2 in _open.keys():
		if now.has(key2):
			continue
		var k2: Vector2i = key2
		var g2: float = 1.0 if k2.y == 1 else -1.0
		var missed: bool = false
		for q2 in _people:
			if int(q2["si"]) == k2.x and int(q2["m"]) == BOARD and float(q2["g"]) == g2:
				var sp: Vector2 = _spot(g2)
				q2["m"] = WALK
				q2["way"] = [sp]
				q2["spd"] = _rng.randf_range(0.7, 1.0)
				q2["pause"] = _rng.randf_range(0.5, 1.5)
				missed = true
		if missed and _player_on(mb, k2.x):
			_laf_t = 0.0
			_laf(LAF_MISS)
	_open = now


func _alight(si: int, g: float, doors: Array) -> void:
	var n: int = _rng.randi_range(2, 5)
	for q in _people:
		if n <= 0:
			return
		if int(q["si"]) != si or int(q["m"]) != GONE:
			continue
		var dv: Vector2 = doors[_rng.randi() % doors.size()]
		var x0: float = g * (MB.PLAT_W - 0.15)
		q["p"] = Vector3(x0, MB.PLAT_H, dv.y + _rng.randf_range(-0.3, 0.3))
		q["g"] = g
		q["m"] = LEAVE
		q["way"] = [Vector2(g * 1.45, dv.y), Vector2(g * 1.45, STAIR_FOOT + 0.9), Vector2(g * 0.3, STAIR_FOOT + 0.5)]
		q["pause"] = _rng.randf_range(0.0, 0.9)
		q["spd"] = _rng.randf_range(1.1, 1.5)
		n -= 1


func _step_people(delta: float, me: Vector3) -> void:
	var near: Array = []
	for xf in _sxf:
		near.append((xf as Transform3D).origin.distance_to(me) < CROWD_RANGE_M)
	for q in _people:
		var si: int = int(q["si"])
		var m: int = int(q["m"])
		var walking: bool = false
		if m == GONE:
			q["t"] = float(q["t"]) - delta
			if float(q["t"]) <= 0.0:
				var g: float = 1.0 if _rng.randf() < 0.5 else -1.0
				q["g"] = g
				q["m"] = DESC
				q["p"] = Vector3(_rng.randf_range(-0.35, 0.35), _stair_y(STAIR_TOP), STAIR_TOP)
				q["spd"] = _rng.randf_range(0.9, 1.2)
		elif m == CLIMB or m == DESC:
			var p: Vector3 = q["p"]
			var dz: float = -0.75 * float(q["spd"]) * delta if m == CLIMB else 0.75 * float(q["spd"]) * delta
			p.z += dz
			p.y = _stair_y(p.z)
			q["d"] = Vector2(0.0, signf(dz))
			walking = true
			if m == CLIMB and p.z <= STAIR_TOP:
				q["m"] = GONE
				q["t"] = _rng.randf_range(8.0, 30.0)
			elif m == DESC and p.z >= STAIR_FOOT:
				var g3: float = float(q["g"])
				q["m"] = WALK
				q["way"] = [Vector2(g3 * 1.45, STAIR_FOOT + 0.9), _spot(g3)]
			q["p"] = p
		elif m == IDLE:
			q["t"] = float(q["t"]) - delta
			if float(q["t"]) <= 0.0:
				q["t"] = _rng.randf_range(6.0, 18.0)
				if _rng.randf() < 0.35:
					var p2: Vector3 = q["p"]                   # sabırsızlanıp birkaç adım kayar
					var nz: float = clampf(p2.z + _rng.randf_range(-3.0, 3.0), -20.5, 20.5)
					q["m"] = WALK
					q["way"] = [Vector2(float(q["g"]) * _rng.randf_range(1.2, 1.9), nz)]
					q["spd"] = _rng.randf_range(0.6, 0.9)
				else:
					q["d"] = Vector2(float(q["g"]), _rng.randf_range(-0.8, 0.8)).normalized()   # yola, metrobüs geliyor mu
		else:
			walking = _follow(q, delta)
		if not bool(near[si]):
			if bool(q["shown"]):
				_hide(q)
			continue
		if int(q["m"]) == GONE:
			if bool(q["shown"]):
				_hide(q)
			continue
		_draw(q, walking)


# Yol noktalarını izler; yürüyorsa true. Bitince moda göre sonraki duruma geçer.
func _follow(q: Dictionary, delta: float) -> bool:
	if float(q["pause"]) > 0.0:
		q["pause"] = float(q["pause"]) - delta
		return false
	var way: Array = q["way"]
	var p: Vector3 = q["p"]
	if way.is_empty():
		_arrive(q)
		return false
	var t: Vector2 = way[0]
	var cur: Vector2 = Vector2(p.x, p.z)
	var to: Vector2 = t - cur
	var stepm: float = float(q["spd"]) * delta
	if to.length() <= stepm:
		cur = t
		way.remove_at(0)
	else:
		cur += to.normalized() * stepm
	if to.length() > 0.001:
		q["d"] = to.normalized()
	q["p"] = Vector3(cur.x, p.y, cur.y)
	return true


func _arrive(q: Dictionary) -> void:
	var m: int = int(q["m"])
	if m == BOARD:
		q["m"] = GONE
		q["t"] = _rng.randf_range(10.0, 35.0)
	elif m == LEAVE:
		q["m"] = CLIMB
	else:
		q["m"] = IDLE
		q["t"] = _rng.randf_range(4.0, 14.0)
		var p: Vector3 = q["p"]
		q["g"] = 1.0 if p.x >= 0.0 else -1.0
		q["d"] = Vector2(float(q["g"]), 0.0)


func _hide(q: Dictionary) -> void:
	q["shown"] = false
	var mm: MultiMesh = _ppl[int(q["v"])]
	mm.set_instance_transform(int(q["slot"]), Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0)))


func _draw(q: Dictionary, walking: bool) -> void:
	q["shown"] = true
	var mm: MultiMesh = _ppl[int(q["v"])]
	var d: Vector2 = q["d"]
	var b: Basis = Basis(Vector3.UP, atan2(-d.x, -d.y))     # model -Z'ye bakar (yerel x,z)
	var sc: float = PT.scale_of(int(q["v"]))
	if sc != 1.0:
		b = b.scaled(Vector3(sc, sc, sc))
	var xf: Transform3D = _sxf[int(q["si"])]
	var pp: Vector3 = q["p"]
	mm.set_instance_transform(int(q["slot"]), xf * Transform3D(b, pp))
	var sd: int = int(q["sd"])
	var th: int = (sd / 60) % 20
	if (int(q["v"]) == 2 or int(q["v"]) == 3) and sd % 5 != 0:
		th = 12 + th % 4                                     # teyze/amca: gri saç
	var a: float = float(sd % 100) / 200.0 + (0.5 if walking else 0.0)
	mm.set_instance_custom_data(int(q["slot"]), Color(float(sd % 10) / 255.0, float((sd / 10) % 6) / 255.0, float(th) / 255.0, a))
