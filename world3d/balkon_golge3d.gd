extends RefCounted
# v284 D-GRAFİK (c) kalan "balkon altı temas gölgesi": açık balkon döşemesinin altında ve üstünde cephe duvarına
#  yumuşak karartma (sahte ortam örtmesi). Duvarın 1,2 cm önüne, duvarla AYNI köşe rengi ve alfasıyla (city.gdshader yüzey
#  türü bozulmasın, pencere ızgarası aynı dünya konumundan çizilsin) bir şerit konur; üst kenar karanlık, alt kenar duvar
#  rengi → köşe rengi geçişi gölgeyi yumuşatır. İki yanda 0,35 m'lik yatay sönümleme. Döşemenin üstünde de 0,3 m'lik ince
#  bir köşe gölgesi (döşeme-duvar birleşimi). Balkonun hemen altındaki pencere de hafif kararır (gerçekte de öyle).
# Bağlantı: buildings3d.gd açık balkon dalı → BG.ciz(self, st, s, u0, u1, yb, wall). KAPATMA: ENABLED = false.
# v289 D-GRAFİK (c) kalan "cumba altı": BG.alt(...) yalnız alt şeridi çizer (üstü cumba gövdesi kapatıyor). Bağlantılar:
#  _stone (Beyoğlu taş apartman cumbası, birinci kat penceresinin üstü), _old (Balat/Fatih ahşap ev: üst katların 0,6 m
#  çıkmasının ve ahşap cumbanın altında zemin kat cephesi). Gölge boyu çıkma derinliğiyle orantılı. KAPATMA: CUMBA_ON = false.

const ENABLED: bool = true
const ALT_H: float = 0.95            # döşemenin altındaki gölge yüksekliği (m)
const ALT_K: float = 0.58            # döşemenin hemen altındaki parlaklık çarpanı
const UST_H: float = 0.3
const UST_K: float = 0.78
const YAN: float = 0.35
const D: float = 0.012
const NRM: Array = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]


static func _k(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k, c.a)


# Dört köşeye ayrı renk: a(u0,y0) b(u1,y0) c(u1,y1) d(u0,y1).
static func _q4(b, st: SurfaceTool, s: int, u0: float, u1: float, y0: float, y1: float, ca: Color, cb: Color, cc: Color, cd: Color, d: float = D) -> void:
	var pa: Vector3 = b._p(s, u0, d, y0)
	var pb: Vector3 = b._p(s, u1, d, y0)
	var pc: Vector3 = b._p(s, u1, d, y1)
	var pd: Vector3 = b._p(s, u0, d, y1)
	var n: Vector3 = NRM[s]
	for e in [[pa, ca], [pb, cb], [pc, cc], [pa, ca], [pc, cc], [pd, cd]]:
		st.set_color(e[1])
		st.set_normal(n)
		st.add_vertex(e[0])


static func ciz(b, st: SurfaceTool, s: int, u0: float, u1: float, yb: float, wall: Color) -> void:
	if not ENABLED:
		return
	# döşemenin altı: y0 = yb − ALT_H (duvar rengi) → y1 = yb (karanlık)
	var y0: float = yb - ALT_H
	var dk: Color = _k(wall, ALT_K)
	_q4(b, st, s, u0, u1, y0, yb, wall, wall, dk, dk)
	# yan sönümler duvarın köşe pahını (parcels3d lo/hi) aşmasın; aşacaksa çizilmez
	var lo: float = 0.0
	var hi: float = 6.0
	if b.get("_pc") != null and b._pc != null and b._pc.has_method("lo"):
		lo = float(b._pc.lo(s))
		hi = float(b._pc.hi(s))
	if u0 - YAN >= lo - 0.001:
		_q4(b, st, s, u0 - YAN, u0, y0, yb, wall, wall, dk, wall)      # sol sönüm: yalnız (u0, yb) köşesi karanlık
	if u1 + YAN <= hi + 0.001:
		_q4(b, st, s, u1, u1 + YAN, y0, yb, wall, wall, wall, dk)      # sağ sönüm: yalnız (u1, yb) köşesi karanlık
	# döşemenin üstü: yb+0.15 (karanlık) → +UST_H (duvar rengi)
	var ya: float = yb + 0.15
	var du: Color = _k(wall, UST_K)
	_q4(b, st, s, u0, u1, ya, ya + UST_H, du, du, wall, wall)


const CUMBA_ON: bool = true          # v289
const KOSE_ON: bool = true           # v294 kavisli köşe balkonlarının altı (kose3d.round_shadow)


