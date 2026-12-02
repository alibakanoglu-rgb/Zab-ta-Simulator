extends Node3D
# v124 U6b: Park etmiş araçlarda ışık — gece kaldırıma park eden araçlar (world/gece_trafik.gd "park" bayrağı)
# artık ölü kutular değil:
#  - Bir kısmı "dörtlüleri yakıp" bekliyor: dört köşede turuncu, saniyede ~1.4 kez yanıp sönen sinyal
#    (İstanbul klasiği: "iki dakikalığına bıraktım abi").
#  - Diğerlerinin bir kısmında torpido üstünde kırmızı alarm ışığı ara ara göz kırpıyor.
#  - Yalnız binek gövdeli araçlar (araba, klasik, taksi); oyuncuya 90 m içindekiler (en fazla 48 araç).
# Bağlantı: world3d.setup → `park_isik`; kendi _process'i (0.25 sn'de bir aday toplar, her kare yanıp söner).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const PX: float = 8.0
const RANGE_M: float = 90.0
const MAX_CARS: int = 48
const SEDAN: Array = ["car", "classic", "taxi"]
# sedan gövdesi (vehicle_mesh.sedan): l = 4.3, far z = −2.17, stop z = +2.19, y ≈ 0.76; model −Z'ye bakar
const HAZ: Array = [Vector3(-0.82, 0.76, -2.18), Vector3(0.82, 0.76, -2.18), Vector3(-0.82, 0.78, 2.2), Vector3(0.82, 0.78, 2.2)]
const LED: Vector3 = Vector3(-0.32, 1.09, -0.86)

var _wd = null
var _haz_mm: MultiMesh = null
var _led_mm: MultiMesh = null
var _scan_t: float = 0.0
var _haz_list: Array = []                 # [Transform3D, faz]
var _led_list: Array = []


func _init() -> void:
	_haz_mm = _mk(BoxMesh.new(), Vector3(0.17, 0.1, 0.05), Color(1.0, 0.62, 0.1), 4.0, MAX_CARS * 4)
	_led_mm = _mk(BoxMesh.new(), Vector3(0.045, 0.03, 0.045), Color(1.0, 0.1, 0.08), 6.0, MAX_CARS)


func setup(wd) -> void:
	_wd = wd


func _mk(bm: BoxMesh, size: Vector3, col: Color, energy: float, cap: int) -> MultiMesh:
	bm.size = size
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	bm.material = m
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bm
	mm.instance_count = cap
	mm.visible_instance_count = 0
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mm


func _process(delta: float) -> void:
	if not ENABLED or _wd == null or _wd.main == null:
		return
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = 0.25
		_scan()
	var t: float = float(Time.get_ticks_msec()) / 1000.0
	var n: int = 0
	for e in _haz_list:
		var a: Array = e
		if fmod(t * 1.4 + float(a[1]), 1.0) < 0.5:          # dörtlü: yarım periyot yanık
			var xf: Transform3D = a[0]
			for c in HAZ:
				_haz_mm.set_instance_transform(n, xf * Transform3D(Basis.IDENTITY, c))
				n += 1
	_haz_mm.visible_instance_count = n
	var k: int = 0
	for e2 in _led_list:
		var b: Array = e2
		if fmod(t * 0.5 + float(b[1]), 1.0) < 0.12:         # alarm: 2 sn'de bir kısa göz kırpma
			var xf2: Transform3D = b[0]
			_led_mm.set_instance_transform(k, xf2 * Transform3D(Basis.IDENTITY, LED))
			k += 1
	_led_mm.visible_instance_count = k


func _scan() -> void:
	_haz_list.clear()
	_led_list.clear()
	var m = _wd.main
	var vs: Array = m.traffic.vehicles
	var kinds: Array = _wd._veh_kind
	if kinds.size() != vs.size():
		return
	var me: Vector2 = m.player.position
	var rg: float = RANGE_M * PX
	for i in vs.size():
		var v: Dictionary = vs[i]
		if not bool(v.get("park", false)):
			continue
		var kc: Array = kinds[i]
		if not SEDAN.has(String(kc[0])):
			continue
		var pose: Array = m.traffic.pose_of(v)
		var p: Vector2 = pose[0]
		if p.distance_to(me) > rg:
			continue
		var h: int = absi(hash(i * 131 + 17)) % 100
		if h >= 75:
			continue                                          # sessizce park etmiş, ışık yok
		var d: Vector2 = pose[1]
		var x: float = p.x / PX
		var z: float = p.y / PX
		var w: Vector3 = Vector3(x, TR.at(x, z), z)
		var xf: Transform3D = Transform3D(TR.tilt(w, atan2(-d.x, -d.y), 2.0), w)
		var ph: float = float(h) * 0.137
		if h < 35:
			_haz_list.append([xf, ph])
		else:
			_led_list.append([xf, ph])
		if _haz_list.size() + _led_list.size() >= MAX_CARS:
			break
