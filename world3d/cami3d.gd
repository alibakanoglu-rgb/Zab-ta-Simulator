extends RefCounted
# v369 L1: Gerçek ölçülü cami (plan: world3d/cami_plan.gd, ölçüler: data/camiler.json).
# Klasik Osmanlı kurgusu: harim gövdesi (pencere sıraları, mihrap çıkıntısı, taç kapı), kubbe kaidesi, pencereli
# kasnak, kurşun ana kubbe + alem, gerçek çeyrek küre yarım kubbeler (iki/dört yön, köşe), eksedra kubbecikleri,
# ağırlık kuleleri, son cemaat revakı (sütun + kubbecik), revaklı avlu (üç kapı, kubbecik sırası, şadırvan),
# hazire (mezar taşı + servi), yükseltilmiş teras (Rüstem Paşa: altı dükkân kemerleri), çatılı cami (Arap Camii
# kare kulesi), Bizans kökenli tuğla camiler. Minare: landmark_detail3d.minaret (şerefe sayısı ve boy tablodan).
# Avlu yürünebilir: duvarlar kapı aralıklı ayrı parçalar; yüksekteki kubbecik/çatı katı değil (yapi_carpisma).
# KAPATMA: cami_plan.gd → ENABLED = false.

const CP = preload("res://world3d/cami_plan.gd")
const LD = preload("res://world3d/landmark_detail3d.gd")
const TR = preload("res://world3d/terrain3d.gd")
const CM = preload("res://world3d/cami_malzeme.gd")
const AZ = preload("res://world3d/avlu_zemin3d.gd")     # v411 avlu taş döşemesi (AZ.ENABLED)
const KL = preload("res://world3d/kilise3d.gd")      # v455 kilise gövdesi
const CK = preload("res://world3d/cami_kandil3d.gd")    # v410 şerefe kandilleri + Ramazan mahyası (CK.ENABLED)
const LEAD: Color = Color(0.52, 0.58, 0.63)
const DARK: Color = Color(0.12, 0.13, 0.15)
const MARBLE: Color = Color(0.9, 0.89, 0.86)
# v402 (Ali 10.12: "cami kapıları düz siyah"): pencereler cam (cami_malzeme yansıtır, gece yanar), mermer
# söve + alt sırada demir parmaklık; taç kapı çift kanatlı ceviz kapı (göbekli panolar, pirinç tokmak, kitabe).
# KAPATMA: KAPI_PENCERE = false → v401 düz koyu dikdörtgenler.
const KAPI_PENCERE: bool = true
const PAYANDA_EGIK: bool = true     # v408 Ayasofya payandaları: kutu yerine eğimli, kademeli Osmanlı payandası
const CAM: Color = Color(0.2, 0.26, 0.3)
const AHSAP: Color = Color(0.3, 0.18, 0.1)
const AHSAP_ACIK: Color = Color(0.42, 0.27, 0.15)
const PIRINC: Color = Color(0.76, 0.6, 0.28)
const KITABE: Color = Color(0.1, 0.27, 0.2)
const DEMIR: Color = Color(0.08, 0.08, 0.09)
const SERVI: Color = Color(0.16, 0.27, 0.17)
const RENK: Dictionary = {"tas": Color(0.84, 0.8, 0.72), "tugla": Color(0.66, 0.43, 0.34),
	"ayasofya": Color(0.82, 0.6, 0.5), "beyaz": Color(0.9, 0.88, 0.84)}


static func build(L, v: Dictionary) -> void:
	var pl: Dictionary = CP.plan(v, Game.land, Game.world_size)
	var s: Dictionary = pl["s"]
	var org: Vector2 = CP.to_px(pl, 0.0, 0.0) / CP.M_PX
	var gy: float = TR.at(org.x, org.y)
	var before: int = L.get_child_count()
	if String(s["tur"]) == "kilise":
		KL.govde(L, s)                     # v455 kilise (kilise3d.gd ENABLED)
	else:
		CK.basla()
		_body(L, s)
		CK.mahya(L, String(v.get("n", "")))
	var pivot: Node3D = Node3D.new()
	pivot.position = Vector3(org.x, gy, org.y)
	pivot.rotation.y = float(pl["yaw"])
	var kids: Array = []
	for i in range(before, L.get_child_count()):
		kids.append(L.get_child(i))
	L.add_child(pivot)
	for ch in kids:
		var nd: Node3D = ch as Node3D
		if nd == null:
			continue
		L.remove_child(nd)
		pivot.add_child(nd)
	if CM.ENABLED:
		CM.kaydet(pivot, String(s["renk"]))   # v370 taş deseni (cami_malzeme.gd)


static func _b(L, c: Vector3, sz: Vector3, col: Color) -> MeshInstance3D:
	return L._add(L._box(sz), c, col)


