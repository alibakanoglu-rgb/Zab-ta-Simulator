extends Node3D
# v196 D7b: Kayıp kedi Pamuk + gece kedi kavgası (kedi_hayat3d.gd'nin devamı, ayrı dosya).
# - Pamuk (beyaz kedi, bir gözü mavi) her 3 günlük dönemde bir kez kaybolur; muhtarlık ilan panosunda ve afişlerde
#   aranıyor. Saklandığı yer döneme göre seçilen bir mahalle dükkânının önü (esnaf/market/yemek/kahve).
# - İpucu: muhtara (dukkan_ici3d "İhbar var mı?" menüsü) "Pamuk'u gören oldu mu?" → yaklaşık yeri (60 m sapmalı)
#   haritana işaretler. 30 m'ye girince Pamuk görünür, 25 m içinde ara ara miyavlar (sesle bulunur).
# - E → "Pamuk'u buldun": sahibine haber verilir (Vicdan +2, +5 enerji), o dönem bir daha kaybolmaz.
# - Gece 23.00-04.00 arası, dışarıdayken ve yakında kedi köşesi varken gecede bir kez kedi kavgası (ses + laf).
# v279 D7c (KUCAK): E artık Pamuk'u kucağına alır; anında teslim yerine sahibi Gülten Hanım'ın apartmanı haritada hedef
#  olur (60-170 m ötede bir mahalle dükkânının yanı). Pamuk yürürken kucağında mırlar, arada kıpırdar; araçtayken ön
#  koltukta (görünmez). 40 m'ye girince Gülten Hanım terlikle kapının önünde bekler; yanında E → teslim (ödüller aynı).
#  Kucaktayken 2 oyun saatinden uzun oyalanırsan Pamuk kollarından süzülüp eski yerine döner (yine bulunabilir).
#  KAPATMA (yalnız kucak): KUCAK = false → eski anında teslim.
# KAPATMA: ENABLED = false → Pamuk kaybolmaz, gece kavgası olmaz (muhtar menüsündeki seçenek de çıkmaz).

const ENABLED: bool = true
const PX: float = 8.0
const FLIFE = preload("res://world/furniture_life.gd")
const DONEM: int = 3
const GOR_M: float = 30.0
const SES_M: float = 25.0
const KUCAK: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const KUCAK_DK: int = 120                    # oyun dakikası (1 sn = 1 dk → ~2 gerçek dakika)
const KUCAK_SOZ: Array = [
	"Pamuk kucağında mırlıyor; üniformanın düğmesiyle oynuyor.",
	"Pamuk kafasını koltuk altına gömdü. Karşıdan gelen teyze: \"Aaa, zabıtanın kedisi mi var?\"",
	"Pamuk bir an kıpırdandı, güvercin gördü. Sıkı tuttun; güvercin kurtuldu.",
	"Bakkal kapıdan seslendi: \"Pamuk'u buldun ha! Gülten Hanım'ın sevinçten bayılmasın.\"",
]

var w = null                                 # world3d
var _kedi: MeshInstance3D = null
var _yer_key: String = ""
var _yer: Vector2 = Vector2(-1.0, -1.0)      # metre (dünya düzlemi)
var _ad_mekan: String = ""
var _ses_t: float = 4.0
var _kavga_t: float = 60.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _kucak: bool = false                     # v279 Pamuk oyuncunun kucağında
var _kucak_bas: int = 0                      # oyun dakikası
var _ev: Vector2 = Vector2(-1.0, -1.0)       # sahibinin kapısı (m)
var _ev_ad: String = ""
var _sahip: Node3D = null
var _sahip_d: Dictionary = {}
var _an: float = 0.0
var _soz_t: float = 25.0


func setup(w3d) -> void:
	w = w3d
	if not ENABLED:
		set_process(false)


func _donem() -> int:
	return int(floor(float(Game.day) / float(DONEM)))


func kayip() -> bool:
	return ENABLED and not Game.flags.has("pamuk_bulundu_%d" % _donem())


