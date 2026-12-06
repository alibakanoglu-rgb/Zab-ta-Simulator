extends Node3D
# v205 D2b + D10b: Okul önü — servis minibüsü kuyruğu, hostes abla, öğrenci akını, okul çıkışı seyyar satıcıları.
#  * Hafta içi, oyuncu bir okulun (Game.venues adında Okulu/Lisesi/İlkokulu/Ortaokulu) 90 m yakınındayken:
#      giriş 07.40-08.35: 1-2 servis yol kenarında, öğrenciler servisten kapıya yürür, hostes kapıda liste okur.
#      çıkış 15.20-16.30: 2-3 servis (beyaz minibüs, sarı şerit, tavanda "OKUL TAŞITI" levhası), zilden (15.30)
#        sonra öğrenciler kapıdan servislere akar; nöbetçi öğretmen kapıda düdükle; kapının iki yanında
#        çiğköfteci ve pamuk şekerci arabası (15.20-16.45).
#  * Modeller v203 D5'ten: servis_soforu, hostes, nobetci_ogretmen; öğrenci (lise) ya da afacan (ilk/orta).
#  * E: şoför (servis izin belgesi denetimi: çift sıra park / süresi geçmiş belge → tutanak), hostes (sohbet),
#    çiğköfteci (dürüm al / ruhsat), pamuk şekerci (pamuk şeker al / ruhsat).
#  * Yer seçimi: mekân noktası cephenin ~3 m önünde (mekan_ici3d._cerceve, f binaya doğru); okuldan sokağa doğru ilk cadde karosu (yoksa sokak karosunun ortası);
#    bina/su karosuna araç konmaz. Satıcılar yalnız yürünebilir karoda.
# v262 D2c: veli kalabalığı (ilkokul/ortaokul çıkışı): 15.20'den zile kadar kapının iki yanında 6-10 veli bekler (kimi bebek
#  arabalı, kimi iş çıkışı), zilden sonra her veli kendi saatinde çocuğunu yanına alıp kaldırım boyunca yürüyerek uzaklaşır.
#  Lisede veli yok. E (veli): sohbet (WhatsApp grubu, nöbetçi veli, servis ücreti) ve kapı önüne çift sıra park şikâyeti.
# v269 D2c devamı: (1) Kapıya çift sıra yanaşan siyah cip artık görünür: giriş (07.50-08.20) ve çıkışta (15.25-15.55) servis
#  sırasının bir dışına, okul kapısının tam önüne park eder, dörtlüleri yanıp söner, şeridi kapatır (arkada kuyruk, v265
#  ek_engel). E: tutanak (Amir +1; veli şikâyetini dinlediysen Vicdan +1, veliler alkışlar) ya da korna çalıp sahibini çağır;
#  iki yolda da cip gider, o okulun önüne o gün bir daha gelmez. (2) Sabah girişte ilk/ortaokulda 4-7 veli çocuğunu
#  elinden tutup kaldırım boyunca kapıya getirir; çocuk kapıdan girer, veli el sallayıp geri döner.
# v287 D2c devamı (CIP_KOS): tutanak ya da kornadan sonra cip anında kaybolmuyor: takım elbiseli baba okul kapısından
#  koşarak (elinde beslenme çantası) cipe gelir, biner; dörtlüler söner, cip yavaşça kalkıp yol boyunca uzaklaşır
#  (~10 s). Bu sırada şerit kapalı kalır, sonra açılır.
# v331 D2c kalan (SERVIS_GIT): servisler artık birden kaybolmuyor: çıkışta 16.30'da, girişte 08.24'te (çocuklar indikten
#  sonra) şoför ve hostes biner, servisler birer buçuk saniye arayla sırayla motor çalıştırıp yol boyunca yavaşça
#  hızlanarak uzaklaşır (~50 m sonra silinir).
# v349 D2c kalan (SERVIS_GEL): servisler de birden belirmiyor: girişte 07.42'den, çıkışta 15.22'den itibaren
#  ~2 dk arayla yol boyunca yavaşlayarak gelip kapının önüne yanaşır; şoför ve hostes servis durunca görünür,
#  çocuk akışı yalnız yanaşmış servislerin kapısına gider. Sahne bu saatlerden sonra kurulursa servisler zaten yerinde.
# v354 D2c kalan (SERVIS_ENGEL): kapıda bekleyen, yanaşan ve kalkan servisler bulundukları şeridi gerçekten kapatır
#   (world/vehicles.gd ek_engel): arkadan gelen araçlar servisin arkasında birikir, yer yer korna çalar; servisler
#   gidince ya da oyuncu okuldan uzaklaşınca şerit açılır. Engel noktası servisin önü/ortası/arkası (aracın uzun ekseni _r).
# KAPATMA: ENABLED = false. Yalnız servis şerit kapatması: SERVIS_ENGEL = false. Yalnız servis gelişi: SERVIS_GEL = false. Yalnız servis kalkışı: SERVIS_GIT = false. Yalnız veliler: VELI_ON = false. Yalnız cip: CIP_ON = false. Yalnız koşan sahip: CIP_KOS = false. Yalnız sabah velileri: GIRIS_VELI = false.

