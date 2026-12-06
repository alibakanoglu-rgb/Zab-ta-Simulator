extends Node3D
# v307 D8b kalan "güvercin pisliği üniformaya leke bayrağı → çamaşırhane":
#  * Üniforma lekesi o gün için: Game.flags["uniforma_leke"] = gün, ["uniforma_leke_tur"] = "guvercin" / "toz".
#    Lekelenince "uniforma_temiz" de silinir (çamaşırhane ütüsü bozulur).
#  * Kaynaklar: meydanda güvercin sürüsünün ortasından geçip büyük bir kalkışa sebep olunca (günde en çok bir kez,
#    olasılıkla) omuza "hediye"; balkondan halı tozu yağınca gri toz (balkon_hayat3d).
#  * Görünür: oyuncu modelinin sağ omzunda küçük beyaz (ya da gri) leke + önden inen damla (player_root çocuğu; kahraman
#    değişip player_root yeniden kurulursa kendini yeniden takar). Gün değişince kalkar.
#  * Yaya varken 70-130 sn'de bir yoldan geçenlerin lafı (günde en çok 3): "Kuş pisledi, kısmet açılır, piyango al!"
#  * Temizlik: çeşmede (cesme3d) "omzundaki lekeyi yıka" → leke gider ama üniforma "temiz" sayılmaz;
#    çamaşırhanede (esnaf2_ici3d) yıkat-ütület → leke gider, üniforma temiz.
# Bağlar: world3d.uniforma_leke (setup'ta kurulur); meydan_guvercin3d, balkon_hayat3d, cesme3d, esnaf2_ici3d çağırır.
# v321 D11+ kalan "kınalı elin ertesi gün lafı": kına gecesinde (dugun_ici3d) avucuna kına yaktırdıysan o gün ve
#  ertesi gün yoldan geçenler, esnaf ve amir turuncu avucuna laf eder (aynı laf zamanlayıcısı, günde en çok 3; leke
#  varsa önce leke lafı). KAPATMA: KINA_LAF = false.
# KAPATMA: ENABLED = false (leke bayrağı hiç konmaz, görünmez, laf yok; eski davranış).

const ENABLED: bool = true
const PX: float = 8.0
const LAF_EN_COK: int = 3
const KINA_LAF: bool = true
const OMUZ: Vector3 = Vector3(0.17, 1.47, 0.02)     # player_root yerel (ayak tabanı, ileri −Z, sağ +X)
const LAF_GUVERCIN: Array = [
	"Yoldan geçen teyze: \"Evladım, omzuna kuş pislemiş. Kısmet açılır, hemen piyango al!\"",
	"Simitçi çocuk: \"Abi omzunda bir şey var... yok yok, sağ omzunda. Hah. Uğur getirir!\"",
	"Bir amca durdu: \"Bizim zamanımızda zabıtaya güvercin bile saygı duyardı.\" Sonra gülerek yürüdü.",
	"Bir turist omzunu gösterip başparmağını kaldırdı: \"Good luck!\" Neyse ki çeviri gerekmedi.",
	"Çantalı bir kadın peçete uzattı: \"Al yavrum, ıslak mendil yok, bu da iş görür.\" Lekeyi yaydı sadece.",
]
const LAF_TOZ: Array = [
	"Bakkal kapıdan seslendi: \"Amirim, omuzlar bembeyaz; inşaattan mı geliyorsun?\"",
	"Bir teyze omzuna vurup tozunu aldı: \"Halı tozu bu, tanırım. Üçüncü kat Nermin'dir kesin.\"",
	"Yoldan geçen genç: \"Abi kepekli şampuan reklamı gibi olmuşsun.\" Kaçtı.",
]
const LAF_KINA: Array = [
	"Simitçi para üstünü verirken avucuna baktı: \"Abi hayırlı olsun, ne zaman evlendin?\" \"Kına gecesine gittim.\" \"Hı hı.\"",
	"Telsizden amir: \"Ahmet, kameradan gördüm, elin turuncu. Görevde kına mı yaktırdın?\" Bir sessizlik. \"...Nazar değmesin diye mi? Tamam, tamam.\"",
	"Bakkal tezgâhın üstünden avucuna baktı: \"Kına iyi tutmuş, Halime ablanın kınası mı? Onunki bir hafta çıkmaz.\"",
	"Bir çocuk eline bakıp annesine fısıldadı: \"Anne, zabıta amca gelin mi olacak?\" Annesi güldü, sen el salladın; turuncu el salladın.",
	"Esnaftan biri: \"Zabıta bey, kınalı elle ceza yazılmaz, uğursuzluk getirir.\" Uydurduğu belli; yine de bir an düşündün.",
]

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _leke: Node3D = null
var _leke_tur: String = ""
var _laf_t: float = 90.0
var _laf_n: int = 0
var _laf_gun: int = -1
var _tara: float = 0.0