# v402: harim penceresi. c = dış yüz merkezi, ry = yüzün dönüşü (0: +Z'ye bakar), alt = zemin sırası (parmaklıklı).
static func _pencere(L, c: Vector3, ry: float, alt: bool) -> void:
	if not KAPI_PENCERE:
		var w0: MeshInstance3D = _b(L, c, Vector3(1.3, 2.1, 0.14), DARK)
		w0.rotation.y = ry
		return
	var dis: Vector3 = Vector3(sin(ry), 0.0, cos(ry))
	var sag: Vector3 = Vector3(cos(ry), 0.0, -sin(ry))
	var parca: Array = [
		[Vector3.ZERO, Vector3(1.3, 2.1, 0.14), CAM],
		[Vector3(0, 1.17, 0.03), Vector3(1.7, 0.24, 0.14), MARBLE],      # lento
		[Vector3(0, -1.15, 0.06), Vector3(1.6, 0.16, 0.26), MARBLE],     # denizlik
	]
	for xs in [-1.0, 1.0]:
		parca.append([Vector3(float(xs) * 0.74, 0, 0.03), Vector3(0.18, 2.1, 0.14), MARBLE])   # söve
	if alt:
		for k in 4:
			parca.append([Vector3(-0.45 + 0.3 * float(k), 0, 0.06), Vector3(0.05, 2.0, 0.05), DEMIR])
		parca.append([Vector3(0, 0.3, 0.06), Vector3(1.24, 0.05, 0.05), DEMIR])
	for pr in parca:
		var o: Vector3 = pr[0]
		var mi: MeshInstance3D = _b(L, c + sag * o.x + Vector3(0, o.y, 0) + dis * o.z, pr[1], pr[2])
		mi.rotation.y = ry


# v402: taç kapı — mermer çerçeve, çift kanat ceviz kapı (her kanatta 3 göbekli pano), pirinç tokmak, üstte kitabe.
# c = kapının dış yüz merkezi; kapı -Z'ye (dışarı) bakar.
static func _kapi(L, c: Vector3, gen: float, yuk: float) -> void:
	_b(L, c + Vector3(0, 0.25, 0.08), Vector3(gen + 0.8, yuk + 0.9, 0.2), MARBLE)
	_b(L, c + Vector3(0, yuk * 0.5 + 0.42, -0.06), Vector3(gen + 0.3, 0.55, 0.06), KITABE)
	_b(L, c + Vector3(0, yuk * 0.5 + 0.42, -0.1), Vector3(gen - 0.2, 0.06, 0.02), PIRINC)
	var kg: float = gen * 0.5 - 0.04
	for xs in [-1.0, 1.0]:
		var kx: float = float(xs) * gen * 0.25
		_b(L, c + Vector3(kx, 0, -0.04), Vector3(kg, yuk, 0.1), AHSAP)
		for k in 3:
			var py: float = -yuk * 0.3 + yuk * 0.3 * float(k)
			_b(L, c + Vector3(kx, py, -0.1), Vector3(kg * 0.72, yuk * 0.24, 0.04), AHSAP_ACIK)
			_b(L, c + Vector3(kx, py, -0.13), Vector3(kg * 0.3, yuk * 0.09, 0.03), AHSAP)
		_b(L, c + Vector3(float(xs) * 0.16, -0.15, -0.14), Vector3(0.12, 0.12, 0.08), PIRINC)
	_b(L, c + Vector3(0, 0, -0.1), Vector3(0.04, yuk, 0.03), AHSAP_ACIK)   # kanat birleşimi