# Saklanma yeri: dönem + bölgeye göre bir dükkânın önü (bölge ya da dönem değişince yeniden seçilir).
func _yer_sec() -> void:
	var key: String = "%s|%d|%d" % [Game.region, _donem(), Game.venues.size()]
	if key == _yer_key:
		return
	_yer_key = key
	_yer = Vector2(-1.0, -1.0)
	_ad_mekan = ""
	var aday: Array = []
	for v in Game.venues:
		var c: String = String(v.get("c", ""))
		if c == "esnaf" or c == "market" or c == "yemek" or c == "kahve":
			aday.append(v)
	if aday.is_empty():
		return
	_rng.seed = _donem() * 7919 + String(Game.region).hash()
	var v2: Dictionary = aday[_rng.randi() % aday.size()]
	var p: Vector2 = Game.venue_pos(v2) / PX
	for o in [Vector2(1.6, 1.2), Vector2(-1.6, 1.2), Vector2(1.6, -1.2), Vector2(-1.6, -1.2), Vector2.ZERO]:
		var q: Vector2 = p + (o as Vector2)
		if _yurunur(q):
			_yer = q
			break
	_ad_mekan = String(v2.get("n", ""))


func _yurunur(pm: Vector2) -> bool:
	var k: int = Game.tile_type(pm * PX)
	return k == 1 or k == 2 or k == 5 or k == 7 or k == 8


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _process(delta: float) -> void:
	if w == null or w.main == null or Game.paused:
		return
	var me: Vector2 = w.main.player.position / PX
	var dis: bool = not _icerde()
	_kavga(delta, me, dis)
	if _kucak:
		_kucak_adim(delta, me, dis)
		return
	if not kayip():
		_gizle()
		return
	_yer_sec()
	if _yer.x < 0.0 or not dis:
		_gizle()
		return
	var d: float = me.distance_to(_yer)
	if d > GOR_M:
		_gizle()
		return
	if _kedi == null:
		_kur()
	if _kedi == null:
		return
	_kedi.visible = true
	var y: float = float(w.kedi_hayat._zemin(_yer)) if w.kedi_hayat != null else 0.15
	_kedi.position = Vector3(_yer.x, y, _yer.y)
	var dv: Vector2 = me - _yer
	if dv.length() > 0.3:
		_kedi.rotation.y = atan2(-dv.x, -dv.y)
	_ses_t -= delta
	if _ses_t <= 0.0 and d < SES_M:
		_ses_t = _rng.randf_range(5.0, 9.0)
		Sfx.play("miyav", lerpf(-4.0, -20.0, d / SES_M), _rng.randf_range(1.15, 1.3))


func _kur() -> void:
	if w.kedi_hayat == null or not w.kedi_hayat.has_method("_kedi_mesh"):
		return
	_kedi = MeshInstance3D.new()
	_kedi.mesh = w.kedi_hayat._kedi_mesh(Color(0.97, 0.97, 0.95), Color(0.99, 0.85, 0.85), true)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.85
	_kedi.material_override = m
	_kedi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_kedi)
	# mavi göz: başın önünde tek küçük parıltı
	var goz: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3(0.025, 0.02, 0.01)
	goz.mesh = bm
	var gm: StandardMaterial3D = StandardMaterial3D.new()
	gm.albedo_color = Color(0.2, 0.55, 1.0)
	gm.emission_enabled = true
	gm.emission = Color(0.2, 0.5, 1.0)
	gm.emission_energy_multiplier = 0.6
	goz.material_override = gm
	goz.position = Vector3(0.035, 0.39, -0.138)
	_kedi.add_child(goz)


func _gizle() -> void:
	if _kedi != null:
		_kedi.visible = false


# Gece kavgası: gecede bir, yakında kedi köşesi varsa.
func _kavga(delta: float, me: Vector2, dis: bool) -> void:
	_kavga_t -= delta
	if _kavga_t > 0.0:
		return
	_kavga_t = _rng.randf_range(90.0, 200.0)
	var h: float = Game.hour()
	if not dis or not (h >= 23.0 or h < 4.0) or bool(w.main.car.driving):
		return
	var k: String = "kedi_kavga_%d" % (Game.day if h >= 23.0 else Game.day - 1)
	if Game.flags.has(k):
		return
	var yakin: bool = false
	for e in FLIFE.animals:
		var ea: Array = e
		if not bool(ea[1]) and ((ea[0] as Vector2) / PX).distance_to(me) < 40.0:
			yakin = true
			break
	if not yakin:
		return
	Game.flags[k] = true
	Sfx.play("miyav", -3.0, 0.62)
	get_tree().create_timer(0.7).timeout.connect(func() -> void: Sfx.play("miyav", -2.0, 0.55))
	get_tree().create_timer(1.6).timeout.connect(func() -> void: Sfx.play("miyav", -6.0, 0.7))
	var l: Array = ["Karanlıkta iki kedi kavga ediyor: \"Mrrraaaaoww!\" Bir balkondan \"Kışt!\" diye bağırdılar. Sonra sessizlik, sonra yine \"Mraaav\".",
		"Konteynerin arkasından kedi kavgası: tıslama, kısa bir koşuşturma, devrilen bir karton. Kazanan sarman, konteynerin üstüne kuruldu.",
		"Gecenin sessizliğini iki kedinin düellosu bozdu. Üçüncü kattan biri ışığı yaktı, baktı, söndürdü. Mahalle uyumaya devam etti."]
	Game.toast.emit(String(l[_rng.randi() % l.size()]))


