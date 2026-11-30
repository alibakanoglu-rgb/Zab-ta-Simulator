extends RefCounted
# H4 (v34): Sokak zemini ayrıntıları. city3d.gd sokak/yol karoları için çağırır; her şey ayrıntı
# mesh'ine (sd) gider (150 m ötesi çizilmez, gölgesiz).
# - tarihi yarımada ve Beyoğlu ara sokaklarında arnavut kaldırımı (köşe alfası 0.97 → city.gdshader)
# - kaldırım kenarında granit bordür taşı (+16 cm) ve yaya geçidi hizasında rampa izi
# - rögar kapakları, bordür dibinde yağmur ızgaraları, yol kenarında park çizgileri
# KAPATMA: ENABLED = false → eski düz zemin ve kaldırım.

const ENABLED: bool = true
const A_COBBLE: float = 0.97
const STREET: int = 1
const ROAD: int = 5
const IRON: Color = Color(0.17, 0.17, 0.18)
const CURB: Color = Color(0.74, 0.73, 0.71)
const CURB_SIDE: Color = Color(0.63, 0.62, 0.6)

var city                    # city3d.gd


func _init(c) -> void:
	city = c


# Bu karo arnavut kaldırımı mı (zemin rengine alfa olarak işlenir).
func cobble(t: int, sty: int) -> bool:
	return ENABLED and t == STREET and (sty == 0 or sty == 1)


func _q(sd: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	sd.set_color(col)
	sd.set_normal(Vector3.UP)
	sd.add_vertex(a)
	sd.add_vertex(b)
	sd.add_vertex(c)
	sd.add_vertex(a)
	sd.add_vertex(c)
	sd.add_vertex(d)


# Yere yatık dörtgen (x0..x1, z0..z1) y yüksekliğinde.
func _flat(sd: SurfaceTool, x0: float, z0: float, x1: float, z1: float, y: float, col: Color) -> void:
	_q(sd, Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), col)


# Kaldırımın yola bakan kenarına bordür taşı. s = binanın olduğu kenar (city3d sırası).
func curb(sd: SurfaceTool, x0: float, z0: float, x1: float, z1: float, s: int) -> void:
	var w: float = 0.16
	match s:
		0:
			city._box(sd, x1 - w, z0, x1, z1, 0.0, 0.16, CURB, CURB_SIDE)
		1:
			city._box(sd, x0, z0, x0 + w, z1, 0.0, 0.16, CURB, CURB_SIDE)
		2:
			city._box(sd, x0, z1 - w, x1, z1, 0.0, 0.16, CURB, CURB_SIDE)
		_:
			city._box(sd, x0, z0, x1, z0 + w, 0.0, 0.16, CURB, CURB_SIDE)


# Sokak/yol karosunun zemin ayrıntıları.
func tile(sd: SurfaceTool, tx: int, ty: int, t: int) -> void:
	if not ENABLED:
		return
	var x0: float = float(tx) * 6.0
	var z0: float = float(ty) * 6.0
	var hh: float = city._hash(tx + 57, ty + 19)
	# rögar kapağı: sekizgen demir kapak + iki çizgi
	if hh > 0.8:
		var cx: float = x0 + 1.8 + city._hash(tx, ty + 3) * 2.4
		var cz: float = z0 + 1.8 + city._hash(tx + 3, ty) * 2.4
		var r: float = 0.36
		for i in 8:
			var a0: float = float(i) * TAU / 8.0
			var a1: float = float(i + 1) * TAU / 8.0
			sd.set_color(IRON)
			sd.set_normal(Vector3.UP)
			sd.add_vertex(Vector3(cx, 0.018, cz))
			sd.add_vertex(Vector3(cx + cos(a0) * r, 0.018, cz + sin(a0) * r))
			sd.add_vertex(Vector3(cx + cos(a1) * r, 0.018, cz + sin(a1) * r))
		_flat(sd, cx - 0.3, cz - 0.03, cx + 0.3, cz + 0.03, 0.022, Color(0.28, 0.28, 0.29))
		_flat(sd, cx - 0.03, cz - 0.3, cx + 0.03, cz + 0.3, 0.022, Color(0.28, 0.28, 0.29))
	# bina tarafındaki kaldırım boyunca: yağmur ızgarası ve park çizgileri
	var nb: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
	for s in 4:
		var nv: Vector2i = nb[s]
		if not city._is_build(city.t_at(tx + nv.x, ty + nv.y)):
			continue
		var e: float = 1.4                                   # kaldırım genişliği (city3d ile aynı)
		if hh < 0.35:
			# ızgara: bordür dibinde 0.8 x 0.35 m koyu kafes
			var u: float = 1.0 + city._hash(tx + s, ty) * 3.6
			_grate(sd, x0, z0, s, u, e)
		if t == ROAD and city._hash(tx + 7, ty + s) > 0.55:
			# park çizgileri: kaldırımdan dik, 2.5 m arayla beyaz çizgiler
			var lc: Color = Color(0.88, 0.87, 0.8)
			for k in 3:
				var u2: float = 0.4 + float(k) * 2.5
				match s:
					0:
						_flat(sd, x0 + e, z0 + u2, x0 + e + 2.0, z0 + u2 + 0.1, 0.012, lc)
					1:
						_flat(sd, x0 + 6.0 - e - 2.0, z0 + u2, x0 + 6.0 - e, z0 + u2 + 0.1, 0.012, lc)
					2:
						_flat(sd, x0 + u2, z0 + e, x0 + u2 + 0.1, z0 + e + 2.0, 0.012, lc)
					_:
						_flat(sd, x0 + u2, z0 + 6.0 - e - 2.0, x0 + u2 + 0.1, z0 + 6.0 - e, 0.012, lc)


func _grate(sd: SurfaceTool, x0: float, z0: float, s: int, u: float, e: float) -> void:
	var a: float = 0.0
	var b: float = 0.0
	var c: float = 0.0
	var d: float = 0.0
	match s:
		0:
			a = x0 + e
			b = z0 + u
			c = x0 + e + 0.35
			d = z0 + u + 0.8
		1:
			a = x0 + 6.0 - e - 0.35
			b = z0 + u
			c = x0 + 6.0 - e
			d = z0 + u + 0.8
		2:
			a = x0 + u
			b = z0 + e
			c = x0 + u + 0.8
			d = z0 + e + 0.35
		_:
			a = x0 + u
			b = z0 + 6.0 - e - 0.35
			c = x0 + u + 0.8
			d = z0 + 6.0 - e
	_flat(sd, a, b, c, d, 0.014, IRON)
	# kafes çubukları (açık gri)
	var long_x: bool = s >= 2
	for i in 4:
		var f: float = 0.15 + float(i) * 0.2
		if long_x:
			var xx: float = a + (c - a) * f
			_flat(sd, xx, b + 0.03, xx + 0.04, d - 0.03, 0.017, Color(0.36, 0.36, 0.37))
		else:
			var zz: float = b + (d - b) * f
			_flat(sd, a + 0.03, zz, c - 0.03, zz + 0.04, 0.017, Color(0.36, 0.36, 0.37))
