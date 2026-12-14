extends Node3D
# v89 U4c-e: Cadde otobüslerinde kapılar ve yolcular.
#   * Yakındaki en çok POOL otobüsün (vehicles BUS_SRC, world/otobus_hatti.gd hatları) camlarında oturan/ayakta
#     yolcu siluetleri, tutunma borusu, gece tavan lambası.
#   * Durakta ("hold" + "bus_at") DURAĞA BAKAN yandaki ön ve orta kapı açılır (çift kanat dışa kayar), kapı
#     boşluğunda iç, sarı direk, kart okuyucu ve kapıdaki yolcu görünür.
#   * Kapı açılınca 1-3 yolcu orta kapıdan inip kaldırıma doğru yürür, sonra kalabalığa karışır (gizlenir).
# Mantık otobus_hatti.stops ve araç durumunu yalnız okur. KAPATMA: ENABLED = false → v88'deki düz gövde.

const ENABLED: bool = true
const OH = preload("res://world/otobus_hatti.gd")
const Veh = preload("res://world/vehicles.gd")
const TR = preload("res://world3d/terrain3d.gd")
const PT = preload("res://world3d/people_types.gd")
const POOL: int = 3
const RANGE_M: float = 110.0
const W: float = 2.55                         # vehicle_mesh.bus genişliği
const L: float = 12.0
const DOORS: Array = [-5.25, 0.95]            # ön kapı (ön tekerin önü), orta kapı
const HALF: float = 0.62
const DOOR_Y0: float = 0.32
const DOOR_Y1: float = 2.68
const OPEN_T: float = 0.6
const WALKERS: int = 8
const VARS: Array = [4, 2, 3, 0, 6, 4, 2, 5]

var _wd = null
var _slots: Array = []                        # [root, inners[2], leaves[]]
var _mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _leaf_mesh: BoxMesh
var _leaf_mat: StandardMaterial3D
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _seen: Dictionary = {}                    # araç kimliği → bu duraklamada yolcu indi mi
var _walk: Array = []                         # {p: Vector3, d: Vector3, t, v, slot}
var _ppl: Dictionary = {}                     # varyant → MultiMesh
var _free: Dictionary = {}                    # varyant → boş slot listesi


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 6702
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
	_leaf_mat.albedo_color = Color(0.25, 0.3, 0.33)
	_leaf_mat.roughness = 0.2
	_leaf_mat.metallic = 0.3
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
	# inen yolcular: varyant başına küçük MultiMesh
	var pmat: ShaderMaterial = ShaderMaterial.new()
	pmat.shader = preload("res://world3d/people.gdshader")
	var counts: Dictionary = {}
	for k in WALKERS:
		var vk: int = int(VARS[k % VARS.size()])
		counts[vk] = int(counts.get(vk, 0)) + 1
	for vk2 in counts.keys():
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = PT.build(int(vk2))
		mm.instance_count = int(counts[vk2])
		var fl: Array = []
		for j in mm.instance_count:
			mm.set_instance_transform(j, _hidden_xf())
			fl.append(j)
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = pmat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 160.0
		add_child(mmi)
		_ppl[int(vk2)] = mm
		_free[int(vk2)] = fl


func _hidden_xf() -> Transform3D:
	return Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0))


# ---------------------------------------------------------------- gövde katmanı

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


func _near_door(z: float, pad: float) -> bool:
	for dz in DOORS:
		if absf(z - float(dz)) < HALF + pad:
			return true
	return false


