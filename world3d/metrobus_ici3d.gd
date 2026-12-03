extends Node3D
# v106 Ö2c: Metrobüsün içi (world/metrobus.gd ile binilen körüklü metrobüs). otobus_ici3d.gd ile aynı düzen:
# yalnız binilen metrobüste, içeriden kamera açıkken çizilir; dış gövde (world3d hide_v) ve metrobus_kapi3d
# yolcu siluetleri o araçta gizlenir.
#  * 18.5 m körüklü gövde: ön bölüm (z -9.1..0.3), körük (0.3..1.5), arka bölüm (1.5..9.1). Gri kaymaz döşeme,
#    sarı dikey direkler, tavan boruları + askı kayışları, az koltuk (yanlarda tekli/ikili), kapı önü sarı şerit.
#  * Körük: viraj ve şerit değişiminde arka bölüm körük ekseninde döner; körük kıvrımları dönüşü paylaşır,
#    ortada döner tabla (gri yuvarlak döşeme). Körükte duran yolcular da sallanır.
#  * Her zaman kalabalık (sabah/akşam tıklım tıklım), frende herkes öne-arkaya eğilir.
#  * İstasyonda yalnız PERONA bakan taraftaki 3 kapı açılır (sola ya da sağa; peron ortada ada).
#  * Ön üstte turuncu LED: "SIRADAKİ: …" / istasyonda istasyon adı; ara sıra parodi anons ve yolcu halleri.
#  * Oyuncu ön bölümde orta kapının arkasında ayakta, direğe tutunur. V: içeriden ↔ dışarıdan kamera.
# Yerel eksenler dış gövdeyle aynı (world3d/vehicle_mesh.gd metrobus): x sağ, y yukarı (yol 0), -z ileri.
# KAPATMA: ENABLED = false → eski görünüm (yolculuk dışarıdan kamerayla).

const ENABLED: bool = true
const DEFAULT_IN: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const AY = preload("res://world3d/arac_yolcu3d.gd")   # v133 F1b-2c: şoför ve yolcular iskeletli model (AY.ENABLED kapatır)
const TR = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const FLOOR: float = 0.35
const CEIL: float = 2.66
const HX: float = 1.2
const WIN0: float = 1.3
const FZ0: float = -9.1             # ön bölüm
const FZ1: float = 0.3
const RZ0: float = 1.5              # arka bölüm
const RZ1: float = 9.1
const PIV: float = 0.9              # körük dönme ekseni
const DOORS: Array = [-6.6, -1.6, 4.2]
const DHALF: float = 0.65
const ME: Vector3 = Vector3(-0.25, 0.0, -2.75)
const N_STAND: int = 24
const BEND_K: float = 0.55
const BEND_MAX: float = 0.32
const SOZ: Array = ["Anons: \"Sayın yolcularımız, lütfen kapı önlerinde beklemeyiniz.\" Kapı önündeki 14 kişi kıpırdamadı.",
	"Önündekinin sırt çantası yüzüne yapıştı. Çantada simit var, kokusu geliyor.",
	"Körükte duran amca her virajda istemeden dans ediyor. Kimse gülmüyor, herkes gülüyor.",
	"Telefonun şarjı %3. İnmene dört istasyon var. Gerilim filmi.",
	"Biri kapı kapanırken son anda atladı. İçeride kimse bir şey demedi ama herkes etkilendi.",
	"Teyze \"Biraz ilerler misiniz\" dedi; ilerleyecek yer yok, yine de herkes iki santim ilerledi.",
	"Kulaklığın teli birinin düğmesine takıldı. Artık arkadaşsınız."]
const ADS: Array = ["TRENDOŞ · Kargon da metrobüste", "TURKCEL · Tünelde bile çekiyoruz (bazen)", "DOYURGAN · İnince lahmacun", "CIVIL · Sıkıştıysan cıvılda"]

