extends RefCounted
# Yaya tipleri (npc_lines.json "tipler" sırası, yayanın row değeri): her tipe gövde + aksesuar mesh'i.
# 0 hödük: kasket + bıyık · 1 afacan: ters kep, küçük boy · 2 teyze: başörtüsü, uzun etek, poşet
# 3 amca: kasket, yelek, baston · 4 genç: sırt çantası · 5 turist: güneş şapkası, fotoğraf makinesi
# 6 asosyal: kulaklık, kapüşon · 7 esnaf: beyaz önlük · 8 simitçi (esnafların üçte biri): önlük + başta simit tablası
# Malzeme kodları people.gdshader'da: 0.6 koyu, 0.7 beyaz, 0.8 kahve, 0.9 kişiye göre renk.
# Sorun çıkarsa: ENABLED = false → herkes eski düz yaya modeliyle çizilir.

const ENABLED: bool = true
const PeopleMesh = preload("res://world3d/people_mesh.gd")
const VARIANTS: int = 9
const DARK: float = 0.6
const WHITE: float = 0.7
const BROWN: float = 0.8
const TINT: float = 0.9


static func variant_of(row: int, i: int) -> int:
	if not ENABLED:
		return 0
	var t: int = row % 8
	if t == 7 and i % 3 == 0:
		return 8
	return t


static func scale_of(v: int) -> float:
	return 0.74 if ENABLED and v == 1 else 1.0


static func _b(st: SurfaceTool, c: Vector3, s: Vector3, mat: float, limb: int = 0) -> void:
	PeopleMesh._box(st, c, s, mat, limb)


static func _kasket(st: SurfaceTool, mat: float) -> void:
	_b(st, Vector3(0.0, 1.77, 0.0), Vector3(0.25, 0.05, 0.27), mat)
	_b(st, Vector3(0.0, 1.755, -0.16), Vector3(0.21, 0.02, 0.09), mat)


static func build(v: int) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	PeopleMesh.add_body(st)
	if ENABLED:
		match v:
			0:  # hödük
				_kasket(st, DARK)
				_b(st, Vector3(0.0, 1.537, -0.128), Vector3(0.11, 0.025, 0.02), PeopleMesh.HAIR)      # bıyık
			1:  # afacan: ters kep
				_b(st, Vector3(0.0, 1.775, 0.01), Vector3(0.24, 0.07, 0.26), TINT)
				_b(st, Vector3(0.0, 1.76, 0.17), Vector3(0.18, 0.02, 0.1), TINT)
			2:  # teyze
				_b(st, Vector3(0.0, 1.68, 0.03), Vector3(0.26, 0.3, 0.24), TINT)                     # başörtüsü
				_b(st, Vector3(0.0, 1.42, 0.05), Vector3(0.34, 0.1, 0.28), TINT)                     # omuz örtüsü
				_b(st, Vector3(0.0, 0.7, 0.0), Vector3(0.45, 0.42, 0.29), PeopleMesh.PANTS)          # etek üstü
				_b(st, Vector3(0.0, 0.32, 0.0), Vector3(0.5, 0.42, 0.36), PeopleMesh.PANTS)          # etek altı
				_b(st, Vector3(0.3, 0.7, 0.0), Vector3(0.17, 0.24, 0.08), WHITE, 4)                  # pazar poşeti (sağ kolla sallanır)
			3:  # amca
				_kasket(st, BROWN)
				_b(st, Vector3(0.0, 1.16, 0.0), Vector3(0.46, 0.5, 0.27), BROWN)                     # yelek
				_b(st, Vector3(0.31, 0.46, -0.04), Vector3(0.04, 0.84, 0.04), BROWN, 4)               # baston
			4:  # genç: sırt çantası
				_b(st, Vector3(0.0, 1.14, 0.19), Vector3(0.34, 0.42, 0.14), TINT)
				for sx in [-0.13, 0.13]:
					_b(st, Vector3(float(sx), 1.2, -0.13), Vector3(0.04, 0.4, 0.02), DARK)           # askılar
			5:  # turist
				_b(st, Vector3(0.0, 1.765, 0.0), Vector3(0.42, 0.02, 0.42), WHITE)                   # şapka kenarı
				_b(st, Vector3(0.0, 1.81, 0.0), Vector3(0.24, 0.09, 0.26), WHITE)
				_b(st, Vector3(0.0, 1.14, -0.155), Vector3(0.15, 0.1, 0.07), DARK)                   # fotoğraf makinesi
				_b(st, Vector3(0.0, 1.14, -0.195), Vector3(0.05, 0.05, 0.03), WHITE)                 # objektif camı
			6:  # asosyal
				_b(st, Vector3(0.0, 1.775, 0.0), Vector3(0.25, 0.03, 0.05), DARK)                    # kulaklık bandı
				for sx2 in [-0.125, 0.125]:
					_b(st, Vector3(float(sx2), 1.62, 0.0), Vector3(0.05, 0.1, 0.09), DARK)
				_b(st, Vector3(0.0, 1.47, 0.14), Vector3(0.3, 0.13, 0.08), PeopleMesh.SHIRT)         # kapüşon
			7, 8:  # esnaf / simitçi
				_b(st, Vector3(0.0, 0.98, -0.135), Vector3(0.4, 0.72, 0.02), WHITE)                  # önlük
				if v == 8:
					_b(st, Vector3(0.0, 1.8, 0.0), Vector3(0.62, 0.04, 0.62), WHITE)                 # bezli tabla
					for k in 6:
						var a: float = float(k) * TAU / 6.0
						_b(st, Vector3(cos(a) * 0.19, 1.845, sin(a) * 0.19), Vector3(0.13, 0.05, 0.13), BROWN)   # simitler
					_b(st, Vector3(0.0, 1.85, 0.0), Vector3(0.12, 0.06, 0.12), BROWN)
	return st.commit()
