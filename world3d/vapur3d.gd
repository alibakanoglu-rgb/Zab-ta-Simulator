extends Node3D
# v64 U3 vapur ayrıntısı (mantık: world/vapur_hatti.gd).
#  * Her vapur iskelesine yüzer iskele: pontonlu yanaşma yeri, lastik usturmaçalar, babalar, beyaz saçak ve
#    iskele adı, kıyıya uzanan korkuluklu iskele köprüsü, turnikeler, jeton gişesi, gece fenerleri.
#  * Yakındaki vapurların üstüne güverte katmanı: kıç güvertesi korkuluğu, bank, ayakta yolcular, üst
#    güvertede oturan yolcular, can simitleri, bordada vapur adı, kıçta bayrak, seyir fenerleri (iskele kırmızı,
#    sancak yeşil), tepside çay taşıyan çaycı, yanaşınca inen iskele tahtası.
#  * Martı sürüsü en yakın vapurun kıçını izler; güvertede simit atınca bir martı kıça dalar.
#  * Oyuncu vapurdayken güvertede (world3d._update_player → place_player; v66: yerel konum vapur_hatti.deck).
#  * v66 U3b: kıç güvertesinden üst güverteye sağda merdiven, üst güvertede kemancı.
# KAPATMA: ENABLED = false → iskele, güverte ve martı katmanı çizilmez (vapur gövdesi ve binme yine çalışır;
#   binmeyi kapatmak için world/vapur_hatti.gd ENABLED).

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const VH = preload("res://world/vapur_hatti.gd")
const TR = preload("res://world3d/terrain3d.gd")
const HV = preload("res://world3d/halic_vapur3d.gd")   # v92: Haliç tipi gövde ölçeği
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const BY = preload("res://world3d/bayrak3d.gd")   # v330 kıç bayrağı
const POOL: int = 5
const RANGE_M: float = 240.0
const GULLS: int = 9
const BOW_M: float = 18.8                   # vapur merkezinden pruva ucuna
const DECK_Y: float = 3.02                  # kıç güvertesi (1. kat tavanı)
const TOP_Y: float = 4.8                    # üst güverte (2. kat tavanı)
const NAMES: Array = ["MARTI KAPTAN", "SİMİTÇİ REİS", "ÇAY OCAĞI", "MODA RÜZGÂRI", "KUZGUNCUK", "BOĞAZ YOLCUSU", "İNCE BELLİ"]
const WATER_Y: float = -0.7

var _wd = null
var _mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _slots: Array = []                      # [kök, ad etiketleri Array, çaycı, bayrak, iskele tahtası]
var _dock_root: Node3D
var _dock_key: String = ""
var _gull_mm: MultiMesh
var _gull_mat: ShaderMaterial
var _gull_p: Array = []                     # [yarıçap, yükseklik, hız, evre]
var _feed_seen: int = 0
var _dive_t: float = -1.0
var _t: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 64
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.vertex_color_use_as_albedo = true
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(1.0, 0.85, 0.55)
	_lamp_mat.emission_energy_multiplier = 0.4
	for i in POOL:
		_slots.append(_make_slot(i))
	_build_gulls()
	_dock_root = Node3D.new()
	_dock_root.name = "VapurIskeleleri"
	add_child(_dock_root)


# ---------- yardımcılar ----------
func _c(r: float, g: float, b: float) -> Color:
	return Color(r, g, b, 1.0)


func _person(st: SurfaceTool, at: Vector3, sit: bool, shirt: Color, hair: Color, face: float = -1.0) -> void:
	var skin: Color = _c(0.86, 0.66, 0.5)
	var trou: Color = _c(0.2, 0.22, 0.28)
	if sit:
		VM.box(st, at + Vector3(0, 0.62, 0.0), Vector3(0.42, 0.55, 0.26), shirt)
		VM.box(st, at + Vector3(0, 0.4, 0.2 * face), Vector3(0.38, 0.14, 0.42), trou)        # dizler baktığı yönde
		VM.box(st, at + Vector3(0, 1.02, 0.0), Vector3(0.22, 0.24, 0.22), skin)
		VM.box(st, at + Vector3(0, 1.16, 0.02), Vector3(0.23, 0.08, 0.23), hair)
	else:
		VM.box(st, at + Vector3(0, 0.42, 0), Vector3(0.34, 0.84, 0.22), trou)
		VM.box(st, at + Vector3(0, 1.12, 0), Vector3(0.44, 0.58, 0.26), shirt)
		VM.box(st, at + Vector3(0, 1.55, 0), Vector3(0.22, 0.25, 0.22), skin)
		VM.box(st, at + Vector3(0, 1.7, 0.02), Vector3(0.23, 0.08, 0.23), hair)