const ENABLED: bool = true
const PX: float = 8.0
const KR = preload("res://world3d/karakter3d.gd")
const SEM = preload("res://world3d/semsiye_ek3d.gd")   # v281
const TR = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const PS = preload("res://world3d/ic_sablon/personel3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const YAKIN_M: float = 90.0
const ZIL: float = 15.5
const COCUK_EN_COK: int = 7
const VELI_ON: bool = true
const CIP_KOS: bool = true                    # v287
const SERVIS_GIT: bool = true                  # v331
const SERVIS_GEL: bool = true                  # v349
const SERVIS_ENGEL: bool = true                # v354
const GELIS_SN: float = 5.0                    # v349 yanaşma süresi (gerçek saniye)
const CIP_ON: bool = true
const GIRIS_VELI: bool = true
const CIP_GIDER: Dictionary = {"giris": 8.33, "cikis": 15.92}
const CIP_GELIR: Dictionary = {"giris": 7.83, "cikis": 15.42}
const VELI_MODEL: Array = ["bebek_anne", "teyze", "yaya_teyze_1", "yaya_teyze_3", "yaya_amca_2", "beyaz_yaka_kadin", "bebek_baba", "yaya_genc_2"]
const VELI_COCUK: Array = ["yaya_afacan_1", "yaya_afacan_2", "yaya_afacan_3"]

const AD: Dictionary = {"sofor": "Servis şoförü", "hostes": "Hostes abla", "cigkofte": "Çiğköfteci", "pamuk": "Pamuk şekerci",
	"nobetci": "Nöbetçi öğretmen", "veli": "Veli"}
const SOZ: Dictionary = {
	"sofor": ["\"Kırk dakikadır bekliyorum zabıta bey, zil çalınca ilk çıkan hep benim servisin çocuğu değil.\"",
		"\"Sabah altıda yola çıktım; Ataşehir, Ümraniye, sonra buraya. Akşam aynı yol ters. Navigasyon beni tanıyor artık.\"",
		"\"Veliler WhatsApp grubunda 'neredesiniz' yazıyor. Kırmızı ışıktayım, ne diyeyim.\""],
	"hostes": ["\"Kerem! Kerem! ...Kerem bugün gelmemiş mi? Gelmiş, kantinde tost bekliyormuş.\"",
		"\"On dört çocuk, on dört çanta, on üç mont. Biri her gün montunu unutur, hangisi bilmem.\"",
		"\"Kemerleri ben takarım, onlar çıkarır. Sonra yine ben takarım. Spor gibi.\""],
	"cigkofte": ["\"Acılı mı acısız mı? Çocuklara acısız, öğretmenlere 'orta' diyorum, hepsi acılı istiyor.\"",
		"\"Okul çıkışı benim mesaim. Bir saatte sabahki simitçinin bütün gününü yaparım.\""],
	"pamuk": ["\"Pembe mi beyaz mı? Beyaz şeker ama pembe daha çok satar. Çocuk gözüyle yer.\"",
		"\"Makineyi babamdan aldım; o da kırk yıl bu okulun önündeydi. Şimdiki müdür ondan almış.\""],
	"veli": ["\"Sınıfın WhatsApp grubunda 214 okunmamış mesaj var. 200'ü 'teşekkürler hocam', 14'ü 'yarın beden var mı'.\"",
		"\"Bugün nöbetçi veli benim; kapıda yelek giyip çocukları sayıyorum. Kendiminkini iki kere saydım, yine de emin değilim.\"",
		"\"Servis ayda dört bin lira olmuş. Ben de yürüyerek alıyorum; hem spor oluyor hem çocukla konuşuyoruz. Konuşmuyor ama olsun.\"",
		"\"Öğretmen 'ödevleri veliler yapmasın' dedi. Dün gece üç saat volkan maketi yaptım; benim volkan sınıfta ikinci oldu.\"",
		"\"Kantin tost fiyatını artırmış, çocuklar cepte simit taşıyor. Ekonomi ilkokulda başlıyor.\""],
	"nobetci": ["\"Koşma! ...Koşmuyorum diyor, hızlı yürüyormuş. Peki.\"",
		"\"Nöbet günüm Çarşamba, ama Karaca hocanın yerine Perşembe de ben. Düdük benden ayrılmıyor.\""],
}

var w = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _t: float = 1.0
var _an: float = 0.0
var _key: String = ""
var _okullar: Array = []                     # mekân sözlükleri
var _aktif: String = ""                      # "id|faz"
var _okul: Dictionary = {}
var _faz: String = ""
var _a: Vector2 = Vector2.ZERO
var _f: Vector2 = Vector2.ZERO
var _r: Vector2 = Vector2.ZERO
var _lise: bool = false
var _parca: Array = []                       # Node3D (araç, araba, yazı)
var _kisiler: Array = []                     # {d, n, tip, p, kip, sd}
var _cocuklar: Array = []                    # {d, n, a, b, s, v, sd}
var _kapilar: Array = []                     # servis kapı noktaları (metre)
var _mat: StandardMaterial3D = null
var _minibus: ArrayMesh = null
var _giden: Array = []                         # v331 kalkan servisler {"n": MeshInstance3D, "p0": Vector2, "t": float}
var _sabah_kalkti: String = ""
var _gelen: Array = []                         # v349 yanaşan servisler {"n": MeshInstance3D, "p1": Vector2, "t": float}
var _bozuk: Dictionary = {}
var _cip: Node3D = null
var _dortlu: MeshInstance3D = null
var _cip_p: Vector2 = Vector2.ZERO
var _cip_yer: Vector2 = Vector2(-1.0, 0.0)       # x < 0: bu sahnede cip yeri yok
var _giris_plan: Array = []                       # {t, yan, uz, m, cm, sd}
var _cip_cik: Dictionary = {}                     # v287 {d, n, p, hedef, asama: "kos"|"bin"|"git", t, yol}


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.randomize()
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.75


# ---------- yardımcılar ----------
func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.get("inside"))


func _tt(pm: Vector2) -> int:
	return Game.tile_type(pm * PX)


func _yurunur(pm: Vector2) -> bool:
	var k: int = _tt(pm)
	return k == 1 or k == 2 or k == 7 or k == 8


func _zemin(pm: Vector2) -> float:
	return TR.at(pm.x, pm.y) + (0.0 if _tt(pm) == 5 else 0.15)


func _yon(n: Node3D, d: Vector2) -> void:
	n.rotation.y = atan2(-d.x, -d.y)


func _model(ad: String) -> Dictionary:
	if _bozuk.has(ad):
		return {}
	var n: Node3D = KR.yukle(ad)
	if n == null:
		_bozuk[ad] = true
		return {}
	add_child(n)
	var d: Dictionary = KR.hazirla(n)
	if d.get("sk") == null:
		n.queue_free()
		_bozuk[ad] = true
		return {}
	return d


func _listele() -> void:
	var k: String = "%s|%d" % [Game.region, Game.venues.size()]
	if k == _key:
		return
	_key = k
	_okullar.clear()
	_temizle()
	for v in Game.venues:
		var n: String = String(v.get("n", ""))
		if n.contains("Okulu") or n.contains("Lisesi") or n.contains("İlkokulu") or n.contains("Ortaokulu"):
			if not n.contains("Sürücü") and not n.contains("Dil Okulu"):
				_okullar.append(v)


func _faz_of(h: float) -> String:
	if Game.weekday() >= 5:
		return ""
	if h >= 7.67 and h < 8.58:
		return "giris"
	if h >= 15.33 and h < 16.75:
		return "cikis"
	return ""


# ---------- döngü ----------
func _process(delta: float) -> void:
	if w == null or w.main == null or Game.paused:
		return
	_an += delta
	if not _cip_cik.is_empty():
		_cip_cik_adim(delta)
	for e in _kisiler:
		KR.poz(e["d"], String(e["kip"]), _an, float(e["sd"]))
		if e.has("v"):
			_veli_adim(e, delta)
			if e.has("hedef") and not e.has("dondu") and float(e["yol"]) >= float(e["hedef"]):
				_giris_teslim(e)
	if _dortlu != null and is_instance_valid(_dortlu):
		_dortlu.visible = fmod(_an, 0.9) < 0.45
	_cocuk_adim(delta)
	if not _giden.is_empty():
		_giden_adim(delta)
	if not _gelen.is_empty():
		_gelen_adim(delta)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	_listele()
	var h: float = Game.hour()
	var faz: String = _faz_of(h)
	var en: Dictionary = {}
	if faz != "" and not _icerde() and w.mekan != null and w.mekan.has_method("_cerceve"):
		var me: Vector2 = w.main.player.position / PX
		var bd: float = YAKIN_M
		for v in _okullar:
			var d: float = me.distance_to(Game.venue_pos(v) / PX)
			if d < bd:
				bd = d
				en = v
	if en.is_empty():
		if _aktif != "":
			_temizle()
		return
	var anahtar: String = "%d|%s" % [int(en.get("id", -1)), faz]
	if anahtar != _aktif:
		_temizle()
		_aktif = anahtar
		_kur(en, faz)
	if VELI_ON and faz == "cikis":
		_veli_tik(h)
	if GIRIS_VELI and faz == "giris":
		_giris_tik(h)
	if CIP_ON:
		_cip_tik(h)
	if SERVIS_GEL:
		_gelis_tik(h)
	# satıcılar 16.45'te toplanır, servisler 16.30'da kalkar
	if faz == "cikis" and h >= 16.5 and not _kapilar.is_empty():
		_servisler_kalkti()
	if SERVIS_GIT and faz == "giris" and h >= 8.4 and _sabah_kalkti != _aktif:
		_sabah_kalkti = _aktif
		_servis_gonder()
	if SERVIS_ENGEL:
		_servis_engel_tik()


