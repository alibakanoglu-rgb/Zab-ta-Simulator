extends RefCounted
# v97 Ö3-2: Sokak babaları (bollard) — art/referans GOZLEM.md 2. madde. Eski semtlerde kaldırımın bordür kenarında
# 1.5 m arayla dizilmiş, araçların kaldırıma çıkmasını önleyen babalar:
#  - tarihi yarımada / Balat: kubbe başlı beton baba (bazısı eski, yosun-kir lekeli),
#  - Beyoğlu: beton ya da siyah dökme demir baba (halka bantlı, topuzlu),
#  - Kadıköy/Moda: siyah demir baba; Ege kasabası ve güney apartmanlarında seyrek beton.
# street_furniture3d.strip her kaldırım şeridi için çağırır; şeritteki ana eşyanın (büfe, çay ocağı, motor,
# direk) önü boş bırakılır, durak ve bariyer olan şeritte baba yok. Ayrıntı mesh'ine (sd: 150 m, gölgesiz) gider.
# Babalar çarpışmaya kaydedilmez (yürürken içinden geçilir; geçitlere engel olmasın).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const T_ROAD: int = 5
const P_STREET: Array = [0.8, 0.7, 0.6, 0.0, 0.3, 0.15]   # semt stili → dar sokakta olasılık
const P_ROAD: Array = [0.45, 0.4, 0.35, 0.0, 0.1, 0.05]    # caddede
const UPOS: Array = [0.75, 2.25, 3.75, 5.25]
const C: float = 1.15                                      # bordürden 0.25 m içeride
const WALK_Y: float = 0.15


static func strip(sf, sd: SurfaceTool, tx: int, ty: int, t: int, sty: int, kind: String, u0: float, lamp: bool) -> void:
	if not ENABLED:
		return
	var si: int = clampi(sty, 0, 5)
	var p: float = float(P_ROAD[si]) if t == T_ROAD else float(P_STREET[si])
	var city = sf.city
	if city._hash(tx * 3 + 17, ty * 5 + sf._s * 11) >= p:
		return
	if kind == "durak" or kind == "bariyer":
		return
	var b0: float = 99.0
	var b1: float = -99.0
	match kind:
		"bufe", "cay", "motor", "atm":
			b0 = u0 - 0.3
			b1 = u0 + 2.1
		"direk":
			var pu: float = 3.7 if lamp else 3.0
			b0 = pu - 0.45
			b1 = pu + 0.45
		"arac":
			if t != T_ROAD:
				b0 = u0 - 0.3                              # dar sokakta araba yerine motor çıkabilir
				b1 = u0 + 2.1
	# tip: 0 beton kubbe, 1 demir
	var iron_p: float = 0.0
	match si:
		1:
			iron_p = 0.45
		2:
			iron_p = 0.85
	var iron: bool = city._hash(tx + 41, ty * 3 + 7) < iron_p
	var base: Color = Color(0.68, 0.67, 0.64) * (0.92 + 0.12 * city._hash(tx * 7, ty + 3))
	base.a = 1.0
	for u in UPOS:
		var uf: float = u
		if uf > b0 and uf < b1:
			continue
		if lamp and absf(uf - 3.0) < 0.4:
			continue
		var w: Vector2 = sf._w(C, uf)
		if iron:
			_iron(city, sd, w)
		else:
			_concrete(city, sd, w, base, city._hash(int(w.x * 3.0), int(w.y * 3.0)))


# Kubbe başlı beton baba: kare gövde + dört yüzlü tepe; bazısının dibi kirli, nadiren biri yamuk/kırık değil, eksik.
static func _concrete(city, sd: SurfaceTool, w: Vector2, col: Color, r: float) -> void:
	if r < 0.06:
		return                                               # biri sökülmüş (dibinde küçük kaide kalmış)
	var hw: float = 0.13
	var y1: float = WALK_Y + 0.5
	var dirt: Color = Color(col.r * 0.72, col.g * 0.7, col.b * 0.66, 1.0)
	city._box(sd, w.x - hw - 0.02, w.y - hw - 0.02, w.x + hw + 0.02, w.y + hw + 0.02, WALK_Y, WALK_Y + 0.08, dirt, dirt)
	city._box(sd, w.x - hw, w.y - hw, w.x + hw, w.y + hw, WALK_Y + 0.08, y1, col, col if r > 0.3 else dirt)
	var top: Vector3 = Vector3(w.x, y1 + 0.16, w.y)
	var a: Vector3 = Vector3(w.x - hw, y1, w.y - hw)
	var b: Vector3 = Vector3(w.x + hw, y1, w.y - hw)
	var c: Vector3 = Vector3(w.x + hw, y1, w.y + hw)
	var d: Vector3 = Vector3(w.x - hw, y1, w.y + hw)
	var lt: Color = Color(minf(col.r * 1.06, 1.0), minf(col.g * 1.06, 1.0), minf(col.b * 1.06, 1.0), 1.0)
	city._quad(sd, a, b, top, top, Vector3(0, 0.7, -0.7), lt)
	city._quad(sd, b, c, top, top, Vector3(0.7, 0.7, 0), col)
	city._quad(sd, c, d, top, top, Vector3(0, 0.7, 0.7), col)
	city._quad(sd, d, a, top, top, Vector3(-0.7, 0.7, 0), lt)


# Siyah dökme demir baba: ince gövde, iki halka bant, topuz.
static func _iron(city, sd: SurfaceTool, w: Vector2) -> void:
	var col: Color = Color(0.11, 0.11, 0.12)
	var ring: Color = Color(0.2, 0.2, 0.21)
	var hw: float = 0.065
	city._box(sd, w.x - 0.1, w.y - 0.1, w.x + 0.1, w.y + 0.1, WALK_Y, WALK_Y + 0.06, col, col)
	city._box(sd, w.x - hw, w.y - hw, w.x + hw, w.y + hw, WALK_Y + 0.06, WALK_Y + 0.78, col, col)
	for y in [0.55, 0.68]:
		var yf: float = y
		city._box(sd, w.x - hw - 0.015, w.y - hw - 0.015, w.x + hw + 0.015, w.y + hw + 0.015, WALK_Y + yf, WALK_Y + yf + 0.035, ring, ring)
	city._box(sd, w.x - 0.05, w.y - 0.05, w.x + 0.05, w.y + 0.05, WALK_Y + 0.78, WALK_Y + 0.86, ring, col)
