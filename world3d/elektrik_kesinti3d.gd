extends Node3D
# v245 Olay (detay-gecesi §3 "elektrik kesintisinde sokak karanlığı"): Mahallede elektrik kesintisi.
#  * Günlerin ~%40'ında akşam 18.30-22.30 arası bir anda, oyuncunun çevresinde (yarıçap ~110 m) elektrik gider;
#    35-80 oyun dakikası sürer. Yarısı planlı: aynı gün 10.00'da "BOĞAZDAŞ" (kurgusal dağıtım şirketi) SMS'i gelir.
#  * Karanlık: bina pencereleri, vitrinler ve sokak lambası başları söner (city.gdshader `kesinti_c/kesinti_r`),
#    pencerelerin birkaçında titreyen mum / şarjlı lamba ışığı kalır. Lamba ışık havuzu (atmosphere3d), ışık konisi,
#    lamba parıltısı ve ıslak asfalt lamba şeridi o karolarda kurulmaz (`karanlik_karo()` tek satırlık kanca).
#  * Merkeze en yakın bakkal/esnafın önünde jeneratör: gürültülü kutu + egzoz dumanı + kapıda sıcak ışık; önünde
#    uzatma kablosuna telefonlarını takmış 2-4 komşu. E: telefonunu şarj et / şarj sırasını düzenle (Vicdan +1) /
#    jeneratör gürültü-egzoz uyarısı (Amir +1, Vicdan −1) / arıza hattını ara (bir kez: kesinti 10 dk kısalır).
#  * Elektrik gelince mahalleden toplu "Oleeey!" (toast).
#  * v254: akşam kesintisi olmayan günlerin ~%22'sinde GÜNDÜZ kesintisi (09.30-14.00 arası başlar, 45-120 dk; %70 planlı,
#    SMS sabah 08.00'de). Gündüz pencere ışığı zaten yok; trafik ışıkları söner, jeneratörlü bakkal + arıza ekibi gelir,
#    balkona fenerli komşu çıkmaz; şikâyetler buzdolabı, modem, çay ocağı, berberin makinesi üstüne.
#    Ayrıca gece kesintisinde kesinti alanındaki dükkân tabelaları, vitrin ışığı lekeleri ve ıslak asfalttaki vitrin/neon
#    yansıması da söner (jeneratörlü dükkân hariç; `tabela_sonuk()` kancası: night_detail3d, islak_yansima3d).
# KAPATMA: ENABLED = false → kesinti hiç olmaz, kancalar her zaman false döner. Yalnız gündüz kesintisi: GUNDUZ = false;
#   yalnız tabelaların sönmesi: TABELA = false.