func _temizle() -> void:
	for n in _parca:
		if is_instance_valid(n):
			(n as Node).queue_free()
	_parca.clear()
	for e in _kisiler:
		if is_instance_valid(e["n"]):
			(e["n"] as Node).queue_free()
		if e.has("c") and is_instance_valid(e["c"]["n"]):
			(e["c"]["n"] as Node).queue_free()
	_kisiler.clear()
	for c in _cocuklar:
		if is_instance_valid(c["n"]):
			(c["n"] as Node).queue_free()
	_cocuklar.clear()
	_kapilar.clear()
	_aktif = ""
	for g in _giden:
		if is_instance_valid(g["n"]):
			(g["n"] as Node).queue_free()
	_giden.clear()
	_gelen.clear()
	_cip_kaldir()
	_engel("okul_servis", [])
	_cip_yer = Vector2(-1.0, 0.0)
	_giris_plan.clear()


func _servisler_kalkti() -> void:
	# araçlar, şoför, hostes ve çocuklar gider; satıcılar ve öğretmen kalır
	if SERVIS_GIT:
		_servis_gonder()
	for n in _parca:
		if is_instance_valid(n) and bool((n as Node).get_meta("servis", false)):
			(n as Node).queue_free()
	var kalan: Array = []
	for e in _kisiler:
		if String(e["tip"]) == "sofor" or String(e["tip"]) == "hostes":
			if is_instance_valid(e["n"]):
				(e["n"] as Node).queue_free()
		else:
			kalan.append(e)
	_kisiler = kalan
	for c in _cocuklar:
		if is_instance_valid(c["n"]):
			(c["n"] as Node).queue_free()
	_cocuklar.clear()
	_kapilar.clear()


# ---------- kurulum ----------
func _kur(v: Dictionary, faz: String) -> void:
	_okul = v
	_faz = faz
	var c: Dictionary = w.mekan._cerceve(v)
	_a = c["a"]
	_f = c["f"]
	_r = c["r"]
	var ad: String = String(v.get("n", ""))
	_lise = ad.contains("Lisesi")
	var rr: RandomNumberGenerator = RandomNumberGenerator.new()
	rr.seed = int(v.get("id", 0)) * 4099 + Game.day
	var h: float = Game.hour()
	# servis hattı: kapıdan sokağa doğru ilk cadde karosu; yoksa sokak ortası
	var yol_d: float = -1.0
	for i in range(3, 29):
		var d: float = float(i) * 0.5
		var tt: int = _tt(_a - _f * d)
		if tt == 5:
			yol_d = d + 1.4
			break
		if tt == 0 or tt == 3 or tt == 9 or tt == 11 or tt < 0:
			break
	if yol_d < 0.0 and _yurunur(_a - _f * 1.6):
		yol_d = 1.6                              # cadde yoksa sokak karosunun yol tarafı
	var servis_var: bool = yol_d > 0.0 and not (faz == "cikis" and h >= 16.5)
	if servis_var:
		var adet: int = (1 + rr.randi() % 2) if faz == "giris" else (2 + rr.randi() % 2)
		for j in range(adet):
			var mp: Vector2 = _a - _f * yol_d + _r * (-3.5 + 6.6 * float(j))
			var tt2: int = _tt(mp)
			if tt2 == 0 or tt2 == 3 or tt2 == 9 or tt2 == 11 or tt2 < 0:
				continue
			_servis_koy(mp, j, rr)
	# nöbetçi öğretmen kapıda (çıkışta zilden sonra, girişte hep)
	if faz == "giris" or h >= ZIL - 0.05:
		_kisi(PS.ad("nobetci_ogretmen", "yaya_amca_3"), "nobetci", _a + _f * 1.6 + _r * 1.3, -_f, "dur", 3.3)
	# seyyar satıcılar (yalnız çıkış)
	if faz == "cikis":
		_satici("cigkofte", _a + _f * 0.9 + _r * 7.0, rr)
		_satici("pamuk", _a + _f * 0.9 - _r * 6.5, rr)
	if VELI_ON and faz == "cikis" and not _lise and h < ZIL + 0.3:
		_veliler(rr)
	# v269: siyah cipin yeri — servis sırasının bir dışı, kapının tam önü (yalnız gerçek cadde/sokak karosu)
	if CIP_ON and yol_d > 0.0:
		var cp: Vector2 = _a - _f * (yol_d + 2.2) + _r * 0.6
		if _tt(cp) == 5 or _yurunur(cp):
			_cip_yer = cp
	if GIRIS_VELI and faz == "giris" and not _lise:
		var adet: int = 4 + rr.randi() % 4
		for i in adet:
			_giris_plan.append({"t": 7.75 + rr.randf() * 0.62, "yan": -1.0 if i % 2 == 0 else 1.0, "uz": rr.randf_range(11.0, 19.0),
				"m": String(VELI_MODEL[rr.randi() % VELI_MODEL.size()]), "cm": String(VELI_COCUK[rr.randi() % VELI_COCUK.size()]),
				"sd": 9.0 + float(i) * 0.9})


# v262 D2c: kapının iki yanında bekleyen veliler; her biri zilden sonra kendi saatinde çocuğuyla yürüyüp gider.
func _veliler(rr: RandomNumberGenerator) -> void:
	var adet: int = 6 + rr.randi() % 5
	for i in adet:
		var yan: float = -1.0 if i % 2 == 0 else 1.0
		var p: Vector2 = _a + _f * rr.randf_range(1.9, 3.4) + _r * yan * rr.randf_range(2.2, 5.8)
		if not _yurunur(p):
			continue
		var once: int = _kisiler.size()
		_kisi(String(VELI_MODEL[rr.randi() % VELI_MODEL.size()]), "veli", p, (_a - p).normalized(), "konus" if rr.randf() < 0.5 else "dur", 5.0 + float(i) * 0.7)
		if _kisiler.size() > once:
			var e: Dictionary = _kisiler[_kisiler.size() - 1]
			e["git"] = ZIL + rr.randf_range(0.02, 0.28)
			e["yan"] = yan


# Zil çaldıysa sırası gelen veli çocuğuyla kaldırım boyunca uzaklaşır (saniyede bir); 28 m sonra silinir.
func _veli_tik(h: float) -> void:
	var kalan: Array = []
	for e in _kisiler:
		if String(e["tip"]) != "veli":
			kalan.append(e)
			continue
		if not e.has("v") and h >= float(e.get("git", 99.0)):
			var yon: Vector2 = _r * float(e.get("yan", 1.0))
			e["v"] = yon
			e["kip"] = "yuru"
			e["yol"] = 0.0
			_yon(e["n"], yon)
			var dc: Dictionary = _model(String(VELI_COCUK[_rng.randi() % VELI_COCUK.size()]))
			if not dc.is_empty():
				var cn: Node3D = dc["n"]
				var cp: Vector2 = (e["p"] as Vector2) + _f * 0.55
				cn.position = Vector3(cp.x, _zemin(cp), cp.y)
				cn.scale = Vector3(0.78, 0.78, 0.78)
				_yon(cn, yon)
				e["c"] = dc
		if e.has("v") and float(e.get("yol", 0.0)) > 28.0:
			if is_instance_valid(e["n"]):
				(e["n"] as Node).queue_free()
			if e.has("c") and is_instance_valid(e["c"]["n"]):
				(e["c"]["n"] as Node).queue_free()
			continue
		kalan.append(e)
	_kisiler = kalan


