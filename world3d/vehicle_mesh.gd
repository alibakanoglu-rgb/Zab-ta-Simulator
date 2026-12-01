extends RefCounted
# Araç modelleri (metre, ön -Z, zemin y=0). Köşe rengi:
#   a = 0   → gövde rengi (MultiMesh INSTANCE_CUSTOM'dan, araba başına farklı)
#   a = 0.5 → sabit renk (rgb)
#   a = 1   → sabit renk + parlıyor (far, tabela, gece ışığı)
# Konsept çizimleri: art/concept/araclar/ (taksi, dolmuş, otobüs, klasik sedan, zabıta pikabı, tramvay, vapur).

const BODY: Color = Color(0, 0, 0, 0)
const GLASS: Color = Color(0.16, 0.22, 0.28, 0.5)
const TIRE: Color = Color(0.05, 0.05, 0.05, 0.5)
const RIM: Color = Color(0.62, 0.63, 0.65, 0.5)
const TRIM: Color = Color(0.1, 0.1, 0.11, 0.5)
const HEAD: Color = Color(1.0, 0.95, 0.8, 1.0)
const TAIL: Color = Color(0.85, 0.08, 0.06, 1.0)
const WHITE: Color = Color(0.95, 0.95, 0.94, 0.5)


static func box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h: Vector3 = s * 0.5
	var faces: Array = [
		[Vector3(0, 0, -1), Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1)],
		[Vector3(0, 0, 1), Vector3(1, -1, 1), Vector3(-1, -1, 1), Vector3(-1, 1, 1), Vector3(1, 1, 1)],
		[Vector3(-1, 0, 0), Vector3(-1, -1, 1), Vector3(-1, -1, -1), Vector3(-1, 1, -1), Vector3(-1, 1, 1)],
		[Vector3(1, 0, 0), Vector3(1, -1, -1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(1, 1, -1)],
		[Vector3(0, 1, 0), Vector3(-1, 1, -1), Vector3(1, 1, -1), Vector3(1, 1, 1), Vector3(-1, 1, 1)],
		[Vector3(0, -1, 0), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, -1, -1), Vector3(-1, -1, -1)]]
	for f in faces:
		var n: Vector3 = f[0]
		var a: Vector3 = c + Vector3(f[1]) * h
		var b: Vector3 = c + Vector3(f[2]) * h
		var d: Vector3 = c + Vector3(f[3]) * h
		var e: Vector3 = c + Vector3(f[4]) * h
		for v in [a, d, b, a, e, d]:
			st.set_color(col)
			st.set_normal(n)
			st.add_vertex(v)


static func _wheels(st: SurfaceTool, half_w: float, zs: Array, r: float) -> void:
	for z in zs:
		for sx in [-1.0, 1.0]:
			var x: float = sx * half_w
			box(st, Vector3(x, r, float(z)), Vector3(0.24, r * 2.0, r * 2.0), TIRE)
			box(st, Vector3(x + sx * 0.125, r, float(z)), Vector3(0.02, r * 1.1, r * 1.1), RIM)


static func _begin() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


