extends Node3D
# v71 U3e: vapur salonu (1. kat kapalı salon). Yalnız oyuncunun bindiği yolcu vapurunda çizilir.
#  * Kıç güvertesinin solunda merdiven ağzı (koyu kapak, korkuluk, "SALON" tabelası); merdiven salona iner.
#  * Salon: muşamba döşeme, krem duvarlar, pencere bandı (dışarısı görünür), floresan tavan lambaları,
#    ortada koridorlu ahşap sıralar, oturan yolcular, önde çay ocağı (semaver, ince belli bardaklar, tost
#    makinesi), koridorda tepsiyle gidip gelen çaycı, can yeleği dolabı, gidilecek iskele tabelası.
#  * Oyuncu salondayken (vapur_hatti.deck.y < DECK_Y - 0.8) vapurun dış gövdesi gizlenir (world3d
#    _update_vehicles → hidden_vehicle) ve kamera salonun içinde tutulur (world3d _update_camera → cam_fix).
# Yerel eksenler vapur gövdesiyle aynı (world3d/vehicle_mesh.gd ferry): x sancak, y yukarı (su hattı 0), z kıça.
# KAPATMA: ENABLED = false → salon çizilmez, gövde gizlenmez; salonu tamamen kapatmak için (merdiven de
#   yürünmesin) world/vapur_hatti.gd → SALON = false.

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const AY = preload("res://world3d/arac_yolcu3d.gd")   # v134 F1b-2d: salon yolcuları iskeletli model (AY.ENABLED kapatır)
const VH = preload("res://world/vapur_hatti.gd")
const TR = preload("res://world3d/terrain3d.gd")
const HV = preload("res://world3d/halic_vapur3d.gd")   # v92: Haliç tipinde salon da ölçeklenir
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const WATER_Y: float = -0.7
const FLOOR: float = 0.45                   # VH.SALON_Y
const CEIL: float = 2.95                    # 1. kat tavanı (kıç güvertesi 3.02'nin altı)
const HX: float = 3.6                       # iç duvar (gövde 8 m)
const Z0: float = -15.0                     # ön duvar
const Z1: float = 15.45                     # arka duvar
const WIN0: float = 1.55                    # pencere altı
const WIN1: float = 2.45                    # pencere üstü
const ROW0: float = -11.5
const ROW_DZ: float = 1.75
const ROWS: int = 13
const ST_X0: float = -3.55                  # merdiven (VH.deck_h ile aynı)
const ST_X1: float = -2.75
const ST_Z0: float = 12.9
const ST_Z1: float = 15.45

var _wd = null
var _root: Node3D
var _mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _waiter: Node3D
var _dest: Label3D
var _lights: Array = []
var _t: float = 0.0
var _ay = AY.new()
var _dest_t: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(wd) -> void:
	_wd = wd
	if not ENABLED or not VH.SALON:
		set_process(false)
		return
	_rng.seed = 71
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat = StandardMaterial3D.new()
	_glass_mat.albedo_color = Color(0.55, 0.7, 0.8, 0.16)
	_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass_mat.roughness = 0.1
	_glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.albedo_color = Color(0.95, 0.97, 1.0)
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(0.92, 0.96, 1.0)
	_lamp_mat.emission_energy_multiplier = 1.4
	_root = Node3D.new()
	_root.name = "VapurSalonu"
	_root.visible = false
	add_child(_root)
	_build()


func _c(r: float, g: float, b: float) -> Color:
	return Color(r, g, b, 1.0)


# İki köşe arası kutu (min → max).
func _lb(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col: Color) -> void:
	VM.box(st, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), col)


func _mesh(st: SurfaceTool, mat: Material, shadow: bool) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)
	return mi


func _label(text: String, pos: Vector3, yaw: float, size: int, col: Color) -> Label3D:
	var lb: Label3D = Label3D.new()
	lb.text = text
	lb.font = FONT
	lb.font_size = size
	lb.pixel_size = 0.004
	lb.modulate = col
	lb.outline_size = 0
	lb.position = pos
	lb.rotation = Vector3(0.0, yaw, 0.0)
	_root.add_child(lb)
	return lb


