extends Node
# v82 U3m-c: Yemiş İskelesi kuruyemişçileri (halic_iskele3d._nut_stalls) ile alışveriş.
#  Tezgâhlara ~15 m yaklaşınca "E: kuruyemiş al"; menüde fındık, Antep fıstığı, leblebi-üzüm, vapur külahı,
#  tadımlık isteme ve zabıta işi olarak fiyat etiketi denetimi (günde bir kez amir puanı).
#  Konum: venues.json "Yemiş İskelesi" kaydının "pier" [x m, z m, yaw] alanı + tezgâhların yerel merkezi.
# KAPATMA: ENABLED = false → E menüsü ve ipucu çıkmaz (tezgâhlar yine görünür).

const ENABLED: bool = true
const STALL_LOCAL: Vector2 = Vector2(12.0, 3.0)   # halic_iskele3d: tezgâhlar x 8.6-15.4, z 3.6 (yerel m)
const NEAR_M: float = 15.0
const TADIM: Array = [
	"Esnaf avucuna bir tutam fındık koydu: \"Tadına bak abi, beğenmezsen alma.\" Beğendin. Enerji +1",
	"\"Tadımlık bitti abi, sabah turist kafilesi geldi.\" Tezgâhta tadımlık tabağı bomboş.",
	"Esnaf leblebiyi uzattı: \"Bunu Çorum'dan dün getirdim.\" Leblebi senden yaşlı gibi. Enerji +1",
	"Antep fıstığından bir tane verdi, ağzı kapalı çıktı. Açmaya çalışırken tırnağın kırıldı.",
]
const ETIKET: Array = [
	"Etiketler tamam: kilo fiyatı, menşei, tarih. Esnaf gururla: \"Biz kurallı çalışırız.\" Amir memnun. (Amir +1)",
	"Fıstık çuvalında etiket yok. Esnaf hemen karton kesip yazdı: \"ANTEP — UYGUN\". Uyardın, düzeltildi. (Amir +1)",
	"Etikette \"kg 450 ₺\" yazıyor, terazide 100 g 60 ₺. Hesap yaptın, tutuyor. Esnaf: \"Matematik öğretmeniydim.\" (Amir +1)",
]

var main
var _pos: Vector2 = Vector2.ZERO              # tezgâh merkezi (px)
var _key: String = ""
var _ok: bool = false
var _last_day: int = -1


func setup(m) -> void:
	main = m


func _ensure() -> void:
	var key: String = "%s|%d" % [Game.region, Game.venues.size()]
	if key == _key:
		return
	_key = key
	_ok = false
	for v in Game.venues:
		if String(v.get("n", "")).begins_with("Yemiş") and v.has("pier"):
			var pr: Array = v["pier"]
			if pr.size() < 3:
				continue
			var yaw: float = float(pr[2])
			var lx: float = STALL_LOCAL.x
			var lz: float = STALL_LOCAL.y
			var wx: float = float(pr[0]) + lx * cos(yaw) + lz * sin(yaw)     # Y ekseninde dönüş (Node3D.rotation.y)
			var wz: float = float(pr[1]) - lx * sin(yaw) + lz * cos(yaw)
			_pos = Vector2(wx, wz) * 8.0
			_ok = true


func _near() -> bool:
	if not ENABLED or main == null or bool(main.car.driving):
		return false
	_ensure()
	return _ok and main.player.position.distance_to(_pos) < NEAR_M * 8.0


func key_e() -> bool:
	if not _near():
		return false
	var opts: Array = [
		{"t": "Kavrulmuş fındık, 100 g — 60 ₺ (enerji +6)", "cb": main._buy.bind("Sıcak fındığı külaha doldurdu, bir tane de üstüne koydu. Haliç'e karşı çıtır çıtır", 60, 6, 4)},
		{"t": "Antep fıstığı, 100 g — 140 ₺ (enerji +8)", "cb": main._buy.bind("Fıstıkların hepsi ağzı açık çıktı. Bugün şanslı günün", 140, 8, 4)},
		{"t": "Leblebi + kuru üzüm — 35 ₺ (enerji +4)", "cb": main._buy.bind("Leblebi-üzüm: zabıtanın devriye yakıtı. Cebine koydun", 35, 4, 3)},
		{"t": "Karışık çerez külahı (vapur için) — 90 ₺ (enerji +7)", "cb": main._buy.bind("Külahı vapurda açmak üzere aldın. Martılar şimdiden seni izliyor", 90, 7, 4)},
		{"t": "Tadımlık iste (bedava)", "cb": _taste},
		{"t": "Fiyat etiketi denetimi (zabıta)", "cb": _check},
	]
	main.menu.open("Yemiş kuruyemişçileri — Enerji: %d/100   Cüzdan: %s ₺" % [Game.energy, Game.fmt(Game.money)], opts)
	return true


func _taste() -> void:
	var i: int = randi() % TADIM.size()
	if i == 0 or i == 2:
		Game.energy = mini(100, Game.energy + 1)
	main._on_toast(String(TADIM[i]))


func _check() -> void:
	if _last_day == Game.day:
		main._on_toast("Bugün bu tezgâhları zaten denetledin. Esnaf: \"Yine mi abi? Gel bir çay iç bari.\"")
		return
	_last_day = Game.day
	Game.apply_fx({"amir": 1})
	main._on_toast(String(ETIKET[randi() % ETIKET.size()]))


func hud_prompt() -> Dictionary:
	if not _near():
		return {}
	return {"prompt": "Yemiş kuruyemişçileri", "prompt_sub": "E: kuruyemiş al, tadımlık iste, etiket denetimi", "prompt_key": "E"}
