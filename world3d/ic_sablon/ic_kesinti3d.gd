extends RefCounted
# v291 D-OLAY2 kalan "kesinti karanlığı diğer iç mekânlara": v290'da iş hanına gelen karanlık artık ic_temel3d üzerinden
#  girilen her yeni tür iç mekânda (banka, okul, spor salonu, eczane, dükkânlar, kuyumcu, hamam, benzinlik, oto tamirci,
#  halı saha, internet kafe, kütüphane, düğün salonu, vergi dairesi, POSTAŞ). Mekân elektrik kesintisi alanındaysa:
#  * Jeneratörlü türler (JENERATOR): tavan lambaları yarım güçte ve hafif titrer, parlayan yüzeyler açık kalır, girişte
#    "jeneratör gürüldüyor" notu.
#  * Ötekiler: lambalar neredeyse söner, parlayan her şey (lamba paneli, ekran, tabela ışığı) kararır; kapının yanında ve
#    odanın dibinde birer şarjlı fener titreyerek yanar.
#  * Türe özel karanlık lafları (netkafede biten oyunlar, vergi dairesinde "sistem yok" ama sıra numarası devam...).
#  * Elektrik içerideyken gelirse lambalar yanar, fenerler kalkar, türün kendi lafı geri döner.
#  İş hanı (ishani) kendi düzenini v290'da kurduğu için atlanır; metro ayrı şebekede olduğu için etkilenmez.
# Bağlantı: ic_temel3d._kur (kur), _process (adim, laf), _bos (sıfırla). KAPATMA: ENABLED = false.
# v293: eski zincir mekânlar (kahvehane, lokanta, ocakbaşı, börekçi) de karanlık + fener; ocakbaşı közle, kahvehane tüple
#  idare eder (girişte türe özel not). Açık hava çay bahçesi hariç. KAPATMA: ESKI_ON = false.
const ESKI_ON: bool = true
# v323 D-OLAY2 kalan "karanlıkta türe özel laflar eski mekânların laf havuzuna": kahvehane/lokanta/ocakbaşı/börekçide
#  kesinti sürerken müşteri balonları genel karanlık + türe özel laflardan gelir (ic_temel3d._laf_at). KAPATMA: ESKI_LAF = false.
const ESKI_LAF: bool = true
const ESKI: Array = ["kahvehane", "lokanta", "ocakbasi", "borekci"]
const ESKI_GIRIS: Dictionary = {
	"kahvehane": "Kahvehane mum ışığında. Semaver tüpe bağlanmış, çay kesintisiz; okey taşları el yordamıyla dizildi. Biri: \"Karanlıkta taş çalan olursa Allah'a havale!\"",
	"lokanta": "Lokantada ışık yok ama tencereler hâlâ sıcak. Usta: \"Ocak tüplü, yemek var; kasa elektrikli, hesap yok — şaka şaka, nakit alırız.\"",
	"ocakbasi": "Ocakbaşında tek ışık mangaldaki köz. Usta keyifli: \"Elektrik bizi ilgilendirmez abi, biz ateş devrindeyiz.\"",
	"borekci": "Börekçide fırın sustu; tezgâhta sabahtan kalan son tepsiler. \"Sıcak yok abi, ılık var — o da bitmek üzere.\"",
}

