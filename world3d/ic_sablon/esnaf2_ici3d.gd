extends RefCounted
# v198 D9b: Mahalle dükkânları 2 (ic_temel3d.gd tür modülü; tek dosya, dört tür):
#   "nalbur"  nalbur/hırdavat: çekmeceli vida dolabı, askıda hortum-kürek-zincir, boya kovası yığını, tezgâhta terazi.
#             "Şunun adı ne?" diye sorulan usta, el hareketinden parçayı bulur.
#   "camasir" çamaşırhane / kuru temizleme: dönen çamaşır makineleri (tambur gerçekten döner), naylon kılıflı askılar,
#             ütü presi, bekleme bankı; üniformayı yıkatıp ütületebilirsin.
#   "emlak"   emlakçı: masa + müşteri koltukları, ilan panosu ("Fiyat sorunuz"), anahtar panosu, çay; kapalıyken de
#             vitrindeki ilanlar okunur.
#   "doviz"   döviz bürosu: gişe camı, arka duvarda canlı kur panosu (birkaç saniyede bir kıpırdar), para sayma makinesi,
#             kapıda güvenlik; bozuk para bozdurulur, panodaki kur ile gişe kuru denetlenir.
#  Oda: 7 x 6 m (yerel x simetrik, kapı z = 0). Sokakta kapının yanında cepheye dik levha (döviz/çamaşırhane ışıklı).
# KAPATMA: ENABLED = false → bu dört türe girilmez (kapıları eskisi gibi davranır). Tek tür için ic_temel3d.gd TURLER satırını sil.

const PS = preload("res://world3d/ic_sablon/personel3d.gd")   # v203 D5 çalışan modelleri
const ENABLED: bool = true
const EN_COK: int = 12
# etkileşim noktaları (yerel x, z)
const TEZ_P: Vector2 = Vector2(0.0, 3.4)
const PANO_P: Vector2 = Vector2(-2.7, 2.6)        # nalbur askı panosu
const BOYA_P: Vector2 = Vector2(2.1, 1.9)         # nalbur boya kovaları
const MAKINE_P: Vector2 = Vector2(2.1, 2.6)       # çamaşır makineleri
const MASA_P: Vector2 = Vector2(0.0, 2.5)         # emlakçı masası (müşteri koltuklarının önü)
const ILAN_P: Vector2 = Vector2(-2.8, 2.4)        # emlak ilan panosu
const KUR_P: Vector2 = Vector2(-1.9, 3.2)         # döviz kur panosu (gişenin sol ucu)

const AD: Dictionary = {"nalbur": "Nalbur ustası", "camasir": "Çamaşırhane", "emlak": "Emlakçı", "doviz": "Döviz gişesi"}
const LEVHA: Dictionary = {"nalbur": "NALBUR\nHIRDAVAT", "camasir": "KURU\nTEMİZLEME", "emlak": "EMLAK", "doviz": "DÖVİZ\nALTIN"}
const LEVHA_RENK: Dictionary = {"nalbur": Color(0.85, 0.45, 0.1), "camasir": Color(0.25, 0.55, 0.85), "emlak": Color(0.1, 0.4, 0.25),
	"doviz": Color(0.08, 0.08, 0.1)}
const LAF: Dictionary = {
	"nalbur": ["Usta, şu... ucu böyle dönen, yanında vida olan... — Dübel. Altılık mı sekizlik mi?",
		"Bir kilo çivi tart. — Kilo değil kardeşim, avuçla satıyoruz artık. — Avuç kaç gram? — Elin kaç gram?",
		"Musluk damlatıyor. — Conta değiştir. — Değiştirdim. — Bu sefer musluğu değiştir.",
		"Boya rengini tutturamadım, krem istedim fildişi oldu. — Aynı şey abla. — Değil, duvar biliyor.",
		"Silikon var mı? Banyoda bir boşluk var, ev sahibi görmeden kapatayım."],
	"camasir": ["Lekeye ne döktün? — Kebap. — Acılı mı? — Acılı. — Zor ama çıkar.",
		"Bu ceket kuru temizleme mi? — Etikette 'yıkamayınız, kurutmayınız, ütülemeyiniz' yazıyor. — O zaman giymeyiniz.",
		"Makine 3 bitti mi? — Sıkmada. Sıkma bitince bitti sayılır, kurutma ayrı.",
		"Teslim yarın 18.00. — Yarın düğün var. — O zaman bugün 18.00, ama ütü sizden.",
		"Çorabın teki yine kayıp. Makinelerin arkasında bir çorap ülkesi var, eminim."],
	"emlak": ["Metroya yürüme mesafesi. — Kaç dakika? — Siz nasıl yürürsünüz?",
		"Kira geçen yıl yarısıydı. — Geçen yıl ben de gençtim abla.",
		"Ev sahibi öğrenci istemiyor, evcil hayvan istemiyor, misafir istemiyor. — Kiracı istiyor mu? — Düşünüyor.",
		"Bahçe katı ama bahçe yok. — Neden bahçe katı diyorsunuz? — Kat bahçeye bakıyor, komşunun.",
		"Depozito, komisyon, ilk kira... — Bir de çay. — Çay bizden."],
	"doviz": ["Kur ne oldu? — Sabahtan beri üç kere sordunuz, üç kere değişti.",
		"Do you change euro? — Yes. — Good price? — Best price. Board price. Look board.",
		"Bozuk lira var mı? Dolmuşçu yüzlüğü almıyor.",
		"Altın gram ne kadar? — Almaya mı satmaya mı? — Bakmaya.",
		"Para sayma makinesi üç kere saydı, üçünde de aynı. Müşteri yine de elle saydı."],
}
const SOHBET: Dictionary = {
	"nalbur": ["\"Nalburda her şey var, yalnız müşteri ne istediğini bilmiyor. Ben de eliyle anlattığından buluyorum.\"",
		"\"Zabıta bey, kaldırıma kovaları ben koymadım, rüzgâr getirdi. Şaka şaka, alıyorum içeri.\"",
		"\"Bu çekmecelerde 400 çeşit vida var. Hangisinin nerede olduğunu benden başka bir tek kedi biliyor.\""],
	"camasir": ["\"Üniformaları biz yıkarız, cebinden hep ceza makbuzu çıkar. Kurutup katlıyoruz, geri veriyoruz.\"",
		"\"Öğrenciler dört haftalık çamaşırı tek makineye basar, sonra 'neden kokuyor' der.\""],
	"emlak": ["\"Bu mahallede ev aramazsınız, ev sizi bulur. Ben de aradayım işte.\"",
		"\"İlanda fiyat yazmıyoruz çünkü fiyat yazınca kimse çay içmeye gelmiyor.\""],
	"doviz": ["\"Kur panosuna bakan iki türlü insan vardır: alacak olan ve keşke alsaydım diyen.\"",
		"\"Turistler fiyatı sorar, mahalleli kuru; ikisi de sonunda aynı cümleyi kurar: 'Dün daha iyiydi.'\""],
}


