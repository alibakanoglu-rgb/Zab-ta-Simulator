extends Node3D
# v38 H7: Su ve kıyı. city3d.gd _init'te kurar (WT.ENABLED).
# - Deniz: tek büyük düzlem + water.gdshader (yönlü dalga normali, güneş parıltısı, kıyıda açık renk ve
#   köpük, gece kıyı ışığı yansıması). city3d su karolarının üst yüzünü artık çizmez; kıyı duvarı kalır.
# - Rıhtım (QUAY karoları): suya bakan kenarda granit kenar taşı, demir babalar, duvarda lastik usturmaça,
#   babadan tekneye halat. Teknelerin yeri rıhtım karosundan hesaplanır, MultiMesh ile dalgada sallanır.
# - Martılar: oyuncunun yakınındaki su üstünde daire çizip kanat çırpar.
# v43: kıyı hayatı (oltacı, simitçi-martı, bank, çay bahçesi, uzak gemiler, vapur köpük izi) → shore_life3d.gd (SL.ENABLED).
# KAPATMA: ENABLED = false → v37 görünümü (düz renkli su karoları, tekne ve martı yok).

const ENABLED: bool = true
const WATER: int = 0
const QUAY: int = 8
const WATER_Y: float = -0.7
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const BOAT_P: float = 0.2
const BOAT_MAX: int = 120
const BOAT_R: float = 260.0
const GULLS: int = 22
const SL = preload("res://world3d/shore_life3d.gd")
const DLG = preload("res://world3d/dalga3d.gd")   # v277 dalgaya göre sallantı (ENABLED)
const GRANITE: Color = Color(0.78, 0.76, 0.72)
const IRON: Color = Color(0.1, 0.1, 0.11)

var city                                  # city3d.gd
var material: ShaderMaterial
var _boats: Dictionary = {}               # karo*4+kenar → [konum, yön açısı]
var _near: Array = []
var _scan_t: float = 0.0
var _boat_mm: MultiMesh
var _gull_mm: MultiMesh
var _gull_mat: ShaderMaterial
var _gull: Array = []                     # [merkez, yarıçap, hız, evre, yükseklik] ya da boş
var _gull_seed_at: Vector3 = Vector3(1e9, 0, 0)
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _t: float = 0.0
var _x0: float = 0.0
var _z0: float = 0.0
var _s: int = 0
var kspots: Dictionary = {}               # v144: rıhtım insanları (shore_life3d yazar, kopru_insan3d çizer)
var krev: int = 0
var bspots: Dictionary = {}               # v298: boş rıhtım bankları (shore_life3d yazar, sahil_mola3d oturtur)
var brev: int = 0


func _init() -> void:
	material = ShaderMaterial.new()
	material.shader = load("res://world3d/water.gdshader")
	_boat_mm = MultiMesh.new()
	_boat_mm.transform_format = MultiMesh.TRANSFORM_3D
	_boat_mm.mesh = _boat_mesh()
	_boat_mm.instance_count = BOAT_MAX
	_boat_mm.visible_instance_count = 0
	var bmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	bmi.multimesh = _boat_mm
	var bm: StandardMaterial3D = StandardMaterial3D.new()
	bm.vertex_color_use_as_albedo = true
	bm.roughness = 0.75
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	bmi.material_override = bm
	add_child(bmi)
	_gull_mm = MultiMesh.new()
	_gull_mm.transform_format = MultiMesh.TRANSFORM_3D
	_gull_mm.mesh = _gull_mesh()
	_gull_mm.instance_count = GULLS
	_gull_mm.visible_instance_count = 0
	var gmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	gmi.multimesh = _gull_mm
	_gull_mat = ShaderMaterial.new()
	_gull_mat.shader = load("res://world3d/gull.gdshader")
	gmi.material_override = _gull_mat
	gmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(gmi)
	_rng.seed = 4242
	if SL.ENABLED:
		var sl = SL.new()
		sl.wt = self
		add_child(sl)


