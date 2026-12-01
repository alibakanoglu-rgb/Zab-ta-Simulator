extends RefCounted
# v99 Ö3-4: Tarlabaşı yıpranması (art/referans/tarlabasi + GOZLEM.md 4. madde).
# semtler.json "yipranma" (0..1) alanı olan semtlerde (Tarlabaşı-Dolapdere 0.9, Kasımpaşa 0.45) taş ve apartman
# binalarının bir kısmı "yıpranmış" işaretlenir: duvar alfası ayrı alt banda kayar (taş 0.22, apartman 0.45 —
# city.gdshader türü değişmez) ve shader o cephede sıvayı dökülmüş gösterir (altından kırmızı tuğla, kopuk kenar,
# su izleri, dipte kir), pencere pervazları solar, bazı pencereler tahtayla kapatılmış, panjur ve kepenkler soyulmuş
# yeşil boyalı olur. Renk solgun bej-griye (#A79E8E) çekilir. Bu binalarda kapalı çıkma ve sokak üstü çamaşır ipi sıklaşır.
# KAPATMA: ENABLED = false (shader yalnız bu alfa bantlarında çalıştığı için o da kendiliğinden kapanır).

const ENABLED: bool = true
const A_WORN_STONE: float = 0.22
const A_WORN_APT: float = 0.45
const FADED: Color = Color(0.65, 0.62, 0.56)
const SEMT = preload("res://world3d/semt3d.gd")


# Bu parsel yıpranmış mı (k: buildings3d tipi; yalnız APT 0 ve STONE 2).
static func is_worn(b, k: int, ax: int, ay: int) -> bool:
	if not ENABLED or (k != 0 and k != 2):
		return false
	var sm: Dictionary = SEMT.at(ax, ay)
	if sm.is_empty():
		return false
	var p: float = float(sm.get("yipranma", 0.0))
	return p > 0.0 and b.city._hash(ax * 3 + 29, ay * 7 + 13) < p


static func wall(c: Color, k: int) -> Color:
	var w: Color = Color(c.r, c.g, c.b).lerp(FADED, 0.55)
	w.a = A_WORN_STONE if k == 2 else A_WORN_APT
	return w
