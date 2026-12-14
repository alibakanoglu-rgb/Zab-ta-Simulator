extends Node3D
# Simge yapılar: mekân adına göre basit ama tanınır 3D biçimler (cami, kule, minare, saray, gar, kale, değirmen, anıt).
# Ölçüler metre; konum mekânın harita noktası (8 px = 1 m).

const STONE: Color = Color(0.86, 0.82, 0.74)
const LEAD: Color = Color(0.52, 0.58, 0.63)      # kurşun kubbe rengi
const LD = preload("res://world3d/landmark_detail3d.gd")   # v47 H9 ayrıntılı simge yapılar (LD.ENABLED)
const TR = preload("res://world3d/terrain3d.gd")      # v56 H6b tepeler
const HI = preload("res://world3d/halic_iskele3d.gd")  # v78 U3j Haliç iskeleleri
const GK = preload("res://world3d/gokdelen3d.gd")      # v113 H11 Şişli gökdelenleri (GK.ENABLED)
const CC = preload("res://world3d/cami_cevre3d.gd")     # v404 L1-c cami çevresi çınar/bank/güvercin (CC.ENABLED)
const YC = preload("res://world3d/yapi_carpisma.gd")   # v166 P1 simge yapı çarpışması (YC.ENABLED)
const CP = preload("res://world3d/cami_plan.gd")      # v369 L1 cami planı/ölçüleri
const C3 = preload("res://world3d/cami3d.gd")         # v369 L1 gerçek ölçülü cami çizimi
const CM = preload("res://world3d/cami_malzeme.gd")   # v370 cami taş/kurşun malzemesi + gece ışığı
const TK = preload("res://world3d/topkapi3d.gd")      # v423 Topkapı Sarayı
const HP = preload("res://world3d/hipodrom3d.gd")     # v424 Hipodrom anıtları
const MERGE_HUCRE: float = 256.0                      # v463 GPU: birleştirme hücresi (m); 0 → eski tek parça (bütün harita)
var hands: Array = []                              # v47: saat kulesi akrep/yelkovan [[akrep, yelkovan], ...]
var _clock_min: int = -1


func rebuild() -> void:
	for c in get_children():
		c.queue_free()
	hands = []
	_clock_min = -1
	var gk_caps: Array = []
	var yc_caps: Array = []
	CC.caps = []
	for v in Game.venues:
		var n: String = String(v["n"])
		var tier: int = int(v["t"])
		var pv: Vector2 = Game.venue_pos(v)
		var p: Vector3 = Vector3(pv.x / 8.0, 0.0, pv.y / 8.0)
		p.y = TR.at(p.x, p.z)                                   # v56: tepe üstündeki terasına otur
		var n0: int = get_child_count()
		_build_one(v, n, tier, p, gk_caps)
		if YC.ENABLED and get_child_count() > n0 and not GK.handles(n) and not YC.skip(n):
			YC.collect(self, n0, p.y, pv, yc_caps)
	Game.set_solids("cami_cevre", CC.caps)        # v404
	Game.set_solids("simge", yc_caps)             # v166: boş liste = kaldır
	Game.set_solids("gokdelen", gk_caps)          # v113: boş liste = kaldır (başka bölgede)
	if LD.ENABLED:
		_merge()


