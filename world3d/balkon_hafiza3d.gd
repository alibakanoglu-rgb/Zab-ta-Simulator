extends Node
# v318 D5b kalan "kavgada aldığın tarafa göre komşuların sonraki günlerde tepkisi" (balkon_hayat3d üst-alt kat kavgası).
#  * Kavgada seçtiğin yol (arabulucu / alt katın tarafı / üst katın tarafı / gürültü tutanağı) o balkonun altındaki
#    kaldırım noktasıyla Game.flags.balkon_hafiza'ya yazılır (en çok 8 kayıt, 7 gün yaşar).
#  * Sonraki günlerde (09.00-21.30, dışarıdayken) o noktanın 7 m yakınından geçince komşular hatırlar:
#    taraf tuttuğun komşu balkondan seslenir, sepetle börek/çay indirir (enerji), öteki perdeyi sertçe kapatır, laf atar;
#    arabuluculuk → iki balkon birlikte el sallar (barışmışlar); tutanak → ikisi de seni görünce içeri girer.
#  * Her kayıt en çok iki farklı günde tepki verir; aynı gün bir kez.
# Bağlar: world3d.setup (balkon_hayat3d kaydeder: BHZ.kaydet). KAPATMA: ENABLED = false → kayıt da tutulmaz.

const ENABLED: bool = true
const PX: float = 8.0
const YAKIN_M: float = 7.0
const OMUR: int = 7
const EN_COK: int = 8
const KONU: Array = ["çamaşır suyu", "sigara dumanı", "saksı çamuru", "mangal kokusu", "halı tozu"]
const KAZANAN: Array = [
	"Yukarıdan bir ses: \"Zabıta bey! Geçen gün %s meselesinde hakkımı aradın, sağ ol!\" İple bir sepet indi: içinde sıcak ev böreği, peçeteye sarılı. (Enerji +6)",
	"Balkondan seslendiler: \"Bizim zabıta geçiyor! Gel bir çay iç.\" Sepetle demli bir çay indi, bardağın altına şeker de koymuşlar. %s davası unutulmamış. (Enerji +6)",
]
const KAYBEDEN: Array = [
	" Öbür balkonda perde sertçe kapandı; arkasından bir ses: \"Taraflı zabıta!\"",
	" Öbür kattan biri saksıyı demonstratif biçimde suladı; damlalar tam senin önüne düştü.",
	" Öbür komşu balkona çıkıp seni görünce yüksek sesle telefonla konuşmaya başladı: \"...belediyeye şikâyet edeceğim, evet, zabıtayı...\"",
]
const BARIS: Array = [
	"Geçen günkü balkon kavgasının iki tarafı da balkonda: aralarında ipe bağlı bir tabak gidip geliyor. Seni görünce ikisi birden el salladı: \"Zabıta bey, sayende barıştık! %s meselesi kapandı.\"",
	"Üst kat aşağıya kurabiye sarkıtıyor, alt kat yukarıya mandal yolluyor. Seni görünce: \"Hakemimiz geldi!\" diye güldüler. Barış hâlâ yürürlükte.",
]
const SOGUK: Array = [
	"Balkondaki iki komşu seni görünce aynı anda içeri girdi; ilk kez bir konuda anlaştılar: sen.",
	"Kavgalı komşular barışmış: ikisi birlikte balkondan sana bakıp fısıldaşıyor. Konu belli: tutanak.",
]

var w = null
var _t: float = 2.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world) -> void:
	w = world
	_rng.randomize()
	if not ENABLED:
		set_process(false)


# balkon_hayat3d çağırır. taraf: "ara" | "alt" | "ust" | "tutanak"; konu: KAVGA indeksi.
static func kaydet(alt: Vector2, taraf: String, konu: int) -> void:
	if not ENABLED:
		return
	var l: Array = []
	var eski = Game.flags.get("balkon_hafiza", [])
	if eski is Array:
		for e in eski:
			if e is Dictionary and Game.day - int(e.get("g", 0)) <= OMUR and Vector2(float(e.get("x", 0.0)), float(e.get("y", 0.0))).distance_to(alt) > 3.0:
				l.append(e)
	l.append({"x": alt.x, "y": alt.y, "t": taraf, "k": konu, "g": Game.day, "r": -1, "n": 0, "b": Game.region})
	while l.size() > EN_COK:
		l.pop_front()
	Game.flags["balkon_hafiza"] = l


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.5
	var l = Game.flags.get("balkon_hafiza", [])
	if not (l is Array) or (l as Array).is_empty():
		return
	if w.mekan != null and bool(w.mekan.inside):
		return
	if bool(w.main.car.driving):
		return
	var h: float = Game.hour()
	if h < 9.0 or h >= 21.5:
		return
	var pm: Vector2 = w.main.player.position / PX
	for e in l:
		if not (e is Dictionary):
			continue
		var ed: Dictionary = e
		if String(ed.get("b", "")) != Game.region:
			continue
		var g: int = int(ed.get("g", 0))
		if Game.day <= g or Game.day - g > OMUR or int(ed.get("n", 0)) >= 2 or int(ed.get("r", -1)) == Game.day:
			continue
		if Vector2(float(ed.get("x", 0.0)), float(ed.get("y", 0.0))).distance_to(pm) > YAKIN_M:
			continue
		ed["r"] = Game.day
		ed["n"] = int(ed.get("n", 0)) + 1
		_tepki(ed)
		return


func _tepki(e: Dictionary) -> void:
	var konu: String = String(KONU[clampi(int(e.get("k", 0)), 0, KONU.size() - 1)])
	Game.stat("balkon_hafiza")
	match String(e.get("t", "")):
		"alt", "ust":
			var s: String = String(KAZANAN[_rng.randi() % KAZANAN.size()]) % konu
			s += String(KAYBEDEN[_rng.randi() % KAYBEDEN.size()])
			Game.eat(0, 6)
			Game.toast.emit(s)
		"ara":
			var b: String = String(BARIS[_rng.randi() % BARIS.size()])
			Game.toast.emit(b % konu if b.contains("%s") else b)
		_:
			Game.toast.emit(String(SOGUK[_rng.randi() % SOGUK.size()]))
