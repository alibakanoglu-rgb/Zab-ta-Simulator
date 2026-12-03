extends Node3D
# v248 D10b kalan "Cuma öğle avlu kalabalığı" (detay defteri §3 haftalık ritim — nötr ortam): Cuma öğlesi cami önü.
#  * Cuma 12.30-14.00, adında "Cami" geçen mekânların önündeki meydan/sokak karolarında (cami gövdesinden 4-12 karo,
#    camiye en yakın açık karo = avlu kapısı tarafı): 12.30-13.00 gelen gruplar, 13.00-13.35 vakit (önü sakin, yalnız
#    satıcılar bekler), 13.35-14.00 çıkış kalabalığı (sohbet eden gruplar, el sıkışanlar).
#  * Kapı önünde üç seyyar tezgâh: süzme bal-peynir, takke-tespih-misvak, "3 çift çorap 100 ₺".
#  * E (tezgâhların yanında): göz yum (Esnaf +1) / kaldırımı açmalarını söyle (Amir +1) / tutanak (Amir +2, Esnaf −1,
#    Vicdan −1); kalabalıkta "ayakkabısını bulamayan amcaya yardım" (Vicdan +1). Cami başına günde bir.
#  * Mizah yalnız satıcılar, park ve ayakkabı karmaşası üzerine; ibadetin kendisi konu edilmez.
# KAPATMA: ENABLED = false → Cuma cami önü eskisi gibi.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const PX: float = 8.0
const YAKIN_M: float = 110.0
const ERKEK: Array = ["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_genc_1", "yaya_esnaf_1", "yaya_esnaf_2", "kapici", "ogrenci"]
const TEZGAH: Array = [
	["SÜZME BAL · KÖY PEYNİRİ", Color(0.85, 0.6, 0.15)],
	["TAKKE · TESPİH · MİSVAK", Color(0.25, 0.45, 0.3)],
	["3 ÇİFT ÇORAP 100 ₺", Color(0.3, 0.35, 0.6)],
]
const GOZ_YUM: Array = [
	"\"Bugün Cuma, yarım saat sonra toplarlar\" dedin. Balcı bir kavanozun kapağını açıp kaşık uzattı: \"Tadına bak abi, arı bizzat kendisi getirdi.\" Bakmadın; görevdesin. (Esnaf +1)",
	"Göz yumdun. Çorapçı arkandan seslendi: \"Abi senin numaran kaç? 42 mi? Al şunu, hediye.\" Almadın. Çorapçı yine de cebine sıkıştırmaya çalıştı. (Esnaf +1)",
]
const UYAR: Array = [
	"\"Arkadaşlar kaldırımı açın, yaşlılar geçemiyor!\" Tezgâhlar yarım metre geri çekildi. Takkeci: \"Abi yarım metre yetti mi?\" Yetti. (Amir +1)",
	"Uyardın. Balcı tezgâhı duvara yasladı, peynirci bir kasayı yere indirdi; geçiş açıldı. Çıkan kalabalık sana dua ederek geçti. (Amir +1)",
]
const TUTANAK: String = "Tutanak tuttun: izinsiz satış, kaldırım işgali. Çorapçı tezgâhını iki dakikada katladı, çoraplar çantaya, kendisi köşeye. Haftaya aynı yerde olacağını ikiniz de biliyorsunuz. (Amir +2, Esnaf −1, Vicdan −1)"
const AYAKKABI: Array = [
	"Bir amca kapının önünde ayakkabısını arıyor: \"Siyahtı, 43 numara, bağcıklı.\" Kapıda kırk tane siyah, 43 numara, bağcıklı ayakkabı var. Birlikte aradınız; sonunda ayakkabı amcanın elindeki poşetten çıktı. (Vicdan +1)",
	"\"Evladım benim terlik buradaydı!\" Terlik bulundu, ama teki. Diğer teki üç kişi sonra, başka bir amcanın ayağında, o da kendi teki sanıyormuş. Barışarak ayrıldılar. (Vicdan +1)",
]
const PARK: String = "Cami önünde ikinci, hatta üçüncü sıra park: dörtlüler yanıyor, ön camlarda \"5 dk\" kâğıdı. Sokağın ortasından tek şerit kalmış; bir minibüs şoförü camdan sana bakıyor: \"Bir şey yapmayacak mısın?\""

