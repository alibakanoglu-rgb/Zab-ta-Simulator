extends RefCounted
# v86 U5c: BiTaksim'le çağrılan taksi yol ağı üzerinden köşe dönerek gelir.
#   Durma noktasının karosundan yol karolarında (Game.tile_type == ROAD) genişlik öncelikli arama; 7-14 karo
#   (≈40-85 m) uzaktaki en uzak yol karosu başlangıç olur. Karo merkezlerinden geçen yol düz çizgilere
#   indirgenir, köşeler 2 m pahlanır, şeridin sağına 1,2 m kaydırılır (son nokta hariç).
#   Uygun yol bulunamazsa boş döner → taksi eskisi gibi tek eksende düz gelir.
# KAPATMA: ENABLED = false → v85'teki düz geliş.

const ENABLED: bool = true
const T: float = 48.0                 # karo (px)
const ROAD: int = 5
const MIN_D: int = 7
const MAX_D: int = 14
const CUT: float = 16.0               # köşe pahı (px, 2 m)
const RIGHT: float = 9.6              # sağ şerit kayması (px, 1.2 m)


static func _road(t: Vector2i) -> bool:
	return Game.tile_type((Vector2(t) + Vector2(0.5, 0.5)) * T) == ROAD


static func _c(t: Vector2i) -> Vector2:
	return (Vector2(t) + Vector2(0.5, 0.5)) * T


# b: durma noktası (px). Dönüş: başlangıçtan b'ye nokta dizisi (px) ya da boş.
static func route(b: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if not ENABLED:
		return out
	var t0: Vector2i = Vector2i(int(floor(b.x / T)), int(floor(b.y / T)))
	if not _road(t0):
		return out
	var par: Dictionary = {t0: t0}
	var depth: Dictionary = {t0: 0}
	var q: Array = [t0]
	var qi: int = 0
	var far: Vector2i = t0
	var far_d: int = 0
	var nb: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while qi < q.size():
		var cur: Vector2i = q[qi]
		qi += 1
		var dc: int = int(depth[cur])
		if dc > far_d:
			far_d = dc
			far = cur
		if dc >= MAX_D:
			continue
		for o in nb:
			var n: Vector2i = cur + (o as Vector2i)
			if par.has(n) or not _road(n):
				continue
			par[n] = cur
			depth[n] = dc + 1
			q.append(n)
		if q.size() > 900:
			break
	if far_d < MIN_D:
		return out
	# uzak karodan durma noktasına zincir
	var chain: Array = []
	var k: Vector2i = far
	while k != t0:
		chain.append(k)
		k = par[k]
	chain.append(t0)
	# düz çizgilere indirge: yön değişen karolar köşe olur
	var pts: Array = [_c(chain[0])]
	for i in range(1, chain.size() - 1):
		var a: Vector2i = chain[i - 1]
		var m: Vector2i = chain[i]
		var c: Vector2i = chain[i + 1]
		if (m - a) != (c - m):
			pts.append(_c(m))
	pts.append(b)
	return _shape(pts, CUT)


# Köşe pahı + sağ şerit (son nokta hariç). pts: px noktaları.
static func _shape(pts: Array, cut: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var res: Array = []
	for i2 in pts.size():
		var p: Vector2 = pts[i2]
		if i2 == 0 or i2 == pts.size() - 1:
			res.append(p)
			continue
		var pa: Vector2 = pts[i2 - 1]
		var pc: Vector2 = pts[i2 + 1]
		var din: Vector2 = (p - pa).normalized()
		var dout: Vector2 = (pc - p).normalized()
		var cut_a: float = minf(cut, p.distance_to(pa) * 0.4)
		var cut_b: float = minf(cut, p.distance_to(pc) * 0.4)
		res.append(p - din * cut_a)
		res.append(p + dout * cut_b)
	for i3 in range(res.size() - 1):
		var d: Vector2 = (Vector2(res[i3 + 1]) - Vector2(res[i3])).normalized()
		var rn: Vector2 = Vector2(-d.y, d.x) * -1.0          # trafikle aynı şerit tarafı (vehicles.pose_of)
		out.append(Vector2(res[i3]) + rn * RIGHT)
	out.append(res[res.size() - 1])
	return out


# Ramer-Douglas-Peucker (yığınla): tol px'ten az sapan ara noktalar düşer.
static func _simplify(pts: Array, tol: float) -> Array:
	if pts.size() < 3:
		return pts
	var keep: Array = []
	keep.resize(pts.size())
	keep.fill(false)
	keep[0] = true
	keep[pts.size() - 1] = true
	var stack: Array = [Vector2i(0, pts.size() - 1)]
	while not stack.is_empty():
		var seg: Vector2i = stack.pop_back()
		var a: Vector2 = pts[seg.x]
		var b: Vector2 = pts[seg.y]
		var best: int = -1
		var bd: float = tol
		for i in range(seg.x + 1, seg.y):
			var pq: Vector2 = pts[i]
			var cp: Vector2 = Geometry2D.get_closest_point_to_segment(pq, a, b)
			var d: float = cp.distance_to(pq)
			if d > bd:
				bd = d
				best = i
		if best >= 0:
			keep[best] = true
			stack.append(Vector2i(seg.x, best))
			stack.append(Vector2i(best, seg.y))
	var res: Array = []
	for j in pts.size():
		if bool(keep[j]):
			res.append(pts[j])
	return res


# Yol üzerinde px uzaklığındaki nokta ve yön.
static func sample(r: PackedVector2Array, dist: float) -> Array:
	var left: float = dist
	for i in range(r.size() - 1):
		var a: Vector2 = r[i]
		var b: Vector2 = r[i + 1]
		var sl: float = a.distance_to(b)
		if left <= sl or i == r.size() - 2:
			var t: float = 0.0 if sl <= 0.0 else clampf(left / sl, 0.0, 1.0)
			return [a.lerp(b, t), (b - a).normalized()]
		left -= sl
	return [r[r.size() - 1], Vector2.RIGHT]


static func length(r: PackedVector2Array) -> float:
	var l: float = 0.0
	for i in range(r.size() - 1):
		l += r[i].distance_to(r[i + 1])
	return l
