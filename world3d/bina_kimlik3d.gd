extends RefCounted
# v479 Binalar bütün (gerçek ölçekli harita; bina.png olan bölge): her OSM binası tek kimlik alır.
#  tiles.png G kanalı binanın 8 bitlik parsel özetidir (tools/harita/uret.py): aynı G'li bitişik bina karoları tek bina.
#  İzi olmayan kenar karoları (G = 1) yanındaki izli binaya katılır.
#  - kok(): binanın en küçük karo indeksi. Tip, renk, kat, taban, çatı ve balkon seçimi bundan okunur
#    (buildings3d, parcels3d.anchor, kaide3d.base). Eskiden her 6 m karo ayrı tip/renk/kat alıyordu ("piksel" görünüm).
#  - kapi(): sokağa bakan karoların ortasındaki tek giriş (eskiden her karoda kapı).
#  - kirma(): bina boyunca tek kırma çatı; köşe yüksekliği bina sınırına (Chebyshev) uzaklıktan, saçaklı.
#    Eskiden her karoya ayrı piramit çatı oturuyordu.
# Kapatma: ENABLED = false → v478 (karo başına tip/kat/çatı, parcels3d ikili/üçlü parselleri).

const ENABLED: bool = true
const CATI_KATI: bool = true      # v483: düz çatılı apartmanların ~%45'inde geri çekilmiş çatı katı (false → v482)
const BUILD_T: int = 3            # city3d.BUILD
const KIRINTI_G: int = 1          # uret.py: izi olmayan bina karosu
const MAX_KARO: int = 6000        # tek binada en fazla karo (güvenlik sınırı; en büyük bina ~1300)
const EGIM: float = 0.42          # kırma çatı eğimi (≈ 23°)
const TEPE_M: float = 4.2         # mahya en fazla bu kadar yükselir; geniş binada çatının üstü düzleşir
const TILE: float = 6.0
const GERI: float = 1.8           # v483 çatı katı: bina sınırından içeri çekilme (m)
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]

var city                          # city3d.gd
var on: bool = false
var _w: int = 0
var _h: int = 0
var _kok: PackedInt32Array = PackedInt32Array()   # karo → kök indeksi (-1 hesaplanmadı, -2 dolduruluyor)
var _bilgi: Dictionary = {}       # kök → {"k": karolar, "kapi": kapı karosu, "d": köşe uzaklıkları, ...}


func reset(c, w: int, h: int, acik: bool) -> void:
	city = c
	_w = w
	_h = h
	on = ENABLED and acik and w > 0 and h > 0
	_bilgi.clear()
	if on:
		_kok.resize(w * h)
		_kok.fill(-1)
	else:
		_kok = PackedInt32Array()


