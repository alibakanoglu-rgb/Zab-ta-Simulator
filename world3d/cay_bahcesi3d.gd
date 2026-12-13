extends "res://world3d/mekan_ici3d.gd"
# v147 İ2: Açık hava çay bahçesi — adında "Çay Bahçesi" geçen kahve mekânları (Güvercin, Samatya, Moda, Gülhane,
# Cihangir, Kadıköy, Beşiktaş). Referans: art/referans/ic_mekan/cay_bahcesi_1.jpg (perspektif) + cay_bahcesi_plan.jpg.
#  * mekan_ici3d.gd'nin alt sınıfı: kapalı mekânlar aynen üst sınıfa gider; "bahce" tipi burada kurulur.
#    world3d.gd yalnızca bu dosyayı yükler (mekan = cay_bahcesi3d.new()), main/world3d kancaları aynı (inside, fits,
#    cam_fix, key_e, hud_prompt, floor_y).
#  * Kapalı hücre değil: bahçe kapı noktasının BAHCE_Y m ÜSTÜNDE açık bir teras olarak kurulur (yer altında kurulsaydı
#    şehrin binaları güneşi keserdi). Bahçenin üç yanı duvar/bina, bir yanı alçak taş korkuluk; ötesi 4 km'lik deniz
#    düzlemi (water.gdshader, kara dokusu 1x1 "hep su") altındaki şehri tamamen örter. Karşı kıyı: tepe şeridi,
#    yamaçta evler (gece pencereleri), cami silueti; Boğaz'da iki vapur, bahçenin üstünde martılar.
#  * İçeride: 5 çınar (benekli gövde, katmanlı taç), asma çardağı (yaprak + üzüm), çay kulübesi (semaver, tost
#    makinesi, "TAZE ÇAY" levhası), ekose örtülü aile masaları, laptoplu öğrenci masaları, tabureli yaşlı çift
#    masaları, tavla; çınarlar arasında ampul zincirleri ve fenerler (gece yanar), kapıda dökme demir kanatlar.
#    Masa arasında çaycı tepsiyle dolaşır, simitçi ara ara bahçeye girip tur atar, üç kedi gezinir (bazen ayağına gelir).
#  * E: kulübede menü (çay, semaver, tost, tavla, fal, denetim), simitçiden simit/ruhsat, kedi sev, korkulukta manzara,
#    müşterilerle sohbet, kapıda çıkış.
#  * Kıyıdaki shore_life3d çay bahçeleri (rıhtım karolarına süs) ayrı; bu bahçe yerden yüksekte kurulduğu için çakışmaz.
# v322 D-OLAY2 kalan "çay bahçesinde masalara mum": bahçe elektrik kesintisi alanındaysa (EKES.karanlik) ampul
#  zincirleri, fenerler ve kapı lambaları söner; her masada kavanoz içinde bir mum yanar (titreyen küçük ışık),
#  semaver tüpte kaynamaya devam eder. Girişte ve kesinti başlayınca/bitince not. KAPATMA: MUM_ON = false.
# KAPATMA: BAHCE_ENABLED = false → çay bahçeleri eskisi gibi kapıda çay menüsü açar (üst sınıf davranışı değişmez).
#  (Üst sınıfta zaten ENABLED adlı sabit olduğu için burada farklı ad kullanıldı.)

const BAHCE_ENABLED: bool = true
const MUM_ON: bool = true
const EKES_B = preload("res://world3d/elektrik_kesinti3d.gd")
const MUM_MASA: Array = [Vector2(-4.2, 9.2), Vector2(1.2, 7.6), Vector2(3.6, 9.2), Vector2(-4.0, 2.2), Vector2(3.2, 2.2), Vector2(6.0, 2.4),
	Vector2(8.3, 2.6), Vector2(8.4, 5.2), Vector2(-7.8, 2.0), Vector2(-8.6, 8.0), Vector2(-3.6, 13.6), Vector2(0.8, 13.4), Vector2(8.8, 9.0)]
const BAHCE_Y: float = 220.0                 # bahçe zemini (dünya y, m)
const DENIZ_Y: float = -4.0                  # deniz yüzeyi (bahçe zeminine göre)
const ALT_Y: float = -4.6                    # duvarların indiği alt kot
const BX0: float = -10.0
const BX1: float = 10.0
const BD: float = 15.0
const B_ACIK: Array = [7.0, 24.0]
const CINAR: Array = [Vector3(-7.0, 11.6, 1.1), Vector3(-6.6, 4.6, 1.0), Vector3(-2.4, 6.2, 1.15), Vector3(7.0, 6.4, 1.05), Vector3(4.2, 12.9, 0.95)]
# v166: yalnız gerçekten deniz kıyısında olan bahçelerde deniz/vapur/martı var; Gülhane, Güvercin (Yeni Cami) gibi
# park/meydan bahçelerinde yeşil çim, ağaç, mahalle siluetleri ve cami silueti görünür.
const DENIZLI_AD: Array = ["Sahil", "Moda", "Kadıköy", "Beşiktaş", "Cihangir"]
const DENIZ_SOZ: Array = ["Vapur", "vapur", "kıyı", "martı", "Boğaz", "suya", "Martı"]
const PARK_MANZARA: Array = ["Çınarın dalları rüzgârda salındı; yaprak tam çay bardağına düştü. Çaycı \"Demlik hediye\" dedi.",
	"Parkta bir güvercin sürüsü havalandı, üç tanesi hemen dönüp masana kondu. Simit yok diye tek tek yüzüne baktılar.",
	"Uzaktan bir ezan sesi, yakında tavla zarları. İstanbul bu: aynı anda iki ayrı huzur.",
	"Yan masadaki amca tavlada mars oldu, ama \"Zar kötüydü\" diyerek durumu kurtardı."]
const PARK_MANZARA_GECE: Array = ["Park lambaları yandı, çınarın gölgesi taşa uzandı. Bir kedi sessizce masaların altından geçti.",
	"Gece park sakin; bir yerlerden tavla zarı sesi, bir yerlerden \"Mars!\" sesi geliyor.",
	"Ampul zincirleri sallandı, semaver tek bir fokurtu daha attı. Çaycı \"Son çaylar\" diye seslendi."]
const SIMIT_YOL: Array = [Vector2(0.0, 0.6), Vector2(0.0, 4.0), Vector2(-1.0, 8.0), Vector2(-1.4, 11.0), Vector2(-1.6, 13.0),
	Vector2(-0.2, 11.4), Vector2(5.6, 11.6), Vector2(6.0, 7.5), Vector2(5.4, 4.5), Vector2(1.6, 3.6), Vector2(0.0, 0.6)]
const SIMIT_DUR: Array = [2, 4, 7, 9]        # bu duraklarda 3 sn durup bağırır
const B_LAF: Array = ["Çaycı! İki çay: biri açık, biri demli, biri de ablama!", "Vapur geçti, martılar peşinde. Turist yine simit attı.",
	"Bu kedi her gün bizim masaya gelir. Bizim masanın kedisi.", "Anne bir tost daha? — Akşam yemeği var! — Tost yemek değil ki!",
	"Wi-fi şifresi ne abi? — Manzaraya bak kardeşim, manzaraya.", "Hesabı ben ödeyeceğim! — Hayır ben! — (Garson ikisinden de aldı.)",
	"Şu karşıdaki ev bizim teyzenin. Hayır onun yanındaki. Hayır, yanındaki.", "Semaver bitmeden kalkılmaz, adettir.",
	"Bu çınarın gölgesi klimadan iyi, faturası da yok.", "Ödev mi? Yarın. Bugün çay günü."]
const B_SOHBET: Array = ["\"Zabıta bey, bu çınar üç yüz yaşında. Biz geldik gittik, o hep burada.\"",
	"\"Öğrenciyiz abi, bir çayla dört saat ders çalışıyoruz. Garson da alıştı, artık sormuyor.\"",
	"\"Kırk yıldır her pazar buraya geliriz. Önce el ele gelirdik, şimdi baston baston.\"",
	"\"Kedilere karışma zabıta bey, onlar hiçbir müdürlüğe bağlı değil.\"",
	"\"Simitçi geçince haber ver, martılardan önce davranalım.\"",
	"\"Karşı kıyıya bakınca insanın borcu bile hafifliyor. Sonra hesap geliyor.\""]
const MANZARA: Array = ["Vapur düdüğünü çaldı, martılar havalandı. Bir dakika boyunca kimse telefonuna bakmadı.",
	"Karşı kıyıda bir pencere güneşi yansıttı. Biri sana el sallıyor olabilir; sen de salladın, ne olur ne olmaz.",
	"Korkuluğa dayandın. Aşağıda bir balıkçı teknesi dalgada tepsi gibi sallanıyor.",
	"Bir martı korkuluğa kondu, simidine baktı, sana baktı. Pazarlık başladı."]
const MANZARA_GECE: Array = ["Karşı kıyının ışıkları suya düşmüş, her dalgada yeniden diziliyor.",
	"Son vapurlardan biri ışıl ışıl geçti. Güvertede biri çay içiyor; o da sana bakıyordur belki.",
	"Gece Boğaz'dan serin bir rüzgâr geldi, ampul zinciri sallandı. Çaycı \"son çaylar\" diye seslendi."]

var _sea_mat: ShaderMaterial = null
var _pen_mat: StandardMaterial3D = null      # gece yanan pencereler (unshaded, renk gece_k ile açılır)
var _isik_mat: StandardMaterial3D = null     # ampul zinciri / fener camı
var _uz_mat: StandardMaterial3D = null       # uzak kıyı (gölge yok)
var _deniz: bool = true                      # v166: bu bahçe deniz kıyısında mı (manzara ve metinler buna göre)
var _gemiler: Array = []                     # {"n": Node3D, "x", "z", "v", "bati"}
var _martilar: Array = []                    # {"n": Node3D, "c": Vector3, "r", "w", "ph"}
var _kediler: Array = []                     # {"n": Node3D, "p": Vector2, "h": Vector2, "bekle"}
var _simitci: Dictionary = {}                # {"d", "n", "p", "i", "bekle", "gorunur", "dur"}
var _ferry_mesh: ArrayMesh = null
var _mumlar: Array = []                      # v322 {"n": Node3D, "l": OmniLight3D, "ph": float}
var _mum_mat: StandardMaterial3D = null
var _karanlik: bool = false


func setup(wd) -> void:
	super.setup(wd)
	if not ENABLED or not BAHCE_ENABLED:
		return
	_pen_mat = StandardMaterial3D.new()
	_pen_mat.vertex_color_use_as_albedo = true
	_pen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_isik_mat = StandardMaterial3D.new()
	_isik_mat.vertex_color_use_as_albedo = true
	_isik_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_uz_mat = StandardMaterial3D.new()
	_uz_mat.vertex_color_use_as_albedo = true
	_uz_mat.roughness = 0.95
	_sea_mat = ShaderMaterial.new()
	_sea_mat.shader = load("res://world3d/water.gdshader")
	var img: Image = Image.create_from_data(1, 1, false, Image.FORMAT_L8, PackedByteArray([0]))
	_sea_mat.set_shader_parameter("land_tex", ImageTexture.create_from_image(img))


# ---------- tip / saat / giriş ----------
func _deniz_mi(v: Dictionary) -> bool:
	var n: String = String(v.get("n", ""))
	for k in DENIZLI_AD:
		if n.contains(String(k)):
			return true
	var d: String = String(v.get("d", ""))
	return d.contains("Deniz") or d.contains("Boğaz") or d.contains("Rıhtım")


# Deniz yoksa denizle ilgili replikleri ayıkla.
func _uygun(l: Array) -> Array:
	if _deniz:
		return l
	var r: Array = []
	for x in l:
		var ok: bool = true
		for w in DENIZ_SOZ:
			if String(x).contains(String(w)):
				ok = false
				break
		if ok:
			r.append(x)
	return r if not r.is_empty() else l


func _bahce_mi(v: Dictionary) -> bool:
	return ENABLED and BAHCE_ENABLED and String(v.get("c", "")) == "kahve" and String(v.get("n", "")).contains("Çay Bahçesi")


var _b_cache: Dictionary = {}                # mekân id → çay bahçesi mi (her kare 374 mekân taranıyor)


