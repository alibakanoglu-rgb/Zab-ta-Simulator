extends Node
# v65 U4a: Dolmuşa el kaldırma.
#  - Caddede sana doğru gelen bir dolmuş (vehicles DOLMUS_SRC) 50 m içindeyse HUD "E: el kaldır" der. E → dolmuş
#    yanına gelince durur (vehicles "hold"), binersin; ücret elden ele şoföre ulaşır.
#  - Yolculukta oyuncu gizli, kamera dolmuşta, ara sıra dolmuş anı. E → "İnecek var!": dolmuş 1-2 sn sonra
#    kenara yanaşır, kaldırıma inersin. Hat ucunda dolmuş döner (bütün caddeyi gezebilirsin).
# KAPATMA: ENABLED = false → dolmuşlar el kaldırınca durmaz (v64 davranışı).

const ENABLED: bool = true
const Veh = preload("res://world/vehicles.gd")
const FARE: int = 25
const HAIL_PX: float = 400.0                # dolmuş en fazla bu kadar geriden çağrılır (50 m)
const SIDE_PX: float = 72.0                 # oyuncu yola bu kadar yakın olmalı (9 m)
const SOZ_T: float = 20.0
const SOZLER: Array = [
	"Şoför dikiz aynasından: \"Abla biraz sıkışalım, arkada bir kişilik daha yer var.\" Yer yoktu, açıldı.",
	"Arkadan para elden ele geldi: \"Bir tam, bir öğrenci!\" Üstü de elden ele geri gitti, iki kuruş eksik.",
	"Radyoda arabesk çalıyor. Şoför nakaratta direksiyona vuruyor; dolmuş ritimle fren yapıyor.",
	"Ön koltuktaki amca şoförle maç konuşuyor. Dolmuş bir an duruyor, tartışma bitince devam ediyor.",
	"Tavandaki tutamağa üç kişi tutundu, tutamak \"artık yeter\" dercesine gıcırdadı.",
	"Şoför camdan bir arkadaşına el salladı, sonra bir başkasına, sonra bir başkasına. Herkesi tanıyor.",
	"Biri \"Müsait bir yerde!\" dedi. Şoför müsait yer aramaya başladı; hâlâ arıyor.",
]

var main
var riding: bool = false
var _veh: Dictionary = {}
var _hail: Dictionary = {}                  # çağrılan dolmuş
var _hail_t: float = 0.0
var _stop_t: float = -1.0                   # "inecek var" sonrası yanaşmaya kalan
var _soz_t: float = 0.0


func setup(m) -> void:
	main = m


func _is_dolmus(v: Dictionary) -> bool:
	var p: Dictionary = main.traffic.paths[int(v["path"])]
	var k: String = String(p["kind"])
	return (k == "yol" or k == "kopru") and Rect2(v["src"]) == Veh.DOLMUS_SRC


# Oyuncuya doğru gelen en yakın dolmuş: [araç, öndeki mesafe px] ya da boş
func _approaching() -> Array:
	var pp: Vector2 = main.player.position
	var best: Array = []
	var bd: float = HAIL_PX
	for v in preload("res://world/trafik_lod.gd").liste(main.traffic):   # v461 yalnız yakın araçlar
		if not _is_dolmus(v):
			continue
		var pose: Array = main.traffic.pose_of(v)
		var pos: Vector2 = pose[0]
		var dir: Vector2 = pose[1]
		var rel: Vector2 = pp - pos
		var ahead: float = rel.dot(dir)
		var side: float = absf(rel.dot(Vector2(-dir.y, dir.x)))
		if ahead > 24.0 and ahead < bd and side < SIDE_PX:
			bd = ahead
			best = [v, ahead]
	return best


