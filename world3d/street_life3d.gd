extends Node3D
# Sokak hayatı çizimi (mantık: world/street_life.gd). Gövdeler yaya shader'ıyla iki MultiMesh'te
# (ayakta / yere oturmuş); başörtüsü, mendil kutusu, su kasası, çiçek kovası, karton ve kupa ayrı küçük kutular.
# Çizimler gelince gövdeler modelle değişecek.

const SL = preload("res://world/street_life.gd")
const PeopleMesh = preload("res://world3d/people_mesh.gd")
const PX_PER_M: float = 8.0
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const CULL_M: float = 150.0
const CHILD_SCALE: float = 0.72
const KR = preload("res://world3d/karakter3d.gd")      # v128 F1: yakında iskeletli karakter modeli
const MODEL_M: float = 35.0                            # bu kadar yakındakiler modelle çizilir
const MODEL_MAX: int = 10
const MODELLER: Dictionary = {"dilenci": "dilenci_amca", "dilenci_teyze": "dilenci_teyze", "mendil_kadin": "mendil_kadin",
	"cicek_kadin": "cicek_kadin", "cocuk_su": "cocuk_su", "cocuk_mendil": "cocuk_mendil"}

var main
var _rev: int = -1
var stand_mm: MultiMeshInstance3D
var sit_mm: MultiMeshInstance3D
var _roots: Array = []          # kişi başına eşya düğümü
var _mats: Dictionary = {}
var _extras: Array = []         # v128: kişi başına gövdeye ait eşya (başörtüsü, etek, el eşyası) — model varken gizli
var _models: Dictionary = {}    # v128: kişi sırası → karakter3d durumu
var _clock: float = 0.0


func setup(m) -> void:
	main = m
	stand_mm = _make_mm(PeopleMesh.build())
	sit_mm = _make_mm(_sitting_mesh())


func _make_mm(mesh: Mesh) -> MultiMeshInstance3D:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 0
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = preload("res://world3d/people.gdshader")
	mmi.material_override = sm
	add_child(mmi)
	return mmi


# Yere (kartona) oturmuş insan: bacaklar öne uzanık, eller kucakta. Yüz -Z.
static func _sitting_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sx in [-1.0, 1.0]:
		var x: float = sx
		PeopleMesh._box(st, Vector3(0.1 * x, 0.09, -0.32), Vector3(0.15, 0.17, 0.62), PeopleMesh.PANTS, 0)
		PeopleMesh._box(st, Vector3(0.1 * x, 0.13, -0.67), Vector3(0.14, 0.22, 0.1), PeopleMesh.SHOES, 0)
		PeopleMesh._box(st, Vector3(0.26 * x, 0.5, -0.04), Vector3(0.11, 0.4, 0.13), PeopleMesh.SHIRT, 0)
		PeopleMesh._box(st, Vector3(0.18 * x, 0.3, -0.2), Vector3(0.09, 0.1, 0.14), PeopleMesh.SKIN, 0)
	PeopleMesh._box(st, Vector3(0.0, 0.12, 0.0), Vector3(0.42, 0.2, 0.26), PeopleMesh.PANTS, 0)
	PeopleMesh._box(st, Vector3(0.0, 0.5, 0.03), Vector3(0.44, 0.58, 0.25), PeopleMesh.SHIRT, 0)
	PeopleMesh._box(st, Vector3(0.0, 0.83, 0.03), Vector3(0.1, 0.08, 0.1), PeopleMesh.SKIN, 0)
	PeopleMesh._box(st, Vector3(0.0, 0.98, 0.03), Vector3(0.21, 0.25, 0.23), PeopleMesh.SKIN, 0)
	PeopleMesh._box(st, Vector3(0.0, 1.12, 0.05), Vector3(0.23, 0.06, 0.25), PeopleMesh.HAIR, 0)
	PeopleMesh._box(st, Vector3(0.0, 1.03, 0.13), Vector3(0.23, 0.16, 0.05), PeopleMesh.HAIR, 0)
	for ex in [-0.05, 0.05]:
		var e: float = ex
		PeopleMesh._box(st, Vector3(e, 1.0, -0.087), Vector3(0.035, 0.03, 0.01), PeopleMesh.EYES, 0)
	PeopleMesh._box(st, Vector3(0.0, 0.94, -0.095), Vector3(0.04, 0.05, 0.03), PeopleMesh.SKIN, 0)
	return st.commit()


func _mat(c: Color) -> StandardMaterial3D:
	var key: String = c.to_html()
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.8
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mats[key] = m
	return m


