extends Node3D
# v73 U3g: Eminönü ayrıntısı.
#  * Mısır Çarşısı: tilegen "landmark_polys" ile LANDMARK karosu yapılan L biçimli taban (tools/regions/istanbul.json)
#    mekâna komşu karolardan taşma doldurmayla bulunur; her karoya taş kütle + kurşun kaplı küçük kubbe,
#    dış cephede kemerli dükkân ağızları ve renkli tenteler, üstte kemerli pencereler ve korniş, mekâna en yakın
#    cephede yüksek taç kapı ve "MISIR ÇARŞISI" yazısı.
#  * Balık-ekmek tekneleri: "Balık-Ekmek" adlı mekânın önündeki kıyıya yanaşık üç süslü tekne (yaldızlı küpeşte,
#    kırmızı-yeşil-mavi gövde, saçaklı tente, ızgara ve duman), dalgayla yalpalar; rıhtımda tabureler, masalar,
#    balık-ekmek yiyenler. Gece tente lambaları yanar.
# KAPATMA: ENABLED = false → çarşı binası ve tekneler çizilmez (taban yine yürünmez simge karosu).

const ENABLED: bool = true
const VM = preload("res://world3d/vehicle_mesh.gd")
const TR = preload("res://world3d/terrain3d.gd")
const FONT: FontFile = preload("res://fonts/Inter-Bold.otf")
const WATER: int = 0
const QUAY: int = 8
const LANDMARK: int = 11
const WATER_Y: float = -0.7
const DLG = preload("res://world3d/dalga3d.gd")   # v365 balık-ekmek tekneleri su shader'ının dalgasıyla sallanır
const DALGA_ON: bool = true                       # v365 KAPATMA: false → eski sinüs sallantısı
const NB: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var _wd = null
var _key: String = ""
var _root: Node3D
var _mat: StandardMaterial3D
var _lamp_mat: StandardMaterial3D
var _boats: Array = []                      # [pivot Node3D, faz]
var _smokes: Array = []
var _boat_c: Vector3 = Vector3.ZERO
var _t: float = 0.0
var _chk: float = 0.0
# v75 U3i: çarşı içi (world3d/carsi_ici3d.gd) bu verilerden kurulur; tekneye E ile sipariş
var bz_tiles: Dictionary = {}               # Vector2i karo → true (LANDMARK taban)
var bz_y0: float = 0.0
var bz_gate_t: Vector2i = Vector2i.ZERO
var bz_gate_o: Vector2i = Vector2i.ZERO
var bz_node: Node3D = null                  # dış kütle (içerideyken gizlenir)
var bz_ver: int = 0
var boat_venue: Dictionary = {}


func setup(wd) -> void:
	_wd = wd
	if not ENABLED:
		set_process(false)
		return
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.roughness = 0.85
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.vertex_color_use_as_albedo = true
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(1.0, 0.82, 0.5)
	_lamp_mat.emission_energy_multiplier = 0.8


func _tt(tx: int, ty: int) -> int:
	return Game.tile_type(Vector2((float(tx) + 0.5) * 48.0, (float(ty) + 0.5) * 48.0))


func _lb(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col: Color) -> void:
	VM.box(st, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), col)


func _rebuild() -> void:
	if _root != null:
		_root.queue_free()
	_root = Node3D.new()
	_root.name = "Eminonu"
	add_child(_root)
	_boats.clear()
	_smokes.clear()
	bz_tiles = {}
	bz_node = null
	boat_venue = {}
	bz_ver += 1
	for v in Game.venues:
		var n: String = String(v["n"])
		if n == "Mısır Çarşısı":
			_bazaar(Game.venue_pos(v))
		elif n.contains("Balık-Ekmek"):
			boat_venue = v
			_fish_boats(Game.venue_pos(v))