var _wd = null
var _root: Node3D
var _rear: Node3D
var _folds: Array = []                      # [Node3D, oran]
var _mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _light: OmniLight3D
var _light2: OmniLight3D
var _standers: Array = []                   # [Node3D, taban konum, yaw, arka bölümde mi]
var _doors: Array = []                      # [sol ön kanat, sol arka kanat, sağ ön, sağ arka, z, arka bölümde mi]
var _led: Label3D
var _in: bool = DEFAULT_IN
var _was_riding: bool = false
var _prev_vy: float = 0.0
var _prev_speed: float = 0.0
var _lean: float = 0.0
var _bend: float = 0.0
var _bend_vy: float = 0.0               # körük için ayrı önceki yön (camera() _prev_vy'yi önce günceller)
var _t: float = 0.0
var _ay = AY.new()
var _sofor: Dictionary = {}                  # v133: model şoför (boşsa kutu şoför)
var _soz_t: float = 25.0
var _door_k: float = 0.0
var _door_side: float = 1.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 106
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
	_root = Node3D.new()
	_root.name = "MetrobusIci"
	_root.visible = false
	add_child(_root)
	_rear = Node3D.new()
	_rear.position = Vector3(0.0, 0.0, PIV)
	_root.add_child(_rear)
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


func _in_door(z: float) -> bool:
	for dz in DOORS:
		if absf(z - float(dz)) < DHALF + 0.2:
			return true
	return false


# Bir gövde bölümünün kabuğu (z0..z1, o = yerel z kaydırması: arka bölümde -PIV).
func _shell(st: SurfaceTool, sg: SurfaceTool, sl: SurfaceTool, z0: float, z1: float, o: float, front: bool, back: bool) -> void:
	var wall: Color = _c(0.86, 0.86, 0.84)
	var yellow: Color = _c(0.95, 0.78, 0.1)
	_lb(st, -HX, FLOOR - 0.04, z0 + o, HX, FLOOR, z1 + o, _c(0.33, 0.35, 0.36))
	for dz in DOORS:
		var dzf: float = float(dz)
		if dzf > z0 and dzf < z1:
			for sx in [-1.0, 1.0]:
				var xx: float = float(sx) * (HX - 0.3)
				_lb(st, xx - 0.06, FLOOR, dzf - DHALF + o, xx + 0.06, FLOOR + 0.006, dzf + DHALF + o, yellow)
	# yan duvarlar: kapı boşlukları dışında alt duvar + pencere üstü bant; dikmeler
	var cuts: Array = [z0]
	for dz2 in DOORS:
		var d2: float = float(dz2)
		if d2 > z0 and d2 < z1:
			cuts.append(d2 - DHALF)
			cuts.append(d2 + DHALF)
	cuts.append(z1)
	for sx2 in [-1.0, 1.0]:
		var x0: float = float(sx2) * HX
		var x1: float = float(sx2) * (HX + 0.04)
		var i: int = 0
		while i + 1 < cuts.size():
			var a: float = float(cuts[i]) + o
			var b: float = float(cuts[i + 1]) + o
			_lb(st, x0, FLOOR, a, x1, WIN0, b, wall)
			_lb(st, x0, CEIL - 0.08, a, x1, CEIL, b, wall)
			_lb(sg, float(sx2) * (HX + 0.01), WIN0, a, float(sx2) * (HX + 0.03), CEIL - 0.08, b, _c(1, 1, 1))
			var pz: float = a + 1.6
			while pz < b - 0.4:
				_lb(st, float(sx2) * (HX - 0.03) - 0.04, WIN0, pz - 0.06, float(sx2) * (HX - 0.03) + 0.04, CEIL, pz + 0.06, wall)
				pz += 1.6
			i += 2
		for dz3 in DOORS:
			var d3: float = float(dz3)
			if d3 > z0 and d3 < z1:
				_lb(st, x0, 2.4, d3 - DHALF + o, x1, CEIL, d3 + DHALF + o, wall)
	# tavan, klima kanalları, lamba şeritleri
	_lb(st, -HX, CEIL, z0 + o, HX, CEIL + 0.04, z1 + o, _c(0.9, 0.9, 0.88))
	for sx3 in [-1.0, 1.0]:
		_lb(st, float(sx3) * (HX - 0.2) - 0.2, CEIL - 0.16, z0 + 0.2 + o, float(sx3) * (HX - 0.2) + 0.2, CEIL, z1 - 0.2 + o, _c(0.8, 0.8, 0.78))
		_lb(sl, float(sx3) * 0.5 - 0.07, CEIL - 0.02, z0 + 0.4 + o, float(sx3) * 0.5 + 0.07, CEIL, z1 - 0.4 + o, _c(1, 1, 1))
	if back:
		_lb(st, -HX, FLOOR, z1 + o, HX, CEIL, z1 + 0.04 + o, wall)
		_lb(sg, -HX + 0.2, WIN0 + 0.1, z1 + o + 0.05, HX - 0.2, CEIL - 0.25, z1 + o + 0.06, _c(1, 1, 1))
	if front:
		var dark: Color = _c(0.12, 0.12, 0.13)
		_lb(st, -HX, FLOOR, z0 - 0.05, HX, 1.12, z0 + 0.45, dark)                                       # torpido
		_lb(sg, -HX, 1.12, z0 - 0.07, HX, CEIL - 0.3, z0 - 0.05, _c(1, 1, 1))                          # ön cam
		_lb(st, -0.15, FLOOR, z0 + 1.35, -0.11, CEIL, z0 + 1.4, _c(0.5, 0.5, 0.52))                    # kabin bölmesi direği
		_lb(st, -0.15, FLOOR, z0 + 1.35, -HX, 1.2, z0 + 1.39, _c(0.5, 0.5, 0.52))
		_lb(sg, -0.15, 1.2, z0 + 1.35, -HX, 1.95, z0 + 1.37, _c(1, 1, 1))
		var wc: Vector3 = Vector3(-0.68, 1.22, z0 + 0.75)
		for k in 14:
			var an: float = float(k) * TAU / 14.0
			VM.box(st, wc + Vector3(cos(an) * 0.24, sin(an) * 0.24 * 0.35, sin(an) * 0.24 * -0.94), Vector3(0.07, 0.05, 0.05), dark)
		_seat(st, -0.68, z0 + 1.1, 0.5, 0.0)
		_sofor = _ay.sofor(_root, "otobus_soforu", Vector3(-0.68, FLOOR + 0.56, z0 + 1.18))
		if _sofor.is_empty():
			_sitter(st, Vector3(-0.68, FLOOR, z0 + 1.1), _c(0.55, 0.68, 0.82), _c(0.12, 0.1, 0.08), 3)
		_lb(st, -0.9, CEIL - 0.42, z0 + 0.5, 0.9, CEIL - 0.18, z0 + 0.55, _c(0.04, 0.04, 0.04))          # LED panosu