# Oturan yolcu: yüzü -z (pruvaya) bakar. at.y = döşeme.
func _sitter(st: SurfaceTool, at: Vector3, shirt: Color, hair: Color, kind: int) -> void:
	var skin: Color = [_c(0.86, 0.66, 0.5), _c(0.72, 0.52, 0.38), _c(0.92, 0.74, 0.6)][kind % 3]
	var trou: Color = [_c(0.2, 0.22, 0.28), _c(0.3, 0.26, 0.2), _c(0.15, 0.15, 0.17)][(kind >> 2) % 3]
	VM.box(st, at + Vector3(0, 0.95, 0.06), Vector3(0.42, 0.55, 0.26), shirt)                      # gövde
	VM.box(st, at + Vector3(0, 0.6, -0.15), Vector3(0.38, 0.14, 0.42), trou)                       # uyluk
	VM.box(st, at + Vector3(0, 0.28, -0.36), Vector3(0.34, 0.5, 0.14), trou)                       # bacak
	VM.box(st, at + Vector3(0, 1.35, 0.06), Vector3(0.22, 0.24, 0.22), skin)                       # baş
	VM.box(st, at + Vector3(0, 1.49, 0.08), Vector3(0.23, 0.08, 0.23), hair)
	match kind % 5:
		0:                                                                       # gazete okuyan amca
			VM.box(st, at + Vector3(0, 1.08, -0.28), Vector3(0.62, 0.42, 0.02), _c(0.88, 0.86, 0.8))
		1:                                                                       # elinde çay
			VM.box(st, at + Vector3(0.16, 0.86, -0.22), Vector3(0.06, 0.09, 0.06), _c(0.62, 0.18, 0.08))
		2:                                                                       # telefona bakan genç
			VM.box(st, at + Vector3(0, 0.98, -0.26), Vector3(0.08, 0.14, 0.02), _c(0.08, 0.08, 0.1))
		3:                                                                       # başörtülü teyze, kucakta poşet
			VM.box(st, at + Vector3(0, 1.4, 0.07), Vector3(0.27, 0.3, 0.27), [_c(0.55, 0.2, 0.3), _c(0.25, 0.35, 0.55), _c(0.85, 0.8, 0.7)][kind % 3])
			VM.box(st, at + Vector3(0, 0.78, -0.3), Vector3(0.3, 0.22, 0.16), _c(0.95, 0.95, 0.93))
		_:
			pass


# v134: oturan yolcu iskeletli modelle; kutu kişideki "tip" korunur (0 gazete, 1 çay, 2 telefon, 3 başörtülü teyze).
func _yolcu(at: Vector3, kind: int, i: int) -> bool:
	var ad: String = ""
	var el: String = ""
	match kind % 5:
		0:
			el = "gazete"
			ad = ["yaya_amca_1", "yaya_hoduk_2", "yaya_amca_3"][i % 3]
		1:
			el = "cay"
		2:
			el = "telefon"
			ad = ["yaya_genc_1", "yaya_asosyal_1", "yaya_genc_2", "ogrenci"][i % 4]
		3:
			el = "-"
			ad = ["yaya_teyze_1", "yaya_teyze_2", "teyze", "yaya_teyze_3"][i % 4]
		_:
			pass
	return _ay.oturt(_root, i, Vector3(at.x, at.y + 0.55, at.z + 0.08), 0.0, -1.0 if at.x < 0.0 else 1.0, ad, el)


