extends Node3D
# v393 (kullanıcı 10.12 "Kapalıçarşı'ya girilmiyor, Mısır Çarşısı olmuş ama"): Kapalıçarşı'nın kendisi.
# Eskiden mekân noktası koca bina bloğunun ortasındaydı (kapıya varılamıyordu); v371 L2 bloğun içine ara sokak
# açınca da etraf 4-5 katlı apartman cepheli sokaklara döndü. Şimdi:
#  * Ayak izi: gerçek alan ~30.700 m² (66 tonozlu sokak, 4 ana kapı, 2 bedesten; KTB / Archnet) → mekân noktası
#    çevresinde 34 x 26 karo (204 x 156 m). İçindeki bina karoları tek katlı taş dükkân sırası (buildings3d:
#    STONE, 0 üst kat → 5.3 m), v371 ara sokakları çarşı sokağı.
#  * Sokakların üstü beşik tonoz (iç yüz krem, her 6 m'de kırmızı-krem taş kuşaklı kemer; dış yüz kurşun gri);
#    kavşaklarda tonoz yerine düz örtü. Tonozun ortasından mozaik fener sarkar (gece yanar).
#  * Damda kurşun kaplı kubbecikler; ortada Cevahir Bedesteni havasında daha büyük kubbe kümesi.
#  * Ayak izinin kenarında dış sokağa açılan her çarşı sokağına taş kapı (kemer, korniş, yeşil-altın tuğra
#    levhası). Batıdaki kapı Beyazıt Kapısı: mekân noktası oraya taşınır, E ile Kuyumcular Caddesi içi açılır.
#  * Tonozun altında kamera tonozun içinde kalır (cam_fix).
# KAPATMA: ENABLED = false → blok eski hâline (apartman cepheli ara sokaklar) döner, kapı noktası yerinde kalır.

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const AD: String = "Kapalıçarşı"
const YARI: Vector2i = Vector2i(17, 13)        # ayak izi yarı boyu (karo)
const DUVAR_H: float = 5.3                      # tek katlı dükkân sırası (buildings3d STONE: 4.5 + 0.8)
const TONOZ_Y: float = 4.9                      # tonoz üzengi kotu
const R_IC: float = 3.0
const R_DIS: float = 3.25
const KREM: Color = Color(0.9, 0.85, 0.74)
const KIRMIZI: Color = Color(0.66, 0.24, 0.18)
const KURSUN: Color = Color(0.52, 0.58, 0.63)
const TAS: Color = Color(0.83, 0.77, 0.65)
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const YAGMUR_ON: bool = true                    # v407 tonoz altında yağmur yağmaz, zemin kuru kalır
const LEVHA_ON: bool = true                     # v407 kapılarda gerçek ad levhası
const CEVRE_ALCAK: bool = true                  # v421 çevre 6 karo alçak han sırası
const CEVRE: int = 6
# v407: kapının çarşı ortasına göre yönü (8 dilim, doğudan saat yönüyle: D, GD, G, GB, B, KB, K, KD) → gerçek kapı adı.
# Batı Beyazıt, doğu Nuruosmaniye, kuzeydoğu Mahmutpaşa, kuzeybatı Örücüler (Kapalıçarşı'nın 4 ana kapısı ve yakınları).
const KAPI_AD: Array = ["Nuruosmaniye Kapısı", "Kalcılar Hanı Kapısı", "Çarşıkapı", "Fesçiler Kapısı",
	"Beyazıt Kapısı", "Örücüler Kapısı", "Mercan Kapısı", "Mahmutpaşa Kapısı"]

static var _bolge: String = "-"
static var _fp: Rect2i = Rect2i()
static var _poly: PackedVector2Array = PackedVector2Array()   # v441: gerçek OSM poligonu (karo), varsa tek kaynak

var w = null
var _kok: Node3D = null
var _kur_bolge: String = ""


