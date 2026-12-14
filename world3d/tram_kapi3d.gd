extends Node3D
# v62 U1b T1 tramvay ayrıntısı: oyuncuya yakın (≤ RANGE_M) en çok POOL tramvayın üstüne bindirilen katman.
#   * Camlarda yolcu siluetleri: oturan (baş + omuz) ve ayakta tutunan yolcular, sarı tutunma direkleri.
#   * Durakta (vehicles "hold") 4 çift kapı açılır: kanatlar yana kayar, arkada iç görünüm (koyu boşluk,
#     sarı direk, gri zemin, kapıda bekleyen yolcu). Kalkmadan önce kapanır.
# Tramvay gövdesi MultiMesh'te (world3d VEH_KINDS "tram"); bu katman aynı dönüşümü (TR.tilt) kullanır.
# v107: gövde eklemli (world3d/tramvay3d.gd) → yolcular, iç ve kapılar modül modül ayrı köklerde; her kök kendi
# modülünün dönüşümünü alır (TV3.module_xf), kurpta gövdeyle birlikte kıvrılır.
# KAPATMA: ENABLED = false → tramvaylar v61'deki gibi düz gövde.

const ENABLED: bool = true
const POOL: int = 4
const RANGE_M: float = 110.0
const W: float = 2.65                        # vehicle_mesh.tram genişliği (T1)
const DOORS: Array = [-10.5, -3.5, 3.5, 10.5]
const HALF: float = 0.6                      # kapı yarı genişliği
const DOOR_Y0: float = 0.35
const DOOR_Y1: float = 2.75
const OPEN_T: float = 0.7                    # açılma/kapanma süresi (sn)
const TV = preload("res://world/tramvay.gd")
const TR = preload("res://world3d/terrain3d.gd")
const TV3 = preload("res://world3d/tramvay3d.gd")

var _wd = null
var _slots: Array = []                       # [kök, iç görünüm MeshInstance3D, kanatlar Array]
var _mat: StandardMaterial3D
var _leaf_mesh: BoxMesh
var _leaf_mat: StandardMaterial3D
var _zoff: float = 0.0                       # v107: mesh kurulurken modül merkezi (gövde planı z → modül yereli)


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_leaf_mesh = BoxMesh.new()
	_leaf_mesh.size = Vector3(0.05, DOOR_Y1 - DOOR_Y0, HALF)
	_leaf_mat = StandardMaterial3D.new()
	_leaf_mat.albedo_color = Color(0.22, 0.3, 0.34)
	_leaf_mat.roughness = 0.2
	_leaf_mat.metallic = 0.2
	for i in POOL:
		var root: Node3D = Node3D.new()
		root.visible = false
		add_child(root)
		var mods: Array = []                     # [modül kökü, iç MeshInstance3D, kanatlar]
		for mi in TV3.MODS.size():
			var md: Array = TV3.MODS[mi]
			var za: float = float(md[0])
			var zb: float = float(md[1])
			_zoff = (za + zb) * 0.5
			var mr: Node3D = Node3D.new()
			root.add_child(mr)
			var pas: MeshInstance3D = MeshInstance3D.new()
			pas.mesh = _passengers(i * 7 + mi, za, zb)
			pas.material_override = _mat
			pas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mr.add_child(pas)
			var inner: MeshInstance3D = MeshInstance3D.new()
			inner.mesh = _inside(i * 7 + mi, za, zb)
			inner.material_override = _mat
			inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			inner.visible = false
			mr.add_child(inner)
			var leaves: Array = []
			for side in [-1.0, 1.0]:
				for dz in DOORS:
					if float(dz) < za or float(dz) > zb:
						continue
					for half in [-1.0, 1.0]:
						var lf: MeshInstance3D = MeshInstance3D.new()
						lf.mesh = _leaf_mesh
						lf.material_override = _leaf_mat
						lf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						lf.visible = false
						lf.set_meta("k", Vector3(float(side), float(dz) - _zoff, float(half)))
						mr.add_child(lf)
						leaves.append(lf)
			mods.append([mr, inner, leaves])
		_zoff = 0.0
		_slots.append([root, mods])


