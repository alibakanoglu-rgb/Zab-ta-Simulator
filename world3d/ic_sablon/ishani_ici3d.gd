extends RefCounted
# v183 D-KAT: Çok amaçlı bina — iş hanı / iş merkezi (ic_temel3d.gd tür modülü). Tarif: YAPILACAKLAR "D-KAT", docs/detay-gecesi.md §6.
#  * Bir bina = birden çok mekân: zemin = giriş holü (kat panosu, posta kutuları, kapıcı, asansör, merdiven),
#    üst katlar = diş kliniği, hukuk bürosu, etüt merkezi (dershane), mali müşavir, sigorta/emlak ofisi, konfeksiyon atölyesi,
#    en üstte konut katları. Kat sayısı binanın 3D yüksekliğinden (city3d.height_at) gelir: dışarıdan 5 katlı görünen
#    bina içeride de 5 katlı. Kat planı mekân id'sinden (herkes için aynı).
#  * Asansör (E) ve merdiven (E: zaman + enerji). Asansör denetim etiketi (yeşil/mavi/sarı/kırmızı); kırmızıysa zabıta mühürler,
#    3 gün merdiven. Kat değişimi ic_temel3d.ic_kat_degis(k) ile (oda yeniden kurulur, ertelenmiş çağrı).
#  * Sokakta: kapının üstünde han adı, yanında kat panosu, cephede her ticari katın hizasında kat tabelası
#    ("Dt. Ayşe Kaya Diş Kliniği · 2. Kat"); biri cepheye dik (dikey) tabela.
#  * Zabıta: kat panosu/tabela ruhsatı, girişe yığılmış koli, asansör etiketi, atölye ruhsatı, dershane kapasitesi.
# KAPATMA: ic_temel3d.gd TURLER'den "ishani" satırını sil (ya da IC_ENABLED = false).

const AG = preload("res://world3d/asansor_gecis.gd")    # v243 kat geçişi (AG.ENABLED)
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")   # v288 kesintide asansör çalışmaz
const KESINTI_ASANSOR: bool = true                      # v288 (false: kesintide de asansör çalışır)
const KESINTI_LAF: Array = [
	"Asansörün düğmesine bastın; ışık yanmadı. Kapıcı Hasan Efendi mum ışığında seslendi: \"Elektrik gitti zabıta bey! Jeneratör yalnız benim çaydanlığa yetiyor.\"",
	"Asansör kapısında el yazısıyla kâğıt: \"ELEKTRİK YOK. İÇERİDE KİMSE KALMADI, KONTROL ETTİK.\" Altına başka bir kalemle: \"Ben kaldım, 2. kat arası — şaka şaka.\"",
	"Asansör sessiz. Merdiven boşluğundan telefon fenerleri iniyor; üçüncü kattaki diş kliniğinin hastası ağzı uyuşuk, \"Daha dolgu yapılmadı\" diye mırıldanıyor.",
]
# v290 D-OLAY2 kalan "kesintide iş hanı içinin karanlık/fenerli görünmesi": kesinti alanındaki iş hanında tavan lambaları
#  neredeyse söner, parlayan her şey (lamba paneli, asansör göstergesi, ekranlar) kararır; holde kapıcının mumu + şarjlı fener,
#  katlarda kapı yanında ve odanın dibinde şarjlı fener titreyerek yanar. Elektrik gelince her şey kendiliğinden geri döner.
#  KAPATMA: KESINTI_KARANLIK = false.
const KESINTI_KARANLIK: bool = true
const KAGIT_KALK: bool = true                         # v341 elektrik gelince holdeki "ELEKTRİK YOK" kâğıdı kalkar
const KARANLIK_LAF: Array = [
	"Karanlıkta biri: \"Telefonun feneri açık mı? Yüzüme tutma kardeşim!\"",
	"\"Bilgisayar kapandı, kaydetmemiştim...\" Derin bir iç çekiş.",
	"\"BOĞAZDAŞ'ı aradım, 'ekiplerimiz çalışıyor' dediler. Hangi ekip, nerede çalışıyor?\"",
	"Şarjlı fenerin pili azaldı; ışık biraz daha sarardı. Herkes ona baktı.",
	"\"Modem gitti, internet gitti, ben de gidiyorum.\" — \"Mesai bitmedi!\"",
	"Mum ışığında biri çay demledi; kokusu bütün kata yayıldı.",
]
const KAT_H: float = 3.2
const EN_COK: int = 22
const SOYAD: Array = ["Yılmaz", "Kaya", "Demir", "Şahin", "Çelik", "Yıldız", "Aydın", "Öztürk", "Arslan", "Doğan", "Kılıç", "Korkmaz", "Erdem", "Koç", "Tekin", "Ünal"]
const AD: Array = ["Ayşe", "Mehmet", "Zeynep", "Murat", "Elif", "Hakan", "Selin", "Burak", "Gül", "Kemal", "Derya", "Serkan", "Nur", "Levent"]
const MARKA: Array = ["Zirve", "Başarı", "Hedef", "Doruk", "Pusula", "Anahtar", "Güven", "Mavi", "Lale", "Çınar", "Martı", "Yıldız"]
const TUR_AD: Dictionary = {"dis": "Diş Kliniği", "avukat": "Hukuk Bürosu", "dershane": "Etüt Merkezi", "muhasebe": "Mali Müşavirlik",
	"sigorta": "Sigorta Acentesi", "emlak": "Gayrimenkul", "atolye": "Konfeksiyon Atölyesi", "konut": "Daireler"}
const TUR_RENK: Dictionary = {"dis": Color(0.15, 0.45, 0.75), "avukat": Color(0.12, 0.15, 0.3), "dershane": Color(0.95, 0.5, 0.1),
	"muhasebe": Color(0.2, 0.38, 0.32), "sigorta": Color(0.75, 0.15, 0.15), "emlak": Color(0.95, 0.8, 0.15), "atolye": Color(0.45, 0.45, 0.48)}
const ETIKET: Array = [["yeşil", Color(0.2, 0.7, 0.3)], ["mavi", Color(0.2, 0.45, 0.85)], ["sarı", Color(0.95, 0.8, 0.15)], ["kırmızı", Color(0.85, 0.15, 0.15)]]
const ASANSOR_LAF: Array = ["Asansörde \"En fazla 4 kişi\" yazıyor; içeride 6 kişi, bir koli ve bir bisiklet var. Kimse nefes almadı.",
	"Asansör her katta durdu, kapı açıldı, kimse binmedi. Bina bunu her gün yapıyormuş.",
	"Asansör aynasında kendine baktın. Yelek yakışmış. Kapı açılınca biri seni aynaya bakarken yakaladı.",
	"Asansörde biri telefonda bağırıyor: \"Asansördeyim, çekmiyor!\" Çekiyordu.",
	"Asansör hafifçe sallandı. Yanındaki amca: \"Hep yapar, alışırsın.\" Alışmak istemedin."]
const MERDIVEN_LAF: Array = ["Mermer basamaklar ortadan aşınmış: yetmiş yılın ayak izi. Sahanlıkta bir saksı sardunya.",
	"Merdiven boşluğunda kızartma kokusu: birisi öğle yemeğini ofiste yapıyor.",
	"Sahanlıkta \"Merdivenleri kirletmeyelim — Yönetim\" yazısı. Altında bir izmarit.",
	"Kat aralarında ışık otomatik; yarı yolda söndü. El yordamıyla düğmeyi buldun."]


# ---------- kat planı ----------
# [{"tur": "hol"}, {"tur": "dis", "ad": "Dt. ..."}, ...] — indis = kat.
static func plan(t, v: Dictionary) -> Array:
	var id: int = int(v.get("id", 0))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = id * 131 + 7
	var n: int = 4
	if t != null and t._wd != null and t._wd.get("city") != null:
		var c: Dictionary = t._cerceve(v)
		var p: Vector2 = (Vector2(c["a"]) + Vector2(c["f"]) * 6.0) * 8.0
		var h: float = float(t._wd.city.height_at_px(p))
		if h > 1.0:
			n = int((h - 0.4) / KAT_H)
	var ust: int = clampi(n - 1, 1, 7)
	var ad: String = String(v.get("n", ""))
	var havuz: Array = ["dis", "dis", "avukat", "avukat", "dershane", "dershane", "muhasebe", "sigorta", "emlak"]
	if ad.contains("Hanı"):
		havuz = ["atolye", "atolye", "atolye", "muhasebe", "sigorta", "emlak", "avukat"]
	if ad.contains("Tıp"):
		havuz = ["dis", "dis", "dis", "avukat", "muhasebe"]
	var sonuc: Array = [{"tur": "hol", "ad": "Giriş holü"}]
	var kullanilan: Array = []
	for k in range(1, ust + 1):
		var tur: String = ""
		if k >= 5 or (k == ust and ust >= 4):
			tur = "konut"
		else:
			for _i in range(6):
				tur = String(havuz[rng.randi() % havuz.size()])
				if not kullanilan.has(tur):
					break
		kullanilan.append(tur)
		var s1: String = String(SOYAD[rng.randi() % SOYAD.size()])
		var a1: String = String(AD[rng.randi() % AD.size()])
		var m1: String = String(MARKA[rng.randi() % MARKA.size()])
		var isim: String = ""
		match tur:
			"dis":
				isim = "Dt. %s %s Diş Kliniği" % [a1, s1]
			"avukat":
				isim = "Av. %s %s Hukuk Bürosu" % [a1, s1]
			"dershane":
				isim = "%s Etüt Merkezi" % m1
			"muhasebe":
				isim = "SMMM %s %s Mali Müşavirlik" % [a1, s1]
			"sigorta":
				isim = "%s Sigorta Acentesi" % m1
			"emlak":
				isim = "%s Gayrimenkul" % m1
			"atolye":
				isim = "%s Konfeksiyon Atölyesi" % s1
			_:
				isim = "Daire %d-%d" % [k * 2 - 1, k * 2]
		sonuc.append({"tur": tur, "ad": isim})
	return sonuc


static func etiket(v: Dictionary) -> int:
	var e: int = (int(v.get("id", 0)) * 37 + 11) % 20
	if e < 9:
		return 0
	if e < 14:
		return 1
	if e < 18:
		return 2
	return 3


static func muhurlu(v: Dictionary) -> bool:
	return int(Game.flags.get("asansor_muhur_%d" % int(v.get("id", 0)), -1)) >= Game.day


static func acik_ozel(_v: Dictionary) -> bool:
	return false


