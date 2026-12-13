extends RefCounted
# v52 H9b: Köprü hayatı. city3d.gd parça kurarken her KÖPRÜ karosu için tile() çağırır.
#  - "Galata" köprüsü (İstanbul'da Eminönü ve Karaköy iskelelerinin ortasına en yakın köprü kümesi) iki katlı:
#    suya bakan her kenarda alt katta balık lokantası sırası (çizgili tente, masa, sandalye, yemek yiyenler,
#    tezgâh, gece yanan ışık şeridi, tabelalar), üstte korkuluklu gezinti katı: oltacı sırası + fenerler.
#  - Diğer İstanbul köprüleri: tabliyede korkuluğa yaslanmış oltacılar (olta, misina, kova).
#  - Bütün köprüler: iki karoda bir köprü feneri (gece yanar).
# Yerel çerçeve water3d.gd ile aynı: c = kenardan karaya (köprüye) doğru, c < 0 suyun üstü; u = kenar boyunca 0..6.
# KAPATMA: ENABLED = false → v51 köprüsü (yalnız korkuluk).
# v143: world3d/kopru_insan3d.gd açıkken oltacılar ve lokanta müşterileri buraya kutu olarak gömülmez; yerleri
# `spots` sözlüğüne yazılır (kopru_insan3d uzakta MultiMesh gövde, yakında iskeletli model çizer). Olta, misina, kova yine burada.

const ENABLED: bool = true
const KI = preload("res://world3d/kopru_insan3d.gd")
const TUTUS: float = 0.38                  # v143: modelin gövde merkezi oltanın tutulduğu noktanın bu kadar gerisinde
const WATER: int = 0
const BRIDGE: int = 7
const WATER_Y: float = -0.7
const D: float = 3.2                       # lokanta katının kenardan suya taşması (m)
const FLOOR_Y: float = -0.35               # lokanta döşemesi
const SLAB0: float = 2.1                   # üst kat döşemesi alt yüzü
const SLAB1: float = 2.4                   # üst kat yürüme yüzü
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const CONCRETE: Color = Color(0.56, 0.56, 0.55)
const CREAM: Color = Color(0.9, 0.87, 0.8)
const PROM: Color = Color(0.66, 0.64, 0.6)
const IRON: Color = Color(0.16, 0.24, 0.22)
const WOOD: Color = Color(0.52, 0.36, 0.22)
const WHITE: Color = Color(0.95, 0.95, 0.93)
const SKIN: Color = Color(0.86, 0.66, 0.5)
const LAMP: Color = Color(1.0, 0.86, 0.55, 0.9)            # alfa 0.9: city.gdshader lamba gibi gece yanar
const AWN: Array = [Color(0.72, 0.12, 0.12), Color(0.1, 0.42, 0.62), Color(0.16, 0.48, 0.24), Color(0.85, 0.6, 0.1), Color(0.5, 0.16, 0.36)]
const JACKETS: Array = [Color(0.25, 0.3, 0.22), Color(0.2, 0.22, 0.3), Color(0.42, 0.3, 0.2), Color(0.55, 0.12, 0.1), Color(0.3, 0.3, 0.32), Color(0.62, 0.6, 0.55)]
const NAMES: Array = ["Balıkçı Kemal", "Köprüaltı Balık Evi", "Hamsi Sarayı", "İstavrit Kardeşler", "Lüfer & Çipura",
	"Midyeci Ahmet'in Yeri", "Çinekop Lokantası", "Balık Ekmek Plus", "Martı Görmez Balıkçısı", "Haliç Meze Evi",
	"Oltadan Tabağa", "Rakı Değil Ayran Balık"]

var city                                   # city3d.gd
var _gal: Dictionary = {}                  # Vector2i → true: iki katlı köprü karoları
var _gal_ready: bool = false
var _labels: Array = []                    # [metin, konum, yaw] — parça düğümüne flush() ile eklenir
var _x0: float = 0.0
var _z0: float = 0.0
var _s: int = 0
var spots: Dictionary = {}                 # v143: anahtar → {"tur": "olta"|"masa", "p", "yaw", "tip", "h", "j"}
var rev: int = 0                           # spots değişince artar


