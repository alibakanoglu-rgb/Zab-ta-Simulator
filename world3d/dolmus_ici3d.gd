extends Node3D
# v94 Ö2: Dolmuşun içi. Yalnız oyuncunun bindiği dolmuşta, içeriden kamera açıkken çizilir.
#  * Kabuk: kauçuk döşeme, alçak tavan + floresan şerit, pencere bandı (dışarısı camdan görünür), direkler,
#    sürgülü kapı (sağda), ön cam, torpido, direksiyon.
#  * Şoför (bıyıklı, elleri direksiyonda), dikiz aynasında sallanan tespih + nazar boncuğu, torpidoda radyo
#    (parodi istasyon adları kayar), şoförün yanında iki yolcu, arkaya bakan ilk sıra, kapı yanında tavandaki
#    tutamağa tutunup sallanan ayaktaki yolcular, en arka sıra dolu.
#  * Oyuncu ikinci sırada oturur (kendi gövdesi ve dizleri görünür, başı yok: kamera orada).
#  * Para elden ele: bindiğinde ve ara sıra arkadan gelen para yolcuların elinden geçerek şoföre ulaşır.
#  * V: içeriden kamera (oyuncunun koltuğu, fareyle etrafa bak) ↔ dışarıdan kamera. İçerideyken dış gövde gizli.
# Yerel eksenler dolmuş gövdesiyle aynı (world3d/vehicle_mesh.gd dolmus): x sağ, y yukarı (yol 0), -z ileri.
# KAPATMA: ENABLED = false → eski görünüm (yolculuk dışarıdan kamerayla).

const ENABLED: bool = true
const DEFAULT_IN: bool = true              # binince içeriden kamerayla başla
const VM = preload("res://world3d/vehicle_mesh.gd")
const AY = preload("res://world3d/arac_yolcu3d.gd")   # v133 F1b-2c: şoför ve yolcular iskeletli model (AY.ENABLED kapatır)
const TR = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const FLOOR: float = 0.42
const CEIL: float = 2.2
const HX: float = 0.94
const ZF: float = -1.95                     # torpido / ön cam
const ZB: float = 2.62                      # arka kapı
const WIN0: float = 1.45
const SEAT_X: Array = [-0.62, -0.18]
const ME: Vector3 = Vector3(-0.18, 0.0, 0.45)   # oyuncunun koltuğu (2. sıra, koridor yanı)
const RADYO: Array = ["ARABESK FM · Batsın bu dünyaaa", "TRAFİK RADYO · E-5 kilit, sahil yolu kilit, umut kilit",
	"HABER · Dolar sabit, biz sabit değiliz", "TÜRKÜ FM · Uzun ince bir yoldayım (dolmuş hattı)",
	"POP 90 · Şımarık, şımarık, ah ah", "MAÇ ÖZETİ · Hakem yine bizi gördü, golü görmedi"]
const PARA: Array = ["Arkadan para geldi: \"İki tam bir öğrenci!\" Elden ele şoföre vardı.",
	"Arka sıradan uzatılan 200'lük elden ele geçti. Şoför: \"Bozuk yok mu abla?\" Yok.",
	"\"Şoför bey, üstünü arkaya!\" Üst elden ele geri geldi, 5 lira yolda kayboldu.",
	"Para senin elinden de geçti. Zabıta olarak denetledin: sahte değil."]

var _wd = null
var _root: Node3D
var _mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _light: OmniLight3D
var _tespih: Node3D
var _standers: Array = []
var _note: Node3D
var _radio: Label3D
var _in: bool = DEFAULT_IN
var _was_riding: bool = false
var _prev_vy: float = 0.0
var _t: float = 0.0
var _pass_t: float = -1.0                   # para animasyonu (sn, <0 yok)
var _next_pass: float = 40.0
var _radio_i: int = 0
var _radio_t: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _ay = AY.new()
var _sofor: Dictionary = {}                  # v133: model şoför (boşsa kutu şoför)


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 94
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat = StandardMaterial3D.new()
	_glass_mat.albedo_color = Color(0.5, 0.62, 0.7, 0.14)
	_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass_mat.roughness = 0.1
	_glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.albedo_color = Color(0.95, 0.97, 1.0)
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(0.9, 0.95, 1.0)
	_lamp_mat.emission_energy_multiplier = 0.3
	_root = Node3D.new()
	_root.name = "DolmusIci"
	_root.visible = false
	add_child(_root)
	_build()


