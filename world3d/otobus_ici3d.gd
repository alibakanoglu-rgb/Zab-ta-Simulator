extends Node3D
# v95 Ö2b: Cadde otobüsünün içi (world/otobus_hatti.gd ile binilen otobüs). dolmus_ici3d.gd ile aynı düzen:
# yalnız binilen otobüste, içeriden kamera açıkken çizilir; dış gövde ve otobus_kapi3d siluetleri o araçta gizlenir.
#  * Alçak tabanlı belediye otobüsü: gri kaymaz döşeme, sarı dikey direkler, tavan boruları + askı kayışları,
#    mavi plastik koltuklar (sol ikili sıralar, sağda kapılar arası), orta kapı karşısında tekerlekli sandalye alanı,
#    arkada basamaklı yüksek bölüm, şoför kabini (cam bölme), ön kapıda kart okuyucu (yeşil ışık), kırmızı durak
#    düğmeleri, ön üstte turuncu LED "SONRAKİ DURAK" yazısı (durak isteğinde "DURACAK" yanar), parodi reklam şeridi.
#  * Oyuncu orta kapının önünde ayakta, kayışa tutunur (kendi gövdesi ve kaldırdığı kolu görünür).
#  * Ayakta yolcular: saat 07-10 ve 17-20 arası tıklım tıklım, diğer saatlerde seyrek; frenle öne-arkaya sallanırlar.
#  * Durakta kapılar (sağ yan, ön ve orta) içeriden açılır; şoför ara sıra "Arkaya doğru ilerleyelim!" der.
#  * V: içeriden ↔ dışarıdan kamera.
# Yerel eksenler otobüs gövdesiyle aynı (world3d/vehicle_mesh.gd bus): x sağ, y yukarı (yol 0), -z ileri.
# KAPATMA: ENABLED = false → eski görünüm (yolculuk dışarıdan kamerayla).

const ENABLED: bool = true
const DEFAULT_IN: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const AY = preload("res://world3d/arac_yolcu3d.gd")   # v133 F1b-2c: şoför ve yolcular iskeletli model (AY.ENABLED kapatır)
const TR = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const FLOOR: float = 0.36
const CEIL: float = 2.62
const HX: float = 1.2
const ZF: float = -5.9
const ZB: float = 5.9
const WIN0: float = 1.2
const REAR_Z: float = 3.5                   # arka yüksek bölüm başlangıcı
const REAR_UP: float = 0.26
const DOORS: Array = [-5.25, 0.95]          # otobus_kapi3d ile aynı (ön, orta)
const DHALF: float = 0.62
const LEFT_DOOR: bool = true                # v109 Ö2d: durak solda kalırsa orta kapı solda açılır (otobus_kapi3d face ile aynı); false → hep sağ
const ME: Vector3 = Vector3(0.35, 0.0, -0.35)   # oyuncu: orta kapının önünde ayakta
const N_STAND: int = 14
const SOZ: Array = ["Şoför: \"Arkaya doğru ilerleyelim, arkası bomboş!\" Arkası bomboş değil.",
	"Şoför: \"Kapıdan uzaklaşalım arkadaşlar, kapı kapanmıyor!\"",
	"Biri telefonda hoparlörle konuşuyor. Bütün otobüs teyzesinin tansiyonunu öğrendi.",
	"Fren! Ayaktakiler topluca öne eğildi, sonra hep beraber \"Ooo\" dedi.",
	"Arka sıradaki genç kulaklıksız müzik dinliyor. Kimse bir şey diyemiyor.",
	"Teyze koltuğu poşetiyle tutmuş. Poşet oturuyor, sen ayaktasın."]
const ADS: Array = ["TRENDOŞ · Kargo yarın kapında", "DOYURGAN · Gece yarısı lahmacun", "TURKCEL · 4.5G'den 5G'ye bir adım", "CIVIL · Kuşa çevir"]