func _box(parent: Node3D, pos: Vector3, size: Vector3, c: Color) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = _mat(c)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _cyl(parent: Node3D, pos: Vector3, r: float, h: float, c: Color) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 8
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = _mat(c)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


const SCARVES: Array = [Color(0.55, 0.2, 0.3), Color(0.25, 0.3, 0.55), Color(0.85, 0.8, 0.7), Color(0.3, 0.45, 0.3), Color(0.6, 0.45, 0.2)]
const FLOWERS: Array = [Color(0.85, 0.1, 0.15), Color(0.95, 0.85, 0.2), Color(0.95, 0.5, 0.65), Color(0.95, 0.95, 0.95)]


func _rebuild(people: Array) -> void:
	for r in _roots:
		(r as Node3D).queue_free()
	_roots.clear()
	_extras.clear()
	for mk in _models:
		((_models[mk] as Dictionary)["n"] as Node3D).queue_free()
	_models.clear()
	var n: int = people.size()
	stand_mm.multimesh.instance_count = n
	sit_mm.multimesh.instance_count = n
	for i in n:
		var s: Dictionary = people[i]
		var k: Dictionary = SL.KINDS.get(String(s["kind"]), {})
		var look: int = int(s["look"])
		var root: Node3D = Node3D.new()
		add_child(root)
		_roots.append(root)
		var extra: Node3D = Node3D.new()
		root.add_child(extra)
		_extras.append(extra)
		var sit: bool = bool(k.get("sit", false))
		var head_y: float = 0.98 if sit else 1.61
		var head_z: float = 0.03 if sit else 0.0
		if bool(k.get("woman", false)):
			var sc: Color = SCARVES[look % SCARVES.size()]
			_box(extra, Vector3(0.0, head_y + 0.07, head_z + 0.03), Vector3(0.26, 0.3, 0.24), sc)        # başörtüsü
			_box(extra, Vector3(0.0, head_y - 0.19, head_z + 0.05), Vector3(0.34, 0.1, 0.28), sc)        # omuz örtüsü
			if not sit:
				_box(extra, Vector3(0.0, 0.5, 0.0), Vector3(0.46, 0.8, 0.3), Color(0.22, 0.2, 0.25))   # uzun etek
		match String(k.get("item", "")):
			"mendil":
				_box(extra, Vector3(0.0, 1.0, -0.24), Vector3(0.32, 0.12, 0.18), Color(0.8, 0.75, 0.65))
				for j in 3:
					_box(extra, Vector3(-0.1 + 0.1 * j, 1.08, -0.24), Vector3(0.08, 0.04, 0.12),
						Color(0.95, 0.95, 0.97) if j % 2 == 0 else Color(0.35, 0.6, 0.9))
			"su":
				_box(extra, Vector3(0.0, 0.97, -0.25), Vector3(0.34, 0.1, 0.22), Color(0.8, 0.2, 0.15))
				for j in 6:
					_cyl(extra, Vector3(-0.11 + 0.11 * float(j % 3), 1.1, -0.3 + 0.1 * float(j / 3)), 0.035, 0.2,
						Color(0.6, 0.85, 1.0, 0.75))
			"cicek":
				_cyl(extra, Vector3(0.3, 0.86, -0.1), 0.1, 0.22, Color(0.45, 0.47, 0.5))
				for j in 5:
					var a: float = float(j) * TAU / 5.0
					_box(extra, Vector3(0.3 + cos(a) * 0.05, 1.08, -0.1 + sin(a) * 0.05), Vector3(0.015, 0.22, 0.015), Color(0.2, 0.5, 0.2))
					_box(extra, Vector3(0.3 + cos(a) * 0.06, 1.21, -0.1 + sin(a) * 0.06), Vector3(0.08, 0.07, 0.08), FLOWERS[(look + j) % FLOWERS.size()])
			"kupa":
				_box(root, Vector3(0.0, 0.01, -0.3), Vector3(0.7, 0.02, 0.9), Color(0.6, 0.45, 0.28))    # karton (model varken de kalır)
				_cyl(extra, Vector3(0.0, 0.07, -0.88), 0.05, 0.11, Color(0.92, 0.9, 0.85))             # kâğıt bardak
				_box(extra, Vector3(0.0, 0.2, -0.34), Vector3(0.48, 0.1, 0.6), Color(0.45, 0.3, 0.25))     # dizdeki battaniye
		# gömlek / pantolon / ten-saç: yaşlıya gri saç, sade renkler
		var shirt: int = [7, 4, 8, 1, 5][look % 5]
		var pants: int = (look / 5) % 6
		var skin: int = (look / 30) % 4
		var hair: int = 3 if sit else (look / 120) % 3
		var custom: Color = Color(float(shirt) / 255.0, float(pants) / 255.0, float(hair * 4 + skin) / 255.0, float(look % 100) / 200.0)
		stand_mm.multimesh.set_instance_custom_data(i, custom)
		sit_mm.multimesh.set_instance_custom_data(i, custom)
		stand_mm.multimesh.set_instance_transform(i, _hidden())
		sit_mm.multimesh.set_instance_transform(i, _hidden())


