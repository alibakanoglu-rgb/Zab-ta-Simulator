extends Node3D
# v123 H12: Kuzey kenarın ötesi — sahte uzak şehir şeridi.
# Harita kuzeyde (y = 0) bitiyor; arazi orada 0 m'ye iniyor ve ötesi deniz düzlemiydi. Şişli'den, Mecidiyeköy
# yokuşundan ya da Haliç'in ucundan kuzeye bakınca şehir birden "denize" dönüyordu. Bu düğüm harita dışında
# (z < 0, ≈1,3 km derinlik) yalnız uzaktan görülecek kaba bir şehir kurar:
#  - Zemin: kuzeye doğru yavaşça yükselen dalgalı tepeler (Kağıthane/Eyüp sırtları), kenarda 0 m (harita zeminiyle birleşir).
#  - Orta katlı apartman yığınları (4-9 kat, krem/bej/somon/gri), batıda daha seyrek ve alçak, aralarda yeşil boşluk.
#  - Büyükdere Caddesi'nin kuzey ucunda (Levent-Maslak yönü) cam kuleler kümesi (70-190 m), birkaç tanesi ince ve çok yüksek.
#  - far_city.gdshader ile aynı pencere deseni: gündüz koyu cam, gece saate göre yanan pencereler; sis uzakta siluete çevirir.
# Ayrıntılı şehirle çakışmaz (tamamen harita dışında). Bölge değişince baştan kurulur; haritanın üst kenarı çoğunlukla
# su ise (başka bölge) hiç kurulmaz. Parça parça (karede bir 600 m'lik dilim) kurulur.
# Bağlantı: world3d.setup → far_city'den hemen sonra; kendi _process'i var.
# KAPATMA: ENABLED = false (kuzey kenarın ötesi eskisi gibi deniz düzlemi).

const ENABLED: bool = true
const BS = preload("res://world3d/bolge_sabit.gd")
const TILE_M: float = 6.0
const DEPTH_M: float = 1300.0
const NEAR_CELL: float = 36.0            # kenara yakın (ilk 600 m) hücre
const FAR_CELL: float = 60.0
const SLICE_M: float = 600.0
const LEVENT_X_TILE: float = 1160.0      # Büyükdere Cd. kuzey ucu (routes.json yol11 son noktası)
const APT: Array = [Color(0.88, 0.83, 0.72), Color(0.84, 0.76, 0.66), Color(0.9, 0.78, 0.7), Color(0.78, 0.77, 0.74),
	Color(0.86, 0.86, 0.82), Color(0.8, 0.7, 0.6), Color(0.74, 0.72, 0.7), Color(0.92, 0.88, 0.78)]
const ROOF: Array = [Color(0.62, 0.36, 0.28), Color(0.55, 0.53, 0.5), Color(0.66, 0.64, 0.6), Color(0.5, 0.33, 0.27)]
const GLASS: Array = [Color(0.42, 0.52, 0.6), Color(0.5, 0.58, 0.62), Color(0.36, 0.44, 0.52), Color(0.6, 0.64, 0.66)]

var w3d = null
var city = null
var _mat: ShaderMaterial = null
var _parts: Array = []
var _queue: Array = []
var _rk: String = ""


func setup(w) -> void:
	w3d = w
	city = w.city
	if not ENABLED:
		return
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://world3d/far_city.gdshader")
	_mat.set_shader_parameter("near_rect", Vector4(0.0, 0.0, 0.0, 0.0))   # hiçbir yer atılmaz


func _process(_d: float) -> void:
	if not ENABLED or city == null or _mat == null:
		return
	if city._w == 0:
		return
	var rk: String = "%s_%d_%d" % [Game.region, city._w, city._h]
	if _rk != rk:
		_rk = rk
		_restart()
	if not _queue.is_empty():
		_build_slice(int(_queue.pop_front()))
	_mat.set_shader_parameter("night", w3d.night_k)
	_mat.set_shader_parameter("lit", _lit(Game.hour()))


# far_city3d._lit ile aynı eğri (akşam dolu, gece yarısından sonra azalır).
func _lit(h: float) -> float:
	if h >= 18.0 and h < 22.5:
		return 0.62
	if h >= 22.5 or h < 1.0:
		return 0.4
	if h < 5.0:
		return 0.14
	if h < 7.5:
		return 0.3
	return 0.2