func _init(c) -> void:
	city = c


func reset() -> void:
	_gal.clear()
	_gal_ready = false
	_labels.clear()
	spots.clear()
	rev += 1


# v143: köprü insanının yerini kaydet (aynı karo yeniden kurulursa aynı anahtar üzerine yazılır).
func _spot(key: String, tur: String, p: Vector3, face: Vector3, tip: Vector3, h: float, j: int) -> void:
	if not spots.has(key):
		rev += 1
	spots[key] = {"tur": tur, "p": p, "yaw": atan2(-face.x, -face.z), "tip": tip, "h": h, "j": j}


func _yon(dc: float, du: float) -> Vector3:
	return (_w(dc, du, 0.0) - _w(0.0, 0.0, 0.0)).normalized()


# --- yerel çerçeve ---
func _w(c: float, u: float, y: float) -> Vector3:
	match _s:
		0:
			return Vector3(_x0 + c, y, _z0 + u)
		1:
			return Vector3(_x0 + 6.0 - c, y, _z0 + u)
		2:
			return Vector3(_x0 + u, y, _z0 + c)
	return Vector3(_x0 + u, y, _z0 + 6.0 - c)


func _lb(st: SurfaceTool, c0: float, u0: float, y0: float, c1: float, u1: float, y1: float, top: Color, side: Color) -> void:
	var a: Vector3 = _w(c0, u0, y0)
	var b: Vector3 = _w(c1, u1, y1)
	city._box(st, minf(a.x, b.x), minf(a.z, b.z), maxf(a.x, b.x), maxf(a.z, b.z), minf(a.y, b.y), maxf(a.y, b.y), top, side)


# İnce çubuk (olta, misina): a→b arasında çapraz iki şerit.
func _stick(st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color) -> void:
	var d: Vector3 = b - a
	var s1: Vector3 = d.cross(Vector3.UP)
	if s1.length() < 0.001:
		s1 = Vector3(1, 0, 0)
	s1 = s1.normalized() * r
	var s2: Vector3 = d.cross(s1).normalized() * r
	city._quad(st, a - s1, b - s1, b + s1, a + s1, s2.normalized(), col)
	city._quad(st, a - s2, b - s2, b + s2, a + s2, s1.normalized(), col)


# Suya (−c) bakan ayaktaki kişi; c = gövde ön yüzü, y0 = bastığı zemin.
func _person(st: SurfaceTool, c: float, u: float, y0: float, jacket: Color, cap: bool) -> void:
	var pants: Color = Color(0.18, 0.18, 0.2)
	_lb(st, c + 0.05, u - 0.17, y0 + 0.1, c + 0.3, u - 0.02, y0 + 0.95, pants, pants)
	_lb(st, c + 0.05, u + 0.02, y0 + 0.1, c + 0.3, u + 0.17, y0 + 0.95, pants, pants)
	_lb(st, c, u - 0.23, y0 + 0.95, c + 0.34, u + 0.23, y0 + 1.6, jacket, jacket.darkened(0.15))
	_lb(st, c + 0.06, u - 0.11, y0 + 1.6, c + 0.28, u + 0.11, y0 + 1.86, SKIN, SKIN.darkened(0.1))
	var hat: Color = jacket.darkened(0.4) if cap else Color(0.75, 0.75, 0.73)
	_lb(st, c + 0.04, u - 0.13, y0 + 1.84, c + 0.3, u + 0.13, y0 + 1.92, hat, hat)
	if cap:
		_lb(st, c - 0.08, u - 0.12, y0 + 1.84, c + 0.04, u + 0.12, y0 + 1.87, hat, hat)


