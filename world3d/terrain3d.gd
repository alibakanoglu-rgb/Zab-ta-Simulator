extends RefCounted
# v56 H6b arazi ve yokuşlar: İstanbul'un tepeleri. Kapatmak için ENABLED = false (her şey eski düz zemine döner).
# Veri: <bölge>/height.png (tools/arazi_uret.py üretir) — 1 piksel = 1 karo, karo merkezindeki yükseklik
#   R*256 + G = santimetre, B = merdivenli sokak ekseni (1: x, 2: z).
# Nasıl çizilir:
#   * şehir parçaları (zemin, bina, kaldırım, refüj) city.gdshader'da tepe dokusuyla köşe köşe yükselir (CPU maliyeti yok);
#   * yaya, araç, oyuncu, tabela, simge yapı gibi tek tek yerleşenler at() ile yükselir;
#   * 2D oyun mantığı değişmez: yükseklik yalnız görüntüdür.
# Bölgede height.png yoksa (Bodrum, Antalya, Adana) zemin düz kalır.

const ENABLED: bool = true
const STAIRS: bool = true                # merdivenli yaya sokakları (yalnız görüntü)
const TILE_M: float = 6.0
const SLOPE_SPEED: bool = true           # v59: yokuşta yürüyüş/araç hızı etkilenir (kapatmak: false)

static var _w: int = 0
static var _h: int = 0
static var _hm: PackedFloat32Array = PackedFloat32Array()   # karo merkezinde metre
static var _stair: PackedByteArray = PackedByteArray()
static var max_h: float = 0.0
static var tex: ImageTexture = null