# ---------- ayak izi (buildings3d ve kamera kullanır) ----------
static func _hazirla() -> void:
	if _bolge == Game.region:
		return
	_bolge = Game.region
	_fp = Rect2i()
	_poly = PackedVector2Array()
	if not ENABLED:
		return
	# v441 (Ali 13.12): gerçek ölçekli haritada ayak izi <bölge>/kapalicarsi.json'daki OSM poligonu (w303807317).
	# Aynı poligon tools/harita/uret.py'de apartman bastırma ve rezerv için de kullanılır (tek kaynak).
	var kp: String = Game.rpath("kapalicarsi.json")
	if FileAccess.file_exists(kp):
		var d: Dictionary = Game.load_dict(kp)
		var pts: Array = d.get("karo", [])
		if pts.size() >= 3:
			var lo: Vector2 = Vector2(1e9, 1e9)
			var hi: Vector2 = Vector2(-1e9, -1e9)
			for q in pts:
				var v2: Vector2 = Vector2(float(q[0]), float(q[1]))
				_poly.append(v2)
				lo = lo.min(v2)
				hi = hi.max(v2)
			_fp = Rect2i(Vector2i(int(floor(lo.x)), int(floor(lo.y))), Vector2i(int(ceil(hi.x - floor(lo.x))) + 1, int(ceil(hi.y - floor(lo.y))) + 1))
			for v in Game.venues:
				if String(v["n"]) == AD and String(v.get("c", "")) == "landmark":
					_kapi_tasi(v)
			return
	for v in Game.venues:
		if String(v["n"]) == AD and String(v.get("c", "")) == "landmark":
			var p: Vector2 = Vector2(float(v.get("_kc_x", v["x"])), float(v.get("_kc_y", v["y"]))) / 100.0 * Game.world_size
			var c: Vector2i = Vector2i(int(p.x / 48.0), int(p.y / 48.0))
			_fp = Rect2i(c - YARI, YARI * 2 + Vector2i.ONE)
			_kapi_tasi(v)
			return


# game_state.load_region: bölge (yeniden) yüklenince ayak izini ve kapı noktasını hemen kur.
static func yenile() -> void:
	_bolge = "-"
	_hazirla()


static func icinde(tx: int, ty: int) -> bool:
	_hazirla()
	return _ic(Vector2i(tx, ty))


# ayak izi içinde mi (poligon varsa poligon, yoksa dikdörtgen)
static func _ic(p: Vector2i) -> bool:
	if _fp.size.x == 0 or not _fp.has_point(p):
		return false
	if _poly.size() >= 3:
		return Geometry2D.is_point_in_polygon(Vector2(p) + Vector2(0.5, 0.5), _poly)
	return true


# v421 (kullanıcı 12.12 "Kapalıçarşı'daki apartmanlar çarşıyla kesişmiş"): ayak izinin 6 karo çevresi alçak taş han
# sırası olur (buildings3d: STONE, 1-2 üst kat). CEVRE_ALCAK = false → eski apartmanlar.
static func yakin(tx: int, ty: int) -> bool:
	if not CEVRE_ALCAK:
		return false
	_hazirla()
	if _fp.size.x == 0:
		return false
	var p: Vector2i = Vector2i(tx, ty)
	return _fp.grow(CEVRE).has_point(p) and not _ic(p)


static func _tt(x: int, y: int) -> int:
	if Game.land == null or x < 0 or y < 0 or x >= Game.land.get_width() or y >= Game.land.get_height():
		return -1
	return Game.land.get_pixel(x, y).r8


static func _sokak(x: int, y: int) -> bool:
	var t: int = _tt(x, y)
	return t == 1 or t == 2


# Kapılar: ayak izinin kenar karosu çarşı sokağı ve dışarıdaki komşusu yürünebilir. [karo, dış yön]
static func kapilar() -> Array:
	_hazirla()
	var out: Array = []
	if _fp.size.x == 0:
		return out
	for y in range(_fp.position.y, _fp.end.y):
		for x in range(_fp.position.x, _fp.end.x):
			if not _ic(Vector2i(x, y)) or not _sokak(x, y):
				continue
			for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				var n: Vector2i = Vector2i(x, y) + (d as Vector2i)
				if not _ic(n) and Game.WALKABLE.has(_tt(n.x, n.y)):
					out.append([Vector2i(x, y), d])
	return out