func _rail_x(st: SurfaceTool, x: float, y: float, z0: float, z1: float, col: Color) -> void:
	VM.box(st, Vector3(x, y + 0.95, (z0 + z1) * 0.5), Vector3(0.06, 0.06, absf(z1 - z0)), col)
	VM.box(st, Vector3(x, y + 0.5, (z0 + z1) * 0.5), Vector3(0.03, 0.03, absf(z1 - z0)), col)
	var n: int = int(absf(z1 - z0) / 1.2) + 1
	for k in n + 1:
		VM.box(st, Vector3(x, y + 0.48, lerpf(z0, z1, float(k) / float(n))), Vector3(0.05, 0.96, 0.05), col)


func _rail_z(st: SurfaceTool, z: float, y: float, x0: float, x1: float, col: Color) -> void:
	VM.box(st, Vector3((x0 + x1) * 0.5, y + 0.95, z), Vector3(absf(x1 - x0), 0.06, 0.06), col)
	VM.box(st, Vector3((x0 + x1) * 0.5, y + 0.5, z), Vector3(absf(x1 - x0), 0.03, 0.03), col)
	var n: int = int(absf(x1 - x0) / 1.2) + 1
	for k in n + 1:
		VM.box(st, Vector3(lerpf(x0, x1, float(k) / float(n)), y + 0.48, z), Vector3(0.05, 0.96, 0.05), col)


func _ring(st: SurfaceTool, c: Vector3) -> void:
	var o: Color = _c(0.95, 0.4, 0.08)
	var w: Color = _c(0.95, 0.95, 0.93)
	var r: float = 0.32
	VM.box(st, c + Vector3(0, r, 0), Vector3(0.06, 0.1, 0.5), o)
	VM.box(st, c - Vector3(0, r, 0), Vector3(0.06, 0.1, 0.5), o)
	VM.box(st, c + Vector3(0, 0, r), Vector3(0.06, 0.5, 0.1), w)
	VM.box(st, c - Vector3(0, 0, r), Vector3(0.06, 0.5, 0.1), w)