func _veli_adim(e: Dictionary, delta: float) -> void:
	var v: Vector2 = e["v"]
	var adim: float = 1.15 * delta
	e["yol"] = float(e["yol"]) + adim
	var p: Vector2 = (e["p"] as Vector2) + v * adim
	e["p"] = p
	var n: Node3D = e["n"]
	if is_instance_valid(n):
		n.position = Vector3(p.x, _zemin(p), p.y)
	if e.has("c"):
		var c: Dictionary = e["c"]
		KR.poz(c, "yuru", _an * 1.3, float(e["sd"]) + 0.5)
		var cn: Node3D = c["n"]
		if is_instance_valid(cn):
			var cp: Vector2 = p + _f * 0.55
			cn.position = Vector3(cp.x, _zemin(cp), cp.y)


# ---------- v269 sabah girişi: veli çocuğunu kapıya getirir ----------
func _giris_tik(h: float) -> void:
	var kalan: Array = []
	for g in _giris_plan:
		if h < float(g["t"]):
			kalan.append(g)
			continue
		var yan: float = float(g["yan"])
		var uz: float = float(g["uz"])
		var p: Vector2 = _a - _f * 2.5 + _r * yan * uz
		if not _yurunur(p):
			continue
		var once: int = _kisiler.size()
		var yon: Vector2 = -_r * yan
		_kisi(String(g["m"]), "veli_g", p, yon, "yuru", float(g["sd"]))
		if _kisiler.size() == once:
			continue
		var e: Dictionary = _kisiler[_kisiler.size() - 1]
		e["v"] = yon
		e["yol"] = 0.0
		e["hedef"] = uz - 0.6
		var dc: Dictionary = _model(String(g["cm"]))
		if not dc.is_empty():
			var cn: Node3D = dc["n"]
			cn.scale = Vector3(0.78, 0.78, 0.78)
			var cp: Vector2 = p + _f * 0.55
			cn.position = Vector3(cp.x, _zemin(cp), cp.y)
			_yon(cn, yon)
			e["c"] = dc
	_giris_plan = kalan
	# dönen veliler 22 m sonra silinir
	var kal2: Array = []
	for e2 in _kisiler:
		if String(e2["tip"]) == "veli_g" and e2.has("dondu") and float(e2["yol"]) > float(e2["hedef"]) + 22.0:
			if is_instance_valid(e2["n"]):
				(e2["n"] as Node).queue_free()
			continue
		kal2.append(e2)
	_kisiler = kal2


# Kapıya varınca: çocuk kapıdan girer (silinir), veli arkasından bakıp geri döner.
func _giris_teslim(e: Dictionary) -> void:
	e["dondu"] = true
	if e.has("c"):
		var cn = e["c"]["n"]
		if is_instance_valid(cn):
			(cn as Node).queue_free()
		e.erase("c")
	e["v"] = -(e["v"] as Vector2)
	_yon(e["n"], e["v"])


# ---------- v269 siyah cip ----------
func _cip_tik(h: float) -> void:
	if not _cip_cik.is_empty():
		return                                    # v287 sahibi geliyor / cip gidiyor
	var bayrak: String = "okul_cip_%d_%d" % [int(_okul.get("id", 0)), Game.day]
	var olmali: bool = _cip_yer.x >= 0.0 and not Game.flags.has(bayrak) and h >= float(CIP_GELIR.get(_faz, 99.0)) \
		and h < float(CIP_GIDER.get(_faz, 0.0))
	if olmali and _cip == null:
		_cip_kur()
	elif not olmali and _cip != null:
		_cip_kaldir()


func _cip_kur() -> void:
	_cip_p = _cip_yer
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var siyah: Color = Color(0.04, 0.04, 0.05)
	var cam: Color = Color(0.02, 0.025, 0.03)
	var krom: Color = Color(0.7, 0.72, 0.74)
	var w2: float = 1.95
	var l: float = 4.85
	VM.box(st, Vector3(0, 0.78, 0), Vector3(w2, 0.72, l), siyah)                    # yüksek gövde
	VM.box(st, Vector3(0, 1.17, -1.75), Vector3(w2 - 0.04, 0.1, 1.2), siyah)        # kaput
	VM.box(st, Vector3(0, 1.5, 0.35), Vector3(w2 - 0.1, 0.58, 3.0), cam)            # koyu filmli camlar
	VM.box(st, Vector3(0, 1.82, 0.35), Vector3(w2 - 0.08, 0.07, 3.05), siyah)       # tavan
	for z in [-1.0, 0.35, 1.6]:
		VM.box(st, Vector3(0, 1.5, z), Vector3(w2 - 0.06, 0.58, 0.1), siyah)
	for sx in [-0.55, 0.55]:
		VM.box(st, Vector3(sx * 1.4, 1.9, 0.35), Vector3(0.05, 0.05, 2.6), krom)    # tavan rayı
	VM.box(st, Vector3(0, 0.88, -l / 2.0 - 0.01), Vector3(1.1, 0.34, 0.05), krom)   # büyük ızgara
	VM.box(st, Vector3(0, 0.45, -l / 2.0), Vector3(w2 + 0.04, 0.22, 0.14), siyah)
	VM.box(st, Vector3(0, 0.45, l / 2.0), Vector3(w2 + 0.04, 0.22, 0.14), siyah)
	for sx in [-0.72, 0.72]:
		VM.box(st, Vector3(sx, 1.0, -l / 2.0 - 0.02), Vector3(0.34, 0.12, 0.04), Color(0.95, 0.95, 0.9))
		VM.box(st, Vector3(sx, 1.02, l / 2.0 + 0.02), Vector3(0.3, 0.14, 0.04), Color(0.55, 0.05, 0.05))
		for z in [-1.45, 1.45]:
			VM.box(st, Vector3(sx * 1.32, 0.38, z), Vector3(0.26, 0.76, 0.76), Color(0.08, 0.08, 0.08))
			VM.box(st, Vector3(sx * 1.32 + signf(sx) * 0.13, 0.38, z), Vector3(0.02, 0.44, 0.44), krom)
	st.generate_normals()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.18
	m.metallic = 0.35
	mi.material_override = m
	mi.visibility_range_end = 120.0
	mi.position = Vector3(_cip_p.x, TR.at(_cip_p.x, _cip_p.y), _cip_p.y)
	_yon(mi, _r)
	add_child(mi)
	_cip = mi
	# dörtlüler: dört köşede turuncu, ışıksız malzeme (yanıp söner)
	var sd: SurfaceTool = SurfaceTool.new()
	sd.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sx in [-0.86, 0.86]:
		VM.box(sd, Vector3(sx, 0.9, -l / 2.0 - 0.03), Vector3(0.12, 0.07, 0.04), Color(1.0, 0.55, 0.05))
		VM.box(sd, Vector3(sx, 0.92, l / 2.0 + 0.03), Vector3(0.12, 0.08, 0.04), Color(1.0, 0.55, 0.05))
		VM.box(sd, Vector3(sx * 1.13, 1.2, -1.0), Vector3(0.04, 0.05, 0.12), Color(1.0, 0.55, 0.05))
	_dortlu = MeshInstance3D.new()
	_dortlu.mesh = sd.commit()
	var dm: StandardMaterial3D = StandardMaterial3D.new()
	dm.vertex_color_use_as_albedo = true
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_dortlu.material_override = dm
	_dortlu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.add_child(_dortlu)
	if _tt(_cip_p) == 5:
		_engel("okul_cip", [_cip_p - _r * 2.6, _cip_p, _cip_p + _r * 2.6])


