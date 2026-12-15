extends RefCounted
# v437 E7: Berber ve bayan kuaförü içi (ic_temel3d.gd tür modülü; iki tür tek dosyada).
#  Ölçüler gerçek: mahalle berberi ~35-40 m² (7 x 5.5 m, 3 m tavan). Sağ duvar boydan ayna + 85 cm konsol, önünde 1.4 m
#  arayla üç hidrolik berber koltuğu (oturak 58 cm, sırtlık + başlık, ayaklık). Sol duvarda bekleme kanepesi + sehpada
#  gazete, arka duvarda televizyon (maç özeti), çay ocağı, saç yıkama lavabosu, havlu dolabı. Siyah-beyaz dama karo.
#  Kuaför: açık pembe duvar, beyaz koltuklar, arkada iki yıkama lavabosu, solda kask fön koltukları, ürün rafı.
#  * Kişiler: usta (berber.glb / kuafor.glb) ilk koltuktaki müşterinin arkasında; kalfa (berber_kalfa.glb) çay ocağında;
#    kanepede sıra bekleyenler gazete/telefonla. Usta makasla keserken ara ara müşteriyle sohbete döner.
#  * E: boş koltuk → saç / sakal / ense (para + süre; enerji +5; haftada bir "Tıraşlı zabıta" amirin gözüne girer, Amir +1),
#    denetim (fiyat tarifesi + tek kullanımlık jilet / sterilizatör; günde bir); kanepe → sıra bekle (mahalle dedikodusu),
#    kalfadan bedava çay. Berberler Pazartesi kapalı (eski esnaf geleneği).
#  * v476: sokak cephesinde kapının yanında dönen berber direği (dis, DIREK).
# KAPATMA: ENABLED = false (ya da ic_temel3d.gd TURLER'den "berber" ve "kuafor" satırlarını sil) → eskisi gibi girilmez.

const ENABLED: bool = true
const PS = preload("res://world3d/ic_sablon/personel3d.gd")
const EN_COK: int = 12
const KOLTUK_Z: Array = [1.7, 3.1, 4.5]
const KOLTUK_X: float = 2.35
const BOS_P: Vector2 = Vector2(1.7, 3.1)          # boş koltuğun arkası (oyuncunun durduğu yer)
const KANEPE_P: Vector2 = Vector2(-1.5, 2.7)
const HIZMET_B: Array = [
	["Saç kesimi", 350, 35, "Usta makası iki kez boşta şaklattı, sonra başladı. \"Yanlar kısa, üst dursun\" dedin; üst de kısaldı ama yakıştı."],
	["Sakal tıraşı (ustura + sıcak havlu)", 200, 20, "Sıcak havlu yüzüne kapandı, bir an dünyayı unuttun. Ustura tek geçiş; usta \"Bu yüz tutanak yazar\" dedi."],
	["Saç + sakal", 500, 50, "Saç, sakal, kulak kılı, kaş... Usta \"Bunu da alalım\" dedikçe aldı. Kalktığında aynada başka bir zabıta vardı."],
	["Ense tıraşı", 100, 10, "Ense tıraşı bitti, kolonya ensene şaplak diye indi. \"Sıhhatler olsun!\" — üç kişi aynı anda söyledi."]]
const HIZMET_K: Array = [
	["Fön", 300, 30, "Kalfa saçını iki fırçayla şişirdi. Aynada 90'lar dizi oyuncusuna dönmüşsün; bere takmasan iyi olur."],
	["Saç kesimi (yıkama dahil)", 450, 45, "Lavaboda başın geriye yatınca uyuyakaldın. Uyandığında kesim bitmiş, kuaför \"Sizi uyandırmaya kıyamadım\" dedi."],
	["Kaş alma (iple)", 150, 15, "İple kaş alındı. Gözünden iki damla yaş geldi, \"tozdan\" dedin. Kimse inanmadı."]]
const LAF_B: Array = ["Usta, yanlar kısa, üst dursun. — Tamam abi. (Üst durmayacak.)", "Kolonya mı, losyon mu? — Kolonya! Limon!",
	"Sırada kim var? — Ben vardım ama çaya kaldım.", "Usta, geçen sefer çok kısa oldu. — Uzar abi, uzar.",
	"Bu maçı hakem verdi, yazın bunu bir kenara.", "Kalfa, iki çay! Bir de beyefendiye!"]
