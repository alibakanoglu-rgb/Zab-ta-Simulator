extends Node
# v64 U3: Binilebilir vapur.
#  - Vapur hatları (routes.json k = "vapur") artık suyun üstünden geçer (tools/vapur_rota.py). Her hattın iki ucu
#    bir "iskele": yanaşma noktası (hat ucu), pruva yönü (kıyıya bakar), iniş noktası (routes "inis") ve
#    varsa iskele mekânı (routes "uc").
#  - Bütün vapurlar uçta DOCK_T sn iskeleye pruvadan yanaşır, yaklaşırken yavaşlar, kalkışta geri geri çıkıp
#    TURN_T sn'de döner (vehicles.gd "face" → pose_of yönü).
#  - İskelede E → sefer menüsü. Bilet basılır, vapur gelir, yanaşınca binilir. Yolculukta oyuncu kıç
#    güvertesinde durur (world3d/vapur3d.gd), kamera serbest. E: çay, simit, martıya simit, kemancıya bahşiş,
#    kestirme. Ara sıra güverte anı (transit.json "vapur_anlar"). Vapur yanaşınca E ile inilir.
#  - v66 U3b: güvertede yürünür (DECK_WALK). Oyuncunun vapura göre yerel konumu `deck` (m; x sancak, z kıça
#    doğru, world3d/vapur3d.gd gövde ekseni). Kıç güvertesi (y 3.02) → sağdaki merdiven → üst güverte (y 4.8).
#    Banklara oturulur (enerji yavaşça dolar), kemancı üst güvertede, çaycı kıçta; E menüsü bulunduğun yere göre.
#  - v68 U3c: araba vapuru (routes "araba": Harem–Sirkeci). Zabıta aracıyla iskeleye gelip E → aracı vapura sür;
#    araç güvertede (yerel x -1.6, z 2) taşınır, karşıda E ile aracınla inersin. CAR_FERRY = false → araçla binilmez.
#  - v71 U3e: 1. kat kapalı salon (y SALON_Y). Kıç güvertesinin solundaki merdivenden inilir; ahşap sıralar, çay
#    ocağı, tost. Çizim world3d/vapur_salon3d.gd. SALON = false → salon kapanır (merdiven yürünmez).
# KAPATMA: ENABLED = false → vapurlar v63'teki gibi iskelede beklemeden döner, binilmez (menüde yalnız eski
#   "ışınlanma" seferi). Yeni su rotaları routes.json'da kalır (eski çizgiler binaların üstünden geçiyordu).

const ENABLED: bool = true
const LINE_NAME: String = "Vapur"
const DOCK_T: float = 14.0                 # iskelede bekleme (sn)
const TURN_T: float = 9.0                  # kalkışta geri çıkıp dönme
const SLOW_PX: float = 420.0               # iskeleye bu kadar kala yavaşlamaya başlar (~52 m)
const RIDE_MULT: float = 2.4               # oyuncu binince vapur hızlanır (yolculuk ~1.5-2.5 dk)
const APPROACH_PX: float = 1500.0          # bilet basılınca vapur bu kadar geriden gelir
const NEAR_PX: float = 104.0               # iniş noktasına bu kadar yakınken iskeledesin (13 m)
const FAR_PX: float = 300.0
const SOZ_T: float = 24.0                  # güverte anı aralığı
const CAR_FERRY: bool = true              # v68: araba vapuruna araçla binme
const CAR_FARE: int = 60
const CAR_SLOT: Vector2 = Vector2(-1.6, 2.0)   # araç güvertesinde oyuncu aracının yeri (yerel x, z)
const CAR_LIFT: float = 0.59               # su seviyesine göre araç güvertesi (WATER_Y -0.7 + 1.29)
const DECK_WALK: bool = true               # v66: false → oyuncu eskisi gibi kıç güvertesinde sabit durur
const DECK_Y: float = 3.02                 # kıç güvertesi (vapur3d.DECK_Y ile aynı)
const TOP_Y: float = 4.8                   # üst güverte
const SALON: bool = true                   # v71 U3e: kapalı salon (false → v70 gibi yalnız güverteler)
const SALON_Y: float = 0.45                # salon döşemesi (su hattının 0.45 m üstü)
const HALIC: bool = true                   # v78 U3j: Haliç hattı (routes "halic"): kendi güverte anları + aktarma ipucu
const START: Vector3 = Vector3(1.4, 3.02, 15.2)
const KEMANCI: Vector3 = Vector3(-2.6, 0.0, 11.6)
# oturulacak yerler: [x, z, yükseklik, bakış z (+1 kıça, -1 pruvaya)] — NPC'ler bankın öbür yarısında
# v71: kıçtaki sol bank salon merdiveni için sağa kaydı (vapur3d); son 6 yer salon sıraları
#   (sıra z = -11.5 + i * 1.75; vapur_salon3d bu yerlere yolcu oturtmaz).
const SEATS: Array = [[-1.25, 13.42, 3.02, 1.0], [1.75, 13.42, 3.02, 1.0],
	[-1.25, 3.0, 4.8, -1.0], [2.15, 3.0, 4.8, -1.0], [-2.15, 5.5, 4.8, -1.0], [1.25, 5.5, 4.8, -1.0],
	[-1.25, 8.0, 4.8, -1.0], [2.15, 8.0, 4.8, -1.0], [-2.15, 10.5, 4.8, -1.0], [1.25, 10.5, 4.8, -1.0],
	[1.3, -9.75, 0.45, -1.0], [-1.4, -6.25, 0.45, -1.0], [1.6, -2.75, 0.45, -1.0], [-2.6, 0.75, 0.45, -1.0],
	[2.2, 4.25, 0.45, -1.0], [-1.6, 7.75, 0.45, -1.0]]
