extends RefCounted
# v423 (kullanıcı 12.12 "Topkapı Sarayı da hiç olmamış"): Topkapı Sarayı gerçek planıyla. Eskiden Dolmabahçe gibi tek
# beyaz kutu + kubbeydi. Topkapı ise avlular dizisi: Bab-ı Hümayun → 1. avlu (Alay Meydanı, Aya İrini) → Babüsselam
# (iki sivri külahlı kule) → 2. avlu (Divan Meydanı: servi sıraları, Kubbealtı + Adalet Kulesi, karşıda 10 kubbeli,
# bacalı saray mutfakları, kuzeybatıda Harem) → Babüssaade (geniş saçaklı kapı) → 3. avlu (Arz Odası, III. Ahmed
# Kütüphanesi, Enderun revakları, Has Oda, Hazine) → 4. avlu (Bağdat ve Revan köşkleri, Mecidiye Köşkü).
# Eksen Bab-ı Hümayun'dan (güneybatı) Sarayburnu'na (kuzeydoğu) uzanır; tools/sehir_plan.py (v422) aynı eksenle
# avlu karolarını meydan, çevreyi bahçe yaptı. Mekân noktası (O) = Babüsselam geçidi. Yerel +X = eksen (KD),
# +Z = güneydoğu (Marmara tarafı). Ölçüler metre (karo 6 m). Kubbe/külahlar kurşun (cami_malzeme kurşun shader'ı),
# taş renkleri cami taş shader'ına kaydedilir. Katılar landmarks → yapi_carpisma otomatik (geçitler açık kalır).
# KAPATMA: ENABLED = false → eski beyaz saray kutusu (landmark_detail3d.palace).

const ENABLED: bool = true
const BADANA: bool = true    # v435 köşk duvarları kesme taş deseni yerine kireç badana (false: v423 taş deseni)
const AD: String = "Topkapı Sarayı"
const YAW: float = 0.6055                     # 34.7° (atan2(45, 65)): yerel +X → harita (0.822, -0.569)
const TR = preload("res://world3d/terrain3d.gd")
const BS = preload("res://world3d/bolge_sabit.gd")
const CM = preload("res://world3d/cami_malzeme.gd")
const LEAD: Color = Color(0.52, 0.58, 0.63)    # landmarks.LEAD ile aynı (kurşun shader)
const SIVA: Color = Color(0.93, 0.9, 0.83)     # beyaz badanalı köşk duvarı
const TAS: Color = Color(0.82, 0.77, 0.66)     # kesme taş (sur, kapı, baca)
const TAS_K: Color = Color(0.74, 0.69, 0.59)   # koyu taş (silme, korniş)
const AHSAP: Color = Color(0.42, 0.29, 0.19)   # saçak altı
const KOYU: Color = Color(0.13, 0.12, 0.12)    # pencere, geçit karanlığı
const TUGLA: Color = Color(0.62, 0.33, 0.24)   # Aya İrini
const SERVI: Color = Color(0.15, 0.28, 0.17)
const ALTIN: Color = Color(0.76, 0.6, 0.28)    # cami_malzeme.PIRINC ile aynı (taş desenine girmez)

static var _L = null
static var _root: Node3D = null
static var _p: Vector3 = Vector3.ZERO
static var _yaw: float = YAW            # v441: gerçek haritada sabit.json (Bab-ı Hümayun → Arz Odası ekseni)


static func handles(n: String) -> bool:
	return ENABLED and n == AD


static func build(L, p: Vector3) -> void:
	_L = L
	_p = p
	_yaw = BS.al("topkapi", "yaw", YAW)
	_root = Node3D.new()
	_root.position = p
	_root.rotation.y = _yaw
	L.add_child(_root)
	_bab_i_humayun()
	_aya_irini()
	_babusselam()
	_avlu2()
	_babussaade()
	_avlu3()
	_avlu4()
	if CM.ENABLED:
		CM.kaydet(_root, "tas")
		CM._desen[TUGLA] = 1                                                   # Aya İrini tuğla deseni
		if BADANA:
			CM._desen[SIVA] = 3                                                # v435 köşk duvarı kireç badana
			CM._taban_renk[SIVA] = p.y
	_root = null
	_L = null


# --- yardımcılar ---
# Yerel noktanın zemin farkı (tepe eğimi): parçalar kendi yerindeki zemine oturur.
static func _g(x: float, z: float) -> float:
	var c: float = cos(_yaw)
	var s: float = sin(_yaw)
	var wx: float = _p.x + x * c + z * s
	var wz: float = _p.z - x * s + z * c
	return TR.at(wx, wz) - _p.y