func _restart() -> void:
	for p in _parts:
		(p as Node).queue_free()
	_parts = []
	_queue = []
	# üst kenar çoğunlukla su ise (başka bölge) kurma
	var land: int = 0
	var step: int = maxi(1, city._w / 64)
	var n: int = 0
	for x in range(0, city._w, step):
		n += 1
		if city.t_at(x, 0) != city.WATER or city.t_at(x, 4) != city.WATER:
			land += 1
	if n == 0 or land * 2 < n:
		return
	var width_m: float = float(city._w) * TILE_M
	var ns: int = int(ceil(width_m / SLICE_M))
	# oyuncuya yakın dilimler önce
	var px_m: float = float(city.focus_px.x) / 8.0
	var all: Array = []
	for i in ns:
		all.append(i)
	all.sort_custom(func(a: int, b: int) -> bool:
		return absf((float(a) + 0.5) * SLICE_M - px_m) < absf((float(b) + 0.5) * SLICE_M - px_m))
	_queue = all


static func _h(a: float, b: float, s: float) -> float:
	var v: float = sin(a * 12.9898 + b * 78.233 + s * 37.719) * 43758.5453
	return v - floor(v)


# Zemin yüksekliği (m): kenarda 0, kuzeye doğru 300 m içinde tepelere açılır.
func _hill(x: float, z: float) -> float:
	var ramp: float = clampf(-z / 300.0, 0.0, 1.0)
	ramp = ramp * ramp * (3.0 - 2.0 * ramp)
	var w: float = sin(x / 610.0 + 1.3) * 0.5 + sin(x / 233.0 + z / 410.0) * 0.3 + sin(z / 520.0 - x / 900.0) * 0.4
	var base: float = 10.0 + 14.0 * clampf(-z / DEPTH_M, 0.0, 1.0)      # uzaklaştıkça sırtlar yükselir
	return ramp * maxf(0.0, base + w * 16.0)


func _build_slice(si: int) -> void:
	var vs: PackedVector3Array = PackedVector3Array()
	var ns: PackedVector3Array = PackedVector3Array()
	var cs: PackedColorArray = PackedColorArray()
	var ix: PackedInt32Array = PackedInt32Array()
	var width_m: float = float(city._w) * TILE_M
	var x0: float = float(si) * SLICE_M
	var x1: float = minf(width_m, x0 + SLICE_M)
	var lev_x: float = float(BS.al("kuzey", "levent_x", LEVENT_X_TILE)) * TILE_M
	var z: float = 0.0
	while z > -DEPTH_M:
		var cz: float = NEAR_CELL if z > -600.0 else FAR_CELL
		var x: float = x0
		while x < x1:
			var cx: float = minf(cz, x1 - x)
			_cell(x, z - cz, x + cx, z, lev_x, vs, ns, cs, ix)
			x += cx
		z -= cz
	if vs.is_empty():
		return
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_NORMAL] = ns
	arr[Mesh.ARRAY_COLOR] = cs
	arr[Mesh.ARRAY_INDEX] = ix
	var am: ArrayMesh = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_parts.append(mi)


