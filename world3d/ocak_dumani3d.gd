extends Node3D
# v212 D-GRAFİK: Ocakbaşı / ızgara dumanı ve davlumbaz bacaları.
#  * Bölgedeki yemek mekânlarından adı ızgara-mangal çağrıştıranlar (köfte, kebap, balık, döner, tantuni, ocak, pide,
#    meyhane, kokoreç) taranır. Her birinin cephesine (mekân noktasından açık yöne yürüyüp binanın kenarı bulunur)
#    paslanmaz çelik davlumbaz kanalı çizilir: kapının yanında yerden 2.4 m'de çıkan, cepheye yapışık 2 m'lik boru +
#    yağmur şapkası. Duman şapkanın ağzından çıkar; cephe bulunamazsa (balık-ekmek teknesi gibi) duman mekân
#    noktasından, ızgara hizasından (1.2 m) yükselir.
#  * Duman tek MultiMesh, tamamen shader'da (baca_dumani3d.gd ile aynı yöntem): kaynak başına 8 topak; ızgara dumanı
#    sıcak gri-kahve, baca dumanından daha hızlı ve dağınık; çıkışa yakın topaklar gece ızgara ateşinin turuncusunu alır.
#    Mesai saatine göre yoğunluk: 11-15 ve 18-23 dolu, arada orta, 23-10 arası söner (balıkçı 10-22).
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const PX: float = 8.0
const TR3 = preload("res://world3d/terrain3d.gd")
const VM = preload("res://world3d/vehicle_mesh.gd")
const TOPAK: int = 8
const AZAMI: int = 16
const UZAK: float = 150.0
const ANAHTAR: Array = ["köfte", "kebap", "balık", "döner", "tantuni", "ocak", "pide", "meyhane", "kokoreç", "mangal", "ızgara", "ciğer"]