var w = null
var _root: Node3D = null
var _camiler: Array = []                     # [venue, kapı noktası (m), camiye yön (birim)]
var _key: String = ""
var _aktif: String = ""
var _kisiler: Array = []                     # [d, kip, sd]
var _tezgah_p: Vector2 = Vector2(1e9, 1e9)
var _kalab_p: Vector2 = Vector2(1e9, 1e9)
var _cami: Dictionary = {}
var _t: float = 0.0
var _an: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 5051


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _listele() -> void:
	var k: String = "%s|%d" % [Game.region, Game.venues.size()]
	if k == _key:
		return
	_key = k
	_camiler.clear()
	for v in Game.venues:
		var n: String = String(v.get("n", ""))
		if not n.contains("Cami"):
			continue
		var pv: Vector2 = Game.venue_pos(v)
		var tc: Vector2i = Vector2i(int(pv.x / 48.0), int(pv.y / 48.0))
		var en: float = 1e9
		var kapi: Vector2 = Vector2.ZERO
		for dy in range(-12, 13):
			for dx in range(-12, 13):
				var dd: float = Vector2(float(dx), float(dy)).length()
				if dd < 4.0 or dd > 12.0:
					continue
				var tp: Vector2 = Vector2(float(tc.x + dx) + 0.5, float(tc.y + dy) + 0.5) * 48.0
				var tt: int = Game.tile_type(tp)
				if tt != 2 and tt != 1:
					continue
				if dd < en:
					en = dd
					kapi = tp / PX
		if en > 100.0:
			continue
		var yon: Vector2 = (pv / PX - kapi).normalized()
		_camiler.append([v, kapi, yon])


func _faz() -> String:
	if Game.weekday() != 4:
		return ""
	var h: float = Game.hour()
	if h >= 12.5 and h < 13.0:
		return "gelis"
	if h >= 13.0 and h < 13.58:
		return "vakit"
	if h >= 13.58 and h < 14.0:
		return "cikis"
	return ""


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	var faz: String = _faz()
	if faz == "" or _icerde():
		if _aktif != "":
			_temizle()
		return
	_listele()
	var pm: Vector2 = w.main.player.position / PX
	var en: float = YAKIN_M
	var sec: Array = []
	for c in _camiler:
		var d: float = (c[1] as Vector2).distance_to(pm)
		if d < en:
			en = d
			sec = c
	if sec.is_empty():
		if _aktif != "":
			_temizle()
		return
	var anahtar: String = "%d|%s|%d" % [int((sec[0] as Dictionary).get("id", 0)), faz, Game.day]
	if anahtar != _aktif:
		_temizle()
		_aktif = anahtar
		_kur(sec, faz)


func _temizle() -> void:
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_kisiler.clear()
	_aktif = ""
	_tezgah_p = Vector2(1e9, 1e9)
	_kalab_p = Vector2(1e9, 1e9)


