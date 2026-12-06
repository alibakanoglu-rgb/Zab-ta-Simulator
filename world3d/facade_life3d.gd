extends RefCounted
# H2 (v32): Cephe hayatı. buildings3d.gd her sokak cephesi ve açık balkon için buraya sorar;
# her şey ayrıntı mesh'ine (sd) gider: 150 m ötesinde çizilmez, gölge atmaz (v22 LOD kuralı).
# - klima dış üniteleri, pencere önü çiçeklikleri, yağmur borusu, cephe boyu telefon kablosu
# - dükkân tenteleri, apartman girişi (kapı, saçak, kapı lambası, mavi kapı numarası, zil paneli)
# - balkonda saksı (sardunya), çamaşır ipi, çanak anten
# - sokağın karşısına uzanan sarkık elektrik kabloları ve çamaşır ipleri (dar sokaklarda)
# - gece dükkânların çoğu kepenk indirir (city.gdshader `kepenk`)
# KAPATMA: ENABLED = false → cephe eşyaları çizilmez, gece kepenk inmez.

const ENABLED: bool = true
const KD = preload("res://world3d/kaide3d.gd")       # v60 H6c giriş basamakları
const RF = preload("res://world3d/region_facade3d.gd")   # v51 H11b bölgesel cephe (RF.ENABLED)
const CS = preload("res://world3d/carsi3d.gd")         # v103 çarşı tente dizisi + dükkân önü (CS.ENABLED)
const MO = preload("res://world3d/moda3d.gd")          # v100 Moda kafe tentesi + masalar (MO.ENABLED)
const ET = preload("res://world3d/esnaf_tabela3d.gd")    # v53 H10c esnaf tabelaları (ET.ENABLED)
const KT = preload("res://world3d/kat_tabela3d.gd")      # v221 D-KAT2 üst kat ofis tabelaları (KT.ENABLED)
const BR = preload("res://world3d/cephe_branda3d.gd")    # v223 D-REKLAM2(e) cepheye asılı dev branda (BR.ENABLED)
const BH = preload("res://world3d/balkon_hayat3d.gd")    # v240 balkon kaydı (BH.ENABLED)
const AK = preload("res://world3d/apartman_kapi3d.gd")      # v237 apartman kapısı kaydı (AK.ENABLED)
const SW = preload("res://world3d/salinim3d.gd")         # v195 çamaşır salınımı (SW.ENABLED)
const NRM4: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]   # buildings3d.NRM ile aynı
const TENTE_SALINIM: bool = true                         # v218: dükkân tentesi + çarşı tekstili rüzgârda (false → durağan)

const CLOTHES: Array = [Color(0.95, 0.95, 0.93), Color(0.25, 0.4, 0.75), Color(0.8, 0.2, 0.2), Color(0.95, 0.8, 0.3),
	Color(0.9, 0.6, 0.7), Color(0.15, 0.18, 0.3), Color(0.4, 0.65, 0.4), Color(0.6, 0.6, 0.62)]
const AWNING: Array = [Color(0.75, 0.18, 0.15), Color(0.15, 0.42, 0.28), Color(0.85, 0.62, 0.15), Color(0.2, 0.35, 0.65), Color(0.55, 0.12, 0.2)]
const CABLE: Color = Color(0.07, 0.07, 0.08)

var b                       # buildings3d.gd
var tente: Array = []       # v303: son side() çağrısının tenteleri [u0, u1, üst y] (buildings3d → BG.tente duvar gölgesi)


func _init(bld) -> void:
	b = bld


# İnce şerit (kablo, ip): iki kesişen dar dörtgen, her açıdan görünür.
func _line(sd: SurfaceTool, p0: Vector3, p1: Vector3, w: float, col: Color) -> void:
	var dir: Vector3 = p1 - p0
	if dir.length() < 0.001:
		return
	dir = dir.normalized()
	var sv: Vector3 = dir.cross(Vector3.UP)
	if sv.length() < 0.01:
		sv = Vector3.RIGHT
	sv = sv.normalized() * (w * 0.5)
	var uv: Vector3 = dir.cross(sv).normalized() * (w * 0.5)
	b._q(sd, p0 - sv, p1 - sv, p1 + sv, p0 + sv, Vector3.UP, col)
	b._q(sd, p0 - uv, p1 - uv, p1 + uv, p0 + uv, sv.normalized(), col)


