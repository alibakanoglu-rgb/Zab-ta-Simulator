extends Node
# v42 H5b: Sokak mobilyasıyla etkileşim (world3d/street_furniture3d.gd eşyaları kurarken buraya kaydeder).
#  - Katı eşyalar: konteyner, büfe, durak camı, ATM, elektrik direği, park etmiş araba/motor → Game "esya" kapsülleri;
#    oyuncu yürürken ve zabıta aracıyla içlerinden geçemez (v41 Game.set_solids altyapısı).
#  - Sokak kedisi/köpeği: yanına gidip E → sev (miyav, günde ilk 3 sevgi +2 enerji, günün ilki +1 vicdan).
#  - Otobüs durağı: oyuncunun çevresindeki duraklarda 1-3 yaya yürüyüp gelir, yola dönük bekler, bir süre sonra
#    "otobüs geldi" sayılıp dağılır.
# Kayıt statik değişkenlerde tutulur (street_furniture RefCounted, sahne ağacında değil); Game'e bu düğüm yazar.
# KAPATMA: ENABLED = false → eşyalar yine görünür ama katı değil, kedi sevilmez, durakta bekleyen olmaz (v41).

const ENABLED: bool = true
const PX: float = 8.0                       # 8 px = 1 m
const PET_R: float = 12.0                   # 1.5 m (mekân etkileşimini çalmasın)
const STOP_NEAR: float = 1300.0             # bu yarıçaptaki duraklar doldurulur
const STOP_FAR: float = 1900.0              # bundan uzaktaki durağın bekleyenleri salınır
const WALK: float = 13.0
const CAT_LINES: Array = [
	"Miyav. (Tercümesi: \"Mesai bitti mi abi? Mama ne zaman?\")",
	"Kedi gözlerini kıstı. Bu, kedi dilinde \"seni affettim\" demek.",
	"Mırr mırr... Mahallenin gerçek muhtarı onaylarını verdi.",
	"Kedi sırtını kabarttı, sonra vazgeçip kucağına yaslandı. Esnaftan daha kolay ikna oldu.",
	"Üniformana iki tutam tüy yapıştı. Amir sorarsa \"saha çalışması\" dersin.",
	"Kedi patisini uzattı. Zabıtayla el sıkışan ilk mahalle sakini.",
]
const DOG_LINES: Array = [
	"Kulağı küpeli köpek kuyruğunu salladı. Belediyenin en sadık personeli.",
	"Köpek elini kokladı, onayladı, yeniden yattı. Devriye devri teslim alındı.",
	"Hav! (Tercümesi: \"Bu sokak bende, sen git öbür tarafa bak.\")",
]

static var pending: Array = []              # Game'e henüz yazılmamış kapsüller [a, b, r]
static var animals: Array = []              # [p: Vector2, kopek: bool]
static var dog_bowls: Array = []            # v312: köpek mama kabı [kap: Vector2 (m), köpek başı: Vector2 (m)] (mama_kabi3d)
static var bowls: Array = []                # v302: kedi mama kabı [mama: Vector2 (m), su: Vector2 (m)] (world3d/mama_kabi3d.gd okur)
static var stops: Array = []                # [p: Vector2, out: Vector2 (yola doğru birim), along: Vector2]
static var containers: Array = []           # v44 H5c: [p: Vector2 (merkez), out: Vector2, along: Vector2] (world/cop_denetimi.gd okur)
static var seen: Dictionary = {}            # Vector3i(tx, ty, s) → true (parça yeniden kurulunca çift kayıt olmasın)
static var v67_of: Dictionary = {}          # v90: durak indeksi → cadde durağı (world/durak_binis.gd yazar; v44 otobüsü bunlara gelmez)
static var gen: int = 0                     # v90: reset sayacı (durak listesi yenilendi mi)
static var dirty: bool = false              # bölge değişti: Game'deki eski kapsüller ve bekleyenler silinsin

var main
var _tick: float = 0.0
var _waiters: Dictionary = {}               # durak indeksi → Array[Dictionary] (yaya sözlükleri)
var _pet_today: int = 0
var _pet_day: int = -1
var hold: Dictionary = {}                   # v44: durak indeksi → saniye (otobüs yanaştı: yeni bekleyen çağrılmaz)


static func reset() -> void:
	pending = []
	animals = []
	bowls = []
	dog_bowls = []
	stops = []
	v67_of = {}
	gen += 1
	containers = []
	seen = {}
	dirty = true


# street_furniture3d çağırır: bu şerit daha önce kaydedildi mi? (true: kaydetme)
static func begin_strip(tx: int, ty: int, s: int) -> bool:
	if not ENABLED:
		return true
	var k: Vector3i = Vector3i(tx, ty, s)
	if seen.has(k):
		return true
	seen[k] = true
	return false