const ENABLED: bool = true
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")
const HARIC: Array = ["ishani", "metro"]
const JENERATOR: Array = ["banka", "eczane", "benzinlik", "dugun", "kuyumcu", "doviz"]
const GENEL_LAF: Array = [
	"Karanlıkta biri: \"Telefonun fenerini aç, ayağıma bastın!\"",
	"\"BOĞAZDAŞ'ı aradım; 'ekiplerimiz çalışıyor' dediler. Ekip nerede, ben de görmek istiyorum.\"",
	"Şarjlı fenerin ışığı biraz daha sarardı. Herkes aynı anda ona baktı.",
	"\"Buzdolabı akmasın diye kapağını açmayın!\" diye seslendi biri.",
]
const JEN_LAF: Array = [
	"Arkadan jeneratörün gürültüsü geliyor; konuşmak için herkes biraz bağırıyor.",
	"\"Jeneratör mazotu akşama yeter mi?\" — \"Yetmezse mum yakarız, eskiden öyleydi.\"",
	"Lambalar jeneratörün devrine göre bir kısılıp bir açılıyor; herkes alışmış.",
]
const TUR_LAF: Dictionary = {
	"banka": ["Veznedar: \"Sistem jeneratörde ama merkez bağlantısı yok. Para var, sistem yok.\"", "Numaratör karanlıkta bile \"B 214\" diye öttü; ekran yok, ses var."],
	"eczane": ["Eczacı: \"İnsülinler dolapta, jeneratör onlar için. Lambaya sıra gelmez.\"", "\"Reçeteyi sisteme giremiyorum, deftere yazıyorum; elektrik gelince işlerim.\""],
	"okul": ["Öğretmen: \"Akıllı tahta gitti çocuklar, tebeşir devri geri döndü!\" Sınıftan alkış.", "Nöbetçi öğrenci: \"Hocam zil de çalmaz artık, teneffüs ne zaman?\""],
	"spor": ["Koşu bandındaki adam bant durunca öne doğru iki adım attı. Kimse görmedi sandı.", "Hoca: \"Elektrik yok, ağırlık var. Ağırlık elektrikle çalışmaz!\""],
	"netkafe": ["Bütün ekranlar aynı anda karardı. Arka sıradan uzun bir \"HAYIIIR!\" yükseldi; maçın son dakikasıymış.", "\"Abi kaydetmiş miydim?\" — \"Bu oyunda kayıt yok kardeşim.\"", "Kafeci: \"Saat işlemiyor, kimse panik yapmasın. Ama çay işliyor.\""],
	"kutuphane": ["Kütüphaneci telefon fenerini tavana tuttu: \"Pencere kenarındaki masalara geçebilirsiniz.\" Masalar on saniyede doldu.", "Karanlıkta biri fısıldadı: \"Sınavım yarın.\" Üç kişi aynı anda \"Benim de\" dedi."],
	"vergi": ["Gişe memuru: \"Sistem yok. Ama sıra numaranızı kaybetmeyin, sistem gelince geçerli.\"", "\"Elektrik gelince vergi de gelir mi?\" — \"O hep gelir.\""],
	"ptt": ["Gişe: \"Kargoyu alırım ama barkod basamam. Elle yazayım, el yazım güzeldir.\"", "Emekli amca: \"Maaş günü elektrik kesilir, hep böyle.\""],
	"hamam": ["Tellak: \"Kazan odunla, elektrik lazım değil! Ama göbek taşını görmek için fener lazım.\"", "Kubbenin fil gözlerinden süzülen ışık şimdi tek aydınlatma; hamam yüz yıl geriye gitti."],
	"oto_tamir": ["Usta: \"Kriko elle, anahtar elle. Kompresör gitti ama usta yerinde.\"", "Çırak: \"Usta, lift havada kaldı!\" — \"Altına girme, elektrik gelsin.\""],
	"halisaha": ["Projektörler sönünce iki takım da topun kimde olduğunu tartıştı. Kimse bilmiyor.", "Saha sahibi: \"Saat işlemez, ücret işler arkadaşlar.\""],
	"dugun": ["Jeneratör orkestraya yetiyor ama ışıklara yetmiyor; halay karanlıkta da devam.", "Gelin fenerle aydınlatılırken fotoğrafçı: \"Bu ışık çok doğal, aslında güzel!\""],
	"kuyumcu": ["Kuyumcu: \"Alarm aküde, kasa kilitli, gönlünüz rahat olsun.\"", "Vitrin ışıkları jeneratörle yanıyor; altınlar yine parlıyor, sadece biraz daha sarı."],
	"kahvehane": ["Okeyci: \"Karanlıkta taşları ezberden diziyorum; kırk yıllık el, göz lazım değil.\" Sonra yanlış taşı attı.",
		"\"Televizyon gitti, maç gitti! Radyosu olan var mı?\" Köşedeki amca cebinden pilli radyo çıkardı; kahvehane alkışladı.",
		"Çaycı: \"Ocak tüplü, çay kesilmez! Elektrik kesilir, çay kesilmez.\"",
		"Tavlacı: \"Zar kaç geldi?\" — \"Göremiyorum.\" — \"O zaman düşeş say.\""],
	"lokanta": ["Usta: \"Kasa sustu, defteri çıkarın! Bugün hesap kâğıtta.\"",
		"Garson tabağı mum ışığında getirdi: \"Romantik menü abi, fiyat aynı.\"",
		"\"Buzdolabı kapalı kalsın, kimse açmasın! Tatlı sona kalırsa erir.\""],
	"ocakbasi": ["Usta közü yelledi: \"Bizim ışık hep buydu zaten; elektrik misafir.\"",
		"Müşteri: \"Kebabın pişip pişmediğini nasıl anlıyorsun?\" Usta: \"Sesinden.\"",
		"Davlumbaz sustu, duman tavanda dolaşıyor. Herkes biraz tütsülendi; kebap daha da güzel koktu."],
	"borekci": ["\"Fırın soğuyor, son tepsi bu!\" Kuyruk bir anda iki katına çıktı.",
		"Börekçi: \"Su böreği dolapta durur, kol böreği beklemez. Kol böreği alın.\"",
		"Çırak telefon feneriyle tezgâhı aydınlatıyor; ustanın bıçağı gene de milimetrik."],
	"benzinlik": ["Pompacı: \"Pompalar jeneratörde abi, kasa da. Kahve makinesi yok ama.\"", "Kasiyer: \"Kart geçmiyor, nakit var mı?\" Herkes cüzdanını karıştırdı."],
}

