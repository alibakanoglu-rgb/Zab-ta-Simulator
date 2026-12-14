extends RefCounted
# v465: yuvarlak, düzensiz ağaç tacı. Park (city3d) ve refüj (medians3d) ağaçlarının kutu taçlarının yerine
# geçer; yumuşak normaller + tohumlu düzensizlik. Yaprak dokusu, mevsim ve rüzgâr city.gdshader'da (UV2 işareti çağıranda).
# Kapatma: ENABLED = false → eski kutu taçlar.
const ENABLED: bool = true
const DILIM: int = 7
const ENLEM: Array = [-1.5707963, -0.62, 0.12, 0.8, 1.5707963]


static func _h(a: int, b: int) -> float:
	return fposmod(sin(float(a) * 12.9898 + float(b) * 78.233) * 43758.5453, 1.0)


# c: taç merkezi, rx yatay / ry düşey yarıçap, col renk, tohum: biçim
static func topak(st: SurfaceTool, c: Vector3, rx: float, ry: float, col: Color, tohum: int) -> void:
	var rows: Array = []
	var nrows: Array = []
	var don: float = _h(tohum, 3) * TAU
	for j in ENLEM.size():
		var la: float = ENLEM[j]
		var row: Array = []
		var nrow: Array = []
		for i in DILIM:
			var an: float = TAU * float(i) / float(DILIM) + don
			var jit: float = 1.0
			if j > 0 and j < ENLEM.size() - 1:
				jit = 0.78 + 0.4 * _h(tohum * 7 + i, j * 13 + tohum)
			var d: Vector3 = Vector3(cos(an) * cos(la) * jit, sin(la) * (0.9 + 0.2 * _h(tohum + i, j)), sin(an) * cos(la) * jit)
			row.append(c + Vector3(d.x * rx, d.y * ry, d.z * rx))
			nrow.append(Vector3(d.x / rx, d.y / ry, d.z / rx).normalized())
		rows.append(row)
		nrows.append(nrow)
	for j in ENLEM.size() - 1:
		for i in DILIM:
			var i2: int = (i + 1) % DILIM
			var p: Array = [rows[j][i], rows[j][i2], rows[j + 1][i2], rows[j + 1][i]]
			var n: Array = [nrows[j][i], nrows[j][i2], nrows[j + 1][i2], nrows[j + 1][i]]
			_ucgen(st, c, p, n, [0, 1, 2], col)
			_ucgen(st, c, p, n, [0, 2, 3], col)


# Godot ön yüzü saat yönünde: dışa bakan normale göre gerekirse sırayı çevirir. Alt yüzler biraz koyu (taç içi gölgesi).
static func _ucgen(st: SurfaceTool, c: Vector3, p: Array, n: Array, ix: Array, col: Color) -> void:
	var a: Vector3 = p[ix[0]]
	var b: Vector3 = p[ix[1]]
	var d: Vector3 = p[ix[2]]
	var sira: Array = [ix[0], ix[1], ix[2]]
	if (b - a).cross(d - a).dot((a + b + d) / 3.0 - c) > 0.0:
		sira = [ix[0], ix[2], ix[1]]
	for k in sira:
		var nk: Vector3 = n[k]
		var sh: float = 0.7 + 0.3 * (nk.y * 0.5 + 0.5)
		st.set_color(Color(col.r * sh, col.g * sh, col.b * sh, col.a))
		st.set_normal(nk)
		st.add_vertex(p[k])
