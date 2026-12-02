extends Node3D
# v126 F3: Pazar esnafıyla yüz yüze. pazar3d.gd'nin kurduğu tezgâhlardan birinin önüne gelince (≈1.6 m) HUD'da
# o tezgâhın esnafı ve ürünü yazar; E ile denetim o tezgâhın data/pazar.json kaydıyla açılır (eskiden mekân
# noktasında sıradaki kayıt açılıyordu — o yol hâlâ duruyor). Her tezgâh hep aynı esnafa bağlıdır (mekân + sıra).
#  - Yakındaki tezgâhların önünde mukavva fiyat kartı: ürün + etiket. Etiketi olmayan tezgâhta kart YOK
#    (oyuncu için ipucu: "etiket yok" bir ihlal).
#  - Denetlenen tezgâhın kartına o günün kararı yazılır (DENETLENDİ / UYARILDI / TUTANAK); aynı gün ikinci kez
#    denetlenmez, esnaf laf atar.
# Mantık: yalnız okur (pazar3d._cur, _layouts) ve main.pazar.open_rec'i çağırır.
# KAPATMA: ENABLED = false → kart yok, E eskisi gibi yalnız mekân noktasında çalışır.

const ENABLED: bool = true
const PZ = preload("res://world3d/pazar3d.gd")
const TR = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const NEAR_M: float = 1.6                    # tezgâh önüne bu kadar yakın
const CARD_M: float = 22.0                   # kart görünme uzaklığı
const CARDS: int = 10
const LAF2: Array = [
	"\"Amirim yine mi? Sabah baktınız ya, tartı aynı tartı.\"",
	"\"Bugün denetlendik abi, kâğıdı da astık, bak.\"",
	"\"Abi bir daha tartarsan domates utanacak.\"",
]

var w                                        # world3d.gd
var _cards: Array = []                       # [Node3D, Label3D]
var _card_mat: StandardMaterial3D
var _near: int = -1                          # oyuncunun önünde durduğu tezgâh (pazar3d layout sırası)
var _t: float = 0.0
var _done: Dictionary = {}                   # "gün|venue|tezgâh" → karar
var _open_key: String = ""                   # panel açıkken hangi tezgâh
var _connected: bool = false


func setup(world) -> void:
	w = world
	if not ENABLED:
		return
	_card_mat = StandardMaterial3D.new()
	_card_mat.albedo_color = Color(0.93, 0.9, 0.8)
	_card_mat.roughness = 0.95
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.46, 0.28, 0.012)
	for i in CARDS:
		var n: Node3D = Node3D.new()
		n.visible = false
		add_child(n)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = _card_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
		var lab: Label3D = Label3D.new()
		lab.font = FONT
		lab.font_size = 30
		lab.pixel_size = 0.0035
		lab.modulate = Color(0.12, 0.12, 0.14)
		lab.outline_size = 0
		lab.position = Vector3(0.0, 0.0, 0.008)
		lab.width = 120.0
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lab.visibility_range_end = CARD_M + 4.0
		n.add_child(lab)
		_cards.append([n, lab])


func _pz():
	return w.pazar3d if w != null else null


func _stalls() -> Array:
	var pz = _pz()
	if pz == null or int(pz._cur) < 0 or not pz._layouts.has(int(pz._cur)):
		return []
	return (pz._layouts[int(pz._cur)] as Dictionary)["stalls"]


static func _front(yaw: float) -> Vector3:
	return Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, yaw + PI)


func _venue_id() -> int:
	var pz = _pz()
	return int(Game.venues[int(pz._cur)].get("id", 0))


func _here() -> Array:
	var all: Array = w.main.pazar.stalls
	var here: Array = all.filter(func(x: Dictionary) -> bool: return String(x.get("bolge", "istanbul")) == Game.region)
	return all if here.is_empty() else here


# Tezgâh sırası → kayıt: mekâna göre kaydırılmış ardışık dizi (yan yana tezgâhlar farklı esnaf).
func _rec(si: int) -> Dictionary:
	var here: Array = _here()
	if here.is_empty():
		return {}
	var vi: int = int(_pz()._cur)
	var base: int = int(PZ._h(vi, 17) * 997.0)
	var r: Dictionary = here[(base + si) % here.size()]
	if w.pazar_itibar != null:
		r = w.pazar_itibar.rec_duzelt(_key(si), r)        # v135 F3c: bugün etiket astı / tartı ayarladı / kaçtı
	return r


