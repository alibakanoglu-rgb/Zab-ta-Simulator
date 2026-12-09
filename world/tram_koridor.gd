extends Node
# v368 E1: tramvay hattı koridoru ve yaya disiplini.
#  - Sıradan yayalar (world/npc_layer.gd) tramvay yatağına yürümez: koridora girecekken geri döner.
#    Karşıya yalnız yaya geçidinden geçer (world/crosswalks.gd tramvay hattı boyunca da hemzemin geçit kurar).
#  - Koridorun içinde kalmış yaya (orada doğmuş, geçit ucundan inmiş, itilmiş) en yakın kenara yürür.
#  - Tramvay önünde (~12 m) yaya varsa vatman zile basar; 7 m'den yakındaysa durup bekler, yaya kenara kaçar.
#    MAX_WAIT sn içinde çekilemeyen yaya kenara alınır: tramvay bir yaya yüzünden asla kilitlenmez.
#  - Geçitten karşıya geçen ("cross") ve durakta bekleyen ("wait") yayalara dokunulmaz.
# KAPATMA: ENABLED = false → yayalar eskisi gibi rayda yürür, tramvay yalnız geçit/oyuncu için durur.

signal zil(pos: Vector2, text: String)

const ENABLED: bool = true
const HALF: Dictionary = {"ray1": 24.0, "ray6": 14.0, "ray7": 14.0}   # koridor yarı genişliği (px; T1 çift hat ±3 m)
const CELL: float = 64.0
const AHEAD: float = 96.0         # tramvayın önünde bakılan mesafe (12 m)
const STOP_AHEAD: float = 56.0    # bu kadar yakında yaya varsa durur (7 m)
const LANE_HALF: float = 18.0     # tramvay gövdesi + pay, şerit ekseninden yana (2.25 m)
const MAX_WAIT: float = 6.0
const KAC_SPEED: float = 26.0     # raydan çekilen yaya (3.2 m/s)
const ZIL_SOZ: Array = ["Dıııın dıııın!", "Vatman: Raydan çekilin lütfen!", "Dın dın! Rayda yürünmez!",
	"Vatman: Abla, tramvay geliyor!", "Dıııın! Telefona bakan kardeş, raydasın!", "Vatman: Beyefendi, burası kaldırım değil!"]
const ZIL_OYUNCU: Array = ["Dıııın! Zabıta bey, rayın üstündesiniz!", "Vatman: Memur bey, çekilir misiniz? Sefer var.",
	"Dın dın dın! Tramvay zabıtayı da bekler ama az bekler!"]

var traffic                       # world/vehicles.gd
var npcs                          # world/npc_layer.gd
var _segs: Array = []             # [a: Vector2, b: Vector2, half: float]
var _grid: Dictionary = {}        # Vector2i → Array[int] segment indisleri
var _region: String = "?"
var _npaths: int = -1


func _ensure() -> void:
	if traffic == null:
		return
	var n: int = traffic.paths.size()
	if n == _npaths and Game.region == _region:
		return
	_npaths = n
	_region = Game.region
	_segs.clear()
	_grid.clear()
	for p in traffic.paths:
		if String(p["kind"]) != "ray":
			continue
		var h: float = float(HALF.get(String(p["id"]), 14.0))
		var pts: PackedVector2Array = p["pts"]
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var si: int = _segs.size()
			_segs.append([a, b, h])
			var c0: Vector2i = _cell(Vector2(minf(a.x, b.x) - h, minf(a.y, b.y) - h))
			var c1: Vector2i = _cell(Vector2(maxf(a.x, b.x) + h, maxf(a.y, b.y) + h))
			for cx in range(c0.x, c1.x + 1):
				for cy in range(c0.y, c1.y + 1):
					var k: Vector2i = Vector2i(cx, cy)
					if not _grid.has(k):
						_grid[k] = []
					(_grid[k] as Array).append(si)


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(int(floorf(p.x / CELL)), int(floorf(p.y / CELL)))


# p tramvay koridorunun içindeyse onu en yakın kenarın 2 px dışına taşıyan vektör; dışındaysa ZERO.
func hit(p: Vector2) -> Vector2:
	if not ENABLED:
		return Vector2.ZERO
	_ensure()
	if _segs.is_empty():
		return Vector2.ZERO
	var c: Vector2i = _cell(p)
	if not _grid.has(c):
		return Vector2.ZERO
	var best: Vector2 = Vector2.ZERO
	var best_pen: float = 0.0
	for si in _grid[c]:
		var sg: Array = _segs[int(si)]
		var a: Vector2 = sg[0]
		var b: Vector2 = sg[1]
		var h: float = float(sg[2])
		var ab: Vector2 = b - a
		var l2: float = ab.length_squared()
		var t: float = 0.0
		if l2 > 0.001:
			t = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		var d: Vector2 = p - (a + ab * t)
		var dl: float = d.length()
		if dl >= h:
			continue
		var pen: float = h - dl
		if pen > best_pen:
			best_pen = pen
			var nv: Vector2 = Vector2.RIGHT
			if dl > 0.01:
				nv = d / dl
			elif l2 > 0.001:
				nv = Vector2(-ab.y, ab.x).normalized()
			best = nv * (pen + 2.0)
	return best


