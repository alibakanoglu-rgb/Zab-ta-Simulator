extends RefCounted
# v462 G-GRAFİK: ULTRA kademesi (RTX 4070/5070 Ti sınıfı kartlar) + her kademede doku netliği.
#  Esc → G: Düşük / Orta / Yüksek / Ultra. Ultra, Yüksek'in üstüne:
#   * SDFGI küresel aydınlatma: güneş ve gök ışığı duvardan duvara seker (dar sokak gölgede ama simsiyah değil,
#     sarı cephe yere sıcak ışık yansıtır). 6 kademe, en yakın hücre 25 cm, ~500 m'ye kadar. İç mekânda kapanır.
#   * SSR yansımaları kuru havada da açık (cam, cilalı taş, su birikintisi), pürüzlü yansıma kalitesi yüksek.
#   * SSAO "ultra", SSIL "yüksek" tam çözünürlükte; hacimsel sis 128x128 ızgara (daha keskin güneş huzmesi).
#   * Otomatik pozlama (göz uyumu, POZLAMA_ON): kapalı yerden aydınlığa çıkınca göz kısa süre kamaşır (±0,7 EV).
#     v463: ilk denemede görüntüyü soldurduğu için şimdilik kapalı.
#   * Kenar yumuşatma "otomatik"te FSR 2 doğal çözünürlükte (%100): en net ve kıpırtısız kenarlar (olcekleme3d.gd).
#   * Gölge "otomatik"te Ultra (8192 atlas, yumuşak yarı gölge; golge_kalite3d.gd), 24 sokak lambası ışığı.
#  Her kademede: zemin/cephe dokularında anizotropik süzme (Düşük 2x, Orta 4x, Yüksek 8x, Ultra 16x): yere yatık
#   bakışta asfalt, kaldırım taşı ve sıva bulanık/pikselli değil net görünür (city.gdshader *_anisotropic).
# Bağlar: atmosphere3d.gd (set_quality → uygula, update → guncelle). KAPATMA: ENABLED = false → Ultra seçilse de
#  Yüksek gibi davranır, anizotropi Godot varsayılanı.

const ENABLED: bool = true
const POZLAMA_ON: bool = false      # v463: otomatik pozlama ilk denemede görüntüyü soldurdu; ayarlanana kadar kapalı
const SDFGI_ON: bool = false   # v469: Ali'nin kartında (v466) gölgedeki cepheler simsiyah çıktı; Yüksek daha iyi görünüyordu. SSAO/SSIL/SSR/gölge Ultra kalır
const ANISO: Array = [Viewport.ANISOTROPY_2X, Viewport.ANISOTROPY_4X, Viewport.ANISOTROPY_8X, Viewport.ANISOTROPY_16X]

static var _ultra: bool = false
static var _ic: bool = false
static var _attr: CameraAttributesPractical = null


static func uygula(w, vp: Viewport, q: int) -> void:
	if not ENABLED or w == null or w.env == null:
		return
	q = clampi(q, 0, 3)
	if vp != null:
		vp.anisotropic_filtering_level = ANISO[q]
		vp.mesh_lod_threshold = 0.6 if q >= 3 else 1.0
	_ultra = q >= 3
	var env: Environment = w.env
	if _ultra:
		RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_ULTRA, false, 0.5, 3, 60.0, 300.0)
		RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_HIGH, false, 0.5, 4, 60.0, 300.0)
		RenderingServer.environment_set_volumetric_fog_volume_size(128, 128)
		RenderingServer.environment_set_ssr_roughness_quality(RenderingServer.ENV_SSR_ROUGHNESS_QUALITY_HIGH)
		RenderingServer.environment_set_sdfgi_ray_count(RenderingServer.ENV_SDFGI_RAY_COUNT_64)
		RenderingServer.environment_set_sdfgi_frames_to_converge(RenderingServer.ENV_SDFGI_CONVERGE_IN_20_FRAMES)
	else:
		# Godot varsayılanları (proje ayarlarında değiştirilmemiş)
		RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM, true, 0.5, 2, 50.0, 300.0)
		RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_MEDIUM, true, 0.5, 4, 50.0, 300.0)
		RenderingServer.environment_set_volumetric_fog_volume_size(64, 64)
		RenderingServer.environment_set_ssr_roughness_quality(RenderingServer.ENV_SSR_ROUGHNESS_QUALITY_LOW)
	RenderingServer.environment_set_volumetric_fog_filter_active(true)
	env.sdfgi_use_occlusion = true
	env.sdfgi_read_sky_light = true
	env.sdfgi_cascades = 6
	env.sdfgi_min_cell_size = 0.25
	env.sdfgi_y_scale = Environment.SDFGI_Y_SCALE_75_PERCENT
	env.sdfgi_energy = 1.5                    # v463: 0.9 gölgedeki cepheleri lacivert-siyaha düşürüyordu
	env.sdfgi_bounce_feedback = 0.45
	env.sdfgi_normal_bias = 1.1
	env.sdfgi_probe_bias = 1.1
	env.volumetric_fog_gi_inject = 0.0 if q >= 3 else 1.0   # v463: SDFGI ışığı hacimsel sise basılınca her yer süt beyazı oluyordu
	_ic = false
	_gi_ayarla(w)
	_pozlama(w)


# Her kare (atmosphere3d.update): iç mekâna girince SDFGI kapanır (yer altındaki oda gök ışığı görmez, kararır),
#  çıkınca açılır; Ultra'da SSR kuru havada da açık kalır (islak3d yağmur bitince kapatır).
static func guncelle(w) -> void:
	if not ENABLED or not _ultra or w == null or w.env == null:
		return
	var ic: bool = false
	if w.main != null and w.main.has_method("_icerde"):
		ic = bool(w.main._icerde())
	if ic != _ic:
		_ic = ic
		_gi_ayarla(w)
	if not ic and not w.env.ssr_enabled:
		w.env.ssr_enabled = true
		w.env.ssr_max_steps = 64
		w.env.ssr_fade_in = 0.15
		w.env.ssr_fade_out = 2.0
		w.env.ssr_depth_tolerance = 0.2


static func _gi_ayarla(w) -> void:
	w.env.sdfgi_enabled = SDFGI_ON and _ultra and not _ic
	if _ultra and not _ic:
		w.env.ssr_enabled = true
		w.env.ssr_max_steps = 64
		w.env.ssr_fade_in = 0.15
		w.env.ssr_fade_out = 2.0
		w.env.ssr_depth_tolerance = 0.2


static func _pozlama(w) -> void:
	if w.get("cam") == null or w.cam == null:
		return
	if not _ultra or not POZLAMA_ON:
		if w.cam.attributes == _attr and _attr != null:
			w.cam.attributes = null
		return
	if _attr == null:
		_attr = CameraAttributesPractical.new()
		_attr.auto_exposure_enabled = true
		_attr.auto_exposure_scale = 0.4
		_attr.auto_exposure_speed = 0.6
		_attr.auto_exposure_min_sensitivity = 62.0      # ~ -0,7 EV: karanlıkta biraz açılır
		_attr.auto_exposure_max_sensitivity = 160.0     # ~ +0,7 EV: aydınlıkta biraz kısılır
	if w.cam.attributes == null:
		w.cam.attributes = _attr


static func ultra() -> bool:
	return ENABLED and _ultra