# Mekân noktasını batıdaki (Beyazıt tarafı) kapının içine taşı; olmazsa ayak izi ortasına en yakın sokak karosuna.
static func _kapi_tasi(v: Dictionary) -> void:
	if v.has("_kc_x"):
		return
	v["_kc_x"] = v["x"]
	v["_kc_y"] = v["y"]
	var en: Vector2 = Vector2.INF
	var best: float = 1.0e9
	for k in kapilar():
		var t: Vector2i = k[0]
		var sk: float = float(t.x) * 10.0 + absf(float(t.y - _fp.get_center().y))   # en batı, ortaya yakın
		if sk < best:
			best = sk
			en = (Vector2(t) + Vector2(0.5, 0.5)) * 48.0
	if en == Vector2.INF:
		return
	v["x"] = en.x / Game.world_size.x * 100.0
	v["y"] = en.y / Game.world_size.y * 100.0


# ---------- 3B ----------
func setup(wd) -> void:
	w = wd
	set_process(ENABLED)


func _process(_d: float) -> void:
	if Game.region == _kur_bolge or Game.land == null:
		return
	_kur_bolge = Game.region
	if _kok != null:
		_kok.queue_free()
		_kok = null
	_hazirla()
	if _fp.size.x == 0:
		_kuru_alan()
		return
	_kok = Node3D.new()
	add_child(_kok)
	_kur()
	_kuru_alan()


# v407: city.gdshader zemininde ayak izi kuru kalsın (bölgede çarşı yoksa sıfırlanır).
func _kuru_alan() -> void:
	if w == null or w.city == null or w.city.material == null:
		return
	var v4: Vector4 = Vector4.ZERO
	if YAGMUR_ON and _fp.size.x > 0:
		v4 = Vector4(float(_fp.position.x) * 6.0, float(_fp.position.y) * 6.0, float(_fp.end.x) * 6.0, float(_fp.end.y) * 6.0)
	w.city.material.set_shader_parameter("kuru_alan", v4)


# v407 world3d: oyuncu (2D px) tonozun altındaysa yağmur yağdırma.
func cati_altinda(pp: Vector2) -> bool:
	if not ENABLED or not YAGMUR_ON:
		return false
	return icinde(int(floor(pp.x / 48.0)), int(floor(pp.y / 48.0)))


static func _y(x: float, z: float) -> float:
	return TR.at(x, z)


func _mat(cull: bool) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.85
	if not cull:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _kur() -> void:
	var ic: SurfaceTool = SurfaceTool.new()
	var dis: SurfaceTool = SurfaceTool.new()
	ic.begin(Mesh.PRIMITIVE_TRIANGLES)
	dis.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fener: Array = []
	var kubbe: Array = []
	var orta: Vector2 = Vector2(_fp.get_center())
	for ty in range(_fp.position.y, _fp.end.y):
		for tx in range(_fp.position.x, _fp.end.x):
			if not _ic(Vector2i(tx, ty)):
				continue
			var t: int = _tt(tx, ty)
			var x0: float = float(tx) * 6.0
			var z0: float = float(ty) * 6.0
			if t == 1:
				var yx: bool = _sokak(tx - 1, ty) or _sokak(tx + 1, ty)
				var yz: bool = _sokak(tx, ty - 1) or _sokak(tx, ty + 1)
				if yx and not yz:
					_tonoz(ic, dis, x0, z0, true)
				elif yz and not yx:
					_tonoz(ic, dis, x0, z0, false)
				else:
					_duz_ortu(ic, dis, x0, z0)
				fener.append(Vector3(x0 + 3.0, 0.0, z0 + 3.0))
			elif t == 3:
				var dd: float = Vector2(float(tx), float(ty)).distance_to(orta)
				if dd < 4.5:
					kubbe.append([Vector3(x0 + 3.0, DUVAR_H, z0 + 3.0), 2.9])      # bedesten kubbe kümesi
				elif (tx + ty) % 2 == 0:
					kubbe.append([Vector3(x0 + 3.0, DUVAR_H, z0 + 3.0), 2.1])
	ic.generate_normals()
	dis.generate_normals()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = ic.commit()
	mi.material_override = _mat(false)
	_kok.add_child(mi)
	var md: MeshInstance3D = MeshInstance3D.new()
	md.mesh = dis.commit()
	md.material_override = _mat(false)
	_kok.add_child(md)
	_kubbeler(kubbe)
	_fenerler(fener)
	var no: int = 0
	for k in kapilar():
		no += 1
		_kapi(k[0], k[1], no, orta)


