extends RefCounted
# v417 L1-d (gerçekçilik): Köşe taşı dişlemesi. Taş binaların (buildings3d STONE: 19. yy kâgir apartmanları,
# Beyoğlu/Galata/Karaköy) iki cephesi de sokağa bakan köşelerinde, zemin kat üstünden saçağa kadar iri kesme taş
# bloklar: her sıra 40 cm (2 cm derz), bir sıra uzun kol (90 cm) bir yüzde, kısa kol (45 cm) öteki yüzde; bir
# sonraki sırada yer değiştirir (klasik "dişli" köşe). Bloklar cepheden 3.5 cm taşar, duvardan bir ton açık.
# Köşe alfası 1.0 (city.gdshader pencere deseni çizmez, düz taş). Yalnız köşe karolarında, sıra başına 2 kutu.
# Bağlantı: buildings3d._build_tile içinde tek satır. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const SIRA: float = 0.42
const DERZ: float = 0.02
const TASMA: float = 0.035
const UZUN: float = 0.9
const KISA: float = 0.45
const ACIK: Color = Color(0.9, 0.87, 0.8)
# köşe: [kenar a, kenar b, x işareti (0 batı → -1), z işareti (2 kuzey → -1)]
const KOSELER: Array = [[0, 2, -1.0, -1.0], [1, 2, 1.0, -1.0], [0, 3, -1.0, 1.0], [1, 3, 1.0, 1.0]]


static func ekle(b, sd: SurfaceTool, street: Array, gh: float, h: float, wall: Color) -> void:
	if not ENABLED:
		return
	var renk: Color = Color(wall.r, wall.g, wall.b).lerp(ACIK, 0.35)
	renk.a = 1.0
	var yan: Color = b._dk(renk, 0.92)
	yan.a = 1.0
	var y0: float = gh + 0.2     # zemin kat silmesinin üstü
	var y1: float = h - 1.0     # korniş dişli bandının altı
	var n: int = int(floorf((y1 - y0) / SIRA))
	if n < 3:
		return
	for k in KOSELER:
		if not (bool(street[int(k[0])]) and bool(street[int(k[1])])):
			continue
		var ox: float = float(k[2])
		var oz: float = float(k[3])
		var px: float = b._x0 + (b.TILE if ox > 0.0 else 0.0)
		var pz: float = b._z0 + (b.TILE if oz > 0.0 else 0.0)
		for i in n:
			var ya: float = y0 + float(i) * SIRA
			var yb: float = ya + SIRA - DERZ
			var lx: float = UZUN if i % 2 == 0 else KISA
			var lz: float = KISA if i % 2 == 0 else UZUN
			# x boyunca uzanan kol (kuzey/güney yüzünde)
			_kutu(b, sd, px + ox * TASMA, px - ox * lx, pz + oz * TASMA, pz - oz * 0.02, ya, yb, renk, yan)
			# z boyunca uzanan kol (batı/doğu yüzünde)
			_kutu(b, sd, px + ox * TASMA, px - ox * 0.02, pz + oz * TASMA, pz - oz * lz, ya, yb, renk, yan)


static func _kutu(b, sd: SurfaceTool, xa: float, xb: float, za: float, zb: float, ya: float, yb: float, ust: Color, yan: Color) -> void:
	b._box(sd, minf(xa, xb), minf(za, zb), maxf(xa, xb), maxf(za, zb), ya, yb, ust, yan, true)