func _build() -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var floor_c: Color = _c(0.36, 0.42, 0.38)
	var cream: Color = _c(0.88, 0.84, 0.74)
	var panel: Color = _c(0.48, 0.32, 0.2)
	var white: Color = _c(0.93, 0.93, 0.9)
	var frame: Color = _c(0.75, 0.62, 0.3)
	var wood: Color = _c(0.56, 0.35, 0.18)
	var iron: Color = _c(0.2, 0.2, 0.22)
	# döşeme (muşamba) + koridor şeridi
	_lb(st, -HX, FLOOR - 0.06, Z0, HX, FLOOR, Z1, floor_c)
	_lb(st, -0.55, FLOOR, Z0 + 0.2, 0.55, FLOOR + 0.006, Z1 - 0.6, _c(0.5, 0.18, 0.14))      # kırmızı yolluk
	# tavan (merdiven ağzı açık)
	_lb(st, ST_X1 + 0.05, CEIL, Z0, HX, CEIL + 0.05, Z1, white)
	_lb(st, -HX, CEIL, Z0, ST_X1 + 0.05, CEIL + 0.05, ST_Z0, white)
	# yan duvarlar: pencere altı ahşap lambri, üstü krem; pencere bandı açık + dikmeler + cam
	for sx in [-1.0, 1.0]:
		var x0: float = HX * sx
		var x1: float = (HX + 0.08) * sx
		_lb(st, x0, FLOOR, Z0, x1, WIN0, Z1, panel)
		_lb(st, x0, WIN1, Z0, x1, CEIL, Z1, cream)
		_lb(st, x0 - 0.06 * sx, WIN0 - 0.05, Z0, x0, WIN0 + 0.03, Z1, frame)               # pencere pervazı
		var z: float = Z0
		while z <= Z1 + 0.01:
			_lb(st, x0, WIN0, z - 0.06, x1, WIN1, z + 0.06, frame)                             # dikme
			z += 1.5
	# ön duvar: ortada pruvaya bakan pencereler
	_lb(st, -HX, FLOOR, Z0 - 0.08, HX, WIN0, Z0, panel)
	_lb(st, -HX, WIN1, Z0 - 0.08, HX, CEIL, Z0, cream)
	for xi in range(-3, 4):
		_lb(st, float(xi) * 1.2 - 0.06, WIN0, Z0 - 0.08, float(xi) * 1.2 + 0.06, WIN1, Z0, frame)
	# arka duvar: kapalı, kıç güvertesine çıkış merdivenden
	_lb(st, -HX, FLOOR, Z1, HX, CEIL, Z1 + 0.08, cream)
	_lb(st, -HX, FLOOR, Z1 - 0.02, HX, WIN0, Z1, panel)
	# sıralar: koridorun iki yanında, yüzü pruvaya; arkalık kıça doğru
	var seat_free: Array = []
	var nsit: int = 0
	_ay.en_cok = 70
	for s0 in VH.SEATS:
		var sa: Array = s0
		if absf(float(sa[2]) - FLOOR) < 0.05:
			seat_free.append(Vector2(float(sa[0]), float(sa[1])))
	for i in ROWS:
		var zr: float = ROW0 + float(i) * ROW_DZ
		for sx2 in [-1.0, 1.0]:
			var xa: float = 0.75 * sx2
			var xb: float = (HX - 0.05) * sx2
			var lo: float = minf(xa, xb)
			var hi: float = maxf(xa, xb)
			_lb(st, lo, FLOOR + 0.41, zr - 0.24, hi, FLOOR + 0.49, zr + 0.22, wood)               # oturak
			_lb(st, lo, FLOOR + 0.52, zr + 0.2, hi, FLOOR + 1.02, zr + 0.26, wood)                # arkalık
			_lb(st, lo, FLOOR + 1.0, zr + 0.18, hi, FLOOR + 1.05, zr + 0.3, wood.darkened(0.2))   # tutamak
			for lx in [lo + 0.08, hi - 0.08]:
				_lb(st, lx - 0.03, FLOOR, zr - 0.15, lx + 0.03, FLOOR + 0.41, zr + 0.15, iron)  # ayak
			# yolcular: koltuk başına ~%45, oyuncu koltukları boş
			var sxp: float = lo + 0.35
			while sxp < hi - 0.2:
				var p: Vector2 = Vector2(sxp, zr)
				var free: bool = false
				for q in seat_free:
					if (q as Vector2).distance_to(p) < 0.65:
						free = true
				if not free and _rng.randf() < 0.45:
					var shirt: Color = Color.from_hsv(_rng.randf(), 0.35 + _rng.randf() * 0.4, 0.3 + _rng.randf() * 0.5)
					var hair: Color = [_c(0.1, 0.08, 0.06), _c(0.3, 0.2, 0.12), _c(0.6, 0.6, 0.58), _c(0.75, 0.6, 0.35)][_rng.randi() % 4]
					var kd: int = _rng.randi() % 15
					if not _yolcu(Vector3(sxp, FLOOR, zr), kd, nsit):
						_sitter(st, Vector3(sxp, FLOOR, zr), shirt, hair, kd)
					nsit += 1
				sxp += 0.6
	# çay ocağı (ön sol köşe): tezgâh, semaver, bardaklar, tost makinesi, ekmek dolabı
	_lb(st, -HX, FLOOR, Z0, -0.9, FLOOR + 1.0, Z0 + 1.15, _c(0.62, 0.42, 0.24))
	_lb(st, -HX, FLOOR + 1.0, Z0, -0.85, FLOOR + 1.05, Z0 + 1.25, _c(0.78, 0.78, 0.76))       # paslanmaz tezgâh üstü
	_lb(st, -3.2, FLOOR + 1.05, Z0 + 0.2, -2.7, FLOOR + 1.6, Z0 + 0.7, _c(0.8, 0.8, 0.82))   # semaver gövdesi
	_lb(st, -3.08, FLOOR + 1.6, Z0 + 0.32, -2.82, FLOOR + 1.85, Z0 + 0.58, _c(0.9, 0.9, 0.92)) # demlik
	for k in 6:
		var bx: float = -2.4 + float(k) * 0.13
		_lb(st, bx, FLOOR + 1.05, Z0 + 0.9, bx + 0.06, FLOOR + 1.15, Z0 + 0.96, _c(0.62, 0.18, 0.06))  # tavşan kanı çay
	_lb(st, -1.6, FLOOR + 1.05, Z0 + 0.25, -1.05, FLOOR + 1.22, Z0 + 0.65, _c(0.15, 0.15, 0.16))    # tost makinesi
	_lb(st, -HX, FLOOR + 1.85, Z0, -0.9, FLOOR + 2.3, Z0 + 0.4, _c(0.55, 0.38, 0.22))               # üst dolap
	# çay ocağındaki ocakçı (tezgâhın arkasında, yüzü kıça); v136: iskeletli "cayci" modeli, olmazsa kutu
	var ocak: Node3D = Node3D.new()
	ocak.position = Vector3(-2.02, FLOOR, Z0 + 0.27)
	ocak.rotation = Vector3(0.0, PI, 0.0)
	_root.add_child(ocak)
	if _ay.kisi(ocak, "cayci", "cay", 2.1).is_empty():
		_lb(st, -2.2, FLOOR, Z0 + 0.15, -1.85, FLOOR + 0.95, Z0 + 0.4, _c(0.15, 0.15, 0.18))
		_lb(st, -2.25, FLOOR + 0.95, Z0 + 0.12, -1.8, FLOOR + 1.55, Z0 + 0.42, white)
		_lb(st, -2.13, FLOOR + 1.55, Z0 + 0.16, -1.91, FLOOR + 1.8, Z0 + 0.38, _c(0.84, 0.64, 0.48))
		_lb(st, -2.14, FLOOR + 1.78, Z0 + 0.15, -1.9, FLOOR + 1.85, Z0 + 0.39, _c(0.12, 0.1, 0.08))
	# can yeleği dolapları (tavan altı, turuncu kapaklı) ve yangın tüpü
	for k2 in 5:
		var cz: float = -9.0 + float(k2) * 5.0
		for sx3 in [-1.0, 1.0]:
			_lb(st, (HX - 0.5) * sx3 - 0.25, CEIL - 0.32, cz - 0.6, (HX - 0.5) * sx3 + 0.25, CEIL - 0.02, cz + 0.6, _c(0.92, 0.45, 0.1))
	_lb(st, 3.3, FLOOR, Z1 - 0.6, 3.5, FLOOR + 0.55, Z1 - 0.4, _c(0.8, 0.08, 0.06))
	# merdiven: kıç güvertesinden salona 9 basamak + korkuluk
	var n: int = 9
	for k3 in n:
		var f0: float = float(k3) / float(n)
		var f1: float = float(k3 + 1) / float(n)
		var za: float = lerpf(ST_Z1, ST_Z0, f0)
		var zb: float = lerpf(ST_Z1, ST_Z0, f1)
		var top: float = lerpf(VH.DECK_Y, FLOOR, f1)
		_lb(st, ST_X0, FLOOR, zb, ST_X1, top, za, _c(0.4, 0.4, 0.42))
		_lb(st, ST_X0, top, zb, ST_X1, top + 0.02, zb + 0.06, _c(0.85, 0.7, 0.2))               # basamak burnu
		_lb(st, ST_X1 + 0.02, top, zb - 0.02, ST_X1 + 0.06, top + 0.95, zb + 0.02, iron)          # korkuluk dikmesi
		_lb(st, ST_X1 + 0.01, top + 0.92, zb, ST_X1 + 0.07, top + 0.97, za, wood)                 # küpeşte
	# kıç güvertesinde merdiven ağzı: koyu kapak çerçevesi + korkuluk (gövdenin güverte yüzeyinin hemen üstü)
	var dy: float = VH.DECK_Y + 0.035                  # vapur3d güverte zemini DECK_Y+0.02'de biter
	_lb(st, ST_X0, dy, ST_Z0, ST_X1, dy + 0.015, ST_Z1 - 0.35, _c(0.08, 0.08, 0.09))
	_lb(st, ST_X1, dy, ST_Z0, ST_X1 + 0.06, dy + 1.0, ST_Z1 - 0.5, iron)
	_lb(st, ST_X1, dy + 0.95, ST_Z0, ST_X1 + 0.06, dy + 1.02, ST_Z1 - 0.5, _c(0.85, 0.7, 0.2))
	_lb(st, ST_X0, dy, ST_Z0 - 0.06, ST_X1 + 0.06, dy + 1.0, ST_Z0, iron)
	_mesh(st, _mat, true)
	# cam bandı (yanlar + ön)
	var sg: SurfaceTool = SurfaceTool.new()
	sg.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sx4 in [-1.0, 1.0]:
		_lb(sg, (HX + 0.03) * sx4, WIN0, Z0, (HX + 0.05) * sx4, WIN1, Z1, Color.WHITE)
	_lb(sg, -HX, WIN0, Z0 - 0.05, HX, WIN1, Z0 - 0.03, Color.WHITE)
	_mesh(sg, _glass_mat, false)
	# floresan lambalar (iki sıra)
	var sl: SurfaceTool = SurfaceTool.new()
	sl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lz: float = Z0 + 1.5
	while lz < Z1 - 1.0:
		for lx2 in [-1.9, 1.9]:
			_lb(sl, lx2 - 0.07, CEIL - 0.05, lz - 0.6, lx2 + 0.07, CEIL, lz + 0.6, Color.WHITE)
		lz += 3.0
	_mesh(sl, _lamp_mat, false)
	for lz2 in [-9.0, 0.5, 10.0]:
		var om: OmniLight3D = OmniLight3D.new()
		om.position = Vector3(0.0, CEIL - 0.4, lz2)
		om.omni_range = 9.0
		om.light_energy = 0.9
		om.light_color = Color(0.95, 0.97, 1.0)
		om.shadow_enabled = false
		_root.add_child(om)
		_lights.append(om)
	# tabelalar
	_label("ÇAY OCAĞI", Vector3(-2.25, FLOOR + 2.15, Z0 + 0.42), 0.0, 44, Color(0.98, 0.85, 0.4))
	_label("Çay 15 ₺ · Tost 45 ₺ · Simit 20 ₺\nKart geçer (bazen)", Vector3(-2.25, FLOOR + 1.98, Z0 + 0.42), 0.0, 22, Color(0.95, 0.95, 0.92))
	_label("CAN YELEKLERİ YUKARIDADIR\nDOLABI ÇAY İÇİN AÇMAYINIZ", Vector3(0.0, CEIL - 0.25, Z1 - 0.1), PI, 24, Color(0.15, 0.15, 0.18))
	_label("SALON · AŞAĞI", Vector3(ST_X1 + 0.1, VH.DECK_Y + 1.3, ST_Z0 - 0.1), 0.0, 40, Color(0.98, 0.85, 0.4))
	_dest = _label("", Vector3(1.6, CEIL - 0.25, Z0 + 0.05), 0.0, 34, Color(1.0, 0.55, 0.15))
	# koridorda gidip gelen çaycı (tepsi + bardaklar); v136: gövde iskeletli "cayci" modeli ("tepsi" kipi), tepsi sağ elde
	_waiter = Node3D.new()
	_root.add_child(_waiter)
	var model: bool = not _ay.kisi(_waiter, "cayci", "tepsi", 0.9).is_empty()
	var ty: float = 1.32 if model else 1.1                                       # model eli biraz daha yukarıda
	var tx: float = 0.2 if model else 0.0                                        # model sağ eli (+X) önde
	var sc: SurfaceTool = SurfaceTool.new()
	sc.begin(Mesh.PRIMITIVE_TRIANGLES)
	if not model:
		VM.box(sc, Vector3(0, 0.42, 0), Vector3(0.34, 0.84, 0.22), _c(0.12, 0.12, 0.14))
		VM.box(sc, Vector3(0, 1.12, 0), Vector3(0.44, 0.58, 0.26), white)
		VM.box(sc, Vector3(0, 1.55, 0), Vector3(0.22, 0.25, 0.22), _c(0.8, 0.6, 0.45))
		VM.box(sc, Vector3(0, 1.7, 0.02), Vector3(0.23, 0.08, 0.23), _c(0.1, 0.08, 0.06))
		VM.box(sc, Vector3(0.0, 1.05, -0.35), Vector3(0.12, 0.08, 0.5), _c(0.12, 0.12, 0.14))   # kol
	VM.box(sc, Vector3(tx, ty, -0.55), Vector3(0.36, 0.02, 0.3), _c(0.75, 0.75, 0.76))         # tepsi
	for k4 in 4:
		VM.box(sc, Vector3(tx - 0.1 + float(k4 % 2) * 0.2, ty + 0.06, -0.62 + float(k4 >> 1) * 0.14), Vector3(0.05, 0.1, 0.05), _c(0.62, 0.18, 0.06))
	var cm: MeshInstance3D = MeshInstance3D.new()
	cm.mesh = sc.commit()
	cm.material_override = _mat
	_waiter.add_child(cm)


