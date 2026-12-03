extends RefCounted
# v103 Ö3-8: Eminönü çarşı zemin katı (art/referans/eminonu + GOZLEM.md 8. madde).
# semtler.json "carsi" (0..1) alanı olan semtlerde (Eminönü 0.9, Sirkeci 0.6, Aksaray 0.6, Kadıköy Çarşı 0.5,
# Beşiktaş 0.35) apartman ve taş binaların o kadarında zemin kat çarşı dükkânı olur:
#  - kesintisiz tente dizisi (bordo / bej / koyu yeşil, cephe boyunca boşluksuz, 1.5 m derin),
#  - sokağa dik çıkan bayrak tabela (renkli pano, beyaz şerit),
#  - dükkân önüne taşan mal: koli yığını, mavi branda örtülü ya da açık sergi tezgâhı, kova/çuval sırası,
#    tente kenarından sarkan renkli tekstil.
# facade_life3d.side tente döngüsü çağırır (b._carsi). KAPATMA: ENABLED = false.

const ENABLED: bool = true
const AWN: Array = [Color(0.49, 0.17, 0.17), Color(0.78, 0.71, 0.54), Color(0.2, 0.33, 0.25), Color(0.49, 0.17, 0.17)]
const BOARD: Array = [Color(0.75, 0.12, 0.1), Color(0.12, 0.3, 0.62), Color(0.95, 0.78, 0.12), Color(0.15, 0.45, 0.25)]
const WARES: Array = [Color(0.9, 0.3, 0.2), Color(0.95, 0.8, 0.2), Color(0.3, 0.6, 0.85), Color(0.92, 0.92, 0.9), Color(0.55, 0.3, 0.6), Color(0.35, 0.65, 0.3)]
const BOX: Color = Color(0.68, 0.53, 0.34)
const TARP: Color = Color(0.17, 0.36, 0.7)
const SEMT = preload("res://world3d/semt3d.gd")
const KD = preload("res://world3d/kaide3d.gd")
const SW = preload("res://world3d/salinim3d.gd")
const NRM4: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
const TEKSTIL_SALINIM: bool = true            # v218: tente kenarından sarkan tekstil rüzgârda sallanır


static func is_carsi(city, k: int, ax: int, ay: int) -> bool:
	if not ENABLED or (k != 0 and k != 2):
		return false
	var sm: Dictionary = SEMT.at(ax, ay)
	if sm.is_empty():
		return false
	var p: float = float(sm.get("carsi", 0.0))
	return p > 0.0 and city._hash(ax * 11 + 7, ay * 13 + 3) < p


static func awning_color(b) -> Color:
	return AWN[b.rng.randi() % AWN.size()]


