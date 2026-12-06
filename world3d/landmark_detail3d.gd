extends RefCounted
# v47 H9: Simge yapıların ayrıntılı biçimleri. landmarks.gd her yapı için önce buraya sorar; ENABLED kapalıysa eski
# basit biçimler çizilir. Fonksiyonlar statik; L = landmarks.gd düğümü (_add/_box/_cyl/_dome yardımcıları onda).
#  - Selatin camisi: köşe payandası kuleleri, pencereli kasnak, ana kubbe + alem, yarım kubbeler ve eksedra kubbecikleri,
#    revaklı avlu (kubbecik sırası), sekizgen şadırvan, şerefeli minareler (tier 1: 2-3 şerefe), avlu köşesinde kısa minareler.
#  - Galata Kulesi: taş bantlar, pencere halkaları, kemerli seyir galerisi, sivri külah + alem.
#  - Saat kulesi: üç kademeli gövde, dört yüzde oyun saatini gösteren akrep-yelkovan (landmarks._process döndürür).
#  - Vapur iskelesi binası: suya bakan iki katlı bekleme salonu, kırma çatı, ortada saat kuleli giriş, ad tabelası, iskele.
#  - Saray: uzun beyaz cephede pilastr dizisi, korniş, ortada kubbeli tören salonu.
# KAPATMA: ENABLED = false → v46 simge yapıları.

const ENABLED: bool = true
const LEAD: Color = Color(0.52, 0.58, 0.63)
const GOLD: Color = Color(0.86, 0.68, 0.26)
const DARK: Color = Color(0.12, 0.13, 0.15)
const MARBLE: Color = Color(0.9, 0.89, 0.86)
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const BY = preload("res://world3d/bayrak3d.gd")   # v330 Kız Kulesi bayrağı
const GALATA_BAYRAK: bool = true                   # v341 Galata Kulesi galerisinde gönder + dalgalanan bayrak
const KULE_BAYRAK: bool = true                     # v350 saat kulesi terası köşesinde + iskele saat kulesi tepesinde gönder ve bayrak


static func _alem(L, top: Vector3, s: float) -> void:
	L._add(L._cyl(0.06 * s, 0.08 * s, 1.6 * s, 6), top + Vector3(0, 0.8 * s, 0), GOLD)
	var sp: SphereMesh = SphereMesh.new()
	sp.radius = 0.32 * s
	sp.height = 0.64 * s
	sp.radial_segments = 8
	sp.rings = 4
	L._add(sp, top + Vector3(0, 1.0 * s, 0), GOLD)
	L._add(L._cyl(0.0, 0.1 * s, 0.5 * s, 6), top + Vector3(0, 1.75 * s, 0), GOLD)


# Şerefeli minare: kare kaide, on iki köşeli gövde, mukarnaslı şerefeler, ince üst gövde, kurşun külah, alem.
static func minaret(L, p: Vector3, h: float, r: float, col: Color, serefe: int) -> void:
	L._add(L._box(Vector3(r * 2.6, 4.0, r * 2.6)), p + Vector3(0, 2.0, 0), col.darkened(0.05))
	var shaft_h: float = h * 0.8
	L._add(L._cyl(r, r * 1.08, shaft_h, 12), p + Vector3(0, shaft_h / 2.0, 0), col)
	for i in serefe:
		var y: float = shaft_h * (0.55 + 0.45 * float(i + 1) / float(serefe + 1)) if serefe > 1 else shaft_h * 0.82
		L._add(L._cyl(r * 1.65, r * 1.05, 0.9, 12), p + Vector3(0, y - 0.45, 0), col.darkened(0.08))     # mukarnas
		L._add(L._cyl(r * 1.7, r * 1.7, 0.25, 12), p + Vector3(0, y + 0.1, 0), col)                      # döşeme
		L._add(L._cyl(r * 1.66, r * 1.66, 0.95, 12), p + Vector3(0, y + 0.7, 0), col.darkened(0.15))     # korkuluk
	var up_h: float = h * 0.07
	L._add(L._cyl(r * 0.82, r * 0.86, up_h, 12), p + Vector3(0, shaft_h + up_h / 2.0, 0), col)
	var cone: float = h * 0.17
	L._add(L._cyl(0.0, r * 0.98, cone, 12), p + Vector3(0, shaft_h + up_h + cone / 2.0, 0), LEAD)
	_alem(L, p + Vector3(0, shaft_h + up_h + cone, 0), maxf(r, 0.7))


# v52 H9b: Cami gövdesi kurulur, sonra avlunun bakacağı yön sokak dokusuna göre seçilir ve yeni parçalar
# camiyi merkez alan bir dönme düğümüne taşınır. ORIENT = false → avlu hep kuzeyde (v47).
const ORIENT: bool = true
const PIER_FRONT: bool = true              # v52: iskele binası önünde turnike sırası + simitçi