func _cip_kaldir() -> void:
	if not _cip_cik.is_empty():
		var sn: Node3D = _cip_cik.get("n")
		if sn != null and is_instance_valid(sn):
			sn.queue_free()
		_cip_cik = {}
	if _cip != null and is_instance_valid(_cip):
		_cip.queue_free()
	_cip = null
	_dortlu = null
	_engel("okul_cip", [])


# v354: görünür servislerin (bekleyen, yanaşan, kalkan) şeridi kapatması. Saniyede bir yenilenir.
func _servis_engel_tik() -> void:
	var pts: Array = []
	var ekle: Callable = func(n) -> void:
		if n == null or not is_instance_valid(n) or not (n is Node3D) or not (n as Node3D).visible:
			return
		var p3: Vector3 = (n as Node3D).position
		var c: Vector2 = Vector2(p3.x, p3.z)
		pts.append(c - _r * 2.2)
		pts.append(c)
		pts.append(c + _r * 2.2)
	for n in _parca:
		if is_instance_valid(n) and bool((n as Node).get_meta("servis", false)):
			ekle.call(n)
	for g in _giden:
		ekle.call(g["n"])
	_engel("okul_servis", pts)


# v265 trafik engeli (world/vehicles.gd ek_engel); noktalar metre, boş liste kaldırır.
func _engel(k: String, noktalar: Array) -> void:
	if w == null or w.main == null or w.main.get("traffic") == null or not ("ek_engel" in w.main.traffic):
		return
	if noktalar.is_empty():
		w.main.traffic.ek_engel.erase(k)
		return
	var px: Array = []
	for n in noktalar:
		px.append((n as Vector2) * PX)
	w.main.traffic.ek_engel[k] = px


func _cip_yakin() -> bool:
	if _cip == null or not _cip_cik.is_empty() or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	return _cip_p.distance_to(w.main.player.position / PX) < 3.6


func _cip_tutanak() -> void:
	Game.advance_minutes(5)
	Game.stat("ceza")
	Game.flags["okul_cip_%d_%d" % [int(_okul.get("id", 0)), Game.day]] = true
	Game.amir += 1
	var veli_dedi: bool = Game.flags.has("okul_veli_%d_%d" % [int(_okul.get("id", 0)), Game.day])
	if veli_dedi:
		Game.vicdan += 1
	Game.stats_changed.emit()
	_cip_git()
	var t: String = "Sileceğe tutanağı sıkıştırdığın an sahibi koşarak geldi: \"Ben veliyim! İki dakika dedim!\" Saat yirmi dakikayı gösteriyordu. Cip homurdanarak çekildi, servisler nefes aldı, arkadaki kuyruk çözüldü. (Amir +1)"
	if veli_dedi:
		t += " Kapıdaki veliler alkışladı; volkan maketçisi anne başparmağını kaldırdı. (Vicdan +1)"
	Game.toast.emit(t)


func _cip_korna() -> void:
	Game.advance_minutes(2)
	Game.flags["okul_cip_%d_%d" % [int(_okul.get("id", 0)), Game.day]] = true
	Sfx.play("korna", -4.0, 0.85)
	_cip_git()
	Game.toast.emit("Kamyonetin kornasına uzun uzun bastın. Okulun kapısından takım elbiseli bir baba fırladı, elinde çocuğunun beslenme çantası: \"Tamam tamam, gidiyorum!\" Cip gitti; tutanak yok, ders verildi.")


# v287: sahibi okul kapısından koşarak gelir, biner, cip kalkar. CIP_KOS kapalıysa ya da model yoksa eskisi gibi kaybolur.
func _cip_git() -> void:
	if not CIP_KOS or _cip == null or not is_instance_valid(_cip):
		_cip_kaldir()
		return
	var d: Dictionary = _model("beyaz_yaka")
	if d.is_empty():
		_cip_kaldir()
		return
	var n: Node3D = d["n"]
	var p0: Vector2 = _a + _f * 0.3
	var hedef: Vector2 = _cip_p + _f * 1.35
	n.position = Vector3(p0.x, TR.at(p0.x, p0.y), p0.y)
	_cip_cik = {"d": d, "n": n, "p": p0, "hedef": hedef, "asama": "kos", "t": 0.0, "yol": 0.0}


func _cip_cik_adim(delta: float) -> void:
	if _cip == null or not is_instance_valid(_cip):
		_cip_kaldir()
		return
	var asama: String = String(_cip_cik["asama"])
	_cip_cik["t"] = float(_cip_cik["t"]) + delta
	var n: Node3D = _cip_cik["n"]
	var d: Dictionary = _cip_cik["d"]
	match asama:
		"kos":
			var p: Vector2 = _cip_cik["p"]
			var hedef: Vector2 = _cip_cik["hedef"]
			var fark: Vector2 = hedef - p
			var adim: float = 3.4 * delta
			if fark.length() <= adim or float(_cip_cik["t"]) > 12.0:
				p = hedef
				_cip_cik["asama"] = "bin"
				_cip_cik["t"] = 0.0
			else:
				p += fark.normalized() * adim
				_yon(n, fark)
			_cip_cik["p"] = p
			if is_instance_valid(n):
				n.position = Vector3(p.x, TR.at(p.x, p.y), p.y)
				KR.poz(d, "kos", _an, 0.4)
		"bin":
			if is_instance_valid(n):
				_yon(n, -_f)
				KR.poz(d, "dur", _an, 0.4)
			if float(_cip_cik["t"]) > 0.9:
				if is_instance_valid(n):
					n.queue_free()
				if _dortlu != null and is_instance_valid(_dortlu):
					_dortlu.queue_free()
				_dortlu = null
				_cip_cik["asama"] = "git"
				_cip_cik["t"] = 0.0
		"git":
			var t: float = float(_cip_cik["t"])
			if t < 1.2:
				return                            # motor çalışıyor
			var tt: float = t - 1.2
			var yol: float = 0.9 * tt * tt        # yavaş kalkış, hızlanma
			_cip_cik["yol"] = yol
			var cp: Vector2 = _cip_p + _r * yol
			_cip.position = Vector3(cp.x, TR.at(cp.x, cp.y), cp.y)
			if yol > 45.0 or tt > 9.0:
				_cip_kaldir()