const FOTO: Array = [
	"Boğaz'ın fotoğrafını çektin. Kadrajda üç vapur, iki martı, bir köprü ve parmağın var.",
	"Panorama çekerken martı da seninle döndü. Fotoğrafta dört kanatlı bir martı var.",
	"Fotoğraf güzel çıktı. Paylaşmak için 'manzara harika, iş güç bitmez' yazdın, sildin, tekrar yazdın.",
	"Arka planda Kız Kulesi, ön planda bir amcanın kasketi. Amca da poz verdi.",
]
const FALLBACK_ANLAR: Array = [
	"Çaycı \"Çaaay, taze çaaay!\" diye geçti. Bardaklar tepside dans ediyor.",
	"Bir martı kıç güvertedeki amcanın simidini havada kaptı. Amca martıyı alkışladı.",
	"Kemancı \"Üsküdar'a gider iken\"i çalıyor. Vapur da gerçekten bir yere gidiyor.",
	"Rüzgâr bir teyzenin eşarbını uçurdu, üç kişi aynı anda yakaladı.",
	"Bir turist Kız Kulesi'nin fotoğrafını çekerken martı kadraja girdi. En iyi fotoğrafı oldu.",
	"Arka sırada iki öğrenci \"Avrupa mı Asya mı daha güzel?\" tartışıyor. Vapur ortada, tarafsız.",
]
const MARTI: Array = [
	"Simidi havaya attın; martı daha simit tepe noktasına çıkmadan kaptı. Profesyonel.",
	"Martı simidi aldı, sana bir bakış attı: \"Susamı az olmuş.\"",
	"Üç martı aynı simide daldı. Kazanan belli değil, simit kayıp.",
	"Simit suya düştü. Martı sana hayal kırıklığıyla baktı, balıklar sevindi.",
]

var main
var riding: bool = false
var waiting: bool = false
var simit: int = 0
var terms: Array = []                       # {pi, end, s, name, venue, dock (px), bow (Vector2), land (px)}
var _key: String = ""
var _veh: Dictionary = {}
var _board_t: int = -1
var _wait_t: float = 0.0
var _soz_t: float = 0.0
var _fare: int = 30
var _arrived_ann: int = -1
var gull_feed: int = 0                      # vapur3d bunu izler: arttıkça bir martı kıça dalar
var deck: Vector3 = START                   # v66: vapura göre yerel konum (m); y = güverte yüksekliği
var deck_face: Vector2 = Vector2(0.0, 1.0)  # yerel bakış (x, z): başta köpük izine (kıça) bakar
var sitting: bool = false
var with_car: bool = false                  # v68: araba vapurunda aracınla
var car_boat: bool = false                  # v68: binilen vapur araba vapuru (yaya da olabilir: açık araç güvertesi)
var _rest_t: float = 0.0


func setup(m) -> void:
	main = m


func _line_fare() -> int:
	for line in main.transit.get("lines", []):
		if String(line.get("n", "")) == LINE_NAME:
			return int(line.get("ucret", 30))
	return 30


func _ensure() -> void:
	var tr0 = main.traffic
	var key: String = "%s|%d" % [Game.region, tr0.paths.size()]
	if key == _key:
		return
	_key = key
	terms = []
	riding = false
	waiting = false
	_veh = {}
	_fare = _line_fare()
	var rmap: Dictionary = {}
	for r in Game.routes:
		rmap[String(r["id"])] = r
	for pi in tr0.paths.size():
		var p: Dictionary = tr0.paths[pi]
		if String(p["kind"]) != "vapur":
			continue
		var r: Dictionary = rmap.get(String(p["id"]), {})
		var pts: PackedVector2Array = p["pts"]
		if pts.size() < 2:
			continue
		var names: Array = r.get("uc_ad", [])
		var ucs: Array = r.get("uc", [])
		var inis: Array = r.get("inis", [])
		for e in 2:
			var dock: Vector2 = pts[0] if e == 0 else pts[pts.size() - 1]
			var prev: Vector2 = pts[1] if e == 0 else pts[pts.size() - 2]
			var bow: Vector2 = (dock - prev).normalized()
			var land: Vector2 = dock + bow * 200.0
			if inis.size() == 2:
				var q: Array = inis[e]
				land = Vector2(float(q[0]), float(q[1])) * Game.WORLD_SCALE
			var nm: String = String(names[e]) if names.size() == 2 else String(p["id"])
			var ven: int = int(ucs[e]) if ucs.size() == 2 else -1
			terms.append({"pi": pi, "end": e, "s": 0.0 if e == 0 else float(p["len"]), "name": nm, "venue": ven,
				"dock": dock, "bow": bow, "land": land, "line": String(r.get("n", "Vapur")), "car": bool(r.get("araba", false)),
				"halic": HALIC and bool(r.get("halic", false))})