func _seat(st: SurfaceTool, x: float, z: float, w: float, o: float) -> void:
	var blue: Color = _c(0.75, 0.12, 0.14)
	_lb(st, x - 0.04, FLOOR, z - 0.04 + o, x + 0.04, FLOOR + 0.42, z + 0.04 + o, _c(0.55, 0.56, 0.58))
	_lb(st, x - w * 0.5, FLOOR + 0.42, z - 0.22 + o, x + w * 0.5, FLOOR + 0.5, z + 0.2 + o, blue)
	_lb(st, x - w * 0.5, FLOOR + 0.5, z + 0.16 + o, x + w * 0.5, FLOOR + 1.12, z + 0.22 + o, blue)


func _sitter(st: SurfaceTool, at: Vector3, shirt: Color, hair: Color, kind: int) -> void:
	var skin: Color = [_c(0.86, 0.66, 0.5), _c(0.72, 0.52, 0.38), _c(0.92, 0.74, 0.6)][kind % 3]
	var trou: Color = [_c(0.2, 0.22, 0.28), _c(0.3, 0.26, 0.2), _c(0.15, 0.15, 0.17)][(kind >> 2) % 3]
	VM.box(st, at + Vector3(0, 1.0, 0.06), Vector3(0.4, 0.55, 0.24), shirt)
	VM.box(st, at + Vector3(0, 0.64, -0.13), Vector3(0.36, 0.14, 0.4), trou)
	VM.box(st, at + Vector3(0, 0.32, -0.33), Vector3(0.32, 0.5, 0.14), trou)
	VM.box(st, at + Vector3(0, 1.4, 0.06), Vector3(0.22, 0.24, 0.22), skin)
	VM.box(st, at + Vector3(0, 1.54, 0.08), Vector3(0.23, 0.08, 0.23), hair)
	if kind % 3 == 0:
		VM.box(st, at + Vector3(0, 1.02, -0.26), Vector3(0.08, 0.14, 0.02), _c(0.08, 0.08, 0.1))      # telefon