func _bina(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < _w and y < _h and city.t_at(x, y) == BUILD_T


# İzi olmayan karonun sahibi: batı, doğu, kuzey, güney sırasıyla ilk izli bina komşusu (-1 yok).
func _sahip(x: int, y: int) -> int:
	for nv in NB:
		var v: Vector2i = nv
		var nx: int = x + v.x
		var ny: int = y + v.y
		if _bina(nx, ny) and city._g(nx, ny) != KIRINTI_G:
			return ny * _w + nx
	return -1


func kok(x: int, y: int) -> int:
	var i: int = y * _w + x
	if _kok[i] < 0:
		_doldur(x, y)
	return _kok[i]


# Bina karosu değilse ya da kapalıysa karonun kendisi.
func kok_v(x: int, y: int) -> Vector2i:
	if not on or not _bina(x, y):
		return Vector2i(x, y)
	var r: int = kok(x, y)
	return Vector2i(r % _w, r / _w)


func _doldur(x: int, y: int) -> void:
	var i0: int = y * _w + x
	var g: int = city._g(x, y)
	if g == KIRINTI_G:
		var s0: int = _sahip(x, y)
		if s0 >= 0:
			kok(s0 % _w, s0 / _w)                # sahibin binası bu karoyu da katar
			if _kok[i0] >= 0:
				return
	var liste: PackedInt32Array = PackedInt32Array()
	liste.append(i0)
	_kok[i0] = -2
	var j: int = 0
	while j < liste.size():
		var c: int = liste[j]
		j += 1
		var cx: int = c % _w
		var cy: int = c / _w
		for nv in NB:
			var v: Vector2i = nv
			var nx: int = cx + v.x
			var ny: int = cy + v.y
			if not _bina(nx, ny):
				continue
			var ni: int = ny * _w + nx
			if _kok[ni] != -1 or city._g(nx, ny) != g:
				continue
			if g == KIRINTI_G and _sahip(nx, ny) >= 0:
				continue                          # izli bir binanın kırıntısı
			if liste.size() >= MAX_KARO:
				continue
			_kok[ni] = -2
			liste.append(ni)
	if g != KIRINTI_G:
		var n0: int = liste.size()
		for q in n0:
			var c2: int = liste[q]
			var cx2: int = c2 % _w
			var cy2: int = c2 / _w
			for nv2 in NB:
				var v2: Vector2i = nv2
				var sx: int = cx2 + v2.x
				var sy: int = cy2 + v2.y
				if not _bina(sx, sy) or city._g(sx, sy) != KIRINTI_G:
					continue
				var si: int = sy * _w + sx
				if _kok[si] == -1 and _sahip(sx, sy) == c2:
					_kok[si] = -2
					liste.append(si)
	var r: int = liste[0]
	for q2 in liste.size():
		r = mini(r, liste[q2])
	for q3 in liste.size():
		_kok[liste[q3]] = r
	_bilgi[r] = {"k": liste}


func _bilgi_al(x: int, y: int) -> Dictionary:
	return _bilgi[kok(x, y)]


func boyut(x: int, y: int) -> int:
	return (_bilgi_al(x, y)["k"] as PackedInt32Array).size()


# Binanın bütün karoları (kaide3d ortak taban için).
func karolar(x: int, y: int) -> Array:
	var out: Array = []
	if not on or not _bina(x, y):
		out.append(Vector2i(x, y))
		return out
	var k: PackedInt32Array = _bilgi_al(x, y)["k"]
	for i in k.size():
		out.append(Vector2i(k[i] % _w, k[i] / _w))
	return out


# Binanın tek giriş kapısı bu karoda mı: sokağa bakan karoların ağırlık merkezine en yakını.
func kapi(x: int, y: int) -> bool:
	var b: Dictionary = _bilgi_al(x, y)
	if not b.has("kapi"):
		var k: PackedInt32Array = b["k"]
		var cep: PackedInt32Array = PackedInt32Array()
		var mx: float = 0.0
		var my: float = 0.0
		for i in k.size():
			var tx: int = k[i] % _w
			var ty: int = k[i] / _w
			for nv in NB:
				var v: Vector2i = nv
				if not city._is_build(city.t_at(tx + v.x, ty + v.y)):
					cep.append(k[i])
					mx += float(tx)
					my += float(ty)
					break
		var sec: int = -1
		if cep.size() > 0:
			mx /= float(cep.size())
			my /= float(cep.size())
			var en: float = 1.0e9
			for i2 in cep.size():
				var dx: float = float(cep[i2] % _w) - mx
				var dy: float = float(cep[i2] / _w) - my
				var dd: float = dx * dx + dy * dy
				if dd < en - 0.001:
					en = dd
					sec = cep[i2]
		b["kapi"] = sec
	return int(b["kapi"]) == y * _w + x


# Köşe uzaklıkları (karo birimi, Chebyshev): bina sınırına değen köşe 0, içeri doğru artar.
func _uzaklik(b: Dictionary) -> void:
	var k: PackedInt32Array = b["k"]
	var x0: int = _w
	var y0: int = _h
	var x1: int = -1
	var y1: int = -1
	for i in k.size():
		var tx: int = k[i] % _w
		var ty: int = k[i] / _w
		x0 = mini(x0, tx)
		y0 = mini(y0, ty)
		x1 = maxi(x1, tx)
		y1 = maxi(y1, ty)
	var tw: int = x1 - x0 + 1
	var th: int = y1 - y0 + 1
	var ic: PackedByteArray = PackedByteArray()
	ic.resize(tw * th)
	ic.fill(0)
	for i2 in k.size():
		ic[(k[i2] / _w - y0) * tw + (k[i2] % _w - x0)] = 1
	var cw: int = tw + 1
	var ch: int = th + 1
	var d: PackedInt32Array = PackedInt32Array()
	d.resize(cw * ch)
	d.fill(1 << 20)
	var kuyruk: PackedInt32Array = PackedInt32Array()
	for j in ch:
		for i3 in cw:
			var icte: bool = i3 > 0 and j > 0 and i3 < cw - 1 and j < ch - 1 \
				and ic[(j - 1) * tw + i3 - 1] == 1 and ic[(j - 1) * tw + i3] == 1 \
				and ic[j * tw + i3 - 1] == 1 and ic[j * tw + i3] == 1
			if not icte:
				d[j * cw + i3] = 0
				kuyruk.append(j * cw + i3)
	var q: int = 0
	while q < kuyruk.size():
		var c: int = kuyruk[q]
		q += 1
		var ci: int = c % cw
		var cj: int = c / cw
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				var ni: int = ci + ox
				var nj: int = cj + oy
				if ni < 0 or nj < 0 or ni >= cw or nj >= ch:
					continue
				var n: int = nj * cw + ni
				if d[n] > d[c] + 1:
					d[n] = d[c] + 1
					kuyruk.append(n)
	b["x0"] = x0
	b["y0"] = y0
	b["cw"] = cw
	b["d"] = d


func _yuk(u: float) -> float:
	return minf(u * TILE * EGIM, TEPE_M)


# Karonun dört köşesinin ve merkezinin çatı yükselmesi (m): [kb, kd, gd, gb, merkez].
func _kose(x: int, y: int) -> PackedFloat32Array:
	var b: Dictionary = _bilgi_al(x, y)
	if not b.has("d"):
		_uzaklik(b)
	var d: PackedInt32Array = b["d"]
	var cw: int = b["cw"]
	var lx: int = x - int(b["x0"])
	var ly: int = y - int(b["y0"])
	var da: int = d[ly * cw + lx]
	var db: int = d[ly * cw + lx + 1]
	var dc: int = d[(ly + 1) * cw + lx + 1]
	var dd: int = d[(ly + 1) * cw + lx]
	var dm: float = float(mini(mini(da, db), mini(dc, dd))) + 0.5
	return PackedFloat32Array([_yuk(float(da)), _yuk(float(db)), _yuk(float(dc)), _yuk(float(dd)), _yuk(dm)])


func _ucgen(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n: Vector3 = (b - a).cross(c - a)
	if n.length_squared() < 1.0e-8:
		return
	n = n.normalized()
	if n.y < 0.0:
		n = -n
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


func _dortgen(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	st.set_color(col)
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


func _ayni(x: int, y: int, r: int) -> bool:
	return _bina(x, y) and kok(x, y) == r


# Kırma çatının bu karoya düşen parçası (h = saçak kotu) + bina sınırındaki kenarlarda saçak (üst yüz, alt yüz, alın tahtası).
func kirma(st: SurfaceTool, x: int, y: int, h: float, col: Color, sacak: float, alt: Color, alin: Color) -> void:
	var c: PackedFloat32Array = _kose(x, y)
	var x0: float = float(x) * TILE
	var z0: float = float(y) * TILE
	var pa: Vector3 = Vector3(x0, h + c[0], z0)
	var pb: Vector3 = Vector3(x0 + TILE, h + c[1], z0)
	var pc: Vector3 = Vector3(x0 + TILE, h + c[2], z0 + TILE)
	var pd: Vector3 = Vector3(x0, h + c[3], z0 + TILE)
	var pm: Vector3 = Vector3(x0 + TILE * 0.5, h + c[4], z0 + TILE * 0.5)
	var koyu: Color = Color(col.r * 0.9, col.g * 0.9, col.b * 0.9, col.a)
	_ucgen(st, pa, pb, pm, col)
	_ucgen(st, pb, pc, pm, koyu)
	_ucgen(st, pc, pd, pm, koyu)
	_ucgen(st, pd, pa, pm, col)
	if sacak <= 0.0:
		return
	var r: int = kok(x, y)
	var dis: Array = [false, false, false, false]
	for s in 4:
		var v: Vector2i = NB[s]
		dis[s] = not _ayni(x + v.x, y + v.y, r)
	var dy: Vector3 = Vector3(0.0, -sacak * EGIM, 0.0)
	var ka: Vector3 = Vector3(0.0, -0.08, 0.0)
	var ab: Vector3 = Vector3(0.0, -0.16, 0.0)
	var kenar: Array = [[pa, pd], [pb, pc], [pa, pb], [pd, pc]]   # batı, doğu, kuzey, güney
	for s2 in 4:
		if not bool(dis[s2]):
			continue
		var e: Array = kenar[s2]
		var p: Vector3 = e[0]
		var qv: Vector3 = e[1]
		var o: Vector3 = Vector3(float(NB[s2].x), 0.0, float(NB[s2].y)) * sacak
		_ucgen(st, p, qv, qv + o + dy, col)
		_ucgen(st, p, qv + o + dy, p + o + dy, col)
		_dortgen(st, p + ka, qv + ka, qv + o + dy + ka, p + o + dy + ka, Vector3.DOWN, alt)
		_dortgen(st, p + o + dy, qv + o + dy, qv + o + dy + ab, p + o + dy + ab, Vector3(float(NB[s2].x), 0.0, float(NB[s2].y)), alin)
	# dış köşelerde saçak köşe parçası (iki kenar da dışa bakıyorsa)
	var koseler: Array = [[0, 2, pa], [1, 2, pb], [1, 3, pc], [0, 3, pd]]
	for kk in koseler:
		var ke: Array = kk
		var s3: int = ke[0]
		var s4: int = ke[1]
		if not bool(dis[s3]) or not bool(dis[s4]):
			continue
		var p0: Vector3 = ke[2]
		var o1: Vector3 = Vector3(float(NB[s3].x), 0.0, 0.0) * sacak
		var o2: Vector3 = Vector3(0.0, 0.0, float(NB[s4].y)) * sacak
		_ucgen(st, p0, p0 + o1 + dy, p0 + o1 + o2 + dy, col)
		_ucgen(st, p0, p0 + o1 + o2 + dy, p0 + o2 + dy, col)
		_dortgen(st, p0 + ka, p0 + o1 + dy + ka, p0 + o1 + o2 + dy + ka, p0 + o2 + dy + ka, Vector3.DOWN, alt)
		_dortgen(st, p0 + o1 + dy, p0 + o1 + o2 + dy, p0 + o1 + o2 + dy + ab, p0 + o1 + dy + ab, Vector3(float(NB[s3].x), 0.0, 0.0), alin)
		_dortgen(st, p0 + o2 + dy, p0 + o1 + o2 + dy, p0 + o1 + o2 + dy + ab, p0 + o2 + dy + ab, Vector3(0.0, 0.0, float(NB[s4].y)), alin)


# Çatının (px, pz) noktasındaki kotu (baca, anten gibi çatıya oturan şeyler için). h = saçak kotu.
func cati_y(x: int, y: int, px: float, pz: float, h: float) -> float:
	var c: PackedFloat32Array = _kose(x, y)
	var u: float = clampf(px / TILE - float(x), 0.0, 1.0)
	var v: float = clampf(pz / TILE - float(y), 0.0, 1.0)
	var du: float = u - 0.5
	var dv: float = v - 0.5
	var a: Vector2
	var b: Vector2
	var ha: float
	var hb: float
	if dv <= -absf(du):
		a = Vector2(0, 0)
		b = Vector2(1, 0)
		ha = c[0]
		hb = c[1]
	elif du >= absf(dv):
		a = Vector2(1, 0)
		b = Vector2(1, 1)
		ha = c[1]
		hb = c[2]
	elif dv >= absf(du):
		a = Vector2(1, 1)
		b = Vector2(0, 1)
		ha = c[2]
		hb = c[3]
	else:
		a = Vector2(0, 1)
		b = Vector2(0, 0)
		ha = c[3]
		hb = c[0]
	var m: Vector2 = Vector2(0.5, 0.5)
	var p: Vector2 = Vector2(u, v)
	var den: float = (b.y - m.y) * (a.x - m.x) + (m.x - b.x) * (a.y - m.y)
	if absf(den) < 1.0e-6:
		return h + c[4]
	var wa: float = ((b.y - m.y) * (p.x - m.x) + (m.x - b.x) * (p.y - m.y)) / den
	var wb: float = ((m.y - a.y) * (p.x - m.x) + (a.x - m.x) * (p.y - m.y)) / den
	var wm: float = 1.0 - wa - wb
	return h + wa * ha + wb * hb + wm * c[4]


# v483 Çatı katı: düz çatılı apartmanın üstünde bina sınırından GERI m içeri çekilmiş bir kat (önünde teras).
# Karonun payı: sınır kenarlarında içeri çekilmiş dikdörtgen; duvar yalnız sınır kenarlarında (komşu karo aynı binaysa
# kat kesintisiz sürer). duvar rengi apartman alfasıyla gelir: pencereleri city.gdshader çizer.
func cati_kati(st: SurfaceTool, x: int, y: int, taban: float, kat_h: float, duvar: Color, tavan: Color) -> void:
	var r: int = kok(x, y)
	var e: Array = [0.0, 0.0, 0.0, 0.0]
	for s in 4:
		var v: Vector2i = NB[s]
		if not _ayni(x + v.x, y + v.y, r):
			e[s] = GERI
	var xa: float = float(x) * TILE + float(e[0])
	var xb: float = float(x + 1) * TILE - float(e[1])
	var za: float = float(y) * TILE + float(e[2])
	var zb: float = float(y + 1) * TILE - float(e[3])
	if xb - xa < 0.8 or zb - za < 0.8:
		return
	var yt: float = taban + kat_h
	var yp: float = yt + 0.35
	if float(e[0]) > 0.0:
		_dortgen(st, Vector3(xa, taban, za), Vector3(xa, taban, zb), Vector3(xa, yp, zb), Vector3(xa, yp, za), Vector3.LEFT, duvar)
	if float(e[1]) > 0.0:
		_dortgen(st, Vector3(xb, taban, za), Vector3(xb, taban, zb), Vector3(xb, yp, zb), Vector3(xb, yp, za), Vector3.RIGHT, duvar)
	if float(e[2]) > 0.0:
		_dortgen(st, Vector3(xa, taban, za), Vector3(xb, taban, za), Vector3(xb, yp, za), Vector3(xa, yp, za), Vector3.FORWARD, duvar)
	if float(e[3]) > 0.0:
		_dortgen(st, Vector3(xa, taban, zb), Vector3(xb, taban, zb), Vector3(xb, yp, zb), Vector3(xa, yp, zb), Vector3.BACK, duvar)
	_dortgen(st, Vector3(xa, yt, za), Vector3(xb, yt, za), Vector3(xb, yt, zb), Vector3(xa, yt, zb), Vector3.UP, tavan)
