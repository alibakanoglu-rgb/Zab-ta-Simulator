extends RefCounted
# v233 D11: Kapalı halı saha (ic_temel3d.gd tür modülü). Tarif: docs/detay-gecesi.md "D11 Halı saha".
#  * 18 x 26 m çadır salon: girişte 4 m'lik lobi (kasa + çay ocağı + soyunma odası kapısı + bekleyen yedekler), tel çit
#    (solda kapı), arkasında 17 x 21 m yeşil şeritli sentetik çim, beyaz çizgiler (orta saha, orta yuvarlak, ceza
#    sahaları, penaltı noktaları), iki kale (direk + file), tavanda projektörler, arka duvarda skor tabelası.
#  * Canlı maç: 10 oyuncu (iki kaleci), top fiziği (sürtünme, duvardan sekme), her takımdan topa en yakın olan koşar,
#    diğerleri dizilişte kayar; pas, şut, GOL! (balon + skor tabelası). Gündüz hafta içi 6 kişilik "işten kaçanlar" maçı,
#    akşam 10 kişi, gece yarısına doğru "son maç".
#  * "Abi bir kişi eksik!" (lobide çitin yanında bekleyen genç, %60): E → maç berabere bitti, penaltılara kaldı:
#    nişan çubuğu sağa sola gider, E ile vur; kaleci rastgele yöne atlar; 5'er atış (rakip %70). Enerji −12, 30 dk.
#  * Kasa: çay (maç sonu çay bizden), denetim (gece 23.00 sonrası gürültü şikâyeti / ruhsat, yangın çıkışı), sohbet.
#    Çitte E: maçı izle (yorumcu ağzından spiker esprisi).
#  * Sokakta kapı üstünde yeşil zemin beyaz yazı "KAPALI HALI SAHA · DUŞ · KAFE" tabelası.
# KAPATMA: ENABLED = false (ya da ic_temel3d.gd TURLER'den "halisaha" satırını sil).

const ENABLED: bool = true
const KASA_P: Vector2 = Vector2(6.5, 0.9)
const EKSIK_P: Vector2 = Vector2(-7.4, 3.2)
const IZLE_P: Vector2 = Vector2(2.5, 3.5)
const X_SAHA: float = 8.3
const Z0: float = 4.6                         # yakın kale çizgisi
const Z1: float = 25.4                        # uzak kale çizgisi
const KALE_YARI: float = 1.5
const ATIS: int = 5
const LAF: Array = ["\"Pas ver! PAS! ...Tamam, sen at o zaman.\"", "\"Ofsayt!\" — \"Halı sahada ofsayt mı olur abi?\"",
	"\"Son gol kazanır!\" (Skor 9-3.)", "\"Hakem yok, vicdan var!\" Vicdan da faul diyor.",
	"Kaleci: \"Topu bana atmayın, ben kaleciyim!\"", "\"Abi bu maçtan sonra halısaha bırakıyorum.\" (Dördüncü kez.)"]
const SOHBET: Array = ["Saha sahibi: \"Akşam 9 ile 11 arası üç ay sonrasına kadar dolu. Herkes 'bir maç yapalım' diyor, kimse sabah gelmiyor.\"",
	"Saha sahibi: \"Çimi geçen yıl yeniledik. Eskisinde top sekmiyordu, kayıyordu; herkes Messi oldu sanıyordu.\"",
	"Yedek bekleyen genç: \"Biz her Salı oynuyoruz, on iki yıldır. Takım kaptanı evlendi, çocuğu oldu, çocuk da geliyor artık.\"",
	"Saha sahibi: \"Maç sonu çay bizden, kavga sizden. Ama kavga olursa çay iptal.\""]
const IZLE: Array = ["Spiker gibi fısıldadın: \"Sağ kanattan ortaa... kafaa... ve tavana!\" Top tavana çarpıp kaleciye düştü.",
	"Mavi yelekli takım üst üste üç gol yedi, kaleci değişti; yeni kaleci de mavi yelekli takımdan, sorun sürüyor.",
	"Topu en çok tutan oyuncu her seferinde \"Abi pas!\" diye bağırıyor; kendisine.",
	"Orta sahada iki amca beş dakikadır topu birbirine nazikçe bırakıyor; maçın en centilmen anı."]
const PENALTI_SONUC: Array = ["Kazandınız! Takım seni omuzlarda taşıyamadı (tavan alçak) ama çayını onlar ısmarladı.",
	"Kaybettiniz. Kaptan: \"Kafana takma abi, ben de kaçırdım.\" Kaptan kaçırmadı."]