var w = null
var _mm: MultiMesh = null
var _mat: ShaderMaterial = null
var _kanal_mat: StandardMaterial3D = null
var _kaynak: Array = []                      # {p: Vector3, balik: bool, h: float}
var _bolge: String = ""
var _hazir: bool = false
var _kanal: MeshInstance3D = null
var _tara: float = 0.0
var _t: float = 0.0


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float isik = 1.0;
uniform float gece = 0.0;
uniform vec2 ruzgar = vec2(0.6, 0.3);
varying float v_t;
varying float v_a;
void vertex() {
	float seed = INSTANCE_CUSTOM.x;
	v_a = INSTANCE_CUSTOM.y;
	float t = fract(TIME / 4.2 + seed);
	v_t = t;
	float yuk = 3.6 * t;
	vec3 off = vec3(ruzgar.x * t * t * 4.5 + sin(TIME * 1.7 + seed * 29.0) * 0.3 * t,
		yuk,
		ruzgar.y * t * t * 4.5 + cos(TIME * 1.3 + seed * 13.0) * 0.3 * t);
	float s = mix(0.25, 1.9, sqrt(t));
	vec3 c = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + off;
	vec3 r = INV_VIEW_MATRIX[0].xyz;
	vec3 u = INV_VIEW_MATRIX[1].xyz;
	vec3 wp = c + (r * VERTEX.x + u * VERTEX.y) * s;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
void fragment() {
	vec2 q = UV - vec2(0.5);
	float d = length(q) * 2.0;
	float kenar = 0.5 + 0.3 * sin(atan(q.y, q.x) * 4.0 + v_t * 8.0);
	float a = smoothstep(1.0, kenar * 0.55, d);
	a *= smoothstep(0.0, 0.08, v_t) * pow(1.0 - v_t, 1.6);
	a *= v_a * 0.42;
	vec3 duman = vec3(0.52, 0.48, 0.45) * mix(0.92, 1.1, v_t);
	vec3 ates = vec3(1.0, 0.55, 0.22);
	vec3 col = duman * isik;
	col = mix(col, ates * 0.9, gece * smoothstep(0.22, 0.0, v_t) * 0.75);
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
"""
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = q
	_mm.instance_count = AZAMI * TOPAK
	_mm.visible_instance_count = 0
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-5000.0, -200.0, -5000.0), Vector3(10000.0, 600.0, 10000.0))
	add_child(mi)
	_kanal_mat = StandardMaterial3D.new()
	_kanal_mat.vertex_color_use_as_albedo = true
	_kanal_mat.metallic = 0.7
	_kanal_mat.roughness = 0.35


func _ates(ad: String) -> bool:
	var k: String = ad.to_lower()
	for a in ANAHTAR:
		if k.find(String(a)) >= 0:
			return true
	return false


func _bina(p: Vector2) -> bool:
	return Game.tile_type(p * PX) == 3


# Mekân noktasından açık yöne bakarak cephe çizgisini bul (metre). Bulunamazsa boş.
func _cephe(a: Vector2, f: Vector2) -> Dictionary:
	if _bina(a):
		var k: float = 0.0
		while k < 9.0:
			k += 0.25
			if not _bina(a + f * k):
				return {"p": a + f * (k - 0.12)}
		return {}
	var k2: float = 0.0
	while k2 < 9.0:
		k2 += 0.25
		if _bina(a - f * k2):
			return {"p": a - f * (k2 - 0.12)}
	return {}


func _kur() -> void:
	_hazir = true
	_kaynak.clear()
	if _kanal != null and is_instance_valid(_kanal):
		_kanal.queue_free()
	_kanal = null
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var kanal_var: bool = false
	var celik: Color = Color(0.72, 0.73, 0.75)
	for v in Game.venues:
		if String(v.get("c", "")) != "yemek":
			continue
		var ad: String = String(v.get("n", ""))
		if not _ates(ad):
			continue
		var c: Dictionary = w.mekan._cerceve(v)
		var a: Vector2 = c["a"]
		var f: Vector2 = c["f"]
		var r: Vector2 = c["r"]
		var balik: bool = ad.to_lower().find("balık") >= 0
		var h: float = fposmod(float(int(v.get("id", 0))) * 0.6180339, 1.0)
		var ce: Dictionary = _cephe(a, f)
		if ce.is_empty():
			_kaynak.append({"p": Vector3(a.x, TR3.at(a.x, a.y) + 1.2, a.y), "balik": balik, "h": h})
			continue
		var cp: Vector2 = Vector2(ce["p"]) + r * (1.6 if h < 0.5 else -1.6)
		var y0: float = TR3.at(cp.x, cp.y) + 0.15
		var q: Vector2 = cp + f * 0.22
		# cepheden çıkan dirsek + dikey kanal + şapka
		VM.box(st, Vector3((cp.x + q.x) * 0.5, y0 + 2.4, (cp.y + q.y) * 0.5), Vector3(absf(f.x) * 0.22 + 0.24, 0.24, absf(f.y) * 0.22 + 0.24), celik)
		VM.box(st, Vector3(q.x, y0 + 3.4, q.y), Vector3(0.22, 2.2, 0.22), celik)
		VM.box(st, Vector3(q.x, y0 + 4.55, q.y), Vector3(0.42, 0.05, 0.42), celik.darkened(0.15))
		for sx in [-0.16, 0.16]:
			for sz in [-0.16, 0.16]:
				VM.box(st, Vector3(q.x + float(sx), y0 + 4.5, q.y + float(sz)), Vector3(0.02, 0.1, 0.02), celik.darkened(0.25))
		# kanal kelepçeleri
		for yy in [2.9, 3.7]:
			VM.box(st, Vector3(q.x, y0 + float(yy), q.y), Vector3(0.26, 0.04, 0.26), celik.darkened(0.3))
		kanal_var = true
		_kaynak.append({"p": Vector3(q.x, y0 + 4.45, q.y), "balik": balik, "h": h})
	if kanal_var:
		_kanal = MeshInstance3D.new()
		_kanal.mesh = st.commit()
		_kanal.material_override = _kanal_mat
		_kanal.visibility_range_end = 120.0
		_kanal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_kanal)


# Saate göre ızgara yoğunluğu (balıkçı 10-22).
func _saat_k(h: float, balik: bool) -> float:
	if balik:
		return 1.0 if h >= 10.0 and h < 22.0 else 0.0
	if (h >= 11.0 and h < 15.0) or (h >= 18.0 and h < 23.0):
		return 1.0
	if h >= 15.0 and h < 18.0:
		return 0.5
	if h >= 10.0 and h < 11.0:
		return 0.35
	return 0.0


func _process(delta: float) -> void:
	if w == null or _mm == null:
		return
	if Game.region != _bolge:
		_bolge = Game.region
		_hazir = false
	if not _hazir:
		if w.mekan == null or not w.mekan.has_method("_cerceve") or Game.venues.is_empty():
			return
		_kur()
	_t += delta
	var ic: bool = w.mekan != null and bool(w.mekan.get("inside"))
	if _kanal != null:
		_kanal.visible = not ic
	if ic or _kaynak.is_empty():
		_mm.visible_instance_count = 0
		return
	var nk: float = clampf(float(w.night_k), 0.0, 1.0) if w.get("night_k") != null else 0.0
	_mat.set_shader_parameter("isik", lerpf(1.0, 0.35, nk))
	_mat.set_shader_parameter("gece", nk)
	var ang: float = 0.6 + 0.9 * sin(_t * 0.013)
	_mat.set_shader_parameter("ruzgar", Vector2(cos(ang), sin(ang)) * (0.7 + 0.3 * sin(_t * 0.05)))
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 0.7
	_yerlestir()


func _yerlestir() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		_mm.visible_instance_count = 0
		return
	var cp: Vector3 = cam.global_position
	var hr: float = Game.hour()
	var aday: Array = []
	for e in _kaynak:
		var p: Vector3 = e["p"]
		var d2: float = (p.x - cp.x) * (p.x - cp.x) + (p.z - cp.z) * (p.z - cp.z)
		if d2 > UZAK * UZAK:
			continue
		var g: float = _saat_k(hr, bool(e["balik"]))
		if g <= 0.0:
			continue
		aday.append([d2, e, g])
	aday.sort_custom(func(x, y): return float(x[0]) < float(y[0]))
	var i: int = 0
	for j in range(mini(AZAMI, aday.size())):
		var e2: Dictionary = aday[j][1]
		var g2: float = float(aday[j][2]) * (0.75 + 0.25 * float(e2["h"]))
		for m in range(TOPAK):
			_mm.set_instance_transform(i, Transform3D(Basis(), Vector3(e2["p"])))
			_mm.set_instance_custom_data(i, Color(fmod(float(e2["h"]) * 5.0 + float(m) / float(TOPAK), 1.0), g2, 0.0, 0.0))
			i += 1
	_mm.visible_instance_count = i