const LAF_K: Array = ["Röfle mi, balyaj mı? — Hangisi daha az sürer?", "Kızım biraz daha kabart, düğün akşam.",
	"Boya kurusun, yarım saat. — Yarım saat mi? Telefonum yüzde on!", "Ay şu fön bir kapansa da konuşsak.",
	"Komşunun gelini de buraya geliyormuş, duydun mu?"]
const SOHBET_B: Array = ["\"Zabıta bey, mahallede ne olup bittiğini muhtar değil berber bilir. Muhtar da buradan öğrenir zaten.\"",
	"\"Kırk yıldır makas sallıyorum. Saç modası değişir, ense aynı kalır.\"",
	"\"Pazartesi kapalıyız; berberin pazartesisi kutsaldır. Neden diye sorma, babamdan gördük.\"",
	"\"Gençler gelip telefondan futbolcu fotoğrafı gösteriyor. Ben de keserim; benzemezse futbolcu değişmiştir.\""]
const SOHBET_K: Array = ["\"Zabıta bey, kuaföre erkek gelince herkes susar. Sen gidince konu sensin, haberin olsun.\"",
	"\"Düğün sezonunda sabah altıda açıyoruz. Gelin başı üç saat, gelinin annesi dört saat.\"",
	"\"Kask fönün altındaki teyze iki saattir orada. Saçı kurudu, sohbet bitmedi.\""]
const DEDIKODU: Array = ["Kanepede beklerken yan koltuktaki amca anlattı: köşedeki manav terazisini \"kalibre\" ettirmiş, şimdi her şey 1 kilo 100 gram geliyormuş.",
	"Gazetenin spor sayfası on kişiden geçmiş, yarısı yırtık. Bekleyenler maçı yeniden oynadı; üç penaltı verildi, ikisi tartışmalı.",
	"Sıradaki genç saçının \"yanlarına 0 numara, üstüne doğal dağınık\" olacağını anlattı. Usta duymadı, sen duydun; içinden geçmiş olsun dedin.",
	"Bekleyen teyze, oğlunu tıraşa getirmiş; mahalledeki kira artışlarını tek tek saydı. Not almadın ama aklında kaldı.",
	"Televizyonda yemek yarışması. Kanepe ikiye bölündü: \"Tuzu az\" diyenler ve \"Jüri kıskanıyor\" diyenler."]

var _tur: String = ""
var _usta: Dictionary = {}
var _usta_t: float = 0.0


static func acik_ozel(_v: Dictionary) -> bool:
	return false