# Metre cinsinden eksen hizalı dikdörtgen (x0,z0)-(x1,z1) → kapsül (piksel).
static func add_rect(x0: float, z0: float, x1: float, z1: float) -> void:
	var ax: float = minf(x0, x1) * PX
	var bx: float = maxf(x0, x1) * PX
	var az: float = minf(z0, z1) * PX
	var bz: float = maxf(z0, z1) * PX
	var r: float = 0.0
	if bx - ax >= bz - az:
		r = (bz - az) * 0.5
		var zm: float = (az + bz) * 0.5
		pending.append([Vector2(ax + r, zm), Vector2(maxf(ax + r, bx - r), zm), r])
	else:
		r = (bx - ax) * 0.5
		var xm: float = (ax + bx) * 0.5
		pending.append([Vector2(xm, az + r), Vector2(xm, maxf(az + r, bz - r)), r])


static func add_animal(x: float, z: float, kopek: bool) -> void:
	animals.append([Vector2(x, z) * PX, kopek])


static func add_bowl(mama: Vector2, su: Vector2) -> void:
	bowls.append([mama, su])


static func add_dog_bowl(kap: Vector2, bas: Vector2) -> void:
	dog_bowls.append([kap, bas])


static func add_container(x: float, z: float, ox: float, oz: float, ux: float, uz: float) -> void:
	containers.append([Vector2(x, z) * PX, Vector2(ox, oz), Vector2(ux, uz)])


static func add_stop(x: float, z: float, ox: float, oz: float, ux: float, uz: float) -> void:
	stops.append([Vector2(x, z) * PX, Vector2(ox, oz), Vector2(ux, uz)])


func _process(delta: float) -> void:
	if not ENABLED or main == null:
		return
	if dirty:
		dirty = false
		on_region()
	if not pending.is_empty():
		Game.add_solids("esya", pending)
		pending = []
	if Game.paused:
		return
	_move_waiters(delta)
	for hk in hold.keys():
		hold[hk] = float(hold[hk]) - delta
		if float(hold[hk]) <= 0.0:
			hold.erase(hk)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 1.0
	_fill_stops()


# Bölge değişince (city3d.rebuild → reset → dirty) çağrılır.
func on_region() -> void:
	for k in _waiters:
		var arr: Array = _waiters[k]
		for ped in arr:
			var pd: Dictionary = ped
			pd.erase("wait")
			pd.erase("yaw")
	_waiters = {}
	hold = {}
	Game.set_solids("esya", [])


# --- kedi / köpek sevme (main._interact) ---
func try_pet(pos: Vector2) -> bool:
	if not ENABLED:
		return false
	var best: float = PET_R
	var hit: int = -1
	for i in animals.size():
		var e: Array = animals[i]
		var p: Vector2 = e[0]
		var d: float = p.distance_to(pos)
		if d < best:
			best = d
			hit = i
	if hit < 0:
		return false
	var ea: Array = animals[hit]
	var dog: bool = bool(ea[1])
	if _pet_day != Game.day:
		_pet_day = Game.day
		_pet_today = 0
	_pet_today += 1
	var txt: String = String(DOG_LINES[randi() % DOG_LINES.size()]) if dog else String(CAT_LINES[randi() % CAT_LINES.size()])
	if not dog:
		Sfx.play("miyav", -5.0, randf_range(0.92, 1.15))
	if _pet_today <= 3:
		Game.energy = mini(100, Game.energy + 2)
		txt += " (+2 enerji)"
	if _pet_today == 1:
		Game.apply_fx({"vicdan": 1})
	else:
		Game.stats_changed.emit()
	if _pet_today == 6:
		txt = "Altıncı sevgi. Mahallenin kedileri artık seni \"mama adamı\" diye tanıyor. Amir ise \"mesai\" diye."
	main._on_toast(txt)
	return true


# --- durakta bekleyenler ---
func _target_count(i: int) -> int:
	var hr: float = Game.hour()
	if hr < 6.0 or hr > 23.5:
		return 0
	var base: int = (i * 7 + 3) % 3 + 1
	if (hr > 7.0 and hr < 9.5) or (hr > 17.0 and hr < 19.5):
		base += 1                               # işe gidiş / dönüş saati
	return mini(base, 3)


