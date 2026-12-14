extends Node
# v90 U4c: İki durak sistemini birleştirir — cadde duraklarında bekleyenler v67 otobüsüne biner.
#  - v67 cadde durakları (world/otobus_hatti.gd stops) furniture_life (v42) durak listesine "ayna" olarak eklenir:
#    gündüz her cadde durağında 1-3 yaya bekler (işe gidiş/dönüş saatinde daha çok).
#  - Bir v67 durağının 25 m yakınında, aynı kaldırım tarafındaki eski sokak durakları (street_furniture3d) o cadde
#    durağına "bağlanır": v44 sahte otobüsü (world/durak_otobusu.gd) artık oraya gelmez, oradaki bekleyenler de
#    trafikteki gerçek otobüse biner. Bağsız sokak duraklarına v44 otobüsü eskisi gibi gelir.
#  - Trafikteki otobüs durakta durunca ("hold" + "bus_at") bekleyenler ön kapıya yürüyüp biner; en uzaktaki yolcu
#    kapıya varana kadar otobüs bekler (en çok MAX_EXTRA sn fazladan). Kapılar v89 otobus_kapi3d ile açılır.
# Mantık furniture_life (board_stop / _waiters) ve otobus_hatti (stops / _key) üzerinden çalışır; kendi düğümü yok.
# KAPATMA: ENABLED = false → v89 davranışı (cadde duraklarında bekleyen yok, v44 otobüsü her sokak durağına gelir).

const ENABLED: bool = true
const FLIFE = preload("res://world/furniture_life.gd")
const PX: float = 8.0
const COVER_PX: float = 200.0               # sokak durağı bu yakınlıktaki cadde durağına bağlanır (25 m)
const DOOR_FWD: float = 5.25                # ön kapı: araç merkezinden ileri (m) — otobus_kapi3d.DOORS[0]
const DOOR_SIDE: float = 1.35               # kaldırım tarafı yan yüz (m)
const MAX_EXTRA: float = 9.0
const SAY_COOL: float = 75.0
const NEAR_SAY_PX: float = 280.0            # oyuncu 35 m içindeyse yorum
const LINES_OUT: Array = [
	"Otobüs yanaştı; durakta bekleyen herkes \"ilk ben\" diye ön kapıya aynı anda yöneldi. Sıra kavramı yeniden icat edilecek.",
	"Durakta bekleyen amca otobüs gelince yürümeye başladı. Şoför bekledi. Bütün otobüs bekledi. Saygı.",
	"Bir genç son anda koşarak yetişti, kartını bastı, nefes nefese \"Sağ ol kaptan\" dedi. Kaptan başını salladı.",
	"Teyze ön kapıdan binerken şoföre \"Bu Çarşı'ya gider mi evladım?\" diye sordu. Tabelada büyük harfle ÇARŞI yazıyor.",
	"Durağın bankında oturan herkes aynı anda kalktı. Bank rahat bir nefes aldı.",
]
const LINES_IN: Array = [
	"Duraktan %d kişi bindi. Biri \"Arkaya ilerleyin\" lafını duymadan direkt arkaya yürüdü; şoför takdir etti.",
	"%d yolcu bindi; kart okuyucu art arda öttü, bir tanesi \"Tekrar okutunuz\" dedi. Hep o bir tane.",
	"Duraktan %d kişi daha bindi. Ayakta kalan biri tutunacak yer ararken senin omzunu seçti.",
]

var main
var boarded_total: int = 0
var _gen: int = -1
var _okey: String = ""
var _scanned: int = 0
var _fl_of: Dictionary = {}                 # cadde durak indeksi → Array[int] (furniture_life durak indeksleri)
var _tick: float = 0.0
var _say_t: float = 20.0


func setup(m) -> void:
	main = m


func _process(delta: float) -> void:
	if not ENABLED or not FLIFE.ENABLED or main == null or Game.paused:
		return
	var oh = main.otobus
	if oh == null or main.traffic == null or main.flife == null:
		return
	if oh.stops.is_empty():
		return
	_say_t -= delta
	_tick -= delta
	if _tick <= 0.0:
		_tick = 1.0
		_sync(oh)
	_watch(oh)


