extends RefCounted
# v60 H6c istinat kaidesi: yokuştaki bina (parsel) tek, sabit bir taban yüksekliğine oturur.
#   * Eskiden binanın her köşesi kendi altındaki tepe yüksekliğiyle kalkıyordu: duvar eğime yatıyor,
#     pencere sıraları yokuşla birlikte eğri gidiyordu. Şimdi bütün parsel aynı tabanda: kat sıraları yatay.
#   * Taban = parselin en yüksek zemin noktası (en fazla MAX_KAIDE m yukarıda kalacak şekilde);
#     yokuş aşağı tarafta zeminle taban arasını kesme taş istinat kaidesi doldurur (0-2 m).
#   * Sabit taban shader'a köşe UV2 ile gider: UV2 = (taban metre, 1). UV2.y = 0 olan her şey
#     (yol, kaldırım, ağaç...) eskisi gibi köşe köşe tepeye oturur (city.gdshader vertex()).
#   * Cepheye yapışan yazı ve tabelalar facade_y() ile aynı tabanı kullanır.
# KAPATMA: ENABLED = false → v56-v59 görünümü (binalar köşe köşe eğime yatar, kaide yok).

const ENABLED: bool = true
const MAX_KAIDE: float = 2.0          # yokuş aşağı tarafta en yüksek kaide (m); fazlası yokuş yukarı tarafta toprağa gömülür
const DIP: float = 0.35               # kaide zeminin altına bu kadar iner (aralık kalmasın)
const LEDGE: float = 0.07             # kaide cepheden bu kadar taşar
const CAP: float = 0.14               # kaide üst taşı (zemin kattan bu kadar yukarı çıkar)
const MIN_SHOW: float = 0.06          # bundan alçak kaide çizilmez (düz arazi: hiçbir şey değişmez)
const A_KAIDE: float = 0.98           # köşe alfası: city.gdshader'da kind 11 (moloz taş deseni)
const TR = preload("res://world3d/terrain3d.gd")
const PC = preload("res://world3d/parcels3d.gd")
const NRM: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]   # buildings3d ile aynı

static var _city = null
static var _pc = null
static var _w: int = 0
static var _h: int = 0
static var _base: PackedFloat32Array = PackedFloat32Array()


# Yeni bölge: önbelleği sıfırla (buildings3d.reset çağırır; TR.load_region'dan sonra).
static func reset(city, pc, w: int, h: int) -> void:
	_city = city
	_pc = pc
	_w = w
	_h = h
	_base = PackedFloat32Array()
	_base.resize(maxi(w * h, 0))
	_base.fill(-1.0e9)


static func on() -> bool:
	return ENABLED and TR.active() and _city != null and _w > 0


# Bina karosunun dünyadaki sabit taban yüksekliği (m). Aynı parseldeki karolar aynı değeri alır.
static func base(tx: int, ty: int) -> float:
	if not on() or tx < 0 or ty < 0 or tx >= _w or ty >= _h:
		return TR.at((float(tx) + 0.5) * TR.TILE_M, (float(ty) + 0.5) * TR.TILE_M)
	var i: int = ty * _w + tx
	if _base[i] > -1.0e8:
		return _base[i]
	var tiles: Array = [Vector2i(tx, ty)]
	var bk = _pc.b._bk if _pc != null else null
	if bk != null and bk.on:
		tiles = bk.karolar(tx, ty)                # v479: bütün OSM binası tek tabanla kalkar
	elif PC.ENABLED and _pc != null:
		var gr: Array = _pc.group(tx, ty)
		var g0: int = int(gr[0])
		if g0 >= 0:
			tiles.clear()
			for k in int(gr[1]):
				if bool(gr[2]):
					tiles.append(Vector2i(g0 + k, ty))
				else:
					tiles.append(Vector2i(tx, g0 + k))
	var lo: float = 1.0e9
	var hi: float = -1.0e9
	var ince: int = 3 if tiles.size() <= 48 else 1      # v479: büyük binada karo başına tek örnek
	for t in tiles:
		var v: Vector2i = t
		for sy in ince:
			for sx in ince:
				var fx: float = float(sx) * 0.5 if ince == 3 else 0.5
				var fy: float = float(sy) * 0.5 if ince == 3 else 0.5
				var hgt: float = TR.at((float(v.x) + fx) * TR.TILE_M, (float(v.y) + fy) * TR.TILE_M)
				lo = minf(lo, hgt)
				hi = maxf(hi, hgt)
	var b: float = minf(hi, lo + MAX_KAIDE)
	for t2 in tiles:
		var v2: Vector2i = t2
		if v2.x >= 0 and v2.y >= 0 and v2.x < _w and v2.y < _h:
			_base[v2.y * _w + v2.x] = b
	_base[i] = b
	return b