var _wd = null
var _root: Node3D
var _mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _led_mat: StandardMaterial3D
var _light: OmniLight3D
var _standers: Array = []                   # [Node3D, taban konum]
var _doors: Array = []                      # [Node3D ön kanat, Node3D arka kanat, kapı z]
var _led: Label3D
var _reader: MeshInstance3D
var _in: bool = DEFAULT_IN
var _was_riding: bool = false
var _prev_vy: float = 0.0
var _prev_speed: float = 0.0
var _lean: float = 0.0
var _t: float = 0.0
var _ay = AY.new()
var _sofor: Dictionary = {}                  # v133: model şoför (boşsa kutu şoför)
var _sur_vy: float = 0.0
var _soz_t: float = 25.0
var _door_k: float = 0.0
var _ldoors: Array = []                     # v109: sol orta kapı kanatları [ön, arka, z]
var _door_l: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 95
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat = StandardMaterial3D.new()
	_glass_mat.albedo_color = Color(0.5, 0.62, 0.7, 0.12)
	_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.albedo_color = Color(0.95, 0.97, 1.0)
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(0.9, 0.95, 1.0)
	_lamp_mat.emission_energy_multiplier = 0.4
	_led_mat = StandardMaterial3D.new()
	_led_mat.albedo_color = Color(0.2, 0.9, 0.3)
	_led_mat.emission_enabled = true
	_led_mat.emission = Color(0.2, 1.0, 0.3)
	_led_mat.emission_energy_multiplier = 1.5
	_root = Node3D.new()
	_root.name = "OtobusIci"
	_root.visible = false
	add_child(_root)
	_build()


func _c(r: float, g: float, b: float) -> Color:
	return Color(r, g, b, 1.0)


func _lb(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col: Color) -> void:
	VM.box(st, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), col)


func _new_st() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


