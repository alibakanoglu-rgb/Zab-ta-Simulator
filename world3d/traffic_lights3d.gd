extends Node3D
# Trafik ışığı direkleri (mantık: world/traffic_lights.gd). Her kavşak köşesinde bir direk, tepesinde iki kafa:
# biri kuzey-güney akışına (ön/arka yüzde), biri doğu-batı akışına (yan yüzlerde) bakar.
# Lambalar kafanın içinden geçen ince kutular: iki yüzden de görünür. Durum değişince yalnızca malzeme değişir.

const TL = preload("res://world/traffic_lights.gd")
const PX_PER_M: float = 8.0
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const LAMP_COLS: Array = [Color(0.2, 1.0, 0.35), Color(1.0, 0.75, 0.1), Color(1.0, 0.15, 0.1)]   # yeşil, sarı, kırmızı

var main
var _rev: int = -1
var _poles: Array = []
var _lamps: Array = [[[], [], []], [[], [], []]]   # eksen → renk → MeshInstance3D listesi
var _on: Array = []
var _off: Array = []
var _last: Array = [-1, -1]
var _pole_j: Array = []          # v249 direğin kavşak merkezi (px)
var _pole_l: Array = []          # v249 direğin 6 lambası
var _sonuk_anah: String = ""
var _pole_mat: StandardMaterial3D
var _head_mat: StandardMaterial3D


func setup(m) -> void:
	main = m
	_pole_mat = StandardMaterial3D.new()
	_pole_mat.albedo_color = Color(0.25, 0.27, 0.28)
	_head_mat = StandardMaterial3D.new()
	_head_mat.albedo_color = Color(0.08, 0.08, 0.09)
	for c in LAMP_COLS:
		var col: Color = c
		var on: StandardMaterial3D = StandardMaterial3D.new()
		on.albedo_color = col
		on.emission_enabled = true
		on.emission = col
		on.emission_energy_multiplier = 2.5
		_on.append(on)
		var off: StandardMaterial3D = StandardMaterial3D.new()
		off.albedo_color = col * 0.18
		_off.append(off)


func _mi(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _rebuild() -> void:
	for p in _poles:
		(p as Node3D).queue_free()
	_poles.clear()
	_lamps = [[[], [], []], [[], [], []]]
	_last = [-1, -1]
	_pole_j.clear()
	_pole_l.clear()
	if not TL.ENABLED:
		return
	for j in main.lights.junctions:
		for q in j["poles"]:
			var qp: Vector2 = q
			var ll: Array = []
			var root: Node3D = Node3D.new()
			root.position = Vector3(qp.x / PX_PER_M, TR.at(qp.x / PX_PER_M, qp.y / PX_PER_M), qp.y / PX_PER_M)   # v56 yokuş
			add_child(root)
			_poles.append(root)
			_mi(root, Vector3(0.16, 3.6, 0.16), Vector3(0.0, 1.8, 0.0), _pole_mat)
			# kuzey-güney kafası: lambalar Z yüzlerinde
			_mi(root, Vector3(0.36, 1.0, 0.3), Vector3(0.0, 3.4, 0.0), _head_mat)
			for c in 3:
				var y: float = 3.72 - float(2 - c) * 0.32
				var l: MeshInstance3D = _mi(root, Vector3(0.22, 0.22, 0.34), Vector3(0.0, y, 0.0), _off[c])
				(_lamps[0][c] as Array).append(l)
				ll.append(l)
			# doğu-batı kafası: biraz aşağıda, lambalar X yüzlerinde
			_mi(root, Vector3(0.3, 1.0, 0.36), Vector3(0.0, 2.3, 0.0), _head_mat)
			for c2 in 3:
				var y2: float = 2.62 - float(2 - c2) * 0.32
				var l2: MeshInstance3D = _mi(root, Vector3(0.34, 0.22, 0.22), Vector3(0.0, y2, 0.0), _off[c2])
				(_lamps[1][c2] as Array).append(l2)
				ll.append(l2)
			_pole_j.append(j["p"])
			_pole_l.append(ll)


func _process(_d: float) -> void:
	if main == null or main.lights == null or not TL.ENABLED:
		return
	if int(main.lights.revision) != _rev:
		_rev = int(main.lights.revision)
		_rebuild()
	# v249 elektrik kesintisi: söndürme alanı değişince bütün lambalar yeniden boyanır
	var anah: String = "%d|%d|%d|%d|%d" % [int(TL.SONUK_R), int(TL.SONUK_C.x), int(TL.SONUK_C.y), int(TL.YONETILEN.x), int(TL.YONETILEN.y)]
	if anah != _sonuk_anah:
		_sonuk_anah = anah
		_last = [-1, -1]
	var deg: bool = false
	for axis in 2:
		var s: int = main.lights.state(axis)
		# kırmızı = 2, sarı = 1, yeşil = 0 → lamba sırası LAMP_COLS ile aynı
		if s == int(_last[axis]):
			continue
		_last[axis] = s
		deg = true
		for c in 3:
			var mat: Material = _on[c] if c == s else _off[c]
			for l in _lamps[axis][c]:
				(l as MeshInstance3D).material_override = mat
	if deg and TL.SONUK_R > 0.0:
		for i in _pole_l.size():
			if not TL.sonuk(_pole_j[i]):
				continue
			var ll: Array = _pole_l[i]
			for k in ll.size():
				(ll[k] as MeshInstance3D).material_override = _off[k % 3]