# Ayakta yolcu (yerel taban 0, -z'ye bakar); sağ kol yukarıda (kayış/boru).
func _stander_mesh(shirt: Color, skin: Color, hair: Color, kind: int, head: bool) -> ArrayMesh:
	var st: SurfaceTool = _new_st()
	VM.box(st, Vector3(0, 0.45, 0), Vector3(0.3, 0.9, 0.2), [_c(0.2, 0.22, 0.28), _c(0.3, 0.26, 0.2), _c(0.12, 0.12, 0.14)][kind % 3])
	VM.box(st, Vector3(0, 0.03, -0.04), Vector3(0.3, 0.06, 0.26), _c(0.07, 0.07, 0.07))
	VM.box(st, Vector3(0, 1.18, 0), Vector3(0.4, 0.58, 0.24), shirt)
	VM.box(st, Vector3(0.18, 1.62, 0), Vector3(0.08, 0.5, 0.08), shirt)
	VM.box(st, Vector3(-0.23, 1.1, 0), Vector3(0.08, 0.48, 0.08), shirt)
	if head:
		VM.box(st, Vector3(0, 1.6, 0), Vector3(0.21, 0.24, 0.21), skin)
		VM.box(st, Vector3(0, 1.74, 0.01), Vector3(0.22, 0.07, 0.22), hair)
		match kind % 6:
			1:
				VM.box(st, Vector3(0, 1.64, 0.01), Vector3(0.26, 0.3, 0.26), _c(0.35, 0.3, 0.5))     # başörtüsü
			2:
				VM.box(st, Vector3(0, 1.2, 0.18), Vector3(0.3, 0.42, 0.16), _c(0.2, 0.3, 0.22))     # sırt çantası
			3:
				VM.box(st, Vector3(-0.3, 0.75, 0), Vector3(0.16, 0.26, 0.1), _c(0.95, 0.95, 0.93))  # poşet
			4:
				VM.box(st, Vector3(0.0, 1.35, -0.16), Vector3(0.08, 0.14, 0.02), _c(0.08, 0.08, 0.1)) # telefona gömülü
			_:
				pass
	return st.commit()