# ---------- vapur güverte katmanı ----------
func _make_slot(i: int) -> Array:
	var root: Node3D = Node3D.new()
	root.visible = false
	add_child(root)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rail: Color = _c(0.9, 0.9, 0.88)
	var wood: Color = _c(0.5, 0.33, 0.18)
	var shirts: Array = [_c(0.75, 0.2, 0.18), _c(0.2, 0.35, 0.6), _c(0.85, 0.75, 0.3), _c(0.3, 0.5, 0.3), _c(0.9, 0.9, 0.88),
		_c(0.45, 0.25, 0.45), _c(0.15, 0.15, 0.18), _c(0.6, 0.45, 0.3)]
	var hairs: Array = [_c(0.1, 0.08, 0.06), _c(0.35, 0.22, 0.12), _c(0.7, 0.7, 0.7), _c(0.55, 0.15, 0.2)]
	# kıç güvertesi: 1. kat tavanı, z 13..16 (2. kat 13'te biter)
	_rail_x(st, -3.95, DECK_Y, 13.0, 16.0, rail)
	_rail_x(st, 3.95, DECK_Y, 13.0, 16.0, rail)
	_rail_z(st, 16.0, DECK_Y, -3.95, 3.95, rail)
	VM.box(st, Vector3(0, DECK_Y + 0.01, 14.5), Vector3(7.9, 0.02, 3.0), _c(0.42, 0.44, 0.46))     # güverte zemini
	for bx in ([-1.7, 1.3] if VH.SALON else [-2.3, 1.3]):        # v71: solda salon merdiveni ağzı (x -3.55..-2.75)
		VM.box(st, Vector3(float(bx), DECK_Y + 0.45, 13.35), Vector3(1.9, 0.08, 0.45), wood)        # sırtı salona dayalı bank
		VM.box(st, Vector3(float(bx), DECK_Y + 0.75, 13.12), Vector3(1.9, 0.5, 0.06), wood)
		VM.box(st, Vector3(float(bx), DECK_Y + 0.22, 13.35), Vector3(0.1, 0.44, 0.4), rail)
	# v66: kıçtan üst güverteye merdiven (sağda, x 2.75..3.55; alt basamak z 15.45, üst z 13.1)
	var steps: int = 8
	for k in steps:
		var f: float = (float(k) + 0.5) / float(steps)
		var zz: float = lerpf(15.45, 13.1, f)
		VM.box(st, Vector3(3.15, lerpf(DECK_Y, TOP_Y, f) - 0.04, zz), Vector3(0.8, 0.08, 2.35 / float(steps) + 0.04), _c(0.35, 0.37, 0.4))
	for sx in [2.72, 3.58]:
		for k2 in 3:
			var f2: float = float(k2) / 2.0
			VM.box(st, Vector3(float(sx), lerpf(DECK_Y, TOP_Y, f2) + 0.5, lerpf(15.45, 13.1, f2)), Vector3(0.05, 1.0, 0.05), rail)
		# eğimli küpeşte: kısa parçalarla
		for k3 in 6:
			var f3: float = (float(k3) + 0.5) / 6.0
			VM.box(st, Vector3(float(sx), lerpf(DECK_Y, TOP_Y, f3) + 0.95, lerpf(15.45, 13.1, f3)), Vector3(0.06, 0.06, 0.45), rail)
	_rng.seed = 640 + i
	# korkulukta ayakta martı seyreden yolcular
	for k in 3:
		var px: float = _rng.randf_range(-2.5 if VH.SALON else -3.2, 2.3)   # v66: sağda, v71: solda merdiven ağzı boş
		_person(st, Vector3(px, DECK_Y, 15.55), false, shirts[_rng.randi() % shirts.size()], hairs[_rng.randi() % hairs.size()])
	for k in 2:
		_person(st, Vector3(((-2.2 if VH.SALON else -2.75) if k == 0 else 0.85) + _rng.randf_range(-0.15, 0.15), DECK_Y + 0.05, 13.45), true,
			shirts[_rng.randi() % shirts.size()], hairs[_rng.randi() % hairs.size()], 1.0)
	# üst güverte: 2. kat tavanı (y 4.8), köprü üstünün arkası
	var top: float = TOP_Y
	_rail_x(st, -3.4, top, -0.6, 13.0, rail)
	_rail_x(st, 3.4, top, -0.6, 12.85, rail)
	_rail_z(st, 13.0, top, -3.4, 2.65, rail)                # v66: sağ uçta merdiven ağzı
	VM.box(st, Vector3(0, top + 0.01, 6.2), Vector3(6.7, 0.02, 13.4), _c(0.62, 0.5, 0.36))     # üst güverte tahta zemin
	# kemancı: korkuluğa yakın, keman omzunda
	var kp: Vector3 = Vector3(-2.6, top, 11.6)
	_person(st, kp, false, _c(0.18, 0.18, 0.2), _c(0.15, 0.12, 0.1))
	VM.box(st, kp + Vector3(0.18, 1.42, -0.2), Vector3(0.16, 0.06, 0.5), _c(0.55, 0.25, 0.1))   # keman
	VM.box(st, kp + Vector3(-0.15, 1.45, -0.3), Vector3(0.02, 0.02, 0.6), _c(0.85, 0.8, 0.7))    # yay
	VM.box(st, kp + Vector3(0.35, 0.12, 0.0), Vector3(0.6, 0.12, 0.3), _c(0.3, 0.12, 0.1))      # açık keman kutusu (bahşiş)
	for rz in [3.0, 5.5, 8.0, 10.5]:
		for sx in [-1.0, 1.0]:
			VM.box(st, Vector3(float(sx) * 1.7, top + 0.42, float(rz)), Vector3(2.2, 0.08, 0.45), wood)
			VM.box(st, Vector3(float(sx) * 1.7, top + 0.68, float(rz) + 0.22), Vector3(2.2, 0.45, 0.06), wood)
			if _rng.randf() < 0.6:
				_person(st, Vector3(float(sx) * 1.7 + _rng.randf_range(-0.6, 0.6), top + 0.02, float(rz) + 0.05), true,
					shirts[_rng.randi() % shirts.size()], hairs[_rng.randi() % hairs.size()])
	# can simitleri bordada
	for sx2 in [-1.0, 1.0]:
		for rz2 in [-9.0, 0.5, 9.5]:
			_ring(st, Vector3(float(sx2) * 4.06, 2.1, float(rz2)))
	# kıç bayrak direği
	VM.box(st, Vector3(0, DECK_Y + 1.2, 16.15), Vector3(0.07, 2.4, 0.07), rail)
	# seyir fenerleri (iskele kırmızı, sancak yeşil) ve direk feneri
	VM.box(st, Vector3(-2.1, 5.55, -4.6), Vector3(0.18, 0.18, 0.18), _c(1.0, 0.1, 0.08))
	VM.box(st, Vector3(2.1, 5.55, -4.6), Vector3(0.18, 0.18, 0.18), _c(0.1, 1.0, 0.25))
	VM.box(st, Vector3(0, 7.7, -10.0), Vector3(0.2, 0.2, 0.2), _c(1.0, 0.98, 0.9))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	# bordada vapur adı
	var labs: Array = []
	for sx3 in [-1.0, 1.0]:
		var lab: Label3D = Label3D.new()
		lab.font = FONT
		lab.font_size = 64
		lab.pixel_size = 0.008
		lab.modulate = _c(0.08, 0.16, 0.36)
		lab.outline_size = 0
		lab.double_sided = false
		lab.visibility_range_end = 150.0
		lab.position = Vector3(float(sx3) * 4.08, 1.45, -9.0)
		lab.rotation.y = float(sx3) * PI / 2.0
		root.add_child(lab)
		labs.append(lab)
	# çaycı: beyaz gömlek, siyah yelek, tepside ince belli bardaklar
	var cst: SurfaceTool = SurfaceTool.new()
	cst.begin(Mesh.PRIMITIVE_TRIANGLES)
	_person(cst, Vector3.ZERO, false, _c(0.95, 0.95, 0.93), _c(0.1, 0.08, 0.06))
	VM.box(cst, Vector3(0, 1.12, -0.005), Vector3(0.46, 0.5, 0.25), _c(0.08, 0.08, 0.1))
	VM.box(cst, Vector3(0, 1.12, 0.0), Vector3(0.18, 0.5, 0.262), _c(0.95, 0.95, 0.93))
	VM.box(cst, Vector3(0.34, 1.2, -0.25), Vector3(0.5, 0.03, 0.5), _c(0.75, 0.72, 0.68))     # tepsi
	for gx in [0.18, 0.34, 0.5]:
		for gz in [-0.38, -0.12]:
			VM.box(cst, Vector3(float(gx), 1.27, float(gz)), Vector3(0.06, 0.11, 0.06), _c(0.62, 0.16, 0.08))
	var cay: MeshInstance3D = MeshInstance3D.new()
	cay.mesh = cst.commit()
	cay.material_override = _mat
	cay.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cay.visibility_range_end = 120.0
	root.add_child(cay)
	# bayrak (kırmızı, rüzgârda dalgalanır)
	var fl: MeshInstance3D = MeshInstance3D.new()
	var fm: BoxMesh = BoxMesh.new()
	fm.size = Vector3(0.02, 0.62, 0.95)
	fl.mesh = fm
	var fmat: StandardMaterial3D = StandardMaterial3D.new()
	fmat.albedo_color = _c(0.85, 0.06, 0.08)
	fl.material_override = fmat
	fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fl.position = Vector3(0, 0, 0.5)
	var piv: Node3D = Node3D.new()                  # bayrak direğin etrafında dalgalansın
	piv.position = Vector3(0, DECK_Y + 2.05, 16.15)
	root.add_child(piv)
	if BY.ENABLED:                                  # v330: dalgalanan Türk bayrağı (bayrak3d.gdshader), kıça doğru açılır
		fl.free()
		var by: Node3D = BY.bayrak_dugum(0.62)
		by.rotation.y = -PI * 0.5
		piv.add_child(by)
	else:
		piv.add_child(fl)
	# iskele tahtası (yanaşınca pruvadan iner)
	var gw: MeshInstance3D = MeshInstance3D.new()
	var gst: SurfaceTool = SurfaceTool.new()
	gst.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(gst, Vector3(0, 1.25, -19.6), Vector3(2.4, 0.12, 2.4), _c(0.55, 0.56, 0.58))
	_rail_x(gst, -1.2, 1.3, -18.4, -20.8, rail)
	_rail_x(gst, 1.2, 1.3, -18.4, -20.8, rail)
	gw.mesh = gst.commit()
	gw.material_override = _mat
	gw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gw.visible = false
	root.add_child(gw)
	return [root, labs, cay, piv, gw]