# Bir dükkân önü (u0..u0+3). gh = zemin kat yüksekliği.
static func shop_front(b, sd: SurfaceTool, s: int, u0: float, gh: float) -> void:
	var rng: RandomNumberGenerator = b.rng
	# bayrak tabela: dükkânın sağ ucunda, tentenin üstünde cepheye dik
	if rng.randf() < 0.6:
		var bc: Color = BOARD[rng.randi() % BOARD.size()]
		var bu: float = u0 + 2.85
		b._fb(sd, s, bu - 0.03, bu + 0.03, 0.0, 0.25, gh + 0.55, gh + 0.6, Color(0.2, 0.2, 0.2), Color(0.2, 0.2, 0.2), false)
		b._fb(sd, s, bu - 0.04, bu + 0.04, 0.2, 0.85, gh + 0.1, gh + 1.25, bc, bc, true)
		b._fb(sd, s, bu - 0.05, bu + 0.05, 0.26, 0.79, gh + 0.55, gh + 0.75, Color(0.95, 0.95, 0.93), Color(0.95, 0.95, 0.93), false)
	var r: float = rng.randf()
	if r < 0.3:
		# koli yığını
		var cu: float = u0 + 0.3 + rng.randf() * 1.6
		var hgt: int = 2 + rng.randi() % 3
		for i in hgt:
			var w: float = 0.45 + rng.randf() * 0.15
			var off: float = (rng.randf() - 0.5) * 0.08
			var yb: float = 0.15 + float(i) * 0.38
			var bxc: Color = b._dk(BOX, 0.9 + 0.15 * rng.randf())
			b._fb(sd, s, cu + off, cu + off + w, 0.15, 0.15 + w * 0.9, yb, yb + 0.38, bxc, b._dk(bxc, 0.85), false)
			b._fb(sd, s, cu + off + w * 0.45, cu + off + w * 0.55, 0.15 + w * 0.9, 0.16 + w * 0.9, yb + 0.05, yb + 0.33, Color(0.75, 0.68, 0.5), Color(0.75, 0.68, 0.5), false)
	elif r < 0.65:
		# sergi tezgâhı: masa + renkli mallar, bazen mavi branda örtülü
		var ta: float = u0 + 0.35
		var tb: float = u0 + 2.25
		var leg: Color = Color(0.3, 0.3, 0.31)
		for lu in [ta + 0.05, tb - 0.1]:
			var lf: float = lu
			b._fb(sd, s, lf, lf + 0.05, 0.3, 0.35, 0.15, 0.85, leg, leg, false)
			b._fb(sd, s, lf, lf + 0.05, 0.95, 1.0, 0.15, 0.85, leg, leg, false)
		if rng.randf() < 0.35:
			b._fb(sd, s, ta - 0.05, tb + 0.05, 0.25, 1.05, 0.5, 1.05, TARP, b._dk(TARP, 0.85), false)   # branda
		else:
			b._fb(sd, s, ta, tb, 0.25, 1.05, 0.85, 0.9, Color(0.75, 0.7, 0.6), Color(0.6, 0.56, 0.5), true)
			var u: float = ta + 0.05
			while u < tb - 0.25:
				var wc: Color = WARES[rng.randi() % WARES.size()]
				var ww: float = 0.2 + rng.randf() * 0.15
				b._fb(sd, s, u, u + ww, 0.3 + rng.randf() * 0.1, 0.95, 0.9, 0.9 + 0.06 + rng.randf() * 0.12, wc, b._dk(wc, 0.85), false)
				u += ww + 0.04
	elif r < 0.85:
		# kova / çuval sırası
		var u2: float = u0 + 0.3
		while u2 < u0 + 2.4:
			var cc: Color = WARES[rng.randi() % WARES.size()] if rng.randf() < 0.5 else Color(0.82, 0.76, 0.6)
			b._fb(sd, s, u2, u2 + 0.32, 0.2, 0.52, 0.15, 0.15 + 0.3 + rng.randf() * 0.2, cc, b._dk(cc, 0.85), false)
			u2 += 0.38
	# tente kenarından sarkan tekstil
	if rng.randf() < 0.45:
		var u3: float = u0 + 0.2
		while u3 < u0 + 2.7:
			var tc: Color = WARES[rng.randi() % WARES.size()]
			var hh: float = 0.5 + rng.randf() * 0.4
			if SW.ENABLED and TEKSTIL_SALINIM:
				_salin(sd, b._p(s, u3, 1.45, gh - 0.85), b._p(s, u3 + 0.3, 1.45, gh - 0.85), b._p(s, u3 + 0.3, 1.45, gh - 0.85 - hh), b._p(s, u3, 1.45, gh - 0.85 - hh), NRM4[s], tc)
			else:
				b._fq(sd, s, u3, u3 + 0.3, 1.45, gh - 0.85 - hh, gh - 0.85, tc)
			u3 += 0.38


# v218: asılı tekstil (a, b2 askıda; c, d alt uç) — facade_life3d._bez ile aynı UV2 kuralı (city.gdshader salınımı)
static func _salin(sd: SurfaceTool, a: Vector3, b2: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	sd.set_color(col)
	sd.set_normal(n)
	var onceki: Vector2 = KD.sd_uv2
	var taban: float = onceki.x if onceki.y > 0.5 else -9999.0
	var ust: Vector2 = Vector2(taban, -1.0)
	var alt: Vector2 = Vector2(taban, -1.85)
	sd.set_uv2(ust)
	sd.add_vertex(a)
	sd.add_vertex(b2)
	sd.set_uv2(alt)
	sd.add_vertex(c)
	sd.set_uv2(ust)
	sd.add_vertex(a)
	sd.set_uv2(alt)
	sd.add_vertex(c)
	sd.add_vertex(d)
	sd.set_uv2(onceki)
