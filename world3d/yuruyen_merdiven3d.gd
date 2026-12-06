extends RefCounted
# v286 K7a3 kalan "yürüyen merdiven basamaklarının kayması": metro sokak girişindeki (metro_sacak3d) iki yürüyen
#  merdivenin basamakları artık kayıyor. Her merdivenin üstüne ince bir düzlem konur; shader 40 cm'lik oluklu çelik
#  basamakları, aralarındaki koyu boşluğu ve iki yandaki sarı güvenlik şeridini çizer, deseni zamanla kaydırır.
#  Sağdaki (girişe bakarken) aşağı iner, soldaki yukarı çıkar (sağdan gidilir). İçeri doğru kararma statik basamaklarla
#  aynı. Gece metro kapalıyken (00.30-06.00) merdivenler durur.
# Bağlantı: metro_sacak3d.kur → YM.ekle(owner, c, bas, hp). KAPATMA: ENABLED = false → eski durağan basamak çizgileri.

const ENABLED: bool = true
const HIZ: float = 0.5                       # m/s
const BOY: float = 4.3

static var _shader: Shader = null
static var _mats: Array = []                 # [aşağı, yukarı]

const KOD: String = """
shader_type spatial;
render_mode cull_disabled;
uniform float hiz = 0.5;
uniform float boy = 4.3;
uniform float calis = 1.0;
void fragment() {
	float z = UV.y * boy;
	float f = fract((z + TIME * hiz * calis) / 0.4);
	float oluk = step(0.5, fract(UV.x * 0.95 / 0.018));
	float aralik = step(0.9, f);
	float derin = mix(0.22, 1.0, smoothstep(0.0, 0.95, UV.y));
	vec3 c = vec3(0.56, 0.57, 0.6) * mix(0.72, 1.0, oluk) * (1.0 - 0.8 * aralik);
	float yan = step(UV.x, 0.045) + step(0.955, UV.x);
	float on = step(0.86, f) * (1.0 - aralik);
	c = mix(c, vec3(0.92, 0.75, 0.1), clamp(yan + on, 0.0, 1.0) * 0.85);
	ALBEDO = c * derin;
	METALLIC = 0.55;
	ROUGHNESS = 0.4;
}
"""


static func _mat(i: int) -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = KOD
		for k in 2:
			var m: ShaderMaterial = ShaderMaterial.new()
			m.shader = _shader
			m.set_shader_parameter("hiz", HIZ if k == 0 else -HIZ)
			m.set_shader_parameter("boy", BOY)
			_mats.append(m)
	return _mats[i]


# Gece kapalıyken dur; metro_giris3d her dakika çağırabilir (çağırmazsa hep çalışır).
static func calis(acik: bool) -> void:
	for m in _mats:
		(m as ShaderMaterial).set_shader_parameter("calis", 1.0 if acik else 0.0)


static func ekle(owner, c: Vector3, bas: Basis, hp: float) -> void:
	if not ENABLED or owner == null or owner.get("_root") == null:
		return
	for sx in [-1.0, 1.0]:
		var xm: float = 1.1 * float(sx)
		var pm: PlaneMesh = PlaneMesh.new()
		pm.size = Vector2(0.95, BOY)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = pm
		mi.material_override = _mat(0 if float(sx) > 0.0 else 1)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 70.0
		mi.transform = Transform3D(bas, c + bas * Vector3(xm, hp + 0.034, -0.45))
		owner._root.add_child(mi)
