extends RefCounted
# v101 Ö3-6: Beşiktaş kapalı cam balkonu (art/referans/besiktas + GOZLEM.md 6. madde).
# Apartmanların "camekânla kapatılmış" balkonları artık duvar renkli kutu değil: döşeme, sıvalı/panel alt parapet,
# boydan koyu cam, beyaz PVC/alüminyum kayıtlar (≈0.75 m'de bir dikey, ortada yatay kayıt), üstte sıvalı kuşak;
# bazı camlarda tül perde, bazısında kapalı stor, birinde açık kanat. Kapalı balkon olasılığı semt başına
# semtler.json "kapali_balkon" alanından gelir (Beşiktaş 0.6, Bahariye 0.45; yoksa eski 0.25).
# KAPATMA: ENABLED = false → v31 duvar renkli kutu.

const ENABLED: bool = true
const PVC: Color = Color(0.93, 0.93, 0.91)
const GLASS: Color = Color(0.2, 0.26, 0.31)
const CURTAIN: Array = [Color(0.88, 0.85, 0.78), Color(0.8, 0.76, 0.66), Color(0.72, 0.78, 0.8)]
const SEMT = preload("res://world3d/semt3d.gd")


static func closed_p(ax: int, ay: int) -> float:
	if not ENABLED:
		return 0.25
	var sm: Dictionary = SEMT.at(ax, ay)
	if sm.is_empty():
		return 0.25
	return float(sm.get("kapali_balkon", 0.25))


static func draw(b, st: SurfaceTool, sd: SurfaceTool, s: int, u0: float, u1: float, yb: float, fh: float, wall: Color, slab: Color) -> void:
	var w: Color = b._wa(Color(wall.r, wall.g, wall.b).lerp(Color(0.8, 0.79, 0.76), 0.25), 1.0)
	var y0: float = yb + 0.15
	var yp: float = yb + 0.95                   # parapet üstü
	var yt: float = yb + fh - 0.3               # cam üstü
	var y1: float = yb + fh - 0.05
	var d: float = 1.0
	var ud: Vector3 = b._udir(s)
	b._fb(st, s, u0, u1, 0.0, d + 0.05, yb, y0, slab, b._dk(slab, 0.9), true)
	b._fb(st, s, u0, u1, 0.0, d, y0, yp, w, w, false)
	b._fb(st, s, u0, u1, 0.0, d, yt, y1, w, w, false)
	# cam: ön + iki yan
	b._fq(st, s, u0, u1, d - 0.03, yp, yt, GLASS)
	b._q(st, b._p(s, u0, 0.0, yp), b._p(s, u0, d - 0.03, yp), b._p(s, u0, d - 0.03, yt), b._p(s, u0, 0.0, yt), -ud, GLASS)
	b._q(st, b._p(s, u1, 0.0, yp), b._p(s, u1, d - 0.03, yp), b._p(s, u1, d - 0.03, yt), b._p(s, u1, 0.0, yt), ud, GLASS)
	# PVC kayıtlar
	var span: float = u1 - u0
	var cnt: int = maxi(2, int(round(span / 0.75)))
	var step: float = span / float(cnt)
	for i in cnt + 1:
		var u: float = u0 + float(i) * step
		b._fb(sd, s, clampf(u - 0.035, u0, u1), clampf(u + 0.035, u0, u1), d - 0.04, d + 0.01, yp, yt, PVC, PVC, false)
	b._fb(sd, s, u0, u1, d - 0.04, d + 0.015, yp - 0.03, yp + 0.05, PVC, PVC, false)
	b._fb(sd, s, u0, u1, d - 0.04, d + 0.015, yt - 0.05, yt + 0.03, PVC, PVC, false)
	var ym: float = yp + (yt - yp) * 0.72
	b._fb(sd, s, u0, u1, d - 0.04, d + 0.01, ym - 0.025, ym + 0.025, PVC, PVC, false)
	for sx in [u0, u1]:
		var su: float = sx
		b._q(sd, b._p(s, su, 0.2, ym - 0.03), b._p(s, su, d, ym - 0.03), b._p(s, su, d, ym + 0.03), b._p(s, su, 0.2, ym + 0.03), ud, PVC)
	# camların ardında perde / stor / açık kanat
	for i in cnt:
		var ua: float = u0 + float(i) * step + 0.04
		var ub: float = ua + step - 0.08
		var r: float = b.rng.randf()
		if r < 0.3:
			var cc: Color = CURTAIN[b.rng.randi() % CURTAIN.size()]
			b._fq(sd, s, ua, ub, d - 0.1, yp + 0.05, ym - 0.03, cc)              # tül perde
		elif r < 0.42:
			var sh: float = ym - (ym - yp) * (0.3 + 0.6 * b.rng.randf())
			b._fq(sd, s, ua, ub, d - 0.1, sh, ym - 0.03, Color(0.86, 0.84, 0.8))   # stor
		elif r < 0.47:
			b._fq(sd, s, ua, ub, d - 0.02, yp + 0.03, ym - 0.03, Color(0.12, 0.13, 0.14))   # açık kanat (karanlık iç)
	# alt parapette tek tük çiçek/klima yok: sade; dipte su damlası izi
	b._fq(sd, s, u0, u1, d + 0.005, y0, y0 + 0.08, b._dk(w, 0.82))
