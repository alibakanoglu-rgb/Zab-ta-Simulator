extends Node3D
# v93 Ö1: Kiralık scooter ağının 3D görünümü (mantık: world/scooter_agi.gd, bu düğümü w3d'nin çocuğu olarak kurar).
#  - Park eden scooter'lar: marka başına bir MultiMesh (yeşil Martaş, turuncu BinBen; logo yok, renk ve gövde paneli),
#    dik olan yan ayağında hafif yatık, yere yatırılan yan yatmış, denize düşen yarı batık.
#  - Gidondaki martılar (MultiMesh), oyuncu yaklaşınca havalanır.
#  - En yakın scooter'ın üstünde marka + şarj yazısı.
#  - Sürülen scooter oyuncunun altında (world3d.player_root çocuğu), gece far ışığı (SpotLight3D) + parlayan lamba.
#  - İkili binen gençler: scooter + iki yaya (people.gdshader MultiMesh).
# Kapatmak: ENABLED = false (world/scooter_agi.gd ENABLED kapatılırsa bu düğüm hiç kurulmaz).

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const PT = preload("res://world3d/people_types.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const WATER_Y: float = -0.7
const COLS: Array = [Color(0.15, 0.68, 0.38), Color(0.96, 0.5, 0.1)]
const NAMES: Array = ["MARTAŞ", "BİNBEN"]

var agi = null
var _mat: StandardMaterial3D
var _meshes: Array = []                    # marka başına scooter mesh
var _mm: Array = []                        # marka başına park MultiMesh
var _gull_mm: MultiMesh
var _label: Label3D
var _rider: MeshInstance3D
var _lamp: MeshInstance3D
var _lamp_mat: StandardMaterial3D
var _beam: SpotLight3D
var _pair_roots: Array = []
var _pair_mi: Array = []
var _pair_mm: MultiMesh
var _built: bool = false
var _mine_lab: Label3D                     # v111: "SENİN SCOOTER'IN" (uzaktan da görünür)
var _helmet: MeshInstance3D                # v111: kasklı sürüşte oyuncunun başında
var _helmet_mat: StandardMaterial3D
var _t: float = 0.0
var _ring: MeshInstance3D                  # v118 Ö5b: yakındaki kiralanabilir scooter'ın yerde parlayan halkası
var _ring_mat: StandardMaterial3D
var _f_lab: Label3D                        # v118 Ö5b: "[F] KİRALA" / "MARTAŞ · 23 m" (binaların arkasından da)
var _hide_xf: Transform3D = Transform3D(Basis.IDENTITY.scaled(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -60.0, 0.0))


# ---------------- mesh ----------------

func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	var n: Vector3 = (c - a).cross(b - a).normalized()
	st.set_color(col)
	st.set_normal(n)
	for v in [a, b, c, a, c, d]:
		st.add_vertex(v)


func _box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	var p: Array = []
	for k in 8:
		p.append(c + Vector3(h.x if (k & 1) != 0 else -h.x, h.y if (k & 2) != 0 else -h.y, h.z if (k & 4) != 0 else -h.z))
	_quad(st, p[0], p[1], p[3], p[2], col.darkened(0.25))
	_quad(st, p[5], p[4], p[6], p[7], col.darkened(0.15))
	_quad(st, p[4], p[0], p[2], p[6], col.darkened(0.2))
	_quad(st, p[1], p[5], p[7], p[3], col.darkened(0.1))
	_quad(st, p[2], p[3], p[7], p[6], col)
	_quad(st, p[4], p[5], p[1], p[0], col.darkened(0.4))


# x eksenine dik tekerlek (z-y düzleminde daire).
func _wheel(st: SurfaceTool, c: Vector3, r: float, w: float, col: Color, hub: Color) -> void:
	var n: int = 10
	for k in n:
		var a0: float = float(k) * TAU / float(n)
		var a1: float = float(k + 1) * TAU / float(n)
		var o0: Vector3 = Vector3(0.0, sin(a0) * r, cos(a0) * r)
		var o1: Vector3 = Vector3(0.0, sin(a1) * r, cos(a1) * r)
		var l: Vector3 = Vector3(-w * 0.5, 0.0, 0.0)
		var rr: Vector3 = Vector3(w * 0.5, 0.0, 0.0)
		_quad(st, c + o0 + l, c + o0 + rr, c + o1 + rr, c + o1 + l, col)
		for sx in [l, rr]:
			var sv: Vector3 = sx
			st.set_color(hub)
			st.set_normal(Vector3(signf(sv.x), 0.0, 0.0))
			st.add_vertex(c + sv)
			st.add_vertex(c + o0 + sv)
			st.add_vertex(c + o1 + sv)


# Model -Z yönüne bakar; tekerlek altı y = 0.
func _scooter_mesh(col: Color) -> ArrayMesh:
	var dark: Color = Color(0.12, 0.12, 0.13)
	var grey: Color = Color(0.45, 0.46, 0.48)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, Vector3(0.0, 0.15, 0.0), Vector3(0.19, 0.07, 0.86), col)                 # deste (marka rengi)
	_box(st, Vector3(0.0, 0.19, 0.02), Vector3(0.16, 0.01, 0.7), dark)                # kaymaz bant
	_box(st, Vector3(0.0, 0.26, 0.47), Vector3(0.12, 0.04, 0.22), col.darkened(0.2))  # arka çamurluk
	_box(st, Vector3(0.0, 0.27, 0.58), Vector3(0.09, 0.03, 0.02), Color(0.8, 0.05, 0.05))   # arka reflektör
	_box(st, Vector3(0.0, 0.62, -0.47), Vector3(0.06, 0.92, 0.06), grey)              # direksiyon borusu
	_box(st, Vector3(0.0, 0.62, -0.5), Vector3(0.13, 0.36, 0.05), col)                # gövde paneli (marka rengi)
	_box(st, Vector3(0.0, 0.62, -0.528), Vector3(0.09, 0.07, 0.01), Color(0.95, 0.95, 0.92))   # panel üstünde beyaz şerit (QR yeri)
	_box(st, Vector3(0.0, 1.08, -0.47), Vector3(0.56, 0.04, 0.04), dark)              # gidon
	for sx in [-0.25, 0.25]:
		_box(st, Vector3(sx, 1.08, -0.47), Vector3(0.1, 0.05, 0.05), Color(0.05, 0.05, 0.05))   # elcikler
	_box(st, Vector3(0.0, 1.1, -0.47), Vector3(0.1, 0.03, 0.08), dark)                # ekran
	_box(st, Vector3(0.0, 0.26, -0.44), Vector3(0.1, 0.05, 0.16), col.darkened(0.2))  # ön çamurluk
	_box(st, Vector3(0.07, 0.07, 0.15), Vector3(0.02, 0.02, 0.2), grey)               # yan ayak
	_wheel(st, Vector3(0.0, 0.11, -0.44), 0.11, 0.06, Color(0.06, 0.06, 0.06), grey)
	_wheel(st, Vector3(0.0, 0.11, 0.44), 0.11, 0.06, Color(0.06, 0.06, 0.06), grey)
	return st.commit()