var _top: MeshInstance3D = null
var _top_p: Vector2 = Vector2(0.0, 15.0)
var _top_v: Vector2 = Vector2.ZERO
var _oyuncu: Array = []                       # {"e": npc kaydı, "tak": 0/1, "ev": Vector2, "kaleci": bool, "hiz": float}
var _skor: Array = [0, 0]
var _tabela: Label3D = null
var _vurus_bekle: float = 0.0
var _eksik: bool = false
# penaltı mini oyunu
var oyun: bool = false
var _pt: float = 0.0
var _atis: int = 0
var _gol: int = 0
var _rakip_gol: int = 0
var _sonuc_t: float = 0.0


static func acik_ozel(_v: Dictionary) -> bool:
	return false


# ---------- kurulum ----------
func kur(t, st: SurfaceTool, gl: SurfaceTool, wn: SurfaceTool) -> void:
	var yesil_koyu: Color = Color(0.12, 0.3, 0.16)
	t._oda(st, gl, wn, -9.0, 9.0, 26.0, 6.0, Color(0.42, 0.42, 0.4), Color(0.38, 0.38, 0.37), yesil_koyu, Color(0.1, 0.1, 0.11), 1.0, Color(0.92, 0.93, 0.92), 1.0)
	# çim: 2,5 m'lik açık-koyu şeritler (lobi betonunun üstüne)
	var k: int = 0
	var z: float = Z0 - 0.4
	while z < 26.0:
		var z2: float = minf(26.0, z + 2.6)
		t._b(st, -9.0, 0.0, z, 9.0, 0.02, z2, Color(0.2, 0.52, 0.22) if k % 2 == 0 else Color(0.17, 0.46, 0.19))
		z = z2
		k += 1
	var beyaz: Color = Color(0.93, 0.95, 0.92)
	var y: float = 0.025
	# kenar çizgileri + orta saha
	t._b(st, -X_SAHA, 0.0, Z0, X_SAHA, y, Z0 + 0.08, beyaz)
	t._b(st, -X_SAHA, 0.0, Z1 - 0.08, X_SAHA, y, Z1, beyaz)
	t._b(st, -X_SAHA, 0.0, Z0, -X_SAHA + 0.08, y, Z1, beyaz)
	t._b(st, X_SAHA - 0.08, 0.0, Z0, X_SAHA, y, Z1, beyaz)
	var orta: float = (Z0 + Z1) * 0.5
	t._b(st, -X_SAHA, 0.0, orta - 0.04, X_SAHA, y, orta + 0.04, beyaz)
	for i in 24:
		var a0: float = TAU * float(i) / 24.0
		var p: Vector2 = Vector2(cos(a0), sin(a0)) * 2.5
		t._b(st, p.x - 0.05, 0.0, orta + p.y - 0.05, p.x + 0.05, y, orta + p.y + 0.05, beyaz)
	# ceza sahaları (6 x 4 m) ve penaltı noktaları
	for zz in [[Z0, 1.0], [Z1, -1.0]]:
		var zc: float = float(zz[0])
		var sg: float = float(zz[1])
		var ic: float = zc + sg * 4.0
		t._b(st, -3.0, 0.0, minf(zc, ic), -2.92, y, maxf(zc, ic), beyaz)
		t._b(st, 2.92, 0.0, minf(zc, ic), 3.0, y, maxf(zc, ic), beyaz)
		t._b(st, -3.0, 0.0, ic - 0.04, 3.0, y, ic + 0.04, beyaz)
		var pn: float = zc + sg * 6.0
		t._b(st, -0.1, 0.0, pn - 0.1, 0.1, y, pn + 0.1, beyaz)
		# kale: direkler, üst direk, file (arkada ince çubuk ızgara)
		var arka: float = zc - sg * 0.8
		for xs in [-KALE_YARI, KALE_YARI]:
			var xp: float = float(xs)
			t._b(st, xp - 0.06, 0.0, zc - 0.06, xp + 0.06, 2.0, zc + 0.06, beyaz)
			t._b(st, xp - 0.03, 0.0, minf(zc, arka), xp + 0.03, 1.7, maxf(zc, arka), Color(0.75, 0.75, 0.75))
		t._b(st, -KALE_YARI - 0.06, 1.94, zc - 0.06, KALE_YARI + 0.06, 2.06, zc + 0.06, beyaz)
		var ag: Color = Color(0.82, 0.82, 0.8)
		for i in 13:
			var xa: float = -KALE_YARI + float(i) * (KALE_YARI * 2.0 / 12.0)
			t._b(st, xa - 0.008, 0.0, arka - 0.008, xa + 0.008, 1.7, arka + 0.008, ag)
		for j in 7:
			var ya: float = float(j) * 0.28
			t._b(st, -KALE_YARI, ya, arka - 0.008, KALE_YARI, ya + 0.016, arka + 0.008, ag)
		t._blk(-KALE_YARI - 0.1, minf(zc, arka) - 0.05, -KALE_YARI + 0.1, maxf(zc, arka) + 0.05)
		t._blk(KALE_YARI - 0.1, minf(zc, arka) - 0.05, KALE_YARI + 0.1, maxf(zc, arka) + 0.05)
		t._blk(-KALE_YARI, minf(zc, arka) - 0.05, KALE_YARI, minf(zc, arka) + 0.05 if sg > 0.0 else maxf(zc, arka) + 0.05)
	# lobi ile saha arası tel çit (solda kapı x −6.6..−5.0)
	var tel: Color = Color(0.2, 0.22, 0.2)
	var xc: float = -9.0
	while xc <= 9.01:
		if xc < -6.6 or xc > -5.0:
			t._b(st, xc - 0.04, 0.0, 3.96, xc + 0.04, 3.0, 4.04, tel)
		xc += 1.5
	for i in 5:
		var yh: float = 0.4 + float(i) * 0.65
		t._b(st, -9.0, yh, 3.99, -6.6, yh + 0.03, 4.01, tel)
		t._b(st, -5.0, yh, 3.99, 9.0, yh + 0.03, 4.01, tel)
	var ince: float = -9.0
	while ince <= 9.0:
		if ince < -6.6 or ince > -5.0:
			t._b(st, ince - 0.006, 0.0, 3.995, ince + 0.006, 3.0, 4.005, Color(0.3, 0.33, 0.3))
		ince += 0.3
	t._blk(-9.0, 3.9, -6.6, 4.1)
	t._blk(-5.0, 3.9, 9.0, 4.1)
	# kasa tezgâhı + çay ocağı + soyunma odası kapısı
	t._b(st, 5.0, 0.0, 1.5, 8.6, 1.05, 2.0, Color(0.15, 0.35, 0.2))
	t._b(st, 4.95, 1.05, 1.45, 8.65, 1.1, 2.05, Color(0.85, 0.85, 0.82))
	t._blk(5.0, 1.5, 8.6, 2.0)
	t._prizma(st, 7.9, 1.75, 1.1, 1.55, 0.13, 0.11, Color(0.8, 0.8, 0.82), 10)                 # semaver
	t._prizma(st, 7.9, 1.75, 1.55, 1.68, 0.06, 0.03, Color(0.75, 0.6, 0.2), 8)
	for i in 4:
		t._b(st, 5.4 + float(i) * 0.25, 1.1, 1.7, 5.5 + float(i) * 0.25, 1.22, 1.8, Color(0.85, 0.35, 0.2, 1.0))   # ince belli bardaklar
	t._b(st, 8.95, 0.0, 0.6, 8.99, 2.2, 1.5, Color(0.45, 0.32, 0.2))                            # soyunma kapısı (sağ duvar)
	t._yazi("SOYUNMA · DUŞ", Vector3(8.93, 2.45, 1.05), -PI * 0.5, 22, Color(1, 1, 1))
	t._b(st, 8.97, 1.2, 2.4, 8.99, 2.2, 3.6, Color(0.95, 0.95, 0.92))                          # fiyat panosu
	t._yazi("SAHA FİYATI\n1 SAAT 1.400 ₺\nKİŞİ BAŞI 140 ₺\nMAÇ SONU ÇAY BİZDEN", Vector3(8.95, 1.7, 3.0), -PI * 0.5, 16, Color(0.1, 0.3, 0.15))
	# lobi: yedek bankı (sol duvar), forma askısı
	t._b(st, -8.9, 0.0, 0.6, -8.4, 0.45, 3.4, Color(0.55, 0.38, 0.22))
	t._blk(-8.95, 0.6, -8.4, 3.4)
	for i in 4:
		var cz: float = 0.9 + float(i) * 0.7
		var fc: Color = [Color(0.9, 0.45, 0.1), Color(0.15, 0.3, 0.75), Color(0.9, 0.45, 0.1), Color(0.95, 0.95, 0.95)][i]
		t._b(st, -8.97, 1.3, cz - 0.25, -8.92, 1.9, cz + 0.25, fc)
	# arka duvar: skor tabelası + reklam bandı
	t._levha(st, "KAPALI HALI SAHA  ·  KAVGA EDEN TAKIM BİR AY SAHAYA ALINMAZ", 0.0, 4.7, 12.0, 0.6, Color(0.95, 0.8, 0.1), Color(0.1, 0.1, 0.1), 30)
	t._b(st, -2.0, 2.6, 25.9, 2.0, 3.8, 25.96, Color(0.06, 0.06, 0.07))
	t._yazi("EV  0 - 0  DEPLASMAN", Vector3(0.0, 3.2, 25.88), PI, 40, Color(1.0, 0.75, 0.15))
	var son = t._root.get_child(t._root.get_child_count() - 1)
	if son is Label3D:
		_tabela = son
	# yan duvar boyu reklam bantları
	t._b(st, -8.97, 1.0, 6.0, -8.95, 1.4, 24.0, Color(0.85, 0.12, 0.12))
	t._yazi("DOYURGAN  ·  MAÇTAN SONRA 20 DAKİKADA KAPINDA", Vector3(-8.94, 1.2, 15.0), PI * 0.5, 22, Color(1, 1, 1))
	t._b(st, 8.95, 1.0, 6.0, 8.97, 1.4, 24.0, Color(0.1, 0.3, 0.75))
	t._yazi("TURKCEL  ·  SAHADA DA ÇEKER (KALE ARKASI HARİÇ)", Vector3(8.94, 1.2, 15.0), -PI * 0.5, 22, Color(1, 1, 1))
	# projektörler
	for lz in [7.0, 13.0, 19.0, 24.0]:
		for lx in [-4.5, 4.5]:
			t._lamba(st, gl, float(lx), float(lz), true, Color(0.95, 0.98, 1.0))
	t._lamba(st, gl, 0.0, 2.0, false, Color(1.0, 0.9, 0.7))
	for l in t._lights:
		(l as OmniLight3D).omni_range = 10.0                       # 6 m tavandan zemine ulaşsın
	# top
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.11
	sm.height = 0.22
	sm.radial_segments = 10
	sm.rings = 6
	var mt: StandardMaterial3D = StandardMaterial3D.new()
	mt.albedo_color = Color(0.95, 0.95, 0.93)
	mt.roughness = 0.6
	_top = MeshInstance3D.new()
	_top.mesh = sm
	_top.material_override = mt
	_top.position = Vector3(_top_p.x, 0.13, _top_p.y)
	t._root.add_child(_top)


