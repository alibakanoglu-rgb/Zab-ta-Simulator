extends Node3D
# v207 D-GRAFİK (h devamı): Gece trafik araçlarının farları.
#  * Kameraya en yakın, farı yanan trafik araçlarının (otomobil, taksi, dolmuş, otobüs, metrobüs, kamyonet, servis,
#    kurye, çöp, ambulans, itfaiye) önünde iki ince far hüzmesi (isik_konisi3d ile aynı sahte hacim: kenarda söner)
#    ve asfaltta önde uzanan sarımsı ışık havuzu; arkada küçük kırmızı stop yansıması.
#  * Park etmiş araçlar (gece_trafik.gd ışık kapalı işareti: INSTANCE_CUSTOM.a 0.5..0.85) ışık vermez.
#  * Araç dönüşümü world3d veh_mms MultiMesh'lerinden okunur (araç sisteminin kendisine dokunmaz). Ön uç ve genişlik
#    her tür için mesh AABB'sinden. Yağmurda hüzme belirgin, ıslak asfaltta havuz daha parlak ve uzun.
#  * Kalite: Düşük kapalı, Orta 10, Yüksek 18 araç; 0.12 sn'de bir tazelenir, 85 m'den uzak araç yok.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const TURLER: Array = ["car", "classic", "taxi", "dolmus", "bus", "metrobus", "kurye", "kamyonet", "servis", "cop", "ambulans", "itfaiye"]
const ADET: Array = [0, 10, 18]
const UZAK: float = 85.0
const BOY: float = 10.0
const ACI: float = PI * 0.5 - 0.08

var w = null
var _huz: MultiMesh = null
var _hav: MultiMesh = null
var _stop: MultiMesh = null
var _hmat: ShaderMaterial = null
var _pmat: ShaderMaterial = null
var _smat: ShaderMaterial = null
var _olcu: Dictionary = {}                   # tür → Vector3(yarı genişlik, ön z, arka z)
var _tara: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float k = 0.0;
uniform float boy = 10.0;
uniform vec3 renk : source_color = vec3(0.92, 0.95, 1.0);
varying float hy;
varying float kd;
void vertex() {
	hy = clamp(VERTEX.y / boy + 0.5, 0.0, 1.0);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	kd = distance(wp, CAMERA_POSITION_WORLD);
}
void fragment() {
	float rim = abs(dot(normalize(NORMAL), VIEW));
	float a = rim * rim * (3.0 - 2.0 * rim);
	a *= pow(hy, 1.4);
	a *= smoothstep(1.5, 5.0, kd) * (1.0 - smoothstep(60.0, 85.0, kd));
	ALBEDO = renk * a * k;
}
"""
	_hmat = ShaderMaterial.new()
	_hmat.shader = sh
	_hmat.set_shader_parameter("boy", BOY)
	var ps: Shader = Shader.new()
	ps.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float k = 0.0;
uniform vec3 renk : source_color = vec3(1.0, 0.92, 0.75);
void fragment() {
	// UV.y = 0 farın dibi, 1 en uzak; yanlara ve ileri doğru söner
	vec2 q = vec2((UV.x - 0.5) * 2.0, UV.y);
	float yan = 1.0 - smoothstep(0.25 + 0.55 * q.y, 1.0, abs(q.x));
	float ileri = smoothstep(0.0, 0.12, q.y) * (1.0 - smoothstep(0.35, 1.0, q.y));
	ALBEDO = renk * yan * ileri * k * COLOR.rgb;
}
"""
	_pmat = ShaderMaterial.new()
	_pmat.shader = ps
	_smat = _pmat.duplicate() as ShaderMaterial
	_smat.set_shader_parameter("renk", Color(1.0, 0.12, 0.08))
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.08
	cm.bottom_radius = 1.5
	cm.height = BOY
	cm.radial_segments = 12
	cm.rings = 1
	cm.cap_top = false
	cm.cap_bottom = false
	_huz = _mm(cm, int(ADET[2]) * 2, _hmat, false)
	var pl: PlaneMesh = PlaneMesh.new()
	pl.size = Vector2(1.0, 1.0)
	_hav = _mm(pl, int(ADET[2]), _pmat, true)
	_stop = _mm(pl, int(ADET[2]), _smat, true)


func _mm(mesh: Mesh, n: int, mat: Material, renkli: bool) -> MultiMesh:
	var m: MultiMesh = MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = renkli
	m.mesh = mesh
	m.instance_count = n
	m.visible_instance_count = 0
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-100000.0, -1000.0, -100000.0), Vector3(200000.0, 2000.0, 200000.0))
	add_child(mi)
	return m