static func load_region() -> void:
	_w = 0
	_h = 0
	_hm = PackedFloat32Array()
	_stair = PackedByteArray()
	max_h = 0.0
	tex = null
	if not ENABLED:
		return
	var p: String = String(Game.region_dir) + "/height.png"
	if not ResourceLoader.exists(p) and not FileAccess.file_exists(p):
		return
	var img: Image = Game.veri_resmi("height.png")   # v444: içe aktarma ayarından bağımsız ham okuma
	if img == null:
		return
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGB8:
		img.convert(Image.FORMAT_RGB8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	var d: PackedByteArray = img.get_data()
	if d.size() < w * h * 3:
		return
	var hm: PackedFloat32Array = PackedFloat32Array()
	hm.resize(w * h)
	var stc: PackedByteArray = PackedByteArray()
	stc.resize(w * h)
	var mx: float = 0.0
	for i in w * h:
		var v: float = float(int(d[i * 3]) * 256 + int(d[i * 3 + 1])) / 100.0
		hm[i] = v
		stc[i] = d[i * 3 + 2]
		if v > mx:
			mx = v
	var fimg: Image = Image.create_from_data(w, h, false, Image.FORMAT_RF, hm.to_byte_array())
	fimg.convert(Image.FORMAT_RH)               # yarım duyarlık: her ekran kartında doğrusal süzülür
	tex = ImageTexture.create_from_image(fimg)
	_hm = hm
	_stair = stc
	_w = w
	_h = h
	max_h = mx


static func active() -> bool:
	return _w > 0


# Dünya metresinden (x, z) zemin yüksekliği. Karo merkezleri arasında çift doğrusal (shader'daki doku süzmesiyle aynı).
static func at(x: float, z: float) -> float:
	if _w == 0:
		return 0.0
	var fx: float = clampf(x / TILE_M - 0.5, 0.0, float(_w - 1))
	var fz: float = clampf(z / TILE_M - 0.5, 0.0, float(_h - 1))
	var ix: int = mini(int(fx), _w - 2)
	var iz: int = mini(int(fz), _h - 2)
	var tx: float = fx - float(ix)
	var tz: float = fz - float(iz)
	var i0: int = iz * _w + ix
	var a: float = lerpf(_hm[i0], _hm[i0 + 1], tx)
	var b: float = lerpf(_hm[i0 + _w], _hm[i0 + _w + 1], tx)
	return lerpf(a, b, tz)


# 2D dünya pikselinden (8 px = 1 m) zemin yüksekliği.
static func at_px(p: Vector2) -> float:
	return at(p.x / 8.0, p.y / 8.0)


# v59: 2D yönde eğim (yükselme / yatay mesafe; + yokuş yukarı). p: dünya pikseli, d: yön.
static func grade_px(p: Vector2, d: Vector2) -> float:
	if _w == 0 or not SLOPE_SPEED or d.length() < 0.001:
		return 0.0
	var dn: Vector2 = d.normalized()
	return (at_px(p + dn * 16.0) - at_px(p - dn * 16.0)) / 4.0


# v59: yaya hızı çarpanı: yokuş yukarı yavaşlar (%11'de ~%72), aşağı biraz hızlanır.
static func walk_factor(p: Vector2, d: Vector2) -> float:
	var g: float = grade_px(p, d)
	if g > 0.0:
		return clampf(1.0 - 2.5 * g, 0.7, 1.0)
	return clampf(1.0 - 0.8 * g, 1.0, 1.1)


# Konuma ve baş açısına göre eğime yatık dönüş (araçlar: burun yokuşa kalkar). Model -Z'ye bakar.
static func tilt(pos: Vector3, yaw: float, half_len: float) -> Basis:
	var b: Basis = Basis(Vector3.UP, yaw)
	if _w == 0:
		return b
	return b * Basis(Vector3.RIGHT, pitch(pos, yaw, half_len))


# Burun ile kuyruk arasındaki yükseklik farkından yunuslama açısı (radyan, + burun yukarı).
static func pitch(pos: Vector3, yaw: float, half_len: float) -> float:
	if _w == 0:
		return 0.0
	var f: Vector3 = Basis(Vector3.UP, yaw) * Vector3(0.0, 0.0, -half_len)
	var hf: float = at(pos.x + f.x, pos.z + f.z)
	var hb: float = at(pos.x - f.x, pos.z - f.z)
	return atan2(hf - hb, half_len * 2.0)


# Şehir malzemesine tepe dokusunu ver (city.gdshader köşeleri bununla yükseltir).
static func apply(mat: ShaderMaterial, w_tiles: int, h_tiles: int) -> void:
	if mat == null:
		return
	if tex == null:
		mat.set_shader_parameter("arazi_on", 0.0)
		return
	mat.set_shader_parameter("arazi_tex", tex)
	mat.set_shader_parameter("arazi_boyut", Vector2(float(w_tiles) * TILE_M, float(h_tiles) * TILE_M))
	mat.set_shader_parameter("arazi_on", 1.0)


# Shader'la yükselen mesh'in sınır kutusu düz zemine göredir: kamera tepeye bakınca parça kırpılmasın.
static func cull(gi: GeometryInstance3D) -> void:
	if _w > 0 and gi != null:
		gi.extra_cull_margin = max_h + 4.0


# Bir düğümün doğrudan çocuklarını (konumla yerleşmiş tabela/yazı) zemine oturt. Bir kez yapılır.
static func lift_children(root: Node3D) -> void:
	if _w == 0 or root == null:
		return
	for c in root.get_children():
		var n: Node3D = c as Node3D
		if n == null or n.has_meta("arazi") or n is MeshInstance3D:
			continue
		n.set_meta("arazi", true)
		n.position.y += at(n.position.x, n.position.z)


# Merdiven ekseni: 0 yok, 1 x boyunca, 2 z boyunca.
static func stair_axis(tx: int, ty: int) -> int:
	if not STAIRS or _w == 0 or tx < 0 or ty < 0 or tx >= _w or ty >= _h:
		return 0
	return int(_stair[ty * _w + tx])


# Merdivenli sokak: iki kaldırım arasında basamaklar. Köşeler shader'da at() kadar yükseltildiği için
# burada "seviye - at()" yazılır: basamak yüzü dünyada tam yatay olur. city: city3d (._quad kullanılır).
static func stairs(city, st: SurfaceTool, tx: int, ty: int, axis: int) -> void:
	var x0: float = float(tx) * TILE_M
	var z0: float = float(ty) * TILE_M
	var n_steps: int = 5
	var stone: Color = Color(0.62, 0.6, 0.56)
	var riser: Color = Color(0.5, 0.48, 0.45)
	var rail: Color = Color(0.2, 0.21, 0.22)
	var lo: float = 1.5                     # yanlarda 1.5 m kaldırım/rampa payı
	var hi: float = TILE_M - 1.5
	# eksen boyunca s (0..6), yanlamasına u (lo..hi) → dünya noktası
	for i in n_steps:
		var s0: float = TILE_M * float(i) / float(n_steps)
		var s1: float = TILE_M * float(i + 1) / float(n_steps)
		var c0: Vector3 = _sp(x0, z0, axis, s0, (lo + hi) * 0.5)
		var c1: Vector3 = _sp(x0, z0, axis, s1, (lo + hi) * 0.5)
		var h0: float = at(c0.x, c0.z)
		var h1: float = at(c1.x, c1.z)
		var up_end: float = s1 if h1 >= h0 else s0          # basamağın yüksek ucu
		var low_end: float = s0 if h1 >= h0 else s1
		var cu: Vector3 = _sp(x0, z0, axis, up_end, (lo + hi) * 0.5)
		var level: float = at(cu.x, cu.z) + 0.02
		var a: Vector3 = _rel(_sp(x0, z0, axis, s0, lo), level)
		var b: Vector3 = _rel(_sp(x0, z0, axis, s1, lo), level)
		var c: Vector3 = _rel(_sp(x0, z0, axis, s1, hi), level)
		var d: Vector3 = _rel(_sp(x0, z0, axis, s0, hi), level)
		city._quad(st, a, b, c, d, Vector3.UP, stone)
		# alçak uçtaki dik yüz (rıht): zeminden basamak seviyesine
		var ra: Vector3 = _sp(x0, z0, axis, low_end, lo)
		var rb: Vector3 = _sp(x0, z0, axis, low_end, hi)
		var ax: Vector3 = Vector3.RIGHT if axis == 1 else Vector3.BACK
		var nrm: Vector3 = -ax if low_end == s0 else ax       # rıht yokuş aşağı bakar
		city._quad(st, Vector3(ra.x, 0.0, ra.z), Vector3(rb.x, 0.0, rb.z), _rel(rb, level), _rel(ra, level), nrm, riser)
		# yan yüzler (basamağın kaldırıma bakan kenarı)
		for u in [lo, hi]:
			var uu: float = u
			var p0: Vector3 = _sp(x0, z0, axis, s0, uu)
			var p1: Vector3 = _sp(x0, z0, axis, s1, uu)
			var perp: Vector3 = Vector3.BACK if axis == 1 else Vector3.RIGHT
			city._quad(st, Vector3(p0.x, 0.0, p0.z), Vector3(p1.x, 0.0, p1.z), _rel(p1, level), _rel(p0, level), -perp if uu == lo else perp, riser)
	# korkuluk: iki yanda ince demir, zeminden 0.9 m (eğimi izler, köşeler shader'da yükselir)
	for u2 in [lo - 0.1, hi + 0.1]:
		var uv: float = u2
		var q0: Vector3 = _sp(x0, z0, axis, 0.0, uv)
		var q1: Vector3 = _sp(x0, z0, axis, TILE_M, uv)
		var side: Vector3 = (Vector3(0.0, 0.0, 0.03) if axis == 1 else Vector3(0.03, 0.0, 0.0))
		city._quad(st, q0 + Vector3(0, 0.88, 0) - side, q1 + Vector3(0, 0.88, 0) - side, q1 + Vector3(0, 0.94, 0) + side, q0 + Vector3(0, 0.94, 0) + side, Vector3.UP, rail)
		for k in 3:
			var pk: Vector3 = _sp(x0, z0, axis, 0.5 + float(k) * 2.5, uv)
			city._quad(st, pk - side, pk + side, pk + side + Vector3(0, 0.9, 0), pk - side + Vector3(0, 0.9, 0), Vector3.UP, rail)


static func _sp(x0: float, z0: float, axis: int, s: float, u: float) -> Vector3:
	if axis == 1:
		return Vector3(x0 + s, 0.0, z0 + u)
	return Vector3(x0 + u, 0.0, z0 + s)


# Dünyada "level" yüksekliğinde duracak köşe: shader at() ekleyeceği için çıkarılır.
static func _rel(p: Vector3, level: float) -> Vector3:
	return Vector3(p.x, maxf(0.0, level - at(p.x, p.z)), p.z)