# Beşik tonoz: x yönünde (boyuna=true) ya da z yönünde. İç yüz krem + kemer kuşağı, dış yüz kurşun.
func _tonoz(ic: SurfaceTool, dis: SurfaceTool, x0: float, z0: float, boyuna_x: bool) -> void:
	var n: int = 10
	for i in n:
		var a0: float = PI * float(i) / float(n)
		var a1: float = PI * float(i + 1) / float(n)
		for s in 2:
			var u0: float = 3.0 * float(s)
			var u1: float = u0 + 3.0
			var kus: bool = s == 0
			for k in 2:
				var r: float = R_IC if k == 0 else R_DIS
				var st: SurfaceTool = ic if k == 0 else dis
				var col: Color = KURSUN
				if k == 0:
					col = KREM
				var pa: Vector3 = _tp(x0, z0, boyuna_x, u0, a0, r)
				var pb: Vector3 = _tp(x0, z0, boyuna_x, u1, a0, r)
				var pc: Vector3 = _tp(x0, z0, boyuna_x, u1, a1, r)
				var pd: Vector3 = _tp(x0, z0, boyuna_x, u0, a1, r)
				_dortgen(st, pa, pb, pc, pd, col)
			if kus:
				# kemer kuşağı: tonozun karo başındaki 40 cm'lik şerit, taşları kırmızı-krem sırayla
				var kc: Color = KIRMIZI if i % 2 == 0 else KREM.darkened(0.05)
				_dortgen(ic, _tp(x0, z0, boyuna_x, 0.0, a0, R_IC - 0.12), _tp(x0, z0, boyuna_x, 0.4, a0, R_IC - 0.12),
					_tp(x0, z0, boyuna_x, 0.4, a1, R_IC - 0.12), _tp(x0, z0, boyuna_x, 0.0, a1, R_IC - 0.12), kc)


# Tonoz yüzey noktası: u boyuna (0..6 m), a açı (0..PI), r yarıçap. Karonun ortasında, üzengi TONOZ_Y.
func _tp(x0: float, z0: float, boyuna_x: bool, u: float, a: float, r: float) -> Vector3:
	var en: float = cos(a) * r
	var yy: float = TONOZ_Y + sin(a) * r
	var x: float = x0 + (u if boyuna_x else 3.0 + en)
	var z: float = z0 + (3.0 + en if boyuna_x else u)
	return Vector3(x, _y(x, z) + yy, z)


func _duz_ortu(ic: SurfaceTool, dis: SurfaceTool, x0: float, z0: float) -> void:
	var h: float = TONOZ_Y + R_IC * 0.85
	var a: Vector3 = Vector3(x0, 0, z0)
	var b: Vector3 = Vector3(x0 + 6.0, 0, z0)
	var c: Vector3 = Vector3(x0 + 6.0, 0, z0 + 6.0)
	var d: Vector3 = Vector3(x0, 0, z0 + 6.0)
	var pts: Array = [a, b, c, d]
	for i in 4:
		var p: Vector3 = pts[i]
		pts[i] = Vector3(p.x, _y(p.x, p.z) + h, p.z)
	_dortgen(ic, pts[0], pts[1], pts[2], pts[3], KREM.darkened(0.08))
	for i in 4:
		var p2: Vector3 = pts[i]
		pts[i] = p2 + Vector3(0, 0.3, 0)
	_dortgen(dis, pts[0], pts[1], pts[2], pts[3], KURSUN)