func _kalite() -> int:
	if w.atmo != null and w.atmo.get("quality") != null:
		return clampi(int(w.atmo.quality), 0, 2)
	return 1


func _kapat() -> void:
	_huz.visible_instance_count = 0
	_hav.visible_instance_count = 0
	_stop.visible_instance_count = 0


func _olcu_of(k: String, m: MultiMesh) -> Vector3:
	if _olcu.has(k):
		return _olcu[k]
	var o: Vector3 = Vector3(0.9, -2.3, 2.3)
	if m.mesh != null:
		var bb: AABB = m.mesh.get_aabb()
		o = Vector3(bb.size.x * 0.5 - 0.25, bb.position.z + 0.05, bb.position.z + bb.size.z - 0.05)
	_olcu[k] = o
	return o


func _process(delta: float) -> void:
	if w == null or _huz == null:
		return
	var nk: float = float(w.night_k)
	var on: float = clampf((nk - 0.3) / 0.4, 0.0, 1.0)
	var q: int = _kalite()
	var ic: bool = w.get("mekan") != null and w.mekan != null and bool(w.mekan.inside)
	if on <= 0.01 or q == 0 or ic or w.get("veh_mms") == null:
		_kapat()
		return
	var yagmur: bool = w.main != null and w.main.get("weather") != null and bool(w.main.weather.raining)
	_hmat.set_shader_parameter("k", on * 0.07 * (1.8 if yagmur else 1.0))
	_pmat.set_shader_parameter("k", on * (0.42 if yagmur else 0.3))
	_smat.set_shader_parameter("k", on * (0.4 if yagmur else 0.26))
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 0.12
	_yerlestir(int(ADET[q]), yagmur)


func _yerlestir(n: int, yagmur: bool) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		_kapat()
		return
	var cp: Vector3 = cam.global_position
	var aday: Array = []
	for k in TURLER:
		if not (w.veh_mms as Dictionary).has(k):
			continue
		var mi: MultiMeshInstance3D = w.veh_mms[k]
		if mi == null or not mi.visible:
			continue
		var m: MultiMesh = mi.multimesh
		var say: int = m.instance_count if m.visible_instance_count < 0 else mini(m.visible_instance_count, m.instance_count)
		for i in range(say):
			var xf: Transform3D = m.get_instance_transform(i)
			if xf.origin.y < -20.0:
				continue                         # gizli (uzak ya da içinden bakılan araç)
			var d2: float = xf.origin.distance_squared_to(cp)
			if d2 > UZAK * UZAK:
				continue
			if m.use_custom_data:
				var cd: Color = m.get_instance_custom_data(i)
				if cd.a > 0.5 and cd.a < 0.85:
					continue                     # park etmiş, farlar sönük
			aday.append([d2, k, xf])
	aday.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var say2: int = mini(n, aday.size())
	var ust: Vector3 = Vector3(0.0, cos(ACI), sin(ACI))
	var hb: Basis = Basis(Vector3.RIGHT, ACI)
	var uz: float = 1.35 if yagmur else 1.0
	for j in range(say2):
		var k2: String = aday[j][1]
		var xf2: Transform3D = aday[j][2]
		var o: Vector3 = _olcu_of(k2, (w.veh_mms[k2] as MultiMeshInstance3D).multimesh)
		var yy: float = 0.72 if k2 != "bus" and k2 != "metrobus" else 0.95
		for s in range(2):
			var sx: float = o.x * (-1.0 if s == 0 else 1.0)
			var fener: Vector3 = Vector3(sx, yy, o.y)
			_huz.set_instance_transform(j * 2 + s, xf2 * Transform3D(hb, fener - ust * BOY * 0.5))
		# asfaltta ön ışık havuzu: genişlik 3.2 m, boy 9 m (yağmurda 12 m), farın hemen önünden başlar
		var gen: float = maxf(2.6, o.x * 2.0 + 1.2)
		var boy: float = 9.0 * uz
		var pb: Basis = Basis(Vector3(gen, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, -boy))
		_hav.set_instance_transform(j, xf2 * Transform3D(pb, Vector3(0.0, 0.06, o.y - boy * 0.5 + 0.3)))
		_hav.set_instance_color(j, Color(1.0, 1.0, 1.0))
		# arkada kırmızı stop yansıması (kısa)
		var sb: Basis = Basis(Vector3(gen * 0.9, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, 2.2 * uz))
		_stop.set_instance_transform(j, xf2 * Transform3D(sb, Vector3(0.0, 0.05, o.z + 1.1 * uz - 0.1)))
		_stop.set_instance_color(j, Color(1.0, 1.0, 1.0))
	_huz.visible_instance_count = say2 * 2
	_hav.visible_instance_count = say2
	_stop.visible_instance_count = say2