func _build() -> void:
	var st: SurfaceTool = _new_st()
	var sg: SurfaceTool = _new_st()
	var sl: SurfaceTool = _new_st()
	var rst: SurfaceTool = _new_st()
	var rsg: SurfaceTool = _new_st()
	var rsl: SurfaceTool = _new_st()
	_shell(st, sg, sl, FZ0, FZ1, 0.0, true, false)
	_shell(rst, rsg, rsl, RZ0, RZ1, -PIV, false, true)
	var yellow: Color = _c(0.95, 0.78, 0.1)
	var shirts: Array = [_c(0.7, 0.2, 0.2), _c(0.2, 0.4, 0.6), _c(0.85, 0.8, 0.7), _c(0.3, 0.5, 0.3), _c(0.5, 0.3, 0.55), _c(0.9, 0.6, 0.2), _c(0.25, 0.25, 0.28)]
	var hairs: Array = [_c(0.1, 0.08, 0.06), _c(0.6, 0.6, 0.6), _c(0.35, 0.22, 0.1), _c(0.08, 0.08, 0.08)]
	# direkler, tavan boruları, kayışlar (ön ve arka bölüm)
	for part in [[st, FZ0 + 1.8, FZ1 - 0.2, 0.0], [rst, RZ0 + 0.3, RZ1 - 0.5, -PIV]]:
		var pa: Array = part
		var s2: SurfaceTool = pa[0]
		var za: float = float(pa[1])
		var zb: float = float(pa[2])
		var o: float = float(pa[3])
		for rx in [-0.4, 0.4]:
			_lb(s2, float(rx) - 0.02, CEIL - 0.22, za + o, float(rx) + 0.02, CEIL - 0.18, zb + o, _c(0.75, 0.75, 0.78))
			var hz: float = za + 0.2
			while hz < zb - 0.2:
				_lb(s2, float(rx) - 0.01, CEIL - 0.5, hz - 0.01 + o, float(rx) + 0.01, CEIL - 0.2, hz + 0.01 + o, _c(0.2, 0.2, 0.22))
				_lb(s2, float(rx) - 0.05, CEIL - 0.58, hz - 0.015 + o, float(rx) + 0.05, CEIL - 0.48, hz + 0.015 + o, _c(0.2, 0.2, 0.22))
				hz += 0.5
		var pz: float = za + 0.6
		while pz < zb:
			for px in [-0.4, 0.4]:
				_lb(s2, float(px) - 0.025, FLOOR, pz - 0.025 + o, float(px) + 0.025, CEIL, pz + 0.025 + o, yellow)
			pz += 1.9
	# koltuklar: kapı aralarında yanlara dizili, az (metrobüs = ayakta yolculuk)
	var n: int = 0
	for part2 in [[st, FZ0 + 2.0, FZ1 - 0.4, 0.0], [rst, RZ0 + 0.5, RZ1 - 0.4, -PIV]]:
		var pb: Array = part2
		var s3: SurfaceTool = pb[0]
		var o2: float = float(pb[3])
		var z: float = float(pb[1])
		while z < float(pb[2]):
			if not _in_door(z):
				for sx in [-0.92, 0.92]:
					_seat(s3, float(sx), z, 0.44, o2)
					n += 1
					if n % 4 != 0:
						# v133: önce iskeletli model (ön bölüm _root, arka bölüm _rear yerel uzayında), olmazsa kutu kişi
						var ypar: Node3D = _root if o2 == 0.0 else _rear
						if not _ay.oturt(ypar, n, Vector3(float(sx), FLOOR + 0.56, z + o2 + 0.06), 0.0, -1.0 if float(sx) < 0.0 else 1.0):
							_sitter(s3, Vector3(float(sx), FLOOR, z + o2), shirts[n % 7], hairs[n % 4], n)
			z += 0.8
	_mesh(_root, st, _mat)
	_mesh(_root, sg, _glass_mat).sorting_offset = -1.0
	_mesh(_root, sl, _lamp_mat)
	_mesh(_rear, rst, _mat)
	_mesh(_rear, rsg, _glass_mat).sorting_offset = -1.0
	_mesh(_rear, rsl, _lamp_mat)
	# körük: 6 kıvrım çerçevesi (koyu kauçuk) + döner tabla
	for i in 6:
		var fn: Node3D = Node3D.new()
		fn.position = Vector3(0.0, 0.0, PIV)
		_root.add_child(fn)
		var fs: SurfaceTool = _new_st()
		var fz: float = FZ1 + 0.1 + float(i) * 0.2 - PIV
		var rub: Color = _c(0.11, 0.11, 0.12) if i % 2 == 0 else _c(0.17, 0.17, 0.18)
		for sx in [-1.0, 1.0]:
			_lb(fs, float(sx) * (HX - 0.05), FLOOR, fz - 0.1, float(sx) * (HX + 0.08), CEIL + 0.05, fz + 0.1, rub)
		_lb(fs, -HX - 0.05, CEIL - 0.05, fz - 0.1, HX + 0.05, CEIL + 0.08, fz + 0.1, rub)
		_mesh(fn, fs, _mat)
		_folds.append([fn, (float(i) + 0.5) / 6.0])
	var tn: Node3D = Node3D.new()
	tn.position = Vector3(0.0, 0.0, PIV)
	_root.add_child(tn)
	var ts: SurfaceTool = _new_st()
	for k in 12:
		var a0: float = float(k) * TAU / 12.0
		var a1: float = float(k + 1) * TAU / 12.0
		var r: float = 1.05
		var col: Color = _c(0.42, 0.43, 0.45) if k % 2 == 0 else _c(0.36, 0.37, 0.39)
		ts.set_color(col)
		ts.set_normal(Vector3.UP)
		ts.add_vertex(Vector3(0.0, FLOOR + 0.01, 0.0))
		ts.add_vertex(Vector3(cos(a0) * r, FLOOR + 0.01, sin(a0) * r * 0.6))
		ts.add_vertex(Vector3(cos(a1) * r, FLOOR + 0.01, sin(a1) * r * 0.6))
	_mesh(tn, ts, _mat)
	_folds.append([tn, 0.5])
	# ışıklar
	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, CEIL - 0.3, -4.5)
	_light.omni_range = 8.0
	_light.light_energy = 0.0
	_light.shadow_enabled = false
	_root.add_child(_light)
	_light2 = OmniLight3D.new()
	_light2.position = Vector3(0.0, CEIL - 0.3, 4.5 - PIV)
	_light2.omni_range = 8.0
	_light2.light_energy = 0.0
	_light2.shadow_enabled = false
	_rear.add_child(_light2)
	# LED yazı
	_led = Label3D.new()
	_led.font = FONT
	_led.font_size = 28
	_led.pixel_size = 0.0035
	_led.modulate = Color(1.0, 0.6, 0.1)
	_led.outline_size = 0
	_led.position = Vector3(0.0, CEIL - 0.3, FZ0 + 0.57)
	_led.text = ""
	_root.add_child(_led)
	# reklam şeridi
	for ai in ADS.size():
		var lab: Label3D = Label3D.new()
		lab.font = FONT
		lab.font_size = 22
		lab.pixel_size = 0.003
		lab.modulate = [Color(1.0, 0.5, 0.15), Color(0.3, 0.6, 1.0), Color(0.95, 0.3, 0.3), Color(0.4, 0.85, 0.5)][ai]
		lab.outline_size = 4
		lab.outline_modulate = Color(1, 1, 1, 0.9)
		var sx6: float = -1.0 if ai % 2 == 0 else 1.0
		var par: Node3D = _root if ai < 2 else _rear
		var lz: float = (-6.0 + float(ai) * 2.6) if ai < 2 else (3.0 + float(ai - 2) * 2.8 - PIV)
		lab.position = Vector3(sx6 * (HX - 0.4), CEIL - 0.12, lz)
		lab.rotation = Vector3(0.0, -sx6 * PI * 0.5, 0.0)
		par.add_child(lab)
		lab.text = ADS[ai]
	# kapı kanatları: her kapıda iki yanda ikişer kanat (yalnız perona bakan taraf açılır)
	for dz in DOORS:
		var dzf: float = float(dz)
		var rear: bool = dzf > PIV
		var parent: Node3D = _rear if rear else _root
		var o3: float = -PIV if rear else 0.0
		var row: Array = []
		for sx in [-1.0, 1.0]:
			for side in [-1.0, 1.0]:
				var dn: Node3D = Node3D.new()
				parent.add_child(dn)
				var ds: SurfaceTool = _new_st()
				var x: float = float(sx) * HX
				_lb(ds, x - 0.02, FLOOR + 0.02, -DHALF * 0.5, x + 0.02, 2.38, DHALF * 0.5, _c(0.88, 0.88, 0.86))
				_lb(ds, x - 0.025, 0.85, -DHALF * 0.4, x + 0.025, 2.25, DHALF * 0.4, _c(0.32, 0.4, 0.45))
				_lb(ds, x - float(sx) * 0.05, 1.0, -0.02, x - float(sx) * 0.03, 1.8, 0.02, yellow)
				_mesh(dn, ds, _mat)
				dn.position = Vector3(0.0, 0.0, dzf + o3 + float(side) * DHALF * 0.5)
				row.append(dn)
		row.append(dzf + o3)
		_doors.append(row)
	# oyuncu (başsız, direğe tutunur) + ayaktakiler
	var me_n: MeshInstance3D = MeshInstance3D.new()
	me_n.mesh = _stander_mesh(_c(0.16, 0.2, 0.34), _c(0.8, 0.6, 0.45), _c(0.1, 0.1, 0.1), 0, false)
	me_n.material_override = _mat
	me_n.position = Vector3(ME.x, FLOOR, ME.z)
	_root.add_child(me_n)
	var spots: Array = [Vector3(0.15, 0, -3.4), Vector3(0.5, 0, -2.2), Vector3(0.1, 0, -1.9), Vector3(-0.5, 0, -1.4),
		Vector3(0.0, 0, -4.2), Vector3(-0.6, 0, -5.2), Vector3(0.3, 0, -5.7), Vector3(-0.2, 0, -6.4), Vector3(0.5, 0, -7.1),
		Vector3(0.0, 0, -0.8), Vector3(-0.5, 0, -0.2), Vector3(0.4, 0, 0.0),
		Vector3(0.1, 0, 0.9), Vector3(-0.4, 0, 1.1),
		Vector3(0.2, 0, 2.2), Vector3(-0.5, 0, 2.6), Vector3(0.5, 0, 3.3), Vector3(-0.1, 0, 3.8), Vector3(0.0, 0, 4.9),
		Vector3(-0.5, 0, 5.4), Vector3(0.45, 0, 6.0), Vector3(-0.2, 0, 6.7), Vector3(0.3, 0, 7.4), Vector3(-0.4, 0, 8.0)]
	for i2 in N_STAND:
		var sn: MeshInstance3D = MeshInstance3D.new()
		var kk: int = (i2 * 7 + 3) % 13
		sn.mesh = _stander_mesh(shirts[(i2 * 3) % 7], [_c(0.86, 0.66, 0.5), _c(0.72, 0.52, 0.38), _c(0.92, 0.74, 0.6)][i2 % 3], hairs[i2 % 4], kk, true)
		sn.material_override = _mat
		var sp: Vector3 = spots[i2]
		var in_rear: bool = sp.z > PIV + 0.4
		var mid: bool = absf(sp.z - PIV) <= 0.4
		sp.y = FLOOR
		if in_rear:
			sp.z -= PIV
			_rear.add_child(sn)
		else:
			_root.add_child(sn)
		sn.position = sp
		sn.rotation = Vector3(0.0, float((i2 * 53) % 360) * PI / 180.0 * 0.6 - 0.9, 0.0)
		if _ay.ayakta(sn, i2, 2.35):
			sn.mesh = null                                                          # v133: kutu yerine model (sallanma tutucuda)
		_standers.append([sn, sp, sn.rotation.y, mid])