# Cepheye yapışık şeyler (tabela, yazı) için zemin: nokta bir bina karosunda ya da bina yüzüne
# 0.6 m'den yakınsa o binanın tabanı, değilse tepe yüksekliği.
static func facade_y(x: float, z: float) -> float:
	if not on():
		return TR.at(x, z)
	var tx: int = int(floor(x / TR.TILE_M))
	var ty: int = int(floor(z / TR.TILE_M))
	if _is_bld(tx, ty):
		return base(tx, ty)
	var fx: float = x - float(tx) * TR.TILE_M
	var fz: float = z - float(ty) * TR.TILE_M
	var best: float = 0.6
	var bt: Vector2i = Vector2i(-1, -1)
	var cand: Array = [[fx, Vector2i(tx - 1, ty)], [TR.TILE_M - fx, Vector2i(tx + 1, ty)],
		[fz, Vector2i(tx, ty - 1)], [TR.TILE_M - fz, Vector2i(tx, ty + 1)]]
	for c in cand:
		var e: Array = c
		var d: float = float(e[0])
		var nt: Vector2i = e[1]
		if d < best and _is_bld(nt.x, nt.y):
			best = d
			bt = nt
	if bt.x >= 0:
		return base(bt.x, bt.y)
	return TR.at(x, z)


static func facade_px(p: Vector2) -> float:
	return facade_y(p.x / 8.0, p.y / 8.0)


static func _is_bld(tx: int, ty: int) -> bool:
	return _city != null and _city.t_at(tx, ty) == _city.BUILD


# v195: ayrıntı mesh'inin (sd) o anki UV2 durumu — salınan çamaşır (facade_life3d._bez) tabanı korusun diye.
static var sd_uv2: Vector2 = Vector2.ZERO


# build_tile başında: bu karonun bütün köşeleri sabit tabanla kalksın.
static func tile_begin(st: SurfaceTool, sd: SurfaceTool, tx: int, ty: int) -> float:
	if not on():
		return 0.0
	var b: float = base(tx, ty)
	st.set_uv2(Vector2(b, 1.0))
	if sd != st:
		sd.set_uv2(Vector2(b, 1.0))
	sd_uv2 = Vector2(b, 1.0)
	return b


# build_tile sonunda: sonraki yol/kaldırım köşeleri yine tepeye otursun. Bu karoda eklenen
# yazıların konumuna taban eklenir ve "arazi" işaretlenir (lift_children ikinci kez kaldırmasın).
static func tile_end(st: SurfaceTool, sd: SurfaceTool, ads: Array, from: int, b: float) -> void:
	if not on():
		return
	st.set_uv2(Vector2.ZERO)
	if sd != st:
		sd.set_uv2(Vector2.ZERO)
	sd_uv2 = Vector2.ZERO
	for i in range(from, ads.size()):
		var a: Array = ads[i]
		var pos: Vector3 = a[0]
		a[0] = Vector3(pos.x, pos.y + b, pos.z)
		while a.size() < 7:
			if a.size() == 5:
				a.append(260.0)
			else:
				a.append(true)
		a.append(true)                                   # [7] = taban eklendi