# Cam bandında (y 1.2-2.7): oturanlar (pencere dibi), orta kapı önünde ayaktakiler, tavan borusu.
func _passengers(seed_i: int) -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4431 + seed_i * 97
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shirts: Array = [Color(0.2, 0.25, 0.4), Color(0.45, 0.15, 0.15), Color(0.25, 0.35, 0.25), Color(0.5, 0.45, 0.4),
		Color(0.12, 0.12, 0.14), Color(0.6, 0.5, 0.2), Color(0.35, 0.2, 0.4), Color(0.7, 0.7, 0.68)]
	var skins: Array = [Color(0.8, 0.62, 0.5), Color(0.68, 0.5, 0.38), Color(0.56, 0.41, 0.3)]
	var hair: Array = [Color(0.1, 0.08, 0.07), Color(0.3, 0.2, 0.12), Color(0.55, 0.55, 0.55)]
	for side in [-1.0, 1.0]:
		var sd: float = float(side)
		_quad(st, sd, -L * 0.5 + 1.2, L * 0.5 - 0.4, 2.5, 2.54, 0.008, Color(0.72, 0.74, 0.76))     # tutunma borusu
		var zq: float = -L * 0.5 + 1.6                       # şoför arkası
		while zq < L * 0.5 - 0.6:
			if not _near_door(zq + 0.25, 0.25) and rng.randf() < 0.7:
				var sh: Color = shirts[rng.randi() % shirts.size()]
				_quad(st, sd, zq + 0.03, zq + 0.5, 1.2, 1.6, 0.012, sh)
				_quad(st, sd, zq + 0.14, zq + 0.39, 1.62, 1.88, 0.013, skins[rng.randi() % skins.size()])
				if rng.randf() < 0.75:
					_quad(st, sd, zq + 0.14, zq + 0.39, 1.82, 1.92, 0.014, hair[rng.randi() % hair.size()])
				if rng.randf() < 0.3:
					_quad(st, sd, zq + 0.3, zq + 0.44, 1.45, 1.66, 0.015, Color(0.07, 0.07, 0.09))   # telefon
			zq += 0.85
		# orta kapı çevresinde ayakta duranlar (cam arkasında, kapının iki yanı)
		for k in 3:
			if rng.randf() < 0.65:
				var z: float = float(DOORS[1]) + HALF + 0.15 + float(k) * 0.5
				var hy: float = rng.randf_range(-0.06, 0.06)
				var sh2: Color = shirts[rng.randi() % shirts.size()]
				_quad(st, sd, z, z + 0.44, 1.2, 1.95 + hy, 0.01, sh2)
				_quad(st, sd, z + 0.1, z + 0.34, 1.97 + hy, 2.24 + hy, 0.011, skins[rng.randi() % skins.size()])
				_quad(st, sd, z + 0.34, z + 0.42, 1.95 + hy, 2.48, 0.012, sh2)                       # boruya uzanan kol
	# şoför (sol ön camda)
	_quad(st, -1.0, -L * 0.5 + 0.5, -L * 0.5 + 1.0, 1.25, 1.65, 0.012, Color(0.3, 0.38, 0.55))
	_quad(st, -1.0, -L * 0.5 + 0.6, -L * 0.5 + 0.9, 1.67, 1.92, 0.013, skins[0])
	return st.commit()


func _lamps() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		_quad(st, float(side), -L * 0.5 + 0.8, L * 0.5 - 0.5, 2.6, 2.66, 0.007, Color.WHITE)
	return st.commit()


# Kapı boşluğundan görünen iç (yalnız bir yan): koyu iç, basamak, sarı direk, kapıdaki yolcu.
func _inside(seed_i: int, side: float) -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 311 + seed_i * 17 + int(side > 0.0) * 5
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for dz in DOORS:
		var zc: float = float(dz)
		_quad(st, side, zc - HALF, zc + HALF, DOOR_Y0, DOOR_Y1, 0.02, Color(0.08, 0.09, 0.1))
		_quad(st, side, zc - HALF, zc + HALF, DOOR_Y0, DOOR_Y0 + 0.08, 0.024, Color(0.38, 0.38, 0.38))   # basamak
		_quad(st, side, zc - HALF, zc + HALF, DOOR_Y0 - 0.04, DOOR_Y0, 0.03, Color(0.95, 0.78, 0.12))    # sarı eşik
		_quad(st, side, zc - 0.03, zc + 0.03, DOOR_Y0 + 0.08, DOOR_Y1, 0.026, Color(0.9, 0.72, 0.12))    # direk
		if zc < 0.0:
			_quad(st, side, zc + 0.2, zc + 0.5, 1.0, 1.35, 0.025, Color(0.15, 0.4, 0.6))                    # kart okuyucu
		elif rng.randf() < 0.85:
			var zp: float = zc - 0.5 + rng.randf_range(0.0, 0.15)
			var sh: Color = Color(rng.randf_range(0.1, 0.6), rng.randf_range(0.1, 0.5), rng.randf_range(0.1, 0.5))
			_quad(st, side, zp, zp + 0.42, DOOR_Y0 + 0.9, DOOR_Y0 + 1.6, 0.028, sh)
			_quad(st, side, zp + 0.04, zp + 0.38, DOOR_Y0 + 0.08, DOOR_Y0 + 0.9, 0.028, Color(0.14, 0.15, 0.2))
			_quad(st, side, zp + 0.09, zp + 0.33, DOOR_Y0 + 1.63, DOOR_Y0 + 1.9, 0.028, Color(0.72, 0.55, 0.42))
		_quad(st, side, zc - HALF - 0.06, zc - HALF, DOOR_Y0, DOOR_Y1 + 0.04, 0.032, Color(0.2, 0.2, 0.22))
		_quad(st, side, zc + HALF, zc + HALF + 0.06, DOOR_Y0, DOOR_Y1 + 0.04, 0.032, Color(0.2, 0.2, 0.22))
	return st.commit()