# v78 U3j: Haliç hattı zikzak bacaklardan oluşur (vapur köprü altından geçemez). Yanaşılan iskeleden kalkan
# başka Haliç bacağı varsa aktarma ipucu.
func _aktarma(ti: int) -> String:
	if not HALIC or not bool(terms[ti].get("halic", false)):
		return ""
	var ven: int = int(terms[ti]["venue"])
	var out: PackedStringArray = PackedStringArray()
	for i in terms.size():
		if i == ti or int(terms[i]["pi"]) == int(terms[ti]["pi"]) or not bool(terms[i].get("halic", false)):
			continue
		if ven >= 0 and int(terms[i]["venue"]) == ven:
			out.append(String(_other(i)["name"]))
	if out.is_empty():
		return " Haliç hattının uç durağı; dönüş aynı vapurla."
	return " Aktarma: aynı iskeleden %s vapuru kalkıyor (iskelede E)." % ", ".join(out)


func _term_of(pi: int, end: int) -> int:
	for i in terms.size():
		if int(terms[i]["pi"]) == pi and int(terms[i]["end"]) == end:
			return i
	return -1


# Bir hattın öbür ucu
func _other(ti: int) -> Dictionary:
	var t: Dictionary = terms[ti]
	var oi: int = _term_of(int(t["pi"]), 1 - int(t["end"]))
	return terms[oi] if oi >= 0 else t


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	_ensure()
	if terms.is_empty():
		return
	var tr0 = main.traffic
	for v in preload("res://world/trafik_lod.gd").ozel(tr0):   # v461 kısa liste
		var pi: int = int(v["path"])
		var p: Dictionary = tr0.paths[pi]
		if String(p["kind"]) != "vapur":
			continue
		_drive(v, p, pi, delta)
	if waiting:
		_wait_t += delta
		var t: Dictionary = terms[_board_t]
		if main.player.position.distance_to(t["land"]) > 520.0:
			waiting = false
			main._on_toast("İskeleden uzaklaştın; vapur düdüğünü çalıp sensiz gitti. Jeton parası denize.")
		elif float(_veh.get("hold", 0.0)) > 0.0 and int(_veh.get("at_end", -1)) == int(t["end"]):
			_board()
		elif _wait_t > 75.0:
			_veh["s"] = float(t["s"])                 # takıldıysa: vapur "yanaştı"
			_dock(_veh, int(t["end"]), t)
	if riding:
		var pose: Array = tr0.pose_of(_veh)
		var fw: Vector2 = (pose[1] as Vector2).normalized()
		var rt: Vector2 = Vector2(-fw.y, fw.x)
		var dd: Vector3 = deck if DECK_WALK else START
		if with_car:
			var cp: Vector2 = (pose[0] as Vector2) + (fw * -CAR_SLOT.y + rt * CAR_SLOT.x) * 8.0
			main.car.position = cp
			main.car.rotation = atan2(fw.x, -fw.y)
			main.car.speed = 0.0
			dd = Vector3(CAR_SLOT.x, CAR_LIFT, CAR_SLOT.y)
		main.player.position = (pose[0] as Vector2) + (fw * -dd.z + rt * dd.x) * 8.0
		var hf: Vector2 = fw * -deck_face.y + rt * deck_face.x
		if with_car:
			hf = fw
		if hf.length() > 0.01:
			main.heading = hf
		if sitting:
			_rest_t += delta
			if _rest_t > 12.0:
				_rest_t = 0.0
				Game.eat(0, 1)                      # bankta dinlenmek: 12 sn'de 1 enerji
		_soz_t -= delta
		if _soz_t <= 0.0:
			_soz_t = SOZ_T
			var an_key: String = "vapur_anlar"
			if _board_t >= 0 and _board_t < terms.size() and bool(terms[_board_t].get("halic", false)) and main.transit.has("halic_anlar"):
				an_key = "halic_anlar"                  # v78: Haliç hattında Haliç'e özgü anlar
			var an: Array = main.transit.get(an_key, FALLBACK_ANLAR)
			if not an.is_empty():
				main._on_toast(String(an[randi() % an.size()]))
		var at: int = int(_veh.get("at_end", -1))
		if float(_veh.get("hold", 0.0)) > 0.0 and at >= 0 and at != _arrived_ann:
			_arrived_ann = at
			var ti: int = _term_of(int(_veh["path"]), at)
			if ti >= 0:
				Sfx.play("korna", -4.0, 0.42)
				main._on_toast("Vapur %s iskelesine yanaştı. Halatlar bağlandı — E ile in.%s" % [String(terms[ti]["name"]), _aktarma(ti)])
		elif float(_veh.get("hold", 0.0)) <= 0.0 and _arrived_ann >= 0 and not _veh.has("face"):
			_arrived_ann = -1


# ---------- v66 U3b: güvertede yürüme ----------
# Yerel (x, z) noktasındaki güverte yüksekliği; -1 = yürünmez.
# cy: oyuncunun şimdiki yüksekliği. Salon güvertelerin altında: aynı (x, z)'de birden çok kat varsa cy'ye en yakını.
static func deck_h(x: float, z: float, cy: float = 99.0) -> float:
	if SALON and x >= -3.55 and x <= -2.75 and z >= 12.9 and z <= 15.7:
		var fs: float = clampf((15.45 - z) / 2.55, 0.0, 1.0)    # soldaki merdiven: kıçtan salona iner
		return lerpf(DECK_Y, SALON_Y, fs)
	var up: float = _deck_h_up(x, z)
	if SALON and x >= -3.35 and x <= 3.35 and z >= -14.4 and z <= 15.1:
		if x > -0.8 or z > -13.6:                               # ön sol köşe: çay ocağı tezgâhı
			if up < 0.0 or absf(SALON_Y - cy) < absf(up - cy):
				return SALON_Y
	return up