static func mosque(L, p: Vector3, k: float, col: Color, tier: int, n: String) -> void:
	var before: int = L.get_child_count()
	_mosque_body(L, p, k, col, tier, n)
	if not ORIENT or n.begins_with("Ayasofya"):
		return
	var yaw: float = _court_yaw(p, 20.0 * k)
	if absf(yaw) < 0.001:
		return
	var kids: Array = []
	for i in range(before, L.get_child_count()):
		kids.append(L.get_child(i))
	var pivot: Node3D = Node3D.new()
	pivot.position = p
	pivot.rotation.y = yaw
	L.add_child(pivot)
	for ch in kids:
		var nd: Node3D = ch as Node3D
		if nd == null:
			continue
		L.remove_child(nd)
		pivot.add_child(nd)
		nd.position -= p


# Avlu için dört yönden en açık olanı: avlu alanındaki 5x5 noktada meydan/sokak/park +, yol −, su −−.
static func _court_yaw(p: Vector3, w: float) -> float:
	var best_yaw: float = 0.0
	var best: int = -1000
	for i in 4:
		var yaw: float = float(i) * PI / 2.0
		var d: Vector3 = Vector3(0, 0, -1).rotated(Vector3.UP, yaw)
		var side: Vector3 = Vector3(-d.z, 0, d.x)
		var c: Vector3 = p + d * w
		var sc: int = 0
		for a in range(-2, 3):
			for b in range(-2, 3):
				var q: Vector3 = c + d * (float(a) * w * 0.22) + side * (float(b) * w * 0.22)
				var t: int = Game.tile_type(Vector2(q.x, q.z) * 8.0)
				if t == 1 or t == 2 or t == 4 or t == 11:
					sc += 2
				elif t == 3:
					sc += 0
				elif t == 5 or t == 6:
					sc -= 1
				else:
					sc -= 3
		if sc > best:
			best = sc
			best_yaw = yaw
	return best_yaw


# Selatin camisi. Avlu yerelde -Z yönünde (kıble İstanbul'da güneydoğu; avlu karşı tarafta).
static func _mosque_body(L, p: Vector3, k: float, col: Color, tier: int, n: String) -> void:
	var w: float = 20.0 * k
	var hb: float = 11.0 * k
	L._add(L._box(Vector3(w, hb, w)), p + Vector3(0, hb / 2.0, 0), col)
	# köşe payanda kuleleri
	for c in [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1)]:
		var cv: Vector3 = c
		var tp: Vector3 = p + cv * (w * 0.43)
		L._add(L._cyl(1.3 * k, 1.4 * k, hb + 2.5 * k, 8), tp + Vector3(0, (hb + 2.5 * k) / 2.0, 0), col.darkened(0.04))
		L._add(L._dome(1.45 * k), tp + Vector3(0, hb + 2.5 * k, 0), LEAD)
	# yarım kubbeler + eksedra kubbecikleri (Ayasofya ve Süleymaniye iki yanda, Sultanahmet dört yanda)
	var dirs: Array = [Vector3(0, 0, 1), Vector3(0, 0, -1)]
	if n.begins_with("Sultanahmet") or tier == 2:
		dirs = [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]
	for d in dirs:
		var dv: Vector3 = d
		var side: Vector3 = Vector3(dv.z, 0, -dv.x)
		L._add(L._dome(w * 0.25), p + dv * w * 0.26 + Vector3(0, hb, 0), LEAD)
		for s in [-1.0, 1.0]:
			L._add(L._dome(w * 0.1), p + dv * w * 0.37 + side * (w * 0.24 * float(s)) + Vector3(0, hb, 0), LEAD)
	# kasnak + pencereler
	var dr: float = w * 0.37
	var dy: float = hb + 1.5 * k
	L._add(L._cyl(dr, dr * 1.03, 3.0 * k, 24), p + Vector3(0, dy, 0), col)
	for i in 16:
		var a: float = float(i) / 16.0 * TAU
		var wp: Vector3 = p + Vector3(sin(a) * dr * 1.01, dy, cos(a) * dr * 1.01)
		var wm = L._add(L._box(Vector3(0.9 * k, 1.6 * k, 0.12)), wp, DARK)
		wm.rotation.y = a
	# ana kubbe + alem
	var domer: float = w * 0.36
	L._add(L._dome(domer), p + Vector3(0, dy + 1.5 * k, 0), LEAD)
	_alem(L, p + Vector3(0, dy + 1.5 * k + domer, 0), 1.6 * k)
	# minareler
	var mr: float = 0.9 * maxf(k, 0.7)
	var mh: float = 34.0 * k + 6.0
	var ser: int = 3 if tier == 1 else 1
	var twin: bool = n.contains("Mihrimah")                # v54: iki minareli, tek şerefeli iskele camisi
	if twin:
		ser = 1
	var f: Vector3 = Vector3(0, 0, -1)
	var court: bool = not n.begins_with("Ayasofya")
	if n.begins_with("Ayasofya"):
		for c2 in [Vector3(1, 0, 1), Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(-1, 0, 1)]:
			minaret(L, p + (c2 as Vector3) * (w * 0.62), mh, mr, Color(0.86, 0.8, 0.72) if (c2 as Vector3).x > 0.0 else col, 1)
	else:
		var main_n: int = 4 if n.begins_with("Sultanahmet") else 2
		if twin:
			main_n = 2
		var corners: Array = [Vector3(1, 0, -1), Vector3(-1, 0, -1), Vector3(1, 0, 1), Vector3(-1, 0, 1)]
		for i in main_n:
			minaret(L, p + (corners[i] as Vector3) * (w * 0.56), mh, mr, col, ser)
		if tier == 1 and not twin:
			for s2 in [-1.0, 1.0]:                          # avlunun uzak köşelerinde daha kısa minareler
				minaret(L, p + f * (w * 1.52) + Vector3(w * 0.52 * float(s2), 0, 0), mh * 0.8, mr * 0.95, col, 2)
	if court:
		_courtyard(L, p + f * w, w, k, col)


