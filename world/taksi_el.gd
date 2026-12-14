extends Node
# v79 U5b: Sokakta taksiye el kaldırma.
#  - Caddede sana doğru gelen trafikteki sarı taksi (world3d._vehicle_kind "taxi") 60 m içindeyse HUD
#    "E: el kaldır" der. E → taksi selektör yapıp yavaşlayarak yanına gelir, durur (vehicles "hold").
#  - Durunca "Nereye abi?" menüsü: haritadaki işaret (varsa), ev ve şehrin bilinen yerleri. Seçince BiTaksim'in
#    pazarlık menüsü ve yolculuk ekranı aynen (world/taksi.gd street_offer). Şoför bazen kısa mesafeyi beğenmez.
#  - Yolculuk bitince ya da vazgeçince taksi trafiğe döner.
# taksi.gd setup'ta kurar; taksi.key_e / hud_prompt boştayken buraya sorar.
# KAPATMA: ENABLED = false → sokaktaki taksiler el kaldırınca durmaz (yalnız telefondan BiTaksim).

const ENABLED: bool = true
const KERB: bool = true                         # v82 U5c: false → taksi şeritte durur (v79 davranışı)
const HAIL_PX: float = 480.0                # en fazla bu kadar geriden (60 m)
const SIDE_PX: float = 72.0                 # oyuncu yola bu kadar yakın olmalı (9 m)
const WAIT_T: float = 40.0                  # menü açıkken taksi en çok bu kadar bekler
const SHORT_M: float = 350.0                # bundan kısa yol: şoför söylenir
const DESTS: Array = [20, 123, 209, 220, 351, 178]   # İstanbul: iskeleler ve meydanlar (bölgede yoksa atlanır)
const KISA: Array = [
	"Şoför: \"Abi burası yürüme mesafesi ama madem el kaldırdın... Açılış ücreti, kusura bakma.\"",
	"Şoför aynadan baktı: \"Bu kadarcık yere mi? Neyse, trafiğe ben de bakarım.\"",
]
const GORMEDI: Array = [
	"Taksi seni görmedi. Ya da gördü, \"vardiya değişimi\" levhasını hatırladı.",
	"Taksi selektör yaptı ama geçip gitti. Arka koltukta bir teyze el salladı.",
]

var taksi                                   # world/taksi.gd
var state: int = 0                          # 0 yok, 1 yanaşıyor, 2 durdu (menü), 3 yolculuk BiTaksim'de
var _v: Dictionary = {}
var _t: float = 0.0


func setup(t) -> void:
	taksi = t


func _main():
	return taksi.main


func _is_taxi(v: Dictionary, i: int) -> bool:
	var m = _main()
	if m.w3d == null:
		return false
	var p: Dictionary = m.traffic.paths[int(v["path"])]
	var k: String = String(p["kind"])
	if k != "yol" and k != "kopru":
		return false
	var kc: Array = m.w3d._vehicle_kind(v, i)
	return String(kc[0]) == "taxi"


# Oyuncuya doğru gelen en yakın taksi: [araç, öndeki mesafe px] ya da boş
func _approaching() -> Array:
	var m = _main()
	var pp: Vector2 = m.player.position
	var best: Array = []
	var bd: float = HAIL_PX
	var vs: Array = preload("res://world/trafik_lod.gd").liste(m.traffic)   # v461 yalnız yakın araçlar
	for j in vs.size():
		var v: Dictionary = vs[j]
		var i: int = int(v.get("_i", j))
		var pose: Array = m.traffic.pose_of(v)
		var pos: Vector2 = pose[0]
		var dir: Vector2 = pose[1]
		var rel: Vector2 = pp - pos
		var ahead: float = rel.dot(dir)
		if ahead <= 24.0 or ahead >= bd:
			continue
		if absf(rel.dot(Vector2(-dir.y, dir.x))) >= SIDE_PX:
			continue
		if not _is_taxi(v, i):
			continue
		bd = ahead
		best = [v, ahead]
	return best


func _busy() -> bool:
	var m = _main()
	return m.car.driving or m.tram.riding or m.vapur.riding or m.dolmus.riding or m.otobus.riding or int(taksi.state) != 0