static func acik_ozel(_v: Dictionary) -> bool:
	return false


static func _tur_of(v: Dictionary) -> String:
	var n: String = String(v.get("n", ""))
	if n.contains("Döviz"):
		return "doviz"
	if n.contains("Emlak"):
		return "emlak"
	if n.contains("Temizleme") or n.contains("Çamaşır"):
		return "camasir"
	return "nalbur"


var _tur: String = ""
var _tambur: Array = []          # çamaşır makinelerinin dönen tamburları (Node3D)
var _kur_lb: Array = []          # döviz: kur satırları (Label3D)
var _kur: Array = []             # döviz: [alış, satış] çiftleri
var _kur_t: float = 0.0


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_tur = String(t.tip)
	match _tur:
		"nalbur":
			_kur_dukkan(t, st, gl, wn, Color(0.86, 0.84, 0.78), Color(0.55, 0.32, 0.12))
			_kur_nalbur(t, st, gl)
		"camasir":
			_kur_dukkan(t, st, gl, wn, Color(0.9, 0.94, 0.97), Color(0.25, 0.5, 0.75))
			_kur_camasir(t, st, gl)
		"emlak":
			_kur_emlak(t, st, gl, wn)
		_:
			_kur_doviz(t, st, gl, wn)


# 7 x 6 m tek oda dükkân kabuğu + arka tezgâh (dukkan_ici3d.gd ile aynı ölçü)
func _kur_dukkan(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool, duvar: Color, vurgu: Color) -> void:
	t._oda(st, gl, wn, -3.5, 3.5, 6.0, 3.0, Color(0.6, 0.58, 0.55), Color(0.54, 0.52, 0.5), duvar, vurgu, 0.12, Color(0.95, 0.95, 0.93), 0.5)
	t._b(st, -2.5, 0.0, 4.0, 2.5, 0.95, 4.6, vurgu.lightened(0.25))
	t._b(st, -2.55, 0.95, 3.95, 2.55, 1.0, 4.65, Color(0.85, 0.8, 0.7))
	t._b(st, -2.2, 1.0, 4.2, -1.75, 1.2, 4.5, Color(0.2, 0.2, 0.22))                     # yazar kasa
	t._b(gl, -2.15, 1.2, 4.22, -1.8, 1.28, 4.24, Color(0.4, 0.9, 0.5))
	t._blk(-2.55, 3.95, 2.55, 4.65)
	t._lamba(st, gl, -1.5, 2.8, true, Color(1.0, 0.98, 0.92))
	t._lamba(st, gl, 1.5, 2.8, true, Color(1.0, 0.98, 0.92))