# ---------- Mısır Çarşısı ----------
func _bazaar(vp: Vector2) -> void:
	var tc: Vector2i = Vector2i(int(vp.x / 48.0), int(vp.y / 48.0))
	var start: Vector2i = Vector2i(-9999, 0)
	var bd: float = 99.0
	for dy in range(-4, 5):
		for dx in range(-4, 5):
			if _tt(tc.x + dx, tc.y + dy) == LANDMARK:
				var d: float = Vector2(float(dx), float(dy)).length()
				if d < bd:
					bd = d
					start = Vector2i(tc.x + dx, tc.y + dy)
	if start.x == -9999:
		return
	var tiles: Dictionary = {start: true}
	var stack: Array = [start]
	while not stack.is_empty() and tiles.size() < 400:
		var p: Vector2i = stack.pop_back()
		for o in NB:
			var q: Vector2i = p + (o as Vector2i)
			if not tiles.has(q) and _tt(q.x, q.y) == LANDMARK:
				tiles[q] = true
				stack.append(q)
	var y0: float = 999.0
	for k in tiles.keys():
		var kt: Vector2i = k
		y0 = minf(y0, TR.at(float(kt.x) * 6.0 + 3.0, float(kt.y) * 6.0 + 3.0))
	var stone: Color = Color(0.8, 0.73, 0.6)
	var stone2: Color = Color(0.72, 0.65, 0.52)
	var dark: Color = Color(0.12, 0.1, 0.09)
	var lead: Color = Color(0.5, 0.53, 0.56)
	var awn: Array = [Color(0.72, 0.14, 0.12), Color(0.12, 0.42, 0.24), Color(0.15, 0.3, 0.6), Color(0.85, 0.6, 0.12)]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl: SurfaceTool = SurfaceTool.new()
	sl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var H: float = 9.0
	bz_node = Node3D.new()
	bz_node.name = "MisirCarsisi"
	_root.add_child(bz_node)
	# taç kapı: mekâna en yakın dış kenar
	var gate_t: Vector2i = start
	var gate_o: Vector2i = Vector2i.ZERO
	var gd: float = 1e9
	for k2 in tiles.keys():
		var kt2: Vector2i = k2
		for o2 in NB:
			var oo: Vector2i = o2
			if tiles.has(kt2 + oo):
				continue
			var ec: Vector2 = (Vector2(kt2) + Vector2(0.5, 0.5) + Vector2(oo) * 0.5) * 48.0
			var dd: float = ec.distance_to(vp)
			if dd < gd:
				gd = dd
				gate_t = kt2
				gate_o = oo
	var i: int = 0
	for k3 in tiles.keys():
		var t: Vector2i = k3
		var x0: float = float(t.x) * 6.0
		var z0: float = float(t.y) * 6.0
		_lb(st, x0, y0 - 1.5, z0, x0 + 6.0, y0 + H, z0 + 6.0, stone)
		_lb(st, x0 + 0.4, y0 + H, z0 + 0.4, x0 + 5.6, y0 + H + 0.9, z0 + 5.6, stone2)           # kubbe kasnağı
		# kubbe: üst üste daralan kurşun kaplı halkalar + alem
		var rr: Array = [2.5, 2.3, 1.95, 1.45, 0.8]
		for j in rr.size():
			var r: float = float(rr[j])
			_lb(st, x0 + 3.0 - r, y0 + H + 0.9 + float(j) * 0.45, z0 + 3.0 - r, x0 + 3.0 + r, y0 + H + 1.35 + float(j) * 0.45, z0 + 3.0 + r, lead)
		_lb(st, x0 + 2.95, y0 + H + 3.15, z0 + 2.95, x0 + 3.05, y0 + H + 3.7, z0 + 3.05, Color(0.85, 0.7, 0.25))
		for o3 in NB:
			var od: Vector2i = o3
			if tiles.has(t + od):
				continue
			# dış cephe: yerel çerçeve (u kenar boyunca, w dışa)
			var ox: float = float(od.x)
			var oz: float = float(od.y)
			var cx: float = x0 + 3.0 + ox * 3.0
			var cz: float = z0 + 3.0 + oz * 3.0
			var ux: float = absf(oz)
			var uz: float = absf(ox)
			var is_gate: bool = t == gate_t and od == gate_o
			if is_gate:
				# taç kapı: dışa çıkıntılı yüksek kütle, büyük kemer, yazı
				_lb(st, cx - ux * 3.2 + ox * 0.0, y0 - 1.0, cz - uz * 3.2, cx + ux * 3.2 + ox * 1.4, y0 + H + 3.0, cz + uz * 3.2 + oz * 1.4, stone2)
				_lb(st, cx - ux * 1.6 + ox * 1.42, y0, cz - uz * 1.6 + oz * 1.42, cx + ux * 1.6 + ox * 1.5, y0 + 5.6, cz + uz * 1.6 + oz * 1.5, dark)
				_lb(st, cx - ux * 2.4 + ox * 1.42, y0 + 5.6, cz - uz * 2.4 + oz * 1.42, cx + ux * 2.4 + ox * 1.52, y0 + 6.0, cz + uz * 2.4 + oz * 1.52, Color(0.55, 0.2, 0.15))
				var lb: Label3D = Label3D.new()
				lb.text = "MISIR ÇARŞISI"
				lb.font = FONT
				lb.font_size = 96
				lb.pixel_size = 0.01
				lb.modulate = Color(0.95, 0.85, 0.5)
				lb.position = Vector3(cx + ox * 1.6, y0 + 7.6, cz + oz * 1.6)
				lb.rotation.y = atan2(ox, oz)
				bz_node.add_child(lb)
				continue
			# zemin: kemerli dükkân ağzı (koyu iç + sarı vitrin ışığı) + tente
			_lb(st, cx - ux * 1.8 + ox * 0.0, y0, cz - uz * 1.8, cx + ux * 1.8 + ox * 0.06, y0 + 3.2, cz + uz * 1.8 + oz * 0.06, dark)
			_lb(sl, cx - ux * 1.5 + ox * 0.07, y0 + 0.9, cz - uz * 1.5 + oz * 0.07, cx + ux * 1.5 + ox * 0.08, y0 + 2.6, cz + uz * 1.5 + oz * 0.08, Color(0.95, 0.75, 0.4, 0.9))
			var ac: Color = awn[(t.x * 3 + t.y * 7 + i) % awn.size()]
			_lb(st, cx - ux * 2.2 + ox * 0.05, y0 + 3.3, cz - uz * 2.2 + oz * 0.05, cx + ux * 2.2 + ox * 1.3, y0 + 3.45, cz + uz * 2.2 + oz * 1.3, ac)
			# baharat çuvalları (dükkân önü)
			for s in 3:
				var su: float = -1.2 + float(s) * 1.2
				var sc: Color = [Color(0.8, 0.3, 0.1), Color(0.85, 0.65, 0.15), Color(0.45, 0.25, 0.12)][(s + t.x) % 3]
				_lb(st, cx + ux * su - ux * 0.3 + ox * 0.2, y0, cz + uz * su - uz * 0.3 + oz * 0.2, cx + ux * su + ux * 0.3 + ox * 0.8, y0 + 0.6, cz + uz * su + uz * 0.3 + oz * 0.8, sc)
			# üst kat: iki kemerli pencere + korniş
			for w in [-1.4, 1.4]:
				var wf: float = w
				_lb(st, cx + ux * wf - ux * 0.5 + ox * 0.0, y0 + 5.0, cz + uz * wf - uz * 0.5, cx + ux * wf + ux * 0.5 + ox * 0.06, y0 + 7.2, cz + uz * wf + uz * 0.5 + oz * 0.06, dark)
			_lb(st, cx - ux * 3.0, y0 + H - 0.4, cz - uz * 3.0, cx + ux * 3.0 + ox * 0.35, y0 + H, cz + uz * 3.0 + oz * 0.35, stone2)
			i += 1
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	bz_node.add_child(mi)
	var ml: MeshInstance3D = MeshInstance3D.new()
	ml.mesh = sl.commit()
	ml.material_override = _lamp_mat
	ml.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ml.visibility_range_end = 220.0
	bz_node.add_child(ml)
	bz_tiles = tiles
	bz_y0 = y0
	bz_gate_t = gate_t
	bz_gate_o = gate_o


