extends Node3D
# v313 D7c kalan "belediye mama otomatı": parkların sokağa bakan kenarında yeşil-beyaz mama otomatı.
#  * Konum: her park mekânının (Game.venues, c == "park") 8 karo çevresinde, sokak/meydana komşu bir park karosunun
#    kenarından 0,8 m içeride; ağaçsız karo tercih edilir. Yüzü sokağa.
#  * Görünüm: 1,6 m dolap, üstte "MAMA OTOMATI" + pati, ekran, yuvarlak şişe ağzı, altta mama oluğu + tepsi.
#  * E (1,8 m): "etraftan pet şişe topla, at" → çantaya +2 porsiyon mama (Game.flags.mama_porsiyon, mama_kabi3d ile ortak),
#    tepsiye mama dökülür (60 sn görünür); günde bir kez. Bazı günler (otomat + gün karması %20) arızalı: ekranda
#    "ARIZALI — Alo 153", seçenek "kapağına vur" (bazen çalışır) ya da "arızayı bildir" (Amir +1).
#  * Oyuncunun 120 m çevresindeki otomatlar kurulur.
# Bağlar: world3d.setup → ek_etkilesim. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const TILE: float = 6.0
const T_STREET: int = 1
const T_PLAZA: int = 2
const T_PARK: int = 4
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const R_KUR: float = 120.0
const E_M: float = 1.8
const PORSIYON: int = 2
const ARIZA_P: float = 0.2
const AT_LAF: Array = [
	"Çimenlikten iki pet şişe topladın, ağzından attın. Makine \"Teşekkürler, doğa sizi seviyor!\" dedi, tepsiye bir avuç mama döktü. Avucunu doldurup çantaya koydun. (+%d porsiyon mama)",
	"Bankın altında bir şişe, çöpün yanında bir tane daha. Otomat ikisini yuttu, \"tık tık tık\" diye mama saydı. Köşedeki kedi sesi duyup geldi bile. (+%d porsiyon mama)",
	"Şişeyi attın, makine bir süre düşündü, sonra mamayı döktü. Yanındaki çocuk babasına: \"Baba, zabıta da şişe atıyor!\" (+%d porsiyon mama)",
]
const VUR_OLDU: String = "Kapağın yanına iki kez vurdun. Ekran bir titredi, \"ARIZALI\" yazısı gitti, oluktan bir avuç mama düştü. Teknoloji de Türk usulü tamir olur. (+%d porsiyon mama)"
const VUR_OLMADI: Array = [
	"Kapağa vurdun. Makine \"bip\" dedi, sonra sustu. Arkandan geçen amca: \"Ben de vurdum, olmadı. Benimki sol taraftan vurmaktı.\"",
	"Vurdun; ekran söndü, yandı, yine \"ARIZALI\". En azından denedin.",
]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _yerler: Array = []            # [id, p (m, Vector2), yuz (Vector2: sokağa)]
var _ykey: String = ""
var _kur: Dictionary = {}          # id → {"n", "p", "yuz", "tepsi": Node3D, "tepsi_t": float, "ekran": Label3D}
var _t: float = 0.0
var _aktif: int = -1
var _mat: Dictionary = {}


func setup(wd) -> void:
	w = wd
	_rng.randomize()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _h(k: String) -> float:
	return float(absi(hash(k)) % 1000) / 1000.0


func _tip(tx: int, ty: int) -> int:
	return int(w.city.t_at(tx, ty))


func _ariza(id: int) -> bool:
	return _h("otomat|%d|%d" % [id, Game.day]) < ARIZA_P and int(Game.flags.get("otomat_tamir", -1)) != Game.day