static func _deck_h_up(x: float, z: float) -> float:
	if x >= 2.75 and x <= 3.55 and z >= 12.9 and z <= 15.7:
		var f: float = clampf((15.45 - z) / 2.35, 0.0, 1.0)    # sağdaki merdiven: kıçtan üst güverteye
		return lerpf(DECK_Y, TOP_Y, f)
	if x >= -3.6 and x <= 3.6 and z >= 13.18 and z <= 15.75:
		return DECK_Y
	if x >= -3.1 and x <= 3.1 and z >= -0.4 and z <= 12.95:
		if absf(x) < 0.95 and z > 0.7 and z < 3.3:
			return -1.0                                        # baca
		return TOP_Y
	return -1.0


func deck_zone() -> String:
	if car_boat:
		return "Araç güvertesi"
	if deck.x >= 2.75 and deck.z >= 12.9 and deck.y > DECK_Y + 0.2 and deck.y < TOP_Y - 0.2:
		return "Merdiven"
	if SALON and deck.y < DECK_Y - 0.2:
		return "Salon" if deck.y < SALON_Y + 0.2 else "Salon merdiveni"
	return "Üst güverte" if deck.y > TOP_Y - 0.3 else "Kıç güvertesi"


# main._physics_process çağırır (vapurdayken _move yerine). WASD kameraya göre, güverte sınırında kayar.
func deck_move(delta: float) -> void:
	main.last_move = Vector2.ZERO
	if not DECK_WALK or not riding or _veh.is_empty() or with_car:
		return
	var w3 = main.w3d
	var fwd_in: float = float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var side_in: float = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var dir: Vector2 = w3.forward_px() * fwd_in + w3.right_px() * side_in
	if dir == Vector2.ZERO:
		return
	if sitting:
		sitting = false
		main._on_toast("Banktan kalktın. Yerin hemen bir teyze tarafından kapıldı.")
	var pose: Array = main.traffic.pose_of(_veh)
	var fw: Vector2 = (pose[1] as Vector2).normalized()
	var rt: Vector2 = Vector2(-fw.y, fw.x)
	var ld: Vector2 = Vector2(dir.dot(rt), -dir.dot(fw)).normalized()    # yerel (x, z)
	main.last_move = dir
	deck_face = ld
	var spd: float = 3.2 if not Input.is_key_pressed(KEY_SHIFT) else 5.0   # güvertede koşulmaz, hızlı yürünür
	var st: Vector2 = ld * spd * delta
	for cand in [st, Vector2(st.x, 0.0), Vector2(0.0, st.y)]:
		var nx: float = deck.x + (cand as Vector2).x
		var nz: float = deck.z + (cand as Vector2).y
		var h: float = deck_h(nx, nz, deck.y)
		if car_boat:
			h = 1.29 if nx >= -4.0 and nx <= 2.4 and nz >= -16.5 and nz <= 16.5 else -1.0   # açık araç güvertesi
		if h >= 0.0 and absf(h - deck.y) < 0.4:
			deck = Vector3(nx, h, nz)
			return


func _near_seat() -> int:
	for i in SEATS.size():
		var s0: Array = SEATS[i]
		if absf(float(s0[2]) - deck.y) < 0.3 and Vector2(deck.x - float(s0[0]), deck.z - float(s0[1])).length() < 1.1:
			return i
	return -1


func _near_kemanci() -> bool:
	return deck.y > TOP_Y - 0.3 and Vector2(deck.x - KEMANCI.x, deck.z - KEMANCI.z).length() < 2.4


func _sit(i: int) -> void:
	var s0: Array = SEATS[i]
	deck = Vector3(float(s0[0]), float(s0[2]), float(s0[1]))
	deck_face = Vector2(0.0, float(s0[3]))
	sitting = true
	_rest_t = 0.0
	var lines: Array = ["Banka oturdun. Yanındaki amca hemen \"Nerelisin?\" diye başladı.",
		"Oturdun. Rüzgâr, çay kokusu, motor uğultusu: İstanbul'un en ucuz terapisi.",
		"Banka oturdun; yanındaki öğrenci kulaklığını çıkarıp martıları dinlemeye başladı."]
	main._on_toast(String(lines[randi() % lines.size()]) + " (Otururken enerji yavaşça dolar; yürüyünce kalkarsın.)")


func _foto() -> void:
	Game.stat("fotograf")
	main._on_toast(String(FOTO[randi() % FOTO.size()]))


