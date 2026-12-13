extends Node3D
# v140 F1b-2f: T1 tramvayının içi (world/tramvay.gd ile binilen eklemli Citadis tarzı tramvay).
# otobus_ici3d / metrobus_ici3d düzeni, ama gövde 4 modül + 3 körük: her modülün içi ayrı düğüm, her kare
# tramvay3d.module_xf ile kendi kurp konumuna oturur → içeriden bakınca da tramvay virajda kıvrılır, körük
# geçişinde ön modülün açıyla döndüğü görülür.
#  * Alçak taban: gri kaymaz döşeme, kapı önlerinde sarı şerit, geniş cam bandı, açık gri duvarlar, gümüş
#    direkler ve tavan tutamak boruları, direklerde kırmızı "durak" düğmeleri.
#  * Koltuklar karşılıklı (vis-à-vis) dörtlüler: solda ikili, sağda tekli sıra; turkuaz döşemeli.
#  * Ön kabinde vatman (iskeletli model, otobüs şoförü tarifi), kumanda masası, cam bölme; arka uçta kapalı kabin.
#  * Körüklerde döner tabla, akordeon yan duvarlar.
#  * Tavanda turuncu LED "SONRAKİ DURAK", pencere üstünde parodi reklam şeridi, T1 hat şeridi.
#  * Oturan yolcular ve ayaktakiler iskeletli modeller (arac_yolcu3d); 07-10 ve 17-20 arası tıklım tıklım.
#  * Durakta kapılar (iki yanda, tram_kapi3d ile aynı zamanlama) içeriden kayarak açılır.
#  * V: içeriden ↔ dışarıdan kamera.
#  * v141 F1b-2g: B tuşu → kapı önü ↔ körük (orta körüğün döner tablasında ayakta; virajda iki modülün birbirine
#    göre döndüğünü tam ortadan görürsün). Durakta kapı önündeki ayaktakiler gerçekten iner (kapıdan dışarı yürür),
#    yerlerine yeni yolcular biner; kalabalık saatte değişim çok, sakin saatte az. KAPI_DEGIS = false → eski sabit.
# Yerel eksenler tramvay3d gövde planı: x sağ, y yukarı (ray 0), −z ileri; plan z −15..15, modüller MODS.
# Kancalar: world3d.tram_ici (kamera, cam_on), main V tuşu; binilen tramvayın dış gövdesi tramvay3d.hide_v ile,
# yolcu siluetleri/kapı kanatları tram_kapi3d'de gizlenir.
# KAPATMA: ENABLED = false → eski görünüm (tramvay yolculuğu dışarıdan kamerayla).