# Binek araç (sedan): alt gövde, camlı kabin, tavan, tampon, far, stop, ayna.
static func sedan(taxi: bool = false, classic: bool = false) -> ArrayMesh:
	var st: SurfaceTool = _begin()
	var w: float = 1.76
	var l: float = 4.3
	box(st, Vector3(0, 0.62, 0), Vector3(w, 0.56, l), BODY)                         # alt gövde
	box(st, Vector3(0, 0.98, -1.55), Vector3(w - 0.04, 0.16, 1.2), BODY)            # kaput
	box(st, Vector3(0, 0.98, 1.65), Vector3(w - 0.04, 0.16, 1.0), BODY)             # bagaj
	var cab_l: float = 2.1 if not classic else 2.3
	box(st, Vector3(0, 1.28, 0.1), Vector3(w - 0.14, 0.46, cab_l), GLASS)           # camlar
	box(st, Vector3(0, 1.53, 0.1), Vector3(w - 0.12, 0.06, cab_l - 0.2), BODY)      # tavan
	for z in [-0.95, 0.1, 1.15]:
		box(st, Vector3(0, 1.28, z), Vector3(w - 0.12, 0.46, 0.08), BODY)           # direkler
	var bump: Color = Color(0.72, 0.72, 0.74, 0.5) if classic else TRIM
	box(st, Vector3(0, 0.42, -l / 2.0), Vector3(w + 0.04, 0.2, 0.14), bump)         # ön tampon
	box(st, Vector3(0, 0.42, l / 2.0), Vector3(w + 0.04, 0.2, 0.14), bump)          # arka tampon
	box(st, Vector3(0, 0.72, -l / 2.0 - 0.01), Vector3(0.6, 0.14, 0.04), TRIM)      # ızgara
	for sx in [-0.62, 0.62]:
		box(st, Vector3(sx, 0.74, -l / 2.0 - 0.02), Vector3(0.36, 0.13, 0.04), HEAD)
		box(st, Vector3(sx, 0.78, l / 2.0 + 0.02), Vector3(0.34, 0.12, 0.04), TAIL)
		box(st, Vector3(sx * 1.48, 1.15, -0.95), Vector3(0.14, 0.1, 0.08), BODY)    # ayna
	box(st, Vector3(0, 0.36, 0), Vector3(w + 0.02, 0.1, l - 1.6), TRIM)              # marşpiye
	if taxi:
		box(st, Vector3(0, 1.66, 0.1), Vector3(0.6, 0.18, 0.28), Color(1.0, 0.95, 0.6, 1.0))   # TAKSİ lambası
		for i in 12:
			var z: float = -1.3 + float(i) * 0.24
			var c: Color = Color(0.05, 0.05, 0.05, 0.5) if i % 2 == 0 else WHITE
			for sx in [-1.0, 1.0]:
				box(st, Vector3(sx * (w / 2.0 + 0.005), 0.86, z), Vector3(0.01, 0.1, 0.24), c)
	if classic:
		box(st, Vector3(0, 1.6, 0.1), Vector3(1.3, 0.06, 1.4), Color(0.6, 0.6, 0.62, 0.5))  # port bagaj
	_wheels(st, w / 2.0 - 0.06, [-1.35, 1.35], 0.32)
	return st.commit()


# Dolmuş: yüksek tavanlı minibüs, krem üst + sarı alt şerit, yan camlar, port bagaj.
static func dolmus() -> ArrayMesh:
	var st: SurfaceTool = _begin()
	var w: float = 2.0
	var l: float = 5.4
	box(st, Vector3(0, 0.9, 0.35), Vector3(w, 1.1, l - 0.7), Color(0.95, 0.74, 0.2, 0.5))   # alt sarı
	box(st, Vector3(0, 0.75, -2.35), Vector3(w - 0.04, 0.8, 0.7), Color(0.93, 0.9, 0.78, 0.5))  # kaput
	box(st, Vector3(0, 1.85, 0.35), Vector3(w, 0.8, l - 0.7), GLASS)                          # cam bandı
	box(st, Vector3(0, 2.45, 0.35), Vector3(w, 0.4, l - 0.7), Color(0.93, 0.9, 0.78, 0.5))     # tavan krem
	for i in 5:
		box(st, Vector3(0, 1.85, -1.6 + float(i) * 1.15), Vector3(w + 0.01, 0.8, 0.1), Color(0.93, 0.9, 0.78, 0.5))
	box(st, Vector3(0, 2.72, 0.6), Vector3(1.6, 0.08, 3.0), Color(0.6, 0.6, 0.62, 0.5))       # port bagaj
	box(st, Vector3(0, 0.5, -2.72), Vector3(w + 0.04, 0.22, 0.12), TRIM)
	for sx in [-0.7, 0.7]:
		box(st, Vector3(sx, 0.95, -2.72), Vector3(0.3, 0.16, 0.04), HEAD)
		box(st, Vector3(sx, 1.0, l / 2.0 + 0.02), Vector3(0.16, 0.3, 0.04), TAIL)
	box(st, Vector3(0.4, 1.75, -1.98), Vector3(0.4, 0.2, 0.02), WHITE)                       # güzergâh kartı
	_wheels(st, w / 2.0 - 0.08, [-1.8, 1.7], 0.36)
	return st.commit()