# Bölge değişince: kara/su dokusu yenilenir, tekne listesi boşalır (parçalar kurulurken yeniden dolar).
func reset() -> void:
	_boats.clear()
	_near.clear()
	SL.reset()
	kspots.clear()
	krev += 1
	bspots.clear()
	brev += 1
	_boat_mm.visible_instance_count = 0
	_gull.clear()
	_gull_seed_at = Vector3(1e9, 0, 0)
	if Game.land == null:
		return
	var img: Image = Game.land.duplicate() as Image
	if img.get_format() != Image.FORMAT_RGB8:
		img.convert(Image.FORMAT_RGB8)
	material.set_shader_parameter("land_tex", ImageTexture.create_from_image(img))
	# v465: kapalı su (Haliç, koy) oranı için bulanık kara maskesi: kara (r > 0) → 1, su → 0, 8 karoda bir örnek (su2.gdshader)
	var kb: Image = img.duplicate() as Image
	kb.adjust_bcs(255.0, 1.0, 1.0)
	kb.resize(maxi(1, kb.get_width() / 8), maxi(1, kb.get_height() / 8), Image.INTERPOLATE_LANCZOS)
	material.set_shader_parameter("kapali_tex", ImageTexture.create_from_image(kb))
	material.set_shader_parameter("kapali_hazir", 1.0)


# --- geometri ---
static func _qd(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


static func _bx(st: SurfaceTool, a: Vector3, b: Vector3, col: Color) -> void:
	var x0: float = minf(a.x, b.x)
	var x1: float = maxf(a.x, b.x)
	var y0: float = minf(a.y, b.y)
	var y1: float = maxf(a.y, b.y)
	var z0: float = minf(a.z, b.z)
	var z1: float = maxf(a.z, b.z)
	var sc: Color = col.darkened(0.12)
	_qd(st, Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.UP, col)
	_qd(st, Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x0, y1, z0), Vector3.LEFT, sc)
	_qd(st, Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3.RIGHT, sc)
	_qd(st, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x0, y1, z0), Vector3.FORWARD, sc)
	_qd(st, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.BACK, sc)


# Balıkçı teknesi: burun +X, sivri pruva, beyaz gövde + renkli bant, ahşap güverte, küçük kaptan köşkü.
func _boat_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim: Array = [Vector2(-2.4, -0.8), Vector2(1.0, -0.9), Vector2(2.6, 0.0), Vector2(1.0, 0.9), Vector2(-2.4, 0.8)]
	var hull: Color = Color(0.93, 0.93, 0.9)
	var band: Color = Color(0.16, 0.36, 0.66)
	for i in rim.size():
		var a: Vector2 = rim[i]
		var b: Vector2 = rim[(i + 1) % rim.size()]
		var ta: Vector3 = Vector3(a.x, 0.55, a.y)
		var tb: Vector3 = Vector3(b.x, 0.55, b.y)
		var ma: Vector3 = Vector3(a.x, 0.35, a.y)
		var mb: Vector3 = Vector3(b.x, 0.35, b.y)
		var ka: Vector3 = Vector3(a.x * 0.85, -0.35, a.y * 0.45)
		var kb: Vector3 = Vector3(b.x * 0.85, -0.35, b.y * 0.45)
		var n: Vector3 = (tb - ta).cross(Vector3.DOWN).normalized()
		_qd(st, ta, tb, mb, ma, n, band)
		_qd(st, ma, mb, kb, ka, n, hull)
	var deck: Color = Color(0.55, 0.4, 0.25)
	for i in range(1, rim.size() - 1):
		var p0: Vector2 = rim[0]
		var p1: Vector2 = rim[i]
		var p2: Vector2 = rim[i + 1]
		st.set_color(deck)
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(p0.x, 0.3, p0.y))
		st.add_vertex(Vector3(p1.x, 0.3, p1.y))
		st.add_vertex(Vector3(p2.x, 0.3, p2.y))
	_bx(st, Vector3(-1.6, 0.3, -0.5), Vector3(-0.5, 1.4, 0.5), Color(0.92, 0.9, 0.85))
	_bx(st, Vector3(-1.7, 1.4, -0.6), Vector3(-0.4, 1.48, 0.6), Color(0.7, 0.2, 0.15))
	_bx(st, Vector3(-0.52, 0.85, -0.42), Vector3(-0.49, 1.25, 0.42), Color(0.2, 0.26, 0.32))
	_bx(st, Vector3(-1.1, 1.48, -0.03), Vector3(-1.04, 2.6, 0.03), Color(0.3, 0.3, 0.3))
	return st.commit()


