extends Node
# v184 D-GRAFİK (b): Bulutlu gökyüzü + gece yıldız ve ay (world3d/gokyuzu.gdshader).
#  * world3d.gd ProceduralSkyMaterial'ı (sky_mat) güncellemeye devam eder (gün ışığı, altın saat, yağmurda gri gök);
#    bu düğüm o renkleri okuyup kendi gök gölgelendiricisine aktarır, gökyüzü malzemesini değiştirir.
#  * Bulut kapsaması güne göre değişir (her gün biraz farklı), yağmurda kapalı ve gri; bulutlar oyun saatine göre kayar.
#  * Gece: yıldızlar (kırpışır), evreli ay (Game.day ile 30 günlük döngü), ufukta şehir ışığı parlaması.
#  * Performans: uniform'lar saniyede 10 kez yazılır; Sky işleme kipi INCREMENTAL (yansıma/ortam birkaç karede güncellenir).
# KAPATMA: ENABLED = false → eski ProceduralSky (görüntü v183 ile aynı).

const ENABLED: bool = true

var w = null                                 # world3d.gd
var _mat: ShaderMaterial = null
var _t: float = 0.0
var _kirp: float = 0.0
var _yag: float = 0.0


func setup(world) -> void:
	w = world
	if not ENABLED or w == null or w.env == null or w.env.sky == null:
		return
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://world3d/gokyuzu.gdshader")
	w.env.sky.sky_material = _mat
	w.env.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL


func _process(delta: float) -> void:
	if _mat == null or w == null or w.main == null or w.sky_mat == null:
		return
	_kirp += delta
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.1
	var sm: ProceduralSkyMaterial = w.sky_mat
	_mat.set_shader_parameter("ust_renk", sm.sky_top_color)
	_mat.set_shader_parameter("ufuk_renk", sm.sky_horizon_color)
	_mat.set_shader_parameter("yer_renk", sm.ground_bottom_color.lerp(sm.ground_horizon_color, 0.3))
	var gece: float = clampf(float(w.night_k), 0.0, 1.0)
	_mat.set_shader_parameter("gece", gece)
	var yagiyor: bool = bool(w.main.weather.raining)
	_yag = move_toward(_yag, 1.0 if yagiyor else 0.0, 0.1 / (10.0 if yagiyor else 30.0))
	_mat.set_shader_parameter("yagmur", _yag)
	# günün bulut karakteri: açık (0.25) ... parçalı (0.55); yağmurda 0.95
	var g: float = fposmod(sin(float(Game.day) * 12.9898) * 43758.5453, 1.0)
	_mat.set_shader_parameter("kapsama", lerpf(0.25 + 0.3 * g, 0.95, _yag))
	var dk: float = float(Game.day) * 1440.0 + Game.hour() * 60.0
	_mat.set_shader_parameter("zaman", fmod(dk, 100000.0) * 0.6)
	_mat.set_shader_parameter("kirp", fmod(_kirp, 1000.0))
	# ay: 18.00'de doğuda doğar, gece yarısı güneyde tepede, 06.00'da batıda batar (basit yay)
	var a: float = (fposmod(Game.hour() - 18.0, 24.0) / 12.0) * PI
	var yuk: float = sin(a) * 0.75 + 0.08
	var ay: Vector3 = Vector3(-cos(a) * 0.8, yuk, -0.45).normalized()
	_mat.set_shader_parameter("ay_yon", ay)
	_mat.set_shader_parameter("ay_evre", fposmod(float(Game.day) / 29.5 + 0.35, 1.0))