static func _mi(mesh: Mesh, pos: Vector3, c: Color, ry: float = 0.0) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation.y = ry
	mi.material_override = _L._mat(c)
	_root.add_child(mi)
	return mi


# Kutu: (x, z) taban ortası, y0 tabandan yükseklik (zemine göre), boy s.
static func _k(x: float, z: float, y0: float, s: Vector3, c: Color, gy: float = -999.0) -> void:
	var g: float = _g(x, z) if gy < -900.0 else gy
	_mi(_L._box(s), Vector3(x, g + y0 + s.y * 0.5, z), c)


static func _sil(x: float, z: float, y0: float, r_ust: float, r_alt: float, h: float, seg: int, c: Color, gy: float) -> void:
	_mi(_L._cyl(r_ust, r_alt, h, seg), Vector3(x, gy + y0 + h * 0.5, z), c, PI / float(seg))


static func _kubbe(x: float, z: float, y: float, r: float, gy: float) -> void:
	_sil(x, z, y, r * 1.02, r * 1.05, r * 0.32, 16, SIVA, gy)                  # kasnak
	_mi(_L._dome(r), Vector3(x, gy + y + r * 0.32, z), LEAD)
	_mi(_L._cyl(0.06, 0.14, 1.2 + r * 0.15, 6), Vector3(x, gy + y + r * 1.32 + 0.6, z), ALTIN)   # alem


# Köşk: badanalı gövde, koyu pencere dizisi, geniş ahşap saçak, kırma kurşun çatı (4 dilimli piramit).
static func _kosk(x: float, z: float, wx: float, wz: float, h: float, c: Color = SIVA, cati: bool = true, sacak: float = 1.6) -> float:
	var gy: float = _g(x, z)
	_k(x, z, -3.0, Vector3(wx, h + 3.0, wz), c, gy)                             # temel yere gömülü
	_k(x, z, h - 0.6, Vector3(wx + 0.3, 0.6, wz + 0.3), TAS_K, gy)              # korniş
	var nx: int = maxi(1, int(wx / 3.2))
	var nz: int = maxi(1, int(wz / 3.2))
	var fl: int = maxi(1, int((h - 1.0) / 3.6))
	for f in fl:
		var wy: float = 1.4 + float(f) * 3.6
		for i in nx:
			var px: float = x - wx * 0.5 + (float(i) + 0.5) * wx / float(nx)
			_k(px, z - wz * 0.5 - 0.03, wy, Vector3(0.9, 1.6, 0.08), KOYU, gy)
			_k(px, z + wz * 0.5 + 0.03, wy, Vector3(0.9, 1.6, 0.08), KOYU, gy)
		for i in nz:
			var pz: float = z - wz * 0.5 + (float(i) + 0.5) * wz / float(nz)
			_k(x - wx * 0.5 - 0.03, pz, wy, Vector3(0.08, 1.6, 0.9), KOYU, gy)
			_k(x + wx * 0.5 + 0.03, pz, wy, Vector3(0.08, 1.6, 0.9), KOYU, gy)
	_k(x, z, h, Vector3(wx + sacak * 2.0, 0.3, wz + sacak * 2.0), AHSAP, gy)  # saçak
	if cati:
		_piramit(x, z, gy + h + 0.3, wx + sacak * 1.6, wz + sacak * 1.6, minf(wx, wz) * 0.22 + 0.6)
	return gy


# Kırma çatı: ölçekli kök + 45° dönük 4 dilimli koni (ölçek dönmeden önce uygulanırsa eşkenar dörtgen olurdu).
static func _piramit(x: float, z: float, y: float, sx: float, sz: float, h: float) -> void:
	var n: Node3D = Node3D.new()
	n.position = Vector3(x, y + h * 0.5, z)
	n.scale = Vector3(sx, h, sz)
	_root.add_child(n)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = _L._cyl(0.02, 0.7071, 1.0, 4)
	mi.rotation.y = PI * 0.25
	mi.material_override = _L._mat(LEAD)
	n.add_child(mi)


static func _baca(x: float, z: float, y: float, h: float, gy: float) -> void:
	_k(x, z, y, Vector3(1.1, h, 1.1), TAS, gy)
	_mi(_L._cyl(0.05, 0.85, 1.1, 8), Vector3(x, gy + y + h + 0.55, z), LEAD)   # külah başlık


static func _sutun(x: float, z: float, h: float, gy: float) -> void:
	_sil(x, z, 0.0, 0.28, 0.32, h, 8, Color(0.95, 0.94, 0.9), gy)