func _kur_nalbur(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	var rng: RandomNumberGenerator = t._rng
	# arka duvar: tavana kadar çekmeceli vida dolabı (her çekmecede beyaz etiket + pirinç kulp)
	t._b(st, -3.3, 0.0, 5.6, 3.3, 2.75, 6.0, Color(0.5, 0.36, 0.22))
	for iy in range(9):
		for ix in range(16):
			var x0: float = -3.22 + float(ix) * 0.405
			var y0: float = 0.1 + float(iy) * 0.29
			var c: Color = Color(0.62, 0.46, 0.3) if (ix + iy) % 2 == 0 else Color(0.58, 0.43, 0.27)
			t._b(st, x0, y0, 5.57, x0 + 0.385, y0 + 0.27, 5.6, c)
			t._b(st, x0 + 0.12, y0 + 0.17, 5.56, x0 + 0.27, y0 + 0.23, 5.57, Color(0.95, 0.94, 0.88))
			t._b(st, x0 + 0.16, y0 + 0.07, 5.55, x0 + 0.23, y0 + 0.11, 5.57, Color(0.8, 0.65, 0.3))
	t._blk(-3.5, 5.5, 3.5, 6.0)
	t._yazi("VİDA · DÜBEL · CIVATA · SOMUN · PUL · ÇİVİ (avuçla satılır)", Vector3(0.0, 2.88, 5.55), PI, 16, Color(0.25, 0.15, 0.05))
	# sol duvar: delikli askı panosu — yeşil hortum rulosu, kürek, tırmık, zincir, tel rulo
	t._b(st, -3.5, 0.8, 1.3, -3.45, 2.5, 3.9, Color(0.78, 0.74, 0.66))
	t._b(st, -3.45, 1.2, 1.5, -3.15, 1.85, 2.1, Color(0.15, 0.55, 0.2))                 # hortum rulosu
	t._b(st, -3.4, 1.3, 1.6, -3.2, 1.75, 2.0, Color(0.1, 0.4, 0.15))
	t._b(st, -3.44, 0.9, 2.35, -3.4, 2.35, 2.4, Color(0.6, 0.45, 0.25))                 # kürek sapı
	t._b(st, -3.45, 0.82, 2.22, -3.36, 1.2, 2.53, Color(0.45, 0.47, 0.5))               # kürek ağzı
	t._b(st, -3.44, 0.95, 2.75, -3.4, 2.4, 2.8, Color(0.6, 0.45, 0.25))                 # tırmık sapı
	t._b(st, -3.45, 2.3, 2.6, -3.38, 2.36, 2.95, Color(0.3, 0.3, 0.32))
	for zi in range(8):                                                                  # zincir halkaları
		t._b(st, -3.43, 2.25 - float(zi) * 0.1, 3.25, -3.39, 2.32 - float(zi) * 0.1, 3.3, Color(0.55, 0.56, 0.58))
	t._b(st, -3.45, 1.0, 3.45, -3.25, 1.4, 3.8, Color(0.75, 0.6, 0.35))                 # bakır tel rulosu
	t._blk(-3.5, 1.3, -3.1, 3.9)
	# sağ ön: boya kovası piramidi + renk kartelası standı
	var boya: Array = [Color(0.95, 0.95, 0.92), Color(0.92, 0.88, 0.75), Color(0.85, 0.35, 0.2), Color(0.3, 0.5, 0.75), Color(0.95, 0.8, 0.3)]
	for kat in range(3):
		for i in range(3 - kat):
			var bx: float = 2.45 + float(i) * 0.34 + float(kat) * 0.17
			var by: float = float(kat) * 0.36
			for zz in [1.25, 1.6]:
				var bz: float = float(zz)
				t._b(st, bx, by, bz, bx + 0.3, by + 0.34, bz + 0.3, Color(0.85, 0.85, 0.86))
				t._b(st, bx + 0.02, by + 0.1, bz - 0.005, bx + 0.28, by + 0.26, bz, boya[rng.randi() % boya.size()])
				t._b(st, bx + 0.01, by + 0.34, bz + 0.01, bx + 0.29, by + 0.36, bz + 0.29, Color(0.55, 0.55, 0.57))
	t._blk(2.4, 1.2, 3.5, 1.95)
	t._b(st, 3.3, 0.0, 2.3, 3.45, 1.5, 2.9, Color(0.85, 0.85, 0.85))                    # kartela standı
	for ki in range(6):
		t._b(st, 3.28, 0.7 + float(ki) * 0.12, 2.35, 3.3, 0.8 + float(ki) * 0.12, 2.85, boya[ki % boya.size()].lightened(0.1))
	# tezgâhta terazi + açık çivi kutusu + metre
	t._b(st, 0.3, 1.0, 4.15, 0.75, 1.06, 4.5, Color(0.85, 0.85, 0.86))
	t._b(st, 0.38, 1.06, 4.2, 0.68, 1.08, 4.45, Color(0.65, 0.66, 0.68))
	t._b(gl, 0.4, 1.0, 4.14, 0.55, 1.05, 4.15, Color(0.95, 0.3, 0.2))
	t._b(st, -0.6, 1.0, 4.2, -0.2, 1.1, 4.45, Color(0.55, 0.4, 0.25))
	t._b(st, -0.57, 1.1, 4.23, -0.23, 1.11, 4.42, Color(0.6, 0.6, 0.62))                # çiviler
	t._b(st, 1.2, 1.0, 4.25, 1.35, 1.12, 4.4, Color(0.95, 0.8, 0.1))                    # şerit metre
	t._yazi("VERESİYE\nYARIN", Vector3(-1.4, 1.55, 3.94), PI, 16, Color(0.6, 0.1, 0.1))


func _kur_camasir(t, st: SurfaceTool, gl: SurfaceTool) -> void:
	var rng: RandomNumberGenerator = t._rng
	# sağ duvar: dört çamaşır makinesi (beyaz gövde, siyah lomboz, içinde dönen çamaşır)
	_tambur.clear()
	for i in range(4):
		var z0: float = 1.25 + float(i) * 0.68
		t._b(st, 2.85, 0.0, z0, 3.5, 0.88, z0 + 0.64, Color(0.93, 0.93, 0.92))
		t._b(st, 2.84, 0.72, z0 + 0.05, 2.85, 0.84, z0 + 0.59, Color(0.75, 0.76, 0.78))    # kontrol paneli
		t._b(gl, 2.835, 0.76, z0 + 0.45, 2.84, 0.8, z0 + 0.55, Color(0.3, 0.9, 0.4) if i != 2 else Color(0.95, 0.5, 0.1))
		t._b(st, 2.83, 0.17, z0 + 0.1, 2.85, 0.63, z0 + 0.54, Color(0.35, 0.36, 0.38))     # lomboz çerçevesi
		t._b(st, 2.84, 0.2, z0 + 0.13, 2.86, 0.6, z0 + 0.51, Color(0.06, 0.07, 0.09))      # lomboz içi
		var pv: Node3D = Node3D.new()
		pv.position = Vector3(2.82, 0.4, z0 + 0.32)
		t._root.add_child(pv)
		var renk: Array = [Color(0.85, 0.2, 0.2), Color(0.2, 0.35, 0.75), Color(0.95, 0.95, 0.95), Color(0.95, 0.75, 0.2), Color(0.3, 0.6, 0.35)]
		for k in range(4):
			var mi: MeshInstance3D = MeshInstance3D.new()
			var bm: BoxMesh = BoxMesh.new()
			bm.size = Vector3(0.01, 0.1, 0.14)
			var mt: StandardMaterial3D = StandardMaterial3D.new()
			mt.albedo_color = renk[rng.randi() % renk.size()]
			bm.material = mt
			mi.mesh = bm
			var a: float = float(k) * PI * 0.5
			mi.position = Vector3(0.0, sin(a) * 0.09, cos(a) * 0.09)
			mi.rotation.x = a
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pv.add_child(mi)
		t._yazi(str(i + 1), Vector3(3.47, 1.15, z0 + 0.32), -PI * 0.5, 40, Color(0.2, 0.35, 0.6))
		_tambur.append({"n": pv, "h": rng.randf_range(2.5, 6.0) * (1.0 if i != 3 else 0.0)})   # 4. makine boş
	t._blk(2.8, 1.25, 3.5, 4.0)
	# sol duvar: naylon kılıflı teslim askısı (ray + kıyafetler duvara dik)
	t._b(st, -3.2, 2.05, 1.3, -3.16, 2.09, 3.9, Color(0.6, 0.6, 0.62))
	var z: float = 1.35
	var kr: Array = [Color(0.15, 0.15, 0.2), Color(0.85, 0.85, 0.82), Color(0.55, 0.15, 0.2), Color(0.2, 0.3, 0.5), Color(0.35, 0.4, 0.3)]
	while z < 3.75:
		var w: float = rng.randf_range(0.07, 0.12)
		var alt: float = rng.randf_range(0.75, 1.2)
		t._b(st, -3.45, alt, z, -2.9, 2.0, z + w, kr[rng.randi() % kr.size()])
		t._b(st, -3.47, alt - 0.05, z - 0.01, -2.88, 2.02, z + w + 0.01, Color(0.85, 0.9, 0.95))   # naylon kılıf (biraz büyük)
		t._b(st, -3.19, 2.0, z + w * 0.5 - 0.005, -3.17, 2.06, z + w * 0.5 + 0.005, Color(0.5, 0.5, 0.5))
		var etk: Color = Color(0.95, 0.85, 0.3) if rng.randf() < 0.3 else Color(0.98, 0.98, 0.96)
		t._b(st, -2.89, 1.55, z, -2.88, 1.62, z + 0.05, etk)                                # teslim fişi
		z += w + 0.04
	t._blk(-3.5, 1.3, -2.85, 3.9)
	# tezgâhta ütü presi + katlanmış gömlek yığını
	t._b(st, 0.4, 1.0, 4.15, 1.5, 1.18, 4.55, Color(0.92, 0.92, 0.9))
	t._b(st, 0.45, 1.18, 4.2, 1.45, 1.22, 4.5, Color(0.7, 0.72, 0.75))
	t._b(gl, 1.35, 1.1, 4.14, 1.45, 1.14, 4.15, Color(0.95, 0.2, 0.1))
	for gi in range(4):
		t._b(st, -0.9, 1.0 + float(gi) * 0.05, 4.2, -0.4, 1.045 + float(gi) * 0.05, 4.5, [Color(0.95, 0.95, 0.97), Color(0.7, 0.8, 0.95), Color(0.95, 0.95, 0.97), Color(0.9, 0.85, 0.8)][gi])
	# bekleme bankı (ön sol, kapının yanında)
	t._b(st, -3.2, 0.42, 0.45, -1.4, 0.47, 0.85, Color(0.35, 0.4, 0.45))
	t._b(st, -3.2, 0.0, 0.45, -3.1, 0.42, 0.85, Color(0.25, 0.25, 0.28))
	t._b(st, -1.5, 0.0, 0.45, -1.4, 0.42, 0.85, Color(0.25, 0.25, 0.28))
	t._blk(-3.2, 0.45, -1.4, 0.85)
	t._yazi("YIKAMA 120 ₺ · KURUTMA 80 ₺ · ÜTÜ (adet) 25 ₺\nKURU TEMİZLEME: TAKIM 250 ₺ · MONT 300 ₺", Vector3(0.0, 2.62, 5.95), PI, 18, Color(0.15, 0.3, 0.55))
	t._yazi("30 gün içinde alınmayan\nçamaşır hayır kurumuna\nbağışlanır (ütülü)", Vector3(-1.5, 1.62, 3.94), PI, 13, Color(0.25, 0.25, 0.28))
	t._b(gl, -0.4, 2.85, 5.93, 0.4, 2.9, 5.95, Color(0.6, 0.85, 1.0))


func _kur_emlak(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var yesil: Color = Color(0.1, 0.4, 0.25)
	t._oda(st, gl, wn, -3.5, 3.5, 6.0, 2.9, Color(0.62, 0.5, 0.38), Color(0.58, 0.46, 0.35), Color(0.93, 0.9, 0.84), Color(0.45, 0.32, 0.2), 0.9, Color(0.96, 0.96, 0.94), 0.5)
	# emlakçı masası + koltuğu (arka), iki müşteri koltuğu (önde, masaya bakar)
	var ahsap: Color = Color(0.32, 0.2, 0.12)
	t._b(st, -1.2, 0.0, 3.5, 1.2, 0.74, 4.3, ahsap)
	t._b(st, -1.25, 0.74, 3.45, 1.25, 0.78, 4.35, ahsap.lightened(0.12))
	t._b(st, 0.35, 0.78, 3.9, 0.95, 1.12, 4.0, Color(0.12, 0.12, 0.14))                  # monitör
	t._b(gl, 0.38, 0.81, 3.89, 0.92, 1.09, 3.9, Color(0.55, 0.7, 0.9))
	t._b(st, -0.9, 0.78, 3.6, -0.4, 0.8, 3.95, Color(0.97, 0.97, 0.95))                  # tapu fotokopisi
	t._b(st, -0.25, 0.78, 3.7, -0.18, 0.86, 3.77, Color(0.85, 0.45, 0.2))                # çay bardağı
	t._b(st, -1.1, 0.78, 4.05, -0.7, 0.81, 4.25, Color(0.8, 0.65, 0.3))                  # anahtar yığını
	t._sandalye(st, 0.0, 4.85, 0.0, false, Color(0.15, 0.15, 0.16))
	t._sandalye(st, -0.55, 2.95, PI, false, Color(0.45, 0.3, 0.2))
	t._sandalye(st, 0.55, 2.95, PI, false, Color(0.45, 0.3, 0.2))
	t._blk(-1.25, 3.45, 1.25, 5.2)
	t._levha(st, String(t._v.get("n", "EMLAK")).to_upper(), 0.0, 2.3, 4.4, 0.36, yesil, Color(1, 1, 1), 28)
	# sol duvar: ilan panosu (A4 ilanlar, bir kısmı sarı "FIRSAT")
	t._b(st, -3.5, 1.0, 1.3, -3.45, 2.2, 3.6, Color(0.6, 0.45, 0.28))
	for i in range(12):
		var pz: float = 1.4 + float(i % 4) * 0.55
		var py: float = 1.1 + float(i / 4) * 0.37
		t._b(st, -3.45, py, pz, -3.43, py + 0.32, pz + 0.24, Color(0.98, 0.97, 0.92) if i % 5 != 2 else Color(0.98, 0.88, 0.3))
		t._b(st, -3.43, py + 0.18, pz + 0.03, -3.425, py + 0.28, pz + 0.21, Color(0.6, 0.75, 0.85))   # minik ev fotoğrafı
	t._yazi("SATILIK · KİRALIK\nFİYAT SORUNUZ", Vector3(-3.42, 2.38, 2.45), PI * 0.5, 18, yesil)
	t._blk(-3.5, 1.3, -3.3, 3.6)
	# sağ duvar: anahtar panosu (numaralı kancalar)
	t._b(st, 3.45, 1.2, 1.6, 3.5, 2.1, 2.8, Color(0.85, 0.82, 0.75))
	for ki in range(18):
		var kz: float = 1.7 + float(ki % 6) * 0.18
		var ky: float = 1.35 + float(ki / 6) * 0.26
		t._b(st, 3.42, ky, kz, 3.45, ky + 0.02, kz + 0.02, Color(0.5, 0.5, 0.52))
		if ki % 4 != 1:
			t._b(st, 3.43, ky - 0.12, kz, 3.44, ky, kz + 0.04, Color(0.82, 0.68, 0.3))
	t._yazi("ANAHTARLAR\n(sormadan almayınız)", Vector3(3.42, 2.28, 2.2), -PI * 0.5, 14, Color(0.25, 0.25, 0.28))
	# arka sol: çay köşesi + dosya dolabı
	t._b(st, -3.4, 0.0, 5.3, -2.3, 0.9, 6.0, Color(0.8, 0.78, 0.72))
	t._b(st, -3.2, 0.9, 5.5, -2.95, 1.15, 5.75, Color(0.82, 0.82, 0.84))                # demlik
	t._b(st, -2.85, 0.9, 5.5, -2.7, 1.0, 5.65, Color(0.85, 0.45, 0.2))
	t._blk(-3.5, 5.3, -2.3, 6.0)
	t._b(st, 2.5, 0.0, 5.5, 3.4, 1.8, 6.0, Color(0.55, 0.57, 0.6))
	t._blk(2.5, 5.5, 3.5, 6.0)
	# saksıda kauçuk (giriş sağı)
	t._b(st, 2.7, 0.0, 0.5, 3.1, 0.4, 0.9, Color(0.6, 0.35, 0.2))
	t._b(st, 2.75, 0.4, 0.55, 3.05, 1.3, 0.85, Color(0.15, 0.4, 0.18))
	t._blk(2.7, 0.5, 3.1, 0.9)
	t._lamba(st, gl, -1.5, 3.0, true, Color(1.0, 0.95, 0.85))
	t._lamba(st, gl, 1.5, 3.0, true, Color(1.0, 0.95, 0.85))


func _kur_doviz(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	t._oda(st, gl, wn, -3.5, 3.5, 6.0, 3.0, Color(0.85, 0.84, 0.8), Color(0.78, 0.77, 0.74), Color(0.9, 0.88, 0.84), Color(0.2, 0.2, 0.22), 1.0, Color(0.95, 0.95, 0.93), 0.6)
	# gişe: duvardan duvara tezgâh + çelik dikmeler + iki kişilik cam (açıklık önünde para çekmecesi)
	t._b(st, -3.5, 0.0, 4.0, 3.5, 1.05, 4.5, Color(0.25, 0.22, 0.2))
	t._b(st, -3.5, 1.05, 3.95, 3.5, 1.1, 4.55, Color(0.55, 0.5, 0.45))
	for xp in [-3.45, -1.2, 1.2, 3.45]:
		var x: float = float(xp)
		t._b(st, x - 0.04, 1.1, 4.2, x + 0.04, 2.5, 4.28, Color(0.7, 0.72, 0.75))
	t._b(st, -3.5, 2.5, 4.18, 3.5, 2.56, 4.3, Color(0.7, 0.72, 0.75))
	t._b(gl, -1.16, 2.3, 4.235, 1.16, 2.33, 4.245, Color(0.75, 0.9, 1.0))               # camın üst parlaması
	t._b(st, -0.3, 1.1, 3.9, 0.3, 1.16, 4.2, Color(0.6, 0.62, 0.65))                     # para çekmecesi
	t._b(st, 0.6, 1.1, 4.3, 1.0, 1.32, 4.5, Color(0.2, 0.22, 0.25))                      # para sayma makinesi
	t._b(gl, 0.65, 1.28, 4.29, 0.8, 1.31, 4.3, Color(0.95, 0.3, 0.15))
	t._blk(-3.5, 3.9, 3.5, 4.6)
	# arka duvar: kur panosu (siyah zemin; satırlar Label3D, birkaç saniyede bir kıpırdar)
	t._b(st, -2.4, 1.55, 5.9, 2.4, 2.75, 6.0, Color(0.05, 0.05, 0.06))
	t._yazi("CİNS        ALIŞ      SATIŞ", Vector3(0.0, 2.62, 5.88), PI, 22, Color(0.95, 0.85, 0.3))
	_kur.clear()
	_kur_lb.clear()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = Game.day * 31 + 5
	var taban: Array = [["DOLAR", 41.6], ["EURO", 48.2], ["STERLİN", 55.4], ["GRAM ALTIN", 3750.0]]
	for i in range(taban.size()):
		var b: float = float(taban[i][1]) * (1.0 + rng.randf_range(-0.01, 0.012) + float(Game.day) * 0.0008)
		_kur.append([String(taban[i][0]), b])
		var lb: Label3D = Label3D.new()
		lb.font = preload("res://fonts/Inter-Bold.otf")
		lb.font_size = 22
		lb.pixel_size = 0.004
		lb.outline_size = 0
		lb.shaded = false
		lb.position = Vector3(0.0, 2.38 - float(i) * 0.2, 5.88)
		lb.rotation.y = PI
		lb.double_sided = false
		t._root.add_child(lb)
		_kur_lb.append(lb)
	_kur_yaz(0)
	# ön: bekleme sırası şeridi + duvarda "Kimliksiz işlem yapılmaz" + tavan kamera kubbesi
	t._b(st, -2.8, 0.0, 2.6, -2.74, 0.95, 2.66, Color(0.7, 0.72, 0.75))
	t._b(st, 2.74, 0.0, 2.6, 2.8, 0.95, 2.66, Color(0.7, 0.72, 0.75))
	t._b(st, -2.74, 0.88, 2.61, 2.74, 0.92, 2.65, Color(0.6, 0.1, 0.12))                 # kırmızı sıra bandı
	t._yazi("Lütfen şeridin arkasında bekleyiniz", Vector3(0.0, 1.05, 2.6), PI, 12, Color(0.6, 0.1, 0.12))
	t._yazi("KİMLİKSİZ İŞLEM YAPILMAZ\nPARANIZI GİŞEDEN AYRILMADAN SAYINIZ", Vector3(-3.47, 1.9, 1.6), PI * 0.5, 16, Color(0.15, 0.15, 0.18))
	t._b(st, 2.9, 2.85, 1.0, 3.2, 3.0, 1.3, Color(0.15, 0.15, 0.16))
	t._b(gl, 3.02, 2.84, 1.12, 3.08, 2.85, 1.18, Color(0.95, 0.1, 0.1))                  # kamera ışığı
	t._lamba(st, gl, -1.5, 2.6, true, Color(1.0, 1.0, 0.97))
	t._lamba(st, gl, 1.5, 2.6, true, Color(1.0, 1.0, 0.97))


func _kur_yaz(oynat: int) -> void:
	for i in range(_kur.size()):
		var c: Array = _kur[i]
		var once: float = float(c[1])
		if oynat != 0:
			c[1] = once * (1.0 + randf_range(-0.0015, 0.0016))
		var al: float = float(c[1])
		var sat: float = al * (1.006 if i < 3 else 1.015)
		var yon: String = "↑" if al >= once else "↓"
		var lb: Label3D = _kur_lb[i]
		if not is_instance_valid(lb):
			continue
		var fmt: String = "%-11s %8.2f   %8.2f  %s" if i < 3 else "%-11s %8.0f   %8.0f  %s"
		lb.text = fmt % [String(c[0]), al, sat, yon]
		lb.modulate = Color(0.35, 0.95, 0.45) if al >= once else Color(0.95, 0.3, 0.25)


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var h: float = Game.hour()
	match String(t.tip):
		"nalbur":
			t._isci("yaya_amca_1", 0.0, 5.05, 0.0, "kasa")                                    # usta
			t._isci("yaya_genc_2", -2.6, 3.2, -PI * 0.5, "dur")                               # çırak askı panosunda
			if rng.randf() < 0.65:
				t._isci("yaya_amca_2" if rng.randf() < 0.5 else "yaya_teyze_1", 0.6, 3.35, PI, "konus")
		"camasir":
			t._isci("yaya_teyze_2", 0.9, 5.05, 0.0, "izgara")                                 # ütü presi başında
			var n: int = 1 + rng.randi() % 2 if (h >= 17.0 or Game.weekday() >= 5) else rng.randi() % 2
			for i in range(n):
				_oturt(t, "ogrenci" if i == 0 else "yaya_genc_1", -2.9 + float(i) * 0.75, 0.65, PI)
			if rng.randf() < 0.5:
				t._isci("yaya_teyze_3", -0.5, 3.35, PI, "konus")
		"emlak":
			_oturt(t, PS.ad("emlakci", "yaya_esnaf_2"), 0.0, 4.85, 0.0)
			if rng.randf() < 0.7:
				_oturt(t, "yaya_genc_3" if rng.randf() < 0.5 else "yaya_teyze_1", -0.55, 2.95, PI)
			if rng.randf() < 0.35:
				_oturt(t, "yaya_genc_1", 0.55, 2.95, PI)
		_:
			t._isci(PS.ad("banka_memure", "yaya_esnaf_1"), 0.0, 5.0, 0.0, "kasa")            # gişe memuru
			t._isci(PS.ad("guvenlik", "yaya_amca_3"), 2.9, 0.9, -PI * 0.75, "dur")                               # güvenlik (kapı yanı)
			var kuyruk: int = 1 + rng.randi() % 3 if h >= 10.0 and h < 16.0 else rng.randi() % 2
			for i2 in range(kuyruk):
				var ad: String = "turist" if rng.randf() < 0.45 else ["yaya_amca_2", "yaya_teyze_3", "yaya_genc_2"][rng.randi() % 3]
				t._isci(ad, float(i2) * 0.15, [3.35, 2.15, 1.45][i2], PI, "dur" if i2 > 0 else "konus")


# Oturan kişi (kalça koltukta): dukkan_ici3d.gd ile aynı düzen.
func _oturt(t, ad: String, x: float, z: float, yaw: float) -> void:
	if t._npc.size() >= EN_COK:
		return
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return
	var hp: Vector3 = Vector3(x, 0.53, z)
	var b: Basis = Basis(Vector3.UP, yaw)
	(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = ""
	t._npc.append({"d": d, "kip": "koltuk", "sd": x * 2.3 + z, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func adim(_t, delta: float, _lp: Vector2) -> void:
	for e in _tambur:
		var n: Node3D = e["n"]
		if is_instance_valid(n):
			n.rotate_x(delta * float(e["h"]))
	if not _kur_lb.is_empty():
		_kur_t -= delta
		if _kur_t <= 0.0:
			_kur_t = randf_range(2.5, 5.0)
			_kur_yaz(1)


# ---------- etkileşim ----------
func hud(t, lp: Vector2) -> Dictionary:
	match String(t.tip):
		"nalbur":
			if lp.distance_to(PANO_P) < 0.9:
				return {"prompt": "Askı panosu", "prompt_sub": "E: bak", "prompt_key": "E"}
			if lp.distance_to(BOYA_P) < 0.8:
				return {"prompt": "Boya kovaları", "prompt_sub": "E: renk kartelasına bak", "prompt_key": "E"}
		"camasir":
			if lp.distance_to(MAKINE_P) < 0.9:
				return {"prompt": "Çamaşır makineleri", "prompt_sub": "E: dönen çamaşırı izle", "prompt_key": "E"}
		"emlak":
			if lp.distance_to(ILAN_P) < 1.0:
				return {"prompt": "İlan panosu", "prompt_sub": "E: ilanları oku", "prompt_key": "E"}
			if lp.distance_to(MASA_P) < 1.2:
				return {"prompt": "Emlakçı", "prompt_sub": "E: ev sor · çay · denetim", "prompt_key": "E"}
			return {}
		"doviz":
			if lp.distance_to(KUR_P) < 0.9:
				return {"prompt": "Kur panosu", "prompt_sub": "E: kurlara bak", "prompt_key": "E"}
	if lp.distance_to(TEZ_P) < 1.2:
		return {"prompt": String(AD.get(t.tip, "Usta")), "prompt_sub": "E: alışveriş · sohbet · denetim", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var tur: String = String(t.tip)
	var m = t._wd.main
	var ad: String = String(t._v.get("n", ""))
	var rng: RandomNumberGenerator = t._rng
	if tur == "nalbur" and lp.distance_to(PANO_P) < 0.9:
		Game.advance_minutes(1)
		var l1: Array = ["Askıda hortum, kürek, tırmık, zincir. Çırak: \"Hortum metreyle abi. Kaç metre? — Bahçe ne kadar? — Bahçe yok, balkon. — O zaman iki metre, bir de saksı al.\"",
			"Zincirin etiketinde \"Kilosu 180 ₺\" yazıyor. Bir zincirin kilosunu ilk kez düşündün.",
			"Kürek sapında el yazısıyla \"Kar küreği değildir\". Altında daha küçük: \"Ama olur.\""]
		Game.toast.emit(String(l1[rng.randi() % l1.size()]))
		return true
	if tur == "nalbur" and lp.distance_to(BOYA_P) < 0.8:
		Game.advance_minutes(1)
		Game.toast.emit("Kartelada 40 ton beyaz: \"Kırık beyaz\", \"Kemik\", \"Fildişi\", \"Süt\", \"Yumurta kabuğu\", \"Bulut\". Hepsi beyaz. Usta: \"Duvara sürünce farkı anlarsın.\" Anlamadın.")
		return true
	if tur == "camasir" and lp.distance_to(MAKINE_P) < 0.9:
		var k: String = "camasir_izle_%d" % Game.day
		Game.advance_minutes(5)
		if Game.flags.has(k):
			Game.toast.emit("Makine 3 sıkmada; çamaşırlar bir an duvar gibi dönüyor. Dördüncü makine boş, kapağında \"ARIZALI DEĞİL, DİNLENİYOR\" yazıyor.")
			return true
		Game.flags[k] = true
		Game.energy = mini(100, Game.energy + 2)
		Game.stats_changed.emit()
		Game.toast.emit("Beş dakika boyunca dönen çamaşırı izledin. Kırmızı bir çorap üç turda bir camda görünüyor. Bekleyen öğrenci: \"Abi ben de bunun için geliyorum.\" (+2 enerji)")
		return true
	if tur == "emlak":
		if lp.distance_to(ILAN_P) < 1.0:
			Game.advance_minutes(2)
			Game.toast.emit(_ilan(rng))
			return true
		if lp.distance_to(MASA_P) < 1.2:
			var ops: Array = [
				{"t": "Kiralık 1+1 sor (mahallede)", "cb": _kira.bind(t)},
				{"t": "Çay iç (ikram)", "cb": _emlak_cay.bind(t)}]
			var dk0: String = "dukkan2_den_%d_%d" % [int(t._v.get("id", 0)), Game.day]
			if not Game.flags.has(dk0):
				ops.append({"t": "Denetim: yetki belgesi + ilan fiyatı (zabıta)", "cb": _denetim.bind(t, tur, dk0)})
			ops.append({"t": "Sohbet", "cb": _sohbet.bind(t, tur)})
			m.menu.open("%s — Emlakçı" % ad, ops)
			return true
		return false
	if tur == "doviz" and lp.distance_to(KUR_P) < 0.9:
		Game.advance_minutes(1)
		var s: String = ""
		for c in _kur:
			s += "%s %.2f · " % [String((c as Array)[0]), float((c as Array)[1])]
		Game.toast.emit("Pano: %s Sen bakarken iki satır kırmızıya döndü. Kuyruktaki amca: \"Bakma evladım, baktıkça düşüyor.\"" % s.trim_suffix(" · "))
		return true
	if lp.distance_to(TEZ_P) < 1.2:
		var ops2: Array = _tezgah_ops(t, tur)
		var dk: String = "dukkan2_den_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			var dyaz: String = "Denetim: kur panosu = gişe kuru mu? (zabıta)" if tur == "doviz" else "Denetim: ruhsat, fiyat listesi, kaldırım (zabıta)"
			ops2.append({"t": dyaz, "cb": _denetim.bind(t, tur, dk)})
		ops2.append({"t": "Sohbet", "cb": _sohbet.bind(t, tur)})
		m.menu.open("%s — Cüzdan: %s ₺" % [ad, Game.fmt(Game.money)], ops2)
		return true
	return false


func _tezgah_ops(_t, tur: String) -> Array:
	match tur:
		"nalbur":
			return [
				{"t": "Bir avuç vida (tartıyla) — 10 ₺", "cb": _al.bind(10, "Usta vidaları avuçladı, teraziye koydu, iki tane geri aldı, bir tane geri koydu: \"Tamam, 10 lira.\"")},
				{"t": "LED ampul — 45 ₺", "cb": _al.bind(45, "LED ampul aldın. Usta: \"Bu 15 yıl yanar.\" Kutuda \"2 yıl garanti\" yazıyor. Arada 13 yıl umut var.")},
				{"t": "Silikon + tabanca — 90 ₺", "cb": _al.bind(90, "Silikon ve tabanca aldın. Usta: \"Sıkarken elini yıkamadan yüzüne dokunma; geçen hafta biri bıyığını yapıştırdı.\"")},
				{"t": "\"Şunun adı ne?\" diye el hareketiyle bir parça tarif et", "cb": _tarif}]
		"camasir":
			return [
				{"t": "Üniformayı yıkat + ütület — 70 ₺ (40 dk)", "cb": _uniforma},
				{"t": "Yelekteki kebap lekesini çıkart — 30 ₺", "cb": _al.bind(30, "Kalfa lekeye baktı, kokladı: \"Adana, acılı, üç gün önce.\" Leke on dakikada gitti; hafızan gitmedi.")}]
		_:
			return [
				{"t": "100 ₺'yi bozuk paraya bozdur (dolmuş için)", "cb": _bozuk},
				{"t": "Gram altın fiyatı sor (merak)", "cb": _altin}]


func _al(fiyat: int, msg: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺, yetmiyor. Usta: \"Sonra getirirsin.\" Zabıta veresiye almaz; vazgeçtin." % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.advance_minutes(3)
	Game.stats_changed.emit()
	Game.toast.emit("%s (−%d ₺)" % [msg, fiyat])


func _tarif() -> void:
	Game.advance_minutes(2)
	var l: Array = ["Ellerinle havada bir şey çizdin: ucu sivri, ortası tırtıllı, arkası düz. Usta bakmadan çekmeceyi açtı: \"Akıllı vida, 4x40. Kaç tane?\"",
		"\"Duvara takılan, içine bir şey giren, giren şey de dönen...\" Usta: \"Dübel.\" — \"Hayır, onun öbür türlüsü.\" — \"Kelebek dübel.\" Haklıydı.",
		"\"Musluğun altındaki, yuvarlak, lastik...\" Usta tek kelimeyle bitirdi: \"Conta.\" Sonra ekledi: \"Bir tane değil, üç al; ikisini kaybedeceksin.\""]
	Game.toast.emit(String(l[randi() % l.size()]))


func _uniforma() -> void:
	if Game.money < 70:
		Game.toast.emit("70 ₺ yok. Kalfa: \"Sadece ütüleyelim mi? Ütü 25.\" Onu da sonraya bıraktın.")
		return
	Game.money -= 70
	Game.stat("harcama", 70)
	Game.advance_minutes(40)
	Game.flags["uniforma_temiz"] = Game.day
	Game.flags.erase("uniforma_leke")       # v307 güvercin/toz lekesi de gider (uniforma_leke3d)
	Game.flags.erase("uniforma_leke_tur")
	Game.energy = mini(100, Game.energy + 3)
	Game.stats_changed.emit()
	Game.toast.emit("Kırk dakika bankta eşofmanla oturdun, makine 2'yi izledin. Yelek ütülü, paçada keskin çizgi; cepten iki ceza makbuzu, bir simit kâğıdı çıktı, katlanıp poşete kondu. (−70 ₺, +3 enerji)")


func _bozuk() -> void:
	Game.advance_minutes(3)
	if Game.money < 100:
		Game.toast.emit("Cüzdanda yüzlük yok ki bozdurasın. Memur: \"O zaman bozuk zaten bozuk.\"")
		return
	Game.toast.emit("Memur yüzlüğü ışığa tuttu, makineden geçirdi, sonra beş yirmilik ve bir avuç bozuk uzattı: \"Dolmuşçular yüzlüğü sevmez, siz de sevmeyin.\" (Bozuk para cebinde şıngırdıyor.)")


func _altin() -> void:
	Game.advance_minutes(2)
	var g: float = float((_kur[3] as Array)[1]) if _kur.size() > 3 else 3750.0
	Game.toast.emit("Gram altın %.0f ₺. Memur: \"Almaya mı satmaya mı?\" — \"Bakmaya.\" — \"Bakmak bedava, ama kur bakarken de değişiyor.\"" % g)


func _ilan(rng: RandomNumberGenerator) -> String:
	var l: Array = ["İlan: \"SATILIK 3+1, denize sıfır.\" Altında küçük: \"Deniz 1,2 km. Sıfır: bina sıfır.\"",
		"İlan: \"KİRALIK 1+1, öğrenciye uygun.\" Altında: \"Depozito 3 kira, komisyon 1 kira, bir de anlayış.\"",
		"İlan: \"SATILIK DÜKKÂN, işlek cadde.\" İşlek: önünden otobüs geçiyor, durmuyor.",
		"İlan: \"KİRALIK 2+1 bahçe katı.\" Fotoğrafta bahçe yok; pencereden komşunun saksısı görünüyor.",
		"İlan: \"Metroya 5 dk.\" Kalemle eklenmiş: \"koşarak, inişte\".",
		"İlan: \"Fiyat sorunuz.\" Sordun. Emlakçı: \"Size özel.\" Sana özel olan şey fiyattan önce gelen çaydı."]
	return String(l[rng.randi() % l.size()])


func _kira(t) -> void:
	Game.advance_minutes(10)
	var l: Array = ["Emlakçı ekrana baktı, gözlüğünü çıkardı, sana baktı: \"Bütçeniz?\" Söyledin. Gözlüğünü geri taktı: \"Bir de Esenyurt'a bakalım mı?\"",
		"\"Bir tane var, harika. Güneş alıyor, metroya yakın, ev sahibi melek.\" — \"Kaç?\" — \"Dün tuttular.\"",
		"\"Zabıtaya ev sahibi hayır demez.\" Telefon etti. Ev sahibi hayır dedi: \"Kapının önüne ayakkabı koyar mı?\" Koyarsın.",
		"Emlakçı üç ilan gösterdi; üçü de aynı evin farklı açıdan fotoğrafıymış. \"Farklı ışıkta farklı ev, abi.\""]
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func _emlak_cay(_t) -> void:
	Game.advance_minutes(6)
	var k: String = "emlak_cay_%d" % Game.day
	if Game.flags.has(k):
		Game.toast.emit("İkinci çay geldi. Emlakçı: \"Çay bizden, ev de bizden olsun inşallah.\" Ev hâlâ yok.")
		return
	Game.flags[k] = true
	Game.energy = mini(100, Game.energy + 3)
	Game.stats_changed.emit()
	Game.toast.emit("Çay ince belli bardakta, yanında iki lokum. Emlakçı: \"Bu mahallede çaysız konuşulmaz, kira da çaysız konuşulmaz.\" (+3 enerji)")


func _sohbet(t, tur: String) -> void:
	Game.advance_minutes(4)
	var l: Array = SOHBET.get(tur, ["\"Kolay gelsin.\""])
	Game.toast.emit(String(l[t._rng.randi() % l.size()]))


func _denetim(t, tur: String, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(10)
	if t._rng.randf() < 0.6:
		var iyi: Dictionary = {"nalbur": "Ruhsat, fiyat listesi, yangın tüpü tamam; tiner ve boya kapalı dolapta. Usta: \"Kovaları da içeri aldım, rüzgâr yine getirmesin.\"",
			"camasir": "Ruhsat duvarda, fiyat listesi asılı, kazanın bakım etiketi bu yıl. Kalfa: \"Üniformanızı da bir yıkayalım mı, denetim indirimiyle?\"",
			"emlak": "Yetki belgesi çerçevede, ilanların hepsinde fiyat ve metrekare var. Emlakçı: \"'Fiyat sorunuz' yazıyordu, dün sildim; içim acıdı.\"",
			"doviz": "Panodaki kur ile gişe fişindeki kur birebir aynı, yetki belgesi asılı, kimlik defteri tutuluyor. Memur fişi damgaladı: \"Size de bir hatıra.\""}
		Game.toast.emit(String(iyi.get(tur, "Belgeler tamam.")))
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.stats_changed.emit()
	var kot: Dictionary = {"nalbur": "Kaldırıma el arabası, üç kürek ve boya kovası piramidi dizilmiş; yayalar yola iniyor. Sözlü uyarı; çırak her şeyi içeri taşıdı, iki kez. (Amir +1)",
		"camasir": "Fiyat listesinde kuru temizleme yok: \"Kumaşa göre.\" Liste astırdın; kalfa \"Takım 250\" yazdı, sonra \"ama yün 300\" ekledi. Sözlü uyarı. (Amir +1)",
		"emlak": "Vitrindeki ilanların yarısında fiyat yok, birinde \"denize sıfır\" yazan ev denizi hiç görmüyor. Fiyat yazdırdın, \"sıfır\" kelimesini sildirdin. Sözlü uyarı. (Amir +1)",
		"doviz": "Panoda dolar bir fiyat, gişe fişinde beş kuruş fazlası. Memur: \"Pano yavaş güncelleniyor.\" Panoyu güncelletip fişi düzelttirdin. Sözlü uyarı. (Amir +1)"}
	Game.toast.emit(String(kot.get(tur, "Sözlü uyarı. (Amir +1)")))


func laf() -> Array:
	return LAF.get(_tur, [])


func sohbet() -> Array:
	return SOHBET.get(_tur, [])


func giris(ad: String) -> String:
	match _tur_of({"n": ad}):
		"nalbur":
			return "%s. Makine yağı, kauçuk ve demir tozu kokusu; usta tezgâhta bir avuç vidayı tartıyor." % ad
		"camasir":
			return "%s. Sıcak buhar ve deterjan kokusu; makineler uğulduyor, ütü presi arada \"pıss\" diyor." % ad
		"emlak":
			return "%s. Masada çay, ekranda ilanlar; emlakçı telefonda \"Evet abla, güneş alıyor\" diyor." % ad
	return "%s. Gişe camının ardında para sayma makinesi vızıldıyor; panoda rakamlar kıpırdıyor." % ad


func cikis() -> String:
	return "Dışarı çıktın; sokak gürültüsü kapıdan içeri dolmaya hazır bekliyordu."


func kapali(_t, v: Dictionary) -> bool:
	var tur: String = _tur_of(v)
	if tur == "emlak":
		Game.advance_minutes(2)
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.randomize()
		Game.toast.emit("%s kapalı; vitrine yapıştırılmış ilanları okudun. %s" % [String(v.get("n", "Emlak")), _ilan(rng)])
		return true
	if tur == "doviz":
		Game.advance_minutes(1)
		Game.toast.emit("%s kapalı. Camdaki kâğıtta dünkü kurlar elle yazılmış, altına \"Kur değişkendir\" eklenmiş; kâğıt değişmiyor." % String(v.get("n", "Döviz")))
		return true
	return false


func kapali_hud(v: Dictionary) -> String:
	var tur: String = _tur_of(v)
	if tur == "emlak":
		return " · E: vitrindeki ilanları oku"
	if tur == "doviz":
		return " · E: camdaki kâğıda bak"
	return ""


# ---------- sokak: kapının yanında cepheye dik iki yüzlü levha ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if not ENABLED:
		return []
	var tur: String = _tur_of(v)
	var c: Vector2 = a + f * 2.95 - r * 1.35
	var y0: float = float(t.zemin_y(c.x, c.y))
	var k0: Vector2 = c
	var k1: Vector2 = c - f * 0.8
	t._b(st, minf(k0.x, k1.x) - 0.02, y0 + 3.2, minf(k0.y, k1.y) - 0.02, maxf(k0.x, k1.x) + 0.02, y0 + 3.25, maxf(k0.y, k1.y) + 0.02, Color(0.3, 0.3, 0.32))
	var m0: Vector2 = c - f * 0.9 - r * 0.04
	var m1: Vector2 = c - f * 0.1 + r * 0.04
	var renk: Color = LEVHA_RENK.get(tur, Color(0.3, 0.3, 0.3))
	var isikli: bool = tur == "doviz" or tur == "camasir"
	t._b(gl if isikli else st, minf(m0.x, m1.x), y0 + 2.5, minf(m0.y, m1.y), maxf(m0.x, m1.x), y0 + 3.15, maxf(m0.y, m1.y), renk)
	var yc: Color = Color(1.0, 0.82, 0.25) if tur == "doviz" else Color(1, 1, 1)
	for yon in [-1.0, 1.0]:
		var nr: Vector2 = r * float(yon)
		var lb: Label3D = Label3D.new()
		lb.text = String(LEVHA.get(tur, ""))
		lb.font = preload("res://fonts/Inter-Bold.otf")
		lb.font_size = 44
		lb.pixel_size = 0.004
		lb.outline_size = 0
		lb.shaded = false
		lb.modulate = yc
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var cc: Vector2 = c - f * 0.5 + nr * 0.05
		lb.position = Vector3(cc.x, y0 + 2.83, cc.y)
		lb.rotation.y = atan2(nr.x, nr.y)
		lb.double_sided = false
		lb.visibility_range_end = 70.0
		t._dis_root.add_child(lb)
	return []