# Çeyrek küre (yarım kubbe): taban yarım çemberi XZ düzleminde, açık yüzü -Z (ana kubbeye bakar), +Z dışa.
static func _ceyrek(r: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var na: int = 12
	var ne: int = 6
	for i in na:
		for j in ne:
			var a0: float = PI * float(i) / float(na)
			var a1: float = PI * float(i + 1) / float(na)
			var e0: float = PI * 0.5 * float(j) / float(ne)
			var e1: float = PI * 0.5 * float(j + 1) / float(ne)
			var q: Array = [_sp(r, a0, e0), _sp(r, a1, e0), _sp(r, a1, e1), _sp(r, a0, e1)]
			for t in [[0, 1, 2], [0, 2, 3], [0, 2, 1], [0, 3, 2]]:
				for k in t:
					var p: Vector3 = q[int(k)]
					st.set_normal(p.normalized())
					st.add_vertex(p)
	return st.commit()


static func _sp(r: float, a: float, e: float) -> Vector3:
	return Vector3(cos(e) * cos(a) * r, sin(e) * r, cos(e) * sin(a) * r)


# Kırma çatı (mahya Z boyunca), çift yüzlü.
static func _kirma(w: float, d: float, h: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: float = w * 0.5
	var hd: float = d * 0.5
	var rz: float = maxf(0.0, hd - hw)
	var a: Vector3 = Vector3(-hw, 0, -hd)
	var b: Vector3 = Vector3(hw, 0, -hd)
	var c: Vector3 = Vector3(hw, 0, hd)
	var dd: Vector3 = Vector3(-hw, 0, hd)
	var r0: Vector3 = Vector3(0, h, -rz)
	var r1: Vector3 = Vector3(0, h, rz)
	var tris: Array = [[a, b, r0], [b, c, r1], [b, r1, r0], [c, dd, r1], [dd, a, r0], [dd, r0, r1]]
	for t0 in tris:
		var t: Array = t0
		var p0: Vector3 = t[0]
		var p1: Vector3 = t[1]
		var p2: Vector3 = t[2]
		var n: Vector3 = (p1 - p0).cross(p2 - p0)
		if n.length() < 0.0001:
			continue
		n = n.normalized()
		if n.y < 0.0:
			n = -n
		for p in [p0, p1, p2, p0, p2, p1]:
			st.set_normal(n)
			st.add_vertex(p)
	return st.commit()


# v408 Ayasofya payandası (L1-f): duvardan dışa ln m taşan, duvar dibinde h yüksekliğinde, dışa doğru iki eğimle alçalan
# kademeli kitle (Mimar Sinan'ın 1570'lerde eklediği payandalar gibi). sg: +1 sağ (+x), -1 sol duvar. bw: duvar boyunca eni.
static func _payanda(ln: float, h: float, bw: float, sg: float) -> ArrayMesh:
	var pr: Array = [Vector2(0.0, 0.0), Vector2(ln, 0.0), Vector2(ln, h * 0.3), Vector2(ln * 0.5, h * 0.72),
		Vector2(ln * 0.5, h * 0.8), Vector2(0.0, h)]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z: float = bw * 0.5
	for i in pr.size():
		var a: Vector2 = pr[i]
		var b: Vector2 = pr[(i + 1) % pr.size()]
		var e: Vector2 = b - a
		var n2: Vector2 = Vector2(e.y, -e.x).normalized()      # profil saat yönünün tersine: sağ normal dışa bakar
		var n: Vector3 = Vector3(n2.x * sg, n2.y, 0.0)
		var q: Array = [Vector3(a.x * sg, a.y, -z), Vector3(b.x * sg, b.y, -z), Vector3(b.x * sg, b.y, z), Vector3(a.x * sg, a.y, z)]
		for k in [0, 1, 2, 0, 2, 3, 0, 2, 1, 0, 3, 2]:
			st.set_normal(n)
			st.add_vertex(q[k])
	for zz in [-z, z]:
		var nz: Vector3 = Vector3(0.0, 0.0, signf(float(zz)))
		for i in range(1, pr.size() - 1):
			var t: Array = [pr[0], pr[i], pr[i + 1]]
			for k in [0, 1, 2, 0, 2, 1]:
				var p2: Vector2 = t[k]
				st.set_normal(nz)
				st.add_vertex(Vector3(p2.x * sg, p2.y, float(zz)))
	return st.commit()


# Yarım kubbe: dir (yerel XZ birim) yönünde dışa bakar; c taban merkezi.
static func _yarim(L, c: Vector3, r: float, dir: Vector3) -> void:
	var mi: MeshInstance3D = L._add(_ceyrek(r), c, LEAD)
	mi.rotation.y = atan2(dir.x, dir.z)


static func _body(L, s: Dictionary) -> void:
	var w: float = float(s["w"])
	var d: float = float(s["d"])
	var dD: float = float(s["D"])
	var H: float = float(s["H"])
	var sc: float = float(s["sc"])
	var z0: float = float(s["z0"])
	var K: float = float(s["kaide"])
	var col: Color = RENK.get(String(s["renk"]), RENK["tas"])
	var yarim: String = String(s["yarim"])
	var r: float = dD * 0.5
	var drum: float = maxf(1.5, dD * 0.1)
	var yb: float = K + H - r                       # ana kubbe taban (kasnak üstü)
	var big: bool = yarim == "iki" or yarim == "dort"
	var hw: float = maxf(7.0, (yb - K - drum) * 0.55) if big else maxf(6.0, yb - K - drum - dD * 0.06)
	if bool(s["cati"]):
		hw = clampf(w * 0.45, 8.0, 13.0)
	var hc: Vector3 = Vector3(0, 0, z0)
	# --- teras (yükseltilmiş kaide, altında dükkân kemerleri) + merdiven
	if K > 0.0:
		var kwd: Array = s["kwd"]
		var kw: float = float(kwd[0])
		var kd: float = float(kwd[1])
		var kc: Vector3 = Vector3(0, 0, z0 - sc * 0.5)
		_b(L, kc + Vector3(0, (K - 3.0) * 0.5, 0), Vector3(kw, K + 3.0, kd), col.darkened(0.08))
		_b(L, kc + Vector3(0, K - 0.2, 0), Vector3(kw + 0.4, 0.4, kd + 0.4), col.darkened(0.15))
		var nk: int = maxi(2, int(kw / 4.2))
		for i in nk:
			var x: float = -kw * 0.5 + kw * (float(i) + 0.5) / float(nk)
			for zs in [-1.0, 1.0]:
				_b(L, kc + Vector3(x, minf(1.7, K * 0.35), float(zs) * (kd * 0.5 + 0.03)), Vector3(2.4, minf(3.0, K * 0.6), 0.12), DARK)
		var kz: float = z0 - sc * 0.5 - kd * 0.5
		for i in 6:
			var sh: float = K * float(i + 1) / 6.0
			_b(L, Vector3(0, sh * 0.5, kz - 6.0 + float(i) + 0.5), Vector3(4.5, sh, 1.0), col.darkened(0.1))
	# --- harim gövdesi
	_b(L, hc + Vector3(0, K + (hw - 3.0) * 0.5, 0), Vector3(w, hw + 3.0, d), col)
	_b(L, hc + Vector3(0, K + hw + 0.25, 0), Vector3(w + 0.7, 0.5, d + 0.7), col.darkened(0.1))   # saçak silmesi
	var rows: Array = [2.4, 5.8]
	if hw > 13.0:
		rows.append(9.6)
	if hw > 18.0:
		rows.append(13.4)
	var nx: int = maxi(2, int(w / 3.8))
	var nz: int = maxi(2, int(d / 3.8))
	for ry in rows:
		var y: float = K + float(ry)
		if y > K + hw - 1.6:
			continue
		for i in nx:
			var x2: float = -w * 0.5 + w * (float(i) + 0.5) / float(nx)
			_pencere(L, hc + Vector3(x2, y, d * 0.5 + 0.03), 0.0, float(ry) < 3.0)
			if absf(x2) > 3.6 or float(ry) > 7.0:
				_pencere(L, hc + Vector3(x2, y, -d * 0.5 - 0.03), PI, float(ry) < 3.0)
		for i in nz:
			var z2: float = -d * 0.5 + d * (float(i) + 0.5) / float(nz)
			for xs in [-1.0, 1.0]:
				_pencere(L, hc + Vector3(float(xs) * (w * 0.5 + 0.03), y, z2), PI * 0.5 * float(xs), float(ry) < 3.0)
	# mihrap çıkıntısı (kıble duvarı) + taç kapı
	_b(L, hc + Vector3(0, K + hw * 0.35, d * 0.5 + 1.2), Vector3(minf(7.0, w * 0.25), hw * 0.7, 2.4), col.darkened(0.04))
	_b(L, hc + Vector3(0, K + minf(hw * 0.45, 6.0), -d * 0.5 - 0.3), Vector3(6.0, minf(hw * 0.9, 12.0), 0.8), col.darkened(0.06))
	if KAPI_PENCERE:
		_kapi(L, hc + Vector3(0, K + 2.2, -d * 0.5 - 0.72), 2.6, 4.4)
	else:
		_b(L, hc + Vector3(0, K + 2.2, -d * 0.5 - 0.72), Vector3(2.6, 4.4, 0.12), DARK)
	# --- örtü
	if bool(s["cati"]):
		L._add(_kirma(w + 1.0, d + 1.0, w * 0.28), hc + Vector3(0, K + hw, 0), Color(0.55, 0.3, 0.24))
	elif bool(s["eksen2"]):
		for zs in [-1.0, 1.0]:
			_kubbe(L, hc + Vector3(0, 0, float(zs) * d * 0.25), r, K + hw, drum, col, int(float(s["pencere"]) * 0.5), dD * 0.7)
	elif int(s["coklu"]) > 1:
		var nc: int = int(s["coklu"])
		var ns: int = maxi(1, int(s.get("sira", 1)))          # v449: Piyale Paşa iki sıra x üç kubbe
		for j in ns:
			var cz: float = 0.0 if ns == 1 else -d * 0.5 + d * (float(j) + 0.5) / float(ns)
			for i in nc:
				var cx: float = -w * 0.5 + w * (float(i) + 0.5) / float(nc)
				_kubbe(L, hc + Vector3(cx, 0, cz), r, K + hw, drum, col, 12, dD * 0.7)
	else:
		_ust(L, s, hc, K, hw, yb, drum, col)
	if bool(s["payanda"]):
		for xs in [-1.0, 1.0]:
			for i in 4:
				var zb: float = -d * 0.36 + d * 0.24 * float(i)
				if PAYANDA_EGIK:
					L._add(_payanda(6.0, K + H * 0.5, 7.0, float(xs)), hc + Vector3(float(xs) * w * 0.5, 0.0, zb), col.darkened(0.06))
				else:
					_b(L, hc + Vector3(float(xs) * (w * 0.5 + 3.0), (K + H * 0.5) * 0.5, zb), Vector3(6.0, K + H * 0.5, 7.0), col.darkened(0.06))
	# --- son cemaat revakı (avlusuz)
	var av: Array = s["avlu"]
	var ks: Array = s.get("kasir", [])
	if ks.size() == 3:
		_kasir(L, Vector3(0, K, z0 - d * 0.5 - sc * 0.5), float(ks[0]), sc, float(ks[2]), col)
	elif sc > 0.0 and av.is_empty():
		_revak_sira(L, Vector3(0, K, z0 - d * 0.5 - sc * 0.5), w, sc, minf(hw * 0.6, 8.0), true)
	# --- avlu
	if av.size() == 2:
		_avlu(L, Vector3(0, K, z0 - d * 0.5 - sc - float(av[1]) * 0.5), float(av[0]), float(av[1]), col)
	# --- hazire
	if bool(s["hazire"]):
		_hazire(L, Vector3(0, 0, z0 + d * 0.5 + 10.0), w * 0.8, 14.0, col)
	# --- minareler
	_minareler(L, s, col)


# v456 Hünkâr kasrı: harimin giriş önünde iki katlı "U" kütle; iki kanat öne çıkar, ortada merdivenli giriş
# (Ortaköy, Dolmabahçe, Üsküdar Selimiye). c: kasrın merkezi (yerel, zemin), kw en, kd derinlik, kh yükseklik.
static func _kasir(L, c: Vector3, kw: float, kd: float, kh: float, col: Color) -> void:
	var kn: float = clampf(kw * 0.28, 5.0, 10.0)            # kanat eni
	var od: float = kd * 0.62                                # orta kütle derinliği (harime yaslı)
	var oc: Vector3 = c + Vector3(0, 0, (kd - od) * 0.5)
	_b(L, oc + Vector3(0, kh * 0.5, 0), Vector3(kw - kn * 2.0, kh, od), col)
	for sx in [-1.0, 1.0]:
		var kc: Vector3 = c + Vector3(float(sx) * (kw * 0.5 - kn * 0.5), 0, 0)
		_b(L, kc + Vector3(0, kh * 0.5, 0), Vector3(kn, kh, kd), col)
		_b(L, kc + Vector3(0, kh + 0.2, 0), Vector3(kn + 0.5, 0.4, kd + 0.5), col.darkened(0.12))
		L._add(_kirma(kn + 0.4, kd + 0.4, kn * 0.22), kc + Vector3(0, kh + 0.4, 0), LEAD)
		for ry in [kh * 0.3, kh * 0.72]:
			for j in 2:
				var zz: float = -kd * 0.25 + kd * 0.5 * float(j)
				_pencere(L, kc + Vector3(float(sx) * (kn * 0.5 + 0.03), float(ry), zz), PI * 0.5 * float(sx), float(ry) < kh * 0.5)
			_pencere(L, kc + Vector3(0, float(ry), -kd * 0.5 - 0.03), PI, float(ry) < kh * 0.5)
	_b(L, oc + Vector3(0, kh + 0.2, 0), Vector3(kw - kn * 2.0 + 0.5, 0.4, od + 0.5), col.darkened(0.12))
	L._add(_kirma(kw - kn * 2.0, od, od * 0.2), oc + Vector3(0, kh + 0.4, 0), LEAD)
	# orta cephe: üç açıklıklı giriş + üst kat pencereleri + iki yandan merdiven
	var fz: float = oc.z - od * 0.5
	var ow: float = kw - kn * 2.0
	for i in 3:
		var x: float = -ow * 0.3 + ow * 0.3 * float(i)
		if KAPI_PENCERE and i == 1:
			_kapi(L, Vector3(x, c.y + 2.2, fz - 0.05), 2.4, 4.0)
		else:
			_pencere(L, Vector3(x, c.y + kh * 0.3, fz - 0.03), PI, true)
		_pencere(L, Vector3(x, c.y + kh * 0.72, fz - 0.03), PI, false)
	for i in 4:
		var sh: float = 0.3 * float(i + 1)
		_b(L, Vector3(0, c.y + sh * 0.5, fz - 0.6 - float(3 - i) * 0.45), Vector3(minf(ow * 0.6, 8.0), sh, 0.45), MARBLE.darkened(0.1))


# Tek kubbe (kasnak + pencere + kurşun kubbe + alem) — çok kubbeli/eksenli camiler için.
static func _kubbe(L, c: Vector3, r: float, y0: float, drum: float, col: Color, nwin: int, kaide_w: float) -> void:
	_b(L, c + Vector3(0, y0 + 0.6, 0), Vector3(kaide_w * 2.0 * 0.75, 1.2, kaide_w * 2.0 * 0.75), col.darkened(0.04))
	L._add(L._cyl(r * 1.04, r * 1.06, drum, 16), c + Vector3(0, y0 + 1.2 + drum * 0.5, 0), col)
	_pencere_halka(L, c + Vector3(0, y0 + 1.2 + drum * 0.5, 0), r * 1.06, drum, maxi(8, nwin))
	L._add(L._dome(r), c + Vector3(0, y0 + 1.2 + drum, 0), LEAD)
	LD._alem(L, c + Vector3(0, y0 + 1.2 + drum + r, 0), maxf(0.8, r / 8.0))


static func _pencere_halka(L, c: Vector3, rr: float, drum: float, n: int) -> void:
	var ww: float = TAU * rr / float(n) * 0.45
	for i in n:
		var a: float = (float(i) + 0.5) / float(n) * TAU
		var wm: MeshInstance3D = _b(L, c + Vector3(sin(a) * rr, 0, cos(a) * rr), Vector3(ww, drum * 0.62, 0.14), CAM if KAPI_PENCERE else DARK)
		wm.rotation.y = a


# Ana örtü: kubbe kaidesi, yarım kubbeler, eksedralar, köşe kubbeleri, ağırlık kuleleri, kasnak, ana kubbe.
static func _ust(L, s: Dictionary, hc: Vector3, K: float, hw: float, yb: float, drum: float, col: Color) -> void:
	var w: float = float(s["w"])
	var d: float = float(s["d"])
	var dD: float = float(s["D"])
	var r: float = dD * 0.5
	var yarim: String = String(s["yarim"])
	var top: float = K + hw
	var yk: float = yb - drum                       # kasnak tabanı
	var hdr: float = r                              # yarım kubbe yarıçapı = ana kubbe yarıçapı
	var yh: float = maxf(top, yk - hdr * 0.92)     # yarım kubbe tabanı (tepesi ~kasnak tabanına)
	# kubbe kaidesi (kare kitle)
	if yk - top > 0.4:
		_b(L, hc + Vector3(0, (top + yk) * 0.5, 0), Vector3(dD * 1.06, yk - top, dD * 1.06), col.darkened(0.03))
	var dirs: Array = []
	if yarim == "iki":
		dirs = [Vector3(0, 0, 1), Vector3(0, 0, -1)]
	elif yarim == "dort":
		dirs = [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]
	for dv0 in dirs:
		var dv: Vector3 = dv0
		var cc: Vector3 = hc + dv * (r * 0.98)
		if yh - top > 0.3:
			var side: Vector3 = Vector3(absf(dv.z), 0, absf(dv.x))
			_b(L, cc + dv * (hdr * 0.5) + Vector3(0, (top + yh) * 0.5, 0), side * (dD * 1.0) + dv.abs() * hdr + Vector3(0, yh - top, 0), col.darkened(0.03))
		_yarim(L, cc + Vector3(0, yh, 0), hdr, dv)
		# eksedra kubbecikleri (yarım kubbenin iki omzunda)
		if yarim == "dort" or dD > 20.0:
			var sd: Vector3 = Vector3(dv.z, 0, -dv.x)
			for sg in [-1.0, 1.0]:
				var ec: Vector3 = cc + dv * (hdr * 0.55) + sd * (hdr * 0.62 * float(sg))
				var edir: Vector3 = (dv + sd * float(sg) * 0.8).normalized()
				_yarim(L, ec + Vector3(0, top, 0), hdr * 0.34, edir)
	if yarim == "iki":
		# yanlarda kubbecik sırası (Süleymaniye: doğu-batı galerileri)
		for xs in [-1.0, 1.0]:
			var nk: int = maxi(3, int(d / (dD * 0.34)))
			for i in nk:
				var z: float = -d * 0.42 + d * 0.84 * (float(i) + 0.5) / float(nk)
				L._add(L._dome(dD * 0.13), hc + Vector3(float(xs) * (r + (w * 0.5 - r) * 0.55), top, z), LEAD)
	elif yarim == "dort":
		for c2 in [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1)]:
			var cp: Vector3 = hc + (c2 as Vector3) * (minf(w, d) * 0.5 - dD * 0.22)
			L._add(L._cyl(dD * 0.17, dD * 0.18, 1.2, 12), cp + Vector3(0, top + 0.6, 0), col)
			L._add(L._dome(dD * 0.17), cp + Vector3(0, top + 1.2, 0), LEAD)
	elif yarim == "kose":
		for c3 in [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1)]:
			var dv2: Vector3 = (c3 as Vector3).normalized()
			_yarim(L, hc + dv2 * (r * 0.72) + Vector3(0, top, 0), r * 0.42, dv2)
	# ağırlık kuleleri (kubbe karesinin köşeleri)
	if dD >= 12.0:
		for c4 in [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1)]:
			var tp: Vector3 = hc + (c4 as Vector3) * (r + 0.6)
			var th: float = yb + dD * 0.05 - top
			L._add(L._cyl(dD * 0.05, dD * 0.06, th, 8), tp + Vector3(0, top + th * 0.5, 0), col.darkened(0.04))
			L._add(L._dome(dD * 0.055), tp + Vector3(0, top + th, 0), LEAD)
	# kasnak + pencereler + ana kubbe + alem
	L._add(L._cyl(r * 1.04, r * 1.07, drum, 24), hc + Vector3(0, yk + drum * 0.5, 0), col)
	_pencere_halka(L, hc + Vector3(0, yk + drum * 0.5, 0), r * 1.07, drum, int(s["pencere"]))
	L._add(L._dome(r), hc + Vector3(0, yb, 0), LEAD)
	LD._alem(L, hc + Vector3(0, yb + r, 0), maxf(1.0, dD / 14.0))