# Olta + misina + kova. hand_c: elin c'si, y0 zemin, tip_c oltanın ucu (suyun üstü).
func _rod(st: SurfaceTool, hand_c: float, u: float, y0: float, tip_c: float, tip_y: float, i: int) -> Vector3:
	var hand: Vector3 = _w(hand_c, u + 0.2, y0 + 1.25)
	if KI.ENABLED:
		hand = _w(hand_c, u, y0 + 1.12)                         # v143: model iki eliyle önünde tutar
	var tip: Vector3 = _w(tip_c, u + 0.6 - 1.2 * float(i % 2), tip_y)
	_stick(st, hand, tip, 0.025, Color(0.15, 0.15, 0.16))
	_stick(st, tip, Vector3(tip.x, WATER_Y + 0.02, tip.z), 0.006, Color(0.9, 0.9, 0.9))
	var bucket: Color = Color(0.2, 0.45, 0.75) if i % 2 == 0 else Color(0.92, 0.92, 0.9)
	_lb(st, hand_c + 0.55, u - 0.75, y0, hand_c + 0.85, u - 0.45, y0 + 0.34, bucket, bucket.darkened(0.15))
	return tip


# --- Galata kümesi: iki iskelenin ortasına en yakın köprü karosundan taşma doldurma ---
func _find_galata() -> void:
	_gal_ready = true
	if Game.region != "istanbul":
		return
	var pts: Array = []
	# v70 U3d: Galata Köprüsü artık Haliç ağzının üstünde; routes "kopru1" orta noktası doğrudan köprüdür.
	# (İki iskelenin ortası, Eminönü iskelesi taşınınca Sirkeci'deki kıyı köprüsüne daha yakın düşüyordu.)
	for r in Game.routes:
		if String(r.get("id", "")) == "kopru1":
			var rp: Array = r.get("pts", [])
			if rp.size() >= 2:
				var a: Array = rp[rp.size() / 2]
				var b: Array = rp[(rp.size() - 1) / 2]
				pts.append(Vector2((float(a[0]) + float(b[0])) * 0.5, (float(a[1]) + float(b[1])) * 0.5))
	if pts.is_empty():
		for v in Game.venues:
			var n: String = String(v["n"])
			if n == "Eminönü İskelesi" or n == "Karaköy İskelesi":
				pts.append(Game.venue_pos(v) / Game.WORLD_SCALE)
	if pts.is_empty():
		return
	var m: Vector2 = Vector2.ZERO
	for q in pts:
		m += q as Vector2
	m /= float(pts.size())
	var cx: int = int(m.x)
	var cy: int = int(m.y)
	var seed0: Vector2i = Vector2i(-1, -1)
	for r in range(0, 61):
		for dx in range(-r, r + 1):
			for dy in [-r, r]:
				if seed0.x < 0 and city.t_at(cx + dx, cy + int(dy)) == BRIDGE:
					seed0 = Vector2i(cx + dx, cy + int(dy))
		for dy2 in range(-r + 1, r):
			for dx2 in [-r, r]:
				if seed0.x < 0 and city.t_at(cx + int(dx2), cy + dy2) == BRIDGE:
					seed0 = Vector2i(cx + int(dx2), cy + dy2)
		if seed0.x >= 0:
			break
	if seed0.x < 0:
		return
	var stack: Array = [seed0]
	_gal[seed0] = true
	while not stack.is_empty() and _gal.size() < 4000:
		var p: Vector2i = stack.pop_back()
		for ox in range(-1, 2):
			for oy in range(-1, 2):
				var q2: Vector2i = Vector2i(p.x + ox, p.y + oy)
				if not _gal.has(q2) and city.t_at(q2.x, q2.y) == BRIDGE:
					_gal[q2] = true
					stack.append(q2)