func insanlar(t) -> void:
	var rng: RandomNumberGenerator = t._rng
	var h: float = Game.hour()
	t._isci("yaya_esnaf_1", 6.8, 2.5, 0.0, "dur")                                          # saha sahibi kasada
	var hafta_ici: bool = Game.weekday() < 5
	var kisi: int = 10
	if h < 17.0 and hafta_ici:
		kisi = 6                                                                             # işten kaçanlar maçı
	var havuz: Array = ["yaya_genc_1", "yaya_genc_2", "yaya_genc_3", "yaya_hoduk_1", "yaya_hoduk_2", "yaya_esnaf_2", "yaya_amca_1"]
	var yarim: int = kisi / 2
	var orta: float = (Z0 + Z1) * 0.5
	for tak in 2:
		for i in yarim:
			var kaleci: bool = i == 0
			var ev: Vector2 = Vector2.ZERO
			if kaleci:
				ev = Vector2(0.0, Z0 + 0.6 if tak == 0 else Z1 - 0.6)
			else:
				var sira: float = float(i - 1) / maxf(float(yarim - 2), 1.0)
				var ileri: float = -2.5 + float((i - 1) % 2) * 5.0
				ev = Vector2(lerpf(-5.5, 5.5, sira), orta + (ileri if tak == 0 else -ileri))
			var once: int = t._npc.size()
			t._isci(String(havuz[(i * 3 + tak * 2 + rng.randi() % 3) % havuz.size()]), ev.x, ev.y, 0.0 if tak == 1 else PI, "dur")
			if t._npc.size() > once:
				_oyuncu.append({"e": t._npc[t._npc.size() - 1], "tak": tak, "ev": ev, "kaleci": kaleci, "hiz": rng.randf_range(3.0, 4.2)})
	# yedekler / eksik oyuncu daveti
	_eksik = rng.randf() < 0.6 and h >= 10.0
	if _eksik:
		t._isci("yaya_genc_2", EKSIK_P.x, EKSIK_P.y, PI * 0.5, "konus")
	if rng.randf() < 0.6:
		t._isci("yaya_amca_2", -8.0, 1.2, PI * 0.5, "cay")                                    # çay içen yaşlı taraftar
	if h >= 20.0 and rng.randf() < 0.7:
		t._isci("yaya_hoduk_3", 3.6, 3.4, PI, "dur")                                         # sıradaki takımdan biri çitte
	_top_p = Vector2(0.0, orta)
	_top_v = Vector2(rng.randf_range(-2.0, 2.0), rng.randf_range(-3.0, 3.0))


