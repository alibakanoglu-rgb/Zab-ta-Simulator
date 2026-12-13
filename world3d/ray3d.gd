extends Node3D
# v104 ACİL: Tramvay rayları eğriyi izler.
# Eskiden raylar city3d'de karo başına düz (yalnız yatay ya da dikey) iki çubuktu: çapraz hatta merdiven gibi
# görünüyor, tramvayın gittiği çizgiyle örtüşmüyordu. Artık raylar doğrudan tramvay hattının (traffic.paths,
# routes.json'daki kurplu eğri) üstüne çizilir:
#   * T1 (ray1) çift hat: yöne göre sağdaki ray (eksenden ±1.75 m, vehicles.gd ray1 şeridi), aralarında ve
#     çevresinde koyu granit ray yatağı, kenarda açık taş bordür çizgisi.
#   * T2 İstiklal / T3 Moda nostaljik hatları tek ray, taş döşemeye gömülü.
#   * Gömülü oluklu ray: çelik üst yüz + yanında koyu oluk. Yokuşta zemine oturur (terrain3d.at).
# 120 m'lik parçalar, 260 m'den uzakta çizilmez, gölge atmaz (v22 LOD kuralı).
# KAPATMA: ENABLED = false → city3d'nin karo başına eski rayları geri gelir.

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const LINES: Dictionary = {"ray1": [14.0, -14.0], "ray6": [0.0], "ray7": [0.0]}   # yol id → ray eksenleri (px; + hat yönünün sağı)
const BED: Dictionary = {"ray1": 3.2, "ray6": 1.55, "ray7": 1.55}          # yatak yarı genişliği (m)
const STEP_PX: float = 16.0                 # 2 m örnek aralığı (kurp yarıçapı ≥ 15 m)
const CHUNK: int = 60                       # örnek / parça (120 m)
const GAUGE: float = 0.7175                 # yarım ray açıklığı (1435 mm)
const Y_BED: float = 0.018
const Y_RAIL: float = 0.032

var _wd = null
var _key: String = ""
var _root: Node3D
var _bed_mat: StandardMaterial3D
var _rail_mat: StandardMaterial3D


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_bed_mat = StandardMaterial3D.new()
	_bed_mat.vertex_color_use_as_albedo = true
	_bed_mat.roughness = 0.9
	_bed_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_rail_mat = StandardMaterial3D.new()
	_rail_mat.vertex_color_use_as_albedo = true
	_rail_mat.roughness = 0.3
	_rail_mat.metallic = 0.7
	_rail_mat.cull_mode = BaseMaterial3D.CULL_DISABLED


func _process(_d: float) -> void:
	if _wd == null or _wd.main == null or _wd.main.traffic == null:
		return
	var tr0 = _wd.main.traffic
	var key: String = "%s|%d" % [Game.region, tr0.paths.size()]
	if key == _key:
		return
	_key = key
	if _root != null:
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "Raylar"
	add_child(_root)
	for p in tr0.paths:
		var pd: Dictionary = p
		var id: String = String(pd.get("id", ""))
		if String(pd["kind"]) != "ray" or not LINES.has(id):
			continue
		_build_line(tr0, pd, LINES[id], float(BED[id]))


func _h(x: float, z: float) -> float:
	return TR.at(x, z)


# Eğri üstünde, yana (m) kaydırılmış nokta; yükseklik zeminden.
func _off(c: Vector2, n: Vector2, side_m: float, y: float) -> Vector3:
	var q: Vector2 = c / 8.0 + n * side_m
	return Vector3(q.x, _h(q.x, q.y) + y, q.y)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	# a-b önceki kesit (sol, sağ), c-d sonraki kesit (sol, sağ); üst yüz
	st.set_color(col)
	st.set_normal(Vector3.UP)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(d)


func _strip(st: SurfaceTool, c0: Vector2, n0: Vector2, c1: Vector2, n1: Vector2, s0: float, s1: float, y: float, col: Color) -> void:
	_quad(st, _off(c0, n0, s0, y), _off(c0, n0, s1, y), _off(c1, n1, s0, y), _off(c1, n1, s1, y), col)


func _build_line(tr0, p: Dictionary, axes: Array, bed_half: float) -> void:
	var ln: float = float(p["len"])
	var n: int = int(ln / STEP_PX) + 1
	var cs: Array = []
	var ns: Array = []
	for i in n + 1:
		var s: float = minf(float(i) * STEP_PX, ln)
		var smp: Array = tr0._sample(p, s)
		var sd: Vector2 = smp[1]
		cs.append(smp[0])
		ns.append(Vector2(sd.y, -sd.x))                 # +lane yönü (pose_of: dir=+sd için sağ)
	var granite: Color = Color(0.3, 0.3, 0.31)
	var curb: Color = Color(0.62, 0.6, 0.56)
	var steel: Color = Color(0.66, 0.67, 0.7)
	var groove: Color = Color(0.08, 0.08, 0.08)
	var i0: int = 0
	while i0 < n:
		var i1: int = mini(i0 + CHUNK, n)
		var sb: SurfaceTool = SurfaceTool.new()
		sb.begin(Mesh.PRIMITIVE_TRIANGLES)
		var sr: SurfaceTool = SurfaceTool.new()
		sr.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(i0, i1):
			var c0: Vector2 = cs[i]
			var c1: Vector2 = cs[i + 1]
			var n0: Vector2 = ns[i]
			var n1: Vector2 = ns[i + 1]
			if c0.distance_to(c1) < 0.5:
				continue
			_strip(sb, c0, n0, c1, n1, -bed_half, bed_half, Y_BED, granite)
			_strip(sb, c0, n0, c1, n1, -bed_half - 0.12, -bed_half, Y_BED + 0.004, curb)
			_strip(sb, c0, n0, c1, n1, bed_half, bed_half + 0.12, Y_BED + 0.004, curb)
			for ax in axes:
				for g in [-1.0, 1.0]:
					var a: float = float(ax) / 8.0 + float(g) * GAUGE
					_strip(sr, c0, n0, c1, n1, a - 0.035, a + 0.035, Y_RAIL, steel)
					var gi: float = a - float(g) * 0.065            # oluk rayın iç tarafında
					_strip(sb, c0, n0, c1, n1, gi - 0.025, gi + 0.025, Y_BED + 0.006, groove)
		var mesh: ArrayMesh = sb.commit()
		mesh = sr.commit(mesh)
		if mesh.get_surface_count() >= 2:
			mesh.surface_set_material(0, _bed_mat)
			mesh.surface_set_material(1, _rail_mat)
		elif mesh.get_surface_count() == 1:
			mesh.surface_set_material(0, _bed_mat)
		else:
			i0 = i1
			continue
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 260.0
		_root.add_child(mi)
		i0 = i1