func tile(st: SurfaceTool, sd: SurfaceTool, tx: int, ty: int) -> void:
	if not ENABLED:
		return
	if not _gal_ready:
		_find_galata()
	var gal: bool = _gal.has(Vector2i(tx, ty))
	_x0 = float(tx) * 6.0
	_z0 = float(ty) * 6.0
	var lamp_done: bool = false
	for s in 4:
		var o: Vector2i = NB[s]
		if city.t_at(tx + o.x, ty + o.y) != WATER:
			continue
		_s = s
		if gal:
			_galata_edge(st, sd, tx, ty, s)
			continue
		if not lamp_done and (tx * 7 + ty * 3) % 3 == 0:
			lamp_done = true
			_deck_lamp(st)
		if Game.region == "istanbul" and city._hash(tx * 11 + s, ty * 7 + 2) < 0.35:
			var n: int = 1 + int(city._hash(tx + s * 5, ty * 3 + 9) * 1.99)
			var us: Array = [1.6, 4.4]
			for i in n:
				var u: float = us[i]
				if not KI.ENABLED:
					_person(sd, 0.4, u, 0.0, JACKETS[(tx + ty * 3 + i) % JACKETS.size()], (tx + i) % 2 == 0)
				var tip0: Vector3 = _rod(sd, 0.35, u, 0.0, -3.4, 3.0, i)
				if KI.ENABLED:
					_spot("%d,%d,%d,k%d" % [tx, ty, s, i], "olta", _w(0.35 + TUTUS, u, 0.0), _yon(-1.0, 0.0), tip0,
						city._hash(tx * 5 + i, ty * 9 + s), (tx + ty * 3 + i) % JACKETS.size())


# Tabliye feneri: korkuluk dibinde direk, köprüye doğru kol, gece yanan baş.
func _deck_lamp(st: SurfaceTool) -> void:
	var pole: Color = Color(0.2, 0.24, 0.24)
	_lb(st, 0.05, 2.92, 0.0, 0.21, 3.08, 6.4, pole, pole)
	_lb(st, 0.1, 2.95, 6.25, 1.3, 3.05, 6.35, pole, pole)
	_lb(st, 1.05, 2.8, 6.0, 1.45, 3.2, 6.25, LAMP, LAMP)