var _aktif: bool = false
var _tur: String = ""
var _jen: bool = false
var _kon_t: float = 3.0
var _fener: Array = []          # [OmniLight3D, taban enerji]
var _dugum: Array = []
var _glow_koyu: StandardMaterial3D = null
var _koyu_cevrildi: bool = false


func kur(t, tur: String) -> void:
	_aktif = false
	_tur = tur
	if not ENABLED or HARIC.has(tur):
		return
	if bool(t.get("acik_hava")):
		return
	var eski: bool = ESKI.has(tur)
	if eski and not ESKI_ON:
		return
	if not EKES.ENABLED or not EKES.karanlik(Game.venue_pos(t._v) / 8.0):
		return
	_aktif = true
	_jen = JENERATOR.has(tur)
	if _jen:
		Game.toast.emit("İçeride jeneratör gürüldüyor; ışıklar yarım yanıyor.")
		return
	var x0: float = float(t._x0)
	var x1: float = float(t._x1)
	var d: float = float(t._d)
	_fener_koy(t, Vector3(clampf(1.2, x0 + 0.4, x1 - 0.4), 0.0, 0.9))
	_fener_koy(t, Vector3(clampf(x0 + 1.0, x0 + 0.4, x1 - 0.4), 0.0, clampf(d * 0.75, 1.5, d - 0.5)))
	if eski:
		Game.toast.emit(String(ESKI_GIRIS.get(tur, "İçerisi karanlık — elektrik yok.")))
	else:
		Game.toast.emit("İçerisi karanlık — elektrik yok. Kapının yanında bir şarjlı fener yanıyor.")


func aktif() -> bool:
	return _aktif