func _tip(v: Dictionary) -> String:
	var id: int = int(v.get("id", -1))
	if not _b_cache.has(id):
		_b_cache[id] = _bahce_mi(v)
	if bool(_b_cache[id]):
		return "bahce"
	return super._tip(v)


func _acik(t: String) -> bool:
	if t != "bahce":
		return super._acik(t)
	var h: float = Game.hour()
	return h >= float(B_ACIK[0]) and h < float(B_ACIK[1])


func gir(v: Dictionary) -> bool:
	if not _bahce_mi(v):
		return super.gir(v)
	if inside or _wd == null or _wd.main == null or bool(_wd.main.car.driving):
		return false
	var pm: Vector2 = _wd.main.player.position / PX
	if pm.distance_to(Game.venue_pos(v) / PX) > KAPI_MESAFE:
		return false
	if not _acik("bahce"):
		Game.toast.emit("%s kapalı. Tabureler masaların üstüne ters dizilmiş, bir kedi kapı demirinin arasından sana bakıyor." % String(v["n"]))
		return false
	_kur(v, "bahce")
	_wd.main.player.position = _dunya(Vector2(0.0, 1.3)) * PX
	_set_inside(true)
	var n: String = String(v["n"])
	_karanlik = _kesinti_mi()
	if _karanlik:
		Game.toast.emit("%s: mahallede elektrik yok. Ampul zincirleri sönük; her masada kavanozda bir mum yanıyor, semaver tüpte fokurduyor. Çaycı: \"Romantik oldu abi, fiyat aynı.\"" % n)
	elif bool(_wd.main.weather.raining):
		Game.toast.emit("%s: yağmurda bile dolu. Çaycı tepsiyi naylonla örtmüş, çınarlar şemsiye yerine geçiyor." % n)
	elif float(_wd.night_k) > 0.5:
		Game.toast.emit(("%s: ampul zincirleri yanmış, karşı kıyının ışıkları suda titriyor. Semaver hâlâ fokurduyor." if _deniz else "%s: ampul zincirleri yanmış, park lambaları çınarların arasından titriyor. Semaver hâlâ fokurduyor.") % n)
	else:
		Game.toast.emit(("%s'ne girdin. Çınar gölgesi, semaverin fokurtusu ve Boğaz'dan gelen vapur düdüğü aynı anda karşıladı." if _deniz else "%s'ne girdin. Çınar gölgesi, semaverin fokurtusu ve tavla zarlarının sesi aynı anda karşıladı.") % n)
	if yasam != null:
		yasam.ziyaret(self)
	return true


# ---------- kurulum ----------
func _kesinti_mi() -> bool:
	return MUM_ON and not _v.is_empty() and EKES_B.karanlik(Game.venue_pos(_v) / PX)


# v322: her masaya kavanozda mum (kesintide görünür).
func _mum_kur() -> void:
	_mumlar.clear()
	if not MUM_ON:
		return
	if _mum_mat == null:
		_mum_mat = StandardMaterial3D.new()
		_mum_mat.albedo_color = Color(1.0, 0.78, 0.4)
		_mum_mat.emission_enabled = true
		_mum_mat.emission = Color(1.0, 0.62, 0.22)
		_mum_mat.emission_energy_multiplier = 2.5
	var kav: StandardMaterial3D = StandardMaterial3D.new()
	kav.albedo_color = Color(0.85, 0.92, 0.95, 0.35)
	kav.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	kav.roughness = 0.1
	var gov: StandardMaterial3D = StandardMaterial3D.new()
	gov.albedo_color = Color(0.96, 0.94, 0.88)
	for i in range(MUM_MASA.size()):
		var m: Vector2 = MUM_MASA[i]
		var n: Node3D = Node3D.new()
		n.position = Vector3(m.x + 0.12, 0.75, m.y - 0.1)
		_root.add_child(n)
		var parc: Array = [[Vector3(0.07, 0.1, 0.07), Vector3(0.0, 0.05, 0.0), kav], [Vector3(0.035, 0.05, 0.035), Vector3(0.0, 0.025, 0.0), gov],
			[Vector3(0.014, 0.025, 0.014), Vector3(0.0, 0.065, 0.0), _mum_mat]]
		for pa in parc:
			var mi: MeshInstance3D = MeshInstance3D.new()
			var bm: BoxMesh = BoxMesh.new()
			bm.size = pa[0]
			mi.mesh = bm
			mi.position = pa[1]
			mi.material_override = pa[2]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.add_child(mi)
		var ol: OmniLight3D = null
		if i % 2 == 0:                               # her iki masadan birinde gerçek ışık (FPS)
			ol = OmniLight3D.new()
			ol.position = Vector3(0.0, 0.15, 0.0)
			ol.omni_range = 2.6
			ol.light_color = Color(1.0, 0.7, 0.4)
			ol.light_energy = 0.0
			ol.shadow_enabled = false
			n.add_child(ol)
		n.visible = false
		_mumlar.append({"n": n, "l": ol, "ph": float(i) * 1.7})


func _kur(v: Dictionary, t: String) -> void:
	if t != "bahce":
		floor_y = DERIN
		acik_hava = false
		super._kur(v, t)
		return
	_bos()
	floor_y = BAHCE_Y
	acik_hava = true
	_v = v
	tip = t
	_deniz = _deniz_mi(v)
	var c: Dictionary = _cerceve(v)
	_a = c["a"]
	_f = c["f"]
	_r = c["r"]
	_rng.seed = int(v.get("id", 0)) * 7919 + Game.day
	_root = Node3D.new()
	add_child(_root)
	var xb: Vector3 = Vector3(_r.x, 0.0, _r.y)
	var zb: Vector3 = Vector3(_f.x, 0.0, _f.y)
	_root.transform = Transform3D(Basis(xb, Vector3.UP, zb), Vector3(_a.x, floor_y, _a.y))
	_x0 = BX0
	_x1 = BX1
	_d = BD
	_h = 9.0
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gl: SurfaceTool = SurfaceTool.new()
	gl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pen: SurfaceTool = SurfaceTool.new()
	pen.begin(Mesh.PRIMITIVE_TRIANGLES)
	var isk: SurfaceTool = SurfaceTool.new()
	isk.begin(Mesh.PRIMITIVE_TRIANGLES)
	var uz: SurfaceTool = SurfaceTool.new()
	uz.begin(Mesh.PRIMITIVE_TRIANGLES)
	_zemin(st)
	_duvarlar(st, pen, gl)
	_sokak(st, pen)
	for e in CINAR:
		var ce: Vector3 = e
		_cinar(st, ce.x, ce.y, ce.z)
	_cardak(st, isk)
	_kulube(st, gl, isk)
	_masalar(st, gl)
	_zincirler(st, isk)
	_cicekler(st)
	if _deniz:
		_kiyi(uz, pen)
	else:
		_park_manzara(uz, pen)
	IM.ayar(_mat, -1000.0)                       # v438: açık havada döşeme teması gölgesi yok
	for pair in [[st, _mat, true], [gl, _glow, false], [pen, _pen_mat, false], [isk, _isik_mat, false], [uz, _uz_mat, false]]:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = (pair[0] as SurfaceTool).commit()
		mi.material_override = pair[1]
		if not bool(pair[2]):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(mi)
	if _deniz:
		var sea: MeshInstance3D = MeshInstance3D.new()
		var pm: PlaneMesh = PlaneMesh.new()
		pm.size = Vector2(4000.0, 4000.0)
		sea.mesh = pm
		sea.material_override = _sea_mat
		sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sea.position = Vector3(0.0, DENIZ_Y, 0.0)
		_root.add_child(sea)
	_soz = Label3D.new()
	_soz.font = FONT
	_soz.font_size = 40
	_soz.pixel_size = 0.0045
	_soz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_soz.outline_size = 10
	_soz.modulate = Color(1.0, 0.97, 0.85)
	_soz.width = 520.0
	_soz.autowrap_mode = TextServer.AUTOWRAP_WORD
	_soz.visible = false
	_root.add_child(_soz)
	_musteriler()
	_isci("yaya_esnaf_2", 8.6, 12.4, PI * 0.5, "dur")
	_garson_kur("cayci", [Vector2(5.9, 11.8), Vector2(2.4, 11.8), Vector2(-1.0, 9.6), Vector2(-5.6, 6.9), Vector2(-2.6, 3.4),
		Vector2(1.8, 4.4), Vector2(6.8, 4.0), Vector2(5.6, 7.0), Vector2(7.9, 9.8), Vector2(5.9, 11.8), Vector2(-0.8, 12.2), Vector2(-5.4, 12.6)])
	_simitci_kur()
	_kedi_kur()
	_mum_kur()
	if _deniz:
		_gemi_kur()
		_marti_kur()
	if yasam != null:
		yasam.basla(self)


func _bos() -> void:
	super._bos()
	_gemiler.clear()
	_martilar.clear()
	_kediler.clear()
	_simitci = {}
	acik_hava = false


# ---------- geometri yardımcıları ----------
func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
	var bb: Vector3 = b
	var cc: Vector3 = c
	if (b - a).cross(c - a).dot(n) < 0.0:
		bb = c
		cc = b
	for p in [a, bb, cc]:
		st.set_color(col)
		st.set_normal(n)
		st.add_vertex(p)


