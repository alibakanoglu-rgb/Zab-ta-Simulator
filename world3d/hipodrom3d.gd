extends RefCounted
# v424 (kullanıcı 12.12 Sultanahmet şikâyetinin devamı): Hipodrom'un ortasındaki anıtlar, gerçek sırasıyla ve ölçüsüyle.
# v422 (tools/sehir_plan.py) Hipodrom'u Sultanahmet Camii'nin kuzeybatısında, kuzeydoğu-güneybatı uzanan
# 324 x 90 m meydan yaptı (merkez karo 670,536; eksen 120°). Eksen üstünde kuzeydoğudan güneybatıya:
#  * Alman Çeşmesi (1900): sekizgen, yeşil mermer sütunlu, bakır kubbeli neo-Bizans çeşme köşkü.
#  * Theodosius Dikilitaşı: 19.6 m pembe granit, mermer kaide (alt kabartmalı blok + dört bronz küp + üst blok).
#  * Yılanlı Sütun: üç yılanın birbirine sarıldığı ~5.5 m bronz sütun, eski zemin kotunda çukurda (korkuluklu).
#  * Örme Dikilitaş: ~32 m kaba taş örgü dikilitaş.
# Yalnız "istanbul" haritasında (yarımada denemesinde konum ayrı). Katı kaideler landmarks → yapi_carpisma'dan.
# KAPATMA: ENABLED = false → Hipodrom boş meydan.

const ENABLED: bool = true
const AD: String = "Hipodrom"
const MERKEZ: Vector2 = Vector2(670.5, 536.5)       # karo (sehir_plan.py mask_orect merkezi)
const EKSEN: float = 2.0943951                       # 120° (harita: x sağ, y aşağı) → güneybatı yönü
const TR = preload("res://world3d/terrain3d.gd")
const BS = preload("res://world3d/bolge_sabit.gd")
const GRANIT: Color = Color(0.7, 0.5, 0.47)
const MERMER: Color = Color(0.9, 0.88, 0.84)
const MERMER_K: Color = Color(0.8, 0.77, 0.72)
const BRONZ: Color = Color(0.33, 0.3, 0.22)
const KABA_TAS: Color = Color(0.64, 0.58, 0.5)
const YESIL_M: Color = Color(0.22, 0.36, 0.3)
const BAKIR: Color = Color(0.36, 0.52, 0.46)
const ALTIN: Color = Color(0.76, 0.6, 0.28)
const DEMIR: Color = Color(0.1, 0.1, 0.11)
const ZEMIN_K: Color = Color(0.5, 0.47, 0.42)

static var _L = null
static var _m: Vector2 = MERKEZ          # v441: gerçek haritada sabit.json'dan (OSM anıt noktaları)
static var _e: float = EKSEN


static func handles(n: String) -> bool:
	return ENABLED and n == AD and Game.region == "istanbul"


static func build(L) -> void:
	_L = L
	_m = BS.al("hipodrom", "merkez", MERKEZ)
	_e = BS.al("hipodrom", "eksen", EKSEN)
	var u: Array = BS.al("hipodrom", "u", [-85.0, -10.0, 22.0, 78.0])
	_alman_cesmesi(_nokta(float(u[0])))
	_dikilitas(_nokta(float(u[1])))
	_yilanli(_nokta(float(u[2])))
	_orme(_nokta(float(u[3])))
	_L = null


# Eksen üstünde u metre (+ güneybatı) → dünya noktası (y = zemin).
static func _nokta(u: float) -> Vector3:
	var x: float = _m.x * 6.0 + cos(_e) * u
	var z: float = _m.y * 6.0 + sin(_e) * u
	return Vector3(x, TR.at(x, z), z)


static func _mi(mesh: Mesh, pos: Vector3, c: Color, ry: float = 0.0) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation.y = ry
	mi.material_override = _L._mat(c)
	_L.add_child(mi)
	return mi


static func _k(p: Vector3, y0: float, s: Vector3, c: Color) -> void:
	_mi(_L._box(s), p + Vector3(0.0, y0 + s.y * 0.5, 0.0), c, -EKSEN)


# Kare kesitli sivrilen gövde (4 dilimli koni 45° döndürülür: kenar = yarıçap * 1.414).
static func _kare_koni(p: Vector3, y0: float, alt: float, ust: float, h: float, c: Color) -> void:
	_mi(_L._cyl(ust * 0.7071, alt * 0.7071, h, 4), p + Vector3(0.0, y0 + h * 0.5, 0.0), c, PI * 0.25 - EKSEN)


# Kare korkuluk (yarı kenar a): köşe direkleri, ara dikmeler, üst lama.
static func _korkuluk(p: Vector3, a: float, h: float) -> void:
	var dx: Vector3 = Vector3(cos(-EKSEN), 0.0, -sin(-EKSEN))
	var dz: Vector3 = Vector3(sin(-EKSEN), 0.0, cos(-EKSEN))
	for k in 4:
		var n: Vector3 = [dx, -dx, dz, -dz][k]
		var t: Vector3 = [dz, dz, dx, dx][k]
		var c: Vector3 = p + n * a
		var i: float = -a
		while i <= a + 0.01:
			_mi(_L._box(Vector3(0.05, h, 0.05)), c + t * i + Vector3(0.0, h * 0.5, 0.0), DEMIR)
			i += 0.5
		var bar: Vector3 = Vector3(0.07, 0.07, a * 2.0) if k < 2 else Vector3(a * 2.0, 0.07, 0.07)
		_mi(_L._box(bar), c + Vector3(0.0, h, 0.0), DEMIR, -EKSEN)


