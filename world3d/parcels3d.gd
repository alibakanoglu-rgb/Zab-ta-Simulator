extends RefCounted
# v35 H1b bina parselleri (buildings3d.gd kullanır):
#  - Aynı sokak cephesini paylaşan iki komşu karo tek parsel olur: aynı tip, kat, renk, tek giriş kapısı;
#    kırma çatı iki karoya yayılır (sıra sıra piramit yerine mahyalı çatı).
#  - Köşe binası: üst katlarda köşe pahlanır (zemin kat kare kalır, çarpışma değişmez), her katta üçgen köşe balkonu.
#  - Alçak komşunun üstünde kalan sağır kalkan duvarına arada bir boyalı dev reklam (data/duvar_reklamlari.json).
# Kapatma: ENABLED = false → v34 görünümü (her karo ayrı bina, kare köşe, reklam yok).

const ENABLED: bool = true
const CHAMFER: float = 2.1        # köşe pahı (m); köşegen ≈ 3 m = bir pencere aralığı
const CHAMFER_P: float = 0.75     # köşe karolarının ne kadarı pahlı
const AD_P: float = 0.22          # uygun kalkan duvarının reklamlı olma olasılığı
const BUILD_T: int = 3            # city3d.BUILD
const K_OLD: int = 1              # buildings3d.OLD (eski evler dar ve renkli kalır, birleşmez)
const K_PLAZA: int = 4            # buildings3d.PLAZA
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const NRM: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")

var b                              # buildings3d.gd
var _anc: PackedInt32Array = PackedInt32Array()   # karo → parsel çapası (y * w + x), -1 hesaplanmadı
var _w: int = 0
var _h: int = 0
var _ads_data: Array = []
var ads: Array = []                # bu parçada boyanan reklamlar: [konum, normal, metin, piksel, renk]

# işlenen karonun köşe durumu (begin ile kurulur)
var on: bool = false
var cs: int = -1                   # köşenin doğu/batı cephesi (0/1)
var cz: int = -1                   # köşenin kuzey/güney cephesi (2/3)