# ---------- maç simülasyonu ----------
func adim(t, delta: float, _lp: Vector2) -> void:
	if _sonuc_t > 0.0:
		_sonuc_t -= delta
	if oyun:
		_pt += delta
		for o in _oyuncu:
			((o as Dictionary)["e"] as Dictionary)["kip"] = "dur"
		return
	if _oyuncu.is_empty() or _top == null:
		return
	# top fiziği
	_top_p += _top_v * delta
	_top_v *= maxf(0.0, 1.0 - 0.75 * delta)
	if absf(_top_p.x) > X_SAHA - 0.12:
		_top_p.x = signf(_top_p.x) * (X_SAHA - 0.12)
		_top_v.x = -_top_v.x * 0.7
	for kc in [[Z0, 1], [Z1, 0]]:
		var zc: float = float(kc[0])
		var atan0: int = int(kc[1])                     # bu kaleye atan takım
		var gecti: bool = (_top_p.y < zc + 0.1) if zc == Z0 else (_top_p.y > zc - 0.1)
		if not gecti:
			continue
		if absf(_top_p.x) < KALE_YARI:
			_skor[atan0] = int(_skor[atan0]) + 1
			if _tabela != null:
				_tabela.text = "EV  %d - %d  DEPLASMAN" % [int(_skor[0]), int(_skor[1])]
			var atan_o: Dictionary = _en_yakin(atan0, false)
			if not atan_o.is_empty():
				t._balon(atan_o["e"], ["GOOOOL!", "\"Kim tuttu bunu?!\"", "GOL! \"Ben demiştim, sol ayak!\"", "\"Saydım bunu, saydım!\""][t._rng.randi() % 4])
			_top_p = Vector2(0.0, (Z0 + Z1) * 0.5)
			_top_v = Vector2.ZERO
			_vurus_bekle = 1.5
		else:
			_top_p.y = zc + (0.15 if zc == Z0 else -0.15)
			_top_v.y = -_top_v.y * 0.6
	_top.position = Vector3(_top_p.x, 0.12 + minf(0.25, _top_v.length() * 0.015), _top_p.y)
	_top.rotate_x(_top_v.y * delta * 6.0)
	_top.rotate_z(-_top_v.x * delta * 6.0)
	if _vurus_bekle > 0.0:
		_vurus_bekle -= delta
	# oyuncular
	var kovalayan: Array = [_en_yakin(0, true), _en_yakin(1, true)]
	for o in _oyuncu:
		var od: Dictionary = o
		var e: Dictionary = od["e"]
		var p: Vector2 = e["p"]
		var hedef: Vector2 = od["ev"]
		var hiz: float = 1.6
		var tak: int = int(od["tak"])
		if bool(od["kaleci"]):
			var zg: float = Z0 + 0.6 if tak == 0 else Z1 - 0.6
			hedef = Vector2(clampf(_top_p.x * 0.4, -KALE_YARI + 0.3, KALE_YARI - 0.3), zg)
			hiz = 2.5
		elif not (kovalayan[tak] as Dictionary).is_empty() and is_same((kovalayan[tak] as Dictionary)["e"], e):
			hedef = _top_p
			hiz = float(od["hiz"])
		else:
			var ev: Vector2 = od["ev"]
			hedef = ev + Vector2(_top_p.x * 0.35, (_top_p.y - (Z0 + Z1) * 0.5) * 0.45)
		var dv: Vector2 = hedef - p
		var adimm: float = hiz * delta
		if dv.length() > 0.25:
			p += dv.normalized() * minf(adimm, dv.length())
			e["kip"] = "kos" if hiz > 2.2 else "yuru"
			var bak: Vector2 = dv if dv.length() > 0.5 else _top_p - p
			(e["n"] as Node3D).transform = Transform3D(Basis(Vector3.UP, atan2(-bak.x, -bak.y)), Vector3(p.x, 0.0, p.y))
		else:
			e["kip"] = "dur"
			var bk: Vector2 = _top_p - p
			(e["n"] as Node3D).transform = Transform3D(Basis(Vector3.UP, atan2(-bk.x, -bk.y)), Vector3(p.x, 0.0, p.y))
		e["p"] = p
		# vuruş: topa değdi, top yavaş
		if _vurus_bekle <= 0.0 and p.distance_to(_top_p) < 0.55 and _top_v.length() < 3.0:
			_vur(t, od)


