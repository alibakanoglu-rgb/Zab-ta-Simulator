extends RefCounted
# v225 D9: Hamam (ic_temel3d.gd tür modülü). Tarif: docs/detay-gecesi.md §1 (D9 hamam), YAPILACAKLAR "D11+".
#  * 12 x 13 m iki bölüm: önde CAMEKÂN (soyunmalık) — ortada mermer şadırvan, solda minderli seki (sedir) ve ipte çizgili
#    peştemaller, sağda numaralı ahşap soyunma kabinleri, kapı yanında nalın rafı, sağ önde kasa + semaver + iki fiyat panosu
#    (biri Türkçe, biri "PRICE LIST" — turist fiyatı). Arkada kemerli kapıdan SICAKLIK — sekizgen göbek taşı, duvar diplerinde
#    pirinç musluklu mermer kurnalar, tavanda yıldız yıldız fil gözü ışıkları, buhar.
#  * Mahremiyet: içeride yalnız erkekler saati (07-15) oynanır; 15-22 kadınlar saati, kapıdan girilmez (natır abla karşılar).
#    Sıcaklıkta müşteri modeli yok (peştemal modeli gelene kadar), yalnız tellak; müşteriler sekide çay içer.
#  * E: kasada hamam / kese-köpük / çay / zabıta denetimi (iki fiyat listesi esprisi) / sohbet; göbek taşına uzan
#    (enerji, günde bir, bilet gerekir); kurnadan tasla su dök.
#  * Sokakta kapının üstünde kubbe motifli "HAMAM" levhası ve yanında saat tabelası (erkekler / kadınlar).
# KAPATMA: ENABLED = false (ya da ic_temel3d.gd TURLER'den "hamam" satırını sil).

const ENABLED: bool = true
const EN_COK: int = 9
# v332 D11+ hamam kalanları: REHBER_ON → hafta içi 10.00-14.30 bazen rehberli turist grubu soğuklukta (rehber anlatır,
#  turistler kubbeyi/göbek taşını fotoğraflar; laf havuzuna tur lafları). GELIN_ON → Perşembe kadınlar saatinde kapıda
#  gelin hamamı: içeriden darbuka + zılgıt, kapı önünde kına tepsili teyze, saat tabelasında "Bugün gelin hamamı" notu.
const REHBER_ON: bool = true
const GELIN_ON: bool = true
const TUR_LAF: Array = ["Rehber: \"And this is the göbek taşı, the belly stone. You lie here, you sweat, you become... how to say... new.\" Turistler göbek taşına aynı anda yattı.",
	"Rehber kubbeyi gösterdi: \"Fil gözü — elephant eye. No, no elephant.\" Bir turist yine de tavanda fil aradı.",
	"Turist pirinç tası havaya kaldırıp fotoğrafını çekti; hamamcı uzaktan: \"O satılık değil abla, tas o tas!\"",
	"Rehber, kese ücretini anlatırken turistlerden biri \"Is it... with soap?\" diye sordu. Tellak köpük torbasını şişirip cevap verdi.",
	"Turist grubu peştemalleri tunik gibi giydi; hamamcı düzeltmedi: \"Turist bu, ne giyse yakışır.\""]
const GELIN_KAPI: Array = ["Perşembe, kadınlar saati: içeriden darbuka, zılgıt ve \"Yüksek yüksek tepelere\" yükseliyor. Kapıdaki teyze kına tepsisini kucaklamış: \"Gelin hamamı oğlum, erkek giremez. Ama lokum al, uğurdur.\" Bir lokum aldın.",
	"Kapının önünde ayakkabılar dizi dizi; içeriden kahkaha, zılgıt, bir de \"Gelinin kesesi kimde?!\" Natır abla başını uzattı: \"Bugün gelin hamamı, yarın sabah gel zabıta bey.\""]