# ---------- balık-ekmek tekneleri ----------
func _fish_boats(vp: Vector2) -> void:
	var tc: Vector2i = Vector2i(int(vp.x / 48.0), int(vp.y / 48.0))
	# mekâna en yakın, karaya komşu su karosu ve kıyı normali (karadan suya)
	var best: Vector2i = Vector2i(-9999, 0)
	var nrm: Vector2 = Vector2.ZERO
	var bd: float = 99.0
	for dy in range(-12, 13):
		for dx in range(-12, 13):
			var q: Vector2i = Vector2i(tc.x + dx, tc.y + dy)
			if _tt(q.x, q.y) != WATER:
				continue
			for o in NB:
				var oo: Vector2i = o
				var lt: int = _tt(q.x + oo.x, q.y + oo.y)
				if lt != WATER and lt != 7:
					var d: float = Vector2(float(dx), float(dy)).length()
					if d < bd:
						bd = d
						best = q
						nrm = -Vector2(oo)
	if best.x == -9999:
		return
	var tng: Vector2 = Vector2(-nrm.y, nrm.x)
	# kıyı çizgisi: su karosunun kara tarafı kenarı
	var edge: Vector2 = (Vector2(best) + Vector2(0.5, 0.5) - nrm * 0.5) * 6.0
	_boat_c = Vector3(edge.x, 0.0, edge.y)
	var hulls: Array = [Color(0.72, 0.12, 0.1), Color(0.1, 0.4, 0.22), Color(0.12, 0.3, 0.62)]
	for b in 3:
		var along: float = (float(b) - 1.0) * 10.5
		var c2: Vector2 = edge + tng * along + nrm * 2.2
		var pivot: Node3D = Node3D.new()
		pivot.position = Vector3(c2.x, WATER_Y, c2.y)
		pivot.rotation.y = atan2(nrm.x, nrm.y)                # yerel +z kıyıdan denize, -z karaya, x kıyı boyunca
		_root.add_child(pivot)
		_boat_mesh(pivot, hulls[b], b)
		_boats.append([pivot, float(b) * 1.7, pivot.transform])
	# rıhtımda tabure ve alçak masalar, yiyenler
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ground: float = TR.at(edge.x - nrm.x * 3.0, edge.y - nrm.y * 3.0)
	for k in 8:
		var a2: float = (float(k) - 3.5) * 3.4
		var p: Vector2 = edge + tng * a2 - nrm * (2.6 + float(k % 2) * 1.6)
		var pc: Vector3 = Vector3(p.x, ground, p.y)
		_lb(st, pc.x - 0.35, pc.y, pc.z - 0.35, pc.x + 0.35, pc.y + 0.45, pc.z + 0.35, Color(0.85, 0.85, 0.82))   # alçak masa
		_lb(st, pc.x - 0.36, pc.y + 0.45, pc.z - 0.36, pc.x + 0.36, pc.y + 0.48, pc.z + 0.36, Color(0.9, 0.25, 0.2))
		for sgn in [-1.0, 1.0]:
			var sp: Vector3 = pc + Vector3(tng.x, 0.0, tng.y) * 0.75 * float(sgn)
			_lb(st, sp.x - 0.18, sp.y, sp.z - 0.18, sp.x + 0.18, sp.y + 0.32, sp.z + 0.18, [Color(0.2, 0.45, 0.8), Color(0.85, 0.2, 0.2)][k % 2])
			if (k + int(sgn)) % 3 != 0:
				var shirt: Color = Color.from_hsv(fmod(float(k) * 0.23 + float(sgn) * 0.1 + 1.0, 1.0), 0.45, 0.55)
				_lb(st, sp.x - 0.2, sp.y + 0.32, sp.z - 0.13, sp.x + 0.2, sp.y + 0.85, sp.z + 0.13, shirt)
				_lb(st, sp.x - 0.1, sp.y + 0.85, sp.z - 0.1, sp.x + 0.1, sp.y + 1.08, sp.z + 0.1, Color(0.84, 0.64, 0.48))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 200.0
	_root.add_child(mi)


