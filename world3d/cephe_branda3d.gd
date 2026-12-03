extends RefCounted
# v223 D-REKLAM2 (e): Bina cephesine asılı dev vinil branda (bina giydirme). facade_life3d.side() → KT.side() ardından.
#  * Dört ve daha çok katlı, balkonsuz/cumbasız düz apartman ve taş bina cephelerinin bir kısmında 2. kattan 3-4. kata kadar
#    tüm cepheyi kaplayan branda: üstte ve altta metal boru çerçeve, parodi marka (data/duvar_reklamlari.json) ya da
#    "Müteahhitten satılık daireler", "Güçlendirme yapılmaktadır", "Devren kiralık katlar" brandası.
#  * Rüzgârda karnı hafifçe şişip iner (v195 salınım: ortası en çok oynar, kenarları sabit). Yazılar gece de okunur.
#  * Yoğunluk semtin `tabela` çarpanıyla; ofis tabelalı cephede (kat_tabela3d) branda yok.
# KAPATMA: ENABLED = false. Yalnız salınım: SALINIM = false.

const ENABLED: bool = true
const SALINIM: bool = true
const SEMT = preload("res://world3d/semt3d.gd")
const KT = preload("res://world3d/kat_tabela3d.gd")
const SW = preload("res://world3d/salinim3d.gd")
const P: float = 0.06
const D: float = 0.36                         # klima ve çiçekliklerin önünden geçer
const NRM: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]
# [başlık, alt yazı, zemin, yazı]
const METIN: Array = [
	["MÜTEAHHİTTEN SATILIK DAİRELER", "3+1 • OTOPARKLI • METROYA 5 DK (KOŞARAK)", Color(0.95, 0.95, 0.93), Color(0.75, 0.08, 0.08)],
	["BU BİNADA GÜÇLENDİRME YAPILMAKTADIR", "Gürültü için özür dileriz — Yönetim", Color(0.98, 0.82, 0.1), Color(0.1, 0.1, 0.1)],
	["DEVREN KİRALIK KATLAR", "Ofis • Atölye • Depo — Sahibinden, aracısız", Color(0.1, 0.3, 0.6), Color(1, 1, 1)],
	["BÜYÜK KAPANIŞ İNDİRİMİ", "Her yıl olduğu gibi bu yıl da kapanıyoruz", Color(0.8, 0.1, 0.1), Color(1, 0.95, 0.3)],
	["KENTSEL DÖNÜŞÜM PROJESİ", "Burada 2 yıl sonra yepyeni bir bina (5 yıl)", Color(0.15, 0.5, 0.3), Color(1, 1, 1)],
]