# Martı: gövde -Z yönünde, kanatlar X ekseninde (shader uçları çırpar).
func _gull_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var white: Color = Color(0.95, 0.95, 0.93)
	var grey: Color = Color(0.62, 0.64, 0.68)
	var black: Color = Color(0.1, 0.1, 0.1)
	_bx(st, Vector3(-0.07, -0.06, -0.25), Vector3(0.07, 0.07, 0.25), white)
	_bx(st, Vector3(-0.05, -0.02, -0.36), Vector3(0.05, 0.08, -0.25), white)
	_bx(st, Vector3(-0.015, 0.0, -0.44), Vector3(0.015, 0.03, -0.36), Color(0.95, 0.75, 0.15))
	for sg in [-1.0, 1.0]:
		var s: float = sg
		_qd(st, Vector3(0.06 * s, 0.03, -0.12), Vector3(0.45 * s, 0.03, -0.08), Vector3(0.45 * s, 0.03, 0.1), Vector3(0.06 * s, 0.03, 0.12), Vector3.UP, grey)
		_qd(st, Vector3(0.45 * s, 0.03, -0.08), Vector3(0.72 * s, 0.03, 0.0), Vector3(0.72 * s, 0.03, 0.06), Vector3(0.45 * s, 0.03, 0.1), Vector3.UP, black)
	_qd(st, Vector3(-0.06, 0.02, 0.25), Vector3(0.06, 0.02, 0.25), Vector3(0.09, 0.02, 0.4), Vector3(-0.09, 0.02, 0.4), Vector3.UP, white)
	return st.commit()


# --- rıhtım (city3d parça kurarken QUAY karoları için çağırır; sd = ayrıntı mesh'i) ---
func _w(c: float, u: float, y: float) -> Vector3:
	match _s:
		0:
			return Vector3(_x0 + c, y, _z0 + u)
		1:
			return Vector3(_x0 + 6.0 - c, y, _z0 + u)
		2:
			return Vector3(_x0 + u, y, _z0 + c)
	return Vector3(_x0 + u, y, _z0 + 6.0 - c)


func quay(sd: SurfaceTool, tx: int, ty: int) -> void:
	_x0 = float(tx) * 6.0
	_z0 = float(ty) * 6.0
	for s in 4:
		var nv: Vector2i = NB[s]
		if city.t_at(tx + nv.x, ty + nv.y) != WATER:
			continue
		_s = s
		_bx(sd, _w(0.0, 0.0, 0.0), _w(0.45, 6.0, 0.1), GRANITE)               # granit kenar taşı
		var hb: float = city._hash(tx * 3 + s, ty * 5 + 1)
		for k in 2:
			var u: float = 1.5 + 3.0 * float(k)
			if hb > 0.75 and k == 1:
				continue
			_bx(sd, _w(0.12, u - 0.15, 0.1), _w(0.42, u + 0.15, 0.55), IRON)    # baba
			_bx(sd, _w(0.08, u - 0.19, 0.55), _w(0.46, u + 0.19, 0.63), IRON)
		if city._hash(tx + 11, ty * 3 + s) < 0.45:
			# eski lastik usturmaça: kıyı duvarında
			var ut: float = 2.4 + city._hash(tx, ty + s) * 1.2
			_bx(sd, _w(-0.18, ut, -0.62), _w(0.0, ut + 0.6, -0.1), Color(0.07, 0.07, 0.07))
		var boat: bool = city._hash(tx * 7 + s, ty + 29) < BOAT_P
		SL.decorate(self, sd, tx, ty, s, boat)
		if boat:
			var ctr: Vector3 = _w(-2.0, 3.0, WATER_Y)
			var along: Vector3 = _w(0.0, 1.0, 0.0) - _w(0.0, 0.0, 0.0)
			var yaw: float = atan2(-along.z, along.x)
			if city._hash(tx + s, ty) < 0.5:
				yaw += PI
			_boats[(ty * 100000 + tx) * 4 + s] = [ctr, yaw]
			_rope(sd, _w(0.27, 1.5, 0.6), _w(-1.15, 1.2, WATER_Y + 0.5))


func _rope(sd: SurfaceTool, a: Vector3, b: Vector3) -> void:
	var col: Color = Color(0.72, 0.64, 0.45)
	var prev: Vector3 = a
	for i in range(1, 5):
		var t: float = float(i) / 4.0
		var q: Vector3 = a.lerp(b, t) - Vector3(0, 0.25 * 4.0 * t * (1.0 - t), 0)
		var side: Vector3 = (q - prev).cross(Vector3.UP)
		side = side.normalized() * 0.025 if side.length() > 0.001 else Vector3(0.025, 0, 0)
		_qd(sd, prev - side, q - side, q + side, prev + side, Vector3.UP, col)
		prev = q


