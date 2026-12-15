extends RefCounted
# v465 "berrak hava": derinlik sisi. Eskiden üstel sis (yoğunluk 0.0017) 300 m'de manzaranın %40'ını süt beyazına
# boğuyordu. Artık BAS metreye kadar sis yok, SON metrede (kamera uzak sınırı 1200 m) tam: yakın ve orta mesafe
# net, şehrin kenarı gökyüzüne erir (hava perspektifi gök rengini verir). Yağmurda sis yaklaşır.
# Kapatma: ENABLED = false → v464 üstel sis.
const ENABLED: bool = true
const BAS: float = 180.0
const SON: float = 1100.0
const EGRI: float = 1.8                     # v481: 1.3 → 1.8, pus orta mesafede incelir, şehrin kenarında yine tam


# wet: 0 kuru, 1 sağanak. Kuru havada far_city3d, her karede rain_look3d çağırır.
static func sis(env: Environment, wet: float) -> void:
	if env == null:
		return
	if not ENABLED:
		env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		env.fog_density = preload("res://world3d/far_city3d.gd").FOG_DENSITY + 0.0026 * wet
		return
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_density = 1.0                      # derinlik kipinde: SON'daki en çok örtme
	env.fog_depth_begin = lerpf(BAS, 25.0, wet)
	env.fog_depth_end = lerpf(SON, 420.0, wet)
	env.fog_depth_curve = EGRI


static func acik() -> bool:
	return ENABLED