# Revak sırası: x boyunca uzunluk ln, derinlik dp; ön kenarda sütunlar, çatı plakası, bölme başına kubbecik.
static func _revak_sira(L, c: Vector3, ln: float, dp: float, h: float, son_cemaat: bool) -> void:
	var nb: int = maxi(3, int(ln / maxf(dp, 4.5)))
	if son_cemaat and nb % 2 == 0:
		nb += 1
	var bw: float = ln / float(nb)
	_b(L, c + Vector3(0, h + 0.3, 0), Vector3(ln, 0.6, dp), MARBLE.darkened(0.12))
	_b(L, c + Vector3(0, 0.15, 0), Vector3(ln, 0.3, dp), MARBLE.darkened(0.2))
	for i in nb + 1:
		var x: float = -ln * 0.5 + bw * float(i)
		L._add(L._cyl(0.3, 0.34, h, 8), c + Vector3(x, h * 0.5, -dp * 0.5 + 0.5), MARBLE)
	for i in nb:
		var x2: float = -ln * 0.5 + bw * (float(i) + 0.5)
		L._add(L._dome(minf(bw, dp) * 0.4), c + Vector3(x2, h + 0.6, 0), LEAD)


# Döndürülmüş revak sırası (sütunlar yerel -Z kenarında; yaw ile avlunun ortasına çevrilir).
static func _revak_don(L, c: Vector3, yaw: float, ln: float, dp: float, h: float) -> void:
	var before: int = L.get_child_count()
	_revak_sira(L, Vector3.ZERO, ln, dp, h, false)
	var rv: Node3D = Node3D.new()
	rv.position = c
	rv.rotation.y = yaw
	var kids: Array = []
	for i in range(before, L.get_child_count()):
		kids.append(L.get_child(i))
	L.add_child(rv)
	for ch in kids:
		L.remove_child(ch)
		rv.add_child(ch)