const KASA_P: Vector2 = Vector2(3.6, 1.15)
const GOBEK_P: Vector2 = Vector2(0.0, 10.2)
const KURNA: Array = [Vector2(-3.4, 12.5), Vector2(3.4, 12.5), Vector2(-5.2, 8.6), Vector2(-5.2, 11.2), Vector2(5.2, 8.6), Vector2(5.2, 11.2)]
const MERMER: Color = Color(0.9, 0.89, 0.86)
const MERMER2: Color = Color(0.82, 0.81, 0.79)
const PIRINC: Color = Color(0.85, 0.66, 0.28)
const FIY_HAMAM: int = 350
const FIY_KESE: int = 650
const FIY_CAY: int = 30
const LAF: Array = ["Sekideki amca peştemaline sarınmış, çayını üflüyor: \"Hamamdan sonra çay, çaydan sonra uyku; devlet işi gibi, sırası bozulmaz.\"",
	"Turist telefonuyla şadırvanı çekiyor; amca kadraja girmemek için yüzünü peştemalle kapattı.",
	"Sıcaklıktan bir ses: \"Tellak abi, yavaş! Derimi değil, kiri al!\"",
	"Hamamcı kasada nalınları sayıyor: \"Bir çift yine eksik. Her ay bir nalın evine gidiyor, hep sol ayak.\"",
	"Kabinin kapısı gıcırdadı; içeriden saç kurutma makinesi değil, transistörlü radyo sesi geliyor."]
const SOHBET: Array = ["\"Bu hamam üç yüz yıllık. Kazanı ben değiştirdim, kubbeye kimse dokunmadı; kubbe bizden akıllı.\"",
	"\"Eskiden gelin hamamı yapılırdı, kadınlar saatinde türkü söylenirdi. Şimdi de söyleniyor; hoparlörden, telefonla.\"",
	"\"Zabıta bey, siz de bir kese atının. Üniformanın altında haftanın bütün denetimi birikmiştir.\"",
	"\"Turistler 'Turkish bath' diye gelir, 'Turkish tea' ile çıkar. Ben ikisini de severim.\""]
const KESE: Array = ["Tellak keseyi ilk sürdüğünde kollarından çıkan kirle ikinci bir zabıta yapılırdı. Köpük torbası havada şişti, üstüne bulut gibi indi. Çıktığında bir kilo hafifledin, iki kilo da utandın.",
	"Göbek taşında yüzüstü yattın; tellak sırtını öyle bir ovdu ki geçen haftaki pazar denetimi omzundan sökülüp gitti. Köpükten sonra kurnadan soğuk su: dünyaya yeniden geldin.",
	"Tellak: \"Abi bu kese değil, arkeolojik kazı.\" Bir saat sonra camekânda peştemale sarılmış, çay bekliyorsun; dünya yavaşladı."]
const UZAN: Array = ["Sıcak göbek taşına sırtüstü uzandın. Tavandaki fil gözlerinden süzülen ışık buharda dans ediyor; kubbe uğulduyor. Bir an zabıta olduğunu unuttun.",
	"Mermer sıcak, buhar ağır. Yan kurnada bir amca kendi kendine türkü söylüyor; kubbe ses yapıyor, amca kendini Zeki Müren sanıyor.",
	"Göbek taşında yirmi dakika. Telsiz camekânda, telefon kabinde; ilk kez kimse sana ulaşamıyor."]
const KURNA_LAF: Array = ["Pirinç tasla kurnadan ılık su döktün; su mermerde şırıl şırıl kayıp gitti.",
	"Musluğu açtın, kurna doldu. Yandaki amca: \"Kurnayı taşırma evladım, komşu kurnaya ayıp olur.\"",
	"Soğuk musluğu açtın; tas başından aşağı. Sesin kubbede üç kez yankılandı."]
const KADIN: Array = ["Kadınlar saati (15.00-22.00). Kapıda natır abla: \"Erkekler sabah yedide gelsin, oğlum. Kese bekler, kubbe bekler.\"",
	"Kadınlar saati. İçeriden def ve türkü sesi geliyor; birinin kınası var galiba. Natır abla kapıyı nazikçe kapattı: \"Yarın sabah.\""]


static func acik_ozel(_v: Dictionary) -> bool:
	return false


