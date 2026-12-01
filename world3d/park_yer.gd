extends RefCounted
# v116 Ö4c: Park etmiş araçlar trafik şeridine taşmasın.
# Sokak mobilyasındaki gündüz park arabaları (world3d/street_furniture3d.gd "arac") bina cephesinden 1.5–5.8 m
# içeriye kadar uzanıyor; dar caddede bu, trafik araçlarının geçtiği şeridin (eksenden 14 px ± 7.6 px gövde) üstü
# demek: hareketli araba park arabanın içinden geçiyordu. Burada cadde/köprü eksenlerinden ızgara kurulur ve park
# alanının (dikdörtgen, metre) şeride en yakın noktası CLEAR_PX'ten yakınsa park iptal edilir (dik park → paralel →
# motosiklet). world/gece_trafik.gd de park ettiği aracın gerçek gövdesini bununla ve karo türüyle denetler.
# KAPATMA: ENABLED = false → eski davranış (her şerit parkı serbest).

const ENABLED: bool = true
const CLEAR_PX: float = 27.0        # eksenden: şerit 14 px + yarım gövde 7.6 px + 5 px pay (≈3.4 m)
const CELL: float = 96.0

static var _key: String = ""
static var _grid: Dictionary = {}   # Vector2i → [[a, b], ...] (px)


static func _build() -> void:
	_grid = {}
	for r in Game.routes:
		var k: String = String(r["k"])
		if k != "yol" and k != "kopru":
			continue
		var prev: Vector2 = Vector2.INF
		for q in r["pts"]:
			var p: Vector2 = Vector2(float(q[0]), float(q[1])) * Game.WORLD_SCALE
			if prev != Vector2.INF:
				var x0: int = int(floor((minf(prev.x, p.x) - CLEAR_PX) / CELL))
				var x1: int = int(floor((maxf(prev.x, p.x) + CLEAR_PX) / CELL))
				var y0: int = int(floor((minf(prev.y, p.y) - CLEAR_PX) / CELL))
				var y1: int = int(floor((maxf(prev.y, p.y) + CLEAR_PX) / CELL))
				for gx in range(x0, x1 + 1):
					for gy in range(y0, y1 + 1):
						var gk: Vector2i = Vector2i(gx, gy)
						if not _grid.has(gk):
							_grid[gk] = []
						(_grid[gk] as Array).append([prev, p])
			prev = p


# Nokta (px) bir cadde ekseninden CLEAR_PX'ten uzak mı?
static func point_clear(p: Vector2) -> bool:
	if not ENABLED:
		return true
	var key: String = "%s|%d" % [Game.region, Game.routes.size()]
	if key != _key:
		_key = key
		_build()
	var gk: Vector2i = Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL)))
	if not _grid.has(gk):
		return true
	for sg in _grid[gk]:
		var a: Vector2 = sg[0]
		var b: Vector2 = sg[1]
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < CLEAR_PX:
			return false
	return true


# Metre cinsinden eksen hizalı dikdörtgen (x0, z0)–(x1, z1): köşeler, kenar ortaları ve merkez şeritten uzak mı?
static func rect_clear_m(a: Vector2, b: Vector2) -> bool:
	if not ENABLED:
		return true
	var lo: Vector2 = Vector2(minf(a.x, b.x), minf(a.y, b.y)) * 8.0
	var hi: Vector2 = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) * 8.0
	for fx in [0.0, 0.5, 1.0]:
		for fy in [0.0, 0.5, 1.0]:
			if not point_clear(Vector2(lerpf(lo.x, hi.x, float(fx)), lerpf(lo.y, hi.y, float(fy)))):
				return false
	return true
