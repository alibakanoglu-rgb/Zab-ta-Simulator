extends RefCounted
# v416 L1-a: Kadınlar mahfili. Harimin giriş duvarı boyunca, kapının üstünden geçen ahşap döşemeli üst galeri.
#  * Derinlik en çok 4.5 m (müezzin mahfiline ve fil ayaklarına değmez), döşeme 3-4.2 m'de (yarım kubbe ağzının
#    en az 1.3 m altında). Altında ahşap kirişli tavan, önünde mermer başlıklı payeler (kapı önü boş kalır).
#  * Galeri önünde ahşap kafes korkuluk (dikey çıtalar + üst/alt kuşak), sol uçta duvar boyunca çıkan merdiven.
#  * Ayasofya'da yok (onun galerisi ayrı iş). Payeler ve merdiven yürünmez (_blk); galeriye çıkılmaz.
# Bağlantı: cami_ici3d.kur içinde tek satır. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const AHSAP: Color = Color(0.42, 0.27, 0.15)
const AHSAP_K: Color = Color(0.3, 0.19, 0.1)
const MERMER: Color = Color(0.92, 0.9, 0.85)


static func kur(t, st: SurfaceTool, w: float, d: float, hw: float, r: float, ps: float) -> void:
	var x0: float = -w * 0.5
	var x1: float = w * 0.5
	var dc: float = d * 0.5
	var ys: float = hw - clampf(hw - 4.5, 1.2, r) if r > 0.0 else hw
	var gh: float = clampf(ys - 1.3, 3.0, 4.2)
	var gd: float = minf(4.5, d * 0.3 - 0.4)
	if r > 0.0:
		gd = minf(gd, dc - r - ps - 0.2)
	if gd < 2.4 or hw < gh + 2.6:
		return
	# döşeme + alt tavan kirişleri + ön kiriş (mermer)
	t._b(st, x0, gh - 0.22, 0.0, x1, gh, gd, AHSAP)
	var kx: float = x0 + 0.6
	while kx < x1 - 0.3:
		t._b(st, kx - 0.07, gh - 0.4, 0.0, kx + 0.07, gh - 0.22, gd, AHSAP_K)
		kx += 1.2
	t._b(st, x0, gh - 0.5, gd - 0.3, x1, gh - 0.22, gd, MERMER)
	# payeler (kapı önü |x| < 1.6 boş)
	var px: Array = []
	var x: float = 2.0
	while x < x1 - 1.0:
		px.append(x)
		px.append(-x)
		x += 3.6
	for p in px:
		var cx: float = float(p)
		var cz: float = gd - 0.3
		t._b(st, cx - 0.28, 0.0, cz - 0.28, cx + 0.28, 0.3, cz + 0.28, MERMER.darkened(0.06))     # kaide
		t._b(st, cx - 0.2, 0.3, cz - 0.2, cx + 0.2, gh - 0.8, cz + 0.2, MERMER)
		t._b(st, cx - 0.3, gh - 0.8, cz - 0.3, cx + 0.3, gh - 0.5, cz + 0.3, MERMER.darkened(0.04))   # başlık
		t._blk(cx - 0.28, cz - 0.28, cx + 0.28, cz + 0.28)
	# kafes korkuluk
	t._b(st, x0, gh, gd - 0.06, x1, gh + 0.08, gd + 0.02, AHSAP_K)
	t._b(st, x0, gh + 0.92, gd - 0.08, x1, gh + 1.02, gd + 0.04, AHSAP_K)
	t._b(st, x0, gh + 0.46, gd - 0.04, x1, gh + 0.5, gd, AHSAP)
	var bx: float = x0 + 0.1
	while bx < x1 - 0.05:
		t._b(st, bx - 0.02, gh + 0.08, gd - 0.04, bx + 0.02, gh + 0.92, gd, AHSAP)
		bx += 0.18
	# merdiven: sol duvar boyunca, galeri ağzından aşağı (z artarken iner)
	var n: int = int(ceilf(gh / 0.2))
	for k in n:
		var y1: float = gh - float(k) * (gh / float(n))
		var z0: float = gd + float(k) * 0.28
		t._b(st, x0 + 0.05, 0.0, z0, x0 + 1.1, y1, z0 + 0.28, MERMER.darkened(0.03 * float(k % 2)))
	t._b(st, x0 + 1.1, 0.0, gd, x0 + 1.16, gh + 0.9, gd + 0.05, AHSAP_K)    # korkuluk babası
	t._blk(x0, gd, x0 + 1.2, gd + float(n) * 0.28)