func _process(delta: float) -> void:
	if not ENABLED or taksi == null or taksi.main == null or Game.paused or state == 0:
		return
	var m = _main()
	_t += delta
	if not _v.has("base_speed"):
		_v["base_speed"] = float(_v["speed"])
	var pose: Array = m.traffic.pose_of(_v)
	var pos: Vector2 = pose[0]
	var dir: Vector2 = pose[1]
	var rel: Vector2 = m.player.position - pos
	match state:
		1:
			var ahead: float = rel.dot(dir)
			_v["speed"] = float(_v["base_speed"]) * clampf((ahead - 10.0) / 220.0, 0.22, 1.0)
			if ahead < 14.0 and ahead > -40.0:
				_v["speed"] = float(_v["base_speed"])
				_v["hold"] = 1.0
				state = 2
				_t = 0.0
				Sfx.play("korna", -8.0, 1.2)
				_ask()
			elif ahead < -60.0 or rel.length() > 700.0 or _t > 25.0:
				_release(String(GORMEDI[randi() % GORMEDI.size()]))
		2:
			_v["hold"] = 1.0
			if int(taksi.state) == 3 or int(taksi.state) == 5:
				state = 3                              # v108: 5 = gerçek yolculuk (taksi_surus)
			elif int(taksi.state) == 4 or _t > WAIT_T or rel.length() > 200.0:
				_release("" if int(taksi.state) == 4 else "Şoför: \"Abi ben bekleyemem, arkada korna sesi var.\" Taksi gitti.")
		3:
			_v["hold"] = 1.0
			if int(taksi.state) != 3 and int(taksi.state) != 5:
				_release("")


func _release(msg: String) -> void:
	if _v.has("base_speed"):
		_v["speed"] = float(_v["base_speed"])
	_v["hold"] = 0.0
	_v.erase("kerb")
	_v = {}
	state = 0
	if msg != "":
		_main()._on_toast(msg)


# Taksi durdu: nereye?
func _ask() -> void:
	var m = _main()
	var opts: Array = []
	if m.phone.waypoint != null:
		var wp: Vector2 = m.phone.waypoint
		opts.append({"t": "Haritadaki işaret: %s" % String(m.phone.waypoint_name), "cb": _dest.bind(wp, String(m.phone.waypoint_name))})
	if Game.by_id.has(Game.home_id):
		opts.append({"t": "Ev (%s)" % String(Game.by_id[Game.home_id]["n"]), "cb": _dest.bind(Game.pos_of(Game.home_id), "Ev")})
	for id in DESTS:
		if not Game.by_id.has(int(id)):
			continue
		var q: Vector2 = Game.pos_of(int(id))
		if q.distance_to(m.player.position) < 150.0 * 8.0:
			continue                               # dibindeki yeri sunma
		opts.append({"t": String(Game.by_id[int(id)]["n"]), "cb": _dest.bind(q, String(Game.by_id[int(id)]["n"]))})
	opts.append({"t": "Vazgeç (\"Pardon, başkasına el sallıyordum\")", "cb": _cancel})
	m.menu.open("Taksi durdu. Şoför camı indirdi: \"Nereye abi?\"", opts)


func _dest(to: Vector2, nm: String) -> void:
	if state != 2:
		return
	var m = _main()
	if to.distance_to(m.player.position) / 8.0 < SHORT_M:
		m._on_toast(String(KISA[randi() % KISA.size()]))
	if not taksi.street_offer(to, nm):
		_release("Şoför telsizden çağrı aldı: \"Kusura bakma abi, rezervasyonum var.\" Taksi gitti.")


func _cancel() -> void:
	_release("Şoför camı kapattı. \"Hayırlı işler\" dedi; dörtlüleri de kapattı, kalbini de.")


# E tuşu: true = kullanıldı. taksi.key_e boştayken (state 0) çağırır.
func key_e() -> bool:
	if not ENABLED or taksi == null or taksi.main == null:
		return false
	if state == 2:
		_ask()                                     # menüyü kapattıysan yeniden sor
		return true
	if state != 0 or _busy():
		return false
	var a: Array = _approaching()
	if a.is_empty():
		return false
	_v = a[0]
	_t = 0.0
	state = 1
	if KERB:
		_v["kerb"] = true                          # v82 U5c: vehicles yavaşça sağa, kaldırıma yanaşır
	Game.stat("taksi_el")
	_main()._on_toast("El kaldırdın: \"Taksiii!\" Sarı taksi selektör yaptı, sağa yanaşıyor.")
	return true


func hud_prompt() -> Dictionary:
	if not ENABLED or taksi == null or taksi.main == null:
		return {}
	if state == 1:
		return {"prompt": "Taksi yanaşıyor", "prompt_sub": "Kaldırımda bekle"}
	if state == 2:
		return {"prompt": "Taksi bekliyor", "prompt_sub": "E: \"Nereye abi?\" menüsü", "prompt_key": "E"}
	if state != 0 or _busy():
		return {}
	var a: Array = _approaching()
	if a.is_empty():
		return {}
	return {"prompt": "Taksi geliyor (%d m)" % int(float(a[1]) / 8.0), "prompt_sub": "E: el kaldır", "prompt_key": "E"}