# v331: servis araçlarını _parca'dan alıp sırayla kaldırır; şoför + hostes biner (silinir).
func _servis_gonder() -> void:
	var kalan_p: Array = []
	var sira: int = 0
	for n in _parca:
		if is_instance_valid(n) and bool((n as Node).get_meta("servis", false)) and n is Node3D:
			var p3: Vector3 = (n as Node3D).position
			_giden.append({"n": n, "p0": Vector2(p3.x, p3.z), "t": -1.5 * float(sira)})
			sira += 1
		else:
			kalan_p.append(n)
	_parca = kalan_p
	var kalan: Array = []
	for e in _kisiler:
		if String(e["tip"]) == "sofor" or String(e["tip"]) == "hostes":
			if is_instance_valid(e["n"]):
				(e["n"] as Node).queue_free()
		else:
			kalan.append(e)
	_kisiler = kalan


func _giden_adim(delta: float) -> void:
	var kalan: Array = []
	for g in _giden:
		var n = g["n"]
		if n == null or not is_instance_valid(n):
			continue
		var t: float = float(g["t"]) + delta
		g["t"] = t
		if t > 1.0:
			var tt: float = t - 1.0               # ilk saniye motor çalışıyor
			var yol: float = 0.8 * tt * tt
			var p: Vector2 = Vector2(g["p0"]) + _r * yol
			(n as Node3D).position = Vector3(p.x, TR.at(p.x, p.y), p.y)
			if yol > 50.0 or tt > 9.0:
				(n as Node).queue_free()
				continue
		kalan.append(g)
	_giden = kalan


func _servis_koy(mp: Vector2, j: int, rr: RandomNumberGenerator) -> void:
	if _minibus == null:
		_minibus = _minibus_mesh()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _minibus
	mi.material_override = w.veh_mat if w.get("veh_mat") != null and w.veh_mat != null else _mat
	mi.position = Vector3(mp.x, TR.at(mp.x, mp.y), mp.y)
	_yon(mi, _r)
	mi.set_meta("servis", true)
	add_child(mi)
	_parca.append(mi)
	# tavan levhası yazısı (önde ve arkada)
	for sd in [-1.0, 1.0]:
		var lb: Label3D = Label3D.new()
		lb.font = FONT
		lb.text = "OKUL TAŞITI"
		lb.font_size = 48
		lb.pixel_size = 0.006
		lb.modulate = Color(0.08, 0.08, 0.1)
		lb.outline_size = 0
		lb.position = Vector3(0.0, 2.82, 0.07 * sd)
		lb.rotation.y = 0.0 if sd > 0.0 else PI
		lb.visibility_range_end = 45.0
		mi.add_child(lb)
	var kapi: Vector2 = mp + _f * 1.35 + _r * 0.6               # kaldırım tarafındaki sürgülü kapı
	var gel_h: float = (7.70 if _faz == "giris" else 15.37) + 0.035 * float(j)
	var gec: bool = SERVIS_GEL and Game.hour() < gel_h
	if gec:
		mi.visible = false                                       # v349: saati gelince yol boyunca yanaşacak
		mi.set_meta("gel_h", gel_h)
		mi.set_meta("kapi", kapi)
	else:
		_kapilar.append(kapi)
	var n0: int = _kisiler.size()
	var once: bool = Game.hour() < ZIL
	_kisi(PS.ad("servis_soforu", "yaya_esnaf_1"), "sofor", mp + _f * 1.5 + _r * 3.4, -_f if j % 2 == 0 else _r, "cay" if once and _faz == "cikis" else "konus", 1.1 + float(j))
	if j == 0 or rr.randf() < 0.5:
		_kisi(PS.ad("hostes", "yaya_teyze_1"), "hostes", kapi + _f * 0.5 - _r * 0.6, _f, "konus" if not once else "dur", 2.4 + float(j))
	if gec:
		for i in range(n0, _kisiler.size()):
			var e: Dictionary = _kisiler[i]
			e["servis_n"] = mi
			if is_instance_valid(e["n"]):
				(e["n"] as Node3D).visible = false


# v349: saati gelen gizli servisi yolun gerisinden başlatır.
func _gelis_tik(h: float) -> void:
	for n in _parca:
		if not is_instance_valid(n) or not (n is Node3D) or not (n as Node).has_meta("gel_h"):
			continue
		var gh: float = float((n as Node).get_meta("gel_h"))
		if h < gh:
			continue
		(n as Node).remove_meta("gel_h")
		var p3: Vector3 = (n as Node3D).position
		_gelen.append({"n": n, "p1": Vector2(p3.x, p3.z), "t": 0.0})
		_gelen_yerles(n, Vector2(p3.x, p3.z), GELIS_SN)
		(n as Node3D).visible = true


func _gelen_yerles(n: Node3D, p1: Vector2, kalan: float) -> void:
	var yol: float = 0.7 * kalan * kalan                 # yavaşlayarak yanaşma (başta ~17 m geride)
	var p: Vector2 = p1 - _r * yol
	n.position = Vector3(p.x, TR.at(p.x, p.y), p.y)


func _gelen_adim(delta: float) -> void:
	var kalan: Array = []
	for g in _gelen:
		var n = g["n"]
		if n == null or not is_instance_valid(n):
			continue
		var t: float = float(g["t"]) + delta
		g["t"] = t
		_gelen_yerles(n, g["p1"], maxf(GELIS_SN - t, 0.0))
		if t < GELIS_SN:
			kalan.append(g)
			continue
		if (n as Node).has_meta("kapi"):
			_kapilar.append((n as Node).get_meta("kapi"))    # çocuk akışı artık bu kapıya
		for e in _kisiler:
			if e.has("servis_n") and e["servis_n"] == n:
				e.erase("servis_n")
				if is_instance_valid(e["n"]):
					(e["n"] as Node3D).visible = true
	_gelen = kalan


func _kisi(model: String, tip: String, p: Vector2, bak: Vector2, kip: String, sd: float) -> void:
	if not _yurunur(p) and _tt(p) != 5:
		return
	var d: Dictionary = _model(model)
	if d.is_empty():
		return
	var n: Node3D = d["n"]
	n.position = Vector3(p.x, _zemin(p), p.y)
	_yon(n, bak)
	if tip == "sofor" or tip == "hostes":
		n.set_meta("servis", true)
	_kisiler.append({"d": d, "n": n, "tip": tip, "p": p, "kip": kip, "sd": sd})
	if tip == "veli" or tip == "veli_g":
		SEM.tak(n, int(sd * 13.0) + int(p.x * 3.0), w)   # v281 yağmurda şemsiyeli veliler


func _satici(tip: String, p: Vector2, rr: RandomNumberGenerator) -> void:
	if not _yurunur(p) or not _yurunur(p - _f * 1.0):
		return
	var arac: Node3D = _araba(tip)
	arac.position = Vector3(p.x, _zemin(p), p.y)
	_yon(arac, -_f)
	add_child(arac)
	_parca.append(arac)
	var sp: Vector2 = p + _f * 0.9
	_kisi("yaya_esnaf_2" if tip == "cigkofte" else "yaya_amca_1", tip, sp, -_f, "sat", 5.0 + rr.randf() * 3.0)
	# arabanın önünde 0-2 müşteri çocuk
	if Game.hour() >= ZIL:
		var m: int = rr.randi() % 3
		for i in range(m):
			var cp: Vector2 = p - _f * 1.1 + _r * (float(i) * 0.7 - 0.35)
			_kisi("ogrenci" if _lise else "yaya_afacan_%d" % (1 + rr.randi() % 3), "musteri", cp, _f, "dur" if i > 0 else "konus", 7.0 + float(i))


