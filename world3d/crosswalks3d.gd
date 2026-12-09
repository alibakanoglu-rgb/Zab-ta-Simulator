extends Node3D
# Yaya geçidi çizgileri (mantık: world/crosswalks.gd). Bölge başına tek bir mesh: her geçitte
# araç yönüne paralel, yol boyunca 1 m aralıklı beyaz şeritler. Geçit listesi değişince yeniden kurulur.

const CW = preload("res://world/crosswalks.gd")
const PX_PER_M: float = 8.0
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const STRIPE_LEN: float = 3.0        # araç yönünde şerit boyu (m)
const STRIPE_W: float = 0.5
const GAP: float = 1.0

var main
var _rev: int = -1
var _mi: MeshInstance3D


func setup(m) -> void:
	main = m
	_mi = MeshInstance3D.new()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.93, 0.92, 0.88)
	mat.roughness = 0.7
	_mi.material_override = mat
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mi)


# Yere yatık ince dikdörtgen (yalnızca üst yüz yeterli).
static func _flat(st: SurfaceTool, c: Vector3, along: Vector3, across: Vector3) -> void:
	var a: Vector3 = c - along - across
	var b: Vector3 = c + along - across
	var d: Vector3 = c + along + across
	var e: Vector3 = c - along + across
	var n: Vector3 = Vector3.UP
	# saat yönü fark etmesin diye iki yüz
	for v in [a, b, d, a, d, e, a, d, b, a, e, d]:
		var q: Vector3 = v
		st.set_normal(n)
		st.add_vertex(Vector3(q.x, q.y + TR.at(q.x, q.z), q.z))   # v56: zebra yokuşu izler


func _rebuild() -> void:
	var cs: Array = main.crossings.crossings
	if cs.is_empty():
		_mi.mesh = null
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in cs:
		var a: Vector2 = c["a"]
		var b: Vector2 = c["b"]
		var n: Vector2 = c["n"]
		var zy: float = 0.026 if bool(c.get("ray", false)) else 0.04   # v368: tramvay geçidinde şerit rayın altında (raylar görünür)
		var a3: Vector3 = Vector3(a.x / PX_PER_M, zy, a.y / PX_PER_M)
		var b3: Vector3 = Vector3(b.x / PX_PER_M, zy, b.y / PX_PER_M)
		var len_m: float = a3.distance_to(b3)
		if len_m < 1.0:
			continue
		var across_dir: Vector3 = (b3 - a3) / len_m
		var along: Vector3 = Vector3(n.x, 0.0, n.y).normalized() * (STRIPE_LEN * 0.5)
		var across: Vector3 = across_dir * (STRIPE_W * 0.5)
		var x: float = 1.2                    # kaldırım kenarından biraz içeride başla
		while x < len_m - 1.2:
			_flat(st, a3 + across_dir * x, along, across)
			x += GAP
	_mi.mesh = st.commit()


func _process(_d: float) -> void:
	if main == null or main.crossings == null or not CW.ENABLED:
		return
	if int(main.crossings.revision) != _rev:
		_rev = int(main.crossings.revision)
		_rebuild()