func _key(si: int) -> String:
	return "%d|%d|%d" % [Game.day, _venue_id(), si]


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null:
		return
	if not _connected and w.main.pazar != null:
		w.main.pazar.inspected.connect(_on_inspected)
		_connected = true
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.25
	var st: Array = _stalls()
	_near = -1
	if st.is_empty() or bool(w.main.car.driving):
		for c in _cards:
			(c[0] as Node3D).visible = false
		return
	var me2: Vector2 = w.main.player.position / 8.0
	var bd: float = NEAR_M
	var order: Array = []
	for si in st.size():
		var s: Array = st[si]
		var sp: Vector3 = s[0]
		var fr: Vector3 = _front(float(s[1]))
		var fp: Vector2 = Vector2(sp.x + fr.x * 1.0, sp.z + fr.z * 1.0)
		var d: float = fp.distance_to(me2)
		if d < bd:
			bd = d
			_near = si
		if d < CARD_M:
			order.append([d, si])
	order.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	var used: int = 0
	for e in order:
		if used >= CARDS:
			break
		var si2: int = int(e[1])
		var rec: Dictionary = _rec(si2)
		if rec.is_empty():
			continue
		var karar: String = String(_done.get(_key(si2), ""))
		if not bool(rec.get("etiket_var", true)) and karar == "":
			continue                           # etiketsiz tezgâh: kart yok (ipucu)
		var s2: Array = st[si2]
		var p0: Vector3 = s2[0]
		var f2: Vector3 = _front(float(s2[1]))
		var c: Array = _cards[used]
		used += 1
		var n: Node3D = c[0]
		var lab: Label3D = c[1]
		var pos: Vector3 = p0 + f2 * 0.48 + Vector3(0.35, 0.0, 0.0)
		n.position = Vector3(pos.x, 1.02 + TR.at(pos.x, pos.z), pos.z)
		n.rotation = Vector3(-0.35, float(s2[1]) + PI, 0.0)
		n.visible = true
		var txt: String = "%s\n%s" % [String(rec.get("urun", "")).to_upper(), String(rec.get("etiket", ""))]
		lab.modulate = Color(0.12, 0.12, 0.14)
		match karar:
			"uygun":
				txt += "\nDENETLENDİ"
				lab.modulate = Color(0.08, 0.38, 0.14)
			"uyari":
				txt += "\nUYARILDI"
				lab.modulate = Color(0.55, 0.36, 0.02)
			"tutanak":
				txt += "\nTUTANAK"
				lab.modulate = Color(0.7, 0.08, 0.08)
		lab.text = txt
	for k in range(used, _cards.size()):
		(_cards[k][0] as Node3D).visible = false


func _on_inspected(_vid: int) -> void:
	if _open_key == "":
		return
	var k: String = String(w.main.pazar.last_karar)
	_done[_open_key] = k if k != "" else "uygun"
	if w.pazar_tepki != null:
		var parca: PackedStringArray = _open_key.split("|")
		var rec0: Dictionary = _rec(int(parca[2])) if parca.size() >= 3 and int(_pz()._cur) >= 0 else {}
		w.pazar_tepki.karar(_open_key, String(_done[_open_key]), rec0)   # v131 F3b
	_open_key = ""
	_t = 0.0


func key_e() -> bool:
	if not ENABLED or _near < 0 or w == null:
		return false
	var rec: Dictionary = _rec(_near)
	if rec.is_empty():
		return false
	var key: String = _key(_near)
	if bool(rec.get("kacti", false)) and not _done.has(key):
		# v135 F3c: esnaf kaçtı → sahipsiz tezgâha el koyma (tente iner, itibar pazar_tepki kuralıyla)
		_done[key] = "tutanak"
		w.pazar_itibar.el_koy(key, rec)
		if w.pazar_tepki != null:
			w.pazar_tepki.karar(key, "tutanak", rec)
		_t = 0.0
		return true
	if _done.has(key):
		w.main._on_toast("%s: %s" % [String(rec.get("esnaf", "Esnaf")), String(LAF2[(Game.day + _near) % LAF2.size()])])
		return true
	_open_key = key
	w.main.pazar.open_rec(_venue_id(), rec)
	return true


func hud_prompt() -> Dictionary:
	if not ENABLED or _near < 0:
		return {}
	var rec: Dictionary = _rec(_near)
	if rec.is_empty():
		return {}
	var karar: String = String(_done.get(_key(_near), ""))
	if bool(rec.get("kacti", false)) and karar == "":
		return {"prompt": "Sahipsiz tezgâh · " + String(rec.get("esnaf", "")), "prompt_sub": "Esnaf seni görünce kaçtı · E: el koyma tutanağı", "prompt_key": "E"}
	if karar != "":
		return {"prompt": "Tezgâh · " + String(rec.get("esnaf", "")), "prompt_sub": "Bugün denetlendi · E: selamlaş", "prompt_key": "E"}
	var et: String = String(rec.get("etiket", "")) if bool(rec.get("etiket_var", true)) else "etiket yok"
	var hava: String = ""
	if w.pazar_tepki != null:
		hava = " · pazar " + w.pazar_tepki.ton_adi(w.pazar_tepki.ton())     # v131 F3b
	return {"prompt": "Tezgâh · " + String(rec.get("esnaf", "")), "prompt_sub": "%s · %s · E: denetle%s" % [String(rec.get("urun", "")), et, hava], "prompt_key": "E"}
