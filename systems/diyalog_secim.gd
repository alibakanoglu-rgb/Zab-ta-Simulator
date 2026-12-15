extends Node
# v418 E2: Diyaloglarda seçenek. Yayayken bir işgale Q (sözlü uyarı) basınca anında uyarmak yerine esnafla konuşma
# penceresi açılır: esnafın açılış lafı (işgal türünün kendi lafı ya da genel açılış), ardından 4 seçenek
# (kibar / sert / şakacı / el koy). %30 ihtimalle esnaf ikram teklif eder (çay, kolonya, çekirdek...); o zaman
# seçenekler rüşvete kapalı iki cevap + "ikramı al, göz yum" olur. Seçime göre esnafın cevabı, itibar etkisi
# (amir / esnaf / vicdan) ve sonuç: uyar (işgal uyarıldı, görev sayaçları eskisi gibi ilerler), topla (el konur),
# birak (işgal yerinde kalır). Metinler data/diyalog_secenek.json'da.
# Araçtan camdan uyarı (Q), zaten uyarılmış işgal ve iç mekân eski usul (anında) kalır.
# Bağlantı: main._patrol_act içinde tek satır. KAPATMA: ENABLED = false → Q eskisi gibi anında uyarır.

const ENABLED: bool = true
const EH = preload("res://systems/esnaf_hafiza.gd")   # v430 esnaf seni hatırlar (EH.ENABLED)

var main = null
var _d: Dictionary = {}
var _bekleyen: int = -1
var _pos: Vector2 = Vector2.ZERO
var _secenek: Array = []
var _spot: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(m) -> void:
	main = m
	_rng.randomize()
	if not ENABLED:
		return
	_d = Game.load_dict("res://data/diyalog_secenek.json")
	m.dialogue.finished.connect(_bitti)


# true: konuşma açıldı (çağıran anında uyarı yapmasın).
func ac(at: Vector2) -> bool:
	if not ENABLED or _d.is_empty() or main.dialogue.active:
		return false
	var i: int = main.patrol.nearest(at)
	if i < 0:
		return false
	var it: Dictionary = main.patrol.items[i]
	if int(it["state"]) != 0:
		return false
	var adlar: Array = _d.get("esnaf_ad", ["Esnaf"])
	var spot: int = int(it["spot"])
	var h: Dictionary = EH.oku(spot)
	var ad_i: int = posmod(spot * 7, adlar.size()) if EH.ENABLED else posmod(spot * 7 + i, adlar.size())   # v430: aynı dükkân aynı esnaf
	var ad: String = String(adlar[ad_i])
	var ikram: bool = _rng.randf() < EH.ikram_olasilik(h, float(_d.get("ikram_olasilik", 0.3)))
	var acilis: String = ""
	if ikram:
		acilis = _sec(_d.get("ikram", []))
	else:
		var kl: Array = it.get("lines", [])
		acilis = _sec(kl) if not kl.is_empty() and _rng.randf() < 0.6 else _sec(_d.get("acilis", []))
	var hl: String = EH.acilis(h, _d, _rng)
	if hl != "":
		acilis = hl + " " + acilis if ikram else hl
	_secenek = (_d.get("ikram_secenek", []) if ikram else _d.get("secenek", [])).duplicate(true)
	if not ikram and EH.tekrar_var(h) and _d.has("tekrar_secenek"):
		_secenek.append((_d["tekrar_secenek"] as Dictionary).duplicate(true))
	var ch: Array = []
	for k in _secenek.size():
		var s: Dictionary = _secenek[k]
		var cv: Array = s.get("r", [])
		ch.append({"t": _etiket(String(s.get("tur", ""))) + String(s["t"]), "id": "e2_%d" % k, "fx": s.get("fx", {}),
			"r": _sec(cv) if not cv.is_empty() else "..."})
	_bekleyen = i
	_spot = spot
	_pos = it["pos"]
	Sfx.play("duduk", -10.0, 1.2)
	main.dialogue.play([
		{"s": "%s · %s" % [ad, String(it["kind"])], "t": acilis, "c": ch},
	])
	return true


func _etiket(tur: String) -> String:
	match tur:
		"kibar":
			return "[Kibar] "
		"sert":
			return "[Sert] "
		"saka":
			return "[Şaka] "
		"kural":
			return "[Rüşvete kapalı] "
		"rusvet":
			return "[Göz yum] "
	return ""


func _sec(a: Array) -> String:
	if a.is_empty():
		return "..."
	return String(a[_rng.randi() % a.size()])


func _bitti(secim: String) -> void:
	if _bekleyen < 0:
		return
	var i: int = _bekleyen
	_bekleyen = -1
	if not secim.begins_with("e2_"):
		return
	var k: int = int(secim.substr(3))
	if k < 0 or k >= _secenek.size():
		return
	var its: Array = main.patrol.items
	if i >= its.size() or (its[i]["pos"] as Vector2) != _pos:
		return
	var sonuc: String = String((_secenek[k] as Dictionary).get("sonuc", "uyar"))
	EH.yaz(_spot, EH.anahtar(String((_secenek[k] as Dictionary).get("tur", "")), sonuc))
	if main.get("yaya_tepki") != null:                  # v473 E4: çevredekiler konuşmaya tepki verir
		main.yaya_tepki.cevre(_pos, String((_secenek[k] as Dictionary).get("tur", "")))
	match sonuc:
		"topla":
			main.patrol.act(_pos, true)
			Sfx.play("topla", -4.0)
			main._on_toast("El konuldu: %s. (Konuşmanın etkisi itibarına işlendi.)" % String(its[i]["kind"]))
		"birak":
			main._on_toast("İşgal yerinde kaldı. Vicdanın sızladı, cebin değil.")
		_:
			main.patrol.act(_pos, false)
			main._on_toast("Esnaf işgali kaldırıyor. (Sözlü uyarı sayıldı.)")
