extends Node3D
# v283 Detay defteri §3 olay "balkondan düşen çamaşır" (D8b kaldırım/apartman detayı).
#  * Gündüz 09.00-18.00, yağmursuz günlerde, oyuncu dışarıdayken 2,5-5 dakikada bir (günde en çok 3): oyuncunun
#    12-40 m çevresindeki çamaşır ipli gerçek balkonlardan birinden (balkon_hayat3d kaydı BH.BALKON, ipli olanlar —
#    balkon hayatı ipli balkonları kullanmadığı için çakışmaz) bir çamaşır süzülerek kaldırıma düşer: savrularak,
#    dönerek ~3 s. Balkona teyze çıkar, el sallayıp seslenir (havada replik).
#  * Çamaşır türleri: çiçekli nevresim, amcanın atleti, tek çorap, okul gömleği, bebek tulumu, eşofman altı.
#  * E (çamaşırın yanında): yukarı seslen, teyze sepet sarkıtsın (Vicdan +1, 3 dk) / apartmana çıkıp kapıya teslim et
#    (Vicdan +2, 12 dk, teyzeden börek: enerji +4) / yerde kalsın, teyze insin. Kimse almazsa ~3 dakika sonra teyze
#    terlikle iner ve alır (yakındaysan bir laf da eder).
# Bağlantı: world3d.gd → ek_etkilesim. KAPATMA: ENABLED = false → balkonlardan çamaşır düşmez.

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const BH = preload("res://world3d/balkon_hayat3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const GUNDE: int = 3
const TEYZE: Array = ["yaya_teyze_1", "yaya_teyze_2", "yaya_teyze_3", "teyze"]
# [ad, renk, ikinci renk (desen), boyut (en, boy), teyzenin sesi]
const TUR: Array = [
	["çiçekli nevresim", Color(0.95, 0.7, 0.78), Color(0.85, 0.25, 0.35), Vector2(1.5, 1.1), "Eyvah! Nevresimim! Takımın tek parçası o!"],
	["amcanın atleti", Color(0.96, 0.96, 0.94), Color(0.9, 0.9, 0.88), Vector2(0.5, 0.7), "Rıfat Beyin atleti! Ayıp oldu, ayıp!"],
	["tek çorap", Color(0.35, 0.35, 0.38), Color(0.2, 0.2, 0.22), Vector2(0.12, 0.32), "Çorabın teki! Hep teki gidiyor zaten!"],
	["okul gömleği", Color(0.7, 0.82, 0.95), Color(0.95, 0.95, 0.97), Vector2(0.6, 0.72), "Çocuğun gömleği! Yarın okul var!"],
	["bebek tulumu", Color(0.98, 0.88, 0.35), Color(0.95, 0.95, 0.9), Vector2(0.35, 0.5), "Torunumun tulumu! Daha yeni yıkadım!"],
	["eşofman altı", Color(0.15, 0.2, 0.45), Color(0.9, 0.9, 0.9), Vector2(0.4, 1.0), "Eşofmanım! Pazar pazarı ona giyiyorum!"],
]
const SESLEN: Array = [
	"\"Teyze, %s düştü!\" diye seslendin. Teyze bir dakikada ipli sepeti sarkıttı; sen çamaşırı sepete koydun, sepet yukarı çıktı. Teyze: \"Sağ ol yavrum! Annene selam söyle!\" Annenle tanışmıyor ama yine de söyleyeceksin. (Vicdan +1)",
	"Yukarı seslendin, teyze sepeti indirdi. %s sepete sığmadı; yarısı içeride yarısı dışarıda, bayrak gibi dalgalanarak yukarı çıktı. Balkondan alkış geldi. (Vicdan +1)",
]
const TESLIM: String = "%s katlayıp apartmana girdin, merdivenleri çıktın, zile bastın. Teyze kapıyı açar açmaz seni içeri çekti: \"Gel bir börek ye, sıcak!\" Börek sıcaktı, çay demliydi, konu kirli çamaşırdan komşunun gelinine geldi. Çıkarken bir poşet daha börek verdi. (Vicdan +2, enerji +4)"
const BIRAK: String = "\"Teyze, ben dokunmayayım, sen al!\" dedin. Teyze: \"Geliyorum, geliyorum! Kimse basmasın!\" Kaldırımdan geçen biri çamaşırın etrafından dolaşıyor; kimse basmıyor, kimse de almıyor."
const INDI: String = "Teyze terlikle aşağı indi, çamaşırını (%s) yerden alıp silkeledi; sana bakarak söylendi: \"Bir zabıta vardı orada, o da seyretti...\""

var w = null
var _root: Node3D = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _bekle: float = 90.0
var _gun: int = -1
var _sayi: int = 0
var _an: float = 0.0
var _durum: String = ""                      # "", "dusuyor", "yerde", "kapanis"
var _t: float = 0.0
var _tur: Array = []
var _bez: MeshInstance3D = null
var _p0: Vector3 = Vector3.ZERO
var _p1: Vector3 = Vector3.ZERO
var _yer: Vector2 = Vector2.ZERO
var _teyze: Dictionary = {}
var _lbl: Label3D = null
var _satir: Array = []
var _birakti: bool = false


func setup(world) -> void:
	w = world
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _yagmur() -> bool:
	return w.main.get("weather") != null and bool(w.main.weather.raining)


func _process(delta: float) -> void:
	if w == null or w.main == null or Game.paused:
		return
	_an += delta
	if not _teyze.is_empty():
		KR.poz(_teyze, "selam" if _durum != "kapanis" else "dur", _an, 1.3)
	if _lbl != null and is_instance_valid(_lbl) and not _satir.is_empty():
		var tx: String = String(_satir[int(_an / 3.0) % _satir.size()])
		if _lbl.text != tx:
			_lbl.text = tx
	if _durum != "":
		_adim(delta)
		return
	_bekle -= delta
	if _bekle > 0.0:
		return
	_bekle = _rng.randf_range(150.0, 300.0)
	if _gun != Game.day:
		_gun = Game.day
		_sayi = 0
	var h: float = Game.hour()
	if _sayi >= GUNDE or h < 9.0 or h >= 18.0 or _yagmur() or _icerde():
		return
	if _baslat():
		_sayi += 1


func _baslat() -> bool:
	var pm: Vector2 = w.main.player.position / PX
	var aday: Array = []
	for ty in range(int(floor((pm.y - 40.0) / 6.0)), int(floor((pm.y + 40.0) / 6.0)) + 1):
		for tx in range(int(floor((pm.x - 40.0) / 6.0)), int(floor((pm.x + 40.0) / 6.0)) + 1):
			var k: Vector2i = Vector2i(tx, ty)
			if not BH.BALKON.has(k):
				continue
			for e in (BH.BALKON[k] as Dictionary).values():
				var a: Array = e
				if String(a[5]) != String(Game.region) or not bool(a[6]):
					continue
				if float(a[2]) < 2.5 or float(a[2]) > 16.0:
					continue
				var dd: float = (a[0] as Vector2).distance_to(pm)
				if dd < 12.0 or dd > 40.0:
					continue
				aday.append(a)
	if aday.is_empty():
		return false
	for _i in range(mini(8, aday.size())):
		var a: Array = aday[_rng.randi() % aday.size()]
		var di: Vector2 = BH.DIS[int(a[1])]
		var c: Vector2 = a[0]
		var yer: Vector2 = c + di * _rng.randf_range(2.0, 2.8) + Vector2(di.y, -di.x) * _rng.randf_range(-0.8, 0.8)
		if not Game.is_land(yer * PX) or Game.tile_type(yer * PX) == 5:
			continue
		_kur(a, di, yer)
		return true
	return false


func _kur(a: Array, di: Vector2, yer: Vector2) -> void:
	_root = Node3D.new()
	_root.name = "CamasirDus"
	add_child(_root)
	var c: Vector2 = a[0]
	var yb: float = float(a[4]) + float(a[2]) + 0.15
	_tur = TUR[_rng.randi() % TUR.size()]
	_yer = yer
	_birakti = false
	# çamaşır: iki katmanlı ince kutu (zemin rengi + desen şeridi)
	var boy: Vector2 = _tur[3]
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(boy.x, 0.02, boy.y)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = _tur[1]
	mat.roughness = 0.95
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bm.material = mat
	_bez = MeshInstance3D.new()
	_bez.mesh = bm
	_bez.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_bez.visibility_range_end = 70.0
	var desen: MeshInstance3D = MeshInstance3D.new()
	var dm: BoxMesh = BoxMesh.new()
	dm.size = Vector3(boy.x * 0.9, 0.022, boy.y * 0.18)
	var dmat: StandardMaterial3D = StandardMaterial3D.new()
	dmat.albedo_color = _tur[2]
	dm.material = dmat
	desen.mesh = dm
	desen.position = Vector3(0.0, 0.0, boy.y * 0.2)
	_bez.add_child(desen)
	_root.add_child(_bez)
	_p0 = Vector3(c.x + di.x * 0.9, yb + 1.3, c.y + di.y * 0.9)
	_p1 = Vector3(yer.x, TR3.at(yer.x, yer.y) + 0.025, yer.y)
	_bez.position = _p0
	# teyze balkonda
	var nd: Node3D = KR.yukle(String(TEYZE[_rng.randi() % TEYZE.size()]))
	if nd != null:
		_root.add_child(nd)
		var d: Dictionary = KR.hazirla(nd)
		if d.get("sk") == null:
			nd.queue_free()
		else:
			var pp: Vector2 = c + di * 0.5
			nd.position = Vector3(pp.x, yb, pp.y)
			nd.rotation.y = atan2(-di.x, -di.y)
			_teyze = d
	_lbl = Label3D.new()
	_lbl.font = FONT
	_lbl.font_size = 40
	_lbl.pixel_size = 0.0065
	_lbl.outline_size = 10
	_lbl.modulate = Color(1.0, 0.96, 0.85)
	_lbl.outline_modulate = Color(0.1, 0.05, 0.05, 0.9)
	_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_lbl.width = 460.0
	_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl.visibility_range_end = 50.0
	var lp: Vector2 = c + di * 0.6
	_lbl.position = Vector3(lp.x, yb + 2.3, lp.y)
	_root.add_child(_lbl)
	_satir = [String(_tur[4]), "Oğlum! Kızım! Aşağıdakiler! Bir bakın!"]
	_durum = "dusuyor"
	_t = 0.0
	var pm: Vector2 = w.main.player.position / PX
	if pm.distance_to(yer) < 28.0:
		Game.toast.emit("Yukarıdan bir şey süzülerek düştü: %s. Balkondan bir teyze sarkmış, sesleniyor." % String(_tur[0]))


func _adim(delta: float) -> void:
	_t += delta
	var pm: Vector2 = w.main.player.position / PX
	if pm.distance_to(_yer) > 80.0 or _icerde():
		_temizle()
		return
	match _durum:
		"dusuyor":
			var sure: float = 3.2
			var k: float = clampf(_t / sure, 0.0, 1.0)
			var yatay: float = k * k * (3.0 - 2.0 * k)
			var p: Vector3 = _p0.lerp(_p1, yatay)
			p.y = lerpf(_p0.y, _p1.y, k * k * 0.6 + k * 0.4)
			var savr: float = sin(_t * 3.1) * 0.55 * (1.0 - k)
			p += Vector3(savr, 0.0, cos(_t * 2.3) * 0.3 * (1.0 - k))
			if is_instance_valid(_bez):
				_bez.position = p
				_bez.rotation = Vector3(sin(_t * 2.7) * 0.9 * (1.0 - k), _t * 1.4, cos(_t * 2.1) * 0.7 * (1.0 - k))
			if k >= 1.0:
				_durum = "yerde"
				_t = 0.0
				if is_instance_valid(_bez):
					_bez.position = _p1
					_bez.rotation = Vector3(0.0, _bez.rotation.y, 0.0)
		"yerde":
			var sinir: float = 40.0 if _birakti else 180.0
			if _t > sinir:
				if pm.distance_to(_yer) < 20.0 and not _birakti:
					Game.toast.emit(INDI % String(_tur[0]))
				_kapat("Tamam, aldım! Herkese teşekkürler!")
		"kapanis":
			if _t > 6.0:
				_temizle()


func _kapat(soz: String) -> void:
	if _bez != null and is_instance_valid(_bez):
		_bez.queue_free()
	_bez = null
	_satir = [soz]
	_durum = "kapanis"
	_t = 0.0


func _temizle() -> void:
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_bez = null
	_teyze = {}
	_lbl = null
	_satir = []
	_durum = ""


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or _durum != "yerde" or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	return (w.main.player.position / PX).distance_to(_yer) < 3.0


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Balkondan düşen çamaşır: %s" % String(_tur[0]), "prompt_sub": "E: seslen · yukarı götür · teyze insin", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var ops: Array = [
		{"t": "Yukarı seslen, sepet sarkıtsın", "cb": _seslen},
		{"t": "Apartmana çıkıp kapıya teslim et (12 dk)", "cb": _teslim},
	]
	if not _birakti:
		ops.append({"t": "Dokunma, teyze insin", "cb": _birak})
	w.main.menu.open("Kaldırımda %s yatıyor. Yukarıdaki balkondan bir teyze sarkmış, el kol işaretleri yapıyor." % String(_tur[0]), ops)
	return true


func _seslen() -> void:
	Game.advance_minutes(3)
	Game.vicdan += 1
	Game.stats_changed.emit()
	var ad: String = String(_tur[0])
	var i: int = _rng.randi() % SESLEN.size()
	if i == 1:
		ad = ad.substr(0, 1).to_upper() + ad.substr(1)
	Game.toast.emit(String(SESLEN[i]) % ad)
	_kapat("Sağ ol yavrum! Allah ne muradın varsa versin!")


func _teslim() -> void:
	Game.advance_minutes(12)
	Game.vicdan += 2
	Game.energy = mini(100, Game.energy + 4)
	Game.stats_changed.emit()
	var ad: String = String(_tur[0])
	Game.toast.emit(TESLIM % (ad.substr(0, 1).to_upper() + ad.substr(1)))
	_kapat("Böreği poşete koydum, unutma!")


func _birak() -> void:
	_birakti = true
	_t = 0.0
	_satir = ["Geliyorum, geliyorum! Kimse basmasın!"]
	Game.toast.emit(BIRAK)