# Komşu bina karosunun tabanı bu karonunkinden ne kadar yüksek (komşu kalkan duvarı hesabı için).
static func offset(tx: int, ty: int, nx: int, ny: int, own: float) -> float:
	if not on():
		return 0.0
	if _is_bld(nx, ny):
		return base(nx, ny) - own
	# kilitli/tribün gibi eski kutular köşe köşe tepeye oturur: ortak kenarın ortasındaki zemin
	var mx: float = (float(tx + nx) * 0.5 + 0.5) * TR.TILE_M
	var mz: float = (float(ty + ny) * 0.5 + 0.5) * TR.TILE_M
	return TR.at(mx, mz) - own


# Kaide gerekli mi: s kenarında (komşu bina değil ya da daha alçak tabanlı) zemin tabandan aşağıda mı.
static func needs(b, s: int, own: float, nb_off: float, street: bool) -> bool:
	if not on():
		return false
	if not street and nb_off >= -0.01:
		return false
	for k in 3:
		var p: Vector3 = b._p(s, float(k) * 3.0, 0.0, 0.0)
		if own - TR.at(p.x, p.z) > MIN_SHOW:
			return true
	return false


# s kenarına kesme taş kaide: alt köşeler zeminin DIP altında, üst kenar zemin katın CAP üstünde,
# cepheden LEDGE dışarıda; üstünde düz bir başlık taşı. Köşeler tile_begin'deki sabit tabanla kalkar,
# bu yüzden alt köşelere "zemin - taban" yazılır (yokuşu izler).
static func plinth(b, st: SurfaceTool, s: int, own: float) -> void:
	var u0: float = -LEDGE
	var u1: float = TR.TILE_M + LEDGE
	var pc = b._pc
	if PC.ENABLED and pc != null and pc.on and PC.CORNER_SHOP:
		if pc.lo(s) > 0.0:
			u0 = pc.lo(s)
		if pc.hi(s) < TR.TILE_M:
			u1 = pc.hi(s)
	var stone: Color = Color(0.56, 0.53, 0.48, A_KAIDE)
	var cap: Color = Color(0.74, 0.71, 0.65, A_KAIDE)
	var us: Array = [u0, TR.TILE_M * 0.5, u1]
	for k in 2:
		var ua: float = us[k]
		var ub: float = us[k + 1]
		var pa: Vector3 = b._p(s, ua, LEDGE, 0.0)
		var pb: Vector3 = b._p(s, ub, LEDGE, 0.0)
		var ya: float = minf(TR.at(pa.x, pa.z) - own - DIP, 0.0)
		var yb: float = minf(TR.at(pb.x, pb.z) - own - DIP, 0.0)
		b._q(st, Vector3(pa.x, ya, pa.z), Vector3(pb.x, yb, pb.z), Vector3(pb.x, CAP, pb.z), Vector3(pa.x, CAP, pa.z), NRM[s], stone)
	# başlık taşı (üst yüz) ve iki uçtaki dar yan yüz
	b._q(st, b._p(s, u0, 0.0, CAP), b._p(s, u1, 0.0, CAP), b._p(s, u1, LEDGE, CAP), b._p(s, u0, LEDGE, CAP), Vector3.UP, cap)
	if PC.ENABLED and pc != null and pc.on and PC.CORNER_SHOP and s == pc.cz:
		# pahlı köşe: köşegen yüze de kaide
		var a: Vector3 = pc._pa(0.0)
		var c: Vector3 = pc._pb(0.0)
		var dn: Vector3 = pc._dn()
		a += dn * LEDGE
		c += dn * LEDGE
		var ya2: float = minf(TR.at(a.x, a.z) - own - DIP, 0.0)
		var yc2: float = minf(TR.at(c.x, c.z) - own - DIP, 0.0)
		b._q(st, Vector3(a.x, ya2, a.z), Vector3(c.x, yc2, c.z), Vector3(c.x, CAP, c.z), Vector3(a.x, CAP, a.z), dn, stone)