# --- her kare ---
func _process(delta: float) -> void:
	if city == null or city.material == null:
		return
	_t += delta
	var nt = city.material.get_shader_parameter("night")
	var wt = city.material.get_shader_parameter("wet")
	var night: float = float(nt) if nt != null else 0.0
	material.set_shader_parameter("night", night)
	material.set_shader_parameter("wet", float(wt) if wt != null else 0.0)
	DLG.islak = float(wt) if wt != null else 0.0     # v277
	_gull_mat.set_shader_parameter("night", night)
	var f: Vector3 = Vector3(city.focus_px.x / 8.0, 0.0, city.focus_px.y / 8.0)
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = 0.3
		_near.clear()
		for k in _boats:
			var e: Array = _boats[k]
			var p: Vector3 = e[0]
			if absf(p.x - f.x) < BOAT_R and absf(p.z - f.z) < BOAT_R:
				_near.append(e)
				if _near.size() >= BOAT_MAX:
					break
	for i in _near.size():
		var e2: Array = _near[i]
		var p2: Vector3 = e2[0]
		var yaw: float = float(e2[1])
		var ph: float = float(i) * 1.37
		if DLG.ENABLED:
			# v277: shader dalgasıyla eş zamanlı (dalga geçtikçe tekneler sırayla kalkar) + çok hafif rıhtım çekişi
			var bx: Transform3D = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, sin(_t * 0.7 + ph) * 0.012), p2)
			_boat_mm.set_instance_transform(i, DLG.gemi(bx, 6.0, 2.2, 2.4))
			continue
		var b: Basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, sin(_t * 1.1 + ph) * 0.05) * Basis(Vector3.BACK, sin(_t * 0.8 + ph) * 0.025)
		_boat_mm.set_instance_transform(i, Transform3D(b, p2 + Vector3(0, sin(_t * 1.3 + ph) * 0.07, 0)))
	_boat_mm.visible_instance_count = _near.size()
	_gulls(f)


func _gulls(f: Vector3) -> void:
	if _gull_seed_at.distance_to(f) > 140.0:
		_gull_seed_at = f
		_gull.clear()
		var fd: Array = []
		for e in SL.feeders:
			var fp: Vector3 = e
			if fp.distance_to(f) < 170.0 and fd.size() < 3:
				fd.append(fp)
		for i in GULLS:
			var found: Array = []
			if i < fd.size() * 3:
				# v43: simit atanın önünde alçaktan dönen martılar
				var fc: Vector3 = fd[i / 3]
				found = [fc, _rng.randf_range(1.8, 4.0), _rng.randf_range(0.5, 0.9) * (1.0 if i % 2 == 0 else -1.0),
					_rng.randf() * TAU, _rng.randf_range(2.5, 5.0)]
				_gull.append(found)
				continue
			for _tries in 14:
				var p: Vector3 = f + Vector3(_rng.randf_range(-160.0, 160.0), 0.0, _rng.randf_range(-160.0, 160.0))
				if city.t_at(int(floor(p.x / 6.0)), int(floor(p.z / 6.0))) == WATER:
					found = [p, _rng.randf_range(6.0, 22.0), _rng.randf_range(0.25, 0.6) * (1.0 if _rng.randf() < 0.5 else -1.0),
						_rng.randf() * TAU, _rng.randf_range(7.0, 22.0)]
					break
			_gull.append(found)
	var n: int = 0
	for e in _gull:
		var g: Array = e
		if g.is_empty():
			continue
		var c: Vector3 = g[0]
		var r: float = float(g[1])
		var w: float = float(g[2])
		var a: float = float(g[3]) + _t * w
		var pos: Vector3 = c + Vector3(cos(a) * r, float(g[4]) + sin(_t * 0.7 + float(g[3])) * 1.2, sin(a) * r)
		var tg: Vector3 = Vector3(-sin(a), 0.0, cos(a)) * signf(w)
		var bas: Basis = Basis.looking_at(tg, Vector3.UP) * Basis(Vector3.BACK, -0.25 * signf(w))
		_gull_mm.set_instance_transform(n, Transform3D(bas, pos))
		n += 1
	_gull_mm.visible_instance_count = n
