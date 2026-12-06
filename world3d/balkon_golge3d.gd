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