# ---------- martılar ----------
func _build_gulls() -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var white: Color = _c(0.95, 0.95, 0.93)
	var grey: Color = _c(0.62, 0.64, 0.68)
	VM.box(st, Vector3(0, 0, 0), Vector3(0.14, 0.13, 0.5), white)
	VM.box(st, Vector3(0, 0.02, -0.3), Vector3(0.1, 0.1, 0.12), white)
	VM.box(st, Vector3(0, 0.02, -0.4), Vector3(0.03, 0.03, 0.08), _c(0.95, 0.75, 0.15))
	for sx in [-1.0, 1.0]:
		VM.box(st, Vector3(float(sx) * 0.26, 0.03, -0.01), Vector3(0.38, 0.02, 0.2), grey)
		VM.box(st, Vector3(float(sx) * 0.58, 0.03, 0.02), Vector3(0.28, 0.02, 0.1), _c(0.1, 0.1, 0.1))
	VM.box(st, Vector3(0, 0.02, 0.32), Vector3(0.16, 0.02, 0.14), white)
	_gull_mm = MultiMesh.new()
	_gull_mm.transform_format = MultiMesh.TRANSFORM_3D
	_gull_mm.mesh = st.commit()
	_gull_mm.instance_count = GULLS
	_gull_mm.visible_instance_count = 0
	var gmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	gmi.multimesh = _gull_mm
	_gull_mat = ShaderMaterial.new()
	_gull_mat.shader = load("res://world3d/gull.gdshader")
	gmi.material_override = _gull_mat
	gmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(gmi)
	for i in GULLS:
		_gull_p.append([_rng.randf_range(4.0, 11.0), _rng.randf_range(6.0, 11.0), _rng.randf_range(0.35, 0.7) * (1.0 if _rng.randf() < 0.6 else -1.0), _rng.randf() * TAU])