static func _dikilitas(p: Vector3) -> void:
	_k(p, -1.0, Vector3(4.6, 1.3, 4.6), MERMER_K)                 # basamak
	_k(p, 0.3, Vector3(4.0, 2.6, 4.0), MERMER)                    # kabartmalı alt kaide
	_k(p, 2.9, Vector3(4.2, 0.3, 4.2), MERMER_K)
	for sx in [-1.0, 1.0]:                                        # dört bronz küp
		for sz in [-1.0, 1.0]:
			var o: Vector3 = Vector3(float(sx), 0.0, float(sz)).rotated(Vector3.UP, -EKSEN) * 1.3
			_k(p + o, 3.2, Vector3(0.7, 0.7, 0.7), BRONZ)
	_k(p, 3.9, Vector3(3.2, 2.4, 3.2), MERMER)                    # üst kaide
	_k(p, 6.3, Vector3(3.3, 0.25, 3.3), MERMER_K)
	_kare_koni(p, 6.55, 2.4, 1.55, 19.6, GRANIT)                   # gövde
	_kare_koni(p, 26.15, 1.55, 0.05, 1.4, GRANIT)                  # piramidion
	for k in 4:                                                    # hiyeroglif bantları (yüz ortasında koyu şerit)
		var n: Vector3 = Vector3(1.0, 0.0, 0.0).rotated(Vector3.UP, -EKSEN + float(k) * PI * 0.5)
		for j in 6:
			var y: float = 8.0 + float(j) * 3.0
			var half: float = (2.4 - (2.4 - 1.55) * (y - 6.55) / 19.6) * 0.5
			_mi(_L._box(Vector3(0.5, 2.2, 0.04)), p + n * (half + 0.01) + Vector3(0.0, y, 0.0), GRANIT.darkened(0.35),
				-EKSEN + float(k) * PI * 0.5 + PI * 0.5)
	_korkuluk(p, 4.2, 1.1)


static func _yilanli(p: Vector3) -> void:
	_k(p, 0.0, Vector3(5.6, 0.04, 5.6), ZEMIN_K.darkened(0.35))    # çukur zemini (eski kot hissi)
	for k in 4:                                                    # çukurun alçak taş bordürü
		var n: Vector3 = Vector3(1.0, 0.0, 0.0).rotated(Vector3.UP, -EKSEN + float(k) * PI * 0.5)
		_mi(_L._box(Vector3(0.4, 0.5, 6.4)), p + n * 3.0 + Vector3(0.0, 0.25, 0.0), ZEMIN_K, -EKSEN + float(k) * PI * 0.5)
	_k(p, 0.0, Vector3(1.4, 0.5, 1.4), KABA_TAS)
	for i in 22:                                                   # üç yılan sarmalı
		for s in 3:
			var a: float = float(i) * 0.55 + float(s) * TAU / 3.0
			var o: Vector3 = Vector3(cos(a), 0.0, sin(a)) * 0.22
			_mi(_L._cyl(0.17, 0.19, 0.3, 8), p + o + Vector3(0.0, 0.65 + float(i) * 0.24, 0.0), BRONZ)
	_korkuluk(p, 3.2, 1.0)


static func _orme(p: Vector3) -> void:
	_k(p, -1.0, Vector3(4.6, 3.4, 4.6), KABA_TAS.darkened(0.08))
	var y: float = 2.4
	var s: float = 3.4
	var i: int = 0
	while y < 32.0:                                                # kaba örgü: dizi dizi hafif kaçık bloklar
		var hs: float = 1.6
		var j: float = 0.05 if i % 2 == 0 else -0.05
		_k(p + Vector3(j, 0.0, -j), y, Vector3(s, hs, s), KABA_TAS if i % 3 != 1 else KABA_TAS.darkened(0.1))
		y += hs
		s = maxf(1.5, s - 0.1)
		i += 1
	_kare_koni(p, y, s, 0.05, 1.6, KABA_TAS)
	_korkuluk(p, 3.4, 1.0)


static func _alman_cesmesi(p: Vector3) -> void:
	_mi(_L._cyl(4.6, 4.8, 0.9, 8), p + Vector3(0.0, 0.0, 0.0), MERMER_K, PI / 8.0)                  # basamaklı kaide
	_mi(_L._cyl(4.2, 4.2, 0.4, 8), p + Vector3(0.0, 0.65, 0.0), MERMER, PI / 8.0)
	for k in 8:                                                    # yeşil mermer sütunlar
		var a: float = float(k) * PI * 0.25
		var o: Vector3 = Vector3(cos(a), 0.0, sin(a)) * 3.6
		_mi(_L._cyl(0.24, 0.27, 4.4, 10), p + o + Vector3(0.0, 0.85 + 2.2, 0.0), YESIL_M)
		_mi(_L._box(Vector3(0.7, 0.35, 0.7)), p + o + Vector3(0.0, 5.2, 0.0), MERMER, -a)        # başlık
	_mi(_L._cyl(4.1, 4.1, 1.5, 8), p + Vector3(0.0, 6.1, 0.0), MERMER, PI / 8.0)                    # kemer kuşağı
	_mi(_L._cyl(4.25, 4.25, 0.2, 8), p + Vector3(0.0, 6.95, 0.0), ALTIN, PI / 8.0)                  # yaldız silme
	var d: SphereMesh = _L._dome(3.8)
	_mi(d, p + Vector3(0.0, 7.05, 0.0), BAKIR)
	_mi(_L._cyl(0.06, 0.18, 1.4, 8), p + Vector3(0.0, 11.5, 0.0), ALTIN)
	_mi(_L._cyl(1.5, 1.6, 0.9, 12), p + Vector3(0.0, 1.3, 0.0), MERMER_K)                          # içte musluk taşı
	_mi(_L._cyl(0.35, 0.5, 1.6, 8), p + Vector3(0.0, 2.3, 0.0), YESIL_M)