func setup(wd) -> void:
	w = wd
	_rng.randomize()


func lekeli() -> bool:
	return ENABLED and int(Game.flags.get("uniforma_leke", -1)) == int(Game.day)


func tur() -> String:
	return String(Game.flags.get("uniforma_leke_tur", "guvercin"))


# Üniformayı lekele. msg boşsa toast atılmaz (çağıran kendi mesajını verir).
func lekele(t: String, msg: String = "") -> void:
	if not ENABLED:
		return
	Game.flags["uniforma_leke"] = int(Game.day)
	Game.flags["uniforma_leke_tur"] = t
	Game.flags.erase("uniforma_temiz")
	_laf_t = _rng.randf_range(40.0, 70.0)
	if msg != "":
		Game.toast.emit(msg)
	Game.stat("uniforma_leke_" + t)


# Lekeyi kaldır (çeşmede yıkama ya da çamaşırhane).
func temizle() -> void:
	Game.flags.erase("uniforma_leke")
	Game.flags.erase("uniforma_leke_tur")


func _process(delta: float) -> void:
	if not ENABLED or w == null or w.main == null:
		return
	var var_mi: bool = lekeli()
	_tara -= delta
	if _tara <= 0.0:
		_tara = 0.5
		_leke_guncelle(var_mi)
	var kinali: bool = KINA_LAF and int(Game.flags.get("kina_el", -99)) >= int(Game.day) - 1
	if not var_mi and not kinali:
		return
	if _laf_gun != int(Game.day):
		_laf_gun = int(Game.day)
		_laf_n = 0
	if _laf_n >= LAF_EN_COK or bool(w.main.car.driving):
		return
	if w.main.menu != null and w.main.menu._panel != null and bool(w.main.menu._panel.visible):
		return
	_laf_t -= delta
	if _laf_t > 0.0:
		return
	_laf_t = _rng.randf_range(70.0, 130.0)
	if not _yaya_var():
		_laf_t = 20.0
		return
	_laf_n += 1
	var l: Array = LAF_TOZ if tur() == "toz" else LAF_GUVERCIN
	if not var_mi:
		l = LAF_KINA
	Game.toast.emit(String(l[_rng.randi() % l.size()]))


# Laf edecek yoldan geçen var mı? (Yaya kaydına bağlanmadı: gündüz/akşam saatleri yeterli.)
func _yaya_var() -> bool:
	var h: float = Game.hour()
	return h >= 7.0 and h <= 22.0


func _leke_guncelle(var_mi: bool) -> void:
	var kok: Node3D = w.player_root
	if not var_mi or kok == null or not is_instance_valid(kok):
		if _leke != null and is_instance_valid(_leke):
			_leke.queue_free()
		_leke = null
		return
	var t: String = tur()
	if _leke != null and is_instance_valid(_leke) and _leke.get_parent() == kok and _leke_tur == t:
		return
	if _leke != null and is_instance_valid(_leke):
		_leke.queue_free()
	_leke = _leke_kur(t)
	_leke_tur = t
	kok.add_child(_leke)


func _leke_kur(t: String) -> Node3D:
	var r: Node3D = Node3D.new()
	r.name = "UniformaLeke"
	r.position = OMUZ
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(0.93, 0.93, 0.88) if t != "toz" else Color(0.72, 0.7, 0.66)
	m.roughness = 0.35 if t != "toz" else 0.95
	if t == "toz":
		# omuzlara yayılmış ince toz katmanı (iki omuz)
		for sx in [-1.0, 1.0]:
			_parca(r, m, Vector3(0.11, 0.012, 0.13), Vector3((0.0 if sx > 0.0 else -0.34), 0.0, 0.0))
		return r
	_parca(r, m, Vector3(0.07, 0.018, 0.06), Vector3.ZERO)
	_parca(r, m, Vector3(0.035, 0.012, 0.03), Vector3(0.04, 0.003, -0.035))
	# önden aşağı inen damla (göğüs üstü, yeleğin önü)
	_parca(r, m, Vector3(0.022, 0.06, 0.012), Vector3(0.005, -0.045, -0.085))
	return r


func _parca(ust: Node3D, m: Material, boy: Vector3, poz: Vector3) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 8
	sm.rings = 4
	mi.mesh = sm
	mi.scale = boy
	mi.position = poz
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ust.add_child(mi)