func _boat_mesh(pivot: Node3D, hull: Color, b: int) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl: SurfaceTool = SurfaceTool.new()
	sl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gold: Color = Color(0.9, 0.72, 0.2)
	var white: Color = Color(0.95, 0.94, 0.9)
	_lb(st, -4.5, -0.6, -1.7, 4.5, 0.6, 1.7, hull)                       # gövde
	_lb(st, 4.5, -0.3, -1.1, 5.6, 0.7, 1.1, hull)                        # pruva
	_lb(st, 5.6, 0.2, -0.5, 6.3, 0.95, 0.5, hull)                        # kalkık baş
	_lb(st, -4.6, 0.55, -1.75, 5.7, 0.72, 1.75, gold)                    # yaldızlı küpeşte
	_lb(st, -4.5, 0.6, -1.6, 4.5, 0.65, 1.6, Color(0.55, 0.38, 0.22))    # güverte
	# tente: direkler + saçaklı çatı
	for px in [-4.2, -0.2, 3.8]:
		for pz in [-1.5, 1.5]:
			_lb(st, float(px) - 0.06, 0.65, float(pz) - 0.06, float(px) + 0.06, 2.9, float(pz) + 0.06, gold)
	_lb(st, -4.5, 2.9, -1.85, 4.1, 3.05, 1.85, [Color(0.9, 0.1, 0.1), Color(0.95, 0.75, 0.1), Color(0.1, 0.55, 0.3)][b])
	_lb(st, -4.5, 2.7, -1.9, 4.1, 2.9, -1.8, white)                      # saçak
	_lb(st, -4.5, 2.7, 1.8, 4.1, 2.9, 1.9, white)
	# ızgara + balıkçı (kıyı tarafında, -z)
	_lb(st, -2.6, 0.65, -1.4, -0.6, 1.45, -0.7, Color(0.2, 0.2, 0.22))
	_lb(st, -2.5, 1.45, -1.35, -0.7, 1.5, -0.75, Color(0.45, 0.42, 0.4))
	for f in 4:
		_lb(st, -2.4 + float(f) * 0.45, 1.5, -1.2, -2.15 + float(f) * 0.45, 1.56, -0.9, Color(0.62, 0.55, 0.42))   # uskumru
	_lb(st, -1.8, 0.65, -0.4, -1.4, 1.6, -0.1, white)                    # önlüklü balıkçı
	_lb(st, -1.75, 1.6, -0.35, -1.45, 1.9, -0.15, Color(0.82, 0.62, 0.46))
	_lb(st, -1.76, 1.88, -0.36, -1.44, 2.02, -0.14, white)               # şapka
	# tabela ve tente lambaları
	var names: Array = ["SALLANTI", "DALGA REİS", "UZUN HAMSİ"]
	var lb: Label3D = Label3D.new()
	lb.text = String(names[b % names.size()]) + "\nBALIK EKMEK"
	lb.font = FONT
	lb.font_size = 56
	lb.pixel_size = 0.008
	lb.modulate = Color(0.98, 0.9, 0.55)
	lb.position = Vector3(0.0, 2.35, -1.95)
	lb.rotation.y = PI
	pivot.add_child(lb)
	for lx in 6:
		_lb(sl, -4.2 + float(lx) * 1.6, 2.6, -1.82, -4.0 + float(lx) * 1.6, 2.7, -1.72, Color(1.0, 0.85, 0.5, 0.9))
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.visibility_range_end = 320.0
	pivot.add_child(mi)
	var ml: MeshInstance3D = MeshInstance3D.new()
	ml.mesh = sl.commit()
	ml.material_override = _lamp_mat
	ml.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ml.visibility_range_end = 320.0
	pivot.add_child(ml)
	# ızgara dumanı
	var pt: CPUParticles3D = CPUParticles3D.new()
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.7, 0.7)
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.vertex_color_use_as_albedo = true
	qm.material = sm
	pt.mesh = qm
	pt.amount = 14
	pt.lifetime = 3.2
	pt.position = Vector3(-1.6, 1.7, -1.05)
	pt.direction = Vector3(0.0, 1.0, 0.0)
	pt.spread = 18.0
	pt.gravity = Vector3(0.4, 0.5, 0.0)
	pt.initial_velocity_min = 0.4
	pt.initial_velocity_max = 0.9
	pt.scale_amount_min = 0.6
	pt.scale_amount_max = 1.6
	var gr: Gradient = Gradient.new()
	gr.set_color(0, Color(0.7, 0.7, 0.7, 0.45))
	gr.set_color(1, Color(0.92, 0.92, 0.92, 0.0))
	pt.color_ramp = gr
	pt.emitting = false
	pivot.add_child(pt)
	_smokes.append(pt)


