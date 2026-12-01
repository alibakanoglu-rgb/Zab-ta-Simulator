extends RefCounted
# v108 Ö2c: iki nokta arasında taksi rotası — ağırlıklı A*, kare kare (Arama.step bütçeyle çağrılır).
#   Maliyet: cadde/köprü 1, ray geçişi 1,6, sokak 2,5, meydan/rıhtım 3,5 (şoför caddeyi sever, sıkışınca ara
#   sokağa dalar). Karo merkezleri Ramer-Douglas-Peucker ile sadeleşir (merdiven zikzakı düzleşir), köşeler
#   3,5 m pahlanır, sağ şerit. Yol yoksa (karşı yaka, kapalı ada) bütçe bitince başarısız → eski yolculuk ekranı.
# KAPATMA: world/taksi_surus.gd ENABLED = false (bu dosya yalnız oradan kullanılır).

const TRota = preload("res://world/taksi_rota.gd")
const T: float = 48.0
const ROAD: int = 5
const DX: Array = [1, -1, 0, 0]
const DY: Array = [0, 0, 1, -1]
const COST: Dictionary = {5: 1.0, 7: 1.0, 6: 1.6, 1: 2.5, 2: 3.5, 8: 3.5}
const HW: float = 1.25                     # ağırlıklı A* (biraz açgözlü, çok daha az karo açar)
const MAX_OPEN: int = 160000
var a: Vector2
var w: int = 0
var h: int = 0
var data: PackedByteArray
var stride: int = 0
var t0: int = -1
var t1: int = -1
var g: Dictionary = {}
var par: Dictionary = {}
var hk: PackedFloat32Array = PackedFloat32Array()     # yığın: f değeri
var hv: PackedInt32Array = PackedInt32Array()         # yığın: karo indeksi
var opened: int = 0
var status: int = 0                                   # 0 sürüyor, 1 bulundu, -1 yok


func _init(from: Vector2, to: Vector2) -> void:
	a = from
	var img: Image = Game.land
	if img == null:
		status = -1
		return
	w = img.get_width()
	h = img.get_height()
	if img.get_format() == Image.FORMAT_RGBA8:
		stride = 4
	elif img.get_format() == Image.FORMAT_RGB8:
		stride = 3
	elif img.get_format() == Image.FORMAT_L8 or img.get_format() == Image.FORMAT_R8:
		stride = 1
	if stride > 0:
		data = img.get_data()
	t0 = _near(from, 3)
	t1 = _near(to, 10)
	if t0 < 0 or t1 < 0 or t0 == t1:
		status = -1
		return
	g[t0] = 0.0
	par[t0] = t0
	_push(_hh(t0), t0)

func _type(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= w or y >= h:
		return -1
	if stride > 0:
		return int(data[(y * w + x) * stride])
	return Game.land.get_pixel(x, y).r8

func _near(p: Vector2, r: int) -> int:
	var tx: int = int(floor(p.x / T))
	var ty: int = int(floor(p.y / T))
	var best: int = -1
	var bd: float = 1e18
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var x: int = tx + dx
			var y: int = ty + dy
			var ty2: int = _type(x, y)
			if not COST.has(ty2):
				continue
			var d: float = Vector2((float(x) + 0.5) * T, (float(y) + 0.5) * T).distance_squared_to(p)
			if ty2 != ROAD and ty2 != 7:
				d += 9.0 * T * T                   # caddeyi sokağa yeğle (3 karo içindeyse)
			if d < bd:
				bd = d
				best = y * w + x
	return best

func _hh(i: int) -> float:
	return (absf(float(i % w - t1 % w)) + absf(float(i / w - t1 / w))) * HW

func _push(f: float, v: int) -> void:
	hk.append(f)
	hv.append(v)
	var i: int = hk.size() - 1
	while i > 0:
		var pi2: int = (i - 1) >> 1
		if hk[pi2] <= hk[i]:
			break
		var tf: float = hk[pi2]
		hk[pi2] = hk[i]
		hk[i] = tf
		var tv: int = hv[pi2]
		hv[pi2] = hv[i]
		hv[i] = tv
		i = pi2

func _pop() -> int:
	var top: int = hv[0]
	var last: int = hk.size() - 1
	hk[0] = hk[last]
	hv[0] = hv[last]
	hk.resize(last)
	hv.resize(last)
	var i: int = 0
	while true:
		var l: int = i * 2 + 1
		if l >= last:
			break
		var c: int = l
		if l + 1 < last and hk[l + 1] < hk[l]:
			c = l + 1
		if hk[i] <= hk[c]:
			break
		var tf: float = hk[c]
		hk[c] = hk[i]
		hk[i] = tf
		var tv: int = hv[c]
		hv[c] = hv[i]
		hv[i] = tv
		i = c
	return top

# En fazla budget_us mikrosaniye çalış; dönüş status.
func step(budget_us: int) -> int:
	var n: int = 0
	var t_end: int = Time.get_ticks_usec() + budget_us
	while status == 0:
		if n % 64 == 63 and Time.get_ticks_usec() > t_end:
			break
		if hk.is_empty() or opened > MAX_OPEN:
			status = -1
			break
		var cur: int = _pop()
		if cur == t1:
			status = 1
			break
		n += 1
		opened += 1
		var gc: float = float(g[cur])
		var cx: int = cur % w
		var cy: int = cur / w
		for k in 4:
			var nx: int = cx + int(DX[k])
			var ny: int = cy + int(DY[k])
			var tt: int = _type(nx, ny)
			if not COST.has(tt):
				continue
			var ni: int = ny * w + nx
			var ng: float = gc + float(COST[tt])
			if g.has(ni) and float(g[ni]) <= ng:
				continue
			g[ni] = ng
			par[ni] = cur
			_push(ng + _hh(ni), ni)
	return status

func result() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if status != 1:
		return out
	var chain: Array = []
	var k: int = t1
	while k != t0:
		chain.append(k)
		k = int(par[k])
	chain.append(t0)
	chain.reverse()
	var pts: Array = []
	for c in chain:
		pts.append(Vector2((float(int(c) % w) + 0.5) * T, (float(int(c) / w) + 0.5) * T))
	if pts.size() < 2:
		return out
	pts = TRota._simplify(pts, 20.0)
	var p0: Vector2 = pts[0]
	var p1: Vector2 = pts[1]
	var sl: float = p0.distance_to(p1)
	if sl > 0.1:
		var u: float = clampf((a - p0).dot(p1 - p0) / (sl * sl), 0.0, 0.8)
		pts[0] = p0.lerp(p1, u)
	return TRota._shape(pts, 28.0)