func _c(r: float, g: float, b: float) -> Color:
	return Color(r, g, b, 1.0)


func _lb(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col: Color) -> void:
	VM.box(st, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), col)


func _mesh(parent: Node3D, st: SurfaceTool, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _new_st() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


# Koltuk: f = -1 ileri (-z) bakar, +1 arkaya bakar.
func _seat(st: SurfaceTool, x: float, z: float, f: float, w: float) -> void:
	var fab: Color = _c(0.14, 0.17, 0.3)
	var frame: Color = _c(0.25, 0.25, 0.27)
	_lb(st, x - w * 0.5, FLOOR, z - 0.18, x + w * 0.5, FLOOR + 0.36, z + 0.18, frame)              # ayak / kasa
	_lb(st, x - w * 0.5, FLOOR + 0.36, z - 0.22, x + w * 0.5, FLOOR + 0.46, z + 0.22, fab)          # oturak
	var bz: float = z + 0.22 * -f
	_lb(st, x - w * 0.5, FLOOR + 0.46, bz - 0.05, x + w * 0.5, FLOOR + 1.05, bz + 0.05, fab)        # sırtlık
	_lb(st, x - w * 0.5 + 0.06, FLOOR + 0.98, bz - 0.06, x + w * 0.5 - 0.06, FLOOR + 1.02, bz + 0.06, _c(0.85, 0.85, 0.82))   # kılıf şeridi


# Oturan yolcu (vapur_salon3d ile aynı çizim, yöne göre). at.y = döşeme. head = false: kamera başında (oyuncu).
func _sitter(st: SurfaceTool, at: Vector3, f: float, shirt: Color, hair: Color, kind: int, head: bool) -> void:
	var skin: Color = [_c(0.86, 0.66, 0.5), _c(0.72, 0.52, 0.38), _c(0.92, 0.74, 0.6)][kind % 3]
	var trou: Color = [_c(0.2, 0.22, 0.28), _c(0.3, 0.26, 0.2), _c(0.15, 0.15, 0.17)][(kind >> 2) % 3]
	var k: float = -f                                                           # ileri bakan için +1
	VM.box(st, at + Vector3(0, 0.95, 0.06 * k), Vector3(0.4, 0.55, 0.24), shirt)
	VM.box(st, at + Vector3(0, 0.6, -0.15 * k), Vector3(0.36, 0.14, 0.42), trou)
	VM.box(st, at + Vector3(0, 0.28, -0.36 * k), Vector3(0.32, 0.5, 0.14), trou)
	VM.box(st, at + Vector3(0, 0.05, -0.42 * k), Vector3(0.3, 0.08, 0.22), _c(0.08, 0.08, 0.08))   # ayakkabı
	if not head:
		VM.box(st, at + Vector3(-0.15, 0.72, -0.25 * k), Vector3(0.1, 0.1, 0.3), shirt)           # kollar dizde
		VM.box(st, at + Vector3(0.15, 0.72, -0.25 * k), Vector3(0.1, 0.1, 0.3), shirt)
		return
	VM.box(st, at + Vector3(0, 1.35, 0.06 * k), Vector3(0.22, 0.24, 0.22), skin)
	VM.box(st, at + Vector3(0, 1.49, 0.08 * k), Vector3(0.23, 0.08, 0.23), hair)
	match kind % 5:
		0:
			VM.box(st, at + Vector3(0, 1.08, -0.28 * k), Vector3(0.55, 0.4, 0.02), _c(0.88, 0.86, 0.8))   # gazete
		1:
			VM.box(st, at + Vector3(0, 0.98, -0.26 * k), Vector3(0.08, 0.14, 0.02), _c(0.08, 0.08, 0.1))  # telefon
		2:
			VM.box(st, at + Vector3(0, 1.4, 0.07 * k), Vector3(0.27, 0.3, 0.27), [_c(0.55, 0.2, 0.3), _c(0.25, 0.35, 0.55), _c(0.85, 0.8, 0.7)][kind % 3])
			VM.box(st, at + Vector3(0, 0.78, -0.3 * k), Vector3(0.3, 0.22, 0.16), _c(0.95, 0.95, 0.93))   # kucakta poşet
		3:
			VM.box(st, at + Vector3(0.12, 1.35, -0.06 * k), Vector3(0.04, 0.12, 0.08), _c(0.1, 0.1, 0.1))   # kulaklık
		_:
			pass


# v133: oturan yolcu — önce iskeletli model (kalça oturak üstünde, sırtlığa yakın), olmazsa eski kutu kişi.
func _yolcu(st: SurfaceTool, at: Vector3, f: float, shirt: Color, hair: Color, kind: int, i: int) -> void:
	var yaw: float = 0.0 if f < 0.0 else PI
	var hips: Vector3 = Vector3(at.x, FLOOR + 0.52, at.z + 0.1 * -f)
	if _ay.oturt(_root, i, hips, yaw, -1.0 if at.x < 0.0 else 1.0):
		return
	_sitter(st, at, f, shirt, hair, kind, true)


func _build() -> void:
	var st: SurfaceTool = _new_st()
	var cream: Color = _c(0.86, 0.83, 0.74)
	var panel: Color = _c(0.55, 0.55, 0.57)
	var dark: Color = _c(0.12, 0.12, 0.13)
	# döşeme: kauçuk + ortada alüminyum şerit
	_lb(st, -HX, FLOOR - 0.04, ZF, HX, FLOOR, ZB, _c(0.2, 0.21, 0.22))
	_lb(st, 0.2, FLOOR, -1.0, 0.36, FLOOR + 0.005, ZB - 0.1, _c(0.6, 0.6, 0.62))
	# alt duvarlar (sağ duvarda sürgülü kapı çizgileri)
	_lb(st, -HX - 0.04, FLOOR, ZF, -HX, WIN0, ZB, panel)
	_lb(st, HX, FLOOR, ZF, HX + 0.04, WIN0, ZB, panel)
	_lb(st, HX - 0.01, FLOOR + 0.05, -1.0, HX, WIN0 - 0.02, -0.98, dark)
	_lb(st, HX - 0.01, FLOOR + 0.05, 0.28, HX, WIN0 - 0.02, 0.3, dark)
	_lb(st, HX - 0.04, 1.0, 0.1, HX - 0.01, 1.04, 0.24, _c(0.7, 0.7, 0.72))          # kapı kolu
	_lb(st, -HX, WIN0 - 0.06, ZF, -HX + 0.06, WIN0, ZB, cream)                        # pencere pervazı
	_lb(st, HX - 0.06, WIN0 - 0.06, ZF, HX, WIN0, ZB, cream)
	# direkler (dış gövdeyle aynı aralık)
	for i in 4:
		var pz: float = -1.6 + float(i) * 1.15
		for sx in [-1.0, 1.0]:
			var xx: float = float(sx) * (HX - 0.03)
			_lb(st, xx - 0.04, WIN0, pz - 0.05, xx + 0.04, CEIL, pz + 0.05, cream)
	# tavan, floresan yuvası, arka kapı
	_lb(st, -HX, CEIL, ZF, HX, CEIL + 0.04, ZB, cream)
	_lb(st, -HX, FLOOR, ZB, HX, WIN0, ZB + 0.04, panel)
	_lb(st, -HX, CEIL - 0.1, ZB - 0.04, HX, CEIL, ZB, cream)
	# torpido, direksiyon, vites, radyo yuvası
	_lb(st, -HX, FLOOR, ZF - 0.05, HX, 1.18, ZF + 0.42, dark)
	_lb(st, -HX, 1.18, ZF - 0.05, HX, 1.22, ZF + 0.12, _c(0.18, 0.18, 0.19))
	var wc: Vector3 = Vector3(-0.45, 1.3, ZF + 0.58)
	for i2 in 12:                                                                    # direksiyon simidi (eğik halka)
		var a: float = float(i2) * TAU / 12.0
		var o: Vector3 = Vector3(cos(a) * 0.19, sin(a) * 0.19 * 0.6, sin(a) * 0.19 * -0.8)
		VM.box(st, wc + o, Vector3(0.06, 0.05, 0.05), dark)
	VM.box(st, wc + Vector3(0.0, -0.08, -0.12), Vector3(0.05, 0.05, 0.28), dark)      # direksiyon mili
	VM.box(st, Vector3(-0.05, 1.0, ZF + 0.5), Vector3(0.04, 0.3, 0.04), dark)         # vites
	VM.box(st, Vector3(-0.05, 1.17, ZF + 0.5), Vector3(0.08, 0.08, 0.08), _c(0.35, 0.2, 0.1))
	VM.box(st, Vector3(0.05, 1.08, ZF + 0.425), Vector3(0.34, 0.12, 0.02), _c(0.05, 0.05, 0.06))   # radyo
	VM.box(st, Vector3(0.38, 1.21, ZF + 0.05), Vector3(0.34, 0.04, 0.18), _c(0.9, 0.9, 0.86))     # torpido üstü dantel örtü
	VM.box(st, Vector3(0.4, 1.25, ZF + 0.05), Vector3(0.1, 0.06, 0.1), _c(0.8, 0.15, 0.15))       # mendil kutusu
	# dikiz aynası
	VM.box(st, Vector3(0.0, 2.08, ZF + 0.1), Vector3(0.3, 0.08, 0.03), dark)
	VM.box(st, Vector3(0.0, 2.15, ZF + 0.1), Vector3(0.03, 0.08, 0.03), dark)
	# güzergâh kartı (iç yüzü)
	VM.box(st, Vector3(0.45, 1.75, ZF + 0.06), Vector3(0.38, 0.2, 0.01), _c(0.95, 0.95, 0.9))
	# koltuklar: şoför, ön yolcu (ikili), arkaya bakan 1. sıra, ileri bakan 2-3. sıra, en arka tam sıra
	_seat(st, -0.45, -1.3, -1.0, 0.5)
	_seat(st, 0.48, -1.3, -1.0, 0.8)
	for sx2 in SEAT_X:
		_seat(st, float(sx2), -0.5, 1.0, 0.42)
		_seat(st, float(sx2), 0.45, -1.0, 0.42)
		_seat(st, float(sx2), 1.35, -1.0, 0.42)
	_seat(st, 0.0, 2.2, -1.0, 1.8)
	# tavan tutamak borusu + askılar (kapı tarafı)
	_lb(st, 0.52, CEIL - 0.1, -0.9, 0.56, CEIL - 0.06, 2.3, _c(0.75, 0.75, 0.78))
	for hz in [-0.5, 0.0, 0.5, 1.0, 1.6]:
		_lb(st, 0.52, CEIL - 0.3, float(hz) - 0.02, 0.56, CEIL - 0.1, float(hz) + 0.02, _c(0.7, 0.7, 0.72))
		_lb(st, 0.49, CEIL - 0.36, float(hz) - 0.05, 0.59, CEIL - 0.3, float(hz) + 0.05, _c(0.9, 0.85, 0.3))
	# yolcular: şoför, öndeki iki kişi, arkaya bakan sıra (bize dönük), 3. sıra, en arka
	var shirts: Array = [_c(0.7, 0.2, 0.2), _c(0.2, 0.4, 0.6), _c(0.85, 0.8, 0.7), _c(0.3, 0.5, 0.3), _c(0.5, 0.3, 0.55), _c(0.9, 0.6, 0.2), _c(0.25, 0.25, 0.28)]
	var hairs: Array = [_c(0.1, 0.08, 0.06), _c(0.6, 0.6, 0.6), _c(0.35, 0.22, 0.1), _c(0.08, 0.08, 0.08)]
	_yolcu(st, Vector3(0.3, FLOOR, -1.3), -1.0, shirts[1], hairs[0], 1, 0)
	_yolcu(st, Vector3(0.68, FLOOR, -1.3), -1.0, shirts[5], hairs[2], 3, 1)
	_yolcu(st, Vector3(-0.62, FLOOR, -0.5), 1.0, shirts[2], hairs[1], 2, 2)      # teyze, bize bakıyor
	_yolcu(st, Vector3(-0.18, FLOOR, -0.5), 1.0, shirts[0], hairs[1], 0, 6)      # gazeteli amca (i=6 → "gazete")
	_yolcu(st, Vector3(-0.62, FLOOR, 0.45), -1.0, shirts[3], hairs[3], 4, 4)     # yanımızdaki
	_yolcu(st, Vector3(-0.62, FLOOR, 1.35), -1.0, shirts[4], hairs[0], 6, 5)
	_yolcu(st, Vector3(-0.18, FLOOR, 1.35), -1.0, shirts[6], hairs[2], 7, 7)
	var bi: int = 8
	for bx in [-0.6, -0.15, 0.3, 0.72]:
		_yolcu(st, Vector3(float(bx), FLOOR, 2.2), -1.0, shirts[(int(bx * 10.0) + 9) % 7], hairs[int(absf(bx) * 10.0) % 4], int(absf(bx) * 10.0), bi)
		bi += 1
	# oyuncu: zabıta lacivert gömlek, başsız (kamera başında)
	_sitter(st, Vector3(ME.x, FLOOR, ME.z), -1.0, _c(0.16, 0.2, 0.34), _c(0.1, 0.1, 0.1), 4, false)
	# şoför: bıyık, elleri direksiyonda
	var drv: Vector3 = Vector3(-0.45, FLOOR, -1.3)
	_sofor = _ay.sofor(_root, "dolmuscu", Vector3(drv.x, FLOOR + 0.52, drv.z + 0.12))
	if _sofor.is_empty():
		_sitter(st, drv, -1.0, _c(0.85, 0.85, 0.82), _c(0.12, 0.1, 0.08), 4, true)
		VM.box(st, drv + Vector3(0.0, 1.3, -0.12), Vector3(0.12, 0.03, 0.02), _c(0.1, 0.08, 0.06))    # bıyık
		for hx in [-0.16, 0.16]:
			VM.box(st, drv + Vector3(float(hx), 0.98, -0.3), Vector3(0.09, 0.09, 0.36), _c(0.85, 0.85, 0.82))
	_mesh(_root, st, _mat)
	# camlar: yan bantlar, ön cam, arka cam
	var sg: SurfaceTool = _new_st()
	_lb(sg, -HX - 0.02, WIN0, ZF, -HX + 0.0, CEIL, ZB, _c(1, 1, 1))
	_lb(sg, HX, WIN0, ZF, HX + 0.02, CEIL, ZB, _c(1, 1, 1))
	_lb(sg, -HX, 1.22, ZF - 0.07, HX, CEIL, ZF - 0.05, _c(1, 1, 1))
	_lb(sg, -HX, WIN0, ZB + 0.02, HX, CEIL - 0.1, ZB + 0.04, _c(1, 1, 1))
	var gm: MeshInstance3D = _mesh(_root, sg, _glass_mat)
	gm.sorting_offset = -1.0
	# tavan lambası
	var sl: SurfaceTool = _new_st()
	_lb(sl, -0.12, CEIL - 0.03, -0.6, 0.12, CEIL, 1.8, _c(1, 1, 1))
	_mesh(_root, sl, _lamp_mat)
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, CEIL - 0.2, 0.5)
	_light.omni_range = 3.2
	_light.light_energy = 0.0
	_light.shadow_enabled = false
	_root.add_child(_light)
	# tespih + nazar boncuğu (aynanın altından sarkar)
	_tespih = Node3D.new()
	_tespih.position = Vector3(0.0, 2.04, ZF + 0.1)
	_root.add_child(_tespih)
	var stp: SurfaceTool = _new_st()
	for b in 9:
		var ang: float = float(b) / 8.0 * PI
		VM.box(stp, Vector3(sin(ang) * 0.05, -0.03 - (1.0 - cos(ang)) * 0.1, 0.0), Vector3(0.022, 0.022, 0.022), _c(0.55, 0.1, 0.1))
	VM.box(stp, Vector3(0.0, -0.27, 0.0), Vector3(0.01, 0.06, 0.01), _c(0.55, 0.1, 0.1))         # püskül ipi
	VM.box(stp, Vector3(0.0, -0.33, 0.0), Vector3(0.07, 0.07, 0.012), _c(0.08, 0.25, 0.75))       # nazar: lacivert
	VM.box(stp, Vector3(0.0, -0.33, 0.007), Vector3(0.045, 0.045, 0.004), _c(0.95, 0.95, 0.95))   # beyaz
	VM.box(stp, Vector3(0.0, -0.33, 0.01), Vector3(0.025, 0.025, 0.004), _c(0.35, 0.65, 0.95))    # açık mavi
	VM.box(stp, Vector3(0.0, -0.33, 0.013), Vector3(0.012, 0.012, 0.004), _c(0.02, 0.02, 0.02))   # göz bebeği
	_mesh(_tespih, stp, _mat)
	# ayaktaki yolcular (kapı yanında, tutamağa tutunur, sallanır)
	for k2 in 2:
		var sn: Node3D = Node3D.new()
		sn.position = Vector3(0.5, FLOOR, -0.15 + float(k2) * 0.55)
		_root.add_child(sn)
		_standers.append(sn)
		if _ay.ayakta(sn, 20 + k2, 1.35):
			continue                                                                # v133: model yolcu (tavan alçak: kol yarı kalkık)
		var ss: SurfaceTool = _new_st()
		var sh: Color = [_c(0.3, 0.45, 0.65), _c(0.75, 0.55, 0.3)][k2]
		var sk: Color = [_c(0.86, 0.66, 0.5), _c(0.72, 0.52, 0.38)][k2]
		VM.box(ss, Vector3(0, 0.45, 0), Vector3(0.3, 0.9, 0.2), _c(0.2, 0.22, 0.28))       # bacaklar
		VM.box(ss, Vector3(0, 1.18, 0), Vector3(0.4, 0.58, 0.24), sh)                      # gövde
		VM.box(ss, Vector3(0, 1.6, 0), Vector3(0.21, 0.24, 0.21), sk)                      # baş
		VM.box(ss, Vector3(0, 1.74, 0), Vector3(0.22, 0.06, 0.22), _c(0.1, 0.08, 0.06))
		VM.box(ss, Vector3(0.06, 1.62, 0), Vector3(0.07, 0.42, 0.07), sh)                  # kol yukarıda (tutamakta)
		if k2 == 1:
			VM.box(ss, Vector3(-0.22, 0.85, 0.0), Vector3(0.14, 0.25, 0.08), _c(0.95, 0.95, 0.93))   # poşet
		_mesh(sn, ss, _mat)
	# elden ele giden para
	_note = Node3D.new()
	_root.add_child(_note)
	var sn2: SurfaceTool = _new_st()
	VM.box(sn2, Vector3.ZERO, Vector3(0.14, 0.006, 0.07), _c(0.55, 0.75, 0.55))
	VM.box(sn2, Vector3(0.0, 0.0, 0.0), Vector3(0.05, 0.008, 0.05), _c(0.85, 0.9, 0.8))
	_mesh(_note, sn2, _mat)
	_note.visible = false
	_radio = Label3D.new()
	_radio.font = FONT
	_radio.font_size = 20
	_radio.pixel_size = 0.0016
	_radio.modulate = Color(0.4, 1.0, 0.6)
	_radio.outline_size = 0
	_radio.position = Vector3(0.05, 1.08, ZF + 0.44)
	_radio.width = 200.0
	_radio.autowrap_mode = TextServer.AUTOWRAP_OFF
	_radio.text = ""
	_root.add_child(_radio)