var _bilet: String = ""


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var ahsap: Color = Color(0.36, 0.22, 0.12)
	var kirec: Color = Color(0.93, 0.9, 0.82)
	t._oda(st, gl, wn, -6.0, 6.0, 13.0, 4.4, MERMER, MERMER2, kirec, Color(0.55, 0.62, 0.6), 1.0, Color(0.95, 0.93, 0.88), 0.75)
	_bilet = "hamam_bilet_%d_%d" % [int(t._v.get("id", 0)), Game.day]
	# --- CAMEKÂN ---
	# şadırvan (sekizgen mermer havuz + pirinç lüle)
	t._prizma(st, 0.0, 3.6, 0.0, 0.55, 0.95, 0.95, MERMER2, 8)
	t._prizma(st, 0.0, 3.6, 0.5, 0.56, 0.82, 0.82, Color(0.35, 0.6, 0.66), 8)
	t._prizma(st, 0.0, 3.6, 0.5, 1.15, 0.09, 0.05, PIRINC, 6)
	t._prizma(st, 0.0, 3.6, 1.1, 1.18, 0.28, 0.2, MERMER, 8)
	t._blk(-1.0, 2.6, 1.0, 4.6)
	# sol: seki (minderli sedir) + ipte peştemaller
	t._b(st, -6.0, 0.0, 0.8, -4.75, 0.42, 6.4, ahsap)
	var minder: Array = [Color(0.62, 0.12, 0.14), Color(0.16, 0.3, 0.55), Color(0.55, 0.38, 0.12)]
	for i in range(4):
		var z0: float = 0.85 + float(i) * 1.38
		t._b(st, -5.95, 0.42, z0, -4.8, 0.48, z0 + 1.3, minder[i % minder.size()])
		t._b(st, -5.98, 0.48, z0 + 0.05, -5.8, 0.95, z0 + 1.25, (minder[i % minder.size()] as Color).darkened(0.2))   # sırt yastığı
	t._blk(-6.0, 0.8, -4.75, 6.4)
	t._b(st, -5.93, 2.48, 0.8, -5.88, 2.52, 6.4, Color(0.75, 0.7, 0.6))                     # ip
	var pes: Array = [[Color(0.75, 0.1, 0.12), Color(0.96, 0.95, 0.92)], [Color(0.12, 0.3, 0.6), Color(0.95, 0.95, 0.95)], [Color(0.45, 0.2, 0.45), Color(0.92, 0.88, 0.8)]]
	for i in range(8):
		var z: float = 1.0 + float(i) * 0.65
		var cs: Array = pes[i % pes.size()]
		t._b(st, -5.92, 1.6, z, -5.86, 2.5, z + 0.48, cs[0])
		for k in range(3):
			var yy: float = 1.72 + float(k) * 0.26
			t._b(st, -5.865, yy, z, -5.855, yy + 0.07, z + 0.48, cs[1])
	# sağ: numaralı soyunma kabinleri
	t._b(st, 4.75, 0.0, 2.6, 6.0, 2.5, 6.6, ahsap)
	for i in range(4):
		var z0: float = 2.7 + float(i) * 0.98
		t._b(st, 4.72, 0.1, z0, 4.75, 2.2, z0 + 0.86, ahsap.darkened(0.25))
		t._b(gl, 4.71, 1.05, z0 + 0.72, 4.72, 1.12, z0 + 0.78, PIRINC)                          # kapı kolu
		t._yazi(str(i + 1), Vector3(4.7, 1.9, z0 + 0.43), -PI * 0.5, 40, Color(0.95, 0.88, 0.7))
	t._blk(4.75, 2.6, 6.0, 6.6)
	# kapı yanında nalın rafı
	t._b(st, -3.4, 0.0, 0.15, -1.3, 0.5, 0.5, ahsap)
	for i in range(6):
		var x: float = -3.3 + float(i) * 0.33
		t._b(st, x, 0.5, 0.2, x + 0.11, 0.56, 0.45, Color(0.22, 0.13, 0.07))
		t._b(st, x + 0.14, 0.5, 0.2, x + 0.25, 0.56, 0.45, Color(0.22, 0.13, 0.07))
	t._blk(-3.4, 0.15, -1.3, 0.5)
	# sağ ön: kasa tezgâhı, semaver, kasa defteri
	t._b(st, 2.5, 0.0, 1.55, 4.7, 1.0, 2.15, ahsap)
	t._b(st, 2.48, 1.0, 1.53, 4.72, 1.04, 2.17, MERMER)
	t._prizma(st, 4.3, 1.85, 1.04, 1.5, 0.13, 0.11, PIRINC, 8)
	t._b(gl, 4.28, 1.5, 1.83, 4.32, 1.56, 1.87, Color(1.0, 0.5, 0.2))
	t._b(st, 2.9, 1.04, 1.7, 3.3, 1.07, 1.95, Color(0.15, 0.25, 0.45))
	t._blk(2.5, 1.55, 4.7, 2.15)
	# sağ duvarda iki fiyat panosu (yerli / turist)
	t._b(st, 5.95, 1.45, 0.35, 6.0, 2.75, 1.4, Color(0.12, 0.25, 0.18))
	t._yazi("FİYAT LİSTESİ\nHamam ......... %d ₺\nKese-köpük .... %d ₺\nÇay ............ %d ₺\nNalın kaybı .. 150 ₺" % [FIY_HAMAM, FIY_KESE, FIY_CAY], Vector3(5.93, 2.1, 0.88), -PI * 0.5, 15, Color(0.95, 0.95, 0.88))
	t._b(st, 5.95, 1.45, 1.55, 6.0, 2.75, 2.45, Color(0.1, 0.15, 0.35))
	t._yazi("PRICE LIST\nHAMMAM ...... €40\nFULL SERVICE . €75\nTEA .......... €4\nWELCOME!", Vector3(5.93, 2.1, 2.0), -PI * 0.5, 15, Color(1.0, 0.85, 0.3))
	t._yazi("KUBBEYE TAŞ ATMAYINIZ, NALINI İADE EDİNİZ\nHAMAMDA ŞARKI SERBEST, BAĞIRMAK YASAK", Vector3(-5.95, 3.4, 3.6), PI * 0.5, 16, Color(0.3, 0.2, 0.12))
	# --- ara duvar + kemerli kapı ---
	t._b(st, -6.0, 0.0, 6.85, -0.8, 4.4, 7.15, kirec)
	t._b(st, 0.8, 0.0, 6.85, 6.0, 4.4, 7.15, kirec)
	t._b(st, -0.8, 2.35, 6.85, 0.8, 4.4, 7.15, kirec)
	t._b(st, -0.95, 0.0, 6.8, -0.8, 2.5, 7.2, MERMER2)
	t._b(st, 0.8, 0.0, 6.8, 0.95, 2.5, 7.2, MERMER2)
	t._b(st, -0.95, 2.35, 6.8, 0.95, 2.55, 7.2, MERMER2)
	t._yazi("SICAKLIK", Vector3(0.0, 2.8, 6.83), PI, 22, Color(0.45, 0.3, 0.15))
	t._blk(-6.0, 6.85, -0.8, 7.15)
	t._blk(0.8, 6.85, 6.0, 7.15)
	# --- SICAKLIK ---
	t._b(st, -6.0, 0.0, 7.15, 6.0, 0.01, 13.0, Color(0.86, 0.85, 0.83))
	t._b(st, -5.98, 0.0, 7.15, -5.95, 1.6, 13.0, MERMER)
	t._b(st, 5.95, 0.0, 7.15, 5.98, 1.6, 13.0, MERMER)
	t._b(st, -6.0, 0.0, 12.95, 6.0, 1.6, 12.98, MERMER)
	# göbek taşı
	t._prizma(st, GOBEK_P.x, GOBEK_P.y, 0.0, 0.48, 1.8, 1.8, MERMER, 8)
	t._prizma(st, GOBEK_P.x, GOBEK_P.y, 0.44, 0.52, 1.86, 1.86, MERMER2, 8)
	t._blk(-1.65, 8.55, 1.65, 11.85)
	# kurnalar
	for kp in KURNA:
		var k: Vector2 = kp
		var yan: bool = absf(k.x) > 5.0
		var hx: float = 0.22 if yan else 0.36
		var hz: float = 0.36 if yan else 0.22
		t._b(st, k.x - hx, 0.0, k.y - hz, k.x + hx, 0.72, k.y + hz, MERMER2)
		t._b(st, k.x - hx + 0.05, 0.66, k.y - hz + 0.05, k.x + hx - 0.05, 0.73, k.y + hz - 0.05, Color(0.42, 0.62, 0.66))
		var dv: Vector2 = Vector2(signf(k.x), 0.0) if yan else Vector2(0.0, 1.0)
		var m: Vector2 = k + dv * 0.3
		t._b(gl, m.x - 0.05, 0.95, m.y - 0.05, m.x + 0.05, 1.05, m.y + 0.05, PIRINC)          # pirinç musluk
		t._blk(k.x - hx, k.y - hz, k.x + hx, k.y + hz)
	# pirinç taslar kurna kenarında
	t._prizma(st, -3.0, 12.35, 0.73, 0.8, 0.1, 0.12, PIRINC, 8)
	t._prizma(st, 3.8, 12.35, 0.73, 0.8, 0.1, 0.12, PIRINC, 8)
	# tavanda fil gözleri (iki halka, yıldız gibi gün ışığı)
	for halka in [[1.1, 6], [2.4, 12], [3.7, 16]]:
		var rr: float = float(halka[0])
		var n: int = int(halka[1])
		for i in range(n):
			var a: float = TAU * float(i) / float(n) + rr
			var p: Vector2 = GOBEK_P + Vector2(cos(a), sin(a)) * rr
			if p.y < 7.4 or p.y > 12.8:
				continue
			t._b(gl, p.x - 0.09, 4.37, p.y - 0.09, p.x + 0.09, 4.4, p.y + 0.09, Color(0.85, 0.95, 1.0))
	# ışık
	t._lamba(st, gl, -3.0, 2.2, false, Color(1.0, 0.86, 0.62))
	t._lamba(st, gl, 3.0, 4.8, false, Color(1.0, 0.86, 0.62))
	t._lamba(st, gl, 0.0, 10.2, false, Color(1.0, 0.9, 0.72))
	_buhar(t)