# Revaklı avlu: c merkez (yerel), aw en, ad derinlik. Harim tarafı (+Z) son cemaat revakı (daha yüksek).
static func _avlu(L, c: Vector3, aw: float, ad: float, col: Color) -> void:
	var ha: float = clampf(3.5 + aw * 0.04, 5.0, 7.0)
	var t: float = 1.2
	AZ.kur(L, c, aw, ad, t, col)                      # v411 taş döşemeli avlu terası (avlu_zemin3d.gd ENABLED)
	var gap: float = 5.0
	var seg: float = (aw - gap) * 0.5
	for sg in [-1.0, 1.0]:                          # ön duvar, ortada taç kapı aralığı
		_b(L, c + Vector3(float(sg) * (gap * 0.5 + seg * 0.5), ha * 0.5 - 1.0, -ad * 0.5), Vector3(seg, ha + 2.0, t), col)   # 2 m toprağa gömülü (eğimli zemin)
	var sseg: float = (ad - 4.0) * 0.5
	for xs in [-1.0, 1.0]:                          # yan duvarlar, ortada yan kapı
		for sg2 in [-1.0, 1.0]:
			_b(L, c + Vector3(float(xs) * aw * 0.5, ha * 0.5 - 1.0, float(sg2) * (2.0 + sseg * 0.5)), Vector3(t, ha + 2.0, sseg), col)
		_b(L, c + Vector3(float(xs) * aw * 0.5, ha + 0.8, 0), Vector3(t + 0.4, 1.6, 5.0), col.darkened(0.06))
	# taç kapı: iki ayak + üst kitle + kubbecik
	for sg3 in [-1.0, 1.0]:
		_b(L, c + Vector3(float(sg3) * 3.6, (ha + 3.0) * 0.5, -ad * 0.5), Vector3(2.2, ha + 3.0, 2.4), col.darkened(0.05))
	_b(L, c + Vector3(0, ha + 2.0, -ad * 0.5), Vector3(9.4, 2.0, 2.4), col.darkened(0.05))
	L._add(L._dome(2.4), c + Vector3(0, ha + 3.0, -ad * 0.5), LEAD)
	# revaklar (iç kenarda)
	var pd: float = clampf(ad * 0.14, 4.5, 7.0)
	_revak_don(L, c + Vector3(0, 0, -ad * 0.5 + t * 0.5 + pd * 0.5), PI, aw - 2.0 * t, pd, ha - 0.6)   # açık yüzü avluya
	_revak_sira(L, c + Vector3(0, 0, ad * 0.5 - pd * 0.5), aw - 2.0 * t, pd + 1.0, ha + 1.6, true)
	for xs2 in [-1.0, 1.0]:
		_revak_don(L, c + Vector3(float(xs2) * (aw * 0.5 - t * 0.5 - pd * 0.5), 0, 0), PI * 0.5 * float(xs2), ad - 2.0 * pd - 1.0, pd, ha - 0.6)
	# şadırvan: mermer hazne, sütunlar, geniş saçaklı kurşun çatı + kubbecik
	var k: float = clampf(aw / 45.0, 0.7, 1.3)
	L._add(L._cyl(2.4 * k, 2.6 * k, 1.0, 8), c + Vector3(0, 0.5, 0), MARBLE)
	for i in 8:
		var a: float = float(i) / 8.0 * TAU
		L._add(L._cyl(0.16, 0.16, 3.0 * k, 6), c + Vector3(sin(a) * 3.0 * k, 1.5 * k, cos(a) * 3.0 * k), MARBLE)
	L._add(L._cyl(1.2 * k, 4.4 * k, 1.4 * k, 8), c + Vector3(0, 3.0 * k + 0.7 * k, 0), LEAD)
	L._add(L._dome(1.3 * k), c + Vector3(0, 4.4 * k, 0), LEAD)
	LD._alem(L, c + Vector3(0, 5.7 * k, 0), 0.5)