# Her vapur: iskeleye yaklaşırken yavaşla, uca varınca yanaş, kalkışta geri çık ve dön.
func _drive(v: Dictionary, p: Dictionary, pi: int, delta: float) -> void:
	if not v.has("base_speed"):
		v["base_speed"] = float(v["speed"])
	var s: float = float(v["s"])
	var ln: float = float(p["len"])
	var hold: float = float(v.get("hold", 0.0))
	var dock_cd: float = maxf(0.0, float(v.get("dock_cd", 0.0)) - delta)
	v["dock_cd"] = dock_cd
	if hold <= 0.0 and dock_cd <= 0.0 and (s <= 0.5 or s >= ln - 0.5):
		var e: int = 0 if s <= 0.5 else 1
		var ti: int = _term_of(pi, e)
		if ti >= 0:
			v["s"] = float(terms[ti]["s"])
			_dock(v, e, terms[ti])
			return
	var k: float = 1.0
	if v.has("face") and hold <= 0.0:
		# kalkış manevrası: geri geri çık, yavaşça dön
		var tt: float = float(v.get("turn_t", 0.0)) + delta
		v["turn_t"] = tt
		var f: float = clampf(tt / TURN_T, 0.0, 1.0)
		var sd: Vector2 = _seg_dir(p, s) * float(v["dir"])
		var a0: float = (v.get("face0", v["face"]) as Vector2).angle()
		# ilk üçte bir: düz geri çık (pruva hâlâ iskeleye bakar), sonra yumuşakça yeni yöne dön
		var g: float = clampf((f - 0.3) / 0.7, 0.0, 1.0)
		var ff: float = g * g * (3.0 - 2.0 * g)
		v["face"] = Vector2.from_angle(lerp_angle(a0, sd.angle(), ff))
		k = 0.35
		if f >= 1.0:
			v.erase("face")
			v.erase("face0")
			v.erase("turn_t")
	else:
		var rem: float = (ln - s) if float(v["dir"]) > 0.0 else s
		k = clampf(rem / SLOW_PX, 0.28, 1.0)
	if riding and is_same(v, _veh):
		k *= RIDE_MULT
	v["speed"] = float(v["base_speed"]) * k


func _dock(v: Dictionary, e: int, t: Dictionary) -> void:
	v["hold"] = DOCK_T
	v["at_end"] = e
	v["face"] = t["bow"]
	v["face0"] = t["bow"]
	v["turn_t"] = 0.0
	v["dock_cd"] = DOCK_T + 4.0
	# uçta yön: kalkınca öbür uca gitsin
	v["dir"] = -1.0 if e == 1 else 1.0


func _seg_dir(p: Dictionary, s: float) -> Vector2:
	var smp: Array = main.traffic._sample(p, s)
	return smp[1]


# world3d._update_car: araba vapurunda araç güverte yüksekliğinde çizilsin
func car_lift() -> float:
	return CAR_LIFT if riding and with_car else 0.0


func _near_term() -> int:
	var best: int = -1
	var bd: float = NEAR_PX
	var car_only: bool = bool(main.car.driving)
	if car_only:
		bd = NEAR_PX * 2.2                       # araçla iskele ağzına yaklaşmak yeter
	for i in terms.size():
		if car_only and not (CAR_FERRY and bool(terms[i]["car"])):
			continue
		var d: float = main.player.position.distance_to(terms[i]["land"])
		if d < bd:
			bd = d
			best = i
	return best


# Aynı iskeleden (iniş noktası yakın) kalkan bütün seferler
func _departures(ti: int) -> Array:
	var out: Array = []
	var lp: Vector2 = terms[ti]["land"]
	for i in terms.size():
		if (terms[i]["land"] as Vector2).distance_to(lp) < 200.0:
			out.append(i)
	return out


# main._open_transit: iskele mekânında E → bu iskeleden kalkan gerçek seferler
func menu_options(station: int) -> Array:
	var opts: Array = []
	if not ENABLED or main == null:
		return opts
	_ensure()
	for i in terms.size():
		if int(terms[i]["venue"]) != station:
			continue
		var o: Dictionary = _other(i)
		opts.append({"t": "Vapur: %s → %s — gerçek sefer, güvertede çay-simit (%d ₺)" % [String(terms[i]["name"]), String(o["name"]), _fare],
			"cb": go_or_wait.bind(i)})
	return opts


func go_or_wait(ti: int) -> void:
	var t: Dictionary = terms[ti]
	var away: Vector2 = (t["land"] as Vector2) - main.player.position
	if away.length() > FAR_PX:
		main.phone.waypoint = t["land"]
		main.phone.waypoint_name = "%s vapur iskelesi" % String(t["name"])
		main._on_toast("%s vapur iskelesi %d m ötede, %s yönünde (kıyıda, iskele köprüsü olan yer). Haritada işaretledim; orada E'ye bas." % [String(t["name"]), int(away.length() / 8.0), _yon(away)])
		return
	wait_for(ti)