# --- muhtar ipucu (dukkan_ici3d) ---
func ipucu() -> String:
	if not kayip():
		return "Muhtar: \"Pamuk mu? Bulundu bulundu, sahibi pasta getirdi. Bir dahaki kaçışına kadar.\""
	_yer_sec()
	if _yer.x < 0.0 or w == null or w.main == null or w.main.get("phone") == null:
		return "Muhtar: \"Pamuk'u gören olmadı. Akşam mama poşetini hışırdatırız, belki gelir.\""
	var sap: Vector2 = Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(20.0, 60.0)
	var hp: Vector2 = _yer + sap
	w.main.phone.waypoint = hp * PX
	w.main.phone.waypoint_name = "Pamuk en son burada görüldü"
	return "Muhtar defteri karıştırdı: \"Pamuk'u dün %s civarında görmüşler. Beyaz, bir gözü mavi; adını söyleyince gelmez, miyavlarsa oradadır.\" Haritana yaklaşık yerini işaretledin." % _ad_mekan


# --- HUD / E (main zincirinden) ---
# ---------- v279 kucakta taşıma ----------
func _dakika() -> int:
	return Game.abs_minute()


func _ev_sec() -> void:
	var aday: Array = []
	for v in Game.venues:
		var c: String = String(v.get("c", ""))
		if c != "esnaf" and c != "market" and c != "kahve" and c != "yemek":
			continue
		var p: Vector2 = Game.venue_pos(v) / PX
		var d: float = p.distance_to(_yer)
		if d < 60.0 or d > 170.0:
			continue
		aday.append(v)
	_ev = Vector2(-1.0, -1.0)
	if aday.is_empty():
		return
	var v2: Dictionary = aday[_rng.randi() % aday.size()]
	var p2: Vector2 = Game.venue_pos(v2) / PX
	for o in [Vector2(2.4, 0.0), Vector2(-2.4, 0.0), Vector2(0.0, 2.4), Vector2(0.0, -2.4), Vector2.ZERO]:
		var q: Vector2 = p2 + (o as Vector2)
		if _yurunur(q):
			_ev = q
			break
	_ev_ad = String(v2.get("n", ""))


func _kucak_al() -> void:
	_ev_sec()
	if _ev.x < 0.0:
		_teslim(true)                        # yakında uygun ev yok: eski usul anında teslim
		return
	_kucak = true
	_kucak_bas = _dakika()
	_soz_t = 25.0
	Sfx.play("miyav", -6.0, 1.25)
	w.main.phone.waypoint = _ev * PX
	w.main.phone.waypoint_name = "Gülten Hanım (Pamuk'un evi)"
	Game.toast.emit("Pamuk'u kucağına aldın; önce bir tısladı, sonra mırlamaya başladı. İlandaki numarayı aradın: Gülten Hanım \"%s'nin yanındaki apartman, hemen getir evladım!\" dedi. Haritana işaretledin." % _ev_ad)


func _kucak_birak(kacti: bool) -> void:
	_kucak = false
	if _sahip != null and is_instance_valid(_sahip):
		_sahip.queue_free()
	_sahip = null
	_sahip_d = {}
	if w.main.phone.waypoint != null and String(w.main.phone.waypoint_name).begins_with("Gülten Hanım"):
		w.main.phone.waypoint = null
		w.main.phone.waypoint_name = ""
	if kacti:
		_gizle()
		Sfx.play("miyav", -8.0, 1.0)
		Game.toast.emit("Pamuk kollarından süzülüp bir duvarın üstünden atladı. Galiba eski köşesine döndü; Gülten Hanım'ı da bekletmemek lazımdı.")