func _mb():
	return _wd.main.metrobus


func _veh() -> Dictionary:
	return _mb()._veh


func _riding() -> bool:
	return ENABLED and _wd != null and bool(_mb().riding) and not _veh().is_empty()


func _xf() -> Transform3D:
	var pose: Array = _wd.main.traffic.pose_of(_veh())
	var w: Vector3 = _wd.p3(pose[0], 0.0)
	return Transform3D(TR.tilt(w, _wd.yaw_of(pose[1]), 2.0), w)


func _veh_yaw() -> float:
	var pose: Array = _wd.main.traffic.pose_of(_veh())
	return _wd.yaw_of(pose[1])


func cam_on() -> bool:
	return _in and _riding()


# world3d._update_vehicles ve metrobus_kapi3d: içeriden bakarken bindiğin metrobüsün dış gövdesi/siluetleri çizilmez.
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
	var head: Vector3 = xf * Vector3(ME.x + sin(_t * 1.7) * 0.015, FLOOR + 1.62, ME.z + _lean * 0.08)
	var look: Vector3 = Basis(Vector3.UP, float(_wd.yaw)) * (Basis(Vector3.RIGHT, -(float(_wd.pitch) - 0.5) * 0.9) * Vector3(0.0, 0.0, -1.0))
	cam.global_position = head
	cam.look_at(head + look, Vector3.UP)