# --- oyuncunun vapuru ve salon durumu ---
func _vl():
	if _wd == null or _wd.main == null:
		return null
	return _wd.main.vapur


func _riding_ok() -> bool:
	var vl = _vl()
	if vl == null or not bool(vl.riding) or (vl._veh as Dictionary).is_empty():
		return false
	if bool(vl.car_boat) or bool(vl.with_car) or not VH.DECK_WALK:
		return false
	return true


func _ship_xf() -> Transform3D:
	var vl = _vl()
	var pose: Array = _wd.main.traffic.pose_of(vl._veh)
	var w: Vector3 = _wd.p3(pose[0], WATER_Y)
	return HV.ship_xf(_wd.main.traffic, vl._veh, Transform3D(TR.tilt(w, _wd.yaw_of(pose[1]), 2.0), w))


# Oyuncu salonda mı (merdivenin alt yarısı dahil): gövde gizlenir, kamera içeride.
func inside() -> bool:
	if not ENABLED or not VH.SALON or not _riding_ok():
		return false
	return float(_vl().deck.y) < VH.DECK_Y - 0.8


# world3d._update_vehicles: bu araç örneği çizilmesin (boşsa hiçbiri).
func hidden_vehicle() -> Dictionary:
	if not inside():
		return {}
	return _vl()._veh