# Apartman girişi kaidenin üstünde kalıyorsa kapının önüne taş basamaklar (en fazla kaldırım genişliği kadar
# dışarı taşar; yüksek kaidede basamaklar dikleşir). u0..u1 kapı aralığı. sd: ayrıntı mesh'i.
static func steps(b, sd: SurfaceTool, s: int, u0: float, u1: float) -> void:
	if not on():
		return
	var own: float = b._kb
	var gp: Vector3 = b._p(s, (u0 + u1) * 0.5, 0.8, 0.0)
	var hh: float = own - TR.at(gp.x, gp.z)
	if hh < 0.12:
		return
	var n: int = clampi(int(ceil(hh / 0.18)), 1, 6)
	var rise: float = hh / float(n)
	var tread: float = minf(0.3, 1.25 / float(n))
	var stone: Color = Color(0.70, 0.67, 0.62)
	var side: Color = Color(0.55, 0.52, 0.48)
	for i in n:
		var d1: float = LEDGE + tread * float(n - i)
		var y1: float = -hh + rise * float(i + 1)
		b._fb(sd, s, u0, u1, 0.0, d1, -hh - DIP, y1, stone, side, false)


# --- v61 H6c falez (Antalya): yarın dibindeki su karosu yükseklik haritasında yar tepesini taşır
# (tools/arazi_uret.py CLIFF). Böyle bir su karosunda kara tarafına dibi denizde, tepesi yar kenarında
# dik kaya yüzü çizilir; köşeler UV2 = (0, 1) ile mutlak yükseklikte (tepe dokusu eklenmez).
const CLIFF: bool = true              # kapatmak: false (yar yerine eski kıyı duvarı; yükseklik verisi kalır)
const CLIFF_MIN: float = 1.5          # su karosu merkezinde bundan yüksek zemin = falez dibi
const ROCK: Color = Color(0.76, 0.62, 0.44, A_KAIDE)   # traverten: sarımsı bej (shader kaya deseni r-b farkından anlar)
const NB4: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]


static func cliff_water(tx: int, ty: int) -> bool:
	if not CLIFF or not on():
		return false
	return TR.at((float(tx) + 0.5) * TR.TILE_M, (float(ty) + 0.5) * TR.TILE_M) > CLIFF_MIN


# Rıhtım karosu yar tepesinde mi (o zaman babalar/tekne yerine korkuluk).
static func cliff_top(tx: int, ty: int) -> bool:
	if not CLIFF or not on():
		return false
	for nv in NB4:
		var v: Vector2i = nv
		if _city.t_at(tx + v.x, ty + v.y) == _city.WATER and cliff_water(tx + v.x, ty + v.y):
			return true
	return false


# Falez su karosu: kaya yüzleri (+ water3d kapalıysa deniz yüzü). true dönerse city3d karoyu bitmiş sayar.
static func cliff(city, st: SurfaceTool, tx: int, ty: int, draw_sea: bool) -> bool:
	if not cliff_water(tx, ty):
		return false
	var x0: float = float(tx) * TR.TILE_M
	var z0: float = float(ty) * TR.TILE_M
	st.set_uv2(Vector2(0.0, 1.0))                    # mutlak yükseklik
	if draw_sea:
		city._quad(st, Vector3(x0, city.WATER_Y, z0), Vector3(x0 + TR.TILE_M, city.WATER_Y, z0),
			Vector3(x0 + TR.TILE_M, city.WATER_Y, z0 + TR.TILE_M), Vector3(x0, city.WATER_Y, z0 + TR.TILE_M), Vector3.UP, Color(0.15, 0.3, 0.45))
	for s in 4:
		var v: Vector2i = NB4[s]
		var nt: int = city.t_at(tx + v.x, ty + v.y)
		if nt == city.WATER or nt == city.BRIDGE:
			continue
		_rock_face(city, st, x0, z0, s)
	st.set_uv2(Vector2.ZERO)
	return true


