extends RefCounted
# v51 H11b: Bölgesel cephe ayrıntısı (facade_life3d.gd çağırır; b = buildings3d.gd yardımcıları).
#  - Bodrum ("ege"): beyaz evlerde pencere yanlarında mavi (bazen yeşil) ahşap pancur, kapı/köşe dibinde begonvil.
#  - Adana ("adana"): balkonlara çizgili gölgelik bezi, pencerelerde klima dış ünitesi çok daha sık (sıcak!).
#  - Antalya otel semtleri ("otel": Lara, Konyaaltı): balkonlarda cam korkuluk, cephede dikey otel tabelası şeridi yok,
#    sade beyaz blok; diğer Antalya semtleri apartman gibi.
# KAPATMA: ENABLED = false → v50 cephesi.

const ENABLED: bool = true
const SEMT = preload("res://world3d/semt3d.gd")
const SHUTTER: Array = [Color(0.16, 0.36, 0.66), Color(0.18, 0.42, 0.72), Color(0.2, 0.5, 0.45)]
const BOUG: Color = Color(0.82, 0.16, 0.56)
const LEAF: Color = Color(0.2, 0.42, 0.18)
const CLOTH: Array = [Color(0.2, 0.55, 0.35), Color(0.9, 0.55, 0.15), Color(0.2, 0.4, 0.7), Color(0.85, 0.82, 0.7)]


static func mode(b) -> String:
	if not ENABLED:
		return ""
	match Game.region:
		"bodrum":
			return "ege"
		"adana":
			return "adana"
		"antalya":
			var sm: Dictionary = SEMT.at(int(b._x0 / 6.0), int(b._z0 / 6.0))
			var ad: String = String(sm.get("ad", ""))
			if ad == "Lara" or ad == "Konyaaltı":
				return "otel"
	return ""


# Pencere başına klima olasılığı (facade_life3d.side): Adana'da yaz sıcağı → neredeyse her pencerede.
static func klima_p(b, k: int, base: float) -> float:
	if mode(b) == "adana" and k != 1:
		return 0.34
	return base


# Cephe sonu ekleri (facade_life3d.side sonunda).
static func side(b, sd: SurfaceTool, s: int, k: int, gh: float, fh: float, n: int, cu0: float, cu1: float, dd: float) -> void:
	if mode(b) != "ege" or k == 4:
		return
	var rng: RandomNumberGenerator = b.rng
	var sc: Color = SHUTTER[rng.randi() % SHUTTER.size()]
	var m: float = 1.5
	var cols: int = int(6.0 / m)
	for i in n:
		var ys: float = gh + float(i) * fh + 0.3 * fh
		var wh: float = fh * 0.5
		for j in cols:
			var uc: float = (float(j) + 0.5) * m
			if uc > cu0 and uc < cu1:
				continue
			if uc < b._pc.lo(s) + 0.4 or uc > b._pc.hi(s) - 0.4:
				continue
			if rng.randf() < 0.45:
				continue
			for sg in [-1.0, 1.0]:
				var u0: float = uc + float(sg) * 0.36
				var u1: float = uc + float(sg) * 0.62
				b._fb(sd, s, minf(u0, u1), maxf(u0, u1), dd, dd + 0.05, ys, ys + wh, sc, b._dk(sc, 0.85), false)
				for t in 3:                                  # pancur çıtaları
					var yy: float = ys + wh * (0.2 + 0.3 * float(t))
					b._fq(sd, s, minf(u0, u1) + 0.02, maxf(u0, u1) - 0.02, dd + 0.055, yy, yy + 0.04, b._dk(sc, 0.7))
	# begonvil: cephenin bir ucunda yerden zemin kat üstüne tırmanan mor-pembe öbek
	if rng.randf() < 0.55:
		var bu: float = b._pc.lo(s) + 0.3 if rng.randf() < 0.5 else b._pc.hi(s) - 1.5
		b._fb(sd, s, bu + 0.5, bu + 0.62, dd, dd + 0.12, 0.0, gh + 0.6, Color(0.4, 0.28, 0.18), Color(0.36, 0.25, 0.16), false)
		for q in 7:
			var qu: float = bu + rng.randf() * 1.1
			var qy: float = 0.8 + rng.randf() * (gh + 0.4)
			var qs: float = 0.35 + rng.randf() * 0.3
			var col: Color = BOUG if rng.randf() < 0.7 else LEAF
			b._fb(sd, s, qu, qu + qs, dd + 0.05, dd + 0.05 + qs * 0.6, qy, qy + qs, col.lightened(0.05), col, true)


# Balkon ekleri (facade_life3d.balcony sonunda): Adana gölgelik bezi, Antalya otel cam korkuluk.
static func balcony(b, sd: SurfaceTool, s: int, u0: float, u1: float, yb: float) -> void:
	var md: String = mode(b)
	if md == "":
		return
	var rng: RandomNumberGenerator = b.rng
	var y: float = yb + 0.15
	if md == "adana" and rng.randf() < 0.65:
		var c: Color = CLOTH[rng.randi() % CLOTH.size()]
		b._q(sd, b._p(s, u0 + 0.05, 0.0, y + 2.45), b._p(s, u1 - 0.05, 0.0, y + 2.45), b._p(s, u1 - 0.05, 1.05, y + 1.75), b._p(s, u0 + 0.05, 1.05, y + 1.75), Vector3.UP, c)
		for t in 3:                                          # beyaz çizgiler
			var tu: float = u0 + 0.3 + (u1 - u0 - 0.6) * float(t) / 2.0
			b._q(sd, b._p(s, tu, 0.0, y + 2.46), b._p(s, tu + 0.16, 0.0, y + 2.46), b._p(s, tu + 0.16, 1.05, y + 1.76), b._p(s, tu, 1.05, y + 1.76), Vector3.UP, Color(0.95, 0.94, 0.9))
		b._fq(sd, s, u0 + 0.05, u1 - 0.05, 1.05, y + 1.45, y + 1.75, b._dk(c, 0.85))   # sarkan saçak
	elif md == "otel":
		b._fb(sd, s, u0 + 0.05, u1 - 0.05, 0.98, 1.02, y, y + 1.0, Color(0.6, 0.78, 0.84), Color(0.55, 0.72, 0.8), false)
		b._fb(sd, s, u0 + 0.05, u1 - 0.05, 0.96, 1.04, y + 1.0, y + 1.05, Color(0.85, 0.86, 0.88), Color(0.8, 0.8, 0.82), false)