const ENABLED: bool = true
const KR = preload("res://world3d/karakter3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR3 = preload("res://world3d/terrain3d.gd")
const PX: float = 8.0
const YARICAP_M: float = 110.0
const OLASILIK: float = 0.4
const KOMSU: Array = ["yaya_genc_1", "yaya_teyze_1", "yaya_amca_2", "beyaz_yaka_kadin", "yaya_asosyal_1", "yaya_teyze_3", "yaya_amca_1"]
const ESNAF_C: Array = ["market", "esnaf", "kahve", "yemek"]

static var AKTIF: bool = false
static var MERKEZ: Vector2 = Vector2.ZERO          # metre (dünya x, z)
static var YARICAP: float = 0.0
static var JEN: Dictionary = {}                 # v249: jeneratörlü dükkânın çerçevesi {a, f, r} (kesinti_ek3d arıza aracı)
static var PLANLI: bool = false
static var GUNDUZ_K: bool = false               # v254: şu anki kesinti gündüz mü (kesinti_ek3d balkon fenerlerini atlar)
const GUNDUZ: bool = true                       # v254 gündüz kesintisi
const GUNDUZ_P: float = 0.22
const TABELA: bool = true                       # v254 kesintide tabela/vitrin sönmesi
const GUNDUZ_BASLA: Array = [
	"Elektrik gitti. Gündüz olduğu için kimse fark etmedi; ta ki berberin makinesi yarım sakalda susana kadar. Müşteri: \"Abi, ben böyle mi çıkacağım?\"",
	"Pat! Bakkalın dondurma dolabının vızıltısı kesildi. Kahvehanede çaycı semaverin başında dondu: \"Tüpe geçiyorum, kimse panik yapmasın!\"",
	"Elektrik kesildi. Sokaktaki bütün apartmanlardan aynı anda kombi \"bip\"ledi, aynı anda üç çocuk \"İnternet gitti!\" diye bağırdı.",
]
const GUNDUZ_ARA: Array = [
	"Balkondan bir teyze: \"Buzdolabını açmayın! Kimse açmasın! Dondurucudaki köfteler bayrama kadar idare edecek!\"",
	"Bir genç kapının önünde: \"Online sınavım vardı! Hocaya 'elektrik gitti' desem, 'herkes böyle diyor' diyecek.\"",
	"Fırıncı kapıda: \"Taş fırın odunla, bizi elektrik kesmez!\" Ama ekmek kesme makinesi elektrikli; ekmekler bugün bıçakla.",
]
const GUNDUZ_BITIS: Array = [
	"Elektrik geldi! Yirmi buzdolabı birden homurdandı, berberin makinesi kaldığı yerden vızıldadı, müşteri derin bir nefes aldı.",
	"Elektrik geldi. Modem ışıklarının yeşile dönmesini bütün mahalle pencereden izledi; sonra herkes aynı anda \"Geldi!\" diye bağırdı.",
]

const BASLA: Array = [
	"Bir anda bütün sokak karardı. Buzdolabı motorları aynı anda sustu; ardından bütün apartmanlardan aynı soru yükseldi: \"Bizde de mi gitti?\"",
	"Pat! Işıklar gitti. Karşı balkondan biri: \"Dizinin tam en heyecanlı yerinde!\" Bütün mahalle aynı dizinin aynı sahnesinde kalmış.",
	"Elektrik kesildi. Sokakta bir anlık sessizlik, sonra yirmi telefonun feneri aynı anda yandı. Mahalle bir konser alanına döndü.",
]
const ARA: Array = [
	"Karanlıkta biri: \"Bizimkiler mum arıyor, kibrit de mumun yanındaymış, mum da karanlıkta.\"",
	"Yan apartmandan: \"Anne, modem gitti!\" — \"Ben ne yapayım oğlum, BOĞAZDAŞ'a söyle!\"",
	"Bir teyze balkondan seslendi: \"Bakkal Cemal'in jeneratörü var, ama dondurmayı ona sakladı, telefonları değil!\"",
]
const PLANLI_SMS: String = "SMS — BOĞAZDAŞ: Sayın abonemiz, planlı bakım çalışması nedeniyle bugün %s - %s saatleri arasında mahallenizde elektrik kesintisi yapılacaktır. Anlayışınız için teşekkür ederiz. (Mumunuzu hazırlayın.)"
const BITIS: Array = [
	"Elektrik geldi! Bütün mahalleden aynı anda \"Oleeey!\" sesi yükseldi; ardından yirmi buzdolabı birden homurdandı.",
	"Işıklar yandı. Bir saniye sessizlik, sonra bütün televizyonlar aynı dizinin aynı sahnesinden devam etti.",
]
const SARJ: Array = [
	"Telefonunu uzatma kablosuna taktın. Yüzde 4'ten 11'e çıktı. Bu sırada bakkal Cemal sana mahallenin son on yılını anlattı.",
	"Şarj ederken bir teyze sana çay getirdi, bir genç powerbank'ini ödünç verdi, bir amca da 1999 depremi kesintisini anlattı. Telefon yüzde 9.",
]
const DUZEN: Array = [
	"\"Sıra var arkadaşlar, beşer dakika!\" Bir anda herkes sıraya girdi; bir genç kendi priziyle iki telefon taktığını itiraf etti. Mahalle demokrasisi kuruldu. (Vicdan +1)",
	"Uzatma kablosunu yeniden düzenledin: önce yaşlılar, sonra işten arayacak olanlar, en son \"oyun oynayan\". Kimse itiraz edemedi. (Vicdan +1)",
]
const ARIZA: Array = [
	"Arıza hattını aradın. \"Elektrik kesintisi için 1'e, elektrik kesintisi için 2'ye...\" Yirmi dakika bekleme müziği: hep aynı on saniyelik keman. Sonunda: \"Ekiplerimiz bölgede.\" Bölge neresi, söylemediler.",
	"Arıza hattı: \"Kaydınız alınmıştır.\" Arkadan bir ses: \"Bu 47. kayıt abi.\" Ama zabıta aradı diye bir ekip daha yönlendirildi galiba.",
]

var w = null
var _mat: StandardMaterial3D = null
var _duman_mat: StandardMaterial3D = null
var _root: Node3D = null
var _t: float = 0.0
var _an: float = 0.0
var _gun: int = -1
var _bas_dk: int = -1                       # günün dakikası olarak başlangıç (-1 = bugün yok)
var _sure_dk: int = 0
var _planli: bool = false
var _gunduz: bool = false                   # v254
var _sms_atildi: bool = false
var _bitis_abs: int = -1                    # Game.abs_minute() cinsinden bitiş
var _bolge: String = ""
var _ara_atildi: bool = false
var _kisiler: Array = []                    # [d, kip, sd]
var _jen: Vector2 = Vector2(1e9, 1e9)       # jeneratör yeri (m)
var _isik: OmniLight3D = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


# Lamba tarayıcıları için tek satırlık kanca: (tx, ty) karosu kesinti alanında mı?
static func karanlik_karo(tx: int, ty: int) -> bool:
	if not AKTIF:
		return false
	return Vector2(float(tx) * 6.0 + 3.0, float(ty) * 6.0 + 3.0).distance_to(MERKEZ) < YARICAP


static func karanlik(p: Vector2) -> bool:
	return AKTIF and p.distance_to(MERKEZ) < YARICAP


# v254: (x, z) metre noktasındaki dükkân tabelası kesintide sönük mü (jeneratörlü dükkân yanar).
static func tabela_sonuk(p: Vector2) -> bool:
	if not TABELA or not AKTIF or p.distance_to(MERKEZ) >= YARICAP:
		return false
	if not JEN.is_empty() and p.distance_to(JEN["a"] as Vector2) < 5.0:
		return false
	return true


func setup(world) -> void:
	w = world
	AKTIF = false
	GUNDUZ_K = false
	JEN = {}
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_duman_mat = StandardMaterial3D.new()
	_duman_mat.vertex_color_use_as_albedo = true
	_duman_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_duman_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_duman_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_rng.seed = 7741


func _icerde() -> bool:
	return w.mekan != null and bool(w.mekan.inside)


func _gun_plani() -> void:
	_gun = Game.day
	_sms_atildi = false
	_ara_atildi = false
	var r: RandomNumberGenerator = RandomNumberGenerator.new()
	r.seed = Game.day * 7919 + 131
	_gunduz = false
	if r.randf() >= OLASILIK or Game.day <= 1:
		_bas_dk = -1
		if GUNDUZ and Game.day > 1 and r.randf() < GUNDUZ_P:
			_gunduz = true
			_bas_dk = 9 * 60 + 30 + r.randi() % 270
			_sure_dk = 45 + r.randi() % 76
			_planli = r.randf() < 0.7
		return
	_bas_dk = 18 * 60 + 30 + r.randi() % 240
	_sure_dk = 35 + r.randi() % 46
	_planli = r.randf() < 0.5


func _saat_yaz(dk: int) -> String:
	var m: int = posmod(dk, 1440)
	return "%02d.%02d" % [m / 60, m % 60]


func _process(delta: float) -> void:
	if w == null or w.main == null:
		return
	_an += delta
	for k in _kisiler:
		KR.poz(k[0], String(k[1]), _an, float(k[2]))
	if _isik != null and is_instance_valid(_isik):
		_isik.light_energy = 1.3 + 0.12 * sin(_an * 23.0) + 0.08 * sin(_an * 7.0)
	_t -= delta
	if _t > 0.0:
		return
	_t = 1.0
	if Game.day != _gun:
		if AKTIF:
			_bitir(false)
		_gun_plani()
	var dk: int = int(Game.hour() * 60.0)
	if _bas_dk < 0:
		return
	if _planli and not _sms_atildi and dk >= (480 if _gunduz else 600) and dk < _bas_dk:
		_sms_atildi = true
		var sms: String = PLANLI_SMS % [_saat_yaz(_bas_dk), _saat_yaz(_bas_dk + _sure_dk)]
		if _gunduz:
			sms = sms.replace("(Mumunuzu hazırlayın.)", "(Buzdolabınızı açmayın.)")
		Game.toast.emit(sms)
	if AKTIF:
		if Game.region != _bolge or Game.abs_minute() >= _bitis_abs:
			_bitir(Game.region == _bolge)
			_bas_dk = -1
			return
		_shader(YARICAP)
		if not _ara_atildi and Game.abs_minute() >= _bitis_abs - _sure_dk + 6 and not _icerde():
			_ara_atildi = true
			var ara: Array = GUNDUZ_ARA if _gunduz else ARA
			Game.toast.emit(String(ara[_rng.randi() % ara.size()]))
		return
	if dk >= _bas_dk and dk < _bas_dk + _sure_dk and not _icerde() and not bool(w.main.car.driving):
		_basla(_bas_dk + _sure_dk - dk)


func _shader(r: float) -> void:
	if w.city == null or w.city.get("material") == null:
		return
	var m = w.city.material
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("kesinti_c", MERKEZ)
		(m as ShaderMaterial).set_shader_parameter("kesinti_r", r)


func _basla(kalan_dk: int) -> void:
	var pm: Vector2 = w.main.player.position / PX
	var aci: float = _rng.randf() * TAU
	MERKEZ = pm + Vector2(cos(aci), sin(aci)) * _rng.randf_range(10.0, 35.0)
	YARICAP = YARICAP_M
	AKTIF = true
	_bolge = String(Game.region)
	PLANLI = _planli
	GUNDUZ_K = _gunduz
	_bitis_abs = Game.abs_minute() + maxi(kalan_dk, 5)
	_shader(YARICAP)
	if _planli:
		Game.toast.emit("Saat tam söylendiği gibi: elektrik gitti. BOĞAZDAŞ ilk kez dakikası dakikasına uydu; mahalle buna kesintiden çok şaşırdı.")
	else:
		var bs: Array = GUNDUZ_BASLA if _gunduz else BASLA
		Game.toast.emit(String(bs[_rng.randi() % bs.size()]))
	_jenerator_kur()


func _bitir(duyur: bool) -> void:
	AKTIF = false
	YARICAP = 0.0
	_shader(0.0)
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	_isik = null
	_kisiler.clear()
	_jen = Vector2(1e9, 1e9)
	JEN = {}
	if duyur:
		var bt: Array = GUNDUZ_BITIS if GUNDUZ_K else BITIS
		Game.toast.emit(String(bt[_rng.randi() % bt.size()]))
	GUNDUZ_K = false


# ---------- jeneratörlü bakkal ----------
func _jenerator_kur() -> void:
	_root = Node3D.new()
	_root.name = "ElektrikKesintisi"
	add_child(_root)
	if w.mekan == null or not w.mekan.has_method("_cerceve"):
		return
	var v: Dictionary = Game.nearest_venue(MERKEZ * PX, YARICAP * 0.8 * PX, func(x: Dictionary) -> bool: return ESNAF_C.has(String(x.get("c", ""))))
	if v.is_empty():
		return
	var c: Dictionary = w.mekan._cerceve(v)
	var a: Vector2 = c["a"]
	var f: Vector2 = c["f"]
	var r: Vector2 = c["r"]
	var jp: Vector2 = a - f * 1.6 + r * 1.2
	_jen = jp
	JEN = {"a": a, "f": f, "r": r}
	var y0: float = TR3.at(jp.x, jp.y)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var o: Vector3 = Vector3(jp.x, y0, jp.y)
	var r3: Vector3 = Vector3(r.x, 0.0, r.y)
	var f3: Vector3 = Vector3(f.x, 0.0, f.y)
	VM.box(st, o + Vector3(0.0, 0.33, 0.0), (r3 * 0.85 + f3 * 0.55).abs() + Vector3(0.0, 0.5, 0.0), Color(0.85, 0.65, 0.1))   # jeneratör gövdesi
	VM.box(st, o + Vector3(0.0, 0.62, 0.0), (r3 * 0.88 + f3 * 0.58).abs() + Vector3(0.0, 0.06, 0.0), Color(0.12, 0.12, 0.12))  # çerçeve
	VM.box(st, o + r3 * 0.2 - f3 * 0.28 + Vector3(0.0, 0.35, 0.0), (r3 * 0.25 + f3 * 0.02).abs() + Vector3(0.0, 0.18, 0.0), Color(0.2, 0.2, 0.22))   # kontrol paneli
	VM.box(st, o - r3 * 0.5 + Vector3(0.0, 0.45, 0.0), Vector3(0.07, 0.07, 0.07) + (r3 * 0.12).abs(), Color(0.3, 0.3, 0.3))   # egzoz
	# uzatma kablosu: jeneratörden kapıya, yerde
	var kap: Vector3 = Vector3(a.x - f.x * 0.4, y0, a.y - f.y * 0.4)
	var ort: Vector3 = (o + kap) * 0.5
	var uz: Vector3 = kap - o
	VM.box(st, ort + Vector3(0.0, 0.02, 0.0), Vector3(absf(uz.x) + 0.03, 0.03, absf(uz.z) + 0.03), Color(0.9, 0.45, 0.1))
	# çoklu priz + telefonlar (kaldırımda, jeneratörün yanında)
	var pz: Vector3 = o + r3 * 1.0 - f3 * 0.3
	VM.box(st, pz + Vector3(0.0, 0.03, 0.0), (r3 * 0.4 + f3 * 0.08).abs() + Vector3(0.0, 0.05, 0.0), Color(0.95, 0.95, 0.95))
	for i in 4:
		VM.box(st, pz + r3 * (float(i) * 0.1 - 0.15) - f3 * 0.18 + Vector3(0.0, 0.01, 0.0), (r3 * 0.07 + f3 * 0.14).abs() + Vector3(0.0, 0.015, 0.0), Color(0.08, 0.08, 0.1))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 80.0
	_root.add_child(mi)
	_root.add_child(_duman(o - r3 * 0.55 + Vector3(0.0, 0.5, 0.0)))
	# dükkân kapısında jeneratörle yanan sıcak ışık (mahallede yanan tek ışık)
	_isik = OmniLight3D.new()
	_isik.omni_range = 8.0
	_isik.omni_attenuation = 1.3
	_isik.light_color = Color(1.0, 0.78, 0.5)
	_isik.light_energy = 1.3
	_isik.shadow_enabled = false
	_isik.position = Vector3(a.x - f.x * 0.9, y0 + 2.6, a.y - f.y * 0.9)
	_root.add_child(_isik)
	# şarj kuyruğu: prizin çevresinde telefonuna bakan komşular + kapıda bakkal
	var adet: int = 2 + _rng.randi() % 3
	for i in adet:
		var kp: Vector2 = jp + r * (1.0 + float(i) * 0.75) - f * (0.9 + 0.35 * float(i % 2))
		_kisi(String(KOMSU[(i + Game.day) % KOMSU.size()]), kp, f + r * 0.3, "tel", float(i) * 1.3)
	_kisi("yaya_esnaf_1", a - f * 0.7 - r * 0.6, -f, "konus", 0.7)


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
	var b: Vector2 = bak.normalized()
	nd.rotation.y = atan2(-b.x, -b.y)
	_kisiler.append([d, kip, sd])


func _duman(p: Vector3) -> CPUParticles3D:
	var pr: CPUParticles3D = CPUParticles3D.new()
	pr.amount = 14
	pr.lifetime = 2.4
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.3, 0.3)
	qm.material = _duman_mat
	pr.mesh = qm
	pr.color = Color(0.35, 0.35, 0.35, 0.45)
	var cr: Curve = Curve.new()
	cr.add_point(Vector2(0.0, 0.4))
	cr.add_point(Vector2(1.0, 2.2))
	pr.scale_amount_curve = cr
	var gr: Gradient = Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 0.8))
	gr.set_color(1, Color(1, 1, 1, 0.0))
	pr.color_ramp = gr
	pr.direction = Vector3(0.0, 1.0, 0.0)
	pr.spread = 20.0
	pr.initial_velocity_min = 0.3
	pr.initial_velocity_max = 0.6
	pr.gravity = Vector3(0.1, 0.15, 0.0)
	pr.local_coords = false
	pr.position = p
	pr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pr.visibility_range_end = 60.0
	return pr


