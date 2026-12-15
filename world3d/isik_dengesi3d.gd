extends RefCounted
# v481 Işık dengesi (gündüz): güneş daha güçlü, gök ışığı (ortam) daha zayıf. Güneşli yüzler sıcak ve parlak,
#  gölgeler gök renginde serin ve derin; eskiden ortam ışığı gölgeleri neredeyse güneşli yüz kadar dolduruyordu,
#  görüntü düz ve soluk duruyordu. Pozlama güneşe göre düşer (genel parlaklık korunur), kontrast biraz artar.
#  Gece ve mekân içinde değişiklik yok. Uzak pus (berrak_hava3d EGRI) orta mesafede inceldi.
# Kapatma: ENABLED = false → v480 ışığı.

const ENABLED: bool = true
const GUNES_K: float = 1.8         # gündüz güneş enerjisi çarpanı (1.15 → 2.07)
const ORTAM_K: float = 0.52        # gündüz gök (ortam) ışığı çarpanı (0.85 → 0.44)
const POZ: float = 0.86            # gündüz pozlama (eski 1.05)
const KONTRAST: float = 1.12       # gündüz kontrast (eski 1.05)
const GOK_UST: Color = Color(0.2, 0.43, 0.8)   # gündüz gök tepesi biraz daha koyu mavi (eski 0.3, 0.52, 0.82)


# world3d._update_daylight → atmosphere3d.update sonunda; değerler her çağrıda baştan kurulduğu için çarpanlar birikmez.
static func uygula(w, day: float) -> void:
	if not ENABLED or w == null or w.env == null or w.sun == null:
		return
	if w.main != null and w.main.has_method("_icerde") and bool(w.main._icerde()):
		return
	var d: float = clampf(day, 0.0, 1.0)
	w.sun.light_energy *= lerpf(1.0, GUNES_K, d)
	w.env.ambient_light_energy *= lerpf(1.0, ORTAM_K, d)
	w.env.tonemap_exposure = lerpf(w.env.tonemap_exposure, POZ, d)
	w.env.adjustment_contrast = lerpf(1.05, KONTRAST, d)
	if w.get("sky_mat") != null:
		w.sky_mat.sky_top_color = w.sky_mat.sky_top_color.lerp(GOK_UST, 0.7 * d)
