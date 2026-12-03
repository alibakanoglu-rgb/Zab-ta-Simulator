extends Node3D
# v215 D-GRAFİK: İskeletli karakterlerin ayak altı temas gölgesi ("kalabalıkta gölgeler").
#  * Karakter modelleri (karakter3d.gd) performans için gölge düşürmüyor; bu yüzden yerde "yüzüyor" gibi duruyorlardı.
#    karakter3d.hazirla() her hazır modeli buraya kaydeder; bu sistem kameranın 45 m çevresindeki görünür modellerin
#    ayak hizasına yumuşak kenarlı koyu bir leke (temas gölgesi) çizer. Tek MultiMesh, tek çizim çağrısı.
#  * Gölge güneşin tersine hafif kayar ve gün ortasında kısa-koyu, sabah/akşam uzun-silik olur; gece sokak lambası
#    altında yumuşak ve silik kalır. İç mekânlarda (kahvehane, banka, düğün salonu...) da çalışır.
#  * Oturan (koltuk/sandalye) ya da araç içindeki modellerde de gölge kökte çizilir; araç gövdesi örter.
# KAPATMA: ENABLED = false (karakter3d kayıt yapmaz, gölge çizilmez).

const ENABLED: bool = true
const AZAMI: int = 160
const UZAK: float = 45.0

static var kayit: Array = []                 # Node3D (karakter kökleri)


static func ekle(n: Node3D) -> void:
	if not ENABLED or n == null:
		return
	kayit.append(n)


var w = null
var _mm: MultiMesh = null
var _mat: ShaderMaterial = null
var _temiz_t: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float koyu = 0.45;
varying float v_g;
void vertex() {
	v_g = INSTANCE_CUSTOM.x;
}
void fragment() {
	vec2 q = (UV - vec2(0.5)) * 2.0;
	float d = length(q);
	float a = smoothstep(1.0, 0.25, d);
	ALBEDO = vec3(0.02, 0.02, 0.03);
	ALPHA = a * koyu * v_g;
}
"""
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(1.0, 1.0)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = pm
	_mm.instance_count = AZAMI
	_mm.visible_instance_count = 0
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-5000.0, -200.0, -5000.0), Vector3(10000.0, 600.0, 10000.0))
	add_child(mi)


# Güneş yönü (yatay) ve yüksekliği saatten kabaca: 06'da doğu, 12'de güney, 18'de batı.
func _gunes(h: float) -> Vector3:
	var f: float = clampf((h - 6.0) / 12.0, 0.0, 1.0)
	var az: float = lerpf(-PI * 0.5, PI * 0.5, f)
	var yuk: float = sin(f * PI)
	return Vector3(sin(az), yuk, cos(az))


func _process(delta: float) -> void:
	if w == null or _mm == null:
		return
	_temiz_t -= delta
	if _temiz_t <= 0.0:
		_temiz_t = 2.0
		var yeni: Array = []
		for n in kayit:
			if is_instance_valid(n):
				yeni.append(n)
		kayit = yeni
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or kayit.is_empty():
		_mm.visible_instance_count = 0
		return
	var cp: Vector3 = cam.global_position
	var nk: float = clampf(float(w.night_k), 0.0, 1.0) if w.get("night_k") != null else 0.0
	var gn: Vector3 = _gunes(Game.hour())
	var ic: bool = w.mekan != null and bool(w.mekan.get("inside"))
	# gündüz: güneşin tersine kayma + uzama (alçak güneşte uzun); gece/iç mekân: ortada yuvarlak
	var kay: Vector2 = Vector2.ZERO
	var uzun: float = 1.0
	if not ic and nk < 0.5:
		var alc: float = 1.0 - clampf(gn.y, 0.0, 1.0)
		kay = -Vector2(gn.x, gn.z) * (0.12 + 0.35 * alc)
		uzun = 1.0 + 0.9 * alc
	_mat.set_shader_parameter("koyu", lerpf(0.5, 0.3, nk) if not ic else 0.4)
	var i: int = 0
	for n in kayit:
		if i >= AZAMI:
			break
		if not is_instance_valid(n):
			continue
		var nd: Node3D = n
		if not nd.is_visible_in_tree():
			continue
		var p: Vector3 = nd.global_position
		var dx: float = p.x - cp.x
		var dz: float = p.z - cp.z
		var d2: float = dx * dx + dz * dz
		if d2 > UZAK * UZAK:
			continue
		var g: float = 1.0 - smoothstep(UZAK * 0.7, UZAK, sqrt(d2))
		var bs: Basis = Basis()
		var yon: Vector2 = kay.normalized() if kay.length_squared() > 0.0001 else Vector2(0.0, 1.0)
		var x_ek: Vector3 = Vector3(yon.x, 0.0, yon.y) * (0.75 * uzun)
		var z_ek: Vector3 = Vector3(-yon.y, 0.0, yon.x) * 0.75
		bs = Basis(x_ek, Vector3.UP, z_ek)
		var mrk: Vector3 = Vector3(p.x + kay.x, p.y + 0.03, p.z + kay.y)
		_mm.set_instance_transform(i, Transform3D(bs, mrk))
		_mm.set_instance_custom_data(i, Color(g, 0.0, 0.0, 0.0))
		i += 1
	_mm.visible_instance_count = i
