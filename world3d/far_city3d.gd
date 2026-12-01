extends Node3D
# v45 H6a: Uzak şehir silueti (LOD).
# Ayrıntılı şehir (city3d) yalnız oyuncunun çevresindeki ~500 m'yi kurar; ötesi boş deniz düzlemi görünüyordu.
# Bu düğüm bütün haritanın kaba bir kopyasını kurar: 6×6 karoluk hücre başına zemin rengi ve 1-4 bina kütlesi
# (yüksekliği city.height_at'ten, rengi semt paletinden). Böylece tepeden, köprüden, kıyıdan bakınca karşı yaka,
# uzaktaki apartman yığınları ve plazalar sis içinde siluet olarak görünür. Gece pencereler saate göre yanar
# (akşam çoğu, gece 2'de azı). Ayrıntılı parçaların kapladığı alan shader'da atılır (üst üste binmez).
# Harita parça parça (karede bir blok) kurulur; bölge değişince baştan.
# KAPATMA: ENABLED = false → v44 görünümü (uzak şehir yok).

const ENABLED: bool = true
const CELL: int = 6                         # karo (36 m)
const BLOCK: int = 24                       # hücre (blok = 144 karo = 864 m; karede bir blok, takılma olmasın)
const TILE_M: float = 6.0
const FOG_DENSITY: float = 0.0026           # v44: 0.0035 — uzak siluet biraz daha seçilsin

var city
var w3d
var _mat: ShaderMaterial
var _blocks: Array = []
var _queue: Array = []                      # kurulacak blok anahtarları (Vector2i)
var _region: String = ""                  # bölge + harita boyu (değişince baştan kur)


func setup(w) -> void:
	w3d = w
	city = w.city
	if not ENABLED:
		return
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://world3d/far_city.gdshader")
	if w.env != null:
		w.env.fog_density = FOG_DENSITY


func _process(_d: float) -> void:
	if not ENABLED or city == null or _mat == null:
		return
	if city._w == 0:
		return
	var rk: String = "%s_%d_%d" % [Game.region, city._w, city._h]
	if _region != rk:
		_region = rk
		_restart()
	if not _queue.is_empty():
		var k: Vector2i = _queue.pop_front()
		_build_block(k)
	# ayrıntılı parçaların kapladığı kare (city3d._process ile aynı hesap)
	var cx: int = int(floor(city.focus_px.x / 48.0)) / city.CHUNK
	var cy: int = int(floor(city.focus_px.y / 48.0)) / city.CHUNK
	var cm: float = float(city.CHUNK) * TILE_M
	var v: int = city.view
	_mat.set_shader_parameter("near_rect", Vector4(float(cx - v) * cm, float(cy - v) * cm, float(cx + v + 1) * cm, float(cy + v + 1) * cm))
	_mat.set_shader_parameter("night", w3d.night_k)
	_mat.set_shader_parameter("lit", _lit(Game.hour()))


# Saate göre yanan pencere oranı: akşam yemeği saati dolu, gece yarısından sonra azalır, sabah ezanıyla biraz artar.
func _lit(h: float) -> float:
	if h >= 18.0 and h < 22.5:
		return 0.6
	if h >= 22.5:
		return lerpf(0.6, 0.35, (h - 22.5) / 1.5)
	if h < 1.0:
		return 0.35
	if h < 4.5:
		return lerpf(0.35, 0.1, clampf((h - 1.0) / 1.5, 0.0, 1.0))
	if h < 7.0:
		return lerpf(0.1, 0.3, (h - 4.5) / 2.5)
	return 0.3


func _restart() -> void:
	for b in _blocks:
		(b as Node).queue_free()
	_blocks = []
	_queue = []
	var bw: int = int(ceil(float(city._w) / float(CELL * BLOCK)))
	var bh: int = int(ceil(float(city._h) / float(CELL * BLOCK)))
	# oyuncuya yakın bloklar önce
	var pc: Vector2 = city.focus_px / 48.0 / float(CELL * BLOCK)
	var all: Array = []
	for by in bh:
		for bx in bw:
			all.append(Vector2i(bx, by))
	all.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return (Vector2(a) + Vector2(0.5, 0.5)).distance_squared_to(pc) < (Vector2(b) + Vector2(0.5, 0.5)).distance_squared_to(pc))
	_queue = all


func _is_build(t: int) -> bool:
	return t == city.BUILD or t == city.LOCKED or t == city.STAND


func _build_block(k: Vector2i) -> void:
	var vs: PackedVector3Array = PackedVector3Array()
	var ns: PackedVector3Array = PackedVector3Array()
	var cs: PackedColorArray = PackedColorArray()
	var ix: PackedInt32Array = PackedInt32Array()
	var x0: int = k.x * BLOCK * CELL
	var y0: int = k.y * BLOCK * CELL
	for cyi in BLOCK:
		var ty: int = y0 + cyi * CELL
		if ty >= city._h:
			break
		for cxi in BLOCK:
			var tx: int = x0 + cxi * CELL
			if tx >= city._w:
				break
			_cell(tx, ty, vs, ns, cs, ix)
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
	_blocks.append(mi)