# Revaklı avlu: alçak duvar, üç yanda kubbecik sırası, ortada sekizgen şadırvan.
static func _courtyard(L, c: Vector3, w: float, k: float, col: Color) -> void:
	var hw: float = 4.0 * k
	var half: float = w * 0.5
	L._add(L._box(Vector3(w, hw, 0.9)), c + Vector3(0, hw / 2.0, -half), col)
	L._add(L._box(Vector3(0.9, hw, w)), c + Vector3(-half, hw / 2.0, 0), col)
	L._add(L._box(Vector3(0.9, hw, w)), c + Vector3(half, hw / 2.0, 0), col)
	L._add(L._box(Vector3(4.0 * k, hw + 1.6 * k, 1.4)), c + Vector3(0, (hw + 1.6 * k) / 2.0, -half), col.darkened(0.05))   # taç kapı
	L._add(L._box(Vector3(2.2 * k, 2.8 * k, 1.5)), c + Vector3(0, 1.4 * k, -half), DARK)
	var bays: int = 5
	var bw: float = w / float(bays)
	var pd: float = bw * 0.9                                  # revak derinliği
	for i in bays:
		var x: float = -half + bw * (float(i) + 0.5)
		for e in [[Vector3(x, 0, -half + pd / 2.0), Vector3(bw, 0, pd)], [Vector3(-half + pd / 2.0, 0, x), Vector3(pd, 0, bw)], [Vector3(half - pd / 2.0, 0, x), Vector3(pd, 0, bw)]]:
			var ea: Array = e
			var bp: Vector3 = c + (ea[0] as Vector3)
			var bs: Vector3 = ea[1]
			L._add(L._box(Vector3(bs.x * 0.98, 0.5 * k, bs.z * 0.98)), bp + Vector3(0, hw - 0.25 * k, 0), col.darkened(0.06))
			L._add(L._dome(bw * 0.38), bp + Vector3(0, hw, 0), LEAD)
			L._add(L._cyl(0.25 * k, 0.28 * k, hw - 0.5 * k, 8), bp + Vector3(0, (hw - 0.5 * k) / 2.0, 0), MARBLE)
	# şadırvan
	L._add(L._cyl(2.0 * k, 2.1 * k, 1.2 * k, 8), c + Vector3(0, 0.6 * k, 0), MARBLE)
	for i in 8:
		var a: float = float(i) / 8.0 * TAU
		L._add(L._cyl(0.12 * k, 0.12 * k, 2.6 * k, 6), c + Vector3(sin(a) * 2.4 * k, 1.3 * k, cos(a) * 2.4 * k), MARBLE)
	L._add(L._cyl(3.0 * k, 3.0 * k, 0.35 * k, 8), c + Vector3(0, 2.75 * k, 0), col.darkened(0.1))
	L._add(L._dome(2.0 * k), c + Vector3(0, 2.9 * k, 0), LEAD)
	_alem(L, c + Vector3(0, 2.9 * k + 2.0 * k, 0), 0.6 * k)