# world3d._update_camera: kamera konumunu salonun içine kıstır (yerel eksende).
func cam_fix(pos: Vector3) -> Vector3:
	var xf: Transform3D = _ship_xf()
	var l: Vector3 = xf.affine_inverse() * pos
	l.x = clampf(l.x, -HX + 0.3, HX - 0.3)
	l.y = clampf(l.y, FLOOR + 1.0, CEIL - 0.2)
	l.z = clampf(l.z, Z0 + 0.4, Z1 - 0.4)
	return xf * l


func _process(delta: float) -> void:
	if _root == null:
		return
	if not _riding_ok():
		_root.visible = false
		return
	_t += delta
	_root.visible = true
	var xf: Transform3D = _ship_xf()
	_root.transform = xf
	var ins: bool = inside()
	for om in _lights:
		(om as OmniLight3D).visible = ins
	if ins:
		_ay.guncelle(_t)                                                   # v134: yolcular yalnız salondayken kıpırdar
	# çaycı koridorda kıçtan pruvaya gidip gelir, uçlarda döner
	var span: float = 22.0
	var ph: float = fmod(_t * 0.7, span * 2.0)
	var zc: float = -12.0 + (ph if ph < span else span * 2.0 - ph)
	_waiter.position = Vector3(0.0, FLOOR, zc)
	_waiter.rotation = Vector3(0.0, PI if ph < span else 0.0, 0.0)       # tepsi yürüdüğü yöne (-z önü)
	_dest_t -= delta
	if _dest_t <= 0.0:
		_dest_t = 1.0
		var vl = _vl()
		var dv: float = float(vl._veh.get("dir", 1.0))
		var di: int = vl._term_of(int(vl._veh.get("path", 0)), 1 if dv > 0.0 else 0)
		var dn: String = String(vl.terms[di]["name"]) if di >= 0 and di < (vl.terms as Array).size() else ""
		_dest.text = ("→ " + dn.to_upper()) if dn != "" else ""
