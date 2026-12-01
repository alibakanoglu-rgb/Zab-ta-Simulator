extends RefCounted
# v102 Ö3-7: Üsküdar ahşap evi (art/referans/uskudar + GOZLEM.md 7. madde).
# semtler.json "ahsap_ev" (0..1) alanı olan semtlerde (Üsküdar iç mahalle ve sahil) eski evlerin o kadarı
# Üsküdar ahşap evi olur:
#  - 1-2 üst kat (alçak, yayvan silüet), zemin kat kâgir: moloz taş ya da tuğla rengi düz duvar,
#  - üst katlar yatay ahşap kaplama (kahve/okra) ya da krem sıva; ahşapta duvar alfası 0.12 → city.gdshader her
#    karoda belirgin tahta derzi + tahta ton farkı, pencere yanlarında neredeyse hep ahşap kepenk,
#  - 0.9 m geniş saçak, altında ahşap saçak tablası.
# Cumba, zemin kat kapısı ve parmaklık v96 cumba3d'den gelir.
# KAPATMA: ENABLED = false.

const ENABLED: bool = true
const A_WOOD: float = 0.12
const WOODS: Array = [Color(0.54, 0.35, 0.2), Color(0.70, 0.48, 0.24), Color(0.47, 0.31, 0.19), Color(0.62, 0.42, 0.26)]
const PLASTER: Color = Color(0.88, 0.83, 0.72)
const GROUND: Array = [Color(0.65, 0.54, 0.43), Color(0.69, 0.48, 0.35), Color(0.6, 0.55, 0.48)]
const SOFFIT: Color = Color(0.42, 0.29, 0.18)
const EAVE: float = 0.9
const SEMT = preload("res://world3d/semt3d.gd")


static func is_wood(city, ax: int, ay: int) -> bool:
	if not ENABLED:
		return false
	var sm: Dictionary = SEMT.at(ax, ay)
	if sm.is_empty():
		return false
	var p: float = float(sm.get("ahsap_ev", 0.0))
	return p > 0.0 and city._hash(ax * 7 + 19, ay * 5 + 23) < p


static func upper_color(city, ax: int, ay: int) -> Color:
	var r: float = city._hash(ax + 77, ay + 31)
	if r < 0.3:
		var p: Color = PLASTER
		p.a = 0.15                                   # sıvalı: normal eski ev
		return p
	var c: Color = WOODS[int(r * 100.0) % WOODS.size()]
	c.a = A_WOOD
	return c


static func ground_color(city, ax: int, ay: int) -> Color:
	return GROUND[int(city._hash(ax + 3, ay + 99) * 30.0) % GROUND.size()]


# Saçak altı ahşap tabla: duvardan (od) saçak ucuna (e) yatay, çatı kotunun hemen altında.
# ea / eb = cephe boyunca iki uçtaki saçak taşması (çatı o kadar uzar).
static func soffit(b, sd: SurfaceTool, s: int, od: float, e: float, ea: float, eb: float, h: float) -> void:
	b._q(sd, b._p(s, -ea, od, h - 0.03), b._p(s, 6.0 + eb, od, h - 0.03), b._p(s, 6.0 + eb, e, h - 0.03), b._p(s, -ea, e, h - 0.03), Vector3.DOWN, SOFFIT)
	b._fq(sd, s, -ea, 6.0 + eb, e, h - 0.18, h - 0.02, b._dk(SOFFIT, 1.15))
