extends RefCounted
# Yaya modeli: kutulardan oluşan 1.75 m'lik insan. Köşe rengi shader'a "hangi parça" bilgisini taşır
# (COLOR.r = malzeme, COLOR.g = sallanan uzuv). Yüz -Z yönüne bakar, ayaklar y=0'da.

const SKIN: float = 0.0
const SHIRT: float = 0.1
const PANTS: float = 0.2
const HAIR: float = 0.3
const SHOES: float = 0.4
const EYES: float = 0.5


static func _box(st: SurfaceTool, c: Vector3, s: Vector3, mat: float, limb: int) -> void:
	var col: Color = Color(mat, float(limb) / 10.0, 0.0, 1.0)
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


static func build() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	add_body(st)
	return st.commit()


# Gövdeyi verilen SurfaceTool'a ekler (tip varyantları üstüne aksesuar koyar: people_types.gd).
static func add_body(st: SurfaceTool) -> void:
	for side in [-1.0, 1.0]:
		var sx: float = side
		var leg: int = 1 if sx < 0.0 else 2
		var arm: int = 3 if sx < 0.0 else 4
		_box(st, Vector3(0.1 * sx, 0.47, 0.0), Vector3(0.15, 0.78, 0.17), PANTS, leg)          # bacak
		_box(st, Vector3(0.1 * sx, 0.05, -0.03), Vector3(0.15, 0.1, 0.26), SHOES, leg)         # ayakkabı
		_box(st, Vector3(0.28 * sx, 1.18, 0.0), Vector3(0.11, 0.46, 0.13), SHIRT, arm)        # kol (kollu)
		_box(st, Vector3(0.28 * sx, 0.88, 0.0), Vector3(0.09, 0.16, 0.1), SKIN, arm)          # el
	_box(st, Vector3(0.0, 1.12, 0.0), Vector3(0.44, 0.58, 0.25), SHIRT, 0)                   # gövde
	_box(st, Vector3(0.0, 0.88, 0.0), Vector3(0.42, 0.1, 0.24), PANTS, 0)                    # kemer/kalça
	_box(st, Vector3(0.0, 1.46, 0.0), Vector3(0.1, 0.08, 0.1), SKIN, 0)                      # boyun
	_box(st, Vector3(0.0, 1.61, 0.0), Vector3(0.21, 0.25, 0.23), SKIN, 0)                    # baş
	_box(st, Vector3(0.0, 1.75, 0.02), Vector3(0.23, 0.06, 0.25), HAIR, 0)                   # saç üstü
	_box(st, Vector3(0.0, 1.66, 0.1), Vector3(0.23, 0.16, 0.05), HAIR, 0)                    # ense
	for ex in [-0.05, 0.05]:
		_box(st, Vector3(ex, 1.63, -0.117), Vector3(0.035, 0.03, 0.01), EYES, 0)            # gözler
	_box(st, Vector3(0.0, 1.57, -0.125), Vector3(0.04, 0.05, 0.03), SKIN, 0)                # burun