func _hidden() -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(0.001, 0.001, 0.001)), Vector3(0.0, -50.0, 0.0))


func _process(delta: float) -> void:
	if main == null or not SL.ENABLED:
		return
	_clock += delta
	var sl = main.street
	if sl == null:
		return
	var people: Array = sl.people
	if int(sl.revision) != _rev or _roots.size() != people.size():
		_rev = int(sl.revision)
		_rebuild(people)
	var pp: Vector2 = main.player.position
	var me: Vector3 = Vector3(pp.x / PX_PER_M, 0.0, pp.y / PX_PER_M)
	for i in people.size():
		var s: Dictionary = people[i]
		var root: Node3D = _roots[i]
		var p: Vector2 = s["p"]
		var w: Vector3 = Vector3(p.x / PX_PER_M, 0.0, p.y / PX_PER_M)
		var k: Dictionary = SL.KINDS.get(String(s["kind"]), {})
		var sit: bool = bool(k.get("sit", false))
		var mm_on: MultiMesh = sit_mm.multimesh if sit else stand_mm.multimesh
		var mm_off: MultiMesh = stand_mm.multimesh if sit else sit_mm.multimesh
		mm_off.set_instance_transform(i, _hidden())
		if not sl.is_active(i) or w.distance_to(me) > CULL_M:
			mm_on.set_instance_transform(i, _hidden())
			root.visible = false
			_drop_model(i)
			continue
		var face: Vector2 = s["face"]
		var v: Vector2 = s["v"]
		var walking: bool = v.length() > 0.1
		var sc: float = CHILD_SCALE if bool(k.get("child", false)) else 1.0
		var b: Basis = Basis(Vector3.UP, atan2(-face.x, -face.y)).scaled(Vector3(sc, sc, sc))
		w.y = TR.at(w.x, w.z)                                  # v56: yokuşta zemine otur
		var t: Transform3D = Transform3D(b, w)
		var md: Dictionary = _model_for(i, String(s["kind"]), w.distance_to(me))
		if not md.is_empty():
			# v128: yakında iskeletli model; kutu gövde ve gövde eşyası gizli, karton kalır
			mm_on.set_instance_transform(i, _hidden())
			var mn: Node3D = md["n"]
			mn.transform = Transform3D(Basis(Vector3.UP, atan2(-face.x, -face.y)), w)
			var kip: String = "otur" if sit else ("yuru" if walking else ("kasa" if String(k.get("item", "")) == "su" else ("dur" if String(k.get("item", "")) == "cicek" else "sat")))
			KR.poz(md, kip, _clock, float(int(s["look"]) % 97) * 0.37)
			(_extras[i] as Node3D).visible = false
			root.transform = t
			root.visible = true
			continue
		(_extras[i] as Node3D).visible = true
		mm_on.set_instance_transform(i, t)
		var cd: Color = mm_on.get_instance_custom_data(i)
		cd.a = fmod(cd.a, 0.5) + (0.5 if walking else 0.0)
		mm_on.set_instance_custom_data(i, cd)
		root.transform = t
		root.visible = true


# v128 F1: kişi i için model (yakında, sınır içinde) ya da {}. Uzaklaşınca serbest bırakılır.
func _model_for(i: int, kind: String, dist: float) -> Dictionary:
	if not KR.ENABLED or not MODELLER.has(kind):
		return {}
	if _models.has(i):
		if dist > MODEL_M + 8.0:
			_drop_model(i)
			return {}
		return _models[i]
	if dist > MODEL_M or _models.size() >= MODEL_MAX:
		return {}
	var n: Node3D = KR.yukle(String(MODELLER[kind]))
	if n == null:
		return {}
	add_child(n)
	var d: Dictionary = KR.hazirla(n)
	_models[i] = d
	return d


func _drop_model(i: int) -> void:
	if _models.has(i):
		((_models[i] as Dictionary)["n"] as Node3D).queue_free()
		_models.erase(i)