# ---------- iskeleler ----------
func _build_docks(terms: Array) -> void:
	for ch in _dock_root.get_children():
		ch.queue_free()
	var white: Color = _c(0.93, 0.93, 0.9)
	var navy: Color = _c(0.1, 0.18, 0.38)
	var steel: Color = _c(0.55, 0.57, 0.6)
	var deck: Color = _c(0.5, 0.48, 0.45)
	var rubber: Color = _c(0.08, 0.08, 0.08)
	var hull: Color = _c(0.2, 0.22, 0.25)
	var yellow: Color = _c(0.95, 0.78, 0.15)
	var done: Array = []
	for t0 in terms:
		var t: Dictionary = t0
		var dock: Vector2 = t["dock"]
		var dup: bool = false
		for d0 in done:
			if (d0 as Vector2).distance_to(dock) < 20.0:
				dup = true
		if dup:
			continue
		done.append(dock)
		var bow: Vector2 = t["bow"]
		var b3: Vector3 = Vector3(bow.x, 0.0, bow.y).normalized()
		var x3: Vector3 = Vector3.UP.cross(b3).normalized()
		var tip: Vector2 = dock + bow * BOW_M * 8.0
		var org: Vector3 = Vector3(tip.x / 8.0, TR.at(tip.x / 8.0, tip.y / 8.0), tip.y / 8.0)
		var land: Vector2 = t["land"]
		var lz: float = clampf((land - tip).dot(bow) / 8.0 + 1.0, 6.0, 46.0)
		var lx: float = clampf((land - tip).dot(Vector2(bow.y, -bow.x)) / 8.0, -8.0, 8.0)      # yerel +X = UP × pruva
		var hl: float = clampf(TR.at(land.x / 8.0, land.y / 8.0) - org.y, -0.3, 3.0)        # falez kıyısında köprü fazla dikleşmesin
		var node: MeshInstance3D = MeshInstance3D.new()
		node.transform = Transform3D(Basis(x3, Vector3.UP, b3), org)
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# ponton: suda yüzen gövde + üst güverte
		VM.box(st, Vector3(0, -0.45, 2.6), Vector3(10.0, 0.8, 5.2), hull)
		VM.box(st, Vector3(0, 0.08, 2.6), Vector3(10.0, 0.26, 5.2), deck)
		VM.box(st, Vector3(0, 0.215, 0.3), Vector3(9.6, 0.012, 0.3), yellow)                 # kenar şeridi
		for fx in [-3.5, -1.2, 1.2, 3.5]:
			VM.box(st, Vector3(float(fx), -0.15, -0.12), Vector3(0.9, 0.55, 0.3), rubber)    # lastik usturmaça
		for bx in [-4.4, 4.4]:
			VM.box(st, Vector3(float(bx), 0.42, 0.7), Vector3(0.36, 0.5, 0.36), rubber)      # baba
			VM.box(st, Vector3(float(bx), 0.7, 0.7), Vector3(0.5, 0.08, 0.5), rubber)
		# saçak: dört direk + beyaz çatı + lacivert alın
		for cx in [-4.4, 4.4]:
			for cz in [1.2, 4.6]:
				VM.box(st, Vector3(float(cx), 1.75, float(cz)), Vector3(0.14, 3.1, 0.14), steel)
		VM.box(st, Vector3(0, 3.35, 2.9), Vector3(9.8, 0.16, 4.8), white)
		VM.box(st, Vector3(0, 3.05, 0.48), Vector3(9.8, 0.5, 0.08), navy)
		VM.box(st, Vector3(0, 3.05, 5.32), Vector3(9.8, 0.5, 0.08), navy)
		_ring(st, Vector3(-4.48, 1.4, 3.0))
		# bekleme bankı
		VM.box(st, Vector3(3.2, 0.62, 4.6), Vector3(2.4, 0.08, 0.45), _c(0.5, 0.33, 0.18))
		VM.box(st, Vector3(3.2, 0.42, 4.6), Vector3(0.1, 0.4, 0.4), steel)
		# ponton korkuluğu (iskele ağzı açık)
		_rail_x(st, -4.95, 0.21, 0.5, 5.2, white)
		_rail_x(st, 4.95, 0.21, 0.5, 5.2, white)
		# iskele köprüsü: pontondan kıyıya, yükseklik kıyıya doğru artar
		var seg: int = int(ceil((lz - 5.2) / 2.0))
		for k in seg:
			var z0: float = 5.2 + float(k) * 2.0
			var f: float = (float(k) + 0.5) / float(maxi(seg, 1))
			var cx2: float = lx * f
			var y: float = lerpf(0.21, hl + 0.05, f)
			VM.box(st, Vector3(cx2, y - 0.08, z0 + 1.0), Vector3(3.2, 0.16, 2.04), deck)
			VM.box(st, Vector3(cx2, y - 0.5, z0 + 1.0), Vector3(0.5, 0.7, 0.5), hull)        # ayak
			for sx in [-1.0, 1.0]:
				VM.box(st, Vector3(cx2 + float(sx) * 1.6, y + 0.48, z0 + 1.0), Vector3(0.05, 0.96, 0.05), white)
				VM.box(st, Vector3(cx2 + float(sx) * 1.6, y + 0.95, z0 + 1.0), Vector3(0.06, 0.06, 2.04), white)
		# turnikeler ve jeton gişesi kara tarafında
		var zt: float = maxf(lz - 1.2, 6.0)
		var yt: float = hl + 0.05
		for gx in [-1.0, 0.0, 1.0]:
			VM.box(st, Vector3(lx + float(gx), yt + 0.5, zt), Vector3(0.22, 1.0, 0.7), steel)
			VM.box(st, Vector3(lx + float(gx), yt + 1.03, zt - 0.2), Vector3(0.18, 0.06, 0.22), yellow)
		VM.box(st, Vector3(lx + 2.9, yt + 1.2, zt + 0.6), Vector3(1.6, 2.4, 1.4), navy)
		VM.box(st, Vector3(lx + 2.9, yt + 1.5, zt - 0.11), Vector3(1.0, 0.6, 0.02), _c(0.65, 0.82, 0.9))
		VM.box(st, Vector3(lx + 2.9, yt + 2.45, zt + 0.6), Vector3(1.8, 0.1, 1.6), white)
		node.mesh = st.commit()
		node.material_override = _mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end = 520.0
		_dock_root.add_child(node)
		# fenerler (gece yanar)
		var lst: SurfaceTool = SurfaceTool.new()
		lst.begin(Mesh.PRIMITIVE_TRIANGLES)
		for lxp in [-4.4, 4.4]:
			VM.box(lst, Vector3(float(lxp), 3.6, 1.2), Vector3(0.3, 0.3, 0.3), _c(1.0, 0.9, 0.7))
		VM.box(lst, Vector3(0, 3.24, 2.9), Vector3(3.0, 0.05, 0.25), _c(1.0, 0.95, 0.85))
		var lm: MeshInstance3D = MeshInstance3D.new()
		lm.mesh = lst.commit()
		lm.material_override = _lamp_mat
		lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lm.visibility_range_end = 700.0
		node.add_child(lm)
		# iskele adı saçak alnında, iki yüzde
		for fz in [0.43, 5.37]:
			var lab: Label3D = Label3D.new()
			lab.text = "%s  ·  %s" % [String(t["name"]).to_upper(), "ARABA VAPURU" if bool(t.get("car", false)) else "VAPUR İSKELESİ"]
			lab.font = FONT
			lab.font_size = 48
			lab.pixel_size = 0.006
			lab.modulate = Color(1, 1, 1)
			lab.outline_size = 0
			lab.double_sided = false
			lab.visibility_range_end = 160.0
			lab.position = Vector3(0, 3.05, float(fz))
			lab.rotation.y = PI if float(fz) < 1.0 else 0.0
			node.add_child(lab)


