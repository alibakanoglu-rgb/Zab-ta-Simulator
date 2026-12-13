extends Node
# v55 U1: Binilebilir T1 tramvayı.
#  - "ray1" hattındaki tramvaylar transit.json "T1 Tramvay" duraklarında DWELL saniye durur (vehicles.gd "hold").
#  - Durakta E → toplu taşıma menüsünün başında "T1 tramvayını bekle ve bin": kart basılır, en uygun tramvay
#    ~15 sn uzaktan yaklaşır, durunca oyuncu biner. Yolculukta oyuncu gizlenir, kamera tramvayı izler,
#    HUD'da sonraki durak yazar. Tramvay bir durakta dururken E ile inilir (perona).
#  - Her T1 durağına 3D peron: iki yan peron, sarı kabartma şerit, cam saçak, rüzgârlık, bank, durak tabelası,
#    İstanbulkard turnikeleri ve kart dolum makinesi.
# KAPATMA: ENABLED = false → tramvaylar duraklarda durmaz, peron çizilmez, menüde yalnız eski "ışınlanma" seferleri.

const ENABLED: bool = true
const LINE_NAME: String = "T1 Tramvay"
const PATH_ID: String = "ray1"
const DWELL: float = 7.0
const PLAT_OFF: float = 1.5                # v107: çift hat (raylar eksenden ±1.75 m) → peronlar 1.5 m dışarıda
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const APPROACH_PX: float = 900.0            # bekleme başlayınca tramvay bu kadar geriden gelir (~15 sn)
const MAX_PROJ_PX: float = 3400.0           # durak mekânı raya en fazla bu kadar uzak (harita taslak: bazı duraklar raydan uzak)
const NEAR_PX: float = 110.0                # peronda sayılma (E ile bekle-bin)
const FAR_PX: float = 220.0                 # menüden binerken perona en fazla bu kadar uzak olunabilir
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const SOZLER: Array = [
	"Anons: \"Lütfen kapılardan uzak durunuz.\" Kimse uzak durmadı.",
	"Bir teyze yer verdin mi diye seni süzüyor. Ayaktasın zaten.",
	"Turist haritayı ters tutuyor; Sultanahmet'i soruyor, Sultanahmet'tesiniz.",
	"Vatman zile basıyor: dıııın dıııın. Rayda simitçi var.",
	"Kapı kapanırken son anda biri atladı. Alkış koptu.",
	"Arka tarafta biri hoparlörden türkü dinliyor. Kimse bir şey demiyor.",
]

var main
var riding: bool = false
var waiting: bool = false
var _pi: int = -1
var _stations: Array = []                   # [s (px), mekân id, ad, konum px, yön]
var _key: String = ""
var _veh: Dictionary = {}
var _board_i: int = -1
var _wait_t: float = 0.0
var _fare: int = 27
var _prev_s: Dictionary = {}                # araç dizini → önceki s
var _ann_i: int = -1
var _root: Node3D


func setup(m) -> void:
	main = m


func _line() -> Dictionary:
	for line in main.transit.get("lines", []):
		if String(line.get("n", "")) == LINE_NAME:
			return line
	return {}