func wait_for(ti: int) -> void:
	if riding or waiting:
		return
	var t0: Dictionary = terms[ti]
	var car_in: bool = bool(main.car.driving)
	if car_in and not (CAR_FERRY and bool(t0["car"])):
		main._on_toast("Zabıta aracıyla yolcu vapuruna binilmez. Araba vapuru Harem–Sirkeci hattında; ya da araçtan in.")
		return
	var fare: int = CAR_FARE if car_in else _fare
	if Game.money < fare:
		main._on_toast("Bakiye yetersiz. Turnike seni reddetti; martılar bile güldü.")
		return
	var t: Dictionary = terms[ti]
	var pi: int = int(t["pi"])
	var tr0 = main.traffic
	var best: Dictionary = {}
	var bd: float = 1e18
	for v in tr0.vehicles:
		if int(v["path"]) != pi:
			continue
		var d: float = absf(float(v["s"]) - float(t["s"]))
		if d < bd:
			bd = d
			best = v
	if best.is_empty():
		main._on_toast("Bu hatta bugün sefer yok. Kaptan çay molasında.")
		return
	Game.money -= fare
	Game.stat("harcama", fare)
	Game.stat("yolculuk")
	_veh = best
	_board_t = ti
	_wait_t = 0.0
	waiting = true
	var e: int = int(t["end"])
	var docked_here: bool = float(_veh.get("hold", 0.0)) > 0.0 and int(_veh.get("at_end", -1)) == e
	if docked_here:
		_veh["hold"] = maxf(float(_veh["hold"]), 5.0)
		_board()
		return
	var p: Dictionary = tr0.paths[pi]
	var ln: float = float(p["len"])
	var s0: float = clampf(float(t["s"]) + (APPROACH_PX if e == 0 else -APPROACH_PX), 0.0, ln)
	_veh["s"] = s0
	_veh["dir"] = -1.0 if e == 0 else 1.0
	_veh["hold"] = 0.0
	_veh["dock_cd"] = 0.0
	_veh.erase("face")
	_veh.erase("face0")
	_veh.erase("turn_t")
	_veh.erase("at_end")
	if car_in:
		main._on_toast("Gişeye araç bileti kestin (%d ₺). %s araba vapuru yaklaşıyor; aracınla iskelede bekle, motoru kapatma." % [fare, String(_other(ti)["name"])])
	else:
		main._on_toast("Turnikeden geçtin (%d ₺). %s vapuru yaklaşıyor; iskele köprüsünde bekle." % [fare, String(_other(ti)["name"])])


func _board() -> void:
	waiting = false
	riding = true
	_soz_t = 9.0
	_arrived_ann = int(_veh.get("at_end", -1))
	deck = START
	deck_face = Vector2(0.0, 1.0)
	sitting = false
	car_boat = bool(terms[_board_t]["car"])
	with_car = CAR_FERRY and bool(main.car.driving) and car_boat
	if car_boat:
		deck = Vector3(-3.3, 1.29, 4.0)          # araç güvertesinin iskele kenarı, arabaların yanı
	if main.on_scooter:
		main._toggle_scooter()
	Sfx.play("korna", -4.0, 0.42)
	var o: Dictionary = _other(_board_t)
	if with_car:
		main._on_toast("Aracını rampadan araba vapuruna sürdün: %s. Görevli el işaretiyle park ettirdi (\"Gel gel gel… dur!\"). Yolculukta E: çay, kestir. Yanaşınca E ile aracınla in." % String(o["name"]))
		return
	main._on_toast("Vapura bindin: %s. Kıç güvertesindesin; WASD ile güvertede gezebilirsin (sağdaki merdiven üst güverteye çıkar). E: çay, simit, martı, bank." % String(o["name"]))


# E tuşu. true = tuş kullanıldı.
func key_e() -> bool:
	if not ENABLED:
		return false
	if not riding:
		if waiting or (main.car.driving and not CAR_FERRY):
			return false
		var ni: int = _near_term()
		if ni < 0:
			return false
		var opts: Array = []
		for i in _departures(ni):
			var o: Dictionary = _other(i)
			if main.car.driving and not bool(terms[i]["car"]):
				continue
			var fr: int = CAR_FARE if main.car.driving else _fare
			var kind: String = "araba vapuru" if bool(terms[i]["car"]) else "gerçek sefer"
			opts.append({"t": "%s → %s  (%s, %d ₺)" % [String(terms[i]["name"]), String(o["name"]), kind, fr], "cb": wait_for.bind(i)})
		main.menu.open("%s vapur iskelesi — nereye?" % String(terms[ni]["name"]), opts)
		return true
	var at: int = int(_veh.get("at_end", -1))
	if float(_veh.get("hold", 0.0)) > 0.0 and at >= 0:
		_leave(at)
		return true
	if car_boat and not with_car:
		main.menu.open("Araba vapuru — araç güvertesi", [
			{"t": "Çay al (15 ₺) — çaycı arabaların arasında dolaşıyor", "cb": _cay},
			{"t": "Simit al (20 ₺) — elindeki simit: %d" % simit, "cb": _simit},
			{"t": "Martıya simit at", "cb": _feed},
			{"t": "Kestir (iskeleye kadar, bir kamyonetin gölgesinde)", "cb": _nap}])
		return true
	if with_car:
		main.menu.open("Araba vapuru — aracındasın", [
			{"t": "Çay al (15 ₺) — çaycı cama geldi, tepsiyi kapıya dayadı", "cb": _cay},
			{"t": "Kestir (iskeleye kadar, koltuğu yatır)", "cb": _nap}])
		return true
	var opts2: Array = []
	var zone: String = deck_zone() if DECK_WALK else "Kıç güvertesi"
	var top: bool = zone == "Üst güverte"
	var salon: bool = zone == "Salon" or zone == "Salon merdiveni"
	if DECK_WALK:
		var si: int = _near_seat()
		if sitting:
			opts2.append({"t": "Banktan kalk", "cb": _stand})
		elif si >= 0:
			opts2.append({"t": "Banka otur (enerji yavaşça dolar)", "cb": _sit.bind(si)})
	if salon:
		opts2.append({"t": "Çay ocağından çay al (15 ₺) — tavşan kanı, iki şeker", "cb": _cay_salon})
		opts2.append({"t": "Kaşarlı tost + ayran (45 ₺) — vapur tostu, ezik ama sıcak", "cb": _tost})
		opts2.append({"t": "Simit al (20 ₺) — elindeki simit: %d" % simit, "cb": _simit})
		opts2.append({"t": "Cam kenarından denize bak", "cb": _cam_kenari})
	elif not top:
		opts2.append({"t": "Çay al (15 ₺) — ince belli bardak, tabak titriyor", "cb": _cay})
		opts2.append({"t": "Simit al (20 ₺) — elindeki simit: %d" % simit, "cb": _simit})
	else:
		opts2.append({"t": "Çay (çaycı aşağıda, kıç güvertesinde dolaşıyor)", "cb": _cay_uzak})
		opts2.append({"t": "Boğaz manzarasının fotoğrafını çek", "cb": _foto})
	if not salon:
		opts2.append({"t": "Martıya simit at", "cb": _feed})
	if not DECK_WALK or _near_kemanci():
		opts2.append({"t": "Kemancıya bahşiş (10 ₺)", "cb": _kemanci})
	else:
		opts2.append({"t": "Kemancı (üst güvertede çalıyor — sağdaki merdivenden çık)", "cb": _kemanci_uzak})
	opts2.append({"t": "Kestir (iskeleye kadar uyu, 10 dk geçer)", "cb": _nap})
	main.menu.open(zone, opts2)
	return true