# Belediye otobüsü: beyaz, alt kırmızı şerit, geniş cam bandı, hat tabelası (turuncu LED).
static func bus() -> ArrayMesh:
	var st: SurfaceTool = _begin()
	var w: float = 2.55
	var l: float = 12.0
	box(st, Vector3(0, 0.75, 0), Vector3(w, 0.9, l), Color(0.95, 0.95, 0.94, 0.5))
	box(st, Vector3(0, 0.42, 0), Vector3(w + 0.01, 0.3, l), Color(0.78, 0.1, 0.1, 0.5))       # kırmızı şerit
	box(st, Vector3(0, 1.95, 0), Vector3(w, 1.5, l - 0.2), GLASS)
	box(st, Vector3(0, 2.95, 0), Vector3(w, 0.5, l), Color(0.95, 0.95, 0.94, 0.5))
	for i in 7:
		box(st, Vector3(0, 1.95, -5.0 + float(i) * 1.7), Vector3(w + 0.01, 1.5, 0.12), Color(0.95, 0.95, 0.94, 0.5))
	box(st, Vector3(0, 2.85, -l / 2.0 - 0.01), Vector3(1.8, 0.28, 0.04), Color(1.0, 0.6, 0.1, 1.0))   # hat tabelası
	box(st, Vector3(0, 3.25, 2.0), Vector3(1.8, 0.2, 3.0), Color(0.85, 0.85, 0.85, 0.5))      # klima
	for sx in [-0.95, 0.95]:
		box(st, Vector3(sx, 0.7, -l / 2.0 - 0.02), Vector3(0.36, 0.16, 0.04), HEAD)
		box(st, Vector3(sx, 0.9, l / 2.0 + 0.02), Vector3(0.18, 0.4, 0.04), TAIL)
	_wheels(st, w / 2.0 - 0.1, [-3.6, 3.3], 0.5)
	return st.commit()


# v80 U4b: Körüklü metrobüs (18.5 m): iki gövde, ortada koyu körük, sol ve sağda geniş kapılar, kırmızı alt bant,
# turuncu LED hat tabelası "34". Ön -Z.
static func metrobus() -> ArrayMesh:
	var st: SurfaceTool = _begin()
	var w: float = 2.55
	var white: Color = Color(0.94, 0.94, 0.93, 0.5)
	var red: Color = Color(0.8, 0.12, 0.14, 0.5)
	var bellow: Color = Color(0.13, 0.13, 0.14, 0.5)
	# ön gövde z -9.25..0.3, arka gövde z 1.5..9.25, körük z 0.3..1.5
	for part in [[-9.25, 0.3], [1.5, 9.25]]:
		var z0: float = float(part[0])
		var z1: float = float(part[1])
		var zc: float = (z0 + z1) * 0.5
		var ln: float = z1 - z0
		box(st, Vector3(0, 0.8, zc), Vector3(w, 1.0, ln), white)
		box(st, Vector3(0, 0.45, zc), Vector3(w + 0.01, 0.28, ln), red)
		box(st, Vector3(0, 2.0, zc), Vector3(w, 1.4, ln - 0.1), GLASS)
		box(st, Vector3(0, 2.95, zc), Vector3(w, 0.5, ln), white)
		var n: int = int(ln / 1.6)
		for i in n + 1:
			box(st, Vector3(0, 2.0, z0 + 0.05 + float(i) * (ln - 0.1) / float(n)), Vector3(w + 0.01, 1.4, 0.1), white)
		box(st, Vector3(0, 3.3, zc), Vector3(1.7, 0.22, ln * 0.5), Color(0.82, 0.82, 0.82, 0.5))   # klima
	for i in 6:
		var zb: float = 0.35 + float(i) * 0.22
		box(st, Vector3(0, 1.75, zb), Vector3(w - 0.1, 2.9, 0.12), bellow)                     # körük kıvrımları
	box(st, Vector3(0, 1.75, 0.9), Vector3(w - 0.25, 2.8, 1.2), Color(0.2, 0.2, 0.21, 0.5))
	for sx in [-1.0, 1.0]:
		for zd in [-6.6, -1.6, 4.2]:
			box(st, Vector3(sx * (w * 0.5 + 0.006), 1.5, float(zd)), Vector3(0.01, 2.3, 1.3), Color(0.18, 0.22, 0.26, 0.5))   # kapılar
	box(st, Vector3(0, 2.85, -9.26), Vector3(1.8, 0.28, 0.04), Color(1.0, 0.6, 0.1, 1.0))    # hat tabelası
	box(st, Vector3(0, 1.9, -9.27), Vector3(w - 0.2, 1.3, 0.02), GLASS)                       # ön cam
	for sx2 in [-0.95, 0.95]:
		box(st, Vector3(sx2, 0.7, -9.27), Vector3(0.36, 0.16, 0.04), HEAD)
		box(st, Vector3(sx2, 0.9, 9.27), Vector3(0.18, 0.4, 0.04), TAIL)
	_wheels(st, w / 2.0 - 0.1, [-7.4, -2.2, 6.9], 0.5)
	return st.commit()


