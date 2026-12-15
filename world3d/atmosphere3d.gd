extends Node3D
# v39 H8: Atmosfer ve ışık. world3d.gd kurar; _update_daylight sonunda update() çağrılır.
# - Ton eşleme ACES + pozlama, hafif renk düzeltme (doygunluk/kontrast), kaliteye göre SSAO, glow, FXAA/MSAA.
# - Gün doğumu (pembe-turuncu) ve gün batımı (altın saat) renk geçişi: güneş, gök ufku, sis, ortam ışığı.
# - Gece: oyuncuya en yakın sokak lambalarına gerçek ışık (OmniLight3D havuzu) → kaldırımda ışık havuzları.
# - Grafik kalitesi (Esc menüsü, G tuşu): 0 Düşük, 1 Orta, 2 Yüksek (ui/settings.gd kaydeder).
# KAPATMA: ENABLED = false → v38 ışığı (Filmic, sabit glow, lamba ışığı yok).

const ENABLED: bool = true
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const EKES = preload("res://world3d/elektrik_kesinti3d.gd")   # v245
const T_STREET: int = 1
const T_ROAD: int = 5
const NB: Array = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const POOL: Array = [0, 8, 16, 24]           # kaliteye göre lamba ışığı sayısı (v462: Ultra 24)
const SHADOW_M: Array = [80.0, 140.0, 220.0, 220.0]   # v462 Ultra: golge_kalite3d ×1,35 uygular
const QNAME: Array = ["Düşük", "Orta", "Yüksek", "Ultra"]
const ULTRA = preload("res://world3d/ultra3d.gd")   # v462 Ultra kademesi + anizotropi (ULTRA.ENABLED)
const LAMP_COL: Color = Color(1.0, 0.82, 0.58)
const MED_LIGHTS: bool = true                # v46 H8b: refüj direklerine de ışık (false: yalnız sokak lambaları)

var w                                        # world3d.gd
var quality: int = 1
var _lights: Array = []
var _scan: float = 0.0
var _night: float = 0.0


func setup(w3d) -> void:
	w = w3d
	if not ENABLED:
		return
	var st = w.main.settings if w.main != null else null
	if st != null and st.get("quality") != null:
		quality = clampi(int(st.get("quality")), 0, 3)
	for i in POOL[3]:
		var l: OmniLight3D = OmniLight3D.new()
		# v394 (kullanıcı 10.12 "ışıklandırma bir garip"): eski 10 m / 1.4 sönüm lambanın dibini beyaza patlatıp 5 m ötede
		# karanlığa düşüyordu (beyaz masa, araç tavanı yanıp hale saçıyordu). Şimdi daha geniş, daha yumuşak, daha az parlak.
		l.omni_range = 13.0
		l.omni_attenuation = 0.85
		l.light_color = LAMP_COL
		l.shadow_enabled = false
		l.light_specular = 0.12                   # v394: ıslak/parlak yüzeyde beyaz leke yapmasın
		l.visible = false
		add_child(l)
		_lights.append(l)
	set_quality(quality)


func set_quality(q: int) -> void:
	quality = clampi(q, 0, 3)
	if not ENABLED or w == null or w.env == null:
		return
	var env: Environment = w.env
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.tonemap_white = 6.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.adjustment_contrast = 1.05
	env.glow_enabled = quality >= 1
	env.glow_intensity = 0.7
	env.glow_bloom = 0.015
	env.glow_hdr_threshold = 1.4             # v394: yalnız gerçekten parlayanlar (lamba başı, far) hale saçsın
	env.ssao_enabled = quality >= 2
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.6
	env.ssao_light_affect = 0.15
	if w.sun != null:
		w.sun.directional_shadow_max_distance = SHADOW_M[quality]
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if quality >= 1 else Viewport.SCREEN_SPACE_AA_DISABLED
		vp.msaa_3d = Viewport.MSAA_2X if quality == 2 or (quality >= 3 and not ULTRA.ENABLED) else Viewport.MSAA_DISABLED   # v462 Ultra: FSR 2 doğal AA
	for i in _lights.size():
		var l: OmniLight3D = _lights[i]
		if i >= POOL[quality]:
			l.visible = false
	if w.get("gfx") != null:
		w.gfx.uygula(quality)                 # v171: ek görüntü katmanı kaliteyi izler
	ULTRA.uygula(w, vp, quality)              # v462: Ultra (SDFGI, SSR, pozlama) + her kademede anizotropi


static func quality_name(q: int) -> String:
	return String(QNAME[clampi(q, 0, 3)])


