extends RefCounted
# v281 D2c kalan "yağmurlu sabah şemsiyeli veliler" (genelleştirildi): sahnelere elle kurulan iskeletli kişilere
#  (okul önü veliler — çıkış ve sabah girişi —, Cuma cami önü kalabalığı) yağmur yağarken açık şemsiye takılır.
#  Rastgele sokak yayalarının şemsiyesi (rain_look3d, MultiMesh) ile aynı biçim ve renk paleti; kişi başına renk
#  tohumdan seçilir, kişilerin ~%70'i şemsiyeli (kalanı montunun kapüşonuna güveniyor). Yağmur sahne kurulurken
#  yağıyorsa takılır; sahne yeniden kurulana kadar kalır.
# Bağlantı: okul_cikisi3d._kisi, cuma_cikisi3d._kisi → SEM.tak(n, tohum, w). KAPATMA: ENABLED = false.

const ENABLED: bool = true
const ORAN: float = 0.7
const RENK: Array = [Color(0.08, 0.08, 0.1), Color(0.12, 0.16, 0.35), Color(0.6, 0.12, 0.12),
	Color(0.15, 0.35, 0.22), Color(0.5, 0.45, 0.12), Color(0.45, 0.2, 0.45), Color(0.3, 0.3, 0.32),
	Color(0.85, 0.85, 0.82), Color(0.1, 0.35, 0.55)]

static var _mesh: ArrayMesh = null
static var _mats: Dictionary = {}


static func yagiyor(w) -> bool:
	if w == null or w.get("main") == null or w.main == null or w.main.get("weather") == null:
		return false
	return bool(w.main.weather.raining)


static func _hazirla() -> void:
	if _mesh != null:
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kubbe: CylinderMesh = CylinderMesh.new()
	kubbe.top_radius = 0.04
	kubbe.bottom_radius = 0.6
	kubbe.height = 0.3
	kubbe.radial_segments = 8
	kubbe.rings = 1
	var sap: CylinderMesh = CylinderMesh.new()
	sap.top_radius = 0.016
	sap.bottom_radius = 0.016
	sap.height = 0.95
	sap.radial_segments = 5
	sap.rings = 1
	# sap sağ elden başın üstüne, kubbe başın biraz üstünde (rain_look3d ile aynı yerleşim)
	st.append_from(kubbe, 0, Transform3D(Basis.IDENTITY, Vector3(0.12, 2.1, 0.0)))
	st.append_from(sap, 0, Transform3D(Basis(Vector3.FORWARD, 0.12), Vector3(0.18, 1.55, 0.0)))
	_mesh = st.commit()


# Yağıyorsa (ve tohum oranı tutarsa) kişiye şemsiye çocuğu ekler. n: karakter kökü (ölçeksiz, -z ileri).
static func tak(n: Node3D, tohum: int, w) -> void:
	if not ENABLED or n == null or not yagiyor(w):
		return
	var h: float = fposmod(float(tohum) * 0.61803398 + 0.17, 1.0)
	if h > ORAN:
		return
	_hazirla()
	var ri: int = absi(tohum * 7 + 3) % RENK.size()
	if not _mats.has(ri):
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.albedo_color = RENK[ri]
		m.roughness = 0.45
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[ri] = m
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "Semsiye"
	mi.mesh = _mesh
	mi.material_override = _mats[ri]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	mi.visibility_range_end = 90.0
	n.add_child(mi)
