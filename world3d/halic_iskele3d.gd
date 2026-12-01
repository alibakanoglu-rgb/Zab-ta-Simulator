extends RefCounted
# v78 U3j: Haliç iskeleleri (Yemiş, Kasımpaşa, Balat, Hasköy, Ayvansaray). Boğaz iskelelerinin iki katlı saat
# kuleli binası yerine Haliç'in küçük iskeleleri: tek katlı ahşap bekleme köşkü (krem tahta, yeşil pervaz, kiremit
# kırma çatı) kazıklar üstünde suya taşar; suya bakan sundurma, korkuluklu iskele köprüsü ve yüzer duba (lastik usturmaçalar, babalar, iki fener).
# Ad tabelası hem kara hem su tarafında. Yemiş'te köşkün yanında kuruyemiş tezgâhları (çuvallarda fındık, fıstık,
# kayısı, leblebi). Fenerler gece yanar (emisyon; landmarks._merge "keep" ile dokunmaz).
# landmarks.gd "İskelesi" adlı mekânda önce buraya sorar (is_halic). Statik; L = landmarks.gd düğümü.
# KAPATMA: ENABLED = false → Haliç iskeleleri de büyük Boğaz iskelesi binasıyla çizilir (landmark_detail3d.ferry_pier).

const ENABLED: bool = true
const NAMES: Array = ["Yemiş", "Kasımpaşa", "Balat", "Hasköy", "Ayvansaray"]
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const WOOD: Color = Color(0.9, 0.86, 0.76)
const TRIM: Color = Color(0.2, 0.38, 0.3)
const ROOF: Color = Color(0.58, 0.28, 0.2)
const GLASS: Color = Color(0.14, 0.17, 0.2)
const DECK: Color = Color(0.4, 0.38, 0.36)
const PLANK: Color = Color(0.5, 0.4, 0.3)
const IRON: Color = Color(0.16, 0.2, 0.2)
const RUBBER: Color = Color(0.08, 0.08, 0.09)
const YELLOW: Color = Color(0.92, 0.76, 0.16)
const NAVY: Color = Color(0.12, 0.22, 0.42)


static func is_halic(n: String) -> bool:
	if not ENABLED:
		return false
	var first: String = n.split(" ")[0]
	return NAMES.has(first)


static func build(L, p: Vector3, n: String, v: Dictionary = {}) -> void:
	var root: Node3D = Node3D.new()
	var pier: Array = v.get("pier", [])
	if pier.size() == 3:
		# tools/iskele_yerlestir.py'nin bulduğu kök (m) ve yön: köşk + duba suda, kökün gerisi yürünür
		root.position = Vector3(float(pier[0]), 0.0, float(pier[1]))
		root.rotation.y = float(pier[2])
	elif not _auto_place(p, root):
		root.free()
		return
	L.add_child(root)
	_dress(L, root, n)


# Kayıtta yer yoksa (yeni iskele, araç çalıştırılmadı): suya en yakın yön, 16 yön, 2 m adım.
static func _auto_place(p: Vector3, root: Node3D) -> bool:
	var best: Vector3 = Vector3.ZERO
	var best_d: float = 1e9
	for i in 16:
		var a: float = float(i) / 16.0 * TAU
		var d: Vector3 = Vector3(sin(a), 0, cos(a))
		for step in range(1, 17):
			var q: Vector3 = p + d * float(step) * 2.0
			if Game.tile_type(Vector2(q.x, q.z) * 8.0) == 0:
				if float(step) < best_d:
					best_d = float(step)
					best = d
				break
	if best == Vector3.ZERO:
		return false
	root.position = Vector3(p.x, 0.0, p.z) + best * (best_d * 2.0 - 1.0)    # kıyı çizgisi (rıhtım kenarı)
	root.rotation.y = atan2(best.x, best.z)                                 # yerel +Z suya, X kıyı boyunca
	return true


static func _dress(L, root: Node3D, n: String) -> void:
	# köşk kazıklar üstünde suya taşar (yerel z 0.2..7.8), iskele köprüsü ve duba onun ucunda
	var kn: Node3D = Node3D.new()
	kn.position = Vector3(0, 0, 7.0)
	root.add_child(kn)
	_kiosk(L, kn)
	var pn: Node3D = Node3D.new()
	pn.position = Vector3(0, 0, 6.2)
	root.add_child(pn)
	_pontoon(L, pn)
	var ad: String = n.split(" ")[0].replace("i", "İ").to_upper()
	_label(kn, ad + " İSKELESİ", Vector3(0, 3.55, -6.95), PI, 0.011)       # kara tarafı
	_label(kn, ad, Vector3(0, 3.8, 0.12), 0.0, 0.016)                       # su tarafı (vapurdan okunur)
	_label(kn, "HALİÇ HATTI", Vector3(-3.6, 1.95, -6.66), PI, 0.006)
	if n.begins_with("Yemiş"):
		_nut_stalls(L, root)


