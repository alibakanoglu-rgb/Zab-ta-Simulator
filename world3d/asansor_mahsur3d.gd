extends Node3D
# v259 D-OLAY2 (elektrik kesintisi devamı): asansörde mahsur kalan komşular.
#  * Kesinti alanında, oyuncunun 45 m yakınındaki 4+ katlı bir apartmanda (apartman_kapi3d kaydı) asansör katlar arasında
#    kalmış: kapının üstünde titreyen "İMDAAAT! ASANSÖRDE KALDIK!" bağırışı, kapının önünde telaşlı kapıcı Remzi Efendi.
#    Her kesintide en çok bir apartman (kurtarılınca o kesintide yenisi çıkmaz).
#  * Oyuncu 25 m'ye girince bir kez duyuru; kapının önünde E: acil anahtarıyla asansör kapısını aç (8 dk, Vicdan +2, Amir +1),
#    içeridekilere moral ver (iki komşu asansörde tanışıyor/kavga ediyor), Remzi Efendi'ye sor.
#  * Kurtarılmadan elektrik gelirse asansör kendiliğinden kata iner (yakındaysan tek satır).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const EK = preload("res://world3d/elektrik_kesinti3d.gd")
const AK = preload("res://world3d/apartman_kapi3d.gd")
const KR = preload("res://world3d/karakter3d.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const BAGIRIS: Array = ["İMDAAAT!\nASANSÖRDE KALDIK!", "KİMSE YOK MU?\nASANSÖR!", "REMZİ EFENDİİİ!", "3. İLE 4. KAT ARASI!\nYARDIM!"]
const MORAL: Array = [
	"İçeriden: \"Zabıta mı? Çok şükür! Ama bir şey soracağım: asansörde kalmak da yasak mı, yoksa sadece bize mi oluyor?\"",
	"İçeriden iki ses: \"Yedi yıldır karşı komşuyuz, ilk kez konuşuyoruz.\" — \"Sizin köpek mi her sabah havlıyor?\" — \"Bizim değil, sizin üst katın.\" Elektrik gelmese de olur gibi.",
	"İçeriden: \"Telefonun feneriyle idare ediyoruz. Teyze çantasından leblebi çıkardı, bir de kolonya. Bu asansörde bir hafta yaşarız.\"",
	"İçeriden: \"Çocuk 'macera' diye seviniyor, baba 'aidatı ödemeyeceğim' diye yemin ediyor, ben de sizi dinliyorum. Konuşun biraz, karanlık sıkıyor.\"",
	"İçeriden: \"Yönetici de burada! Asansör bakımı 'gelecek ay' diyordu, şimdi 'bu ay' diyor. Kesinti iyi geldi aslında.\"",
]
const REMZI: Array = [
	"Remzi Efendi: \"Anahtar bende ama kapıyı tek başıma açamam, yönetmelik 'iki kişi' diyor. Ya da yönetmelik demiyor, ben korkuyorum.\"",
	"Remzi Efendi: \"Asansör firmasını aradım; 'sırada on dört apartman var' dediler. Mahallenin yarısı asansörde.\"",
	"Remzi Efendi: \"Beşinci kattaki Nuri Bey içerde. Klostrofobi değil ama sabırsız; on dakikadır kapıyı yumrukluyor.\"",
]
const KURTAR: String = "Remzi Efendi'yle bodruma indiniz, ana şalteri indirdiniz, acil anahtarıyla 3. kattaki asansör kapısını araladınız. Kabin yarım metre aşağıda kalmış; içeriden önce bir file portakal, sonra bir teyze, sonra yönetici çıktı. Teyze yanağını sıktı: \"Allah razı olsun evladım, zabıtanın böylesi.\" Yönetici: \"Bu ayki aidatlar...\" Kimse dinlemedi. (Vicdan +2, Amir +1)"
const KENDI: String = "Elektrik geldi; asansör homurdanarak bir alt kata indi, kapı açıldı. Uzaktan bir ses: \"Kimse kurtarmadı ama olsun, tanıştık!\""

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _t: float = 0.0
var _an: float = 0.0
var _hedef: Dictionary = {}                 # {p, dis, s, n, y, id}
var _kok: Node3D = null
var _soz: Label3D = null
var _kd: Dictionary = {}
var _bitti: bool = false                   # bu kesintide iş kapandı (kurtarıldı ya da denendi)
var _duyuru: bool = false
var _bag_t: float = 0.0


func setup(world) -> void:
	w = world
	_rng.seed = 5903
	if not ENABLED:
		set_process(false)


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	if not _kd.is_empty():
		KR.poz(_kd, "dur", _an * 1.8, 1.3)            # telaşlı: daha hızlı nefes/bakınma
	if _soz != null:
		_bag_t -= delta
		if _bag_t <= 0.0:
			_bag_t = _rng.randf_range(2.2, 4.0)
			_soz.text = String(BAGIRIS[_rng.randi() % BAGIRIS.size()])
		_soz.modulate.a = 0.55 + 0.45 * absf(sin(_an * 3.0))
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if not EK.AKTIF:
		if not _hedef.is_empty() and not _bitti and w.main.player != null:
			var pm0: Vector2 = w.main.player.position / PX
			if (_hedef["p"] as Vector2).distance_to(pm0) < 60.0:
				Game.toast.emit(KENDI)
		_temizle()
		_bitti = false
		_duyuru = false
		return
	if _bitti or _icerde() or bool(w.main.car.driving):
		return
	var pm: Vector2 = w.main.player.position / PX
	if _hedef.is_empty():
		if not EK.karanlik(pm):
			return
		var k: Dictionary = AK.yakin_kapi(pm, 45.0)
		if k.is_empty() or int(k["n"]) < 3 or not EK.karanlik(k["p"] as Vector2):
			return
		_hedef = k
		_kur()
		return
	if not _duyuru and (_hedef["p"] as Vector2).distance_to(pm) < 25.0:
		_duyuru = true
		Game.toast.emit("Karanlık apartmandan boğuk bir bağırış: \"Asansörde kaldıııık!\" Kapının önünde kapıcı ellerini ovuşturuyor.")
	if (_hedef["p"] as Vector2).distance_to(pm) > 90.0:
		_temizle()                             # uzaklaştı: başka apartman seçilebilir


func _kur() -> void:
	_temizle_dugum()
	var p: Vector2 = _hedef["p"]
	var dis: Vector2 = _hedef["dis"]
	var boy: Vector2 = AK.BOY[int(_hedef["s"])]
	var y0: float = float(_hedef["y"])
	_kok = Node3D.new()
	add_child(_kok)
	_soz = Label3D.new()
	_soz.font = FONT
	_soz.font_size = 44
	_soz.pixel_size = 0.0045
	_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_soz.outline_size = 12
	_soz.modulate = Color(1.0, 0.55, 0.45)
	_soz.text = String(BAGIRIS[0])
	_soz.position = Vector3(p.x + dis.x * 0.4, y0 + 3.4, p.y + dis.y * 0.4)
	_kok.add_child(_soz)
	var nd: Node3D = KR.yukle("kapici")
	if nd == null:
		return
	_kok.add_child(nd)
	var d: Dictionary = KR.hazirla(nd)
	if d.get("sk") == null:
		nd.queue_free()
		return
	var q: Vector2 = p + dis * 1.2 + boy * 0.8
	nd.position = Vector3(q.x, TR3.at(q.x, q.y) + 0.15, q.y)
	var yon: Vector2 = -dis
	nd.rotation.y = atan2(-yon.x, -yon.y)
	_kd = d


func _temizle_dugum() -> void:
	_kd = {}
	_soz = null
	if _kok != null:
		_kok.queue_free()
		_kok = null


func _temizle() -> void:
	_temizle_dugum()
	_hedef = {}


func _yakin() -> bool:
	if _hedef.is_empty() or _bitti or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var pm: Vector2 = w.main.player.position / PX
	var on: Vector2 = (_hedef["p"] as Vector2) + (_hedef["dis"] as Vector2) * 0.8
	return on.distance_to(pm) < 2.2


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Asansörde mahsur kalanlar", "prompt_sub": "E: asansörü aç · moral ver · kapıcı", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var ops: Array = [
		{"t": "Acil anahtarıyla asansör kapısını aç (8 dk)", "cb": _kurtar},
		{"t": "İçeridekilere seslen, moral ver", "cb": _moral},
		{"t": "Remzi Efendi'ye sor", "cb": _remzi},
	]
	w.main.menu.open("Kapı aralık, merdiven boşluğu zifiri karanlık. Yukarıdan kabin duvarına vurulan yumruk sesleri geliyor. Kapıcının elinde asansör anahtarı ve bir el feneri.", ops)
	return true


func _kurtar() -> void:
	Game.advance_minutes(8)
	Game.apply_fx({"amir": 1, "vicdan": 2})
	Game.toast.emit(KURTAR)
	_bitti = true
	_temizle_dugum()


func _moral() -> void:
	Game.advance_minutes(2)
	Game.toast.emit(String(MORAL[_rng.randi() % MORAL.size()]))


func _remzi() -> void:
	Game.advance_minutes(1)
	Game.toast.emit(String(REMZI[_rng.randi() % REMZI.size()]))