func _en_yakin(tak: int, kaleci_haric: bool) -> Dictionary:
	var en: float = 1e9
	var bul: Dictionary = {}
	for o in _oyuncu:
		var od: Dictionary = o
		if int(od["tak"]) != tak or (kaleci_haric and bool(od["kaleci"])):
			continue
		var dd: float = ((od["e"] as Dictionary)["p"] as Vector2).distance_to(_top_p)
		if dd < en:
			en = dd
			bul = od
	return bul


func _vur(t, od: Dictionary) -> void:
	var tak: int = int(od["tak"])
	var hedef_kale: float = Z1 if tak == 0 else Z0
	var rng: RandomNumberGenerator = t._rng
	var hedef: Vector2 = Vector2.ZERO
	var guc: float = 0.0
	if bool(od["kaleci"]):
		hedef = Vector2(rng.randf_range(-5.0, 5.0), (Z0 + Z1) * 0.5)               # kaleci uzun vurur
		guc = rng.randf_range(9.0, 12.0)
	elif absf(_top_p.y - hedef_kale) < 8.0 and rng.randf() < 0.55:
		hedef = Vector2(rng.randf_range(-2.2, 2.2), hedef_kale)                       # şut (bazen auta)
		guc = rng.randf_range(10.0, 14.0)
	else:
		var arkadas: Array = []
		for o in _oyuncu:
			var oo: Dictionary = o
			if int(oo["tak"]) == tak and not is_same(oo, od) and not bool(oo["kaleci"]):
				arkadas.append(oo)
		if arkadas.is_empty():
			hedef = Vector2(rng.randf_range(-4.0, 4.0), hedef_kale)
		else:
			var a: Dictionary = arkadas[rng.randi() % arkadas.size()]
			hedef = (a["e"] as Dictionary)["p"]
		guc = rng.randf_range(5.0, 8.0)
	var yon: Vector2 = hedef - _top_p
	if yon.length() < 0.1:
		yon = Vector2(0.0, 1.0 if tak == 0 else -1.0)
	_top_v = yon.normalized() * guc
	_vurus_bekle = 0.35