func _process(delta: float) -> void:
	if _wd == null or _wd.main == null:
		return
	var key: String = "%s|%d" % [Game.region, Game.venues.size()]
	if key != _key:
		_key = key
		_rebuild()
	_t += delta
	for bt in _boats:
		var pv: Node3D = bt[0]
		var ph: float = float(bt[1])
		if DALGA_ON and DLG.ENABLED and bt.size() > 2:
			# v365: boy yerel x (11 m), en yerel z (3.4 m); dalga3d.gemi L'yi yerel z'de ölçer. Rıhtım halatı hafif çeker.
			var tb: Transform3D = bt[2]
			tb = Transform3D(tb.basis * Basis(Vector3.UP, sin(_t * 0.6 + ph) * 0.01), tb.origin)
			pv.transform = DLG.gemi(tb, 3.4, 11.0, 1.8)
			continue
		pv.position.y = WATER_Y + sin(_t * 1.1 + ph) * 0.08
		pv.rotation.x = sin(_t * 1.3 + ph) * 0.045                     # yalpa (boy ekseni yerel x)
		pv.rotation.z = sin(_t * 0.9 + ph * 1.3) * 0.02
	_chk -= delta
	if _chk <= 0.0 and not _smokes.is_empty():
		_chk = 0.5
		var me: Vector3 = _wd.p3(_wd.main.player.position, 0.0)
		var near: bool = Vector2(me.x - _boat_c.x, me.z - _boat_c.z).length() < 160.0
		for sp in _smokes:
			(sp as CPUParticles3D).emitting = near