func _quad(st: SurfaceTool, side: float, z0: float, z1: float, y0: float, y1: float, out: float, col: Color) -> void:
	var x: float = side * (W * 0.5 + out)
	z0 -= _zoff
	z1 -= _zoff
	st.set_color(col)
	st.set_normal(Vector3(side, 0.0, 0.0))
	st.add_vertex(Vector3(x, y0, z0))
	st.add_vertex(Vector3(x, y0, z1))
	st.add_vertex(Vector3(x, y1, z1))
	st.add_vertex(Vector3(x, y0, z0))
	st.add_vertex(Vector3(x, y1, z1))
	st.add_vertex(Vector3(x, y1, z0))


# Cam bandında (y 1.6-2.8) yolcu siluetleri: camın hemen önünde boyanmış koyu-renkli şekiller.
func _passengers(seed_i: int, za: float, zb: float) -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4111 + seed_i * 97
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shirts: Array = [Color(0.2, 0.25, 0.4), Color(0.45, 0.15, 0.15), Color(0.25, 0.35, 0.25), Color(0.5, 0.45, 0.4), Color(0.12, 0.12, 0.14), Color(0.6, 0.5, 0.2)]
	var skins: Array = [Color(0.78, 0.6, 0.48), Color(0.66, 0.48, 0.36), Color(0.55, 0.4, 0.3)]
	var hair: Color = Color(0.1, 0.08, 0.07)
	var pole: Color = Color(0.85, 0.7, 0.1)
	for side in [-1.0, 1.0]:
		var z: float = maxf(-14.2, za + 0.15)
		while z < minf(14.0, zb - 0.55):
			var near_door: bool = false
			for dz in DOORS:
				if absf(z - float(dz)) < HALF + 0.35:
					near_door = true
			if near_door:
				# kapı önünde ayakta tutunan yolcu ya da boş direk
				_quad(st, side, z - 0.03, z + 0.03, 1.55, 2.8, 0.012, pole)
				if rng.randf() < 0.55:
					var sh: Color = shirts[rng.randi() % shirts.size()]
					var sk: Color = skins[rng.randi() % skins.size()]
					_quad(st, side, z + 0.08, z + 0.5, 1.55, 2.25, 0.014, sh)
					_quad(st, side, z + 0.17, z + 0.41, 2.28, 2.56, 0.014, sk)
					_quad(st, side, z + 0.17, z + 0.41, 2.5, 2.6, 0.016, hair)
					_quad(st, side, z + 0.42, z + 0.5, 2.25, 2.62, 0.016, sh)      # direğe uzanan kol
				z += 1.25
				continue
			if rng.randf() < 0.62:
				# oturan yolcu: omuz bandı + baş (koltuk arkası camın altında kalır)
				var sh2: Color = shirts[rng.randi() % shirts.size()]
				var sk2: Color = skins[rng.randi() % skins.size()]
				_quad(st, side, z + 0.05, z + 0.5, 1.55, 1.92, 0.012, sh2)
				_quad(st, side, z + 0.15, z + 0.4, 1.95, 2.22, 0.012, sk2)
				if rng.randf() < 0.7:
					_quad(st, side, z + 0.15, z + 0.4, 2.15, 2.26, 0.014, hair)
				if rng.randf() < 0.3:
					_quad(st, side, z + 0.32, z + 0.46, 1.8, 2.02, 0.016, Color(0.08, 0.08, 0.1))   # telefona bakan
			z += 0.75
	return st.commit()