# Cadde duraklarını furniture_life listesine ekler, yeni gelen sokak duraklarını en yakın cadde durağına bağlar.
func _sync(oh) -> void:
	if FLIFE.gen != _gen or String(oh._key) != _okey:
		if FLIFE.gen == _gen:
			# yalnız hat listesi değişti: eski aynalar artık geçersiz, bekleyen doldurulmasın diye uzağa it
			for k in _fl_of:
				for fi in _fl_of[k]:
					if int(fi) < FLIFE.stops.size():
						var old: Array = FLIFE.stops[int(fi)]
						if old.size() > 3:
							old[0] = Vector2(1e9, 1e9)
		_gen = FLIFE.gen
		_okey = String(oh._key)
		_fl_of = {}
		FLIFE.v67_of.clear()
		for si in oh.stops.size():
			var sd: Dictionary = oh.stops[si]
			var curb: Vector2 = sd["curb"]
			var al: Vector2 = sd["along"]
			var p: Vector2 = sd["p"]
			var fi2: int = FLIFE.stops.size()
			FLIFE.stops.append([p, -curb, al, si])     # 4. alan: cadde durağı aynası (taranmaz)
			FLIFE.v67_of[fi2] = si
			_fl_of[si] = [fi2]
		_scanned = 0
	var n: int = FLIFE.stops.size()
	while _scanned < n:
		var fi: int = _scanned
		_scanned += 1
		var st: Array = FLIFE.stops[fi]
		if st.size() > 3:
			continue
		var sp: Vector2 = st[0]
		var out: Vector2 = st[1]
		var best: int = -1
		var bd: float = COVER_PX
		for si2 in oh.stops.size():
			var sd2: Dictionary = oh.stops[si2]
			var q: Vector2 = sd2["p"]
			if absf(q.x - sp.x) > bd or absf(q.y - sp.y) > bd:
				continue
			var d: float = sp.distance_to(q)
			var c2: Vector2 = sd2["curb"]
			if d < bd and out.dot(-c2) > 0.5:
				bd = d
				best = si2
		if best >= 0:
			FLIFE.v67_of[fi] = best
			var lst: Array = _fl_of.get(best, [])
			lst.append(fi)
			_fl_of[best] = lst


# Durakta duran trafik otobüslerini izler; her durak için bir kez bekleyenleri bindirir.
func _watch(oh) -> void:
	for v in preload("res://world/trafik_lod.gd").ozel(main.traffic):   # v461 kısa liste (otobüsler)
		var vd: Dictionary = v
		if not vd.has("bus_at"):
			continue
		if float(vd.get("hold", 0.0)) <= 0.0:
			if vd.has("dy_si"):
				vd.erase("dy_si")
			continue
		var si: int = int(vd["bus_at"])
		if si < 0 or si >= oh.stops.size() or int(vd.get("dy_si", -1)) == si:
			continue
		if not oh._is_bus(vd):
			continue
		vd["dy_si"] = si
		_board(oh, vd, si)


func _board(oh, v: Dictionary, si: int) -> void:
	var arr: Array = _fl_of.get(si, [])
	if arr.is_empty():
		return
	var pose: Array = main.traffic.pose_of(v)
	var pos: Vector2 = pose[0]
	var dir: Vector2 = pose[1]
	var sd: Dictionary = oh.stops[si]
	var curb: Vector2 = sd["curb"]
	var door: Vector2 = pos + dir * DOOR_FWD * PX + curb * DOOR_SIDE * PX
	var far: float = 0.0
	for fi in arr:
		var w: Array = main.flife._waiters.get(int(fi), [])
		for ped in w:
			var pd: Dictionary = ped
			if pd.has("wait"):
				var pp: Vector2 = pd["p"]
				far = maxf(far, pp.distance_to(door))
	var h: float = float(v["hold"])
	var secs: float = h + clampf(far / FLIFE.WALK + 1.0 - h, 0.0, MAX_EXTRA)
	var n: int = 0
	for fi2 in arr:
		n += main.flife.board_stop(int(fi2), door, secs)
	if n <= 0:
		return
	v["hold"] = secs
	boarded_total += n
	if _say_t > 0.0:
		return
	if oh.riding and is_same(v, oh._veh):
		_say_t = SAY_COOL
		main._on_toast(String(LINES_IN[randi() % LINES_IN.size()]) % n)
	elif not oh.riding and main.player.position.distance_to(door) < NEAR_SAY_PX:
		_say_t = SAY_COOL
		main._on_toast(String(LINES_OUT[randi() % LINES_OUT.size()]))