# v166: tek mekânın simge yapısı (eski rebuild döngüsünün gövdesi; davranış aynı).
func _build_one(v: Dictionary, n: String, tier: int, p: Vector3, gk_caps: Array) -> void:
	if GK.handles(n):
		GK.build(self, p, n, gk_caps)
	elif CP.ENABLED and CP.is_cami(n):
		C3.build(self, v)                                       # v369 L1 gerçek ölçülü cami (cami_plan.gd ENABLED)
		CC.build(self, v)                                       # v404 çevre çınar/bank, avlu güvercini
	elif LD.ENABLED and (n.contains("Camii") or n.begins_with("Ayasofya")):
		LD.mosque(self, p, 1.0 if tier == 1 else 0.55, Color(0.82, 0.6, 0.5) if n.begins_with("Ayasofya") else STONE, tier, n)
	elif LD.ENABLED and n == "Kız Kulesi":
		LD.maiden_tower(self, p)
	elif LD.ENABLED and n.contains("Galata Kulesi"):
		LD.galata(self, p)
	elif LD.ENABLED and n.contains("Saat Kulesi"):
		LD.clock_tower(self, p, 30.0)
	elif HP.handles(n):
		HP.build(self)                                          # v424 Hipodrom anıtları (hipodrom3d.gd ENABLED)
	elif TK.handles(n):
		TK.build(self, p)                                       # v423 Topkapı Sarayı avluları (topkapi3d.gd ENABLED)
	elif LD.ENABLED and n.contains("Sarayı"):
		LD.palace(self, p)
	elif LD.ENABLED and n.contains("İskelesi"):
		if HI.is_halic(n):
			HI.build(self, p, n, v)                             # v78 U3j küçük Haliç iskelesi (HI.ENABLED)
		else:
			LD.ferry_pier(self, p, n)
	elif n.contains("Camii") or n.begins_with("Ayasofya"):
		var k: float = 1.0 if tier == 1 else 0.55
		var col: Color = Color(0.82, 0.6, 0.5) if n.begins_with("Ayasofya") else STONE
		_mosque(p, k, col, 2 if tier == 2 else 4)
	elif n.contains("Yivli Minare"):
		_minaret(p, 38.0, 1.6, Color(0.66, 0.36, 0.26))
	elif n.contains("Galata Kulesi"):
		_round_tower(p, 5.2, 46.0, Color(0.78, 0.72, 0.62), 12.0)
	elif n.contains("Hıdırlık"):
		_round_tower(p, 5.0, 14.0, Color(0.72, 0.64, 0.52), 0.0)
	elif n.contains("Saat Kulesi"):
		_clock_tower(p, 30.0)
	elif n.contains("Sarayı"):
		_palace(p)
	elif n.ends_with("Garı"):
		_station(p)
	elif n.contains("Kalesi"):
		_castle(p)
	elif n.contains("Yel Değirmen"):
		for i in 3:
			_windmill(p + Vector3(float(i) * 9.0 - 9.0, 0.0, float(i % 2) * 6.0))
	elif n.contains("Cumhuriyet Anıtı") or n.contains("Hadrian"):
		_monument(p, n.contains("Hadrian"))


# v47: yüzlerce küçük parça (minare şerefesi, revak kubbeciği...) renk başına tek mesh'e birleştirilir → az çizim çağrısı.
# Saat kolları ("keep" etiketi) dönebilsin diye ayrı kalır.
func _merge() -> void:
	var inv: Transform3D = global_transform.affine_inverse()
	var groups: Dictionary = {}                    # Color → SurfaceTool
	var done: Array = []
	var stack: Array = get_children()
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd.is_queued_for_deletion() or nd.has_meta("keep"):
			continue
		for ch in nd.get_children():
			stack.append(ch)
		var mi: MeshInstance3D = nd as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var m: StandardMaterial3D = mi.material_override as StandardMaterial3D
		if m == null:
			continue
		var col: Color = m.albedo_color
		# v463: renk + 256 m hücre başına ayrı mesh. Eskiden bütün haritanın simge yapıları renk başına TEK mesh'ti
		#  (taş rengi 4 milyon üçgen): biri görünse hepsi çiziliyor, gölge kademelerinde tekrar tekrar işleniyordu.
		var gp: Vector3 = mi.global_position
		var hk: Vector2i = Vector2i(int(floor(gp.x / MERGE_HUCRE)), int(floor(gp.z / MERGE_HUCRE))) if MERGE_HUCRE > 0.0 else Vector2i.ZERO
		var key: String = "%s|%d|%d" % [col.to_html(), hk.x, hk.y]
		if not groups.has(key):
			var st0: SurfaceTool = SurfaceTool.new()
			st0.begin(Mesh.PRIMITIVE_TRIANGLES)
			groups[key] = [st0, col]
		var st: SurfaceTool = (groups[key] as Array)[0]
		st.append_from(mi.mesh, 0, inv * mi.global_transform)
		done.append(mi)
	for mi2 in done:
		(mi2 as Node).queue_free()
	var dmat: Dictionary = {}
	for key2 in groups:
		var gr: Array = groups[key2]
		var c2: Color = gr[1]
		var out: MeshInstance3D = MeshInstance3D.new()
		out.mesh = (gr[0] as SurfaceTool).commit()
		var sm: Material = CM.mat_for(c2) if CM.ENABLED else null   # v370 taş/kurşun shader (cami_malzeme.gd ENABLED)
		if sm == null:
			if not dmat.has(c2):
				dmat[c2] = _mat(c2)                  # v463: hücreler aynı rengi paylaşsın
			sm = dmat[c2]
		out.material_override = sm
		add_child(out)


