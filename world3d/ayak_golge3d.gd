extends Node3D
# v215 D-GRAFİK: İskeletli karakterlerin ayak altı temas gölgesi ("kalabalıkta gölgeler").
#  * Karakter modelleri (karakter3d.gd) performans için gölge düşürmüyor; bu yüzden yerde "yüzüyor" gibi duruyorlardı.
#    karakter3d.hazirla() her hazır modeli buraya kaydeder; bu sistem kameranın 45 m çevresindeki görünür modellerin
#    ayak hizasına yumuşak kenarlı koyu bir leke (temas gölgesi) çizer. Tek MultiMesh, tek çizim çağrısı.
#  * Gölge güneşin tersine hafif kayar ve gün ortasında kısa-koyu, sabah/akşam uzun-silik olur; gece sokak lambası
#    altında yumuşak ve silik kalır. İç mekânlarda (kahvehane, banka, düğün salonu...) da çalışır.
#  * Oturan (koltuk/sandalye) ya da araç içindeki modellerde de gölge kökte çizilir; araç gövdesi örter.
#  * v271: (a) uzaktaki MultiMesh kalabalığının (30 m ötesi kutu gövdeli yayalar) ayağına da leke: world3d._update_npcs
#    görünür yaya noktalarını `kalabalik` listesine yazar, 70 m'ye kadar mesafeyle incelen leke çizilir (UZAK_KALABALIK).
#    (b) Yokuşta ve rampada leke zemine yatar: arazi eğimi (terrain3d) örneklenip leke yüzey normaline döndürülür (EGIM).
# KAPATMA: ENABLED = false (karakter3d kayıt yapmaz, gölge çizilmez). Yalnız uzak kalabalık: UZAK_KALABALIK = false;
#   yalnız eğim: EGIM = false.

const ENABLED: bool = true
const AZAMI: int = 280
const UZAK: float = 45.0
const UZAK_KALABALIK: bool = true
const KAL_UZAK: float = 70.0
const EGIM: bool = true
const TR3 = preload("res://world3d/terrain3d.gd")

static var kayit: Array = []                 # Node3D (karakter kökleri)
static var kalabalik: Array = []             # v271: Vector3, MultiMesh yayaların ayak noktası (world3d her kare yazar)


static func kal_temizle() -> void:
	kalabalik.clear()


static func kal_ekle(p: Vector3) -> void:
	if ENABLED and UZAK_KALABALIK and kalabalik.size() < 600:
		kalabalik.append(p)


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
	if cam == null or (kayit.is_empty() and kalabalik.is_empty()):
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
		if EGIM and not ic:
			bs = _yatir(bs, mrk)
		_mm.set_instance_transform(i, Transform3D(bs, mrk))
		_mm.set_instance_custom_data(i, Color(g, 0.0, 0.0, 0.0))
		i += 1
	# v271: uzak kalabalık (modelsiz yayalar); yakındakiler zaten modelle çizildi
	if UZAK_KALABALIK and not ic:
		var yon2: Vector2 = kay.normalized() if kay.length_squared() > 0.0001 else Vector2(0.0, 1.0)
		var bk: Basis = Basis(Vector3(yon2.x, 0.0, yon2.y) * (0.7 * uzun), Vector3.UP, Vector3(-yon2.y, 0.0, yon2.x) * 0.7)
		for q in kalabalik:
			if i >= AZAMI:
				break
			var kp: Vector3 = q
			var ex: float = kp.x - cp.x
			var ez: float = kp.z - cp.z
			var e2: float = ex * ex + ez * ez
			if e2 > KAL_UZAK * KAL_UZAK:
				continue
			var g2: float = (1.0 - smoothstep(KAL_UZAK * 0.6, KAL_UZAK, sqrt(e2))) * 0.85
			var km: Vector3 = Vector3(kp.x + kay.x, kp.y + 0.04, kp.z + kay.y)
			var kb: Basis = _yatir(bk, km) if EGIM else bk
			_mm.set_instance_transform(i, Transform3D(kb, km))
			_mm.set_instance_custom_data(i, Color(g2, 0.0, 0.0, 0.0))
			i += 1
	_mm.visible_instance_count = i


# v271: lekeyi arazi eğimine yatır (düzde dokunmaz).
func _yatir(bs: Basis, p: Vector3) -> Basis:
	if not TR3.ENABLED:
		return bs
	var hx: float = TR3.at(p.x + 0.5, p.z) - TR3.at(p.x - 0.5, p.z)
	var hz: float = TR3.at(p.x, p.z + 0.5) - TR3.at(p.x, p.z - 0.5)
	if absf(hx) < 0.01 and absf(hz) < 0.01:
		return bs
	var n: Vector3 = Vector3(-hx, 1.0, -hz).normalized()
	return Basis(Quaternion(Vector3.UP, n)) * bs