# v54 H10d: Kız Kulesi. Suyun ortasında kayalık ada, taş rıhtımlı platform, alçak taş yapı, kare gövdeli kule,
# üstte seyir korkuluğu + fener odası (gece yanar, birleştirilmez: "keep") + kurşun külah + bayrak direği.
static func maiden_tower(L, p: Vector3) -> void:
	var stone: Color = Color(0.86, 0.83, 0.76)
	var rock: Color = Color(0.4, 0.38, 0.35)
	var b: Vector3 = Vector3(p.x, -0.7, p.z)
	for r in [[Vector3(0, 0, 0), 10.0], [Vector3(-6, 0, 3), 6.0], [Vector3(5, 0, -4), 5.5], [Vector3(2, 0, 6), 4.5]]:
		var ra: Array = r
		var rr: float = float(ra[1])
		L._add(L._cyl(rr * 0.82, rr, 1.8, 9), b + (ra[0] as Vector3) + Vector3(0, 0.5, 0), rock)
	L._add(L._box(Vector3(19.0, 0.8, 12.0)), b + Vector3(0, 1.75, 0), stone.darkened(0.12))              # rıhtım platformu
	L._add(L._box(Vector3(13.0, 4.2, 8.0)), b + Vector3(-1.5, 4.25, 0), stone)                           # alçak taş yapı
	L._add(L._box(Vector3(13.4, 0.35, 8.4)), b + Vector3(-1.5, 6.5, 0), stone.darkened(0.08))            # saçak
	for i in 5:
		L._add(L._box(Vector3(1.0, 1.6, 0.1)), b + Vector3(-6.5 + float(i) * 2.5, 4.4, 4.03), DARK)
		L._add(L._box(Vector3(1.0, 1.6, 0.1)), b + Vector3(-6.5 + float(i) * 2.5, 4.4, -4.03), DARK)
	var t: Vector3 = b + Vector3(3.0, 0, 0)
	L._add(L._box(Vector3(5.2, 15.0, 5.2)), t + Vector3(0, 9.5, 0), stone)                               # kule gövdesi
	L._add(L._box(Vector3(5.8, 0.4, 5.8)), t + Vector3(0, 12.0, 0), stone.darkened(0.1))                 # kat silmesi
	for sd in [Vector3(0, 0, 2.63), Vector3(0, 0, -2.63), Vector3(2.63, 0, 0), Vector3(-2.63, 0, 0)]:
		var w: MeshInstance3D = L._add(L._box(Vector3(0.9, 2.0, 0.1)), t + (sd as Vector3) + Vector3(0, 14.5, 0), DARK)
		if absf((sd as Vector3).x) > 0.1:
			w.rotation.y = PI / 2.0
	L._add(L._cyl(3.4, 3.4, 0.3, 12), t + Vector3(0, 17.15, 0), stone.darkened(0.1))                     # seyir galerisi
	L._add(L._cyl(3.3, 3.3, 0.9, 12), t + Vector3(0, 17.75, 0), Color(0.2, 0.22, 0.24))                  # korkuluk
	L._add(L._cyl(1.9, 2.0, 2.4, 12), t + Vector3(0, 18.5, 0), stone)                                    # fener gövdesi
	var lamp: MeshInstance3D = L._add(L._cyl(1.6, 1.6, 1.5, 12), t + Vector3(0, 20.4, 0), Color(1.0, 0.92, 0.7))
	var lm: StandardMaterial3D = lamp.material_override as StandardMaterial3D
	lm.emission_enabled = true
	lm.emission = Color(1.0, 0.85, 0.55)
	lm.emission_energy_multiplier = 1.5
	lamp.set_meta("keep", true)                                 # _merge emisyonu silmesin
	L._add(L._cyl(0.0, 2.1, 3.2, 12), t + Vector3(0, 22.75, 0), LEAD)                                    # kurşun külah
	L._add(L._cyl(0.05, 0.05, 3.0, 4), t + Vector3(0, 25.8, 0), DARK)                                     # bayrak direği
	if BY.ENABLED:                                                                                         # v330 dalgalanan bayrak
		var by: Node3D = BY.bayrak_dugum(0.8)
		by.set_meta("keep", true)
		by.position = t + Vector3(0, 26.8, 0)
		L.add_child(by)
		BY.sabit_kaydet(by)
	else:
		L._add(L._box(Vector3(0.05, 0.7, 1.1)), t + Vector3(0, 26.8, 0.55), Color(0.85, 0.1, 0.12))