func _process(delta: float) -> void:
	if _wd == null or _wd.main == null or _wd.main.traffic == null:
		return
	var vl = _wd.main.vapur
	if vl == null:
		return
	_t += delta
	if String(vl._key) != _dock_key:
		_dock_key = String(vl._key)
		_build_docks(vl.terms)
	var nk: float = float(_wd.night_k)
	_lamp_mat.emission_energy_multiplier = lerpf(0.15, 3.0, nk)
	_gull_mat.set_shader_parameter("night", nk)
	var tr0 = _wd.main.traffic
	var me: Vector3 = _wd.p3(_wd.main.player.position, 0.0)
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam != null:
		me = cam.global_position
	var cands: Array = []
	for v in preload("res://world/trafik_lod.gd").ozel(tr0):   # v461 kısa liste
		var p: Dictionary = tr0.paths[int(v["path"])]
		if String(p["kind"]) != "vapur" or bool(p.get("araba", false)):
			continue                               # v68: araba vapurunda yolcu güvertesi katmanı yok (açık araç güvertesi)
		var pose: Array = tr0.pose_of(v)
		var w: Vector3 = _wd.p3(pose[0], WATER_Y)
		var d: float = w.distance_to(me)
		if d < RANGE_M:
			cands.append([d, w, pose[1], v])
	cands.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for i in _slots.size():
		var sl: Array = _slots[i]
		var root: Node3D = sl[0]
		if i >= cands.size():
			root.visible = false
			continue
		var c: Array = cands[i]
		var w2: Vector3 = c[1]
		var v2: Dictionary = c[3]
		root.visible = true
		root.transform = HV.ship_xf(tr0, v2, Transform3D(TR.tilt(w2, _wd.yaw_of(c[2]), 2.0), w2))
		var nm: String = NAMES[int(v2["path"]) % NAMES.size()]
		if HV.is_halic(tr0, v2):
			nm = String(HV.NAMES[int(v2["path"]) % HV.NAMES.size()])
		for lab in sl[1]:
			if (lab as Label3D).text != nm:
				(lab as Label3D).text = nm
		# çaycı kıç güvertesinde gidip gelir
		var cay: MeshInstance3D = sl[2]
		var ph: float = fposmod(_t * 0.22 + float(i) * 0.37, 2.0)
		var u: float = ph if ph < 1.0 else 2.0 - ph
		cay.position = Vector3(lerpf(-2.6, 2.6, u), DECK_Y, 14.4)
		cay.rotation.y = -PI / 2.0 if ph < 1.0 else PI / 2.0
		var fl: Node3D = sl[3]
		fl.rotation.y = sin(_t * 3.1 + float(i)) * 0.35
		var docked: bool = float(v2.get("hold", 0.0)) > 1.0 and v2.has("face")
		(sl[4] as MeshInstance3D).visible = docked
	_update_gulls(cands, delta)


