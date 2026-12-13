extends RefCounted
# v430 E2 devamı: esnaf seni hatırlar. diyalog_secim.gd (işgalde Q ile konuşma) her konuşmanın sonucunu dükkân
# (patrol "spot" = mekân id) başına Game.flags'e yazar: "e2h_<spot>" = "anahtar|kaç kez|gün". Kayıtla birlikte saklanır.
# Sonraki gelişte:
#  * esnaf aynı adla karşılar ve geçen seferi anar ("Geçen sefer kibardın amirim...", "Yine mi el koyacaksın?");
#  * ikram olasılığı geçmişe göre değişir (göz yumduysan çay hazır, el koyduysan ikram yok, rüşvete kapalıysan seyrek);
#  * üçüncü gelişten sonra "Kaçıncı geliyorum, tutanak!" seçeneği çıkar.
# Metinler data/diyalog_secenek.json "hafiza", "hafiza_ayni_gun", "tekrar_secenek".
# KAPATMA: ENABLED = false → v418 gibi her konuşma ilk tanışma.

const ENABLED: bool = true
const ON_EK: String = "e2h_"


static func oku(spot: int) -> Dictionary:
	if not ENABLED:
		return {}
	var v = Game.flags.get(ON_EK + str(spot), null)
	if typeof(v) != TYPE_STRING:
		return {}
	var p: PackedStringArray = String(v).split("|")
	if p.size() < 3:
		return {}
	return {"k": p[0], "n": int(p[1]), "gun": int(p[2])}


# anahtar: kibar / sert / saka / kural / rusvet / topla
static func yaz(spot: int, anahtar0: String) -> void:
	if not ENABLED or anahtar0 == "":
		return
	var h: Dictionary = oku(spot)
	var n: int = int(h.get("n", 0)) + 1
	Game.flags[ON_EK + str(spot)] = "%s|%d|%d" % [anahtar0, n, int(Game.day)]


static func anahtar(tur: String, sonuc: String) -> String:
	if sonuc == "topla":
		return "topla"
	return tur


static func ikram_olasilik(h: Dictionary, p: float) -> float:
	if h.is_empty():
		return p
	match String(h["k"]):
		"rusvet":
			return 0.8
		"topla":
			return 0.0
		"kural":
			return 0.1
		"sert":
			return p * 0.5
	return p


# Geçmişi anan açılış lafı; boşsa "".
static func acilis(h: Dictionary, d: Dictionary, rng: RandomNumberGenerator) -> String:
	if h.is_empty():
		return ""
	var n: int = int(h["n"])
	if int(h["gun"]) == int(Game.day) and rng.randf() < 0.5:
		var ag: Array = d.get("hafiza_ayni_gun", [])
		if not ag.is_empty():
			return String(ag[rng.randi() % ag.size()]).replace("{n}", str(n + 1))
	var hz: Dictionary = d.get("hafiza", {})
	var a: Array = hz.get(String(h["k"]), [])
	if a.is_empty():
		return ""
	return String(a[rng.randi() % a.size()])


static func tekrar_var(h: Dictionary) -> bool:
	return not h.is_empty() and int(h["n"]) >= 2