func _process(delta: float) -> void:
	if not ENABLED or main == null or Game.paused:
		return
	if not _hail.is_empty() and not riding:
		_hail_t += delta
		var pose: Array = main.traffic.pose_of(_hail)
		var pos: Vector2 = pose[0]
		var dir: Vector2 = pose[1]
		var rel: Vector2 = main.player.position - pos
		var ahead: float = rel.dot(dir)
		if not _hail.has("base_speed"):
			_hail["base_speed"] = float(_hail["speed"])
		# v67: el kaldırınca dolmuş yavaşlayarak yanaşır (eskiden yanında birden duruyordu)
		_hail["speed"] = float(_hail["base_speed"]) * clampf((ahead - 10.0) / 220.0, 0.22, 1.0)
		if float(_hail.get("hold", 0.0)) <= 0.0 and ahead < 14.0 and ahead > -40.0:
			_hail["hold"] = 3.0                           # yanına geldi, durdu
			_hail["speed"] = float(_hail["base_speed"])
			_board()
		elif ahead < -60.0 or rel.length() > 700.0 or _hail_t > 25.0:
			_hail["speed"] = float(_hail["base_speed"])
			_hail = {}
			main._on_toast("Dolmuş seni görmedi (ya da gördü, dolu olduğuna karar verdi). Bir sonrakine el kaldır.")
	# v67 otobüs, v87 üst geçit; v442: perondaki ya da binmiş tramvay, taksi, metrobüs yolcusu da kendi aracının önünde "engel" sayılmasın
	main.traffic.ignore_focus = riding or bool(main.otobus.riding) or bool(main.ust_gecit.on) or bool(main.tram.riding) or bool(main.tram.waiting) or bool(main.taksi.riding) or bool(main.metrobus.riding)
	if riding:
		var pose2: Array = main.traffic.pose_of(_veh)
		main.player.position = pose2[0]
		main.heading = pose2[1]
		main.last_move = Vector2.ZERO
		_soz_t -= delta
		if _soz_t <= 0.0:
			_soz_t = SOZ_T
			main._on_toast(SOZLER[randi() % SOZLER.size()])
		if _stop_t >= 0.0:
			if not _veh.has("base_speed"):
				_veh["base_speed"] = float(_veh["speed"])
			_veh["speed"] = float(_veh["base_speed"]) * clampf(_stop_t / 1.6, 0.2, 1.0)   # v67: yavaşlayarak kenara
			_stop_t -= delta
			if _stop_t < 0.0:
				_veh["hold"] = 3.0
				_leave()


func _board() -> void:
	if Game.money < FARE:
		main._on_toast("Şoför: \"Kart geçmiyor, nakit yok mu?\" Yok. Dolmuş kapıyı kapatıp gitti.")
		_hail = {}
		return
	Game.money -= FARE
	Game.stat("harcama", FARE)
	Game.stat("yolculuk")
	if main.on_scooter:
		main._toggle_scooter()
	_veh = _hail
	_hail = {}
	riding = true
	_stop_t = -1.0
	_soz_t = 8.0
	var p: Dictionary = main.traffic.paths[int(_veh["path"])]
	main._on_toast("Dolmuşa bindin (%s). Parayı öne uzattın: \"Bir tam şoför bey!\" Para elden ele şoföre vardı. E: \"İnecek var!\"" % String(p["id"]).replace("yol", "hat ").replace("kopru", "köprü hattı "))


func _leave() -> void:
	if _veh.has("base_speed"):
		_veh["speed"] = float(_veh["base_speed"])
	var pose: Array = main.traffic.pose_of(_veh)
	var pos: Vector2 = pose[0]
	var dir: Vector2 = pose[1]
	var lat: Vector2 = Vector2(dir.y, -dir.x)            # şerit kaydırmasının yönü: kaldırım tarafı
	var placed: bool = false
	for r in [28.0, 40.0, 56.0, 80.0, 120.0, 180.0]:
		for sg in [1.0, -1.0]:
			var q: Vector2 = pos + lat * float(r) * float(sg)
			if not placed and main._fits(q):
				main.player.position = q
				placed = true
	riding = false
	_veh = {}
	main._on_toast("Dolmuş kenara yanaştı, indin. Şoför arkandan \"Kapıyı yavaş kapat!\" diye bağırdı. Yavaş kapattın.")


# E tuşu: true = kullanıldı.
func key_e() -> bool:
	if not ENABLED or main == null:
		return false
	if riding:
		if _stop_t < 0.0:
			_stop_t = 1.6
			main._on_toast("\"İnecek var!\" Şoför dikiz aynasından baktı, sinyal vermeden sağa kırdı.")
		return true
	if main.car.driving or main.tram.riding or main.vapur.riding or not _hail.is_empty():
		return false
	var a: Array = _approaching()
	if a.is_empty():
		return false
	_hail = a[0]
	_hail_t = 0.0
	main._on_toast("El kaldırdın. Dolmuş selektör yaptı, sana doğru yanaşıyor.")
	return true


func hud_prompt() -> Dictionary:
	if not ENABLED or main == null:
		return {}
	if riding:
		var sub: String = "E: \"İnecek var!\"" if _stop_t < 0.0 else "Şoför kenara yanaşıyor…"
		return {"prompt": "Dolmuş", "prompt_sub": sub + " · V: içeriden/dışarıdan · fareyle bak", "prompt_key": "E"}
	if not _hail.is_empty():
		return {"prompt": "Dolmuş yanaşıyor", "prompt_sub": "Kaldırımda bekle"}
	if main.car.driving or main.tram.riding or main.vapur.riding:
		return {}
	var a: Array = _approaching()
	if a.is_empty():
		return {}
	return {"prompt": "Dolmuş geliyor (%d m)" % int(float(a[1]) / 8.0), "prompt_sub": "E: el kaldır (%d ₺)" % FARE, "prompt_key": "E"}