# ---------- v75 U3i: tekneye E ile sipariş ----------
func _near_boat() -> bool:
	if not ENABLED or _wd == null or _wd.main == null or _boats.is_empty() or bool(_wd.main.car.driving):
		return false
	var me: Vector3 = _wd.p3(_wd.main.player.position, 0.0)
	return Vector2(me.x - _boat_c.x, me.z - _boat_c.z).length() < 9.0


func key_e() -> bool:
	if not _near_boat():
		return false
	var m = _wd.main
	var opts: Array = [
		{"t": "Balık-ekmek (soğanlı, marullu) — 200 ₺ (enerji +40)", "cb": m._buy.bind("Balık-ekmeği aldın. Tekne sallandı, uskumru sallandı, sen sabit kaldın", 200, 40, 10)},
		{"t": "Balık-ekmek + turşu suyu — 240 ₺ (enerji +46)", "cb": m._buy.bind("Balık-ekmeğin yanına acılı turşu suyu. Eminönü klasiği tamam", 240, 46, 12)},
		{"t": "Sadece turşu suyu (acılı) — 40 ₺ (enerji +6)", "cb": m._buy.bind("Turşu suyunu dikmeden bir dikiş içtin. Gözün yaşardı, ruhun arındı", 40, 6, 3)},
		{"t": "Usta ile laf at (bedava)", "cb": _boat_chat}]
	m.menu.open("%s — Enerji: %d/100   Cüzdan: %s ₺" % [String(boat_venue.get("n", "Balık-ekmek teknesi")), Game.energy, Game.fmt(Game.money)], opts)
	return true


func _boat_chat() -> void:
	var l: Array = ["Usta: \"Balık bugün sabah denizdeydi abi, şimdi ekmekte. Hayat hızlı.\"",
		"Usta: \"Tekne sallanıyor diye şikâyet eden oldu, dedim denizde kara mı arıyorsun?\"",
		"Usta: \"Zabıta abi, ruhsat duvarda asılı. Duvar da teknede, o yüzden biraz eğri.\"",
		"Usta: \"Kılçık çıkarsa şans getirir derler. Ben demedim, derler.\"",
		"Usta: \"Turistler fotoğraf çekiyor, ızgara poz veriyor. Ben çevirmekten yoruldum.\""]
	Game.toast.emit(String(l[randi() % l.size()]))


func hud_prompt() -> Dictionary:
	if not _near_boat():
		return {}
	return {"prompt": String(boat_venue.get("n", "Balık-ekmek teknesi")), "prompt_sub": "E: sipariş ver (balık-ekmek, turşu suyu)", "prompt_key": "E"}