const ENABLED: bool = true
const DEFAULT_IN: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const AY = preload("res://world3d/arac_yolcu3d.gd")
const TV = preload("res://world/tramvay.gd")
const TV3 = preload("res://world3d/tramvay3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const FLOOR: float = 0.35
const CEIL: float = 2.6
const HX: float = 1.18
const WIN0: float = 0.95
const WIN1: float = 2.25
const CAB: float = 13.3                     # |z| > CAB: kabin (önde vatman, arkada kapalı)
const DHALF: float = 0.6
const OPEN_T: float = 0.7
const ME: Vector3 = Vector3(0.3, 0.0, -2.75)   # oyuncu: ikinci modülde, orta kapının hemen önünde ayakta
const ME_K: Vector3 = Vector3(0.22, 0.0, 0.05)  # v141: körükte (orta körük, JOINTS[1], körük düğümü yereli)
const KORUK_J: int = 1
const KAPI_DEGIS: bool = true               # v141: durakta inen-binen canlandırması
const SOZ: Array = [
	"Vatman zili çaldı: raya yürüyen turist grubu dağıldı, sonra üç metre ileride yine toplandı.",
	"Anons: \"Lütfen kapı önünde durmayınız.\" Kapı önünde duran on iki kişi birbirine baktı, kimse kıpırdamadı.",
	"Bir turist haritayı ters tutmuş; yanındaki amca düzeltti, sonra kendisi de emin olamadı.",
	"Körükte duran genç virajda bir modülden ötekine geçti. Ayakları yerinden oynamadı, kendisi geçti.",
	"Teyze: \"Bu tramvay Eminönü'nde durur mu?\" Bütün vagon aynı anda \"Durur!\" dedi. Teyze yine de inanmadı.",
	"Bir okul gezisi bindi. Tramvayın ses seviyesi ikiye katlandı, öğretmenin sesi yarıya indi.",
	"Cam kenarındaki amca her durakta \"Bizim zamanımızda burası...\" diye başlıyor. Cümle hiç bitmiyor.",
]
const ADS: Array = ["TRENDOŞ · Kargo yarın kapında", "DOYURGAN · Lahmacun raydan hızlı", "TURKCEL · Tünelde de çeker (bazen)",
	"CIVIL · Kuşa çevir", "MARTAŞ · Son durak? Scooter var", "TRENDOŞ · Simit de satıyoruz artık"]

var _wd = null
var _root: Node3D
var _mods: Array = []                       # modül başına Node3D (yerel: modül merkezi)
var _joints: Array = []                     # körük başına Node3D
var _mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _lights: Array = []
var _standers: Array = []                   # [Node3D, modül sırası, yerel konum, yaw]
var _doors: Array = []                      # [Node3D kanat, x işareti, z kayma işareti, kapı yerel z]
var _leds: Array = []
var _sofor: Dictionary = {}
var _me_n: MeshInstance3D
var _me_k: MeshInstance3D
var _korukte: bool = false
var _slots: Array = []                      # v141 kapı önü yerleri (Dictionary; bkz. _slot_kur)
var _durakta: bool = false
var _kapi_soz: bool = false
var _ay = AY.new()
var _in: bool = DEFAULT_IN
var _was_riding: bool = false
var _prev_vy: float = 0.0
var _prev_speed: float = 0.0
var _lean: float = 0.0
var _t: float = 0.0
var _soz_t: float = 25.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_rng.seed = 140
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.8
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat = StandardMaterial3D.new()
	_glass_mat.albedo_color = Color(0.5, 0.62, 0.7, 0.1)
	_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_glass_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.albedo_color = Color(0.95, 0.97, 1.0)
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(0.92, 0.96, 1.0)
	_lamp_mat.emission_energy_multiplier = 0.4
	_ay.en_cok = 70                          # 4 modül: ~32 oturan + ayaktakiler + kapı yedekleri + vatman
	_root = Node3D.new()
	_root.name = "TramvayIci"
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


static func _zc(mi: int) -> float:
	var m: Array = TV3.MODS[mi]
	return (float(m[0]) + float(m[1])) * 0.5


# Modüldeki kapılar (plan z).
static func _mod_doors(mi: int) -> Array:
	var m: Array = TV3.MODS[mi]
	var out: Array = []
	for d in TV3.DOORS:
		if float(d) > float(m[0]) and float(d) < float(m[1]):
			out.append(float(d))
	return out


# Modülün koltuk konabilecek aralıkları (plan z): uçlar, kabin ve kapı önleri çıkarılır.
static func _bays(mi: int) -> Array:
	var m: Array = TV3.MODS[mi]
	var a: float = maxf(float(m[0]) + 0.2, -CAB + 0.25)
	var b: float = minf(float(m[1]) - 0.2, CAB - 0.25)
	var cuts: Array = []
	for d in _mod_doors(mi):
		cuts.append([float(d) - DHALF - 0.35, float(d) + DHALF + 0.35])
	var out: Array = []
	var cur: float = a
	for c in cuts:
		if float(c[0]) > cur:
			out.append([cur, float(c[0])])
		cur = maxf(cur, float(c[1]))
	if b > cur:
		out.append([cur, b])
	return out


# Koltuk (plan z, yerel lz). face +1: öne (−z) bakar, sırtı +z'de; −1: arkaya bakar.
func _seat(st: SurfaceTool, x: float, lz: float, w: float, face: float) -> void:
	var f: float = FLOOR
	var tq: Color = _c(0.1, 0.48, 0.52)
	var bz: float = lz + 0.19 * face
	_lb(st, x - w * 0.5 + 0.03, f, lz - 0.16, x + w * 0.5 - 0.03, f + 0.38, lz + 0.16, _c(0.42, 0.44, 0.46))   # kaide
	_lb(st, x - w * 0.5, f + 0.38, lz - 0.21, x + w * 0.5, f + 0.47, lz + 0.21, tq)                             # oturak
	_lb(st, x - w * 0.5, f + 0.47, bz - 0.04, x + w * 0.5, f + 1.12, bz + 0.04, tq)                             # sırt
	_lb(st, x - w * 0.5 + 0.04, f + 0.6, bz - 0.045, x + w * 0.5 - 0.04, f + 0.95, bz + 0.045, _c(0.85, 0.55, 0.15))   # desen şeridi
	_lb(st, x - 0.03, f + 1.12, bz - 0.03, x + 0.03, f + 1.22, bz + 0.03, _c(0.78, 0.8, 0.82))                 # tutamak


func _player_mesh() -> ArrayMesh:
	var st: SurfaceTool = _new_st()
	var shirt: Color = _c(0.16, 0.2, 0.34)
	VM.box(st, Vector3(0, 0.45, 0), Vector3(0.3, 0.9, 0.2), _c(0.12, 0.12, 0.14))
	VM.box(st, Vector3(0, 0.03, -0.04), Vector3(0.3, 0.06, 0.26), _c(0.07, 0.07, 0.07))
	VM.box(st, Vector3(0, 1.18, 0), Vector3(0.4, 0.58, 0.24), shirt)
	VM.box(st, Vector3(0.18, 1.62, 0), Vector3(0.08, 0.5, 0.08), shirt)
	VM.box(st, Vector3(-0.23, 1.1, 0), Vector3(0.08, 0.48, 0.08), shirt)
	return st.commit()


# Model yoksa kutu yolcu (oturan).
func _sitter(st: SurfaceTool, at: Vector3, face: float, n: int) -> void:
	var shirts: Array = [_c(0.7, 0.2, 0.2), _c(0.2, 0.4, 0.6), _c(0.85, 0.8, 0.7), _c(0.3, 0.5, 0.3), _c(0.5, 0.3, 0.55), _c(0.9, 0.6, 0.2)]
	var skin: Color = [_c(0.86, 0.66, 0.5), _c(0.72, 0.52, 0.38), _c(0.92, 0.74, 0.6)][n % 3]
	var s: Color = shirts[n % shirts.size()]
	VM.box(st, at + Vector3(0, 0.98, 0.06 * face), Vector3(0.4, 0.55, 0.24), s)
	VM.box(st, at + Vector3(0, 0.62, -0.13 * face), Vector3(0.36, 0.14, 0.4), _c(0.2, 0.22, 0.28))
	VM.box(st, at + Vector3(0, 0.3, -0.33 * face), Vector3(0.32, 0.5, 0.14), _c(0.2, 0.22, 0.28))
	VM.box(st, at + Vector3(0, 1.38, 0.06 * face), Vector3(0.22, 0.24, 0.22), skin)


func _build() -> void:
	for mi in TV3.MODS.size():
		var node: Node3D = Node3D.new()
		node.name = "Modul%d" % mi
		_root.add_child(node)
		_mods.append(node)
		_build_mod(mi, node)
	for j in TV3.JOINTS.size():
		var jn: Node3D = Node3D.new()
		_root.add_child(jn)
		_joints.append(jn)
		_build_joint(jn)
	# oyuncu (başsız; kamera başın yerinde)
	var mi_me: int = TV3.module_of(ME.z)
	var pm: ArrayMesh = _player_mesh()
	_me_n = MeshInstance3D.new()
	_me_n.mesh = pm
	_me_n.material_override = _mat
	_me_n.position = Vector3(ME.x, FLOOR, ME.z - _zc(mi_me))
	(_mods[mi_me] as Node3D).add_child(_me_n)
	_me_k = MeshInstance3D.new()               # v141: körükteki oyuncu gövdesi (B ile)
	_me_k.mesh = pm
	_me_k.material_override = _mat
	_me_k.position = Vector3(ME_K.x, FLOOR, ME_K.z)
	_me_k.visible = false
	(_joints[KORUK_J] as Node3D).add_child(_me_k)
	# ayaktakiler: kapı önleri (v141: iki kişilik yer — biri iner, öteki biner) ve koridor
	var spots: Array = []
	var ks: int = 0
	for d in TV3.DOORS:
		var dz: float = float(d)
		for e0 in [[0.45, dz - 0.3, 1.0], [-0.35, dz + 0.35, -1.0]]:
			var sp1: Vector3 = Vector3(float(e0[0]), 0.0, float(e0[1]))
			if Vector2(sp1.x, sp1.z).distance_to(Vector2(ME.x, ME.z)) < 0.7:
				continue
			if KAPI_DEGIS:
				_slot_kur(sp1, float(e0[2]), dz, ks)
			else:
				spots.append(sp1)
			ks += 1
	for az in [-12.2, -8.3, -6.2, -1.2, 1.5, 6.3, 8.4, 12.1]:
		spots.append(Vector3(0.22, 0.0, float(az)))
	var k: int = 0
	for sp0 in spots:
		var sp: Vector3 = sp0
		if Vector2(sp.x, sp.z).distance_to(Vector2(ME.x, ME.z)) < 0.7:
			continue
		var mi2: int = TV3.module_of(sp.z)
		var holder: Node3D = Node3D.new()
		holder.position = Vector3(sp.x, FLOOR, sp.z - _zc(mi2))
		var yaw: float = float((k * 67) % 360) * PI / 180.0 * 0.7 - 1.2
		holder.rotation = Vector3(0.0, yaw, 0.0)
		(_mods[mi2] as Node3D).add_child(holder)
		if _ay.ayakta(holder, k + 3, 2.3):
			_standers.append([holder, mi2, holder.position, yaw])
		else:
			holder.queue_free()
		k += 1


# v141 F1b-2g: kapı önü yeri — aynı noktada iki tutucu (A/B); biri içeride tutunur, durakta iner, öteki biner.
func _slot_kur(sp: Vector3, sx: float, dz: float, k: int) -> void:
	var mi: int = TV3.module_of(sp.z)
	var yaw: float = float((k * 67) % 360) * PI / 180.0 * 0.7 - 1.2
	var hs: Array = []
	var es: Array = []
	for j in 2:
		var h: Node3D = Node3D.new()
		h.position = Vector3(sp.x, FLOOR, sp.z - _zc(mi))
		h.rotation = Vector3(0.0, yaw, 0.0)
		h.visible = false
		(_mods[mi] as Node3D).add_child(h)
		if _ay.ayakta(h, k * 2 + j + 11, 2.3):
			hs.append(h)
			es.append(_ay.son_kayit())
		else:
			h.queue_free()
	if hs.is_empty():
		return
	_slots.append({"h": hs, "e": es, "a": 0, "var": true, "sp": sp, "mi": mi, "yaw": yaw, "sx": sx, "dz": dz,
		"in": -1, "out": -1})


# Plan noktası (x, z) → tutucunun modül yereli.
func _slot_pos(sl: Dictionary, x: float, z: float) -> Vector3:
	return Vector3(x, FLOOR, z - _zc(int(sl["mi"])))


static func _yuz(d: Vector2) -> float:
	return atan2(-d.x, -d.y)


func _kip(sl: Dictionary, j: int, kip: String) -> void:
	var es: Array = sl["e"]
	if j >= 0 and j < es.size() and not (es[j] as Array).is_empty():
		(es[j] as Array)[1] = kip


# Bir tutucuyu yolun p (0..1) noktasına koy: içerideki yer → kapı eşiği → dışarısı (tersine binişte).
func _slot_yol(sl: Dictionary, j: int, p: float, iniyor: bool) -> void:
	var h: Node3D = (sl["h"] as Array)[j]
	var sp: Vector3 = sl["sp"]
	var sx: float = float(sl["sx"])
	var dz: float = float(sl["dz"])
	var a: Vector2 = Vector2(sp.x, sp.z)
	var b: Vector2 = Vector2(sx * (HX - 0.2), dz)
	var c: Vector2 = Vector2(sx * (HX + 1.0), dz)
	var q: float = p if iniyor else 1.0 - p
	var at: Vector2 = a.lerp(b, q * 2.0) if q < 0.5 else b.lerp(c, q * 2.0 - 1.0)
	var dir: Vector2 = (b - a) if q < 0.5 else (c - b)
	if not iniyor:
		dir = -dir
	h.position = _slot_pos(sl, at.x, at.y)
	if dir.length() > 0.01:
		h.rotation = Vector3(0.0, _yuz(dir), 0.0)


# Durağa varınca: her kapı yerinde kim iner, kim biner?
func _durak_basla() -> void:
	var rush: bool = _rush()
	var p_out: float = 0.75 if rush else 0.45
	var p_in: float = 0.85 if rush else 0.35
	var n_deg: int = 0
	for sl in _slots:
		var hs: Array = sl["h"]
		sl["in"] = -1
		sl["out"] = -1
		var a: int = int(sl["a"])
		var other: int = (a + 1) % hs.size()
		if bool(sl["var"]):
			if _rng.randf() < p_out:
				sl["out"] = a
				_kip(sl, a, "yuru")
				n_deg += 1
				if _rng.randf() < p_in and other != a:
					sl["in"] = other
		elif _rng.randf() < p_in * 0.6:
			sl["in"] = other
			n_deg += 1
	if rush and n_deg >= 4 and not _kapi_soz and _rng.randf() < 0.5:
		_kapi_soz = true
		_wd.main._on_toast("Kapı açıldı: klasik İstanbul düellosu. İnenler inmeden binenler bindi, sonra herkes birbirine 'abi bi dakka' dedi.")


# Durakta geçen süre e (sn) ile inen/binenleri yürüt.
func _durak_isle(e: float) -> void:
	for sl in _slots:
		var hs: Array = sl["h"]
		var o: int = int(sl["out"])
		if o >= 0:
			var p: float = clampf((e - OPEN_T - 0.1) / 1.8, 0.0, 1.0)
			_slot_yol(sl, o, p, true)
			if p >= 1.0:
				(hs[o] as Node3D).visible = false
				_kip(sl, o, "tutun")
				sl["out"] = -1
				sl["var"] = false
		var i: int = int(sl["in"])
		if i >= 0 and int(sl["out"]) < 0:
			var q: float = clampf((e - 3.0) / 2.2, 0.0, 1.0)
			if e >= 3.0:
				var h: Node3D = hs[i]
				if not h.visible:
					h.visible = true
					_kip(sl, i, "yuru")
				_slot_yol(sl, i, q, false)
				if q >= 1.0:
					_slot_bitir(sl, i)


# Binen yerine oturur (tutunur); durak bitince yarım kalan da yerine geçer.
func _slot_bitir(sl: Dictionary, i: int) -> void:
	var h: Node3D = (sl["h"] as Array)[i]
	var sp: Vector3 = sl["sp"]
	h.position = _slot_pos(sl, sp.x, sp.z)
	h.rotation = Vector3(0.0, float(sl["yaw"]), 0.0)
	h.visible = true
	_kip(sl, i, "tutun")
	sl["a"] = i
	sl["var"] = true
	sl["in"] = -1


func _durak_bitti() -> void:
	for sl in _slots:
		var hs: Array = sl["h"]
		var o: int = int(sl["out"])
		if o >= 0:
			(hs[o] as Node3D).visible = false
			_kip(sl, o, "tutun")
			sl["out"] = -1
			sl["var"] = false
		if int(sl["in"]) >= 0:
			_slot_bitir(sl, int(sl["in"]))


func _slots_sifirla(rush: bool) -> void:
	for k in _slots.size():
		var sl: Dictionary = _slots[k]
		var hs: Array = sl["h"]
		sl["a"] = 0
		sl["in"] = -1
		sl["out"] = -1
		sl["var"] = rush or k % 3 == 0
		for j in hs.size():
			var h: Node3D = hs[j]
			var sp: Vector3 = sl["sp"]
			h.position = _slot_pos(sl, sp.x, sp.z)
			h.rotation = Vector3(0.0, float(sl["yaw"]), 0.0)
			h.visible = j == 0 and bool(sl["var"])
			_kip(sl, j, "tutun")


func toggle_yer() -> String:
	if not _riding():
		return ""
	_korukte = not _korukte
	if _me_n != null:
		_me_n.visible = not _korukte
	if _me_k != null:
		_me_k.visible = _korukte
	if _korukte:
		return "Körüğe geçtin: döner tablanın üstündesin. Virajda iki modül ayaklarının altında ayrı dönüyor. (B: kapı önüne dön)"
	return "Kapı önüne döndün, tavan borusuna tutundun. (B: körüğe geç)"


func _build_mod(mi: int, node: Node3D) -> void:
	var m: Array = TV3.MODS[mi]
	var z0: float = float(m[0])
	var z1: float = float(m[1])
	var zc: float = _zc(mi)
	var a: float = z0 - zc
	var b: float = z1 - zc
	var st: SurfaceTool = _new_st()
	var wall: Color = _c(0.86, 0.87, 0.86)
	var grey: Color = _c(0.45, 0.46, 0.48)
	var silver: Color = _c(0.78, 0.8, 0.82)
	var dark: Color = _c(0.13, 0.13, 0.14)
	var yellow: Color = _c(0.92, 0.78, 0.1)
	var doors: Array = _mod_doors(mi)
	# döşeme, tavan
	_lb(st, -HX, FLOOR - 0.04, a, HX, FLOOR, b, _c(0.33, 0.35, 0.36))
	_lb(st, -HX, CEIL, a, HX, CEIL + 0.04, b, _c(0.9, 0.9, 0.88))
	for sx0 in [-1.0, 1.0]:                                                    # tavan kenar kanalları
		_lb(st, float(sx0) * (HX - 0.17) - 0.17, CEIL - 0.14, a, float(sx0) * (HX - 0.17) + 0.17, CEIL, b, _c(0.82, 0.82, 0.8))
	# yan duvarlar: kapı boşluklu
	var segs: Array = []
	var cur: float = a
	for d in doors:
		var dl: float = float(d) - zc
		segs.append([cur, dl - DHALF])
		cur = dl + DHALF
	segs.append([cur, b])
	for sx in [-1.0, 1.0]:
		var x0: float = float(sx) * HX
		var x1: float = float(sx) * (HX + 0.04)
		for sg in segs:
			if float(sg[1]) - float(sg[0]) < 0.02:
				continue
			_lb(st, x0, FLOOR, float(sg[0]), x1, WIN0, float(sg[1]), wall)
			_lb(st, x0, WIN1, float(sg[0]), x1, CEIL, float(sg[1]), wall)
			_lb(st, x0 - float(sx) * 0.08, WIN0 - 0.04, float(sg[0]), x0, WIN0, float(sg[1]), grey)   # pencere pervazı
			var pz: float = float(sg[0]) + 1.2                                                         # pencere dikmeleri
			while pz < float(sg[1]) - 0.3:
				_lb(st, x0 - float(sx) * 0.03, WIN0, pz - 0.05, x0, WIN1, pz + 0.05, wall)
				pz += 1.25
		for d2 in doors:
			var dl2: float = float(d2) - zc
			_lb(st, x0, 2.32, dl2 - DHALF, x1, CEIL, dl2 + DHALF, wall)                            # kapı üstü
			_lb(st, x0 - float(sx) * 0.55, FLOOR, dl2 - DHALF, x0 - float(sx) * 0.5, FLOOR + 0.005, dl2 + DHALF, yellow)
	# kabinler
	if z0 < -CAB:
		var cb: float = -CAB - zc                                              # kabin bölmesi (yerel z)
		_lb(st, -HX, FLOOR, cb - 0.04, -0.42, 1.1, cb, grey)
		_lb(st, 0.42, FLOOR, cb - 0.04, HX, 1.1, cb, grey)
		_lb(st, -HX, 2.05, cb - 0.04, HX, CEIL, cb, wall)
		_lb(st, -0.46, FLOOR, cb - 0.06, -0.42, 2.05, cb, silver)
		_lb(st, 0.42, FLOOR, cb - 0.06, 0.46, 2.05, cb, silver)
		var cf: float = a                                                      # kumanda masası, ön cam altı
		_lb(st, -HX, FLOOR, cf, HX, 1.05, cf + 0.55, dark)
		_lb(st, -0.5, 1.05, cf + 0.15, 0.5, 1.12, cf + 0.75, _c(0.2, 0.21, 0.23))
		_lb(st, 0.18, 1.12, cf + 0.55, 0.24, 1.3, cf + 0.61, _c(0.7, 0.1, 0.1))  # kumanda kolu
		_lb(st, -0.3, 1.12, cf + 0.3, -0.05, 1.2, cf + 0.45, _c(0.15, 0.4, 0.5))  # ekran
		var drv: Vector3 = Vector3(0.0, FLOOR, cf + 1.25)
		_lb(st, -0.25, FLOOR, drv.z - 0.2, 0.25, FLOOR + 0.48, drv.z + 0.2, _c(0.2, 0.2, 0.22))
		_lb(st, -0.25, FLOOR + 0.48, drv.z + 0.18, 0.25, FLOOR + 1.2, drv.z + 0.26, _c(0.2, 0.2, 0.22))
		_sofor = _ay.sofor(node, "otobus_soforu", Vector3(drv.x, FLOOR + 0.54, drv.z + 0.06))
		if _sofor.is_empty():
			_sitter(st, drv, 1.0, 3)
	if z1 > CAB:
		var cr: float = CAB - zc                                               # arka kabin: kapalı bölme, kapısı
		_lb(st, -HX, FLOOR, cr, HX, CEIL, cr + 0.04, wall)
		_lb(st, -0.38, FLOOR + 0.02, cr - 0.01, 0.38, 2.0, cr, _c(0.7, 0.72, 0.74))
		_lb(st, 0.25, 1.0, cr - 0.03, 0.31, 1.06, cr - 0.01, silver)
	# direkler (kapı kenarları) + tavan tutamak boruları + durak düğmeleri
	for d3 in doors:
		var dl3: float = float(d3) - zc
		for sz in [-1.0, 1.0]:
			for sx2 in [-0.62, 0.62]:
				var pz2: float = dl3 + float(sz) * (DHALF + 0.18)
				_lb(st, float(sx2) - 0.022, FLOOR, pz2 - 0.022, float(sx2) + 0.022, CEIL, pz2 + 0.022, silver)
				if float(sz) > 0.0:
					_lb(st, float(sx2) - 0.04, 1.35, pz2 - 0.035, float(sx2) + 0.04, 1.43, pz2 + 0.035, _c(0.85, 0.1, 0.1))
	for rx in [-0.55, 0.55]:
		var ra: float = maxf(a, -CAB - zc + 0.1)
		var rb: float = minf(b, CAB - zc - 0.1)
		_lb(st, float(rx) - 0.02, CEIL - 0.24, ra, float(rx) + 0.02, CEIL - 0.2, rb, silver)
		var hz: float = ra + 0.6
		while hz < rb:
			_lb(st, float(rx) - 0.015, CEIL - 0.2, hz - 0.015, float(rx) + 0.015, CEIL, hz + 0.015, silver)   # askı
			hz += 1.8
	# koltuklar: karşılıklı dörtlüler (solda ikili x −0.9/−0.45, sağda tekli x 0.9)
	var n: int = mi * 31
	for bay in _bays(mi):
		var za: float = float(bay[0])
		var zb: float = float(bay[1])
		var z: float = za + 0.3
		while z + 1.15 <= zb:
			for pair in [[z, -1.0], [z + 1.15, 1.0]]:
				var sz2: float = float(pair[0])
				var face: float = float(pair[1])
				for sx3 in [-0.9, -0.45, 0.9]:
					_seat(st, float(sx3), sz2 - zc, 0.44, face)
					n += 1
					if (n * 7) % 10 < 6:
						var yaw: float = 0.0 if face > 0.0 else PI
						var hips: Vector3 = Vector3(float(sx3), FLOOR + 0.52, sz2 - zc + 0.06 * face)
						if not _ay.oturt(node, n, hips, yaw, -1.0 if float(sx3) < 0.0 else 1.0):
							_sitter(st, Vector3(float(sx3), FLOOR, sz2 - zc), face, n)
			z += 1.75
		if zb - z >= 0.55:
			for sx4 in [-0.9, -0.45, 0.9]:                                   # artan yer: sırt sırta tekli sıra (kapıya bakar)
				_seat(st, float(sx4), z - zc + 0.1, 0.44, -1.0)
	_mesh(node, st, _mat)
	# camlar
	var sg2: SurfaceTool = _new_st()
	for sx5 in [-1.0, 1.0]:
		for sg3 in segs:
			if float(sg3[1]) - float(sg3[0]) < 0.02:
				continue
			_lb(sg2, float(sx5) * HX, WIN0, float(sg3[0]), float(sx5) * (HX + 0.02), WIN1, float(sg3[1]), _c(1, 1, 1))
	if z0 < -CAB:
		_lb(sg2, -HX, 1.05, a - 0.02, HX, CEIL - 0.2, a, _c(1, 1, 1))                            # ön cam
		_lb(sg2, -0.42, 1.1, -CAB - zc - 0.03, 0.42, 2.05, -CAB - zc - 0.01, _c(1, 1, 1))          # kabin kapısı camı
	_mesh(node, sg2, _glass_mat).sorting_offset = -1.0
	# tavan lambaları
	var sl: SurfaceTool = _new_st()
	for sx6 in [-1.0, 1.0]:
		_lb(sl, float(sx6) * 0.3 - 0.07, CEIL - 0.02, maxf(a, -CAB - zc) + 0.3, float(sx6) * 0.3 + 0.07, CEIL, minf(b, CAB - zc) - 0.3, _c(1, 1, 1))
	_mesh(node, sl, _lamp_mat)
	var light: OmniLight3D = OmniLight3D.new()
	light.position = Vector3(0.0, CEIL - 0.35, 0.0)
	light.omni_range = 6.0
	light.light_energy = 0.0
	light.shadow_enabled = false
	node.add_child(light)
	_lights.append(light)
	# LED "sonraki durak" (modülün ön ucunda, arkaya bakar)
	if mi == 1 or mi == 2 or mi == 3:
		var lp: SurfaceTool = _new_st()
		_lb(lp, -0.75, CEIL - 0.4, a + 0.12, 0.75, CEIL - 0.16, a + 0.17, _c(0.04, 0.04, 0.04))
		_mesh(node, lp, _mat)
		var led: Label3D = Label3D.new()
		led.font = FONT
		led.font_size = 26
		led.pixel_size = 0.0033
		led.modulate = Color(1.0, 0.6, 0.1)
		led.outline_size = 0
		led.position = Vector3(0.0, CEIL - 0.28, a + 0.19)
		led.text = ""
		node.add_child(led)
		_leds.append(led)
	# reklam şeridi + T1 hat şeridi (pencere üstü)
	for ai in 2:
		var sx7: float = -1.0 if ai == 0 else 1.0
		var lab: Label3D = Label3D.new()
		lab.font = FONT
		lab.font_size = 22
		lab.pixel_size = 0.003
		var idx: int = (mi * 2 + ai) % ADS.size()
		lab.modulate = [Color(1.0, 0.5, 0.15), Color(0.95, 0.3, 0.3), Color(0.3, 0.6, 1.0), Color(0.4, 0.85, 0.5)][idx % 4]
		lab.outline_size = 4
		lab.outline_modulate = Color(1, 1, 1, 0.9)
		lab.position = Vector3(sx7 * (HX - 0.05), CEIL - 0.17, 0.0)
		lab.rotation = Vector3(0.0, -sx7 * PI * 0.5, 0.0)
		lab.text = ADS[idx] if mi % 2 == 0 or ai == 0 else "T1  KABATAŞ ● KARAKÖY ● EMİNÖNÜ ● SİRKECİ ● SULTANAHMET ● BEYAZIT ● ... ● BAĞCILAR"
		node.add_child(lab)
	# kapı kanatları (iki yanda, içeriden kayar)
	for d4 in doors:
		var dl4: float = float(d4) - zc
		for sx8 in [-1.0, 1.0]:
			for sz3 in [-1.0, 1.0]:
				var dn: Node3D = Node3D.new()
				node.add_child(dn)
				var ds: SurfaceTool = _new_st()
				_lb(ds, -0.02, FLOOR + 0.02, -DHALF * 0.5, 0.02, 2.3, DHALF * 0.5, _c(0.86, 0.87, 0.86))
				_lb(ds, -0.025, 0.85, -DHALF * 0.4, 0.025, 2.15, DHALF * 0.4, _c(0.32, 0.42, 0.46))
				_lb(ds, -0.06 * float(sx8), 1.0, -0.02, -0.03 * float(sx8), 1.8, 0.02, yellow)
				_mesh(dn, ds, _mat)
				dn.position = Vector3(float(sx8) * HX, 0.0, dl4 + float(sz3) * DHALF * 0.5)
				_doors.append([dn, float(sx8), float(sz3), dl4])


# Körük: döner tabla, akordeon yan duvarlar ve tavan (yerel: körüğün merkezi, z −0.6..0.6).
func _build_joint(jn: Node3D) -> void:
	var st: SurfaceTool = _new_st()
	var rub: Color = _c(0.16, 0.16, 0.17)
	_lb(st, -HX + 0.1, FLOOR - 0.03, -0.62, HX - 0.1, FLOOR + 0.005, 0.62, _c(0.28, 0.29, 0.3))
	for k in 16:
		var an: float = float(k) * TAU / 16.0
		VM.box(st, Vector3(cos(an) * 0.55, FLOOR + 0.008, sin(an) * 0.55), Vector3(0.06, 0.01, 0.06), _c(0.55, 0.55, 0.5))
	var zz: float = -0.6
	var i: int = 0
	while zz < 0.6:
		var inset: float = 0.06 if i % 2 == 0 else 0.0
		for sx in [-1.0, 1.0]:
			_lb(st, float(sx) * (HX - 0.12 + inset), FLOOR, zz, float(sx) * (HX - 0.04 + inset), CEIL - 0.05, zz + 0.1, rub)
		_lb(st, -HX + 0.1, CEIL - 0.1 - inset, zz, HX - 0.1, CEIL - 0.04 - inset, zz + 0.1, rub)
		zz += 0.1
		i += 1
	_mesh(jn, st, _mat)


# ---------------- kancalar ----------------

func _tv():
	return _wd.main.tram


func _veh() -> Dictionary:
	return _tv()._veh


func _riding() -> bool:
	return ENABLED and TV3.ENABLED and _wd != null and _wd.main != null and bool(_tv().riding) and not _veh().is_empty()


func _veh_yaw() -> float:
	var pose: Array = _wd.main.traffic.pose_of(_veh())
	return _wd.yaw_of(pose[1])


func cam_on() -> bool:
	return _in and _riding()


func toggle_cam() -> String:
	_in = not _in
	_wd.yaw = _veh_yaw()
	if _in:
		_wd.pitch = 0.55
		_prev_vy = _wd.yaw
		return "İçeriden bakış (V: dışarıdan)"
	return "Dışarıdan bakış (V: içeriden)"


func camera(cam: Camera3D) -> void:
	var mi: int = TV3.module_of(ME.z)
	var vy: float = _veh_yaw()
	_wd.yaw += wrapf(vy - _prev_vy, -PI, PI)
	_prev_vy = vy
	var head: Vector3
	if _korukte:
		var jz: float = float(TV3.JOINTS[KORUK_J])
		var jxf: Transform3D = TV3.span_xf(_wd, _wd.main.traffic, _veh(), jz - 0.6, jz + 0.6)
		head = jxf * Vector3(ME_K.x + sin(_t * 1.7) * 0.015, FLOOR + 1.62, ME_K.z + _lean * 0.1)
	else:
		var xf: Transform3D = TV3.module_xf(_wd, _wd.main.traffic, _veh(), mi)
		head = xf * Vector3(ME.x + sin(_t * 1.7) * 0.012, FLOOR + 1.62, ME.z - _zc(mi) + _lean * 0.08)
	var look: Vector3 = Basis(Vector3.UP, float(_wd.yaw)) * (Basis(Vector3.RIGHT, -(float(_wd.pitch) - 0.5) * 0.9) * Vector3(0.0, 0.0, -1.0))
	cam.global_position = head
	cam.look_at(head + look, Vector3.UP)


func _rush() -> bool:
	var RITIM = preload("res://world3d/sehir_ritmi3d.gd")      # v200 D10: saat tablosu (hafta sonu sabahı sakin)
	if RITIM.ENABLED:
		return RITIM.yogun_saat()
	var h: float = Game.hour()
	return (h >= 7.0 and h < 10.0) or (h >= 17.0 and h < 20.0)


func _next_name(v: Dictionary) -> String:
	var tv = _tv()
	var at: int = int(v.get("at", -1)) if float(v.get("hold", 0.0)) > 0.0 else -1
	if at >= 0 and at < tv._stations.size():
		return String(tv._stations[at][2]).to_upper()
	var s: float = float(v["s"])
	var dv: float = float(v["dir"])
	var nxt: String = ""
	var best: float = 1e18
	for st in tv._stations:
		var gap: float = (float(st[0]) - s) * dv
		if gap > 1.0 and gap < best:
			best = gap
			nxt = String(st[2])
	return nxt.to_upper() if nxt != "" else "HAT SONU"


func _process(delta: float) -> void:
	if _root == null or _wd == null:
		return
	var riding: bool = _riding()
	if riding and not _was_riding:
		_in = DEFAULT_IN
		_wd.yaw = _veh_yaw()
		_wd.pitch = 0.55
		_prev_vy = _wd.yaw
		_soz_t = _rng.randf_range(18.0, 32.0)
		var rush: bool = _rush()
		for i in _standers.size():
			(_standers[i][0] as Node3D).visible = rush or i % 3 == 0     # sakin saatte üçte biri ayakta
		_slots_sifirla(rush)
		_durakta = false
		_kapi_soz = false
		_korukte = false
		if _me_n != null:
			_me_n.visible = true
		if _me_k != null:
			_me_k.visible = false
		if _in:
			_wd.main._on_toast("Tramvayın içindesin, tavan borusuna tutundun. Fareyle etrafa bak, V ile dışarıdan kamera, B ile körüğe geç." + (" Saat kalabalık: tıklım tıklım." if _rush() else ""))
	_was_riding = riding
	var tv3 = _wd.tram3d
	if not riding or not _in:
		_root.visible = false
		if tv3 != null and not tv3.hide_v.is_empty():
			tv3.hide_v = {}                             # dışarıdan bakış / indin: gövde yine çizilsin
		return
	var v: Dictionary = _veh()
	if tv3 != null:
		tv3.hide_v = v                                  # dış gövde çizilmesin
	_root.visible = true
	_t += delta
	var tr0 = _wd.main.traffic
	for mi in _mods.size():
		(_mods[mi] as Node3D).global_transform = TV3.module_xf(_wd, tr0, v, mi)
	for j in _joints.size():
		var jz: float = float(TV3.JOINTS[j])
		(_joints[j] as Node3D).global_transform = TV3.span_xf(_wd, tr0, v, jz - 0.6, jz + 0.6)
	var nk: float = float(_wd.night_k)
	_lamp_mat.emission_energy_multiplier = 0.4 + 1.8 * nk
	for l in _lights:
		(l as OmniLight3D).light_energy = 0.9 * nk
	# fren / kalkış: ayaktakiler öne-arkaya eğilir
	var hold: float = float(v.get("hold", 0.0))
	var spd: float = 0.0 if hold > 0.0 else float(v.get("speed", 0.0))
	var acc: float = (spd - _prev_speed) / maxf(delta, 0.001)
	_prev_speed = spd
	_lean = lerpf(_lean, clampf(-acc / 120.0, -1.0, 1.0), clampf(delta * 3.0, 0.0, 1.0))
	for i2 in _standers.size():
		var e: Array = _standers[i2]
		var sn: Node3D = e[0]
		if not sn.visible:
			continue
		sn.rotation = Vector3(_lean * 0.1 + sin(_t * 1.4 + float(i2)) * 0.018, float(e[3]), sin(_t * 1.8 + float(i2) * 0.7) * 0.03)
	# v141: kapı önündekiler de eğilir (yürümüyorlarsa)
	for k2 in _slots.size():
		var sl: Dictionary = _slots[k2]
		if int(sl["in"]) >= 0 or int(sl["out"]) >= 0 or not bool(sl["var"]):
			continue
		var sh: Node3D = (sl["h"] as Array)[int(sl["a"])]
		sh.rotation = Vector3(_lean * 0.1 + sin(_t * 1.3 + float(k2)) * 0.018, float(sl["yaw"]), sin(_t * 1.7 + float(k2) * 0.9) * 0.03)
	if not _sofor.is_empty():
		_sofor["dir"] = 0.0
		_sofor["bas_y"] = sin(_t * 0.23) * 0.25
	_ay.guncelle(_t)
	# kapılar (tram_kapi3d ile aynı zamanlama)
	var op: float = 0.0
	if hold > 0.0 and int(v.get("at", -1)) >= 0:
		op = clampf((TV.DWELL - hold) / OPEN_T, 0.0, 1.0) * clampf((hold - 0.3) / OPEN_T, 0.0, 1.0)
	# v141: durakta inen-binen
	if hold > 0.0 and int(v.get("at", -1)) >= 0:
		if not _durakta:
			_durakta = true
			_durak_basla()
		_durak_isle(TV.DWELL - hold)
	elif _durakta:
		_durakta = false
		_durak_bitti()
	for d in _doors:
		var dn: Node3D = d[0]
		var sx: float = float(d[1])
		var sz: float = float(d[2])
		var dz: float = float(d[3])
		dn.position = Vector3(sx * (HX + minf(op * 2.0, 1.0) * 0.08), 0.0, dz + sz * DHALF * 0.5 + sz * maxf(op * 2.0 - 1.0, 0.0) * (DHALF - 0.08))
	# LED
	var nm: String = _next_name(v)
	var txt: String = nm if op > 0.0 else ("SONRAKİ: " + nm if int(_t * 0.5) % 2 == 0 else "T1 · " + nm)
	for led in _leds:
		(led as Label3D).text = txt
	# laflar
	_soz_t -= delta
	if _soz_t <= 0.0:
		_soz_t = _rng.randf_range(32.0, 58.0)
		_wd.main._on_toast(SOZ[_rng.randi() % SOZ.size()])
