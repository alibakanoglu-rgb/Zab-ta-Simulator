extends RefCounted
# v100 Ö3-5: Kadıköy / Moda apartmanı (art/referans/moda + GOZLEM.md 5. madde).
# semtler.json "moda_cephe" (0..1) alanı olan semtlerde (Moda, Fenerbahçe, Bahariye, Kadıköy Çarşı, Yeldeğirmeni)
# apartmanların bir kısmı 1950-70 Moda apartmanı olur:
#  - pastel düz sıva (hardal/okra, krem, açık mavi, bej),
#  - duvar alfası 0.53 (apartman türü korunur) → city.gdshader 3 m'lik YATAY geniş pencere, üç bölmeli beyaz doğrama,
#    üstte beyaz dış sarmal panjur kutusu, bazı panjurlar yarıya kadar inik,
#  - cumba yok; her katta ortada açık balkon (ince ferforje, beyaz döşeme), kapalı balkon yok,
#  - düşük eğimli kırma kiremit çatı daha sık,
#  - zemin katta krem-yeşil-kahve kafe tentesi ve altında kaldırımda masa + sandalyeler.
# KAPATMA: ENABLED = false (shader yalnız bu alfa bandında çalışır, o da kendiliğinden kapanır).

const ENABLED: bool = true
const A_MODA: float = 0.53
const PAL: Array = [Color(0.84, 0.69, 0.38), Color(0.90, 0.86, 0.78), Color(0.56, 0.69, 0.81), Color(0.85, 0.78, 0.66),
	Color(0.80, 0.84, 0.74), Color(0.91, 0.78, 0.70)]
const CAFE: Array = [Color(0.88, 0.84, 0.72), Color(0.22, 0.40, 0.28), Color(0.42, 0.28, 0.18)]
const SEMT = preload("res://world3d/semt3d.gd")


static func is_moda(b, k: int, ax: int, ay: int) -> bool:
	if not ENABLED or k != 0:
		return false
	var sm: Dictionary = SEMT.at(ax, ay)
	if sm.is_empty():
		return false
	var p: float = float(sm.get("moda_cephe", 0.0))
	return p > 0.0 and b.city._hash(ax * 5 + 3, ay * 3 + 41) < p


static func wall(b, ax: int, ay: int) -> Color:
	var c: Color = PAL[int(b.city._hash(ax + 61, ay + 17) * 60.0) % PAL.size()]
	c = c * (0.96 + 0.06 * b.city._hash(ax + 2, ay + 5))
	c.a = A_MODA
	return c


static func awning_color(b) -> Color:
	return CAFE[b.rng.randi() % CAFE.size()]


# Tente altında kaldırımda iki küçük masa + sandalyeler (u0..u0+2.5 tente aralığı).
static func cafe(b, sd: SurfaceTool, s: int, u0: float) -> void:
	var metal: Color = Color(0.2, 0.2, 0.21)
	var top: Color = Color(0.9, 0.9, 0.88) if b.rng.randf() < 0.5 else Color(0.55, 0.4, 0.28)
	var chair: Color = Color(0.25, 0.42, 0.3) if b.rng.randf() < 0.5 else Color(0.62, 0.45, 0.28)
	for j in 2:
		var u: float = u0 + 0.65 + float(j) * 1.25
		var d: float = 0.8
		b._fb(sd, s, u - 0.03, u + 0.03, d - 0.03, d + 0.03, 0.15, 0.85, metal, metal, false)
		b._fb(sd, s, u - 0.3, u + 0.3, d - 0.3, d + 0.3, 0.85, 0.89, top, b._dk(top, 0.8), true)
		for side in [-1.0, 1.0]:
			var cu: float = u + float(side) * 0.48
			b._fb(sd, s, cu - 0.18, cu + 0.18, d - 0.18, d + 0.18, 0.55, 0.6, chair, b._dk(chair, 0.8), true)
			var bu: float = cu + float(side) * 0.15
			b._fb(sd, s, bu - 0.03, bu + 0.03, d - 0.18, d + 0.18, 0.6, 1.0, chair, chair, false)
			b._fb(sd, s, cu - 0.16, cu + 0.16, d - 0.16, d + 0.16, 0.15, 0.55, b._dk(metal, 1.2), metal, false)