func _cell(tx: int, ty: int, vs: PackedVector3Array, ns: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array) -> void:
	var nw: int = 0
	var nb: int = 0
	var gcount: Dictionary = {}
	var bt: Vector2i = Vector2i(-1, -1)
	for sy in [0, 2, 4]:
		for sx in [0, 2, 4]:
			var t: int = city.t_at(tx + int(sx), ty + int(sy))
			if t == city.WATER:
				nw += 1
			elif _is_build(t):
				nb += 1
				if bt.x < 0:
					bt = Vector2i(tx + int(sx), ty + int(sy))
			else:
				gcount[t] = int(gcount.get(t, 0)) + 1
	if nw >= 6:
		return
	var x0: float = float(tx) * TILE_M
	var z0: float = float(ty) * TILE_M
	var sz: float = float(CELL) * TILE_M
	# zemin: en çok görülen açık alan türü (yoksa sokak)
	var gt: int = city.STREET
	var gb: int = 0
	for t2 in gcount:
		if int(gcount[t2]) > gb:
			gb = int(gcount[t2])
			gt = int(t2)
	var gc: Color = city._ground_color(gt, tx, ty, city._st(tx, ty))
	_quad_up(vs, ns, cs, ix, x0, z0, x0 + sz, z0 + sz, 0.02, gc)
	if nb < 2 or bt.x < 0:
		return
	var st: int = city._st(bt.x, bt.y)
	var pal_i: int = st * 5 + city._g(bt.x, bt.y) % 5
	var roof: Color = city.PAL[pal_i]
	var wall: Color = city.FACADE[pal_i]
	if nb >= 6:
		# dolu hücre: 4 alt kütle (her biri kendi köşe karosunun yüksekliğiyle) → kırık siluet
		for q in [Vector2i(1, 1), Vector2i(4, 1), Vector2i(1, 4), Vector2i(4, 4)]:
			var qt: Vector2i = Vector2i(tx, ty) + q
			if not _is_build(city.t_at(qt.x, qt.y)):
				continue
			var h: float = city.height_at(qt.x, qt.y)
			if h < 1.0:
				continue
			var qx: float = x0 + float(q.x - 1) * TILE_M * 1.0
			var qz: float = z0 + float(q.y - 1) * TILE_M * 1.0
			_box(vs, ns, cs, ix, qx + 0.6, qz + 0.6, qx + sz * 0.5 - 0.6, qz + sz * 0.5 - 0.6, h, roof, wall)
	else:
		var h2: float = city.height_at(bt.x, bt.y)
		if h2 < 1.0:
			return
		var side: float = sz * clampf(sqrt(float(nb) / 9.0), 0.4, 1.0) * 0.9
		var j: float = city._hash(tx, ty) * (sz - side)
		_box(vs, ns, cs, ix, x0 + j, z0 + (sz - side) - j, x0 + j + side, z0 + (sz - side) - j + side, h2, roof, wall)


func _quad(vs: PackedVector3Array, ns: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array,
		a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	# a-b-c-d saat yönünde (n tarafından bakınca); Godot ön yüz saat yönü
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


func _quad_up(vs: PackedVector3Array, ns: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array,
		x0: float, z0: float, x1: float, z1: float, y: float, col: Color) -> void:
	_quad(vs, ns, cs, ix, Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.UP, col)


func _box(vs: PackedVector3Array, ns: PackedVector3Array, cs: PackedColorArray, ix: PackedInt32Array,
		x0: float, z0: float, x1: float, z1: float, h: float, roof: Color, wall: Color) -> void:
	_quad_up(vs, ns, cs, ix, x0, z0, x1, z1, h, roof)
	var wd: Color = wall.darkened(0.08)
	# kuzey (-z), güney (+z), batı (-x), doğu (+x)
	_quad(vs, ns, cs, ix, Vector3(x1, 0.0, z0), Vector3(x0, 0.0, z0), Vector3(x0, h, z0), Vector3(x1, h, z0), Vector3(0, 0, -1), wd)
	_quad(vs, ns, cs, ix, Vector3(x0, 0.0, z1), Vector3(x1, 0.0, z1), Vector3(x1, h, z1), Vector3(x0, h, z1), Vector3(0, 0, 1), wall)
	_quad(vs, ns, cs, ix, Vector3(x0, 0.0, z0), Vector3(x0, 0.0, z1), Vector3(x0, h, z1), Vector3(x0, h, z0), Vector3(-1, 0, 0), wall.darkened(0.15))
	_quad(vs, ns, cs, ix, Vector3(x1, 0.0, z1), Vector3(x1, 0.0, z0), Vector3(x1, h, z0), Vector3(x1, h, z1), Vector3(1, 0, 0), wall.darkened(0.04))
