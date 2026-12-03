extends Node
# v188 D-GRAFİK (a): Islak yol yansıması + su birikintisi + yağmur damlası halkaları.
# - city.gdshader `islak_parlak` = 1: ıslak asfalt hafif, birikintiler ayna gibi gök/güneş yansıtır,
#   birikintide damla halkaları dalgalanır (yakın 45 m), ıslak sıva/kiremit hafif parlar, cam plazalar güneşi yansıtır.
# - Yüksek kalitede ve zemin ıslakken ekran-uzayı yansıması (SSR): gece sokak lambası, vitrin, far ışıkları
#   birikintide uzayan yansıma bırakır. Kuruyunca SSR kapanır (FPS).
# - Oyuncu çevresinde (≈11 m) yere düşen damlaların açılan halkaları (CPUParticles3D, tek çizim çağrısı).
# KAPATMA: ENABLED = false → shader eski haline döner (SPECULAR 0), SSR ve halkalar hiç kurulmaz.
# Yalnız SSR'yi kapatmak için SSR_ON = false.

const ENABLED: bool = true
const SSR_ON: bool = true
const HALKA_YARICAP_M: float = 11.0

var w                                        # world3d.gd
var _halka: CPUParticles3D = null
var _ssr: bool = false
var _parlak_kuruldu: bool = false            # city malzemesi _ready'de kurulur; ilk karede yazılır


func setup(w3d) -> void:
	w = w3d
	if not ENABLED or w == null:
		return
	_halka = CPUParticles3D.new()
	_halka.amount = 90
	_halka.lifetime = 0.55
	_halka.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_halka.emission_box_extents = Vector3(HALKA_YARICAP_M, 0.0, HALKA_YARICAP_M)
	_halka.direction = Vector3.UP
	_halka.spread = 0.0
	_halka.initial_velocity_min = 0.0
	_halka.initial_velocity_max = 0.0
	_halka.gravity = Vector3.ZERO
	_halka.scale_amount_min = 0.7
	_halka.scale_amount_max = 1.3
	var sc: Curve = Curve.new()
	sc.add_point(Vector2(0.0, 0.15))
	sc.add_point(Vector2(1.0, 1.0))
	_halka.scale_amount_curve = sc
	var gr: Gradient = Gradient.new()
	gr.set_color(0, Color(0.85, 0.88, 0.92, 0.55))
	gr.set_color(1, Color(0.85, 0.88, 0.92, 0.0))
	_halka.color_ramp = gr
	var q: PlaneMesh = PlaneMesh.new()
	q.size = Vector2(0.32, 0.32)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = _halka_doku()
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = mat
	_halka.mesh = q
	_halka.local_coords = false
	_halka.emitting = false
	_halka.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_halka)


# 64 px yumuşak halka (beyaz, alfa kenarda): koddan üretilir, dosya gerekmez.
func _halka_doku() -> ImageTexture:
	var n: int = 64
	var img: Image = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c: float = (n - 1) * 0.5
	for y in range(n):
		for x in range(n):
			var r: float = Vector2(x - c, y - c).length() / c
			var a: float = clampf(1.0 - absf(r - 0.82) / 0.12, 0.0, 1.0)
			a += clampf(1.0 - absf(r - 0.5) / 0.08, 0.0, 1.0) * 0.4    # içte ikinci zayıf halka
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, clampf(a, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


func _kalite() -> int:
	if w.atmo != null and w.atmo.get("quality") != null:
		return int(w.atmo.get("quality"))
	return 1


func _process(_delta: float) -> void:
	if not ENABLED or w == null or w.main == null or w.city == null or w.city.material == null:
		return
	if not _parlak_kuruldu:
		_parlak_kuruldu = true
		w.city.material.set_shader_parameter("islak_parlak", 1.0)
	var wv = w.city.material.get_shader_parameter("wet")
	var wet: float = float(wv) if wv != null else 0.0
	var icerde: bool = w.mekan != null and bool(w.mekan.inside) and not bool(w.mekan.acik_hava)
	var yagmur: bool = bool(w.main.weather.raining) and not icerde
	# SSR: Yüksek kalite + ıslak zemin
	var ssr_ister: bool = SSR_ON and _kalite() >= 2 and wet > 0.15 and not icerde
	if ssr_ister != _ssr and w.env != null:
		_ssr = ssr_ister
		w.env.ssr_enabled = _ssr
		if _ssr:
			w.env.ssr_max_steps = 48
			w.env.ssr_fade_in = 0.15
			w.env.ssr_fade_out = 2.0
			w.env.ssr_depth_tolerance = 0.25
	# damla halkaları: yağarken ve zemin ıslanmışken, yürürken/arabadayken kameranın altındaki zeminde
	if _halka != null:
		var on: bool = yagmur and wet > 0.25 and _kalite() >= 1
		_halka.emitting = on
		if on and w.cam != null and w.player_root != null:
			var cp: Vector3 = w.cam.global_position
			_halka.global_position = Vector3(cp.x, w.player_root.global_position.y + 0.03, cp.z)