# Tramvay: uzun, beyaz-turkuaz modern (T1) ya da kırmızı-krem nostaljik (İstiklal).
static func tram(nostalji: bool) -> ArrayMesh:
	var st: SurfaceTool = _begin()
	var w: float = 2.4 if nostalji else 2.65
	var l: float = 10.0 if nostalji else 30.0
	var body: Color = Color(0.62, 0.1, 0.1, 0.5) if nostalji else Color(0.94, 0.95, 0.96, 0.5)
	var stripe: Color = Color(0.93, 0.86, 0.66, 0.5) if nostalji else Color(0.1, 0.55, 0.6, 0.5)
	box(st, Vector3(0, 0.9, 0), Vector3(w, 1.2, l), body)
	box(st, Vector3(0, 1.55, 0), Vector3(w + 0.01, 0.1, l), stripe)
	box(st, Vector3(0, 2.2, 0), Vector3(w, 1.2, l - 0.2), GLASS)
	box(st, Vector3(0, 3.0, 0), Vector3(w, 0.4, l), body)
	var n: int = 6 if nostalji else 16
	for i in n + 1:
		box(st, Vector3(0, 2.2, -l / 2.0 + 0.1 + float(i) * (l - 0.2) / float(n)), Vector3(w + 0.01, 1.2, 0.12), body)
	box(st, Vector3(0, 3.5, 0), Vector3(0.5, 0.6, 1.2), TRIM)                                   # pantograf
	for sx in [-0.8, 0.8]:
		box(st, Vector3(sx, 0.8, -l / 2.0 - 0.02), Vector3(0.28, 0.2, 0.04), HEAD)
	return st.commit()


# Vapur: siyah alt gövde, beyaz iki kat, camlar, sarı-siyah baca. Su hattı y=0.
static func ferry() -> ArrayMesh:
	var st: SurfaceTool = _begin()
	box(st, Vector3(0, 0.4, 0), Vector3(8.0, 1.6, 34.0), Color(0.08, 0.08, 0.09, 0.5))
	box(st, Vector3(0, 0.0, -17.5), Vector3(5.0, 1.2, 2.0), Color(0.08, 0.08, 0.09, 0.5))      # pruva
	box(st, Vector3(0, 2.1, 0), Vector3(8.0, 1.8, 32.0), WHITE)
	box(st, Vector3(0, 2.2, 0), Vector3(8.02, 0.7, 30.0), GLASS)                               # 1. kat camlar
	box(st, Vector3(0, 3.0, 0), Vector3(8.04, 0.08, 32.0), Color(0.85, 0.65, 0.15, 0.5))       # altın şerit
	box(st, Vector3(0, 4.0, 1.0), Vector3(6.8, 1.6, 24.0), WHITE)
	box(st, Vector3(0, 4.1, 1.0), Vector3(6.82, 0.6, 22.0), GLASS)                             # 2. kat camlar
	box(st, Vector3(0, 5.3, -3.0), Vector3(4.0, 1.2, 4.0), WHITE)                              # köprü üstü
	box(st, Vector3(0, 6.8, 2.0), Vector3(1.6, 2.4, 2.4), Color(0.95, 0.78, 0.15, 0.5))        # baca
	box(st, Vector3(0, 8.1, 2.0), Vector3(1.62, 0.5, 2.42), Color(0.06, 0.06, 0.06, 0.5))
	box(st, Vector3(0, 5.6, -10.0), Vector3(0.16, 4.0, 0.16), Color(0.95, 0.78, 0.15, 0.5))    # direk
	return st.commit()