static func _b(L, root: Node3D, c: Vector3, s: Vector3, col: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = L._box(s)
	mi.material_override = L._mat(col)
	mi.position = c
	root.add_child(mi)
	return mi


static func _c(L, root: Node3D, c: Vector3, r: float, h: float, col: Color, seg: int = 8) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = L._cyl(r, r, h, seg)
	mi.material_override = L._mat(col)
	mi.position = c
	root.add_child(mi)
	return mi


static func _label(root: Node3D, t: String, pos: Vector3, yaw: float, px: float) -> void:
	var lab: Label3D = Label3D.new()
	lab.text = t
	lab.font = FONT
	lab.font_size = 64
	lab.pixel_size = px
	lab.modulate = Color(0.97, 0.96, 0.9)
	lab.outline_size = 10
	lab.outline_modulate = TRIM.darkened(0.4)
	lab.position = pos
	lab.rotation.y = yaw
	lab.double_sided = false
	root.add_child(lab)


# Bekleme köşkü: 11 x 6 m (kendi düğümünde z -6.5..-0.5; build bunu kazıklarla suya taşır); suya bakan yüzde sundurma.
static func _kiosk(L, root: Node3D) -> void:
	_b(L, root, Vector3(0, 0.12, -3.0), Vector3(12.0, 0.24, 7.6), DECK.lightened(0.15))        # taban (kazık üstü)
	for px in [-5.4, -2.7, 0.0, 2.7, 5.4]:
		for pz in [-5.5, -2.5, 0.4]:
			_c(L, root, Vector3(float(px), -0.8, float(pz)), 0.16, 1.8, Color(0.3, 0.28, 0.26), 6)   # kazık
	_b(L, root, Vector3(0, 1.65, -3.5), Vector3(11.0, 2.9, 6.0), WOOD)                          # gövde
	_b(L, root, Vector3(0, 0.35, -3.5), Vector3(11.1, 0.5, 6.1), TRIM)                          # süpürgelik
	_b(L, root, Vector3(0, 3.15, -3.5), Vector3(11.3, 0.22, 6.3), TRIM)                         # saçak silmesi
	for sx in [-5.5, 5.5]:
		for sz in [-6.5, -0.5]:
			_b(L, root, Vector3(float(sx), 1.65, float(sz)), Vector3(0.22, 2.9, 0.22), TRIM)       # köşe dikmeleri
	# uzun yüzlerde pencere sırası (kara ve su tarafı), kısa yüzlerde birer pencere
	for side in [-1.0, 1.0]:
		var z: float = -3.5 + 3.02 * float(side)
		for i in 4:
			var x: float = -3.9 + float(i) * 2.6
			if side < 0.0 and i == 1:
				continue                                                                      # kara tarafında kapı
			_b(L, root, Vector3(x, 1.95, z), Vector3(1.5, 1.25, 0.06), GLASS)
			_b(L, root, Vector3(x, 1.28, z + 0.04 * float(side)), Vector3(1.7, 0.1, 0.1), TRIM)     # denizlik
	for sx2 in [-5.52, 5.52]:
		var w: MeshInstance3D = _b(L, root, Vector3(float(sx2), 1.95, -3.5), Vector3(1.4, 1.25, 0.06), GLASS)
		w.rotation.y = PI / 2.0
	_b(L, root, Vector3(-1.3, 1.25, -6.53), Vector3(1.3, 2.3, 0.06), GLASS.lightened(0.1))      # kara kapısı
	_b(L, root, Vector3(-1.3, 2.45, -6.56), Vector3(1.5, 0.12, 0.08), TRIM)
	_b(L, root, Vector3(0, 1.25, -0.47), Vector3(1.6, 2.3, 0.06), GLASS.lightened(0.1))          # turnikeli su kapısı
	# tahta kaplama çizgileri (yatay bantlar, gövdeden hafif taşar)
	for k in 3:
		var y: float = 0.95 + float(k) * 0.85
		_b(L, root, Vector3(0, y, -6.52), Vector3(10.9, 0.04, 0.03), WOOD.darkened(0.12))
		_b(L, root, Vector3(0, y, -0.48), Vector3(10.9, 0.04, 0.03), WOOD.darkened(0.12))
	# kırma çatı (kiremit) + mahya
	var sc: Node3D = Node3D.new()
	sc.position = Vector3(0, 3.95, -3.5)
	sc.scale = Vector3(8.9, 1.6, 5.1)
	root.add_child(sc)
	var rf: MeshInstance3D = MeshInstance3D.new()
	rf.mesh = L._cyl(0.0, 1.0, 1.0, 4)
	rf.material_override = L._mat(ROOF)
	rf.rotation.y = PI / 4.0
	sc.add_child(rf)
	# sundurma: suya doğru 3 m, ince dikmeler, düz saçak
	_b(L, root, Vector3(0, 3.05, 1.0), Vector3(9.0, 0.16, 3.2), TRIM)
	for sx3 in [-4.3, 4.3]:
		_c(L, root, Vector3(float(sx3), 1.1, 2.45), 0.07, 3.8, IRON)
	# banklar (sundurma altında, suya bakar)
	for bx in [-3.2, 2.4]:
		_b(L, root, Vector3(float(bx), 0.45, 0.4), Vector3(1.8, 0.08, 0.45), PLANK)
		_b(L, root, Vector3(float(bx), 0.75, 0.15), Vector3(1.8, 0.45, 0.06), PLANK)
		_b(L, root, Vector3(float(bx), 0.22, 0.4), Vector3(0.1, 0.44, 0.4), IRON)
	# kara tarafında sefer panosu + İstanbulkard okuyucu
	_b(L, root, Vector3(-3.6, 1.9, -6.6), Vector3(2.0, 1.0, 0.06), NAVY)
	_b(L, root, Vector3(1.4, 0.55, -6.9), Vector3(0.26, 1.1, 0.3), Color(0.62, 0.64, 0.66))
	_b(L, root, Vector3(1.4, 1.12, -6.98), Vector3(0.22, 0.08, 0.2), YELLOW)


# İskele köprüsü (z 0.5..5) ve yüzer duba (z 5..9.5), build köşkün su ucuna taşır. Su seviyesi -0.7.
static func _pontoon(L, root: Node3D) -> void:
	var ramp: MeshInstance3D = _b(L, root, Vector3(0, 0.0, 2.75), Vector3(2.6, 0.18, 4.6), PLANK)
	ramp.rotation.x = 0.05                                     # dubaya doğru hafif iner
	for sx in [-1.3, 1.3]:
		var rl: MeshInstance3D = _b(L, root, Vector3(float(sx), 0.95, 2.75), Vector3(0.06, 0.06, 4.6), IRON)
		rl.rotation.x = 0.05
		for k in 4:
			_c(L, root, Vector3(float(sx), 0.5 - float(k) * 0.03, 0.9 + float(k) * 1.25), 0.03, 0.95, IRON, 4)
	_b(L, root, Vector3(0, -0.42, 7.25), Vector3(9.5, 0.55, 4.5), DECK)                         # duba gövdesi
	_b(L, root, Vector3(0, -0.13, 7.25), Vector3(9.6, 0.04, 4.6), YELLOW.darkened(0.25))        # kenar şeridi
	_b(L, root, Vector3(0, -0.1, 7.25), Vector3(9.1, 0.04, 4.1), DECK.lightened(0.1))           # yürüme yüzü
	for i in 5:
		var x: float = -3.8 + float(i) * 1.9
		var ty: MeshInstance3D = _c(L, root, Vector3(x, -0.4, 9.58), 0.32, 0.22, RUBBER, 8)     # lastik usturmaça
		ty.rotation.x = PI / 2.0
	for sx2 in [-4.2, 4.2]:
		_c(L, root, Vector3(float(sx2), 0.15, 9.0), 0.16, 0.5, RUBBER.lightened(0.05), 8)      # baba
		_c(L, root, Vector3(float(sx2), 0.42, 9.0), 0.22, 0.08, RUBBER.lightened(0.05), 8)
	# duba fenerleri: direk + gece yanan glob
	for sx3 in [-4.4, 4.4]:
		_c(L, root, Vector3(float(sx3), 1.35, 5.4), 0.05, 2.9, IRON, 6)
		var sp: SphereMesh = SphereMesh.new()
		sp.radius = 0.2
		sp.height = 0.4
		sp.radial_segments = 8
		sp.rings = 4
		var lamp: MeshInstance3D = MeshInstance3D.new()
		lamp.mesh = sp
		var m: StandardMaterial3D = L._mat(Color(1.0, 0.92, 0.7))
		m.emission_enabled = true
		m.emission = Color(1.0, 0.82, 0.5)
		m.emission_energy_multiplier = 1.4
		lamp.material_override = m
		lamp.position = Vector3(float(sx3), 2.9, 5.4)
		lamp.set_meta("keep", true)
		root.add_child(lamp)
	# can simidi (turuncu halka) duba korkuluğunda
	var t: TorusMesh = TorusMesh.new()
	t.inner_radius = 0.22
	t.outer_radius = 0.34
	t.rings = 12
	t.ring_segments = 6
	var cs: MeshInstance3D = MeshInstance3D.new()
	cs.mesh = t
	cs.material_override = L._mat(Color(0.95, 0.42, 0.1))
	cs.position = Vector3(4.4, 1.2, 5.58)
	cs.rotation.x = PI / 2.0
	root.add_child(cs)


# Yemiş: rıhtımda, köşk girişinin iki yanında üç kuruyemiş tezgâhı; her tezgâhta açık çuvallar (renkli tepeler), tente, satıcı.
static func _nut_stalls(L, root: Node3D) -> void:
	var heaps: Array = [Color(0.55, 0.34, 0.18), Color(0.86, 0.74, 0.5), Color(0.92, 0.55, 0.16),
		Color(0.45, 0.58, 0.2), Color(0.72, 0.18, 0.14), Color(0.94, 0.86, 0.62)]
	var awn: Array = [Color(0.72, 0.12, 0.12), Color(0.85, 0.6, 0.1), Color(0.16, 0.48, 0.24)]
	# tezgâh güvertesi: köşkün yanında kazıklar üstünde (iskele_yerlestir.py burayı da suda arar)
	_b(L, root, Vector3(11.75, 0.12, 2.85), Vector3(10.5, 0.24, 5.3), DECK.lightened(0.15))
	for px in [7.0, 10.0, 13.5, 16.5]:
		for pz in [1.0, 4.9]:
			_c(L, root, Vector3(float(px), -0.8, float(pz)), 0.15, 1.8, Color(0.3, 0.28, 0.26), 6)
	for s in 3:
		var c: Vector3 = Vector3(8.6 + float(s) * 3.4, 0.24, 3.6)
		_b(L, root, c + Vector3(0, 0.45, 0), Vector3(2.8, 0.9, 1.4), PLANK)                    # tezgâh
		for j in 6:
			var hx: float = -1.05 + float(j % 3) * 1.05
			var hz: float = -0.35 if j < 3 else 0.35
			_c(L, root, c + Vector3(hx, 1.0, hz), 0.34, 0.2, Color(0.82, 0.76, 0.6), 8)          # çuval ağzı
			var heap: MeshInstance3D = MeshInstance3D.new()
			heap.mesh = L._cyl(0.08, 0.3, 0.22, 8)
			heap.material_override = L._mat(heaps[(s * 2 + j) % heaps.size()])
			heap.position = c + Vector3(hx, 1.2, hz)
			root.add_child(heap)
		for px in [-1.35, 1.35]:
			_c(L, root, c + Vector3(float(px), 1.2, -0.75), 0.04, 2.4, IRON, 4)
		var aw: MeshInstance3D = _b(L, root, c + Vector3(0, 2.35, 0.0), Vector3(3.0, 0.06, 1.9), awn[s])
		aw.rotation.x = -0.18
		# satıcı: tezgâhın arkasında (kıyı tarafı), müşteriye (-Z) bakar
		var sp: Vector3 = c + Vector3(0.3, 0.0, 1.05)
		_b(L, root, sp + Vector3(0, 0.48, 0), Vector3(0.36, 0.95, 0.24), Color(0.22, 0.22, 0.26))
		_b(L, root, sp + Vector3(0, 1.28, 0), Vector3(0.48, 0.65, 0.3), Color(0.35, 0.3, 0.24) if s != 1 else Color(0.9, 0.9, 0.86))
		_b(L, root, sp + Vector3(0, 1.73, 0), Vector3(0.24, 0.26, 0.22), Color(0.82, 0.62, 0.46))
	_label(root, "KURUYEMİŞÇİLER", Vector3(12.0, 3.0, 2.55), PI, 0.008)