func _gull_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w: Color = Color(0.96, 0.96, 0.94)
	var g: Color = Color(0.62, 0.65, 0.7)
	_box(st, Vector3(0.0, 0.1, 0.0), Vector3(0.12, 0.12, 0.32), w)                    # gövde
	_box(st, Vector3(0.0, 0.2, -0.14), Vector3(0.09, 0.09, 0.1), w)                   # baş
	_box(st, Vector3(0.0, 0.19, -0.22), Vector3(0.025, 0.025, 0.07), Color(0.95, 0.75, 0.1))   # gaga
	_box(st, Vector3(0.0, 0.14, 0.06), Vector3(0.3, 0.02, 0.2), g)                    # katlanmış kanat
	_box(st, Vector3(0.0, 0.1, 0.2), Vector3(0.08, 0.03, 0.1), Color(0.15, 0.15, 0.15))   # kuyruk ucu
	_box(st, Vector3(0.0, 0.02, 0.0), Vector3(0.06, 0.04, 0.02), Color(0.9, 0.6, 0.3))    # ayaklar
	return st.commit()


func _mmi(mesh: Mesh, count: int, mat: Material, range_end: float) -> MultiMesh:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = count
	for i in count:
		mm.set_instance_transform(i, _hide_xf)
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = range_end
	add_child(mi)
	return mm