func _q(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	_tri(st, a, b, c, n, col)
	_tri(st, a, c, d, n, col)


# Dikey çokgen prizma (gövde, direk); her yan yüz ayrı renk alabilir (çınar kabuğu benekleri için ren dizisi).
func _prizma(st: SurfaceTool, x: float, z: float, y0: float, y1: float, r0: float, r1: float, col: Color, k: int = 8, ren: Array = []) -> void:
	for i in range(k):
		var a0: float = TAU * float(i) / float(k)
		var a1: float = TAU * float(i + 1) / float(k)
		var am: float = (a0 + a1) * 0.5
		var n: Vector3 = Vector3(cos(am), 0.0, sin(am))
		var cc: Color = col if ren.is_empty() else ren[i % ren.size()]
		_q(st, Vector3(x + cos(a0) * r0, y0, z + sin(a0) * r0), Vector3(x + cos(a1) * r0, y0, z + sin(a1) * r0),
			Vector3(x + cos(a1) * r1, y1, z + sin(a1) * r1), Vector3(x + cos(a0) * r1, y1, z + sin(a0) * r1), n, cc)
		if r1 > 0.001:
			_tri(st, Vector3(x, y1, z), Vector3(x + cos(a0) * r1, y1, z + sin(a0) * r1), Vector3(x + cos(a1) * r1, y1, z + sin(a1) * r1), Vector3.UP, cc)


# Basık küre (çınar tacı, kubbe, çalı): lat x lon dilim, köşe başına hafif renk oynaması.
func _kure(st: SurfaceTool, c: Vector3, r: Vector3, col: Color, lat: int = 5, lon: int = 8, yarim: bool = false) -> void:
	var la: int = lat
	for i in range(la):
		var p0: float = PI * float(i) / float(la)
		var p1: float = PI * float(i + 1) / float(la)
		if yarim and p0 >= PI * 0.5 - 0.001:
			break
		for j in range(lon):
			var t0: float = TAU * float(j) / float(lon)
			var t1: float = TAU * float(j + 1) / float(lon)
			var a: Vector3 = Vector3(sin(p0) * cos(t0), cos(p0), sin(p0) * sin(t0))
			var b: Vector3 = Vector3(sin(p0) * cos(t1), cos(p0), sin(p0) * sin(t1))
			var cq: Vector3 = Vector3(sin(p1) * cos(t1), cos(p1), sin(p1) * sin(t1))
			var d: Vector3 = Vector3(sin(p1) * cos(t0), cos(p1), sin(p1) * sin(t0))
			var n: Vector3 = (a + b + cq + d).normalized()
			var cl: Color = col.darkened(_rng.randf() * 0.14)
			_q(st, c + a * r, c + b * r, c + cq * r, c + d * r, n, cl)


# İki nokta arasında ince yatık şerit (tel, kablo).
func _serit(st: SurfaceTool, a: Vector3, b: Vector3, w: float, col: Color) -> void:
	var dv: Vector3 = b - a
	var yan: Vector3 = Vector3(-dv.z, 0.0, dv.x).normalized() * w * 0.5
	if yan.length() < 0.0001:
		yan = Vector3(w * 0.5, 0.0, 0.0)
	_q(st, a - yan, b - yan, b + yan, a + yan, Vector3.UP, col)
	_q(st, a + Vector3(0, w * 0.5, 0), b + Vector3(0, w * 0.5, 0), b - Vector3(0, w * 0.5, 0), a - Vector3(0, w * 0.5, 0), Vector3(-dv.z, 0.0, dv.x).normalized(), col)


# ---------- bahçe parçaları ----------
# Arnavut kaldırımı (0,5 m taşlar, aralarında koyu derz) + kapıdan denize uzanan açık renk taş yol.
func _zemin(st: SurfaceTool) -> void:
	_b(st, BX0 - 0.4, ALT_Y, -0.3, BX1, -0.02, BD + 0.45, Color(0.32, 0.3, 0.27))
	var tas: Array = [Color(0.55, 0.53, 0.5), Color(0.48, 0.46, 0.43), Color(0.6, 0.57, 0.52), Color(0.52, 0.49, 0.44), Color(0.44, 0.43, 0.42)]
	var nx: int = int((BX1 - BX0) / 0.5)
	var nz: int = int(BD / 0.5)
	for ix in range(nx):
		for iz in range(nz):
			var x0: float = BX0 + float(ix) * 0.5
			var z0: float = float(iz) * 0.5
			var yol: bool = absf(x0 + 0.25) < 1.0
			var c: Color = tas[(ix * 7 + iz * 13 + (ix * iz) % 5) % tas.size()]
			if yol:
				c = Color(0.7, 0.67, 0.6).darkened(float((ix + iz * 3) % 4) * 0.035)
			var ins: float = 0.02 if yol else 0.035
			var y: float = 0.0 if yol else float((ix * 5 + iz * 3) % 4) * 0.006
			_q(st, Vector3(x0 + ins, y, z0 + ins), Vector3(x0 + 0.5 - ins, y, z0 + ins), Vector3(x0 + 0.5 - ins, y, z0 + 0.5 - ins),
				Vector3(x0 + ins, y, z0 + 0.5 - ins), Vector3.UP, c)


func _pencere(st: SurfaceTool, pen: SurfaceTool, eksen: String, sabit: float, u: float, y: float, w: float, h: float, yon: float) -> void:
	# eksen "x": cephe x = sabit düzleminde (u = z); "z": cephe z = sabit (u = x). yon: cephe normali işareti.
	var cer: Color = Color(0.85, 0.82, 0.75)
	var lit: bool = _rng.randf() < 0.4
	var cam: Color = Color(0.16, 0.19, 0.23)
	if eksen == "x":
		_b(st, sabit, y - 0.08, u - w * 0.5 - 0.08, sabit + yon * 0.06, y + h + 0.08, u + w * 0.5 + 0.08, cer)
		if lit:
			_b(pen, sabit + yon * 0.07, y, u - w * 0.5, sabit + yon * 0.08, y + h, u + w * 0.5, Color(1.0, 0.84, 0.55))
		else:
			_b(st, sabit + yon * 0.07, y, u - w * 0.5, sabit + yon * 0.08, y + h, u + w * 0.5, cam)
		_b(st, sabit, y - 0.14, u - w * 0.5 - 0.12, sabit + yon * 0.16, y - 0.08, u + w * 0.5 + 0.12, cer.darkened(0.1))
	else:
		_b(st, u - w * 0.5 - 0.08, y - 0.08, sabit, u + w * 0.5 + 0.08, y + h + 0.08, sabit + yon * 0.06, cer)
		if lit:
			_b(pen, u - w * 0.5, y, sabit + yon * 0.07, u + w * 0.5, y + h, sabit + yon * 0.08, Color(1.0, 0.84, 0.55))
		else:
			_b(st, u - w * 0.5, y, sabit + yon * 0.07, u + w * 0.5, y + h, sabit + yon * 0.08, cam)
		_b(st, u - w * 0.5 - 0.12, y - 0.14, sabit, u + w * 0.5 + 0.12, y - 0.08, sabit + yon * 0.16, cer.darkened(0.1))


# Sol taş duvar, sağ komşu bina, ön duvar + dökme demir kapı, deniz tarafı taş korkuluk + demir parmaklık.
func _duvarlar(st: SurfaceTool, pen: SurfaceTool, gl: SurfaceTool) -> void:
	var tas: Color = Color(0.62, 0.58, 0.5)
	var demir: Color = Color(0.09, 0.09, 0.1)
	# sol: eski taş duvar (taş sıraları renk renk)
	for k in range(int((2.0 - ALT_Y) / 0.4)):
		var y0: float = ALT_Y + float(k) * 0.4
		_b(st, BX0 - 0.4, y0, -0.3, BX0, minf(2.0, y0 + 0.4), BD + 0.45, tas.darkened(float((k * 3) % 4) * 0.05))
	_b(st, BX0 - 0.45, 2.0, -0.3, BX0 + 0.05, 2.12, BD + 0.45, tas.lightened(0.08))
	# sağ: üç katlı komşu bina, bahçeye bakan yüzünde pencereler
	var siva: Color = Color(0.86, 0.78, 0.64)
	_b(st, BX1, ALT_Y, -0.3, BX1 + 8.0, 11.5, BD + 0.45, siva)
	_b(st, BX1 - 0.12, 11.5, -0.4, BX1 + 8.1, 11.75, BD + 0.55, siva.darkened(0.15))
	_b(st, BX1 - 0.03, 0.0, -0.3, BX1, 0.7, BD + 0.45, siva.darkened(0.25))
	for kat in range(3):
		var y: float = 3.4 + float(kat) * 2.9
		var zz: float = 1.4
		while zz < BD - 0.6:
			_pencere(st, pen, "x", BX1, zz, y, 0.9, 1.4, -1.0)
			zz += 2.3
	# ön duvar (kapı iki yanı) + taş babalar + fenerler
	for side in [-1.0, 1.0]:
		var sx: float = side
		var a0: float = 1.75 * sx
		var a1: float = (BX1 if sx > 0.0 else BX0 - 0.4)
		_b(st, minf(a0, a1), 0.0, -0.3, maxf(a0, a1), 0.6, 0.0, tas)
		_b(st, minf(a0, a1), 0.6, -0.3, maxf(a0, a1), 2.2, 0.0, Color(0.9, 0.86, 0.76))
		_b(st, minf(a0, a1), 2.2, -0.34, maxf(a0, a1), 2.3, 0.04, tas.lightened(0.1))
		_b(st, minf(a0, a1), ALT_Y, -0.3, maxf(a0, a1), 0.0, 0.0, tas.darkened(0.2))
		var p0: float = 1.25 * sx
		_b(st, minf(p0, a0), ALT_Y, -0.45, maxf(p0, a0), 2.75, 0.12, tas.lightened(0.05))
		_b(st, minf(p0, a0) - 0.05, 2.75, -0.5, maxf(p0, a0) + 0.05, 2.85, 0.17, tas.darkened(0.1))
		var fx: float = 1.5 * sx
		_b(st, fx - 0.13, 2.85, -0.29, fx + 0.13, 2.9, -0.03, demir)
		_b(gl, fx - 0.1, 2.9, -0.26, fx + 0.1, 3.18, -0.06, Color(1.0, 0.85, 0.55))
		_b(st, fx - 0.14, 3.18, -0.3, fx + 0.14, 3.24, -0.02, demir)
		# açık kapı kanadı (içeri, x = ±1.2 düzleminde)
		var kx: float = 1.2 * sx
		_b(st, kx - 0.025, 0.12, 0.05, kx + 0.025, 0.18, 1.25, demir)
		_b(st, kx - 0.025, 1.0, 0.05, kx + 0.025, 1.05, 1.25, demir)
		_b(st, kx - 0.025, 2.0, 0.05, kx + 0.025, 2.06, 1.25, demir)
		for i in range(10):
			var zb: float = 0.1 + float(i) * 0.12
			_b(st, kx - 0.012, 0.05, zb - 0.012, kx + 0.012, 2.25 + (0.1 if i % 2 == 0 else 0.0), zb + 0.012, demir)
			_b(st, kx - 0.03, 2.25 + (0.1 if i % 2 == 0 else 0.0), zb - 0.03, kx + 0.03, 2.31 + (0.1 if i % 2 == 0 else 0.0), zb + 0.03, demir)
		_blk(kx - 0.06, 0.0, kx + 0.06, 1.3)
	# deniz tarafı: alçak taş korkuluk, demir parmaklık, aşağı inen rıhtım duvarı
	if _deniz:
		_b(st, BX0 - 0.4, ALT_Y, BD, BX1, 0.85, BD + 0.45, tas.lightened(0.04))
		_b(st, BX0 - 0.42, 0.85, BD - 0.03, BX1, 0.93, BD + 0.48, tas.lightened(0.12))
	else:
		_b(st, BX0 - 0.4, ALT_Y, BD, BX1, 0.3, BD + 0.45, tas.lightened(0.04))        # park tarafı: alçak taş set + çim kenarlık
		_b(st, BX0 - 0.42, 0.3, BD - 0.03, BX1, 0.4, BD + 0.48, tas.lightened(0.12))
		_b(st, BX0, 0.4, BD + 0.3, BX1, 0.95, BD + 1.1, Color(0.2, 0.36, 0.18))      # düzgün kesilmiş çit
	var px: float = BX0
	while px <= BX1 + 0.01:
		_b(st, px - 0.025, 0.93, BD + 0.2, px + 0.025, 1.38, BD + 0.25, demir)
		px += 0.25
	_b(st, BX0, 1.34, BD + 0.18, BX1, 1.4, BD + 0.27, demir)
	_b(st, BX0, 1.05, BD + 0.2, BX1, 1.08, BD + 0.25, demir)
	_blk(BX0, BD - 0.1, BX1, BD + 0.5)


# Kapının dışında sokak ve karşısında 5 apartman (kapıdan bakınca şehir sürüyor hissi).
func _sokak(st: SurfaceTool, pen: SurfaceTool) -> void:
	_b(st, -26.0, ALT_Y, -7.0, 26.0, -0.02, -0.3, Color(0.3, 0.29, 0.27))
	var k: int = 0
	var x: float = -26.0
	while x < 26.0:
		_q(st, Vector3(x + 0.03, 0.0, -7.0), Vector3(x + 0.77, 0.0, -7.0), Vector3(x + 0.77, 0.0, -0.3), Vector3(x + 0.03, 0.0, -0.3), Vector3.UP,
			Color(0.42, 0.41, 0.4).darkened(float(k % 3) * 0.05))
		x += 0.8
		k += 1
	_b(st, -26.0, 0.0, -7.0, 26.0, 0.14, -5.6, Color(0.6, 0.58, 0.55))         # karşı kaldırım
	var renk: Array = [Color(0.88, 0.72, 0.55), Color(0.74, 0.8, 0.82), Color(0.9, 0.86, 0.74), Color(0.8, 0.58, 0.5), Color(0.82, 0.84, 0.7)]
	for i in range(5):
		var bx0: float = -26.0 + float(i) * 10.4
		var bx1: float = bx0 + 10.0
		var hh: float = 10.0 + float((i * 7 + int(_v.get("id", 0))) % 4) * 2.0
		var c: Color = renk[(i + int(_v.get("id", 0))) % renk.size()]
		_b(st, bx0, ALT_Y, -15.0, bx1, hh, -7.0, c)
		_b(st, bx0 - 0.1, hh, -15.1, bx1 + 0.1, hh + 0.3, -6.85, c.darkened(0.2))     # saçak
		_b(st, bx0 + 0.2, 0.0, -7.05, bx1 - 0.2, 2.8, -6.98, Color(0.35, 0.33, 0.3))   # dükkân zemini
		_b(st, bx0 + 0.6, 0.3, -6.98, bx1 - 0.6, 2.5, -6.96, Color(0.55, 0.56, 0.58))  # kepenk
		_b(st, bx0 + 0.4, 2.8, -7.0, bx1 - 0.4, 2.9, -6.0, Color(0.75, 0.18, 0.15) if i % 2 == 0 else Color(0.15, 0.35, 0.6))   # tente
		var kat: int = 0
		var y: float = 3.6
		while y + 1.5 < hh:
			var u: float = bx0 + 1.4
			while u < bx1 - 1.0:
				_pencere(st, pen, "z", -7.0, u, y, 1.0, 1.5, 1.0)
				u += 2.4
			_b(st, bx0 + 2.0, y - 0.3, -7.0, bx1 - 2.0, y - 0.22, -6.1, c.darkened(0.3))  # balkon döşemesi
			_b(st, bx0 + 2.0, y - 0.22, -6.15, bx1 - 2.0, y + 0.7, -6.1, Color(0.2, 0.2, 0.22))   # korkuluk
			y += 3.0
			kat += 1


# Çınar: benekli kabuk (yan yüzler ayrı renk), iki dal kolu, katmanlı basık taç; dibinde taş halka.
func _cinar(st: SurfaceTool, x: float, z: float, s: float) -> void:
	var kab: Array = [Color(0.66, 0.64, 0.54), Color(0.47, 0.45, 0.37), Color(0.74, 0.72, 0.62), Color(0.55, 0.55, 0.43), Color(0.62, 0.58, 0.46)]
	_prizma(st, x, z, 0.0, 0.3, 0.85, 0.85, Color(0.6, 0.57, 0.5), 10)
	_prizma(st, x, z, 0.3, 0.32, 0.72, 0.72, Color(0.25, 0.18, 0.12), 10)
	for k in range(5):
		var y0: float = float(k) * 0.9 * s
		var r0: float = (0.36 - 0.03 * float(k)) * s
		var ren: Array = []
		for i in range(8):
			ren.append(kab[(i * 3 + k * 5 + int(x * 7.0)) % kab.size()])
		_prizma(st, x, z, y0, y0 + 0.9 * s, r0, r0 - 0.03 * s, Color.WHITE, 8, ren)
	for o in [Vector2(0.45, 0.25), Vector2(-0.4, -0.3)]:
		var ov: Vector2 = o
		_prizma(st, x + ov.x * s, z + ov.y * s, 4.2 * s, 6.4 * s, 0.17 * s, 0.1 * s, kab[1], 6)
	var yes: Array = [Color(0.26, 0.42, 0.18), Color(0.31, 0.48, 0.2), Color(0.22, 0.37, 0.16), Color(0.36, 0.52, 0.22)]
	for k2 in range(7):
		var a: float = TAU * float(k2) / 7.0 + x
		var rr: float = (1.0 if k2 > 0 else 0.0) * 2.0 * s
		var c: Vector3 = Vector3(x + cos(a) * rr, (6.4 + float(k2 % 3) * 0.9) * s, z + sin(a) * rr)
		var r: float = (2.1 + float(k2 % 3) * 0.35) * s
		_kure(st, c, Vector3(r, r * 0.62, r), yes[k2 % yes.size()], 5, 9)
	_blk(x - 0.85, z - 0.85, x + 0.85, z + 0.85)


# Asma çardağı: 6 ahşap direk, kirişler, çıtalar, yaprak kümeleri, sarkan üzüm salkımları, iki fener.
func _cardak(st: SurfaceTool, isk: SurfaceTool) -> void:
	var ah: Color = Color(0.45, 0.3, 0.17)
	var x0: float = 0.0
	var x1: float = 4.8
	var z0: float = 5.8
	var z1: float = 10.6
	for px in [x0, 2.4, x1]:
		for pz in [z0, z1]:
			_b(st, float(px) - 0.07, 0.0, float(pz) - 0.07, float(px) + 0.07, 2.75, float(pz) + 0.07, ah)
			_blk(float(px) - 0.1, float(pz) - 0.1, float(px) + 0.1, float(pz) + 0.1)
	for pz2 in [z0, 8.2, z1]:
		_b(st, x0 - 0.3, 2.75, float(pz2) - 0.05, x1 + 0.3, 2.87, float(pz2) + 0.05, ah)
	var cx: float = x0 - 0.2
	while cx <= x1 + 0.2:
		_b(st, cx - 0.025, 2.87, z0 - 0.3, cx + 0.025, 2.92, z1 + 0.3, ah.lightened(0.1))
		cx += 0.4
	var yes: Array = [Color(0.3, 0.5, 0.18), Color(0.38, 0.56, 0.2), Color(0.25, 0.43, 0.15), Color(0.45, 0.58, 0.22)]
	for i in range(70):
		var lx: float = _rng.randf_range(x0 - 0.3, x1 + 0.3)
		var lz: float = _rng.randf_range(z0 - 0.3, z1 + 0.3)
		var sw: float = _rng.randf_range(0.25, 0.55)
		var sd: float = _rng.randf_range(0.2, 0.45)
		_b(st, lx - sw, 2.92 + _rng.randf() * 0.12, lz - sd, lx + sw, 2.96 + _rng.randf() * 0.12, lz + sd, yes[i % yes.size()])
	for j in range(14):
		var hx: float = _rng.randf_range(x0, x1)
		var hz: float = _rng.randf_range(z0, z1)
		var lng: float = _rng.randf_range(0.3, 0.9)
		_b(st, hx - 0.12, 2.75 - lng, hz - 0.03, hx + 0.12, 2.8, hz + 0.03, yes[j % yes.size()].darkened(0.1))   # sarkan asma
		if j % 2 == 0:
			_kure(st, Vector3(hx + 0.15, 2.6, hz + 0.1), Vector3(0.08, 0.13, 0.08), Color(0.35, 0.16, 0.35), 3, 5)  # üzüm
	for fx in [1.2, 3.6]:
		_fener(st, isk, float(fx), 2.75, 8.2, true)


func _fener(st: SurfaceTool, isk: SurfaceTool, x: float, ust: float, z: float, isikli: bool) -> void:
	var dm: Color = Color(0.1, 0.1, 0.1)
	_b(st, x - 0.008, ust - 0.45, z - 0.008, x + 0.008, ust, z + 0.008, dm)
	_b(st, x - 0.12, ust - 0.5, z - 0.12, x + 0.12, ust - 0.45, z + 0.12, dm)
	_b(isk, x - 0.1, ust - 0.82, z - 0.1, x + 0.1, ust - 0.5, z + 0.1, Color(1.0, 0.82, 0.5))
	_b(st, x - 0.12, ust - 0.86, z - 0.12, x + 0.12, ust - 0.82, z + 0.12, dm)
	if isikli:
		var ol: OmniLight3D = OmniLight3D.new()
		ol.position = Vector3(x, ust - 0.7, z)
		ol.omni_range = 7.0
		ol.light_color = Color(1.0, 0.78, 0.5)
		ol.light_energy = 0.0
		ol.shadow_enabled = false
		_root.add_child(ol)
		_lights.append(ol)


# Çay kulübesi (sağ arka köşe): ahşap kulübe, ön tezgâh, semaver, tost makinesi, raflarda bardaklar, levhalar.
func _kulube(st: SurfaceTool, gl: SurfaceTool, isk: SurfaceTool) -> void:
	var ah: Color = Color(0.5, 0.32, 0.18)
	var ac: Color = Color(0.62, 0.42, 0.24)
	var kx0: float = 6.6
	var kx1: float = BX1
	var kz0: float = 10.4
	var kz1: float = BD - 0.05
	_b(st, kx0, 0.0, kz0, kx0 + 0.08, 2.95, kz0 + 0.5, ah)                    # ön sol direk
	_b(st, kx0, 0.0, kz1 - 0.5, kx0 + 0.08, 2.95, kz1, ah)
	_b(st, kx0, 0.0, kz0 + 0.5, kx0 + 0.1, 1.05, kz1 - 0.5, ah)               # tezgâh önü
	for k in range(int((kz1 - kz0 - 1.0) / 0.16)):
		var zz: float = kz0 + 0.5 + float(k) * 0.16
		_b(st, kx0 - 0.01, 0.0, zz, kx0, 1.05, zz + 0.12, ac)                  # tahta lambri
	_b(st, kx0 - 0.25, 1.05, kz0 + 0.45, kx0 + 0.55, 1.12, kz1 - 0.45, ac.lightened(0.15))   # tezgâh tablası
	_b(st, kx0, 2.3, kz0, kx0 + 0.1, 2.95, kz1, ah)                            # alın
	_b(st, kx0, 0.0, kz0, kx1, 2.95, kz0 + 0.1, ah)                            # yan duvarlar
	_b(st, kx0, 0.0, kz1 - 0.1, kx1, 2.95, kz1, ah)
	_b(st, kx0 - 0.6, 2.95, kz0 - 0.4, kx1, 3.05, kz1 + 0.1, Color(0.3, 0.2, 0.12))           # saçak
	_b(st, kx0 - 0.65, 3.05, kz0 - 0.45, kx1, 3.2, kz1 + 0.12, Color(0.55, 0.22, 0.14))       # kiremit
	_b(st, kx0 + 0.1, 0.0, kz0 + 0.1, kx1, 0.02, kz1 - 0.1, Color(0.42, 0.28, 0.16))
	# levhalar
	_b(st, kx0 - 0.12, 3.25, kz0 + 0.2, kx0 - 0.05, 3.75, kz0 + 1.8, Color(0.92, 0.86, 0.66))
	_yazi("TAZE\nÇAY", Vector3(kx0 - 0.13, 3.5, kz0 + 1.0), -PI * 0.5, 52, Color(0.25, 0.14, 0.08))
	_b(st, kx0 - 0.12, 3.25, kz0 + 2.0, kx0 - 0.05, 3.75, kz1 - 0.2, Color(0.92, 0.86, 0.66))
	_yazi(String(_v.get("n", "ÇAY BAHÇESİ")).to_upper(), Vector3(kx0 - 0.13, 3.5, (kz0 + 2.0 + kz1 - 0.2) * 0.5), -PI * 0.5, 40, Color(0.25, 0.14, 0.08))
	_yazi("ÇAY 15 ₺   SEMAVER 140 ₺\nTOST 95 ₺   KAHVE 70 ₺", Vector3(kx0 - 0.02, 2.62, (kz0 + kz1) * 0.5), -PI * 0.5, 30, Color(0.98, 0.95, 0.85))
	# semaver (bakır), tost makinesi, demlik, bardak tepsisi
	var bak: Color = Color(0.78, 0.45, 0.2)
	_prizma(st, 7.15, 11.4, 1.12, 1.55, 0.2, 0.2, bak, 10)
	_prizma(st, 7.15, 11.4, 1.55, 1.72, 0.2, 0.08, bak.darkened(0.1), 10)
	_kure(st, Vector3(7.15, 1.82, 11.4), Vector3(0.11, 0.1, 0.11), Color(0.85, 0.85, 0.86), 4, 8)   # demlik
	_b(st, 6.92, 1.3, 11.36, 6.98, 1.34, 11.44, Color(0.85, 0.75, 0.35))     # musluk
	_b(st, 6.95, 1.12, 13.3, 7.45, 1.28, 13.8, Color(0.62, 0.62, 0.64))     # tost makinesi
	_b(gl, 6.94, 1.17, 13.4, 6.95, 1.2, 13.45, Color(1.0, 0.3, 0.2))
	_b(st, 6.75, 1.12, 12.2, 7.15, 1.13, 12.8, Color(0.8, 0.8, 0.82))       # tepsi
	for i in range(6):
		_b(st, 6.8 + float(i % 3) * 0.12, 1.13, 12.3 + floorf(float(i) / 3.0) * 0.25, 6.85 + float(i % 3) * 0.12, 1.22, 12.35 + floorf(float(i) / 3.0) * 0.25, Color(0.62, 0.16, 0.05))
	for ry in [1.5, 2.0]:
		_b(st, kx1 - 0.35, float(ry), kz0 + 0.3, kx1 - 0.05, float(ry) + 0.04, kz1 - 0.3, ah)
		for j in range(12):
			var bz: float = kz0 + 0.45 + float(j) * 0.3
			_b(st, kx1 - 0.25, float(ry) + 0.04, bz, kx1 - 0.17, float(ry) + 0.16, bz + 0.07, Color(0.9, 0.92, 0.95))
	_b(st, kx1 - 0.5, 0.0, kz0 + 0.3, kx1 - 0.05, 0.9, kz0 + 1.4, Color(0.85, 0.86, 0.88))     # buzdolabı
	_b(gl, kx1 - 0.51, 0.3, kz0 + 0.4, kx1 - 0.5, 0.85, kz0 + 1.3, Color(0.85, 0.95, 1.0))
	_fener(st, isk, kx0 - 0.35, 2.95, kz0 + 0.6, true)
	_blk(kx0 - 0.3, kz0, kx1, kz1)
	_tezgah = Vector2(5.9, 12.4)
	_tezgah_ad = "Çay kulübesi"


# Masalar: ekose örtülü aile masaları, laptoplu öğrenci masaları, tabureli yaşlı çift masaları, tavla.
func _masalar(st: SurfaceTool, gl: SurfaceTool) -> void:
	var ah: Color = Color(0.56, 0.38, 0.22)
	var tab: Color = Color(0.86, 0.73, 0.52)
	var pls: Color = Color(0.93, 0.93, 0.9)
	_masa_g(st, gl, -4.2, 9.2, 1.4, 0.9, ah, "nswe", "", false, Color(0.25, 0.42, 0.62), "aile", 1)
	_masa_g(st, gl, 1.2, 7.6, 1.2, 0.8, ah, "ns", "", true, tab, "aile", 2)
	_masa_g(st, gl, 3.6, 9.2, 0.8, 0.8, ah, "we", "tavla", true, tab, "tavla", 0)
	_masa_g(st, gl, -4.0, 2.2, 0.8, 0.8, ah, "we", "", false, pls, "", 1)
	_masa_g(st, gl, 3.2, 2.2, 0.8, 0.8, ah, "we", "", false, pls, "ogrenci", 3)
	_masa_g(st, gl, 6.0, 2.4, 0.8, 0.8, ah, "ns", "", false, pls, "ogrenci", 3)
	_masa_g(st, gl, 8.3, 2.6, 0.8, 0.8, ah, "we", "", true, tab, "yasli", 0)
	_masa_g(st, gl, 8.4, 5.2, 0.8, 0.8, ah, "we", "", true, tab, "yasli", 2)
	_masa_g(st, gl, -7.8, 2.0, 0.8, 0.8, ah, "ns", "", true, tab, "", 0)
	_masa_g(st, gl, -8.6, 8.0, 0.8, 0.8, ah, "e", "", true, tab, "yasli", 0)
	_masa_g(st, gl, -3.6, 13.6, 0.8, 0.8, ah, "we", "", false, pls, "", 2)
	_masa_g(st, gl, 0.8, 13.4, 0.8, 0.8, ah, "we", "", true, tab, "aile", 1)
	_masa_g(st, gl, 8.8, 9.0, 0.8, 0.8, ah, "w", "", true, tab, "", 0)
	# kedi mama kapları
	for kp in [Vector2(-9.55, 3.2), Vector2(9.55, 4.0)]:
		var k: Vector2 = kp
		_b(st, k.x - 0.12, 0.0, k.y - 0.12, k.x + 0.12, 0.06, k.y + 0.12, Color(0.75, 0.2, 0.18))
		_b(st, k.x - 0.09, 0.06, k.y - 0.09, k.x + 0.09, 0.065, k.y + 0.09, Color(0.45, 0.3, 0.18))
	# kapı yanındaki klasik sokak lambaları
	for lp in [Vector2(-2.6, 0.8), Vector2(2.4, 0.8)]:
		var l: Vector2 = lp
		_prizma(st, l.x, l.y, 0.0, 0.35, 0.12, 0.08, Color(0.1, 0.1, 0.11), 8)
		_prizma(st, l.x, l.y, 0.35, 3.2, 0.05, 0.04, Color(0.1, 0.1, 0.11), 6)
		_b(st, l.x - 0.18, 3.2, l.y - 0.18, l.x + 0.18, 3.26, l.y + 0.18, Color(0.1, 0.1, 0.11))
		_b(gl, l.x - 0.14, 3.26, l.y - 0.14, l.x + 0.14, 3.62, l.y + 0.14, Color(1.0, 0.88, 0.6))
		_prizma(st, l.x, l.y, 3.62, 3.85, 0.2, 0.02, Color(0.1, 0.1, 0.11), 8)
		_blk(l.x - 0.15, l.y - 0.15, l.x + 0.15, l.y + 0.15)
		var ol: OmniLight3D = OmniLight3D.new()
		ol.position = Vector3(l.x, 3.45, l.y)
		ol.omni_range = 8.0
		ol.light_color = Color(1.0, 0.85, 0.6)
		ol.light_energy = 0.0
		ol.shadow_enabled = false
		_root.add_child(ol)
		_lights.append(ol)


# _masa + grup etiketi (müşteri tipi) + örtü (0 yok, 1 mavi ekose, 2 kırmızı ekose, 3 laptop).
func _masa_g(st: SurfaceTool, gl: SurfaceTool, x: float, z: float, w: float, dd: float, ust: Color, yanlar: String, oyun: String,
		tabure: bool, sc: Color, grup: String, ortu: int) -> void:
	var n0: int = _seats.size()
	_masa(st, x, z, w, dd, ust, yanlar, oyun, tabure, sc, oyun == "")
	for i in range(n0, _seats.size()):
		var sd: Dictionary = _seats[i]
		sd["g"] = grup
	if ortu == 1 or ortu == 2:
		var c1: Color = Color(0.2, 0.35, 0.75) if ortu == 1 else Color(0.78, 0.15, 0.15)
		var n: int = 5
		for ix in range(n):
			for iz in range(n):
				var c: Color = c1 if (ix + iz) % 2 == 0 else Color(0.95, 0.95, 0.93)
				var ax: float = x - w * 0.5 - 0.04 + float(ix) * (w + 0.08) / float(n)
				var az: float = z - dd * 0.5 - 0.04 + float(iz) * (dd + 0.08) / float(n)
				_b(st, ax, 0.747, az, ax + (w + 0.08) / float(n), 0.752, az + (dd + 0.08) / float(n), c)
		_b(st, x - w * 0.5 - 0.04, 0.62, z - dd * 0.5 - 0.045, x + w * 0.5 + 0.04, 0.75, z - dd * 0.5 - 0.04, c1)   # sarkan örtü kenarı
		_b(st, x - w * 0.5 - 0.04, 0.62, z + dd * 0.5 + 0.04, x + w * 0.5 + 0.04, 0.75, z + dd * 0.5 + 0.045, c1)
	elif ortu == 3:
		_b(st, x - 0.17, 0.75, z - 0.12, x + 0.17, 0.765, z + 0.12, Color(0.6, 0.62, 0.65))
		_b(st, x - 0.17, 0.765, z + 0.1, x + 0.17, 0.98, z + 0.12, Color(0.55, 0.57, 0.6))
		_b(gl, x - 0.15, 0.78, z + 0.095, x + 0.15, 0.96, z + 0.1, Color(0.55, 0.7, 0.9))
		_b(st, x + 0.22, 0.75, z - 0.1, x + 0.36, 0.76, z + 0.1, Color(0.95, 0.95, 0.9))     # defter


# Ampul zincirleri: çınarlar, çardak ve kapı babaları arasında sarkan tel + 0,6 m'de bir ampul.
func _zincirler(st: SurfaceTool, isk: SurfaceTool) -> void:
	var cift: Array = [
		[Vector3(-6.6, 3.6, 4.6), Vector3(-2.4, 3.6, 6.2)], [Vector3(-2.4, 3.6, 6.2), Vector3(0.0, 2.75, 5.8)],
		[Vector3(-7.0, 3.6, 11.6), Vector3(-2.4, 3.6, 6.2)], [Vector3(-7.0, 3.6, 11.6), Vector3(0.0, 2.75, 10.6)],
		[Vector3(4.8, 2.75, 5.8), Vector3(7.0, 3.6, 6.4)], [Vector3(4.8, 2.75, 10.6), Vector3(4.2, 3.6, 12.9)],
		[Vector3(-6.6, 3.6, 4.6), Vector3(-1.5, 2.85, 0.0)], [Vector3(7.0, 3.6, 6.4), Vector3(1.5, 2.85, 0.0)],
		[Vector3(4.2, 3.6, 12.9), Vector3(6.6, 2.95, 11.6)], [Vector3(-2.4, 3.6, 6.2), Vector3(-2.6, 3.85, 0.8)]]
	for e in cift:
		var a: Vector3 = e[0]
		var b: Vector3 = e[1]
		var l: float = a.distance_to(b)
		var n: int = maxi(2, int(l / 0.6))
		var onc: Vector3 = a
		for i in range(1, n + 1):
			var t: float = float(i) / float(n)
			var p: Vector3 = a.lerp(b, t) - Vector3(0.0, sin(t * PI) * 0.4, 0.0)
			_serit(st, onc, p, 0.012, Color(0.08, 0.08, 0.08))
			if i < n:
				_b(isk, p.x - 0.035, p.y - 0.1, p.z - 0.035, p.x + 0.035, p.y - 0.03, p.z + 0.035, Color(1.0, 0.86, 0.55))
			onc = p


# Çiçek tarhları: sol duvar dibi ve korkuluk önünde begonvil / sardunya, sol duvarın üstünde begonvil sarkması.
func _cicekler(st: SurfaceTool) -> void:
	var tas: Color = Color(0.6, 0.56, 0.48)
	var renk: Array = [Color(0.88, 0.25, 0.55), Color(0.92, 0.3, 0.3), Color(0.96, 0.92, 0.9), Color(0.75, 0.2, 0.6), Color(0.95, 0.55, 0.2)]
	var tarh: Array = [Rect2(BX0, 0.6, 0.6, 1.8), Rect2(BX0, 4.4, 0.6, 2.4), Rect2(BX0, 9.8, 0.6, 4.6), Rect2(-9.4, BD - 0.55, 4.0, 0.55), Rect2(2.4, BD - 0.55, 3.8, 0.55)]
	for r in tarh:
		var rr: Rect2 = r
		_b(st, rr.position.x, 0.0, rr.position.y, rr.end.x, 0.45, rr.end.y, tas)
		_b(st, rr.position.x + 0.05, 0.45, rr.position.y + 0.05, rr.end.x - 0.05, 0.47, rr.end.y - 0.05, Color(0.26, 0.18, 0.12))
		_blk(rr.position.x, rr.position.y, rr.end.x, rr.end.y)
		var k: int = int(rr.size.x * rr.size.y * 6.0)
		for i in range(k):
			var px: float = _rng.randf_range(rr.position.x + 0.1, rr.end.x - 0.1)
			var pz: float = _rng.randf_range(rr.position.y + 0.1, rr.end.y - 0.1)
			if i % 3 == 0:
				_kure(st, Vector3(px, 0.6, pz), Vector3(0.2, 0.18, 0.2), Color(0.2, 0.4, 0.17), 3, 5)
			else:
				_b(st, px - 0.06, 0.47, pz - 0.06, px + 0.06, 0.62 + _rng.randf() * 0.2, pz + 0.06, renk[i % renk.size()])
	var zz: float = 0.2
	while zz < BD:
		_kure(st, Vector3(BX0 - 0.15, 2.2, zz), Vector3(0.45, 0.32, 0.5), renk[0] if int(zz) % 3 != 0 else Color(0.3, 0.45, 0.2), 3, 6)
		_b(st, BX0 - 0.02, 1.2 + _rng.randf() * 0.4, zz - 0.25, BX0 + 0.04, 2.1, zz + 0.25, renk[3] if int(zz) % 2 == 0 else Color(0.28, 0.45, 0.2))
		zz += 0.9


# Karşı kıyı: tepe şeridi + yamaçta evler (gece rastgele pencereler), cami silueti, servi; sol yakın burun.
func _kiyi(uz: SurfaceTool, pen: SurfaceTool) -> void:
	var kiyilar: Array = [
		[[Vector2(-1400, 380), Vector2(-550, 320), Vector2(0, 300), Vector2(450, 320), Vector2(1400, 400)], 25.0, 60.0],
		[[Vector2(-200, 50), Vector2(-250, 130), Vector2(-330, 220), Vector2(-560, 320)], 15.0, 35.0]]
	var evr: Array = [Color(0.92, 0.9, 0.84), Color(0.86, 0.8, 0.68), Color(0.9, 0.78, 0.62), Color(0.78, 0.74, 0.7), Color(0.95, 0.94, 0.9), Color(0.84, 0.66, 0.55)]
	var merkez: Vector2 = Vector2(0.0, BD)
	var cami: bool = false
	for ki in range(kiyilar.size()):
		var ky: Array = kiyilar[ki]
		var pts: Array = ky[0]
		var hmin: float = float(ky[1])
		var hmax: float = float(ky[2])
		var s: float = 0.0
		for i in range(pts.size() - 1):
			var p0: Vector2 = pts[i]
			var p1: Vector2 = pts[i + 1]
			p0.y += BD
			p1.y += BD
			var dv: Vector2 = p1 - p0
			var nseg: int = maxi(1, int(dv.length() / 25.0))
			var nrm: Vector2 = Vector2(-dv.y, dv.x).normalized()
			if nrm.dot((p0 + p1) * 0.5 - merkez) < 0.0:
				nrm = -nrm
			for j in range(nseg):
				var qa: Vector2 = p0 + dv * (float(j) / float(nseg))
				var qb: Vector2 = p0 + dv * (float(j + 1) / float(nseg))
				var sa: float = s + float(j) * dv.length() / float(nseg)
				var sb: float = sa + dv.length() / float(nseg)
				var ha: float = hmin + (hmax - hmin) * (0.5 + 0.5 * sin(sa * 0.011 + hmin) * cos(sa * 0.0047))
				var hb: float = hmin + (hmax - hmin) * (0.5 + 0.5 * sin(sb * 0.011 + hmin) * cos(sb * 0.0047))
				var ra: Vector2 = qa + nrm * 90.0
				var rb: Vector2 = qb + nrm * 90.0
				var yc: Color = Color(0.33, 0.4, 0.32).darkened(float((j + i) % 3) * 0.06)
				_q(uz, Vector3(qa.x, DENIZ_Y - 0.5, qa.y), Vector3(qb.x, DENIZ_Y - 0.5, qb.y), Vector3(rb.x, DENIZ_Y + hb, rb.y), Vector3(ra.x, DENIZ_Y + ha, ra.y),
					Vector3(-nrm.x, 1.2, -nrm.y).normalized(), yc)
				_q(uz, Vector3(qa.x, DENIZ_Y - 0.5, qa.y), Vector3(qb.x, DENIZ_Y - 0.5, qb.y), Vector3(qb.x, DENIZ_Y + 1.5, qb.y), Vector3(qa.x, DENIZ_Y + 1.5, qa.y),
					Vector3(-nrm.x, 0.0, -nrm.y), Color(0.55, 0.52, 0.46))
				# evler
				for k in range(3):
					var u: float = _rng.randf_range(4.0, 72.0)
					var lat: float = _rng.randf()
					var hp: Vector2 = qa.lerp(qb, lat) + nrm * u
					var zem: float = DENIZ_Y + lerpf(ha, hb, lat) * u / 90.0
					var w: float = _rng.randf_range(7.0, 13.0)
					var hh: float = _rng.randf_range(6.0, 15.0)
					var c: Color = evr[_rng.randi() % evr.size()]
					_b(uz, hp.x - w * 0.5, zem - 2.0, hp.y - 4.5, hp.x + w * 0.5, zem + hh, hp.y + 4.5, c)
					_b(uz, hp.x - w * 0.5 - 0.4, zem + hh, hp.y - 4.9, hp.x + w * 0.5 + 0.4, zem + hh + 1.2, hp.y + 4.9, Color(0.62, 0.3, 0.2) if k != 1 else c.darkened(0.25))
					# garaja bakan yüzde pencere (gece yanar)
					var fz: bool = absf(nrm.y) > absf(nrm.x)
					for wv in range(int(hh / 3.0)):
						if _rng.randf() > 0.45:
							continue
						var wy: float = zem + 1.5 + float(wv) * 3.0
						var wo: float = _rng.randf_range(-w * 0.3, w * 0.3)
						if fz:
							var fzz: float = hp.y - 4.55 * signf(nrm.y)
							_b(pen, hp.x + wo - 0.8, wy, fzz - 0.05, hp.x + wo + 0.8, wy + 1.3, fzz + 0.05, Color(1.0, 0.84, 0.55))
						else:
							var fxx: float = hp.x - (w * 0.5 + 0.05) * signf(nrm.x)
							_b(pen, fxx - 0.05, wy, hp.y + wo * 0.5 - 0.8, fxx + 0.05, wy + 1.3, hp.y + wo * 0.5 + 0.8, Color(1.0, 0.84, 0.55))
					if _rng.randf() < 0.12:
						var sp: Vector2 = hp + Vector2(_rng.randf_range(-8, 8), _rng.randf_range(-8, 8))
						_kure(uz, Vector3(sp.x, zem + 5.0, sp.y), Vector3(1.6, 6.0, 1.6), Color(0.15, 0.25, 0.14), 3, 5)  # servi
				# cami (uzak kıyının ortasında bir kez)
				if not cami and ki == 0 and qa.x > 60.0:
					cami = true
					var cp: Vector2 = qa + nrm * 18.0
					var cz: float = DENIZ_Y + ha * 18.0 / 90.0
					var tas: Color = Color(0.86, 0.84, 0.78)
					_b(uz, cp.x - 14.0, cz - 2.0, cp.y - 14.0, cp.x + 14.0, cz + 14.0, cp.y + 14.0, tas)
					_kure(uz, Vector3(cp.x, cz + 14.0, cp.y), Vector3(11.0, 10.0, 11.0), Color(0.5, 0.55, 0.58), 5, 12, true)
					for side in [-1.0, 1.0]:
						var mx: float = cp.x + 19.0 * float(side)
						_prizma(uz, mx, cp.y - 10.0, cz - 2.0, cz + 38.0, 1.3, 1.1, tas, 8)
						_prizma(uz, mx, cp.y - 10.0, cz + 26.0, cz + 27.0, 1.9, 1.9, tas.darkened(0.1), 8)
						_prizma(uz, mx, cp.y - 10.0, cz + 38.0, cz + 46.0, 1.15, 0.0, Color(0.5, 0.55, 0.58), 8)
			s += dv.length()


# ---------- hareketli süsler ----------
# v166: deniz olmayan bahçelerde korkuluğun ötesi: çim, ağaçlar, uzakta mahalle apartmanları ve bir cami silueti.
# Çim düzlemi altındaki gerçek şehri örter (deniz düzlemi gibi).
func _park_manzara(uz: SurfaceTool, pen: SurfaceTool) -> void:
	var cim: Color = Color(0.3, 0.42, 0.24)
	_q(uz, Vector3(-2000.0, -0.1, -7.5), Vector3(2000.0, -0.1, -7.5), Vector3(2000.0, -0.1, 2000.0), Vector3(-2000.0, -0.1, 2000.0), Vector3.UP, cim)
	_q(uz, Vector3(-2000.0, -0.1, -2000.0), Vector3(2000.0, -0.1, -2000.0), Vector3(2000.0, -0.1, -7.5), Vector3(-2000.0, -0.1, -7.5), Vector3.UP, Color(0.34, 0.33, 0.31))
	var yesil: Array = [Color(0.22, 0.4, 0.2), Color(0.28, 0.46, 0.22), Color(0.2, 0.36, 0.22), Color(0.34, 0.5, 0.24)]
	# park yolu: kapı hattından uzağa giden açık taş şerit
	_q(uz, Vector3(-1.1, -0.05, BD + 1.1), Vector3(1.1, -0.05, BD + 1.1), Vector3(2.6, -0.05, BD + 95.0), Vector3(-2.6, -0.05, BD + 95.0), Vector3.UP, Color(0.66, 0.62, 0.55))
	for i in range(70):
		var x: float = _rng.randf_range(-75.0, 75.0)
		var z: float = BD + _rng.randf_range(5.0, 110.0)
		if absf(x) < 4.0 and z < BD + 100.0:
			continue                                         # yol üstünde ağaç yok
		var h: float = _rng.randf_range(3.0, 6.5)
		var r: float = _rng.randf_range(2.6, 4.8)
		_prizma(uz, x, z, -0.1, h, 0.36, 0.26, Color(0.33, 0.25, 0.18), 6)
		_kure(uz, Vector3(x, h + r * 0.55, z), Vector3(r, r * 0.85, r), yesil[_rng.randi() % yesil.size()], 4, 7)
	# park bankları + lambaları
	for k in range(6):
		var bz: float = BD + 6.0 + float(k) * 14.0
		for sd in [-1.0, 1.0]:
			var bx: float = 3.6 * float(sd)
			_b(uz, bx - 0.8, 0.0, bz - 0.25, bx + 0.8, 0.45, bz + 0.25, Color(0.4, 0.28, 0.18))
			_b(uz, bx - 0.8, 0.45, bz + 0.22, bx + 0.8, 0.95, bz + 0.28, Color(0.4, 0.28, 0.18))
		_b(uz, -2.9, 0.0, bz + 5.0 - 0.05, -2.8, 3.4, bz + 5.0 + 0.05, Color(0.12, 0.12, 0.13))
		_b(pen, -2.98, 3.4, bz + 5.0 - 0.1, -2.72, 3.6, bz + 5.0 + 0.1, Color(1.0, 0.9, 0.65))
	# uzak mahalle apartmanları halkası (karşıda ve iki yanda)
	var evr: Array = [Color(0.92, 0.9, 0.84), Color(0.86, 0.8, 0.68), Color(0.9, 0.78, 0.62), Color(0.78, 0.74, 0.7), Color(0.95, 0.94, 0.9), Color(0.84, 0.66, 0.55)]
	for i in range(34):
		var ang: float = PI * (0.08 + 0.84 * float(i) / 33.0)
		var rad: float = _rng.randf_range(150.0, 240.0)
		var bx2: float = cos(ang) * rad * -1.0
		var bz2: float = BD + sin(ang) * rad
		var w: float = _rng.randf_range(14.0, 26.0)
		var hh: float = _rng.randf_range(14.0, 42.0)
		var c: Color = evr[_rng.randi() % evr.size()]
		_b(uz, bx2 - w * 0.5, -0.1, bz2 - 9.0, bx2 + w * 0.5, hh, bz2 + 9.0, c)
		_b(uz, bx2 - w * 0.5 - 0.6, hh, bz2 - 9.6, bx2 + w * 0.5 + 0.6, hh + 1.6, bz2 + 9.6, Color(0.62, 0.3, 0.2))
		for wv in range(int(hh / 4.0)):
			if _rng.randf() < 0.5:
				_b(pen, bx2 - 3.0, 2.0 + float(wv) * 4.0, bz2 - 9.05, bx2 + 3.0, 3.4 + float(wv) * 4.0, bz2 - 9.0, Color(1.0, 0.84, 0.55))
	# cami silueti: kubbe, yarım kubbeler ve iki minare
	var cx: float = 70.0
	var cz: float = BD + 170.0
	var tas: Color = Color(0.74, 0.72, 0.68)
	_b(uz, cx - 22.0, -0.1, cz - 22.0, cx + 22.0, 14.0, cz + 22.0, tas)
	_kure(uz, Vector3(cx, 14.0, cz), Vector3(18.0, 16.0, 18.0), Color(0.5, 0.55, 0.58), 5, 10, true)
	for o in [Vector2(-20.0, 24.0), Vector2(22.0, 24.0)]:
		var ov: Vector2 = o
		_prizma(uz, cx + ov.x, cz + ov.y, -0.1, 52.0, 1.8, 1.4, Color(0.92, 0.9, 0.86), 8)
		_prizma(uz, cx + ov.x, cz + ov.y, 52.0, 60.0, 1.9, 0.0, Color(0.45, 0.5, 0.55), 8)


func _gemi_kur() -> void:
	if _ferry_mesh == null:
		_ferry_mesh = VM.ferry()
	# [x, z (korkuluktan), hız, batı ucu]: batı ucunda sol burnun arkasına girer, doğuda sisin içinden yeniden çıkar
	for e in [[200.0, 110.0, -5.5, -230.0], [600.0, 200.0, -4.5, -300.0], [-200.0, 270.0, 4.0, -430.0]]:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = _ferry_mesh
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(mi)
		_gemiler.append({"n": mi, "x": float(e[0]), "z": BD + float(e[1]), "v": float(e[2]), "bati": float(e[3])})


func _marti_kur() -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(st, Vector3(0, 0, 0), Vector3(0.14, 0.12, 0.42), Color(0.95, 0.95, 0.95))
	VM.box(st, Vector3(-0.32, 0.06, 0.02), Vector3(0.55, 0.02, 0.18), Color(0.88, 0.88, 0.9))
	VM.box(st, Vector3(0.32, 0.06, 0.02), Vector3(0.55, 0.02, 0.18), Color(0.88, 0.88, 0.9))
	VM.box(st, Vector3(-0.62, 0.07, 0.04), Vector3(0.1, 0.02, 0.14), Color(0.15, 0.15, 0.15))
	VM.box(st, Vector3(0.62, 0.07, 0.04), Vector3(0.1, 0.02, 0.14), Color(0.15, 0.15, 0.15))
	VM.box(st, Vector3(0, 0.0, -0.25), Vector3(0.04, 0.03, 0.1), Color(0.95, 0.75, 0.2))
	var m: ArrayMesh = st.commit()
	for i in range(5):
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(mi)
		_martilar.append({"n": mi, "c": Vector3(_rng.randf_range(-12.0, 12.0), _rng.randf_range(5.0, 11.0), BD + _rng.randf_range(8.0, 30.0)),
			"r": _rng.randf_range(6.0, 16.0), "w": _rng.randf_range(0.25, 0.45) * (1.0 if i % 2 == 0 else -1.0), "ph": float(i) * 1.3})


func _kedi_mesh(c1: Color, c2: Color) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM.box(st, Vector3(0, 0.2, 0.0), Vector3(0.17, 0.15, 0.4), c1)
	VM.box(st, Vector3(0, 0.21, 0.05), Vector3(0.175, 0.08, 0.16), c2)
	VM.box(st, Vector3(0, 0.3, -0.24), Vector3(0.15, 0.13, 0.13), c1)
	VM.box(st, Vector3(-0.045, 0.385, -0.25), Vector3(0.04, 0.05, 0.03), c1)
	VM.box(st, Vector3(0.045, 0.385, -0.25), Vector3(0.04, 0.05, 0.03), c1)
	VM.box(st, Vector3(0, 0.28, -0.305), Vector3(0.07, 0.05, 0.02), c2)
	for o in [Vector2(-0.06, -0.14), Vector2(0.06, -0.14), Vector2(-0.06, 0.14), Vector2(0.06, 0.14)]:
		var ov: Vector2 = o
		VM.box(st, Vector3(ov.x, 0.065, ov.y), Vector3(0.04, 0.13, 0.04), c1)
	VM.box(st, Vector3(0, 0.33, 0.27), Vector3(0.035, 0.035, 0.18), c2)
	VM.box(st, Vector3(0, 0.43, 0.34), Vector3(0.035, 0.18, 0.035), c2)
	return st.commit()


func _kedi_kur() -> void:
	var renk: Array = [[Color(0.85, 0.52, 0.22), Color(0.95, 0.85, 0.7)], [Color(0.45, 0.45, 0.47), Color(0.85, 0.85, 0.85)], [Color(0.95, 0.94, 0.9), Color(0.12, 0.1, 0.1)]]
	var yer: Array = [Vector2(-9.0, 3.4), Vector2(2.4, 6.6), Vector2(8.9, 4.3)]
	for i in range(3):
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = _kedi_mesh(renk[i][0], renk[i][1])
		mi.material_override = _mat
		_root.add_child(mi)
		var p: Vector2 = yer[i]
		mi.position = Vector3(p.x, 0.0, p.y)
		_kediler.append({"n": mi, "p": p, "h": p, "bekle": _rng.randf_range(2.0, 8.0)})


func _simitci_kur() -> void:
	var d: Dictionary = _model("simitci")
	if d.is_empty():
		return
	var n: Node3D = d["n"]
	var p: Vector2 = SIMIT_YOL[0]
	n.position = Vector3(p.x, 0.0, p.y)
	n.visible = false
	_simitci = {"d": d, "n": n, "p": p, "i": 1, "bekle": _rng.randf_range(10.0, 30.0), "gorunur": false, "dur": false}


# Serbest yürünebilir mi (kedi hedefi)?
func _serbest(l: Vector2) -> bool:
	if l.x < BX0 + 0.4 or l.x > BX1 - 0.4 or l.y < 0.5 or l.y > BD - 0.5:
		return false
	for b in _blocks:
		if (b as Rect2).grow(0.15).has_point(l):
			return false
	return true


func _process(delta: float) -> void:
	super._process(delta)
	if not inside or tip != "bahce" or _root == null or _wd == null:
		return
	var nk: float = float(_wd.night_k)
	var kes: bool = _kesinti_mi()
	if kes != _karanlik:
		_karanlik = kes
		Game.toast.emit("Ampul zincirleri bir anda söndü; bahçede bir \"Ooo!\" yükseldi. Çaycı kulübeden kavanozlu mumları getirip masalara dağıttı." if kes else "Ampuller pırpır edip yandı; bahçe alkışladı. Mumlar söndürülmedi: \"Dursun abi, yakıştı.\"")
	var lk: float = 0.0 if kes else nk
	for l in _lights:
		(l as OmniLight3D).light_energy = 1.9 * lk
	_pen_mat.albedo_color = Color(0.32, 0.35, 0.4).lerp(Color(1.0, 1.0, 1.0), lk)
	_isik_mat.albedo_color = Color(0.8, 0.78, 0.7).lerp(Color(1.0, 1.0, 1.0), lk) if not kes else Color(0.35, 0.33, 0.3)
	var an: float = float(Time.get_ticks_msec()) / 1000.0
	for mm in _mumlar:
		var md: Dictionary = mm
		var mn: Node3D = md["n"]
		if not is_instance_valid(mn):
			continue
		mn.visible = kes
		var ml = md.get("l")
		if ml != null and is_instance_valid(ml):
			var tit: float = 0.8 + 0.2 * sin(an * 11.0 + float(md["ph"])) * sin(an * 4.3 + float(md["ph"]) * 0.7)
			(ml as OmniLight3D).light_energy = (0.9 * tit * maxf(nk, 0.35)) if kes else 0.0
	_sea_mat.set_shader_parameter("night", nk)
	_sea_mat.set_shader_parameter("wet", 1.0 if bool(_wd.main.weather.raining) else 0.0)
	for g in _gemiler:
		var x: float = float(g["x"]) + float(g["v"]) * delta
		if x > 900.0:
			x = float(g["bati"])
		elif x < float(g["bati"]):
			x = 900.0
		g["x"] = x
		var gn: Node3D = g["n"]
		gn.position = Vector3(x, DENIZ_Y + sin(_t * 0.6 + x * 0.01) * 0.08, float(g["z"]))
		gn.rotation = Vector3(sin(_t * 0.5 + x) * 0.01, -PI * 0.5 if float(g["v"]) > 0.0 else PI * 0.5, 0.0)
	for mr in _martilar:
		var a: float = float(mr["ph"]) + _t * float(mr["w"])
		var c: Vector3 = mr["c"]
		var r: float = float(mr["r"])
		var mn: Node3D = mr["n"]
		mn.position = c + Vector3(cos(a) * r, sin(_t * 0.7 + float(mr["ph"])) * 0.8, sin(a) * r)
		var tg: Vector3 = Vector3(-sin(a), 0.0, cos(a)) * signf(float(mr["w"]))
		mn.rotation = Vector3(0.0, atan2(-tg.x, -tg.z), -0.35 * signf(float(mr["w"])))
	var me: Vector2 = _yerel(_wd.main.player.position / PX)
	_kedi_adim(delta, me)
	_simitci_adim(delta)


func _kedi_adim(delta: float, me: Vector2) -> void:
	for k in _kediler:
		var n: Node3D = k["n"]
		var p: Vector2 = k["p"]
		if float(k["bekle"]) > 0.0:
			k["bekle"] = float(k["bekle"]) - delta
			n.position.y = 0.0
			continue
		var h: Vector2 = k["h"]
		var dv: Vector2 = h - p
		if dv.length() < 0.1:
			k["bekle"] = _rng.randf_range(4.0, 14.0)
			var yeni: Vector2 = p
			if _rng.randf() < 0.3 and me.distance_to(p) < 6.0:
				yeni = me + Vector2(_rng.randf_range(-0.4, 0.4), _rng.randf_range(-0.4, 0.4))   # ayağına gelir
			else:
				for _i in range(8):
					var q: Vector2 = Vector2(_rng.randf_range(BX0 + 0.5, BX1 - 0.5), _rng.randf_range(0.6, BD - 0.6))
					if _serbest(q) and q.distance_to(p) < 7.0:
						yeni = q
						break
			k["h"] = yeni
			continue
		var stp: float = minf(dv.length(), 0.5 * delta)
		p += dv.normalized() * stp
		k["p"] = p
		n.position = Vector3(p.x, absf(sin(_t * 11.0)) * 0.012, p.y)
		n.rotation.y = atan2(-dv.x, -dv.y)


func _simitci_adim(delta: float) -> void:
	if _simitci.is_empty():
		return
	var s: Dictionary = _simitci
	var d: Dictionary = s["d"]
	var n: Node3D = s["n"]
	if not bool(s["gorunur"]):
		s["bekle"] = float(s["bekle"]) - delta
		if float(s["bekle"]) <= 0.0:
			s["gorunur"] = true
			s["i"] = 1
			s["p"] = SIMIT_YOL[0]
			n.visible = true
			_balon({"p": s["p"], "ayakta": true}, "Simiiit! Taze simit! Susamlı, çıtır!")
		return
	if float(s["bekle"]) > 0.0:
		s["bekle"] = float(s["bekle"]) - delta
		KR.poz(d, "sat", _t, 0.7)
		return
	var i: int = int(s["i"])
	if i >= SIMIT_YOL.size():
		s["gorunur"] = false
		n.visible = false
		s["bekle"] = _rng.randf_range(50.0, 110.0)
		return
	var p: Vector2 = s["p"]
	var h: Vector2 = SIMIT_YOL[i]
	var dv: Vector2 = h - p
	if dv.length() < 0.1:
		s["i"] = i + 1
		if SIMIT_DUR.has(i):
			s["bekle"] = 3.0
			if _rng.randf() < 0.5:
				var bag: Array = ["Simit var, simiiit!", "Sıcak simit, çay bahçesine özel!", "Martılara değil, sana getirdim abla!"]
				_balon({"p": p, "ayakta": true}, String(bag[_rng.randi() % bag.size()]))
		return
	p += dv.normalized() * minf(dv.length(), 0.95 * delta)
	s["p"] = p
	n.position = Vector3(p.x, 0.0, p.y)
	n.rotation.y = atan2(-dv.x, -dv.y)
	KR.poz(d, "yuru", _t, 0.7)


# ---------- müşteriler / laf ----------
func kapanis_saati() -> float:
	if tip != "bahce":
		return super.kapanis_saati()
	return float(B_ACIK[1])


func _yogun() -> float:
	if tip != "bahce":
		return super._yogun()
	var h: float = Game.hour()
	if h < 10.0:
		return 0.35
	return 1.0 if h >= 16.0 and h < 22.5 else 0.65


func _musteriler() -> void:
	if tip != "bahce":
		super._musteriler()
		return
	var yog: float = _yogun()
	var havuz: Dictionary = {
		"aile": ["yaya_teyze_1", "yaya_hoduk_1", "yaya_afacan_1", "yaya_teyze_2", "yaya_afacan_2", "yaya_genc_2"],
		"ogrenci": ["ogrenci", "yaya_genc_1", "yaya_asosyal_1", "yaya_genc_3", "yaya_asosyal_2"],
		"yasli": ["yaya_amca_1", "yaya_teyze_3", "yaya_amca_2", "yaya_teyze_1", "yaya_amca_3"],
		"tavla": ["yaya_amca_2", "yaya_esnaf_1"],
		"": ["yaya_turist_1", "yaya_genc_2", "yaya_esnaf_3", "yaya_hoduk_2", "turist", "yaya_turist_2"]}
	var i: int = 0
	var bos_masa: Dictionary = {}
	for s in _seats:
		var g: String = String(s.get("g", ""))
		var mk: Vector2 = s["m"]
		var anahtar: String = "%d_%d" % [int(mk.x * 10.0), int(mk.y * 10.0)]
		if not bos_masa.has(anahtar):
			bos_masa[anahtar] = g != "tavla" and _rng.randf() > 0.35 + 0.55 * yog     # masa bütün olarak boş/dolu
		if bool(bos_masa[anahtar]):
			continue
		if _npc.size() >= EN_COK_MODEL:
			break
		var lst: Array = havuz.get(g, havuz[""])
		var ad: String = String(lst[(i * 3 + int(_v.get("id", 0))) % lst.size()])
		i += 1
		var kip: String = "okey" if g == "tavla" else ("masa" if g == "aile" else "koltuk")
		var d: Dictionary = _model(ad)
		if d.is_empty():
			continue
		var yaw: float = float(s["yaw"])
		var b: Basis = Basis(Vector3.UP, yaw)
		var hp: Vector3 = s["p"]
		(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
		if kip == "koltuk":
			var els: Array = ["telefon", "cay", "telefon"] if g == "ogrenci" else (["cay", "tespih", "uyu", "cay"] if g == "yasli" else ["cay", "telefon", "cam", "cay"])
			d["el"] = String(els[i % els.size()])
		_npc.append({"d": d, "kip": kip, "sd": float(i) * 1.37, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func _laf_at() -> void:
	if tip != "bahce":
		super._laf_at()
		return
	if _npc.is_empty():
		return
	var e: Dictionary = _npc[_rng.randi() % _npc.size()]
	var l: Array = _uygun(_satirlar("laf", B_LAF))
	_balon(e, String(l[_rng.randi() % l.size()]))


# ---------- kancalar ----------
func cam_fix(want: Vector3, target: Vector3) -> Vector3:
	if tip != "bahce" or _root == null:
		return super.cam_fix(want, target)
	var dd: Vector3 = want - target
	if dd.length() > 6.0:
		dd = dd.normalized() * 6.0
	var inv: Transform3D = _root.global_transform.affine_inverse()
	var q: Vector3 = inv * (target + dd)
	q.x = clampf(q.x, BX0 + 0.25, BX1 - 0.25)
	q.z = clampf(q.z, 0.25, BD + 1.5)
	q.y = clampf(q.y, 0.9, 8.0)
	return _root.global_transform * q


func _kedi_yakin(lp: Vector2) -> int:
	for i in range(_kediler.size()):
		if lp.distance_to(_kediler[i]["p"]) < 1.2:
			return i
	return -1


func _simitci_yakin(lp: Vector2) -> bool:
	return not _simitci.is_empty() and bool(_simitci["gorunur"]) and lp.distance_to(_simitci["p"]) < 1.8


func key_e() -> bool:
	if not inside or _wd == null or tip != "bahce":
		return super.key_e()
	var lp: Vector2 = _yerel(_wd.main.player.position / PX)
	if masa != null and masa.oturdu >= 0:
		_menu()                                # v149: masadan sipariş
		return true
	if lp.y < 1.6 and absf(lp.x) < 1.6:
		_cik()
		var cik: Array = ["Çay bahçesinden çıktın. Kapıdaki kedi seni yolcu etti, sonra fikrini değiştirip peşinden geldi.",
			"Çıktın. Çaycı arkandan \"Yine bekleriz zabıta bey, semaver hep sıcak!\" diye seslendi.",
			"Bahçeden çıktın; çınarların gölgesinden sonra sokak bir anda daha sıcak geldi."]
		Game.toast.emit(String(cik[_rng.randi() % cik.size()]))
		return true
	if lp.distance_to(_tezgah) < 1.8:
		_menu()
		return true
	if _simitci_yakin(lp):
		_simit_menu()
		return true
	var ki: int = _kedi_yakin(lp)
	if ki >= 0:
		_kedi_sev(ki)
		return true
	if masa != null:
		var si: int = masa.yakin_bos(self, lp)
		if si >= 0:
			masa.otur(self, si)
			return true
	var en: Dictionary = {}
	var bd: float = 1.7
	for e in _npc:
		var dd: float = lp.distance_to(e["p"])
		if dd < bd:
			bd = dd
			en = e
	if not en.is_empty():
		var sl: Array = _uygun(_satirlar("sohbet", B_SOHBET))
		var s: String = String(sl[_rng.randi() % sl.size()])
		_balon(en, s.replace("\"", ""))
		Game.toast.emit(s)
		return true
	if lp.y > BD - 1.6:
		_manzara()
		return true
	_menu()
	return true


func hud_prompt() -> Dictionary:
	if not inside or tip != "bahce" or _wd == null or _wd.main == null:
		return super.hud_prompt()
	var lp: Vector2 = _yerel(_wd.main.player.position / PX)
	var ad: String = String(_v.get("n", ""))
	if masa != null and masa.oturdu >= 0:
		return masa.hud(self)
	if lp.y < 1.6 and absf(lp.x) < 1.6:
		return {"prompt": ad, "prompt_sub": "E: dışarı çık", "prompt_key": "E"}
	if lp.distance_to(_tezgah) < 1.8:
		return {"prompt": _tezgah_ad, "prompt_sub": "E: çay · semaver · tost · tavla · fal · denetim", "prompt_key": "E"}
	if _simitci_yakin(lp):
		return {"prompt": "Simitçi", "prompt_sub": "E: simit al · ruhsat sor", "prompt_key": "E"}
	if _kedi_yakin(lp) >= 0:
		return {"prompt": "Bahçenin kedisi", "prompt_sub": "E: sev", "prompt_key": "E"}
	if masa != null and masa.yakin_bos(self, lp) >= 0:
		return {"prompt": "Boş masa", "prompt_sub": "E: otur", "prompt_key": "E"}
	for e in _npc:
		if lp.distance_to(e["p"]) < 1.7:
			return {"prompt": ad, "prompt_sub": "E: sohbet et", "prompt_key": "E"}
	if lp.y > BD - 1.6:
		return {"prompt": "Boğaz manzarası" if _deniz else "Park manzarası", "prompt_sub": "E: korkuluğa dayan (20 dk)" if _deniz else "E: çite yaslan, parka bak (20 dk)", "prompt_key": "E"}
	return {}


# ---------- menüler ----------
func _menu() -> void:
	if tip != "bahce":
		super._menu()
		return
	var m = _wd.main
	var id: int = int(_v.get("id", 0))
	var opts: Array = []
	opts.append({"t": "Çay söyle (çaycı getirir) — 15 ₺", "cb": _cay_soyle})
	opts.append({"t": "Semaverde çay (iki kişilik, 40 dk) — %d ₺ (enerji +18)" % _fiyat(140), "cb": m._buy.bind("Semaver masaya kondu, fokurdayarak demini aldı. Kırk dakikada altı bardak; manzara bedava", _fiyat(140), 18, 40)})
	opts.append({"t": "Kaşarlı tost + ayran — %d ₺ (enerji +22)" % _fiyat(95), "cb": m._buy.bind("Tost makinesinden çıtır çıtır geldi, kaşarı uzadı. Bir kedi bütün süreci dikkatle izledi", _fiyat(95), 22, 15)})
	opts.append({"t": "Türk kahvesi + fincan falı — 70 ₺ (20 dk)", "cb": _fal})
	opts.append({"t": "Tavla iste, çaycıyla bir el at (30 dk)", "cb": _tavla})
	var dk: String = "mekan_denetim_%d_%d" % [id, Game.day]
	if not Game.flags.has(dk):
		opts.append({"t": "Denetim: fiyat listesi, kıyı/yol işgali, bardak hijyeni (zabıta)", "cb": _b_denetim.bind(dk)})
	if masa != null:
		opts = masa.sarmala(self, opts)        # v149: otururken semaver/tost/kahve masaya gelir
	m.menu.open("%s — Enerji: %d/100   Cüzdan: %s ₺" % [String(_v.get("n", "")), Game.energy, Game.fmt(Game.money)], opts)


func _fal() -> void:
	if Game.money < 70:
		Game.toast.emit("Çaycı: \"Fal bedava abi, kahve değil.\" Cüzdanın kahveye yetmedi.")
		return
	Game.eat(70, 6)
	Game.advance_minutes(20)
	var l: Array = ["Fincanda bir yol görünüyor. Komşu masadaki teyze: \"Zabıta yolu o, her gün yürüyorsun ya.\"",
		"Fincanda bir kuş var. Teyze: \"Haber gelecek.\" Telefonun titredi: operatör kampanyası.",
		"Fincanın dibinde bir dağ çıktı. \"Aşılmaz dert ama sonu ferah\" dediler. Dağın adı: kredi kartı borcu.",
		"Fincanda kalabalık var. Teyze: \"Pazar yerinde bir iş çıkacak sana.\" Teyze biliyor bir şey."]
	Game.toast.emit(String(l[_rng.randi() % l.size()]) + " (enerji +6)")


func _manzara() -> void:
	Game.advance_minutes(20)
	var gece: bool = float(_wd.night_k) > 0.5
	var l: Array = (MANZARA_GECE if gece else MANZARA) if _deniz else (PARK_MANZARA_GECE if gece else PARK_MANZARA)
	var k: String = "bahce_manzara_%d" % Game.day
	var s: String = String(l[_rng.randi() % l.size()])
	if not Game.flags.has(k):
		Game.flags[k] = true
		Game.energy = mini(100, Game.energy + 6)
		Game.stats_changed.emit()
		s += " (enerji +6)"
	Game.toast.emit(s)


func _kedi_sev(i: int) -> void:
	var k: Dictionary = _kediler[i]
	k["bekle"] = 6.0
	k["h"] = k["p"]
	Sfx.play("miyav", -5.0, _rng.randf_range(0.92, 1.15))
	var l: Array = ["Kedi başını avucuna dayadı, mırladı. Masadaki çocuk \"o bizim kedi\" dedi; garson \"herkesin kedisi\" dedi.",
		"Kedi önce koklayıp onayladı, sonra sırt üstü yattı. Bu bir tuzak; karnını sevmeye kalkma.",
		"Kedi ayağına sürtündü, sonra simit kırıntısı olan masaya doğru kararlı adımlarla gitti.",
		"Kedi göz kırptı. Kediler arasında bu \"seni onaylıyorum zabıta\" demek."]
	var s: String = String(l[_rng.randi() % l.size()])
	var fk: String = "bahce_kedi_%d" % Game.day
	if not Game.flags.has(fk):
		Game.flags[fk] = true
		Game.energy = mini(100, Game.energy + 2)
		Game.apply_fx({"vicdan": 1})
		s += " (+2 enerji)"
	Game.toast.emit(s)


func _simit_menu() -> void:
	var m = _wd.main
	_simitci["bekle"] = maxf(float(_simitci["bekle"]), 8.0)
	var opts: Array = []
	opts.append({"t": "Simit al — 20 ₺ (enerji +10)", "cb": m._buy.bind("Simit sıcakmış, susamı avucuna döküldü. Bir martı korkuluktan durumu takip ediyor", 20, 10, 2)})
	opts.append({"t": "Simit + üçgen peynir — 35 ₺ (enerji +14)", "cb": m._buy.bind("Simitçi peyniri tablanın altından çıkardı: \"Çay bahçesi menüsü abi.\"", 35, 14, 3)})
	var rk: String = "bahce_simit_ruhsat_%d_%d" % [int(_v.get("id", 0)), Game.day]
	if not Game.flags.has(rk):
		opts.append({"t": "Seyyar ruhsatını sor (zabıta)", "cb": _simit_ruhsat.bind(rk)})
	m.menu.open("Simitçi — Cüzdan: %s ₺" % Game.fmt(Game.money), opts)


func _simit_ruhsat(rk: String) -> void:
	Game.flags[rk] = true
	if _rng.randf() < 0.6:
		Game.toast.emit("Simitçi kartını tablanın altından çıkardı: ruhsatlı, fırın anlaşmalı. \"Bahçe sahibi de izin verdi abi, sorabilirsin.\"")
	else:
		Game.stat("uyari")
		Game.toast.emit("Ruhsat evde kalmış. Sözlü uyarı verdin; simitçi \"Yarın getiririm\" dedi, bir simit de uzattı. Almadın. (Vicdan sağlam.)")


func _b_denetim(key: String) -> void:
	Game.flags[key] = true
	Game.advance_minutes(10)
	var r: float = _rng.randf()
	if r < 0.5:
		Game.toast.emit("Fiyat listesi kulübede asılı, masalar bahçe sınırında, bardaklar kaynar suda. Çaycı gururla semaverin musluğunu parlattı.")
	elif r < 0.8:
		Game.stat("uyari")
		Game.toast.emit("Dört masa kapının dışına, kaldırıma taşmış. \"Akşam kalabalığı abi\" dediler. Masalar içeri alındı, sözlü uyarı verdin.")
	else:
		Game.stat("uyari")
		Game.toast.emit("Fiyat listesinde çay 10 ₺, adisyonda 15 ₺. Çaycı: \"Liste eski, çay yeni.\" Listeyi yeniletip uyarı yazdın.")