# Hazire: alçak duvar, sıra sıra mezar taşı (bazısı sarıklı), servi ağaçları.
static func _hazire(L, c: Vector3, hw: float, hd: float, col: Color) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1557
	for sg in [-1.0, 1.0]:
		_b(L, c + Vector3(float(sg) * hw * 0.5, 0.6, 0), Vector3(0.5, 1.2, hd), col.darkened(0.1))
	_b(L, c + Vector3(0, 0.6, hd * 0.5), Vector3(hw, 1.2, 0.5), col.darkened(0.1))
	var x: float = -hw * 0.5 + 1.5
	while x < hw * 0.5 - 1.0:
		var z: float = -hd * 0.5 + 1.5
		while z < hd * 0.5 - 1.0:
			if rng.randf() < 0.55:
				var th: float = rng.randf_range(0.8, 1.5)
				var p: Vector3 = c + Vector3(x + rng.randf_range(-0.3, 0.3), th * 0.5, z)
				var ms: MeshInstance3D = _b(L, p, Vector3(0.42, th, 0.14), MARBLE.darkened(rng.randf_range(0.0, 0.25)))
				ms.rotation.z = rng.randf_range(-0.08, 0.08)
				if rng.randf() < 0.35:
					var sp: SphereMesh = SphereMesh.new()
					sp.radius = 0.26
					sp.height = 0.4
					sp.radial_segments = 8
					sp.rings = 4
					L._add(sp, p + Vector3(0, th * 0.5 + 0.15, 0), MARBLE)
			z += 1.6
		x += 1.4
	for i in 5:
		var tp: Vector3 = c + Vector3(-hw * 0.4 + hw * 0.2 * float(i), 0, rng.randf_range(-hd * 0.3, hd * 0.3))
		L._add(L._cyl(0.18, 0.22, 2.0, 6), tp + Vector3(0, 1.0, 0), Color(0.3, 0.22, 0.15))
		L._add(L._cyl(0.0, 1.1, 9.0, 8), tp + Vector3(0, 6.0, 0), SERVI)