# Satıcı arabası: çiğköfte (camlı tezgâh, kırmızı tente, tabela) / pamuk şeker (makine kazanı, pembe toplar).
func _araba(tip: String) -> Node3D:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var demir: Color = Color(0.35, 0.36, 0.38, 1.0)
	VM.box(st, Vector3(0, 0.85, 0), Vector3(1.3, 0.1, 0.7), Color(0.85, 0.85, 0.83, 1.0))
	VM.box(st, Vector3(0, 0.5, 0), Vector3(1.25, 0.6, 0.65), Color(0.82, 0.2, 0.15, 1.0) if tip == "cigkofte" else Color(0.95, 0.75, 0.82, 1.0))
	for sx in [-0.5, 0.5]:
		VM.box(st, Vector3(sx, 0.17, 0.32), Vector3(0.05, 0.34, 0.34), Color(0.12, 0.12, 0.12, 1.0))   # tekerlek
	VM.box(st, Vector3(0.0, 0.85, -0.55), Vector3(1.2, 0.04, 0.04), demir)                          # itme kolu
	if tip == "cigkofte":
		VM.box(st, Vector3(0, 1.05, 0.05), Vector3(1.1, 0.3, 0.5), Color(0.75, 0.85, 0.9, 1.0))     # camlı tezgâh
		for k in 5:
			VM.box(st, Vector3(-0.4 + 0.2 * float(k), 0.95, 0.05), Vector3(0.12, 0.06, 0.25), Color(0.62, 0.22, 0.12, 1.0))
		for sx in [-0.6, 0.6]:
			VM.box(st, Vector3(sx, 1.4, 0.0), Vector3(0.04, 1.1, 0.04), demir)
		VM.box(st, Vector3(0, 1.98, 0.0), Vector3(1.4, 0.06, 0.9), Color(0.85, 0.12, 0.1, 1.0))     # tente
	else:
		VM.box(st, Vector3(0, 1.05, 0.0), Vector3(0.6, 0.3, 0.6), Color(0.8, 0.8, 0.82, 1.0))       # kazan
		VM.box(st, Vector3(0.0, 1.5, 0.0), Vector3(0.04, 0.9, 0.04), demir)
		for k in 7:
			var a: float = float(k) * TAU / 7.0
			VM.box(st, Vector3(cos(a) * 0.3, 1.75 + 0.12 * float(k % 2), sin(a) * 0.3), Vector3(0.22, 0.22, 0.22),
				Color(0.98, 0.7, 0.85, 1.0) if k % 3 != 0 else Color(0.97, 0.97, 0.98, 1.0))
	st.generate_normals()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 70.0
	var lb: Label3D = Label3D.new()
	lb.font = FONT
	lb.text = "ÇİĞ KÖFTE\nDürüm 70 TL" if tip == "cigkofte" else "PAMUK ŞEKER\n30 TL"
	lb.font_size = 40
	lb.pixel_size = 0.005
	lb.outline_size = 8
	lb.modulate = Color(1.0, 0.95, 0.7)
	lb.position = Vector3(0.0, 2.25 if tip == "cigkofte" else 2.2, 0.0)
	lb.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	lb.visibility_range_end = 40.0
	mi.add_child(lb)
	return mi


# Servis minibüsü: beyaz uzun gövde, yan sarı şerit, cam bandı, tavanda sarı "OKUL TAŞITI" levhası (önü −Z).
func _minibus_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wd: float = 2.0
	var l: float = 6.0
	var beyaz: Color = VM.WHITE
	var sari: Color = Color(0.98, 0.78, 0.1, 0.5)
	VM.box(st, Vector3(0, 0.95, 0.3), Vector3(wd, 1.2, l - 0.6), beyaz)
	VM.box(st, Vector3(0, 0.8, -2.6), Vector3(wd - 0.04, 0.9, 0.6), beyaz)                         # kaput
	VM.box(st, Vector3(0, 0.95, 0.3), Vector3(wd + 0.02, 0.22, l - 0.62), sari)                    # yan şerit
	VM.box(st, Vector3(0, 1.95, 0.3), Vector3(wd, 0.8, l - 0.6), VM.GLASS)                         # cam bandı
	VM.box(st, Vector3(0, 2.5, 0.3), Vector3(wd, 0.32, l - 0.6), beyaz)                            # tavan
	for i in 6:
		VM.box(st, Vector3(0, 1.95, -2.0 + float(i) * 1.0), Vector3(wd + 0.01, 0.8, 0.09), beyaz)
	VM.box(st, Vector3(0, 2.82, 0.0), Vector3(1.4, 0.3, 0.12), sari)                               # tavan levhası
	VM.box(st, Vector3(0, 2.7, 0.0), Vector3(0.1, 0.1, 0.1), VM.TRIM)
	VM.box(st, Vector3(0, 0.45, -2.92), Vector3(wd + 0.04, 0.22, 0.1), VM.TRIM)                     # tampon
	VM.box(st, Vector3(0, 0.45, l / 2.0 + 0.32), Vector3(wd + 0.04, 0.22, 0.1), VM.TRIM)
	for sx in [-0.72, 0.72]:
		VM.box(st, Vector3(sx, 0.95, -2.92), Vector3(0.3, 0.16, 0.04), VM.HEAD)
		VM.box(st, Vector3(sx, 1.1, l / 2.0 + 0.32), Vector3(0.16, 0.3, 0.04), VM.TAIL)
	VM.box(st, Vector3(0, 1.6, l / 2.0 + 0.31), Vector3(1.0, 0.25, 0.02), sari)                    # arka "OKUL TAŞITI" bandı
	VM._wheels(st, wd / 2.0 - 0.08, [-1.9, 1.9], 0.38)
	return st.commit()


# ---------- öğrenci akışı ----------
func _cocuk_adim(delta: float) -> void:
	if _aktif == "":
		return
	var h: float = Game.hour()
	var akis: bool = not _kapilar.is_empty() and ((_faz == "cikis" and h >= ZIL and h < 16.3) or (_faz == "giris" and h < 8.5))
	if akis and _cocuklar.size() < COCUK_EN_COK and _rng.randf() < delta * 1.4:
		_cocuk_dogur()
	var kalan: Array = []
	for c in _cocuklar:
		var n: Node3D = c["n"]
		if not is_instance_valid(n):
			continue
		var s: float = float(c["s"]) + float(c["v"]) * delta
		var a: Vector2 = c["a"]
		var b: Vector2 = c["b"]
		var L: float = maxf(a.distance_to(b), 0.01)
		if s >= L:
			n.queue_free()                       # servise bindi / okula girdi
			continue
		c["s"] = s
		var p: Vector2 = a.lerp(b, s / L)
		n.position = Vector3(p.x, _zemin(p), p.y)
		KR.poz(c["d"], "yuru", _an, float(c["sd"]))
		kalan.append(c)
	_cocuklar = kalan