func _build() -> void:
	_built = true
	name = "ScooterAgi"
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.55
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var n: int = agi.list().size()
	for b in 2:
		var m: ArrayMesh = _scooter_mesh(COLS[b])
		_meshes.append(m)
		_mm.append(_mmi(m, n, _mat, 140.0))
	_gull_mm = _mmi(_gull_mesh(), n, _mat, 80.0)
	_label = Label3D.new()
	_label.font = FONT
	_label.font_size = 40
	_label.pixel_size = 0.004
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.outline_size = 8
	_label.outline_modulate = Color(0.0, 0.0, 0.0, 0.85)
	_label.no_depth_test = false
	_label.visible = false
	add_child(_label)
	_mine_lab = Label3D.new()
	_mine_lab.font = FONT
	_mine_lab.font_size = 34
	_mine_lab.pixel_size = 0.0009
	_mine_lab.fixed_size = true
	_mine_lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_mine_lab.no_depth_test = true
	_mine_lab.outline_size = 8
	_mine_lab.outline_modulate = Color(0.0, 0.0, 0.0, 0.9)
	_mine_lab.visible = false
	add_child(_mine_lab)
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mat.albedo_color = Color(0.3, 1.0, 0.55, 0.8)
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = 0.62
	tm.outer_radius = 0.74
	tm.rings = 24
	tm.ring_segments = 4
	_ring = MeshInstance3D.new()
	_ring.mesh = tm
	_ring.material_override = _ring_mat
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.scale = Vector3(1.0, 0.15, 1.0)
	_ring.visible = false
	add_child(_ring)
	_f_lab = Label3D.new()
	_f_lab.font = FONT
	_f_lab.font_size = 36
	_f_lab.pixel_size = 0.0009
	_f_lab.fixed_size = true
	_f_lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_f_lab.no_depth_test = true
	_f_lab.outline_size = 9
	_f_lab.outline_modulate = Color(0.0, 0.0, 0.0, 0.9)
	_f_lab.visible = false
	add_child(_f_lab)
	_kur_surucu()
	# ikili binen gençler
	var pmat: ShaderMaterial = ShaderMaterial.new()
	pmat.shader = preload("res://world3d/people.gdshader")
	_pair_mm = MultiMesh.new()
	_pair_mm.transform_format = MultiMesh.TRANSFORM_3D
	_pair_mm.use_custom_data = true
	_pair_mm.mesh = PT.build(4)
	_pair_mm.instance_count = agi.pairs.size() * 2
	for i in agi.pairs.size() * 2:
		_pair_mm.set_instance_transform(i, _hide_xf)
		_pair_mm.set_instance_custom_data(i, Color(float((i * 5) % 9) / 255.0, float((i + 2) % 6) / 255.0, float((i * 7) % 16) / 255.0, 0.1))
	var pmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	pmi.multimesh = _pair_mm
	pmi.material_override = pmat
	pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pmi.visibility_range_end = 160.0
	add_child(pmi)
	for j in agi.pairs.size():
		var r: Node3D = Node3D.new()
		add_child(r)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = _meshes[j % 2]
		mi.material_override = _mat
		mi.visibility_range_end = 160.0
		r.add_child(mi)
		r.visible = false
		_pair_roots.append(r)
		_pair_mi.append(mi)


# Sürülen scooter: oyuncu kökünün çocuğu, eski world3d scooter'ının yerine. Kahraman/model değişince
# world3d._build_player eski player_root'u siler; _process sürücüyü yeni köke taşır ya da yeniden kurar (v441).
func _kur_surucu() -> void:
	_rider = MeshInstance3D.new()
	_rider.mesh = _meshes[0]
	_rider.material_override = _mat
	_rider.visible = false
	agi.main.w3d.player_root.add_child(_rider)
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.albedo_color = Color(1.0, 0.97, 0.85)
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(1.0, 0.95, 0.8)
	_lamp_mat.emission_energy_multiplier = 0.0
	var lb: BoxMesh = BoxMesh.new()
	lb.size = Vector3(0.08, 0.05, 0.03)
	_lamp = MeshInstance3D.new()
	_lamp.mesh = lb
	_lamp.material_override = _lamp_mat
	_lamp.position = Vector3(0.0, 0.92, -0.51)
	_lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rider.add_child(_lamp)
	_beam = SpotLight3D.new()
	_beam.position = Vector3(0.0, 0.9, -0.55)
	_beam.rotation = Vector3(-0.35, 0.0, 0.0)            # SpotLight -Z'ye bakar; biraz yere eğik
	_beam.spot_range = 16.0
	_beam.spot_angle = 28.0
	_beam.light_color = Color(1.0, 0.95, 0.82)
	_beam.light_energy = 0.0
	_beam.shadow_enabled = false
	_rider.add_child(_beam)
	var hm: SphereMesh = SphereMesh.new()
	hm.radius = 0.245
	hm.height = 0.25
	hm.is_hemisphere = true
	hm.radial_segments = 16
	hm.rings = 6
	_helmet_mat = StandardMaterial3D.new()
	_helmet_mat.roughness = 0.35
	_helmet = MeshInstance3D.new()
	_helmet.mesh = hm
	_helmet.material_override = _helmet_mat
	_helmet.position = Vector3(0.0, 1.93, 0.01)        # oyuncu başı 1.82 (r 0.18); _rider -0.07'de
	_helmet.visible = false
	_rider.add_child(_helmet)