func _dortgen(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	st.set_color(col)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


func _kubbeler(ks: Array) -> void:
	if ks.is_empty():
		return
	for buyuk in [false, true]:
		var secili: Array = []
		for k in ks:
			if (float(k[1]) > 2.5) == buyuk:
				secili.append(k)
		if secili.is_empty():
			continue
		var r: float = 2.9 if buyuk else 2.1
		var sp: SphereMesh = SphereMesh.new()
		sp.radius = r
		sp.height = r                          # yarım kürede boy = yarıçap (v392)
		sp.is_hemisphere = true
		sp.radial_segments = 16
		sp.rings = 6
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = sp
		mm.instance_count = secili.size()
		for i in secili.size():
			var p: Vector3 = (secili[i] as Array)[0]
			var kaide: float = 1.1 if buyuk else 0.3          # bedesten kubbeleri kasnağıyla yüksek
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(p.x, _y(p.x, p.z) + p.y + kaide, p.z)))
		var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mi.multimesh = mm
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.albedo_color = KURSUN
		m.roughness = 0.55
		m.metallic = 0.3
		mi.material_override = m
		_kok.add_child(mi)
		if buyuk:
			var bx: BoxMesh = BoxMesh.new()
			bx.size = Vector3(r * 1.9, 1.1, r * 1.9)
			var mk: MultiMesh = MultiMesh.new()
			mk.transform_format = MultiMesh.TRANSFORM_3D
			mk.mesh = bx
			mk.instance_count = secili.size()
			for i in secili.size():
				var p2: Vector3 = (secili[i] as Array)[0]
				mk.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(p2.x, _y(p2.x, p2.z) + p2.y + 0.55, p2.z)))
			var mki: MultiMeshInstance3D = MultiMeshInstance3D.new()
			mki.multimesh = mk
			var mt: StandardMaterial3D = StandardMaterial3D.new()
			mt.albedo_color = TAS
			mki.material_override = mt
			_kok.add_child(mki)


# Mozaik fener: tonozun tepesinden zincirle sarkar; gece yanar (yayıcı malzeme, ışık kaynağı yok → ucuz).
func _fenerler(fs: Array) -> void:
	if fs.is_empty():
		return
	var bx: BoxMesh = BoxMesh.new()
	bx.size = Vector3(0.32, 0.42, 0.32)
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bx
	mm.instance_count = fs.size()
	for i in fs.size():
		var p: Vector3 = fs[i]
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 0.785), Vector3(p.x, _y(p.x, p.z) + 4.3, p.z)))
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color(0.95, 0.55, 0.25)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.6, 0.3)
	m.emission_energy_multiplier = 1.6
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_kok.add_child(mi)