func _veh() -> Dictionary:
	return _wd.main.dolmus._veh


func _riding() -> bool:
	return ENABLED and _wd != null and bool(_wd.main.dolmus.riding) and not _veh().is_empty()


func _xf() -> Transform3D:
	var pose: Array = _wd.main.traffic.pose_of(_veh())
	var w: Vector3 = _wd.p3(pose[0], 0.0)
	return Transform3D(TR.tilt(w, _wd.yaw_of(pose[1]), 2.0), w)


func _veh_yaw() -> float:
	var pose: Array = _wd.main.traffic.pose_of(_veh())
	return _wd.yaw_of(pose[1])


# world3d._update_camera: içeriden kamera açık mı?
func cam_on() -> bool:
	return _in and _riding()


# world3d._update_vehicles: içeriden bakarken bindiğin dolmuşun dış gövdesi çizilmez.
func hidden_vehicle() -> Dictionary:
	if not cam_on():
		return {}
	return _veh()


# main V tuşu
func toggle_cam() -> String:
	_in = not _in
	if _in:
		_wd.yaw = _veh_yaw()
		_wd.pitch = 0.55
		_prev_vy = _wd.yaw
		return "İçeriden bakış (V: dışarıdan)"
	_wd.yaw = _veh_yaw()
	return "Dışarıdan bakış (V: içeriden)"