# Kenar s (0 batı, 1 doğu, 2 kuzey, 3 güney) boyunca 4 sütun x 3 sıra kaya yüzü. Üst sıra tam yar kenarında
# (zeminle aralık kalmasın); aşağı indikçe denize doğru düzensiz taşar (döküntü eteği). Ofset dünya
# konumundan karılır: komşu karonun yüzüyle köşeler aynı yere düşer.
static func _rock_face(city, st: SurfaceTool, x0: float, z0: float, s: int) -> void:
	var e0: Vector3
	var e1: Vector3
	match s:
		0:
			e0 = Vector3(x0, 0, z0)
			e1 = Vector3(x0, 0, z0 + TR.TILE_M)
		1:
			e0 = Vector3(x0 + TR.TILE_M, 0, z0)
			e1 = Vector3(x0 + TR.TILE_M, 0, z0 + TR.TILE_M)
		2:
			e0 = Vector3(x0, 0, z0)
			e1 = Vector3(x0 + TR.TILE_M, 0, z0)
		_:
			e0 = Vector3(x0, 0, z0 + TR.TILE_M)
			e1 = Vector3(x0 + TR.TILE_M, 0, z0 + TR.TILE_M)
	var out: Vector3 = -(NRM[s] as Vector3)          # su karosunun içine (denize) doğru
	var rows: Array = [1.0, 0.55, 0.0]                # yükseklik oranı: tepe, orta, dip
	var grid: Array = []
	for r in 3:
		var line: Array = []
		for k in 5:
			var p: Vector3 = e0.lerp(e1, float(k) / 4.0)
			var top: float = TR.at(p.x, p.z)
			var y: float = lerpf(city.WATER_Y - 3.0, top, float(rows[r]))
			var hz: float = city._hash(int(round(p.x * 4.0)) + r * 131, int(round(p.z * 4.0)) + 17)
			var o: float = 0.0
			if r == 1:
				o = 0.25 + 0.9 * hz
			elif r == 2:
				o = 0.9 + 1.0 * hz
			line.append(p + out * o + Vector3(0.0, y, 0.0))
		grid.append(line)
	for r2 in 2:
		var a: Array = grid[r2]
		var b2: Array = grid[r2 + 1]
		for k2 in 4:
			var p00: Vector3 = a[k2]
			var p01: Vector3 = a[k2 + 1]
			var p10: Vector3 = b2[k2]
			var p11: Vector3 = b2[k2 + 1]
			var n: Vector3 = (p01 - p00).cross(p10 - p00).normalized()
			if n.dot(out) < 0.0:
				n = -n
			city._quad(st, p10, p11, p01, p00, n, ROCK)


# Yar tepesindeki rıhtım: denize bakan kenarlarda demir korkuluk (sd: ayrıntı mesh'i, tepe dokusuyla kalkar).
static func cliff_rail(city, sd: SurfaceTool, tx: int, ty: int) -> void:
	var x0: float = float(tx) * TR.TILE_M
	var z0: float = float(ty) * TR.TILE_M
	var iron: Color = Color(0.16, 0.17, 0.18)
	for s in 4:
		var v: Vector2i = NB4[s]
		if not (city.t_at(tx + v.x, ty + v.y) == city.WATER and cliff_water(tx + v.x, ty + v.y)):
			continue
		var ax: bool = s >= 2                        # kenar x boyunca mı
		var c: float = 0.0
		match s:
			0:
				c = x0 + 0.25
			1:
				c = x0 + TR.TILE_M - 0.25
			2:
				c = z0 + 0.25
			_:
				c = z0 + TR.TILE_M - 0.25
		for k in 5:
			var u: float = 0.1 + float(k) * 1.45
			if ax:
				city._box(sd, x0 + u - 0.04, c - 0.04, x0 + u + 0.04, c + 0.04, 0.0, 1.0, iron, iron)
			else:
				city._box(sd, c - 0.04, z0 + u - 0.04, c + 0.04, z0 + u + 0.04, 0.0, 1.0, iron, iron)
		for yy in [0.45, 0.98]:
			var y: float = yy
			if ax:
				city._box(sd, x0, c - 0.03, x0 + TR.TILE_M, c + 0.03, y, y + 0.05, iron, iron)
			else:
				city._box(sd, c - 0.03, z0, c + 0.03, z0 + TR.TILE_M, y, y + 0.05, iron, iron)