# Galata Kulesi.
static func galata(L, p: Vector3) -> void:
	var r: float = 5.2
	var h: float = 46.0
	var stone: Color = Color(0.78, 0.72, 0.62)
	L._add(L._cyl(r, r * 1.1, h, 24), p + Vector3(0, h / 2.0, 0), stone)
	for i in 4:
		var by: float = 9.0 + float(i) * 8.5
		var rr: float = r * (1.1 - 0.1 * by / h) + 0.12
		L._add(L._cyl(rr, rr, 0.45, 24), p + Vector3(0, by, 0), stone.lightened(0.12))
		for j in 6:                                          # pencere halkası
			var a: float = (float(j) + 0.5 * float(i % 2)) / 6.0 * TAU
			var wm = L._add(L._box(Vector3(0.7, 1.4, 0.15)), p + Vector3(sin(a) * (rr - 0.08), by + 3.0, cos(a) * (rr - 0.08)), DARK)
			wm.rotation.y = a
	var gy: float = h * 0.86
	L._add(L._cyl(r * 1.14, r * 1.05, 0.8, 24), p + Vector3(0, gy, 0), stone.darkened(0.1))          # galeri döşemesi
	L._add(L._cyl(r * 0.98, r * 0.98, 3.2, 24), p + Vector3(0, gy + 2.0, 0), DARK)                   # kemerli açıklıklar (koyu)
	for j in 12:
		var a2: float = float(j) / 12.0 * TAU
		var pm = L._add(L._box(Vector3(0.7, 3.2, 0.6)), p + Vector3(sin(a2) * r * 1.0, gy + 2.0, cos(a2) * r * 1.0), stone)
		pm.rotation.y = a2
	L._add(L._cyl(r * 1.16, r * 1.16, 0.9, 24), p + Vector3(0, gy + 0.85, 0), stone.lightened(0.05))   # korkuluk
	L._add(L._cyl(r * 1.08, r * 1.08, 0.6, 24), p + Vector3(0, gy + 3.9, 0), stone)
	L._add(L._cyl(0.0, r * 1.12, 12.0, 24), p + Vector3(0, gy + 4.2 + 6.0, 0), LEAD)
	_alem(L, p + Vector3(0, gy + 4.2 + 12.0, 0), 1.0)
	if GALATA_BAYRAK and BY.ENABLED:
		# v341: galeri korkuluğunun güney (Haliç) tarafında, korkuluğun hemen dışında dik gönder; büyük bayrak uzaktan
		#  siluette okunsun (g >= 1.5: 400 m görünür). Rüzgâr yönüne döner (bayrak3d SABIT). Bayrak 2,4 m: kuleye dönse bile
		#  külaha değmez (gönder ekseni 1,2r, o yükseklikte külah yarıçapı ~0,67r).
		var gp: Vector3 = p + Vector3(0.0, gy + 1.3, r * 1.2)
		L._add(L._cyl(0.07, 0.09, 9.5, 6), gp + Vector3(0, 4.75, 0), DARK)
		L._add(L._cyl(0.14, 0.14, 0.2, 8), gp + Vector3(0, 9.6, 0), GOLD)
		L._add(L._box(Vector3(0.12, 0.12, r * 0.08)), gp + Vector3(0, 0.1, -r * 0.03), DARK)        # korkuluğa kelepçe
		var by: Node3D = BY.bayrak_dugum(1.6)
		by.set_meta("keep", true)
		by.position = gp + Vector3(0, 8.7, 0)
		L.add_child(by)
		BY.sabit_kaydet(by)