# Bölge ya da hat sayısı değişince durakları rayın üstüne izdüşür, peronları kur.
func _ensure() -> void:
	var tr0 = main.traffic
	var key: String = "%s|%d" % [Game.region, tr0.paths.size()]
	if key == _key:
		return
	_key = key
	_pi = -1
	_stations = []
	_prev_s = {}
	riding = false
	waiting = false
	if _root != null:
		_root.queue_free()
		_root = null
	for i in tr0.paths.size():
		if String(tr0.paths[i]["id"]) == PATH_ID:
			_pi = i
	var line: Dictionary = _line()
	if _pi < 0 or line.is_empty():
		return
	_fare = int(line.get("ucret", 27))
	var p: Dictionary = tr0.paths[_pi]
	var pts: PackedVector2Array = p["pts"]
	var cum: PackedFloat32Array = p["cum"]
	for sid in line["stops"]:
		var id: int = int(sid)
		if not Game.by_id.has(id):
			continue
		var vp: Vector2 = Game.pos_of(id)
		var best_d: float = 1e9
		var best_s: float = 0.0
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var ab: Vector2 = b - a
			var l2: float = ab.length_squared()
			var t: float = 0.0 if l2 <= 0.0 else clampf((vp - a).dot(ab) / l2, 0.0, 1.0)
			var q: Vector2 = a + ab * t
			var d: float = q.distance_to(vp)
			if d < best_d:
				best_d = d
				best_s = cum[i - 1] + sqrt(l2) * t
		if best_d > MAX_PROJ_PX:
			continue
		best_s = clampf(best_s, 60.0, float(p["len"]) - 60.0)
		var dup: bool = false
		for e in _stations:
			if absf(float(e[0]) - best_s) < 240.0:
				dup = true                                # aynı ray noktasına düşen ikinci durak: peron üst üste binmesin
		if dup:
			continue
		var smp: Array = tr0._sample(p, best_s)
		_stations.append([best_s, id, String(Game.by_id[id]["n"]), smp[0], smp[1]])
	_stations.sort_custom(func(x, y): return float(x[0]) < float(y[0]))
	_build_platforms()


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	_ensure()
	if _pi < 0 or _stations.is_empty():
		return
	var vs: Array = main.traffic.vehicles
	for vi in vs.size():
		var v: Dictionary = vs[vi]
		if int(v["path"]) != _pi:
			continue
		var s: float = float(v["s"])
		var ps: float = float(_prev_s.get(vi, s))
		_prev_s[vi] = s
		if float(v.get("hold", 0.0)) > 0.0:
			continue
		v.erase("at")
		for si in _stations.size():
			var ss: float = float(_stations[si][0])
			if (ps < ss and s >= ss) or (ps > ss and s <= ss):
				v["s"] = ss
				v["hold"] = DWELL
				v["at"] = si
				_prev_s[vi] = ss
				if riding and is_same(v, _veh):
					main._on_toast("Durak: %s. Kapılar açıldı — E ile in." % String(_stations[si][2]))
				break
	if waiting:
		_wait_t += delta
		var bi: Vector2 = _stations[_board_i][3]
		if main.player.position.distance_to(bi) > 420.0:
			waiting = false
			main._on_toast("Duraktan uzaklaştın; tramvay sensiz gitti. Kart parası yandı, tramvay seni beklemez.")
		elif float(_veh.get("hold", 0.0)) > 0.0 and int(_veh.get("at", -1)) == _board_i:
			waiting = false
			riding = true
			_ann_i = -1
			Sfx.play("tramvay", -6.0)
			main._on_toast("T1'e bindin. %s" % SOZLER[randi() % SOZLER.size()])
		elif _wait_t > 45.0:
			_veh["s"] = float(_stations[_board_i][0])     # takıldıysa: tramvay "geldi"
			_veh["hold"] = DWELL
			_veh["at"] = _board_i
	if riding:
		var pose: Array = main.traffic.pose_of(_veh)
		main.player.position = pose[0]
		main.heading = pose[1]
		main.last_move = Vector2.ZERO


# Durakta menüden seçilir.
func wait_for(station: int) -> void:
	if riding or waiting:
		return
	_ensure()
	var si: int = -1
	for i in _stations.size():
		if int(_stations[i][1]) == station:
			si = i
	if si < 0:
		main._on_toast("Bu durağın rayı bulunamadı. Tramvay bugün grevde (aslında harita hatası).")
		return
	var pp: Vector2 = _stations[si][3]
	var away: Vector2 = pp - main.player.position
	if away.length() > FAR_PX:
		main._on_toast("T1 peronu %d m ötede, %s yönünde (rayın üstünde, cam saçaklı). Perona yürü, orada E'ye bas." % [int(away.length() / 8.0), _yon(away)])
		return
	if Game.money < _fare:
		main._on_toast("Bakiye yetersiz. Turnike seni reddetti, arkadaki teyze iç çekti.")
		return
	Game.money -= _fare
	Game.stat("harcama", _fare)
	var p: Dictionary = main.traffic.paths[_pi]
	var ss: float = float(_stations[si][0])
	var best: int = -1
	var best_d: float = 1e18
	var vs: Array = main.traffic.vehicles
	for vi in vs.size():
		if int(vs[vi]["path"]) != _pi:
			continue
		var d: float = absf(float(vs[vi]["s"]) - ss)
		if d < best_d:
			best_d = d
			best = vi
	if best < 0:
		main._on_toast("Hatta tramvay yok. Vatman çay molasında.")
		Game.money += _fare
		return
	_veh = vs[best]
	var held_here: bool = float(_veh.get("hold", 0.0)) > 0.0 and int(_veh.get("at", -1)) == si
	if not held_here:
		var dir: float = 1.0 if ss > APPROACH_PX else -1.0
		var s0: float = clampf(ss - dir * APPROACH_PX, 0.0, float(p["len"]))
		_veh["s"] = s0
		_veh["dir"] = dir
		_veh["hold"] = 0.0
		_veh.erase("at")
		_prev_s[best] = s0
	_board_i = si
	_wait_t = 0.0
	waiting = true
	Game.stat("yolculuk")
	main._on_toast("İstanbulkard'ı bastın (%d ₺). T1 yaklaşıyor; sarı çizginin gerisinde bekle." % _fare)