# ---------- etkileşim ----------
func _nisan() -> float:
	return sin(_pt * 2.4) * 1.05


func _nisan_cubugu() -> String:
	var a: float = _nisan()
	var n: int = 21
	var i: int = clampi(int(round((a + 1.05) / 2.1 * float(n - 1))), 0, n - 1)
	var s: String = ""
	for k in n:
		if k == i:
			s += "⚽"
		elif k == 0 or k == n - 1:
			s += "|"
		else:
			s += "·"
	return s


func hud(_t, lp: Vector2) -> Dictionary:
	if oyun:
		return {"prompt": "PENALTI %d/%d  —  Sen %d : %d Rakip" % [mini(_atis + 1, ATIS), ATIS, _gol, _rakip_gol], "prompt_sub": "%s   (kenarlar direğe yakın: riskli)" % _nisan_cubugu(), "prompt_key": "E"}
	if lp.distance_to(KASA_P) < 1.2:
		return {"prompt": "Saha sahibi", "prompt_sub": "E: çay · denetim · sohbet", "prompt_key": "E"}
	if _eksik and lp.distance_to(EKSIK_P) < 1.3:
		return {"prompt": "\"Abi bir kişi eksik!\"", "prompt_sub": "E: maça katıl (penaltılar)", "prompt_key": "E"}
	if lp.distance_to(IZLE_P) < 1.3:
		return {"prompt": "Tel çit", "prompt_sub": "E: maçı izle", "prompt_key": "E"}
	return {}