# Bir hücre: tepe zemini (köşe yükseklikleri sürekli) + 0-2 bina kütlesi (ya da Levent'te kule).
func _cell(ax: float, az: float, bx: float, bz: float, lev_x: float,
		vs: PackedVector3Array, ns: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array) -> void:
	var h00: float = _hill(ax, az)
	var h10: float = _hill(bx, az)
	var h11: float = _hill(bx, bz)
	var h01: float = _hill(ax, bz)
	var r0: float = _h(ax, az, 1.0)
	var r1: float = _h(ax, az, 2.0)
	var r2: float = _h(ax, az, 3.0)
	var green: bool = r2 < (0.3 if ax < 3600.0 else 0.12)                 # batı (Eyüp yönü) daha yeşil
	var gcol: Color = Color(0.36, 0.44, 0.3) if green else Color(0.5, 0.49, 0.46).lerp(Color(0.56, 0.53, 0.48), r1)
	_quad(vs, ns, cs, ix, Vector3(ax, h00 + 0.03, az), Vector3(bx, h10 + 0.03, az), Vector3(bx, h11 + 0.03, bz),
		Vector3(ax, h01 + 0.03, bz), Vector3.UP, gcol)
	if bz > -18.0:
		return                                                          # harita kenarına yapışık sıra boş (cadde hissi)
	var gy: float = minf(minf(h00, h10), minf(h11, h01)) - 1.5
	var sz: float = bx - ax
	var dz: float = bz - az
	# Levent / Maslak kuleleri: Büyükdere'nin kuzey ucu çevresinde
	var dl: float = Vector2((ax - lev_x) / 1.3, (az + 520.0)).length()
	var tower_k: float = clampf(1.0 - dl / 520.0, 0.0, 1.0)
	if not green and r0 < tower_k * 0.55:
		var th: float = 70.0 + 120.0 * _h(ax, az, 4.0) * (0.5 + 0.5 * tower_k)
		var tw: float = minf(sz, dz) * (0.42 + 0.25 * _h(ax, az, 5.0))
		if _h(ax, az, 6.0) < 0.25:
			tw *= 0.7                                                    # ince, çok yüksek kule
			th *= 1.2
		var tx: float = ax + (sz - tw) * r1
		var tz: float = az + (dz - tw) * r2
		var gl: Color = GLASS[int(_h(ax, az, 7.0) * float(GLASS.size())) % GLASS.size()]
		_box(vs, ns, cs, ix, tx, tz, tx + tw, tz + tw, gy, gy + 1.5 + th, gl.lightened(0.1), gl)
		if _h(ax, az, 8.0) < 0.5:                                         # alçak podyum
			_box(vs, ns, cs, ix, ax + 2.0, az + 2.0, bx - 2.0, bz - 2.0, gy, gy + 1.5 + 12.0, Color(0.55, 0.55, 0.55), Color(0.7, 0.7, 0.68))
		return
	if green:
		return
	# apartman yığını: 1-2 kütle, aralarında sokak boşluğu
	var west: bool = ax < 3600.0
	var floors_min: int = 3 if west else 4
	var floors_rng: int = 4 if west else 6
	var nb: int = 2 if r1 > 0.35 else 1
	var dist_k: float = clampf(-az / DEPTH_M, 0.0, 1.0)
	for b in nb:
		var fb: float = float(b)
		var k1: float = _h(ax + fb * 7.0, az, 9.0)
		var k2: float = _h(ax, az + fb * 7.0, 10.0)
		var fl: int = floors_min + int(k1 * float(floors_rng + 1))
		if not west and tower_k > 0.0 and k2 < tower_k * 0.4:
			fl += 6                                                      # kuleler arasında yüksek konut
		var bh: float = float(fl) * 3.1 + 1.0
		var w: float = (sz - 6.0) * (0.45 + 0.25 * k2) if nb == 2 else (sz - 6.0) * (0.6 + 0.35 * k2)
		var d: float = (dz - 6.0) * (0.55 + 0.4 * k1)
		var bx0: float = ax + 3.0 + (0.0 if b == 0 else sz - 6.0 - w)
		var bz0: float = az + 3.0 + (dz - 6.0 - d) * k2
		var ci: int = int(_h(ax, az + fb, 11.0) * float(APT.size())) % APT.size()
		var wall: Color = APT[ci]
		var roof: Color = ROOF[int(k1 * 4.0) % 4] if fl <= 4 else wall.darkened(0.25)
		wall = wall.darkened(0.08 * dist_k)
		_box(vs, ns, cs, ix, bx0, bz0, bx0 + w, bz0 + d, gy, gy + 1.5 + bh, roof, wall)


func _quad(vs: PackedVector3Array, ns: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array,
		a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	var i0: int = vs.size()
	vs.append(a)
	vs.append(b)
	vs.append(c)
	vs.append(d)
	for i in 4:
		ns.append(n)
		cs.append(col)
	ix.append(i0)
	ix.append(i0 + 1)
	ix.append(i0 + 2)
	ix.append(i0)
	ix.append(i0 + 2)
	ix.append(i0 + 3)


func _box(vs: PackedVector3Array, ns: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array,
		x0: float, z0: float, x1: float, z1: float, y0: float, y1: float, roof: Color, wall: Color) -> void:
	_quad(vs, ns, cs, ix, Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.UP, roof)
	var wd: Color = wall.darkened(0.08)
	_quad(vs, ns, cs, ix, Vector3(x1, y0, z0), Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(0, 0, -1), wd)
	_quad(vs, ns, cs, ix, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3(0, 0, 1), wall)
	_quad(vs, ns, cs, ix, Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x0, y1, z0), Vector3(-1, 0, 0), wall.darkened(0.15))
	_quad(vs, ns, cs, ix, Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(1, 0, 0), wall.darkened(0.04))