func _mesh(parent: Node3D, st: SurfaceTool, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _floor_at(z: float) -> float:
	return FLOOR + (REAR_UP if z > REAR_Z else 0.0)


# v109: sol duvar parçaları (LEFT_DOOR ise orta kapı boşluğu).
func _left_segs() -> Array:
	if not LEFT_DOOR:
		return [[ZF, ZB]]
	return [[ZF, float(DOORS[1]) - DHALF], [float(DOORS[1]) + DHALF, ZB]]


# v109: durak aracın hangi yanında? +1 sağ, -1 sol (otobus_kapi3d ile aynı hesap).
func _stop_face(xf: Transform3D) -> float:
	var v: Dictionary = _veh()
	var si: int = int(v.get("bus_at", -1))
	var oh = _oh()
	if si < 0 or si >= oh.stops.size():
		return 1.0
	var sp: Vector3 = _wd.p3(Vector2(oh.stops[si]["p"]), 0.0)
	return 1.0 if (xf.affine_inverse() * sp).x >= 0.0 else -1.0


func _in_door(z: float) -> bool:
	for dz in DOORS:
		if absf(z - float(dz)) < DHALF + 0.25:
			return true
	return false


# Plastik koltuk (ileri bakar).
func _seat(st: SurfaceTool, x: float, z: float, w: float) -> void:
	var f: float = _floor_at(z)
	var blue: Color = _c(0.12, 0.3, 0.6)
	_lb(st, x - 0.04, f, z - 0.04, x + 0.04, f + 0.4, z + 0.04, _c(0.55, 0.56, 0.58))           # ayak
	_lb(st, x - w * 0.5, f + 0.4, z - 0.22, x + w * 0.5, f + 0.48, z + 0.2, blue)               # oturak
	_lb(st, x - w * 0.5, f + 0.48, z + 0.16, x + w * 0.5, f + 1.12, z + 0.22, blue)             # sırt
	_lb(st, x - 0.03, f + 1.12, z + 0.15, x + 0.03, f + 1.22, z + 0.23, _c(0.9, 0.78, 0.1))     # tutamak


func _sitter(st: SurfaceTool, at: Vector3, shirt: Color, hair: Color, kind: int) -> void:
	var skin: Color = [_c(0.86, 0.66, 0.5), _c(0.72, 0.52, 0.38), _c(0.92, 0.74, 0.6)][kind % 3]
	var trou: Color = [_c(0.2, 0.22, 0.28), _c(0.3, 0.26, 0.2), _c(0.15, 0.15, 0.17)][(kind >> 2) % 3]
	VM.box(st, at + Vector3(0, 0.98, 0.06), Vector3(0.4, 0.55, 0.24), shirt)
	VM.box(st, at + Vector3(0, 0.62, -0.13), Vector3(0.36, 0.14, 0.4), trou)
	VM.box(st, at + Vector3(0, 0.3, -0.33), Vector3(0.32, 0.5, 0.14), trou)
	VM.box(st, at + Vector3(0, 1.38, 0.06), Vector3(0.22, 0.24, 0.22), skin)
	VM.box(st, at + Vector3(0, 1.52, 0.08), Vector3(0.23, 0.08, 0.23), hair)
	match kind % 4:
		0:
			VM.box(st, at + Vector3(0, 1.0, -0.26), Vector3(0.08, 0.14, 0.02), _c(0.08, 0.08, 0.1))      # telefon
		1:
			VM.box(st, at + Vector3(0, 1.43, 0.07), Vector3(0.27, 0.3, 0.27), [_c(0.55, 0.2, 0.3), _c(0.25, 0.35, 0.55)][kind % 2])
			VM.box(st, at + Vector3(0, 0.8, -0.3), Vector3(0.3, 0.22, 0.16), _c(0.95, 0.95, 0.93))       # poşet
		2:
			VM.box(st, at + Vector3(0.13, 1.38, 0.0), Vector3(0.04, 0.12, 0.08), _c(0.9, 0.9, 0.9))      # kulaklık
		_:
			pass


# Ayakta yolcu (yerel taban 0, -z'ye bakar); arm: kayışa uzanan kol.
func _stander_mesh(shirt: Color, skin: Color, hair: Color, kind: int, head: bool) -> ArrayMesh:
	var st: SurfaceTool = _new_st()
	VM.box(st, Vector3(0, 0.45, 0), Vector3(0.3, 0.9, 0.2), [_c(0.2, 0.22, 0.28), _c(0.3, 0.26, 0.2), _c(0.12, 0.12, 0.14)][kind % 3])
	VM.box(st, Vector3(0, 0.03, -0.04), Vector3(0.3, 0.06, 0.26), _c(0.07, 0.07, 0.07))
	VM.box(st, Vector3(0, 1.18, 0), Vector3(0.4, 0.58, 0.24), shirt)
	VM.box(st, Vector3(0.18, 1.62, 0), Vector3(0.08, 0.5, 0.08), shirt)                  # sağ kol yukarıda
	VM.box(st, Vector3(-0.23, 1.1, 0), Vector3(0.08, 0.48, 0.08), shirt)                 # sol kol aşağıda
	if head:
		VM.box(st, Vector3(0, 1.6, 0), Vector3(0.21, 0.24, 0.21), skin)
		VM.box(st, Vector3(0, 1.74, 0.01), Vector3(0.22, 0.07, 0.22), hair)
		if kind % 5 == 1:
			VM.box(st, Vector3(0, 1.64, 0.01), Vector3(0.26, 0.3, 0.26), _c(0.4, 0.25, 0.45))   # başörtüsü
		if kind % 5 == 3:
			VM.box(st, Vector3(0, 1.2, 0.18), Vector3(0.3, 0.4, 0.14), _c(0.2, 0.3, 0.2))       # sırt çantası
		if kind % 5 == 4:
			VM.box(st, Vector3(-0.3, 0.75, 0), Vector3(0.16, 0.26, 0.1), _c(0.95, 0.95, 0.93))   # poşet
	return st.commit()


# v133: oturan yolcu — önce iskeletli model (kalça oturak üstünde, sırtlığa yakın), olmazsa eski kutu kişi.
func _yolcu(st: SurfaceTool, at: Vector3, shirt: Color, hair: Color, n: int) -> void:
	if _ay.oturt(_root, n, Vector3(at.x, at.y + 0.54, at.z + 0.06), 0.0, -1.0 if at.x < 0.0 else 1.0):
		return
	_sitter(st, at, shirt, hair, n)


func _build() -> void:
	var st: SurfaceTool = _new_st()
	var wall: Color = _c(0.82, 0.82, 0.8)
	var grey: Color = _c(0.45, 0.46, 0.48)
	var dark: Color = _c(0.12, 0.12, 0.13)
	var yellow: Color = _c(0.92, 0.78, 0.1)
	# döşeme (arka bölüm basamaklı)
	_lb(st, -HX, FLOOR - 0.04, ZF, HX, FLOOR, REAR_Z, _c(0.32, 0.34, 0.35))
	_lb(st, -HX, FLOOR, REAR_Z, HX, FLOOR + REAR_UP, ZB, _c(0.3, 0.32, 0.33))
	_lb(st, -HX, FLOOR + REAR_UP - 0.01, REAR_Z - 0.03, HX, FLOOR + REAR_UP + 0.005, REAR_Z + 0.05, yellow)   # basamak kenarı
	for dz in DOORS:                                                                                     # kapı önü sarı şerit
		_lb(st, HX - 0.55, FLOOR, float(dz) - DHALF, HX - 0.5, FLOOR + 0.005, float(dz) + DHALF, yellow)
	# yan duvarlar (sağda kapı boşlukları; kapı kanatları ayrı düğüm). v109: solda da orta kapı boşluğu
	var lsegs: Array = _left_segs()
	for ls in lsegs:
		_lb(st, -HX - 0.04, FLOOR, float(ls[0]), -HX, WIN0, float(ls[1]), wall)
	if LEFT_DOOR:
		var d1: float = float(DOORS[1])
		_lb(st, -HX - 0.04, 2.36, d1 - DHALF, -HX, CEIL, d1 + DHALF, wall)
		_lb(st, -HX + 0.5, FLOOR, d1 - DHALF, -HX + 0.55, FLOOR + 0.005, d1 + DHALF, yellow)
	var segs: Array = [[ZF, float(DOORS[0]) - DHALF], [float(DOORS[0]) + DHALF, float(DOORS[1]) - DHALF], [float(DOORS[1]) + DHALF, ZB]]
	for sg in segs:
		_lb(st, HX, FLOOR, float(sg[0]), HX + 0.04, WIN0, float(sg[1]), wall)
		_lb(st, HX, CEIL - 0.06, float(sg[0]), HX + 0.04, CEIL, float(sg[1]), wall)
	for dz2 in DOORS:
		_lb(st, HX, 2.36, float(dz2) - DHALF, HX + 0.04, CEIL, float(dz2) + DHALF, wall)              # kapı üstü
	# pencere dikmeleri (dış gövdeyle aynı aralık)
	for i in 7:
		var pz: float = -5.0 + float(i) * 1.7
		for sx in [-1.0, 1.0]:
			if float(sx) > 0.0 and _in_door(pz):
				continue
			if float(sx) < 0.0 and LEFT_DOOR and absf(pz - float(DOORS[1])) < DHALF + 0.25:
				continue
			var xx: float = float(sx) * (HX - 0.03)
			_lb(st, xx - 0.04, WIN0, pz - 0.06, xx + 0.04, CEIL, pz + 0.06, wall)
	# tavan, klima kanalı, reklam şeridi yuvası, arka duvar
	_lb(st, -HX, CEIL, ZF, HX, CEIL + 0.04, ZB, _c(0.88, 0.88, 0.86))
	for sx2 in [-1.0, 1.0]:
		_lb(st, float(sx2) * (HX - 0.18) - 0.18, CEIL - 0.16, ZF + 0.6, float(sx2) * (HX - 0.18) + 0.18, CEIL, ZB, _c(0.8, 0.8, 0.78))
	_lb(st, -HX, FLOOR, ZB, HX, CEIL, ZB + 0.04, wall)
	# şoför kabini: bölme, torpido, direksiyon, ön cam altı
	_lb(st, -HX, FLOOR, ZF - 0.05, HX, 1.15, ZF + 0.4, dark)
	_lb(st, -0.25, FLOOR, -4.45, -0.21, 1.9, -3.95, grey)                                            # kabin arkası direk
	_lb(st, -0.25, FLOOR, -4.45, -HX, 1.2, -4.41, grey)                                              # kabin bölmesi alt
	var wc: Vector3 = Vector3(-0.72, 1.25, ZF + 0.75)
	for k in 14:
		var a: float = float(k) * TAU / 14.0
		VM.box(st, wc + Vector3(cos(a) * 0.24, sin(a) * 0.24 * 0.35, sin(a) * 0.24 * -0.94), Vector3(0.07, 0.05, 0.05), dark)
	# şoför
	var drv: Vector3 = Vector3(-0.72, FLOOR, ZF + 1.15)
	_seat(st, drv.x, drv.z, 0.5)
	_sofor = _ay.sofor(_root, "otobus_soforu", Vector3(drv.x, FLOOR + 0.54, drv.z + 0.08))
	if _sofor.is_empty():
		_sitter(st, drv, _c(0.6, 0.72, 0.85), _c(0.15, 0.12, 0.1), 3)
		VM.box(st, drv + Vector3(0, 1.33, -0.12), Vector3(0.12, 0.03, 0.02), _c(0.1, 0.08, 0.06))           # bıyık
	# kart okuyucu (ön kapı yanında)
	_lb(st, 0.42, FLOOR, -4.42, 0.48, 1.9, -4.36, yellow)
	_lb(st, 0.36, 1.02, -4.48, 0.54, 1.26, -4.32, _c(0.2, 0.2, 0.22))
	# dikey sarı direkler, tavan boruları, kayışlar, kırmızı durak düğmeleri
	for pz2 in [-3.2, -1.6, -0.3, 2.1, 3.3, 4.6]:
		for px in [-0.32, 0.5]:
			if px > 0.0 and _in_door(float(pz2)):
				continue
			var fb: float = _floor_at(float(pz2))
			_lb(st, float(px) - 0.025, fb, float(pz2) - 0.025, float(px) + 0.025, CEIL, float(pz2) + 0.025, yellow)
			_lb(st, float(px) - 0.04, 1.35, float(pz2) - 0.035, float(px) + 0.04, 1.43, float(pz2) + 0.035, _c(0.85, 0.1, 0.1))
	for rx in [-0.32, 0.5]:
		_lb(st, float(rx) - 0.02, CEIL - 0.22, -4.0, float(rx) + 0.02, CEIL - 0.18, 5.6, _c(0.75, 0.75, 0.78))
		var hz: float = -3.6
		while hz < 3.3:
			_lb(st, float(rx) - 0.01, CEIL - 0.48, hz - 0.01, float(rx) + 0.01, CEIL - 0.2, hz + 0.01, _c(0.2, 0.2, 0.22))
			_lb(st, float(rx) - 0.05, CEIL - 0.56, hz - 0.015, float(rx) + 0.05, CEIL - 0.46, hz + 0.015, _c(0.2, 0.2, 0.22))
			hz += 0.55
	# koltuklar: sol ikili sıralar; orta kapı karşısında tekerlekli sandalye alanı (katlanır koltuk); sağda kapılar arası
	var shirts: Array = [_c(0.7, 0.2, 0.2), _c(0.2, 0.4, 0.6), _c(0.85, 0.8, 0.7), _c(0.3, 0.5, 0.3), _c(0.5, 0.3, 0.55), _c(0.9, 0.6, 0.2), _c(0.25, 0.25, 0.28)]
	var hairs: Array = [_c(0.1, 0.08, 0.06), _c(0.6, 0.6, 0.6), _c(0.35, 0.22, 0.1), _c(0.08, 0.08, 0.08)]
	var n: int = 0
	var z: float = -3.6
	while z < 5.0:
		if z > -0.3 and z < 2.1:
			z += 0.85
			continue                                                                 # tekerlekli sandalye / bebek arabası alanı
		for sx3 in [-0.95, -0.52]:
			_seat(st, float(sx3), z, 0.42)
			n += 1
			if n % 3 != 0:
				_yolcu(st, Vector3(float(sx3), _floor_at(z), z), shirts[n % 7], hairs[n % 4], n)
		if not _in_door(z) and z > -4.0:
			for sx4 in [0.95, 0.53]:
				_seat(st, float(sx4), z, 0.42)
				n += 1
				if n % 2 == 0:
					_yolcu(st, Vector3(float(sx4), _floor_at(z), z), shirts[n % 7], hairs[n % 4], n)
		z += 0.85
	if LEFT_DOOR:
		_lb(st, -HX, FLOOR + 0.6, -0.28, -HX + 0.08, FLOOR + 0.66, 0.05, grey)                        # yaslanma barı (kapının önü boş)
		_lb(st, -HX + 0.08, FLOOR + 0.6, 1.85, -HX + 0.16, FLOOR + 0.66, 2.08, grey)
		_lb(st, -HX + 0.02, 0.7, -0.25, -HX + 0.03, 1.0, 0.0, _c(0.15, 0.35, 0.7))                    # engelli işareti
	else:
		_lb(st, -HX, FLOOR + 0.6, 0.0, -HX + 0.08, FLOOR + 0.66, 1.9, grey)                          # yaslanma barı
		_lb(st, -HX + 0.02, 0.7, 0.6, -HX + 0.03, 1.0, 1.2, _c(0.15, 0.35, 0.7))                      # engelli işareti
	_mesh(_root, st, _mat)
	# camlar
	var sg2: SurfaceTool = _new_st()
	for ls2 in lsegs:
		_lb(sg2, -HX - 0.02, WIN0, float(ls2[0]), -HX, CEIL - 0.06, float(ls2[1]), _c(1, 1, 1))
	for sg3 in segs:
		_lb(sg2, HX, WIN0, float(sg3[0]), HX + 0.02, CEIL - 0.06, float(sg3[1]), _c(1, 1, 1))
	_lb(sg2, -HX, 1.15, ZF - 0.07, HX, CEIL - 0.3, ZF - 0.05, _c(1, 1, 1))
	_lb(sg2, -0.25, 1.2, -4.45, -HX, 1.9, -4.43, _c(1, 1, 1))                                       # kabin camı
	_mesh(_root, sg2, _glass_mat).sorting_offset = -1.0
	# tavan lambaları
	var sl: SurfaceTool = _new_st()
	for sx5 in [-1.0, 1.0]:
		_lb(sl, float(sx5) * 0.55 - 0.08, CEIL - 0.02, -4.5, float(sx5) * 0.55 + 0.08, CEIL, 5.4, _c(1, 1, 1))
	_mesh(_root, sl, _lamp_mat)
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, CEIL - 0.3, 0.0)
	_light.omni_range = 7.0
	_light.light_energy = 0.0
	_light.shadow_enabled = false
	_root.add_child(_light)
	# kart okuyucu yeşil ışığı
	var rb: BoxMesh = BoxMesh.new()
	rb.size = Vector3(0.1, 0.05, 0.01)
	_reader = MeshInstance3D.new()
	_reader.mesh = rb
	_reader.material_override = _led_mat
	_reader.position = Vector3(0.45, 1.2, -4.49)
	_root.add_child(_reader)
	# ön üstte LED yazı
	var lp: SurfaceTool = _new_st()
	_lb(lp, -0.9, CEIL - 0.42, ZF + 0.55, 0.9, CEIL - 0.18, ZF + 0.6, _c(0.04, 0.04, 0.04))
	_mesh(_root, lp, _mat)
	_led = Label3D.new()
	_led.font = FONT
	_led.font_size = 28
	_led.pixel_size = 0.0035
	_led.modulate = Color(1.0, 0.6, 0.1)
	_led.outline_size = 0
	_led.position = Vector3(0.0, CEIL - 0.3, ZF + 0.62)
	_led.text = ""
	_root.add_child(_led)
	# reklam şeridi (pencere üstü, iki yanda)
	for ai in ADS.size():
		var lab: Label3D = Label3D.new()
		lab.font = FONT
		lab.font_size = 22
		lab.pixel_size = 0.003
		lab.modulate = [Color(1.0, 0.5, 0.15), Color(0.95, 0.3, 0.3), Color(0.3, 0.6, 1.0), Color(0.4, 0.85, 0.5)][ai]
		lab.outline_size = 4
		lab.outline_modulate = Color(1, 1, 1, 0.9)
		var sx6: float = -1.0 if ai % 2 == 0 else 1.0
		lab.position = Vector3(sx6 * (HX - 0.36), CEIL - 0.12, -2.5 + float(ai) * 2.2)
		lab.rotation = Vector3(0.0, -sx6 * PI * 0.5, 0.0)
		_root.add_child(lab)
		lab.text = ADS[ai]
	# kapı kanatları (sağ yan; içeriden kayar)
	for dz3 in DOORS:
		var pair: Array = []
		for side in [-1.0, 1.0]:
			var dn: Node3D = Node3D.new()
			_root.add_child(dn)
			var ds: SurfaceTool = _new_st()
			_lb(ds, HX - 0.02, FLOOR + 0.02, -DHALF * 0.5, HX + 0.02, 2.34, DHALF * 0.5, _c(0.85, 0.85, 0.83))
			_lb(ds, HX - 0.025, 0.9, -DHALF * 0.4, HX + 0.025, 2.2, DHALF * 0.4, _c(0.4, 0.5, 0.55))   # kanat camı (koyu)
			_lb(ds, HX - 0.06, 1.0, -0.02, HX - 0.03, 1.8, 0.02, _c(0.9, 0.78, 0.1))
			_mesh(dn, ds, _mat)
			dn.position = Vector3(0.0, 0.0, float(dz3) + float(side) * DHALF * 0.5)
			pair.append(dn)
		pair.append(float(dz3))
		_doors.append(pair)
	if LEFT_DOOR:                                   # v109: sol orta kapı kanatları
		for side2 in [-1.0, 1.0]:
			var dl: Node3D = Node3D.new()
			_root.add_child(dl)
			var dsl: SurfaceTool = _new_st()
			_lb(dsl, -HX - 0.02, FLOOR + 0.02, -DHALF * 0.5, -HX + 0.02, 2.34, DHALF * 0.5, _c(0.85, 0.85, 0.83))
			_lb(dsl, -HX - 0.025, 0.9, -DHALF * 0.4, -HX + 0.025, 2.2, DHALF * 0.4, _c(0.4, 0.5, 0.55))
			_lb(dsl, -HX + 0.03, 1.0, -0.02, -HX + 0.06, 1.8, 0.02, _c(0.9, 0.78, 0.1))
			_mesh(dl, dsl, _mat)
			dl.position = Vector3(0.0, 0.0, float(DOORS[1]) + float(side2) * DHALF * 0.5)
			_ldoors.append(dl)
		_ldoors.append(float(DOORS[1]))
	# oyuncu (başsız, kolu kayışta) + ayaktaki yolcular
	var me_n: MeshInstance3D = MeshInstance3D.new()
	me_n.mesh = _stander_mesh(_c(0.16, 0.2, 0.34), _c(0.8, 0.6, 0.45), _c(0.1, 0.1, 0.1), 2, false)
	me_n.material_override = _mat
	me_n.position = Vector3(ME.x, FLOOR, ME.z)
	_root.add_child(me_n)
	var spots: Array = [Vector3(0.1, 0, -3.0), Vector3(0.5, 0, -2.4), Vector3(0.0, 0, -1.9), Vector3(0.2, 0, -1.3),
		Vector3(-0.1, 0, 0.3), Vector3(-0.6, 0, 0.8), Vector3(0.1, 0, 1.3), Vector3(-0.7, 0, 1.6), Vector3(-0.1, 0, 2.3),
		Vector3(0.05, 0, 2.7), Vector3(0.0, 0, -3.7), Vector3(0.6, 0, -4.15), Vector3(-0.15, 0, -0.9), Vector3(0.0, 0, 3.0)]
	for i2 in N_STAND:
		var sn: MeshInstance3D = MeshInstance3D.new()
		var kk: int = (i2 * 7 + 3) % 11
		sn.mesh = _stander_mesh(shirts[(i2 * 3) % 7], [_c(0.86, 0.66, 0.5), _c(0.72, 0.52, 0.38), _c(0.92, 0.74, 0.6)][i2 % 3], hairs[i2 % 4], kk, true)
		sn.material_override = _mat
		var sp: Vector3 = spots[i2]
		sp.y = _floor_at(sp.z)
		sn.position = sp
		sn.rotation = Vector3(0.0, float((i2 * 53) % 360) * PI / 180.0 * 0.6 - 0.9, 0.0)
		_root.add_child(sn)
		if _ay.ayakta(sn, i2, 2.35):
			sn.mesh = null                                                          # v133: kutu yerine model (sallanma tutucuda)
		_standers.append([sn, sp, sn.rotation.y])