# Sarkık hat: 4 parça parabol. clothes = üstüne çamaşır as.
func _sag(sd: SurfaceTool, p0: Vector3, p1: Vector3, sag: float, col: Color, clothes: bool) -> void:
	var prev: Vector3 = p0
	for i in range(1, 5):
		var t: float = float(i) / 4.0
		var p: Vector3 = p0.lerp(p1, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		_line(sd, prev, p, 0.03, col)
		prev = p
	if not clothes:
		return
	var flat: Vector3 = Vector3(p1.x - p0.x, 0, p1.z - p0.z)
	var span: float = flat.length()
	if span < 0.5:
		return
	var fd: Vector3 = flat / span
	var nrm: Vector3 = fd.cross(Vector3.UP)
	var t2: float = 0.12
	while t2 < 0.9:
		var w: float = 0.25 + b.rng.randf() * 0.25
		var hgt: float = 0.35 + b.rng.randf() * 0.4
		var c: Vector3 = p0.lerp(p1, t2) - Vector3(0, sag * 4.0 * t2 * (1.0 - t2), 0)
		var col2: Color = CLOTHES[b.rng.randi() % CLOTHES.size()]
		if SW.ENABLED:
			_bez(sd, c - fd * w, c + fd * w, c + fd * w - Vector3(0, hgt, 0), c - fd * w - Vector3(0, hgt, 0), nrm, col2)
		else:
			b._q(sd, c - fd * w, c + fd * w, c + fd * w - Vector3(0, hgt, 0), c - fd * w - Vector3(0, hgt, 0), nrm, col2)
		t2 += (w * 2.0 + 0.15) / span + b.rng.randf() * 0.1


# v195: asılı çamaşır (a, b2 ipte; c, d alt uç). UV2.y = −1 − ağırlık (ipte 0, alt uçta 1) → city.gdshader rüzgârda
# sallar; UV2.x = karonun parsel tabanı (kaide3d), taban yoksa −9999 (köşe tepe dokusuyla kalkar). Sonra eski UV2'ye döner.
func _bez(sd: SurfaceTool, a: Vector3, b2: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void:
	sd.set_color(col)
	sd.set_normal(n)
	var onceki: Vector2 = KD.sd_uv2
	var taban: float = onceki.x if onceki.y > 0.5 else -9999.0
	var ust: Vector2 = Vector2(taban, -1.0)
	var alt: Vector2 = Vector2(taban, -2.0)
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


# v218: genel salınan dörtgen (a, b2 sabit/üst kenar ağırlığı w0; c, d alt/dış kenar ağırlığı w1). _bez ile aynı UV2 kuralı.
func _salin(sd: SurfaceTool, a: Vector3, b2: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color, w0: float, w1: float) -> void:
	sd.set_color(col)
	sd.set_normal(n)
	var onceki: Vector2 = KD.sd_uv2
	var taban: float = onceki.x if onceki.y > 0.5 else -9999.0
	var ust: Vector2 = Vector2(taban, -1.0 - w0)
	var alt: Vector2 = Vector2(taban, -1.0 - w1)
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


# Bir sokak cephesi. cu0..cu1 = cumba aralığı (oraya klima konmaz), entrance = apartman girişi bu cephede.
# dd = üst katların cepheden çıkması (eski evde 0.6 m).
func side(sd: SurfaceTool, s: int, k: int, gh: float, fh: float, n: int, h: float, sty: int, cu0: float, cu1: float, entrance: bool, dd: float) -> void:
	var rng: RandomNumberGenerator = b.rng
	var grey: Color = Color(0.6, 0.6, 0.6)
	tente.clear()
	if k == 4:
		return                                          # plaza cephesi temiz kalır
	# yağmur borusu ve cephe boyunca telefon kablosu
	if dd < 0.01 and rng.randf() < 0.5:
		var pu: float = 0.08 if rng.randf() < 0.5 else 5.8
		if pu > b._pc.lo(s) and pu < b._pc.hi(s):            # v40: pahlı köşede boru havada kalmasın
			b._fb(sd, s, pu, pu + 0.11, 0.0, 0.11, 0.0, h - 0.1, grey, grey, false)
	if rng.randf() < 0.65:
		var cy: float = gh + 0.3 + rng.randf() * 0.4
		var a0: Vector3 = b._p(s, b._pc.lo(s), dd + 0.06, cy)
		var a1: Vector3 = b._p(s, b._pc.hi(s), dd + 0.06, cy - 0.05)
		_line(sd, a0, a1, 0.03, CABLE)
	# pencere başına: klima dış ünitesi ya da çiçeklik
	var m: float = 2.0 if (k == 2 or k == 3) else 1.5
	var sill: float = 0.18 if k == 2 else (0.25 if k == 1 else 0.3)
	var cols: int = int(6.0 / m)
	for i in n:
		var yb: float = gh + float(i) * fh
		for j in cols:
			var uc: float = (float(j) + 0.5) * m
			if uc > cu0 and uc < cu1:
				continue
			var r: float = rng.randf()
			var ys: float = yb + sill * fh
			if r < RF.klima_p(b, k, 0.05 if k == 1 else 0.13):
				var wc: Color = Color(0.9, 0.9, 0.88)
				b._fb(sd, s, uc - 0.4, uc + 0.4, dd, dd + 0.32, ys - 0.75, ys - 0.2, wc, Color(0.8, 0.8, 0.78), true)
				b._fq(sd, s, uc - 0.32, uc + 0.08, dd + 0.33, ys - 0.68, ys - 0.27, Color(0.25, 0.26, 0.27))
			elif r < 0.24 and k != 3:
				var pot: Color = Color(0.62, 0.32, 0.2) if k != 2 else Color(0.3, 0.3, 0.32)
				b._fb(sd, s, uc - 0.4, uc + 0.4, dd, dd + 0.25, ys - 0.22, ys, pot, b._dk(pot, 0.8), true)
				var fl: Color = Color(0.85, 0.15, 0.2) if rng.randf() < 0.5 else Color(0.25, 0.5, 0.2)
				b._fb(sd, s, uc - 0.36, uc + 0.36, dd + 0.02, dd + 0.24, ys, ys + 0.2, fl, Color(0.22, 0.45, 0.18), false)
	# zemin kat dükkân tenteleri (apartman ve taş binada her zaman dükkân var)
	if k == 0 or k == 2:
		for j in 2:
			if entrance and j == 1:
				continue
			if (j == 0 and b._pc.lo(s) > 0.0) or (j == 1 and b._pc.hi(s) < 6.0):
				continue                                    # v40: köşe dükkânının önü açık kalır
			if rng.randf() < (0.95 if b._carsi else 0.5):
				var u0: float = (0.03 if b._carsi else 0.25) + 3.0 * float(j)
				var aw: float = 2.94 if b._carsi else 2.5        # v103 çarşıda tenteler boşluksuz
				var ad: float = 1.5 if b._carsi else 1.3
				var ac: Color = AWNING[rng.randi() % AWNING.size()]
				if b._moda:
					ac = MO.awning_color(b)                   # v100 Moda kafe tentesi
				elif b._carsi:
					ac = CS.awning_color(b)
				var top: float = gh - 0.15
				var low: float = gh - 0.75
				tente.append([u0, u0 + aw, top])
				if SW.ENABLED and TENTE_SALINIM:
					# v218: tentenin dış kenarı rüzgârda hafif inip kalkar, saçak bezi sallanır
					_salin(sd, b._p(s, u0, 0.0, top), b._p(s, u0 + aw, 0.0, top), b._p(s, u0 + aw, ad, low), b._p(s, u0, ad, low), Vector3.UP, ac, 0.0, 0.25)
					_salin(sd, b._p(s, u0, ad, low), b._p(s, u0 + aw, ad, low), b._p(s, u0 + aw, ad, low - 0.25), b._p(s, u0, ad, low - 0.25), NRM4[s], b._dk(ac, 0.8), 0.0, 0.7)
				else:
					b._q(sd, b._p(s, u0, 0.0, top), b._p(s, u0 + aw, 0.0, top), b._p(s, u0 + aw, ad, low), b._p(s, u0, ad, low), Vector3.UP, ac)
					b._fq(sd, s, u0, u0 + aw, ad, low - 0.25, low, b._dk(ac, 0.8))
				if b._carsi:
					CS.shop_front(b, sd, s, u0, gh)
				if b._moda and rng.randf() < 0.7:
					MO.cafe(b, sd, s, u0)
	# apartman girişi: kapı, saçak, lamba, kapı numarası, zil paneli
	if entrance:
		var eo: float = -2.6 if b._pc.hi(s) < 6.0 else 0.0          # v40: köşe dükkânı sağdaysa giriş sola kayar
		var door: Color = Color(0.32, 0.22, 0.15) if rng.randf() < 0.5 else Color(0.55, 0.57, 0.6)
		AK.kaydet(b, s, eo, n)                                    # v237: kapı konumu (zil, kapıcı, ekmek, kargo)
		KD.steps(b, sd, s, eo + 3.3, eo + 4.6)                    # v60: kaide yüksekse kapı önüne basamak
		b._fq(sd, s, eo + 3.4, eo + 4.5, 0.03, 0.0, 2.3, Color(0.85, 0.84, 0.8))
		b._fq(sd, s, eo + 3.5, eo + 4.4, 0.05, 0.0, 2.2, door)
		b._fq(sd, s, eo + 3.6, eo + 4.3, 0.06, 1.2, 2.05, Color(0.2, 0.26, 0.3))
		b._fb(sd, s, eo + 3.2, eo + 4.7, 0.0, 0.7, 2.45, 2.57, Color(0.8, 0.8, 0.78), Color(0.7, 0.7, 0.68), true)
		b._fb(sd, s, eo + 3.9, eo + 4.0, 0.0, 0.14, 2.3, 2.42, Color(1.0, 0.9, 0.6, 0.9), Color(1.0, 0.9, 0.6, 0.9), true)
		b._fq(sd, s, eo + 4.62, eo + 4.92, 0.03, 2.1, 2.3, Color(0.95, 0.95, 0.95))
		b._fq(sd, s, eo + 4.64, eo + 4.9, 0.04, 2.12, 2.28, Color(0.1, 0.25, 0.6))
		b._fq(sd, s, eo + 4.65, eo + 4.83, 0.03, 1.2, 1.5, Color(0.75, 0.75, 0.73))
	ET.side(b, sd, s, k, gh, fh, n, entrance, cu0, cu1)    # v53: dükkân tabelası, bayrak tabela, afiş, kiralık levhası
	KT.side(b, sd, s, k, gh, fh, n, entrance, cu0, cu1)    # v221: üst kat ofis tabelası, cam folyosu, kat panosu
	BR.side(self, b, sd, s, k, gh, fh, n, cu0, cu1)       # v223: cepheye asılı dev vinil branda
	RF.side(b, sd, s, k, gh, fh, n, cu0, cu1, dd)          # v51: Bodrum pancur + begonvil
	# sokağın karşısına: elektrik kablosu / çamaşır ipi (yalnız doğu ve güney cepheden, çift çizilmesin)
	if s == 1 or s == 3:
		_across(sd, s, gh, fh, n, h, sty, dd)


# Karşı bina 1-2 karo ötedeyse (dar sokak) cepheden cepheye sarkık hat.
func _across(sd: SurfaceTool, s: int, gh: float, fh: float, n: int, h: float, sty: int, dd: float) -> void:
	var rng: RandomNumberGenerator = b.rng
	var tx: int = int(round(b._x0 / 6.0))
	var ty: int = int(round(b._z0 / 6.0))
	var dx: int = 1 if s == 1 else 0
	var dy: int = 1 if s == 3 else 0
	var gap: int = 0
	for step in range(1, 4):
		var t: int = b.city.t_at(tx + dx * step, ty + dy * step)
		if t == 1:
			continue
		if b.city._is_build(t) and step >= 2:
			gap = step - 1
		break
	if gap == 0:
		return
	var oh: float = b.city.height_at(tx + dx * (gap + 1), ty + dy * (gap + 1))
	var dist: float = float(gap) * 6.0
	var laundry_p: float = 0.35 if (sty == 0 or sty == 1 or sty == 3) else 0.1
	if b._worn:
		laundry_p = 0.85                                # v99 Tarlabaşı: sokak üstünde çamaşır ipleri
	if rng.randf() < 0.45 and h > 6.5 and oh > 6.5:
		var y0: float = minf(gh + 2.6 + rng.randf() * 1.5, minf(h, oh) - 0.5)
		var u: float = 0.5 + rng.randf() * 5.0
		var p0: Vector3 = b._p(s, u, dd + 0.05, y0)
		var p1: Vector3 = b._p(s, u + rng.randf() * 2.0 - 1.0, dist - 0.05, y0 + rng.randf() * 0.6 - 0.3)
		_sag(sd, p0, p1, 0.5 + 0.12 * dist, CABLE, false)
	if n >= 2 and rng.randf() < laundry_p:
		var fl: int = 1 + rng.randi() % n
		var y1: float = gh + float(fl - 1) * fh + 1.9
		if y1 < oh - 0.5 and y1 > 5.5:
			var u2: float = 0.8 + rng.randf() * 4.4
			_sag(sd, b._p(s, u2, dd + 0.05, y1), b._p(s, u2, dist - 0.05, y1), 0.35, Color(0.85, 0.85, 0.82), true)


# Açık balkon eşyaları: saksılar, çamaşır ipi, çanak anten.
func balcony(sd: SurfaceTool, s: int, u0: float, u1: float, yb: float) -> void:
	var rng: RandomNumberGenerator = b.rng
	var y: float = yb + 0.15
	var pots: int = rng.randi() % 4
	for i in pots:
		var u: float = u0 + 0.3 + rng.randf() * (u1 - u0 - 0.6)
		var pc: Color = Color(0.66, 0.34, 0.22)
		b._fb(sd, s, u - 0.14, u + 0.14, 0.7, 0.95, y, y + 0.26, pc, b._dk(pc, 0.85), false)
		var lc: Color = Color(0.86, 0.16, 0.22) if rng.randf() < 0.5 else Color(0.24, 0.48, 0.2)
		b._fb(sd, s, u - 0.18, u + 0.18, 0.66, 0.99, y + 0.26, y + 0.5, lc, Color(0.2, 0.42, 0.17), false)
	var ipli: bool = rng.randf() < (0.75 if b._worn else 0.3)
	BH.kaydet(b, s, u0, u1, yb, ipli)                     # v240: balkon kaydı (balkon_hayat3d)
	if ipli:
		var p0: Vector3 = b._p(s, u0 + 0.1, 0.55, y + 1.75)
		var p1: Vector3 = b._p(s, u1 - 0.1, 0.55, y + 1.75)
		_sag(sd, p0, p1, 0.08, Color(0.8, 0.8, 0.78), true)
	elif rng.randf() < 0.12:
		var dp: Vector3 = b._p(s, u0 + 0.4, 0.8, y)
		b._dish(sd, dp.x, dp.y, dp.z)
	RF.balcony(b, sd, s, u0, u1, yb)                      # v51: Adana gölgelik bezi, Antalya otel cam korkuluk