# v68 U3c araba vapuru: çift başlı, açık araç güvertesi (y 1.25), iki uçta rampa, sancakta köprü üstü ve baca,
# güvertede park etmiş arabalar. Su hattı y=0, pruva -Z. Oyuncu aracı iskele tarafında (x -1.6, z 2) durur.
static func car_ferry() -> ArrayMesh:
	var st: SurfaceTool = _begin()
	var hull: Color = Color(0.12, 0.2, 0.34, 0.5)
	var deck: Color = Color(0.32, 0.33, 0.35, 0.5)
	var yel: Color = Color(0.95, 0.78, 0.15, 0.5)
	var red: Color = Color(0.7, 0.12, 0.1, 0.5)
	box(st, Vector3(0, 0.45, 0), Vector3(9.0, 1.6, 36.0), hull)
	box(st, Vector3(0, -0.2, 0), Vector3(8.6, 0.3, 37.0), red)                                 # su hattı boyası
	box(st, Vector3(0, 1.27, 0), Vector3(8.6, 0.04, 35.6), deck)                               # araç güvertesi
	for lx in [-3.1, 0.0, 3.1]:
		box(st, Vector3(float(lx), 1.3, 0), Vector3(0.1, 0.01, 30.0), yel)                     # şerit çizgileri
	for sx in [-1.0, 1.0]:
		box(st, Vector3(float(sx) * 4.4, 1.75, 0), Vector3(0.2, 1.0, 35.0), WHITE)             # küpeşte duvarı
	for ez in [-1.0, 1.0]:
		box(st, Vector3(0, 1.1, float(ez) * 18.9), Vector3(6.5, 0.12, 2.0), Color(0.5, 0.5, 0.52, 0.5))   # rampa
		box(st, Vector3(0, 1.9, float(ez) * 17.6), Vector3(6.5, 0.08, 0.08), yel)             # rampa zinciri
	# sancakta köprü üstü, yolcu salonu ve baca
	box(st, Vector3(3.6, 2.6, 0), Vector3(1.6, 2.6, 12.0), WHITE)
	box(st, Vector3(3.6, 2.8, 0), Vector3(1.62, 0.6, 11.0), GLASS)
	box(st, Vector3(3.2, 4.4, 0), Vector3(2.4, 1.0, 5.0), WHITE)
	box(st, Vector3(3.2, 4.5, 0), Vector3(2.42, 0.45, 4.6), GLASS)
	box(st, Vector3(3.6, 5.6, 3.5), Vector3(1.2, 1.6, 1.6), yel)
	box(st, Vector3(3.6, 6.5, 3.5), Vector3(1.22, 0.3, 1.62), Color(0.06, 0.06, 0.06, 0.5))
	# park etmiş arabalar (sabit süs; oyuncu aracı iskele tarafında boş şeride girer)
	var cars: Array = [[1.4, -11.0, Color(0.75, 0.1, 0.1, 0.5)], [1.4, -5.0, Color(0.9, 0.9, 0.88, 0.5)],
		[1.4, 7.0, Color(0.15, 0.3, 0.6, 0.5)], [-1.6, -12.0, Color(0.95, 0.78, 0.1, 0.5)], [-1.6, -6.0, Color(0.2, 0.2, 0.22, 0.5)],
		[-1.6, 10.0, Color(0.3, 0.5, 0.3, 0.5)], [1.4, 12.5, Color(0.85, 0.85, 0.8, 0.5)]]
	for c in cars:
		var ca: Array = c
		var cx: float = float(ca[0])
		var cz: float = float(ca[1])
		box(st, Vector3(cx, 1.75, cz), Vector3(1.75, 0.8, 4.2), ca[2])
		box(st, Vector3(cx, 2.4, cz + 0.2), Vector3(1.55, 0.55, 2.3), GLASS)
	return st.commit()


# Zabıta pikabı: beyaz, lacivert yan şerit, turuncu-mavi tepe lambası, brandalı kasa.
static func pickup() -> ArrayMesh:
	var st: SurfaceTool = _begin()
	var white: Color = Color(0.95, 0.95, 0.96, 0.5)
	var w: float = 1.8
	box(st, Vector3(0, 0.7, 0), Vector3(w, 0.6, 4.8), white)
	box(st, Vector3(0, 0.82, 0), Vector3(w + 0.01, 0.14, 4.8), Color(0.1, 0.14, 0.35, 0.5))    # lacivert şerit
	box(st, Vector3(0, 1.3, -0.6), Vector3(w - 0.1, 0.6, 1.6), GLASS)                          # kabin camları
	box(st, Vector3(0, 1.63, -0.6), Vector3(w - 0.08, 0.06, 1.6), white)
	box(st, Vector3(0, 1.3, -0.6 + 0.78), Vector3(w - 0.08, 0.6, 0.06), white)
	box(st, Vector3(0, 1.12, 1.35), Vector3(w - 0.06, 0.25, 2.2), white)                       # kasa kenarı
	box(st, Vector3(0, 1.35, 1.35), Vector3(w - 0.2, 0.3, 2.0), Color(0.16, 0.3, 0.2, 0.5))     # branda
	box(st, Vector3(0, 0.45, -2.42), Vector3(w + 0.04, 0.22, 0.12), TRIM)
	for sx in [-0.62, 0.62]:
		box(st, Vector3(sx, 0.85, -2.42), Vector3(0.34, 0.14, 0.04), HEAD)
		box(st, Vector3(sx, 0.9, 2.42), Vector3(0.14, 0.26, 0.04), TAIL)
	_wheels(st, w / 2.0 - 0.06, [-1.5, 1.5], 0.36)
	return st.commit()