func _rush() -> bool:
	var RITIM = preload("res://world3d/sehir_ritmi3d.gd")      # v200 D10: saat tablosu (hafta sonu sabahı sakin)
	if RITIM.ENABLED:
		return RITIM.yogun_saat()
	var h: float = Game.hour()
	return (h >= 7.0 and h < 10.0) or (h >= 17.0 and h < 20.0)


# Sıradaki istasyon adı (aracın yönünde en yakın istasyon).
func _next_name(v: Dictionary) -> String:
	var mb = _mb()
	var s: float = float(v.get("s", 0.0))
	var dir: float = float(v.get("dir", 1.0))
	var best: float = 1e12
	var nm: String = "—"
	for e in mb._st:
		var d: float = (float(e["s"]) - s) * dir
		if d > 4.0 and d < best:
			best = d
			nm = String(e["n"])
	return nm.to_upper()


# Peron hangi tarafta: istasyon merkezinin aracın yerel x işareti.
func _platform_side(xf: Transform3D, si: int) -> float:
	var mb = _mb()
	if si < 0 or si >= mb._st.size():
		return 0.0
	var c: Vector3 = _wd.p3(mb._st[si]["c"], 0.0)
	var loc: Vector3 = xf.affine_inverse() * c
	return -1.0 if loc.x < 0.0 else 1.0


