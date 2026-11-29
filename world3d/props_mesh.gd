extends RefCounted
# Kaldırım işgali eşyaları (devriye.json kinds sırası): sandalye, masa, tezgâh, ürün kasası, tabela.
# Renk kuralı vehicle_mesh.gd ile aynı: alfa 0 = eşyanın kendi rengi (INSTANCE_CUSTOM), 0.5 = sabit.
const VM = preload("res://world3d/vehicle_mesh.gd")

const BODY: Color = Color(0, 0, 0, 0)
const METAL: Color = Color(0.55, 0.56, 0.58, 0.5)
const WOOD: Color = Color(0.52, 0.36, 0.2, 0.5)


static func _st() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


# Plastik bahçe sandalyesi (çay ocağı klasiği).
static func chair() -> ArrayMesh:
	var st: SurfaceTool = _st()
	VM.box(st, Vector3(0, 0.45, 0), Vector3(0.46, 0.05, 0.46), BODY)
	VM.box(st, Vector3(0, 0.72, 0.21), Vector3(0.46, 0.5, 0.05), BODY)
	for x in [-0.2, 0.2]:
		for z in [-0.2, 0.2]:
			VM.box(st, Vector3(x, 0.22, z), Vector3(0.05, 0.45, 0.05), BODY)
	return st.commit()


# Katlanır masa, üstünde çay bardakları.
static func table() -> ArrayMesh:
	var st: SurfaceTool = _st()
	VM.box(st, Vector3(0, 0.72, 0), Vector3(0.8, 0.04, 0.8), BODY)
	VM.box(st, Vector3(0, 0.36, 0), Vector3(0.08, 0.72, 0.08), METAL)
	VM.box(st, Vector3(0, 0.02, 0), Vector3(0.5, 0.04, 0.5), METAL)
	for x in [-0.15, 0.12]:
		VM.box(st, Vector3(x, 0.78, 0.1), Vector3(0.06, 0.09, 0.06), Color(0.75, 0.3, 0.15, 0.5))
	return st.commit()


# Seyyar tezgâh: ahşap tabla, ürün yığınları, renkli tente.
static func stall() -> ArrayMesh:
	var st: SurfaceTool = _st()
	VM.box(st, Vector3(0, 0.85, 0), Vector3(1.8, 0.08, 0.9), WOOD)
	for x in [-0.82, 0.82]:
		for z in [-0.38, 0.38]:
			VM.box(st, Vector3(x, 0.42, z), Vector3(0.06, 0.85, 0.06), WOOD)
			VM.box(st, Vector3(x, 1.55, z), Vector3(0.04, 1.4, 0.04), METAL)
	var fruit: Array = [Color(0.85, 0.2, 0.1, 0.5), Color(0.95, 0.6, 0.1, 0.5), Color(0.4, 0.7, 0.2, 0.5)]
	for i in 3:
		VM.box(st, Vector3(-0.55 + float(i) * 0.55, 0.97, 0.0), Vector3(0.45, 0.16, 0.6), fruit[i])
	VM.box(st, Vector3(0, 2.28, 0), Vector3(2.0, 0.06, 1.2), BODY)              # tente
	VM.box(st, Vector3(0, 2.15, -0.6), Vector3(2.0, 0.25, 0.03), BODY)          # tente saçağı
	return st.commit()


# Üst üste ürün kasaları (manav önü).
static func crates() -> ArrayMesh:
	var st: SurfaceTool = _st()
	for i in 3:
		var y: float = 0.15 + float(i) * 0.3
		VM.box(st, Vector3(float(i % 2) * 0.05, y, 0), Vector3(0.6, 0.28, 0.42), BODY)
	VM.box(st, Vector3(0, 0.9, 0), Vector3(0.5, 0.06, 0.34), Color(0.9, 0.45, 0.1, 0.5))
	return st.commit()


# A tipi kaldırım tabelası ("BUGÜN TAZE BALIK").
static func sign_board() -> ArrayMesh:
	var st: SurfaceTool = _st()
	VM.box(st, Vector3(0, 0.55, -0.15), Vector3(0.6, 0.95, 0.04), BODY)
	VM.box(st, Vector3(0, 0.55, 0.15), Vector3(0.6, 0.95, 0.04), BODY)
	VM.box(st, Vector3(0, 0.6, -0.175), Vector3(0.48, 0.6, 0.01), Color(0.1, 0.12, 0.1, 0.5))   # kara tahta
	VM.box(st, Vector3(0, 1.02, 0), Vector3(0.6, 0.04, 0.34), BODY)
	return st.commit()


static func all() -> Array:
	return [chair(), table(), stall(), crates(), sign_board()]