func _galata_edge(st: SurfaceTool, sd: SurfaceTool, tx: int, ty: int, s: int) -> void:
	var o: Vector2i = NB[s]
	var a: Vector2i = Vector2i(0, 1) if s < 2 else Vector2i(1, 0)
	var u0: float = 0.0
	var u1: float = 6.0
	var cap0: bool = true
	var cap1: bool = true
	# kenar boyunca komşu da aynı yönde lokantalıysa uç kapatılmaz
	var pa: Vector2i = Vector2i(tx - a.x, ty - a.y)
	var na: Vector2i = Vector2i(tx + a.x, ty + a.y)
	if _gal.has(pa) and city.t_at(pa.x + o.x, pa.y + o.y) == WATER:
		cap0 = false
	if _gal.has(na) and city.t_at(na.x + o.x, na.y + o.y) == WATER:
		cap1 = false
	# iç köşe (merdiven biçimli köprü): kuzey/güney kat kısalır, doğu/batı katı köşeyi doldurur
	if s >= 2:
		if city.t_at(tx + o.x - a.x, ty + o.y - a.y) == BRIDGE:
			u0 = D
			cap0 = false
		if city.t_at(tx + o.x + a.x, ty + o.y + a.y) == BRIDGE:
			u1 = 6.0 - D
			cap1 = false
	var h1: float = city._hash(tx * 13 + s, ty * 17 + 5)
	var awn: Color = AWN[int(h1 * 997.0) % AWN.size()]
	# --- ana mesh (uzaktan siluet): gövde, döşemeler, sütunlar, tente ---
	_lb(st, -D, u0, WATER_Y - 0.25, 0.0, u1, FLOOR_Y, WOOD, CONCRETE)                 # lokanta döşemesi / ponton
	_lb(st, -0.15, u0, FLOOR_Y, 0.0, u1, 0.0, CONCRETE, CONCRETE)                      # tabliye alın yüzü
	_lb(st, -D - 0.2, u0, SLAB0, 0.0, u1, SLAB1, PROM, CONCRETE.lightened(0.15))      # üst kat döşemesi
	_lb(st, -D - 0.26, u0, SLAB0 + 0.02, -D - 0.2, u1, SLAB1 - 0.02, awn, awn)         # tabela bandı
	var cols: int = maxi(1, int(round((u1 - u0) / 3.0)))
	for k in cols + 1:
		var uc: float = clampf(u0 + (u1 - u0) * float(k) / float(cols), u0 + 0.13, u1 - 0.13)
		if k == 0 and not cap0 and u0 == 0.0:
			continue                                              # önceki karonun son sütunu yeterli
		_lb(st, -D + 0.05, uc - 0.12, FLOOR_Y, -D + 0.29, uc + 0.12, SLAB0, CREAM, CREAM.darkened(0.1))
		_lb(st, -0.32, uc - 0.12, FLOOR_Y, -0.08, uc + 0.12, SLAB0, CREAM, CREAM.darkened(0.1))
	if cap0:
		_lb(st, -D, u0, FLOOR_Y, 0.0, u0 + 0.15, SLAB0, CREAM, CREAM.darkened(0.12))
	if cap1:
		_lb(st, -D, u1 - 0.15, FLOOR_Y, 0.0, u1, SLAB0, CREAM, CREAM.darkened(0.12))
	# çizgili tente (0.5 m şeritler, renk / beyaz)
	var n_str: int = maxi(1, int((u1 - u0) / 0.5))
	var sw: float = (u1 - u0) / float(n_str)
	for i in n_str:
		var ua: float = u0 + sw * float(i)
		var col: Color = awn if i % 2 == 0 else WHITE
		city._quad(st, _w(-D - 0.2, ua, SLAB0 - 0.05), _w(-D - 0.2, ua + sw, SLAB0 - 0.05),
			_w(-D - 1.4, ua + sw, SLAB0 - 0.55), _w(-D - 1.4, ua, SLAB0 - 0.55), Vector3.UP, col)
	# --- ayrıntı mesh'i (yakın): ışık şeridi, masalar, tezgâh, korkuluk, oltacılar ---
	_lb(sd, -D + 0.35, u0 + 0.2, SLAB0 - 0.06, -D + 0.55, u1 - 0.2, SLAB0, LAMP, LAMP)
	_lb(sd, -D, u0 + 0.15, FLOOR_Y, -D + 0.05, u1 - 0.15, 0.45, WHITE, WHITE.darkened(0.1))   # alçak parapet
	_lb(sd, -1.05, u0 + 0.4, FLOOR_Y, -0.4, u1 - 0.4, 0.6, Color(0.7, 0.72, 0.74), Color(0.45, 0.47, 0.5))  # tezgâh
	var n_tab: int = int((u1 - u0 - 0.4) / 1.6)
	for i in n_tab:
		var ut: float = u0 + 0.2 + 0.8 + 1.6 * float(i)
		var ht: float = city._hash(tx * 3 + i, ty * 5 + s)
		_lb(sd, -D + 0.75, ut - 0.35, FLOOR_Y, -D + 1.45, ut + 0.35, 0.42, WHITE, Color(0.85, 0.85, 0.82))  # örtülü masa
		_lb(sd, -D + 0.95, ut - 0.08, 0.42, -D + 1.05, ut + 0.08, 0.52, Color(0.95, 0.55, 0.15), WHITE)     # limon/peçetelik
		for sgn in [-1.0, 1.0]:
			var uc2: float = ut + 0.58 * float(sgn)
			_lb(sd, -D + 0.85, uc2 - 0.18, FLOOR_Y, -D + 1.35, uc2 + 0.18, 0.1, WOOD, WOOD.darkened(0.2))
			if ht > 0.35 and (sgn > 0.0 or ht > 0.7):
				var jc: Color = JACKETS[int(ht * 61.0 + float(sgn) * 7.0 + 10.0) % JACKETS.size()]
				if KI.ENABLED:
					# v143: kalça sandalye oturağının (üst yüz y=0.1) üstünde, yüz masaya (u boyunca −sgn)
					_spot("%d,%d,%d,m%d%s" % [tx, ty, s, i, "a" if sgn > 0.0 else "b"], "masa", _w(-D + 1.1, uc2 + 0.03 * float(sgn), 0.18),
						_yon(0.0, -float(sgn)), Vector3.ZERO, fmod(ht * 7.31 + float(sgn), 1.0), int(ht * 61.0 + float(sgn) * 7.0 + 10.0) % JACKETS.size())
					continue
				_lb(sd, -D + 0.9, uc2 - 0.15, 0.1, -D + 1.3, uc2 + 0.15, 0.7, jc, jc.darkened(0.15))
				_lb(sd, -D + 0.98, uc2 - 0.1, 0.7, -D + 1.22, uc2 + 0.1, 0.95, SKIN, SKIN.darkened(0.1))
	# üst kat: dış ve iç korkuluk (alfa 0.7 demir korkuluk deseni, COLOR.b = üst kenar / 4)
	var rail: Color = Color(0.2, 0.0, fmod(SLAB1 + 1.0, 4.0) / 4.0, 0.7)
	_lb(sd, -D - 0.2, u0, SLAB1, -D - 0.12, u1, SLAB1 + 1.0, rail, rail)
	_lb(sd, -D - 0.22, u0, SLAB1 + 0.95, -D - 0.1, u1, SLAB1 + 1.05, IRON, IRON)
	_lb(sd, -0.08, u0, SLAB1, 0.0, u1, SLAB1 + 1.0, rail, rail)
	_lb(sd, -0.1, u0, SLAB1 + 0.95, 0.02, u1, SLAB1 + 1.05, IRON, IRON)
	# oltacı sırası
	var n_f: int = int(city._hash(tx + s * 7, ty * 3 + 1) * 3.99)
	var slots: Array = [0.9, 2.4, 3.9, 5.3]
	for i in n_f:
		var uf: float = slots[(i + tx) % slots.size()]
		if uf < u0 + 0.5 or uf > u1 - 0.5:
			continue
		if not KI.ENABLED:
			_person(sd, -D + 0.05, uf, SLAB1, JACKETS[(tx + ty * 3 + i) % JACKETS.size()], (tx + i) % 2 == 0)
		var tip1: Vector3 = _rod(sd, -D + 0.0, uf, SLAB1, -D - 3.8, SLAB1 + 3.3, i)
		if KI.ENABLED:
			_spot("%d,%d,%d,g%d" % [tx, ty, s, i], "olta", _w(-D + TUTUS, uf, SLAB1), _yon(-1.0, 0.0), tip1,
				city._hash(tx * 5 + i, ty * 9 + s + 3), (tx + ty * 3 + i) % JACKETS.size())
	# fener (iki karoda bir)
	if (tx + ty) % 2 == 0 and u1 - u0 > 4.0:
		var um: float = (u0 + u1) / 2.0
		_lb(st, -0.42, um - 0.08, SLAB1, -0.26, um + 0.08, SLAB1 + 4.6, IRON, IRON)
		_lb(st, -1.5, um - 0.05, SLAB1 + 4.45, -0.3, um + 0.05, SLAB1 + 4.55, IRON, IRON)
		_lb(st, -1.75, um - 0.2, SLAB1 + 4.2, -1.35, um + 0.2, SLAB1 + 4.45, LAMP, LAMP)
	# lokanta adı (tabela bandının önünde)
	if h1 < 0.45 and u1 - u0 >= 3.5:
		var ov: Vector3 = Vector3(float(o.x), 0.0, float(o.y))
		_labels.append([NAMES[int(h1 * 1000.0) % NAMES.size()], _w(-D - 0.29, (u0 + u1) / 2.0, (SLAB0 + SLAB1) / 2.0), atan2(ov.x, ov.z)])


# Parça kurulunca o parçanın lokanta tabelaları Label3D olarak eklenir (parça silinince birlikte gider).
func flush(parent: Node3D) -> void:
	if _labels.is_empty():
		return
	var font: FontFile = load("res://fonts/Inter-Bold.otf") as FontFile
	for e in _labels:
		var ea: Array = e
		var lab: Label3D = Label3D.new()
		lab.text = String(ea[0])
		if font != null:
			lab.font = font
		lab.font_size = 40
		lab.pixel_size = 0.0065
		lab.modulate = Color(1.0, 0.97, 0.88)
		lab.outline_size = 8
		lab.outline_modulate = Color(0.08, 0.08, 0.1)
		lab.visibility_range_end = 160.0
		lab.double_sided = false
		lab.position = ea[1]                                      # parça mesh'i dünya koordinatında (dönüşümsüz)
		lab.rotation.y = float(ea[2])
		parent.add_child(lab)
	_labels.clear()