func _kur(c: Array, faz: String) -> void:
	_root = Node3D.new()
	_root.name = "CumaCikisi"
	add_child(_root)
	_cami = c[0]
	var kapi: Vector2 = c[1]
	var yon: Vector2 = c[2]
	var yan: Vector2 = Vector2(-yon.y, yon.x)
	var rr: RandomNumberGenerator = RandomNumberGenerator.new()
	rr.seed = int(_cami.get("id", 0)) * 911 + Game.day
	# tezgâhlar: kapının iki yanında, kalabalığın kenarında
	var tp0: Vector2 = kapi - yon * 2.5 + yan * 3.2
	_tezgah_p = tp0
	for i in TEZGAH.size():
		var tp: Vector2 = tp0 + yan * (float(i) * 1.6) - yon * float(i % 2) * 0.3
		_tezgah(tp, yon, TEZGAH[i])
		_kisi(String(ERKEK[(i * 3 + Game.day) % ERKEK.size()]), tp + yon * 0.8, -yon, "sat" if faz != "vakit" else "dur", float(i) * 1.4)
	# kalabalık
	var adet: int = {"gelis": 6, "vakit": 1, "cikis": 11}[faz]
	_kalab_p = kapi - yon * 2.0
	for i in adet:
		var g: int = i / 3
		var merkez: Vector2 = kapi - yon * (1.5 + float(g) * 1.6) + yan * (float(g % 3) - 1.0) * 2.4
		var a: float = TAU * float(i % 3) / 3.0 + rr.randf() * 0.6
		var p: Vector2 = merkez + Vector2(cos(a), sin(a)) * 0.62
		var bak: Vector2 = (merkez - p).normalized()
		var kip: String = "konus" if rr.randf() < 0.55 else "dur"
		if faz == "gelis" and i % 3 == 0:
			bak = yon
			kip = "dur"
		if faz == "cikis" and i % 5 == 4:
			kip = "selam"
		_kisi(String(ERKEK[(i + int(_cami.get("id", 0))) % ERKEK.size()]), p, bak, kip, float(i) * 0.9 + rr.randf())
	# kapı önünde ayakkabı sırası (vakitte ve çıkışta)
	if faz != "gelis":
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 18:
			var sp: Vector2 = kapi - yon * 0.6 + yan * (float(i) * 0.32 - 2.9) + yon * rr.randf_range(-0.12, 0.12)
			var y0: float = TR3.at(sp.x, sp.y)
			var col: Color = [Color(0.08, 0.08, 0.08), Color(0.25, 0.15, 0.08), Color(0.12, 0.1, 0.09), Color(0.45, 0.3, 0.18)][rr.randi() % 4]
			for ay in [-0.05, 0.05]:
				var ap: Vector2 = sp + yan * ay
				VM.box(st, Vector3(ap.x, y0 + 0.04, ap.y), (Vector3(yon.x, 0.0, yon.y) * 0.27 + Vector3(yan.x, 0.0, yan.y) * 0.09).abs() + Vector3(0.0, 0.07, 0.0), col)
		_mesh(st, 40.0)


func _mesh(st: SurfaceTool, menzil: float) -> void:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.85
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = menzil
	_root.add_child(mi)


func _tezgah(p: Vector2, yon: Vector2, t: Array) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y0: float = TR3.at(p.x, p.y)
	var o: Vector3 = Vector3(p.x, y0, p.y)
	var yan3: Vector3 = Vector3(-yon.y, 0.0, yon.x)
	var y3: Vector3 = Vector3(yon.x, 0.0, yon.y)
	var renk: Color = t[1]
	VM.box(st, o + Vector3(0.0, 0.75, 0.0), (yan3 * 1.2 + y3 * 0.6).abs() + Vector3(0.0, 0.04, 0.0), Color(0.9, 0.9, 0.88))   # katlanır masa
	for sx in [-0.55, 0.55]:
		VM.box(st, o + yan3 * sx + Vector3(0.0, 0.37, 0.0), Vector3(0.04, 0.74, 0.04) + (y3 * 0.5).abs(), Color(0.3, 0.3, 0.32))
	for i in 5:
		var k: Vector3 = o + yan3 * (float(i) * 0.22 - 0.44) + Vector3(0.0, 0.84, 0.0)
		VM.box(st, k, Vector3(0.14, 0.14, 0.14), renk.lightened(0.15 * float(i % 3)))   # kavanoz / kutu / paket
	VM.box(st, o + y3 * 0.28 + Vector3(0.0, 1.05, 0.0), (yan3 * 1.1).abs() + Vector3(0.02, 0.24, 0.02), renk)   # tabela kartonu
	_mesh(st, 50.0)
	var lb: Label3D = Label3D.new()
	lb.text = String(t[0])
	lb.font = FONT
	lb.font_size = 26
	lb.pixel_size = 0.0045
	lb.outline_size = 0
	lb.modulate = Color(1, 1, 0.95)
	var lp: Vector3 = o + y3 * 0.26 + Vector3(0.0, 1.05, 0.0)
	lb.position = lp
	lb.rotation.y = atan2(-yon.x, -yon.y)
	lb.visibility_range_end = 30.0
	_root.add_child(lb)