# Saat kulesi: dört yüzde akrep/yelkovan → L.hands'e kaydedilir (landmarks._process oyun saatine göre döndürür).
static func clock_tower(L, p: Vector3, h: float) -> void:
	L._add(L._box(Vector3(6.0, 1.2, 6.0)), p + Vector3(0, 0.6, 0), MARBLE)
	L._add(L._box(Vector3(4.6, h * 0.45, 4.6)), p + Vector3(0, 1.2 + h * 0.225, 0), Color(0.86, 0.82, 0.74))
	L._add(L._box(Vector3(5.0, 0.5, 5.0)), p + Vector3(0, 1.2 + h * 0.45, 0), MARBLE)
	var y2: float = 1.45 + h * 0.45
	var t2: float = h * 0.32
	L._add(L._box(Vector3(4.0, t2, 4.0)), p + Vector3(0, y2 + t2 / 2.0, 0), Color(0.9, 0.86, 0.78))
	var cy: float = y2 + t2 * 0.6
	for i in 4:
		var yaw: float = float(i) * PI / 2.0
		var nrm: Vector3 = Vector3(sin(yaw), 0, cos(yaw))
		var face = L._add(L._cyl(1.3, 1.3, 0.1, 20), p + nrm * 2.03 + Vector3(0, cy, 0), Color(0.97, 0.96, 0.9))
		face.rotation = Vector3(PI / 2.0, yaw, 0.0)
		var ring = L._add(L._cyl(1.42, 1.42, 0.06, 20), p + nrm * 2.0 + Vector3(0, cy, 0), GOLD)
		ring.rotation = Vector3(PI / 2.0, yaw, 0.0)
		var pivot: Node3D = Node3D.new()
		pivot.set_meta("keep", true)                      # landmarks._merge birleştirmesin (kollar döner)
		pivot.position = p + nrm * 2.12 + Vector3(0, cy, 0)
		pivot.rotation.y = yaw
		L.add_child(pivot)
		var hs: Array = []
		for e in [[0.62, 0.11], [1.05, 0.07]]:
			var ea: Array = e
			var arm: Node3D = Node3D.new()
			pivot.add_child(arm)
			var hm: MeshInstance3D = MeshInstance3D.new()
			hm.mesh = L._box(Vector3(float(ea[1]), float(ea[0]), 0.04))
			hm.material_override = L._mat(DARK)
			hm.position = Vector3(0, float(ea[0]) * 0.42, 0.02 + float(hs.size()) * 0.03)
			arm.add_child(hm)
			hs.append(arm)
		L.hands.append(hs)
	var y3: float = y2 + t2
	L._add(L._box(Vector3(4.6, 0.45, 4.6)), p + Vector3(0, y3 + 0.22, 0), MARBLE)
	L._add(L._cyl(1.3, 1.5, 2.6, 8), p + Vector3(0, y3 + 1.75, 0), Color(0.9, 0.86, 0.78))
	L._add(L._dome(1.6), p + Vector3(0, y3 + 3.05, 0), LEAD)
	_alem(L, p + Vector3(0, y3 + 4.65, 0), 0.8)
	if KULE_BAYRAK and BY.ENABLED:
		# v350: üst terasın köşesinde 4 m gönder; bayrak kubbenin omzundan yukarıda (rüzgâr içeri esse de kubbeye girmez)
		var kp: Vector3 = p + Vector3(1.95, y3 + 0.45, 1.95)
		L._add(L._cyl(0.04, 0.06, 4.0, 6), kp + Vector3(0, 2.0, 0), DARK)
		L._add(L._cyl(0.09, 0.09, 0.14, 8), kp + Vector3(0, 4.05, 0), GOLD)
		var by: Node3D = BY.bayrak_dugum(0.8)
		by.set_meta("keep", true)
		by.position = kp + Vector3(0, 3.55, 0)
		L.add_child(by)
		BY.sabit_kaydet(by)