static func _servi(x: float, z: float, h: float) -> void:
	var gy: float = _g(x, z)
	_sil(x, z, 0.0, 0.15, 0.2, 1.2, 6, AHSAP, gy)
	_mi(_L._cyl(0.05, 1.1, h, 8), Vector3(x, gy + 1.0 + h * 0.5, z), SERVI)


# Duvar: (x0,z0)→(x1,z1) eksen paralel, kalınlık t, yükseklik h, üstte taş harpuşta.
static func _duvar(x0: float, z0: float, x1: float, z1: float, h: float, t: float = 2.2) -> void:
	var cx: float = (x0 + x1) * 0.5
	var cz: float = (z0 + z1) * 0.5
	var gy: float = _g(cx, cz)
	var s: Vector3 = Vector3(maxf(absf(x1 - x0), t), h + 3.0, maxf(absf(z1 - z0), t))
	_k(cx, cz, -3.0, s, TAS, gy)
	_k(cx, cz, h, Vector3(s.x + 0.4, 0.5, s.z + 0.4), TAS_K, gy)


# Kapı geçidi: iki ayak + üst kemer bloğu (geçit açık, katı değil). x eksende derinlik dx, z'de genişlik w, geçit g.
static func _gecit(x: float, z: float, dx: float, w: float, g: float, h: float, ust: float) -> float:
	var gy: float = _g(x, z)
	var aw: float = (w - g) * 0.5
	for sg in [-1.0, 1.0]:
		_k(x, z + float(sg) * (g * 0.5 + aw * 0.5), -3.0, Vector3(dx, h + 3.0, aw), TAS, gy)
	_k(x, z, ust, Vector3(dx, h - ust, g), TAS, gy)                            # kemer üstü
	for sx in [-1.0, 1.0]:
		_k(x + float(sx) * (dx * 0.5 + 0.02), z, ust - 0.6, Vector3(0.06, 0.6, g + 1.4), TAS_K, gy)   # kemer silmesi
	_k(x, z, h, Vector3(dx + 0.6, 0.6, w + 0.6), TAS_K, gy)
	return gy


# --- yapılar ---
static func _bab_i_humayun() -> void:
	var x: float = -174.0
	var gy: float = _gecit(x, 0.0, 14.0, 26.0, 6.0, 16.0, 9.0)
	for sx in [-1.0, 1.0]:                                                     # tuğra levhası (yeşil-altın)
		_k(x + float(sx) * 7.05, 0.0, 10.2, Vector3(0.1, 1.6, 4.0), Color(0.15, 0.36, 0.25), gy)
		_k(x + float(sx) * 7.1, 0.0, 10.6, Vector3(0.1, 0.8, 2.6), ALTIN, gy)
	_duvar(x, -13.0, x, -40.0, 10.0, 3.0)
	_duvar(x, 13.0, x, 40.0, 10.0, 3.0)


static func _aya_irini() -> void:
	var x: float = -118.0
	var z: float = -36.0
	var gy: float = _g(x, z)
	_k(x, z, -3.0, Vector3(40.0, 17.0, 26.0), TUGLA, gy)
	_k(x - 21.0, z, -3.0, Vector3(4.0, 13.0, 16.0), TUGLA, gy)                 # apsis
	for i in 6:
		_k(x - 15.0 + float(i) * 6.0, z - 13.04, 8.0, Vector3(1.6, 3.0, 0.08), KOYU, gy)
		_k(x - 15.0 + float(i) * 6.0, z + 13.04, 8.0, Vector3(1.6, 3.0, 0.08), KOYU, gy)
	_sil(x - 4.0, z, 14.0, 7.2, 7.4, 3.0, 20, TUGLA, gy)
	_mi(_L._dome(7.0), Vector3(x - 4.0, gy + 17.0, z), LEAD)
	_mi(_L._dome(5.0), Vector3(x + 11.0, gy + 14.0, z), LEAD)


