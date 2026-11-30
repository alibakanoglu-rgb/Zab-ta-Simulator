extends Node
# Minimap rota çizgisi: görev hedefine giden yürünebilir yol (karo ızgarasında A*, Godot AStarGrid2D).
# Tüm harita (1408x768 karo) yerine oyuncu ile hedefi kapsayan en fazla 256x256 karoluk bir pencere kurulur;
# pencere yalnızca oyuncu ya da hedef kenarına yaklaşınca yeniden kurulur, yol her 1 sn yeniden hesaplanır.
# Hedef pencereye sığmayacak kadar uzaksa yol, hedef yönündeki bir ara noktaya kadar çizilir.
# Kapatmak için: ENABLED = false (minimap eskisi gibi yalnızca hedef noktasını gösterir).

const ENABLED: bool = true
const WIN: int = 256                 # pencere kenarı (karo)
const MARGIN: int = 12
const ROAD: int = 5
const RAIL: int = 6

var points: PackedVector2Array = PackedVector2Array()   # dünya pikseli; boşsa çizilmez
var _astar: AStarGrid2D = AStarGrid2D.new()
var _win: Rect2i = Rect2i()
var _data: PackedByteArray = PackedByteArray()
var _stride: int = 3
var _img_w: int = 0
var _img_h: int = 0
var _img: Image = null
var _t: float = 0.0
var _last_target: Vector2 = Vector2(-1.0, -1.0)


func _walk_at(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= _img_w or y >= _img_h:
		return false
	return Game.WALKABLE.has(int(_data[(y * _img_w + x) * _stride]))


func _type_at(x: int, y: int) -> int:
	return int(_data[(y * _img_w + x) * _stride])


func _load_land() -> bool:
	if Game.land == null:
		return false
	if _img == Game.land and not _data.is_empty():
		return true
	_img = Game.land
	match _img.get_format():
		Image.FORMAT_RGB8:
			_stride = 3
		Image.FORMAT_RGBA8:
			_stride = 4
		Image.FORMAT_L8, Image.FORMAT_R8:
			_stride = 1
		_:
			var cp: Image = _img.duplicate() as Image
			cp.convert(Image.FORMAT_RGB8)
			_img = cp
			_stride = 3
	_data = _img.get_data()
	_img_w = _img.get_width()
	_img_h = _img.get_height()
	_img = Game.land
	_win = Rect2i()
	return true


# En yakın yürünebilir karo (r karo içinde), yoksa kendisi.
func _snap(c: Vector2i, r: int) -> Vector2i:
	if _walk_at(c.x, c.y):
		return c
	for d in range(1, r + 1):
		for dy in range(-d, d + 1):
			for dx in range(-d, d + 1):
				if absi(dx) != d and absi(dy) != d:
					continue
				if _walk_at(c.x + dx, c.y + dy):
					return Vector2i(c.x + dx, c.y + dy)
	return c


func _build_window(a: Vector2i, b: Vector2i) -> void:
	var mid: Vector2i = (a + b) / 2
	var x0: int = clampi(mid.x - WIN / 2, 0, maxi(0, _img_w - WIN))
	var y0: int = clampi(mid.y - WIN / 2, 0, maxi(0, _img_h - WIN))
	_win = Rect2i(x0, y0, mini(WIN, _img_w), mini(WIN, _img_h))
	_astar = AStarGrid2D.new()
	_astar.region = _win
	_astar.cell_size = Vector2(1, 1)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.update()
	var walk: PackedByteArray = PackedByteArray()
	walk.resize(256)
	for wt in Game.WALKABLE:
		walk[int(wt)] = 1
	for y in range(_win.position.y, _win.end.y):
		var row: int = y * _img_w
		for x in range(_win.position.x, _win.end.x):
			var t: int = int(_data[(row + x) * _stride])
			if walk[t] == 0:
				_astar.set_point_solid(Vector2i(x, y), true)
			elif t == ROAD:
				_astar.set_point_weight_scale(Vector2i(x, y), 1.6)   # yaya kaldırımı sever
			elif t == RAIL:
				_astar.set_point_weight_scale(Vector2i(x, y), 3.0)


func _inner(c: Vector2i) -> bool:
	# harita kenarına dayanan pencere kenarında pay aranmaz (yoksa her saniye yeniden kurulurdu)
	var lx: int = _win.position.x + (MARGIN if _win.position.x > 0 else 0)
	var ly: int = _win.position.y + (MARGIN if _win.position.y > 0 else 0)
	var hx: int = _win.end.x - (MARGIN if _win.end.x < _img_w else 0)
	var hy: int = _win.end.y - (MARGIN if _win.end.y < _img_h else 0)
	return c.x >= lx and c.y >= ly and c.x < hx and c.y < hy


func update_route(player_px: Vector2, target, delta: float) -> void:
	if not ENABLED:
		return
	if target == null:
		points = PackedVector2Array()
		_last_target = Vector2(-1.0, -1.0)
		return
	var tgt: Vector2 = target
	_t -= delta
	if _t > 0.0 and tgt == _last_target:
		return
	_t = 1.0
	_last_target = tgt
	if not _load_land():
		return
	var ws: float = Game.WORLD_SCALE
	var a: Vector2i = Vector2i(int(floor(player_px.x / ws)), int(floor(player_px.y / ws)))
	var b: Vector2i = Vector2i(int(floor(tgt.x / ws)), int(floor(tgt.y / ws)))
	# hedef çok uzaksa hedef yönünde ara nokta
	var reach: int = WIN / 2 - MARGIN - 4
	var dv: Vector2 = Vector2(b - a)
	if absi(b.x - a.x) > WIN - 2 * MARGIN - 8 or absi(b.y - a.y) > WIN - 2 * MARGIN - 8:
		var step: Vector2 = dv / maxf(absf(dv.x), absf(dv.y)) * float(reach)
		b = a + Vector2i(int(step.x), int(step.y))
	a = _snap(a, 3)
	b = _snap(b, 6)
	if _win.size == Vector2i.ZERO or not _inner(a) or not _inner(b):
		_build_window(a, b)
	if not _win.has_point(a) or not _win.has_point(b) or _astar.is_point_solid(a) or _astar.is_point_solid(b):
		points = PackedVector2Array()
		return
	var path: Array[Vector2i] = _astar.get_id_path(a, b)
	var out: PackedVector2Array = PackedVector2Array()
	out.append(player_px)
	for i in path.size():
		var c: Vector2i = path[i]
		out.append((Vector2(c) + Vector2(0.5, 0.5)) * ws)
	points = out if path.size() > 1 else PackedVector2Array()