# v249 kesinti_ek3d: arıza ekibiyle tartışma kesintiyi uzatır
func uzat(dk: int) -> void:
	if AKTIF:
		_bitis_abs += dk


# ---------- etkileşim ----------
func _yakin() -> bool:
	if not ENABLED or not AKTIF or w == null or w.main == null or bool(w.main.car.driving) or _icerde():
		return false
	var pm: Vector2 = w.main.player.position / PX
	return pm.distance_to(_jen) < 3.0


func hud_prompt() -> Dictionary:
	if not _yakin():
		return {}
	return {"prompt": "Jeneratörlü bakkal — şarj kuyruğu", "prompt_sub": "E: şarj et · sırayı düzenle · gürültü uyarısı · arıza hattı", "prompt_key": "E"}


func key_e() -> bool:
	if not _yakin():
		return false
	var ops: Array = []
	ops.append({"t": "Telefonunu şarj et (10 dk)", "cb": _sarj})
	if int(Game.flags.get("kesinti_duzen", -1)) != Game.day:
		ops.append({"t": "Şarj sırasını düzenle", "cb": _duzen})
		ops.append({"t": "Jeneratör gürültü/egzoz uyarısı", "cb": _gurultu})
	if int(Game.flags.get("kesinti_ariza", -1)) != Game.day:
		ops.append({"t": "Arıza hattını ara", "cb": _ariza})
	var bas: String = "Mahallede yanan tek ışık bakkalın kapısında. Jeneratör takır takır çalışıyor; uzatma kablosunun ucundaki çoklu prizde dört telefon, başında dört komşu."
	if GUNDUZ_K:
		bas = "Mahallede çalışan tek dolap bakkalın dondurma dolabı. Jeneratör takır takır; kapıdaki çoklu prizde üç telefon, bir modem ve berberden ödünç gelmiş tıraş makinesi şarjda."
	w.main.menu.open(bas, ops)
	return true