func adim(t, delta: float) -> void:
	if not _aktif:
		return
	_kon_t -= delta
	if _kon_t <= 0.0:
		_kon_t = 3.0
		if not EKES.karanlik(Game.venue_pos(t._v) / 8.0):
			_bitir(t)
			return
	var tt: float = float(t._t)
	if _jen:
		var k: float = 0.5 + 0.05 * sin(tt * 9.0) + 0.03 * sin(tt * 23.0)
		for l in t._lights:
			(l as OmniLight3D).light_energy *= k
		return
	if not _koyu_cevrildi and _tur != "ocakbasi":       # ocakbaşında köz parlamaya devam eder
		_glow_cevir(t, true)
	for l in t._lights:
		(l as OmniLight3D).light_energy = 0.04
	for i in _fener.size():
		var e: Array = _fener[i]
		var ol: OmniLight3D = e[0]
		if is_instance_valid(ol):
			ol.light_energy = float(e[1]) * (1.0 + 0.1 * sin(tt * 12.0 + float(i) * 2.3) + 0.06 * sin(tt * 6.7 + float(i)))


func laf(tur: String, ll: Array) -> Array:
	if not _aktif:
		return ll
	var r: Array = (JEN_LAF if _jen else GENEL_LAF).duplicate()
	r.append_array(TUR_LAF.get(tur, []))
	return r


func _fener_koy(t, p: Vector3) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cam: SurfaceTool = SurfaceTool.new()
	cam.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kara: Color = Color(0.2, 0.2, 0.22)
	t._b(st, p.x - 0.09, p.y, p.z - 0.09, p.x + 0.09, p.y + 0.05, p.z + 0.09, kara)
	t._b(cam, p.x - 0.07, p.y + 0.05, p.z - 0.07, p.x + 0.07, p.y + 0.24, p.z + 0.07, Color(1.0, 0.93, 0.78))
	t._b(st, p.x - 0.09, p.y + 0.24, p.z - 0.09, p.x + 0.09, p.y + 0.28, p.z + 0.09, kara)
	t._b(st, p.x - 0.06, p.y + 0.28, p.z - 0.01, p.x + 0.06, p.y + 0.34, p.z + 0.01, Color(0.15, 0.15, 0.16))
	var m1: MeshInstance3D = MeshInstance3D.new()
	m1.mesh = st.commit()
	m1.material_override = t._mat
	t._root.add_child(m1)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var m2: MeshInstance3D = MeshInstance3D.new()
	m2.mesh = cam.commit()
	m2.material_override = mat
	m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._root.add_child(m2)
	var ol: OmniLight3D = OmniLight3D.new()
	ol.position = Vector3(p.x, p.y + 0.35, p.z)
	ol.omni_range = 6.0
	ol.light_color = Color(1.0, 0.9, 0.72)
	ol.light_energy = 1.1
	ol.shadow_enabled = false
	t._root.add_child(ol)
	_fener.append([ol, 1.1])
	_dugum.append_array([m1, m2, ol])


# Parlayan yüzeyler bu mekânın ağında koyu kopya malzemeye geçer; ortak _glow'a dokunulmaz.
func _glow_cevir(t, koyu: bool) -> void:
	_koyu_cevrildi = koyu
	if t._root == null or not is_instance_valid(t._root):
		return
	if koyu and _glow_koyu == null:
		_glow_koyu = (t._glow as StandardMaterial3D).duplicate() as StandardMaterial3D
		_glow_koyu.albedo_color = Color(0.14, 0.13, 0.13)
	for c in t._root.get_children():
		if c is MeshInstance3D:
			var mi: MeshInstance3D = c
			if koyu and mi.material_override == t._glow:
				mi.material_override = _glow_koyu
			elif not koyu and _glow_koyu != null and mi.material_override == _glow_koyu:
				mi.material_override = t._glow


func _bitir(t) -> void:
	if _koyu_cevrildi:
		_glow_cevir(t, false)
	_aktif = false
	for n in _dugum:
		if is_instance_valid(n):
			(n as Node).queue_free()
	_fener.clear()
	_dugum.clear()
	Game.toast.emit("Işıklar geldi! İçeriden kısa bir alkış; biri \"Modem kaç dakikada açılır?\" diye sordu.")