# Sıcaklıkta yavaşça yükselen buhar (yarı saydam kartlar).
func _buhar(t) -> void:
	var p: CPUParticles3D = CPUParticles3D.new()
	p.amount = 36
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(5.0, 0.4, 2.6)
	p.position = Vector3(0.0, 0.6, 10.1)
	p.direction = Vector3(0.0, 1.0, 0.0)
	p.spread = 25.0
	p.gravity = Vector3(0.0, 0.12, 0.0)
	p.initial_velocity_min = 0.08
	p.initial_velocity_max = 0.22
	p.scale_amount_min = 1.2
	p.scale_amount_max = 2.4
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(1.6, 1.6)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(1.0, 0.98, 0.95, 0.07)
	m.no_depth_test = false
	m.disable_receive_shadows = true
	q.material = m
	p.mesh = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._root.add_child(p)


func _oturt(t, ad: String, x: float, z: float, yaw: float, el: String) -> void:
	if t._npc.size() >= EN_COK:
		return
	var d: Dictionary = t._model(ad)
	if d.is_empty():
		return
	var hp: Vector3 = Vector3(x, 0.53, z)
	var b: Basis = Basis(Vector3.UP, yaw)
	(d["n"] as Node3D).transform = Transform3D(b, hp - b * Vector3(d["hips0"]))
	d["el"] = el
	t._npc.append({"d": d, "kip": "koltuk", "sd": x * 2.3 + z, "n": d["n"], "p": Vector2(hp.x, hp.z)})


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	t._isci("yaya_esnaf_3", 3.6, 2.75, 0.0, "kasa")                                         # hamamcı
	t._isci("yaya_esnaf_1", 2.6, 9.0, PI * 0.65, "dur")                                    # tellak (göbek taşı başında)
	var yer: Array = [1.5, 2.9, 4.3, 5.6]
	var adlar: Array = ["yaya_amca_1", "yaya_amca_2", "yaya_amca_3", "yaya_turist_1", "yaya_turist_2"]
	var eller: Array = ["cay", "gazete", "cay", "telefon", "uyu"]
	for i in range(yer.size()):
		if rng.randf() < 0.62:
			var k: int = rng.randi() % adlar.size()
			_oturt(t, String(adlar[k]), -5.3, float(yer[i]), -PI * 0.5, String(eller[k]))
	if Game.weekday() >= 5 and rng.randf() < 0.6:
		t._isci("yaya_genc_2", -1.0, 1.9, PI, "konus")                                      # hafta sonu kapıda sıra
	if rng.randf() < 0.4:
		t._isci("yaya_turist_1", 2.0, 1.0, -PI * 0.4, "tel")                                   # fiyat panosunu çeken turist
	_tur = false
	var h: float = Game.hour()
	if REHBER_ON and Game.weekday() < 5 and h >= 10.0 and h < 14.5 and rng.randf() < 0.45:
		_tur = true
		t._isci("yaya_genc_1", -1.3, 7.7, PI * 0.5, "konus")                                  # rehber (sıcaklık girişinin solu)
		var tp: Array = [Vector2(-2.4, 7.8), Vector2(-3.2, 8.5), Vector2(-2.5, 9.3), Vector2(-3.6, 9.6), Vector2(-1.9, 8.7), Vector2(-3.9, 7.7)]
		var tm: Array = ["yaya_turist_1", "yaya_turist_2", "yaya_turist_1", "yaya_turist_2", "yaya_turist_2", "yaya_turist_1"]
		for i in range(4 + rng.randi() % 3):
			var q: Vector2 = tp[i]
			t._isci(String(tm[i]), q.x, q.y, 0.0, "tel" if i % 2 == 0 else "dur")