func _sarj() -> void:
	Game.advance_minutes(10)
	Game.toast.emit(String(SARJ[_rng.randi() % SARJ.size()]))


func _duzen() -> void:
	Game.flags["kesinti_duzen"] = Game.day
	Game.advance_minutes(5)
	Game.vicdan += 1
	Game.stats_changed.emit()
	Game.toast.emit(String(DUZEN[_rng.randi() % DUZEN.size()]))


func _gurultu() -> void:
	Game.flags["kesinti_duzen"] = Game.day
	Game.advance_minutes(3)
	Game.amir += 1
	Game.vicdan -= 1
	Game.stats_changed.emit()
	Game.toast.emit("\"Egzoz kaldırıma veriyor, gürültü de yönetmeliğe aykırı!\" Bakkal: \"Abi dondurmalar eriyor, kapatırsam mahalleye dağıtırım, sen de ye!\" Jeneratörü kapıya doğru çevirdi; duman şimdi dükkânın içine gidiyor. Kural uygulandı. (Amir +1, Vicdan −1)")


func _ariza() -> void:
	Game.flags["kesinti_ariza"] = Game.day
	Game.advance_minutes(4)
	_bitis_abs -= 10
	Game.toast.emit(String(ARIZA[_rng.randi() % ARIZA.size()]))