static func _babusselam() -> void:
	var gy: float = _gecit(0.0, 0.0, 10.0, 14.0, 4.6, 11.0, 6.5)
	_k(0.0, 0.0, 11.0, Vector3(16.0, 0.3, 18.0), AHSAP, gy)                   # saçak
	_piramit(0.0, 0.0, gy + 11.3, 14.0, 16.0, 2.6)
	for sz in [-1.0, 1.0]:                                                     # iki sekizgen kule, sivri kurşun külah
		var z: float = float(sz) * 10.0
		var ty: float = _g(0.0, z)
		_sil(0.0, z, -3.0, 3.4, 3.6, 19.0, 8, TAS, ty)
		_sil(0.0, z, 15.6, 3.8, 3.8, 0.5, 8, TAS_K, ty)                        # korniş
		for i in 4:
			var a: float = float(i) * PI * 0.5 + PI * 0.25
			_k(cos(a) * 3.42, z + sin(a) * 3.42, 11.5, Vector3(0.12, 1.8, 0.12), KOYU, ty)
		_mi(_L._cyl(0.02, 3.9, 10.0, 8), Vector3(0.0, ty + 16.1 + 5.0, z), LEAD, PI / 8.0)
		_mi(_L._cyl(0.05, 0.12, 2.0, 6), Vector3(0.0, ty + 27.0, z), ALTIN)
	_duvar(0.0, -13.6, 0.0, -54.0, 8.0)
	_duvar(0.0, 13.6, 0.0, 78.0, 8.0)


static func _avlu2() -> void:
	# servi sıraları (Divan yolu ve mutfak yolu)
	var x: float = 12.0
	while x < 124.0:
		for z in [-22.0, -10.0, 16.0, 28.0]:
			_servi(x, float(z), 9.0 + fmod(x * 0.37, 3.0))
		x += 14.0
	# saray mutfakları: uzun alçak yapı, 10 kubbe, kubbe başına iki baca, önünde revak
	var gy: float = _kosk(68.0, 67.0, 112.0, 18.0, 6.5, TAS, false, 0.4)
	for i in 10:
		var kx: float = 18.0 + float(i) * 11.0
		_kubbe(kx, 67.0, 6.5, 4.0, gy)
		_baca(kx - 4.5, 60.5, 6.5, 6.5, gy)
		_baca(kx + 4.5, 73.5, 6.5, 6.5, gy)
	for i in 29:
		_sutun(13.0 + float(i) * 4.0, 56.4, 5.0, gy)
	_k(68.0, 55.8, 5.0, Vector3(116.0, 0.35, 4.2), AHSAP, gy)
	# Kubbealtı (Divan) + Adalet Kulesi
	var dg: float = _kosk(104.0, -46.0, 28.0, 16.0, 7.0, SIVA, false, 0.6)
	for i in 3:
		_kubbe(95.0 + float(i) * 9.0, -46.0, 7.0, 3.6, dg)
	for i in 8:
		_sutun(91.0 + float(i) * 3.8, -36.4, 5.2, dg)
	_k(104.0, -35.8, 5.2, Vector3(32.0, 0.35, 4.6), AHSAP, dg)
	var ag: float = _g(124.0, -48.0)
	_k(124.0, -48.0, -3.0, Vector3(9.0, 25.0, 9.0), TAS, ag)
	_sil(124.0, -48.0, 22.0, 3.7, 3.9, 11.0, 8, TAS, ag)
	_sil(124.0, -48.0, 33.0, 4.3, 4.3, 0.5, 8, TAS_K, ag)
	for i in 8:
		var a: float = float(i) * PI * 0.25 + PI / 8.0
		_k(124.0 + cos(a) * 3.82, -48.0 + sin(a) * 3.82, 28.0, Vector3(0.12, 3.4, 0.12), KOYU, ag)
	_mi(_L._cyl(0.02, 4.2, 9.0, 8), Vector3(124.0, ag + 33.5 + 4.5, -48.0), LEAD, PI / 8.0)
	_mi(_L._cyl(0.05, 0.12, 2.4, 6), Vector3(124.0, ag + 43.2, -48.0), ALTIN)
	# Harem: kuzeybatıda kubbeli, bacalı sık köşk kümesi + dış duvar
	var hb: Array = [[24.0, -74.0, 26.0, 26.0, 10.0], [52.0, -66.0, 22.0, 18.0, 13.0], [56.0, -88.0, 26.0, 14.0, 9.0],
		[84.0, -72.0, 24.0, 22.0, 11.0], [110.0, -76.0, 18.0, 30.0, 9.5]]
	for b0 in hb:
		var b: Array = b0
		var hg: float = _kosk(float(b[0]), float(b[1]), float(b[2]), float(b[3]), float(b[4]))
		_kubbe(float(b[0]), float(b[1]), float(b[4]) + 0.3, minf(float(b[2]), float(b[3])) * 0.16, hg)
		_baca(float(b[0]) + float(b[2]) * 0.35, float(b[1]) - float(b[3]) * 0.3, float(b[4]), 3.5, hg)
	_duvar(4.0, -56.0, 90.0, -56.0, 8.0)
	_duvar(4.0, -96.0, 122.0, -96.0, 9.0)
	_duvar(2.0, -56.0, 2.0, -96.0, 9.0)