func _kisi(ad: String, p: Vector2, bak: Vector2, kip: String, sd: float) -> void:
	var nd: Node3D = KR.yukle(ad)
	if nd == null:
		return
	_root.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	nd.position = Vector3(p.x, TR3.at(p.x, p.y), p.y)
	var b: Vector2 = bak.normalized() if bak.length() > 0.01 else Vector2(0, 1)
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])


# ---------- etkileşim ----------
func _yakin() -> String:
	if not ENABLED or _aktif == "" or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return ""
	var pm: Vector2 = w.main.player.position / PX
	if pm.distance_to(_tezgah_p) < 4.5:
		return "tezgah"
	if pm.distance_to(_kalab_p) < 5.0:
		return "kalabalik"
	return ""


func hud_prompt() -> Dictionary:
	match _yakin():
		"tezgah":
			return {"prompt": "Cami önünde seyyar tezgâhlar", "prompt_sub": "E: göz yum · kaldırımı aç · tutanak", "prompt_key": "E"}
		"kalabalik":
			return {"prompt": "Cuma çıkışı kalabalığı", "prompt_sub": "E: yardım et · park durumuna bak", "prompt_key": "E"}
	return {}


func key_e() -> bool:
	var y: String = _yakin()
	if y == "":
		return false
	var anah: String = "cuma_%d" % int(_cami.get("id", 0))
	var bugun: bool = int(Game.flags.get(anah, -1)) == Game.day
	var ops: Array = []
	if y == "tezgah":
		if not bugun:
			ops.append({"t": "Göz yum (Cuma)", "cb": _goz_yum.bind(anah)})
			ops.append({"t": "Kaldırımı açmalarını söyle", "cb": _uyar.bind(anah)})
			ops.append({"t": "Tutanak (izinsiz satış)", "cb": _tutanak.bind(anah)})
		else:
			ops.append({"t": "Tezgâhlara bak", "cb": _bak})
		w.main.menu.open("%s önünde üç katlanır masa: bal kavanozları, takke ve tespihler, üçü yüze çoraplar. Kaldırımın yarısı tezgâh." % String(_cami.get("n", "Cami")), ops)
	else:
		if int(Game.flags.get(anah + "_y", -1)) != Game.day:
			ops.append({"t": "Ayakkabısını arayan amcaya yardım et (5 dk)", "cb": _ayakkabi.bind(anah)})
		ops.append({"t": "Park durumuna bak", "cb": _park})
		w.main.menu.open("Cami önünde kalabalık; tanıdıklar el sıkışıyor, birileri ayakkabısını arıyor, köşede dörtlüler yanıyor.", ops)
	return true


func _goz_yum(anah: String) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(2)
	Game.esnaf += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(GOZ_YUM[_rng.randi() % GOZ_YUM.size()]))


func _uyar(anah: String) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(3)
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(UYAR[_rng.randi() % UYAR.size()]))


func _tutanak(anah: String) -> void:
	Game.flags[anah] = Game.day
	Game.advance_minutes(8)
	Game.stat("denetim")
	Game.stat("ceza")
	Game.amir += 2
	Game.esnaf -= 1
	Game.vicdan -= 1
	Game.stats_changed.emit()
	Game.toast.emit(TUTANAK)


func _bak() -> void:
	Game.advance_minutes(1)
	Game.toast.emit("Tezgâhlar bugün denetlendi; satıcılar sana \"Hayırlı Cumalar abi\" diyor, sesleri biraz temkinli.")


func _ayakkabi(anah: String) -> void:
	Game.flags[anah + "_y"] = Game.day
	Game.advance_minutes(5)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(AYAKKABI[_rng.randi() % AYAKKABI.size()]))


func _park() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(PARK)