# Kapı boşluğundan görünen iç: koyu boşluk, gri zemin, sarı direk, kapıda yolcu (yalnız kapı açıkken).
func _inside(seed_i: int, za: float, zb: float) -> ArrayMesh:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 733 + seed_i * 31
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		for dz in DOORS:
			if float(dz) < za or float(dz) > zb:
				continue
			var zc: float = float(dz)
			_quad(st, side, zc - HALF, zc + HALF, DOOR_Y0, DOOR_Y1, 0.02, Color(0.1, 0.11, 0.12))
			_quad(st, side, zc - HALF, zc + HALF, DOOR_Y0, DOOR_Y0 + 0.12, 0.024, Color(0.45, 0.45, 0.43))   # zemin
			_quad(st, side, zc - HALF, zc + HALF, DOOR_Y0 - 0.06, DOOR_Y0, 0.03, Color(0.9, 0.75, 0.1))     # sarı eşik
			_quad(st, side, zc + 0.25, zc + 0.3, DOOR_Y0 + 0.1, DOOR_Y1, 0.026, Color(0.85, 0.7, 0.1))       # direk
			if rng.randf() < 0.6:
				var sh: Color = Color(rng.randf_range(0.1, 0.6), rng.randf_range(0.1, 0.5), rng.randf_range(0.1, 0.5))
				_quad(st, side, zc - 0.4, zc + 0.0, DOOR_Y0 + 0.95, DOOR_Y0 + 1.65, 0.028, sh)
				_quad(st, side, zc - 0.36, zc - 0.04, DOOR_Y0 + 0.12, DOOR_Y0 + 0.95, 0.028, Color(0.15, 0.15, 0.2))
				_quad(st, side, zc - 0.32, zc - 0.08, DOOR_Y0 + 1.68, DOOR_Y0 + 1.95, 0.028, Color(0.7, 0.53, 0.4))
			# kapı çerçevesi (gövde rengi koyu gri conta)
			_quad(st, side, zc - HALF - 0.06, zc - HALF, DOOR_Y0, DOOR_Y1 + 0.05, 0.032, Color(0.2, 0.2, 0.22))
			_quad(st, side, zc + HALF, zc + HALF + 0.06, DOOR_Y0, DOOR_Y1 + 0.05, 0.032, Color(0.2, 0.2, 0.22))
	return st.commit()


func _process(_d: float) -> void:
	if _wd == null or _wd.main == null or _wd.main.traffic == null:
		return
	var tr0 = _wd.main.traffic
	var me: Vector3 = _wd.p3(_wd.main.player.position, 0.0)
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam != null:
		me = cam.global_position                     # tramvaydayken oyuncu gizli: kameraya göre
	var cands: Array = []
	for v in preload("res://world/trafik_lod.gd").ozel(tr0):   # v461 kısa liste
		var p: Dictionary = tr0.paths[int(v["path"])]
		if String(p["id"]) != TV.PATH_ID:
			continue
		if _wd.tram3d != null and not _wd.tram3d.hide_v.is_empty() and is_same(v, _wd.tram3d.hide_v):
			continue                                 # v140: içinden bakılan tramvayın siluet/kanatları tramvay_ici3d'de
		var pose: Array = tr0.pose_of(v)
		var w: Vector3 = _wd.p3(pose[0], 0.0)
		var d: float = w.distance_to(me)
		if d < RANGE_M:
			cands.append([d, v, float(v.get("hold", 0.0))])
	cands.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for i in _slots.size():
		var sl: Array = _slots[i]
		var root: Node3D = sl[0]
		if i >= cands.size():
			root.visible = false
			continue
		var c: Array = cands[i]
		var v2: Dictionary = c[1]
		root.visible = true
		var hold: float = c[2]
		var op: float = 0.0
		if hold > 0.0:
			op = clampf((TV.DWELL - hold) / OPEN_T, 0.0, 1.0) * clampf((hold - 0.3) / OPEN_T, 0.0, 1.0)
		var mods: Array = sl[1]
		for mi in mods.size():
			var md: Array = mods[mi]
			(md[0] as Node3D).transform = TV3.module_xf(_wd, tr0, v2, mi)   # v107: modül kendi kurp konumunda
			(md[1] as MeshInstance3D).visible = op > 0.0
			for lf in md[2]:
				var m: MeshInstance3D = lf
				m.visible = op > 0.0
				if op <= 0.0:
					continue
				var k: Vector3 = m.get_meta("k")
				var slide: float = HALF * 0.5 + op * (HALF - 0.08)
				m.position = Vector3(k.x * (W * 0.5 + 0.06), (DOOR_Y0 + DOOR_Y1) * 0.5, k.y + k.z * slide)