# ---------------------------------------------------------------- döngü

func _process(delta: float) -> void:
	if _wd == null or _wd.main == null or _wd.main.traffic == null:
		return
	var oh = _wd.main.otobus
	if oh == null or not OH.ENABLED or oh.stops.is_empty():
		for sl0 in _slots:
			(sl0[0] as Node3D).visible = false
		return
	var tr0 = _wd.main.traffic
	var me: Vector3 = _wd.p3(_wd.main.player.position, 0.0)
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam != null:
		me = cam.global_position
	_lamp_mat.emission_energy_multiplier = lerpf(0.0, 2.2, float(_wd.night_k))
	var cands: Array = []
	var riding_v: Dictionary = oh._veh if bool(oh.riding) else {}
	var inside_v: Dictionary = _wd.otobus_ici.hidden_vehicle() if _wd.otobus_ici != null else {}
	for v in preload("res://world/trafik_lod.gd").ozel(tr0):   # v461 kısa liste
		if Rect2(v["src"]) != Veh.BUS_SRC:
			continue
		if not inside_v.is_empty() and is_same(v, inside_v):
			continue                              # v95: içeriden bakılan otobüste siluet/kapı katmanı çizilmez
		var pose: Array = tr0.pose_of(v)
		var w: Vector3 = _wd.p3(pose[0], 0.0)
		var d: float = w.distance_to(me)
		if d > RANGE_M:
			continue
		var bxf: Transform3D = Transform3D(TR.tilt(w, _wd.yaw_of(pose[1]), 2.0), w)
		var hold: float = float(v.get("hold", 0.0))
		var si: int = int(v.get("bus_at", -1)) if hold > 0.0 else -1
		var face: float = 0.0
		if si >= 0 and si < oh.stops.size():
			var sp: Vector3 = _wd.p3(Vector2(oh.stops[si]["p"]), 0.0)
			face = 1.0 if (bxf.affine_inverse() * sp).x >= 0.0 else -1.0
		cands.append([d, bxf, hold, face, v, si])
	cands.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for i in _slots.size():
		_show_slot(_slots[i], cands[i] if i < cands.size() else [])
	if Game.paused:
		return
	# yolcu indirme: duraklamanın başında bir kez
	var live: Dictionary = {}
	for c in cands:
		var v2: Dictionary = c[4]
		var key: int = int(v2.get("uid", -1))
		if key < 0:
			key = _rng.randi() % 1000000
			v2["uid"] = key
		live[key] = true
		var hold2: float = float(c[2])
		if hold2 <= 0.0:
			_seen.erase(key)
			continue
		if float(c[3]) == 0.0 or _seen.has(key) or is_same(v2, riding_v):
			continue
		if OH.DWELL - hold2 > OPEN_T:
			_seen[key] = true
			var n: int = 1 + _rng.randi() % 3
			for k in n:
				_spawn_walker(c[1], float(c[3]), k)
	for k2 in _seen.keys():
		if not live.has(k2):
			_seen.erase(k2)
	_step_walkers(delta)