# h saat, elev güneş yüksekliği (-1..1), day 0..1 (world3d._update_daylight).
func update(h: float, elev: float, day: float) -> void:
	if not ENABLED or w == null:
		return
	_night = 1.0 - day
	# alçak güneş: 0 yüksekte, 1 ufukta (gün içindeyken)
	var low: float = clampf(1.0 - elev / 0.38, 0.0, 1.0) * clampf(day * 1.6, 0.0, 1.0)
	var morning: bool = h < 12.0
	var warm: Color = Color(1.0, 0.66, 0.46) if morning else Color(1.0, 0.58, 0.3)
	var hz: Color = Color(0.98, 0.7, 0.62) if morning else Color(1.0, 0.6, 0.34)
	w.sun.light_color = w.sun.light_color.lerp(warm, low * 0.75)
	w.sky_mat.sky_horizon_color = w.sky_mat.sky_horizon_color.lerp(hz, low * 0.6)
	w.sky_mat.ground_horizon_color = w.sky_mat.sky_horizon_color
	w.env.fog_light_color = w.env.fog_light_color.lerp(hz.darkened(0.15), low * 0.5)
	w.env.ambient_light_color = Color(0.62, 0.68, 0.86).lerp(Color(1.0, 0.92, 0.84), day)
	w.env.tonemap_exposure = lerpf(1.25, 1.05, day)     # gece biraz açık: karanlıkta da şehir okunsun
	w.env.adjustment_saturation = 1.08 + low * 0.12 - _night * 0.12
	ULTRA.guncelle(w)                         # v462: iç mekânda SDFGI kapalı, Ultra'da SSR açık
	preload("res://world3d/isik_dengesi3d.gd").uygula(w, day)   # v481 gündüz güneş/gölge dengesi (isik_dengesi3d.gd ENABLED)
	_update_lamps()


# En yakın sokak lambalarına ışık: city3d._lamp ile aynı yer (kaldırım şeridi ortası + yola 1.2 m kol, 5 m).
func _update_lamps() -> void:
	var n: int = POOL[quality]
	if n == 0 or _night < 0.3:
		for l in _lights:
			(l as OmniLight3D).visible = false
		return
	_scan -= get_process_delta_time()
	var energy: float = clampf((_night - 0.3) / 0.4, 0.0, 1.0) * 1.05   # v394: 1.8 → yakın yüzeyler patlıyordu
	if _scan > 0.0:
		for i in n:
			var l2: OmniLight3D = _lights[i]
			if l2.visible:
				l2.light_energy = energy
		return
	_scan = 0.4
	var city = w.city
	if city == null or w.cam == null:
		return
	var cp: Vector3 = w.cam.global_position
	var ctx: int = int(floor(cp.x / 6.0))
	var cty: int = int(floor(cp.z / 6.0))
	var found: Array = []
	for ty in range(cty - 9, cty + 10):
		for tx in range(ctx - 9, ctx + 10):
			if (tx * 7 + ty * 3) % 4 != 0:
				continue
			if EKES.karanlik_karo(tx, ty):          # v245 elektrik kesintisi: lamba sönük
				continue
			var t: int = city.t_at(tx, ty)
			if t != T_STREET and t != T_ROAD:
				continue
			for s in 4:
				var nv: Vector2i = NB[s]
				if not city._is_build(city.t_at(tx + nv.x, ty + nv.y)):
					continue
				var p: Vector3 = Vector3(float(tx) * 6.0 + 3.0, 4.6, float(ty) * 6.0 + 3.0)
				match s:
					0:
						p.x = float(tx) * 6.0 + 1.9
					1:
						p.x = float(tx) * 6.0 + 4.1
					2:
						p.z = float(ty) * 6.0 + 1.9
					3:
						p.z = float(ty) * 6.0 + 4.1
				p.y += TR.at(p.x, p.z)                  # v56: lamba ışığı yokuşta direğin başında
				found.append([cp.distance_squared_to(p), p])
	if MED_LIGHTS:
		for mp in preload("res://world3d/medians3d.gd").lamps:
			var mv: Vector3 = mp
			mv.y += TR.at(mv.x, mv.z)
			if EKES.karanlik(Vector2(mv.x, mv.z)):     # v268 kesintide refüj direği de söner
				continue
			var md: float = cp.distance_squared_to(mv)
			if md < 3600.0:
				found.append([md, mv])          # v46 H8b: refüj direkleri de ışık havuzu verir (60 m içi)
	found.sort_custom(func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for i in _lights.size():
		var l3: OmniLight3D = _lights[i]
		if i < n and i < found.size():
			var e: Array = found[i]
			l3.position = e[1]
			l3.light_energy = energy
			l3.visible = true
		else:
			l3.visible = false