func _init(bld) -> void:
	b = bld
	var f: FileAccess = FileAccess.open("res://data/duvar_reklamlari.json", FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		var arr = (d as Dictionary).get("reklamlar", [])
		if arr is Array:
			_ads_data = arr


func reset(w: int, h: int) -> void:
	_w = w
	_h = h
	_anc.resize(w * h)
	_anc.fill(-1)


# Sokağa bakan kenarlar: bit 0 batı, 1 doğu, 2 kuzey, 3 güney.
func street_mask(tx: int, ty: int) -> int:
	var m: int = 0
	for s in 4:
		var nv: Vector2i = NB[s]
		if not b.city._is_build(b.city.t_at(tx + nv.x, ty + nv.y)):
			m |= 1 << s
	return m


func _raw_ok(tx: int, ty: int) -> bool:
	if b.city.t_at(tx, ty) != BUILD_T:
		return false
	var k: int = b._pick(tx, ty)
	return k != K_PLAZA and k != K_OLD


# Eş karo: yalnız kuzey/güney cepheli karolar x'te (çift-tek), yalnız doğu/batı cepheliler y'de eşleşir.
# Koşullar iki karo için de aynı olduğundan eşleşme simetriktir.
func partner(tx: int, ty: int) -> Vector2i:
	var none: Vector2i = Vector2i(-1, -1)
	if not _raw_ok(tx, ty):
		return none
	var m: int = street_mask(tx, ty)
	var q: Vector2i
	if m != 0 and (m & 3) == 0:
		q = Vector2i(tx + (1 if tx % 2 == 0 else -1), ty)
	elif m != 0 and (m & 12) == 0:
		q = Vector2i(tx, ty + (1 if ty % 2 == 0 else -1))
	else:
		return none
	if q.x < 0 or q.y < 0 or q.x >= _w or q.y >= _h:
		return none
	if not _raw_ok(q.x, q.y) or street_mask(q.x, q.y) != m:
		return none
	if b.city._st(q.x, q.y) != b.city._st(tx, ty):
		return none
	return q


func anchor(tx: int, ty: int) -> Vector2i:
	if tx < 0 or ty < 0 or tx >= _w or ty >= _h:
		return Vector2i(tx, ty)
	var i: int = ty * _w + tx
	var v: int = _anc[i]
	if v < 0:
		var p: Vector2i = partner(tx, ty)
		if p.x < 0:
			v = i
		else:
			v = mini(ty, p.y) * _w + mini(tx, p.x)
		_anc[i] = v
	return Vector2i(v % _w, v / _w)


# Parseldeki eşin yönü: 0 yok, 1 +x, 2 -x, 3 +z, 4 -z.
func partner_dir(tx: int, ty: int) -> int:
	if not ENABLED:
		return 0
	var p: Vector2i = partner(tx, ty)
	if p.x < 0:
		return 0
	if p.y == ty:
		return 1 if p.x > tx else 2
	return 3 if p.y > ty else 4


func _lp(ax: bool, a: float, q: float, y: float) -> Vector3:
	return Vector3(b._x0 + a, y, b._z0 + q) if ax else Vector3(b._x0 + q, y, b._z0 + a)


func _ln(ax: bool, nv: Vector3) -> Vector3:
	return nv if ax else Vector3(nv.z, nv.y, nv.x)


# İki karoya yayılan kırma çatının bu karodaki yarısı: mahya eş yönünde uzar, eşe bakan uçta saçak yok.
func hip_half(st: SurfaceTool, h: float, rise: float, e: float, col: Color, dir: int) -> void:
	var ax: bool = dir <= 2
	var plus: bool = dir == 1 or dir == 3
	var aa: float = -e
	var ab: float = 6.0
	var ra: float = 3.0
	var rb: float = 6.0
	if not plus:
		aa = 0.0
		ab = 6.0 + e
		ra = 0.0
		rb = 3.0
	var qa: float = -e
	var qb: float = 6.0 + e
	var yr: float = h + rise
	var dark: Color = b._dk(col, 0.84)
	b._q(st, _lp(ax, aa, qa, h), _lp(ax, ab, qa, h), _lp(ax, rb, 3.0, yr), _lp(ax, ra, 3.0, yr), _ln(ax, Vector3(0, 0.75, -0.66)), col)
	b._q(st, _lp(ax, ra, 3.0, yr), _lp(ax, rb, 3.0, yr), _lp(ax, ab, qb, h), _lp(ax, aa, qb, h), _ln(ax, Vector3(0, 0.75, 0.66)), dark)
	if plus:
		b._tri(st, _lp(ax, aa, qa, h), _lp(ax, aa, qb, h), _lp(ax, ra, 3.0, yr), _ln(ax, Vector3(-0.66, 0.75, 0)), col)
	else:
		b._tri(st, _lp(ax, ab, qa, h), _lp(ax, ab, qb, h), _lp(ax, rb, 3.0, yr), _ln(ax, Vector3(0.66, 0.75, 0)), dark)


# --- köşe pahı ---
func begin(tx: int, ty: int, k: int, n: int) -> void:
	on = false
	cs = -1
	cz = -1
	if not ENABLED or n < 1 or (k != 0 and k != 2):
		return
	var m: int = street_mask(tx, ty)
	var ew: int = m & 3
	var ns: int = m & 12
	if (ew != 1 and ew != 2) or (ns != 4 and ns != 8):
		return
	if b.city._hash(tx * 5 + 3, ty * 9 + 1) > CHAMFER_P:
		return
	on = true
	cs = 0 if ew == 1 else 1
	cz = 2 if ns == 4 else 3


# Köşenin bu cephedeki u konumu (0 ya da 6); köşe yoksa -1.
func _cu(s: int) -> float:
	if not on:
		return -1.0
	if s == cs:
		return 0.0 if cz == 2 else 6.0
	if s == cz:
		return 0.0 if cs == 0 else 6.0
	return -1.0


# Üst katlarda cephenin kalan aralığı.
func lo(s: int) -> float:
	return CHAMFER if _cu(s) == 0.0 else 0.0


func hi(s: int) -> float:
	return 6.0 - CHAMFER if _cu(s) == 6.0 else 6.0


# Balkon/cumba aralığını köşe pahından uzak tut.
func ua(s: int, u: float) -> float:
	return maxf(u, CHAMFER + 0.25) if _cu(s) == 0.0 else u


func ub(s: int, u: float) -> float:
	return minf(u, 6.0 - CHAMFER - 0.25) if _cu(s) == 6.0 else u


# facade_life: klima/çiçeklik konmayacak aralık (cumba + köşe).
func no_zone(s: int, u0: float, u1: float) -> Vector2:
	var cu: float = _cu(s)
	if cu < 0.0:
		return Vector2(u0, u1)
	var z0: float = 0.0 if cu == 0.0 else 6.0 - CHAMFER - 0.4
	var z1: float = CHAMFER + 0.4 if cu == 0.0 else 6.0
	if u0 > u1:
		return Vector2(z0, z1)
	return Vector2(minf(u0, z0), maxf(u1, z1))


func _pc(y: float) -> Vector3:
	return Vector3(b._x0 + (0.0 if cs == 0 else 6.0), y, b._z0 + (0.0 if cz == 2 else 6.0))


func _pa(y: float) -> Vector3:              # pahın doğu/batı cephesindeki ucu
	return _pc(y) + Vector3(0, 0, CHAMFER if cz == 2 else -CHAMFER)


func _pb(y: float) -> Vector3:              # pahın kuzey/güney cephesindeki ucu
	return _pc(y) + Vector3(CHAMFER if cs == 0 else -CHAMFER, 0, 0)


func _dn() -> Vector3:
	return Vector3(-1.0 if cs == 0 else 1.0, 0.0, -1.0 if cz == 2 else 1.0).normalized()


func in_cut(x: float, z: float) -> bool:
	if not on:
		return false
	var p: Vector3 = _pc(0.0)
	return absf(x - p.x) + absf(z - p.z) < CHAMFER + 0.8


# Ana duvar: köşe yoksa düz; varsa zemin kat tam, üst katlar kısaltılmış + köşegen yüz.
func wall(st: SurfaceTool, s: int, y1: float, col: Color, gh: float) -> void:
	if _cu(s) < 0.0:
		b._fq(st, s, 0.0, 6.0, 0.0, 0.0, y1, col)
		return
	b._fq(st, s, 0.0, 6.0, 0.0, 0.0, gh, col)
	b._fq(st, s, lo(s), hi(s), 0.0, gh, y1, col)
	if s == cz:
		b._q(st, _pa(gh), _pb(gh), _pb(y1), _pa(y1), _dn(), col)


# Çatı/teras: köşesi kesik beşgen.
func top(st: SurfaceTool, y: float, col: Color) -> void:
	var x0: float = b._x0
	var z0: float = b._z0
	var pts: Array = [Vector3(x0, y, z0), Vector3(x0 + 6.0, y, z0), Vector3(x0 + 6.0, y, z0 + 6.0), Vector3(x0, y, z0 + 6.0)]
	var p: Vector3 = _pc(y)
	var poly: Array = []
	for i in 4:
		var v: Vector3 = pts[i]
		if on and v.is_equal_approx(p):
			var pv: Vector3 = pts[(i + 3) % 4]
			var nx: Vector3 = pts[(i + 1) % 4]
			poly.append(p + (pv - p).normalized() * CHAMFER)
			poly.append(p + (nx - p).normalized() * CHAMFER)
		else:
			poly.append(v)
	var c2: Color = Color(col.r, col.g, col.b, 1.0)
	var p0: Vector3 = poly[0]
	for i in range(1, poly.size() - 1):
		var p1: Vector3 = poly[i]
		var p2: Vector3 = poly[i + 1]
		b._tri(st, p0, p1, p2, Vector3.UP, c2)


# Parapetin köşegen parçası (iç yüz + üst kapak).
func parapet_diag(st: SurfaceTool, h: float, inner: Color) -> void:
	if not on:
		return
	var off: Vector3 = -_dn() * 0.2
	b._q(st, _pa(h - 0.4) + off, _pb(h - 0.4) + off, _pb(h) + off, _pa(h) + off, -_dn(), inner)
	b._q(st, _pa(h), _pb(h), _pb(h) + off, _pa(h) + off, Vector3.UP, inner)


# Her katta köşeyi dolduran üçgen balkon + iki yanda demir korkuluk, en üstte saçak.
func corner_balconies(sd: SurfaceTool, gh: float, fh: float, n: int, slab: Color) -> void:
	if not on:
		return
	var under: Color = b._dk(slab, 0.7)
	for i in n + 1:
		var yb: float = gh + float(i) * fh
		var th: float = 0.15 if i < n else 0.12
		b._tri(sd, _pc(yb + th), _pa(yb + th), _pb(yb + th), Vector3.UP, slab)
		b._tri(sd, _pc(yb), _pa(yb), _pb(yb), Vector3.DOWN, under)
		b._q(sd, _pc(yb), _pa(yb), _pa(yb + th), _pc(yb + th), NRM[cs], b._dk(slab, 0.88))
		b._q(sd, _pc(yb), _pb(yb), _pb(yb + th), _pc(yb + th), NRM[cz], b._dk(slab, 0.88))
		if i == n:
			break                               # son kat: yalnız saçak
		for s in [cs, cz]:
			var si: int = s
			var c0: float = 0.02 if _cu(si) == 0.0 else 6.0 - CHAMFER
			var c1: float = CHAMFER if _cu(si) == 0.0 else 5.98
			b._rail(sd, si, c0, c1, 0.0, yb + th, yb + 1.1)


# --- kalkan duvarına boyalı reklam ---
func ads_begin() -> void:
	ads.clear()


func _col(v, def: Color) -> Color:
	if v is String:
		return Color.from_string(String(v), def)
	return def


# s = komşuya bakan kenar; y0w..y1w = komşunun üstünde kalan sağır duvar aralığı.
func maybe_ad(st: SurfaceTool, tx: int, ty: int, s: int, y0w: float, y1w: float) -> void:
	if not ENABLED or _ads_data.is_empty() or y1w - y0w < 6.0:
		return
	if b.city._hash(tx * 3 + s * 17 + 5, ty * 7 + 11) > AD_P:
		return
	var top_y: float = y1w - 0.9
	var bot: float = maxf(y0w + 0.9, top_y - 5.0)
	if top_y - bot < 3.6:
		return
	var di: int = int(b.city._hash(tx + s * 3, ty * 3 + 1) * 997.0) % _ads_data.size()
	var e = _ads_data[di]
	if not (e is Dictionary):
		return
	var ad: Dictionary = e
	var bg: Color = _col(ad.get("renk", ""), Color(0.75, 0.2, 0.18))
	var fg: Color = _col(ad.get("yazi_renk", ""), Color.WHITE)
	if bool(ad.get("soluk", false)) or b.city._hash(tx + 7, ty + s) < 0.3:
		bg = bg.lerp(Color(0.82, 0.8, 0.74), 0.4)          # yıllardır güneş yemiş boya
		fg = fg.lerp(Color(0.82, 0.8, 0.74), 0.25)
	var frame: Color = Color(0.9, 0.88, 0.83, 1.0)
	b._fq(st, s, 0.45, 5.55, 0.03, bot - 0.15, top_y + 0.15, frame)
	b._fq(st, s, 0.6, 5.4, 0.05, bot, top_y, Color(bg.r, bg.g, bg.b, 1.0))
	var band: Color = b._dk(bg, 0.72)
	b._fq(st, s, 0.6, 5.4, 0.06, bot, bot + 0.75, Color(band.r, band.g, band.b, 1.0))
	var brand: String = String(ad.get("marka", ""))
	var slogan: String = String(ad.get("slogan", ""))
	var mid: float = (bot + 0.75 + top_y) * 0.5 + 0.2
	# yazı boyu: 4.6 m genişliğe sığsın (Inter Bold ≈ 0.6 em/harf)
	var px1: float = minf(0.014, 4.5 / (maxf(float(brand.length()), 1.0) * 96.0 * 0.62))
	var px2: float = minf(0.0045, 4.6 / (maxf(float(slogan.length()), 1.0) * 96.0 * 0.55))
	ads.append([b._p(s, 3.0, 0.1, mid), NRM[s], brand, px1, fg])
	ads.append([b._p(s, 3.0, 0.1, bot + 0.38), NRM[s], slogan, px2, Color(1, 1, 1).lerp(fg, 0.3)])


# Parça (chunk) kurulunca yazıları o parçanın altına ekle: parça silinince birlikte gider.
func make_labels(parent: Node3D) -> void:
	for e in ads:
		var a: Array = e
		var l: Label3D = Label3D.new()
		l.font = FONT
		l.font_size = 96
		l.text = String(a[2])
		l.pixel_size = float(a[3])
		l.modulate = a[4]
		l.outline_size = 0
		l.shaded = true
		l.double_sided = false
		l.visibility_range_end = 260.0
		var nrm: Vector3 = a[1]
		var pos: Vector3 = a[0]
		l.transform = Transform3D(Basis.looking_at(-nrm, Vector3.UP), pos)
		parent.add_child(l)
	ads.clear()