func _stand() -> void:
	sitting = false
	main._on_toast("Kalktın. Bank sıcak kaldı, martı hemen kondu.")


func _cay_salon() -> void:
	if Game.money < 15:
		main._on_toast("Çaycı: \"Sonra verirsin abi\" demedi. Para yok, çay yok.")
		return
	Game.eat(15, 6)
	var l: Array = ["Çaycı tepsiyi sıraların arasından hiçbir yere değdirmeden getirdi. Ustalık bu.",
		"Çay ocağında demlik hiç boşalmıyor. Bardağı aldın, tabakta iki küp şeker zıplıyor.",
		"Yandaki teyze \"Oğlum bir de bana\" dedi, çaycı duymadı, sen uzattın. Sevap hanesine yazıldı."]
	main._on_toast(String(l[randi() % l.size()]) + " (+enerji)")


func _tost() -> void:
	if Game.money < 45:
		main._on_toast("Tostçu: \"45 lira abi.\" Cebinde 45 lira yok. Tost kokusu içinde kaldın.")
		return
	Game.eat(45, 16)
	main._on_toast("Vapur tostu: kaşarı kenardan taşmış, ekmeğin bir yüzü yanık. Ayranla İstanbul'un en iyi tostu oldu. (+enerji)")


func _cam_kenari() -> void:
	var l: Array = ["Cama yaslandın. Dalgalar camın yarısına kadar vuruyor, motor ayağının altında uğulduyor.",
		"Pencereden martılar yan yana uçuyor; biri camdan içeri, senin simidine bakıyor.",
		"Karşı kıyının ışıkları cama yansıyor. Arka sırada biri \"Ne güzel şehir be\" dedi, kimse itiraz etmedi."]
	main._on_toast(String(l[randi() % l.size()]))


func _cay_uzak() -> void:
	main._on_toast("Çaycı aşağıda, kıç güvertesinde. \"Çaaay!\" sesi merdivenden yukarı geliyor.")


func _kemanci_uzak() -> void:
	main._on_toast("Keman sesi üst güverteden geliyor. Kıç güvertesinin sağındaki merdivenden çık, kemancı korkuluğun yanında.")


func _cay() -> void:
	if Game.money < 15:
		main._on_toast("Çaycı: \"Bozuk yok mu abi?\" Yok.")
		return
	Game.eat(15, 6)
	main._on_toast("Çayı aldın. Rüzgâr çayı soğutmadan içtin; dilin yandı ama Boğaz manzarası iyi geldi. (+enerji)")


func _simit() -> void:
	if Game.money < 20:
		main._on_toast("Simitçi: \"Kart geçmiyor abla, nakit.\" Nakit de yok.")
		return
	Game.eat(20, 8)
	simit += 1
	main._on_toast("Bir simit aldın. Yarısını yersen enerji, yarısını atarsan martı mutlu.")


func _feed() -> void:
	if simit <= 0:
		main._on_toast("Elinde simit yok. Martılar sana küskün baktı; içlerinden biri bağırdı.")
		return
	simit -= 1
	gull_feed += 1
	Sfx.play("marti", -3.0, randf_range(0.9, 1.15))
	main._on_toast(MARTI[randi() % MARTI.size()])


func _kemanci() -> void:
	if Game.money < 10:
		main._on_toast("Bahşiş verecek paran yok. Kemancı yine de sana bir nota çaldı.")
		return
	Game.money -= 10
	Game.stat("harcama", 10)
	main._on_toast("Kemancı başıyla teşekkür etti ve bir sonraki şarkıyı sana armağan etti: yine \"Üsküdar'a gider iken\".")


func _nap() -> void:
	var p: Dictionary = main.traffic.paths[int(_veh["path"])]
	var ln: float = float(p["len"])
	var dv: float = float(_veh["dir"])
	if _veh.has("face"):
		_veh.erase("face")
		_veh.erase("face0")
		_veh.erase("turn_t")
	var target: float = ln - 320.0 if dv > 0.0 else 320.0
	if (target - float(_veh["s"])) * dv > 0.0:
		_veh["s"] = target
	Game.advance_minutes(10)
	main._on_toast("Gözlerini kapattın. Uyandığında ağzın açıktı ve omzunda bir teyzenin başı vardı. İskele göründü.")


