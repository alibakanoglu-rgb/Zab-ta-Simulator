extends Node
# v258 G-GRAFİK (g): Su gölgelendiricisi ikinci kuşak (world3d/su2.gdshader).
#  * water3d.gd'nin tek deniz malzemesinin shader'ını su2 ile değiştirir; night/wet/land_tex'i water3d yazmaya devam eder.
#  * Bu düğüm saniyede 10 kez gök renklerini (world3d.sky_mat), güneş yönü/rengini, ay yönünü ve kalite ayarını aktarır:
#    altın saatte su turuncu gök yansıtır, güneş yolunda pırıltı, gece ayın gümüş yolu.
#  * Kalite Düşük (0): kısa kırışık dalgalar, yağmur damla halkaları ve kapalı su (Haliç) rengi hesaplanmaz.
#  * Çay bahçesi denizi (cay_bahcesi3d) kendi eski water.gdshader malzemesini kullanır, etkilenmez.
# KAPATMA: ENABLED = false → v38 suyu (water.gdshader) aynen geri gelir.

const ENABLED: bool = true

var w = null                                 # world3d.gd
var _mat: ShaderMaterial = null
var _t: float = 0.0


func setup(world) -> void:
	w = world
	if not ENABLED or w == null or w.city == null:
		return
	var wt = w.city.get("_wt")
	if wt == null or wt.material == null:
		return
	_mat = wt.material
	_mat.shader = load("res://world3d/su2.gdshader")


func _process(delta: float) -> void:
	if _mat == null or w == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.1
	if w.sky_mat != null:
		var sm: ProceduralSkyMaterial = w.sky_mat
		_mat.set_shader_parameter("ust_renk", sm.sky_top_color)
		_mat.set_shader_parameter("ufuk_renk", sm.sky_horizon_color)
	var gece: float = clampf(float(w.night_k), 0.0, 1.0)
	_mat.set_shader_parameter("gun", 1.0 - gece)
	if w.sun != null:
		var gy: Vector3 = w.sun.basis.z       # DirectionalLight3D -Z yönünde parlar; +Z güneşe doğru
		_mat.set_shader_parameter("gunes_yon", gy.normalized())
		_mat.set_shader_parameter("gunes_renk", w.sun.light_color)
	# ay: gokyuzu3d ile aynı basit yay (18.00 doğu, gece yarısı güney, 06.00 batı)
	var a: float = (fposmod(Game.hour() - 18.0, 24.0) / 12.0) * PI
	var ay: Vector3 = Vector3(-cos(a) * 0.8, sin(a) * 0.75 + 0.08, -0.45).normalized()
	_mat.set_shader_parameter("ay_yon", ay)
	var q: int = 1
	var st = w.main.settings if w.main != null else null
	if st != null and st.get("quality") != null:
		q = clampi(int(st.get("quality")), 0, 2)
	_mat.set_shader_parameter("kalite", float(q))