# Kamerayı oyuncunun koltuğuna koy; fare dolmuşa göre bakar (dolmuş dönünce bakış da döner).
func camera(cam: Camera3D) -> void:
	var xf: Transform3D = _xf()
	var vy: float = _veh_yaw()
	_wd.yaw += wrapf(vy - _prev_vy, -PI, PI)
	_prev_vy = vy
	var sway: float = sin(_t * 2.3) * 0.012
	var head: Vector3 = xf * Vector3(ME.x + sway, FLOOR + 1.27, ME.z + 0.04)
	var look: Vector3 = Basis(Vector3.UP, float(_wd.yaw)) * (Basis(Vector3.RIGHT, -(float(_wd.pitch) - 0.5) * 0.9) * Vector3(0.0, 0.0, -1.0))
	cam.global_position = head
	cam.look_at(head + look, Vector3.UP)


func _process(delta: float) -> void:
	if _root == null:
		return
	var riding: bool = _riding()
	if riding and not _was_riding:
		_in = DEFAULT_IN
		_wd.yaw = _veh_yaw()
		_wd.pitch = 0.55
		_prev_vy = _wd.yaw
		_pass_t = 0.0                                  # bindin: senin paran öne gider
		_next_pass = _rng.randf_range(30.0, 55.0)
		_radio_i = _rng.randi() % RADYO.size()
		_radio_t = 0.0
		if _in:
			_wd.main._on_toast("İçeriden bakıyorsun: fareyle etrafa bak, V ile dışarıdan kamera.")
	if not riding and _was_riding:
		_root.visible = false
	_was_riding = riding
	if not riding or not _in:
		_root.visible = false
		return
	_root.visible = true
	_t += delta
	_root.global_transform = _xf()
	var nk: float = float(_wd.night_k)
	_lamp_mat.emission_energy_multiplier = 0.3 + 1.6 * nk
	_light.light_energy = 0.9 * nk
	# tespih: yola göre sallanır (viraj ve tümsek hissi)
	var spd: float = float(_veh().get("speed", 0.0))
	var amp: float = 0.12 + clampf(spd / 400.0, 0.0, 0.25)
	_tespih.rotation = Vector3(sin(_t * 2.1) * amp * 0.6, 0.0, sin(_t * 2.9 + 0.7) * amp)
	for k in _standers.size():
		var sn: Node3D = _standers[k]
		sn.rotation = Vector3(sin(_t * 1.7 + float(k)) * 0.04, 0.0, sin(_t * 2.2 + float(k) * 1.3) * 0.06)
	# v133: model şoför ve yolcular (şoför para gelince başını çevirir, direksiyon yolla oynar)
	if not _sofor.is_empty():
		_sofor["dir"] = sin(_t * 0.37) * 0.18 + sin(_t * 1.3) * 0.05
		_sofor["bas_y"] = lerpf(float(_sofor.get("bas_y", 0.0)), -0.7 if _pass_t > 2.6 else 0.0, clampf(delta * 4.0, 0.0, 1.0))
	_ay.guncelle(_t)
	# radyo: istasyon yazısı kayar
	_radio_t += delta
	if _radio_t > 14.0:
		_radio_t = 0.0
		_radio_i = (_radio_i + 1) % RADYO.size()
	var txt: String = String(RADYO[_radio_i]) + "     "
	var off: int = int(_radio_t * 6.0) % txt.length()
	_radio.text = (txt.substr(off) + txt).substr(0, 22)
	# para elden ele
	_next_pass -= delta
	if _next_pass <= 0.0 and _pass_t < 0.0:
		_next_pass = _rng.randf_range(35.0, 70.0)
		_pass_t = 0.0
		_wd.main._on_toast(PARA[_rng.randi() % PARA.size()])
	if _pass_t >= 0.0:
		_pass_t += delta
		var pts: Array = [Vector3(-0.6, 1.0, 2.0), Vector3(-0.3, 1.05, 1.1), Vector3(ME.x, 1.0, ME.z - 0.25),
			Vector3(-0.3, 1.1, -0.35), Vector3(0.05, 1.15, -0.95), Vector3(-0.32, 1.2, -1.25)]
		var u: float = _pass_t / 3.6 * float(pts.size() - 1)
		var i: int = int(u)
		if i >= pts.size() - 1:
			_pass_t = -1.0
			_note.visible = false
		else:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			var fr: float = u - float(i)
			_note.visible = true
			_note.position = a.lerp(b, fr) + Vector3(0.0, sin(fr * PI) * 0.08, 0.0)
			_note.rotation = Vector3(0.0, _t * 3.0, 0.0)