static func _babussaade() -> void:
	var x: float = 132.0
	var gy: float = _gecit(x, 0.0, 8.0, 18.0, 5.0, 9.0, 6.0)
	_k(x - 7.0, 0.0, 8.4, Vector3(10.0, 0.4, 24.0), AHSAP, gy)                # geniş saçak (avluya taşan)
	_k(x - 7.0, 0.0, 8.8, Vector3(10.4, 0.2, 24.4), ALTIN, gy)
	for z in [-10.0, -3.6, 3.6, 10.0]:
		_sutun(x - 11.4, float(z), 8.4, gy)
	_kubbe(x, 0.0, 9.0, 3.4, gy)
	_duvar(x, -9.5, x, -54.0, 8.0)
	_duvar(x, 9.5, x, 54.0, 8.0)


static func _avlu3() -> void:
	# Arz Odası: revaklı, çok geniş saçaklı taht köşkü
	var gy: float = _kosk(149.0, 0.0, 14.0, 12.0, 6.0, SIVA, true, 3.4)
	for i in 6:
		for sz in [-1.0, 1.0]:
			_sutun(142.0 + float(i) * 2.8, float(sz) * 8.0, 6.0, gy)
	# III. Ahmed Kütüphanesi
	var kg: float = _kosk(179.0, 0.0, 14.0, 14.0, 7.5, SIVA, false, 0.8)
	_kubbe(179.0, 0.0, 7.5, 5.0, kg)
	# Enderun revakları (iki yan), kubbecik dizisi
	for sz in [-1.0, 1.0]:
		var z: float = float(sz) * 44.0
		var eg: float = _kosk(177.0, z, 82.0, 8.0, 7.0, SIVA, false, 0.5)
		for i in 8:
			_kubbe(141.0 + float(i) * 10.3, z, 7.0, 2.4, eg)
		_baca(150.0, z + float(sz) * 2.5, 7.0, 3.0, eg)
		_baca(196.0, z + float(sz) * 2.5, 7.0, 3.0, eg)
	# Has Oda (Kutsal Emanetler) ve Hazine (Fatih Köşkü): dörder kubbe
	for e0 in [[208.0, -36.0, 10.0], [205.0, 36.0, 8.0]]:
		var e: Array = e0
		var hg: float = _kosk(float(e[0]), float(e[1]), 26.0, 18.0, float(e[2]), SIVA, false, 0.6)
		for i in 2:
			for j in 2:
				_kubbe(float(e[0]) - 6.5 + float(i) * 13.0, float(e[1]) - 4.5 + float(j) * 9.0, float(e[2]), 4.0, hg)
	_duvar(222.0, -54.0, 222.0, -16.0, 6.0)
	_duvar(222.0, 16.0, 222.0, 54.0, 6.0)


static func _kosk8(x: float, z: float, r: float, h: float) -> void:
	var gy: float = _g(x, z)
	_sil(x, z, -3.0, r, r, h + 3.0, 8, SIVA, gy)
	for i in 8:
		var a: float = float(i) * PI * 0.25 + PI / 8.0
		_k(x + cos(a) * r * 0.93, z + sin(a) * r * 0.93, 1.6, Vector3(0.12, 2.6, 0.12), KOYU, gy)
	_sil(x, z, h, r + 2.6, r + 2.6, 0.35, 8, AHSAP, gy)                        # geniş sekizgen saçak
	_kubbe(x, z, h + 0.35, r * 0.75, gy)


static func _avlu4() -> void:
	_kosk8(256.0, -32.0, 7.0, 6.0)        # Bağdat Köşkü
	_kosk8(236.0, -40.0, 5.5, 5.5)        # Revan Köşkü
	var ig: float = _g(246.0, -22.0)       # İftariye çardağı: yaldızlı küçük saçak
	for i in 4:
		var a: float = float(i) * PI * 0.5 + PI * 0.25
		_sutun(246.0 + cos(a) * 2.0, -22.0 + sin(a) * 2.0, 3.4, ig)
	_k(246.0, -22.0, 3.4, Vector3(5.6, 0.25, 5.6), ALTIN, ig)
	_kosk(262.0, 28.0, 26.0, 16.0, 9.0)   # Mecidiye Köşkü (19. yy, iki kat)
	for i in 6:
		_servi(232.0 + float(i) * 8.0, 4.0, 8.0)