var _plan: Array = []
var _k: int = 0
var _tur: String = "hol"
var _nok: Array = []                     # {"p": Vector2, "r": float, "ad", "alt", "id"}
var _koli: bool = false
var _karanlik: bool = false              # v290 kesinti: bu kat karanlık
var _kon_t: float = 3.0
var _mum: Array = []                     # [OmniLight3D, taban enerji]
var _mum_dugum: Array = []               # mum/fener ağları (elektrik gelince silinir)
var _glow_koyu: StandardMaterial3D = null
# v337 D-KAT2 (d) kalan: asansörle üst kata gelince kapının önünde asansör bekleyen biri. KAPATMA: BEKLEYEN_ON = false.
const BEKLEYEN_ON: bool = true
const BEKLEYEN_TIP: Array = ["yaya_teyze_1", "yaya_esnaf_1", "yaya_genc_2", "yaya_amca_1", "yaya_asosyal_1"]
const BEKLEYEN_LAF: Dictionary = {
	"dis": ["Kapının önünde yanağı şiş bir amca bekliyor: \"İniyor mu? Uyuşukluk geçmeden eve varayım.\"",
		"Asansörün önünde bir anne, elinde balonla çocuk: \"Diş perisi gelecek mi anne?\" \"Önce asansör gelsin.\""],
	"avukat": ["Kapıda takım elbiseli biri dosyalarını göğsüne bastırmış bekliyor: \"Duruşmaya yetişmem lazım, siz binmeyin isterseniz.\""],
	"dershane": ["Asansörün önü öğrenci dolu; biri düğmeye beş kez bastı. \"Hoca merdivenden insin dedi ama...\""],
	"muhasebe": ["Elinde bir koli fatura, kolunda bir koli daha: \"Beyanname son gün abi, asansör de bugün mü yavaşladı?\""],
	"atolye": ["Kapıda kucağında top top kumaş taşıyan bir çırak: \"Abi tutar mısın kapıyı, kumaş kayıyor!\""],
	"konut": ["Kapının önünde market poşetleriyle bir teyze: \"Oh, geldi! Bu asansör bazen beni unutuyor evladım.\"",
		"Kapının önünde köpeğini kucaklamış bir genç: \"Merdivenden inmiyor, asansörü seviyor. Prens.\""]}
const GENEL_LAF: Array = ["Kapının önünde biri bekliyor; sen çıkarken hızla bindi ve \"kapat\" düğmesine bastı. Kapı yine de 8 saniye bekledi.",
	"Kapının önünde iki kişi bekliyor: biri yukarı, biri aşağı düğmesine basmış. Asansör kararsız."]
static var _asansorle: bool = false
var _bekleyen: String = ""
# v366 D-KAT2 (d) kalan: bekleyen biri 7-12 sn sonra asansörü çağırır: "ding", kapı kanatları açılır, kabine yürür,
#  kapılar kapanır ve gider (kapı göstergesi bir kat aşağı/yukarı sayar). KAPATMA: BINIS_ON = false (kapılar sabit,
#  bekleyen hep orada durur).
const BINIS_ON: bool = true
const KANAT_SURE: float = 0.7
var _kanat: Array = []                   # [sol MeshInstance3D, sağ MeshInstance3D]
var _bin: Dictionary = {}                # {"e": npc sözlüğü, "faz", "t", "ac": 0..1}
var _ding: AudioStreamPlayer3D = null


func _n(p: Vector2, r: float, ad: String, alt: String, id: String) -> void:
	_nok.append({"p": p, "r": r, "ad": ad, "alt": alt, "id": id})


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_plan = plan(t, t._v)
	_k = clampi(int(t.ic_kat), 0, _plan.size() - 1)
	_tur = String((_plan[_k] as Dictionary)["tur"])
	_nok.clear()
	_kanat = []                                  # v366: eski katın kanatları (root ile birlikte silindi)
	_ding = null
	match _tur:
		"hol":
			_hol(t, st, gl, wn)
		"konut":
			_konut(t, st, gl, wn)
		_:
			_ofis(t, st, gl, wn)
	if _k > 0:
		_asansor_kapi(t, st, gl)
	_mum.clear()
	_mum_dugum.clear()
	_glow_koyu = null
	_karanlik = KESINTI_KARANLIK and kesintide(t._v)
	if _karanlik:
		_karanlik_kur(t)