func _listele() -> void:
	var k: String = "%s|%d" % [Game.region, Game.venues.size()]
	if k == _ykey or w.city == null:
		return
	_ykey = k
	_yerler.clear()
	for id in _kur.keys():
		_sil(id)
	var dirs: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for v in Game.venues:
		if String(v.get("c", "")) != "park":
			continue
		var vp: Vector2 = Game.venue_pos(v) / PX
		var cx: int = int(floor(vp.x / TILE))
		var cy: int = int(floor(vp.y / TILE))
		var en: float = 1e9
		var sec: Array = []
		for dy in range(-8, 9):
			for dx in range(-8, 9):
				var tx: int = cx + dx
				var ty: int = cy + dy
				if _tip(tx, ty) != T_PARK:
					continue
				for d in dirs:
					var dd: Vector2i = d
					var nt: int = _tip(tx + dd.x, ty + dd.y)
					if nt != T_STREET and nt != T_PLAZA:
						continue
					var puan: float = float(dx * dx + dy * dy)
					if w.city.has_method("_hash") and float(w.city._hash(tx, ty)) > 0.3:
						puan += 30.0                     # ağaçlı karo: ağaç gövdesi yakın olabilir
					if puan < en:
						en = puan
						var yuz: Vector2 = Vector2(dd.x, dd.y)
						var merkez: Vector2 = Vector2((float(tx) + 0.5) * TILE, (float(ty) + 0.5) * TILE)
						sec = [int(v.get("id", 0)), merkez + yuz * (TILE * 0.5 - 0.8), yuz]
		if not sec.is_empty():
			_yerler.append(sec)


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null:
		return
	for id in _kur.keys():
		var e: Dictionary = _kur[id]
		if float(e["tepsi_t"]) > 0.0:
			e["tepsi_t"] = float(e["tepsi_t"]) - delta
			var tp = e.get("tepsi")
			if tp != null and is_instance_valid(tp):
				(tp as Node3D).visible = float(e["tepsi_t"]) > 0.0
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.5
	_listele()
	var pm: Vector2 = w.main.player.position / PX
	var gorulen: Dictionary = {}
	for y in _yerler:
		var ya: Array = y
		var id: int = int(ya[0])
		var p: Vector2 = ya[1]
		if pm.distance_to(p) > R_KUR:
			continue
		gorulen[id] = true
		if not _kur.has(id):
			_kur[id] = _yap(id, p, ya[2])
		var e2: Dictionary = _kur[id]
		var ek: Label3D = e2["ekran"]
		if is_instance_valid(ek):
			var tx: String = "ARIZALI\nAlo 153" if _ariza(id) else "ŞİŞE AT\nMAMA ÇIKSIN"
			if ek.text != tx:
				ek.text = tx
				ek.modulate = Color(1.0, 0.35, 0.3) if _ariza(id) else Color(0.55, 1.0, 0.7)
	for id in _kur.keys():
		if not gorulen.has(id):
			_sil(id)


func _sil(id) -> void:
	var e: Dictionary = _kur.get(id, {})
	_kur.erase(id)
	var n = e.get("n")
	if n != null and is_instance_valid(n):
		(n as Node3D).queue_free()


func _m(c: Color, em: bool = false) -> StandardMaterial3D:
	var key: String = c.to_html() + str(em)
	if _mat.has(key):
		return _mat[key]
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.55
	if em:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 0.6
	_mat[key] = m
	return m