# Vapur iskelesi binası: suya en yakın yön bulunur; bina karadan suya uzanır, iskele suya çıkar.
static func ferry_pier(L, p: Vector3, n: String) -> void:
	var best: Vector3 = Vector3.ZERO
	var best_d: float = 1e9
	for i in 8:
		var a: float = float(i) / 8.0 * TAU
		var d: Vector3 = Vector3(sin(a), 0, cos(a))
		for step in range(1, 9):
			var q: Vector3 = p + d * float(step) * 4.0
			if Game.tile_type(Vector2(q.x, q.z) * 8.0) == 0:
				if float(step) < best_d:
					best_d = float(step)
					best = d
				break
	if best == Vector3.ZERO:
		return
	var f: Vector3 = best                                    # suya doğru
	var yaw: float = atan2(f.x, f.z)
	var root: Node3D = Node3D.new()
	root.position = p + f * (best_d * 4.0 - 2.0)             # bina kıyı çizgisinde başlar
	root.rotation.y = yaw
	L.add_child(root)
	var wall: Color = Color(0.93, 0.91, 0.85)
	var roof: Color = Color(0.36, 0.42, 0.42)
	var trim: Color = Color(0.3, 0.42, 0.45)
	# yerel: +Z suya, X kıyı boyunca
	_lb(L, root, Vector3(0, 0.2, 6.0), Vector3(26.0, 0.4, 14.0), Color(0.5, 0.5, 0.5))           # kazık üstü döşeme
	_lb(L, root, Vector3(0, 2.4, 6.0), Vector3(24.0, 4.0, 12.0), wall)                             # zemin kat
	_lb(L, root, Vector3(0, 6.2, 6.0), Vector3(22.0, 3.6, 10.5), wall.darkened(0.03))              # üst kat
	_lb(L, root, Vector3(0, 4.5, 6.0), Vector3(24.6, 0.35, 12.6), trim)                            # kat silmesi
	for side in [-1.0, 1.0]:
		for i in 7:
			var x: float = -10.0 + float(i) * 3.33
			_lb(L, root, Vector3(x, 2.6, 6.0 + 6.02 * float(side)), Vector3(1.6, 2.4, 0.08), DARK)
			_lb(L, root, Vector3(x, 6.3, 6.0 + 5.27 * float(side)), Vector3(1.3, 2.0, 0.08), DARK)
	_lb(L, root, Vector3(0, 8.3, 6.0), Vector3(23.4, 0.4, 11.8), trim)                             # saçak
	_pyramid(L, root, Vector3(0, 9.8, 6.0), Vector3(16.5, 2.6, 8.6), roof)                     # kırma çatı
	# kara tarafında saat kuleli giriş
	_lb(L, root, Vector3(0, 6.5, -0.6), Vector3(4.6, 13.0, 2.0), wall)
	_lb(L, root, Vector3(0, 1.7, -1.65), Vector3(2.6, 3.4, 0.1), DARK)
	var cf: MeshInstance3D = _lb(L, root, Vector3(0, 10.8, -1.62), Vector3(1.6, 1.6, 0.06), Color(0.97, 0.96, 0.9))
	cf.rotation.z = PI / 4.0
	_pyramid(L, root, Vector3(0, 14.2, -0.6), Vector3(3.6, 2.4, 3.0), roof)
	if KULE_BAYRAK and BY.ENABLED:
		# v350: iskele saat kulesinin sivri çatısında gönder + bayrak (vapurdan ve sahilden siluette okunur)
		_lb(L, root, Vector3(0, 16.6, -0.6), Vector3(0.08, 3.4, 0.08), DARK)
		var by2: Node3D = BY.bayrak_dugum(1.0)
		by2.set_meta("keep", true)
		by2.position = Vector3(0, 17.7, -0.6)
		root.add_child(by2)
		BY.sabit_kaydet(by2)
	# ad tabelası (kara tarafı)
	var ad: String = n.split(" ")[0].replace("i", "İ").to_upper()
	var lab: Label3D = Label3D.new()
	lab.text = ad
	lab.font = FONT
	lab.font_size = 64
	lab.pixel_size = 0.012
	lab.modulate = Color(0.95, 0.95, 0.9)
	lab.outline_size = 10
	lab.outline_modulate = Color(0.1, 0.18, 0.22)
	lab.position = Vector3(5.5, 4.9, -0.1)
	lab.rotation.y = PI                                       # Label3D +Z'ye bakar; kara tarafı -Z
	root.add_child(lab)
	# suya uzanan iskele + babalar
	_lb(L, root, Vector3(0, 0.25, 15.5), Vector3(8.0, 0.35, 5.0), Color(0.45, 0.42, 0.38))
	for s2 in [-3.5, 3.5]:
		_lb(L, root, Vector3(float(s2), 0.7, 17.6), Vector3(0.4, 0.6, 0.4), Color(0.15, 0.15, 0.16))
	if PIER_FRONT:
		_pier_front(L, root)