# npc_layer: koridordaki yayayı kenara yürütür. Yürüttüyse true (yaya bu kare başka hareket etmez).
func steer_out(ped: Dictionary, delta: float) -> bool:
	var pp: Vector2 = ped["p"]
	var ko: Vector2 = hit(pp)
	if ko == Vector2.ZERO:
		return false
	var kn: Vector2 = ko.normalized()
	var dist: float = ko.length() + 4.0
	if not Game.is_land(pp + kn * dist):
		var h2: float = 2.0 * float(HALF.get("ray1", 24.0))
		if Game.is_land(pp - kn * (h2 - dist + 8.0)):
			kn = -kn                           # bu kenar bina/su: öbür kenara geç
		else:
			return false                       # iki yan da kapalı: eski davranış
	ped["v"] = kn * KAC_SPEED
	ped["t"] = 1.0
	ped["p"] = pp + kn * KAC_SPEED * delta
	return true


# npc_layer: dışarıdan koridora adım atılıyor mu?
func blocks_step(from: Vector2, to: Vector2) -> bool:
	return hit(to) != Vector2.ZERO and hit(from) == Vector2.ZERO


# vehicles.gd: tramvay önündeki yayalar. true → tramvay bu kare durur.
func tram_wait(v: Dictionary, pos: Vector2, dir: Vector2, delta: float) -> bool:
	if not ENABLED or npcs == null:
		return false
	var fp: Vector2 = npcs.focus.position if npcs.focus != null else pos
	if pos.distance_to(fp) > 1500.0:
		v["kz"] = 0.0
		return false                           # yayalar yalnız oyuncunun çevresinde güncellenir (npc_layer CULL)
	var yan: Vector2 = Vector2(-dir.y, dir.x)
	var sp: Vector2 = pos + yan * -float(v["lane"])   # tramvayın kendi rayı (vehicles.gd ile aynı)
	var stop_list: Array = []
	var any: bool = false
	for ped in npcs.peds:
		var pp: Vector2 = ped["p"]
		var rel: Vector2 = pp - sp
		if absf(rel.x) > AHEAD + 20.0 or absf(rel.y) > AHEAD + 20.0:
			continue
		if ped.has("cross") or ped.has("wait"):
			continue
		var ah: float = rel.dot(dir)
		if ah < 0.0 or ah > AHEAD:
			continue
		var lat: float = rel.dot(yan)
		if absf(lat) > LANE_HALF:
			continue
		any = true
		var out: Vector2 = hit(pp)
		var kd: Vector2 = out.normalized() if out != Vector2.ZERO else (yan if lat >= 0.0 else -yan)
		ped["v"] = kd * KAC_SPEED              # zil sesine irkilip kenara kaçar
		ped["t"] = 1.2
		if ah < STOP_AHEAD:
			stop_list.append(ped)
	if any and float(v["honk_cd"]) <= 0.0:
		v["honk_cd"] = 4.5
		if pos.distance_to(fp) < 600.0:
			zil.emit(pos, String(ZIL_SOZ[randi() % ZIL_SOZ.size()]))
	if stop_list.is_empty():
		v["kz"] = 0.0
		return false
	var kz: float = float(v.get("kz", 0.0)) + delta
	v["kz"] = kz
	if kz < MAX_WAIT:
		return true
	# emniyet: çekilemeyen yaya kenara alınır, tramvay yoluna devam eder
	for ped2 in stop_list:
		var pd: Dictionary = ped2
		var p2: Vector2 = pd["p"]
		for off in [32.0, 48.0, 64.0]:
			var moved: bool = false
			for sgn in [1.0, -1.0]:
				var q: Vector2 = p2 + yan * float(off) * float(sgn)
				if Game.is_land(q) and hit(q) == Vector2.ZERO:
					pd["p"] = q
					pd["v"] = Vector2.ZERO
					moved = true
					break
			if moved:
				break
	v["kz"] = 0.0
	return false


# Oyuncu rayda: vatman korna yerine zile basar.
func ring_player(pos: Vector2) -> void:
	zil.emit(pos, String(ZIL_OYUNCU[randi() % ZIL_OYUNCU.size()]))