func _kutu(ust: Node3D, boy: Vector3, poz: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = boy
	mi.mesh = bm
	mi.material_override = mat
	mi.position = poz
	mi.visibility_range_end = 80.0
	ust.add_child(mi)
	return mi


func _yazi(ust: Node3D, s: String, poz: Vector3, boy: int, c: Color) -> Label3D:
	var lb: Label3D = Label3D.new()
	lb.text = s
	lb.font = FONT
	lb.font_size = boy
	lb.pixel_size = 0.0028
	lb.outline_size = 0
	lb.modulate = c
	lb.position = poz
	lb.double_sided = false
	lb.visibility_range_end = 30.0
	ust.add_child(lb)
	return lb


# Yerel: −Z = sokağa (ön yüz), +X sağ.
func _yap(_id: int, p: Vector2, yuz: Vector2) -> Dictionary:
	var n: Node3D = Node3D.new()
	n.name = "MamaOtomati"
	add_child(n)
	n.position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	n.rotation.y = atan2(-yuz.x, -yuz.y)
	var yesil: StandardMaterial3D = _m(Color(0.16, 0.55, 0.32))
	var beyaz: StandardMaterial3D = _m(Color(0.93, 0.94, 0.92))
	var koyu: StandardMaterial3D = _m(Color(0.15, 0.16, 0.17))
	_kutu(n, Vector3(0.74, 0.08, 0.56), Vector3(0.0, 0.04, 0.0), koyu)                 # kaide
	_kutu(n, Vector3(0.7, 1.5, 0.5), Vector3(0.0, 0.83, 0.0), yesil)                   # gövde
	_kutu(n, Vector3(0.6, 0.95, 0.01), Vector3(0.0, 0.95, -0.255), beyaz)              # ön panel
	_kutu(n, Vector3(0.74, 0.16, 0.54), Vector3(0.0, 1.66, 0.0), beyaz)                # başlık kutusu
	_kutu(n, Vector3(0.32, 0.17, 0.012), Vector3(0.0, 1.27, -0.262), koyu)             # ekran çerçevesi
	_kutu(n, Vector3(0.12, 0.12, 0.02), Vector3(-0.15, 1.02, -0.265), koyu)            # şişe ağzı
	_kutu(n, Vector3(0.08, 0.08, 0.022), Vector3(-0.15, 1.02, -0.268), _m(Color(0.05, 0.05, 0.05)))
	_kutu(n, Vector3(0.3, 0.14, 0.06), Vector3(0.0, 0.48, -0.28), koyu)                # mama oluğu
	_kutu(n, Vector3(0.34, 0.03, 0.18), Vector3(0.0, 0.38, -0.33), _m(Color(0.6, 0.62, 0.64)))   # tepsi
	# pati izi (ön panelde)
	var pati: StandardMaterial3D = _m(Color(0.16, 0.55, 0.32))
	_kutu(n, Vector3(0.1, 0.08, 0.01), Vector3(0.15, 0.73, -0.262), pati)
	for o in [Vector2(-0.05, 0.07), Vector2(-0.015, 0.1), Vector2(0.02, 0.1), Vector2(0.055, 0.07)]:
		var ov: Vector2 = o
		_kutu(n, Vector3(0.028, 0.03, 0.01), Vector3(0.15 + ov.x, 0.73 + ov.y, -0.262), pati)
	var tepsi: Node3D = Node3D.new()
	n.add_child(tepsi)
	tepsi.visible = false
	for i in 6:
		_kutu(tepsi, Vector3(0.04, 0.025, 0.035), Vector3(-0.1 + float(i % 3) * 0.08, 0.405, -0.36 + floor(float(i) / 3.0) * 0.05), _m(Color(0.5, 0.32, 0.16)))
	var bas: Label3D = _yazi(n, "MAMA OTOMATI", Vector3(0.0, 1.69, -0.276), 34, Color(0.1, 0.4, 0.22))
	bas.rotation.y = PI
	var alt: Label3D = _yazi(n, "Belediye Veteriner İşleri", Vector3(0.0, 1.6, -0.276), 16, Color(0.25, 0.3, 0.28))
	alt.rotation.y = PI
	var ek: Label3D = _yazi(n, "ŞİŞE AT\nMAMA ÇIKSIN", Vector3(0.0, 1.27, -0.27), 20, Color(0.55, 1.0, 0.7))
	ek.rotation.y = PI
	ek.shaded = false
	var sise: Label3D = _yazi(n, "PET ŞİŞE", Vector3(-0.15, 0.92, -0.264), 14, Color(0.2, 0.22, 0.24))
	sise.rotation.y = PI
	return {"n": n, "p": p, "yuz": yuz, "tepsi": tepsi, "tepsi_t": 0.0, "ekran": ek}


# ---------- etkileşim ----------
func _yakindaki() -> int:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return -1
	var pm: Vector2 = w.main.player.position / PX
	var en: float = E_M
	var r: int = -1
	for id in _kur.keys():
		var e: Dictionary = _kur[id]
		var on: Vector2 = Vector2(e["p"]) + Vector2(e["yuz"]) * 0.6
		var L: float = pm.distance_to(on)
		if L < en:
			en = L
			r = int(id)
	return r


func hud_prompt() -> Dictionary:
	var id: int = _yakindaki()
	if id < 0:
		return {}
	if _ariza(id):
		return {"prompt": "Mama otomatı (ARIZALI)", "prompt_sub": "E: kapağına vur · arızayı bildir", "prompt_key": "E"}
	if int(Game.flags.get("otomat_gun", -1)) == Game.day:
		return {"prompt": "Mama otomatı", "prompt_sub": "Bugün şişe attın · E: bak", "prompt_key": "E"}
	return {"prompt": "Mama otomatı", "prompt_sub": "E: pet şişe topla, at → mama", "prompt_key": "E"}


func key_e() -> bool:
	var id: int = _yakindaki()
	if id < 0:
		return false
	_aktif = id
	var ops: Array = []
	var bas: String = "Yeşil-beyaz mama otomatı. Ekranda \"Şişe at, mama çıksın\"; tepsinin kenarında birkaç kırıntı, yakında bir kedi nöbette."
	if _ariza(id):
		bas = "Ekran kırmızı: \"ARIZALI — Alo 153\". Şişe ağzına biri bir şişe sıkıştırmış, yarısı dışarıda."
		ops.append({"t": "Kapağın yanına vur", "cb": _vur})
		if int(Game.flags.get("otomat_bildir", -1)) != Game.day:
			ops.append({"t": "Arızayı belediyeye bildir (telsizden)", "cb": _bildir})
	elif int(Game.flags.get("otomat_gun", -1)) != Game.day:
		ops.append({"t": "Etraftan pet şişe topla, at (3 dk)", "cb": _at})
	else:
		bas += " Bugün zaten şişe attın; kedi yine de umutla bakıyor."
	ops.append({"t": "Geç", "cb": func() -> void: pass})
	w.main.menu.open(bas, ops)
	return true


func _mama_ver() -> void:
	Game.flags["otomat_gun"] = Game.day
	Game.flags["mama_porsiyon"] = int(Game.flags.get("mama_porsiyon", 0)) + PORSIYON
	var e: Dictionary = _kur.get(_aktif, {})
	if not e.is_empty():
		e["tepsi_t"] = 60.0
		var tp = e.get("tepsi")
		if tp != null and is_instance_valid(tp):
			(tp as Node3D).visible = true
	Game.stat("mama_otomati")


func _at() -> void:
	Game.advance_minutes(3)
	_mama_ver()
	Game.toast.emit(String(AT_LAF[_rng.randi() % AT_LAF.size()]) % PORSIYON)


func _vur() -> void:
	if _rng.randf() < 0.35 and int(Game.flags.get("otomat_gun", -1)) != Game.day:
		Game.flags["otomat_tamir"] = Game.day
		_mama_ver()
		Game.toast.emit(VUR_OLDU % PORSIYON)
	else:
		Game.toast.emit(String(VUR_OLMADI[_rng.randi() % VUR_OLMADI.size()]))


func _bildir() -> void:
	Game.flags["otomat_bildir"] = Game.day
	Game.apply_fx({"amir": 1})
	Game.toast.emit("Telsize bastın: \"Parktaki mama otomatı arızalı, şişe sıkışmış.\" Merkez: \"Not aldık, Veteriner İşleri'ne iletiyoruz.\" Sonra ekledi: \"Sen de bir şişe at, belki açılır.\" (Amir +1)")
	Game.stat("otomat_bildir")