# Yalnız alt şerit (+ yan sönümler): çıkma derinliği dd (m) gölge boyunu, k karanlığı belirler. d: duvar yüzeyinin
#  derinliği + 1,2 cm (Balat zemin katı d=0'da, üst kat od'da); üst üste iki şerit çakışmasın diye çağıran farklı d verir.
static func alt(b, st: SurfaceTool, s: int, u0: float, u1: float, yb: float, wall: Color, dd: float, k: float, d: float = D, yan: bool = true) -> void:
	if not ENABLED or not CUMBA_ON:
		return
	var hh: float = clampf(ALT_H * dd / 1.05, 0.35, 1.3)
	var y0: float = yb - hh
	var dk: Color = _k(wall, k)
	_q4(b, st, s, u0, u1, y0, yb, wall, wall, dk, dk, d)
	if not yan:
		return
	var lo: float = 0.0
	var hi: float = 6.0
	if b.get("_pc") != null and b._pc != null and b._pc.has_method("lo"):
		lo = float(b._pc.lo(s))
		hi = float(b._pc.hi(s))
	if u0 - YAN >= lo - 0.001:
		_q4(b, st, s, u0 - YAN, u0, y0, yb, wall, wall, dk, wall, d)
	if u1 + YAN <= hi + 0.001:
		_q4(b, st, s, u1, u1 + YAN, y0, yb, wall, wall, wall, dk, d)


const PAH_ON: bool = true            # v300 düz pahlı köşe balkonlarının altı/üstü (parcels3d.corner_balconies)


# v300 D-GRAFİK (c) kalan "düz pahlı köşe balkonları": pahlı köşenin üçgen balkonlarının altında köşegen duvara temas
#  gölgesi (ALT_H boyunda, üst kenar koyu) + döşemenin üstünde ince köşe gölgesi. Birinci kattan itibaren (zemin kat dükkân
#  bandı hariç), en üstteki saçağın altı dahil. Duvarın 1,2 cm önünde, duvar rengi ve alfasıyla (round_shadow gibi).
#  Çağıran: buildings3d (_apt ve _stone, corner_balconies'in hemen yanında). KAPATMA: PAH_ON = false.
static func pah(b, st: SurfaceTool, gh: float, fh: float, n: int, wall: Color) -> void:
	if not ENABLED or not PAH_ON:
		return
	var pc = b.get("_pc")
	if pc == null or not bool(pc.on):
		return
	var dn: Vector3 = pc._dn()
	var off: Vector3 = dn * D
	var dk: Color = _k(wall, ALT_K)
	var du: Color = _k(wall, UST_K)
	for i in range(1, n + 1):
		var yb: float = gh + float(i) * fh
		var a0: Vector3 = pc._pa(yb - ALT_H) + off
		var b0: Vector3 = pc._pb(yb - ALT_H) + off
		var b1: Vector3 = pc._pb(yb) + off
		var a1: Vector3 = pc._pa(yb) + off
		for e in [[a0, wall], [b0, wall], [b1, dk], [a0, wall], [b1, dk], [a1, dk]]:
			st.set_color(e[1])
			st.set_normal(dn)
			st.add_vertex(e[0])
		if i == n:
			break                               # en üst: saçak, üstünde duvar yok
		var ya: float = yb + 0.15
		var c0: Vector3 = pc._pa(ya) + off
		var d0: Vector3 = pc._pb(ya) + off
		var d1: Vector3 = pc._pb(ya + UST_H) + off
		var c1: Vector3 = pc._pa(ya + UST_H) + off
		for e2 in [[c0, du], [d0, du], [d1, wall], [c0, du], [d1, wall], [c1, wall]]:
			st.set_color(e2[1])
			st.set_normal(dn)
			st.add_vertex(e2[0])


const TENTE_ON: bool = true          # v303 dükkân tentesinin bağlandığı duvarda temas gölgesi
const APT_CUMBA_ON: bool = true      # v303 apartman cumbasının altı (zemin kat dükkân bandının üstü)
const TENTE_H: float = 0.6
const TENTE_K: float = 0.6