func _kucak_adim(delta: float, me: Vector2, dis: bool) -> void:
	_an += delta
	if _dakika() - _kucak_bas > KUCAK_DK:
		_kucak_birak(true)
		return
	if _kedi == null:
		_kur()
	if _kedi != null:
		var pr: Node3D = w.player_root
		var gor: bool = dis and pr != null and not bool(w.main.car.driving)
		_kedi.visible = gor
		if gor:
			# göğüs hizası, biraz önde; kedi yana bakar, hafif nefes/kıpırtı
			var b: Basis = pr.global_transform.basis.orthonormalized()
			_kedi.global_position = pr.global_position + b * Vector3(0.05, 1.02 + sin(_an * 2.2) * 0.008, -0.3)
			_kedi.rotation = Vector3(0.0, pr.global_rotation.y + PI * 0.5 + sin(_an * 0.7) * 0.15, 0.0)
	_soz_t -= delta
	if _soz_t <= 0.0:
		_soz_t = _rng.randf_range(30.0, 50.0)
		if dis:
			Sfx.play("miyav", -14.0, 1.3)
			Game.toast.emit(String(KUCAK_SOZ[_rng.randi() % KUCAK_SOZ.size()]))
	# sahibi kapının önünde bekler
	var d: float = me.distance_to(_ev)
	if d < 40.0 and dis:
		if _sahip == null:
			var nd: Node3D = KR.yukle("teyze")
			if nd != null:
				add_child(nd)
				var sd: Dictionary = KR.hazirla(nd)
				if sd.get("sk") == null:
					nd.queue_free()
				else:
					_sahip = nd
					_sahip_d = sd
					nd.position = Vector3(_ev.x, TR3.at(_ev.x, _ev.y), _ev.y)
		if _sahip != null and is_instance_valid(_sahip):
			_sahip.visible = true
			var dv: Vector2 = me - _ev
			if dv.length() > 0.3:
				_sahip.rotation.y = atan2(-dv.x, -dv.y)
			KR.poz(_sahip_d, "konus" if d < 8.0 else "dur", _an, 0.7)
	elif _sahip != null and is_instance_valid(_sahip):
		_sahip.visible = false


func _teslim(anlik: bool) -> void:
	Game.flags["pamuk_bulundu_%d" % _donem()] = true
	Game.vicdan += 2
	Game.energy = mini(100, Game.energy + 5)
	Game.advance_minutes(12 if anlik else 3)
	Game.stats_changed.emit()
	Sfx.play("miyav", -4.0, 1.2)
	if not anlik:
		_kucak_birak(false)
	_gizle()
	if anlik:
		Game.toast.emit("Pamuk'u kucağına aldın; mırlamaya başladı. İlandaki numarayı aradın: sahibi Gülten Hanım terlikle koşarak geldi, \"Kuzum benim!\" dedi, sana da bir kutu lokum tutuşturdu. (Vicdan +2, +5 enerji)")
	else:
		Game.toast.emit("Gülten Hanım Pamuk'u kollarından aldı: \"Kuzum benim, nerelerdeydin!\" Pamuk sana dönüp bir kez miyavladı; teşekkür sayılır. Gülten Hanım içeriden bir kutu lokum getirdi: \"Evladım, sen olmasan...\" (Vicdan +2, +5 enerji)")


func _yakin(me: Vector2) -> bool:
	return kayip() and _kedi != null and _kedi.visible and me.distance_to(_yer) < 1.7


func hud_prompt() -> Dictionary:
	if not ENABLED or w == null or w.main == null or _icerde():
		return {}
	if _kucak:
		if (w.main.player.position / PX).distance_to(_ev) < 3.0:
			return {"prompt": "Gülten Hanım kapıda bekliyor", "prompt_sub": "E: Pamuk'u teslim et", "prompt_key": "E"}
		return {}
	if _yakin(w.main.player.position / PX):
		return {"prompt": "Beyaz kedi (bir gözü mavi)", "prompt_sub": "E: Pamuk bu! Kucağına al" if KUCAK else "E: Pamuk bu! Sahibine haber ver", "prompt_key": "E"}
	return {}


func key_e() -> bool:
	if not ENABLED or w == null or w.main == null or _icerde():
		return false
	if _kucak:
		if (w.main.player.position / PX).distance_to(_ev) < 3.0 and not bool(w.main.car.driving):
			_teslim(false)
			return true
		return false
	if not _yakin(w.main.player.position / PX):
		return false
	if KUCAK:
		_kucak_al()
		return true
	Game.flags["pamuk_bulundu_%d" % _donem()] = true
	Game.vicdan += 2
	Game.energy = mini(100, Game.energy + 5)
	Game.advance_minutes(12)
	Game.stats_changed.emit()
	Sfx.play("miyav", -4.0, 1.2)
	_gizle()
	Game.toast.emit("Pamuk'u kucağına aldın; mırlamaya başladı. İlandaki numarayı aradın: sahibi Gülten Hanım terlikle koşarak geldi, \"Kuzum benim!\" dedi, sana da bir kutu lokum tutuşturdu. (Vicdan +2, +5 enerji)")
	return true