static func _minareler(L, s: Dictionary, col: Color) -> void:
	var w: float = float(s["w"])
	var d: float = float(s["d"])
	var sc: float = float(s["sc"])
	var z0: float = float(s["z0"])
	var K: float = float(s["kaide"])
	var av: Array = s["avlu"]
	var aw: float = float(av[0]) if av.size() == 2 else w
	var ad: float = float(av[1]) if av.size() == 2 else 0.0
	for m0 in s["minare"]:
		var m: Array = m0
		var yer: String = String(m[0])
		var h: float = float(m[1])
		var ser: int = int(m[2])
		var mr: float = clampf(h * 0.024, 1.0, 2.1)
		var pts: Array = []
		match yer:
			"kose":
				pts = [Vector2(w * 0.5, z0 + d * 0.5), Vector2(-w * 0.5, z0 + d * 0.5), Vector2(w * 0.5, z0 - d * 0.5), Vector2(-w * 0.5, z0 - d * 0.5)]
			"kible2":
				pts = [Vector2(w * 0.5 + mr, z0 + d * 0.5 + mr), Vector2(-w * 0.5 - mr, z0 + d * 0.5 + mr)]   # v454 Marmara İlahiyat: iki minare kıble duvarı köşelerinin dışında
			"kose4":
				pts = [Vector2(w * 0.5 + 4.0, z0 + d * 0.5 + 3.0), Vector2(-w * 0.5 - 4.0, z0 + d * 0.5 + 3.0), Vector2(w * 0.5 + 4.0, z0 - d * 0.5 - sc), Vector2(-w * 0.5 - 4.0, z0 - d * 0.5 - sc)]
			"birlesim":
				pts = [Vector2(aw * 0.5, z0 - d * 0.5 - sc), Vector2(-aw * 0.5, z0 - d * 0.5 - sc)]
			"avlu_uc":
				pts = [Vector2(aw * 0.5, z0 - d * 0.5 - sc - ad), Vector2(-aw * 0.5, z0 - d * 0.5 - sc - ad)]
			"giris_orta":
				pts = [Vector2(0.0, z0 - d * 0.5 - mr * 1.2)]      # v449 Piyale Paşa: minare giriş duvarının ortasında
			"kasir":
				# v456: 19. yy selâtin camileri (Ortaköy, Dolmabahçe, Selimiye) — minareler hünkâr kasrının iki ucunda
				var ks2: Array = s.get("kasir", [])
				var kx2: float = float(ks2[0]) * 0.5 - mr * 1.4 if ks2.size() == 3 else w * 0.5
				pts = [Vector2(kx2, z0 - d * 0.5 - sc * 0.5), Vector2(-kx2, z0 - d * 0.5 - sc * 0.5)]
			"on2":
				pts = [Vector2(w * 0.5 + mr * 1.2, z0 - d * 0.5 + 2.0), Vector2(-w * 0.5 - mr * 1.2, z0 - d * 0.5 + 2.0)]
			"tabhane":
				# v447 Beyazıt: harimin avlu tarafındaki iki yanında tabhane kanatları; minareler kanatların dış ucunda
				# (iki minare arası 79 m). m[3] = minareler arası (m); kanat 16 m derin, 11 m yüksek, ikişer küçük kubbe.
				var ara: float = float(m[3]) if m.size() > 3 else w + 30.0
				var tw: float = maxf(6.0, ara * 0.5 - w * 0.5)
				var zk: float = z0 - d * 0.5 + 8.0
				for sx in [-1.0, 1.0]:
					var kx: float = float(sx) * (w * 0.5 + tw * 0.5)
					_b(L, Vector3(kx, K + 5.5, zk), Vector3(tw, 11.0, 16.0), col.darkened(0.03))
					for j in 2:
						var dz: float = zk + (float(j) - 0.5) * 8.0
						L._add(L._cyl(3.2, 3.3, 1.2, 12), Vector3(kx, K + 11.6, dz), col)
						L._add(L._dome(3.1), Vector3(kx, K + 12.2, dz), LEAD)
				pts = [Vector2(ara * 0.5, z0 - d * 0.5 + mr), Vector2(-ara * 0.5, z0 - d * 0.5 + mr)]
			"kare":
				var kp: Vector3 = Vector3(-w * 0.5 - 2.6, K, z0 - d * 0.5 + 2.6)
				_b(L, kp + Vector3(0, h * 0.5, 0), Vector3(5.0, h, 5.0), col.darkened(0.05))
				for yy in [h * 0.55, h * 0.8]:
					for a4 in 4:
						var aa: float = float(a4) * PI * 0.5
						var wm: MeshInstance3D = _b(L, kp + Vector3(sin(aa) * 2.52, float(yy), cos(aa) * 2.52), Vector3(1.0, 2.4, 0.12), CAM if KAPI_PENCERE else DARK)
						wm.rotation.y = aa
				L._add(_kirma(5.4, 5.4, 4.5), kp + Vector3(0, h, 0), Color(0.55, 0.3, 0.24))
				continue
			_:
				pts = [Vector2(-w * 0.5 - mr * 1.2, z0 - d * 0.5 + mr * 1.4)]
		for q0 in pts:
			var q: Vector2 = q0
			LD.minaret(L, Vector3(q.x, K, q.y), h, mr, col, maxi(1, ser))
			CK.minare(L, Vector3(q.x, K, q.y), h, mr, maxi(1, ser))