func _show_slot(sl: Array, c: Array) -> void:
	var root: Node3D = sl[0]
	if c.is_empty():
		root.visible = false
		return
	root.visible = true
	var hold: float = c[2]
	var face: float = c[3]
	var op: float = 0.0
	if hold > 0.0 and face != 0.0:
		op = clampf((OH.DWELL - hold) / OPEN_T, 0.0, 1.0) * clampf((hold - 0.2) / OPEN_T, 0.0, 1.0)
	root.transform = c[1]
	var inners: Array = sl[1]
	(inners[0] as MeshInstance3D).visible = op > 0.0 and face < 0.0
	(inners[1] as MeshInstance3D).visible = op > 0.0 and face > 0.0
	for lf in sl[2]:
		var m: MeshInstance3D = lf
		var k: Vector3 = m.get_meta("k")
		m.visible = op > 0.0 and k.x == face
		if not m.visible:
			continue
		# kanatlar önce dışa çıkar, sonra yana kayar (Citaro tipi kayar-itmeli kapı)
		var out: float = minf(op * 2.0, 1.0) * 0.12
		var slide: float = HALF * 0.5 + maxf(op * 2.0 - 1.0, 0.0) * (HALF - 0.1)
		m.position = Vector3(k.x * (W * 0.5 + 0.05 + out), (DOOR_Y0 + DOOR_Y1) * 0.5, k.y + k.z * slide)


# ---------------------------------------------------------------- inen yolcular

func _spawn_walker(bxf: Transform3D, face: float, k: int) -> void:
	var vk: int = int(VARS[_rng.randi() % VARS.size()])
	var fl: Array = _free.get(vk, [])
	if fl.is_empty():
		for key in _free.keys():
			if not (_free[key] as Array).is_empty():
				vk = int(key)
				fl = _free[key]
				break
	if fl.is_empty():
		return
	var slot: int = int(fl.pop_back())
	var door: Vector3 = bxf * Vector3(face * (W * 0.5 + 0.3), 0.0, float(DOORS[1]) + _rng.randf_range(-0.3, 0.3))
	var out: Vector3 = (bxf.basis * Vector3(face, 0.0, 0.0)).normalized()
	var along: Vector3 = (bxf.basis * Vector3(0.0, 0.0, 1.0 if _rng.randf() < 0.5 else -1.0)).normalized()
	_walk.append({"p": door, "o": out, "a": along, "t": -float(k) * 0.9, "v": vk, "slot": slot, "sd": _rng.randi() % 600})


func _step_walkers(delta: float) -> void:
	var keep: Array = []
	for q in _walk:
		var t: float = float(q["t"]) + delta
		q["t"] = t
		var mm: MultiMesh = _ppl[int(q["v"])]
		if t < 0.0:
			keep.append(q)                                    # kapıda sırasını bekliyor (görünmez)
			continue
		if t > 9.0:
			mm.set_instance_transform(int(q["slot"]), _hidden_xf())
			(_free[int(q["v"])] as Array).append(int(q["slot"]))
			continue
		# önce kaldırıma 2.6 m dışa, sonra kaldırım boyunca yürü
		var o: Vector3 = q["o"]
		var a: Vector3 = q["a"]
		var out_d: float = minf(t * 1.3, 2.6)
		var along_d: float = maxf(t * 1.3 - 2.6, 0.0)
		var p: Vector3 = Vector3(q["p"]) + o * out_d + a * along_d
		p.y = TR.at(p.x, p.z) + (0.15 if out_d > 1.0 else 0.0)
		var dirv: Vector3 = o if out_d < 2.6 else a
		var b: Basis = Basis(Vector3.UP, atan2(-dirv.x, -dirv.z))
		var sc: float = PT.scale_of(int(q["v"]))
		if sc != 1.0:
			b = b.scaled(Vector3(sc, sc, sc))
		mm.set_instance_transform(int(q["slot"]), Transform3D(b, p))
		var sd: int = int(q["sd"])
		var a2: float = float(sd % 100) / 200.0 + 0.5
		mm.set_instance_custom_data(int(q["slot"]), Color(float(sd % 10) / 255.0, float((sd / 10) % 6) / 255.0, float((sd / 60) % 12) / 255.0, a2))
		keep.append(q)
	_walk = keep
