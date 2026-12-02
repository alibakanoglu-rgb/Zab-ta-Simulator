extends Node3D
# v153 G1e: Yan görev sokak sahnesi — "yer" adımında görev kişileri (Rukiye teyze, pazarcı Necmi, midyeci Rıza,
# çorapçı Kemal...) hedef noktanın yakınındaki kaldırımda iskeletli karakter modeli olarak durur, başlarının üstünde
# adları yazar; oyuncu yaklaşınca konuşma (yan_gorev "yer") oynar. Kişiler data/yan_gorevler.json'da adımın
# "kisiler" alanından gelir: [{"m": model adı (art/models/karakterler), "ad": görünen ad, "kip": karakter3d kipi}].
#  * Yalnız oyuncu 70 m içindeyken kurulur (model yükü yok denecek kadar az), adım değişince / uzaklaşınca kalkar.
#  * Yer seçimi: hedefin çevresinde spiral arama, main._fits ile yürünebilir ilk nokta (bina içine gömülmez).
# Bağ: world3d.setup → gorev_kisi (tek satır). KAPATMA: ENABLED = false → kişiler görünmez, görev yine çalışır.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const PX_PER_M: float = 8.0
const KUR_M: float = 70.0
const KALDIR_M: float = 90.0
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")

var w3d = null
var _anahtar: String = ""
var _kisiler: Array = []        # [{d (KR.hazirla), lbl, kip, sd}]
var _clock: float = 0.0


func setup(w) -> void:
	w3d = w


func _temizle() -> void:
	for k in _kisiler:
		var n: Node3D = (k["d"] as Dictionary).get("n")
		if n != null:
			n.queue_free()
		var l: Label3D = k.get("lbl")
		if l != null:
			l.queue_free()
	_kisiler.clear()
	_anahtar = ""


func _process(delta: float) -> void:
	if not ENABLED or w3d == null or w3d.main == null:
		return
	_clock += delta
	var m = w3d.main
	var yg = m.get("yan_gorev")
	var key: String = ""
	var s: Dictionary = {}
	var hp: Variant = null
	if yg != null and yg.aktif_mi():
		s = yg.adim()
		if String(s.get("type", "")) == "yer" and s.has("kisiler"):
			hp = yg.target_pos()
			if hp != null:
				key = "%s_%d" % [String(Game.flags.get("yan_aktif", "")), int(Game.flags.get("yan_adim", 0))]
	var ic: bool = w3d.get("mekan") != null and w3d.mekan.inside
	if key == "" or ic:
		if _anahtar != "":
			_temizle()
		return
	var pp: Vector2 = m.player.position
	var uzak: float = pp.distance_to(hp) / PX_PER_M
	if key != _anahtar:
		if _anahtar != "":
			_temizle()
		if uzak < KUR_M:
			_kur(key, s, hp)
	elif uzak > KALDIR_M:
		_temizle()
	for k in _kisiler:
		var d: Dictionary = k["d"]
		if d.get("sk") != null:
			KR.poz(d, String(k["kip"]), _clock, float(k["sd"]))


func _yer_bul(hp: Vector2) -> Vector2:
	var m = w3d.main
	for r in [0.0, 10.0, 18.0, 26.0, 36.0, 48.0, 62.0, 80.0]:
		var adim: int = 1 if r == 0.0 else 12
		for i in adim:
			var a: float = TAU * float(i) / float(adim)
			var p: Vector2 = hp + Vector2(cos(a), sin(a)) * r
			if m._fits(p):
				return p
	return hp


func _kur(key: String, s: Dictionary, hp: Vector2) -> void:
	_anahtar = key
	var orta: Vector2 = _yer_bul(hp)
	var ks: Array = s.get("kisiler", [])
	var n_k: int = ks.size()
	for i in n_k:
		var k: Dictionary = ks[i]
		var a: float = TAU * float(i) / float(maxi(n_k, 1)) + 0.6
		var p: Vector2 = orta + Vector2(cos(a), sin(a)) * (9.0 if n_k > 1 else 0.0)
		if not w3d.main._fits(p):
			p = orta
		var n: Node3D = KR.yukle(String(k.get("m", "yaya_amca_1")))
		if n == null:
			continue
		add_child(n)
		var d: Dictionary = KR.hazirla(n)
		var p3: Vector3 = w3d.p3(p, 0.0)
		var yon: Vector2 = (orta - p)
		if yon.length() < 0.5:
			yon = (w3d.main.player.position - p)
		var th: float = atan2(-yon.x, -yon.y)
		n.transform = Transform3D(Basis(Vector3.UP, th), p3)
		var l: Label3D = Label3D.new()
		l.text = String(k.get("ad", ""))
		l.font = FONT
		l.font_size = 40
		l.pixel_size = 0.006
		l.outline_size = 10
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.modulate = Color(1.0, 0.9, 0.55)
		l.position = p3 + Vector3(0, 2.15, 0)
		l.visibility_range_end = 25.0
		add_child(l)
		_kisiler.append({"d": d, "lbl": l, "kip": String(k.get("kip", "dur")), "sd": float(i) * 7.3 + 1.0})