func adim(_t, _delta: float, _lp: Vector2) -> void:
	pass


# ---------- etkileşim ----------
func _kurna_yakin(lp: Vector2) -> bool:
	for kp in KURNA:
		if lp.distance_to(kp as Vector2) < 1.0:
			return true
	return false


func hud(_t, lp: Vector2) -> Dictionary:
	if lp.distance_to(KASA_P) < 1.3:
		return {"prompt": "Hamamcı (kasa)", "prompt_sub": "E: hamam · kese-köpük · çay · denetim · sohbet", "prompt_key": "E"}
	if lp.distance_to(GOBEK_P) < 2.7:
		return {"prompt": "Göbek taşı", "prompt_sub": "E: sıcak mermere uzan", "prompt_key": "E"}
	if _kurna_yakin(lp):
		return {"prompt": "Kurna", "prompt_sub": "E: tasla su dök", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	if lp.distance_to(KASA_P) < 1.3:
		var ops: Array = [
			{"t": "Hamam (peştemal + nalın) — %d ₺" % FIY_HAMAM, "cb": _hamam.bind(t, FIY_HAMAM, 0)},
			{"t": "Kese + köpük (tellakla) — %d ₺" % FIY_KESE, "cb": _hamam.bind(t, FIY_KESE, 1)},
			{"t": "Camekânda çay — %d ₺" % FIY_CAY, "cb": _cay}]
		var dk: String = "hamam_den_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			ops.append({"t": "Denetim: hijyen, su sıcaklığı, fiyat listesi (zabıta)", "cb": _denetim.bind(t, dk)})
		ops.append({"t": "Sohbet", "cb": _sohbet.bind(t)})
		t._wd.main.menu.open("%s — Cüzdan: %s ₺" % [String(t._v.get("n", "Hamam")), Game.fmt(Game.money)], ops)
		return true
	if lp.distance_to(GOBEK_P) < 2.7:
		_uzan(t)
		return true
	if _kurna_yakin(lp):
		Game.advance_minutes(2)
		Game.toast.emit(String(KURNA_LAF[t._rng.randi() % KURNA_LAF.size()]))
		return true
	return false


func _hamam(t, fiyat: int, kese: int) -> void:
	if Game.money < fiyat:
		Game.toast.emit("Cüzdan %s ₺. Hamamcı: \"Kurnadan bir tas su bedava; gerisi kese parasıyla.\"" % Game.fmt(Game.money))
		return
	Game.money -= fiyat
	Game.stat("harcama", fiyat)
	Game.flags[_bilet] = true
	if kese == 1:
		Game.advance_minutes(60)
		Game.energy = mini(100, Game.energy + 35)
		Game.flags["hamam_temiz"] = Game.day
		Game.toast.emit("%s (−%d ₺, enerji +35)" % [String(KESE[t._rng.randi() % KESE.size()]), fiyat])
	else:
		Game.advance_minutes(10)
		Game.energy = mini(100, Game.energy + 10)
		Game.toast.emit("Hamamcı kırmızı çizgili bir peştemal ve bir çift nalın uzattı, kabin anahtarını avucuna bıraktı: \"Üç numara. Anahtarı kaybedersen kabin seninle evlenir.\" Sıcaklığa geç, göbek taşı seni bekliyor. (−%d ₺, enerji +10)" % fiyat)
	Game.stats_changed.emit()


func _uzan(t) -> void:
	if not Game.flags.has(_bilet):
		Game.toast.emit("Tellak: \"Abi önce kasa, sonra taş. Üniformayla göbek taşına yatan ilk zabıta sen olma.\"")
		return
	var uk: String = _bilet + "_uzan"
	if Game.flags.has(uk):
		Game.advance_minutes(5)
		Game.toast.emit("Bir daha uzandın ama vücut \"yeter\" dedi; parmak uçların kuru üzüm gibi buruştu. Camekâna geçip çay iç.")
		return
	Game.flags[uk] = true
	Game.advance_minutes(20)
	Game.energy = mini(100, Game.energy + 15)
	Game.stats_changed.emit()
	Game.toast.emit("%s (enerji +15)" % String(UZAN[t._rng.randi() % UZAN.size()]))


func _cay() -> void:
	if Game.money < FIY_CAY:
		Game.toast.emit("Çaya bile yetmiyor. Hamamcı yine de ince belli bardağı uzattı: \"Hamamın çayı hesaba yazılmaz.\" Yazdı.")
		return
	Game.money -= FIY_CAY
	Game.stat("harcama", FIY_CAY)
	Game.advance_minutes(8)
	Game.energy = mini(100, Game.energy + 3)
	Game.stats_changed.emit()
	Game.toast.emit("Sekiye ilişip tavşan kanı çayı yudumladın. Şadırvan şırıldıyor, yandaki amca horluyor; dünyanın en huzurlu bürokrasisi. (−%d ₺)" % FIY_CAY)


func _sohbet(t) -> void:
	Game.advance_minutes(4)
	Game.toast.emit(String(SOHBET[t._rng.randi() % SOHBET.size()]))


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(15)
	if t._rng.randf() < 0.5:
		Game.toast.emit("Kazan sıcaklığı kayıtlı, peştemal yıkama defteri günlük imzalı, kurnalarda kireç yok, kubbedeki fil gözleri temiz. Hamamcı: \"Burası tarihî eser, beyim; tarihe ayıp olmasın diye her sabah siliyoruz.\"")
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit("İki fiyat listesi var: Türkçesi %d ₺, İngilizcesi €40. Hamamcı: \"O avro değil beyim, 'e' harfi... eski usul.\" Tek liste, iki dilde, aynı fiyat yazıldı. Sözlü uyarı. (Amir +1)" % FIY_HAMAM)


var _tur: bool = false


func laf() -> Array:
	if _tur:
		return LAF + TUR_LAF + TUR_LAF
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	return "%s. Kapıdan girer girmez ılık, sabun kokulu hava yüzüne çarptı; şadırvan şırıldıyor, kubbe her sesi iki kez söylüyor." % ad


func cikis() -> String:
	return "Hamamdan çıktın; sokağın havası serin, sen pembe ve tertemizsin. Şehrin tozu yarın yine bulur."


func kapali(t, v: Dictionary) -> bool:
	Game.advance_minutes(1)
	var h: float = Game.hour()
	if h >= 15.0 and h < 22.0:
		if GELIN_ON and Game.weekday() == 3:
			Game.toast.emit(String(GELIN_KAPI[t._rng.randi() % GELIN_KAPI.size()]))
			return true
		Game.toast.emit(String(KADIN[t._rng.randi() % KADIN.size()]))
		return true
	Game.toast.emit("%s kapalı. Kapıdaki tabela: \"ERKEKLER 07.00-15.00 · KADINLAR 15.00-22.00\". Altına tebeşirle: \"Kazan arızalıysa Cuma sabahı gelmeyin, hamamcı camide.\"" % String(v.get("n", "Hamam")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	var h: float = Game.hour()
	if h >= 15.0 and h < 22.0:
		if GELIN_ON and Game.weekday() == 3:
			return " · Bugün gelin hamamı (darbuka sesi) · E: kapıya bak"
		return " · Kadınlar saati · E: kapıya bak"
	return " · E: saat tabelasını oku"


# ---------- sokak: kapı üstünde kubbe motifli "HAMAM" levhası + saat tabelası ----------
func dis(t, st: SurfaceTool, gl: SurfaceTool, _v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if not ENABLED:
		return []
	var c: Vector2 = a + f * 2.95
	var y0: float = float(t.zemin_y(c.x, c.y))
	# levha tahtası (cepheye yaslı, r boyunca 3 m)
	var p0: Vector2 = c - r * 1.5
	var p1: Vector2 = c + r * 1.5 - f * 0.08
	t._b(st, minf(p0.x, p1.x), y0 + 2.75, minf(p0.y, p1.y), maxf(p0.x, p1.x), y0 + 3.4, maxf(p0.y, p1.y), Color(0.16, 0.24, 0.3))
	var q0: Vector2 = c - r * 1.55
	var q1: Vector2 = c + r * 1.55 - f * 0.1
	t._b(gl, minf(q0.x, q1.x), y0 + 2.72, minf(q0.y, q1.y), maxf(q0.x, q1.x), y0 + 2.76, maxf(q0.y, q1.y), PIRINC)
	# küçük kubbe + alem (levhanın üstünde)
	var k: Vector2 = c - f * 0.2
	t._prizma(st, k.x, k.y, y0 + 3.4, y0 + 3.55, 0.45, 0.4, Color(0.75, 0.74, 0.72), 8)
	t._kure(st, Vector3(k.x, y0 + 3.55, k.y), Vector3(0.4, 0.3, 0.4), Color(0.6, 0.62, 0.64), 4, 8, true)
	t._prizma(st, k.x, k.y, y0 + 3.82, y0 + 4.05, 0.03, 0.02, PIRINC, 4)
	var yaw: float = atan2(-f.x, -f.y)                # levha yüzü sokağa (−f)
	var lb: Label3D = Label3D.new()
	lb.text = "HAMAM"
	lb.font = preload("res://fonts/Inter-Bold.otf")
	lb.font_size = 72
	lb.pixel_size = 0.005
	lb.outline_size = 0
	lb.shaded = false
	lb.modulate = Color(0.98, 0.9, 0.7)
	var lc: Vector2 = c - f * 0.1
	lb.position = Vector3(lc.x, y0 + 3.08, lc.y)
	lb.rotation.y = yaw
	lb.double_sided = false
	lb.visibility_range_end = 80.0
	t._dis_root.add_child(lb)
	# kapının sağında saat tabelası
	var s: Vector2 = c + r * 1.25
	var s0: Vector2 = s - r * 0.35
	var s1: Vector2 = s + r * 0.35 - f * 0.04
	t._b(st, minf(s0.x, s1.x), y0 + 1.3, minf(s0.y, s1.y), maxf(s0.x, s1.x), y0 + 1.9, maxf(s0.y, s1.y), Color(0.93, 0.9, 0.82))
	var lb2: Label3D = Label3D.new()
	lb2.text = "ERKEKLER\n07.00-15.00\nKADINLAR\n15.00-22.00"
	lb2.font = preload("res://fonts/Inter-Bold.otf")
	lb2.font_size = 18
	lb2.pixel_size = 0.004
	lb2.outline_size = 0
	lb2.shaded = false
	lb2.modulate = Color(0.25, 0.15, 0.08)
	var sc: Vector2 = s - f * 0.06
	lb2.position = Vector3(sc.x, y0 + 1.6, sc.y)
	lb2.rotation.y = yaw
	lb2.double_sided = false
	lb2.visibility_range_end = 30.0
	t._dis_root.add_child(lb2)
	return []