# v52 H9b: kara tarafında (yerel -Z) İstanbulkard turnike sırası, üstünde tabela; yanda camlı simit arabası
# ve simitçi. Turnikeler girişin 2 m önünde, araba girişin sağında.
static func _pier_front(L, root: Node3D) -> void:
	var steel: Color = Color(0.62, 0.64, 0.66)
	var yellow: Color = Color(0.95, 0.78, 0.15)
	var navy: Color = Color(0.12, 0.22, 0.42)
	for i in 6:
		var x: float = -3.0 + float(i) * 1.2
		_lb(L, root, Vector3(x, 0.5, -3.8), Vector3(0.26, 1.0, 0.9), steel)                        # gövde
		_lb(L, root, Vector3(x, 1.04, -4.05), Vector3(0.22, 0.08, 0.28), yellow)                   # kart okuyucu
		_lb(L, root, Vector3(x + 0.38, 0.85, -3.8), Vector3(0.5, 0.04, 0.04), DARK)                # kol
	for sx in [-3.9, 3.9]:
		_lb(L, root, Vector3(float(sx), 1.4, -3.8), Vector3(0.14, 2.8, 0.14), navy)
	_lb(L, root, Vector3(0, 2.95, -3.8), Vector3(8.1, 0.5, 0.12), navy)
	var lab: Label3D = Label3D.new()
	lab.text = "İSTANBULKARD  ·  BAS GEÇ"
	lab.font = FONT
	lab.font_size = 48
	lab.pixel_size = 0.007
	lab.modulate = Color(1.0, 0.95, 0.75)
	lab.outline_size = 6
	lab.outline_modulate = Color(0.05, 0.1, 0.2)
	lab.position = Vector3(0, 2.95, -3.88)
	lab.rotation.y = PI
	lab.double_sided = false
	root.add_child(lab)
	# simit arabası: kırmızı gövde, tekerlek, camlı vitrin, üstte simit kulesi
	var red: Color = Color(0.72, 0.12, 0.1)
	var cart: Vector3 = Vector3(6.2, 0.0, -6.0)
	_lb(L, root, cart + Vector3(0, 0.75, 0), Vector3(1.5, 0.7, 0.85), red)
	for wx in [-0.55, 0.55]:
		_lb(L, root, cart + Vector3(float(wx), 0.22, 0.45), Vector3(0.36, 0.36, 0.08), DARK)
	_lb(L, root, cart + Vector3(0, 1.45, 0), Vector3(1.4, 0.7, 0.75), Color(0.8, 0.88, 0.92))     # vitrin (cam)
	_lb(L, root, cart + Vector3(0, 1.83, 0), Vector3(1.5, 0.06, 0.85), red)
	var simit: Color = Color(0.62, 0.36, 0.14)
	for j in 9:
		var t: TorusMesh = TorusMesh.new()
		t.inner_radius = 0.05
		t.outer_radius = 0.12
		t.rings = 10
		t.ring_segments = 6
		var lv: int = 0 if j < 5 else (1 if j < 8 else 2)
		var idx: float = float(j) if j < 5 else (float(j - 5) + 0.5 if j < 8 else 2.0)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = t
		mi.material_override = L._mat(simit)
		mi.position = cart + Vector3(-0.5 + idx * 0.25, 1.9 + float(lv) * 0.05, 0.0)
		root.add_child(mi)
	# simitçi: beyaz önlük, kasket; arabanın arkasında yolcuya bakar (-Z)
	var sp: Vector3 = cart + Vector3(0, 0, 0.8)
	_lb(L, root, sp + Vector3(0, 0.48, 0), Vector3(0.36, 0.95, 0.24), Color(0.2, 0.2, 0.24))
	_lb(L, root, sp + Vector3(0, 1.28, 0), Vector3(0.48, 0.65, 0.3), Color(0.93, 0.93, 0.9))
	_lb(L, root, sp + Vector3(0, 1.73, 0), Vector3(0.24, 0.26, 0.22), Color(0.82, 0.62, 0.46))
	_lb(L, root, sp + Vector3(0, 1.9, -0.05), Vector3(0.28, 0.08, 0.34), Color(0.25, 0.25, 0.28))


# Kare tabanlı piramit (kırma çatı): önce 45° döndür, sonra ölçekle (ölçek üst düğümde, eğilme olmasın).
static func _pyramid(L, root: Node3D, c: Vector3, s: Vector3, col: Color) -> void:
	var sc: Node3D = Node3D.new()
	sc.position = c
	sc.scale = s
	root.add_child(sc)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = L._cyl(0.0, 1.0, 1.0, 4)
	mi.material_override = L._mat(col)
	mi.rotation.y = PI / 4.0
	sc.add_child(mi)


static func _lb(L, root: Node3D, c: Vector3, s: Vector3, col: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = L._box(s)
	mi.material_override = L._mat(col)
	mi.position = c
	root.add_child(mi)
	return mi


# Saray: uzun beyaz cephe, pilastr dizisi, korniş, kubbeli tören salonu.
static func palace(L, p: Vector3) -> void:
	var white: Color = Color(0.94, 0.93, 0.89)
	L._add(L._box(Vector3(60.0, 12.0, 18.0)), p + Vector3(0, 6.0, 0), white)
	L._add(L._box(Vector3(61.0, 0.8, 19.0)), p + Vector3(0, 12.2, 0), white.darkened(0.08))     # korniş
	L._add(L._box(Vector3(59.0, 1.2, 17.0)), p + Vector3(0, 13.1, 0), white)                   # atik
	for i in 19:
		var x: float = -27.0 + float(i) * 3.0
		for z in [9.05, -9.05]:
			L._add(L._box(Vector3(0.7, 11.0, 0.25)), p + Vector3(x, 5.5, float(z)), white.lightened(0.04))
			if i < 18:
				L._add(L._box(Vector3(1.3, 2.6, 0.1)), p + Vector3(x + 1.5, 7.6, float(z) * 1.003), DARK)
				L._add(L._box(Vector3(1.3, 2.4, 0.1)), p + Vector3(x + 1.5, 2.6, float(z) * 1.003), DARK)
	L._add(L._box(Vector3(18.0, 17.0, 20.0)), p + Vector3(0, 8.5, 0), white)
	L._add(L._cyl(6.4, 6.6, 2.4, 24), p + Vector3(0, 18.2, 0), white.darkened(0.04))
	L._add(L._dome(6.2), p + Vector3(0, 19.4, 0), LEAD)
	_alem(L, p + Vector3(0, 25.6, 0), 1.0)