func _process(delta: float) -> void:
	if _root == null:
		return
	var riding: bool = _riding()
	if riding and not _was_riding:
		_in = DEFAULT_IN
		_wd.yaw = _veh_yaw()
		_wd.pitch = 0.55
		_prev_vy = _wd.yaw
		_bend_vy = _wd.yaw
		_bend = 0.0
		_soz_t = _rng.randf_range(14.0, 26.0)
		var many: int = N_STAND if _rush() else 15
		for i in _standers.size():
			(_standers[i][0] as Node3D).visible = i < many
		if _in:
			_wd.main._on_toast("Metrobüsün içindesin, direğe tutundun. Fareyle etrafa bak, V ile dışarıdan kamera." + (" Saat iş saati: sardalye kutusu." if _rush() else ""))
	_was_riding = riding
	if not riding or not _in:
		_root.visible = false
		return
	_root.visible = true
	_t += delta
	var xf: Transform3D = _xf()
	_root.global_transform = xf
	var nk: float = float(_wd.night_k)
	_lamp_mat.emission_energy_multiplier = 0.5 + 1.8 * nk
	_light.light_energy = 1.0 * nk
	_light2.light_energy = 1.0 * nk
	# körük: dönüş hızına göre arka bölüm körük ekseninde döner
	var vy: float = _veh_yaw()
	var rate: float = wrapf(vy - _bend_vy, -PI, PI) / maxf(delta, 0.001)
	_bend_vy = vy
	_bend = lerpf(_bend, clampf(-rate * BEND_K, -BEND_MAX, BEND_MAX), clampf(delta * 2.0, 0.0, 1.0))
	_rear.rotation = Vector3(0.0, _bend, 0.0)
	for f in _folds:
		(f[0] as Node3D).rotation = Vector3(0.0, _bend * float(f[1]), 0.0)
	# fren / kalkış
	var v: Dictionary = _veh()
	var spd: float = float(v.get("speed", 0.0))
	var hold: float = float(v.get("hold", 0.0))
	if hold > 0.0:
		spd = 0.0
	var acc: float = (spd - _prev_speed) / maxf(delta, 0.001)
	_prev_speed = spd
	_lean = lerpf(_lean, clampf(-acc / 120.0, -1.0, 1.0), clampf(delta * 3.0, 0.0, 1.0))
	for i2 in _standers.size():
		var e: Array = _standers[i2]
		var sn: Node3D = e[0]
		if not sn.visible:
			continue
		var sway: float = _bend * 0.35 if bool(e[3]) else 0.0
		sn.rotation = Vector3(_lean * 0.12 + sin(_t * 1.5 + float(i2)) * 0.02, float(e[2]) + sway, sin(_t * 1.9 + float(i2) * 0.7) * 0.035 - _bend * 0.08)
	# v133: model şoför direksiyonu körük açısıyla (dönüş hızı) çevirir, yolcular kipine göre kıpırdar
	if not _sofor.is_empty():
		_sofor["dir"] = clampf(_bend / BEND_MAX, -1.0, 1.0) * 0.7
	_ay.guncelle(_t)
	# kapılar: istasyonda yalnız perona bakan taraf
	var si: int = int(v.get("at", -1)) if hold > 0.0 else -1
	var open: bool = si >= 0 and hold > 0.4
	if si >= 0:
		_door_side = _platform_side(xf, si)
	_door_k = move_toward(_door_k, 1.0 if open else 0.0, delta / 0.7)
	for d in _doors:
		var dz: float = float(d[4])
		for k in 4:
			var dn: Node3D = d[k]
			var sx: float = -1.0 if k < 2 else 1.0
			var sg: float = -1.0 if k % 2 == 0 else 1.0
			var kk: float = _door_k if sx == _door_side else 0.0
			dn.position = Vector3(sx * minf(kk * 2.0, 1.0) * 0.1, 0.0, dz + sg * DHALF * 0.5 + sg * maxf(kk * 2.0 - 1.0, 0.0) * DHALF * 0.85)
	# LED
	var mb = _mb()
	if si >= 0 and si < mb._st.size():
		_led.text = String(mb._st[si]["n"]).to_upper()
	else:
		_led.text = "SIRADAKİ: " + _next_name(v)
	# anons / yolcu halleri
	_soz_t -= delta
	if _soz_t <= 0.0:
		_soz_t = _rng.randf_range(28.0, 50.0)
		_wd.main._on_toast(SOZ[_rng.randi() % SOZ.size()])