func _mat(c: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	return m


func _add(mesh: Mesh, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = _mat(c)
	add_child(mi)
	return mi


func _box(s: Vector3) -> BoxMesh:
	var b: BoxMesh = BoxMesh.new()
	b.size = s
	return b


func _cyl(r_top: float, r_bot: float, h: float, seg: int = 16) -> CylinderMesh:
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bot
	c.height = h
	c.radial_segments = seg
	return c


func _dome(r: float) -> SphereMesh:
	var s: SphereMesh = SphereMesh.new()
	s.radius = r
	# v392: Godot 4'te yarım kürede "height" yarım kürenin kendi boyu (tam kürenin değil). Eski r * 2 kubbeleri
	# iki kat yüksek, yumurta gibi yapıyordu (kullanıcı videosu 10.12). Gerçek Osmanlı kubbesi yarım küre: boy = r.
	s.height = r
	s.is_hemisphere = true
	return s


# Osmanlı camisi: kare gövde, kasnak, merkezi kubbe, yarım kubbeler, köşelerde ince minareler.
func _mosque(p: Vector3, k: float, col: Color, minarets: int) -> void:
	var w: float = 20.0 * k
	_add(_box(Vector3(w, 11.0 * k, w)), p + Vector3(0, 5.5 * k, 0), col)
	_add(_cyl(w * 0.36, w * 0.38, 3.0 * k, 24), p + Vector3(0, 12.5 * k, 0), col)
	_add(_dome(w * 0.36), p + Vector3(0, 14.0 * k, 0), LEAD)
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var dv: Vector3 = d
		_add(_dome(w * 0.2), p + dv * w * 0.32 + Vector3(0, 11.0 * k, 0), LEAD)
	var corners: Array = [Vector3(1, 0, 1), Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(-1, 0, 1)]
	for i in minarets:
		var cv: Vector3 = corners[i]
		_minaret(p + cv * (w * 0.62), 34.0 * k + 6.0, 0.9 * maxf(k, 0.7), col)


func _minaret(p: Vector3, h: float, r: float, col: Color) -> void:
	_add(_cyl(r, r * 1.1, h, 12), p + Vector3(0, h / 2.0, 0), col)
	_add(_cyl(r * 1.5, r * 1.5, 0.6, 12), p + Vector3(0, h * 0.78, 0), col * 0.9)     # şerefe
	_add(_cyl(0.0, r * 1.05, h * 0.18, 12), p + Vector3(0, h + h * 0.09, 0), LEAD)    # külah


func _round_tower(p: Vector3, r: float, h: float, col: Color, cone: float) -> void:
	_add(_cyl(r, r * 1.08, h, 24), p + Vector3(0, h / 2.0, 0), col)
	_add(_cyl(r * 1.12, r * 1.12, 1.2, 24), p + Vector3(0, h * 0.86, 0), col * 0.8)  # seyir terası
	if cone > 0.0:
		_add(_cyl(0.0, r * 1.05, cone, 24), p + Vector3(0, h + cone / 2.0, 0), LEAD)


func _clock_tower(p: Vector3, h: float) -> void:
	_add(_box(Vector3(4.0, h, 4.0)), p + Vector3(0, h / 2.0, 0), STONE)
	for d in [Vector3(0, 0, 2.02), Vector3(0, 0, -2.02), Vector3(2.02, 0, 0), Vector3(-2.02, 0, 0)]:
		var dv: Vector3 = d
		_add(_box(Vector3(2.4 if absf(dv.z) > 0.0 else 0.05, 2.4, 0.05 if absf(dv.z) > 0.0 else 2.4)), p + dv + Vector3(0, h - 3.0, 0), Color(0.95, 0.95, 0.9))
	_add(_cyl(0.0, 3.0, 4.0, 4), p + Vector3(0, h + 2.0, 0), LEAD)


func _palace(p: Vector3) -> void:
	_add(_box(Vector3(60.0, 12.0, 18.0)), p + Vector3(0, 6.0, 0), Color(0.93, 0.92, 0.88))
	_add(_box(Vector3(18.0, 16.0, 20.0)), p + Vector3(0, 8.0, 0), Color(0.95, 0.94, 0.9))
	_add(_dome(6.0), p + Vector3(0, 16.0, 0), LEAD)


func _station(p: Vector3) -> void:
	_add(_box(Vector3(46.0, 11.0, 14.0)), p + Vector3(0, 5.5, 0), Color(0.82, 0.68, 0.55))
	_add(_box(Vector3(6.0, 20.0, 6.0)), p + Vector3(-18.0, 10.0, 0), Color(0.78, 0.62, 0.5))
	_add(_cyl(0.0, 4.0, 5.0, 4), p + Vector3(-18.0, 22.5, 0), LEAD)


func _castle(p: Vector3) -> void:
	_add(_box(Vector3(40.0, 10.0, 30.0)), p + Vector3(0, 5.0, 0), Color(0.72, 0.66, 0.56))
	for d in [Vector3(-18, 0, -13), Vector3(18, 0, 13)]:
		var dv: Vector3 = d
		_add(_box(Vector3(9.0, 22.0, 9.0)), p + dv + Vector3(0, 11.0, 0), Color(0.68, 0.62, 0.52))


func _windmill(p: Vector3) -> void:
	_add(_cyl(2.0, 2.6, 9.0, 16), p + Vector3(0, 4.5, 0), Color(0.96, 0.95, 0.9))
	_add(_cyl(0.0, 2.3, 2.5, 16), p + Vector3(0, 10.2, 0), Color(0.55, 0.42, 0.3))
	var blades: Node3D = Node3D.new()
	blades.position = p + Vector3(0, 8.0, 2.8)
	add_child(blades)
	for i in 4:
		var b: MeshInstance3D = MeshInstance3D.new()
		b.mesh = _box(Vector3(0.6, 6.0, 0.1))
		b.material_override = _mat(Color(0.85, 0.8, 0.7))
		b.position = Vector3(0, 3.0, 0).rotated(Vector3.FORWARD, float(i) * PI / 2.0)
		b.rotation.z = float(i) * PI / 2.0
		blades.add_child(b)


func _monument(p: Vector3, gate: bool) -> void:
	if gate:
		for x in [-5.0, 5.0]:
			_add(_box(Vector3(3.0, 9.0, 3.0)), p + Vector3(x, 4.5, 0), Color(0.8, 0.74, 0.62))
		_add(_box(Vector3(13.0, 2.5, 3.2)), p + Vector3(0, 10.2, 0), Color(0.8, 0.74, 0.62))
	else:
		_add(_box(Vector3(6.0, 2.0, 6.0)), p + Vector3(0, 1.0, 0), STONE)
		_add(_box(Vector3(3.0, 10.0, 3.0)), p + Vector3(0, 7.0, 0), Color(0.78, 0.75, 0.68))


# v47: saat kulesi kolları oyun saatini gösterir (dakikada bir güncellenir).
func _process(_d: float) -> void:
	CM.tick()
	if hands.is_empty():
		return
	var mins: int = int(Game.hour() * 60.0)
	if mins == _clock_min:
		return
	_clock_min = mins
	var hr: float = fmod(float(mins) / 60.0, 12.0)
	var mn: float = float(mins % 60)
	for hs in hands:
		var ha: Array = hs
		(ha[0] as Node3D).rotation.z = -hr / 12.0 * TAU
		(ha[1] as Node3D).rotation.z = -mn / 60.0 * TAU