# E tuşu: binmişken durakta in. true = tuş kullanıldı.
func key_e() -> bool:
	if not ENABLED:
		return false
	if not riding:
		var ni: int = _near_platform()
		if ni >= 0 and not waiting:
			wait_for(int(_stations[ni][1]))
			return true
		return false
	if float(_veh.get("hold", 0.0)) <= 0.0 or int(_veh.get("at", -1)) < 0:
		main._on_toast("Kapılar ancak durakta açılır. Vatman bey çok kuralcı.")
		return true
	var st: Array = _stations[int(_veh["at"])]
	var pose: Array = main.traffic.pose_of(_veh)
	var pos: Vector2 = pose[0]
	var dir: Vector2 = pose[1]
	var lat: Vector2 = Vector2(-dir.y, dir.x)
	var placed: bool = false
	for r in [24.0, 32.0, 44.0, 60.0, 90.0, 130.0]:
		for sg in [-1.0, 1.0]:                      # v107: önce sağ (çift hatta peron yolculuk yönünün sağında)
			var q: Vector2 = pos + lat * float(r) * float(sg)
			if not placed and main._fits(q):
				main.player.position = q
				placed = true
	if not placed:
		main.player.position = Game.pos_of(int(st[1]))
	riding = false
	var anlar: Array = main.transit.get("anlar", [])
	var an: String = String(anlar[randi() % anlar.size()]) if not anlar.is_empty() else ""
	main._on_toast("İndin: %s. %s" % [String(st[2]), an])
	return true


func _near_platform() -> int:
	if _pi < 0:
		return -1
	for i in _stations.size():
		if main.player.position.distance_to(_stations[i][3]) < NEAR_PX:
			return i
	return -1


func _yon(v: Vector2) -> String:
	var a: float = rad_to_deg(atan2(-v.y, v.x))          # 0 doğu, 90 kuzey (2D'de y aşağı = güney)
	var names: Array = ["doğu", "kuzeydoğu", "kuzey", "kuzeybatı", "batı", "güneybatı", "güney", "güneydoğu"]
	return names[int(round(fposmod(a, 360.0) / 45.0)) % 8]


func hud_prompt() -> Dictionary:
	if not ENABLED:
		return {}
	if waiting:
		return {"prompt": "T1 bekleniyor", "prompt_sub": "Tramvay yaklaşıyor · duraktan uzaklaşma"}
	if not riding:
		var ni: int = _near_platform()
		if ni >= 0:
			return {"prompt": "T1 peronu · " + String(_stations[ni][2]), "prompt_sub": "E: tramvayı bekle ve bin (%d ₺)" % _fare, "prompt_key": "E"}
		return {}
	var at: int = int(_veh.get("at", -1)) if float(_veh.get("hold", 0.0)) > 0.0 else -1
	if at >= 0:
		return {"prompt": "Durak: " + String(_stations[at][2]), "prompt_sub": "Kapılar açık · E ile in", "prompt_key": "E"}
	var s: float = float(_veh["s"])
	var dv: float = float(_veh["dir"])
	var nxt: String = ""
	var best: float = 1e18
	for st in _stations:
		var gap: float = (float(st[0]) - s) * dv
		if gap > 1.0 and gap < best:
			best = gap
			nxt = String(st[2])
	if nxt == "":
		nxt = "hat sonu (tramvay döner)"
	return {"prompt": "T1 Tramvay", "prompt_sub": "Sonraki durak: %s · fareyle etrafa bak" % nxt}


# --- 3D peronlar ---
func _box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	var p: Array = [Vector3(-h.x, -h.y, -h.z), Vector3(h.x, -h.y, -h.z), Vector3(h.x, -h.y, h.z), Vector3(-h.x, -h.y, h.z),
		Vector3(-h.x, h.y, -h.z), Vector3(h.x, h.y, -h.z), Vector3(h.x, h.y, h.z), Vector3(-h.x, h.y, h.z)]
	var faces: Array = [[4, 5, 6, 7, Vector3.UP, 1.0], [0, 3, 7, 4, Vector3.LEFT, 0.82], [1, 5, 6, 2, Vector3.RIGHT, 0.82],
		[0, 4, 5, 1, Vector3.FORWARD, 0.88], [3, 2, 6, 7, Vector3.BACK, 0.88]]
	for f in faces:
		var fa: Array = f
		var k: float = float(fa[5])
		st.set_color(Color(col.r * k, col.g * k, col.b * k))
		st.set_normal(fa[4])
		var a: Vector3 = c + (p[int(fa[0])] as Vector3)
		var b: Vector3 = c + (p[int(fa[1])] as Vector3)
		var cc: Vector3 = c + (p[int(fa[2])] as Vector3)
		var d: Vector3 = c + (p[int(fa[3])] as Vector3)
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(cc)
		st.add_vertex(a)
		st.add_vertex(cc)
		st.add_vertex(d)


