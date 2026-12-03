extends Node3D
# v204 D-GRAFİK: Çatı bacaları ve baca dumanı.
#  * Bina üretimi (buildings3d.gd _baca) çatılara baca koyar: eski ev / kaçak katta tuğla soba bacası (şapkalı),
#    apartmanda parapet kenarında 2-5 ince kombi bacası (galvaniz boru + T başlık), taş apartmanda sıvalı ocak bacası.
#    Her bacanın tepe noktası buraya kaydedilir (karo başına bir kayıt, bölge değişince sıfırlanır).
#  * Duman: kameraya en yakın bacalardan tek MultiMesh; her baca 6 duman topağı. Topaklar tamamen shader'da
#    yükselir, rüzgârla yatar, büyür ve söner (CPU kare başına iş yapmaz; yakın baca listesi 0.6 sn'de bir tazelenir).
#    Soba dumanı gri-kurşuni ve yoğun, kombi buharı beyaz ve ince. Sabah (06-10) ve akşam-gece (17-02) yoğun,
#    öğlen seyrek; yağmurda ve gece daha görünür buhar. Gece renk koyulaşır (ışıksız gökte silik siluet).
# KAPATMA: ENABLED = false → çatılara baca konmaz, duman çizilmez (şehir v203 gibi kurulur).

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")
const SOBA: int = 0
const KOMBI: int = 1
const TOPAK: int = 6                       # baca başına duman topağı
const ADET: Array = [10, 22, 34]           # kaliteye göre en fazla baca (Düşük / Orta / Yüksek)
const UZAK: float = 170.0

# karo anahtarı (Vector2i) → [Vector3 tepe (kaide tabanı dahil), tür, kaide açık mı]
static var noktalar: Dictionary = {}

var w = null
var _mm: MultiMesh = null
var _mi: MultiMeshInstance3D = null
var _mat: ShaderMaterial = null
var _tara: float = 0.0
var _t: float = 0.0


static func sifirla() -> void:
	noktalar.clear()


static func ekle(anahtar: Vector2i, tepe: Vector3, tur: int, kaideli: bool) -> void:
	if not ENABLED:
		return
	noktalar[anahtar] = [tepe, tur, kaideli]


func setup(wd) -> void:
	w = wd
	if not ENABLED:
		set_process(false)
		return
	var sh: Shader = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float isik = 1.0;