func _fill_stops() -> void:
	var me: Vector2 = main.player.position
	var peds: Array = main.npcs.peds
	# uzaklaşılan durakları boşalt
	for k in _waiters.keys():
		var si: int = k
		if si >= stops.size():
			_release_all(si)
			continue
		var st: Array = stops[si]
		var sp: Vector2 = st[0]
		if sp.distance_to(me) > STOP_FAR:
			_release_all(si)
	var budget: int = 3                         # saniyede en fazla 3 yeni bekleyen (ani ışınlanma hissi olmasın)
	for i in stops.size():
		if budget <= 0:
			break
		var st: Array = stops[i]
		var sp: Vector2 = st[0]
		if absf(sp.x - me.x) > STOP_NEAR or absf(sp.y - me.y) > STOP_NEAR:
			continue
		if hold.has(i):
			continue
		var arr: Array = _waiters.get(i, [])
		if arr.size() >= _target_count(i):
			continue
		var cand: Dictionary = {}
		var best: float = 260.0
		for ped in peds:
			var pd: Dictionary = ped
			if pd.has("cross") or pd.has("wait"):
				continue
			var pp: Vector2 = pd["p"]
			if absf(pp.x - sp.x) > best or absf(pp.y - sp.y) > best:
				continue
			var d: float = pp.distance_to(sp)
			if d < best:
				best = d
				cand = pd
		if cand.is_empty():
			continue
		var slot: int = arr.size()
		var along: Vector2 = st[2]
		var out: Vector2 = st[1]
		var to: Vector2 = sp + along * (float(slot) - 1.0) * 6.5 + out * 1.5
		cand["wait"] = {"to": to, "t": randf_range(35.0, 110.0), "stop": i, "here": false}
		arr.append(cand)
		_waiters[i] = arr
		budget -= 1


func _move_waiters(delta: float) -> void:
	if _waiters.is_empty():
		return
	for k in _waiters.keys():
		var si: int = k
		var arr: Array = _waiters[si]
		var keep: Array = []
		for ped in arr:
			var pd: Dictionary = ped
			if not pd.has("wait"):
				continue
			if pd.has("cross"):
				pd.erase("wait")                # geçide çağrıldı: bekleme biter
				pd.erase("yaw")
				continue
			var w: Dictionary = pd["wait"]
			var pp: Vector2 = pd["p"]
			if not bool(w["here"]):
				var to: Vector2 = w["to"]
				var dv: Vector2 = to - pp
				if dv.length() < 2.0:
					pd["p"] = to
					pd["v"] = Vector2.ZERO
					if bool(w.get("board", false)):
						_vanish(pd)                 # v44: otobüse bindi
						continue
					w["here"] = true
					if si < stops.size():
						var st: Array = stops[si]
						var out: Vector2 = st[1]
						pd["yaw"] = atan2(-out.x, -out.y)      # world3d.yaw_of: yola dönük
				else:
					var np: Vector2 = pp + dv.normalized() * WALK * delta
					if not Game.is_land(np):
						pd.erase("wait")
						continue
					pd["p"] = np
					pd["v"] = dv.normalized() * WALK
			else:
				pd["v"] = Vector2.ZERO
				w["t"] = float(w["t"]) - delta
				if float(w["t"]) <= 0.0:
					_release(pd)                # otobüs geldi (ya da sabrı tükendi)
					continue
			keep.append(pd)
		if keep.is_empty():
			_waiters.erase(si)
		else:
			_waiters[si] = keep


# v44 H5c: otobüs (world/durak_otobusu.gd) yanaştı: bekleyenler kapıya yürür ve biner. Binen sayısını döndürür.
func board_stop(si: int, door: Vector2, secs: float) -> int:
	hold[si] = secs
	var arr: Array = _waiters.get(si, [])
	var n: int = 0
	for ped in arr:
		var pd: Dictionary = ped
		if not pd.has("wait"):
			continue
		var w: Dictionary = pd["wait"]
		w["to"] = door + Vector2(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0))
		w["here"] = false
		w["board"] = true
		pd.erase("yaw")
		n += 1
	return n


# Binen yaya şehrin uzak bir durağında "iner" (sahneden kaybolur, yaya sayısı sabit kalır).
func _vanish(pd: Dictionary) -> void:
	pd.erase("wait")
	pd.erase("yaw")
	var me: Vector2 = main.player.position
	var far: Array = []
	for st in stops:
		var sp: Vector2 = st[0]
		if sp.distance_to(me) > STOP_FAR * 1.2:
			far.append(sp)
	if not far.is_empty():
		var tp: Vector2 = far[randi() % far.size()]
		if Game.is_land(tp):
			pd["p"] = tp
	elif not Game.venues.is_empty():
		var tv: Vector2 = Game.venue_pos(Game.venues[randi() % Game.venues.size()])
		if Game.is_land(tv) and tv.distance_to(me) > STOP_FAR:
			pd["p"] = tv
	pd["v"] = Vector2.from_angle(randf() * TAU) * 12.0
	pd["t"] = randf_range(2.0, 5.0)


func _release(pd: Dictionary) -> void:
	pd.erase("wait")
	pd.erase("yaw")
	pd["v"] = Vector2.from_angle(randf() * TAU) * 12.0
	pd["t"] = randf_range(2.0, 5.0)


func _release_all(si: int) -> void:
	var arr: Array = _waiters.get(si, [])
	for ped in arr:
		var pd: Dictionary = ped
		if pd.has("wait"):
			_release(pd)
	_waiters.erase(si)