func _build_platforms() -> void:
	if main.w3d == null:
		return
	_root = Node3D.new()
	_root.name = "T1Peronlar"
	main.w3d.add_child(_root)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.8
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var concrete: Color = Color(0.7, 0.69, 0.66)
	var yellow: Color = Color(0.95, 0.78, 0.15)
	var steel: Color = Color(0.6, 0.62, 0.65)
	var glass: Color = Color(0.62, 0.74, 0.8)
	var navy: Color = Color(0.1, 0.2, 0.42)
	var wood: Color = Color(0.55, 0.38, 0.22)
	for stn in _stations:
		var sa: Array = stn
		var pos: Vector2 = sa[3]
		var dir: Vector2 = sa[4]
		var z3: Vector3 = Vector3(dir.x, 0.0, dir.y).normalized()
		var x3: Vector3 = Vector3.UP.cross(z3).normalized()
		var node: MeshInstance3D = MeshInstance3D.new()
		# v56: peron yokuşta zemine oturur ve ray boyunca eğime yatar
		var c3: Vector3 = Vector3(pos.x / 8.0, TR.at(pos.x / 8.0, pos.y / 8.0), pos.y / 8.0)
		var slope: float = atan2(TR.at(c3.x + z3.x * 11.0, c3.z + z3.z * 11.0) - TR.at(c3.x - z3.x * 11.0, c3.z - z3.z * 11.0), 22.0)
		node.transform = Transform3D(Basis(x3, Vector3.UP, z3).rotated(x3, -slope), c3)
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for sg in [-1.0, 1.0]:
			var g: float = float(sg)
			_box(st, Vector3(g * (2.9 + PLAT_OFF), 0.15, 0), Vector3(2.4, 0.3, 22.0), concrete)               # peron
			_box(st, Vector3(g * (1.85 + PLAT_OFF), 0.305, 0), Vector3(0.3, 0.012, 22.0), yellow)            # kabartmalı şerit
			for zp in [-6.0, -2.0, 2.0, 6.0]:
				_box(st, Vector3(g * (3.75 + PLAT_OFF), 1.75, float(zp)), Vector3(0.12, 2.9, 0.12), steel)    # saçak direği
			_box(st, Vector3(g * (3.0 + PLAT_OFF), 3.25, 0), Vector3(2.7, 0.12, 14.0), glass)                 # cam saçak
			_box(st, Vector3(g * (1.72 + PLAT_OFF), 3.12, 0), Vector3(0.06, 0.36, 14.0), navy)                # saçak alnı (tabela)
			_box(st, Vector3(g * (4.02 + PLAT_OFF), 1.3, 0), Vector3(0.05, 2.0, 9.0), glass)                  # rüzgârlık
			_box(st, Vector3(g * (3.6 + PLAT_OFF), 0.52, 0.0), Vector3(0.45, 0.06, 2.4), wood)                # bank
			_box(st, Vector3(g * (3.6 + PLAT_OFF), 0.41, -1.0), Vector3(0.4, 0.22, 0.08), steel)
			_box(st, Vector3(g * (3.6 + PLAT_OFF), 0.41, 1.0), Vector3(0.4, 0.22, 0.08), steel)
			for tx in [2.3, 2.9, 3.5]:
				_box(st, Vector3(g * (float(tx) + PLAT_OFF), 0.8, 10.4), Vector3(0.24, 1.0, 0.8), steel)      # turnike
				_box(st, Vector3(g * (float(tx) + PLAT_OFF), 1.33, 10.15), Vector3(0.2, 0.07, 0.25), yellow)  # kart okuyucu
			_box(st, Vector3(g * (3.6 + PLAT_OFF), 1.15, -10.2), Vector3(0.7, 1.7, 0.5), navy)               # kart dolum makinesi
			_box(st, Vector3(g * (3.6 + PLAT_OFF), 1.45, -10.46), Vector3(0.45, 0.4, 0.02), Color(0.3, 0.75, 0.9))
		node.mesh = st.commit()
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end = 320.0
		_root.add_child(node)
		for sg2 in [-1.0, 1.0]:
			var g2: float = float(sg2)
			var lab: Label3D = Label3D.new()
			lab.text = "T1  ·  " + String(sa[2]).replace(" ve T1 Durağı", "").replace("T1 ", "").replace(" durağı", "")
			lab.font = FONT
			lab.font_size = 40
			lab.pixel_size = 0.006
			lab.modulate = Color(1, 1, 1)
			lab.outline_size = 0
			lab.double_sided = false
			lab.visibility_range_end = 120.0
			lab.position = Vector3(g2 * (1.68 + PLAT_OFF), 3.12, 0.0)
			lab.rotation.y = -g2 * PI / 2.0
			node.add_child(lab)