func _oh():
	return _wd.main.otobus


func _veh() -> Dictionary:
	return _oh()._veh


func _riding() -> bool:
	return ENABLED and _wd != null and bool(_oh().riding) and not _veh().is_empty()


func _xf() -> Transform3D:
	var pose: Array = _wd.main.traffic.pose_of(_veh())
	var w: Vector3 = _wd.p3(pose[0], 0.0)
	return Transform3D(TR.tilt(w, _wd.yaw_of(pose[1]), 2.0), w)


func _veh_yaw() -> float:
	var pose: Array = _wd.main.traffic.pose_of(_veh())
	return _wd.yaw_of(pose[1])


func cam_on() -> bool:
	return _in and _riding()


func hidden_vehicle() -> Dictionary:
	if not cam_on():
		return {}
	return _veh()


func toggle_cam() -> String:
	_in = not _in
	_wd.yaw = _veh_yaw()
	if _in:
		_wd.pitch = 0.55
		_prev_vy = _wd.yaw
		return "İçeriden bakış (V: dışarıdan)"
	return "Dışarıdan bakış (V: içeriden)"


func camera(cam: Camera3D) -> void:
	var xf: Transform3D = _xf()
	var vy: float = _veh_yaw()
	_wd.yaw += wrapf(vy - _prev_vy, -PI, PI)
	_prev_vy = vy
	var head: Vector3 = xf * Vector3(ME.x + sin(_t * 1.9) * 0.015, FLOOR + 1.62, ME.z + _lean * 0.08)
	var look: Vector3 = Basis(Vector3.UP, float(_wd.yaw)) * (Basis(Vector3.RIGHT, -(float(_wd.pitch) - 0.5) * 0.9) * Vector3(0.0, 0.0, -1.0))
	cam.global_position = head
	cam.look_at(head + look, Vector3.UP)


