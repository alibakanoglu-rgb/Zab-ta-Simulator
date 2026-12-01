extends Node
# v44 H5c: Durağa yanaşan belediye otobüsü.
# Oyuncunun 20-110 m çevresindeki bir otobüs durağına (FLIFE.stops) arada bir otobüs gelir: yol boyunca yavaşlayarak
# yanaşır, kapılarını açar, durakta bekleyen yayalar (v42) kapıya yürüyüp biner (şehrin uzak bir durağında "inerler"),
# kapılar kapanır, otobüs hızlanıp gider. Durduğu sürece arkadaki trafik bekler (vehicles.gd obstacles) ve oyuncu
# içinden geçemez (Game "otobus" kapsülü). Binilebilir otobüs (oyuncu) U4 işi.
# KAPATMA: ENABLED = false → otobüs gelmez; durakta bekleyenler v42'deki gibi süre dolunca dağılır.

const ENABLED: bool = true
const FLIFE = preload("res://world/furniture_life.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const ROAD: int = 5
const LANE_M: float = 2.0                   # durak noktasından (bank önü) yola doğru otobüs ekseni
const HALF_L: float = 6.0
const LINES: Array = [
	"Şoför: \"Arkaya ilerleyelim, arkada yer var!\"",
	"Şoför: \"Kartını basmayan inmesin, bassın da insin!\"",
	"Şoför: \"Merkez'e gitmez, garaja çekiyorum... Şaka şaka, binin.\"",
	"Yolcu: \"Kaptan, bir sonraki durakta inecek var!\"",
	"Şoför: \"Kapıda durmayalım, kapı da bir şey değil!\"",
	"Yolcu: \"Açın şu camı, sauna mı burası!\"",
]
const SIGNS: Array = ["14K MERKEZ", "22 SANAYİ", "8B OTOGAR", "41 HASTANE", "50Ü ÜNİVERSİTE", "36 ÇARŞI"]

var main
var _bus: Node3D
var _doors: Array = []                      # [MeshInstance3D, kapalı yerel konum]
var _sign: Label3D
var _say: Label3D
var _state: int = 0                         # 0 yok, 1 yanaşıyor, 2 durdu, 3 kalkıyor
var _cool: float = 25.0
var _si: int = -1
var _b: Vector2 = Vector2.ZERO              # durma noktası (px)
var _d: Vector2 = Vector2.ZERO              # gidiş yönü (birim)
var _s: float = 0.0                         # durma noktasına göre konum (m, - önce)
var _l2: float = 0.0                        # kalkıştan sonra gideceği yol (m)
var _v: float = 0.0
var _t: float = 0.0
var _say_t: float = 0.0
var _door_k: float = 0.0
var _boarded: bool = false


func setup(m) -> void:
	main = m
	if not ENABLED:
		return
	_bus = Node3D.new()
	_bus.name = "DurakOtobusu"
	_bus.visible = false
	m.w3d.add_child(_bus)
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = VM.bus()
	body.material_override = m.w3d.veh_mat                 # gece farları ve hat tabelası parlar (world3d night uniform)
	_bus.add_child(body)
	for z in [-4.9, 0.6]:                                   # sağ yan: ön ve orta kapı (yerel +X kaldırım tarafı)
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		VM.box(st, Vector3(0, 1.45, 0), Vector3(0.05, 2.5, 1.15), Color(0.2, 0.24, 0.27, 0.5))
		VM.box(st, Vector3(0.01, 1.45, 0), Vector3(0.05, 2.5, 0.06), Color(0.85, 0.85, 0.84, 0.5))
		var dm: MeshInstance3D = MeshInstance3D.new()
		dm.mesh = st.commit()
		dm.material_override = m.w3d.veh_mat
		var cp: Vector3 = Vector3(1.3, 0.0, float(z))
		dm.position = cp
		_bus.add_child(dm)
		_doors.append([dm, cp])
	_sign = Label3D.new()
	_sign.font_size = 40
	_sign.font = FONT
	_sign.pixel_size = 0.0055
	_sign.modulate = Color(0.12, 0.06, 0.0)
	_sign.outline_size = 0
	_sign.position = Vector3(0.0, 2.85, -6.06)
	_sign.rotation = Vector3(0.0, PI, 0.0)                  # Label3D +Z'ye bakar; otobüsün önü -Z
	_bus.add_child(_sign)
	_say = Label3D.new()
	_say.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_say.font_size = 38
	_say.font = FONT
	_say.pixel_size = 0.011
	_say.outline_size = 14
	_say.modulate = Color(1.0, 0.95, 0.6)
	_say.outline_modulate = Color(0, 0, 0, 0.85)
	_say.position = Vector3(0.0, 4.4, -3.5)
	_say.visible = false
	_bus.add_child(_say)


func _process(delta: float) -> void:
	if not ENABLED or main == null or _bus == null or Game.paused:
		return
	match _state:
		0:
			_cool -= delta
			if _cool <= 0.0:
				_cool = 4.0
				_try_spawn()
		1:
			var rem: float = -_s
			_v = minf(9.0, sqrt(2.0 * 1.4 * maxf(rem, 0.0)) + 0.4)
			_s = minf(0.0, _s + _v * delta)
			if _s >= -0.02:
				_s = 0.0
				_v = 0.0
				_state = 2
				_t = randf_range(11.0, 15.0)
				_boarded = false
				_set_obstacle(true)
		2:
			_t -= delta
			_door_k = minf(1.0, _door_k + delta * 1.5) if _t > 1.2 else maxf(0.0, _door_k - delta * 1.5)
			if not _boarded and _door_k > 0.9:
				_boarded = true
				_board()
			if _t <= 0.0:
				_door_k = 0.0
				_state = 3
				_set_obstacle(false)
		3:
			_v = minf(10.0, _v + 1.3 * delta)
			_s += _v * delta
			if _s > _l2:
				_hide()
	if _state != 0 and _si >= FLIFE.stops.size():
		_hide()                                         # bölge değişti: durak listesi yenilendi
	if _state != 0:
		_place()
	if _say.visible:
		_say_t -= delta
		if _say_t <= 0.0:
			_say.visible = false


func _hide() -> void:
	_state = 0
	_bus.visible = false
	_say.visible = false
	_cool = randf_range(35.0, 80.0)
	_set_obstacle(false)


# Durak noktasından d yönünde kaç metre kesintisiz yol var (6 m adım, en çok maxm).
func _road_run(b: Vector2, d: Vector2, maxm: float) -> float:
	var m: float = 0.0
	while m < maxm:
		var q: Vector2 = b + d * (m + 6.0) * PX
		if Game.tile_type(q) != ROAD:
			break
		m += 6.0
	return m


func _try_spawn() -> void:
	var me: Vector2 = main.player.position
	var best: int = -1
	var best_score: float = -1.0
	for i in FLIFE.stops.size():
		if FLIFE.v67_of.has(i):
			continue                                    # v90: cadde durağına bağlı; gerçek otobüs gelir (durak_binis.gd)
		var st: Array = FLIFE.stops[i]
		var sp: Vector2 = st[0]
		var dist: float = sp.distance_to(me) / PX
		if dist < 20.0 or dist > 110.0:
			continue
		var w: Array = main.flife._waiters.get(i, [])
		var score: float = float(w.size()) * 10.0 + randf() * 5.0
		if score > best_score:
			best_score = score
			best = i
	if best < 0:
		return
	var st2: Array = FLIFE.stops[best]
	var out: Vector2 = st2[1]
	var sp2: Vector2 = st2[0]
	var d: Vector2 = Vector2(-out.y, out.x)               # sağdan akan trafik: kaldırım otobüsün sağında
	var b: Vector2 = sp2 + out * LANE_M * PX
	if Game.tile_type(b) != ROAD:
		_cool = 10.0
		return
	var back: float = _road_run(b, -d, 60.0)
	var fwd: float = _road_run(b, d, 60.0)
	if back < 24.0 or fwd < 18.0:
		_cool = 10.0
		return
	_si = best
	_b = b
	_d = d
	_s = -back
	_l2 = fwd
	_v = 9.0
	_door_k = 0.0
	_state = 1
	_sign.text = String(SIGNS[absi(hash(best)) % SIGNS.size()])
	_bus.visible = true
	_place()


func _place() -> void:
	var p: Vector2 = _b + _d * _s * PX
	_bus.position = Vector3(p.x / PX, 0.0, p.y / PX)
	_bus.rotation = Vector3(0.0, atan2(-_d.x, -_d.y), 0.0)
	for e in _doors:
		var ea: Array = e
		var dm: MeshInstance3D = ea[0]
		var cp: Vector3 = ea[1]
		dm.position = cp + Vector3(0.12 * _door_k, 0.0, 0.85 * _door_k)


func _board() -> void:
	var st: Array = FLIFE.stops[_si]
	var sp: Vector2 = st[0]
	var out: Vector2 = st[1]
	var door: Vector2 = sp + out * 0.6 * PX + _d * 4.9 * PX      # ön kapının önü, bordür kenarı
	if not Game.is_land(door):
		door = sp + _d * 4.0 * PX
	var n: int = main.flife.board_stop(_si, door, 30.0)
	var me: Vector2 = main.player.position
	if me.distance_to(_b) < 30.0 * PX:
		var line: String = String(LINES[randi() % LINES.size()])
		if n == 0:
			line = "Şoför: \"Kimse yok mu? Peki, kimse yok.\""
		_say.text = line
		_say.visible = true
		_say_t = 5.0


func _set_obstacle(on: bool) -> void:
	if main.traffic != null and "obstacles" in main.traffic:
		main.traffic.obstacles = [_b - _d * HALF_L * PX, _b, _b + _d * HALF_L * PX] if on else []
	if on and main.player.position.distance_to(_b) > 4.0 * PX:
		Game.set_solids("otobus", [[_b - _d * (HALF_L - 1.3) * PX, _b + _d * (HALF_L - 1.3) * PX, 1.3 * PX]])
	else:
		Game.set_solids("otobus", [])