func key_e(t, lp: Vector2) -> bool:
	if oyun:
		_vurus(t)
		return true
	if lp.distance_to(KASA_P) < 1.2:
		var ops: Array = []
		ops.append({"t": "Çay (maç sonu çay bizden)", "cb": _cay})
		var dk: String = "halisaha_den_%d_%d" % [int(t._v.get("id", 0)), Game.day]
		if not Game.flags.has(dk):
			ops.append({"t": "Denetim: ruhsat, yangın çıkışı, gece gürültüsü (zabıta)", "cb": _denetim.bind(t, dk)})
		ops.append({"t": "Sohbet", "cb": _sohbet.bind(t)})
		t._wd.main.menu.open("%s — Skor: %d - %d" % [String(t._v.get("n", "Halı saha")), int(_skor[0]), int(_skor[1])], ops)
		return true
	if _eksik and lp.distance_to(EKSIK_P) < 1.3:
		if Game.energy < 15:
			Game.toast.emit("Enerjin %d. Genç: \"Abi sen otur, çay iç; seni kaleye bile koyamayız.\"" % Game.energy)
			return true
		oyun = true
		_pt = 0.0
		_atis = 0
		_gol = 0
		_rakip_gol = 0
		_top_p = Vector2(0.0, Z1 - 6.0)
		_top_v = Vector2.ZERO
		if _top != null:
			_top.position = Vector3(_top_p.x, 0.12, _top_p.y)
		Game.toast.emit("Maç 7-7 bitti, kimse eve gitmek istemiyor: penaltılar! Nişan çubuğu sağa sola gider; E'ye basınca vurursun. Kaleci bir yöne atlar.")
		return true
	if lp.distance_to(IZLE_P) < 1.3:
		Game.advance_minutes(10)
		Game.toast.emit(String(IZLE[t._rng.randi() % IZLE.size()]))
		return true
	return false


func _vurus(t) -> void:
	if _atis >= ATIS:
		return
	var a: float = _nisan()
	var rng: RandomNumberGenerator = t._rng
	var bolge: int = 0
	if a < -0.35:
		bolge = -1
	elif a > 0.35:
		bolge = 1
	var kaleci: int = rng.randi() % 3 - 1
	var sonuc: String = ""
	var gol: bool = false
	if absf(a) > 0.97:
		sonuc = "Direk! Top direkten dönüp tavandaki projektöre çarptı."
	elif absf(a) > 0.9 and rng.randf() < 0.5:
		sonuc = "Az farkla auta! Tel çitteki amca \"Uuuu\" dedi."
	elif bolge == kaleci:
		sonuc = "Kaleci doğru köşeye atladı, kurtardı! \"Ben size dememiş miydim, kalede kediyim!\""
	else:
		gol = true
		sonuc = ["GOL! Kaleci ters köşe.", "GOL! Top filede, sen yerde (kaydın ama olsun).", "GOL! Orta sahadan alkış."][rng.randi() % 3]
	if gol:
		_gol += 1
	var rakip: bool = rng.randf() < 0.7
	if rakip:
		_rakip_gol += 1
	_atis += 1
	if _top != null:
		var hx: float = clampf(a * KALE_YARI * 1.2, -KALE_YARI * 1.4, KALE_YARI * 1.4)
		_top_p = Vector2(hx, Z1 + 0.3) if gol else Vector2(hx, Z1 - 0.8)
		_top.position = Vector3(_top_p.x, 0.12, _top_p.y)
	Game.toast.emit("%d. atış: %s Rakip: %s  (%d : %d)" % [_atis, sonuc, "gol." if rakip else "kaçırdı!", _gol, _rakip_gol])
	if _atis >= ATIS:
		_bitir(t)


func _bitir(t) -> void:
	oyun = false
	Game.advance_minutes(30)
	Game.energy = maxi(0, Game.energy - 12)
	Game.stat("hali_saha")
	var kazandi: bool = _gol > _rakip_gol
	if _gol == _rakip_gol:
		kazandi = t._rng.randf() < 0.5
	if kazandi:
		Game.flags["hali_saha_galibiyet"] = int(Game.flags.get("hali_saha_galibiyet", 0)) + 1
		Game.toast.emit("%d : %d. %s (Enerji −12)" % [_gol, _rakip_gol, PENALTI_SONUC[0]] if _gol != _rakip_gol else "%d : %d, ani ölümde son atışı sen attın, gol! %s (Enerji −12)" % [_gol, _rakip_gol, PENALTI_SONUC[0]])
	else:
		Game.toast.emit("%d : %d. %s (Enerji −12)" % [_gol, _rakip_gol, PENALTI_SONUC[1]])
	Game.stats_changed.emit()
	_eksik = false
	_top_p = Vector2(0.0, (Z0 + Z1) * 0.5)
	_top_v = Vector2.ZERO
	_vurus_bekle = 1.0