func _leave(e: int) -> void:
	var ti: int = _term_of(int(_veh["path"]), e)
	if ti < 0:
		return
	var t: Dictionary = terms[ti]
	var base: Vector2 = t["land"]
	if with_car:
		_leave_car(t)
		return
	var placed: bool = false
	for r in [0.0, 16.0, 32.0, 56.0, 90.0, 140.0, 220.0]:
		for a in 12:
			var q: Vector2 = base + Vector2.from_angle(float(a) * TAU / 12.0) * float(r)
			if not placed and main._fits(q):
				main.player.position = q
				placed = true
	if not placed:
		main.player.position = base
	main.heading = t["bow"]
	riding = false
	sitting = false
	_veh["speed"] = float(_veh.get("base_speed", 70.0))
	_veh = {}
	var anlar: Array = main.transit.get("anlar", [])
	var an: String = String(anlar[randi() % anlar.size()]) if not anlar.is_empty() else ""
	main._on_toast("İndin: %s iskelesi. %s" % [String(t["name"]), an])


func _leave_car(t: Dictionary) -> void:
	var bow: Vector2 = t["bow"]
	var rot: float = atan2(bow.x, -bow.y)                 # burun karaya
	var base: Vector2 = t["land"]
	var placed: bool = false
	for r in [0.0, 24.0, 48.0, 80.0, 120.0, 170.0, 240.0]:
		for a in 12:
			var q: Vector2 = base + bow * float(r) * 0.5 + Vector2.from_angle(float(a) * TAU / 12.0) * float(r)
			if not placed and main.car._fits_at(q, rot):
				main.car.position = q
				placed = true
	if not placed:
		main.car.position = base
	main.car.rotation = rot
	main.car.speed = 0.0
	main.player.position = main.car.position
	riding = false
	with_car = false
	_veh["speed"] = float(_veh.get("base_speed", 70.0))
	_veh = {}
	main._on_toast("Rampa indi, aracınla %s tarafına çıktın. Arkandaki kamyonet şimdiden korna çalıyor." % String(t["name"]))


func _yon(v: Vector2) -> String:
	var a: float = rad_to_deg(atan2(-v.y, v.x))
	var names: Array = ["doğu", "kuzeydoğu", "kuzey", "kuzeybatı", "batı", "güneybatı", "güney", "güneydoğu"]
	return names[int(round(fposmod(a, 360.0) / 45.0)) % 8]


func hud_prompt() -> Dictionary:
	if not ENABLED or main == null:
		return {}
	if waiting:
		return {"prompt": "Vapur bekleniyor", "prompt_sub": "İskele köprüsünde kal · vapur yanaşınca binersin"}
	if not riding:
		if main.car.driving and not CAR_FERRY:
			return {}
		var ni: int = _near_term()
		if ni >= 0:
			if main.car.driving:
				return {"prompt": "%s araba vapuru iskelesi" % String(terms[ni]["name"]), "prompt_sub": "E: aracı vapura sür (%d ₺)" % CAR_FARE, "prompt_key": "E"}
			return {"prompt": "%s vapur iskelesi" % String(terms[ni]["name"]), "prompt_sub": "E: sefer seç (%d ₺)" % _fare, "prompt_key": "E"}
		return {}
	var at: int = int(_veh.get("at_end", -1)) if float(_veh.get("hold", 0.0)) > 0.0 else -1
	if at >= 0:
		var ti: int = _term_of(int(_veh["path"]), at)
		var nm: String = String(terms[ti]["name"]) if ti >= 0 else ""
		return {"prompt": "İskele: " + nm, "prompt_sub": "Halatlar bağlı · E ile in", "prompt_key": "E"}
	var dv: float = float(_veh["dir"])
	var dest: int = _term_of(int(_veh["path"]), 1 if dv > 0.0 else 0)
	var dn: String = String(terms[dest]["name"]) if dest >= 0 else "?"
	if with_car:
		return {"prompt": "Araba vapuru → " + dn, "prompt_sub": "Aracındasın, güvertede park · E: çay, kestir", "prompt_key": "E"}
	var zn: String = deck_zone() if DECK_WALK else "Kıç güvertesi"
	var sub: String = "%s · E: çay, simit, martı · simit: %d" % [zn, simit]
	if DECK_WALK:
		if sitting:
			sub = "%s · bankta oturuyorsun (enerji dolar) · E: menü" % zn
		elif _near_seat() >= 0:
			sub = "%s · E: banka otur" % zn
		elif _near_kemanci():
			sub = "%s · kemancı burada · E: bahşiş" % zn
		elif zn == "Kıç güvertesi" and deck.x > 2.2 and deck.z > 14.6:
			sub = "%s · merdiven: W ile üst güverteye çık" % zn
		elif SALON and zn == "Kıç güvertesi" and deck.x < -2.2 and deck.z > 14.6:
			sub = "%s · merdiven: W ile salona in" % zn
		elif zn == "Salon":
			sub = "Salon · E: çay ocağı, tost, simit · merdiven arkada solda"
	return {"prompt": "Vapur → " + dn, "prompt_sub": sub, "prompt_key": "E"}