# Taş kapı: karo kenarında, dışa bakan yüzde. Kemer açıklığı sokak genişliği (6 m), kemer tepesi 6 m, kapı 9.5 m.
func _kapi(t: Vector2i, d: Vector2i, no: int = 0, orta: Vector2 = Vector2.ZERO) -> void:
	var c: Vector3 = Vector3((float(t.x) + 0.5) * 6.0 + float(d.x) * 3.0, 0.0, (float(t.y) + 0.5) * 6.0 + float(d.y) * 3.0)
	var yaw: float = 0.0 if d.y != 0 else PI * 0.5
	var kok: Node3D = Node3D.new()
	kok.position = Vector3(c.x, _y(c.x, c.z), c.z)
	kok.rotation.y = yaw
	_kok.add_child(kok)
	var tas: StandardMaterial3D = StandardMaterial3D.new()
	tas.albedo_color = TAS
	tas.roughness = 0.9
	for sx in [-1.0, 1.0]:
		_kutu(kok, Vector3(float(sx) * 3.75, 4.75, 0.0), Vector3(1.5, 9.5, 1.4), tas)          # ayaklar
		_kutu(kok, Vector3(float(sx) * 3.75, 9.65, 0.0), Vector3(1.8, 0.3, 1.6), tas)
	_kutu(kok, Vector3(0.0, 8.1, 0.0), Vector3(6.0, 2.8, 1.2), tas)                            # kemer üstü duvar
	_kutu(kok, Vector3(0.0, 9.65, 0.0), Vector3(9.4, 0.4, 1.6), tas)                           # korniş
	# kemer: yarım daire sırtı kademeli taşlarla (r 3, üzengi 5.0 → tepe 8.0; altı açık)
	for i in 9:
		var a: float = PI * (float(i) + 0.5) / 9.0
		var p: Vector3 = Vector3(cos(a) * 3.0, 5.0 + sin(a) * 2.6, 0.0)
		var kemer: StandardMaterial3D = tas
		if i % 2 == 0:
			kemer = StandardMaterial3D.new()
			kemer.albedo_color = KIRMIZI
		var mi: MeshInstance3D = _kutu(kok, p, Vector3(1.15, 0.55, 1.3), kemer)
		mi.rotation.z = a - PI * 0.5
	# tuğra levhası: yeşil zemin, altın çerçeve
	var yesil: StandardMaterial3D = StandardMaterial3D.new()
	yesil.albedo_color = Color(0.1, 0.32, 0.22)
	var altin: StandardMaterial3D = StandardMaterial3D.new()
	altin.albedo_color = Color(0.85, 0.68, 0.3)
	altin.metallic = 0.6
	altin.roughness = 0.35
	for sz in [-1.0, 1.0]:
		_kutu(kok, Vector3(0.0, 8.35, float(sz) * 0.64), Vector3(2.3, 1.2, 0.06), altin)
		_kutu(kok, Vector3(0.0, 8.35, float(sz) * 0.68), Vector3(2.0, 0.95, 0.06), yesil)
	if LEVHA_ON and no > 0:
		var yon: Vector2 = Vector2(t) + Vector2(0.5, 0.5) - orta
		var dilim: int = posmod(int(round(atan2(yon.y, yon.x) / (PI * 0.25))), 8)
		var ad: String = String(KAPI_AD[dilim])
		for sz2 in [-1.0, 1.0]:
			var ust: Label3D = _yazi("KAPALIÇARŞI", 46, Color(0.93, 0.78, 0.38))
			ust.position = Vector3(0.0, 8.5, float(sz2) * 0.72)
			ust.rotation.y = 0.0 if sz2 > 0.0 else PI
			kok.add_child(ust)
			var alt: Label3D = _yazi("%s · %d" % [ad, no], 21, Color(0.95, 0.93, 0.86))
			alt.position = Vector3(0.0, 8.1, float(sz2) * 0.72)
			alt.rotation.y = ust.rotation.y
			kok.add_child(alt)


func _yazi(m: String, boy: int, renk: Color) -> Label3D:
	var l: Label3D = Label3D.new()
	l.text = m
	l.font = FONT
	l.font_size = boy
	l.pixel_size = 0.006
	l.modulate = renk
	l.outline_size = 0
	l.double_sided = false
	l.shaded = true
	l.visibility_range_end = 70.0
	return l


func _kutu(kok: Node3D, p: Vector3, s: Vector3, m: Material) -> MeshInstance3D:
	var b: BoxMesh = BoxMesh.new()
	b.size = s
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = b
	mi.position = p
	mi.material_override = m
	kok.add_child(mi)
	return mi


# Tonozun altında kamera tonozun içinde kalsın: hedef çarşı sokağındaysa kamera en çok tonoz tepesinin 0.6 m altına.
func cam_fix(pos: Vector3, target: Vector3) -> Vector3:
	if not ENABLED or _fp.size.x == 0:
		return pos
	var tx: int = int(floor(target.x / 6.0))
	var ty: int = int(floor(target.z / 6.0))
	if not _ic(Vector2i(tx, ty)) or not _sokak(tx, ty):
		return pos
	var tavan: float = _y(target.x, target.z) + TONOZ_Y + R_IC - 0.6
	if pos.y > tavan:
		var d: Vector3 = pos - target
		var k: float = (tavan - target.y) / maxf(d.y, 0.01)
		pos = target + d * clampf(k, 0.2, 1.0)
		pos.y = minf(pos.y, tavan)
	return pos