func _ground(p: Vector2, side: bool) -> Vector3:
	var x: float = p.x / 8.0
	var z: float = p.y / 8.0
	return Vector3(x, TR.at(x, z) + (0.15 if side else 0.02), z)


func _process(delta: float) -> void:
	if not ENABLED or agi == null or agi.main == null:
		return
	if not _built:
		_build()
	_t += delta
	var parked: Array = agi.list()
	var near: int = agi._near_i
	for i in parked.size():
		var c: Dictionary = parked[i]
		var b: int = int(c["brand"])
		if bool(c["gone"]):
			_mm[0].set_instance_transform(i, _hide_xf)
			_mm[1].set_instance_transform(i, _hide_xf)
			_gull_mm.set_instance_transform(i, _hide_xf)
			continue
		var pos: Vector3 = _ground(Vector2(c["p"]), bool(c["side"]))
		var yb: Basis = Basis(Vector3.UP, float(c["yaw"]))
		var bs: Basis
		match int(c["st"]):
			1:
				bs = yb * Basis(Vector3(0.0, 0.0, 1.0), 1.48)          # yan yatmış
				pos.y += 0.1
			2:
				bs = yb * Basis(Vector3(0.0, 0.0, 1.0), 1.2) * Basis(Vector3(1.0, 0.0, 0.0), 0.35)
				pos.y = WATER_Y - 0.25 + sin(_t * 1.3 + float(i)) * 0.04
			_:
				bs = yb * Basis(Vector3(0.0, 0.0, 1.0), 0.09)          # yan ayağında
		_mm[b].set_instance_transform(i, Transform3D(bs, pos))
		_mm[1 - b].set_instance_transform(i, _hide_xf)
		if bool(c["gull"]):
			var gp: Vector3 = pos + bs * Vector3(0.0, 1.1, -0.47)
			var gb: Basis = Basis(Vector3.UP, float(c["yaw"]) + sin(_t * 0.7 + float(i)) * 0.6)
			var fly: float = float(c["fly"])
			if fly > 0.0:
				var k: float = 2.5 - fly
				gp += Vector3(sin(float(i)) * k * 2.0, k * k * 1.2, cos(float(i)) * k * 2.0)
				gb = gb.scaled(Vector3(1.0 + k * 0.6, 1.0, 1.0))          # kanat açılmış gibi
			_gull_mm.set_instance_transform(i, Transform3D(gb, gp))
		else:
			_gull_mm.set_instance_transform(i, _hide_xf)
	# en yakın scooter'ın yazısı
	if near >= 0 and near < parked.size() and not bool(parked[near]["gone"]):
		var cn: Dictionary = parked[near]
		_label.visible = true
		_label.position = _ground(Vector2(cn["p"]), bool(cn["side"])) + Vector3(0.0, 1.55, 0.0)
		var bn: int = int(cn["brand"])
		_label.text = "%s  %%%d" % [NAMES[bn], int(cn["charge"])] if int(cn["st"]) == 0 else NAMES[bn]
		_label.modulate = COLS[bn].lightened(0.35)
	else:
		_label.visible = false
	# v118 Ö5b: 45 m içindeki en yakın kiralanabilir scooter: yerde nabız gibi atan halka + başında F yazısı
	var si: int = agi._seen_i
	var rz: bool = false
	var rzd: Dictionary = agi.rez_dict()
	if not rzd.is_empty() and not agi.riding():
		var ri: int = -1
		for rk in parked.size():
			if is_same(parked[rk], rzd):
				ri = rk
				break
		if ri >= 0 and ri != near:
			si = ri                                       # v119: rezerve scooter, uzakta da işaretli
			rz = true
	if si >= 0 and si < parked.size() and not bool(parked[si]["gone"]):
		var cs: Dictionary = parked[si]
		var gp: Vector3 = _ground(Vector2(cs["p"]), bool(cs["side"]))
		var pulse: float = 0.5 + 0.5 * sin(_t * 4.0)
		var bcol: Color = COLS[int(cs["brand"])]
		_ring.visible = true
		_ring.position = gp + Vector3(0.0, 0.04, 0.0)
		var rs: float = 0.9 + 0.18 * pulse
		_ring.scale = Vector3(rs, 0.15, rs)
		_ring_mat.albedo_color = Color(bcol.r, bcol.g, bcol.b, 0.45 + 0.4 * pulse).lightened(0.25)
		var dm2: float = Vector2(cs["p"]).distance_to(agi.main.player.position)
		_f_lab.visible = true
		_f_lab.position = gp + Vector3(0.0, 1.95 + 0.08 * pulse, 0.0)
		if si == near:
			_f_lab.text = "[F]  KİRALA"
			_f_lab.font_size = 44
		elif rz:
			_f_lab.text = "REZERVE · %d m · %d dk" % [int(dm2 / 8.0), agi.rez_mins()]
			_f_lab.font_size = 38
		else:
			_f_lab.text = "%s · %d m" % [NAMES[int(cs["brand"])], int(dm2 / 8.0)]
			_f_lab.font_size = 34
		_f_lab.modulate = bcol.lightened(0.5)
	else:
		_ring.visible = false
		_f_lab.visible = false
	# sürülen scooter
	var pr: Node3D = agi.main.w3d.player_root
	if not is_instance_valid(_rider):
		if pr == null:
			return
		_kur_surucu()
	elif pr != null and _rider.get_parent() != pr:
		_rider.reparent(pr, false)          # v441: eski kök silinmeden yeni oyuncu köküne taşı (çökme düzeltmesi)
	var riding: bool = bool(agi.main.on_scooter) and agi.riding()
	_rider.visible = riding
	if riding:
		var rb: int = int(agi.ride["brand"])
		if _rider.mesh != _meshes[rb]:
			_rider.mesh = _meshes[rb]
		_rider.position = Vector3(0.0, -0.07, 0.0)          # oyuncu kökü bob 0.12 yukarıda: ayak desteye bassın
		var nk: float = float(agi.main.w3d.night_k)
		_beam.light_energy = 2.2 * nk
		_beam.visible = nk > 0.15
		_lamp_mat.emission_energy_multiplier = 0.4 + 3.0 * nk
		_helmet.visible = agi.KASK and bool(agi.ride.get("kask", true))
		_helmet_mat.albedo_color = COLS[rb].lightened(0.1)
	else:
		_beam.visible = false
	# v111: "senin" scooter'ın işareti
	var mc: Dictionary = agi.mine()
	if not mc.is_empty() and not riding:
		var mp: Vector3 = _ground(Vector2(mc["p"]), bool(mc["side"]))
		var dm: float = Vector2(mc["p"]).distance_to(agi.main.player.position) / 8.0
		_mine_lab.visible = dm > 5.0
		_mine_lab.position = mp + Vector3(0.0, 2.1, 0.0)
		_mine_lab.text = "SENİN SCOOTER'IN · %d m" % int(dm)
		_mine_lab.modulate = COLS[int(mc["brand"])].lightened(0.45)
	else:
		_mine_lab.visible = false
	# ikili binen gençler
	for j in agi.pairs.size():
		var pc: Dictionary = agi.pairs[j]
		var root: Node3D = _pair_roots[j]
		if bool(pc["gone"]):
			root.visible = false
			_pair_mm.set_instance_transform(j * 2, _hide_xf)
			_pair_mm.set_instance_transform(j * 2 + 1, _hide_xf)
			continue
		root.visible = true
		var mi: MeshInstance3D = _pair_mi[j]
		var want: ArrayMesh = _meshes[int(pc["brand"])]
		if mi.mesh != want:
			mi.mesh = want
		var f: Vector2 = pc["face"]
		if f.length() < 0.01:
			f = Vector2(0, -1)
		var yaw: float = atan2(-f.x, -f.y)
		var pos2: Vector3 = _ground(Vector2(pc["p"]), true)
		root.position = pos2
		root.rotation = Vector3(0.0, yaw, 0.0)
		var b2: Basis = Basis(Vector3.UP, yaw)
		_pair_mm.set_instance_transform(j * 2, Transform3D(b2, pos2 + b2 * Vector3(0.0, 0.19, -0.12)))
		if bool(pc["two"]):
			_pair_mm.set_instance_transform(j * 2 + 1, Transform3D(b2 * Basis(Vector3(1.0, 0.0, 0.0), -0.08), pos2 + b2 * Vector3(0.0, 0.19, 0.24)))
		else:
			_pair_mm.set_instance_transform(j * 2 + 1, _hide_xf)