func _update_gulls(cands: Array, delta: float) -> void:
	var vl = _wd.main.vapur
	if cands.is_empty():
		_gull_mm.visible_instance_count = 0
		return
	var c0: Array = cands[0]
	if bool(vl.riding) and not (vl._veh as Dictionary).is_empty():
		for c in cands:
			if is_same(c[3], vl._veh):
				c0 = c
	var w: Vector3 = c0[1]
	var bas0: Basis = Basis(Vector3.UP, _wd.yaw_of(c0[2]))
	var stern: Vector3 = w + bas0 * Vector3(0.0, 0.0, HV.plan_z(_wd.main.traffic, c0[3], 22.0))
	if int(vl.gull_feed) != _feed_seen:
		_feed_seen = int(vl.gull_feed)
		_dive_t = 0.0
	if _dive_t >= 0.0:
		_dive_t += delta
		if _dive_t > 2.4:
			_dive_t = -1.0
	_gull_mm.visible_instance_count = GULLS
	for i in GULLS:
		var g: Array = _gull_p[i]
		var a: float = float(g[3]) + _t * float(g[2])
		var r: float = float(g[0])
		var pos: Vector3 = stern + Vector3(cos(a) * r, float(g[1]) + sin(_t * 0.7 + float(i)) * 0.6, sin(a) * r)
		var tang: Vector3 = Vector3(-sin(a), 0.0, cos(a)) * signf(float(g[2]))
		if i == 0 and _dive_t >= 0.0:
			# simit atıldı: martı kıç korkuluğunun üstüne dalar, simidi kapıp yükselir
			var target: Vector3 = w + bas0 * Vector3(0.6, DECK_Y + 1.9, 16.8)
			var k: float = sin(clampf(_dive_t / 2.4, 0.0, 1.0) * PI)
			var np: Vector3 = pos.lerp(target, k)
			tang = (target - pos).normalized() if _dive_t < 1.2 else (pos - target).normalized()
			pos = np
		var fwd: Vector3 = -tang
		if fwd.length() < 0.01:
			fwd = Vector3.FORWARD
		var b: Basis = Basis.looking_at(-fwd, Vector3.UP) if absf(fwd.normalized().dot(Vector3.UP)) < 0.98 else Basis.IDENTITY
		_gull_mm.set_instance_transform(i, Transform3D(b, pos))


# world3d._update_player çağırır: vapurdayken oyuncu kıç güvertesinde durur. true = yerleştirildi.
func place_player(pr: Node3D) -> bool:
	if not ENABLED or _wd == null:
		return false
	var vl = _wd.main.vapur
	if vl == null or not bool(vl.riding) or (vl._veh as Dictionary).is_empty():
		return false
	var pose: Array = _wd.main.traffic.pose_of(vl._veh)
	var w: Vector3 = _wd.p3(pose[0], WATER_Y)
	var b: Basis = TR.tilt(w, _wd.yaw_of(pose[1]), 2.0)
	var dk: Vector3 = Vector3(1.4, DECK_Y, 15.2)
	if VH.DECK_WALK:
		dk = vl.deck
		if bool(vl.sitting):
			dk.y -= 0.42                         # bankta otururken alçal
	pr.position = HV.ship_xf(_wd.main.traffic, vl._veh, Transform3D(b, w)) * dk   # v92: Haliç tipinde plan × ölçek
	return true