func _rush() -> bool:
	var RITIM = preload("res://world3d/sehir_ritmi3d.gd")      # v200 D10: saat tablosu (hafta sonu sabahı sakin)
	if RITIM.ENABLED:
		return RITIM.yogun_saat()
	var h: float = Game.hour()
	return (h >= 7.0 and h < 10.0) or (h >= 17.0 and h < 20.0)


func _process(delta: float) -> void:
	if _root == null:
		return
	var riding: bool = _riding()
	if riding and not _was_riding:
		_in = DEFAULT_IN
		_wd.yaw = _veh_yaw()
		_wd.pitch = 0.55
		_prev_vy = _wd.yaw
		_sur_vy = _veh_yaw()
		_soz_t = _rng.randf_range(15.0, 30.0)
		var many: int = N_STAND if _rush() else 5
		for i in _standers.size():
			(_standers[i][0] as Node3D).visible = i < many
		if _in:
			_wd.main._on_toast("Otobüsün içindesin, kayışa tutundun. Fareyle etrafa bak, V ile dışarıdan kamera." + (" İş çıkışı: tıklım tıklım." if _rush() else ""))
	_was_riding = riding
	if not riding or not _in:
		_root.visible = false
		return
	_root.visible = true
	_t += delta
	_root.global_transform = _xf()
	var nk: float = float(_wd.night_k)
	_lamp_mat.emission_energy_multiplier = 0.4 + 1.8 * nk
	_light.light_energy = 1.0 * nk
	# fren / kalkış: ayaktakiler öne-arkaya eğilir
	var v: Dictionary = _veh()
	var spd: float = float(v.get("speed", 0.0))
	if float(v.get("hold", 0.0)) > 0.0:
		spd = 0.0
	var acc: float = (spd - _prev_speed) / maxf(delta, 0.001)
	_prev_speed = spd
	_lean = lerpf(_lean, clampf(-acc / 120.0, -1.0, 1.0), clampf(delta * 3.0, 0.0, 1.0))
	for i2 in _standers.size():
		var e: Array = _standers[i2]
		var sn: Node3D = e[0]
		if not sn.visible:
			continue
		sn.rotation = Vector3(_lean * 0.12 + sin(_t * 1.5 + float(i2)) * 0.02, float(e[2]), sin(_t * 1.9 + float(i2) * 0.7) * 0.035)
	# v133: model şoför direksiyonu dönüş hızıyla çevirir, yolcular kipine göre kıpırdar
	if not _sofor.is_empty():
		var vy2: float = _veh_yaw()
		var rate: float = wrapf(vy2 - _sur_vy, -PI, PI) / maxf(delta, 0.001)
		_sur_vy = vy2
		_sofor["dir"] = lerpf(float(_sofor.get("dir", 0.0)), clampf(-rate * 1.5, -1.0, 1.0), clampf(delta * 4.0, 0.0, 1.0))
	_ay.guncelle(_t)
	# kapılar: durakta açık (kanatlar dışa çıkıp yana kayar)
	var open: bool = float(v.get("hold", 0.0)) > 0.0 and int(v.get("bus_at", -1)) >= 0
	var face: float = _stop_face(_root.global_transform) if open and LEFT_DOOR else 1.0
	_door_k = move_toward(_door_k, 1.0 if open and face > 0.0 else 0.0, delta / 0.6)
	_door_l = move_toward(_door_l, 1.0 if open and face < 0.0 else 0.0, delta / 0.6)
	if _ldoors.size() == 3:
		var lz: float = float(_ldoors[2])
		for s2 in 2:
			var dln: Node3D = _ldoors[s2]
			var sg2: float = -1.0 if s2 == 0 else 1.0
			dln.position = Vector3(-minf(_door_l * 2.0, 1.0) * 0.12, 0.0, lz + sg2 * DHALF * 0.5 + sg2 * maxf(_door_l * 2.0 - 1.0, 0.0) * DHALF * 0.85)
	for d in _doors:
		var dz: float = float(d[2])
		for s in 2:
			var dn: Node3D = d[s]
			var sg: float = -1.0 if s == 0 else 1.0
			dn.position = Vector3(minf(_door_k * 2.0, 1.0) * 0.12, 0.0, dz + sg * DHALF * 0.5 + sg * maxf(_door_k * 2.0 - 1.0, 0.0) * DHALF * 0.85)
	# LED: sıradaki durak / duracak
	var oh = _oh()
	var ni: int = oh._next_stop(v)
	var nm: String = String(oh.stops[ni]["name"]).to_upper() if ni >= 0 and ni < oh.stops.size() else "—"
	if open and int(v.get("bus_at", -1)) < oh.stops.size():
		nm = String(oh.stops[int(v["bus_at"])]["name"]).to_upper()
		_led.text = nm
	elif bool(oh._req):
		_led.text = "DURACAK · " + nm if int(_t * 2.0) % 2 == 0 else "SONRAKİ: " + nm
	else:
		_led.text = "SONRAKİ: " + nm
	_reader.visible = open or int(_t * 1.3) % 4 != 0
	# şoför ve yolcu lafları
	_soz_t -= delta
	if _soz_t <= 0.0:
		_soz_t = _rng.randf_range(30.0, 55.0)
		_wd.main._on_toast(SOZ[_rng.randi() % SOZ.size()])
