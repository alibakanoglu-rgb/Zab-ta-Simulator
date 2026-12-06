extends Node3D
# v273 D-GRAFİK: Araç altı temas gölgesi (kalan: "araç altı temas gölgesi (trafik MultiMesh)").
#  * Güneş gölgesi yalnız gövdenin yana düşen izini verir; gece, bulutlu havada ve 140 m gölge mesafesinin ötesinde
#    araçlar asfaltın üstünde "yüzüyor" gibi duruyordu. GTA'daki gibi her aracın altına yumuşak kenarlı, ortası koyu
#    dikdörtgen bir leke (ortam kapanması) çizilir: tekerlek hizası en koyu, gövde dışına doğru solar.
#  * Kaynak: world3d veh_mms (trafik + park etmiş araçlar, islak_yansima3d ile aynı okuma) ve oyuncunun zabıta aracı.
#    Leke ölçüsü her türün mesh AABB'sinden alınır (otobüs uzun, kurye motoru ince). Araç yokuşa yatıksa leke de yatar
#    (araç dönüşümünün eksenleri kullanılır).
#  * Gündüz açık havada hafif (güneş gölgesi zaten var), gece/kapalı havada daha belirgin; vapurlar ve T1 tramvay hariç.
#  * Tek MultiMesh, tek çizim çağrısı; kameraya en yakın AZAMI araç.
# KAPATMA: ENABLED = false. Yalnız oyuncu aracı: OYUNCU = false.

const ENABLED: bool = true
const OYUNCU: bool = true
const AZAMI: int = 160
const UZAK: float = 85.0
const HARIC: Array = ["vapur", "araba_vapur", "halic_vapur", "tram"]

var w = null
var _mm: MultiMesh = null
var _mat: ShaderMaterial = null
var _olcu: Dictionary = {}                   # tür -> [genişlik, uzunluk, merkez z]


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float koyu = 0.5;
varying float v_g;
void vertex() {
	v_g = INSTANCE_CUSTOM.x;
}
void fragment() {
	vec2 q = abs(UV - vec2(0.5)) * 2.0;
	float kx = 1.0 - smoothstep(0.55, 1.0, q.x);
	float kz = 1.0 - smoothstep(0.72, 1.0, q.y);
	float a = kx * kz;
	a = a * a * (3.0 - 2.0 * a);
	ALBEDO = vec3(0.015, 0.015, 0.02);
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


func _olcu_of(k: String, m: MultiMesh) -> Array:
	if _olcu.has(k):
		return _olcu[k]
	var o: Array = [1.9, 4.5, 0.0]
	if m != null and m.mesh != null:
		var bb: AABB = m.mesh.get_aabb()
		o = [maxf(bb.size.x, 0.4) + 0.35, maxf(bb.size.z, 1.0) + 0.45, bb.position.z + bb.size.z * 0.5]
	_olcu[k] = o
	return o


func _yaz(i: int, xf: Transform3D, o: Array, g: float) -> void:
	var bx: Vector3 = xf.basis.x.normalized()
	var by: Vector3 = xf.basis.y.normalized()
	var bz: Vector3 = xf.basis.z.normalized()
	var mrk: Vector3 = xf.origin + bz * float(o[2]) + by * 0.035
	_mm.set_instance_transform(i, Transform3D(Basis(bx * float(o[0]), by, bz * float(o[1])), mrk))
	_mm.set_instance_custom_data(i, Color(g, 0.0, 0.0, 0.0))


func _process(_delta: float) -> void:
	if w == null or _mm == null:
		return
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or w.get("veh_mms") == null:
		_mm.visible_instance_count = 0
		return
	if w.mekan != null and bool(w.mekan.get("inside")):
		_mm.visible_instance_count = 0
		return
	var cp: Vector3 = cam.global_position
	var nk: float = clampf(float(w.night_k), 0.0, 1.0) if w.get("night_k") != null else 0.0
	var bulut: float = 0.0
	if w.get("city") != null and w.city != null and w.city.get("material") != null and w.city.material != null:
		var wv = w.city.material.get_shader_parameter("wet")
		if wv != null:
			bulut = clampf(float(wv) * 1.5, 0.0, 1.0)
	# gündüz açık havada güneş gölgesi zaten var: leke hafif; gece/yağmurda tek zemin bağı bu
	_mat.set_shader_parameter("koyu", lerpf(0.42, 0.62, maxf(nk, bulut)))
	var aday: Array = []
	for k in w.veh_mms:
		if HARIC.has(k):
			continue
		var mi: MultiMeshInstance3D = w.veh_mms[k]
		if mi == null or not mi.visible:
			continue
		var m: MultiMesh = mi.multimesh
		if m == null:
			continue
		var say: int = m.instance_count if m.visible_instance_count < 0 else mini(m.visible_instance_count, m.instance_count)
		for j in range(say):
			var xf: Transform3D = m.get_instance_transform(j)
			if xf.origin.y < -20.0:
				continue                             # gizli (_hidden)
			var d2: float = xf.origin.distance_squared_to(cp)
			if d2 > UZAK * UZAK:
				continue
			aday.append([d2, k, xf])
	if aday.size() > AZAMI - 1:
		aday.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	var i: int = 0
	if OYUNCU and w.get("car_root") != null:
		var cr: Node3D = w.car_root
		if cr != null and cr.is_visible_in_tree():
			if not _olcu.has("_oyuncu"):
				var oo: Array = [2.25, 4.9, 0.0]
				if cr.get_child_count() > 0 and cr.get_child(0) is MeshInstance3D:
					var cm: Mesh = (cr.get_child(0) as MeshInstance3D).mesh
					if cm != null:
						var cb: AABB = cm.get_aabb()
						oo = [maxf(cb.size.x, 0.4) + 0.35, maxf(cb.size.z, 1.0) + 0.45, cb.position.z + cb.size.z * 0.5]
				_olcu["_oyuncu"] = oo
			_yaz(i, cr.global_transform, _olcu["_oyuncu"], 1.0)
			i += 1
	for a in aday:
		if i >= AZAMI:
			break
		var k2: String = a[1]
		var d: float = sqrt(float(a[0]))
		var g: float = 1.0 - smoothstep(UZAK * 0.7, UZAK, d)
		_yaz(i, a[2], _olcu_of(k2, (w.veh_mms[k2] as MultiMeshInstance3D).multimesh), g)
		i += 1
	_mm.visible_instance_count = i