static func _kadin(t) -> bool:
	return String(t.tip) == "kuafor"


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	_tur = String(t.tip)
	var k: bool = _kadin(t)
	if k:
		t._oda(st, gl, wn, -3.5, 3.5, 5.5, 3.0, Color(0.93, 0.93, 0.92), Color(0.84, 0.84, 0.85), Color(0.95, 0.87, 0.87),
			Color(0.97, 0.95, 0.95), 0.9, Color(0.98, 0.97, 0.97), 0.6)
	else:
		t._oda(st, gl, wn, -3.5, 3.5, 5.5, 3.0, Color(0.92, 0.92, 0.9), Color(0.1, 0.1, 0.11), Color(0.9, 0.87, 0.8),
			Color(0.36, 0.23, 0.14), 1.0, Color(0.96, 0.95, 0.93), 0.4)
	var rng: RandomNumberGenerator = t._rng
	var krom: Color = Color(0.72, 0.73, 0.75)
	var deri: Color = Color(0.95, 0.94, 0.93) if k else Color(0.42, 0.08, 0.08)
	# ayna duvarı + konsol (sağ duvar)
	t._b(st, 3.05, 0.0, 1.0, 3.5, 0.85, 5.2, Color(0.95, 0.95, 0.94) if k else Color(0.3, 0.2, 0.13))
	t._b(st, 3.0, 0.85, 1.0, 3.5, 0.88, 5.2, Color(0.85, 0.85, 0.86))
	t._b(gl, 3.46, 0.95, 1.0, 3.48, 2.35, 5.2, Color(0.22, 0.27, 0.3))                 # ayna: koyu, soğuk (v439: beyaz pano gibi duruyordu)
	for ay in [1.3, 2.6, 3.9]:
		t._b(gl, 3.455, 1.1, float(ay), 3.46, 2.2, float(ay) + 0.35, Color(0.42, 0.48, 0.52))   # ayna parlaması (çapraz şerit yerine açık bant)
	t._b(st, 3.4, 2.35, 1.0, 3.5, 2.45, 5.2, Color(0.2, 0.2, 0.21))
	t._b(gl, 3.38, 2.42, 1.05, 3.42, 2.46, 5.15, Color(1.0, 0.97, 0.9))              # ayna üstü ışık şeridi
	t._blk(3.0, 1.0, 3.5, 5.2)
	# konsol üstü: kolonya şişeleri, makine, UV sterilizatör, tarak kavanozu (barbicide mavisi)
	for kz in KOLTUK_Z:
		var z: float = float(kz)
		for i in range(3):
			var bz: float = z - 0.4 + float(i) * 0.12
			t._b(gl, 3.15, 0.88, bz, 3.22, 1.08 + rng.randf_range(0.0, 0.05), bz + 0.06, Color(0.95, 0.85, 0.45))   # kolonya
		t._b(st, 3.12, 0.88, z + 0.1, 3.3, 0.94, z + 0.25, Color(0.12, 0.12, 0.13))     # tıraş makinesi
		t._b(gl, 3.25, 0.88, z + 0.35, 3.4, 1.06, z + 0.48, Color(0.25, 0.55, 0.75))      # mavi dezenfektan kavanozu
	t._b(st, 3.1, 0.88, 4.95, 3.45, 1.2, 5.15, Color(0.85, 0.85, 0.87))                   # sterilizatör dolabı
	t._b(gl, 3.09, 0.95, 4.98, 3.1, 1.15, 5.12, Color(0.55, 0.35, 0.95))                  # UV ışığı
	# koltuklar (hidrolik ayak, oturak 58 cm, sırtlık + başlık, kolçak, ayaklık); yüz sağ duvardaki aynaya
	for kz in KOLTUK_Z:
		var z2: float = float(kz)
		var x: float = KOLTUK_X
		t._b(st, x - 0.28, 0.0, z2 - 0.28, x + 0.28, 0.06, z2 + 0.28, krom)               # taban
		t._b(st, x - 0.06, 0.06, z2 - 0.06, x + 0.06, 0.42, z2 + 0.06, krom)              # hidrolik kolon
		t._b(st, x - 0.27, 0.42, z2 - 0.27, x + 0.27, 0.58, z2 + 0.27, deri)              # oturak
		t._b(st, x - 0.33, 0.58, z2 - 0.27, x - 0.23, 1.2, z2 + 0.27, deri)              # sırtlık
		t._b(st, x - 0.34, 1.22, z2 - 0.1, x - 0.26, 1.38, z2 + 0.1, deri.darkened(0.2))  # başlık
		for sz in [-1.0, 1.0]:
			var kz2: float = z2 + 0.3 * float(sz)
			t._b(st, x - 0.25, 0.72, kz2 - 0.04, x + 0.2, 0.78, kz2 + 0.04, deri.darkened(0.25))   # kolçak
			t._b(st, x + 0.12, 0.58, kz2 - 0.02, x + 0.16, 0.72, kz2 + 0.02, krom)
		t._b(st, x + 0.3, 0.12, z2 - 0.18, x + 0.48, 0.16, z2 + 0.18, krom)              # ayaklık
		t._blk(x - 0.35, z2 - 0.32, x + 0.5, z2 + 0.32)
	# bekleme kanepesi + sehpa (sol duvar), gazeteler
	var kc: Color = Color(0.85, 0.75, 0.78) if k else Color(0.2, 0.18, 0.17)
	t._b(st, -3.45, 0.0, 1.6, -2.85, 0.42, 3.8, kc.darkened(0.2))
	t._b(st, -3.45, 0.42, 1.6, -2.88, 0.48, 3.8, kc)
	t._b(st, -3.5, 0.42, 1.6, -3.3, 0.95, 3.8, kc)
	t._blk(-3.5, 1.6, -2.85, 3.8)
	t._b(st, -2.5, 0.0, 2.2, -1.9, 0.45, 3.2, Color(0.4, 0.28, 0.18))
	t._b(st, -2.4, 0.45, 2.35, -2.05, 0.47, 2.75, Color(0.88, 0.86, 0.8))               # gazete
	t._b(st, -2.35, 0.47, 2.8, -2.0, 0.49, 3.1, Color(0.75, 0.7, 0.55))                 # dergi
	t._blk(-2.5, 2.2, -1.9, 3.2)
	# arka duvar: televizyon, çay ocağı, lavabo, havlu dolabı
	t._b(st, -2.1, 1.85, 5.42, -0.7, 2.65, 5.5, Color(0.05, 0.05, 0.06))
	t._b(gl, -2.05, 1.9, 5.41, -0.75, 2.6, 5.42, Color(0.35, 0.6, 0.4) if not k else Color(0.75, 0.55, 0.6))
	t._b(st, -3.45, 0.0, 4.75, -2.6, 0.9, 5.45, Color(0.55, 0.42, 0.3))                  # çay ocağı tezgâhı
	t._b(st, -3.3, 0.9, 4.9, -3.05, 1.2, 5.15, krom)                                       # çaydanlık
	t._b(st, -3.25, 1.2, 4.95, -3.1, 1.32, 5.1, Color(0.85, 0.4, 0.15))                   # demlik
	for i2 in range(4):
		t._b(gl, -2.95 + float(i2) * 0.08, 0.9, 5.0, -2.9 + float(i2) * 0.08, 0.98, 5.05, Color(0.75, 0.3, 0.12))   # ince belli bardak
	t._blk(-3.45, 4.75, -2.6, 5.45)
	var lav: Array = [[0.3, 1.3], [1.5, 2.5]] if k else [[1.0, 2.0]]
	for lv in lav:
		var a: float = float(lv[0])
		var b2: float = float(lv[1])
		t._b(st, a, 0.0, 5.0, b2, 0.85, 5.45, Color(0.15, 0.15, 0.16))
		t._b(st, a + 0.15, 0.85, 5.05, b2 - 0.15, 0.95, 5.4, Color(0.95, 0.95, 0.96))
		t._b(st, (a + b2) * 0.5 - 0.02, 0.95, 5.35, (a + b2) * 0.5 + 0.02, 1.2, 5.4, krom)
		if k:
			t._b(st, a + 0.1, 0.42, 4.3, b2 - 0.1, 0.55, 5.0, deri.darkened(0.1))       # yatar yıkama koltuğu
		t._blk(a, 4.3 if k else 5.0, b2, 5.45)
	t._b(st, -0.4, 0.0, 5.05, 0.15, 1.9, 5.5, Color(0.92, 0.92, 0.9) if k else Color(0.4, 0.28, 0.18))   # havlu dolabı
	for hy in [0.4, 0.8, 1.2, 1.6]:
		t._b(st, -0.35, float(hy), 5.02, 0.1, float(hy) + 0.12, 5.06, Color(0.97, 0.97, 0.97))   # katlı havlular
	t._blk(-0.4, 5.0, 0.15, 5.5)
	if k:
		# kask fön koltukları (sol arka) + ürün rafı (kapı solu)
		var z3: float = 4.2
		t._b(st, -3.4, 0.42, z3 - 0.3, -2.8, 0.55, z3 + 0.3, deri)
		t._b(st, -3.5, 0.55, z3 - 0.3, -3.35, 1.1, z3 + 0.3, deri)
		t._b(st, -3.45, 1.0, z3 - 0.05, -3.35, 1.4, z3 + 0.05, krom)
		t._b(st, -3.3, 1.3, z3 - 0.3, -2.8, 1.65, z3 + 0.3, Color(0.88, 0.82, 0.86))   # kask
		t._blk(-3.5, 3.85, -2.75, 4.55)
		t._b(st, -3.45, 0.0, 0.3, -2.95, 1.8, 1.4, Color(0.97, 0.95, 0.95))
		for ry in [0.5, 0.9, 1.3]:
			var zz: float = 0.35
			while zz < 1.35:
				t._b(st, -3.4, float(ry), zz, -3.25, float(ry) + 0.22, zz + 0.08, [Color(0.8, 0.3, 0.5), Color(0.25, 0.25, 0.3), Color(0.9, 0.75, 0.4), Color(0.4, 0.6, 0.8)][rng.randi() % 4])
				zz += 0.12
		t._blk(-3.45, 0.3, -2.95, 1.4)
	else:
		# berber direği (vitrin içinde, kapının sağı): kırmızı-beyaz-mavi şeritler
		var renk: Array = [Color(0.85, 0.1, 0.1), Color(0.97, 0.97, 0.97), Color(0.1, 0.2, 0.65), Color(0.97, 0.97, 0.97)]
		for s in range(10):
			t._b(gl, 2.85, 1.0 + float(s) * 0.09, 0.15, 3.0, 1.09 + float(s) * 0.09, 0.3, renk[s % 4])
		t._b(st, 2.83, 0.93, 0.13, 3.02, 1.0, 0.32, krom)
		t._b(st, 2.83, 1.9, 0.13, 3.02, 1.97, 0.32, krom)
		# duvarda eski futbolcu / saç modeli fotoğrafları
		for fx in [-1.4, -0.6]:
			t._b(st, float(fx) - 0.25, 1.5, 5.44, float(fx) + 0.25, 1.85, 5.46, Color(0.75, 0.68, 0.55))
	# fiyat tarifesi (sol duvar, kanepenin üstü; zabıta denetiminin baktığı yer)
	var tarife: String = "FİYAT TARİFESİ\nFön ......... 300 ₺\nKesim ....... 450 ₺\nKaş ......... 150 ₺" if k else \
		"FİYAT TARİFESİ\nSaç ......... 350 ₺\nSakal ....... 200 ₺\nSaç+Sakal ... 500 ₺\nEnse ........ 100 ₺"
	t._b(st, -3.47, 1.35, 2.3, -3.45, 2.15, 3.1, Color(0.97, 0.96, 0.9))
	t._yazi(tarife, Vector3(-3.44, 1.75, 2.7), PI * 0.5, 14, Color(0.15, 0.15, 0.18))
	t._levha(st, String(t._v.get("n", "BERBER")).to_upper(), 1.2, 2.7, 3.4, 0.4, Color(0.75, 0.45, 0.55) if k else Color(0.12, 0.12, 0.13), Color(1.0, 0.97, 0.9), 32)
	for lz in [1.6, 3.2, 4.6]:
		t._lamba(st, gl, 1.2, float(lz), true, Color(1.0, 0.98, 0.94))
	t._lamba(st, gl, -2.4, 3.0, false, Color(1.0, 0.88, 0.7))