# v303 D-GRAFİK (c) kalan "dükkân tentesi altı": tentenin duvara bağlandığı çizginin altında, duvarda yumuşak karartma
#  (üst kenar koyu, alt kenar duvar rengi). Kaldırıma gölge değil (yarı saydam malzeme gerekir); vitrin camı aynı yüzey
#  türüyle çizildiği için örtülmez, yalnız üst bandı hafif kararır. liste: facade_life3d.tente ([u0, u1, üst y]).
static func tente(b, st: SurfaceTool, s: int, liste: Array, wall: Color) -> void:
	if not ENABLED or not TENTE_ON:
		return
	var dk: Color = _k(wall, TENTE_K)
	for e in liste:
		var ea: Array = e
		var u0: float = float(ea[0])
		var u1: float = float(ea[1])
		var yt: float = float(ea[2])
		_q4(b, st, s, u0 + 0.02, u1 - 0.02, yt - TENTE_H, yt, wall, wall, dk, dk, D * 1.8)   # cumba altı şeridiyle çakışmasın (önde)
		if ZEMIN_ON and b.get("tente_zemin") != null:
			var gu: Array = [u0 - 0.1, u0 + 0.3, u0 + (u1 - u0) - 0.3, u1 + 0.1]
			var satir: Array = []
			for zd in ZEMIN_D:
				var sr: Array = []
				for uu in gu:
					sr.append(b._p(s, float(uu), float(zd), 0.0))
				satir.append(sr)
			(b.tente_zemin as Array).append(satir)


# v308 D-GRAFİK (c) kalan "kaldırıma yarı saydam tente gölgesi": tentenin altındaki kaldırıma yumuşak kenarlı karartma.
#  buildings3d.tente_zemin her parça (chunk) için toplanır, city3d parça bitince zemin_mesh() ile tek bir yarı saydam,
#  ışıksız (unshaded) mesh kurar (parçanın çocuğu; parça silinince gider). Köşe yüksekliği arazi + kaldırım (0,15 m)
#  + 2 cm. Izgara 4 (boyuna) × 3 (derinlik): duvar dibi ve tentenin altı koyu, dış kenar ve iki yan sönümlü.
#  Gece/gündüz farkı alfa ile: GECE_K (gece lamba ışığında gölge zayıf). KAPATMA: ZEMIN_ON = false.
const ZEMIN_ON: bool = true
const ZEMIN_D: Array = [0.02, 0.95, 1.45]   # duvardan uzaklık (m): koyu, koyu, sönük
const ZEMIN_A: float = 0.3                  # en koyu alfa (gündüz)
const ZEMIN_Y: float = 0.172                # kaldırım üstü (0,15 m + bordür 0,16 m üstü)
const ZEMIN_GOR: float = 90.0
const TR3 = preload("res://world3d/terrain3d.gd")
static var _zmat: StandardMaterial3D = null


static func zemin_mat() -> StandardMaterial3D:
	if _zmat == null:
		_zmat = StandardMaterial3D.new()
		_zmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_zmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_zmat.vertex_color_use_as_albedo = true
		_zmat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
		_zmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_zmat.render_priority = -1
	return _zmat


# Gün ışığına göre gölge koyuluğu (world3d her birkaç saniyede bir çağırabilir; çağrılmazsa gündüz değeri).
static func zemin_isik(gunduz: float) -> void:
	var m: StandardMaterial3D = zemin_mat()
	m.albedo_color = Color(1.0, 1.0, 1.0, lerpf(0.45, 1.0, clampf(gunduz, 0.0, 1.0)))


static func zemin_mesh(liste: Array) -> MeshInstance3D:
	if not ENABLED or not ZEMIN_ON or liste.is_empty():
		return null
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var au: Array = [0.0, 1.0, 1.0, 0.0]
	var ad: Array = [1.0, 0.85, 0.0]
	for e in liste:
		var g: Array = e
		var pts: Array = []
		var cols: Array = []
		for r in 3:
			var sr: Array = g[r]
			var pr: Array = []
			var cr: Array = []
			for c in 4:
				var p: Vector3 = sr[c]
				p.y = TR3.at(p.x, p.z) + ZEMIN_Y
				pr.append(p)
				cr.append(Color(0.0, 0.0, 0.0, ZEMIN_A * float(au[c]) * float(ad[r])))
			pts.append(pr)
			cols.append(cr)
		for r in 2:
			for c in 3:
				var q: Array = [[r, c], [r, c + 1], [r + 1, c + 1], [r, c], [r + 1, c + 1], [r + 1, c]]
				for ij in q:
					var i: int = int(ij[0])
					var j: int = int(ij[1])
					st.set_color(cols[i][j])
					st.set_normal(Vector3.UP)
					st.add_vertex(pts[i][j])
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "TenteZemin"
	mi.mesh = st.commit()
	mi.material_override = zemin_mat()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = ZEMIN_GOR
	return mi
