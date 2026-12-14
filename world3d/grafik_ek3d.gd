extends Node
# v171 G: Ek görüntü kalitesi katmanı (atmosphere3d'nin üstüne, ayrı dosya).
# - Son görüntü işleme (post.gdshader): vinyet, film greni, lens kenar renk sapması, yumuşak S eğrisi. Orta ve Yüksek.
# - Hava perspektifi: uzak binalar mavimsi siste erir (fog_aerial_perspective) — derinlik hissi. Orta ve Yüksek.
# - Yüksek kalite: SSIL (ışığın yüzeylerden sekmesi), hacimsel sis + güneş ışınları (alçak güneşte belirgin).
# - Gece daha güçlü vinyet, yağmurda hafif daha koyu/sisli.
# Kalite Esc → G ile değişir (ui/settings.gd → atmosphere3d.set_quality → uygula()).
# KAPATMA: ENABLED = false → bu dosyanın hiçbir etkisi kalmaz. Yalnız Yüksek'teki ağır efektler: AGIR = false.

const BH = preload("res://world3d/berrak_hava3d.gd")
const ENABLED: bool = true
const AGIR: bool = true                      # SSIL + hacimsel sis (yalnız kalite 2)
const RD = preload("res://world3d/renk_derece3d.gd")

var w                                        # world3d.gd
var _layer: CanvasLayer = null
var _rect: ColorRect = null
var _mat: ShaderMaterial = null
var _t: float = 0.0
var _q: int = 1


func setup(w3d) -> void:
	w = w3d
	if not ENABLED:
		return
	_layer = CanvasLayer.new()
	_layer.layer = 1                          # HUD (5) ve menülerin altında, 3D görüntünün üstünde
	add_child(_layer)
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://world3d/post.gdshader")
	_rect.material = _mat
	_layer.add_child(_rect)
	var st = w.main.settings if w.main != null else null
	if st != null and st.get("quality") != null:
		_q = clampi(int(st.get("quality")), 0, 2)
	uygula(_q)


# Kalite değişince atmosphere3d.set_quality çağırır.
func uygula(q: int) -> void:
	_q = clampi(q, 0, 2)
	if not ENABLED or w == null or w.env == null:
		return
	if _rect != null:
		_rect.visible = _q >= 1
	var env: Environment = w.env
	env.fog_aerial_perspective = (0.6 if BH.acik() else 0.35) if _q >= 1 else 0.0   # v465: uzak kenar gök rengine erir
	env.fog_sky_affect = 0.6
	var agir: bool = AGIR and _q >= 2
	env.ssil_enabled = agir
	env.ssil_radius = 4.0
	env.ssil_intensity = 0.9
	env.volumetric_fog_enabled = agir
	env.volumetric_fog_density = 0.004
	env.volumetric_fog_length = 140.0
	env.volumetric_fog_anisotropy = 0.55
	env.volumetric_fog_albedo = Color(0.9, 0.92, 0.96)
	if w.sun != null:
		w.sun.light_volumetric_fog_energy = 1.0 if agir else 0.0


# h saat, elev güneş yüksekliği (-1..1), day 0..1 — world3d._update_daylight sonunda.
func update(h: float, elev: float, day: float) -> void:
	if not ENABLED or _mat == null:
		return
	var yagmur: bool = w.main != null and w.main.weather != null and bool(w.main.weather.raining)
	var gece: float = 1.0 - day
	_mat.set_shader_parameter("vinyet", 0.26 + gece * 0.16 + (0.05 if yagmur else 0.0))
	var ultra: bool = preload("res://world3d/ultra3d.gd").ultra()
	_mat.set_shader_parameter("gren", (0.006 + gece * 0.006) if ultra else (0.016 + gece * 0.012))   # v462 Ultra: daha temiz görüntü
	_mat.set_shader_parameter("sapma", 0.0005 if ultra else 0.0009)   # v462: Yüksek'te 0.0014 kenarları bulandırıyordu
	RD.uygula(_mat, h, yagmur)                 # v181: saate göre renk derecelendirme (RD.ENABLED)
	if _q >= 2 and AGIR and w.env != null:
		var low: float = clampf(1.0 - elev / 0.38, 0.0, 1.0) * clampf(day * 1.6, 0.0, 1.0)
		# alçak güneşte ışın demetleri belirgin, öğlen ve gece hafif
		w.env.volumetric_fog_density = (0.0007 if BH.acik() else 0.0014) + low * 0.005 + (0.0015 if yagmur else 0.0)   # v465: öğlen pus yarıya   # v463: öğlen 0.003 → 0.0014 (süt beyazı pus azaldı), alçak güneşte huzme kalır
		w.sun.light_volumetric_fog_energy = 0.6 + low * 1.6


func _process(delta: float) -> void:
	if _mat == null or not _rect.visible:
		return
	_t = fmod(_t + delta, 100.0)
	_mat.set_shader_parameter("zaman", _t)