# Oturan kişi (kalça oturakta): dukkan_ici3d _oturt düzeni.
func _oturt(t, ad: String, x: float, y: float, z: float, yaw: float, el: String) -> void:
	if t._npc.size() >= EN_COK:
		return
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return
	var hp: Vector3 = Vector3(x, y, z)
	var b: Basis = Basis(Vector3.UP, yaw)
	(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = el
	t._npc.append({"d": d, "kip": "koltuk", "sd": x * 2.3 + z, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var k: bool = _kadin(t)
	var musteri: Array = ["yaya_teyze_1", "yaya_teyze_2", "yaya_teyze_3", "yaya_genc_3"] if k else \
		["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_genc_1", "yaya_genc_2", "yaya_esnaf_1", "yaya_hoduk_1"]
	var z0: float = float(KOLTUK_Z[0])
	# ilk koltukta müşteri (yüzü aynaya) + üstünde berber önlüğü; usta arkasında
	_oturt(t, String(musteri[rng.randi() % musteri.size()]), KOLTUK_X - 0.05, 0.64, z0, -PI * 0.5, "")
	var onluk: Color = Color(0.95, 0.75, 0.85) if k else Color(0.94, 0.94, 0.96)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	t._b(st, KOLTUK_X - 0.24, 0.6, z0 - 0.3, KOLTUK_X + 0.42, 1.13, z0 + 0.3, onluk)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = t._mat
	t._root.add_child(mi)
	var usta_ad: String = PS.ad("kuafor", "yaya_teyze_2") if k else PS.ad("berber", "yaya_amca_3")
	t._isci(usta_ad, KOLTUK_X - 0.75, z0, -PI * 0.5, "kasa")
	if not t._npc.is_empty():
		_usta = t._npc[t._npc.size() - 1]
	# kalfa: çay ocağında (kuaförde ikinci kuaför yıkama lavabosunda)
	if k:
		t._isci(PS.ad("kuafor", "yaya_teyze_3"), 0.8, 4.0, 0.0, "kasa")
		if rng.randf() < 0.6:
			_oturt(t, String(musteri[rng.randi() % musteri.size()]), -3.05, 0.6, 4.2, -PI * 0.5, "telefon")   # kask fön altında
	else:
		t._isci(PS.ad("berber_kalfa", "yaya_genc_2"), -2.3, 4.6, PI * 0.25, "tepsi")
	# Cumartesi öğleden sonra kanepe dolar
	var h: float = Game.hour()
	var yogun: bool = Game.weekday() == 5 and h >= 12.0
	var n: int = (3 if yogun else rng.randi() % 3)
	var eller: Array = ["gazete", "telefon", "", "gazete"]
	for i in range(n):
		_oturt(t, String(musteri[rng.randi() % musteri.size()]), -3.0, 0.5, 1.95 + float(i) * 0.7, -PI * 0.5, String(eller[i % eller.size()]))


func adim(_t, delta: float, _lp: Vector2) -> void:
	if _usta.is_empty():
		return
	# usta keser (kasa pozu), ara ara müşteriye dönüp anlatır (konuş pozu)
	_usta_t += delta
	if _usta_t > 6.0:
		_usta_t = 0.0
		_usta["kip"] = "konus" if String(_usta["kip"]) == "kasa" else "kasa"


# ---------- etkileşim ----------
func hud(t, lp: Vector2) -> Dictionary:
	var k: bool = _kadin(t)
	if lp.distance_to(BOS_P) < 1.2:
		return {"prompt": "Boş koltuk", "prompt_sub": ("E: fön · kesim · kaş" if k else "E: saç · sakal · ense") + " · fiyat tarifesi denetimi", "prompt_key": "E"}
	if lp.distance_to(KANEPE_P) < 1.1:
		return {"prompt": "Bekleme köşesi", "prompt_sub": "E: sıra bekle · çay iste", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	var m = t._wd.main
	if lp.distance_to(BOS_P) < 1.2:
		var opts: Array = []
		for hz in (HIZMET_K if _kadin(t) else HIZMET_B):
			opts.append({"t": "%s — %d ₺ (%d dk)" % [String(hz[0]), int(hz[1]), int(hz[2])], "cb": _hizmet.bind(int(hz[1]), int(hz[2]), String(hz[3]))})
		var dk: String = "berber_denetim_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			opts.append({"t": "Denetim: fiyat tarifesi asılı mı, jilet tek kullanımlık mı? (zabıta)", "cb": _denetim.bind(t, dk)})
		m.menu.open("%s — Cüzdan: %s ₺" % [String(t._v.get("n", "")), Game.fmt(Game.money)], opts)
		return true
	if lp.distance_to(KANEPE_P) < 1.1:
		var o2: Array = [{"t": "Sıra bekle (gazete, sohbet)", "cb": _bekle.bind(t)}, {"t": "Kalfadan çay iste (bedava)", "cb": _cay}]
		m.menu.open("Bekleme köşesi", o2)
		return true
	return false


func _hizmet(fiyat: int, dk: int, msg: String) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺, yetmiyor. Usta: \"Sonra verirsin\" dedi ama sen yine de kalktın; berbere borç olmaz." % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.advance_minutes(dk)
	Game.energy = mini(100, Game.energy + 5)
	Game.flags["tiras_gun"] = Game.day
	var hk: String = "tiras_amir_%d" % int(Game.day / 7.0)
	var ek: String = ""
	if not Game.flags.has(hk):
		Game.flags[hk] = true
		Game.amir += 1
		ek = " Amirin yarın içtimada bakıp \"Tıraşlı zabıta, düzgün zabıta\" diyecek. (Amir +1)"
	Game.stats_changed.emit()
	Game.toast.emit(msg + " (%d ₺, enerji +5)" % fiyat + ek)


func _bekle(t) -> void:
	Game.advance_minutes(10)
	Game.toast.emit(String(DEDIKODU[t._rng.randi() % DEDIKODU.size()]))


func _cay() -> void:
	var ck: String = "berber_cay_%d" % Game.day
	if Game.flags.has(ck):
		Game.toast.emit("Kalfa: \"Abi bugün üçüncü çay, usta bakıyor.\" Bu seferlik su getirdi.")
		return
	Game.flags[ck] = true
	Game.energy = mini(100, Game.energy + 3)
	Game.advance_minutes(5)
	Game.stats_changed.emit()
	Game.toast.emit("Kalfa ince belli bardakta çay getirdi, iki şeker yanında. Berberde çay parası sorulmaz. (enerji +3)")


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(10)
	var r: float = t._rng.randf()
	if r < 0.5:
		Game.toast.emit("Fiyat tarifesi kapının yanında asılı, jilet her müşteride paketinden çıkıyor, taraklar mavi dezenfektanda. Usta: \"Babamdan beri böyle.\"")
	elif r < 0.8:
		Game.stat("uyari")
		Game.toast.emit("Tarife asılı ama eski: saç 250 yazıyor, kasada 350 isteniyor. Yenisi bugün asılacak; sözlü uyarı. Usta: \"Enflasyona yetişemedik.\"")
	else:
		Game.stat("ceza")
		Game.toast.emit("Fiyat tarifesi yok, ustura jileti \"daha keskin\" diye ikinci müşteride kullanılmış. Hijyen ve fiyat tarifesi tutanağı tuttun.")


func laf() -> Array:
	return LAF_K if _tur == "kuafor" else LAF_B


func sohbet() -> Array:
	return SOHBET_K if _tur == "kuafor" else SOHBET_B


func giris(ad: String) -> String:
	if _tur == "kuafor":
		return "%s'ne girdin. Fön makinelerinin uğultusu bir an kesildi; altı kafa aynı anda aynadan sana döndü." % ad
	return "%s'ne girdin. Kolonya, sıcak havlu ve makine yağı kokusu; televizyonda maç özeti, kanepede gazete elden ele." % ad


func cikis() -> String:
	return "Dışarı çıktın. Arkandan \"Sıhhatler olsun!\" diye seslendiler; tıraş olmadığın halde."


func kapali(t, v: Dictionary) -> bool:
	if Game.weekday() == 0 and String(t.ic_tur_of(v)) == "berber":
		Game.toast.emit("%s kapalı. Camdaki kâğıt: \"Pazartesi kapalıyız.\" Berberin pazartesisi kutsaldır; kimse nedenini bilmez." % String(v.get("n", "")))
		return true
	return false


func kapali_hud(_v: Dictionary) -> String:
	return ""


# v476 E7: sokak cephesinde dönen berber direği (yalnız erkek berberi; kapının sağında, duvara kollu).
# KAPATMA: DIREK = false.
const DIREK: bool = true
const SH_DIREK: Shader = preload("res://world3d/ic_sablon/berber_direk.gdshader")


func dis(t, st: SurfaceTool, _gl: SurfaceTool, v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if not ENABLED or not DIREK or String(t.ic_tur_of(v)) != "berber":
		return []
	var c: Vector2 = a + f * 2.65 + r * 1.5
	var y0: float = float(t.zemin_y(c.x, c.y))
	var krom: Color = Color(0.78, 0.8, 0.82)
	var dy: float = y0 + 2.2                                   # direk merkezi (alt ucu ~1.8 m)
	var w0: Vector2 = c + f * 0.12
	var w1: Vector2 = c + f * 0.32
	t._b(st, minf(w0.x, w1.x) - 0.03, dy - 0.03, minf(w0.y, w1.y) - 0.03, maxf(w0.x, w1.x) + 0.03, dy + 0.03, maxf(w0.y, w1.y) + 0.03, krom)   # duvar kolu
	for yy in [dy - 0.42, dy + 0.38]:
		t._b(st, c.x - 0.12, float(yy), c.y - 0.12, c.x + 0.12, float(yy) + 0.06, c.y + 0.12, krom)              # alt/üst başlık
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.09
	cm.bottom_radius = 0.09
	cm.height = 0.74
	cm.radial_segments = 16
	cm.rings = 1
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = SH_DIREK
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = sm
	mi.position = Vector3(c.x, dy - 0.01, c.y)
	mi.visibility_range_end = 80.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._dis_root.add_child(mi)
	return []