static func side(fl, b, sd: SurfaceTool, s: int, k: int, gh: float, fh: float, n: int, cu0: float, cu1: float) -> void:
	if not ENABLED or not (k == 0 or k == 2) or n < 4 or cu0 <= cu1 or fh < 2.0:
		return
	if b._pc.lo(s) > 0.0 or b._pc.hi(s) < 6.0:
		return
	var tx: int = int(floor(b._x0 / 6.0))
	var ty: int = int(floor(b._z0 / 6.0))
	var mul: float = 1.0
	var sm: Dictionary = SEMT.at(tx, ty)
	if not sm.is_empty():
		mul = float(sm.get("tabela", 1.0))
	var h: float = b.city._hash(tx * 41 + s * 19 + 3, ty * 23 + 59)
	if h > P * mul:
		return
	if KT.ENABLED and b.city._hash(tx * 23 + s * 13 + 5, ty * 11 + 41) <= KT.BASE_P * mul:
		return                                       # ofis tabelalı cephe (kat_tabela3d ile aynı seçim)
	var ust: int = mini(3, n - 2)
	var y0: float = gh + fh + 0.2
	var y1: float = gh + float(ust + 1) * fh - 0.15
	if y1 - y0 < 4.0:
		return
	var u0: float = 0.25
	var u1: float = 5.75
	# içerik: marka reklamı ya da emlak/inşaat brandası
	var baslik: String = ""
	var alt: String = ""
	var bg: Color = Color(0.9, 0.9, 0.9)
	var fg: Color = Color(0.1, 0.1, 0.1)
	var h2: float = b.city._hash(tx * 5 + s * 29, ty * 37 + 7)
	var veri = b._pc.get("_ads_data")
	if veri is Array and not (veri as Array).is_empty() and h2 >= 0.35:
		var e = (veri as Array)[int(h2 * 9973.0) % (veri as Array).size()]
		if e is Dictionary:
			baslik = String((e as Dictionary).get("marka", ""))
			alt = String((e as Dictionary).get("slogan", ""))
			bg = Color.from_string(String((e as Dictionary).get("renk", "")), Color(0.75, 0.2, 0.18))
			fg = Color.from_string(String((e as Dictionary).get("yazi_renk", "")), Color.WHITE)
	if baslik == "":
		var m: Array = METIN[int(h2 * 7919.0) % METIN.size()]
		baslik = String(m[0])
		alt = String(m[1])
		bg = m[2]
		fg = m[3]
	bg.a = 1.0
	fg.a = 1.0
	# boru çerçeve (üst ve alt) + duvara bağlantı kolları
	var boru: Color = Color(0.55, 0.56, 0.58)
	b._fb(sd, s, u0 - 0.05, u1 + 0.05, D - 0.03, D + 0.03, y1, y1 + 0.06, boru, boru, true)
	b._fb(sd, s, u0 - 0.05, u1 + 0.05, D - 0.03, D + 0.03, y0 - 0.06, y0, boru, boru, true)
	for uk in [u0 + 0.1, 3.0, u1 - 0.1]:
		b._fb(sd, s, float(uk) - 0.03, float(uk) + 0.03, 0.0, D, y1 + 0.01, y1 + 0.05, boru, boru, true)
		b._fb(sd, s, float(uk) - 0.03, float(uk) + 0.03, 0.0, D, y0 - 0.05, y0 - 0.01, boru, boru, true)
	# branda yüzü: rüzgârda ortası şişer
	var ym: float = (y0 + y1) * 0.5
	var nr: Vector3 = NRM[s]
	if SALINIM and SW.ENABLED and fl != null and fl.has_method("_salin"):
		fl._salin(sd, b._p(s, u0, D, ym), b._p(s, u1, D, ym), b._p(s, u1, D, y1), b._p(s, u0, D, y1), nr, bg, 0.3, 0.0)
		fl._salin(sd, b._p(s, u0, D, y0), b._p(s, u1, D, y0), b._p(s, u1, D, ym), b._p(s, u0, D, ym), nr, bg, 0.06, 0.3)
	else:
		b._fq(sd, s, u0, u1, D, y0, y1, bg)
	# alt şerit (koyu bant) ve üst ince şerit
	var bant: Color = b._dk(bg, 0.72)
	bant.a = 1.0
	b._fq(sd, s, u0 + 0.1, u1 - 0.1, D + 0.05, y0 + 0.15, y0 + 1.0, bant)
	b._fq(sd, s, u0 + 0.1, u1 - 0.1, D + 0.05, y1 - 0.3, y1 - 0.18, fg)
	var px1: float = minf(0.016, (u1 - u0 - 0.6) / (maxf(float(baslik.length()), 1.0) * 96.0 * 0.62))
	var px2: float = minf(0.0045, (u1 - u0 - 0.6) / (maxf(float(alt.length()), 1.0) * 96.0 * 0.55))
	b._pc.ads.append([b._p(s, 3.0, D + 0.1, (y0 + 1.0 + y1 - 0.3) * 0.5), nr, baslik, px1, fg, 140.0, false])
	b._pc.ads.append([b._p(s, 3.0, D + 0.08, y0 + 0.58), nr, alt, px2, Color(1, 1, 1).lerp(fg, 0.3), 70.0, false])