uniform float yogun = 1.0;
uniform vec2 ruzgar = vec2(0.8, 0.3);
varying float v_t;
varying float v_a;
varying float v_kombi;
void vertex() {
	float seed = INSTANCE_CUSTOM.x;
	float guc = INSTANCE_CUSTOM.y;
	v_kombi = INSTANCE_CUSTOM.z;
	float omur = mix(7.5, 4.0, v_kombi);
	float t = fract(TIME / omur + seed);
	v_t = t;
	v_a = guc;
	float yuk = mix(6.5, 3.2, v_kombi) * t + 0.15;
	vec3 off = vec3(ruzgar.x * t * t * 7.0 + sin(TIME * 0.9 + seed * 31.0) * 0.25 * t,
		yuk,
		ruzgar.y * t * t * 7.0 + cos(TIME * 0.7 + seed * 17.0) * 0.25 * t);
	float s = mix(0.35, mix(2.6, 1.3, v_kombi), sqrt(t));
	vec3 c = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + off;
	vec3 r = INV_VIEW_MATRIX[0].xyz;
	vec3 u = INV_VIEW_MATRIX[1].xyz;
	vec3 wp = c + (r * VERTEX.x + u * VERTEX.y) * s;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
void fragment() {
	vec2 q = UV - vec2(0.5);
	float d = length(q) * 2.0;
	float kenar = 0.55 + 0.25 * sin(atan(q.y, q.x) * 5.0 + v_t * 6.0);
	float a = smoothstep(1.0, kenar * 0.6, d);
	a *= smoothstep(0.0, 0.12, v_t) * pow(1.0 - v_t, 1.4);
	a *= v_a * yogun * mix(0.55, 0.32, v_kombi);
	vec3 soba = vec3(0.46, 0.45, 0.47);
	vec3 buhar = vec3(0.9, 0.9, 0.92);
	vec3 col = mix(soba, buhar, v_kombi) * mix(0.9, 1.08, v_t);
	ALBEDO = col * isik;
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
	_mm.instance_count = int(ADET[ADET.size() - 1]) * TOPAK
	_mm.visible_instance_count = 0
	_mi = MultiMeshInstance3D.new()
	_mi.multimesh = _mm
	_mi.material_override = _mat
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi.custom_aabb = AABB(Vector3(-5000.0, -200.0, -5000.0), Vector3(10000.0, 600.0, 10000.0))
	add_child(_mi)


func _kalite() -> int:
	if w.atmo != null and w.atmo.get("quality") != null:
		return clampi(int(w.atmo.quality), 0, 2)
	return 1


# Saate göre yanma: sabah ve akşam-gece soba/kombi çalışır, öğlen az.
func _saat_k(h: float) -> float:
	if h >= 6.0 and h < 10.0:
		return 1.0
	if h >= 10.0 and h < 16.0:
		return 0.35
	if h >= 16.0 and h < 17.0:
		return 0.65
	if h >= 17.0 or h < 2.0:
		return 1.0
	return 0.55                                # gece 02-06: kombi kısık, soba küllenmiş


func _process(delta: float) -> void:
	if w == null or _mm == null:
		return
	_t += delta
	var ic: bool = w.get("mekan") != null and w.mekan != null and bool(w.mekan.inside)
	if ic or noktalar.is_empty():
		_mm.visible_instance_count = 0
		return
	var nk: float = float(w.night_k) if w.get("night_k") != null else 0.0
	var yagmur: bool = w.main != null and w.main.get("weather") != null and bool(w.main.weather.raining)
	_mat.set_shader_parameter("isik", lerpf(1.0, 0.28, clampf(nk, 0.0, 1.0)))
	_mat.set_shader_parameter("yogun", _saat_k(Game.hour()) * (1.3 if yagmur else 1.0))
	# rüzgâr yönü dakikalar içinde yavaşça döner (lodos/poyraz)
	var ang: float = 0.6 + 0.9 * sin(_t * 0.013)
	var sid: float = 0.7 + 0.3 * sin(_t * 0.05) + (0.5 if yagmur else 0.0)
	_mat.set_shader_parameter("ruzgar", Vector2(cos(ang), sin(ang)) * sid)
	_tara -= delta
	if _tara > 0.0:
		return
	_tara = 0.6
	_yerlestir(int(ADET[_kalite()]))


func _yerlestir(n: int) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		_mm.visible_instance_count = 0
		return
	var cp: Vector3 = cam.global_position
	var ileri: Vector3 = -cam.global_transform.basis.z
	var aday: Array = []
	for k in noktalar.keys():
		var e: Array = noktalar[k]
		var p: Vector3 = e[0]
		var dx: float = p.x - cp.x
		var dz: float = p.z - cp.z
		var d2: float = dx * dx + dz * dz
		if d2 > UZAK * UZAK:
			continue
		# kameranın arkasındakileri geri sırala (yakında olsalar da görünmezler)
		var arka: bool = (dx * ileri.x + dz * ileri.z) < -8.0
		aday.append([d2 + (40000.0 if arka else 0.0), k])
	aday.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var say: int = mini(n, aday.size())
	var i: int = 0
	for j in range(say):
		var k2: Vector2i = aday[j][1]
		var e2: Array = noktalar[k2]
		var p2: Vector3 = e2[0]
		if not bool(e2[2]):
			p2.y += TR.at(p2.x, p2.z)
		var tur: int = int(e2[1])
		var h1: float = absf(sin(float(k2.x) * 12.9898 + float(k2.y) * 78.233) * 43758.5453)
		h1 = h1 - floor(h1)
		var guc: float = 0.55 + 0.45 * h1
		if h1 < 0.18:
			guc = 0.0                            # bazı evlerde soba yanmıyor
		for m in range(TOPAK):
			_mm.set_instance_transform(i, Transform3D(Basis(), p2))
			_mm.set_instance_custom_data(i, Color(fmod(h1 * 7.0 + float(m) / float(TOPAK), 1.0), guc, 1.0 if tur == KOMBI else 0.0, 0.0))
			i += 1
	_mm.visible_instance_count = i