func _cocuk_dogur() -> void:
	var kapi: Vector2 = _kapilar[_rng.randi() % _kapilar.size()]
	var okul: Vector2 = _a + _f * 1.9 + _r * _rng.randf_range(-1.0, 1.0)    # kapı önü (cepheden ~1 m)
	var a: Vector2 = okul if _faz == "cikis" else kapi
	var b: Vector2 = kapi if _faz == "cikis" else okul
	var ad: String = "ogrenci" if _lise else "yaya_afacan_%d" % (1 + _rng.randi() % 3)
	var d: Dictionary = _model(ad)
	if d.is_empty():
		return
	var n: Node3D = d["n"]
	n.position = Vector3(a.x, _zemin(a), a.y)
	_yon(n, b - a)
	_cocuklar.append({"d": d, "n": n, "a": a, "b": b, "s": 0.0, "v": _rng.randf_range(1.1, 1.9), "sd": _rng.randf() * 10.0})


# ---------- etkileşim ----------
func _yakin() -> Dictionary:
	if not ENABLED or w == null or w.main == null or bool(w.main.car.driving) or _aktif == "":
		return {}
	if _icerde():
		return {}
	var me: Vector2 = w.main.player.position / PX
	var en: Dictionary = {}
	var bd: float = 2.0
	for k in _kisiler:
		if not AD.has(String(k["tip"])) or not is_instance_valid(k["n"]) or k.has("servis_n"):
			continue
		var dd: float = (k["p"] as Vector2).distance_to(me)
		if dd < bd:
			bd = dd
			en = k
	return en


func hud_prompt() -> Dictionary:
	if _cip_yakin():
		return {"prompt": "Okul kapısına çift sıra yanaşmış siyah cip", "prompt_sub": "E: tutanak · korna çal", "prompt_key": "E"}
	var k: Dictionary = _yakin()
	if k.is_empty():
		return {}
	return {"prompt": String(AD.get(String(k["tip"]), "")), "prompt_sub": "E: konuş", "prompt_key": "E"}


func key_e() -> bool:
	if _cip_yakin():
		w.main.menu.open("Siyah cip servislerin önünü kesmiş, dörtlüleri yanıyor; camlar o kadar koyu ki içi boş mu dolu mu belli değil. Arkasında üç araç kuyruk olmuş.", [
			{"t": "Tutanak: okul önünde çift sıra park", "cb": _cip_tutanak},
			{"t": "Kornaya bas, sahibini çağır", "cb": _cip_korna},
		])
		return true
	var k: Dictionary = _yakin()
	if k.is_empty():
		return false
	var tip: String = String(k["tip"])
	var ops: Array = [{"t": "Sohbet et", "cb": _sohbet.bind(tip)}]
	match tip:
		"sofor":
			ops.append({"t": "Denetim: servis izin belgesi ve park yeri", "cb": _denetim.bind(tip)})
		"cigkofte":
			ops.push_front({"t": "Bir dürüm al (70 TL, +6 enerji)", "cb": _al.bind(70, 6, "Acılı dürüm, yanında nar ekşisi. Okul çıkışı kalabalığında ayakta yedin; tam istediğin gibi.")})
			ops.append({"t": "Denetim: seyyar satıcı ruhsatı", "cb": _denetim.bind(tip)})
		"veli":
			ops.append({"t": "\"Kapının önüne çift sıra park var\" şikâyetini dinle", "cb": _veli_sikayet})
		"pamuk":
			ops.push_front({"t": "Pamuk şeker al (30 TL, +2 enerji)", "cb": _al.bind(30, 2, "Pembe bir bulut aldın. Üniformayla pamuk şeker yemek itibarı sarsar mı? Çocuklar el salladı, sarsmadı.")})
			ops.append({"t": "Denetim: seyyar satıcı ruhsatı", "cb": _denetim.bind(tip)})
	w.main.menu.open(String(AD.get(tip, tip)), ops)
	return true


func _sohbet(tip: String) -> void:
	Game.advance_minutes(3)
	var l: Array = SOZ.get(tip, ["\"Kolay gelsin.\""])
	Game.toast.emit(String(l[_rng.randi() % l.size()]))


func _al(fiyat: int, enerji: int, txt: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cebinde %d TL yok. Çocuklar sana acıyarak baktı." % fiyat)
		return
	Game.money -= fiyat
	Game.energy = mini(100, Game.energy + enerji)
	Game.advance_minutes(4)
	Game.stats_changed.emit()
	Game.toast.emit("%s (−%d TL, +%d enerji)" % [txt, fiyat, enerji])


func _denetim(tip: String) -> void:
	Game.advance_minutes(6)
	Game.stat("denetim")
	var anahtar: String = "okul_den_%s_%d_%d" % [tip, int(_okul.get("id", 0)), Game.day]
	if Game.flags.has(anahtar):
		Game.toast.emit("Bugün zaten denetledin. Seni görünce belgeleri kendiliğinden uzattı.")
		return
	Game.flags[anahtar] = true
	var sans: float = fposmod(float(int(_okul.get("id", 0)) * 13 + Game.day * 7 + tip.length()) * 0.618, 1.0)
	if sans > 0.4:
		var iyi: Dictionary = {"sofor": "Servis izin belgesi, araç muayenesi, rehber personel kartı tamam. Hostes abla dosyayı senden önce açtı.",
			"cigkofte": "Seyyar satıcı belgesi geçerli, eldivenli çalışıyor. \"Çocuklara satıyoruz abi, temizlik şart.\"",
			"pamuk": "Belge geçerli, makine temiz. Pamuk şekerci sana ufak bir pembe bulut ikram etti; nezaketen reddettin."}
		Game.toast.emit(String(iyi.get(tip, "Belgeler tamam.")))
		return
	Game.stat("ceza")
	Game.amir += 1
	Game.esnaf -= 1
	Game.stats_changed.emit()
	var kot: Dictionary = {"sofor": "Servis aracı otobüs durağına çift sıra park etmiş, izin belgesinin süresi geçen ay dolmuş. Tutanak tuttun; şoför \"Çocuklar bekliyor abi\" dedi, haklıydı da. (Amir +1)",
		"cigkofte": "Ruhsat yok, tezgâh okul kapısına üç metre. Tutanak tuttun; çocuklar seni yuhaladı. Zabıtalık zor zanaat. (Amir +1)",
		"pamuk": "Ruhsat yok, makinenin kablosu okulun bahçe prizinden geliyor. Tutanak tuttun. Müdür yardımcısı pencereden alkışladı. (Amir +1)"}
	Game.toast.emit(String(kot.get(tip, "Tutanak tuttun. (Amir +1)")))


func _veli_sikayet() -> void:
	Game.advance_minutes(4)
	var k: String = "okul_veli_%d_%d" % [int(_okul.get("id", 0)), Game.day]
	if Game.flags.has(k):
		Game.toast.emit("Veli: \"Söyledim ya, siz de not aldınız. Bir daha anlatayım mı? Anlatayım.\" Aynı hikâye, daha uzun.")
		return
	Game.flags[k] = true
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit("\"Her gün aynı siyah cip okul kapısına yanaşıyor, dörtlüleri yakıyor, 'iki dakika' diyor, yirmi dakika. Plakası şu...\" Not aldın; veliler arkandan 'nihayet' diye fısıldadı. Yarın kapıya bir bakarsın. (Vicdan +1)")