func _asansor_kapi(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	# üst katta kapı boşluğu = asansör + merdiven sahanlığı
	t._b(st, -0.95, 0.0, 0.0, 0.95, 2.55, 0.08, Color(0.55, 0.56, 0.58))
	if BINIS_ON and t._root != null:
		t._b(st, -0.8, 0.0, 0.08, 0.8, 2.2, 0.085, Color(0.42, 0.38, 0.33))          # v366 kabin içi (kapı açılınca görünür)
		t._b(gl, -0.6, 2.12, 0.086, 0.6, 2.16, 0.088, Color(1.0, 0.92, 0.75))         # kabin tavan ışığı
		_kanat_kur(t)
	else:
		t._b(st, -0.8, 0.0, 0.08, -0.02, 2.2, 0.11, Color(0.78, 0.8, 0.83))
		t._b(st, 0.02, 0.0, 0.08, 0.8, 2.2, 0.11, Color(0.78, 0.8, 0.83))
	t._b(gl, -0.2, 2.3, 0.09, 0.2, 2.48, 0.12, Color(0.95, 0.3, 0.15))
	t._yazi("%d" % _k, Vector3(0.0, 2.39, 0.13), 0.0, 26, Color(1.0, 0.95, 0.85))
	t._b(gl, 1.05, 1.1, 0.02, 1.15, 1.3, 0.06, Color(0.9, 0.9, 0.95))
	t._yazi("← Merdiven", Vector3(-1.6, 2.2, 0.03), 0.0, 18, Color(0.3, 0.3, 0.32))


func _hol(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var v: Dictionary = t._v
	t._oda(st, gl, wn, -5.0, 5.0, 9.0, 3.4, Color(0.62, 0.6, 0.58), Color(0.54, 0.52, 0.5), Color(0.9, 0.87, 0.8), Color(0.74, 0.69, 0.6), 1.1, Color(0.95, 0.95, 0.93), 0.5)
	# asansör (arka duvar ortası)
	var et: int = etiket(v)
	t._b(st, -1.05, 0.0, 8.85, 1.05, 2.5, 9.0, Color(0.55, 0.56, 0.58))
	var muh: bool = muhurlu(v)
	t._b(st, -0.8, 0.0, 8.8, -0.02, 2.2, 8.85, Color(0.78, 0.8, 0.83))
	t._b(st, 0.02, 0.0, 8.8, 0.8, 2.2, 8.85, Color(0.78, 0.8, 0.83))
	t._b(gl, -0.2, 2.3, 8.82, 0.2, 2.45, 8.85, Color(0.95, 0.3, 0.15))
	t._yazi("0", Vector3(0.0, 2.37, 8.8), PI, 24, Color(1.0, 0.95, 0.85))
	t._b(st, 1.2, 1.35, 8.95, 1.5, 1.65, 9.0, ETIKET[et][1])
	t._yazi("Periyodik kontrol", Vector3(1.35, 1.75, 8.94), PI, 12, Color(0.2, 0.2, 0.2))
	if muh:
		t._b(st, -0.85, 0.9, 8.78, 0.85, 1.3, 8.8, Color(0.95, 0.95, 0.9))
		t._yazi("MÜHÜRLÜDÜR\nZABITA", Vector3(0.0, 1.1, 8.77), PI, 20, Color(0.8, 0.1, 0.1))
	elif et == 3:
		t._yazi("Asansör arızalı\nmerdiveni kullanın\n(ama çalışıyor)", Vector3(-1.9, 1.6, 8.97), PI, 16, Color(0.2, 0.2, 0.25))
	t._blk(-1.05, 8.6, 1.05, 9.0)
	_n(Vector2(0.0, 7.9), 1.2, "Asansör", "E: kat seç · etiketi incele", "asansor")
	# merdiven (sol arka; arka duvara doğru yükselir)
	for i in range(12):
		var z0: float = 4.5 + float(i) * 0.375
		t._b(st, -5.0, 0.0, z0, -3.3, 0.25 * float(i + 1), z0 + 0.375, Color(0.8, 0.78, 0.74) if i % 2 == 0 else Color(0.76, 0.74, 0.7))
	t._b(st, -3.3, 0.0, 4.5, -3.25, 0.9, 4.55, Color(0.35, 0.25, 0.18))
	for i2 in range(6):
		var z1: float = 4.5 + float(i2) * 0.75
		t._b(st, -3.31, 0.25 * float(i2 * 2) + 0.2, z1, -3.26, 0.25 * float(i2 * 2) + 1.1, z1 + 0.04, Color(0.3, 0.3, 0.32))
	for i3 in range(6):
		var z2: float = 4.5 + float(i3) * 0.75
		var yr: float = 0.25 * float(i3 * 2) + 1.05
		t._b(st, -3.33, yr, z2, -3.23, yr + 0.06, z2 + 0.78, Color(0.35, 0.25, 0.18))
	t._blk(-5.0, 4.5, -3.2, 9.0)
	_n(Vector2(-2.7, 4.9), 1.0, "Merdiven", "E: merdivenle çık", "merdiven")
	# posta kutuları (sol duvar) + aidat listesi
	for r in range(3):
		for c in range(5):
			t._b(st, -5.0, 1.0 + float(r) * 0.3, 1.4 + float(c) * 0.42, -4.85, 1.27 + float(r) * 0.3, 1.78 + float(c) * 0.42, Color(0.55, 0.45, 0.3) if (r + c) % 3 else Color(0.5, 0.4, 0.28))
	t._yazi("AİDAT ÖDEMEYENLER\nDaire 4, Daire 9, 3. kat (yine)", Vector3(-4.98, 2.25, 2.4), PI * 0.5, 16, Color(0.6, 0.1, 0.1))
	# kat panosu (sağ duvar)
	t._b(st, 4.85, 0.95, 1.7, 5.0, 2.65, 3.7, Color(0.15, 0.15, 0.17))
	var satir: String = "KAT PANOSU\n"
	for k in range(_plan.size() - 1, 0, -1):
		satir += "%d — %s\n" % [k, String((_plan[k] as Dictionary)["ad"])]
	satir += "Z — Giriş · Kapıcı"
	t._yazi(satir, Vector3(4.83, 1.8, 2.7), -PI * 0.5, 14, Color(0.95, 0.9, 0.7))
	_n(Vector2(4.0, 2.7), 1.0, "Kat panosu", "E: oku · tabela denetimi", "pano")
	# kapıcı masası (sağ arka)
	t._b(st, 2.5, 0.0, 6.4, 4.3, 0.95, 7.0, Color(0.45, 0.32, 0.2))
	t._b(st, 3.5, 0.95, 6.5, 3.9, 1.25, 6.8, Color(0.1, 0.1, 0.12))
	t._b(gl, 3.52, 0.98, 6.49, 3.88, 1.22, 6.5, Color(0.4, 0.55, 0.9))
	t._b(st, 2.7, 0.95, 6.5, 2.85, 1.05, 6.6, Color(0.95, 0.95, 0.95))
	t._blk(2.5, 6.4, 4.3, 7.0)
	t._yazi("Kapıcı: Hasan Efendi\nEkmek siparişi 07.30'a kadar", Vector3(4.98, 2.0, 7.4), -PI * 0.5, 14, Color(0.25, 0.25, 0.28))
	# saksı + paspas
	t._b(st, 4.3, 0.0, 8.3, 4.8, 0.45, 8.8, Color(0.6, 0.35, 0.2))
	t._b(st, 4.2, 0.45, 8.2, 4.9, 1.3, 8.9, Color(0.25, 0.5, 0.25))
	t._blk(4.2, 8.2, 5.0, 9.0)
	t._b(st, -0.7, 0.0, 0.4, 0.7, 0.02, 1.1, Color(0.4, 0.2, 0.15))
	# girişe yığılmış koliler (zabıta işi) — gün başına değişir
	_koli = (int(v.get("id", 0)) + Game.day) % 2 == 0 and not Game.flags.has("han_koli_%d_%d" % [int(v.get("id", 0)), Game.day])
	if _koli:
		var kc: Array = [Color(0.62, 0.45, 0.28), Color(0.7, 0.52, 0.32), Color(0.58, 0.42, 0.26)]
		for q in range(5):
			var qx: float = -2.9 + float(q % 3) * 0.42
			var qy: float = 0.4 * floorf(float(q) / 3.0)
			t._b(st, qx, qy, 1.2, qx + 0.4, qy + 0.4, 1.7, kc[q % 3])
		t._blk(-2.9, 1.2, -1.6, 1.7)
		_n(Vector2(-1.2, 1.8), 0.9, "Girişe yığılmış koliler", "E: kaldırt (zabıta)", "koli")
	t._levha(st, String(v.get("n", "İŞ HANI")).to_upper(), 2.8, 2.95, 3.2, 0.35, Color(0.2, 0.2, 0.22), Color(0.95, 0.85, 0.5), 26)
	for lz in [2.0, 6.0]:
		t._lamba(st, gl, 0.0, float(lz), true, Color(1.0, 0.95, 0.85))


func _oda_renk(tur: String) -> Array:
	match tur:
		"dis":
			return [Color(0.92, 0.93, 0.95), Color(0.86, 0.88, 0.92), Color(0.97, 0.98, 0.99), Color(0.55, 0.78, 0.9)]
		"avukat":
			return [Color(0.5, 0.35, 0.22), Color(0.45, 0.31, 0.2), Color(0.93, 0.9, 0.82), Color(0.4, 0.27, 0.16)]
		"dershane":
			return [Color(0.62, 0.64, 0.66), Color(0.58, 0.6, 0.62), Color(0.97, 0.94, 0.78), Color(0.25, 0.4, 0.7)]
		"muhasebe":
			return [Color(0.42, 0.46, 0.55), Color(0.4, 0.44, 0.52), Color(0.95, 0.95, 0.93), Color(0.6, 0.62, 0.65)]
		"atolye":
			return [Color(0.55, 0.55, 0.53), Color(0.52, 0.52, 0.5), Color(0.9, 0.9, 0.87), Color(0.5, 0.55, 0.6)]
		_:
			return [Color(0.8, 0.78, 0.74), Color(0.74, 0.72, 0.68), Color(0.96, 0.95, 0.92), Color(0.45, 0.5, 0.6)]


func _ofis(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var rk: Array = _oda_renk(_tur)
	t._oda(st, gl, wn, -5.0, 5.0, 8.0, 3.0, rk[0], rk[1], rk[2], rk[3], 0.9, Color(0.96, 0.96, 0.95), 0.6)
	var ad: String = String((_plan[_k] as Dictionary)["ad"])
	t._levha(st, ad.to_upper(), 0.0, 2.6, 6.2, 0.38, TUR_RENK.get(_tur, Color(0.3, 0.3, 0.3)), Color(1, 0.97, 0.9) if _tur != "emlak" else Color(0.1, 0.1, 0.1), 24)
	match _tur:
		"dis":
			_dis_kur(t, st, gl)
		"avukat":
			_avukat_kur(t, st, gl)
		"dershane":
			_dershane_kur(t, st, gl)
		"muhasebe":
			_muhasebe_kur(t, st, gl)
		"atolye":
			_atolye_kur(t, st, gl)
		_:
			_acente_kur(t, st, gl)
	for lx in [-2.5, 2.5]:
		for lz in [2.5, 5.8]:
			t._lamba(st, gl, float(lx), float(lz), true, Color(0.97, 0.99, 1.0))


# Oturak + sırtlık (yaw: oturanın baktığı yön; 0 = kapıya doğru)
func _koltuk(t, st: SurfaceTool, x: float, z: float, yaw: float, col: Color) -> void:
	t._b(st, x - 0.23, 0.0, z - 0.23, x + 0.23, 0.45, z + 0.23, col)
	var bx: float = sin(yaw) * 0.22
	var bz: float = cos(yaw) * 0.22
	if absf(cos(yaw)) > 0.5:
		t._b(st, x + bx - 0.23, 0.45, z + bz - 0.03, x + bx + 0.23, 1.0, z + bz + 0.03, col.darkened(0.15))
	else:
		t._b(st, x + bx - 0.03, 0.45, z + bz - 0.23, x + bx + 0.03, 1.0, z + bz + 0.23, col.darkened(0.15))
	t._blk(x - 0.2, z - 0.2, x + 0.2, z + 0.2)


func _otur(t, ad: String, x: float, z: float, yaw: float, el: String) -> void:
	if t._npc.size() >= EN_COK:
		return
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return
	var hp: Vector3 = Vector3(x, 0.52, z)
	var b: Basis = Basis(Vector3.UP, yaw)
	var n: Node3D = d["n"]
	n.transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = el
	t._npc.append({"d": d, "kip": "koltuk", "sd": x * 2.3 + z, "n": n, "p": Vector2(x, z)})


func _masa_kutu(t, st: SurfaceTool, x0: float, z0: float, x1: float, z1: float, col: Color) -> void:
	t._b(st, x0, 0.72, z0, x1, 0.77, z1, col)
	t._b(st, x0 + 0.03, 0.0, z0 + 0.03, x0 + 0.08, 0.72, z1 - 0.03, col.darkened(0.3))
	t._b(st, x1 - 0.08, 0.0, z0 + 0.03, x1 - 0.03, 0.72, z1 - 0.03, col.darkened(0.3))
	t._blk(x0, z0, x1, z1)


func _ekran(t, st: SurfaceTool, gl: SurfaceTool, x: float, z: float) -> void:
	t._b(st, x - 0.28, 0.77, z - 0.02, x + 0.28, 1.12, z + 0.02, Color(0.1, 0.1, 0.12))
	t._b(gl, x - 0.25, 0.8, z + 0.02, x + 0.25, 1.09, z + 0.025, Color(0.6, 0.75, 0.95))      # ekran yüzü +z (oturan tarafa)


func _mesai() -> bool:
	var h: float = Game.hour()
	var wd: int = Game.weekday()
	match _tur:
		"dershane":
			return (wd < 5 and h >= 14.0 and h < 21.5) or (wd == 5 and h >= 9.0 and h < 18.0)
		"atolye":
			return wd < 6 and h >= 8.0 and h < 20.0
		_:
			return wd < 5 and h >= 9.0 and h < 18.5 or (wd == 5 and h >= 10.0 and h < 14.0)


func _dis_kur(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	# sekreter bankosu (sağ ön), bekleme koltukları (sol duvar), buzlu cam bölme, arkada diş ünitesi
	t._b(st, 1.8, 0.0, 2.2, 4.4, 1.05, 2.8, Color(0.95, 0.95, 0.97))
	t._b(st, 1.75, 1.05, 2.15, 4.45, 1.1, 2.85, Color(0.55, 0.78, 0.9))
	_ekran(t, st, gl, 3.6, 2.6)
	t._blk(1.8, 2.2, 4.4, 2.8)
	_n(Vector2(3.0, 1.7), 1.1, "Sekreter", "E: muayene · diş taşı · denetim", "dis")
	for i in range(4):
		_koltuk(t, st, -4.55, 2.2 + float(i) * 0.7, -PI * 0.5, Color(0.3, 0.55, 0.7))
	t._b(st, -3.9, 0.0, 2.6, -3.4, 0.4, 4.0, Color(0.85, 0.85, 0.85))
	t._b(st, -3.85, 0.4, 2.8, -3.5, 0.43, 3.2, Color(0.9, 0.3, 0.35))
	t._b(st, -3.85, 0.4, 3.4, -3.5, 0.43, 3.8, Color(0.3, 0.6, 0.9))
	t._blk(-3.9, 2.6, -3.4, 4.0)
	# buzlu cam bölme z = 5.2 (ortada kapı)
	for sx in [-1.0, 1.0]:
		var a0: float = 0.6 * float(sx)
		var a1: float = 5.0 * float(sx)
		t._b(st, minf(a0, a1), 0.0, 5.15, maxf(a0, a1), 0.1, 5.25, Color(0.7, 0.72, 0.75))
		t._b(st, minf(a0, a1), 0.9, 5.18, maxf(a0, a1), 1.8, 5.22, Color(0.85, 0.92, 0.95))
		t._b(st, minf(a0, a1), 2.3, 5.15, maxf(a0, a1), 2.4, 5.25, Color(0.7, 0.72, 0.75))
		t._b(st, a0 - 0.05, 0.0, 5.15, a0 + 0.05, 2.4, 5.25, Color(0.7, 0.72, 0.75))
		t._blk(minf(a0, a1), 5.1, maxf(a0, a1), 5.3)
	# diş ünitesi
	t._b(st, 0.9, 0.0, 6.0, 1.9, 0.35, 7.4, Color(0.9, 0.9, 0.92))
	t._b(st, 1.0, 0.35, 6.3, 1.8, 0.55, 7.5, Color(0.2, 0.55, 0.65))
	t._b(st, 1.0, 0.55, 7.3, 1.8, 1.1, 7.5, Color(0.2, 0.55, 0.65))
	t._b(st, 2.4, 0.0, 6.6, 2.5, 1.9, 6.7, Color(0.75, 0.75, 0.78))
	t._b(st, 1.2, 1.85, 6.55, 2.5, 1.9, 6.75, Color(0.75, 0.75, 0.78))
	t._b(gl, 1.1, 1.7, 6.5, 1.5, 1.85, 6.8, Color(1.0, 0.98, 0.9))
	t._b(st, 2.1, 0.8, 5.6, 2.7, 0.85, 6.1, Color(0.85, 0.85, 0.88))
	t._blk(0.9, 6.0, 2.7, 7.5)
	t._b(st, -4.0, 0.0, 7.4, -2.0, 0.9, 8.0, Color(0.95, 0.95, 0.95))
	t._yazi("Tıbbi atık", Vector3(-4.6, 0.6, 7.5), PI, 14, Color(0.8, 0.2, 0.1))
	t._b(st, -4.8, 0.0, 7.3, -4.4, 0.55, 7.7, Color(0.9, 0.75, 0.15))
	t._blk(-4.8, 7.3, -2.0, 8.0)
	t._yazi("Lütfen sıranızı bekleyiniz.\nAcil hastalar sekretere başvursun.", Vector3(-4.98, 1.9, 3.2), PI * 0.5, 16, Color(0.2, 0.3, 0.4))
	if _mesai():
		t._isci("yaya_teyze_2", 3.0, 3.3, 0.0, "kasa")
		t._isci("yaya_asosyal_3", 2.0, 6.5, PI * 0.5, "dur")
		var hav: Array = ["yaya_teyze_1", "yaya_amca_1", "yaya_genc_1", "yaya_amca_2", "yaya_teyze_3"]
		var el: Array = ["telefon", "", "gazete", "uyu"]
		var kac: int = 1 + t._rng.randi() % 3
		for i2 in range(kac):
			_otur(t, String(hav[t._rng.randi() % hav.size()]), -4.5, 2.2 + float(i2) * 0.7, -PI * 0.5, String(el[t._rng.randi() % el.size()]))
		_otur(t, "yaya_genc_2", 1.4, 6.8, 0.0, "")


func _avukat_kur(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	var kit: Array = [Color(0.55, 0.12, 0.12), Color(0.15, 0.35, 0.2), Color(0.15, 0.2, 0.45), Color(0.6, 0.5, 0.25)]
	t._b(st, -4.6, 0.0, 7.55, 4.6, 2.4, 8.0, Color(0.38, 0.25, 0.15))
	for r in range(4):
		var y: float = 0.25 + float(r) * 0.55
		var x: float = -4.5
		while x < 4.4:
			var w: float = t._rng.randf_range(0.05, 0.09)
			t._b(st, x, y, 7.5, x + w, y + t._rng.randf_range(0.3, 0.42), 7.56, kit[t._rng.randi() % kit.size()])
			x += w + 0.01
	t._blk(-4.6, 7.5, 4.6, 8.0)
	_masa_kutu(t, st, -1.3, 5.6, 1.3, 6.4, Color(0.35, 0.22, 0.12))
	t._b(st, -0.9, 0.77, 5.8, -0.4, 0.95, 6.2, Color(0.95, 0.93, 0.88))
	t._b(st, 0.3, 0.77, 5.9, 0.8, 0.8, 6.3, Color(0.2, 0.2, 0.2))
	_koltuk(t, st, 0.0, 6.9, 0.0, Color(0.15, 0.12, 0.1))
	_koltuk(t, st, -0.6, 4.9, PI, Color(0.45, 0.3, 0.2))
	_koltuk(t, st, 0.6, 4.9, PI, Color(0.45, 0.3, 0.2))
	_masa_kutu(t, st, -4.7, 2.8, -3.8, 4.1, Color(0.4, 0.28, 0.16))
	_ekran(t, st, gl, -4.0, 3.45)
	_koltuk(t, st, -3.3, 3.4, PI * 0.5, Color(0.2, 0.2, 0.22))
	for i in range(3):
		t._b(st, 4.45, 0.0, 2.0 + float(i) * 0.9, 5.0, 1.35, 2.85 + float(i) * 0.9, Color(0.55, 0.57, 0.6))
	t._blk(4.4, 2.0, 5.0, 4.7)
	t._yazi("\"Adalet mülkün temelidir.\"\n— duvar takvimi", Vector3(-4.98, 2.0, 5.6), PI * 0.5, 16, Color(0.3, 0.2, 0.1))
	_n(Vector2(1.3, 4.6), 1.2, "Avukat", "E: danış · kartvizit · denetim", "avukat")
	if _mesai():
		_otur(t, "yaya_asosyal_1", 0.0, 6.9, 0.0, "")
		_otur(t, "yaya_genc_3", -3.3, 3.4, PI * 0.5, "telefon")
		if t._rng.randf() < 0.7:
			_otur(t, "yaya_esnaf_1" if t._rng.randf() < 0.5 else "yaya_teyze_1", -0.6, 4.9, PI, "")


func _dershane_kur(t, st: SurfaceTool, _gl: SurfaceTool) -> void:
	t._b(st, -2.6, 0.85, 7.9, 2.6, 2.25, 8.0, Color(0.97, 0.97, 0.97))
	t._yazi("TYT DENEME — 3. OTURUM\nMatematik: 40 soru / 45 dk\n\"Kalemler masaya!\"", Vector3(0.0, 1.55, 7.88), PI, 22, Color(0.15, 0.25, 0.6))
	var gun: int = 187 - int(Game.day % 180)
	t._yazi("YKS'YE %d GÜN" % gun, Vector3(-4.98, 2.1, 4.5), PI * 0.5, 30, Color(0.85, 0.2, 0.1))
	t._yazi("Geçen yılın derecelileri:\n\"Hepsi bizim öğrencimiz\"", Vector3(4.98, 1.9, 4.0), -PI * 0.5, 16, Color(0.2, 0.3, 0.5))
	var ogr: Array = []
	for r in range(3):
		for c in range(4):
			var x: float = [-3.6, -1.4, 1.4, 3.6][c]
			var z: float = 2.9 + float(r) * 1.35
			_masa_kutu(t, st, x - 0.55, z, x + 0.55, z + 0.5, Color(0.75, 0.6, 0.4))
			_koltuk(t, st, x, z - 0.35, PI, Color(0.2, 0.35, 0.65))
			ogr.append(Vector2(x, z - 0.35))
	# broşür standı (sağ ön)
	t._b(st, 3.8, 0.0, 0.9, 4.6, 1.3, 1.3, Color(0.95, 0.5, 0.1))
	t._yazi("KAYITLAR BAŞLADI\nErken kayda %30", Vector3(4.2, 1.6, 0.88), 0.0, 16, Color(0.95, 0.5, 0.1))
	t._yazi("KAYITLAR BAŞLADI\nErken kayda %30", Vector3(4.2, 1.6, 1.32), PI, 16, Color(0.95, 0.5, 0.1))
	t._blk(3.8, 0.9, 4.6, 1.3)
	_n(Vector2(3.0, 1.4), 1.1, "Danışma", "E: broşür · deneme sorusu · denetim", "dershane")
	var h: float = Game.hour()
	var kac: int = 0
	if _mesai():
		kac = 8 + t._rng.randi() % 4 if h >= 16.0 else 3 + t._rng.randi() % 3
		t._isci("yaya_asosyal_2", 3.0, 7.2, 0.0, "konus")
	var hav: Array = ["yaya_afacan_1", "yaya_afacan_2", "yaya_afacan_3", "yaya_genc_1", "yaya_genc_2", "yaya_genc_3", "ogrenci"]
	var el: Array = ["", "", "", "uyu", "telefon", "cam"]
	for i in range(mini(kac, ogr.size())):
		var p: Vector2 = ogr[(i * 5) % ogr.size()]
		_otur(t, String(hav[t._rng.randi() % hav.size()]), p.x, p.y, PI, String(el[t._rng.randi() % el.size()]))


func _muhasebe_kur(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	for x0 in [-4.2, -0.9, 2.4]:
		_masa_kutu(t, st, float(x0), 4.0, float(x0) + 1.8, 4.8, Color(0.85, 0.82, 0.75))
		_ekran(t, st, gl, float(x0) + 0.9, 4.6)
		for q in range(3):
			t._b(st, float(x0) + 0.1 + float(q) * 0.12, 0.77, 4.05, float(x0) + 0.2 + float(q) * 0.12, 1.05, 4.35, [Color(0.85, 0.2, 0.2), Color(0.2, 0.4, 0.8), Color(0.95, 0.8, 0.2)][q])
		_koltuk(t, st, float(x0) + 0.9, 5.3, 0.0, Color(0.15, 0.15, 0.18))
	_masa_kutu(t, st, -1.2, 6.4, 1.2, 7.0, Color(0.4, 0.28, 0.16))
	_ekran(t, st, gl, 0.0, 6.8)
	_koltuk(t, st, 0.0, 7.45, 0.0, Color(0.12, 0.1, 0.1))
	# klasör rafı (sol duvar), yıllar sırtta
	t._b(st, -5.0, 0.0, 5.5, -4.55, 2.3, 7.9, Color(0.7, 0.7, 0.72))
	var kr: Array = [Color(0.2, 0.35, 0.7), Color(0.75, 0.15, 0.15), Color(0.2, 0.55, 0.3), Color(0.9, 0.75, 0.2)]
	for r in range(4):
		for c in range(18):
			t._b(st, -4.56, 0.2 + float(r) * 0.52, 5.55 + float(c) * 0.13, -4.5, 0.6 + float(r) * 0.52, 5.66 + float(c) * 0.13, kr[(r + int(floorf(float(c) / 4.0))) % kr.size()])
	t._blk(-5.0, 5.5, -4.5, 7.9)
	# çay ocağı (sağ arka)
	t._b(st, 4.0, 0.0, 6.9, 5.0, 0.9, 8.0, Color(0.8, 0.8, 0.78))
	t._b(st, 4.3, 0.9, 7.2, 4.6, 1.2, 7.5, Color(0.75, 0.75, 0.78))
	t._b(gl, 4.35, 0.9, 7.25, 4.55, 0.92, 7.45, Color(0.4, 0.6, 1.0))
	t._blk(4.0, 6.9, 5.0, 8.0)
	t._yazi("BEYANNAME — SON GÜN AYIN 26'SI\n(25'inde gelmeyin, lütfen)", Vector3(4.98, 2.0, 4.0), -PI * 0.5, 16, Color(0.7, 0.1, 0.1))
	_n(Vector2(0.0, 3.3), 1.3, "Mali müşavir bürosu", "E: çay · vergi sor · denetim", "muhasebe")
	if _mesai():
		var yogun: bool = Game.day % 30 >= 20 and Game.day % 30 <= 26
		_otur(t, "yaya_asosyal_1", 0.0, 7.45, 0.0, "telefon" if yogun else "")
		_otur(t, "yaya_teyze_2", -3.3, 5.3, 0.0, "")
		_otur(t, "yaya_genc_1", 0.0, 5.3, 0.0, "")
		if yogun or t._rng.randf() < 0.5:
			_otur(t, "yaya_genc_3", 3.3, 5.3, 0.0, "")
		if yogun:
			t._isci("yaya_esnaf_2", -1.6, 3.2, PI, "konus")
			t._isci("yaya_esnaf_3", 1.8, 3.0, PI, "dur")


func _atolye_kur(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	var yer: Array = []
	for r in range(2):
		for c in range(4):
			var x: float = [-3.6, -1.3, 1.3, 3.6][c]
			var z: float = 3.0 + float(r) * 2.0
			_masa_kutu(t, st, x - 0.55, z - 0.3, x + 0.55, z + 0.3, Color(0.6, 0.58, 0.55))
			t._b(st, x - 0.25, 0.77, z - 0.15, x + 0.2, 1.05, z + 0.05, Color(0.15, 0.15, 0.17))
			t._b(st, x + 0.12, 0.77, z - 0.15, x + 0.2, 1.2, z + 0.05, Color(0.15, 0.15, 0.17))
			t._b(st, x - 0.45, 0.77, z - 0.25, x - 0.1, 0.8, z + 0.2, [Color(0.8, 0.2, 0.3), Color(0.2, 0.3, 0.7), Color(0.9, 0.9, 0.85)][(r + c) % 3])
			_koltuk(t, st, x, z + 0.6, 0.0, Color(0.35, 0.35, 0.38))
			yer.append(Vector2(x, z + 0.6))
	# kumaş topları (sağ duvar) + ütü masası (arka) + koliler (ön sol)
	for i in range(6):
		t._b(st, 4.55, 0.0, 2.0 + float(i) * 0.45, 4.95, 1.7, 2.4 + float(i) * 0.45, [Color(0.75, 0.2, 0.2), Color(0.2, 0.2, 0.25), Color(0.85, 0.8, 0.7), Color(0.3, 0.45, 0.7)][i % 4])
	t._blk(4.5, 2.0, 5.0, 4.7)
	t._b(st, -2.0, 0.0, 7.2, 2.0, 0.9, 7.7, Color(0.85, 0.85, 0.82))
	t._b(gl, 1.2, 0.9, 7.35, 1.5, 1.0, 7.5, Color(0.95, 0.5, 0.2))
	t._blk(-2.0, 7.2, 2.0, 7.7)
	for q in range(6):
		var qx: float = -4.6 + float(q % 3) * 0.45
		t._b(st, qx, 0.42 * floorf(float(q) / 3.0), 0.5, qx + 0.42, 0.42 * floorf(float(q) / 3.0) + 0.42, 1.0, Color(0.62, 0.45, 0.28))
	t._blk(-4.6, 0.5, -3.2, 1.0)
	t._yazi("SİPARİŞ: 1200 adet\nTESLİM: DÜN", Vector3(-4.98, 2.0, 4.5), PI * 0.5, 20, Color(0.2, 0.2, 0.22))
	t._b(st, 4.7, 0.0, 6.6, 4.95, 0.6, 6.85, Color(0.85, 0.1, 0.1))
	_n(Vector2(-3.4, 6.6), 1.2, "Atölye ustası", "E: denetim · sohbet", "atolye")
	if _mesai():
		t._isci("yaya_esnaf_2", -3.6, 6.9, 0.0, "konus")
		var hav: Array = ["yaya_teyze_1", "yaya_teyze_2", "yaya_genc_1", "yaya_genc_3", "yaya_esnaf_1", "yaya_teyze_3"]
		var kac: int = 4 + t._rng.randi() % 5
		for i2 in range(mini(kac, yer.size())):
			var p: Vector2 = yer[i2]
			_otur(t, String(hav[t._rng.randi() % hav.size()]), p.x, p.y, 0.0, "")


func _acente_kur(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	_masa_kutu(t, st, -1.1, 4.0, 1.1, 4.8, Color(0.9, 0.9, 0.9))
	_ekran(t, st, gl, 0.4, 4.6)
	_koltuk(t, st, 0.0, 5.3, 0.0, Color(0.15, 0.15, 0.18))
	_koltuk(t, st, -0.5, 3.45, PI, Color(0.6, 0.6, 0.62))
	_koltuk(t, st, 0.5, 3.45, PI, Color(0.6, 0.6, 0.62))
	t._b(st, 3.4, 0.0, 5.6, 4.8, 0.45, 7.6, Color(0.3, 0.3, 0.35))
	t._b(st, 4.5, 0.45, 5.6, 4.8, 0.95, 7.6, Color(0.3, 0.3, 0.35))
	t._blk(3.4, 5.6, 4.8, 7.6)
	# ilan panosu (arka duvar)
	var ilan: Array = ["SATILIK 2+1", "KİRALIK 1+1", "SATILIK DÜKKÂN", "KİRALIK 3+1"] if _tur == "emlak" else ["KASKO %20", "DASK ZORUNLU", "SAĞLIK SİGORTASI", "TRAFİK POLİÇESİ"]
	for i in range(8):
		var x: float = -4.2 + float(i % 4) * 1.35
		var y: float = 1.0 + floorf(float(i) / 4.0) * 0.68
		t._b(st, x, y, 7.95, x + 1.1, y + 0.6, 8.0, Color(0.98, 0.98, 0.95))
		t._yazi(String(ilan[(i + _k) % ilan.size()]), Vector3(x + 0.55, y + 0.3, 7.94), PI, 14, TUR_RENK.get(_tur, Color(0.2, 0.2, 0.2)).darkened(0.2))
	_n(Vector2(1.4, 3.4), 1.2, "Ofis", "E: sor · denetim", "acente")
	if _mesai():
		_otur(t, "yaya_asosyal_3" if _tur == "sigorta" else "yaya_esnaf_1", 0.0, 5.3, 0.0, "telefon" if t._rng.randf() < 0.3 else "")
		if t._rng.randf() < 0.6:
			_otur(t, "yaya_amca_2", -0.5, 3.45, PI, "")


func _konut(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	t._oda(st, gl, wn, -3.2, 3.2, 4.6, 2.8, Color(0.74, 0.7, 0.66), Color(0.6, 0.55, 0.5), Color(0.93, 0.9, 0.84), Color(0.5, 0.42, 0.34), 1.0, Color(0.96, 0.95, 0.92), 0.4)
	for i in range(2):
		var x: float = -1.7 if i == 0 else 1.7
		var no: int = _k * 2 - 1 + i
		t._b(st, x - 0.55, 0.0, 4.52, x + 0.55, 2.15, 4.6, Color(0.42, 0.28, 0.18))
		t._b(st, x - 0.47, 0.05, 4.5, x + 0.47, 2.08, 4.53, Color(0.5, 0.33, 0.2))
		t._b(st, x + 0.32, 1.0, 4.47, x + 0.4, 1.06, 4.5, Color(0.85, 0.75, 0.4))
		t._yazi("%d" % no, Vector3(x, 1.75, 4.49), PI, 22, Color(0.9, 0.8, 0.5))
		t._b(st, x - 0.4, 0.0, 3.7, x + 0.4, 0.02, 4.25, Color(0.35, 0.2, 0.15) if i == 0 else Color(0.25, 0.3, 0.2))
		t._b(gl, x + 0.65, 1.35, 4.55, x + 0.75, 1.45, 4.6, Color(0.95, 0.9, 0.7))
		_n(Vector2(x, 3.6), 0.9, "Daire %d" % no, "E: zile bas", "kapi%d" % i)
	# ayakkabılık + ayakkabılar (sol daire), saksı (sağ)
	t._b(st, -3.15, 0.0, 3.2, -2.7, 0.9, 4.4, Color(0.55, 0.4, 0.28))
	for q in range(4):
		t._b(st, -2.68, 0.0, 3.3 + float(q) * 0.27, -2.4, 0.1, 3.5 + float(q) * 0.27, [Color(0.1, 0.1, 0.1), Color(0.6, 0.3, 0.2), Color(0.9, 0.9, 0.9), Color(0.8, 0.2, 0.4)][q])
	t._blk(-3.2, 3.2, -2.65, 4.4)
	t._b(st, 2.6, 0.0, 3.8, 3.0, 0.4, 4.2, Color(0.6, 0.35, 0.2))
	t._b(st, 2.55, 0.4, 3.75, 3.05, 1.1, 4.25, Color(0.3, 0.55, 0.3))
	t._blk(2.55, 3.75, 3.1, 4.3)
	if (int(t._v.get("id", 0)) + _k) % 3 == 0:
		t._b(st, 1.45, 1.2, 4.48, 1.95, 1.55, 4.5, Color(0.98, 0.98, 0.95))
		t._yazi("KİRALIK\n0532...", Vector3(1.7, 1.38, 4.47), PI, 12, Color(0.8, 0.1, 0.1))
	t._lamba(st, gl, 0.0, 2.3, false, Color(1.0, 0.9, 0.7))


# ---------- insanlar (hol) ----------
func insanlar(t) -> void:
	_bekleyen = ""
	_bin = {}
	if BEKLEYEN_ON and _asansorle and _k > 0 and not _karanlik and t._rng.randf() < 0.6 and (_tur == "konut" or _mesai()):
		var l: Array = BEKLEYEN_LAF.get(_tur, GENEL_LAF)
		_bekleyen = String(l[t._rng.randi() % l.size()])
		var n0: int = t._npc.size()
		t._isci(String(BEKLEYEN_TIP[t._rng.randi() % BEKLEYEN_TIP.size()]), 1.2, 0.85, 0.0, "dur")
		if BINIS_ON and t._npc.size() > n0 and not _kanat.is_empty():
			_bin = {"e": t._npc[t._npc.size() - 1], "faz": "bekle", "t": t._rng.randf_range(7.0, 12.0), "ac": 0.0}
	_asansorle = false
	if _tur != "hol":
		return
	t._isci("yaya_amca_2", 3.4, 7.6, 0.0, "dur")                              # kapıcı Hasan Efendi
	var kac: int = t._rng.randi() % 3 if Game.hour() >= 8.0 and Game.hour() < 19.0 else 0
	var hav: Array = ["yaya_teyze_1", "yaya_esnaf_1", "yaya_genc_2", "yaya_asosyal_1", "yaya_amca_1"]
	for i in range(kac):
		t._isci(String(hav[t._rng.randi() % hav.size()]), -0.6 + float(i) * 0.8, 7.0, PI, "dur")


func adim(t, delta: float, _lp: Vector2) -> void:
	if not _bin.is_empty():
		_binis_adim(t, delta)
	if not _karanlik:
		return
	_kon_t -= delta
	if _kon_t <= 0.0:
		_kon_t = 3.0
		if not kesintide(t._v):
			_karanlik_bitir(t)
			return
	if _glow_koyu == null:
		_glow_cevir(t, true)
	for l in t._lights:
		(l as OmniLight3D).light_energy = 0.04
	var tt: float = float(t._t)
	for i in _mum.size():
		var e: Array = _mum[i]
		var ol: OmniLight3D = e[0]
		if is_instance_valid(ol):
			ol.light_energy = float(e[1]) * (1.0 + 0.12 * sin(tt * 13.0 + float(i) * 2.1) + 0.07 * sin(tt * 7.3 + float(i)))


# ---------- v290 kesinti karanlığı ----------
func _karanlik_kur(t) -> void:
	if _tur == "hol":
		_mum_koy(t, Vector3(2.7, 0.0, 7.95), false)        # kapıcının yanında şarjlı fener
		_mum_koy(t, Vector3(-4.92, 1.87, 2.0), true)       # posta kutularının üstünde mum
		t._yazi("ELEKTRİK YOK\nASANSÖR ÇALIŞMAZ\n— Yönetim", Vector3(0.0, 1.62, 8.77), PI, 16, Color(0.15, 0.15, 0.2))
		if KAGIT_KALK and t._root != null and t._root.get_child_count() > 0:
			_mum_dugum.append(t._root.get_child(t._root.get_child_count() - 1))    # v341: elektrik gelince kâğıt da kalkar
	else:
		_mum_koy(t, Vector3(1.3, 0.0, 0.9), false)         # kapı yanında şarjlı fener
		_mum_koy(t, Vector3(-3.6, 0.0, 6.2), false)        # odanın dibinde ikinci fener


func _mum_koy(t, p: Vector3, mum: bool) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ates: SurfaceTool = SurfaceTool.new()
	ates.begin(Mesh.PRIMITIVE_TRIANGLES)
	var renk: Color = Color(1.0, 0.72, 0.4)
	var y_isik: float = p.y + 0.35
	if mum:
		t._b(st, p.x - 0.07, p.y, p.z - 0.07, p.x + 0.07, p.y + 0.015, p.z + 0.07, Color(0.85, 0.83, 0.78))     # tabak
		t._b(st, p.x - 0.022, p.y + 0.015, p.z - 0.022, p.x + 0.022, p.y + 0.13, p.z + 0.022, Color(0.96, 0.94, 0.88))
		t._b(ates, p.x - 0.012, p.y + 0.13, p.z - 0.012, p.x + 0.012, p.y + 0.17, p.z + 0.012, Color(1.0, 0.8, 0.35))
		y_isik = p.y + 0.25
	else:
		renk = Color(1.0, 0.9, 0.72)
		t._b(st, p.x - 0.09, p.y, p.z - 0.09, p.x + 0.09, p.y + 0.05, p.z + 0.09, Color(0.2, 0.2, 0.22))
		t._b(ates, p.x - 0.07, p.y + 0.05, p.z - 0.07, p.x + 0.07, p.y + 0.24, p.z + 0.07, Color(1.0, 0.93, 0.78))
		t._b(st, p.x - 0.09, p.y + 0.24, p.z - 0.09, p.x + 0.09, p.y + 0.28, p.z + 0.09, Color(0.2, 0.2, 0.22))
		t._b(st, p.x - 0.06, p.y + 0.28, p.z - 0.01, p.x + 0.06, p.y + 0.34, p.z + 0.01, Color(0.15, 0.15, 0.16))   # sap
	var m1: MeshInstance3D = MeshInstance3D.new()
	m1.mesh = st.commit()
	m1.material_override = t._mat
	t._root.add_child(m1)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var m2: MeshInstance3D = MeshInstance3D.new()
	m2.mesh = ates.commit()
	m2.material_override = mat
	m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._root.add_child(m2)
	var ol: OmniLight3D = OmniLight3D.new()
	ol.position = Vector3(p.x, y_isik, p.z)
	ol.omni_range = 4.5 if mum else 6.0
	ol.light_color = renk
	ol.light_energy = 0.8 if mum else 1.1
	ol.shadow_enabled = false
	t._root.add_child(ol)
	_mum.append([ol, ol.light_energy])
	_mum_dugum.append_array([m1, m2, ol])


# Parlayan yüzeyler (lamba paneli, gösterge, ekran) bu katın ağında koyu kopya malzemeye geçer; ortak _glow'a dokunulmaz.
func _glow_cevir(t, koyu: bool) -> void:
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


func _karanlik_bitir(t) -> void:
	_glow_cevir(t, false)
	_karanlik = false
	for n in _mum_dugum:
		if is_instance_valid(n):
			(n as Node).queue_free()
	_mum.clear()
	_mum_dugum.clear()
	if KAGIT_KALK and _tur == "hol":
		Game.toast.emit("Işıklar geldi! Hasan Efendi asansörün üstündeki \"ELEKTRİK YOK\" kâğıdını söktü, bandı katlayıp cebine koydu: \"Bir dahakine lazım.\" Asansör ding etti.")
		return
	Game.toast.emit("Işıklar geldi! Koridordan bir alkış sesi; birisi \"Kaydetmemiştim!\" diye bağırdı.")


# ---------- etkileşim ----------
func _nokta(lp: Vector2) -> Dictionary:
	for e in _nok:
		if lp.distance_to(e["p"]) < float(e["r"]):
			return e
	return {}


func kapi_hud(_t, lp: Vector2) -> Dictionary:
	if _k == 0 or lp.y >= 1.6 or absf(lp.x) >= 1.6:
		return {}
	return {"prompt": "%d. Kat — %s" % [_k, String((_plan[_k] as Dictionary)["ad"])], "prompt_sub": "E: asansör / merdiven", "prompt_key": "E"}


func kapi_e(t, lp: Vector2) -> bool:
	if _k == 0 or lp.y >= 1.6 or absf(lp.x) >= 1.6:
		return false
	_kat_menu(t, false)
	return true


func hud(_t, lp: Vector2) -> Dictionary:
	var e: Dictionary = _nokta(lp)
	if e.is_empty():
		return {}
	return {"prompt": String(e["ad"]), "prompt_sub": String(e["alt"]), "prompt_key": "E"}


func key_e(t, lp: Vector2) -> bool:
	var e: Dictionary = _nokta(lp)
	if e.is_empty():
		return false
	var id: String = String(e["id"])
	match id:
		"asansor":
			_kat_menu(t, false)
		"merdiven":
			_kat_menu(t, true)
		"pano":
			_pano(t)
		"koli":
			_koli_kaldir(t)
		"kapi0", "kapi1":
			_zil(t, int(id.substr(4)))
		_:
			_ofis_menu(t, id)
	return true


func _kat_menu(t, merdiven: bool) -> void:
	var v: Dictionary = t._v
	var opts: Array = []
	var asansor_yok: bool = muhurlu(v)
	var kesik: bool = kesintide(v)                       # v288
	if kesik:
		asansor_yok = true
	for k in range(_plan.size() - 1, -1, -1):
		if k == _k:
			continue
		var ad: String = "Zemin — giriş (çıkış)" if k == 0 else "%d. Kat — %s" % [k, String((_plan[k] as Dictionary)["ad"])]
		opts.append({"t": ad, "cb": _git.bind(t, k, merdiven or asansor_yok)})
	if not merdiven and _k == 0:
		var dk: String = "asansor_bakti_%d_%d" % [int(v.get("id", 0)), Game.day]
		if not Game.flags.has(dk) and not asansor_yok:
			opts.append({"t": "Asansör etiketini incele (zabıta)", "cb": _etiket.bind(t, dk)})
	var baslik: String = "Merdiven — hangi kat?" if merdiven or asansor_yok else "Asansör — hangi kat?"
	if asansor_yok and not merdiven:
		baslik = "Asansör mühürlü — merdivenle hangi kat?"
	if kesik and not merdiven:
		baslik = "Elektrik kesik, asansör çalışmıyor — merdivenle hangi kat?"
		Game.toast.emit(String(KESINTI_LAF[t._rng.randi() % KESINTI_LAF.size()]))
	t._wd.main.menu.open(baslik, opts)


# v288 D-OLAY2: bina elektrik kesintisi alanındaysa asansör çalışmaz (merdiven karanlık ama açık).
static func kesintide(v: Dictionary) -> bool:
	if not KESINTI_ASANSOR or not EKES.ENABLED:
		return false
	return EKES.karanlik(Game.venue_pos(v) / 8.0)


func _git(t, k: int, merdiven: bool) -> void:
	var dk: int = absi(k - _k)
	if merdiven:
		Game.advance_minutes(dk)
		if k > _k:
			Game.energy = maxi(0, Game.energy - dk)
			Game.stats_changed.emit()
		var s: String = String(MERDIVEN_LAF[t._rng.randi() % MERDIVEN_LAF.size()])
		Game.toast.emit("%d kat merdiven. %s" % [dk, s] if k > _k else "Merdivenden indin. %s" % s)
	else:
		Game.advance_minutes(1)
		if t._rng.randf() < 0.45:
			Game.toast.emit(String(ASANSOR_LAF[t._rng.randi() % ASANSOR_LAF.size()]))
	if _bekleyen != "" and not merdiven:
		Game.toast.emit("Kapıda bekleyen de seninle bindi. Kabin sessiz; ikiniz de kat göstergesine bakıyorsunuz.")
	_asansorle = not merdiven
	AG.oynat(t, _k, k, merdiven, Callable(t, "ic_kat_degis").bind(k))   # v243: asansör kapısı / merdiven karartması


func kat_giris(t) -> String:
	var s: String = _kat_giris_ana(t)
	if _bekleyen != "":
		s += "\n" + _bekleyen
	return s


func _kat_giris_ana(_t) -> String:
	var ad: String = String((_plan[_k] as Dictionary)["ad"])
	if _k == 0:
		return "Zemin kat. Kapıcı Hasan Efendi başını kaldırdı: \"İşin bitti mi zabıta bey?\""
	if _tur == "konut":
		return "%d. kat: iki daire kapısı, bir paspas, bir ayakkabılık. İçeriden televizyon sesi geliyor." % _k
	if not _mesai():
		return "%d. kat: %s. Ofis kapalı; camda \"Mesai bitmiştir\" yazıyor, içerisi loş." % [_k, ad]
	var l: Dictionary = {"dis": "%d. kat: %s. Freze sesi, nane kokusu; bekleme salonunda herkes aynı anda irkildi.",
		"avukat": "%d. kat: %s. Duvarlarda ciltli kitaplar, masada dağ gibi dosya; kimse sesini yükseltmiyor.",
		"dershane": "%d. kat: %s. Kapıdan girer girmez \"Kalemler masaya!\" Sen de bir an kalemini aradın.",
		"muhasebe": "%d. kat: %s. Klavye sesi, yazıcı sesi, çaydanlık sesi. Bir de ara ara \"Sistem çöktü!\"",
		"atolye": "%d. kat: %s. Dikiş makineleri yağmur gibi tıkırdıyor, radyoda arabesk; masalarda yarım gömlekler."}
	return String(l.get(_tur, "%d. kat: %s. Masada broşürler, köşede yapay çiçek, duvarda ilanlar.")) % [_k, ad]


func _pano(t) -> void:
	var v: Dictionary = t._v
	var dk: String = "han_pano_%d_%d" % [int(v.get("id", 0)), Game.day]
	var opts: Array = [{"t": "Panoyu oku", "cb": _pano_oku}]
	if not Game.flags.has(dk):
		opts.append({"t": "Denetim: kat panosu + cephe tabelalarının ruhsatı", "cb": _pano_denetim.bind(t, dk)})
	t._wd.main.menu.open(String(v.get("n", "")) + " — kat panosu", opts)


func _pano_oku() -> void:
	var s: String = ""
	for k in range(1, _plan.size()):
		s += "%d: %s. " % [k, String((_plan[k] as Dictionary)["ad"])]
	Game.toast.emit("Kat panosu — " + s)


func _msg(dakika: int, s: String) -> void:
	if dakika > 0:
		Game.advance_minutes(dakika)
	Game.toast.emit(s)


func _pano_denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(10)
	var ticari: Array = []
	for k in range(1, _plan.size()):
		if String((_plan[k] as Dictionary)["tur"]) != "konut":
			ticari.append(k)
	if ticari.is_empty() or t._rng.randf() < 0.55:
		Game.toast.emit("Kat panosu güncel, cephedeki tabelaların hepsinin ruhsatı yönetimde dosyalı. Kapıcı dosyayı gururla geri aldı.")
		return
	var k2: int = int(ticari[t._rng.randi() % ticari.size()])
	var ad: String = String((_plan[k2] as Dictionary)["ad"])
	Game.stat("uyari")
	Game.esnaf -= 1
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit("%d. kattaki \"%s\" cepheye ikinci bir dev tabela asmış, ruhsat yalnız birine var. Kapıcı: \"Ben söyledim ama dinlemediler.\" Tabela için 7 gün süre verdin (Amir +1)." % [k2, ad])


func _koli_kaldir(t) -> void:
	var v: Dictionary = t._v
	Game.flags["han_koli_%d_%d" % [int(v.get("id", 0)), Game.day]] = true
	Game.stat("uyari")
	Game.advance_minutes(5)
	Game.toast.emit("Girişteki koliler yangın kaçış yolunu kapatıyordu. Kapıcı üst kattaki atölyeyi aradı; iki çırak koşarak geldi, kolileri merdivenden yukarı taşıdı. \"Asansör küçük abi\" dediler.")
	_koli = false
	for i in range(_nok.size() - 1, -1, -1):
		if String(_nok[i]["id"]) == "koli":
			_nok.remove_at(i)


func _etiket(t, dk: String) -> void:
	var v: Dictionary = t._v
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(5)
	var et: int = etiket(v)
	match et:
		0:
			Game.toast.emit("Etiket yeşil: periyodik kontrol tamam, son tarih geçmemiş. Asansör bunu bilir gibi sessizce kapandı.")
		1:
			Game.toast.emit("Etiket mavi: hafif kusurlu (kabin aydınlatması, kapı fırçası). Yönetime 60 gün süre yazdın; kapıcı not aldı.")
		2:
			Game.stat("uyari")
			Game.toast.emit("Etiket sarı: kusurlu (fren, kapı kilidi). Yönetim \"Usta yolda\" diyor; usta üç aydır yolda. Son uyarıyı yazdın.")
		_:
			t._wd.main.menu.open("Etiket KIRMIZI: güvensiz. Asansör hâlâ kullanılıyor.", [
				{"t": "Asansörü mühürle (3 gün, herkes merdiven)", "cb": _muhurle.bind(int(v.get("id", 0)))},
				{"t": "Yönetime 1 hafta süre ver", "cb": _sure_ver}])


func _muhurle(id: int) -> void:
	Game.flags["asansor_muhur_%d" % id] = Game.day + 3
	Game.stat("ceza")
	Game.amir += 2
	Game.vicdan += 1
	Game.esnaf -= 2
	Game.stats_changed.emit()
	Game.toast.emit("Asansörü mühürledin. Beşinci kattaki teyze merdivenin başında: \"Evladım ben nasıl çıkacağım?\" Kapıcı sandalye getirdi, her katta bir mola. (Amir +2, Vicdan +1, Esnaf −2)")


func _sure_ver() -> void:
	Game.esnaf += 1
	Game.stats_changed.emit()
	Game.toast.emit("Yönetime bir hafta süre verdin. Kapıcı asansöre \"Arızalı\" yazısını yeniden yapıştırdı; insanlar yazının altından binmeye devam etti.")


func _zil(t, i: int) -> void:
	var no: int = _k * 2 - 1 + i
	var tohum: int = (int(t._v.get("id", 0)) * 13 + no * 7 + Game.day) % 9
	Game.advance_minutes(1)
	var l: Array = ["Kapı aralandı, zincir takılı. \"Kim o? ... Zabıta mı? Ben bir şey yapmadım ki!\" Kapı kapandı.",
		"İçeriden: \"Kapıcıysan ekmeği paspasa bırak!\" Kapıcı değilsin. Bir an ekmek bırakmayı düşündün.",
		"Teyze kapıyı açtı, seni görünce içeri seslendi: \"Bey! Zabıta gelmiş, sana demiştim balkondaki çiçekler!\" Çiçekler için gelmemiştin.",
		"Zil çaldı, köpek havladı, bebek uyandı, kimse kapıyı açmadı. Merdivenden sessizce uzaklaştın.",
		"Genç bir adam açtı, kulaklık takılı: \"Kargo mu?\" Değil. \"Hmm.\" Kapandı.",
		"\"Kimsin?\" — Zabıta. — \"Aaa gel oğlum, çay koydum!\" Çay içtin, alt kattaki atölyenin gece 2'ye kadar çalıştığını dinledin. Not aldın.",
		"Kapının ardından ayak sesleri, gözetleme deliği karardı... ve uzaklaştı. Seni süzdüler, beğenmediler.",
		"Amca kapıyı açtı: \"Aidat için mi geldin? Yöneticiye söyle, asansör çalışmadan vermiyorum.\"",
		"Kapıda \"Zile basmayın, bebek uyuyor\" yazıyordu. Okuduğunda geç kalmıştın."]
	Game.toast.emit("Daire %d: %s" % [no, String(l[tohum])])


func _ofis_menu(t, id: String) -> void:
	var v: Dictionary = t._v
	var m = t._wd.main
	var ad: String = String((_plan[_k] as Dictionary)["ad"])
	if not _mesai():
		Game.toast.emit("%s kapalı. Kapıdaki kâğıt: \"Mesai saatleri dışında randevu için arayınız.\" Numaranın son iki hanesi silinmiş." % ad)
		return
	var dk: String = "han_ofis_%d_%d_%d" % [int(v.get("id", 0)), _k, Game.day]
	var opts: Array = []
	match id:
		"dis":
			var lm: Array = ["Diş hekimi aynayla baktı: \"Bir dolgu var ama acele değil.\" Acele değilmiş; üç yıldır acele değil.",
					"\"Ağzınızı açın... biraz daha... zabıta mısınız? Diş taşınız ceza yazılacak kadar.\" Gülemedin, ağzın açıktı.",
					"\"Gece diş mi sıkıyorsunuz?\" Hayır. \"Stresli bir işiniz var mı?\" Kaldırım işgali, seyyar, pazar... \"Evet, sıkıyorsunuz.\""]
			opts.append({"t": "Kontrol muayenesi (ücretsiz)", "cb": _msg.bind(15, String(lm[t._rng.randi() % lm.size()]))})
			opts.append({"t": "Diş taşı temizliği — 900 ₺", "cb": _ode.bind(900, 30, "Diş taşı temizlendi. Dilinle dişlerine dokundun: sanki başkasının dişleri. Gülümsemen Esnaf'a bile iyi gelecek.")})
		"avukat":
			opts.append({"t": "Danış: \"Kaldırım cezasına itiraz nasıl olur?\"", "cb": _msg.bind(10, "Avukat: \"Tebliğden itibaren 15 gün içinde sulh ceza hâkimliğine.\" Sonra durdu: \"Siz zabıtasınız... cezayı kesen değil misiniz?\" İkiniz de bir süre sustunuz.")})
			opts.append({"t": "Kartvizit al", "cb": _msg.bind(0, "Kartvizitin arkasında el yazısıyla \"İlk görüşme: çay\" yazıyor. Cüzdanına koydun; orada 14 kartvizit daha var.")})
		"dershane":
			opts.append({"t": "Broşür al", "cb": _msg.bind(0, "Broşürde 40 öğrenci fotoğrafı, hepsi \"derece\". Arka sayfada küçük harflerle: \"Fotoğraflar temsilidir.\"")})
			opts.append({"t": "Deneme sorusu çöz", "cb": _soru.bind(t)})
		"muhasebe":
			opts.append({"t": "Çay iç (ikram)", "cb": _cay})
			opts.append({"t": "Vergi sor: \"Zabıtanın ek mesaisi vergiye tabi mi?\"", "cb": _msg.bind(0, "Mali müşavir gözlüğünü indirdi: \"Tabi. Her şey tabi. Çay bile tabi, ama ikram olduğu için değil.\"")})
		"atolye":
			opts.append({"t": "Sohbet et", "cb": _msg.bind(0, "Usta: \"Bu gömlekler Laleli'den yola çıkar, üç ülke gezer, Laleli'ye geri döner. Bizden çok seyahat ediyorlar.\"")})
		_:
			if _tur == "emlak":
				opts.append({"t": "Kiralık daire sor", "cb": _msg.bind(0, "Emlakçı: \"1+1, metroya 5 dakika, deniz manzaralı.\" Fotoğrafa baktın: deniz, yandaki binanın camındaki yansıma. \"Depozito 3 kira, komisyon 1 kira, peşin.\"")})
			else:
				opts.append({"t": "Kasko teklifi al", "cb": _msg.bind(0, "Acente: \"Zabıta aracı mı? Kaldırıma çıkıyor mu?\" Evet. \"Hmm.\" Teklif kâğıdına bir sıfır daha ekledi.")})
	if not Game.flags.has(dk):
		opts.append({"t": "Denetim (zabıta)", "cb": _ofis_denetim.bind(t, dk)})
	m.menu.open("%s — Cüzdan: %s ₺" % [ad, Game.fmt(Game.money)], opts)


func _cay() -> void:
	Game.advance_minutes(10)
	Game.energy = mini(100, Game.energy + 3)
	Game.stats_changed.emit()
	Game.toast.emit("Stajyer çayı getirdi. Mali müşavir: \"Beyanname haftası, çay serumla veriliyor.\" Enerji +3.")


func _ode(fiyat: int, dakika: int, msg: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺, yetmiyor. Sekreter: \"Taksit yapalım mı?\" Dişlerin bekleyebilir." % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.advance_minutes(dakika)
	Game.esnaf += 1
	Game.stats_changed.emit()
	Game.toast.emit(msg)


func _soru(t) -> void:
	var sorular: Array = [
		["Bir seyyar tezgâh 2 m², kaldırım 3 m. Yayaya kaç metre kalır (tezgâh 1 m derin)?", ["2 m", "1 m", "Hiç, simitçi de var"], 0],
		["Vapur 20 dakikada karşıya geçiyor. Martı simidi kaç dakikada kapar?", ["20 dakika", "Atıldığı an", "Turist bakmıyorsa"], 1],
		["Bir han 6 katlı, asansör mühürlü. 5. kata kaç basamak çıkılır (kat başı 24)?", ["96", "120", "144"], 1]]
	var s: Array = sorular[t._rng.randi() % sorular.size()]
	var opts: Array = []
	var cev: Array = s[1]
	for i in range(cev.size()):
		var dogru: bool = i == int(s[2])
		opts.append({"t": String(cev[i]), "cb": _msg.bind(0, "Doğru! Rehber öğretmen: \"Bu çocuk zabıta değil, derece öğrencisi!\" Broşürün gelecek baskısına fotoğrafını istediler." if dogru else "Yanlış. Öğretmen: \"Telaş yapmayın, deneme bu.\" Sınıftaki öğrenciler sana anlayışla baktı.")})
	t._wd.main.menu.open(String(s[0]), opts)


func _ofis_denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(10)
	var temiz: Dictionary = {"dis": "Ruhsat, tıbbi atık sözleşmesi ve sterilizasyon kaydı tamam. Sekreter: \"Bir de ağzınıza bakalım mı?\" Kibarca reddettin.",
		"avukat": "Büro ruhsatı ve tabela izni tamam. Avukat \"Denetimin dayanağı nedir?\" diye sordu; mevzuatı ezbere söyledin, etkilendi.",
		"dershane": "Sınıf kapasitesi, yangın tüpü, acil çıkış tamam. Müdür: \"Öğrencilerimize bir zabıta söyleşisi yapar mısınız?\"",
		"muhasebe": "İşyeri ruhsatı ve tabela izni tamam. Mali müşavir ruhsatın fotokopisini, fotokopinin de fotokopisini verdi.",
		"atolye": "İşyeri ruhsatı, yangın tüpü, sigortalı çalışan listesi askıda. Usta: \"Her şey kitabına uygun abi, kitap da şurada.\""}
	var kusur: Dictionary = {"dis": "Cepheye ışıklı dikey tabela asılmış, ruhsatı yok; üstelik gece komşunun yatak odasına parlıyor. Tabela için tutanak tuttun.",
		"avukat": "Kapının önündeki sahanlığa iki sıra dosya dolabı konmuş, yangın merdiveni yarı kapalı. Taşınmaları için süre verdin.",
		"dershane": "12 kişilik sınıfta 21 sıra var; sokakta da kayıt broşürü dağıtan iki genç kaldırımı kapatıyor. Sözlü uyarı + broşürcüler içeri.",
		"muhasebe": "Ruhsat 'büro' ama arka odada üç kişi gömlek paketliyor. \"Kuzenimin malları, geçici\" dediler. Tutanak.",
		"atolye": "Yangın tüpünün dolum tarihi 2019, merdiven boşluğunda kumaş topları. İşyeri sahibine 15 gün süre, tüpe hemen dolum."}
	if t._rng.randf() < 0.55:
		Game.toast.emit(String(temiz.get(_tur, "Ruhsat, tabela izni, fiyat listesi tamam. Ofistekiler rahat bir nefes aldı.")))
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.esnaf -= 1
	Game.stats_changed.emit()
	Game.toast.emit(String(kusur.get(_tur, "Kaldırıma \"Satılık/Kiralık\" A-tabelası konmuş, yaya geçemiyor. Tabelayı içeri aldırdın; sözlü uyarı.")) + " (Amir +1)")


func laf() -> Array:
	if _karanlik:
		return KARANLIK_LAF
	match _tur:
		"hol":
			return ["Hasan Efendi, 4'teki doktor bey geldi mi? — Geldi, çıktı, yine geldi.", "Asansör yine 5'te kalmış, kim tutuyor bunu!",
				"Kargo! 3. kat, atölye. — Yukarı çıkamam abi, asansör dolu.", "Kapıcı telefonda: \"Su kesintisi yarın 10'da, kova doldurun.\""]
		"dis":
			return ["Sekreter: \"Saat üçteki hasta, buyurun.\" Üç kişi birden kalktı.", "Freze sesi geldi; bekleme salonunda biri dergiyi ters çevirdi.",
				"\"Ben sadece kontrol için geldim.\" Herkes böyle der."]
		"avukat":
			return ["\"Dava ne zaman biter avukat bey?\" — \"Tahmin etmek zor.\"", "Stajyer: \"UYAP yine açılmıyor hocam.\"",
				"\"Komşumla aramızdaki duvar...\" — \"Ortak duvar mı, sizin duvar mı?\" Uzun bir sessizlik."]
		"dershane":
			return ["\"Hocam bu konu çıkar mı?\" — \"Her şey çıkar.\"", "Arka sıradan: \"Hocam teneffüs ne zaman?\"",
				"\"Optiği kurşun kalemle doldurun, tükenmezle değil!\""]
		"muhasebe":
			return ["\"E-fatura sistemi çöktü!\" — \"Çay koy, düzelir.\"", "\"Abi bu fiş geçmez, üzerinde 'tadımlık' yazıyor.\"",
				"Yazıcı kâğıt sıkıştırdı. Üç kişi aynı anda iç çekti."]
		"atolye":
			return ["\"Yakaları kim dikti? Ters dikmiş!\"", "Radyoda arabesk; biri nakaratı mırıldanıyor.", "\"Usta, çay molası?\" — \"Bu koli bitsin.\""]
		"konut":
			return []
		_:
			return ["\"Fiyat konuşalım ama çay içelim önce.\"", "Telefon çaldı: \"Evet, hâlâ satılık. Hayır, pazarlık yok. Biraz var.\""]


func sohbet() -> Array:
	match _tur:
		"hol":
			return ["\"Bu han 1958'den beri burada zabıta bey. Asansör 1985'ten beri. Ben 1992'den beri.\"",
				"\"Üst katlara herkes çıkar, kimse inmez sanki. Asansör hep yukarıda.\"",
				"\"Pazartesi sabahı asansör kuyruğu sokağa taşar; ben merdiven derim, kimse dinlemez.\""]
		"dershane":
			return ["\"Abi sen zabıtasın, sınavda zabıta çıkar mı?\"", "\"Hocam ben aslında zabıta olmak istiyorum.\" Hoca: \"Önce net.\""]
		"konut":
			return []
		_:
			return ["\"Hayırdır, denetim mi?\"", "\"Buyurun, bir çay söyleyelim.\"", "\"Bu binada her şey var: diş hekimi, avukat, terzi... bir de asansör sorunu.\""]


func giris(ad: String) -> String:
	if _koli:
		return "%s'na girdin. Mermer hol, posta kutuları, kat panosu... ve girişe yığılmış koliler. Kapıcı Hasan Efendi masasından \"Hoş geldin\" dedi." % ad
	return "%s'na girdin. Mermer hol, posta kutuları, kat panosu; asansörün önünde iki kişi bekliyor, merdiven serin." % ad


func cikis() -> String:
	return "Handan çıktın. Sokağın gürültüsü, kapı kapanır kapanmaz yeniden yüzüne çarptı."


func kapali(_t, v: Dictionary) -> bool:
	Game.toast.emit("%s'nın kapısı kilitli (Pazar ve gece kapalı). Kapıcı Hasan Efendi camdan \"Yarın gel\" işareti yaptı." % String(v.get("n", "Han")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	return ""


# ---------- sokak: han adı, kat panosu, cephedeki kat tabelaları ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	var pl: Array = plan(t, v)
	var c: Vector2 = a + f * 2.95
	var y0: float = float(t.zemin_y(c.x, c.y))
	var dis_y: float = atan2(-f.x, -f.y)                 # Label3D +z → dışarı (−f)
	# (han adı kapı üstünde shop_signs3d.gd tabelasıyla zaten yazıyor)
	# kat panosu (kapının sağında)
	var pp: Vector2 = c + r * 1.5 - f * 0.04
	_kutu(t, st, pp, r, 0.35, 0.03, y0 + 1.0, y0 + 1.9, Color(0.15, 0.15, 0.17))
	var s: String = ""
	for k in range(pl.size() - 1, 0, -1):
		s += "%d  %s\n" % [k, String((pl[k] as Dictionary)["ad"])]
	_etiket3(t, s, c + r * 1.5 - f * 0.07, y0 + 1.45, dis_y, 10, Color(0.95, 0.9, 0.7))
	# cephedeki kat tabelaları (ticari katlar), sırayla sağ-sol; ilk ticari kat cepheye dik ışıklı tabela da alır
	var dik: bool = false
	for k2 in range(1, pl.size()):
		var tur: String = String((pl[k2] as Dictionary)["tur"])
		if tur == "konut":
			continue
		var yk: float = y0 + float(k2) * KAT_H + 1.5
		var yan: float = 2.6 if k2 % 2 == 1 else -2.6
		var pk: Vector2 = c + r * yan - f * 0.05
		var col: Color = TUR_RENK.get(tur, Color(0.3, 0.3, 0.3))
		_kutu(t, st, pk, r, 1.3, 0.04, yk - 0.38, yk + 0.38, col)
		var yc: Color = Color(0.1, 0.1, 0.1) if tur == "emlak" else Color(1, 0.97, 0.9)
		_etiket3(t, "%s\n%d. KAT" % [String((pl[k2] as Dictionary)["ad"]).to_upper(), k2], c + r * yan - f * 0.1, yk, dis_y, 18, yc)
		if not dik:
			dik = true
			var pd: Vector2 = c + r * (-1.6) - f * 0.45
			var dm0: Vector2 = pd - f * 0.4 - r * 0.04
			var dm1: Vector2 = pd + f * 0.4 + r * 0.04
			t._b(gl, minf(dm0.x, dm1.x), yk - 0.7, minf(dm0.y, dm1.y), maxf(dm0.x, dm1.x), yk + 1.1, maxf(dm0.y, dm1.y), col.lightened(0.15))
			var harf: String = String(TUR_AD.get(tur, "")).split(" ")[0].to_upper()
			var dikey: String = ""
			for ch in harf:
				dikey += ch + "\n"
			for yon in [-1.0, 1.0]:
				var nr: Vector2 = r * float(yon)
				_etiket3(t, dikey.strip_edges(), pd + nr * 0.06, yk + 0.2, atan2(nr.x, nr.y), 20, yc)
	return []


# Cepheye paralel ince kutu: merkez p (m), yarı genişlik w (r yönünde), kalınlık d (f yönünde).
func _kutu(t, st: SurfaceTool, p: Vector2, r: Vector2, w: float, d: float, y0: float, y1: float, col: Color) -> void:
	var f: Vector2 = Vector2(-r.y, r.x)
	var a: Vector2 = p - r * w - f * d
	var b: Vector2 = p + r * w + f * d
	t._b(st, minf(a.x, b.x), y0, minf(a.y, b.y), maxf(a.x, b.x), y1, maxf(a.y, b.y), col)


func _etiket3(t, s: String, p: Vector2, y: float, yaw: float, fs: int, col: Color) -> void:
	var lb: Label3D = Label3D.new()
	lb.text = s
	lb.font = preload("res://fonts/Inter-Bold.otf")
	lb.font_size = fs
	lb.pixel_size = 0.004
	lb.outline_size = 0
	lb.shaded = false
	lb.modulate = col
	lb.position = Vector3(p.x, y, p.y)
	lb.rotation.y = yaw
	lb.double_sided = false
	lb.visibility_range_end = 90.0
	t._dis_root.add_child(lb)


# ---------- v366: bekleyenin asansöre binişi ----------
func _kanat_kur(t) -> void:
	_kanat = []
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(0.78, 0.8, 0.83)
	m.metallic = 0.55
	m.roughness = 0.35
	for sg in [-1.0, 1.0]:
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.78, 2.2, 0.03)
		mi.mesh = bm
		mi.material_override = m
		mi.position = Vector3(0.41 * float(sg), 1.1, 0.095)
		t._root.add_child(mi)
		_kanat.append(mi)
	_kanat_ac(0.0)


# ac: 0 kapalı, 1 açık. Kanatlar duvara doğru kayıp daralır (teleskopik görünüm).
func _kanat_ac(ac: float) -> void:
	for i in _kanat.size():
		var mi: MeshInstance3D = _kanat[i]
		if not is_instance_valid(mi):
			continue
		var sg: float = -1.0 if i == 0 else 1.0
		var gen: float = maxf(0.04, 1.0 - ac)
		mi.scale = Vector3(gen, 1.0, 1.0)
		mi.position.x = sg * (0.8 - 0.39 * gen)


func _ding_cal(t) -> void:
	if not AG.SES_ON or t._root == null:
		return
	var a = load("res://sfx/asansor_ding.wav")
	if a == null:
		return
	if _ding == null or not is_instance_valid(_ding):
		_ding = AudioStreamPlayer3D.new()
		_ding.position = Vector3(0.0, 2.2, 0.3)
		_ding.unit_size = 4.0
		t._root.add_child(_ding)
	_ding.stream = a
	_ding.volume_db = -4.0 + float(Sfx.fx_db)
	_ding.play()


func _binis_adim(t, delta: float) -> void:
	var e: Dictionary = _bin["e"]
	var nv = e.get("n")
	if nv == null or not is_instance_valid(nv) or _kanat.is_empty():
		_bin = {}
		return
	var n: Node3D = nv
	var faz: String = String(_bin["faz"])
	if faz == "bekle":
		_bin["t"] = float(_bin["t"]) - delta
		if float(_bin["t"]) <= 0.0:
			_bin["faz"] = "ac"
			_ding_cal(t)
		return
	if faz == "ac" or faz == "kapa":
		var yon: float = 1.0 if faz == "ac" else -1.0
		var ac: float = clampf(float(_bin["ac"]) + yon * delta / KANAT_SURE, 0.0, 1.0)
		_bin["ac"] = ac
		_kanat_ac(ac)
		if faz == "ac" and ac >= 1.0:
			_bin["faz"] = "yuru"
			_bin["i"] = 0
		elif faz == "kapa" and ac <= 0.0:
			t._npc.erase(e)
			n.queue_free()
			_bekleyen = ""
			_bin = {}
		return
	if faz == "yuru":
		var yol: Array = [Vector2(0.0, 0.75), Vector2(0.0, 0.12)]
		var i: int = int(_bin["i"])
		var p: Vector2 = e["p"]
		var h: Vector2 = yol[i]
		var d: Vector2 = h - p
		e["kip"] = "yuru"
		if d.length() < 0.06:
			if i + 1 < yol.size():
				_bin["i"] = i + 1
				return
			n.visible = false                                  # kabine girdi
			e["kip"] = "dur"
			_bin["faz"] = "kapa"
			return
		var adm: Vector2 = d.normalized() * minf(d.length(), 1.0 * delta)
		p += adm
		e["p"] = p
		n.position = Vector3(p.x, 0.0, p.y)
		n.rotation.y = atan2(-d.x, -d.y)