func _cay() -> void:
	Game.advance_minutes(6)
	Game.energy = mini(100, Game.energy + 3)
	Game.stats_changed.emit()
	Game.toast.emit("İnce belli bardakta çay; tezgâhta maç sonu dağıtılmayı bekleyen yirmi bardak daha. Saha sahibi: \"Sen maç yapmadın ama olsun, zabıtaya çay her zaman bizden.\" (enerji +3)")


func _sohbet(t) -> void:
	Game.advance_minutes(4)
	Game.toast.emit(String(SOHBET[t._rng.randi() % SOHBET.size()]))


func _denetim(t, dk: String) -> void:
	Game.flags[dk] = true
	Game.stat("denetim")
	Game.advance_minutes(15)
	var h: float = Game.hour()
	if h >= 23.0 or h < 2.0:
		Game.stat("uyari")
		Game.amir += 1
		Game.esnaf -= 1
		Game.stats_changed.emit()
		Game.toast.emit("Saat %d. Komşulardan üç şikâyet: \"Gece yarısı GOOL diye bağırıyorlar!\" Çadırın ses yalıtımı yok, oyuncuların ses ayarı hiç yok. Gürültü tutanağı + 'son maç 23.00' uyarısı. (Amir +1, Esnaf −1)" % int(h))
		return
	if t._rng.randf() < 0.5:
		Game.toast.emit("Ruhsat duvarda, yangın tüpleri dolu, acil çıkış işaretli ve açık. Saha sahibi: \"Çıkış kapısını geçen yıl siz söylediniz, açtık. Şimdi rüzgâr giriyor.\"")
		return
	Game.stat("uyari")
	Game.amir += 1
	Game.stats_changed.emit()
	Game.toast.emit("Acil çıkış kapısının önüne yedek kale konmuş, üstüne formalar asılmış. Saha sahibi: \"Abi kale taşınmaz ki!\" İki çocuk taşıdı. Sözlü uyarı. (Amir +1)")


func laf() -> Array:
	return LAF


func sohbet() -> Array:
	return SOHBET


func giris(ad: String) -> String:
	return "%s. Projektörler bembeyaz, çim kauçuk ve ter kokuyor; tel çitin ardında top, tavanda yankı: \"PAS VER!\"" % ad


func cikis() -> String:
	return "Çadırdan çıktın; kulağında hâlâ \"Pas! Pas!\" yankısı."


func kapali(_t, v: Dictionary) -> bool:
	Game.advance_minutes(1)
	Game.toast.emit("%s kapalı. Kapıda kâğıt: \"Sabah maçı isteyenler aradı, güldük. 10.00'da açığız.\"" % String(v.get("n", "Halı saha")))
	return true


func kapali_hud(_v: Dictionary) -> String:
	return " · E: kapıdaki notu oku"


# ---------- sokak: yeşil tabela ----------
func dis(t, st: SurfaceTool, _gl: SurfaceTool, _v: Dictionary, a: Vector2, f: Vector2, r: Vector2) -> Array:
	if not ENABLED:
		return []
	var c: Vector2 = a + f * 2.95
	var y0: float = float(t.zemin_y(c.x, c.y))
	var p0: Vector2 = c - r * 2.2
	var p1: Vector2 = c + r * 2.2 - f * 0.06
	t._b(st, minf(p0.x, p1.x), y0 + 2.7, minf(p0.y, p1.y), maxf(p0.x, p1.x), y0 + 3.35, maxf(p0.y, p1.y), Color(0.1, 0.42, 0.2))
	var lb: Label3D = Label3D.new()
	lb.text = "KAPALI HALI SAHA · DUŞ · KAFE"
	lb.font = preload("res://fonts/Inter-Bold.otf")
	lb.font_size = 48
	lb.pixel_size = 0.004
	lb.outline_size = 0
	lb.shaded = false
	lb.modulate = Color(1, 1, 1)
	var lc: Vector2 = c - f * 0.08
	lb.position = Vector3(lc.x, y0 + 3.02, lc.y)
	lb.rotation.y = atan2(-f.x, -f.y)
	lb.double_sided = false
	lb.visibility_range_end = 70.0
	t._dis_root.add_child(lb)
	return []
